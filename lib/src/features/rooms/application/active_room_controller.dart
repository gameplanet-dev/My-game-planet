import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/audio/audio_feedback_service.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/rooms/room_presence_client.dart';
import '../../../shared/models/app_settings.dart';
import '../../../shared/models/room.dart';
import '../../../shared/models/room_join_request.dart';
import '../../auth/application/session_controller.dart';
import '../../settings/application/settings_controller.dart';
import '../../users/data/user_directory_client.dart';
import '../data/firestore_rooms_repository.dart';
import 'room_voice_availability.dart';
import 'voice_room_controller.dart';

final activeRoomIdProvider =
    NotifierProvider<ActiveRoomIdNotifier, String?>(ActiveRoomIdNotifier.new);

class ActiveRoomIdNotifier extends Notifier<String?> {
  final Set<String> _voluntaryLeftRoomIds = <String>{};

  @override
  String? build() => null;

  bool isVoluntaryLeave(String roomId) =>
      _voluntaryLeftRoomIds.contains(roomId);

  void markVoluntaryLeave(String roomId) {
    _voluntaryLeftRoomIds.add(roomId);
    clearIf(roomId);
  }

  void clearVoluntaryLeave(String roomId) {
    _voluntaryLeftRoomIds.remove(roomId);
  }

  void setActiveRoom(String roomId) {
    if (_voluntaryLeftRoomIds.contains(roomId)) {
      return;
    }
    if (state != roomId) {
      state = roomId;
    }
  }

  void clearActiveRoom() {
    state = null;
  }

  void clearIf(String roomId) {
    if (state == roomId) {
      state = null;
    }
  }
}

/// **حاوية الغرفة الجارية لا تُفرَّغ عند مجرّد مغادرة شاشتها.**
///
/// النافذة تأتي من [ActiveRoomController.autoDisposeGrace] ليكون الرقم واحداً
/// لا نسختين: القيمة تُقرأ في الاختبار وفي المتحكّم معاً، فلا يتباعد شرحُها عن
/// قيمتها.
const Duration activeRoomAutoDisposeGrace =
    ActiveRoomController.autoDisposeGrace;

final activeRoomControllerProvider =
    NotifierProvider<ActiveRoomController, Room?>(
      ActiveRoomController.new,
      isAutoDispose: true,
    );

// **لم يبق في العميل مؤقّت لتسجيل فقد الاتصال — وقد أُزيل بسببه المقيس.**
//
// كان هنا ثابتٌ لمهلة سماحٍ محلية (٧٠ ثانية) ومؤقّت يكتب الحدث على الجهاز
// بعد مهلة الخادم **زائد** سبعين ثانية أخرى. والنتيجة أن تبويبة «الاتصال» في
// `RoomLogScreen` كانت تُظهر «لا أحداث» دائماً: العضو ينقطع، يُعلن الخادم
// الفقدان بعد ٧٠ ثانية، ثم تعود أول نبضة فتُعيد حالته `connected` وتُلغي
// المؤقّت المحلي **قبل أن يكتب شيئاً**. أي أن الكتابة كانت مشروطة بعدم عودة
// صاحبها — وهي حالة لا تقع عملياً إلا لمن خرج نهائياً، وعندها لا جهاز يكتب.
//
// والانتقال الحقيقي (connected ⇄ connectionLost) يعرفه `RoomPresenceObject`
// وحده لأنه صاحب المهلة، فصار هو من يكتب `memberConnectionLost` و
// `memberConnectionRestored` في `rooms/{roomId}/roomLog`. وحُذف المسار
// المحلي كاملاً بدل إبقائه احتياطاً: مسارٌ لا يُنفَّذ يُقرأ كأنه يعمل.

class ActiveRoomController extends Notifier<Room?> {
  Map<String, String>? _knownMemberNames;
  Map<String, RoomVoiceConnectionStatus>? _knownVoiceConnectionStatuses;
  Map<String, RoomConnectionStatus>? _knownRoomConnectionStatuses;
  String? _knownModerationEventId;
  Set<String>? _knownJoinRequestIds;
  bool _hasTrackedModerationEvent = false;
  String? _trackedRoomId;
  Timer? _presenceHeartbeatTimer;
  bool? _lastAppliedOwnerVoiceMute;
  bool? _knownOwnerVoiceMute;
  bool? _knownOwnerTextBlocked;
  String? _previousPhoneAudioSharerId;

