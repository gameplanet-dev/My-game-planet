import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/application/session_controller.dart';
import '../../features/auth/data/user_profile_repository.dart';
import '../../features/rooms/application/voice_room_controller.dart';
import '../../features/settings/application/settings_controller.dart';
import '../../features/social/data/social_repository.dart';
import '../../shared/models/app_settings.dart';
import '../../shared/models/app_user.dart';
import '../accessibility/accessibility.dart';
import '../l10n/app_strings.dart';
import '../voice/voice_call_interruption_policy.dart';
import '../voice/voice_foreground_service.dart';
import 'call_notifications_service.dart';
import 'private_call_audio_cue_service.dart';
import 'private_call_models.dart';
import 'private_call_repository.dart';
import 'private_call_service.dart';

final privateCallRepositoryProvider = Provider<PrivateCallRepository>(
  (ref) => PrivateCallRepository(),
);

final privateCallServiceProvider = Provider<PrivateCallService>((ref) {
  final service = PrivateCallService();
  ref.onDispose(() {
    unawaited(service.disposeCall());
  });
  return service;
});

final privateCallAudioCueServiceProvider = Provider<PrivateCallAudioCueService>(
  (ref) {
    final cueService = PrivateCallAudioCueService();
    ref.onDispose(() {
      unawaited(cueService.dispose());
    });
    return cueService;
  },
);

final privateCallControllerProvider =
    NotifierProvider<PrivateCallController, PrivateCallState>(
      PrivateCallController.new,
    );

/// متحكّم المكالمات الصوتية الخاصة P2P في GamePlanet.
///
/// يدير حالة الرنين والاتصال والعدّاد والتصغير وكتم الميكروفون ومكبر الصوت،
/// مع إخراج فوري كامل من صوت الغرفة عند البدء أو الإجابة وإعادة الانضمام
/// مكتوماً عند انتهاء المكالمة.
class PrivateCallController extends Notifier<PrivateCallState> {
  StreamSubscription<PrivateCallRecord?>? _callDocSub;
  Timer? _ringTimeoutTimer;
  Timer? _durationTimer;
  int _callGeneration = 0;
  bool _answerApplied = false;
  bool _hangupInFlight = false;

  PrivateCallRepository get _repository =>
      ref.read(privateCallRepositoryProvider);
  PrivateCallService get _callService => ref.read(privateCallServiceProvider);
  PrivateCallAudioCueService get _cueService =>
      ref.read(privateCallAudioCueServiceProvider);

  @override
  PrivateCallState build() {
    ref.onDispose(() {
      _ringTimeoutTimer?.cancel();
      _durationTimer?.cancel();
      unawaited(_callDocSub?.cancel());
    });
    return const PrivateCallState.idle();
  }

  AppStrings _strings() {
    final language = ref.read(settingsControllerProvider).language;
    final code = switch (language) {
      AppLanguage.arabic => 'ar',
      AppLanguage.english => 'en',
      AppLanguage.french => 'fr',
      AppLanguage.spanish => 'es',
    };
    return AppStrings.forLanguageCode(code);
  }

  void _announce(String arabicKey, [Map<String, Object?> params = const {}]) {
    try {
      Accessibility.announceGlobal(_strings().text(arabicKey, params));
    } catch (_) {}
  }

