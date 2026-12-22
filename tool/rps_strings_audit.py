#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""يكشف النصوص العربية في **مباراة حجر ورقة مقص** التي لا تمرّ بـ`AppStrings.text`.

## الثغرة التي جاء هذا الحارس ليسدّها

`audit_missing_keys.py` يسأل سؤالاً واحداً: «هل لهذا النص **المترجَم** ترجمة؟»
وهو سؤال صحيح لكنه **لا يسأل**: «هل يمرّ هذا النص بالترجمة أصلاً؟»

ونمطه `CALL_RE` لا يلتقط إلا ما هو **داخل** نداء `.text(`. فالنصّ العربي
المكتوب مباشرةً في الواجهة:

    _status = 'في انتظار بدء المباراة...';

**غير مرئي له إطلاقاً** — لا لأنه سليم، بل لأن الأداة لا تنظر إليه. وهكذا
مرّت ٦٢ نصّاً عربياً في هذه اللعبة وحدها: اللاعب الأجنبي يفتح المباراة فيقرأ
ويسمع العربية، والحرّاس الثلاثة كلهم خضراء.

فالحارسان متعاونان لا مكرّران:

| الحارس | السؤال |
|---|---|
| `audit_missing_keys.py` | نصّ **مترجَم** هل له ترجمة في اللغات الثلاث؟ |
| `rps_strings_audit.py` (هذا) | نصّ **معروض** هل يمرّ بالترجمة أصلاً؟ |

## القراءة بالتقطيع لا بالنمط

النمط الساذج `'([^']*)'` **يخرج عن التزامن** على القوالب المتداخلة:

    message = '${AppStrings.of(context).text('أطول سلسلة')} $streak، ';

فيقرأها ثلاث سلاسل وهمية، إحداها تبدأ عند علامة إغلاق السلسلة الداخلية —
أي **داخل** مدى `.text(` — فيُظنّها مترجمة، ويمرّ الفاصل العربي `،` المكتوب
خارج الترجمة بلا عقاب. وهذا ليس احتمالاً نظرياً: بهذه الطريقة بالضبط كُشف
أربعة فواصل عربية ثابتة كانت تظهر للاعب الإنجليزي.

فالقراءة هنا **تقطيعٌ حقيقي**: يقرأ السلسلة، ويتجاوز `${...}` المتوازنة
و`$identifier`، ويستبدل كل استيفاء بمحرف محايد حتى لا يُحسب عربيّ
مترجَم داخل الاستيفاء نصّاً غير مترجم. ثم **يدمج المتجاور**: Dart تدمج
`'أ' 'ب'` في `'أب'`، فحسابها منفصلة يُبلّغ عن نصّ سليم.

## والعربية داخل الاستيفاء تُقرأ أيضاً

كان التجاوز يبتلع الاستيفاء كتلةً واحدة، فسقط نمطٌ كامل:

    '${isTeam ? 'نصّ عربي حر' : 'نصّ آخر'}'

عربيةُ هذين النصّين لا وجود لها في أي موضع آخر: السلسلة الخارجية قناعها
`\\x00` بلا حرف عربي، والداخلية لا تُرى ⇒ **يُشحن النصّ عربيةً لكل اللغات
وحارسٌ أخضر**. وهذا بعينه العطل الذي جاء الحارس ليسدّه، عاد من باب آخر.

فالحارس الآن **يُصدر السلاسل المتداخلة** ويجعلها وحدات مستقلة تُفحص
بمداها هي. وكُشف ذلك **بطفرة لا بقراءة**: مسبار يحمل هذا النمط مرّ بسلام
قبل الإصلاح، ويُفشل الحارس بعده — مع بقاء النصّ الصحيح (عربي داخل `.text`
داخل استيفاء) مارّاً بلا عقاب.

## الاستثناء المسمّى

