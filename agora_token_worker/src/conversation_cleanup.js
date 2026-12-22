/// عدد سطور المعاينة المحفوظة على الوثيقة. يقابل `kConversationPreviewLimit`
/// في `lib/src/features/social/data/social_repository.dart` — رقمان في لغتين
/// لا يجمعهما مُصرِّف، فالعميل يقرأ ما نكتبه؛ فإن اختلفا عرض العميل سطراً أو
/// ثلاثة بلا أن يشكو شيء. واثنان لأن سطراً واحداً لا يُظهر حواراً.
export const PREVIEW_LIMIT = 2;

export function isDeletedForUser(document, userId) {
  if (!userId) return false;
  return (
    document?.fields?.deletedFor?.mapValue?.fields?.[userId]?.booleanValue ===
    true
  );
}

/// يحسب معاينة محادثة مخصّصة لمستخدمٍ أخفى جزءاً من رسائلها («حذف من عندي»).
/// يرجع `null` إذا كانت كل الرسائل الباقية ظاهرةً له أصلاً فلا حاجة للتجاوز.
export function computePreviewOverrideForUser(
  remainingDocs,
  userId,
  { asOf },
) {
  if (!userId) return null;
  const hasHidden = remainingDocs.some((doc) => isDeletedForUser(doc, userId));
  if (!hasHidden) return null;
  const visible = remainingDocs.filter((doc) => !isDeletedForUser(doc, userId));
  const survivors = newestSurvivors(
    visible.map(survivorSummary).filter(Boolean),
  );
  return {
    asOf,
    hiddenAll: visible.length === 0,
    lastMessage: survivors.length > 0 ? survivors[0].body : '',
    recentMessages: survivors,
  };
}

/// ملخّص رسالة **باقية** من وثيقة Firestore REST، أو `null` إن لم تصلح للمعاينة.
///
/// ولماذا هذا موجود أصلاً؟ لأن حذف الرسائل لا يُحدّث `recentMessages` على
/// الوثيقة، فتبقى قائمة «الرسائل الخاصة» تعرض رسائل محذوفة كآخر ما قيل. وملخّص
/// الباقي **معروف أصلاً** في تمريرة الحذف — كل وثيقة أُدرجت إمّا حُذفت وإمّا
/// بقيت — فلا حاجة إلى استعلام جديد لمعرفته.
///
/// والرفض عند غياب `body` يُطابق ما يفعله قارئ العميل
/// (`ConversationPreview.listFrom` يتخطّى ما جسمه فارغ)، فلا نكتب سطراً يعرضه
/// العميل فارغاً أو يُسقطه فيصير العدّ في الواجهة مخالفاً للمخزَّن.
export function survivorSummary(document) {
  const body = document?.fields?.body?.stringValue;
  if (typeof body !== 'string' || body.trim().length === 0) return null;
  const senderId = document?.fields?.senderId?.stringValue;
  const sentAt = document?.fields?.sentAt?.timestampValue;
  const sentAtMs = typeof sentAt === 'string' ? Date.parse(sentAt) : NaN;
  return {
    body: body.trim(),
    senderId: typeof senderId === 'string' ? senderId : '',
    sentAt: typeof sentAt === 'string' ? sentAt : null,
    sentAtMs: Number.isFinite(sentAtMs) ? sentAtMs : 0,
  };
}

/// أحدث [limit] ملخّصاً، مرتّبةً من الأحدث إلى الأقدم.
///
/// **والترتيب بالأرقام لا بالنصّ.** `timestampValue` يعود بصيغة RFC3339 بدقّة
/// ثوانٍ أو أجزاء منها، ومقارنتها نصّاً تُخطئ عند حدّ الثانية:
/// `...12:00:00.123Z` تُقرأ **أقدم** من `...12:00:00Z` لأن `.` تسبق `Z` —
/// فيُعرض سطر قديم مكان الأحدث. والتحويل إلى أرقام يُلغي هذا الباب.
export function newestSurvivors(entries, limit = PREVIEW_LIMIT) {
  const size = Number.isInteger(limit) && limit > 0 ? limit : PREVIEW_LIMIT;
  return [...entries]
    .sort((first, second) => (second.sentAtMs || 0) - (first.sentAtMs || 0))
    .slice(0, size);
}