  /// بدء مكالمة صادرة من الملف الشخصي للاعب آخر.
  Future<void> startOutgoingCall({
    required AppUser targetUser,
    required bool isFriend,
    required bool isBlocked,
  }) async {
    final currentUser = ref.read(authControllerProvider).user;
    if (currentUser == null || currentUser.id == targetUser.id) return;
    var hasBlock = isBlocked;
    if (!hasBlock) {
      try {
        hasBlock = await ref
            .read(socialRepositoryProvider)
            .hasActiveBlock(userId: currentUser.id, otherUserId: targetUser.id);
      } on UnimplementedError {
        hasBlock = isBlocked;
      } catch (_) {}
    }
    if (!targetUser.allowsCallFrom(isFriend: isFriend, isBlocked: hasBlock)) {
      _announce('لا يسمح هذا المستخدم باستقبال المكالمات حالياً.');
      return;
    }
    if (state.isBusy) {
      _announce('أنت في مكالمة حالياً بالفعل.');
      return;
    }

    final gen = ++_callGeneration;
    _answerApplied = false;
    _hangupInFlight = false;
    final callId = _repository.allocateCallId();

    await _suspendRoomVoiceForCall();
    if (!ref.mounted || gen != _callGeneration) {
      await _releaseAudioAndMaybeResumeRoom();
      return;
    }

    final peerName = targetUser.displayName.trim().isEmpty
        ? 'مستخدم'
        : targetUser.displayName.trim();
    state = PrivateCallState(
      phase: PrivateCallPhase.outgoingRinging,
      callId: callId,
      peerId: targetUser.id,
      peerDisplayName: peerName,
      isIncoming: false,
      isMinimized: false,
      isMicrophoneMuted: false,
      isSpeakerphoneOn: false,
      statusMessage: 'جاري طلب المكالمة...',
    );
    _announce('جاري طلب المكالمة');
    unawaited(_cueService.startOutgoingRingback());

    try {
      final settingsLang = ref.read(settingsControllerProvider).language;
      if (ref.read(settingsControllerProvider).allowBackgroundWork) {
        unawaited(VoiceForegroundService.start(language: settingsLang));
      }
    } catch (_) {}

    try {
      final offerSdp = await _callService.startAsCaller(
        onPeerConnected: () => _handlePeerConnected(gen),
        onPeerHangup: () => unawaited(_handleRemoteEnd(gen)),
        onConnectionFailed: () => unawaited(_handleConnectionFailed(gen)),
      );
      if (!ref.mounted || gen != _callGeneration) {
        await _callService.disposeCall();
        return;
      }

      await _repository.createCallOffer(
        callId: callId,
        caller: currentUser,
        callee: targetUser,
        offerSdp: offerSdp,
      );
      if (!ref.mounted || gen != _callGeneration) return;

      _watchCallDocument(callId, gen);
      _startRingTimeout(callId, gen, markMissed: true);
    } catch (error) {
      if (gen != _callGeneration || !ref.mounted) return;
      final message = error is StateError
          ? error.message
          : 'تعذر بدء المكالمة الصوتية.';
      await _finishAndReset(
        announcementKey: message,
        playEndedCue: false,
      );
    }
  }

  /// استقبال مكالمة واردة عبر FCM أو فتح الإشعار.
  Future<void> handleIncomingCallPush({
    required String callId,
    required String callerId,
    required String callerDisplayName,
    bool autoAccept = false,
    bool openReplyPicker = false,
    bool fromSystemNotification = false,
  }) async {
    if (callId.isEmpty || callerId.isEmpty) return;
    if (state.isBusy && state.callId != callId) {
      try {
        await _repository.updateTerminalStatus(
          callId: callId,
          status: PrivateCallStatus.busy,
        );
      } catch (_) {}
      return;
    }
    if (state.callId == callId && state.isBusy) {
      if (openReplyPicker) {
        state = state.copyWith(isReplySheetRequested: true);
      } else if (autoAccept &&
          state.phase == PrivateCallPhase.incomingRinging) {
        await acceptIncomingCall();
      }
      return;
    }

    final gen = ++_callGeneration;
    _answerApplied = false;
    _hangupInFlight = false;

    PrivateCallRecord? record;
    try {
      record = await _repository.getCall(callId);
    } catch (_) {}
    if (!ref.mounted || gen != _callGeneration) return;
    if (record == null || record.status != PrivateCallStatus.ringing) {
      await CallNotificationsService.cancelIncomingCallNotification(callId);
      return;
    }

    final currentUserId = ref.read(authControllerProvider).user?.id;
    if (currentUserId != null && record.calleeId != currentUserId) {
      return;
    }

    final safeCallerName = callerDisplayName.trim().isNotEmpty
        ? callerDisplayName.trim()
        : record.callerDisplayName;

    state = PrivateCallState(
      phase: PrivateCallPhase.incomingRinging,
      callId: callId,
      peerId: callerId,
      peerDisplayName: safeCallerName,
      isIncoming: true,
      isMinimized: false,
      isReplySheetRequested: openReplyPicker,
      statusMessage: 'مكالمة صوتية واردة',
    );

    _watchCallDocument(callId, gen);
    _startRingTimeout(callId, gen, markMissed: false);

    if (autoAccept) {
      await acceptIncomingCall();
      return;
    }
    if (!fromSystemNotification && !openReplyPicker) {
      unawaited(_cueService.startIncomingRingtone());
    }
    _announce('{name} يتصل بك', {'name': safeCallerName});
  }

