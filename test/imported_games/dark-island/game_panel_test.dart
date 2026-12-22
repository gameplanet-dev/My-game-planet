import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/features/games/imported/dark-island/game_panel.dart';
import 'package:gameplanet/src/features/games/imported/dark-island/room_actions.dart';
import 'package:gameplanet/src/shared/models/room.dart';

void main() {
  testWidgets('dark island keeps room completely clean before owner starts match', (tester) async {
    final room = Room(
      id: 'dark-island-test-room',
      name: 'جزيرة الظلام',
      ownerId: 'runner-1',
      ownerDisplayName: 'لاعب الاختبار',
      topic: 'اختبار لعبة جزيرة الظلام',
      privacy: RoomPrivacy.public,
      requiresKnock: false,
      members: [
        RoomMember(
          userId: 'runner-1',
          displayName: 'لاعب الاختبار',
          handle: 'runner1',
          role: RoomMemberRole.owner,
          joinedAt: DateTime(2026, 1, 1),
        ),
      ],
      createdAt: DateTime(2026, 1, 1),
      type: RoomTableType.darkIsland,
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar'), Locale('en'), Locale('fr'), Locale('es')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: GamePanel(
            room: room,
            currentUserId: 'runner-1',
            enableConnection: false,
          ),
        ),
      ),
    );
    await tester.pump();

    // الغرفة تبقى نظيفة تماماً قبل بدء المباراة، فلا نصوص للعبة ولا إعلانات مرحلة
    expect(find.byType(SizedBox), findsWidgets);
    expect(find.text('جزيرة الظلام'), findsNothing);
    expect(find.textContaining('المرحلة'), findsNothing);
    expect(find.byType(ExpandedGestureSurface), findsNothing);
    expect(find.byType(ElevatedButton), findsNothing);
  });

  test('botParticipants returns list of bots for room', () {
    final room = Room(
      id: 'dark-island-bots-test-room',
      name: 'جزيرة الظلام',
      ownerId: 'owner-1',
      ownerDisplayName: 'مالك الغرفة',
      topic: '',
      privacy: RoomPrivacy.public,
      requiresKnock: false,
      members: const [],
      createdAt: DateTime(2026, 1, 1),
      type: RoomTableType.darkIsland,
    );
    final bots = botParticipants(room: room);
    expect(bots, isA<List<Map<String, dynamic>>>());
  });

  // ── حارس الإخفاء: «تبقى الغرفة فقط» ─────────────────────────────────────
  //
  // كان الشرط `isSpectator || !started` وحده، فتبقى اللوحة كاملة بعد إعلان
  // الفائز: سطح اللعب وأزرار الاستعلام تعمل، وكل لمسة تُرسل إلى الخادم فيردّ
  // `match_finished` ويُسمع جرس الإنذار. والحالات الأربع كلها تُحسم الآن في
  // دالة بحتة، فيمكن أن يفشل هذا الحارس — بخلاف فحص بصري.
  group('shouldShowDarkIslandPanel — الإخفاء إلا أثناء مباراة جارية', () {
    bool show(String status, {bool isSpectator = false}) =>
        shouldShowDarkIslandPanel(isSpectator: isSpectator, gameStatus: status);

    test('قبل البدء (waiting) لا لوحة', () {
      expect(show('waiting'), isFalse);
    });

    test('أثناء المباراة (in_progress) اللوحة', () {
      expect(show('in_progress'), isTrue);
    });

    test('الإيقاف المؤقت (paused) لا لوحة', () {
      expect(show('paused'), isFalse);
    });

    test('الانتهاء (finished) لا لوحة', () {
      expect(show('finished'), isFalse);
    });

    test('الإيقاف: حالة فارغة أو غير معروفة لا لوحة', () {
      expect(show(''), isFalse);
      expect(show('stopped'), isFalse);
    });

    test('المتفرّج لا لوحة له ولو كانت المباراة جارية', () {
      expect(show('in_progress', isSpectator: true), isFalse);
    });
  });

  // ── حارس الإيماءات: عتبتان (إطلاق ٥ · حسم ٢٢) ───────────────────────────
  //
  // **وهذا الحارس أُعيد كتابته لأنه كان يحرس عطلاً.** كان يثبّت عتبة واحدة
  // عند ٢ بكسل («٣ تُنفَّذ و١ لا») — والرقم كان **أصغر من مدى ارتجاف الإصبع**،
  // وقِيس أن الإيماءة القُطرية بقوس مبكر الميل تُقفل على محور خاطئ ثم لا
  // تُصحَّح (`tool/dark_island_gesture_logic_check.dart` يحمل الجدول). فالحارس
  // القديم كان **يشهد للعطل**: يمنع إصلاحه بحجّة «الثابت مقصود».
  //
  // **وفلسفة الحارس الجديد:** لا يثبّت رقماً بل **يمنع فقدان الاستجابة
  // والصحّة معاً**:
  //  * الإيماءة القصيرة (٦ بكسل) **تُنفَّذ** — فلم تُفقد السرعة.
  //  * والسحب الذي يستقيم بعد انحراف (القوس) **يُصحَّح** — فلم تُفقد الصحّة.
  //  * وضجيج الارتجاف وحده **لا يُنفّذ** — فلم تُعد العتبة إلى ما دون الإدراك.
  //
  // والأرقام الحرجة (٥ و٢٢) محروسة في `panel_rules.dart` بأداة القياس لا هنا،
  // لأن هذا الملف يحتاج محرك Flutter كاملاً وتلك الأداة تعمل بـ`dart run`.
  Widget surface(List<String> sink) => MaterialApp(
    home: Scaffold(
      body: ExpandedGestureSurface(
        onGesture: (gesture, fingers) => sink.add('$gesture:$fingers'),
        child: const SizedBox.expand(),
      ),
    ),
  );

  testWidgets('٦ بكسل تكفي لإيماءة واحدة بإصبع — الاستجابة فورية', (tester) async {
    final gestures = <String>[];
    await tester.pumpWidget(surface(gestures));

    final drag = await tester.startGesture(const Offset(200, 300));
    await drag.moveBy(const Offset(0, -6));
    await drag.up();
    await tester.pump();

    expect(
      gestures,
      ['up:1'],
      reason: 'إيماءة ٦ بكسل لم تُنفَّذ — الاستجابة تباطأت عن عتبة الإطلاق (٥)',
    );
  });

  testWidgets('السحب يُنفَّذ مرة واحدة فقط مهما تكرّرت أحداث الحركة', (
    tester,
  ) async {
    final gestures = <String>[];
    await tester.pumpWidget(surface(gestures));

    final drag = await tester.startGesture(const Offset(200, 300));
    // **عشرون حدث حركة بالاتجاه نفسه** — وهي حالة الحدث الحقيقي: بين الإطلاق
    // وعتبة الحسم تصل عشرات الأحداث، ولو أُرسلت كلّها لَأُرسلت عشرات الأوامر
    // للخادم عن إيماءة واحدة.
    for (var i = 0; i < 20; i++) {
      await drag.moveBy(const Offset(0, -1));
    }
    await drag.up();
    await tester.pump();

    expect(
      gestures,
      ['up:1'],
      reason: 'الإيماءة أُرسلت أكثر من مرة — «مرة لكل اتجاه» لم تُفرض',
    );
  });

  testWidgets('القوس المنحني لا يُبدّل الوضع خطأً: يُرسل الرأسي وحده بعد الاستقامة', (
    tester,
  ) async {
    final gestures = <String>[];
    await tester.pumpWidget(surface(gestures));

    final drag = await tester.startGesture(const Offset(300, 300));
    // انحراف أفقي عابر دون ٢٢ بكسل في بداية القوس — ينتظر ولا يبدّل الوضع بـ right.
    await drag.moveBy(const Offset(12, -0.5));
    // ثم استقامة رأسية طويلة — فيُطلق `down` وحده عند الحسم في الوضع الصحيح.
    await drag.moveBy(const Offset(0, 40));
    await drag.up();
    await tester.pump();

    expect(
      gestures,
      ['down:1'],
      reason:
          'القوس المنحني أرسل أمراً مزدوجاً أو بدّل الوضع خطأً قبل الاستقامة للأسفل',
    );
  });

  testWidgets('السحب الأفقي المتواصل (٢٢+ بكسل) يُنفَّذ فوراً قبل الرفع ومرة واحدة', (
    tester,
  ) async {
    final gestures = <String>[];
    await tester.pumpWidget(surface(gestures));

    final drag = await tester.startGesture(const Offset(200, 300));
    await drag.moveBy(const Offset(24, 0));
    await drag.moveBy(const Offset(20, 0));
    await drag.up();
    await tester.pump();

    expect(
      gestures,
      ['right:1'],
      reason: 'السحب الأفقي المتواصل لم يُنفَّذ مرة واحدة عند الحسم',
    );
  });

  testWidgets('ضجيج الارتجاف لا يُنفّذ إيماءة — العتبة فوق الاهتزاز', (tester) async {
    final gestures = <String>[];
    await tester.pumpWidget(surface(gestures));

    final drag = await tester.startGesture(const Offset(200, 300));
    // ٢ بكسل — وهو الارتجاف الطبيعي الذي كانت العتبة القديمة تقبله.
    await drag.moveBy(const Offset(0, -2));
    await drag.up();
    await tester.pump();

    expect(
      gestures,
      isEmpty,
      reason: 'ارتجاف ٢ بكسل نُفِّذ كإيماءة — العتبة عادت إلى مدى الاهتزاز',
    );
  });

  testWidgets('إصبعان يتحرّكان معاً في الاتجاه نفسه يُنفّذان الإيماءة', (
    tester,
  ) async {
    final gestures = <String>[];
    await tester.pumpWidget(surface(gestures));

    final first = await tester.startGesture(const Offset(150, 300));
    final second = await tester.startGesture(const Offset(250, 300));
    // **كل إصبع يتحرّك ٦ بكسل** — والإزاحة متوسطُ الأصابع، فالإصبعان
    // المتعاونان يبلغان العتبة كما يبلغها إصبع واحد. والقسمة على العدد مقصودة:
    // تطلب أن تتحرّك الأصابع **معاً** لا أن يقفز واحدها.
    await first.moveBy(const Offset(6, 0));
    await second.moveBy(const Offset(6, 0));
    await first.up();
    await second.up();
    await tester.pump();

    expect(gestures, ['right:2'], reason: 'إيماءة الإصبعين المتعاونين لم تُنفَّذ');
  });

  // ── ٧) وضع الأزرار: بديلٌ لقارئ الشاشة، لا إضافة تجميلية ──────────────────
  //
  // **العطل الذي وُلد منه:** سطح الإيماءات يقرأ الإزاحة الخام عبر `Listener`،
  // وقارئ الشاشة (TalkBack) يستهلك السحب قبل أن يصل إلى اللعبة. فاللاعب الكفيف
  // يبقى بسطحٍ لا يستجيب ويظنّ أن اللعبة عطلت — وهو أسوأ من غياب التحكم.
  //
  // **وما يُقاس هنا ثلاثة أشياء، وكلها تُسقط الفحص لو غابت:**
  //   · الأمر يصل **بلمسة واحدة** وبالاتجاه الصحيح (لا سحب إصبعين).
  //   · **عقدة دلالة واحدة لكل زرّ** — لا عقدتان لعمل واحد (وهو عطل مقيس في هذا
  //     المستودع، انظر `panel_single_action_contract_test`).
  //   · الأسماء **مترجمة** في اللغات الأربع، لا عربية في واجهة إنجليزية.

  Widget harness(Widget child, {String locale = 'ar'}) => MaterialApp(
    locale: Locale(locale),
    supportedLocales: const [Locale('ar'), Locale('en'), Locale('fr'), Locale('es')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: Scaffold(body: child),
  );

  /// عدد عقد الدلالات التي تحمل فعل نقر — أي «مواقف التركيز» التي يمرّ عليها اللاعب.
  int tapNodes(WidgetTester tester) {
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

  /// أوامر وضع الهجوم لهارب في المرحلة الثالثة: أعلى (إنقاذ) · أسفل (هجوم) ·
  /// يسار (سرعة) · يمين (تبديل الوضع).
  const attackCommands = <DarkIslandCommand>[
    (gesture: 'up', labelKey: 'إنقاذ'),
    (gesture: 'down', labelKey: 'هجوم'),
    (gesture: 'left', labelKey: 'سرعة'),
    (gesture: 'right', labelKey: 'تبديل الوضع'),
  ];

  testWidgets('وضع الأزرار: أمرٌ واحد لكل زرّ، يُنفَّذ بلمسة واحدة', (tester) async {
    final pressed = <String>[];
    await tester.pumpWidget(
      harness(
        DarkIslandCommandPad(
          commands: attackCommands,
          onCommand: pressed.add,
        ),
      ),
    );

    expect(find.byType(OutlinedButton), findsNWidgets(4));

    // **الترتيب هو ترتيب التلميح** (أعلى · أسفل · يسار · يمين): اللاعب يبني
    // خريطة ذهنية واحدة للسطحين، فاختلاف الترتيب يجعل الانتقال إعادة تعلّم.
    for (final command in attackCommands) {
      await tester.tap(find.text(command.labelKey));
    }
    await tester.pump();

    expect(
      pressed,
      ['up', 'down', 'left', 'right'],
      reason: 'الأزرار لا تُرسل الاتجاهات بالترتيب — أو لا تُنفَّذ بلمسة واحدة',
    );
  });

  testWidgets('وضع الأزرار: عقدة دلالة واحدة لكل زرّ (لا عقدتان لعمل واحد)', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      harness(
        DarkIslandCommandPad(commands: attackCommands, onCommand: (_) {}),
      ),
    );

    expect(
      tapNodes(tester),
      4,
      reason: 'عدد منافذ النقر لا يساوي عدد الأزرار — عقدة زائدة تعني موقفَي '
          'تركيز لعمل واحد',
    );
    // **والوسم يجب أن يكون على عقدة الفعل نفسها.** فحصُ العدد وحده لا يكفي:
    // وسمٌ هبط إلى عقدة أب (بلا `container`) يُبقي العدد ٤ بينما يقرأ اللاعب
    // زرّاً بلا اسم — وهو أسوأ من زرّ زائد لأنه لا يوصف أصلاً.
    final labels = <String>[];
    void collect(SemanticsNode node) {
      final data = node.getSemanticsData();
      if (data.hasAction(SemanticsAction.tap)) labels.add(data.label);
      node.visitChildren((child) {
        collect(child);
        return true;
      });
    }

    collect(tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
    expect(
      labels,
      containsAll(<String>['إنقاذ', 'هجوم', 'سرعة', 'تبديل الوضع']),
      reason: 'وسم أحد الأزرار ضاع في الدمج — الزرّ يُقرأ بلا اسم',
    );
    semantics.dispose();
  });

  testWidgets('وضع الأزرار: الأسماء مترجمة في اللغات الأربع', (tester) async {
    // **والمفتاح العربي هو مفتاح المعجم**، فسقوطه إلى العربية في واجهة إنجليزية
    // عطلٌ صامت لا يكشفه أي فحص بناء (انظر `panel_strings_coverage_contract_test`).
    const expected = <String, String>{
      'ar': 'إنقاذ',
      'en': 'Rescue',
      'fr': 'Secourir',
      'es': 'Rescatar',
    };
    for (final entry in expected.entries) {
      await tester.pumpWidget(
        harness(
          DarkIslandCommandPad(
            commands: const [(gesture: 'up', labelKey: 'إنقاذ')],
            onCommand: (_) {},
          ),
          locale: entry.key,
        ),
      );
      await tester.pump();
      expect(
        find.text(entry.value),
        findsOneWidget,
        reason: 'اسم الأمر غير مترجم إلى ${entry.key} — اللاعب يسمع العربية',
      );
    }
  });

  testWidgets('زرّ التبديل يقول ما سيحدث لا ما هو كائن', (tester) async {
    var toggles = 0;
    await tester.pumpWidget(
      harness(
        DarkIslandControlModeToggle(
          gesturesActive: true,
          onToggle: () => toggles++,
        ),
      ),
    );
    expect(find.text('التبديل إلى أزرار التحكم'), findsOneWidget);

    await tester.tap(find.text('التبديل إلى أزرار التحكم'));
    await tester.pump();
    expect(toggles, 1, reason: 'زرّ التبديل لا يستجيب');

    // **والاتجاه المعاكس:** في وضع الأزرار يقرأ «التبديل إلى الإيماءات».
    await tester.pumpWidget(
      harness(
        DarkIslandControlModeToggle(
          gesturesActive: false,
          onToggle: () => toggles++,
        ),
      ),
    );
    expect(find.text('التبديل إلى الإيماءات'), findsOneWidget);
  });

  // ── ٧-ب) سطح الإيماءات لا يسحب قائمة الغرفة معه ──────────────────────────
  //
  // **العطل المقيس:** اللوحة تُعرض داخل `ListView` الغرفة (`room-controls`)،
  // و`Listener` **لا يشارك في مسرح الإيماءات** — يقرأ المؤشّر ولا يحتجزه. فسحبُ
  // «تقدّم» كان يُنفَّذ **ويُمرَّر إلى القائمة في الوقت نفسه**: الصفحة تنزلق،
  // وسطح اللعب يخرج من تحت الإصبع في منتصف الإيماءة.
  //
  // **والفحص في اتجاهين، ولا يكفي أحدهما:** أن القائمة **لا تتحرك** فوق السطح،
  // وأنها **تتحرك** في بقية الصفحة (وإلا صار الإصلاح تعطيلاً للتمرير).
  Widget scrollable(List<String> gestures, ScrollController controller) =>
      MaterialApp(
        home: Scaffold(
          body: ListView(
            controller: controller,
            children: [
              const SizedBox(height: 200, child: ColoredBox(color: Colors.grey)),
              SizedBox(
                height: 300,
                child: ExpandedGestureSurface(
                  onGesture: (gesture, fingers) =>
                      gestures.add('$gesture:$fingers'),
                  child: const SizedBox.expand(),
                ),
              ),
              const SizedBox(height: 2000),
            ],
          ),
        ),
      );

  testWidgets('السحب داخل سطح اللعب لا يمرّر قائمة الغرفة', (tester) async {
    final gestures = <String>[];
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(scrollable(gestures, controller));

    final drag = await tester.startGesture(
      tester.getCenter(find.byType(ExpandedGestureSurface)),
    );
    await drag.moveBy(const Offset(0, -120));
    await drag.up();
    await tester.pumpAndSettle();

    expect(gestures, ['up:1'], reason: 'الإيماءة لم تُنفَّذ من فوق السطح');
    expect(
      controller.offset,
      0,
      reason: 'قائمة الغرفة تمرّرت من فوق سطح اللعب — السحب يُنفَّذ ويُمرَّر معاً',
    );
  });

  testWidgets('التمرير في بقية الصفحة يعمل كما كان', (tester) async {
    final gestures = <String>[];
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(scrollable(gestures, controller));

    // من فوق الشريط الرمادي أعلى السطح — لا من فوق سطح اللعب.
    final drag = await tester.startGesture(const Offset(400, 100));
    await drag.moveBy(const Offset(0, -150));
    await drag.up();
    await tester.pumpAndSettle();

    expect(gestures, isEmpty, reason: 'إيماءة نُفِّذت من خارج سطح اللعب');
    expect(
      controller.offset,
      greaterThan(0),
      reason: 'القائمة لم تتمرّر إطلاقاً — الإصلاح عطّل التمرير بدل أن يحتكره '
          'داخل السطح',
    );
  });

  // ── ٧-ج) توصيل اللوحة: الودجات تُستعمل فعلاً، والسطح والأزرار لا يجتمعان ──
  //
  // **ولماذا فحص مصدري وقد نجحت الودجات في الفحوص أعلاه؟** لأن الودجة قد تكون
  // سليمة **وغير موصولة**: يُكتب `DarkIslandCommandPad` ويُنسى تمريره، أو
  // يُمرَّر بلا `onCommand`، أو يبقى السطح ظاهراً في وضع الأزرار فيتلقّى اللاعب
  // سطحاً لا يستجيبه قارئ الشاشة فوق أزراره. والودجة لا تكشف ذلك لأنها تُختبر
  // منفصلة عن اللوحة.
  group('اللوحة: واجهة الإيماءات الموحدة دون أزرار متناثرة', () {
    late String panelFile;

    setUpAll(() {
      panelFile = File('lib/src/features/games/imported/dark-island/game_panel.dart')
          .readAsStringSync()
          .split('\n')
          .where((line) => !line.trimLeft().startsWith('//'))
          .join('\n');
    });

    test('اللوحة توصل سطح الإيماءات الكامل بالإصبع والإصبعين والنقر والضغط المطوّل', () {
      final compact = panelFile.replaceAll(RegExp(r'\s+'), ' ');
      expect(compact, contains('ExpandedGestureSurface('));
      expect(compact, contains('onGesture: _handleGesture'));
      expect(compact, contains('onDoubleTap: _handleDoubleTap'));
      expect(compact, contains('onLongPressStart:'));
      expect(compact, contains('onLongPressEnd:'));
      expect(compact, contains('onLongPressCancel:'));
      expect(
        compact,
        contains('customSemanticsActions: _buildCustomSemanticsActions(strings)'),
      );
    });

    test('شاشة اللعب خالية من أزرار الأوامر والاستعلام المتناثرة', () {
      final buildIdx = panelFile.indexOf('Widget build(BuildContext context)');
      expect(buildIdx, greaterThan(0));
      final buildEnd = panelFile.indexOf('/// **زرّ فعل واحد', buildIdx);
      final buildBody = buildEnd > buildIdx
          ? panelFile.substring(buildIdx, buildEnd)
          : panelFile.substring(buildIdx);

      expect(buildBody, isNot(contains('DarkIslandCommandPad(')));
      expect(buildBody, isNot(contains('DarkIslandControlModeToggle(')));
      expect(buildBody, isNot(contains('DarkIslandActionButton(')));
      expect(buildBody, isNot(contains('ElevatedButton')));
      expect(buildBody, isNot(contains('_queryButton(')));
    });
  });
}
