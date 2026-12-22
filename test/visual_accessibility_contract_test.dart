import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gameplanet/src/core/theme/gameplanet_depth.dart';
import 'package:gameplanet/src/core/theme/gameplanet_semantics.dart';
import 'package:gameplanet/src/core/theme/gameplanet_theme.dart';
import 'package:gameplanet/src/core/theme/gameplanet_tokens.dart';
import 'package:gameplanet/src/shared/widgets/gameplanet_ui.dart';

/// عقد إمكانية الوصول والتباين البصري في GamePlanet.
///
/// هذا الملف ليس اختباراً للشكل، بل حارس للقيود التي لا يجوز أن تنكسر أثناء
/// أي ترقية بصرية قادمة:
///
/// 1. كل لون دلالي يحقق تباين WCAG على السطح الذي يُرسم فوقه — ‎4.5:1‎
///    (معيار AA) في الوضعين الداكن والفاتح، و‎7:1‎ (معيار AAA) في وضع
///    التباين العالي.
/// 2. كل زوج (خلفية + لون نص) في نظام الألوان يحقق نفس المعيار — وهذا
///    بالتحديد ما كان مكسوراً في زر الميكروفون قبل الترقية (ذهب فاتح +
///    نص أبيض = ‎1.60:1‎).
/// 3. كل عنصر تفاعلي يظهر لقارئ الشاشة كزر **واحد** بلا تكرار للنص.
/// 4. مؤشرات الانتظار تحترم «تقليل الحركة».
/// 5. حلقات التركيز تبقى 3 بكسل، لأنها العلامة الوحيدة لمستخدمي لوحة المفاتيح.
/// 6. **كل مظهر جديد يدخل [_appearances] يصبح محروساً تلقائياً.** هذا هو
///    الدرس المكتسب: كان الاختبار يعدّد `dark` و`light` صراحةً، فلمّا أُضيف
///    وضع ثالث لم يره إطلاقاً. الاختبار الذي لا يشمل المظهر الجديد يعطي
///    ثقة زائفة، وهي أسوأ من عدم الاختبار.
void main() {
  /// النسبة النسبية للإضاءة وفق WCAG 2.1.
  double luminance(Color color) {
    double channel(double value) {
      final c = value / 255.0;
      return c <= 0.03928
          ? c / 12.92
          : math.pow((c + 0.055) / 1.055, 2.4).toDouble();
    }

    return 0.2126 * channel(color.r * 255) +
        0.7152 * channel(color.g * 255) +
        0.0722 * channel(color.b * 255);
  }

  double contrast(Color foreground, Color background) {
    final l1 = luminance(foreground);
    final l2 = luminance(background);
    final lighter = math.max(l1, l2);
    final darker = math.min(l1, l2);
    return (lighter + 0.05) / (darker + 0.05);
  }

  group('تباين الألوان الدلالية على سطح البطاقة', () {
    for (final appearance in _appearances) {
      final colors = <String, Color>{
        'success': appearance.semantics.success,
        'warning': appearance.semantics.warning,
        'info': appearance.semantics.info,
        'online': appearance.semantics.online,
        'offline': appearance.semantics.offline,
        'away': appearance.semantics.away,
        'muted': appearance.semantics.muted,
        'live': appearance.semantics.live,
        'spectator': appearance.semantics.spectator,
        'mutedText': appearance.semantics.mutedText,
      };

      for (final entry in colors.entries) {
        test(
          '${appearance.label}: ${entry.key} يحقق '
          '${appearance.target}:1 على الأقل',
          () {
            expect(
              contrast(entry.value, appearance.panelSurface),
              greaterThanOrEqualTo(appearance.target),
              reason:
                  'اللون ${entry.key} لا يُقرأ على سطح البطاقة في '
                  '${appearance.label}. هذا هو النوع من الأخطاء الذي يجعل '
                  'نصاً غير مرئي لمستخدم ضعيف البصر.',
            );
          },
        );
      }

      // متطلب الحد **يختلف بحسب المظهر**، والاختلاف مقصود لا سهو.
      //
      // - في **التباين العالي** كل الأسطح سوداء صافٍ، فالحد هو **آلية الفصل
      //   الوحيدة**، فيصبح «معلومة مرئية مطلوبة لتحديد المكوّن» ويخضع لمعيار
      //   WCAG 1.4.11 للعناصر غير النصية (‎3:1‎). نطلب ‎4.5:1‎ فنبقى فوق
      //   المعيار لا عليه، والمقيس فعلاً ‎8.21:1‎.
      //
      // - في **الداكن والفاتح** لا يفصل الحد شيئاً: الداكن يفصل بفرق سطوع
      //   السطح عن الصفحة، والفاتح يفصل بالظل. المقيس: حدّ الداكن ‎1.84:1‎
      //   وحدّ الفاتح ‎1.17:1‎. فرض ‎3:1‎ عليهما كان سيحيط كل بطاقة في
      //   التطبيق بإطار صارخ — تغيير بصري في 125 ملفاً مقابل متطلب لا ينطبق
      //   على عنصر زخرفي. لذلك نكتفي هنا بحارس أدنى: أن يبقى الحد **مرئياً**،
      //   فيُكشف من يجعله بلون الصفحة نفسه (‎1.0:1‎) فيختفي بصمت.
      if (appearance.semantics.isHighContrast) {
        test('${appearance.label}: الحد هو الفصل الوحيد فيحقق 4.5:1', () {
          for (final border in [
            appearance.semantics.hairline,
            appearance.semantics.hairlineStrong,
          ]) {
            expect(
              contrast(border, appearance.pageSurface),
              greaterThanOrEqualTo(4.5),
              reason: 'في ${appearance.label} لا شيء يفصل السطح عن الصفحة '
                  'غير هذا الحد، فسقوطه يعني سطحاً بلا حدود.',
            );
          }
        });
      } else {
        test('${appearance.label}: الحد زخرفي لكنه مرئي', () {
          expect(
            contrast(
              appearance.semantics.hairline,
              appearance.pageSurface,
            ),
            greaterThanOrEqualTo(1.1),
            reason: 'حدّ بلون الصفحة تماماً يختفي، فتظهر البطاقة بلا حافة.',
          );
        });
      }
    }
  });

  group('أزواج الخلفية ولون النص', () {
    // هذه هي الحالات التي كانت مكسورة فعلاً: أزرار وأشرطة ملوّنة كان
    // يُكتب عليها نص أبيض بغض النظر عن الوضع.
    for (final appearance in _appearances) {
      final scheme = appearance.theme.colorScheme;
      final semantics = appearance.semantics;

      final pairs = <String, (Color background, Color foreground)>{
        'أساسي': (scheme.primary, scheme.onPrimary),
        'ثانوي': (scheme.secondary, scheme.onSecondary),
        'خطأ': (scheme.error, scheme.onError),
        'سطح': (scheme.surface, scheme.onSurface),
        'نجاح': (semantics.success, semantics.onSuccess),
        'تحذير': (semantics.warning, semantics.onWarning),
        'معلومة': (semantics.info, semantics.onInfo),
      };

      for (final entry in pairs.entries) {
        test('${appearance.label}: ${entry.key} يحقق '
            '${appearance.target}:1', () {
          expect(
            contrast(entry.value.$2, entry.value.$1),
            greaterThanOrEqualTo(appearance.target),
            reason:
                'النص على الخلفية «${entry.key}» غير مقروء في '
                '${appearance.label}. استخدم اللون المرافق (onX) بدل كتابة '
                'أبيض أو أسود يدوياً.',
          );
        });
      }

      // الحاوية الملوّنة تحمل نصاً بلون الدلالة نفسها (شريط «الخدمات غير
      // متاحة» مثلاً)، فيجب أن يُقاس هذا الزوج أيضاً لا زوج `onX` وحده.
      test('${appearance.label}: لون الدلالة يُقرأ على حاويته', () {
        for (final pair in [
          (semantics.success, semantics.successSurface, 'نجاح'),
          (semantics.warning, semantics.warningSurface, 'تحذير'),
          (semantics.info, semantics.infoSurface, 'معلومة'),
        ]) {
          expect(
            contrast(pair.$1, pair.$2),
            greaterThanOrEqualTo(appearance.target),
            reason: 'نص ${pair.$3} لا يُقرأ على حاويته في ${appearance.label}.',
          );
        }
      });
    }
  });

  group('الثيم يسجّل الألوان الدلالية', () {
    for (final appearance in _appearances) {
      test('${appearance.label} يوفّر GamePlanetSemantics', () {
        expect(
          appearance.theme.extension<GamePlanetSemantics>(),
          isNotNull,
          reason:
              'بدون اللوحة يسقط `context.gp` إلى قيمة افتراضية، فيفقد '
              'المظهر ألوانه الدلالية بصمت.',
        );
      });
    }

    test('علم التباين العالي يفرّق الوضع الثالث عن الداكن', () {
      // الوضعان الداكن والتباين العالي **كلاهما** `Brightness.dark`، فالسطوع
      // لا يميّزهما. هذا الاختبار يحمي العلم الذي تعتمد عليه GpDepth.
      expect(GamePlanetSemantics.highContrast.isHighContrast, isTrue);
      expect(GamePlanetSemantics.dark.isHighContrast, isFalse);
      expect(GamePlanetSemantics.light.isHighContrast, isFalse);
    });

    test('علم التباين العالي يُنتقل إليه في منتصف الانتقال', () {
      // لو تُرك العلم على الافتراضي `false` داخل `lerp` لما ظهرت الحدود
      // السميكة إلا بعد انتهاء حركة تبديل المظهر.
      final mid = GamePlanetSemantics.dark.lerp(
        GamePlanetSemantics.highContrast,
        0.6,
      );
      expect(mid.isHighContrast, isTrue);
      final early = GamePlanetSemantics.dark.lerp(
        GamePlanetSemantics.highContrast,
        0.4,
      );
      expect(early.isHighContrast, isFalse);
    });

    test('حلقة التركيز تبقى 3 بكسل على الأزرار', () {
      for (final appearance in _appearances) {
        final filled = appearance.theme.filledButtonTheme.style!.side!.resolve({
          WidgetState.focused,
        });
        final outlined = appearance.theme.outlinedButtonTheme.style!.side!
            .resolve({WidgetState.focused});
        expect(filled?.width, 3, reason: appearance.label);
        expect(outlined?.width, 3, reason: appearance.label);
      }
    });

    test('حدود البطاقات تتضاعف في التباين العالي وحدها', () {
      double cardBorderWidth(ThemeData theme) {
        final shape = theme.cardTheme.shape! as RoundedRectangleBorder;
        return shape.side.width;
      }

      expect(cardBorderWidth(GamePlanetTheme.highContrast), 2.0);
      expect(cardBorderWidth(GamePlanetTheme.dark), 1.0);
      expect(cardBorderWidth(GamePlanetTheme.light), 1.0);
    });
  });

  group('التباين العالي يُفرّغ الزخرفة', () {
    Future<T> readDepth<T>(
      WidgetTester tester,
      ThemeData theme,
      T Function(BuildContext) read,
    ) async {
      late T captured;
      await tester.pumpWidget(
        MaterialApp(
          // `Theme` عادي لا `theme:` على MaterialApp.
          //
          // **لماذا؟** لأن MaterialApp يلفّ ثيمه في `AnimatedTheme`، فيبدأ
          // تبديل الثيم بحركة مدتها مئتا ميلي ثانية. و`pumpWidget` يرسم
          // إطاراً واحداً فقط، فيقرأ الإطار الأول **الثيم السابق**. لذلك
          // كان قراءة «الداكن» بعد قراءة «التباين العالي» في الاختبار نفسه
          // تعيد قيم التباين العالي — عطلٌ في الاختبار لا في الكود. و`Theme`
          // العادي وراثة فورية بلا حركة، فالقراءة حتمية.
          home: Theme(
            data: theme,
            child: Builder(
              builder: (context) {
                captured = read(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );
      return captured;
    }

    testWidgets('GpDepth يعرف أنه في التباين العالي رغم أنه داكن', (
      tester,
    ) async {
      final high = await readDepth(
        tester,
        GamePlanetTheme.highContrast,
        GpDepth.isHighContrast,
      );
      final dark = await readDepth(
        tester,
        GamePlanetTheme.dark,
        GpDepth.isHighContrast,
      );
      expect(high, isTrue);
      expect(dark, isFalse);
    });

    testWidgets('التوهّج والظل والخط العلوي تُلغى في التباين العالي', (
      tester,
    ) async {
      final accentShadows = await readDepth(
        tester,
        GamePlanetTheme.highContrast,
        (context) => GpDepth.accent(context, const Color(0xFF5FE3A1)),
      );
      final cardShadows = await readDepth(
        tester,
        GamePlanetTheme.highContrast,
        GpDepth.card,
      );
      final overlayShadows = await readDepth(
        tester,
        GamePlanetTheme.highContrast,
        GpDepth.overlay,
      );
      final highlight = await readDepth(
        tester,
        GamePlanetTheme.highContrast,
        GpDepth.topHighlight,
      );

      // هالة ناعمة حول عنصر = حافة ضبابية، وهذا الوضع كله عن حافة حادّة.
      expect(accentShadows, isEmpty);
      // ظلّ أسود على صفحة سوداء لا وجود له بصرياً، فإبقاؤه كود ميت.
      expect(cardShadows, isEmpty);
      expect(overlayShadows, isEmpty);
      expect(highlight, Colors.transparent);
    });

    testWidgets('الوضع الداكن يحتفظ بتوهّجه وظلاله — لا تراجع', (
      tester,
    ) async {
      // حارس الانحدار: لو أخطأنا في ترتيب الشروط داخل GpDepth لخسر الوضع
      // الداكن توهّجه، وهو ما يجعله «سينمائياً» أصلاً.
      final accentShadows = await readDepth(
        tester,
        GamePlanetTheme.dark,
        (context) => GpDepth.accent(context, const Color(0xFF5FE3A1)),
      );
      final cardShadows = await readDepth(
        tester,
        GamePlanetTheme.dark,
        GpDepth.card,
      );
      expect(accentShadows, isNotEmpty);
      expect(cardShadows, isNotEmpty);
    });

    testWidgets('حدود GpDepth تتضاعف في التباين العالي وحدها', (
      tester,
    ) async {
      final high = await readDepth(
        tester,
        GamePlanetTheme.highContrast,
        (context) => GpDepth.border(context),
      );
      final highEmphasized = await readDepth(
        tester,
        GamePlanetTheme.highContrast,
        (context) => GpDepth.border(context, emphasized: true),
      );
      final dark = await readDepth(
        tester,
        GamePlanetTheme.dark,
        (context) => GpDepth.border(context),
      );

      // في التباين العالي لا فرق سطوع يفصل السطح عن الصفحة، فالحد هو آلية
      // الفصل الوحيدة ولذلك تتضاعف سماكته.
      expect(high.top.width, 2.0);
      expect(highEmphasized.top.width, 2.6);
      expect(dark.top.width, 1.0);
    });

    testWidgets('التدريجات مسطّحة في التباين العالي', (tester) async {
      // التدرّج فرق لوني بسيط، والفرق البسيط هو تباين منخفض بحكم التعريف.
      final gradient = await readDepth(
        tester,
        GamePlanetTheme.highContrast,
        GpDepth.panelGradient,
      );
      expect(gradient.colors.first, gradient.colors.last);
    });
  });

  group('عنصر الإجراء يُعلن مرة واحدة فقط', () {
    testWidgets('GpActionTile = زر واحد باسم واحد', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: GamePlanetTheme.dark,
          home: Scaffold(
            body: GpActionTile(
              icon: Icons.add_circle_outline,
              title: 'إنشاء غرفة',
              subtitle: 'اضغط للفتح',
              onPressed: () {},
            ),
          ),
        ),
      );

      final semantics = tester.getSemantics(find.byType(GpActionTile));
      // لو انكسر الاستثناء الدلالي لسمع المستخدم «إنشاء غرفة إنشاء غرفة
      // اضغط للفتح» بدل اسم واحد واضح.
      expect(semantics.label, 'إنشاء غرفة');
      expect(
        semantics,
        isSemantics(isButton: true, hasTapAction: true),
      );
    });

    testWidgets('GpActionTile المعطّل يُعلن كزر معطّل', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: GamePlanetTheme.dark,
          home: const Scaffold(
            body: GpActionTile(
              icon: Icons.lock_outline,
              title: 'قريباً',
              onPressed: null,
            ),
          ),
        ),
      );

      final semantics = tester.getSemantics(find.byType(GpActionTile));
      expect(semantics.label, 'قريباً');
      expect(
        semantics,
        isSemantics(
          isButton: true,
          hasEnabledState: true,
          isEnabled: false,
        ),
      );
    });

    testWidgets('GpEmptyState يعلن العنوان كعنوان لا كنص عادي', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: GamePlanetTheme.dark,
          home: const Scaffold(
            body: GpEmptyState(
              icon: Icons.forum_outlined,
              title: 'لا توجد رسائل',
            ),
          ),
        ),
      );

      expect(find.text('لا توجد رسائل'), findsOneWidget);
      expect(
        tester.getSemantics(find.text('لا توجد رسائل')),
        isSemantics(isHeader: true),
      );
    });
  });

  group('الحركة تُحترم', () {
    testWidgets('مؤشر الانتظار يدور في الوضع العادي', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: GamePlanetTheme.dark,
          home: const Scaffold(
            body: GpLoadingIndicator(label: 'جارٍ التحميل'),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('جارٍ التحميل'), findsOneWidget);
    });

    testWidgets('مؤشر الانتظار يتوقف عند تفعيل «تقليل الحركة»', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: GamePlanetTheme.dark,
          home: MediaQuery(
            data: const MediaQueryData(
              disableAnimations: true,
              size: Size(400, 800),
            ),
            child: const Scaffold(
              body: GpLoadingIndicator(label: 'جارٍ التحميل'),
            ),
          ),
        ),
      );

      // لا دوران لانهائي، لكن النص يبقى معروضاً ومقروءاً.
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('جارٍ التحميل'), findsOneWidget);
    });

    testWidgets('GpMotion.duration يعيد صفراً عند تقليل الحركة', (
      tester,
    ) async {
      late BuildContext captured;
      await tester.pumpWidget(
        MaterialApp(
          theme: GamePlanetTheme.dark,
          home: MediaQuery(
            data: const MediaQueryData(
              disableAnimations: true,
              size: Size(400, 800),
            ),
            child: Builder(
              builder: (context) {
                captured = context;
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
      );

      expect(GpMotion.reduceMotion(captured), isTrue);
      expect(
        GpMotion.duration(captured, GpMotion.base),
        Duration.zero,
      );
    });
  });

  group('مساحة اللمس', () {
    testWidgets('بلاطة الإجراء لا تقل عن 48 بكسل ارتفاعاً', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: GamePlanetTheme.dark,
          home: Scaffold(
            body: GpActionTile(
              icon: Icons.add,
              title: 'إنشاء غرفة',
              onPressed: () {},
            ),
          ),
        ),
      );

      final size = tester.getSize(find.byType(GpActionTile));
      expect(size.height, greaterThanOrEqualTo(48));
    });
  });
}

