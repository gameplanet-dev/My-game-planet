// عقد إرسال تذاكر الدعم بالبريد على الخادم.
//
// **الشكوى التي يحرسها هذا الملف (حرفياً):**
//   «أرسل تذكرة يقول تم حفظ التذكرة بنجاح ولكن تعذر إرسالها إلى البريد الإلكتروني»
//
// سببان مختلفان تماماً كانا يُنتجان العَرَض نفسه:
//
//  1. **العطل الحقيقي كان مجهولاً.** الكود كان يفعل `await resendResponse.json()`
//     ثم `catch (_) { return 'email_delivery_failed' }`، فيُسقط جسم الردّ كاملاً.
//     ورمز `email_delivery_failed` الواحد كان يبتلع أربعة أعطال مختلفة الجوهر:
//     نطاق إرسال غير موثّق، مفتاح منتهٍ، حدّ استهلاك، ومستلم مرفوض. لا سجلّ
//     ولا تفصيل — أي أن تشخيص العطل كان مستحيلاً بالبناء.
//
//  2. **نطاق إرسال غير موثّق كان يُهدر التذكرة بلا بديل.** حين يُضبط
//     `SUPPORT_FROM_EMAIL` على نطاق غير موثّق في Resend يرفض الإرسال بـ403،
//     مع أن العنوان التجريبي لـResend ينجح إلى بريد صاحب الحساب. الآن تُعاد
//     المحاولة به تلقائياً.
//
// **حدّ هذا الفحص، بصراحة:** لا يلمس الشبكة ولا `fetch` ولا Firestore ولا
// التحقق من رمز Firebase. يغطي قرارات التصنيف وإعادة المحاولة وحدها — وهي
// القرارات التي كانت مفقودة. `send` يُحقَن، فكل مسار عطل قابل للاختبار بلا
// مفاتيح ولا شبكة.
import assert from 'node:assert/strict';

import {
  classifyResendFailure,
  deliverSupportTicketEmail,
  normalizeEmailSecret,
  resolveSupportFromAddress,
  sandboxFromAddress,
  shouldRetryWithSandbox,
} from '../src/support_email.js';

let passed = 0;
const failures = [];

function check(name, fn) {
  try {
    fn();
    passed += 1;
    console.log(`  ✓ ${name}`);
  } catch (error) {
    failures.push({ name, error });
    console.log(`  ✗ ${name}\n      ${error.message}`);
  }
}

async function checkAsync(name, fn) {
  try {
    await fn();
    passed += 1;
    console.log(`  ✓ ${name}`);
  } catch (error) {
    failures.push({ name, error });
    console.log(`  ✗ ${name}\n      ${error.message}`);
  }
}

/// يسجّل نداءات `send` ويعيد ردوداً مُعدّة سلفاً بالترتيب.
function fakeSend(responses) {
  const calls = [];
  const send = async (from) => {
    calls.push(from);
    const next = responses[Math.min(calls.length - 1, responses.length - 1)];
    if (next instanceof Error) throw next;
    return next;
  };
  return { send, calls };
}

const ok = () => ({ ok: true, status: 200, raw: '{"id":"abc"}' });
const unverifiedDomain = () => ({
  ok: false,
  status: 403,
  raw: '{"statusCode":403,"message":"The example.com domain is not verified. Please, add and verify your domain on https://resend.com/domains"}',
});
const testingRecipient = () => ({
  ok: false,
  status: 403,
  raw: '{"statusCode":403,"message":"You can only send testing emails to your own email address (owner@example.com). To send emails to other recipients, please verify a domain at resend.com/domains."}',
});

const silentLog = { warn() {}, error() {} };

console.log('\n— تصنيف أعطال Resend —');

