import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/audio/audio_feedback_service.dart';
import '../../../core/audio/system_audio_service.dart';
import '../../../core/device/screen_awake_service.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/voice/agora_token_client.dart';
import '../../../core/voice/agora_voice_service.dart';
import '../../../core/async/serial_operation_queue.dart';
import '../../../core/voice/personal_mute_logic.dart';
import '../../../core/voice/voice_call_interruption_policy.dart';
import '../../../core/voice/voice_foreground_service.dart';
import '../../../shared/models/app_settings.dart';
import '../../../shared/models/room.dart';
import '../../auth/application/session_controller.dart';
import '../../settings/application/settings_controller.dart';
import '../data/firestore_rooms_repository.dart';
import 'active_room_controller.dart';
import 'room_voice_availability.dart';

enum VoiceConnectionStatus { disconnected, connecting, connected, failed }

enum _JoinAttemptOutcome { joined, rejected, cancelled, failed }

/// منطق شدّة الصوت — منطق خالص، مفصول عن Agora وعن الودجات ليُختبر مباشرة.
///
/// **لماذا وُجد هذا الفصل؟** لأن إشارة Agora تحمل الشدّة الحقيقية لكل متحدث،
/// وكانت تُختصر إلى `bool` فور وصولها. فتحنا المسار الآن، لكن شدّة الصوت
/// تصل ‎~5 مرات في الثانية لكل متحدث؛ لو أعدنا بناء شجرة الواجهة عند كل
/// تغيّر لبقي التطبيق يهدر إطارات بلا فائدة تُذكر. لذلك نُكمّم الشدّة إلى
/// درجات ثابتة، ثم نُكمل بين الدرجتين بحركة ضمنية داخل الودجة — فيبدو
/// النبض ناعماً متّصلاً بعدد إعادات بناء صغير.
abstract final class VoiceAudioLevels {
  /// عدد درجات الشدّة. ‎16‎ درجة = فرق ‎6.25%‎ بين الدرجة والتي تليها،
  /// وهو أرقى من أن تُدركه العين في حلقة متوهّجة.
  static const int steps = 16;

  /// يُقرّب الشدّة إلى أقرب درجة. الصفر يبقى صفراً و‎1‎ تبقى ‎1‎.
  static double quantize(double level) {
    if (level <= 0) return 0;
    if (level >= 1) return 1;
    return (level * steps).round() / steps;
  }

  /// يبني خريطة الشدّة لمجموعة المتحدثين الحالية فقط.
  ///
  /// نشتق من **مجموعة المتحدثين** لا من الإشارة وحدها، حتى لا تبقى حلقة
  /// متوهّجة على لاعب صمت للتوّ ولم يعد Agora يرسل عنه قراءة.
  static Map<int, double> forSpeakers({
    required Iterable<int> uids,
    required Map<int, double> rawLevels,
  }) => <int, double>{
    for (final uid in uids) uid: quantize(rawLevels[uid] ?? 0),
  };

  /// هل تختلف خريطتا شدّة فعلاً؟
  static bool levelsDiffer(Map<int, double> a, Map<int, double> b) {
    if (a.length != b.length) return true;
    for (final entry in b.entries) {
      if (a[entry.key] != entry.value) return true;
    }
    return false;
  }

  /// **البوابة**: هل يستحق هذا التحديث إعادة بناء الواجهة؟
  ///
  /// هذه هي النقطة التي كانت تسقط فيها الشدّة: البوابة القديمة كانت تفحص
  /// مجموعة المتحدثين والراية الثنائية فقط، فتمرّ قراءة الشدّة الواحدة
  /// (نفس المتحدث، نفس «يتحدث»، شدّة مختلفة) ولا يُحدَّث شيء — فتظل
  /// الحلقة جامدة على لاعب يتحدث بصوت عالٍ ثم يهمس.
  static bool shouldPublish({
    required Set<int> previousUids,
    required Set<int> nextUids,
    required bool previousLocalSpeaking,
    required bool nextLocalSpeaking,
    required Map<int, double> previousLevels,
    required Map<int, double> nextLevels,
    required double previousLocalLevel,
    required double nextLocalLevel,
  }) {
    final speakingChanged =
        previousUids.length != nextUids.length ||
        !previousUids.containsAll(nextUids);
    final localChanged = previousLocalSpeaking != nextLocalSpeaking;
    final levelsChanged =
        previousLocalLevel != nextLocalLevel ||
        levelsDiffer(previousLevels, nextLevels);
    return speakingChanged || localChanged || levelsChanged;
  }
}

class VoiceRoomState {
  const VoiceRoomState({
    required this.status,
    this.roomId,
    this.isMicrophoneMuted = true,
    this.isMutedByRoomOwner = false,
    this.isListeningSuspended = false,
    this.isNetworkConnectionLost = false,
    this.latencyMs,
    this.networkQualityLabel = 'غير متصلة',
    this.failureMessage,
    this.speakingUids = const <int>{},
    this.isLocalSpeaking = false,
    this.speakingLevels = const <int, double>{},
    this.localAudioLevel = 0,
    this.mutedUids = const <int>{},
    this.personalMutedUserIds = const <String>{},
    this.isPhoneAudioPermissionDenied = false,
  });

  const VoiceRoomState.disconnected()
    : this(status: VoiceConnectionStatus.disconnected);

  final VoiceConnectionStatus status;
  final String? roomId;
  final bool isMicrophoneMuted;

  /// يمنع العضو من فتح ميكروفونه ما دام مالك الغرفة قد كتمه.
  final bool isMutedByRoomOwner;
  final bool isListeningSuspended;
  final bool isNetworkConnectionLost;
  final int? latencyMs;
  final String networkQualityLabel;
  final String? failureMessage;
  final Set<int> speakingUids;
  final bool isLocalSpeaking;

  /// شدّة صوت كل متحدث (‎0.0–1.0‎) بمفتاح معرّف Agora الرقمي.
  ///
  /// [speakingUids] تجيب «هل يتحدث؟» وهذه تجيب «بأي شدّة؟» — وهي ما يجعل
  /// حلقة المتحدث تتنفّس مع الصوت. مُكمَّمة عبر [VoiceAudioLevels.quantize].
  final Map<int, double> speakingLevels;

  /// شدّة صوت المستخدم الحالي (‎0.0–1.0‎). صفر عند الكتم دائماً.
  final double localAudioLevel;

  final Set<int> mutedUids;

