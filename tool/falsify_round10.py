"""تفنيد إصلاحات «الدفعة العاشرة»: كل إصلاح يُنقض، ويجب أن يُحمرّ اختباره.

**لماذا هذا الملف منفصل عن `falsify_round8.py`؟** لأن كل دفعة تُنقض على
اختبارها هي. الدفعة العاشرة أُغلقت بملف عقد واحد
(`test/prelaunch_round4_contract_test.dart`)، وهذا الملف يعيد كل ثغرة من
ثغراتها العشرين إلى الشيفرة، وينتظر أن يصير ذلك الملف أحمر.

**والفرق عن الاختبار العادي:** الاختبار يمرّ إن كان السلوك صحيحاً، وهذا
الملف يمرّ إن كان الاختبار **يفشل** عند إعادة العطل. فحصٌ يبقى أخضر بعد
نقض ما يحرسه ليس فحصاً بل تعليقٌ طويل.

**الطريقة:** لكل حالة نصّ أصلي (الإصلاح) ونصّ بديل (العطل). يُستبدل الأول
بالثاني، يُشغَّل ملف العقد، ثم يُستعاد الملف الأصلي في `finally` — مع بصمة
لكل ملف تُقارَن في النهاية وتُستعاد عند أي انحراف.

التشغيل من جذر المشروع:

    python tool/falsify_round10.py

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
NPM = shutil.which("npm.cmd") or shutil.which("npm") or "npm"

CONTRACT_TEST = "test/prelaunch_round4_contract_test.dart"

# بيئة بلا وسيط: مصافحة flutter_tester على 127.0.0.1 تمرّ عبر الوسيط فترفض
# بـ`Invalid WebSocket upgrade request` — وهو خطأ لا علاقة له بالاختبار.
CLEAN_ENV = {
    key: value
    for key, value in os.environ.items()
    if key.upper() not in {"HTTP_PROXY", "HTTPS_PROXY", "ALL_PROXY"}
}
CLEAN_ENV["NO_PROXY"] = "127.0.0.1,localhost,::1"
CLEAN_ENV["no_proxy"] = "127.0.0.1,localhost,::1"

REPO = "lib/src/features/rooms/data/firestore_rooms_repository.dart"
AGORA = "lib/src/core/voice/agora_voice_service.dart"
VOICE_ROOM = "lib/src/features/rooms/application/voice_room_controller.dart"
PRESENCE_UI = (
    "lib/src/features/rooms/presentation/room_detail/room_detail_presence.dart"
)
DIALOGS = (
    "lib/src/features/rooms/presentation/room_detail/room_detail_dialogs.dart"
)
PHONE_DIALOG = (
    "lib/src/features/rooms/presentation/room_detail/phone_audio_share_dialog.dart"
)
MODERATION = "lib/src/features/rooms/presentation/room_moderation_screen.dart"
SESSION = "lib/src/features/auth/application/session_controller.dart"
APP = "lib/src/app/gameplanet_app.dart"
RPS_PANEL = "lib/src/features/games/imported/rock-paper-scissors/game_panel.dart"
PRESENCE_JS = "agora_token_worker/src/room_presence.js"
GOALBALL_JS = "agora_token_worker/src/goalball_match.js"
DARK_ISLAND_JS = "agora_token_worker/src/imported_games/dark-island/match.js"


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
    # ── ١: `gameManagerId` يسقط من بناء الغرفة ──────────────────────────────
    {
        "name": "١ · الحقل `gameManagerId` يُسقَط من بناء الغرفة",
        "file": REPO,
        "from": "      gameManagerId: gameManagerId,\n",
        "to": "",
    },
    # ── ٢: `phoneAudioSharerId` و`phoneAudioRequest` ─────────────────────────
    {
        "name": "٢ · الحقل `phoneAudioSharerId` يُسقَط",
        "file": REPO,
        "from": "      phoneAudioSharerId: phoneAudioSharerId,\n",
        "to": "",
    },
    {
        "name": "٢ · الحقل `phoneAudioRequest` يُسقَط",
        "file": REPO,
        "from": "      phoneAudioRequest: phoneAudioRequest,\n",
        "to": "",
    },
    # ── ٣: حدث الإشراف يُبنى يدوياً ──────────────────────────────────────────
    {
        "name": "٣ · حدث الإشراف يُبنى يدوياً فيسقط `details`",
        "file": REPO,
        "from": (
            "          : RoomModerationEvent.fromData(\n"
            "              Map<String, dynamic>.from(moderationEventData),\n"
            "            ),"
        ),
        "to": "          : null,",
    },
    # ── ٤: نافذة صوت الهاتف تُغلق بعد البدء ─────────────────────────────────
    {
        "name": "٤ · نافذة صوت الهاتف تُغلق بعد بدء المشاركة",
        "file": PHONE_DIALOG,
        "from": (
            "                setState(() {\n"
            "                  _isSharing = true;\n"
            "                });"
        ),
        "to": (
            "                setState(() {\n"
            "                  _isSharing = true;\n"
            "                });\n"
            "                Navigator.of(context).pop();"
        ),
    },
    # ── ٥: الالتقاط لا يُوقف عند المغادرة ───────────────────────────────────
    {
        "name": "٥ · التقاط صوت الهاتف لا يُوقف عند المغادرة",
        "file": AGORA,
        "from": (
            "    if (_phoneAudioSharing) {\n"
            "      await _rollbackPhoneAudioSharing();\n"
            "    }\n"
        ),
        "to": "",
    },
    # ── ٧: مواضع المتحدثين تبقى في المحرّك ──────────────────────────────────
    {
        "name": "٧ · مواضع المتحدثين تبقى في المحرّك بعد المغادرة",
        "file": AGORA,
        "from": (
            "    if (_spatialAudioEngine != null) {\n"
            "      try {\n"
            "        await _spatialAudioEngine!.clearRemotePositions();\n"
            "      } catch (_) {}\n"
            "    }\n"
        ),
        "to": "",
    },
    # ── ٦: بناء حالة بلا قائمة المُسكتين ────────────────────────────────────
    {
        "name": "٦ · بناء حالة بلا قائمة المُسكتين شخصياً",
        "file": VOICE_ROOM,
        "from": "      personalMutedUserIds: _voiceService.personalMutedUids,\n",
        "to": "",
    },
    # ── ٩: البوتات أهداف للإشراف ────────────────────────────────────────────
    {
        "name": "٩ · البوتات تصير أهدافاً للإشراف الجماعي",
        "file": MODERATION,
        "from": "&& !member.isBot",
        "to": "&& true",
    },
    {
        "name": "٩ · «إلغاء كتم الكل» يُعطَّل متى كانت القائمة فارغة",
        "file": MODERATION,
        "from": "onPressed: targets.isEmpty && !allEnabled",
        "to": "onPressed: targets.isEmpty",
    },
    # ── ١٠: سقوط صلاحية الأعضاء ─────────────────────────────────────────────
    {
        "name": "١٠ · فشل صلاحية الأعضاء يُسقط الغرفة كلها",
        "file": REPO,
        "from": "error.code != 'permission-denied'",
        "to": "error.code != 'permission_denied'",
    },
    # ── ١٧: مؤقّت الحضور ينبض على غرفة قديمة ────────────────────────────────
    {
        "name": "١٧ · نبض الحضور يستمرّ على غرفة لم تعد نشطة",
        "file": PRESENCE_UI,
        "from": "      if (ref.read(activeRoomIdProvider) != activeRoomId) return;\n",
        "to": "",
    },
    # ── ١٧: الخروج من الحساب لا يترك الغرفة ─────────────────────────────────
    {
        "name": "١٧ · الخروج من الحساب لا يخرج من الغرفة",
        "file": SESSION,
        "from": (
            "        await RoomRecoveryMemory().clear();\n"
            "        if (activeRoomId != null && activeRoomId.isNotEmpty) {"
        ),
        "to": "        if (activeRoomId != null && activeRoomId.isNotEmpty) {",
    },
    # ── ١٨: لغة الإشعارات ───────────────────────────────────────────────────
    {
        "name": "١٨ · لغة الإشعارات لا تُزامن تغيير اللغة",
        "file": APP,
        "from": "if (prev != null && prev.language != next.language) {",
        "to": "if (prev != null && true) {",
    },
    # ── ١٩: تسلسل وضع الفريق ────────────────────────────────────────────────
    {
        "name": "١٩ · وضع الفريق يبدأ بالنتيجة قبل العدّ التنازلي",
        "file": RPS_PANEL,
        "from": (
            "    await audio.playImportedGameEffect(countdownAsset);\n"
            "    await Future<void>.delayed(const Duration(milliseconds: 2600));\n"
            "    if (!mounted) return;\n"
            "    if (sound.isNotEmpty) {\n"
            "      await audio.playImportedGameEffect(sound);\n"
            "    }"
        ),
        "to": (
            "    if (sound.isNotEmpty) {\n"
            "      await audio.playImportedGameEffect(sound);\n"
            "    }\n"
            "    await audio.playImportedGameEffect(countdownAsset);\n"
            "    await Future<void>.delayed(const Duration(milliseconds: 2600));\n"
            "    if (!mounted) return;"
        ),
    },
    {
        "name": "١٩ · نهاية مباراة الفريق تُعلن قبل سماع البطاقات",
        "file": RPS_PANEL,
        "from": (
            "    final pendingSequence = _clashSequenceFuture;\n"
            "    if (pendingSequence != null) {\n"
            "      try {\n"
            "        await pendingSequence;\n"
            "      } catch (_) {}\n"
            "      if (!mounted) return;\n"
            "    }\n"
            "\n"
            "    setState(() {\n"
            "      _gameStatus = 'finished';"
        ),
        "to": "    setState(() {\n      _gameStatus = 'finished';",
    },
    # ── ١٣: الجزيرة المظلمة لا تعرف غرفتها ──────────────────────────────────
    {
        "name": "١٣ · الجزيرة المظلمة لا تقرأ معرّف الغرفة",
        "file": DARK_ISLAND_JS,
        "from": 'request.headers.get("x-gameplanet-room-id") || "";',
        "to": 'request.headers.get("x-gameplanet-room-id-legacy") || "";',
    },
    # ── ١٢: كرة الهدف لا تفحص العضوية ───────────────────────────────────────
    {
        "name": "١٢ · كرة الهدف لا تفحص عضوية المرسل",
        "file": GOALBALL_JS,
        "from": "if (!(await this.isStillRoomMember(socket, identity))) {",
        "to": "if (false) {",
    },
    # ── ١٤: الاستبدال لا يُحدّث الفرق ───────────────────────────────────────
    {
        "name": "١٤ · الاستبدال لا يُحدّث `teamA`/`teamB`",
        "file": GOALBALL_JS,
        "from": "for (const key of ['teamA', 'teamB']) {",
        "to": "for (const key of []) {",
    },
    # ── ٨: لا أحد يكتب فقد الاتصال ──────────────────────────────────────────
    {
        "name": "٨ · لا أحد يكتب حدث فقد الاتصال في السجل",
        "file": PRESENCE_JS,
        "from": "appendConnectionLogEvent(roomId, userId, 'memberConnectionLost');",
        "to": "appendConnectionLogEvent(roomId, userId, 'memberConnectionLeft');",
    },
    # ── ٢٠: الانضمام العام لا يُسجّل حدثاً ──────────────────────────────────
    {
        "name": "٢٠ · الانضمام إلى غرفة عامة لا يُسجّل حدثاً في السجل",
        "file": REPO,
        "from": (
            "        _appendLogInTransaction(\n"
            "          transaction: transaction,\n"
            "          roomSnapshot: roomSnapshot,\n"
            "          roomReference: roomReference,\n"
            "          type: RoomLogEventType.memberJoined,\n"
            "          actorId: user.id,\n"
            "          targetId: '',\n"
            "          targetName: '',\n"
            "          details: {'name': user.displayName},\n"
            "        );\n"
            "        return RoomJoinResult.joined;"
        ),
        "to": "        return RoomJoinResult.joined;",
    },
]


def main():
    # ── قفل: تشغيلان متوازيان يفسدان الشيفرة ─────────────────────────────
    #
    # نفس القفل الذي في `falsify_round8.py` وللسبب نفسه المقيس هناك: تشغيلان
    # تزامنا، فأعاد أحدهما نسخة **مُعطَّلة** قرأها قبل أن يعيدها الآخر.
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
            mutated = original.replace(case["from"], case["to"], 1)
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
        #
        # لا نكتفي بالثقة في `finally`: لو انحرف ملف لأي سبب (مقاطعة، قفل
        # ملف، انقطاع) فالنتيجة أسوأ من فشل التفنيد — شيفرة مُعطَّلة تبقى.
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
