#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""تكذيب إصلاح إيماءة كرة الهدف: كل حارس يُنزع وحده، ويُقاس بالضبط ما يسقط.

**القاعدة المتبعة هنا:** الأخضر لا يعني شيئاً حتى يُرى **أحمر للسبب الصحيح**.
فلا يكفي أن تنجح الحالات الجديدة؛ يجب أن تُثبَت أنها **تسقط** حين يُنزع الإصلاح
وحده — وإلا فهي تغطية وهمية (تنجح لأي سبب).

ولذلك كل طفرة تُنزع **وحدها**، ويُقارَن **مجموع الحالات الساقطة** بمجموعة متوقّعة
سلفاً من التحليل — لا "سقط شيء ما". وطفرة تُسقط حالةً **غير** متوقّعة تعني أن
فهمنا للعقد خاطئ، لا أن الطفرة جيدة.

**حدّ التغطية المعلن:** الطفرات ‎4‎ و‎5‎ تقع في الودجة (`goalball_gesture_layer.dart`)
ولا تراها أدوات المنطق الخالص (`dart run` لا يُشغّل Flutter). فالحارس الوحيد
عليها هو `tool/audit_goalball_gesture_wiring.py` البنيوي — وهذا مذكور صراحةً
في مخرجات الطفرة بدل إيهام بتغطية سلوكية لا وجود لها.

**ومعه ملف مكمّل: `tool/falsify_goalball_mirror_contract.py`.** وهو يُبطل
**القسم الثالث** من الحارس نفسه (عقد المرآة بين الخادم والعميل) بـ٧ طفرات
**بلا `dart run`** — وطفرته الأولى هي الطفرة ‎6‎ أدناه. **ولماذا فُصلت؟**
لأن قياس هذه البيئة (٢٠٢٦-١٠-٠٧) يقول إن `dart run` **يفشل كلياً** هنا
(`CreateFile failed 231 — All pipe instances are busy`)، فهذا الملف لا يعمل
على جهاز المستخدم إطلاقاً، ولو بقي عقد المرآة محصوراً فيه لسقط تكذيبه كلّه —
وهو عقد **صامت الانحراف** (صدٌّ سليم يُرفض بلا خطأ ولا سجل). فالمكمّل يقيس ما
لا يحتاج دارت: النصّ وحده. وطفرات عقد المرآة في المكمّل **أوسع** من الطفرة
‎6‎ وحدها: الجهة المشتركة (`orientation`) ونمط الفرق وفرضيّتا التكافؤ.

شغّلها: python tool/falsify_goalball_gesture.py
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LOGIC = ROOT / "lib" / "src" / "features" / "games" / "domain" / "goalball_gesture_logic.dart"
LAYER = (
    ROOT
    / "lib"
    / "src"
    / "features"
    / "games"
    / "presentation"
    / "goalball_gesture_layer.dart"
)
ROOM = (
    ROOT
    / "lib"
    / "src"
    / "features"
    / "rooms"
    / "presentation"
    / "room_detail"
    / "room_detail_goalball.dart"
)
AUDIT = ROOT / "tool" / "audit_goalball_gesture_wiring.py"
LOGIC_CHECK = ROOT / "tool" / "goalball_logic_check.dart"
ARC_CHECK = ROOT / "tool" / "goalball_arc_ratio_check.dart"
REPRO = ROOT / "tool" / "goalball_gesture_bug_repro.dart"


class HarnessDidNotRun(RuntimeError):
    """أداة لم تُكمل — فسقوط الحالات عندها لا يعني شيئاً."""


def find_dart() -> str:
    """مسار `dart` التنفيذي.

    **لماذا لا نعتمد على `PATH`؟** تشغيل هذا الملف من Python على Windows لا يرى
    `dart` الذي يراه الـshell (`/c/flutter/bin/dart` سكربت bash). فالفشل يظهر
    `FileNotFoundError` بدل نتيجة فحص — أي أن الأداة **تنهار** لا **تفشل**.
    نبحث عن `dart.exe` في مذريات SDK المعروفة، ثم نرجع إلى `dart` من `PATH`.
    """
    candidates = [
        Path("C:/flutter/bin/cache/dart-sdk/bin/dart.exe"),
        Path.home() / "flutter" / "bin" / "cache" / "dart-sdk" / "bin" / "dart.exe",
        Path("C:/src/flutter/bin/cache/dart-sdk/bin/dart.exe"),
        Path("C:/tools/flutter/bin/cache/dart-sdk/bin/dart.exe"),
    ]
    for candidate in candidates:
        if candidate.exists():
            return str(candidate)
    return "dart"


