import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';

/// عقد نصّ «كيفية اللعب» في جزيرة الظلام.
///
/// **ما يحرسه هذا الملف: أن يُقرأ الشرح بلغة اللاعب، لا بالعربية دائماً.**
///
/// الشرح يُعرض بـ`AppStrings.of(context).text(_howToPlayText)`، والمطابقة في
/// `AppStrings.text` **حرفية على النصّ العربي كامله**:
///
/// ```dart
/// final value = _catalog[_languageCode]?[arabic] ?? arabic;
/// ```
///
/// فالنصّ الطويل **مفتاح واحد**، وأي تعديل حرفي فيه — كلمة، أو فاصلة، أو سطر —
/// **يُسقط الترجمة كلها** ويعود العرض إلى العربية **بلا خطأ بناء، ولا اختبار
/// فاشل، ولا استثناء**. وهذا هو صنف العطل الذي بُني عليه هذا المشروع: معلومة
/// تصل بلغة لا يفهمها اللاعب، أو لا تصل أصلاً.
///
/// **والثغرة التي يسدّها هذا الملف بعينها:** اختبار
/// `localization_layout_contract_test.dart` يفحص **مفاتيح المعجم** — كل مفتاح
/// فيه مترجم وخالٍ من العربية. لكنه **لا يعرف مفتاحاً مستعملاً في الكود وغائباً
/// عن المعجم**، لأن مصدره المعجم لا الكود. فالمفتاح الغائب يسقط إلى العربية
/// بصمت ويمرّ كل شيء أخضر. فهنا يُقرأ المفتاح **من الكود** ويُطالَب بترجمته.
///
/// **ولماذا فحص مصدري لا سلوكي؟** لأن رفع الحوار يستدعي `AudioPlayer` حقيقياً
/// في `flutter test`. فما يُقاس هنا: وجود الترجمة، وتكافؤ البنية، وخلوّ النصّ من
/// رموز تُنطَق ضجيجاً — لا نطقٌ فعلي.
const roomActionsPath =
    'lib/src/features/games/imported/dark-island/room_actions.dart';

/// **اللغات الثلاث التي يفرضها العقد** — والعربية هي المصدر لا الترجمة.
const targetLanguages = <String>['en', 'fr', 'es'];

/// يستخرج قيمة `_howToPlayText` من المصدر بفكّ تهريب نصوص Dart المتجاورة.
///
/// **ولا يُستعمل تعبير نمطي على الملف كله:** الشرح يوثّق نفسه في تعليقات
/// تذكر أسماء الأقسام، فمسحٌ خام يجدها في التعليق ويشهد للعقد كاذباً.
String howToPlayText() {
  final source = File(roomActionsPath).readAsStringSync();
  final start = source.indexOf('const _howToPlayText =');
  if (start < 0) {
    // **لا `expect` هنا:** الاستخراج يُنادى وقت جمع الاختبارات لا داخلها،
    // و`expect` خارجه يرمي `OutsideTestException` فيسقط الملف كله عند التحميل
    // (وهو ما حدث فعلاً في أول تشغيل). والرمي العادي يُظهر السبب نفسه.
    throw StateError(
      'لم أجد `_howToPlayText` في $roomActionsPath — تغيّر اسمه أو موضعه.',
    );
  }
  final end = source.indexOf(';', start);
  final declaration = source.substring(start, end);
  final parts = RegExp(r"'((?:[^'\\]|\\.)*)'")
      .allMatches(declaration)
      .map((match) => match.group(1)!)
      .toList();
  return parts
      .map(
        (part) => part.replaceAllMapped(RegExp(r'\\(.)'), (match) {
          final escaped = match.group(1)!;
          if (escaped == 'n') return '\n';
          if (escaped == 't') return '\t';
          return escaped;
        }),
      )
      .join();
}

