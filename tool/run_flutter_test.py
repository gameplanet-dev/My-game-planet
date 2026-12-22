"""تشغيل `flutter test` على Windows مع ضبط متغيّرات البيئة الناقصة.

**المشكلة:** `flutter.bat` يقرأ `PROGRAMFILES` و`PROGRAMFILES(X86)`.
واسم الثاني يحوي أقواساً، فكتابة `export "PROGRAMFILES(X86)=..."` في
shell من نوع POSIX مرفوضة («not a valid identifier»). فالمتغيّر لا يمكن
أن يُضبط من shell إطلاقاً.

**وكذلك `cmd //c` محجوب** في هذه البيئة (يمنع التحقق الأمني). وPowerShell
لا يعيد التقاط مخرجات العمليات الأصلية هنا.

**فالحل: Python.** يضبط القاموس كما يشاء — الأقواس في أسماء متغيّرات
البيئة لا تزعجه — ويُشغّل Flutter مباشرة ويلتقط المخرجات.

الاستخدام:
    python tool/run_flutter_test.py                      # كل الاختبارات
    python tool/run_flutter_test.py test/foo_test.dart   # ملف بعينه

**ومشكلة ثانية مقيسة (2026-10-30):** وسيط HTTP المضبوط في البيئة يلتقط
مصافحة `flutter_tester` على `127.0.0.1` فيرفضها بالرسالة نفسها أعلاه.
والعلاج استثناء محلي في `NO_PROXY`، لا مسح الوسيط — انظر
`_with_localhost_bypass`.
"""

import os
import subprocess
import sys

REPO_ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FLUTTER = r"C:\flutter\bin\flutter.bat"


def _sanitize_path(raw: str) -> str:
    """يُصلح `PATH` المُفسَد قبل تمريره إلى Flutter.

    **العطل المُشخَّص:** بيئة التشغيل هذه تُمرّر `PATH` فيه مدخل عارٍ `C`
    (بلا نقطتين ولا شرطة مائلة). و`flutter_tester` لا يقلع معه، فيسقط
    Flutter برسالة مضلّلة تماماً:
        Unable to connect to flutter_tester process:
        WebSocketException: Invalid WebSocket upgrade request
    — يوهمك أن العطل في الشبكة أو المنافذ، والعطل في متغيّر بيئة واحد.
    وأثر ذلك في السجل: العملية تُقلع بـpid ثم «Terminating» في السطر التالي
    بلا أي مخرج آخر.

    نستبعد أيضاً التكرارات (نفس المسار مكرّراً ثلاث مرات) فهو بلا فائدة
    ويُطيل سطر الأوامر.

    **ولماذا لا يُصلَح هذا بمتغيّر `PROGRAMFILES` وحده:** كلاهما لزم.
    `PROGRAMFILES(X86)` مطلوب لأن `flutter.bat` يقرأه، واسمه يحوي أقواساً
    فلا يمكن ضبطه من shell من نوع POSIX إطلاقاً.
    """
    seen: set[str] = set()
    cleaned: list[str] = []
    for segment in raw.split(";"):
        trimmed = segment.strip()
        # مدخل عارٍ مثل «C» أو «» — لا يمثّل مجلداً صالحاً.
        if len(trimmed) <= 2:
            continue
        key = trimmed.rstrip("\\").lower()
        if key in seen:
            continue
        seen.add(key)
        cleaned.append(trimmed)
    return ";".join(cleaned)


def _with_localhost_bypass(env: dict[str, str]) -> None:
    """يُضيف `127.0.0.1` و`localhost` إلى `NO_PROXY` **بلا مسح الوسيط**.

    **العطل المقيس (2026-10-30):** إذا كان `HTTP_PROXY`/`HTTPS_PROXY` مضبوطاً
    في البيئة، تمرّ مصافحة WebSocket بين أداة `flutter` و`flutter_tester`
    على `127.0.0.1` عبر الوسيط، فيرفضها الوسيط بـ:
        Unable to connect to flutter_tester process:
        WebSocketException: Invalid WebSocket upgrade request
    — الرسالة نفسها التي يُنتجها `PATH` المُفسَد أعلاه، فيختلط السببان.

    **ولماذا لا نمسح الوسيط كلّه:** `flutter test` قد يحتاج `pub` للوصول إلى
    الشبكة. فمسحه يُنجح الاتصال المحلي ويكسر تنزيل الحزم. والاستثناء المحلي
    وحده كافٍ — مقيس: `NO_PROXY` وحده يُنجح التشغيل والوسيط باقٍ.
    """
    existing = env.get("NO_PROXY") or env.get("no_proxy") or ""
    entries = [e.strip() for e in existing.split(",") if e.strip()]
    for host in ("127.0.0.1", "localhost", "::1"):
        if host not in entries:
            entries.append(host)
    merged = ",".join(entries)
    # بالحالتين: بعض الأدوات تقرأ الصغيرة وبعضها الكبيرة.
    env["NO_PROXY"] = merged
    env["no_proxy"] = merged


def main() -> int:
    args = sys.argv[1:]
    extra = args if args else []

    env = dict(os.environ)
    env["PROGRAMFILES"] = r"C:\Program Files"
    env["PROGRAMFILES(X86)"] = r"C:\Program Files (x86)"
    env["PATH"] = _sanitize_path(env.get("PATH", ""))
    _with_localhost_bypass(env)

    command = [FLUTTER, "test", *extra]
    print(f"» {' '.join(command)}\n", flush=True)

    # بلا capture: نترك المخرجات تتدفق حتى يراها المستخدم أثناء التشغيل،
    # وFlutter نفسه يطبع تقدّماً سطرياً لكل اختبار.
    completed = subprocess.run(command, env=env, cwd=REPO_ROOT)
    print(f"\nEXIT={completed.returncode}", flush=True)
    return completed.returncode


if __name__ == "__main__":
    sys.exit(main())

