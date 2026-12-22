import 'package:flutter_test/flutter_test.dart';

import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/core/voice/spatial_audio_layout.dart';
import 'package:gameplanet/src/shared/models/app_settings.dart';

/// عقد الصوت المكاني وتوزيع المتحدثين.
///
/// **ما يحرسه هذا الملف؟**
/// 1. ثبات مواضع المتحدثين على المستوى الأفقي لمنع إرباك اللاعب الكفيف.
/// 2. منع التصادم وعدم تجاوز سعة المواضع المتميزة سمعياً (5 مواضع).
/// 3. إسناد موضع ثابت للمتحدث طوال وجوده في الغرفة (idempotence).
/// 4. تحرير الموضع عند المغادرة ليكون متاحاً لمن يدخل بعده.
/// 5. تكامل إعداد `spatialAudio` في `AppSettings` وتطابقه عبر اللغات.
void main() {
  group('SpatialAudioLayout 3D', () {
    test('عدد المقاعد المتاحة هو 30 وتأخذ إحداثيات X Y Z صحيحة', () {
      expect(SpatialAudioLayout.slots.length, 30);
      expect(SpatialAudioLayout.slots.first[1], 0.0); // Y is always 0
    });

    test('إسناد المقاعد يوزع بترتيب وتسجيل صحيح', () {
      final layout = SpatialAudioLayout();
      final pos1 = layout.assign(101);
      expect(pos1, isNotNull);
      expect(layout.assignedCount, 1);
      expect(layout.positionFor(101), pos1);

      final pos2 = layout.assign(102);
      expect(pos2, isNotNull);
      expect(pos2, isNot(equals(pos1)));
      expect(layout.assignedCount, 2);
    });

    test('الإسناد المتكرر لنفس الشخص يرجع نفس الإحداثيات (idempotent)', () {
      final layout = SpatialAudioLayout();
      final first = layout.assign(101);
      layout.assign(102);
      final second = layout.assign(101);
      expect(first, equals(second));
      expect(layout.assignedCount, 2);
    });

    test('المقاعد الإضافية بعد الـ 30 لا تجد مكاناً فترجع null', () {
      final layout = SpatialAudioLayout();
      for (var i = 1; i <= 30; i++) {
        expect(layout.assign(i), isNotNull);
      }
      expect(layout.isFull, isTrue);
      expect(layout.assign(31), isNull);
    });

    test('تحرير المقعد يتيحه للقادم الجديد', () {
      final layout = SpatialAudioLayout();
      for (var i = 1; i <= 30; i++) {
        layout.assign(i);
      }
      expect(layout.isFull, isTrue);
      
      layout.release(5);
      expect(layout.isFull, isFalse);
      
      final pos = layout.assign(31);
      expect(pos, isNotNull);
      expect(layout.isFull, isTrue);
    });
  });

  group('AppSettings.spatialAudio', () {
    test('الافتراضي مُعطَّل (false) لحماية من لا يملك سماعات', () {
      expect(AppSettings.defaults().spatialAudio, isFalse);
    });

    test('copyWith ينقل حالة الصوت المكاني ويحفظ سائر الحقول', () {
      final base = AppSettings.defaults();
      final changed = base.copyWith(spatialAudio: true);
      expect(changed.spatialAudio, isTrue);
      expect(changed.voiceQuality, base.voiceQuality);
      expect(changed.voiceVolume, base.voiceVolume);
      expect(changed.gameVolume, base.gameVolume);
      expect(changed.appearance, base.appearance);
      expect(changed.language, base.language);
    });

    test('الرحلة الكاملة: toData ← fromData تحفظ قيمة spatialAudio', () {
      for (final active in [true, false]) {
        final data = AppSettings.defaults().copyWith(spatialAudio: active).toData();
        expect(data['spatialAudio'], active);
        expect(AppSettings.fromData(data).spatialAudio, active);
      }
    });

    test('غياب المفتاح يسقط إلى false افتراضياً ولا يرمي خطأ', () {
      final data = AppSettings.defaults().toData()..remove('spatialAudio');
      expect(AppSettings.fromData(data).spatialAudio, isFalse);
    });
  });

  group('Spatial audio localization parity', () {
    test('مفاتيح الصوت المكاني مترجمة وغير فارغة في اللغات الأربع', () {
      final keys = [
        'الصوت المكاني',
        'تسمع كل متحدث من جهة مختلفة، فتعرف من تكلّم من الاتجاه بلا انتظار إعلان. يحتاج سماعات ليُسمع أثره.',
        'تم تفعيل الصوت المكاني.',
        'تم إيقاف الصوت المكاني.',
      ];

      for (final lang in ['ar', 'en', 'fr', 'es']) {
        final strings = AppStrings.forLanguageCode(lang);
        for (final key in keys) {
          final translated = strings.text(key);
          expect(translated.trim(), isNotEmpty);
          if (lang != 'ar') {
            final arabic = RegExp(r'[\u0600-\u06FF]');
            expect(
              arabic.hasMatch(translated),
              isFalse,
              reason: 'Key "$key" in language "$lang" contains untranslated Arabic: $translated',
            );
          }
        }
      }
    });
  });
}
