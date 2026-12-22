import 'package:material_ui/material_ui.dart';

/// الألوان الدلالية لـ GamePlanet.
///
/// **لماذا هذا الملف موجود؟**
/// كان الكود يستخدم `Colors.green` و`Colors.orange` و`Colors.amber.shade800`
/// مباشرة في عشرات المواضع. هذه الألوان مأخوذة من لوحة Material الافتراضية
/// ولا علاقة لها بخلفية التطبيق، فبعضها يسقط في اختبار التباين:
///
/// - `Colors.green` (‎#4CAF50) على أبيض = ‎2.8:1 → يفشل معيار WCAG AA.
/// - `Colors.orange` (‎#FF9800) على أبيض = ‎2.2:1 → يفشل بوضوح.
/// - `Colors.amber.shade800` (‎#FF8F00) على أبيض = ‎2.29:1 → يفشل.
///
/// لاعبانا الأعمى أو ضعيف البصر لا يقرأ هذه النصوص أصلاً. هنا نعرّف كل لون
/// دلالي **ثلاث مرات** — داكن وفاتح وتباين عالٍ — بقيم مقيسة لا مُقدّرة:
/// ‎4.5:1‎ للنص في الوضعين الأولين، و‎7:1‎ (معيار AAA) في الثالث. نصل إليها
/// من أي شاشة عبر `context.gp`.
///
/// **تصحيح لرقمين كانا مكتوبين خطأً:** كان هنا «‎2.9:1‎» لـ`amber.shade800`
/// و«‎1.9:1‎» لنص أبيض على الذهبي، والصحيح ‎2.29:1‎ و‎1.60:1‎. الرقم الخاطئ
/// في تعليق ليس خطأً تجميلياً: هو ما يجعل مراجعاً مستقبلياً يبني على
/// أساس منحرف. الأرقام الحالية محروسة
/// بـ`test/visual_accessibility_contract_test.dart` الذي يمرّ على اللوحات الثلاث تلقائياً.
@immutable
class GamePlanetSemantics extends ThemeExtension<GamePlanetSemantics> {
  const GamePlanetSemantics({
    required this.success,
    required this.onSuccess,
    required this.successSurface,
    required this.warning,
    required this.onWarning,
    required this.warningSurface,
    required this.info,
    required this.onInfo,
    required this.infoSurface,
    required this.online,
    required this.offline,
    required this.away,
    required this.live,
    required this.spectator,
    required this.muted,
    required this.hairline,
    required this.hairlineStrong,
    required this.mutedText,
    required this.shadow,
    required this.heroGradient,
    required this.panelGradient,
    required this.accentGradient,
    required this.glowPrimary,
    required this.glowSecondary,
    this.isHighContrast = false,
  });

  /// نجاح: اتصال سليم، عملية تمّت، لاعب متصل.
  final Color success;
  final Color onSuccess;
  final Color successSurface;

  /// تحذير: صيانة، انتظار، شيء يحتاج انتباه اللاعب.
  final Color warning;
  final Color onWarning;
  final Color warningSurface;

  /// معلومة: زمن الاستجابة، تلميحات محايدة.
  final Color info;
  final Color onInfo;
  final Color infoSurface;

  /// حضور اللاعبين.
  final Color online;
  final Color offline;
  final Color away;

  /// مباراة جارية الآن.
  final Color live;

  /// وضع المتفرج.
  final Color spectator;

  /// ميكروفون مكتوم.
  final Color muted;

  /// خط فاصل رقيق (حدود البطاقات).
  final Color hairline;

  /// حدود أوضح للعناصر التي تحتاج تعريفاً في الوضع الفاتح.
  final Color hairlineStrong;

  /// نص ثانوي.
  final Color mutedText;

  /// لون الظل (ملوّن قليلاً، لا أسود صافٍ).
  final Color shadow;

  /// تدرّج ترويسة الشاشات الرئيسية.
  final List<Color> heroGradient;

  /// تدرّج أسطح البطاقات (أعلى أفتح قليلاً من الأسفل).
  final List<Color> panelGradient;

  /// تدرّج الأزرار والعناصر الأساسية.
  final List<Color> accentGradient;

  /// لون التوهّج خلف العناصر الأساسية.
  final Color glowPrimary;
  final Color glowSecondary;

