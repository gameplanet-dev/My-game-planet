#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""يستخرج كل نص عربي في الكود بلا مفتاح، مع سياقه وملفه.

الهدف: إعطاء مترجم (أو نموذج) كل ما يحتاجه للترجمة الصحيحة:
النص نفسه، الملف، السطر، ونوع الاستعمال (عنوان/زر/رسالة/خطأ).

الاستخدام: python3 tool/extract_missing_keys.py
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
DEF_RE = re.compile(r'^const\s+([a-zA-Z_][A-Za-z0-9_]*)\s*=\s*\{', re.M)
CALL_RE = re.compile(
    r"""(?:\.(?:text|errorText)|AppStrings\.of\([^)]*\)\.text)\s*\(\s*'((?:[^'\\]|\\.)*)'""",
    re.S)


def read(path):
    with io.open(path, encoding='utf-8') as handle:
        return handle.read().replace('\r\n', '\n')


def read_string(source, index):
    if source[index:index + 3] == "'''":
        end = source.find("'''", index + 3)
        return source[index + 3:end], end + 3
    buffer = []
    cursor = index + 1
    while cursor < len(source):
        if source[cursor] == '\\' and cursor + 1 < len(source):
            buffer.append(source[cursor + 1])
            cursor += 2
            continue
        if source[cursor] == "'":
            return ''.join(buffer), cursor + 1
        buffer.append(source[cursor])
        cursor += 1
    return ''.join(buffer), cursor


def collect_keys(source):
    keys = set()
    for match in DEF_RE.finditer(source):
        index = source.index('{', match.start()) + 1
        depth = 1
        while index < len(source) and depth > 0:
            char = source[index]
            if char == "'":
                text, index = read_string(source, index)
                look = index
                while look < len(source) and source[look] in ' \t\n':
                    look += 1
                if look < len(source) and source[look] == ':':
                    keys.add(text)
                continue
            if char == '{':
                depth += 1
            elif char == '}':
                depth -= 1
            index += 1
    return keys


catalog = set()
for code in ('english', 'french', 'spanish'):
    path = os.path.join(STRINGS, '%s.dart' % code)
    if os.path.exists(path):
        catalog |= collect_keys(read(path))


def classify(line, literal):
    """يستنتج نوع النص من سياق السطر."""
    lowered = line.lower()
    if 'errortext' in lowered:
        return 'error'
    if any(token in lowered for token in
           ('tooltip', 'hinttext', 'labeltext', 'helpertext')):
        return 'hint'
    if 'title:' in lowered or 'label:' in lowered:
        return 'title'
    if any(token in lowered for token in
           ('snackbar', 'showdialog', 'announce')):
        return 'message'
    if 'text(' in lowered and ('button' in lowered or 'child:' in lowered):
        return 'button'
    if literal.endswith(('.', '!', '؟', '...')):
        return 'message'
    return 'label'


entries = defaultdict(lambda: {'files': set(), 'kinds': set(), 'lines': 0})

for folder, _, files in os.walk(LIB):
    if os.sep + 'l10n' + os.sep in folder:
        continue
    for name in files:
        if not name.endswith('.dart'):
            continue
        path = os.path.join(folder, name)
        source = read(path)
        lines = source.split('\n')
        for match in CALL_RE.finditer(source):
            literal = match.group(1)
            if not ARABIC.search(literal) or literal in catalog:
                continue
            line_number = source[:match.start()].count('\n') + 1
            context = lines[line_number - 1] if line_number <= len(lines) else ''
            rel = os.path.relpath(path, ROOT).replace('\\', '/')
            entries[literal]['files'].add(rel)
            entries[literal]['kinds'].add(classify(context, literal))
            entries[literal]['lines'] += 1

# ── حفظ كـJSON ────────────────────────────────────────────────
import json

out = []
for literal, info in sorted(entries.items(), key=lambda kv: -kv[1]['lines']):
    out.append({
        'ar': literal,
        'uses': info['lines'],
        'kind': sorted(info['kinds'])[0],
        'files': sorted(info['files']),
    })

target = os.path.join(ROOT, 'tool', 'missing_keys.json')
with io.open(target, 'w', encoding='utf-8') as handle:
    handle.write(json.dumps(out, ensure_ascii=False, indent=2))

print('=' * 70)
print('  النصوص الناقصة مع سياقها')
print('=' * 70)
print()
print('المجموع: %d نصاً فريداً' % len(out))
by_kind = defaultdict(int)
for item in out:
    by_kind[item['kind']] += 1
print('حسب النوع: ' + ' · '.join('%s=%d' % kv for kv in sorted(by_kind.items())))
print()
print('حُفظ في: tool/missing_keys.json')
print()
for item in out:
    shown = item['ar'] if len(item['ar']) <= 62 else item['ar'][:62] + '…'
    kind = item['kind']
    print('  [%-7s] %s' % (kind, shown))
    for path in item['files'][:2]:
        print('             %s' % path.replace('lib/src/features/', ''))
print()
