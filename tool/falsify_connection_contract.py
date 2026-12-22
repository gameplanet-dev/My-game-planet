#!/usr/bin/env python
"""تكذيب حرّاس عقد الاتصال — يكسر كل إصلاح وحده ويتوقّع الفشل الدقيق.

**لماذا هذا الملف؟**
كُتبت في هذه الجلسة إصلاحات نظام الاتصال، ومعها **ثلاثة حرّاس**:

  * `test/connection_timing_contract_test.dart`  (عقد التوقيت بين الخادم والعميل)
  * `test/connection_sound_debounce_test.dart`   (نغمة الاتصال: معناها ومطفأتها)
  * `test/system_sound_wiring_test.dart`         (مستوى النظام وسلکه، وإعداد الخلفية)

وقد كُسِر كل إصلاح مرّةً **باليَد** للتأكّد من أن الحارس يصرخ. والكسر اليدوي
لا يُعاد: بعد أسبوع لا يعرف أحد أيّ تعديل كُسِر ولا أيّ رسالة ظهرت. فهذا الملف
يجعل التكذيب **قابلاً للتكرار**: يطبّق كل طفرة، يشغّل الحارس المقابل، يتوقّع
فشلاً **بالرسالة نفسها**، ثم يُعيد الملف إلى أصله — دائماً، حتى عند المقاطعة.

**والرسالة المتوقّعة ليست ترفاً:** «فشل الحارس» قد يكون فشلاً لسبب آخر تماماً
(استيراد مكسور، ملف لم يُقرأ). ومطابقة النصّ تثبت أن **الفحص المقصود** هو الذي
صرخ. وتسع طفرات هنا تغطّي: التوقيت · عقد اللغتين · دورة الحياة · المطفأة ·
افتراضيّ الإعداد · سلك الصوت · ترتيب الإعداد · طبقة اللعبة · نبضة الغرفة.

**وقاعدة الحكم:**
  * الحارس فشل بالرسالة المتوقّعة  ⟶  الطفرة مُسِكت  ✔
  * الحارس **نجح** رغم الطفرة      ⟶  الحارس **بلا أسنان** ✘ (وهذا فشل هذا الملف)
  * الحارس فشل برسالة أخرى         ⟶  تنبيه: قد يكون فشل لسبب آخر

**والأمان:** كل ملف يُحفَظ أصله في الذاكرة **وعلى القرص** قبل الطفرة، ويُعاد
في `finally` **وعند SIGINT/SIGTERM**، ثم يُتحقّق من بصمته. وإن بقي ملف مُطفَّراً
من تشغيل سابق فسيُنبّهك هذا الملف عند الإقلاع قبل أن يفعل شيئاً.

الاستعمال (من جذر المشروع):
    python tool/falsify_connection_contract.py
"""

import hashlib
import os
import signal
import subprocess
import sys
import tempfile

try:
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
except Exception:  # noqa: BLE001
    pass

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
BACKUP_DIR = tempfile.mkdtemp(prefix="falsify_connection_")
HELD = {}  # مسار نسبي -> (الأصل نصًّا، البصمة)


def _read(rel):
    with open(os.path.join(REPO, rel), encoding="utf-8", newline="") as fh:
        return fh.read()


def _write(rel, text):
    with open(os.path.join(REPO, rel), "w", encoding="utf-8", newline="") as fh:
        fh.write(text)


def _digest(text):
    return hashlib.sha256(text.encode("utf-8")).hexdigest()


def hold(rel):
    """يحفظ الأصل في الذاكرة وعلى القرص قبل أي لمس."""
    if rel in HELD:
        return HELD[rel][0]
    original = _read(rel)
    HELD[rel] = (original, _digest(original))
    backup = os.path.join(BACKUP_DIR, rel.replace("/", "__"))
    with open(backup, "w", encoding="utf-8", newline="") as fh:
        fh.write(original)
    return original


def restore_all():
    """يُعيد كل ملف ممسوك، ويتحقّق من البصمة. يُنادى من finally ومن الإشارات."""
    for rel, (original, digest) in list(HELD.items()):
        try:
            _write(rel, original)
            if _digest(_read(rel)) != digest:
                print(f"✘ فشل الاستعادة: {rel}")
            else:
                print(f"↩ أُعيد: {rel}")
        except Exception as exc:  # noqa: BLE001
            print(f"✘ تعذّرت استعادة {rel}: {exc}")
    HELD.clear()


def _on_signal(signum, _frame):
    print(f"\n⚠️ إشارة {signum} — أُعيد الملفات قبل الخروج.")
    restore_all()
    sys.exit(130)


