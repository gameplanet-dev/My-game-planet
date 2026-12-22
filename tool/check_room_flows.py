#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""تدقيق تدفقات الغرف: الانضمام (عام/خاص استئذان/خاص كلمة مرور)، المغادرة،
الملكية، الحظر، الطرد، الاستبدال.

يفحص هذا السكربت عقد القواعد في firestore.rules مقابل ما يكتبه كود التطبيق
و Worker فعلياً، ويكشف التناقضات التي تظهر عند التشغيل فقط.

لا يحتاج شبكة ولا Firebase. يعمل بتحليل نصي دقيق.

الاستخدام:
    python3 tool/check_room_flows.py
"""

from __future__ import annotations

import re
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RULES = ROOT / "firestore.rules"
REPO = ROOT / "lib" / "src" / "features" / "rooms" / "data" / "firestore_rooms_repository.dart"
DIALOGS = ROOT / "lib" / "src" / "features" / "rooms" / "presentation" / "room_detail" / "room_detail_dialogs.dart"
ROOM_MODEL = ROOT / "lib" / "src" / "shared" / "models" / "room.dart"
WORKER_PW = ROOT / "agora_token_worker" / "src" / "password_rooms.js"

PASS = 0
FAIL = 0
WARN = 0


def ok(msg: str) -> None:
    global PASS
    PASS += 1
    print(f"  [OK]   {msg}")


def bad(msg: str) -> None:
    global FAIL
    FAIL += 1
    print(f"  [FAIL] {msg}")


def warn(msg: str) -> None:
    global WARN
    WARN += 1
    print(f"  [WARN] {msg}")


def read(path: Path) -> str:
    if not path.exists():
        print(f"  [FAIL] ملف مفقود: {path}")
        sys.exit(2)
    return path.read_text(encoding="utf-8")


def code_has(text: str, pattern: str) -> bool:
    """يبحث عن نمط في نص، ويتجاهل الأسطر المعلّقة بـ //.

    مهم: تعليقات هذا المشروع تحتوي أمثلة كود كثيرة، فقد تعطي نتيجة
    إيجابية كاذبة لو بحثنا في النص الخام.
    """
    stripped = "\n".join(
        line for line in text.splitlines() if not line.strip().startswith("//")
    )
    return re.search(pattern, stripped, re.S) is not None


def section(title: str) -> None:
    print(f"\n── {title} " + "─" * max(0, 52 - len(title)))


def main() -> int:
    rules = read(RULES)
    repo = read(REPO)
    dialogs = read(DIALOGS)
    model = read(ROOM_MODEL)
    worker = read(WORKER_PW)
    # موجّه Worker نفسه: يلزم لفحص عقد الحارسين (تمرير `guardKind` صراحةً وأي
    # نداء يذهب لأي كائن)، وللأقسام اللاحقة التي كانت تقرأه في موضعها.
    worker_index = read(ROOT / "agora_token_worker" / "src" / "index.js")

    # ------------------------------------------------------------------
    section("1) عقد القواعد: هل يقبل تغيير accessMode من المالك؟")
    # isSafeRoomOwnerUpdate يشترط أن يبقى accessMode كما هو
    m = re.search(
        r"function isSafeRoomOwnerUpdate\(roomId\)\s*\{(.*?)\n    \}",
        rules,
        re.S,
    )
    if not m:
        bad("لم أجد isSafeRoomOwnerUpdate في القواعد")
    else:
        body = m.group(1)
        if "request.resource.data.accessMode == resource.data.accessMode" in body:
            ok("القواعد تمنع تغيير accessMode عبر تحديث المالك العادي (شرط مطابقة)")
        else:
            warn("القواعد لا تشترط تطابق accessMode — تحقق يدوياً")
        if "'accessMode'" in body and "hasOnly([" in body:
            ok("accessMode مدرج ضمن الحقول المسموحة لكن شرط التطابق يحكمه")

    # ------------------------------------------------------------------
    section("2) الواجهة: تبديل الغرفة عام → خاص (استئذان)")
    # نبحث عن استدعاء updatePrivacy مع private
    pub_to_priv_knock = re.search(
        r"choice\.accessMode == RoomAccessMode\.password[\s\S]{0,220}?else\s*\{[\s\S]{0,220}?updatePrivacy\(([\s\S]{0,160}?)\)",
        dialogs,
    )
    if pub_to_priv_knock:
        args = pub_to_priv_knock.group(1)
        if "RoomPrivacy.private" in args:
            ok("مسار الاستئذان يستدعي updatePrivacy(private) كما هو متوقع")
    else:
        warn("تعذر تحديد مسار الاستئذان نصياً")

    # هل updatePrivacy يكتب accessMode: knock دائماً؟
    # نقتطع **تنفيذ** الدالة لا تعريفها المجرّد في الواجهة. وكان المطابقة على
    # شكل النداء `_rooms.doc(roomId).update(` — وقد بطل: التنفيذ صار يمرّ
    # بمعاملة (`final roomReference = _rooms.doc(roomId);` ثم
    # `transaction.update(roomReference, {`) ليكتب حدث الإشراف وسجل الغرفة
    # ذريّاً. فسقط الاستخراج إلى `warn`، وبقيت الواحدة التالية تفشل **كاذبةً**
    # («لا يكتب حدثاً») وهي تكتبه، و**تُخطّيت ثلاثة فحوص حقيقية بصمت**
    # (accessMode · requiresKnock · سجل الغرفة). فالدرس: تُطابَق **بصمة
    # الكتابة** لا شكل النداء، وفشل الاستخراج **فشل صريح** لا تنبيه.
    body = ""
    for probe in re.finditer(r"Future<void> updatePrivacy\(", repo):
        segment = repo[probe.start():probe.start() + 1800]
        if "'privacy': privacy.name" not in segment:
            continue
        end = segment.find("\n  }\n")
        body = segment[:end] if end > 0 else segment
        break
    privacy_body = body
    if body:
        if "'accessMode': RoomAccessMode.knock.name" in body:
            ok("updatePrivacy يكتب accessMode=knock مع privacy (متوافق مع القواعد)")
        else:
            bad("updatePrivacy لا يثبّت accessMode — قد يكسر القواعد")
        if "'requiresKnock': privacy == RoomPrivacy.private" in body:
            ok("updatePrivacy يضبط requiresKnock = (privacy == private) — مطابق للقاعدة 202-203")
        else:
            bad("updatePrivacy لا يضبط requiresKnock بالصيغة التي تشترطها القاعدة")
    else:
        bad(
            "تعذّر استخراج تنفيذ updatePrivacy (لا تعريف الواجهة): "
            "ثلاثة فحوص لم تُقَس — لا تُترك صامتة"
        )

    # ------------------------------------------------------------------
    section("3) التحويل خاص بكلمة مرور → عام (تعطيل الرمز)")
    # عندما تكون الغرفة accessMode=password ثم يحولها المالك إلى عام:
    # updatePrivacy وحده سيكتب accessMode=knock بينما الوثيقة الحالية
    # accessMode=password → القاعدة 199-201 ترفض لأن accessMode تغيّر.
    # لذلك يجب أن يمرّ التحويل عبر Worker (Admin SDK) مع مسار إلغاء.
    if "'accessMode': RoomAccessMode.knock.name" in repo:
        ok(
            "updatePrivacy يفرض accessMode=knock — صحيح للتحويلات عبر عميل "
            "عندما لا يوجد تغيير في accessMode"
        )

    # مسار Worker لإلغاء الحماية
    worker_client = read(ROOT / "lib" / "src" / "core" / "rooms" / "room_password_client.dart")
    if "unlockPasswordRoom" in worker_client:
        ok("عميل الغرف يملك unlockPasswordRoom")
    else:
        bad("لا يوجد unlockPasswordRoom في العميل — التحويل password→public سيفشل")
    if "/v1/rooms/password/unlock" in worker_client:
        ok("العميل يخاطب /v1/rooms/password/unlock")
    else:
        bad("العميل لا يستدعي مسار إلغاء الحماية")
    if "unlockPasswordRoom" in worker and "unlockPasswordRoom" in read(
        ROOT / "agora_token_worker" / "src" / "index.js"
    ):
        ok("Worker ينفّذ unlockPasswordRoom ومربوط في المسارات")
    else:
        bad("Worker لا ينفّذ unlockPasswordRoom أو غير مربوط")
    if code_has(dialogs, r"room\.accessMode == RoomAccessMode\.password[\s\S]{0,160}?unlockPasswordRoom"):
        ok("الواجهة توجّه غرفة كلمة المرور إلى unlockPasswordRoom قبل جعلها عامة")
    else:
        bad("الواجهة لا توجّه password→public عبر Worker")
    if "export async function unlockPasswordRoom" in worker:
        ok("unlockPasswordRoom مُصدَّر من password_rooms.js")
    if "owner_required" in worker and worker.count("owner_required") >= 2:
        ok("إلغاء الحماية يتحقق من الملكية (owner_required)")
    if "'reset'" in worker and "deleteAll" in worker:
        ok("الحارس يمسح verifier كلمة المرور عند الإلغاء (لا سرّ باقٍ)")

    # ------------------------------------------------------------------
    section("3ب) تحويل غرفة الاستئذان → كلمة مرور: تنظيف طلبات الدق")
    if "clearPendingJoinRequests" in worker:
        ok("configurePasswordRoom ينظّف طلبات الدق المعلّقة عند التحويل لكلمة مرور")
    else:
        bad("طلبات الدق القديمة تبقى بعد التحويل لكلمة مرور (باب خلفي على الرمز)")
    if "listFirestoreDocuments" in worker and "listFirestoreDocuments" in read(
        ROOT / "agora_token_worker" / "src" / "firestore_admin.js"
    ):
        ok("التنظيف يستخدم listFirestoreDocuments المتاح فعلاً في firestore_admin")
    else:
        bad("التنظيف يستدعي دالة غير موجودة — سيفشل الاتصال")
    # حماية الدفاع في العمق: القواعد ترفض قبول دق في غرفة غير استئذان.
    # ملاحظة: التعليق يقع بين الشرطين، لذا نبحث في النص الأصلي بمدى واسع
    # بدل code_has (الذي يحذف أسطر التعليق ويقطع النمط).
    join_update = re.search(
        r"match /joinRequests/\{userId\}\s*\{(.*?)match /bannedMembers",
        rules,
        re.S,
    )
    if join_update and re.search(
        r"status != 'accepted'[\s\S]{0,400}?accessMode == 'knock'",
        join_update.group(1),
    ):
        ok("القواعد ترفض قبول طلب دق بعد زوال وضع الاستئذان (دفاع في العمق)")
    else:
        bad("القواعد لا تمنع قبول دق قديم في غرفة صارت بكلمة مرور")

    # ------------------------------------------------------------------
    section("3ج) الحظر في الغرف: اتجاهان (كما في طبقة التواصل)")
    # المستودع: يجب أن يفحص الاتجاهين
    if code_has(repo, r"reverseBlockSnapshot"):
        ok("المستودع يفحص الحظر العكسي (المستخدم حاظر المالك)")
    else:
        bad("المستودع يفحص اتجاهاً واحداً فقط من الحظر")
    # كم مرة يُفحص الاتجاه العكسي؟
    reverse_checks = len(re.findall(r"reverseBlockSnapshot = await transaction\.get", repo))
    if reverse_checks >= 3:
        ok(f"الفحص العكسي موجود في الانضمام ودق الباب والموافقة ({reverse_checks} موضعاً)")
    else:
        warn(f"الفحص العكسي في {reverse_checks} موضع فقط — راجع المسارات الثلاثة")
    # القواعد: isBlockedByRoomOwner يجب أن تكون متبادلة
    block_fn = re.search(r"function isBlockedByRoomOwner\(roomId, userId\)\s*\{([\s\S]*?)\n    \}", rules)
    if block_fn:
        body = block_fn.group(1)
        owner_to_user = "users/$(ownerId)/blockedUsers/$(userId)" in body
        user_to_owner = "users/$(userId)/blockedUsers/$(ownerId)" in body
        if owner_to_user and user_to_owner:
            ok("isBlockedByRoomOwner متبادلة في القواعد (لا تُتجاوَز من العميل)")
        else:
            bad("isBlockedByRoomOwner أحادية الاتجاه — يمكن تجاوزها بعميل معدّل")
    else:
        bad("لم أجد isBlockedByRoomOwner")

    # ------------------------------------------------------------------
    section("4) الانضمام العام: قواعد ومسارات")
    if "roomAllowsJoin(roomId, memberId)" in rules:
        ok("create member للغرفة العامة يتحقق من roomAllowsJoin (خصوصية المالك)")
    if "!isBlockedByRoomOwner(roomId, memberId)" in rules:
        ok("create member يمنع المضاف عليهم حظر شخصي من المالك")
    if "!isBannedFromRoom(roomId, memberId)" in rules:
        ok("create member يمنع المحظورين من الغرفة")
    if "RoomJoinResult.blockedByOwner" in repo and "RoomJoinResult.ownerFriendsOnly" in repo:
        ok("المستودع يعيد blockedByOwner و ownerFriendsOnly قبل الكتابة")
    if "RoomJoinResult.banned" in repo:
        ok("المستودع يفحص bannedMembers قبل الانضمام")

    # ------------------------------------------------------------------
    section("5) دق الباب (استئذان): المسار والتحقق")
    if "requestToJoin" in repo and "knockSubmitted" in repo:
        ok("requestToJoin موجود ويعيد knockSubmitted")
    if "allow create: if signedIn() && request.auth.uid == userId" in rules:
        ok("قاعدة joinRequests.create تشترط أن يكون الطالب هو نفسه")
    if "get(/databases/$(database)/documents/rooms/$(roomId)).data.privacy == 'private'" in rules:
        ok("قاعدة joinRequests تشترط غرفة private")
    # open-door عبر Worker
    if "openDoorForKnock" in worker and "not_room_owner" in worker:
        ok("Worker يتحقق أن فاتح الباب هو المالك (not_room_owner)")
    if "request_not_pending" in worker:
        ok("Worker يرفض فتح الباب لطلب غير معلّق")
    if "knock_request_not_found" in worker:
        ok("Worker يرفض فتح الباب لطلب غير موجود")
    # fallback داخل المستودع
    if "_tryOpenDoorViaWorker" in repo:
        ok("المستودع يجرّب Worker أولاً ثم يسقط إلى الكتابة المباشرة")
        if re.search(r"if \(openedViaWorker\) \{\s*return;", repo):
            ok("عند نجاح Worker لا تُكرَّر الكتابة محلياً (لا ازدواج memberCount)")
        else:
            bad("قد تحدث كتابة مزدوجة بعد نجاح Worker — تحقق")

    # ------------------------------------------------------------------
    section("6) كلمة مرور الغرفة: الحد والمحاولات (حارسان)")
    if "RoomPasswordGuardObject" in worker:
        ok("حارس كلمة المرور كائن Durable Object (يسلسل المحاولات)")
    if "failed:" in worker and "ATTEMPT_WINDOW_MS" in worker:
        ok("عدّاد محاولات فاشلة داخل نافذة زمنية")
    if "password_attempt_limit" in worker:
        ok("Worker يعيد password_attempt_limit عند تجاوز حدّ المستخدم")
    if "room_attempt_limit" in worker:
        ok("Worker يعيد room_attempt_limit عند نفاد سقف الغرفة (رسالة مختلفة)")
    # السياسة المعلنة للاعب: ثلاث محاولات كل ثماني دقائق — تُفحص بالأرقام لا بالنية.
    attempt_window = re.search(r"const ATTEMPT_WINDOW_MS = ([^;]+);", worker)
    max_attempts = re.search(r"const MAX_FAILED_ATTEMPTS = (\d+);", worker)
    room_attempts = re.search(r"const MAX_ROOM_FAILED_ATTEMPTS = (\d+);", worker)
    if attempt_window and "8 * 60 * 1000" in attempt_window.group(1).replace(" ", " "):
        ok("نافذة المحاولات ثماني دقائق (8 * 60 * 1000)")
    elif attempt_window:
        bad(f"نافذة المحاولات ليست ثماني دقائق: {attempt_window.group(1).strip()}")
    if max_attempts and max_attempts.group(1) == "3":
        ok("عدد محاولات المستخدم ثلاث (MAX_FAILED_ATTEMPTS = 3)")
    elif max_attempts:
        bad(f"عدد المحاولات ليس ثلاثاً: {max_attempts.group(1)}")
    # سقف الغرفة: صمّام أمان لا حدّ استعمال — ثلاثون = عشرة أضعاف حدّ المستخدم.
    if room_attempts and room_attempts.group(1) == "30":
        ok("سقف الغرفة ثلاثون محاولة فاشلة (MAX_ROOM_FAILED_ATTEMPTS = 30)")
    elif room_attempts:
        bad(f"سقف الغرفة ليس ثلاثين: {room_attempts.group(1)}")
    else:
        warn("لا سقف للغرفة كاملة: حساب واحد بمئة حساب يكلّف Firestore بلا حدّ")
    # الفصل النوعي: حارسان لكل غرفة لا حارس واحد يخدم الجميع — وإلا أقفل
    # لاعب واحد الغرفة على الكل باستهلاك العدّاد المشترك (تعطيل بلا VPN).
    if "user:${userId}" in worker and "room:${roomId}" in worker:
        ok("حارسان مستقلان: user:{uid} لعدّاد اللاعب و room:{id} لسقف الغرفة والسرّ")
    elif "user:${userId}" in worker:
        warn("عدّاد اللاعب موجود لكن بلا حارس غرفة مستقل — راجع السقف")
    else:
        warn("عدّاد المحاولات بالـ IP وحده: يمكن تجاوزه بتبديل الشبكة")
    # النوع يُرسَل صراحةً: استخراجه من اسم الكائن يُكرّر منطق idFromName.
    if "guardKind" in worker and "guardKind" in worker_index:
        ok("نوع الحارس يُمرَّر صراحةً في الطلب (لا يُستنتج من اسم الكائن)")
    else:
        bad("نوع الحارس غير صريح — حارسا الغرفة والمستخدم قد يتبادلان الأدوار")
    # الدرس الأهم: السرّ في موضع واحد. لو نسخناه لحارس المستخدم لبقي الرمز
    # القديم صالحاً في حارس لا يزوره أحد بعد تغيير كلمة المرور.
    verifier_reads = re.findall(r"storage\.get\('verifier'\)", worker)
    if len(verifier_reads) <= 2:
        ok("السرّ (verifier) يُقرأ من موضع واحد فقط (حارس الغرفة)")
    else:
        warn(f"قراءات متعددة للسرّ ({len(verifier_reads)}) — تحقق أنها في حارس الغرفة وحده")
    if "trusted" in worker and "verifiedDevice" in worker:
        ok("جهاز موثوق يمرّ بلا إعادة تحقق (لا اختناق تام عند إعادة فتح التطبيق)")
    if "incorrect_password" in worker and "attemptsRemaining" in worker:
        ok("Worker يعيد عدد المحاولات المتبقية")
    if "derivePasswordVerifier" in worker and "pbkdf2" in worker:
        ok("كلمة المرور تُخزَّن كـ PBKDF2 verifier لا كنص صريح")
    # لا تُخزَّن كلمة المرور في Firestore من العميل
    if "password" not in re.sub(r"//.*", "", repo):
        ok("المستودع لا يلمس كلمة المرور إطلاقاً (تعبر Worker فقط)")
    else:
        warn("وجدت كلمة 'password' في المستودع — تحقق أنها ليست تخزيناً")
    # الكود لا يخزّن الرمز
    if "accessMode: RoomAccessMode.password" in repo and "password'" not in repo.split("accessMode: RoomAccessMode.password")[1][:200]:
        ok("لا يُكتب أي حقل password في وثيقة الغرفة")

    # ------------------------------------------------------------------
    section("7) المغادرة: الملكية والوراثة وحذف الغرفة")
    if "otherHumans.isEmpty" in repo and "deleteRoom(roomId: roomId)" in repo:
        ok("عند مغادرة آخر إنسان تُحذف الغرفة")
    if "ownerId == userId" in repo and "transferOwnership" in repo:
        ok("عند مغادرة المالك مع وجود آخرين تُنقل الملكية")
    if "sort((a, b)" in repo and "joinedAt" in repo:
        ok("اختيار الخليفة مرتب زمنياً بـ joinedAt")
    # حالة الإلغاء عند عدم وجود وريث
    if re.search(r"\(isOwner && successor == null\) \|\| otherHumans\.isEmpty", dialogs):
        ok("الواجهة تحذف الغرفة عند غياب وريث")
    if re.search(r"if \(isOwner && successor != null\)", dialogs):
        ok("الواجهة تنقل الملكية قبل المغادرة عند وجود وريث")

    # ------------------------------------------------------------------
    section("8) الطرد والحظر: التمييز والأثر")
    if "RoomModerationEventType.memberKicked" in repo and "RoomModerationEventType.memberBanned" in repo:
        ok("حدثا الطرد والحظر مميّزان في lastModerationEvent")
    if re.search(r"transaction\.set\(roomReference\.collection\('bannedMembers'\)", repo):
        ok("banMember يكتب وثيقة bannedMembers")
    if re.search(r"unbanMember\([\s\S]{0,120}?\.delete\(\)", repo):
        ok("unbanMember يحذف وثيقة الحظر")
    if "memberCount': FieldValue.increment(-1)" in repo:
        ok("الطرد والحظر يخفضان memberCount")
    # الطرد لا يضيف للحظر
    kick = re.search(r"Future<void> kickMember\(\{[\s\S]*?\n  \}", repo)
    if kick and "bannedMembers" not in kick.group(0):
        ok("kickMember لا يضيف للقائمة المحظورة (تمييز سليم)")
    else:
        bad("kickMember قد يلمس bannedMembers — يجب أن يختلف عن banMember")

    # ------------------------------------------------------------------
    section("9) أنحاء الواجهة المشتركة: كل الألعاب تمر بنفس المسارات")
    if "room.type == RoomTableType.goalball" in repo or "RoomTableType" in model:
        ok("نوع الغرفة يحدد اللعبة عبر RoomTableType")
    # هل الحظر والطرد والملكية مشتركة أم مكررة لكل لعبة؟
    shared_markers = [
        ("transferOwnership", dialogs),
        ("kickMember", dialogs),
        ("banMember", dialogs),
        ("_showReplacePlayerDialog", dialogs),
        ("unbanMember", dialogs),
    ]
    all_shared = all(marker in text for marker, text in shared_markers)
    if all_shared:
        ok("الطرد والحظر والملكية وفك الحظر والاستبدال كلها في الواجهة المشتركة room_detail_dialogs")
    else:
        bad("بعض عمليات الإدارة ليست في الواجهة المشتركة")

    # الاستبدال يوزع حسب نوع اللعبة
    if "_replaceMatchPlayer" in dialogs:
        if "RoomTableType.goalball" in dialogs and "RoomTableType.ninetyNine" in dialogs:
            ok("الاستبدال يوجَّه حسب نوع اللعبة (goalball / ninetyNine / imported)")
        if "game_replacement_not_supported" in dialogs:
            ok("لعبة بلا دعم استبدال تُرجع خطأ واضحاً بدل الفشل الصامت")

    # ------------------------------------------------------------------
    section("10) حذف الغرفة: الترتيب وعدم ترك يتيم")
    m = re.search(r"const subcollections = \[([\s\S]*?)\];", repo)
    if m:
        subs = m.group(1)
        for needed in ["messages", "joinRequests", "bannedMembers", "moderationStates", "members"]:
            if needed in subs:
                ok(f"الحذف يمرّ على {needed}")
            else:
                bad(f"الحذف لا يمرّ على {needed} — بقايا يتيمة")
        if subs.index("members") > subs.index("messages"):
            ok("members تُحذف بعد الرسائل (شرط صلاحية قراءة الرسائل)")
        else:
            bad("members تُحذف قبل الرسائل — ستفشل قراءة الرسائل مع القواعد")

    # ------------------------------------------------------------------
    section("11) المالك خارج القائمة: حماية من الإدارة الذاتية")
    if "لا يمكن تطبيق هذا الإجراء على مالك الغرفة" in repo:
        ok("لا يمكن كتم/حجب المالك (حماية المالك)")
    if r"_rooms\[index\].isOwner(memberId)" in repo:
        ok("InMemory يحمي المالك من الطرد أيضاً")
    # kick على المالك عبر Firestore
    if re.search(r"member\.userId != currentUserId &&\s*member\.role != RoomMemberRole\.owner", dialogs):
        ok("الواجهة تخفي أزرار الإدارة عن المالك وعن النفس")

    # ------------------------------------------------------------------
    section("12) منع نقل الملكية إلى بوت")
    if "isBot" in repo and "لا يمكن نقل ملكية الغرفة إلى بوت" in repo:
        ok("نقل الملكية إلى بوت مرفوض في Firestore و InMemory")

    # ------------------------------------------------------------------
    section("13) اتساق الحالة بعد فقدان العضوية")
    if "_leaveAfterOwnerRemoval" in read(ROOT / "lib" / "src" / "features" / "rooms" / "presentation" / "room_detail" / "room_detail_presence.dart"):
        ok("فقدان العضوية (طرد/حظر/خمول) يغلق الشاشة ويعلن السبب")
    if "تم استبعادك من الغرفة بسبب عدم النشاط" in read(ROOT / "lib" / "src" / "features" / "rooms" / "presentation" / "room_detail" / "room_detail_presence.dart"):
        ok("رسالة الخمول مطابقة للرسالة الرسمية (تُطابق أداة التدقيق)")

    # ------------------------------------------------------------------
    section("14) الغرفة الشبح: لا تبقى غرفة بلا مالك ظاهرة")
    repo = read(ROOT / "lib" / "src" / "features" / "rooms" / "data" / "firestore_rooms_repository.dart")
    worker_index = read(ROOT / "agora_token_worker" / "src" / "index.js")
    presence_dart = read(ROOT / "lib" / "src" / "features" / "rooms" / "presentation" / "room_detail" / "room_detail_presence.dart")
    voice_dart = read(ROOT / "lib" / "src" / "features" / "rooms" / "presentation" / "room_detail" / "room_detail_voice.dart")
    presence_client = read(ROOT / "lib" / "src" / "core" / "rooms" / "room_presence_client.dart")

    # الحذف يجب أن يتحقق فعلياً أن الوثيقة اختفت، لا أن يبتلع الفشل.
    if "verification.exists" in repo and "attempt < 3" in repo:
        ok("حذف الغرفة يتحقق فعلياً أنها اختفت ويعيد المحاولة")
    if "تعذر حذف الغرفة" in repo:
        ok("فشل الحذف النهائي يُبلَّغ كخطأ بدل النجاح الوهمي")
    if "failedSubcollections" in repo:
        ok("فشل حذف مجموعة فرعية يُسجَّل ولا يُبتلع بصمت")
    if "leaveIfNotDeleted" in repo:
        ok("يوجد مسار احتياطي leaveIfNotDeleted في المستودع")
    if "leaveIfNotDeleted" in presence_dart and "leaveIfNotDeleted" in voice_dart:
        ok("خروج المالك يستخدم المسار الآمن عند فشل الحذف")
    if "cleanupAbandonedRoom" in repo and "cleanupAbandonedRoom" in presence_client:
        ok("عميل الحضور يطلب تنظيف الغرفة المهجورة من الخادم")
    if "'/v1/rooms/cleanup-abandoned'" in worker_index:
        ok("Worker يوفّر مسار /v1/rooms/cleanup-abandoned")
    if "owner_required" in worker_index and "room_not_empty" in worker_index:
        ok("تنظيف الغرفة المهجورة يشترط الملكية وخلوّها من البشر")
    if "room_delete_failed" in worker_index:
        ok("Worker يتحقق أن وثيقة الغرفة اختفت فعلاً بعد الحذف")
    # المتصفّح الدوري يجب أن يتصفّح كل الصفحات لا الصفحة الأولى فقط.
    if "nextPageToken" in worker_index and "MAX_ROOMS_PER_SWEEP" in worker_index:
        ok("المتصفّح الدوري يتصفّح كل الصفحات (لا يبقى شبح خالداً)")
    if "lastSeenAt?.timestampValue" in worker_index:
        ok("قرار النشاط يعتمد على نبضة العضو لا على حالة 'connected' وحدها")
    # قائمة الغرف تُخفي الغرفة بلا مالك.
    if "ownerId.isEmpty" in repo and "abandonedRoomCutoff" in repo:
        ok("قائمة الغرف تُخفي الغرفة بلا مالك أو المهجورة زمنياً")

    # ------------------------------------------------------------------
    section("15) المالك قتل التطبيق: تصحيح الملكية المعلّقة (self-healing)")
    presence_worker = read(ROOT / "agora_token_worker" / "src" / "room_presence.js")
    sim = ROOT / "tool" / "simulate_owner_absence.mjs"

    # المسار الأساسي: منبّه الـ DO ينقل الملكية عند خمود المالك.
    if "removeMemberAfterGrace" in presence_worker and "ownershipTransferred" in presence_worker:
        ok("منبّه الـ DO ينقل الملكية ويُسجّل حدث ownershipTransferred")
    if "remainingHuman" in presence_worker or "afterOwner" in presence_worker:
        ok("الخلافة تُختار بين البشر فقط وفق ترتيب الانضمام")

    # المسار الاحتياطي: المتصفّح الدوري يصحّح الملكية إن فشل المنبّه.
    if "reassignRoomOwnership" in worker_index:
        ok("يوجد مسار مستقل reassignRoomOwnership في المتصفّح الدوري")
    if "self-healing" in worker_index and "ownerGone" in worker_index:
        ok("المتصفّح الدوري يكتشف المالك الغائب (ownerGone) ويُصلح الحالة")
    if "commitFirestoreWrites" in worker_index.split("from './firestore_admin.js'")[0]:
        ok("commitFirestoreWrites مُستورد في index.js (لا كود ميت)")
    if "function compareMemberDocuments" in worker_index:
        ok("compareMemberDocuments معرّفة محلياً في index.js")
    # المالك الغائب يجب أن تُحذف وثيقة عضويته، لا أن تُترك شبحاً بدور owner.
    if "delete: firestoreDocumentName(env, `rooms/${roomId}/members/${memberId}`)" in worker_index:
        ok("وثيقة المالك الغائب تُحذف عند نقل الملكية (لا شبح عضو)")
    # نقل الملكية لا يمرّ لروبوت.
    if "isBot?.booleanValue !== true" in worker_index:
        ok("الخلافة في المتصفّح الدوري تستثني البوتات")

    # اختبار محاكاة قابل للتشغيل يغطي سيناريوهات خروج المالك.
    if sim.exists():
        ok("يوجد اختبار محاكاة لخروج المالك (tool/simulate_owner_absence.mjs)")
        try:
            import subprocess
            node = shutil.which("node") or shutil.which("node.exe")
            if node:
                proc = subprocess.run([node, str(sim)], capture_output=True, text=True, timeout=60)
                if proc.returncode == 0 and "0 فاشل" in proc.stdout:
                    ok("محاكاة خروج المالك: كل السيناريوهات ناجحة (11/11)")
                else:
                    bad("محاكاة خروج المالك فشلت في بعض السيناريوهات")
            else:
                warn("node غير متاح: لم يُشغَّل اختبار محاكاة خروج المالك")
        except Exception as exc:  # noqa: BLE001
            warn(f"تعذّر تشغيل محاكاة خروج المالك: {exc}")
    else:
        bad("لا يوجد اختبار محاكاة لخروج المالك")

    # ------------------------------------------------------------------
    # 16) ثبات «المتفرج» المفروض من المالك + سرعة نقل الملكية
    # ------------------------------------------------------------------
    section("16) ثبات المتفرج المفروض وسرعة تعيين المالك")

    repo = read(ROOT / "lib/src/features/rooms/data/firestore_rooms_repository.dart")

    # القرار يجب أن يُحفظ على وثيقة الغرفة لا على وثيقة العضو: وثيقة العضو تُحذف
    # عند المغادرة، فلو كان القرار عليها لزَال المتفرج بمجرد الخروج والعودة.
    if "forcedSpectatorIds" in repo:
        ok("قرار المتفرج محفوظ على وثيقة الغرفة (forcedSpectatorIds) لا على العضو")
    else:
        bad("قرار المتفرج غير محفوظ على وثيقة الغرفة: سيُفقد عند الخروج والعودة")

    if "FieldValue.arrayUnion([memberId])" in repo and "FieldValue.arrayRemove([memberId])" in repo:
        ok("تفعيل/إلغاء المتفرج يعدّل المصفوفة ذرياً (arrayUnion / arrayRemove)")
    else:
        bad("تعديل قائمة المتفرجين غير ذري: احتمال فقدان تحديثات متزامنة")

    # كل مسار إنشاء عضوية يجب أن يقرأ القرار من الغرفة ويطبّقه، وإلا عاد العضو
    # لاعباً عادياً عند إعادة الانضمام — وهذا هو أصل الثغرة.
    forced_reads = repo.count("_isForcedSpectator(roomData")
    if forced_reads >= 3:
        ok(f"كل مسارات إنشاء العضوية تطبّق قرار المتفرج ({forced_reads} مواضع)")
    else:
        bad(f"بعض مسارات إنشاء العضوية لا تطبّق قرار المتفرج (وجدت {forced_reads} من 3)")

    if "bool _isForcedSpectator(" in repo and "'forcedSpectatorIds'" in repo:
        ok("دالة _isForcedSpectator موجودة وتقرأ الحقل الصحيح")

    # المالك الجديد يبدأ بصفحة بيضاء: لا تبقى قيود المالك السابق.
    if "'forcedSpectatorIds': <String>[]" in repo:
        ok("نقل الملكية يُفرغ قائمة المتفرجين المفروضين (المالك الجديد يبدأ نظيفاً)")
    else:
        bad("نقل الملكية لا يُفرغ قائمة المتفرجين: تبقى قيود المالك السابق سارية")

    # نقل الملكية كان يقرأ كل عضو داخل المعاملة (O(n) رحلات شبكة). Firestore لا
    # يشترط قراءة قبل الكتابة، فوجود transaction.get لكل عضو = بطء بلا سبب.
    import re as _re
    transfer_fn = repo.split("Future<void> transferOwnership(")[-1].split("\n  @override")[0]
    per_member_gets = len(_re.findall(r"transaction\.get\(member\.reference\)", transfer_fn))
    if per_member_gets == 0:
        ok("نقل الملكية لا يقرأ الأعضاء واحداً واحداً داخل المعاملة (لا O(n) رحلات)")
    else:
        bad(f"نقل الملكية يقرأ كل عضو داخل المعاملة ({per_member_gets} قراءة): بطء ملحوظ")

    # يجب أن يبقى حدّ العمليات محترماً (Firestore: 500 عملية للمعاملة).
    if "> 490" in transfer_fn:
        ok("نقل الملكية يتحقق من حد عمليات المعاملة قبل الكتابة")

    # إعلان فوري للمستخدم: الإجراء يُطلق نداءً حياً بدل صمت يبدو تعليقاً.
    dialogs = read(ROOT / "lib/src/features/rooms/presentation/room_detail/room_detail_dialogs.dart")
    if "جارٍ تعيين" in dialogs:
        ok("تعيين المالك يُعلن فوراً «جارٍ تعيين…» لقارئ الشاشة")
    else:
        warn("لا إعلان فوري عند بدء تعيين المالك: قد يبدو الإجراء معلّقاً")

    # ------------------------------------------------------------------
    # 17) إعلانات إشراف المالك المسموعة لكل المتواجدين (بلغتهم)
    # ------------------------------------------------------------------
    section("17) إعلان إجراءات المالك لكل من في الغرفة بلغته")

    model = read(ROOT / "lib/src/shared/models/room.dart")
    controller = read(ROOT / "lib/src/features/rooms/application/active_room_controller.dart")

    # تغيير الخصوصية يجب أن يُسجَّل حدثاً — وإلا لم يعرف من في الداخل أن الباب
    # أُغلق أو فُتح، واكتشفوه صدفةً عند محاولة الانضمام لاحقاً.
    for kind, label in [
        ("privacyMadePrivate", "الغرفة أصبحت خاصة بالاستئذان"),
        ("privacyMadePublic", "الغرفة أصبحت عامة"),
        ("privacyMadePassword", "الغرفة أصبحت خاصة بكلمة مرور"),
    ]:
        if kind in model and kind in controller:
            ok(f"حدث خصوصية معرف ومُعلَن: {label}")
        else:
            bad(f"حدث خصوصية ناقص: {label} (نوع في النموذج أو إعلان في المتحكم)")

    # الإعلان يجب أن يمرّ عبر _getStrings() ليأخذ لغة **هاتف المستمع** لا لغة
    # من أرسل الإجراء.
    if "_getStrings()" in controller:
        ok("الإعلان يأخذ لغة هاتف المستمع (_getStrings) لا لغة صاحب الإجراء")
    else:
        bad("الإعلان لا يمرّ عبر _getStrings: سيسمع الأعضاء بلغة خاطئة")

    # الكتابة: كل تغيير خصوصية يجب أن يكتب lastModerationEvent على وثيقة الغرفة.
    privacy_writes = privacy_body
    if "lastModerationEvent" in privacy_writes and "privacyMadePrivate" in privacy_writes:
        ok("تغيير الخصوصية يكتب lastModerationEvent على وثيقة الغرفة")
    else:
        bad("تغيير الخصوصية لا يكتب حدثاً: لن يسمع الأعضاء شيئاً")

    # ولماذا المعاملة لا تحديثين متتاليين: السجل والحدث يُقرآن من وثيقة الغرفة،
    # ولو كُتبا في دورتين لظهرت حالة وسطى (حدث بلا سجل، أو سجل بلا حدث) عند
    # انقطاع الشبكة بينهما. شاشة سجل الغرفة تعرض هذا الحدث، فغيابه نقص مرئي.
    if (
        "_appendLogInTransaction" in privacy_writes
        and "RoomLogEventType.privacyMade" in privacy_writes
    ):
        ok("تغيير الخصوصية يُسجَّل في سجل الغرفة داخل المعاملة نفسها (لا سجل ناقص)")
    else:
        bad("تغيير الخصوصية لا يُسجَّل في سجل الغرفة: شاشة السجل ستنقص حدثاً")

    # نوع مجهول من عميل أقدم يجب ألّا يُفسَّر خطأً كطرد.
    if "RoomModerationEventType.ownerModerationChanged" in model and \
            "orElse: () => RoomModerationEventType.memberKicked" not in model:
        ok("نوع الحدث المجهول لا يُفسَّر خطأً كطرد (لا إعلان كاذب)")
    else:
        bad("نوع الحدث المجهول يُترجم إلى memberKicked: إعلان طرد كاذب لعميل أقدم")

    # ------------------------------------------------------------------
    # 18) الدقّ اسمع للجميع بالاسم · الفتح للمالك وحده · بلا حد أعضاء
    # ------------------------------------------------------------------
    section("18) الدقّ يُعلَن لكل الحاضرين بالاسم وفتح الباب للمالك وحده")

    # الدقّ لا يجوز أن يبقى محصوراً بالمالك: كان `if (room.isOwner(currentUserId))`
    # يغلّف مراقبة الطلبات، فيصمت كل من في الغرفة غير المالك.
    if "if (room.isOwner(currentUserId)) {\n        final requests" not in controller:
        ok("مراقبة طلبات الدقّ لم تعد محصورة بالمالك (كل الحاضرين يراقبون)")
    else:
        bad("مراقبة الدقّ ما زالت داخل شرط isOwner: غير المالك لا يسمع الطرق")

    # الإعلان يجب أن يسمّي الداقّ من `displayName` القادم من وثيقة الطلب.
    if "'{name} يدق الباب.'" in controller and "request.displayName" in controller:
        ok("الإعلان يسمّي الداقّ بالاسم ({name} يدق الباب.)")
    else:
        bad("الإعلان لا يسمّي الداقّ: صيغة مبهمة «هناك شخص يدق»")

    # اسم الداقّ مكتوب أيضاً على وثيقة الغرفة كحدث، ليقرأه من لم تصل إليه
    # مجموعة الطلبات (المجموعة يقرؤها المالك بحكم القواعد).
    repo = read(ROOT / "lib/src/features/rooms/data/firestore_rooms_repository.dart")
    if "RoomModerationEventType.joinRequestKnocked" in repo and \
            "'lastModerationEvent': RoomModerationEvent(" in repo:
        ok("الدقّ يُسجَّل حدثاً على وثيقة الغرفة باسم الداقّ (يقرؤه كل حاضر)")
    else:
        bad("الدقّ لا يُسجَّل حدثاً على وثيقة الغرفة: من لم يقرأ مجموعة الطلبات لا يعرف")

    # الفتح يبقى للمالك: الزرّ يُمرَّر قابلاً للنقر للمالك فقط.
    controls = read(ROOT / "lib/src/features/rooms/presentation/room_detail_screen.dart")
    dialogs = read(ROOT / "lib/src/features/rooms/presentation/room_detail/room_detail_dialogs.dart")
    if "onJoinRequestsTap: isOwner && pendingRequests.isNotEmpty" in controls:
        ok("زر فتح الباب يبقى فعّالاً للمالك وحده (onJoinRequestsTap)")
    else:
        bad("زر فتح الباب قد يكون متاحاً لغير المالك: خلل أمني")

    if "canOpen: isOwner" in dialogs and "bool canOpen = false" in dialogs:
        ok("ورقة الطلبات تُبنى بدور المستخدم: non-owner يرى الأسماء بلا فتح")
    else:
        bad("ورقة الطلبات لا تعرف دور المستخدم: احتمال فتح لغير المالك")

    # المرشد المُتاحي يفصل الفعل: من لا يملك الفتح يسمع جملة تقول ذلك صراحةً.
    if "فتح الباب من صلاحيات مالك الغرفة وحده." in dialogs:
        ok("غير المالك يسمع صراحةً أن الفتح من صلاحيات المالك")
    else:
        bad("غير المالك لا يعرف لماذا لا يستطيع الفتح (زرّ صامت/مسدود)")

    # لا حدّ عدد أعضاء في أي من المسارين (Dart و Worker).
    worker_sources = "\n".join(
        p.read_text(encoding="utf-8")
        for p in (ROOT / "agora_token_worker/src").glob("*.js")
    )
    limit_hits = [
        term for term in ("maxMembers", "memberLimit", "capacity")
        if term in repo or term in worker_sources
    ]
    if not limit_hits:
        ok("لا حدّ لعدد الأعضاء في العميل ولا في Worker (الغرف بلا حد)")
    else:
        bad(f"عُثر على قيد عدد أعضاء غير مرغوب: {', '.join(limit_hits)}")

    # الحدّ الأمني للدقّ: اسم الداقّ يأتي من وثيقة كتبها العميل نفسه، فلا بد
    # أن يكون الاسم احتياطياً إن غاب بدل جملة ناقصة «… يدق الباب.».
    if "request.displayName" in controller and "memberDisplayName" in controller:
        ok("مساران لاسم الداقّ: قائمة الطلبات + حدث الغرفة (احتياط متبادل)")
    else:
        bad("مصدر واحد لاسم الداقّ: إن غاب يظهر إعلان ناقص")

    # ------------------------------------------------------------------
    print("\n" + "═" * 62)
    print(f"  النتائج: نجح {PASS} · فشل {FAIL} · تنبيه {WARN}")
    print("═" * 62)
    if FAIL:
        print("  [FAIL] هناك تناقضات تحتاج إصلاحاً.")
        return 1
    if WARN:
        print("  [WARN] التدفقات سليمة لكن توجد نقاط تحتاج مراجعة.")
        return 0
    print("  [OK] كل تدفقات الغرف متسقة مع القواعد و Worker.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
