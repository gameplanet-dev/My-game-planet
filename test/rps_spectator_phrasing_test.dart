import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';

/// عقد صياغة المتفرج في حجر ورقة مقص.
///
/// المتفرج **ليس طرفاً** في المباراة (الخادم يرسل `isSpectator: !isPlayer`)،
/// فمعرّفه لا يساوي `roundWinnerId` أبداً. أي نص يستعمل ضمير المتكلّم أو
/// المخاطب («فزت» · «خسرت» · «مبروك») ينتج خبراً **خاطئاً** للمتفرج لا ناقصاً:
/// كان يسمع «فاز المنافس بهذه الجولة» في كل جولة بلا استثناء، وصوت خسارة.
///
/// هذا الملف يحرس أن المفاتيح المخصّصة للمتفرج صيغتها الغائب، وأنها مترجمة
/// ومحفوظة المتغيّرات في اللغات الثلاث.
void main() {
  /// المفاتيح التي يسمعها المتفرج، بصيغة الغائب (أسماء لا ضمائر).
  const spectatorKeys = <String>[
    'فاز {name} بالجولة. النتيجة {score}.',
    'فاز {name} بالمباراة. النتيجة {score}.',
    'تعادل في الجولة. النتيجة {score}.',
    'انتهى وقت {name}، والنقطة ذهبت إلى خصمه.',
    'انتهت المباراة بفوز {name}.',
    'الجولة {round}: متبقي {seconds} ثوانٍ.',
    'الجولة {round}: اللاعبان يختاران. (متبقي {seconds} ث)',
    'الجولة السابقة: {details}، وانتهت بالتعادل.',
    'الجولة السابقة: {details}، وفاز {name} بالجولة.',
    'مقابل',
    'لاعب',
    'حركة تلقائية',
  ];

  Set<String> placeholders(String text) => RegExp(r'\{(\w+)\}')
      .allMatches(text)
      .map((m) => m.group(1)!)
      .toSet();

  test('كل مفتاح مترجم في en/fr/es ولا يسقط إلى العربية', () {
    for (final code in ['en', 'fr', 'es']) {
      final strings = AppStrings.forLanguageCode(code);
      for (final key in spectatorKeys) {
        final value = strings.text(key);
        expect(
          value,
          isNot(equals(key)),
          reason: 'المفتاح «$key» يسقط إلى العربية في اللغة $code',
        );
        expect(value.trim(), isNotEmpty);
      }
    }
  });

  test('كل مفتاح يحفظ نفس {placeholders} في اللغات الثلاث', () {
    for (final key in spectatorKeys) {
      final expected = placeholders(key);
      for (final code in ['en', 'fr', 'es']) {
        final value = AppStrings.forLanguageCode(code).text(key);
        expect(
          placeholders(value),
          expected,
          reason: 'المفتاح «$key» لا يحفظ نفس المتغيّرات في $code',
        );
      }
    }
  });

  test('لا نص يسمعه المتفرج يستعمل ضمير مخاطبة', () {
    // ضمائر المتكلّم/المخاطب لا تصلح لطرف ثالث في المباراة.
    const forbidden = ['فزت', 'خسرت', 'اختر حركتك', 'مبروك'];
    for (final key in spectatorKeys) {
      for (final word in forbidden) {
        expect(
          key.contains(word),
          isFalse,
          reason: 'المفتاح «$key» يخاطب المستمع بضمير: «$word»',
        );
      }
    }
  });

  test('الصيغة الرقمية بالأسماء تصل كاملة بعد الاستبدال', () {
    final en = AppStrings.forLanguageCode('en');
    final resolved = en.text(
      'فاز {name} بالجولة. النتيجة {score}.',
      {'name': 'Omar', 'score': '2 ${en.text('مقابل')} 1'},
    );
    expect(resolved, contains('Omar'));
    expect(resolved, contains('2'));
    expect(resolved, isNot(contains('{')));
  });

  test('الجولة والمتبقي تُعلَن أرقاماً صريحة', () {
    for (final code in ['en', 'fr', 'es']) {
      final resolved = AppStrings.forLanguageCode(code).text(
        'الجولة {round}: متبقي {seconds} ثوانٍ.',
        {'round': '3', 'seconds': '7'},
      );
      expect(resolved, contains('3'));
      expect(resolved, contains('7'));
      expect(resolved, isNot(contains('{')));
    }
  });
}
