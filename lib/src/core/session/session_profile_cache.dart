import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/models/app_user.dart';

final sessionProfileCacheProvider = Provider<SessionProfileCache>(
  (_) => SessionProfileCache(),
);

/// نسخة محلية غير حساسة من الملف الشخصي. تستخدم فقط إذا كانت جلسة Firebase
/// ما زالت موجودة وتعذر مؤقتاً الوصول إلى Firestore أثناء استعادة التطبيق.
/// تحذير: التخزين المحلي غير مشفر افتراضياً؛ نستخدم تشفير XOR بسيط + Base64
/// لتقليل تسريب البيانات عند فحص الجهاز، وليس بديلاً عن التشفير القوي.
class SessionProfileCache {
  static const _keyPrefix = 'gameplanet.session_profile.';
  // مفتاح XOR بسيط؛ ليس أماناً عسكرياً لكن يمنع القراءة المباشرة.
  static const _xorKey = 0x5A;

  /// يشفّر على **بايتات UTF-8** لا على وحدات UTF-16.
  ///
  /// **العطل الذي كان هنا، ولم يظهر إلا في اختبار:** `codeUnits` تُعيد وحدات
  /// UTF-16، والحرف العربي وحدة واحدة قيمتها فوق ٢٥٥ (مثل «أ» = 0x0623).
  /// و`base64Encode` يرفض أي قيمة أكبر من ٢٥٥ بـ`ArgumentError`. و`save`
  /// تلتقط كل استثناء بصمت («لا يجب أن يمنع التخزين المحلي تسجيل الدخول»)،
  /// فكان **كل حساب عربي لا يُحفظ له كاش إطلاقاً** — والميزة كلها معطّلة
  /// بلا أثر ولا رسالة. وأُصلح لأن حقل `invisibleMode` المطلوب حفظه في الكاش
  /// لا معنى له إن كان الكاش نفسه لا يُكتب.
  ///
  /// **والتوافق محفوظ:** النصّ الإنجليزي/الرقمي بايتاته في UTF-8 تساوي وحداته
  /// في UTF-16، فكاش قديم مكتوب بهذه الدالة يُقرأ كما هو. والعربي لم يكن
  /// يُكتب أصلاً، فلا كاش قديم يُفسد.
  static String _encrypt(String plain) {
    final xored = utf8.encode(plain).map((b) => b ^ _xorKey).toList();
    return base64Encode(xored);
  }

  static String? _decrypt(String encoded) {
    try {
      final xored = base64Decode(encoded);
      final bytes = xored.map((b) => b ^ _xorKey).toList();
      return utf8.decode(bytes);
    } catch (_) {
      return null;
    }
  }

  static Gender _parseGender(String? raw) {
    if (raw == null) return Gender.preferNotToSay;
    try {
      return Gender.values.byName(raw);
    } catch (_) {
      // قيمة قديمة/غير معروفة؛ لا نضيع الـ cache كاملةً
      return Gender.preferNotToSay;
    }
  }

  static Presence _parsePresence(String? raw) {
    if (raw == null) return Presence.offline;
    try {
      return Presence.values.byName(raw);
    } catch (_) {
      return Presence.offline;
    }
  }

  /// خصوصية محفوظة. القيمة الغائبة أو التالفة تعود إلى `everyone`.
  ///
  /// **والرجوع إلى `everyone` هنا صحيح رغم أنه الأوسع ظهوراً** — بخلاف
  /// `invisibleMode`: القيمتان متضادّتان في الاتجاه. فمن ضبط `friendsOnly`
  /// ثم ضاع الحقل يفقد تقييداً كان يريده؛ ومن ضبط التخفي ثم ضاع الحقل يعود
  /// ظاهراً. ولذلك يحمل `invisibleMode` شرطاً صريحاً `== true` (أي أن
  /// الغياب لا يُخفي أحداً بالخطأ) ولا يُستنتج من نصّ.
  static PlayerPrivacy _parsePrivacy(String? raw) {
    if (raw == null) return PlayerPrivacy.everyone;
    try {
      return PlayerPrivacy.values.byName(raw);
    } catch (_) {
      return PlayerPrivacy.everyone;
    }
  }

