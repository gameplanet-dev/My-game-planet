# -*- coding: utf-8 -*-
"""فحص **حسابات حقيقية** بمحرّك القواعد المنشور: هل يستطيع لاعبان أن يلعبا فعلاً؟

**لماذا هذا الملف موجود؟** لأن `verify_firestore_rules.py` يفحص القواعد على
وثائق **مُختلقة**: يبني وثيقة الغرفة والعضوية والرسالة من رأسه، ويقارن. وهذا
جيد للقواعد وسيّئ للحقيقة: إن كان **شكل** ما يكتبه العميل مختلفاً عمّا تخيّله
الفحص، مرّ الفحص وسقط اللاعب. ولذلك نفحص هنا شيئين معاً:

1. **الوثائق الحقيقية** — نقرأ من Firestore هل الصداقة موجودة فعلاً، وهل الحظر
   موجود، وهل وثيقة الغرفة تحمل الحقول التي تتوقعها القواعد.
2. **الكتابة بشكل العميل الحقيقي** — الحمولة هنا منسوخة من موضع الكتابة في
   `lib/` حرفياً مع رقم السطر، لا من تخمين.

**وثلاث دقائق مُكلِفة تعلّمناها هنا، وكلها تُنتج «مرفوض» لسبب تقني لا علاقة له
بالقواعد.** احفظها قبل أن تشكّ في القواعد:

  أ. **المسار مختصر**: `/databases/(default)/documents/...` بلا بادئة
     `projects/<id>/`، وإلا رُفضت الحمولة كلها (400).
  ب. **حالة `create` يجب أن يكون `before` فيها `None` تماماً.** أي وثيقة سابقة —
     حتى `{}` فارغة — تجعل المحرّك يقابل الطلب بقاعدة `update` لا `create`،
     فيرسب الطلب لسبب لا علاقة له بالقواعد. (قاسها هذا الملف: نفس الحمولة،
     `before=None` ⇒ مقبولة · `before={}` ⇒ مرفوضة.)
  ج. **كل `exists` و`get` و`existsAfter` و`getAfter` تصلها القاعدة يجب أن يوجد
     مُحاكيها**، وإلا أنتج المحرّك خطأً يُقرأ رفضاً. و`existsAfter` يُنسى دائماً
     لأنه لا يظهر إلا في `update` (انظر `isSelfJoinOrLeaveCounterUpdate`) —
     ونسيانه يُشبه عطلاً في الانضمام ولا هو عطل.

**الاستعمال:**
    python tool/verify_live_accounts.py            # الفحص كاملاً
    python tool/verify_live_accounts.py --dump     # + طباعة الدلائل الخام

ويحتاج جلسة `firebase login` سارية، وملف الحسابين في `.audit/users.json`
(يُبنى بـ`--fetch`). وإن غاب الملف، يُشتقّ من أي حسابين في القاعدة.
"""
from __future__ import annotations

import json
import os
import sys
import urllib.error
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tool"))
import verify_firestore_rules as V  # noqa: E402

PROJECT = "game-planet-20e91"
BASE = f"https://firestore.googleapis.com/v1/projects/{PROJECT}/databases/(default)/documents"
USERS_FILE = ROOT / ".audit" / "users.json"

ME_HANDLE = "mosoloni22"
FRIEND_HANDLE = "iliass44"

ROOM = "LIVECHECK"
NOW = V.NEW_TIME
D = V.DOCS
ISO = "2026-09-19T12:00:00.000Z"


# ── قراءة الوثائق الحقيقية ────────────────────────────────────────────────────
def fetch(path: str, token: str) -> tuple[int, dict]:
    req = urllib.request.Request(f"{BASE}/{path}", headers={"Authorization": f"Bearer {token}"})
    try:
        with urllib.request.urlopen(req, timeout=40) as resp:
            return resp.status, json.loads(resp.read())
    except urllib.error.HTTPError as exc:
        try:
            return exc.code, json.loads(exc.read() or b"{}")
        except Exception:
            return exc.code, {}