  /// من كتمه **صاحب هذا الجهاز** بمعرّفات Firebase.
  ///
  /// **وهي غير `mutedUids` ولو تشابه الاسم:** `mutedUids` في كتم **الكلام**
  /// (الميكروفون) أي «هذا العضو لا يُسمع عند الجميع»، وهذه في كتم **السماع**
  /// أي «أنا وحدي لا أسمعه وهو يتكلم طبيعياً». وخلط الاثنين يُنتج أخطر عطل
  /// في الميزة: من ضغط «إسكات» يُسكت ميكروفون الطرف الآخر عند الجميع بلا
  /// إذن المالك — وهذا إجراء إداري لا حقّ لعضو عادي فيه.
  final Set<String> personalMutedUserIds;

  /// رُفض إذن التقاط الشاشة، فمشاركة صوت الهاتف ليست قائمة.
  ///
  /// **ولماذا في الحالة لا في حقل عادي بالمتحكّم؟** لأن الرفض يصل **بعد** أن
  /// يعود نداء البدء (أندرويد يفتح نافذة الموافقة ويعود النداء فوراً)، فيكون
  /// الحوار قد أُغلق وأُعلن نجاح لم يقع. ووجودها في الحالة يجعل الحوار يسمع
  /// التصحيح لحظة وصوله بدل أن يبقى النجاح الكاذب قائماً.
  final bool isPhoneAudioPermissionDenied;
}

final voiceRoomControllerProvider =
    NotifierProvider<VoiceRoomController, VoiceRoomState>(
      VoiceRoomController.new,
    );

class VoiceRoomController extends Notifier<VoiceRoomState> {
  AgoraVoiceService? _voiceServiceInstance;
  AgoraTokenClient? _tokenClientInstance;
  AgoraVoiceService get _voiceService => _voiceServiceInstance!;
  AgoraTokenClient get _tokenClient => _tokenClientInstance!;
  bool _voiceInitialized = false;
  int _playbackVolume = 80;
  int _connectGeneration = 0;

  /// يُسلسل نداءات القناة الأصلية (join/leave/resetEngine).
  ///
  /// **ولماذا كائن لا `Future` خام؟** لأن السلسلة الخام كانت **تُسمَّم للأبد**
  /// إذا تعطّل نداء أصلي واحد: لا تنطلق خطوة حتى تنتهي سابقتها، فيتوقف كل
  /// `join` لاحق — ومعه `resetEngine` الذي جاء ليعالج التعطّل نفسه. فصار كل
  /// خطوة محدودة المهلة، والطابور يشفي نفسه. التفصيل والأثر على اللاعب في
  /// `core/async/serial_operation_queue.dart`.
  final SerialOperationQueue _channelOperationQueue = SerialOperationQueue();
  Completer<_JoinAttemptOutcome>? _connectionCompleter;
  String? _lastSignalFailureMessage;
  Timer? _permissionRenewalTimer;
  bool _tokenRefreshInFlight = false;
  String? _disconnectInFlightRoomId;
  bool _forceMutedForNextJoin = false;
  bool _preserveSuspensionOnNextDisconnect = false;
  bool _privateCallOwnsAudio = false;
  String? _interruptedRoomId;
  VoiceCallInterruptionSource? _interruptionSource;
  StreamSubscription<AudioInterruptionEvent>? _audioInterruptionSub;
  StreamSubscription<CallAudioState>? _nativeCallAudioSub;
  Timer? _externalCallEndPollTimer;
  bool _monitorsBound = false;

  String? get interruptedRoomId => _interruptedRoomId;
  VoiceCallInterruptionSource? get interruptionSource => _interruptionSource;

  void setPrivateCallOwnsAudio(bool active) {
    _privateCallOwnsAudio = active;
  }

  void clearCallSuspension() {
    _interruptedRoomId = null;
    _interruptionSource = null;
    _forceMutedForNextJoin = false;
    _externalCallEndPollTimer?.cancel();
    _externalCallEndPollTimer = null;
  }

  bool isDisconnectingFor(String roomId) => _disconnectInFlightRoomId == roomId;

  bool isConnectInFlightFor(String roomId) =>
      state.status == VoiceConnectionStatus.connecting &&
      state.roomId == roomId &&
      _connectionCompleter != null &&
      !_connectionCompleter!.isCompleted;

  void _completePendingConnection(_JoinAttemptOutcome outcome) {
    final pending = _connectionCompleter;
    if (pending != null && !pending.isCompleted) {
      pending.complete(outcome);
    }
  }

  @override
  VoiceRoomState build() {
    if (!_voiceInitialized) {
      _voiceServiceInstance = AgoraVoiceService(_handleSignal);
      _tokenClientInstance = AgoraTokenClient();
      _voiceInitialized = true;
      ref.onDispose(() {
        unawaited(ScreenAwakeService.setVoiceSessionActive(false));
        _permissionRenewalTimer?.cancel();
        _externalCallEndPollTimer?.cancel();
        _externalCallEndPollTimer = null;
        unawaited(_audioInterruptionSub?.cancel());
        _audioInterruptionSub = null;
        unawaited(_nativeCallAudioSub?.cancel());
        _nativeCallAudioSub = null;
        _monitorsBound = false;
        _voiceServiceInstance?.dispose();
        _tokenClientInstance?.dispose();
        _voiceServiceInstance = null;
        _tokenClientInstance = null;
        _voiceInitialized = false;
      });
    } else {
      // Rebuild without recreating Agora engines; keep existing instances.
      ref.onDispose(() {});
    }

    _bindExternalCallMonitors();

    ref.listen(
      settingsControllerProvider.select(
        (s) => (
          s.voiceQuality,
          s.spatialAudio,
          s.voiceBeautifierEnabled,
        ),
      ),
      (previous, next) {
        if (state.status == VoiceConnectionStatus.connected) {
          unawaited(
            _enqueueChannelOperation(() async {
              await _voiceService.updateVoiceQuality(
                next.$1,
                spatialAudio: next.$2,
              );
              if (previous == null || previous.$3 != next.$3) {
                await _voiceService.updateVoiceBeautifier(next.$3);
              }
            }),
          );
        }
      },
    );

    return const VoiceRoomState.disconnected();
  }

  Future<void> connectForceMuted(
    String roomId, {
    bool mutedByRoomOwner = false,
  }) async {
    _forceMutedForNextJoin = true;
    await connect(roomId, mutedByRoomOwner: mutedByRoomOwner);
  }

