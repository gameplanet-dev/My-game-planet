import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/core/theme/gameplanet_semantics.dart';
import 'package:gameplanet/src/core/theme/gameplanet_theme.dart';
import 'package:gameplanet/src/shared/models/app_settings.dart';

/// عقد «وضع التباين العالي» كمظهر ثالث مستقل.
///
/// الاختبارات هنا تحرس ما لا يحرسه `visual_accessibility_contract_test.dart`:
/// ذلك الملف يقيس **التباين**، وهذا يقيس **الوجود والاستمرارية**: هل الخيار
/// ينجو من إغلاق التطبيق؟ هل يظهر بلغات المستخدم الأربع؟ هل بقي المظهر
/// الثالث موجوداً فعلاً ولم يُحذف سهواً في إعادة هيكلة؟
///
/// **ملاحظة عن الاكتمال:** لا نختبر أن كل قيمة في `AppAppearance` لها ثيم،
/// لأن `switch` على `enum` بلا `default` يجعل النقص **خطأ ترجمة** لا خطأ
/// تشغيل. الاختبار هنا لا يضيف شيئاً على ضمان أقوى موجود أصلاً — وهذا نوع
/// الاختبارات التي تُكتب ثم لا تحمي شيئاً.
void main() {
  group('AppAppearance كمظهر ثالث', () {
    test('الأنماط الثلاثة موجودة ولا رابع لها', () {
      // لو حُذف `highContrast` سهواً لسقط الخيار من الإعدادات بصمت، ولما
      // كشفه أي اختبار آخر: الكود يبقى صالحاً بلا القيمة.
      expect(AppAppearance.values, hasLength(3));
      expect(AppAppearance.values, contains(AppAppearance.highContrast));
    });

    test('الاسم المحفوظ هو highContrast', () {
      // الاسم هو ما يُكتب في التخزين المحلي، فتغييره يُفقد اختيار
      // المستخدمين القدامى بلا رسالة خطأ.
      expect(AppAppearance.highContrast.name, 'highContrast');
    });

    test('الخيار ينجو من التحويل إلى بيانات ومنه', () {
      const settings = AppSettings.defaults();
      final chosen = settings.copyWith(
        appearance: AppAppearance.highContrast,
      );
      expect(chosen.appearance, AppAppearance.highContrast);

      final roundTripped = AppSettings.fromData(chosen.toData());
      expect(roundTripped.appearance, AppAppearance.highContrast);
    });

    test('قيمة مظهر غير معروفة تسقط إلى الداكن لا إلى انفجار', () {
      // الحارس الأمامي: لو صدر إصدار مستقبلي بمظهر رابع ثم عاد المستخدم
      // إلى إصدار أقدم، يجب أن يفتح التطبيق لا أن ينهار.
      final data = AppSettings.defaults().toData();
      data['appearance'] = 'ultraContrast';
      expect(
        AppSettings.fromData(data).appearance,
        AppAppearance.dark,
      );
    });

    test('غياب المفتاح كلياً يعطي الداكن', () {
      final data = AppSettings.defaults().toData()..remove('appearance');
      expect(
        AppSettings.fromData(data).appearance,
        AppAppearance.dark,
      );
    });

    test('تغيير المظهر لا يمسّ بقية الإعدادات', () {
      const settings = AppSettings.defaults();
      final chosen = settings.copyWith(
        appearance: AppAppearance.highContrast,
      );
      expect(chosen.language, settings.language);
      expect(
        chosen.spokenSpeakerAnnouncements,
        settings.spokenSpeakerAnnouncements,
      );
      expect(
        chosen.spokenGameAnnouncements,
        settings.spokenGameAnnouncements,
      );
    });
  });

  group('لوحة التباين العالي ككائن ثيم', () {
    test('الثيم يحمل اللوحة ويعلن نفسه', () {
      final semantics =
          GamePlanetTheme.highContrast.extension<GamePlanetSemantics>();
      expect(semantics, isNotNull);
      expect(semantics!.isHighContrast, isTrue);
    });

    test('الثيم داكن في السطوع، فلا يعتمد على سطوع النظام', () {
      // هذا هو جوهر المشكلة التي استدعت علماً منفصلاً: وضع التباين العالي
      // **داكن**، فلا يمكن تمييزه عن الوضع الداكن بالسطوع وحده.
      expect(GamePlanetTheme.highContrast.brightness, Brightness.dark);
      expect(GamePlanetTheme.dark.brightness, Brightness.dark);
    });

    test('الصفحة واللوحة والسطح كلها أسود صافٍ', () {
      // لا سلّم إضاءة إطلاقاً: أي فرق سطوع بين الأسطح فرقٌ بسيط، والفرق
      // البسيط تباين منخفض. الفصل من الحد لا من اللون.
      final scheme = GamePlanetTheme.highContrast.colorScheme;
      expect(GamePlanetTheme.highContrast.scaffoldBackgroundColor,
          const Color(0xFF000000));
      expect(scheme.surface, const Color(0xFF000000));
      expect(scheme.surfaceContainer, const Color(0xFF000000));
      expect(scheme.surfaceContainerHigh, const Color(0xFF000000));
      expect(scheme.surfaceContainerHighest, const Color(0xFF000000));
      expect(scheme.surfaceContainerLow, const Color(0xFF000000));
      expect(scheme.surfaceContainerLowest, const Color(0xFF000000));
    });

    test('التوهّج شفاف تماماً في اللوحة', () {
      // الإلغاء على مستوى اللوحة لا على مستوى GpDepth وحده، لأن بعض
      // الشاشات تستدعي `context.gp.glowPrimary` مباشرة في تدرّج زخرفي
      // ولا تمرّ بـGpDepth أصلاً.
      expect(GamePlanetSemantics.highContrast.glowPrimary, Colors.transparent);
      expect(
        GamePlanetSemantics.highContrast.glowSecondary,
        Colors.transparent,
      );
    });

    test('التدريجات مسطّحة: طرفا التدرّج متطابقان', () {
      final semantics = GamePlanetSemantics.highContrast;
      for (final gradient in [
        semantics.heroGradient,
        semantics.panelGradient,
        semantics.accentGradient,
      ]) {
        expect(
          gradient.first,
          gradient.last,
          reason: 'تدرّج غير مسطّح: طرفاه مختلفان، وهذا فرق لوني بسيط.',
        );
      }
    });

    test('اللوحتان القديمتان لم تتغيّرا: العلم مُطفأ فيهما', () {
      // حارس انحدار صريح. الافتراضي `false` في المُنشئ هو ما يجعل إضافة
      // هذا الوضع تغييراً **إضافياً** لا تعديلاً في سلوك قائم.
      expect(GamePlanetSemantics.dark.isHighContrast, isFalse);
      expect(GamePlanetSemantics.light.isHighContrast, isFalse);
    });

    test('copyWith وlerp يحملان العلم', () {
      final copied = GamePlanetSemantics.dark.copyWith(isHighContrast: true);
      expect(copied.isHighContrast, isTrue);

      // بلا هذا لضاعت الحدود السميكة أثناء حركة تبديل المظهر.
      final lerped = GamePlanetSemantics.highContrast.lerp(
        GamePlanetSemantics.dark,
        0.0,
      );
      expect(lerped.isHighContrast, isTrue);
    });
  });

  group('نصوص الخيار في اللغات الأربع', () {
    const keys = <String>[
      'وضع التباين العالي',
      'أقصى فصل ممكن: أسود صافٍ وأبيض صافٍ وحدود سميكة. لمن لا تكفيه النسبة المعتادة.',
      'تم تفعيل وضع التباين العالي.',
    ];

    for (final key in keys) {
      test('«${key.substring(0, key.length.clamp(0, 28))}…» مترجم في كل لغة', () {
        for (final code in const ['en', 'fr', 'es']) {
          final translated = AppStrings.catalog[code]?[key];
          expect(
            translated,
            isNotNull,
            reason: 'المفتاح مفقود في اللغة $code — سيظهر النص العربي '
                'لمستخدم لا يقرأ العربية.',
          );
          expect(
            translated!.trim(),
            isNotEmpty,
            reason: 'ترجمة فارغة في اللغة $code.',
          );
        }
      });
    }

    test('النص العربي نفسه متاح كما هو', () {
      // العربية هي لغة المصدر: النص المطلوب يجب أن يُعاد كما هو، لا أن
      // يسقط إلى مفتاح خام أو إلى نص آخر.
      expect(
        AppStrings.forLanguageCode('ar').text('وضع التباين العالي'),
        'وضع التباين العالي',
      );
    });
  });
}