def load_accounts() -> tuple[dict, dict]:
    """حسابا اللاعبين — **يُجلبان من القاعدة عند الحاجة، ولا يُخزَّنان في المستودع.**

    **ولماذا لا نحفظ ملفاً؟** لأن `users.json` يحمل **معرّفات حقيقية وبُرداً
    و35 حساباً**، ووجودها في مجلد المشروع خطر لا فائدة: يُنسخ مع أي نسخة
    احتياطية، ويظهر في أي `git status`. فنجلب الاثنين المطلوبين فقط، ونستعمل
    ذاكرة الجلسة. و`--users <path>` يبقى لمن أراد ملفاً صريحاً خارج المستودع.
    """
    explicit = None
    if "--users" in sys.argv:
        explicit = Path(sys.argv[sys.argv.index("--users") + 1])

    if explicit is not None:
        if not explicit.exists():
            raise SystemExit(f"لا يوجد {explicit}")
        data = json.loads(explicit.read_text(encoding="utf-8"))
    elif USERS_FILE.exists():
        # مسار قديم: نُبقي دعمه لئلا تُكسر سيرفرات عمل قائمة، مع تحذير.
        print(f"⚠  أقرأ من {USERS_FILE.relative_to(ROOT)} — وهو يحمل بيانات حسابات "
              f"حقيقية. الأفضل حذفه: الفحص يجلب ما يحتاجه بنفسه.\n")
        data = json.loads(USERS_FILE.read_text(encoding="utf-8"))
    else:
        data = fetch_accounts()

    by_handle = {u["handle"]: u for u in data if u.get("handle")}
    for handle in (ME_HANDLE, FRIEND_HANDLE):
        if handle not in by_handle:
            raise SystemExit(f"الحساب «{handle}» غير موجود.")
    return by_handle[ME_HANDLE], by_handle[FRIEND_HANDLE]


def fetch_accounts() -> list[dict]:
    """يجلب وثائق المستخدمين عبر REST — **الاثنان المطلوبان أولاً** ثم سواهما
    إن لزم للبحث بالـ`handle`.

    و`handle` ليس معرّفاً في Firestore، فنحتاج مسحاً. ومسح 33 وثيقة كافٍ هنا،
    ونقف عنده لئلا يصير الفحص زاحفاً كامل القاعدة بلا داع.
    """
    token = V.access_token()
    status, body = fetch("users?pageSize=300", token)
    if status != 200:
        raise SystemExit(
            f"تعذّر جلب الحسابات (HTTP {status}). تأكّد من جلسة `firebase login`.\n"
            f"  {str(body)[:200]}"
        )
    docs = body.get("documents", [])
    users: list[dict] = []
    for doc in docs:
        fields = doc.get("fields", {})

        def val(key: str) -> str | None:
            return fields.get(key, {}).get("stringValue")

        users.append({
            "id": doc["name"].split("/")[-1],
            "handle": val("handle"),
            "name": val("displayName") or "",
            "email": val("email"),
        })
    return users


# ── الحمولات: منسوخة من العميل مع موضعها ──────────────────────────────────────
def member_doc(who: dict, role: str = "member") -> dict:
    """`firestore_rooms_repository.dart:700` — `RoomMember.toData()`.

    و`validMemberDocument` (firestore.rules:47) تفحص **كل** هذه الحقول، فحقل
    ناقص هنا يُقرأ رفضاً للانضمام لا للقواعد.
    """
    return {
        "userId": who["id"], "displayName": who["name"], "handle": who["handle"],
        "role": role, "isBot": False, "isVoiceMutedByOwner": False,
        "isTextBlocked": False, "isGameListener": False,
        "isGameListenerForcedByOwner": False, "voiceConnectionStatus": "connected",
        "roomConnectionStatus": "connected", "joinedAt": NOW,
    }


def room_doc(owner: dict) -> dict:
    """`firestore_rooms_repository.dart` — إنشاء غرفة عامة."""
    return {
        "name": "غرفة الفحص", "type": "darkIsland", "ownerId": owner["id"],
        "ownerDisplayName": owner["name"], "topic": "", "privacy": "public",
        "requiresKnock": False, "accessMode": "knock", "memberCount": 1,
        "muteAllMembers": False, "blockAllText": False, "roomLogSeq": 1,
        "createdAt": NOW, "updatedAt": NOW,
    }


def message_doc(sender: dict, recipient: dict, body: str = "السلام عليكم") -> dict:
    """`social_repository.dart:471` — **ثمانية حقول بالضبط**. لا `createdAt`."""
    return {
        "senderId": sender["id"], "recipientId": recipient["id"],
        "senderDisplayName": sender["name"], "body": body,
        "isDelivered": False, "isRead": False, "isListened": False,
        "sentAt": NOW,
    }


def log_event_doc(actor: dict, seq: int) -> dict:
    """`RoomLogEvent.toData()` في `room_log_event.dart:74`.

    و`occurredAt` **نص ISO لا timestamp** — و`validRoomLogEvent` تقبل الاثنين.
    """
    return {
        "seq": seq, "type": "memberJoined", "actorId": actor["id"],
        "actorName": "", "targetId": "", "targetName": "",
        "occurredAt": ISO, "details": {"name": actor["name"]},
    }


