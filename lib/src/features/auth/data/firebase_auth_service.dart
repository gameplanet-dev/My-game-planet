import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../core/firebase/firebase_runtime.dart';

class AuthenticatedIdentity {
  const AuthenticatedIdentity({
    required this.id,
    required this.email,
    required this.displayName,
  });

  final String id;
  final String email;
  final String displayName;
}

class AuthenticationFailure implements Exception {
  const AuthenticationFailure(this.message);

  final String message;
}

final firebaseAuthServiceProvider = Provider<FirebaseAuthService>((ref) {
  return FirebaseAuthService(ref.watch(firebaseRuntimeProvider));
});

/// معرّف المستخدم الحالي (`uid`) — قراءة واحدة بلا اشتراك.
///
/// **ولماذا Provider لا استدعاء مباشر:** الشاشات الإدارية تحتاجه لتعرف
/// «هل هذا حسابي؟» (فلا تعرض زر إدارة على المشرف نفسه). وقراءته من
/// `FirebaseAuth.instance` في الواجهة كانت آخر ما تبقّى من تسرّب المصادقة
/// إلى طبقة العرض. وبوصفه Provider صار يُستبدل في الاختبارات بلا Firebase.
///
/// **وليس `StreamProvider`:** الجلسة لا تتغيّر أثناء وجود المستخدم في شاشة
/// الإدارة (تسجيل الخروج يُخرجه منها أصلاً)، فاشتراك حيّ زيادة بلا مقابل.
final currentUserIdProvider = Provider<String?>((ref) {
  return ref.read(firebaseAuthServiceProvider).currentUserId();
});

class FirebaseAuthService {
  FirebaseAuthService(this._runtime);

  final FirebaseRuntime _runtime;
  bool _googleIsInitialized = false;

  /// يعيد مستخدم Firebase المحفوظ محلياً من دون فتح واجهة Google مرة أخرى.
  /// يحتفظ Firebase Android بهذه الجلسة تلقائياً إلى أن يختار المستخدم تسجيل الخروج.
  AuthenticatedIdentity? currentIdentity() {
    if (!_runtime.isReady) {
      return null;
    }
    try {
      return _identityFrom(FirebaseAuth.instance.currentUser);
    } on AuthenticationFailure {
      return null;
    }
  }

  /// يقرأ معرّف المستخدم الحالي بلا استثناء — `null` إن لم يكن هناك جلسة.
  ///
  /// هذا ما تحتاجه الشاشات لتعرف «هل هذا أنا؟» (مثلاً: لا تُظهر زر إدارة
  /// لحساب المشرف نفسه). كان ذلك يُقرأ بـ`FirebaseAuth.instance.currentUser?.uid`
  /// مباشرة من الواجهة، وهو ما يخرق المبدأ المعماري بلا حاجة.
  String? currentUserId() {
    if (!_runtime.isReady) return null;
    try {
      return FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      return null;
    }
  }

  /// يصدر رمز هوية (ID token) للتحقق أمام الخادم.
  ///
  /// **ولماذا مكانه هنا:** الرمز سرّ جلسة، لا شأن للواجهة به. وكانت الشاشات
  /// الإدارية تقرؤه عبر `FirebaseAuth.instance.currentUser?.getIdToken()`
  /// مباشرة — وهو نفس الخطأ المعماري لكن بخطورة أعلى، لأن الرمز يمنح صلاحية
  /// الخادم كاملة. مستودع المصادقة هو المالك الشرعي الوحيد له.
  ///
  /// `forceRefresh: true` يجبر Firebase على إصدار رمز جديد — يُستعمل عندما
  /// يكون الرمز مخزّناً وقد انتهت صلاحيته، أو بعد تغيير صلاحيات الحساب
  /// (ترقية/تخفيض مشرف) فوراً قبل استدعاء الخادم.
  ///
  /// تعيد `null` إن لم تكن هناك جلسة أو كان Firebase غير جاهز.
  Future<String?> currentIdToken({bool forceRefresh = false}) async {
    if (!_runtime.isReady) return null;
    try {
      final token = await FirebaseAuth.instance.currentUser?.getIdToken(
        forceRefresh,
      );
      if (token == null || token.isEmpty) return null;
      return token;
    } catch (_) {
      return null;
    }
  }

