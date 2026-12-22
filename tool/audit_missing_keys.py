#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""يكشف النصوص العربية المستعملة في الكود ولا وجود لها في المعجم.

هذه أخطر حالة ترجمة: نص عربي مكتوب مباشرة في الواجهة بلا مفتاح،
فيظهر عربياً دائماً حتى لو اختار المستخدم الإنجليزية أو الفرنسية.

كما يتحقق من التغطية **لكل لغة على حدة**: كان الفحص السابق يجمع معاجم
اللغات الثلاث في مجموعة واحدة، فكان نص موجود في الإسبانية وحدها يمرّ
«نظيفاً» بينما يرى المستخدم الإنجليزي نصاً عربياً. الآن يُبلَّغ عن اللغة
الناقصة صراحةً.

الاستخدام: python3 tool/audit_missing_keys.py
"""
import io
import os
import re
import sys

if hasattr(sys.stdout, 'reconfigure'):
    sys.stdout.reconfigure(encoding='utf-8')

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LIB = os.path.join(ROOT, 'lib')
STRINGS = os.path.join(LIB, 'src', 'core', 'l10n', 'strings')

ARABIC = re.compile(r'[\u0600-\u06FF]')
DEF_RE = re.compile(r'^const\s+([a-zA-Z_][A-Za-z0-9_]*)\s*=\s*\{', re.M)


def read(path):
    """يقرأ UTF-8 **مع إزالة BOM**.

    ملف واحد فيه BOM (`strings/phone_audio.dart`) كان يُفقد خريطته الأولى
    كاملةً: البايت `EF BB BF` يبقى في أوّل السطر فيفشل النمط `^const …`
    المُرسى على بداية السطر، فتُقرأ `en` بـ1767 مفتاحاً بدل 1776، وتُبلَّغ
    8 نصوص إنجليزية سليمة (كل نصوص مشاركة صوت الهاتف) بأنها بلا ترجمة.
    """
    with io.open(path, encoding='utf-8-sig') as handle:
        return handle.read().replace('\r\n', '\n')


DART_ESCAPES = {
    'n': '\n', 'r': '\r', 't': '\t', 'f': '\f', 'b': '\b',
    'v': '\v', '0': '\0', '\\': '\\', "'": "'", '"': '"', '$': '$',
}


def unescape(raw):
    """يفكّ رموز الهروب كما تفعل Dart، لا كما يوحيه الشكل.

    كان التنفيذ السابق يبدّل `\\X` بـ`X` مباشرة، أي أن `\\n` يصير الحرف
    `n`. والنتيجة أن مفتاحاً في المعجم يحتوي سطراً جديداً يُخزَّن بـ`n`،
    بينما النص في الكود يُخزَّن بـ`\\n` (لأن نمط الالتقاط لا يفكّ الهروب).
    فتفشل المقارنة دائماً لأي نص متعدّد الأسطر — وهي حالة شائعة في نصوص
    الواجهة العربية لا استثناء. التوحيد هنا هو ما يجعل المقارنة ذات معنى.
    """
    out = []
    index = 0
    while index < len(raw):
        char = raw[index]
        if char == '\\' and index + 1 < len(raw):
            out.append(DART_ESCAPES.get(raw[index + 1], raw[index + 1]))
            index += 2
            continue
        out.append(char)
        index += 1
    return ''.join(out)


def read_string(source, index):
    if source[index:index + 3] == "'''":
        end = source.find("'''", index + 3)
        return unescape(source[index + 3:end]), end + 3
    # Dart يسمح بقيم بين علامتي تنصيص مزدوجتين ("…")، وهي الحالة الطبيعية حين
    # تحتوي القيمة فاصلة عليا (مثل {name}'s). تجاهلها كان يجعل الفاصلة العليا
    # داخل النص تبدأ سلسلة وهمية تبتلع المفاتيح التالية بصمت — فيُبلَّغ عن نصوص
    # سليمة بأنها بلا ترجمة. نقرأ الصنفين معاً.
    if source[index:index + 3] == '"""':
        end = source.find('"""', index + 3)
        return unescape(source[index + 3:end]), end + 3
    quote = source[index]
    if quote not in ("'", '"'):
        return '', index + 1
    buffer = []
    cursor = index + 1
    while cursor < len(source):
        char = source[cursor]
        if char == '\\' and cursor + 1 < len(source):
            # نحفظ الشرطة المائلة نفسها: فكّ الهروب مسؤولية `unescape` وحدها.
            # تجريدها هنا ثم استدعاء `unescape` يعني فكّاً **مزدوجاً**،
            # فيتحوّل `\n` إلى الحرف `n` ويفشل التطابق مع كل نص متعدّد
            # الأسطر. هذه بالضبط هي العلّة التي كانت تُخفي مفاتيح سليمة.
            buffer.append(char)
            buffer.append(source[cursor + 1])
            cursor += 2
            continue
        if char == quote:
            return unescape(''.join(buffer)), cursor + 1
        buffer.append(char)
        cursor += 1
    return unescape(''.join(buffer)), cursor


