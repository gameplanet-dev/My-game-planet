import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class AgoraVoiceCredentials {
  const AgoraVoiceCredentials({
    required this.appId,
    required this.channelId,
    required this.uid,
    required this.token,
    this.canPublish = true,
  });

  final String appId;
  final String channelId;
  final int uid;
  final String token;
  final bool canPublish;
}

class _CachedCredentials {
  const _CachedCredentials({
    required this.credentials,
    required this.expiresAt,
  });

  final AgoraVoiceCredentials credentials;
  final DateTime expiresAt;

  bool get isValid => DateTime.now().isBefore(expiresAt);
}

/// يطلب رمزاً قصير العمر من خادم GamePlanet بعد إرسال جلسة Firebase الحالية.
/// رابط الخادم يُمرر وقت البناء فقط ولا يحتوي التطبيق على شهادة Agora.
class AgoraTokenClient {
  AgoraTokenClient({http.Client? client, this.tokenProvider})
    : _client = client ?? http.Client();

  static const endpoint = String.fromEnvironment(
    'AGORA_TOKEN_ENDPOINT',
    defaultValue: 'https://gameplanet-agora-token.oussamma6767.workers.dev/v1/agora/token',
  );
  final http.Client _client;
  final Future<String?> Function([bool forceRefresh])? tokenProvider;
  final Map<String, _CachedCredentials> _credentialsCache = {};

  Future<AgoraVoiceCredentials> requestForRoom(
    String roomId, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final cached = _credentialsCache[roomId];
      if (cached != null && cached.isValid) {
        return cached.credentials;
      }
    }
    if (endpoint.trim().isEmpty) {
      throw StateError('AGORA_TOKEN_ENDPOINT is not configured');
    }
    Uri? uri;
    try {
      uri = Uri.parse(endpoint);
    } catch (_) {
      throw StateError('AGORA_TOKEN_ENDPOINT is not a valid URI');
    }
    if (uri.scheme != 'https' || uri.host.isEmpty) {
      throw StateError('AGORA_TOKEN_ENDPOINT must be a valid https URL');
    }
    String? idToken;
    final customProvider = tokenProvider;
    if (customProvider != null) {
      idToken = await customProvider(false);
    } else {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw StateError('يجب تسجيل الدخول قبل فتح المحادثة الصوتية.');
      }
      idToken = await user.getIdToken(false);
    }
    if (idToken == null || idToken.isEmpty) {
      throw StateError('تعذر التحقق من جلسة المستخدم الصوتية.');
    }
    http.Response? response;
    for (int attempt = 0; attempt < 3; attempt++) {
      try {
        response = await _client
            .post(
              uri,
              headers: {
                'Authorization': 'Bearer $idToken',
                'Content-Type': 'application/json',
              },
              body: jsonEncode({'roomId': roomId}),
            )
            .timeout(const Duration(seconds: 15));
        if (response.statusCode == 401 && attempt < 2) {
          final refreshedToken = customProvider != null
              ? await customProvider(true)
              : await FirebaseAuth.instance.currentUser?.getIdToken(true);
          if (refreshedToken != null && refreshedToken.isNotEmpty) {
            idToken = refreshedToken;
            continue;
          }
        }
        // في حال انضمام المستخدم للتو على شبكة بطيئة وتأخر مزامنة العضوية لثانية
        if (response.statusCode == 403 && attempt < 2) {
          await Future.delayed(const Duration(milliseconds: 800));
          continue;
        }
        if (response.statusCode == 200) {
          break;
        }
      } catch (_) {
        if (attempt == 2) rethrow;
        await Future.delayed(Duration(milliseconds: 600 * (attempt + 1)));
      }
    }
    if (response == null || response.statusCode != 200) {
      throw StateError(
        _authorizationFailureMessage(response ?? http.Response('', 504)),
      );
    }
    Map<String, dynamic> data;
    try {
      data = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw StateError('Invalid server response: malformed JSON');
    }
    final appId = data['appId'] as String? ?? '';
    final channelId = data['channelId'] as String? ?? '';
    final token = data['token'] as String? ?? '';
    final uid = data['uid'] as int?;
    if (appId.isEmpty || channelId.isEmpty || token.isEmpty || uid == null) {
      throw StateError('استجاب خادم الصوت ببيانات غير صالحة.');
    }
    final expiresAtSeconds = data['expiresAt'] as int?;
    final expiryTime = expiresAtSeconds != null
        ? DateTime.fromMillisecondsSinceEpoch(expiresAtSeconds * 1000)
              .subtract(const Duration(seconds: 30))
        : DateTime.now().add(const Duration(seconds: 60));

    final credentials = AgoraVoiceCredentials(
      appId: appId,
      channelId: channelId,
      uid: uid,
      token: token,
      canPublish: data['canPublish'] as bool? ?? false,
    );
    _credentialsCache[roomId] = _CachedCredentials(
      credentials: credentials,
      expiresAt: expiryTime,
    );
    return credentials;
  }

  void clearCache([String? roomId]) {
    if (roomId != null) {
      _credentialsCache.remove(roomId);
    } else {
      _credentialsCache.clear();
    }
  }

  void dispose() {
    clearCache();
    _client.close();
  }

  String _authorizationFailureMessage(http.Response response) {
    String? error;
    try {
      error =
          (jsonDecode(response.body) as Map<String, dynamic>)['error']
              as String?;
    } catch (_) {
      error = null;
    }
    return switch (error) {
      'rate_limited' =>
        'محاولات متكررة سريعة. انتظر ثوانٍ معدودة ثم حاول مجدداً.',
      'unauthenticated' => 'انتهت جلسة تسجيل الدخول. سجّل الدخول مجدداً.',
      'room_membership_required' =>
        'يجب الانضمام إلى الغرفة أولاً قبل فتح المحادثة الصوتية.',
      'server_not_configured' => 'خادم الصوت لم يكتمل إعداده بعد.',
      'invalid_room' => 'تعذر التحقق من الغرفة المطلوبة.',
      _ => 'تعذر الحصول على إذن الصوت لهذه الغرفة.',
    };
  }
}
