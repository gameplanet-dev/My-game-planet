#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""يدقّق **التكافؤ** بين معاجم اللغات الثلاث مفتاحاً بمفتاح.

الفرق عن audit_missing_keys.py: ذاك يفحص النصوص *المستعملة في الكود* فقط.
هذا يفحص المعاجم نفسها: أي مفتاح موجود في لغة وغائب عن أخرى، حتى لو لم
يُستدعَ بعد — لأن المفتاح الغائب يعني سقوطاً إلى العربية لحظة استعماله.

كما يكشف المفاتيح التي بقيَ نصّها **عربياً خاماً** في معجم لغة أجنبية
(نسيان ترجمة قيمة بعد إضافة المفتاح) — وهذا عطل صامت لا يكشفه أي فحص آخر.

الاستخدام: python3 tool/audit_language_parity.py [--fix-plan]
"""
import io
import os
import re
import sys

if hasattr(sys.stdout, 'reconfigure'):
    sys.stdout.reconfigure(encoding='utf-8')

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STRINGS = os.path.join(ROOT, 'lib', 'src', 'core', 'l10n', 'strings')

ARABIC = re.compile(r'[\u0600-\u06FF]')
DEF_RE = re.compile(r'^const\s+([a-zA-Z_][A-Za-z0-9_]*)\s*=\s*\{', re.M)

LANGUAGE_FILES = ('english', 'french', 'spanish')
LABELS = {'english': 'en', 'french': 'fr', 'spanish': 'es'}

# مع --strict تُعتبر التعارضات بين الكتل أخطاءً أيضاً (لتفريغها عمداً).
STRICT = '--strict' in sys.argv


def read(path):
    """يقرأ UTF-8 **مع إزالة BOM**.

    النمط `DEF_RE` مُرسى على بداية السطر (`re.M`)، وملف واحد في `strings/`
    يحمل BOM (`phone_audio.dart`)، فيفشل مطابقة خريطته الأولى
    (`englishPhoneAudio`) وحدها — ويختلّ التكافؤ المعلن بين اللغات اختلالاً
    كاذباً. إزالة BOM تجعل مصدر الحقيقة هو المحتوى لا أول ثلاثة بايتات.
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
    """يعيد (النص, الموضع بعد النص) بدءاً من علامة اقتباس.

    **ويقرأ الصنفين `'…'` و`"…"`.** كان يقرأ المفردة وحدها، وقيم فرنسية
    كثيرة مكتوبة بمزدوجتين لأن فيها فاصلة عليا (`"Ce n'est pas votre tour."`).
    فكانت القيمة لا تُقرأ، و**الموضع لا يتقدّم**، فيدخل الماسح داخل القيمة
    وتصادف الفاصلة العليا في `n'est` فيبدأ سلسلة وهمية تبتلع المفتاح التالي
    بصمت. والأثر المقيس: `team_mode_requires_4` و`{p1} \u0648{p2}` —
    وكلاهما موجود في `french.dart` فعلاً — أُبلغ عنهما «غائبين عن fr».
    نفس العطل الذي أُصلح في `audit_missing_keys.py`، ويُصلح هنا بمثله.
    """
    if source[index:index + 3] == "'''":
        end = source.find("'''", index + 3)
        return unescape(source[index + 3:end]), end + 3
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


def collect_entries(source):
    """{block_name: {key: value}} لكل كتلة معجم في ملف لغة."""
    blocks = {}
    for match in DEF_RE.finditer(source):
        name = match.group(1)
        index = source.index('{', match.start()) + 1
        depth = 1
        entries = {}
        while index < len(source) and depth > 0:
            char = source[index]
            if char in ("'", '"'):
                key, index = read_string(source, index)
                look = index
                while look < len(source) and source[look] in ' \t\n':
                    look += 1
                if look < len(source) and source[look] == ':':
                    cursor = look + 1
                    while cursor < len(source) and source[cursor] in ' \t\n':
                        cursor += 1
                    if cursor < len(source) and source[cursor] in ("'", '"'):
                        value, index = read_string(source, cursor)
                        entries[key] = value
                        continue
                    # قيمة غير نصية (خريطة متداخلة أو تعبير) — تُتجاهل بأمان
                    entries[key] = ''
                continue
            if char == '{':
                depth += 1
            elif char == '}':
                depth -= 1
            index += 1
        blocks[name] = entries
    return blocks


# تُقرأ **كل** ملفات `strings/` لا ملف واحد لكل لغة: أي ملف قاموس جديد
# يُلتقط تلقائياً بلا تعديل هنا، شرط أن يبدأ اسم خريطته برمز اللغة.
DICTIONARY_FILES = sorted(
    name for name in os.listdir(STRINGS) if name.endswith('.dart')
) if os.path.isdir(STRINGS) else []

