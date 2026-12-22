#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""إصلاح فجوات الترجمة المكتشفة بتدقيق التكافؤ.

ثلاثة أعطال حقيقية:

1. **تشابك دلالي:** المفتاح العربي الواحد `فك الحظر` يخدم معنيين مختلفين —
   «إلغاء الحجب» الاجتماعي (Unblock) و«رفع الحظر الإداري» (Unban). كتلة
   `*Admin` كانت تُطغى على الأساس، فظهر للمستخدم في قائمة الأصدقاء والملف
   الشخصي زر «Unban» بدل «Unblock». ونفس الأمر في `قائمة المحظورين`.
   الحل: تسمية مفاتيح الإدارة بمفاتيح مستقلة صريحة، فتنفصل الدلالتان.

2. **قيمة إنجليزية ركيكة:** `Pause play` و`Resume play` و`Start playing`
   في كتلة `LocalizationUpdates` طغت على صياغة لعبة حجر ورقة مقص
   (`Pause Game` / `Resume Game` / `Start Game`).

3. **مفتاح يتيم:** `تم تعيين المستخدم كمدير بنجاح !` (بمسافة قبل علامة
   التعجب) موجود في الفرنسية وحدها ولا يستدعيه أي كود — بقايا نسخة سابقة.
   المفتاح المستعمل فعلاً هو بلا مسافة ولا علامة تعجب، وموجود في اللغات
   الثلاث. لذلك يُحذف اليتيم بدل ترجمته.

الاستخدام: python3 tool/fix_localization_gaps.py
"""
import io
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STRINGS = os.path.join(ROOT, 'lib', 'src', 'core', 'l10n', 'strings')

# ── 1) مفاتيح الإدارة المستقلة (المفتاح العربي الجديد ← القيم الثلاث) ──
ADMIN_RENAMES = {
    # المفتاح القديم المشترك        المفتاح الإداري الجديد            en / fr / es
    'فك الحظر': (
        'إلغاء حظر المستخدم',
        {'english': 'Unban user', 'french': 'Débannir l’utilisateur',
         'spanish': 'Desbanear usuario'},
    ),
    'قائمة المحظورين': (
        'قائمة المستخدمين المحظورين',
        {'english': 'Banned Users List', 'french': 'Liste des utilisateurs bannis',
         'spanish': 'Lista de usuarios baneados'},
    ),
}

# ── 2) القيم الإنجليزية الركيكة في كتلة LocalizationUpdates ──
GAME_VALUE_FIXES = {
    'إيقاف اللعب مؤقتاً': ('Pause play', 'Pause Game'),
    'استئناف اللعب': ('Resume play', 'Resume Game'),
    'بدء اللعب': ('Start playing', 'Start Game'),
    'كيفية اللعب': ('How to play', 'How to Play'),
}

# ── 3) المفتاح اليتيم في الفرنسية ──
ORPHAN_FRENCH_LINE = (
    "  'تم تعيين المستخدم كمدير بنجاح !': "
    "'Utilisateur promu administrateur avec succès !',\n"
)


def read(path):
    with io.open(path, encoding='utf-8') as handle:
        return handle.read().replace('\r\n', '\n')


def write(path, text):
    with io.open(path, 'w', encoding='utf-8', newline='\n') as handle:
        handle.write(text)


changes = 0
problems = []

# ═══ 1) فصل مفاتيح الإدارة داخل كتل *Admin ═══
for code in ('english', 'french', 'spanish'):
    path = os.path.join(STRINGS, '%s.dart' % code)
    source = read(path)
    block_start = source.index('const %sAdmin = {' % code)
    block_end = source.index('\n};', block_start)
    block = source[block_start:block_end]

    for old_key, (new_key, values) in ADMIN_RENAMES.items():
        old_line = "  '%s': " % old_key
        if old_line not in block:
            problems.append('%s: لم أجد المفتاح %r في كتلة الإدارة' % (code, old_key))
            continue
        # استبدال السطر كاملاً (المفتاح والقيمة) داخل كتلة الإدارة فقط
        line_start = block.index(old_line)
        line_end = block.index('\n', line_start)
        new_line = "  '%s': '%s'," % (new_key, values[code])
        block = block[:line_start] + new_line + block[line_end:]
        changes += 1

    source = source[:block_start] + block + source[block_end:]
    write(path, source)

# ═══ 2) تصحيح القيم الإنجليزية ═══
english_path = os.path.join(STRINGS, 'english.dart')
english_source = read(english_path)
for arabic, (old_value, new_value) in GAME_VALUE_FIXES.items():
    old = "  '%s': '%s'," % (arabic, old_value)
    new = "  '%s': '%s'," % (arabic, new_value)
    if old not in english_source:
        problems.append('english: لم أجد القيمة الركيكة %r لـ %r' % (old_value, arabic))
        continue
    english_source = english_source.replace(old, new, 1)
    changes += 1
write(english_path, english_source)

# ═══ 3) حذف المفتاح اليتيم من الفرنسية ═══
french_path = os.path.join(STRINGS, 'french.dart')
french_source = read(french_path)
if ORPHAN_FRENCH_LINE in french_source:
    french_source = french_source.replace(ORPHAN_FRENCH_LINE, '', 1)
    changes += 1
    write(french_path, french_source)
else:
    problems.append('french: لم أجد المفتاح اليتيم (ربما حُذف سابقاً)')

print('التعديلات المطبَّقة على المعاجم: %d' % changes)
if problems:
    print()
    print('مشاكل:')
    for item in problems:
        print('  - %s' % item)
    sys.exit(1)
print('تم بنجاح.')
