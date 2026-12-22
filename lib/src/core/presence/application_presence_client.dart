import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

/// نبضات حضور الحساب تمر بالخادم؛ لا يكتب العميل حالة الأصدقاء مباشرة في
/// Firestore ولا يملك مفتاحاً إدارياً.
class ApplicationPresenceException implements Exception {
  const ApplicationPresenceException(this.message);
  final String message;
  @override
  String toString() => message;
}

class ApplicationPresenceClient {
  static const _baseUrl = String.fromEnvironment(
    'APPLICATION_PRESENCE_ENDPOINT',
    defaultValue: 'https://gameplanet-agora-token.oussamma6767.workers.dev',
  );

  Future<void> connected({
    String? activeRoomId,
    bool clearActiveRoom = false,
  }) => _post(
    'connected',
    activeRoomId: activeRoomId,
    clearActiveRoom: clearActiveRoom,
  );
  Future<void> heartbeat({
    String? activeRoomId,
    bool clearActiveRoom = false,
  }) => _post(
    'heartbeat',
    activeRoomId: activeRoomId,
    clearActiveRoom: clearActiveRoom,
  );
  Future<void> disconnected() => _post('disconnected', clearActiveRoom: true);

  Future<void> _post(
    String action, {
    String? activeRoomId,
    bool clearActiveRoom = false,
  }) async {
    const maxAttempts = 3;
    final random = Random();
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      try {
        final user = FirebaseAuth.instance.currentUser;
        String? token = await user?.getIdToken(false);
        if (token == null || token.isEmpty) {
          token = await user?.getIdToken(true);
        }
        if (token == null || token.isEmpty) {
          throw const ApplicationPresenceException('انتهت جلسة تسجيل الدخول. سجّل الدخول مجدداً.');
        }
        http.Response response = await http
            .post(
              Uri.parse('$_baseUrl/v1/app/presence'),
              headers: {
                'Authorization': 'Bearer $token',
                'Content-Type': 'application/json',
              },
              body: jsonEncode({
                'action': action,
                if (activeRoomId case final String roomId) 'activeRoomId': roomId,
                if (clearActiveRoom) 'clearActiveRoom': true,
              }),
            )
            .timeout(const Duration(seconds: 10));
        if (response.statusCode == 401 && attempt == 0) {
          final refreshed = await user?.getIdToken(true);
          if (refreshed != null && refreshed.isNotEmpty && refreshed != token) {
            token = refreshed;
            response = await http
                .post(
                  Uri.parse('$_baseUrl/v1/app/presence'),
                  headers: {
                    'Authorization': 'Bearer $token',
                    'Content-Type': 'application/json',
                  },
                  body: jsonEncode({
                    'action': action,
                    if (activeRoomId case final String roomId) 'activeRoomId': roomId,
                    if (clearActiveRoom) 'clearActiveRoom': true,
                  }),
                )
                .timeout(const Duration(seconds: 10));
          }
        }
        if (response.statusCode >= 200 && response.statusCode < 300) return;
        // أخطاء 5xx قابلة لإعادة المحاولة
        if (response.statusCode >= 500 && response.statusCode < 600 && attempt < maxAttempts - 1) {
          await Future<void>.delayed(Duration(milliseconds: 300 * (1 << attempt) + random.nextInt(150)));
          continue;
        }
        // رسالة قابلة للترجمة عبر AppStrings.errorText في الواجهة
        throw const ApplicationPresenceException('تعذر مزامنة حالة الحضور. حاول مرة أخرى.');
      } catch (error) {
        if (error is ApplicationPresenceException) {
          // مصادقة لا يُعاد محاولتها
          if (error.message.contains('انتهت جلسة')) rethrow;
          if (attempt >= maxAttempts - 1) rethrow;
          await Future<void>.delayed(Duration(milliseconds: 300 * (1 << attempt) + random.nextInt(150)));
          continue;
        }
        if (attempt >= maxAttempts - 1) {
          throw const ApplicationPresenceException('تعذر الاتصال بخدمة الحضور. تحقق من الإنترنت ثم حاول مجدداً.');
        }
        await Future<void>.delayed(Duration(milliseconds: 300 * (1 << attempt) + random.nextInt(150)));
      }
    }
  }
}
