// اختبار انحدار لعطل «الحالة المتأخرة» في قائمة الأصدقاء ودليل المتصلين.
//
// العطل الأصلي: لاعب في «حجر ورقة مقص» كان يظهر لأصدقائه «في الرئيسية»،
// ولاعب آخر يظهر «في غرفة الدردشة» وهو في لعبة أخرى. السبب مركّب من ثلاثة
// عيوب متعاونة:
//
//   1) `publishPresence` (التي تحدّث النسخ المخزّنة عند الأصدقاء عبر مجموعة
//      `friendships`) كانت تُنادى **عند تغيّر الحالة فقط**؛ فنبضة دورية تحمل
//      `activeRoomId` جديداً كانت تُحدّث وثيقة المستخدم وحدها وتترك نسخ
//      الأصدقاء على الغرفة القديمة إلى الأبد.
//   2) الموجّه في `index.js` كان يمرّر `activeRoomId` ويُسقط
//      `clearActiveRoom`، فلا تُفرَّغ الغرفة عند العودة للرئيسية.
//   3) نبضة العميل الدورية (كل 30 ثانية) لم تكن تحمل الغرفة أصلاً.
//
// **قاعدة الاختبار:** نتحقّق من **ما كُتب فعلاً في Firestore** لا من قيمة
// الإرجاع. القيمة قد تكون صحيحة بينما الكتابة غائبة — وهو بالضبط شكل العطل
// الأصلي: نُعيد 200 ولا نُحدّث نسخة الصديق.
//
// **مزلق لا يُنسى:** `publishPresence` تقرأ مجموعة `friendships` كاملة عبر
// GET على `.../documents/friendships?pageSize=300`، ثم تُرشّح بـ
// `status === 'accepted'` ووجود معرّف المستخدم في `participants`. محاكاة
// تُرجع `{documents: []}` تعني «لا أصدقاء» فلا كتابة إطلاقاً، ويبدو الاختبار
// ناجحاً زوراً. لذلك نُزرع علاقة صديق حقيقية في المحاكاة.

import assert from 'node:assert/strict';
import test from 'node:test';

import {
  ApplicationPresenceObject,
  APPLICATION_PRESENCE_TIMEOUT_MS,
  ACCOUNT_PRESENCE_REFRESH_MS,
} from '../src/application_presence.js';
import { ONLINE_PRESENCE_MAX_AGE_MS } from '../src/user_directory.js';
import testPrivateKey from './test_service_account_key.mjs';

const USER_ID = 'userA';
const FRIEND_ID = 'userB';
const FRIENDSHIP_ID = 'userA_userB';
const PROJECT = 'demo';

const ENV = {
  FIREBASE_PROJECT_ID: PROJECT,
  FIREBASE_ADMIN_SERVICE_ACCOUNT_JSON: JSON.stringify({
    client_email: 'test@example.com',
    private_key: testPrivateKey,
  }),
};

const realFetch = globalThis.fetch;

const stringValue = (value) => ({ stringValue: String(value) });
const timestampValue = (value) => ({ timestampValue: value });
const mapValue = (fields) => ({ mapValue: { fields } });

/// علاقة صداقة مقبولة: بدون `status: accepted` أو بدون معرّفنا في
/// `participants` تُرشَّح العلاقة، فلا كتابة — وهذا يخفي العطل.
function friendshipDocument() {
  return {
    name: `projects/${PROJECT}/databases/(default)/documents/friendships/${FRIENDSHIP_ID}`,
    fields: {
      status: stringValue('accepted'),
      participants: {
        arrayValue: { values: [stringValue(USER_ID), stringValue(FRIEND_ID)] },
      },
      profiles: mapValue({}),
    },
  };
}

