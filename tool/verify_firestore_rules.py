#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""يتحقق من قواعد Firestore بمحرّك القواعد نفسه (Rules API) لا بالقراءة.

**لماذا؟** «القواعد تسمح بهذه الكتابة» دعوى لا تُثبت بقراءة عين. المحرّك هو
المرجع، و`projects:test` يُشغّله فعلاً ويُعيد ALLOW/DENY مع رسائل التشخيص.

يفحص **العقد بين العميل والقواعد**: كل كتابة يقوم بها `firestore_rooms_repository`
يجب أن تُقبل، وإلا فالميزة معطّلة صامتة عند المستخدم (استثناء `permission-denied`
لا يظهر في أي سجل خادمي). التغطية: وثيقة الغرفة + مجموعاتها الفرعية
(`members` · `moderationStates` · `joinRequests` · `bannedMembers`) — كل مسار
كتابة في العميل، مع ضمانات سلبية تقابل كل سماح.

الاستعمال:
    python tool/verify_firestore_rules.py                    # القواعد **المنشورة**
    python tool/verify_firestore_rules.py --rules firestore.rules   # الملف المحلي بلا نشر
    python tool/verify_firestore_rules.py --diff             # هل الملف مطابق للمنشور؟
    python tool/verify_firestore_rules.py --json             # ردّ المحرّك الخام

