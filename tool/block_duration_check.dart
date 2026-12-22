// سكربت تحقّق يُشغَّل من سطر الأوامر: الطبع على stdout هو مُخرَجه المقصود،
// فقاعدة `avoid_print` موجَّهة لشيفرة الإنتاج لا لأداة مخرجاتها هي الطبع.
// ignore_for_file: avoid_print
/// اختبار منطق مدد الحظر — **يحتاج مُشغّل Flutter، لا `dart run`.**
///
/// التشغيل: `flutter test tool/block_duration_check.dart`
/// (والمُشغّل الجاهز: `bash tool/run_flutter_checks.sh`)
///
/// **ولماذا كُتب هذا السطر الآن — عطل مقيس كان يخفي الملف كلّه:** كان مكتوباً
/// هنا «يُشغَّل بـ`dart run` بلا Flutter»، والملف يستورد `cloud_firestore` الذي
/// يجرّ `dart:ui`. فالادّعاء كان **كاذباً**، والنتيجة أن مُشغّل أدوات `dart run`
/// صنّفه «معروف كسره (رمز الخروج 254)» وأدرجه في خط الأساس — **فبقي الملف كله
/// بلا تشغيل، وتحته فحصان يفشلان فعلًا لم يقرأهما أحد.**
///
/// **ودرس يُقيَّد:** «لا يمكن تشغيله» ليست «لا يحتاج تشغيلاً». الأولى عطل والثانية
/// خطأ تصنيف، وكلتاهما تخفي ما تحتها. وحين يُدرج فحص في خط أساس «معروف الكسر»،
/// **فذلك إعلان أن لا أحد يقرأ مخرجه بعد اليوم.**
///
/// **لماذا هذا الملف موجود:** منطق الانتهاء هو ما يقرّر هل يبقى الحظر سارياً
/// أم يُلغى. وخطأ فيه ليس خطأ عرض بل **خطأ صلاحية**: حظر لا ينتهي بعد وقته
/// يمنع لاعباً من التواصل بلا سبب، وحظر ينتهي مبكراً يفتح الباب لمن أراد حظره.
/// ولا شيء غير هذا الاختبار يحرس الحدّ.
///
/// **والتركيز على الحدود لا الوسط:** ٧ أيام تُختبَر عند اللحظة نفسها، وقبلها
/// بجزء من الثانية، وبعدها بجزء — لأن غلطة `isBefore` مقابل `isAfter` تظهر
/// عند الحدّ وحده، وتخفى في اختبار يستعمل «قبل بيوم» و«بعد بيوم».
library;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:gameplanet/src/shared/models/block_duration.dart';
import 'package:gameplanet/src/shared/models/block_expiry_firestore.dart';

int checks = 0;
int failures = 0;

void check(String label, bool ok) {
  checks++;
  if (!ok) failures++;
  print('${ok ? '[OK  ]' : '[FAIL]'} $label');
}

