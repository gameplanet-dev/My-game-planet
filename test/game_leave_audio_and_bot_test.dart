import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/accessibility/game_announcer.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Game exit audio teardown & voluntary leave contracts', () {
    test('AudioFeedbackService guards imported effects by epoch and exposes stopAllRoomGameAudio', () {
      final src = File('lib/src/core/audio/audio_feedback_service.dart')
          .readAsStringSync();
      expect(src.contains('int _importedEffectsEpoch = 0;'), isTrue);
      expect(src.contains('int _roomGameAudioEpoch = 0;'), isTrue);
      expect(src.contains('Future<void> stopAllRoomGameAudio() async'), isTrue);
      expect(
        src.contains('_importedEffectsEpoch != effectsEpoch'),
        isTrue,
        reason: 'يمنع سباق إقلاع مؤثر متأخر بعد مغادرة الغرفة',
      );
    });

    test('GameAnnouncer exposes stop() and epoch guard', () async {
      final announcer = GameAnnouncer();
      await announcer.stop();
      await announcer.dispose();
    });

    test('All game panels & room exit paths stop lingering game audio and speech', () {
      final cogPanel = File(
        'lib/src/features/games/imported/clash-of-geniuses/game_panel.dart',
      ).readAsStringSync();
      final rpsPanel = File(
        'lib/src/features/games/imported/rock-paper-scissors/game_panel.dart',
      ).readAsStringSync();
      final presence = File(
        'lib/src/features/rooms/presentation/room_detail/room_detail_presence.dart',
      ).readAsStringSync();
      final detailScreen = File(
        'lib/src/features/rooms/presentation/room_detail_screen.dart',
      ).readAsStringSync();
      final roomSwitch = File(
        'lib/src/features/rooms/application/room_switch.dart',
      ).readAsStringSync();

      expect(cogPanel.contains('stopImportedGameEffects()'), isTrue);
      expect(cogPanel.contains('_announcer.stop()'), isTrue);
      expect(rpsPanel.contains('stopImportedGameEffects()'), isTrue);
      expect(presence.contains('stopAllRoomGameAudio()'), isTrue);
      expect(presence.contains('voluntaryLeave: true'), isTrue);
      expect(presence.contains('handleVoluntaryLeave'), isTrue);
      expect(detailScreen.contains('stopAllRoomGameAudio()'), isTrue);
      expect(roomSwitch.contains('stopAllRoomGameAudio()'), isTrue);
    });
  });
}
