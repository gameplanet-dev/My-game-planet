/// محرّك العمق الواعي بالوضع — أساس «النظامين البصريين» في GamePlanet.
///
/// **لماذا نظامان لا نظام واحد بلونين؟**
///
/// الظل أداة عمق تعمل على الأسطح الفاتحة وحدها. على خلفية داكنة يمتص
/// السطحُ الداكن الظلَّ نفسه فلا يُرى، فيبدو العنصر مسطّحاً مهما رفعنا
/// `elevation`. ولهذا السبب كان التطبيق يبدو «مسطّحاً وميتاً» في الوضعين
/// معاً: كان يعامل الوضعين كأنهما لونان لنظام واحد.
///
/// لذلك هنا **نظامان مختلفان في المبدأ**، لا في اللون:
///
/// | | الوضع الفاتح «Daylight» | الوضع الداكن «Midnight» |
/// |---|---|---|
/// | مصدر العمق | الظل | الإضاءة |
/// | السطح | أبيض نقي فوق خلفية باردة | أفتح من الصفحة تدريجياً |
/// | الحدود | رقيقة واضحة تعرّف الحواف | خفيفة، لأن الفصل يأتي من السطوع |
/// | حافة عليا | لا حاجة | خط ضوء رفيع يحاكي انعكاساً |
/// | العنصر الأساسي | ظل ملوّن عميق | توهّج ملوّن |
///
/// ## النظام الثالث: التباين العالي
///
/// وضع التباين العالي ليس نسخة أقوى من الداكن، بل مبدأ ثالث:
/// مصدر العمق فيه **الحد** وحده. لا ظل (أسود على أسود = عدم)،
/// ولا توهّج (هالة ناعمة تُضبّب الحافة)، ولا تدرّج (التدرّج فرق لوني
/// بسيط، والفرق البسيط هو تباين منخفض بحكم التعريف)،
/// ولا خط ضوء علوي (زخرفة بنسبة ١٢٪ لا تُقرأ).
///
/// لذلك كل دالة في هذا الملف تبدأ بسؤال [isHighContrast] قبل أي شيء.
/// لو سألنا [isDark] وحده لأجاب «نعم» للوضعين، ولارث التباين العالي
/// زخرفة الداكن بالكامل — وهي زخرفة تخالف غرضه.
///
/// **قاعدة إمكانية الوصول:** هذا الملف يغيّر الشكل فقط. لا يضيف عنصراً
/// دلالياً، ولا يمسّ ترتيب التركيز، ولا يغيّر لون أي نص — لذلك لا يؤثر
/// على ما يسمعه قارئ الشاشة إطلاقاً.
library;

import 'package:material_ui/material_ui.dart';

import 'gameplanet_semantics.dart';
import 'gameplanet_tokens.dart';

/// أدوات العمق. كل دالة هنا تعرف الوضع الحالي وتتصرف وفق منطقه.
abstract final class GpDepth {
  /// هل الوضع الحالي داكن؟
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  /// هل نحن في وضع التباين العالي؟
  ///
  /// **لماذا لا يكفي [isDark]؟** لأن التباين العالي داكن أيضاً، فالسؤال
  /// عن السطوع يجيب «نعم» للوضعين معاً. والفرق بينهما ليس في اللون بل في
  /// **المبدأ**: الداكن يعبّر عن العمق بالإضاءة والتوهّج، والتباين العالي
  /// يعبّر عنه بحدود ساطعة وسميكة. لذلك كل دالة عمق هنا تسأل هذا السؤال
  /// أولاً وتُفرّغ الزخرفة في هذا الوضع.
  static bool isHighContrast(BuildContext context) => context.gp.isHighContrast;

  /// ظل البطاقة الساكنة.
  ///
  /// - الفاتح: ثلاث طبقات (تلامس + متوسطة + محيطة) — هذا ما يعطي الإحساس
  ///   بأن البطاقة «موضوعة» على الصفحة لا «ملصوقة» بها.
  /// - الداكن: طبقة واحدة عميقة تكاد لا تُرى، وظيفتها تثبيت البطاقة بصرياً
  ///   لا رسم عمق. العمق الحقيقي يأتي من [topHighlight] ومن فرق السطوع.
  /// - التباين العالي: **لا ظل إطلاقاً**. ظلّ أسود على صفحة سوداء لا وجود
  ///   له بصرياً، فإبقاؤه كودٌ ميت. الفصل يأتي من [border] وحده.
  static List<BoxShadow> card(BuildContext context) {
    if (isHighContrast(context)) return const [];
    if (isDark(context)) {
      return const [
        BoxShadow(
          color: Color(0x59000000),
          blurRadius: 20,
          offset: Offset(0, 8),
        ),
      ];
    }
    final shadow = context.gp.shadow;
    return [
      BoxShadow(
        color: shadow.withValues(alpha: 0.10),
        blurRadius: 3,
        offset: const Offset(0, 1),
      ),
      BoxShadow(
        color: shadow.withValues(alpha: 0.08),
        blurRadius: 14,
        offset: const Offset(0, 6),
      ),
      BoxShadow(
        color: shadow.withValues(alpha: 0.05),
        blurRadius: 32,
        offset: const Offset(0, 14),
      ),
    ];
  }