  /// يُخرج العضو فوراً من قناة الصوت عند بدء/الإجابة على أي مكالمة (داخلية
  /// في GamePlanet أو خارجية مثل الهاتف أو WhatsApp) ليُوقَف الإرسال والاستماع
  /// تماماً، مع حفظ الغرفة لإعادته إليها مكتوماً بعد انتهاء المكالمة.
  Future<void> suspendForCall(VoiceCallInterruptionSource source) async {
    final activeRoomId = state.roomId;
    final isInVoice =
        activeRoomId != null &&
        (state.status == VoiceConnectionStatus.connected ||
            state.status == VoiceConnectionStatus.connecting);
    if (!isInVoice) {
      return;
    }
    _interruptedRoomId = activeRoomId;
    _interruptionSource = source;
    _externalCallEndPollTimer?.cancel();
    _externalCallEndPollTimer = null;

    try {
      final userId = ref.read(authControllerProvider).user?.id;
      if (userId != null && userId.isNotEmpty) {
        unawaited(
          ref
              .read(roomsRepositoryProvider)
              .setMemberVoiceConnectionStatus(
                roomId: activeRoomId,
                memberId: userId,
                status: RoomVoiceConnectionStatus.disconnected,
              )
              .catchError((_) {}),
        );
      }
    } catch (_) {}

    _preserveSuspensionOnNextDisconnect = true;
    try {
      await disconnect(expectedRoomId: activeRoomId);
    } finally {
      _preserveSuspensionOnNextDisconnect = false;
    }

    if (source == VoiceCallInterruptionSource.externalCall) {
      _startExternalCallEndWatcher();
    }
  }

  /// يعيد العضو إلى الدردشة الصوتية للغرفة التي كان فيها مع إبقاء الميكروفون
  /// مغلقاً لحمايته بعد انتهاء المكالمة.
  Future<void> resumeAfterCallEnded(VoiceCallInterruptionSource source) async {
    final roomId = _interruptedRoomId;
    if (roomId == null || _interruptionSource != source) {
      return;
    }
    if (_privateCallOwnsAudio) {
      return;
    }
    clearCallSuspension();

    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!ref.mounted || _privateCallOwnsAudio || _interruptionSource != null) {
      return;
    }
    if (state.status == VoiceConnectionStatus.connected ||
        state.status == VoiceConnectionStatus.connecting) {
      return;
    }

    Room? activeRoom;
    String userId = '';
    try {
      activeRoom = ref.read(activeRoomControllerProvider);
      userId = ref.read(authControllerProvider).user?.id ?? '';
    } catch (_) {
      return;
    }
    if (activeRoom == null ||
        activeRoom.id != roomId ||
        userId.isEmpty ||
        !canUseRoomVoiceChannel(activeRoom, userId: userId)) {
      return;
    }
    final member = activeRoom.members
        .where((m) => m.userId == userId)
        .firstOrNull;
    if (member == null) return;
    final mutedByOwner =
        !activeRoom.isOwner(userId) &&
        (activeRoom.muteAllMembers || member.isVoiceMutedByOwner);