والتكذيب في `tool/falsify_firestore_rules.py`: يُعطّل كل إصلاح وحده ويتوقّع
أن تحمرّ الحالات التي تغطّيه **بالضبط**.
"""
from __future__ import annotations

import argparse
import json
import os
import shutil
import subprocess
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PROJECT = "game-planet-20e91"
ROOM = "R1"
OWNER = "owner1"
SUCCESSOR = "p2"
DOCS = "/databases/(default)/documents"
ROOM_PATH = f"{DOCS}/rooms/{ROOM}"
KNOCKER = "p3"
USER = "user1"
PEER = "peer1"
CONV = "c1"
CONV_PATH = f"{DOCS}/conversations/{CONV}"
ADMIN = "admin1"
VICTIM = "victim1"
# بصمة جهاز بصيغة الإنتاج (`sha256` لمعرّف الجهاز — ٦٤ خانة ست عشرية).
DEVICE = "9f2c" * 16
DEVICE_PATH = f"{DOCS}/adminDevices/{DEVICE}"

PASS = 0
FAIL = 0


def ok(msg: str) -> None:
    global PASS
    PASS += 1
    print(f"  [OK]   {msg}")


def bad(msg: str) -> None:
    global FAIL
    FAIL += 1
    print(f"  [FAIL] {msg}")


def _refresh_access_token() -> None:
    """يُجدّد رمز الوصول عبر الـCLI: أي أمر `firebase` يجدّده.

    **ولماذا هذا داخل الأداة؟** لأن انتهاء الرمز كان يُنتج رسالة قصيرة وخروجاً،
    فتُقرأ «لا فشل» عند من يستدعي الأداة آلياً (المكذّب) — أي صمتٌ يبدو نجاحاً.
    والتجديد التلقائي يُزيل السبب بدل أن يُحسّن الرسالة.
    """
    for executable in ("firebase", "firebase.cmd"):
        found = shutil.which(executable)
        if not found:
            continue
        try:
            subprocess.run(
                [found, "projects:list"],
                capture_output=True, text=True, timeout=180,
            )
        except Exception:
            # فشل التجديد ليس خطأً هنا: القارئ أدناه يقرّر ويُبلغ بوضوح.
            pass
        return


def access_token() -> str:
    path = Path(os.path.expanduser("~/.config/configstore/firebase-tools.json"))
    if not path.exists():
        raise SystemExit("لا يوجد تخزين اعتماد لـ firebase-tools. نفّذ: firebase login")

    def read_tokens() -> dict:
        return json.loads(path.read_text(encoding="utf-8")).get("tokens", {})

    tokens = read_tokens()
    token = tokens.get("access_token")
    expires_at = int(tokens.get("expires_at") or 0)
    # هامش دقيقتين: الفحص يستغرق وقتاً، فرُفض الرمز على وشك الانتهاء.
    if not token or expires_at < time.time() * 1000 + 120_000:
        _refresh_access_token()
        tokens = read_tokens()
        token = tokens.get("access_token")
        expires_at = int(tokens.get("expires_at") or 0)
    if not token or expires_at < time.time() * 1000:
        raise SystemExit(
            "رمز الوصول منتهٍ ولم يُجدَّد تلقائياً. نفّذ يدوياً: firebase projects:list"
        )
    return token


def api(token: str, url: str, body: dict | None = None) -> dict:
    request = urllib.request.Request(
        url,
        data=json.dumps(body).encode("utf-8") if body is not None else None,
        headers={
            "Authorization": f"Bearer {token}",
            "Content-Type": "application/json",
        },
        method="POST" if body is not None else "GET",
    )
    try:
        with urllib.request.urlopen(request, timeout=120) as response:
            return json.load(response)
    except urllib.error.HTTPError as error:
        detail = error.read().decode("utf-8", errors="replace")
        raise SystemExit(f"فشل استدعاء Rules API ({error.code}) على {url}:\n{detail}")


def released_ruleset(token: str) -> tuple[str, str]:
    """يُعيد (اسم مجموعة القواعد المنشورة، وقت إنشائها)."""
    releases = api(token, f"https://firebaserules.googleapis.com/v1/projects/{PROJECT}/releases")
    for release in releases.get("releases", []):
        if release["name"].endswith("/releases/cloud.firestore"):
            name = release["rulesetName"]
            ruleset = api(token, f"https://firebaserules.googleapis.com/v1/{name}")
            return name, ruleset.get("createTime", "?")
    raise SystemExit("لا توجد مجموعة قواعد منشورة لـ cloud.firestore")


def ruleset_source(token: str, ruleset_name: str) -> str:
    """يُعيد نصّ مجموعة القواعد المنشورة.

    **لماذا نقرأ المنشور لا ملفّنا؟** «ملفّي يقول كذا» لا يُثبت ما يعمل على
    الخادم: قد يكون الملف أقدم من المنشور (أو العكس)، فينقلب التشخيص كله.
    المقارنة بين الاثنين هي التي تُثبت أن الملف مرآة صادقة.
    """
    ruleset = api(token, f"https://firebaserules.googleapis.com/v1/{ruleset_name}")
    files = ruleset.get("source", {}).get("files", [])
    return "\n".join(file.get("content", "") for file in files)


def compare_with_local(token: str, ruleset_name: str, local_path: str) -> int:
    """يقارن الملف المحلي بالمنشور سطراً بسطر."""
    local = Path(local_path).read_text(encoding="utf-8")
    deployed = ruleset_source(token, ruleset_name)

    local_lines = local.replace("\r\n", "\n").split("\n")
    deployed_lines = deployed.replace("\r\n", "\n").split("\n")

    print(f"  الملف المحلي : {len(local_lines)} سطراً · {len(local)} حرفاً")
    print(f"  المنشور      : {len(deployed_lines)} سطراً · {len(deployed)} حرفاً")

    if local.replace("\r\n", "\n").strip() == deployed.replace("\r\n", "\n").strip():
        ok("الملف المحلي **مطابق** للمنشور — فهو مرآة صادقة لما يعمل على الخادم")
        return 0

    bad("الملف المحلي **مختلف** عن المنشور — التشخيص على الملف لا ينطبق على الإنتاج")
    import difflib

    diff = list(
        difflib.unified_diff(
            deployed_lines, local_lines,
            fromfile="المنشور", tofile="المحلي", lineterm="", n=1,
        )
    )
    for line in diff[:60]:
        print(f"    {line}")
    if len(diff) > 60:
        print(f"    … و{len(diff) - 60} سطراً آخر")
    return 1


def create_ruleset(token: str, source: str, label: str) -> str:
    """ينشئ مجموعة قواعد من ملف محلي (بلا نشر) لتُختبر قبل النشر."""
    created = api(
        token,
        f"https://firebaserules.googleapis.com/v1/projects/{PROJECT}/rulesets",
        {"source": {"files": [{"name": label, "content": source}]}},
    )
    return created["name"]


def run_tests(token: str, ruleset_name: str, cases: list[dict]) -> list[dict]:
    result = api(
        token,
        f"https://firebaserules.googleapis.com/v1/{ruleset_name}:test",
        {"testSuite": {"testCases": cases}},
    )
    return result.get("testResults", [])


def created_room(**overrides) -> dict:
    """وثيقة غرفة **كما ينشئها العميل فعلاً** (`create` في المستودع).

    **لماذا لا نبتكر وثيقة مريحة؟** لأن الحقول الغائبة تُغيّر النتيجة: القواعد
    تفحص `resource.data.keys().hasAll([...])` وتسمح بإضافة مفتاح جديد. وثيقة
    «كاملة» مصطنعة تُخفي عطلاً يظهر على غرفة حقيقية أنشأها العميل للتوّ
    (بلا `forcedSpectatorIds` ولا `lastModerationEvent` ولا `isGameActive`).
    """
    base = {
        "name": "غرفة سعد",
        "type": "voiceTable",
        "ownerId": OWNER,
        "ownerDisplayName": "سعد",
        "topic": "",
        "privacy": "public",
        "requiresKnock": False,
        "accessMode": "knock",
        "memberCount": 1,
        "muteAllMembers": False,
        "blockAllText": False,
        "createdAt": "2026-09-01T00:00:00Z",
        "updatedAt": "2026-09-01T00:00:00Z",
    }
    base.update(overrides)
    return base


NEW_TIME = "2026-09-15T00:01:00Z"


def event(event_type: str, *, details=None, member_id="p2", member_name="محمد") -> dict:
    """حدث إشراف **بالشكل الذي يكتبه العميل**.

    `RoomModerationEvent.toData()` تُدرج `details` **دائماً** (افتراضها خريطة
    فارغة)، فكل حدث يكتبه العميل يحمل المفتاح. وهذا هو جذر العطل: القاعدة
    كانت تسمح بأربعة مفاتيح فقط.
    """
    written = {
        "id": "evt-1",
        "type": event_type,
        "memberId": member_id,
        "memberDisplayName": member_name,
        "details": details if details is not None else {},
    }
    return written


def auth_context(uid: str) -> dict:
    """سياق المصادقة كما يفهمه المحرّك.

    **`token` إلزامي وإن لم تستعمله أي قاعدة ناجحة.** مسار `isAdmin()`
    التمهيدي يقرأ `request.auth.token.keys()`، وغياب `token` يُنتج **خطأً**
    في المحرّك — والمحرّك يُبلّغ عن الخطأ كرفض. النتيجة: حالة كان يجب أن
    تُقبل تظهر «مرفوضة» لسبب لا علاقة له بالقواعد، فتبدو القواعد معطوبة
    أكثر مما هي. لذلك نُمرّر دائماً سياقاً كاملاً.

    البريد **محايد عمداً**: لو استُعمل بريد من قائمة `isAdmin()` التمهيدية
    لصار `isAdmin()` صحيحاً، ولانقلب الضمان السلبي (غير المالك) إلى سماح
    زائف — أي أننا نُفسد الحالة المضادّة بالحالة المُثبتة.
    """
    return {
        "uid": uid,
        "token": {
            "sub": uid,
            "email": "tester@example.com",
            "email_verified": True,
            "firebase": {"sign_in_provider": "password"},
        },
    }


def exists_mock(path: str, value: bool) -> dict:
    return {"function": "exists", "args": [{"exactValue": path}], "result": {"value": value}}


def get_mock(path: str, data: dict) -> dict:
    # **شكل المخزون المُحاكى:** `get()` في القواعد يُعيد **مورداً** لا بيانات
    # مجرّدة، فالقاعدة تقرأ `.data.ownerId`. لذلك يجب أن يكون
    # `result.value = {"data": {...}}`؛ و`{"value": {...}}` مباشرةً يُنتج
    # «Property data is undefined» فيبدو كل اختبار مرفوضاً لسبب خاطئ.
    return {"function": "get", "args": [{"exactValue": path}], "result": {"value": {"data": data}}}


def exists_after_mock(path: str, value: bool) -> dict:
    """مُحاكاة `existsAfter` (حالة ما **بعد** الطلب).

    **مُتحقَّق منه:** المحرّك يقبل `"function": "existsAfter"` فعلاً، فمسارا
    الانضمام والمغادرة صارا قابلين للإثبات بعد أن كانا `SKIP`. لا تفترض أن
    دالةً «لا تُحاكى» قبل أن تجرّب الاسم نفسه.
    """
    return {"function": "existsAfter", "args": [{"exactValue": path}], "result": {"value": value}}


def get_after_mock(path: str, data: dict) -> dict:
    """مُحاكاة `getAfter` — نفس منطق `get` لكن على حالة ما بعد الطلب."""
    return {"function": "getAfter", "args": [{"exactValue": path}], "result": {"value": {"data": data}}}


def case(
    name: str,
    expectation: str,
    before: dict | None,
    after: dict,
    mocks: list[dict],
    uid: str = OWNER,
    path: str | None = None,
    request_time: str = NEW_TIME,
    method: str | None = None,
    signed_out: bool = False,
) -> dict:
    """يبني حالة اختبار بالشكل الذي يفهمه المحرّك.

    **الشكل ليس بديهياً — استُخرج من مخطط الـ API نفسه** (`$discovery/rest`)
    ومن تجربة على المحرّك، لأن الخطأ في الشكل يجعل كل حالة «مرفوضة» لسبب
    خاطئ لا علاقة له بالقواعد:
      * `TestCase.resource` = الوثيقة **قبل** الطلب، **مغلَّفة** في `{"data": …}`
        (`resource.data`). بلا الغلاف: «Property data is undefined».
      * `request.resource.data` = الوثيقة **بعد** الطلب، بنفس الغلاف.
      * مخرجات `get()` في `functionMocks` تُغلَّف كذلك في `{"data": …}`.
      * `request.auth.token` يجب أن يوجد (انظر `auth_context`).
      * **`request.time` يجب أن يوجد أيضاً** (`"time": …`) وإلا كان **غير معرَّف**
        فتُخطئ أي قاعدة تقارنه (`joinedAt == request.time`) ويُبلَّغ عن الخطأ
        كرّفض. نُمرّره دائماً لأن الطلب الحقيقي يحمل وقتاً دائماً.
      * **`before = None` تعني إنشاء وثيقة جديدة**: نحذف `resource` فيصير الطلب
        `create` لا `update` — وهذا ما تفرّقه القواعد (`allow create` مقابل
        `allow update`)، فتمريره كـ`update` يفحص القاعدة الخطأ.
      * **الطوابع الزمنية تُكتب كنصّ RFC3339**، والمحرّك يفهمها `timestamp`
        (مُتحقَّق منه بالمسبار) — فالكتابة كنصّ عادي ليست تسامحاً.
      * **`method` الصريح للقراءة (`get`/`list`):** القراءة **لا** تحمل
        `request.resource` (لا وثيقة «بعد»)، وتمريرها يفحص قاعدة كتابة. ولذلك
        نُسقط `request.resource` عند `get`/`list`/`delete` — وإلا لكان اختبار
        قراءة يفحص `allow create` صامتاً.
      * **و`list` مسارها مسار وثيقة لا مسار مجموعة** (مُتحقَّق منه بالمسبار):
        المحرّك يستنتج العملية من `method` وحدها، فمسار المجموعة لا يطابق
        كتلة المجموعة بل يسقط على `match /{document=**}` ⇒ رفض عام، ويبدو
        الضمان السلبي ناجحاً لسبب لا علاقة له بالسلطة.
      * **`signed_out`**: القراءة في شاشة البداية تسبق تسجيل الدخول، فالسياق
        بلا مصادقة حالة حقيقية لا حالة مصطنعة.
    """
    if method is None:
        method = "create" if before is None else "update"
    # `request.resource` = الوثيقة بعد الطلب، وهي موجودة في `create`/`update`
    # **وحدهما**. القراءة بلا وثيقة، والحذف بلا وثيقة «بعد». وتمريرها حيث لا
    # توجد يفحص قاعدة كتابة بدل قاعدة القراءة/الحذف — أي اختبارٌ للحالة الخطأ.
    has_body = method in ("create", "update")
    request: dict = {
        "auth": None if signed_out else auth_context(uid),
        "method": method,
        "path": path or ROOM_PATH,
        "time": request_time,
    }
    if has_body:
        request["resource"] = {"data": after}
    spec = {
        "expectation": expectation,
        "request": request,
        "functionMocks": mocks,
        "_name": name,
    }
    if before is not None:
        spec["resource"] = {"data": before}
    return spec


def room_mocks(
    before: dict, uid: str, *, successor: str | None = None, member_before: bool = False,
) -> list[dict]:
    """مُحاكيات كاملة لكل مسار تمرّ به القاعدة.

    **والكمال هو المقصود:** أي `exists`/`get` تستدعيه القاعدة ولا نجده هنا
    يُنتج **خطأً** في المحرّك، والمحرّك يُبلّغ عن الخطأ **كرّفض**. فحالة كان
    يجب أن تُقبل تظهر «مرفوضة» لسبب لا علاقة له بالقواعد، وضمان سلبي «ينجح»
    لسبب تقني لا لسلطة. لذلك نُحاكي كل قراءة نعرف أن القاعدة تصلها.
    """
    mocks = [
        get_mock(ROOM_PATH, before),
        exists_mock(f"{DOCS}/users/{uid}", False),
        # **`exists(members/{uid})` صار يُقرأ في كل تعديل على وثيقة الغرفة:**
        # `isSelfJoinOrLeaveCounterUpdate` يسأل «هل كنتَ عضواً قبل الطلب؟»،
        # و`isSafeMemberPhoneAudioUpdate` يسأل نفس السؤال عبر `isRoomMember`.
        # و`member_before` هو الجواب: العضو المغادر `True`، والمنضمّ الجديد
        # `False`. وترك المسار بلا مُحاكي كان يُنتج خطأً يُقرأ رفضاً.
        exists_mock(f"{DOCS}/rooms/{ROOM}/members/{uid}", member_before),
    ]
    # وثيقة **مالك الغرفة** غير موجودة ⇒ `roomAllowsJoin` تُقصّر الدائرة إلى
    # صحيح، و`isFriend` لا تُستدعى أصلاً. ونُحاكي `get` أيضاً لا `exists`
    # وحدها: `let ownerProfile = userDocument(ownerId)` قد يُقيَّم قبل الشرط
    # الذي يُقصّر الدائرة، فتركه بلا مُحاكي يُنتج خطأً يُقرأ رفضاً.
    if uid != OWNER:
        mocks.append(exists_mock(f"{DOCS}/users/{OWNER}", False))
        mocks.append(get_mock(f"{DOCS}/users/{OWNER}", {}))
    if successor:
        # `isHumanRoomMember` — يحتاجها نقل الملكية، وهي تفحص الوجود ثم `isBot`.
        mocks.append(exists_mock(f"{DOCS}/rooms/{ROOM}/members/{successor}", True))
        mocks.append(get_mock(f"{DOCS}/rooms/{ROOM}/members/{successor}",
                              {"isBot": False, "role": "member"}))
    return mocks


def knocker_mocks(before: dict, uid: str) -> list[dict]:
    """مُحاكيات مسار الدقّ: وجود العضوية، والحجب، والحظر — كلها نافية.

    كل واحدة منها شرط في `allow create` لـ`joinRequests` ولباب الغرفة، وترك
    أيّها بلا مُحاكي يُنتج خطأً يُقرأ رفضاً فتبدو القاعدة أضيق مما هي.
    """
    return room_mocks(before, uid) + [
        exists_mock(f"{DOCS}/rooms/{ROOM}/bannedMembers/{uid}", False),
        exists_mock(f"{DOCS}/users/{OWNER}/blockedUsers/{uid}", False),
        exists_mock(f"{DOCS}/users/{uid}/blockedUsers/{OWNER}", False),
    ]


def user_document(**overrides) -> dict:
    """وثيقة مستخدم **كما يكتبها العميل** (`saveProfile` في `user_profile_repository`).

    وهذه الحقول بالضبط هي ما يحتاجه قرار الصلاحية: باب التحديث الذاتي في
    `users/{userId}` بلا قائمة حقول، فأي حقل يكتبه العميل يصبح — إن لم نُدرجه —
    إما ممنوعاً صامتاً، أو (وهو الأخطر) مسموحاً **لبعض الحقول التي لا يجب أن
    يكتبها المستخدم أصلاً** مثل `role`.
    """
    base = {
        "email": "user@example.com",
        "displayName": "سعد",
        "handle": "@saad",
        "gender": "male",
        "birthDate": "1990-01-01T00:00:00Z",
        "bio": "",
        "presence": "online",
        "country": "SA",
        "joinedAt": "2026-09-01T00:00:00Z",
        "messagePrivacy": "everyone",
        "roomJoinPrivacy": "everyone",
        "updatedAt": "2026-09-01T00:00:00Z",
    }
    base.update(overrides)
    return base


def admin_mocks(admin_id: str = ADMIN) -> list[dict]:
    """`isAdmin()` تفحص الوجود ثم `role == 'admin'` على وثيقة المستخدم."""
    return [
        exists_mock(f"{DOCS}/users/{admin_id}", True),
        get_mock(f"{DOCS}/users/{admin_id}", {"role": "admin"}),
    ]


def build_cases() -> list[dict]:
    """كل كتابة يقوم بها العميل على **وثيقة الغرفة**، لا عيّنة منها.

    المصدر: `firestore_rooms_repository.dart` (الأصناف الحقيقية فقط؛
    `InMemoryRoomsRepository` لا يمسّ Firestore). التعداد الكامل مقصود:
    العطل الذي نبحث عنه صامت (`permission-denied` لا يظهر في أي سجل خادمي)،
    فلا سبيل لاكتشافه إلا بفحص كل مسار كتابة.
    """
    cases = []

    # ── انضمام ومغادرة (يغطّيهما isSelfJoinOrLeaveCounterUpdate) ──────────
    #    `existsAfter` يقرأ حالة ما **بعد** الطلب. نحاول مُحاكاته صراحةً:
    #    إن قبله المحرّك صار المسار مُثبتاً، وإن رفضه فالنتيجة `SKIP` صريحة
    #    لا نجاح زائف — وهذا الفرق بين أداة تُخبرك بالحقيقة وأخرى تُطمئنك كذباً.
    before = created_room()
    cases.append(case(
        "join: memberCount +1",
        "ALLOW", before, {**before, "memberCount": 2, "updatedAt": NEW_TIME},
        room_mocks(before, SUCCESSOR) + [
            exists_after_mock(f"{DOCS}/rooms/{ROOM}/members/{SUCCESSOR}", True),
        ],
        uid=SUCCESSOR,
    ))
    cases.append(case(
        "leave: memberCount -1",
        "ALLOW", {**before, "memberCount": 3}, {**before, "memberCount": 2, "updatedAt": NEW_TIME},
        room_mocks({**before, "memberCount": 3}, SUCCESSOR, member_before=True) + [
            exists_after_mock(f"{DOCS}/rooms/{ROOM}/members/{SUCCESSOR}", False),
        ],
        uid=SUCCESSOR,
    ))

    # ── دقّ الباب: يكتبه **الداقّ** لا المالك، على غرفة خاصة ────────────────
    #    الشرط `privacy == 'private'` ليس تفصيلاً: هو الفرع نفسه في
    #    `requestToJoin` الذي يقرّر الدقّ بدل الدخول.
    private_room = created_room(privacy="private", requiresKnock=True)
    cases.append(case(
        "knock: joinRequestKnocked + details{name}",
        "ALLOW", private_room,
        {**private_room, "updatedAt": NEW_TIME,
         "lastModerationEvent": event("joinRequestKnocked", details={"name": "محمد"})},
        knocker_mocks(private_room, "p2"), uid="p2",
    ))

    # ── إشراف المالك ──────────────────────────────────────────────────────
    cases.append(case(
        "kick: memberKicked (details فارغة)",
        "ALLOW", {**before, "memberCount": 3},
        {**before, "memberCount": 2, "updatedAt": NEW_TIME,
         "lastModerationEvent": event("memberKicked")},
        room_mocks({**before, "memberCount": 3}, OWNER),
    ))
    cases.append(case(
        "ban: memberBanned",
        "ALLOW", {**before, "memberCount": 3},
        {**before, "memberCount": 2, "updatedAt": NEW_TIME,
         "lastModerationEvent": event("memberBanned")},
        room_mocks({**before, "memberCount": 3}, OWNER),
    ))
    cases.append(case(
        "spectator on: spectatorEnabled + forcedSpectatorIds",
        "ALLOW", before,
        {**before, "forcedSpectatorIds": ["p2"], "updatedAt": NEW_TIME,
         "lastModerationEvent": event("spectatorEnabled")},
        room_mocks(before, OWNER),
    ))
    cases.append(case(
        "spectator off: spectatorDisabled + forcedSpectatorIds",
        "ALLOW", {**before, "forcedSpectatorIds": ["p2", "p3"]},
        {**before, "forcedSpectatorIds": ["p3"], "updatedAt": NEW_TIME,
         "lastModerationEvent": event("spectatorDisabled")},
        room_mocks({**before, "forcedSpectatorIds": ["p2", "p3"]}, OWNER),
    ))
    cases.append(case(
        "transferOwnership: ownerId + forcedSpectatorIds",
        "ALLOW", before,
        {**before, "ownerId": SUCCESSOR, "ownerDisplayName": "محمد",
         "forcedSpectatorIds": [], "updatedAt": NEW_TIME,
         "lastModerationEvent": event("ownershipTransferred",
                                      member_id=SUCCESSOR, member_name="محمد")},
        room_mocks(before, OWNER, successor=SUCCESSOR),
    ))
    cases.append(case(
        "updatePrivacy: private",
        "ALLOW", before,
        {**before, "privacy": "private", "requiresKnock": True, "accessMode": "knock",
         "updatedAt": NEW_TIME,
         "lastModerationEvent": event("privacyMadePrivate", member_id="", member_name="")},
        room_mocks(before, OWNER),
    ))
    cases.append(case(
        "updatePrivacy: public",
        "ALLOW", {**before, "privacy": "private", "requiresKnock": True},
        {**before, "privacy": "public", "requiresKnock": False, "accessMode": "knock",
         "updatedAt": NEW_TIME,
         "lastModerationEvent": event("privacyMadePublic", member_id="", member_name="")},
        room_mocks({**before, "privacy": "private", "requiresKnock": True}, OWNER),
    ))
    cases.append(case(
        "setRoomPolicy: muteAllMembers",
        "ALLOW", before, {**before, "muteAllMembers": True, "updatedAt": NEW_TIME},
        room_mocks(before, OWNER),
    ))
    cases.append(case(
        "updateGameActive",
        "ALLOW", before, {**before, "isGameActive": True, "updatedAt": NEW_TIME},
        room_mocks(before, OWNER),
    ))
    cases.append(case(
        "updateTopic",
        "ALLOW", before, {**before, "topic": "موضوع", "updatedAt": NEW_TIME},
        room_mocks(before, OWNER),
    ))

    # ── ضمانات سلبية: يجب أن تبقى مرفوضة بعد الإصلاح ──────────────────────
    #    (لو أصلحنا القواعد بتوسيع ساذج لصار أحدها مسموحاً — وهذا ما نمنعه)
    cases.append(case(
        "NEGATIVE: غير المالك لا يطرد",
        "DENY", {**before, "memberCount": 3},
        {**before, "memberCount": 2, "updatedAt": NEW_TIME,
         "lastModerationEvent": event("memberKicked")},
        room_mocks({**before, "memberCount": 3}, "intruder"), uid="intruder",
    ))
    cases.append(case(
        "NEGATIVE: غير المالك لا يغيّر الخصوصية",
        "DENY", before,
        {**before, "privacy": "private", "requiresKnock": True, "accessMode": "knock",
         "updatedAt": NEW_TIME,
         "lastModerationEvent": event("privacyMadePrivate", member_id="", member_name="")},
        room_mocks(before, "intruder"), uid="intruder",
    ))
    cases.append(case(
        "NEGATIVE: عضو عادي لا يفرض قائمة المتفرجين",
        "DENY", before,
        {**before, "forcedSpectatorIds": ["p2"], "updatedAt": NEW_TIME},
        room_mocks(before, "p3"), uid="p3",
    ))
    cases.append(case(
        "NEGATIVE: لا يمكن انتحال حدث إشراف بلا تغيير سلطوي",
        "DENY", before,
        {**before, "updatedAt": NEW_TIME,
         "lastModerationEvent": event("memberKicked", member_id="p9", member_name="ضحية")},
        room_mocks(before, "p3"), uid="p3",
    ))
    cases.append(case(
        "NEGATIVE: لا تُضاف مفاتيح غريبة إلى حدث الإشراف",
        "DENY", {**before, "memberCount": 3},
        {**before, "memberCount": 2, "updatedAt": NEW_TIME,
         "lastModerationEvent": {**event("memberKicked"), "isAdmin": True}},
        room_mocks({**before, "memberCount": 3}, OWNER),
    ))
    cases.append(case(
        "NEGATIVE: نوع حدث غير معروف يُرفض",
        "DENY", {**before, "memberCount": 3},
        {**before, "memberCount": 2, "updatedAt": NEW_TIME,
         "lastModerationEvent": event("totallyMadeUpEvent")},
        room_mocks({**before, "memberCount": 3}, OWNER),
    ))
    #    وضمانات مسار الدقّ الثلاثة: لا دقّ على غرفة عامة (بثّ إعلان للجميع)،
    #    ولا انتحال دقّ باسم غيرك، ولا تهريب حدث إشراف آخر عبر مسار الدقّ.
    cases.append(case(
        "NEGATIVE: لا دقّ على غرفة عامة",
        "DENY", before,
        {**before, "updatedAt": NEW_TIME,
         "lastModerationEvent": event("joinRequestKnocked", details={"name": "محمد"})},
        knocker_mocks(before, "p2"), uid="p2",
    ))
    cases.append(case(
        "NEGATIVE: لا تُنتحل دقّة غيرك",
        "DENY", private_room,
        {**private_room, "updatedAt": NEW_TIME,
         "lastModerationEvent": event("joinRequestKnocked", details={"name": "ضحية"},
                                      member_id="someoneElse", member_name="ضحية")},
        knocker_mocks(private_room, "p2"), uid="p2",
    ))
    cases.append(case(
        "NEGATIVE: مسار الدقّ لا يهرّب حدث طرد",
        "DENY", private_room,
        {**private_room, "updatedAt": NEW_TIME,
         "lastModerationEvent": event("memberKicked")},
        knocker_mocks(private_room, "p2"), uid="p2",
    ))

    # ── مجموعات الغرفة الفرعية ────────────────────────────────────────────
    #    نفس صنف العطل يمكن أن يضربها: كلٌّ منها قاعدة `hasOnly` مستقلة.
    #    ملاحظة: `before`/`after` هنا للوثيقة **الفرعية**، أما مُحاكيات
    #    `get(rooms/…)` فتُبنى من **وثيقة الغرفة** — والخلط بينهما يجعل
    #    `isRoomOwner` كاذبة فتبدو كل حالة مرفوضة.
    room_doc = created_room()

    state_path = f"{ROOM_PATH}/moderationStates/{SUCCESSOR}"
    state_before = {
        "ownerId": OWNER, "isVoiceMutedByOwner": False,
        "isTextBlocked": False, "updatedAt": "2026-09-01T00:00:00Z",
    }
    cases.append(case(
        "moderationStates: المالك يكتم عضواً",
        "ALLOW", state_before,
        {**state_before, "isVoiceMutedByOwner": True, "updatedAt": NEW_TIME},
        room_mocks(room_doc, OWNER), path=state_path,
    ))
    cases.append(case(
        "NEGATIVE: عضو عادي لا يعدّل حالة إشراف غيره",
        "DENY", state_before,
        {**state_before, "isVoiceMutedByOwner": True, "updatedAt": NEW_TIME},
        room_mocks(room_doc, KNOCKER), uid=KNOCKER, path=state_path,
    ))
    cases.append(case(
        "NEGATIVE: لا تُقبل مفاتيح غريبة في حالة الإشراف",
        "DENY", state_before,
        {**state_before, "updatedAt": NEW_TIME, "isAdmin": True},
        room_mocks(room_doc, OWNER), path=state_path,
    ))

    ban_path = f"{ROOM_PATH}/bannedMembers/{SUCCESSOR}"
    ban_doc = {"displayName": "محمد", "handle": "@mohamed", "bannedAt": NEW_TIME}
    cases.append(case(
        "bannedMembers: المالك يحظر عضواً",
        "ALLOW", None, ban_doc, room_mocks(room_doc, OWNER), path=ban_path,
    ))
    cases.append(case(
        "NEGATIVE: عضو عادي لا يحظر أحداً",
        "DENY", None, ban_doc, room_mocks(room_doc, KNOCKER), uid=KNOCKER, path=ban_path,
    ))
    cases.append(case(
        "NEGATIVE: لا تُقبل مفاتيح غريبة في الحظر",
        "DENY", None, {**ban_doc, "bannedBy": OWNER},
        room_mocks(room_doc, OWNER), path=ban_path,
    ))

    knock_path = f"{ROOM_PATH}/joinRequests/{KNOCKER}"
    knock_doc = {
        "requesterName": "محمد", "requesterHandle": "@mohamed",
        "requestedAt": NEW_TIME, "status": "pending",
    }
    cases.append(case(
        "joinRequests: الداقّ يُنشئ طلبه على غرفة خاصة",
        "ALLOW", None, knock_doc, knocker_mocks(private_room, KNOCKER),
        uid=KNOCKER, path=knock_path,
    ))
    cases.append(case(
        "NEGATIVE: لا طلب دقّ على غرفة عامة",
        "DENY", None, knock_doc, knocker_mocks(before, KNOCKER),
        uid=KNOCKER, path=knock_path,
    ))
    cases.append(case(
        "NEGATIVE: لا يُنشئ طلباً باسم غيره",
        "DENY", None, knock_doc,
        knocker_mocks(private_room, KNOCKER) + [
            exists_mock(f"{DOCS}/rooms/{ROOM}/members/{SUCCESSOR}", False),
        ],
        uid=KNOCKER, path=f"{ROOM_PATH}/joinRequests/{SUCCESSOR}",
    ))

    # ── وثيقة العضوية: أهمّ مسار، وله `hasOnly` صارم (١٢ مفتاحاً + الأنواع) ──
    member_doc = {
        "userId": KNOCKER, "displayName": "محمد", "handle": "@mohamed", "role": "member",
        "isBot": False, "isVoiceMutedByOwner": False, "isTextBlocked": False,
        "isGameListener": False, "isGameListenerForcedByOwner": False,
        "voiceConnectionStatus": "connected", "roomConnectionStatus": "connected",
        "joinedAt": NEW_TIME,
    }
    member_path = f"{ROOM_PATH}/members/{KNOCKER}"
    cases.append(case(
        "members: انضمام ذاتي إلى غرفة عامة",
        "ALLOW", None, member_doc,
        knocker_mocks(before, KNOCKER) + [get_after_mock(ROOM_PATH, before)],
        uid=KNOCKER, path=member_path,
    ))
    cases.append(case(
        "NEGATIVE: لا يُنشئ عضوية لغيره",
        "DENY", None, {**member_doc, "userId": SUCCESSOR},
        knocker_mocks(before, KNOCKER) + [
            get_after_mock(ROOM_PATH, before),
            exists_mock(f"{DOCS}/rooms/{ROOM}/members/{SUCCESSOR}", False),
        ],
        uid=KNOCKER, path=f"{ROOM_PATH}/members/{SUCCESSOR}",
    ))
    cases.append(case(
        "NEGATIVE: لا تُقبل وثيقة عضو بمفاتيح غريبة",
        "DENY", None, {**member_doc, "isAdmin": True},
        knocker_mocks(before, KNOCKER) + [get_after_mock(ROOM_PATH, before)],
        uid=KNOCKER, path=member_path,
    ))

    # ── وثيقة المستخدم: باب التحديث الذاتي ────────────────────────────────
    #    الباب الذاتي **بقائمة حقول** (١٣ حقلاً = عقد `saveProfile` الفعلي)،
    #    وباب الإشراف بقائمة أضيق (`['role']` وحدها). والسؤال الأمني هنا:
    #    **هل يستطيع المستخدم كتابة حقل لا يجب أن يكتبه؟** و`role` هو الحقل
    #    الذي يُمنح به الإشراف — و`isAdmin()` تقرأه بالضبط.
    user_path = f"{DOCS}/users/{USER}"
    profile = user_document()

    cases.append(case(
        "users: حفظ الملف الشخصي",
        "ALLOW", profile, {**profile, "displayName": "سعد المحدَّث", "updatedAt": NEW_TIME},
        [], uid=USER, path=user_path,
    ))
    cases.append(case(
        "users: تحديث الحضور",
        "ALLOW", profile,
        {**profile, "presence": "away", "presenceUpdatedAt": NEW_TIME, "updatedAt": NEW_TIME},
        [], uid=USER, path=user_path,
    ))
    # أول حفظ: الوثيقة بلا `joinedAt` فيُكتب `serverTimestamp()` = `request.time`.
    no_joined = {key: value for key, value in profile.items() if key != "joinedAt"}
    cases.append(case(
        "users: أول حفظ يهيّئ joinedAt",
        "ALLOW", no_joined,
        {**no_joined, "joinedAt": NEW_TIME, "updatedAt": NEW_TIME},
        [], uid=USER, path=user_path, request_time=NEW_TIME,
    ))
    # **الضمان الحاسم:** لا يمنح المستخدم نفسه الإشراف.
    cases.append(case(
        "NEGATIVE: المستخدم لا يمنح نفسه role=admin",
        "DENY", profile, {**profile, "role": "admin", "updatedAt": NEW_TIME},
        [], uid=USER, path=user_path,
    ))
    # ومسارات الإشراف الحقيقية تبقى تعمل.
    #    **بلا `updatedAt`**: `admin_center_screen` يكتب `{'role': …}` وحده،
    #    والقاعدة تسمح بـ`hasOnly(['role'])` — فإضافة `updatedAt` هنا كانت
    #    خطأً في الاختبار لا في القواعد، وكانت ستُشخّص عطلاً غير موجود.
    cases.append(case(
        "users: المسؤول يغيّر دور غيره",
        "ALLOW", user_document(),
        user_document(role="admin"),
        admin_mocks(), uid=ADMIN, path=f"{DOCS}/users/{VICTIM}",
    ))
    cases.append(case(
        "NEGATIVE: غير المسؤول لا يغيّر دور غيره",
        "DENY", user_document(),
        user_document(role="admin"),
        [exists_mock(f"{DOCS}/users/{USER}", False)],
        uid=USER, path=f"{DOCS}/users/{VICTIM}",
    ))

    # ── إنشاء وثيقة المستخدم: أول كتابة، وهي الباب الأوسع ────────────────
    #    فرع `create` كان بلا قائمة حقول: شرطان فقط (`uid` و`joinedAt`). أي
    #    أن حساباً جديداً **قبل** أن تُنشأ وثيقته يرسل `create` وفيه
    #    `role: 'admin'` فتقبله القواعد — وهي القيمة نفسها التي تقرؤها
    #    `isAdmin()` هنا ويقرؤها `verifyFirebaseUser` في الـWorker.
    #    و`before=None` هي التي تجعل الطلب `create` لا `update` (انظر `case`).
    cases.append(case(
        "users: إنشاء وثيقة جديدة بالحقول الشرعية",
        "ALLOW", None,
        {**profile, "joinedAt": NEW_TIME, "updatedAt": NEW_TIME},
        [], uid=USER, path=user_path, request_time=NEW_TIME,
    ))
    cases.append(case(
        "NEGATIVE: الإنشاء بـrole=admin مرفوض (رفع صلاحية)",
        "DENY", None,
        {**profile, "role": "admin", "joinedAt": NEW_TIME, "updatedAt": NEW_TIME},
        [], uid=USER, path=user_path, request_time=NEW_TIME,
    ))
    cases.append(case(
        "NEGATIVE: الإنشاء بحقل إشراف آخر مرفوض",
        "DENY", None,
        {**profile, "isAdmin": True, "joinedAt": NEW_TIME, "updatedAt": NEW_TIME},
        [], uid=USER, path=user_path, request_time=NEW_TIME,
    ))
    cases.append(case(
        "NEGATIVE: إنشاء وثيقة باسم مستخدم آخر مرفوض",
        "DENY", None,
        {**profile, "joinedAt": NEW_TIME, "updatedAt": NEW_TIME},
        [], uid=USER, path=f"{DOCS}/users/{VICTIM}", request_time=NEW_TIME,
    ))

    # ── بصمة الجهاز على وثيقة المستخدم ───────────────────────────────────
    #    `setDeviceFingerprint` تكتب **حقلها وحده** (ولذلك `affectedKeys` تساوي
    #    مفتاحاً واحداً)، و`save` تكتبه مع بقية الملف. والخادم يقرؤه لحظة الحظر
    #    ليعرف أي جهاز يُحظر — وبدونه يُحظر الحساب وحده، وهو ما يُلتفّ عليه
    #    بحساب جديد أو بإعادة تثبيت.
    cases.append(case(
        "users: تسجيل بصمة الجهاز (حقل واحد)",
        "ALLOW", profile, {**profile, "deviceFingerprint": DEVICE},
        [], uid=USER, path=user_path,
    ))
    cases.append(case(
        "users: حفظ الملف كاملاً مع البصمة",
        "ALLOW", profile,
        {**profile, "displayName": "سعد المحدَّث", "deviceFingerprint": DEVICE,
         "updatedAt": NEW_TIME},
        [], uid=USER, path=user_path,
    ))
    cases.append(case(
        "NEGATIVE: بصمة بنوع غير نصّي تُرفض",
        "DENY", profile, {**profile, "deviceFingerprint": 12345},
        [], uid=USER, path=user_path,
    ))
    cases.append(case(
        "NEGATIVE: بصمة أطول من ١٠٠ حرف تُرفض",
        "DENY", profile, {**profile, "deviceFingerprint": "a" * 101},
        [], uid=USER, path=user_path,
    ))
    cases.append(case(
        "NEGATIVE: بصمة فارغة تُرفض",
        "DENY", profile, {**profile, "deviceFingerprint": ""},
        [], uid=USER, path=user_path,
    ))
    cases.append(case(
        "NEGATIVE: لا يكتب أحد بصمة على وثيقة غيره",
        "DENY", profile, {**profile, "deviceFingerprint": DEVICE},
        [exists_mock(f"{DOCS}/users/{USER}", False)],
        uid=USER, path=f"{DOCS}/users/{VICTIM}",
    ))

    # ── أجهزة الإدارة: كتلة كانت **غائبة تماماً** فحظرها الحظر العام ───────
    #    العميل هو الكاتب الوحيد لهذه الوثيقة (`admin_device_service.dart`)،
    #    والـWorker هو القارئ الوحيد المهمّ (يرقّي الجهاز إلى إشراف). فغياب
    #    الكتلة كان يعني: كل كتابة عميل تُرفض بصمت ⇒ الترقية لا تحدث أبداً.
    #    والضمان السلبي الحاسم: **مستخدم عادي لا يعتمد جهازاً** — لأن الكتابة
    #    هنا تعني «امنح هذا الجهاز إشرافاً» عند الـWorker.
    device_doc = {
        "authorized": True,
        "fingerprint": DEVICE,
        "userId": ADMIN,
        "email": "admin@example.com",
        "displayName": "أوس",
        "label": "جهاز المالك الأساسي",
        "updatedAt": NEW_TIME,
    }
    non_admin_mocks = [
        exists_mock(f"{DOCS}/users/{USER}", False),
        get_mock(f"{DOCS}/users/{USER}", {}),
    ]
    cases.append(case(
        "adminDevices: المسؤول يعتمد جهازه (إنشاء)",
        "ALLOW", None, device_doc, admin_mocks(), uid=ADMIN, path=DEVICE_PATH,
    ))
    cases.append(case(
        "adminDevices: المسؤول يحدّث اعتماداً قائماً",
        "ALLOW", device_doc, {**device_doc, "label": "جهاز ثانٍ"},
        admin_mocks(), uid=ADMIN, path=DEVICE_PATH,
    ))
    cases.append(case(
        "adminDevices: المسؤول يلغي اعتماد جهاز",
        "ALLOW", device_doc, {}, admin_mocks(), uid=ADMIN, path=DEVICE_PATH,
        method="delete",
    ))
    cases.append(case(
        "NEGATIVE: مستخدم عادي لا يعتمد جهازاً",
        "DENY", None, {**device_doc, "userId": USER},
        non_admin_mocks, uid=USER, path=DEVICE_PATH,
    ))
    cases.append(case(
        "NEGATIVE: مستخدم عادي لا يلغي اعتماد جهاز",
        "DENY", device_doc, {}, non_admin_mocks, uid=USER, path=DEVICE_PATH,
        method="delete",
    ))
    # القراءة: `get` لبصمة **معروفة سلفاً** (فحص الجهاز لذاته). وصاحب الجهاز
    # قد لا يكون مسؤولاً — وهذا هو المقصود: الجهاز المصرّح يمنح الإشراف.
    cases.append(case(
        "adminDevices: مستخدم مسجَّل يفحص بصمة جهازه",
        "ALLOW", device_doc, {}, [], uid=USER, path=DEVICE_PATH, method="get",
    ))
    cases.append(case(
        "NEGATIVE: بلا تسجيل دخول لا تُقرأ بصمة جهاز",
        "DENY", device_doc, {}, [], path=DEVICE_PATH, method="get", signed_out=True,
    ))
    # التعداد (`list`) للإشراف وحده: لئلا يستخرج أحد بصمات الأجهزة المصرّحة
    # ثم يحتال بها على ترويسة `X-Device-Fingerprint` عند الـWorker.
    #    **والمسار مسار وثيقة لا مسار مجموعة** — مُتحقَّق منه بالمسبار:
    #    المحرّك يستنتج العملية من `method` وحدها، فتمرير مسار المجموعة
    #    (`…/adminDevices`) لا يطابق `match /adminDevices/{fingerprint}` بل
    #    يسقط على `match /{document=**}` ⇒ رفض عام. والضمان السلبي كان
    #    «ينجح» بذلك الرفض العام لا بسلطة القاعدة: نجاح لسبب خاطئ.
    cases.append(case(
        "adminDevices: المسؤول يعدّد الأجهزة المصرّحة",
        "ALLOW", None, {}, admin_mocks(), uid=ADMIN, path=DEVICE_PATH, method="list",
    ))
    cases.append(case(
        "NEGATIVE: مستخدم عادي لا يعدّد الأجهزة المصرّحة",
        "DENY", None, {}, non_admin_mocks, uid=USER, path=DEVICE_PATH, method="list",
    ))

    # ── الأجهزة المحظورة: يكتبها الخادم، ويقرؤها العميل **بلا مصادقة** ────
    #    الفحص أول شاشة البداية وقبل تسجيل الدخول، لأن حظر الجهاز يجب أن يظهر
    #    لحظة فتح التطبيق (ولو بعد إعادة تثبيت). والكتابة ممنوعة على الجميع:
    #    قائمة الحظر يحرّرها الخادم وحده، وإلا صار بوسع أي لاعب رفع الحظر عن
    #    جهازه أو حظر جهاز غيره.
    banned_path = f"{DOCS}/bannedDevices/{DEVICE}"
    banned_doc = {"bannedAt": NEW_TIME}
    cases.append(case(
        "bannedDevices: العميل يقرأ بصمة جهازه بلا تسجيل دخول",
        "ALLOW", banned_doc, {}, [], path=banned_path, method="get", signed_out=True,
    ))
    cases.append(case(
        "bannedDevices: العميل يقرأ بصمة جهازه وهو مسجَّل",
        "ALLOW", banned_doc, {}, [], uid=USER, path=banned_path, method="get",
    ))
    cases.append(case(
        "bannedDevices: المسؤول يعدّد الأجهزة المحظورة",
        "ALLOW", None, {}, admin_mocks(), uid=ADMIN, path=banned_path, method="list",
    ))
    cases.append(case(
        "NEGATIVE: غير المسؤول لا يعدّد الأجهزة المحظورة",
        "DENY", None, {}, non_admin_mocks, uid=USER, path=banned_path, method="list",
    ))
    cases.append(case(
        "NEGATIVE: لا أحد يرفع الحظر عن جهازه (لا كتابة)",
        "DENY", banned_doc, {"bannedAt": NEW_TIME}, non_admin_mocks, uid=USER,
        path=banned_path,
    ))
    cases.append(case(
        "NEGATIVE: ولا المسؤول يكتب في قائمة الحظر",
        "DENY", None, banned_doc, admin_mocks(), uid=ADMIN, path=banned_path,
    ))
    cases.append(case(
        "NEGATIVE: لا حذف لوثيقة حظر من العميل",
        "DENY", banned_doc, {}, non_admin_mocks, uid=USER, path=banned_path,
        method="delete",
    ))

    # ── المحادثات: **`recentMessages`** — سطرا المعاينة على وثيقة المحادثة ──
    #    `sendDirectMessage` يكتبها مع **كل** رسالة نصية (`social_repository`
    #    سطر ٤٧٨)، وقاعدة التحديث تُعدّد المسموح: `isSafeConversationUpdate`
    #    تقبل `lastMessage` · `updatedAt` · `unreadFor` · `profiles` ·
    #    `participants` فقط. فإن لم تكن `recentMessages` في القائمة فكل رسالة
    #    نصية **بعد الأولى** تُرفض بصمت (الأولى إنشاء، والإنشاء بلا قائمة).
    #    والرسالة الصوتية لا تكتبها ⇒ تعمل. وهذه بالضبط الفروق التي نميّزها
    #    في الحالات الأربع أدناه.
    conversation_doc = {
        "participants": [USER, PEER],
        "profiles": {USER: {"displayName": "سعد"}, PEER: {"displayName": "منى"}},
        "lastMessage": "مرحباً",
        "recentMessages": [
            {"body": "مرحباً", "senderId": USER, "sentAt": "2026-09-15T00:00:30Z"}
        ],
        "unreadFor": {USER: 0, PEER: 1},
        "updatedAt": "2026-09-15T00:00:30Z",
    }
    conversation_mocks = [
        exists_mock(f"{DOCS}/users/{PEER}", True),
        get_mock(f"{DOCS}/users/{PEER}", {"messagePrivacy": "everyone"}),
        exists_mock(f"{DOCS}/users/{PEER}/friends/{USER}", False),
        exists_mock(f"{DOCS}/users/{USER}/blockedUsers/{PEER}", False),
        exists_mock(f"{DOCS}/users/{PEER}/blockedUsers/{USER}", False),
    ]
    second_preview = {
        "body": "كيف حالك؟", "senderId": USER, "sentAt": "2026-09-15T00:01:00Z"
    }
    cases.append(case(
        "conversations: إنشاء محادثة مع أول رسالة",
        "ALLOW", None, conversation_doc, conversation_mocks, uid=USER, path=CONV_PATH,
    ))
    cases.append(case(
        "conversations: رسالة نصية ثانية (+ recentMessages)",
        "ALLOW", conversation_doc,
        {
            **conversation_doc,
            "lastMessage": "كيف حالك؟",
            "recentMessages": [second_preview] + conversation_doc["recentMessages"],
            "updatedAt": NEW_TIME,
        },
        [], uid=USER, path=CONV_PATH,
    ))
    cases.append(case(
        "conversations: رسالة صوتية (بلا recentMessages)",
        "ALLOW", conversation_doc,
        {**conversation_doc, "lastMessage": "🎤 رسالة صوتية", "updatedAt": NEW_TIME},
        [], uid=USER, path=CONV_PATH,
    ))
    # **ضابط العزل:** نفس التحديث تماماً لكن `recentMessages` **بلا تغيير**.
    # فإذا سُمح به ورُفض المتغيّر فالمفتاح هو السبب قطعاً — لا `lastMessage`
    # ولا `updatedAt` ولا نوع الوثيقة. هذا ما يحوّل «يبدو أنه السبب» إلى برهان.
    cases.append(case(
        "conversations: تحديث مع إبقاء recentMessages كما هي (ضابط)",
        "ALLOW", conversation_doc,
        {**conversation_doc, "lastMessage": "نصّ جديد", "updatedAt": NEW_TIME},
        [], uid=USER, path=CONV_PATH,
    ))
    # والقيد الجديد نوعٌ وحجم لا مجرّد اسم مفتاح.
    cases.append(case(
        "NEGATIVE: recentMessages بثلاثة عناصر يُرفض",
        "DENY", conversation_doc,
        {
            **conversation_doc,
            "recentMessages": [second_preview, second_preview, second_preview],
            "updatedAt": NEW_TIME,
        },
        [], uid=USER, path=CONV_PATH,
    ))
    cases.append(case(
        "NEGATIVE: نص معاينة يتجاوز ٣٠٠ حرف يُرفض",
        "DENY", conversation_doc,
        {
            **conversation_doc,
            "recentMessages": [{**second_preview, "body": "ط" * 301}]
            + conversation_doc["recentMessages"],
            "updatedAt": NEW_TIME,
        },
        [], uid=USER, path=CONV_PATH,
    ))
    # **الحدّ الأقصى بلغة التطبيق الأولى.** العميل يقيس `runes.length` (نقاط
    # ترميز) والقواعد تقيس `.size()`. ولو كانت القواعد تعدّ **البايتات** لكان
    # الحرف العربي بايتين ⇒ ٣٠٠ حرف = ٦٠٠ بايت ⇒ **كل رسالة عربية طويلة
    # تُرفض بصمت**. قِسناها بالمسبار: `.size()` تعدّ الحروف، ف٣٠٠ عربي تمرّ.
    # وهذه الحالة تُثبّت ذلك فلا يعود أحد يظنّها عطلاً (أو يظنّ العكس).
    #    و`recentMessages` **بلا تغيير** عمداً: لو غيّرناها لصار الاحمرار عند
    #    تعطيل إصلاح `recentMessages` يشمل هذه الحالة أيضاً — تغطية مترابطة
    #    تُخفي أيّ القيدين يُختبر (وقد أمسكها المكذّب فعلاً).
    cases.append(case(
        "conversations: رسالة عربية بطول ٣٠٠ حرف",
        "ALLOW", conversation_doc,
        {**conversation_doc, "lastMessage": "ط" * 300, "updatedAt": NEW_TIME},
        [], uid=USER, path=CONV_PATH,
    ))
    cases.append(case(
        "NEGATIVE: طرف ثالث لا يعدّل المحادثة",
        "DENY", conversation_doc,
        {**conversation_doc, "lastMessage": "تسلّل", "updatedAt": NEW_TIME},
        [], uid=KNOCKER, path=CONV_PATH,
    ))
    cases.append(case(
        "NEGATIVE: حقل غريب على المحادثة يُرفض",
        "DENY", conversation_doc,
        {**conversation_doc, "closed": True, "updatedAt": NEW_TIME},
        [], uid=USER, path=CONV_PATH,
    ))

    # ── تذاكر الدعم ودليل البلاغ ──────────────────────────────────────────
    #
    # **هذه المجموعة كانت بلا تغطية إطلاقاً**، وهي الموضع الذي أُضيف إليه حقلان
    # جديدان (`evidenceIds` و`reportedUserId`). ومسارات إنشاء التذكرة يكتبها
    # العميل فعلاً (`create` في `support_ticket_repository.dart`)، فاختبارها
    # واجب لا زيادة.
    #
    # **تذكرة الدعم صارت مُقيَّدة بـ`keys().hasOnly(...)` في v8**، والبريد
    # مربوط ببريد رمز الهوية (`tester@example.com` هنا)، والحالة عند الإنشاء
    # `underReview` حصراً. فالحالات السلبية الثلاث الأولى بعد الحالات الشرعية
    # هي بالضبط الثغرة التي أُغلقت: حقل زائد، وبريد مُنتحَل، وحالة مزيّفة.
    ticket_path = f"{DOCS}/supportTickets/T1"
    ticket_doc = {
        "ownerId": USER,
        "type": "accountProblem",
        "subject": "إبلاغ عن محمد",
        "description": "— دليل البلاغ —\n[منه] [رسالة كتابية] [2026-09-15T10:00:00Z]\nكلام مسيء",
        "email": "tester@example.com",
        "status": "underReview",
        "createdAt": NEW_TIME,
        "updatedAt": NEW_TIME,
    }

    # التذكرة العادية بلا أدلة (اقتراح أو مشكلة تطبيق) — الحقلان غائبان.
    cases.append(case(
        "supportTickets: إنشاء تذكرة بلا دليل",
        "ALLOW", None, ticket_doc, [], uid=USER, path=ticket_path,
    ))
    # بلاغ ومعه أدلته ومعرّف المُبلَّغ عنه — الشكل الذي يكتبه العميل بعد الإرفاق.
    cases.append(case(
        "supportTickets: بلاغ ومع دليل صوتي",
        "ALLOW", None,
        {
            **ticket_doc,
            "evidenceIds": ["ev_user1_msg1", "ev_user1_msg2"],
            "reportedUserId": "peer1",
        },
        [], uid=USER, path=ticket_path,
    ))
    # ── حدود الطول: القياس أظهر أن `.size()` تعدّ الحروف لا البايتات ─────
    #
    # **تصحيح مبني على قياس لا على افتراض:** ظننت أول الأمر أن `.size()` في
    # قواعد Firestore تعدّ بايتات UTF-8 (كما في قواعد Storage)، فكتبت السقف
    # ٦٠٠٠ بايت. والحالة التالية أثبتت العكس: ٢١٠٠ حرف عربي = ٦٣٠٠ بايت
    # **مرّت** من سقف ٦٠٠٠ ⇒ العدّ بالحروف.
    #
    # **فالسقف الآن ٤ أضعاف حدّ العميل (٦٠٠٠ مقابل ١٥٠٠) عن قصد:** الرمز
    # التعبيري قد يُحسب حرفاً واحداً أو وحدتَي UTF-16 حسب المحرّك، ولا نريد أن
    # يُرفض وصفٌ صالح كتبه المستخدم بسبب هذا الغموض. فالسقف **مانع إغراق**،
    # والمطابقة الدقيقة على الخادم والنموذج.
    cases.append(case(
        "supportTickets: وصف ١٥٠٠ حرف عربي يُقبل — أقصى ما تكتبه الشاشة",
        "ALLOW", None, {**ticket_doc, "description": "س" * 1500}, [], uid=USER,
        path=ticket_path,
    ))
    cases.append(case(
        "supportTickets: وصف ١٥٠٠ رمز تعبيري يُقبل — السقف يحتمل غموض العدّ",
        "ALLOW", None, {**ticket_doc, "description": "😀" * 1500}, [], uid=USER,
        path=ticket_path,
    ))
    cases.append(case(
        "supportTickets: عنوان ٨٠ حرفاً عربياً يُقبل — أقصى ما تكتبه الشاشة",
        "ALLOW", None, {**ticket_doc, "subject": "ع" * 80}, [], uid=USER,
        path=ticket_path,
    ))
    cases.append(case(
        "supportTickets: وصف ٦١٠٠ حرف يُرفض — فوق سقف القاعدة",
        "DENY", None, {**ticket_doc, "description": "س" * 6100}, [], uid=USER,
        path=ticket_path,
    ))
    # **الحدّ الأدنى بالحروف:** «قصير» أربعة حروف، فتُرفض. والحالة التي تليها
    # تُثبت أن ٢٠ حرفاً تمرّ — أي أن الحدّ الأدنى لا يرفض نصّاً صالحاً.
    cases.append(case(
        "supportTickets: وصف بأربعة حروف يُرفض",
        "DENY", None, {**ticket_doc, "description": "قصير"}, [], uid=USER,
        path=ticket_path,
    ))
    cases.append(case(
        "supportTickets: وصف ٢٠ حرفاً عربياً يُقبل — الحدّ الأدنى",
        "ALLOW", None, {**ticket_doc, "description": "س" * 20}, [], uid=USER,
        path=ticket_path,
    ))
    cases.append(case(
        "NEGATIVE: لا تذكرة باسم شخص آخر",
        "DENY", None, {**ticket_doc, "ownerId": KNOCKER}, [], uid=USER,
        path=ticket_path,
    ))
    cases.append(case(
        "NEGATIVE: نوع تذكرة غير معروف يُرفض",
        "DENY", None, {**ticket_doc, "type": "reportUser"}, [], uid=USER,
        path=ticket_path,
    ))
    # **مصفوفة أدلة فوق السقف تُرفض:** الحماية من عميل مُعدَّل يكتب مصفوفة
    # ضخمة تُثقل كل قراءة للتذكرة.
    cases.append(case(
        "NEGATIVE: أكثر من ٢٠ معرّف دليل يُرفض",
        "DENY", None,
        {
            **ticket_doc,
            "evidenceIds": [f"ev_{i}" for i in range(21)],
        },
        [], uid=USER, path=ticket_path,
    ))
    # **ومعرّف المُبلَّغ عنه لا يكون فارغاً:** حقل فارغ يبدو وكأنه بيان وهو ليس
    # بياناً، والمشرف يقرأ فراغاً فلا يعرف من المقصود.
    cases.append(case(
        "NEGATIVE: معرّف المُبلَّغ عنه فارغ يُرفض",
        "DENY", None, {**ticket_doc, "reportedUserId": ""}, [], uid=USER,
        path=ticket_path,
    ))
    cases.append(case(
        "NEGATIVE: مصفوفة الأدلة يجب أن تكون قائمة",
        "DENY", None,
        {**ticket_doc, "evidenceIds": "ev_user1_msg1"}, [], uid=USER,
        path=ticket_path,
    ))
    # ── إغلاق v8: حقن الحقول وانتحال البريد والحالة المزيّفة ────────────
    # **حقل زائد يُرفض:** كان يُقبل بلا `hasOnly`، فيدفن المهاجم بيانات في
    # التذكرة أو يزرع حقولاً تقرؤها شاشات أخرى.
    cases.append(case(
        "NEGATIVE: حقل غريب في التذكرة يُرفض",
        "DENY", None, {**ticket_doc, "adminNotes": "ملاحظة مزروعة"}, [], uid=USER,
        path=ticket_path,
    ))
    # **`adminReply` عند الإنشاء يُرفض:** كان يصنع «ردّ إدارة» مزيّفاً يظهر
    # في شاشة التذكرة كأنه صادر عن المشرف.
    cases.append(case(
        "NEGATIVE: ردّ إدارة مزيّف عند الإنشاء يُرفض",
        "DENY", None,
        {**ticket_doc, "status": "resolved", "adminReply": "رُوجعت وقُبلت"},
        [], uid=USER, path=ticket_path,
    ))
    # **بريد لا يطابق رمز الهوية يُرفض:** البريد يصله ردّ الدعم، فانتحاله
    # يُرسل الردّ إلى الغير أو يزرع بريد تصيّد يردّ عليه المشرف.
    cases.append(case(
        "NEGATIVE: بريد منتحَل في التذكرة يُرفض",
        "DENY", None, {**ticket_doc, "email": "someone.else@example.com"},
        [], uid=USER, path=ticket_path,
    ))
    # **تذكرة تولد «محلولة» تُرفض:** الحالة عند الإنشاء `underReview` حصراً.
    cases.append(case(
        "NEGATIVE: تذكرة تُنشأ بحالة resolved تُرفض",
        "DENY", None, {**ticket_doc, "status": "resolved"}, [], uid=USER,
        path=ticket_path,
    ))
    # ولا يُنشئ غير المسجَّل تذكرة (ضمان عام على المسار).
    cases.append(case(
        "NEGATIVE: بلا تسجيل دخول لا تذكرة",
        "DENY", None, ticket_doc, [], uid=USER, path=ticket_path,
        signed_out=True,
    ))

    # ── قراءة `users` بعد فصل v8: `get` للجميع و`list` للمشرف ──────────
    # **الثغرة المُغلقة:** `allow read: if signedIn()` كانت تسمح بسرد
    # المجموعة كاملة — بريد وتاريخ ميلاد وبصمة جهاز كل لاعب. الآن: وثيقة
    # فردية لأي مسجّل (العميل يقرأ ملفات أصدقاء ومالكي غرف بهذا الشكل)،
    # والسرد لشاشة المسؤول فقط.
    cases.append(case(
        "users: المستخدم يقرأ وثيقته",
        "ALLOW", profile, {}, [], uid=USER, path=user_path, method="get",
    ))
    cases.append(case(
        "users: المستخدم يقرأ وثيقة لاعب آخر (ملف فردي)",
        "ALLOW", user_document(), {}, [], uid=USER,
        path=f"{DOCS}/users/{VICTIM}", method="get",
    ))
    cases.append(case(
        "users: المسؤول يسرد المجموعة",
        "ALLOW", None, {}, admin_mocks(), uid=ADMIN, path=user_path,
        method="list",
    ))
    cases.append(case(
        "NEGATIVE: غير المسؤول لا يسرد مجموعة users",
        "DENY", None, {}, non_admin_mocks, uid=USER, path=user_path,
        method="list",
    ))

    # ── سجلّ `handles` الجديد: تفرّد المعرّف بلا استعلام على users ──────
    # حجزٌ بمعرّف الوثيقة نفسه، والمالك وحده ينشئ ويجدّد ويحرّر.
    handle_path = f"{DOCS}/handles/sa3ed"
    handle_doc = {"uid": USER, "updatedAt": NEW_TIME}
    cases.append(case(
        "handles: المستخدم يحجز معرّفه",
        "ALLOW", None, handle_doc, [], uid=USER, path=handle_path,
        request_time=NEW_TIME,
    ))
    cases.append(case(
        "NEGATIVE: حجز معرّف باسم حساب آخر يُرفض",
        "DENY", None, {**handle_doc, "uid": VICTIM}, [], uid=USER,
        path=handle_path, request_time=NEW_TIME,
    ))
    cases.append(case(
        "NEGATIVE: حجز معرّف بحقل زائد يُرفض",
        "DENY", None, {**handle_doc, "email": "x@example.com"}, [], uid=USER,
        path=handle_path, request_time=NEW_TIME,
    ))
    cases.append(case(
        "handles: المالك يجدّد ختم معرّفه",
        "ALLOW", handle_doc, {"uid": USER, "updatedAt": "2026-10-01T00:00:00.000Z"},
        [], uid=USER, path=handle_path, request_time="2026-10-01T00:00:00.000Z",
    ))
    cases.append(case(
        "handles: المالك يحرّر معرّفه",
        "ALLOW", handle_doc, {}, [], uid=USER, path=handle_path,
        method="delete",
    ))
    cases.append(case(
        "NEGATIVE: غير المالك لا يحرّر المعرّف",
        "DENY", {**handle_doc, "uid": VICTIM}, {}, [], uid=USER,
        path=handle_path, method="delete",
    ))
    cases.append(case(
        "handles: أي مسجّل يتحقق من حجز معرّف",
        "ALLOW", handle_doc, {}, [], uid=USER, path=handle_path,
        method="get",
    ))
    cases.append(case(
        "NEGATIVE: سرد handles ممنوع على الجميع",
        "DENY", None, {}, [], uid=USER, path=handle_path, method="list",
    ))

    # ── سجل الغرفة ──────────────────────────────────────────────────────
    # **هذه المجموعة هي الحارس الحقيقي للسجل.** بلا الكتلة في القواعد يسقط
    # كل حدث على `match /{document=**}` ⇒ رفضٌ **صامت** (`permission-denied`
    # لا يظهر في أي سجل خادمي)، فيبقى السجل فارغاً عند كل المستخدمين بلا سبب
    # ظاهر. والقراءة وحدها لا تُثبت أن الكتابة تمرّ — فالاختبار يفحص الاثنين،
    # مع ضمان سلبي يقابل كل سماح.
    log_path = f"{ROOM_PATH}/roomLog/ev1"
    before_room = {
        "ownerId": OWNER,
        "ownerDisplayName": "المالك",
        "privacy": "public",
        "requiresKnock": False,
        "memberCount": 3,
        "name": "غرفة",
        "topic": "عام",
        "roomLogSeq": 7,
        "accessMode": "knock",
    }

    def log_doc(**overrides) -> dict:
        """حدث سجل **بالشكل الذي يكتبه العميل** (`RoomLogEvent.toData`).

        **و`occurredAt` نصّ RFC3339 في الطلب** — لأن العميل يكتب
        `occurredAt.toUtc().toIso8601String()`، والمحرّك يحوّل RFC3339 إلى
        `timestamp` تلقائياً. وهذه هي العلّة التي أعمت الميزة: القاعدة كانت
        تشترط `is string` فيكذب الشرط على كل حدث ⇒ رفض صامت للسجل كله.
        """
        base = {
            "seq": 8,
            "type": "memberKicked",
            "actorId": OWNER,
            "actorName": "المالك",
            "targetId": "p2",
            "targetName": "محمد",
            "occurredAt": "2026-09-14T12:00:00.000Z",
            "details": {},
        }
        base.update(overrides)
        return base

    def log_mocks(uid: str, *, is_member: bool = True) -> list[dict]:
        """مُحاكيات مسار السجل.

        **`isRoomMember` تحتاج `exists(members/{uid})`** — وهي شرط القراءة
        والكتابة في كتلة `roomLog`. وغياب المُحاكي يُنتج **خطأً** في المحرّك
        يُبلَّغ عنه **كرّفض**، فتبدو حالة كان يجب أن تُقبل مرفوضةً لسبب تقني
        لا لسلطة — وهو الفخ الموثّق في `room_mocks`.
        """
        mocks = room_mocks(before_room, uid, member_before=is_member)
        return mocks

    # 1. المالك يسجّل حدثاً — المسار الرئيسي (الطرد والحظر والكتم).
    cases.append(case(
        "roomLog: المالك يسجّل حدث طرد",
        "ALLOW", None, log_doc(),
        log_mocks(OWNER), uid=OWNER, path=log_path,
    ))
    # 2. عضو عادي — لأن الانضمام والمغادرة والطرد به يسجّلها العضو نفسه في
    #    معاملته (المغادرة يسجّلها المغادر لا المالك). فحصْرها بالمالك كان
    #    سيُخفي تبويب «الانضمام والمغادرة» — وهو التبويب الافتراضي.
    member_mocks = log_mocks(USER)
    member_mocks.append(exists_mock(f"{DOCS}/rooms/{ROOM}/members/{USER}", True))
    cases.append(case(
        "roomLog: عضو يسجّل حدث مغادرة",
        "ALLOW", None, log_doc(type="memberLeft", actorId=USER, actorName="سعد", targetId=""),
        member_mocks, uid=USER, path=log_path,
    ))
    # 3. الأنواع الثلاثة للخصوصية والملكية تُقبل — التأكد من أن القائمة
    #    المذكورة في القاعدة تغطّي كل ما يكتبه العميل فعلاً.
    #
    #    **وحدثا الاتصال يُكتبان بصاحبهما لا بالمالك:** هذا ليس تفصيلاً في
    #    الاختبار بل شرط في القاعدة (`targetId == request.auth.uid`)، فكتابتهما
    #    بالمالك عن غيره كانت ستُرفض — والاختبار يجب أن يحمل الشكل الواقعي.
    for log_type in (
        "privacyMadePublic", "privacyMadePrivate", "privacyMadePassword",
        "ownershipTransferred", "memberJoined",
        "memberVoiceMuted", "memberVoiceUnmuted",
        "memberTextBlocked", "memberTextUnblocked",
        "memberBanned", "memberUnbanned",
    ):
        cases.append(case(
            f"roomLog: النوع {log_type} مقبول",
            "ALLOW", None, log_doc(type=log_type),
            log_mocks(OWNER), uid=OWNER, path=log_path,
        ))
    # 3ب. حدث الاتصال بصاحبه: العضو يكتب انقطاعه عن **نفسه** — وهو الشكل
    #     الذي يكتبه `_writeOwnConnectionLog` في المتحكم بالضبط.
    for log_type in ("memberConnectionLost", "memberConnectionRestored"):
        cases.append(case(
            f"roomLog: العضو يسجّل {log_type} عن نفسه",
            "ALLOW", None,
            log_doc(type=log_type, actorId=USER, actorName="سعد",
                    targetId=USER, targetName=""),
            log_mocks(USER), uid=USER, path=log_path,
        ))
    # 3ج. **ولا يكتبه عن غيره.** بلا هذا الحارس يستطيع أي عضو أن يكتب
    #     «فقد فلان الاتصال» فيصير السجل قابلاً للانتحال بنداء واحد — والسجل
    #     مرجع للثقة، وكذبه أسوأ من غيابه.
    cases.append(case(
        "NEGATIVE: لا يكتب عضو حدث اتصال عن غيره",
        "DENY", None,
        log_doc(type="memberConnectionLost", actorId=OWNER, actorName="المالك",
                targetId="p2", targetName="محمد"),
        log_mocks(USER), uid=USER, path=log_path,
    ))
    # 4. **نوع مجهول يُرفض** — وهذا أهم ضمان سلبي في المجموعة: بلا ذكر الأنواع
    #    صراحةً يستطيع عضو مزوّر أن يكتب «طُرد فلان» في السجل، وهو أسوأ من
    #    غياب السجل لأنه يجعله شاهداً كاذباً.
    cases.append(case(
        "NEGATIVE: نوع سجل غير معروف يُرفض",
        "DENY", None, log_doc(type="memberExecuted"),
        log_mocks(OWNER), uid=OWNER, path=log_path,
    ))
    # 5. حقل غريب يُرفض: قائمة الحقول مغلقة هنا لأن الشكل ثابت ولا يتوقّع
    #    نموّاً (خلافاً لحقول وثيقة الغرفة).
    cases.append(case(
        "NEGATIVE: حقل غريب على حدث السجل يُرفض",
        "DENY", None, {**log_doc(), "secretNote": "x"},
        log_mocks(OWNER), uid=OWNER, path=log_path,
    ))
    # 6. تسلسل صفري أو سالب يُرفض: التسلسل هو مرجع الترتيب، وصفره يجعل حدثاً
    #    يسبق كل شيء بلا سبب.
    cases.append(case(
        "NEGATIVE: تسلسل صفري يُرفض",
        "DENY", None, log_doc(seq=0),
        log_mocks(OWNER), uid=OWNER, path=log_path,
    ))
    # 7. تفاصيل بنوع خطأ تُرفض (نصّ بدل خريطة).
    cases.append(case(
        "NEGATIVE: تفاصيل ليست خريطة تُرفض",
        "DENY", None, log_doc(details="spam"),
        log_mocks(OWNER), uid=OWNER, path=log_path,
    ))
    # 8. حدث مفرط الحجم يُرفض: حماية من عميل مُعدَّل يكتب نصاً ضخماً يجعل كل
    #    قراءة للسجل ثقيلة على الهاتف.
    cases.append(case(
        "NEGATIVE: اسم هدف أطول من الحد يُرفض",
        "DENY", None, log_doc(targetName="ا" * 101),
        log_mocks(OWNER), uid=OWNER, path=log_path,
    ))
    # **`occurredAt` ليس نصاً حرّاً.** إرساله نصاً لا يُفسَّر طابعاً زمنياً
    # يُرفض — وهو الضمان الذي يمنع عودة العطل الأصلي: القاعدة كانت تشترط
    # `is string` فرفضت **كل** حدث صامتاً لأن المحرّك يرى RFC3339 طابعاً
    # زمنياً. فالآن النوع المُثبت هو `timestamp`، والنصّ غير القابل للتحويل
    # يُرفض. (ونصّ RFC3339 صالح **يُقبل** — وهو ما تُثبته الحالة الأولى.)
    cases.append(case(
        "NEGATIVE: وقت سجل غير قابل للتحويل يُرفض",
        "DENY", None, log_doc(occurredAt="ليس وقتاً"),
        log_mocks(OWNER), uid=OWNER, path=log_path,
    ))
    # 9. **التعديل مرفوض.** سجل يُحرَّر ليس سجلاً: من يستطيع تعديل سطر «حُظر
    #    فلان» يملك محو العقوبة من التاريخ.
    cases.append(case(
        "NEGATIVE: لا تعديل على حدث سجل",
        "DENY", log_doc(), log_doc(seq=9),
        log_mocks(OWNER), uid=OWNER, path=log_path,
    ))
    # 10. **الحذف مرفوض لغير حذف الغرفة.** نفس السبب — والعضو العادي ليس
    #     مالكاً ولا مشرفاً ولا غرفته خالية، فلا يبلغ `canDeleteRoom`.
    #
    #     **و`canDeleteRoom` تقرأ وثيقة الغرفة نفسها** — `exists(rooms/{roomId})`
    #     على سطر القاعدة لا وثيقة العضو — فنُحاكيها (`أضِف exists` على مسار
    #     الغرفة، ثم `get` لأن الفرع التالي يقرأ `memberCount`) وإلا أنتجت
    #     القراءة غير المُحاكاة **خطأً** يُبلَّغ عنه رفضاً، فيبدو الضمان
    #     السلبي ناجحاً لسبب تقني لا لسلطة.
    delete_mocks = log_mocks(USER)
    delete_mocks.append(exists_mock(ROOM_PATH, True))
    delete_mocks.append(get_mock(ROOM_PATH, before_room))
    # **و`canDeleteRoom` صارت تسأل عن وثيقة عضوية المالك** بدل عدّاد
    # `memberCount` الذي يكتبه العميل: غرفة بلا وثيقة مالك غرفة بلا ساكن.
    # وترك هذا المسار بلا مُحاكي يُنتج خطأً يُبلَّغ عنه رفضاً، فيبدو الضمان
    # السلبي ناجحاً لسبب تقني لا لسلطة.
    delete_mocks.append(exists_mock(f"{DOCS}/rooms/{ROOM}/members/{OWNER}", True))
    cases.append(case(
        "NEGATIVE: لا حذف لحدث سجل من عضو",
        "DENY", log_doc(), log_doc(),
        delete_mocks, uid=USER, path=log_path, method="delete",
    ))
    #    **والثغرة التي أُغلقت بترك العدّاد كلّياً:** غرفة عدّادها صفر — والعدّاد
    #    يكتبه العميل، وقد رأينا أعلاه كيف يُصفَّر — ووثيقة مالكها موجودة.
    #    الشرط القديم `memberCount == 0` كان يحذفها؛ والشرط الجديد يسأل عن
    #    وثيقة العضو، فتبقى محميّة ولو كذب العدّاد. وهذه الحالة لا تُمسَك
    #    بالحالة السابقة: تلك غرفة عدّادها ٣، فلا يُغيّر إرجاعُ الشرط القديم
    #    نتيجتها (٣ ≠ ٠) ويبقى الإصلاح بلا شاهد.
    zero_room = {**before_room, "memberCount": 0}
    zero_mocks = room_mocks(zero_room, USER) + [
        exists_mock(ROOM_PATH, True),
        # وثيقة المالك **موجودة** — وهذا كل الفرق: الغرفة مسكونة، والعدّاد وحده
        # هو الكاذب. فالحذف يجب أن يُرفض لسلطة لا لرقم.
        exists_mock(f"{DOCS}/rooms/{ROOM}/members/{OWNER}", True),
    ]
    cases.append(case(
        "NEGATIVE: عدّاد صفري ومالك حاضر ⇒ لا حذف لغريب",
        "DENY", zero_room, None,
        zero_mocks, uid=USER, path=ROOM_PATH, method="delete",
    ))
    # 11. غريب لا يقرأ السجل: يحمل أسماء المطرودين والمحظورين داخل غرفة.
    stranger_mocks = log_mocks("stranger", is_member=False)
    cases.append(case(
        "NEGATIVE: غريب لا يقرأ سجل غرفة",
        "DENY", log_doc(), log_doc(),
        stranger_mocks, uid="stranger", path=log_path, method="get",
    ))
    # 12. ولا غريب يكتب فيه.
    cases.append(case(
        "NEGATIVE: غريب لا يكتب في سجل غرفة",
        "DENY", None, log_doc(),
        log_mocks("stranger", is_member=False), uid="stranger", path=log_path,
    ))
    # 13. بلا تسجيل دخول لا كتابة.
    cases.append(case(
        "NEGATIVE: بلا تسجيل دخول لا حدث سجل",
        "DENY", None, log_doc(), [], uid=OWNER, path=log_path,
        signed_out=True,
    ))

    # ── `roomLogSeq` على وثيقة الغرفة ────────────────────────────────────
    # **هذا الحقل هو شريان السجل كله.** يُكتب في المعاملة الإشرافية نفسها
    # (ليُشتقّ منه رقم التسلسل)، فإسقاطه من `isSafeRoomOwnerUpdate` كان
    # سيُفشل **الفعل نفسه** لا السجل وحده: يُرفض الطرد كاملاً لأن المعاملة
    # تحمل حقلاً غير مسموح. وهو نفس صنف العطل الذي سبّبه غياب
    # `forcedSpectatorIds` سابقاً.
    cases.append(case(
        "roomLogSeq: المالك يكتب العدّاد مع الطرد",
        "ALLOW", before_room, {**before_room, "roomLogSeq": 8},
        room_mocks(before_room, OWNER), uid=OWNER, path=ROOM_PATH,
    ))
    cases.append(case(
        "NEGATIVE: العدّاد لا يُكتب صفراً أو سالباً",
        "DENY", before_room, {**before_room, "roomLogSeq": 0},
        room_mocks(before_room, OWNER), uid=OWNER, path=ROOM_PATH,
    ))
    # والعضو يكتبه أيضاً — لأن الانضمام والمغادرة يسجّلان حدثاً في معاملة
    # العضوية، ومسار العضو (`isSelfJoinOrLeaveCounterUpdate`) منفصل عن مسار
    # المالك. فلو أُدرج في أحدهما فقط لبقي التبويب الافتراضي فارغاً.
    #
    # **والانضمام يزيد `memberCount` في المعاملة نفسها** — فالكتابة تحمل
    # العدّاد والسجل معاً. ولو اختبرنا `roomLogSeq` وحده لكذب الاختبار:
    # القاعدة تشترط الانتقال `+1` في مسار الانضمام، فحالة لا تزيد العدّ
    # ليست انضماماً بل كتابة مصطنعة تُرفض — وهي رفض صحيح لا عطل.
    join_mocks = room_mocks(before_room, USER)
    join_mocks.append(exists_after_mock(f"{DOCS}/rooms/{ROOM}/members/{USER}", True))
    cases.append(case(
        "roomLogSeq: عضو يكتب العدّاد مع الانضمام",
        "ALLOW", before_room,
        {**before_room, "memberCount": before_room["memberCount"] + 1, "roomLogSeq": 8},
        join_mocks, uid=USER, path=ROOM_PATH,
    ))
    # والمغادرة تنقصه — والحدث يُسجَّل قبل حذف وثيقة العضوية في المعاملة نفسها.
    leave_mocks = room_mocks(before_room, USER, member_before=True)
    leave_mocks.append(exists_after_mock(f"{DOCS}/rooms/{ROOM}/members/{USER}", False))
    cases.append(case(
        "roomLogSeq: عضو يكتب العدّاد مع المغادرة",
        "ALLOW", before_room,
        {**before_room, "memberCount": before_room["memberCount"] - 1, "roomLogSeq": 8},
        leave_mocks, uid=USER, path=ROOM_PATH,
    ))

    # ── مدّة الحظر: وثيقة `blockedUsers` ──────────────────────────────────
    #
    # **لماذا هذه المجموعة موجودة:** الحظر بمدّة يضيف حقل لحظة انتهاء، والقاعدة
    # تفحصه **بالمدى** لا بالوجود. والمدى هو ما يمنع حظراً اسمه «أسبوع» ولحظته
    # بعد سنة — وهو حظر دائم متنكّر. والمحرّك هو الجهة الوحيدة التي تُثبت أن
    # `request.time` يُقارن فعلاً وأن `duration.value(30, 'd')` مقبولة صياغةً.
    #
    # **و`blockDuration` يُشترط مع وجود اللحظة:** لحظة بلا مدّة اسمها لا تُشرح
    # لشيء، وقراءة المِكنسة للمدّة هي التي تفرّق «دائم» عن «منتهٍ».
    blocked_doc_path = f"{DOCS}/users/{OWNER}/blockedUsers/{PEER}"

    def block_doc(extra: dict) -> dict:
        return {"blockedUserId": PEER, "blockedAt": NEW_TIME, **extra}

    # الدائم: بلا `blockExpiresAt` أصلاً — وهذا **مسار الترحيل** نفسه، فكل
    # وثيقة حظر قديمة تمرّ من هنا. ولو اشترطت القاعدة الحقل لانكسر الحظر
    # القديم كله عند أول كتابة من عميل محدَّث.
    cases.append(case(
        "blockedUsers: حظر دائم (بلا حقل انتهاء) ⇒ مقبول",
        "ALLOW", None, block_doc({"blockDuration": "permanent"}),
        [], uid=OWNER, path=blocked_doc_path,
    ))
    cases.append(case(
        "blockedUsers: وثيقة بلا حقول مدّة (ترحيل) ⇒ مقبول",
        "ALLOW", None, {"blockedUserId": PEER, "blockedAt": NEW_TIME},
        [], uid=OWNER, path=blocked_doc_path,
    ))
    cases.append(case(
        "blockedUsers: يوم واحد ⇒ مقبول",
        "ALLOW", None,
        block_doc({"blockDuration": "day", "blockExpiresAt": "2026-09-16T00:01:00Z"}),
        [], uid=OWNER, path=blocked_doc_path,
    ))
    cases.append(case(
        "blockedUsers: شهر واحد ⇒ مقبول (عند الحدّ الأعلى)",
        "ALLOW", None,
        block_doc({"blockDuration": "month", "blockExpiresAt": "2026-10-15T00:01:00Z"}),
        [], uid=OWNER, path=blocked_doc_path,
    ))

    # **وعند الحدّ بالضبط:** ٣٠ يوماً من `NEW_TIME` تساوي `2026-10-15T00:01:00Z`.
    # والمقارنة `<=` لا `<`، فهذه الحالة هي التي تكشف غلطة `duration.value`
    # بوحدة خاطئة (ثوانٍ بدل أيام) تُنتج حظراً بثلاثين ثانية لا ثلاثين يوماً.

    # **والماضي مرفوض — وهذا ما أثبته المحرّك لا ما ظنّناه:** توقّعنا في
    # البداية `ALLOW` بحجّة أن القاعدة لا تقارن إلا عند الكتابة، فردّ المحرّك
    # `DENY` عبر شرط `> request.time`. والرفض هنا **صحيح ومطلوب**: حظر بلحظة
    # انتهاء سالفة يعني حظراً ميتاً من لحظته — يوهم اللاعب بحماية لم تحدث.
    # وإنما يُنشأ الحظر أسبقاً من الخادم لحظة تنفيذه، فالمدّة تُحسب من
    # `request.time` نفسه ولا تقع في الماضي أبداً.
    cases.append(case(
        "NEGATIVE: لحظة انتهاء في الماضي ⇒ مرفوضة (حظر ميت من لحظته)",
        "DENY", None,
        block_doc({"blockDuration": "day", "blockExpiresAt": "2026-09-01T00:00:00Z"}),
        [], uid=OWNER, path=blocked_doc_path,
    ))

    cases.append(case(
        "NEGATIVE: لحظة انتهاء بعد ٣١ يوماً ⇒ مرفوضة",
        "DENY", None,
        block_doc({"blockDuration": "month", "blockExpiresAt": "2026-10-17T00:01:00Z"}),
        [], uid=OWNER, path=blocked_doc_path,
    ))
    cases.append(case(
        "NEGATIVE: حظر سنة كاملة ⇒ مرفوضة",
        "DENY", None,
        block_doc({"blockDuration": "month", "blockExpiresAt": "2027-09-15T00:01:00Z"}),
        [], uid=OWNER, path=blocked_doc_path,
    ))
    cases.append(case(
        "NEGATIVE: مدّة غريبة (forever) ⇒ مرفوضة",
        "DENY", None,
        block_doc({"blockDuration": "forever", "blockExpiresAt": "2026-09-16T00:01:00Z"}),
        [], uid=OWNER, path=blocked_doc_path,
    ))
    cases.append(case(
        "NEGATIVE: 'permanent' مع لحظة انتهاء ⇒ مرفوضة",
        "DENY", None,
        block_doc({"blockDuration": "permanent", "blockExpiresAt": "2026-09-16T00:01:00Z"}),
        [], uid=OWNER, path=blocked_doc_path,
    ))
    cases.append(case(
        "NEGATIVE: لحظة انتهاء بنوع غير نصّي ⇒ مرفوضة",
        "DENY", None,
        block_doc({"blockDuration": "day", "blockExpiresAt": 1770000000}),
        [], uid=OWNER, path=blocked_doc_path,
    ))
    cases.append(case(
        "NEGATIVE: لحظة انتهاء بلا مدّة ⇒ مرفوضة",
        "DENY", None,
        block_doc({"blockExpiresAt": "2026-09-16T00:01:00Z"}),
        [], uid=OWNER, path=blocked_doc_path,
    ))
    cases.append(case(
        "NEGATIVE: حظر الذات ⇒ مرفوض",
        "DENY", None, block_doc({"blockDuration": "day"}),
        [], uid=OWNER,
        path=f"{DOCS}/users/{OWNER}/blockedUsers/{OWNER}",
    ))
    cases.append(case(
        "NEGATIVE: غريب يكتب حظراً في قائمة غيره ⇒ مرفوض",
        "DENY", None, block_doc({"blockDuration": "day"}),
        [], uid=PEER, path=blocked_doc_path,
    ))
    cases.append(case(
        "NEGATIVE: تحديث وثيقة الحظر ⇒ مرفوض (لا تعديل)",
        "DENY",
        block_doc({"blockDuration": "day", "blockExpiresAt": "2026-09-16T00:01:00Z"}),
        block_doc({"blockDuration": "month", "blockExpiresAt": "2026-10-15T00:01:00Z"}),
        [], uid=OWNER, path=blocked_doc_path, method="update",
    ))
    cases.append(case(
        "blockedUsers: صاحب القائمة يحذف حظراً منتهياً ⇒ مقبول",
        "ALLOW",
        block_doc({"blockDuration": "day", "blockExpiresAt": "2026-09-01T00:00:00Z"}),
        {"blockedUserId": PEER, "blockedAt": NEW_TIME},
        [], uid=OWNER, path=blocked_doc_path, method="delete",
    ))
    cases.append(case(
        "NEGATIVE: غريب يحذف حظراً من قائمة غيره ⇒ مرفوض",
        "DENY",
        block_doc({"blockDuration": "day"}),
        {"blockedUserId": PEER, "blockedAt": NEW_TIME},
        [], uid=PEER, path=blocked_doc_path, method="delete",
    ))
    cases.append(case(
        "blockedUsers: المنضم يقرأ وثيقة حظره الذاتية ⇒ مقبول",
        "ALLOW",
        block_doc({"blockDuration": "day"}),
        {"blockedUserId": PEER, "blockedAt": NEW_TIME},
        [], uid=PEER, path=blocked_doc_path, method="get",
    ))

    # ══════════════════════════════════════════════════════════════════════
    #  ضمانات الثغرات التسع — كل واحدة تُقاس من وجهين:
    #  سماحٌ للحالة المشروعة (وإلا فالميزة معطّلة صامتة)، ومنعٌ للمسار
    #  الهجومي (وإلا فالإصلاح دعوى). والمنع بلا سماح يُنتج أداة معطَّلة،
    #  والسماح بلا منع يُنتج أداة عمياء.
    # ══════════════════════════════════════════════════════════════════════

    # ── ١) تصفير العدّاد من غير عضو ثم حذف الغرفة ─────────────────────────
    #    الثغرة: فرع المغادرة كان يقبل `memberCount == 0` ممن ليس عضواً
    #    (لأنه فحص `existsAfter` وحده)، فيصفّر العدّاد ثم يحذف الغرفة.
    counter_before = {**before_room, "memberCount": 3}
    cases.append(case(
        "NEGATIVE: غير عضو لا يصفّر memberCount (كان يفتح حذف الغرفة)",
        "DENY", counter_before,
        {**counter_before, "memberCount": 0, "updatedAt": NEW_TIME},
        room_mocks(counter_before, USER) + [
            exists_after_mock(f"{DOCS}/rooms/{ROOM}/members/{USER}", False),
        ],
        uid=USER, path=ROOM_PATH,
    ))
    #    **والثغرة نفسها لها شكل ثانٍ لا يُمسَك بالتصفير المباشر.** غير العضو
    #    لا يقفز إلى الصفر (فيسقط عند شرط «النقصان واحداً بالضبط»)، بل ينزل
    #    بالعدّاد درجةً في كل طلب حتى يبلغه. وهذا هو المدخل الذي يحرسه شرط
    #    `exists` وحده: بدونه يكفي `!existsAfter` — وهو صحيح دائماً لمن ليس
    #    عضواً ولا سيصير — فيُقرأ نقصانه «مغادرةً» ويُقبل.
    #    وحذف `exists` من فرع المغادرة لا يُسقط الحالة السابقة (لأن ٣ ← ٠ ليست
    #    نقصاناً واحداً)، فيبقى الإصلاح بلا شاهد حتى تُضاف هذه. وهي مقيسة: على
    #    القواعد المُطفَّرة تحمرّ هذه وحدها.
    cases.append(case(
        "NEGATIVE: غير عضو لا يُنقص memberCount (المغادرة ليست للغرباء)",
        "DENY", counter_before,
        {**counter_before, "memberCount": 2, "updatedAt": NEW_TIME},
        room_mocks(counter_before, USER) + [
            exists_after_mock(f"{DOCS}/rooms/{ROOM}/members/{USER}", False),
        ],
        uid=USER, path=ROOM_PATH,
    ))
    #    والثغرة الثانية في الفرع نفسه: عضو حالي يزيد العدّاد بلا حدّ، لأن
    #    الفرع لم يسأل «هل كنتَ عضواً قبل الطلب؟».
    cases.append(case(
        "NEGATIVE: عضو حالي لا يزيد memberCount (كان يضخّم العدّاد)",
        "DENY", counter_before,
        {**counter_before, "memberCount": 4, "updatedAt": NEW_TIME},
        room_mocks(counter_before, USER, member_before=True) + [
            exists_after_mock(f"{DOCS}/rooms/{ROOM}/members/{USER}", True),
        ],
        uid=USER, path=ROOM_PATH,
    ))

    # ── ٢) سحب طلب الدقّ: كان مرفوضاً فيُعطّل الزرّ ───────────────────────
    withdraw_before = {
        "requesterName": "محمد", "requesterHandle": "@mohamed",
        "requestedAt": NEW_TIME, "status": "pending",
    }
    cases.append(case(
        "joinRequests: الداقّ يسحب طلبه ⇒ status cancelled",
        "ALLOW", withdraw_before,
        {**withdraw_before, "status": "cancelled", "respondedAt": NEW_TIME},
        knocker_mocks(private_room, KNOCKER),
        uid=KNOCKER, path=f"{ROOM_PATH}/joinRequests/{KNOCKER}",
    ))
    #    ولا يسحب طلب غيره: الحقل `userId` في المسار لا في الطلب، فالفحص
    #    `request.auth.uid == userId` هو الفاصل.
    cases.append(case(
        "NEGATIVE: لا يسحب طلب غيره",
        "DENY", withdraw_before,
        {**withdraw_before, "status": "cancelled", "respondedAt": NEW_TIME},
        knocker_mocks(private_room, KNOCKER),
        uid=KNOCKER, path=f"{ROOM_PATH}/joinRequests/{SUCCESSOR}",
    ))
    #    **ولا يوافق على طلبه بنفسه.** الحالة كانت تسمح بأي `status`، فكان
    #    الداقّ يكتب `approved` مباشرةً على طلبه — فيسبق قرار المالك ويُلغي
    #    معنى الباب. والقاعدة الآن تحصر الحالة في `pending` و`cancelled`:
    #    الأولى إعادة كتابة، والثانية سحب. و`approved` يكتبها المالك وحده.
    cases.append(case(
        "NEGATIVE: الداقّ لا يوافق على طلبه بنفسه",
        "DENY", withdraw_before,
        {**withdraw_before, "status": "approved", "respondedAt": NEW_TIME},
        knocker_mocks(private_room, KNOCKER),
        uid=KNOCKER, path=f"{ROOM_PATH}/joinRequests/{KNOCKER}",
    ))

    # ── ٣) إعلان السحب على وثيقة الغرفة (كان يُسقط المعاملة كلها) ─────────
    withdrawn_event = {
        "id": "withdraw-p3-1", "type": "joinRequestWithdrawn", "memberId": KNOCKER,
        "memberDisplayName": "", "details": {"name": ""},
    }
    cases.append(case(
        "knock: joinRequestWithdrawn باسم فارغ ⇒ مقبول",
        "ALLOW", private_room,
        {**private_room, "updatedAt": NEW_TIME, "lastModerationEvent": withdrawn_event},
        knocker_mocks(private_room, KNOCKER), uid=KNOCKER,
    ))

    # ── ٤) صوت الهاتف: كان مقصوراً على المالك ────────────────────────────
    cases.append(case(
        "phoneAudio: عضو يطلب مشاركة صوت هاتفه",
        "ALLOW", before_room,
        {**before_room, "updatedAt": NEW_TIME,
         "phoneAudioRequest": {"userId": USER, "displayName": "سعد", "requestedAt": NEW_TIME}},
        room_mocks(before_room, USER, member_before=True),
        uid=USER, path=ROOM_PATH,
    ))
    cases.append(case(
        "NEGATIVE: عضو لا يطلب صوت الهاتف لغيره",
        "DENY", before_room,
        {**before_room, "updatedAt": NEW_TIME,
         "phoneAudioRequest": {"userId": SUCCESSOR, "displayName": "محمد", "requestedAt": NEW_TIME}},
        room_mocks(before_room, USER, member_before=True),
        uid=USER, path=ROOM_PATH,
    ))
    cases.append(case(
        "phoneAudio: المصرّح له يوقف مشاركته بنفسه",
        "ALLOW", {**before_room, "phoneAudioSharerId": USER},
        {**before_room, "updatedAt": NEW_TIME},
        room_mocks({**before_room, "phoneAudioSharerId": USER}, USER, member_before=True),
        uid=USER, path=ROOM_PATH,
    ))

    # ── ٥) السجل: العضو يكتب ذاته فقط، والإشراف للمالك ───────────────────
    cases.append(case(
        "roomLog: عضو يسجّل فقد اتصاله بنفسه ⇒ مقبول",
        "ALLOW", None,
        log_doc(type="memberConnectionLost", actorId=USER, actorName="سعد", targetId=USER),
        log_mocks(USER), uid=USER, path=log_path,
    ))
    #    الثغرة: `validRoomLogEvent` لم تكن تفحص الكاتب، فيكتب عضو عادي
    #    «طُرد فلان» في السجل — وهو مرجع الثقة في الغرفة.
    cases.append(case(
        "NEGATIVE: عضو عادي لا يزوّر حدث طرد في السجل",
        "DENY", None,
        log_doc(type="memberKicked", actorId=USER, actorName="سعد", targetId=SUCCESSOR),
        log_mocks(USER), uid=USER, path=log_path,
    ))
    cases.append(case(
        "NEGATIVE: عضو عادي لا يزوّر حدث حظر في السجل",
        "DENY", None,
        log_doc(type="memberBanned", actorId=USER, actorName="سعد", targetId=SUCCESSOR),
        log_mocks(USER), uid=USER, path=log_path,
    ))

    # ── ٦) مدير المباريات: لا يرقّي نفسه ولا يمسّ وثيقة المالك ─────────────
    gm_room = {**before_room, "gameManagerId": USER}
    gm_member = {
        "userId": USER, "displayName": "سعد", "handle": "@saad", "role": "member",
        "isBot": False, "isVoiceMutedByOwner": False, "isTextBlocked": False,
        "isGameListener": False, "isGameListenerForcedByOwner": False,
        "voiceConnectionStatus": "connected", "roomConnectionStatus": "connected",
        "joinedAt": NEW_TIME,
    }
    gm_mocks = [
        exists_mock(ROOM_PATH, True),
        get_mock(ROOM_PATH, gm_room),
        exists_mock(f"{DOCS}/users/{USER}", False),
        exists_mock(f"{DOCS}/rooms/{ROOM}/members/{USER}", True),
        exists_after_mock(f"{DOCS}/rooms/{ROOM}/members/{USER}", True),
    ]
    cases.append(case(
        "NEGATIVE: مدير المباريات لا يرقّي نفسه إلى owner",
        "DENY", gm_member, {**gm_member, "role": "owner"},
        gm_mocks, uid=USER, path=f"{ROOM_PATH}/members/{USER}",
    ))
    cases.append(case(
        "NEGATIVE: مدير المباريات لا يعدّل وثيقة المالك",
        "DENY", gm_member, {**gm_member, "role": "listener"},
        gm_mocks, uid=USER, path=f"{ROOM_PATH}/members/{OWNER}",
    ))
    #    والسماح المشروع يبقى: يضع لاعباً في وضع المتفرج.
    cases.append(case(
        "members: مدير المباريات يفرض المتفرج ⇒ مقبول",
        "ALLOW", gm_member, {**gm_member, "isGameListener": True,
                             "isGameListenerForcedByOwner": True},
        gm_mocks, uid=USER, path=f"{ROOM_PATH}/members/{USER}",
    ))
    #    **والثغرة نفسها على وثيقة الغرفة لا على وثيقة العضو.**
    #    `isSafeRoomGameManagerUpdate` كانت تسمح بكتابة `forcedSpectatorIds`
    #    كاملةً بلا سؤال عن هوية من يُدرَج، وبأي نوع حدث إشراف. فيُقعد المالك
    #    متفرجاً في غرفته، ويكتب في السجل «حُظر فلان» بلا أن يحظر أحداً.
    #    والحالات الثلاث هنا تفصل بين الفعل المشروع (فرض المتفرج على عضو)
    #    والفعلين الممنوعين — لأن منع الكل يُعطّل الميزة، وسماح الكل يُبقيها ثغرة.
    #    **و`exists(rooms/{id})` مطلوب صراحةً:** `isRoomGameManager` تسأل عنه
    #    قبل `get`، و`room_mocks` تُحاكي `get` وحدها. وغيابه يُنتج خطأً يُبلَّغ
    #    عنه رفضاً — فتمرّ الحالتان السالبتان لسبب تقني لا لسلطة، وهي الحالة
    #    التي تُخفي ثغرة بدل أن تحرسها.
    gm_room_mocks = room_mocks(gm_room, USER, member_before=True) + [
        exists_mock(ROOM_PATH, True),
    ]
    spectator_event = {
        "id": "evt-gm-1", "type": "spectatorEnabled", "memberId": SUCCESSOR,
        "memberDisplayName": "محمد", "details": {},
    }
    cases.append(case(
        "ALLOW: مدير المباريات يفرض المتفرج على عضو آخر",
        "ALLOW", gm_room,
        {**gm_room, "updatedAt": NEW_TIME,
         "forcedSpectatorIds": [SUCCESSOR], "lastModerationEvent": spectator_event},
        gm_room_mocks, uid=USER, path=ROOM_PATH,
    ))
    cases.append(case(
        "NEGATIVE: مدير المباريات لا يُقعد المالك متفرجاً",
        "DENY", gm_room,
        {**gm_room, "updatedAt": NEW_TIME,
         "forcedSpectatorIds": [OWNER],
         # **والحدث عن عضو آخر لا عن المالك.** لو جعلناه عن المالك لسقط
         # الطلب بشرط «الحدث لا يستهدف المالك» — وهو شرط آخر — فيبقى فحص
         # القائمة بلا شاهد: نُعطّله ولا يحمرّ شيء، ونظنّ القائمة محميّة
         # وهي ليست كذلك. فالفصل بين الشرطين هو ما يجعل كل واحد مُقاساً.
         "lastModerationEvent": {**spectator_event, "memberId": SUCCESSOR}},
        gm_room_mocks, uid=USER, path=ROOM_PATH,
    ))
    cases.append(case(
        "NEGATIVE: مدير المباريات لا يزوّر حدث حظر على وثيقة الغرفة",
        "DENY", gm_room,
        {**gm_room, "updatedAt": NEW_TIME,
         "lastModerationEvent": {**spectator_event, "type": "memberBanned"}},
        gm_room_mocks, uid=USER, path=ROOM_PATH,
    ))

    # ── الصداقات: الحظر لا يُنتزع من صاحبه ──────────────────────────────
    #    الثغرة كانت خطوتين: المحظور يكتب `blockedBy` باسمه فوق حظر خصمه
    #    (الفرع الأول)، ثم يستعمل فرع `rejected` — الذي يقرأ
    #    `resource.data.blockedBy` وقد صار اسمه — فيفكّ الحظر عن نفسه ويصل
    #    إلى ملف خصمه. الحالتان الأوليان تُثبتان أن الخطوتين مسدودتان،
    #    والحالتان التاليتان أن الحظر الشرعي ما زال يعمل.
    friendship_path = f"{DOCS}/friendships/{USER}__{PEER}"
    participants = [USER, PEER]
    blocked_by_peer = {
        "participants": participants,
        "requestedBy": USER,
        "requestedTo": PEER,
        "status": "blocked",
        "blockedBy": PEER,
        "createdAt": NEW_TIME,
    }
    cases.append(case(
        "NEGATIVE: المحظور لا يستولي على حقل blockedBy",
        "DENY", blocked_by_peer, {**blocked_by_peer, "blockedBy": USER},
        [], uid=USER, path=friendship_path,
    ))
    cases.append(case(
        "NEGATIVE: المحظور لا يفكّ الحظر عن نفسه",
        "DENY", blocked_by_peer, {**blocked_by_peer, "status": "rejected"},
        [], uid=USER, path=friendship_path,
    ))
    cases.append(case(
        "friendships: صاحب الحظر يفكّه بنفسه",
        "ALLOW", {**blocked_by_peer, "blockedBy": USER},
        {**blocked_by_peer, "blockedBy": USER, "status": "rejected"},
        [], uid=USER, path=friendship_path,
    ))
    cases.append(case(
        "friendships: حظر وثيقة غير محظورة يبقى ممكناً",
        "ALLOW",
        {"participants": participants, "requestedBy": USER, "requestedTo": PEER,
         "status": "accepted", "createdAt": NEW_TIME},
        {"participants": participants, "requestedBy": USER, "requestedTo": PEER,
         "status": "blocked", "blockedBy": USER, "createdAt": NEW_TIME},
        [], uid=USER, path=friendship_path,
    ))

    return cases


ERROR_MARKERS = (
    "is undefined",
    "not mocked",
    "Property",
    "Error:",
    "undefined on object",
)

# «دالة تحتاجها القاعدة ولا مُحاكي لها» — وهذا **خطأ أداة لا حكم على القواعد**.
# كان هذا يُصنَّف «متخطّى» حين ظنّنا أن `existsAfter` لا يُحاكى؛ ثم ثبت أنه
# يُحاكى (`"function": "existsAfter"`) وكذلك `getAfter`. فبقاء دالة بلا مُحاكي
# يعني أن الحالة **لم تُقيَّم أصلاً**، وتمريرها — نجاحاً أو تخطّياً — يُخفي ذلك.
# لذلك تُعدّ فشلاً صريحاً يُطالب بإضافة المُحاكي.
HARNESS_GAP_MARKERS = ("Function not found error", "not mocked")


def harness_gap_signature(result: dict) -> str | None:
    """يُعيد اسم الدالة إن كانت القاعدة استدعت دالةً بلا مُحاكي."""
    for message in result.get("debugMessages", []):
        if any(marker in message for marker in HARNESS_GAP_MARKERS):
            return message.splitlines()[0][:200]
    return None


def error_signature(result: dict) -> str | None:
    """يُعيد رسالة الخطأ إن كان الرفض ناتجاً عن **خطأ تنفيذ** لا عن منع.

    **لماذا هذا الفصل ضروري؟** المحرّك يُبلّغ عن خطأ التقييم (حقل ناقص في
    المحاكاة، دالة بلا مُحاكي) بنفس شكل الرفض. وحالة DENY «الناجحة» التي
    سببها خطأ لا تُثبت أي ضمان سلطوي: هي نجحت لأن الأدوات لم تفهم السؤال،
    لا لأن القواعد منعت. تركها تمرّ صامتةً يعني اختباراً يبدو أخضر وهو
    لا يفحص شيئاً — وهذا أسوأ من اختبار فاشل.
    """
    for message in result.get("debugMessages", []):
        if any(marker in message for marker in ERROR_MARKERS):
            return message.splitlines()[0][:200]
    return None


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--rules",
        default=None,
        help="ملف قواعد محلي: يُنشأ منه ruleset ويُختبر بلا نشر (للتجربة قبل النشر)",
    )
    parser.add_argument("--json", action="store_true", help="يطبع ردّ المحرّك الخام")
    parser.add_argument(
        "--diff",
        action="store_true",
        help="يقارن firestore.rules المحلي بمجموعة القواعد المنشورة ثم يخرج",
    )
    args = parser.parse_args()

    token = access_token()

    if args.diff:
        ruleset, created = released_ruleset(token)
        print(f"\nمجموعة القواعد **المنشورة**: {ruleset.split('/')[-1]} (أُنشئت {created})")
        print("\n── مطابقة الملف المحلي للمنشور " + "─" * 30)
        return compare_with_local(token, ruleset, str(ROOT / "firestore.rules"))

    cases = build_cases()
    payload = [{k: v for k, v in c.items() if k != "_name"} for c in cases]

    if args.rules:
        source = Path(args.rules).read_text(encoding="utf-8")
        ruleset = create_ruleset(token, source, Path(args.rules).name)
        print(f"\nمجموعة قواعد مُنشأة من الملف المحلي (غير منشورة): {ruleset.split('/')[-1]}")
    else:
        ruleset, created = released_ruleset(token)
        print(f"\nمجموعة القواعد **المنشورة**: {ruleset.split('/')[-1]} (أُنشئت {created})")

    results = run_tests(token, ruleset, payload)

    if args.json:
        print(json.dumps(results, ensure_ascii=False, indent=2))

    print(f"\n── عقد العميل ↔ القواعد ({len(cases)} حالة) " + "─" * 20)
    for spec, result in zip(cases, results):
        # `state` يعني **مطابقة التوقع** لا «مسموح»: SUCCESS = تصرّفت القواعد
        # كما توقّعنا. خلط المعنيين يقلب نتيجة كل حالة DENY إلى نجاح زائف.
        matched = result.get("state") == "SUCCESS"
        label = spec["_name"]

        gap = harness_gap_signature(result)
        if gap:
            bad(f"{label} → **لم تُقيَّم**: القاعدة استدعت دالةً بلا مُحاكي")
            print(f"           ↳ {gap}")
            continue

        signature = error_signature(result)

        if matched and signature:
            # تصرّفت كما توقّعنا لكن بسبب خطأ تنفيذ ⇒ ليست دليلاً.
            bad(f"{label} → {spec['expectation']} **بسبب خطأ تنفيذ لا منع** (غير مُثبت)")
            print(f"           ↳ {signature}")
            continue

        if matched:
            ok(f"{label} → {spec['expectation']} (كما هو متوقع)")
        else:
            bad(f"{label} → تصرّفت عكس التوقع (توقّعنا {spec['expectation']})")
            for message in result.get("debugMessages", [])[:6]:
                print(f"           ↳ {message.splitlines()[0][:200]}")

    print("\n" + "═" * 62)
    print(f"  النتائج: نجح {PASS} · فشل {FAIL}")
    print("═" * 62)
    return 1 if FAIL else 0


if __name__ == "__main__":
    sys.exit(main())
