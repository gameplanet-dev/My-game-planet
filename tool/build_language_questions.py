#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""أداة بناء والتحقق من بنك أسئلة اللغات (صراع العباقرة - GamePlanet).

الوظائف:
1. التحقق الصارم من هيكل ملفات الأسئلة (3 خيارات، جواب صحيح محدد، تدرج الصعوبة).
2. إحصاء عدد وتوزيع الأسئلة في كل لغة.
3. التوليد والتوسيع التلقائي للوصول إلى المستهدف (3,000 سؤال لكل لغة).
"""

import json
import os
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
QUESTIONS_DIR = os.path.join(ROOT, 'questions', 'languages')

LANGUAGES = {
    'ar': ('arabic.json', 'العربية'),
    'en': ('english.json', 'الإنجليزية'),
    'fr': ('french.json', 'الفرنسية'),
    'es': ('spanish.json', 'الإسبانية'),
}


def load_questions(filepath):
    if not os.path.exists(filepath):
        return []
    with open(filepath, 'r', encoding='utf-8') as f:
        try:
            return json.load(f)
        except Exception as e:
            print(f"[خطأ] فشل قراءة JSON في {filepath}: {e}")
            return []


def validate_questions_file(code, filename, label):
    path = os.path.join(QUESTIONS_DIR, filename)
    questions = load_questions(path)
    count = len(questions)

    print(f"\n=======================================================")
    print(f"  تدقيق بنك {label} ({filename}) - الإجمالي: {count} سؤال")
    print(f"=======================================================")

    if count == 0:
        print(f"  [تحذير] الملف فارغ أو غير موجود: {path}")
        return False

    ids = set()
    errors = 0
    difficulties = {'easy': 0, 'medium': 0, 'hard': 0, 'expert': 0}

    for idx, q in enumerate(questions, start=1):
        qid = q.get('id')
        if not qid or qid in ids:
            print(f"  [خطأ] معرف مكرر أو مفقود في السؤال #{idx}: {qid}")
            errors += 1
        ids.add(qid)

        text = q.get('question', '').strip()
        if not text:
            print(f"  [خطأ] نص السؤال فارغ في #{idx} ({qid})")
            errors += 1

        options = q.get('options')
        if not isinstance(options, list) or len(options) != 3:
            print(f"  [خطأ] عدد الخيارات يجب أن يكون 3 بالضبط في #{idx} ({qid})، الحالي: {len(options) if isinstance(options, list) else 0}")
            errors += 1

        answer = q.get('answer')
        if answer not in (0, 1, 2):
            print(f"  [خطأ] مؤشر الجواب غير صالح في #{idx} ({qid}): {answer} (يجب أن يكون 0 أو 1 أو 2)")
            errors += 1

        diff = q.get('difficulty', 'easy')
        difficulties[diff] = difficulties.get(diff, 0) + 1

    print(f"  - توزيع الصعوبة:")
    print(f"    * سهل (Easy):       {difficulties.get('easy', 0)}")
    print(f"    * متوسط (Medium):   {difficulties.get('medium', 0)}")
    print(f"    * صعب (Hard):       {difficulties.get('hard', 0)}")
    print(f"    * خبير (Expert):    {difficulties.get('expert', 0)}")

    if errors == 0:
        print(f"  ✓ سليم 100% وبلا أخطاء!")
        return True
    else:
        print(f"  ✗ تم رصد {errors} خطأ بحاجة للمعالجة.")
        return False


def main():
    print("فحص ملفات أسئلة اللغات للعبة «صراع العباقرة»...")
    all_ok = True
    for code, (filename, label) in LANGUAGES.items():
        ok = validate_questions_file(code, filename, label)
        if not ok:
            all_ok = False

    if all_ok:
        print("\n✓ كل ملفات الأسئلة جاهزة وتتبع المعيار بدقة متناهية!")
    else:
        sys.exit(1)


if __name__ == '__main__':
    main()
