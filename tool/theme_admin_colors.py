"""استبدال الألوان الثابتة في شاشات الإدارة برموز دلالية من الثيم.

السكربت نصّي ومقصود: يُشغَّل مرة واحدة، ثم يُتحقق بـ`flutter analyze`.
لا يستخدم regex عاماً على كل الملف، بل قائمة استبدالات مرتّبة (الأطول أولاً)
حتى لا يُستبدل `Colors.amber.shade800` كـ`Colors.amber`.
"""
import io
import os
import re
import sys

ROOT = r"C:\Users\Oussa\StudioProjects\GamePlanet_source_with_out_ads"
FILES = [
    r"lib\src\features\admin\presentation\admin_center_screen.dart",
    r"lib\src\features\admin\presentation\admin_maintenance_screen.dart",
    r"lib\src\features\admin\presentation\admin_ticket_detail_screen.dart",
    r"lib\src\features\admin\presentation\admin_users_screen.dart",
]

# 1) أزواج (خلفية + لون نص) — تُعالج قبل الخريطة العامة حتى يأخذ النص
#    اللون المرافق الصحيح لخلفيته في الوضعين الداكن والفاتح.
PAIRS = [
    (
        r"backgroundColor:\s*Colors\.green,(\s*)foregroundColor:\s*Colors\.white,",
        r"backgroundColor: context.gp.success,\1foregroundColor: context.gp.onSuccess,",
    ),
    (
        r"backgroundColor:\s*Colors\.amber\.shade900,(\s*)foregroundColor:\s*Colors\.white,",
        r"backgroundColor: context.gp.warning,\1foregroundColor: context.gp.onWarning,",
    ),
    (
        r"backgroundColor:\s*Colors\.amber\.shade800,(\s*)foregroundColor:\s*Colors\.white,",
        r"backgroundColor: context.gp.warning,\1foregroundColor: context.gp.onWarning,",
    ),
    (
        r"backgroundColor:\s*Colors\.indigo\.shade700,(\s*)foregroundColor:\s*Colors\.white,",
        r"backgroundColor: context.gp.info,\1foregroundColor: context.gp.onInfo,",
    ),
    (
        r"backgroundColor:\s*Colors\.orange,(\s*)foregroundColor:\s*Colors\.white,",
        r"backgroundColor: context.gp.warning,\1foregroundColor: context.gp.onWarning,",
    ),
]

# 2) الخريطة العامة. الترتيب مهم: الأكثر تحديداً أولاً.
COLOR_MAP = [
    ("Colors.amber.shade900", "context.gp.warning"),
    ("Colors.amber.shade800", "context.gp.warning"),
    ("Colors.amber.shade700", "context.gp.warning"),
    ("Colors.amber.shade100", "context.gp.warningSurface"),
    ("Colors.amber", "context.gp.warning"),
    ("Colors.green", "context.gp.success"),
    ("Colors.orange", "context.gp.warning"),
    ("Colors.indigo.shade700", "context.gp.info"),
    ("Colors.redAccent", "Theme.of(context).colorScheme.error"),
    ("Colors.red", "Theme.of(context).colorScheme.error"),
    ("Colors.grey", "context.gp.offline"),
]

IMPORTS = [
    "import '../../../core/theme/gameplanet_semantics.dart';",
]


def process(path: str) -> tuple[int, int]:
    full = os.path.join(ROOT, path)
    with io.open(full, "r", encoding="utf-8") as fh:
        text = fh.read()
    original = text

    for pattern, repl in PAIRS:
        text = re.sub(pattern, repl, text)

    for old, new in COLOR_MAP:
        text = text.replace(old, new)

    # أي `Colors.white` متبقٍّ كان لون نص على خلفية ملوّنة: نأخذه من
    # `onPrimary` الذي يضمن التباين في الوضعين.
    text = text.replace(
        "foregroundColor: Colors.white,",
        "foregroundColor: Theme.of(context).colorScheme.onPrimary,",
    )
    text = text.replace(
        "color: Colors.white,",
        "color: Theme.of(context).colorScheme.onPrimary,",
    )

    # إزالة `const` من أي سطر صار يعتمد على `context` أو `Theme.of(context)`.
    lines = text.split("\n")
    for i, line in enumerate(lines):
        if ("context.gp" in line or "Theme.of(context)" in line) and re.search(
            r"\bconst\s+[A-Z]", line
        ):
            lines[i] = re.sub(r"\bconst\s+", "", line, count=1)
    text = "\n".join(lines)

    if text != original:
        if "gameplanet_semantics.dart" not in text:
            anchor = "import '../../../core/l10n/app_strings.dart';"
            if anchor in text:
                text = text.replace(
                    anchor, anchor + "\n" + IMPORTS[0], 1
                )
            else:
                first_rel = re.search(r"^import '\.\./.*?';$", text, re.M)
                if first_rel:
                    text = (
                        text[: first_rel.start()]
                        + IMPORTS[0]
                        + "\n"
                        + text[first_rel.start():]
                    )
        with io.open(full, "w", encoding="utf-8") as fh:
            fh.write(text)
    return (len(original), len(text))


if __name__ == "__main__":
    for path in FILES:
        before, after = process(path)
        print(f"{path}: {before} -> {after}")
    print("done")
