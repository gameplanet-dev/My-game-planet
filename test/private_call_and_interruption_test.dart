import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/audio/system_audio_service.dart';
import 'package:gameplanet/src/core/calls/private_call_audio_cue_service.dart';
import 'package:gameplanet/src/core/calls/private_call_controller.dart';
import 'package:gameplanet/src/core/calls/private_call_models.dart';
import 'package:gameplanet/src/core/calls/private_call_repository.dart';
import 'package:gameplanet/src/core/calls/private_call_service.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/core/voice/voice_call_interruption_policy.dart';
import 'package:gameplanet/src/features/auth/application/session_controller.dart';
import 'package:gameplanet/src/features/auth/data/user_profile_repository.dart';
import 'package:gameplanet/src/features/calls/presentation/call_overlay.dart';
import 'package:gameplanet/src/features/profile/presentation/public_profile_screen.dart';
import 'package:gameplanet/src/features/rooms/application/voice_room_controller.dart';
import 'package:gameplanet/src/features/settings/application/settings_controller.dart';
import 'package:gameplanet/src/features/social/data/social_repository.dart';
import 'package:gameplanet/src/shared/models/app_session.dart';
import 'package:gameplanet/src/shared/models/app_settings.dart';
import 'package:gameplanet/src/shared/models/app_user.dart';
import 'package:gameplanet/src/shared/models/friendship.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

class _RecordingVoiceRoomController extends VoiceRoomController {
  final List<VoiceCallInterruptionSource> suspendCalls = [];
  final List<VoiceCallInterruptionSource> resumeCalls = [];
  final List<bool> ownershipChanges = [];

  @override
  VoiceRoomState build() => const VoiceRoomState.disconnected();

  @override
  void setPrivateCallOwnsAudio(bool active) {
    ownershipChanges.add(active);
  }

  @override
  Future<void> suspendForCall(VoiceCallInterruptionSource source) async {
    suspendCalls.add(source);
  }

  @override
  Future<void> resumeAfterCallEnded(VoiceCallInterruptionSource source) async {
    resumeCalls.add(source);
  }
}

class _FakeCallRepository extends Fake implements PrivateCallRepository {
  int seq = 0;
  final Map<String, PrivateCallRecord> records = {};
  final Map<String, StreamController<PrivateCallRecord?>> controllers = {};
  final List<(String, PrivateCallStatus, bool)> terminalUpdates = [];

  @override
  String allocateCallId() => 'call_${++seq}';

  @override
  Future<PrivateCallRecord?> getCall(String callId) async => records[callId];

  @override
  Stream<PrivateCallRecord?> watchCall(String callId) {
    final ctrl = controllers.putIfAbsent(
      callId,
      () => StreamController<PrivateCallRecord?>.broadcast(),
    );
    return ctrl.stream;
  }

  @override
  Future<void> createCallOffer({
    required String callId,
    required AppUser caller,
    required AppUser callee,
    required String offerSdp,
  }) async {
    final record = PrivateCallRecord(
      callId: callId,
      callerId: caller.id,
      calleeId: callee.id,
      callerDisplayName: caller.displayName,
      calleeDisplayName: callee.displayName,
      status: PrivateCallStatus.ringing,
      offerSdp: offerSdp,
    );
    records[callId] = record;
    controllers[callId]?.add(record);
  }

  @override
  Future<void> acceptCall({
    required String callId,
    required String answerSdp,
  }) async {
    final existing = records[callId];
    if (existing == null) return;
    final updated = PrivateCallRecord(
      callId: existing.callId,
      callerId: existing.callerId,
      calleeId: existing.calleeId,
      callerDisplayName: existing.callerDisplayName,
      calleeDisplayName: existing.calleeDisplayName,
      status: PrivateCallStatus.accepted,
      offerSdp: existing.offerSdp,
      answerSdp: answerSdp,
    );
    records[callId] = updated;
    controllers[callId]?.add(updated);
  }

