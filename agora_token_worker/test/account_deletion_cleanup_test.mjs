// ═════════════════════════════════════════════════════════════════════════════
//  تنظيف حذف الحساب — ما كان يبقى بعد أن يُقال «حُذف»
// ═════════════════════════════════════════════════════════════════════════════
//
// **لماذا هذا الملف؟** `/v1/account/delete` هو المسار الوحيد في المشروع الذي
// لا رجعة فيه. وكان له اختبار واحد يحرس **بوابتين** (كلمة التأكيد ونافذة
// الخمس دقائق) — ولا اختبار واحد يحرس **ما يُمحى فعلاً**.
//
// والخمسة التي كانت تبقى ليست تفاصيل:
//
//  1. `users/{الآخر}/friends/{uid}` — بطاقة صديق باسم حساب لم يبق.
//  2. `users/{الآخر}/blockedUsers/{uid}` — حظر يبقى على حساب لم يبق، يمنع
//     صاحبه (إن عاد بالبريد نفسه) من مراسلة من حظره، ولا يعرف السبب.
//  3. `memberCount` — غرفة تعدّ عضواً غائباً إلى الأبد.
//  4. `supportTickets` + مقاطع `REPORT_EVIDENCE` — **بلا مهلة انتهاء**، بخلاف
//     `VOICE_MESSAGES`. أي أن الصوت يبقى إلى الأبد.
//  5. `adminDevices/{البصمة}` — بصمة جهاز مشرف سابق تبقى مصرّحة، فتمنح
//     `verifyFirebaseUser` صلاحية إشراف لصاحب الحساب التالي على الجهاز نفسه.
//
// ## كيف يُختبر بلا شبكة
//
// `deleteAccountData` تتكلّم مع Firestore عبر `fetch` وحده (REST)، وتُبلّغ
// مخزن الأدلة عبر ربط كائن (binding). فالاثنان يُستبدلان هنا: Firestore مزيّف
// في الذاكرة، ومخزن أدلة يسجّل الطلبات. ولا `wrangler` ولا Firebase.

import { strict as assert } from 'node:assert';
import { deleteAccountData } from '../src/account_deletion.js';

const PROJECT = 'test-project';
const UID = 'user-me';
const FRIEND = 'user-friend';
const DOC_PREFIX = `projects/${PROJECT}/databases/(default)/documents/`;
const FIRESTORE = `https://firestore.googleapis.com/v1/${DOC_PREFIX}`;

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

// ── Firestore مزيّف ────────────────────────────────────────────────────────
let store = new Map();
// أحجام دُفعات `:commit` بالترتيب — لفحص تقسيم الكتابات.
let commitBatches = [];

const stringValue = (value) => ({ stringValue: value });
const integerValue = (value) => ({ integerValue: String(value) });
const arrayValue = (values) => ({ arrayValue: { values } });

function put(path, fields) {
  store.set(path, fields);
}

function documentName(path) {
  return `${DOC_PREFIX}${path}`;
}

function relativeName(name) {
  return name.startsWith(DOC_PREFIX) ? name.slice(DOC_PREFIX.length) : name;
}

function response(status, body) {
  return {
    ok: status >= 200 && status < 300,
    status,
    json: async () => body,
    text: async () => JSON.stringify(body ?? ''),
  };
}

/// يطبّق `where` في `structuredQuery` على وثيقة.
function matchesFilter(fields, fieldFilter) {
  const raw = fields?.[fieldFilter.field.fieldPath];
  const wanted = fieldFilter.value?.stringValue;
  if (fieldFilter.op === 'EQUAL') return raw?.stringValue === wanted;
  if (fieldFilter.op === 'ARRAY_CONTAINS') {
    const values = raw?.arrayValue?.values ?? [];
    return values.some((value) => value.stringValue === wanted);
  }
  throw new Error(`op غير مدعوم في المزيّف: ${fieldFilter.op}`);
}

/// هل الوثيقة تنتمي إلى المجموعة المطلوبة؟
function belongsTo(path, collectionId, allDescendants) {
  const segments = path.split('/');
  if (allDescendants) return segments.includes(collectionId);
  return segments.length >= 2 && segments[segments.length - 2] === collectionId;
}

