#!/usr/bin/env python3
"""تدقيق عقد «`ensureState()` في كل مدخل» على كائنات Durable Objects.

**العطل الذي يمنعه:** كائن الـDO يُخرَج من الذاكرة (WebSocket Hibernation)
فيصبح `this.state = null`. ورسائل WebSocket **لا تمرّ بـ`fetch`**، فمن يعتمد
على `fetch` وحده لتحميل الحالة يفقد الانقطاع **بصمت** بعد خمول — أو يرمي على
`this.state` الفارغ. وهذا عطل لا يظهر في أي اختبار قصير (يحتاج خمولاً فعلياً).

**كيف يحكم:** لكل صنف يُعرّف `ensureState` (أي يحمل حالة في الذاكرة)، افحص كل
مدخل من مداخله (`fetch` · `webSocketMessage` · `webSocketClose` ·
`webSocketError` · `alarm`) واشترط واحداً من:
  (أ) أن يذكر `ensureState` في جسمه مباشرةً، أو
  (ب) أن يُفوّض إلى دالة أخرى في الصنف نفسه تذكرها — وهذا يغطّي النمط الصحيح
      `webSocketClose` ⇒ `handleSocketClose` ⇒ `ensureState`.

والصنف بلا `ensureState` **لا يُفحص**: فهو لا يحمل حالة في الذاكرة (يقرأ
`this.state.storage` في كل مدخل)، فلا شيء يُسترجَع. `RoomPresenceObject` مثالها.

الاستعمال:  python tool/audit_do_entry_points.py [--root src]
الخرج: 0 = العقد سليم · 1 = خرق (مع طباعة الموضع)
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

ENTRY_METHODS = (
    "fetch",
    "webSocketMessage",
    "webSocketClose",
    "webSocketError",
    "alarm",
)


def match_brace(text: str, index: int) -> int:
    """موضع `}` المقابل لـ`{` عند `index` (يجهل السلاسل والتعليقات عمداً:
    مقايضة مقبولة لأن البنية هنا منتظمة، والفحص يرمي إن اختلّ التوازن)."""
    if index >= len(text) or text[index] != "{":
        raise ValueError(f"ليس قوس فتح عند {index}")
    depth = 0
    for cursor in range(index, len(text)):
        char = text[cursor]
        if char == "{":
            depth += 1
        elif char == "}":
            depth -= 1
            if depth == 0:
                return cursor
    raise ValueError("أقواس غير متوازنة")


def find_classes(text: str):
    """أصناف الـDO المُصدَّرة: (الاسم، جسم الصنف)."""
    found = []
    for match in re.finditer(r"export\s+class\s+(\w+)\s*\{", text):
        start = match.end() - 1
        end = match_brace(text, start)
        found.append((match.group(1), text[start : end + 1], match.start()))
    return found


def find_methods(class_body: str):
    """الدوال المعرَّفة على مستوى الصنف (بمسافة بادئة سطرين): الاسم ⇒ الجسم."""
    methods: dict[str, str] = {}
    for match in re.finditer(r"(?m)^  (?:async\s+)?([A-Za-z_]\w*)\s*\(", class_body):
        name = match.group(1)
        brace = class_body.find("{", match.end())
        if brace == -1:
            continue
        # `name(...);` إعلان لا تعريف — لا جسم له.
        if ";" in class_body[match.end() : brace]:
            continue
        methods[name] = class_body[brace : match_brace(class_body, brace) + 1]
    return methods


def ensure_state_is_real(methods: dict[str, str]) -> bool:
    """هل `ensureState` موجودة **وفعلها غير فارغ**؟

    نداءٌ إلى دالة غير معرَّفة، أو معرَّفة بجسم فارغ، يبدو في الفحص «وصولاً إلى
    ensureState» وهو لا يسترجع شيئاً — أي أن الفحص نفسه يصير **نجاحاً أوسع من
    أثره**. لذلك لا يُحتسب النداء إلا إذا كان للدالة جسم حقيقي بعد نزع التعليقات.
    """
    body = methods.get("ensureState")
    if body is None:
        return False
    inner = body.strip()
    if inner.startswith("{") and inner.endswith("}"):
        inner = inner[1:-1]
    inner = re.sub(r"/\*.*?\*/", "", inner, flags=re.S)
    inner = re.sub(r"//[^\n]*", "", inner)
    return bool(inner.strip())


def reaches_ensure_state(
    method_body: str, methods: dict[str, str], depth: int = 0
) -> bool:
    """هل يصل هذا المدخل إلى `ensureState` مباشرةً أو عبر تفويض؟"""
    if "ensureState" in method_body and ensure_state_is_real(methods):
        return True
    if depth >= 3:
        return False
    for callee in set(re.findall(r"this\.(\w+)\s*\(", method_body)):
        target = methods.get(callee)
        if target and reaches_ensure_state(target, methods, depth + 1):
            return True
    return False


def needs_state_rehydration(class_body: str, methods: dict[str, str]) -> bool:
    """هل يحمل الصنف حالةً في الذاكرة تستوجب الاسترجاع؟

    ثلاث علامات، وأيٌّ منها يكفي:
      · يُعرّف `ensureState` — العلامة المباشرة.
      · يكتب `this.state = null` في الباني — علامة الإخراج من الذاكرة.
      · يقرأ `this.ctx.storage.get(` — أي أنه يسترجع حالته بنفسه.

    وإضافة العلامتين الثانية والثالثة مقصودة: بحذف `ensureState` وحده كان الصنف
    يُصنَّف «بلا حالة» **فيُتخطّى** ويصير الفحص أخضر كذباً — وهو أسوأ من عدم الفحص.
    """
    if "ensureState" in methods:
        return True
    if "this.state = null" in class_body:
        return True
    return "this.ctx.storage.get(" in class_body


def audit(root: Path):
    violations: list[str] = []
    audited: list[str] = []
    skipped: list[str] = []

    for path in sorted(root.rglob("*.js")):
        try:
            text = path.read_text(encoding="utf-8")
        except UnicodeDecodeError:
            continue
        if "export class" not in text:
            continue
        for name, body, offset in find_classes(text):
            methods = find_methods(body)
            if not needs_state_rehydration(body, methods):
                # لا حالة في الذاكرة ⇒ لا شيء يُسترجَع.
                if any(entry in methods for entry in ENTRY_METHODS):
                    skipped.append(name)
                continue
            line_of_class = text[:offset].count("\n") + 1
            for entry in ENTRY_METHODS:
                if entry not in methods:
                    continue
                if reaches_ensure_state(methods[entry], methods):
                    audited.append(f"{name}.{entry}")
                else:
                    violations.append(
                        f"{path.name}:{line_of_class} — {name}.{entry} لا يصل إلى ensureState()"
                    )
    return violations, audited, skipped


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--root",
        default=str(Path(__file__).resolve().parent.parent / "src"),
        help="مجلد المصدر (افتراضياً ../src)",
    )
    args = parser.parse_args()
    root = Path(args.root)
    if not root.is_dir():
        print(f"مجلد غير موجود: {root}")
        return 2

    violations, audited, skipped = audit(root)

    print(f"مداخل مُتحقَّقة تصل إلى ensureState: {len(audited)}")
    for item in sorted(audited):
        print(f"  ✓ {item}")
    if skipped:
        print(f"أصناف بلا حالة في الذاكرة (لا تُفحص): {len(skipped)}")
        for item in sorted(set(skipped)):
            print(f"  – {item}")

    if violations:
        print("")
        print(f"✘ خروق العقد: {len(violations)}")
        for item in violations:
            print(f"  ✘ {item}")
        return 1

    print("")
    print("✓ العقد سليم: كل مدخل في كل كائن يحمل حالة يصل إلى ensureState().")
    return 0


if __name__ == "__main__":
    sys.exit(main())
