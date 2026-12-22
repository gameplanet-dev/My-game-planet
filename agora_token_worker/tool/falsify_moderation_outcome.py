#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""يكذّب اختبار عقد أثر الجهاز: كل طفرة تُعطِّل إصلاحاً واحداً وحده.

**لماذا ملف دائم لا لقطة عابرة:** مجموعة خضراء لا تُثبت شيئاً حتى يُرى أنها
تصير حمراء للسبب الصحيح. وهنا يُقاس **بالضبط** أي الفحوص تسقط عند إعطال كل
حارس على حدة — فإن سقط فحص لا يخصّ الطفرة فالتغطية متشابكة، وإن لم يسقط فحص
يخصّها فتغطيتها وهمية.

    python agora_token_worker/tool/falsify_moderation_outcome.py

**والملف الأصلي يُستعاد في `finally`**، فلو انقطع التشغيل لا يبقى المشروع مُطفّراً.
"""
from __future__ import annotations

import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TARGET = ROOT / "src" / "moderation_outcome.js"
TEST = "test/moderation_outcome_test.mjs"
NODE = "node"


def run() -> set[str]:
    process = subprocess.run(
        [NODE, TEST], cwd=ROOT, capture_output=True, text=True, encoding="utf-8"
    )
    # **صمت ليس نجاحاً:** لو لم يعمل الاختبار أصلاً (خطأ استيراد مثلاً) لما ظهر
    # أي `✘`، فتُقرأ «صفر فشل» وهي نجاح كاذب. نرفع بدل أن نُبلّغ.
    if "عقد أثر الإجراء" not in process.stdout:
        raise HarnessDidNotRun(process.stdout + process.stderr)
    fails: set[str] = set()
    for line in process.stdout.splitlines():
        # **المعيار موضعي لا نصّي:** سطور الفحص تبدأ بمسافتين (`  ✘ الاسم`)،
        # وسطر الملخّص بلا مسافة. وكان الفلتر يستثني كل سطر يحتوي «فشل» ليُسقط
        # الملخّص — فأوقع حالة اسمها «... على فشل الكتابة» وقرأ سقوطها نجاحاً.
        # أي أن الفلتر كان يُخفي الفشل الذي جاء يبحث عنه.
        if line.startswith("  ✘ "):
            fails.add(line[len("  ✘ "):].strip())
    return fails


class HarnessDidNotRun(RuntimeError):
    pass


def replace_once(text: str, old: str, new: str) -> str:
    """استبدال واحد صارم: `str.replace` يستبدل **كل** تكرار، فمرساة غير فريدة
    تُطفّر أكثر مما تقصد وتجعل النتيجة بلا معنى."""
    count = text.count(old)
    if count != 1:
        raise ValueError(f"مرساة غير فريدة ({count} مرة): {old[:70]!r}")
    return text.replace(old, new)


FINGERPRINT_BLOCK = (
    "  // حساب لم يفتح التطبيق منذ إضافة الحقل (أو لم يُكمل ملفه فلا وثيقة له):\n"
    "  // لا بصمة ⇒ لا يمكن حظر جهازه ولا رفع الحظر عنه.\n"
    "  if (!fingerprint) {\n"
    "    return { applied: false, reason: 'no_fingerprint' };\n"
    "  }\n"
)
WRITE_BLOCK = (
    "  // Firestore رفض الكتابة (أو الحذف). و`deleteFirestoreDocument` يعدّ 404 نجاحاً\n"
    "  // لأن حذف ما ليس موجوداً نتيجة صحيحة، فلا يصل هنا إلا فشل حقيقي.\n"
    "  if (!writeOk) {\n"
    "    return { applied: false, reason: 'write_failed' };\n"
    "  }\n"
)
DOCUMENT_BLOCK = (
    "  if (!userDocumentOk) {\n"
    "    return { applied: false, reason: 'user_document_unreadable' };\n"
    "  }\n"
)

CASE_NO_FINGERPRINT = "لا بصمة على الوثيقة ⇒ لم يُطبَّق والسبب no_fingerprint"
CASE_UNREADABLE = "الوثيقة غير مقروءة ⇒ سبب مختلف عن غياب البصمة"
CASE_WRITE_FAILED = "Firestore رفض الكتابة ⇒ write_failed لا نجاح صامت"
CASE_MISSING_FINGERPRINT_ALONE = "بصمة غائبة ⇒ لا تطبيق مهما كانت writeOk (حارس ترتيب الفحوص)"
CASE_ANY_FAILURE = "كل مسار غير ناجح يُبلّغ false ولا يعيد applied صامتاً"
CASE_NON_BOOLEAN = "القيم غير المنطقية لا تُنتج نجاحاً"

MUTATIONS: list[tuple[str, tuple[str, str], set[str]]] = [
    (
        "إسقاط فحص writeOk (نجاح صامت عند فشل الكتابة)",
        ("  if (!writeOk) {\n    return { applied: false, reason: 'write_failed' };\n  }\n", ""),
        {CASE_WRITE_FAILED, CASE_ANY_FAILURE, CASE_NON_BOOLEAN},
    ),
    (
        "إسقاط فحص البصمة (يدّعي تطبيقاً بلا بصمة)",
        (FINGERPRINT_BLOCK, ""),
        {CASE_NO_FINGERPRINT, CASE_MISSING_FINGERPRINT_ALONE},
    ),
    (
        "إسقاط فحص الوثيقة (يخلط «لا أعرف» بـ«لا بصمة»)",
        (DOCUMENT_BLOCK, ""),
        {CASE_UNREADABLE},
    ),
    (
        # الحالة الثانية لا تسقط هنا: هي تدفع `writeOk: true` فيمرّ إلى فحص
        # البصمة ويُجيب صحيحاً — وهذا مقصود، لأنها تحرس **المنع** لا **الترتيب**.
        "قلب الترتيب: writeOk قبل البصمة",
        (FINGERPRINT_BLOCK + WRITE_BLOCK, WRITE_BLOCK + FINGERPRINT_BLOCK),
        {CASE_NO_FINGERPRINT},
    ),
]


def main() -> int:
    if not TARGET.exists():
        print(f"لا يوجد {TARGET}")
        return 2

    original = TARGET.read_text(encoding="utf-8")
    problems = 0
    print("\nتكذيب عقد أثر الجهاز — كل طفرة تُعطِّل إصلاحاً واحداً وحده\n")
    try:
        for name, (old, new), expected in MUTATIONS:
            try:
                TARGET.write_text(replace_once(original, old, new), encoding="utf-8")
            except ValueError as error:
                problems += 1
                print(f"  ! {name}: طفرة غير صالحة — {error}")
                continue
            try:
                observed = run()
            except HarnessDidNotRun as error:
                problems += 1
                print(f"  ! {name}: الاختبار لم يعمل — لا تُقرأ النتيجة كنجاح\n{error}")
                continue
            if observed == expected:
                print(f"  ✔ {name}: أحمر في {len(observed)} حالة — مطابق تماماً")
            else:
                problems += 1
                print(f"  ✘ {name}: متوقّع {len(expected)} ومُلاحَظ {len(observed)}")
                for extra in sorted(observed - expected):
                    print(f"        زائد (تغطية متشابكة): {extra}")
                for missing in sorted(expected - observed):
                    print(f"        ناقص (تغطية وهمية):   {missing}")
    finally:
        TARGET.write_text(original, encoding="utf-8")
        print("\n(استُعيد الملف الأصلي)")

    print(f"\nالنتيجة: {'كل الطفرات مطابقة' if problems == 0 else f'{problems} طفرة غير مطابقة'}")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
