import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/audio/audio_feedback_service.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/core/network/server_latency_monitor.dart';
import 'package:gameplanet/src/core/presence/application_presence_controller.dart';
import 'package:gameplanet/src/core/theme/gameplanet_theme.dart';
import 'package:gameplanet/src/features/auth/application/session_controller.dart';
import 'package:gameplanet/src/features/rooms/application/active_room_controller.dart';
import 'package:gameplanet/src/features/rooms/application/room_voice_availability.dart';
import 'package:gameplanet/src/features/rooms/application/voice_room_controller.dart';
import 'package:gameplanet/src/features/rooms/data/firestore_rooms_repository.dart';
import 'package:gameplanet/src/features/rooms/presentation/room_detail_screen.dart';
import 'package:gameplanet/src/features/settings/application/settings_controller.dart';
import 'package:gameplanet/src/shared/models/app_session.dart';
import 'package:gameplanet/src/shared/models/app_settings.dart';
import 'package:gameplanet/src/shared/models/app_user.dart';
import 'package:gameplanet/src/shared/models/banned_room_member.dart';
import 'package:gameplanet/src/shared/models/chat_message.dart';
import 'package:gameplanet/src/shared/models/room.dart';
import 'package:gameplanet/src/shared/models/room_join_request.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestAudioFeedbackService extends Fake implements AudioFeedbackService {
  final List<AppSound> playedSounds = [];

  @override
  Future<void> play(AppSound sound, {double speed = 1.0}) async {
    playedSounds.add(sound);
  }

  @override
  Future<void> playRoomEntrySequence({required bool isPrivateOrKnock}) async {
    if (isPrivateOrKnock) playedSounds.add(AppSound.doorOpen);
    playedSounds.add(AppSound.roomMemberJoined);
  }
}

class _FakeAuthController extends AuthController {
  _FakeAuthController(this._user);

  final AppUser _user;

  @override
  AppSession build() =>
      AppSession(status: SessionStatus.authenticated, user: _user);
}

class _FakeSettingsController extends SettingsController {
  _FakeSettingsController(this._initial);

  final AppSettings _initial;

  @override
  AppSettings build() => _initial;
}

class _StaticLatencyMonitor extends ServerLatencyMonitor {
  @override
  ServerLatencyState build() => const ServerLatencyState(
    isOnline: true,
    isChecking: false,
    latencyMs: 30,
    isWeak: false,
  );
}

class _FakeApplicationPresenceController
    extends ApplicationPresenceController {
  @override
  Future<void> publishActiveRoom(String? roomId) async {
    state = roomId;
  }
}

class _FakeVoiceRoomController extends VoiceRoomController {
  final List<String> connectCalls = [];
  final List<String?> disconnectCalls = [];
  bool _disconnecting = false;
  String? _disconnectingRoomId;

  @override
  VoiceRoomState build() => const VoiceRoomState.disconnected();

  @override
  bool isDisconnectingFor(String roomId) =>
      _disconnecting && _disconnectingRoomId == roomId;

  void seedConnected(String roomId) {
    state = VoiceRoomState(
      status: VoiceConnectionStatus.connected,
      roomId: roomId,
      isMicrophoneMuted: false,
    );
  }

  @override
  Future<void> connect(String roomId, {bool mutedByRoomOwner = false}) async {
    connectCalls.add(roomId);
    state = VoiceRoomState(
      status: VoiceConnectionStatus.connected,
      roomId: roomId,
      isMicrophoneMuted: mutedByRoomOwner,
      isMutedByRoomOwner: mutedByRoomOwner,
    );
  }

  @override
  Future<void> disconnect({String? expectedRoomId}) async {
    if (expectedRoomId != null &&
        state.roomId != null &&
        state.roomId != expectedRoomId) {
      return;
    }
    _disconnecting = true;
    _disconnectingRoomId = state.roomId;
    disconnectCalls.add(expectedRoomId);
    await Future<void>.delayed(Duration.zero);
    state = const VoiceRoomState.disconnected();
    _disconnecting = false;
    _disconnectingRoomId = null;
  }
}

class _FakeRoomsRepository extends Fake implements RoomsRepository {
  final _roomControllers = <String, StreamController<Room?>>{};
  final _lastRooms = <String, Room?>{};
  final List<({String roomId, String memberId, RoomVoiceConnectionStatus status})>
  voiceStatusUpdates = [];

