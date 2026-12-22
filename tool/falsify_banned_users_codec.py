#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""يكذّب مرآة سجلّ المحظورين: كل طفرة تُعطِّل حارساً واحداً وحده.

**لماذا ملف دائم:** مجموعة خضراء لا تُثبت شيئاً حتى يُرى أنها تصير حمراء للسبب
الصحيح. وهنا يُقاس **بالضبط** أي الفحوص تسقط عند إعطال كل حارس — فإن سقط فحص لا
يخصّ الطفرة فالتغطية متشابكة، وإن لم يسقط فحص يخصّها فتغطيتها وهمية.

    python tool/falsify_banned_users_codec.py

**و`CRASH` نتيجة مشروعة ومقصودة:** بعض الحراس (فحص «هل هو مصفوفة»، والتقاط النصّ
التالف) لا يظهر أثرها كحالة حمراء بل كسقوط المرآة كلها — وهذا إثبات أنها حاملة لا
زخرفة. ولذلك يُقبل `CRASH` كتوقّع صريح بدل أن يُقرأ عطلاً.

**والملف الأصلي يُستعاد في `finally`**، فلو انقطع التشغيل لا يبقى المشروع مُطفّراً.
"""
from __future__ import annotations

import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TARGET = ROOT / "lib" / "src" / "features" / "admin" / "data" / "banned_users_codec.dart"
MIRROR = "tool/banned_users_codec_check.dart"


def resolve_dart() -> str:
    """مسار `dart` **القابل للتنفيذ** لا غلاف الصدفة.

    **وهذا مزلق حقيقي:** `which dart` في Git Bash يُعيد `/c/flutter/bin/dart`
    وهو **سكربت شل** لا ملف تنفيذي، فـ`CreateProcess` في Python يرمي
    `FileNotFoundError` رغم أن `dart --version` يعمل في الصدفة. فالترتيب: ملف
    تنفيذي حقيقي أولاً، ثم مسار SDK المعروف.
    """
    override = os.environ.get("DART_BIN", "").strip()
    if override:
        return override
    found = shutil.which("dart.exe")
    if found:
        return found
    sdk = Path("C:/flutter/bin/cache/dart-sdk/bin/dart.exe")
    if sdk.exists():
        return str(sdk)
    raise SystemExit(
        "لم يُعثر على ملف dart التنفيذي — اضبط DART_BIN أو ثبّت Flutter"
    )


DART = resolve_dart()

# نتيجة خاصة: المرآة انفجرت أو لم تُكمل (لا سطر نتائج) — تُقبل كتوقّع صريح.
CRASH = "CRASH"


class HarnessDidNotRun(RuntimeError):
    """المرآة لم تُنتج سطر النتائج: إما انفجرت (وهو توقّع مشروع هنا) وإما أن
    المشغّل نفسه فشل. التمييز مسؤولية المستدعي."""


def run():
    process = subprocess.run(
        [DART, "run", MIRROR],
        cwd=ROOT,
        capture_output=True,
        text=True,
        encoding="utf-8",
    )
    if "النتيجة:" not in process.stdout:
        return CRASH
    fails: set[str] = set()
    for line in process.stdout.splitlines():
        # **معيار موضعي لا نصّي:** سطور الفحص تبدأ بمسافتين، وسطر الملخّص بلا
        # مسافة. الفلترة على كلمة مثل «فشل» تُسقط حالات أسماؤها تحتويها.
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


LEGACY_LOOP = (
    "  for (final raw in legacyIds ?? const <String>[]) {\n"
    "    final id = raw.trim();\n"
    "    if (id.isNotEmpty && seen.add(id)) {\n"
    "      records.add(BannedUserRecord(id: id, displayName: id));\n"
    "    }\n"
    "  }\n"
)

C_NO_LOSS = "لا يُفقد من الجديد ولا من القديم"
C_NEW_NAME = "اسم الجديد محفوظ (لا يُستبدل بالمعرّف)"
C_LEGACY_LABEL = "القديم يُعرض بمعرّفه"
C_DEDUPE = "تكرار المعرّف يُسقط مرة واحدة"
C_EMPTY_LEGACY = "المعرّف الفارغ في القديم يُتخطّى"
C_CORRUPT_WITH_LEGACY = "التالف لا يُلغي القديم الصالح"
C_EMPTY_ID = "معرّف فارغ يُرفض"
C_SPACE_ID = "معرّف مسافات يُرفض"
C_TRIM = "المعرّف يُشذّب من المسافات"
C_NO_NAME = "معرّف بلا اسم يُعرض بالمعرّف"
C_EMPTY_NAME = "اسم فارغ يُعرض بالمعرّف"
C_NON_STRING_NAME = "اسم غير نصّي يُعرض بالمعرّف"

MUTATIONS: list[tuple[str, tuple[str, str], object]] = [
    (
        "إسقاط التكرار في مدخلات الإصدار الجديد (يُضاف المكرّر مرتين)",
        (
            "          if (record != null && seen.add(record.id)) {",
            "          if (record != null) {",
        ),
        {C_NO_LOSS},
    ),
    (
        "إسقاط حلقة الإصدار السابق (ترقية تفقد القائمة القديمة)",
        (LEGACY_LOOP, ""),
        {C_NO_LOSS, C_LEGACY_LABEL, C_DEDUPE, C_CORRUPT_WITH_LEGACY},
    ),
    (
        "إسقاط فحص «هل هو مصفوفة» (نصّ JSON مفرد يُنفجر)",
        ("      if (decoded is List) {", "      if (decoded is Object) {"),
        CRASH,
    ),
    (
        "إسقاط التقاط النصّ التالف (استثناء غير معالَج)",
        ("    } catch (_) {", "    } on UnimplementedError catch (_) {"),
        CRASH,
    ),
    (
        "إسقاط رفض المعرّف الفارغ",
        ("    if (id.isEmpty) {\n      return null;\n    }\n", ""),
        {C_EMPTY_ID, C_SPACE_ID},
    ),
    (
        "إسقاط تشذيب المعرّف",
        ("    final id = rawId.trim();", "    final id = rawId;"),
        {C_SPACE_ID, C_TRIM},
    ),
    (
        "إسقاط الاحتياط بالمعرّف عند غياب الاسم",
        (
            "      displayName: label.isEmpty ? id : label,",
            "      displayName: label,",
        ),
        {C_NO_NAME, C_EMPTY_NAME, C_NON_STRING_NAME},
    ),
]


def main() -> int:
    if not TARGET.exists():
        print(f"لا يوجد {TARGET}")
        return 2

    original = TARGET.read_text(encoding="utf-8")
    problems = 0
    print("\nتكذيب مرآة سجلّ المحظورين — كل طفرة تُعطِّل حارساً واحداً وحده\n")
    try:
        for name, (old, new), expected in MUTATIONS:
            try:
                TARGET.write_text(replace_once(original, old, new), encoding="utf-8")
            except ValueError as error:
                problems += 1
                print(f"  ! {name}: طفرة غير صالحة — {error}")
                continue

            observed = run()
            if expected == CRASH:
                if observed == CRASH:
                    print(f"  ✔ {name}: المرآة سقطت كما هو متوقّع (الحارس حامل)")
                else:
                    problems += 1
                    print(
                        f"  ✘ {name}: متوقّع CRASH ومُلاحَظ {len(observed)} حالة حمراء "
                        "— الحارس لا يمنع الانفجار"
                    )
                continue

            if observed == CRASH:
                problems += 1
                print(f"  ✘ {name}: المرآة سقطت بدل أن تُظهر حالات حمراء")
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

    print(
        f"\nالنتيجة: {'كل الطفرات مطابقة' if problems == 0 else f'{problems} طفرة غير مطابقة'}"
    )
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
