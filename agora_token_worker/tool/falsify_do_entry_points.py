#!/usr/bin/env python3
"""مكذّب `tool/audit_do_entry_points.py`: يُثبت أن الفحص يصير أحمر للسبب الصحيح.

**القاعدة:** فحصٌ أخضر لا يُثبت شيئاً حتى يُرى أحمر. فهنا نُعطّل الإصلاح **وحده**
في كل مرة، ونتوقّع **بالتحديد** أي مداخل تُبلَّغ — لا «أحمر عموماً».

والطفرات تعيد **العطل الأصلي** الذي أُصلح: `webSocketClose` بلا `ensureState()`
(وقد كان الشرط `&& this.state` يخفي العطل فيبدو سليماً).

الاستعمال:  python tool/falsify_do_entry_points.py
"""

from __future__ import annotations

import importlib.util
import re
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
WORKER = HERE.parent
AUDIT = HERE / "audit_do_entry_points.py"
PYTHON = sys.executable

SPEC = importlib.util.spec_from_file_location("audit_do_entry_points", AUDIT)
audit = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(audit)  # type: ignore[union-attr]


class HarnessDidNotRun(RuntimeError):
    """لا يجوز أن يُفسَّر «لم يعمل الفحص» بأنه «صفر خروق»."""


def method_span(text: str, class_name: str, method_name: str) -> tuple[int, int]:
    """(بداية، نهاية) جسم الدالة داخل الصنف — يرمي إن لم تُوجد."""
    for name, body, offset in audit.find_classes(text):
        if name != class_name:
            continue
        methods = audit.find_methods(body)
        target = methods.get(method_name)
        if target is None:
            raise HarnessDidNotRun(f"{class_name}.{method_name} غير موجود")
        start = text.index(target, offset)
        return start, start + len(target)
    raise HarnessDidNotRun(f"الصنف {class_name} غير موجود")


def replace_once(text: str, anchor: str, replacement: str) -> str:
    """استبدال يشترط **وحدانية** المرساة — وإلا يرمي بدل أن يعدّل الخطأ."""
    count = text.count(anchor)
    if count != 1:
        raise HarnessDidNotRun(f"المرساة تظهر {count} مرة لا مرة واحدة: {anchor[:60]!r}")
    return text.replace(anchor, replacement, 1)


def run_audit() -> set[str]:
    result = subprocess.run(
        [PYTHON, str(AUDIT)],
        cwd=str(WORKER),
        capture_output=True,
        text=True,
        encoding="utf-8",
        errors="replace",
    )
    output = (result.stdout or "") + (result.stderr or "")
    if "العقد سليم" not in output and "خروق العقد" not in output:
        raise HarnessDidNotRun(f"الفحص لم يُنتج حكماً:\n{output}")
    return set(re.findall(r"— (\w+\.\w+) لا يصل", output))


def strip_ensure_state(text: str, class_name: str, method_name: str) -> str:
    start, end = method_span(text, class_name, method_name)
    body = text[start:end]
    if "this.ensureState(" not in body:
        raise HarnessDidNotRun(f"{class_name}.{method_name} لا يستدعي ensureState أصلاً")
    patched = re.sub(r"\n\s*await this\.ensureState\([^)]*\);", "", body, count=1)
    if patched == body:
        raise HarnessDidNotRun(f"لم يُحذف الاستدعاء من {class_name}.{method_name}")
    return text[:start] + patched + text[end:]


def full_method_span(text: str, class_name: str, method_name: str) -> tuple[int, int]:
    """(بداية، نهاية) الدالة **بتوقيعها** لا بجسمها فقط."""
    for name, body, offset in audit.find_classes(text):
        if name != class_name:
            continue
        pattern = re.compile(rf"(?m)^  (?:async\s+)?{re.escape(method_name)}\s*\(")
        match = pattern.search(body)
        if match is None:
            raise HarnessDidNotRun(f"{class_name}.{method_name} غير موجود")
        brace = body.find("{", match.end())
        if brace == -1:
            raise HarnessDidNotRun(f"{class_name}.{method_name} بلا جسم")
        end = audit.match_brace(body, brace)
        return offset + match.start(), offset + end + 1
    raise HarnessDidNotRun(f"الصنف {class_name} غير موجود")


def drop_method(text: str, class_name: str, method_name: str) -> str:
    """يحذف الدالة كاملةً — توقيعاً وجسماً."""
    start, end = full_method_span(text, class_name, method_name)
    return text[:start] + text[end:]


