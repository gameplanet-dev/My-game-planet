/// قرار إشعار «عرض الانتقال إلى لعبة أخرى» — دالة خالصة بلا I/O.
///
/// **ولماذا إشعار أصلاً؟** العرض كان يصل عبر مستمع Firestore داخل شاشة الغرفة
/// وحدها، فمن كان في الخلفية أو في شاشة أخرى لم يعلم بالانتقال حتى تنتهي
/// صلاحية العرض (٣ دقائق) — أي أن الميزة كانت تعمل لمن لا يحتاجها، وتغيب عن
/// من يحتاجها. الإشعار يجعل العرض يصل حيث يكون اللاعب.
///
/// تتبع نمط `voice_call_notification.js`: منطق صرف قابل للاختبار بـ Node،
/// بينما تتولى `notificationEventFromFirestore` قراءة وثيقة Firestore.
export function resolveRoomMoveOfferNotification({
  type,
  senderId,
  offerDocumentOk,
  roomId,
  offerId,
  initiatorId,
  initiatorName,
  targetRoomId,
  targetRoomName,
  targetRoomType,
  expiresAtMs,
  recipientIds,
  nowMs,
}) {
  if (type !== 'roomMoveOffer') {
    return { allowed: false, reason: 'unsupported_type' };
  }
  if (typeof senderId !== 'string' || senderId.length === 0) {
    return { allowed: false, reason: 'missing_sender' };
  }
  if (offerDocumentOk !== true) {
    return { allowed: false, reason: 'offer_unreadable' };
  }
  // **المرسِل هو المبادر نفسه، لا أي عضو آخر.** بدون هذا الشرط يستطيع عضو
  // في الغرفة أن يُشعل إشعارات الانتقال لأصدقائه في الغرفة نفسها بلا عرض
  // حقيقي، فيصير الإشعار قناة إزعاج لا انعكاساً لحالة.
  if (typeof initiatorId !== 'string' || initiatorId !== senderId) {
    return { allowed: false, reason: 'sender_not_initiator' };
  }
  if (typeof roomId !== 'string' || roomId.length === 0 ||
      typeof offerId !== 'string' || offerId.length === 0) {
    return { allowed: false, reason: 'invalid_reference' };
  }
  if (typeof targetRoomId !== 'string' || targetRoomId.length === 0) {
    return { allowed: false, reason: 'invalid_target' };
  }
  // العرض المنتهي لا يُنبَّه عليه: الإشعار يصل بعد ثوانٍ من الإرسال عادةً، لكن
  // التأخير ممكن (جهاز نائم)، وإشعارٌ يفتح غرفة رحل عنها الجميع أسوأ من صمت.
  if (typeof expiresAtMs !== 'number' || !Number.isFinite(expiresAtMs) ||
      expiresAtMs <= nowMs) {
    return { allowed: false, reason: 'offer_expired' };
  }

  const recipients = [...new Set(
    (Array.isArray(recipientIds) ? recipientIds : [])
      .filter((id) => typeof id === 'string' && id.length > 0 && id !== senderId),
  )];
  if (recipients.length === 0) {
    return { allowed: false, reason: 'no_recipients' };
  }

  const cleanName = typeof initiatorName === 'string' && initiatorName.trim().length > 0
    ? initiatorName.trim().slice(0, 100)
    : 'مستخدم';
  const cleanTargetName = typeof targetRoomName === 'string' && targetRoomName.trim().length > 0
    ? targetRoomName.trim().slice(0, 60)
    : 'لعبة أخرى';

  return {
    allowed: true,
    reason: null,
    recipientIds: recipients,
    // مفتاح واحد للعرض كله (لا لكل مستلم): العرض حدث واحد، وإعادة المحاولة
    // يجب أن تُسكِت التكرار لا أن تُرسل نسخة ثانية إلى كل عضو.
    idempotencyKey: `room-move-offer:${roomId}:${offerId}`,
    data: {
      type: 'roomMoveOffer',
      // `roomId` هي **الغرفة المصدر**: الضغط على الإشعار يفتحها، فتُطلق
      // نافذة العرض التلقائية القائمة نفسها — لا مسار قبول ثانٍ يُصان مرتين.
      roomId,
      offerId,
      targetRoomId,
      targetRoomName: cleanTargetName,
      targetRoomType: typeof targetRoomType === 'string' ? targetRoomType : '',
      initiatorName: cleanName,
    },
  };
}
