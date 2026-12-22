"""تفنيد حرّاس مولّد الألعاب: كل حارس يُنقض، ويجب أن يُحمرّ اختباره.

**لماذا هذا الملف؟** هذه الدفعة لا تُصلح لعبة قائمة بل **القالب الذي تولد منه
كل لعبة قادمة**. واختبارٌ أخضر لا يُثبت أن الحارس يعمل؛ يُثبته أن ينقض الحارس
فيُحمرّ الاختبار. فحصٌ يبقى أخضر بعد نقض ما يحرسه ليس فحصاً بل تعليقٌ طويل.

**والطريقة:** لكل حالة نصّ أصلي (الإصلاح) ونصّ بديل (العطل). يُستبدل الأول
بالثاني، يُشغَّل ملف العقد، ثم يُستعاد الملف الأصلي في `finally` — مع بصمة
لكل ملف تُقارَن في النهاية وتُستعاد عند أي انحراف.

**وشرطٌ في كل طفرة:** أن تبقى الشيفرة **قابلة للتحليل** (`node --check`).
فطفرة تُسقط المترجم تُحمرّ الاختبار لسبب آخر — خطأ بناء لا عطل سلوكي — وتصير
الدليل كذباً. ولذلك تُكتب الطفرات بصيغ صحيحة (`if (false)`, `undefined`,
تعليق سطر كامل) لا بحذفٍ يعطّل البنية.

التشغيل من جذر المشروع:

    python tool/falsify_game_generator_guards.py

ويعيد رمز خروج 1 إن نجا أي حارس من التفنيد.
"""

import io
import os
import subprocess
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FLUTTER = r"C:\flutter\bin\flutter.bat"

CONTRACT_TEST = "test/game_generator_security_contract_test.dart"

# بيئة بلا وسيط: مصافحة flutter_tester على 127.0.0.1 تمرّ عبر الوسيط فترفض
# بـ`Invalid WebSocket upgrade request` — وهو خطأ لا علاقة له بالاختبار.
CLEAN_ENV = {
    key: value
    for key, value in os.environ.items()
    if key.upper() not in {"HTTP_PROXY", "HTTPS_PROXY", "ALL_PROXY"}
}
CLEAN_ENV["NO_PROXY"] = "127.0.0.1,localhost,::1"
CLEAN_ENV["no_proxy"] = "127.0.0.1,localhost,::1"

TEMPLATE = "tool/create_game_package_template.mjs"
IMPORTER = "tool/import_game_package.mjs"
UNINSTALLER = "tool/game_import/uninstall_game.mjs"
REGISTRY = "agora_token_worker/src/imported_games/imported_games_registry.js"
PRESENCE = "agora_token_worker/src/room_presence.js"
PROMPT = "tool/game_import/GAME_PACKAGE_PROMPT.md"
LEGACY = "gameplanet games promt.txt"

# ملفات JS تُفحص بـ`node --check` بعد الطفرة: طفرة تُسقط التحليل تُبطل الدليل.
JS_FILES = {TEMPLATE, IMPORTER, UNINSTALLER, REGISTRY, PRESENCE}


def read(relative):
    with io.open(os.path.join(ROOT, relative), encoding="utf-8") as handle:
        return handle.read()


def write(relative, text):
    with io.open(
        os.path.join(ROOT, relative), "w", encoding="utf-8", newline="\n"
    ) as handle:
        handle.write(text)


def run(command, cwd):
    completed = subprocess.run(
        command,
        cwd=cwd,
        env=CLEAN_ENV,
        stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT,
    )
    return completed.returncode, completed.stdout.decode("utf-8", "replace")