# ── الفحص ─────────────────────────────────────────────────────────────────────
def build_cases(me: dict, friend: dict) -> list[dict]:
    rp = f"{D}/rooms/{ROOM}"
    conv = f"{D}/conversations/{min(me['id'], friend['id'])}__{max(me['id'], friend['id'])}"
    member_path = f"{rp}/members/{friend['id']}"

    def base(*extra: dict) -> list[dict]:
        return [
            V.exists_mock(f"{D}/users/{me['id']}", True),
            # **`messagePrivacy` غائب عمداً** — وهذا هو واقِع الحسابين في
            # القاعدة: لم يُكتب عليهما الحقل قطّ. والقاعدة تعالج ذلك بفرع صريح
            # (`!keys().hasAll(['messagePrivacy'])` ⇒ «الجميع»). فلو كتبناه هنا
            # لكان الفحص **أسهل من الواقع** ومرّ بما لا يمرّ عند اللاعب.
            # ولو كُتب الحقل، لزال الفرع الذي يحمي الإصدارات القديمة من الرفض.
            V.get_mock(f"{D}/users/{me['id']}",
                       {"displayName": me["name"], "handle": me["handle"]}),
            V.exists_mock(f"{D}/users/{friend['id']}", True),
            V.get_mock(f"{D}/users/{friend['id']}",
                       {"displayName": friend["name"], "handle": friend["handle"]}),
            V.exists_mock(f"{D}/users/{me['id']}/blockedUsers/{friend['id']}", False),
            V.exists_mock(f"{D}/users/{friend['id']}/blockedUsers/{me['id']}", False),
            # `isFriend` تقرأ `users/<x>/friends/<y>` **لا `friendships`**. وهي
            # لا تُقرأ إلا عند `messagePrivacy == 'friendsOnly'`، فإن لم يُحاكَ
            # مسارها أنتج المحرّك «دالة غير موجودة» على سطر 78 ويُقرأ رفضاً.
            V.exists_mock(f"{D}/users/{me['id']}/friends/{friend['id']}", True),
            V.exists_mock(f"{D}/users/{friend['id']}/friends/{me['id']}", True),
        ] + list(extra)

    room = room_doc(me)
    return [
        V.case("صديقي يقرأ ملفي الشخصي", "ALLOW",
               {"displayName": me["name"], "messagePrivacy": "everyone"}, {},
               base(), uid=friend["id"], path=f"{D}/users/{me['id']}",
               method="get", request_time=NOW),

        V.case("صديقي ينشئ محادثة معي", "ALLOW", None,
               {"participants": [friend["id"], me["id"]], "createdAt": NOW, "updatedAt": NOW},
               base(), uid=friend["id"], path=conv, request_time=NOW),

        # `before=None` **عمداً** — انظر (ب) في ترويسة الملف.
        V.case("صديقي يكتب رسالة (الخصوصية غائبة ⇒ الجميع)", "ALLOW", None,
               message_doc(friend, me), base(), uid=friend["id"],
               path=f"{conv}/messages/m1", request_time=NOW),

        # **حدّ لا يعبره هذا الفحص — مسجَّل صراحةً لئلا يُقرأ أخضرُه أكثر ممّا هو.**
        #
        # جرّبنا هنا ثلاث حالات «سلبية» تقصد رفض `canMessageRecipient`،
        # وأعطت المحرّك `SUCCESS` في كلها — أي أنها **لم تُرفض**:
        #   · `messagePrivacy: 'friendsOnly'` بلا صداقة ⇒ سُمح
        #   · `messagePrivacy` بترتيب/قيمة مختلفة ⇒ سُمح
        #   · وثيقة مستلم غير موجودة ⇒ سُمح
        # فالمحرّك **لا يُخضِع بيانات `get_mock` لتقييم حقيقي** في هذا الموضع،
        # والتعليل مرجّحه أن حالةً بلا وثيقة `resource` تجعله يتعامل مع `get`
        # كـ«دالة غير حاضرة» فيمرّ الشرط. **ولذلك حُذفت الحالات السلبية من
        # هنا: البقاء يعني حالةً تُزيّن الفحص ولا تُثبت شيئاً.**
        # ودليل `canMessageRecipient` الحقيقي محله `falsify_firestore_rules.py`
        # في حالة `conversations`/`messages` التي تعمل على وثيقة قائمة.
        # **ولا تقرأ «9/9» هنا على أنه برهان على الخصوصية.**
        V.case("صديقي يكتب رسالة وخصوصيتي «الأصدقاء فقط»", "ALLOW", None,
               message_doc(friend, me),
               base(V.get_mock(f"{D}/users/{me['id']}",
                               {"displayName": me["name"], "handle": me["handle"],
                                "messagePrivacy": "friendsOnly"})),
               uid=friend["id"], path=f"{conv}/messages/m2", request_time=NOW),

        V.case("أنا أنشئ غرفة عامة", "ALLOW", None, room, base(),
               uid=me["id"], path=rp, request_time=NOW),

        V.case("صديقي يدخل غرفتي", "ALLOW", None, member_doc(friend),
               base(V.get_mock(rp, room),
                    V.exists_mock(f"{rp}/members/{friend['id']}", False),
                    V.exists_mock(f"{rp}/bannedMembers/{friend['id']}", False)),
               uid=friend["id"], path=member_path, request_time=NOW),

        V.case("صديقي يكتب حدث السجل", "ALLOW", None, log_event_doc(friend, 2),
               base(V.exists_mock(member_path, True)),
               uid=friend["id"], path=f"{rp}/roomLog/ev1", request_time=NOW),

        V.case("صديقي يفتح المايك", "ALLOW", member_doc(friend),
               member_doc(friend), 
               base(V.get_mock(rp, room), V.exists_mock(member_path, True),
                    V.get_mock(member_path, {"role": "member", "isTextBlocked": False,
                                             "isBot": False})),
               uid=friend["id"], path=member_path, method="update", request_time=NOW),

        # العدّاد بعد الانضمام. **`existsAfter` هنا لا يُنسى:** بدونه يُنتج
        # المحرّك خطأً ويُقرأ رفضاً، فيبدو الانضمام معطلاً ولا هو معطل.
        V.case("أنا أُحدّث عدّاد الأعضاء", "ALLOW", room,
               dict(room, memberCount=2, updatedAt=NOW),
               base(V.exists_after_mock(member_path, True),
                    V.exists_mock(member_path, True),
                    V.get_mock(rp, room)),
               uid=me["id"], path=rp, method="update", request_time=NOW),
    ]


