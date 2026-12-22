import assert from 'node:assert/strict';
import test from 'node:test';

import { roomSummaryFromFields } from '../src/user_directory.js';

/// ملخّص الغرفة كما يُرسل لأي مستخدم متصل.
///
/// **الشكوى:** «يظهر لي أحمد متصل في غرفة خاصة ولا يذكر لي أي غرفة… ولو كانت
/// خاصة يقول هذا مع غرفة خاصة مثلاً بالاستئذان أو كلمة مرور».
///
/// **والسياسة المُختبَرة هنا:** النوع وطريقة الدخول **يُرسلان** (بمستوى النوع
/// لا الهوية)، واسم الغرفة **لا يُرسل**. والاختبار على الدالة النقية لا عبر
/// Firestore مزيّف، لأن السياسة نفسها هي موضع الفحص.
const rps = {
  privacy: { stringValue: 'private' },
  type: { stringValue: 'rockPaperScissors' },
};

test('الغرفة الخاصة تُرسل نوعها وطريقة دخولها', () => {
  const knock = roomSummaryFromFields({
    ...rps,
    accessMode: { stringValue: 'knock' },
  });
  assert.equal(knock.visibility, 'private');
  assert.equal(knock.type, 'rockPaperScissors');
  assert.equal(knock.accessMode, 'knock');

  const password = roomSummaryFromFields({
    ...rps,
    accessMode: { stringValue: 'password' },
  });
  assert.equal(password.accessMode, 'password');
});

test('اسم الغرفة لا يُسرَّب ولو وُجد في الحقول', () => {
  // `name` موجود في وثيقة الغرفة فعلاً، ويجب ألّا يظهر في الملخّص إطلاقاً.
  const summary = roomSummaryFromFields({
    ...rps,
    accessMode: { stringValue: 'knock' },
    name: { stringValue: 'غرفة سرّية' },
  });
  assert.ok(!('name' in summary), 'الملخّص يجب ألّا يحمل اسم الغرفة');
  assert.deepEqual(Object.keys(summary).sort(), ['accessMode', 'type', 'visibility']);
});

test('غياب accessMode يُقرأ «استئذاناً» لا «غير معروف»', () => {
  // وثائق ما قبل إضافة accessMode: الافتراضي في النموذج `knock`.
  const summary = roomSummaryFromFields(rps);
  assert.equal(summary.accessMode, 'knock');
});

test('الغرفة العامة تُرسل نوعها بلا طريقة دخول', () => {
  const summary = roomSummaryFromFields({
    privacy: { stringValue: 'public' },
    type: { stringValue: 'goalball' },
  });
  assert.equal(summary.visibility, 'public');
  assert.equal(summary.type, 'goalball');
  assert.ok(!('accessMode' in summary), 'العامة لا يُسأل عن دخولها');
});

test('الغرفة بلا نوع معروف لا تُسمّى باسم خاطئ', () => {
  // غياب النوع يُقرأ `voiceTable` (الافتراضي في النموذج) لا `undefined`.
  const summary = roomSummaryFromFields({ privacy: { stringValue: 'public' } });
  assert.equal(summary.type, 'voiceTable');
});

test('غياب privacy يُعامل غرفة خاصة — لا يُكشف ما لا يُعرف', () => {
  // **الافتراضي الآمن:** غرفة بلا حقل خصوصية صريح لا تُعلَن عامة.
  const summary = roomSummaryFromFields({ type: { stringValue: 'goalball' } });
  assert.equal(summary.visibility, 'private');
});
