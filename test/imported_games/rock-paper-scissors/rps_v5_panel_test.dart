import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/audio/audio_feedback_service.dart';
import 'package:gameplanet/src/features/games/imported/rock-paper-scissors/game_live_client.dart';
import 'package:gameplanet/src/features/games/imported/rock-paper-scissors/game_panel.dart';
import 'package:gameplanet/src/features/games/imported/rock-paper-scissors/room_actions.dart'
    as rps_actions;
import 'package:gameplanet/src/shared/models/room.dart';

/// عقد v5 لحجر ورقة مقص في العميل: المتفرج يسمع الأجواء فقط (بلا نطق ولا
/// أصوات نتائج ولا محتوى مرئي)، وانقطاع اللاعب وأسباب إيقاف المباراة تُعلَن.
class _RecordingAudio extends AudioFeedbackService {
  final List<String> played = [];
  @override
  Future<void> play(AppSound sound, {double speed = 1.0}) async =>
      played.add(sound.name);
  @override
  Future<void> startImportedGameLoop(String assetPath,
          {double relativeVolume = 1.0}) async =>
      played.add(assetPath);
  @override
  Future<void> stopImportedGameLoop() async {}
  @override
  Future<void> stopImportedGameEffects() async {}
  @override
  Future<void> playImportedGameEffect(String assetPath,
          {double relativeVolume = 1.0,
          double speed = 1.0,
          ImportedGameAudioLayer? layer}) async =>
      played.add(assetPath);
}

Room _room(String id) => Room(
      id: id,
      name: 'غرفة',
      ownerId: 'me',
      ownerDisplayName: 'أنا',
      topic: 't',
      privacy: RoomPrivacy.public,
      requiresKnock: false,
      type: RoomTableType.rockPaperScissors,
      members: <RoomMember>[
        RoomMember(
          userId: 'me',
          displayName: 'أنا',
          handle: '@me',
          role: RoomMemberRole.owner,
          joinedAt: DateTime(2026, 1, 1),
        ),
      ],
      createdAt: DateTime(2026, 1, 1),
    );

