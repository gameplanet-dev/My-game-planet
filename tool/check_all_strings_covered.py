#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""فحص شامل: **كل نصّ عربي يُمرَّر إلى المعجم من الكود، أله ترجمة في اللغات الثلاث؟**

## لماذا هذا الملفّ لا `tool/audit_translations.py`؟

`audit_translations.py` يقارن **المعجم بنفسه** (خريطة إنجليزية مقابل خريطة
فرنسية). وهو فحص نافع لكنه **أعمى عن عطل بعينه**: نصّ يُنادى من الكود ولا
وجود له في أيّ خريطة. فمثل هذا النصّ:

  * لا يظهر في «ناقص» لأن الفحص يقارن خرائط بعضها ببعض، والنصّ غائب عن
    الثلاث معاً فلا يفترقان؛
  * ولا يسقطه اختبار `localization_layout_contract_test.dart` لنفس السبب:
    مصدر مفاتيحه هو `AppStrings.catalog` نفسه (انظر `arabicKeys()`)، فالمفتاح
    الغائب عن المعجم **لا يدخل الاختبار أصلاً**.

⇒ **فالمفتاح الغائب عن المعجم غائب عن كل حارس.** وهو أخطر من المترجم ناقصاً:
المنسوخ يقع إلى العربية فيسمعه المستخدم الأجنبي بلغته إن كانت عربية أصلاً
لديه، أما المفقود فيسقط أيضاً — لكن **بلا أن يعلم أحد أنه مقصود أم سهو**.

## وطريقة الاستخراج (وما يجب أن تحترز منه)

  * يُستخرج النصّ من **الكود الحقيقي** (`lib/**/*.dart`) لا من المعجم.
  * **تُنزع التعليقات أولاً** — نفس درس هذا المستودع في الحراس المعاكسة:
    نصّ عربي في تعليق ليس نداءً، ولو بقي لدخل آلاف النصوص الكاذبة. ويُنزع
    على النصّ كلّه لا سطراً سطراً (سطر يبدأ بشيفرة ثم تعليق يمرّ خطأً).
  * ويُتجاهل ما ليس نصّ واجهة: مفاتيح المعجم العربية (تمرّ إلى `text()`
    وهي **مفاتيح** لا واجهة) — تُعرَف بأنها موجودة في إحدى الخرائط.
  * ويُفصل **مفتاح الفعل** عن **النصّ المعروض**: قيمة من سطرين متجاورين
    (`'أ' 'ب'`) تُجمع كما يفعل Dart.

## الاستخدام

    python tool/check_all_strings_covered.py

