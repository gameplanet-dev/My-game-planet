import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/theme/gameplanet_theme.dart';
import 'package:gameplanet/src/core/theme/gameplanet_typography.dart';

void main() {
  group('عقد الخطوط وسلّم الطباعة — GamePlanetTypography', () {
    test('أسماء عائلات الخطوط والبدائل معرّفة بدقة', () {
      expect(GamePlanetTypography.primaryFontFamily, 'GamePlanetFont');
      expect(GamePlanetTypography.latinFontFamily, 'GamePlanetLatin');
      expect(
        GamePlanetTypography.fallbackFontFamilies,
        containsAll(<String>['GamePlanetLatin', 'sans-serif']),
      );
    });

    test('جميع أنماط سلّم الطباعة الـ15 تحمل الخط الأساسي وقائمة البدائل', () {
      final textTheme = GamePlanetTypography.build(
        brightness: Brightness.dark,
        onSurface: Colors.white,
        muted: Colors.grey,
        primary: Colors.amber,
      );

      final styles = <TextStyle?>[
        textTheme.displayLarge,
        textTheme.displayMedium,
        textTheme.displaySmall,
        textTheme.headlineLarge,
        textTheme.headlineMedium,
        textTheme.headlineSmall,
        textTheme.titleLarge,
        textTheme.titleMedium,
        textTheme.titleSmall,
        textTheme.bodyLarge,
        textTheme.bodyMedium,
        textTheme.bodySmall,
        textTheme.labelLarge,
        textTheme.labelMedium,
        textTheme.labelSmall,
      ];

      expect(styles.length, 15);
      for (final style in styles) {
        expect(style, isNotNull);
        expect(style!.fontFamily, GamePlanetTypography.primaryFontFamily);
        expect(
          style.fontFamilyFallback,
          GamePlanetTypography.fallbackFontFamilies,
        );
      }
    });

    test('نمطا الأرقام والشارات يحملان عائلة الخطوط وبدائلها', () {
      final numeric = GamePlanetTypography.numeric(const TextStyle());
      expect(numeric.fontFamily, GamePlanetTypography.primaryFontFamily);
      expect(
        numeric.fontFamilyFallback,
        GamePlanetTypography.fallbackFontFamilies,
      );

      final badge = GamePlanetTypography.badge(const TextStyle());
      expect(badge.fontFamily, GamePlanetTypography.primaryFontFamily);
      expect(
        badge.fontFamilyFallback,
        GamePlanetTypography.fallbackFontFamilies,
      );
    });

    test('الثيمات الثلاثة ترث عائلات الخطوط الأساسية والبديلة', () {
      final themes = <ThemeData>[
        GamePlanetTheme.dark,
        GamePlanetTheme.light,
        GamePlanetTheme.highContrast,
      ];

      for (final theme in themes) {
        expect(
          theme.textTheme.bodyMedium?.fontFamily,
          GamePlanetTypography.primaryFontFamily,
        );
        expect(
          theme.textTheme.bodyMedium?.fontFamilyFallback,
          GamePlanetTypography.fallbackFontFamilies,
        );
        expect(
          theme.textTheme.titleMedium?.fontFamily,
          GamePlanetTypography.primaryFontFamily,
        );
        expect(
          theme.textTheme.titleMedium?.fontFamilyFallback,
          GamePlanetTypography.fallbackFontFamilies,
        );
      }
    });

    test('ملفات الخطوط الستة موجودة فعلياً في مجلد assets/fonts بحجم سليم', () {
      final expectedFonts = <String>[
        'IBMPlexSansArabic-Regular.ttf',
        'IBMPlexSansArabic-SemiBold.ttf',
        'IBMPlexSansArabic-Bold.ttf',
        'IBMPlexSans-Regular.ttf',
        'IBMPlexSans-SemiBold.ttf',
        'IBMPlexSans-Bold.ttf',
      ];

      for (final fontName in expectedFonts) {
        final file = File('assets/fonts/$fontName');
        expect(file.existsSync(), isTrue, reason: 'الملف $fontName غير موجود');
        expect(
          file.lengthSync(),
          greaterThan(100 * 1024),
          reason: 'الملف $fontName تالف أو فارغ',
        );
      }
    });

    test('ملف pubspec.yaml يسجّل عائلتي الخطوط وأوزانها الثلاثة', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, contains('family: GamePlanetFont'));
      expect(pubspec, contains('family: GamePlanetLatin'));
      expect(pubspec, contains('assets/fonts/IBMPlexSansArabic-Regular.ttf'));
      expect(pubspec, contains('assets/fonts/IBMPlexSansArabic-SemiBold.ttf'));
      expect(pubspec, contains('assets/fonts/IBMPlexSansArabic-Bold.ttf'));
      expect(pubspec, contains('assets/fonts/IBMPlexSans-Regular.ttf'));
      expect(pubspec, contains('assets/fonts/IBMPlexSans-SemiBold.ttf'));
      expect(pubspec, contains('assets/fonts/IBMPlexSans-Bold.ttf'));
    });
  });
}
