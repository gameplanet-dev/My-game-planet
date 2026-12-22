// ═════════════════════════════════════════════════════════════════════════════
//  عقد إنهاء الجلسة: المايك يُقطع، والمحظور يُوجَّه إلى شاشة الحظر
// ═════════════════════════════════════════════════════════════════════════════
//
// **ما يحرسه هذا الملف:** أن مسار الخروج من الجلسة يقطع محرك الصوت، وأن
// الحظر يُوجَّه إلى `splash` (شاشة «جهازك محظور») لا إلى `auth`.
//
// **ولماذا عقدٌ على المصدر لا اختبار سلوكي:** المسار كله I/O — `signOut` تُكلّم
// Firebase وخدمة الإشعارات وخدمة الحضور، و`_leaveSession` تُكلّم Agora
// وFirestore. وبناء كل ذلك في اختبار وحدة يعني استبدال أربع خدمات، فتصير
// الحقيقة المُختبَرة هي البدائل لا الشيفرة. والمشروع يستعمل هذا النمط أصلاً
// في `encoding_corruption_guard_test.dart` حين تكون التغطية السلوكية مستحيلة.
//
// **وحدّه يُقال صراحةً:** هذا الفحص يُحمرّ إن أُزيل النداء أو تغيّر الموجّه،
// **ولا يُثبت** أن Agora تقبل القطع. إثبات ذلك يحتاج جهازاً وقناة حقيقية.
//
// ── العطل الذي يحرسه ──────────────────────────────────────────────────────
//
// المحظور كان يُطرد بصرياً إلى شاشة الدخول، **ومحرك Agora يبقى في القناة**:
// يسمع من في الغرفة ويتكلّم إليهم من شاشة الدخول. والسبب أن `signOut` تُنهي
// جلسة Firebase ولا تعرف شيئاً عن `voiceRoomControllerProvider` — مزوّد مستقل
// تماماً. و`_enforceSystemLock` كان يقطع الصوت صراحةً، فالمسار معروف في
// المشروع والناقص هو استدعاؤه هنا.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  // **تطبيع نهايات الأسطر قبل أي بحث:** بعض ملفات المشروع محفوظة بـ`CRLF`
  // وأخرى بـ`LF` (باختلاف الأداة التي كتبتها آخر مرة). والبحث عن `'\n  }\n'`
  // في ملف `CRLF` لا يجد شيئاً — فيبدو الفحص معطوباً وهو يقرأ ملفاً سليماً.
  // وهذا نفسه صنف العطل الذي يعالجه المشروع في `text-encoding`: نصّ يُقرأ
  // بترميز غير ترميزه فيصير «غائباً» بلا خطأ.
  String readNormalized(String path) =>
      File(path).readAsStringSync().replaceAll('\r\n', '\n');

  final String app = readNormalized('lib/src/app/gameplanet_app.dart');
  final String session = readNormalized(
    'lib/src/features/auth/application/session_controller.dart',
  );

  /// جسم دالّة من نصّ المصدر — من توقيعها إلى أول `\n  }` بعدها.
  String bodyOf(String source, String signature) {
    final int start = source.indexOf(signature);
    expect(start, isNot(-1), reason: 'الدالّة «$signature» اختفت من المصدر');
    final int end = source.indexOf('\n  }\n', start);
    expect(end, isNot(-1), reason: 'تعذّر تحديد نهاية «$signature»');
    return source.substring(start, end);
  }

  group('قطع الصوت عند إنهاء الجلسة', () {
    test('مسار الخروج ينادي _leaveSession', () {
      final String listener = bodyOf(app, 'void _setupAuthListener()');
      expect(
        listener.contains('_leaveSession('),
        isTrue,
        reason: 'خرج المستخدم من الجلسة بلا مسار يقطع الصوت أو يوجّهه',
      );
    });

    test('_leaveSession يقطع محرك الصوت', () {
      final String leave = bodyOf(app, 'Future<void> _leaveSession(');
      expect(
        leave.contains('voiceRoomControllerProvider'),
        isTrue,
        reason: 'لا ذكر لمزوّد الصوت — المايك يبقى مفتوحاً بعد الطرد',
      );
      expect(
        leave.contains('disconnect()'),
        isTrue,
        reason: 'المزوّد مذكور بلا قطع — وهو عين العطل',
      );
    });

    test('الحظر يُوجَّه إلى splash لا إلى auth', () {
      final String leave = bodyOf(app, 'Future<void> _leaveSession(');
      expect(
        leave.contains('AppRoutes.splash'),
        isTrue,
        reason: 'المحظور يُرسل إلى شاشة دخول عادية فيدخل بحساب آخر على الجهاز نفسه',
      );
      expect(
        leave.contains('deviceBanCheckProvider'),
        isTrue,
        reason: 'فحص حظر الجهاز غائب — الحظر الجديد على الجهاز لا يُكتشف',
      );
    });
  });

  group('حارس الحظر عند الدخول', () {
    test('الدخول يفحص الحظر قبل ضبط الجلسة', () {
      final String hydrate = bodyOf(
        session,
        'Future<void> _hydrateAuthenticatedSession({',
      );
      expect(
        hydrate.contains('_isBlockedFromUse'),
        isTrue,
        reason: 'لا فحص حظر في مسار الدخول — محظور يدخل بحساب آخر على الجهاز نفسه',
      );
      // **الترتيب شرط لا زيادة:** الفحص بعد `state = authenticated` يجعل
      // الحارس يُطفئ ما أشعله للتوّ، ويفتح نافذة يظهر فيها التطبيق لحظة.
      final int checkAt = hydrate.indexOf('_isBlockedFromUse');
      final int stateAt = hydrate.indexOf('status: SessionStatus.authenticated');
      expect(stateAt, isNot(-1), reason: 'لم يُعثر على ضبط الجلسة المصادقة');
      expect(
        checkAt < stateAt,
        isTrue,
        reason: 'الحارس بعد ضبط الجلسة ⇒ المحظور يدخل ثم يُطرد',
      );
    });

    test('خطأ الحظر لا يُعالَج كخطأ شبكة يُستعاد منه الكاش', () {
      // **هذا هو الفرق بين حارس يعمل وحارس يبدو أنه يعمل:** مسار الخطأ
      // العام يُحاول الاستعادة من الكاش، والكاش يحمل نسخة قديمة تحمل
      // `isBanned == false`. فلو مرّ خطأ الحظر من هناك لَدخل المحظور.
      final String restore = bodyOf(session, 'Future<void> restoreSavedSession()');
      expect(
        restore.contains('_AccountBlockedFailure'),
        isTrue,
        reason: 'خطأ الحظر يسقط إلى مسار الاستعادة من الكاش',
      );
    });

    test('الخروج يحمل سبب الحظر إلى مستمع الجلسة', () {
      expect(
        session.contains('bool get lastSignOutWasBan'),
        isTrue,
        reason: 'لا راية تُخبر المستمع أن الخروج كان حظراً',
      );
      expect(
        session.contains('Future<void> signOut({bool banned = false})'),
        isTrue,
        reason: 'signOut بلا معامل الحظر ⇒ المستمع لا يفرّق بين خروج وحظر',
      );
    });
  });
}
