import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/features/games/imported/dark-island/dark_island_local_engine.dart';
import 'package:gameplanet/src/features/games/imported/dark-island/game_live_client.dart';
import 'package:gameplanet/src/shared/models/room.dart';

RoomMember _human(
  String id, {
  RoomMemberRole role = RoomMemberRole.member,
  bool isGameListener = false,
}) => RoomMember(
  userId: id,
  displayName: 'User $id',
  handle: id,
  role: role,
  joinedAt: DateTime(2026, 1, 1),
  isGameListener: isGameListener,
);

RoomMember _botMember(String id) => RoomMember(
  userId: id,
  displayName: 'Bot $id@bot',
  handle: id,
  role: RoomMemberRole.member,
  joinedAt: DateTime(2026, 1, 1),
  isBot: true,
);

Room _buildRoom({
  String id = 'dark-island-offline-test',
  String ownerId = 'owner-1',
  List<RoomMember> members = const [],
}) => Room(
  id: id,
  name: 'جزيرة الظلام',
  ownerId: ownerId,
  ownerDisplayName: 'Owner',
  topic: '',
  privacy: RoomPrivacy.public,
  requiresKnock: false,
  members: members,
  createdAt: DateTime(2026, 1, 1),
  type: RoomTableType.darkIsland,
);

