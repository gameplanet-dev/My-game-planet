import 'package:flutter/services.dart';

/// يبقي الشاشة مضاءة طوال عمل واجهة GamePlanet. لا يمنع إغلاق التطبيق ولا
/// يستبدل خدمة الصوت في الخلفية.
class ScreenAwakeService {
  static const _channel = MethodChannel('gameplanet/screen_awake');

  static Future<void> enableForApplication() => _setEnabled(true);

  static Future<void> setVoiceSessionActive(bool active) async {
    // سياسة التطبيق الحالية تبقي الشاشة مضاءة في جميع الواجهات، ولذلك لا
    // تسمح مغادرة الدردشة الصوتية بإطفائها.
    await _setEnabled(true);
  }

  static Future<void> _setEnabled(bool enabled) async {
    try {
      await _channel.invokeMethod<void>('setScreenAwake', {'enabled': enabled});
    } on PlatformException {
      // لا يجب أن يمنع تعذر ميزة واجهة النظام اتصال Agora أو مغادرة الغرفة.
    } on MissingPluginException {
      // يبقى السلوك آمناً عند تشغيل اختبارات Dart أو منصة غير Android.
    }
  }
}