per_language = {}
per_language_blocks = {}
for code in LANGUAGE_FILES:
    blocks = {}
    for filename in DICTIONARY_FILES:
        for name, entries in collect_entries(
            read(os.path.join(STRINGS, filename))
        ).items():
            if name.startswith(code):
                blocks[name] = entries
    per_language_blocks[code] = blocks
    merged = {}
    for entries in blocks.values():
        merged.update(entries)
    per_language[code] = merged

languages = list(LANGUAGE_FILES)
catalog = set()
for entries in per_language.values():
    catalog |= set(entries)

print('=' * 70)
print('  تدقيق التكافؤ بين معاجم اللغات الثلاث')
print('=' * 70)
print()
for code in languages:
    print('  %-3s: %d مفتاحاً في %d كتلة'
          % (LABELS[code], len(per_language[code]), len(per_language_blocks[code])))
print('  الاتحاد: %d مفتاحاً' % len(catalog))
print()

# ── 1) مفاتيح غائبة عن لغة ───────────────────────────────────
absent_map = {}
for key in sorted(catalog):
    missing_in = [c for c in languages if key not in per_language[c]]
    if missing_in:
        absent_map[key] = missing_in

# ── 2) قيم بقيت عربية خاماً في معجم أجنبي ────────────────────
untranslated = {}
for code in languages:
    for key, value in per_language[code].items():
        if not ARABIC.search(key):
            continue
        if value and ARABIC.search(value):
            untranslated.setdefault(key, {})[code] = value

# ── 3) مفاتيح مكرّرة بين كتل نفس اللغة ───────────────────────
# الأخطر: تكرار **بقيم مختلفة** — الكتلة الأخيرة تبتلع الأولى بصمت،
# فيرى المستخدم ترجمة غير التي كتبها المترجم ولا يشتكي أحد.
duplicates = {}
conflicts = {}
for code in languages:
    seen = {}
    for block, entries in per_language_blocks[code].items():
        for key, value in entries.items():
            if key in seen:
                duplicates.setdefault(key, {}).setdefault(code, []).append(block)
                previous_block, previous_value = seen[key]
                if previous_value != value:
                    conflicts.setdefault(key, {}).setdefault(code, []).append(
                        (previous_block, previous_value, block, value))
            else:
                seen[key] = (block, value)

failures = 0

print('── 1) مفاتيح غائبة عن بعض اللغات ──')
if not absent_map:
    print('  [OK] لا مفاتيح غائبة.')
else:
    failures += len(absent_map)
    for key, langs in absent_map.items():
        shown = key if len(key) <= 60 else key[:60] + '…'
        print('  «%s»' % shown)
        print('      غائب عن: %s' % ', '.join(LABELS[c] for c in langs))
print()

print('── 2) قيم ما زالت عربية في معجم أجنبي ──')
if not untranslated:
    print('  [OK] لا قيم عربية في معاجم en/fr/es.')
else:
    failures += len(untranslated)
    for key, langs in sorted(untranslated.items()):
        shown = key if len(key) <= 60 else key[:60] + '…'
        print('  «%s»' % shown)
        for code, value in sorted(langs.items()):
            print('      %s → %s' % (LABELS[code], value[:70]))
print()

print('── 3) مفاتيح مكرّرة بين الكتل (آخر كتلة تفوز) ──')
if not duplicates:
    print('  [OK] لا تكرار.')
else:
    print('  %d مفتاحاً مكرّراً — تُذكر المتعارضة فقط بالتفصيل.' % len(duplicates))
print()

# ملاحظة: التعارض هنا **مقصود** في أغلب الحالات: كتلة V5 تُحسّن صياغة V3،
# وكتلة التحديثات تصقل الأساس. لذلك هذا القسم **إعلامي** لا يُسقط الفحص،
# إلا مع --strict حيث يُطلب تجاوز كل تعارض عمداً.
print('── 4) تكرار بقيم متعارضة (إعلامي) ──')
if not conflicts:
    print('  [OK] لا تعارض: كل تكرار يحمل نفس القيمة.')
else:
    print('  %d مفتاحاً بقيم متعارضة — راجعها للتأكد أن الطغيان مقصود.'
          % len(conflicts))
    if STRICT:
        failures += len(conflicts)
    for key, langs in sorted(conflicts.items()):
        shown = key if len(key) <= 60 else key[:60] + '…'
        print('  «%s»' % shown)
        for code, occurrences in sorted(langs.items()):
            for prev_block, prev_value, block, value in occurrences:
                print('      %s: %s = %s' % (LABELS[code], prev_block, prev_value[:60]))
                print('      %s: %s = %s  ← تفوز'
                      % (' ' * len(LABELS[code]), block, value[:60]))
print()

print('=' * 70)
if failures:
    print('النتيجة: %d مشكلة تكافؤ تحتاج إصلاحاً.' % failures)
    print('=' * 70)
    sys.exit(1)
print('النتيجة: المعاجم الثلاثة متكافئة تماماً.')
print('=' * 70)