void main() {
  final base = DateTime.utc(2026, 9, 17, 12, 0, 0);

  print('── ١. المدد المحسوبة من لحظة الحظر ──');
  check('يوم واحد = ٢٤ ساعة بالضبط',
      BlockDuration.day.expiresAtFrom(base) == base.add(const Duration(days: 1)));
  check('أسبوع = ٧ أيام بالضبط',
      BlockDuration.week.expiresAtFrom(base) == base.add(const Duration(days: 7)));
  check('شهر = ٣٠ يوماً بالضبط (لا شهر تقويمي)',
      BlockDuration.month.expiresAtFrom(base) == base.add(const Duration(days: 30)));
  check('الدائم بلا لحظة انتهاء', BlockDuration.permanent.expiresAtFrom(base) == null);
  check('الدائم isPermanent', BlockDuration.permanent.isPermanent);
  check('اليوم ليس دائماً', !BlockDuration.day.isPermanent);

  print('');
  print('── ٢. الحدّ الفاصل — أدقّ موضع في الميزة ──');
  final oneDayExpiry = BlockDuration.day.expiresAtFrom(base)!;
  check('قبل لحظة الانتهاء بجزء من الثانية ⇒ ما زال سارياً',
      !isBlockExpired(expiresAt: oneDayExpiry, now: oneDayExpiry.subtract(const Duration(milliseconds: 1))));
  check('عند لحظة الانتهاء بالضبط ⇒ منتهٍ',
      isBlockExpired(expiresAt: oneDayExpiry, now: oneDayExpiry));
  check('بعد لحظة الانتهاء بجزء من الثانية ⇒ منتهٍ',
      isBlockExpired(expiresAt: oneDayExpiry, now: oneDayExpiry.add(const Duration(milliseconds: 1))));
  check('قبل الانتهاء بساعة ⇒ سارٍ',
      !isBlockExpired(expiresAt: oneDayExpiry, now: base.add(const Duration(hours: 23))));
  check('بعد الانتهاء بساعة ⇒ منتهٍ',
      isBlockExpired(expiresAt: oneDayExpiry, now: base.add(const Duration(hours: 25))));

  print('');
  print('── ٣. الترحيل: وثيقة قديمة بلا حقل انتهاء ──');
  check('غياب expiresAt ⇒ الحظر لا ينتهي أبداً (السلوك القديم محفوظ)',
      !isBlockExpired(expiresAt: null, now: base.add(const Duration(days: 3650))));
  check('غياب الحقل مع زمن بعيد جداً ⇒ يبقى سارياً',
      !isBlockExpired(expiresAt: null, now: DateTime.utc(2099, 1, 1)));

  print('');
  print('── ٤. المناطق الزمنية — التاريخ يُخزَّن UTC ──');
  final utcExpiry = BlockDuration.week.expiresAtFrom(DateTime.utc(2026, 9, 17, 12));
  check('نفس اللحظة بمنطقة أخرى ⇒ النتيجة نفسها',
      isBlockExpired(expiresAt: utcExpiry, now: DateTime.parse('2026-09-24T12:00:00Z').toLocal()));
  check('قبل الانتهاء بمنطقة أخرى ⇒ سارٍ',
      !isBlockExpired(
          expiresAt: utcExpiry, now: DateTime.parse('2026-09-24T11:59:59Z').toLocal()));

  print('');
  print('── ٥. قراءة القيمة من المخزون ──');
  check('"day" تُقرأ يوماً', BlockDuration.fromStorage('day') == BlockDuration.day);
  check('"week" تُقرأ أسبوعاً', BlockDuration.fromStorage('week') == BlockDuration.week);
  check('"month" تُقرأ شهراً', BlockDuration.fromStorage('month') == BlockDuration.month);
  check('"permanent" تُقرأ دائماً', BlockDuration.fromStorage('permanent') == BlockDuration.permanent);
  check('قيمة مجهولة ⇒ null لا انهيار', BlockDuration.fromStorage('forever') == null);
  check('null ⇒ null', BlockDuration.fromStorage(null) == null);
  check('رقم بدل نصّ ⇒ null', BlockDuration.fromStorage(7) == null);
  check('فراغ ⇒ null', BlockDuration.fromStorage('   ') == null);

  print('');
  print('── ٦. القيمة القادمة من الشبكة — الافتراضي آمن ──');
  check('قيمة مجهولة ⇒ تُعامَل كدائم (الآمن: حظر باقٍ)',
      blockDurationFromWire('eternity') == BlockDuration.permanent);
  check('null ⇒ دائم', blockDurationFromWire(null) == BlockDuration.permanent);
  check('قيمة صحيحة تُمرَّر كما هي', blockDurationFromWire('week') == BlockDuration.week);

  print('');
  print('── ٧. الحدّ الأقصى ٣٠ يوماً ──');
  check('kMaxBlockDays = 30', kMaxBlockDays == 30);
  check('الشهر لا يتجاوز الحدّ',
      (BlockDuration.month.days ?? 0) <= kMaxBlockDays);
  check('كل المدد المحدودة داخل الحدّ',
      BlockDuration.values.where((d) => !d.isPermanent).every((d) => d.days! <= kMaxBlockDays));
  check('الدائم خارج حساب الحدّ (لا days له)', BlockDuration.permanent.days == null);

  print('');
  print('── ٨. المدد متمايزة ولا تكرار ──');
  final finite = BlockDuration.values.where((d) => !d.isPermanent).map((d) => d.days).toList();
  check('لا مدّتان بالعدد نفسه', finite.toSet().length == finite.length);
  check('الترتيب تصاعدي (يوم < أسبوع < شهر)', finite[0]! < finite[1]! && finite[1]! < finite[2]!);

  print('');
  print('── ٩. قراءة القيمة الخام كما تُخزَّن في Firestore ──');
  // **هذا هو الفخّ الذي يفتحه الحظر بعد وقته:** الحقل يُخزَّن `Timestamp` لا
  // `DateTime`، والتحويل الاختياري `as DateTime?` يفشل **بصمت** فيصير `null`
  // — أي «دائم» — فيبقى الحظر سارياً إلى الأبد بلا أي خطأ ظاهر.
  //
  // **والفحص يقيس المسار الإنتاجي الحقيقي** (`blockExpiresAtFromField` ←
  // `firestoreTimestampToDate`)، لا نسخة مكرّرة هنا. وكانت هنا نسخة محلية
  // اسمها `blockExpiresAtFromValue` تختلف عن الأصل في ثلاث نقاط — ومنها أنها
  // **ترفض نصّ ISO والمنطق الحقيقي يقبله** — فكان الفحص يقيس كوداً آخر غير
  // الذي يعمل. **ونسخة مكرّرة تنحرف بصمت، ثم تُقرأ نتائجها كأنها نتائج الأصل.**
  check('Timestamp تُقرأ لحظةً (بالمعنى الزمني نفسه، لا بالتساوي الحرفي)',
      blockExpiresAtFromField(Timestamp.fromDate(base))!
          .isAtSameMomentAs(base));
  // **والتساوي الحرفي كان عطلاً في هذا السطر لا في المنطق:** `Timestamp.toDate()`
  // تُعيد لحظة **محلية**، و`DateTime.==` يشترط تطابق `isUtc` أيضاً — فـ`UTC`
  // لا يساوي `محلي` ولو كانا اللحظة نفسها. والمقصود هنا اللحظة لا العلم، فالتعبير
  // عنها `isAtSameMomentAs`.
  check('والفرق عن التحويل الساذج: لا تُقرأ null (لو قُرئت null لصار الحظر دائماً)',
      blockExpiresAtFromField(Timestamp.fromDate(base)) != null);
  check('DateTime تُقبل أيضاً', blockExpiresAtFromField(base) == base);
  check('غياب القيمة ⇒ null (لا ينتهي)', blockExpiresAtFromField(null) == null);
  check('نصّ ISO يُقرأ لحظةً (احتياط الإصدارات الأقدم)',
      blockExpiresAtFromField('2026-01-01T00:00:00Z') ==
          DateTime.utc(2026, 1, 1));
  check('نصّ تالف ⇒ null لا انهيار', blockExpiresAtFromField('بلا معنى') == null);
  check('رقم ⇒ null لا انهيار', blockExpiresAtFromField(1770000000) == null);
  check('خريطة ⇒ null لا انهيار', blockExpiresAtFromField({'a': 1}) == null);

  print('');
  print('── ١٠. الحكم على قيمة خام مباشرةً ──');
  final pastStamp = Timestamp.fromDate(base.subtract(const Duration(days: 2)));
  final futureStamp = Timestamp.fromDate(base.add(const Duration(days: 2)));
  // **والوسيط `toDate` إلزامي عمليّاً:** `isRawBlockExpired` بلا وسيط لا تعرف
  // `Timestamp` أصلاً فتردّ «لم ينتهِ». وكان الفحص هنا يناديها **بلا وسيط**،
  // فيقيس فراغاً ويسمّيه عطلاً في الحظر. والمسار الإنتاجي هو `isFieldBlockExpired`
  // الذي يمرّر `firestoreTimestampToDate` — وهو ما يُقاس الآن.
  check('حظر منتهٍ (Timestamp ماضٍ) ⇒ منتهٍ',
      isFieldBlockExpired(pastStamp, now: base));
  check('حظر سارٍ (Timestamp مستقبلي) ⇒ سارٍ',
      !isFieldBlockExpired(futureStamp, now: base));
  check('الحدّ الفاصل: لحظة الانتهاء نفسها ⇒ منتهٍ',
      isFieldBlockExpired(Timestamp.fromDate(base), now: base));
  check('قيمة غائبة ⇒ يُعامَل كدائم (الترحيل)',
      !isFieldBlockExpired(null, now: base));
  check('قيمة تالفة ⇒ يُعامَل كدائم (لا يُفكّ بصمت)',
      !isFieldBlockExpired('بلا معنى', now: base));

  print('');
  print('=' * 66);
  print('  النتيجة: $checks فحصاً · $failures فشل');
  print('=' * 66);
  if (failures > 0) {
    throw StateError('$failures checks failed');
  }
}