  /// هل هذه لوحة التباين العالي؟
  ///
  /// **لماذا نحتاج علماً لا لوناً؟** لأن وضع التباين العالي **داكن** في
  /// `Brightness` (صفحة سوداء ونص فاتح). فلو سألت `GpDepth` عن السطوع وحده
  /// لما استطاعت تمييزه عن الوضع الداكن السينمائي، ولورث توهّجاته وظلاله
  /// الناعمة وخطّه العلوي الرفيع — وكلها **زخرفة** تخالف غرض هذا الوضع:
  /// الفصل الأقصى. هذا العلم هو السؤال الوحيد الموثوق: «هل نحن في وضع
  /// التباين العالي؟».
  ///
  /// الافتراضي `false` مقصود: كل لوحة لا تعلن نفسها صراحةً تبقى على
  /// سلوكها القديم حرفياً، فلا تتغيّر اللوحتان الموجودتان بأي شكل.
  ///
  /// **اسمه `isHighContrast` لا `highContrast`** لأن Dart يمنع أن يحمل
  /// الصنف عضواً ساكناً وعضواً نسقياً بالاسم نفسه، و`GamePlanetSemantics.highContrast`
  /// محجوز للوحة (تماثلاً مع `.dark` و`.light`).
  final bool isHighContrast;

  /// نسخة الوضع الداكن.
  static const GamePlanetSemantics dark = GamePlanetSemantics(
    success: Color(0xFF5FE3A1),
    onSuccess: Color(0xFF04291A),
    successSurface: Color(0xFF10352A),
    warning: Color(0xFFFFC773),
    onWarning: Color(0xFF3A2400),
    warningSurface: Color(0xFF3A2C12),
    info: Color(0xFF93C5FD),
    onInfo: Color(0xFF08243F),
    infoSurface: Color(0xFF15293F),
    online: Color(0xFF5FE3A1),
    offline: Color(0xFF8A97AD),
    away: Color(0xFFFFC773),
    live: Color(0xFF53DDBC),
    spectator: Color(0xFF93C5FD),
    muted: Color(0xFFFF7C84),
    hairline: Color(0xFF2C3E5C),
    hairlineStrong: Color(0xFF3F567A),
    mutedText: Color(0xFFB7C3D7),
    shadow: Color(0xFF01040C),
    heroGradient: <Color>[Color(0xFF14213A), Color(0xFF0C1526)],
    panelGradient: <Color>[Color(0xFF16233C), Color(0xFF101A2D)],
    accentGradient: <Color>[Color(0xFFF6C65D), Color(0xFFE0A73C)],
    glowPrimary: Color(0xFFF6C65D),
    glowSecondary: Color(0xFF53DDBC),
  );

  /// نسخة الوضع الفاتح.
  ///
  /// كل لون نص هنا مُختار ليحقق ‎4.5:1‎ على الأقل فوق `panel` الأبيض.
  static const GamePlanetSemantics light = GamePlanetSemantics(
    success: Color(0xFF0F7A4A),
    onSuccess: Colors.white,
    successSurface: Color(0xFFE2F5EA),
    warning: Color(0xFF8A5300),
    onWarning: Colors.white,
    warningSurface: Color(0xFFFDF0DA),
    info: Color(0xFF0B5FA5),
    onInfo: Colors.white,
    infoSurface: Color(0xFFE4EFFA),
    online: Color(0xFF0F7A4A),
    offline: Color(0xFF5B6675),
    away: Color(0xFF8A5300),
    live: Color(0xFF00695C),
    spectator: Color(0xFF0B5FA5),
    muted: Color(0xFFB32634),
    hairline: Color(0xFFDCE3EF),
    hairlineStrong: Color(0xFFC3CDDF),
    mutedText: Color(0xFF526178),
    shadow: Color(0xFF7C8AA5),
    heroGradient: <Color>[Color(0xFFEAF0FA), Color(0xFFF6F8FC)],
    panelGradient: <Color>[Color(0xFFFFFFFF), Color(0xFFF4F7FC)],
    accentGradient: <Color>[Color(0xFF8A5C00), Color(0xFF6E4A00)],
    glowPrimary: Color(0xFFB07C00),
    glowSecondary: Color(0xFF007C62),
  );