/// وصف مظهر واحد كما يحتاجه الحارس.
class _AppearanceSpec {
  _AppearanceSpec({
    required this.label,
    required this.semantics,
    required this.theme,
    required this.panelSurface,
    required this.pageSurface,
    required this.target,
  });

  final String label;
  final GamePlanetSemantics semantics;
  final ThemeData theme;

  /// السطح الذي تُرسم عليه الألوان الدلالية (البطاقة).
  final Color panelSurface;

  /// سطح الصفحة، الذي تُقاس عليه الحدود.
  final Color pageSurface;

  /// نسبة التباين المطلوبة لهذا المظهر.
  final double target;
}

/// **المصدر الوحيد للحقيقة في هذا الملف.**
///
/// إضافة مظهر جديد هنا تكفي ليمرّ على كل اختبارات التباين والأزواج
/// والحدود وحلقة التركيز تلقائياً. لا تعدّد المظاهر في مكان آخر.
final List<_AppearanceSpec> _appearances = <_AppearanceSpec>[
  _AppearanceSpec(
    label: 'الوضع الداكن',
    semantics: GamePlanetSemantics.dark,
    theme: GamePlanetTheme.dark,
    panelSurface: GamePlanetColors.deepSpace,
    pageSurface: GamePlanetColors.midnight,
    target: 4.5,
  ),
  _AppearanceSpec(
    label: 'الوضع الفاتح',
    semantics: GamePlanetSemantics.light,
    theme: GamePlanetTheme.light,
    panelSurface: GamePlanetColors.skySurface,
    pageSurface: GamePlanetColors.cloud,
    target: 4.5,
  ),
  _AppearanceSpec(
    label: 'وضع التباين العالي',
    semantics: GamePlanetSemantics.highContrast,
    theme: GamePlanetTheme.highContrast,
    // أسود صافٍ صفحةً ولوحةً: لا فرق سطوع بين الأسطح، فالفصل من الحد وحده.
    panelSurface: Color(0xFF000000),
    pageSurface: Color(0xFF000000),
    target: 7.0,
  ),
];