/// قرار مصير وثيقة المحادثة بعد حذف رسائلها.
///
/// **العطل الذي يحرسه:** ظهور الطرف في «الرسائل الخاصة» لا مصدره الرسائل، بل
/// استعلام `participants arrayContains(uid)` على وثيقة `conversations/{id}`.
/// فوثيقة تبقى بعد حذف كل الرسائل = اسم يبقى في القائمة أبداً برغم أن المستخدم
/// حذف كل شيء — وهو ما أُبلغ عنه: «أحذف الكل، أخرج، أعود فأجده هناك».
///
/// **والحذف بلا حارس عطلٌ أسوأ من العطل:** لو حُذفت الوثيقة وفيها رسالة صارت
/// الرسالة يتيمة — قاعدة قراءة الرسائل تشترط وجود وثيقة المحادثة، فلا يقرؤها
/// أحد إلى الأبد. ولهذا لا تُحذف الوثيقة في المسار المفلتر إلا بعد قفل المحادثة
/// وإعادة العدّ.
///
/// لماذا دالّة خالصة؟ لأن **القرار** هو ما يجب أن يُختبر لا سطور الـWorker،
/// ولأن كل نداء شبكة يخفي الحقيقة: `configured: false` تُقرأ كما لو كانت عطل
/// Firestore وهي في الحقيقة سِرّ غير مضبوط.
///
/// @param {{ filterType: string|null|undefined, remainingMessages: number }} facts
///   `filterType` نصّ `'voice'`/`'text'` أو `null` لحذف كل شيء.
///   `remainingMessages` عدد الرسائل الباقية **بعد** الحذف — يُقرأ في المسار
///   المفلتر وحده، ويُهمَل في المسار الكامل.
/// @returns {{ deleteDocument: boolean, closeBeforeDelete: boolean, recheckAfterClose: boolean }}
///   `closeBeforeDelete` تعني «اكتب `closed: true` في هذه المرحلة قبل حذف
///   الوثيقة»؛ وفي المسار الكامل القفل مكتوب أصلاً فلا يُعاد.
export function planConversationCleanup({ filterType, remainingMessages }) {
  const isFullDelete = filterType === null || filterType === undefined;
  if (!isFullDelete && remainingMessages !== 0) {
    // بقي شيء من النوع الآخر ⇒ المحادثة قائمة، والوثيقة تبقى.
    //
    // و`!== 0` لا `> 0` عن قصد: قيمة مفقودة أو `NaN` أو نصّ «0» تعني «لا
    // أعرف». و«لا أعرف» تُبقي الوثيقة — إبقاء محادثة خطأً يُرى ويُصلح، وحذف
    // محادثة فيها رسالة يُفقدها بلا رجعة.
    return {
      deleteDocument: false,
      closeBeforeDelete: false,
      recheckAfterClose: false,
    };
  }
  if (isFullDelete) {
    // المسار الكامل حذف كل وثيقة أدرجها — صفحةً صفحة حتى نفاد `pageToken` —
    // فلم يبقَ شيء. ولا يسأل عن `remainingMessages` لأنه لا يُبقي شيئاً أصلاً.
    // وهو أيضاً أغلق المحادثة **قبل** الحذف، فلا قفل ثانياً ولا إعادة عدّ.
    return {
      deleteDocument: true,
      closeBeforeDelete: false,
      recheckAfterClose: false,
    };
  }
  // المفلتر أفرغ المحادثة ⇒ الوثيقة تُحذف. لكن قبلها: قفل، ثم إعادة عدّ.
  //
  // القفل (`firestore.rules:594`) يرفض كل تحديث عميل على محادثة `closed`،
  // فتسقط معاملة الإرسال كاملةً ولا تدخل رسالة بعده؛ وإعادة العدّ تكشف رسالة
  // سبقت القفل — وعندها يُتخلّى عن الحذف وتُفتح المحادثة.
  return {
    deleteDocument: true,
    closeBeforeDelete: true,
    recheckAfterClose: true,
  };
}
