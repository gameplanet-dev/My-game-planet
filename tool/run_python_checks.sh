#!/usr/bin/env bash
# ─────────────────────────────────────────────────────────────────────────────
# تشغيل أدوات فحص طبقة بايثون في `tool/` — في أمر واحد.
#
# **لماذا هذا الملف؟**
# قياس (2026-09-26): ثمانية عشر ملف `.py` وملف `.mjs` في `tool/` **لا يستدعيها
# شيء إطلاقاً** — لا مشغّل، ولا `package.json`، ولا `.github/workflows`.
# والمشغّلان الموجودان لا يعرفان بايثون إلا كمُفسِّر داخلي.
#
# **وقاعدة الفشل — نفس عُرف `dart_checks_baseline.txt`:**
#   يفشل المشغّل عند **كسر جديد** وحده، لا عند عطل معروف ومُصرَّح به.
#
# **والتصنيف في `tool/python_checks.txt` صريح عمداً لا تلقائي**، لأن أدوات هذه
# الطبقة **تكتب ملفات** (تُضيف ترجمات، تُصلح ترميزاً، تُعيد كتابة مصادر، ومنها
# `purge_birth_date.py` الذي يحذف حقلاً و`uninstall_game_package.mjs` الذي يزيل
# حزمة). فالاكتشاف التلقائي هنا يعني تشغيل أدوات تعدّل الشجرة عند كل فحص.
#
# **وما خرج عن التصنيف يُطبع بصوت عالٍ ولا يُفشل المشغّل.** وقد كان ذلك ٤٤ ملفاً
# إضافياً في `tool/` (٢٢ بايثون · ٢٢ جافاسكربت)، وأكثرها يبدو حرّاساً بأسمائه
# (`check_*.mjs` · `falsify_*.mjs`). **وصُنّفت كلّها في دفعة ٢٠٢٦-٠٩-٢٦** بقياس
# فرديّ لكل ملف (تشغيل · رمز خروج · بصمة `git diff` قبله وبعده) — فصار الخارج عن
# التصنيف صفراً، والتنبيه أدناه يبقى شبكة أمان لحارس جديد لا يُصنَّف.
# **والموازنة مقصودة:** مشغّل أحمر يوم إنشائه يُتجاهَل فيصير زينة — وهي العلّة
# التي وُلد هذا الملف لإزالتها. فالفجوة **تُعلَن في كل تشغيل** بدل أن تُفشل
# المشغّل، والتصنيف يجرى تدريجياً بقياس لا بتخمين.
#
# **والمخرَج UTF-8 صريحاً** لأن الطرفية عند المستخدم عربية، و`cut`/`tail` في
# أنابيب العرض تُشوّه العربية إن لم يُثبَّت الترميز.
#
# الاستعمال:
#     bash tool/run_python_checks.sh                        # كل المصنَّفة
#     bash tool/run_python_checks.sh check_room_flows.py     # واحدة بعينها
# ─────────────────────────────────────────────────────────────────────────────
set -o pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT" || exit 1

PYTHON="C:/Users/Oussa/.workbuddy-ai/binaries/python/versions/3.13.12/python.exe"
if [ ! -x "$PYTHON" ]; then
  PYTHON="python"
fi

"$PYTHON" - "$@" <<'PYEOF'
"""يشغّل أدوات فحص بايثون المصنَّفة، ويقارن النتيجة بحالتها المُصرَّح بها."""
import glob
import os
import subprocess
import sys
import time

if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8")

MANIFEST = os.path.join("tool", "python_checks.txt")
STATUSES = ("pass", "open", "broken", "skip")


def read_manifest():
    """يقرأ التصنيف: name :: status :: reason.

    ويرفض بصوت عالٍ أي سطر لا يُفهم: تصنيفٌ مغلوط صامت يعني أداة تُشغَّل بغير
    ما قُصد، أو لا تُشغَّل بغير ما قُصد — وكلاهما أسوأ من الفشل الصريح.
    """
    entries = {}
    if not os.path.exists(MANIFEST):
        raise SystemExit("ملف التصنيف مفقود: %s" % MANIFEST)
    with open(MANIFEST, encoding="utf-8") as handle:
        for number, raw in enumerate(handle, 1):
            line = raw.strip()
            if not line or line.startswith("#"):
                continue
            parts = [p.strip() for p in line.split("::")]
            if len(parts) < 2 or parts[1] not in STATUSES:
                raise SystemExit(
                    "سطر %d في %s لا يُفهم: %r — الصيغة: name :: status :: reason"
                    % (number, MANIFEST, line)
                )
            entries[parts[0]] = (parts[1], parts[2] if len(parts) > 2 else "")
    return entries


