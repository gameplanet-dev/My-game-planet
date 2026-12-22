import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final deviceIdServiceProvider = Provider<DeviceIdService>((ref) => DeviceIdService());

/// بصمة الجهاز — `sha256` لمعرّف الجهاز، وهي أساس تفويض أجهزة الإدارة وحظرها.
///
/// **العطل الذي أُغلق هنا:** كان الاحتياطي ثابتاً نصّاً —
/// `'unknown_device_fallback_id'` — أي أن **كل** جهاز تعذّر قراءة معرّفه (جهاز
/// بلا صلاحية، منصّة غير مدعومة، أو خطأ في الإضافة) كان يحصل على **البصمة
/// نفسها**. وأثر ذلك خطيران معاً:
///
/// 1. **تفويض الإدارة:** مشرف عُيّن من جهاز كهذا يكتب وثيقة
///    `adminDevices/{البصمة المشتركة}`. فأي جهاز آخر يقع في الحالة نفسها يقرأ
///    الوثيقة نفسها فيصير مسؤولاً — بلا أن يعيّنه أحد.
/// 2. **حظر الجهاز:** حظر جهاز واحد بهذه البصمة يحظر كل جهاز وقع في الحالة
///    نفسها، وهو حظر جماعي بلا ذنب.
///
/// **والبديل الآن:** معرّف عشوائي يُولَّد مرة واحدة ويُحفظ في `SharedPreferences`
/// ثم تُشتقّ منه البصمة. فهو فريد لكل جهاز وتثبيت.
///
/// **وحدّه المعروف:** يضيع عند إعادة التثبيت أو مسح بيانات التطبيق، فتتغيّر
/// البصمة. وهذا **أفضل** من الثبات الكاذب: بصمة مشتركة بين كل الأجهزة تعني
/// تفويضاً وحظراً جماعيين، وهما أخطر من فقدان تتبّع جهاز بعد إعادة تثبيت.
/// (والحظر الحقيقي في هذا المشروع يقوم على `isBanned` في وثيقة المستخدم وعلى
/// حظر الحساب، لا على بصمة الجهاز وحدها.)
class DeviceIdService {
  /// مفتاح المعرّف الاحتياطي المحفوظ.
  static const String fallbackPrefKey = 'gp_fallback_device_uuid';

  Future<String> getDeviceFingerprint() async {
    final rawId = await _readRawDeviceId();
    // Hash it for privacy so we don't store plain device IDs
    final bytes = utf8.encode(rawId);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// يقرأ معرّف الجهاز من النظام، ويسقط إلى المعرّف المحفوظ عند التعذّر.
  Future<String> _readRawDeviceId() async {
    try {
      final deviceInfo = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final id = (await deviceInfo.androidInfo).id;
        if (id.trim().isNotEmpty) return id;
      } else if (Platform.isIOS) {
        final id = (await deviceInfo.iosInfo).identifierForVendor;
        if (id != null && id.trim().isNotEmpty) return id;
      }
    } catch (_) {
      // صلاحية مرفوضة أو منصّة غير مدعومة — نسقط إلى المعرّف المحفوظ.
    }
    return _fallbackDeviceId();
  }

  /// المعرّف الاحتياطي: يُولَّد مرة ويُقرأ بعدها من التخزين المحلي.
  ///
  /// **ولا يُولَّد في كل نداء:** البصمة تُستخدم مفتاحاً لوثيقة `adminDevices`
  /// ولترويسة `X-Device-Fingerprint`. فلو تغيّرت بين نداءين لصار الجهاز
  /// المصرّح مجهولاً في النداء التالي، وفشل كل شيء بلا سبب ظاهر.
  Future<String> _fallbackDeviceId() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final existing = prefs.getString(fallbackPrefKey);
      if (existing != null && existing.trim().isNotEmpty) return existing;
      final generated = _randomUuidV4();
      await prefs.setString(fallbackPrefKey, generated);
      return generated;
    } catch (_) {
      // التخزين نفسه غير متاح (نادر جداً). معرّف للجلسة الحالية وحده، وهو
      // فريد — وهذا كل المطلوب: ألا تتشارك أجهزة بصمةً واحدة.
      return 'volatile_${DateTime.now().microsecondsSinceEpoch}_'
          '${_randomUuidV4()}';
    }
  }

  /// UUID من الإصدار الرابع من مولّد آمن تشفيرياً.
  ///
  /// **`Random.secure()` لا `Random()`:** البصمة تُشتقّ من هذا المعرّف، ولو
  /// كان المولّد قابلاً للتنبؤ لأمكن استنتاج بصمة جهاز لم يُرَ. والمولّد
  /// الآمن هو المتاح في `dart:math` بلا تبعية إضافية.
  static String _randomUuidV4() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40; // الإصدار ٤
    bytes[8] = (bytes[8] & 0x3f) | 0x80; // متغيّر RFC 4122
    final hex =
        bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-'
        '${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }
}