DART = find_dart()


def dominant_terminator(source: str) -> str:
    """نهايات الأسطر الغالبة في الملف المقروء."""
    crlf = source.count("\r\n")
    lf = source.count("\n") - crlf
    return "\r\n" if crlf > lf else "\n"


def with_terminator(text: str, terminator: str) -> str:
    """يعيد النصّ بنهايات أسطر الملف الفعلية.

    **العطل المقيس الذي جاءت هذه الدالة لإصلاحه — «مكذِّب ميت»:**
    مراسي هذا الملف مكتوبة بـ`\\n`، و`goalball_gesture_logic.dart` كان مكتوباً
    بـ**CRLF** (مخالفاً `.gitattributes` الذي ينصّ `*.dart text eol=lf`) — فصار
    `source.count(old)` **صفراً** لكل مرساة، فرفع `replace_once` الـ`SystemExit`
    عند أول طفرة، وتوقّف المكذِّب كلّه.

    **وأخطر ما في العطل ليس الموت بل شكل الموت:** الرسالة المطبوعة
    «الموضع ليس وحيداً (0 مرة) — الطفرة غامضة» تُقرأ كخلل في الأداة لا كحارس
    سقط، فلا أحد يفتح الملف المُطفَّر. ولو كان الموت صاخباً لَكُشف يوم وقع.

    والعلاج هنا: تُقرأ نهايات الملف الفعلية وتُبنى بها المرساة والبديل معاً —
    فلا تعود نهايات الأسطر قادرة على قتل المكذِّب، ولا على إنتاج ملف بنهايات
    مختلطة.
    """
    if terminator == "\n" or "\n" not in text:
        return text
    return text.replace("\n", terminator)


def replace_once(source: str, old: str, new: str, label: str) -> str:
    """يستبدل مرة واحدة، ويرفض إن لم يكن الموضع **وحيداً** — وإلا فالطفرة مبهمة.

    **ولا تفترض نهايات الأسطر:** تُجرَّب المرساة كما هي، فإن لم تُطابق تُبنى
    بنهايات الملف الفعلية (انظر [with_terminator] للعطل الذي جاء هذا لأجله).
    """
    terminator = dominant_terminator(source)
    candidates = [(old, new), (with_terminator(old, terminator),
                               with_terminator(new, terminator))]
    for old_candidate, new_candidate in candidates:
        if source.count(old_candidate) == 1:
            return source.replace(old_candidate, new_candidate, 1)
    count = source.count(old)
    raise SystemExit(
        f"[{label}] الموضع ليس وحيداً ({count} مرة) — الطفرة غامضة:\n{old[:200]}"
    )


def read_source(path: Path) -> str:
    """يقرأ الملف نصًّا **بلا تحويل نهايات الأسطر** — بايتات داخلة، بايتات خارجة.

    **العطل المقيس الذي جاءت هذه الدالة والتابعة لها لإصلاحه:**
    `Path.read_text` يقرأ بوضع universal-newlines فيحوّل `\\r\\n` إلى `\\n`،
    و`Path.write_text` **يحوّل `\\n` إلى `os.linesep`** — أي `\\r\\n` على ويندوز.
    فأثر كل تشغيل لهذه الأداة: الملفات التي تطفّرها تُعاد مكتوبة بـ**CRLF**
    وإن كانت في المستودع بـLF. تشويه صامت لنهايات أسطر ملفات لم يقصدها التعديل
    إطلاقاً، ولا علاقة له بأي طفرة.

    **والقياس:** `room_detail_goalball.dart` كان **1413** بايت CR بعد تشغيل
    الأداة، مع أن الجلسة السابقة طبّعته إلى **صفر**. وعدد البايتات عاد مطابقاً
    للرقم القديم بالضبط، فالتشخيص لا يحتمل الشكّ: الأداة هي المُعيد للـCRLF.

    **والأثر العملي:** تحذير git عند كل مقارنة، وملفات تبدو مُعدَّلة في محرّرات
    تُظهر نهايات الأسطر — أي ضجيج يُخفي التعديل الحقيقي.
    """
    return path.read_bytes().decode("utf-8")


