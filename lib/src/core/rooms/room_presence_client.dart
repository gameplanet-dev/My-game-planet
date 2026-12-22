import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class RoomPresenceResponse {
  const RoomPresenceResponse({
    required this.restored,
    required this.restoreVoice,
  });

  final bool restored;
  final bool restoreVoice;
}

class RoomPresenceException implements Exception {
  const RoomPresenceException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// العميل لا يكتب حضور الغرفة مباشرة في Firestore؛ Worker موثّق يملك مهلة
/// فقد الاتصال ويمنع بقاء عضو مكرر بعد غلق التطبيق أو انقطاع الشبكة.
class RoomPresenceClient {
  static const _baseUrl = String.fromEnvironment(
    'ROOM_PRESENCE_ENDPOINT',
    defaultValue: 'https://gameplanet-agora-token.oussamma6767.workers.dev',
  );

  Future<RoomPresenceResponse> connected({
    required String roomId,
    required bool restoreVoice,
  }) async {
    final data = await _post(
      roomId: roomId,
      action: 'connected',
      restoreVoice: restoreVoice,
    );
    return RoomPresenceResponse(
      restored: data['restored'] == true,
      restoreVoice: data['restoreVoice'] == true,
    );
  }

  Future<void> heartbeat({
    required String roomId,
    required bool restoreVoice,
  }) => _post(
        roomId: roomId,
        action: 'heartbeat',
        restoreVoice: restoreVoice,
      );

  Future<void> disconnected({
    required String roomId,
    required bool restoreVoice,
  }) =>
      _post(roomId: roomId, action: 'disconnected', restoreVoice: restoreVoice);

  Future<void> leave({required String roomId}) =>
      _post(roomId: roomId, action: 'leave', restoreVoice: false);

  /// يطلب من الخادم تنظيف غرفة مهجورة بعد فشل الحذف المحلي. آمن أن يُستدعى
  /// دائمًا: الخادم يتحقق من الملكية ومن عدم وجود أعضاء آخرين، وإن كانت
  /// الغرفة غير موجودة أصلًا يعيد النجاح.
  Future<void> cleanupAbandonedRoom({required String roomId}) async {
    const maxAttempts = 3;
    final random = Random();
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      try {
        var token = await _firebaseToken();
        http.Response response = await http
            .post(
              Uri.parse('$_baseUrl/v1/rooms/cleanup-abandoned'),
              headers: {
                'Authorization': 'Bearer $token',
                'Content-Type': 'application/json',
              },
              body: jsonEncode({'roomId': roomId}),
            )
            .timeout(const Duration(seconds: 15));
        if (response.statusCode == 401 && attempt == 0) {
          token = await _firebaseToken(forceRefresh: true);
          response = await http
              .post(
                Uri.parse('$_baseUrl/v1/rooms/cleanup-abandoned'),
                headers: {
                  'Authorization': 'Bearer $token',
                  'Content-Type': 'application/json',
                },
                body: jsonEncode({'roomId': roomId}),
              )
              .timeout(const Duration(seconds: 15));
        }
        // نجاح، أو الغرفة غير موجودة أصلًا: كلاهما مقبول.
        // 409 (ما زال فيها أعضاء) و403 (ليست غرفتك) حالتان نهائيتان لا تُعاد.
        if (response.statusCode >= 200 && response.statusCode < 300) return;
        if (response.statusCode == 409 || response.statusCode == 403) return;
        if (response.statusCode >= 500 && attempt < maxAttempts - 1) {
          await Future<void>.delayed(
            Duration(milliseconds: 350 * (1 << attempt) + random.nextInt(150)),
          );
          continue;
        }
        throw const RoomPresenceException('تعذر تنظيف الغرفة من الخادم.');
      } catch (error) {
        if (error is RoomPresenceException) {
          if (attempt >= maxAttempts - 1) rethrow;
          await Future<void>.delayed(
            Duration(milliseconds: 350 * (1 << attempt) + random.nextInt(150)),
          );
          continue;
        }
        if (attempt >= maxAttempts - 1) {
          throw const RoomPresenceException(
            'تعذر الاتصال بخدمة الغرف. تحقق من الإنترنت ثم حاول مجدداً.',
          );
        }
        await Future<void>.delayed(
          Duration(milliseconds: 350 * (1 << attempt) + random.nextInt(150)),
        );
      }
    }
  }

