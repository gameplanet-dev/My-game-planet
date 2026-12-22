/// قرار إشعار «ردّ الإدارة على تذكرة» — دالة **خالصة** بلا I/O لتُختبَر.
///
/// **نمط مستعمل في هذا العامل بالفعل** (`support_email.js` · `moderation_outcome.js`
/// · `goalball_tempo.js`): القرار في ملف خالص يُحكَم عليه بـ`node`، والـI/O في
/// `index.js`. والسبب العملي: `notificationEventFromFirestore` دالة عملاقة
/// تحتاج Firestore وبيئة Cloudflare، فلا يمكن الحكم على أي فرع منها إلا بنشر
/// حقيقي — و«النشر ثم التجربة» طريقة سيئة لاكتشاف أن شرطاً واحداً ناقص.
///
/// **الفرع الخطر الذي وُلد منه هذا الملف:** لولا `isAdmin` لاستطاع أي مستخدم
/// مسجّل أن يطلق نوع `ticketReply` فيُشعِر أي لاعب بنفسه. والعميل لا يحمي:
/// هو قابل للتعديل، والتعديل يفتح الباب. الحارس الحقيقي هنا.
///
/// @param {{isAdmin: boolean, ticketDocumentOk: boolean, ownerId: unknown,
///          adminReply: unknown, ticketSubject: unknown, updatedAt: unknown,
///          documentId: unknown}} facts
/// @returns {{allowed: boolean, reason: string|null, recipientId?: string,
///            idempotencyKey?: string, subject?: string}}
export function resolveTicketReplyNotification({
  isAdmin,
  ticketDocumentOk,
  ownerId,
  adminReply,
  ticketSubject,
  updatedAt,
  documentId,
}) {
  // ── ١. الحارس الأمني — أولاً وقبل أي قراءة ─────────────────────────────
  // ويُفحَص **قبل** التحقق من المعرّف عمداً: غير المسؤول لا يجب أن يعرف حتى
  // إن كان معرّف التذكرة صالحاً أم لا. ترتيب الفحوص معلومة بحدّ ذاته.
  if (isAdmin !== true) {
    return { allowed: false, reason: 'not_admin' };
  }

  // ── ٢. معرّف التذكرة: نفس شكل بقية الأنواع ─────────────────────────────
  // التقييد بالمحارف الآمنة يمنع تمرير مسار Firestore مُصنَّع
  // (`../users/x`) فيُقرأ مستند آخر ويُستخرج `ownerId` منه.
  if (typeof documentId !== 'string' || !/^[A-Za-z0-9_-]{1,128}$/.test(documentId)) {
    return { allowed: false, reason: 'invalid_ticket_id' };
  }

  // ── ٣. التذكرة موجودة ومقروءة ─────────────────────────────────────────
  if (ticketDocumentOk !== true) {
    return { allowed: false, reason: 'ticket_unreadable' };
  }

  // ── ٤. صاحب التذكرة معلوم ────────────────────────────────────────────
  if (typeof ownerId !== 'string' || ownerId.length === 0) {
    return { allowed: false, reason: 'no_recipient' };
  }

  // ── ٥. لا إشعار بلا ردّ فعلي ──────────────────────────────────────────
  // تغيير الحالة وحدها (`underReview` ← `resolved`) يُحفظ بـ`adminReply`
  // فارغاً. وإشعار اللاعب بأن «الإدارة ردّت» ثم لا يجد رداً **يُكذّب كل
  // إشعار تالٍ** — والثقة المفقودة لا تُستعاد بإصلاح لاحق.
  if (typeof adminReply !== 'string' || adminReply.trim().length === 0) {
    return { allowed: false, reason: 'empty_reply' };
  }

  // ── ٦. مفتاح عدم التكرار ──────────────────────────────────────────────
  // الردّ الثاني على نفس التذكرة **يجب أن يُشعِر مرة أخرى**. ولو كان المفتاح
  // بمعرّف التذكرة وحده لاعتُبر الثاني تكراراً للأول فصمت — وهذا أسوأ من
  // إشعار مكرر: صمت كامل في موضع تنتظر فيه الإجابة.
  //
  // ونجمع **الختم الزمني ونصّ الرد** لا الطول وحده: ردان مختلفان بطول واحد
  // («تم» و«لا») كانا سيتصادمان. والختم وحده لا يكفي أيضاً إن كتبه عميل
  // بلا `serverTimestamp` فتساوى ختمان.
  const stamp = typeof updatedAt === 'string' ? updatedAt : '';
  const idempotencyKey = `ticket:${documentId}:${stamp}:${adminReply.trim()}`;

  const subject = typeof ticketSubject === 'string' && ticketSubject.trim().length > 0
    ? ticketSubject.trim()
    : '';

  return {
    allowed: true,
    reason: null,
    recipientId: ownerId,
    idempotencyKey,
    // الموضوع اختياري: غيابه يُسقط الذِيل من نص الإشعار ولا يُسقط الإشعار —
    // فالتذكرة القديمة قد تخلو منه، واللاعب يحتاج الخبر أكثر من التفصيل.
    ...(subject ? { subject } : {}),
  };
}