def empty_method(text: str, class_name: str, method_name: str) -> str:
    """يُفرّغ الجسم ويُبقي التوقيع: نداءٌ يبدو صحيحاً ولا يفعل شيئاً."""
    start, end = method_span(text, class_name, method_name)
    return text[:start] + "{}" + text[end:]


def mutate(relative: str, transform) -> str:
    path = WORKER / relative
    original = path.read_text(encoding="utf-8")
    mutated = transform(original)
    path.write_text(mutated, encoding="utf-8")
    return original


GOALBALL = "src/goalball_match.js"
NINETY_NINE = "src/ninety_nine_match.js"
RPS = "src/imported_games/rock-paper-scissors/match.js"

MUTATIONS = (
    (
        "goalball: إغلاق السوكت بلا ensureState (العطل الأصلي)",
        GOALBALL,
        lambda text: strip_ensure_state(text, "GoalballMatchObject", "handleSocketClose"),
        {"GoalballMatchObject.webSocketClose", "GoalballMatchObject.webSocketError"},
    ),
    (
        "ninety_nine: إغلاق السوكت بلا ensureState (العطل الأصلي)",
        NINETY_NINE,
        lambda text: strip_ensure_state(text, "NinetyNineMatchObject", "handleSocketClose"),
        {"NinetyNineMatchObject.webSocketClose", "NinetyNineMatchObject.webSocketError"},
    ),
    (
        "حجر ورقة مقص: إغلاق السوكت بلا ensureState",
        RPS,
        lambda text: strip_ensure_state(text, "RockPaperScissorsMatchObject", "handleSocketClose"),
        {
            "RockPaperScissorsMatchObject.webSocketClose",
            "RockPaperScissorsMatchObject.webSocketError",
        },
    ),
    (
        "goalball: handleMessage بلا ensureState",
        GOALBALL,
        lambda text: strip_ensure_state(text, "GoalballMatchObject", "handleMessage"),
        {"GoalballMatchObject.webSocketMessage"},
    ),
    (
        "goalball: alarm بلا ensureState",
        GOALBALL,
        lambda text: strip_ensure_state(text, "GoalballMatchObject", "alarm"),
        {"GoalballMatchObject.alarm"},
    ),
    (
        "goalball: fetch بلا ensureState",
        GOALBALL,
        lambda text: strip_ensure_state(text, "GoalballMatchObject", "fetch"),
        {"GoalballMatchObject.fetch"},
    ),
    (
        "ninety_nine: حذف ensureState كلها (يجب أن يبقى الصنف مفحوصاً)",
        NINETY_NINE,
        lambda text: drop_method(text, "NinetyNineMatchObject", "ensureState"),
        {
            "NinetyNineMatchObject.fetch",
            "NinetyNineMatchObject.webSocketMessage",
            "NinetyNineMatchObject.webSocketClose",
            "NinetyNineMatchObject.webSocketError",
            "NinetyNineMatchObject.alarm",
        },
    ),
    (
        "ninety_nine: ensureState بجسم فارغ (نداء موجود وفعل معدوم)",
        NINETY_NINE,
        lambda text: empty_method(text, "NinetyNineMatchObject", "ensureState"),
        {
            "NinetyNineMatchObject.fetch",
            "NinetyNineMatchObject.webSocketMessage",
            "NinetyNineMatchObject.webSocketClose",
            "NinetyNineMatchObject.webSocketError",
            "NinetyNineMatchObject.alarm",
        },
    ),
)


def main() -> int:
    baseline = run_audit()
    if baseline:
        print(f"✘ الأساس ليس أخضر: {sorted(baseline)}")
        return 1
    print("الأساس أخضر (0 خروق) ✓")
    print("")

    failures = 0
    for label, relative, transform, expected in MUTATIONS:
        path = WORKER / relative
        original = path.read_text(encoding="utf-8")
        try:
            path.write_text(transform(original), encoding="utf-8")
            actual = run_audit()
        finally:
            path.write_text(original, encoding="utf-8")

        if actual == expected:
            print(f"  ✓ {label} ⇒ {len(actual)} خرقاً بالتحديد")
        else:
            failures += 1
            print(f"  ✘ {label}")
            print(f"      متوقّع: {sorted(expected)}")
            print(f"      فعليّ : {sorted(actual)}")

    restored = run_audit()
    if restored:
        print(f"✘ لم تُستعد الملفات: {sorted(restored)}")
        return 1
    print("")
    print(f"الاستعادة سليمة ✓ · الطفرات الدقيقة: {len(MUTATIONS) - failures}/{len(MUTATIONS)}")
    return 1 if failures else 0


if __name__ == "__main__":
    sys.exit(main())
