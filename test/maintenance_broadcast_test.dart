import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/network/app_status_client.dart';
import 'package:gameplanet/src/shared/models/app_user.dart';

void main() {
  group('إدارة الصيانة والتنبيهات المباشرة', () {
    test('البريد وحده لا يمنح الإشراف بعد حذف المسار التمهيدي', () {
      // المرحلة الأمنية الأولى: لا قائمة بريد في العميل ولا الخادم ولا
      // القواعد. أي بريد — موثّقاً كان أو لا — بلا حقل دور ليس مشرفاً.
      expect(AppUser.isSystemAdmin(email: 'owner@example.com'), isFalse);
      expect(
        AppUser.isSystemAdmin(
          email: 'owner@example.com',
          emailVerified: true,
        ),
        isFalse,
      );
      expect(AppUser.isSystemAdmin(email: null), isFalse);
      expect(
        AppUser.isSystemAdmin(
          email: 'owner@example.com',
          role: 'admin',
          emailVerified: false,
        ),
        isTrue,
        reason: 'دور admin المعيَّن من مشرف لا يتأثر بتوثيق البريد',
      );
    });

    // ── الضمانة التي طلبها المالك ──────────────────────────────────────────
    //
    // «لو عيّنت شخصاً أنا عيّنته إلى مدير يصبح مثلي مدير».
    //
    // فحقل `role == 'admin'` — وهو ما يكتبه `UserProfileRepository.setRole`
    // من شاشة الإدارة — يجب أن يكفي **وحده**، بلا بريد في أي قائمة. ولذلك
    // نختبره ببريد عشوائي تماماً لا وجود له في القائمة التمهيدية، لأن اختباره
    // ببريد المالك سيُنجحه بسبب القائمة لا بسبب التعيين فيُخفي العطل.
    test('من عيّنته مديراً يصبح مديراً ببريده أياً كان', () {
      // بريد غريب تماماً + تعيين صريح ⇒ مدير.
      expect(
        AppUser.isSystemAdmin(email: 'some.player@example.com', role: 'admin'),
        isTrue,
      );

      // وبلا بريد إطلاقاً: التعيين وحده يكفي (حساب قديم بلا بريد في الوثيقة).
      expect(AppUser.isSystemAdmin(role: 'admin'), isTrue);

      // والدور غير الإداري لا يمنح صلاحية لأي بريد: لا قائمة بعد اليوم.
      expect(
        AppUser.isSystemAdmin(email: 'owner@example.com', role: 'user'),
        isFalse,
      );

      // والقاعدة التي يجب ألا تُخرَق: لاعب عادي لا يصير مديراً بأي منهما.
      expect(
        AppUser.isSystemAdmin(email: 'normal@example.com', role: 'user'),
        isFalse,
      );
      expect(AppUser.isSystemAdmin(email: 'normal@example.com'), isFalse);
      expect(AppUser.isSystemAdmin(), isFalse);
    });

    test('قراءة الوثيقة تُحوّل role=admin إلى isAdmin دون قائمة بريد', () {
      // هذا يحرس العطل الفعلي: شاشة الإدارة كانت تعتمد البريد وحده، فمن
      // عيّنته مديراً كان `role` عنده `admin` ولا يرى المركز. فالقاعدة هنا
      // أن التحويل من الوثيقة لا يعتمد على البريد إطلاقاً.
      final appointed = AppUser.fromData(id: 'appointed_uid', data: {
        'handle': 'appointed',
        'name': 'مدير معيَّن',
        'email': 'appointed@example.com',
        'role': 'admin',
      });
      expect(appointed.isAdmin, isTrue);

      final regular = AppUser.fromData(id: 'regular_uid', data: {
        'handle': 'regular',
        'name': 'لاعب',
        'email': 'regular@example.com',
        'role': 'user',
      });
      expect(regular.isAdmin, isFalse);
    });

    test('حالة الصيانة تمنع الاستخدام وتوفر الرسالة الصحيحة', () {
      const maintenance = AppAvailability(
        status: AppAvailabilityStatus.maintenance,
        message: 'النظام يخضع للصيانة الدورية، سنعود قريباً.',
        updateUrl: 'https://example.com',
      );

      expect(maintenance.isUsable, isFalse);
      expect(maintenance.status, AppAvailabilityStatus.maintenance);
      expect(maintenance.message, 'النظام يخضع للصيانة الدورية، سنعود قريباً.');

      const online = AppAvailability.online();
      expect(online.isUsable, isTrue);
      expect(online.status, AppAvailabilityStatus.online);
    });

    test('حالة التحديث الإجباري تمنع الاستخدام', () {
      const updateRequired = AppAvailability(
        status: AppAvailabilityStatus.updateRequired,
        message: 'يرجى تحديث التطبيق',
        minimumSupportedVersion: '2.0.0',
      );

      expect(updateRequired.isUsable, isFalse);
      expect(updateRequired.status, AppAvailabilityStatus.updateRequired);
    });
  });
}