نصّ عربي يُخزَّن **مفتاحاً** ويُترجم في موضع العرض (لأن الكاتب بلا
`BuildContext`) ليس عطلاً. يُوسَم صراحةً فوقه:

    // i18n-key: يُحلّ في موضع العرض

## النطاق: لماذا هذه اللعبة وحدها

الفحص على `lib/` كله يعطي ٤٦٨ نصّاً في ٦١ ملفاً، أغلبها **مشروع**: رسائل
استثناءات، وبذور بيانات، وأسماء تخزين. وحارس يصرخ ٤٦٨ مرة على ٤٦٨ حالة
سليمة يفقد مصداقيته فيُهمَل — وهو أسوأ من غيابه. فالنطاق هنا اللعبة التي
شكا المستخدم منها، ويُوسَّع بضمّ مسار إلى `TARGETS` بعد فحص نتائجه.

الاستخدام: python3 tool/rps_strings_audit.py
"""
import io
import os
import re
import sys

if hasattr(sys.stdout, 'reconfigure'):
    sys.stdout.reconfigure(encoding='utf-8')

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

TARGETS = (
    'lib/src/features/games/imported/rock-paper-scissors',
)

ARABIC = re.compile(r'[\u0600-\u06FF]')

# نداءات الترجمة المعروفة في المشروع.
CALL_RE = re.compile(
    r'(?:\.(?:text|errorText)|AppStrings\.of\([^)]*\)\.text)\s*\(')

MARKER = 'i18n-key:'

# كم سطر تعليق نبحث فيه قبل السلسلة عن الوسم. الوسم يُكتب عادةً في كتلة
# تعليق فوق السطر لا على السطر نفسه، فالبحث في سطر السلسلة وحده يجعله
# صامتاً بلا أثر — وهو أسوأ من غيابه لأن كاتبه يظنّ أنه نجح.
MARKER_LOOKBACK = 4

# محرف محايد يحلّ محلّ كل استيفاء `$x` أو `${...}` عند فحص العربية.
HOLE = '\x00'


def read(path):
    with io.open(path, encoding='utf-8') as handle:
        return handle.read().replace('\r\n', '\n')


def _read_string(source, start, out):
    """يقرأ سلسلة ابتداءً من علامتها، ويعيد موضع ما بعد الإغلاق.

    ويُصدر السلسلة **وكل سلسلة متداخلة في استيفاءاتها** إلى `out`. والسبب
    أن العربية في:

        '${isTeam ? 'نصّ عربي حر' : 'نصّ آخر'}'

    لا وجود لها في أي موضع آخر من الملف: السلسلة الخارجية قناعها `\\x00`
    بلا عربية، والداخلية لا تُرى إن تجاوزنا الاستيفاء كتلةً واحدة. فتسقط
    من الفحص **وتُشحن عربيةً لكل اللغات بلا أن يشكو حارس** — وهو بعينه
    العطل الذي جاء هذا الحارس ليسدّه.
    """
    quote = source[start]
    index = start + 1
    length = len(source)
    buffer = []
    while index < length:
        char = source[index]
        if char == '\\':
            buffer.append(source[index:index + 2])
            index += 2
            continue
        if char == quote:
            break
        if char == '$' and index + 1 < length:
            following = source[index + 1]
            if following == '{':
                buffer.append(HOLE)
                index = _read_interpolation(source, index + 2, out)
                continue
            if following.isalnum() or following == '_':
                buffer.append(HOLE)
                index += 2
                while index < length and (
                        source[index].isalnum() or source[index] == '_'):
                    index += 1
                continue
        buffer.append(char)
        index += 1
    out.append((start, index + 1, ''.join(buffer)))
    return index + 1


def _read_interpolation(source, index, out):
    """يتجاوز `${...}` متوازنة، ويجمع ما فيها من سلاسل. يعيد ما بعد `}`."""
    depth = 1
    length = len(source)
    while index < length:
        char = source[index]
        if char == '{':
            depth += 1
        elif char == '}':
            depth -= 1
            if depth == 0:
                return index + 1
        elif char in ("'", '"'):
            index = _read_string(source, index, out)
            continue
        index += 1
    return index


def scan_strings(source):
    """كل السلاسل النصّية في الملف — **بما فيها المتداخلة** — مع قناع بلا استيفاء.

    يعيد قائمة `(start, end, masked)` مرتّبةً بموضع البداية:
      • `start`/`end` — مدى السلسلة في المصدر.
      • `masked` — المحتوى وقد حُلّ كل `$x` و`${...}` فيه بـ`HOLE`.
        ولهذا القناع سببان، وكلاهما عطل حقيقي:
          ١. ألّا يُحسب عربيّ **مترجَم** داخل استيفاء نصّاً غير مترجم.
          ٢. ألّا يخرج الالتقاط عن التزامن عند علامة إغلاق سلسلة داخلية.

    والقائمة **تشمل** السلاسل المتداخلة في الاستيفاءات، فهي التي تحمل
    العربية في `'${c ? 'أ' : 'ب'}'` — وإسقاطها يُعمي الحارس عن نصّ معروض.
    """
    out = []
    index = 0
    length = len(source)
    while index < length:
        char = source[index]
        if char == '/' and index + 1 < length:
            following = source[index + 1]
            if following == '/':
                newline = source.find('\n', index)
                index = length if newline < 0 else newline + 1
                continue
            if following == '*':
                closing = source.find('*/', index + 2)
                index = length if closing < 0 else closing + 2
                continue
        if char in ("'", '"'):
            index = _read_string(source, index, out)
            continue
        index += 1
    out.sort(key=lambda span: span[0])
    return out


def merge_adjacent(source, spans):
    """يدمج السلاسل المتجاورة كما تفعل Dart: `'أ' 'ب'` = `'أب'`.

    الشرط أن تكون الفجوة **فراغاً محضاً** — فوجود فاصلة أو معامل أو تعليق
    يعني أن السلاسل منفصلة، ودمجها يُنشئ نصّاً لا وجود له.

    و**المتداخل لا يُدمج**: سلسلة داخل استيفاء سلسلة أخرى تبقى وحدة
    مستقلة، لأن دمجها يجعلها جزءاً من نصّ لا وجود له في الملف — فيُبلَّغ
    عن سطر لا معنى له بدل السطر الحقيقي.
    """
    merged = []
    for start, end, masked in sorted(spans, key=lambda span: span[0]):
        if merged and start < merged[-1][1]:
            merged.append([start, end, masked])
            continue
        if merged and source[merged[-1][1]:start].strip() == '':
            merged[-1] = [merged[-1][0], end, merged[-1][2] + masked]
            continue
        merged.append([start, end, masked])
    return merged


def call_ranges(source, spans):
    """مدى كل نداء `.text(` — بمطابقة الأقواس، مع القفز فوق السلاسل."""
    out = []
    for match in CALL_RE.finditer(source):
        index = match.end() - 1
        depth = 0
        while index < len(source):
            for span in spans:
                if span[0] == index:
                    index = span[1]
                    break
            if index >= len(source):
                break
            char = source[index]
            if char == '(':
                depth += 1
            elif char == ')':
                depth -= 1
                if depth == 0:
                    break
            index += 1
        out.append((match.start(), index))
    return out


def line_offsets(source):
    offsets = [0]
    for position, char in enumerate(source):
        if char == '\n':
            offsets.append(position + 1)
    return offsets


def line_of(offsets, position):
    low, high = 0, len(offsets) - 1
    while low < high:
        middle = (low + high + 1) // 2
        if offsets[middle] <= position:
            low = middle
        else:
            high = middle - 1
    return low


def marker_above(lines, number):
    """هل يحمل سطر السلسلة أو تعليق فوقه الوسم `i18n-key:`؟

    نتوقّف عند أول سطر لا يبدأ بتعليق: الوسم يخصّ السلسلة التي تليه مباشرةً،
    ولو امتدّ البحث إلى ما فوق كتلة التعليق لصار كل سطر في ملف يسبقه تعليق
    «موسوماً» — فيُفرغ الحارس من معناه.
    """
    for offset in range(0, MARKER_LOOKBACK):
        index = number - offset
        if index < 0:
            break
        stripped = lines[index].strip()
        if MARKER in stripped:
            return True
        if offset > 0 and not (stripped.startswith('//') or stripped.startswith('///')):
            break
    return False


def in_ranges(position, ranges):
    return any(start <= position <= end for start, end in ranges)


def display(masked):
    """يُظهر مواضع الاستيفاء في التقرير.

    `HOLE` محرف تحكّم لا يُرى، فطبعه كما هو يُنتج سطراً يبدو فارغاً
    («  ،  ») فلا يعرف القارئ أين كان المتغيّر ولا لماذا وُسم النصّ.
    """
    return masked.replace(HOLE, '⟨…⟩')


def main():
    offenders = []
    allowed = []
    scanned = 0

    for target in TARGETS:
        base = os.path.join(ROOT, target)
        for folder, _, files in os.walk(base):
            for name in sorted(files):
                if not name.endswith('.dart'):
                    continue
                path = os.path.join(folder, name)
                scanned += 1
                source = read(path)
                spans = merge_adjacent(source, scan_strings(source))
                ranges = call_ranges(source, scan_strings(source))
                offsets = line_offsets(source)
                lines = source.split('\n')
                rel = os.path.relpath(path, ROOT)

                for start, _end, masked in spans:
                    if not ARABIC.search(masked):
                        continue
                    if in_ranges(start, ranges):
                        continue
                    number = line_of(offsets, start)
                    raw = lines[number].strip()
                    if raw.startswith('//') or raw.startswith('///'):
                        continue
                    if marker_above(lines, number):
                        allowed.append((rel, number + 1, masked))
                        continue
                    offenders.append((rel, number + 1, masked, raw))

    print('=' * 66)
    print('  نصوص مباراة حجر ورقة مقص: هل تمرّ كلها بالترجمة؟')
    print('=' * 66)
    print()
    print('ملفات مفحوصة: %d' % scanned)
    print('نصوص موسومة كـ«مفتاح يُحلّ في العرض»: %d' % len(allowed))
    print()

    if not offenders:
        print('[OK  ] كل نصّ عربي معروض يمرّ بـ`AppStrings.text`.')
        print()
        for rel, number, masked in allowed:
            shown = display(masked)
            shown = shown if len(shown) <= 44 else shown[:44] + '…'
            print('  (موسوم) %s:%d  «%s»' % (rel.replace(os.sep, '/'), number, shown))
        if allowed:
            print()
        print('=' * 66)
        print('النتيجة: لا نصّ عربي يتجاوز طبقة الترجمة في هذه اللعبة.')
        print('=' * 66)
        return 0

    print('[FAIL] %d نصّاً عربياً لا يمرّ بالترجمة:' % len(offenders))
    print()
    for rel, number, masked, raw in offenders:
        shown = display(masked)
        shown = shown if len(shown) <= 60 else shown[:60] + '…'
        print('  «%s»' % shown)
        print('      %s:%d' % (rel.replace(os.sep, '/'), number))
        print('      ⟵ %s' % (raw[:88]))
    print()
    print('=' * 66)
    print('النصّ العربي المعروض بلا `.text` يظهر عربياً لكل اللغات.')
    print('العلاج: غلّفه بـ`AppStrings.of(context).text(...)` وأضف مفتاحه')
    print('إلى معجم باللغات الثلاث — أو وسمه بـ`// i18n-key:` إن كان')
    print('مفتاحاً يُخزَّن ويُترجم في موضع العرض.')
    print('=' * 66)
    return 1


if __name__ == '__main__':
    sys.exit(main())
