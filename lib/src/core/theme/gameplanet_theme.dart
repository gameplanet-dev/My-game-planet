import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'gameplanet_semantics.dart';
import 'gameplanet_tokens.dart';
import 'gameplanet_typography.dart';

/// لوحة GamePlanet الأساسية.
///
/// تبقى كما هي لأجل التوافق مع الشاشات التي تستوردها مباشرة، لكن أي لون
/// دلالي جديد (نجاح، تحذير، حضور، بثّ مباشر) يجب أن يأتي من
/// [GamePlanetSemantics] عبر `context.gp` وليس من هنا.
///
/// **ملاحظة عن النظام الداكن:** `midnight` هي «ورقة الصفحة». جعلناها أعمق
/// من السابق عن قصد: في الوضع الداكن يأتي العمق من فرق السطوع لا من الظل،
/// فكلما كانت الصفحة أغمق بدت البطاقة (`deepSpace`) مرتفعة عنها بوضوح.
abstract final class GamePlanetColors {
  static const midnight = Color(0xFF060A12);
  static const deepSpace = Color(0xFF101A2D);
  static const nebula = Color(0xFF1A2945);
  static const starlight = Color(0xFFEAF2FF);
  static const gold = Color(0xFFF6C65D);
  static const goldSoft = Color(0xFFFFE6A6);
  static const aurora = Color(0xFF53DDBC);
  static const danger = Color(0xFFFF7C84);
  static const ink = Color(0xFF111827);
  static const cloud = Color(0xFFF1F4FA);
  static const skySurface = Color(0xFFFFFFFF);
  static const skyOutline = Color(0xFFD5DCEA);
}

/// الثيم المركزي للتطبيق.
///
/// كل شاشة في GamePlanet ترث من هنا. لذلك أي تحسين بصري يُكتب هنا ينتقل
/// تلقائياً إلى الـ125 ملفاً بلا لمس أي منها — وهذا ما يجعله آمناً
/// لإمكانية الوصول: لا نغيّر بنية أي شاشة، بل نغيّر لغتها البصرية فقط.
abstract final class GamePlanetTheme {
  static ThemeData get dark => _build(
    brightness: Brightness.dark,
    scheme: const ColorScheme.dark(
      primary: GamePlanetColors.gold,
      onPrimary: GamePlanetColors.ink,
      secondary: GamePlanetColors.aurora,
      onSecondary: GamePlanetColors.ink,
      surface: GamePlanetColors.deepSpace,
      onSurface: GamePlanetColors.starlight,
      error: GamePlanetColors.danger,
      onError: GamePlanetColors.ink,
      outline: Color(0xFF3B4D6B),
      outlineVariant: Color(0xFF2C3E5C),
      // سلّم السطوح في الداكن يذهب **صاعداً بالإضاءة**: كلما ارتفع العنصر
      // صار أسطع. هذا هو مصدر العمق في هذا النظام بدل الظل.
      surfaceContainerHighest: GamePlanetColors.nebula,
      surfaceContainerHigh: Color(0xFF16233C),
      surfaceContainer: GamePlanetColors.deepSpace,
      surfaceContainerLow: Color(0xFF0B1120),
      surfaceContainerLowest: GamePlanetColors.midnight,
    ),
    scaffold: GamePlanetColors.midnight,
    panel: GamePlanetColors.deepSpace,
    elevatedPanel: GamePlanetColors.nebula,
    titleColor: GamePlanetColors.starlight,
    mutedText: const Color(0xFFB7C3D7),
    semantics: GamePlanetSemantics.dark,
  );

