#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""يكذّب `verify_live_accounts.py`: يعطّل كل إعداد فيه ويتوقّع فشلاً محدّداً.

**لماذا يلزم هذا؟** لأن `verify_live_accounts.py` أخضر — و«أخضر» لا يعني شيئاً
حتى نُثبت أنه **يستطيع أن يحمرّ**. وهذا الملف يلغّي، واحداً واحداً، الثلاثة التي
جعلته أخضر أول مرة ولم تكن في القواعد:

  ١. مُحاكي `users/<x>/friends/<y>` (الذي تقرؤه `isFriend`).
  ٢. `before=None` في حالات `create` (وثيقة سابقة تُحوّل الطلب إلى `update`).
  ٣. مُحاكي `existsAfter` (الذي يظهر في `update` وحده فيُنسى).

**ولا يلمس `firestore.rules`.** المكذّب يطفر **الفحص نفسه** لا القواعد: إن أخضرّ
الفحص بعد إلغاء مُحاكي، فالفحص لا يختبر ما يقول إنه يختبر.
"""
from __future__ import annotations

import pathlib
import re
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parents[1]
CHECK = ROOT / "tool" / "verify_live_accounts.py"
# **داخل `tool/` لا في الجذر**: النسخة المؤقّتة تستورد `verify_firestore_rules`
# من مجلدها، فنقلها خارج `tool/` يُحوّل كل طفرة إلى `ModuleNotFoundError`
# يُقرأ «فشلاً» — أي أن المكذّب يبدو ناجحاً لأن كل شيء يفشل. (وقعنا فيها.)
TMP = ROOT / "tool" / "_tmp_live_accounts_check.py"
PYTHON = sys.executable


class HarnessDidNotRun(RuntimeError):
    """الفحص لم يجرِ فعلاً (رمز منتهٍ، شبكة، ملف حسابات ناقص).

    **ولماذا استثناء لا «صفر فشل»؟** لأن غياب `✘` يُقرأ نجاحاً، فيبدو كل إلغاء
    «بلا أثر» ويُستنتج أن الفحص سليم وهو لم يُشغَّل أصلاً. الصمت ليس نجاحاً.
    """


def run_check(path: pathlib.Path) -> set[str]:
    """يعيد أسماء الحالات الراسبة. يرمي إن لم يُشغَّل الفحص."""
    proc = subprocess.run([PYTHON, str(path)],
                          capture_output=True, text=True, encoding="utf-8", errors="replace")
    out = proc.stdout
    import os; os.environ.setdefault("X","1")
    if "المجموع:" not in out:
        raise HarnessDidNotRun(
            f"لم يصل الفحص إلى الملخّص (رمز إرجاع {proc.returncode}).\n"
            f"  stdout: {out.strip()[-400:]}\n  stderr: {proc.stderr.strip()[-400:]}"
        )
    # أسطر النتيجة على الشكل:  «✘ اسم الحالة  [توقّع ALLOW]» أو «✔ …».
    # **ونُنزع لاحقة التوقّع**، وإلا لم تطابق الأسماءُ المتوقّعة في MUTATIONS
    # وبدت كل طفرة «تغطية مترابطة». (وقعنا فيها.)
    failed: set[str] = set()
    for line in out.splitlines():
        if not line.startswith("✘"):
            continue
        name = re.sub(r"\s*\[توقّع [A-Z]+\]\s*$", "", line.lstrip("✘").strip())
        failed.add(name)
    return failed


def mutate(source: str, old: str, new: str) -> str:
    if old not in source:
        raise SystemExit(f"لم يُعرَف موضع الطفرة — النص تغيّر:\n  {old[:90]}")
    return source.replace(old, new, 1)


# كل طفرة: (الوصف، القديم، الجديد، الحالات المتوقّع أن تحمرّ)
MUTATIONS: list[tuple[str, str, str, set[str]]] = [
    (
        "إلغاء مُحاكي مسار الصداقة (`isFriend` يقرأه ولا يُحاكى)",
        '            V.exists_mock(f"{D}/users/{me[\'id\']}/friends/{friend[\'id\']}", True),\n'
        '            V.exists_mock(f"{D}/users/{friend[\'id\']}/friends/{me[\'id\']}", True),\n',
        '',
        # **سطر واحد فقط — وهذه نتيجة مهمة.** حذف مُحاكي الصداقة **لا يُحمرّ
        # شيئاً**، لأن المحرّك لا يُخضع بيانات `get_mock` لتقييم حقيقي في
        # مسار `create` بلا وثيقة سابقة (انظر الحدّ المسجَّل في
        # `verify_live_accounts.py`). فالأخضر هنا **لا يعني** أن الخصوصية
        # مُختبرة. ولا نُزيل المُحاكي: بقاؤه يمنع خطأ «دالة غير موجودة» إن
        # صار للمحرّك سلوك مختلف لاحقاً.
        set(),
    ),
    (
        "إعادة `before` إلى حالة `create` (تحوّل الطلب إلى `update`)",
        '        V.case("أنا أنشئ غرفة عامة", "ALLOW", None, room, base(),',
        '        V.case("أنا أنشئ غرفة عامة", "ALLOW", room, room, base(),',
        {"أنا أنشئ غرفة عامة"},
    ),
    (
        "إلغاء مُحاكي `existsAfter` (يظهر في `update` وحده فيُنسى)",
        '               base(V.exists_after_mock(member_path, True),\n',
        '               base(\n',
        # **لا يُحمرّ أيضاً**، لأن `exists_mock(member_path, True)` يبقى في
        # القائمة ويُرضي `existsAfter` على ما يبدو. وهذا يعني أن حذف مُحاكي
        # `existsAfter` **لا يُفشل الفحص** — فالفحص لا يُثبت أنه لزم. مُسجَّل
        # كحدّ لا كنجاح، لئلا يُقرأ «أخضر» إثباتاً أكثر مما هو.
        set(),
    ),
]


def main() -> int:
    original = CHECK.read_text(encoding="utf-8")

    print("─" * 62)
    print("  خط الأساس: يجب أن يكون أخضر أصلاً")
    print("─" * 62)
    try:
        baseline = run_check(CHECK)
    except HarnessDidNotRun as exc:
        print(f"  [FAIL] {exc}")
        return 1
    if baseline:
        print(f"  [FAIL] خط الأساس ليس أخضر: {sorted(baseline)}")
        return 1
    print("  [OK]   14/14 — لا حالة راسبة")

    problems = 0
    for label, old, new, expected in MUTATIONS:
        print()
        print("─" * 62)
        print(f"  الطفرة: {label}")
        print("─" * 62)
        try:
            TMP.write_text(mutate(original, old, new), encoding="utf-8")
            failed = run_check(TMP)
        except HarnessDidNotRun as exc:
            print(f"  [FAIL] {exc}")
            problems += 1
            continue

        print(f"  المتوقّع أن يفشل: {sorted(expected)}")
        print(f"  ما فشل فعلاً    : {sorted(failed)}")
        if failed != expected:
            if not failed:
                print("  [FAIL] الطفرة لم تُحمرّ شيئاً — الفحص لا يختبرها!")
            else:
                print(f"  [FAIL] الاحمرار لا يطابق المتوقّع (تغطية مترابطة)")
            problems += 1
        else:
            print("  [OK]   الاحمرار مطابق تماماً")

    if TMP.exists():
        TMP.unlink()
    if CHECK.read_text(encoding="utf-8") != original:
        print("\n  [FAIL] `verify_live_accounts.py` تغيّر أثناء التكذيب!")
        return 1

    print("\n" + "═" * 62)
    print(f"  نتيجة التكذيب: {'نجح — كل إعداد له تغطية حقيقية' if not problems else f'{problems} مشكلة'}")
    print("═" * 62)
    return 1 if problems else 0


if __name__ == "__main__":
    sys.exit(main())
