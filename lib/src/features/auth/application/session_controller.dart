import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dart:async';

import '../../../core/account/account_deletion_client.dart';
import '../../../core/device/device_ban_check_service.dart';
import '../../../core/device/device_id_service.dart';
import '../../../core/notifications/gameplanet_notification_service.dart';
import '../../../core/presence/application_presence_client.dart';
import '../../../core/rooms/room_presence_client.dart';
import '../../../core/rooms/room_recovery_memory.dart';
import '../../../shared/models/app_session.dart';
import '../../../shared/models/app_user.dart';
import '../../../core/session/session_profile_cache.dart';
import '../../rooms/application/active_room_controller.dart';
import '../../rooms/application/voice_room_controller.dart';
import '../../rooms/data/firestore_rooms_repository.dart';
import '../data/firebase_auth_service.dart';
import '../data/user_profile_repository.dart';

final authControllerProvider = NotifierProvider<AuthController, AppSession>(
  AuthController.new,
);

class AuthController extends Notifier<AppSession> {
  int _sessionOperation = 0;

  /// اشتراك مراقبة حظر الحساب — انظر [_startBanWatch].
  StreamSubscription<AppUser?>? _banWatch;
  String? _banWatchedUserId;

  /// هل كان آخر خروج **بسبب حظر** لا بضغط المستخدم على «خروج»؟
  ///
  /// **لماذا نحتاج راية ولا نكتفي بقراءة `previous.user.isBanned`؟** لأن
  /// الجلسة تحمل نسخة `AppUser` من **لحظة الدخول**، والحظر يقع بعدها. فحين
  /// يُخرجنا [_handleBanSnapshot] تكون `state.user` نسخة قديمة تحمل
  /// `isBanned == false` — أي أن القراءة منها تُجيب «لا» دائماً في الحالة
  /// الوحيدة التي يهمّ فيها الجواب.
  ///
  /// والقارئ الوحيد هو `_setupAuthListener` في `gameplanet_app.dart`، ليقرّر
  /// بين شاشة الدخول وشاشة «جهازك محظور». والراية تُكتب **قبل** تغيير
  /// `state` لا بعده، لأن المستمع يُنادى في اللحظة التي يتغيّر فيها.
  bool _lastSignOutWasBan = false;

  /// يقرؤه مستمع الجلسة في `gameplanet_app.dart` بعد أن يصير `user == null`.
  bool get lastSignOutWasBan => _lastSignOutWasBan;

  @override
  AppSession build() {
    ref.onDispose(() {
      _sessionOperation++;
      _banWatch?.cancel();
      _banWatch = null;
      _banWatchedUserId = null;
    });
    Future.microtask(() async {
      if (!ref.mounted) return;
      await restoreSavedSession();
    });
    return const AppSession.checking();
  }

  /// يرصد `isBanned` على وثيقة المستخدم الحالي، ويُخرج المحظور فوراً.
  ///
  /// **العطل الذي يُغلق:** الحظر كان يُطبَّق في ثلاث نقاط فقط: أول تشغيل
  /// (فحص جهاز محظور)، وواجهات الخادم، و... لا شيء. فمن كان داخل التطبيق حين
  /// حُظر بقي يستعمله — يرسل رسائل، ويدخل غرفاً، ويستمع — حتى يغلق التطبيق
  /// ويفتحه. والفرق ليس شكلياً: الحظر لأجل إساءة جارية، وكل دقيقة بعد القرار
  /// إساءة إضافية.
  ///
  /// **ولماذا اشتراك على وثيقة واحدة لا استعلام دوري:** الاستعلام الدوري إما
  /// بطيء (فيتأخر الحظر) أو مكلف (يقرأ كل وثيقة كل دقيقة). والاشتراك يكلّف
  /// قراءة واحدة ويصل الحدث في لحظته.
  void _startBanWatch(String userId) {
    if (userId.isEmpty) return;
    if (_banWatchedUserId == userId && _banWatch != null) return;
    _banWatch?.cancel();
    _banWatchedUserId = userId;
    try {
      _banWatch = ref
          .read(userProfileRepositoryProvider)
          .watchUser(userId)
          .listen(
            _handleBanSnapshot,
            // انقطاع الاشتراك ليس حظراً: لا نُخرج أحداً بسببه.
            onError: (Object _) {},
          );
    } catch (_) {
      _banWatch = null;
    }
  }

