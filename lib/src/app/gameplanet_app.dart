import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter/semantics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/accessibility/clean_material_localizations.dart';
import '../core/accessibility/modal_accessibility.dart';
import '../core/async/serial_operation_queue.dart';
import '../core/calls/call_notifications_service.dart';
import '../core/calls/private_call_controller.dart';
import '../core/calls/private_call_models.dart';
import '../core/l10n/app_strings.dart';
import '../core/firebase/firebase_runtime.dart';
import '../core/notifications/gameplanet_notification_service.dart';

import '../core/presence/application_presence_client.dart';
import '../core/presence/application_presence_controller.dart';
import '../core/network/app_status_client.dart';
import '../core/network/internal_asset_store.dart';
import '../core/network/internal_assets_client.dart';
import '../core/network/server_latency_monitor.dart';

import '../core/rooms/room_presence_client.dart';
import '../core/rooms/room_recovery_memory.dart';

import '../core/router/app_router.dart';
import '../features/home/application/presence_announcement_policy.dart';
import '../core/router/last_route_memory.dart';
import 'package:go_router/go_router.dart';
import '../core/theme/gameplanet_semantics.dart';
import '../core/theme/gameplanet_theme.dart';
import '../core/audio/ambient_sound_service.dart';
import '../core/audio/audio_feedback_service.dart';
import '../core/audio/system_audio_service.dart';
import '../core/device/screen_awake_service.dart';
import '../core/device/device_ban_check_service.dart';
import '../features/auth/application/session_controller.dart';
import '../features/calls/presentation/call_overlay.dart';
import '../features/rooms/data/room_invitation_repository.dart';
import '../features/rooms/application/active_room_controller.dart';
import '../features/rooms/application/voice_room_controller.dart';
import '../features/settings/application/settings_controller.dart';
import '../features/social/data/social_repository.dart';
import '../features/users/data/user_directory_client.dart';
import '../shared/models/app_session.dart';
import '../shared/models/app_settings.dart';
import '../shared/models/app_user.dart';
import '../shared/models/direct_message.dart';
import '../shared/models/friendship.dart';
import '../shared/models/room_invitation.dart';

class GamePlanetApp extends ConsumerStatefulWidget {
  const GamePlanetApp({super.key});

  @override
  ConsumerState<GamePlanetApp> createState() => _GamePlanetAppState();
}

