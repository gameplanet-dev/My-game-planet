import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../core/device/device_id_service.dart';
import '../../../core/l10n/app_strings.dart';
import '../../auth/data/firebase_auth_service.dart';

/// نتيجة إجراء إشرافي: **هل طُبِّق على الجهاز أم على الحساب وحده؟**
///
/// **لماذا لا تكفي كلمة «نجاح»:** الخادم يحظر الحساب، ثم يقرأ بصمة الجهاز من
/// وثيقة اللاعب ليضيفه إلى `bannedDevices`، وغيابه يعني أن الحظر **حسابيّ فقط**
/// ⇒ يُلتفّ عليه بحساب جديد على الجهاز نفسه. وكان العميل يُعلن «تم حظر المستخدم
/// بنجاح» في الحالتين، فلا يعرف المسؤول أن نصف الإجراء لم يُنفَّذ. فتُعاد النتيجة
/// صريحة بدل إعلان نجاح أعمى.
class ModerationOutcome {
  const ModerationOutcome({required this.deviceApplied, this.deviceReason});

  /// `true` إن طُبِّق الأثر على الجهاز: `ban` أضافه إلى `bannedDevices`،
  /// و`unban` أزاله منها.
  final bool deviceApplied;

  /// سبب عدم التطبيق: `no_fingerprint` · `user_document_unreadable` ·
  /// `write_failed`. و`null` إن طُبِّق.
  final String? deviceReason;

  /// **الخادم لا يُبلّغ النتيجة** (إصدار أقدم، أو إجراء لا يمسّ الجهاز مثل
  /// `makeAdmin`): لا نُخمّن ولا نُطلق تحذيراً كاذباً.
  bool get isDeviceOutcomeUnknown => !deviceApplied && deviceReason == null;
}

final adminModerationClientProvider = Provider<AdminModerationClient>((ref) {
  return AdminModerationClient(ref);
});

/// عميل الإشراف الإداري — **وفي طبقة البيانات لا في الواجهة.**
///
/// **وكان في `admin_users_screen.dart`:** فئة `static` تقرأ رمز الهوية من
/// `FirebaseAuth.instance` مباشرة. نقلها هنا ثلاثة مكاسب:
///
/// 1. الرمز صار يُقرأ من `FirebaseAuthService` (مالكه الشرعي) لا من Firebase
///    مباشرة — فلا تعرف الواجهة من أين يأتي السرّ.
/// 2. صار قابلاً للاختبار: يمكن استبدال `Provider` بعميل مزيّف بلا شبكة.
/// 3. صار يستطيع استعمال `forceRefresh: true` بوعي: الرمز يُجدَّد **قبل**
///    تغيير صلاحية (ترقية/تخفيض مشرف)، وإلا نفّذ الخادم الأمر بصلاحية قديمة.
class AdminModerationClient {
  AdminModerationClient(this._ref);

  final Ref _ref;

  static const _baseUrl = String.fromEnvironment(
    'ADMIN_MODERATION_ENDPOINT',
    defaultValue: 'https://gameplanet-agora-token.oussamma6767.workers.dev',
  );

  Future<ModerationOutcome> moderateUser(
    String userId,
    String action,
  ) async {
    // `forceRefresh: true` مقصود: هذا المسار يُغيّر صلاحيات، فقد يكون الرمز
    // المخزّن يحمل دوراً قديماً فيرفضه الخادم — أو يمرّ به خطأً.
    final idToken = await _ref
        .read(firebaseAuthServiceProvider)
        .currentIdToken(forceRefresh: true);
    if (idToken == null || idToken.isEmpty) {
      throw StateError('انتهت الجلسة');
    }

    final fingerprint = await DeviceIdService().getDeviceFingerprint();
    final response = await http.post(
      Uri.parse('$_baseUrl/v1/admin/moderate-user'),
      headers: {
        'Authorization': 'Bearer $idToken',
        'Content-Type': 'application/json',
        'X-Device-Fingerprint': fingerprint,
      },
      body: jsonEncode({
        'action': action,
        'userId': userId,
      }),
    ).timeout(const Duration(seconds: 15));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError('فشلت العملية، الرجاء المحاولة لاحقاً');
    }

    // ردّ بلا جسم مقروء (أو من إصدار أقدم) = نتيجة غير معروفة، لا فشل ولا نجاح.
    Map<String, dynamic> payload = const {};
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        payload = decoded;
      }
    } catch (_) {}

    final applied = payload['deviceApplied'];
    final reason = payload['deviceReason'];
    return ModerationOutcome(
      deviceApplied: applied is bool && applied,
      deviceReason: reason is String && reason.trim().isNotEmpty
          ? reason.trim()
          : null,
    );
  }

  /// نصّ تحذيري حين لا يُطبَّق الأثر على الجهاز، و`null` حين يُطبَّق أو حين تكون
  /// النتيجة غير معروفة — فلا نُبدّل رسالة النجاح بتحذير لا أساس له.
  String? deviceWarning(
    AppStrings strings,
    ModerationOutcome outcome, {
    required bool banned,
  }) {
    if (outcome.deviceApplied || outcome.isDeviceOutcomeUnknown) {
      return null;
    }
    return banned
        ? strings.text(
            'حُظر الحساب فقط — لا بصمة مسجَّلة لهذا الجهاز بعد، فيمكنه الدخول بحساب جديد من الجهاز نفسه.',
          )
        : strings.text(
            'أُلغي حظر الحساب، لكن تعذّر رفع الحظر عن الجهاز — قد يبقى محجوباً عند فتح التطبيق.',
          );
  }
}
