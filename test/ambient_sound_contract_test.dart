import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:gameplanet/src/core/audio/ambient_sound_service.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/shared/models/app_settings.dart';

void main() {
  group('AmbientSoundType and assets', () {
    test('الأصوات الأربعة معرّفة بمسارات أصول صحيحة ومضغوطة', () {
      expect(
        AmbientSoundService.assetFor(AmbientSoundType.campfire),
        'assets/audio/ambient/campfire.wav',
      );
      expect(
        AmbientSoundService.assetFor(AmbientSoundType.rain),
        'assets/audio/ambient/gentle_rain.wav',
      );
      expect(
        AmbientSoundService.assetFor(AmbientSoundType.forest),
        'assets/audio/ambient/night_forest.wav',
      );
      expect(
        AmbientSoundService.assetFor(AmbientSoundType.village),
        'assets/audio/ambient/day_village_birds.ogg',
      );
      for (final type in AmbientSoundType.values) {
        expect(File(AmbientSoundService.assetFor(type)).existsSync(), isTrue);
      }
    });

    test('كل نوع له مسار مختلف — لا نوعان يشيران إلى ملف واحد', () {
      // لو تشارك نوعان ملفاً واحداً، لَما سمع المستخدم فرقاً بينهما وبدا
      // الخيار معطوباً. والقائمة مشتقّة من `values` فلا يُنسى نوع جديد.
      final paths = AmbientSoundType.values
          .map(AmbientSoundService.assetFor)
          .toList(growable: false);
      expect(paths.toSet().length, AmbientSoundType.values.length);
    });

    test('كل مسار داخل مجلد المؤثرات وممتدّ بامتداد مدعوم', () {
      // شرطان بنيويّان: المجلد يضمن أن أداة نشر المانيفست
      // (tools/publish_internal_assets.ps1) تلتقطه، والامتداد يضمن أن
      // `just_audio` يستطيع فكّه على Android.
      for (final type in AmbientSoundType.values) {
        final path = AmbientSoundService.assetFor(type);
        expect(
          path.startsWith('assets/audio/ambient/'),
          isTrue,
          reason: '$type خارج مجلد المؤثرات: $path',
        );
        expect(
          const ['.mp3', '.wav', '.ogg', '.m4a']
              .any((extension) => path.endsWith(extension)),
          isTrue,
          reason: '$type بامتداد غير مدعوم: $path',
        );
      }
    });
  });

  group('AppSettings.ambientSound', () {
    test('الافتراضي مُعطَّل (false) لحماية المستخدم من فرض الأصوات', () {
      final defaults = AppSettings.defaults();
      expect(defaults.ambientSoundEnabled, isFalse);
      expect(defaults.ambientSoundType, AmbientSoundType.rain);
      expect(defaults.ambientSoundVolume, 15);
      expect(defaults.ambientSoundAppWide, isFalse);
    });

    test('copyWith ينقل حالة المؤثرات الصوتية ويحفظ سائر الحقول', () {
      final base = AppSettings.defaults();
      final changed = base.copyWith(
        ambientSoundEnabled: true,
        ambientSoundType: AmbientSoundType.campfire,
        ambientSoundVolume: 30,
        ambientSoundAppWide: true,
      );
      expect(changed.ambientSoundEnabled, isTrue);
      expect(changed.ambientSoundType, AmbientSoundType.campfire);
      expect(changed.ambientSoundVolume, 30);
      expect(changed.ambientSoundAppWide, isTrue);
      expect(changed.voiceQuality, base.voiceQuality);
      expect(changed.voiceVolume, base.voiceVolume);
      expect(changed.gameVolume, base.gameVolume);
      expect(changed.appearance, base.appearance);
      expect(changed.language, base.language);
    });

    test('الرحلة الكاملة: toData ← fromData تحفظ إعدادات المؤثرات الصوتية', () {
      final data = AppSettings.defaults()
          .copyWith(
            ambientSoundEnabled: true,
            ambientSoundType: AmbientSoundType.forest,
            ambientSoundVolume: 25,
            ambientSoundAppWide: true,
          )
          .toData();

      expect(data['ambientSoundEnabled'], isTrue);
      expect(data['ambientSoundType'], 'forest');
      expect(data['ambientSoundVolume'], 25);
      expect(data['ambientSoundAppWide'], isTrue);

      final restored = AppSettings.fromData(data);
      expect(restored.ambientSoundEnabled, isTrue);
      expect(restored.ambientSoundType, AmbientSoundType.forest);
      expect(restored.ambientSoundVolume, 25);
      expect(restored.ambientSoundAppWide, isTrue);
    });

    test('غياب المفاتيح يسقط إلى الافتراضيات بأمان ولا يرمي خطأ', () {
      final data = AppSettings.defaults().toData()
        ..remove('ambientSoundEnabled')
        ..remove('ambientSoundType')
        ..remove('ambientSoundVolume')
        ..remove('ambientSoundAppWide');

      final restored = AppSettings.fromData(data);
      expect(restored.ambientSoundEnabled, isFalse);
      expect(restored.ambientSoundType, AmbientSoundType.rain);
      expect(restored.ambientSoundVolume, 15);
      expect(restored.ambientSoundAppWide, isFalse);
    });

    test('تقييد مستوى الصوت بين 0 و 100', () {
      final low = AppSettings.fromData({'ambientSoundVolume': -5});
      expect(low.ambientSoundVolume, 0);

      final high = AppSettings.fromData({'ambientSoundVolume': 150});
      expect(high.ambientSoundVolume, 100);
    });
  });

  group('Ambient sound localization parity', () {
    test('مفاتيح المؤثرات الصوتية مترجمة في اللغات الأربع وخالية من العربية في غيرها', () {
      final keys = [
        'المؤثرات الصوتية',
        'تفعيل المؤثرات الصوتية',
        'تم تفعيل المؤثرات الصوتية.',
        'تم إيقاف المؤثرات الصوتية.',
        'اختر مؤثرك الصوتي المفضل',
        'صوت نار وحطب للاسترخاء والراحة',
        'صوت مطر هادئ',
        'صوت غابة هادئة في الليل مع أصوات الحشرات',
        'صوت قرية هادئة في النهار مع تغريد الطيور',
        'تشغيل المعاينة',
        'إيقاف المعاينة',
        'تشغيل في كامل التطبيق',
        'تشغيل المؤثر الصوتي أثناء تصفح التطبيق وليس فقط داخل الغرف.',
        'مستوى صوت المؤثرات',
        'أصوات طبيعة هادئة في الخلفية تضفي أجواء مريحة أثناء الدردشة والتصفح.',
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
            );
          }
        }
      }
    });

    test('المفاتيح ذات المعاملات تستبدل المتغيرات بشكل صحيح عبر كل اللغات', () {
      for (final lang in ['ar', 'en', 'fr', 'es']) {
        final strings = AppStrings.forLanguageCode(lang);
        final volumeText = strings.text('مستوى صوت المؤثرات: {volume}%', {
          'volume': 20,
        });
        expect(volumeText, contains('20%'));

        final previewPlay = strings.text('معاينة {name}', {'name': 'TestSound'});
        expect(previewPlay, contains('TestSound'));

        final previewStop =
            strings.text('إيقاف معاينة {name}', {'name': 'TestSound'});
        expect(previewStop, contains('TestSound'));
      }
    });
  });
}
