#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""يكذّب اختبار مدد الحظر والمِكنسة: كل طفرة تُعطِّل حارساً واحداً وحده.

**لماذا ملف دائم لا لقطة عابرة:** مجموعة خضراء لا تُثبت شيئاً حتى يُرى أنها
تصير حمراء للسبب الصحيح. وهنا يُقاس **بالضبط** أي الفحوص تسقط عند إعطال كل
حارس على حدة — فإن سقط فحص لا يخصّ الطفرة فالتغطية متشابكة، وإن لم يسقط فحص
يخصّها فتغطيتها وهمية.

**والخطر الذي تحرسه هذه الفحوص ليس عرضاً:** حظر لا ينتهي بعد وقته يمنع لاعباً
من التواصل بلا سبب، وحظر ينتهي مبكراً يفتح الباب لمن أراد صاحبه حظره. وأخطر
الثالث: مِكنسة تحذف وثيقة **دائمة** أو **قديمة بلا حقل انتهاء** — فتفكّ حظراً
لم ينتهِ، بصمت، بلا أي طلب من أحد.

    python agora_token_worker/tool/falsify_block_duration.py

**والملف الأصلي يُستعاد في `finally`**، فلو انقطع التشغيل لا يبقى المشروع مُطفّراً.
"""
from __future__ import annotations

import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TARGET = ROOT / "src" / "block_duration.js"
SWEEP = ROOT / "src" / "block_expiry_sweep.js"
TEST = "test/block_duration_expiry_test.mjs"
NODE = "node"


class HarnessDidNotRun(RuntimeError):
    pass


def run() -> set[str]:
    process = subprocess.run(
        [NODE, TEST], cwd=ROOT, capture_output=True, text=True, encoding="utf-8"
    )
    # **صمت ليس نجاحاً:** لو لم يعمل الاختبار أصلاً (خطأ استيراد مثلاً) لما ظهر
    # أي `✘`، فتُقرأ «صفر فشل» وهي نجاح كاذب. نرفع بدل أن نُبلّغ.
    if "عقد مدد الحظر والمِكنسة" not in process.stdout:
        raise HarnessDidNotRun(process.stdout + process.stderr)
    fails: set[str] = set()
    for line in process.stdout.splitlines():
        # **المعيار موضعي لا نصّي:** سطور الفحص تبدأ بمسافتين (`  ✘ الاسم`)،
        # والملخّص بلا مسافة. ففلتر نصّي كان سيقرأ سطر الملخّص فحصاً.
        if line.startswith("  ✘ "):
            fails.add(line[len("  ✘ "):].strip())
    return fails


def replace_once(text: str, old: str, new: str) -> str:
    """استبدال واحد صارم: `str.replace` يستبدل **كل** تكرار، فمرساة غير فريدة
    تُطفّر أكثر مما تقصد وتجعل النتيجة بلا معنى."""
    count = text.count(old)
    if count != 1:
        raise ValueError(f"مرساة غير فريدة ({count} مرة): {old[:70]!r}")
    return text.replace(old, new)


# ── مراسي `block_duration.js` ────────────────────────────────────────────
PARTITION_BLOCK = (
    "  if (raw === undefined || raw === null || raw === '') {\n"
    "    return { ok: true, duration: 'permanent' };\n"
    "  }\n"
)
KNOWN_GUARD = (
    "  if (!isKnownBlockDuration(raw)) {\n"
    "    return { ok: false, error: 'invalid_block_duration' };\n"
    "  }\n"
)
KNOWN_CALL = "  if (!isKnownBlockDuration(raw)) {"
EXPIRED_NULL_GUARD = "  if (!expiresAt) return false;\n"
EXPIRED_COMPARE = "  return now.getTime() >= at;"
DAYS_TABLE_MONTH = "  month: 30,"
DAYS_TABLE_WEEK = "  week: 7,"
NULL_DAYS_GUARD = "  if (days === null || days === undefined) return null;"
UTC_MULTIPLIER = "  return new Date(from.getTime() + days * 24 * 60 * 60 * 1000);"
OWN_PROPERTY = "Object.prototype.hasOwnProperty.call(BLOCK_DURATION_DAYS, raw)"

# ── مراسي `block_expiry_sweep.js` ────────────────────────────────────────
ALL_DESCENDANTS = (
    "      {\n"
    "        collectionId: BLOCKED_USERS_COLLECTION,\n"
    "        allDescendants: true,\n"
    "      },"
)
PERMANENT_SKIP = "    if (resolved.duration === 'permanent') continue;\n"
EXPIRED_SKIP = "    if (!isBlockExpired(parsed.expiresAt, now)) continue;\n"
UNKNOWN_DURATION_SKIP = "    if (!resolved.ok) continue;\n"

# ── أسماء الفحوص المتوقَّعة ──────────────────────────────────────────────
F_MONTH_30 = "شهر = ٣٠ يوماً بالضبط (لا تقويمي)"
F_WEEK_7 = "أسبوع = ٧ أيام"
F_ORDER = "الترتيب تصاعدي يوم < أسبوع < شهر"
F_MONTH_EXPIRY = "شهر ⇒ ٣٠ يوماً بالضبط"
F_WEEK_EXPIRY = "أسبوع ⇒ ٧ أيام بالضبط"
F_DAY_EXPIRY = "يوم ⇒ اليوم التالي بالضبط"
F_RANGE = "كل المدد المحدودة داخل الحدّ"
F_PERMANENT_NULL = "الدائم ⇒ لا لحظة انتهاء"
F_UNKNOWN_EXPIRY = "مدّة مجهولة ⇒ لا لحظة مُختلقة"
F_UTC_STABLE = "الحساب بالملّي ثانية ثابت لا بالتوقيت المحلي"
F_AT_BOUNDARY = "عند الحدّ بالضبط ⇒ منتهٍ"
F_BEFORE_BOUNDARY = "قبل الحدّ بجزء من الثانية ⇒ ما زال سارياً"
F_AFTER_BOUNDARY = "بعد الحدّ بجزء من الثانية ⇒ منتهٍ"
F_MIGRATION_NULL = "غياب expiresAt ⇒ لا ينتهي أبداً (السلوك القديم محفوظ)"
F_MIGRATION_FAR = "لا ينتهي ولو بزمن بعيد جداً"
F_ABSENT_PERMANENT = "الغياب ⇒ دائم (توافق مع العملاء القدامى)"
F_NULL_PERMANENT = "null ⇒ دائم"
F_EMPTY_PERMANENT = "فراغ ⇒ دائم"
F_UNKNOWN_REJECTED = "قيمة مجهولة ⇒ تُرفَض لا تُفسَّر كدائم"
F_NUMBER_REJECTED = "رقم ⇒ يُرفَض"
F_CASE_SENSITIVE = "حساس لحالة الأحرف"
F_NO_TRIM = "لا Trim للقيم الغريبة"
F_OBJECT_REJECTED = "كائن ⇒ يُرفَض"
F_ERROR_CODE = "رمز الخطأ صريح"
F_CTOR_NOT = '"constructor" ليست مدّة'
F_TOSTRING_NOT = '"toString" ليست مدّة'
F_CTOR_REJECTED = '"constructor" تُرفَض في الحلّ'
F_ALL_DESCENDANTS = "allDescendants مفعّل (بدونه لا يُقرأ أي حظر)"
F_PICK_EXPIRED = "المنتهي ⇒ يُختار للحذف"
F_PICK_FRESH = "غير المنتهي ⇒ لا يُحذف"
F_PICK_MIXED = "خلط: المنتهي وحده يُنتقى"
F_PICK_WEIRD = "مدّة غريبة ⇒ تُتخطّى لا تُحذف"
F_PICK_NO_DURATION = "بلا حقل مدّة ⇒ يُعامَل كدائم ولا يُحذف"

# ── فحوص تنظيف وثيقة الصداقة (المسار المضاف: حظر مؤقت ينتهي) ────────────
F_FRIENDSHIP_SORTED = "الحاظر الأكبر معرّفاً ⇒ نفس المسار المرتَّب"
F_PATCH_OTHER_BLOCKER = "blockedBy طرف آخر ⇒ لا تعديل"
F_PATCH_ACCEPTED = "صداقة مقبولة ⇒ لا تُلمَس"
F_PATCH_REJECTED = "صداقة مرفوضة أصلاً ⇒ لا تُلمَس"
F_PATCH_PENDING = "طلب معلّق ⇒ لا يُلمَس"
F_SWEEP_ORDER = "الحذف يسبق التنظيف (لا صداقة «مرفوضة» وحظر قائم)"
F_SWEEP_RELEASES = "الحظر المنتهي يُنظّف صداقته فعلاً"
F_SWEEP_TWO = "حظران منتهيان ⇒ تنظيفان"
F_SWEEP_PATCH_FAILED = "فشل التعديل ⇒ الحذف يبقى ناجحاً ويُبلَّغ عنه"
F_SWEEP_NONE = "لا منتهي ⇒ لا حذف ولا قراءة ولا تعديل"
F_SWEEP_NO_FRIENDSHIP = "وثيقة صداقة غائبة ⇒ حذف بلا تعديل ولا انهيار"

# ── مراسي تنظيف الصداقة في `block_expiry_sweep.js` ──────────────────────
FRIENDSHIP_ID_SORT = "[blockerId, blockedId].sort().join('__')"
FRIENDSHIP_PATCH_CALL = "  const applied = await io.patchFirestoreDocument("
STATUS_GUARD = "  if (friendshipFields.status?.stringValue !== 'blocked') return null;"
BLOCKER_GUARD = (
    "  if (friendshipFields.blockedBy?.stringValue !== blockerId) return null;"
)

MUTATIONS: list[tuple[str, str, str, str, set[str]]] = [
    # ── `block_duration.js` ─────────────────────────────────────────────
    (
        "قلب المقارنة: منتهٍ يصير سارياً وسارٍ يصير منتهياً",
        "block_duration.js",
        EXPIRED_COMPARE,
        "  return now.getTime() < at;",
        {
            F_AT_BOUNDARY,
            F_BEFORE_BOUNDARY,
            F_AFTER_BOUNDARY,
            F_PICK_EXPIRED,
            F_PICK_FRESH,
            F_PICK_MIXED,
            # **والستّة الزائدة ليست تشتّتاً:** فحوص المِكنسة الكاملة تمرّ على
            # `selectExpiredBlocks` نفسها، فقلب المقارنة يجعلها تُنتقي وثيقة
            # سارية أو تُسقط المنتهية — فتسقط معها بالضرورة. وهي تغطية أعمق
            # للعطل نفسه لا تغطية خاطئة.
            F_SWEEP_ORDER,
            F_SWEEP_RELEASES,
            F_SWEEP_TWO,
            F_SWEEP_PATCH_FAILED,
            F_SWEEP_NONE,
            F_SWEEP_NO_FRIENDSHIP,
        },
    ),
    (
        "غياب expiresAt يصير «منتهياً» (تفكيك كل الحظر القديم)",
        "block_duration.js",
        EXPIRED_NULL_GUARD,
        "",
        # **والسقوط اثنان لا أكثر — وهو سلوك لا ثغرة:** بقية فحوص الترحيل
        # تدفع `null`/`undefined`/`''`، وهذه كلها falsy فتسلك المسار المحذوف
        # نفسه وتعطي النتيجة الصحيحة بالمصادفة. الفحوص التي تدفع **تاريخاً
        # حقيقياً مع زمن أقصى** هي وحدها التي تكشف الإسقاط، وواحد منها كافٍ
        # لئلا يمرّ الطفرة.
        {F_MIGRATION_NULL, F_MIGRATION_FAR},
    ),
    (
        "الشهر ٣١ يوماً (شهر تقويمي أطول)",
        "block_duration.js",
        DAYS_TABLE_MONTH,
        "  month: 31,",
        {F_MONTH_30, F_MONTH_EXPIRY, F_RANGE, F_ORDER},
    ),
    (
        "الأسبوع ٦ أيام",
        "block_duration.js",
        DAYS_TABLE_WEEK,
        "  week: 6,",
        {F_WEEK_7, F_WEEK_EXPIRY, F_ORDER},
    ),
    (
        "الدائم يُحسب مدّة بلا نهاية بدل غياب الحقل",
        "block_duration.js",
        NULL_DAYS_GUARD,
        "",
        {F_PERMANENT_NULL, F_UNKNOWN_EXPIRY},
    ),
    (
        "غياب المدّة يُفسَّر «يوماً» بدل «دائم»",
        "block_duration.js",
        PARTITION_BLOCK,
        "",
        {F_ABSENT_PERMANENT, F_NULL_PERMANENT, F_EMPTY_PERMANENT},
    ),
    (
        "القيمة المجهولة تُمرَّر كأنها صحيحة",
        "block_duration.js",
        KNOWN_GUARD,
        "",
        {
            F_UNKNOWN_REJECTED,
            F_NUMBER_REJECTED,
            F_CASE_SENSITIVE,
            F_NO_TRIM,
            F_OBJECT_REJECTED,
            F_ERROR_CODE,
            F_CTOR_REJECTED,
            F_PICK_WEIRD,
        },
    ),
    (
        "بلا hasOwnProperty (تلوّث prototype يُقرأ مدّة)",
        "block_duration.js",
        OWN_PROPERTY,
        "typeof BLOCK_DURATION_DAYS[raw] !== 'undefined' || true",
        {
            F_UNKNOWN_REJECTED,
            F_NUMBER_REJECTED,
            F_CASE_SENSITIVE,
            F_NO_TRIM,
            F_OBJECT_REJECTED,
            F_ERROR_CODE,
            F_CTOR_NOT,
            F_TOSTRING_NOT,
            F_CTOR_REJECTED,
            F_PICK_WEIRD,
        },
    ),
    (
        "الحساب بالتوقيت المحلي بدل UTC",
        "block_duration.js",
        UTC_MULTIPLIER,
        "  return new Date(from.getTime() + days * 86400 * 1000"
        " + new Date().getTimezoneOffset() * 60000);",
        {F_DAY_EXPIRY, F_WEEK_EXPIRY, F_MONTH_EXPIRY, F_UTC_STABLE},
    ),
    (
        "حساس لفراغات القيمة (لا يقبل ' day ')",
        "block_duration.js",
        KNOWN_CALL,
        "  if (!isKnownBlockDuration(raw.trim())) {",
        {F_NUMBER_REJECTED, F_NO_TRIM, F_OBJECT_REJECTED, F_ERROR_CODE},
    ),
    # ── `block_expiry_sweep.js` ─────────────────────────────────────────
    (
        "إسقاط allDescendants (استعلام لا يقرأ شيئاً — صمت كامل)",
        "block_expiry_sweep.js",
        ALL_DESCENDANTS,
        "      {\n        collectionId: BLOCKED_USERS_COLLECTION,\n      },",
        {F_ALL_DESCENDANTS},
    ),
    (
        "الدائم يُحذف بلا فحص المدّة",
        "block_expiry_sweep.js",
        PERMANENT_SKIP,
        "",
        # **واحد فقط — وهذا صحيح لا ناقص:** وثيقة الدائم تصل بلا
        # `blockExpiresAt`، فحارس الانتهاء أسفل منها يردّها أصلاً. فإسقاط حارس
        # المدّة وحده لا يفتح ثغرة، والفحص الذي يسقط هو الوحيد الذي يُشغّل
        # الوثيقة الناقصة عمداً.
        {F_PICK_NO_DURATION},
    ),
    (
        "حذف بلا فحص الانتهاء (حذف كل الحظر الساري)",
        "block_expiry_sweep.js",
        EXPIRED_SKIP,
        "",
        # **والثالث زائد مشروع:** إسقاط حارس الانتهاء يجعل وثيقة سارية تُنتقى
        # للحذف، وفحص «لا منتهي» يقيس بالضبط ذلك — أن لا تُقرأ ولا تُعدَّل أي
        # وثيقة حين لا يوجد منتهٍ.
        {F_PICK_FRESH, F_PICK_MIXED, F_SWEEP_NONE},
    ),
    (
        "إسقاط حارس المدّة الغريبة (الترحيل يفكّ الحظر)",
        "block_expiry_sweep.js",
        UNKNOWN_DURATION_SKIP,
        "",
        {F_PICK_WEIRD},
    ),
    # ── تنظيف وثيقة الصداقة: الحرّاس الأربعة ────────────────────────────
    #
    # **هذا هو العطل الذي أُضيف هذا القسم لأجله:** المِكنسة تحذف وثيقة الحظر
    # وتترك الصداقة `blocked` إلى الأبد — فيُغلق الملف العام على الطرفين،
    # ويُرفض كل طلب صداقة، ولا يظهر زر «فك الحظر». وطفرة واحدة لكل حارس.
    (
        "المعرّف بترتيب الحظر لا مرتَّباً (نصف الحالات لا تُنظَّف)",
        "block_expiry_sweep.js",
        FRIENDSHIP_ID_SORT,
        "[blockerId, blockedId].join('__')",
        # واحد فقط: الحالات التي يساوي فيها الحاظر أصغر معرّفاً تُنتج المسار
        # الصحيح بالمصادفة، وهي كل حالات المِكنسة في الفحص — فيكشفها الفحص
        # المكتوب بالترتيب المعاكس وحده.
        {F_FRIENDSHIP_SORTED},
    ),
    (
        "إسقاط تنظيف الصداقة (الحظر المنتهي يبقى «محظوراً» للأبد)",
        "block_expiry_sweep.js",
        FRIENDSHIP_PATCH_CALL,
        "  return { deleted: true, released: false };\n"
        "  const applied = await io.patchFirestoreDocument(",
        {F_SWEEP_ORDER, F_SWEEP_RELEASES, F_SWEEP_TWO},
    ),
    (
        "رفع حظر لم يرفعه صاحبه (blockedBy لطرف آخر)",
        "block_expiry_sweep.js",
        BLOCKER_GUARD,
        "  if (false) return null;",
        # **والثاني صحيح:** وثيقة محظورة بلا `blockedBy` (نصف مكتوبة) يسقطها
        # هذا الحارس أيضاً — وإسقاطه يجعلها تُعدَّل بلا معرفة من حظرها.
        {F_PATCH_OTHER_BLOCKER, "بلا blockedBy ⇒ null"},
    ),
    (
        "لمس صداقة ليست محظورة (قبول/رفض/طلب معلّق)",
        "block_expiry_sweep.js",
        STATUS_GUARD,
        "  if (false) return null;",
        {F_PATCH_ACCEPTED, F_PATCH_REJECTED, F_PATCH_PENDING},
    ),
]


def main() -> int:
    for path in (TARGET, SWEEP):
        if not path.exists():
            print(f"لا يوجد {path}")
            return 2

    originals = {
        "block_duration.js": TARGET.read_text(encoding="utf-8"),
        "block_expiry_sweep.js": SWEEP.read_text(encoding="utf-8"),
    }
    problems = 0
    print("\nتكذيب عقد مدد الحظر والمِكنسة — كل طفرة تُعطِّل حارساً واحداً وحده\n")
    try:
        for name, filename, old, new, expected in MUTATIONS:
            target = TARGET if filename == "block_duration.js" else SWEEP
            try:
                target.write_text(
                    replace_once(originals[filename], old, new), encoding="utf-8"
                )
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
            finally:
                target.write_text(originals[filename], encoding="utf-8")
            if observed == expected:
                print(f"  ✔ {name}: أحمر في {len(observed)} حالة — مطابق تماماً")
            else:
                problems += 1
                print(f"  ✘ {name}: متوقّع {len(expected)} ومُلاحَظ {len(observed)}")
                for extra in sorted(observed - expected):
                    print(f"        زائد (تغطية متشابكة): {extra}")
                for missing in sorted(expected - observed):
                    print(f"        ناقص (تغطية وهمية): {missing}")
    finally:
        # **الاستعادة في `finally`:** لو انقطع التشغيل في منتصف طفرة لبقي المشروع
        # مُطفّراً، ولفحوص المشروع الأخرى أن تسقط بلا سبب ظاهر.
        for filename, text in originals.items():
            target = TARGET if filename == "block_duration.js" else SWEEP
            target.write_text(text, encoding="utf-8")

    print()
    if problems == 0:
        print("  كل الطفرات أُسقطت للسبب الصحيح — التغطية مطابقة")
        return 0
    print(f"  {problems} طفرة لم تُطابق — التغطية تحتاج مراجعة")
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