def unclassified(entries):
    """كل أداة بايثون/JS في `tool/` ليست في التصنيف — تُمنع العتمة."""
    out = []
    for path in sorted(glob.glob(os.path.join("tool", "*.py"))):
        name = os.path.basename(path)
        if name not in entries:
            out.append(name)
    for path in sorted(glob.glob(os.path.join("tool", "*.mjs"))):
        name = os.path.basename(path)
        if name not in entries:
            out.append(name)
    return out


def last_meaningful(text):
    for line in reversed(text.splitlines()):
        stripped = line.strip()
        if stripped:
            return stripped
    return "(لا مخرَج)"


def main():
    entries = read_manifest()
    wanted = sys.argv[1:]
    if wanted:
        names = [n for n in wanted]
    else:
        names = [n for n, (status, _r) in entries.items() if status != "skip"]

    env = dict(os.environ)
    # ترميز صريح: العربية في مخرَج الأداة تُقرأ في Notepad، لا في وحدة تحكّم عربية.
    env["PYTHONIOENCODING"] = "utf-8"
    env["PYTHONUTF8"] = "1"
    env["NO_COLOR"] = "1"

    skipped = [n for n, (s, _r) in entries.items() if s == "skip"]
    print("── أدوات فحص بايثون ──")
    print("(%d مصنَّفة · %d تُشغَّل · %d متجاوَزة بسبابها)"
          % (len(entries), len(names), len(skipped)))
    print()

    ok, still_open, still_broken, healed, broke = [], [], [], [], []
    started = time.time()

    for name in names:
        status, reason = entries.get(name, ("غير مصنَّف", ""))
        if status == "skip":
            print("متجاوَز      : %s   (%s)" % (name, reason or "بلا سبب مكتوب"))
            continue

        path = os.path.join("tool", name)
        if not os.path.exists(path):
            print("مفقود        : %s   ← مُدرَج في التصنيف وغير موجود في tool/" % name)
            broke.append(name)
            continue

        interpreter = "node" if name.endswith(".mjs") else sys.executable
        try:
            done = subprocess.run(
                [interpreter, path], cwd=os.getcwd(), env=env, check=False,
                capture_output=True, text=True, encoding="utf-8", errors="replace",
                timeout=300,
            )
            code = done.returncode
            out = (done.stdout or "") + (done.stderr or "")
        except subprocess.TimeoutExpired:
            code = 124
            out = "انتهت المهلة (300 ثانية)"

        if code == 0:
            if status in ("open", "broken"):
                healed.append(name)
                print("عاد سليماً  : %s   ← مُصنَّف «%s»! حدِّث سطره في %s"
                      % (name, status, MANIFEST))
            else:
                ok.append(name)
                print("سليم        : %s" % name)
            continue

        if status == "pass":
            broke.append(name)
            print("✘ كسر جديد  : %s   (رمز الخروج %s)" % (name, code))
            print("              آخر سطر: %s" % last_meaningful(out)[:110])
        elif status == "open":
            still_open.append(name)
            print("عطل قائم    : %s   (رمز الخروج %s)" % (name, code))
            print("              %s" % (reason or "بلا سبب مكتوب")[:110])
        else:
            still_broken.append(name)
            print("معطوبة      : %s   (رمز الخروج %s)" % (name, code))
            print("              %s" % (reason or "بلا سبب مكتوب")[:110])

    dark = unclassified(entries)

    print()
    print("── الخلاصة ──")
    print("سليمة        : %d" % len(ok))
    print("عطل قائم     : %d   (مُصرَّح به بسببه في %s)" % (len(still_open), MANIFEST))
    print("معطوبة       : %d   (الأداة نفسها لا تعمل)" % len(still_broken))
    print("متجاوَزة     : %d   (ليست حارساً أو تحتاج شبكة)" % len(skipped))
    print("كسر جديد     : %d" % len(broke))
    if healed:
        print("عادت سليمة  : %d  ← حدِّث التصنيف" % len(healed))
    if dark:
        print("غير مصنَّفة   : %d  ← أضفها إلى %s" % (len(dark), MANIFEST))
    print("الزمن: %.0f ثانية" % (time.time() - started))

    if dark:
        print()
        print("⚠ %d ملفاً في tool/ خارج التصنيف — لا يعرف أحد أيّها حارس وأيّها كاتب." % len(dark))
        print("   تُطبع بصوت عالٍ في كل تشغيل عمداً، ولا تُفشل المشغّل:")
        print("   مشغّل أحمر يوم إنشائه يُتجاهَل فيصير زينة — وهي العلّة التي وُلد هذا الملف لها.")
        print("   والإصلاح سطر واحد لكل ملف في %s (pass · open · broken · skip)." % MANIFEST)
        for name in dark:
            print("   - %s" % name)

    if broke:
        print()
        print("✘ فشل: %d أداة كُسرت حديثاً." % len(broke))
        for name in broke:
            print("   - %s" % name)

    return 1 if broke else 0


raise SystemExit(main())
PYEOF
