#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""تكذيب عقد دليل البلاغ: كل قاعدة تُنزع وحدها، ويُقاس **بالضبط** ما يسقط.

**القاعدة المتبعة هنا:** الأخضر لا يعني شيئاً حتى يُرى **أحمر للسبب الصحيح**.
فلا يكفي أن تنجح الحالات؛ يجب أن تُثبَت أنها **تسقط** حين تُنزع القاعدة وحدها —
وإلا فهي تغطية وهمية (تنجح لأي سبب).

**ولماذا كُتب هذا المكذِّب اليوم:** كان `tool/report_evidence_check.dart` يسقط في
**١٣ حالة**، وخط الأساس في `tool/dart_checks_baseline.txt` يصف السبب بأنه
«استثناء وقت التشغيل… يحتاج تشخيصاً» — فقُرِئ **كخلل في الأداة لا كانحراف عقد**،
وجلست ١٣ حالة معطّلة. والسبب الحقيقي **واحد**: قاعدة `bothPartiesRequired`
أُضيفت إلى المنطق بعد كتابة المرآة، وصارت كل فيكسترات «المسار السليم» تُرفض قبل
أن تُقاس. **فالمرآة كانت متقادمة لا مكسورة.**

**وثلاثة من تلك الحالات كانت «أجوف»:** `!allowed` فيها كان صحيحاً لأن **قاعدة
أخرى** رفضت، لا لأن ما تسمّيه يعمل. ولذلك يفحص هذا المكذِّب **اسم الحالة الساقطة**
لا مجرّد سقوط شيء — فالسقوط لأي سبب لا يُثبت شيئاً.