  /// **الغرفة الجارية صفةٌ للجلسة، لا للشاشة التي تُعرض فيها.**
  ///
  /// العطل الذي كشفه هذا التعليق: كان المزوّد `autoDispose` بلا مهلة موصوفة،
  /// فحين يخرج المستخدم من شاشة الغرفة تُفرَّغ حاويته بعد مهلة Riverpod
  /// الافتراضية فيعود `null`. والأثر لم يكن على شاشة الغرفة — هي مغلقة أصلاً —
  /// بل على **مشترك يعيش خارجها**: خدمة المؤثرات الصوتية تسأل «هل توجد غرفة
  /// جارية؟» عند **كل تغيير في الإعدادات**، لتحكم هل الصوت داخل نطاق مسموح
  /// (`ambientSoundAppWide || _currentRoom != null`). والطريق إلى «الإعدادات»
  /// يمرّ حتماً بمغادرة شاشة الغرفة، فكان الجواب `null` في كل مرة ⇒
  /// `shouldPlay = false` ⇒ لا صوت. ثم يُعاد تشغيل التطبيق فيُبنى المزوّد من
  /// جديد فيعمل الصوت — فيبدو أن الإعداد «لم يُطبَّق إلا بعد إعادة التشغيل»،
  /// مع أن `SharedPreferences` كان قد حفظه صحيحاً من أول مرة.
  ///
  /// والقاعدة العامة التي كشفها العطل: **قيمة تعيش أطول من مخزنها وتُقرأ من
  /// مشترك آخر، ستُقرأ «مغيبة» من نافذة ذلك المشترك.** والمهلة وحدها لا
  /// تُصلحها — تُخفي الإسقاط لحظةً فقط لتعود القيمة فتُسقط بعده. ولذلك ضُبطت
  /// هنا على نافذة أطول من أي جلسة تصفّح واقعية، بدل حساب «كم يستغرق الوصول
  /// إلى الإعدادات» — وهو حساب يعتمد على سلوك المستخدم لا على المنطق، فينكسر
  /// بأول مستخدم يبقى في الإعدادات أطول مما توقّعنا.
  ///
  /// والثمن مقصود ومحدود: نبضة حضور الغرفة تبقى ما دام `activeRoomId` مضبوطاً.
  /// وهو **السلوك الصحيح** — الحضور في غرفة لا يتوقف بمجرد مغادرة شاشتها؛
  /// وهذا بعينه ما تصفه شاشة الأصدقاء عن المستخدم نفسه. والمحو يمرّ عبر
  /// `clearIf`/`clearActiveRoom` عند الخروج الفعلي من الغرفة.
  static const autoDisposeGrace = Duration(hours: 4);

  @override
  Room? build() {
    final activeRoomId = ref.watch(activeRoomIdProvider);
    if (activeRoomId == null) {
      _cleanupTrackedRoom();
      return null;
    }

    if (_trackedRoomId != activeRoomId) {
      _resetTracking(activeRoomId);
      _startPresenceHeartbeat(activeRoomId);
    }

    final roomAsync = ref.watch(roomDetailsProvider(activeRoomId));
    final room = roomAsync.asData?.value;

    if (roomAsync.hasValue && room == null && _trackedRoomId != null) {
      final trackedRoomId = _trackedRoomId!;
      if (ref.read(activeRoomIdProvider.notifier).isVoluntaryLeave(trackedRoomId)) {
        Future.microtask(() {
          if (ref.mounted) {
            ref.read(activeRoomIdProvider.notifier).clearIf(trackedRoomId);
          }
        });
        return null;
      }
      _handleDeletedRoom();
      return null;
    }

    if (room != null) {
      final user = ref.watch(authControllerProvider).user;
      final currentUserId = user?.id ?? '';
      _processRoomUpdates(room, currentUserId);

      // الدقّ يُسمع للغرفة كلها، لكن الأسماء والزرّ للمالك وحده. والفصل داخل
      // [_trackJoinRequests] لا هنا: الصوت يجب أن يصل الجميع، فحجب القائمة
      // كلها عن غير المالك كان سيُسكته أيضاً.
      final requests =
          ref.watch(roomJoinRequestsProvider(activeRoomId)).asData?.value;
      if (requests != null) {
        _trackJoinRequests(requests, currentUserId);
      }
    }

    return room;
  }

  void _resetTracking(String roomId) {
    _trackedRoomId = roomId;
    _knownMemberNames = null;
    _knownVoiceConnectionStatuses = null;
    _knownRoomConnectionStatuses = null;
    _knownModerationEventId = null;
    _knownJoinRequestIds = null;
    _hasTrackedModerationEvent = false;
    _lastAppliedOwnerVoiceMute = null;
    _knownOwnerVoiceMute = null;
    _knownOwnerTextBlocked = null;
    _previousPhoneAudioSharerId = null;
  }

  void _cleanupTrackedRoom() {
    _presenceHeartbeatTimer?.cancel();
    _presenceHeartbeatTimer = null;
    _trackedRoomId = null;
    _knownMemberNames = null;
    _knownVoiceConnectionStatuses = null;
    _knownRoomConnectionStatuses = null;
    _knownModerationEventId = null;
    _knownJoinRequestIds = null;
    _hasTrackedModerationEvent = false;
    _lastAppliedOwnerVoiceMute = null;
    _knownOwnerVoiceMute = null;
    _knownOwnerTextBlocked = null;
  }