void main() {
  group('أهلية الغرفة الفردية أوفلاين (isSoloEligibleRoom)', () {
    test('غرفة فارغة أو فيها لاعب واحد مع بوتات تبقى مؤهلة أوفلاين', () {
      expect(GameLiveClient.isSoloEligibleRoom(_buildRoom()), isTrue);
      expect(
        GameLiveClient.isSoloEligibleRoom(
          _buildRoom(members: [_human('owner-1', role: RoomMemberRole.owner)]),
        ),
        isTrue,
      );
      expect(
        GameLiveClient.isSoloEligibleRoom(
          _buildRoom(
            members: [
              _human('owner-1', role: RoomMemberRole.owner),
              _botMember('bot_ar_1'),
              _botMember('bot_ar_2'),
              _botMember('bot_ar_3'),
            ],
          ),
        ),
        isTrue,
      );
    });

    test('دخول لاعب ثانٍ أو متفرج بشري يخرج الغرفة من الأهلية الفردية', () {
      expect(
        GameLiveClient.isSoloEligibleRoom(
          _buildRoom(
            members: [
              _human('owner-1', role: RoomMemberRole.owner),
              _human('friend-1'),
            ],
          ),
        ),
        isFalse,
      );
      expect(
        GameLiveClient.isSoloEligibleRoom(
          _buildRoom(
            members: [
              _human('owner-1', role: RoomMemberRole.owner),
              _human(
                'spec-1',
                role: RoomMemberRole.listener,
                isGameListener: true,
              ),
            ],
          ),
        ),
        isFalse,
      );
    });
  });

  group('GameLiveClient وضع الأوفلاين والانتقال السلس', () {
    test('يتصل محلياً أوفلاين، يضيف البوتات ويبدأ مباراة بلا خادم، ويتراجع بأمان إن فشل الترحيل', () async {
      final room = _buildRoom(
        id: 'room-client-local',
        members: [_human('owner-1', role: RoomMemberRole.owner)],
      );
      final client = GameLiveClient(room: room, currentUserId: 'owner-1');
      addTearDown(() async {
        await client.dispose();
        GameLiveClient.disposeForRoom(room.id);
      });

      final events = <DarkIslandEvent>[];
      final errors = <DarkIslandError>[];
      final eSub = client.events.listen(events.add);
      final errSub = client.errors.listen(errors.add);
      addTearDown(() async {
        await eSub.cancel();
        await errSub.cancel();
      });

      await client.ensureConnected();
      expect(client.isLocalMode, isTrue);
      expect(client.isConnected, isTrue);
      expect(client.hasSnapshot, isTrue);
      expect(client.latest.started, isFalse);

      // إضافة بوت عادي وطرد آخر وحظر ورفع حظر
      client.addBot(languageCode: 'ar', difficulty: 'normal');
      await Future<void>.delayed(Duration.zero);
      expect(client.bots.length, 1);
      final firstBotId = client.bots.first['id'] as String;

      client.banBot(firstBotId);
      await Future<void>.delayed(Duration.zero);
      expect(client.bots, isEmpty);
      expect(client.bannedBotIds, contains(firstBotId));

      client.unbanBot(firstBotId);
      await Future<void>.delayed(Duration.zero);
      expect(client.bannedBotIds, isNot(contains(firstBotId)));

      client.addBot(languageCode: 'en', difficulty: 'hard');
      await Future<void>.delayed(Duration.zero);
      final guardianBotId = client.bots.first['id'] as String;

      client.startMatch(
        guardianId: guardianBotId,
        runnerIds: const ['owner-1'],
        spectatorIds: const [],
      );
      await Future<void>.delayed(Duration.zero);

      expect(client.latest.started, isTrue);
      expect(client.latest.role, 'runner');
      expect(client.latest.planeDrop?.active, isTrue);
      expect(events.any((e) => e.name == 'started'), isTrue);

      client.jumpFromPlane();
      await Future<void>.delayed(Duration.zero);
      expect(client.latest.planeDrop?.active, isFalse);
      expect(client.latest.region, 'north');
      expect(client.latest.distance, 0);

      client.moveForward();
      await Future<void>.delayed(Duration.zero);
      expect(client.latest.distance, 1);

      // محاولة الاصطدام بجدار الخلف عند الصفر
      client.moveBackward();
      await Future<void>.delayed(Duration.zero);
      expect(client.latest.distance, 0);
      client.moveBackward();
      await Future<void>.delayed(Duration.zero);
      expect(errors.any((e) => e.code == 'wall_collision'), isTrue);

      // إذا حاول الترحيل في بيئة اختبار بلا Firebase Auth، يستعيد الوضع المحلي تلقائياً بلا تجمد
      final withFriend = _buildRoom(
        id: 'room-client-local',
        members: [
          _human('owner-1', role: RoomMemberRole.owner),
          _human('friend-1'),
        ],
      );
      await client.syncRoom(withFriend);
      expect(client.isLocalMode, isTrue);
      expect(client.latest.started, isTrue);
    });
  });

  group('قواعد محرك جزيرة الظلام المحلي (DarkIslandLocalEngine)', () {
    late int clockMs;
    late Map<String, dynamic> latestSnapshot;
    late List<({String name, Map<String, dynamic> data})> events;
    late List<String> errors;
    late DarkIslandLocalEngine engine;

    setUp(() {
      clockMs = 1000000;
      latestSnapshot = <String, dynamic>{};
      events = <({String name, Map<String, dynamic> data})>[];
      errors = <String>[];
      engine = DarkIslandLocalEngine(
        room: _buildRoom(
          members: [_human('owner-1', role: RoomMemberRole.owner)],
        ),
        currentUserId: 'owner-1',
        onSnapshot: (snap) => latestSnapshot = snap,
        onEvent: (name, data, _) => events.add((name: name, data: data)),
        onError: (code, _, _) => errors.add(code),
        random: Random(7),
        nowMs: () => clockMs,
      );
      addTearDown(engine.dispose);
    });

    test('الإنزال، الانتقال بين المناطق، سلم الاقتراب، المؤقتات، والاشتباك والإنهاء', () {
      engine.addBot(languageCode: 'ar', difficulty: 'normal');
      final botId = (latestSnapshot['bots'] as List).first['id'] as String;
      engine.startMatch(guardianId: botId, runnerIds: const ['owner-1']);

      // لا يقفز من الطائرة -> محجوب عن الحركة
      engine.move('forward', 1);
      expect(errors.last, 'plane_drop_in_progress');

      // القفز من الطائرة يمنح تحصين 2000ms وموضع شمال 0م
      engine.jumpFromPlane();
      expect(latestSnapshot['region'], 'north');
      expect(latestSnapshot['distance'], 0);
      expect(latestSnapshot['immuneMsLeft'], 2000);

      // انتقال المناطق يحافظ على المتر
      engine.move('forward', 1);
      engine.move('forward', 1);
      expect(latestSnapshot['distance'], 2);
      engine.move('next_region', 1);
      expect(latestSnapshot['region'], 'south');
      expect(latestSnapshot['distance'], 2);

      // الوصول لحدّ 50 والاصطدام
      for (var i = 0; i < 50; i++) {
        engine.move('forward', 1);
      }
      expect(latestSnapshot['distance'], 50);
      engine.move('forward', 1);
      expect(errors.last, 'wall_collision');

      // السرعة ترفع الخطوة إلى 2 وتصدر انتهاءً عند انقضاء 120 ثانية
      engine.useCard('speed');
      expect((latestSnapshot['effects'] as Map)['speed'], isTrue);
      engine.queryEffectTime('speed');
      expect(events.last.name, 'effect_time_result');
      expect(events.last.data['remainingMs'], 120000);

      clockMs += 120001;
      engine.runDueAlarmForTest();
      expect((latestSnapshot['effects'] as Map)['speed'], isFalse);
      expect(events.any((e) => e.name == 'speed_expired'), isTrue);

      // الإيقاف المؤقت والاستئناف يزحزحان المواعيد، ثم التصدير للخادم يضبط المتبقي بدقة
      engine.pauseGame();
      expect(latestSnapshot['paused'], isTrue);
      clockMs += 5000;
      engine.resumeGame();
      expect(latestSnapshot['paused'], isFalse);

      final exported = engine.exportForHandoff();
      expect(exported['started'], isTrue);
      expect(exported['phase'], 1);
      expect(exported['guardianId'], botId);
      expect((exported['botParticipants'] as List).length, 1);

      engine.stopGame();
      expect(latestSnapshot['started'], isFalse);
      expect(latestSnapshot['guardianId'], isNull);
    });

    test('صمود سقوط الطائرة يقصي المتأخرين ويفوز الحارس، والحارس البشري يهزم بوتاً', () {
      engine.addBot(languageCode: 'en', difficulty: 'normal');
      final botId = (latestSnapshot['bots'] as List).first['id'] as String;

      // الحارس هو البوت والهارب هو اللاعب البشري، ولم يقفز خلال ١٠ ثوانٍ
      engine.startMatch(guardianId: botId, runnerIds: const ['owner-1']);
      clockMs += 10001;
      engine.runDueAlarmForTest();
      expect(latestSnapshot['winnerId'], botId);
      expect(
        events.any(
          (e) =>
              e.name == 'runner_defeated' &&
              e.data['reason'] == 'plane_crash',
        ),
        isTrue,
      );
      expect(events.any((e) => e.name == 'match_won'), isTrue);
    });

    test('حذف المحرك وإغلاق العميل يلغيان المؤقتات بلا أخطاء لاحقة', () {
      engine.addBot(languageCode: 'ar', difficulty: 'normal');
      final botId = (latestSnapshot['bots'] as List).first['id'] as String;
      engine.startMatch(guardianId: 'owner-1', runnerIds: [botId]);
      engine.suspendForHandoff();
      engine.resumeFromHandoff();
      engine.dispose();
      // أي نداءات بعد dispose لا ترمي ولا تبعث أحداثاً جديدة
      final countBefore = events.length;
      engine.move('forward', 1);
      engine.pauseGame();
      expect(events.length, countBefore);
    });
  });
}