signal.signal(signal.SIGINT, _on_signal)
signal.signal(signal.SIGTERM, _on_signal)


def run(cmd, cwd):
    done = subprocess.run(
        cmd, cwd=cwd, capture_output=True, text=True,
        encoding="utf-8", errors="replace", shell=False,
    )
    return done.returncode, (done.stdout or "") + (done.stderr or "")


# ── الطفرات ─────────────────────────────────────────────────────────────────
# كل طفرة: (اسم، ملف، النصّ الأصلي، النصّ المُطفَّر، الحارس، الرسالة المتوقّعة)
# والرسالة المتوقّعة هي التي تثبت أن **الفحص الصحيح** هو الذي صرخ.

DART_GUARD_TIMING = [
    "bash", os.path.join("tool", "run_flutter_tests_local.sh"),
    os.path.join("test", "connection_timing_contract_test.dart"),
]
DART_GUARD_SOUND = [
    "bash", os.path.join("tool", "run_flutter_tests_local.sh"),
    os.path.join("test", "connection_sound_debounce_test.dart"),
]
DART_GUARD_WIRING = [
    "bash", os.path.join("tool", "run_flutter_tests_local.sh"),
    os.path.join("test", "system_sound_wiring_test.dart"),
]
# حارس على جانب Node: يعمل من مجلد Worker.
NODE_GUARD_TIMELINE = ["node", "--test", "test/room_presence_timeline_test.mjs"]

MUTATIONS = [
    (
        "مهلة الخادم تعود إلى ٤٠ ثانية (هامش نبضتين)",
        "agora_token_worker/src/room_presence.js",
        "export const LOST_AFTER_MS = 70 * 1000;",
        "export const LOST_AFTER_MS = 40 * 1000;",
        DART_GUARD_TIMING,
        "هامش التسامح",
    ),
    (
        "مهلة السجل في العميل تنفصل عن الخادم (٤٠ مقابل ٧٠)",
        "lib/src/features/rooms/application/active_room_controller.dart",
        "const Duration roomLogConnectionGrace = Duration(seconds: 70);",
        "const Duration roomLogConnectionGrace = Duration(seconds: 40);",
        DART_GUARD_TIMING,
        "انفصلت عن مهلة الخادم",
    ),
    (
        "الإخفاء يُرسل disconnected من جديد",
        "lib/src/features/rooms/presentation/room_detail_screen.dart",
        "        state == AppLifecycleState.detached) {",
        "        state == AppLifecycleState.detached) {\n"
        "      unawaited(RoomPresenceClient().disconnected('probe'));",
        DART_GUARD_TIMING,
        "الإخفاء خروج مقصود",
    ),
    (
        "المطفأة بالنافذة الزمنية وحدها (بلا مقارنة النوع)",
        "lib/src/core/audio/audio_feedback_service.dart",
        "    return sound == lastSound && now.difference(lastAt) < window;",
        "    return now.difference(lastAt) < window;",
        DART_GUARD_SOUND,
        "«استُعيد» بعد «فُقد»",
    ),
    # ── الثغرات التي أُغلقت في الجولة الثانية ────────────────────────────────
    (
        "غياب مفتاح مستوى النظام يُقرأ صفراً بدل ٨٠",
        "lib/src/shared/models/app_settings.dart",
        "      systemVolume: clampInt(data['systemVolume'], 80, 0, 100),",
        "      systemVolume: clampInt(data['systemVolume'], 0, 0, 100),",
        DART_GUARD_WIRING,
        "غياب المفتاح يجب أن يُقرأ ٨٠",
    ),
    (
        "سلك مستمع التطبيق يُعلَّق (المنزلق يتحرّك ولا يصل الصوت)",
        "lib/src/app/gameplanet_app.dart",
        "        unawaited(ref.read(audioFeedbackProvider)"
        ".updateSystemVolume(next.systemVolume));",
        "        // أُزيل السلك — طفرة",
        DART_GUARD_WIRING,
        "سلك مقطوع بصمت",
    ),
    (
        "ترتيب دورة الحياة ينعكس: الإيقاف قبل قراءة إعداد الخلفية",
        "lib/src/features/rooms/presentation/room_detail_screen.dart",
        "      if (settings.allowBackgroundWork) return;\n"
        "      _pauseRoomPresenceHeartbeat();",
        "      _pauseRoomPresenceHeartbeat();\n"
        "      if (settings.allowBackgroundWork) return;",
        DART_GUARD_WIRING,
        "الإعداد يُقرأ",
    ),
    (
        "نغمة الاتصال تعود إلى طبقة لعبة كرة الهدف",
        "lib/src/features/rooms/presentation/room_detail/room_detail_goalball.dart",
        "      case 'connectionRestored':\n        _announceGoalball(",
        "      case 'connectionRestored':\n"
        "        unawaited(ref.read(audioFeedbackProvider)"
        ".play(AppSound.connectionRestored));\n"
        "        _announceGoalball(",
        DART_GUARD_WIRING,
        "يُشغّل نغمة الاتصال من جديد",
    ),
    (
        "نبضة الغرفة تُبطأ إلى ٤٠ ثانية (٤٠×٢ > ٧٠) — والرسالة تقول ٧٠ لا ٤٠",
        "lib/src/features/rooms/presentation/room_detail/room_detail_presence.dart",
        "_roomPresenceTimer = Timer.periodic(const Duration(seconds: 20), (_) {",
        "_roomPresenceTimer = Timer.periodic(const Duration(seconds: 40), (_) {",
        NODE_GUARD_TIMELINE,
        "نبضة الغرفة",
        "agora_token_worker",
    ),
]