/// Firestore مُحاكى: يخدم OAuth و REST معاً، ويلتقط **كل** كتابة commit
/// مع قناعها (`updateMask`)، لأن حقل الغرفة يجب أن يكون داخل القناع وإلا
/// رفضه Firestore بصمت — وهو فخ صامت لا يظهر في قيمة الإرجاع.
///
/// **و`:runQuery` صار مصدر الصداقات** بعد أن استُبدل GET المجموعة الكاملة
/// باستعلام مُرشَّح بـ`participants`. فالمحاكاة تُجيب الاستعلام وتُسجّله،
/// وإلا عاد الاختبار يمرّ على «لا أصدقاء» ويبدو ناجحاً زوراً.
function mockFirestore({ extraFriendships = 0 } = {}) {
  const commits = [];
  const commitBatches = [];
  const queries = [];
  const friendships = [];
  for (let index = 0; index < extraFriendships; index += 1) {
    friendships.push({
      name: `projects/${PROJECT}/databases/(default)/documents/friendships/${FRIENDSHIP_ID}_${index}`,
      fields: {
        status: stringValue('accepted'),
        participants: {
          arrayValue: { values: [stringValue(USER_ID), stringValue(`friend${index}`)] },
        },
        profiles: mapValue({}),
      },
    });
  }
  friendships.push(friendshipDocument());
  globalThis.fetch = async (url, options = {}) => {
    const target = typeof url === 'string' ? url : url.toString();
    const jsonBody = (body, status = 200) =>
      new Response(JSON.stringify(body), {
        status,
        headers: { 'Content-Type': 'application/json' },
      });

    if (target.startsWith('https://oauth2.googleapis.com')) {
      return jsonBody({ access_token: 'fake-token', expires_in: 3600 });
    }
    if (target.includes('/documents:batchGet')) {
      const payload = JSON.parse(options.body);
      const result = await globalThis.fetch('https://firestore.googleapis.com/v1/' + payload.documents[0], {});
      if (!result.ok && result.status !== 404) return result;
      return new Response(JSON.stringify([result.ok ? { found: await result.json() } : { missing: payload.documents[0] }]));
    }
    if (target.includes('/documents:beginTransaction')) return new Response(JSON.stringify({ transaction: 'test-room-transaction' }));
    if (target.includes('/documents:rollback')) return new Response('{}');
    if (target.includes('/documents:commit')) {
      const body = options.body ? JSON.parse(options.body) : {};
      const writes = body.writes ?? [];
      commitBatches.push(writes.length);
      commits.push(...writes);
      return jsonBody({ writeResults: [] });
    }
    if (target.includes('/documents:runQuery')) {
      const body = options.body ? JSON.parse(options.body) : {};
      const query = body.structuredQuery ?? {};
      queries.push(query);
      const wanted = query.where?.fieldFilter?.value?.stringValue ?? '';
      const documents = friendships.filter((document) =>
        (document.fields.participants.arrayValue.values ?? []).some(
          (entry) => entry.stringValue === wanted,
        ),
      );
      return jsonBody(documents.map((document) => ({ document })));
    }
    return jsonBody({});
  };
  return { commits, commitBatches, queries };
}

class FakeStorage {
  constructor(initial = {}) {
    this.map = new Map(Object.entries(initial));
    this.alarm = null;
  }

  async get(key) {
    if (Array.isArray(key)) {
      return Object.fromEntries(
        key.filter((k) => this.map.has(k)).map((k) => [k, this.map.get(k)]),
      );
    }
    return this.map.get(key);
  }

  async put(entries) {
    for (const [key, value] of Object.entries(entries)) this.map.set(key, value);
  }

  async delete(key) {
    this.map.delete(key);
  }

  async setAlarm(at) {
    this.alarm = at;
  }

  async deleteAlarm() {
    this.alarm = null;
  }
}

function makeObject(storage) {
  return new ApplicationPresenceObject({ storage }, ENV);
}

async function sendUpdate(object, payload) {
  const response = await object.fetch(
    new Request('https://application-presence.internal/update', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload),
    }),
  );
  return response.json();
}

