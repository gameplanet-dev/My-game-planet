# -*- coding: utf-8 -*-
"""يُحوّل مسودّة ترجمات اللعبة إلى `flutter/strings.json` بالعقد الرسمي.

## العطل الذي يمنعه

مسودّة المترجم ومخزون النصوص يُكتبان في جولتين مختلفتين، فالمفتاح فيهما قد
يختلف شكلاً مع أنّ النصّ واحد:

  * المخزون يحفظ **معاينة** مقروءة في المفتاح (`المنطقة …`) والنصّ الكامل في
    حقل `arabic` (`المنطقة {name}`) — لأنّ وسم الاستيفاء يُستبدل عند الاستخراج.
  * المسودّة تحمل **النصّ الكامل** مفتاحاً، لأنّه هو ما يُطابق نداء `.text(`.

فمقارنة المفتاح بالمفتاح تُنتج ١٩ «ناقصاً» و٢٠ «زائداً» وهي في الحقيقة واحدة.
والمطابقة الصحيحة بـ**النصّ الكامل** (`arabic`).

## ما يفحصه قبل أن يكتب

١. لا مفتاح في المخزون بلا ترجمة، ولا ترجمة بلا مفتاح (بالمطابقة على `arabic`).
٢. لا قيمة فارغة أو مسافات فقط.
٣. كل مفتاح يحمل حرفاً عربياً (شرط العقد: مفتاح إنجليزي لا يُطابق أي نداء).
٤. اللغات الثلاث en/fr/es موجودة لكل مفتاح، ولا لغة رابعة.
٥. **وسوم الاستيفاء `{name}` متطابقة عدَداً بين العربية وكل ترجمة** — وهذا هو
   الفحص الحقيقي: وسم ناقص في الفرنسية يعني `NameError` وقت العرض.

## ولا يكتب شيئاً إن فشل فحص

الكتابة بعد فشل = ملفّ ناقص يبدو سليماً، ويُكتشف من لاعب لا من حارس.
"""
import json
import os
import re
import sys

sys.stdout.reconfigure(encoding="utf-8")

PACKAGE = r"C:\Users\Oussa\OneDrive\المستندات\Dark Island"
INVENTORY = os.path.join(PACKAGE, "flutter", "_strings_inventory.json")
DRAFT = os.path.join(PACKAGE, "flutter", "_translations_draft.json")
TARGET = os.path.join(PACKAGE, "flutter", "strings.json")
LANGUAGES = ("en", "fr", "es")
PLACEHOLDER = re.compile(r"\{([A-Za-z_][A-Za-z0-9_]*)\}")

# المستخرِج يعرف موضع الوسم لا معناه، فيسمّيها كلها `name`. والمعاجم في
# المشروع تسمّيها بمعناها (`score` · `round` · `seconds`). فالمطابقة تحتاج
# قنطرة: المفتاح في المخزون بـ`{name}` مكرّراً، وفي المسودّة بأسماء مختلفة.
GENERIC = "{name}"

# عدد الوسوم هو المفتاح: نصّ فيه وسمان لا يُطابق نصاً فيه ثلاثة.
_SIGNATURE = re.compile(r"\{([A-Za-z_][A-Za-z0-9_]*)\}")


def load(path):
    with open(path, encoding="utf-8") as handle:
        return json.load(handle)


def placeholders(text):
    """أسماء الوسوم مرتّبة."""
    return sorted(PLACEHOLDER.findall(text))


def shape(text):
    """بصمة الوسوم: أسماؤها لا تُقارن، وعددها يُقارن.

    فالمخزون يقول `{name}، {name} متر` والمسودّة تقول `{region}، {distance} متر`
    — وهما النصّ نفسه بوسمين. ومقارنة الأسماء الحرفية تُنتج «ناقص» كاذباً.
    """
    return len(_SIGNATURE.findall(text))


