// اختبار قرار إشعار ردّ الإدارة — يُشغَّل بـ`node` مباشرة بلا بيئة Cloudflare.
//
// التشغيل:
//   node src/ticket_reply_notification.test.js
//
// **كل حالة هنا تقابل عطلاً حقيقياً** يمكن أن يقع لو حُذف شرط: غير المسؤول
// يُشعِر، ردّ فارغ يُشعِر، ردّ ثانٍ يُسقَط بصمت، مسار مُصنَّع يُقرأ.

import { resolveTicketReplyNotification } from './ticket_reply_notification.js';

let passed = 0;
let failed = 0;

function check(label, condition, detail) {
  if (condition) {
    passed++;
    console.log(`  [OK  ] ${label}`);
  } else {
    failed++;
    console.log(`  [FAIL] ${label}${detail ? ` — ${detail}` : ''}`);
  }
}

// أساس سليم: كل استدعاء يعدّل حقلاً واحداً فقط ليكون سبب الفشل واضحاً.
const base = {
  isAdmin: true,
  ticketDocumentOk: true,
  ownerId: 'user_123',
  adminReply: 'تمت معالجة بلاغكم.',
  ticketSubject: 'مشكلة في الصوت',
  updatedAt: '2026-09-15T21:00:00Z',
  documentId: 'ticket_abc',
};

const resolve = (overrides = {}) =>
  resolveTicketReplyNotification({ ...base, ...overrides });

console.log('='.repeat(68));
console.log('  اختبار قرار إشعار ردّ الإدارة على التذكرة');
console.log('='.repeat(68));

console.log('\n── ١. المسار السليم ──');
{
  const result = resolve();
  check('مسؤول + تذكرة صالحة + ردّ غير فارغ ⇒ يُسمح', result.allowed === true, `reason=${result.reason}`);
  check('المستلم هو صاحب التذكرة', result.recipientId === 'user_123', `recipientId=${result.recipientId}`);
  check('المفتاح يحوي معرّف التذكرة', result.idempotencyKey.includes('ticket_abc'), result.idempotencyKey);
  check('الموضوع يُمرَّر', result.subject === 'مشكلة في الصوت', `subject=${result.subject}`);
}

console.log('\n── ٢. الحارس الأمني (الأهمّ) ──');
{
  check('غير مسؤول ⇒ يُرفض', resolve({ isAdmin: false }).allowed === false);
  check('غير مسؤول ⇒ السبب not_admin', resolve({ isAdmin: false }).reason === 'not_admin');
  check('isAdmin غائب ⇒ يُرفض (لا «صحيح افتراضياً»)', resolveTicketReplyNotification({ ...base, isAdmin: undefined }).allowed === false);
  check('isAdmin نصّي "true" ⇒ يُرفض (فحص صارم لا تحويل ضمني)', resolve({ isAdmin: 'true' }).allowed === false);
  // السبب يُفحَص قبل المعرّف: غير المسؤول لا يعرف شيئاً عن صلاحية المعرّف.
  check(
    'غير مسؤول + معرّف خاطئ ⇒ not_admin (الترتيب صحيح)',
    resolve({ isAdmin: false, documentId: 'bad/../path' }).reason === 'not_admin',
  );
}

console.log('\n── ٣. معرّف التذكرة ──');
{
  check('معرّف فارغ ⇒ يُرفض', resolve({ documentId: '' }).allowed === false);
  check('معرّف فيه شرطة مائلة ⇒ يُرفض (منع مسار مُصنَّع)', resolve({ documentId: '../users/x' }).allowed === false);
  check('معرّف فيه نقطتان ⇒ يُرفض', resolve({ documentId: 'a:b' }).allowed === false);
  check('معرّف فيه فراغ ⇒ يُرفض', resolve({ documentId: 'a b' }).allowed === false);
  check('معرّف Firestore نموذجي ⇒ يُقبل', resolve({ documentId: 'Ab3_x-Y9z' }).allowed === true);
  check('معرّف طويل جداً (129) ⇒ يُرفض', resolve({ documentId: 'a'.repeat(129) }).allowed === false);
  check('معرّف بطول 128 ⇒ يُقبل', resolve({ documentId: 'a'.repeat(128) }).allowed === true);
  check('معرّف ليس نصاً ⇒ يُرفض', resolve({ documentId: 12345 }).allowed === false);
}

