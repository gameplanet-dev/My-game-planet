import assert from 'node:assert/strict';
import { resolveDeviceOutcome } from '../src/moderation_outcome.js';

// ---------------------------------------------------------------------------
// عقد «هل طُبِّق الإجراء على الجهاز أم على الحساب وحده؟»
//
// يحرس الشكوى: «أريد لو حظرت شخصاً أن يُحظر جهازه لا حسابه فقط، حتى لو حذف
// التطبيق وحمّله من جديد».
//
// العطل الذي يحرسه هذا الملف: `handleModerateUser` كان يقرأ
// `users/{uid}.deviceFingerprint` ويكتب `bannedDevices/{fingerprint}` ثم
// **يُسقط الناتج** ويعيد `success` دائماً. فإن غابت البصمة عن الوثيقة (حساب لم
// يفتح التطبيق منذ إضافة الحقل) لم تُكتب `bannedDevices` إطلاقاً — ويقرأ
// المسؤول «تم حظر المستخدم بنجاح» وهو محظور **حسابيّاً فقط**، فينشئ اللاعب
// حساباً جديداً على الجهاز نفسه ويدخل. فالنجاح المُعلَن كان أوسع من الأثر.
//
// والمفتاح أن `false` **مقصودة** لا استثناء: على `ban` تعني «الجهاز لم يُحظر»،
// وعلى `unban` تعني «لم يُرفع الحظر عن الجهاز» — وفي الحالتين يجب أن يعرف
// المسؤول، لأن جهازاً ظلّ محظوراً بعد فك الحظر يمنع اللاعب من فتح التطبيق كلياً.
// ---------------------------------------------------------------------------

let failures = 0;
async function check(name, body) {
  try {
    await body();
    console.log(`  ✔ ${name}`);
  } catch (error) {
    failures += 1;
    console.log(`  ✘ ${name}\n      ${error.message}`);
  }
}

const FINGERPRINT = 'a'.repeat(64);

console.log('');
console.log('عقد أثر الإجراء الإشرافي على الجهاز');

await check('بصمة موجودة والكتابة نجحت ⇒ طُبِّق بلا سبب', () => {
  const outcome = resolveDeviceOutcome({
    userDocumentOk: true,
    fingerprint: FINGERPRINT,
    writeOk: true,
  });
  assert.equal(outcome.applied, true);
  assert.equal(outcome.reason, null, 'لا سبب عند النجاح — وإلا عرض العميل تحذيراً كاذباً');
});

await check('لا بصمة على الوثيقة ⇒ لم يُطبَّق والسبب no_fingerprint', () => {
  // و`writeOk: false` مقصودة: في الإنتاج لا تُحاوَل الكتابة بلا بصمة أصلاً، فإن
  // فُحص `writeOk` قبل البصمة لقيل `write_failed` — فيبحث المسؤول عن عطل في
  // Firestore لم يحدث. فهذه الحالة تُثبّت **الترتيب** أيضاً.
  const outcome = resolveDeviceOutcome({
    userDocumentOk: true,
    fingerprint: '',
    writeOk: false,
  });
  assert.equal(outcome.applied, false);
  assert.equal(outcome.reason, 'no_fingerprint');
});

await check('الوثيقة غير مقروءة ⇒ سبب مختلف عن غياب البصمة', () => {
  const outcome = resolveDeviceOutcome({
    userDocumentOk: false,
    fingerprint: '',
    writeOk: false,
  });
  assert.equal(outcome.applied, false);
  // الفصل مقصود: «لا أعرف بصمته» ليست «لا بصمة له»، والمسؤول قد يحتاج إعادة
  // المحاولة في الأولى بدل إبلاغه بأن اللاعب لم يفتح التطبيق.
  assert.equal(outcome.reason, 'user_document_unreadable');
});

await check('Firestore رفض الكتابة ⇒ write_failed لا نجاح صامت', () => {
  const outcome = resolveDeviceOutcome({
    userDocumentOk: true,
    fingerprint: FINGERPRINT,
    writeOk: false,
  });
  assert.equal(outcome.applied, false);
  assert.equal(outcome.reason, 'write_failed');
});

await check('بصمة غائبة ⇒ لا تطبيق مهما كانت writeOk (حارس ترتيب الفحوص)', () => {
  // **مدخل غير واقعي عمداً:** في مسار الإنتاج لا تُحاوَل الكتابة إن غابت البصمة
  // فيبقى `writeOk` false. أمّا هنا فندفع `true` لنثبّت أن غياب البصمة **وحده**
  // كافٍ لمنع ادّعاء التطبيق — فلا يمرّ نجاح من قيمة `writeOk` قديمة أو مُعاد
  // ترتيبها في تعديل مستقبلي.
  //
  // وهذا ليس تكراراً للحالة السابقة: تلك تُثبّت **الترتيب** (غياب البصمة يسبق
  // فشل الكتابة فيُقال `no_fingerprint` لا `write_failed`)، وهذه تُثبّت **المنع**
  // مهما كانت `writeOk`. والفرق ظهر فعلاً عند التكذيب: الحالة السابقة كانت نسخة
  // حرفية من حالة أخرى فلا تغطّي شيئاً جديداً.
  const outcome = resolveDeviceOutcome({
    userDocumentOk: true,
    fingerprint: '',
    writeOk: true,
  });
  assert.equal(outcome.applied, false, 'غياب البصمة يمنع التطبيق ولو بدت الكتابة ناجحة');
  assert.equal(outcome.reason, 'no_fingerprint');
});

await check('كل مسار غير ناجح يُبلّغ false ولا يعيد applied صامتاً', () => {
  const cases = [
    { userDocumentOk: false, fingerprint: '', writeOk: false },
    { userDocumentOk: true, fingerprint: '', writeOk: false },
    { userDocumentOk: true, fingerprint: FINGERPRINT, writeOk: false },
  ];
  for (const facts of cases) {
    const outcome = resolveDeviceOutcome(facts);
    assert.equal(outcome.applied, false);
    assert.ok(outcome.reason, 'كل عدم-تطبيق يجب أن يحمل سبباً صريحاً لا صمتاً');
  }
});

await check('القيم غير المنطقية لا تُنتج نجاحاً', () => {
  // حارس ضد تغيير مستقبلي يمرّر قيمة غائبة بدل منطقي.
  for (const writeOk of [undefined, null, 0, '']) {
    const outcome = resolveDeviceOutcome({
      userDocumentOk: true,
      fingerprint: FINGERPRINT,
      writeOk,
    });
    assert.equal(outcome.applied, false, `writeOk=${String(writeOk)} لا يجوز أن يُعدّ نجاحاً`);
  }
});

console.log('');
if (failures === 0) {
  console.log('✔ عقد أثر الجهاز: لا نجاح مُعلَن بلا أثر — كل الفحوص ناجحة');
} else {
  console.log(`✘ فشل ${failures} فحصاً في عقد أثر الجهاز`);
  process.exit(1);
}
