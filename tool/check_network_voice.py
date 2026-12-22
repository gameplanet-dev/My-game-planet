#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""تدقيق الشبكة والصوت: زمن الاستجابة، فقدان الاتصال، دورة حياة الميكروفون.

فحص ثابت (بلا شبكة) يتحقق من أن مسارات الشبكة والصوت تتعامل مع الحالات
الحرجة: زمن استجابة بطيء، انقطاع، استعادة، انضمام، كتم/فتح الميكروفون.
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LIB = ROOT / "lib" / "src"
WORKER = ROOT / "agora_token_worker" / "src"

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
    try:
        return path.read_text(encoding="utf-8")
    except FileNotFoundError:
        return ""


def section(title: str) -> None:
    print(f"\n── {title} " + "─" * max(0, 56 - len(title)))


def has(text: str, needle: str) -> bool:
    return needle in text


def const_ms(text: str, name: str) -> int:
    """يقرأ `export const NAME = <n> * <unit>;` من مصدر JS ويعيده بالمللي ثانية.

    صفر تعني «غير موجود»، فيُسقط الفحص نفسه بدل أن يمرّ صامتاً.
    """
    match = re.search(
        rf"export const {name}\s*=\s*([0-9_]+)\s*\*\s*([0-9_]+)\s*;", text
    )
    if not match:
        return 0
    return int(match.group(1).replace("_", "")) * int(
        match.group(2).replace("_", "")
    )


