import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../shared/models/app_user.dart';
import 'device_id_service.dart';

final adminDeviceServiceProvider = Provider<AdminDeviceService>((ref) {
  return AdminDeviceService(
    ref.read(deviceIdServiceProvider),
    FirebaseFirestore.instance,
  );
});

class AdminDeviceModel {
  const AdminDeviceModel({
    required this.fingerprint,
    required this.authorized,
    this.userId,
    this.email,
    this.displayName,
    this.label,
    this.updatedAt,
  });

  final String fingerprint;
  final bool authorized;
  final String? userId;
  final String? email;
  final String? displayName;
  final String? label;
  final DateTime? updatedAt;

  factory AdminDeviceModel.fromFirestore(Map<String, dynamic> data, String id) {
    DateTime? parseDate(dynamic val) {
      if (val is Timestamp) return val.toDate();
      if (val is DateTime) return val;
      return null;
    }

    return AdminDeviceModel(
      fingerprint: id,
      authorized: data['authorized'] == true,
      userId: data['userId'] as String?,
      email: data['email'] as String?,
      displayName: data['displayName'] as String?,
      label: data['label'] as String?,
      updatedAt: parseDate(data['updatedAt']),
    );
  }
}

class AdminDeviceService {
  AdminDeviceService(this._deviceIdService, this._firestore);

  final DeviceIdService _deviceIdService;
  final FirebaseFirestore _firestore;

  static const _prefTrustedKey = 'gp_trusted_admin_device';
  static const _prefFingerprintKey = 'gp_admin_device_fingerprint';

  Future<String> getDeviceFingerprint() =>
      _deviceIdService.getDeviceFingerprint();

  /// يتحقق مما إذا كان الجهاز الحالي مصرحاً له بالدخول لمركز الإدارة.
  ///
  /// ── العطل الذي أُغلق هنا: الذاكرة المحلية كانت تسبق الخادم ──────────────
  ///
  /// كان الترتيب: اقرأ `gp_trusted_admin_device` من الجهاز ⇒ إن كانت `true`
  /// ارجع `true` **دون سؤال أحد**. فسحب الصلاحية (`removeAdmin`) كان يُنزع
  /// الدور ويحذف وثيقة الجهاز من الخادم، **ويبقى الجهاز المسحوب يدخل مركز
  /// الإدارة** لأن رايته المحفوظة لم تُمسّ. والسحب كان بلا أثر إلى الأبد —
  /// لا في التطبيق، ولا بمجرد إعادة تشغيله.
  ///
  /// **والترتيب الآن معكوس:** الخادم أولاً وهو المرجع، والذاكرة المحلية
  /// **احتياط عند غياب الشبكة فقط**. والفرق جوهري في الحالة الثالثة: إن أجاب
  /// الخادم بـ«لا» فلا رجوع إلى الذاكرة المحلية إطلاقاً — وإلا صار السحب
  /// بلا معنى كلما كانت الراية القديمة موجودة.
  ///
  /// **وثلاثية لا ثنائية:** `true` / `false` / `null`. و`null` تعني «لم يجب
  /// أحد» (شبكة مقطوعة، أو Firestore غير مهيّأ) وهي الحالة الوحيدة التي يُقبل
  /// فيها الاحتياطي المحلي — لأن منع المسؤول من الدخول عند انقطاع الشبكة
  /// تعطيلٌ للوظيفة لا تحصين لها.
  Future<bool> isCurrentDeviceAuthorized() async {
    final fingerprint = await getDeviceFingerprint();
    final prefs = await SharedPreferences.getInstance();
    final localTrusted = (prefs.getBool(_prefTrustedKey) ?? false) &&
        prefs.getString(_prefFingerprintKey) == fingerprint;

    bool? serverVerdict;
    try {
      serverVerdict = await _queryServerAuthorization(fingerprint);
    } catch (_) {
      serverVerdict = null; // الشبكة لم تُجب — لا «لا» ولا «نعم».
    }

    if (serverVerdict == true) {
      await _saveLocalAuthorization(fingerprint);
      return true;
    }
    if (serverVerdict == false) {
      // **المحو هنا هو ما يجعل السحب نافذاً.** لو تركناه لبقي الجهاز
      // المسحوب يعمل عند أول انقطاع شبكة — أي أن السحب يعمل إلا حين يهمّ.
      await _clearLocalAuthorization();
      return false;
    }
    return localTrusted;
  }