ويُرجع رمز خروج 1 عند وجود نصّ بلا ترجمة — ليصلح للتحزيز في CI.
"""
import io
import os
import re
import sys
from collections import defaultdict

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LIB = os.path.join(ROOT, 'lib')
STRINGS = os.path.join(LIB, 'src', 'core', 'l10n', 'strings')
ARABIC = re.compile(r'[\u0600-\u06FF]')
PLACEHOLDER = re.compile(r'\{(\w+)\}')


def read(path):
    """يقرأ UTF-8 **مع إزالة BOM**، ويرفع استثناءً صريحاً عند التلف.

    **ولماذا `utf-8-sig` لا `utf-8`؟** لأن ملفاً واحداً فيه BOM
    (`strings/phone_audio.dart`) كان يُفقد الخريطة الأولى فيه كاملةً: القارئ
    يحتفظ بالبايت `EF BB BF` في أوّل السطر، فيفشل النمط `^const …` المُرسى
    على بداية السطر، فلا تدخل `englishPhoneAudio` المعجم. والنتيجة كانت
    قياساً كاذباً بالضبط: 9 مفاتيح أقلّ في `en` (1767 بدل 1776)، وتنبيه
    «خريطة منشورة وغير موجودة»، و8 نصوص إنجليزية سليمة تُبلَّغ بلا ترجمة.
    والضرر الحقيقي أنّ من يرى البلاغ الكاذب يتعلّم تجاهل الأداة كلها.
    """
    with io.open(path, encoding='utf-8-sig') as handle:
        return handle.read().replace('\r\n', '\n')


# بصمات تلف الترميز: العربية مكتوبة UTF-8 ثم قُرئت بترميز آخر ثم أُعيد كتابتها.
# والناتج نصٌّ **صحيح البنية** (لا U+FFFD ولا بايت معطوب) لكنه كلام مشوّه —
# فيمرّ من كل فحص لغوي ويظهر هنا كـ«نصّ بلا ترجمة». ولمنع قراءة ٢٤١ بلاغاً
# كاذباً، يُكشف الملف المتضرّر ويُستثنى من العدّ **ويُبلَّغ عنه وحده**.
MOJIBAKE_MARKERS = ('طھ', 'ط§ظ„', 'ط§ظ', 'ط¹ظ', 'ط؛ظ', 'ط¨ط§ظ„')


def corruption_of(path):
    """عدد الأسطر المتضرّرة، أو 0 إن كان الملف سليماً."""
    source = read(path)
    return sum(
        1
        for line in source.split('\n')
        if any(marker in line for marker in MOJIBAKE_MARKERS)
    )


def scan_corruption():
    """يمشي على `lib/` ويُعيد الملفات المتضرّرة: مسار -> أسطر."""
    damaged = {}
    for root, _dirs, files in os.walk(LIB):
        for name in sorted(files):
            if not name.endswith('.dart'):
                continue
            path = os.path.join(root, name)
            count = corruption_of(path)
            if count:
                damaged[os.path.relpath(path, ROOT)] = count
    return damaged


def extract_code_strings(skip_paths=()):
    """كل نصّ عربي يُمرَّر إلى دالّة معجم في `lib/` — مع موضعه."""
    found = []
    for root, _dirs, files in os.walk(LIB):
        for name in sorted(files):
            if not name.endswith('.dart'):
                continue
            path = os.path.join(root, name)
            rel = os.path.relpath(path, ROOT)
            if os.path.dirname(path) == STRINGS:
                # خرائط المعجم نفسها: مفاتيحها ليست نداءات.
                continue
            if rel in skip_paths:
                continue
            original = read(path)
            source = strip_comments(original)
            for match in re.finditer(
                r'(?:\btext|errorText|_announceKey|announce)\s*\(\s*', source
            ):
                text, _index, quotes = read_dart_string(source, match.end())
                if quotes == 0 or not text.strip():
                    continue
                if not ARABIC.search(text):
                    continue
                line = source.count('\n', 0, match.start()) + 1
                found.append((rel, line, text))
    return found


def strip_comments(source):
    """ينزع تعليقات Dart **على النصّ كلّه** لا سطراً سطراً.

    نزع «كل سطر يبدأ بـ//» لا يكفي: `const x = 1; // 'هدف'` يبدأ بشيفرة
    فيمرّ، وهو بالضبط شكل توثيق العلّة المُصلَحة. فالترتيب مقصود:
    كتلة أولاً ثم سطري، وإلا نُزع داخل نصّ ما يوهم بأنه تعليق.
    """
    source = re.sub(r'/\*[\s\S]*?\*/', '', source)
    source = re.sub(r'//[^\n]*', '', source)
    return source


def parse_dictionaries():
    """كل خرائط `strings/` — اسم الخريطة -> {مفتاح: قيمة}."""
    maps = {}
    for name in sorted(os.listdir(STRINGS)):
        if not name.endswith('.dart'):
            continue
        source = read(os.path.join(STRINGS, name))
        for match in re.finditer(
            r'^const\s+([A-Za-z_]\w*)\s*=\s*\{', source, re.M
        ):
            maps[match.group(1)] = parse_map_body(
                source, source.index('{', match.start())
            )
    return maps


def read_dart_string(source, index):
    """يقرأ نصّاً Dart بدءاً من الفاصلة، ويجمع المقاطع المتجاورة (`'أ' 'ب'`)."""
    parts = []
    quotes = 0
    while index < len(source):
        char = source[index]
        if char in ' \t\n\r':
            index += 1
            continue
        if char not in "'\"":
            break
        quote = char
        index += 1
        buffer = []
        while index < len(source):
            char = source[index]
            if char == '\\':
                buffer.append(source[index:index + 2])
                index += 2
                continue
            if char == quote:
                index += 1
                break
            if char == '\n':
                return ''.join(parts), index, 0
            buffer.append(char)
            index += 1
        parts.append(unescape(''.join(buffer)))
        quotes += 1
    return ''.join(parts), index, quotes


def unescape(text):
    return (
        text.replace(r'\n', '\n')
        .replace(r'\t', '\t')
        .replace(r"\'", "'")
        .replace(r'\"', '"')
        .replace(r'\\', '\\')
    )


def parse_map_body(source, start):
    """يقرأ جسم خريطة Dart: مفتاح -> قيمة، بموازنة الأقواس.

    وموازنة الأقواس لا تعبير نمطي كسول (كتعبير يقف عند أول سطر ينتهي ب`}`)
    يقف عند **قائمة المعاملات** أو عند أول `}` داخل نصّ، فيُنتج خريطة فارغة —
    وهي «نجاح» كاذب (درس مستخلص في هذا المستودع).
    """
    entries = {}
    index = start + 1
    depth = 1
    while index < len(source) and depth > 0:
        char = source[index]
        if char == '{':
            depth += 1
            index += 1
            continue
        if char == '}':
            depth -= 1
            index += 1
            continue
        if char in "'\"":
            key, index, quotes = read_dart_string(source, index)
            if quotes == 0:
                continue
            probe = index
            while probe < len(source) and source[probe] in ' \t\n\r':
                probe += 1
            if probe < len(source) and source[probe] == ':':
                value, index, _ = read_dart_string(source, probe + 1)
                if value:
                    entries[key] = value
            continue
        index += 1
    return entries


def published_maps():
    """أسماء الخرائط المُنشَرة لكل لغة، **مقروءة من `app_strings.dart`**.

    **ولماذا لا يُستنتج اسم اللغة من بادئة اسم الخريطة؟** لأن الاستنتاج
    يُخطئ في اللغات التي لا تبدأ بادئتها: `spanish` تبدأ بـ`sp` لا `es`،
    فأسقطها استنتاج البادئة **ووجدتُ «صفر مفاتيح» في الإسبانية** — وهي
    نتيجة كاذبة تُخفي كل مفاتيح الإسبانية خلف «غير مفحوصة». وهذا أول درس
    في هذا الملفّ: **مصدر الحقيقة هو ترتيب النشر في التطبيق نفسه**، لا
    تخمين من الأسماء. فالخريطة غير المُنشَرة **ميتة** ولو كانت كاملة.
    """
    source = read(os.path.join(LIB, 'src', 'core', 'l10n', 'app_strings.dart'))
    body = source[source.index('_catalog = {'):]
    published = {}
    for match in re.finditer(r"'(\w\w)':\s*\{(.*?)\n    \}", body, re.S):
        code = match.group(1)
        names = re.findall(r'\.\.\.(\w+)', match.group(2))
        published[code] = names
    return published


def main():
    maps = parse_dictionaries()
    if not maps:
        print('✗ لم تُقرأ أي خريطة من strings/ — الاستخراج معطّل، والنتيجة باطلة')
        return 1

    published = published_maps()
    if len(published) < 3:
        print(f'✗ لم تُقرأ قائمة النشر من app_strings.dart: {sorted(published)}')
        return 1

    merged = {}
    orphan_maps = set(maps)
    for code, names in published.items():
        bucket = {}
        for name in names:
            if name in maps:
                bucket.update(maps[name])
                orphan_maps.discard(name)
            else:
                print(f'  ⚠ الخريطة «{name}» مُنشَرة في {code} وغير موجودة في strings/')
        merged[code] = bucket

    print('─' * 66)
    print('  فحص شامل: هل كل نصّ في الكود له ترجمة؟')
    print('─' * 66)
    for code in sorted(merged):
        print(f'  {code}: {len(merged[code])} مفتاحاً منشوراً')
    if orphan_maps:
        # **والخرائط العربية ليست «ميتة».** أسماء تنتهي بـ`ArKeys`/`KeysAr`
        # تُعلن **مفاتيح المصدر** لتجميعها وفحصها، ولا تُنشَر ترجمةً لأنها
        # عربية أصلاً. فعدّها «غير منشورة» بلاغ كاذب — والفرق بينها وبين
        # خريطة مترجمة منسيّة هو ما يجب أن يُبلَّغ، لا مجرّد «ليست في القائمة».
        arabic_key_lists = sorted(n for n in orphan_maps if n.endswith(('ArKeys', 'KeysAr')))
        truly_orphan = sorted(orphan_maps - set(arabic_key_lists))
        if arabic_key_lists:
            print(f'  · قوائم مفاتيح عربية (لا تُنشَر ترجمةً، وهذا صواب): {arabic_key_lists}')
        if truly_orphan:
            print(f'  ✗ خرائط مترجمة غير منشورة (ميتة — مفاتيحها تسقط إلى العربية!): {truly_orphan}')
    print()

    damaged = scan_corruption()
    print('─' * 66)
    print('  الفحص ٠: تلف الترميز في ملفات المصدر')
    print('─' * 66)
    if damaged:
        total = sum(damaged.values())
        print(f'✗ {len(damaged)} ملفاً فيها {total} سطراً عربيّاً مشوّهاً')
        print('  (تُستثنى من الفحوص أدناه، وإلا ظهر تلفها «ترجمة ناقصة» كاذبة)')
        for path, count in sorted(damaged.items(), key=lambda kv: -kv[1]):
            print(f'      {count:>4} سطراً  {path}')
        print('  للإصلاح: النصّ السليم في آخر التزام — git show HEAD:<الملف>')
    else:
        print('✓ لا تلف ترميز في lib/')
    print()

    used = extract_code_strings(skip_paths=set(damaged))
    print(f'  نصوص عربية مُرَّرَت إلى المعجم من الكود: {len(used)}')
    unique = {}
    for path, line, text in used:
        unique.setdefault(text, []).append(f'{path}:{line}')
    print(f'  منها فريدة: {len(unique)}\n')

    # ═══ الفحص ١: نصّ بلا ترجمة في لغة ═══
    missing = defaultdict(list)
    for text, sites in sorted(unique.items()):
        for code in ('en', 'fr', 'es'):
            if text not in merged[code]:
                missing[code].append((text, sites))

    if not missing:
        print('✓ كل نصّ ناداه الكود موجود في اللغات الثلاث')
    else:
        for code in ('en', 'fr', 'es'):
            rows = missing[code]
            if not rows:
                print(f'✓ {code}: لا ناقص')
                continue
            print(f'✗ {code}: {len(rows)} نصّاً بلا ترجمة')
            for text, sites in rows[:40]:
                preview = text if len(text) <= 58 else text[:55] + '…'
                print(f'      «{preview}»')
                print(f'        {sites[0]}')
            if len(rows) > 40:
                print(f'      … و{len(rows) - 40} أخرى')
            print()

    # ═══ الفحص ٢: ترجمة موجودة لكن قيمتها عربية (تسقط إلى المصدر) ═══
    print('─' * 66)
    print('  الفحص ٢: قيمة عربية داخل قاموس غير عربي (ترجمة وهمية)')
    print('─' * 66)
    fake = 0
    for code in ('en', 'fr', 'es'):
        bad = [
            (key, value)
            for key, value in merged[code].items()
            if ARABIC.search(value)
        ]
        if bad:
            fake += len(bad)
            print(f'✗ {code}: {len(bad)} قيمة عربية')
            for key, value in bad[:20]:
                print(f'      «{key[:40]}» => «{value[:40]}»')
        else:
            print(f'✓ {code}: لا قيمة عربية')
    print()

    # ═══ الفحص ٣: البدائل {name} محفوظة ═══
    print('─' * 66)
    print('  الفحص ٣: البدائل {name} محفوظة في الترجمة')
    print('─' * 66)
    placeholder_gaps = 0
    for text, sites in sorted(unique.items()):
        wanted = set(PLACEHOLDER.findall(text))
        if not wanted:
            continue
        for code in ('en', 'fr', 'es'):
            value = merged[code].get(text)
            if value is None:
                continue
            got = set(PLACEHOLDER.findall(value))
            if not wanted.issubset(got):
                placeholder_gaps += 1
                print(f'✗ {code}: «{text[:44]}» فقدت {sorted(wanted - got)}')
                print(f'      {sites[0]}')
    if placeholder_gaps == 0:
        print('✓ كل البدائل محفوظة')
    print()

    print('─' * 66)
    total_missing = sum(len(v) for v in missing.values())
    if total_missing == 0 and fake == 0 and placeholder_gaps == 0:
        print('  النتيجة: المشروع كامل الترجمة في اللغات الثلاث ✓')
        return 0
    print(
        f'  النتيجة: ناقص {total_missing} · وهمي {fake} · '
        f'بدائل ناقصة {placeholder_gaps}'
    )
    return 1


if __name__ == '__main__':
    sys.exit(main())
