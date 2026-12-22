import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/features/games/imported/clash-of-geniuses/categories.dart';

void main() {
  test('clash categories, ai_computing, and 8 psychology sections are localized', () {
    expect(
      activeQuizCategories.map((c) => c.id).toList(),
      equals(['finance', 'languages', 'psychology', 'ai_computing']),
    );
    expect(
      psychologyBehaviorSections.map((s) => s.id).toList(),
      equals([
        'psychology',
        'psy_behavioral',
        'psy_personality',
        'psy_habits',
        'psy_influence',
        'psy_dark',
        'psy_biases',
        'psy_emotions',
        'psy_social',
      ]),
    );

    final keysToCheck = [
      'علم النفس والعلوم السلوكية',
      'الذكاء الاصطناعي والحاسوب',
      'اختر قسم علم النفس السلوكي',
      for (final section in psychologyBehaviorSections) section.arabicName,
    ];

    for (final section in psychologyBehaviorSections) {
      expect(isPsychologyCategoryId(section.id), isTrue);
      expect(findClashCategoryById(section.id), isNotNull);
    }

    for (final lang in ['en', 'fr', 'es']) {
      final l10n = AppStrings.forLanguageCode(lang);
      for (final key in keysToCheck) {
        final translated = l10n.text(key);
        expect(
          translated,
          isNot(equals(key)),
          reason: 'Missing [$lang] translation for: $key',
        );
        expect(
          RegExp(r'[\u0600-\u06FF]').hasMatch(translated),
          isFalse,
          reason: 'Arabic chars leaked in [$lang] translation: $translated',
        );
      }
    }

    expect(findClashCategoryById('finance')?.id, equals('finance'));
    expect(findClashCategoryById('ai_computing')?.arabicName,
        equals('الذكاء الاصطناعي والحاسوب'));
    expect(findClashCategoryById('psychology')?.arabicName,
        equals('علم النفس والعلوم السلوكية'));
    expect(findClashCategoryById('psy_habits')?.arabicName,
        equals('العادات وتغيير السلوك'));
    expect(findClashCategoryById('unknown_cat'), isNull);
    expect(isPsychologyCategoryId('ai_computing'), isFalse);
  });
}
