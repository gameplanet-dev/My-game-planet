"""استخراج **كل** النصوص العربية من كود حزمة اللعبة — بدقّة، لا بتخمين.

**لماذا ملف مستقلّ لا أمر واحد؟** لأن `python -c` في Git Bash تُشوّه التعبيرات
النمطية بالتهريب، فتنتج أعداداً متناقضة (مرة ٨٩، ومرة ٦). ومن يبنى على عدّ
خاطئ يبني ملف ترجمات ناقصاً — **وهو بالضبط الثقب الذي حُرِّم لأجله
`strings.json`**. فالدقّة هنا ليست ترفاً.

**والمشكلة الحقيقية:** النصوص في `game_panel.dart` **متعدّدة الأسطر** ومتشابكة
مع الإدراج للاستبدال، مثال:

    _announce(
      'أصيبت الحارسة، الضرر المتبقي '
      '${(data['guardianHealth'] as num?)?.toInt() ?? 0}',
    );

فلا بدّ من تجميع أجزاء السلسلة المتلاصقة ثم إعادة بناء النص كما يراه اللاعب،
واستبدال الإدراج بمَعلمة `{name}` — وهو اصطلاح المشروع نفسه (رأيناه في
`app_strings.dart`: `{name}`).

**والخرج:** ملف JSON وسيط نراجعه قبل الترجمة، فتصير كل ترجمة مبنيّة على جرد
موثَّق لا على انطباع.
"""

from __future__ import annotations

import json
import os
import re

PACKAGE = r"C:\Users\Oussa\OneDrive\المستندات\Dark Island"
FILES = [
    "flutter/game_panel.dart",
    "flutter/game_live_client.dart",
    "flutter/room_actions.dart",
]

ARABIC = re.compile(r"[\u0600-\u06FF]")


def strip_comments(source: str) -> str:
    """يُزيل التعليقات قبل الجرد.

    **لماذا؟** التعليقات العربية شرحٌ للقارئ لا نصٌّ للاعب. ولو جُردت لجاء في
    ملف الترجمة مفاتيح لا يطلبها كود أبداً — فيفشل فحص «لا مفتاح بلا نداء».
    """
    source = re.sub(r"/\*.*?\*/", "", source, flags=re.S)
    source = re.sub(r"//[^\n]*", "", source)
    return source


def string_literals(source: str) -> list[str]:
    """يستخرج السلاسل النصّية **باحترام تداخل الإدراج** — وهنا مكمن الدقّة.

    **الخطأ الذي وقعنا فيه أولاً، ولماذا يلزم شرحه:**
    بحثٌ ساذج عن `'...'` يفشل داخل إدراج Dart، لأن الاستدراج يحتوي **علامات
    اقتباس داخلية** لتسمية حقل:

        'المنطقة ${_regionArabic(data['region'] as String?)}، '
        '${(data['distance'] as num?)?.toInt() ?? 0} متر'

    فالبحث الساذج يرى `'region'` و`'distance'` حدوداً، فيقطع النصّ إلى شرائح
    بلا معنى — وقد أنتج فعلاً مفاتيح مشوّهة مثل:
        "] as String?)}، ${(data["

    **والعلاج:** نتتبّع حالة المسح يدوياً — هل نحن داخل سلسلة؟ وهل نحن داخل
    إدراج `${…}`؟ فنعرف أن علامة الاقتباس داخل الإدراج **ليست** نهاية سلسلة.
    ولاستخراج الإدراج نعدّ الأقواس المتشعّبة بدل البحث عن `}` أولى، لأن
    الإدراج قد يحوي أقواساً متداخلة:
        ${(data['x'] as num?)?.toInt() ?? 0}
    """
    literals: list[str] = []
    index = 0
    length = len(source)

    while index < length:
        if source[index] != "'":
            index += 1
            continue

        # ── بداية سلسلة: نجمع حتى علامة الاقتباس غير المُهرَّبة ──
        index += 1
        buffer: list[str] = []
        depth = 0                       # عمق الإدراج داخل السلسلة
        while index < length:
            char = source[index]

            if char == "\\" and index + 1 < length:
                buffer.append(source[index:index + 2])
                index += 2
                continue

            if char == "$" and index + 1 < length and source[index + 1] == "{":
                depth += 1
                buffer.append("${")
                index += 2
                continue

            if depth > 0:
                if char == "{":
                    depth += 1
                elif char == "}":
                    depth -= 1
                buffer.append(char)
                index += 1
                continue

            if char == "'":
                index += 1
                break

            buffer.append(char)
            index += 1

        literals.append("".join(buffer))

    return literals


