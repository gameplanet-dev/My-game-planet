/// رموز التصميم الثابتة في GamePlanet.
///
/// الهدف: لا يختار أي ملف واجهة رقماً بصرياً من عنده. كل نصف قطر، ومسافة،
/// ومدة حركة، وظل، يأتي من هنا. هذا ما يجعل الواجهات تبدو عائلة واحدة
/// بدل أن تبدو مجموعة شاشات جُمعت معاً.
///
/// **قاعدة إمكانية الوصول:** كل تعديل بصري في التطبيق يجب أن يبقى محترماً
/// لهذه الرموز، لأن قارئ الشاشة يعتمد على ثبات بنية اللمس (أحجام الأهداف،
/// ترتيب التركيز) أكثر من اعتماده على الشكل.
library;

import 'package:material_ui/material_ui.dart';

/// أنصاف الأقطار المعتمدة.
abstract final class GpRadius {
  /// عناصر صغيرة داخلية: شارات، رقائق، رموز مصغّرة.
  static const double xs = 10;

  /// حقول إدخال ثانوية وأزرار أيقونية.
  static const double sm = 12;

  /// الحقول والأزرار القياسية.
  static const double md = 16;

  /// البطاقات والألواح.
  static const double lg = 20;

  /// الألواح البارزة والنوافذ.
  static const double xl = 26;

  /// الأوراق السفلية والهيرو.
  static const double xxl = 32;

  /// شكل كبسولة كامل.
  static const double pill = 999;

  static BorderRadius get rXs => BorderRadius.circular(xs);
  static BorderRadius get rSm => BorderRadius.circular(sm);
  static BorderRadius get rMd => BorderRadius.circular(md);
  static BorderRadius get rLg => BorderRadius.circular(lg);
  static BorderRadius get rXl => BorderRadius.circular(xl);
  static BorderRadius get rXxl => BorderRadius.circular(xxl);
  static BorderRadius get rPill => BorderRadius.circular(pill);

  static BorderRadius topXxl({double inset = 0}) => BorderRadius.only(
    topLeft: Radius.circular(xxl - inset),
    topRight: Radius.circular(xxl - inset),
  );
}

/// سلّم المسافات (شبكة 4 نقاط).
abstract final class GpSpace {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 28;
  static const double xxl = 40;

  /// الحشو القياسي لحواف الشاشات.
  static const EdgeInsets screen = EdgeInsets.all(lg);

  /// حشو الشاشات المزدحم (قوائم طويلة).
  static const EdgeInsets screenTight = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: sm,
  );

  static const EdgeInsets card = EdgeInsets.all(md);
  static const EdgeInsets cardWide = EdgeInsets.all(lg);
}

/// مدد ومنحنيات الحركة.
///
/// **قاعدة إمكانية الوصول:** أي حركة تمر عبر [GpMotion.duration] أو
/// [GpMotion.animate]، فتُلغى تلقائياً عندما يفعّل المستخدم «تقليل الحركة»
/// في نظام التشغيل. لا تستخدم مدة ثابتة في ودجة جديدة.
abstract final class GpMotion {
  static const Duration instant = Duration(milliseconds: 90);
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration base = Duration(milliseconds: 240);
  static const Duration slow = Duration(milliseconds: 380);
  static const Duration breathe = Duration(milliseconds: 1600);

  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;
  static const Curve emphasized = Curves.easeOutQuart;
  static const Curve standard = Curves.easeInOutCubic;

  /// هل طلب المستخدم تقليل الحركة على مستوى النظام؟
  ///
  /// يغطي راية Android «إزالة الرسوم المتحركة» و iOS «تقليل الحركة»
  /// ووضع التنقّل بمساعدة (VoiceOver/TalkBack) الذي يتعارض مع الحركات.
  static bool reduceMotion(BuildContext context) {
    final media = MediaQuery.maybeOf(context);
    if (media == null) return false;
    return media.disableAnimations || media.accessibleNavigation;
  }

  /// يعيد المدة كما هي، أو صفراً إن كان المستخدم يطلب تقليل الحركة.
  static Duration duration(BuildContext context, Duration value) =>
      reduceMotion(context) ? Duration.zero : value;

  /// يعيد المنحنى القياسي، أو [Curves.linear] عند تقليل الحركة.
  static Curve curve(BuildContext context, [Curve value = enter]) =>
      reduceMotion(context) ? Curves.linear : value;
}

/// الظلال المستخدمة لبناء العمق.
///
/// في الوضع الداكن لا يُستخدم الأسود الصافي، بل ظل ملوّن خفيف، لأن الظل
/// الأسود على خلفية داكنة يبدو كبقعة موحلة ويخفض التباين المُدرَك.
abstract final class GpShadow {
  static List<BoxShadow> soft(Color shadow) => [
    BoxShadow(
      color: shadow.withValues(alpha: 0.20),
      blurRadius: 18,
      offset: const Offset(0, 6),
    ),
  ];

  static List<BoxShadow> lifted(Color shadow) => [
    BoxShadow(
      color: shadow.withValues(alpha: 0.26),
      blurRadius: 30,
      offset: const Offset(0, 12),
    ),
    BoxShadow(
      color: shadow.withValues(alpha: 0.14),
      blurRadius: 10,
      offset: const Offset(0, 3),
    ),
  ];

  /// توهّج ملوّن حول عنصر أساسي (زر الميكروفون، الشعار).
  static List<BoxShadow> glow(
    Color color, {
    double blur = 26,
    double opacity = 0.34,
  }) => [
    BoxShadow(
      color: color.withValues(alpha: opacity),
      blurRadius: blur,
      spreadRadius: 1,
    ),
  ];
}
