import 'room_detail/phone_audio_share_dialog.dart';

// ignore_for_file: deprecated_member_use, invalid_use_of_protected_member
import 'dart:async';
import 'dart:math' as math;

import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/accessibility/game_announcer.dart';
import '../../../core/accessibility/speaking_announcer.dart';
import '../../../core/async/serial_operation_queue.dart';
import '../../../core/audio/audio_feedback_service.dart';
import '../../../core/audio/startup_audio_controller.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/network/server_latency_monitor.dart';
import '../../../core/presence/application_presence_client.dart';
import '../../../core/presence/application_presence_controller.dart';
import '../../../core/rooms/room_presence_client.dart';
import '../../../core/rooms/room_recovery_memory.dart';
import '../../../core/theme/gameplanet_semantics.dart';
import '../../../core/theme/gameplanet_depth.dart';
import '../../../core/theme/gameplanet_tokens.dart';
import '../../../core/theme/gameplanet_typography.dart';
import '../../../shared/widgets/gameplanet_ui.dart';
import '../../../core/voice/agora_voice_service.dart';

import '../../../core/router/app_router.dart';
import '../../../shared/models/app_user.dart';
import '../../../shared/models/banned_room_member.dart';
import '../../../shared/models/chat_message.dart';
import '../../../shared/models/friendship.dart';
import '../../../shared/models/game_definition.dart';
import '../../../shared/models/goalball_match.dart';
import '../../../shared/models/ninety_nine_match.dart';
import '../../../shared/models/room.dart';
import '../../../shared/models/room_invitation.dart';
import '../../../shared/models/room_join_request.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';
import '../../../shared/widgets/gameplanet_speaking_ring.dart';
import '../../auth/application/session_controller.dart';
import '../../games/data/goalball_live_client.dart';
import '../../games/data/ninety_nine_live_client.dart';

// **لا استيراد لأي وحدة لعبة هنا.** هذه الشاشة مشتركة بين كل الألعاب، وكانت
// تستورد عميل حجر ورقة مقص ودوالّها مباشرةً — وهو ما جعل كل لعبة جديدة تحتاج
// تعديل ملف غرفة. الآن كل ما تحتاجه يأتي من `ImportedGamesRegistry`.
import '../../games/imported/imported_game_integration.dart';
import '../../games/imported/imported_games_registry.dart';
import '../../games/presentation/goalball_gesture_layer.dart';
// منطق الإيماءات **الخالص** (بلا Flutter): منه يُقرأ فتح نافذة التوقّع الزمنية
// كي يحكم العميل بالشروط نفسها التي يحكم بها الخادم — مصدر واحد لا نسختان.
import '../../games/domain/goalball_gesture_logic.dart';
import '../../games/presentation/ninety_nine_gesture_layer.dart';
import '../../settings/application/settings_controller.dart';
import '../application/active_room_controller.dart';
import '../application/room_switch.dart';
import '../application/room_voice_availability.dart';
import '../application/rooms_controller.dart';
import '../application/voice_room_controller.dart';
import '../data/firestore_rooms_repository.dart';
import '../data/room_invitation_repository.dart';
import '../../social/data/social_repository.dart';
import '../../users/data/user_directory_client.dart';
import '../../users/presentation/friend_room_status.dart';
import '../../../core/accessibility/modal_accessibility.dart';

part 'room_detail/room_detail_goalball.dart';
part 'room_detail/room_detail_ninety_nine.dart';
part 'room_detail/room_detail_voice.dart';
part 'room_detail/room_detail_presence.dart';
part 'room_detail/room_detail_dialogs.dart';
part 'room_detail/room_detail_people.dart';
part 'room_detail/room_detail_controls.dart';

class RoomDetailScreen extends ConsumerStatefulWidget {
  const RoomDetailScreen({super.key, required this.roomId});

  final String roomId;

