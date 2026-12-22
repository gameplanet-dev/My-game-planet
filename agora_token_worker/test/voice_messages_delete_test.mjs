// ═════════════════════════════════════════════════════════════════════════════
//  حذف المقطع الصوتي — من يملك حق الحذف؟
// ═════════════════════════════════════════════════════════════════════════════
//
// **لماذا هذا الملف:** أُضيف مسار `DELETE /v1/voice-messages/:id` ليتمكّن
// المرسل من سحب مقطع رسالة فشلت معاملتها (وإلا بقي سبعة أيام يُقرأ بلا
// مصادقة). والمسار يفتح باباً لم يكن: من يستطيع أن يحذف مقطع غيره؟
//
// **والجواب يجب أن يُقاس لا يُقرأ:** اختبار يبحث عن نصّ
// `stored.senderId !== requesterId` في الملف يمرّ حتى لو صار الشرط
// `if (false && ...)`. فهنا يُنادى الكائن نفسه بحالة مزيّفة، ويُنظر في
// رمز الاستجابة وفي بقاء المقطع.
//
// **والنداء الداخلي استثناء مقصود:** حذف الحساب وتنظيف المحادثات ينادون
// الكائن بلا ترويسة هوية. والكائن لا يُوجَّه إليه من الخارج إلا عبر Worker،
// والـWorker لا يمرّر ترويسة فارغة — فغيابها يعني «نداء داخلي».

import { strict as assert } from 'node:assert';
import { VoiceMessagesObject } from '../src/voice_messages.js';

let failures = 0;
async function check(name, body) {
  try {
    await body();
    console.log(`  ✔ ${name}`);
  } catch (error) {
    failures += 1;
    console.log(`  ✘ ${name}\n      ${error.message.split('\n')[0]}`);
  }
}

/// حالة كائن مزيّفة: مخزن `Map` وأقلّ ما تحتاجه الدالة من الواجهة.
function fakeState(entries = {}) {
  const store = new Map(Object.entries(entries));
  return {
    store,
    storage: {
      get: async (key) => store.get(key),
      put: async (key, value) => {
        store.set(key, value);
      },
      delete: async (key) => store.delete(key),
      list: async () => new Map(store),
      getAlarm: async () => null,
      setAlarm: async () => {},
    },
  };
}

const SENDER = 'user-sender';
const STRANGER = 'user-stranger';

function seededState() {
  return fakeState({
    'voice_m1': { senderId: SENDER, recipientId: 'user-other', audioBase64: 'AA==' },
  });
}

function deleteRequest(id, requesterId) {
  const headers = requesterId ? { 'X-Requester-Id': requesterId } : {};
  return new Request(`https://voice-messages.internal/voice-messages/${id}`, {
    method: 'DELETE',
    headers,
  });
}

console.log('');
console.log('حذف المقطع الصوتي (كائن مزيّف)');

await check('المرسل يحذف مقطعه', async () => {
  const state = seededState();
  const object = new VoiceMessagesObject(state, {});
  const response = await object.fetch(deleteRequest('m1', SENDER));
  assert.equal(response.status, 200, 'رُفض حذف المرسل لمقطعه');
  const body = await response.json();
  assert.equal(body.ok, true);
  assert.equal(state.store.has('voice_m1'), false, 'المقطع لم يُحذف فعلاً');
});

await check('غريب لا يحذف مقطع غيره', async () => {
  const state = seededState();
  const object = new VoiceMessagesObject(state, {});
  const response = await object.fetch(deleteRequest('m1', STRANGER));
  assert.equal(response.status, 403, 'أي حساب مسجّل يستطيع محو صوت غيره');
  assert.equal(state.store.has('voice_m1'), true, 'المقطع حُذف رغم الرفض');
});

await check('النداء الداخلي (حذف الحساب) لا يُمنع', async () => {
  const state = seededState();
  const object = new VoiceMessagesObject(state, {});
  const response = await object.fetch(deleteRequest('m1', null));
  assert.equal(response.status, 200, 'تعطّل حذف الحساب عند تنظيف المقاطع');
  assert.equal(state.store.has('voice_m1'), false);
});

await check('اللاحقة في العنوان لا تُغيّر المفتاح', async () => {
  const state = seededState();
  const object = new VoiceMessagesObject(state, {});
  const response = await object.fetch(deleteRequest('m1.m4a', SENDER));
  assert.equal(response.status, 200);
  assert.equal(
    state.store.has('voice_m1'),
    false,
    'الحذف بعنوان يحمل `.m4a` لا يجد المقطع فيبقى سبعة أيام',
  );
});

await check('مقطع غير موجود لا يُسقط الدالّة', async () => {
  const state = fakeState();
  const object = new VoiceMessagesObject(state, {});
  const response = await object.fetch(deleteRequest('missing', SENDER));
  assert.equal(response.status, 200, 'حذف ما لا وجود له يجب أن ينجح بلا أثر');
});

await check('مقطع قديم بلا مرسل مسجَّل يُحذف بلا عرقلة', async () => {
  // المقاطع المرفوعة قبل إضافة `senderId` لا تحمل صاحباً. ولا مهلة لها إلا
  // `TTL_MS` (سبعة أيام) — فالأولى ألّا تُعطّل التنظيف.
  const state = fakeState({ 'voice_old': { audioBase64: 'AA==' } });
  const object = new VoiceMessagesObject(state, {});
  const response = await object.fetch(deleteRequest('old', STRANGER));
  assert.equal(response.status, 200);
  assert.equal(state.store.has('voice_old'), false);
});

console.log('');
if (failures === 0) {
  console.log('✔ حذف المقطع الصوتي: للمرسل وحده، والنداء الداخلي لا يُمنع');
} else {
  console.log(`✘ فشل ${failures} فحصاً في حذف المقطع الصوتي`);
  process.exit(1);
}
