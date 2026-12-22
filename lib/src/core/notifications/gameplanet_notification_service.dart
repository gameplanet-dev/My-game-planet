import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../shared/models/app_settings.dart';

final gamePlanetNotificationServiceProvider =
    Provider<GamePlanetNotificationService>((ref) {
      final service = GamePlanetNotificationService();
      ref.onDispose(service.dispose);
      return service;
    });

enum NotificationRegistrationResult {
  enabled,
  permissionDenied,
  tokenUnavailable,
  unauthenticated,
  serverUnavailable,
  cancelled,
}

/// يدير إذن FCM الفعلي وتسجيل كل رمز جهاز لدى Worker.
/// لا يحتفظ التطبيق بأي مفتاح إداري للإرسال؛ الإرسال يتم من الخادم فقط.
class GamePlanetNotificationService {
  static const _endpoint = String.fromEnvironment(
    'NOTIFICATION_ENDPOINT',
    defaultValue: 'https://gameplanet-agora-token.oussamma6767.workers.dev/v1/notifications/device',
  );

  StreamSubscription<String>? _tokenRefreshSubscription;
  int _registrationGeneration = 0;
  AppLanguage _language = AppLanguage.arabic;

  Future<NotificationRegistrationResult> requestAndRegister({
    required String userId,
    required AppLanguage language,
  }) async {
    final generation = ++_registrationGeneration;
    final permission = await _tryReadNotificationSettings();
    if (permission == null) {
      return NotificationRegistrationResult.tokenUnavailable;
    }
    final currentStatus = permission.authorizationStatus;
    final resolvedPermission =
        currentStatus == AuthorizationStatus.authorized ||
            currentStatus == AuthorizationStatus.provisional
        ? permission
        : await FirebaseMessaging.instance.requestPermission(
            alert: true,
            badge: true,
            sound: true,
          );
    if (resolvedPermission.authorizationStatus !=
            AuthorizationStatus.authorized &&
        resolvedPermission.authorizationStatus !=
            AuthorizationStatus.provisional) {
      return NotificationRegistrationResult.permissionDenied;
    }
    return _register(
      userId: userId,
      language: language,
      generation: generation,
    );
  }

  Future<NotificationRegistrationResult> restoreIfEnabled({
    required String userId,
    required AppLanguage language,
    required bool enabled,
  }) async {
    if (!enabled) return NotificationRegistrationResult.permissionDenied;
    final generation = ++_registrationGeneration;
    final settings = await _tryReadNotificationSettings();
    if (settings == null) {
      return NotificationRegistrationResult.tokenUnavailable;
    }
    if (settings.authorizationStatus != AuthorizationStatus.authorized &&
        settings.authorizationStatus != AuthorizationStatus.provisional) {
      return NotificationRegistrationResult.permissionDenied;
    }
    return _register(
      userId: userId,
      language: language,
      generation: generation,
    );
  }

