import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/features/games/imported/dark-island/game_live_client.dart';
import 'package:gameplanet/src/features/games/imported/dark-island/game_panel.dart';
import 'package:gameplanet/src/shared/models/room.dart';

Room _makeRoom({
  String id = 'audit-panel-room',
  List<RoomMember> members = const [],
}) => Room(
  id: id,
  name: 'جزيرة الظلام',
  ownerId: 'owner-1',
  ownerDisplayName: 'المالك',
  topic: '',
  privacy: RoomPrivacy.public,
  requiresKnock: false,
  members: members,
  createdAt: DateTime(2026, 1, 1),
  type: RoomTableType.darkIsland,
);

Widget _testApp(Widget child, {String locale = 'ar'}) => MaterialApp(
  locale: Locale(locale),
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
);

String _stripComments(String source) => source
    .replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '')
    .replaceAll(RegExp(r'//[^\n]*'), '');

void main() {
  group('GameLiveClient & DarkIslandSnapshot regressions', () {
    test('DarkIslandSnapshot parses and preserves new audit fields', () {
      final snapshot = DarkIslandSnapshot.fromJson({
        'phase': 3,
        'started': true,
        'paused': false,
        'guardianId': 'owner-1',
        'role': 'runner',
        'region': 'north',
        'distance': 24,
        'direction': 'backward',
        'mode': 'attack',
        'guardianHealth': 2,
        'runnerHealth': 3,
        'runnerCount': 2,
        'attackCooldownMs': 1400,
        'encounterClaim': {'runnerId': 'runner-1', 'expiresAt': 123456},
        'bannedBots': [
          {'id': 'bot_1', 'displayName': 'فهد'},
        ],
      });

      expect(snapshot.guardianId, 'owner-1');
      expect(snapshot.direction, 'backward');
      expect(snapshot.attackCooldownMs, 1400);
      expect(snapshot.encounterClaim?['runnerId'], 'runner-1');
      expect(snapshot.bannedBots.single['id'], 'bot_1');

      final copied = snapshot.copyWith(phase: 4, direction: 'forward');
      expect(copied.phase, 4);
      expect(copied.direction, 'forward');
      expect(copied.guardianId, 'owner-1');
      expect(copied.attackCooldownMs, 1400);
      expect(copied.encounterClaim?['runnerId'], 'runner-1');
      expect(copied.bannedBots.length, 1);
    });

    test('getForRoom refreshes room metadata and disposeForRoom cleans up safely', () {
      const roomId = 'audit-room-refresh-test';
      GameLiveClient.disposeForRoom(roomId);

      final initialRoom = _makeRoom(id: roomId);
      final clientA = GameLiveClient.getForRoom(
        initialRoom,
        currentUserId: 'owner-1',
      );
      expect(clientA.hasSnapshot, isFalse);
      expect(clientA.room.members, isEmpty);

      final updatedMember = RoomMember(
        userId: 'runner-2',
        displayName: 'هارب 2',
        handle: 'runner2',
        role: RoomMemberRole.member,
        joinedAt: DateTime(2026, 1, 2),
      );
      final updatedRoom = _makeRoom(id: roomId, members: [updatedMember]);
      final clientB = GameLiveClient.getForRoom(
        updatedRoom,
        currentUserId: 'owner-1',
      );

      expect(identical(clientA, clientB), isTrue);
      expect(clientB.room.members.map((m) => m.userId), contains('runner-2'));

      GameLiveClient.disposeForRoom(roomId);
    });
  });

  group('ExpandedGestureSurface & Turn button regressions', () {
    testWidgets('ignores accidental 3rd touch so 2-finger drag still succeeds', (
      tester,
    ) async {
      final detected = <(String, int)>[];
      await tester.pumpWidget(
        _testApp(
          SizedBox(
            width: 300,
            height: 300,
            child: ExpandedGestureSurface(
              onGesture: (gesture, fingers) => detected.add((gesture, fingers)),
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );

      final center = tester.getCenter(find.byType(ExpandedGestureSurface));
      final g1 = await tester.startGesture(
        center + const Offset(-20, 40),
        kind: PointerDeviceKind.touch,
      );
      final g2 = await tester.startGesture(
        center + const Offset(20, 40),
        kind: PointerDeviceKind.touch,
      );
      // Accidental 3rd palm/edge touch must not corrupt the 2-finger gesture.
      final g3 = await tester.startGesture(
        center + const Offset(80, 90),
        kind: PointerDeviceKind.touch,
      );

      await g1.moveBy(const Offset(0, -100));
      await g2.moveBy(const Offset(0, -100));
      await g3.moveBy(const Offset(0, 5));

      await g1.up();
      await g2.up();
      await g3.up();
      await tester.pump();

      expect(detected, [('up', 2)]);
    });

    testWidgets('ExpandedGestureSurface handles double-tap and long-press hold/cancel', (
      tester,
    ) async {
      var doubleTapped = 0;
      var longPressStarted = 0;
      var longPressEnded = 0;
      final swipes = <(String, int)>[];

      await tester.pumpWidget(
        _testApp(
          SizedBox(
            width: 300,
            height: 300,
            child: ExpandedGestureSurface(
              onGesture: (g, f) => swipes.add((g, f)),
              onDoubleTap: () => doubleTapped++,
              onLongPressStart: () => longPressStarted++,
              onLongPressEnd: () => longPressEnded++,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );

      final center = tester.getCenter(find.byType(ExpandedGestureSurface));
      await tester.tapAt(center);
      await tester.pump(const Duration(milliseconds: 80));
      await tester.tapAt(center);
      await tester.pump(const Duration(milliseconds: 500));
      expect(doubleTapped, 1);

      final hold = await tester.startGesture(center, kind: PointerDeviceKind.touch);
      await tester.pump(const Duration(milliseconds: 600));
      expect(longPressStarted, 1);
      await hold.up();
      await tester.pump();
      expect(longPressEnded, 1);
      expect(swipes, isEmpty);
    });

    testWidgets('Turn around button translates across all 4 languages with 1 tap node', (
      tester,
    ) async {
      const expected = <String, String>{
        'ar': 'عكس الاتجاه',
        'en': 'Turn around',
        'fr': 'Faire demi-tour',
        'es': 'Darse la vuelta',
      };
      for (final entry in expected.entries) {
        final semantics = tester.ensureSemantics();
        var pressed = false;
        await tester.pumpWidget(
          _testApp(
            DarkIslandActionButton(
              labelKey: 'عكس الاتجاه',
              onPressed: () => pressed = true,
            ),
            locale: entry.key,
          ),
        );
        expect(find.text(entry.value), findsOneWidget);

        final owner = tester.binding.renderViews.first.owner!.semanticsOwner!;
        final tapLabels = <String>[];
        void walk(SemanticsNode node) {
          final data = node.getSemanticsData();
          if (data.hasAction(SemanticsAction.tap)) tapLabels.add(data.label);
          node.visitChildren((child) {
            walk(child);
            return true;
          });
        }

        walk(owner.rootSemanticsNode!);
        expect(tapLabels, [entry.value]);

        await tester.tap(find.text(entry.value));
        await tester.pump();
        expect(pressed, isTrue);
        semantics.dispose();
      }
    });
  });

  group('Source contracts for audit fixes', () {
    test('new UI, HUD, and error localization keys exist in en/fr/es', () {
      const keys = <String>[
        'عكس الاتجاه',
        'انتظر ثانيتين ثم اهجم',
        'تواجه الأمام الآن',
        'تواجه الخلف الآن',
        'انتهى الاشتباك',
        'بدأ الاشتباك مع {runner}، اسحب للأسفل للهجوم',
        'اشتبك الحارس مع {runner}!',
        'الهارب {runner} تلقّى الضربة {strike}',
        'أنقذت {runner} ونقلته إلى المنطقة الآمنة',
        'تم إنقاذ الهارب {runner} إلى المنطقة الآمنة',
        'اختفى {player} لمدة دقيقة',
        'فعّل {player} زيادة السرعة لمدة دقيقتين',
        'اكتمل الحد الأقصى للاعبين في هذه المباراة',
        'هذا التأثير مفعل لديك بالفعل',
        'اضغط مرتين لإلغاء فتح الصندوق',
        'الموقع: المنطقة {region}، {distance} متر، الاتجاه: {direction}',
        'تهدئة الهجوم: {seconds} ثانية',
        'أنت الهارب الوحيد في هذه المرحلة',
        'لا يوجد تأثير مفعّل حالياً',
        'فك قفل صندوق الإمداد',
        'سطح اللعب الكامل بالإيماءات',
        'نجحت الهجمة المضادة! اندفع الحارس 5 أمتار للخلف وانفك الاشتباك',
        'أصابك الهارب! تراجعت 5 أمتار للخلف وانفك الاشتباك',
        'فكّ {runner} الاشتباك بهجمة مضادة!',
        'دليل الإيماءات السريع',
        'نقر مرتين: قراءة الحالة · ضغط مطول: الإمداد أو الدليل',
      ];
      for (final lang in ['en', 'fr', 'es']) {
        final strings = AppStrings.forLanguageCode(lang);
        for (final key in keys) {
          expect(
            strings.text(key),
            isNot(equals(key)),
            reason: 'Missing $lang translation for "$key"',
          );
        }
      }
    });

    test('client, panel, HUD, and audio contracts preserve audit fixes', () {
      final clientSrc = _stripComments(
        File('lib/src/features/games/imported/dark-island/game_live_client.dart')
            .readAsStringSync(),
      );
      expect(clientSrc.contains('?token='), isFalse);
      expect(clientSrc.contains("'Authorization': 'Bearer"), isTrue);
      expect(clientSrc.contains('bool get hasSnapshot'), isTrue);
      expect(clientSrc.contains('void turnForward()'), isTrue);
      expect(clientSrc.contains('void turnBackward()'), isTrue);

      final panelSrc = _stripComments(
        File('lib/src/features/games/imported/dark-island/game_panel.dart')
            .readAsStringSync(),
      );
      expect(panelSrc.contains('Colors.amber'), isFalse);
      expect(panelSrc.contains('_buildCustomSemanticsActions(strings)'), isTrue);
      expect(panelSrc.contains('_handleTwoFingerGesture('), isTrue);
      expect(panelSrc.contains('_handleDoubleTap'), isTrue);
      expect(panelSrc.contains('unawaited(_audioController.stopAirdropTicking());'), isTrue);
      expect(panelSrc.contains("strings.text(_errorText(_lastError!))"), isTrue);
      expect(panelSrc.contains("_mode = 'attack';"), isTrue);
      expect(panelSrc.contains('_dismissResultDialog();'), isTrue);
      expect(panelSrc.contains("case 'turned':"), isTrue);
      expect(panelSrc.contains("case 'engagement_ended':"), isTrue);
      expect(panelSrc.contains("strings.text('عكس الاتجاه')"), isTrue);
      expect(panelSrc.contains("reason == 'counterattack'"), isTrue);
      expect(
        panelSrc.contains("event.data['runnerId'] == widget.currentUserId"),
        isTrue,
      );

      final hudSrc = _stripComments(
        File('lib/src/features/games/imported/dark-island/game_panel_hud.dart')
            .readAsStringSync(),
      );
      expect(hudSrc.contains('Colors.amber'), isFalse);
      expect(hudSrc.contains('gp.isHighContrast'), isTrue);
      expect(hudSrc.contains('TextOverflow.ellipsis'), isTrue);
      expect(hudSrc.contains('_buildSpatialTrack('), isTrue);

      final roomActionsSrc = _stripComments(
        File('lib/src/features/games/imported/dark-island/room_actions.dart')
            .readAsStringSync(),
      );
      expect(roomActionsSrc.contains('client.hasSnapshot'), isTrue);
      expect(roomActionsSrc.contains("dialogStrings.text('إلغاء')"), isTrue);

      final roomDialogsSrc = _stripComments(
        File('lib/src/features/rooms/presentation/room_detail/room_detail_dialogs.dart')
            .readAsStringSync(),
      );
      expect(
        roomDialogsSrc.contains('لا يمكن تغيير وضع المتفرج أثناء المباراة الجارية.'),
        isTrue,
      );
    });
  });
}