/// المجموعات الفرعية المباشرة تحت وثيقة.
function collectionsUnder(documentPath) {
  const ids = new Set();
  for (const path of store.keys()) {
    if (!path.startsWith(`${documentPath}/`)) continue;
    const rest = path.slice(documentPath.length + 1).split('/');
    if (rest.length >= 2) ids.add(rest[0]);
  }
  return [...ids];
}

/// الوثائق المباشرة داخل مجموعة.
function documentsIn(collectionPath) {
  const documents = [];
  for (const [path, fields] of store.entries()) {
    if (!path.startsWith(`${collectionPath}/`)) continue;
    const rest = path.slice(collectionPath.length + 1);
    if (rest.includes('/')) continue;
    documents.push({ name: documentName(path), fields });
  }
  return documents;
}

const realFetch = globalThis.fetch;
globalThis.fetch = async (url, options = {}) => {
  const parsed = new URL(url);
  const pathname = decodeURIComponent(parsed.pathname);
  const afterDocuments = pathname.split('/documents/')[1] ?? '';

  if (pathname.endsWith(':runQuery')) {
    const { structuredQuery } = JSON.parse(options.body);
    const from = structuredQuery.from[0];
    const rows = [];
    for (const [path, fields] of store.entries()) {
      if (!belongsTo(path, from.collectionId, from.allDescendants === true)) continue;
      if (structuredQuery.where && !matchesFilter(fields, structuredQuery.where.fieldFilter)) continue;
      rows.push({ document: { name: documentName(path), fields } });
    }
    return response(200, rows);
  }

  // **`:commit` يطبّق الحذف والتحديث والإنشاء** — لا الحذف وحده.
  //
  // كان المزيّف يتجاهل `update` تماماً، فكان كل ما تكتبه دفعة النقل (وثيقة
  // الغرفة، دور الخليفة، سطر السجل) يذهب إلى الفراغ ويبقى المخزن على حاله —
  // أي أن الاختبار كان يمرّ على سلوك لا يُطبَّق. والقناع (`updateMask`) يُحترم
  // لأن `update` بلا قناع يستبدل الوثيقة كلها، وهذا ما لا يفعله الكود.
  if (pathname.endsWith(':commit')) {
    const { writes } = JSON.parse(options.body);
    commitBatches.push(writes.length);
    for (const write of writes) {
      if (write.delete) {
        store.delete(relativeName(write.delete));
        continue;
      }
      if (!write.update) continue;
      const path = relativeName(write.update.name);
      const fields = write.update.fields ?? {};
      const existing = store.get(path);
      if (!existing) {
        // إنشاء مشروط: `currentDocument.exists === false` يعني «أنشئ إن لم
        // يكن موجوداً». ووثيقة بلا شرط ولا وجود سابقة تُعتبر إنشاءً أيضاً.
        store.set(path, { ...fields });
        continue;
      }
      const mask = write.updateMask?.fieldPaths ?? Object.keys(fields);
      for (const field of mask) {
        if (Object.hasOwn(fields, field)) existing[field] = fields[field];
      }
    }
    return response(200, {});
  }

  if (pathname.endsWith(':listCollectionIds')) {
    const documentPath = relativeName(afterDocuments.replace(/:listCollectionIds$/, ''));
    return response(200, { collectionIds: collectionsUnder(documentPath) });
  }

  // **`getAll` لا `get`:** قناع التحديث في REST يُكرَّر حقلًا حقلًا
  // (`updateMask.fieldPaths=a&updateMask.fieldPaths=b`)، و`get` يعيد الأول
  // وحده — فيبدو التعديل ناقصاً في المزيّف ويُظنّ العطل في الشيفرة.
  const maskParams = parsed.searchParams.getAll('updateMask.fieldPaths');
  const updateMask = maskParams.length > 0 ? maskParams.join(',') : null;
  if (options.method === 'PATCH' && updateMask) {
    const path = relativeName(afterDocuments);
    const body = JSON.parse(options.body);
    const existing = store.get(path);
    if (!existing) return response(404, { error: 'not found' });
    for (const field of updateMask.split(',')) {
      if (Object.hasOwn(body.fields, field)) existing[field] = body.fields[field];
    }
    return response(200, { name: documentName(path), fields: existing });
  }

  // قراءة وثيقة أو سرد مجموعة: يفرّق بينهما وجود الوثيقة في المخزن.
  if (store.has(relativeName(afterDocuments))) {
    const path = relativeName(afterDocuments);
    return response(200, { name: documentName(path), fields: store.get(path) });
  }
  const documents = documentsIn(relativeName(afterDocuments));
  if (documents.length > 0) return response(200, { documents });
  if (relativeName(afterDocuments) === '') return response(404, { error: 'not found' });
  // مجموعة فارغة أو وثيقة غير موجودة — كلاهما 404 لغير الموجود.
  return response(404, { error: 'not found' });
};

