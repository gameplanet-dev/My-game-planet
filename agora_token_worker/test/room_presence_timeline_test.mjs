// اختبار انحدار لخط زمن الحضور الجديد وإعلان الطرد لفقد الاتصال.
//
// **خط الزمن (والأرقام تُقرأ من المصدر لا تُكتب هنا):**
//   * 20 ثانية  → «فقد الاتصال» (حضور الحساب، لأصدقائه)
//   * 70 ثانية  → «فقد الاتصال بالغرفة» (داخل الغرفة) — ٣٫٥ نبضة تسامح
//   * 120 ثانية → «تم طرد فلان من الغرفة بسبب فقدان الاتصال» + صوت الطرد
//   * وإزالة نظام «إن لم يفتح المايك 5 دقائق يُخرَج» بكل استعلاماته.
//
// **ولماذا رُفعت ٤٠ إلى ٧٠:** النبضة كل ٢٠ ثانية، فكانت المهلة **نبضتين فقط**
// أي هامش نبضة واحدة. والفحوص أدناه تتحقّق من **العلاقات** (الهامش ≥ ٣ نبضات)
// لا من الأرقام، فلا تعود المهلة إلى هامش نبضة واحدة دون أن يسقط الاختبار.
//
// **قاعدة الاختبار:** نتحقّق من **ما كُتب فعلاً في Firestore** لا من قيمة
// الإرجاع. الطرد قد يُعيد 200 بينما لا يُكتب الحدث — وهو بالضبط شكل العطل
// الذي نمنعه: العضو يختفي من القائمة بلا سبب معلَن، فيُسمع «غادر الغرفة»
// وهو لم يغادر، بل فُقد اتصاله.
//
// **مزلق الزمن:** لا نُزوّر `Date.now`. نُقدّم `lastSeenAt` في حالة الـ DO
// بدل ذلك، فيبقى الاختبار حتمياً بلا انتظار حقيقي.

import assert from 'node:assert/strict';
import test from 'node:test';
import { readFileSync } from 'node:fs';

import {
  RoomPresenceObject,
  LOST_AFTER_MS,
  RESTORE_GRACE_MS,
  CLIENT_HEARTBEAT_MS,
  LONG_DISCONNECT_MS,
  ACTIVE_WINDOW_MS,
} from '../src/room_presence.js';
import { APPLICATION_PRESENCE_TIMEOUT_MS } from '../src/application_presence.js';
import testPrivateKey from './test_service_account_key.mjs';

const PROJECT = 'demo';
const ROOM = 'R1';
const OWNER = 'owner1';
const MEMBER = 'p2';

const ENV = {
  FIREBASE_PROJECT_ID: PROJECT,
  FIREBASE_ADMIN_SERVICE_ACCOUNT_JSON: JSON.stringify({
    client_email: 'test@example.com',
    private_key: testPrivateKey,
  }),
};

const realFetch = globalThis.fetch;

// ─────────────────────────── Firestore مُحاكى ───────────────────────────
//
// الوثائق تُخزَّن **بصيغة واحدة** (كائنات قيمة كما تُعيدها الخدمة الحقيقية)،
// ويُحترم `updateMask` كـ**دمج** لا استبدال. خلط الصيغتين أو الاستبدال
// يُسقط حقولاً غير مقنّعة (`ownerId`) فيرفض الخادم عملاً صحيحاً — وهو فخ
// صقله اختبار سابق بعد محاولتين فاشلتين.

const COLLECTIONS = new Set([
  'members',
  'messages',
  'joinRequests',
  'bannedMembers',
  'moderationStates',
  'goalballMatch',
]);

const stringValue = (value) => ({ stringValue: String(value) });
const integerValue = (value) => ({ integerValue: String(Math.trunc(value)) });
const booleanValue = (value) => ({ booleanValue: Boolean(value) });
const timestampValue = (value) => ({ timestampValue: value });
const mapValue = (fields) => ({ mapValue: { fields } });

function documentName(path) {
  return `projects/${PROJECT}/databases/(default)/documents/${path}`;
}

function pathOfName(name) {
  const marker = '/databases/(default)/documents/';
  const index = name.indexOf(marker);
  return index < 0 ? name : name.slice(index + marker.length);
}

