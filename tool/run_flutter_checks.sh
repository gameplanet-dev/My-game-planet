#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# تشغيل أدوات الفحص التي تحتاج مُشغّل Flutter في `tool/` — بنوعيها.
#
# **نوعان لا نوع، ولكلٍّ مُشغّله — والخلط بينهما عطل مقيس:**
#
#   ١. `flutter test`  — للأدوات التي تعمل كسكربت عادي (`main()` يطبع النتيجة).
#      ملفّها: `tool/flutter_checks.txt`
#      **ورمز الخروج 79 ليس فشلاً:** الملفات هنا `main()` بلا `test()`، فيقول
#      Flutter «No tests were found» ويخرج 79 **حتى مع نجاح كل الفحوص**. ولذلك
#      يُقرأ النجاح من مخرَج الأداة نفسها (سطر «النتيجة») لا من رمز الخروج.
#
#   ٢. `tool/run_flutter_script.sh` — للأدوات التي تحتاج `dart:ui` **و**تُنهي
#      العملية بـ`exit(...)`. فالأخير يُربك `flutter test` فيقول
#      «Connection closed before test suite loaded» — **وهو ما قرأتُه أولاً
#      عطلاً وهو لم يكن كذلك:** الأداة كانت سليمة، والمُشغّل هو الخطأ.
#      ملفّها: `tool/flutter_script_checks.txt`
#
# **وقاعدتان تقنيتان لازمتان على ويندوز — كلتاهما عطل مقيس:**
#   ١. `PROGRAMFILES(X86)` اسمه يحوي قوسين، فلا يُصدَّر بـ`export` في POSIX.
#      وغيابه يجعل `flutter` يطبع «%PROGRAMFILES(X86)% environment variable not
#      found» ويفشل بلا سبب ظاهر. فيُضبط من Python.
#   ٢. **البروكسي المحلي يعترض `127.0.0.1`**، و`flutter_tester` يتصل بالمُشغّل
#      عبر WebSocket على العنوان المحلي — فيظهر «Unable to connect to
#      flutter_tester process: Invalid WebSocket upgrade request».
#      **وهذا هو السبب الذي بُني عليه — خطأً — أن «flutter test لا يعمل في هذه
#      البيئة»** (مكتوب في رأس `tool/run_flutter_script.sh`). والقياس: بنزع
#      متغيّرات البروكسي **يعمل** `flutter test` على ثلاث أدوات (٩٧ فحصاً).
#      فالعلاج نزع البروكسي، لا بناء مُشغّل بديل.
#
# الاستعمال (من أي مكان — يجد جذره بنفسه):
#     bash tool/run_flutter_checks.sh                            # كل الأدوات
#     bash tool/run_flutter_checks.sh block_duration_check.dart  # واحدة بعينها
# ─────────────────────────────────────────────────────────────────────────────
set -o pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT" || exit 1

PYTHON="C:/Users/Oussa/.workbuddy-ai/binaries/python/versions/3.13.12/python.exe"
if [ ! -x "$PYTHON" ]; then
  PYTHON="python"
fi

"$PYTHON" - "$@" <<'PYEOF'
"""يشغّل أدوات فحص Flutter بنوعيها ويقارن النتيجة بخط الأساس."""
import os
import re
import subprocess
import sys
import time

FLUTTER = r"C:\flutter\bin\flutter.bat"
TEST_MANIFEST = os.path.join("tool", "flutter_checks.txt")
SCRIPT_MANIFEST = os.path.join("tool", "flutter_script_checks.txt")
BASELINE = os.path.join("tool", "flutter_checks_baseline.txt")

# **ويُقرأ نجاح أداة `flutter test` من مخرَجها لا من رمز الخروج** (انظر رأس
# السكربت: رمز 79 = «لا اختبارات» = سلوك طبيعي لهذه الملفات).
RESULT = re.compile(r"النتيجة:\s*(\d+)\D+(\d+)\s*فشل")

try:
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")
except Exception:  # noqa: BLE001
    pass


def _to_windows_path(raw: str) -> str:
    """Git Bash يعطي `/c/Users/...` وPython على Windows يرفضه كـ`cwd`."""
    text = raw.strip().replace("/", os.sep)
    if len(text) > 2 and text[0] == os.sep and text[2] == os.sep and text[1].isalpha():
        text = f"{text[1].upper()}:{text[2:]}"
    return os.path.abspath(text)


REPO = _to_windows_path(os.environ.get("REPO_ROOT") or os.getcwd())

env = dict(os.environ)
env["PROGRAMFILES"] = r"C:\Program Files"
env["PROGRAMFILES(X86)"] = r"C:\Program Files (x86)"
for key in ("HTTP_PROXY", "HTTPS_PROXY", "ALL_PROXY",
            "http_proxy", "https_proxy", "all_proxy"):
    env.pop(key, None)