void main() {
  final text = howToPlayText();

  group('نصّ كيفية اللعب: المصدر', () {
    test('النصّ موجود وطويل ويحمل أقسامه (ضابط موجب)', () {
      // **بلا هذا الضابط يمرّ الفحص كله على نصّ فارغ** — وهو أسوأ من غياب
      // الفحص: يشهد بالسلامة عن عقد لا وجود له.
      expect(
        text.length,
        greaterThan(1500),
        reason: 'النصّ أقصر من أن يشرح لعبة بخمس مراحل وخمس مناطق وأربع قدرات.',
      );
      for (final section in [
        'الأدوار:',
        'كيف تبدأ المباراة:',
        'الإيماءات:',
        'المناطق والمسافات:',
        'القتال:',
        'البطاقات والقدرات:',
        'أزرار الاستعلام أثناء المباراة:',
        'نظام المراحل:',
        'إيقاف المباراة:',
        'الاختصارات والإيماءات:',
      ]) {
        expect(text, contains(section), reason: 'القسم «$section» غائب عن الشرح.');
      }
    });

    test('لا رمز يُنطق ضجيجاً على قارئ الشاشة', () {
      // الشرح **منطوق لا مقروء**: كل رمز فيه يُنطق باسمه. و`●` كانت تُنطق
      // «نقطة سوداء» قبل كل عنوان و`→` «سهم» قبل كل نتيجة — ضجيج يقطع الشرح
      // ولا يحمل معلومة. والقاعدة: ما لا يُنطق لا يُكتب في نصّ يُسمع.
      for (final symbol in ['●', '→', '•', '▪', '➤', '»']) {
        expect(
          text.contains(symbol),
          isFalse,
          reason: 'الرمز «$symbol» يُنطق في وسط الشرح ولا يحمل معلومة.',
        );
      }
    });

    test('لا حقل استبدال `{}` في الشرح', () {
      // لو وُجد لَعامله `AppStrings.text` كمُعامل وطلب قيمة له، فبقي قوساً
      // منطوقاً في أفضل حال.
      expect(RegExp(r'\{[^}]*\}').hasMatch(text), isFalse);
    });
  });

  group('نصّ كيفية اللعب: الترجمة', () {
    test('لكل لغة ترجمة فعلية — لا سقوط إلى العربية', () {
      for (final code in targetLanguages) {
        final translated = AppStrings.forLanguageCode(code).text(text);
        expect(
          translated,
          isNot(text),
          reason:
              'اللغة $code تسقط إلى النصّ العربي — مفتاح الشرح غائب عن قاموسها '
              '(أو اختلف عنه بحرف واحد، والمطابقة حرفية).',
        );
      }
    });

    test('لا حروف عربية في أي ترجمة', () {
      // يمنع ترجمةً جزئية: عنوان مترجم وبقيّة النصّ عربية. والاختبار المركزي
      // يفحص هذا لمفاتيح المعجم؛ وهذا يفحصه **لهذا المفتاح** ولو غاب عن المعجم.
      final arabic = RegExp(r'[\u0600-\u06FF]');
      for (final code in targetLanguages) {
        final translated = AppStrings.forLanguageCode(code).text(text);
        expect(
          arabic.hasMatch(translated),
          isFalse,
          reason: 'ترجمة $code تحمل حروفاً عربية ⇒ الشرح مختلط اللسان.',
        );
      }
    });

    test('الترجمات الثلاث مختلفة عن بعضها', () {
      final values = targetLanguages
          .map((code) => AppStrings.forLanguageCode(code).text(text))
          .toSet();
      expect(
        values.length,
        targetLanguages.length,
        reason: 'ترجمتان متطابقتان تعني أن إحداهما نُسخت ولم تُترجم.',
      );
    });

    test('تكافؤ البنية: عدد أسطر الشرح نفسه في اللغات الأربع', () {
      // البنية هي التنقّل: عنوان قسم في سطر، وبند في سطر. فسطر ناقص يعني
      // قسماً سقط من ترجمة، ولو كان النصّ «مترجماً» بالكامل ظاهرياً.
      final expected = text.split('\n').length;
      for (final code in targetLanguages) {
        final lines = AppStrings.forLanguageCode(code).text(text).split('\n');
        expect(
          lines.length,
          expected,
          reason: 'ترجمة $code فيها ${lines.length} سطراً والمصدر $expected.',
        );
      }
    });

    test('كل عنوان قسم عربي مقابله سطر في كل ترجمة', () {
      // أدقّ من عدّ الأسطر: يثبّت أن السطر الفارغ وموضع العنوان لم ينزاحا.
      final sourceLines = text.split('\n');
      final headingIndexes = <int>[
        for (var index = 0; index < sourceLines.length; index++)
          if (sourceLines[index].endsWith(':') &&
              !sourceLines[index].startsWith(' '))
            index,
      ];
      expect(
        headingIndexes.length,
        greaterThanOrEqualTo(9),
        reason: 'لم أجد عناوين الأقسام — تغيّرت بنية الشرح.',
      );
      for (final code in targetLanguages) {
        final lines = AppStrings.forLanguageCode(code).text(text).split('\n');
        for (final index in headingIndexes) {
          expect(
            lines[index].endsWith(':'),
            isTrue,
            reason: 'في $code السطر $index ليس عنواناً («${lines[index]}») — انزاحت البنية.',
          );
        }
      }
    });
  });
}
