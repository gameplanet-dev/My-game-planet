import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

void _expectValid48kStereoWav(String path, {required int minBytes}) {
  final file = File(path);
  expect(file.existsSync(), isTrue, reason: 'Missing audio asset: $path');
  final bytes = file.readAsBytesSync();
  expect(bytes.length, greaterThan(minBytes), reason: 'Too small WAV: $path');
  final data = ByteData.sublistView(bytes);
  expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF');
  expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WAVE');
  final channels = data.getUint16(22, Endian.little);
  final sampleRate = data.getUint32(24, Endian.little);
  expect(channels, 2, reason: 'Expected stereo WAV for $path');
  expect(sampleRate, 48000, reason: 'Expected 48kHz WAV for $path');
}

void main() {
  group('Clash of Geniuses & Village Ambient Audio Upgrades', () {
    test('أصول صراع العمالقة الصوتية موجودة وبمواصفات استوديو سليمة', () {
      _expectValid48kStereoWav(
        'assets/audio/games/clash-of-geniuses/timer_tick_soft.wav',
        minBytes: 15000,
      );
      _expectValid48kStereoWav(
        'assets/audio/games/clash-of-geniuses/timer_tick.wav',
        minBytes: 40000,
      );
      _expectValid48kStereoWav(
        'assets/audio/games/clash-of-geniuses/life_gained.wav',
        minBytes: 200000,
      );
    });

    test('صوت قرية في النهار بصيغة OGG طويلة ولا يبقى الملف القديم المكرر', () {
      final ogg = File('assets/audio/ambient/day_village_birds.ogg');
      expect(ogg.existsSync(), isTrue);
      final bytes = ogg.readAsBytesSync();
      expect(String.fromCharCodes(bytes.sublist(0, 4)), 'OggS');
      expect(
        bytes.length,
        greaterThan(800000),
        reason: 'تسجيلة دقيقتين مضغوطة يجب أن تفوق ~800KB',
      );
      expect(
        File('assets/audio/ambient/day_village_birds.wav').existsSync(),
        isFalse,
        reason: 'حُذف الملف القديم ذو 11.6 ثانية لمنع تكرار غير مستخدم في الحزمة',
      );
    });

    test('تبقى فترة القراءة صامتة وتُشغّل التكتكة المتدرجة وصوت كسب الروح', () {
      final panel = File(
        'lib/src/features/games/imported/clash-of-geniuses/game_panel.dart',
      ).readAsStringSync();

      final readingBody = panel.substring(
        panel.indexOf('void _startReadingCountdown()'),
        panel.indexOf('void _startCountdown()'),
      );
      expect(readingBody.contains('timer_tick'), isFalse);

      final countdownBody = panel.substring(
        panel.indexOf('void _startCountdown()'),
        panel.indexOf('void _handleRoundResult('),
      );
      expect(countdownBody.contains('timer_tick_soft.wav'), isTrue);
      expect(countdownBody.contains('timer_tick.wav'), isTrue);
      expect(countdownBody.contains('_finalSecondsWindow'), isTrue);

      final resultBody = panel.substring(
        panel.indexOf('void _handleRoundResult('),
        panel.indexOf('void _handlePlayerEliminated('),
      );
      expect(resultBody.contains('earnedOwnLife'), isTrue);
      expect(resultBody.contains('life_gained.wav'), isTrue);
    });
  });
}