/// كل الكتابات على نسخ الأصدقاء (`profiles.<uid>`)، لأن كتابة وثيقة
/// المستخدم وحدها لا تكفي — شاشة الأصدقاء تقرأ نسخة العلاقة.
function friendWrites(commits, userId = USER_ID) {
  return commits
    .filter((write) => write.update?.name?.includes('/friendships/'))
    .map((write) => ({
      fields: write.update.fields?.profiles?.mapValue?.fields?.[userId]?.mapValue?.fields ?? {},
      mask: write.updateMask?.fieldPaths ?? [],
    }));
}

function roomFrom(write) {
  return write.fields.activeRoomId?.stringValue ?? '';
}

test.after(() => {
  globalThis.fetch = realFetch;
});

test('first online heartbeat publishes the friends copy', async () => {
  const firestore = mockFirestore();
  const object = makeObject(new FakeStorage());

  await sendUpdate(object, { userId: USER_ID, action: 'heartbeat' });

  const writes = friendWrites(firestore.commits);
  assert.ok(writes.length > 0, 'أول اتصال يجب أن ينشر نسخة الصديق');
  assert.equal(writes.at(-1).fields.presence?.stringValue, 'online');
  assert.ok(
    writes.at(-1).mask.includes(`profiles.${USER_ID}.activeRoomId`),
    'حقل الغرفة يجب أن يكون داخل updateMask وإلا رُفضت الكتابة بصمت',
  );
});

test('heartbeat with a new room republishes even though status is unchanged', async () => {
  const firestore = mockFirestore();
  const object = makeObject(new FakeStorage());

  // 1) متصل في الرئيسية.
  await sendUpdate(object, { userId: USER_ID, action: 'heartbeat' });
  const afterFirst = friendWrites(firestore.commits).length;

  // 2) دخل حجر ورقة مقص — نفس الحالة (online) لكن غرفة مختلفة.
  //    هذا بالضبط ما كان يُبتلع: الحالة لم تتغيّر فلا نشر، فيبقى الصديق
  //    يرى «متصل في الرئيسية» بينما اللاعب داخل اللعبة.
  await sendUpdate(object, {
    userId: USER_ID,
    action: 'heartbeat',
    activeRoomId: 'rps-room-1',
  });

  const writes = friendWrites(firestore.commits);
  assert.ok(
    writes.length > afterFirst,
    'تغيّر الغرفة يجب أن يُنشر رغم أن الحالة لم تتغيّر',
  );
  assert.equal(roomFrom(writes.at(-1)), 'rps-room-1');
});

test('repeated heartbeat with the same room does not republish', async () => {
  const firestore = mockFirestore();
  const object = makeObject(new FakeStorage());

  await sendUpdate(object, {
    userId: USER_ID,
    action: 'heartbeat',
    activeRoomId: 'rps-room-1',
  });
  const afterFirst = friendWrites(firestore.commits).length;

  // ثلاث نبضات بنفس الغرفة: لا كتابة إضافية. النبضة كل 30 ثانية لكل لاعب
  // متصل؛ بلا مانع التكرار نحرق حصة الكتابة بلا فائدة دلالية.
  for (let i = 0; i < 3; i += 1) {
    await sendUpdate(object, {
      userId: USER_ID,
      action: 'heartbeat',
      activeRoomId: 'rps-room-1',
    });
  }
  assert.equal(
    friendWrites(firestore.commits).length,
    afterFirst,
    'تكرار نفس الغرفة لا يُنشر مرة أخرى',
  );
});

test('returning to the lobby clears the room for the friend', async () => {
  const firestore = mockFirestore();
  const object = makeObject(new FakeStorage());

  await sendUpdate(object, {
    userId: USER_ID,
    action: 'heartbeat',
    activeRoomId: 'rps-room-1',
  });
  await sendUpdate(object, {
    userId: USER_ID,
    action: 'heartbeat',
    clearActiveRoom: true,
  });

  assert.equal(
    roomFrom(friendWrites(firestore.commits).at(-1)),
    '',
    'العودة للرئيسية يجب أن تُفرّغ الغرفة في نسخة الصديق',
  );
});