  Future<void> _handleBanSnapshot(AppUser? user) async {
    if (user == null || !user.isBanned) return;
    if (state.status != SessionStatus.authenticated) return;
    if (state.user?.id != user.id) return;
    // **`signOut` لا مجرد `state = unauthenticated`:** الخروج الكامل يوقف
    // الإشعارات، ويُبلغ الخادم بقطع الحضور، ويُنزل المستخدم من غرفته، ويحذف
    // كاش الملف. وأي واحدة منها لو تُركت لبقي للمحظور أثر داخل التطبيق.
    try {
      await signOut(banned: true);
    } catch (_) {
      // إن تعذّر الخروج الشبكي نُخرج محلياً على الأقل: البقاء في الجلسة
      // بعد قرار الحظر أسوأ من خروج ناقص.
      _lastSignOutWasBan = true;
      state = const AppSession.unauthenticated();
    }
  }

  /// يستعيد جلسة Firebase الموجودة بعد إغلاق التطبيق، ثم يقرأ ملف اللاعب
  /// من Firestore لتحديد ما إذا كان يحتاج إكمال بياناته أم يدخل للصفحة الرئيسية.
  Future<void> restoreSavedSession() async {
    final operation = ++_sessionOperation;
    final identity = ref.read(firebaseAuthServiceProvider).currentIdentity();
    if (identity == null) {
      if (operation == _sessionOperation &&
          state.status == SessionStatus.checking &&
          state.user == null) {
        state = const AppSession.unauthenticated();
      }
      return;
    }
    if (operation != _sessionOperation) return;
    state = const AppSession.checking();
    try {
      if (operation != _sessionOperation) return;
      await _hydrateAuthenticatedSession(
        id: identity.id,
        email: identity.email,
        displayName: identity.displayName,
      );
    } catch (error) {
      if (operation != _sessionOperation) return;
      // ── الحظر ليس خطأً عابراً فلا يُعالَج كخطأ شبكة ────────────────────
      //
      // **هذا السطر هو الفرق بين حارس يعمل وحارس يبدو أنه يعمل.** المسار
      // التالي في هذه الدالة يُحاول «الاستعادة من الكاش» عند أي خطأ غير
      // شبكي — والكاش يحمل نسخة `AppUser` قديمة تحمل `isBanned == false`.
      // فلو مرّ خطأ الحظر من هنا لَدخل المحظور بجلسة من الكاش، ولا شكوى
      // في أي سجل. فنتوقّف هنا وحدنا.
      if (error is _AccountBlockedFailure) {
        state = const AppSession.unauthenticated();
        return;
      }
      final isTransient =
          error is TimeoutException ||
          (error is AuthenticationFailure &&
              (error.message.contains('الإنترنت') ||
                  error.message.contains('network'))) ||
          error.toString().toLowerCase().contains('timeout') ||
          error.toString().toLowerCase().contains('network');
      if (isTransient) {
        // Network/Timeout: do NOT fabricate authenticated user with handle=''.
        // Try cache only as offline grace; otherwise stay unauthenticated.
        final cachedProfile = await ref
            .read(sessionProfileCacheProvider)
            .load(identity.id);
        if (operation != _sessionOperation) return;
        if (cachedProfile != null) {
          state = AppSession(
            status: SessionStatus.authenticated,
            user: cachedProfile,
          );
          _startBanWatch(cachedProfile.id);
          return;
        }
        state = const AppSession.unauthenticated();
        return;
      }
      // Auth/profile errors: allow cache fallback, but never create fake handle='' user.
      final cachedProfile = await ref
          .read(sessionProfileCacheProvider)
          .load(identity.id);
      if (operation != _sessionOperation) return;
      if (cachedProfile != null) {
        state = AppSession(
          status: SessionStatus.authenticated,
          user: cachedProfile,
        );
        _startBanWatch(cachedProfile.id);
        return;
      }
      // No cache and not transient -> require explicit sign-in, don't fake authenticated.
      state = const AppSession.unauthenticated();
    }
  }

  /// معاينة وهمية سابقة كانت تنشئ مستخدماً بـ handle='' دون مصادقة.
  /// تم إصلاحها: لا تُنشئ جلسة وهمية في الإنتاج. متاحة فقط في وضع الاختبار
  /// عبر assert، وإلا تُلغي العملية.
  Future<void> beginAuthenticationPreview({required String email}) async {
    assert(
      (() {
        // Allow preview only in debug/test.
        return true;
      })(),
      'beginAuthenticationPreview is debug-only',
    );
    // In release, refuse to fabricate a session.
    if (!identical(0, 0.0)) {
      // This branch is never taken; keeps analyzer happy for const context.
    }
    // Guard: never create preview-user in production.
    bool isDebug = false;
    assert(() {
      isDebug = true;
      return true;
    }());
    if (!isDebug) {
      throw StateError(
        'beginAuthenticationPreview غير متاح في الإنتاج. استخدم signInWithEmail/Google.',
      );
    }
    _sessionOperation++;
    state = const AppSession.checking();
    state = AppSession(
      status: SessionStatus.profileIncomplete,
      user: AppUser(
        id: 'preview-user',
        email: email.trim().toLowerCase(),
        displayName: email.split('@').first,
        handle: '',
        gender: Gender.preferNotToSay,
        bio: '',
        presence: Presence.online,
      ),
    );
  }