check('403 «testing emails only» ⇒ قيد الوضع التجريبي لا نطاق غير موثّق', () => {
  // **مهم:** رسالة الوضع التجريبي تذكر «verify a domain» أيضاً، فإن قُدِّم
  // فحص «not verified» عليها لَصُنِّف العطل خطأً وضاعت إعادة المحاولة.
  assert.equal(
    classifyResendFailure(403, testingRecipient().raw),
    'resend_test_recipient_required',
  );
});

check('403 «domain is not verified» ⇒ نطاق غير موثّق', () => {
  assert.equal(
    classifyResendFailure(403, unverifiedDomain().raw),
    'resend_domain_not_verified',
  );
});

check('401 ⇒ مفتاح غير صالح', () => {
  assert.equal(classifyResendFailure(401, '{"message":"Invalid API key"}'), 'resend_api_key_invalid');
});

check('429 ⇒ تجاوز الحد', () => {
  assert.equal(classifyResendFailure(429, '{"message":"Too many requests"}'), 'resend_quota_exceeded');
});

check('422 invalid ⇒ مستلم مرفوض', () => {
  assert.equal(classifyResendFailure(422, '{"message":"Invalid `to` field"}'), 'invalid_recipient');
});

check('500 بلا رسالة معروفة ⇒ العطل العام', () => {
  assert.equal(classifyResendFailure(500, 'upstream exploded'), 'email_delivery_failed');
});

check('جسم فارغ لا يرمي استثناءً', () => {
  assert.equal(classifyResendFailure(403, ''), 'email_delivery_failed');
  assert.equal(classifyResendFailure(undefined, undefined), 'email_delivery_failed');
});

console.log('\n— عنوان الإرسال —');

check('عنوان مضبوط يُقصّ من الفراغات', () => {
  assert.equal(
    resolveSupportFromAddress({ SUPPORT_FROM_EMAIL: '  GamePlanet <a@b.com>  ' }),
    'GamePlanet <a@b.com>',
  );
});

check('فراغ أو غياب ⇒ العنوان التجريبي', () => {
  assert.equal(resolveSupportFromAddress({ SUPPORT_FROM_EMAIL: '   ' }), sandboxFromAddress);
  assert.equal(resolveSupportFromAddress({}), sandboxFromAddress);
  assert.equal(resolveSupportFromAddress(undefined), sandboxFromAddress);
  assert.equal(normalizeEmailSecret('  "re_12345"  \n'), 're_12345');
  assert.equal(
    classifyResendFailure(422, '{"message":"Invalid `from` field"}'),
    'resend_domain_not_verified',
  );
  assert.equal(
    shouldRetryWithSandbox(
      { ok: false, status: 422, raw: '{"message":"Invalid `from` field"}' },
      'bad@unverified.com',
    ),
    true,
  );
});

console.log('\n— قرار إعادة المحاولة —');

check('نطاق غير موثّق ⇒ نعيد المحاولة', () => {
  assert.equal(shouldRetryWithSandbox(unverifiedDomain(), 'GamePlanet <a@b.com>'), true);
});

check('العنوان المضبوط هو التجريبي ⇒ لا تكرار عبثي', () => {
  assert.equal(shouldRetryWithSandbox(unverifiedDomain(), sandboxFromAddress), false);
});

check('مفتاح منتهٍ أو حدّ استهلاك ⇒ لا إعادة محاولة', () => {
  assert.equal(shouldRetryWithSandbox({ ok: false, status: 401, raw: '' }, 'x@y.com'), false);
  assert.equal(shouldRetryWithSandbox({ ok: false, status: 429, raw: '' }, 'x@y.com'), false);
});

check('نجاح من أول مرة ⇒ لا إعادة محاولة', () => {
  assert.equal(shouldRetryWithSandbox(ok(), 'x@y.com'), false);
});

console.log('\n— الإرسال الكامل —');