class _GamePlanetAppState extends ConsumerState<GamePlanetApp>
    with WidgetsBindingObserver {
  String? _notificationUserId;

  Set<String>? _knownReceivedFriendRequestIds;
  Set<String>? _knownReceivedInvitationIds;
  Map<String, String> _acceptedFriendNames = const {};
  bool _hasAcceptedFriendsBaseline = false;
  Map<String, String>? _knownOnlineFriendNames;
  final SerialOperationQueue _socialAnnouncementQueue = SerialOperationQueue();
  StreamSubscription<RemoteMessage>? _openedNotificationSubscription;
  StreamSubscription<RemoteMessage>? _foregroundMessageSubscription;
  StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>? _maintenanceFirestoreSub;
  String? _lastHandledBroadcastAlertId;
  DateTime? _lastAlertShownAt;
  String? _lastAlertShownBody;
  /// عروض الانتقال التي أُعلن عنها في المقدمة — يمنع تكرار النافذة عند
  /// إعادة تسليم رسالة FCM نفسها.
  final Set<String> _announcedMoveOfferIds = <String>{};

  RemoteMessage? _pendingOpenedNotification;
  Timer? _applicationPresenceTimer;
  Timer? _presenceResumeRetryTimer;
  Timer? _applicationStatusTimer;
  Timer? _internalAssetsTimer;
  Timer? _internalAssetsRetryTimer;
  String? _promptedAssetsVersion;
  bool _internalAssetsDialogOpen = false;
  bool _internalAssetsCheckInFlight = false;
  bool _internalAssetsRetryScheduled = false;
  String? _applicationPresenceUserId;
  bool _pendingNotificationScheduled = false;
  AppLifecycleState _lastLifecycle = AppLifecycleState.resumed;

  /// وجهة الموجّه التي نستمع لها — مصدر إشعارات الانتقال الحقيقي.
  /// لا نحتفظ بآخر معرّف أُبلغ عنه (الجولة 12): الخادم يقارن بما نُشر فعالً،
  /// فالترشيح المحلي كان **يُسقِط نبضة الانضمام/الإنشاء** (عطل صامت).
  GoRouterDelegate? _routePresenceDelegate;

  bool _handlingSystemLock = false;

  // Manual listeners to avoid ref.listen inside build
  ProviderSubscription? _authSub;
  ProviderSubscription? _settingsSub;
  ProviderSubscription? _conversationsSub;
  ProviderSubscription? _friendshipsSub;
  ProviderSubscription? _onlineDirSub;
  ProviderSubscription? _invitationsSub;
  ProviderSubscription? _routerSub;
  ProviderSubscription? _firebaseRuntimeSub;
  ProviderSubscription<ServerLatencyState>? _serverLatencySub;
  StreamSubscription<int>? _systemAudioSub;
  StreamSubscription<PendingCallAction>? _callNotificationActionSub;
  PendingCallAction? _deferredCallAction;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    FlutterForegroundTask.addTaskDataCallback(_onForegroundTaskData);
    unawaited(ScreenAwakeService.enableForApplication());
    _setupFirebaseListeners();
    _setupAuthListener();
    _setupSettingsListener();
    _setupLatencyListener();
    _setupSystemAudioHardwareSync();
    _setupCallNotificationActions();
    ref.read(ambientSoundServiceProvider);
    _startPeriodicTimers();
    _setupRoutePresenceListener();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_checkInternalAssets());
    });
  }

  /// يُرسل نبضة حضور **فور** تغيّر المسار، لا عند انتهاء دورة النبض (30 ثانية).
  ///
  /// السبب: النبضة الدورية وحدها تُبقي شاشة الأصدقاء تعرض غرفة قديمة حتى نصف
  /// دقيقة كاملة بعد أن يخرج اللاعب منها — وهي بالضبط الشكوى («أجده في حجر
  /// ورقة مقص وهو في الرئيسية»). الإرسال الفوري يجعل الانتقال يظهر في الحال.
  ///
  /// نستمع إلى إشعارات موجّه GoRouter نفسه (`routerDelegate`) لا إلى مزوّد
  /// وهمي، فنبضة الانتقال تصل دائماً.
  ///
  /// **الجولة 12: لا ترشيح بالمساواة.** كان `_onRouteChanged` يتجاهل الحدث إن
  /// كان معرّف الغرفة مساوياً لآخر ما أُبلغ عنه. فحين **يُنشئ** اللاعب غرفة أو
  /// **ينضم** إليها، تُعمَّر الحالة إلى `roomId` قبل أن يصل إشعار الموجّه،
  /// فيُخزَّن `_lastReportedRoomId` بالقيمة الجديدة، ثم يُرفض الإشعار بوصفه
  /// „معرّفاً لم يتغيّر“ — **فلا تُرسَل أي نبضة**، ويبقى الأصدقاء يرون „في
  /// الرئيسية“ حتى دورة النبضة التالية (30 ثانية). الشكوى بالضبط: «لا تتغيّر
  /// الحالة … يجب أن تتغيّر في جزء من الثانية».
  ///
  /// فالحل: نبضة عند كل إشعار، والخادم وحده يحسم (يقارن بما نُشر فعالً ولا
  /// يكتب إن لم يتغيّر شيء). التكلفة صفر شبكياً في الحالات الثابتة.
  void _setupRoutePresenceListener() {
    void attach() {
      if (!mounted) return;
      if (_routePresenceDelegate == ref.read(appRouterProvider).routerDelegate) return;
      _routePresenceDelegate?.removeListener(_onRouteChanged);
      _routePresenceDelegate = ref.read(appRouterProvider).routerDelegate;
      _routePresenceDelegate!.addListener(_onRouteChanged);
    }

    // الموجّه يُبنى داخل `build`، فقد لا يكون جاهزاً في `initState`.
    WidgetsBinding.instance.addPostFrameCallback((_) => attach());
    _routerSub = ref.listenManual(appRouterProvider, (_, _) => attach());
  }

  void _onRouteChanged() {
    if (!mounted || _applicationPresenceUserId == null) return;
    final delegate = _routePresenceDelegate;
    if (delegate == null) return;
    // لا نقارن بآخر ما أُبلغ عنه: كل تغيّر مسار يستحق نبضة. الخادم يقارن
    // بما نُشر فعالً في Firestore ولا يكتب إن لم يتغيّر شيء — فالتكرار آمن
    // ومعرّف الغرفة نفسه لا يُنتج كتابة مكرّرة.
    unawaited(_sendApplicationHeartbeat());
  }

  void _setupFirebaseListeners() {
    void subscribeIfReady() {
      if (!mounted) return;
      final isReady = ref.read(firebaseRuntimeProvider).isReady;
      if (isReady) {
        if (_foregroundMessageSubscription == null) {
          unawaited(_initializeNotificationInteractions());
          _foregroundMessageSubscription = FirebaseMessaging.onMessage.listen(
            _handleForegroundMessage,
          );
        }
        if (_maintenanceFirestoreSub == null) {
          _setupMaintenanceListener();
        }
      }
    }

    subscribeIfReady();
    _firebaseRuntimeSub = ref.listenManual<FirebaseRuntime>(firebaseRuntimeProvider, (FirebaseRuntime? prev, FirebaseRuntime next) {
      if (prev?.isReady == false && next.isReady) {
        subscribeIfReady();
      }
    });
  }

  void _setupAuthListener() {
    _authSub = ref.listenManual<AppSession>(authControllerProvider, (AppSession? previous, AppSession next) {
      if (!mounted) return;
      if (previous?.user != null && next.user == null) {
        unawaited(LastRouteMemory().clear());
        unawaited(RoomRecoveryMemory().clear());
        _cleanupUserListeners();
        _applicationPresenceTimer?.cancel();
        _applicationPresenceTimer = null;
        _presenceResumeRetryTimer?.cancel();
        _presenceResumeRetryTimer = null;
        _applicationPresenceUserId = null;
        _notificationUserId = null;
        _hasAcceptedFriendsBaseline = false;
        unawaited(_leaveSession(
          banned: ref.read(authControllerProvider.notifier).lastSignOutWasBan ||
              (previous?.user?.isBanned ?? false),
        ));
      } else if (next.user != null) {
        final user = next.user!;
        if (_notificationUserId != user.id) {
          _notificationUserId = user.id;
          _knownReceivedFriendRequestIds = null;
          _knownReceivedInvitationIds = null;
          _acceptedFriendNames = const {};
          _hasAcceptedFriendsBaseline = false;
          _knownOnlineFriendNames = null;
          unawaited(_checkInternalAssets());
        }
        _startApplicationPresence(user.id);
        _setupUserStreams(user.id);
        _schedulePendingNotificationOpen(user);
        _restoreNotificationsIfEnabled(user.id);
        unawaited(_consumePendingCallNotificationAction());
      }
    });
  }

  /// يُنهي أثر الجلسة على الواجهة حين يختفي المستخدم: يقطع الصوت، ويغلق
  /// النوافذ، ويوجّه إلى الشاشة المناسبة.
  ///
  /// ── العطل الذي يُغلق: المايك يبقى مفتوحاً بعد الطرد ──────────────────
  ///
  /// `signOut` تُنهي جلسة Firebase وتُبليغ الخادم بقطع الحضور — **ولا تمسّ
  /// محرك Agora**. والمحرك يعيش في `voiceRoomControllerProvider`، وهو مزوّد
  /// مستقل: لا يعرف أن الجلسة انتهت، ولا أحد يخبره. فالمحظور يُطرد بصرياً إلى
  /// شاشة الدخول، **وصوته ما زال في القناة**: يسمع من في الغرفة ويتكلّم
  /// إليهم من شاشة الدخول. وهذا ليس عطلاً في العرض بل في الخصوصية، وهو
  /// أسوأ ما يمكن أن يحدث في تطبيق غرف صوتية.
  ///
  /// **و`_enforceSystemLock` كان يفعل هذا صراحةً** (انظر السطر الذي يقطع
  /// الصوت عند قفل الصيانة) — فالمسار معروف في المشروع، والناقص هو استدعاؤه
  /// في مسار الخروج/الحظر.
  ///
  /// **والقطع قبل التنقّل لا بعده:** لو انتقلنا أولاً لصارت الشاشة الجديدة
  /// تُبنى والمحرك ما زال في القناة، والفارق بين السطرين هو الفارق بين
  /// «انقطع» و«انقطع بعد لحظة سُمع فيها».
  ///
  /// **والتوجيه إلى `splash` عند الحظر لا إلى `auth`:** شاشة البداية هي التي
  /// تعرض قفل «جهازك محظور»، وهي الفحص الوحيد الذي يعرف أن هذا الجهاز محظور.
  /// وإرسال المحظور إلى `auth` يعني شاشة دخول عادية يدخل منها بحساب آخر على
  /// الجهاز نفسه — أي أن الحظر صار «طرداً» لا «منعاً».
  Future<void> _leaveSession({required bool banned}) async {
    // 1. قطع الصوت الحي والمكالمات الخاصة فوراً — لا ننتظرهما كي لا يعلّقا التنقّل.
    unawaited(
      ref
          .read(privateCallControllerProvider.notifier)
          .endCall()
          .catchError((Object _) {}),
    );
    unawaited(
      ref
          .read(voiceRoomControllerProvider.notifier)
          .disconnect()
          .catchError((Object _) {}),
    );
    if (!mounted) return;

    // 2. هل الجهاز نفسه محظور؟ يُسأل فقط إن لم يكن الحظر معروفاً من الجلسة.
    var blocked = banned;
    if (!blocked) {
      try {
        blocked = await ref.read(deviceBanCheckProvider).isDeviceBanned();
      } catch (_) {
        blocked = false;
      }
      if (!mounted) return;
    }

    // 3. إغلاق أي نافذة أو ورقة مفتوحة فوق الشاشة الحالية.
    rootNavigatorKey.currentState?.popUntil((route) => route.isFirst);

    // 4. التوجيه.
    try {
      ref.read(appRouterProvider).go(blocked ? AppRoutes.splash : AppRoutes.auth);
    } catch (_) {}
  }

  void _setupCallNotificationActions() {
    _callNotificationActionSub?.cancel();
    _callNotificationActionSub = CallNotificationsService.onAction.listen((
      action,
    ) {
      if (!mounted) return;
      _dispatchPendingCallAction(action);
    });
  }

  Future<void> _consumePendingCallNotificationAction() async {
    if (!mounted) return;
    final pending =
        _deferredCallAction ??
        await CallNotificationsService.consumePendingLaunchAction();
    if (!mounted || pending == null) return;
    _deferredCallAction = null;
    _dispatchPendingCallAction(pending);
  }

  void _dispatchPendingCallAction(PendingCallAction action) {
    if (ref.read(authControllerProvider).user == null) {
      _deferredCallAction = action;
      return;
    }
    _deferredCallAction = null;
    unawaited(
      ref
          .read(privateCallControllerProvider.notifier)
          .handleIncomingCallPush(
            callId: action.callId,
            callerId: action.callerId,
            callerDisplayName: action.callerDisplayName,
            autoAccept: action.actionType == 'accept',
            openReplyPicker: action.actionType == 'reply',
            fromSystemNotification: true,
          ),
    );
  }

  void _setupSystemAudioHardwareSync() {
    if (!SystemAudioService.instance.isSupported) return;
    unawaited(() async {
      final hwVol = await SystemAudioService.instance.getMediaVolume();
      if (!mounted || hwVol == null) return;
      final current = ref.read(settingsControllerProvider);
      if (current.gameVolume != hwVol) {
        ref.read(settingsControllerProvider.notifier).update(
          current.copyWith(gameVolume: hwVol),
        );
      }
    }());

    _systemAudioSub = SystemAudioService.instance.onVolumeChanged.listen((newVolume) {
      if (!mounted) return;
      final current = ref.read(settingsControllerProvider);
      if (current.gameVolume != newVolume) {
        ref.read(settingsControllerProvider.notifier).update(
          current.copyWith(gameVolume: newVolume),
        );
      }
    });
  }

  void _setupSettingsListener() {
    _settingsSub = ref.listenManual<AppSettings>(settingsControllerProvider, (AppSettings? prev, AppSettings next) {
      if (!mounted) return;
      if (prev?.gameVolume != next.gameVolume) {
        unawaited(ref.read(audioFeedbackProvider).updateGameVolume(next.gameVolume));
      }
      if (prev?.systemVolume != next.systemVolume) {
        // **أصوات المنصّة مستقلّة عن مستوى المحادثات.** وكانت هنا
        // `updateVoiceVolume`، فمن خفض المحادثات ليُسكت الآخرين خفض معه نغمات
        // فقدان الاتصال. أما مستوى المحادثات فيذهب إلى محرّك الصوت الحي وحده.
        unawaited(ref.read(audioFeedbackProvider).updateSystemVolume(next.systemVolume));
      }
      if (prev?.voiceVolume != next.voiceVolume) {
        unawaited(ref.read(voiceRoomControllerProvider.notifier).setPlaybackVolume(next.voiceVolume));
      }
      // **تغيير اللغة يعيد تسجيل الجهاز بها.**
      //
      // لغة الإشعارات ليست لغة الواجهة: الخادم يقرأ `privateDevices/{token}`
      // ليعرف بأي لغة يكتب نصّ الإشعار، ويُكتب هذا الحقل **مرة واحدة عند
      // التسجيل**. فمن غيّر لغة التطبيق إلى الإنجليزية ظلّ يستقبل الإشعارات
      // بالعربية حتى يعيد تشغيل التطبيق (فإن التسجيل عند الإقلاع كان يمرّ
      // باللغة الجديدة) — أو إلى الأبد إن لم يُعد تشغيله.
      //
      // **ولا يُطلب الإذن من جديد:** `restoreIfEnabled` لا يُظهر نافذة إذن،
      // بل يتخطّى إن كان الإذن ممنوحاً ويُعيد كتابة اللغة.
      if (prev != null && prev.language != next.language) {
        final userId = ref.read(authControllerProvider).user?.id;
        if (userId != null && next.allowPushNotifications) {
          unawaited(
            ref
                .read(gamePlanetNotificationServiceProvider)
                .restoreIfEnabled(
                  userId: userId,
                  language: next.language,
                  enabled: true,
                )
                .catchError((_) => NotificationRegistrationResult.cancelled),
          );
        }
      }
    });
  }

  void _setupUserStreams(String userId) {
    // Cancel old
    _conversationsSub?.close();
    _friendshipsSub?.close();
    _onlineDirSub?.close();
    _invitationsSub?.close();

    _conversationsSub = ref.listenManual<AsyncValue<List<DirectConversation>>>(directConversationsProvider(userId), (AsyncValue<List<DirectConversation>>? previous, AsyncValue<List<DirectConversation>> next) {
      if (!mounted) return;
      final convList = next.asData?.value ?? const <DirectConversation>[];
      for (final conv in convList) {
        if (conv.unreadCount > 0) {
          unawaited(
            ref
                .read(socialRepositoryProvider)
                .markConversationDelivered(
                  conversationId: conv.id,
                  recipientId: userId,
                )
                .catchError((_) {}),
          );
        }
      }
      final previousUnread = _totalUnread(previous);
      final nextUnread = _totalUnread(next);
      // **القاعدة في ملفها القابل للاختبار:** `presence_announcement_policy`.
      //
      // العطل الذي تمنعه: `directConversationsProvider` هو `autoDispose`، ومراقبه
      // الوحيد شاشة صندوق الرسائل. فمغادرة الصندوق **تُعدم** المزوّد، والعودة
      // **تُنشئه من جديد**. وكان الشرط `previous != null && nextUnread > 0`
      // يُعلن بمجرد أن تكون السلة السابقة موجودة — **بلا مقارنة أرقام**. فإن
      // عاد المزوّد وقيمتُه صاعدة عن قيمة **ما قبل الإعدام**، احتُسبت الزيادة
      // «رسائل وصلت الآن» **وهي لم تصل، بل اللاعب أعاد فتح الصندوق**.
      //
      // والمطلب الآن أضيق: **الرقم نفسه يجب أن يصعد**، مع أساس متصل.
      final decision = decideSocialAnnouncement(
        hasPreviousBaseline: previous != null,
        previousHasData: previous?.asData?.value != null,
        nextHasData: next.asData?.value != null,
        viewingPresenceList: false,
      );
      if (decision == SocialAnnouncementDecision.announce &&
          isGenuineUnreadRise(
            hasPreviousBaseline: previous != null,
            previousHasData: previous?.asData?.value != null,
            nextHasData: next.asData?.value != null,
            previous: previousUnread,
            next: nextUnread,
          )) {
        unawaited(ref.read(audioFeedbackProvider).play(AppSound.messageReceived));
        final previousById = <String, int>{
          for (final item in previous?.asData?.value ?? const <DirectConversation>[]) item.id: item.unreadCount,
        };
        final incoming = convList.where((item) => item.unreadCount > (previousById[item.id] ?? 0));
        for (final conversation in incoming) {
          _announceSafe('${conversation.peer.displayName} أرسل رسالة خاصة: ${conversation.lastMessage}');
        }
      }
    });

    _friendshipsSub = ref.listenManual<AsyncValue<List<Friendship>>>(friendshipsProvider(userId), (AsyncValue<List<Friendship>>? previous, AsyncValue<List<Friendship>> next) {
      if (!mounted) return;
      final friendshipItems = next.asData?.value;
      if (friendshipItems != null) {
        final accepted = friendshipItems.where((item) => item.status == FriendshipStatus.accepted).toList(growable: false);
        _acceptedFriendNames = <String, String>{for (final relation in accepted) relation.user.id: relation.user.displayName};
        _hasAcceptedFriendsBaseline = true;
      }
      final received = (friendshipItems ?? const <Friendship>[]).where((item) => item.status == FriendshipStatus.received).toList(growable: false);
      final currentIds = received.map((item) => item.requestId).toSet();
      final previousIds = _knownReceivedFriendRequestIds;
      _knownReceivedFriendRequestIds = currentIds;

      // **القاعدة في ملفها القابل للاختبار:** `presence_announcement_policy`.
      //
      // العطل الذي تمنعه: الشرط السابق كان `if (previousIds == null) return;`
      // أي أن أول لقطة في **عمر التطبيق** هي الوحيدة الصامتة. و`friendshipsProvider`
      // هو `autoDispose`: فإن غادر اللاعب آخر شاشة تراقبه ثم عاد، **لا يعود
      // `previousIds` فارغاً** بل يحمل القائمة القديمة. فيُقارَن القديم بالجديد
      // ويبدو **كل طلب صداقة قائم جديداً** ⇒ إعلان كاذب + نغمة.
      //
      // والقاعدة تشترط أساساً متصلاً: لقطة سابقة **و**لاحقة ببيانات. فإن
      // انقطع (إعدام المزوّد، أو لقطة فارغة) أُعيدت التهيئة بصمت.
      final decision = decideSocialAnnouncement(
        hasPreviousBaseline: previousIds != null,
        previousHasData: previous?.asData?.value != null,
        nextHasData: next.asData?.value != null,
        // لا كتم في القوائم هنا: طلب الصداقة خبر يستحقّ الإعلان حتى وأنت
        // داخل شاشة الأصدقاء — بخلاف حالة الحضور التي تُسمع عند التنقّل.
        viewingPresenceList: false,
      );
      if (decision != SocialAnnouncementDecision.announce) {
        _knownReceivedFriendRequestIds = currentIds;
        return;
      }
      final incoming = received.where((item) => !previousIds!.contains(item.requestId)).toList(growable: false);
      for (final request in incoming) {
        unawaited(ref.read(audioFeedbackProvider).play(AppSound.friendRequestSent));
        _announceSafe('${request.user.displayName} أرسل طلب صداقة إليك.');
      }
    });

    _onlineDirSub = ref.listenManual<AsyncValue<List<DirectoryUser>>>(onlineDirectoryProvider, (AsyncValue<List<DirectoryUser>>? previous, AsyncValue<List<DirectoryUser>> next) {
      if (!mounted) return;
      final onlineFriends = <String, String>{
        for (final friend in next.asData?.value ?? const <DirectoryUser>[])
          if (_acceptedFriendNames.containsKey(friend.id) && friend.presence == 'online') friend.id: _acceptedFriendNames[friend.id] ?? friend.displayName,
      };
      final known = _knownOnlineFriendNames;
      _knownOnlineFriendNames = onlineFriends;

      // **القاعدة في ملفها القابل للاختبار:** `presence_announcement_policy`.
      // كان هذا القرار مسجوناً هنا بلا حارس (صفر اختبار يغطّي الإعلان)، فأُخرج
      // إلى دالّة خالصة ليُقاس. انظر الملف لتفصيل العطل الكاذب الذي يمنعه.
      final decision = decideSocialAnnouncement(
        hasPreviousBaseline: known != null && _hasAcceptedFriendsBaseline,
        previousHasData: previous?.asData?.value != null,
        nextHasData: next.asData?.value != null && _hasAcceptedFriendsBaseline,
        viewingPresenceList: _viewingPresenceList(),
      );
      if (decision != SocialAnnouncementDecision.announce) {
        // إعادة تهيئة بصمت: بلا صوت وبلا كلام، في الحالتين.
        _knownOnlineFriendNames!.clear();
        _knownOnlineFriendNames!.addAll(onlineFriends);
        return;
      }

      final enteredNames = <String>[
        for (final entry in onlineFriends.entries)
          if (!known!.containsKey(entry.key)) entry.value,
      ];
      final leftNames = <String>[
        for (final entry in known!.entries)
          if (!onlineFriends.containsKey(entry.key)) entry.value,
      ];
      if (enteredNames.isEmpty && leftNames.isEmpty) return;

      unawaited(_announceFriendPresenceChanges(enteredNames: enteredNames, leftNames: leftNames));
    });

    _invitationsSub = ref.listenManual<AsyncValue<List<RoomInvitation>>>(receivedRoomInvitationsProvider(userId), (AsyncValue<List<RoomInvitation>>? previous, AsyncValue<List<RoomInvitation>> next) {
      if (!mounted) return;
      final invitations = (next.asData?.value ?? const <RoomInvitation>[]).where((item) => item.status == InvitationStatus.pending && !item.hasExpired).toList(growable: false);
      final currentIds = invitations.map((item) => item.id).toSet();
      final previousIds = _knownReceivedInvitationIds;
      _knownReceivedInvitationIds = currentIds;

      // **القاعدة في ملفها القابل للاختبار:** `presence_announcement_policy`.
      // العطل نفسه الموصوف في مستمع طلبات الصداقة أعلاه: الشرط
      // `if (previousIds == null)` يحمي **أول لقطة في عمر التطبيق** فقط،
      // و`receivedRoomInvitationsProvider` هو `autoDispose`. فالعودة إلى شاشة
      // الدعوات بعد مغادرتها تُعيد المزوّد، فيبدو **كل دعوة معلّقة جديدة**
      // ⇒ «دعاك إلى الغرفة …» بلا دعوة جديدة، وتكرار ذلك يعلّم اللاعب تجاهل
      // الإعلانات فتفوته الدعوة **الصادقة**.
      final decision = decideSocialAnnouncement(
        hasPreviousBaseline: previousIds != null,
        previousHasData: previous?.asData?.value != null,
        nextHasData: next.asData?.value != null,
        viewingPresenceList: false,
      );
      if (decision != SocialAnnouncementDecision.announce) return;
      final incoming = invitations.where((item) => !previousIds!.contains(item.id)).toList(growable: false);
      for (final invitation in incoming) {
        unawaited(ref.read(audioFeedbackProvider).play(AppSound.inviteReceived));
        _announceSafe('${invitation.senderDisplayName} دعاك إلى الغرفة ${invitation.roomName}.');
      }
    });
  }

  void _cleanupUserListeners() {
    _conversationsSub?.close();
    _friendshipsSub?.close();
    _onlineDirSub?.close();
    _invitationsSub?.close();
    _conversationsSub = null;
    _friendshipsSub = null;
    _onlineDirSub = null;
    _invitationsSub = null;
  }

  void _startPeriodicTimers() {
    _applicationStatusTimer?.cancel();
    _internalAssetsTimer?.cancel();
    _applicationStatusTimer = Timer.periodic(const Duration(minutes: 15), (_) {
      if (_lastLifecycle == AppLifecycleState.paused || _lastLifecycle == AppLifecycleState.inactive || _lastLifecycle == AppLifecycleState.detached) return;
      unawaited(_checkApplicationAvailability());
    });
    _internalAssetsTimer = Timer.periodic(const Duration(minutes: 15), (_) {
      if (_lastLifecycle == AppLifecycleState.paused || _lastLifecycle == AppLifecycleState.inactive) return;
      unawaited(_checkInternalAssets());
    });
  }

  void _schedulePendingNotificationOpen(AppUser user) {
    if (_pendingOpenedNotification == null || _pendingNotificationScheduled) return;
    _pendingNotificationScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pendingNotificationScheduled = false;
      if (!mounted) return;
      final msg = _pendingOpenedNotification;
      if (msg == null) return;
      if (ref.read(authControllerProvider).user?.id != user.id) return;
      _pendingOpenedNotification = null;
      try {
        final router = ref.read(appRouterProvider);
        final notificationType = msg.data['type'] as String?;
        final roomId = msg.data['roomId'] as String?;
        final peerId = msg.data['peerId'] as String?;
        final ticketId = msg.data['ticketId'] as String?;
        if (notificationType == 'directMessage' && peerId != null && peerId.isNotEmpty) {
          router.go(AppRoutes.directChat(peerId));
        } else if (notificationType == 'ticketReply' &&
            ticketId != null &&
            ticketId.isNotEmpty) {
          // يفتح التذكرة التي بها الرد مباشرةً. والتعمّق هنا مقصود: الإشعار
          // يقول «ردّت الإدارة»، ومن ضغط يريد أن **يقرأ الردّ** لا أن يبحث عنه
          // في قائمة تذاكره. ومَن لا يرى لا يبحث بسهولة — التعمّق إليه هو
          // الفرق بين ميزة تعمل وميزة تُترك.
          router.go(AppRoutes.supportTicketDetails(ticketId));
        } else if (notificationType == 'roomInvitation' &&
            roomId != null &&
            roomId.isNotEmpty) {
          // ندخل شاشة الغرفة مباشرة؛ وهي تعرض بطاقة «قبول الدعوة» لأن
          // receivedRoomInvitationsProvider يوفّر الدعوة المعلّقة هناك.
          router.go(AppRoutes.roomDetail(roomId));
        } else if (roomId != null && roomId.isNotEmpty) {
          router.go(AppRoutes.roomDetail(roomId));
        } else {
          router.go(AppRoutes.home);
        }
      } catch (_) {}
    });
  }

  void _restoreNotificationsIfEnabled(String userId) {
    final settings = ref.read(settingsControllerProvider);
    if (!settings.allowPushNotifications) return;
    unawaited(
      ref
          .read(gamePlanetNotificationServiceProvider)
          .restoreIfEnabled(
            userId: userId,
            language: settings.language,
            enabled: true,
          )
          .catchError((_) => NotificationRegistrationResult.cancelled),
    );
  }

  void _pauseTimers() {
    _applicationPresenceTimer?.cancel();
    // نوقف مراقب زمن الاستجابة في الخلفية: بلا هذا، تتراكم إخفاقات وهمية
    // فيهبط إلى «غير متصل»، ثم يُسمع اللاعب الكفيف صوت «فقد الاتصال» فور
    // عودته للتطبيق رغم أن الشبكة سليمة.
    ref.read(serverLatencyProvider.notifier).pause();
    // keep status/assets timers but they will skip via _lastLifecycle check
  }

  void _resumeTimers() {
    final user = ref.read(authControllerProvider).user;
    if (user != null) _startApplicationPresence(user.id);
    // نُعيد تشغيل المراقب ونطرح أي حكم «غير متصل» قديم تراكم أثناء الغياب،
    // حتى لا يبدأ بعودة كاذبة أو صوت إنذار مضلل.
    ref.read(serverLatencyProvider.notifier).resumeAndRecheck();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    FlutterForegroundTask.removeTaskDataCallback(_onForegroundTaskData);
    _openedNotificationSubscription?.cancel();
    _foregroundMessageSubscription?.cancel();
    _maintenanceFirestoreSub?.cancel();
    _applicationPresenceTimer?.cancel();
    _presenceResumeRetryTimer?.cancel();
    _applicationStatusTimer?.cancel();
    _internalAssetsTimer?.cancel();
    _internalAssetsRetryTimer?.cancel();
    _authSub?.close();
    _settingsSub?.close();
    _routerSub?.close();
    _routePresenceDelegate?.removeListener(_onRouteChanged);
    _routePresenceDelegate = null;
    _cleanupUserListeners();
    _firebaseRuntimeSub?.close();
    _serverLatencySub?.close();
    _systemAudioSub?.cancel();
    _callNotificationActionSub?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _lastLifecycle = state;
    if (!mounted) return;
    final voice = ref.read(voiceRoomControllerProvider);
    final privateCallActive = ref.read(privateCallControllerProvider).isBusy;
    final settings = ref.read(settingsControllerProvider);
    final voiceSessionActive = voice.status == VoiceConnectionStatus.connected;
    final keepGlobalPresence =
        settings.allowBackgroundWork &&
        (voiceSessionActive || privateCallActive);
    // **المتخفّي لا يُعلن شيئاً عن حضوره — لا عودةً ولا انقطاعاً.**
    // كل فروع هذه الدالة كانت تُرسل نبضة أو «متصل» بلا فحص، فمن فعّل التخفي
    // ثم بدّل تطبيقاً وعاد صار ظاهراً لأصدقائه في تلك اللحظة. والفحص واحد
    // هنا لأن الفروع كلها تشترك فيه، والبديل نسخُ الشرط في كل فرع فيُنسى أحدها.
    final isInvisible = ref.read(authControllerProvider).user?.invisibleMode ?? false;
    switch (state) {
      case AppLifecycleState.resumed:
        if (!isInvisible) {
          ref.read(authControllerProvider.notifier).markPresence(Presence.online);
          unawaited(_syncConnectedPresenceOnWake());
        }
        wakeOnlineDirectoryPolling();
        unawaited(_checkApplicationAvailability());
        unawaited(_consumePendingCallNotificationAction());
        _resumeTimers();
        ref.read(ambientSoundServiceProvider).resumeFromBackground();
        break;
      case AppLifecycleState.inactive:
        // على Android 14 inactive قد يكون انتقالي، لا نقطع الحضور فوراً
        break;
      case AppLifecycleState.paused:
        _pauseTimers();
        _presenceResumeRetryTimer?.cancel();
        if (!keepGlobalPresence) {
          unawaited(ref.read(ambientSoundServiceProvider).pauseForBackground());
        }
        if (!isInvisible) {
          ref.read(authControllerProvider.notifier).markPresence(keepGlobalPresence ? Presence.online : Presence.offline);
          if (!keepGlobalPresence) {
            unawaited(ApplicationPresenceClient().disconnected().catchError((_) {}));
          } else {
            unawaited(ApplicationPresenceClient().heartbeat().catchError((_) {}));
          }
        }
        break;
      case AppLifecycleState.hidden:
        // hidden لا يعني خروج، فقط اخفاء
        if (!keepGlobalPresence && !isInvisible) {
          unawaited(ApplicationPresenceClient().heartbeat().catchError((_) {}));
        }
        break;
      case AppLifecycleState.detached:
        if (!isInvisible) {
          ref.read(authControllerProvider.notifier).markPresence(keepGlobalPresence ? Presence.online : Presence.offline);
          if (!keepGlobalPresence) {
            // السلوك هنا مقصود (best-effort) لأن نظام التشغيل لا يضمن اكتمال
            // العمليات عند إغلاق التطبيق. يُعتمد على server-side timeout
            // أو آليات مثل onDisconnect في Firebase للتنظيف الفعلي.
            unawaited(ApplicationPresenceClient().disconnected().catchError((_) {}));
          }
        }
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final currentUser = ref.watch(authControllerProvider).user;
    final settings = ref.watch(settingsControllerProvider);
    ref.watch(activeRoomControllerProvider);
    final appearance = settings.appearance;
    final locale = switch (settings.language) {
      AppLanguage.arabic => const Locale('ar'),
      AppLanguage.english => const Locale('en'),
      AppLanguage.french => const Locale('fr'),
      AppLanguage.spanish => const Locale('es'),
    };

    // تهيئة مستمعات المستخدم عند أول build إذا لم تُهيأ بعد
    if (currentUser != null && _conversationsSub == null) {
      // سيتم تهيئتها عبر auth listener, لكن كـ fallback
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _conversationsSub == null) _setupUserStreams(currentUser.id);
      });
      _startApplicationPresence(currentUser.id);
      _schedulePendingNotificationOpen(currentUser);
    }
    if (currentUser == null) {
      _applicationPresenceTimer?.cancel();
      _applicationPresenceTimer = null;
      _applicationPresenceUserId = null;
    }

    // مظهر واحد لكل اختيار.
    //
    // نمرّر الثيم نفسه إلى `theme` و`darkTheme` معاً ونتحكم بـ`themeMode`،
    // فلا يعتمد المظهر المختار على سطوع النظام إطلاقاً. هذا مقصود: من اختار
    // «فاتح» يجب أن يحصل على فاتح حتى لو كان نظامه داكناً — اختيار المستخدم
    // يفوز على إعداد النظام.
    //
    // ووضع التباين العالي لا يمكن التعبير عنه بـ`ThemeMode` (لا يوجد
    // `ThemeMode.highContrast`)، فهو داكن في سطوعه لكنه نظام ثالث في مبدئه.
    // لذلك نمرّره كثيم ونطلب `ThemeMode.dark` — والتمييز الحقيقي يحصل داخل
    // الثيم نفسه عبر `GamePlanetSemantics.highContrast`.
    final appTheme = switch (appearance) {
      AppAppearance.dark => GamePlanetTheme.dark,
      AppAppearance.light => GamePlanetTheme.light,
      AppAppearance.highContrast => GamePlanetTheme.highContrast,
    };
    final themeMode = appearance == AppAppearance.light
        ? ThemeMode.light
        : ThemeMode.dark;

    return MaterialApp.router(
      title: 'GamePlanet',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      darkTheme: appTheme,
      themeMode: themeMode,
      locale: locale,
      supportedLocales: const [
        Locale('ar'),
        Locale('en'),
        Locale('fr'),
        Locale('es'),
      ],
      localizationsDelegates: const [
        GamePlanetMaterialLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      builder: (context, child) {
        final callState = ref.watch(privateCallControllerProvider);
        final fullCallOpen =
            callState.isBusy &&
            callState.phase != PrivateCallPhase.incomingRinging &&
            !callState.isMinimized;
        return Directionality(
          textDirection: locale.languageCode == 'ar'
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ExcludeSemantics(
                excluding: fullCallOpen,
                child: child ?? const SizedBox.shrink(),
              ),
              const PrivateCallGlobalOverlay(),
            ],
          ),
        );
      },
    );
  }

  int _totalUnread(AsyncValue<List<DirectConversation>>? value) {
    final conversations = value?.asData?.value;
    if (conversations == null) {
      return 0;
    }
    return conversations.fold<int>(
      0,
      (total, item) => total + item.unreadCount,
    );
  }

  void _handleForegroundMessage(RemoteMessage message) {
    if (!mounted) return;
    final data = message.data;
    if (data['type'] == 'maintenance_notice') {
      final title = (data['title'] as String?)?.trim() ?? 'تنبيه صيانة — GamePlanet';
      final body = (data['message'] as String?)?.trim() ?? message.notification?.body ?? '';
      if (body.isNotEmpty) {
        _displayBroadcastNotice(title: title, message: body);
      }
      return;
    }
    if (data['type'] == 'maintenance') {
      unawaited(ref.read(audioFeedbackProvider).play(AppSound.maintenanceStarted));
      _announceSafe('سيتم إعادة تشغيل خادم GamePlanet. يرجى الخروج من التطبيق الآن.');
      unawaited(_checkApplicationAvailability());
      return;
    }
    if (data['type'] == 'forceUpdate') {
      _announceSafe('يوجد تحديث إجباري. حدّث التطبيق إلى آخر إصدار لاستخدام GamePlanet.');
      unawaited(_checkApplicationAvailability());
      return;
    }
    if (data['type'] == 'directMessage') {
      final sender = (data['senderDisplayName'] as String?)?.trim();
      final body = (data['messageBody'] as String?)?.trim();
      unawaited(ref.read(audioFeedbackProvider).play(AppSound.messageReceived));
      _announceSafe('${sender == null || sender.isEmpty ? 'مستخدم' : sender} أرسل لك رسالة خاصة${body != null && body.isNotEmpty ? ': $body' : ''}');
      return;
    }
    if (data['type'] == 'roomInvitation') {
      final sender = (data['senderDisplayName'] as String?)?.trim();
      unawaited(ref.read(audioFeedbackProvider).play(AppSound.messageReceived));
      _announceSafe('${sender == null || sender.isEmpty ? 'صديق' : sender} أرسل لك دعوة انضمام إلى غرفة');
      return;
    }
    if (data['type'] == 'friendRequest') {
      final sender = (data['senderDisplayName'] as String?)?.trim();
      unawaited(ref.read(audioFeedbackProvider).play(AppSound.messageReceived));
      _announceSafe('${sender == null || sender.isEmpty ? 'لاعب' : sender} أرسل لك طلب صداقة');
      return;
    }
    if (data['type'] == 'ticketReply') {
      // الإعلان صوتي **قد يكون مكرراً** مع نغمة النظام (الإشعار يصل بصوت
      // الجهاز)، وهذا مقبول عن قصد: النغمة تُنبّه ومن لا يرى يحتاج **معلومة**
      // لا تنبيهها فقط. ولذلك نصّ الإعلان يذكر الفعل («ردّت الإدارة») لا النص.
      unawaited(ref.read(audioFeedbackProvider).play(AppSound.messageReceived));
      _announceSafe('ردّت الإدارة على تذكرتك');
      return;
    }
    if (data['type'] == 'incoming_call') {
      final callId = (data['callId'] as String?) ?? '';
      final callerId = (data['callerId'] as String?) ?? '';
      final callerDisplayName = (data['callerDisplayName'] as String?) ?? 'مستخدم';
      final recipientLang = data['recipientLanguage'] as String?;
      final inForeground = _lastLifecycle == AppLifecycleState.resumed;
      if (!inForeground) {
        unawaited(
          CallNotificationsService.showIncomingCallNotification(
            callId: callId,
            callerId: callerId,
            callerDisplayName: callerDisplayName,
            recipientLanguageHint: recipientLang,
          ),
        );
      }
      unawaited(
        ref
            .read(privateCallControllerProvider.notifier)
            .handleIncomingCallPush(
              callId: callId,
              callerId: callerId,
              callerDisplayName: callerDisplayName,
              fromSystemNotification: !inForeground,
            ),
      );
      return;
    }
    if (data['type'] == 'call_canceled') {
      final callId = (data['callId'] as String?) ?? '';
      unawaited(CallNotificationsService.cancelIncomingCallNotification(callId));
      final activeCall = ref.read(privateCallControllerProvider);
      if (activeCall.callId == callId &&
          activeCall.phase == PrivateCallPhase.incomingRinging) {
        unawaited(ref.read(privateCallControllerProvider.notifier).endCall());
      }
      return;
    }
    if (data['type'] == 'roomMoveOffer') {
      // **الغرفة مفتوحة على شاشة أخرى أو التطبيق في المقدمة:** الإشعار لا
      // يظهره النظام على أندرويد وهو في المقدمة، ومن كان في الإعدادات أو
      // الدردشة لن يرى نافذة العرض التي تعيش في شاشة الغرفة. فنُعلمه هنا.
      final roomId = (data['roomId'] as String?) ?? '';
      final offerId = (data['offerId'] as String?) ?? '';
      if (roomId.isEmpty) return;
      _promptRoomMoveOffer(
        roomId: roomId,
        offerId: offerId,
        initiatorName: (data['initiatorName'] as String?) ?? 'لاعب',
        targetRoomName: (data['targetRoomName'] as String?) ?? 'لعبة أخرى',
      );
      return;
    }
    if (data['type'] != 'roomMessage') return;
    final sender = (data['senderDisplayName'] as String?)?.trim();
    final body = (data['messageBody'] as String?)?.trim();
    if (body == null || body.isEmpty) return;
    unawaited(ref.read(audioFeedbackProvider).play(AppSound.messageReceived));
    _announceSafe('${sender == null || sender.isEmpty ? 'مستخدم' : sender} أرسل في الغرفة: $body');
  }

  Future<void> _initializeNotificationInteractions() async {
    await FirebaseMessaging.instance.setForegroundNotificationPresentationOptions(alert: true, badge: true, sound: true);
    unawaited(_consumePendingCallNotificationAction());
    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null) {
      if (initial.data['type'] == 'maintenance_notice') {
        final title = (initial.data['title'] as String?)?.trim() ?? 'تنبيه صيانة — GamePlanet';
        final body = (initial.data['message'] as String?)?.trim() ?? initial.notification?.body ?? '';
        if (body.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _displayBroadcastNotice(title: title, message: body);
          });
        }
      } else {
        _pendingOpenedNotification = initial;
      }
    }
    unawaited(_openedNotificationSubscription?.cancel());
    _openedNotificationSubscription = FirebaseMessaging.onMessageOpenedApp.listen((message) {
      if (!mounted) return;
      if (message.data['type'] == 'maintenance_notice') {
        final title = (message.data['title'] as String?)?.trim() ?? 'تنبيه صيانة — GamePlanet';
        final body = (message.data['message'] as String?)?.trim() ?? message.notification?.body ?? '';
        if (body.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _displayBroadcastNotice(title: title, message: body);
          });
        }
        return;
      }
      if (message.data['type'] == 'maintenance' || message.data['type'] == 'forceUpdate') {
        unawaited(_checkApplicationAvailability());
        return;
      }
      _pendingOpenedNotification = message;
      final user = ref.read(authControllerProvider).user;
      if (user != null) _schedulePendingNotificationOpen(user);
    });
  }

  Future<void> _checkInternalAssets() async {
    if (!mounted || _handlingSystemLock || _internalAssetsDialogOpen || _internalAssetsCheckInFlight) {
      return;
    }
    if (ref.read(authControllerProvider).user == null) return;
    if (_isTransientStartupRoute()) {
      _scheduleInternalAssetsRetry();
      return;
    }
    _internalAssetsCheckInFlight = true;
    InternalAssetsClient? client;
    try {
      client = InternalAssetsClient();
      final manifest = await client.fetch();
      if (!mounted || manifest == null || manifest.files.isEmpty) return;
      final store = InternalAssetStore();
      if (!await store.needsUpdate(manifest) || _promptedAssetsVersion == manifest.version) {
        return;
      }
      _promptedAssetsVersion = manifest.version;
      _internalAssetsDialogOpen = true;
      try {
        final shouldInstall = await _showInternalAssetsPrompt(manifest);
        if (shouldInstall != true || !mounted) return;
        final installed = await store.install(manifest);
        if (!mounted) return;
        if (!installed) {
          _announceSafe('تعذر تنزيل التحديث الداخلي. ستبقى النسخة الحالية فعالة.');
          return;
        }
        final shouldRestart = await _showInternalAssetsInstalledPrompt();
        if (shouldRestart == true) await SystemNavigator.pop();
      } finally {
        _internalAssetsDialogOpen = false;
        if (_promptedAssetsVersion == manifest.version) {
          _promptedAssetsVersion = null;
        }
      }
    } finally {
      client?.dispose();
      _internalAssetsCheckInFlight = false;
    }
  }

  Future<bool?> _showInternalAssetsPrompt(InternalAssetManifest manifest) {
    final dialogContext = rootNavigatorKey.currentContext ?? context;
    final strings = AppStrings.of(dialogContext);
    return showGamePlanetDialog<bool>(
      context: dialogContext,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.text('تحديث داخلي متاح')),
        content: Text(
          strings.text(
            'توجد أصوات أو ملفات جديدة. اضغط تحديث الآن لتنزيلها، ثم أغلق التطبيق وأعد فتحه لتطبيق التغييرات. الإصدار: {version}.',
            {'version': manifest.version},
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(strings.text('لاحقًا')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(strings.text('تحديث الآن')),
          ),
        ],
      ),
    );
  }

  Future<bool?> _showInternalAssetsInstalledPrompt() {
    final dialogContext = rootNavigatorKey.currentContext ?? context;
    final strings = AppStrings.of(dialogContext);
    return showGamePlanetDialog<bool>(
      context: dialogContext,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.text('اكتمل التحديث الداخلي')),
        content: Text(
          strings.text(
            'تم تنزيل التحديث الداخلي بنجاح. أغلق التطبيق وأعد فتحه لتطبيق الأصوات والملفات الجديدة.',
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(strings.text('إغلاق التطبيق')),
          ),
        ],
      ),
    );
  }

  bool _isTransientStartupRoute() {
    try {
      final path = ref.read(appRouterProvider).routerDelegate.currentConfiguration.uri.path;
      return path == AppRoutes.splash || path == AppRoutes.auth || path == AppRoutes.profileSetup || path == AppRoutes.maintenance || path == AppRoutes.updateRequired;
    } catch (_) {
      return false;
    }
  }

  void _scheduleInternalAssetsRetry() {
    if (_internalAssetsRetryScheduled || !mounted) return;
    _internalAssetsRetryScheduled = true;
    _internalAssetsRetryTimer?.cancel();
    _internalAssetsRetryTimer = Timer(const Duration(seconds: 4), () {
      _internalAssetsRetryScheduled = false;
      if (mounted) unawaited(_checkInternalAssets());
    });
  }

  Future<void> _checkApplicationAvailability() async {
    if (!mounted || _handlingSystemLock) return;
    final client = AppStatusClient();
    try {
      final availability = await client.fetch(currentVersion: gamePlanetAppVersion());
      if (!mounted || availability.status == AppAvailabilityStatus.online || availability.status == AppAvailabilityStatus.unavailable) {
        return;
      }
      await _enforceSystemLock(availability);
    } finally {
      client.dispose();
    }
  }

  void _setupMaintenanceListener() {
    _initStoredBroadcastAlertId();
    _maintenanceFirestoreSub?.cancel();
    _maintenanceFirestoreSub = FirebaseFirestore.instance
        .collection('system')
        .doc('maintenance')
        .snapshots()
        .listen(_handleMaintenanceSnapshot, onError: (err) {
          debugPrint('Maintenance snapshot error: $err');
        });
  }

  Future<void> _initStoredBroadcastAlertId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (mounted) {
        _lastHandledBroadcastAlertId ??=
            prefs.getString('last_handled_broadcast_alert_id');
      }
    } catch (_) {}
  }

  void _handleMaintenanceSnapshot(DocumentSnapshot<Map<String, dynamic>> snapshot) {
    if (!mounted) return;
    final data = snapshot.data();
    if (data == null) return;

    final isMaintenance = data['maintenance'] == true;
    final maintenanceMessage = (data['maintenanceMessage'] as String?)?.trim();
    final minVersion = (data['minimumSupportedVersion'] as String?)?.trim();
    final latestVersion = (data['latestVersion'] as String?)?.trim();
    final updateUrl = (data['updateUrl'] as String?)?.trim();

    // 1. Check broadcast alert notice
    final alertRaw = data['broadcastAlert'];
    final isMessageEmpty = maintenanceMessage == null || maintenanceMessage.isEmpty;

    if (isMessageEmpty || alertRaw == null) {
      // When message is cleared, remove any stored alert id so no alert shows to anyone
      _lastHandledBroadcastAlertId = null;
      unawaited(SharedPreferences.getInstance().then((prefs) {
        prefs.remove('last_handled_broadcast_alert_id');
      }).catchError((_) {}));
    } else if (alertRaw is Map) {
      final alertId = alertRaw['id']?.toString();
      final alertMsg = (alertRaw['message'] as String?)?.trim();
      final alertTitle = (alertRaw['title'] as String?)?.trim() ?? 'تنبيه صيانة — GamePlanet';
      if (alertId != null && alertId.isNotEmpty && alertId != _lastHandledBroadcastAlertId) {
        _lastHandledBroadcastAlertId = alertId;
        unawaited(SharedPreferences.getInstance().then((prefs) {
          prefs.setString('last_handled_broadcast_alert_id', alertId);
        }).catchError((_) {}));
        if (alertMsg != null && alertMsg.isNotEmpty) {
          _displayBroadcastNotice(title: alertTitle, message: alertMsg);
        }
      }
    }

    // 2. Real-time maintenance lock
    if (isMaintenance) {
      unawaited(_enforceSystemLock(AppAvailability(
        status: AppAvailabilityStatus.maintenance,
        message: maintenanceMessage,
        updateUrl: updateUrl,
        minimumSupportedVersion: minVersion,
        latestVersion: latestVersion,
      )));
    }
  }

  /// يُعلِم بعرض انتقال وصل والتطبيق في المقدمة.
  ///
  /// **ولا يقبل الانتقال بنفسه:** زرّه يفتح الغرفة المصدر، حيث نافذة العرض
  /// القائمة تتولّى السؤال والانضمام. لو قبِل هنا لصار للانتقال مسارا قبول
  /// (هذا وشاشة الغرفة) يُصانان معاً، وأحدهما سيُنسى عند أول تعديل.
  void _promptRoomMoveOffer({
    required String roomId,
    required String offerId,
    required String initiatorName,
    required String targetRoomName,
  }) {
    if (!mounted) return;
    // رسالة FCM قد تصل مرتين (إعادة تسليم)، والنافذة نفسها لا تُعرض مرتين.
    if (!_announcedMoveOfferIds.add('$roomId/$offerId')) return;
    unawaited(ref.read(audioFeedbackProvider).play(AppSound.messageReceived));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final navContext = rootNavigatorKey.currentContext ?? context;
      final strings = AppStrings.of(navContext);
      final message = strings.text('{name} ينتقل إلى {game} الآن.', {
        'name': initiatorName,
        'game': targetRoomName,
      });
      _announceSafe(message);
      showGamePlanetDialog<void>(
        context: navContext,
        builder: (dialogCtx) => AlertDialog(
          title: Text(strings.text('طلب انتقال جماعي')),
          content: SingleChildScrollView(
            child: Text(message, style: const TextStyle(fontSize: 16, height: 1.4)),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: Text(strings.text('لاحقاً')),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(dialogCtx).pop();
                try {
                  ref.read(appRouterProvider).go(AppRoutes.roomDetail(roomId));
                } catch (_) {}
              },
              child: Text(strings.text('فتح الغرفة')),
            ),
          ],
        ),
      );
    });
  }

  void _displayBroadcastNotice({required String title, required String message}) {
    if (!mounted) return;
    final now = DateTime.now();
    if (_lastAlertShownBody == message && _lastAlertShownAt != null && now.difference(_lastAlertShownAt!).inSeconds < 5) {
      return;
    }
    _lastAlertShownAt = now;
    _lastAlertShownBody = message;

    unawaited(ref.read(audioFeedbackProvider).play(AppSound.messageReceived));
    _announceSafe('$title: $message');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final navContext = rootNavigatorKey.currentContext ?? context;
      showGamePlanetDialog<void>(
        context: navContext,
        barrierDismissible: false,
        builder: (dialogCtx) => AlertDialog(
          title: Row(
            children: [
              Icon(
                Icons.campaign_rounded,
                color: dialogCtx.gp.warning,
                size: 30,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Text(
              message,
              style: const TextStyle(fontSize: 16, height: 1.4),
            ),
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('فهمت'),
            ),
          ],
        ),
      );
    });
  }

  Future<void> _enforceSystemLock(AppAvailability availability) async {
    if (!mounted || _handlingSystemLock || availability.isUsable) return;
    final currentUser = ref.read(authControllerProvider).user;
    final fbUser = FirebaseAuth.instance.currentUser;
    final isAdmin = (currentUser != null &&
            (currentUser.isAdmin ||
                AppUser.isSystemAdmin(email: currentUser.email))) ||
        (fbUser != null && AppUser.isSystemAdmin(email: fbUser.email, emailVerified: fbUser.emailVerified));
    if (isAdmin) {
      return;
    }
    _handlingSystemLock = true;
    try {
      // 1. Immediately disconnect active voice room
      await ref.read(voiceRoomControllerProvider.notifier).disconnect().catchError((_) {});
      // 2. Play maintenance started feedback
      if (availability.status == AppAvailabilityStatus.maintenance) {
        unawaited(ref.read(audioFeedbackProvider).play(AppSound.maintenanceStarted));
        _announceSafe('التطبيق قيد الصيانة حالياً. يرجى الانتظار حتى اكتمال الصيانة.');
      }
      // 3. Clear room recovery memory so app doesn't auto-rejoin rooms
      unawaited(RoomRecoveryMemory().clear());
      if (!mounted) return;
      // 4. Pop any dialogs / modals open on navigator
      rootNavigatorKey.currentState?.popUntil((route) => route.isFirst);
      // 5. Navigate to lock screen
      final route = availability.status == AppAvailabilityStatus.maintenance ? AppRoutes.maintenance : AppRoutes.updateRequired;
      try {
        ref.read(appRouterProvider).go(route, extra: availability);
      } catch (_) {}
    } finally {
      _handlingSystemLock = false;
    }
  }

  void _setupLatencyListener() {
    _serverLatencySub = ref.listenManual<ServerLatencyState>(
      serverLatencyProvider,
      (ServerLatencyState? previous, ServerLatencyState next) {
        if (!mounted || previous == null) return;
        if (previous.isOnline != next.isOnline) {
          wakeOnlineDirectoryPolling();
        }
        if (!previous.isOnline && next.isOnline) {
          unawaited(_syncConnectedPresenceOnWake(forceMarkPresence: true));
        }
      },
    );
  }

  Future<void> _syncConnectedPresenceOnWake({
    bool forceMarkPresence = false,
    int retryDepth = 0,
  }) async {
    if (!mounted) return;
    if (_lastLifecycle == AppLifecycleState.paused ||
        _lastLifecycle == AppLifecycleState.detached) {
      return;
    }
    final user = ref.read(authControllerProvider).user;
    if (user == null || user.invisibleMode) return;
    _presenceResumeRetryTimer?.cancel();
    if (forceMarkPresence) {
      unawaited(
        ref
            .read(authControllerProvider.notifier)
            .markPresence(Presence.online, force: true)
            .catchError((_) {}),
      );
    }
    final roomId = _activeRoomIdForPresence();
    try {
      await ApplicationPresenceClient().connected(
        activeRoomId: roomId,
        clearActiveRoom: roomId == null,
      );
      wakeOnlineDirectoryPolling();
    } catch (_) {
      // عند استئناف التطبيق أو تبديل الشبكة قد يتأخر اتصال الهاتف 1-3 ثوانٍ؛
      // نعيد المحاولة سريعاً بدل انتظار مؤقّت الـ 10 ثوانٍ.
      if (!mounted || retryDepth >= 2) return;
      _presenceResumeRetryTimer = Timer(
        Duration(milliseconds: 1500 * (retryDepth + 1)),
        () {
          if (!mounted) return;
          unawaited(
            _syncConnectedPresenceOnWake(retryDepth: retryDepth + 1),
          );
        },
      );
    }
  }

  Future<void> _announceFriendPresenceChanges({
    required List<String> enteredNames,
    required List<String> leftNames,
  }) => _socialAnnouncementQueue.run(() async {
    if (!mounted) return;
    final strings = _currentAppStrings();
    // الصوت يُنتظَر كاملاً قبل الإعلان المنطوق حتى لا يقطعه قارئ الشاشة،
    // كما في أحداث الغرفة (`ActiveRoomController._playThenAnnounce`).
    for (final name in enteredNames) {
      if (!mounted) return;
      await ref.read(audioFeedbackProvider).play(AppSound.friendEnteredGamePlanet);
      if (!mounted) return;
      _announceSafe(strings.text('{name} دخل إلى GamePlanet.', {'name': name}));
    }
    for (final name in leftNames) {
      if (!mounted) return;
      await ref.read(audioFeedbackProvider).play(AppSound.friendLeftGamePlanet);
      if (!mounted) return;
      _announceSafe(strings.text('{name} خرج من GamePlanet.', {'name': name}));
    }
  });

  AppStrings _currentAppStrings() {
    final languageCode = switch (ref.read(settingsControllerProvider).language) {
      AppLanguage.arabic => 'ar',
      AppLanguage.english => 'en',
      AppLanguage.french => 'fr',
      AppLanguage.spanish => 'es',
    };
    return AppStrings.forLanguageCode(languageCode);
  }

  void _startApplicationPresence(String userId) {
    if (_applicationPresenceUserId == userId && _applicationPresenceTimer != null) {
      return;
    }
    _applicationPresenceTimer?.cancel();
    _applicationPresenceUserId = userId;
    final user = ref.read(authControllerProvider).user;
    if (user?.invisibleMode != true) {
      unawaited(_syncConnectedPresenceOnWake());
    }
    // **30 ثانية = أقل من نصف مهلة الخادم (65 ثانية).** القاعدة: الفاصل ≤ نصف
    // المهلة وإلا تذبذب الإعلان لكل مستخدم سليم — يوسَم «فقد الاتصال» بعد 65
    // ثانية ثم يُعلَن استعادته عند النبضة التالية.
    _applicationPresenceTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (_lastLifecycle == AppLifecycleState.paused || _lastLifecycle == AppLifecycleState.inactive) return;
      unawaited(_sendApplicationHeartbeat());
    });
  }

  /// النبضة تحمل الغرفة الحالية **وتُنكرها صراحةً** عند الخروج منها.
  ///
  /// بدون هذا كانت النبضة بلا `activeRoomId`، فيعتمد الخادم على آخر غرفة
  /// عرفها: لاعب دخل حجر ورقة مقص ثم عاد للرئيسية يبقى أصدقاؤه يرونه داخل
  /// اللعبة إلى الأبد. الإرسال المزدوج مقصود — معرف الغرفة يرفع الحالة إلى
  /// «داخل غرفة»، و`clearActiveRoom` يهبط بها إلى «في الرئيسية» — ولا نُرسل
  /// الاثنين معاً أبداً لأن الخادم يعطي `clear` الأولوية فتفوز «الرئيسية»
  /// دائماً وتضيع الغرفة.
  ///
  /// **والغرفة تُقرأ من `activeRoomIdProvider` لا من مسار الموجّه.**
  /// كان المصدر هو `roomIdFromPath` على المسار الجاري، وهو **ليس** الغرفة
  /// الجارية: فهذا المشروع يعرض كل لعبة في **غرفة مُصنَّفة**
  /// (`RoomTableType`)، فالانتقال من غرفة كرة الهدف إلى غرفة لعبة أخرى
  /// يمرّ بلحظة يكون فيها المسار القديم أو مسار الانتقال هو المقروء، فتُنشر
  /// الغرفة السابقة — وهي بالضبط شكوى «أراه في الغرفة القديمة». وأخطر منه:
  /// شاشات اللعبة تُعرض عبر حاويات مدفوعة لا تحمل مسار `/rooms/…`، فيقرأ
  /// التحليل `null` ⇒ `clearActiveRoom` ⇒ **يُمسح حضور الغرفة واللاعب داخلها**.
  ///
  /// والمتحكّم هو المصدر الصحيح لأنه يُعمَّر عند دخول الغرفة (`setActiveRoom`)
  /// ويُفرَّغ عند مغادرتها، ولا يعتمد على ترتيب أحداث الموجّه — وهو نفس
  /// الاختلاف الذي دفع المسار الفوري (`publishActiveRoom`) للنشر من الحالة
  /// لا من المسار. فالمصدران الآن **واحد**، ولا ينحرفان.
  Future<void> _sendApplicationHeartbeat() async {
    final user = ref.read(authControllerProvider).user;
    if (user?.invisibleMode == true) {
      return; // لا ترسل Heartbeat إذا كان وضع التخفي مفعلاً
    }
    
    final client = ApplicationPresenceClient();
    final roomId = _activeRoomIdForPresence();
    try {
      if (roomId == null) {
        await client.heartbeat(clearActiveRoom: true);
      } else {
        await client.heartbeat(activeRoomId: roomId);
      }
    } catch (_) {
      // تجاهل أخطاء الشبكة
    }
  }

  /// الغرفة التي يُعلنها اللاعب للخادم: **الحالة الجارية، لا المسار.**
  ///
  /// الترتيب مقصود: الحالة الفورية للمتحكّم أولاً (تُعمَّر عند الانضمام قبل
  /// أن يصل إشعار الموجّه أصلاً)، ثم الحالة الجارية، ثم — **كاحتياط أخير
  /// فقط** — تحليل المسار. الاحتياط يفيد حالةً واحدة حقيقية: إعادة تشغيل
  /// التطبيق أو استعادة حالة الموجّه إلى مسار غرفة، حيث تكون الحالة لم
  /// تُعمَّر بعد لكن اللاعب فعلاً في المسار.
  ///
  /// **ولماذا لا يُعكس الترتيب؟** لأن المسار يسبق الحالة أثناء الانتقال
  /// (مسار الغرفة الجديدة والحالة لم تُعمَّر بعدُ أو ما زالت القديمة)، فتقديم
  /// المسار يُنشر الغرفة الخطأ في الانتقال — وهو العطل نفسه.
  String? _activeRoomIdForPresence() {
    final instant = ref.read(applicationPresenceControllerProvider);
    if (instant != null && instant.trim().isNotEmpty) return instant.trim();
    final active = ref.read(activeRoomIdProvider);
    if (active != null && active.trim().isNotEmpty) return active.trim();
    return _currentRoomIdFromLocation();
  }

  /// يقرأ الغرفة الحالية من التوجيه الجاري.
  ///
  /// **احتياط أخير لا مصدر**: يُستدعى من `_activeRoomIdForPresence` بعد أن
  /// تفشل الحالة الجارية والفورية في إعطاء غرفة. ولا يُستدعى من النبضة
  /// مباشرةً — تقديمُه هو العطل الذي نُصلحه (انظر `_activeRoomIdForPresence`).
  String? _currentRoomIdFromLocation() {
    final path = _currentLocationPath();
    if (path == null) return null;
    return roomIdFromPath(path);
  }

  void _onForegroundTaskData(Object data) {
    if (data is! Map || data['type'] != 'voiceHeartbeat') return;
    final settings = ref.read(settingsControllerProvider);
    final voice = ref.read(voiceRoomControllerProvider);
    final roomId = voice.roomId;
    if (!settings.allowBackgroundWork || voice.status != VoiceConnectionStatus.connected || roomId == null) {
      return;
    }
    // **نبضة الخلفية كانت تكشف المتخفّي.** هذه النبضة تُرسَل من خدمة المهام
    // في الخلفية أثناء مكالمة صوتية، ولا تمرّ بـ`_sendApplicationHeartbeat`
    // الذي يحرس التخفي. فكان المتخفي في غرفة صوتية يظهر لأصدقائه كل عشر
    // ثوانٍ وهو لم يفتح التطبيق أصلاً.
    if (ref.read(authControllerProvider).user?.invisibleMode == true) {
      return;
    }
    unawaited(RoomPresenceClient().heartbeat(roomId: roomId, restoreVoice: true).catchError((_) {}));
    unawaited(ApplicationPresenceClient().heartbeat(activeRoomId: roomId).catchError((_) {}));
  }

  void _announceSafe(String message) {
    if (!mounted) return;
    try {
      final view = View.maybeOf(context);
      if (view == null) return;
      final direction = ref.read(settingsControllerProvider).language == AppLanguage.arabic ? TextDirection.rtl : TextDirection.ltr;
      SemanticsService.sendAnnouncement(view, message, direction);
    } catch (_) {}
  }

  /// هل اللاعب **واقف الآن** في قائمة تُعرض فيها حالة الأصدقاء/المستخدمين؟
  ///
  /// **لماذا هذا الحارس؟** إعلان «كريم دخل إلى GamePlanet» معلومة **لمن لا يرى
  /// القائمة**. أما من فتح القائمة بنفسه فهو يسمع الحالة عند التنقّل على الاسم
  /// (`Semantics(label: '{name}. {presence} …')` في الشاشتين). فإعلانها تلقائياً
  /// فوق ذلك **تكرار** يقطع القراءة.
  ///
  /// **ولا يُسكَت الإعلان الصادق:** من كان في الرئيسية أو في غرفة أو في الدردشة
  /// يبقى يسمعه كما كان. الحارس يخصّ القائمتين وحدهما. والمنطق نفسه في
  /// `isPresenceListPath` المحروسة باختبار.
  bool _viewingPresenceList() => isPresenceListPath(_currentLocationPath());

  /// يقرأ المسار الحالي بأمان، أو `null` إن لم يكن الموجّه جاهزاً.
  ///
  /// **مصدر واحد للمسار:** كانت هذه القراءة مكرّرة داخل
  /// `_currentRoomIdFromLocation`، فأُخرجت هنا ليقرأ الموضعان منها.
  String? _currentLocationPath() {
    try {
      return ref
          .read(appRouterProvider)
          .routerDelegate
          .currentConfiguration
          .uri
          .path;
    } catch (_) {
      return null;
    }
  }
}

