import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/features/games/imported/imported_game_integration.dart';

String _readSrcWithParts(String path) {
  final main = File(path).readAsStringSync();
  final dir = path.substring(0, path.lastIndexOf('/') + 1);
  final buf = StringBuffer(main);
  for (final m in RegExp("^part '([^']+)';", multiLine: true).allMatches(main)) {
    buf
      ..writeln()
      ..write(File(dir + m.group(1)!).readAsStringSync());
  }
  return buf.toString();
}

/// عقد **«زر واحد لكل عمل»** في لوحة جزيرة الظلام — وأوامر المالك الثلاثة.
///
/// **البلاغ الذي وُلد منه هذا الملف:**
/// «كل حاجة عندها زر خاص بها، لا نريد كل شيء له زرين… هذه مشكلة شائعة».
///
/// **وهو بلاغ صحيح، وقِيس قبل أن يُصلَح:** بُني الشكل المستعمل في اللوحة
/// (`Semantics(button: true, onTap: …)` حول زرّ حقيقي) وقُرئت شجرة الدلالات
/// بـ`SemanticsOwner`، فظهرت **عقدتان بفعل نقر** لعمل واحد — أي أن قارئ
/// الشاشة يقف عند الزرّ **مرّتين**، مرّة على وسم بلا فعل ومرّة على الزرّ.
///
/// **والدرس المنهجي:** الحكم لا يُكتب من التوقّع. `Semantics(container: false)`
/// **لا تدمج** الوسم في عقدة الزرّ (والزرّ نفسه حدُّ دلالات)، فتنشأ عقدة أب
/// مستقلة. وهذا ما لا يُرى بالعين في الكود — يُرى بشجرة الدلالات.
///
/// **والحراسة هنا طبقتان، ولا تكفي إحداهما:**
///
/// 1. **سلوكية (الودجة):** الشكل الصحيح يُنتج عقدة واحدة، والشكل القديم يُنتج
///    عقدتين. فهذه تقيس **النتيجة**، وتسقط لو تغيّر سلوك Flutter.
/// 2. **مصدرية (اللوحة الحقيقية):** كل وسم زرّ في اللوحة يحمل `onTap` يحمل
///    معه `container: true` **و**استثناءً لدلالات الطفل. وهذه تقيس **الملف
///    الفعلي** — لأن الودجة أعلاه تُعيد بناء الشكل ولا تقرأ اللوحة.
///
/// **ويُزيل التعليقات قبل الفحص:** الإصلاح مشروح في تعليق يذكر الشكل القديم
/// بالحرف، فالبحث النصّي الساذج يلتقط **الشرح** لا الكود — وهو فخّ سقط فيه
/// أكثر من حارس في هذا المستودع.
String code(String source) => source
    .split('\n')
    .where((line) => !line.trimLeft().startsWith('//'))
    .join('\n');

const _panelPath =
    'lib/src/features/games/imported/dark-island/game_panel.dart';
const _clientPath =
    'lib/src/features/games/imported/dark-island/game_live_client.dart';
const _roomActionsPath =
    'lib/src/features/games/imported/dark-island/room_actions.dart';
const _registryPath =
    'lib/src/features/games/imported/imported_games_registry.dart';
const _matchPath =
    'agora_token_worker/src/imported_games/dark-island/match.js';