// ── مخزن الأدلة المزيّف ────────────────────────────────────────────────────
const evidenceDeletes = [];
// ── مخزن الرسائل الصوتية المزيّف ──────────────────────────────────────────
// كائن `VOICE_MESSAGES` يُنادى بطلب داخلي بلا مصادقة؛ ما يهمّنا أنه **يُنادى**
// بالمقاطع الصحيحة، فنسجّل كل طلب حذف.
const voiceDeletes = [];
// ── حضور الغرف والتطبيق المزيّف ────────────────────────────────────────────
const roomPresenceCalls = [];
const applicationPresenceCalls = [];
const env = {
  FIREBASE_PROJECT_ID: PROJECT,
  VOICE_MESSAGES: {
    idFromName: (name) => name,
    get: () => ({
      fetch: async (request) => {
        const parts = new URL(request.url).pathname.split('/').filter(Boolean);
        voiceDeletes.push({
          method: request.method,
          id: parts[parts.length - 1],
        });
        return response(200, { ok: true });
      },
    }),
  },
  // **كائنا الحضور يُسجَّلان:** حذف وثيقة العضوية من Firestore لا يُشعر أحداً،
  // فتبقى صورة المحذوف في «من في الغرفة» عند الباقين حتى تنتهي الجلسة.
  ROOM_PRESENCE: {
    idFromName: (name) => name,
    get: (durableId) => ({
      fetch: async (request) => {
        roomPresenceCalls.push({
          roomId: durableId,
          body: await request.json().catch(() => ({})),
        });
        return response(200, { ok: true });
      },
    }),
  },
  APPLICATION_PRESENCE: {
    idFromName: (name) => name,
    get: (durableId) => ({
      fetch: async (request) => {
        applicationPresenceCalls.push({
          userId: durableId,
          body: await request.json().catch(() => ({})),
        });
        return response(200, { ok: true });
      },
    }),
  },
  REPORT_EVIDENCE: {
    idFromName: (name) => name,
    get: () => ({
      fetch: async (request) => {
        const parts = new URL(request.url).pathname.split('/').filter(Boolean);
        evidenceDeletes.push({
          method: request.method,
          id: parts[parts.length - 1],
          requesterId: request.headers.get('X-Requester-Id'),
          requesterAdmin: request.headers.get('X-Requester-Admin'),
        });
        return response(200, { ok: true });
      },
    }),
  },
};