function mockFirestore() {
  const documents = new Map();
  const commits = [];

  const put = (path, fields) => {
    documents.set(path, { name: documentName(path), fields });
  };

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
      commits.push(...writes);
      for (const write of writes) {
        if (write.delete) {
          documents.delete(pathOfName(write.delete));
          continue;
        }
        const path = pathOfName(write.update.name);
        const existing = documents.get(path)?.fields ?? {};
        const masked = write.updateMask?.fieldPaths ?? Object.keys(write.update.fields);
        const merged = { ...existing };
        for (const field of masked) {
          const top = field.split('.')[0];
          if (Object.hasOwn(write.update.fields, top)) {
            merged[top] = write.update.fields[top];
          }
        }
        documents.set(path, { name: write.update.name, fields: merged });
      }
      return jsonBody({ writeResults: [] });
    }
    if (target.includes('/documents:runQuery')) return jsonBody([]);

    const marker = '/databases/(default)/documents/';
    const index = target.indexOf(marker);
    const path = index < 0
      ? ''
      : decodeURIComponent(target.slice(index + marker.length).split('?')[0]);
    const method = (options.method || 'GET').toUpperCase();

    if (method === 'DELETE') {
      documents.delete(path);
      return jsonBody({});
    }
    if (method === 'GET') {
      if (COLLECTIONS.has(path.split('/').pop())) {
        const parent = path;
        return jsonBody({
          documents: [...documents.entries()]
            .filter(([key]) => key.split('/').slice(0, -1).join('/') === parent)
            .map(([, value]) => value),
        });
      }
      const document = documents.get(path);
      if (!document) return jsonBody({ error: 'not_found' }, 404);
      return jsonBody(document);
    }
    return jsonBody({});
  };

  return { documents, commits, put };
}

function roomFields({ ownerId, ownerDisplayName, name, privacy = 'public' }) {
  return {
    ownerId: stringValue(ownerId),
    ownerDisplayName: stringValue(ownerDisplayName),
    name: stringValue(name),
    privacy: stringValue(privacy),
    memberCount: integerValue(2),
    updatedAt: timestampValue(new Date().toISOString()),
  };
}

function memberFields({ displayName, joinedAt, status = 'connected' }) {
  return {
    displayName: stringValue(displayName),
    joinedAt: timestampValue(joinedAt),
    roomConnectionStatus: stringValue(status),
  };
}

/// **ملاءمة المخزون المُحاكى للواجهة الحقيقية:** `storage.put` في Durable
/// Objects لها صيغتان — `put(key, value)` و`put({key: value, ...})`. الدعم
/// للصيغة الأولى ليس ترفاً: `put('roomId', roomId)` مرّت على `Object.entries`
/// ففكّكت **النص** إلى محارف (`{'0':'r','1':'o',...}`)، فلم تُخزَّن قائمة
/// الأعضاء إطلاقاً وبدا كل اختبار سلوكي ناجحاً زوراً (العطل في المخزون لا
/// في المنتج — وهو نفس فخ «المخزون المُحاكى» الذي أوقعنا سابقاً).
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

  async put(key, value) {
    if (typeof key === 'string') {
      this.map.set(key, value);
      return;
    }
    for (const [entryKey, entryValue] of Object.entries(key)) {
      this.map.set(entryKey, entryValue);
    }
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

async function sendUpdate(object, payload) {
  const response = await object.fetch(
    new Request('https://room-presence.internal/update', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ roomId: ROOM, ...payload }),
    }),
  );
  return response.json();
}

function writesTo(firestore, path) {
  return firestore.commits.filter(
    (write) => write.update && pathOfName(write.update.name) === path,
  );
}

function lastRoomEvent(firestore) {
  // في v7 يعيش إعلان الإشراف على وثيقة `state/moderation` (يقرؤها الأعضاء
  // فقط)، لا على وثيقة الغرفة المكشوفة لكل مستخدم سجّل دخوله.
  const updates = writesTo(firestore, `rooms/${ROOM}/state/moderation`);
  return updates.at(-1)?.update.fields.lastModerationEvent?.mapValue?.fields ?? null;
}

test.after(() => {
  globalThis.fetch = realFetch;
});