  /// قبول المكالمة الواردة والانضمام إليها مع الخروج الكامل من أي غرفة صوتية.
  Future<void> acceptIncomingCall() async {
    final callId = state.callId;
    if (callId == null ||
        state.phase != PrivateCallPhase.incomingRinging ||
        !state.isIncoming) {
      return;
    }
    final gen = _callGeneration;
    _ringTimeoutTimer?.cancel();
    _ringTimeoutTimer = null;
    await _cueService.stopRinging();
    await CallNotificationsService.cancelIncomingCallNotification(callId);

    state = state.copyWith(
      phase: PrivateCallPhase.connecting,
      isReplySheetRequested: false,
      isMinimized: false,
      statusMessage: 'جاري الاتصال...',
    );
    _announce('جاري الاتصال');

    await _suspendRoomVoiceForCall();
    if (!ref.mounted || gen != _callGeneration) {
      await _releaseAudioAndMaybeResumeRoom();
      return;
    }

    try {
      final settingsLang = ref.read(settingsControllerProvider).language;
      if (ref.read(settingsControllerProvider).allowBackgroundWork) {
        unawaited(VoiceForegroundService.start(language: settingsLang));
      }
    } catch (_) {}

    try {
      final record = await _repository.getCall(callId);
      if (!ref.mounted || gen != _callGeneration) return;
      if (record == null ||
          record.status != PrivateCallStatus.ringing ||
          record.offerSdp.isEmpty) {
        await _finishAndReset(
          announcementKey: 'انتهت المكالمة قبل الرد.',
          playEndedCue: true,
        );
        return;
      }

      final answerSdp = await _callService.acceptOfferAsCallee(
        offerSdp: record.offerSdp,
        onPeerConnected: () => _handlePeerConnected(gen),
        onPeerHangup: () => unawaited(_handleRemoteEnd(gen)),
        onConnectionFailed: () => unawaited(_handleConnectionFailed(gen)),
      );
      if (!ref.mounted || gen != _callGeneration) {
        await _callService.disposeCall();
        return;
      }

      await _repository.acceptCall(callId: callId, answerSdp: answerSdp);
    } catch (error) {
      if (gen != _callGeneration || !ref.mounted) return;
      final message = error is StateError
          ? error.message
          : 'تعذر إتمام الاتصال بالمكالمة.';
      try {
        await _repository.updateTerminalStatus(
          callId: callId,
          status: PrivateCallStatus.ended,
          endReason: 'connect_failed',
          notifyPeer: true,
        );
      } catch (_) {}
      await _finishAndReset(announcementKey: message, playEndedCue: true);
    }
  }

