import 'package:cloud_firestore/cloud_firestore.dart';

enum Gender { male, female, preferNotToSay }

enum Presence { online, offline, away }

/// يحدد من يحق له بدء مراسلة خاصة أو طلب الانضمام إلى غرف اللاعب.
enum PlayerPrivacy { everyone, friendsOnly }

/// يحدد من يحق له الاتصال الصوتي الخاص باللاعب.
/// الافتراضي للأمان والخصوصية: الأصدقاء فقط.
enum CallPrivacy { friendsOnly, everyone, nobody }

CallPrivacy parseCallPrivacy(String? value) => CallPrivacy.values.firstWhere(
  (privacy) => privacy.name == value,
  orElse: () => CallPrivacy.friendsOnly,
);

class AppUser {
  const AppUser({
    required this.id,
    required this.email,
    required this.displayName,
    required this.handle,
    required this.gender,
    this.birthDate,
    required this.bio,
    required this.presence,
    this.country = '',
    this.joinedAt,
    this.messagePrivacy = PlayerPrivacy.everyone,
    this.roomJoinPrivacy = PlayerPrivacy.everyone,
    this.callPrivacy = CallPrivacy.friendsOnly,
    this.invisibleMode = false,
    this.showMessageTextInNotifications = false,
    this.deviceFingerprint,
    this.isAdmin = false,
    this.isBanned = false,
  });

  final String id;
  final String email;
  final String displayName;
  final String handle;
  final Gender gender;

  /// تاريخ الميلاد — **اختياري، ولم يُعد يُجمع ولا يُعرض.**
  ///
  /// كان `required` وتُجمع في نافذة استكمال الملف وتُعرض في الملفات العامة،
  /// فأُزيلت من الواجهات كلها (`profile_setup_screen` · `edit_profile_screen` ·
  /// `profile_screen` · `public_profile_screen`). وأُبقي الحقل **قابلاً للقراءة**
  /// لأن وثائق المستخدمين القدامى تحمله، وكتابته أُزيلت من `save()` —
  /// فالحساب الجديد لا يحمل تاريخاً أصلاً بدل أن يحمل تاريخاً مزيفاً.
  /// والقواعد تُبقي `birthDate` في قائمة الحقول المسموحة (انظر `firestore.rules`):
  /// حذفه منها يمنع إصدارات أقدم من حفظ الملف الشخصي.
  final DateTime? birthDate;
  final String bio;
  final Presence presence;
  final String country;
  final DateTime? joinedAt;
  final PlayerPrivacy messagePrivacy;
  final PlayerPrivacy roomJoinPrivacy;
  final CallPrivacy callPrivacy;
  final bool invisibleMode;

  /// هل تسمح خصوصية اللاعب باستقبال مكالمة صوتية خاصة من هذا الطرف؟
  bool allowsCallFrom({required bool isFriend, required bool isBlocked}) {
    if (isBlocked || isBanned) return false;
    return switch (callPrivacy) {
      CallPrivacy.everyone => true,
      CallPrivacy.friendsOnly => isFriend,
      CallPrivacy.nobody => false,
    };
  }

  /// v12 (قرار المالك): نص الرسالة في الإشعار **مطفأ افتراضياً** للجميع.
  /// الغياب يعني `false`، ولا يُفعَّل إلا من الإعدادات > الخصوصية.
  final bool showMessageTextInNotifications;
  final String? deviceFingerprint;
  final bool isAdmin;

  /// هل الحساب محظور على الخادم؟
  ///
  /// **ولماذا حقل على وثيقة المستخدم لا قائمة محلية:** كانت حالة الحظر تعيش
  /// في `SharedPreferences` على جهاز المسؤول وحده، فمسؤول على جهاز آخر يرى
  /// الجميع غير محظورين — ويسطّع الزر على محظور فيُرسل أمراً هو عكسه. والحقل
  /// يكتبه الخادم (Admin SDK يتجاوز القواعد) عند الحظر وفكّه، فيقرأه كل مسؤول
  /// وكل جهاز. والقائمة المحلية تبقى للتسمية وللعمل بلا شبكة.
  final bool isBanned;