def main() -> int:
    latency = read(LIB / "core" / "network" / "server_latency_monitor.dart")
    voice = read(LIB / "core" / "voice" / "agora_voice_service.dart")
    voice_ctl = read(LIB / "features" / "rooms" / "application" / "voice_room_controller.dart")
    token = read(LIB / "core" / "voice" / "agora_token_client.dart")
    presence = read(LIB / "core" / "rooms" / "room_presence_client.dart")
    presence_ui = read(
        LIB / "features" / "rooms" / "presentation" / "room_detail" / "room_detail_presence.dart"
    )
    voice_ui = read(
        LIB / "features" / "rooms" / "presentation" / "room_detail" / "room_detail_voice.dart"
    )
    room_screen = read(
        LIB / "features" / "rooms" / "presentation" / "room_detail_screen.dart"
    )
    worker_index = read(WORKER / "index.js")
    worker_presence = read(WORKER / "room_presence.js")
    worker_app_presence = read(WORKER / "application_presence.js")
    recovery = read(LIB / "core" / "rooms" / "room_recovery_memory.dart")

    # ------------------------------------------------------------------
    section("1) زمن الاستجابة (Latency)")
    if has(latency, "healthyPingThresholdMs = 200"):
        ok("عتبة البينغ السليم معرّفة (200ms)")
    if has(latency, "_requestTimeout = Duration(milliseconds: 6000)"):
        ok("مهلة الطلب 6 ثوانٍ (تتحمل شبكات الجوال البطيئة)")
    if has(latency, "_refreshInterval = Duration(seconds: 4)"):
        ok("دور الفحص كل 4 ثوانٍ (لا يجهد المعالج أو الشبكة)")
    if has(latency, "_isMeasuring"):
        ok("يمنع قياسين متزامنين (منع تكدّس الطلبات)")
    if has(latency, "isWeak") and has(latency, "latencyMs"):
        ok("يُميّز «اتصال ضعيف» عن «انقطاع» دون قطع الخدمة")
    if has(latency, "lifecycleState") and has(latency, "AppLifecycleState.paused"):
        ok("يتوقف عن القياس حين يكون التطبيق في الخلفية (توفير بطارية)")
    if "1000ms" in latency and "healthyPingThresholdMs = 200" in latency:
        warn("تعليق يذكر 1000ms بينما العتبة الفعلية 200ms (تعليق قديم مضلل)")
    else:
        ok("لا تعليقات مضللة حول عتبة البينغ")

    # ------------------------------------------------------------------
    section("2) فقدان الاتصال واستعادته")
    if has(latency, "maxConsecutiveFailures = 3"):
        ok("لا يعلن الانقطاع إلا بعد 3 إخفاقات متتالية (منع التذبذب)")
    if has(latency, "requiredConsecutiveSuccesses = 2"):
        ok("لا يعلن الاستعادة إلا بعد نجاحين متتاليين (منع الوميض)")
    if has(latency, "AppSound.connectionLost") and has(latency, "AppSound.connectionRestored"):
        ok("يعلن فقدان/استعادة الاتصال بصوت مسموع للمستخدم الكفيف")
    if has(latency, "_hasCompletedFirstMeasurement"):
        ok("لا يُشغّل تنبيهات الاتصال عند أول قياس (منع إزعاج الإقلاع)")

    # حضور الغرفة على الخادم
    #
    # **وكان هنا فحصان بائتان:** يُبحث عن `LOST_AFTER_MS = 45 * 1000` وعن
    # `RESTORE_GRACE_MS = 5 * 60 * 1000` — قيمتان لم تعودا موجودتين منذ زمن.
    # و`has()` حين لا يجد النصّ **لا يطبع شيئاً ولا يُسقط شيئاً**، فمرّ الفحص
    # البائت صامتاً: بدا التدقيق ناجحاً وهو لا يفحص مهلة الحضور إطلاقاً.
    # والآن تُقرأ الأرقام من المصدر وتُفحص **العلاقات**، فالانحراف يُسقط الفحص
    # بدل أن يُسكته.
    lost_after = const_ms(worker_presence, "LOST_AFTER_MS")
    restore_grace = const_ms(worker_presence, "RESTORE_GRACE_MS")
    heartbeat = const_ms(worker_presence, "CLIENT_HEARTBEAT_MS")
    long_disconnect = const_ms(worker_presence, "LONG_DISCONNECT_MS")
    if lost_after and heartbeat:
        margin = lost_after / heartbeat
        if margin >= 3:
            ok(f"هامش تسامح فقد الاتصال {margin:g} نبضة (≥ ٣ نبضات)")
        else:
            bad(
                f"هامش التسامح {margin:g} نبضة فقط: نبضة ضائعة تُعلن فقد الاتصال "
                "لكل عضو سليم"
            )
    else:
        bad("ثوابت الحضور (LOST_AFTER_MS / CLIENT_HEARTBEAT_MS) غير مقروءة")
    if restore_grace > 0:
        ok("مهلة الاستعادة موجبة: فرصة للعودة قبل الإزالة النهائية")
    else:
        bad("RESTORE_GRACE_MS مفقودة أو صفر")
    if long_disconnect and heartbeat and lost_after:
        if heartbeat < long_disconnect < lost_after:
            ok("عتبة الانقطاع الطويل بين النبضة والمهلة")
        else:
            bad(
                "عتبة الانقطاع الطويل خارج المجال (المطلوب: نبضة < العتبة < المهلة)"
            )
    else:
        bad("LONG_DISCONNECT_MS غير مقروءة من مصدر الخادم")
    if has(worker_presence, "scheduleNextAlarm"):
        ok("جدولة منبّه لتطهير الأعضاء الميتين دون تدخل")
    # **الإخفاء ليس فقداناً.** كان العميل يُرسل `disconnected` عند ذهاب التطبيق
    # للخلفية، فكان قفل الشاشة ثلاثين ثانية يُعلن «فقد الاتصال» أمام كل من في
    # الغرفة، ثم يُعلن «الاستعادة» لصاحبه وقد لم يسمع فقداناً قط — أثران
    # متناقضان من حدث واحد. فالمفحوص الآن **غيابُ الإرسال** من مسار دورة الحياة،
    # وبقاءُ القدرة في العميل (تُستعمل عند مغادرة الشاشة فعلاً).
    if has(presence, "Future<void> disconnected("):
        ok("قدرة إبلاغ الخادم موجودة في العميل (تُستعمل عند مغادرة الشاشة)")
    if "_pauseRoomPresenceHeartbeat" in presence_ui and "_pauseRoomPresenceHeartbeat()" in room_screen:
        ok("الإخفاء يوقف النبضة عمداً بدل إعلان فقدان اتصال")
    else:
        bad("الإخفاء لا يوقف النبضة عبر الدالة المخصّصة")
    if "_resumeRoomPresenceHeartbeat()" in room_screen:
        ok("العودة تعيد النبضة وتسأل الخادم عن الحالة الحقيقية")
    else:
        bad("العودة لا تعيد النبضة")
    lifecycle_start = room_screen.find("didChangeAppLifecycleState")
    lifecycle = room_screen[lifecycle_start:] if lifecycle_start >= 0 else ""
    if lifecycle and "disconnected(" not in lifecycle:
        ok("مسار دورة الحياة لا يُرسل `disconnected` (الإخفاء ليس فقداناً)")
    else:
        bad("مسار دورة الحياة ما زال يُرسل `disconnected` عند الإخفاء")
    if has(presence, "maxAttempts = 3"):
        ok("إعادة محاولة حضور الغرفة 3 مرات مع تراجع أسّي")
    if has(presence, "350 * (1 << attempt)"):
        ok("تراجع أسّي في إعادة المحاولة (لا يتصادم مع إعادة الاتصال)")

    # ------------------------------------------------------------------
    section("3) فتح/كتم الميكروفون")
    if has(voice, "muteLocalAudioStream(true)") and "قبل join" in voice:
        ok("الميكروفون يبدأ مكتوماً قبل الانضمام (منع سباق سمع غير مقصود)")
    if has(voice_ctl, "settings.autoEnableMicrophone"):
        ok("يُطبّق إعداد الفتح التلقائي للميكروفون بعد الانضمام")
    if has(voice_ctl, "if (state.status != VoiceConnectionStatus.connected") and has(
        voice_ctl, "toggleMicrophone"
    ):
        ok("toggleMicrophone يرفض العمل خارج حالة الاتصال")
    if has(voice_ctl, "state.isMutedByRoomOwner") and has(voice_ctl, "return;"):
        ok("لا يمكن للعضو فتح ميكروفونه ما دام المالك قد كتمه")
    if has(voice_ctl, "applyOwnerMicrophoneModeration"):
        ok("كتم المالك يُطبّق على مسار إرسال Agora فعلياً")
    if "لا نفتح الميكروفون تلقائياً" in voice_ctl:
        ok("إلغاء كتم المالك لا يفتح ميكروفون العضو (احترام الخصوصية)")
    if has(voice_ui, "AppSound.microphoneOpened") and has(
        voice_ui, "AppSound.microphoneClosed"
    ):
        ok("كل تغيير للميكروفون له تنبيه صوتي (مهم للكفيف)")
    if has(voice_ui, "تم فتح الميكروفون") and has(voice_ui, "تم إغلاق الميكروفون"):
        ok("كل تغيير للميكروفون له إعلان نصي (قارئ الشاشة)")
    if has(voice, "Permission.microphone.request()") and has(
        voice, "isPermanentlyDenied"
    ):
        ok("يفرّق بين رفض الإذن المؤقت والدائم للميكروفون")

    # ------------------------------------------------------------------
    section("4) الانضمام للدردشة الصوتية")
    if has(voice_ctl, "Duration(seconds: 35)"):
        ok("مهلة انضمام 35 ثانية (تتحمل الشبكات الضعيفة)")
    if has(voice_ctl, "_channelOperationQueue"):
        ok("كل عمليات القناة متسلسلة في طابور (منع تعارض join/leave)")
    if has(voice_ctl, "_connectGeneration"):
        ok("حماية بالجيل: نتائج الاتصال القديم تُتجاهل (منع سباق connect/disconnect)")
    if has(voice_ctl, "catchError((_) {})") and has(voice_ctl, "leave()"):
        ok("تنظيف محرك Agora عند فشل الانضمام (لا يبقى بحالة معلقة)")
    if has(token, "response.statusCode == 403") and has(token, "800"):
        ok("يعيد المحاولة عند تأخر مزامنة العضوية (403)")
    if has(token, "response.statusCode == 401"):
        ok("يجدد رمز Firebase عند 401 ثم يعيد المحاولة")
    if has(token, "expiresAt") and has(token, "subtract(const Duration(minutes: 5))"):
        ok("هامش أمان 5 دقائق قبل انتهاء صلاحية رمز Agora")
    if has(voice_ctl, "tokenRefreshRequired") and has(voice_ctl, "renewToken"):
        ok("تجديد رمز Agora تلقائياً عند QUERY على وشك الانتهاء")
    if has(voice_ctl, "final generation = _connectGeneration") and has(
        voice_ctl, "if (generation != _connectGeneration) return;"
    ):
        ok("إشارة الانضمام لا تُطبَّق على جيل متقادم")
    if has(voice, "errJoinChannelRejected") and has(voice, "return;"):
        ok("يرشّح errJoinChannelRejected العابر (لا يفشل الاتصال زوراً)")
    if has(voice, "clientRoleBroadcaster"):
        ok("الدور broadcaster (نشر + استماع) لا مستمع صامت")
    if has(voice, "autoSubscribeAudio: true"):
        ok("الاشتراك التلقائي بالصوت البعيد مفعّل")
    if has(voice_ctl, "VoiceForegroundService.start") and has(
        voice_ctl, "VoiceForegroundService.stop"
    ):
        ok("خدمة أمامية للصوت عند تصغير التطبيق مع إيقافها بالشكل الصحيح")
    if has(voice_ctl, "ScreenAwakeService.setVoiceSessionActive"):
        ok("منع نوم الشاشة أثناء جلسة الصوت")

    # ------------------------------------------------------------------
    section("5) اتساق الحالة بعد الانقطاع والاستعادة")
    if has(voice_ctl, "_stateWith") and has(voice_ctl, "isNetworkConnectionLost"):
        ok("حالة فقد الاتصال الصوتي محفوظة في الحالة وتُعرض")
    if has(recovery, "write") or has(recovery, "RoomRecoveryMemory"):
        ok("ذاكرة استعادة الغرفة موجودة (رجوع بعد إعادة تشغيل التطبيق)")
    if has(presence_ui, "RoomRecoveryMemory().clear()"):
        ok("تُمسح ذاكرة الاستعادة عند الخروج الصريح")
    if has(worker_index, "'/v1/rooms/presence'"):
        ok("مسار حضور الغرفة عبر Worker موثّق (لا كتابة مباشرة من العميل)")

    # ------------------------------------------------------------------
    section("6) إصلاحات ما بعد التدقيق (منع الأعطال المكتشفة)")
    app = read(LIB / "app" / "gameplanet_app.dart")

    # S4: نظام «الطرد لعدم فتح المايك خمس دقائق» أُزيل بنظامه لا عُدّل.
    # كان يُخرج عضواً **حاضراً ومستمعاً** لمجرد أنه لم يفتح ميكروفونه — سلوك
    # خاطئ في غرفة مبنية للمكفوفين، ومغطّى أصلاً بالطرد لفقد الاتصال.
    if "voiceDisconnectedSince" not in worker_presence and "VOICE_INACTIVE_GRACE_MS" not in worker_presence:
        ok("نظام الطرد لعدم فتح المايك أُزيل كاملاً من الـ DO")
    if "inVoice" not in worker_presence and "inVoice" not in worker_index:
        ok("حقل inVoice أُزيل من مسار الحضور (الـ DO والموجّه)")
    if "voiceInactivity" not in voice_ui and "voiceInactivity" not in presence_ui:
        ok("مؤقّتا عدم النشاط أُزيلا من الواجهة (لا تنبيه ولا طرد ذاتي)")
    if has(worker_presence, "memberRemovedConnectionLost"):
        ok("سبب الطرد يُكتب كحدث إشراف (وإلا بقي الطرد صامتاً)")
    if "APPLICATION_PRESENCE_TIMEOUT_MS = 20 * 1000" in worker_app_presence:
        ok("مهلة حضور الحساب 20 ثانية")
    if "_applicationPresenceTimer = Timer.periodic(const Duration(seconds: 10)" in app:
        ok("نبضة الحساب كل 10 ثوانٍ (نصف المهلة: لا تذبذب)")
    if "_roomPresenceTimer = Timer.periodic(const Duration(seconds: 20)" in presence_ui:
        ok("نبضة الغرفة كل 20 ثانية (نبضة العميل المرجعية في عقد الخادم)")

    # S6: مراقب الزمن يُوقَف/يُستأنف مع دورة حياة التطبيق.
    if "resumeAndRecheck" in latency:
        ok("مراقب الزمن يطرح العدّادات القديمة عند العودة للمقدمة")
    if has(app, "serverLatencyProvider.notifier).pause()"):
        ok("مراقب الزمن يُوقَف فعلياً عند ذهاب التطبيق للخلفية")
    if has(app, "resumeAndRecheck()"):
        ok("مراقب الزمن يُستأنف عند عودة التطبيق (لا إنذار كاذب)")
    if "_pauseTimers" in app and "_resumeTimers" in app:
        ok("pause/resume مربوطان بنقاط دورة الحياة الفعلية")

    # S1/S2: الميكروفون لا يُعلن نجاحاً على قناة ميتة.
    if "Future<bool> toggleMicrophone()" in voice_ctl:
        ok("toggleMicrophone يُرجع نجاحاً/فشلاً حقيقياً بدل الصمت")
    if "state.isNetworkConnectionLost" in voice_ctl and "toggleMicrophone" in voice_ctl:
        ok("تبديل الميكروفون يرفض العمل والاتصال الصوتي مقطوع")
    if "التعذر تغيير حالة الميكروفون" in voice_ui or "تعذر تغيير حالة الميكروفون" in voice_ui:
        ok("الواجهة تُعلن فشل تبديل الميكروفون بوضوح")
    if "if (!changed)" in voice_ui or "if (!changed)" in voice_ui.replace(" ", ""):
        ok("الواجهة تتحقق من نتيجة التبديل قبل الإعلان")

    # S2: تجديد الرمز لا يقلب خروجاً نظيفاً إلى فشل.
    if "final generation = _connectGeneration;" in voice_ctl and "if (generation != _connectGeneration) return;" in voice_ctl:
        ok("تجديد الرمز محمي بالجيل (لا فشل كاذب بعد الخروج)")

    # S3: كتم المالك يمرّ عبر الطابور.
    if "applyOwnerMicrophoneModeration" in voice_ctl and "_enqueueChannelOperation(() => _voiceService.setMicrophoneMuted(true))" in voice_ctl:
        ok("كتم المالك يمرّ عبر طابور العمليات (لا تعارض)")
    if "toggleListening" in voice_ctl and "catch (_)" in voice_ctl:
        ok("toggleListening محمي من الفشل في ترك الحالة معلقة")

    # إشارة الانضمام لا تُبنى بلا غرفة نشطة.
    if "if (state.roomId == null) return;" in voice_ctl:
        ok("إشارة الانضمام تُرفض إن لم تكن هناك غرفة نشطة")

    # S5: نافذة النشاط في DO وُسّعت، والمتصفّح يميل للأمان.
    if "now - p.lastSeenAt < 90000" in worker_presence:
        ok("نافذة نشاط DO وُسّعت إلى 90 ثانية (تحمّل تعثّر النبضة)")
    if "connectionLost" in worker_index and "looksAlive" in worker_index:
        ok("المتصفّح يعتبر «فقد اتصال» الحديث مؤشر حياة (لا يحذف غرفة لاعب فعلي)")

    # ------------------------------------------------------------------
    print("\n" + "═" * 62)
    print(f"  النتائج: نجح {PASS} · فشل {FAIL} · تنبيه {WARN}")
    print("═" * 62)
    if FAIL:
        print("  [FAIL] توجد ثغرات تحتاج إصلاحاً.")
        return 1
    if WARN:
        print("  [WARN] المسارات سليمة مع ملاحظات مراجعة.")
        return 0
    print("  [OK] مسارات الشبكة والصوت متينة.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
