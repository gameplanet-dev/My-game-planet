import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../../shared/models/app_user.dart';
import '../../shared/models/room.dart';

enum PasswordRoomJoinStatus {
  joined,
  incorrectPassword,
  attemptLimit,
  /// الغرفة كلها تحت ضغط محاولات (سقف الغرفة) — ليس بالضرورة خطأ هذا اللاعب،
  /// فالرسالة تختلف: «الغرفة مزدحمة بالمحاولات» لا «تجاوزتَ الحدّ».
  roomAttemptLimit,
  unavailable,
  blocked,
  banned,
  ownerFriendsOnly,
  notFound,
  roomFull,
}

class PasswordRoomJoinResponse {
  const PasswordRoomJoinResponse(this.status, {this.attemptsRemaining});

  final PasswordRoomJoinStatus status;
  final int? attemptsRemaining;
}

/// يحوّل رمز الخادم إلى حالة العميل. **دالة خالصة عامة** لتُختبَر مباشرة:
/// الخلط بين `password_attempt_limit` و`room_attempt_limit` عطل رسالة لا
/// عطل وظيفة — اللاعب يُتَّهم بتجاوز حدّه وهو لم يجرّب، والاختبار هو ما يمنعه.
///
/// لا تُدرج الحالات المُلتبسة في `default` واحد: كل سبب يستحق رسالته.
PasswordRoomJoinStatus mapPasswordRoomJoinStatus(String? code) {
  return switch (code) {
    // `alreadyMember` نجاح: العضو موجود أصلاً، وهي الحالة النهائية المطلوبة.
    'joined' || 'alreadyMember' => PasswordRoomJoinStatus.joined,
    // «أنت» تجاوزتَ حدّك (٣ محاولات كل ٨ دقائق).
    'incorrect_password' => PasswordRoomJoinStatus.incorrectPassword,
    'password_attempt_limit' => PasswordRoomJoinStatus.attemptLimit,
    // «الغرفة» مزدحمة بمحاولات كثيرة (سقف ٣٠) — قد لا يكون للاعب ذنب فيه.
    'room_attempt_limit' => PasswordRoomJoinStatus.roomAttemptLimit,
    'blockedByOwner' || 'blocked' => PasswordRoomJoinStatus.blocked,
    'banned' => PasswordRoomJoinStatus.banned,
    'ownerFriendsOnly' => PasswordRoomJoinStatus.ownerFriendsOnly,
    'notFound' => PasswordRoomJoinStatus.notFound,
    'room_full' => PasswordRoomJoinStatus.roomFull,
    _ => PasswordRoomJoinStatus.unavailable,
  };
}

/// لا يخزن هذا العميل كلمة المرور؛ يرسلها مرة واحدة عبر HTTPS إلى Worker
/// الموثق، وهو وحده يفحص الـ PBKDF2 ويكتب العضوية.
class RoomPasswordClient {
  /// [httpClient] عميل HTTP يملكه **المستدعي** ويُغلقه هو.
  ///
  /// **ولماذا اختياري و`null` هو الافتراضي:** معظم مواضع الاستدعاء تنشئ
  /// `RoomPasswordClient()` لعملية واحدة ثم تنساه، ولو ملك العميل نفسه عميلَ
  /// HTTP لَما أغلقه أحد — أي أن الإصلاح نفسه يصير تسريباً. فحين لا يُمرَّر
  /// عميل تُستعمل `http.post` العليا، وهي تفتح اتصالاً وتُغلقه في الطلب نفسه
  /// فلا يبقى مورد مفتوح.
  ///
  /// وأما من يملك عميلاً طويل العمر — كنافذة إدخال كلمة المرور — فيمرّره
  /// ليُعاد استعمال الاتصال نفسه بدل مصافحة TLS جديدة مع كل محاولة.
  RoomPasswordClient({http.Client? httpClient}) : _client = httpClient;

  final http.Client? _client;

  static const _baseUrl = String.fromEnvironment(
    'ROOM_PASSWORD_ENDPOINT',
    defaultValue: 'https://gameplanet-agora-token.oussamma6767.workers.dev',
  );

