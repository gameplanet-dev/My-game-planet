import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

final voiceMessageClientProvider = Provider<VoiceMessageClient>((ref) {
  final client = VoiceMessageClient();
  ref.onDispose(client.dispose);
  return client;
});

class VoiceMessageUploadResult {
  const VoiceMessageUploadResult({
    required this.id,
    required this.url,
    required this.durationMs,
  });

  final String id;
  final String url;
  final int durationMs;
}

class VoiceMessageClient {
  VoiceMessageClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// يُغلق العميل الذي أنشأه هذا الكائن. ولا يُغلَق عميل يملكه المستدعي.
  void dispose() {
    _client.close();
  }

  static const String endpoint = String.fromEnvironment(
    'VOICE_MESSAGE_ENDPOINT',
    defaultValue:
        'https://gameplanet-agora-token.oussamma6767.workers.dev/v1/voice-messages/upload',
  );

  /// أقصى انتظار لرفع رسالة صوتية.
  ///
  /// **ولماذا لا يُترك بلا حدّ:** الطلب يحمل الصوت كاملاً بـbase64، فيكبر
  /// الجسم أربعة أثلاث حجمه. وعلى شبكة ضعيفة قد يتعلّق الطلب دقائق، وواجهة
  /// الشات تبقى في حالة «جارٍ الإرسال» بلا نهاية — واللاعب الكفيف يسمع
  /// «جارٍ الإرسال» ولا شيء بعده. والثلاثون ثانية أطول من رفع عادي بكثير،
  /// وأقصر من صبر أي أحد على شاشة لا تتغيّر.
  static const Duration uploadTimeout = Duration(seconds: 30);

  Future<VoiceMessageUploadResult> upload({
    required String messageId,
    required String recipientId,
    required List<int> audioBytes,
    required int durationMs,
    String mimeType = 'audio/m4a',
  }) async {
    var token = await FirebaseAuth.instance.currentUser?.getIdToken();
    if (token == null || token.isEmpty) {
      throw StateError('يجب تسجيل الدخول لرفع الرسالة الصوتية.');
    }

    final payload = jsonEncode({
      'id': messageId,
      'recipientId': recipientId,
      'audioBase64': base64Encode(audioBytes),
      'mimeType': mimeType,
      'durationMs': durationMs,
    });

    final uri = Uri.parse(endpoint);
    http.Response response = await _post(uri, token, payload);

    // **التوكن ينتهي في منتصف الجلسة.** الرسالة الصوتية تُسجَّل ثم تُرفَع بعد
    // ثوانٍ أو دقائق، وقد يكون التوكن انتهى في الأثناء — فيصل 401 ويُفقد
    // التسجيل كله بعد أن أدّى اللاعب دوره. فتحديث واحد وإعادة محاولة واحدة
    // يُنجز العمل بدل إظهار «تعذر رفع الرسالة الصوتية» بلا سبب مفهوم.
    if (response.statusCode == 401) {
      final refreshed = await FirebaseAuth.instance.currentUser?.getIdToken(true);
      if (refreshed != null && refreshed.isNotEmpty && refreshed != token) {
        token = refreshed;
        response = await _post(uri, token, payload);
      }
    }

    if (response.statusCode != 200) {
      throw StateError('تعذر رفع الرسالة الصوتية إلى الخادم (رمز ${response.statusCode}).');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    if (data['ok'] != true) {
      throw StateError('تعذر إتمام رفع الرسالة الصوتية.');
    }

    return VoiceMessageUploadResult(
      id: data['id'] as String? ?? messageId,
      url: data['url'] as String? ??
          'https://gameplanet-agora-token.oussamma6767.workers.dev/v1/voice-messages/$messageId.m4a',
      durationMs: (data['durationMs'] as num?)?.toInt() ?? durationMs,
    );
  }

  /// عنوان حذف مقطع، مشتقّاً من عنوان الرفع.
  ///
  /// **والاشتقاق صريح:** عنوان الرفع ينتهي بـ`/upload`، والحذف على المسار
  /// نفسه بلا لاحقة. ولو أُضيف ثابت ثانٍ لانفصل العنوانان عند تغيير البيئة
  /// (`--dart-define=VOICE_MESSAGE_ENDPOINT`): يُرفع إلى خادم ويُحذف من آخر.
  static String deleteUrlFor(String endpoint, String messageId) {
    const suffix = '/upload';
    final base = endpoint.endsWith(suffix)
        ? endpoint.substring(0, endpoint.length - suffix.length)
        : endpoint;
    return '$base/$messageId';
  }

  /// يحذف مقطعاً رفعه هذا المستخدم.
  ///
  /// **ومتى يُستعمل:** الإرسال يرفع المقطع **قبل** معاملة Firestore، لأن
  /// المعاملة تحتاج رابطاً جاهزاً. فإن فشلت المعاملة (صداقة غير مقبولة، حظر،
  /// تعارض كتابة) لم توجد رسالة تشير إلى المقطع — ويبقى على الخادم سبعة أيام
  /// (مهلة `TTL_MS`) قابلاً للسماع لمن عرف معرّفه، وهو صوت أرسل ولم يُقبل.
  ///
  /// **ولا يرمي استثناءً:** هذه دالة تنظيف بعد فشل أصلي. لو رمَت لغطّت على
  /// سبب الفشل الحقيقي الذي ينتظر المستخدم سماعه.
  Future<bool> delete({required String messageId}) async {
    try {
      var token = await FirebaseAuth.instance.currentUser?.getIdToken();
      if (token == null || token.isEmpty) return false;
      final uri = Uri.parse(deleteUrlFor(endpoint, messageId));
      var response = await _client
          .delete(uri, headers: {'Authorization': 'Bearer $token'})
          .timeout(uploadTimeout);
      if (response.statusCode == 401) {
        final refreshed = await FirebaseAuth.instance.currentUser?.getIdToken(
          true,
        );
        if (refreshed != null && refreshed.isNotEmpty && refreshed != token) {
          token = refreshed;
          response = await _client
              .delete(uri, headers: {'Authorization': 'Bearer $token'})
              .timeout(uploadTimeout);
        }
      }
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<http.Response> _post(Uri uri, String token, String payload) =>
      _client
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json; charset=utf-8',
              'Authorization': 'Bearer $token',
            },
            body: payload,
          )
          .timeout(uploadTimeout);
}
