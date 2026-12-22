import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum FirebaseRuntimeStatus { ready, unavailable, unsupported }

class FirebaseRuntime {
  const FirebaseRuntime._({required this.status, this.message});

  const FirebaseRuntime.ready() : this._(status: FirebaseRuntimeStatus.ready);

  const FirebaseRuntime.unavailable(String message)
    : this._(status: FirebaseRuntimeStatus.unavailable, message: message);

  const FirebaseRuntime.unsupported()
    : this._(status: FirebaseRuntimeStatus.unsupported);

  final FirebaseRuntimeStatus status;
  final String? message;

  bool get isReady => status == FirebaseRuntimeStatus.ready;
}

final firebaseRuntimeProvider = Provider<FirebaseRuntime>(
  (ref) => const FirebaseRuntime.unsupported(),
);

/// يهيئ Firebase مرة واحدة فقط وعلى المنصات المدعومة، من دون تعطيل التطبيق
/// إذا كانت الإعدادات غير مكتملة في بيئة تطوير سطح المكتب أو الاختبارات.
Future<FirebaseRuntime> initializeFirebase() async {
  final isSupportedPlatform =
      kIsWeb ||
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS;
  if (!isSupportedPlatform) {
    return const FirebaseRuntime.unsupported();
  }
  try {
    // حارس يمنع تهيئة مكررة عندما تُستدعى من foreground و background isolate.
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
    return const FirebaseRuntime.ready();
  } on FirebaseException catch (error) {
    return FirebaseRuntime.unavailable(error.message ?? error.code);
  } catch (_) {
    return const FirebaseRuntime.unavailable('تعذر تهيئة Firebase.');
  }
}