def collect_keys(source, prefix=None):
    """كل المفاتيح الموجودة في ملف لغة.

    إن مُرّرت [prefix] (مثل `english`) فتُجمع مفاتيح الخرائط التي يبدأ
    اسمها بتلك البادئة وحدها. هذا ما يسمح بملف واحد يحمل خرائط لغات
    متعدّدة (مثل `strings/speaking_announcements.dart`) بدل أن يُفترض
    خطأً أن كل ملف يخصّ لغة واحدة.
    """
    keys = set()
    for match in DEF_RE.finditer(source):
        if prefix is not None and not match.group(1).startswith(prefix):
            continue
        index = source.index('{', match.start()) + 1
        depth = 1
        while index < len(source) and depth > 0:
            char = source[index]
            # **التعليقات تُتخطّى قبل المحارف الأخرى.** سببها عطل حقيقي:
            # تعليق فرنسي يحوي فاصلة عليا استفهامية (`l'expéditeur`) كان
            # يُقرأ كبداية سلسلة، فيبتلع نصّ التعليق وكل ما بعده من علامات
            # تنصيص، ويخرج الالتقاط عن التزامن فتُفقد **كل** مفاتيح الخريطة
            # بصمت. الفاصلة العليا في تعليق مشروعة ومتوقّعة، فلا يصحّ أن
            # تكلّفنا لغة كاملة.
            if char == '/' and index + 1 < len(source):
                following = source[index + 1]
                if following == '/':
                    newline = source.find('\n', index)
                    index = len(source) if newline < 0 else newline + 1
                    continue
                if following == '*':
                    closing = source.find('*/', index + 2)
                    index = len(source) if closing < 0 else closing + 2
                    continue
            if char in ("'", '"'):
                # **الحسم:** محتوى السلسلة يُتخطّى كاملاً ولا يُحسب منه قوس.
                # السبب عطل حقيقي: مفاتيح الترجمة تحمل مواضع `{name}`
                # (مثل «من {name}: {message}»)، وكان `{` داخلها يرفع العمق
                # فيلتهم `}` الذي يغلق الخريطة، فلا تنتهي الخريطة أبداً
                # وتسقط كل المفاتيح التالية لها بصمت — فيُبلَّغ عن لغة كاملة
                # بأنها ناقصة. الأسطر أدناه تقرأ السلسلة وتتجاوزها.
                text, index = read_string(source, index)
                # **ودمج السلاسل المتجاورة كما تفعل Dart — على جهة المعجم أيضاً.**
                # السبب عطل حقيقي مقيس: مفتاح مكتوب على سطرين
                # (`'الشطر الأول\n'` ثم `'والشطر الثاني.'`) كان يُقرأ شطره الأول
                # وحده، فيقع النظر على علامة تنصيص لا على `:`، فلا يُضاف المفتاح
                # إلى المعجم إطلاقاً — ثم يُبلَّغ عن النصّ المقابل في الكود بأنه
                # «بلا مفتاح في en وfr وes» وهو مترجم في الثلاثة فعلاً.
                # نفس درس جهة الكود (`CALL_RE`) لكن على جهة القاموس.
                while True:
                    look = index
                    while look < len(source) and source[look] in ' \t\n':
                        look += 1
                    if look < len(source) and source[look] in ("'", '"'):
                        following, index = read_string(source, look)
                        text += following
                        continue
                    break
                if look < len(source) and source[look] == ':':
                    keys.add(text)
                continue
            if char == '{':
                depth += 1
            elif char == '}':
                depth -= 1
            index += 1
        # **حارس عدم الإغلاق.** إن وصلنا نهاية الملف والعمق ما زال موجباً
        # فمعناه أن الالتقاط خرج عن التزامن (تعليق مكسور، سلسلة غير مغلقة،
        # قوس ناقص) وسقطت مفاتيح الخريطة كلها بصمت. الصمت هنا هو الخطر:
        # تقرير «لغة ناقصة» يُشخَّص خطأً كنقص ترجمات حقيقي، بينما العطل في
        # الأداة نفسها. لذلك نُفشل بصوت عالٍ بدل أن نُضلّل.
        if depth > 0:
            raise SystemExit(
                "خطأ في تحليل الخريطة «%s»: لم تُغلق قبل نهاية الملف. "
                "تحقّق من وجود تعليق فيه فاصلة عليا غير مهروبة أو سلسلة ناقصة."
                % match.group(1)
            )
    return keys


# ── المعجم لكل لغة على حدة ───────────────────────────────────
# تُقرأ **كل** ملفات `strings/` لا ملف واحد لكل لغة: أي ملف قاموس جديد
# يُلتقط تلقائياً بلا تعديل هنا، شرط أن يبدأ اسم خريطته برمز اللغة.
LANGUAGE_FILES = ('english', 'french', 'spanish')
LANGUAGE_LABELS = {'english': 'en', 'french': 'fr', 'spanish': 'es'}

DICTIONARY_FILES = sorted(
    name for name in os.listdir(STRINGS) if name.endswith('.dart')
) if os.path.isdir(STRINGS) else []

