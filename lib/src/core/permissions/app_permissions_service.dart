import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

final appPermissionsServiceProvider = Provider<AppPermissionsService>((ref) {
  return const AppPermissionsService();
});

/// يطلب الأذونات الفعلية من Android في أول وصول للصفحة الرئيسية، ولا يعيد
/// إزعاج المستخدم بعد ذلك. يظل خيار العمل بالخلفية مستقلاً في الإعدادات.
class AppPermissionsService {
  const AppPermissionsService();

  static const _startupPromptCompletedKey = 'startup_permissions_requested_v1';

  Future<bool> requestStartupPermissions() async {
    final preferences = await SharedPreferences.getInstance();
    if (preferences.getBool(_startupPromptCompletedKey) ?? false) {
      return false;
    }
    try {
      await Permission.microphone.request();
      // إصلاح ازدواجية طلب الإشعارات: تحقق من حالة الإذن قبل الطلب لتجنب إظهار
      // نافذة مزدوجة (permission_handler + FirebaseMessaging).
      final notificationStatus = await Permission.notification.status;
      if (notificationStatus.isGranted ||
          notificationStatus.isLimited ||
          notificationStatus.isPermanentlyDenied) {
        // لا تطلب مرة أخرى إذا كان ممنوحاً أو مرفوضاً نهائياً لتجنب الازدواجية
      } else {
        try {
          await FirebaseMessaging.instance.requestPermission(
            alert: true,
            badge: true,
            sound: true,
            provisional: false,
          );
        } catch (_) {
          // قد يعمل التطبيق في بيئة تطوير لا تتوفر فيها Firebase Messaging.
        }
      }
      return true;
    } finally {
      // تخزين flag حتى لو رُفض نهائياً لمنع إعادة الإزعاج
      await preferences.setBool(_startupPromptCompletedKey, true);
    }
  }

  /// لم يعد يطلب إذن تجاهل تحسين البطارية.
  ///
  /// **السبب:** Google Play يرفض REQUEST_IGNORE_BATTERY_OPTIMIZATIONS في أغلب
  /// التطبيقات، وخدمة FOREGROUND_SERVICE_MICROPHONE تكفي للحفاظ على الصوت
  /// في الخلفية. الإذن أُزيل من AndroidManifest.xml أيضاً.
  ///
  /// تعيد [PermissionStatus.granted] دائماً لأن عمل الخلفية يُدار بالكامل
  /// عبر الخدمة الأمامية، لا عبر إذن البطارية.
  Future<PermissionStatus> requestBackgroundWorkPermission() async {
    return PermissionStatus.granted;
  }
}
