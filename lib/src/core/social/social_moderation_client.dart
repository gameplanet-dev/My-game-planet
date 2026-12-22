import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

import '../../shared/models/block_duration.dart';

enum SocialModerationAction {
  block,
  removeFriend,
  deleteConversation,
  deleteVoiceMessages,
  deleteTextMessages,
  deleteMessagesForBoth,
  deleteMessagesForMe,
}

class SocialModerationClient {
  static const _baseUrl = String.fromEnvironment(
    'SOCIAL_MODERATION_ENDPOINT',
    defaultValue: 'https://gameplanet-agora-token.oussamma6767.workers.dev',
  );

  /// تنفيذ إجراء إشرافي. وعند [SocialModerationAction.block] تمرَّر المدّة
  /// ليحسب الخادم لحظة الانتهاء ويكتبها في الوثيقة.
  ///
  /// **والخادم هو من يحسب `expiresAt` لا العميل:** ساعة الجهاز قد تكون
  /// مغلوطة (أو مُلاعَبة)، فحظر «أسبوع» بساعة متأخرة سنة يصير حظراً دائماً.
  /// فيُرسَل **اسم المدّة** فقط، ويُحسب الموعد على ساعة الخادم.
  Future<void> execute({
    required SocialModerationAction action,
    required String otherUserId,
    BlockDuration? duration,
    List<String>? messageIds,
  }) async {
    final idToken = await FirebaseAuth.instance.currentUser?.getIdToken(true);
    if (idToken == null || idToken.isEmpty) {
      throw StateError('انتهت جلسة تسجيل الدخول. سجّل الدخول ثم حاول مجدداً.');
    }
    try {
      final response = await http
          .post(
            Uri.parse('$_baseUrl/v1/social/moderate'),
            headers: {
              'Authorization': 'Bearer $idToken',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'action': action.name,
              'otherUserId': otherUserId,
              if (duration != null) 'duration': duration.storageKey,
              'messageIds': ?messageIds,
            }),
          )
          .timeout(const Duration(seconds: 15));
      if (response.statusCode >= 200 && response.statusCode < 300) return;
      Map<String, dynamic> data;
      try {
        data = jsonDecode(response.body) as Map<String, dynamic>? ?? const {};
      } on FormatException {
        data = const {};
      }
      throw _SocialModerationException(data['error'] as String? ?? 'unknown');
    } catch (error) {
      if (error is StateError) rethrow;
      if (error is _SocialModerationException) {
        throw StateError(_messageFor(error.code));
      }
      throw StateError(
        'تعذر الاتصال بخدمة العلاقات. تحقق من الاتصال ثم حاول مرة أخرى.',
      );
    }
  }

  String _messageFor(String code) => switch (code) {
    'friendship_not_found' => 'لم تعد علاقة الصداقة موجودة.',
    'friendship_not_active' => 'هذه العلاقة ليست صداقة نشطة.',
    'conversation_delete_failed' =>
      'تعذر حذف الرسائل الخاصة بالكامل. حاول مرة أخرى.',
    'invalid_block_duration' => 'مدة الحظر غير مقبولة. حاول مرة أخرى.',
    'message_not_owned' => 'لا يمكنك حذف رسالة الطرف الآخر من عند الطرفين.',
    'invalid_message_ids' => 'تعذر تحديد الرسائل المطلوب حذفها.',
    _ => 'تعذر تنفيذ العملية. حاول مرة أخرى.',
  };
}

class _SocialModerationException implements Exception {
  const _SocialModerationException(this.code);

  final String code;
}