  /// تحويل آمن من Firestore مع تحقق null/empty و defaults متوافقة مع firestore.rules
  factory AppUser.fromData({
    required String id,
    required Map<String, dynamic> data,
  }) {
    String str(dynamic v, String fallback) {
      if (v is String) {
        final t = v.trim();
        if (t.isNotEmpty) return t;
      }
      return fallback;
    }

    final rawDisplay = data['displayName'];
    final display = (rawDisplay is String && rawDisplay.trim().isNotEmpty)
        ? rawDisplay.trim()
        : 'مستخدم';
    // firestore.rules: handle <=100, displayName 1..100
    final safeDisplay = display.length > 100 ? display.substring(0, 100) : display;

    final rawHandle = data['handle'];
    String safeHandle = '';
    if (rawHandle is String) {
      final t = rawHandle.trim().toLowerCase();
      if (t.isNotEmpty) safeHandle = t.length > 100 ? t.substring(0, 100) : t;
    }

    final rawCountry = data['country'];
    String safeCountry = '';
    if (rawCountry is String) {
      final t = rawCountry.trim();
      if (t.isNotEmpty) safeCountry = t.length > 50 ? t.substring(0, 50) : t;
    }

    DateTime? parsedJoinedAt;
    final rawJoined = data['joinedAt'];
    if (rawJoined is Timestamp) {
      parsedJoinedAt = rawJoined.toDate().toUtc();
    } else if (rawJoined is DateTime) {
      parsedJoinedAt = rawJoined.toUtc();
    } else if (rawJoined is String) {
      parsedJoinedAt = DateTime.tryParse(rawJoined)?.toUtc();
    }

    final email = str(data['email'], '');
    final bioRaw = data['bio'];
    final bio = bioRaw is String
        ? (bioRaw.trim().length > 500 ? bioRaw.trim().substring(0, 500) : bioRaw.trim())
        : '';

    return AppUser(
      id: id,
      email: email,
      displayName: safeDisplay,
      handle: safeHandle,
      gender: _genderFrom(data['gender'] as String?),
      birthDate: _optionalDate(data['birthDate']),
      bio: bio,
      presence: _presenceFrom(data['presence'] as String?),
      country: safeCountry,
      joinedAt: parsedJoinedAt,
      messagePrivacy: _privacyFrom(data['messagePrivacy'] as String?),
      roomJoinPrivacy: _privacyFrom(data['roomJoinPrivacy'] as String?),
      callPrivacy: parseCallPrivacy(data['callPrivacy'] as String?),
      invisibleMode: data['invisibleMode'] == true,
      showMessageTextInNotifications:
          data['showMessageTextInNotifications'] == true,
      deviceFingerprint: data['deviceFingerprint'] as String?,
      isAdmin: isSystemAdmin(email: email, role: data['role'] as String?),
      isBanned: data['isBanned'] == true,
    );
  }

  /// هل هذا الحساب مسؤول؟
  ///
  /// **الترتيب مقصود، والقاعدة:** من عيّنته أنت مديراً **يساوي حسابك تماماً**.
  /// فالمصدر الأول هو حقل `role` في الوثيقة (`UserProfileRepository.setRole`
  /// يكتبه من شاشة الإدارة)، لأن هذا هو المسار الذي تستطيع أنت إنشاء مديرين
  /// به. أما قائمة البريد فهي **مسار تمهيدي (bootstrap)** فقط — وُجدت لتفادي
  /// مشكلة الدجاجة والبيضة يوم لم يكن هناك مسؤول في قاعدة البيانات ليُعيِّن
  /// أول مسؤول. ولذلك:
  ///
  /// - `role == 'admin'` ⇒ مدير، أيّا كان بريده.
  /// - وإلا فالبريد في القائمة ⇒ مدير (لأجل التقوية الأولية).
  ///
  /// **والحدّ الذي يجب ألا يُنسى:** شاشة الإدارة **على العميل** كانت تعتمد
  /// القائمة وحدها، فمن عيّنته مديراً كان `role` عنده `admin` ومع ذلك **لا
  /// يرى مركز الإدارة** — أي أن التعيين كان يبدو ناجحاً ويفشل فعلياً. وهذا
  /// الدمج يُصلح ذلك.
  ///
  /// **وتذكّر أن الحماية الحقيقية على الخادم لا هنا:** `verifyFirebaseUser`
  /// يقرأ الدور من الوثيقة أيضاً، وقواعد Firestore تقبل `role == 'admin'`
  /// أو البريد. فالعميل للعرض، والخادم للسلطة.
  ///
  /// **v9 — `emailVerified`:** الخادم (القواعد و`verifyFirebaseUser`) لا يمنح
  /// مشرف البريد الأساسي إلا لبريد **موثَّق**. فمن توفّر عنده الحالة (من
  /// `FirebaseAuth.currentUser`) يمرّرها، وغير الموثَّق **لا** يُعامَل مشرفاً
  /// بالبريد (العرض يطابق السلطة). والقيمة `null` (غير معلومة) تُبقي السلوك
  /// القديم: العميل للعرض فقط، والسلطة للخادم.
  static bool isSystemAdmin({String? email, String? role, bool? emailVerified}) {
    // المسار الأساسي: التعيين الفعلي من شاشة الإدارة.
    if (role == 'admin') return true;
    // المسار التمهيدي: البريد الأساسي — يبقى للأمان لو ضاع حقل الدور.
    if (email == null) return false;
    if (emailVerified == false) return false;
    final clean = email.trim().toLowerCase();
    return clean == 'oussammatouil@gmail.com' ||
        clean == 'andersonwiliam280@gmail.com';
  }

