import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/features/users/data/user_directory_client.dart';

void main() {
  group('سياسة أخطاء دليل الأصدقاء المتصلين', () {
    test('أول تعثر عابر بعد وجود بيانات لا يسقط القائمة ولا يصدر خطأ', () {
      expect(
        shouldEmitDirectoryError(hasEmittedData: true, consecutiveErrors: 1),
        isFalse,
      );
    });

    test('تكرر التعثر مرتين يصدر خطأً صادقاً بدل تصفير العدد', () {
      expect(
        shouldEmitDirectoryError(hasEmittedData: true, consecutiveErrors: 2),
        isTrue,
      );
    });

    test('غياب أي بيانات سابقة مع تعثر أول يصدر خطأً فورياً', () {
      expect(
        shouldEmitDirectoryError(hasEmittedData: false, consecutiveErrors: 1),
        isTrue,
      );
    });
  });

  group('عقود استعادة الاتصال وصوت دخول الأصدقاء قبل الغرفة', () {
    test('user_directory_client لا يفرّغ الدليل إلى قائمة فارغة عند التعثر', () {
      final source = File(
        'lib/src/features/users/data/user_directory_client.dart',
      ).readAsStringSync();
      final catchIndex = source.indexOf('} catch (error, stackTrace) {');
      expect(catchIndex, greaterThanOrEqualTo(0));
      final catchBlock = source.substring(catchIndex, catchIndex + 800);
      expect(catchBlock.contains('yield const <DirectoryUser>[]'), isFalse);
      expect(catchBlock.contains('controller.addError(error, stackTrace)'), isTrue);
    });

    test('audio_feedback_service يفصل مشغّل دخول الأصدقاء عن _effectPlayer', () {
      final source = File(
        'lib/src/core/audio/audio_feedback_service.dart',
      ).readAsStringSync();
      expect(source.contains('_socialPresencePlayer'), isTrue);
      expect(source.contains('sound == AppSound.friendEnteredGamePlanet'), isTrue);
      expect(source.contains('_socialPresencePlayer.setVolume(_systemVolume / 100)'), isTrue);
      expect(source.contains('_socialPresencePlayer.dispose()'), isTrue);
    });

    test('gameplanet_app ينتظر صوت الصديق قبل النطق ويستعيد الحضور عند عودة الشبكة', () {
      final source = File('lib/src/app/gameplanet_app.dart').readAsStringSync();
      final announceIndex = source.indexOf('Future<void> _announceFriendPresenceChanges');
      expect(announceIndex, greaterThanOrEqualTo(0));
      final announceBody = source.substring(announceIndex, announceIndex + 700);
      final playEnteredIndex = announceBody.indexOf(
        'await ref.read(audioFeedbackProvider).play(AppSound.friendEnteredGamePlanet)',
      );
      final speakEnteredIndex = announceBody.indexOf("'{name} دخل إلى GamePlanet.'");
      expect(playEnteredIndex, greaterThanOrEqualTo(0));
      expect(speakEnteredIndex, greaterThan(playEnteredIndex));

      expect(source.contains('_setupLatencyListener()'), isTrue);
      expect(source.contains('_syncConnectedPresenceOnWake'), isTrue);
      expect(source.contains('wakeOnlineDirectoryPolling()'), isTrue);
    });

    test('session_controller لا يكتب offline في طابور Firestore المحلي عند انقطاع الشبكة', () {
      final source = File(
        'lib/src/features/auth/application/session_controller.dart',
      ).readAsStringSync();
      final markIndex = source.indexOf('Future<void> markPresence(');
      expect(markIndex, greaterThanOrEqualTo(0));
      final markBody = source.substring(markIndex, markIndex + 1500);
      expect(
        markBody.contains('if (effectivePresence != Presence.online) {\n        return;\n      }'),
        isTrue,
      );
    });
  });
}
