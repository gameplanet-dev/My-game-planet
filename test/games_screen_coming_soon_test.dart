// اختبار: الألعاب الموسومة بـ comingSoon لا تطلق مسار إنشاء غرفة.
//
// **الهدف:** التأكد من أن الألعاب غير المتاحة (الدومينو، الشطرنج، لودو)
// لا تفتح شاشة فارغة ولا تحاول إنشاء غرفة عند النقر عليها.
// هذه الألعاب يجب أن تكون معطلة دلالياً وتعرض «قريباً».
//
// **ولماذا لم يبقَ الاختبار على محاكاة المنطق؟** لأن النسخة الأولى كانت تحسب
// `isAvailable ? () {} : null` **بنفسها** ثم تؤكّد أن الناتج `null` — أي أنها
// تقيس السطر الذي كتبته لا السطر الذي في الشاشة. ولو عاد أحدهم فربط
// `onPressed: openRooms` بلا شرط، لبقي الاختبار أخضر والمراجع يفتح غرفة
// فارغة. فالنسخة الحالية تبني **الشجرة الحقيقية** ([GamesList]) وتنقر على
// البطاقة فعلاً، وتقيس أثر النقر: هل نودي على مسار الفتح؟
//
// **والفصل الذي جعل ذلك ممكناً:** `GamesList` بلا سقالة ولا توجيه — لأن
// `GamesScreen` تُغلَّف بـ`GamePlanetScaffold` الذي يراقب Firebase والمصادقة
// وزمن الخادم، فبناء الشاشة كاملة في اختبار يستدعي خدمات لا علاقة لها
// بالألعاب ويصير هشّاً بلا مقابل.

import 'dart:ui' show Tristate;

import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';

import 'package:gameplanet/src/features/games/presentation/games_screen.dart';
import 'package:gameplanet/src/shared/models/game_definition.dart';

void main() {
  group('comingSoon games — الفهرس', () {
    test('الشطرنج ولودو موسومة comingSoon، والدومينو لم تبقَ فيه', () {
      final comingSoonIds = gameCatalog
          .where((g) => g.availability == GameAvailability.comingSoon)
          .map((g) => g.id)
          .toList();

      expect(comingSoonIds, containsAll(['chess', 'ludo']));
      // **والدومينو خرجت من هذه القائمة لأنها صارت لعبة حقيقية مستوردة.**
      // وكانت هنا مُثبَّتة، فلو بقي العنصر الاحتياطي لبقيت البطاقة تقول
      // «قريباً» بجانب اللعبة التي تعمل — وهو أسوأ من غيابها.
      expect(
        comingSoonIds,
        isNot(contains('domino')),
        reason: 'الدومينو لعبة متاحة الآن، وإبقاؤها «قريباً» يخبر اللاعب بغير الحق',
      );
    });

    test('لعبة comingSoon بلا roomType — فلا يمكن أن تُنشئ غرفة', () {
      for (final game in gameCatalog) {
        if (game.availability == GameAvailability.comingSoon) {
          expect(
            game.roomType,
            isNull,
            reason: 'اللعبة "${game.id}" موسومة comingSoon لكن لها roomType، '
                'أي أنها قد تُطلق مسار إنشاء غرفة.',
          );
        }
      }
    });

    test('لكل لعبة comingSoon عنوان باللغات الأربع', () {
      const requiredLangs = ['ar', 'en', 'fr', 'es'];

      for (final game in gameCatalog) {
        if (game.availability != GameAvailability.comingSoon) continue;

        for (final lang in requiredLangs) {
          expect(
            game.titleTranslations[lang],
            isNotNull,
            reason: 'اللعبة "${game.id}" بلا عنوان بـ"$lang"',
          );
          expect(
            game.titleTranslations[lang]!.isNotEmpty,
            isTrue,
            reason: 'عنوان اللعبة "${game.id}" بـ"$lang" فارغ',
          );
        }
      }
    });
  });

  group('comingSoon games — الشجرة الحقيقية', () {
    /// يبني القائمة في تطبيق مصغّر بلغة محدَّدة، ويجمع ما يُفتح من الألعاب.
    Future<List<String>> pumpList(
      WidgetTester tester, {
      String languageCode = 'ar',
    }) async {
      final opened = <String>[];
      await tester.pumpWidget(
        MaterialApp(
          locale: Locale(languageCode),
          supportedLocales: const [
            Locale('ar'),
            Locale('en'),
            Locale('fr'),
            Locale('es'),
          ],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: GamesList(onOpen: (game) => opened.add(game.id)),
          ),
        ),
      );
      await tester.pumpAndSettle();
      return opened;
    }

    testWidgets('النقر على لعبة comingSoon لا يفتح شيئاً إطلاقاً', (
      tester,
    ) async {
      final opened = await pumpList(tester);
      final chess = gameCatalog.firstWhere((g) => g.id == 'chess');

      // البطاقة ظاهرة ومقروءة باسمها العربي.
      expect(find.text(chess.titleTranslations['ar']!), findsOneWidget);

      await tester.tap(find.text(chess.titleTranslations['ar']!));
      await tester.pumpAndSettle();

      expect(
        opened,
        isEmpty,
        reason: 'لعبة comingSoon أطلقت مسار الفتح — أي غرفة فارغة يراها المراجع',
      );
    });

    testWidgets('بطاقة comingSoon ليست زرّاً ولا مُفعَّلة في شجرة الدلالة', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpList(tester);
      final chess = gameCatalog.firstWhere((g) => g.id == 'chess');

      final node = tester.getSemantics(
        find.bySemanticsLabel(RegExp(chess.titleTranslations['ar']!)),
      );
      final flags = node.getSemanticsData().flagsCollection;

      expect(
        flags.isButton,
        isNot(Tristate.isTrue),
        reason: 'قارئ الشاشة سيعلنها زرّاً قابلاً للضغط، والضغط لا يفعل شيئاً',
      );
      expect(
        flags.isEnabled,
        isNot(Tristate.isTrue),
        reason: 'البطاقة تُعلن مُفعَّلة وهي غير متاحة',
      );
      expect(
        node.getSemanticsData().label,
        contains('قريباً'),
        reason: 'الحالة يجب أن تُنطق صراحةً: «قريباً»',
      );
      handle.dispose();
    });

    testWidgets('لعبة متاحة تُفعَّل وتُمرّر نفسها لمسار الفتح', (tester) async {
      final opened = await pumpList(tester);
      final available = gameCatalog.firstWhere(
        (g) => g.availability == GameAvailability.available,
      );

      await tester.tap(find.text(available.titleTranslations['ar']!));
      await tester.pumpAndSettle();

      expect(
        opened,
        [available.id],
        reason: 'لعبة متاحة لم تُفتح — الزرّ صار ميتاً في الاتجاه الآخر',
      );
    });

    testWidgets('عبارة «قريباً» مترجمة في اللغات الأربع', (tester) async {
      const expected = {
        'ar': 'قريباً',
        'en': 'Coming soon',
        'fr': 'Bientôt disponible',
        'es': 'Próximamente',
      };

      for (final entry in expected.entries) {
        await pumpList(tester, languageCode: entry.key);
        expect(
          find.text(entry.value),
          findsWidgets,
          reason: 'الحالة «قريباً» لا تظهر بلغة "${entry.key}"',
        );
      }
    });
  });
}
