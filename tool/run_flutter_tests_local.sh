#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# تشغيل اختبارات Flutter محلياً على Windows — مع إصلاح ثلاثة أعطال متراكبة.
#
# **لماذا هذا الملف؟**
# كان `flutter test` يتعطّل ١٠٠٪ على هذا الجهاز، وظللنا ننتظر CI (٢٫٥ دقيقة)
# لكل تجربة. وبعد قياسٍ مباشر (لا تخمين) تبيّن أن **ثلاثة** أعطال متراكبة،
# وكلٌّ منها كان يحجب الذي بعده فيُظهر رسالة مضلّلة:
#
#   ١) البوّابة: `flutter.bat` يتوقّف فوراً بـ
#        %PROGRAMFILES(X86)% environment variable not found.
#      فالمتغيّر غائب من بيئة العملية، واسمه يحوي قوسين فلا يقبله `export`.
#      و`flutter.bat` يستعمله لتحديد مسار `cmd.exe`/`where`.
#
#   ٢) البروكسي: البيئة تزرع
#        HTTP_PROXY=http://127.0.0.1:61017
#      و`dart:io` **يحترمه افتراضياً**، فيحوّل اتصال المُختبِر بـ127.0.0.1
#      إلى البروكسي، فيردّ:  HTTP status code: 502
#      (البروكسي لا يخدم ترقية WebSocket لعنوان محلي).
#      وهذا هو سبب رسالة «Invalid WebSocket upgrade request» الغامضة.
#
#   ٣) منفذ العودة: المُختبِر يقرأ منفذ العودة من `SERVER_PORT`، وأداة
#      `flutter test` تُنشئه وتمرّره بنفسها. وحين يعترض البروكسي الاتصال
#      ينهار المستمع، فيرتدي المُختبِر إلى `vmServicePort + 1` — وهو منفذ
#      لا يسمع عليه أحد ⇒ `Connection refused (errno = 1225)`.
#
# فالعلاج هو منع التدخّل من أصله: تنظيف بيئة الأداة من البروكسي، وتثبيت
# `NO_PROXY` على العناوين المحلية. وبذلك يعمل المسار الطبيعي كما صُمِّم.
#
# **النتيجة المقيسة:** ٣٧٦ اختباراً كلها ناجحة في ٧٥ ثانية (مطابق لـCI).
#
# الاستعمال:
#     bash tool/run_flutter_tests_local.sh                  # كل الاختبارات
#     bash tool/run_flutter_tests_local.sh test/foo_test.dart   # ملف واحد
# ─────────────────────────────────────────────────────────────────────────────
set -o pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT" || exit 1

# Python هنا هو المُشغّل الموثوق: يضبط متغيّرات لا يقبلها `export` في POSIX
# (لأن اسم `PROGRAMFILES(X86)` يحوي قوسين)، ويُنظّف البروكسي، ثم يطلق Flutter.
PYTHON="C:/Users/Oussa/.workbuddy-ai/binaries/python/versions/3.13.12/python.exe"
if [ ! -x "$PYTHON" ]; then
  PYTHON="python"
fi

"$PYTHON" - "$@" <<'PYEOF'
"""يُشغّل `flutter test` ببيئة سليمة، ويمرّر أي وسائط إضافية كما هي."""
import os
import subprocess
import sys
import time

FLUTTER = r"C:\flutter\bin\flutter.bat"

# **تنبيه مهم:** `REPO_ROOT` يصل من bash بصيغة POSIX (`C:/Users/...` أو
# `/c/Users/...`)، وPython على Windows يرفض بعضها كـ`cwd` فيردّ:
#     NotADirectoryError: [WinError 267] The directory name is invalid
# فنطبّعها: نستبدل `/c/` بـ`C:\`، ونحوّل الفواصل إلى شرطة خلفية.
def _to_windows_path(raw: str) -> str:
    text = raw.strip().replace("/", os.sep)
    # صيغة Git Bash: /c/Users/... ⇒ C:\Users\...
    if len(text) > 2 and text[0] == os.sep and text[2] == os.sep and text[1].isalpha():
        text = f"{text[1].upper()}:{text[2:]}"
    return os.path.abspath(text)


REPO = _to_windows_path(os.environ.get("REPO_ROOT") or os.getcwd())

env = dict(os.environ)

# (١) البوّابة: هذان المتغيّران لا بدّ منهما، ولا سبيل لضبطهما بـ`export`.
env["PROGRAMFILES"] = r"C:\Program Files"
env["PROGRAMFILES(X86)"] = r"C:\Program Files (x86)"

# (٢) البروكسي: يُزال تماماً من بيئة الأداة — وإلا اعترض 127.0.0.1 وردّ 502.
for key in ("HTTP_PROXY", "HTTPS_PROXY", "ALL_PROXY",
            "http_proxy", "https_proxy", "all_proxy"):
    env.pop(key, None)

# (٣) استثناء صريح للعناوين المحلية، يشمل الشكلين الكبير والصغير لأن
#     مكتبات مختلفة تقرأ أحدهما دون الآخر.
env["NO_PROXY"] = "127.0.0.1,localhost"
env["no_proxy"] = "127.0.0.1,localhost"

argv = [FLUTTER, "test", "--no-pub", *sys.argv[1:]]
print(f"تشغيل: {' '.join(argv)}")
print()

started = time.time()
try:
    done = subprocess.run(argv, cwd=REPO, env=env, check=False)
except FileNotFoundError:
    print("تعذّر إيجاد flutter — تحقّق من C:\\flutter\\bin\\flutter.bat")
    raise SystemExit(127)

elapsed = time.time() - started
print()
print(f"الزمن: {elapsed:.0f} ثانية · رمز الخروج: {done.returncode}")
raise SystemExit(done.returncode)
PYEOF