  static ThemeData get light => _build(
    brightness: Brightness.light,
    scheme: const ColorScheme.light(
      primary: Color(0xFF855800),
      onPrimary: Colors.white,
      secondary: Color(0xFF007C62),
      onSecondary: Colors.white,
      surface: GamePlanetColors.skySurface,
      onSurface: GamePlanetColors.ink,
      error: Color(0xFFB32634),
      onError: Colors.white,
      outline: GamePlanetColors.skyOutline,
      outlineVariant: Color(0xFFE3E9F3),
      // في الفاتح السطوح **ثابتة بيضاء**، والعمق يأتي من الظل وحده. لذلك
      // لا نغمّق السطوح العالية: نافذة الحوار بيضاء نقية كالبطاقة تماماً،
      // ويفصلها ظلها العميق لا لونها.
      surfaceContainerHighest: Color(0xFFEAF0FA),
      surfaceContainerHigh: GamePlanetColors.skySurface,
      surfaceContainer: GamePlanetColors.skySurface,
      surfaceContainerLow: Color(0xFFF8FAFD),
      surfaceContainerLowest: GamePlanetColors.cloud,
    ),
    scaffold: GamePlanetColors.cloud,
    panel: GamePlanetColors.skySurface,
    elevatedPanel: const Color(0xFFEAF0FA),
    titleColor: GamePlanetColors.ink,
    mutedText: const Color(0xFF526178),
    semantics: GamePlanetSemantics.light,
  );

  /// وضع التباين العالي — معيار WCAG AAA (‎7:1‎).
  ///
  /// **لماذا `_build` نفسها بدل ثيم مكتوب من الصفر؟** لأن قيمة هذا الوضع
  /// ليست في شكل مختلف، بل في **نفس التركيب بأقصى فصل**. إعادة استخدام
  /// `_build` تعني أن كل إصلاح في سلوك الأزرار أو حلقات التركيز أو مساحات
  /// اللمس ينتقل إليه تلقائياً — فلا يتخلّف وضعُ إمكانية الوصول عن بقية
  /// التطبيق، وهو أكثر ما يحدث في المشاريع الحقيقية.
  ///
  /// ما يتغيّر فعلاً هنا ثلاثة أشياء فقط:
  /// 1. `Brightness.dark` مع أسطح **سوداء صافية** كلها، فلا فرق سطوع
  ///    يُتّكل عليه للفصل.
  /// 2. الألوان الدلالية من [GamePlanetSemantics.highContrast]، وأضعفها
  ///    ‎9.56:1‎.
  /// 3. سماكة الحدود تُضاعف داخل `_build` لأن `semantics.highContrast`
  ///    صحيح — الحد هو آلية الفصل الوحيدة.
  static ThemeData get highContrast => _build(
    brightness: Brightness.dark,
    scheme: const ColorScheme.dark(
      primary: Color(0xFFF6C65D), // 13.15:1 على الأسود
      onPrimary: Colors.black, // 13.15:1 على primary
      secondary: Color(0xFF53DDBC), // 12.44:1
      onSecondary: Colors.black,
      surface: Colors.black,
      onSurface: Colors.white, // 21:1
      error: Color(0xFFFF7C84), // 8.47:1
      onError: Colors.black,
      outline: Color(0xFFE8EDF5), // 17.86:1 — الحد القوي
      outlineVariant: Color(0xFF93A3BC), // 8.21:1 — الحد الرقيق
      // كل السطوح سوداء: لا سلّم إضاءة إطلاقاً. الفصل من الحد لا من السطوع.
      surfaceContainerHighest: Colors.black,
      surfaceContainerHigh: Colors.black,
      surfaceContainer: Colors.black,
      surfaceContainerLow: Colors.black,
      surfaceContainerLowest: Colors.black,
    ),
    scaffold: Colors.black,
    panel: Colors.black,
    elevatedPanel: Colors.black,
    titleColor: Colors.white,
    mutedText: const Color(0xFFD9E0EC), // 15.82:1
    semantics: GamePlanetSemantics.highContrast,
  );