  /// نسخة التباين العالي — معيار WCAG AAA (‎7:1‎).
  ///
  /// **ليست «وضعاً داكناً أقوى».** الوضع الداكن السينمائي مبني على العمق
  /// بالإضاءة: سطوح متدرّجة، توهّجات ملوّنة، وخط ضوء رفيع. كل ذلك جميل
  /// وكلّه **فصلٌ ضعيف**. هنا نُلغي الزخرفة كلها ونستبدلها بفصل صارم:
  ///
  /// - **أسود صافٍ** ‎#000000‎ صفحةً ولوحةً وسطحاً. لا فرق سطوع بين
  ///   الأسطح إطلاقاً، فلا يمكن الاعتماد على فرق لوني وهمي للفصل.
  /// - **الفصل من الحدود وحدها**: `hairline` عند ‎8.21:1‎ و`hairlineStrong`
  ///   عند ‎17.86:1‎ على الأسود، وبسماكة ضعف الوضع العادي.
  /// - **التوهّجات والظلال = شفافة**، والتدريجات **مسطّحة**: التدرّج فرقٌ
  ///   لوني بسيط، وأي فرق بسيط هو تباين منخفض بحكم التعريف.
  ///
  /// كل لون نص هنا مقيس على الأسود الصافي، وأضعفها `muted` عند ‎9.56:1‎ —
  /// أي أن أضعف عنصر في هذا الوضع يتجاوز شرط AAA (‎7:1‎) بهامش مريح، ولم
  /// نستخدم ‎7:1‎ كحد أدنى نتسلّق إليه بل كأرضية نبعد عنها.
  ///
  /// **لماذا داكنة لا فاتحة؟** لأنها النظير الطبيعي لمن يختار الوضع الداكن
  /// أصلاً ويريد فصلاً أكبر. ولأن الأسود الصافي هو العرض المرجعي للتباين
  /// العالي في أنظمة التشغيل. الثمن المعروف: بعض ضعاف البصر يرتاحون أكثر
  /// لأسود على أبيض، وهؤلاء تخدمهم اللوحة الفاتحة التي تتجاوز ‎4.5:1‎.
  static const GamePlanetSemantics highContrast = GamePlanetSemantics(
    isHighContrast: true,
    success: Color(0xFF5FE3A1), // 12.99:1
    onSuccess: Colors.black, // 12.99:1 على success
    successSurface: Colors.black,
    warning: Color(0xFFFFC773), // 13.67:1
    onWarning: Colors.black, // 13.67:1 على warning
    warningSurface: Colors.black,
    info: Color(0xFF93C5FD), // 11.65:1
    onInfo: Colors.black, // 11.65:1 على info
    infoSurface: Colors.black,
    online: Color(0xFF5FE3A1), // 12.99:1
    offline: Color(0xFFC2CBD9), // 12.84:1 — أفتح من نظيره الداكن
    away: Color(0xFFFFC773), // 13.67:1
    live: Color(0xFF53DDBC), // 12.44:1
    spectator: Color(0xFF93C5FD), // 11.65:1
    muted: Color(0xFFFF8E95), // 9.56:1 — أضعف لون نص في هذا الوضع
    hairline: Color(0xFF93A3BC), // 8.21:1 — يفصل بلا اعتماد على السطوع
    hairlineStrong: Color(0xFFE8EDF5), // 17.86:1
    mutedText: Color(0xFFD9E0EC), // 15.82:1
    shadow: Colors.black,
    heroGradient: <Color>[Colors.black, Colors.black], // مسطّح عن قصد
    panelGradient: <Color>[Colors.black, Colors.black], // مسطّح عن قصد
    accentGradient: <Color>[Color(0xFFF6C65D), Color(0xFFF6C65D)],
    glowPrimary: Colors.transparent, // الزخرفة تُلغى: لا توهّج
    glowSecondary: Colors.transparent,
  );

  static GamePlanetSemantics of(Brightness brightness) =>
      brightness == Brightness.dark ? dark : light;

