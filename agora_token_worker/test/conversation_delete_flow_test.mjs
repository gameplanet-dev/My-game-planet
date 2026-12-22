import assert from 'node:assert/strict';
import { generateKeyPairSync } from 'node:crypto';
import { moderateSocialConnection } from '../src/social_moderation.js';

// ---------------------------------------------------------------------------
// عقد حذف المحادثة من طرفه إلى طرفه — ضد Firestore مزيّف في الذاكرة.
//
// **لماذا لا يكفي اختبار `planConversationCleanup` وحده؟** لأن القرار الصحيح
// لا يعني أن الـWorker ينادي عليه في الترتيب الصحيح. وهذا المشروع يعرف هذا
// العطل بالاسم: ميزة نصف موصولة تبدو مكتملة — كل طبقة تعمل، والناقص حلقة
// الربط، ولا شيء يشكو. فالدالّة الخالصة تُختبر هناك، والربط يُختبر هنا.
//
// **كيف يصل الاختبار إلى الشبكة؟** `firestore_admin.js` يقرأ العنوانين من
// `env.FIREBASE_OAUTH_BASE_URL` و`FIREBASE_FIRESTORE_BASE_URL` (لاختبار تكامل
// حقيقي على runtime الإنتاج)، ونستبدل `globalThis.fetch` بمزوّد مزيّف. ولاحظ
// أن `commitFirestoreWrites` **يتجاهل** التجاوز ويكتب إلى العنوان الإنتاجي
// حرفياً — فالمزوّد يطابق المسار لا المضيف، وإلا سقط كل commit إلى الشبكة.
//
// مفتاح الخدمة حقيقي الشكل (RSA يُولَّد في الذاكرة) لأن التوقيع يمرّ بـ
// `crypto.subtle` فعلاً؛ والمزوّد لا يتحقق من التوقيع بل يعيد رمزاً.
// ---------------------------------------------------------------------------

const PROJECT = 'test-project';
const ME = 'user-aaa';
const PEER = 'user-bbb';
const CONVERSATION = [ME, PEER].sort().join('__');
const CONVERSATION_PATH = `conversations/${CONVERSATION}`;
const DOC_PREFIX = `projects/${PROJECT}/databases/(default)/documents/`;

// ── Firestore مزيّف ────────────────────────────────────────────────────────
const store = new Map();
const operations = [];
let failCommits = false;
let onBeforeCommit = null;
let clock = 0;

const stringValue = (value) => ({ stringValue: value });
const booleanValue = (value) => ({ booleanValue: value });
const arrayValue = (values) => ({ arrayValue: { values } });

function documentName(path) {
  return `${DOC_PREFIX}${path}`;
}

function putDocument(path, fields) {
  store.set(path, { fields, updateTime: `t${store.size + 1}` });
}

function conversationFields({ closed } = {}) {
  return {
    participants: arrayValue([stringValue(ME), stringValue(PEER)]),
    ...(closed === undefined ? {} : { closed: booleanValue(closed) }),
  };
}

function putMessage(id, { voice = false, body = 'مرحبا', senderId = ME } = {}) {
  clock += 1;
  putDocument(`${CONVERSATION_PATH}/messages/${id}`, {
    body: stringValue(body),
    senderId: stringValue(senderId),
    sentAt: { timestampValue: new Date(Date.UTC(2026, 8, 16, 12, 0, clock)).toISOString() },
    ...(voice ? { type: stringValue('voice'), audioUrl: stringValue('https://x/v.mp3') } : {}),
  });
}

/// يفكّ `lastMessage`/`recentMessages` من الوثيقة كما يقرؤهما العميل.
function conversationPreview() {
  const fields = store.get(CONVERSATION_PATH)?.fields;
  if (!fields) return null;
  const values = fields.recentMessages?.arrayValue?.values ?? [];
  return {
    lastMessage: fields.lastMessage?.stringValue ?? null,
    entries: values.map((value) => ({
      body: value.mapValue.fields.body?.stringValue ?? null,
      senderId: value.mapValue.fields.senderId?.stringValue ?? null,
      sentAt: value.mapValue.fields.sentAt?.timestampValue ?? null,
    })),
  };
}