Future<void> _pump(WidgetTester tester, Room room, GameLiveClient client,
    _RecordingAudio audio) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [audioFeedbackProvider.overrideWithValue(audio)],
      child: MaterialApp(
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: GamePanel(
            room: room,
            currentUserId: 'me',
            client: client,
            autoConnect: false,
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

Map<String, dynamic> _playerSnapshot() => {
      'type': 'snapshot',
      'state': {
        'status': 'in_progress',
        'targetScore': 5,
        'currentRound': 1,
        'roundState': 'choosing',
        'remainingSeconds': 8,
        'isSpectator': false,
        'players': [
          {'id': 'me', 'name': 'أنا', 'isBot': false, 'score': 0},
          {'id': 'op', 'name': 'سامي', 'isBot': false, 'score': 0},
        ],
      },
    };

void main() {
  late List<String> announcements;
  setUp(() {
    announcements = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockDecodedMessageHandler<dynamic>(SystemChannels.accessibility,
            (dynamic message) async {
      if (message is Map && message['type'] == 'announce') {
        announcements.add((message['data'] as Map)['message'] as String);
      }
    });
  });

  testWidgets('المتفرج: أجواء فقط، بلا نطق ولا أصوات نتائج ولا محتوى مرئي',
      (tester) async {
    final room = _room('rps-v5-spectator');
    final client = GameLiveClient.getForRoom(room);
    final audio = _RecordingAudio();
    await _pump(tester, room, client, audio);
    client.emitEventForTest({
      'type': 'snapshot',
      'state': {
        'status': 'waiting',
        'isSpectator': true,
        'players': [
          {'id': 'a', 'name': 'أحمد', 'isBot': false},
          {'id': 'b', 'name': 'سامي', 'isBot': false},
        ],
      },
    });
    await tester.pump();
    // أحداث محتوى لو وصلت (حتى بالخطأ) يجب أن تُتجاهل كلياً.
    for (final event in [
      {'type': 'choice_made', 'playerId': 'a'},
      {
        'type': 'clash_revealed',
        'round': 1,
        'choices': {'a': 'rock', 'b': 'scissors'},
        'winnerId': 'a',
        'clashType': 'rock_scissors',
        'scores': {'a': 1, 'b': 0},
        'targetScore': 5,
      },
      {'type': 'match_finished', 'winnerId': 'a'},
    ]) {
      client.emitEventForTest(event);
    }
    for (final cue in [
      {'type': 'spectator_ambience', 'phase': 'game_started'},
      {'type': 'spectator_ambience', 'phase': 'round_started', 'remainingSeconds': 5},
      {'type': 'spectator_ambience', 'phase': 'paused'},
      {'type': 'spectator_ambience', 'phase': 'resumed', 'remainingSeconds': 3},
    ]) {
      client.emitEventForTest(cue);
    }
    await tester.pump(const Duration(seconds: 2));
    client.emitEventForTest({'type': 'spectator_ambience', 'phase': 'round_ended'});
    client.emitEventForTest({'type': 'spectator_ambience', 'phase': 'match_finished'});
    await tester.pump(const Duration(seconds: 1));

    expect(audio.played.any((p) => p.contains('rps_turn_tension')), isTrue);
    expect(audio.played.any((p) => p.contains('rps_timer_tick')), isTrue);
    expect(audio.played.contains('gameStarted'), isTrue);
    expect(audio.played.contains('gameStopped'), isTrue);
    for (final forbidden in [
      'rps_round_win', 'rps_round_loss', 'rps_clash', 'rps_choice',
      'rps_draw', 'rps_countdown', 'gameWin', 'gameLoss',
    ]) {
      expect(audio.played.any((p) => p.contains(forbidden)), isFalse,
          reason: 'صوت محتوى للمتفرج: $forbidden');
    }
    expect(announcements, isEmpty, reason: 'لا نطق للمتفرج');
    expect(find.byType(FilledButton), findsNothing);
    expect(find.byType(SingleChildScrollView), findsNothing);
    expect(find.textContaining('سامي'), findsNothing);
    await expectLater(find.byType(Scaffold),
        matchesGoldenFile('goldens/rps-spectator-v5.png'));
    await tester.pumpWidget(const SizedBox());
    GameLiveClient.disposeForRoom(room.id);
  });

  testWidgets('إعادة اتصال المتفرج وسط جولة تستأنف الأجواء بلا إعلان',
      (tester) async {
    final room = _room('rps-v5-spectator-snap');
    final client = GameLiveClient.getForRoom(room);
    final audio = _RecordingAudio();
    await _pump(tester, room, client, audio);
    client.emitEventForTest({
      'type': 'snapshot',
      'state': {
        'status': 'waiting',
        'isSpectator': true,
        'players': const [],
        'ambience': {'phase': 'round_started', 'remainingSeconds': 6},
      },
    });
    await tester.pump();
    expect(audio.played.any((p) => p.contains('rps_turn_tension')), isTrue);
    expect(audio.played.contains('gameStarted'), isFalse);
    expect(announcements, isEmpty);
    await tester.pumpWidget(const SizedBox());
    GameLiveClient.disposeForRoom(room.id);
  });

  testWidgets('انقطاع اللاعب يُعلن بالاسم والمهلة، وعودته تُعلن', (tester) async {
    final room = _room('rps-v5-disconnect');
    final client = GameLiveClient.getForRoom(room);
    final audio = _RecordingAudio();
    await _pump(tester, room, client, audio);
    client.emitEventForTest(_playerSnapshot());
    await tester.pump();
    client.emitEventForTest({
      'type': 'player_disconnected',
      'playerId': 'op',
      'playerName': 'سامي',
      'graceSeconds': 25,
    });
    await tester.pump();
    expect(find.textContaining('سامي'), findsWidgets);
    expect(find.textContaining('25'), findsWidgets);
    expect(tester.widgetList<FilledButton>(find.byType(FilledButton))
        .every((b) => b.onPressed == null), isTrue);
    expect(announcements.any((a) => a.contains('سامي') && a.contains('25')), isTrue);
    client.emitEventForTest({
      'type': 'player_reconnected',
      'playerId': 'op',
      'playerName': 'سامي',
    });
    await tester.pump();
    expect(announcements.last.contains('سامي'), isTrue);
    await tester.pumpWidget(const SizedBox());
    GameLiveClient.disposeForRoom(room.id);
  });

  for (final entry in {
    'player_disconnected': 'لم يعد',
    'player_removed': 'غادر الغرفة',
    'player_became_spectator': 'متفرجاً',
    'bot_removed': 'البوت',
    'inactivity': 'ثلاث جولات',
    'owner_stopped': 'المالك',
  }.entries) {
    testWidgets('إيقاف المباراة بسبب ${entry.key} يُعلن سببه', (tester) async {
      final room = _room('rps-v5-stop-${entry.key}');
      final client = GameLiveClient.getForRoom(room);
      await _pump(tester, room, client, _RecordingAudio());
      client.emitEventForTest(_playerSnapshot());
      await tester.pump();
      client.emitEventForTest({
        'type': 'game_stopped',
        'reason': entry.key,
        'playerId': 'op',
      });
      await tester.pump();
      expect(announcements.last.contains(entry.value), isTrue,
          reason: announcements.toString());
      await tester.pumpWidget(const SizedBox());
      GameLiveClient.disposeForRoom(room.id);
    });
  }

  testWidgets('خطأ waiting_for_reconnect يظهر برسالة مفهومة', (tester) async {
    final room = _room('rps-v5-error');
    final client = GameLiveClient.getForRoom(room);
    await _pump(tester, room, client, _RecordingAudio());
    client.emitEventForTest(_playerSnapshot());
    await tester.pump();
    client.emitEventForTest({'type': 'error', 'message': 'waiting_for_reconnect'});
    await tester.pump();
    expect(find.textContaining('ننتظر عودة'), findsWidgets);
    await tester.pumpWidget(const SizedBox());
    GameLiveClient.disposeForRoom(room.id);
  });

  test('إضافة 3 بوتات تحفظها جميعاً في قائمة الغرفة وطرد/حظر أحدها يزيله وحده',
      () async {
    final room = _room('rps-v5-multi-bot');
    final client = GameLiveClient.getForRoom(room);
    final sent = <Map<String, dynamic>>[];
    client.debugOnSend = sent.add;
    final emitted = <Map<String, dynamic>>[];
    final sub = client.events.listen(emitted.add);

    client.emitEventForTest({
      'type': 'snapshot',
      'state': {
        'status': 'waiting',
        'players': [
          {'id': 'me', 'name': 'أنا', 'isBot': false, 'score': 0},
        ],
      },
    });
    for (var i = 1; i <= 3; i += 1) {
      client.emitEventForTest({
        'type': 'bot_added',
        'bot': {
          'id': 'bot_$i',
          'name': 'بوت $i',
          'displayName': 'بوت $i',
          'isBot': true,
        },
      });
    }
    await Future<void>.delayed(Duration.zero);

    expect(
      rps_actions.botParticipants(room: room).map((b) => b['id']).toList(),
      ['bot_1', 'bot_2', 'bot_3'],
    );

    // الأوامر الصادرة تحمل botId المستهدف ولا تطلق أحداثاً محلية مكرّرة قبل رد الخادم.
    emitted.clear();
    rps_actions.kickBot(room: room, botId: 'bot_2');
    rps_actions.banBot(room: room, botId: 'bot_1');
    await Future<void>.delayed(Duration.zero);
    expect(emitted, isEmpty);
    expect(sent, [
      {
        'type': 'remove_bot',
        'payload': {'botId': 'bot_2'},
      },
      {
        'type': 'ban_bot',
        'payload': {'botId': 'bot_1'},
      },
    ]);
    expect(
      rps_actions.botParticipants(room: room).map((b) => b['id']).toList(),
      ['bot_1', 'bot_2', 'bot_3'],
    );

    // رد الخادم بطرد bot_2 وحده يُبقي bot_1 وbot_3.
    client.emitEventForTest({'type': 'bot_removed', 'botId': 'bot_2'});
    expect(
      rps_actions.botParticipants(room: room).map((b) => b['id']).toList(),
      ['bot_1', 'bot_3'],
    );

    // رد الخادم بحظر bot_1 وحده يُبقي bot_3.
    client.emitEventForTest({
      'type': 'bot_room_banned',
      'botId': 'bot_1',
      'bot': {'id': 'bot_1', 'name': 'بوت 1', 'isBot': true},
      'bannedBots': [
        {'id': 'bot_1', 'name': 'بوت 1', 'isBot': true},
      ],
    });
    expect(
      rps_actions.botParticipants(room: room).map((b) => b['id']).toList(),
      ['bot_3'],
    );
    expect(client.bannedBots.map((b) => b['id']).toList(), ['bot_1']);

    await sub.cancel();
    GameLiveClient.disposeForRoom(room.id);
  });

  testWidgets('لوحة اللعبة لا تنافس الغرفة على أصوات إضافة/طرد/حظر البوت',
      (tester) async {
    final room = _room('rps-v5-bot-audio');
    final client = GameLiveClient.getForRoom(room);
    final audio = _RecordingAudio();

    late BuildContext capturedContext;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [audioFeedbackProvider.overrideWithValue(audio)],
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Builder(
            builder: (ctx) {
              capturedContext = ctx;
              return Scaffold(
                body: GamePanel(
                  room: room,
                  currentUserId: 'me',
                  client: client,
                  autoConnect: false,
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pump();

    const addedEvent = {
      'type': 'bot_added',
      'bot': {'id': 'bot_1', 'name': 'بوت 1', 'isBot': true},
    };
    const kickedEvent = {'type': 'bot_removed', 'botId': 'bot_1'};
    const bannedEvent = {'type': 'bot_room_banned', 'botId': 'bot_1'};

    expect(
      rps_actions
          .announcementFor(context: capturedContext, event: addedEvent)
          ?.sound,
      AppSound.roomMemberJoined,
    );
    expect(
      rps_actions
          .announcementFor(context: capturedContext, event: kickedEvent)
          ?.sound,
      AppSound.roomMemberKicked,
    );
    expect(
      rps_actions
          .announcementFor(context: capturedContext, event: bannedEvent)
          ?.sound,
      AppSound.roomMemberBanned,
    );

    client.emitEventForTest(addedEvent);
    client.emitEventForTest(kickedEvent);
    client.emitEventForTest(bannedEvent);
    await tester.pump();

    expect(audio.played.contains(AppSound.roomMemberJoined.name), isFalse);
    expect(audio.played.contains(AppSound.roomMemberKicked.name), isFalse);
    expect(audio.played.contains(AppSound.roomMemberBanned.name), isFalse);

    await tester.pumpWidget(const SizedBox());
    GameLiveClient.disposeForRoom(room.id);
  });
}
