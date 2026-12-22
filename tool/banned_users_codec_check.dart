// ignore_for_file: avoid_print
// مرآة تشغيلية لعقد سجلّ المحظورين.
//
// التشغيل: dart run tool/banned_users_codec_check.dart
//
// **وتستورد المنطق الحقيقي** (`lib/src/features/admin/data/banned_users_codec.dart`)
// لا نسخة منه: النسخة تنحرف عن الأصل بصمت فتصير المرآة تُطمئن على كود آخر.
//
// **وما تحرسه:** الشاشة كانت تقول «لا يوجد مستخدمون محظورون حالياً.» دائماً لأن
// قائمتها في الذاكرة بلا تحميل ولا حفظ. فصار التحميل/الترقية مساراً حقيقياً —
// وهو المسار الذي يُخطئ فيه المرء: نصّ تالف، معرّف فارغ، تكرار، ترقية من الإصدار
// السابق. وكلها تُفحص هنا لأن أثرها الصامت أسوأ من الفشل الصريح.

import 'package:gameplanet/src/features/admin/data/banned_users_codec.dart';

int checks = 0;
int failures = 0;

void check(String name, bool condition) {
  checks += 1;
  if (condition) {
    print('  ✔ $name');
  } else {
    failures += 1;
    print('  ✘ $name');
  }
}

/// بحث لا يرمي عند الغياب.
///
/// **`firstWhere` بلا `orElse` يرمي، والرمي يُسقط الفحوص الباقية كلها.** فيصير
/// الفحص الذي يقيس «هل المفقود موجود؟» سبباً في إخفاء بقية النتائج — أي أن
/// الاختبار يفقد قدرته على تحديد ما كسر بالضبط.
BannedUserRecord find(List<BannedUserRecord> list, String id) => list.firstWhere(
      (record) => record.id == id,
      orElse: () => const BannedUserRecord(id: '<غائب>', displayName: '<غائب>'),
    );

void main() {
  print('');
  print('=' * 66);
  print('  عقد سجلّ المحظورين: تحميل، ترقية، وتحمّل المدخل التالف');
  print('=' * 66);

  print('');
  print('── ١. دورة كاملة (ترميز ثم فكّ) ──');
  final original = <BannedUserRecord>[
    const BannedUserRecord(id: 'uid_1', displayName: 'سعد'),
    const BannedUserRecord(id: 'uid_2', displayName: 'Amélie'),
  ];
  final roundTrip = decodeBannedRecords(recordsJson: encodeBannedRecords(original));
  check('العدد محفوظ بعد الدورة', roundTrip.length == 2);
  check('المعرّفات محفوظة', roundTrip[0].id == 'uid_1' && roundTrip[1].id == 'uid_2');
  check('الأسماء محفوظة (عربية ولاتينية بعلامة)', roundTrip[0].displayName == 'سعد' && roundTrip[1].displayName == 'Amélie');

  print('');
  print('── ٢. لا مدخلات ──');
  check('بلا نصّ وبلا قديم ⇒ قائمة فارغة', decodeBannedRecords().isEmpty);
  check('نصّ فارغ ⇒ قائمة فارغة', decodeBannedRecords(recordsJson: '').isEmpty);
  check('نصّ مسافات ⇒ قائمة فارغة', decodeBannedRecords(recordsJson: '   ').isEmpty);
  check('قائمة قديمة فارغة ⇒ قائمة فارغة', decodeBannedRecords(legacyIds: const <String>[]).isEmpty);

  print('');
  print('── ٣. النصّ التالف لا يُسقط السجلّ كله ──');
  check('نصّ ليس JSON ⇒ لا انفجار', decodeBannedRecords(recordsJson: '{ليس مصفوفة').isEmpty);
  check('JSON لكنه كائن لا مصفوفة ⇒ قائمة فارغة', decodeBannedRecords(recordsJson: '{"id":"x"}').isEmpty);
  // JSON صالح لكنه **نصّ مفرد**: لو غاب فحص «هل هو مصفوفة» لمرّ عليه حلقة
  // `for` على نصّ فانفجر. فهو ما يجعل ذلك الفحص حاملاً لا زخرفة.
  check('JSON نصّي مفرد ⇒ لا انفجار', decodeBannedRecords(recordsJson: '"نصّ"').isEmpty);
  final mixed = decodeBannedRecords(
    recordsJson: '[{"id":"good","name":"سليم"}, "نصّ", 42, null, {"id":"also"}]',
  );
  check('المدخلات الصالحة تُقرأ والتالفة تُتخطّى', mixed.length == 2 && mixed[0].id == 'good' && mixed[1].id == 'also');
  check('معرّف بلا اسم يُعرض بالمعرّف', mixed[1].displayName == 'also');

  print('');
  print('── ٤. المدخل التالف لا يُسقط الصالح (فحص فردي) ──');
  check('معرّف غير نصّي يُرفض', BannedUserRecord.fromJson({'id': 7, 'name': 'x'}) == null);
  check('معرّف فارغ يُرفض', BannedUserRecord.fromJson({'id': '', 'name': 'x'}) == null);
  check('معرّف مسافات يُرفض', BannedUserRecord.fromJson({'id': '   ', 'name': 'x'}) == null);
  check('بلا مفتاح id يُرفض', BannedUserRecord.fromJson({'name': 'x'}) == null);
  check('اسم فارغ يُعرض بالمعرّف', BannedUserRecord.fromJson({'id': 'u', 'name': ''})!.displayName == 'u');
  check('اسم غير نصّي يُعرض بالمعرّف', BannedUserRecord.fromJson({'id': 'u', 'name': 5})!.displayName == 'u');
  check('المعرّف يُشذّب من المسافات', BannedUserRecord.fromJson({'id': ' u9 ', 'name': 'n'})!.id == 'u9');

  print('');
  print('── ٥. الترقية من الإصدار السابق بلا فقدان ──');
  final upgraded = decodeBannedRecords(
    recordsJson: encodeBannedRecords(
      <BannedUserRecord>[const BannedUserRecord(id: 'old_1', displayName: 'قديم')],
    ),
    legacyIds: const <String>['old_1', 'legacy_2'],
  );
  check('لا يُفقد من الجديد ولا من القديم', upgraded.length == 2);
  check('اسم الجديد محفوظ (لا يُستبدل بالمعرّف)', find(upgraded, 'old_1').displayName == 'قديم');
  check('القديم يُعرض بمعرّفه', find(upgraded, 'legacy_2').displayName == 'legacy_2');

  final legacyOnly = decodeBannedRecords(legacyIds: const <String>['a', 'b', 'a', '  ', 'b']);
  check('تكرار المعرّف يُسقط مرة واحدة', legacyOnly.length == 2);
  check('المعرّف الفارغ في القديم يُتخطّى', legacyOnly.every((r) => r.id.trim().isNotEmpty));

  print('');
  print('── ٦. النصّ التالف مع وجود القديم ──');
  final recovered = decodeBannedRecords(recordsJson: 'نصّ تالف', legacyIds: const <String>['kept']);
  check('التالف لا يُلغي القديم الصالح', recovered.length == 1 && recovered.single.id == 'kept');

  print('');
  print('=' * 66);
  print('  النتيجة: $checks فحصاً · $failures فشل');
  print('=' * 66);
  if (failures > 0) {
    throw StateError('$failures checks failed');
  }
}
