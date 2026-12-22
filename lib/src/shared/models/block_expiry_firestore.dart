/// وصل منطق مدد الحظر بـFirestore.
///
/// **ولماذا ملف منفصل:** `block_duration.dart` يبقى بلا اعتماديات ليُختبر
/// بـ`dart run` مباشرة — وهذا هو ما جعله قابل للتكذيب. وهنا تُعرَّف المعرفة
/// بنوع `Timestamp` وحدها، فلا تتسرّب إلى المنطق.
///
/// **و`Timestamp` ليست `DateTime`:** قراءة الحقل بـ`as DateTime?` تفشل **بصمت**
/// فيصير `null` — أي «دائم» — فيبقى الحظر سارياً بعد وقته بلا أي خطأ ظاهر.
/// وهذا هو الفخّ الذي وُجد هذا الملف لسدّه.
library;

import 'package:cloud_firestore/cloud_firestore.dart';

import 'block_duration.dart';

/// يحوّل قيمة Firestore إلى `DateTime`، أو `null` إن لم تكن لحظة.
///
/// والأنواع المذكورة هي ما يمكن أن يوجد فعلاً في الوثيقة: `Timestamp` (الصحيح)،
/// و`DateTime` (لو كتبها اختبار أو إصدار آخر)، و`String` بصيغة ISO (احتياط لما
/// كتبه كود بإصدار أقدم). وما عداها `null`.
DateTime? firestoreTimestampToDate(Object? raw) {
  if (raw is Timestamp) return raw.toDate();
  if (raw is DateTime) return raw;
  if (raw is String) {
    final parsed = DateTime.tryParse(raw.trim());
    if (parsed != null) return parsed.toUtc();
  }
  return null;
}

/// لحظة انتهاء حظر مقروءة من حقل وثيقة.
DateTime? blockExpiresAtFromField(Object? raw) =>
    blockExpiresAtFrom(raw, toDate: firestoreTimestampToDate);

/// هل حظرٌ حقل انتهائه [raw] قد انتهى عند [now]؟
///
/// **وغياب الحقل أو تلفه يعني «لم ينتهِ»:** وثيقة حظر بلا حقل انتهاء هي حظر
/// دائم — وهذا ضمان الترحيل لكل الحظر الذي سبق الميزة. وقيمة تالفة تُعامَل
/// كالدائم أيضاً: البقاء على المنع أسلم من فكّ حظر لم يُطلب فكّه.
bool isFieldBlockExpired(Object? raw, {required DateTime now}) =>
    isRawBlockExpired(raw, now: now, toDate: firestoreTimestampToDate);

/// هل وثيقة حظر ما زالت سارية؟
///
/// تجمع الحالتين: الوثيقة موجودة، **و**حقل انتهائها لم يمرّ بعد.
bool isBlockDocumentActive(
  DocumentSnapshot<Map<String, dynamic>> snapshot, {
  required DateTime now,
}) =>
    snapshot.exists &&
    !isFieldBlockExpired(snapshot.data()?['blockExpiresAt'], now: now);

/// هل حظرٌ مكتوب في **بيانات** وثيقة الصداقة قد انتهى عند [now]؟
///
/// **ولماذا لا تكفي وثيقة `blockedUsers`:** وثيقة الصداقة تحمل نسختها الخاصة
/// من الحالة (`status: 'blocked'` و`blockedBy`)، وهي ما تقرأه شاشة الملف العام
/// وقائمة الأصدقاء. فحذف وثيقة الحظر وحده يترك الصداقة «محظورة» إلى الأبد.
/// ودالةٌ واحدة تُجيب عن هذا السؤال تمنع اختلاف الجواب بين ثلاث شاشات.
///
/// **والغياب يعني «دائم»:** صداقة حُظرت قبل ميزة المدد بلا `blockDuration`
/// تبقى محظورة كما كانت — وهذا ضمان الترحيل نفسه في `block_duration.dart`.
///
/// [data] هي حقول وثيقة الصداقة كما قرأها العميل، لا `DocumentSnapshot`،
/// لأنها تُستعمل أيضاً في بديل الذاكرة وفي المعاملات.
bool isFriendshipBlockExpired(
  Map<String, dynamic>? data, {
  required DateTime now,
}) {
  if (data == null) return false;
  if (data['status'] != 'blocked') return false;
  if (blockDurationFromWire(data['blockDuration']).isPermanent) return false;
  return isFieldBlockExpired(data['blockExpiresAt'], now: now);
}