def normalise(raw: str) -> str:
    """يحوّل نصّ Dart إلى نصّ اللاعب: يفكّ التهريب ويستبدل الإدراج بـ`{name}`."""
    text = raw.replace("\\'", "'").replace('\\"', '"')
    text = text.replace("\\n", " ").replace("\\t", " ")

    # ── استبدال الإدراج: نعدّ الأقواس المتشعّبة لا نبحث عن `}` أولى ──
    out: list[str] = []
    index = 0
    while index < len(text):
        if text[index] == "$" and index + 1 < len(text) and text[index + 1] == "{":
            depth = 0
            cursor = index + 1
            while cursor < len(text):
                if text[cursor] == "{":
                    depth += 1
                elif text[cursor] == "}":
                    depth -= 1
                    if depth == 0:
                        break
                cursor += 1
            out.append("{name}")
            index = cursor + 1
            continue
        if text[index] == "$":
            # `$ident` بلا أقواس
            cursor = index + 1
            while cursor < len(text) and (text[cursor].isalnum() or text[cursor] == "_"):
                cursor += 1
            out.append("{name}")
            index = cursor
            continue
        out.append(text[index])
        index += 1

    text = "".join(out)
    text = re.sub(r"\s+", " ", text).strip()
    # نُزيل أثر جمع سلاسل متلاصقة كان يفصلها فراغ مزدوج
    return text


def keyify(text: str) -> str:
    """مفتاح المعجم = النصّ العربي نفسه بلا إدراج.

    وهذا اصطلاح المشروع: رأينا في `strings_contract.mjs` أن «المفتاح هو
    **النصّ العربي نفسه**»، ومفتاح بلا حرف عربي لا يُطابق أي نداء `.text()`.
    ولاستقرار المفتاح نُثبّت المَعلمة على `{name}` لا على اسم المتغيّر.
    """
    return text.replace("{name}", "…").strip()


def main() -> int:
    print("=== جرد النصوص العربية في حزمة جزيرة الظلام ===")
    print()

    inventory: dict[str, dict[str, object]] = {}
    for relative in FILES:
        path = os.path.join(PACKAGE, relative)
        if not os.path.isfile(path):
            print(f"  ❌ مفقود: {relative}")
            continue
        raw_source = strip_comments(open(path, encoding="utf-8").read())
        pieces = string_literals(raw_source)
        file_keys: list[str] = []
        for piece in pieces:
            text = normalise(piece)
            if not text or not ARABIC.search(text):
                continue
            key = keyify(text)
            if key in inventory:
                inventory[key]["sources"].append(relative)  # type: ignore[union-attr]
                continue
            inventory[key] = {"arabic": text, "sources": [relative]}
            file_keys.append(key)
        print(f"  {relative:34} {len(file_keys):3} نصاً فريداً")

    print()
    print(f"  الإجمالي الفريد: {len(inventory)} نصاً")
    print()

    ordered = dict(sorted(inventory.items(), key=lambda item: item[0]))
    out = os.path.join(PACKAGE, "flutter", "_strings_inventory.json")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with open(out, "w", encoding="utf-8") as handle:
        json.dump(
            {k: {"arabic": v["arabic"]} for k, v in ordered.items()},
            handle, ensure_ascii=False, indent=2,
        )
    print(f"  كُتب الجرد: {out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
