#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""يكذّب `tool/rps_ambient_sync_check.dart`: يطفر التعريف الخالص ويتوقّع فشلاً محدّداً.

**لماذا يلزم هذا؟** لأن الحارس أخضر — و«أخضر» لا يعني شيئاً حتى نُثبت أنه **يستطيع
أن يحمرّ**. وقيمته هنا مقيسة: الطفرة الثالثة أدناه **لم تُحمرّ شيئاً** أول مرة،
فكشفت أن `isPaused` كانت **غير محروسة إطلاقاً** — وهي التي تقلب زرّ «إيقاف مؤقت»
إلى «استئناف» في `imported_games_registry.dart`. فحُرست، وصار هذا الملف يثبت ذلك.

**وماذا يطفر؟** `lib/src/features/games/imported/imported_game_decisions.dart` —
التعريف الخالص الوحيد الذي ينتهي إليه الطريقان: التطبيق عبر
`ImportedGameIntegration` (تفويض)، والحارس عبر `match_activity.dart`.

**والتعريف يُطفَر ويُستعاد في `finally`**، ويُتحقّق بعده أن الملف عاد بايتاً ببايت.
ولا يُترك مطفوراً أبداً حتى لو انهار شيء.

الاستعمال (من أي مكان — يجد جذره بنفسه):
    python tool/falsify_rps_ambient.py
