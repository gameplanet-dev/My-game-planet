#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""تدقيق الترجمة الكامل: العربية (المصدر) مقابل en/fr/es.

لا يكتفي بعدّ المفاتيح، بل يفحص:
  1. تغطية كل مفتاح عربي في كل لغة.
  2. هل القيمة مترجمة فعلاً أم منسوخة من العربية (ترجمة وهمية).
  3. تطابق الـplaceholders {name} بين المصدر والترجمة.
  4. النصوص الفارغة أو المسافات الزائدة.
  5. المفاتيح الزائدة (يتيمة) بلا مقابل عربي.
  6. علامات الترقيم غير المتناسقة (مسافة قبل ! أو ؟).

الاستخدام: python3 tool/audit_translations.py
"""
import io
import os
import re
import sys
from collections import defaultdict

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STRINGS = os.path.join(ROOT, 'lib', 'src', 'core', 'l10n', 'strings')
MAIN = os.path.join(ROOT, 'lib', 'src', 'core', 'l10n', 'app_strings.dart')

ARABIC_RANGE = re.compile(r'[\u0600-\u06FF]')
PLACEHOLDER = re.compile(r'\{(\w+)\}')
DEF_RE = re.compile(
    r'^const\s+([a-zA-Z_][A-Za-z0-9_]*)\s*=\s*\{', re.M)

# مفاتيح تُقبل زيادتها في لغة واحدة بلا مقابل في الأخريين.
# سببها: يختلف النص العربي المستعمل في الاستدعاء عن نص الترجمة (مسافة قبل «!»)،
# فتُضاف صيغتان لتفادي ظهور نص عربي. راجع tool/check_social_flows.py.
ACCEPTED_ALIASES = {
    'تم تعيين المستخدم كمدير بنجاح !',
    'تم تعيين المستخدم كمدير بنجاح',
}


def read(path):
    with io.open(path, encoding='utf-8') as handle:
        return handle.read().replace('\r\n', '\n')


def parse_maps(source):
    """يستخرج كل خريطة: name -> {key: value}. يتجاهل الأقواس داخل النصوص."""
    maps = {}
    for match in DEF_RE.finditer(source):
        name = match.group(1)
        start = source.index('{', match.start())
        entries = {}
        index = start + 1
        depth = 1
        while index < len(source) and depth > 0:
            char = source[index]
            if char == "'":
                # اقرأ مفتاحاً أو قيمة نصية كاملة
                text, index, quotes = read_string(source, index)
                if quotes != 1:
                    continue
                # بعد النص: إما ':' (مفتاح) أو '}'/',' (نهاية قيمة)
                look = index
                while look < len(source) and source[look] in ' \t\n':
                    look += 1
                if look < len(source) and source[look] == ':':
                    key = text
                    index = look + 1
                    # اقرأ القيمة
                    while index < len(source) and source[index] in ' \t\n,':
                        index += 1
                    if index < len(source) and source[index] == "'":
                        value, index, _ = read_string(source, index)
                        entries[key] = value
                continue
            if char == '{':
                depth += 1
            elif char == '}':
                depth -= 1
            index += 1
        maps[name] = entries
    return maps


def read_string(source, index):
    """يقرأ نصاً حرفياً بدءاً من علامة الاقتباس. يعيد (النص، الفهرس، عدد الاقتباسات)."""
    if source[index] == "'":
        if source[index:index + 3] == "'''":
            end = source.find("'''", index + 3)
            if end == -1:
                return '', len(source), 3
            return source[index + 3:end], end + 3, 3
        buffer = []
        cursor = index + 1
        while cursor < len(source):
            if source[cursor] == '\\' and cursor + 1 < len(source):
                buffer.append(source[cursor + 1])
                cursor += 2
                continue
            if source[cursor] == "'":
                return ''.join(buffer), cursor + 1, 1
            buffer.append(source[cursor])
            cursor += 1
        return ''.join(buffer), cursor, 1
    return '', index + 1, 0


def load_language(code):
    path = os.path.join(STRINGS, '%s.dart' % code)
    if not os.path.exists(path):
        return {}
    merged = {}
    for name, entries in parse_maps(read(path)).items():
        for key, value in entries.items():
            merged.setdefault(key, []).append((name, value))
    return merged


def flatten(entries):
    """لو تكرر مفتاح بين خرائط، آخر ظهور يفوز (نفس سلوك spread في Dart)."""
    return {key: values[-1][1] for key, values in entries.items()}


print('=' * 66)
print('  تدقيق الترجمة الكامل — GamePlanet')
print('=' * 66)
print()

languages = {}
for code in ('english', 'french', 'spanish'):
    languages[code] = load_language(code)

# ── استخراج مفاتيح المصدر من كل اللغات (المفاتيح نفسها عربية) ──
source_keys = defaultdict(set)
for code, entries in languages.items():
    for key in flatten(entries):
        source_keys[code].add(key)

all_keys = set()
for keys in source_keys.values():
    all_keys |= keys

print('── 1. تغطية المفاتيح ──')
print('إجمالي المفاتيح العربية الفريدة: %d' % len(all_keys))
print()
coverage = {}
for code in ('english', 'french', 'spanish'):
    present = set(flatten(languages[code]).keys())
    # مفاتيح المرادفات المقبولة تُستثنى من النقص: وجود الصيغة الأصلية يكفي
    required = all_keys - ACCEPTED_ALIASES
    missing = required - present
    coverage[code] = missing
    status = 'OK  ' if not missing else 'FAIL'
    print('[%s] %-8s موجود %d / %d   ناقص %d'
          % (status, code, len(present & required), len(required), len(missing)))
    if missing:
        for key in sorted(missing)[:6]:
            shown = key if len(key) <= 52 else key[:52] + '…'
            print('         ناقص: «%s»' % shown)
        if len(missing) > 6:
            print('         ... و%d أخرى' % (len(missing) - 6))
print()

# ── 2. ترجمات وهمية: القيمة ما زالت عربية ────────────────────
print('── 2. ترجمات وهمية (قيمة عربية داخل ملف غير عربي) ──')
fake_total = 0
for code in ('english', 'french', 'spanish'):
    items = flatten(languages[code])
    fake = []
    for key, value in items.items():
        if not value or not ARABIC_RANGE.search(value):
            continue
        # استثناءات مقبولة: رموز ومصطلحات تبقى عربية عمداً
        if value.strip() in ('', 'مستخدم'):
            continue
        # إذا كانت القيمة مطابقة للمفتاح فهي لم تُترجم
        if value == key:
            fake.append((key, value))
    fake_total += len(fake)
    status = 'OK  ' if not fake else 'WARN'
    print('[%s] %-8s إجمالي %d · وهمية %d' % (status, code, len(items), len(fake)))
    for key, value in fake[:5]:
        shown = key if len(key) <= 44 else key[:44] + '…'
        print('         «%s»' % shown)
print()

# ── 3. تطابق الـplaceholders ─────────────────────────────────
print('── 3. تطابق البدائل {name} بين المصدر والترجمة ──')
mismatch_total = 0
for code in ('english', 'french', 'spanish'):
    items = flatten(languages[code])
    bad = []
    for key, value in items.items():
        source_vars = set(PLACEHOLDER.findall(key))
        value_vars = set(PLACEHOLDER.findall(value))
        if source_vars != value_vars:
            bad.append((key, sorted(source_vars), sorted(value_vars)))
    mismatch_total += len(bad)
    status = 'OK  ' if not bad else 'FAIL'
    print('[%s] %-8s غير متطابق %d' % (status, code, len(bad)))
    for key, src, val in bad[:5]:
        shown = key if len(key) <= 40 else key[:40] + '…'
        print('         «%s»' % shown)
        print('           المصدر %s ↔ الترجمة %s' % (src, val))
print()

# ── 4. قيم فارغة أو مسافات زائدة ─────────────────────────────
print('── 4. قيم فارغة أو مسافات بادئة/لاحقة ──')
dirty_total = 0
for code in ('english', 'french', 'spanish'):
    items = flatten(languages[code])
    empty = [k for k, v in items.items() if v.strip() == '']
    padded = [k for k, v in items.items()
              if v != v.strip() and v.strip() != '']
    dirty_total += len(empty) + len(padded)
    status = 'OK  ' if not (empty or padded) else 'WARN'
    print('[%s] %-8s فارغة %d · مسافات %d'
          % (status, code, len(empty), len(padded)))
    for key in (empty + padded)[:4]:
        print('         «%s»' % (key if len(key) <= 50 else key[:50] + '…'))
print()

# ── 5. علامات ترقيم غير متناسقة (مسافة قبل ! أو ؟) ───────────
# ملاحظة: المسافة قبل «!» و«؟» و«:» صحيحة في الفرنسية (typographie française).
# الحالات المعروضة هنا هي داخل النص العربي للمفتاح (يُترجم كما هو) وليست خطأ.
print('── 5. مسافة قبل علامة الترقيم (! ؟) — سياق فرنسي مقبول ──')
punct_total = 0
for code in ('english', 'french', 'spanish'):
    items = flatten(languages[code])
    spaced = [k for k, v in items.items() if re.search(r'\s+[!؟]$', v)]
    punct_total += len(spaced)
    expected = code == 'french'
    status = 'OK  ' if (not spaced or expected) else 'WARN'
    note = ' (مقبول: قاعدة فرنسية)' if (spaced and expected) else ''
    print('[%s] %-8s عدد %d%s' % (status, code, len(spaced), note))
    for key in spaced[:4]:
        print('         المفتاح: «%s»' % (key if len(key) <= 44 else key[:44] + '…'))
        print('         القيمة : «%s»' % flatten(languages[code])[key][-30:])
print()

# ── 6. المفاتيح اليتيمة (ترجمة بلا مقابل عربي) ───────────────
print('── 6. مفاتيح يتيمة (زائدة بلا مقابل في لغات أخرى) ──')
en_keys = set(flatten(languages['english']).keys())
fr_keys = set(flatten(languages['french']).keys())
es_keys = set(flatten(languages['spanish']).keys())
union = en_keys | fr_keys | es_keys
orphan_total = 0
for code, keys in (('english', en_keys), ('french', fr_keys),
                   ('spanish', es_keys)):
    only = (keys - (en_keys & fr_keys & es_keys)) - ACCEPTED_ALIASES
    orphan_total += len(only)
    status = 'OK  ' if not only else 'WARN'
    print('[%s] %-8s زائد %d' % (status, code, len(only)))
    for key in sorted(only)[:5]:
        print('         «%s»' % (key if len(key) <= 50 else key[:50] + '…'))
print()

# ── النتيجة ──────────────────────────────────────────────────
problems = (sum(len(v) for v in coverage.values()) + fake_total
            + mismatch_total + dirty_total + orphan_total)
print('=' * 66)
if problems == 0:
    print('النتيجة: الترجمة مكتملة 100% في اللغات الثلاث، بلا أي نقص.')
else:
    print('النتيجة: %d ملاحظة تحتاج مراجعة.' % problems)
    print('  ناقص: %d · وهمي: %d · بدائل: %d · غير نظيف: %d · يتيم: %d'
          % (sum(len(v) for v in coverage.values()), fake_total,
             mismatch_total, dirty_total, orphan_total))
print('=' * 66)
sys.exit(0 if mismatch_total == 0 and sum(len(v) for v in coverage.values()) == 0
         else 1)