function seed() {
  store = new Map();
  evidenceDeletes.length = 0;
  voiceDeletes.length = 0;
  roomPresenceCalls.length = 0;
  applicationPresenceCalls.length = 0;
  commitBatches = [];

  // الحساب المحذوف: بصمة جهاز + مجموعات فرعية.
  // v9: البصمة والبريد في `users/{uid}/private/profile` لا في الوثيقة العامة.
  put(`users/${UID}`, {
    displayName: stringValue('أسامة'),
    handle: stringValue('me-handle'),
  });
  put(`users/${UID}/private/profile`, {
    email: stringValue('me@example.test'),
    deviceFingerprint: stringValue('fp-me'),
  });
  // حجز المعرّف (v9): حجزي، وحجز قديم لي بعد تبديل المعرّف، وحجز الصديق.
  put('handles/me-handle', { uid: stringValue(UID) });
  put('handles/me-old-handle', { uid: stringValue(UID) });
  put('handles/friend-handle', { uid: stringValue(FRIEND) });
  put(`users/${UID}/friends/${FRIEND}`, { userId: stringValue(FRIEND) });
  put(`users/${UID}/blockedUsers/${FRIEND}`, { blockedUserId: stringValue(FRIEND) });

  // الطرف الآخر — لا يُمسّ إلا مجموعتاه الفرعية المتعلّقتان بالحساب.
  put(`users/${FRIEND}`, { displayName: stringValue('صديق') });
  put(`users/${FRIEND}/friends/${UID}`, { userId: stringValue(UID) });
  put(`users/${FRIEND}/blockedUsers/${UID}`, { blockedUserId: stringValue(UID) });
  put(`users/${FRIEND}/friends/other`, { userId: stringValue('other') });

  // العلاقة المشتركة.
  put('friendships/f1', {
    participants: arrayValue([stringValue(UID), stringValue(FRIEND)]),
  });

  // غرفة يملكها غيره — عضويته تُحذف والعدّاد ينقص.
  put('rooms/r1', {
    name: stringValue('غرفة صديق'),
    ownerId: stringValue(FRIEND),
    memberCount: integerValue(3),
  });
  put(`rooms/r1/members/${UID}`, { displayName: stringValue('أسامة') });
  put(`rooms/r1/members/${FRIEND}`, { displayName: stringValue('صديق') });
  put('rooms/r1/members/third', { displayName: stringValue('ثالث') });

  // غرفة يملكها هو — تُحذف كاملةً.
  put('rooms/r2', {
    name: stringValue('غرفتي'),
    ownerId: stringValue(UID),
    memberCount: integerValue(1),
  });
  put(`rooms/r2/members/${UID}`, { displayName: stringValue('أسامة') });
  put('rooms/r2/roomLog/log-1', { type: stringValue('memberJoined') });

  // تذكرة دعم بدليلين.
  put('supportTickets/t1', {
    ownerId: stringValue(UID),
    subject: stringValue('مشكلة'),
    evidenceIds: arrayValue([stringValue('ev-1'), stringValue('ev-2')]),
  });

  // وثيقة جهاز الإدارة.
  put('adminDevices/fp-me', { authorized: { booleanValue: true } });

  // دعوة أرسلها.
  put('invitations/inv-1', { senderId: stringValue(UID) });

  // محادثة ثنائية: رسالة نصية، ورسالة صوتية حديثة، ورسالة صوتية قديمة كُتبت
  // قبل إضافة حقل `type` (تُعرَّف بـ`audioUrl` وحده).
  put('conversations/c1', {
    participants: arrayValue([stringValue(UID), stringValue(FRIEND)]),
  });
  put('conversations/c1/messages/m-text', {
    type: stringValue('directMessage'),
    text: stringValue('مرحباً'),
  });
  put('conversations/c1/messages/m-voice', {
    type: stringValue('voice'),
    audioUrl: stringValue('https://example.test/m-voice.m4a'),
  });
  put('conversations/c1/messages/m-legacy', {
    audioUrl: stringValue('https://example.test/m-legacy.m4a'),
  });

  // غرفة يملكها هو **وفيها لاعب آخر** — تُسلَّم ولا تُحذف.
  //
  // **والقيود مفروضة عليها:** المالك السابق كتم الجميع وأغلق الكتابة. فلو
  // انتقلت الملكية وبقيت القيود لصارت الغرفة معطّلة بلا سبب ظاهر بعد رحيله.
  put('rooms/r3', {
    name: stringValue('غرفة أسامة'),
    ownerId: stringValue(UID),
    ownerDisplayName: stringValue('أسامة'),
    memberCount: integerValue(2),
    muteAllMembers: { booleanValue: true },
    blockAllText: { booleanValue: true },
    forcedSpectatorIds: arrayValue([stringValue(FRIEND)]),
    roomLogSeq: integerValue(4),
  });
  put(`rooms/r3/members/${UID}`, {
    displayName: stringValue('أسامة'),
    role: stringValue('owner'),
    joinedAt: { timestampValue: '2026-01-01T00:00:00.000Z' },
  });
  put(`rooms/r3/members/${FRIEND}`, {
    displayName: stringValue('صديق'),
    role: stringValue('member'),
    isVoiceMutedByOwner: { booleanValue: true },
    isTextBlocked: { booleanValue: true },
    isGameListenerForcedByOwner: { booleanValue: true },
    joinedAt: { timestampValue: '2026-02-01T00:00:00.000Z' },
  });
  // حالات إشراف يفرضها المالك على الأعضاء — تُحذف مع رحيله.
  put(`rooms/r3/moderationStates/${FRIEND}`, {
    mutedUntil: { timestampValue: '2027-01-01T00:00:00.000Z' },
  });

  // غرفة يملكها هو وفيها بوت وحده — لا وريث بشري ⇒ تُحذف.
  put('rooms/r4', {
    name: stringValue('غرفة البوت'),
    ownerId: stringValue(UID),
    memberCount: integerValue(2),
  });
  put(`rooms/r4/members/${UID}`, { displayName: stringValue('أسامة') });
  put('rooms/r4/members/bot-1', {
    displayName: stringValue('بوت'),
    isBot: { booleanValue: true },
  });
}