/// يستخرج معرّف الغرفة من مسار التنقّل، أو `null` إن لم يكن المسار غرفة.
///
/// **لماذا دالة حرّة لا طريقة داخل الحالة؟** صحّة هذا التحليل هي ما يحدّد
/// إن كان اللاعب يُعلن غرفته الصحيحة لكل أصدقائه. خطأ واحد فيها — مسار
/// يُقرأ غرفةً خطأً، أو غرفة لا تُقرأ — يُنتج بالضبط العطل الذي نُصلحه:
/// أصدقاء يرون «متصل في الرئيسية» واللاعب داخل حجر ورقة مقص. اختبارها عبر
/// ودجة وموجّه حقيقي يجرّ Firebase وGoRouter معاً، فيحجب ضجيجُهما المنطق
/// المفحوص. دالة حرّة خالصة تُختبَر مباشرة بلا أي تهيئة.
String? roomIdFromPath(String path) {
  const prefix = '/rooms/';
  // البادئة تُفحص بالحرف بما فيها الشرطة المائلة الأخيرة: `/roomsomething`
  // ليس غرفة، وقبولُه يعني أن أي مسار يبدأ بالحروف نفسها يُعلَن غرفةً.
  if (!path.startsWith(prefix)) return null;
  var remainder = path.substring(prefix.length);
  // الاستعلام والجزء (#) يُقطعان أولاً: معرّف كهذا يُرسل إلى Firestore
  // ويُكتب في نسخ الأصدقاء، فيصير غرفة لا وجود لها ويظهر اللاعب «في غرفة»
  // بينما مساره الرئيسية. GoRouter يُمرّر `uri.path` بلا استعلام عادةً،
  // لكن القطع يجعل الدالة صحيحة لأي مُدخل لا لمدخل واحد بعينه.
  for (final marker in const ['?', '#']) {
    final index = remainder.indexOf(marker);
    if (index >= 0) remainder = remainder.substring(0, index);
  }
  // المسارات الفرعية داخل الغرفة تخصّ الغرفة نفسها: `/rooms/x/chat` → `x`.
  final roomId = remainder.split('/').first;
  return roomId.isEmpty ? null : roomId;
}
