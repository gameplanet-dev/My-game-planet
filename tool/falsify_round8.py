"""تفنيد الإصلاحات: كل إصلاح يُعاد نقضه، ويجب أن يُحمرّ اختباره.

**لماذا هذا الملف:** اختبار يمرّ لا يُثبت أن الإصلاح موجود — قد يمرّ لأنه
لا يفحص شيئاً. والطريقة الوحيدة للتأكد أن كل فحص يحرس ما يقول إنه يحرسه:
أن نُعيد العطل، ثم ننظر هل يصير الاختبار أحمر.

**كيف يعمل:** لكل حالة — نصّ أصلي (الإصلاح) ونصّ بديل (العطل). يُستبدل
الأول بالثاني، يُشغَّل الاختبار، ثم يُستعاد الملف الأصلي في `finally`.
والنتيجة المطلوبة: **فشل** الاختبار في كل حالة.

التشغيل من جذر المشروع:

    python tool/falsify_round8.py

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
# على ويندوز `npm` ملف `.cmd` لا برنامج تنفيذي — والنداء بالاسم وحده يفشل
# بـ`FileNotFoundError` بلا رسالة تدلّ على السبب.
NPM = shutil.which("npm.cmd") or shutil.which("npm") or "npm"

# بيئة بلا وسيط: مصافحة flutter_tester على 127.0.0.1 تمرّ عبر الوسيط فترفض.
CLEAN_ENV = {
    key: value
    for key, value in os.environ.items()
    if key.upper() not in {
        "HTTP_PROXY",
        "HTTPS_PROXY",
        "ALL_PROXY",
    }
}
CLEAN_ENV["NO_PROXY"] = "127.0.0.1,localhost,::1"
CLEAN_ENV["no_proxy"] = "127.0.0.1,localhost,::1"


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
    {
        "name": "حذف صوت المحادثة يعود شاملاً لكل الجهاز",
        "file": "lib/src/features/social/data/social_repository.dart",
        "test": "test/voice_message_cleanup_contract_test.dart",
        "runner": "flutter",
        "from": "    final localVoiceIds = await _collectLocalVoiceIdsIn(conversationId);\n    await SocialModerationClient().execute(\n      action: SocialModerationAction.deleteVoiceMessages,",
        "to": "    final localVoiceIds = await _collectLocalVoiceIdsIn(conversationId);\n    await VoiceStorageService.deleteAllLocalVoices();\n    await SocialModerationClient().execute(\n      action: SocialModerationAction.deleteVoiceMessages,",
    },
    {
        "name": "حذف المحادثة لا يحذف مقاطعها المحلية",
        "file": "lib/src/features/social/data/social_repository.dart",
        "test": "test/voice_message_cleanup_contract_test.dart",
        "runner": "flutter",
        "from": "    await _deleteLocalVoices(localVoiceIds);\n  }\n\n  @override\n  Future<void> deleteVoiceMessages({",
        "to": "  }\n\n  @override\n  Future<void> deleteVoiceMessages({",
    },
    {
        "name": "الرسالة الفاشلة تترك مقطعها على الجهاز",
        "file": "lib/src/features/social/data/social_repository.dart",
        "test": "test/voice_message_cleanup_contract_test.dart",
        "runner": "flutter",
        "from": "      await VoiceStorageService.deleteLocalVoice(messageReference.id);\n      await voiceClient.delete(messageId: messageReference.id);",
        "to": "      await voiceClient.delete(messageId: messageReference.id);",
    },
    {
        "name": "العميل يُغلق قبل المعاملة (فلا يُحذف المقطع)",
        "file": "lib/src/features/social/data/social_repository.dart",
        "test": "test/voice_message_cleanup_contract_test.dart",
        "runner": "flutter",
        "from": "    } finally {\n      voiceClient.dispose();\n    }",
        "to": "    } finally {\n      unawaited(Future<void>.value());\n    }",
    },
    {
        "name": "شاشة المحادثة تبتلع سبب الرفض",
        "file": "lib/src/features/messages/presentation/direct_chat_screen.dart",
        "test": "test/voice_message_cleanup_contract_test.dart",
        "runner": "flutter",
        "from": "    } on StateError catch (error) {\n      // ── سبب الرفض يُقال، لا يُبتلع",
        "to": "    } on UnsupportedError catch (error) {\n      // ── سبب الرفض يُقال، لا يُبتلع",
    },
    {
        "name": "عنوان الحذف لا يُشتقّ من عنوان الرفع",
        "file": "lib/src/core/voice/voice_message_client.dart",
        "test": "test/voice_message_cleanup_contract_test.dart",
        "runner": "flutter",
        "from": "    const suffix = '/upload';",
        "to": "    const suffix = '/never-matches';",
    },
    {
        "name": "الخصوصية تُعلن قبل حفظها (سباق الكتابتين)",
        "file": "lib/src/features/auth/application/session_controller.dart",
        "test": "test/invisible_mode_contract_test.dart",
        "runner": "flutter",
        "from": "    state = AppSession(status: state.status, user: updatedUser);\n\n    try {\n      await ref.read(userProfileRepositoryProvider).save(updatedUser);",
        "to": "    state = AppSession(status: state.status, user: updatedUser);\n    if (currentUser.invisibleMode != invisibleMode) {\n      unawaited(ApplicationPresenceClient().disconnected().catchError((_) {}));\n    }\n    try {\n      await ref.read(userProfileRepositoryProvider).save(updatedUser);",
    },
    {
        "name": "قيود المالك السابق تبقى بعد نقل الملكية",
        "file": "agora_token_worker/src/account_deletion.js",
        "test": None,
        "runner": "worker",
        "from": "    muteAllMembers: { booleanValue: false },\n    blockAllText: { booleanValue: false },\n    forcedSpectatorIds: { arrayValue: { values: [] } },",
        "to": "    muteAllMembers: { booleanValue: true },\n    blockAllText: { booleanValue: true },\n    forcedSpectatorIds: { arrayValue: { values: [] } },",
    },
    {
        "name": "الخليفة يبقى عضواً عادياً",
        "file": "agora_token_worker/src/account_deletion.js",
        "test": None,
        "runner": "worker",
        "from": "      memberFields.role = { stringValue: 'owner' };",
        "to": "      memberFields.role = { stringValue: 'member' };",
    },
    {
        "name": "لا إشعار مغادرة لكائن حضور الغرفة",
        "file": "agora_token_worker/src/account_deletion.js",
        "test": None,
        "runner": "worker",
        "from": "async function notifyRoomPresenceLeave(env, roomId, uid) {\n  if (!env.ROOM_PRESENCE || !roomId) return;",
        "to": "async function notifyRoomPresenceLeave(env, roomId, uid) {\n  if (env.ROOM_PRESENCE || roomId) return;",
    },
    {
        "name": "لا إشعار انقطاع لحضور التطبيق",
        "file": "agora_token_worker/src/account_deletion.js",
        "test": None,
        "runner": "worker",
        "from": "  await notifyApplicationPresenceDisconnected(env, uid);",
        "to": "  // await notifyApplicationPresenceDisconnected(env, uid);",
    },
    {
        "name": "الكائن يحذف مقطع أي مستخدم",
        "file": "agora_token_worker/src/voice_messages.js",
        "test": None,
        "runner": "node",
        "command": ["node", "test/voice_messages_delete_test.mjs"],
        "from": "        if (stored && stored.senderId && stored.senderId !== requesterId) {",
        "to": "        if (false && stored && stored.senderId !== requesterId) {",
    },
    {
        "name": "مزامنة الحضور تعود بلا تصفية على الصداقات",
        "file": "agora_token_worker/src/application_presence.js",
        "test": None,
        "runner": "worker",
        "from": "          field: { fieldPath: 'participants' },\n          op: 'ARRAY_CONTAINS',",
        "to": "          field: { fieldPath: 'unfiltered' },\n          op: 'ARRAY_CONTAINS',",
    },
    {
        "name": "إنشاء وثيقة المستخدم بلا قائمة حقول (رفع صلاحية)",
        "file": "firestore.rules",
        "test": "test/firestore_rules_hardening_test.dart",
        "runner": "flutter",
        "from": "        request.resource.data.keys().hasOnly([",
        "to": "        request.resource.data.keys().hasAny([",
    },
    {
        "name": "فرع الحظر يمحو حظر الطرف الآخر",
        "file": "firestore.rules",
        "test": "test/firestore_rules_hardening_test.dart",
        "runner": "flutter",
        "from": "            (!resource.data.keys().hasAll(['blockedBy']) ||\n              resource.data.blockedBy == null ||\n              resource.data.blockedBy == request.auth.uid)) ||",
        "to": "            true) ||",
    },
    {
        "name": "جمع المعرّفات بعد الحذف الخادمي (فلا يُحذف ملف محلي)",
        "file": "lib/src/features/social/data/social_repository.dart",
        "test": "test/voice_message_cleanup_contract_test.dart",
        "runner": "flutter",
        "from": "    final localVoiceIds = await _collectLocalVoiceIdsIn(conversationId);\n    await SocialModerationClient().execute(\n      action: SocialModerationAction.deleteVoiceMessages,\n      otherUserId: otherUserId,\n    );",
        "to": "    await SocialModerationClient().execute(\n      action: SocialModerationAction.deleteVoiceMessages,\n      otherUserId: otherUserId,\n    );\n    final localVoiceIds = await _collectLocalVoiceIdsIn(conversationId);",
    },
]


def main():
    # ── قفل: تشغيلان متوازيان يفسدان الشيفرة ─────────────────────────────
    #
    # **قياس لا احتياط:** حدث فعلاً. تشغيلان تزامنا، فكان أحدهما يعيد كتابة
    # نسخة **مُعطَّلة** قرأها قبل أن يعيدها الآخر — فبقيت `deleteVoiceMessages`
    # تنادي `deleteAllLocalVoices()` في الشجرة بعد انتهاء التشغيلين.
    # (وهذا أخطر ما يمكن أن يفعله سكربت تفنيد: يُصلح شيئاً ويُعطب آخر بصمت.)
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

    # بصمة كل ملف قبل المساس به — تُقارَن في النهاية وتُستعاد عند أي انحراف.
    snapshot = {}
    for case in CASES:
        snapshot.setdefault(case["file"], read(case["file"]))

    failures = []
    for case in CASES:
        original = read(case["file"])
        if case["from"] not in original:
            print(f"! لم يُوجد النصّ في {case['file']}: {case['name']}")
            failures.append(case["name"])
            continue
        mutated = original.replace(case["from"], case["to"], 1)
        try:
            write(case["file"], mutated)
            if case["runner"] == "flutter":
                code, output = run(
                    [FLUTTER, "test", case["test"]],
                    cwd=ROOT,
                )
            elif case["runner"] == "node":
                # اختبار سلوكي لكائن واحد — لا حاجة لتشغيل السلسلة كلها.
                code, output = run(
                    case["command"],
                    cwd=os.path.join(ROOT, "agora_token_worker"),
                )
            else:
                code, output = run(
                    [NPM, "run", "test:worker"],
                    cwd=os.path.join(ROOT, "agora_token_worker"),
                )
        finally:
            write(case["file"], original)
        reddened = code != 0
        print(("✔ " if reddened else "✘ ") + case["name"])
        if not reddened:
            failures.append(case["name"])
            tail = "\n".join(output.strip().splitlines()[-6:])
            print(tail)

    print("")
    # ── تحقّق أخير: الشجرة كما كانت ──────────────────────────────────────
    #
    # أي انحراف يعني أن حالة تفنيد بقيت في الشيفرة. نُعيدها ونُبلّغ — ولا
    # نكتفي بالثقة في `finally`.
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

    if failures:
        print(f"✘ {len(failures)} إصلاحاً لم يُحمرّ اختباره: {failures}")
        return 1
    print(f"✔ كل الإصلاحات ({len(CASES)}) تُحمرّ اختباراتها عند نقضها")
    return 0


if __name__ == "__main__":
    sys.exit(main())
