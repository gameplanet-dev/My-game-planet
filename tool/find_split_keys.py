#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""يجد المفاتيح المقتطعة (سلاسل متجاورة بلا دمج) في كل قواميس strings/."""
import io, os, re, sys

sys.stdout.reconfigure(encoding='utf-8')
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STRINGS = os.path.join(ROOT, 'lib', 'src', 'core', 'l10n', 'strings')
DEF_RE = re.compile(r'^const\s+([a-zA-Z_][A-Za-z0-9_]*)\s*=\s*\{', re.M)
ESC = {
    'n': '\n', 'r': '\r', 't': '\t', 'f': '\f', 'b': '\b',
    'v': '\v', '0': '\0', '\\': '\\', "'": "'", '"': '"', '$': '$',
}


def unesc(raw):
    out, i = [], 0
    while i < len(raw):
        c = raw[i]
        if c == '\\' and i + 1 < len(raw):
            out.append(ESC.get(raw[i + 1], raw[i + 1]))
            i += 2
            continue
        out.append(c)
        i += 1
    return ''.join(out)


def read_str(source, index):
    q = source[index]
    cur, buf = index + 1, []
    while cur < len(source):
        c = source[cur]
        if c == '\\' and cur + 1 < len(source):
            buf.append(c)
            buf.append(source[cur + 1])
            cur += 2
            continue
        if c == q:
            return unesc(''.join(buf)), cur + 1
        buf.append(c)
        cur += 1
    return unesc(''.join(buf)), cur


def collect(source, prefix=None):
    """يعيد المفاتيح، ومعها علَم «مقتطع» لمن تليه سلسلة أخرى بلا دمج."""
    keys = {}
    for m in DEF_RE.finditer(source):
        if prefix and not m.group(1).startswith(prefix):
            continue
        i = source.index('{', m.start()) + 1
        depth = 1
        while i < len(source) and depth > 0:
            c = source[i]
            if c == '/' and i + 1 < len(source):
                if source[i + 1] == '/':
                    nl = source.find('\n', i)
                    i = len(source) if nl < 0 else nl + 1
                    continue
                if source[i + 1] == '*':
                    cl = source.find('*/', i + 2)
                    i = len(source) if cl < 0 else cl + 2
                    continue
            if c in ("'", '"'):
                text, i = read_str(source, i)
                look = i
                while look < len(source) and source[look] in ' \t\n':
                    look += 1
                if look < len(source) and source[look] == ':':
                    keys[text] = False
                elif look < len(source) and source[look] in ("'", '"'):
                    keys[text] = True  # تبعتها سلسلة أخرى ⇒ مقتطع
                continue
            if c == '{':
                depth += 1
            elif c == '}':
                depth -= 1
            i += 1
    return keys


total_bad = 0
for name in sorted(os.listdir(STRINGS)):
    if not name.endswith('.dart'):
        continue
    src = io.open(os.path.join(STRINGS, name), encoding='utf-8').read()
    keys = collect(src.replace('\r\n', '\n'), prefix='english')
    bad = [k for k, cut in keys.items() if cut]
    total_bad += len(bad)
    flag = '  <-- عطل' if bad else ''
    print('%-28s keys=%-5d مقتطع=%d%s' % (name, len(keys), len(bad), flag))
    for k in sorted(bad):
        print('      %s' % repr(k))
print()
print('الإجمالي المقتطع: %d' % total_bad)