  /// رفض المكالمة الواردة دون إرسال رسالة.
  Future<void> rejectIncomingCall() async {
    final callId = state.callId;
    if (callId == null || !state.isBusy) return;
    _callGeneration++;
    _ringTimeoutTimer?.cancel();
    _ringTimeoutTimer = null;
    await CallNotificationsService.cancelIncomingCallNotification(callId);
    await _cueService.stopRinging();
    try {
      await _repository.updateTerminalStatus(
        callId: callId,
        status: PrivateCallStatus.rejected,
        notifyPeer: true,
      );
    } catch (_) {}
    await _finishAndReset(
      announcementKey: 'تم رفض المكالمة.',
      playEndedCue: false,
    );
  }

  /// رفض المكالمة وإرسال رسالة سريعة أو مخصصة مباشرة في الدردشة الخاصة مع المتصل.
  Future<void> rejectWithMessage({required String messageBody}) async {
    final peerId = state.peerId;
    final peerName = state.peerDisplayName ?? 'مستخدم';
    final callId = state.callId;
    final currentUser = ref.read(authControllerProvider).user;

    if (callId != null && state.isBusy) {
      _callGeneration++;
      _ringTimeoutTimer?.cancel();
      _ringTimeoutTimer = null;
      await CallNotificationsService.cancelIncomingCallNotification(callId);
      await _cueService.stopRinging();
      try {
        await _repository.updateTerminalStatus(
          callId: callId,
          status: PrivateCallStatus.rejected,
          endReason: 'rejected_with_message',
          notifyPeer: true,
        );
      } catch (_) {}
    }

    await _finishAndReset(announcementKey: null, playEndedCue: false);

    final trimmed = messageBody.trim();
    if (trimmed.isNotEmpty &&
        currentUser != null &&
        peerId != null &&
        peerId.isNotEmpty) {
      try {
        final peerProfile =
            await ref.read(userProfileRepositoryProvider).findById(peerId) ??
            AppUser(
              id: peerId,
              email: '',
              displayName: peerName,
              handle: '',
              gender: Gender.preferNotToSay,
              bio: '',
              presence: Presence.online,
            );
        await ref
            .read(socialRepositoryProvider)
            .sendDirectMessage(
              sender: currentUser,
              recipient: peerProfile,
              body: trimmed,
            );
        _announce('تم رفض المكالمة وإرسال الرسالة.');
        return;
      } catch (_) {}
    }
    _announce('تم رفض المكالمة.');
  }

  void clearReplySheetRequest() {
    if (state.isReplySheetRequested) {
      state = state.copyWith(isReplySheetRequested: false);
    }
  }

  /// إنهاء أو مغادرة المكالمة الحالية.
  Future<void> endCall() async {
    final callId = state.callId;
    if (callId == null || !state.isBusy || _hangupInFlight) return;
    _hangupInFlight = true;
    final wasRingingOutgoing =
        !state.isIncoming && state.phase == PrivateCallPhase.outgoingRinging;
    _callGeneration++;

    await _cueService.stopRinging();
    await CallNotificationsService.cancelIncomingCallNotification(callId);

    final sentViaDataChannel = await _callService.sendHangupControl();
    try {
      if (!sentViaDataChannel || wasRingingOutgoing) {
        await _repository.updateTerminalStatus(
          callId: callId,
          status: wasRingingOutgoing
              ? PrivateCallStatus.canceled
              : PrivateCallStatus.ended,
          notifyPeer: wasRingingOutgoing,
        );
      } else {
        // `ignore()` لا `catchError((_) {})`: مُعالج `catchError` على
        // `Future<void>` يرمي `ArgumentError` وقت التنفيذ بدل أن يُسكِت
        // الخطأ، فينقلب «الإسكات» عطلاً غير مُلتقَط في مسار إنهاء المكالمة.
        _repository
            .updateTerminalStatus(
              callId: callId,
              status: PrivateCallStatus.ended,
            )
            .ignore();
      }
    } catch (_) {}

    await _finishAndReset(
      announcementKey: wasRingingOutgoing
          ? 'تم إلغاء المكالمة.'
          : 'تم إنهاء المكالمة.',
      playEndedCue: true,
    );
  }