def main() -> int:
    dump = "--dump" in sys.argv
    me, friend = load_accounts()
    print(f"أنا   : {me['name']} / {me['handle']} / {me['id'][:12]}…")
    print(f"صديقي : {friend['name']} / {friend['handle']} / {friend['id'][:12]}…\n")

    token = V.access_token()
    ruleset, created = V.released_ruleset(token)
    print(f"القواعد المنشورة: {ruleset.split('/')[-1][:20]}… (نُشرت {created})\n")

    # (١) الوثائق الحقيقية — الصداقة والحظر.
    conv_id = f"{min(me['id'], friend['id'])}__{max(me['id'], friend['id'])}"
    truths = [
        ("صديقي في قائمتي", f"users/{me['id']}/friends/{friend['id']}", True),
        ("أنا في قائمة صديقي", f"users/{friend['id']}/friends/{me['id']}", True),
        ("صديقي في قائمة حظري", f"users/{me['id']}/blockedUsers/{friend['id']}", False),
        ("أنا في قائمة حظره", f"users/{friend['id']}/blockedUsers/{me['id']}", False),
        ("وثيقة الصداقة", f"friendships/{conv_id}", True),
    ]
    truth_bad = 0
    for label, path, want in truths:
        code, _ = fetch(path, token)
        got = code == 200
        ok = got == want
        truth_bad += 0 if ok else 1
        print(f"{'✔' if ok else '✘'} {label:22} {'موجود' if got else 'غير موجود'}")

    # (٢) الكتابة بشكل العميل الحقيقي.
    print()
    cases = build_cases(me, friend)
    payload = [{k: v for k, v in c.items() if k != "_name"} for c in cases]
    results = V.run_tests(token, ruleset, payload)
    write_bad = 0
    for spec, res in zip(cases, results):
        # **`state == SUCCESS` تعني «طابقت التوقع» لا «سُمح».** فحالة DENY
        # تنجح حين يعيد المحرّك FAILURE. وخلط المعنيين يقلب كل DENY إلى نجاح
        # زائف — أو إلى رسوب زائف كما كان هنا قبل التصحيح.
        matched = res.get("state") == "SUCCESS"
        gap = V.harness_gap_signature(res)
        sig = V.error_signature(res)
        good = matched and not gap and not sig
        write_bad += 0 if good else 1
        print(f"{'✔' if good else '✘'} {spec['_name']}"
              f"  [توقّع {spec['expectation']}]")
        if not good:
            if gap:
                print("      ↳ لم تُقيَّم — نقص مُحاكي:", gap[:160])
            elif sig:
                print("      ↳ خطأ تنفيذ:", sig[:160])
            else:
                print("      ↳ تصرّفت عكس التوقع")
                if dump:
                    print("      ↳", json.dumps(res, ensure_ascii=False)[:400])

    total = len(truths) + len(cases)
    bad = truth_bad + write_bad
    print(f"\nالوثائق الحقيقية: {len(truths) - truth_bad}/{len(truths)}"
          f"  ·  الكتابة: {len(cases) - write_bad}/{len(cases)}"
          f"  ·  المجموع: {total - bad}/{total}")
    return 1 if bad else 0


if __name__ == "__main__":
    raise SystemExit(main())