def write_source(path: Path, text: str) -> None:
    """يكتب نصًّا مُطفَّراً بلا أي تحويل لنهايات الأسطر (المقابل لـ[read_source])."""
    path.write_bytes(text.encode("utf-8"))


def run(command: list[str]) -> str:
    result = subprocess.run(
        command,
        cwd=str(ROOT),
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
    )
    return (result.stdout or "") + (result.stderr or "")


def fail_names(output: str) -> list[str]:
    """أسماء الحالات الساقطة — مع تفادي أخذ التفصيل بعد الفاصل."""
    names = []
    for line in output.splitlines():
        stripped = line.strip()
        if not stripped.startswith("FAIL:"):
            continue
        name = stripped[len("FAIL:") :].strip()
        if "  → " in name:
            name = name.split("  → ")[0].strip()
        names.append(name)
    return names


def run_harness() -> tuple[list[str], list[str], list[str], list[str]]:
    logic = run([DART, "run", str(LOGIC_CHECK.relative_to(ROOT))])
    arc = run([DART, "run", str(ARC_CHECK.relative_to(ROOT))])
    repro = run([DART, "run", str(REPRO.relative_to(ROOT))])
    audit = run([sys.executable, str(AUDIT.relative_to(ROOT))])
    for label, output, marker in (
        ("goalball_logic_check", logic, ("ALL PASS", "FAILURE(S)")),
        ("goalball_arc_ratio_check", arc, ("ALL PASS", "FAILURE(S)")),
        ("goalball_gesture_bug_repro", repro, ("نجحت", "فاشل")),
        ("audit_goalball_gesture_wiring", audit, ("ALL PASS", "FAILURE(S)")),
    ):
        if not any(token in output for token in marker):
            raise HarnessDidNotRun(
                f"{label} لم يُكمل — لا علامة إتمام. المخرجات:\n{output[-2000:]}"
            )
    return (
        fail_names(logic),
        fail_names(arc),
        fail_names(repro),
        fail_names(audit),
    )