// ─────────────────────────── 1. الأرقام ───────────────────────────

test('the presence timeline is coherent with the client heartbeat', () => {
  assert.equal(APPLICATION_PRESENCE_TIMEOUT_MS, 65 * 1000, 'حضور الحساب 65 ثانية');
  assert.ok(RESTORE_GRACE_MS > 0, 'مهلة الاستعادة موجبة');

  // **والفحص على العلاقات لا على الأرقام الجامدة.**
  //
  // كان هذا الاختبار يُثبّت ٤٠ و٩٠ حرفيًّا: فأي تعديل مشروع يكسر الاختبار، وأي
  // تعديل خاطئ يمرّ ما دام الرقم لم يُمسّ. والعلاقات هي التي تحمي السلوك، وهي
  // التي كشفت العطل: مهلة الأربعين كانت **نبضتين** أي هامش نبضة واحدة، فأُعلن
  // «فقد الاتصال» لكل من أغلق شاشته ثلاثين ثانية.
  const tolerance = LOST_AFTER_MS / CLIENT_HEARTBEAT_MS;
  assert.ok(
    tolerance >= 3,
    `هامش التسامح ${tolerance} نبضة: أقلّ من ثلاث يُعلن فقد الاتصال لكل عضو سليم عند أي تعثّر عابر`,
  );
  assert.equal(CLIENT_HEARTBEAT_MS, 30 * 1000, 'نبضة العميل المرجعية 30 ثانية');

  // العتبة تفصل «غياباً طويلاً» عن «تعثّر عابر»: أطول من نبضة، وأقصر من المهلة.
  assert.ok(
    LONG_DISCONNECT_MS > CLIENT_HEARTBEAT_MS,
    'عتبة الانقطاع الطويل يجب أن تزيد على النبضة، وإلا صُنّفت نبضة ضائعة انقطاعاً طويلاً',
  );
  assert.ok(
    LONG_DISCONNECT_MS < LOST_AFTER_MS,
    'عتبة الانقطاع الطويل داخل المهلة، وإلا لم تُقرأ أبداً',
  );

  // نافذة النشاط تشمل مهلة الاستعادة، وإلا عُدّ عضو لم يُعلَن فقده غائباً.
  assert.ok(
    ACTIVE_WINDOW_MS >= LOST_AFTER_MS + RESTORE_GRACE_MS,
    'نافذة النشاط تشمل مهلة الاستعادة',
  );
  assert.ok(
    ACTIVE_WINDOW_MS > LOST_AFTER_MS,
    'نافذة النشاط تزيد على مهلة الفقدان',
  );
});

