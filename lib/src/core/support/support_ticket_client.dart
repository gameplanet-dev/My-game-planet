import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../shared/models/support_ticket.dart';

final supportTicketClientProvider = Provider<SupportTicketClient>(
  (ref) => SupportTicketClient(),
);

class SupportTicketClient {
  static const _endpoint = String.fromEnvironment(
    'SUPPORT_TICKET_ENDPOINT',
    defaultValue: 'https://gameplanet-agora-token.oussamma6767.workers.dev/v1/support/ticket',
  );

  Future<void> send(SupportTicket ticket) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw const SupportTicketSubmissionException(
        'انتهت جلسة تسجيل الدخول. سجّل الدخول ثم أرسل التذكرة من جديد.',
      );
    }
    // منع انتحال email: نستخدم بريد الحساب الموثق فقط، لا ticket.email العميل
    final authenticatedEmail = user.email?.trim();
    if (authenticatedEmail == null || authenticatedEmail.isEmpty) {
      throw const SupportTicketSubmissionException(
        'لا يوجد بريد إلكتروني صالح في حسابك لإرسال التذكرة.',
      );
    }
    String? token = await user.getIdToken(false);
    if (token == null || token.isEmpty) {
      token = await user.getIdToken(true);
    }
    if (token == null || token.isEmpty) {
      throw const SupportTicketSubmissionException(
        'انتهت جلسة تسجيل الدخول. سجّل الدخول ثم أرسل التذكرة من جديد.',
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
            body: jsonEncode({
              'ticketId': ticket.id,
              'type': ticket.type.name,
              'subject': ticket.subject,
              'description': ticket.description,
              'email': authenticatedEmail,
            }),
          )
          .timeout(const Duration(seconds: 20));
      // fallback refresh إذا 401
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
                body: jsonEncode({
                  'ticketId': ticket.id,
                  'type': ticket.type.name,
                  'subject': ticket.subject,
                  'description': ticket.description,
                  'email': authenticatedEmail,
                }),
              )
              .timeout(const Duration(seconds: 20));
        }
      }
      if (response.statusCode == 201) {
        return;
      }
      final error = _readError(response.body);
      throw SupportTicketSubmissionException(switch (error) {
        'support_not_configured' =>
          'خدمة التذاكر لم تُضبط بعد على الخادم. تواصل مع الإدارة.',
        'unauthenticated' =>
          'انتهت جلسة تسجيل الدخول. سجّل الدخول ثم حاول مجدداً.',
        'invalid_ticket' => 'بيانات التذكرة غير صالحة. راجع الحقول ثم حاول.',
        'missing_sender_email' =>
          'لا يوجد بريد إلكتروني صالح في حسابك لإرسال التذكرة.',
        'resend_test_recipient_required' => 'وضع البريد التجريبي يسمح بالإرسال إلى بريد حساب Resend فقط. راجع بريد الإدارة المسجل في الخادم.',
        'resend_api_key_invalid' =>
          'مفتاح خدمة البريد غير صالح أو منتهي. تواصل مع الإدارة لتحديثه.',
        'resend_quota_exceeded' =>
          'وصلت خدمة البريد إلى الحد المتاح حالياً. حاول لاحقاً.',
        // **لا تُسقط حالة معروفة إلى النص العام.** كل رمز يعيده الخادم يجب أن
        // يكون له نصّ صريح؛ وإلا رأى المستخدم «تعذر الإرسال» في كل مرة وحاول
        // بلا نهاية بلا أن يعرف أن السبب مختلف تماماً في كل مرة.
        // `rate_limited` أخصّها: ٣ تذاكر في الساعة — وسبب شائع جداً لأن
        // المستخدم يعيد المحاولة عند كل فشل فيصطدم بالحدّ ثم بالرسالة العامة.
        'rate_limited' =>
          'محاولات متكررة سريعة. انتظر ثوانٍ معدودة ثم حاول مجدداً.',
        'resend_domain_not_verified' =>
          'نطاق البريد المضبوط على الخادم غير موثّق لدى مزوّد الخدمة. تواصل مع الإدارة.',
        'invalid_recipient' =>
          'بريد الإدارة المسجّل على الخادم غير صالح. تواصل مع الإدارة.',
        _ => 'تعذر إرسال التذكرة إلى الدعم حالياً. حاول لاحقاً.',
      });
    } on SupportTicketSubmissionException {
      rethrow;
    } catch (_) {
      throw const SupportTicketSubmissionException(
        'تعذر الاتصال بخدمة الدعم. تحقق من الإنترنت ثم حاول مجدداً.',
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

class SupportTicketSubmissionException implements Exception {
  const SupportTicketSubmissionException(this.message);

  final String message;
}