  void _startPresenceHeartbeat(String roomId) {
    _presenceHeartbeatTimer?.cancel();
    // النبضة كل 30 ثانية مقابل مهلة فقدان 95 ثانية على الخادم — الهامش > 3 نبضات.
    // والتساوي محروس في `test/connection_timing_contract_test.dart`.
    //
    // **هذا الموضع هو المُرسِل الوحيد لنبضة الغرفة.**
    _presenceHeartbeatTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      if (!ref.mounted) {
        timer.cancel();
        return;
      }
      final currentActiveId = ref.read(activeRoomIdProvider);
      if (currentActiveId == null || currentActiveId != roomId) return;
      if (!_shouldSendRoomHeartbeatNow()) return;
      final voice = ref.read(voiceRoomControllerProvider);
      final voiceActive =
          voice.status == VoiceConnectionStatus.connected &&
          voice.roomId == roomId;
      unawaited(
        RoomPresenceClient()
            .heartbeat(roomId: roomId, restoreVoice: voiceActive)
            .catchError((_) {}),
      );
    });
  }

  /// هل يجوز إرسال نبضة الغرفة في هذه اللحظة؟
  ///
  /// **القاعدة: الإخفاء يوقف النبضة إلا إن سمح المستخدم بالعمل في الخلفية.**
  /// وهي القاعدة نفسها المكتوبة في `room_detail_screen.didChangeAppLifecycleState`
  /// — وكانت هناك وحدها، فكانت تُطبَّق على مؤقّت الشاشة ولا تُطبَّق على مؤقّت
  /// المتحكّم الذي يستمرّ بعد إغلاق الشاشة. والنتيجة أن عضواً أغلق التطبيق
  /// بقي «حاضراً» في الغرفة إلى ما لا نهاية: لا مهلة فقدان تُحسب له لأن
  /// نبضته لا تنقطع.
  ///
  /// **والقراءة عند كل نبضة لا عند تغيّر دورة الحياة:** الإعداد قابل للتغيير
  /// من شاشة الإعدادات في أي وقت، وربطه بمستمع دورة حياة يعني أنه لا يُقرأ
  /// إلا عند العودة — أي بعد أن يكون قد فات أوانه.
  bool _shouldSendRoomHeartbeatNow() {
    if (ref.read(settingsControllerProvider).allowBackgroundWork) return true;
    return _isApplicationInForeground();
  }

  /// هل التطبيق في المقدمة الآن؟
  ///
  /// **و`try` هنا ليست تهرّباً من خطأ:** في اختبارات الوحدة النقية لا يكون
  /// `WidgetsBinding` مهيّأً أصلاً، وطلب `instance` يرمي. والسلوك الصحيح في
  /// تلك الحالة هو «في المقدمة» — لأن غياب ربط الواجهات يعني غياب إخفاء.
  /// ولو أعدنا `false` لصار كل اختبار يبني هذا المزوّد يرى نبضةً لا تُرسَل،
  /// فيبدو العطل في الاختبار لا في الشرط.
  bool _isApplicationInForeground() {
    try {
      final state = WidgetsBinding.instance.lifecycleState;
      if (state == null) return true;
      return state != AppLifecycleState.paused &&
          state != AppLifecycleState.detached &&
          state != AppLifecycleState.hidden;
    } catch (_) {
      return true;
    }
  }

  AppStrings _getStrings() {
    final settings = ref.read(settingsControllerProvider);
    final languageCode = switch (settings.language) {
      AppLanguage.arabic => 'ar',
      AppLanguage.english => 'en',
      AppLanguage.french => 'fr',
      AppLanguage.spanish => 'es',
    };
    return AppStrings.forLanguageCode(languageCode);
  }

  Future<void> _playThenAnnounce(
    AppSound sound,
    String announcement, {
    bool announce = true,
  }) async {
    await ref.read(audioFeedbackProvider).play(sound);
    if (!announce) return;
    Accessibility.announceGlobal(announcement);
  }

  Future<void> _playEntryThenAnnounce(
    bool isPrivateOrKnock,
    String announcement,
  ) async {
    await ref
        .read(audioFeedbackProvider)
        .playRoomEntrySequence(isPrivateOrKnock: isPrivateOrKnock);
    Accessibility.announceGlobal(announcement);
  }

  void _processRoomUpdates(Room room, String currentUserId) {
    _trackModerationEvent(room, currentUserId);
    _trackMembershipChanges(room, currentUserId);
    _trackVoiceConnectionChanges(room, currentUserId);
    _trackRoomPresenceChanges(room, currentUserId);
    _synchronizeOwnerMicrophoneMute(room, currentUserId);
    _synchronizeSoloVoicePolicy(room, currentUserId);
    _synchronizeOwnerTextBlock(room, currentUserId);
    _trackPhoneAudioSharing(room, currentUserId);
  }

  void _synchronizeSoloVoicePolicy(Room room, String currentUserId) {
    if (currentUserId.isEmpty) return;
    if (canUseRoomVoiceChannel(room, userId: currentUserId)) return;
    final voice = ref.read(voiceRoomControllerProvider);
    final activeInRoom =
        voice.roomId == room.id &&
        (voice.status == VoiceConnectionStatus.connected ||
            voice.status == VoiceConnectionStatus.connecting);
    if (!activeInRoom) return;
    final voiceController = ref.read(voiceRoomControllerProvider.notifier);
    if (voiceController.isDisconnectingFor(room.id)) return;
    final wasConnected = voice.status == VoiceConnectionStatus.connected;
    unawaited(voiceController.disconnect(expectedRoomId: room.id));
    if (!wasConnected) return;
    try {
      unawaited(
        ref
            .read(roomsRepositoryProvider)
            .setMemberVoiceConnectionStatus(
              roomId: room.id,
              memberId: currentUserId,
              status: RoomVoiceConnectionStatus.disconnected,
            )
            .catchError((_) {}),
      );
    } catch (_) {}
    unawaited(
      _playThenAnnounce(
        AppSound.microphoneClosed,
        _getStrings().text('أصبحت وحدك في الغرفة، تم إيقاف القناة الصوتية.'),
      ),
    );
  }

  void _synchronizeOwnerMicrophoneMute(Room room, String currentUserId) {
    if (currentUserId.isEmpty) return;
    final isOwner = room.isOwner(currentUserId);
    final currentMembership = room.members
        .where((m) => m.userId == currentUserId)
        .firstOrNull;
    if (currentMembership == null) return;
    final mutedByOwner = !isOwner &&
        (room.muteAllMembers || currentMembership.isVoiceMutedByOwner);
    if (_knownOwnerVoiceMute == null) {
      _knownOwnerVoiceMute = mutedByOwner;
    } else if (_knownOwnerVoiceMute != mutedByOwner) {
      _knownOwnerVoiceMute = mutedByOwner;
      unawaited(
        _playThenAnnounce(
          AppSound.moderationChanged,
          mutedByOwner
              ? _getStrings().text('قام مالك الغرفة بكتم ميكروفونك.')
              : _getStrings().text(
                  'ألغى مالك الغرفة كتم ميكروفونك. اضغط فتح الميكروفون عندما تكون مستعداً.',
                ),
        ),
      );
    }
    final voice = ref.read(voiceRoomControllerProvider);
    if (voice.status == VoiceConnectionStatus.connected && voice.roomId == room.id) {
      if (_lastAppliedOwnerVoiceMute == null) {
        _lastAppliedOwnerVoiceMute = mutedByOwner;
        if (mutedByOwner) {
          unawaited(
            ref
                .read(voiceRoomControllerProvider.notifier)
                .applyOwnerMicrophoneModeration(true),
          );
        }
        return;
      }
      if (_lastAppliedOwnerVoiceMute != mutedByOwner) {
        _lastAppliedOwnerVoiceMute = mutedByOwner;
        unawaited(
          ref
              .read(voiceRoomControllerProvider.notifier)
              .applyOwnerMicrophoneModeration(mutedByOwner),
        );
      }
    }
  }

  void _synchronizeOwnerTextBlock(Room room, String currentUserId) {
    if (currentUserId.isEmpty) return;
    final isOwner = room.isOwner(currentUserId);
    final currentMembership = room.members
        .where((m) => m.userId == currentUserId)
        .firstOrNull;
    if (currentMembership == null) return;
    final textBlockedByOwner =
        !isOwner && (room.blockAllText || currentMembership.isTextBlocked);
    if (_knownOwnerTextBlocked == null) {
      _knownOwnerTextBlocked = textBlockedByOwner;
      return;
    }
    if (_knownOwnerTextBlocked != textBlockedByOwner) {
      _knownOwnerTextBlocked = textBlockedByOwner;
      unawaited(
        _playThenAnnounce(
          AppSound.moderationChanged,
          textBlockedByOwner
              ? _getStrings().text('قام مالك الغرفة بمنعك من الكتابة في الدردشة.')
              : _getStrings().text('سمح مالك الغرفة لك بالكتابة في الدردشة.'),
        ),
      );
    }
  }

  void _trackMembershipChanges(Room room, String currentUserId) {
    final currentMemberNames = {
      for (final member in room.members) member.userId: member.displayName,
    };
    final previousMemberNames = _knownMemberNames;
    _knownMemberNames = currentMemberNames;

    if (previousMemberNames == null) {
      return;
    }

    final currentIds = currentMemberNames.keys.toSet();
    final previousIds = previousMemberNames.keys.toSet();

    final remoteJoinedMembers = room.members
        .where(
          (member) =>
              member.userId != currentUserId &&
              !previousIds.contains(member.userId),
        )
        .toList();

    final currentUserWasRemoved =
        previousIds.contains(currentUserId) &&
        !currentIds.contains(currentUserId);

    final moderationEvent = room.lastModerationEvent;
    final isCurrentUserModerationRemoval =
        moderationEvent?.memberId == currentUserId &&
        (moderationEvent?.type == RoomModerationEventType.memberKicked ||
            moderationEvent?.type == RoomModerationEventType.memberBanned ||
            // الطرد لفقد الاتصال يُعلَن من مسار حدث الإشراف بالنصّ الكامل،
            // فإعلان «تم طردك من الغرفة» هنا يكرّره مرتين في أذن المستخدم.
            moderationEvent?.type ==
                RoomModerationEventType.memberRemovedConnectionLost);

    final remoteLeftNames = previousMemberNames.entries
        .where(
          (entry) =>
              entry.key != currentUserId &&
              !currentIds.contains(entry.key) &&
              entry.key != moderationEvent?.memberId,
        )
        .map((entry) => entry.value)
        .toList();

    final strings = _getStrings();

    final isVoluntaryLeave =
        ref.read(activeRoomIdProvider.notifier).isVoluntaryLeave(room.id);

    if (currentUserWasRemoved) {
      if (!isCurrentUserModerationRemoval && !isVoluntaryLeave) {
        unawaited(
          _playThenAnnounce(
            AppSound.roomMemberKicked,
            strings.text('تم طردك من الغرفة.'),
          ),
        );
      }
      unawaited(ref.read(voiceRoomControllerProvider.notifier).disconnect());
      Future.microtask(() {
        ref.read(activeRoomIdProvider.notifier).clearIf(room.id);
      });
    } else if (remoteJoinedMembers.isNotEmpty) {
      wakeOnlineDirectoryPolling();
      final joinedNames = remoteJoinedMembers
          .map((member) => member.displayName)
          .join('، ');
      final isPrivateOrKnock =
          room.privacy != RoomPrivacy.public || room.requiresKnock;
      unawaited(
        _playEntryThenAnnounce(
          isPrivateOrKnock,
          room.privacy == RoomPrivacy.public
              ? strings
                  .text('انضم {names} إلى الغرفة.', {'names': joinedNames})
              : strings.text(
                  'فتح مالك الغرفة الباب. دخل {names} إلى الغرفة.',
                  {'names': joinedNames},
                ),
        ),
      );
    } else if (remoteLeftNames.isNotEmpty) {
      unawaited(
        _playThenAnnounce(
          AppSound.roomMemberLeft,
          strings.text(
            'غادر {names} الغرفة.',
            {'names': remoteLeftNames.join('، ')},
          ),
        ),
      );
    }
  }

  void _trackModerationEvent(Room room, String currentUserId) {
    final event = room.lastModerationEvent;
    if (!_hasTrackedModerationEvent) {
      _hasTrackedModerationEvent = true;
      _knownModerationEventId = event?.id;
      return;
    }
    if (event == null ||
        event.id.isEmpty ||
        event.id == _knownModerationEventId) {
      return;
    }
    _knownModerationEventId = event.id;
    _announceModerationEvent(event, currentUserId);
  }

  void _announceModerationEvent(
    RoomModerationEvent event,
    String currentUserId,
  ) {
    final strings = _getStrings();
    final sound = switch (event.type) {
      RoomModerationEventType.memberKicked => AppSound.roomMemberKicked,
      RoomModerationEventType.memberBanned => AppSound.roomMemberBanned,
      RoomModerationEventType.ownershipTransferred =>
        AppSound.roomOwnerAssigned,
      RoomModerationEventType.gameManagerGranted =>
        AppSound.gameManagerAssigned,
      RoomModerationEventType.gameManagerRevoked =>
        AppSound.moderationChanged,
      RoomModerationEventType.spectatorEnabled => AppSound.spectatorModeEnabled,
      RoomModerationEventType.spectatorDisabled => AppSound.moderationChanged,
      RoomModerationEventType.privacyMadePrivate => AppSound.roomMadePrivate,
      RoomModerationEventType.privacyMadePublic => AppSound.roomMadePublic,
      RoomModerationEventType.privacyMadePassword => AppSound.roomMadePrivate,
      RoomModerationEventType.ownerModerationChanged =>
        AppSound.moderationChanged,
      // دقّ الباب يُعلَن عبر مسار [roomJoinRequestsProvider] لا عبر حدث إشراف،
      // فالصوت هنا احتياطيّ لمن قرأ الحدث قبل أن يلتقط الطلب.
      RoomModerationEventType.joinRequestKnocked => AppSound.doorKnock,
      RoomModerationEventType.joinRequestWithdrawn => AppSound.roomMemberLeft,
      // الطرد لفقد الاتصال يبقى «طرداً» في الصوت أيضاً: نفس نغمة الطرد التي
      // يسمعها الحاضرون عند طرد المالك، فلا يحتاج المستخدم تعلّماً جديداً.
      RoomModerationEventType.memberRemovedConnectionLost =>
        AppSound.roomMemberKicked,
    };

    final announcement = switch (event.type) {
      RoomModerationEventType.memberKicked =>
        event.memberId == currentUserId
            ? strings.text('تم طردك من الغرفة.')
            : strings.text(
                'تم طرد {name} من الغرفة.',
                {'name': event.memberDisplayName},
              ),
      RoomModerationEventType.memberBanned =>
        event.memberId == currentUserId
            ? strings.text('تم حظرك من الغرفة.')
            : strings.text(
                'تم حظر {name} من الغرفة.',
                {'name': event.memberDisplayName},
              ),
      RoomModerationEventType.ownershipTransferred =>
        event.memberId == currentUserId
            ? strings.text('انتقلت ملكية الغرفة إليك.')
            : strings.text('انتقلت ملكية الغرفة إلى {name}.', {
                'name': event.memberDisplayName,
              }),
      RoomModerationEventType.gameManagerGranted =>
        event.memberId == currentUserId
            ? strings.text('تم منحك صلاحية إدارة المباريات.')
            : strings.text('تم منح {name} صلاحية إدارة المباريات.', {
                'name': event.memberDisplayName,
              }),
      RoomModerationEventType.gameManagerRevoked =>
        event.memberId == currentUserId
            ? strings.text('تم سحب صلاحية إدارة المباريات منك.')
            : strings.text('تم سحب صلاحية إدارة المباريات من {name}.', {
                'name': event.memberDisplayName,
              }),
      RoomModerationEventType.spectatorEnabled => strings.text(
        'تم تفعيل وضع المتفرج لـ {name}.',
        {'name': event.memberDisplayName},
      ),
      RoomModerationEventType.spectatorDisabled => strings.text(
        'ألغى مالك الغرفة وضع المتفرج لـ {name}.',
        {'name': event.memberDisplayName},
      ),
      // تغيير الخصوصية يخصّ كل من في الغرفة: من كان بالداخل يجب أن يعرف أن
      // الباب سيُغلق أو يُفتح، لا أن يكتشف ذلك لاحقاً عند محاولة الانضمام.
      RoomModerationEventType.privacyMadePrivate =>
        strings.text('أصبحت الغرفة خاصة بالاستئذان.'),
      RoomModerationEventType.privacyMadePublic =>
        strings.text('أصبحت الغرفة عامة.'),
      RoomModerationEventType.privacyMadePassword =>
        strings.text('أصبحت الغرفة خاصة بكلمة مرور.'),
      RoomModerationEventType.ownerModerationChanged => strings.text(
        'قام مالك الغرفة بإجراء إشراف على الغرفة.',
      ),
      // اسم الداقّ يأتي في `details['name']` لأن الحدث قد يُقرأ من عضو لم
      // تصل إليه قائمة الطلبات بعد (سباق لحظيّ بين الوثيقتين).
      RoomModerationEventType.joinRequestKnocked => strings.text(
        '{name} يدق الباب.',
        {
          'name': event.details['name']?.trim().isNotEmpty == true
              ? event.details['name']!
              : event.memberDisplayName,
        },
      ),
      RoomModerationEventType.joinRequestWithdrawn =>
        strings.text('غادر الداقّ الباب.'),
      // **السبب لا الاختفاء.** العضو يُحذف من الوثيقة، فلو اكتفينا بغيابه من
      // القائمة لسُمع «غادر فلان الغرفة» — وهذا كذب: هو لم يغادر، بل فُقد
      // اتصاله. والفرق جوهري لمن ينتظر عودته.
      RoomModerationEventType.memberRemovedConnectionLost =>
        _connectionLossRemovalAnnouncement(event, currentUserId, strings),
    };

    // **الأخبار الخاصّة بالباب تُنطَق للمالك وحده** — وهي حدثا الدقّ والتراجع
    // فقط. أما بقية أحداث الإشراف فتخصّ الغرفة كلها (طرد، حظر، نقل ملكية،
    // تغيير خصوصية) فتبقى للجميع بلا تغيير.
    //
    // **والصوت يُشغَّل قبل النطق لا بالتوازي معه** حتى لا يقطع قارئ الشاشة
    // نغمة الطرد أو الحظر أو نقل الملكية. ومن في الغرفة يسمع الطرق
    // (حدثٌ صوتي) ولو لم يُنادَ إليه باسم داقٍّ لا يملك فتحاً له.
    final isDoorNews =
        event.type == RoomModerationEventType.joinRequestKnocked ||
        event.type == RoomModerationEventType.joinRequestWithdrawn;
    unawaited(
      _announceModerationAfterSound(
        sound: sound,
        announcement: announcement,
        isDoorNews: isDoorNews,
        currentUserId: currentUserId,
      ),
    );
  }

  Future<void> _announceModerationAfterSound({
    required AppSound sound,
    required String announcement,
    required bool isDoorNews,
    required String currentUserId,
  }) async {
    await ref.read(audioFeedbackProvider).play(sound);
    if (isDoorNews && !_isCurrentUserOwner(currentUserId)) return;
    Accessibility.announceGlobal(announcement);
  }

  /// هل المستخدم الحالي مالك الغرفة النشطة؟
  ///
  /// **يقرأ لا يستمع:** الدالة تُنادى من داخل معالج حدث وقع للتوّ، والقراءة
  /// اللحظية هي المطلوبة — أما `watch` هنا فيُنتج إعادة بناء على كل تغيّر في
  /// الغرفة، وهذا موضع لا يُبنى فيه شيء.
  bool _isCurrentUserOwner(String currentUserId) {
    final roomId = ref.read(activeRoomIdProvider);
    if (roomId == null || roomId.isEmpty) return false;
    final room = ref.read(roomDetailsProvider(roomId)).asData?.value;
    return room?.isOwner(currentUserId) ?? false;
  }

  /// نصّ الطرد لفقد الاتصال بلغة **السامع** (`_getStrings()`)، بأربع صيغ:
  /// للطرد بلا خلف، وللطرد مع انتقال ملكية، وللطرد الذاتي في الحالتين.
  ///
  /// **لماذا في الجملة الواحدة؟** `lastModerationEvent` موضع واحد، فلا يمكن
  /// بثّ حدثَي «طُرد سعد» و«انتقلت الملكية لمحمد» معاً. الخلف يصل داخل
  /// `details` من الخادم، فنقول الانتقال في الجملة نفسها بدل أن نطمس أحد
  /// الخبرين — وطمسُ انتقال الملكية يعني أن المالك الجديد لا يعرف أنه مالك.
  String _connectionLossRemovalAnnouncement(
    RoomModerationEvent event,
    String currentUserId,
    AppStrings strings,
  ) {
    final successorName = event.details['successorName']?.trim() ?? '';
    final isSelf = event.memberId == currentUserId;
    if (successorName.isEmpty) {
      return isSelf
          ? strings.text('تم طردك من الغرفة بسبب فقدان الاتصال.')
          : strings.text(
              'تم طرد {name} من الغرفة بسبب فقدان الاتصال.',
              {'name': event.memberDisplayName},
            );
    }
    if (isSelf) {
      return event.details['successorId']?.trim() == currentUserId
          ? strings.text(
              'تم طردك من الغرفة بسبب فقدان الاتصال، وانتقلت ملكية الغرفة إليك.',
            )
          : strings.text('تم طردك من الغرفة بسبب فقدان الاتصال.');
    }
    return strings.text(
      'تم طرد {name} من الغرفة بسبب فقدان الاتصال، وانتقلت ملكية الغرفة إلى {successor}.',
      {'name': event.memberDisplayName, 'successor': successorName},
    );
  }

  void _trackVoiceConnectionChanges(Room room, String currentUserId) {
    final currentStatuses = {
      for (final member in room.members)
        member.userId: member.voiceConnectionStatus,
    };
    final previousStatuses = _knownVoiceConnectionStatuses;
    _knownVoiceConnectionStatuses = currentStatuses;

    if (previousStatuses == null) {
      return;
    }

    final strings = _getStrings();
    for (final member in room.members) {
      if (member.userId == currentUserId) {
        continue;
      }
      final previous =
          previousStatuses[member.userId] ??
          RoomVoiceConnectionStatus.disconnected;
      final current = member.voiceConnectionStatus;
      if (previous == current) {
        continue;
      }
      if (current == RoomVoiceConnectionStatus.connected) {
        // **النغمة لانضمام حقيقي وحده — لا لعودة من انقطاع.**
        //
        // كانت تُشغَّل `AppSound.connectionRestored` لمن عاد بعد فقدان، وهي
        // **النغمة نفسها** التي تعني «فقدت اتصالي أنا». فمن سمعها ظنّ أن اتصاله
        // هو الذي عاد. والقاعدة الآن: **نغمة الاتصال تعني اتصالي أنا وحده**،
        // وما يخصّ غيري يُقال بالكلام لأن المعلومة المهمّة فيه **من** لا **ماذا**.
        if (previous != RoomVoiceConnectionStatus.connectionLost) {
          unawaited(
            _playThenAnnounce(
              AppSound.roomMemberJoined,
              strings.text(
                '{name} انضم إلى الدردشة الصوتية.',
                {'name': member.displayName},
              ),
            ),
          );
        } else {
          Accessibility.announceGlobal(
            strings.text(
              '{name} استعاد الاتصال بالدردشة الصوتية.',
              {'name': member.displayName},
            ),
          );
        }
      } else if (current == RoomVoiceConnectionStatus.connectionLost) {
        // **بلا نغمة، وهذا هو المقصود.** النغمة الواحدة التي تعني «فقد الاتصال»
        // صارت حصريّة لفقدان اتصالي أنا؛ وفقدان غيري يُنطق باسمه.
        Accessibility.announceGlobal(
          strings.text('{name} فقد الاتصال بالدردشة الصوتية.', {
            'name': member.displayName,
          }),
        );
      } else {
        unawaited(
          _playThenAnnounce(
            AppSound.roomMemberLeft,
            strings.text('{name} خرج من الدردشة الصوتية.', {
              'name': member.displayName,
            }),
          ),
        );
      }
    }
  }

  void _trackRoomPresenceChanges(Room room, String currentUserId) {
    final currentStatuses = {
      for (final member in room.members)
        member.userId: member.roomConnectionStatus,
    };
    final previousStatuses = _knownRoomConnectionStatuses;
    _knownRoomConnectionStatuses = currentStatuses;

    if (previousStatuses == null) return;

    final strings = _getStrings();
    for (final member in room.members) {
      // **⛔ وحالتي أنا لم تكن تُعلَن — وهذه ثغرة (ع١٧).**
      //
      // كان السطر التالي `continue` **بلا مقابل**: يُعلن انقطاع **الآخرين**
      // ولا يُعلن انقطاعي أنا. فمن انقطع عنه الاتصال — وهو أهمّ من يُخبَر —
      // لا يسمع كلمة. وكان هذا مخفياً لأن **اللعبة** كانت تُعلنه بدلاً منه:
      // `game_panel.dart` كان يكتب «فُقد الاتصال باللعبة…». ولمّا نُقل الإخبار
      // عن الاتصال إلى المنصّة (بلاغ اللاعب: «الاتصال شأن GamePlanet») ظهرت
      // الثغرة كما هي: **موضعان يتّكل أحدهما على الآخر، فيبدو كلٌّ منهما
      // سليماً حتى يُرفع أحدهما.**
      //
      // **والفرق في الصياغة مقصود:** الآخر يُسمّى باسمه («فقد الاتصال»)،
      // وأنا لا أسمّي نفسي — فالنصّ بلا اسم يعني صاحبه، وهو نفس التمييز
      // المكتوب في عقد «فقد أنا الاتصال» في هذا الملفّ.
      if (member.userId == currentUserId) {
        final mine =
            previousStatuses[currentUserId] ?? RoomConnectionStatus.connected;
        final now = member.roomConnectionStatus;
        if (mine == now) continue;
        // **وهنا تُشغَّل النغمة — وهذا هو الإصلاح.**
        //
        // كانت المنصّة **تُسكِت نغمة فقداني أنا** وتكتفي بالكلام، بتعليل أنّ
        // اللعبة ستُشغّلها (`game_panel`). والتعليل صحيح في اللعبة **وحدها**:
        // فمن كان في غرفة دردشة بلا لعبة — وهي الحالة الأكثر شيوعاً — لم يسمع
        // نغمة فقدان اتصاله إطلاقاً، بل كلاماً قد يُقطع. موضعان يتّكل أحدهما
        // على الآخر فيبدو كلٌّ منهما سليماً حتى يُرفع أحدهما.
        //
        // **والنغمة الآن حصريّة لهذا الموضع:** فقدان غيري يُنطق بلا نغمة،
        // وطبقات اللعبة لم تعد تُشغّل نغمة الاتصال. فلا ازدواج ولا التباس.
        if (now == RoomConnectionStatus.connectionLost) {
          unawaited(
            _playThenAnnounce(
              AppSound.connectionLost,
              strings.text('فقدت الاتصال بالغرفة، تجري محاولة إعادة الاتصال.'),
            ),
          );
        } else if (mine == RoomConnectionStatus.connectionLost) {
          unawaited(
            _playThenAnnounce(
              AppSound.connectionRestored,
              strings.text('استعدت الاتصال بالغرفة.'),
            ),
          );
        }
        continue;
      }
      final previous =
          previousStatuses[member.userId] ?? RoomConnectionStatus.connected;
      final current = member.roomConnectionStatus;
      if (previous == current) continue;
      if (current == RoomConnectionStatus.connectionLost) {
        // **بلا نغمة: النغمة صارت تعني اتصالي أنا وحده.** والمعلومة التي
        // يحتاجها السامع هنا **اسم من انقطع**، والكلام يحملها والنغمة لا.
        Accessibility.announceGlobal(
          strings.text(
            '{name} فقد الاتصال بالغرفة.',
            {'name': member.displayName},
          ),
        );
      } else {
        Accessibility.announceGlobal(
          strings.text(
            '{name} استعاد الاتصال بالغرفة.',
            {'name': member.displayName},
          ),
        );
      }
    }
  }

  /// يكتشف من دقّ الباب حديثاً ومن تراجع.
  ///
  /// **والفصل بين الصوت والكلام هو جوهر هذه الدالة:**
  ///
  /// * **صوت الطرق يُسمع لكل من في الغرفة.** الغرفة مكان صوتي، ومن فيها يستحقّ
  ///   أن يعرف أن حركة تحدث على الباب — والصوت هو الوسيلة الوحيدة التي لا
  ///   تحتاج فعلاً ولا إذناً.
  /// * **والكلام بالاسم للمالك وحده.** «فلان يدق الباب» دعوة ضمنية إلى فعل
  ///   (افتح)، ومن لا يملك الفتح يُربك أن يُنادى إليه: يبحث عن الزر فلا يجده،
  ///   أو يضغطه فلا يستجيب. أما صاحب الباب فيحتاج الاسم ليعرف **من** ينتظر
  ///   قبل أن يفتح، بخلاف «هناك شخص يدق» التي تُجبره على فتح قائمة.
  ///
  /// الإعلان يمرّ بـ[_getStrings] أي بلغة هاتف **السامع**، لا لغة الداقّ.
  void _trackJoinRequests(List<RoomJoinRequest> requests, String currentUserId) {
    final currentIds = requests.map((request) => request.userId).toSet();
    final previousIds = _knownJoinRequestIds;
    _knownJoinRequestIds = currentIds;

    if (previousIds == null) {
      // أول قراءة بعد الانضمام: لا نُعلن دقّات سبقت وجودنا في الغرفة.
      return;
    }

    // **الطلب يخصّ المالك وحده.** والفحص هنا لا في الواجهة، لأن الصوت نفسه
    // يجب أن يبقى للجميع — فلا يصلح حجب القائمة كلها عند المصدر.
    final isOwner = _isCurrentUserOwner(currentUserId);

    final knocked =
        requests.where((request) => !previousIds.contains(request.userId)).toList();
    if (knocked.isNotEmpty) {
      unawaited(_announceIncomingKnock(knocked, announceNames: isOwner));
    }
    // **لا إعلان تراجعٍ من اختفاء الطلب هنا (إصلاح v7).** كان الاختفاء يُعلَن
    // «غادر الداقّ الباب.» ثم يُعلنه حدث `joinRequestWithdrawn` ثانيةً — إعلانان
    // للمالك عن سحبٍ واحد. **والأسوأ أنه كان كاذباً عند القبول:** فتح الباب
    // يحذف الطلب أيضاً، فيسمع المالك «غادر الداقّ» عن داخلٍ للتوّ. والمصدر
    // الوحيد للتراجع الآن هو حدث الإشراف، وهو لا يُكتب إلا عند السحب فعلاً
    // ([RoomsRepository.withdrawJoinRequest])، ولا توجد مهلات للطلبات في
    // الخادم فلا حالة تفلت منه.
  }

  /// الطرق على الباب: الصوت للجميع، والأسماء للمالك.
  ///
  /// **والشرح بعدد لا باسم:** لغير المالك لا معنى لذكر اسم الداقّ — لا يملك
  /// فتحاً ولا ردّاً، والاسم عنده معلومة عن شخص لا شأن له به. أما معرفة أن
  /// على الباب ضيفاً فتخصّ الغرفة كلها.
  Future<void> _announceIncomingKnock(
    List<RoomJoinRequest> knocked, {
    required bool announceNames,
  }) async {
    final strings = _getStrings();
    for (final request in knocked) {
      // طرق واحد لكل داقّ: الرسالة تسمّيه، فلا حاجة لقائمة أسماء مقتضبة.
      await ref.read(audioFeedbackProvider).play(AppSound.doorKnock);
      if (announceNames) {
        Accessibility.announceGlobal(
          strings.text('{name} يدق الباب.', {'name': request.displayName}),
        );
      }
    }
    if (!announceNames) return;
    if (knocked.length > 1) {
      Accessibility.announceGlobal(
        strings.text('هناك {count} أشخاص يدقون الباب.', {
          'count': knocked.length,
        }),
      );
    }
    Accessibility.announceGlobal(
      strings.text('اضغط زر هناك أحد يدق لمراجعة الطلب.'),
    );
  }

  void _trackPhoneAudioSharing(Room room, String currentUserId) {
    if (currentUserId.isEmpty) return;
    final strings = _getStrings();
    final isOwner = room.isOwner(currentUserId);

    // تتبع منح أو سحب الصلاحية لغير المالك
    if (!isOwner) {
      final currentSharerId = room.phoneAudioSharerId;
      if (currentSharerId == currentUserId &&
          _previousPhoneAudioSharerId != currentUserId) {
        unawaited(
          _playThenAnnounce(
            AppSound.inviteReceived,
            strings.text('تم منحك صلاحية مشاركة صوت الهاتف'),
          ),
        );
      } else if (_previousPhoneAudioSharerId == currentUserId &&
          currentSharerId != currentUserId) {
        Accessibility.announceGlobal(
          strings.text('تمت إزالة صلاحية مشاركة صوت الهاتف'),
        );
        final voiceController = ref.read(voiceRoomControllerProvider.notifier);
        if (voiceController.isPhoneAudioSharing) {
          unawaited(voiceController.togglePhoneAudioSharing(false));
        }
      }
    }

    _previousPhoneAudioSharerId = room.phoneAudioSharerId;
  }

  void _handleDeletedRoom() {
    final strings = _getStrings();
    Accessibility.announceGlobal(
      strings.text('أغلق مالك الغرفة هذه الغرفة.'),
    );
    unawaited(ref.read(voiceRoomControllerProvider.notifier).disconnect());
    Future.microtask(() {
      ref.read(activeRoomIdProvider.notifier).clearActiveRoom();
    });
  }
}
