#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""تكذيب **عقد المرآة** بين الخادم والعميل في كرة الهدف — بلا `dart run`.

**لماذا ملف مستقلّ؟** لأن `tool/falsify_goalball_gesture.py` يُشغّل `dart run`
على ثلاثة أدوات، وقياس هذه البيئة (٢٠٢٦-١٠-٠٧) يقول إن **أي** عمليّة دارت
تُشعل عمليّة أخرى تفشل:

    dart run tool/goalball_logic_check.dart
    → CreateFile failed 231 (All pipe instances are busy)
    → ProcessException: All pipe instances are busy (process_win.cc:744)
      Command: cmd.exe /c dart.exe compile kernel …

(وهي العلّة نفسها في `dart compile` و`flutter`.) فالمكذِّب الكبير **لا يعمل على
هذا الجهاز إطلاقاً**، ومعه يسقط تكذيب عقد المرآة — وهو العقد الذي انحرافه
**صامت تماماً**: لا خطأ ولا سجل، صدٌّ سليم يُرفض ويُهتزّ الهاتف بلا سبب.

فالمكذِّب هنا يقيس ما **لا يحتاج دارت**: النصّ وحده. ولذلك يعمل في كل بيئة.

**وما الذي يكذّبه؟** القسم الثالث من `tool/audit_goalball_gesture_wiring.py`
وحده — مرآة الاتجاه المتوقّع: `up`/`down` · الجهة المشتركة (`orientation`) ·
نمط الفرق · فرضيّتا التكافؤ. وكل طفرة تُنزع **وحدها**، ويُقارَن **مجموع الحالات
الساقطة** بمجموعة متوقّعة سلفاً — لا «سقط شيء ما». وطفرة تُسقط حالةً غير
متوقّعة تعني أن فهمنا للعقد خاطئ، لا أن الطفرة جيدة.

**ولا يلمس الشجرة الحقيقية إطلاقاً** (بخلاف المكذِّب الكبير الذي يزرع في الملف
المتعقَّب ثم يُعيده في `finally`): ينسخ الملفات التي يقرأها الحارس إلى مجلد
مؤقّت بالبنية النسبية نفسها، ويطفّر **النسخ**. فلا حاجة إلى استعادة، ولا خطر أن
يبقى المستودع مُطفَّراً بعد انهيار — ويُثبَت عدم اللمس ببصمة تُقارَن قبل/بعد.