def main():
    inventory = load(INVENTORY)
    draft = load(DRAFT)

    # مفتاح المطابقة = النصّ الكامل، لا المعاينة المحفوظة في المخزون.
    expected = {record["arabic"].strip(): key for key, record in inventory.items()}
    translations = {k: v for k, v in draft.items() if not k.startswith("_")}

    problems = []

    # المطابقة على **بصمة الوسوم** لا على أسمائها، لأن المخزون يسمّيها كلها
    # `name` والمسودّة تسمّيها بمعناها. والخريطة: نصّ المخزون ← مفتاح المسودّة.
    by_shape = {}
    for full in expected:
        by_shape.setdefault(shape(full), []).append(full)

    paired = {}
    for full in expected:
        if full in translations:
            paired[full] = full
            continue
        # نصّ مصدره بلا وسم: لا مطابقة أخرى ممكنة.
        if shape(full) == 0:
            problems.append(f"نصّ في المخزون بلا ترجمة: «{full}»")
            continue
        # النصّ بوسوم: نبحث في المسودّة عن نصّ بنفس البنية.
        # البنية = ما حول الوسوم (البادئة والفواصل واللاحقة) لأن الأسماء
        # في المسودّة وحدها هي ما اختلف.
        skeleton = PLACEHOLDER.sub("\x00", full)
        candidates = [
            key
            for key in translations
            if PLACEHOLDER.sub("\x00", key) == skeleton
        ]
        if len(candidates) == 1:
            paired[full] = candidates[0]
            continue
        if len(candidates) > 1:
            problems.append(f"نصّ المخزون «{full}» يطابق أكثر من مفتاح: {candidates}")
            continue
        # لم نجد بنية مطابقة: نُبلّغ بالوسوم لا بالاسم، ليعرف المترجم السبب.
        problems.append(
            f"نصّ في المخزون بلا ترجمة: «{full}» "
            f"(وسومه {shape(full)}، ولم أجد نصاً بهذه البنية في المسودّة)"
        )

    used = set(paired.values())
    for key in translations:
        if key not in used:
            problems.append(f"ترجمة بلا نصّ في المخزون: «{key}»")


    # لا نكتب ملفاً ناقصاً إن كانت المجموعتان مختلفتين.
    if problems:
        print(f"✘ {len(problems)} فارقاً بين المخزون والمسودّة — لم أكتب شيئاً.")
        for item in problems[:25]:
            print("   •", item)
        return 1

    final = {}
    for full, draft_key in paired.items():
        entry = translations[draft_key]
        if not ARABIC_OK(full):
            problems.append(f"مفتاح بلا حرف عربي: «{full}»")
            continue
        unknown = [k for k in entry if k not in LANGUAGES]
        if unknown:
            problems.append(f"«{full}»: لغات غير معروفة {unknown}")
        row = {}
        ar_names = placeholders(full)
        for language in LANGUAGES:
            value = entry.get(language)
            if not isinstance(value, str) or value.strip() == "":
                problems.append(f"«{full}»: الترجمة {language} ناقصة أو فارغة")
                continue
            # المقارنة على **العدد** لا الأسماء: الأسماء في المسودّة معناها
            # محفوظ، والمخزون يسمّيها كلها `name` فلا تُقارن.
            if shape(value) != shape(full):
                problems.append(
                    f"«{full}»: عدد وسوم {language} لا يطابق العربية "
                    f"(العربية {shape(full)} · {language} {shape(value)})"
                )
                continue
            row[language] = value.strip()
        if len(row) == len(LANGUAGES):
            final[draft_key] = row

    if problems:
        print(f"✘ {len(problems)} عطلاً في المسودّة — لم أكتب شيئاً.")
        for item in problems[:40]:
            print("   •", item)
        return 1

    if len(final) != len(expected):
        print(f"✘ كتبتُ {len(final)} والمتوقّع {len(expected)} — لم أكتب شيئاً.")
        return 1

    with open(TARGET, "w", encoding="utf-8", newline="\n") as handle:
        json.dump(final, handle, ensure_ascii=False, indent=2, sort_keys=True)
        handle.write("\n")

    interpolated = sum(1 for k in final if placeholders(k))
    print(f"✔ كُتب {TARGET}")
    print(f"  {len(final)} مفتاحاً · {len(final) * 3} ترجمة · {interpolated} بنصّ استيفاء")
    return 0


def ARABIC_OK(text):
    return bool(re.search(r"[\u0600-\u06FF]", text))


if __name__ == "__main__":
    sys.exit(main())
