/// أنواع أحداث سجل الغرفة وتبويباتها — **مفصولة عن النموذج** لسبب واحد:
/// ملف المنطق الخالص (`room_log_logic.dart`) يحتاج الأنواع والتبويبات ولا
/// يحتاج `DateTime` ولا Firestore، وهذا الملف بلا اعتماديات أصلاً فيُستورَد
/// من الطبقتين بلا سحب Firestore إلى اختبار `dart run`.
library;

/// أنواع أحداث السجل.
///
/// **والترتيب هنا لا يهمّ للعرض** (العرض مرتّب بالرقم التسلسلي)، لكنه يهمّ
/// للثبات: قيمة [index] تُستعمل كفاصل أخير في الفرز عند التعادل الكامل.
enum RoomLogEventType {
  memberJoined,
  memberLeft,
  memberKicked,
  memberBanned,
  memberUnbanned,
  memberVoiceMuted,
  memberVoiceUnmuted,
  memberTextBlocked,
  memberTextUnblocked,
  memberConnectionLost,
  memberConnectionRestored,
  ownershipTransferred,
  privacyMadePublic,
  privacyMadePrivate,
  privacyMadePassword,
}

/// تبويبات نافذة السجل. **الترتيب هنا هو ترتيب الأزرار**، والأول هو المفتوح
/// افتراضياً — وهو ما طلبه المستخدم نصاً: «تبيبة افتراضية محددة وهي الانضمام
/// والمغادرة».
enum RoomLogTab {
  joinAndLeave,
  kickAndBan,
  voiceMute,
  textBlock,
  connection,
  privacy,
  ownership,
}

/// اتجاه ترتيب السجل.
enum RoomLogOrder { newestFirst, oldestFirst }

/// اسم النوع ← قيمة، مع **عدم إسقاط المجهول**.
///
/// **ولماذا لا `firstWhere` مع `orElse` يرجع عنصراً ما:** حدث كتبه إصدار أحدث
/// من التطبيق يجب ألا يختفي من السجل ولا أن يُنسب إلى نوع لا يخصّه. فالرجوع
/// هنا `memberJoined` **مصحوب بتعليق في الواجهة**: يُعرض بنصّه التقني كي لا
/// يُظنّ أنه انضمام حقيقي. والمهم ألا يضيع الحدث، فضياعه يجعل السجل يناقض نفسه.
RoomLogEventType roomLogEventTypeFromName(String name) {
  for (final type in RoomLogEventType.values) {
    if (type.name == name) return type;
  }
  return RoomLogEventType.memberJoined;
}

/// هل النوع معروف في هذا الإصدار؟
bool roomLogEventTypeIsKnown(String name) =>
    RoomLogEventType.values.any((type) => type.name == name);
