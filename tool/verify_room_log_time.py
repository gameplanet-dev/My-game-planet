#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""يتحقّق من **صياغة الوقت النسبي** في سجل الغرفة بلغات التطبيق الأربع.

**لماذا أداة منفصلة؟** لأن هذا العطل **لا يظهر في العربية**. العربية تقول
«٥ دقيقة» — الوحدة مجرّدة بعد العدد. والثلاث الأخرى تُصرّفها: الإنجليزية
«5 minutes»، والفرنسية «5 heures»، والإسبانية «5 días». فمن يقرأ الشاشة
بالعربية — وهو مصدر التطبيق — يراها سليمة تماماً، بينما المستخدم الفرنسي
يقرأ «il y a 5 heure» بلا علامة جمع. **وهذا صنف عطل لا تكشفه مراجعة
العربية، ولا يظهر في أي سجل: يظهر فقط لمن لا يتكلّم لغة المطوّر.**

**وكيف نفحصه بلا تشغيل الواجهة؟** `AppStrings` يستورد `flutter/widgets`،
فاستيراده في `dart run` يفجّر أخطاء إطار العمل (قيد المشروع المعروف). فنقرأ
المعجم **نصياً** ونُطبّق نفس خوارزمية الاستبدال حرفياً (`{key}` بتمريرة
واحدة)، ثم نفحص المخرَج. القراءة النصّية تُثبت المحتوى؛ والخوارزمية المنسوخة
هي موضع الشكّ الوحيد — ولذلك تُطابق `AppStrings.text`، ومتى تغيّرت هناك
تغيّرت هنا.

**وما نرفضه في المخرَج:**
  1. وسم `{...}` باقٍ — يعني قالباً لم يُستبدل (وسيظهر حرفياً للمستخدم).
  2. صيغة الجمع بلا عدد — تدلّ على أن الوحدة لم تُصرَّف.
  3. تكرار الوحدة — «قبل دقيقة واحدة دقيقة» (عطل حقيقي وقع فعلاً).

الاستعمال:
    python tool/verify_room_log_time.py