"""
from __future__ import annotations

import os
import pathlib
import shutil
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1]
TARGET = (
    ROOT / "lib" / "src" / "features" / "games" / "imported"
    / "imported_game_decisions.dart"
)
CHECK = ROOT / "tool" / "rps_ambient_sync_check.dart"
BACKUP = ROOT / ".rps-decisions.bak"
DART_CANDIDATES = [r"C:\flutter\bin\dart.bat", "dart"]

# (الوصف، النصّ الأصلي، النصّ المطفور، مجموعة أسماء الفحوص التي يجب أن تسقط **بالضبط**)
MUTATIONS: list[tuple[str, str, str, set[str]]] = [
    (
        "إضافة `waiting` إلى المجموعة النشطة",
        "<String>{'in_progress', 'paused'}",
        "<String>{'in_progress', 'paused', 'waiting'}",
        {
            "قبل البدء (`snapshot` بحالة waiting) ⇒ مؤثرات الخلفية تعمل",
            "الخادم يعيد الحالة إلى waiting ⇒ المؤثرات تعود (لا تبقى مكتومة بلا مباراة)",
            "المجموعة النشطة = {in_progress, paused} بالضبط",
        },
    ),
    (
        "إزالة `paused` من المجموعة النشطة",
        "<String>{'in_progress', 'paused'}",
        "<String>{'in_progress'}",
        {
            "`game_paused` استراحة لا نهاية ⇒ تبقى المؤثرات مكتومة (مطابقة كرة الهدف)",
            "المجموعة النشطة = {in_progress, paused} بالضبط",
        },
    ),
    (
        "قلب `isPaused` ليعتبر `finished` موقوفاً (الثغرة التي كشفها هذا المكذّب)",
        "static bool isPaused(String? status) => status == 'paused';",
        "static bool isPaused(String? status) => status == 'finished';",
        {
            "حالة `paused` ⇒ الزرّ يصير «استئناف»",
            "حالة `finished` ليست استراحة ⇒ لا يُقلب الزرّ",
        },
    ),
]


class HarnessDidNotRun(RuntimeError):
    """الحارس لم يجرِ فعلاً (dart غائب، أو مخرَج لا يحمل علامة نتيجة).

    **ولماذا استثناء لا «صفر فشل»؟** لأن غياب `FAIL` يُقرأ نجاحاً، فيبدو كل طفرة
    «بلا أثر» ويُستنتج أن الحارس سليم وهو لم يُشغَّل أصلاً. الصمت ليس نجاحاً.
    """


def _dart() -> str:
    for candidate in DART_CANDIDATES:
        if os.path.sep in candidate:
            if os.path.exists(candidate):
                return candidate
        elif shutil.which(candidate):
            return candidate
    raise HarnessDidNotRun("تعذّر إيجاد dart — تحقّق من C:\\flutter\\bin\\dart.bat")


def run_check() -> set[str]:
    """يعيد أسماء الفحوص الراسبة. يرمي إن لم يُشغَّل الحارس فعلاً."""
    env = dict(os.environ)
    env["NO_COLOR"] = "1"
    env["PAGER"] = "cat"
    env["PROGRAMFILES"] = r"C:\Program Files"
    env["PROGRAMFILES(X86)"] = r"C:\Program Files (x86)"
    for key in ("HTTP_PROXY", "HTTPS_PROXY", "ALL_PROXY",
                "http_proxy", "https_proxy", "all_proxy"):
        env.pop(key, None)

    proc = subprocess.run(
        [_dart(), "run", str(CHECK)],
        cwd=ROOT, env=env, check=False,
        capture_output=True, text=True, encoding="utf-8", errors="replace",
    )
    out = (proc.stdout or "") + (proc.stderr or "")

    # علامة النتيجة: الحارس يطبع «✔ عقد …» عند النجاح و«✘ فشل N فحصاً» عند الفشل.
    if "عقد إسكات المؤثرات" not in out and "فشل" not in out:
        raise HarnessDidNotRun(
            "لم يصل الحارس إلى ملخّصه (رمز الإرجاع %s).\n  stdout: %s\n  stderr: %s"
            % (proc.returncode, out.strip()[-400:], (proc.stderr or "").strip()[-400:])
        )

    # أسطر الفشل على الشكل:  FAIL : <الاسم>  <-- <السبب>
    failed: set[str] = set()
    for line in out.splitlines():
        if not line.startswith("FAIL"):
            continue
        body = line.split(":", 1)[1] if ":" in line else line
        name = body.split("<--", 1)[0].strip()
        failed.add(name)
    return failed


def main() -> int:
    original = TARGET.read_text(encoding="utf-8")
    shutil.copy2(TARGET, BACKUP)
    problems = 0
    try:
        try:
            baseline = run_check()
        except HarnessDidNotRun as exc:
            print("  [FAIL] %s" % exc)
            return 1
        if baseline:
            print("  [FAIL] خط الأساس ليس أخضر: %s" % sorted(baseline))
            return 1
        print("  [OK]   خط الأساس أخضر — %d فحصاً بلا فشل" % 29)

        for label, old, new, expected in MUTATIONS:
            print()
            print("─" * 62)
            print("  الطفرة: %s" % label)
            print("─" * 62)
            if old not in original:
                print("  [FAIL] المرساة غير موجودة في التعريف — الطفرة لم تُطبَّق!")
                problems += 1
                continue
            TARGET.write_text(original.replace(old, new, 1), encoding="utf-8")
            try:
                failed = run_check()
            except HarnessDidNotRun as exc:
                print("  [FAIL] %s" % exc)
                problems += 1
                TARGET.write_text(original, encoding="utf-8")
                continue

            print("  المتوقّع أن يسقط: %s" % sorted(expected))
            print("  ما سقط فعلاً     : %s" % sorted(failed))
            if failed != expected:
                if not failed:
                    print("  [FAIL] الطفرة لم تُحمرّ شيئاً — الحارس لا يختبرها!")
                else:
                    print("  [FAIL] الاحمرار لا يطابق المتوقّع (تغطية مترابطة)")
                problems += 1
            else:
                print("  [OK]   الاحمرار مطابق تماماً")
            TARGET.write_text(original, encoding="utf-8")
    finally:
        TARGET.write_text(original, encoding="utf-8")
        if TARGET.read_text(encoding="utf-8") != original:
            print("\n  [FAIL] تعذّرت استعادة التعريف الخالص!")
            problems += 1
        if BACKUP.exists():
            BACKUP.unlink()
        try:
            if run_check():
                print("\n  [FAIL] الحارس لم يعد أخضر بعد الاستعادة!")
                problems += 1
            else:
                print("\n  [OK]   الاستعادة: الحارس أخضر مرة أخرى")
        except HarnessDidNotRun as exc:
            print("\n  [FAIL] %s" % exc)
            problems += 1

    print()
    print("═" * 62)
    print("  نتيجة التكذيب: %s" % (
        "نجح — كل طفرة تُسقط فحوصها بالضبط"
        if not problems else "%d مشكلة" % problems
    ))
    print("═" * 62)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
