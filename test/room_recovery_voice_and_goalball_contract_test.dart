import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/features/games/domain/goalball_gesture_logic.dart';

void main() {
  group('استعادة الغرفة بعد الخروج النهائي تشغّل صوت النجاح ثم صوت الانضمام', () {
    test('RoomDetailScreen يستهلك نغمة النجاح ثم يشغّل roomMemberJoined للعضو', () {
      final screen = File(
        'lib/src/features/rooms/presentation/room_detail_screen.dart',
      ).readAsStringSync();
      final presence = File(
        'lib/src/features/rooms/presentation/room_detail/room_detail_presence.dart',
      ).readAsStringSync();
      final voice = File(
        'lib/src/features/rooms/presentation/room_detail/room_detail_voice.dart',
      ).readAsStringSync();

      expect(screen.contains('takeQueuedWelcome()'), isTrue);
      expect(screen.contains('AppSound.loginSuccess'), isTrue);
      expect(screen.contains('AppSound.roomMemberJoined'), isTrue);
      expect(screen.indexOf('AppSound.loginSuccess'), lessThan(screen.indexOf('AppSound.roomMemberJoined')));
      expect(presence.contains('_waitStartupRecoveryAudioIfPending()'), isTrue);
      expect(voice.contains('_waitStartupRecoveryAudioIfPending()'), isTrue);
    });
  });

  group('الانتقال بين الغرف لا يقطع الصوت ولا يعلّق على جارٍ الانضمام', () {
    test('إغلاق الغرفة السابقة مقيّد بمعرّفها ويعالَج رفض الانضمام الفوري', () {
      final voiceCtl = File(
        'lib/src/features/rooms/application/voice_room_controller.dart',
      ).readAsStringSync();
      final agora = File(
        'lib/src/core/voice/agora_voice_service.dart',
      ).readAsStringSync();
      final presence = File(
        'lib/src/features/rooms/presentation/room_detail/room_detail_presence.dart',
      ).readAsStringSync();
      final roomSwitch = File(
        'lib/src/features/rooms/application/room_switch.dart',
      ).readAsStringSync();

      expect(voiceCtl.contains('disconnect({String? expectedRoomId})'), isTrue);
      expect(voiceCtl.contains('isConnectInFlightFor(String roomId)'), isTrue);
      expect(voiceCtl.contains('AgoraVoiceSignalType.joinRejected'), isTrue);
      expect(agora.contains('onLeaveChannel:'), isTrue);
      expect(agora.contains('AgoraVoiceSignal.joinRejected()'), isTrue);
      expect(presence.contains('expectedRoomId: room.id'), isTrue);
      expect(roomSwitch.contains('expectedRoomId: previousRoomId'), isTrue);
    });
  });

  group('كرة الهدف: بلا اهتزازات ومع عتبات أقصر وأدق', () {
    test('room_detail_goalball لا يحتوي أي نداء HapticFeedback', () {
      final goalball = File(
        'lib/src/features/rooms/presentation/room_detail/room_detail_goalball.dart',
      ).readAsStringSync();
      expect(goalball.contains('HapticFeedback'), isFalse);
    });

    test('العتبات الجديدة قصيرة واحترافية للتحضير والرمي والصد', () {
      expect(goalballPrepareSettle, 4.0);
      expect(goalballThrowCommit, 9.0);
      expect(goalballActionCommit, 9.0);
      expect(goalballExpectedFloor, lessThan(goalballActionCommit));
    });
  });
}
