"""فحص ترجمات نافذة انتظار دقّ الباب في اللغات الثلاث.

**لماذا سكربت مستقل مع أن الفحص موجود في `flutter test`؟** لأن الاختبار في
`test/knock_wait_dialog_contract_test.dart` يحتاج محرّك ودجات كاملاً، فيغرق
سطر الفشل بين مخرجات عشرات الملفات. وفحص الترجمة **لا يحتاج محرّك ودجات
إطلاقاً**: هو قراءة ملفات نصية والتأكد من ثلاث خصائص. فالمدقّق المستقل يعطي
سطراً واحداً يسمّي العبارة المكسورة.

(كان السبب أولاً أن `flutter test` لا يعمل في بيئة التطوير — وقد صُلح ذلك،
راجع `docs/تشغيل_الاختبارات_على_Windows.md`. فبقي السكربت لوضوح مخرجاته.)

الاختبار نفسه موجود في `test/knock_wait_dialog_contract_test.dart`.

الاستخدام:
    python tool/check_knock_wait_strings.py
"""

import io
import re
import sys

CATALOG_FILES = {
    "en": ("english", "lib/src/core/l10n/strings/english.dart"),
    "fr": ("french", "lib/src/core/l10n/strings/french.dart"),
    "es": ("spanish", "lib/src/core/l10n/strings/spanish.dart"),
}

# المفاتيح العربية كما تُستعمل حرفياً في `knock_wait_dialog.dart`.
EXPECTED_KEYS = [
    "انتظار فتح الباب",
    "يرجى البقاء في هذه النافذة ريثما يفتح لك الباب.\n"
    "تغلق النافذة تلقائياً عند فتح الباب أو رفض الطلب أو انتهاء دقيقتين.",
    "يرجى البقاء في هذه النافذة ريثما يفتح لك الباب. يمكنك الإلغاء في أي وقت.",
    "بانتظار رد {name}…",
    "تم فتح الباب. دخلت الغرفة.",
    "رفض مالك الغرفة طلب الدخول.",
    "انتهت مدة الانتظار دون رد من المالك.",
    "أُلغيت متابعة انتظار فتح الباب.",
]

ARABIC = re.compile(r"[\u0600-\u06FF]")
PLACEHOLDER = re.compile(r"\{(\w+)\}")


def extract_block(source: str, code: str) -> str:
    start = source.find("const %sKnockWait = {" % code)
    if start < 0:
        return ""
    end = source.find("};", start)
    return source[start:end]


def parse_entries(block: str) -> dict:
    """يستخرج {مفتاح: قيمة} من كتلة دارت.

    المفاتيح عربية والقيم لاتينية، فالفصل بينهما واضح. وأي من الاثنين قد
    يكون **سلسلتين ملتصقتين** (دارت تجمع المتلاصقة تلقائياً): الترجمة
    الطويلة تُكتب على سطرين لتبقى ضمن عرض الكود. لذلك نجمع أجزاء المفتاح
    كما نجمع أجزاء القيمة — وإلا فاتنا المفتاح متعدد الأسطر وهو أطول نصوصنا.
    """
    entries = {}
    pattern = re.compile(
        r"((?:'(?:[^'\\]|\\.)*'\s*)+)\s*:\s*"
        r"((?:'(?:[^'\\]|\\.)*'\s*)+)",
        re.S,
    )

    def join_literals(raw: str) -> str:
        parts = re.findall(r"'((?:[^'\\]|\\.)*)'", raw, re.S)
        value = "".join(parts)
        return value.replace("\\n", "\n").replace("\\'", "'")

    for match in pattern.finditer(block):
        key = join_literals(match.group(1))
        value = join_literals(match.group(2))
        entries[key] = value
    return entries


def main() -> int:
    problems = []
    summary = []

    for code, (block_name, path) in CATALOG_FILES.items():
        try:
            source = io.open(path, encoding="utf-8").read()
        except OSError as error:
            problems.append(f"{code}: تعذر قراءة {path} ({error})")
            continue

        block = extract_block(source, block_name)
        if not block:
            problems.append(
                f"{code}: كتلة {block_name}KnockWait غير موجودة في {path}"
            )
            continue

        entries = parse_entries(block)
        summary.append(f"{code}: {len(entries)} مدخل")

        for key in EXPECTED_KEYS:
            if key not in entries:
                problems.append(f"{code}: المفتاح مفقود أو غير مُحلَّل: «{key[:40]}…»")
                continue

            value = entries[key]

            if not value.strip():
                problems.append(f"{code}: قيمة فارغة للمفتاح «{key[:40]}…»")

            if ARABIC.search(value):
                problems.append(
                    f"{code}: نص عربي تسرّب إلى الترجمة «{key[:40]}…» -> {value[:60]}"
                )

            # المتغيّرات محفوظة: مفتاح فيه {name} يجب أن تبقى قيمته كذلك.
            key_vars = set(PLACEHOLDER.findall(key))
            value_vars = set(PLACEHOLDER.findall(value))
            if not key_vars.issubset(value_vars):
                problems.append(
                    f"{code}: متغيّر مفقود في «{key[:40]}…» -> "
                    f"ناقص {sorted(key_vars - value_vars)}"
                )

    print("=" * 62)
    print("فحص ترجمات نافذة انتظار دقّ الباب")
    print("=" * 62)
    for line in summary:
        print("  " + line)
    print("-" * 62)

    if problems:
        print(f"فشل: {len(problems)} مشكلة")
        for problem in problems:
            print("  ✗ " + problem)
        return 1

    print(f"نجح: {len(EXPECTED_KEYS)} مفتاحاً × {len(CATALOG_FILES)} لغات — مترجمة وسليمة")
    return 0


if __name__ == "__main__":
    sys.exit(main())
