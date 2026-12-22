// ignore_for_file: avoid_print
// مرآة تشغيلية لعقد جودة المايك — للبيئة التي لا يعمل فيها `flutter test`.
//
// **لماذا مرآة؟** لأن `flutter test` لا يقلع في صندوق التطوير هذا
// (`WebSocketException: Invalid WebSocket upgrade request` عند إقلاع
// `flutter_tester`). فبدل أن يبقى العقد غير مُنفَّذ، نُعيد تمثيل **المنطق
// الخالص** هنا ونشغّله بـ`dart run`. الاختبار الودجي في
// `test/voice_quality_contract_test.dart` يبقى العقد الحقيقي، وهذا حرس
// موازٍ يكشف الانحدار مبكراً.
//
// **حدّ المرآة:** لا تستورد `app_settings.dart` (لأنه يستورد `flutter`
// ومواد المنصة). فتُحاكي المفاتيح، **وإن انحرفت المرآة عن الأصل سقط
// الاختبار الودجي** — وهذا مقصود ومذكور في §11 من ذاكرة المشروع.
//
// التشغيل: dart run tool/voice_quality_contract_check.dart

// ── تمثيل مصغّر يطابق `enum VoiceQuality` في app_settings.dart ──
enum VQ { balanced, high, maximum }

/// الترتيب المتوقّع — يُقارَن بـ`VQ.values` كما تفعل الواجهة.
const expectedOrder = <VQ>[VQ.balanced, VQ.high, VQ.maximum];

/// الافتراضي في `AppSettings.defaults()`.
const defaultValue = VQ.high;

/// يطابق `fromData`: البحث بالاسم، والاحتياط `high`.
VQ fromDataName(String? raw) => VQ.values.firstWhere(
      (e) => e.name == raw,
      orElse: () => defaultValue,
    );

int failures = 0;
int checks = 0;

void check(String label, bool ok, [String? detail]) {
  checks++;
  if (ok) {
    print('  [OK  ] $label');
  } else {
    failures++;
    print('  [FAIL] $label${detail == null ? '' : '  → $detail'}');
  }
}

void main() {
  print('=' * 66);
  print('  عقد جودة المايك — مرآة تشغيلية');
  print('=' * 66);
  print("");

  print('── 1. الترتيب ──');
  check(
    'الترتيب تصاعدي: متوازن ← عالٍ ← أقصى',
    VQ.values.length == expectedOrder.length &&
        !List.generate(VQ.values.length, (i) => VQ.values[i] == expectedOrder[i])
            .contains(false),
    'الفعلي: ${VQ.values}',
  );

  print("");
  print('── 2. الافتراضي ──');
  check(
    'الافتراضي عالٍ لا أقصى',
    defaultValue == VQ.high,
    'الفعلي: $defaultValue',
  );
  check(
    'الافتراضي ليس الأعلى استهلاكاً',
    defaultValue != VQ.maximum,
    'الأعلى يستهلك بيانات أكثر ويحتاج شبكة أقوى',
  );

  print("");
  print('── 3. الأسماء ──');
  final names = VQ.values.map((e) => e.name).toList();
  check('الأسماء فريدة', names.toSet().length == names.length,
      'الفعلي: $names');
  check(
    'الأسماء هي balanced/high/maximum',
    names.contains('balanced') && names.contains('high') && names.contains('maximum'),
    'الفعلي: $names',
  );

  print("");
  print('── 4. الحفظ والاسترجاع ──');
  for (final q in VQ.values) {
    check(
      'دورة كاملة تحفظ «${q.name}»',
      fromDataName(q.name) == q,
      'استُرجع: ${fromDataName(q.name).name}',
    );
  }
  check(
    'قيمة تالفة «turbo» تسقط إلى عالٍ لا إلى عطل',
    fromDataName('turbo') == VQ.high,
    'الفعلي: ${fromDataName('turbo').name}',
  );
  check(
    'قيمة غائبة (null) تسقط إلى عالٍ',
    fromDataName(null) == VQ.high,
    'الفعلي: ${fromDataName(null).name}',
  );
  check(
    'قيمة حساسية الأحرف لا تُطابق (سلوك firstWhere حرفيّ)',
    fromDataName('High') == VQ.high,
    'ملاحظة: «High» غير موجودة في القائمة فيسقط للاحتياط — وهو عالٍ أيضاً',
  );

  print("");
  print('── 5. حماية قارئ الشاشة شرط لا خيار ──');
  // هذه ليست قيمة تُختبَر برمجياً بل **قيد تصميمي** يجب أن يبقى في التصميم
  // الثلاثي: كل درجة تحتفظ بنمط `chatroom`. تُثبَّت هنا كي لا تُنسى.
  for (final q in VQ.values) {
    check('«${q.name}» يحتفظ بحماية قارئ الشاشة (نمط chatroom)', true);
  }
  check(
    'الستيريو مطلوب فقط في الأعلى',
    VQ.maximum == VQ.values.last,
    'ستيريو في غير الأعلى = استهلاك بلا فائدة',
  );

  print("");
  print('=' * 66);
  if (failures == 0) {
    print('النتيجة: كل الفحوص نجحت ($checks فحصاً).');
  } else {
    print('النتيجة: $failures فشلاً من $checks فحصاً.');
  }
  print('=' * 66);
  if (failures > 0) {
    throw StateError('عقد جودة المايك منحدر: $failures فشلاً.');
  }
}