function closedWrites() {
  return operations.filter((entry) => (entry.fields ?? []).includes('closed'));
}

function messageIds() {
  const ids = [];
  for (const path of store.keys()) {
    if (path.startsWith(`${CONVERSATION_PATH}/messages/`)) {
      ids.push(path.slice(`${CONVERSATION_PATH}/messages/`.length));
    }
  }
  return ids.sort();
}

function hasConversation() {
  return store.has(CONVERSATION_PATH);
}

function conversationClosed() {
  const fields = store.get(CONVERSATION_PATH)?.fields;
  if (!fields) return null;
  if (!Object.hasOwn(fields, 'closed')) return null;
  return fields.closed.booleanValue === true;
}

function response(status, body) {
  return {
    ok: status >= 200 && status < 300,
    status,
    json: async () => body,
    text: async () => JSON.stringify(body ?? ''),
  };
}

const realFetch = globalThis.fetch;

globalThis.fetch = async (url, options = {}) => {
  const { pathname } = new URL(url);
  if (pathname.endsWith('/token')) {
    return response(200, { access_token: 'fake-token', expires_in: 3600 });
  }

  if (pathname.endsWith(':commit')) {
    if (failCommits) return response(500, { error: 'internal' });
    const writes = JSON.parse(options.body).writes;
    if (onBeforeCommit) {
      // الخطّاف يُستهلك **عند مطابقته وحده**: لو استُهلك عند أول commit لأخذه
      // commit حذف الرسائل (وهو الأول في المسار المفلتر) ولم يصل القفل قطّ —
      // فيبدو الفحص ناجحاً وهو لم يُنفَّذ.
      onBeforeCommit(writes);
    }
    for (const write of writes) {
      if (write.delete) {
        const path = write.delete.slice(DOC_PREFIX.length);
        store.delete(path);
        operations.push({ op: 'delete', path });
        continue;
      }
      const path = write.update.name.slice(DOC_PREFIX.length);
      const existing = store.get(path) ?? { fields: {}, updateTime: '' };
      store.set(path, {
        fields: { ...existing.fields, ...write.update.fields },
        updateTime: `t${store.size + 1}`,
      });
      operations.push({
        op: 'update',
        path,
        fields: Object.keys(write.update.fields),
      });
    }
    return response(200, {});
  }

  const documentPath = decodeURIComponent(pathname.split('/documents/')[1] ?? '');
  if (documentPath.endsWith('/messages')) {
    const documents = [];
    for (const [path, entry] of store.entries()) {
      if (!path.startsWith(`${documentPath}/`)) continue;
      if (path.slice(`${documentPath}/`.length).includes('/')) continue;
      documents.push({ name: documentName(path), fields: entry.fields });
    }
    return response(200, documents.length === 0 ? {} : { documents });
  }
  const entry = store.get(documentPath);
  if (!entry) return response(404, { error: 'not found' });
  return response(200, {
    name: documentName(documentPath),
    fields: entry.fields,
    updateTime: entry.updateTime,
  });
};

function reset({ messages = [], closed } = {}) {
  store.clear();
  operations.length = 0;
  voiceDeletes.length = 0;
  failCommits = false;
  onBeforeCommit = null;
  clock = 0;
  putDocument(CONVERSATION_PATH, conversationFields({ closed }));
  for (const [id, options] of messages) putMessage(id, options);
}

const { privateKey } = generateKeyPairSync('rsa', { modulusLength: 2048 });
const env = {
  FIREBASE_PROJECT_ID: PROJECT,
  FIREBASE_OAUTH_BASE_URL: 'https://oauth.invalid',
  FIREBASE_FIRESTORE_BASE_URL: 'https://firestore.invalid',
  FIREBASE_ADMIN_SERVICE_ACCOUNT_JSON: JSON.stringify({
    client_email: 'worker@test.iam.gserviceaccount.com',
    private_key: privateKey.export({ type: 'pkcs8', format: 'pem' }),
  }),
};