// ═════════════════════════════════════════════════════════════════════════════
console.log('');
console.log('تنظيف حذف الحساب (Firestore مزيّف)');

await check('الوثيقة الجذرية تُحذف، والطرف الآخر يبقى', async () => {
  seed();
  await deleteAccountData(env, UID, 'fake-token');
  assert.equal(store.has(`users/${UID}`), false, 'وثيقة الحساب باقية');
  assert.equal(store.has(`users/${FRIEND}`), true, 'حُذف حساب شخص آخر');
});

await check('الصداقة في الاتجاه المقابل تُحذف', async () => {
  seed();
  await deleteAccountData(env, UID, 'fake-token');
  assert.equal(
    store.has(`users/${FRIEND}/friends/${UID}`),
    false,
    'بقيت بطاقة صديق باسم حساب محذوف',
  );
});

await check('الحظر في الاتجاه المقابل يُحذف', async () => {
  seed();
  await deleteAccountData(env, UID, 'fake-token');
  assert.equal(
    store.has(`users/${FRIEND}/blockedUsers/${UID}`),
    false,
    'بقي حظر على حساب لم يبق — يمنع صاحبه لاحقاً بلا سبب معروف',
  );
});

await check('علاقات الطرف الآخر الأخرى لا تُمسّ', async () => {
  // **الفحص المضاد:** لو صار الحذف «امسح كل ما يشير إلى هذا المعرّف» لأُتلفت
  // بيانات لا تخصّ الحساب المحذوف.
  seed();
  await deleteAccountData(env, UID, 'fake-token');
  assert.equal(store.has(`users/${FRIEND}/friends/other`), true, 'حُذفت صداقة لا تخصّ المحذوف');
});

await check('عدّاد أعضاء الغرفة ينقص واحداً', async () => {
  seed();
  await deleteAccountData(env, UID, 'fake-token');
  assert.equal(
    store.get('rooms/r1')?.memberCount?.integerValue,
    '2',
    'العدّاد لم ينقص ⇒ الغرفة تعدّ عضواً غائباً',
  );
  assert.equal(store.has(`rooms/r1/members/${UID}`), false, 'وثيقة العضوية باقية');
});

await check('الغرفة المملوكة تُحذف كاملةً بلا إنقاص عدّادها', async () => {
  seed();
  await deleteAccountData(env, UID, 'fake-token');
  assert.equal(store.has('rooms/r2'), false, 'غرفة مملوكة باقية بلا مالك');
  assert.equal(store.has(`rooms/r2/members/${UID}`), false);
  assert.equal(store.has('rooms/r2/roomLog/log-1'), false, 'سجل الغرفة المحذوفة باقٍ');
});

await check('تذكرة الدعم تُحذف', async () => {
  seed();
  await deleteAccountData(env, UID, 'fake-token');
  assert.equal(store.has('supportTickets/t1'), false, 'تذكرة دعم لحساب محذوف باقية');
});

