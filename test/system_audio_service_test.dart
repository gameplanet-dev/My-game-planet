import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/audio/system_audio_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SystemAudioService', () {
    test('instance is accessible and singleton', () {
      final a = SystemAudioService.instance;
      final b = SystemAudioService.instance;
      expect(identical(a, b), isTrue);
    });

    test('clamping handles out-of-range volume values gracefully', () async {
      final service = SystemAudioService.instance;
      final resLow = await service.setMediaVolume(-10);
      expect(resLow, 0);

      final resHigh = await service.setMediaVolume(150);
      expect(resHigh, 100);

      final resMid = await service.setMediaVolume(75);
      expect(resMid, 75);
    });

    test('getMediaVolume returns null in test environment without throwing', () async {
      final service = SystemAudioService.instance;
      // In flutter test (non-Android / no native host), it should return null safely
      final volume = await service.getMediaVolume();
      expect(volume == null || (volume >= 0 && volume <= 100), isTrue);
    });
  });
}