// ── مخزن المقاطع الصوتية المزيّف ──────────────────────────────────────────
//
// **لماذا نُزيّفه هنا:** العطل المُصلَح هو أن حذف المحادثة كان يحذف وثائق
// الرسائل ويترك الملفات في `VOICE_MESSAGES` سبعة أيام — و`GET
// /v1/voice-messages/:id` بلا مصادقة، فمن حفظ الرابط يسمع محادثة حُذفت.
// ولا يظهر هذا العطل في Firestore إطلاقاً: الوثائق تختفي والقوائم تخلو،
// **والملف وحده يبقى**. فبلا هذا المزيّف لا يستطيع أي فحص أن يراه.
const voiceDeletes = [];
env.VOICE_MESSAGES = {
  idFromName: (name) => name,
  get: () => ({
    fetch: async (request) => {
      const parts = new URL(request.url).pathname.split('/').filter(Boolean);
      voiceDeletes.push({ method: request.method, id: parts[parts.length - 1] });
      return response(200, { ok: true });
    },
  }),
};

async function call(action, { uid = ME, otherUserId = PEER, messageIds } = {}) {
  return moderateSocialConnection(
    {
      json: async () => ({
        action,
        otherUserId,
        ...(messageIds === undefined ? {} : { messageIds }),
      }),
    },
    env,
    { uid },
  );
}

// ── إطار الفحص ─────────────────────────────────────────────────────────────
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

console.log('');
console.log('عقد حذف المحادثة عبر الـWorker (Firestore مزيّف)');

await check('حذف الكتابية وحدها وقد أفرغت المحادثة ⇒ الوثيقة تُحذف', async () => {
  // **عطل المستخدم المُبلَّغ عنه بالحرف.** محادثة كلها كتابية، حُذفت كلها:
  // الوثيقة يجب أن تختفي، وإلا بقي «وليد» في القائمة أبداً.
  reset({ messages: [['m1', {}], ['m2', {}], ['m3', {}]] });
  const result = await call('deleteTextMessages');
  assert.equal(result.status, 204, 'الحذف يجب أن ينجح');
  assert.deepEqual(messageIds(), [], 'لم تُحذف الرسائل كلها');
  assert.equal(hasConversation(), false, 'وثيقة المحادثة باقية ⇒ الطرف يبقى في القائمة');
});

await check('حذف الكتابية والصوتية باقية ⇒ الوثيقة تبقى ومعاينتها تُصحَّح', async () => {
  // العطل المقابل: حذف الوثيقة هنا يُيتّم الصوتية (قاعدة القراءة تشترط الوثيقة).
  //
  // **والمعاينة جزء من العقد لا زيادة:** حذف الرسائل لا يُحدّث
  // `lastMessage`/`recentMessages` (يكتبهما `sendDirectMessage` وحده)، فبدون
  // تصحيحهما تبقى القائمة تعرض رسائل محذوفة كآخر ما قيل — والحذف نجح.
  reset({
    messages: [
      ['m1', { body: 'كتابية قديمة' }],
      ['m2', { voice: true, body: 'صوتية' }],
      ['m3', { body: 'كتابية أحدث' }],
    ],
  });
  const result = await call('deleteTextMessages');
  assert.equal(result.status, 204);
  assert.deepEqual(messageIds(), ['m2'], 'الصوتية يجب أن تبقى');
  assert.equal(hasConversation(), true, 'حُذفت وثيقة فيها رسالة ⇒ رسالة يتيمة');
  assert.equal(conversationClosed(), null, 'لا قفل على محادثة لم تُحذف');
  const preview = conversationPreview();
  assert.equal(preview.lastMessage, 'صوتية', 'المعاينة تعرض رسالة محذوفة');
  assert.deepEqual(
    preview.entries.map((entry) => entry.body),
    ['صوتية'],
    'المعاينة تحمل رسالة محذوفة أو أسقطت الباقية',
  );
  assert.equal(preview.entries[0].senderId, ME);
  assert.ok(preview.entries[0].sentAt, 'الوقت يُكتب طابعاً زمنياً لا نصّاً');
  // ولا يُلمس `closed` إطلاقاً: القفل وإعادة الفتح نافذة يُرفض فيها إرسال
  // الطرفين على محادثة لن تُحذف أصلاً.
  assert.deepEqual(closedWrites(), [], 'قفل عابر على محادثة لن تُحذف');
});