/// كتلة `Semantics(` **الأعمق** التي تحتوي كل `button: true` في المصدر.
///
/// **ولماذا الأعمق لا الأول؟** لأن أول `Semantics(` في هذه اللوحة هو **الوسم
/// الحاوي للوحة كلها**، فاستخراجه بموازنة الأقواس يعطي كتلةً من ٢٥٤ سطراً
/// **تبتلع كل الوسوم الداخلية**. وعندها يقرأ الفحص `container: true` من الحاوي
/// و`onTap:` من الزرّ **في كتلتين مختلفتين**، فيشهد للسلامة وهو أعمى.
///
/// **وهذا وقع فعلاً وقِيس:** زُرع العطل (نُزع `container` من زرّ النزول) فمرّ
/// الفحص. ثم أُصلح الاستخراج، فسقط على العطل. **وحراسةٌ تمرّ على عطل مزروع
/// أسوأ من غيابها** — لأنها تُعلن أن الموضع مُحصَّن.
///
/// **و`ExcludeSemantics(` يُقنَّع قبل البحث** لأنه ينتهي بـ`Semantics(` فيُحسب
/// وسمَاً حاوياً، فيختار الفحص كتلةً ليست المقصودة.
List<String> buttonSemanticsBlocks(String source) {
  final masked = source.replaceAll('ExcludeSemantics(', 'MaskedSemantics(');
  final result = <String>[];
  for (final match in RegExp(r'button:\s*true').allMatches(masked)) {
    final position = match.start;
    var searchFrom = position;
    while (searchFrom >= 0) {
      final start = masked.lastIndexOf('Semantics(', searchFrom);
      if (start < 0) break;
      final open = masked.indexOf('(', start);
      var depth = 0;
      var end = -1;
      for (var i = open; i < masked.length; i++) {
        final ch = masked[i];
        if (ch == '(') depth++;
        if (ch == ')') {
          depth--;
          if (depth == 0) {
            end = i;
            break;
          }
        }
      }
      if (end > position) {
        result.add(source.substring(start, end + 1));
        break;
      }
      searchFrom = start - 1;
    }
  }
  return result;
}