  StreamController<Room?> _controller(String roomId) =>
      _roomControllers.putIfAbsent(
        roomId,
        () => StreamController<Room?>.broadcast(
          onListen: () {
            if (_lastRooms.containsKey(roomId)) {
              _roomControllers[roomId]?.add(_lastRooms[roomId]);
            }
          },
        ),
      );

  void emitRoom(Room? room, {required String roomId}) {
    _lastRooms[roomId] = room;
    _controller(roomId).add(room);
  }

  @override
  Stream<Room?> watchRoom(String roomId) => _controller(roomId).stream;

  @override
  Future<Room?> getRoom(String roomId) async => _lastRooms[roomId];

  @override
  Stream<List<RoomJoinRequest>> watchJoinRequests(String roomId) =>
      Stream.value(const <RoomJoinRequest>[]);

  @override
  Stream<List<BannedRoomMember>> watchBannedMembers(String roomId) =>
      Stream.value(const <BannedRoomMember>[]);

  @override
  Stream<List<ChatMessage>> watchMessages(String roomId) =>
      Stream.value(const <ChatMessage>[]);

  @override
  Stream<List<RoomMoveOffer>> watchMoveOffers(String roomId) =>
      Stream.value(const <RoomMoveOffer>[]);

  @override
  Future<void> setMemberVoiceConnectionStatus({
    required String roomId,
    required String memberId,
    required RoomVoiceConnectionStatus status,
  }) async {
    voiceStatusUpdates.add((
      roomId: roomId,
      memberId: memberId,
      status: status,
    ));
  }

  void dispose() {
    for (final c in _roomControllers.values) {
      c.close();
    }
  }
}

Room _makeRoom({
  required String id,
  required List<RoomMember> members,
  RoomTableType type = RoomTableType.voiceTable,
}) => Room(
  id: id,
  name: 'غرفة الاختبار',
  ownerId: members.first.userId,
  ownerDisplayName: members.first.displayName,
  topic: 'عام',
  privacy: RoomPrivacy.public,
  requiresKnock: false,
  members: members,
  createdAt: DateTime.utc(2026, 11, 27),
  type: type,
);

RoomMember _human(String id, String name, {RoomMemberRole role = RoomMemberRole.member}) =>
    RoomMember(
      userId: id,
      displayName: name,
      handle: id,
      role: role,
      joinedAt: DateTime.utc(2026, 11, 27),
    );

RoomMember _bot(String id) => RoomMember(
  userId: id,
  displayName: 'بوت',
  handle: id,
  role: RoomMemberRole.member,
  joinedAt: DateTime.utc(2026, 11, 27),
  isBot: true,
);