console.log('\n── ٤. التذكرة والمستلم ──');
{
  check('تذكرة غير مقروءة ⇒ يُرفض', resolve({ ticketDocumentOk: false }).allowed === false);
  check('تذكرة غير مقروءة ⇒ السبب ticket_unreadable', resolve({ ticketDocumentOk: false }).reason === 'ticket_unreadable');
  check('صاحب التذكرة غائب ⇒ يُرفض', resolve({ ownerId: undefined }).allowed === false);
  check('صاحب التذكرة نصّ فارغ ⇒ يُرفض', resolve({ ownerId: '' }).allowed === false);
  check('صاحب التذكرة ليس نصاً ⇒ يُرفض', resolve({ ownerId: 42 }).allowed === false);
}

console.log('\n── ٥. الردّ الفارغ (عطل صامت شائع) ──');
{
  check('ردّ undefined ⇒ يُرفض', resolve({ adminReply: undefined }).allowed === false);
  check('ردّ سلسلة فارغة ⇒ يُرفض', resolve({ adminReply: '' }).allowed === false);
  check('ردّ فراغات فقط ⇒ يُرفض', resolve({ adminReply: '   \n\t ' }).allowed === false);
  check('ردّ فراغات فقط ⇒ السبب empty_reply', resolve({ adminReply: '  ' }).reason === 'empty_reply');
  check('ردّ فيه محتوى فعلي ⇒ يُقبل', resolve({ adminReply: 'x' }).allowed === true);
}

console.log('\n── ٦. عدم التكرار: ردّ ثانٍ يجب أن يُشعِر ──');
{
  const first = resolve({ adminReply: 'الردّ الأول', updatedAt: '2026-09-15T21:00:00Z' });
  const second = resolve({ adminReply: 'الردّ الثاني', updatedAt: '2026-09-15T22:00:00Z' });
  check('ردّان مختلفان ⇒ مفتاحان مختلفان', first.idempotencyKey !== second.idempotencyKey);

  // العطل الذي أُصلح: ردان مختلفان **بنفس الطول** كانا يتصادمان لو كان
  // المفتاح بالطول وحده. («تم» و«لا» كلاهما حرفان.)
  const a = resolve({ adminReply: 'تم', updatedAt: '2026-09-15T21:00:00Z' });
  const b = resolve({ adminReply: 'لا', updatedAt: '2026-09-15T21:00:00Z' });
  check('ردّان مختلفان بنفس الطول ونفس الختم ⇒ مفتاحان مختلفان', a.idempotencyKey !== b.idempotencyKey, `${a.idempotencyKey} / ${b.idempotencyKey}`);

  // نفس الرد بنفس الختم ⇒ نفس المفتاح (هذا هو المطلوب: منع الإرسال المزدوج
  // عند إعادة محاولة العميل بعد نجاح الكتابة).
  const retry1 = resolve({ adminReply: 'نفس النص', updatedAt: '2026-09-15T21:00:00Z' });
  const retry2 = resolve({ adminReply: 'نفس النص', updatedAt: '2026-09-15T21:00:00Z' });
  check('إعادة المحاولة (نفس الرد والختم) ⇒ نفس المفتاح', retry1.idempotencyKey === retry2.idempotencyKey);

  // ختم مفقود (تذكرة قديمة): يبقى المفتاح يميّز بين الردود بالنص.
  const noStamp1 = resolve({ adminReply: 'الأول', updatedAt: undefined });
  const noStamp2 = resolve({ adminReply: 'الثاني', updatedAt: undefined });
  check('بلا ختم زمني ⇒ يبقى التمييز بالنص', noStamp1.idempotencyKey !== noStamp2.idempotencyKey);
  check('بلا ختم زمني ⇒ لا كلمة "undefined" في المفتاح', !noStamp1.idempotencyKey.includes('undefined'), noStamp1.idempotencyKey);
}

console.log('\n── ٧. الموضوع اختياري لا شرط ──');
{
  const noSubject = resolve({ ticketSubject: undefined });
  check('بلا موضوع ⇒ يُسمح (لا يُسقط الإشعار)', noSubject.allowed === true);
  check('بلا موضوع ⇒ subject غائب من النتيجة', noSubject.subject === undefined);
  const blankSubject = resolve({ ticketSubject: '   ' });
  check('موضوع فراغات ⇒ يُعامل كغائب', blankSubject.subject === undefined);
}

console.log(`\n${'='.repeat(68)}`);
console.log(`  النتيجة: ${passed} نجحاً · ${failed} فشلاً`);
console.log('='.repeat(68));
if (failed > 0) process.exitCode = 1;