await check('مقاطع أدلة التذكرة تُحذف بهوية صاحبها', async () => {
  seed();
  await deleteAccountData(env, UID, 'fake-token');
  assert.deepEqual(
    evidenceDeletes.map((entry) => entry.id).sort(),
    ['ev-1', 'ev-2'],
    'دليل بقي في مخزن بلا مهلة انتهاء ⇒ يبقى إلى الأبد',
  );
  assert.ok(
    evidenceDeletes.every((entry) => entry.method === 'DELETE'),
    'الإجراء يجب أن يكون DELETE',
  );
  assert.ok(
    evidenceDeletes.every((entry) => entry.requesterId === UID),
    'الهوية المُمرَّرة يجب أن تكون صاحب الحساب',
  );
  assert.ok(
    evidenceDeletes.every((entry) => entry.requesterAdmin === 'false'),
    'لا يجوز ادّعاء صلاحية مشرف في طلب داخلي',
  );
});

await check('وثيقة جهاز الإدارة تُحذف', async () => {
  seed();
  await deleteAccountData(env, UID, 'fake-token');
  assert.equal(
    store.has('adminDevices/fp-me'),
    false,
    'بصمة جهاز مشرف سابق باقية ⇒ تمنح إشرافاً لصاحب الحساب التالي على الجهاز نفسه',
  );
});

await check('وثيقة الجهاز لا تُحذف إن لم تكن للتوكن', async () => {
  // **الفحص المضاد:** لو حُذفت أي وثيقة جهاز تُقرأ بالخطأ لأُلغيت صلاحية
  // مشرف آخر. هنا لا بصمة أصلاً ⇒ لا حذف.
  seed();
  store.delete(`users/${UID}/private/profile`);
  put(`users/${UID}`, { displayName: stringValue('أسامة') });
  await deleteAccountData(env, UID, 'fake-token');
  assert.equal(store.has('adminDevices/fp-me'), true, 'حُذفت وثيقة جهاز لا تخصّ الحساب');
});

await check('الدعوات المرسلة والمستلمة تُحذف', async () => {
  seed();
  put('invitations/inv-2', { recipientId: stringValue(UID) });
  await deleteAccountData(env, UID, 'fake-token');
  assert.equal(store.has('invitations/inv-1'), false);
  assert.equal(store.has('invitations/inv-2'), false);
});

await check('وثيقة الصداقة المشتركة تُحذف', async () => {
  seed();
  await deleteAccountData(env, UID, 'fake-token');
  assert.equal(store.has('friendships/f1'), false);
});

await check('مقاطع المحادثة الصوتية تُحذف من VOICE_MESSAGES', async () => {
  seed();
  await deleteAccountData(env, UID, 'fake-token');
  assert.deepEqual(
    voiceDeletes.map((entry) => entry.id).sort(),
    ['m-legacy', 'm-voice'],
    'مقطع صوتي بقي على الخادم بعد حذف الحساب — ويُقرأ بلا مصادقة',
  );
  assert.ok(
    voiceDeletes.every((entry) => entry.method === 'DELETE'),
    'الإجراء يجب أن يكون DELETE',
  );
});

await check('الرسالة النصية لا تُطلب من مخزن الصوت', async () => {
  // **الفحص المضاد:** لو حُذف كل معرّف رسالة من مخزن الصوت لأُرسلت طلبات
  // بلا معنى (وأسوأ: لو تطابق معرّف رسالة نصية مع مقطع صوتي لحُذف مقطع
  // لا يخصّ هذه المحادثة).
  seed();
  await deleteAccountData(env, UID, 'fake-token');
  assert.equal(
    voiceDeletes.some((entry) => entry.id === 'm-text'),
    false,
    'طُلب حذف مقطع لرسالة نصية',
  );
});

await check('غرفة مأهولة ببشر تُسلَّم لأقدم عضو ولا تُحذف', async () => {
  seed();
  await deleteAccountData(env, UID, 'fake-token');
  assert.equal(store.has('rooms/r3'), true, 'حُذفت غرفة كان يلعب فيها شخص آخر');
  assert.equal(
    store.get('rooms/r3')?.ownerId?.stringValue,
    FRIEND,
    'لم تنتقل الملكية إلى العضو الباقي',
  );
  assert.equal(
    store.has(`rooms/r3/members/${UID}`),
    false,
    'بقيت عضوية حساب محذوف داخل الغرفة',
  );
  assert.equal(
    store.get('rooms/r3')?.memberCount?.integerValue,
    '1',
    'العدّاد لم ينقص بعد خروج المالك',
  );
});