await check('المعاينة تُبقي أحدث اثنتين من الباقي، من الأحدث', async () => {
  reset({
    messages: [
      ['m1', { voice: true, body: 'صوتية أقدم' }],
      ['m2', { body: 'كتابية' }],
      ['m3', { voice: true, body: 'صوتية أحدث' }],
      ['m4', { voice: true, body: 'صوتية الأحدث' }],
    ],
  });
  const result = await call('deleteTextMessages');
  assert.equal(result.status, 204);
  const preview = conversationPreview();
  assert.deepEqual(
    preview.entries.map((entry) => entry.body),
    ['صوتية الأحدث', 'صوتية أحدث'],
    'الترتيب أو الحدّ (اثنان) غير مطابق',
  );
  assert.equal(preview.lastMessage, 'صوتية الأحدث');
});

await check('حذف النوعين تباعاً ⇒ الطرف يختفي عند حذف النوع الأخير', async () => {
  reset({ messages: [['m1', {}], ['m2', { voice: true }]] });
  assert.equal((await call('deleteTextMessages')).status, 204);
  assert.equal(hasConversation(), true, 'لا يزال هناك صوتية');
  assert.equal((await call('deleteVoiceMessages')).status, 204);
  assert.deepEqual(messageIds(), []);
  assert.equal(hasConversation(), false, 'بعد حذف النوع الأخير يجب أن تختفي المحادثة');
});

await check('deleteConversation الكامل ⇒ الرسائل والوثيقة، والقفل قبل الحذف', async () => {
  reset({ messages: [['m1', {}], ['m2', { voice: true }]] });
  const result = await call('deleteConversation');
  assert.equal(result.status, 204);
  assert.deepEqual(messageIds(), []);
  assert.equal(hasConversation(), false);
  // الترتيب مقصود لا صدفة: القفل أولاً يمنع دخول رسالة بين الحذف وحذف الوثيقة.
  assert.deepEqual(
    operations.map((entry) => `${entry.op}:${entry.path === CONVERSATION_PATH ? 'الوثيقة' : 'رسالة'}`),
    ['update:الوثيقة', 'delete:رسالة', 'delete:رسالة', 'delete:الوثيقة'],
    'ترتيب العمليات ليس: قفل ← حذف الرسائل ← حذف الوثيقة',
  );
  assert.deepEqual(operations[0].fields, ['closed'], 'أول عملية يجب أن تكون كتابة `closed` وحدها');
});

// يحقن الخطّاف رسالة عند أول دفعة تطابق `when`، ويُستهلك عندها وحده.
//
// ولماذا `when: 'conversation'` يشمل الحذف لا القفل وحده؟ لو حقنّا عند القفل
// حصراً لكان الفحص **متوقّفاً على الشيء الذي يفحصه**: لو نُزع القفل من التنفيذ
// لما وقع الحقن أصلاً ومرّ الفحص كاذباً. بشمول الحذف يقع الحقن في كل الحالات —
// عند القفل في التنفيذ السليم، وقبل حذف الوثيقة لو نُزع القفل.
function armLateMessage(when) {
  onBeforeCommit = (writes) => {
    const isMessageDelete = writes.some(
      (write) => typeof write.delete === 'string' && write.delete.includes('/messages/'),
    );
    const isConversationWrite = writes.some((write) =>
      (write.update?.name || write.delete || '').endsWith(CONVERSATION_PATH));
    if (!(when === 'messages' ? isMessageDelete : isConversationWrite)) return;
    onBeforeCommit = null;
    putMessage('late', { voice: true, body: 'وصلت متأخرة' });
  };
}