test('a plain heartbeat resumes the stored room instead of clearing it', async () => {
  const firestore = mockFirestore();
  const object = makeObject(new FakeStorage());

  await sendUpdate(object, {
    userId: USER_ID,
    action: 'heartbeat',
    activeRoomId: 'rps-room-1',
  });
  // نبضة بلا غرفة وبلا `clearActiveRoom`: تُستأنف الغرفة المخزّنة. هذا يحمي
  // من حمولة واحدة أضاعت حقل الغرفة (شبكة متذبذبة) فلا يقفز اللاعب للرئيسية.
  await sendUpdate(object, { userId: USER_ID, action: 'heartbeat' });

  assert.equal(
    roomFrom(friendWrites(firestore.commits).at(-1)),
    'rps-room-1',
    'النبضة المجرّدة لا تُفرّغ الغرفة',
  );
});

test('going offline from a room publishes the cleared room', async () => {
  const firestore = mockFirestore();
  const object = makeObject(new FakeStorage());

  await sendUpdate(object, {
    userId: USER_ID,
    action: 'heartbeat',
    activeRoomId: 'rps-room-1',
  });
  const before = friendWrites(firestore.commits).length;

  await sendUpdate(object, { userId: USER_ID, action: 'disconnected' });

  const writes = friendWrites(firestore.commits);
  assert.ok(
    writes.length > before,
    'انقطاع بعد لعب في غرفة يجب أن يُنشر مرة أخيرة بغرفة فارغة',
  );
  assert.equal(writes.at(-1).fields.presence?.stringValue, 'offline');
  assert.equal(roomFrom(writes.at(-1)), '');
});

test('a second disconnected call does not republish', async () => {
  const firestore = mockFirestore();
  const object = makeObject(new FakeStorage());

  await sendUpdate(object, { userId: USER_ID, action: 'heartbeat' });
  await sendUpdate(object, { userId: USER_ID, action: 'disconnected' });
  const afterFirst = friendWrites(firestore.commits).length;

  await sendUpdate(object, { userId: USER_ID, action: 'disconnected' });
  assert.equal(
    friendWrites(firestore.commits).length,
    afterFirst,
    'الانقطاع المتكرّر لا يُنشر مرتين',
  );
});

test('published markers survive eviction by living in storage', async () => {
  const firestore = mockFirestore();
  const storage = new FakeStorage();

  await sendUpdate(makeObject(storage), {
    userId: USER_ID,
    action: 'heartbeat',
    activeRoomId: 'rps-room-1',
  });
  const afterFirst = friendWrites(firestore.commits).length;

  // **إخراج الكائن من الذاكرة:** كائن جديد تماماً يقرأ من نفس التخزين. لو
  // كانت العلامات في الذاكرة وحدها لضاعت، فتُنشر كل نبضة بلا داعٍ.
  await sendUpdate(makeObject(storage), {
    userId: USER_ID,
    action: 'heartbeat',
    activeRoomId: 'rps-room-1',
  });
  assert.equal(
    friendWrites(firestore.commits).length,
    afterFirst,
    'العلامات تُقرأ من التخزين فلا تكرار بعد إخراج الكائن',
  );

  // ثم تغيير حقيقي بعد إخراج الكائن: يجب أن يُنشر لا أن يُبتلع.
  await sendUpdate(makeObject(storage), {
    userId: USER_ID,
    action: 'heartbeat',
    activeRoomId: 'chat-room-9',
  });
  assert.equal(
    roomFrom(friendWrites(firestore.commits).at(-1)),
    'chat-room-9',
    'التغيير الحقيقي بعد إخراج الكائن يجب أن يُنشر',
  );
});