await check('اسم الغرفة المشتقّ من اسم المالك يُحدَّث', async () => {
  seed();
  await deleteAccountData(env, UID, 'fake-token');
  assert.equal(
    store.get('rooms/r3')?.name?.stringValue,
    'غرفة صديق',
    'بقيت الغرفة تحمل اسم حساب لم يبق له وجود',
  );
});

await check('قيود المالك السابق تُرفع مع نقل الملكية', async () => {
  seed();
  await deleteAccountData(env, UID, 'fake-token');
  const room = store.get('rooms/r3');
  assert.equal(
    room?.muteAllMembers?.booleanValue,
    false,
    'بقيت الغرفة مكتومة بالكامل بعد رحيل من فرض الكتم',
  );
  assert.equal(
    room?.blockAllText?.booleanValue,
    false,
    'بقيت الكتابة مغلقة بعد رحيل من أغلقها',
  );
  // **القائمة على وثيقة الحالة في v7** — وثيقة الغرفة مكشوفة لكل مستخدم
  // سجّل دخوله، فلا تُكتب عليها قوائم الإشراف.
  assert.deepEqual(
    store.get('rooms/r3/state/moderation')?.forcedSpectatorIds?.arrayValue?.values ?? ['?'],
    [],
    'بقي أعضاء مقيّدون على وضع المشاهدة بعد رحيل من فرضه',
  );
});

await check('الخليفة يصير مالكاً وتُرفع عنه قيود الكتم', async () => {
  seed();
  await deleteAccountData(env, UID, 'fake-token');
  const member = store.get(`rooms/r3/members/${FRIEND}`);
  assert.equal(
    member?.role?.stringValue,
    'owner',
    'صارت الغرفة له في وثيقة الغرفة وبقي عضواً عادياً في قائمة الأعضاء',
  );
  assert.equal(
    member?.isVoiceMutedByOwner?.booleanValue,
    false,
    'بقي المالك الجديد مكتوماً بقيود المالك السابق',
  );
  assert.equal(
    member?.isTextBlocked?.booleanValue,
    false,
    'بقي المالك الجديد محجوب الكتابة بقيود المالك السابق',
  );
  assert.equal(
    member?.isGameListenerForcedByOwner?.booleanValue,
    false,
    'بقي المالك الجديد مقيداً على وضع المشاهدة',
  );
});

await check('نقل الملكية يُسجَّل حدث إشراف يقرؤه الأعضاء', async () => {
  seed();
  await deleteAccountData(env, UID, 'fake-token');
  // الحدث على وثيقة `state/moderation` في v7 — يقرؤها الأعضاء فقط.
  const event = store.get('rooms/r3/state/moderation')?.lastModerationEvent?.mapValue?.fields;
  assert.equal(
    event?.type?.stringValue,
    'ownershipTransferred',
    'انتقلت الملكية بلا حدث يفسّرها للحاضرين',
  );
  assert.equal(event?.memberId?.stringValue, FRIEND, 'الحدث لا يسمّي المالك الجديد');
  const logPaths = [...store.keys()].filter((path) => path.startsWith('rooms/r3/roomLog/'));
  assert.equal(logPaths.length, 1, 'سطر السجل لم يُكتب');
  assert.equal(
    store.get(logPaths[0])?.type?.stringValue,
    'ownershipTransferred',
    'سطر السجل بنوع خاطئ',
  );
  assert.equal(
    store.get('rooms/r3')?.roomLogSeq?.integerValue,
    '5',
    'تسلسل السجل لم يتقدّم، فقد يُكتب الحدث فوق سطر سابق',
  );
});

await check('حالات الإشراف تُحذف مع رحيل من فرضها', async () => {
  seed();
  await deleteAccountData(env, UID, 'fake-token');
  assert.equal(
    store.has(`rooms/r3/moderationStates/${FRIEND}`),
    false,
    'بقيت حالة إشراف سارية لا واجهة تُلغيها',
  );
});