  Future<void> toggleMicrophone() async {
    if (!state.isBusy) return;
    final nextMuted = !state.isMicrophoneMuted;
    await _callService.setMicrophoneMuted(nextMuted);
    state = state.copyWith(isMicrophoneMuted: nextMuted);
    _announce(nextMuted ? 'تم إغلاق الميكروفون.' : 'تم فتح الميكروفون.');
  }

  Future<void> toggleSpeakerphone() async {
    if (!state.isBusy) return;
    final nextSpeaker = !state.isSpeakerphoneOn;
    await _callService.applySpeakerphone(nextSpeaker);
    state = state.copyWith(isSpeakerphoneOn: nextSpeaker);
    _announce(
      nextSpeaker ? 'تم تفعيل مكبر الصوت.' : 'تم التحويل إلى سماعة الأذن.',
    );
  }

  void minimizeCall() {
    if (!state.isBusy || state.isMinimized) return;
    state = state.copyWith(isMinimized: true);
    _announce('تم تصغير المكالمة، يمكنك متابعة الحديث في الخلفية.');
  }

  void expandCall() {
    if (!state.isBusy || !state.isMinimized) return;
    state = state.copyWith(isMinimized: false);
    _announce('تم فتح شاشة المكالمة.');
  }

  void _watchCallDocument(String callId, int gen) {
    unawaited(_callDocSub?.cancel());
    _callDocSub = _repository.watchCall(callId).listen(
      (record) async {
        if (!ref.mounted || gen != _callGeneration) return;
        if (record == null) {
          await _handleRemoteEnd(gen);
          return;
        }
        switch (record.status) {
          case PrivateCallStatus.ringing:
            return;
          case PrivateCallStatus.accepted:
            if (!state.isIncoming &&
                !_answerApplied &&
                record.answerSdp != null &&
                record.answerSdp!.trim().isNotEmpty) {
              _answerApplied = true;
              _ringTimeoutTimer?.cancel();
              _ringTimeoutTimer = null;
              unawaited(_cueService.stopRinging());
              if (state.phase != PrivateCallPhase.connected) {
                state = state.copyWith(
                  phase: PrivateCallPhase.connecting,
                  statusMessage: 'جاري الاتصال...',
                );
                _announce('جاري الاتصال');
              }
              try {
                await _callService.applyAnswerSdp(record.answerSdp!);
              } catch (_) {
                await _handleConnectionFailed(gen);
              }
            }
          case PrivateCallStatus.rejected:
            unawaited(_callDocSub?.cancel());
            _callDocSub = null;
            await _finishAndReset(
              announcementKey: 'رفض الطرف الآخر المكالمة.',
              playEndedCue: true,
            );
          case PrivateCallStatus.busy:
            unawaited(_callDocSub?.cancel());
            _callDocSub = null;
            await _finishAndReset(
              announcementKey: 'المستخدم في مكالمة أخرى حالياً.',
              playEndedCue: true,
            );
          case PrivateCallStatus.canceled:
          case PrivateCallStatus.missed:
          case PrivateCallStatus.ended:
            await _handleRemoteEnd(gen);
        }
      },
      onError: (_) {},
    );
  }

  void _startRingTimeout(String callId, int gen, {required bool markMissed}) {
    _ringTimeoutTimer?.cancel();
    _ringTimeoutTimer = Timer(const Duration(seconds: 40), () async {
      if (!ref.mounted || gen != _callGeneration) return;
      if (state.phase != PrivateCallPhase.outgoingRinging &&
          state.phase != PrivateCallPhase.incomingRinging) {
        return;
      }
      await CallNotificationsService.cancelIncomingCallNotification(callId);
      if (markMissed) {
        try {
          await _repository.updateTerminalStatus(
            callId: callId,
            status: PrivateCallStatus.missed,
            notifyPeer: true,
          );
        } catch (_) {}
      }
      await _finishAndReset(
        announcementKey: 'لم يرد الطرف الآخر على المكالمة.',
        playEndedCue: true,
      );
    });
  }

