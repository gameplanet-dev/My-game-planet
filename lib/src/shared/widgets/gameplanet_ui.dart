/// مكتبة الأسطح والأجزاء البصرية المشتركة في GamePlanet.
///
/// **القاعدة الحاكمة لهذا الملف:** كل ما هو زخرفي (تدرّجات، توهّج، أيقونة
/// تكرّر نصاً موجوداً) يجب أن يُغلَّف بـ[ExcludeSemantics]، وكل عنصر قابل
/// للنقر يجب أن يحمل [Semantics] واحداً واضحاً بـ`button` و`label`.
/// بهذه الطريقة تزداد جمالية الشاشة بينما يبقى ما يسمعه قارئ الشاشة كما هو
/// بالضبط — لا عنصر جديد، ولا تكرار، ولا ترتيب مختلف.
library;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/gameplanet_depth.dart';
import '../../core/theme/gameplanet_semantics.dart';
import '../../core/theme/gameplanet_tokens.dart';

/// سطح مزخرف أساسي: تدرّج + حدود رقيقة + عمق واعٍ بالوضع.
///
/// لا يحمل أي دلالة بنفسه؛ هو خلفية فقط.
///
/// **العمق يختلف بين الوضعين:** في الفاتح يأتي من ظل متعدد الطبقات، وفي
/// الداكن من سطوع السطح مع خط ضوء رفيع على حافته العليا. التفاصيل في
/// [GpDepth].
class GpSurface extends StatelessWidget {
  const GpSurface({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius,
    this.gradient,
    this.borderColor,
    this.shadows,
    this.glowColor,
    this.width,
    this.emphasizedBorder = false,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final BorderRadius? borderRadius;
  final Gradient? gradient;
  final Color? borderColor;
  final List<BoxShadow>? shadows;

  /// توهّج ملوّن ناعم يُرسم خلف السطح (زخرفي بالكامل).
  final Color? glowColor;
  final double? width;

  /// حدود أقوى قليلاً — تمييز بصري بلا أي أثر دلالي.
  final bool emphasizedBorder;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? GpRadius.rLg;
    final decoration = BoxDecoration(
      gradient: gradient ?? GpDepth.panelGradient(context),
      borderRadius: radius,
      border: borderColor != null
          ? Border.all(color: borderColor!)
          : GpDepth.border(context, emphasized: emphasizedBorder),
      boxShadow: shadows ??
          [
            ...GpDepth.card(context),
            // في الوضع الداكن: خط ضوء رفيع على الحافة العليا هو ما يجعل
            // السطح يبدو مرتفعاً، لأن الظل وحده لا يُرى على خلفية داكنة.
            ...GpDepth.topHighlightShadow(context),
          ],
    );
    final content = DecoratedBox(
      decoration: decoration,
      child: Padding(
        padding: padding ?? GpSpace.card,
        child: child,
      ),
    );
    final glow = glowColor;
    if (glow == null) {
      return Container(width: width, margin: margin, child: content);
    }
    return Container(
      width: width,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: GpDepth.accent(context, glow, blur: 34, opacity: 0.22),
      ),
      child: content,
    );
  }
}

/// بطاقة GamePlanet القياسية.
class GpCard extends StatelessWidget {
  const GpCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.glowColor,
    this.borderRadius,
    this.highlighted = false,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final Color? glowColor;
  final BorderRadius? borderRadius;

  /// تمييز بصري إضافي (حدود أقوى) دون تغيير أي دلالة.
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return GpSurface(
      padding: padding,
      margin: margin,
      glowColor: glowColor,
      borderRadius: borderRadius,
      emphasizedBorder: highlighted,
      child: child,
    );
  }
}