CASES = [
    # ── ١: الاستيراد من وحدة الصلاحيات يسقط ─────────────────────────────────
    {
        "name": "١ · قالب match لا يستورد فحص الصلاحية اللحظي",
        "file": TEMPLATE,
        "from": "import { refreshGamePermissions } from '../../game_permissions.js';",
        "to": "import { refreshGamePermissions } from '../../game_permissions_old.js';",
    },
    # ── ٢: أمر إداري يُسقَط من قائمة إعادة القراءة ──────────────────────────
    #
    # **والمرساة ليست `'add_bot',` وحدها.** الاسم يظهر أربع مرات في الملف:
    # مرتين في قائمة بروتوكول الحزمة (`protocol()`)، ومرة في `'type': 'add_bot'`،
    # ومرة في `adminCommands`. والاستبدال الأول كان يقع على قائمة البروتوكول
    # فيبقى الحارس سليماً — فيُقرأ الأحمر الكاذب «الفحص لا يحرس شيئاً».
    # والمرساة هنا تضمّ `'end_game'` الذي لا يظهر إلا في `adminCommands`.
    {
        "name": "٢ · أمر بوت لا يُعيد قراءة الصلاحية",
        "file": TEMPLATE,
        "from": "    'end_game',\n    'add_bot',",
        "to": "    'end_game',\n    'add_bot_legacy',",
    },
    # ── ٣: النداء نفسه يُستبدل بلا فحص ──────────────────────────────────────
    {
        "name": "٣ · الصلاحية تُقرأ من مكان لا يُستخدم",
        "file": TEMPLATE,
        "from": "const refreshed = await refreshGamePermissions(this.env, {",
        "to": "const refreshed = await Promise.resolve({",
    },
    # ── ٤: إضافة البوت تعود لمدير المباريات ─────────────────────────────────
    {
        "name": "٤ · إضافة البوت تسمح لمدير المباريات",
        "file": TEMPLATE,
        "from": "      case 'add_bot':\n        if (!isOwner) {",
        "to": "      case 'add_bot':\n        if (!canManageGame) {",
    },
    # ── ٥: الإشعار الداخلي يسقط ─────────────────────────────────────────────
    {
        "name": "٥ · إشعار الطرد الداخلي غير معالج",
        "file": TEMPLATE,
        "from": (
            "    if (\n"
            "      request.headers.get('x-gameplanet-internal') === 'room-presence' &&\n"
            "      new URL(request.url).pathname === '/member-removed'\n"
            "    ) {"
        ),
        "to": "    if (false) {",
    },
    # ── ٦: الإغلاق يعود عادياً فلا يتوقف العميل ─────────────────────────────
    {
        "name": "٦ · المطرود يُغلق مقبسه برمز عادي",
        "file": TEMPLATE,
        "from": "close(4001, 'removed_from_room')",
        "to": "close(1000, 'closed')",
    },
    # ── ٧: الرمز يعود إلى الرابط ────────────────────────────────────────────
    {
        "name": "٧ · رمز المصادقة يعود إلى رابط WebSocket",
        "file": TEMPLATE,
        "from": "        if (spectator) 'spectator': 'true',",
        "to": "        'token': token,\n        if (spectator) 'spectator': 'true',",
    },
    # ── ٨: فحص رمز الإغلاق يسقط ─────────────────────────────────────────────
    {
        "name": "٨ · إعادة الاتصال تعود بعد الطرد",
        "file": TEMPLATE,
        "from": "if (closeCode == 4001 || closeCode == 1008) {",
        "to": "if (false) {",
    },
    # ── ٩: زر البوت يعود لمدير المباريات ────────────────────────────────────
    {
        "name": "٩ · زر إضافة البوت يظهر لمدير المباريات",
        "file": TEMPLATE,
        "from": "  if (!room.isOwner(currentUserId)) return;",
        "to": "  if (!room.hasGameManagementPermission(currentUserId)) return;",
    },
    # ── ١٠: التحديث يكفّ عن إزالة التسجيل القديم ────────────────────────────
    {
        "name": "١٠ · التحديث لا يزيل مدخل المعجم القديم",
        "file": IMPORTER,
        "from": "removeCatalogEntry(gameDefinition, id).text",
        "to": "gameDefinition",
    },
    # ── ١١: ملف السجل يعود غير مكتوب في التحديث ─────────────────────────────
    {
        "name": "١١ · التحديث لا يكتب سجل Flutter",
        "file": IMPORTER,
        "from": "    [flutterRegistryPath, updatedFlutterRegistry],",
        "to": "    // [flutterRegistryPath, updatedFlutterRegistry],",
    },
    # ── ١٢: علامة سطر الربط تسقط من المستورد ────────────────────────────────
    {
        "name": "١٢ · المستورد لا يكتب ربط نوع الغرفة",
        "file": IMPORTER,
        "from": "workerBindings: '// GAME_IMPORT:BINDINGS',",
        "to": "workerBindings: '// GAME_IMPORT:BINDINGS_OLD',",
    },
    # ── ١٣: دالة الحلّ تُسقَط من السجل ──────────────────────────────────────
    {
        "name": "١٣ · سجل الألعاب لا يُصدّر دالة حلّ الربط",
        "file": REGISTRY,
        "from": "export function resolveImportedGameBinding(env, roomType) {",
        "to": "function resolveImportedGameBindingDisabled(env, roomType) {",
    },
    # ── ١٤: الاحتياط في حضور الغرفة يسقط ────────────────────────────────────
    {
        "name": "١٤ · مهلة السماح لا تجد اللعبة المستوردة",
        "file": PRESENCE,
        "from": "resolveImportedGameBinding(this.env, type)",
        "to": "undefined",
    },
    # ── ١٥: الإزالة لا تحذف سطر الربط ───────────────────────────────────────
    {
        "name": "١٥ · إزالة اللعبة تترك سطر الربط",
        "file": UNINSTALLER,
        "from": "`GAME_IMPORT:${id}`",
        "to": "`GAME_IMPORT_DISABLED:${id}`",
    },
    # ── ١٦: نافذة القسم تعود ستة أسطر ───────────────────────────────────────
    {
        "name": "١٦ · إزالة لعبة تحذف binding اللعبة السابقة",
        "file": UNINSTALLER,
        "from": "if (predicate(lines.slice(i, end).join('\\n'))) {",
        "to": "if (predicate(lines.slice(i, i + 6).join('\\n'))) {",
    },
    # ── ١٧: المطالبة تفقد رمز الطرد ─────────────────────────────────────────
    {
        "name": "١٧ · المطالبة لا تذكر رمز الإغلاق 4001",
        "file": PROMPT,
        "from": "4001",
        "to": "4100",
        "all": True,
    },
    # ── ١٨: المطالبة القديمة تعود مرجعاً مستقلاً ────────────────────────────
    {
        "name": "١٨ · المطالبة القديمة لا تُحيل إلى المعتمدة",
        "file": LEGACY,
        "from": "tool/game_import/GAME_PACKAGE_PROMPT.md",
        "to": "tool/game_import/OLD_PROMPT.txt",
    },
]


