#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""تدقيق مسار الدعوة عبر الإشعارات الخارجية (Push).

السؤال: إذا دعا صديقٌ لاعباً إلى غرفته، ووصل الإشعار على هاتف المدعوّ
وضغط عليه — هل يوجّهه لقبول الدعوة أم يدخله الغرفة مباشرة؟ وهل ينضم
تلقائياً ويفتح الميكروفون؟ وهل توجد أخطاء؟

يفحص هذا السكربت السلسلة كاملة نصياً: الإرسال → حمولة FCM → معالج
الضغط → التوجيه → القبول → فتح الميكروفون.

لا يحتاج شبكة ولا Firebase.

الاستخدام:
    python3 tool/check_invite_notification.py
"""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

APP = ROOT / "lib" / "src" / "app" / "gameplanet_app.dart"
ROOM_SCREEN = ROOT / "lib" / "src" / "features" / "rooms" / "presentation" / "room_detail_screen.dart"
CONTROLS = ROOT / "lib" / "src" / "features" / "rooms" / "presentation" / "room_detail" / "room_detail_controls.dart"
DIALOGS = ROOT / "lib" / "src" / "features" / "rooms" / "presentation" / "room_detail" / "room_detail_dialogs.dart"
INVITE_REPO = ROOT / "lib" / "src" / "features" / "rooms" / "data" / "room_invitation_repository.dart"
INBOX = ROOT / "lib" / "src" / "features" / "messages" / "presentation" / "messages_inbox_screen.dart"
VOICE = ROOT / "lib" / "src" / "features" / "rooms" / "presentation" / "room_detail" / "room_detail_voice.dart"
VOICE_CTRL = ROOT / "lib" / "src" / "features" / "rooms" / "application" / "voice_room_controller.dart"
SETTINGS = ROOT / "lib" / "src" / "shared" / "models" / "app_settings.dart"
WORKER_INDEX = ROOT / "agora_token_worker" / "src" / "index.js"
WORKER_PW = ROOT / "agora_token_worker" / "src" / "password_rooms.js"

OK: list[str] = []
FAIL: list[tuple[str, str]] = []


def read(path: Path) -> str:
    if not path.exists():
        print(f"  [FAIL] ملف مفقود: {path}")
        sys.exit(2)
    return path.read_text(encoding="utf-8")


def check(name: str, condition: bool, detail: str = "") -> None:
    if condition:
        OK.append(name)
        print(f"  [OK]   {name}")
    else:
        FAIL.append((name, detail))
        print(f"  [FAIL] {name}")
        if detail:
            print(f"         {detail}")


def section(title: str) -> None:
    print(f"\n── {title} " + "─" * max(0, 52 - len(title)))


def main() -> int:
    app = read(APP)
    screen = read(ROOM_SCREEN)
    controls = read(CONTROLS)
    dialogs = read(DIALOGS)
    repo = read(INVITE_REPO)
    inbox = read(INBOX)
    voice = read(VOICE)
    voice_ctrl = read(VOICE_CTRL)
    settings = read(SETTINGS)
    worker = read(WORKER_INDEX)
    pw = read(WORKER_PW)

    # ------------------------------------------------------------------
    section("1) حمولة الإشعار تحمل معرّف الدعوة والغرفة")
    check(
        "Worker يرسل invitationId و roomId في حمولة الدعوة",
        "invitationId: documentId" in worker and "type: 'roomInvitation'" in worker,
    )
    check(
        "حمولة الدعوة تحمل اسم المُرسِل (إعلان أمامي مُسمّى)",
        "senderDisplayName" in worker.split("roomInvitation")[1].split("friendRequest")[0],
        "الإعلان الأمامي كان يعرض نصاً عاماً بلا اسم الصديق.",
    )
    check(
        "الدعوة تنتهي بعد 3 دقائق (نافذة قصيرة معلَنة)",
        "Duration(minutes: 3)" in repo,
    )

    # ------------------------------------------------------------------
    section("2) معالج الضغط يوجّه للغرفة مع الإبقاء على مسار القبول")
    check(
        "المعالج يعالج نوع roomInvitation صراحةً",
        "notificationType == 'roomInvitation'" in app,
    )
    check(
        "المعالج يعالج نوع directMessage صراحةً",
        "notificationType == 'directMessage'" in app,
    )
    check(
        "يوجد مسار احتياطي بواسطة roomId",
        "router.go(AppRoutes.roomDetail(roomId))" in app,
    )
    # كلا مساري الإقلاع (بارد/خلفية) يتقاربان على نفس الدالة.
    check(
        "الإقلاع البارد (getInitialMessage) يمرّ بنفس منطق التوجيه",
        "getInitialMessage" in app and "_schedulePendingNotificationOpen" in app,
    )
    check(
        "العودة من الخلفية (onMessageOpenedApp) تمرّ بنفس منطق التوجيه",
        "onMessageOpenedApp" in app,
    )

    # ------------------------------------------------------------------
    section("3) شاشة الغرفة تعرض بطاقة قبول للدعوة المعلّقة (لا مسار مسدود)")
    check(
        "شاشة الغرفة تراقب الدعوات المستلمة للغرفة الحالية",
        "receivedRoomInvitationsProvider(user.id)" in screen,
        "بدونها يقف المدعوّ على «أنت لست عضواً» بلا زر قبول.",
    )
    check(
        "تقتصر البطاقة على الدعوة المعلّقة لنفس الغرفة",
        "invitation.roomId == room.id" in screen
        and "InvitationStatus.pending" in screen,
    )
    check(
        "تظهر البطاقة لغير الأعضاء فقط",
        "!isMember" in screen and "final pendingInvitation" in screen,
    )
    check(
        "واجهة القبول تعرض زرّي قبول ورفض",
        "'قبول الدعوة'" in controls and "'رفض'" in controls,
    )
    check(
        "زر القبول يحمل Semantics(button) لسهولة الوصول",
        "Semantics(" in controls and "button: true" in controls,
    )
    check(
        "زر القبول يحصل على التركيز التلقائي (autofocus) لقارئ الشاشة",
        "autofocus: true" in controls,
    )
    check(
        "الرسالة القديمة «لست عضواً» باقية كحالة احتياطية",
        "أنت لست عضواً في هذه الغرفة." in controls,
    )

    # ------------------------------------------------------------------
    section("4) القبول يمنح العضوية فعلياً (لا وهم)")
    check(
        "المعالج يستدعي acceptInvitation بالمعرّف الصحيح",
        "acceptInvitation(invitationId: invitation.id, recipientId: user.id)" in dialogs,
    )
    check(
        "الدعوة المنتهية تُرفض قبل الإرسال",
        "invitation.hasExpired" in dialogs,
    )
    check(
        "الحالة expired تُعالَج برسالة صريحة",
        "InvitationStatus.expired" in dialogs,
    )
    check(
        "الفشل يُعلَن صوتياً (StateError) لا يُبتلع",
        "on StateError catch (error)" in dialogs and "errorText(error.message)" in dialogs,
    )
    check(
        "القبول يمنح العضوية مباشرة على الخادم (تجاوز مقصود لدقّ الباب)",
        "acceptRoomInvitation" in pw,
    )
    check(
        "صندوق الرسائل لا يزال قادراً على القبول (مسار متوازٍ)",
        "acceptInvitation" in inbox,
    )
    check(
        "الرفض متاح أيضاً من شاشة الغرفة",
        "rejectInvitation" in dialogs,
    )

    # ------------------------------------------------------------------
    section("5) الميكروفون لا يُفتح على غرفة لم تُقبل بعد")
    check(
        "الانضمام الصوتي مشروط بالعضوية",
        "if (!isMember || !enabled || mutedByRoomOwner)" in voice,
        "المدعوّ غير العضو لا ينضم صوتياً.",
    )
    check(
        "فتح الميكروفون مرتبط بإعداد autoEnableMicrophone",
        "autoEnableMicrophone" in voice_ctrl,
    )
    check(
        "الإعداد الافتراضي لفتح الميكروفون معروف",
        "autoEnableMicrophone" in settings,
    )
    check(
        "المكتوم بواسطة المالك لا يُفتح له الميكروفون",
        "mutedByRoomOwner" in voice_ctrl,
    )

    # ------------------------------------------------------------------
    section("6) ضمانات منع الدعوة الخاطئة")
    check(
        "قواعد/مستودع يمنع دعوة عضو موجود بالفعل",
        "هذا العضو في الغرفة بالفعل." in repo,
    )
    check(
        "Worker يرفض الدعوة إن كان المدعوّ عضواً (alreadyMember)",
        "alreadyMember" in pw,
    )
    check(
        "Worker يتحقق أن المُرسِل ما زال عضواً وأن الغرفة قائمة",
        "senderId" in worker and "readFirestoreDocument" in worker,
    )
    check(
        "Worker يستبعد الدعوة المنتهية قبل الإرسال",
        "hasExpired" in worker,
    )

    # ------------------------------------------------------------------
    print("\n" + "═" * 62)
    print(f"  النتائج: نجح {len(OK)} · فشل {len(FAIL)}")
    print("═" * 62)
    if FAIL:
        print("\n  الحالات الفاشلة:")
        for name, detail in FAIL:
            print(f"    - {name}")
            if detail:
                print(f"      {detail}")
        return 1
    print("\n  [OK] مسار الدعوة عبر الإشعارات سليم: يوجّه للغرفة،")
    print("       ويعرض زر قبول، ولا يفتح الميكروفون قبل القبول.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
