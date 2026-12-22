#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""يُسقط حرّاس النصوص **بالطفرة** — فلا يبقى حارسٌ لم يُختبر قطّ.

## لماذا

الحارس الذي لم يُسقطه عطلٌ قطّ ليس حارساً: قد يكون أخضر لأنه **يعمل**،
وقد يكون أخضر لأنه **لا ينظر**. والاثنان يطبعان `[OK]` نفسه. والتمييز
بينهما لا يكون بقراءة كود الحارس — فالقارئ يرى ما يتوقّع رؤيته — بل
**بزرع العطل ورؤية الحارس يسقط**.

وهذا ليس ترفاً: حارسا النصوص في هذا المشروع كشف كلٌّ منهما عمى الآخر.
`audit_missing_keys` لا يرى نصًّا خارج `.text`، و`rps_strings_audit`
لا يرى وسيطاً شرطياً — وبالضبط بينهما مرّت ٦٢ نصّاً عربياً إلى الإصدار.

## الأنماط

| # | النمط | الحارس الذي يجب أن يسقط |
|---|---|---|
| ١ | نصّ عربي مكتوب مباشرةً في الواجهة | `rps_strings_audit` |
| ٢ | نصّ عربي داخل استيفاء بلا `.text` | `rps_strings_audit` |
| ٣ | استيفاء مدمج في قالب عربي بدل `{...}` | `audit_missing_keys` |
| ٤ | عربي داخل `.text` داخل استيفاء (**سليم**) | لا أحد — ضبط سالب |

**والنمط الرابع ليس زخرفاً:** لولاه لكان «نجاح» السكربت يعني فقط أن
الحارسين يصرخان على كل شيء — وهو أسوأ من غيابهما، لأنه يُفقد الثقة
فيهما فيُعطَّلان.

الاستعمال: python3 tool/falsify_strings_guards.py
"""
import io
import os
import subprocess
import sys

if hasattr(sys.stdout, 'reconfigure'):
    sys.stdout.reconfigure(encoding='utf-8')

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PROBE_DIR = os.path.join(
    ROOT, 'lib', 'src', 'features', 'games', 'imported', 'rock-paper-scissors')
PROBE = os.path.join(PROBE_DIR, '_guard_probe.dart')

GUARDS = (
    ('rps_strings_audit', os.path.join(ROOT, 'tool', 'rps_strings_audit.py')),
    ('audit_missing_keys', os.path.join(ROOT, 'tool', 'audit_missing_keys.py')),
)

HEADER = (
    '// ملف مزرعة اختبار — يكتبه tool/falsify_strings_guards.py ثم يحذفه.\n'
    '// لا يُستورد من أي موضع ولا يُرفع إلى الإصدار.\n\n'
)

PROBES = (
    {
        'title': 'نصّ عربي مكتوب مباشرةً في الواجهة',
        'code': "String probeDirect() => 'نصّ عربي حر مباشر';\n",
        'should_fail': ('rps_strings_audit',),
        'needle': 'نصّ عربي حر مباشر',
    },
    {
        'title': 'نصّ عربي داخل استيفاء بلا .text',
        'code': "String probeNested(bool flag) =>\n"
                "    '${flag ? 'نصّ داخل استيفاء' : 'بديل'}'\n"
                "    ' وذيل';\n",
        'should_fail': ('rps_strings_audit',),
        'needle': 'نصّ داخل استيفاء',
    },
    {
        'title': 'استيفاء مدمج في قالب عربي بدل {…}',
        'code': "class ProbeStrings {\n"
                "  String text(String value) => value;\n"
                "}\n\n"
                "String probeBaked(ProbeStrings strings, int round) =>\n"
                "    strings.text('الجولة $round، الجولات المتبقية ٣.');\n",
        'should_fail': ('audit_missing_keys',),
        'needle': 'الجولات المتبقية ٣',
    },
    {
        'title': 'عربي داخل .text داخل استيفاء (سليم — ضبط سالب)',
        'code': "class ProbeStringsOk {\n"
                "  String text(String value) => value;\n"
                "}\n\n"
                "String probeGood(ProbeStringsOk strings, bool flag) =>\n"
                "    '${flag ? strings.text('حجر') : ''}';\n",
        'should_fail': (),
        'needle': 'حجر',
    },
)


def write_probe(code):
    with io.open(PROBE, 'w', encoding='utf-8', newline='') as handle:
        handle.write(HEADER + code)


def remove_probe():
    if os.path.exists(PROBE):
        os.remove(PROBE)


def run_guard(script):
    """يعيد `(سقط؟, المخرَج)`. و«سقط» يعني رمز خروج غير صفري."""
    process = subprocess.run(
        [sys.executable, script],
        cwd=ROOT,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
    )
    output = process.stdout.decode('utf-8', 'replace')
    return process.returncode != 0, output


def main():
    print('=' * 68)
    print('  إسقاط حرّاس النصوص بالطفرة')
    print('=' * 68)
    print()

    if not os.path.isdir(PROBE_DIR):
        print('[FAIL] مجلد الزرع غير موجود: %s' % PROBE_DIR)
        return 1

    rows = []
    problems = []
    try:
        for probe in PROBES:
            write_probe(probe['code'])
            for name, script in GUARDS:
                fell, output = run_guard(script)
                expected = name in probe['should_fail']
                named = probe['needle'] in output
                if fell != expected:
                    problems.append(
                        'النمط «%s»: %s %s والمتوقّع %s'
                        % (probe['title'], name,
                           'سقط' if fell else 'مرّ',
                           'السقوط' if expected else 'المرور'))
                elif expected and not named:
                    problems.append(
                        'النمط «%s»: %s سقط لكنه لم يسمِّ النصّ المخالف'
                        % (probe['title'], name))
                rows.append((probe['title'], name, expected, fell, named,
                             fell == expected and (not expected or named)))
    finally:
        remove_probe()

    print('%-44s %-20s %-8s %-8s %s' % ('النمط', 'الحارس', 'متوقّع', 'الواقع', 'الحكم'))
    print('-' * 92)
    for title, name, expected, fell, _named, ok in rows:
        print('%-44s %-20s %-8s %-8s %s' % (
            title[:42],
            name,
            'سقوط' if expected else 'مرور',
            'سقط' if fell else 'مرّ',
            'OK' if ok else 'FAIL'))
    print()

    # الحالة النظيفة: بلا زرعة يجب أن يمرّ الحارسان. بدون هذا الفحص يصير
    # «سقوطهما على الزرعة» بلا معنى: حارس يسقط دائماً لا يميّز شيئاً.
    print('── الحالة النظيفة (بلا زرعة) ──')
    for name, script in GUARDS:
        fell, output = run_guard(script)
        status = 'سقط' if fell else 'مرّ'
        print('  %-20s %s' % (name, status))
        if fell:
            tail = [line for line in output.splitlines() if line.strip()][-6:]
            problems.append('الحارس %s يسقط على الكود السليم:' % name)
            for line in tail:
                print('      %s' % line)
    print()

    if problems:
        print('=' * 68)
        print('[FAIL] %d خللاً في الحرّاس:' % len(problems))
        for problem in problems:
            print('  • %s' % problem)
        print('=' * 68)
        return 1

    print('=' * 68)
    print('النتيجة: كل حارس يسقط على النمط الذي يملكه، ويمرّ على السليم.')
    print('=' * 68)
    return 0


if __name__ == '__main__':
    sys.exit(main())