  static ThemeData _build({
    required Brightness brightness,
    required ColorScheme scheme,
    required Color scaffold,
    required Color panel,
    required Color elevatedPanel,
    required Color titleColor,
    required Color mutedText,
    required GamePlanetSemantics semantics,
  }) {
    final isDark = brightness == Brightness.dark;

    // سماكة الحد الفاصلة. في التباين العالي لا يوجد فرق سطوع يفصل السطح عن
    // الصفحة (كلاهما أسود صافٍ)، فيصبح الحد **آلية الفصل الوحيدة** — ولذلك
    // نضاعف سماكته. هذا ليس تجميلاً بل شرط قراءة: حدٌّ بكسل واحد بلون ساطع
    // يفصل لونياً لكنه يذوب على شاشة عالية الكثافة.
    final double hairlineWidth = semantics.isHighContrast ? 2.0 : 1.0;

    final textTheme = GamePlanetTypography.build(
      brightness: brightness,
      onSurface: titleColor,
      muted: mutedText,
      primary: scheme.primary,
    );

    final hairline = BorderSide(color: semantics.hairline, width: hairlineWidth);

    final cardShape = RoundedRectangleBorder(
      borderRadius: GpRadius.rLg,
      side: hairline,
    );
    final controlShape = RoundedRectangleBorder(borderRadius: GpRadius.rMd);

    // ── عمق الألواح العائمة: الفرق الجوهري بين النظامين ────────────────
    //
    // الفاتح: السطح أبيض، والعمق من ظل حقيقي عميق.
    // الداكن: الظل لا يُرى على خلفية داكنة، فالسطح نفسه أسطع من الصفحة،
    //        وحدّه أوضح ليعرّف حافته. هذا هو «العمق بالإضاءة».
    final double overlayElevation = isDark ? 0 : 12;
    final Color overlayShadow = isDark
        ? Colors.black
        : semantics.shadow.withValues(alpha: 0.38);
    final Color overlaySurface = isDark
        ? scheme.surfaceContainerHigh
        : scheme.surface;
    final BorderSide overlayBorder = BorderSide(
      color: isDark ? semantics.hairlineStrong : semantics.hairline,
      width: hairlineWidth,
    );
    final overlayShape = RoundedRectangleBorder(
      borderRadius: GpRadius.rXl,
      side: overlayBorder,
    );
    final menuShape = RoundedRectangleBorder(
      borderRadius: GpRadius.rMd,
      side: overlayBorder,
    );

    /// حلقة التركيز: تبقى 3 بكسل كما كانت، لأنها العلامة الوحيدة التي
    /// يعتمد عليها مستخدم لوحة المفاتيح و Switch Access لمعرفة مكانه.
    WidgetStateProperty<BorderSide?> focusRing(BorderSide normal) =>
        WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.focused)) {
            return BorderSide(color: scheme.secondary, width: 3);
          }
          return normal;
        });

    return ThemeData(
      useMaterial3: true,
      fontFamily: GamePlanetTypography.primaryFontFamily,
      fontFamilyFallback: GamePlanetTypography.fallbackFontFamilies,
      brightness: brightness,
      colorScheme: scheme,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      scaffoldBackgroundColor: scaffold,
      canvasColor: panel,
      disabledColor: mutedText.withValues(alpha: 0.38),
      focusColor: scheme.secondary.withValues(alpha: isDark ? 0.30 : 0.22),
      hoverColor: scheme.secondary.withValues(alpha: 0.12),
      highlightColor: scheme.secondary.withValues(alpha: 0.16),
      splashColor: scheme.primary.withValues(alpha: 0.12),
      visualDensity: VisualDensity.standard,
      // لا نغيّر انتقالات الصفحات الافتراضية: قارئ الشاشة يتوقّعها،
      // وتقليل الحركة على مستوى النظام يعطّلها من تلقاء نفسه.
      extensions: <ThemeExtension<dynamic>>[semantics],

      iconTheme: IconThemeData(color: titleColor, size: 24),
      primaryIconTheme: IconThemeData(color: scheme.onPrimary, size: 24),

      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: titleColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        iconTheme: IconThemeData(color: titleColor, size: 26),
        actionsIconTheme: IconThemeData(color: scheme.primary, size: 26),
        titleTextStyle: textTheme.titleLarge?.copyWith(
          fontSize: 20,
          fontWeight: FontWeight.w800,
        ),
      ),

      cardTheme: CardThemeData(
        color: isDark ? scheme.surfaceContainer : scheme.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: isDark
            ? Colors.black
            : semantics.shadow.withValues(alpha: 0.30),
        // البطاقة الخام في الفاتح ترفعها ظلّها، وفي الداكن يفصلها لونها.
        elevation: isDark ? 0 : 2,
        margin: const EdgeInsets.symmetric(vertical: GpSpace.xs),
        shape: cardShape,
        clipBehavior: Clip.antiAlias,
      ),

      dialogTheme: DialogThemeData(
        backgroundColor: overlaySurface,
        surfaceTintColor: Colors.transparent,
        shadowColor: overlayShadow,
        elevation: overlayElevation,
        shape: overlayShape,
        insetPadding: const EdgeInsets.symmetric(
          horizontal: GpSpace.lg,
          vertical: GpSpace.xl,
        ),
        titleTextStyle: textTheme.headlineSmall?.copyWith(fontSize: 21),
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: mutedText),
        actionsPadding: const EdgeInsets.fromLTRB(
          GpSpace.lg,
          0,
          GpSpace.lg,
          GpSpace.md,
        ),
      ),

      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: overlaySurface,
        surfaceTintColor: Colors.transparent,
        modalBackgroundColor: overlaySurface,
        shadowColor: overlayShadow,
        elevation: overlayElevation,
        modalElevation: overlayElevation,
        modalBarrierColor: isDark
            ? Colors.black.withValues(alpha: 0.66)
            : Colors.black.withValues(alpha: 0.34),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(GpRadius.xxl),
          ),
          side: BorderSide(
            color: isDark ? semantics.hairlineStrong : semantics.hairline,
            width: hairlineWidth,
          ),
        ),
        showDragHandle: false,
        dragHandleColor: semantics.hairlineStrong,
      ),

      drawerTheme: DrawerThemeData(
        backgroundColor: panel,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrimColor: isDark
            ? Colors.black.withValues(alpha: 0.62)
            : Colors.black.withValues(alpha: 0.32),
        shape: const RoundedRectangleBorder(
          // `end` تتبع اتجاه اللغة: يمين في العربية، يسار في الإنجليزية،
          // فتبقى الحافة المستديرة دائماً في الجهة المواجهة للمحتوى.
          borderRadius: BorderRadiusDirectional.horizontal(
            end: Radius.circular(GpRadius.xl),
          ),
        ),
      ),

      navigationDrawerTheme: NavigationDrawerThemeData(
        backgroundColor: panel,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        indicatorColor: scheme.primary.withValues(alpha: isDark ? 0.20 : 0.14),
        indicatorShape: RoundedRectangleBorder(
          borderRadius: GpRadius.rMd,
        ),
      ),

      dividerTheme: DividerThemeData(
        color: semantics.hairline,
        thickness: 1,
        space: GpSpace.xl,
      ),

      listTileTheme: ListTileThemeData(
        minVerticalPadding: 13,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: GpSpace.md,
          vertical: 6,
        ),
        iconColor: scheme.primary,
        textColor: titleColor,
        titleTextStyle: textTheme.titleMedium,
        subtitleTextStyle: textTheme.bodySmall,
        leadingAndTrailingTextStyle: textTheme.labelLarge,
        shape: RoundedRectangleBorder(borderRadius: GpRadius.rMd),
        selectedColor: scheme.primary,
        selectedTileColor: scheme.primary.withValues(alpha: isDark ? 0.16 : 0.10),
      ),

      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: elevatedPanel,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: GpSpace.md,
          vertical: GpSpace.md,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(color: mutedText),
        floatingLabelStyle: textTheme.labelLarge?.copyWith(
          color: scheme.primary,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: mutedText.withValues(alpha: 0.75),
        ),
        helperStyle: textTheme.bodySmall,
        errorStyle: textTheme.bodySmall?.copyWith(
          color: scheme.error,
          fontWeight: FontWeight.w600,
        ),
        prefixIconColor: mutedText,
        suffixIconColor: mutedText,
        border: OutlineInputBorder(
          borderRadius: GpRadius.rMd,
          borderSide: BorderSide(color: semantics.hairlineStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: GpRadius.rMd,
          borderSide: BorderSide(color: semantics.hairlineStrong),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: GpRadius.rMd,
          borderSide: BorderSide(color: semantics.hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: GpRadius.rMd,
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: GpRadius.rMd,
          borderSide: BorderSide(color: scheme.error, width: 1.4),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: GpRadius.rMd,
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
      ),

      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size.fromHeight(54)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontSize: 17, fontWeight: FontWeight.w800, height: 1.3),
          ),
          shape: WidgetStatePropertyAll(controlShape),
          elevation: const WidgetStatePropertyAll(0),
          side: focusRing(BorderSide.none),
        ),
      ),

      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size.fromHeight(54)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          ),
          elevation: const WidgetStatePropertyAll(0),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontSize: 17, fontWeight: FontWeight.w800, height: 1.3),
          ),
          shape: WidgetStatePropertyAll(controlShape),
          side: focusRing(BorderSide.none),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size.fromHeight(54)),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 22, vertical: 16),
          ),
          foregroundColor: WidgetStatePropertyAll(titleColor),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontSize: 17, fontWeight: FontWeight.w700, height: 1.3),
          ),
          shape: WidgetStatePropertyAll(controlShape),
          side: focusRing(BorderSide(color: semantics.hairlineStrong, width: 1.3)),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStatePropertyAll(scheme.primary),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontSize: 16, fontWeight: FontWeight.w700, height: 1.3),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: GpRadius.rSm),
          ),
          side: focusRing(BorderSide.none),
        ),
      ),

      iconButtonTheme: IconButtonThemeData(
        style: ButtonStyle(
          iconSize: const WidgetStatePropertyAll(24),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: GpRadius.rSm),
          ),
          side: focusRing(BorderSide.none),
        ),
      ),

      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
        focusElevation: 3,
        highlightElevation: 2,
        extendedTextStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
        ),
        shape: RoundedRectangleBorder(borderRadius: GpRadius.rLg),
      ),

      tabBarTheme: TabBarThemeData(
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: scheme.primary.withValues(alpha: isDark ? 0.22 : 0.14),
          borderRadius: GpRadius.rSm,
        ),
        labelColor: titleColor,
        unselectedLabelColor: mutedText,
        labelStyle: const TextStyle(fontWeight: FontWeight.w800),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),

      snackBarTheme: SnackBarThemeData(
        backgroundColor: overlaySurface,
        actionTextColor: scheme.primary,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: titleColor),
        behavior: SnackBarBehavior.floating,
        elevation: overlayElevation,
        insetPadding: const EdgeInsets.all(GpSpace.md),
        shape: RoundedRectangleBorder(
          borderRadius: GpRadius.rMd,
          side: overlayBorder,
        ),
      ),

      bannerTheme: MaterialBannerThemeData(
        backgroundColor: elevatedPanel,
        contentTextStyle: textTheme.bodyMedium,
        dividerColor: semantics.hairline,
      ),

      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: semantics.hairline,
        circularTrackColor: semantics.hairline,
        stopIndicatorColor: scheme.primary,
      ),

      sliderTheme: SliderThemeData(
        activeTrackColor: scheme.primary,
        thumbColor: scheme.primary,
        inactiveTrackColor: semantics.hairlineStrong,
        overlayColor: scheme.primary.withValues(alpha: 0.16),
        valueIndicatorColor: elevatedPanel,
        valueIndicatorTextStyle: textTheme.labelLarge,
        trackHeight: 5,
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : semantics.offline,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary.withValues(alpha: 0.38)
              : elevatedPanel,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? Colors.transparent
              : semantics.hairlineStrong,
        ),
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : Colors.transparent,
        ),
        checkColor: WidgetStatePropertyAll(scheme.onPrimary),
        side: BorderSide(color: semantics.hairlineStrong, width: 1.6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),

      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? scheme.primary
              : semantics.offline,
        ),
      ),

      chipTheme: ChipThemeData(
        backgroundColor: elevatedPanel,
        selectedColor: scheme.primary.withValues(alpha: isDark ? 0.22 : 0.14),
        disabledColor: elevatedPanel,
        deleteIconColor: mutedText,
        labelStyle: textTheme.labelLarge,
        secondaryLabelStyle: textTheme.labelLarge,
        padding: const EdgeInsets.symmetric(
          horizontal: GpSpace.sm,
          vertical: GpSpace.xs,
        ),
        labelPadding: const EdgeInsets.symmetric(horizontal: GpSpace.xs),
        side: BorderSide(color: semantics.hairlineStrong),
        shape: RoundedRectangleBorder(borderRadius: GpRadius.rPill),
        elevation: 0,
        pressElevation: 0,
        showCheckmark: true,
        checkmarkColor: scheme.primary,
      ),

      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.onPrimary
                : titleColor,
          ),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? scheme.primary
                : Colors.transparent,
          ),
          side: WidgetStatePropertyAll(
            BorderSide(color: semantics.hairlineStrong),
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: GpRadius.rMd),
          ),
        ),
      ),

      popupMenuTheme: PopupMenuThemeData(
        color: overlaySurface,
        surfaceTintColor: Colors.transparent,
        shadowColor: overlayShadow,
        elevation: overlayElevation,
        shape: menuShape,
        textStyle: textTheme.bodyMedium?.copyWith(color: titleColor),
      ),

      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(overlaySurface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          shadowColor: WidgetStatePropertyAll(overlayShadow),
          elevation: WidgetStatePropertyAll(overlayElevation),
          shape: WidgetStatePropertyAll(menuShape),
        ),
      ),

      menuButtonTheme: MenuButtonThemeData(
        style: ButtonStyle(
          textStyle: WidgetStatePropertyAll(textTheme.bodyMedium),
        ),
      ),

      dropdownMenuTheme: DropdownMenuThemeData(
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(overlaySurface),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          shadowColor: WidgetStatePropertyAll(overlayShadow),
          elevation: WidgetStatePropertyAll(overlayElevation),
          shape: WidgetStatePropertyAll(menuShape),
        ),
        textStyle: textTheme.bodyMedium,
      ),

      expansionTileTheme: ExpansionTileThemeData(
        backgroundColor: Colors.transparent,
        collapsedBackgroundColor: Colors.transparent,
        textColor: titleColor,
        collapsedTextColor: titleColor,
        iconColor: scheme.primary,
        collapsedIconColor: mutedText,
        shape: RoundedRectangleBorder(borderRadius: GpRadius.rMd),
        collapsedShape: RoundedRectangleBorder(borderRadius: GpRadius.rMd),
      ),

      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: overlaySurface,
          borderRadius: GpRadius.rSm,
          border: Border.all(
            color: isDark ? semantics.hairlineStrong : semantics.hairline,
          ),
        ),
        textStyle: textTheme.bodySmall?.copyWith(
          color: titleColor,
          fontWeight: FontWeight.w600,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: GpSpace.sm,
          vertical: GpSpace.xs,
        ),
        waitDuration: const Duration(milliseconds: 500),
        showDuration: const Duration(seconds: 4),
        preferBelow: false,
      ),

      badgeTheme: BadgeThemeData(
        backgroundColor: scheme.error,
        textColor: scheme.onError,
        smallSize: 10,
        largeSize: 18,
        padding: const EdgeInsets.symmetric(horizontal: 5),
        textStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          height: 1.1,
        ),
      ),

      textSelectionTheme: TextSelectionThemeData(
        cursorColor: scheme.primary,
        selectionColor: scheme.primary.withValues(alpha: 0.28),
        selectionHandleColor: scheme.primary,
      ),

      scrollbarTheme: ScrollbarThemeData(
        thumbColor: WidgetStatePropertyAll(
          scheme.primary.withValues(alpha: 0.42),
        ),
        trackColor: WidgetStatePropertyAll(
          semantics.hairline.withValues(alpha: 0.6),
        ),
        radius: const Radius.circular(GpRadius.pill),
        thickness: const WidgetStatePropertyAll(6),
        interactive: true,
      ),
    );
  }
}