  Map<String, dynamic> toData() {
    final display = displayName.trim();
    final handleNorm = handle.trim().toLowerCase();
    final countryNorm = country.trim();
    final bioNorm = bio.trim();
    // v9: `email` و`deviceFingerprint` لا يدخلان وثيقة `users` العامة؛ يُكتبان
    // في `users/{uid}/private/profile` (انظر `UserProfileRepository.save`).
    return {
      'displayName': display.isEmpty ? 'مستخدم' : (display.length > 100 ? display.substring(0, 100) : display),
      'handle': handleNorm.length > 100 ? handleNorm.substring(0, 100) : handleNorm,
      'gender': gender.name,
      // `birthDate` لا يُكتب: لم يعد يُجمع ولا يُعرض. والقواعد تسمح به لمن
      // يحمله من الإصدارات الأقدم، ولا تشترطه على أحد.
      'bio': bioNorm.length > 500 ? bioNorm.substring(0, 500) : bioNorm,
      'presence': presence.name,
      'country': countryNorm.length > 50 ? countryNorm.substring(0, 50) : countryNorm,
      if (joinedAt != null) 'joinedAt': Timestamp.fromDate(joinedAt!.toUtc()) else 'joinedAt': FieldValue.serverTimestamp(),
      'messagePrivacy': messagePrivacy.name,
      'roomJoinPrivacy': roomJoinPrivacy.name,
      'callPrivacy': callPrivacy.name,
      'invisibleMode': invisibleMode,
      'showMessageTextInNotifications': showMessageTextInNotifications,
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  AppUser copyWith({
    String? email,
    String? displayName,
    String? handle,
    Gender? gender,
    DateTime? birthDate,
    String? bio,
    Presence? presence,
    String? country,
    DateTime? joinedAt,
    PlayerPrivacy? messagePrivacy,
    PlayerPrivacy? roomJoinPrivacy,
    CallPrivacy? callPrivacy,
    bool? invisibleMode,
    bool? showMessageTextInNotifications,
    String? deviceFingerprint,
    bool? isAdmin,
    bool? isBanned,
  }) {
    return AppUser(
      id: id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      handle: handle ?? this.handle,
      gender: gender ?? this.gender,
      birthDate: birthDate ?? this.birthDate,
      bio: bio ?? this.bio,
      presence: presence ?? this.presence,
      country: country ?? this.country,
      joinedAt: joinedAt ?? this.joinedAt,
      messagePrivacy: messagePrivacy ?? this.messagePrivacy,
      roomJoinPrivacy: roomJoinPrivacy ?? this.roomJoinPrivacy,
      callPrivacy: callPrivacy ?? this.callPrivacy,
      invisibleMode: invisibleMode ?? this.invisibleMode,
      showMessageTextInNotifications: showMessageTextInNotifications ??
          this.showMessageTextInNotifications,
      deviceFingerprint: deviceFingerprint ?? this.deviceFingerprint,
      isAdmin: isAdmin ?? this.isAdmin,
      isBanned: isBanned ?? this.isBanned,
    );
  }
}

Gender _genderFrom(String? value) => Gender.values.firstWhere(
      (g) => g.name == value,
      orElse: () => Gender.preferNotToSay,
    );

/// تحويل آمن لتاريخ اختياري من Firestore.
///
/// يعيد `null` بدل تاريخ بديل مخترع: الحقل لم يعد يُجمع، و«لا تاريخ» حالة
/// صحيحة لا نقص. وقد كان `DateTime(2000)` يُخفي ذلك فيبدو كل حساب بلا تاريخ
/// مولوداً في ٢٠٠٠.
DateTime? _optionalDate(dynamic value) {
  if (value is Timestamp) return value.toDate().toUtc();
  if (value is DateTime) return value.toUtc();
  if (value is String) return DateTime.tryParse(value)?.toUtc();
  return null;
}

Presence _presenceFrom(String? value) => Presence.values.firstWhere(
      (p) => p.name == value,
      orElse: () => Presence.offline,
    );

PlayerPrivacy _privacyFrom(String? value) => PlayerPrivacy.values.firstWhere(
      (p) => p.name == value,
      orElse: () => PlayerPrivacy.everyone,
    );
