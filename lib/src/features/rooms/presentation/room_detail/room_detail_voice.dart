part of '../room_detail_screen.dart';

extension _RoomDetailVoice on _RoomDetailScreenState {
  void _showVoiceFeedback(String message) {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.clearSnackBars();
    messenger?.showSnackBar(
      SnackBar(content: Text(message)),
    );
    Accessibility.announce(context, message);
  }

  Future<void> _disconnectVoiceForSoloRoom(
    String roomId, {
    String? userId,
    required bool announceAndNotify,
  }) async {
    final controller = ref.read(voiceRoomControllerProvider.notifier);
    if (!controller.isDisconnectingFor(roomId)) {
      unawaited(controller.disconnect(expectedRoomId: roomId));
    }
    if (userId != null && userId.isNotEmpty) {
      unawaited(
        ref
            .read(roomsControllerProvider.notifier)
            .setMemberVoiceConnectionStatus(
              roomId: roomId,
              memberId: userId,
              status: RoomVoiceConnectionStatus.disconnected,
            )
            .catchError((_) {}),
      );
    }
    if (!announceAndNotify || !mounted || _isLeavingRoom) return;
    await ref.read(audioFeedbackProvider).play(AppSound.microphoneClosed);
    if (!mounted || _isLeavingRoom) return;
    Accessibility.announce(
      context,
      AppStrings.of(context)
          .text('أصبحت وحدك في الغرفة، تم إيقاف القناة الصوتية.'),
    );
  }

