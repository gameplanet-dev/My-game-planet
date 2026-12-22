#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""يكذّب عقد حذف المحادثة: كل طفرة تُعطِّل حارساً واحداً وحده.

**لماذا ملف دائم لا لقطة عابرة:** مجموعة خضراء لا تُثبت شيئاً حتى يُرى أنها
تصير حمراء **للسبب الصحيح**. وهنا يُقاس بالضبط أي الفحوص تسقط عند إعطال كل
حارس على حدة — فإن سقط فحص لا يخصّ الطفرة فالتغطية متشابكة، وإن لم يسقط فحص
يخصّها فتغطيتها وهمية.

ويُطفَّر ملفّان: القرار الخالص (`conversation_cleanup.js`) والربط
(`social_moderation.js`) — لأن قراراً صحيحاً لا يُنادَى عليه في الترتيب الصحيح
عطلٌ لا يظهر في اختبار القرار.

    python agora_token_worker/tool/falsify_conversation_cleanup.py

**والملفّان يُستعادان في `finally`، مع التحقق من بصمة SHA-256** — فالكتابة
النصّية بأسطر عالمية تُحوّل CRLF→LF بصمت، ويظل المحتوى المنطقي سليماً فتمرّ كل
الفحوص ويبقى تغيير غير مقصود في الشجرة.
"""
from __future__ import annotations

import hashlib
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CLEANUP = ROOT / "src" / "conversation_cleanup.js"
MODERATION = ROOT / "src" / "social_moderation.js"
NODE = "node"

PURE_TEST = "test/conversation_cleanup_test.mjs"
FLOW_TEST = "test/conversation_delete_flow_test.mjs"

# أسماء الحالات كما تطبعها الفحوص، موسومة بملفها لأن الاسمين قد يتشابهان.
PURE = "خالص"
FLOW = "تدفّق"

CASE_EMPTIED = "حذف النوع الأخير ⇒ حذف الوثيقة مع قفل وإعادة عدّ"
CASE_SWEEP = "حارس تركيبي: لا حذف لوثيقة في المسار المفلتر بلا قفل"
CASE_FULL = "المسار الكامل ⇒ حذف الوثيقة، بلا قفل ثانٍ ولا إعادة عدّ"
CASE_FULL_NO_COUNT = "المسار الكامل لا يُسأل عن الباقي (لا يُبقي شيئاً أصلاً)"
CASE_NO_FILTER = "filterType غائب ⇒ يُعامل كمسار كامل لا كمفلتر"
CASE_NUMERIC_ORDER = "الترتيب بالأرقام لا بالنصّ (فخّ أجزاء الثانية)"

FLOW_TEXT_ONLY = "حذف الكتابية وحدها وقد أفرغت المحادثة ⇒ الوثيقة تُحذف"
FLOW_VOICE_REMAINS = "حذف الكتابية والصوتية باقية ⇒ الوثيقة تبقى ومعاينتها تُصحَّح"
FLOW_PREVIEW_TWO = "المعاينة تُبقي أحدث اثنتين من الباقي، من الأحدث"
FLOW_SEQUENTIAL = "حذف النوعين تباعاً ⇒ الطرف يختفي عند حذف النوع الأخير"
FLOW_FULL = "deleteConversation الكامل ⇒ الرسائل والوثيقة، والقفل قبل الحذف"
FLOW_LATE_MID = "رسالة تصل أثناء حذف الرسائل ⇒ لا حذف للوثيقة ولا قفل"
FLOW_LATE_BEFORE = "رسالة تسبق القفل ⇒ لا حذف للوثيقة وتُفتح المحادثة"
FLOW_NO_LOCK = "محادثة مقفلة لم تُحذف ⇒ لا تبقى مقفلة صامتة"


class HarnessDidNotRun(RuntimeError):
    """لا يجوز أن يُفسَّر «لم يعمل الفحص» بأنه «صفر فشل»."""


def run_test(relative: str, marker: str, tag: str) -> set[str]:
    process = subprocess.run(
        [NODE, relative], cwd=ROOT, capture_output=True, text=True, encoding="utf-8"
    )
    if marker not in process.stdout:
        raise HarnessDidNotRun(process.stdout + process.stderr)
    fails: set[str] = set()
    for line in process.stdout.splitlines():
        # **المعيار موضعي لا نصّي:** سطور الفحص تبدأ بمسافتين، وسطر الملخّص
        # بلا مسافة. ولو فلترنا بنصّ «فشل» لأسقطنا الحالات التي في أسمائها
        # «فشل» فقُرئ سقوطها نجاحاً.
        if line.startswith("  ✘ "):
            fails.add(f"{tag}: {line[len('  ✘ '):].strip()}")
    return fails


def run() -> set[str]:
    return run_test(PURE_TEST, "عقد مصير وثيقة المحادثة", PURE) | run_test(
        FLOW_TEST, "عقد حذف المحادثة", FLOW
    )


def replace_once(text: str, old: str, new: str) -> str:
    """استبدال واحد صارم: `str.replace` يستبدل كل تكرار، فمرساة غير فريدة
    تُطفّر أكثر مما تقصد وتجعل النتيجة بلا معنى."""
    count = text.count(old)
    if count != 1:
        raise ValueError(f"مرساة غير فريدة ({count} مرة): {old[:70]!r}")
    return text.replace(old, new)


# جسم الفرع المفلتر حين تُفرَّغ المحادثة — وهو موضع الطفرة الأشهر.
FILTERED_EMPTY_PLAN = """  return {
    deleteDocument: true,
    closeBeforeDelete: true,
    recheckAfterClose: true,
  };