  Future<AuthenticatedIdentity> signInWithEmail({
    required String email,
    required String password,
    required bool createAccount,
  }) async {
    _requireFirebase();
    try {
      final credential = createAccount
          ? await FirebaseAuth.instance.createUserWithEmailAndPassword(
              email: email.trim(),
              password: password,
            )
          : await FirebaseAuth.instance.signInWithEmailAndPassword(
              email: email.trim(),
              password: password,
            );
      return _identityFrom(credential.user);
    } on FirebaseAuthException catch (error) {
      throw AuthenticationFailure(_messageFor(error));
    }
  }

  Future<AuthenticatedIdentity> signInWithGoogle() async {
    _requireFirebase();
    try {
      await _ensureGoogleInitialized();
      if (!GoogleSignIn.instance.supportsAuthenticate()) {
        throw const AuthenticationFailure(
          'تسجيل Google غير مدعوم على هذه المنصة الحالية.',
        );
      }
      final account = await GoogleSignIn.instance.authenticate();
      final authentication = account.authentication;
      final idToken = authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const AuthenticationFailure(
          'لم يستلم التطبيق رمز Google صالحاً.',
        );
      }
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      final result = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );
      return _identityFrom(result.user);
    } on GoogleSignInException catch (_) {
      throw const AuthenticationFailure(
        'أُلغي تسجيل الدخول عبر Google أو تعذر إكماله.',
      );
    } on FirebaseAuthException catch (error) {
      throw AuthenticationFailure(_messageFor(error));
    }
  }

  Future<void> signOut() async {
    if (!_runtime.isReady) {
      return;
    }
    // Always attempt GoogleSignIn signOut even if _googleIsInitialized is false
    // to avoid leaving a live Google session after process restart. Handle
    // the case where the plugin was never initialized.
    final futures = <Future<void>>[
      FirebaseAuth.instance.signOut().catchError((_) {}),
    ];
    try {
      futures.add(
        GoogleSignIn.instance.signOut().catchError((_) async {
          // If signOut fails because initialization was missed, try initializing then retry once.
          try {
            await GoogleSignIn.instance.initialize();
            await GoogleSignIn.instance.signOut();
          } catch (_) {}
        }),
      );
    } catch (_) {
      // No-op: ensure Firebase signOut still completes.
    }
    await Future.wait(futures.map((f) => f.catchError((_) {})));
    _googleIsInitialized = false;
  }

  bool get isCurrentUserEmailVerified =>
      FirebaseAuth.instance.currentUser?.emailVerified ?? false;

  Future<void> sendEmailVerification() async {
    _requireFirebase();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null && !user.emailVerified) {
      try {
        await user.sendEmailVerification(
          ActionCodeSettings(
            url: 'https://game-planet-20e91.firebaseapp.com/__/auth/action',
            handleCodeInApp: true,
            androidPackageName: 'com.oussama.gameplanet',
            androidInstallApp: true,
            androidMinimumVersion: '1',
          ),
        );
      } catch (_) {
        await user.sendEmailVerification();
      }
    }
  }

  Future<bool> reloadAndCheckEmailVerified() async {
    _requireFirebase();
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;
    await user.reload();
    return FirebaseAuth.instance.currentUser?.emailVerified ?? false;
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    _requireFirebase();
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
    } on FirebaseAuthException catch (error) {
      throw AuthenticationFailure(_messageFor(error));
    }
  }

  /// يطلب Firebase إعادة تحقق حديثة قبل تنفيذ إجراء حساس مثل حذف الحساب.
  /// الحساب البريدي يمرر كلمة المرور، وحساب Google يعرض اختيار الحساب من جديد.
  Future<void> reauthenticateForDeletion({String? password}) async {
    _requireFirebase();
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null || user.email!.isEmpty) {
      throw const AuthenticationFailure('انتهت جلسة تسجيل الدخول.');
    }
    try {
      final providerIds = user.providerData
          .map((provider) => provider.providerId)
          .toSet();
      if (providerIds.contains(EmailAuthProvider.PROVIDER_ID)) {
        final normalizedPassword = password?.trim() ?? '';
        if (normalizedPassword.isEmpty) {
          throw const AuthenticationFailure(
            'أدخل كلمة المرور لتأكيد حذف الحساب.',
          );
        }
        await user.reauthenticateWithCredential(
          EmailAuthProvider.credential(
            email: user.email!,
            password: normalizedPassword,
          ),
        );
        return;
      }
      if (providerIds.contains(GoogleAuthProvider.PROVIDER_ID)) {
        await _ensureGoogleInitialized();
        if (!GoogleSignIn.instance.supportsAuthenticate()) {
          throw const AuthenticationFailure(
            'لا يمكن تأكيد هوية Google على هذه المنصة الحالية.',
          );
        }
        final account = await GoogleSignIn.instance.authenticate();
        final authentication = account.authentication;
        final idToken = authentication.idToken;
        if (idToken == null || idToken.isEmpty) {
          throw const AuthenticationFailure('تعذر الحصول على تأكيد Google صالح.');
        }
        await user.reauthenticateWithCredential(
          GoogleAuthProvider.credential(idToken: idToken),
        );
        return;
      }
      throw const AuthenticationFailure(
        'طريقة تسجيل الدخول الحالية لا تدعم تأكيد الحذف بعد.',
      );
    } on AuthenticationFailure {
      rethrow;
    } on GoogleSignInException catch (_) {
      throw const AuthenticationFailure('أُلغي تأكيد Google أو تعذر إكماله.');
    } on FirebaseAuthException catch (error) {
      throw AuthenticationFailure(_messageFor(error));
    }
  }

  Future<void> _ensureGoogleInitialized() async {
    if (_googleIsInitialized) {
      return;
    }
    await GoogleSignIn.instance.initialize();
    _googleIsInitialized = true;
  }

  void _requireFirebase() {
    if (!_runtime.isReady) {
      throw const AuthenticationFailure(
        'خدمة تسجيل الدخول غير جاهزة. تحقق من إعداد Firebase أو شغّل التطبيق على Android.',
      );
    }
  }

  AuthenticatedIdentity _identityFrom(User? user) {
    if (user == null || user.email == null || user.email!.trim().isEmpty) {
      throw const AuthenticationFailure(
        'لم يعرض Firebase بيانات مستخدم صالحة.',
      );
    }
    final trimmedDisplay = user.displayName?.trim();
    final hasDisplay =
        trimmedDisplay != null && trimmedDisplay.isNotEmpty;
    final emailFallback = user.email!.split('@').first.trim();
    final safeDisplay = hasDisplay
        ? trimmedDisplay
        : (emailFallback.isNotEmpty ? emailFallback : 'مستخدم');
    // Ensure displayName is never empty after fallback.
    final finalDisplay = safeDisplay.trim().isEmpty ? 'مستخدم' : safeDisplay.trim();
    return AuthenticatedIdentity(
      id: user.uid,
      email: user.email!.trim(),
      displayName: finalDisplay,
    );
  }

  String _messageFor(FirebaseAuthException error) => switch (error.code) {
    'invalid-credential' => 'البريد الإلكتروني أو كلمة المرور غير صحيحين.',
    'email-already-in-use' => 'هذا البريد الإلكتروني مستخدم بالفعل.',
    'weak-password' => 'كلمة المرور ضعيفة. استخدم 8 أحرف أو أكثر.',
    'network-request-failed' => 'تعذر الاتصال بالإنترنت. حاول مرة أخرى.',
    'operation-not-allowed' => 'طريقة تسجيل الدخول غير مفعلة في Firebase.',
    'user-not-found' => 'لا يوجد حساب مرتبط بهذا البريد الإلكتروني.',
    'invalid-email' => 'أدخل بريداً إلكترونياً صالحاً.',
    'wrong-password' => 'كلمة المرور غير صحيحة.',
    'requires-recent-login' => 'يلزم تأكيد هويتك من جديد قبل إتمام هذا الإجراء.',
    'too-many-requests' => 'محاولات كثيرة جداً. يرجى الانتظار قليلاً ثم المحاولة مرة أخرى.',
    _ => 'تعذر إكمال تسجيل الدخول. حاول مرة أخرى.',
  };
}