/// بلاطة إجراء كبيرة قابلة للنقر — العنصر الأساسي في الشاشة الرئيسية.
///
/// تُعلن عن نفسها لعنصر واحد فقط: [Semantics] يحمل الزر والاسم والتلميح،
/// ثم يُستثنى المحتوى البصري كاملاً فلا يُقرأ النص مرتين.
class GpActionTile extends StatelessWidget {
  const GpActionTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onPressed,
    this.subtitle,
    this.semanticLabel,
    this.semanticHint,
    this.accent,
    this.trailing,
    this.enabled = true,
    this.leading,
  });

  final IconData icon;
  final String title;
  final VoidCallback? onPressed;
  final String? subtitle;
  final String? semanticLabel;
  final String? semanticHint;
  final Color? accent;
  final Widget? trailing;
  final bool enabled;

  /// محتوى بديل مكان الأيقونة (مثل شعار أو رقم).
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final gp = context.gp;
    final theme = Theme.of(context);
    final tint = accent ?? theme.colorScheme.primary;
    final interactive = enabled && onPressed != null;

    final visual = GpCard(
      padding: EdgeInsets.zero,
      glowColor: interactive ? tint : null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: interactive ? onPressed : null,
          borderRadius: GpRadius.rLg,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: GpSpace.md,
              vertical: GpSpace.md,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        tint.withValues(alpha: 0.26),
                        tint.withValues(alpha: 0.10),
                      ],
                    ),
                    borderRadius: GpRadius.rMd,
                    border: Border.all(color: tint.withValues(alpha: 0.34)),
                  ),
                  child:
                      leading ??
                      Icon(
                        icon,
                        size: 28,
                        color: interactive ? tint : gp.offline,
                      ),
                ),
                const SizedBox(width: GpSpace.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: interactive
                              ? theme.colorScheme.onSurface
                              : gp.mutedText,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 3),
                        Text(
                          subtitle!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: GpSpace.xs),
                if (trailing != null)
                  trailing!
                else
                  Icon(
                    Directionality.of(context) == TextDirection.rtl
                        ? Icons.chevron_left_rounded
                        : Icons.chevron_right_rounded,
                    color: interactive ? tint : gp.offline,
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    return Semantics(
      button: true,
      enabled: interactive,
      label: semanticLabel ?? title,
      hint: semanticHint,
      onTap: interactive ? onPressed : null,
      child: ExcludeSemantics(child: visual),
    );
  }
}

/// ترويسة قسم داخل الشاشة.
class GpSectionHeader extends StatelessWidget {
  const GpSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.trailing,
    this.accent,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Widget? trailing;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tint = accent ?? theme.colorScheme.primary;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(0, GpSpace.lg, 0, GpSpace.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ExcludeSemantics(
            child: Container(
              width: 4,
              height: 22,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [tint, tint.withValues(alpha: 0.25)],
                ),
                borderRadius: GpRadius.rXs,
              ),
            ),
          ),
          const SizedBox(width: GpSpace.sm),
          if (icon != null) ...[
            ExcludeSemantics(
              child: Icon(icon, size: 20, color: tint),
            ),
            const SizedBox(width: GpSpace.xs),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ],
            ),
          ),
          // الشارة تُقاس في مساحة متبقية لا في مساحة حرة، فلا تنفجر عند
          // ترجمة أطول مما توقّعه المصمّم.
          if (trailing != null) Flexible(child: trailing!),
        ],
      ),
    );
  }
}

/// ترويسة بارزة أعلى الشاشة (اسم اللاعب، حالة الاتصال، الغرفة).
class GpHeroHeader extends StatelessWidget {
  const GpHeroHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.accent,
    this.onTap,
    this.semanticLabel,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final Color? accent;

  /// عند تمريره تصبح الترويسة قابلة للنقر كعنصر واحد.
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final gp = context.gp;
    final theme = Theme.of(context);
    final tint = accent ?? theme.colorScheme.primary;
    final isDark = context.gpIsDark;

    final visual = Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: isDark
              ? [
                  tint.withValues(alpha: 0.22),
                  gp.heroGradient.last,
                ]
              : [
                  tint.withValues(alpha: 0.14),
                  gp.heroGradient.last,
                ],
        ),
        borderRadius: GpRadius.rXl,
        border: Border.all(color: tint.withValues(alpha: isDark ? 0.34 : 0.26)),
        boxShadow: GpDepth.card(context),
      ),
      child: Stack(
        children: [
          // وهج زخرفي في الزاوية — مستثنى من الدلالات.
          PositionedDirectional(
            top: -40,
            end: -30,
            child: ExcludeSemantics(
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      gp.glowSecondary.withValues(alpha: isDark ? 0.30 : 0.18),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(GpSpace.lg),
            child: Row(
              children: [
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: GpSpace.md),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.headlineSmall,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: gp.mutedText,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) Flexible(child: trailing!),
              ],
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return visual;
    return Semantics(
      button: true,
      label: semanticLabel ?? title,
      onTap: onTap,
      child: ExcludeSemantics(
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: GpRadius.rXl,
            child: visual,
          ),
        ),
      ),
    );
  }
}

/// شارة حالة صغيرة (متصل، مكتوم، بثّ مباشر...).
///
/// اللون وحده لا يحمل المعنى: تُرفق دائماً أيقونة ونص، لأن عمى الألوان
/// شائع بين ضعاف البصر.
class GpStatusPill extends StatelessWidget {
  const GpStatusPill({
    super.key,
    required this.label,
    this.icon,
    this.color,
    this.compact = false,
    this.semanticLabel,
    this.maxWidth = 180,
  });

