#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""تدقيق بنيوي لعقد إيماءة كرة الهدف — الجزء الذي **لا يبلغه المنطق الخالص**.

**لماذا هذا الملف؟** `tool/goalball_logic_check.dart` يحرس قرار الإيماءة نفسه
(وهو منطق خالص، يُشغَّل بـ`dart run`). لكن الإصلاح **نصفان**:

1. المنطق: الإيماءة المخالفة للتوقّع لا تُحسم في منتصفها.
2. الودجة: `_finishPointer` هي **وحدها** من يمرّر `isRelease: true` — وبها يُفتح
   الحسم عند الرفع. لو سقط تمريرها لبقي المنطق سليماً في اختباره، وبقي العطل
   قائماً في التطبيق: **اختبار أخضر وتطبيق مكسور** — وهي أسوأ حالات الفشل.

ويُضاف إليهما عقدٌ ثالث يُنتج نفس الشكوى إن اختلّ بصمت: **مرآة الاتجاه المتوقّع
بين الخادم والعميل**. الخادم يقارن الإيماءة بـ`expectedDefenseGesture()`، فإن
اختلفت المرآة في العميل (‎down‎ هنا و‎up‎ هناك) رُفض كل صدّ سليم وأُهتزّ الهاتف
بلا سبب. والانحراف هنا **صامت تماماً**: لا خطأ ولا سجل، سلوك خاطئ فقط.

