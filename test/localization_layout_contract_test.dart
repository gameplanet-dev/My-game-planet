import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/core/theme/gameplanet_theme.dart';
import 'package:gameplanet/src/shared/widgets/gameplanet_ui.dart';

/// عقد اللغة والاتجاه في GamePlanet.
///
/// **ما يحرسه هذا الملف؟** الجانب البصري عند التحويل بين اللغات الأربع،
/// وهو أخطر ما يُنسى لأن المطوّر يعمل بالعربية ويرى كل شيء سليماً:
///
/// 1. **تسرّب العربية:** أي مفتاح بلا ترجمة يسقط إلى نصّه العربي، فيرى
///    المستخدم الإنجليزي أو الفرنسي نصاً عربياً في وسط واجهته. الفحص هنا
///    **شامل** على كل مفتاح في المعجم، لا على قائمة يدوية.
/// 2. **فيض التخطيط:** الترجمة اللاتينية أطول من العربية بنسبة 20–30٪ في
///    المتوسط، والفرنسية أطولها. لذلك نُضغط العرض إلى 320 بكسل — أضيق
///    شاشة شائعة — ونجرّب **أطول النصوص الحقيقية** في المعجم، لا نصوصاً
///    مُختارة بعناية تُخفي المشكلة.
/// 3. **الاتجاه:** العربية RTL والثلاث الأخرى LTR، والودجات المشتركة يجب
///    أن تبقى سليمة في الاتجاهين بلا فيض ولا انقلاب.
void main() {
  const languages = <String>['ar', 'en', 'fr', 'es'];
  final arabic = RegExp(r'[\u0600-\u06FF]');

  /// كل مفاتيح المعجم التي مصدرها نص عربي.
  List<String> arabicKeys() {
    final keys = <String>{};
    for (final code in ['en', 'fr', 'es']) {
      keys.addAll(AppStrings.catalog[code]?.keys ?? const <String>[]);
    }
    return keys.where(arabic.hasMatch).toList()..sort();
  }

  /// أطول النصوص في المعجم — أسوأ حالة للفيض في كل لغة.
  List<String> longestKeys(int count) {
    final keys = arabicKeys()
      ..sort((a, b) => b.length.compareTo(a.length));
    return keys.take(count).toList();
  }

  group('تغطية المعجم: لا نص عربي يظهر في لغة أجنبية', () {
    for (final code in ['en', 'fr', 'es']) {
      test('اللغة $code: كل مفتاح مترجم بلا حروف عربية', () {
        final strings = AppStrings.forLanguageCode(code);
        final untranslated = <String>[];
        final empty = <String>[];
        for (final key in arabicKeys()) {
          final value = strings.text(key);
          if (value.trim().isEmpty) {
            empty.add(key);
          } else if (arabic.hasMatch(value)) {
            untranslated.add(key);
          }
        }
        expect(
          untranslated,
          isEmpty,
          reason:
              'هذه المفاتيح تسقط إلى العربية في اللغة $code، فيرى المستخدم '
              'نصاً عربياً في وسط الواجهة: $untranslated',
        );
        expect(
          empty,
          isEmpty,
          reason: 'هذه المفاتيح لها قيمة فارغة في اللغة $code: $empty',
        );
      });
    }

    test('المفاتيح ذات المتغيّرات تحتفظ بموضع الاستبدال في اللغات الثلاث', () {
      // لو حُذف {name} من ترجمة، بقي النص بلا اسم اللاعب — عطل صامت لا
      // يكشفه أي فحص آخر.
      final placeholder = RegExp(r'\{(\w+)\}');
      final problems = <String>[];
      for (final key in arabicKeys()) {
        final source = placeholder.allMatches(key).map((m) => m.group(1)).toSet();
        if (source.isEmpty) continue;
        for (final code in ['en', 'fr', 'es']) {
          final value = AppStrings.forLanguageCode(code).text(key);
          final translated =
              placeholder.allMatches(value).map((m) => m.group(1)).toSet();
          if (!translated.containsAll(source)) {
            problems.add('$code: «$key» فقدت ${source.difference(translated)}');
          }
        }
      }
      expect(problems, isEmpty, reason: problems.join('\n'));
    });

    test('كل قاموس في strings/ مُنشَر فعلاً في المعجم', () {
      // **العطل الذي وُلد منه هذا الفحص:** كُتب `englishBlockDuration`
      // و`spanishBlockDuration`، واستُوردا في `app_strings.dart`، **ونُسي
      // نشرهما** في `_catalog`. فسقطت ١١ عبارة إلى العربية في الإنجليزية
      // والإسبانية — **ولم يكشفها الفحص أعلاه**: فهو يمرّ على مفاتيح
      // المعجم، ومفتاح لم يُنشَر أصلاً ليس في المعجم فيراه سليماً.
      //
      // **ويقارن الأسماء لا المفاتيح، عن قصد.** قراءة المفاتيح من المصدر
      // تُنتج إنذارات كاذبة: في `french.dart` مفاتيح مبنيّة من نصّين
      // متجاورين على سطرين (`'الجزء الأول\n'` ثم `'الجزء الثاني':`)، وDart
      // يدمجهما وقت الترجمة فالخريطة سليمة، لكن قارئاً ساذجاً يقرأ النصّ
      // الثاني وحده فيظنّ المفتاح ناقصاً. أما اسم الخريطة فسطر واحد لا
      // يلتبس — وهو **موضع العطل الحقيقي**: خريطة لم تُنشَر قطّ.
      final strings = Directory('lib/src/core/l10n/strings');
      final central = File('lib/src/core/l10n/app_strings.dart');
      expect(
        strings.existsSync() && central.existsSync(),
        isTrue,
        reason: 'لم يُعثر على ${strings.absolute.path} أو على '
            '${central.absolute.path} — الفحص يعتمد على مسارات نسبية من جذر '
            'الحزمة، فيُشغَّل من جذر الحزمة.',
      );

      const prefixToLanguage = <String, String>{
        'english': 'en',
        'french': 'fr',
        'spanish': 'es',
      };
      final declaration = RegExp(r'^const (\w+) = \{');
      final spread = RegExp(r'\.\.\.(\w+),');
      final catalogBlock = RegExp(r"^\s*'(en|fr|es)': \{");

      /// اسم الخريطة ⇒ اسم ملفها — للتقرير عند السقوط.
      final declared = <String, String>{};
      for (final entity in strings.listSync()) {
        if (entity is! File || !entity.path.endsWith('.dart')) continue;
        final fileName = entity.uri.pathSegments.last;
        for (final line in entity.readAsLinesSync()) {
          final match = declaration.firstMatch(line);
          if (match == null) continue;
          final map = match.group(1)!;
          // خرائط اللغات وحدها. وقوائم مفاتيح المصدر (`…ArKeys`) ليست
          // قواميس، ولا انتشار لها.
          if (!prefixToLanguage.keys.any(map.startsWith)) continue;
          declared[map] = fileName;
        }
      }

      /// خريطة ⇒ اللغة التي نُشِرت فيها.
      final published = <String, String>{};
      final misplaced = <String>[];
      String? block;
      for (final line in central.readAsLinesSync()) {
        final blockMatch = catalogBlock.firstMatch(line);
        if (blockMatch != null) {
          block = blockMatch.group(1);
          continue;
        }
        for (final match in spread.allMatches(line)) {
          final map = match.group(1)!;
          published[map] = block ?? '؟';
          for (final entry in prefixToLanguage.entries) {
            if (map.startsWith(entry.key) && block != entry.value) {
              misplaced.add('$map في قائمة «$block» (المتوقّع «${entry.value}»)');
            }
          }
        }
      }

      final unpublished = declared.keys
          .where((map) => !published.containsKey(map))
          .toList()
        ..sort();

      expect(
        declared,
        isNotEmpty,
        reason: 'لم تُقرأ أي خريطة لغة — الفحص لا يحرس شيئاً.',
      );
      expect(
        unpublished,
        isEmpty,
        reason: 'هذه القواميس مُعلَنة في `strings/` ولا انتشار لها في '
            '`AppStrings._catalog`، فكل مفاتيحها تسقط إلى العربية عند '
            'المستخدم الأجنبي. أضف `...<الاسم>,` إلى قائمة لغتها:\n'
            '${unpublished.map((map) => '  $map  (${declared[map]})').join('\n')}',
      );
      expect(
        misplaced,
        isEmpty,
        reason: 'قاموس نُشِر في قائمة لغة أخرى — فيقرأ المستخدم ترجمة '
            'بلغته في موضع لغيره:\n${misplaced.join('\n')}',
      );
    });
  });

  group('التخطيط في اللغات الأربع عند أضيق عرض', () {
    /// 320 بكسل: أضيق شاشة شائعة، وهي التي تُظهر الفيض أولاً.
    Widget harness(String code, Widget child) {
      return MaterialApp(
        theme: GamePlanetTheme.dark,
        debugShowCheckedModeBanner: false,
        home: Directionality(
          textDirection:
              code == 'ar' ? TextDirection.rtl : TextDirection.ltr,
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: 320,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: Builder(
                    builder: (context) => child,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    for (final code in languages) {
      testWidgets('اللغة $code: أطول النصوص لا تُنتج فيضاً', (tester) async {
        final strings = AppStrings.forLanguageCode(code);
        final longest = longestKeys(8);

        await tester.pumpWidget(
          harness(
            code,
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // الترويسة البارزة: اسم لاعب طويل جداً + حالة.
                GpHeroHeader(
                  title: strings.text(longest[0]),
                  subtitle: strings.text(longest[1]),
                  leading: const CircleAvatar(child: Text('G')),
                  trailing: GpStatusPill(
                    label: strings.text(longest[2]),
                    compact: true,
                  ),
                ),
                const SizedBox(height: 12),
                // ترويسة قسم + شارة طويلة بجانبها.
                GpSectionHeader(
                  title: strings.text(longest[3]),
                  subtitle: strings.text(longest[4]),
                  trailing: GpStatusPill(
                    label: strings.text(longest[5]),
                    compact: true,
                  ),
                ),
                const SizedBox(height: 12),
                // بلاطة إجراء: عنوان طويل + عنوان فرعي طويل.
                GpActionTile(
                  icon: Icons.headset_mic_outlined,
                  title: strings.text(longest[6]),
                  subtitle: strings.text(longest[7]),
                  onPressed: () {},
                ),
                const SizedBox(height: 12),
                // حالة فارغة بنص طويل وزر.
                GpEmptyState(
                  icon: Icons.forum_outlined,
                  title: strings.text(longest[0]),
                  message: strings.text(longest[3]),
                  action: FilledButton(
                    onPressed: () {},
                    child: Text(strings.text(longest[1])),
                  ),
                ),
              ],
            ),
          ),
        );

        // أي RenderFlex overflow يُبلَّغ كاستثناء هنا. هذا هو الفحص الذي
        // يكشف أن الترجمة الفرنسية أطول من أن تسع في البلاطة.
        expect(
          tester.takeException(),
          isNull,
          reason:
              'اللغة $code أظهرت فيضاً في التخطيط عند عرض 320 بكسل. '
              'التصميم يجب أن يتحمّل أطول نص حقيقي في كل لغة.',
        );
      });

      testWidgets('اللغة $code: الترويسة تُعلن اسماً واحداً فقط', (tester) async {
        final strings = AppStrings.forLanguageCode(code);
        final longest = longestKeys(3);

        await tester.pumpWidget(
          harness(
            code,
            GpActionTile(
              icon: Icons.groups_outlined,
              title: strings.text(longest[0]),
              subtitle: strings.text(longest[1]),
              onPressed: () {},
            ),
          ),
        );

        // ضمان أن الترجمة الأطول لم تكسر عقد «الإعلان مرة واحدة».
        final semantics = tester.getSemantics(find.byType(GpActionTile));
        expect(semantics.label, strings.text(longest[0]));
        expect(semantics, isSemantics(isButton: true, hasTapAction: true));
      });
    }
  });
}
