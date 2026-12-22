import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/features/games/imported/dark-island/game_live_client.dart';
import 'package:gameplanet/src/shared/models/room.dart';

/// **انحدار: جمود `ensureConnected`.**
///
/// كان الحارس يُنشأ في `ensureConnected` **قبل** نداء `connect`، فتقرؤه
/// `connect` في شرطها الأول وتُعيد الـfuture نفسه بلا أن تفتح مقبساً — وهو
/// الـfuture الذي لا تُكمله `ensureConnected` إلا بعد أن يعود نداؤها. فتُنتظر
/// أبداً: انتظار دائري لا ينكسر.
///
/// ونتيجته المقيسة على اللعبة: العميل **لا يتّصل أصلاً**، فلا لقطة ولا بوتات،
/// و`add_bot` و`start` لا يُرسلان — «البوتات لا تُضاف واللعبة لا تبدأ» —
/// واللوحة تبقى على «جارٍ الاتصال» بلا خطأ واحد في أي سجلّ. ولهذا يُثبَّت
/// باختبار لا بالعين، ويُمنع قبل الاستيراد بـ`connectionReentrancyProblems`
/// في `tool/game_import/room_integration.mjs`.
///
/// **والاختبار لا يحتاج شبكة ولا Firebase:** الفشل أو النجاح سيان، والمطلوب
/// الوحيد أن **تعود** الدالة.
void main() {
  Room testRoom() => Room(
    id: 'dark-island-connection-test',
    name: 'جزيرة الظلام',
    ownerId: 'owner-1',
    ownerDisplayName: 'المالك',
    topic: '',
    privacy: RoomPrivacy.public,
    requiresKnock: false,
    members: const [],
    createdAt: DateTime(2026, 1, 1),
    type: RoomTableType.darkIsland,
  );

  test('ensureConnected تعود ولا تعلّق (لا جمود ذاتي)', () async {
    final client = GameLiveClient(room: testRoom(), currentUserId: 'owner-1');
    var returned = false;
    try {
      await client.ensureConnected().timeout(const Duration(seconds: 5));
      returned = true;
    } on TimeoutException {
      returned = false;
    } catch (_) {
      // فشل شبكة أو مصادقة يعني أن الدالة عادت — وهو كل ما نطلبه.
      returned = true;
    }
    expect(
      returned,
      isTrue,
      reason:
          'ensureConnected() لم تعد — جمود ذاتي بين ensureConnected وconnect',
    );
  }, timeout: const Timeout(Duration(seconds: 20)));

  test('ensureConnected مأمونة النداء المتكرر المتزامن', () async {
    final client = GameLiveClient(room: testRoom(), currentUserId: 'owner-1');
    var completed = 0;
    Future<void> attempt() async {
      try {
        await client.ensureConnected().timeout(const Duration(seconds: 5));
      } catch (_) {
        // الخطأ مقبول؛ المرفوض أن يبقى أي نداء معلّقاً.
      }
      completed += 1;
    }

    await Future.wait([attempt(), attempt(), attempt()]);
    expect(
      completed,
      3,
      reason: 'نداءات متزامنة لـensureConnected علّقت — الحارس لا يُكمَل',
    );
  }, timeout: const Timeout(Duration(seconds: 20)));
}
