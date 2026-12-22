import 'package:material_ui/material_ui.dart';

/// سلّم الطباعة في GamePlanet.
///
/// يعتمد التطبيق على خطوط مُضمَّنة عالية الوضوح تدعم العربية والإنجليزية
/// والفرنسية والإسبانية:
/// - [primaryFontFamily]: الخط الأساسي (IBM Plex Sans Arabic) مع تغطية شاملة
///   للحروف والتشكيل والأرقام والحروف اللاتينية المشتركة.
/// - [latinFontFamily]: الخط اللاتيني المخصص (IBM Plex Sans) مع كامل
///   التشكيلات والأحرف الخاصة (الفرنسية والإسبانية والإنجليزية).
/// - [fallbackFontFamilies]: قائمة الخطوط الاحتياطية لضمان عدم سقوط أي محرف.
///
/// قواعد ثابتة:
/// - لا يقل أي نص معروض عن ‎11.5‎ نقطة (تعليمات WCAG للحد الأدنى للقراءة).
/// - النص الأساسي ‎1.65‎ ارتفاع سطر، والعناوين ‎1.28–1.35‎.
/// - الأرقام (النتائج، زمن الاستجابة) تستخدم أرقاماً ثابتة العرض حتى لا
///   ترتجف عند تغيّر الرقم — مهم للاعب يقرأ النتيجة بسرعة.
abstract final class GamePlanetTypography {
  /// عائلة الخط الأساسية للتطبيق (تضم المحارف العربية واللاتينية).
  static const primaryFontFamily = 'GamePlanetFont';

  /// عائلة الخط اللاتينية المخصصة (إنجليزية، فرنسية، إسبانية).
  static const latinFontFamily = 'GamePlanetLatin';

  /// قائمة الخطوط الاحتياطية لضمان التوافق التام.
  static const fallbackFontFamilies = <String>[
    latinFontFamily,
    'sans-serif',
  ];

  static TextTheme build({
    required Brightness brightness,
    required Color onSurface,
    required Color muted,
    required Color primary,
  }) {
    TextStyle t(
      double size,
      FontWeight weight, {
      double height = 1.65,
      double letterSpacing = 0,
      Color? color,
    }) => TextStyle(
      fontFamily: primaryFontFamily,
      fontFamilyFallback: fallbackFontFamilies,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color ?? onSurface,
    );

    return TextTheme(
      displayLarge: t(46, FontWeight.w800, height: 1.2, letterSpacing: -0.4),
      displayMedium: t(38, FontWeight.w800, height: 1.22, letterSpacing: -0.3),
      displaySmall: t(32, FontWeight.w800, height: 1.24, letterSpacing: -0.2),

      headlineLarge: t(29, FontWeight.w800, height: 1.28),
      headlineMedium: t(25, FontWeight.w800, height: 1.3),
      headlineSmall: t(21, FontWeight.w800, height: 1.34),

      titleLarge: t(19, FontWeight.w700, height: 1.42),
      titleMedium: t(17, FontWeight.w700, height: 1.45),
      titleSmall: t(15.5, FontWeight.w700, height: 1.45),

      bodyLarge: t(17, FontWeight.w400),
      bodyMedium: t(15.5, FontWeight.w400),
      bodySmall: t(13.5, FontWeight.w400, height: 1.6, color: muted),

      labelLarge: t(15, FontWeight.w700, height: 1.35),
      labelMedium: t(13, FontWeight.w600, height: 1.35, color: muted),
      labelSmall: t(11.5, FontWeight.w600, height: 1.4, letterSpacing: 0.4, color: muted),
    );
  }

  /// نمط الأرقام: ثابت العرض حتى لا يهتزّ النص عند تحديث النتيجة.
  static TextStyle numeric(TextStyle? base) =>
      (base ?? const TextStyle()).copyWith(
        fontFamily: primaryFontFamily,
        fontFamilyFallback: fallbackFontFamilies,
        fontFeatures: const [FontFeature.tabularFigures()],
      );

  /// نمط الشارات الصغيرة (نص كبير الحرف، متباعد).
  static TextStyle badge(TextStyle? base) =>
      (base ?? const TextStyle()).copyWith(
        fontFamily: primaryFontFamily,
        fontFamilyFallback: fallbackFontFamilies,
        fontSize: 12,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.6,
        height: 1.2,
      );
}