  @override
  Future<void> updateTerminalStatus({
    required String callId,
    required PrivateCallStatus status,
    String? endReason,
    bool notifyPeer = false,
  }) async {
    terminalUpdates.add((callId, status, notifyPeer));
    final existing = records[callId];
    if (existing != null) {
      final updated = PrivateCallRecord(
        callId: existing.callId,
        callerId: existing.callerId,
        calleeId: existing.calleeId,
        callerDisplayName: existing.callerDisplayName,
        calleeDisplayName: existing.calleeDisplayName,
        status: status,
        offerSdp: existing.offerSdp,
        answerSdp: existing.answerSdp,
        endReason: endReason,
      );
      records[callId] = updated;
      controllers[callId]?.add(updated);
    }
  }
}

class _FakeCallAudioCueService extends Fake
    implements PrivateCallAudioCueService {
  @override
  Future<void> startIncomingRingtone() async {}

  @override
  Future<void> startOutgoingRingback() async {}

  @override
  Future<void> stopRinging() async {}

  @override
  Future<void> playCallConnected() async {}

  @override
  Future<void> playCallEnded() async {}

  @override
  Future<void> dispose() async {}
}

class _FakeCallService extends Fake implements PrivateCallService {
  bool muted = false;
  bool speaker = false;
  bool disposed = false;
  bool hangupSent = false;
  void Function()? peerConnectedCallback;
  void Function()? peerHangupCallback;

  @override
  Future<String> startAsCaller({
    required void Function() onPeerConnected,
    required void Function() onPeerHangup,
    required void Function() onConnectionFailed,
  }) async {
    disposed = false;
    peerConnectedCallback = onPeerConnected;
    peerHangupCallback = onPeerHangup;
    return 'v=0\r\no=- 1 1 IN IP4 127.0.0.1\r\n';
  }

  @override
  Future<String> acceptOfferAsCallee({
    required String offerSdp,
    required void Function() onPeerConnected,
    required void Function() onPeerHangup,
    required void Function() onConnectionFailed,
  }) async {
    disposed = false;
    peerConnectedCallback = onPeerConnected;
    peerHangupCallback = onPeerHangup;
    return 'v=0\r\no=- 2 2 IN IP4 127.0.0.1\r\n';
  }

  @override
  Future<void> applyAnswerSdp(String answerSdp) async {}

  @override
  Future<void> setMicrophoneMuted(bool muted) async {
    this.muted = muted;
  }

  @override
  Future<void> applySpeakerphone(bool speakerOn) async {
    speaker = speakerOn;
  }

  @override
  Future<bool> sendHangupControl() async {
    hangupSent = true;
    return true;
  }

  @override
  Future<void> disposeCall() async {
    disposed = true;
  }
}

class _FakeUserProfileRepository extends Fake implements UserProfileRepository {
  _FakeUserProfileRepository(this.users);

  final Map<String, AppUser> users;

  @override
  Future<AppUser?> findById(String userId) async => users[userId];
}

class _FakeSocialRepository extends Fake implements SocialRepository {
  final List<(String, String, String)> sentDirectMessages = [];
  bool activeBlock = false;

  @override
  Future<bool> hasActiveBlock({
    required String userId,
    required String otherUserId,
  }) async => activeBlock;

  @override
  Future<void> sendDirectMessage({
    required AppUser sender,
    required AppUser recipient,
    required String body,
  }) async {
    sentDirectMessages.add((sender.id, recipient.id, body));
  }
}

class _StaticPrivateCallController extends PrivateCallController {
  _StaticPrivateCallController(this._initial);

  final PrivateCallState _initial;

  @override
  PrivateCallState build() => _initial;
}