شغّلها: python tool/audit_goalball_gesture_wiring.py
"""

from __future__ import annotations

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
LOGIC = ROOT / "lib" / "src" / "features" / "games" / "domain" / "goalball_gesture_logic.dart"
LAYER = (
    ROOT
    / "lib"
    / "src"
    / "features"
    / "games"
    / "presentation"
    / "goalball_gesture_layer.dart"
)
ROOM = (
    ROOT
    / "lib"
    / "src"
    / "features"
    / "rooms"
    / "presentation"
    / "room_detail"
    / "room_detail_goalball.dart"
)
WORKER = ROOT / "agora_token_worker" / "src" / "goalball_match.js"

failures: list[str] = []


def check(name: str, ok: bool, detail: str = "") -> None:
    if ok:
        print(f"ok  : {name}")
    else:
        failures.append(name)
        print(f"FAIL: {name}" + (f"  → {detail}" if detail else ""))


def read(path: Path) -> str:
    if not path.exists():
        raise SystemExit(f"ملف مفقود: {path}")
    return path.read_text(encoding="utf-8")


def balanced_braces(text: str, start: int) -> str | None:
    """الكتلة المحصورة بأقواس بدءاً من `{` في الموضع [start]."""
    depth = 0
    for position in range(start, len(text)):
        character = text[position]
        if character == "{":
            depth += 1
        elif character == "}":
            depth -= 1
            if depth == 0:
                return text[start : position + 1]
    return None


def function_block(text: str, anchor: str) -> str | None:
    """جسم الدالة بعد [anchor] — **يتخطّى قائمة المعاملات** أولاً.

    التنبيه الذي جعل هذا اللازم: في Dart تأتي معاملات `{}` **قبل** قوس الجسم:

        GoalballGestureDecision evaluateGoalballGesture(
          double dx, double dy, {bool isRelease = false}) { ... }

    فالبحث عن أول `{` بعد التوقيع يقع على **قائمة المعاملات** لا على الجسم،
    فيعود جسمٌ لا يحمل الحارس وتبدو الفحوص فاشلة والكود سليماً — عطل في
    الأداة لا في المُدقَّق.
    """
    index = text.find(anchor)
    if index < 0:
        return None
    paren = text.find("(", index)
    if paren < 0:
        return None
    depth = 0
    position = paren
    while position < len(text):
        character = text[position]
        if character == "(":
            depth += 1
        elif character == ")":
            depth -= 1
            if depth == 0:
                break
        position += 1
    brace = text.find("{", position)
    if brace < 0:
        return None
    return balanced_braces(text, brace)


def statement(text: str, anchor: str) -> str | None:
    """من [anchor] إلى أول `;` — للدوال المعرَّفة بـ`=>` (بلا جسم محصور)."""
    index = text.find(anchor)
    if index < 0:
        return None
    end = text.find(";", index)
    return None if end < 0 else text[index : end + 1]


def signature(text: str, anchor: str) -> str | None:
    """من [anchor] إلى قوس الجسم **دون** الجسم — أي التوقيع بقائمة معاملاته."""
    index = text.find(anchor)
    if index < 0:
        return None
    paren = text.find("(", index)
    if paren < 0:
        return None
    depth = 0
    position = paren
    while position < len(text):
        character = text[position]
        if character == "(":
            depth += 1
        elif character == ")":
            depth -= 1
            if depth == 0:
                break
        position += 1
    brace = text.find("{", position)
    if brace < 0:
        return None
    return text[index:brace]


def strip_comments(source: str) -> str:
    source = re.sub(r"/\*.*?\*/", "", source, flags=re.S)
    source = re.sub(r"//[^\n]*", "", source)
    return source


def normalise(source: str) -> str:
    """النصّ بلا أي فراغ — للمقارنة **الدلالية** بدل النصّ الحرفي.

    **ولماذا هذا ضروري هنا؟** لأن عقد المرآة يُقاس بترتيب الفروع وتركيب الدوال،
    لا بتنسيق الشيفرة. والمطابقة الحرفية تنكسر عند أي إعادة تنسيق سليمة (كسر
    سطر داخل تعبير، أو إزاحة) فتُعلن انحرافاً في العقد وهو قائم. وقد وقع ذلك
    فعلاً: انظر تعليق «فرع الوسط» في القسم الثالث.
    """
    return re.sub(r"\s+", "", source)


def main() -> int:
    logic_raw = read(LOGIC)
    layer_raw = read(LAYER)
    room_raw = read(ROOM)
    worker_raw = read(WORKER)

    logic = strip_comments(logic_raw)
    layer = strip_comments(layer_raw)
    room = strip_comments(room_raw)
    worker = strip_comments(worker_raw)

    print("── 1. المنطق: معامل الرفع وحارس المخالفة ──")

    logic_signature = signature(
        logic, "GoalballGestureDecision evaluateGoalballGesture("
    )
    check(
        "evaluateGoalballGesture يعلن isRelease (وإلا فلا مخرج للحسم عند الرفع)",
        logic_signature is not None and "bool isRelease = false" in logic_signature,
        "المعامل غير موجود في التوقيع",
    )

    helper = statement(logic, "bool contradictsGoalballExpectation(")
    check(
        "contradictsGoalballExpectation موجودة وتتجاهل التوقّع الغائب",
        helper is not None
        and "expected != null" in helper
        and "expected.isNotEmpty" in helper
        and "direction != expected" in helper,
        "الجسم لا يطابق العقد",
    )

    check(
        "deferContradiction تُعرَّف بالمخالفة **و** عدم الرفع معاً",
        re.search(
            r"deferContradiction\s*=\s*contradictsGoalballExpectation\([^)]*\)\s*&&\s*!isRelease",
            logic,
        )
        is not None,
        "الصيغة تغيّرت",
    )

    body = function_block(logic, "GoalballGestureDecision evaluateGoalballGesture(") or ""
    guards = re.findall(r"if \(deferContradiction\) return [^;]+;", body)
    check(
        "الحارس موجود على الفرعين (رأسي وأفقي) — لا على أحدهما",
        len(guards) == 2,
        f"عدد الحارسين = {len(guards)}",
    )

    print("")
    print("── 2. الودجة: تمرير الرفع من موضعه الصحيح وحده ──")

    finish = function_block(layer, "void _finishPointer(")
    check(
        "_finishPointer تُقيّم مع isRelease: true",
        finish is not None and re.search(r"_evaluate\([^;]*isRelease:\s*true", finish) is not None,
        "التمرير مفقود ⇒ المنطق سليم والعطل قائم في التطبيق",
    )

    move = function_block(layer, "void _movePointer(")
    check(
        "_movePointer لا تمرّر isRelease (وإلا صار الحسم فورياً كما كان)",
        move is not None and "isRelease" not in move,
        "التمرير موجود أثناء الحركة",
    )

    cancel = function_block(layer, "void _cancelPointer(")
    check(
        "_cancelPointer لا تُرسل شيئاً (الإيماءة الملغاة ليست قصداً)",
        cancel is not None and "_evaluate" not in cancel,
        "الإلغاء يُقيّم",
    )

    evaluate_body = function_block(layer, "void _evaluate(")
    evaluate_signature = signature(layer, "void _evaluate(")
    check(
        "_evaluate تقبل isRelease وتمرّرها إلى المنطق",
        evaluate_signature is not None
        and "bool isRelease = false" in evaluate_signature
        and evaluate_body is not None
        and re.search(r"isRelease:\s*isRelease", evaluate_body) is not None,
        "السلسلة مقطوعة",
    )

    print("")
    print("── 3. عقد التوقّع بين الخادم والعميل (انحرافه صامت تماماً) ──")

    server = function_block(worker, "expectedDefenseGesture() {")
    check(
        "الخادم: up/down من اتجاه الرمية، والوسط من **المهاجم**",
        server is not None
        and re.search(r"direction\s*===\s*'up'\s*\|\|\s*this\.state\.direction\s*===\s*'down'", server)
        is not None
        and "attackerId === this.state.playerOne?.id ? 'left' : 'right'" in server,
        "صيغة الخادم تغيّرت",
    )

    mirror = function_block(room, "String? _expectedGoalballDefenseDirection(")
    check(
        "العميل: up→'up' و down→'down' حرفياً",
        mirror is not None
        and re.search(r"GoalballDirection\.up:\s*return 'up';", mirror) is not None
        and re.search(r"GoalballDirection\.down:\s*return 'down';", mirror) is not None,
        "المرآة لا تطابق الخادم ⇒ كل صدّ سليم يُرفض",
    )
    check(
        "العميل: لا توقّع على حامل الكرة (فهو المهاجم لا المدافع)",
        mirror is not None and "ballHolderId == userId) return null" in mirror,
        "التوقّع يُفرض على المهاجم أيضاً",
    )

    # ── فرع «الوسط»: يُقاس **بالدلالة** لا بنصّ حرفي ──────────────────────
    #
    # **العطل المقيس الذي جاءت هذه الكتلة لإصلاحه.** كان الفحص هنا يطلب في
    # العميل النصّ الحرفي `ballHolderId == match.playerOneId ? 'left' : 'right'`.
    # وكان مطابقاً للواقع يوم كُتب (`91280e8`: كان العميل
    # `return match.ballHolderId == match.playerOneId ? 'left' : 'right';`).
    # ثم تطوّر **الطرفان معاً**: الخادم أضاف فرعَي `orientation`، والعميل أضاف
    # الجهة المشتركة (`_goalballSharedSide`/`_goalballOppositeSide`) ووعي نمط
    # الفرق. فغاب النصّ الحرفي وصار الحارس **أحمر كاذباً** والطرفان متطابقان
    # سلوكياً — وذلك أسوأ من غياب الحارس: من يرى الأحمر الكاذب يتعلّم تجاهل
    # الأداة كلها، فيسقط الحارس الحقيقي معه.
    #
    # **ولماذا عفن بصمت؟** لأن **لا طفرة** في
    # `tool/falsify_goalball_gesture.py` كانت تُسقط هذا الفحص: حارس بلا مكذِّب
    # يعفن بلا إنذار، والفحص الحرفي يعفن أسرع لأنه ينكسر عند كل إعادة تنسيق
    # سليمة. فالعلاج مزدوج: قياس بالدلالة (هنا)، وتكذيب في
    # `tool/falsify_goalball_mirror_contract.py` — وهو **بلا `dart run`** فيعمل
    # في كل بيئة، بما فيها هذه التي تحجب إشعال العمليّات على دارت.
    #
    # **وحجّة التكافؤ التي يقوم عليها الفحص** (لا يُترك التكافؤ مسلَّمةً):
    # الخادم يشتقّ جهة الوسط من `attackerId === playerOne?.id`، والعميل من
    # `teamAIds.contains(ballHolderId)`. والتكافؤ قائم لأن:
    #   (أ) `attackerId` هو الرامي، ولا يُقبل الرمي إلا من **حامل الكرة**
    #       (`isCurrentHolder` في `throwBall`) — فلا يفترقان أثناء الرمية؛
    #   (ب) `ballHolderId` لا يُكتب إلا بأحد مقعدَي **الزوج النشط**: مقعد
    #       `playerOne` أو `attackerId` أو `defenderId` (وهو `otherPlayer`
    #       أي المقعد الآخر) أو مقعد الزوج الجديد عند التبديل.
    # والفرضيّتان (أ) و(ب) محروستان أدناه، فلو انتقضت إحداهما سقط الفحص
    # **قبل** أن يُقرأ التكافؤ كمسلَّمة.

    server_norm = normalise(server or "")
    server_side = dict(
        re.findall(r"orientation==='(\w+)'\)return'(\w+)';", server_norm)
    )
    shared_block = normalise(function_block(room, "String? _goalballSharedSide(") or "")
    client_side = dict(
        re.findall(r"orientation=='(\w+)'\)return'(\w+)';", shared_block)
    )
    flip = re.search(
        r"side=='(\w+)'\?'(\w+)':'(\w+)'",
        normalise(statement(room, "String _goalballOppositeSide(") or ""),
    )

    def flipped(side: str) -> str | None:
        """ناتج `_goalballOppositeSide(side)` — **مقروءاً** من نصّ الدالة لا مفترضاً."""
        if flip is None:
            return None
        test, when_true, when_false = flip.groups()
        return when_true if side == test else when_false

    client_effective = {key: flipped(value) for key, value in client_side.items()}

    check(
        "العميل: الجهة المشتركة تُقلب فتُطابق الخادم تماماً "
        "(‎sameRight→left‎ · ‎sameLeft→right‎)",
        server_side == {"sameRight": "left", "sameLeft": "right"}
        and client_effective == server_side,
        f"الخادم {server_side or '∅'} مقابل العميل {client_effective or '∅'}",
    )

    mirror_norm = normalise(mirror or "")
    orientation_at = mirror_norm.find("_goalballOppositeSide(sharedSide)")
    fallback_at = mirror_norm.find("returnholderIsTeamA?")
    check(
        "العميل: الجهة المشتركة **تُطبَّق** في المرآة قبل الاشتقاق البديل",
        mirror is not None
        and "_goalballSharedSide(match)" in mirror_norm
        and orientation_at >= 0
        and fallback_at > orientation_at
        and server_norm.find("'sameRight'") < server_norm.find("attackerId"),
        "فرع الجهة المشتركة غائب أو لا يسبق الاشتقاق البديل ⇒ انحراف صامت",
    )

    check(
        "العميل: الوسط من حامل الكرة مع وعي الفرق، وفرقة A → 'left' (كالخادم)",
        mirror is not None
        and "finalholderIsTeamA=match.isTeamMode"
        "?match.teamAIds.contains(match.ballHolderId)"
        ":match.ballHolderId==match.playerOneId;" in mirror_norm
        and "returnholderIsTeamA?'left':'right';" in mirror_norm,
        "اشتقاق جهة الوسط في العميل لم يعد مطابقاً للخادم",
    )

    # ── فرضيّتا التكافؤ أعلاه، محروستان ──
    holders = [
        value.strip()
        for value in re.findall(
            r"this\.state\.ballHolderId\s*=(?!=)\s*([^;]+);", worker
        )
    ]
    allowed_holders = {
        "this.state.playerOne.id",
        "this.state.attackerId",
        "defenderId",
        "isTeamA ? newPlayerOne.id : newPlayerTwo.id",
    }
    check(
        "الخادم: الكرة لا تُوضع إلا في يد مقعد من الزوج النشط "
        "(أساس تكافؤ `teamAIds` مع `playerOne`)",
        bool(holders) and set(holders) <= allowed_holders,
        f"مواضع كتابة جديدة لـ`ballHolderId`: {sorted(set(holders) - allowed_holders)}",
    )

    other = function_block(worker, "otherPlayer(uid) {") or ""
    other_returns = [
        normalise(value) for value in re.findall(r"return\s+([^;]+);", other)
    ]
    check(
        "الخادم: `otherPlayer` لا يخرج عن المقعدين (فلا ينتقض تكافؤ الزوج النشط)",
        other_returns
        == ["this.state.playerTwo?.id||''", "this.state.playerOne?.id||''", "''"],
        f"مخرجات `otherPlayer` تغيّرت: {other_returns or '∅'}",
    )

    print("")
    print("── 4. الاتجاه المُرسل يبقى الإيماءة نفسها بلا تحويل ──")

    dispatch = function_block(room, "void _handleGoalballGesture(")
    check(
        "الصدّ يُرسل بالإيماءة كما هي (لا تُقلب ولا تُترجم)",
        dispatch is not None
        and re.search(r"_sendGoalballDefense\(client,\s*gesture\)", dispatch) is not None,
        "الإيماءة تُحوَّل قبل الإرسال",
    )

    print("")
    if failures:
        print(f"{len(failures)} FAILURE(S)")
        return 1
    print("ALL PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
