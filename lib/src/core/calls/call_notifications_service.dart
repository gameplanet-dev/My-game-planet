import 'dart:async';
import 'dart:convert';
import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/firebase/firebase_runtime.dart';
import '../../core/l10n/app_strings.dart';

const String kCallsNotificationChannelId = 'gameplanet_calls_v2';
const String kCallActionAccept = 'call_accept';
const String kCallActionReject = 'call_reject';
const String kCallActionRejectReply = 'call_reject_reply';
const String _kPendingCallActionKey = 'gameplanet.pending_call_action';
const String _kPreferredLanguageKey = 'gameplanet.language';

class PendingCallAction {
  const PendingCallAction({
    required this.callId,
    required this.callerId,
    required this.callerDisplayName,
    required this.actionType,
  });

  final String callId;
  final String callerId;
  final String callerDisplayName;
  final String actionType; // 'open' | 'accept' | 'reply'

  Map<String, dynamic> toJson() => {
    'callId': callId,
    'callerId': callerId,
    'callerDisplayName': callerDisplayName,
    'actionType': actionType,
  };

  factory PendingCallAction.fromJson(Map<String, dynamic> json) =>
      PendingCallAction(
        callId: (json['callId'] as String?) ?? '',
        callerId: (json['callerId'] as String?) ?? '',
        callerDisplayName: (json['callerDisplayName'] as String?) ?? 'مستخدم',
        actionType: (json['actionType'] as String?) ?? 'open',
      );
}

int callNotificationIdFor(String callId) {
  var hash = 2166136261;
  for (final codeUnit in callId.codeUnits) {
    hash ^= codeUnit;
    hash = (hash * 16777619) & 0x7fffffff;
  }
  return hash == 0 ? 771234 : hash;
}

String normalizeCallLanguageCode(String? raw) {
  return switch (raw?.trim().toLowerCase()) {
    'english' || 'en' => 'en',
    'french' || 'fr' => 'fr',
    'spanish' || 'es' => 'es',
    _ => 'ar',
  };
}

@pragma('vm:entry-point')
void onDidReceiveBackgroundCallNotificationResponse(
  NotificationResponse response,
) {
  unawaited(CallNotificationsService.handleNotificationResponseInBackground(response));
}

/// خدمة إشعارات المكالمات الصوتية الخاصة المتوافقة مع سياسات Google Play.
///
/// تستخدم إشعار Heads-up قياسي عالي الأهمية على قناة `gameplanet_calls` مع
/// نغمة رنين وثلاثة أزرار إجراءات (قبول / رفض / رفض مع إرسال رسالة)، بدون أي
/// طلب لصلاحيات `USE_FULL_SCREEN_INTENT` أو `SYSTEM_ALERT_WINDOW`.
class CallNotificationsService {
  CallNotificationsService._();

  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _initialized = false;
  static final StreamController<PendingCallAction> _actionController =
      StreamController<PendingCallAction>.broadcast();

  static Stream<PendingCallAction> get onAction => _actionController.stream;

