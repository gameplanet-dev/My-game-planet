# -*- coding: utf-8 -*-
"""يدقّق قواميس اللغات الثلاث: مفاتيح مكرّرة، قيم فارغة، ومفاتيح بلا ترجمة.

**لماذا التكرار خطر؟** لأن الدمج `{...a, ...b}` يجعل **اللاحق يفوز**، فمفتاح
يُعرَّف في قاموسين يُظهر ترجمة أحدهما ويعتمد على **ترتيب النشر** لا على الصواب.
وقد وقع ذلك فعلاً في هذا المشروع (`blockDuration` اختطف نصّ سبعة مواضع).

الاستعمال: python tool/audit_language_catalogs.py
"""
import io
import os
import re
import sys

STRINGS_DIR = 'lib/src/core/l10n/strings'

# بداية خريطة: const <name> = {
MAP_START = re.compile(r'^const\s+(\w+)\s*=\s*\{', re.M)
# مدخل: 'مفتاح': 'قيمة'  — مع احتمال امتداد المفتاح أو القيمة على أسطر.
ENTRY = re.compile(
    r"'((?:[^'\\]|\\.)*)'\s*:\s*'((?:[^'\\]|\\.)*)'",
    re.S,
)
# مفتاح مبنيّ من نصّين متجاورين على سطرين (نمط موجود في french.dart).
ADJACENT = re.compile(r"'((?:[^'\\]|\\.)*)'\s*\n\s*'((?:[^'\\]|\\.)*)'\s*:")


def maps_in(path):
    """يُرجع [(اسم الخريطة, [(مفتاح, قيمة), ...]), ...] بترتيب الورود."""
    with io.open(path, encoding='utf-8') as handle:
        text = handle.read()
    # **دمج النصوص المتجاورة أولاً** — وإلا فسد التحليل: مفتاح مبنيّ على سطرين
    # (`'أ'\n 'ب':`) كان يُقرأ مفتاحاً بقيمة **فارغة**، فيُبلَّغ عن عطل غير موجود.
    # (وهذا حدث فعلاً في أول تشغيل لهذه الأداة: «قيم فارغة: 1».)
    text = re.sub(r"'\s*\n\s*'", '', text)
    starts = [(m.start(), m.group(1)) for m in MAP_START.finditer(text)]
    result = []
    for index, (start, name) in enumerate(starts):
        end = starts[index + 1][0] if index + 1 < len(starts) else len(text)
        body = text[start:end]
        entries = [(m.group(1), m.group(2)) for m in ENTRY.finditer(body)]
        result.append((name, entries))
    return result


def audit_language(files):
    seen = {}          # مفتاح -> [أسماء الخرائط]
    empty = []         # (خريطة, مفتاح)
    total = 0
    for path in files:
        for name, entries in maps_in(path):
            for key, value in entries:
                total += 1
                seen.setdefault(key, []).append((name, value))
                if not value.strip():
                    empty.append((name, key))
    duplicates = {
        key: owners for key, owners in seen.items() if len(owners) > 1
    }
    # التكرار بقيمة **مختلفة** هو الخطر: أحدهم يفوز بترتيب النشر لا بالصواب.
    conflicting = {
        key: owners
        for key, owners in duplicates.items()
        if len({value for _, value in owners}) > 1
    }
    return total, duplicates, conflicting, empty


def main():
    problems = 0
    for language, filenames in (
        ('en', ['english.dart']),
        ('fr', ['french.dart']),
        ('es', ['spanish.dart']),
    ):
        files = [os.path.join(STRINGS_DIR, n) for n in filenames]
        total, duplicates, conflicting, empty = audit_language(files)
        print('=== %s : %d مدخلاً، %d مفتاحاً مكرّراً، %d منها بتعارض'
              % (language, total, len(duplicates), len(conflicting)))
        if conflicting:
            for key, owners in sorted(conflicting.items()):
                names = ', '.join(n for n, _ in owners)
                print('  «%s»  في: %s' % (key[:70], names))
                for name, value in owners:
                    print('      %-26s %r' % (name, value[:70]))
                print('      ⇒ الفائز: %r' % owners[-1][1][:70])
                problems += 1
        else:
            print('  مفاتيح بتعارض: لا شيء')
        if empty:
            print('  قيم فارغة: %d' % len(empty))
            for name, key in empty[:10]:
                print('    %s: «%s»' % (name, key[:60]))
            problems += len(empty)
        print('')
    return 1 if problems else 0


if __name__ == '__main__':
    sys.exit(main())