  Future<void> save(AppUser user) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final json = jsonEncode({
        'id': user.id,
        'email': user.email,
        'displayName': user.displayName,
        'handle': user.handle,
        'gender': user.gender.name,
        'bio': user.bio,
        'presence': user.presence.name,
        'country': user.country,
        'isAdmin': user.isAdmin || AppUser.isSystemAdmin(email: user.email),
        // ── ما كان يسقط من الكاش ──────────────────────────────────────
        //
        // **العطل الذي يُغلق:** الكاش يُقرأ عند استعادة الجلسة قبل أن يصل
        // Firestore (شبكة متعثرة، أو إقلاع بارد). وكان يحفظ الحقول الأساسية
        // وحدها، فتعود الخصوصية كلها إلى الافتراضي في تلك النافذة:
        // `everyone` للرسائل والانضمام، و«غير متخفٍ» لمن فعّل التخفي.
        // أي أن **أسوأ لحظة لظهور المتخفي** — إعادة فتح التطبيق — كانت
        // بالضبط اللحظة التي يُنسى فيها إخفاؤه. والخصوصية لا تُستعاد
        // بالافتراضي أبداً: الافتراضي هو الأوسع ظهوراً.
        'invisibleMode': user.invisibleMode,
        'showMessageTextInNotifications': user.showMessageTextInNotifications,
        'messagePrivacy': user.messagePrivacy.name,
        'roomJoinPrivacy': user.roomJoinPrivacy.name,
        'callPrivacy': user.callPrivacy.name,
        if (user.joinedAt != null)
          'joinedAt': user.joinedAt!.toUtc().toIso8601String(),
        if (user.deviceFingerprint != null)
          'deviceFingerprint': user.deviceFingerprint,
      });
      final encrypted = _encrypt(json);
      await preferences.setString('$_keyPrefix${user.id}', encrypted);
    } catch (_) {
      // يبقى تسجيل الدخول صالحاً حتى إذا تعذر التخزين المحلي مؤقتاً.
    }
  }

  Future<AppUser?> load(String userId) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final raw = preferences.getString('$_keyPrefix$userId');
      if (raw == null) {
        return null;
      }
      // دعم قراءة البيانات القديمة غير المشفرة للترحيل
      String? jsonString = _decrypt(raw);
      if (jsonString == null) {
        // قد تكون قيمة قديمة plain JSON
        jsonString = raw;
        try {
          jsonDecode(jsonString);
        } catch (_) {
          return null;
        }
      }
      final data = jsonDecode(jsonString) as Map<String, dynamic>;
      final gender = _parseGender(data['gender'] as String?);
      final presence = _parsePresence(data['presence'] as String?);
      final joinedAtRaw = data['joinedAt'];
      final fingerprintRaw = data['deviceFingerprint'];
      return AppUser(
        id: data['id'] as String,
        email: data['email'] as String,
        displayName: data['displayName'] as String,
        handle: data['handle'] as String,
        gender: gender,
        bio: data['bio'] as String,
        presence: presence,
        country: data['country'] as String? ?? '',
        isAdmin: (data['isAdmin'] as bool?) ?? AppUser.isSystemAdmin(email: data['email'] as String?),
        // **المتخفّي يبقى متخفياً بعد إعادة التشغيل.** غياب المفتاح في كاش
        // قديم (كُتب قبل هذا الإصلاح) يعني `false` — وهو الخطأ الوحيد المقبول
        // هنا لأنه لا يمنح ظهوراً لحساب لم يُخفِ نفسه قط.
        invisibleMode: data['invisibleMode'] == true,
        showMessageTextInNotifications:
            data['showMessageTextInNotifications'] == true,
        messagePrivacy: _parsePrivacy(data['messagePrivacy'] as String?),
        roomJoinPrivacy: _parsePrivacy(data['roomJoinPrivacy'] as String?),
        callPrivacy: parseCallPrivacy(data['callPrivacy'] as String?),
        joinedAt: joinedAtRaw is String ? DateTime.tryParse(joinedAtRaw)?.toUtc() : null,
        deviceFingerprint: fingerprintRaw is String && fingerprintRaw.trim().isNotEmpty
            ? fingerprintRaw
            : null,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> clear(String userId) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.remove('$_keyPrefix$userId');
    } catch (_) {
      // لا يجب أن يمنع التخزين المحلي تسجيل الخروج الصريح من Firebase.
    }
  }
}