"""
from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CATALOG = ROOT / "lib/src/core/l10n/strings/room_log.dart"

# وحدات الزمن ومفاتيح صيغها الثلاث — **مطابقة لـ`_unitKey` في الشاشة**.
# لو أُضيفت وحدة هناك ولم تُضَف هنا، ظهر النقص في الفحص لا في الإنتاج.
UNITS = {
    "دقيقة": ("دقيقة واحدة", "دقيقتان", "دقائق"),
    "ساعة": ("ساعة واحدة", "ساعتان", "ساعات"),
    "يوم": ("يوم واحد", "يومان", "أيام"),
    "شهر": ("شهر واحد", "شهران", "أشهر"),
    "سنة": ("سنة واحدة", "سنتان", "سنوات"),
}

LANGS = {"en": "englishRoomLog", "fr": "frenchRoomLog", "es": "spanishRoomLog"}

# **وحدات لا تتغيّر بين المفرد والجمع** — فتشابه القيمتين فيها صحيح لا عطل.
# الفرنسية «mois» (شهر) مفردها وجمعها سواء، كما «sheep» في الإنجليزية.
# وإدراجها هنا **مقصود ومُوثَّق** لا تسامح: لو تُرك الفحص عامّاً لأنذر
# عليها كاذباً، وأداة تُنذر كاذباً تُهمَل فلا تحرس شيئاً.
INVARIANT_UNITS = {
    ("fr", "mois"),
}


def parse_map(source: str, name: str) -> dict[str, str]:
    """يقرأ خريطة `const <name> = { … };` نصياً: مفتاح ← قيمة."""
    start = source.index(f"const {name} = {{")
    end = source.index("\n};", start)
    out: dict[str, str] = {}
    for line in source[start:end].split("\n"):
        line = line.strip()
        # سطر واحد لكل زوج — وهذا شرط الأدوات كلها (`find_split_keys`).
        match = re.match(r"^'((?:[^'\\]|\\.)*)':\s*'((?:[^'\\]|\\.)*)',$", line)
        if match:
            out[match.group(1)] = match.group(2)
    return out


def substitute(catalog: dict[str, str], source: str, params: dict) -> str:
    """نفس `AppStrings.text`: استبدال `{key}` **في تمريرة واحدة**.

    والتمريرة الواحدة هي الفرق الجوهري: قيمة مُعامل تحمل وسماً لا يُعالَج
    ثانيةً. وهذا ما أنتج «قبل دقيقة واحدة دقيقة» حين كان القالب يحمل
    `{unit}` مرّتين — مرة مستقلة ومرة داخل `{count}`.
    """
    value = catalog.get(source, source)
    if not params:
        return value
    return re.sub(
        r"\{(\w+)\}",
        lambda m: str(params[m.group(1)]) if m.group(1) in params else m.group(0),
        value,
    )


def render(catalog: dict[str, str], form: str, unit_key: str, value: int) -> str:
    """يعيد بناء ما تفعله `_relativeTime` حرفياً — بالمفاتيح لا بالتركيب."""
    one, two, many = UNITS[unit_key]
    if form == "one":
        count = substitute(catalog, one, {})
    elif form == "two":
        count = substitute(catalog, two, {})
    else:
        count = f"{value} {substitute(catalog, many, {})}"
    return substitute(catalog, "قبل {count}", {"count": count})


def main() -> int:
    source = CATALOG.read_text(encoding="utf-8")
    catalogs = {lang: parse_map(source, name) for lang, name in LANGS.items()}
    # العربية بلا معجم في `AppStrings`: المفتاح العربي **يُعاد كما هو**.
    catalogs["ar"] = {key: key for key in catalogs["en"]}

    print("=" * 70)
    print("صياغة الوقت النسبي — أربع لغات × ٥ وحدات × ٣ صيغ عدد")
    print("=" * 70)

    problems = 0
    for lang in ["ar", "en", "fr", "es"]:
        for unit_key in UNITS:
            for form, value in [("one", 1), ("two", 2), ("many", 5)]:
                out = render(catalogs[lang], form, unit_key, value)
                notes: list[str] = []

                if re.search(r"\{[A-Za-z_]+\}", out):
                    notes.append("وسم {…} باقٍ — قالب لم يُستبدل")
                if lang == "ar":
                    # **تكرار الوحدة** هو العطل الذي وقع فعلاً، وكشفه بالطول
                    # لا باحتواء النصّ: «يومان» تحوي «يوم» و«شهران» تحوي
                    # «شهر»، فبينما «دقيقتان» و«ساعتان» و«سنتان» لا تحويان
                    # الجذر — فـ`count(key)` يُنذر كاذباً في اثنتين منها.
                    #
                    # والبسط واضح: العربية بلا معجم، فالمفتاح **يُعاد كما هو**
                    # فيكون المخرَج = المفتاح بلا أي إحلال. فإن تجاوز طولُ
                    # المخرَج طولَ المفتاح، فقد أُقحم فيه شيء — وهذا التكرار.
                    key = {
                        "one": UNITS[unit_key][0],
                        "two": UNITS[unit_key][1],
                        "many": UNITS[unit_key][2],
                    }[form]
                    expected = f"قبل {key}" if form != "many" else f"قبل {value} {key}"
                    if out != expected:
                        notes.append(f"المخرَج \"{out}\" والمتوقّع \"{expected}\"")
                else:
                    # **صيغة الجمع يجب أن تختلف عن المفرد.** وهذا هو الفحص
                    # الذي يكشف العطل الأصلي: «5 minutes» و«5 minute» —
                    # الفرق كله في `s`، فلو تُركت القيمة المفردة («minute»)
                    # في مفتاح الجمع لقرأ الفرنسي «il y a 5 minute» بلا
                    # علامة جمع. **والرقم لا يكشف ذلك**: الرقم يأتي من
                    # الشاشة لا من القيمة، فالمخرَج يحوي «5» في الحالين.
                    # فالمقارنة على **القيمتين** لا على المخرَج.
                    if form == "many":
                        singular = catalogs[lang].get(unit_key, unit_key)
                        plural = catalogs[lang].get(UNITS[unit_key][2], "")
                        if (
                            plural == singular
                            and (lang, plural) not in INVARIANT_UNITS
                        ):
                            notes.append(
                                f"صيغة الجمع مثل المفرد (\"{plural}\") — الوحدة لم تُصرَّف"
                            )
                        # والفرنسية/الإسبانية تُصرّف المثنّى أيضاً والصيغة
                        # تختلف عن المفرد هناك؛ فنفحصها بالمقارنة نفسها.
                    if form == "two":
                        singular = catalogs[lang].get(unit_key, unit_key)
                        dual = catalogs[lang].get(UNITS[unit_key][1], "")
                        if (
                            dual == singular
                            and (lang, dual) not in INVARIANT_UNITS
                        ):
                            notes.append(
                                f"صيغة المثنّى مثل المفرد (\"{dual}\") — الوحدة لم تُصرَّف"
                            )

                mark = "[FAIL]" if notes else "[ OK ]"
                if notes:
                    problems += 1
                print(f"  {mark} {lang:2} {form:4} {unit_key:6} → \"{out}\"")
                for note in notes:
                    print(f"           ↳ {note}")
        print()

    print("-" * 70)
    for lang, catalog in catalogs.items():
        print(f"  {lang}: {len(catalog)} مفتاحاً")
    print("-" * 70)
    print(f"  المشاكل: {problems}")
    print("=" * 70)
    if problems:
        print("النتيجة: صياغة الوقت فيها عطل — انظر الأسطر المُعلَّمة.")
        return 1
    print("النتيجة: الصياغة سليمة في اللغات الأربع.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