test('a stale alarm publishes offline with an empty room', async () => {
  const firestore = mockFirestore();
  const storage = new FakeStorage();
  const object = makeObject(storage);

  await sendUpdate(object, {
    userId: USER_ID,
    action: 'heartbeat',
    activeRoomId: 'rps-room-1',
  });
  const before = friendWrites(firestore.commits).length;

  // نُقدّم آخر ظهور حتى تنتهي المهلة فعلاً.
  storage.map.set('lastSeenAt', Date.now() - APPLICATION_PRESENCE_TIMEOUT_MS - 1);
  await object.alarm();

  const writes = friendWrites(firestore.commits);
  assert.ok(writes.length > before, 'انتهاء المهلة يجب أن يُنشر offline');
  assert.equal(writes.at(-1).fields.presence?.stringValue, 'offline');
  assert.equal(roomFrom(writes.at(-1)), '');
});

test('an alarm that is still fresh just reschedules', async () => {
  const firestore = mockFirestore();
  const storage = new FakeStorage();
  const object = makeObject(storage);

  await sendUpdate(object, {
    userId: USER_ID,
    action: 'heartbeat',
    activeRoomId: 'rps-room-1',
  });
  const before = friendWrites(firestore.commits).length;

  await object.alarm();

  assert.equal(
    friendWrites(firestore.commits).length,
    before,
    'مهلة لم تنتهِ بعد لا تُعلن الانقطاع',
  );
  assert.ok(storage.alarm !== null, 'تُعاد جدولة المهلة');
});

test('the timeout window is the documented 65 seconds', () => {
  // الحماية من الظهور الخاطئ مضمونة بأن نبضة العميل (30 ثانية) ≤ نصف
  // المهلة (65 ثانية)، وهي محروسة أيضاً في `room_presence_timeline_test.mjs`.
  assert.equal(APPLICATION_PRESENCE_TIMEOUT_MS, 65_000);
});

// ── العطل الذي أُغلق: «٣٠٠ وثيقة ثم صمت» ─────────────────────────────────
//
// كان `publishPresence` يقرأ **مجموعة الصداقات كلها** عبر GET بلا ترشيح
// وبلا ترقيم صفحات. وFirestore يعيد ٣٠٠ وثيقة في الصفحة، فبعد أن يتجاوز
// إجمالي صداقات التطبيق ٣٠٠ وثيقة صار من يقع بعدها لا يُحدَّث حضوره أبداً
// — بلا خطأ ولا سجلّ. والاختباران أدناه يحرسان الأمرين معاً: **نطاق
// القراءة** (استعلام مُرشَّح لا مجموعة كاملة)، و**سقف الكتابة** (دفعات).

test('presence sync queries only this user relationships', async () => {
  const firestore = mockFirestore();
  const object = makeObject(new FakeStorage());

  await sendUpdate(object, { userId: USER_ID, action: 'heartbeat' });

  assert.ok(firestore.queries.length > 0, 'لم يُنفَّذ أي استعلام — الصداقات تُقرأ بطريقة أخرى');
  const query = firestore.queries[0];
  assert.equal(query.from?.[0]?.collectionId, 'friendships');
  assert.equal(query.where?.fieldFilter?.field?.fieldPath, 'participants');
  assert.equal(query.where?.fieldFilter?.op, 'ARRAY_CONTAINS');
  assert.equal(
    query.where?.fieldFilter?.value?.stringValue,
    USER_ID,
    'الاستعلام يجب أن يُرشَّح بمعرّف صاحب الحضور — وإلا فهو نفس القراءة العامة',
  );
});

test('a user with more than 450 friends is published in batches under the commit cap', async () => {
  // ٤٦٠ علاقة + العلاقة الأساسية = ٤٦١ كتابة. كانت تُرسل في نداء واحد
  // فيرفضه Firestore (سقف ٥٠٠ عملياً) ولا يُحدَّث صديق واحد.
  const firestore = mockFirestore({ extraFriendships: 460 });
  const object = makeObject(new FakeStorage());

  await sendUpdate(object, { userId: USER_ID, action: 'heartbeat' });

  assert.equal(friendWrites(firestore.commits).length, 461, 'عدد نسخ الأصدقاء');
  assert.ok(
    firestore.commitBatches.every((size) => size <= 450),
    `دفعة تجاوزت السقف: ${firestore.commitBatches.join(' · ')}`,
  );
  assert.ok(
    firestore.commitBatches.filter((size) => size > 1).length >= 2,
    'الكتابات الكثيرة يجب أن تُقسَّم إلى أكثر من دفعة',
  );
});

