/// قرار إشعار المكالمة الصوتية الخاصة («incomingCall» و«callCanceled») — دالة خالصة بلا I/O.
///
/// تتبع نمط `ticket_reply_notification.js` بفصل المنطق الصرف في وحدة قابلة للاختبار
/// المباشر بـ Node، بينما تتولى `notificationEventFromFirestore` قراءة وثيقة Firestore.
export function resolveVoiceCallNotification({
  type,
  senderId,
  callDocumentOk,
  callerId,
  calleeId,
  callerDisplayName,
  status,
  updatedAt,
  documentId,
}) {
  if (type !== 'incomingCall' && type !== 'callCanceled') {
    return { allowed: false, reason: 'unsupported_call_type' };
  }
  if (typeof senderId !== 'string' || senderId.length === 0) {
    return { allowed: false, reason: 'missing_sender' };
  }
  if (typeof documentId !== 'string' || !/^[A-Za-z0-9_-]{1,128}$/.test(documentId)) {
    return { allowed: false, reason: 'invalid_call_id' };
  }
  if (callDocumentOk !== true) {
    return { allowed: false, reason: 'call_unreadable' };
  }
  if (typeof callerId !== 'string' || callerId.length === 0 ||
      typeof calleeId !== 'string' || calleeId.length === 0 ||
      callerId === calleeId) {
    return { allowed: false, reason: 'invalid_participants' };
  }

  if (type === 'incomingCall') {
    if (callerId !== senderId) {
      return { allowed: false, reason: 'sender_not_caller' };
    }
    if (status !== 'ringing') {
      return { allowed: false, reason: 'call_not_ringing' };
    }
    const cleanCallerName = typeof callerDisplayName === 'string' && callerDisplayName.trim().length > 0
      ? callerDisplayName.trim().slice(0, 100)
      : 'مستخدم';
    return {
      allowed: true,
      reason: null,
      recipientId: calleeId,
      idempotencyKey: `voice-call:ring:${documentId}`,
      dataOnly: true,
      data: {
        type: 'incoming_call',
        callId: documentId,
        callerId,
        callerDisplayName: cleanCallerName,
      },
    };
  }

  // `callCanceled`: يرسلها أحد المشاركين عند الإلغاء أو الرفض أو الإنهاء لإسكات الرنين.
  if (senderId !== callerId && senderId !== calleeId) {
    return { allowed: false, reason: 'sender_not_participant' };
  }
  const terminalStatuses = ['canceled', 'ended', 'missed', 'rejected', 'busy'];
  if (!terminalStatuses.includes(status)) {
    return { allowed: false, reason: 'call_not_terminal' };
  }
  const recipientId = senderId === callerId ? calleeId : callerId;
  const stamp = typeof updatedAt === 'string' ? updatedAt : '';
  return {
    allowed: true,
    reason: null,
    recipientId,
    idempotencyKey: `voice-call:cancel:${documentId}:${senderId}:${status}:${stamp}`,
    dataOnly: true,
    data: {
      type: 'call_canceled',
      callId: documentId,
      status,
    },
  };
}