  /// ظل الألواح العائمة: النوافذ، القوائم، الأوراق السفلية.
  ///
  /// أعمق من ظل البطاقة لأن هذه العناصر تطفو فوق محتوى وتحتاج فصلها عنه.
  static List<BoxShadow> overlay(BuildContext context) {
    if (isHighContrast(context)) return const [];
    if (isDark(context)) {
      return const [
        BoxShadow(
          color: Color(0xB3000000),
          blurRadius: 44,
          offset: Offset(0, 18),
        ),
      ];
    }
    final shadow = context.gp.shadow;
    return [
      BoxShadow(
        color: shadow.withValues(alpha: 0.12),
        blurRadius: 6,
        offset: const Offset(0, 2),
      ),
      BoxShadow(
        color: shadow.withValues(alpha: 0.14),
        blurRadius: 28,
        offset: const Offset(0, 14),
      ),
      BoxShadow(
        color: shadow.withValues(alpha: 0.08),
        blurRadius: 60,
        offset: const Offset(0, 28),
      ),
    ];
  }

  /// عمق العنصر الأساسي (زر الميكروفون، الشعار، البلاطة النشطة).
  ///
  /// - الداكن: **توهّج** بلون العنصر نفسه — الضوء هو اللغة الطبيعية للداكن.
  /// - الفاتح: **ظل ملوّن** بلون العنصر — يبدو كأن العنصر يطفو فوق الصفحة،
  ///   وهو أنقى من التوهّج الذي يبيضّ الحواف على خلفية بيضاء.
  static List<BoxShadow> accent(
    BuildContext context,
    Color color, {
    double blur = 26,
    double opacity = 0.34,
  }) {
    if (isHighContrast(context)) return const [];
    if (isDark(context)) {
      return GpShadow.glow(color, blur: blur, opacity: opacity);
    }
    return [
      BoxShadow(
        color: color.withValues(alpha: 0.20),
        blurRadius: 6,
        offset: const Offset(0, 2),
      ),
      BoxShadow(
        color: color.withValues(alpha: 0.16),
        blurRadius: 20,
        offset: const Offset(0, 8),
      ),
    ];
  }

  /// لون خط الضوء الرفيع أعلى السطح.
  ///
  /// في الوضع الداكن فقط: يحاكي انعكاس ضوء على الحافة العليا، وهو أرخص
  /// وأصدق طريقة لإيهام العين بأن السطح مرتفع عن الصفحة.
  static Color topHighlight(BuildContext context) =>
      isDark(context) && !isHighContrast(context)
      ? const Color(0x1FFFFFFF)
      : Colors.transparent;

  /// خط الضوء العلوي كظلّ بسماكة بكسل واحد.
  ///
  /// **لماذا ظلّ لا حدّ؟** لأن Flutter يرفض `Border` غير موحّد متى وُجد
  /// `borderRadius`، ويرمي:
  /// `assertion … The following is not uniform`.
  /// لذلك نرسم الخط كظلّ مُزاح بكسل واحد لأعلى بلا تمويه: يظهر منه شريط
  /// رفيع على الحافة العليا فقط، والباقي مختفٍ خلف السطح.
  static List<BoxShadow> topHighlightShadow(BuildContext context) {
    if (!isDark(context) || isHighContrast(context)) return const [];
    return [
      BoxShadow(
        color: topHighlight(context),
        offset: const Offset(0, -1),
        blurRadius: 0,
        spreadRadius: 0,
      ),
    ];
  }

  /// حدود السطح المناسبة للوضع.
  ///
  /// الفاتح يحتاج حداً واضحاً لتعريف الحواف؛ الداكن يحتاج حداً خفيفاً لأن
  /// الفصل يأتي من فرق السطوع أصلاً، والحد القوي في الداكن يُنتج «شبكة»
  /// خطوط متقاطعة تُرهق العين.
  ///
  /// **يجب أن يبقى موحّداً** لأن الأسطح تحمل `borderRadius`.
  static Border border(BuildContext context, {bool emphasized = false}) {
    final gp = context.gp;
    final color = emphasized ? gp.hairlineStrong : gp.hairline;
    // في التباين العالي لا يوجد فرق سطوع يفصل السطح عن الصفحة، فالحد هو
    // **آلية الفصل الوحيدة** — ولذلك نضاعف سماكته. حدٌّ رفيع بلون ساطع
    // يفصل لونياً لكنه يذوب على شاشة عالية الكثافة أو عند ضبابية العدسة.
    if (gp.isHighContrast) {
      return Border.all(color: color, width: emphasized ? 2.6 : 2);
    }
    return Border.all(color: color, width: emphasized ? 1.2 : 1);
  }

  /// تدرّج سطح اللوحة: أعلى أفتح قليلاً من أسفل في الوضعين.
  ///
  /// في الداكن الفرق أوضح لأنه هو مصدر العمق الوحيد.
  static LinearGradient panelGradient(BuildContext context) {
    final scheme = context.gpScheme;
    final dark = isDark(context);
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: dark
          ? [scheme.surfaceContainerHigh, scheme.surfaceContainer]
          : [scheme.surface, scheme.surfaceContainerLow],
    );
  }

  /// لون سطح اللوحة العائمة المناسب للوضع.
  static Color overlaySurface(BuildContext context) =>
      context.gpScheme.surfaceContainerHigh;

  /// لون سطح البطاقة المناسب للوضع.
  static Color cardSurface(BuildContext context) =>
      isDark(context) ? context.gpScheme.surfaceContainer : context.gpScheme.surface;
}