AppUser _appUser(String id) => AppUser(
  id: id,
  email: '$id@example.com',
  displayName: 'اللاعب $id',
  handle: id,
  gender: Gender.preferNotToSay,
  birthDate: DateTime(2000),
  bio: '',
  presence: Presence.online,
  country: 'المغرب',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('canUseRoomVoiceChannel (السياسة الخالصة)', () {
    test('يمنع الاتصال الصوتي للاعب الوحيد حتى مع وجود بوتات', () {
      final soloRoom = _makeRoom(
        id: 'r-solo',
        members: [_human('u1', 'أنا', role: RoomMemberRole.owner)],
      );
      final withBotsOnly = _makeRoom(
        id: 'r-bots',
        type: RoomTableType.rockPaperScissors,
        members: [
          _human('u1', 'أنا', role: RoomMemberRole.owner),
          _bot('bot-1'),
          _bot('bot-2'),
        ],
      );
      final twoHumans = _makeRoom(
        id: 'r-two',
        type: RoomTableType.goalball,
        members: [
          _human('u1', 'أنا', role: RoomMemberRole.owner),
          _human('u2', 'صديقي'),
          _bot('bot-1'),
        ],
      );

      expect(humanRoomMemberCount(soloRoom), 1);
      expect(canUseRoomVoiceChannel(soloRoom, userId: 'u1'), isFalse);

      expect(humanRoomMemberCount(withBotsOnly), 1);
      expect(canUseRoomVoiceChannel(withBotsOnly, userId: 'u1'), isFalse);

      expect(humanRoomMemberCount(twoHumans), 2);
      expect(canUseRoomVoiceChannel(twoHumans, userId: 'u1'), isTrue);
      expect(canUseRoomVoiceChannel(twoHumans, userId: 'u-nonmember'), isFalse);
      expect(canUseRoomVoiceChannel(null, userId: 'u1'), isFalse);
    });
  });

  group('ActiveRoomController (فصل تلقائي عند خروج آخر لاعب)', () {
    test('يفصل قناة Agora ويعلن صوتياً عند بقاء إنسان واحد فقط في الغرفة', () async {
      final audio = _TestAudioFeedbackService();
      final repo = _FakeRoomsRepository();
      final voice = _FakeVoiceRoomController();

      final container = ProviderContainer(
        overrides: [
          audioFeedbackProvider.overrideWithValue(audio),
          roomsRepositoryProvider.overrideWithValue(repo),
          voiceRoomControllerProvider.overrideWith(() => voice),
          authControllerProvider.overrideWith(
            () => _FakeAuthController(_appUser('u1')),
          ),
          settingsControllerProvider.overrideWith(
            () => _FakeSettingsController(
              const AppSettings.defaults().copyWith(language: AppLanguage.arabic),
            ),
          ),
        ],
      );
      addTearDown(() {
        repo.dispose();
        container.dispose();
      });

      container.listen(activeRoomControllerProvider, (_, _) {});
      container.listen(voiceRoomControllerProvider, (_, _) {});
      container.read(activeRoomIdProvider.notifier).setActiveRoom('room-2');
      voice.seedConnected('room-2');

      repo.emitRoom(
        _makeRoom(
          id: 'room-2',
          members: [
            _human('u1', 'أنا', role: RoomMemberRole.owner),
            _human('u2', 'اللاعب الثاني'),
          ],
        ),
        roomId: 'room-2',
      );
      await pumpEventQueue();
      expect(voice.disconnectCalls, isEmpty);

      // خروج اللاعب الثاني مع بقاء بوت لا يكفي لإبقاء قناة Agora مفتوحة.
      repo.emitRoom(
        _makeRoom(
          id: 'room-2',
          members: [
            _human('u1', 'أنا', role: RoomMemberRole.owner),
            _bot('bot-1'),
          ],
        ),
        roomId: 'room-2',
      );
      await pumpEventQueue();

      expect(voice.disconnectCalls, ['room-2']);
      expect(
        container.read(voiceRoomControllerProvider).status,
        VoiceConnectionStatus.disconnected,
      );
      expect(
        repo.voiceStatusUpdates.any(
          (u) =>
              u.roomId == 'room-2' &&
              u.memberId == 'u1' &&
              u.status == RoomVoiceConnectionStatus.disconnected,
        ),
        isTrue,
      );
      expect(audio.playedSounds, contains(AppSound.microphoneClosed));
    });
  });

  group('RoomDetailScreen (حجب الميكروفون للوحيد وتفعيله عند دخول الثاني)', () {
    Future<GoRouter> pumpRoomScreen(
      WidgetTester tester, {
      required _FakeRoomsRepository repo,
      required _FakeVoiceRoomController voice,
      required _TestAudioFeedbackService audio,
      required AppLanguage language,
    }) async {
      final locale = switch (language) {
        AppLanguage.arabic => const Locale('ar'),
        AppLanguage.english => const Locale('en'),
        AppLanguage.french => const Locale('fr'),
        AppLanguage.spanish => const Locale('es'),
      };
      final router = GoRouter(
        initialLocation: '/rooms/room-ui',
        routes: [
          GoRoute(
            path: '/rooms/:roomId',
            builder: (_, state) => RoomDetailScreen(
              roomId: state.pathParameters['roomId']!,
            ),
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            audioFeedbackProvider.overrideWithValue(audio),
            roomsRepositoryProvider.overrideWithValue(repo),
            voiceRoomControllerProvider.overrideWith(() => voice),
            applicationPresenceControllerProvider.overrideWith(
              _FakeApplicationPresenceController.new,
            ),
            serverLatencyProvider.overrideWith(_StaticLatencyMonitor.new),
            authControllerProvider.overrideWith(
              () => _FakeAuthController(_appUser('u1')),
            ),
            settingsControllerProvider.overrideWith(
              () => _FakeSettingsController(
                const AppSettings.defaults().copyWith(
                  language: language,
                  autoEnableMicrophone: true,
                ),
              ),
            ),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            locale: locale,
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
            theme: GamePlanetTheme.light,
          ),
        ),
      );
      return router;
    }

    testWidgets('يمنع فتح الميكروفون للوحيد، يظهر الرسالة بلغته، ويفعّل القناة عند دخول ثانٍ ثم يوقفها عند خروجه', (
      tester,
    ) async {
      final audio = _TestAudioFeedbackService();
      final repo = _FakeRoomsRepository();
      final voice = _FakeVoiceRoomController();

      final router = await pumpRoomScreen(
        tester,
        repo: repo,
        voice: voice,
        audio: audio,
        language: AppLanguage.arabic,
      );
      addTearDown(router.dispose);

      // 1) إنسان واحد + بوت: لا اتصال تلقائي بقناة Agora.
      repo.emitRoom(
        _makeRoom(
          id: 'room-ui',
          members: [
            _human('u1', 'أنا', role: RoomMemberRole.owner),
            _bot('bot-1'),
          ],
        ),
        roomId: 'room-ui',
      );
      await tester.pump();
      await tester.pump();

      expect(voice.connectCalls, isEmpty);

      // 2) الضغط على زر الميكروفون وهو وحيد يظهر الرسالة المطلوبة ولا يتصل بـ Agora.
      final strings = AppStrings.forLanguageCode('ar');
      final micFinder = find.text(strings.text('انضمام إلى الدردشة الصوتية'));
      expect(micFinder, findsOneWidget);
      await tester.tap(micFinder);
      await tester.pump();

      expect(voice.connectCalls, isEmpty);
      expect(
        find.text('لا يمكنك فتح الميكروفون لوحدك في الغرفة.'),
        findsOneWidget,
      );

      // 3) عند دخول الشخص الثاني، تُفعّل القناة الصوتية.
      repo.emitRoom(
        _makeRoom(
          id: 'room-ui',
          members: [
            _human('u1', 'أنا', role: RoomMemberRole.owner),
            _human('u2', 'اللاعب الثاني'),
            _bot('bot-1'),
          ],
        ),
        roomId: 'room-ui',
      );
      await tester.pump();
      await tester.pump();

      expect(voice.connectCalls, ['room-ui']);

      // 4) وعند خروج الشخص الثاني، تُغلق قناة Agora تلقائياً.
      repo.emitRoom(
        _makeRoom(
          id: 'room-ui',
          members: [
            _human('u1', 'أنا', role: RoomMemberRole.owner),
            _bot('bot-1'),
          ],
        ),
        roomId: 'room-ui',
      );
      await tester.pump();
      await tester.pump();

      expect(voice.disconnectCalls, ['room-ui']);

      await tester.pump(const Duration(seconds: 5));
      repo.dispose();
    });

    testWidgets('يعرض رسالة المنع مترجمة وفق لغة الهاتف (الإنجليزية)', (
      tester,
    ) async {
      final audio = _TestAudioFeedbackService();
      final repo = _FakeRoomsRepository();
      final voice = _FakeVoiceRoomController();

      final router = await pumpRoomScreen(
        tester,
        repo: repo,
        voice: voice,
        audio: audio,
        language: AppLanguage.english,
      );
      addTearDown(router.dispose);

      repo.emitRoom(
        _makeRoom(
          id: 'room-ui',
          members: [_human('u1', 'Me', role: RoomMemberRole.owner)],
        ),
        roomId: 'room-ui',
      );
      await tester.pump();
      await tester.pump();

      final enStrings = AppStrings.forLanguageCode('en');
      await tester.tap(
        find.text(enStrings.text('انضمام إلى الدردشة الصوتية')),
      );
      await tester.pump();

      expect(
        find.text('You cannot open your microphone while alone in the room.'),
        findsOneWidget,
      );
      expect(voice.connectCalls, isEmpty);

      await tester.pump(const Duration(seconds: 5));
      repo.dispose();
    });
  });
}
