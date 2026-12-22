import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/network/app_status_client.dart';
import 'package:gameplanet/src/shared/models/app_user.dart';

void main() {
  group('إدارة الصيانة والتنبيهات المباشرة', () {
    test('التحقق من حساب المشرف الرئيسي واستثناؤه من الحظر', () {
      expect(AppUser.isSystemAdmin(email: 'oussammatouil@gmail.com'), isTrue);
      expect(AppUser.isSystemAdmin(email: 'Oussammatouil@gmail.com'), isTrue);
      expect(AppUser.isSystemAdmin(email: 'oussamatouil@gmail.com'), isFalse);
      expect(AppUser.isSystemAdmin(email: 'andersonwiliam280@gmail.com'), isTrue);
      expect(AppUser.isSystemAdmin(email: 'player@example.com'), isFalse);
      expect(AppUser.isSystemAdmin(email: null), isFalse);
      // v9: بريد غير موثَّق لا يمنح الإشراف؛ والموثَّق والمجهول (null) كما كانا.
      expect(
        AppUser.isSystemAdmin(email: 'oussammatouil@gmail.com', emailVerified: false),
        isFalse,
      );
      expect(
        AppUser.isSystemAdmin(email: 'oussammatouil@gmail.com', emailVerified: true),
        isTrue,
      );
      expect(
        AppUser.isSystemAdmin(email: 'oussammatouil@gmail.com', role: 'admin', emailVerified: false),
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

      // والدور غير الإداري لا يمنح صلاحية ولو كان البريد في القائمة؟ لا —
      // القائمة تبقى مساراً تمهيدياً مقصوداً، ونُثبّت ذلك صراحةً هنا لئلا
      // يُحذف لاحقاً فيظنّ من يقرأ أن كل بريد في القائمة صار بلا أثر.
      expect(
        AppUser.isSystemAdmin(email: 'oussammatouil@gmail.com', role: 'user'),
        isTrue,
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