  Future<void> disable() async {
    final generation = ++_registrationGeneration;
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    // محاولة إبلاغ الخادم بتعطيل الجهاز حتى لو فشل، يجب إكمال الخطوات المحلية
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null && token.isNotEmpty) {
        await _sync(
          token: token,
          enabled: false,
          expectedUserId: currentUserId,
          generation: generation,
        );
      }
    } catch (_) {
      // تعطيل الإشعارات محلياً لا ينبغي أن يفشل بسبب انقطاع الخادم.
      // حتى لو فشل _sync (privateDevices لم يُحذف من الخادم)، نتابع التعطيل المحلي
    } finally {
      // ضمان تنفيذ التعطيل المحلي حتى لو فشل _sync
      try {
        await FirebaseMessaging.instance.unsubscribeFromTopic(
          'gameplanet_maintenance',
        );
      } catch (_) {
        // يبقى تعطيل الإشعارات محليًا فعالًا حتى عند فشل مزامنة الموضوع.
      }
      try {
        await FirebaseMessaging.instance.setAutoInitEnabled(false);
      } catch (_) {
        // بعض إصدارات Android قد لا تسمح بتغيير auto-init أثناء الإقلاع.
      }
      await _tokenRefreshSubscription?.cancel();
      _tokenRefreshSubscription = null;
    }
  }

  Future<NotificationRegistrationResult> _register({
    required String userId,
    required AppLanguage language,
    required int generation,
  }) async {
    try {
      await FirebaseMessaging.instance.setAutoInitEnabled(true);
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null || token.isEmpty) {
        return NotificationRegistrationResult.tokenUnavailable;
      }
      if (generation != _registrationGeneration ||
          FirebaseAuth.instance.currentUser?.uid != userId) {
        return NotificationRegistrationResult.cancelled;
      }
      _language = language;
      final synchronized = await _sync(
        token: token,
        enabled: true,
        expectedUserId: userId,
        generation: generation,
      );
      if (synchronized == _NotificationSyncResult.cancelled) {
        return NotificationRegistrationResult.cancelled;
      }
      try {
        await FirebaseMessaging.instance.subscribeToTopic(
          'gameplanet_maintenance',
        );
      } catch (_) {
        // تعتمد شاشة البداية على فحص الحالة أيضًا إذا تعذر اشتراك Push.
      }
      if (synchronized == _NotificationSyncResult.unauthenticated) {
        return NotificationRegistrationResult.unauthenticated;
      }
      if (synchronized != _NotificationSyncResult.success) {
        return NotificationRegistrationResult.serverUnavailable;
      }
      await _tokenRefreshSubscription?.cancel();
      _tokenRefreshSubscription = FirebaseMessaging.instance.onTokenRefresh
          .listen(
            (nextToken) => unawaited(
              _sync(
                token: nextToken,
                enabled: true,
                expectedUserId: userId,
                generation: generation,
              ),
            ),
            onError: (_) {},
          );
      return NotificationRegistrationResult.enabled;
    } on FirebaseException catch (error) {
      if (error.code == 'permission-denied' ||
          error.code == 'messaging/permission-blocked') {
        return NotificationRegistrationResult.permissionDenied;
      }
      return NotificationRegistrationResult.tokenUnavailable;
    } catch (_) {
      return NotificationRegistrationResult.tokenUnavailable;
    }
  }

  Future<NotificationSettings?> _tryReadNotificationSettings() async {
    try {
      return await FirebaseMessaging.instance.getNotificationSettings();
    } catch (_) {
      return null;
    }
  }

  Future<_NotificationSyncResult> _sync({
    required String token,
    required bool enabled,
    required String? expectedUserId,
    required int generation,
  }) async {
    if (generation != _registrationGeneration) {
      return _NotificationSyncResult.cancelled;
    }
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) {
      return _NotificationSyncResult.unauthenticated;
    }
    if (expectedUserId != null && firebaseUser.uid != expectedUserId) {
      return _NotificationSyncResult.cancelled;
    }
    var idToken = await firebaseUser.getIdToken();
    if (idToken == null || idToken.isEmpty) {
      idToken = await firebaseUser.getIdToken(true);
    }
    if (generation != _registrationGeneration ||
        (expectedUserId != null &&
            FirebaseAuth.instance.currentUser?.uid != expectedUserId)) {
      return _NotificationSyncResult.cancelled;
    }
    if (idToken == null || idToken.isEmpty) {
      return _NotificationSyncResult.unauthenticated;
    }
    try {
      final response = await http
          .post(
            Uri.parse(_endpoint),
            headers: {
              'Authorization': 'Bearer $idToken',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'token': token,
              'enabled': enabled,
              'platform': 'android',
              'language': _language.name,
            }),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return _NotificationSyncResult.success;
      }
      if (response.statusCode == 401) {
        // جرب تجديد التوكن مرة واحدة إذا انتهت الجلسة
        final refreshed = await firebaseUser.getIdToken(true);
        if (refreshed != null && refreshed.isNotEmpty && refreshed != idToken) {
          final retry = await http
              .post(
                Uri.parse(_endpoint),
                headers: {
                  'Authorization': 'Bearer $refreshed',
                  'Content-Type': 'application/json',
                },
                body: jsonEncode({
                  'token': token,
                  'enabled': enabled,
                  'platform': 'android',
                  'language': _language.name,
                }),
              )
              .timeout(const Duration(seconds: 20));
          if (retry.statusCode >= 200 && retry.statusCode < 300) {
            return _NotificationSyncResult.success;
          }
          if (retry.statusCode == 401) return _NotificationSyncResult.unauthenticated;
        }
        return _NotificationSyncResult.unauthenticated;
      }
      return _NotificationSyncResult.serverUnavailable;
    } catch (_) {
      return _NotificationSyncResult.serverUnavailable;
    }
  }

  Future<void> dispose() async {
    await _tokenRefreshSubscription?.cancel();
  }
}

enum _NotificationSyncResult {
  success,
  unauthenticated,
  serverUnavailable,
  cancelled,
}

/// عميل محدود لتشغيل حدث يثبته Worker من مستند Firestore. لا يتلقى نص الرسالة
/// ولا معرّف المستلم، لذلك تبقى صلاحية تحديدهما على الخادم.
class NotificationTriggerClient {
  static const _endpoint = String.fromEnvironment(
    'NOTIFICATION_TRIGGER_ENDPOINT',
    defaultValue: 'https://gameplanet-agora-token.oussamma6767.workers.dev/v1/notifications/trigger',
  );

  Future<void> trigger({
    required String type,
    required String parentId,
    required String documentId,
  }) async {
    try {
      var idToken = await FirebaseAuth.instance.currentUser?.getIdToken();
      if (idToken == null || idToken.isEmpty) {
        idToken = await FirebaseAuth.instance.currentUser?.getIdToken(true);
      }
      if (idToken == null || idToken.isEmpty) return;
      final response = await http
          .post(
            Uri.parse(_endpoint),
            headers: {
              'Authorization': 'Bearer $idToken',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'type': type,
              'parentId': parentId,
              'documentId': documentId,
            }),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode == 401) {
        final refreshed = await FirebaseAuth.instance.currentUser?.getIdToken(true);
        if (refreshed != null && refreshed.isNotEmpty && refreshed != idToken) {
          await http
              .post(
                Uri.parse(_endpoint),
                headers: {
                  'Authorization': 'Bearer $refreshed',
                  'Content-Type': 'application/json',
                },
                body: jsonEncode({
                  'type': type,
                  'parentId': parentId,
                  'documentId': documentId,
                }),
              )
              .timeout(const Duration(seconds: 20));
        }
        return;
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw http.ClientException(
          'trigger_failed ${response.statusCode}',
          Uri.parse(_endpoint),
        );
      }
    } catch (error, stack) {
      // ignore: avoid_print
      print('[NotificationTriggerClient] trigger failed: $error\n$stack');
    }
  }
}