  void _handlePeerConnected(int gen) {
    if (!ref.mounted || gen != _callGeneration) return;
    if (state.phase == PrivateCallPhase.connected) return;
    _ringTimeoutTimer?.cancel();
    _ringTimeoutTimer = null;
    unawaited(_cueService.playCallConnected());
    // بمجرد نجاح WebRTC P2P، لم نعد بحاجة لمستمع Firestore لتقليل الاستهلاك!
    unawaited(_callDocSub?.cancel());
    _callDocSub = null;

    state = state.copyWith(
      phase: PrivateCallPhase.connected,
      elapsedSeconds: 0,
      clearStatusMessage: true,
    );
    _announce('بدأت المكالمة.');

    _durationTimer?.cancel();
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!ref.mounted ||
          gen != _callGeneration ||
          state.phase != PrivateCallPhase.connected) {
        return;
      }
      state = state.copyWith(elapsedSeconds: state.elapsedSeconds + 1);
    });
  }

  Future<void> _handleRemoteEnd(int gen) async {
    if (!ref.mounted || gen != _callGeneration || _hangupInFlight) return;
    _callGeneration++;
    await CallNotificationsService.cancelIncomingCallNotification(
      state.callId ?? '',
    );
    await _finishAndReset(
      announcementKey: 'انتهت المكالمة.',
      playEndedCue: true,
    );
  }

  Future<void> _handleConnectionFailed(int gen) async {
    if (!ref.mounted || gen != _callGeneration || _hangupInFlight) return;
    _callGeneration++;
    final callId = state.callId;
    if (callId != null) {
      // `ignore()` للسبب نفسه: `catchError((_) {})` على `Future<void>` يرمي.
      _repository
          .updateTerminalStatus(
            callId: callId,
            status: PrivateCallStatus.ended,
            endReason: 'ice_failed',
          )
          .ignore();
    }
    await _finishAndReset(
      announcementKey: 'انقطع الاتصال بالمكالمة.',
      playEndedCue: true,
    );
  }

  Future<void> _suspendRoomVoiceForCall() async {
    try {
      final voiceController = ref.read(voiceRoomControllerProvider.notifier);
      voiceController.setPrivateCallOwnsAudio(true);
      await voiceController.suspendForCall(
        VoiceCallInterruptionSource.privateCall,
      );
    } catch (error) {
      if (kDebugMode) {
        // ignore: avoid_print
        print('[PrivateCall] suspend room error: $error');
      }
    }
  }

  Future<void> _releaseAudioAndMaybeResumeRoom() async {
    try {
      await VoiceForegroundService.stop();
    } catch (_) {}
    try {
      final voiceController = ref.read(voiceRoomControllerProvider.notifier);
      voiceController.setPrivateCallOwnsAudio(false);
      await voiceController.resumeAfterCallEnded(
        VoiceCallInterruptionSource.privateCall,
      );
    } catch (_) {}
  }

  Future<void> _finishAndReset({
    required String? announcementKey,
    required bool playEndedCue,
  }) async {
    _ringTimeoutTimer?.cancel();
    _ringTimeoutTimer = null;
    _durationTimer?.cancel();
    _durationTimer = null;
    await _callDocSub?.cancel();
    _callDocSub = null;
    await _cueService.stopRinging();
    await _callService.disposeCall();
    if (playEndedCue) {
      await _cueService.playCallEnded();
    }
    state = const PrivateCallState.idle();
    _hangupInFlight = false;
    if (announcementKey != null && announcementKey.isNotEmpty) {
      _announce(announcementKey);
    }
    await _releaseAudioAndMaybeResumeRoom();
  }
}
