#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# تشغيل كل أدوات فحص `dart run` في `tool/` — في أمر واحد.
#
# **لماذا هذا الملف؟**
# كان في `tool/` أربعٌ وعشرون أداة فحص باسم `*_check.dart`، **ولا شيء يشغّلها**:
# لا `package.json`، ولا سكربت، ولا CI (لا يوجد `.github/workflows` إطلاقاً).
# ونتيجة ذلك **مقيسة**: `tool/rps_ambient_sync_check.dart` تعفّن حتى صار
# يستحيل تشغيله (رمز الخروج 254) ولم ينتبه أحد، وهو موثَّق في `PROJECT_MAP.md`
# كأنه يعمل. فحارس مكتوب لا يحرس أسوأ من غياب الحارس، لأنه يعطي طمأنينة كاذبة.
#
# **وقاعدة الفشل — نفس عُرف `l10n_collision_baseline.json` عندنا:**
#   يفشل المشغّل عند **كسر جديد** وحده، لا عند كسر معروف.
# لأن مشغّلاً أحمر يوم إنشائه يُتجاهَل فيصير زينة. والأدوات المعروفة الكسر
# مُصرَّح بها بالاسم والسبب في `tool/dart_checks_baseline.txt`.
#
# **وإن صارت أداة مُدرَجة هناك ناجحة، ينبّهك المشغّل** — لأنها حينها لا تنتمي
# إلى خط الأساس، فيُحذف سطرها منه.
#
# **يُشغَّل من جذر المشروع** (أو من أي مكان — يجد جذره بنفسه). يقرأ كل ملف
# بمسار نسبي، وبعض الفحوص تقرأ ملفات الخادم بمسار نسبي أيضاً، فالعمل من الجذر
# شرط. ولهذا يثبّت `cwd` على جذر المستودع.
#
# الاستعمال:
#     bash tool/run_dart_checks.sh                       # كل الأدوات
#     bash tool/run_dart_checks.sh goalball_logic_check.dart   # واحدة بعينها
# ─────────────────────────────────────────────────────────────────────────────
set -o pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT" || exit 1

# Python هو المُشغّل الموثوق هنا: يضبط متغيّرات لا يقبلها `export` في POSIX
# (لأن اسم `PROGRAMFILES(X86)` يحوي قوسين)، ويُنظّف البروكسي، ثم يطلق `dart`.
PYTHON="C:/Users/Oussa/.workbuddy-ai/binaries/python/versions/3.13.12/python.exe"
if [ ! -x "$PYTHON" ]; then
  PYTHON="python"
fi

"$PYTHON" - "$@" <<'PYEOF'
"""يُشغّل أدوات فحص `dart run` ويقارن النتيجة بخط الأساس المعروف الكسر."""
import glob
import os
import subprocess
import sys
import time

DART = r"C:\flutter\bin\dart.bat"
BASELINE = os.path.join("tool", "dart_checks_baseline.txt")
# **وأدوات تحتاج مُشغّل Flutter تُستثنى من هنا ولا تُسمّى «معروفة الكسر».**
# الفرق ليس تجميلياً: «معروفة الكسر» تعني «لا تُشغَّل ولا تُقرأ»، بينما هذه
# **تُشغَّل فعلاً** في `tool/run_flutter_checks.sh`. وخلط الاثنين هو ما جعل
# `block_duration_check.dart` يحمل فحصين فاشلين لا يقرأهما أحد.
#
# **وملفّان لا ملف:** الأول لمن تُشغَّل بـ`flutter test`، والثاني لمن تُشغَّل
# بـ`run_flutter_script.sh` (تحتاج `dart:ui` **و**تُنهي العملية بـ`exit`).
FLUTTER_MANIFEST = os.path.join("tool", "flutter_checks.txt")
FLUTTER_SCRIPT_MANIFEST = os.path.join("tool", "flutter_script_checks.txt")

# **الاكتشاف لا يعتمد على نمط اسم واحد.** كان المشغّل يأخذ
# `glob("tool/*_check.dart")` وحده، والمقيس أنّ ثمانية ملفات في `tool/` لا
# تطابق ذلك النمط لأنها سُمّيت بادئةً (`check_*.dart`) أو (`falsify_*.dart`)،
# **وسبعة منها تعمل وتنجح اليوم**. أي أنّ سبعة حرّاس خُضر كانوا لا يراهم أحد —
# وهو بعينه «حارس مكتوب لا يحرس» الذي وُلد هذا المشغّل لإزالته.
# فالأنماط الثلاثة معاً، وأي حارس جديد بأيٍّ منها يُلتقط بلا تعديل هنا.
DISCOVERY_GLOBS = ("*_check.dart", "check_*.dart", "falsify_*.dart")