AppUser _makeUser(
  String id, {
  String displayName = 'لاعب',
  CallPrivacy callPrivacy = CallPrivacy.friendsOnly,
  bool isBanned = false,
}) => AppUser(
  id: id,
  email: '$id@example.com',
  displayName: displayName,
  handle: id,
  gender: Gender.male,
  bio: '',
  presence: Presence.online,
  callPrivacy: callPrivacy,
  isBanned: isBanned,
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('CallPrivacy & AppUser', () {
    test('defaults missing callPrivacy to friendsOnly', () {
      final user = AppUser.fromData(
        id: 'u1',
        data: {'displayName': 'Ahmad', 'handle': 'ahmad'},
      );
      expect(user.callPrivacy, CallPrivacy.friendsOnly);
      expect(
        user.allowsCallFrom(isFriend: true, isBlocked: false),
        isTrue,
      );
      expect(
        user.allowsCallFrom(isFriend: false, isBlocked: false),
        isFalse,
      );
    });

    test('enforces everyone, nobody, and block restrictions', () {
      final openUser = _makeUser('u2', callPrivacy: CallPrivacy.everyone);
      expect(
        openUser.allowsCallFrom(isFriend: false, isBlocked: false),
        isTrue,
      );
      expect(
        openUser.allowsCallFrom(isFriend: true, isBlocked: true),
        isFalse,
      );

      final offUser = _makeUser('u3', callPrivacy: CallPrivacy.nobody);
      expect(
        offUser.allowsCallFrom(isFriend: true, isBlocked: false),
        isFalse,
      );
    });
  });

  group('Localization across 4 languages for calls & canned replies', () {
    final arabicRegex = RegExp(r'[\u0600-\u06FF]');

    test('all 5 default quick replies translate cleanly to en, fr, es', () {
      for (final code in ['en', 'fr', 'es']) {
        final strings = AppStrings.forLanguageCode(code);
        for (final key in kDefaultCallQuickReplies) {
          final translated = strings.text(key);
          expect(translated.trim(), isNotEmpty);
          expect(
            arabicRegex.hasMatch(translated),
            isFalse,
            reason: 'Missing or untranslated quick reply "$key" in $code',
          );
        }
      }
    });
  });

  group('Universal Room Voice Interruption Policy', () {
    test('ignores AudioInterruptionType.duck so TalkBack never kicks user', () {
      final duckBegin = AudioInterruptionEvent(true, AudioInterruptionType.duck);
      expect(
        shouldSuspendRoomVoiceForAudioInterruption(
          duckBegin,
          isInRoomVoice: true,
          isPrivateCallActive: false,
        ),
        isFalse,
      );
    });

    test('suspends room voice on pause event (WhatsApp/Phone) when not in GamePlanet call', () {
      final pauseBegin = AudioInterruptionEvent(
        true,
        AudioInterruptionType.pause,
      );
      expect(
        shouldSuspendRoomVoiceForAudioInterruption(
          pauseBegin,
          isInRoomVoice: true,
          isPrivateCallActive: false,
        ),
        isTrue,
      );
      expect(
        shouldSuspendRoomVoiceForAudioInterruption(
          pauseBegin,
          isInRoomVoice: true,
          isPrivateCallActive: true,
        ),
        isFalse,
      );
    });

    test('detects native MODE_IN_CALL start and return to normal for auto-rejoin', () {
      const inCarrierCall = CallAudioState(
        audioMode: 2,
        inCallMode: true,
        inCommunicationMode: false,
        hasCommunicationCapture: false,
        activeRecordingCount: 0,
      );
      const idleAudio = CallAudioState(
        audioMode: 0,
        inCallMode: false,
        inCommunicationMode: false,
        hasCommunicationCapture: false,
        activeRecordingCount: 0,
      );
      expect(
        shouldSuspendRoomVoiceForNativeCallState(
          inCarrierCall,
          isInRoomVoice: true,
          isPrivateCallActive: false,
        ),
        isTrue,
      );
      expect(
        shouldResumeRoomVoiceFromExternalCall(
          callAudioState: inCarrierCall,
          isSuspendedForExternalCall: true,
          isPrivateCallActive: false,
        ),
        isFalse,
      );
      expect(
        shouldResumeRoomVoiceFromExternalCall(
          callAudioState: idleAudio,
          isSuspendedForExternalCall: true,
          isPrivateCallActive: false,
        ),
        isTrue,
      );
    });
  });

  group('PrivateCallController state flows', () {
    test('refuses dialing target when callPrivacy is nobody', () async {
      final caller = _makeUser('caller_1', displayName: 'Caller');
      final target = _makeUser(
        'target_1',
        displayName: 'Target',
        callPrivacy: CallPrivacy.nobody,
      );
      final fakeRepo = _FakeCallRepository();
      final fakeService = _FakeCallService();

      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(() => _FakeAuthController(caller)),
          settingsControllerProvider.overrideWith(
            () => _FakeSettingsController(const AppSettings.defaults()),
          ),
          privateCallRepositoryProvider.overrideWithValue(fakeRepo),
          privateCallServiceProvider.overrideWithValue(fakeService),
          privateCallAudioCueServiceProvider.overrideWithValue(
            _FakeCallAudioCueService(),
          ),
          voiceRoomControllerProvider.overrideWith(
            _RecordingVoiceRoomController.new,
          ),
        ],
      );
      addTearDown(container.dispose);

      await container
          .read(privateCallControllerProvider.notifier)
          .startOutgoingCall(
            targetUser: target,
            isFriend: true,
            isBlocked: false,
          );
      expect(container.read(privateCallControllerProvider).phase, PrivateCallPhase.idle);
      expect(fakeRepo.records, isEmpty);
    });

    test('outgoing call suspends room, connects WebRTC, toggles mic/speaker/minimize, and resumes muted on end', () async {
      final caller = _makeUser('caller_1', displayName: 'Caller');
      final target = _makeUser(
        'target_2',
        displayName: 'Target Friend',
        callPrivacy: CallPrivacy.friendsOnly,
      );
      final fakeRepo = _FakeCallRepository();
      final fakeService = _FakeCallService();
      final roomCtrl = _RecordingVoiceRoomController();

      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(() => _FakeAuthController(caller)),
          settingsControllerProvider.overrideWith(
            () => _FakeSettingsController(const AppSettings.defaults()),
          ),
          privateCallRepositoryProvider.overrideWithValue(fakeRepo),
          privateCallServiceProvider.overrideWithValue(fakeService),
          privateCallAudioCueServiceProvider.overrideWithValue(
            _FakeCallAudioCueService(),
          ),
          voiceRoomControllerProvider.overrideWith(() => roomCtrl),
        ],
      );
      addTearDown(container.dispose);

      final callNotifier = container.read(privateCallControllerProvider.notifier);
      await callNotifier.startOutgoingCall(
        targetUser: target,
        isFriend: true,
        isBlocked: false,
      );

      expect(roomCtrl.suspendCalls, [VoiceCallInterruptionSource.privateCall]);
      expect(roomCtrl.ownershipChanges, [true]);
      expect(
        container.read(privateCallControllerProvider).phase,
        PrivateCallPhase.outgoingRinging,
      );

      callNotifier.minimizeCall();
      expect(container.read(privateCallControllerProvider).isMinimized, isTrue);
      callNotifier.expandCall();
      expect(container.read(privateCallControllerProvider).isMinimized, isFalse);

      await callNotifier.toggleMicrophone();
      expect(fakeService.muted, isTrue);
      expect(
        container.read(privateCallControllerProvider).isMicrophoneMuted,
        isTrue,
      );

      await callNotifier.toggleSpeakerphone();
      expect(fakeService.speaker, isTrue);
      expect(
        container.read(privateCallControllerProvider).isSpeakerphoneOn,
        isTrue,
      );

      // محاكاة قبول الطرف الآخر ونجاح P2P
      final callId = container.read(privateCallControllerProvider).callId!;
      await fakeRepo.acceptCall(callId: callId, answerSdp: 'answer_sdp');
      await Future<void>.delayed(Duration.zero);
      expect(
        container.read(privateCallControllerProvider).phase,
        PrivateCallPhase.connecting,
      );
      fakeService.peerConnectedCallback?.call();
      await Future<void>.delayed(Duration.zero);

      expect(
        container.read(privateCallControllerProvider).phase,
        PrivateCallPhase.connected,
      );

      await callNotifier.endCall();
      expect(fakeService.hangupSent, isTrue);
      expect(fakeService.disposed, isTrue);
      expect(
        container.read(privateCallControllerProvider).phase,
        PrivateCallPhase.idle,
      );
      expect(roomCtrl.resumeCalls, [VoiceCallInterruptionSource.privateCall]);
    });

    test('incoming rejectWithMessage marks call rejected and sends direct message', () async {
      final callee = _makeUser('callee_1', displayName: 'Callee');
      final caller = _makeUser('caller_9', displayName: 'Caller Nine');
      final fakeRepo = _FakeCallRepository()
        ..records['call_in_1'] = const PrivateCallRecord(
          callId: 'call_in_1',
          callerId: 'caller_9',
          calleeId: 'callee_1',
          callerDisplayName: 'Caller Nine',
          calleeDisplayName: 'Callee',
          status: PrivateCallStatus.ringing,
          offerSdp: 'offer_sdp',
        );
      final fakeSocial = _FakeSocialRepository();
      final fakeProfiles = _FakeUserProfileRepository({'caller_9': caller});
      final fakeService = _FakeCallService();

      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(() => _FakeAuthController(callee)),
          settingsControllerProvider.overrideWith(
            () => _FakeSettingsController(const AppSettings.defaults()),
          ),
          privateCallRepositoryProvider.overrideWithValue(fakeRepo),
          privateCallServiceProvider.overrideWithValue(fakeService),
          privateCallAudioCueServiceProvider.overrideWithValue(
            _FakeCallAudioCueService(),
          ),
          userProfileRepositoryProvider.overrideWithValue(fakeProfiles),
          socialRepositoryProvider.overrideWithValue(fakeSocial),
          voiceRoomControllerProvider.overrideWith(
            _RecordingVoiceRoomController.new,
          ),
        ],
      );
      addTearDown(container.dispose);

      final notifier = container.read(privateCallControllerProvider.notifier);
      await notifier.handleIncomingCallPush(
        callId: 'call_in_1',
        callerId: 'caller_9',
        callerDisplayName: 'Caller Nine',
        fromSystemNotification: true,
      );

      expect(
        container.read(privateCallControllerProvider).phase,
        PrivateCallPhase.incomingRinging,
      );

      await notifier.rejectWithMessage(messageBody: 'أنا لست متاحاً الآن');

      expect(
        container.read(privateCallControllerProvider).phase,
        PrivateCallPhase.idle,
      );
      expect(fakeSocial.sentDirectMessages, [
        ('callee_1', 'caller_9', 'أنا لست متاحاً الآن'),
      ]);
      expect(
        fakeRepo.terminalUpdates,
        contains(('call_in_1', PrivateCallStatus.rejected, true)),
      );
    });

    test('stranger with CallPrivacy.everyone succeeds while active block rejects outgoing call', () async {
      final caller = _makeUser('caller_s1', displayName: 'Caller');
      final openStranger = _makeUser(
        'stranger_open',
        displayName: 'Open Stranger',
        callPrivacy: CallPrivacy.everyone,
      );
      final fakeRepo = _FakeCallRepository();
      final fakeService = _FakeCallService();
      final fakeSocial = _FakeSocialRepository()..activeBlock = true;
      final roomCtrl = _RecordingVoiceRoomController();

      final container = ProviderContainer(
        overrides: [
          authControllerProvider.overrideWith(() => _FakeAuthController(caller)),
          settingsControllerProvider.overrideWith(
            () => _FakeSettingsController(const AppSettings.defaults()),
          ),
          privateCallRepositoryProvider.overrideWithValue(fakeRepo),
          privateCallServiceProvider.overrideWithValue(fakeService),
          privateCallAudioCueServiceProvider.overrideWithValue(
            _FakeCallAudioCueService(),
          ),
          socialRepositoryProvider.overrideWithValue(fakeSocial),
          voiceRoomControllerProvider.overrideWith(() => roomCtrl),
        ],
      );
      addTearDown(container.dispose);

      // حظر فعّال: يرفض بدء المكالمة تماماً ولو كانت خصوصية الهدف «الجميع»
      final notifier = container.read(privateCallControllerProvider.notifier);
      await notifier.startOutgoingCall(
        targetUser: openStranger,
        isFriend: false,
        isBlocked: false,
      );
      expect(
        container.read(privateCallControllerProvider).phase,
        PrivateCallPhase.idle,
      );

      // غريب غير محظور ومفعّل «الجميع»: تنجح المكالمة
      fakeSocial.activeBlock = false;
      await notifier.startOutgoingCall(
        targetUser: openStranger,
        isFriend: false,
        isBlocked: false,
      );
      expect(
        container.read(privateCallControllerProvider).phase,
        PrivateCallPhase.outgoingRinging,
      );
      await notifier.endCall();
    });
  });

  group('UI Widget Contracts', () {
    testWidgets('incoming card shows ONLY caller title + 3 buttons until Reject With Message is tapped', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsControllerProvider.overrideWith(
              () => _FakeSettingsController(
                const AppSettings.defaults().copyWith(
                  language: AppLanguage.arabic,
                ),
              ),
            ),
            privateCallControllerProvider.overrideWith(
              () => _StaticPrivateCallController(
                const PrivateCallState(
                  phase: PrivateCallPhase.incomingRinging,
                  callId: 'call_ui_1',
                  peerId: 'p1',
                  peerDisplayName: 'سعيد',
                  isIncoming: true,
                ),
              ),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const Scaffold(
              body: Stack(
                fit: StackFit.expand,
                children: [PrivateCallGlobalOverlay()],
              ),
            ),
          ),
        ),
      );

      expect(find.text('سعيد يتصل بك'), findsOneWidget);
      expect(find.text('قبول'), findsOneWidget);
      expect(find.text('رفض'), findsOneWidget);
      expect(find.text('رفض مع إرسال رسالة'), findsOneWidget);
      // الرسائل السريعة لا تظهر مسطّحة قبل الضغط
      expect(find.text('أنا لست متاحاً الآن'), findsNothing);

      await tester.tap(find.text('رفض مع إرسال رسالة'));
      await tester.pumpAndSettle();

      // بعد الضغط تظهر الرسائل الخمس الاحترافية
      for (final reply in kDefaultCallQuickReplies) {
        expect(find.text(reply), findsOneWidget);
      }
    });

    testWidgets('PublicProfileScreen hides call button when callPrivacy is nobody or non-friend on friendsOnly', (tester) async {
      final viewer = _makeUser('viewer', displayName: 'Viewer');
      final nobodyUser = _makeUser(
        'nobody',
        displayName: 'No Calls',
        callPrivacy: CallPrivacy.nobody,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(() => _FakeAuthController(viewer)),
            settingsControllerProvider.overrideWith(
              () => _FakeSettingsController(
                const AppSettings.defaults().copyWith(
                  language: AppLanguage.arabic,
                ),
              ),
            ),
            userProfileByIdProvider('nobody').overrideWith(
              (ref) => nobodyUser,
            ),
            friendshipProvider((userId: 'viewer', otherUserId: 'nobody'))
                .overrideWith(
                  (ref) => Stream.value(
                    Friendship(
                      requestId: 'r1',
                      user: nobodyUser,
                      status: FriendshipStatus.accepted,
                      createdAt: DateTime(2026),
                    ),
                  ),
                ),
          ],
          child: MaterialApp.router(
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: GoRouter(
              initialLocation: '/',
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, _) => const PublicProfileScreen(userId: 'nobody'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('إرسال رسالة خاصة'), findsOneWidget);
      expect(find.text('طلب مكالمة صوتية'), findsNothing);
    });

    testWidgets('PublicProfileScreen shows call button before direct message for allowed friends', (tester) async {
      final viewer = _makeUser('viewer', displayName: 'Viewer');
      final friendUser = _makeUser(
        'friend1',
        displayName: 'Allowed Friend',
        callPrivacy: CallPrivacy.friendsOnly,
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(() => _FakeAuthController(viewer)),
            settingsControllerProvider.overrideWith(
              () => _FakeSettingsController(
                const AppSettings.defaults().copyWith(
                  language: AppLanguage.arabic,
                ),
              ),
            ),
            userProfileByIdProvider('friend1').overrideWith(
              (ref) => friendUser,
            ),
            friendshipProvider((userId: 'viewer', otherUserId: 'friend1'))
                .overrideWith(
                  (ref) => Stream.value(
                    Friendship(
                      requestId: 'r2',
                      user: friendUser,
                      status: FriendshipStatus.accepted,
                      createdAt: DateTime(2026),
                    ),
                  ),
                ),
          ],
          child: MaterialApp.router(
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: GoRouter(
              initialLocation: '/',
              routes: [
                GoRoute(
                  path: '/',
                  builder: (_, _) => const PublicProfileScreen(userId: 'friend1'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('طلب مكالمة صوتية'), findsOneWidget);
      expect(find.text('إرسال رسالة خاصة'), findsOneWidget);
    });

    testWidgets('PublicProfileScreen lets stranger with CallPrivacy.everyone call, hides for blocked/friendsOnly', (tester) async {
      final viewer = _makeUser('viewer', displayName: 'Viewer');
      final openStranger = _makeUser(
        'stranger1',
        displayName: 'Open Stranger',
        callPrivacy: CallPrivacy.everyone,
      );
      final friendsOnlyStranger = _makeUser(
        'stranger2',
        displayName: 'Closed Stranger',
        callPrivacy: CallPrivacy.friendsOnly,
      );

      Future<void> pumpProfile(
        AppUser target, {
        Friendship? relation,
        BlockRelationState blockState = const BlockRelationState(),
      }) async {
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              authControllerProvider.overrideWith(() => _FakeAuthController(viewer)),
              settingsControllerProvider.overrideWith(
                () => _FakeSettingsController(
                  const AppSettings.defaults().copyWith(
                    language: AppLanguage.arabic,
                  ),
                ),
              ),
              userProfileByIdProvider(target.id).overrideWith((ref) => target),
              friendshipProvider((userId: 'viewer', otherUserId: target.id))
                  .overrideWith((ref) => Stream.value(relation)),
              blockRelationProvider((userId: 'viewer', otherUserId: target.id))
                  .overrideWith((ref) => Stream.value(blockState)),
            ],
            child: MaterialApp.router(
              locale: const Locale('ar'),
              supportedLocales: const [Locale('ar')],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              routerConfig: GoRouter(
                initialLocation: '/',
                routes: [
                  GoRoute(
                    path: '/',
                    builder: (_, _) => PublicProfileScreen(userId: target.id),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      // 1. غريب يسمح للجميع -> يظهر زر طلب المكالمة
      await pumpProfile(openStranger);
      expect(find.text('طلب مكالمة صوتية'), findsOneWidget);

      // 2. غريب للأصدقاء فقط -> يختفي زر طلب المكالمة تماماً
      await pumpProfile(friendsOnlyStranger);
      expect(find.text('طلب مكالمة صوتية'), findsNothing);

      // 3. شخص أنا حظرته حتى لو عامل «الجميع» -> يختفي الاتصال والرسالة وطلب الصداقة ويبقى فك الحظر
      await pumpProfile(
        openStranger,
        relation: Friendship(
          requestId: 'blk1',
          user: openStranger,
          status: FriendshipStatus.blocked,
          createdAt: DateTime(2026),
        ),
        blockState: const BlockRelationState(blockedByMe: true),
      );
      expect(find.text('طلب مكالمة صوتية'), findsNothing);
      expect(find.text('إرسال رسالة خاصة'), findsNothing);
      expect(find.text('إرسال طلب صداقة'), findsNothing);
      expect(find.text('فك الحظر'), findsOneWidget);

      // 4. شخص حظرني هو (عبر blockedUsers حتى لو علاقة friendships ليست blockedByOther) -> يختفي الملف بالكامل
      await pumpProfile(
        openStranger,
        relation: null,
        blockState: const BlockRelationState(blockedByOther: true),
      );
      expect(find.text('هذا الملف لم يعد متاحاً.'), findsOneWidget);
      expect(find.text('طلب مكالمة صوتية'), findsNothing);
      expect(find.text('إرسال طلب صداقة'), findsNothing);
      expect(find.text('إرسال رسالة خاصة'), findsNothing);
    });

    testWidgets('Minimized call pill displays peer name, duration timer, and open button cleanly', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsControllerProvider.overrideWith(
              () => _FakeSettingsController(
                const AppSettings.defaults().copyWith(
                  language: AppLanguage.arabic,
                ),
              ),
            ),
            privateCallControllerProvider.overrideWith(
              () => _StaticPrivateCallController(
                const PrivateCallState(
                  phase: PrivateCallPhase.connected,
                  callId: 'call_ui_min',
                  peerId: 'p3',
                  peerDisplayName: 'ياسين',
                  isMinimized: true,
                  elapsedSeconds: 84,
                ),
              ),
            ),
          ],
          child: const MaterialApp(
            locale: Locale('ar'),
            supportedLocales: [Locale('ar')],
            localizationsDelegates: [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Scaffold(
              body: Stack(
                fit: StackFit.expand,
                children: [PrivateCallGlobalOverlay()],
              ),
            ),
          ),
        ),
      );

      expect(find.text('ياسين'), findsOneWidget);
      expect(find.text('01:24'), findsOneWidget);
      expect(find.text('فتح المكالمة'), findsOneWidget);
    });

    testWidgets('Full call screen replaces connecting text with live call duration when connected', (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsControllerProvider.overrideWith(
              () => _FakeSettingsController(
                const AppSettings.defaults().copyWith(
                  language: AppLanguage.arabic,
                ),
              ),
            ),
            privateCallControllerProvider.overrideWith(
              () => _StaticPrivateCallController(
                const PrivateCallState(
                  phase: PrivateCallPhase.connected,
                  callId: 'call_ui_2',
                  peerId: 'p2',
                  peerDisplayName: 'مراد',
                  elapsedSeconds: 65,
                ),
              ),
            ),
          ],
          child: const MaterialApp(
            locale: Locale('ar'),
            supportedLocales: [Locale('ar')],
            localizationsDelegates: [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Scaffold(
              body: Stack(
                fit: StackFit.expand,
                children: [PrivateCallGlobalOverlay()],
              ),
            ),
          ),
        ),
      );

      expect(find.text('تصغير المكالمة'), findsOneWidget);
      expect(find.text('01:05'), findsOneWidget);
      expect(find.text('جاري الاتصال...'), findsNothing);
      expect(find.text('إغلاق الميكروفون'), findsOneWidget);
      expect(find.text('إنهاء المكالمة'), findsOneWidget);
    });
  });
}