شغّلها: python tool/falsify_report_evidence.py
"""

from __future__ import annotations

import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LOGIC = ROOT / "lib" / "src" / "core" / "support" / "report_evidence_logic.dart"
CHECK = ROOT / "tool" / "report_evidence_check.dart"

# علامة أن الأداة **أكملت**. بلاها، سقوط الحالات قد يعني انهيار الأداة لا انحراف
# العقد — والاثنان يُقرآن واحداً إن لم يُفصلا.
DONE_MARKER = "النتيجة:"
FAIL_PREFIX = "[FAIL] "


class HarnessDidNotRun(RuntimeError):
    """الأداة لم تُكمل — فسقوط الحالات عندها لا يعني شيئاً."""


def find_dart() -> str:
    """مسار `dart` التنفيذي.

    **لماذا لا نعتمد على `PATH`؟** تشغيل هذا الملف من Python على Windows لا يرى
    `dart` الذي يراه الـshell (`/c/flutter/bin/dart` سكربت bash). فالفشل يظهر
    `FileNotFoundError` بدل نتيجة فحص — أي أن الأداة **تنهار** لا **تفشل**.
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

    **العطل المقيس الذي جاءت هذه الدالة لإصلاحه — «مكذِّب ميت»:** مراسي المكذّب
    تُكتب بـ`\\n`، فإن كان الملف CRLF صار `source.count(old)` **صفراً** لكل مرساة،
    ورفع `replace_once` الـ`SystemExit` عند أول طفرة، وتوقّف المكذّب كلّه.

    **وأخطر ما في العطل ليس الموت بل شكل الموت:** الرسالة المطبوعة «الموضع ليس
    وحيداً (0 مرة) — الطفرة غامضة» تُقرأ كخلل في الأداة لا كحارس سقط، فلا أحد
    يفتح الملف المُطفَّر. ولو كان الموت صاخباً لَكُشف يوم وقع.
    """
    if terminator == "\n" or "\n" not in text:
        return text
    return text.replace("\n", terminator)


def replace_once(source: str, old: str, new: str, label: str) -> str:
    """يستبدل مرة واحدة، ويرفض إن لم يكن الموضع **وحيداً** — وإلا فالطفرة مبهمة."""
    terminator = dominant_terminator(source)
    candidates = [
        (old, new),
        (with_terminator(old, terminator), with_terminator(new, terminator)),
    ]
    for old_candidate, new_candidate in candidates:
        if source.count(old_candidate) == 1:
            return source.replace(old_candidate, new_candidate, 1)
    raise SystemExit(
        f"[{label}] الموضع ليس وحيداً ({source.count(old)} مرة) — الطفرة غامضة:\n"
        f"{old[:200]}"
    )


def read_source(path: Path) -> str:
    """يقرأ الملف نصًّا **بلا تحويل نهايات الأسطر** — بايتات داخلة، بايتات خارجة.

    `Path.read_text` يقرأ بوضع universal-newlines فيحوّل `\\r\\n` إلى `\\n`،
    و`Path.write_text` **يحوّل `\\n` إلى `os.linesep`** — أي `\\r\\n` على ويندوز.
    فأثر كل تشغيل بلا هاتين الدالتين: الملفات المُطفَّرة تُعاد بـCRLF وإن كانت
    في المستودع بـLF. تشويه صامت لنهايات أسطر لا علاقة له بأي طفرة.
    """
    return path.read_bytes().decode("utf-8")


def write_source(path: Path, text: str) -> None:
    """يكتب نصًّا مُطفَّراً بلا أي تحويل لنهايات الأسطر (المقابل لـ[read_source])."""
    path.write_bytes(text.encode("utf-8"))


def run_harness() -> list[str]:
    """يشغّل المرآة ويُعيد **أسماء** الحالات الساقطة."""
    result = subprocess.run(
        [DART, "run", str(CHECK.relative_to(ROOT))],
        cwd=str(ROOT),
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
    )
    output = (result.stdout or "") + (result.stderr or "")
    if DONE_MARKER not in output:
        raise HarnessDidNotRun(f"المرآة لم تُكمل. المخرجات:\n{output[-2000:]}")
    names = []
    for line in output.splitlines():
        stripped = line.strip()
        if stripped.startswith(FAIL_PREFIX):
            names.append(stripped[len(FAIL_PREFIX):].strip())
    return names


# ───────────────────────────────────────────────────────────────────────────
# الطفرات: (الاسم، القديم، الجديد، مجموعة أسماء الحالات المتوقّع سقوطها، الشرح)
#
# وكل اسم في المجموعة **يجب أن يطابق حالة ساقطة واحدة بالضبط**، وكل حالة ساقطة
# يجب أن تطابق اسماً واحداً — فالمقارنة **مجموعية لا جزئية**. وحالة تسقط ولا
# نعرف لماذا تعني أن فهمنا للعقد خاطئ، لا أن الطفرة جيدة.
# ───────────────────────────────────────────────────────────────────────────
MUTATIONS: list[tuple[str, str, str, set[str], str]] = [
    (
        "1. نزع شرط الطرفين",
        "  if (!hasReporter || !hasReported) {",
        "  if (false) {",
        {
            "طرف واحد (المُبلِّغ وحده) ⇒ يُرفض",
            "المُبلِّغ وحده ⇒ السبب bothPartiesRequired",
            "طرف واحد (المُبلَّغ عنه وحده) ⇒ يُرفض",
            "المُبلَّغ عنه وحده ⇒ السبب bothPartiesRequired",
            "الحدّ الأدنى رسالتان لا واحدة (واحدة من كل طرف)",
        },
        'القاعدة التي أُضيفت بعد كتابة المرآة، وهي سبب الفشول الثلاثة عشر. '
        'وسقوط الخمس يؤكّد أن المرآة تعرفها الآن — ولو لم تكن تعرفها لسقطت '
        'الخمس كما سقطت من قبل بلا أن يُفهم السبب.',
    ),
    (
        "2. إسقاط الصوت من حساب الطول",
        "    if (item.isVoice) {\n      total += item.audioUrl!.length + 24;\n    }\n",
        "",
        {
            "الصوتيات تُحسب في الطول لا تُسقط منه",
            "ورفضها لطولها لا لسبب آخر (كان يمرّ بالسبب الخطأ)",
        },
        'الرسالة الصوتية بلا نصّ، فإسقاطها من الحساب يجعل عشرين مقطعاً بلا رابط '
        'تمرّ كأنها فراغ. **وكانت «الصوتيات تُحسب» تمرّ قبل اليوم للسبب الخطأ** '
        '(شرط الطرفين) — فالتأكيد على السبب `tooLong` هو ما يجعلها حارسة فعلاً.',
    ),
    (
        "3. تعطيل سقف الطول",
        "  if (total > reportEvidenceMaxChars) {",
        "  if (total > reportEvidenceMaxChars * 100) {",
        {
            "نصّ أطول من الحدّ ⇒ يُرفض",
            "نصّ أطول من الحدّ ⇒ السبب tooLong",
            "الصوتيات تُحسب في الطول لا تُسقط منه",
            "ورفضها لطولها لا لسبب آخر (كان يمرّ بالسبب الخطأ)",
            "دليل فوق السقف يُرفض",
        },
        'السقف هو ما يحمي حقل التوصيف (١٥٠٠ حرف) من أن يمتلئ قبل أن يكتب '
        'المُبلِّغ حرفاً. و«عند السقف تماماً يُقبل» **لا تسقط** — وهذا صحيح: '
        'رفع السقف يُبقي المقبول مقبولاً، والحارس هو الجهة العليا وحدها.',
    ),
    (
        "4. كتابة سطر المحتوى بلا شرط",
        "    if (body.isNotEmpty) {",
        "    if (true) {",
        {
            "مدّتها تُذكر بالثواني لا بالمللي",
            "تُشار إلى المرفق ليعرف المشرف أنه يشغّله",
            "رسالة فراغها فقط لا تُنتج سطر محتوى وهمياً",
        },
        'فرع واحد يحمل قاعدتين: «لا سطر لمحتوى فارغ» و«الصوتية تُشرح بمدّتها». '
        'فإلغاء الشرط يُسقط الثلاث معاً — ولذلك تُذكر كلها لا الأولى وحدها. '
        '**وسطر الوصف يبقى في الحالتين**، فيبقى فحصه أخضر بحق.',
    ),
    (
        "5. كتابة الفاصل بعد الرسالة الأخيرة أيضاً",
        "    if (!identical(item, items.last)) buffer.writeln('');",
        "    buffer.writeln('');",
        set(),
        '⚠️ **طفرة لا تُسقط شيئاً — وهذا مقيس ومقصود، وهو نتيجة لا عجز.** '
        'الدالة تُعيد `buffer.toString().trimRight()`، فالفاصل الأخير يُقتطع '
        'قبل أن يراه أي فحص. أي أن الحارس **غير قابل للملاحظة من الخارج**: '
        'السلوك الذي يحرسه لا يمكن أن يُرى. فهو إمّا احتياط مزدوج مقصود '
        '(فليبقَ مع تعليق يقول ذلك)، وإمّا شرط لا فائدة له. **والأسوأ أن '
        'تُقرأ كحارس عامل.** قراره للمالك لا لي.',
    ),
    (
        "6. إسقاط حشو معرّف الدليل",
        "  if (id.length >= 8) return id;\n  return id.padRight(8, '0');\n",
        "  return id;\n",
        {"المدخل الفراغي لا ينتج مفتاحاً فارغاً"},
        'الخادم يرفض أي معرّف أقصر من ٨ حروف، فمعرّفان فارغان ينتجان `ev_x_x` '
        '(٦ حروف) فيصير الدليل مرفوعاً بمفتاح لا يمكن طلبه — **مرفق مفقود بلا '
        'أي خطأ ظاهر**. ولهذا يجب أن يسقط هذا الفحص وحده.',
    ),
    (
        "7. تقليص نصف قطر السياق (٢ ← ١)",
        "const int reportEvidenceContextRadius = 2;",
        "const int reportEvidenceContextRadius = 1;",
        {
            "التوسيع يشمل نصف القطر حول المختارة",
            "أولى الرسائل هي c1",
            "آخرها c5",
            "الترتيب الزمني محفوظ",
            "عند بداية المحادثة لا يُتجاوز المدى",
            "عند نهاية المحادثة لا يُتجاوز المدى",
            "المتباعدان يُنتجان مجموعتين لا مدىً ممتلئاً",
            "لا تكرار في المدى",
            "أربعة أسطر موسومة سياقاً ولا وسم على المختارة",
            "الموسَّع يحمل المحادثة كلها (نصف القطر يغطيها)",
        },
        'الرقم ٤ (رسالتان قبل ورسالتان بعد) هو الفارق بين «سياق محيط» و«محادثة '
        'كاملة»، وبين أن يُقرأ من بدأ الإساءة وأن يُظلم أحد الطرفين. وتسقط معه '
        'حدود المحادثة (البداية والنهاية) والفجوة، لأن كلها مقاسات على المدى. '
        '**و«لا تكرار في المدى» تسقط معها وهي تقيس الطول أيضاً** (`== 6`) لا '
        'التكرار وحده — وهذا كشفه هذا المكذّب: توقّعنا أولاً ألّا تسقط، فسقطت. '
        'واسمها أضيق من قياسها، وهذا في حدّ ذاته ملاحظة على التسمية.',
    ),
    (
        "8. رفع مقاطع السياق إلى المخزن",
        "    if (item.isContext) continue;\n",
        "",
        {
            "يُرفع المقطع المختار وحده",
            "المرفوع هو v1",
            "لا يُرفع مقطع سياقي",
        },
        'المُبلِّغ لم يختر مقاطع السياق، ورفعها ينقل **صوتاً لم يقصده** إلى مخزن '
        'الأدلة. وتسقط الثلاث معاً لأن الفحص يقيس العدد والهوية والاستثناء — '
        'وكلها تنكسر معاً حين يُرفع السياق.',
    ),
]


def main() -> int:
    print("── الأساس: المرآة خضراء قبل أي طفرة ──")
    baseline = run_harness()
    if baseline:
        print("FAIL: الأساس ليس أخضر — لا معنى لتكذيب طفرة فوق أساس مكسور:")
        for name in baseline:
            print(f"      {name}")
        return 1
    print("ok  : المرآة خضراء (0 حالة ساقطة)")

    original = read_source(LOGIC)
    failures = 0

    try:
        for name, old, new, expected, note in MUTATIONS:
            mutated = replace_once(original, old, new, name)
            write_source(LOGIC, mutated)

            try:
                actual = run_harness()
            except HarnessDidNotRun as error:
                failures += 1
                print(f"FAIL: {name}  → الأداة لم تُكمل: {error}")
                write_source(LOGIC, original)
                continue

            # كل حالة ساقطة يجب أن تطابق اسماً واحداً بالضبط من المتوقّع.
            unmatched = [hit for hit in actual if sum(t in hit for t in expected) != 1]
            missing = sorted(expected - {t for hit in actual for t in expected if t in hit})

            if not unmatched and not missing:
                if expected:
                    print(f"ok  : {name}  ({len(expected)} حالة، مطابقة بالضبط)")
                else:
                    print(f"ملاحظة: {name}  (لا تُسقط شيئاً — مقيس)")
                print(f"        {note}")
            else:
                failures += 1
                print(f"FAIL: {name}")
                print(f"        {note}")
                for hit in unmatched:
                    print(f"        حالة ساقطة **غير متوقّعة**: {hit}")
                for token in missing:
                    print(f"        حالة متوقّعة **لم تسقط**: {token}")

            write_source(LOGIC, original)

    finally:
        if read_source(LOGIC) != original:
            write_source(LOGIC, original)

    print("")
    print("── التحقق من الاستعادة: المرآة خضراء مرة أخرى ──")
    restored = run_harness()
    if restored:
        failures += 1
        print("FAIL: الملف لم يُستعد — الحالات الساقطة بعد الاستعادة:")
        for name in restored:
            print(f"      {name}")
    else:
        print("ok  : الملف استُعيد والمرآة خضراء")

    print("")
    if failures:
        print(f"{failures} FAILURE(S)")
        return 1
    print("ALL PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