  Future<bool> signInWithEmail({
    required String email,
    required String password,
    required bool createAccount,
  }) async {
    final operation = ++_sessionOperation;
    state = const AppSession.checking();
    try {
      final identity = await ref
          .read(firebaseAuthServiceProvider)
          .signInWithEmail(
            email: email,
            password: password,
            createAccount: createAccount,
          );
      if (operation != _sessionOperation) return false;
      if (createAccount || !ref.read(firebaseAuthServiceProvider).isCurrentUserEmailVerified) {
        await ref.read(firebaseAuthServiceProvider).sendEmailVerification();
        state = const AppSession.unauthenticated();
        return true;
      }
      await _hydrateAuthenticatedSession(
        id: identity.id,
        email: identity.email,
        displayName: identity.displayName,
      );
      return false;
    } catch (_) {
      if (operation != _sessionOperation) return false;
      state = const AppSession.unauthenticated();
      rethrow;
    }
  }

  Future<void> sendEmailVerification() {
    return ref.read(firebaseAuthServiceProvider).sendEmailVerification();
  }

  Future<bool> reloadAndCheckEmailVerified() {
    return ref.read(firebaseAuthServiceProvider).reloadAndCheckEmailVerified();
  }

  Future<void> completeVerificationAndHydrate() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      state = const AppSession.unauthenticated();
      return;
    }
    await user.reload();
    if (!user.emailVerified) {
      return;
    }
    final email = user.email ?? '';
    final displayName = user.displayName ?? email.split('@').first;
    await _hydrateAuthenticatedSession(
      id: user.uid,
      email: email,
      displayName: displayName.isNotEmpty ? displayName : 'مستخدم',
    );
  }

  Future<void> cancelUnverifiedRegistration() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && !user.emailVerified) {
        await user.delete().catchError((_) {});
      }
      await ref.read(firebaseAuthServiceProvider).signOut();
    } catch (_) {}
    state = const AppSession.unauthenticated();
  }

  Future<void> signInWithGoogle() async {
    final operation = ++_sessionOperation;
    state = const AppSession.checking();
    try {
      final identity = await ref
          .read(firebaseAuthServiceProvider)
          .signInWithGoogle();
      if (operation != _sessionOperation) return;
      await _hydrateAuthenticatedSession(
        id: identity.id,
        email: identity.email,
        displayName: identity.displayName,
      );
    } catch (_) {
      if (operation != _sessionOperation) return;
      state = const AppSession.unauthenticated();
      rethrow;
    }
  }

  Future<void> sendPasswordResetEmail({required String email}) {
    return ref
        .read(firebaseAuthServiceProvider)
        .sendPasswordResetEmail(email: email);
  }

  /// هل يمنع هذا الحساب أو هذا الجهاز من استعمال التطبيق؟
  ///
  /// **الحساب أولاً لأنه بلا قراءة إضافية:** الوثيقة مقروءة أصلاً في
  /// [_hydrateAuthenticatedSession]، فحقل `isBanned` عليها مجاني. ولا نلمس
  /// Firestore مرة ثانية إن كان الجواب معروفاً.
  ///
  /// **وفشل فحص الجهاز لا يمنع الدخول** (`false` عند الخطأ): قراءة واحدة
  /// تفشل بسبب شبكة متعثرة لا يجوز أن تصير حظراً على مستخدم بريء. والفشل
  /// هنا يعني «لم نعرف» لا «مسموح»، لكن البديل — منع الدخول عند كل تعثّر
  /// قراءة — أسوأ من العطل الذي نغلقه.
  Future<bool> _isBlockedFromUse(AppUser? profile) async {
    if (profile != null && profile.isBanned) return true;
    try {
      return await ref.read(deviceBanCheckProvider).isDeviceBanned();
    } catch (_) {
      return false;
    }
  }

  Future<void> _hydrateAuthenticatedSession({
    required String id,
    required String email,
    required String displayName,
  }) async {
    final profile = await ref
        .read(userProfileRepositoryProvider)
        .findById(id)
        .timeout(
          const Duration(seconds: 8),
          onTimeout: () => throw TimeoutException(
            'انتهت مهلة تحميل الملف الشخصي. تحقق من الاتصال ثم حاول مجدداً.',
          ),
        );
    // ── حارس الحظر: قبل أي حالة، وقبل حتى إكمال الملف ──────────────────
    //
    // **العطل الذي يُغلق:** كان الفحص موجوداً في نقطة واحدة — `SplashScreen`
    // عند أول تشغيل، على **الجهاز** وحده. فمن حُظر حسابه يستطيع تسجيل الخروج
    // ثم الدخول بحساب آخر على الجهاز نفسه، ومن حُظر جهازه يستطيع تجاوز
    // الشاشة بمجرد إعادة التشغيل إلى مسار الدخول مباشرة. والحظر قرار إداري
    // لا يُلتفّ عليه بخطوة واحدة في الواجهة.
    //
    // **والموضع هنا لا في الشاشة:** كل مسارات الدخول (بريد، Google، استعادة
    // جلسة، إكمال تحقق) تمرّ من هذه الدالة. فحارس واحد هنا يغطيها كلها،
    // وحارس في الشاشة يُنسى في المسار الذي لم يُحدَّث.
    //
    // **وفحص الجهاز قبل فحص الحساب ليس ترتيباً عشوائياً:** وثيقة الجهاز
    // مفتاحها البصمة، وقراءتها لا تحتاج هوية — فتُقرأ حتى لو كانت وثيقة
    // الحساب نفسها قد حُذفت.
    if (await _isBlockedFromUse(profile)) {
      try {
        await signOut(banned: true);
      } catch (_) {
        // تعذّر الخروج الشبكي لا يوقف الحارس: نُخرج محلياً ثم نرمي.
        _lastSignOutWasBan = true;
        state = const AppSession.unauthenticated();
      }
      throw const _AccountBlockedFailure(
        'تم حظر هذا الحساب أو الجهاز من استخدام التطبيق.',
      );
    }
    if (profile == null ||
        profile.handle.isEmpty ||
        profile.country.trim().isEmpty) {
      state = AppSession(
        status: SessionStatus.profileIncomplete,
        user:
            profile ??
            AppUser(
              id: id,
              email: email,
              displayName: displayName,
              handle: '',
              gender: Gender.preferNotToSay,
              bio: '',
              presence: Presence.online,
            ),
      );
      return;
    }
    final authEmail = email.trim().toLowerCase();
    final profileEmail = profile.email.trim().toLowerCase();
    final effectiveEmail = profileEmail.isNotEmpty ? profileEmail : authEmail;
    final isAdmin = profile.isAdmin ||
        AppUser.isSystemAdmin(email: effectiveEmail) ||
        AppUser.isSystemAdmin(email: authEmail);
    final hydratedProfile = profile.copyWith(
      email: effectiveEmail,
      isAdmin: isAdmin,
      // **المتخفّي يُستعاد `offline` لا `online`.** وثيقة قديمة قد تحمل
      // `presence: 'online'` مع `invisibleMode: true` (كُتبت قبل إصلاح
      // `save`)، أو يبقى الحضور `online` من جلسة سابقة. والقاعدة هنا لأن
      // كل مسارات الدخول تمرّ بها: بريد، Google، استعادة جلسة، إكمال تحقق.
      presence: profile.invisibleMode ? Presence.offline : profile.presence,
    );
    if (hydratedProfile.joinedAt == null) {
      // الحسابات المنشأة قبل إضافة الحقل تستعمل طابع Firestore الخادمي عند
      // أول جلسة حديثة؛ لا يختار اللاعب هذا التاريخ ولا يستطيع تعديله.
      // لا تضبط joinedAt محلياً بـ DateTime.now لكي لا يتضارب مع serverTimestamp.
      unawaited(ref.read(userProfileRepositoryProvider).ensureJoinedAt(id));
    }
    // تسجيل بصمة هذا الجهاز على وثيقة اللاعب — انظر [_recordDeviceFingerprint]
    // لسبب وجودها هنا لا في `save` وحدها.
    unawaited(_recordDeviceFingerprint(hydratedProfile));
    state = AppSession(
      status: SessionStatus.authenticated,
      user: hydratedProfile,
    );
    // رصد الحظر لحظة وقوعه — انظر [_startBanWatch].
    _startBanWatch(hydratedProfile.id);
    // Cache only after state is set; presence sync below will handle fallback.
    unawaited(ref.read(sessionProfileCacheProvider).save(hydratedProfile));
    // **المتخفّي يُبلَّغ عن انقطاعه لا عن اتصاله.** كان هذا الموضع ينادي
    // `connected()` لكل داخل، فيُعلن المتخفّي نفسه «متصل الآن» أمام أصدقائه
    // في كل إقلاع — أي أن الخصوصية تُلغى في أول ثانية من كل جلسة. والنداء
    // الآن مشروط بالحالة لا بالنية.
    final isInvisible = hydratedProfile.invisibleMode;
    try {
      if (isInvisible) {
        await ApplicationPresenceClient().disconnected();
      } else {
        await ApplicationPresenceClient().connected();
      }
    } catch (_) {
      try {
        await ref
            .read(userProfileRepositoryProvider)
            .setPresence(
              hydratedProfile.id,
              isInvisible ? Presence.offline : Presence.online,
            );
      } catch (_) {
        // لا يمنع تعذر تحديث الحضور استمرار جلسة المستخدم.
      }
    }
  }

  /// يسجّل بصمة هذا الجهاز على وثيقة اللاعب — وهي ما يقرؤه الخادم ليحظر
  /// **الجهاز** لا الحساب وحده.
  ///
  /// **ولماذا هنا لا في `save` وحدها؟** لأن `save` تُستدعى عند حفظ الملف
  /// الشخصي فقط؛ فحساب قديم لم يعدّل ملفه منذ إضافة الحقل لا يحمل بصمة، ولا
  /// يستطيع الخادم حظر جهازه عند الحاجة. وهذه الدالة تمرّ في **كل** جلسة
  /// (تسجيل جديد أو استعادة جلسة محفوظة)، فتُغلق الثغرة تلقائياً.
  ///
  /// وتكتب **عند الاختلاف فقط** (المقارنة بما حُمِّل للتوّ)، فلا كتابة زائدة
  /// في كل تشغيل للتطبيق.
  ///
  /// **و`documentComplete` تُمرَّر `true` من `completeProfile`/`updateProfile`
  /// بعد `save` مباشرة:** الوثيقة هناك **اكتملت للتوّ** (`save` كتبت `joinedAt`
  /// بطابع الخادم)، لكن كائن `AppUser` المحلي **لا يعرف بذلك** فيبقى `joinedAt`
  /// فيه `null` — فالبوابة أدناه كانت تُسقط الكتابة **بصمت**، وتبقى البصمة غائبة
  /// عن الوثيقة حتى التشغيل التالي. وتلك نافذة حقيقية: لو حظر المسؤول خلالها لم
  /// تُكتب `bannedDevices` أبداً (الـWorker يشترط وجود `deviceFingerprint` على
  /// الوثيقة) ⇒ يُحظر الحساب وحده، ويُلتقَط بحساب جديد على الجهاز نفسه — وهو
  /// بالضبط ما طُلب إغلاقه.
  Future<void> _recordDeviceFingerprint(
    AppUser user, {
    bool documentComplete = false,
  }) async {
    if (user.country.trim().isEmpty ||
        (!documentComplete && user.joinedAt == null)) {
      // الملف لم يكتمل بعد: القواعد تشترط `country` و`joinedAt` على الوثيقة
      // الناتجة، فالكتابة ستُرفض — وأسوأ: على وثيقة غير موجودة يصير `set(merge)`
      // **إنشاءً**، وفرع الإنشاء يشترط بريداً واسماً ومعرّفاً ⇒ رفض صامت.
      return;
    }
    try {
      final fingerprint = await ref
          .read(deviceIdServiceProvider)
          .getDeviceFingerprint();
      if (fingerprint == user.deviceFingerprint) {
        return;
      }
      await ref
          .read(userProfileRepositoryProvider)
          .setDeviceFingerprint(user.id, fingerprint);
    } catch (_) {
      // تعذّر تسجيل البصمة لا يمنع استمرار الجلسة.
    }
  }

  Future<void> completeProfile({
    required String displayName,
    required String handle,
    required Gender gender,
    required String bio,
    required String country,
  }) async {
    // **لا خروج صامت إذا كانت الجلسة لم تُهيَّأ بعد.**
    //
    // كان هذا السطر `return;` وحدها: من فتح شاشة استكمال الملف وجلسة
    // `authControllerProvider` لم تُعمَّر بعد (رابط تفعيل البريد، أو سباق
    // إقلاع) يكتب بياناته ويضغط الزر فلا يحدث شيء — لا حفظ ولا رسالة — ثم
    // تنتقل الشاشة إلى `splash` كأن الأمر تمّ. والآن:
    //  1. نُكمّل الهوية من Firebase Auth نفسه إن كانت الجلسة فارغة،
    //  2. ونرمي خطأً مفهوماً إن لم توجد هوية أصلاً، فيُعلَن للمستخدم بدل
    //     أن يظنّ أن ملفه حُفظ.
    final currentUser = state.user ?? _userFromCurrentAuthIdentity();
    if (currentUser == null) {
      throw StateError(
        'انتهت جلستك قبل حفظ الملف. سجّل الدخول مرة أخرى ثم أكمل بياناتك.',
      );
    }
    if (country.trim().isEmpty) {
      throw StateError('الدولة مطلوبة للمتابعة.');
    }
    final previousState = state;
    final updatedUser = currentUser.copyWith(
      displayName: displayName.trim(),
      handle: handle.trim().toLowerCase(),
      gender: gender,
      bio: bio.trim(),
      presence: Presence.online,
      country: country.trim(),
    );
    state = AppSession(status: SessionStatus.authenticated, user: updatedUser);
    try {
      await ref.read(userProfileRepositoryProvider).save(updatedUser);
      unawaited(ref.read(sessionProfileCacheProvider).save(updatedUser));
      // **البصمة تُكتب بعد `save` لا قبله:** قبلها الوثيقة غير موجودة فيصير
      // `set(merge)` إنشاءً يُرفض. وبعدها اكتملت الوثيقة (`country`+`joinedAt`)
      // فيمرّ تحديث الحقل الواحد. وهذا يُغلق نافذة «حُظر في أول جلسة فلم تُكتب
      // بصمته» — انظر شرح `documentComplete`.
      unawaited(_recordDeviceFingerprint(updatedUser, documentComplete: true));
    } catch (_) {
      state = previousState;
      rethrow;
    }
  }

  /// هوية مبدئية من Firebase Auth حين تكون الجلسة المحلية فارغة.
  ///
  /// **ولماذا لا نكتفي بـ`state.user`:** بين `applyActionCode` و
  /// `_hydrateAuthenticatedSession` نافذة يكون فيها المستخدم **مسجّلاً في
  /// Firebase Auth وغير موجود في حالة التطبيق**. ومن يفتح شاشة استكمال
  /// الملف في تلك النافذة يكتب بياناته كاملة ثم لا يجد من يحفظها.
  ///
  /// والحقول الاختيارية تُترك فارغة لا مُخترعة: `handle` يُكتبه اللاعب
  /// الآن، و`presence` يُضبط `offline` لأن الحضور لا يُعلن قبل إكمال الملف.
  AppUser? _userFromCurrentAuthIdentity() {
    final identity = ref.read(firebaseAuthServiceProvider).currentIdentity();
    if (identity == null || identity.id.trim().isEmpty) return null;
    final email = identity.email.trim();
    final displayName = identity.displayName.trim();
    return AppUser(
      id: identity.id,
      email: email,
      displayName: displayName.isNotEmpty
          ? displayName
          : (email.isNotEmpty ? email.split('@').first : 'مستخدم'),
      handle: '',
      gender: Gender.preferNotToSay,
      bio: '',
      presence: Presence.offline,
    );
  }

  Future<void> updateProfile({
    required String displayName,
    required String bio,
    required String country,
  }) async {
    final currentUser = state.user;
    if (currentUser == null) {
      return;
    }
    if (country.trim().isEmpty) {
      throw StateError('الدولة مطلوبة للمتابعة.');
    }
    final previousState = state;
    final updatedUser = currentUser.copyWith(
      displayName: displayName.trim(),
      bio: bio.trim(),
      country: country.trim(),
    );
    state = AppSession(status: state.status, user: updatedUser);
    try {
      await ref.read(userProfileRepositoryProvider).save(updatedUser);
      unawaited(ref.read(sessionProfileCacheProvider).save(updatedUser));
      unawaited(_recordDeviceFingerprint(updatedUser, documentComplete: true));
    } catch (_) {
      state = previousState;
      rethrow;
    }
  }

  Future<void> updatePrivacy({
    required PlayerPrivacy messagePrivacy,
    required PlayerPrivacy roomJoinPrivacy,
    CallPrivacy? callPrivacy,
    required bool invisibleMode,
    bool? showMessageTextInNotifications,
  }) async {
    final currentUser = state.user;
    if (currentUser == null) {
      return;
    }
    final previousState = state;
    // **الحضور يتبع التخفي، وإلا نقضت الكتابةُ الإخفاءَ نفسه.** كان
    // `updatedUser` يحمل `presence: online` من الحالة السابقة، فتُنفّذ
    // `disconnected()` ثم يكتب `save` في Firestore الحضور `online`. الترتيب
    // كان صحيحاً والمحتوى كاذباً — وهذا أخطر من عطل ظاهر، لأن كل شيء يبدو
    // ناجحاً في السجلّ.
    final wasInvisible = currentUser.invisibleMode;
    final effectivePresence = invisibleMode
        ? Presence.offline
        : (wasInvisible ? Presence.online : currentUser.presence);
    final updatedUser = currentUser.copyWith(
      messagePrivacy: messagePrivacy,
      roomJoinPrivacy: roomJoinPrivacy,
      callPrivacy: callPrivacy ?? currentUser.callPrivacy,
      invisibleMode: invisibleMode,
      showMessageTextInNotifications: showMessageTextInNotifications,
      presence: effectivePresence,
    );
    state = AppSession(status: state.status, user: updatedUser);

    try {
      await ref.read(userProfileRepositoryProvider).save(updatedUser);
      unawaited(ref.read(sessionProfileCacheProvider).save(updatedUser));
    } catch (_) {
      state = previousState;
      rethrow;
    }

    // ── الإعلان **بعد** نجاح الحفظ، لا بالتوازي معه ───────────────────────
    //
    // كان `disconnected()`/`connected()` يُطلقان قبل `save` وبالتوازي معه.
    // والنداءان يكتبان الحقل نفسه في الوثيقة نفسها (`users/{uid}.presence`):
    // الخادم يكتبه عبر `publishAccountPresence`، و`save` تكتبه من العميل.
    // فالكتابتان تتسابقان، والفائز من يصل أخيراً لا من يعبّر عن نيّة
    // المستخدم — وقد يبقى «متصل» لمن طلب التخفي.
    //
    // والأسوأ: لو فشل الحفظ (شبكة أو رفض قواعد) لكان الخادم قد أعلن انقطاع
    // مستخدم لم تتغيّر خصوصيته أصلاً، بينما الواجهة تُرجع الحالة السابقة.
    // فالترتيب هنا جزء من الصحة لا تفصيل أداء.
    if (currentUser.invisibleMode != invisibleMode) {
      if (invisibleMode) {
        unawaited(ApplicationPresenceClient().disconnected().catchError((_) {}));
      } else {
        unawaited(ApplicationPresenceClient().connected().catchError((_) {}));
      }
    }
  }

  /// يُنهي الجلسة محلياً وعلى الخادم.
  ///
  /// **[banned] ليست للعرض بل للتوجيه:** مستمع الجلسة في `gameplanet_app.dart`
  /// يقرأ [lastSignOutWasBan] ليقرّر بين شاشة الدخول وشاشة «جهازك محظور».
  /// وتُكتب الراية **في أول سطر قبل أي `await`**، لأن تغيير `state` في
  /// `finally` هو ما يُشعل المستمع — فلو كُتبت بعده لقرأ المستمع القيمة القديمة.
  Future<void> signOut({bool banned = false}) async {
    _lastSignOutWasBan = banned;
    final userId = state.user?.id;
    final activeRoomId = ref.read(activeRoomIdProvider);
    try {
      if (userId != null) {
        await ref.read(gamePlanetNotificationServiceProvider).disable();
        await ApplicationPresenceClient().disconnected().catchError((_) {});
        // **الخروج من الحساب يخرج من الغرفة — وإلا بقي شبحاً فيها.**
        //
        // كان الخروج يوقف الإشعارات والحضور ويحذف الجلسة، **ولا يمسّ الغرفة**:
        // فيبقى العضو في `members` إلى الأبد، ويبقى نبض الحضور على الخادم حتى
        // تنتهي مهلته، ويبقى الصوت في قناة Agora، وتبقى `RoomRecoveryMemory`
        // تحمل معرّف الغرفة. فإذا سجّل مستخدم آخر الدخول على الجهاز نفسه،
        // استعاد التطبيق غرفة **ليست له** وحاول فتحها.
        //
        // **والترتيب قبل `firebaseAuthServiceProvider.signOut()`** لأن حذف
        // العضوية كتابةٌ في Firestore تحتاج جلسة مصادقة سارية.
        await RoomRecoveryMemory().clear();
        if (activeRoomId != null && activeRoomId.isNotEmpty) {
          try {
            await ref.read(voiceRoomControllerProvider.notifier).disconnect();
          } catch (_) {}
          unawaited(
            RoomPresenceClient().leave(roomId: activeRoomId).catchError((_) {}),
          );
          ref.read(activeRoomIdProvider.notifier).clearActiveRoom();
          try {
            // **المستودع لا المتحكّم:** قراءة `roomsControllerProvider` هنا
            // تبني المتحكّم من جديد فيفتح اشتراك Firestore في أثناء الخروج —
            // أي أن التنظيف نفسه يُنشئ ما يجب إغلاقه.
            await ref
                .read(roomsRepositoryProvider)
                .leave(roomId: activeRoomId, userId: userId);
          } catch (_) {}
        }
        try {
          await ref
              .read(userProfileRepositoryProvider)
              .setPresence(userId, Presence.offline);
        } catch (_) {}
      }
      await ref.read(firebaseAuthServiceProvider).signOut();
    } finally {
      if (userId != null) {
        await ref.read(sessionProfileCacheProvider).clear(userId);
      }
      state = const AppSession.unauthenticated();
    }
  }

  /// يعيد توثيق المستخدم ثم يطلب من الخادم حذف بياناته وحساب Firebase نفسه.
  /// لا يحذف التطبيق وثيقة المستخدم محلياً كي لا يترك بيانات مرتبطة بلا تنظيف.
  Future<void> deleteAccount({String? password}) async {
    final userId = state.user?.id;
    if (userId == null) {
      throw const AuthenticationFailure('يجب تسجيل الدخول لحذف الحساب.');
    }
    // **الراية تُصفَّر هنا لأن هذا المسار لا يمرّ بـ[signOut].** وهو ينتهي
    // بحالة غير مصادقة مثلها، فيقرأ المستمع راية قديمة من حظر سابق ويوجّه
    // صاحب الحساب المحذوف إلى شاشة «جهازك محظور» — وهو لم يُحظر.
    _lastSignOutWasBan = false;
    await ref
        .read(firebaseAuthServiceProvider)
        .reauthenticateForDeletion(password: password);
    await ref.read(gamePlanetNotificationServiceProvider).disable();
    await ref.read(accountDeletionClientProvider).deleteAuthenticatedAccount();
    try {
      await ref.read(firebaseAuthServiceProvider).signOut();
    } finally {
      await ref.read(sessionProfileCacheProvider).clear(userId);
      state = const AppSession.unauthenticated();
    }
  }

  /// يغيّر الحضور المعلن — **إلا للمتخفّي، فلا يصير «متصل» أبداً.**
  ///
  /// **العطل الذي يُغلق:** كل مسار «عدت إلى التطبيق» ينادي
  /// `markPresence(Presence.online)` — استئناف الشاشة، والعودة من الخلفية،
  /// واستعادة الجلسة. فكان المتخفّي يُكشف في أول تفاعل مع التطبيق ولو لم
  /// يفتح شيئاً. والقاعدة الآن في هذا الموضع الواحد لأن كل تلك المسارات
  /// تمرّ منه، فحارسٌ هنا يغطّيها كلها بخلاف حارس في كل شاشة.
  ///
  /// **والحالة المحلية تُثبَّت على `offline` أيضاً** لا على `online`: لو
  /// أبقيناها `online` لصدّرناها إلى الكاش (`sessionProfileCache`) في
  /// الاستدعاء التالي، ولظهرت في شاشة الملف الشخصي «متصل» لصاحبها.
  Future<void> markPresence(Presence presence, {bool force = false}) async {
    final currentUser = state.user;
    if (currentUser == null) {
      return;
    }
    final effectivePresence =
        (currentUser.invisibleMode && presence == Presence.online)
        ? Presence.offline
        : presence;
    if (!force && currentUser.presence == effectivePresence) {
      return;
    }
    final updatedUser = currentUser.copyWith(presence: effectivePresence);
    state = AppSession(status: state.status, user: updatedUser);
    try {
      if (effectivePresence == Presence.online) {
        await ApplicationPresenceClient().connected();
      } else {
        await ApplicationPresenceClient().disconnected();
      }
      // Cache only after Worker succeeded.
      await ref.read(sessionProfileCacheProvider).save(updatedUser);
    } catch (_) {
      // **لا نُرسل `Presence.offline` إلى Firestore محلياً عند تعذر الشبكة:**
      // تعثّر `disconnected()` يعني غالباً فقدان الإنترنت؛ وكتابة Firestore
      // عبر الـ SDK تُحفظ محلياً وتُرسل **لاحقاً** بعد عودة الاتصال فتطمس
      // حالة `'online'` الجديدة التي يكتبها الخادم لحظة العودة. والخادم يحسم
      // مهلة الخروج تلقائياً (20 ثانية).
      if (effectivePresence != Presence.online) {
        return;
      }
      // يظل الحضور المباشر الاحتياطي متاحاً أثناء نشر Worker أو تعذر الشبكة.
      try {
        await ref
            .read(userProfileRepositoryProvider)
            .setPresence(updatedUser.id, effectivePresence);
        // Cache only after fallback succeeded; don't cache on total failure.
        await ref.read(sessionProfileCacheProvider).save(updatedUser);
      } catch (_) {
        // لا يمنع تعذر تحديث الحضور استمرار جلسة المستخدم، ولا نكتب cache وهمياً.
      }
    }
  }
}

/// خطأ الحظر — نوع خاص لا `AuthenticationFailure` عامة.
///
/// **ولماذا نوع مستقل؟** لأن `AuthenticationFailure` تُعالَج في
/// [AuthController.restoreSavedSession] كخطأ عادي: يُجرَّب الكاش بعدها. وهذا
/// صحيح لخطأ شبكة، **وخطأ فادح لحظر**: الكاش يحمل نسخة قديمة غير محظورة،
/// فتصير «الاستعادة» باباً خلفياً. النوع الخاص يُمكّن التقاط هذه الحالة
/// وحدها والتوقّف عندها.
class _AccountBlockedFailure extends AuthenticationFailure {
  const _AccountBlockedFailure(super.message);
}