  void _enforceSoloVoicePolicy({
    required Room room,
    required String userId,
    required VoiceRoomState voice,
    required bool canUseVoiceChannel,
  }) {
    if (_isLeavingRoom || canUseVoiceChannel) return;
    final activeInRoom =
        voice.roomId == room.id &&
        (voice.status == VoiceConnectionStatus.connected ||
            voice.status == VoiceConnectionStatus.connecting);
    if (!activeInRoom) return;
    final controller = ref.read(voiceRoomControllerProvider.notifier);
    if (controller.isDisconnectingFor(room.id)) return;
    final wasConnected = voice.status == VoiceConnectionStatus.connected;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _isLeavingRoom) return;
      unawaited(
        _disconnectVoiceForSoloRoom(
          room.id,
          userId: userId,
          announceAndNotify: wasConnected,
        ),
      );
    });
  }

  Future<void> _handleVoiceButton(String roomId) async {
    final controller = ref.read(voiceRoomControllerProvider.notifier);
    var voice = ref.read(voiceRoomControllerProvider);
    final room = ref.read(roomDetailsProvider(roomId)).asData?.value;
    final currentUserId = ref.read(authControllerProvider).user?.id;
    final canUseVoiceChannel = canUseRoomVoiceChannel(
      room,
      userId: currentUserId,
    );
    if (!canUseVoiceChannel) {
      final activeInRoom =
          voice.roomId == roomId &&
          (voice.status == VoiceConnectionStatus.connected ||
              voice.status == VoiceConnectionStatus.connecting);
      if (activeInRoom) {
        await _disconnectVoiceForSoloRoom(
          roomId,
          userId: currentUserId,
          announceAndNotify: false,
        );
      }
      if (!mounted) return;
      _showVoiceFeedback(
        AppStrings.of(context).text('لا يمكنك فتح الميكروفون لوحدك في الغرفة.'),
      );
      return;
    }
    if (_manualVoiceLeaveRoomId == roomId) {
      _manualVoiceLeaveRoomId = null;
    }
    final isOwner =
        room != null && currentUserId != null && room.isOwner(currentUserId);
    final mutedByOwner = currentUserId == null
        ? false
        : (isOwner
            ? false
            : (room?.muteAllMembers == true ||
                (room?.members
                        .where((member) => member.userId == currentUserId)
                        .firstOrNull
                        ?.isVoiceMutedByOwner ??
                    false)));
    final connectedToRoom =
        voice.status == VoiceConnectionStatus.connected &&
        voice.roomId == roomId;
    if (!connectedToRoom) {
      if (voice.status == VoiceConnectionStatus.connecting &&
          voice.roomId == roomId &&
          controller.isConnectInFlightFor(roomId)) {
        Accessibility.announce(
          context,
          AppStrings.of(context).text('جارٍ الاتصال بالدردشة الصوتية. انتظر لحظة.'),
        );
        return;
      }
      await controller.connect(roomId, mutedByRoomOwner: mutedByOwner);
      if (!mounted) {
        return;
      }
      voice = ref.read(voiceRoomControllerProvider);
      if (voice.status != VoiceConnectionStatus.connected ||
          voice.roomId != roomId) {
        if (_autoVoiceJoinRequestedForRoomId == roomId) {
          _autoVoiceJoinRequestedForRoomId = null;
        }
        Accessibility.announce(
          context,
          voice.failureMessage == null
              ? AppStrings.of(context).text('تعذر فتح الميكروفون.')
              : AppStrings.of(context).errorText(voice.failureMessage!),
        );
        return;
      }
      await ref
          .read(roomsControllerProvider.notifier)
          .setMemberVoiceConnectionStatus(
            roomId: roomId,
            memberId: ref.read(authControllerProvider).user!.id,
            status: RoomVoiceConnectionStatus.connected,
          );
      final microphoneOpenedAutomatically = !voice.isMicrophoneMuted;
      if (microphoneOpenedAutomatically) {
        await _waitStartupRecoveryAudioIfPending();
        if (!mounted || _isLeavingRoom) return;
        await ref.read(audioFeedbackProvider).play(AppSound.microphoneOpened);
      }
      if (!mounted) {
        return;
      }
      Accessibility.announce(
        context,
        mutedByOwner
            ? AppStrings.of(context).text(
                'انضممت إلى الدردشة الصوتية للاستماع فقط. لا يمكنك فتح الميكروفون لأن مالك الغرفة كتمك.',
              )
            : microphoneOpenedAutomatically
            ? AppStrings.of(
                context,
              ).text('انضممت إلى الدردشة الصوتية وتم فتح الميكروفون تلقائياً.')
            : AppStrings.of(context).text(
                'انضممت إلى الدردشة الصوتية. الميككروفون مغلق، اضغط فتح الميكروفون عندما تكون مستعداً.',
              ),
      );
      return;
    }

    if (voice.isMutedByRoomOwner || mutedByOwner) {
      Accessibility.announce(
        context,
        AppStrings.of(context)
            .text('لا يمكنك فتح الميكروفون الآن لأن مالك الغرفة كتمك.'),
      );
      return;
    }

    // إن كان الاتصال الصوتي منقطعاً أو يفشل، لا نحاول تبديل الميكروفون ولا
    // نُعلن نجاحاً وهمياً؛ نُعلم اللاعب بأن الصوت غير متصل.
    if (voice.isNetworkConnectionLost) {
      Accessibility.announce(
        context,
        AppStrings.of(context).text('تعذر تغيير حالة الميكروفون. الاتصال الصوتي غير مستقر.'),
      );
      return;
    }

    final changed = await controller.toggleMicrophone();
    if (!mounted) {
      return;
    }
    final microphoneOpen = !ref
        .read(voiceRoomControllerProvider)
        .isMicrophoneMuted;
    await ref
        .read(audioFeedbackProvider)
        .play(
          microphoneOpen
              ? AppSound.microphoneOpened
              : AppSound.microphoneClosed,
        );
    if (!mounted) {
      return;
    }
    if (!changed) {
      Accessibility.announce(
        context,
        AppStrings.of(context).text('تعذر تغيير حالة الميكروفون. حاول مجدداً.'),
      );
      return;
    }
    Accessibility.announce(
      context,
      microphoneOpen
          ? AppStrings.of(context).text('تم فتح الميكروفون.')
          : AppStrings.of(context).text('تم إغلاق الميكروفون.'),
    );
  }

  void _maybeAutoJoinVoice({
    required String roomId,
    required bool isMember,
    required bool canUseVoiceChannel,
    required bool mutedByRoomOwner,
    required bool enabled,
  }) {
    if (!isMember || !canUseVoiceChannel || !enabled || mutedByRoomOwner) {
      return;
    }
    final voice = ref.read(voiceRoomControllerProvider);
    final connectedToRoom =
        voice.status == VoiceConnectionStatus.connected &&
        voice.roomId == roomId;
    if (connectedToRoom || _autoVoiceJoinRequestedForRoomId == roomId) {
      return;
    }
    _autoVoiceJoinRequestedForRoomId = roomId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_handleVoiceButton(roomId));
      }
    });
  }

  Future<void> _leaveVoiceChat(String roomId) async {
    _manualVoiceLeaveRoomId = roomId;
    final voice = ref.read(voiceRoomControllerProvider);
    final connectedToRoom =
        voice.status == VoiceConnectionStatus.connected &&
        voice.roomId == roomId;
    if (!connectedToRoom) {
      Accessibility.announce(
        context,
        AppStrings.of(context).text('أنت غير منضم إلى الدردشة الصوتية.'),
      );
      return;
    }
    final currentUser = ref.read(authControllerProvider).user;
    if (currentUser != null) {
      await ref
          .read(roomsControllerProvider.notifier)
          .setMemberVoiceConnectionStatus(
            roomId: roomId,
            memberId: currentUser.id,
            status: RoomVoiceConnectionStatus.disconnected,
          );
    }
    await ref.read(voiceRoomControllerProvider.notifier).disconnect();
    if (!mounted) {
      return;
    }
    await ref.read(audioFeedbackProvider).play(AppSound.microphoneClosed);
    if (!mounted) {
      return;
    }
    Accessibility.announce(
      context,
      AppStrings.of(context).text('خرجت من الدردشة الصوتية.'),
    );
  }


  void _synchronizeVoiceConnectionStatus({
    required String roomId,
    required String userId,
    required bool isMember,
    required VoiceRoomState voice,
  }) {
    if (_isLeavingRoom) return;
    if (!isMember) {
      _lastPublishedVoiceStatusKey = null;
      return;
    }
    final isConnectedToRoom =
        voice.status == VoiceConnectionStatus.connected &&
        voice.roomId == roomId;
    final status = isConnectedToRoom
        ? voice.isNetworkConnectionLost
              ? RoomVoiceConnectionStatus.connectionLost
              : RoomVoiceConnectionStatus.connected
        : RoomVoiceConnectionStatus.disconnected;
    final statusKey = '$roomId:${status.name}';
    if (_lastPublishedVoiceStatusKey == statusKey) {
      return;
    }
    _lastPublishedVoiceStatusKey = statusKey;
    unawaited(
      _publishVoiceConnectionStatus(
        roomId: roomId,
        userId: userId,
        status: status,
        statusKey: statusKey,
      ),
    );
  }

  Future<void> _publishVoiceConnectionStatus({
    required String roomId,
    required String userId,
    required RoomVoiceConnectionStatus status,
    required String statusKey,
  }) async {
    try {
      await ref
          .read(roomsControllerProvider.notifier)
          .setMemberVoiceConnectionStatus(
            roomId: roomId,
            memberId: userId,
            status: status,
          );
    } catch (_) {
      if (_lastPublishedVoiceStatusKey == statusKey) {
        _lastPublishedVoiceStatusKey = null;
      }
    }
  }


  // أُزيل نظام «الطرد لعدم فتح المايك خمس دقائق» كاملاً (تنبيه 4 دقائق + طرد
  // 5 دقائق + الطرد الذاتي). السبب: الطرد لفقد الاتصال (90 ثانية على الخادم)
  // يغطّي الحالة الحقيقية، وكان هذا النظام يُخرج عضواً **حاضراً ومستمعاً**
  // لمجرد أنه لم يفتح ميكروفونه — وهو سلوك خاطئ في غرفة مبنية للمكفوفين.
  // أُزيلت معه كل استعلاماته: `inVoice` و`voiceDisconnectedSince` في الـ DO
  // و`VOICE_INACTIVE_GRACE_MS` ومؤقّتا الواجهة.

  /// يعلن مسموعاً عن من أخذ الكلام — المعادل السمعي لحلقة «يتحدث الآن».
  ///
  /// حلقة `GpSpeakingRing` المرئية تخدم المبصر وحده، وهذه المنصة بُنيت
  /// للمكفوف أولاً، فلا يجوز أن تبقى معلومة «من يتحدث» حبيسة العين.
  ///
  /// **القسمة بين هذا الملف والسياسة:** كل ما هو منطقي — متى يُعلن ومتى
  /// يُسكت وكيف يُختار المهيمن — في `SpeakingAnnouncementPolicy` وهو خالص
  /// ومُختبَر. أما هنا فما لا تعرفه السياسة ولا يجب أن تعرفه: أسماء
  /// الأعضاء، والنطق الفعلي، وحالة الغرفة.
  void _trackSpeakingAnnouncements({
    required Room room,
    required String userId,
    required VoiceRoomState voice,
    required bool enabled,
  }) {
    final now = DateTime.now();
    final previousTick = _lastSpeakingAnnouncementTick;
    _lastSpeakingAnnouncementTick = now;

    // أول نداء بعد بناء الشاشة لا يملك فاصلاً زمنياً معلوماً، فنبدأ من صفر
    // بدل اختراع فاصل وهمي منذ آخر مرة فُتحت فيها الشاشة.
    final elapsed = previousTick == null
        ? Duration.zero
        : now.difference(previousTick);

    final voiceLive =
        voice.status == VoiceConnectionStatus.connected && !_isLeavingRoom;

    final announcedUid = _speakingAnnouncementPolicy.advance(
      elapsed: elapsed,
      speakerLevels: voice.speakingLevels,
      localUid: agoraUidForUserId(userId),
      enabled: enabled && voiceLive,
    );
    if (announcedUid == null) return;

    final speaker = room.members
        .where((member) => agoraUidForUserId(member.userId) == announcedUid)
        .firstOrNull;
    // عضو غادر الغرفة للتوّ: لا اسم ننطقه، ولا ننطق معرّفاً رقمياً بلا معنى.
    if (speaker == null) return;

    final message = AppStrings.of(
      context,
    ).text('{name} يتحدث الآن', {'name': speaker.displayName});
    // النطق أثر جانبي، والنداء يأتي من داخل `build` — نؤجّله إلى ما بعد
    // الإطار حتى لا نُحدِث أثراً أثناء البناء.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _isLeavingRoom) return;
      Accessibility.announce(context, message);
    });
  }
}
