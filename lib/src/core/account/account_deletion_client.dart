import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

final accountDeletionClientProvider = Provider<AccountDeletionClient>(
  (ref) => AccountDeletionClient(),
);

/// يستدعي نقطة الحذف الإدارية بعد أن يعيد المستخدم توثيق هويته محلياً.
/// لا يوضع أي سر Firebase إداري أو مفتاح خدمة داخل APK.
class AccountDeletionClient {
  static const _endpoint = String.fromEnvironment(
    'ACCOUNT_DELETION_ENDPOINT',
    defaultValue:
        'https://gameplanet-agora-token.oussamma6767.workers.dev/v1/account/delete',
  );

  Future<void> deleteAuthenticatedAccount() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw const AccountDeletionException(
        'انتهت جلسة تسجيل الدخول. سجّل الدخول ثم حاول حذف الحساب من جديد.',
      );
    }
    String? token = await user.getIdToken(false);
    if (token == null || token.isEmpty) {
      token = await user.getIdToken(true);
    }
    if (token == null || token.isEmpty) {
      throw const AccountDeletionException(
        'انتهت جلسة تسجيل الدخول. سجّل الدخول ثم حاول حذف الحساب من جديد.',
      );
    }

    try {
      http.Response response = await http
          .post(
            Uri.parse(_endpoint),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'confirm': 'DELETE_MY_GAMEPLANET_ACCOUNT'}),
          )
          .timeout(const Duration(seconds: 45));
      if (response.statusCode == 401) {
        final refreshed = await user.getIdToken(true);
        if (refreshed != null && refreshed.isNotEmpty && refreshed != token) {
          token = refreshed;
          response = await http
              .post(
                Uri.parse(_endpoint),
                headers: {
                  'Authorization': 'Bearer $token',
                  'Content-Type': 'application/json',
                },
                body: jsonEncode({'confirm': 'DELETE_MY_GAMEPLANET_ACCOUNT'}),
              )
              .timeout(const Duration(seconds: 45));
        }
      }
      if (response.statusCode == 204) {
        return;
      }
      final error = _readError(response.body);
      throw AccountDeletionException(switch (error) {
        'unauthenticated' =>
          'انتهت جلسة تسجيل الدخول. سجّل الدخول ثم حاول مرة أخرى.',
        'recent_login_required' =>
          'يلزم تأكيد هويتك من جديد قبل الحذف النهائي. أعد المحاولة وأكمل التحقق.',
        'account_deletion_not_configured' =>
          'خدمة الحذف النهائي لم تُنشر على الخادم بعد. تواصل مع الإدارة.',
        'invalid_confirmation' => 'لم يتم تأكيد حذف الحساب بصورة صحيحة.',
        _ => 'تعذر حذف الحساب نهائياً حالياً. لم تُحذف بياناتك، حاول لاحقاً.',
      });
    } on AccountDeletionException {
      rethrow;
    } catch (_) {
      throw const AccountDeletionException(
        'تعذر الاتصال بخدمة الحذف. تحقق من الإنترنت ثم حاول مرة أخرى.',
      );
    }
  }

  String _readError(String body) {
    try {
      final data = jsonDecode(body) as Map<String, dynamic>;
      return data['error'] as String? ?? '';
    } catch (_) {
      return '';
    }
  }
}

class AccountDeletionException implements Exception {
  const AccountDeletionException(this.message);

  final String message;
}
