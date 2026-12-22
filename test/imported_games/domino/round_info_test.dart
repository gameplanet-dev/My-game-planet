import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/features/games/imported/domino/round_info.dart';
import 'package:gameplanet/src/shared/models/room.dart';

/// ── لوحة معلومات الجولة (قرار ١٢ ديسمبر) ──────────────────────────────────

const _roundInfoPath =
    'lib/src/features/games/imported/domino/round_info.dart';
const _panelPath = 'lib/src/features/games/imported/domino/game_panel.dart';
const _stringsDir = 'lib/src/core/l10n/strings';

Room _room() => Room(
  id: 'domino-round-info-room',
  name: 'غرفة الدومينو',
  ownerId: 'u1',
  ownerDisplayName: 'صاحب الغرفة',
  topic: 'اختبار معلومات الجولة',
  privacy: RoomPrivacy.public,
  requiresKnock: false,
  members: [
    RoomMember(
      userId: 'u1',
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

/// المصدر بلا أسطر التعليق، فلا يشهد شرحٌ للسلوك بدل السلوك.
String _code(String source) =>
    source.split('\n').where((line) => !line.trimLeft().startsWith('//')).join('\n');

void main() {
  group('عدّ القطع لكل رقم', () {
    test('المزدوجة تُحسب مرة واحدة لا مرتين', () {
      final counts = numberCounts(const [
        RoundTile(a: 6, b: 6),
      ]);
      expect(counts[6], 1, reason: '٦-٦ قطعة واحدة تحمل الرقم ٦');
    });

    test('القطعة العادية تُحسب لرقمَيها', () {
      final counts = numberCounts(const [
        RoundTile(a: 3, b: 5),
      ]);
      expect(counts[3], 1);
      expect(counts[5], 1);
      expect(counts[4], 0);
    });

    test('لا رقم يتجاوز سبع قطع في مجموعة كاملة', () {
      final counts = numberCounts(const [
        RoundTile(a: 0, b: 0),
        RoundTile(a: 0, b: 1),
        RoundTile(a: 0, b: 2),
        RoundTile(a: 0, b: 3),
        RoundTile(a: 0, b: 4),
        RoundTile(a: 0, b: 5),
        RoundTile(a: 0, b: 6),
      ]);
      expect(counts[0], 7);
      expect(counts.reduce((a, b) => a > b ? a : b), 7);
    });
  });

  group('قراءة القطع من اللقطة', () {
    test('القطعة المشوّهة تُهمَل بلا استثناء', () {
      final tiles = RoundTile.listFrom([
        {'a': 1, 'b': 2, 'side': 'left', 'playerId': 'u1'},
        {'a': '1', 'b': 2},
        null,
      ]);
      expect(tiles.length, 1);
      expect(tiles.single.id, '1-2');
      expect(tiles.single.side, 'left');
    });

    test('قطعة بداية الطاولة لا تُحسب قطعةً خرجت', () {
      final snapshot = <String, dynamic>{
        'playedTiles': [
          {'id': '4-4', 'a': 4, 'b': 4, 'side': '', 'playerId': ''},
          {'id': '4-5', 'a': 4, 'b': 5, 'side': 'right', 'playerId': 'u1'},
        ],
        'startTileId': '4-4',
      };
      final played = playedTilesFrom(snapshot);
      expect(played.length, 1);
      expect(played.single.id, '4-5');
      expect(startTileFrom(snapshot)?.id, '4-4');
    });

    test('بلا قطعة بداية تُقرأ كل القطع كما هي', () {
      final snapshot = <String, dynamic>{
        'playedTiles': [
          {'id': '0-1', 'a': 0, 'b': 1, 'side': 'left', 'playerId': 'u2'},
        ],
      };
      expect(playedTilesFrom(snapshot).length, 1);
      expect(startTileFrom(snapshot), isNull);
    });

    test('أعداد الأيدي تُقرأ من handCounts وحدها', () {
      final counts = handCountsFrom(<String, dynamic>{
        'handCounts': {'u1': 4, 'u2': 3},
      });
      expect(counts['u1'], 4);
      expect(counts['u2'], 3);
      expect(handCountsFrom(<String, dynamic>{}), isEmpty);
    });
  });

  group('لوحة معلومات الجولة', () {
    testWidgets('اللوحة تُبنى وتعرض المخزون الخاوي ولا تكتب صفراً', (tester) async {
      await tester.pumpWidget(
        _host(
          DominoRoundInfoSheet(room: _room(), currentUserId: 'u1'),
        ),
      );
      await tester.pump();
      expect(find.text('المخزون خاوي'), findsOneWidget);
      expect(find.text('ما زالت ما خرجت حتى قطعة'), findsWidgets);
      expect(find.text('إغلاق'), findsOneWidget);
      // المخزون الفارغ يُسمّى ولا يُعدّ: لا «المخزون فيه ٠ قطعة».
      expect(find.textContaining('المخزون فيه'), findsNothing);
    });

    testWidgets('زر الدخول يحمل الملخّص وحده ويقول إن تحته تفاصيل', (tester) async {
      await tester.pumpWidget(
        _host(
          DominoRoundInfoEntry(room: _room(), currentUserId: 'u1'),
        ),
      );
      await tester.pump();
      final label = tester.getSemantics(find.byType(DominoRoundInfoEntry));
      expect(label.label, contains('القطع اللي خرجو، 0'));
      expect(label.hint, contains('انقر للتفاصيل'));
      expect(label.flagsCollection.isButton, isTrue);
    });
  });

  group('عقود المصدر', () {
    test('التمرير زر لا إيماءة، والجهتان تقرآن الطاولة', () {
      final panel = _code(File(_panelPath).readAsStringSync());
      expect(panel, contains('onPass: _pass'));
      expect(panel, contains("label: strings.text('تمرير الدور')"));
      expect(panel.contains('if (fingers == 2) _pass();'), isFalse,
          reason: 'التمرير لم يبق إيماءة');
      final swipe = panel.substring(
        panel.indexOf('void _onSwipe('),
        panel.indexOf('void _announceNotRunning()'),
      );
      expect(swipe, contains("case 'left':"));
      expect(swipe, contains("case 'right':"));
      expect(swipe, contains('_announceTable();'));
      final down = swipe.substring(swipe.indexOf("case 'down':"));
      expect(down.contains('if (fingers == 2) _draw();'), isFalse,
          reason: 'السحب بإصبع واحد أو إصبعين');
      expect(down, contains('_draw();'));
    });

    test('نقاط اللاعب تُسمّى نقاط الخسارة', () {
      final panel = _code(File(_panelPath).readAsStringSync());
      expect(panel, contains("'{name}، نقاط الخسارة {score}'"));
      expect(panel.contains("label: strings.text('اللاعبون والنقاط'),"), isTrue);
    });

    test('كل مفتاح في اللوحة مترجم إلى الإنجليزية والفرنسية والإسبانية', () {
      final source = _code(File(_roundInfoPath).readAsStringSync());
      final keys = RegExp(r"text\(\s*'([^']+)'")
          .allMatches(source)
          .map((m) => m.group(1)!)
          .where((k) => k.contains(RegExp(r'[\u0600-\u06FF]')))
          .toSet();
      expect(keys, isNotEmpty);
      // منذ حسم تصادمات المفاتيح (المرحلة الثانية) يعيش كل مفتاح في قاموس
      // متخصص واحد لكل لغة، لا في ملف اللغة العام وحده. العقد: ظهور المفتاح
      // ثلاث مرات على الأقل عبر ملفات strings/ (مرة لكل لغة أجنبية).
      final allStrings = Directory(_stringsDir)
          .listSync()
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))
          .map((f) => f.readAsStringSync())
          .join('\n');
      for (final key in keys) {
        final occurrences = "'$key':".allMatches(allStrings).length;
        expect(occurrences, greaterThanOrEqualTo(3),
            reason: 'en/fr/es: $key ظهر $occurrences مرة');
      }
    });

    test('زر معلومات الجولة لكل لاعب لا للمالك وحده', () {
      final dialogs = _code(
        File(
          'lib/src/features/rooms/presentation/room_detail/room_detail_dialogs.dart',
        ).readAsStringSync(),
      );
      final index = dialogs.indexOf('importedGame!.roundInfoEntry!(');
      expect(index, greaterThan(0), reason: 'الزر غائب عن قائمة الإجراءات');
      final guard = dialogs.substring(index - 200, index);
      expect(guard.contains('if (isOwner'), isFalse,
          reason: 'شرط المالك يخفيه عن بقية اللاعبين والمتفرّجين');
    });

    test('النافذة لا تُغلق بالنقر خارجها', () {
      final source = File(_roundInfoPath).readAsStringSync();
      final sheet = source.substring(
        source.indexOf('Future<void> showGamePlanetRoundInfoSheet'),
      );
      expect(sheet, contains('isDismissible: false'));
      expect(sheet, contains('enableDrag: false'));
    });
  });
}
