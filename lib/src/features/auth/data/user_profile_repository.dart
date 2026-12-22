import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_runtime.dart';
import '../../../shared/models/app_user.dart';

abstract interface class UserProfileRepository {
  Future<AppUser?> findById(String userId);
  Future<void> save(AppUser user);
  Future<void> ensureJoinedAt(String userId);
  Future<void> setPresence(String userId, Presence presence);

  /// يسجّل بصمة الجهاز على وثيقة اللاعب. الخادم يقرؤها لحظة الحظر ليعرف أي
  /// جهاز يُحظر — فبدونها يُحظر الحساب وحده، وهو ما يُلتفّ عليه بحساب جديد
  /// أو بإعادة التثبيت.
  Future<void> setDeviceFingerprint(String userId, String fingerprint);
  Stream<List<AppUser>> watchAllUsers();

  /// عدد أقصى لوثائق المستخدمين في اشتراك واحد.
  ///
  /// **ولماذا سقف أصلاً:** كان `watchAllUsers` يشترك في **كل** وثائق
  /// `users` بلا حدّ. وكل وثيقة تُقرأ في كل تغيير لأي مستخدم (حضور، اسم،
  /// صورة) وتُعاد قراءتها لكل جهاز مسؤول مفتوح. فالكلفة تنمو مع عدد
  /// المسجّلين × عدد الأجهزة، وتصير الشاشة أبطأ كلما نما التطبيق — وهو نموّ
  /// لا يُلاحَظ في البداية ويصير عطلاً عند الألف الأول.
  ///
  /// **والسقف ٥٠٠ مرتّب بالأحدث:** الأحدث هم من يحتاج المسؤول رؤيتهم
  /// (شكوى اليوم، حساب أُنشئ الآن). والبحث يبقى داخل المحمَّل، والواجهة
  /// تُعلن أن القائمة مقتطعة بدل أن تقول «إجمالي المستخدمين» وهي لا تعرف
  /// الإجمالي. انظر `_AdminUsersTab`.
  static const int watchAllUsersLimit = 500;

  /// يشترك في وثيقة لاعب **واحد** — لرصد الحظر لحظة وقوعه لا عند إعادة الفتح.
  ///
  /// **ولماذا اشتراك لا قراءة:** الحظر يقع على المستخدم وهو داخل التطبيق،
  /// و`isBanned` يكتبه الخادم. فبلا اشتراك لا يعلم المحظور إلا حين يغلق
  /// التطبيق ويفتحه — وقد يكون في غرفة أو مكالمة في تلك الأثناء.
  Stream<AppUser?> watchUser(String userId);

  /// يقرأ `activeRoomId` من وثيقة اللاعب — قراءة **واحدة** لا اشتراك.
  ///
  /// لماذا دالة مستقلة ولا حقل في `AppUser`؟ لأن الحقل يُكتب من الخادم وحده
  /// (مسار الحضور في `firestore.rules` يسمح بـ`presence`/`presenceUpdatedAt`/
  /// `activeRoomId` فقط)، وهو لحظيّ بطبيعته: يهمّ **الآن** لا عند بناء الملف.
  /// فوضعه في `AppUser` كان سيُوهم بأنه جزء من هوية اللاعب ويُخزّن في الكاش.
  ///
  /// تعيد `null` إن لم يكن اللاعب في أي غرفة، أو إن غاب الحقل.
  Future<String?> findActiveRoomId(String userId);

  /// يضبط حقل `role` على وثيقة اللاعب (`admin` أو `user`).
  ///
  /// **وهذا الحقل سلطوي:** `firestore.rules` تمنح صلاحية المشرف من `role`
  /// لا من البريد وحده، فكتابته تُرقّي أو تُسقط صلاحية حقيقية. ولذلك كان
  /// مكانه الخطأ في الواجهة أخطر من مجرد خرق معماري.
  ///
  /// **ولا يُكتب إلا بعد نجاح الإجراء على الخادم:** الخادم هو من يجيز
  /// الإجراء (يتحقق من المشرف الحالي ثم يبثّ التغيير). فالكتابة هنا
  /// **موازنة محلية** لقائمة العرض كي لا تنتظر إعادة قراءة Firestore،
  /// وليست مصدر الصلاحية. ولهذا يتجاهل المستدعي فشلها.
  Future<void> setRole(String userId, {required bool admin});
}