  final String label;
  final IconData? icon;
  final Color? color;
  final bool compact;
  final String? semanticLabel;

  /// أقصى عرض للشارة قبل القصّ.
  ///
  /// **لماذا التقييد ضروري؟** الشارة بطبيعتها كلمة حالة قصيرة، لكن نصّها
  /// يأتي من الترجمة، والفرنسية أطول من العربية بنحو الثلث. بدون هذا
  /// التقييد يأخذ النص داخل `Row` عرضه الطبيعي كاملاً بلا حدّ فينفجر
  /// التخطيط. القصّ بصري فقط: قارئ الشاشة يسمع [semanticLabel] كاملاً.
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tint = color ?? theme.colorScheme.primary;
    return Semantics(
      label: semanticLabel ?? label,
      child: ExcludeSemantics(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: compact ? GpSpace.xs : GpSpace.sm,
              vertical: compact ? 3 : 6,
            ),
            decoration: BoxDecoration(
              color: tint.withValues(alpha: context.gpIsDark ? 0.22 : 0.14),
              borderRadius: GpRadius.rPill,
              border: Border.all(color: tint.withValues(alpha: 0.44)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: compact ? 13 : 15, color: tint),
                  SizedBox(width: compact ? 4 : 6),
                ],
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: tint,
                      fontSize: compact ? 11.5 : 12.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.3,
                      height: 1.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// حالة فارغة موحّدة (لا نتائج، لا رسائل، لا أصدقاء).
class GpEmptyState extends StatelessWidget {
  const GpEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final gp = context.gp;
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(GpSpace.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Container(
                width: 88,
                height: 88,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      theme.colorScheme.primary.withValues(alpha: 0.20),
                      theme.colorScheme.secondary.withValues(alpha: 0.12),
                    ],
                  ),
                  border: Border.all(color: gp.hairlineStrong),
                ),
                child: Icon(icon, size: 40, color: theme.colorScheme.primary),
              ),
            ),
            const SizedBox(height: GpSpace.md),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: GpSpace.xs),
              Text(
                message!,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: gp.mutedText,
                ),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: GpSpace.lg),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

/// مؤشر انتظار يحترم «تقليل الحركة».
///
/// عندما يطلب المستخدم تقليل الحركة، يُستبدل الدوران اللانهائي بقرص ساكن
/// مع نص واضح — لأن الدوران المتكرر مزعج ومربك لبعض المستخدمين.
class GpLoadingIndicator extends StatelessWidget {
  const GpLoadingIndicator({
    super.key,
    required this.label,
    this.compact = false,
  });

  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final reduce = GpMotion.reduceMotion(context);
    final theme = Theme.of(context);
    final indicator = reduce
        ? ExcludeSemantics(
            child: Container(
              width: compact ? 26 : 34,
              height: compact ? 26 : 34,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: theme.colorScheme.primary.withValues(alpha: 0.55),
                  width: 3,
                ),
              ),
            ),
          )
        : SizedBox(
            width: compact ? 26 : 34,
            height: compact ? 26 : 34,
            child: const CircularProgressIndicator(strokeWidth: 3),
          );

    return Semantics(
      liveRegion: true,
      label: label,
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            indicator,
            const SizedBox(height: GpSpace.md),
            Text(label, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

/// كتلة انتظار بسيطة داخل قائمة (هيكل عظمي نابض).
class GpSkeletonBlock extends StatelessWidget {
  const GpSkeletonBlock({
    super.key,
    this.height = 72,
    this.margin,
  });

  final double height;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final gp = context.gp;
    final reduce = GpMotion.reduceMotion(context);
    final box = Container(
      height: height,
      margin: margin ?? const EdgeInsets.symmetric(vertical: GpSpace.xs),
      decoration: BoxDecoration(
        color: gp.hairline.withValues(alpha: 0.55),
        borderRadius: GpRadius.rLg,
      ),
    );
    if (reduce) return ExcludeSemantics(child: box);
    return ExcludeSemantics(
      child: _GpPulse(child: box),
    );
  }
}

class _GpPulse extends StatefulWidget {
  const _GpPulse({required this.child});

  final Widget child;

  @override
  State<_GpPulse> createState() => _GpPulseState();
}

class _GpPulseState extends State<_GpPulse>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: GpMotion.breathe,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.55, end: 1).animate(
        CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
      ),
      child: widget.child,
    );
  }
}
