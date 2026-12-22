import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/features/games/imported/domino/game_panel.dart';
import 'package:gameplanet/src/features/games/imported/domino/room_actions.dart';
import 'package:gameplanet/src/shared/models/room.dart';

/// ── أدوات ──────────────────────────────────────────────────────────────────

const _panelPath = 'lib/src/features/games/imported/domino/game_panel.dart';
const _roomActionsPath =
    'lib/src/features/games/imported/domino/room_actions.dart';

/// المصدر بلا أسطر التعليق، فلا يشهد شرحٌ للسلوك بدل السلوك.
String _code(String source) => source
    .split('\n')
    .where((line) => !line.trimLeft().startsWith('//'))
    .join('\n');

Room _room({String ownerId = 'u1'}) => Room(
  id: 'domino-test-room',
  name: 'غرفة الدومينو',
  ownerId: ownerId,
  ownerDisplayName: 'صاحب الغرفة',
  topic: 'اختبار الدومينو',
  privacy: RoomPrivacy.public,
  requiresKnock: false,
  members: [
    RoomMember(
      userId: ownerId,
      displayName: 'صاحب الغرفة',
      handle: 'owner',
      role: RoomMemberRole.owner,
      joinedAt: DateTime(2026, 1, 1),
    ),
  ],
  createdAt: DateTime(2026, 1, 1),
  type: RoomTableType.domino,
);

Widget _host(Widget child) => ProviderScope(
  child: MaterialApp(
    locale: const Locale('ar'),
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
    home: Scaffold(body: child),
  ),
);

DominoBoardView _board({
  String status = 'in_progress',
  List<DominoTile>? hand,
  int? left = 3,
  int? right = 5,
  String turnPlayerId = 'u1',
  List<String> resultLines = const <String>[],
  void Function(DominoTile tile)? onTileTap,
}) => DominoBoardView(
  status: status,
  players: const [
    DominoPlayerView(id: 'u1', name: 'اللاعب المتواضع', score: 0),
    DominoPlayerView(id: 'u2', name: 'أحمد', score: 50),
  ],
  targetScore: 100,
  hand: hand ?? const [DominoTile(a: 3, b: 1), DominoTile(a: 2, b: 4)],
  leftEnd: left,
  rightEnd: right,
  boneyardCount: 13,
  turnPlayerId: turnPlayerId,
  currentUserId: 'u1',
  resultLines: resultLines,
  onTileTap: onTileTap ?? (_) {},
  onTableTap: () {},
  onPass: () {},
  onSwipe: (_, _) {},
);