final userProfileByIdProvider = FutureProvider.autoDispose
    .family<AppUser?, String>(
      (ref, userId) =>
          ref.watch(userProfileRepositoryProvider).findById(userId),
    );

final allUsersProvider = StreamProvider.autoDispose<List<AppUser>>((ref) {
  return ref.watch(userProfileRepositoryProvider).watchAllUsers();
});

final userProfileRepositoryProvider = Provider<UserProfileRepository>((ref) {
  return ref.watch(firebaseRuntimeProvider).isReady
      ? FirestoreUserProfileRepository(FirebaseFirestore.instance)
      : InMemoryUserProfileRepository();
});

class InMemoryUserProfileRepository implements UserProfileRepository {
  final Map<String, AppUser> _users = {};

  @override
  Future<AppUser?> findById(String userId) async => _users[userId];

  @override
  Future<void> save(AppUser user) async => _users[user.id] = user;

  @override
  Future<void> ensureJoinedAt(String userId) async {
    final user = _users[userId];
    if (user != null && user.joinedAt == null) {
      _users[userId] = user.copyWith(joinedAt: DateTime.now().toUtc());
    }
  }

  @override
  Future<void> setPresence(String userId, Presence presence) async {
    final user = _users[userId];
    if (user != null) {
      _users[userId] = user.copyWith(presence: presence);
    }
  }

  @override
  Future<void> setDeviceFingerprint(String userId, String fingerprint) async {
    final user = _users[userId];
    if (user != null) {
      _users[userId] = user.copyWith(deviceFingerprint: fingerprint);
    }
  }

  @override
  Stream<List<AppUser>> watchAllUsers() async* {
    yield _users.values.toList();
  }

  /// النسخة الاحتياطية: قيمة واحدة، فلا خادم يغيّر الحظر تحتها.
  @override
  Stream<AppUser?> watchUser(String userId) async* {
    yield _users[userId];
  }

  /// النسخة الاحتياطية (بلا Firebase) لا خادمَ فيها يكتب `activeRoomId`،
  /// فلا غرفة نشطة أبداً. اللاعب يُوجَّه لمسارات الغرف العادية.
  @override
  Future<String?> findActiveRoomId(String userId) async => null;

  /// لا دور في النسخة الاحتياطية: لا خادم يجيزه، ومحلياً لا معنى لترقية
  /// حساب — فالحقل يُقرأ من الوثيقة عند التحميل لا من هنا.
  @override
  Future<void> setRole(String userId, {required bool admin}) async {}
}

class FirestoreUserProfileRepository implements UserProfileRepository {
  FirestoreUserProfileRepository(this._firestore, {String? Function()? currentUserId})
    : _currentUserId =
          currentUserId ?? (() => FirebaseAuth.instance.currentUser?.uid);

  final FirebaseFirestore _firestore;
  final String? Function() _currentUserId;

  /// الحقول الخاصة التي صارت في `users/{uid}/private/profile` (v9).
  ///
  /// **ولماذا:** وثيقة `users/{uid}` يقرؤها كل مسجّل، فكانت تحمل بريد اللاعب
  /// وتاريخ ميلاده وبصمة جهازه لكل من يعرف معرّفه. الآن تُقرأ الخاصة لصاحبها
  /// وللمشرف وحدهما (`firestore.rules` ← `match /private`).
  static const privateFieldNames = ['email', 'birthDate', 'deviceFingerprint'];

  DocumentReference<Map<String, dynamic>> _privateRef(String userId) =>
      _firestore.collection('users').doc(userId).collection('private').doc('profile');

