"""تفنيد إصلاحات «الدفعة السابعة»: كل إصلاح يُنقض، ويجب أن يُحمرّ اختباره.

**لماذا هذا الملف؟** الدفعة السابعة عشرون ثغرة أُغلقت بملف عقد واحد
(`test/prelaunch_round7_contract_test.dart`). والاختبار يمرّ إن كان السلوك
صحيحاً؛ وهذا الملف يمرّ إن كان الاختبار **يفشل** عند إعادة العطل. فحصٌ يبقى
أخضر بعد نقض ما يحرسه ليس فحصاً بل تعليقٌ طويل.

**والطريقة:** لكل حالة نصّ أصلي (الإصلاح) ونصّ بديل (العطل). يُستبدل الأول
بالثاني، يُشغَّل ملف العقد، ثم يُستعاد الملف الأصلي في `finally` — مع بصمة
لكل ملف تُقارَن في النهاية وتُستعاد عند أي انحراف.

**وشرطٌ في كل طفرة:** يجب أن تبقى الشيفرة **قابلة للبناء**. فطفرة تُسقط
المترجم تُحمرّ الاختبار لسبب آخر (خطأ بناء لا عطل سلوكي)، وتصير الدليل كذباً.
ولذلك تُكتب الطفرات بأنواع صحيحة (`null as dynamic` بدل `null`).

التشغيل من جذر المشروع:

    python tool/falsify_round7.py

ويعيد رمز خروج 1 إن نجا أي إصلاح من التفنيد.
"""

import io
import os
import shutil
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FLUTTER = r"C:\flutter\bin\flutter.bat"

CONTRACT_TEST = "test/prelaunch_round7_contract_test.dart"

# بيئة بلا وسيط: مصافحة flutter_tester على 127.0.0.1 تمرّ عبر الوسيط فترفض
# بـ`Invalid WebSocket upgrade request` — وهو خطأ لا علاقة له بالاختبار.
CLEAN_ENV = {
    key: value
    for key, value in os.environ.items()
    if key.upper() not in {"HTTP_PROXY", "HTTPS_PROXY", "ALL_PROXY"}
}
CLEAN_ENV["NO_PROXY"] = "127.0.0.1,localhost,::1"
CLEAN_ENV["no_proxy"] = "127.0.0.1,localhost,::1"

RULES = "firestore.rules"
REPO = "lib/src/features/rooms/data/firestore_rooms_repository.dart"
PRESENCE_UI = (
    "lib/src/features/rooms/presentation/room_detail/room_detail_presence.dart"
)
SCREEN = "lib/src/features/rooms/presentation/room_detail_screen.dart"
DIALOGS = (
    "lib/src/features/rooms/presentation/room_detail/room_detail_dialogs.dart"
)
LOG_SCREEN = "lib/src/features/rooms/presentation/room_log_screen.dart"
LOG_MODEL = "lib/src/shared/models/room_log_event.dart"
ROOM_SWITCH = "lib/src/features/rooms/application/room_switch.dart"
ACTIVE_ROOM = "lib/src/features/rooms/application/active_room_controller.dart"
REGISTRY = "lib/src/features/games/imported/imported_games_registry.dart"
GOALBALL_CLIENT = "lib/src/features/games/data/goalball_live_client.dart"
NINETY_NINE_CLIENT = "lib/src/features/games/data/ninety_nine_live_client.dart"
PERMISSIONS_JS = "agora_token_worker/src/game_permissions.js"
PRESENCE_JS = "agora_token_worker/src/room_presence.js"
INDEX_JS = "agora_token_worker/src/index.js"
DARK_ISLAND_JS = "agora_token_worker/src/imported_games/dark-island/match.js"
RPS_JS = "agora_token_worker/src/imported_games/rock-paper-scissors/match.js"


def read(relative):
    path = os.path.join(ROOT, relative)
    with io.open(path, encoding="utf-8") as handle:
        return handle.read()