  @override
  GamePlanetSemantics copyWith({
    Color? success,
    Color? onSuccess,
    Color? successSurface,
    Color? warning,
    Color? onWarning,
    Color? warningSurface,
    Color? info,
    Color? onInfo,
    Color? infoSurface,
    Color? online,
    Color? offline,
    Color? away,
    Color? live,
    Color? spectator,
    Color? muted,
    Color? hairline,
    Color? hairlineStrong,
    Color? mutedText,
    Color? shadow,
    List<Color>? heroGradient,
    List<Color>? panelGradient,
    List<Color>? accentGradient,
    Color? glowPrimary,
    Color? glowSecondary,
    bool? isHighContrast,
  }) {
    return GamePlanetSemantics(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successSurface: successSurface ?? this.successSurface,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningSurface: warningSurface ?? this.warningSurface,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      infoSurface: infoSurface ?? this.infoSurface,
      online: online ?? this.online,
      offline: offline ?? this.offline,
      away: away ?? this.away,
      live: live ?? this.live,
      spectator: spectator ?? this.spectator,
      muted: muted ?? this.muted,
      hairline: hairline ?? this.hairline,
      hairlineStrong: hairlineStrong ?? this.hairlineStrong,
      mutedText: mutedText ?? this.mutedText,
      shadow: shadow ?? this.shadow,
      heroGradient: heroGradient ?? this.heroGradient,
      panelGradient: panelGradient ?? this.panelGradient,
      accentGradient: accentGradient ?? this.accentGradient,
      glowPrimary: glowPrimary ?? this.glowPrimary,
      glowSecondary: glowSecondary ?? this.glowSecondary,
      isHighContrast: isHighContrast ?? this.isHighContrast,
    );
  }

  @override
  GamePlanetSemantics lerp(
    covariant ThemeExtension<GamePlanetSemantics>? other,
    double t,
  ) {
    if (other is! GamePlanetSemantics) return this;
    return GamePlanetSemantics(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successSurface: Color.lerp(successSurface, other.successSurface, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningSurface: Color.lerp(warningSurface, other.warningSurface, t)!,
      info: Color.lerp(info, other.info, t)!,
      onInfo: Color.lerp(onInfo, other.onInfo, t)!,
      infoSurface: Color.lerp(infoSurface, other.infoSurface, t)!,
      online: Color.lerp(online, other.online, t)!,
      offline: Color.lerp(offline, other.offline, t)!,
      away: Color.lerp(away, other.away, t)!,
      live: Color.lerp(live, other.live, t)!,
      spectator: Color.lerp(spectator, other.spectator, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      hairlineStrong: Color.lerp(hairlineStrong, other.hairlineStrong, t)!,
      mutedText: Color.lerp(mutedText, other.mutedText, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
      heroGradient: _lerpColors(heroGradient, other.heroGradient, t),
      panelGradient: _lerpColors(panelGradient, other.panelGradient, t),
      accentGradient: _lerpColors(accentGradient, other.accentGradient, t),
      glowPrimary: Color.lerp(glowPrimary, other.glowPrimary, t)!,
      glowSecondary: Color.lerp(glowSecondary, other.glowSecondary, t)!,
      // العلم لا يُلَاف: يُنتقل إليه في منتصف الانتقال. لو تركناه على
      // الافتراضي `false` لَما ظهرت حدود التباين العالي وسميكةً إلا بعد
      // انتهاء الحركة، فيرى المستخدم لحظةً بحالة مختلطة.
      isHighContrast: t < 0.5 ? isHighContrast : other.isHighContrast,
    );
  }

  static List<Color> _lerpColors(List<Color> a, List<Color> b, double t) {
    if (a.length != b.length) return t < 0.5 ? a : b;
    return <Color>[
      for (var i = 0; i < a.length; i++) Color.lerp(a[i], b[i], t)!,
    ];
  }
}

/// وصول مختصر من أي شاشة: `context.gp` للألوان الدلالية.
extension GamePlanetThemeAccess on BuildContext {
  /// الألوان الدلالية للوضع الحالي.
  GamePlanetSemantics get gp =>
      Theme.of(this).extension<GamePlanetSemantics>() ??
      GamePlanetSemantics.of(Theme.of(this).brightness);

  ColorScheme get gpScheme => Theme.of(this).colorScheme;

  TextTheme get gpText => Theme.of(this).textTheme;

  /// هل الوضع الحالي داكن؟
  bool get gpIsDark => Theme.of(this).brightness == Brightness.dark;
}