function accountWrites(commits, userId = USER_ID) {
  return commits.filter((write) =>
    write.update?.name?.endsWith(`/users/${userId}`),
  );
}

test('account refresh cadence keeps user directory presence fresher than max age', () => {
  assert.ok(
    ACCOUNT_PRESENCE_REFRESH_MS < ONLINE_PRESENCE_MAX_AGE_MS,
    'تحديث الحساب يجب أن يسبق مهلة دليل المتصلين قبل أن يختفي اللاعب النشط',
  );
});

test('heartbeat after account refresh interval updates users doc without rewriting friendships', async () => {
  const firestore = mockFirestore();
  const storage = new FakeStorage();
  const object = makeObject(storage);

  await sendUpdate(object, {
    userId: USER_ID,
    action: 'heartbeat',
    activeRoomId: 'rps-room-1',
  });
  const friendCountAfterFirst = friendWrites(firestore.commits).length;
  const userCountAfterFirst = accountWrites(firestore.commits).length;

  // محاكاة مرور أكثر من 4 دقائق على آخر تحديث لوثيقة الحساب.
  await storage.put({
    lastAccountPublishedAt: Date.now() - ACCOUNT_PRESENCE_REFRESH_MS - 1000,
  });
  await sendUpdate(object, {
    userId: USER_ID,
    action: 'heartbeat',
    activeRoomId: 'rps-room-1',
  });

  assert.equal(
    accountWrites(firestore.commits).length,
    userCountAfterFirst + 1,
    'يجب تجديد presenceUpdatedAt لوثيقة المستخدم لتفادي سقوطه من دليل المتصلين',
  );
  assert.equal(
    friendWrites(firestore.commits).length,
    friendCountAfterFirst,
    'لا يجوز إعادة كتابة نسخ الصداقات عند التحديث الدوري لنفس الغرفة',
  );
});

test('explicit connected while already online refreshes users doc immediately', async () => {
  const firestore = mockFirestore();
  const storage = new FakeStorage({
    status: 'online',
    publishedStatus: 'online',
    publishedRoomId: '',
    activeRoomId: '',
    lastAccountPublishedAt: Date.now(),
  });
  const object = makeObject(storage);

  await sendUpdate(object, {
    userId: USER_ID,
    action: 'connected',
    clearActiveRoom: true,
  });

  assert.equal(
    accountWrites(firestore.commits).length,
    1,
    'connected يجب أن يضمن سلامة users/{userId} حتى لو كان الدائم يظن أنه متصل',
  );
  assert.equal(
    friendWrites(firestore.commits).length,
    0,
    'عدم تغير الحالة والغرفة لا يكرر كتابات الأصدقاء',
  );
});

test('routine unchanged heartbeat writes only lastSeenAt in DO storage', async () => {
  const firestore = mockFirestore();
  const storage = new FakeStorage({
    status: 'online',
    userId: USER_ID,
    activeRoomId: 'room-1',
    publishedStatus: 'online',
    publishedRoomId: 'room-1',
    lastAccountPublishedAt: Date.now(),
  });
  const putKeysLog = [];
  const origPut = storage.put.bind(storage);
  storage.put = async (entries) => {
    putKeysLog.push(Object.keys(entries).sort());
    return origPut(entries);
  };
  const object = makeObject(storage);

  await sendUpdate(object, {
    userId: USER_ID,
    action: 'heartbeat',
    activeRoomId: 'room-1',
  });

  assert.deepEqual(putKeysLog, [['lastSeenAt']]);
  assert.equal(firestore.commits.length, 0);
});
