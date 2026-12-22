// v9: صفحتا الخصوصية وحذف الحساب لا تَعِدان بحذف فوري ولا بنسخ احتياطية لمدة 90 يوماً.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final f in ['privacy.html', 'delete-account.html', 'terms.html']) {
    test('$f: لا وعد بحذف فوري ولا بنسخ 90 يوماً، ويحمل علامة بريد الدعم', () {
      final s = File('hosting_pages/$f').readAsStringSync();
      expect(s.contains('SUPPORT_EMAIL_PLACEHOLDER'), isTrue);
      expect(s.contains(RegExp(r'ninety|90[- ]day|تسعين|90 يوم', caseSensitive: false)), isFalse);
      if (f != 'terms.html') {
        expect(s.toLowerCase().contains('completes immediately'), isFalse);
        expect(s.contains('not instant') || s.contains('We do not promise'), isTrue);
      }
    });
  }
  test('أُزيلت النصوص القانونية الخام داخل التطبيق واكتفت بصفحات الويب', () {
    expect(
      File('lib/src/core/l10n/strings/legal.dart').existsSync(),
      isFalse,
    );
    expect(
      File('lib/src/features/support/presentation/legal_screen.dart').existsSync(),
      isFalse,
    );
    final router = File('lib/src/core/router/app_router.dart').readAsStringSync();
    expect(router, isNot(contains('AppRoutes.legal')));
    expect(router, isNot(contains('LegalScreen')));
    final routeMemory =
        File('lib/src/core/router/last_route_memory.dart').readAsStringSync();
    expect(routeMemory, isNot(contains("'/legal'")));

    final privacy = File('hosting_pages/privacy.html').readAsStringSync();
    expect(privacy, contains('Microphone'));
    expect(privacy, contains('الميكروفون'));
    expect(privacy, contains('targeted advertising'));
    expect(privacy, contains('للإعلانات الموجّهة'));
    expect(privacy, contains('Google account password'));
  });
  test('روابط الخصوصية والشروط خارج الإعدادات وتفتح في المتصفح مع queries للنظام', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android.intent.action.VIEW'));
    expect(manifest, contains('android:scheme="https"'));

    final settings = File('lib/src/features/settings/presentation/settings_screen.dart').readAsStringSync();
    expect(settings, isNot(contains('privacy.html')));
    expect(settings, isNot(contains('عرض سياسة الخصوصية على المتصفح.')));

    final scaffold = File('lib/src/shared/widgets/gameplanet_scaffold.dart').readAsStringSync();
    expect(scaffold, contains('openPrivacyPolicyInBrowser'));
    expect(scaffold, contains('openTermsInBrowser'));
    expect(scaffold, isNot(contains('AppRoutes.legal')));

    final auth = File('lib/src/features/auth/presentation/auth_screen.dart').readAsStringSync();
    expect(auth, contains('openPrivacyPolicyInBrowser'));
    expect(auth, contains('openTermsInBrowser'));
    expect(auth, isNot(contains('AppRoutes.legal')));
  });
}