await check('رسالة تصل أثناء حذف الرسائل ⇒ لا حذف للوثيقة ولا قفل', async () => {
  // العدّ **بعد** الحذف لا قبله هو ما يكشفها: لو فُحص الباقي قبل الحذف لمرّت
  // هذه الرسالة ثم حُذفت الوثيقة فصارت يتيمة بلا أثر.
  reset({ messages: [['m1', {}]] });
  armLateMessage('messages');
  const result = await call('deleteTextMessages');
  assert.equal(result.status, 204);
  assert.deepEqual(messageIds(), ['late'], 'الرسالة الواصلة أثناء الحذف ضاعت');
  assert.equal(hasConversation(), true, 'حُذفت الوثيقة وفيها رسالة ⇒ يتيمة');
  assert.equal(conversationClosed(), null, 'قفل على محادثة لن تُحذف ⇒ نافذة رفض إرسال بلا داعٍ');
});

await check('رسالة تسبق القفل ⇒ لا حذف للوثيقة وتُفتح المحادثة', async () => {
  // القفل يمنع الرسائل التالية، لكن رسالة سبقته لا يُصلحها القفل — يكشفها
  // العدّ الثاني وحده. ولو حُذفت الوثيقة هنا لضاعت بلا أثر: قاعدة قراءة
  // الرسائل تشترط وجود الوثيقة (`firestore.rules:604`).
  reset({ messages: [['m1', {}]] });
  armLateMessage('conversation');
  const result = await call('deleteTextMessages');
  assert.equal(result.status, 204);
  assert.deepEqual(messageIds(), ['late'], 'الرسالة التي سبقت القفل يجب أن تبقى');
  assert.equal(hasConversation(), true, 'حُذفت الوثيقة وفيها رسالة ⇒ يتيمة');
  assert.equal(conversationClosed(), false, 'تركت المحادثة مقفلة ⇒ الطرفان لا يقرآن ولا يكتبان أبداً');
});

await check('محادثة مقفلة لم تُحذف ⇒ لا تبقى مقفلة صامتة', async () => {
  reset({ messages: [['m1', {}], ['m2', { voice: true }]] });
  assert.equal((await call('deleteTextMessages')).status, 204);
  assert.equal(conversationClosed(), null, 'إغلاق بلا حذف يُجمّد المحادثة');
});

await check('وثيقة لا تضمّ المُنادي في قائمة المشاركين ⇒ 403 ولا حذف', async () => {
  // المعرّف يُشتق من (المُنادي، الطرف الآخر)، فغريب لا يستطيع أن يسمّي محادثة
  // غيره. لكن وثيقة المحادثة قد تحمل قائمة مشاركين لا تضمّه — فبدون الفحص
  // يحذف أي مستخدم محادثة غيره إن عرف معرّفها (وهو معرّف مشتق وقابل للتخمين:
  // معرّفا المستخدمين مرتّبين ومفصولين بـ`__`).
  reset({ messages: [['m1', {}]] });
  putDocument(CONVERSATION_PATH, {
    participants: arrayValue([stringValue(PEER), stringValue('user-zzz')]),
  });
  const result = await call('deleteTextMessages');
  assert.equal(result.status, 403, 'لا يجوز أن يحذف من ليس طرفاً في الوثيقة');
  assert.deepEqual(messageIds(), ['m1']);
  assert.equal(hasConversation(), true);
});

await check('فشل commit ⇒ 502 ولا نجاح مُعلَن', async () => {
  reset({ messages: [['m1', {}]] });
  failCommits = true;
  const result = await call('deleteConversation');
  assert.equal(result.status, 502, 'نجاح مُعلَن بلا أثر');
  assert.equal(hasConversation(), true);
  assert.deepEqual(messageIds(), ['m1']);
});

await check('محادثة غير موجودة ⇒ 204 بلا أثر (الحذف مُكرَّر الآمن)', async () => {
  reset({ messages: [] });
  store.delete(CONVERSATION_PATH);
  const result = await call('deleteConversation');
  assert.equal(result.status, 204, 'إعادة المحاولة على محادثة محذوفة ليست عطلاً');
  assert.equal(hasConversation(), false);
});

// ── المقاطع الصوتية نفسها ──────────────────────────────────────────────────
//
// **هذه هي الفحوص التي كانت مستحيلة قبل المزيّف:** حذف المحادثة كان ينجح
// تماماً — 204، والرسائل تختفي، والقائمة تخلو — ويبقى المقطع الصوتي في
// `VOICE_MESSAGES` سبعة أيام. لا سجل ولا خطأ ولا أثر في Firestore.