شغّلها: python tool/falsify_goalball_mirror_contract.py
"""

from __future__ import annotations

import hashlib
import os
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
AUDIT = ROOT / "tool" / "audit_goalball_gesture_wiring.py"

CLIENT = "lib/src/features/rooms/presentation/room_detail/room_detail_goalball.dart"
WORKER = "agora_token_worker/src/goalball_match.js"

# كل ما يقرأه الحارس. تُنسَخ هذه بالبنية النسبية نفسها إلى الشجرة المؤقّتة،
# فيصير `ROOT` داخل الحارس هو المجلد المؤقّت — والطفرة تقع على النسخة.
READS = (
    "tool/audit_goalball_gesture_wiring.py",
    "lib/src/features/games/domain/goalball_gesture_logic.dart",
    "lib/src/features/games/presentation/goalball_gesture_layer.dart",
    CLIENT,
    WORKER,
)

# ── مقاطع مميّزة من أسماء الحالات (تُطابَق بالاحتواء، والطابقة مجموعية) ──

C_UP = "العميل: up"
C_ORIENT = "الجهة المشتركة تُقلب"
C_APPLIED = "الجهة المشتركة **تُطبَّق**"
C_FALLBACK = "مع وعي الفرق"
C_HOLDERS = "مقعد من الزوج النشط"
C_OTHER = "`otherPlayer` لا يخرج"

# ───────────────────────────────────────────────────────────────────────────
# الطفرات: (الاسم، الملف، القديم، الجديد، مجموعة الحالات المتوقّعة سقوطها، البيان)
# ───────────────────────────────────────────────────────────────────────────
MUTATIONS: list[tuple[str, str, str, str, set[str], str]] = [
    (
        "1. قلب مرآة العميل في الفرع الرأسي (down ← up)",
        CLIENT,
        "      case GoalballDirection.down:\n        return 'down';\n",
        "      case GoalballDirection.down:\n        return 'up';\n",
        {C_UP},
        'انحراف صامت تماماً: كل صدٍّ لرمية سفلية يُرفض ويُهتزّ الهاتف. '
        'وهو الفحص الوحيد الذي كان يغطّيه المكذِّب الكبير (طفرة ‎6‎ هناك) — '
        'ونُقل هنا ليعمل في كل بيئة.',
    ),
    (
        "2. نزع فرع الجهة المشتركة من العميل",
        CLIENT,
        "        final sharedSide = _goalballSharedSide(match);\n"
        "        if (sharedSide != null) return _goalballOppositeSide(sharedSide);\n",
        "",
        {C_APPLIED},
        'يصير العميل يشتقّ جهة الوسط من هوية الحامل وحده، والخادم من `orientation` '
        'أوّلاً ⇒ في نمط «اللعب في نفس الجهة» يُرفض كل صدّ سليم.',
    ),
    (
        "3. جعل عكس الجهة بلا أثر في العميل",
        CLIENT,
        "  String _goalballOppositeSide(String side) => "
        "side == 'right' ? 'left' : 'right';\n",
        "  String _goalballOppositeSide(String side) => "
        "side == 'right' ? 'right' : 'left';\n",
        {C_ORIENT},
        'الفرع يُطبَّق لكن **بغير قلب** ⇒ `sameRight` يُترجم إلى `right` والخادم '
        'يطلب `left`. ولا تُكشف هذه بطفرة «نزع الفرع» لأنها تفترض الفرع قائماً.',
    ),
    (
        "4. قلب جهة العميل في نمط الفرق (فرقة A → right)",
        CLIENT,
        "        return holderIsTeamA ? 'left' : 'right';\n",
        "        return holderIsTeamA ? 'right' : 'left';\n",
        {C_FALLBACK},
        'الاتجاه نفسه الذي كان الحارس الحرفي القديم يحرسه — والآن بالدلالة: '
        'الخادم يقول «المهاجم = المقعد الأول ⇒ left»، والعميل يقول العكس.',
    ),
    (
        "5. نزع وعي نمط الفرق من العميل",
        CLIENT,
        "        final holderIsTeamA = match.isTeamMode\n"
        "            ? match.teamAIds.contains(match.ballHolderId)\n"
        "            : match.ballHolderId == match.playerOneId;\n",
        "        final holderIsTeamA = match.ballHolderId == match.playerOneId;\n",
        {C_FALLBACK},
        'في نمط الفرق يتطابق الحامل مع `playerOne` **بالغلبة** لا بالضرورة '
        '(الزوج النشط يتبدّل بـ`activePairIndex`) ⇒ تُرفض صدّات أعضاء الفرقة '
        'غير النشطين.',
    ),
    (
        "6. كتابة الكرة إلى عضو غير نشط في الخادم",
        WORKER,
        "        this.state.ballHolderId = this.state.attackerId;\n",
        "        this.state.ballHolderId = this.state.teamA[1].id;\n",
        {C_HOLDERS},
        'ينتقض تكافؤ «الزوج النشط» الذي يقوم عليه الفحص: يصير `ballHolderId` '
        'عضواً في الفرقة لكنه **ليس** المقعد الأول ولا الثاني ⇒ تتفرّق مرآة '
        'العميل عن اشتقاق الخادم بلا أن يظهر خطأ.',
    ),
    (
        "7. إخراج `otherPlayer` عن المقعدين",
        WORKER,
        "    if (uid === this.state.playerOne?.id) "
        "return this.state.playerTwo?.id || '';\n",
        "    if (uid === this.state.playerOne?.id) "
        "return this.state.teamB[1]?.id || '';\n",
        {C_OTHER},
        '`defenderId` يأتي من `otherPlayer`، فخروجه عن المقعدين يُدخل الحامل '
        'المدافع في مجموعة خارج الزوج النشط — وهي الفرضيّة الثانية للتكافؤ.',
    ),
]


def normalise(text: str) -> str:
    """النصّ بلا أي فراغ — لمقارنة دلالية لا حرفية."""
    return re.sub(r"\s+", "", text)


def replace_once(source: str, old: str, new: str, label: str) -> str:
    """يستبدل مرة واحدة، ويرفض إن لم يكن الموضع **وحيداً** — وإلا فالطفرة مبهمة."""
    count = source.count(old)
    if count != 1:
        raise SystemExit(
            f"[{label}] الموضع ليس وحيداً ({count} مرة) — الطفرة غامضة:\n{old[:200]}"
        )
    return source.replace(old, new, 1)


def fail_names(output: str) -> list[str]:
    """أسماء الحالات الساقطة — مع تفادي أخذ التفصيل بعد الفاصل."""
    names = []
    for line in output.splitlines():
        stripped = line.strip()
        if not stripped.startswith("FAIL:"):
            continue
        name = stripped[len("FAIL:") :].strip()
        if "  → " in name:
            name = name.split("  → ")[0].strip()
        names.append(name)
    return names


def fingerprint() -> str:
    """بصمة الملفات المقروءة في **الشجرة الحقيقية** — لإثبات أنها لم تُلمس."""
    digest = hashlib.sha256()
    for relative in READS:
        digest.update(relative.encode("utf-8"))
        digest.update((ROOT / relative).read_bytes())
    return digest.hexdigest()[:16]


def main() -> int:
    before = fingerprint()

    env = dict(os.environ)
    # مخرَج عربي صريح الترميز: الحارس يطبع عربية، والأنبوب يخنقها بغير ذلك.
    env["PYTHONIOENCODING"] = "utf-8"
    env["PYTHONUTF8"] = "1"
    env["NO_COLOR"] = "1"

    failures = 0

    with tempfile.TemporaryDirectory(prefix="goalball-mirror-") as workspace:
        sandbox = Path(workspace)
        originals: dict[str, str] = {}
        for relative in READS:
            source = ROOT / relative
            if not source.exists():
                raise SystemExit(f"ملف مفقود في المستودع: {relative}")
            target = sandbox / relative
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(source, target)
            originals[relative] = source.read_bytes().decode("utf-8")

        audit = sandbox / "tool" / "audit_goalball_gesture_wiring.py"

        def run_audit() -> str:
            done = subprocess.run(
                [sys.executable, str(audit)],
                cwd=str(sandbox),
                env=env,
                capture_output=True,
                text=True,
                encoding="utf-8",
                errors="replace",
            )
            return (done.stdout or "") + (done.stderr or "")

        print("── الأساس: الحارس أخضر قبل أي طفرة ──")
        baseline_output = run_audit()
        if "ALL PASS" not in baseline_output:
            print("FAIL: الأساس ليس أخضر — لا معنى لتكذيب طفرة فوق أساس مكسور:")
            print(baseline_output[-2000:])
            return 1
        print("ok  : الحارس أخضر (0 حالة ساقطة)")

        for name, relative, old, new, expected, note in MUTATIONS:
            mutated = replace_once(originals[relative], old, new, name)
            target = sandbox / relative
            target.write_bytes(mutated.encode("utf-8"))

            try:
                actual = fail_names(run_audit())
            finally:
                target.write_bytes(originals[relative].encode("utf-8"))

            # كل سطر ساقط يجب أن يطابق مقطعاً **واحداً بالضبط**؛ فسطر لا يطابق
            # شيئاً = عطل لم نتوقّعه (فهمنا للعقد خاطئ، لا الطفرة جيدة).
            unmatched: list[str] = []
            matched: list[str] = []
            for hit in actual:
                hits = [token for token in expected if token in hit]
                if len(hits) == 1:
                    matched.append(hits[0])
                else:
                    unmatched.append(hit)

            missing = sorted(expected - set(matched))

            if not unmatched and not missing:
                print(f"ok  : {name}  ({len(expected)} حالة، مطابقة بالضبط)")
                print(f"        {note}")
            else:
                failures += 1
                print(f"FAIL: {name}")
                print(f"        {note}")
                for hit in unmatched:
                    print(f"        حالة ساقطة **غير متوقّعة**: {hit}")
                for token in missing:
                    print(f"        حالة متوقّعة **لم تسقط**: {token}")

        print("")
        print("── التحقق من الاستعادة: الحارس أخضر مرة أخرى ──")
        restored_output = run_audit()
        if "ALL PASS" not in restored_output:
            failures += 1
            print("FAIL: الشجرة المؤقّتة لم تُستعد — الحالات الساقطة:")
            for name in fail_names(restored_output):
                print(f"      {name}")
        else:
            print("ok  : النسخ استُعيدت والحارس أخضر")

    print("")
    after = fingerprint()
    if after != before:
        failures += 1
        print(f"FAIL: الشجرة الحقيقية تغيّرت ({before} → {after}) — كان يجب ألا تُلمس")
    else:
        print(f"ok  : الشجرة الحقيقية لم تُلمس (البصمة {before} مطابقة)")

    print("")
    if failures:
        print(f"{failures} FAILURE(S)")
        return 1
    print("ALL PASS")
    return 0


if __name__ == "__main__":
    sys.exit(main())