void main() {
  // ── القواعد النقية على العميل ────────────────────────────────────────────

  group('مسك القطع', () {
    test('الطرفان المتساويان يعطيان جهتين — والخادم يرفض بلا جهة', () {
      const tile = DominoTile(a: 3, b: 4);
      expect(playableSidesFor(tile, 3, 3), ['left', 'right']);
      expect(playableSidesFor(tile, 3, 6), ['left']);
      expect(playableSidesFor(tile, 6, 4), ['right']);
      expect(playableSidesFor(tile, 6, 6), isEmpty);
    });

    test('الطاولة الفارغة تقبل أي قطعة بجهة واحدة فلا يُسأل اللاعب', () {
      expect(playableSidesFor(const DominoTile(a: 0, b: 0), null, null), ['left']);
      expect(playableSidesFor(const DominoTile(a: 3, b: 5), null, null), ['left']);
    });

    test('قيمة الطرف بعد اللعب هي الرقم الآخر من القطعة', () {
      const tile = DominoTile(a: 3, b: 4);
      expect(endValueAfter(tile, 'left', 3, 5), 4);
      expect(endValueAfter(tile, 'right', 3, 4), 3);
      expect(endValueAfter(tile, 'left', null, 5), isNull);
    });

    test('مجموع نقاط اليد هو مجموع عيون القطع', () {
      expect(
        handPips(const [DominoTile(a: 6, b: 6), DominoTile(a: 1, b: 2)]),
        15,
      );
      expect(handPips(const []), 0);
    });

    test('قراءة القطعة من JSON ترفض الشكل الناقص بلا استثناء', () {
      expect(DominoTile.fromJson({'a': 2, 'b': 5})?.id, '2-5');
      expect(DominoTile.fromJson({'a': '2', 'b': 5}), isNull);
      expect(DominoTile.fromJson(null), isNull);
      expect(DominoTile.listFrom([{'a': 1, 'b': 1}, 'x', null]).length, 1);
    });
  });

  // ── إعدادات البدء ───────────────────────────────────────────────────────

  group('إعدادات البدء', () {
    test('الافتراضي ١٠٠ نقطة مع احتساب الجولة المقفلة وبلا وضع ثلاثي', () {
      final payload = const DominoStartOptions().toPayload();
      expect(payload['targetScore'], 100);
      expect(payload['drawRules'], false);
      expect(payload['blockScoring'], true);
      expect(payload['threePlayerMode'], false);
      expect(payload['startMethod'], 'zero');
    });

    test('المدى المسموح ٥..١٠٠٠ مطابق لحدّي الخادم', () {
      expect(isValidTargetScore(4), isFalse);
      expect(isValidTargetScore(5), isTrue);
      expect(isValidTargetScore(1000), isTrue);
      expect(isValidTargetScore(1001), isFalse);
    });

    test('الوضع الثلاثي وطريقة البداية يصلان في الحمولة', () {
      final options = const DominoStartOptions().copyWith(
        threePlayerMode: true,
        startMethod: 'random',
        targetScore: 250,
      );
      final payload = options.toPayload();
      expect(payload['threePlayerMode'], true);
      expect(payload['startMethod'], 'random');
      expect(payload['targetScore'], 250);
    });
  });

  // ── اللوحة: العرض والدلالات ──────────────────────────────────────────────

  group('لوحة الدومينو', () {
    testWidgets('حالة الانتظار لا تعرض قطعاً ولا طاولة', (tester) async {
      await tester.pumpWidget(_host(_board(status: 'waiting')));
      await tester.pump();

      expect(find.text('بانتظار بدء المباراة'), findsOneWidget);
      expect(find.byType(DominoTileButton), findsNothing);
      expect(find.text('حد الخسارة: 100'), findsNothing);
    });

    testWidgets('القطع تُعرض كأزرار بأرقامها، والنقاط أرقام لا زخرفة', (tester) async {
      await tester.pumpWidget(_host(_board()));
      await tester.pump();

      expect(find.byType(DominoTileButton), findsNWidgets(2));
      expect(find.text('3-1'), findsOneWidget);
      expect(find.text('2-4'), findsOneWidget);
      expect(find.text('اللاعب المتواضع 0'), findsOneWidget);
      expect(find.text('أحمد 50'), findsOneWidget);
      expect(find.text('حد الخسارة: 100'), findsOneWidget);
    });

    testWidgets('نقرة على قطعة تُبلّغ بالقطعة نفسها', (tester) async {
      DominoTile? tapped;
      await tester.pumpWidget(
        _host(_board(onTileTap: (tile) => tapped = tile)),
      );
      await tester.pump();

      await tester.tap(find.byType(DominoTileButton).first);
      await tester.pump();

      expect(tapped?.id, '3-1');
    });

    testWidgets('وسم القطعة عقدة واحدة تحمل الاسم والتلميح والفعل', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_board()));
      await tester.pump();

      final semantics = tester.getSemantics(
        find.byType(DominoTileButton).first,
      );
      expect(semantics.label, contains('3-1'));
      expect(semantics.hint, 'انقر للعبها على الطاولة');
      expect(
        semantics.getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue,
        reason: 'عقدة زرّ بلا فعل نقر: تُقرأ «زرّ» ولا تُضغط',
      );
      handle.dispose();
    });

    testWidgets('طرفا الطاولة يُقرآن في وسم واحد', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_host(_board()));
      await tester.pump();

      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              (widget.properties.label ?? '').contains('اليسار 3'),
        ),
        findsOneWidget,
      );
      handle.dispose();
    });

    // **بلاغ صاحب المشروع:** «عند الخسارة النهائية تختفي النتائج وتسمع
    // الأصوات المناسبة والأرقام تختفي وكأن اللعبة لم تبدأ». فالنهاية يجب أن
    // تُقرأ على الشاشة، لا أن تُسمع فقط ثم تُمحى.
    testWidgets('نتيجة المباراة النهائية تُعرض ككتلة واحدة', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _host(
          _board(
            status: 'finished',
            resultLines: const [
              'انتهت المباراة',
              'الفائز: أحمد',
              'النتيجة: أحمد 30',
            ],
          ),
        ),
      );
      await tester.pump();

      expect(find.text('انتهت المباراة'), findsOneWidget);
      expect(find.text('الفائز: أحمد'), findsOneWidget);
      expect(find.text('النتيجة: أحمد 30'), findsOneWidget);
      // وسم واحد يحمل الأسطر متصلة: النتيجة جملة لا ثلاثة عناصر متجاورة.
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is Semantics &&
              (widget.properties.label ?? '') ==
                  'انتهت المباراة الفائز: أحمد النتيجة: أحمد 30',
        ),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('نتيجة الجولة تبقى معروضة أثناء الجولة التالية', (tester) async {
      await tester.pumpWidget(
        _host(
          _board(
            resultLines: const ['نتيجة الجولة 1: أنهى أحمد الجولة وحصل على 30 نقطة'],
          ),
        ),
      );
      await tester.pump();

      expect(
        find.text('نتيجة الجولة 1: أنهى أحمد الجولة وحصل على 30 نقطة'),
        findsOneWidget,
      );
    });

    // **والحالة قد تعود انتظاراً بعد مغادرة لاعب**، فلا يجوز أن تمحو نتيجةً
    // محفوظة: الشاشة الفارغة تُنكر ما جرى وتُوهم أن المباراة لم تبدأ.
    testWidgets('الانتظار لا يمحو نتيجةً محفوظة', (tester) async {
      await tester.pumpWidget(
        _host(
          _board(
            status: 'waiting',
            resultLines: const ['انتهت المباراة', 'الفائز: أحمد'],
          ),
        ),
      );
      await tester.pump();

      expect(find.text('بانتظار بدء المباراة'), findsOneWidget);
      expect(find.text('انتهت المباراة'), findsOneWidget);
      expect(find.text('الفائز: أحمد'), findsOneWidget);
      expect(find.byType(DominoTileButton), findsNothing);
    });
  });

  // ── اللوحة الحقيقية ──────────────────────────────────────────────────────

  testWidgets('اللوحة الحقيقية تُبنى وتُعلن منطقتها بلا اتصال', (tester) async {
    await tester.pumpWidget(
      _host(
        GamePanel(
          room: _room(),
          currentUserId: 'u1',
          enableConnection: false,
        ),
      ),
    );
    await tester.pump();

    // قبل البدء: لا شيء من اللعبة إلا سطر الانتظار.
    expect(find.text('بانتظار بدء المباراة'), findsOneWidget);
    expect(find.byType(DominoTileButton), findsNothing);
    // ووسم المنطقة موجود ليُعرَف موضع اللعبة في شجرة الدلالات.
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics && widget.properties.label == 'طاولة الدومينو',
      ),
      findsWidgets,
    );
  });

  // ── عقود المصدر ──────────────────────────────────────────────────────────

  group('عقود المصدر', () {
    late String panel;
    late String roomActions;
    setUpAll(() {
      panel = _code(File(_panelPath).readAsStringSync());
      roomActions = _code(File(_roomActionsPath).readAsStringSync());
    });

    test('صوت بدء اللعبة المشترك يُشغَّل على game_started لا صوت خاص', () {
      expect(panel, contains('AppSound.gameStarted'));
      expect(
        panel.contains("case 'game_started':"),
        isTrue,
        reason: 'الحدث السلطوي هو ما يُشغّل الصوت، لا زرّ البدء محلياً',
      );
    });

    test('المتفرّج لا يرسل حركة: البوابة قبل كل إرسال', () {
      expect(
        RegExp('sendMove\\(').allMatches(panel).length,
        greaterThanOrEqualTo(2),
      );
      expect(
        panel.contains("'أنت متفرج ولا تشارك في اللعب'"),
        isTrue,
        reason: 'المتفرّج يجب أن يُقال له السبب لا أن يُسكت',
      );
      expect(panel.contains('_isParticipant'), isTrue);
    });

    // **عقد النتيجة:** النقاط النهائية تُقرأ من الحدث لا من لقطةٍ سبقته،
    // والحسم يُثبَّت على الحدث لا على الحالة التي قد تعود انتظاراً.
    test('النقاط النهائية من حدث match_won لا من لقطة سابقة', () {
      expect(panel, contains('_matchFinished = true'));
      expect(
        panel,
        contains('_matchEndDetail(scores: event[\'scores\'])'),
        reason: 'اللقطة تسبق الحدث، فقراءتها وحدها تعطي نقاط ما قبل الجولة',
      );
      expect(panel, contains('_lastRound = result'));
    });

    test('نتيجة الجولة تُحفظ وتُعرض بالنصّ نفسه الذي يُنطق', () {
      expect(panel, contains('_roundResultText'));
      expect(panel, contains('resultLines: _resultLines'));
      expect(
        panel.contains('roundResult'),
        isTrue,
        reason: 'اللقطة تحمل نتيجة الجولة الأخيرة عند نهاية المباراة',
      );
    });

    test('الرفض يشرح ويقرأ الطاولة في السطر نفسه', () {
      expect(panel, contains('_announceTileRejected'));
      expect(
        panel.contains("'القطعة {tile} لا تُلعب على الطاولة'"),
        isTrue,
        reason: 'الرفض بلا سبب ولا أرقام طاولة لا يُعلّم اللاعب شيئاً',
      );
    });

    // **بعد النهاية لا يجوز أن يُقال «لم تبدأ»:** كان كل مسار يقولها، فيُنكر
    // التطبيق على اللاعب ما سمعه قبل لحظة.
    test('«لم تبدأ المباراة» تُقال في موضع واحد يفرّق المنتهية', () {
      expect(panel, contains('_announceNotRunning'));
      expect(
        RegExp('لم تبدأ المباراة بعد').allMatches(panel).length,
        1,
        reason: 'تكرارها في كل مسار يعني مساراً يُنكر النهاية',
      );
    });

    test('نتيجة المباراة مقترنة بالهوية لا متتالية', () {      expect(panel, contains('AppSound.gameWin'));
      expect(panel, contains('AppSound.gameLoss'));
      expect(
        RegExp(
          'won\\s*\\?[^;]*AppSound\\.gameWin[^;]*AppSound\\.gameLoss',
          dotAll: true,
        ).hasMatch(panel),
        isTrue,
        reason: 'صوتان متتاليان بلا شرط يجعلان الخاسر يسمع صوت الفوز',
      );
    });

    test('كل نافذة منبثقة تمنع الحاجز القابل للرفض', () {
      expect(panel, contains('barrierDismissible: false'));
      expect(roomActions, contains('barrierDismissible: false'));
      expect(roomActions, contains('isDismissible: false'));
    });

    test('إعدادات البدء تُرسل إلى الخادم ولا تُغيّر الحالة محلياً', () {
      expect(roomActions, contains('client.startGame('));
      expect(roomActions, contains('toPayload()'));
      expect(roomActions, contains("'targetScore'"));
      expect(roomActions, contains("'drawRules'"));
      expect(roomActions, contains("'blockScoring'"));
      expect(roomActions, contains("'threePlayerMode'"));
      expect(roomActions, contains("'startMethod'"));
    });

    test('الوضع الثلاثي لا يُفعَّل إلا بثلاثة مشاركين', () {
      expect(roomActions, contains('dominoParticipantCount'));
      expect(
        roomActions.contains(': null'),
        isTrue,
        reason: 'المفتاح يجب أن يُعطَّل — لا يُخفى فقط — عند نقص اللاعبين',
      );
    });

    test('معاملات الإعلان تقبل قيم الأحداث غير النصّية', () {
      // **عطل مقيس:** كانت `Map<String, String>` وقيم الخادم `dynamic`،
      // فالتحويل الضمني يمرّ في التحليل ثم يرمي في التشغيل عند `int`
      // (رقم الجولة، النقاط) — فيسقط الإعلان ويسقط معه الحدث.
      expect(
        RegExp(
          r'void _announceKey\(\s*String key,\s*\[Map<String, Object\?>',
        ).hasMatch(panel),
        isTrue,
        reason: 'تضييق المعاملات إلى String يجعل رقم الجولة والنقاط ترمي',
      );
    });

    test('اللوحة لا تنشئ غلاف غرفة ولا ميكروفوناً بديلاً', () {
      for (final forbidden in ['Scaffold', 'AppBar', 'showModalBottomSheet']) {
        expect(panel.contains(forbidden), isFalse, reason: forbidden);
      }
    });

    // ═══ قرارات ٩ ديسمبر: نظام العقوبة والسحب والتمرير ═══════════════════════
    test('السحب الفاشل ينطق السبب ولا يرسل شيئاً، والتمرير زر حقيقي', () {
      final draw = panel.substring(
        panel.indexOf('void _draw()'),
        panel.indexOf('void _pass()'),
      );
      expect(draw.contains("'action': 'pass'"), isFalse,
          reason: 'السحب لا يمرّر تلقائياً');
      expect(draw, contains("_announceKey('لا يمكنك السحب، مرّر الدور')"));
      // قرار ١٢ ديسمبر: التمرير زر لا إيماءة، وإصبعان لليمين يقرآن الطاولة.
      expect(panel.contains('if (fingers == 2) _pass();'), isFalse);
      expect(panel, contains('onPass: _pass'));
      final pass = panel.substring(panel.indexOf('void _pass()'));
      expect(pass, contains("'action': 'pass'"));
    });

    test('القطعة المسحوبة تُنطق لصاحبها من حدث خاص', () {
      expect(panel, contains("case 'you_drew':"));
      expect(panel, contains("'سحبت القطعة {tile}'"));
    });

    test('نتيجة الجولة تذكر ما أُضيف على اللاعبين، ونهاية المباراة تذكر الخاسر', () {
      expect(panel, contains('_penaltiesText'));
      expect(panel, contains("'أُضيف على {name} {points} نقطة'"));
      expect(panel, contains("'وصل {name} إلى حد الخسارة {limit} وخسر المباراة'"));
      expect(panel, contains("event['loserId']"));
      expect(panel, contains("case 'tie_round':"));
      expect(panel, contains('_announceEmptyTableStart'));
    });

    test('حد الخسارة: خياران سريعان ٥٠ و١٠٠ مع الحقل الحرّ', () {
      final actions = _code(File(_roomActionsPath).readAsStringSync());
      expect(actions, contains('.pop(50)'));
      expect(actions, contains('.pop(100)'));
      expect(actions, contains("'اختيار حد الخسارة: {score}'"));
      expect(actions, contains('isValidTargetScore(parsed)'));
    });

    // ═══ قرار ١٢ ديسمبر: القراءة بإصبعين تقول آخر قطعة لُعبت ═══════════════
    test('إصبعان لليسار أو لليمين ينطقان الطاولة وآخر قطعة لُعبت', () {
      final swipe = panel.substring(
        panel.indexOf('void _onSwipe('),
        panel.indexOf('void _announceNotRunning()'),
      );
      expect(swipe, contains("case 'left':"));
      expect(swipe, contains("case 'right':"));
      expect(swipe, contains('_announceTable();'));
      final table = panel.substring(
        panel.indexOf('void _announceTable()'),
        panel.indexOf('bool _mayAct()'),
      );
      expect(table, contains('آخر قطعة تم لعبها قبلك: {last}'));
      expect(table, contains('_lastPlayedTileId()'));
      // **والنصّ نفسه في القواميس الثلاثة**، وإلا سمِع لاعب الإنجليزية عربية.
      for (final language in ['english', 'french', 'spanish']) {
        final dictionary =
            File('lib/src/core/l10n/strings/$language.dart').readAsStringSync();
        expect(
          dictionary,
          contains(
            "'الطاولة: اليسار {left}، اليمين {right}. في يدك {count} قطعة. المخزون {boneyard}. آخر قطعة تم لعبها قبلك: {last}':",
          ),
          reason: language,
        );
      }
    });
  });
}
