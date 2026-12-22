import 'package:flutter/services.dart';

/// يكتب تشخيص الانضمام إلى Logcat الأصلي على Android باسم GamePlanetJoin.
/// لا يغير رسائل المستخدم ولا منطق الغرف؛ الغرض منه كشف النتيجة أو الاستثناء
/// الحقيقي عند اختبار هاتفين فقط.
class AndroidLogService {
  static const _channel = MethodChannel('gameplanet/android_log');

  static String _hashId(String value) {
    if (value.isEmpty) return 'empty';
    // تجزئة بسيطة غير عكسية لتجنب تسريب roomId الحساس في logcat.
    return 'h:${value.hashCode.toUnsigned(32).toRadixString(16)}';
  }

  static Future<void> joinOutcome({
    required String operation,
    required String roomId,
    required String roomType,
    required String privacy,
    required String outcome,
  }) => _write({
    'event': 'join_outcome',
    'operation': operation,
    'roomIdHash': _hashId(roomId),
    'roomType': roomType,
    // privacy حساسة؛ لا نسجل القيمة الخام
    'privacy': 'redacted',
    'outcome': outcome,
  });

  static Future<void> joinFailure({
    required String operation,
    required String roomId,
    required String roomType,
    required String privacy,
    required Object error,
    required StackTrace stackTrace,
  }) => _write({
    'event': 'join_failure',
    'operation': operation,
    'roomIdHash': _hashId(roomId),
    'roomType': roomType,
    'privacy': 'redacted',
    'errorType': error.runtimeType.toString(),
    'error': error.toString(),
    'stack': stackTrace.toString(),
  });

  static Future<void> _write(Map<String, String> details) async {
    try {
      await _channel.invokeMethod<void>('joinDiagnostic', details);
    } on PlatformException {
      // يبقى الانضمام صالحاً حتى لو تعذر التشخيص على منصة غير Android.
    } on MissingPluginException {
      // اختبار Dart لا يملك القناة الأصلية.
    }
  }
}