  /// يسأل الخادم سؤالاً واحداً: هل هذا الجهاز مصرّح **لهذا الحساب**؟
  ///
  /// **ولا تفويض تلقائي بحقل الدور وحده:** كان هنا فرع يقول «إن كان
  /// `role == 'admin'` فاعتمد الجهاز واكتب وثيقته». وهذا يُفرغ تفويض الأجهزة
  /// من معناه: أي حساب مدير على أي جهاز جديد يمنح نفسه الصلاحية بلا موافقة،
  /// فتصير قائمة الأجهزة سجلاً للتاريخ لا حاجزاً. والمسار الوحيد الباقي
  /// للترقية هو كتابة الخادم لوثيقة الجهاز (`makeAdmin`)، أو حساب المالك
  /// النظامي (بريد تمهيدي) — وكلاهما مقصود.
  Future<bool> _queryServerAuthorization(String fingerprint) async {
    final fbUser = FirebaseAuth.instance.currentUser;

    // 1. وثيقة الجهاز على الخادم — وهي المرجع الأول.
    final deviceDoc =
        await _firestore.collection('adminDevices').doc(fingerprint).get();
    final deviceData = deviceDoc.data();
    if (deviceDoc.exists && deviceData?['authorized'] == true) {
      final boundUid = deviceData?['userId'] as String?;
      // **الجهاز المربوط بحساب آخر لا يمنح صلاحية.** وإلا لَكفى أن يُسجِّل
      // مسؤولٌ دخوله مرة على جهاز ثم يُعطيه لغيره ليصير مسؤولاً بلا قرار.
      // والوثيقة بلا `userId` (قديمة) تبقى مقبولة توافقاً مع ما كُتب قبل
      // إضافة الحقل.
      if (boundUid == null || boundUid.isEmpty || boundUid == fbUser?.uid) {
        return true;
      }
    }

    if (fbUser == null) return false;

    // 2. حساب المالك النظامي: مسار التمهيد (لتفادي مشكلة الدجاجة والبيضة).
    //    ويُقرأ الدور أيضاً لأن `isSystemAdmin` صار يعتمد عليه أولاً.
    final userDoc =
        await _firestore.collection('users').doc(fbUser.uid).get();
    final role = userDoc.data()?['role'] as String?;
    if (AppUser.isSystemAdmin(email: fbUser.email, role: role, emailVerified: fbUser.emailVerified)) {
      await markCurrentDeviceAsAuthorized(
        userId: fbUser.uid,
        email: fbUser.email,
        label: 'جهاز المالك الأساسي',
      );
      return true;
    }

    return false;
  }

  /// اعتماد الجهاز الحالي وحفظه محلياً وعلى خادم Firestore
  Future<void> markCurrentDeviceAsAuthorized({
    String? userId,
    String? email,
    String? label,
  }) async {
    try {
      final fingerprint = await getDeviceFingerprint();
      await _saveLocalAuthorization(fingerprint);

      final data = <String, dynamic>{
        'authorized': true,
        'fingerprint': fingerprint,
        'label': label ?? 'جهاز مدير',
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (userId != null) data['userId'] = userId;
      if (email != null) data['email'] = email;

      await _firestore
          .collection('adminDevices')
          .doc(fingerprint)
          .set(data, SetOptions(merge: true));
    } catch (_) {}
  }

  /// اعتماد جهاز مستخدم آخر عند تعيينه كمدير
  Future<void> authorizeUserDevice(AppUser user) async {
    final fingerprint = user.deviceFingerprint;
    if (fingerprint == null || fingerprint.trim().isEmpty) return;
    try {
      await _firestore.collection('adminDevices').doc(fingerprint).set({
        'authorized': true,
        'fingerprint': fingerprint,
        'userId': user.id,
        'email': user.email,
        'displayName': user.displayName,
        'label': 'جهاز المشرف ${user.displayName}',
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  /// إلغاء اعتماد جهاز مستخدم عند سحب الإدارة منه
  Future<void> revokeUserDevice(AppUser user) async {
    final fingerprint = user.deviceFingerprint;
    if (fingerprint == null || fingerprint.trim().isEmpty) return;
    try {
      await _firestore.collection('adminDevices').doc(fingerprint).delete();
    } catch (_) {}
  }

  /// اعتماد بصمة جهاز يدوياً
  Future<void> authorizeFingerprint(String fingerprint, {String? label}) async {
    final clean = fingerprint.trim();
    if (clean.isEmpty) return;
    try {
      await _firestore.collection('adminDevices').doc(clean).set({
        'authorized': true,
        'fingerprint': clean,
        'label': label ?? 'جهاز مصرح',
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  /// إلغاء اعتماد بصمة جهاز
  Future<void> revokeFingerprint(String fingerprint) async {
    final clean = fingerprint.trim();
    if (clean.isEmpty) return;
    try {
      await _firestore.collection('adminDevices').doc(clean).delete();
    } catch (_) {}
  }

  /// الحصول على قائمة الأجهزة المصرحة
  Stream<List<AdminDeviceModel>> watchAuthorizedDevices() {
    return _firestore
        .collection('adminDevices')
        .where('authorized', isEqualTo: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return AdminDeviceModel.fromFirestore(doc.data(), doc.id);
      }).toList();
    });
  }

  Future<void> _saveLocalAuthorization(String fingerprint) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefTrustedKey, true);
      await prefs.setString(_prefFingerprintKey, fingerprint);
    } catch (_) {}
  }

  /// يمحو الراية المحلية — يُستدعى حين يقول الخادم إن الجهاز لم يبق مصرّحاً.
  ///
  /// **ولا يُبتلع خطؤه بصمت:** لو فشل المحو وبقيت الراية، عاد الجهاز المصرّح
  /// سابقاً إلى العمل عند أول انقطاع شبكة. نُبلّغ `false` ليقرّر المستدعي.
  Future<bool> _clearLocalAuthorization() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefTrustedKey);
      await prefs.remove(_prefFingerprintKey);
      return true;
    } catch (_) {
      return false;
    }
  }
}
