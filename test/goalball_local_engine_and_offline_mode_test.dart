import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/features/games/data/goalball_live_client.dart';
import 'package:gameplanet/src/features/games/data/goalball_local_engine.dart';
import 'package:gameplanet/src/shared/models/goalball_match.dart';
import 'package:gameplanet/src/shared/models/room.dart';

Room _makeRoom({
  String id = 'room_1',
  String ownerId = 'u1',
  required List<RoomMember> members,
}) => Room(
  id: id,
  name: 'غرفة الاختبار',
  ownerId: ownerId,
  ownerDisplayName: 'المالك',
  topic: 'عام',
  privacy: RoomPrivacy.public,
  requiresKnock: false,
  members: members,
  createdAt: DateTime.utc(2026, 1, 1),
  type: RoomTableType.goalball,
);

RoomMember _member(
  String id, {
  RoomMemberRole role = RoomMemberRole.member,
  bool isBot = false,
  bool isGameListener = false,
}) => RoomMember(
  userId: id,
  displayName: 'اسم $id',
  handle: id,
  role: role,
  joinedAt: DateTime.utc(2026, 1, 1),
  isBot: isBot,
  isGameListener: isGameListener,
);

void main() {
  group('GoalballLiveClient offline-solo detection and lifecycle', () {
    test('isSoloEligibleRoom returns true only when <= 1 non-bot member exists', () {
      expect(
        GoalballLiveClient.isSoloEligibleRoom(
          _makeRoom(members: [_member('u1', role: RoomMemberRole.owner)]),
        ),
        isTrue,
      );
      expect(
        GoalballLiveClient.isSoloEligibleRoom(
          _makeRoom(
            members: [
              _member('u1', role: RoomMemberRole.owner),
              _member('bot_ar_1', isBot: true),
            ],
          ),
        ),
        isTrue,
      );
      expect(
        GoalballLiveClient.isSoloEligibleRoom(
          _makeRoom(
            members: [
              _member('u1', role: RoomMemberRole.owner),
              _member('u2'),
            ],
          ),
        ),
        isFalse,
      );
      expect(
        GoalballLiveClient.isSoloEligibleRoom(
          _makeRoom(
            members: [
              _member('u1', role: RoomMemberRole.owner),
              _member('u2', isGameListener: true),
            ],
          ),
        ),
        isFalse,
      );
      expect(
        GoalballLiveClient.isSoloEligibleRoom(
          _makeRoom(
            members: [
              _member('u1', role: RoomMemberRole.owner),
              _member('u2', role: RoomMemberRole.listener),
            ],
          ),
        ),
        isFalse,
      );
    });

    test('runs full solo match offline and defers server switch while live', () async {
      final client = GoalballLiveClient();
      addTearDown(client.dispose);

      final soloRoom = _makeRoom(
        members: [_member('u1', role: RoomMemberRole.owner)],
      );
      final twoHumanRoom = _makeRoom(
        members: [_member('u1', role: RoomMemberRole.owner), _member('u2')],
      );

      final recordedEvents = <GoalballLiveEvent>[];
      final sub = client.events.listen(recordedEvents.add);
      addTearDown(sub.cancel);

      await client.connect(room: soloRoom);
      await Future<void>.delayed(Duration.zero);

      expect(client.isLocalMode, isTrue);
      expect(client.isConnected, isTrue);
      expect(client.current?.status, GoalballMatchStatus.waitingForPlayers);
      expect(recordedEvents.map((e) => e.type), contains('snapshot'));

      client.addBot(
        room: soloRoom,
        languageCode: 'ar',
        difficulty: 'standard',
      );
      await Future<void>.delayed(Duration.zero);
      expect(client.current?.botParticipant, isNotNull);
      expect(recordedEvents.last.type, 'botAdded');

      await client.start(
        room: soloRoom,
        languageCode: 'ar',
        targetScore: 5,
      );
      await Future<void>.delayed(Duration.zero);
      expect(client.current?.status, GoalballMatchStatus.running);
      expect(client.current?.round, 1);
      expect(client.current?.ballHolderId, 'u1');
      expect(recordedEvents.last.type, 'started');

      // syncRoom with another human arriving must NOT interrupt a live solo match.
      await client.syncRoom(twoHumanRoom);
      expect(client.isLocalMode, isTrue);
      expect(client.current?.status, GoalballMatchStatus.running);

      client.prepare();
      await Future<void>.delayed(const Duration(milliseconds: 250));
      expect(recordedEvents.last.type, 'prepared');

      client.throwBall(GoalballDirection.up);
      await Future<void>.delayed(Duration.zero);
      expect(recordedEvents.last.type, 'thrown');
      expect(recordedEvents.last.data['attackerId'], 'u1');
      expect(recordedEvents.last.data['ballSoundIntervalMs'], 1000);
      expect(
        () => client.ackThrown(),
        returnsNormally,
      );

      client.pause();
      await Future<void>.delayed(Duration.zero);
      expect(client.current?.status, GoalballMatchStatus.paused);
      expect(recordedEvents.last.type, 'paused');

      client.resume();
      await Future<void>.delayed(Duration.zero);
      expect(client.current?.status, GoalballMatchStatus.running);
      expect(client.current!.inputReadyAt, greaterThan(0));
      expect(recordedEvents.last.type, 'resumed');

      client.stop();
      await Future<void>.delayed(Duration.zero);
      expect(client.current?.status, GoalballMatchStatus.stopped);
      expect(recordedEvents.last.type, 'stopped');
    });

    test('GoalballMatch.copyWith preserves and updates directional fields', () {
      final base = GoalballMatch(
        roomId: 'r1',
        status: GoalballMatchStatus.running,
        playerOneId: 'u1',
        playerOneName: 'الأول',
        playerTwoId: 'u2',
        playerTwoName: 'الثاني',
        ballHolderId: 'u1',
        playerOneScore: 2,
        playerTwoScore: 1,
        targetScore: 5,
        gameMode: GoalballGameMode.normal,
        durationMinutes: 0,
        endsAt: 0,
        endedByTime: false,
        isDraw: false,
        round: 3,
        noGoalRounds: 2,
        blockStreak: 2,
        maxBlockStreak: 2,
        createdAt: DateTime.utc(2026, 1, 1),
        ballSoundIntervalMs: 1000,
        direction: GoalballDirection.up,
      );

      final updated = base.copyWith(
        ballHolderId: 'u2',
        round: 4,
        ballSoundIntervalMs: 900,
        direction: null,
      );
      expect(updated.ballHolderId, 'u2');
      expect(updated.round, 4);
      expect(updated.ballSoundIntervalMs, 900);
      expect(updated.direction, isNull);
      expect(updated.playerOneScore, 2);

      final preserved = base.copyWith(round: 5);
      expect(preserved.direction, GoalballDirection.up);
      expect(preserved.round, 5);
    });
  });

  group('GoalballLocalEngine rules, bots and defense window', () {
    test('validates freeGoals duration and supports bot ban/unban lifecycle', () {
      final events = <GoalballLiveEvent>[];
      final engine = GoalballLocalEngine(
        roomId: 'r_local',
        random: math.Random(7),
        onEmit: (event, _) => events.add(event),
      );
      addTearDown(engine.dispose);

      engine.addBot(languageCode: 'ar', difficulty: 'standard');
      final bot = engine.currentMatch.botParticipant!;
      expect(bot.id, startsWith('bot_ar_'));

      engine.start(
        playerId: 'u1',
        playerName: 'لاعب',
        gameMode: GoalballGameMode.freeGoals,
        durationMinutes: 31,
      );
      expect(events.last.type, 'error');
      expect(events.last.data['code'], 'invalid_free_goal_duration');

      engine.start(
        playerId: 'u1',
        playerName: 'لاعب',
        gameMode: GoalballGameMode.freeGoals,
        durationMinutes: 1,
      );
      expect(engine.currentMatch.status, GoalballMatchStatus.running);
      expect(engine.currentMatch.isFreeGoals, isTrue);
      expect(engine.currentMatch.durationMinutes, 1);
      expect(engine.currentMatch.endsAt, greaterThan(0));

      engine.banBot();
      expect(engine.currentMatch.botParticipant, isNull);
      expect(engine.currentMatch.status, GoalballMatchStatus.stopped);
      expect(engine.currentMatch.bannedBots.map((b) => b.id), contains(bot.id));

      engine.unbanBot(bot.id);
      expect(engine.currentMatch.bannedBots, isEmpty);
    });

    test('suspendForHandoff exports seated bot and live match state safely', () async {
      final events = <GoalballLiveEvent>[];
      final engine = GoalballLocalEngine(
        roomId: 'r_handoff',
        random: math.Random(3),
        onEmit: (event, _) => events.add(event),
      );
      addTearDown(engine.dispose);

      // No bot and not live => null (nothing to migrate).
      expect(engine.suspendForHandoff(), isNull);

      engine.addBot(languageCode: 'ar', difficulty: 'standard');
      final preMatchHandoff = engine.suspendForHandoff();
      expect(preMatchHandoff, isNotNull);
      expect(preMatchHandoff!['status'], 'waitingForPlayers');
      expect((preMatchHandoff['botParticipant'] as Map)['id'], startsWith('bot_ar_'));

      engine.start(
        playerId: 'u1',
        playerName: 'لاعب',
        gameMode: GoalballGameMode.freeGoals,
        durationMinutes: 2,
        orientation: 'sameLeft',
      );
      final liveHandoff = engine.suspendForHandoff();
      expect(liveHandoff, isNotNull);
      expect(liveHandoff!['status'], 'running');
      expect(liveHandoff['gameMode'], 'freeGoals');
      expect(liveHandoff['orientation'], 'sameLeft');
      expect(liveHandoff['remainingMatchTimeMs'], greaterThan(60000));

      // Fallback resume keeps match running smoothly.
      engine.resumeFromHandoff();
      expect(engine.currentMatch.status, GoalballMatchStatus.running);

      // While throw is in flight (< 1s), suspendForHandoff defers (returns null).
      engine.throwBall('u1', GoalballDirection.center);
      expect(engine.isThrowInFlight, isTrue);
      expect(engine.suspendForHandoff(), isNull);
    });

    test('enforces defense window and sameRight center mapping against champion bot', () async {
      final events = <GoalballLiveEvent>[];
      late GoalballLocalEngine engine;
      final thrownByBot = Completer<GoalballLiveEvent>();
      final resolvedTurn = Completer<GoalballLiveEvent>();

      engine = GoalballLocalEngine(
        roomId: 'r_defend',
        random: math.Random(1),
        onEmit: (event, _) {
          events.add(event);
          if (event.type == 'thrown' &&
              event.data['attackerId'] != 'u1' &&
              !thrownByBot.isCompleted) {
            thrownByBot.complete(event);
          }
          if ((event.type == 'blocked' || event.type == 'goal' || event.type == 'finished') &&
              engine.currentMatch.round >= 3 &&
              !resolvedTurn.isCompleted) {
            resolvedTurn.complete(event);
          }
        },
      );
      addTearDown(engine.dispose);

      engine.addBot(languageCode: 'en', difficulty: 'champion');
      engine.start(
        playerId: 'u1',
        playerName: 'Tester',
        orientation: 'sameRight',
        targetScore: 5,
      );

      // Human throws round 1; champion bot blocks (~96% chance at 1000ms).
      engine.throwBall('u1', GoalballDirection.center);

      final botThrow = await thrownByBot.future.timeout(
        const Duration(seconds: 4),
      );
      final dirName = botThrow.data['direction'] as String;
      final expectedGesture = dirName == 'center' ? 'left' : dirName;

      // Early defend (< 600ms) must be rejected with reason: early.
      await Future<void>.delayed(const Duration(milliseconds: 120));
      engine.defend('u1', expectedGesture);
      expect(events.last.type, 'defend_rejected');
      expect(events.last.data['reason'], 'early');

      // Wait into defense window (>= 600ms of 1000ms).
      await Future<void>.delayed(const Duration(milliseconds: 560));

      // Wrong gesture emits missed_defense with the exact expected gesture.
      final wrongGesture = expectedGesture == 'up' ? 'down' : 'up';
      engine.defend('u1', wrongGesture);
      expect(events.last.type, 'missed_defense');
      expect(events.last.data['expected'], expectedGesture);

      // Correct gesture inside window records block for deadline resolution.
      engine.defend('u1', expectedGesture);
      final blockEvent = await resolvedTurn.future.timeout(
        const Duration(seconds: 2),
      );
      expect(blockEvent.type, 'blocked');
      expect(blockEvent.data['by'], 'u1');
      expect(engine.currentMatch.ballHolderId, 'u1');
      expect(engine.currentMatch.blockStreak, greaterThanOrEqualTo(1));
    });
  });
}