# **وما لا يُشغَّل هنا يُصرَّح به بسببه المقيس، لا يُسقَط صامتاً.**
# الفرق عن خط الأساس: المُدرَج هنا **سليم لكنه لا يصلح لهذا المشغّل** (يحتاج
# شبكة أو ناتجاً مبنياً أو غرضه القراءة لا التأكيد)، والمُدرَج في خط الأساس
# **يُشغَّل ويفشل**. وخلط الاثنين يُخفي الفشل الحقيقي.
SKIP_MANIFEST = os.path.join("tool", "dart_checks_skip.txt")

# الطرفية عند المستخدم عربية؛ نكتب UTF-8 صريحاً كي لا يُقرأ المخرَج حروفاً متباعدة.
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
# `dart.bat` يقرأ هذين مثل `flutter.bat`، واسم الثاني يحوي قوسين فلا يُصدَّر.
env["PROGRAMFILES"] = r"C:\Program Files"
env["PROGRAMFILES(X86)"] = r"C:\Program Files (x86)"
# البروكسي المحلي يعترض العناوين المحلية؛ نزيله من بيئة الأداة.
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


def load_baseline():
    """يقرأ خط الأساس: أول رمز في كل سطر ليس تعليقاً ولا فراغاً."""
    known = {}
    path = os.path.join(REPO, BASELINE)
    if not os.path.exists(path):
        return known
    with open(path, encoding="utf-8") as fh:
        for raw in fh:
            line = raw.strip()
            if not line or line.startswith("#"):
                continue
            parts = line.split(None, 1)
            known[parts[0]] = (parts[1].strip() if len(parts) > 1 else "")
    return known


def last_meaningful(out: str) -> str:
    for line in reversed(out.splitlines()):
        text = line.strip()
        if not text or text.startswith("Running build hooks"):
            continue
        return text
    return "(لا مخرَج)"


def load_reasons(path: str) -> dict:
    """أسماء مصحوبة بسبب: `name :: reason`، أو الاسم وحده."""
    out = {}
    full = os.path.join(REPO, path)
    if not os.path.exists(full):
        return out
    with open(full, encoding="utf-8") as fh:
        for raw in fh:
            line = raw.strip()
            if not line or line.startswith("#"):
                continue
            name, _, reason = line.partition("::")
            out[name.strip().split()[0]] = reason.strip()
    return out


def main():
    wanted = sys.argv[1:]
    if wanted:
        files = [os.path.join("tool", w) for w in wanted]
    else:
        found = set()
        for pattern in DISCOVERY_GLOBS:
            found.update(glob.glob(os.path.join("tool", pattern)))
        files = sorted(found)

    if not files:
        print("لم أجد أي ملف فحص في tool/ — تأكّد أنك في جذر المشروع.")
        return 2

    known = load_baseline()
    needs_flutter = set(load_names(FLUTTER_MANIFEST))
    needs_flutter |= set(load_names(FLUTTER_SCRIPT_MANIFEST))
    not_for_here = load_reasons(SKIP_MANIFEST)

    print("── أدوات فحص `dart run` ──")
    print("(%d أداة · خط الأساس فيه %d معروفة الكسر · %d تحتاج flutter · %d لا تُشغَّل هنا)"
          % (len(files), len(known), len(needs_flutter), len(not_for_here)))
    print()

    ok, known_broken, new_broken, healed = [], [], [], []
    flutter_needed = []
    skipped = []
    started = time.time()

    for rel in files:
        name = os.path.basename(rel)
        if name in needs_flutter:
            flutter_needed.append(name)
            print("يحتاج flutter : %s   → tool/run_flutter_checks.sh" % name)
            continue
        if name in not_for_here:
            skipped.append(name)
            print("لا يُشغَّل هنا  : %s   (%s)" % (name, not_for_here[name] or "بلا سبب مكتوب"))
            continue
        try:
            done = subprocess.run(
                [DART, "run", rel], cwd=REPO, env=env, check=False,
                capture_output=True, text=True, encoding="utf-8", errors="replace",
            )
            code = done.returncode
            out = (done.stdout or "") + (done.stderr or "")
        except FileNotFoundError:
            print("تعذّر إيجاد dart — تحقّق من C:\\flutter\\bin\\dart.bat")
            return 127

        if code == 0:
            if name in known:
                healed.append(name)
                print("عاد سليماً : %s   ← مُدرَج في خط الأساس! أزل سطره." % name)
            else:
                ok.append(name)
                print("سليم        : %s" % name)
        else:
            if name in known:
                known_broken.append(name)
                print("معروف كسره : %s   (رمز الخروج %s)" % (name, code))
            else:
                new_broken.append(name)
                print("✘ كسر جديد : %s   (رمز الخروج %s)" % (name, code))
                print("              آخر سطر: %s" % last_meaningful(out)[:110])

    print()
    print("── الخلاصة ──")
    print("سليمة        : %d" % len(ok))
    print("معروفة الكسر : %d" % len(known_broken))
    print("تحتاج flutter : %d   (تُشغَّل في tool/run_flutter_checks.sh)" % len(flutter_needed))
    print("لا تُشغَّل هنا : %d   (يحتاج شبكة أو ناتجاً مبنياً — بأسبابه في %s)"
          % (len(skipped), SKIP_MANIFEST))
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
