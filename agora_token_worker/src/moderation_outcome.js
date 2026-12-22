/// حسم أثر الإجراء الإشرافي على **الجهاز** — دالة خالصة (بلا I/O) لتُختبَر.
///
/// **السياق:** `handleModerateUser` يقرأ `users/{uid}.deviceFingerprint` ثم
/// يكتب/يمسح `bannedDevices/{fingerprint}`. وكان ناتج هذه الخطوة **يُسقَط**،
/// والردّ `success` دائماً — فيقرأ المسؤول «تم حظر المستخدم بنجاح» والحساب وحده
/// محظور والجهاز حرّ. وحظر الجهاز هو ما يصمد لإعادة التثبيت، فهو نصف الإجراء
/// الذي لا يجوز أن يُبلَّغ عنه كنجاح مطلق.
///
/// وفصل القرار هنا يجعل الأسباب الثلاثة قابلة للاختبار بدل أن تكون مشروطة ببيئة
/// Cloudflare، وهو نفس نمط `support_email.js` (منطق خالص + حقن الأثر).
///
/// @param {{userDocumentOk: boolean, fingerprint: string, writeOk: boolean}} facts
/// @returns {{applied: boolean, reason: string|null}}
export function resolveDeviceOutcome({ userDocumentOk, fingerprint, writeOk }) {
  // وثيقة اللاعب نفسها غير مقروءة ⇒ لا نعرف البصمة أصلاً، فلا ندّعي شيئاً.
  if (!userDocumentOk) {
    return { applied: false, reason: 'user_document_unreadable' };
  }
  // حساب لم يفتح التطبيق منذ إضافة الحقل (أو لم يُكمل ملفه فلا وثيقة له):
  // لا بصمة ⇒ لا يمكن حظر جهازه ولا رفع الحظر عنه.
  if (!fingerprint) {
    return { applied: false, reason: 'no_fingerprint' };
  }
  // Firestore رفض الكتابة (أو الحذف). و`deleteFirestoreDocument` يعدّ 404 نجاحاً
  // لأن حذف ما ليس موجوداً نتيجة صحيحة، فلا يصل هنا إلا فشل حقيقي.
  if (!writeOk) {
    return { applied: false, reason: 'write_failed' };
  }
  return { applied: true, reason: null };
}