  bool _isSelf(String userId) {
    final uid = _currentUserId();
    return uid != null && uid == userId;
  }

  /// يقرأ الوثيقة الخاصة. الفشل (لا صلاحية، لا شبكة) ⇒ `null` لا استثناء:
  /// الغياب يعني «لم تُرحَّل بعد» وتبقى الحقول القديمة في وثيقة `users`.
  Future<Map<String, dynamic>?> _readPrivate(String userId) async {
    try {
      final snapshot = await _privateRef(userId).get();
      return snapshot.data();
    } catch (_) {
      return null;
    }
  }

  /// يدمج الخاص فوق العام: الخاص هو المصدر، والقديم احتياط لحساب لم يُرحَّل.
  static Map<String, dynamic> mergePrivate(
    Map<String, dynamic> publicData,
    Map<String, dynamic>? privateData,
  ) {
    if (privateData == null || privateData.isEmpty) return publicData;
    final merged = <String, dynamic>{...publicData};
    for (final field in privateFieldNames) {
      final value = privateData[field];
      if (value != null) merged[field] = value;
    }
    return merged;
  }

  @override
  Stream<List<AppUser>> watchAllUsers() {
    // **الترتيب قبل الحدّ، لا بعده.** لو حدّدنا بلا `orderBy` لكانت الخمسمئة
    // «أي خمسمئة» — اختياراً يعتمد على ترتيب المعرّفات الداخلي، فيغيب مستخدم
    // عشوائياً من قائمة المسؤول بلا سبب ظاهر. وبالترتيب صار المعنى «الأحدث
    // تسجيلاً»، وهو ما يريده المسؤول فعلاً.
    //
    // **وحدّ معروف:** الوثائق القديمة جداً التي لا تحمل `joinedAt` يستثنيها
    // `orderBy` (سلوك Firestore: الوثيقة بلا الحقل لا تدخل الترتيب). و
    // `ensureJoinedAt` يكتب الحقل عند أول جلسة لكل حساب، فالمتأثر بها هو
    // حساب لم يسجّل دخوله منذ إضافة الحقل. والواجهة تُعلن أن القائمة مقتطعة.
    // v9: البريد والبصمة وتاريخ الميلاد في `private/profile`؛ يجلبها المشرف
    // بقراءة واحدة لـ`collectionGroup('private')` (قاعدة المشرف وحده) تُخزَّن
    // في الذاكرة لهذا الاشتراك، وتُعاد عند ظهور مستخدم جديد (كحدّ أقصى مرة في
    // الدقيقة) — فلا إعادة قراءة مع كل تغيير حضور.
    var privateByUid = <String, Map<String, dynamic>>{};
    DateTime? loadedAt;
    Future<void> refreshPrivate() async {
      try {
        final snapshot = await _firestore.collectionGroup('private').get();
        final next = <String, Map<String, dynamic>>{};
        for (final doc in snapshot.docs) {
          if (doc.id != 'profile') continue;
          final owner = doc.reference.parent.parent?.id;
          if (owner != null) next[owner] = doc.data();
        }
        privateByUid = next;
      } catch (_) {
        // لا صلاحية (ليس مشرفاً) أو لا شبكة: تبقى الحقول القديمة إن وُجدت.
      }
      loadedAt = DateTime.now();
    }

    return _firestore
        .collection('users')
        .orderBy('joinedAt', descending: true)
        .limit(UserProfileRepository.watchAllUsersLimit)
        .snapshots()
        .asyncMap((snapshot) async {
      final hasUnknown = snapshot.docs.any((d) => !privateByUid.containsKey(d.id));
      final stale = loadedAt == null ||
          DateTime.now().difference(loadedAt!) > const Duration(minutes: 1);
      if (loadedAt == null || (hasUnknown && stale)) await refreshPrivate();
      final users = snapshot.docs
          .map((doc) => AppUser.fromData(
                id: doc.id,
                data: mergePrivate(doc.data(), privateByUid[doc.id]),
              ))
          .toList();
      users.sort((a, b) {
        final aTime = a.joinedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bTime = b.joinedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bTime.compareTo(aTime);
      });
      return users;
    });
  }

