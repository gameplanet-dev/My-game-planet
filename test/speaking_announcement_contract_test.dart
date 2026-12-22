import 'package:flutter_test/flutter_test.dart';

import 'package:gameplanet/src/core/accessibility/speaking_announcer.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/shared/models/app_settings.dart';

/// عقد «الإعلان المسموع عن المتحدث» في الدردشة الصوتية.
///
/// هذه المنصة بُنيت للمكفوف أولاً، فحلقة «يتحدث الآن» المرئية تخدم المبصر
/// وحده. هذا الملف يحرس المعادل المسموع — وأهم ما يحرسه ليس الإعلان نفسه،
/// بل **السياسة التي تمنعه**: الإعلان الساذج عند كل تغيّر يُنتج سيلاً يغطّي
/// على الصوت الذي يُفترض أنه يخدمه، وهو أسوأ من عدم الإعلان.
void main() {
  /// حالة اختبار مريحة: خطوة زمنية ثابتة تُحاكي نبضة الواجهة.
  const tick = Duration(milliseconds: 100);

  group('سياسة الإعلان: متى نتكلّم ومتى نصمت', () {
    test('إعلان واحد عند انتقال الكلمة من صمت إلى كلام', () {
      final policy = SpeakingAnnouncementPolicy();

      // صمت تام.
      expect(
        policy.advance(elapsed: tick, speakerLevels: const {}),
        isNull,
      );

      // العضو 7 يبدأ الكلام: أول نبضة لا تكفي (زمن الاستقرار).
      expect(
        policy.advance(elapsed: tick, speakerLevels: const {7: 0.5}),
        isNull,
      );

      // بعد تجاوز زمن الاستقرار يُعلن عنه مرة واحدة.
      int? announced;
      for (var i = 0; i < 12 && announced == null; i++) {
        announced = policy.advance(elapsed: tick, speakerLevels: const {7: 0.5});
      }
      expect(announced, 7);
    });

    test('لا يُعاد الإعلان عن نفس الشخص وهو يواصل الكلام', () {
      final policy = SpeakingAnnouncementPolicy();
      final first = _settleUntilAnnouncement(policy, const {7: 0.5}, tick);
      expect(first, 7);

      // يواصل الكلام 30 نبضة — يجب ألا يُعلَن مرة أخرى.
      for (var i = 0; i < 30; i++) {
        expect(
          policy.advance(elapsed: tick, speakerLevels: const {7: 0.6}),
          isNull,
          reason: 'الإعلان تكرّر والمتحدث نفسه يواصل الكلام',
        );
      }
    });

    test('لا إعلان في خضمّ حوار جارٍ عند تبادل الكلمة', () {
      final policy = SpeakingAnnouncementPolicy();
      expect(_settleUntilAnnouncement(policy, const {7: 0.5}, tick), 7);

      // العضو 8 يأخذ الكلام فوراً بلا صمت بينهما: حوار جارٍ — لا إعلان.
      for (var i = 0; i < 40; i++) {
        expect(
          policy.advance(elapsed: tick, speakerLevels: const {8: 0.7}),
          isNull,
          reason: 'أُعلن عن متحدث جديد داخل حوار جارٍ بلا فاصل صمت',
        );
      }
    });

    test('بعد صمت جديد يُعلن عن المتحدث التالي', () {
      final policy = SpeakingAnnouncementPolicy();
      expect(_settleUntilAnnouncement(policy, const {7: 0.5}, tick), 7);

      // صمت يُحرّر الكلمة.
      policy.advance(elapsed: tick, speakerLevels: const {});
      policy.advance(elapsed: tick, speakerLevels: const {});

      // المهلة الدنيا بين إعلانين (2.5 ثانية) لم تنقضِ بعد، فننتظرها.
      int? announced;
      for (var i = 0; i < 40 && announced == null; i++) {
        announced = policy.advance(elapsed: tick, speakerLevels: const {8: 0.7});
      }
      expect(announced, 8);
    });

    test('الكحّة والضجيج اللحظي لا تُنتج إعلاناً', () {
      final policy = SpeakingAnnouncementPolicy();

      // نبضة واحدة قصيرة (100ms) أقل من زمن الاستقرار (650ms).
      expect(
        policy.advance(elapsed: tick, speakerLevels: const {7: 0.9}),
        isNull,
      );
      // ثم صمت.
      expect(
        policy.advance(elapsed: tick, speakerLevels: const {}),
        isNull,
      );
      // ونبضة أخرى قصيرة: العداد يجب أن يكون قد صُفّر لا أن يتراكم.
      expect(
        policy.advance(elapsed: tick, speakerLevels: const {7: 0.9}),
        isNull,
        reason: 'النبضات القصيرة المتقطّعة يجب ألا تتراكم إلى إعلان',
      );
    });

    test('عند تداخل الأصوات يُعلن صاحب أعلى شدّة (المهيمن)', () {
      final policy = SpeakingAnnouncementPolicy();

      int? announced;
      for (var i = 0; i < 12 && announced == null; i++) {
        announced = policy.advance(
          elapsed: tick,
          // 3 و9 يتحدثان، لكن 9 أعلى شدّة — هو من يملك الكلمة.
          speakerLevels: const {3: 0.30, 9: 0.85},
        );
      }
      expect(announced, 9);
    });

    test('المهيمن يُحسب بعد تغيّر الأسبقية لا عند أول قراءة', () {
      final policy = SpeakingAnnouncementPolicy();

      // 3 يتحدث أولاً بأعلى شدّة ثم يخفت ويرتفع 9.
      expect(
        policy.advance(elapsed: tick, speakerLevels: const {3: 0.9}),
        isNull,
      );
      // تبدّل المهيمن: عداد الاستقرار يُصفَّر لصالح 9.
      int? announced;
      for (var i = 0; i < 12 && announced == null; i++) {
        announced = policy.advance(
          elapsed: tick,
          speakerLevels: const {3: 0.20, 9: 0.90},
        );
      }
      expect(announced, 9);
    });

    test('لا يُعلن عن المستخدم نفسه أبداً', () {
      final policy = SpeakingAnnouncementPolicy();
      for (var i = 0; i < 40; i++) {
        expect(
          policy.advance(
            elapsed: tick,
            speakerLevels: const {5: 0.9},
            localUid: 5,
          ),
          isNull,
          reason: 'المستخدم يعرف أنه يتكلم، فلا معنى لإعلان صوته له',
        );
      }
    });

    test('المستخدم نفسه لا يُحتسب مهيمناً حين يتحدث مع غيره', () {
      final policy = SpeakingAnnouncementPolicy();
      int? announced;
      for (var i = 0; i < 12 && announced == null; i++) {
        announced = policy.advance(
          elapsed: tick,
          // المستخدم الحالي 5 أعلى شدّة، لكنه مستثنى فيُعلن عن 8.
          speakerLevels: const {5: 0.95, 8: 0.40},
          localUid: 5,
        );
      }
      expect(announced, 8);
    });

    test('المهلة الدنيا تمنع إعلانين متلاصقين', () {
      final policy = SpeakingAnnouncementPolicy();
      expect(_settleUntilAnnouncement(policy, const {7: 0.5}, tick), 7);

      // صمت قصير جداً ثم متحدث جديد — المهلة الدنيا (2.5 ث) تمنع الإعلان.
      policy.advance(elapsed: tick, speakerLevels: const {});
      expect(
        policy.advance(elapsed: tick, speakerLevels: const {8: 0.9}),
        isNull,
      );
      expect(
        policy.advance(elapsed: tick, speakerLevels: const {8: 0.9}),
        isNull,
        reason: 'إعلانان خلال أقل من المهلة الدنيا',
      );
    });

    test('التعطيل يُصفّر الحالة فلا يُعلن عن ماضٍ', () {
      final policy = SpeakingAnnouncementPolicy();
      expect(_settleUntilAnnouncement(policy, const {7: 0.5}, tick), 7);

      // أُطفئ الخيار: تُصفَّر الحالة.
      expect(
        policy.advance(
          elapsed: tick,
          speakerLevels: const {7: 0.5},
          enabled: false,
        ),
        isNull,
      );
      expect(policy.dominantUid, isNull);

      // ثم أُعيد التفعيل: الكلمة حرّة من جديد فيُعلن.
      int? announced;
      for (var i = 0; i < 12 && announced == null; i++) {
        announced = policy.advance(elapsed: tick, speakerLevels: const {7: 0.5});
      }
      expect(announced, 7);
    });

    test('reset يُعيد السياسة إلى حالة نظيفة', () {
      final policy = SpeakingAnnouncementPolicy();
      expect(_settleUntilAnnouncement(policy, const {7: 0.5}, tick), 7);
      policy.reset();
      expect(policy.dominantUid, isNull);
      expect(_settleUntilAnnouncement(policy, const {7: 0.5}, tick), 7);
    });

    test('الشدّة الصفرية لا تُحتسب كلاماً', () {
      final policy = SpeakingAnnouncementPolicy();
      for (var i = 0; i < 40; i++) {
        expect(
          policy.advance(elapsed: tick, speakerLevels: const {7: 0}),
          isNull,
          reason: 'مُعرَّف بلا شدّة ليس متحدثاً',
        );
      }
    });

    test('التعادل في الشدّة يُحسم بشكل حتمي لا بترتيب الخريطة', () {
      final first = SpeakingAnnouncementPolicy();
      final second = SpeakingAnnouncementPolicy();

      int? a;
      for (var i = 0; i < 12 && a == null; i++) {
        a = first.advance(
          elapsed: tick,
          speakerLevels: const {4: 0.5, 2: 0.5},
        );
      }
      int? b;
      for (var i = 0; i < 12 && b == null; i++) {
        b = second.advance(
          elapsed: tick,
          speakerLevels: const {2: 0.5, 4: 0.5},
        );
      }
      expect(a, isNotNull);
      expect(a, b, reason: 'القرار يجب ألا يعتمد على ترتيب الخريطة');
      expect(a, 2, reason: 'عند التعادل يفوز الأصغر معرّفاً');
    });
  });

  group('ضبط الخيار: مُعطَّل افتراضياً', () {
    test('الإعداد الافتراضي لا ينطق أسماء المتحدثين', () {
      const settings = AppSettings.defaults();
      expect(settings.spokenSpeakerAnnouncements, isFalse);
    });

    test('الخيار ينجو من التحويل إلى بيانات ومنه', () {
      const settings = AppSettings.defaults();
      final enabled = settings.copyWith(spokenSpeakerAnnouncements: true);
      expect(enabled.spokenSpeakerAnnouncements, isTrue);

      final roundTripped = AppSettings.fromData(enabled.toData());
      expect(roundTripped.spokenSpeakerAnnouncements, isTrue);

      // وغياب المفتاح يعني الإبقاء على الإطفاء لا الانفجار.
      final missing = AppSettings.fromData(const <String, dynamic>{});
      expect(missing.spokenSpeakerAnnouncements, isFalse);
    });

    test('الخيار مستقل عن خيار نطق رسائل اللعب', () {
      const settings = AppSettings.defaults();
      final onlySpeaker = settings.copyWith(
        spokenSpeakerAnnouncements: true,
      );
      expect(onlySpeaker.spokenGameAnnouncements, isFalse);
    });
  });

  group('نص الإعلان في اللغات الأربع', () {
    test('المفتاح موجود ومترجم في كل لغة مع حفظ {name}', () {
      const key = '{name} يتحدث الآن';
      for (final language in const ['en', 'fr', 'es']) {
        final text = AppStrings.forLanguageCode(language).text(
          key,
          {'name': 'أحمد'},
        );
        expect(
          text,
          contains('أحمد'),
          reason: 'اسم المتحدث سقط من النص في اللغة $language',
        );
        expect(
          text.contains('{name}'),
          isFalse,
          reason: 'البديل {name} لم يُستبدل في اللغة $language',
        );
      }
    });

    test('العربية هي المصدر وتُعيد النص كما هو مع الاسم', () {
      final text = AppStrings.forLanguageCode('ar').text(
        '{name} يتحدث الآن',
        {'name': 'سارة'},
      );
      expect(text, 'سارة يتحدث الآن');
    });

    test('نصوص الخيار مترجمة في اللغات الثلاث', () {
      for (final language in const ['en', 'fr', 'es']) {
        final strings = AppStrings.forLanguageCode(language);
        for (final key in const [
          'نطق اسم المتحدث في الدردشة الصوتية',
          'تم تفعيل نطق اسم المتحدث.',
          'تم إيقاف نطق اسم المتحدث.',
        ]) {
          final text = strings.text(key);
          expect(text, isNotEmpty, reason: 'مفتاح فارغ في $language: $key');
          expect(
            text,
            isNot(equals(key)),
            reason: 'القيمة بقيت عربية في $language: $key',
          );
        }
      }
    });
  });
}

/// يُشغّل نبضات حتى أول إعلان أو حتى نفاده، ويُرجع ما أُعلن عنه.
int? _settleUntilAnnouncement(
  SpeakingAnnouncementPolicy policy,
  Map<int, double> levels,
  Duration tick,
) {
  for (var i = 0; i < 40; i++) {
    final announced = policy.advance(elapsed: tick, speakerLevels: levels);
    if (announced != null) return announced;
  }
  return null;
}
