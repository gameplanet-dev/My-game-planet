# -*- coding: utf-8 -*-
"""يعيد النصّ العربي المفسود بتمريره عبر CP1256، ويعيد كتابة الملف UTF-8 سليماً.

**لماذا مقطعاً مقطعاً لا الملف كلّه؟** لأن الملف يحمل أيضاً تعديلات سليمة
(`barrierDismissible: false`) — وتمرير الملف كلّه عبر العكس قد يُفسد ما سلم.
فنعالج **مقاطع غير ASCII** فقط، ونتحقّق بعدها بالمقارنة مع `HEAD`.

الاستعمال:
  python tool/repair_cp1256_mojibake.py --dry   # يكتب إلى مجلد مؤقت
  python tool/repair_cp1256_mojibake.py         # يكتب إلى الملفات
"""
import io
import os
import re
import sys

NON_ASCII_RUN = re.compile(r'[^\x00-\x7F]+')
ARABIC = re.compile(r'[\u0600-\u06FF]')


def reverse(run: str):
    try:
        raw = run.encode('cp1256')
    except UnicodeEncodeError:
        return None
    try:
        fixed = raw.decode('utf-8')
    except UnicodeDecodeError:
        return None
    if fixed == run or not fixed.strip():
        return None
    return fixed


def repair_text(text: str):
    """يُرجع (النصّ المصحَّح، عدد المقاطع المصحَّحة، المقاطع التي فشلت)."""
    failures = []

    def replace(match):
        run = match.group(0)
        fixed = reverse(run)
        if fixed is None:
            # فشل العكس ⇒ ليس مشوَّهاً (النصّ العربي السليم يفشل هنا) ⇒ لا نلمسه.
            failures.append(run)
            return run
        # **ولا نشترط وجود العربية في النتيجة**: الشرط السابق أسقط ترقيم
        # مشوَّهاً بلا عربية في طرفيه (`â€”` ← `—`، `â€¢` ← `•`)، فبقي
        # مشوَّهاً في الملف بعد «إصلاح» قال إنه نجح. نجاح العكس وحده هو الحكم.
        return fixed

    return NON_ASCII_RUN.sub(replace, text), failures


def main(argv):
    dry = '--dry' in argv
    paths = [a for a in argv if not a.startswith('--')]
    outdir = '.backup-mojibake-20260920/repaired'
    if dry:
        os.makedirs(outdir, exist_ok=True)

    for path in paths:
        with io.open(path, encoding='utf-8', newline='') as handle:
            text = handle.read()
        # علامة الترتيب (BOM) في أول الملف أثرٌ من الحفظ الفاسد: تُنزع.
        had_bom = text.startswith('\ufeff')
        if had_bom:
            text = text[1:]
        fixed, failures = repair_text(text)
        target = os.path.join(outdir, os.path.basename(path)) if dry else path
        with io.open(target, 'w', encoding='utf-8', newline='') as handle:
            handle.write(fixed)
        print('%s -> %s  (BOM=%s, فشل=%d)'
              % (path, target, had_bom, len(failures)))
        for run in failures[:10]:
            print('    لم يُفكّ: %r' % run)


if __name__ == '__main__':
    main(sys.argv[1:])