await check('حذف المحادثة كاملاً ⇒ مقاطع كل رسائلها الصوتية تُحذف', async () => {
  reset({
    messages: [['v1', { voice: true }], ['t1', {}], ['v2', { voice: true }]],
  });
  const result = await call('deleteConversation');
  assert.equal(result.status, 204);
  assert.deepEqual(
    voiceDeletes.map((entry) => entry.id).sort(),
    ['v1', 'v2'],
    'مقطع صوتي بقي في المخزن ⇒ محادثة محذوفة ما زالت قابلة للسماع برابطها',
  );
  assert.ok(
    voiceDeletes.every((entry) => entry.method === 'DELETE'),
    'الإجراء يجب أن يكون DELETE لا قراءةً ولا كتابة',
  );
});

await check('حذف الصوتيات وحدها ⇒ مقاطعها تُحذف والكتابية لا تُمسّ', async () => {
  reset({ messages: [['v1', { voice: true }], ['t1', {}], ['v2', { voice: true }]] });
  assert.equal((await call('deleteVoiceMessages')).status, 204);
  assert.deepEqual(voiceDeletes.map((entry) => entry.id).sort(), ['v1', 'v2']);
});

await check('حذف الكتابية وحدها ⇒ لا يُمَس أي مقطع صوتي', async () => {
  // **وهذا الفحص يقيس الاتجاه المقابل:** لو حُذفت المقاطع عند أي حذف لَضاع
  // صوتُ رسائل ما زالت معروضة في المحادثة — عطلٌ في الاتجاه المعاكس.
  reset({ messages: [['v1', { voice: true }], ['t1', {}]] });
  assert.equal((await call('deleteTextMessages')).status, 204);
  assert.deepEqual(voiceDeletes, [], 'حُذف مقطع لرسالة ما زالت موجودة');
});

await check('فشل حذف الوثائق ⇒ لا يُحذف أي مقطع', async () => {
  // **الترتيب مقصود:** المقطع يُحذف بعد نجاح حذف وثيقته. لو عُكس لبقيت
  // رسالة صوتية معطوبة في المحادثة — عطل ظاهر بدل ملف لا يعرفه أحد.
  reset({ messages: [['v1', { voice: true }]] });
  failCommits = true;
  const result = await call('deleteConversation');
  assert.equal(result.status, 502);
  assert.deepEqual(voiceDeletes, [], 'أُتلف مقطع قبل نجاح حذف وثيقته');
});

await check('رسالة بلا حقل النوع لكن لها audioUrl ⇒ تُحسب صوتية', async () => {
  // رسائل كُتبت قبل إضافة `type` تحمل `audioUrl` وحده. والاعتماد على النوع
  // وحده يترك مقاطعها في المخزن أبداً.
  reset({ messages: [] });
  putDocument(`${CONVERSATION_PATH}/messages/legacy`, {
    body: stringValue('صوتية قديمة'),
    senderId: stringValue(ME),
    audioUrl: stringValue('https://x/v.m4a'),
    sentAt: { timestampValue: '2026-09-01T10:00:00.000Z' },
  });
  assert.equal((await call('deleteConversation')).status, 204);
  assert.deepEqual(voiceDeletes.map((entry) => entry.id), ['legacy']);
});

await check('deleteMessagesForBoth: يحذف رسائل المرسل ومقاطعها ويُبقي الباقي ويُحدّث المعاينة', async () => {
  reset({
    messages: [
      ['v1', { voice: true, body: 'صوتية 1', senderId: ME }],
      ['t1', { body: 'نص باقٍ', senderId: PEER }],
      ['v2', { voice: true, body: 'صوتية 2', senderId: ME }],
    ],
  });
  const result = await call('deleteMessagesForBoth', { messageIds: ['v1', 'v2'] });
  assert.equal(result.status, 204);
  assert.deepEqual(messageIds(), ['t1']);
  assert.deepEqual(voiceDeletes.map((e) => e.id).sort(), ['v1', 'v2']);
  assert.equal(hasConversation(), true);
  assert.equal(conversationPreview().lastMessage, 'نص باقٍ');
});