def eol_of(text):
    return "\r\n" if "\r\n" in text else "\n"


def main():
    print("── تكذيب حرّاس عقد الاتصال ──")
    print(f"المستودع: {REPO}")
    print(f"نسخ احتياطية في: {BACKUP_DIR}")
    print()

    # فحص أمان: هل بقي ملف مُطفَّراً من تشغيل سابق؟
    #
    # المعيار: نصّ الطفرة موجود **ونصّ الأصل غائب**. هكذا يُكتشف الأثر أيّاً
    # كان نوعه، لا بالبحث عن علامة واحدة بعينها (كان يبحث عن `probe` وحدها).
    for name, rel, old, new, *_ in MUTATIONS:
        source = _read(rel)
        if new.replace("\n", eol_of(source)) in source and \
                old.replace("\n", eol_of(source)) not in source:
            print(f"✘ {rel} يحمل أثر طفرة («{name}») — أصلحه قبل المتابعة.")
            print(f"   نسخة احتياطية من تشغيل سابق: {BACKUP_DIR}")
            return 2

    caught, toothless, wrong_message = [], [], []

    try:
        for name, rel, old, new, guard, expected, *rest in MUTATIONS:
            # بعض الحرّاس على جانب Node لا Dart، فتعمل من مجلد آخر (٧ عنصر
            # اختياري في الطفرة: المسار النسبي لمجلد التشغيل).
            cwd = os.path.join(REPO, rest[0]) if rest else REPO
            original = hold(rel)
            eol = eol_of(original)
            old_eol = old.replace("\n", eol)
            new_eol = new.replace("\n", eol)

            if original.count(old_eol) != 1:
                print(f"✘ {name}: لم أجد موضعاً واحداً في {rel} "
                      f"(وُجد {original.count(old_eol)})")
                toothless.append(name)
                continue

            _write(rel, original.replace(old_eol, new_eol, 1))
            try:
                code, out = run(guard, cwd)
            finally:
                _write(rel, original)
                if _digest(_read(rel)) != HELD[rel][1]:
                    print(f"✘ {name}: فشل التحقّق من استعادة {rel}")
                    return 3

            if code == 0:
                print(f"✘ بلا أسنان: {name}")
                print("   الحارس نجح رغم الطفرة — فهو لا يحمي شيئاً.")
                toothless.append(name)
                continue

            if expected and expected not in out:
                print(f"⚠️ مُسِكت لكن برسالة أخرى: {name}")
                print(f"   المتوقّعة: «{expected}» — راجع الحارس.")
                wrong_message.append(name)
                caught.append(name)
            else:
                print(f"✔ مُسِكت: {name}")
                caught.append(name)
    finally:
        restore_all()

    print()
    print("── الخلاصة ──")
    print(f"مُسِكت        : {len(caught)} من {len(MUTATIONS)}")
    print(f"بلا أسنان     : {len(toothless)}")
    print(f"رسالة مختلفة : {len(wrong_message)}")

    if toothless:
        print()
        print("✘ فشل: حارس لا يصرخ عند كسر الإصلاح.")
        for name in toothless:
            print(f"   - {name}")
        return 1
    if wrong_message:
        print()
        print("⚠️ كل الطفرات مُسِكت، لكن رسائل بعضها مختلفة — راجعها.")
    print()
    print("✔ كل إصلاح كُسِر وحده فصرخ الحارس الصحيح، ثم أُعيد الملف.")
    return 0


raise SystemExit(main())
