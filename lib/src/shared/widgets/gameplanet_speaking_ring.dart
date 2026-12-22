/// حلقة «يتحدث الآن» التي تتنفّس مع شدّة الصوت الحقيقية.
///
/// **ما الذي يميّزها؟** كل منصة صوتية — بما فيها أكبرها — تُظهر حالة ثنائية:
/// يتحدث / لا يتحدث. هذه الحلقة تُظهر **كم** يتحدث، لأن شدّة الصوت الحقيقية
/// تصل إلى هنا من Agora عبر `normalizeAudioLevel` بدل أن تُختصر إلى `bool`
/// وتُهمل. النتيجة أن الحلقة تتّسع وتتوهّج مع الكلام، وتخفت مع الهمس،
/// وتنطفئ مع الصمت — فيعرف المستخدم من يتحدث **ومن على وشك أن يتحدث**،
/// وهذا الأخير لا تعطيه أي حالة ثنائية.
///
/// **قاعدتان تحكمان هذا الملف:**
///
/// 1. **زخرفة صامتة ومحايدة دلالياً.** الحلقة لا تحمل معنى غير موجود في
///    مكان آخر: حالة «يتحدث» تُعلَن من نص البطاقة الأب (`… · يتحدث`) مرة
///    واحدة. لذلك لا تُضيف الحلقة أي وصف ولا أي عقدة دلالية — وما يسمعه
///    قارئ الشاشة يبقى كما هو بحرف واحد. وملاحظة مقصودة: الحلقة **لا
///    تُسقط** دلالة محتواها أيضاً؛ ودجة تغلاف تُخفي ما بداخلها بصمت هي
///    فخّ لمن يستعملها لاحقاً. من أراد إخفاء المحتوى فليفعلها صراحةً
///    بـ[ExcludeSemantics] في موضع الاستعمال.
///
///    ولا تُعلَن شدّة الصوت نفسها لقارئ الشاشة إطلاقاً: قيمة تتغيّر خمس
///    مرات في الثانية تُنتج سيلاً من الإعلانات يعمي المستخدم. المعادل
///    المسموع هو الحالة الثنائية «يتحدث / صامت» الموجودة أصلاً في نص
///    البطاقة.
///
/// 2. **الحركة اختيارية، والحالة ليست كذلك.** عند تفعيل «تقليل الحركة»
///    تتحوّل الحلقة إلى **حلقة ساكنة** بثبات واضح بدل أن تتبع الشدّة:
///    المعلومة تبقى، والحركة وحدها تُلغى. هذا هو الفرق بين احترام إعداد
///    المستخدم وبين إخفاء المعلومة عنه.
library;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/gameplanet_depth.dart';
import '../../core/theme/gameplanet_semantics.dart';
import '../../core/theme/gameplanet_tokens.dart';

/// حلقة متوهّجة حول عنصر، مدفوعة بشدّة الصوت.
class GpSpeakingRing extends StatelessWidget {
  const GpSpeakingRing({
    super.key,
    required this.child,
    required this.level,
    this.color,
    this.enabled = true,
    this.padding = 5,
    this.baseWidth = 2.5,
  });

  /// العنصر المحاط (صورة رمزية، دائرة أيقونة الميكروفون).
  final Widget child;

  /// شدّة الصوت ‎0.0–1.0‎. القيم خارج المدى تُقصّ.
  final double level;

  /// لون الحلقة. الافتراضي أخضر الحالة «متصل/يتحدث».
  final Color? color;

  /// عند `false` تُخفى الحلقة تماماً بلا تغيير في الأبعاد.
  final bool enabled;

  /// المسافة بين الحلقة والعنصر.
  final double padding;

  /// سماكة الحلقة عند الصمت — تبقى ثابتة حتى لا يقفز التخطيط.
  final double baseWidth;

  @override
  Widget build(BuildContext context) {
    final accent = color ?? context.gp.online;
    final target = enabled ? level.clamp(0.0, 1.0) : 0.0;
    final reduced = GpMotion.reduceMotion(context);

    return TweenAnimationBuilder<double>(
      // الواجهة تُكمل بين درجة الشدّة والأخرى بحركة ضمنية، لذلك لا نحتاج
      // إعادة بناء عند كل قراءة من Agora — التكميم في المتحكم يتولّى ذلك.
      tween: Tween<double>(begin: 0, end: target),
      duration: GpMotion.duration(context, GpMotion.fast),
      curve: GpMotion.curve(context, GpMotion.standard),
      builder: (context, animated, child) {
        // عند «تقليل الحركة» نتجاهل الشدّة المتغيّرة ونثبّت وهجاً واضحاً
        // ما دام المتحدث يتحدث: الحالة مرئية، والنبض مُلغى.
        final emphasis = reduced ? (target > 0 ? 0.6 : 0.0) : animated;
        final active = emphasis > 0;

        return DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            // دائرة كاملة بحدّ موحّد — لا خطر `Border` غير موحّد هنا.
            border: Border.all(
              color: accent.withValues(
                alpha: active ? 0.20 + emphasis * 0.62 : 0,
              ),
              width: baseWidth,
            ),
            boxShadow: active
                ? GpDepth.accent(
                    context,
                    accent,
                    blur: 10 + emphasis * 28,
                    opacity: 0.10 + emphasis * 0.44,
                  )
                : const [],
          ),
          child: Padding(padding: EdgeInsets.all(padding), child: child),
        );
      },
      child: child,
    );
  }
}