    await connectForceMuted(roomId, mutedByRoomOwner: mutedByOwner);
    if (!ref.mounted) return;
    if (state.status == VoiceConnectionStatus.connected &&
        state.roomId == roomId) {
      try {
        unawaited(
          ref
              .read(roomsRepositoryProvider)
              .setMemberVoiceConnectionStatus(
                roomId: roomId,
                memberId: userId,
                status: RoomVoiceConnectionStatus.connected,
              )
              .catchError((_) {}),
        );
      } catch (_) {}
      try {
        unawaited(
          ref.read(audioFeedbackProvider).play(AppSound.microphoneClosed),
        );
        final lang = switch (ref.read(settingsControllerProvider).language) {
          AppLanguage.arabic => 'ar',
          AppLanguage.english => 'en',
          AppLanguage.french => 'fr',
          AppLanguage.spanish => 'es',
        };
        Accessibility.announceGlobal(
          AppStrings.forLanguageCode(lang).text(
            'انتهت المكالمة، تمت إعادتك إلى الدردشة الصوتية والميكروفون مغلق.',
          ),
        );
      } catch (_) {}
    }
  }

  Future<void> connect(String roomId, {bool mutedByRoomOwner = false}) async {
    clearCallSuspension();
    // إذا كان العضو متصلاً بالفعل بنفس الغرفة، لا داعي لقطع الاتصال وإعادة بنائه
    if (state.status == VoiceConnectionStatus.connected &&
        state.roomId == roomId) {
      return;
    }
    if (isConnectInFlightFor(roomId)) {
      await _connectionCompleter!.future.catchError(
        (_) => _JoinAttemptOutcome.cancelled,
      );
      return;
    }

    final generation = ++_connectGeneration;
    _completePendingConnection(_JoinAttemptOutcome.cancelled);
    _lastSignalFailureMessage = null;
    state = VoiceRoomState(
      status: VoiceConnectionStatus.connecting,
      roomId: roomId,
      isMutedByRoomOwner: mutedByRoomOwner,
      networkQualityLabel: 'جار الاتصال',
      // **وقائمة الكتم الشخصي تُنقل مع الحالة.** المحرك يعيد كتم من كتمته
      // على هذا الجهاز (`_reapplyPersonalMuteFor`) عند عودته، فالواقع أن
      // العضو مكتوم. ولو بُنيت الحالة بمجموعة فارغة لظهر الزر «إسكات» بينما
      // هو مكتوم فعلاً — واجهة تناقض المحرك، ويضغط المستخدم «إسكات» فيصمت
      // من كان صامتاً، أو يظنّ أنه أسمعه وهو لم يسمعه.
      personalMutedUserIds: _voiceService.personalMutedUids,
    );

    await _enqueueChannelOperation(() => _voiceService.leave());
    if (generation != _connectGeneration) return;

    Completer<_JoinAttemptOutcome>? activeCompleter;
    try {
      for (var attempt = 0; attempt < 2; attempt++) {
        if (generation != _connectGeneration) return;
        if (attempt > 0) {
          _tokenClient.clearCache(roomId);
          await _enqueueChannelOperation(() => _voiceService.resetEngine())
              .catchError((_) {});
          await Future<void>.delayed(const Duration(milliseconds: 250));
          if (generation != _connectGeneration) return;
        }
        final credentials = await _tokenClient.requestForRoom(
          roomId,
          forceRefresh: attempt > 0,
        );
        if (generation != _connectGeneration) return;
        _permissionRenewalTimer?.cancel();
        // **تجديد كل 30 ثانية لا 60 (إصلاح v7):** عمر الإذن صار 60 ثانية في
        // الخادم (تضييق نافذة بقاء صوت المطرود)، فالتجديد عند نصف العمر يترك
        // هامش محاولة ثانية كاملاً قبل انتهائه.
        _permissionRenewalTimer = Timer.periodic(const Duration(seconds: 30), (
          _,
        ) {
          if (state.roomId == roomId &&
              state.status == VoiceConnectionStatus.connected) {
            unawaited(_refreshToken(roomId));
          }
        });
        // الجودة تُقرأ لحظة الاتصال لا لحظة بناء المتحكّم: قد يغيّرها اللاعب
        // في الإعدادات ثم يدخل غرفة، فيجب أن تُطبَّق على أول مكالمة تالية.
        //
        // **والصوت المكاني معها لنفس السبب ولسبب ثانٍ أقوى:** `enableSound
        // PositionIndication` يجب أن تُنادى **قبل** الانضمام (شرط التوثيق)،
        // فالقراءة المتأخرة عن لحظة الاتصال تعني أن تغييره في الإعدادات لن
        // يُسمع في مكالمة جارية أصلاً. نقرؤه هنا فتُطبَّق القيمة الصحيحة من
        // أول لحظة انضمام بدل أن تنتظر إعادة اتصال غير مضمونة.
        final settings = ref.read(settingsControllerProvider);
        final quality = settings.voiceQuality;
        final spatialAudio = settings.spatialAudio;
        final voiceBeautifierEnabled = settings.voiceBeautifierEnabled;
        final completer = Completer<_JoinAttemptOutcome>();
        activeCompleter = completer;
        _connectionCompleter = completer;
        await _enqueueChannelOperation(() async {
          if (generation != _connectGeneration) return;
          await _voiceService.join(
            credentials: credentials,
            quality: quality,
            spatialAudio: spatialAudio,
            voiceBeautifierEnabled: voiceBeautifierEnabled,
          );
        });
        if (generation != _connectGeneration) return;
        // ننتظر حتى وصول إشارة الانضمام الفعلي أو الفشل (مهلة 35 ثانية تدعم شبكات الجوال الضعيفة)
        final outcome = await completer.future.timeout(
          const Duration(seconds: 35),
        );
        if (generation != _connectGeneration ||
            outcome == _JoinAttemptOutcome.cancelled) {
          return;
        }
        if (outcome == _JoinAttemptOutcome.joined) {
          return;
        }
        if (outcome == _JoinAttemptOutcome.rejected && attempt == 0) {
          continue;
        }
        if (state.status == VoiceConnectionStatus.connecting) {
          _setFailed(
            _lastSignalFailureMessage ?? 'تعذر الاتصال بخدمة الصوت الحي.',
          );
          unawaited(
            _enqueueChannelOperation(() => _voiceService.resetEngine())
                .catchError((_) {}),
          );
        }
        return;
      }
    } on TimeoutException {
      if (generation == _connectGeneration &&
          state.status == VoiceConnectionStatus.connecting) {
        _setFailed(
          'استغرق الاتصال بالصوت وقتاً أطول من المتوقع. تأكد من اتصال الإنترنت وحاول مجدداً.',
        );
        // إعادة تهيئة محرك Agora فوراً حتى لا يبقى في حالة معلقة ترفض المحاولات التالية أو تقفل الميكروفون
        unawaited(
          _enqueueChannelOperation(() => _voiceService.resetEngine())
              .catchError((_) {}),
        );
      }
    } on StateError catch (error) {
      if (generation == _connectGeneration) {
        _setFailed(error.message);
        unawaited(
          _enqueueChannelOperation(() => _voiceService.resetEngine())
              .catchError((_) {}),
        );
      }
    } catch (_) {
      if (generation == _connectGeneration) {
        _setFailed('تعذر الاتصال بخدمة الصوت الحي.');
        unawaited(
          _enqueueChannelOperation(() => _voiceService.resetEngine())
              .catchError((_) {}),
        );
      }
    } finally {
      if (identical(_connectionCompleter, activeCompleter)) {
        _connectionCompleter = null;
      }
    }
  }

  /// يبدّل حالة الميكروفون. يُرجع `true` إن تغيّرت الحالة فعلاً.
  /// يرفض العمل إن لم يكن الاتصال حياً (مقطوعاً أو يفشل)، لأن فتح ميكروفون
  /// على قناة ميتة يعني أن اللاعب الكفيف سيُعلَن له «تم فتح الميكروفون»
  /// بينما صوته لا يصل لأحد.
  Future<bool> toggleMicrophone() async {
    if (state.status != VoiceConnectionStatus.connected ||
        state.isMutedByRoomOwner ||
        state.isNetworkConnectionLost) {
      return false;
    }
    final muted = !state.isMicrophoneMuted;
    try {
      await _enqueueChannelOperation(
        () => _voiceService.setMicrophoneMuted(muted),
      );
    } catch (_) {
      // فشل التطبيق الفعلي على محرك Agora: لا نُغيّر الحالة ولا نُوهم المستخدم.
      return false;
    }
    // بعد التطبيق نتحقق أن القناة ما زالت حيّة؛ إن انقطع الاتصال خلال العملية
    // نُبقي الحالة دون تغيير بدل الإعلان عن فتح/إغلاق لم يحدث.
    if (state.status != VoiceConnectionStatus.connected) {
      return false;
    }
    state = _stateWith(
      isMicrophoneMuted: muted,
      isLocalSpeaking: muted ? false : state.isLocalSpeaking,
      localAudioLevel: muted ? 0 : state.localAudioLevel,
    );
    return true;
  }

  /// يطبق قرار الكتم المنشور من مالك الغرفة على مسار الإرسال في Agora.
  /// عند إلغاء الكتم لا نفتح الميكروفون تلقائياً، احتراماً لخصوصية العضو.
  Future<void> applyOwnerMicrophoneModeration(bool mutedByOwner) async {
    if (state.status != VoiceConnectionStatus.connected) {
      return;
    }
    final generation = _connectGeneration;
    final policyChanged = state.isMutedByRoomOwner != mutedByOwner;
    if (mutedByOwner && !state.isMicrophoneMuted) {
      // نمرّ عبر الطابور حتى لا يتزاحم كتم المالك مع تبديل الميكروفون اليدوي
      // أو مع تطبيق إعداد الفتح التلقائي بعد الانضمام.
      try {
        await _enqueueChannelOperation(
          () => _voiceService.setMicrophoneMuted(true),
        );
      } catch (_) {}
      if (generation != _connectGeneration) return;
    }
    state = _stateWith(
      isMicrophoneMuted: mutedByOwner ? true : state.isMicrophoneMuted,
      isMutedByRoomOwner: mutedByOwner,
      isLocalSpeaking: mutedByOwner ? false : state.isLocalSpeaking,
      localAudioLevel: mutedByOwner ? 0 : state.localAudioLevel,
    );
    final roomId = state.roomId;
    if (policyChanged && roomId != null) {
      _tokenClient.clearCache(roomId);
      unawaited(_refreshToken(roomId));
    }
  }

  Future<void> toggleListening() async {
    if (state.status != VoiceConnectionStatus.connected) {
      return;
    }
    final suspended = !state.isListeningSuspended;
    try {
      await _voiceService.setListeningSuspended(suspended);
    } catch (_) {
      return;
    }
    if (state.status != VoiceConnectionStatus.connected) return;
    state = _stateWith(isListeningSuspended: suspended);
  }

  Future<void> setPlaybackVolume(int percentage) async {
    _playbackVolume = percentage.clamp(0, 100);
    await _voiceService.setPlaybackVolume(_playbackVolume);
  }

  /// يفعّل أو يُعطّل توزيع جهات أصوات المتحدثين ديناميكياً أثناء المكالمة.
  Future<void> updateSpatialAudio(bool enabled) async {
    await _enqueueChannelOperation(
      () => _voiceService.updateSpatialAudio(enabled),
    );
  }

  /// لا يغير اتصال Agora ولا كتم الميكروفون أو الاستماع؛ يضيف أو يزيل فقط
  /// خدمة Android الأمامية عندما يعدل المستخدم الإعداد أثناء اتصال قائم.
  /// يُرجع نجاح العملية أو فشلها — لأن الحوار يعرض النتيجة للمستخدم، ولا
  /// يصحّ أن يقول له «تم» وقد فشل الالتقاط.
  ///
  /// **واللغة تُمرَّر ولا تُفترض:** قد تبدأ المشاركة والخدمة الأمامية متوقفة
  /// (من أوقف «العمل في الخلفية»)، فيجب تشغيلها بلغة المستخدم لا بالعربية.
  Future<bool> togglePhoneAudioSharing(bool enable, {int volume = 100}) async {
    var started = false;
    final language = ref.read(settingsControllerProvider).language;
    await _enqueueChannelOperation(() async {
      _voiceService.setForegroundLanguage(language);
      started = await _voiceService.togglePhoneAudioSharing(
        enable,
        volume: volume,
      );
    });
    // الراية تُصفَّر عند كل محاولة جديدة، وإلا بقي شرح «رُفض الإذن» ظاهراً
    // في محاولة تالية ناجحة.
    if (state.isPhoneAudioPermissionDenied) {
      state = _stateWith(isPhoneAudioPermissionDenied: false);
    }
    return started;
  }

  /// يُرجع هل وقع التغيير فعلاً — فالمنزلق الذي لا يغيّر شيئاً أسوأ من غيابه.
  Future<bool> updatePhoneAudioVolume(int volume) async {
    var applied = false;
    await _enqueueChannelOperation(() async {
      applied = await _voiceService.updatePhoneAudioVolume(volume);
    });
    return applied;
  }

  /// هل مشاركة صوت الهاتف قائمة الآن؟ يُقرأ عند فتح الحوار من جديد.
  bool get isPhoneAudioSharing => _voiceService.phoneAudioSharing;

  /// رُفض إذن التقاط الشاشة في آخر محاولة؟ يُقرأ ليفرّق الحوار بين السببين.
  bool get isPhoneAudioPermissionDenied =>
      _voiceService.phoneAudioPermissionDenied ||
      state.isPhoneAudioPermissionDenied;

  /// مستوى صوت الالتقاط المحفوظ (‎0–100‎).
  int get phoneAudioVolume => _voiceService.phoneAudioVolume;

  Future<void> setBackgroundWorkEnabled(
    bool enabled, {
    required AppLanguage language,
  }) async {
    if (enabled) {
      if (state.status == VoiceConnectionStatus.connected) {
        await VoiceForegroundService.start(language: language);
      }
      return;
    }
    await VoiceForegroundService.stop();
  }

  Future<void> disconnect({String? expectedRoomId}) async {
    // إذا بدأ المستخدم الاتصال بغرفة أخرى أحدث فلا يقطع تنظيف الغرفة السابقة جلسته الجديدة.
    if (expectedRoomId != null &&
        state.roomId != null &&
        state.roomId != expectedRoomId) {
      return;
    }
    if (!_preserveSuspensionOnNextDisconnect) {
      clearCallSuspension();
    }
    _permissionRenewalTimer?.cancel();
    _permissionRenewalTimer = null;
    ++_connectGeneration;
    _completePendingConnection(_JoinAttemptOutcome.cancelled);
    final roomToClear = state.roomId;
    if (roomToClear != null &&
        state.status != VoiceConnectionStatus.disconnected) {
      _disconnectInFlightRoomId = roomToClear;
    }
    try {
      if (roomToClear != null) {
        _tokenClient.clearCache(roomToClear);
      }
      await _enqueueChannelOperation(() => _voiceService.leave());
      // **والكتم الشخصي ينتهي بانتهاء الجلسة.**
      //
      // كان يبقى في المحرّك بعد الخروج: يدخل المستخدم غرفة أخرى فيجد من كتمه
      // في الغرفة السابقة صامتاً، والواجهة تقول «سماع» — فيظنّ أن الصوت مقطوع.
      // والمسح يُعيد الصوت في المحرّك أيضاً، لا في المجموعة وحدها.
      await _voiceService.clearPersonalMuted();
      await VoiceForegroundService.stop();
      await ScreenAwakeService.setVoiceSessionActive(false);
      if (expectedRoomId != null &&
          state.roomId != null &&
          state.roomId != expectedRoomId) {
        return;
      }
      state = const VoiceRoomState.disconnected();
    } finally {
      if (roomToClear == null || _disconnectInFlightRoomId == roomToClear) {
        _disconnectInFlightRoomId = null;
      }
    }
  }

  /// يُنفّذ نداءً أصلياً على القناة بعد انتهاء ما قبله.
  ///
  /// **والتفصيل في `core/async/serial_operation_queue.dart`.** وخلاصته أن السلسلة الخام
  /// كانت تُسمَّم للأبد إذا تعطّل نداء واحد، فيتوقف كل `join` لاحق (ومعه
  /// `resetEngine`)، فلا يُفتح الميكروفون حتى يُعاد تشغيل التطبيق — وهو نصّ
  /// شكوى اللاعب. والآن كل خطوة محدودة المهلة فالطابور يشفي نفسه.
  Future<void> _enqueueChannelOperation(Future<void> Function() operation) =>
      _channelOperationQueue.run(operation);

  void _handleSignal(AgoraVoiceSignal signal) {
    switch (signal.type) {
      case AgoraVoiceSignalType.joined:
        // Capture generation to avoid race with concurrent connect/disconnect.
        final generation = _connectGeneration;
        // إشارة الانضمام بلا غرفة نشطة تعني أن الاتصال أُُلغي أثناء الطريق؛
        // نرفضها بدل بناء حالة «متصل» لغرفة لم تعد مطلوبة.
        if (state.roomId == null) return;
        // Read settings atomically; capture before state mutation to avoid interleaving.
        final settings = ref.read(settingsControllerProvider);
        final forceMuted = _forceMutedForNextJoin;
        _forceMutedForNextJoin = false;
        final autoEnableMicrophone =
            settings.autoEnableMicrophone &&
            !state.isMutedByRoomOwner &&
            !forceMuted;
        state = VoiceRoomState(
          status: VoiceConnectionStatus.connected,
          roomId: state.roomId,
          isMicrophoneMuted: !autoEnableMicrophone,
          isMutedByRoomOwner: state.isMutedByRoomOwner,
          isListeningSuspended: false,
          isNetworkConnectionLost: false,
          networkQualityLabel: 'جار القياس',
          // انظر التعليق في `connect`: الحقيقة عند من يملك الصوت.
          personalMutedUserIds: _voiceService.personalMutedUids,
        );
        // Serialize mic/volume operations via queue to prevent owner-mute race.
        unawaited(
          _enqueueChannelOperation(() async {
            if (generation != _connectGeneration) return;
            if (autoEnableMicrophone && !state.isMutedByRoomOwner) {
              await _voiceService.setMicrophoneMuted(false);
            } else if (state.isMutedByRoomOwner) {
              await _voiceService.setMicrophoneMuted(true);
            }
            if (generation != _connectGeneration) return;
            await _voiceService.setPlaybackVolume(_playbackVolume);
          }),
        );
        if (settings.allowBackgroundWork) {
          VoiceForegroundService.start(language: settings.language);
        }
        unawaited(ScreenAwakeService.setVoiceSessionActive(true));
        _completePendingConnection(_JoinAttemptOutcome.joined);
      case AgoraVoiceSignalType.joinRejected:
        if (state.status == VoiceConnectionStatus.connecting) {
          _completePendingConnection(_JoinAttemptOutcome.rejected);
        }
      case AgoraVoiceSignalType.failed:
        _lastSignalFailureMessage = signal.message;
        _setFailed(signal.message ?? 'تعذر الاتصال بخدمة الصوت الحي.');
        unawaited(
          _enqueueChannelOperation(() => _voiceService.resetEngine())
              .catchError((_) {}),
        );
      case AgoraVoiceSignalType.networkQuality:
        state = _stateWith(
          networkQualityLabel: signal.qualityLabel ?? state.networkQualityLabel,
          isNetworkConnectionLost: signal.isConnectionLost,
        );
      case AgoraVoiceSignalType.audioLatency:
        state = _stateWith(latencyMs: signal.latencyMs);
      case AgoraVoiceSignalType.tokenRefreshRequired:
        final roomId = state.roomId;
        if (state.status == VoiceConnectionStatus.connecting) {
          if (roomId != null) {
            _tokenClient.clearCache(roomId);
          }
          _completePendingConnection(_JoinAttemptOutcome.rejected);
        } else if (roomId != null) {
          _refreshToken(roomId);
        }
      case AgoraVoiceSignalType.volumeIndication:
        final newSpeaking = signal.speakingUids ?? const <int>{};
        final rawLocalSpeaking = signal.isLocalSpeaking ?? false;
        final effectiveLocal = state.isMicrophoneMuted
            ? false
            : rawLocalSpeaking;

        // الشدّة تُشتق من مجموعة المتحدثين الفعلية، لا من الإشارة وحدها،
        // حتى لا تبقى حلقة متوهّجة على من صمت للتوّ.
        final newLevels = VoiceAudioLevels.forSpeakers(
          uids: newSpeaking,
          rawLevels: signal.speakingLevels,
        );
        final newLocalLevel = state.isMicrophoneMuted
            ? 0.0
            : VoiceAudioLevels.quantize(signal.localLevel);

        if (VoiceAudioLevels.shouldPublish(
          previousUids: state.speakingUids,
          nextUids: newSpeaking,
          previousLocalSpeaking: state.isLocalSpeaking,
          nextLocalSpeaking: effectiveLocal,
          previousLevels: state.speakingLevels,
          nextLevels: newLevels,
          previousLocalLevel: state.localAudioLevel,
          nextLocalLevel: newLocalLevel,
        )) {
          state = _stateWith(
            speakingUids: newSpeaking,
            isLocalSpeaking: effectiveLocal,
            speakingLevels: newLevels,
            localAudioLevel: newLocalLevel,
          );
        }
      case AgoraVoiceSignalType.userMuteAudio:
        final remoteUid = signal.remoteUid;
        if (remoteUid != null) {
          final isMuted = signal.isMuted ?? false;
          final currentMuted = Set<int>.from(state.mutedUids);
          final changed = isMuted
              ? currentMuted.add(remoteUid)
              : currentMuted.remove(remoteUid);
          if (changed) {
            final wasSpeaking = state.speakingUids.contains(remoteUid);
            final currentSpeaking = isMuted && wasSpeaking
                ? (Set<int>.from(state.speakingUids)..remove(remoteUid))
                : state.speakingUids;
            // لا نترك شدّة معلّقة لمستخدم كُتم صوته، وإلا بقيت حلقته
            // متوهّجة إلى الأبد لأن Agora لن يرسل عنه قراءة بعد الكتم.
            final currentLevels = isMuted && wasSpeaking
                ? (Map<int, double>.from(state.speakingLevels)
                    ..remove(remoteUid))
                : state.speakingLevels;
            state = _stateWith(
              mutedUids: currentMuted,
              speakingUids: currentSpeaking,
              speakingLevels: currentLevels,
            );
          }
        }
      case AgoraVoiceSignalType.phoneAudioPermissionDenied:
        // **رفض الإذن لا يمسّ المكالمة الصوتية.** الجلسة سليمة والميكروفون
        // يعمل؛ الذي سقط هو مشاركة صوت الهاتف وحدها. فلو أعلنّا `failed` هنا
        // لانتهت مكالمة قائمة بسبب ميزة ثانوية — وهو ضرر أكبر من العطل نفسه.
        // ترفع راية فقط، والحوار يقرؤها ويشرح للمستخدم ما ينقصه بالضبط.
        state = _stateWith(isPhoneAudioPermissionDenied: true);
    }
  }

  VoiceRoomState _stateWith({
    bool? isMicrophoneMuted,
    bool? isMutedByRoomOwner,
    bool? isListeningSuspended,
    bool? isNetworkConnectionLost,
    int? latencyMs,
    String? networkQualityLabel,
    Set<int>? speakingUids,
    bool? isLocalSpeaking,
    Map<int, double>? speakingLevels,
    double? localAudioLevel,
    Set<int>? mutedUids,
    Set<String>? personalMutedUserIds,
    bool? isPhoneAudioPermissionDenied,
  }) => VoiceRoomState(
    status: state.status,
    roomId: state.roomId,
    isMicrophoneMuted: isMicrophoneMuted ?? state.isMicrophoneMuted,
    isMutedByRoomOwner: isMutedByRoomOwner ?? state.isMutedByRoomOwner,
    isListeningSuspended: isListeningSuspended ?? state.isListeningSuspended,
    isNetworkConnectionLost:
        isNetworkConnectionLost ?? state.isNetworkConnectionLost,
    latencyMs: latencyMs ?? state.latencyMs,
    networkQualityLabel: networkQualityLabel ?? state.networkQualityLabel,
    failureMessage: state.failureMessage,
    speakingUids: speakingUids ?? state.speakingUids,
    isLocalSpeaking: isLocalSpeaking ?? state.isLocalSpeaking,
    speakingLevels: speakingLevels ?? state.speakingLevels,
    localAudioLevel: localAudioLevel ?? state.localAudioLevel,
    mutedUids: mutedUids ?? state.mutedUids,
    // **تمرير صريح لازم، ونسيانه يُنتج أخطر عطل في الميزة:** أحداث الصوت
    // (شدّة الكلام، من يتحدث، من صمت) تقع عشرات المرات في الثانية، وكل واحد
    // منها يبني حالة **كاملة** من هنا. فلو لم تُمرَّر هذه المجموعة لَبُنيت
    // حالة بلا مكتمين، فيُمسح الإسكات بعد أجزاء من الثانية. **ولا خطأ يظهر:**
    // الزر يبقى «سماع»، واللاعب يكتم ثم يسمع فوراً، ويظن أن الميزة لا تعمل.
    // ولا يكشفه التحليل الساكن لأن البناء كامل وصحيح نحوياً.
    personalMutedUserIds: personalMutedUserIds ?? state.personalMutedUserIds,
    isPhoneAudioPermissionDenied:
        isPhoneAudioPermissionDenied ?? state.isPhoneAudioPermissionDenied,
  );

  Future<void> _refreshToken(String roomId) async {
    if (_tokenRefreshInFlight) return;
    _tokenRefreshInFlight = true;
    // نحفظ الجيل الحالي: إن حدث disconnect أثناء التجديد (يرفع الجيل) فهذه
    // المحاولة صارت لاتية، فلا يجوز أن تُعيد الحالة إلى failed بعد خروج نظيف.
    final generation = _connectGeneration;
    try {
      // **محاولة ثانية قبل إسقاط الجلسة (إصلاح v7).** كان فشل واحد عابر —
      // ومضة شبكة أو استجابة خادم متأخرة — يُنهي مكالمة سليمة ويُخرج اللاعب
      // من صوت غرفته. وعمر الإذن 60 ثانية والتجديد كل 30، فهامش المحاولة
      // الثانية كامل وآمن.
      var renewed = false;
      for (var attempt = 0; attempt < 2 && !renewed; attempt++) {
        try {
          if (attempt > 0) {
            // مهلة قصيرة بين المحاولتين حتى لا تلتقي الثانية الومضة نفسها.
            await Future<void>.delayed(const Duration(seconds: 2));
            if (generation != _connectGeneration) return;
          }
          final credentials = await _tokenClient.requestForRoom(
            roomId,
            forceRefresh: true,
          );
          if (generation != _connectGeneration) return;
          await _voiceService.renewToken(
            credentials.token,
            canPublish: credentials.canPublish,
          );
          if (!credentials.canPublish && !state.isMicrophoneMuted) {
            await _voiceService.setMicrophoneMuted(true);
          }
          state = _stateWith(
            isMutedByRoomOwner: !credentials.canPublish,
            isMicrophoneMuted:
                !credentials.canPublish || state.isMicrophoneMuted,
          );
          renewed = true;
        } catch (_) {
          // نبتلع فشل المحاولة الأولى فقط؛ فشل الثانية يسلك مسار الإسقاط أدناه.
        }
      }
      if (renewed || generation != _connectGeneration) return;
      _tokenClient.clearCache(roomId);
      _setFailed('انتهى إذن الصوت وتعذر تجديده.');
      // Must leave channel and cleanup foreground/awake state on token failure.
      unawaited(
        _enqueueChannelOperation(() => _voiceService.leave())
            .catchError((_) {}),
      );
      unawaited(VoiceForegroundService.stop().catchError((_) {}));
      unawaited(
        ScreenAwakeService.setVoiceSessionActive(false).catchError((_) {}),
      );
    } finally {
      _tokenRefreshInFlight = false;
    }
  }

  /// يبدّل إسكات عضو **على هذا الجهاز وحده**.
  ///
  /// وهذا هو المفهوم الوحيد الذي تنفذه هذه الدالة، وهو **غير** إسكات المالك
  /// لصوت عضو (`isVoiceMutedByOwner`) في شيء: ذاك يكتم ميكروفون العضو عند
  /// الجميع ويُعلن، وهذا يخفض سماعك لصوته وحدك **ولا يخرج من جهازك**.
  ///
  /// @param targetUserId العضو المراد إسكاته.
  /// @param targetIsBot هل هو بوت؟ البوت لا يُسكت لأن اللاعب يحتاج مؤثرات
  ///        الخصم في اللعبة (تحضيره وإطلاقه)، وكتمه يُعطّل اللعبة لا يُسكت
  ///        مزعجاً.
  /// @returns سبب منع التنفيذ، أو `null` عند النجاح. ويعيد السبب نصاً لا
  ///          استثناءً لأن المستدعي يعلن للمستخدم ولا يُفشل عملية.
  Future<String?> togglePersonalMute({
    required String targetUserId,
    required bool targetIsBot,
  }) async {
    final currentUserId = ref.read(authControllerProvider).user?.id ?? '';
    final muted = state.personalMutedUserIds.contains(targetUserId.trim());

    // القرار في الوحدة الخالصة لا هنا: «من يُسمح بإسكاته» عرضة لعطل صامت
    // (كتم النفس، كتم بوت) أسهل إثباته بفحص مفصول عن محرك الصوت.
    final decision = resolvePersonalMute(
      targetUserId: targetUserId,
      currentUserId: currentUserId,
      targetIsBot: targetIsBot,
      muted: muted,
    );
    if (!decision.allowed) {
      return switch (decision.rejection) {
        PersonalMuteRejection.self => 'self',
        PersonalMuteRejection.bot => 'bot',
        null => 'unknown',
      };
    }

    final nextMuted = !muted;
    final applied = await _voiceService.setUserPlaybackVolume(
      userId: targetUserId,
      // `!` مقصود: القرار المسموح يحمل مستوى دائماً، ولو جعلته بقيمة افتراضية
      // لَمَرَّر `100` بصمت عند خطأ في القرار — أي رفع صوت من أراد كتمه.
      volume: decision.effectiveVolume!,
    );

    // **لا نُحدّث الواجهة إلا بعد نجاح النداء.** لو حدّثناها أولاً لظهر الزر
    // «سماع» ثم لم يُطبَّق الكتم (محرك غير جاهز أو خطأ)، فيَسمع اللاعب من قال
    // إنه كتمه ويظن أن الزر لا يعمل — والأسوأ أنه يظن أن صوتاً سُمع سهواً.
    if (!applied) return 'failed';

    _voiceService.setPersonalMuted(targetUserId, nextMuted);
    state = _stateWith(
      personalMutedUserIds: {
        ...state.personalMutedUserIds.where((id) => id != targetUserId.trim()),
        if (nextMuted) targetUserId.trim(),
      },
    );
    return null;
  }

  void _bindExternalCallMonitors() {
    if (_monitorsBound) return;
    _monitorsBound = true;
    try {
      _nativeCallAudioSub?.cancel();
      _nativeCallAudioSub = SystemAudioService.instance.onCallAudioStateChanged
          .listen(
            _handleNativeCallAudioState,
            onError: (_) {},
          );
    } catch (_) {}
    unawaited(_subscribeAudioSessionInterruptions());
  }

  Future<void> _subscribeAudioSessionInterruptions() async {
    try {
      final session = await AudioSession.instance;
      if (!ref.mounted) return;
      await _audioInterruptionSub?.cancel();
      _audioInterruptionSub = session.interruptionEventStream.listen(
        _handleAudioInterruption,
        onError: (_) {},
      );
    } catch (_) {
      // بيئات الاختبار بدون ربط منصّات تخرج بهدوء.
    }
  }

  bool get _isActiveVoiceSession =>
      state.roomId != null &&
      (state.status == VoiceConnectionStatus.connected ||
          state.status == VoiceConnectionStatus.connecting);

  void _handleAudioInterruption(AudioInterruptionEvent event) {
    if (!ref.mounted) return;
    if (shouldSuspendRoomVoiceForAudioInterruption(
      event,
      isInRoomVoice: _isActiveVoiceSession,
      isPrivateCallActive: _privateCallOwnsAudio,
    )) {
      unawaited(suspendForCall(VoiceCallInterruptionSource.externalCall));
      return;
    }
    if (shouldResumeRoomVoiceFromExternalCall(
      interruption: event,
      isSuspendedForExternalCall:
          _interruptionSource == VoiceCallInterruptionSource.externalCall,
      isPrivateCallActive: _privateCallOwnsAudio,
    )) {
      unawaited(
        resumeAfterCallEnded(VoiceCallInterruptionSource.externalCall),
      );
    }
  }

  void _handleNativeCallAudioState(CallAudioState callState) {
    if (!ref.mounted) return;
    if (shouldSuspendRoomVoiceForNativeCallState(
      callState,
      isInRoomVoice: _isActiveVoiceSession,
      isPrivateCallActive: _privateCallOwnsAudio,
    )) {
      unawaited(suspendForCall(VoiceCallInterruptionSource.externalCall));
      return;
    }
    if (shouldResumeRoomVoiceFromExternalCall(
      callAudioState: callState,
      isSuspendedForExternalCall:
          _interruptionSource == VoiceCallInterruptionSource.externalCall,
      isPrivateCallActive: _privateCallOwnsAudio,
    )) {
      unawaited(
        resumeAfterCallEnded(VoiceCallInterruptionSource.externalCall),
      );
    }
  }

  void _startExternalCallEndWatcher() {
    _externalCallEndPollTimer?.cancel();
    var elapsedTicks = 0;
    _externalCallEndPollTimer = Timer.periodic(
      const Duration(seconds: 2),
      (timer) async {
        elapsedTicks++;
        if (!ref.mounted ||
            _interruptionSource != VoiceCallInterruptionSource.externalCall ||
            elapsedTicks > 3600) {
          timer.cancel();
          return;
        }
        final state = await SystemAudioService.instance.getCallAudioState();
        if (state == null || !ref.mounted) return;
        if (shouldResumeRoomVoiceFromExternalCall(
          callAudioState: state,
          isSuspendedForExternalCall:
              _interruptionSource == VoiceCallInterruptionSource.externalCall,
          isPrivateCallActive: _privateCallOwnsAudio,
        )) {
          timer.cancel();
          unawaited(
            resumeAfterCallEnded(VoiceCallInterruptionSource.externalCall),
          );
        }
      },
    );
  }

  void _setFailed(String message) {
    unawaited(ScreenAwakeService.setVoiceSessionActive(false));
    _completePendingConnection(_JoinAttemptOutcome.failed);
    state = VoiceRoomState(
      status: VoiceConnectionStatus.failed,
      roomId: state.roomId,
      isMicrophoneMuted: true,
      isMutedByRoomOwner: state.isMutedByRoomOwner,
      isListeningSuspended: state.isListeningSuspended,
      isNetworkConnectionLost: state.isNetworkConnectionLost,
      latencyMs: state.latencyMs,
      networkQualityLabel: 'فشل الاتصال',
      failureMessage: message,
      // **والكتم الشخصي لا يُفقد عند الفشل.** إعادة المحاولة لا تُغيّر من
      // كتمه المستخدم؛ ومسحه هنا يعني أن محاولة اتصال فاشلة تُسمعه من كان
      // صامتاً — وهو عكس ما اختاره.
      personalMutedUserIds: _voiceService.personalMutedUids,
    );
  }
}