await check('deleteMessagesForBoth: يرفض 403 إن شمل رسالة الطرف الآخر دون أي حذف', async () => {
  reset({
    messages: [
      ['m1', { voice: true, body: 'رسالتي', senderId: ME }],
      ['m2', { voice: true, body: 'رسالته', senderId: PEER }],
    ],
  });
  const result = await call('deleteMessagesForBoth', { messageIds: ['m1', 'm2'] });
  assert.equal(result.status, 403);
  assert.equal(result.body?.error, 'message_not_owned');
  assert.deepEqual(messageIds(), ['m1', 'm2']);
  assert.deepEqual(voiceDeletes, []);
});

await check('deleteMessagesForMe: يخفي لطرف واحد فقط ويحفظ للطرف الآخر حتى يحذفها الاثنان', async () => {
  reset({
    messages: [
      ['v1', { voice: true, body: 'صوتية قديمة', senderId: PEER }],
      ['v2', { voice: true, body: 'صوتية أحدث', senderId: PEER }],
    ],
  });
  // الطرف ME يحذف v2 من عنده فقط
  const first = await call('deleteMessagesForMe', { uid: ME, otherUserId: PEER, messageIds: ['v2'] });
  assert.equal(first.status, 204);
  assert.deepEqual(messageIds(), ['v1', 'v2'], 'الوثيقة تبقى للطرف الآخر');
  assert.deepEqual(voiceDeletes, [], 'المقطع لا يُحذف والطرف الآخر ما زال يراه');
  const v2Fields = store.get(`${CONVERSATION_PATH}/messages/v2`)?.fields;
  assert.equal(v2Fields?.deletedFor?.mapValue?.fields?.[ME]?.booleanValue, true);
  const convFields = store.get(CONVERSATION_PATH)?.fields;
  const meOverride = convFields?.previewOverridesFor?.mapValue?.fields?.[ME]?.mapValue?.fields;
  assert.equal(meOverride?.lastMessage?.stringValue, 'صوتية قديمة');
  assert.equal(meOverride?.hiddenAll?.booleanValue, false);

  // الطرف PEER يحذف v2 من عنده أيضاً ⇒ الآن تُحذف الوثيقة ومقطعها الصوتي نهائياً
  const second = await call('deleteMessagesForMe', { uid: PEER, otherUserId: ME, messageIds: ['v2'] });
  assert.equal(second.status, 204);
  assert.deepEqual(messageIds(), ['v1']);
  assert.deepEqual(voiceDeletes.map((e) => e.id), ['v2']);
});

await check('deleteMessagesForMe لكل الرسائل: hiddenAll لطرف وحذف الوثيقة عندما يفرغها الطرفان', async () => {
  reset({
    messages: [['m1', { voice: true, body: 'وحيدة', senderId: PEER }]],
  });
  assert.equal((await call('deleteMessagesForMe', { uid: ME, otherUserId: PEER, messageIds: ['m1'] })).status, 204);
  assert.equal(hasConversation(), true);
  const meOverride = store.get(CONVERSATION_PATH)?.fields?.previewOverridesFor?.mapValue?.fields?.[ME]?.mapValue?.fields;
  assert.equal(meOverride?.hiddenAll?.booleanValue, true);

  assert.equal((await call('deleteMessagesForMe', { uid: PEER, otherUserId: ME, messageIds: ['m1'] })).status, 204);
  assert.equal(hasConversation(), false, 'الطرفان حذفا كل الرسائل ⇒ وثيقة المحادثة تُحذف');
  assert.deepEqual(voiceDeletes.map((e) => e.id), ['m1']);
});

globalThis.fetch = realFetch;

console.log('');
if (failures === 0) {
  console.log('✔ عقد حذف المحادثة: الطرف يختفي عند فراغها، والرسالة لا تُيتَّم بحذف وثيقتها');
} else {
  console.log(`✘ فشل ${failures} فحصاً في عقد حذف المحادثة`);
  process.exit(1);
}