void main() {
  // ── ١) سلوكي: العقدة الواحدة ────────────────────────────────────────────
  group('قِيس بشجرة الدلالات: عمل واحد ⇒ منفّذ واحد', () {
    Future<int> tapNodes(WidgetTester tester) async {
      // **كيف نصل إلى شجرة الدلالات بلا عضو مهجور؟**
      // `binding.pipelineOwner` مهجور (`deprecated_member_use`)، والبديل
      // المقترح في نصّ الإهجار — `binding.rootPipelineOwner` — **لا يعمل**:
      // جذره مُنشأ ليدير الشجرة فقط ولا يُسند إليه `rootNode`، فـ
      // `semanticsOwner` عليه **`null`** (قِيس: سقط الفحص بـ«Null check
      // operator used on a null value»).
      // والمسار الصحيح هو ما يستعمله `flutter_test` نفسه: من `renderViews`
      // إلى مالك العرض إلى مالك الدلالات.
      final owner = tester.binding.renderViews.first.owner!.semanticsOwner!;
      var count = 0;
      void walk(SemanticsNode node) {
        if (node.getSemanticsData().hasAction(SemanticsAction.tap)) count++;
        node.visitChildren((child) {
          walk(child);
          return true;
        });
      }

      walk(owner.rootSemanticsNode!);
      return count;
    }

    testWidgets('الشكل القديم (بلا container) يُنتج منفّذين لعمل واحد', (
      WidgetTester tester,
    ) async {
      // **وهذا حارس الإبطال:** لو صار Flutter يدمج الوسم في الزرّ تلقائياً
      // لصار الشكل القديم سليماً — وسقط هذا الاختبار، فعُلم أن الإصلاح لم يعد
      // لازماً بدل أن يبقى حارساً يشهد لعلّة زالت.
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Semantics(
              button: true,
              label: 'QUERY',
              hint: 'double tap',
              onTap: () {},
              child: OutlinedButton(
                onPressed: () {},
                child: const Text('QUERY'),
              ),
            ),
          ),
        ),
      );
      expect(
        await tapNodes(tester),
        2,
        reason: 'تغيّر سلوك Flutter: الوسم بلا `container` صار لا يُنشئ عقدة — '
            'راجع الإصلاح، فقد لا يكون `container` لازماً بعد اليوم',
      );
    });

    testWidgets('الشكل المُصلَح يُنتج منفّذاً واحداً بوسم وتلميح', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Semantics(
              container: true,
              button: true,
              label: 'QUERY',
              hint: 'double tap',
              onTap: () {},
              child: ExcludeSemantics(
                child: OutlinedButton(
                  onPressed: () {},
                  child: const Text('QUERY'),
                ),
              ),
            ),
          ),
        ),
      );
      expect(await tapNodes(tester), 1);

      final owner = tester.binding.renderViews.first.owner!.semanticsOwner!;
      SemanticsNode? target;
      void find(SemanticsNode node) {
        if (target != null) return;
        if (node.getSemanticsData().hasAction(SemanticsAction.tap)) {
          target = node;
          return;
        }
        node.visitChildren((child) {
          find(child);
          return true;
        });
      }

      find(owner.rootSemanticsNode!);
      final data = target!.getSemanticsData();
      expect(data.label, 'QUERY', reason: 'الوسم ضاع في الدمج');
      expect(data.hint, 'double tap', reason: 'التلميح ضاع في الدمج');
      expect(data.flagsCollection.isButton, isTrue);
    });
  });

  // ── ٢) مصدري: اللوحة الحقيقية ───────────────────────────────────────────
  group('اللوحة: كل وسم زرّ له منفّذ واحد', () {
    late String panel;

    setUpAll(() => panel = code(_readSrcWithParts(_panelPath)));

    test('قراءة الوسوم تنجح (الفحص نفسه لا يخضرّ فارغاً)', () {
      // **فحص لا يقرأ مرجعه فحصٌ أعمى.** لو تغيّر اسم `Semantics` لصار
      // الاستخراج فارغاً فيمرّ الفحص التالي بلا أن يفحص شيئاً.
      final buttons = buttonSemanticsBlocks(panel);
      // بقي وسمان بزرّ (نزول الطائرة و DarkIslandActionButton) بعد دمج فكّ قفل الإمداد في سطح الإيماءات الموحد.
      expect(buttons.length, greaterThanOrEqualTo(2), reason: 'لم تُقرأ الوسوم');
      // **وكل `button: true` يجب أن يُقابله وسمٌ مقروء.** ولو أخطأ الاستخراج
      // في تحديد الحاوي الأعمق لَنقص العدد — وفحصٌ بمرجع ناقص **يشهد للسلامة
      // وهو لا يرى** (وهو ما وقع قبل إصلاح الاستخراج: ٣ كتل لـ١٦ وسمَاً).
      final rawCount = RegExp(r'button:\s*true').allMatches(panel).length;
      expect(
        buttons.length,
        rawCount,
        reason:
            'عدد الوسوم المقروءة (${buttons.length}) يخالف عددها في الملف '
            '($rawCount) ⇒ الاستخراج أعمى عن بعضها',
      );
    });

    test('لا وسم زرّ يحمل `onTap` بلا `container` واستثناء للطفل', () {
      final offenders = <String>[];
      for (final block in buttonSemanticsBlocks(panel)) {
        if (!block.contains('onTap:')) continue;
        final hasContainer = RegExp(r'\bcontainer:\s*true').hasMatch(block);
        final excludesChild =
            block.contains('ExcludeSemantics(') ||
                block.contains('excludeFromSemantics: true');
        if (!hasContainer || !excludesChild) {
          offenders.add(
            block.split('\n').first.trim() +
                (hasContainer ? '' : ' [بلا container]') +
                (excludesChild ? '' : ' [بلا استثناء للطفل]'),
          );
        }
      }
      expect(
        offenders,
        isEmpty,
        reason: 'وسم زرّ يُنتج عقدتين ⇒ اللاعب يسمع الزرّ مرّتين: $offenders',
      );
    });
  });

  // ── ٣) أوامر المالك الثلاثة: من الخادم إلى الزرّ ─────────────────────────
  group('أوامر المالك: stop · pause · resume', () {
    test('الخادم يعرف الأوامر الثلاثة ويوزّعها', () {
      final match = File(_matchPath).readAsStringSync();
      for (final type in ['stop_game', 'pause_game', 'resume_game']) {
        expect(
          match.contains('case "$type":'),
          isTrue,
          reason: 'الخادم لا يعرف $type ⇒ زرّ يعمل ولا يفعل شيئاً',
        );
      }
      // **والبوّابة واحدة لا خمس.** حارس الإيقاف المؤقت موضع واحد، فلا يُنسى
      // أمر جديد عند إضافته.
      expect(match.contains('"match_paused"'), isTrue);
      expect(
        match.contains('shiftDeadlines('),
        isTrue,
        reason: 'استئناف بلا زحزحة مواعيد = تأجيل انفجار لا إيقاف',
      );
    });

    test('العميل يُرسل الأوامر بأسمائها نفسها', () {
      final client = code(File(_clientPath).readAsStringSync());
      for (final type in ['stop_game', 'pause_game', 'resume_game']) {
        expect(
          client.contains("_send('$type'"),
          isTrue,
          reason: 'العميل لا يُرسل $type',
        );
      }
      for (final method in ['void stopGame()', 'void pauseGame()', 'void resumeGame()']) {
        expect(client.contains(method), isTrue, reason: 'ناقص $method');
      }
    });

    test('الغرفة تجد الخطّافات الثلاثة (وإلا لم تُعرض الأزرار)', () {
      final room = code(File(_roomActionsPath).readAsStringSync());
      for (final hook in ['void stopGame(', 'void pauseGame(', 'void resumeGame(']) {
        expect(room.contains(hook), isTrue, reason: 'خطّاف ناقص: $hook');
      }
      final registry = code(File(_registryPath).readAsStringSync());
      for (final field in ['stopGame:', 'pauseGame:', 'resumeGame:']) {
        expect(
          registry.contains(field),
          isTrue,
          reason: 'الخطّاف $field غير موصول ⇒ الزرّ لا يُعرض أصلاً',
        );
      }
      // **والخطّاف يُنفّذ أمراً لا يُعلن نجاحاً:** كل واحد يمرّ بالعميل.
      expect(room.contains('.stopGame();'), isTrue);
      expect(room.contains('.pauseGame();'), isTrue);
      expect(room.contains('.resumeGame();'), isTrue);
    });

    test('حالة `paused` تصل من اللقطة إلى نصّ الحالة', () {
      final client = code(File(_clientPath).readAsStringSync());
      expect(
        client.contains("json['paused'] as bool? ?? false"),
        isTrue,
        reason: 'اللقطة لا تقرأ `paused` ⇒ الغرفة تعدّ الموقوفة منتهية',
      );
      expect(
        client.contains("_latest.paused ? 'paused' : 'in_progress'"),
        isTrue,
        reason: 'نصّ الحالة لا يعرف `paused` ⇒ الأزرار تختفي عند الإيقاف',
      );
      final match = File(_matchPath).readAsStringSync();
      expect(
        match.contains('paused: this.game.paused === true,'),
        isTrue,
        reason: 'الخادم لا يُصدّر `paused` في اللقطة',
      );
    });

    test('الإعلانات الثلاثة تُحلّ في اللغات الثلاث ولا تسقط إلى العربية', () {
      // **ولا مفاتيح جديدة:** الثلاثة موجودة أصلاً في معاجم المشروع (اثنان في
      // `rps_match.dart` والثالث في المعجم العام)، والقاعدة أن **المتخصّص لا
      // يُعيد تعريف مفتاح يملكه غيره**. فالمطلوب أنها **تُحلّ** في كل لغة.
      //
      // **ويُقاس الحلّ لا موضع المفتاح.** كان الفحص الأول يبحث عن الثلاثة في
      // `rps_match.dart` وحده فسقط على «تم إنهاء المباراة» — وهو **عطل في
      // الفحص لا في المعجم**: المفتاح مترجم فعلاً في `english.dart`، والبحث
      // بموضع المفتاح يقيس **مكان الكتابة** لا **وصول النصّ إلى اللاعب**.
      // والبحث بالموضع أعمى بطبيعته: ينقل المفتاح إلى معجم آخر فيسقط الفحص
      // بلا أن يفقد اللاعب شيئاً.
      const keys = <String>[
        'تم إيقاف اللعبة مؤقتاً من قبل المالك',
        'تم استئناف اللعبة',
        'تم إنهاء المباراة',
      ];
      final panel = code(File(_panelPath).readAsStringSync());
      for (final key in keys) {
        expect(panel.contains("'$key'"), isTrue, reason: 'لا إعلان للمفتاح «$key»');
      }
      for (final language in ['en', 'fr', 'es']) {
        final strings = AppStrings.forLanguageCode(language);
        for (final key in keys) {
          final value = strings.text(key);
          expect(
            value,
            isNot(equals(key)),
            reason: '«$key» يسقط إلى العربية في $language',
          );
          expect(value.trim(), isNotEmpty);
        }
      }
    });

    test('رمز match_paused له نصّ (لا سقوط إلى «تعذر تنفيذ العملية»)', () {
      final panel = code(File(_panelPath).readAsStringSync());
      expect(
        panel.contains("case 'match_paused':"),
        isTrue,
        reason: 'رمز بلا نصّ = فشل بلا سبب مسموع عند الإيماءة أثناء الإيقاف',
      );
    });

    // ── البوّابة: من «الخطّاف مسجَّل» إلى «الزرّ يظهر فعلاً» ──────────────
    //
    // **ولماذا فحصٌ ثالث بعد فحص التسجيل؟** لأن التسجيل **شرط لازم لا كافٍ**:
    // الشاشة لا تقرأ الخطّاف مباشرةً، بل تمرّ بالبوّابة أدناه. فلو تسجّل
    // الخطّافُ ولم تفتح البوّابة، بقي الكود «صحيحاً» واللاعب بلا زرّ.
    test('البوّابة تفتح لصاحب الغرفة في مباراة موقوفة', () {
      // **وأخطر ما يُحرَس هنا:** `paused` يجب أن تبقى **حالةَ مباراةٍ قائمة**.
      // ولو أُسقطت من `activeStatuses` لَعُدّت المباراة الموقوفة غير جارية ⇒
      // تختفي «إنهاء المباراة» و«إيقاف مؤقت» معاً ⇒ **مباراة موقوفة بلا مفتاح**،
      // ولا سبيل إلى الاستئناف من أي شاشة.
      expect(ImportedGameIntegration.activeStatuses, contains('paused'));
      expect(ImportedGameIntegration.isMatchActive('paused'), isTrue);
      expect(ImportedGameIntegration.isPaused('paused'), isTrue);

      // صاحب الغرفة، مباراة جارية، والخطّافات الثلاثة كما تسجّلها جزيرة الظلام.
      expect(
        ImportedGameIntegration.shouldOfferLiveControls(
          hasStopGame: true,
          isOwner: true,
          isMatchActive: true,
        ),
        isTrue,
        reason: '«إنهاء المباراة» لا يظهر — وهو ما شكا منه المالك',
      );
      expect(
        ImportedGameIntegration.shouldOfferPauseControl(
          hasPauseGame: true,
          hasResumeGame: true,
          isOwner: true,
          isMatchActive: true,
        ),
        isTrue,
        reason: '«إيقاف مؤقت» لا يظهر',
      );
    });

    test('البوّابة تمنع النجاح الكاذب: بلا خطّاف لا زرّ', () {
      // **وهذا هو العطل الذي أُغلق به الباب:** خطّاف فارغ = زرّ «يعمل» ولا
      // يفعل شيئاً ويُعلن نجاحاً. فالغياب يجب أن **يُخفي** الزرّ لا يُظهره.
      expect(
        ImportedGameIntegration.shouldOfferLiveControls(
          hasStopGame: false,
          isOwner: true,
          isMatchActive: true,
        ),
        isFalse,
      );
      // **والنصف لا يكفي:** إيقاف مؤقت بلا استئناف يُجمّد المباراة بلا مخرج.
      expect(
        ImportedGameIntegration.shouldOfferPauseControl(
          hasPauseGame: true,
          hasResumeGame: false,
          isOwner: true,
          isMatchActive: true,
        ),
        isFalse,
      );
      // وغير المالك لا يرى أزرار المباراة الجارية.
      expect(
        ImportedGameIntegration.shouldOfferLiveControls(
          hasStopGame: true,
          isOwner: false,
          isMatchActive: true,
        ),
        isFalse,
      );
      // و«انتهت» و«بالانتظار» ليستا جاريتين.
      expect(ImportedGameIntegration.isMatchActive('finished'), isFalse);
      expect(ImportedGameIntegration.isMatchActive('waiting'), isFalse);
    });
  });
}
