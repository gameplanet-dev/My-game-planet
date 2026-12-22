"""تشخيص بيئة تشغيل `flutter test` على ويندوز.

**المشكلة:** `flutter.bat` يبدأ بفحص:
    if not defined PROGRAMFILES(X86) echo %PROGRAMFILES(X86)% environment variable not found.
ويخرج فوراً بلا تشغيل أي اختبار. والسبب أن `PROGRAMFILES(X86)`:
  1. اسمه يحوي أقواساً `(` و`)` — و`export` في القشرة POSIX يرفض هذا الاسم
     (`not a valid identifier`)، فلا يمكن تصديره من Git Bash.
  2. غير موجود أصلاً في بيئة عملية الأداة.

**هذا السكربت يقيس ولا يُصلح:** يقرأ الحقيقة من السجل (مصدرها في ويندوز)
ثم يقارن بما تراه العملية، ثم يجرّب تشغيل Flutter بالمتغيّر مُمرَّراً
(`env` لا `export`) ليُظهر ما إذا كان التمرير كافياً أم أن العطل أعمق.
"""

import os
import subprocess
import sys

FLUTTER = r"C:\flutter\bin\flutter.bat"
REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

REGISTRY_TARGETS = [
    ("HKLM", r"SYSTEM\CurrentControlSet\Control\Session Manager\Environment"),
    ("HKCU", "Environment"),
]


def report_process_env() -> None:
    print("=== 1) متغيّرات البيئة كما تراها هذه العملية ===")
    hits = {k: v for k, v in os.environ.items() if "PROGRAMFILE" in k.upper()}
    if not hits:
        print("  (لا يوجد أي متغيّر بهذا الاسم)")
    for name, value in sorted(hits.items()):
        print(f"  {name!r} = {value!r}")
    print()


def report_registry() -> dict:
    """السجل هو مصدر الحقيقة: يعرف ما 'يجب' أن يكون موجوداً."""
    print("=== 2) السجل — ما يجب أن يكون موجوداً ===")
    values: dict[str, str] = {}
    try:
        import winreg  # noqa: PLC0415 — متاح على ويندوز فقط، والاستيراد هنا مقصود
    except ImportError:
        print("  winreg غير متاح (لينكس/ماك) — لا يُطبَّق هذا التشخيص")
        return values

    for label, path in REGISTRY_TARGETS:
        hive = (
            winreg.HKEY_LOCAL_MACHINE if label == "HKLM" else winreg.HKEY_CURRENT_USER
        )
        try:
            key = winreg.OpenKey(hive, path)
        except OSError as exc:
            print(f"  [{label}] تعذّر فتح المفتاح: {exc}")
            continue
        index = 0
        try:
            while True:
                try:
                    name, value, _ = winreg.EnumValue(key, index)
                except OSError:
                    break
                if "PROGRAMFILE" in name.upper():
                    print(f"  [{label}] {name!r} = {value!r}")
                    values.setdefault(name, value)
                index += 1
        finally:
            winreg.CloseKey(key)
    print()
    return values


def report_folders() -> None:
    print("=== 3) هل المجلدات موجودة فعلاً؟ ===")
    for path in (r"C:\Program Files (x86)", r"C:\Program Files"):
        state = "موجود" if os.path.isdir(path) else "غير موجود"
        print(f"  {path} -> {state}")
    print()


def try_flutter(label: str, extra_env: dict[str, str] | None) -> int:
    """يشغّل Flutter ويردّ رمز الخروج. لا يرفع استثناءً على الفشل."""
    env = dict(os.environ)
    if extra_env:
        env.update(extra_env)
    print(f"--- {label} ---")
    try:
        completed = subprocess.run(  # noqa: S603 — مسار ثابت ومعروف
            [FLUTTER, "test", "--no-pub", "test/knock_wait_dialog_contract_test.dart"],
            env=env,
            cwd=REPO,
            capture_output=True,
            text=True,
            timeout=300,
            check=False,
        )
    except subprocess.TimeoutExpired:
        print("  انتهت المهلة (300 ثانية) بلا نتيجة")
        print()
        return -1
    output = (completed.stdout + completed.stderr).strip()
    print(f"  رمز الخروج = {completed.returncode}")
    for line in output.splitlines()[:12]:
        print(f"  | {line}")
    print()
    return completed.returncode


def main() -> int:
    report_process_env()
    registry = report_registry()
    report_folders()

    print("=== 4) محاولات التشغيل ===")
    results: dict[str, int] = {}

    results["كما هي بلا أي تعديل"] = try_flutter(
        "أ) بلا تعديل (نرى العطل الأصلي)", None
    )

    target_x86 = registry.get("ProgramFiles(x86)") or r"C:\Program Files (x86)"
    target_x64 = registry.get("ProgramFiles") or r"C:\Program Files"
    results["مع تمرير المتغيّرين"] = try_flutter(
        "ب) مع تمرير PROGRAMFILES(X86) و PROGRAMFILES عبر env",
        {"PROGRAMFILES(X86)": target_x86, "PROGRAMFILES": target_x64},
    )

    results["مع المسار مُنظّفاً"] = try_flutter(
        "ج) ب) + تنقية PATH (إزالة مدخلات فارغة/مكرّرة)",
        {
            "PROGRAMFILES(X86)": target_x86,
            "PROGRAMFILES": target_x64,
            "PATH": sanitize_path(os.environ.get("PATH", "")),
        },
    )

    print("=== الخلاصة ===")
    for label, code in results.items():
        verdict = "نجح" if code == 0 else f"فشل (exit={code})"
        print(f"  {label:34} -> {verdict}")
    print()
    if any(code == 0 for code in results.values()):
        print("  الخلاصة: Flutter يمكن تشغيله — التمرير كافٍ.")
        return 0
    print("  الخلاصة: العطل أعمق من المتغيّرات وحدها.")
    return 1


def sanitize_path(raw: str) -> str:
    """يُصلح PATH قبل تمريره.

    مدخل عارٍ مثل «C» لا يمثّل مجلداً صالحاً، والتكرار يضخّم البحث بلا فائدة.
    """
    seen: set[str] = set()
    cleaned: list[str] = []
    for segment in raw.split(os.pathsep):
        trimmed = segment.strip()
        if len(trimmed) <= 2:
            continue
        key = trimmed.rstrip("\\").lower()
        if key in seen:
            continue
        seen.add(key)
        cleaned.append(trimmed)
    return os.pathsep.join(cleaned)


if __name__ == "__main__":
    sys.exit(main())