def syntax_ok(relative):
    if relative not in JS_FILES:
        return True
    code, _ = run(["node", "--check", os.path.join(ROOT, relative)], cwd=ROOT)
    return code == 0


def main():
    # ── قفل: تشغيلان متوازيان يفسدان الشيفرة ─────────────────────────────
    lock_path = os.path.join(tempfile.gettempdir(), "gameplanet_falsify_guards.lock")
    try:
        lock_fd = os.open(lock_path, os.O_CREAT | os.O_EXCL | os.O_WRONLY)
    except FileExistsError:
        print(
            "! تشغيل آخر ما زال جارياً (قفل: "
            f"{lock_path}). إن لم يكن هناك تشغيل، فاحذف ملف القفل."
        )
        return 2
    os.close(lock_fd)

    snapshot = {}
    for case in CASES:
        snapshot.setdefault(case["file"], read(case["file"]))

    failures = []
    try:
        for case in CASES:
            original = read(case["file"])
            if case["from"] not in original:
                print(f"! لم يُوجد النصّ في {case['file']}: {case['name']}")
                failures.append(case["name"])
                continue
            mutated = (
                original.replace(case["from"], case["to"])
                if case.get("all")
                else original.replace(case["from"], case["to"], 1)
            )
            try:
                write(case["file"], mutated)
                if not syntax_ok(case["file"]):
                    print(f"! الطفرة أعطبت التحليل: {case['name']}")
                    failures.append(case["name"])
                    continue
                code, output = run([FLUTTER, "test", CONTRACT_TEST], cwd=ROOT)
            finally:
                write(case["file"], original)
            reddened = code != 0
            print(("✔ " if reddened else "✘ ") + case["name"])
            if not reddened:
                failures.append(case["name"])
                print("\n".join(output.strip().splitlines()[-6:]))
    finally:
        # ── تحقّق أخير: الشجرة كما كانت ──────────────────────────────────
        drifted = []
        for path, content in snapshot.items():
            if read(path) != content:
                write(path, content)
                drifted.append(path)
        if drifted:
            print(f"! أُعيدت ملفات انحرفت عن أصلها: {drifted}")

        try:
            os.remove(lock_path)
        except OSError:
            pass

    print("")
    if failures:
        print(f"✘ {len(failures)} حارساً لم يُحمرّ اختباره: {failures}")
        return 1

    print(f"✔ كل الحرّاس ({len(CASES)}) أُحمرّ اختبارهم عند نقضهم.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