  @override
  ConsumerState<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends ConsumerState<RoomDetailScreen>
    with WidgetsBindingObserver {
  // قفل محلي يبدأ عند تشغيل مؤثر الحسم، ويكمل وقت الخادم كي لا يستطيع اللاعب
  // التالي التحضير قبل أن يسمع ملف الصد أو الهدف كاملاً على جهازه.

  final _scaffoldKey = GlobalKey<ScaffoldState>();
  Set<String>? _knownRoomMessageIds;
  String? _lastPublishedVoiceStatusKey;
  bool? _knownServerOnline;
  Timer? _serverConnectionDebounceTimer;
  bool? _lastPublishedServerOnlineToFirestore;
  bool _wasCurrentUserMember = false;
  bool _isLeavingRoom = false;
  String? _removalHandledForRoomId;
  String? _autoVoiceJoinRequestedForRoomId;
  String? _manualVoiceLeaveRoomId;
  String? _cachedActiveRoomIdForDispose;
  bool _isDeactivatedForDispose = false;
  ApplicationPresenceController? _cachedPresenceControllerForDispose;
  GoalballLiveClient? _cachedGoalballClientForDispose;
  NinetyNineLiveClient? _cachedNinetyNineClientForDispose;
  AudioFeedbackService? _cachedAudioFeedbackForDispose;
  GameAnnouncer? _cachedGameAnnouncerForDispose;
  Room? _cachedRoomForDispose;
  String? _cachedUserIdForDispose;
  RoomsRepository? _cachedRoomsRepoForDispose;
  String? _goalballConnectionRoomId;
  StreamSubscription<GoalballLiveEvent>? _goalballEventsSubscription;
  GoalballMatch? _liveGoalballMatch;
  String? _ninetyNineConnectionRoomId;
  StreamSubscription<NinetyNineLiveEvent>? _ninetyNineEventsSubscription;
  NinetyNineMatch? _liveNinetyNineMatch;
  String? _importedGameConnectionRoomId;
  String? _importedGameSyncSignature;
  StreamSubscription<Map<String, dynamic>>? _importedGameEventsSubscription;
  ImportedGameRegistration? _connectedImportedGame;
  String? _preparedGoalballRoundKey;
  String? _activeGoalballThrowKey;
  final Set<String> _playedGoalballAudioEventKeys = <String>{};
  int _goalballEffectPrepareReadyAt = 0;
  int _goalballEffectThrowReadyAt = 0;

  /// لحظة وصول إعلان الرمية الجارية، ومدة صوتها — أساس **نافذة التوقّع**.
  ///
  /// التوقّع (اتجاه الصدّ المتوقّع) لا يُمنح سلطته إلا في **آخر 50% من الرمية**،
  /// وهي اللحظة نفسها التي يفتح فيها الخادم نافذة الصدّ (`defenseWindowRatio`).
  /// وخارجها المحور الغالب وحده يحكم، فلا تُقلب إيماءة جانبية صريحة إلى `up`.
  ///
  /// **ولماذا اللحظة المحلية لا حقل من الخادم؟** لأن ما يهمّ هو **ما سمعه اللاعب**:
  /// صوت الرمية يبدأ عند استقبال الحدث، فالإيماءة تُقاس من اللحظة التي دخل فيها
  /// الصوت أذنَه — لا من لحظة إرسال الخادم (فرق زمن الشبكة يقصّر النافذة ظلماً).
  int _goalballThrowAnnouncedAt = 0;
  double _goalballThrowIntervalMs = 0;
  final FocusNode _ninetyNinePostStartFocusNode = FocusNode(
    debugLabel: 'ninety-nine-post-start-focus',
  );
  Timer? _roomPresenceTimer;
  String? _roomPresenceRoomId;
  bool _roomPresenceVoiceWasActive = false;

  /// سياسة الإعلان المسموع عن من أخذ الكلام، وحالة الزمن التي تغذّيها.
  final SpeakingAnnouncementPolicy _speakingAnnouncementPolicy =
      SpeakingAnnouncementPolicy();
  DateTime? _lastSpeakingAnnouncementTick;

  /// طابور كتابات ذاكرة الاستعادة — **محدود المهلة** لا سلسلة خام.
  ///
  /// كان `Future<void> _recoveryWrite = Future<void>.value();` ثم يُسند من نفسه
  /// بـ`.then(` في ثلاثة مواضع (`_queueRoomRecoverySave` / `_queueRecoveryClear`
  /// / `_queueRoomRecoveryTouch`) — **نفس الشكل المسموم** الذي عطّل الميكروفون
  /// (انظر `core/async/serial_operation_queue.dart`).
  ///
  /// **وهذا الموضع أخطرها** لأن خروج الغرفة **ينتظر** هذا الطابور أولاً
  /// (`await _recoveryWrite.pending` في `_RoomDetailPresence`)، فتعطّله يُجمّد
  /// ما بعده كله: مسح الذاكرة، ثم `RoomPresenceClient().leave`، ثم القلب
  /// `clearActiveRoom` — **وهو مصدر «الغرفة السابقة» في قوائم الحاضرين** — ثم
  /// حذف الغرفة/نقل الملكية، ثم `voiceController.disconnect()`. أي أن تعطّله
  /// يُنتج **غرفة شبح + حضوراً في غرفة غادرها اللاعب + ميكروفوناً معلّقاً**،
  /// وهي ثلاثتها في شكاوى اللاعبين.
  final SerialOperationQueue _recoveryWrite = SerialOperationQueue(
    operationTimeout: const Duration(seconds: 10),
  );
  String? _lastRecoverySaveKey;
  bool _isAcceptingInvitation = false;
  bool _pendingStartupRoomEntrySound = false;
  Future<void>? _startupRecoveryAudioFuture;
  final Set<String> _handledMoveOfferIds = <String>{};
  bool _isMovePromptOpen = false;
  bool _isExecutingRoomMove = false;
  BuildContext? _activeActionsSheetContext;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _claimStartupRecoveryWelcomeAudio();
    });
  }

  void _claimStartupRecoveryWelcomeAudio() {
    final shouldPlay = ref
        .read(startupWelcomeAudioProvider.notifier)
        .takeQueuedWelcome();
    if (!shouldPlay) return;
    _pendingStartupRoomEntrySound = true;
    // عند استعادة الغرفة مباشرة من الإقلاع نُسمع أولاً صوت نجاح الدخول إلى
    // التطبيق، ثم يتلوه صوت الانضمام إلى الغرفة عند تأكّد العضوية.
    _startupRecoveryAudioFuture = () async {
      final audio = ref.read(audioFeedbackProvider);
      await audio.stopIntroLoop();
      if (!mounted || _isLeavingRoom) return;
      await audio.play(AppSound.loginSuccess);
    }();
  }

  void _maybePlayRecoveredRoomEntrySound() {
    if (!_pendingStartupRoomEntrySound || _isLeavingRoom) return;
    _pendingStartupRoomEntrySound = false;
    final previous = _startupRecoveryAudioFuture ?? Future<void>.value();
    _startupRecoveryAudioFuture = () async {
      await previous;
      if (!mounted || _isLeavingRoom) return;
      await ref.read(audioFeedbackProvider).play(AppSound.roomMemberJoined);
    }();
  }

  Future<void> _waitStartupRecoveryAudioIfPending() async {
    final pending = _startupRecoveryAudioFuture;
    if (pending != null) {
      await pending;
    }
  }

  @override
  void deactivate() {
    _isDeactivatedForDispose = true;
    try {
      _cachedActiveRoomIdForDispose = ref.read(activeRoomIdProvider);
      _cachedPresenceControllerForDispose =
          ref.read(applicationPresenceControllerProvider.notifier);
      _cachedGoalballClientForDispose = ref.read(goalballLiveClientProvider);
      _cachedNinetyNineClientForDispose =
          ref.read(ninetyNineLiveClientProvider);
      _cachedAudioFeedbackForDispose = ref.read(audioFeedbackProvider);
      _cachedGameAnnouncerForDispose = ref.read(gameAnnouncerProvider);
      _cachedRoomForDispose =
          ref.read(roomDetailsProvider(widget.roomId)).asData?.value;
      _cachedUserIdForDispose = ref.read(authControllerProvider).user?.id;
      _cachedRoomsRepoForDispose = ref.read(roomsRepositoryProvider);
    } catch (_) {}
    super.deactivate();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _serverConnectionDebounceTimer?.cancel();
    _roomPresenceTimer?.cancel();
    final roomId = _roomPresenceRoomId;
    // **`dispose` لا يعني المغادرة — والخلط بينهما يُخرج اللاعب من غرفته.**
    //
    // كانت هذه الكتلة تعمل بلا شرط: أي إعادة بناء للمسار (استبدال، أو دفع
    // شاشة أخرى فوقها ثم إزالتها، أو تغيّر مفتاح الودجة) تُطلق
    // `RoomPresenceClient().disconnected` وتكتب «في الرئيسية الآن» للغرفة
    // النشطة نفسها. فيسمع الحاضرون «فقد الاتصال» عن عضو واقف بينهم، ويُكتب
    // في وثيقة المستخدم أنه في الرئيسية وهو في الغرفة.
    //
    // والشرط: هل الغرفة التي تُغلق شاشتها ما زالت هي النشطة للمستخدم؟ إن
    // نعم، فلم يغادر — لا شيء يُعلَن. وإن لا، فالانتقال أو الخروج وقع فعلاً
    // والغرفة النشطة صارت غيرها، فإعلان الخروج عن **الغرفة القديمة** صحيح.
    final activeRoomId = _isDeactivatedForDispose
        ? _cachedActiveRoomIdForDispose
        : ref.read(activeRoomIdProvider);
    if (roomId != null && activeRoomId != roomId) {
      final audioFeedback = _cachedAudioFeedbackForDispose;
      if (audioFeedback != null) {
        unawaited(audioFeedback.stopAllRoomGameAudio());
      }
      final gameAnnouncer = _cachedGameAnnouncerForDispose;
      if (gameAnnouncer != null) {
        unawaited(gameAnnouncer.stop());
      }
      unawaited(
        RoomPresenceClient().disconnected(
          roomId: roomId,
          restoreVoice: _roomPresenceVoiceWasActive,
        ),
      );
      // تمرّ النبضة عبر المتحكّم لا مباشرةً: كي تتّسق حالته المحلية مع
      // الخادم (`null`)، فلا يبقى محتفظاً بغرفة غادرها اللاعب. لو أرسلنا
      // `clearActiveRoom` من هنا فقط لبقيت حالته «room-1» فتُسقِط النبضة
      // التالية المباشرة إلى الغرفة نفسها لو عاد إليها فوراً.
      final presenceController = _cachedPresenceControllerForDispose;
      if (presenceController != null) {
        unawaited(presenceController.publishActiveRoom(null));
      }
    }
    _goalballEventsSubscription?.cancel();
    _ninetyNineEventsSubscription?.cancel();
    _importedGameEventsSubscription?.cancel();
    _ninetyNinePostStartFocusNode.dispose();
    final goalballClient = _cachedGoalballClientForDispose;
    if (goalballClient != null) {
      unawaited(goalballClient.disconnect());
    }
    final ninetyNineClient = _cachedNinetyNineClientForDispose;
    if (ninetyNineClient != null) {
      unawaited(ninetyNineClient.disconnect());
    }
    // إغلاق عميل اللعبة المستوردة يأتي من تسجيلها لا من اسم مكتوب هنا.
    _connectedImportedGame?.dispose?.call(roomId: widget.roomId);
    _syncGameActive(false, useCachedRefs: true);
    super.dispose();
  }

  void _syncGameActive(bool isGameActive, {bool useCachedRefs = false}) {
    final room = useCachedRefs
        ? _cachedRoomForDispose
        : ref.read(roomDetailsProvider(widget.roomId)).asData?.value;
    final currentUserId = useCachedRefs
        ? _cachedUserIdForDispose
        : ref.read(authControllerProvider).user?.id;
    final roomsRepo = useCachedRefs
        ? _cachedRoomsRepoForDispose
        : ref.read(roomsRepositoryProvider);
    if (room != null &&
        currentUserId != null &&
        room.isOwner(currentUserId) &&
        roomsRepo != null) {
      if (room.isGameActive != isGameActive) {
        unawaited(
          roomsRepo.updateGameActive(
            roomId: widget.roomId,
            isGameActive: isGameActive,
          ),
        );
      }
    }
  }

  /// **الإخفاء ليس فقداناً، والإعداد وحده يحكم.**
  ///
  /// كان هنا إرسالٌ لخبر الانقطاع عند مجرّد إخفاء الشاشة، فكان كل من في الغرفة
  /// يرى «فلان فقد الاتصال» وأنت ما زلت معهم؛ ثم يُقال لك عند العودة «استعدت
  /// الاتصال» ولم تفقد شيئاً. أثران متناقضان من حدث واحد — كلاهما كاذب.
  ///
  /// والإصلاح: الإخفاء **يوقف النبضة عمداً** (فتبدأ مهلة الخادم من آخر نبضة
  /// معروفة) أو **يتركها تجري** إن سمحتَ بالعمل في الخلفية؛ والعودة **تعيدها**
  /// وتسأل الخادم عن الحال الحقيقية. وخبر الانقطاع يبقى في موضعه الصحيح وحده:
  /// مغادرة الغرفة فعلاً (`dispose`).
  ///
  /// **ولا يُذكر رمز الإرسال في تعليق هنا**: فاحص `tool/check_network_voice.py`
  /// يقرأ ما بعد سطر المعالج **خاماً** بلا نزع تعليقات، فالشرح يُقرأ دليلاً.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final roomId = _roomPresenceRoomId;
    if (roomId == null) return;
    if (state == AppLifecycleState.resumed) {
      _resumeRoomPresenceHeartbeat();
      return;
    }
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      // **الشرط: الإعداد وحده — لا شرط «وأنت في الدردشة الصوتية» فوقه.**
      // كان الفحص يشترط أن تكون متصلاً صوتياً فوق الإعداد، فمن سمح بالعمل في
      // الخلفية ولم يكن في الدردشة الصوتية كان يُعلَن فاقداً **فوراً**.
      final settings = ref.read(settingsControllerProvider);
      if (settings.allowBackgroundWork) return;
      _pauseRoomPresenceHeartbeat();
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    final roomState = ref.watch(roomDetailsProvider(widget.roomId));
    if (user == null || roomState.isLoading) {
      return GamePlanetScaffold(
        title: AppStrings.of(context).text('غرفة الدردشة'),
        showBackButton: true,
        body: Center(
          child: Semantics(
            liveRegion: true,
            label: AppStrings.of(context).text('جارٍ فتح الغرفة. انتظر لحظة.'),
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(
                    AppStrings.of(context).text('جارٍ فتح الغرفة. انتظر لحظة.'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final room = roomState.asData?.value;
    if (room == null) {
      _handleDeletedRoom();
      return GamePlanetScaffold(
        title: AppStrings.of(context).text('غرفة الدردشة'),
        showBackButton: true,
        body: Center(
          child: Text(AppStrings.of(context).text('هذه الغرفة لم تعد متاحة.')),
        ),
      );
    }

    final isOwner = room.isOwner(user.id);
    final isMember = room.isMember(user.id);
    final ownJoinRequest = !isMember
        ? ref
              .watch(
                roomJoinRequestProvider((roomId: room.id, userId: user.id)),
              )
              .asData
              ?.value
        : null;
    // من على الباب يخصّ الغرفة كلها لا المالك وحده: كل حاضر يسمع الطرق ويعرف
    // الاسم. القائمة تُقرأ للجميع، لكن `onJoinRequestsTap` يبقى `null` لغير
    // المالك فلا يستطيع فتح الباب — وهذا القيد الأمني الحقيقي في الخادم.
    final pendingRequests = isOwner
        ? ref.watch(roomJoinRequestsProvider(room.id)).asData?.value ??
              const <RoomJoinRequest>[]
        : const <RoomJoinRequest>[];
    final bannedMembers = isOwner
        ? ref.watch(roomBannedMembersProvider(room.id)).asData?.value ??
              const <BannedRoomMember>[]
        : const <BannedRoomMember>[];
    final voice = ref.watch(voiceRoomControllerProvider);
    // دعوة معلّقة موجّهة لهذا المستخدم في هذه الغرفة تحديداً.
    // ضروري لأن الضغط على إشعار الدعوة يوجّه إلى شاشة الغرفة مباشرة،
    // فيجب أن يجد هنا زرّ قبول واضحاً بدل رسالة «لست عضواً» المسدودة.
    final invitationsAsync = !isMember
        ? ref.watch(receivedRoomInvitationsProvider(user.id))
        : null;
    final isInvitationsLoading =
        !isMember && (invitationsAsync?.isLoading ?? false);
    final pendingInvitation = !isMember
        ? invitationsAsync?.asData?.value
              .where(
                (invitation) =>
                    invitation.roomId == room.id &&
                    invitation.status == InvitationStatus.pending,
              )
              .firstOrNull
        : null;
    final roomMessages = ref.watch(roomMessagesProvider(room.id)).asData?.value;
    final goalballMatch = room.type == RoomTableType.goalball
        ? _liveGoalballMatch
        : null;
    final ninetyNineMatch = room.type == RoomTableType.ninetyNine
        ? _liveNinetyNineMatch
        : null;
    final registeredGame = GameRegistry.byRoomType(room.type);
    final importedRegistration = ImportedGamesRegistry.byRoomType(room.type);
    final languageCode = Localizations.localeOf(context).languageCode;
    if (room.type == RoomTableType.goalball && isMember) {
      _ensureGoalballConnection(room);
    }
    if (room.type == RoomTableType.ninetyNine && isMember) {
      _ensureNinetyNineConnection(room);
    }
    // **لعبة مستوردة واحدة لا اسم لعبة بعينها.** كانت هنا ثلاثة شروط صريحة
    // آخرها لحجر ورقة مقص وحده، فكل لعبة جديدة تُنشأ غرفتها وتُبنى وتبدو
    // سليمة ثم لا تفتح WebSocket أبداً: لا لعب ولا بوتات ولا حالة.
    if (isMember) {
      _ensureImportedGameConnection(room);
    }
    final voiceConnected =
        voice.status == VoiceConnectionStatus.connected &&
        voice.roomId == room.id;
    final microphoneOpen = voiceConnected && !voice.isMicrophoneMuted;
    final currentMembership = room.members
        .where((member) => member.userId == user.id)
        .firstOrNull;
    final mutedByRoomOwner =
        !isOwner &&
        (room.muteAllMembers ||
            (currentMembership?.isVoiceMutedByOwner ?? false));
    final canUseVoiceChannel = canUseRoomVoiceChannel(room, userId: user.id);
    if (!canUseVoiceChannel &&
        _manualVoiceLeaveRoomId != room.id &&
        _autoVoiceJoinRequestedForRoomId == room.id) {
      _autoVoiceJoinRequestedForRoomId = null;
    }
    _maybeAutoJoinVoice(
      roomId: room.id,
      isMember: isMember,
      canUseVoiceChannel: canUseVoiceChannel,
      mutedByRoomOwner: mutedByRoomOwner,
      enabled:
          ref.watch(settingsControllerProvider).autoEnableMicrophone &&
          _manualVoiceLeaveRoomId != room.id,
    );
    if (isMember && !_isLeavingRoom) {
      final isFirstMemberFrameOnScreen = !_wasCurrentUserMember;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _isLeavingRoom) return;
        final activeRoomNotifier = ref.read(activeRoomIdProvider.notifier);
        if (isFirstMemberFrameOnScreen) {
          activeRoomNotifier.clearVoluntaryLeave(room.id);
        } else if (activeRoomNotifier.isVoluntaryLeave(room.id)) {
          return;
        }
        activeRoomNotifier.setActiveRoom(room.id);
        // **نبضة فورية عند الانضمام/الإنشاء** — الشكوى: «دخل وأنشأ غرفة، لا
        // تتغيّر الحالة، تبقى (مثلاً) في الرئيسية». السبب أن `_onRouteChanged`
        // كان يرشّح بالمساواة فيُسقِط الإشعار، والنبضة الدورية لا تصل إلا بعد
        // فاصلها (10 ثوانٍ للحساب) — وهو زمن كافٍ ليرى الأصدقاء «في الرئيسية»
        // بعد أن دخل الغرفة. الإرسال هنا مباشر ولا يعتمد على ترتيب أحداث الموجّه.
        //
        // وبعد الإرسال نُبلّغ الحالة الجارية في الجلسة، فتُحدَّث شاشة الأصدقاء
        // المفتوحة فوراً بدل انتظار وصول كتابة الخادم عبر Firestore.
        unawaited(
          ref
              .read(applicationPresenceControllerProvider.notifier)
              .publishActiveRoom(room.id),
        );
      });
    }
    final moveOffers = isMember && !_isLeavingRoom
        ? ref.watch(roomMoveOffersProvider(room.id)).asData?.value ??
              const <RoomMoveOffer>[]
        : const <RoomMoveOffer>[];
    if (isMember && !_isLeavingRoom) {
      _scheduleIncomingMoveOfferCheck(
        room: room,
        user: user,
        offers: moveOffers,
      );
    }
    _synchronizeRoomPresence(
      roomId: room.id,
      isMember: isMember,
      voiceWasActive: voiceConnected,
      mutedByRoomOwner: mutedByRoomOwner,
    );
    if (isMember) {
      _maybePlayRecoveredRoomEntrySound();
    }
    _trackSpeakingAnnouncements(
      room: room,
      userId: user.id,
      voice: voice,
      enabled:
          isMember &&
          ref.watch(settingsControllerProvider).spokenSpeakerAnnouncements,
    );
    _synchronizeCurrentMembership(
      roomId: room.id,
      isMember: isMember,
      lastModerationEvent: room.lastModerationEvent,
    );
    _enforceSoloVoicePolicy(
      room: room,
      userId: user.id,
      voice: voice,
      canUseVoiceChannel: canUseVoiceChannel,
    );
    _synchronizeVoiceConnectionStatus(
      roomId: room.id,
      userId: user.id,
      isMember: isMember,
      voice: voice,
    );
    _trackRoomServerConnection(ref.watch(serverLatencyProvider).isOnline);
    if (roomMessages != null) {
      _trackIncomingRoomMessages(roomMessages, user.id);
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          if (_scaffoldKey.currentState?.isDrawerOpen ?? false) {
            _scaffoldKey.currentState?.closeDrawer();
            return;
          }
          _requestLeave(room: room, userId: user.id, isOwner: isOwner);
        }
      },
      child: GamePlanetScaffold(
        scaffoldKey: _scaffoldKey,
        activeRoomId: room.id,
        activeUserIsPlayingMatch:
            (room.type == RoomTableType.goalball &&
                goalballMatch?.isLive == true &&
                goalballMatch!.isPlayer(user.id)) ||
            (room.type == RoomTableType.ninetyNine &&
                ninetyNineMatch?.isLive == true &&
                ninetyNineMatch!.teamFor(user.id) != null) ||
            // أي لعبة مستوردة: القرار من تسجيلها. كان الشرط الثالث مثبّتاً على
            // حجر ورقة مقص وحده، فلاعب اللعبة الجديدة يُعرض للأصدقاء «غير لاعب»
            // في مباراة جارية — وهو ما يفتح باب الدعوة له في منتصف مباراته.
            (importedRegistration?.isUserPlaying(room: room, userId: user.id) ??
                false),
        title: room.type == RoomTableType.goalball
            ? AppStrings.of(context).text('كرة الهدف')
            : room.type == RoomTableType.ninetyNine
            ? '99'
            : room.type == RoomTableType.voiceTable
            ? AppStrings.of(context).text('غرفة الدردشة')
            : registeredGame?.titleFor(languageCode) ??
                  AppStrings.of(context).text('اللعبة'),
        showBackButton: false,
        actions: [
          IconButton(
            tooltip: AppStrings.of(context).text('إجراءات الغرفة'),
            onPressed: () => _showActions(
              context,
              room,
              user.id,
              isOwner,
              bannedMembers,
              goalballMatch,
              ninetyNineMatch,
              pendingRequests: pendingRequests,
            ),
            icon: const Icon(Icons.more_vert),
          ),
        ],
        body: Column(
          children: [
            if (room.type == RoomTableType.goalball)
              _GoalballStatusPanel(
                match: goalballMatch,
                onCheckTimedFinish: () {
                  ref.read(goalballLiveClientProvider).checkTimedFinish();
                },
              ),
            if (room.type == RoomTableType.ninetyNine)
              _NinetyNineStatusPanel(match: ninetyNineMatch),
            Expanded(
              child: _buildRoomControls(
                room: room,
                userId: user.id,
                isMember: isMember,
                isAcceptingInvitation: _isAcceptingInvitation,
                isInvitationsLoading: isInvitationsLoading,
                waitingForDoorOpen:
                    ownJoinRequest?.status == RoomJoinRequestStatus.pending,
                voiceConnected: voiceConnected,
                microphoneOpen: microphoneOpen,
                mutedByRoomOwner: mutedByRoomOwner,
                localAudioLevel: voice.localAudioLevel,
                pendingRequests: pendingRequests,
                isOwner: isOwner,
                goalballMatch: goalballMatch,
                ninetyNineMatch: ninetyNineMatch,
                pendingInvitation: pendingInvitation,
                onAcceptInvitation: pendingInvitation == null
                    ? null
                    : () => _acceptPendingInvitation(
                        context,
                        room,
                        pendingInvitation,
                      ),
                onRejectInvitation: pendingInvitation == null
                    ? null
                    : () =>
                          _rejectPendingInvitation(context, pendingInvitation),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomControls({
    required Room room,
    required String userId,
    required bool isMember,
    required bool isAcceptingInvitation,
    required bool isInvitationsLoading,
    required bool waitingForDoorOpen,
    required bool voiceConnected,
    required bool microphoneOpen,
    required bool mutedByRoomOwner,
    required List<RoomJoinRequest> pendingRequests,
    required bool isOwner,
    required GoalballMatch? goalballMatch,
    required NinetyNineMatch? ninetyNineMatch,
    double localAudioLevel = 0,
    RoomInvitation? pendingInvitation,
    VoidCallback? onAcceptInvitation,
    VoidCallback? onRejectInvitation,
  }) {
    final importedPanel = isMember
        ? ImportedGamesRegistry.buildPanel(room: room, currentUserId: userId)
        : null;
    final gameChildren = room.type == RoomTableType.ninetyNine
        ? [
            _NinetyNineCardsPanel(
              match: ninetyNineMatch,
              currentUserId: userId,
              onCardPressed: (card) =>
                  _playNinetyNineCard(ninetyNineMatch, card),
            ),
          ]
        : importedPanel == null
        ? const <Widget>[]
        : [importedPanel];
    final controls = _RoomControls(
      room: room,
      isMember: isMember,
      isAcceptingInvitation: isAcceptingInvitation,
      isInvitationsLoading: isInvitationsLoading,
      waitingForDoorOpen: waitingForDoorOpen,
      voiceConnected: voiceConnected,
      microphoneOpen: microphoneOpen,
      mutedByRoomOwner: mutedByRoomOwner,
      localAudioLevel: localAudioLevel,
      onMicrophoneTap: () => _handleVoiceButton(room.id),
      onMicrophoneLongPress: () => _leaveVoiceChat(room.id),
      // **العدّ للمالك وحده — وهذا تغيير سلوك مقصود.**
      //
      // كان يُمرَّر للجميع، فيرى كل حاضر زرّ «هناك أحد يدق: ٢» ولا يستطيع
      // فتح الباب (`onJoinRequestsTap` يبقى `null` لغير المالك). والزر حينها
      // ليس معلومة محايدة بل **دعوة معطّلة**: يقول «هناك من ينتظر» ثم لا
      // يمنح وسيلة. والصواب أن يخصّ من يملك الفعل.
      //
      // **والصوت لا يتبع العدّ:** دقّ الباب يُسمع لكل من في الغرفة عبر
      // `ActiveRoomController`، فالحاضر يعرف أن على الباب داقّاً بلا أن
      // يُعرض عليه زرّ لا يملكه. والإعلان الكلامي بالاسم للمالك وحده.
      pendingRequestCount: isOwner ? pendingRequests.length : 0,
      // `canOpen` يُمرَّر بـ`isOwner` لا بـ`true` محفورة: الشرط قبله هو
      // `isOwner && …` أصلاً، فتمرير الصلاحية نفسها يُبقي الحقيقة في موضع
      // واحد (`isOwner`) بدل نسخها. ولو تغيّر الشرط غداً فلا تبقى صلاحية
      // فتح الباب ممنوحة من عادة قديمة. القيمة الافتراضية في
      // `_showJoinRequests` هي `false`، فهذا هو المسار الآمن.
      onJoinRequestsTap: isOwner && pendingRequests.isNotEmpty
          ? () => _showJoinRequests(
              context,
              room,
              pendingRequests,
              canOpen: isOwner,
            )
          : null,
      gameChildren: gameChildren,
      pendingInvitation: pendingInvitation,
      onAcceptInvitation: onAcceptInvitation,
      onRejectInvitation: onRejectInvitation,
      postStartFocusNode: room.type == RoomTableType.ninetyNine
          ? _ninetyNinePostStartFocusNode
          : null,
    );
    if (room.type == RoomTableType.goalball) {
      final activeMatch = _liveGoalballMatch ?? goalballMatch;
      final isLivePlayer =
          activeMatch?.isRunning == true && activeMatch!.isPlayer(userId);
      return CallbackShortcuts(
        bindings: isLivePlayer
            ? <ShortcutActivator, VoidCallback>{
                const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
                    _handleGoalballArrowKey(activeMatch, userId, 'up'),
                const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
                    _handleGoalballArrowKey(activeMatch, userId, 'down'),
                const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                    _handleGoalballArrowKey(activeMatch, userId, 'left'),
                const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
                    _handleGoalballArrowKey(activeMatch, userId, 'right'),
              }
            : const <ShortcutActivator, VoidCallback>{},
        child: Focus(
          key: ValueKey('goalball_kbd_$isLivePlayer'),
          autofocus: isLivePlayer,
          child: GoalballGestureLayer(
            active: isLivePlayer,
            onGesture: (gesture) =>
                _handleGoalballGesture(activeMatch, userId, gesture),
            onHorizontalTouch: (side) =>
                _handleGoalballPrepareTouch(activeMatch, userId, side),
            // يُقرأ لحظة الإيماءة لا لحظة البناء: الرمية قد تُعلَن بين بناء الودجة
            // وأول حركة إصبع، والتوقّع هو ما يحسم التباس المحور على إيماءة قُطرية.
            expectedDirection: () => _expectedGoalballDefenseDirection(userId),
            // **ونافذة السلطة تُقاس بالزمن نفسه.** كان التوقّع يُمنح سلطته على طول
            // الإيماءة كلها، فانقلبت إيماءات جانبية صريحة (`left` عند ٤٠°–٤٥° تُقرأ
            // `up`). الآن سلطته محصورة بآخر ٤٠٪ من الرمية — حيث يقبل الخادم الصدّ
            // فعلاً — وما قبلها يمضي للخادم كما قصده اللاعب.
            expectationLive: () => _goalballExpectationLive(),
            child: controls,
          ),
        ),
      );
    }
    if (room.type == RoomTableType.ninetyNine) {
      final isRunning99 = ninetyNineMatch?.isRunning == true;
      return CallbackShortcuts(
        bindings: isRunning99
            ? <ShortcutActivator, VoidCallback>{
                const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
                    _handleNinetyNineGesture(ninetyNineMatch, 'up'),
                const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
                    _handleNinetyNineGesture(ninetyNineMatch, 'right'),
                const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                    _handleNinetyNineGesture(ninetyNineMatch, 'left'),
                const SingleActivator(LogicalKeyboardKey.digit1): () =>
                    _playNinetyNineCardAtIndex(ninetyNineMatch, userId, 0),
                const SingleActivator(LogicalKeyboardKey.numpad1): () =>
                    _playNinetyNineCardAtIndex(ninetyNineMatch, userId, 0),
                const SingleActivator(LogicalKeyboardKey.digit2): () =>
                    _playNinetyNineCardAtIndex(ninetyNineMatch, userId, 1),
                const SingleActivator(LogicalKeyboardKey.numpad2): () =>
                    _playNinetyNineCardAtIndex(ninetyNineMatch, userId, 1),
                const SingleActivator(LogicalKeyboardKey.digit3): () =>
                    _playNinetyNineCardAtIndex(ninetyNineMatch, userId, 2),
                const SingleActivator(LogicalKeyboardKey.numpad3): () =>
                    _playNinetyNineCardAtIndex(ninetyNineMatch, userId, 2),
              }
            : const <ShortcutActivator, VoidCallback>{},
        child: Focus(
          key: ValueKey('ninety_nine_kbd_$isRunning99'),
          autofocus: isRunning99,
          child: NinetyNineGestureLayer(
            active: isRunning99,
            onGesture: (gesture) =>
                _handleNinetyNineGesture(ninetyNineMatch, gesture),
            child: controls,
          ),
        ),
      );
    }
    return ImportedGamesRegistry.wrapControls(
      context: context,
      room: room,
      currentUserId: userId,
      child: controls,
    );
  }
}