per_language = {}
for code in LANGUAGE_FILES:
    keys = set()
    for filename in DICTIONARY_FILES:
        keys |= collect_keys(
            read(os.path.join(STRINGS, filename)),
            prefix=code,
        )
    per_language[code] = keys

languages = sorted(per_language)
catalog = set()
for keys in per_language.values():
    catalog |= keys

print('=' * 66)
print('  النصوص العربية في الكود مقابل المعجم')
print('=' * 66)
print()
print('مفاتيح المعجم: %d (اتحاد اللغات الثلاث)' % len(catalog))
for code in languages:
    print('  %-3s: %d مفتاحاً' % (LANGUAGE_LABELS[code], len(per_language[code])))
print()

# ── استدعاءات الترجمة في الكود ───────────────────────────────
# النمط يغطي كل الصيغ الشائعة:
#   AppStrings.of(context).text('…')     ← استدعاء مباشر
#   s.text('…')                          ← متغير محلي (final s = AppStrings.of(context))
#   .errorText('…')                      ← رسائل الأخطاء
#   gamePlanetText('…') / l10n('…')      ← دوال مساعدة
#
# **لماذا `(?:'…'\s*)+` لا `'…'` وحدها؟** لأن Dart تدمج السلاسل المتجاورة:
#   s.text(
#     'الشطر الأول '
#     'والشطر الثاني.',
#   )
# قيمة هذا الاستدعاء سلسلة **واحدة** مدمجة، لكن النمط السابق كان يلتقط
# الشطر الأول وحده ويسأل: هل «الشطر الأول » مفتاح في المعجم؟ فيُبلّغ عن
# نص سليم بأنه بلا ترجمة. هذه «إيجابية كاذبة»: لا تُخفي عطلاً حقيقياً، لكنها
# تُفقد الأداة مصداقيتها، فيبدأ من يراها بتجاهل تحذيراتها — وهذا أسوأ من
# عدم الفحص. التقسيم على أسطر ضرورة عملية في ملفات الواجهة العربية، فهو
# ليس حالة نادرة بل القاعدة.
CALL_RE = re.compile(
    r"""(?:\.(?:text|errorText)|AppStrings\.of\([^)]*\)\.text)\s*\(\s*((?:'(?:[^'\\]|\\.)*'\s*)+)""",
    re.S)
LITERAL_RE = re.compile(r"'((?:[^'\\]|\\.)*)'", re.S)

missing = {}
used_total = 0
for folder, _, files in os.walk(LIB):
    for name in files:
        if not name.endswith('.dart'):
            continue
        path = os.path.join(folder, name)
        if os.sep + 'l10n' + os.sep in path:
            continue
        source = read(path)
        for match in CALL_RE.finditer(source):
            # دمج السلاسل المتجاورة كما تفعل Dart تماماً: `'أ' 'ب'` = `'أب'`.
            literal = unescape(''.join(LITERAL_RE.findall(match.group(1))))
            if not ARABIC.search(literal):
                continue
            used_total += 1
            absent = [
                code for code in languages if literal not in per_language[code]
            ]
            if absent:
                rel = os.path.relpath(path, ROOT)
                entry = missing.setdefault(literal, {'files': set(), 'langs': set()})
                entry['files'].add(rel)
                entry['langs'].update(absent)

print('استدعاءات ترجمة عربية في الكود: %d' % used_total)
print()

if not missing:
    print('[OK  ] كل نص عربي في الكود له مفتاح في اللغات الثلاث.')
    print()
    print('=' * 66)
    print('النتيجة: كل نص معروض للمستخدم له ترجمة في اللغات الثلاث.')
    print('=' * 66)
    sys.exit(0)

# تمييز «بلا مفتاح إطلاقاً» عن «ناقص في لغة معيّنة»: الأول أخطر لأنه يعني
# نصاً عربياً ثابتاً في كل اللغات، والثاني يعني تراجعاً إلى العربية في لغة فقط.
no_key_at_all = [k for k, v in missing.items() if len(v['langs']) == len(languages)]
partial = [k for k, v in missing.items() if len(v['langs']) < len(languages)]

print('[FAIL] %d نصاً بلا مفتاح في المعجم:' % len(missing))
print('       منها %d بلا مفتاح في أي لغة، و%d ناقص في بعض اللغات.'
      % (len(no_key_at_all), len(partial)))
print()

for group_name, group in (('بلا مفتاح إطلاقاً', no_key_at_all),
                          ('ناقص في بعض اللغات', partial)):
    if not group:
        continue
    print('── %s ──' % group_name)
    print()
    for literal in sorted(group, key=lambda k: -len(missing[k]['files'])):
        shown = literal if len(literal) <= 52 else literal[:52] + '…'
        absent = sorted(missing[literal]['langs'])
        print('  «%s»' % shown)
        print('      لغات ناقصة: %s' % ', '.join(LANGUAGE_LABELS[c] for c in absent))
        for path in sorted(missing[literal]['files'])[:2]:
            print('      %s' % path)
    print()

print('=' * 66)
print('النص الناقص يظهر بالعربية دائماً في اللغة الناقصة.')
print('=' * 66)
sys.exit(1)