  Future<Room> create({
    required AppUser owner,
    required String name,
    required String topic,
    required RoomTableType type,
    required String password,
  }) async {
    late final Map<String, dynamic> response;
    try {
      response = await _post('/v1/rooms/password/create', {
        'name': name.trim(),
        'topic': topic.trim(),
        'type': type.name,
        'password': password,
      });
    } on _PasswordRoomApiException {
      throw StateError('تعذر إنشاء الغرفة الخاصة بكلمة مرور.');
    }
    final room = response['room'];
    if (room is! Map) throw StateError('تعذر إنشاء الغرفة الخاصة بكلمة مرور.');
    final roomId = room['id'] as String?;
    final createdAt = _parseCreatedAt(room['createdAt']);
    if (roomId == null || createdAt == null) {
      throw StateError('استجاب خادم الغرف ببيانات غير صالحة.');
    }
    return Room(
      id: roomId,
      name: room['name'] as String? ?? name.trim(),
      ownerId: room['ownerId'] as String? ?? owner.id,
      ownerDisplayName: room['ownerDisplayName'] as String? ?? owner.displayName,
      topic: room['topic'] as String? ?? topic.trim(),
      privacy: RoomPrivacy.private,
      requiresKnock: false,
      accessMode: RoomAccessMode.password,
      type: type,
      memberCount: room['memberCount'] as int? ?? 1,
      members: [
        RoomMember(
          userId: owner.id,
          displayName: owner.displayName,
          handle: owner.handle,
          role: RoomMemberRole.owner,
          joinedAt: createdAt.toUtc(),
        ),
      ],
      createdAt: createdAt.toUtc(),
    );
  }

  PasswordRoomJoinStatus _mapJoinStatus(String? code) => mapPasswordRoomJoinStatus(code);

  Future<PasswordRoomJoinResponse> join({
    required String roomId,
    required String password,
  }) async {
    try {
      final response = await _post('/v1/rooms/password/join', {
        'roomId': roomId,
        'password': password,
      });
      // حتى مع 200 قد يعيد الخادم حالة حظر/حظر نهائي؛ لا نتجاهلها
      final status = response['status'] as String?;
      final errorCode = response['error'] as String?;
      final mapped = _mapJoinStatus(status ?? errorCode);
      // إذا كانت الحالة محظورة/ممنوعة حتى مع 200 يجب إرجاعها لا joined
      if (mapped != PasswordRoomJoinStatus.unavailable || status == 'joined' || status == 'alreadyMember') {
        final remaining = response['attemptsRemaining'];
        return PasswordRoomJoinResponse(mapped, attemptsRemaining: remaining is int ? remaining : null);
      }
      // fallback unavailable
      return const PasswordRoomJoinResponse(PasswordRoomJoinStatus.unavailable);
    } on _PasswordRoomApiException catch (error) {
      final remaining = error.body['attemptsRemaining'];
      return PasswordRoomJoinResponse(
        _mapJoinStatus(error.code),
        attemptsRemaining: remaining is int ? remaining : null,
      );
    }
  }

  Future<void> configureExistingRoom({
    required String roomId,
    required String password,
  }) async {
    try {
      await _post('/v1/rooms/password/configure', {
        'roomId': roomId,
        'password': password,
      });
    } on _PasswordRoomApiException {
      throw StateError('تعذر إنشاء الغرفة الخاصة بكلمة مرور.');
    }
  }

  /// يلغي حماية كلمة المرور ويعيد الغرفة عامة.
  /// يمرّ عبر Worker لأن قواعد Firestore لا تسمح للمالك بتغيير accessMode
  /// في تحديث عادي، فيمنع التحويل password→public مباشرة من العميل.
  Future<void> unlockPasswordRoom({required String roomId}) async {
    try {
      await _post('/v1/rooms/password/unlock', {'roomId': roomId});
    } on _PasswordRoomApiException {
      throw StateError('تعذر إلغاء حماية كلمة المرور عن الغرفة.');
    }
  }