await check('مغادرة الغرف تُبلَّغ لكائن الحضور', async () => {
  seed();
  await deleteAccountData(env, UID, 'fake-token');
  const rooms = roomPresenceCalls.map((call) => call.roomId).sort();
  // **والأربع كلها:** غرفة غيره (r1)، وغرفته التي تُحذف (r2)، وغرفته التي
  // تُسلَّم (r3)، وغرفته التي فيها بوت وحده (r4). إغفال واحدة يعني صورة
  // المحذوف باقية في «من في الغرفة» عند من بقي.
  assert.deepEqual(
    rooms,
    ['r1', 'r2', 'r3', 'r4'],
    'لم تُبلَّغ كل غرفة غادرها المحذوف',
  );
  for (const call of roomPresenceCalls) {
    assert.equal(call.body.action, 'leave', 'الإجراء ليس مغادرة');
    assert.equal(call.body.userId, UID, 'المغادرة منسوبة لغير المحذوف');
  }
});

await check('انقطاع التطبيق يُبلَّغ مرة واحدة ويُفرغ الغرفة النشطة', async () => {
  seed();
  await deleteAccountData(env, UID, 'fake-token');
  assert.equal(
    applicationPresenceCalls.length,
    1,
    'لم يُبلَّغ حضور التطبيق، فيبقى المحذوف «متصلًا» عند أصدقائه',
  );
  const call = applicationPresenceCalls[0];
  assert.equal(call.userId, UID, 'الانقطاع منسوب لغير المحذوف');
  assert.equal(call.body.action, 'disconnected', 'الإجراء ليس انقطاعاً');
  assert.equal(
    call.body.clearActiveRoom,
    true,
    'بقيت الغرفة النشطة محفوظة، فيظهر المحذوف «في غرفة كذا»',
  );
});

await check('غرفة فيها بوت وحده تُحذف', async () => {
  seed();
  await deleteAccountData(env, UID, 'fake-token');
  assert.equal(
    store.has('rooms/r4'),
    false,
    'بقيت غرفة بلا مالك بشري لا يستطيع أحد حذفها',
  );
});

await check('v9: حجز المعرّف يُحذف (الحالي والقديم) وحجز غيري يبقى', async () => {
  seed();
  await deleteAccountData(env, UID, 'fake-token');
  assert.equal(store.has('handles/me-handle'), false, 'بقي حجز معرّف الحساب المحذوف');
  assert.equal(store.has('handles/me-old-handle'), false, 'بقي حجز معرّف قديم للحساب');
  assert.equal(store.has('handles/friend-handle'), true, 'حُذف حجز معرّف يخصّ حساباً آخر');
});

await check('v9: الوثيقة الخاصة (private/profile) تُحذف مع الحساب', async () => {
  seed();
  await deleteAccountData(env, UID, 'fake-token');
  assert.equal(store.has(`users/${UID}/private/profile`), false, 'بقي البريد/البصمة في الوثيقة الخاصة');
});

await check('v9: حساب قديم لم يُرحَّل (بصمة في وثيقة users) يحذف جهازه أيضاً', async () => {
  seed();
  store.delete(`users/${UID}/private/profile`);
  put(`users/${UID}`, { displayName: stringValue('أسامة'), deviceFingerprint: stringValue('fp-me') });
  await deleteAccountData(env, UID, 'fake-token');
  assert.equal(store.has('adminDevices/fp-me'), false, 'بقيت وثيقة جهاز الحساب القديم');
});

await check('v9: حساب بلا حجز معرّف (قبل التعبئة) يُحذف دون خطأ', async () => {
  seed();
  store.delete('handles/me-handle');
  store.delete('handles/me-old-handle');
  await deleteAccountData(env, UID, 'fake-token');
  assert.equal(store.has(`users/${UID}`), false);
});

globalThis.fetch = realFetch;

// ═════════════════════════════════════════════════════════════════════════════
console.log('');
if (failures === 0) {
  console.log('✔ تنظيف حذف الحساب: لا يبقى أثر للصديق ولا للحظر ولا للتذكرة ولا للجهاز');
} else {
  console.log(`✘ فشل ${failures} فحصاً في تنظيف حذف الحساب`);
  process.exit(1);
}