# ───────────────────────────────────────────────────────────────────────────
# الطفرات: (الاسم، الملف، القديم، الجديد، مجموعة الحالات المتوقّعة سقوطها)
# ───────────────────────────────────────────────────────────────────────────
# كل عنصر في المجموعة **مقطع مميّز** من اسم الحالة. ويُشترط أن يطابق كل سطر
# ساقط مقطعاً واحداً بالضبط، وأن يُطابق كل مقطع سطراً واحداً — فالمقارنة
# **مجموعية لا جزئية**، والطفرة التي تُسقط حالة غير متوقّعة تفشل الفحص.
MUTATIONS: list[tuple[str, Path, str, str, set[str], str]] = [
    (
        "1. نزع حارس الفرع الأفقي",
        LOGIC,
        '  if (deferContradiction) return GoalballGestureDecision(prepare: offered);\n',
        '',
{
            "أفقي مخالف بنسبة ‎8.0×‎ (فوق عتبة المحور): حارس المخالفة وحده يمنعه",
            "مسار الودجة: المخالفة المستقيمة لا تُرسل أثناء الحركة وتُمرَّر عند الرفع",
            "الحارس موجود على الفرعين",
        },
        'الفرع الأفقي وحده. وبوابة المحور تحجب ما كان هذا الحارس يحجبه (نسب دون العتبة)، فلم يبقَ له إلا الحالات **فوق** العتبة — وهي المعزولة عمداً بحالة \u200e8.0×\u200e.',
    ),
    (
        "2. نزع حارس الفرع الرأسي",
        LOGIC,
        '    if (deferContradiction) return const GoalballGestureDecision();\n',
        '',
{
            "إيماءة up مخالفة لتوقّع down",
            "الحارس موجود على الفرعين",
        },
        'الفرع الرأسي وحده — ولا يمسّ مسار القوس الأفقي. ولأن صدّاً رأسياً صريحاً (\u200e0, -25\u200e) نسبته \u200e∞\u200e فالبوابة مفتوحة، فالحارس هو الحامل وحده.',
    ),
    (
        "3. تعطيل دالة المخالفة (تُرجع false دائماً)",
        LOGIC,
        'bool contradictsGoalballExpectation(String? expected, String direction) =>\n    expected != null && expected.isNotEmpty && direction != expected;\n',
        'bool contradictsGoalballExpectation(String? expected, String direction) => false;\n',
{
            "المخالفة تُكتشف بدالة صريحة",
            "إيماءة up مخالفة لتوقّع down",
            "أفقي مخالف بنسبة ‎8.0×‎ (فوق عتبة المحور): حارس المخالفة وحده يمنعه",
            "مسار الودجة: المخالفة المستقيمة لا تُرسل أثناء الحركة وتُمرَّر عند الرفع",
            "contradictsGoalballExpectation",
        },
        'تُعطّل الحارس من جذره فيسقط الفرعان معاً، وتسقط معه الحالات المعزولة بنسبة \u200e8.0×\u200e (فوق عتبة المحور) والرأسية الصريحة.',
    ),
    (
        "4. الودجة لا تمرّر isRelease عند الرفع",
        LAYER,
        '      _evaluate(event.localPosition, isRelease: true);\n',
        '      _evaluate(event.localPosition);\n',
{
            "_finishPointer",
        },
        'لا تراه أدوات المنطق — الحارس الوحيد بنيوي (الودجة خارج نطاق dart run).',
    ),
    (
        "5. الودجة تمرّر isRelease أثناء الحركة أيضاً",
        LAYER,
        '    _evaluate(event.localPosition);\n  }\n',
        '    _evaluate(event.localPosition, isRelease: true);\n  }\n',
{
            "_movePointer",
        },
        'يُعيد الحسم الفوري في منتصف الإيماءة — أي العطل نفسه.',
    ),
    (
        "6. قلب مرآة الاتجاه المتوقّع في العميل (down ← up)",
        ROOM,
        "      case GoalballDirection.down:\n        return 'down';\n",
        "      case GoalballDirection.down:\n        return 'up';\n",
        {
            "العميل: up",
        },
        'انحراف صامت تماماً: كل صدّ لرمية سفلية يُرفض ويُهتزّ الهاتف.',
    ),
    (
        "7. نزع حارسَي المخالفة معاً (الأفقي والرأسي)",
        LOGIC,
        '  if (deferContradiction) return GoalballGestureDecision(prepare: offered);\n',
        '',
{
            "إيماءة up مخالفة لتوقّع down",
            "أفقي مخالف بنسبة ‎8.0×‎ (فوق عتبة المحور): حارس المخالفة وحده يمنعه",
            "مسار الودجة: المخالفة المستقيمة لا تُرسل أثناء الحركة وتُمرَّر عند الرفع",
            "الحارس موجود على الفرعين",
        },
        '\u200e⚠️ **ليس «الإصلاح كله» بعد الآن.** الإصلاح الجذري لعطل اليوم هو بوابة المحور (الطفرة \u200e8\u200e)، لا حارس المخالفة. فنزع الحارسين يُسقط المخالفات وحدها.',
    ),
    (
        "8. نزع بوابة المحور (الإصلاح الجذري لعطل ‎2026-09-23‎)",
        LOGIC,
        '  final mustWaitForClearAxis =\n      !isRelease && !goalballAxisIsDecided(dx, dy, ratio: axisRatio);\n',
        '  final mustWaitForClearAxis = false;\n',
{
            "قوس ‎75°‎: **لا إجراء أثناء الحركة** — المحور ملتبس فيُنتظر",
            "محصّلة ملتبسة بلا توقّع (‎2.5×‎): لا إرسال ولا قفل أثناء الحركة",
            "كل قوس يريد الأعلى (‎30°–85°‎) يُقرأ up — مدافعاً ورمياً",
            "وكل قوس رمية حرة (‎30°–85°‎) يُقرأ up — بلا توقّع",
            "محصّلات الأقواس الأفقية (‎1.11×‎–‎2.48×‎) لا تُرسل وسطاً أثناء الحركة",
            "إيماءة ملتبسة ‎(-14, -12.6)‎: لا إرسال ولا قفل أثناء الحركة",
            "(1) قوس 60°→0°",
            "(1) قوس 70°→0°",
            "(1) قوس 80°→0°",
            "(1) قوس 85°→0°",
            "(2) قوس 60°→0°",
            "(2) قوس 70°→0°",
            "(2) قوس 80°→0°",
            "(2) قوس 85°→0°",
            "(4) قوس 60°→0°",
            "(4) قوس 70°→0°",
            "(4) قوس 80°→0°",
            "(4) قوس 85°→0°",
            "(5) قوس 60°→0°",
            "(5) قوس 70°→0°",
            "(5) قوس 80°→0°",
            "(5) قوس 85°→0°",
            "(3) قوس 60°→0° نازل",
            "(3) قوس 70°→0° نازل",
            "(3) قوس 80°→0° نازل",
            "(3) قوس 85°→0° نازل",
            "(6) قوس 30°→0° ثم أفقي",
        },
        '**هذه هي الطفرة الحاملة للإصلاح.** تُعيد العطل الأصلي: الحسم عند العبور يقرأ بداية القوس ثم يقفل الإيماءة. وتسقط معها كل حالات الأقواس (\u200e60°\u200e–\u200e85°\u200e) في المسبار، وحالة الانعكاس (٦) \u200e30°\u200e.',
    ),
    (
        "9. تخفيض عتبة الإجراء الأفقي إلى عتبة الرأسي (‎3.0 ← 1.5)",
        LOGIC,
        'const double goalballHorizontalDominanceRatio = 3.0;',
        'const double goalballHorizontalDominanceRatio = 1.5;',
{
            "محصّلة ملتبسة بلا توقّع (‎2.5×‎): لا إرسال ولا قفل أثناء الحركة",
            "كل قوس يريد الأعلى (‎30°–85°‎) يُقرأ up — مدافعاً ورمياً",
            "وكل قوس رمية حرة (‎30°–85°‎) يُقرأ up — بلا توقّع",
            "محصّلات الأقواس الأفقية (‎1.11×‎–‎2.48×‎) لا تُرسل وسطاً أثناء الحركة",
            "(1) قوس 80°→0°",
            "(1) قوس 85°→0°",
            "(2) قوس 80°→0°",
            "(2) قوس 85°→0°",
            "(4) قوس 80°→0°",
            "(4) قوس 85°→0°",
            "(5) قوس 80°→0°",
            "(5) قوس 85°→0°",
            "(3) قوس 80°→0° نازل",
            "(3) قوس 85°→0° نازل",
        },
        '\u200e⚠️ **هذه الطفرة تُثبت أن الرقم \u200e3.0\u200e ليس تزييناً.** تسقط بها الأقواس الحادّة وحدها (\u200e80°\u200e و\u200e85°\u200e، ونسبتها عند العبور \u200e2.05\u200e و\u200e2.48\u200e): أي أن العتبة الواحدة \u200e1.5\u200e **لا تكفي** — وهي حجّة الفصل بين العتبتين.',
    ),
    (
        "10. تخفيض عتبة الإجراء الرأسي إلى ‎1.0",
        LOGIC,
        'const double goalballAxisDominanceRatio = 1.5;',
        'const double goalballAxisDominanceRatio = 1.0;',
{
            "قوس ‎75°‎: **لا إجراء أثناء الحركة** — المحور ملتبس فيُنتظر",
            "(6) قوس 30°→0° ثم أفقي",
        },
        'تُثبت أن عتبة الرأسي \u200e1.5\u200e حاملة أيضاً: بها يسقط **الانعكاس** — لاعب يريد الوسط وإصبعه يرتفع أولاً (نسبة \u200e1.11\u200e) فيُقرأ `up` ويُرسل فوراً.',
    ),
]