  /// يرسل الطلب عبر العميل المُمرَّر إن وُجد، وإلا عبر `http.post` العليا.
  Future<http.Response> _send(
    Uri uri, {
    required Map<String, String> headers,
    required String body,
  }) {
    final client = _client;
    if (client == null) {
      return http.post(uri, headers: headers, body: body);
    }
    return client.post(uri, headers: headers, body: body);
  }

  DateTime? _parseCreatedAt(dynamic raw) {
    if (raw == null) return null;
    if (raw is String) return DateTime.tryParse(raw);
    if (raw is int) return DateTime.fromMillisecondsSinceEpoch(raw);
    if (raw is double) return DateTime.fromMillisecondsSinceEpoch(raw.toInt());
    if (raw is Map) {
      // Firestore REST: {timestampValue: "2024-...Z"} أو {seconds, nanos}
      if (raw['timestampValue'] is String) {
        return DateTime.tryParse(raw['timestampValue'] as String);
      }
      final seconds = raw['seconds'] ?? raw['_seconds'];
      if (seconds != null) {
        final sec = seconds is int ? seconds : int.tryParse('$seconds');
        if (sec != null) {
          final nanos = raw['nanos'] ?? raw['_nanoseconds'] ?? 0;
          final nanoInt = nanos is int ? nanos : int.tryParse('$nanos') ?? 0;
          return DateTime.fromMillisecondsSinceEpoch(sec * 1000 + nanoInt ~/ 1000000, isUtc: true);
        }
      }
      // قد تكون قيمة مغلفة مثل {"stringValue": "..."} نادراً
      for (final v in raw.values) {
        if (v is String) {
          final parsed = DateTime.tryParse(v);
          if (parsed != null) return parsed;
        }
      }
    }
    return null;
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, Object?> body,
  ) async {
    final user = FirebaseAuth.instance.currentUser;
    String? idToken = await user?.getIdToken(false);
    if (idToken == null || idToken.isEmpty) {
      idToken = await user?.getIdToken(true);
    }
    if (idToken == null || idToken.isEmpty) {
      throw StateError('انتهت جلسة تسجيل الدخول. سجّل الدخول ثم حاول مجدداً.');
    }
    try {
      http.Response response = await _send(
        Uri.parse('$_baseUrl$path'),
        headers: {
          'Authorization': 'Bearer $idToken',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(body),
      ).timeout(const Duration(seconds: 25));
      // fallback تحديث التوكن عند 401
      if (response.statusCode == 401) {
        final refreshed = await user?.getIdToken(true);
        if (refreshed != null && refreshed.isNotEmpty && refreshed != idToken) {
          idToken = refreshed;
          response = await _send(
            Uri.parse('$_baseUrl$path'),
            headers: {
              'Authorization': 'Bearer $idToken',
              'Content-Type': 'application/json',
            },
            body: jsonEncode(body),
          ).timeout(const Duration(seconds: 25));
        }
      }
      // معالجة 204 فارغة بدون jsonDecode
      if (response.statusCode == 204 || response.body.trim().isEmpty) {
        if (response.statusCode >= 200 && response.statusCode < 300) return const {};
        throw _PasswordRoomApiException('unknown', const {});
      }
      Map<String, dynamic> data;
      try {
        final decoded = jsonDecode(response.body);
        data = decoded is Map<String, dynamic> ? decoded : const {};
      } catch (_) {
        data = const {};
      }
      if (response.statusCode >= 200 && response.statusCode < 300) return data;
      throw _PasswordRoomApiException(data['error'] as String? ?? 'unknown', data);
    } catch (error) {
      if (error is StateError || error is _PasswordRoomApiException) rethrow;
      throw StateError('تعذر الاتصال بخدمة الغرف حالياً. تحقق من اتصال الإنترنت ثم حاول مجدداً.');
    }
  }
}

class _PasswordRoomApiException implements Exception {
  const _PasswordRoomApiException(this.code, this.body);

  final String code;
  final Map<String, dynamic> body;
}