await checkAsync('نجاح مباشر: نداء واحد بالعنوان المضبوط', async () => {
  const { send, calls } = fakeSend([ok()]);
  const result = await deliverSupportTicketEmail({
    send,
    configuredFrom: 'GamePlanet <support@gameplanet.app>',
    ticketId: 'T1',
    log: silentLog,
  });
  assert.equal(result.ok, true);
  assert.equal(result.usedFallback, false);
  assert.deepEqual(calls, ['GamePlanet <support@gameplanet.app>']);
});

await checkAsync('نطاق غير موثّق ⇒ ينجح بالعنوان التجريبي', async () => {
  const { send, calls } = fakeSend([unverifiedDomain(), ok()]);
  const result = await deliverSupportTicketEmail({
    send,
    configuredFrom: 'GamePlanet <support@gameplanet.app>',
    ticketId: 'T2',
    log: silentLog,
  });
  assert.equal(result.ok, true);
  assert.equal(result.usedFallback, true);
  assert.deepEqual(calls, ['GamePlanet <support@gameplanet.app>', sandboxFromAddress]);
});

await checkAsync('فشل الاحتياط أيضاً ⇒ رمز صريح لا رمز عام', async () => {
  const { send } = fakeSend([unverifiedDomain(), testingRecipient()]);
  const result = await deliverSupportTicketEmail({
    send,
    configuredFrom: 'GamePlanet <support@gameplanet.app>',
    ticketId: 'T3',
    log: silentLog,
  });
  assert.equal(result.ok, false);
  assert.equal(result.code, 'resend_test_recipient_required');
  assert.equal(result.usedFallback, true);
});

await checkAsync('العنوان التجريبي المضبوط لا يُعاد مرتين', async () => {
  const { send, calls } = fakeSend([unverifiedDomain()]);
  const result = await deliverSupportTicketEmail({
    send,
    configuredFrom: sandboxFromAddress,
    ticketId: 'T4',
    log: silentLog,
  });
  assert.equal(result.ok, false);
  assert.equal(calls.length, 1, 'كان يجب ألا يُرسل إلا مرة واحدة');
});

await checkAsync('انقطاع الشبكة ⇒ email_delivery_failed بلا رمي', async () => {
  const { send } = fakeSend([new Error('network down')]);
  const result = await deliverSupportTicketEmail({
    send,
    configuredFrom: 'x@y.com',
    ticketId: 'T5',
    log: silentLog,
  });
  assert.equal(result.ok, false);
  assert.equal(result.code, 'email_delivery_failed');
});

await checkAsync('العطل يُسجَّل ولا يُبتلع', async () => {
  const errors = [];
  const { send } = fakeSend([unverifiedDomain(), testingRecipient()]);
  await deliverSupportTicketEmail({
    send,
    configuredFrom: 'GamePlanet <support@gameplanet.app>',
    ticketId: 'T6',
    log: { warn() {}, error: (...args) => errors.push(args.join(' ')) },
  });
  assert.ok(errors.length >= 1, 'لم يُسجَّل أي خطأ');
  assert.ok(
    errors.some((line) => line.includes('T6') && line.includes('resend_test_recipient_required')),
    'السجل لا يحمل رقم التذكرة ورمز العطل',
  );
});

await checkAsync('رقم التذكرة يظهر في سجل إعادة المحاولة', async () => {
  const warnings = [];
  const { send } = fakeSend([unverifiedDomain(), ok()]);
  await deliverSupportTicketEmail({
    send,
    configuredFrom: 'GamePlanet <support@gameplanet.app>',
    ticketId: 'T7',
    log: { warn: (...args) => warnings.push(args.join(' ')), error() {} },
  });
  assert.equal(warnings.length, 1);
  assert.ok(warnings[0].includes('T7'));
});

console.log(
  `\n${failures.length === 0 ? 'ALL PASS' : 'FAILED'} — ${passed} نجحت، ${failures.length} فشلت`,
);
if (failures.length > 0) {
  for (const { name, error } of failures) {
    console.log(`\n✗ ${name}\n${error.stack}`);
  }
  process.exitCode = 1;
}