def main() -> int:
    print("── الأساس: كل الأدوات خضراء قبل أي طفرة ──")
    logic_failures, arc_failures, repro_failures, audit_failures = run_harness()
    baseline = logic_failures + arc_failures + repro_failures + audit_failures
    if baseline:
        print("FAIL: الأساس ليس أخضر — لا معنى لتكذيب طفرة فوق أساس مكسور:")
        for name in baseline:
            print(f"      {name}")
        return 1
    print("ok  : الأدوات الأربع خضراء (0 حالة ساقطة)")

    # الطفرة 7 تحتاج نزع الحارسين معاً؛ فتُنفَّذ بتطبيق طفرتين متتاليتين على
    # الملف نفسه بدل نصّ واحد. (تُدار أدناه عبر قائمة استبدالات.)
    extra_replacements: dict[str, list[tuple[str, str]]] = {
        "7. نزع حارسَي المخالفة معاً (الأفقي والرأسي)": [
            (
                "    if (deferContradiction) return const GoalballGestureDecision();\n",
                "",
            ),
        ],
    }

    originals: dict[Path, str] = {}
    failures = 0

    try:
        for name, path, old, new, expected, note in MUTATIONS:
            originals.setdefault(path, read_source(path))
            # نبدأ دائماً من الأصل لا من نصّ مُطفَّر سابقاً.
            source = originals[path]
            mutated = replace_once(source, old, new, name)
            for extra_old, extra_new in extra_replacements.get(name, []):
                mutated = replace_once(mutated, extra_old, extra_new, name)
            write_source(path, mutated)

            try:
                logic_hits, arc_hits, repro_hits, audit_hits = run_harness()
            except HarnessDidNotRun as error:
                failures += 1
                print(f"FAIL: {name}  → الأداة لم تُكمل: {error}")
                write_source(path, originals[path])
                continue

            actual = logic_hits + arc_hits + repro_hits + audit_hits

            # كل سطر ساقط يجب أن يطابق مقطعاً واحداً بالضبط من المتوقّع — فسطر
            # لا يطابق شيئاً = عطل لم نتوقّعه (فهمنا للعقد خاطئ، لا الطفرة جيدة).
            # ويُشترط أن يُطابق كل مقطع متوقّع سطراً **واحداً على الأقل**؛ وتكرار
            # المقطع على عدة أسطر مقبول لأنه يعني الحالة نفسها بمدخلات مختلفة.
            unmatched: list[str] = []
            matched: list[str] = []
            for hit in actual:
                hits = [token for token in expected if token in hit]
                if len(hits) == 1:
                    matched.append(hits[0])
                else:
                    unmatched.append(hit)

            missing = sorted(expected - set(matched))

            if not unmatched and not missing:
                print(f"ok  : {name}  ({len(expected)} حالة، مطابقة بالضبط)")
                print(f"        {note}")
            else:
                failures += 1
                print(f"FAIL: {name}")
                print(f"        {note}")
                for hit in unmatched:
                    print(f"        حالة ساقطة **غير متوقّعة**: {hit}")
                for token in missing:
                    print(f"        حالة متوقّعة **لم تسقط**: {token}")

            write_source(path, originals[path])

    finally:
        for path, source in originals.items():
            if read_source(path) != source:
                write_source(path, source)

    print("")
    print("── التحقق من الاستعادة: الأساس أخضر مرة أخرى ──")
    logic_hits, arc_hits, repro_hits, audit_hits = run_harness()
    restored = logic_hits + arc_hits + repro_hits + audit_hits
    if restored:
        failures += 1
        print("FAIL: الملفات لم تُستعد — الحالات الساقطة بعد الاستعادة:")
        for name in restored:
            print(f"      {name}")
    else:
        print("ok  : الملفات استُعيدت والأدوات الأربع خضراء")

    print("")
    if failures:
        print(f"{failures} FAILURE(S)")
        return 1
    print("ALL PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