def write(relative, text):
    path = os.path.join(ROOT, relative)
    with io.open(path, "w", encoding="utf-8", newline="\n") as handle:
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
    # ── ١: قواعد السجل تعود إلى `exists` قبل المعاملة ───────────────────────
    #
    # **المسافة البادئة جزء من المطابقة، وليست تنسيقاً.** النصّ نفسه
    # (`existsAfter(/databases/…/members/$(request.auth.uid))`) يظهر أربع مرات
    # في الملف: في قواعد الأعضاء وقواعد الطلبات وقواعد السجل. وطفرة على أول
    # تطابق كانت تنقض قاعدةً أخرى وتبقي العطل في مكانه — فيبقى الاختبار أخضر
    # ويُقرأ ذلك «إصلاحاً لم يُحمرّ» وهو في الحقيقة طفرة في الموضع الخطأ.
    # والسطر في كتلة السجل وحده بمسافة ١٤ ولاحقة `))) ||`.
    {
        "name": "١ · شرط إنشاء السجل يقرأ حالة ما قبل المعاملة",
        "file": RULES,
        "from": (
            "              existsAfter(/databases/$(database)/documents/rooms/"
            "$(roomId)/members/$(request.auth.uid))) ||"
        ),
        "to": (
            "              exists(/databases/$(database)/documents/rooms/"
            "$(roomId)/members/$(request.auth.uid))) ||"
        ),
    },
    # ── ٢: الغرفة النشطة لا تُمسح قبل حذف العضوية ────────────────────────────
    {
        "name": "٢ · المغادرة الطوعية لا تمسح الغرفة النشطة",
        "file": PRESENCE_UI,
        "from": "clearIf(room.id)",
        "to": "clearIf('')",
    },
    # ── ٣: «انضم» يسمّي كاتب الحدث ──────────────────────────────────────────
    {
        "name": "٣ · حدث الانضمام يقرأ اسم الفاعل لا المنضمّ",
        "file": LOG_SCREEN,
        "from": "{'name': joined}",
        "to": "{'name': self}",
    },
    # ── ٤: الاحتياطي إلى `details` يسقط ─────────────────────────────────────
    {
        "name": "٤ · الاسم لا يحتاط إلى `details['name']`",
        "file": LOG_MODEL,
        "from": "    return details['name']?.trim() ?? '';",
        "to": "    return '';",
    },
    # ── ٥: تهيئة اللاعبين تعود مشروطة بالفائز ───────────────────────────────
    {
        "name": "٥ · تهيئة اللاعبين مشروطة بوجود فائز",
        "file": DARK_ISLAND_JS,
        "from": "    this.preparePlayersForNewMatch(spectatorIds);",
        "to": "    if (this.game.winnerId) this.preparePlayersForNewMatch(spectatorIds);",
    },
    # ── ٦: خطّاف المتفرّج يُسقَط من السجل ───────────────────────────────────
    {
        "name": "٦ · خطّاف وضع المتفرّج غير مسجَّل في صراع العباقرة",
        "file": REGISTRY,
        "from": "setMemberSpectator",
        "to": "setSpectatorMember",
        "all": True,
    },
    # ── ٧: الاستبدال لا يُحدّث سجلّ البوتات في الفرق ────────────────────────
    {
        "name": "٧ · الاستبدال لا ينقل سجلّ البوتات إلى المعرّف الجديد",
        "file": RPS_JS,
        "from": "teamBotHistories",
        "to": "botHistories",
        "all": True,
    },
    # ── ٨: الصلاحية تُصدَّق من النسخة المخزَّنة ──────────────────────────────
    #
    # الطفرة تُعيد السلوك القديم حرفياً: تُبنى الصلاحية من المرفق المخزَّن بدل
    # قراءة Firestore — أي أن **السحب** لا يسري على اتصال مفتوح.
    {
        "name": "٨ · الصلاحية تُصدَّق من المرفق المخزَّن بلا قراءة",
        "file": PERMISSIONS_JS,
        "from": "  const refreshed = await refreshGamePermissions(env, identity);",
        "to": (
            "  const refreshed = {\n"
            "    isOwner: identity?.isOwner === true,\n"
            "    canManageGame: identity?.canManageGame === true,\n"
            "  };"
        ),
    },
    # ── ٩: الانتقال لا يُغلق مقابس اللعبة ───────────────────────────────────
    {
        "name": "٩ · الانتقال يترك مقابس اللعبة القديمة مفتوحة",
        "file": ROOM_SWITCH,
        "from": "disposeGameConnectionsForRoom",
        "to": "disposeRoomGameConnections",
        "all": True,
    },
    # ── ١٠: المغادرة لا تُبلّغ خادم اللعبة ───────────────────────────────────
    {
        "name": "١٠ · الخروج الطوعي لا يُبلّغ خادم اللعبة",
        "file": PRESENCE_UI,
        "from": "    _notifyGameServerMemberRemoved(room, userId);\n",
        "to": "",
    },
    # ── ١١: حقول الإشراف تبقى معلّقة بعد المغادرة ──────────────────────────
    {
        "name": "١١ · المغادرة لا تُصفّر حقول الإشراف",
        "file": REPO,
        "from": (
            "      final clearedFields = <String, dynamic>{\n"
            "        if (roomData['gameManagerId'] == userId)\n"
            "          'gameManagerId': FieldValue.delete(),\n"
            "        if (roomData['phoneAudioSharerId'] == userId)\n"
            "          'phoneAudioSharerId': FieldValue.delete(),\n"
            "        if ((roomData['phoneAudioRequest'] as Map?)?['userId'] == userId)\n"
            "          'phoneAudioRequest': FieldValue.delete(),\n"
            "      };"
        ),
        "to": "      final clearedFields = <String, dynamic>{};",
    },
    # ── ١٢: الحظر المؤقت يُقرأ بوجوده لا بانتهائه ──────────────────────────
    {
        "name": "١٢ · مساعد الحظر لا يفحص انتهاء المهلة",
        "file": RULES,
        "from": "isActiveBlock",
        "to": "isBlockPresent",
        "all": True,
    },
    # ── ١٣: العودة من الخلفية تُلغي كتم المالك ─────────────────────────────
    {
        "name": "١٣ · العودة من الخلفية تُعيد الكتم إلى `false` ثابتة",
        "file": PRESENCE_UI,
        "from": "        mutedByRoomOwner: _mutedByRoomOwnerNow(),",
        "to": "        mutedByRoomOwner: false,",
    },
    # ── ١٤: إعادة الاتصال بعد الإخراج ──────────────────────────────────────
    {
        "name": "١٤ · كرة الهدف تعيد الاتصال بعد الإخراج (٤٠٠١)",
        "file": GOALBALL_CLIENT,
        "from": "4001",
        "to": "4002",
        "all": True,
    },
    {
        "name": "١٤ · ٩٩ تعيد الاتصال بعد الإخراج (٤٠٠١)",
        "file": NINETY_NINE_CLIENT,
        "from": "4001",
        "to": "4002",
        "all": True,
    },
    # ── ١٥: الغرف الخاملة تقرأ حقلاً غير موجود ─────────────────────────────
    {
        "name": "١٥ · آخر ظهور للمالك يُقرأ من كائن الحضور ثم يُهمَل",
        "file": INDEX_JS,
        "from": "presenceLastSeen",
        "to": "presenceSeen",
        "all": True,
    },
    # ── ١٦: نقل الملكية لا يُكتب في السجل ─────────────────────────────────
    {
        "name": "١٦ · حدث نقل الملكية لا يُكتب في السجل",
        "file": PRESENCE_JS,
        "from": "'ownershipTransferred'",
        "to": "'ownershipMoved'",
        "all": True,
    },
    # ── ١٧: أوامر البوت بلا حماية ─────────────────────────────────────────
    {
        "name": "١٧ · أوامر البوت بلا التقاط لاستثناء العميل",
        "file": DIALOGS,
        "from": "    } on GoalballLiveException catch (error) {",
        "to": "    } catch (error) {",
    },
    # ── ١٨: نبضة ثانية بلا احترام إعداد الخلفية ───────────────────────────
    {
        "name": "١٨ · نبضة المتحكّم لا تفحص إعداد الخلفية",
        "file": ACTIVE_ROOM,
        "from": "_shouldSendRoomHeartbeatNow",
        "to": "_shouldSendRoomHeartbeat",
        "all": True,
    },
    # ── ١٩: الاقتطاع لا يُنادى ────────────────────────────────────────────
    {
        "name": "١٩ · اقتطاع السجل لا يُنادى بعد الكتابة",
        "file": REPO,
        "from": "    unawaited(_pruneRoomLog(roomId).catchError((_) {}));\n",
        "to": "",
    },
    # ── ٢٠: إغلاق الشاشة يُعلن انقطاعاً ──────────────────────────────────
    {
        "name": "٢٠ · إغلاق الشاشة لا يفحص الغرفة النشطة",
        "file": SCREEN,
        "from": "    final activeRoomId = ref.read(activeRoomIdProvider);",
        "to": "    final String? activeRoomId = null;",
    },
]


def main():
    # ── قفل: تشغيلان متوازيان يفسدان الشيفرة ─────────────────────────────
    lock_path = os.path.join(tempfile.gettempdir(), "gameplanet_falsify.lock")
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
                code, output = run([FLUTTER, "test", CONTRACT_TEST], cwd=ROOT)
            finally:
                write(case["file"], original)
            reddened = code != 0
            print(("✔ " if reddened else "✘ ") + case["name"])
            if not reddened:
                failures.append(case["name"])
                tail = "\n".join(output.strip().splitlines()[-6:])
                print(tail)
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
        print(f"✘ {len(failures)} إصلاحاً لم يُحمرّ اختباره: {failures}")
        return 1
    print(f"✔ كل الإصلاحات ({len(CASES)}) تُحمرّ اختباراتها عند نقضها")
    return 0


if __name__ == "__main__":
    sys.exit(main())