  @override
  Stream<AppUser?> watchUser(String userId) {
    // v9: لصاحب الحساب وحده تُدمج الوثيقة الخاصة (تُقرأ مرة واحدة لكل اشتراك).
    Map<String, dynamic>? privateData;
    var privateLoaded = false;
    return _firestore.collection('users').doc(userId).snapshots().asyncMap((doc) async {
      if (!doc.exists) return null;
      if (!privateLoaded && _isSelf(userId)) {
        privateData = await _readPrivate(userId);
        privateLoaded = true;
      }
      return AppUser.fromData(
        id: doc.id,
        data: mergePrivate(doc.data() ?? const {}, privateData),
      );
    });
  }

  @override
  Future<AppUser?> findById(String userId) async {
    final snapshot = await _firestore.collection('users').doc(userId).get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) {
      return null;
    }
    // v9: الوثيقة الخاصة لصاحب الحساب وحده (غيره لا يملك صلاحية قراءتها).
    final privateData = _isSelf(userId) ? await _readPrivate(userId) : null;
    return AppUser.fromData(id: snapshot.id, data: mergePrivate(data, privateData));
  }

  @override
  Future<void> save(AppUser user) async {
    // Client-side validation mirroring Firestore rules to avoid rejected writes.
    final display = user.displayName.trim();
    final handle = user.handle.trim();
    final country = user.country.trim();
    final bio = user.bio.trim();
    if (display.isEmpty || display.runes.length > 100) {
      throw StateError('اسم العرض يجب أن يكون بين حرف و 100 حرف.');
    }
    if (handle.runes.length > 100) {
      throw StateError('المعرّف يجب ألا يتجاوز 100 حرف.');
    }
    if (bio.runes.length > 500) {
      throw StateError('النبذة يجب ألا تتجاوز 500 حرف.');
    }
    if (country.isEmpty || country.runes.length > 50) {
      throw StateError('الدولة مطلوبة ويجب ألا تتجاوز 50 حرفاً.');
    }
    if (user.email.trim().isEmpty) {
      throw StateError('البريد الإلكتروني مطلوب.');
    }
    final previousHandle = await _ensureHandleAvailable(user.id, handle);
    final batch = _firestore.batch();
    batch.set(_firestore.collection('users').doc(user.id), {
      'displayName': display,
      'handle': handle.toLowerCase(),
      'gender': user.gender.name,
      // `birthDate` أُزيل من الكتابة: لم يعد يُجمع في نافذة استكمال الملف ولا
      // يُعرض في أي ملف شخصي. ووثائق القدامى تحمله كما هو ولا يُمسّ.
      'bio': bio,
      // **المتخفّي يُكتب `offline` حتى لو كان الحضور المحلي `online`.**
      // كان هذا السطر يكتب `user.presence.name` وحده، فمن فعّل «وضع التخفي»
      // بقي حضوره في الوثيقة `online` — و`user_directory.js` يبني قائمة
      // «المتصلون الآن» من هذا الحقل بالضبط. فالخصوصية كانت تُفعَّل في
      // الواجهة وحدها، والخادم يعرض صاحبها للجميع. والقاعدة هنا لا في
      // الشاشة: أي مسار يحفظ الملف (إكمال، تعديل، خصوصية) يمرّ من هنا.
      'presence': user.invisibleMode ? Presence.offline.name : user.presence.name,
      'country': country,
      if (user.joinedAt == null) 'joinedAt': FieldValue.serverTimestamp(),
      // البصمة تُكتب هنا **إن كان الكائن المحلي يحملها** — وهو ما يتحقق من الجلسة
      // الثانية فصاعداً، لأن التحميل يقرأها من الوثيقة. أمّا **أول** إكمال للملف
      // فالكائن المحلي لا يحملها بعد، فتتكفّل بها
      // `_recordDeviceFingerprint(..., documentComplete: true)` في `session_controller`
      // **بعد** `save` مباشرة. فلا تَعتمد على هذا السطر وحده.
      // v9: البصمة والبريد يُكتبان في الوثيقة الخاصة أدناه لا هنا.
      'messagePrivacy': user.messagePrivacy.name,
      'roomJoinPrivacy': user.roomJoinPrivacy.name,
      'callPrivacy': user.callPrivacy.name,
      // **الحقل الذي كان يُنسى:** `AppUser.toData()` يكتبه و`firestore.rules`
      // تسمح به (السطر 648)، لكن `save` تبني خريطتها يدوياً فأسقطته. فكان
      // تفعيل «وضع التخفي» يعيش في الذاكرة حتى إعادة تشغيل التطبيق ثم يضيع،
      // ويعود صاحبه ظاهراً لكل من يفتح «المتصلون الآن».
      'invisibleMode': user.invisibleMode,
      // v12: خيار نص الإشعار (الخادم يقرؤه؛ الغياب = مطفأ).
      'showMessageTextInNotifications': user.showMessageTextInNotifications,
      // **الغرفة النشطة تُمسح مع التخفي، وإلا بقي أثر الغرفة.**
      //
      // `activeRoomId` يكتبه الخادم (`ApplicationPresenceObject`) عند كل
      // انتقال، ويمسحه عند `disconnected`. لكن طلب الانقطاع قد يفشل (شبكة)،
      // أو يُطلق ثم يُحفظ الملف بعده — فيبقى الحقل يشير إلى غرفة غادرها
      // صاحبها أو إلى غرفة هو فيها الآن. ومن فعّل التخفي تحديداً لا يجوز أن
      // يبقى في وثيقته «داخل غرفة كذا» يقرؤها من يفتح «المتصلون».
      if (user.invisibleMode) 'activeRoomId': '',
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    // **الخاص في الدفعة نفسها (ذرّياً):** البريد (وبصمة الجهاز إن وُجدت).
    batch.set(_privateRef(user.id), {
      'email': user.email.trim(),
      if (user.deviceFingerprint != null)
        'deviceFingerprint': user.deviceFingerprint,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await batch.commit();

    // **التحرير بعد نجاح الحفظ لا قبله:** لو حرّرنا المعرّف القديم قبل
    // الكتابة ثم فشلت الكتابة لَفقد صاحبه حجز معرّفه وهو ما زال يحمله.
    await _releasePreviousHandle(user.id, previousHandle);

    // ── مزامنة نسخة الصديق كاملةً، لا الاسم وحده ─────────────────────────
    //
    // **العطل الذي يُغلق:** كان يُحدَّث `profiles.<uid>.displayName` فقط.
    // وشاشتا الأصدقاء والملف العام تقرآن بيانات الصديق **من هذه النسخة**
    // (`friendships/{id}.profiles.<uid>`)، فكانتا تعرضان:
    //  - نبذة ودولة قديمتين بعد أن يعدّلهما صاحبها،
    //  - و«متصل» بعد أن يفعّل التخفي، لأن `presence` هنا لا يُكتب،
    //  - و«في غرفة كذا» بعد أن غادرها، لأن `activeRoomId` هنا لا يُمسح،
    //  - وسياسة خصوصية قديمة تُعرض لمن يقرّر هل يراسله.
    // أي أن نصف الملف الشخصي كان يُحدَّث ونصفه يتجمّد عند لحظة إنشاء الصداقة.
    //
    // **وقواعد Firestore تسمح بهذه المفاتيح تحديداً** (`match /friendships`:
    // فرع `profiles` بـ`hasOnly`)، فأي مفتاح زائد هنا يُسقط **الدفعة كلها**
    // بصمت لأن الاستثناء يُلتقط أدناه. فإضافة حقل هنا بلا تعديل القواعد
    // تُنتج عطلاً لا أثر له.
    try {
      final relationships = await _firestore
          .collection('friendships')
          .where('participants', arrayContains: user.id)
          .get();
      if (relationships.docs.isNotEmpty) {
        const chunkSize = 450;
        for (var start = 0; start < relationships.docs.length; start += chunkSize) {
          final end = (start + chunkSize).clamp(0, relationships.docs.length);
          final batch = _firestore.batch();
          for (var i = start; i < end; i++) {
            batch.update(relationships.docs[i].reference, {
              'profiles.${user.id}.displayName': display,
              'profiles.${user.id}.bio': bio,
              'profiles.${user.id}.country': country,
              'profiles.${user.id}.presence': user.invisibleMode
                  ? Presence.offline.name
                  : user.presence.name,
              // المسح صريح (`''`) لا حذف حقل: القواعد تقارن القيم، والحقل
              // المحذوف يجعل `profiles.<uid>.activeRoomId` غير معرّف في القراءة.
              if (user.invisibleMode) 'profiles.${user.id}.activeRoomId': '',
              'profiles.${user.id}.messagePrivacy': user.messagePrivacy.name,
              'profiles.${user.id}.roomJoinPrivacy': user.roomJoinPrivacy.name,
              'profiles.${user.id}.callPrivacy': user.callPrivacy.name,
            });
          }
          await batch.commit();
        }
      }
    } catch (_) {}

    // مزامنة الاسم الجديد في المحادثات المباشرة لتنعكس فوراً في قائمة الرسائل
    try {
      final conversations = await _firestore
          .collection('conversations')
          .where('participants', arrayContains: user.id)
          .get();
      if (conversations.docs.isNotEmpty) {
        const chunkSize = 450;
        for (var start = 0; start < conversations.docs.length; start += chunkSize) {
          final end = (start + chunkSize).clamp(0, conversations.docs.length);
          final batch = _firestore.batch();
          for (var i = start; i < end; i++) {
            batch.update(conversations.docs[i].reference, {
              'profiles.${user.id}.displayName': display,
            });
          }
          await batch.commit();
        }
      }
    } catch (_) {}
  }

  /// يرفض `@handle` يملكه لاعب آخر، قبل الكتابة، ويعيد المعرّف السابق عند
  /// تبديله ليُحرَّر بعد نجاح الحفظ.
  ///
  /// **والحجز في مجموعة `handles` لا باستعلام على `users`:** كان الفحص
  /// `where('handle' == …).limit(2)` على مجموعة المستخدمين، وهو عملية `list`
  /// — فاضطرت القواعد أن تُبقي سرد `users` مفتوحاً لكل مسجّل، أي أن بريد
  /// وتاريخ ميلاد وبصمة جهاز كل لاعب كانت متاحة للسحب الكامل. أُغلق ذلك
  /// في v8 (`allow list: if isAdmin()`)، وانتقل التفرّد إلى وثيقة
  /// `handles/{handle}` معرّفُها هو المعرّف المطبَّع نفسه: لا يمكن أن توجد
  /// وثيقتان بالمعرّف نفسه، فالتفرّد مفروض بنيوياً لا بالفحص.
  ///
  /// **والحجز داخل معاملة:** القراءة والكتابة ذرّيتان، فتُغلَق نافذة السباق
  /// التي كانت بين الفحص والكتابة — لاعبان يحجزان المعرّف نفسه في اللحظة
  /// نفسها، فتنجح معاملة واحدة وتُعاد الأخرى فتقرأ الحجز القائم وترفض.
  ///
  /// **ولماذا يُقرأ المعرّف الحالي أولاً:** التفرّد يُفرَض على **التبديل** لا
  /// على الحفظ. ولو فُرض على كل حفظ لَتعطّل حفظ الملف الشخصي عند كل من سبق
  /// أن تشارك معرّفه مع غيره قبل هذه الميزة — أي أن الإصلاح نفسه يصير عطلاً
  /// لبيانات قديمة. فمن يحفظ معرّفه الحالي كما هو يمرّ بلا حجز أصلاً.
  ///
  /// **والمعرّفات القديمة لا حجز لها:** من حمل معرّفه قبل هذه الميزة لا
  /// وثيقة له في `handles`، فيستطيع غيره حجزه نظرياً حتى أول تبديل. ولا
  /// يُحلّ ذلك من العميل: يحتاج تعبئةً خلفية بصلاحية المسؤول (Admin SDK).
  Future<String?> _ensureHandleAvailable(String userId, String handle) async {
    final normalized = handle.toLowerCase();
    if (normalized.isEmpty) return null;
    final own = await _firestore.collection('users').doc(userId).get();
    final current = (own.data()?['handle'] as String? ?? '').trim().toLowerCase();
    if (current == normalized) return null;
    final claim = _firestore.collection('handles').doc(normalized);
    await _firestore.runTransaction((transaction) async {
      final existing = await transaction.get(claim);
      final claimedBy = existing.data()?['uid'] as String?;
      if (existing.exists && claimedBy != userId) {
        throw StateError(
          'اسم المستخدم (@$normalized) مستخدم بالفعل، يرجى اختيار معرّف آخر.',
        );
      }
      transaction.set(claim, {
        'uid': userId,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
    return current.isEmpty ? null : current;
  }

  /// يحرّر حجز المعرّف السابق بعد نجاح حفظ الملف بالمعرّف الجديد.
  ///
  /// **وفشل التحرير مُبتلَع عمداً:** الحجز القديم يشير إلى صاحبه نفسه، فبقاؤه
  /// يحجز معرّفاً قديماً لصاحبه ولا يسرّب شيئاً ولا يكسر حفظاً لاحقاً —
  /// والإفراج المتأخر أفضل من إفشال حفظ نجح فعلاً.
  Future<void> _releasePreviousHandle(String userId, String? previous) async {
    if (previous == null || previous.isEmpty) return;
    try {
      await _firestore.collection('handles').doc(previous).delete();
    } catch (_) {}
  }

  @override
  Future<void> ensureJoinedAt(String userId) async {
    final reference = _firestore.collection('users').doc(userId);
    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (!snapshot.exists || snapshot.data()?['joinedAt'] != null) {
        return;
      }
      transaction.update(reference, {
        'joinedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Future<void> setPresence(String userId, Presence presence) async {
    await _firestore.collection('users').doc(userId).set({
      'presence': presence.name,
      'presenceUpdatedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    final relationships = await _firestore
        .collection('friendships')
        .where('participants', arrayContains: userId)
        .get();
    if (relationships.docs.isEmpty) {
      return;
    }
    // Firestore batch limit is 500 operations; chunk if needed.
    const chunkSize = 450;
    for (var start = 0; start < relationships.docs.length; start += chunkSize) {
      final end = (start + chunkSize).clamp(0, relationships.docs.length);
      final batch = _firestore.batch();
      for (var i = start; i < end; i++) {
        batch.update(relationships.docs[i].reference, {
          'profiles.$userId.presence': presence.name,
        });
      }
      await batch.commit();
    }
  }

  @override
  Future<void> setDeviceFingerprint(String userId, String fingerprint) async {
    // v9: في `users/{uid}/private/profile` (لا في الوثيقة العامة).
    await _privateRef(userId).set({
      'deviceFingerprint': fingerprint,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<String?> findActiveRoomId(String userId) async {
    final snapshot = await _firestore.collection('users').doc(userId).get();
    final data = snapshot.data();
    if (!snapshot.exists || data == null) return null;
    final value = data['activeRoomId'];
    if (value is! String || value.isEmpty) return null;
    return value;
  }

  @override
  Future<void> setRole(String userId, {required bool admin}) async {
    // `update` لا `set(merge)` عمداً: `role` حقل سلطوي، وكتابة حزمة كاملة
    // هنا قد تُفسد حقولاً أخرى إن تغيّر شكل الوثيقة. حقل واحد فقط يُمسّ.
    await _firestore.collection('users').doc(userId).update({
      'role': admin ? 'admin' : 'user',
    });
  }
}