  static Future<void> initialize({bool handleActionsInForeground = true}) async {
    if (_initialized) return;
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidInit);
    await _plugin.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: handleActionsInForeground
          ? _onForegroundNotificationResponse
          : null,
      onDidReceiveBackgroundNotificationResponse:
          onDidReceiveBackgroundCallNotificationResponse,
    );
    await _ensureAndroidChannel();
    _initialized = true;
  }

  static Future<void> _ensureAndroidChannel({String? languageCode}) async {
    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (android == null) return;
    final s = AppStrings.forLanguageCode(languageCode ?? 'ar');
    final channel = AndroidNotificationChannel(
      kCallsNotificationChannelId,
      s.text('مكالمات GamePlanet الصوتية'),
      description: s.text('المكالمات الصوتية الخاصة الواردة من لاعبي GamePlanet'),
      importance: Importance.max,
      playSound: true,
      sound: const RawResourceAndroidNotificationSound('call_ringtone'),
      enableVibration: true,
      enableLights: true,
      audioAttributesUsage: AudioAttributesUsage.notificationRingtone,
    );
    await android.createNotificationChannel(channel);
  }

  static Future<String> _resolveSavedLanguageCode([String? hint]) async {
    if (hint != null && hint.trim().isNotEmpty) {
      return normalizeCallLanguageCode(hint);
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kPreferredLanguageKey);
      return normalizeCallLanguageCode(raw);
    } catch (_) {
      return 'ar';
    }
  }

  /// يعرض إشعار المكالمة الواردة خارج التطبيق بأزرار «قبول» و«رفض» و«رفض مع إرسال رسالة».
  static Future<void> showIncomingCallNotification({
    required String callId,
    required String callerId,
    required String callerDisplayName,
    String? recipientLanguageHint,
  }) async {
    if (callId.isEmpty || callerId.isEmpty) return;
    final langCode = await _resolveSavedLanguageCode(recipientLanguageHint);
    await initialize(handleActionsInForeground: false);
    await _ensureAndroidChannel(languageCode: langCode);

    final s = AppStrings.forLanguageCode(langCode);
    final safeName = callerDisplayName.trim().isEmpty
        ? 'مستخدم'
        : callerDisplayName.trim();
    final title = s.text('{name} يتصل بك', {'name': safeName});
    final body = s.text('مكالمة صوتية خاصة واردة في GamePlanet');

    final payload = jsonEncode({
      'callId': callId,
      'callerId': callerId,
      'callerDisplayName': safeName,
    });

    final androidDetails = AndroidNotificationDetails(
      kCallsNotificationChannelId,
      s.text('مكالمات GamePlanet الصوتية'),
      channelDescription: s.text(
        'المكالمات الصوتية الخاصة الواردة من لاعبي GamePlanet',
      ),
      importance: Importance.max,
      priority: Priority.max,
      category: AndroidNotificationCategory.call,
      ongoing: true,
      autoCancel: true,
      timeoutAfter: 45000,
      playSound: true,
      sound: const RawResourceAndroidNotificationSound('call_ringtone'),
      audioAttributesUsage: AudioAttributesUsage.notificationRingtone,
      enableVibration: true,
      actions: <AndroidNotificationAction>[
        AndroidNotificationAction(
          kCallActionReject,
          s.text('رفض'),
          titleColor: const Color(0xFFEF5350),
          showsUserInterface: false,
          cancelNotification: true,
        ),
        AndroidNotificationAction(
          kCallActionAccept,
          s.text('قبول'),
          titleColor: const Color(0xFF4CAF50),
          showsUserInterface: true,
          cancelNotification: true,
        ),
        AndroidNotificationAction(
          kCallActionRejectReply,
          s.text('رفض مع إرسال رسالة'),
          showsUserInterface: true,
          cancelNotification: true,
        ),
      ],
    );

    await _plugin.show(
      id: callNotificationIdFor(callId),
      title: title,
      body: body,
      notificationDetails: NotificationDetails(android: androidDetails),
      payload: payload,
    );
  }

  static Future<void> cancelIncomingCallNotification(String callId) async {
    if (callId.isEmpty) return;
    try {
      await initialize(handleActionsInForeground: false);
      await _plugin.cancel(id: callNotificationIdFor(callId));
    } catch (_) {}
  }

  static Future<PendingCallAction?> consumePendingLaunchAction() async {
    try {
      await initialize();
      final launchDetails = await _plugin.getNotificationAppLaunchDetails();
      if (launchDetails != null &&
          launchDetails.didNotificationLaunchApp &&
          launchDetails.notificationResponse != null) {
        final parsed = _parseAction(launchDetails.notificationResponse!);
        if (parsed != null) return parsed;
      }
    } catch (_) {}

    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_kPendingCallActionKey);
      if (raw == null || raw.isEmpty) return null;
      await prefs.remove(_kPendingCallActionKey);
      final map = jsonDecode(raw);
      if (map is Map<String, dynamic>) {
        final action = PendingCallAction.fromJson(map);
        if (action.callId.isNotEmpty) return action;
      }
    } catch (_) {}
    return null;
  }

  static void _onForegroundNotificationResponse(NotificationResponse response) {
    final parsed = _parseAction(response);
    if (parsed == null) return;
    if (response.actionId == kCallActionReject) {
      unawaited(handleNotificationResponseInBackground(response));
      return;
    }
    _actionController.add(parsed);
  }

  @pragma('vm:entry-point')
  static Future<void> handleNotificationResponseInBackground(
    NotificationResponse response,
  ) async {
    final parsed = _parseAction(response);
    if (parsed == null) return;
    await cancelIncomingCallNotification(parsed.callId);

    if (response.actionId == kCallActionReject) {
      try {
        await initializeFirebase();
        final currentUid = FirebaseAuth.instance.currentUser?.uid;
        if (currentUid != null && currentUid.isNotEmpty) {
          await FirebaseFirestore.instance
              .collection('voiceCalls')
              .doc(parsed.callId)
              .update({
                'status': 'rejected',
                'endedAt': FieldValue.serverTimestamp(),
                'updatedAt': FieldValue.serverTimestamp(),
              });
        }
      } catch (_) {}
      return;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _kPendingCallActionKey,
        jsonEncode(parsed.toJson()),
      );
    } catch (_) {}
  }

  static PendingCallAction? _parseAction(NotificationResponse response) {
    final rawPayload = response.payload;
    if (rawPayload == null || rawPayload.trim().isEmpty) return null;
    try {
      final decoded = jsonDecode(rawPayload);
      if (decoded is! Map<String, dynamic>) return null;
      final callId = (decoded['callId'] as String?) ?? '';
      final callerId = (decoded['callerId'] as String?) ?? '';
      final callerDisplayName =
          (decoded['callerDisplayName'] as String?) ?? 'مستخدم';
      if (callId.isEmpty || callerId.isEmpty) return null;
      final actionType = switch (response.actionId) {
        kCallActionAccept => 'accept',
        kCallActionRejectReply => 'reply',
        kCallActionReject => 'reject',
        _ => 'open',
      };
      return PendingCallAction(
        callId: callId,
        callerId: callerId,
        callerDisplayName: callerDisplayName,
        actionType: actionType,
      );
    } catch (_) {
      return null;
    }
  }
}