test('the client heartbeat is at most half of every server timeout', () => {
  // القيد الحاكم: نبضة أبطأ من نصف المهلة تُنتج تذبذباً دائماً — يُعلَن
  // الانقطاع لكل مستخدم سليم في كل دورة. الأرقام تُقرأ من المصدر لا تُكتب هنا.
  const app = readFileSync(new URL('../../lib/src/app/gameplanet_app.dart', import.meta.url), 'utf8');
  const presence = readFileSync(
    new URL('../../lib/src/features/rooms/presentation/room_detail/room_detail_presence.dart', import.meta.url),
    'utf8',
  );
  const controller = readFileSync(
    new URL('../../lib/src/features/rooms/application/active_room_controller.dart', import.meta.url),
    'utf8',
  );

  const appBeat = /_applicationPresenceTimer = Timer\.periodic\(\s*const Duration\(seconds: (\d+)\)/.exec(app);
  assert.ok(appBeat, 'نبضة حضور الحساب الدورية موجودة');
  assert.ok(
    Number(appBeat[1]) * 1000 * 2 <= APPLICATION_PRESENCE_TIMEOUT_MS,
    `نبضة الحساب (${appBeat[1]}ث) يجب أن تكون ≤ نصف المهلة (${APPLICATION_PRESENCE_TIMEOUT_MS / 1000}ث)`,
  );

  const roomBeat = /_roomPresenceTimer = Timer\.periodic\(\s*const Duration\(seconds: (\d+)\)/.exec(presence);
  assert.ok(roomBeat, 'نبضة الغرفة الدورية موجودة');
  assert.ok(
    Number(roomBeat[1]) * 1000 * 2 <= LOST_AFTER_MS,
    `نبضة الغرفة (${roomBeat[1]}ث) يجب أن تكون ≤ نصف المهلة (${LOST_AFTER_MS / 1000}ث)`,
  );

  const controllerBeat = /_presenceHeartbeatTimer = Timer\.periodic\(\s*const Duration\(seconds: (\d+)\)/.exec(controller);
  assert.ok(controllerBeat, 'نبضة المتحكّم الدورية موجودة');
  assert.ok(
    Number(controllerBeat[1]) * 1000 * 2 <= LOST_AFTER_MS,
    `نبضة المتحكّم (${controllerBeat[1]}ث) يجب أن تكون ≤ نصف المهلة (${LOST_AFTER_MS / 1000}ث)`,
  );
});

// ─────────────────────────── 2. السلوك ───────────────────────────

test('a fresh member schedules the connection-loss stage, not the removal', async () => {
  const firestore = mockFirestore();
  firestore.put(`rooms/${ROOM}`, roomFields({
    ownerId: OWNER,
    ownerDisplayName: 'سعد',
    name: 'غرفة سعد',
  }));
  firestore.put(`rooms/${ROOM}/members/${MEMBER}`, memberFields({
    displayName: 'محمد',
    joinedAt: new Date().toISOString(),
  }));

  const storage = new FakeStorage();
  const before = Date.now();
  const result = await sendUpdate(new RoomPresenceObject({ storage }, ENV), {
    userId: MEMBER,
    action: 'connected',
  });

  assert.equal(result.status, 'connected');
  assert.ok(storage.alarm !== null, 'يُجدَّل موعد');
  assert.ok(
    storage.alarm - before >= LOST_AFTER_MS && storage.alarm - before <= LOST_AFTER_MS + 2000,
    'الموعد الأول عند مرحلة فقد الاتصال لا عند الطرد',
  );
});

test('at LOST_AFTER_MS the member is marked connectionLost and the next stage is scheduled', async () => {
  const firestore = mockFirestore();
  firestore.put(`rooms/${ROOM}`, roomFields({
    ownerId: OWNER,
    ownerDisplayName: 'سعد',
    name: 'غرفة سعد',
  }));
  firestore.put(`rooms/${ROOM}/members/${MEMBER}`, memberFields({
    displayName: 'محمد',
    joinedAt: new Date().toISOString(),
  }));

  const storage = new FakeStorage();
  const object = new RoomPresenceObject({ storage }, ENV);
  await sendUpdate(object, { userId: MEMBER, action: 'connected' });

  const members = storage.map.get('members');
  members[MEMBER].lastSeenAt = Date.now() - LOST_AFTER_MS - 1;
  const before = Date.now();
  await object.alarm();

  assert.equal(members[MEMBER].status, 'connectionLost', 'انتقل إلى فقد الاتصال');
  assert.ok(
    storage.alarm - before >= RESTORE_GRACE_MS && storage.alarm - before <= RESTORE_GRACE_MS + 2000,
    'الموعد التالي عند الطرد بعد مهلة الاستعادة الإضافية',
  );

  const published = writesTo(firestore, `rooms/${ROOM}/members/${MEMBER}`);
  assert.ok(published.length > 0, 'يُنشر فقد الاتصال للغرفة');
  const fields = published.at(-1).update.fields;
  assert.equal(fields.roomConnectionStatus.stringValue, 'connectionLost');
  assert.deepEqual(published.at(-1).updateMask.fieldPaths, ['roomConnectionStatus']);
});

test('at LOST_AFTER_MS + RESTORE_GRACE_MS the member is removed and the reason is announced', async () => {
  const firestore = mockFirestore();
  firestore.put(`rooms/${ROOM}`, roomFields({
    ownerId: OWNER,
    ownerDisplayName: 'سعد',
    name: 'غرفة سعد',
  }));
  firestore.put(`rooms/${ROOM}/members/${OWNER}`, memberFields({
    displayName: 'سعد',
    joinedAt: new Date(Date.now() - 600000).toISOString(),
  }));
  firestore.put(`rooms/${ROOM}/members/${MEMBER}`, memberFields({
    displayName: 'محمد',
    joinedAt: new Date(Date.now() - 500000).toISOString(),
  }));

  const storage = new FakeStorage();
  const object = new RoomPresenceObject({ storage }, ENV);
  await sendUpdate(object, { userId: MEMBER, action: 'connected' });

  // المرحلة الأولى: فقد الاتصال.
  const members = storage.map.get('members');
  members[MEMBER].lastSeenAt = Date.now() - LOST_AFTER_MS - 1;
  await object.alarm();
  // المرحلة الثانية: انقضت مهلة الاستعادة.
  members[MEMBER].lastSeenAt = Date.now() - RESTORE_GRACE_MS - 1;
  await object.alarm();

  assert.ok(!Object.hasOwn(members, MEMBER), 'العضو أُزيل من التتبّع');

  const deletes = firestore.commits.filter(
    (write) => write.delete === documentName(`rooms/${ROOM}/members/${MEMBER}`),
  );
  assert.equal(deletes.length, 1, 'وثيقة العضو تُحذف');

  const event = lastRoomEvent(firestore);
  assert.ok(event, 'وثيقة حالة الإشراف تُحدَّث بالحدث');
  assert.equal(
    event.type.stringValue,
    'memberRemovedConnectionLost',
    'النوع يحمل السبب: الطرد لفقد الاتصال',
  );
  assert.equal(event.memberId.stringValue, MEMBER);
  assert.equal(
    event.memberDisplayName.stringValue,
    'محمد',
    'الاسم يُقرأ قبل الحذف وإلا سُمع «تم طرد مستخدم»',
  );
  assert.ok(event.id.stringValue.length > 0, 'المعرّف غير فارغ');
  assert.ok(
    !/^\d{4}-\d{2}-\d{2}T/.test(event.id.stringValue),
    'المعرّف ليس ختم زمني: ختم المللي ثانية أنتج معرّفاً مكرّراً فبقي الإعلان الثاني صامتاً',
  );

  const stateUpdate = writesTo(firestore, `rooms/${ROOM}/state/moderation`).at(-1);
  assert.ok(
    stateUpdate.updateMask.fieldPaths.includes('lastModerationEvent'),
    'الحدث داخل updateMask وإلا رُفضت الكتابة بصمت',
  );
  const roomUpdate = writesTo(firestore, `rooms/${ROOM}`).at(-1);
  assert.ok(
    !roomUpdate.updateMask.fieldPaths.includes('lastModerationEvent') &&
      !roomUpdate.updateMask.fieldPaths.includes('forcedSpectatorIds'),
    'وثيقة الغرفة المكشوفة لا تحمل حقول الإشراف في v7',
  );
  assert.equal(roomUpdate.update.fields.memberCount.integerValue, '1', 'العدّاد ينقص');
});

test('a removed owner hands the room over inside the same event', async () => {
  const firestore = mockFirestore();
  firestore.put(`rooms/${ROOM}`, {
    ...roomFields({
      ownerId: OWNER,
      ownerDisplayName: 'سعد',
      name: 'غرفة سعد',
    }),
    // **قيود المالك المغادر مفعّلة قبل طرده** — وهذا ما يجب أن يسقط معه:
    // الغرفة مكتومة ومحجوبة النصّ، وفيها متفرّج مفروض. وبلا التصفير تبقى
    // هذه القيود سارية على غرفة صار لها مالك آخر، ولا يجد المالك الجديد في
    // واجهته ما يُفسّرها (أزرار الإشراف تقول «غير مفعّل» والغرفة مكتومة).
    muteAllMembers: booleanValue(true),
    blockAllText: booleanValue(true),
    forcedSpectatorIds: { arrayValue: { values: [stringValue(MEMBER)] } },
  });
  firestore.put(`rooms/${ROOM}/members/${OWNER}`, memberFields({
    displayName: 'سعد',
    joinedAt: new Date(Date.now() - 600000).toISOString(),
  }));
  firestore.put(`rooms/${ROOM}/members/${MEMBER}`, memberFields({
    displayName: 'محمد',
    joinedAt: new Date(Date.now() - 500000).toISOString(),
  }));

  const storage = new FakeStorage();
  const object = new RoomPresenceObject({ storage }, ENV);
  await sendUpdate(object, { userId: OWNER, action: 'connected' });

  const members = storage.map.get('members');
  members[OWNER].lastSeenAt = Date.now() - LOST_AFTER_MS - 1;
  await object.alarm();
  members[OWNER].lastSeenAt = Date.now() - RESTORE_GRACE_MS - 1;
  await object.alarm();

  const roomUpdate = writesTo(firestore, `rooms/${ROOM}`).at(-1);
  assert.equal(
    roomUpdate.update.fields.ownerId.stringValue,
    MEMBER,
    'الملكية تنتقل لأقدم من انضم بعد المالك',
  );

  const event = lastRoomEvent(firestore);
  // **موضع واحد لحدث واحد:** لا يمكن بثّ «طُرد سعد» و«انتقلت الملكية» معاً،
  // فالخلف يُحمَل داخل `details` ويُقال الانتقال في الجملة نفسها.
  assert.equal(event.type.stringValue, 'memberRemovedConnectionLost');
  assert.equal(event.memberId.stringValue, OWNER, 'الحدث يخصّ المالك المطرود لا الخلف');
  assert.equal(event.details.mapValue.fields.successorId.stringValue, MEMBER);
  assert.equal(event.details.mapValue.fields.successorName.stringValue, 'محمد');

  // **وقيود المالك المغادر تسقط في الكتابة نفسها.** الشرط ليس تجميلياً:
  // «كتم الجميع» و«حجب نصّ الجميع» قرارات شخصية لمالكٍ لم يعد موجوداً،
  // وقائمة المتفرجين المفروضين مثله — وهي في v7 على وثيقة الحالة لا وثيقة
  // الغرفة. والعميل يُصفّرها في `transferOwnership`، فتركها هنا يجعل النقل
  // التلقائي أقلّ من النقل اليدوي بلا سبب.
  const handedFields = roomUpdate.update.fields;
  assert.equal(handedFields.muteAllMembers?.booleanValue, false, 'كتم الجميع يسقط');
  assert.equal(handedFields.blockAllText?.booleanValue, false, 'حجب النصّ يسقط');
  const handedState = writesTo(firestore, `rooms/${ROOM}/state/moderation`).at(-1);
  assert.deepEqual(
    // **بلا `?? []`:** الغياب كان يمرّ كقائمة فارغة، فتمرّ الحالة على كود
    // لا يُصفّر شيئاً — وهو النمط نفسه الذي يُنتج «اختباراً أخضر وعطلاً حياً».
    handedState?.update.fields.forcedSpectatorIds?.arrayValue?.values,
    [],
    'وقائمة المتفرجين المفروضين تُفرَّغ على وثيقة الحالة',
  );
});

test('an owner alone loses the room instead of leaving a ghost', async () => {
  const firestore = mockFirestore();
  firestore.put(`rooms/${ROOM}`, roomFields({
    ownerId: OWNER,
    ownerDisplayName: 'سعد',
    name: 'غرفة سعد',
  }));
  firestore.put(`rooms/${ROOM}/members/${OWNER}`, memberFields({
    displayName: 'سعد',
    joinedAt: new Date(Date.now() - 600000).toISOString(),
  }));

  const storage = new FakeStorage();
  const object = new RoomPresenceObject({ storage }, ENV);
  await sendUpdate(object, { userId: OWNER, action: 'connected' });

  const members = storage.map.get('members');
  members[OWNER].lastSeenAt = Date.now() - LOST_AFTER_MS - 1;
  await object.alarm();
  members[OWNER].lastSeenAt = Date.now() - RESTORE_GRACE_MS - 1;
  await object.alarm();

  assert.ok(
    firestore.commits.some((write) => write.delete === documentName(`rooms/${ROOM}`)),
    'غرفة بلا بشر تُحذف ولا تبقى معلّقة بمالك غائب',
  );
});

// ─────────────────────────── 3. إزالة نظام المايك ───────────────────────────

/// نُجرّد التعليقات قبل فحص الغياب: الشرح **يجب** أن يسمّي ما أُزيل (وإلا
/// صار انحداراً صامتاً لا يفهمه قارئ لاحق)، فالفحص على الشيفرة وحدها.
function stripComments(source) {
  return source
    .replace(/\/\*[\s\S]*?\*\//g, '')
    .split('\n')
    .filter((line) => !line.trimStart().startsWith('//'))
    .join('\n');
}

test('the microphone-inactivity removal system is gone with all its queries', () => {
  const presence = stripComments(
    readFileSync(new URL('../src/room_presence.js', import.meta.url), 'utf8'),
  );
  const index = stripComments(
    readFileSync(new URL('../src/index.js', import.meta.url), 'utf8'),
  );

  for (const removed of [
    'VOICE_INACTIVE_GRACE_MS',
    'voiceDisconnectedSince',
    'inVoice',
  ]) {
    assert.ok(!presence.includes(removed), `${removed} يجب أن يختفي من room_presence.js`);
  }
  assert.ok(!index.includes('inVoice'), 'inVoice يجب أن يختفي من الموجّه');
  assert.ok(
    !/inVoice/.test(readFileSync(
      new URL('../../lib/src/core/rooms/room_presence_client.dart', import.meta.url),
      'utf8',
    )),
    'inVoice يجب أن يختفي من عميل الحضور',
  );
  assert.ok(
    presence.includes('memberRemovedConnectionLost'),
    'وإلا أُزيل النظام بلا تعويضه بإعلان السبب',
  );
});

// ─────────────────────────── 4. عقد العميل ───────────────────────────

test('the client knows the event, plays the kick sound and speaks four languages', () => {
  const room = readFileSync(new URL('../../lib/src/shared/models/room.dart', import.meta.url), 'utf8');
  const controller = readFileSync(
    new URL('../../lib/src/features/rooms/application/active_room_controller.dart', import.meta.url),
    'utf8',
  );

  assert.ok(
    /enum RoomModerationEventType[\s\S]*?memberRemovedConnectionLost/.test(room),
    'النوع مُدرَج في التعداد الذي يقرأه العميل',
  );
  assert.ok(
    /memberRemovedConnectionLost\s*=>\s*AppSound\.roomMemberKicked/.test(controller),
    'صوت الطرد مرتبط بالنوع الجديد',
  );
  assert.ok(
    /_connectionLossRemovalAnnouncement/.test(controller),
    'نصّ الإعلان يُبنى في دالة مستقلة',
  );
  assert.ok(
    /RoomModerationEventType\.memberRemovedConnectionLost/.test(controller),
    'الفرع موجود في مفتاح الإعلان',
  );

  // **اللغات الأربع:** المفتاح العربي مصدره الشيفرة، ويجب أن يقابله نصّ في
  // المعاجم الثلاثة — وإلا سقط الإعلان إلى العربية لغير الناطقين بها.
  const keys = [
    'تم طرد {name} من الغرفة بسبب فقدان الاتصال.',
    'تم طردك من الغرفة بسبب فقدان الاتصال.',
    'تم طرد {name} من الغرفة بسبب فقدان الاتصال، وانتقلت ملكية الغرفة إلى {successor}.',
    'تم طردك من الغرفة بسبب فقدان الاتصال، وانتقلت ملكية الغرفة إليك.',
  ];
  const catalogs = {
    english: readFileSync(new URL('../../lib/src/core/l10n/strings/english.dart', import.meta.url), 'utf8'),
    french: readFileSync(new URL('../../lib/src/core/l10n/strings/french.dart', import.meta.url), 'utf8'),
    spanish: readFileSync(new URL('../../lib/src/core/l10n/strings/spanish.dart', import.meta.url), 'utf8'),
  };
  const registry = readFileSync(new URL('../../lib/src/core/l10n/app_strings.dart', import.meta.url), 'utf8');

  for (const [language, source] of Object.entries(catalogs)) {
    for (const key of keys) {
      assert.ok(source.includes(`'${key}':`), `${language} ينقصه المفتاح: ${key}`);
    }
    assert.ok(
      !source.includes('عدم النشاط'),
      `${language} ما زال يحمل نصوص نظام المايك المُزال`,
    );
  }
  for (const spread of [
    'englishConnectionLossRemoval',
    'frenchConnectionLossRemoval',
    'spanishConnectionLossRemoval',
  ]) {
    assert.ok(registry.includes(`...${spread}`), `${spread} غير مُسجَّل في المعجم`);
  }
});