  Future<String> _firebaseToken({bool forceRefresh = false}) async {
    final user = FirebaseAuth.instance.currentUser;
    var token = await user?.getIdToken(forceRefresh);
    token ??= await user?.getIdToken(true);
    if (token == null || token.isEmpty) {
      throw const RoomPresenceException('انتهت جلسة تسجيل الدخول. سجّل الدخول مجدداً.');
    }
    return token;
  }

  Future<Map<String, dynamic>> _post({
    required String roomId,
    required String action,
    required bool restoreVoice,
  }) async {
    const maxAttempts = 3;
    final random = Random();
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      try {
        final user = FirebaseAuth.instance.currentUser;
        String? token = await user?.getIdToken(false);
        if (token == null || token.isEmpty) token = await user?.getIdToken(true);
        if (token == null || token.isEmpty) {
          throw const RoomPresenceException('انتهت جلسة تسجيل الدخول. سجّل الدخول مجدداً.');
        }
        http.Response response = await http
            .post(
              Uri.parse('$_baseUrl/v1/rooms/presence'),
              headers: {
                'Authorization': 'Bearer $token',
                'Content-Type': 'application/json',
              },
              body: jsonEncode({
                'roomId': roomId,
                'action': action,
                'restoreVoice': restoreVoice,
              }),
            )
            .timeout(const Duration(seconds: 10));
        if (response.statusCode == 401 && attempt == 0) {
          final refreshed = await user?.getIdToken(true);
          if (refreshed != null && refreshed.isNotEmpty && refreshed != token) {
            token = refreshed;
            response = await http
                .post(
                  Uri.parse('$_baseUrl/v1/rooms/presence'),
                  headers: {
                    'Authorization': 'Bearer $token',
                    'Content-Type': 'application/json',
                  },
                  body: jsonEncode({
                    'roomId': roomId,
                    'action': action,
                    'restoreVoice': restoreVoice,
                  }),
                )
                .timeout(const Duration(seconds: 10));
          }
        }
        if (response.statusCode >= 200 && response.statusCode < 300) {
          if (response.body.trim().isEmpty) return const {};
          try {
            final decoded = jsonDecode(response.body);
            return decoded is Map<String, dynamic> ? decoded : const {};
          } catch (_) {
            return const {};
          }
        }
        if (response.statusCode >= 500 && response.statusCode < 600 && attempt < maxAttempts - 1) {
          await Future<void>.delayed(Duration(milliseconds: 350 * (1 << attempt) + random.nextInt(150)));
          continue;
        }
        throw const RoomPresenceException('تعذر مزامنة حضور الغرفة. حاول مرة أخرى.');
      } catch (error) {
        if (error is RoomPresenceException) {
          if (error.message.contains('انتهت جلسة')) rethrow;
          if (attempt >= maxAttempts - 1) rethrow;
          await Future<void>.delayed(Duration(milliseconds: 350 * (1 << attempt) + random.nextInt(150)));
          continue;
        }
        if (attempt >= maxAttempts - 1) {
          throw const RoomPresenceException('تعذر الاتصال بخدمة حضور الغرفة. تحقق من الإنترنت ثم حاول مجدداً.');
        }
        await Future<void>.delayed(Duration(milliseconds: 350 * (1 << attempt) + random.nextInt(150)));
      }
    }
    throw const RoomPresenceException('تعذر مزامنة حضور الغرفة. حاول مرة أخرى.');
  }
}