"""
FULL_PLAN = """    return {
      deleteDocument: true,
      closeBeforeDelete: false,
      recheckAfterClose: false,
    };
"""

MUTATIONS: list[tuple[str, Path, tuple[str, str], set[str]]] = [
    (
        "إسقاط حذف الوثيقة في المسار المفلتر (العطل الأصلي: الطرف يبقى في القائمة)",
        CLEANUP,
        (
            FILTERED_EMPTY_PLAN,
            FILTERED_EMPTY_PLAN.replace("deleteDocument: true", "deleteDocument: false"),
        ),
        {
            f"{PURE}: {CASE_EMPTIED}",
            f"{PURE}: {CASE_SWEEP}",
            f"{FLOW}: {FLOW_TEXT_ONLY}",
            f"{FLOW}: {FLOW_SEQUENTIAL}",
            f"{FLOW}: {FLOW_LATE_BEFORE}",
        },
    ),
    (
        "إسقاط إعادة العدّ بعد القفل (رسالة سبقت القفل تُيتَّم)",
        CLEANUP,
        (
            FILTERED_EMPTY_PLAN,
            FILTERED_EMPTY_PLAN.replace("recheckAfterClose: true", "recheckAfterClose: false"),
        ),
        {
            f"{PURE}: {CASE_EMPTIED}",
            f"{PURE}: {CASE_SWEEP}",
            f"{FLOW}: {FLOW_LATE_BEFORE}",
        },
    ),
    (
        "إسقاط القفل قبل الحذف (نافذة تدخل فيها رسالة بين الحذف وحذف الوثيقة)",
        CLEANUP,
        (
            FILTERED_EMPTY_PLAN,
            FILTERED_EMPTY_PLAN.replace("closeBeforeDelete: true", "closeBeforeDelete: false"),
        ),
        {
            f"{PURE}: {CASE_EMPTIED}",
            f"{PURE}: {CASE_SWEEP}",
            f"{FLOW}: {FLOW_LATE_BEFORE}",
        },
    ),
    (
        "إسقاط حذف الوثيقة في المسار الكامل",
        CLEANUP,
        (
            FULL_PLAN,
            FULL_PLAN.replace("deleteDocument: true", "deleteDocument: false", 1),
        ),
        {
            f"{PURE}: {CASE_FULL}",
            f"{PURE}: {CASE_FULL_NO_COUNT}",
            f"{PURE}: {CASE_NO_FILTER}",
            f"{FLOW}: {FLOW_FULL}",
        },
    ),
    (
        "إهمال عدّ ما بقي بعد الحذف (قفل عابر على محادثة لن تُحذف)",
        MODERATION,
        (
            "    remainingMessages = remaining.count;",
            "    remainingMessages = 0;",
        ),
        # ثلاث حالات لا واحدة — وهي **خاصية واحدة من ثلاث زوايا**: «لا قفل على
        # محادثة لن تُحذف». فالثانية والثالثة تسقطان لأن إعادة الفتح تكتب
        # `closed: false` فيصير الحقل موجوداً، والفحص يطلبه غائباً. وليست
        # تغطية متشابكة: كل حالة تُثبت الغياب من مسار مختلف (عدّ صفري كاذب،
        # رسالة واصلة أثناء الحذف، حذف نوع وبقاء الآخر).
        #
        # والرابعة نتيجة حقيقية لا تشابكاً: القفل الكاذب يُتبعه إعادة عدّ تجد
        # رسائل فتتخلى عن الحذف وتُعيد الفتح — **وتتخطى تصحيح المعاينة** معه
        # (قرار مقصود: المعاينة المكتوبة عند وصول الرسالة أحدث مما نحسبه).
        # فسقوط فحص المعاينة هنا يوثّق ذلك السلوك لا يعيب التغطية.
        {
            f"{FLOW}: {FLOW_VOICE_REMAINS}",
            f"{FLOW}: {FLOW_LATE_MID}",
            f"{FLOW}: {FLOW_NO_LOCK}",
            f"{FLOW}: {FLOW_PREVIEW_TWO}",
        },
    ),
    (
        "إسقاط تصحيح المعاينة (القائمة تعرض رسائل محذوفة)",
        MODERATION,
        (
            "    const refreshed = await refreshConversationPreview(\n"
            "      env,\n"
            "      conversationPath,\n"
            "      survivors,\n"
            "    );",
            "    const refreshed = { configured: true, ok: true };",
        ),
        {f"{FLOW}: {FLOW_VOICE_REMAINS}", f"{FLOW}: {FLOW_PREVIEW_TWO}"},
    ),
    (
        "ترتيب المعاينة بالمقارنة النصّية بدل الأرقام (فخّ أجزاء الثانية)",
        CLEANUP,
        (
            "    .sort((first, second) => (second.sentAtMs || 0) - (first.sentAtMs || 0))",
            "    .sort((first, second) => (second.sentAt || '').localeCompare(first.sentAt || ''))",
        ),
        {f"{PURE}: {CASE_NUMERIC_ORDER}"},
    ),
]


def digest(path: Path) -> str:
    return hashlib.sha256(path.read_bytes()).hexdigest()


def main() -> int:
    for path in (CLEANUP, MODERATION):
        if not path.exists():
            print(f"لا يوجد {path}")
            return 2

    originals = {
        path: (path.read_bytes(), digest(path)) for path in (CLEANUP, MODERATION)
    }
    problems = 0
    print("\nتكذيب عقد حذف المحادثة — كل طفرة تُعطِّل حارساً واحداً وحده\n")
    try:
        for name, path, (old, new), expected in MUTATIONS:
            # **بايتات لا نصّ:** الكتابة النصّية بأسطر عالمية تُحوّل CRLF→LF
            # بصمت. فنُبقي الأسطر كما هي ونستبدل على البايتات مباشرة.
            raw = originals[path][0]
            try:
                mutated = replace_once(
                    raw.decode("utf-8").replace("\r\n", "\n"), old, new
                ).replace("\n", "\r\n").encode("utf-8")
            except ValueError as error:
                problems += 1
                print(f"  ! {name}: طفرة غير صالحة — {error}")
                continue
            path.write_bytes(mutated)
            try:
                observed = run()
            except HarnessDidNotRun as error:
                problems += 1
                print(f"  ! {name}: الفحص لم يعمل — لا تُقرأ النتيجة كنجاح\n{error}")
                continue
            finally:
                path.write_bytes(raw)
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
        for path, (raw, before) in originals.items():
            path.write_bytes(raw)
            after = digest(path)
            status = "مطابقة" if after == before else "**مختلفة — تحقّق يدوياً**"
            print(f"(استُعيد {path.name}: SHA-256 {status})")

    print(f"\nالنتيجة: {'كل الطفرات مطابقة' if problems == 0 else f'{problems} طفرة غير مطابقة'}")
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
