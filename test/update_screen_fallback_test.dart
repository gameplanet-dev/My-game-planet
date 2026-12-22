// v9: شاشة التحديث الإجباري ليست طريقاً مسدوداً حين يكون updateUrl فارغاً.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/features/auth/presentation/system_lock_screen.dart';

void main() {
  test('رابط فارغ أو null أو غير صالح ⇒ صفحة Google Play', () {
    for (final v in [null, '', '   ', 'not a url']) {
      expect(SystemLockScreen.resolveUpdateUri(v).toString(),
          SystemLockScreen.playStoreUpdateUrl, reason: '$v');
    }
    expect(SystemLockScreen.playStoreUpdateUrl, contains('com.oussama.gameplanet'));
  });
  test('رابط صالح من الخادم يُفضَّل', () {
    expect(SystemLockScreen.resolveUpdateUri(' https://example.com/app ').toString(),
        'https://example.com/app');
  });
  test('زر التحديث يظهر دائماً في حالة التحديث (لا شرط على updateUrl)', () {
    final s = File('lib/src/features/auth/presentation/system_lock_screen.dart').readAsStringSync();
    expect(s.contains('updateUrl?.trim().isNotEmpty'), isFalse);
  });
  test('معرّف الحزمة في الرابط يطابق applicationId', () {
    final g = File('android/app/build.gradle.kts');
    final f = g.existsSync() ? g : File('android/app/build.gradle');
    expect(f.readAsStringSync(), contains('applicationId = "com.oussama.gameplanet"'));
  });
}