def load_names(path: str) -> list:
    """أسماء الملفات: أول كلمة في كل سطر ليس تعليقاً ولا فراغاً."""
    names = []
    full = os.path.join(REPO, path)
    if not os.path.exists(full):
        return names
    with open(full, encoding="utf-8") as fh:
        for raw in fh:
            line = raw.strip()
            if not line or line.startswith("#"):
                continue
            names.append(line.split()[0])
    return names


def load_baseline() -> set:
    return set(load_names(BASELINE))


def run_flutter_test(name: str):
    """يُعيد (نجحت، تفصيل). النجاح = أكملت **و** صفر فشل."""
    rel = os.path.join("tool", name)
    done = subprocess.run(
        [FLUTTER, "test", rel], cwd=REPO, env=env, check=False,
        capture_output=True, text=True, encoding="utf-8", errors="replace",
    )
    out = (done.stdout or "") + (done.stderr or "")
    match = RESULT.search(out)
    completed = match is not None or "ALL PASS" in out
    passed = completed and (match is None or int(match.group(2)) == 0)
    if passed:
        return True, ("" if match is None else "%s فحصاً" % match.group(1))
    if match is not None:
        return False, "فشل %s من %s" % (match.group(2), match.group(1))
    return False, "لم تُكمل — لا سطر «النتيجة»"


def run_flutter_script(name: str):
    """يُشغّل الأداة بمُشغّلها المخصّص، والنجاح = رمز خروج 0."""
    done = subprocess.run(
        ["bash", os.path.join("tool", "run_flutter_script.sh"),
         os.path.join("tool", name)],
        cwd=REPO, env=env, check=False,
        capture_output=True, text=True, encoding="utf-8", errors="replace",
    )
    out = (done.stdout or "") + (done.stderr or "")
    if done.returncode == 0:
        count = len(re.findall(r"^\s*✔", out, re.MULTILINE))
        return True, ("%d فحصاً" % count) if count else ""
    if "✘" in out:
        return False, "فحص فاشل (رمز %s)" % done.returncode
    return False, "لم تُكمل — لا سطر «النتيجة»"


def main() -> int:
    wanted = sys.argv[1:]
    test_files = load_names(TEST_MANIFEST)
    script_files = load_names(SCRIPT_MANIFEST)
    if wanted:
        # المطلوب صراحةً: نحدّد نوعه من الملفَّين، وإلا افترضنا `flutter test`.
        test_files = [w for w in wanted if w in test_files]
        script_files = [w for w in wanted if w in script_files]
        for name in wanted:
            if name not in test_files and name not in script_files:
                test_files.append(name)

    known = load_baseline()
    jobs = [(n, "test") for n in test_files] + [(n, "script") for n in script_files]

    if not jobs:
        print("لم أجد أي أداة في %s أو %s." % (TEST_MANIFEST, SCRIPT_MANIFEST))
        return 2

    print("── أدوات فحص تحتاج مُشغّل Flutter ──")
    print("(%d بـ`flutter test` · %d بـ`run_flutter_script.sh` · خط الأساس فيه %d لا تُكمل)"
          % (len(test_files), len(script_files), len(known)))
    print()

    ok, known_broken, new_broken, healed = [], [], [], []
    started = time.time()

    for name, kind in jobs:
        if not os.path.exists(os.path.join(REPO, "tool", name)):
            print("✘ مفقود     : %s" % name)
            new_broken.append(name)
            continue

        runner = run_flutter_test if kind == "test" else run_flutter_script
        try:
            passed, detail = runner(name)
        except FileNotFoundError:
            print("تعذّر إيجاد flutter — تحقّق من %s" % FLUTTER)
            return 127

        if passed:
            if name in known:
                healed.append(name)
                print("عادت سليمة : %s   ← مُدرَجة في خط الأساس! أزل سطرها." % name)
            else:
                ok.append(name)
                print("سليم        : %s%s" % (name, ("  (%s)" % detail) if detail else ""))
        else:
            if name in known:
                known_broken.append(name)
                print("معروف كسره : %s   (%s)" % (name, detail))
            else:
                new_broken.append(name)
                print("✘ كسر جديد : %s   (%s)" % (name, detail))

    print()
    print("── الخلاصة ──")
    print("سليمة        : %d" % len(ok))
    print("معروفة الكسر : %d" % len(known_broken))
    print("كسر جديد     : %d" % len(new_broken))
    if healed:
        print("عادت سليمة  : %d  ← حدِّث خط الأساس" % len(healed))
    print("الزمن: %.0f ثانية" % (time.time() - started))

    if new_broken:
        print()
        print("✘ فشل: %d أداة كُسرت حديثاً." % len(new_broken))
        for name in new_broken:
            print("   - %s" % name)
        return 1

    if healed:
        print()
        print("⚠️  كل شيء يعمل، لكن %d أداة في خط الأساس صارت سليمة —" % len(healed))
        print("    احذف أسطرها من %s." % BASELINE)

    return 0


raise SystemExit(main())
PYEOF
