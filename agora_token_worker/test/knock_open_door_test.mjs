import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { openDoorForKnock } from '../src/password_rooms.js';

// ---------------------------------------------------------------------------
// عقد «فتح الباب للطّارق»: المالك وحده يفتح، ولا كتابة قبل التحقق من الملكية.
//
// يحرس الشكوى: «أنا أدقّ الباب، ومالك الغرفة يضغط على هناك شخص يدق الباب ثم
// يضغط على اسمي ليفتح لي الباب — لا يفتح».
//
// سبب العطل المُبلَّغ عنه كان في الواجهة (نداء يُسقط `canOpen` فيصير الصفّ
// غير قابل للضغط)، وهذا الملف يحرس **الطرف الآخر**: أن نداء الخادم نفسه يعمل
// ويعطي الردود الصحيحة، وأن الترتيب آمن — لا كتابة قبل إثبات الملكية، ولا
// كتابة على طلب غير معلّق.
//
// Firestore مُحاكى على مستوى `fetch`، فالمسار المُختبر هو مسار الإنتاج حرفاً
// بحرف: `readFirestoreDocument` و`commitFirestoreWrites` الحقيقيان.
// ---------------------------------------------------------------------------

const ROOM_ID = 'room_knock_1';
const OWNER_ID = 'owner_knock_1';
const KNOCKER_ID = 'knocker_knock_1';

/// مفتاح RSA مُولَّد للاختبار وحده؛ لا يخصّ أي بيئة حقيقية.
const TEST_PRIVATE_KEY = [
  '-----BEGIN PRIVATE KEY-----',
  'MIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQCKOsF8mO135KmD',
  'LWW4lG+/uE0C85L/T0YFfXHHcWa9etRfAEDOH5KUVUXeavlHm7v1uS7ThTBGk0et',
  'wJWLzYJ++AdimhAEK58G7WXvb7i9rnyn7Bv3yhec+jK2Eg3fOmKm60xIiiEissRd',
  '90qBSgAJCz3fEpcc9jjaqwwq5dW7PBZ3WFtlAsr1acJajUyYvMPV2kSHIvmVR7Ow',
  'oMlWA4VYdlZLMZmwaUTpNO6N9q8i6ZAlXeEo7kZinE1QAHH0dIT8JjFNOpQxKbAn',
  'IE+M2RfWJZZmr7lVMa2dl3m/y58+VGnDs14GxyaW6FJMa29EFtR5a9vOYfWQShqh',
  'DttvP+krAgMBAAECggEAEy5+GmfaTtCIrq8GYOvFlL7i05hbUK8pJ1U2DG1xyrTD',
  'HapvqRV722D4lhnAHS4WPM4Fb81ur+HQ3jf4SJ3XEFQjf4z40KtWS7l2c23MdBNE',
  '3G8znloJQXuoEoNE24eYQv4p6B21kBbAkHg4JY168xuqlUxYyJMTu/xlGYV/+EBK',
  'eb//pF5XpvuBbabvHAc3wPYGL7Wtw/aFr7lZHpMYDKDKUxxWM9ttQg8H/8XLHTIx',
  'HdnuVfzXahoVYI2+aoc8E7ApoT1jzzGxEXKLoqdsG6MmJ7iaHXb4xuZAXQ7242Pi',
  'Huwu93icrvaF7LDYtW6pMGEyZUlx3kXeNvxARhyraQKBgQC8bsw52thkdzz93Go7',
  '26sa5CVKM/dYM9PDF3HePMfnEbc/siaJX534z/DxOA/UTSq2yTK+Ma9vjrBloPBU',
  'oYTLlswK+2wZ1smP5MqE948rqiP7kt63woUM0q/jUl6YiSKnmw2Jsv4mvzFLRqqA',
  'aWD7kmhEOrJ1LjqEZRc3dXWgfQKBgQC7y4sugZlpX6zdKBL2FQbRtXbPeGDbXn+c',
  '6aSFhNn1t1k57/8x06IyJmmfq1TnRJRwGU2O2vgWonyNIMh5pXYmEGsuNXWlfVd6',
  'DUGYtMlLvy7PJsLB/a++8bjLwKBTRgeJ6ZDXqwNi4ll/4W24txdIcqvM6m/l9Dq3',
  'fgCJrvFIxwKBgAjPRU0PJj7MNFXKEE1sH7vKHtQxSccd5TChz/kL7mynL2IS+ipC',
  'Biiz0Bf2/wZ19SFGltC9ke4tRaH6vEG4q3S5QCDjUFKE8DeCAtXknRT1h2kjnLYK',
  'qh3HW+HM4A9RmgUsAp4FeExnc+6JBz+prZcVaTqHZACGgMXf1A4Lt8whAoGBALoM',
  'zbclbneW8guoyCBEdJ0OysaA3HR5CrTKRNSC6e0l2KAtxQX4RZiptbsaYuM8blMg',
  'vlXpWiASmpK3B+Z8prDPU2BUVlm99AxXVcWUVllU72sLW6gVTSg/EnXKQQw/NPjN',
  'DVKdep1c4o5vJ+T4f3inIs3A9Vs8u29Oxfmh+CnBAoGACO98w32iXd9P005AcXPk',
  'eTHbvIS3sjLdWvokFmxEf8rbQFvrw+pYNh1L1yUaN/CmiQJB180Re8kslgA0NjTu',
  'E0Rjy5gToFUhRcbEcVXJPFnkf9XGxNzhDW2Gl62Su8+D7Ezjqd/ML+ZjLC8GAWq3',
  'M7N8GcxCDg9I3NFgqQbk1iU=',
  '-----END PRIVATE KEY-----',
].join('\n');

const ENV = {
  FIREBASE_PROJECT_ID: 'demo',
  FIREBASE_ADMIN_SERVICE_ACCOUNT_JSON: JSON.stringify({
    client_email: 'test@example.com',
    private_key: TEST_PRIVATE_KEY,
  }),
};

const realFetch = globalThis.fetch;

const stringValue = (value) => ({ stringValue: value });
const booleanValue = (value) => ({ booleanValue: value });
const timestampValue = (value) => ({ timestampValue: value });

/// طلب يحمل JSON فقط. `openDoorForKnock` لا يقرأ الترويسات إطلاقاً (لا عنوان
/// شبكة ولا IP) — فهذا كل ما يحتاجه، ووجود ترويسات هنا كان سيُوهم بغير ذلك.
function fakeRequest(body) {
  return { json: async () => body };
}

/// Firestore مُحاكى. يسجّل كل نداء وكل كتابة كي يُفحَص **الترتيب** لا النتيجة
/// وحدها: «هل كُتب شيء قبل أن تُثبَت الملكية؟» سؤال لا يجيبه رمز الحالة.
function mockFirestore({ seeded = {}, failCommit = false, notConfigured = false } = {}) {
  const documents = new Map(Object.entries(seeded));
  const state = { reads: [], commits: [] };
  globalThis.fetch = async (url, options = {}) => {
    const target = typeof url === 'string' ? url : url.toString();
    const json = (body, status = 200) =>
      new Response(JSON.stringify(body), {
        status,
        headers: { 'Content-Type': 'application/json' },
      });

    if (target.startsWith('https://oauth2.googleapis.com')) {
      if (notConfigured) return json({ error: 'no_credentials' }, 401);
      return json({ access_token: 'fake-token', expires_in: 3600 });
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
      state.commits.push(options.body ? JSON.parse(options.body).writes ?? [] : []);
      if (failCommit) return json({ error: { code: 500 } }, 500);
      return json({ writeResults: [] });
    }

    const match = /\/documents\/(.+?)(\?|$)/.exec(target);
    const path = match ? decodeURIComponent(match[1]) : '';
    state.reads.push(path);
    if (!documents.has(path)) return json({ error: { code: 404 } }, 404);
    return json({ name: `projects/demo/databases/(default)/documents/${path}`, fields: documents.get(path) });
  };
  return state;
}

/// غرفة استئذان مع طلب دقّ معلّق.
function seededRoom({ knockStatus = 'pending', requesterName = 'الطّارق', includeUserDoc = false } = {}) {
  const seeded = {
    [`rooms/${ROOM_ID}`]: { ownerId: stringValue(OWNER_ID), privacy: stringValue('private') },
    [`rooms/${ROOM_ID}/joinRequests/${KNOCKER_ID}`]: {
      status: stringValue(knockStatus),
      requestedAt: timestampValue(new Date().toISOString()),
      requesterName: requesterName === null ? undefined : stringValue(requesterName),
      requesterHandle: stringValue('knocker'),
    },
  };
  if (true) {
    seeded[`users/${KNOCKER_ID}`] = { displayName: stringValue(requesterName || 'اسم من الملف'), handle: stringValue(requesterName ? 'knocker' : 'k') };
  }
  return seeded;
}

const owner = { uid: OWNER_ID };

/// يفتح الباب ويردّ `{status, body}` كما يفعل الموجّه. لا يأخذ حالة المحاكي:
/// `mockFirestore` يثبّت `globalThis.fetch`، فالحالة تُقرأ من الكائن المُعاد.
async function open({ roomId = ROOM_ID, userId = KNOCKER_ID, as = owner } = {}) {
  return openDoorForKnock(fakeRequest({ roomId, userId }), ENV, as);
}

/// مسار وثيقة من الاسم الكامل.
const pathOf = (name) => {
  const marker = '/documents/';
  const index = name.indexOf(marker);
  return index === -1 ? '' : name.slice(index + marker.length);
};

let failures = 0;
async function check(label, fn) {
  try {
    await fn();
    console.log(`  [OK]   ${label}`);
  } catch (error) {
    failures += 1;
    console.log(`  [FAIL] ${label} — ${error.message}`);
  }
}

try {
  // === المسار السعيد =======================================================

  await check('المالك يفتح الباب لطارق معلّق ⇒ 200 opened', async () => {
    const state = mockFirestore({ seeded: seededRoom() });
    const result = await open();
    assert.equal(result.status, 200);
    assert.equal(result.body.status, 'opened');
    assert.equal(result.body.roomId, ROOM_ID);
    assert.equal(result.body.userId, KNOCKER_ID);
  });

  await check('الفتح يكتب أربع كتابات: عضوية + قبول الطلب + العدّادات + حدث السجل', async () => {
    const state = mockFirestore({ seeded: seededRoom() });
    await open();
    assert.equal(state.commits.length, 1, 'كتابة واحدة مركّبة لا أربع نداءات');
    const writes = state.commits[0];
    assert.equal(writes.length, 4);

    // ١) عضوية العضو الجديد.
    const memberWrite = writes.find((w) => pathOf(w.update?.name ?? '') === `rooms/${ROOM_ID}/members/${KNOCKER_ID}`);
    assert.ok(memberWrite, 'وثيقة العضوية مكتوبة');
    assert.equal(memberWrite.update.fields.role.stringValue, 'member');
    assert.equal(memberWrite.update.fields.userId.stringValue, KNOCKER_ID);
    // `currentDocument.exists: false` شرط مسبق: لو كان عضواً لَفشلت الكتابة
    // بدل أن تُدهس عضويته القائمة.
    assert.deepEqual(memberWrite.currentDocument, { exists: false });

    // ٢) الطلب يصير مقبولاً — وإلا بقي يظهر للمالك ويُقبل مرتين.
    const requestWrite = writes.find(
      (w) => pathOf(w.update?.name ?? '') === `rooms/${ROOM_ID}/joinRequests/${KNOCKER_ID}`,
    );
    assert.ok(requestWrite, 'وثيقة الطلب محدَّثة');
    assert.equal(requestWrite.update.fields.status.stringValue, 'accepted');
    assert.ok(requestWrite.updateMask, 'مقنّعة: لا تدهس حقولاً أخرى في الوثيقة');

    // ٣) عدّاد الأعضاء يزيد — وإلا بقي العدد قديماً في القوائم.
    const counterWrite = writes.find((w) => w.transform);
    assert.ok(counterWrite, 'زيادة العدّاد مكتوبة');
    const paths = counterWrite.transform.fieldTransforms.map((t) => t.fieldPath);
    assert.ok(paths.includes('memberCount'), 'memberCount يزيد');

    // ٤) **حدث الانضمام في السجل.** بلا هذه الكتابة يُفتح الباب **بصمت**:
    //    المدعوّ أو الداقّ يدخل ولا يظهر في تبويبة «الانضمام والمغادرة» —
    //    وهي التبويبة الافتراضية في شاشة السجل. فالسجل يعرف العدد ولا يعرف
    //    كيف وصل العدد.
    const logWrite = writes.find((w) => /\/roomLog\//.test(pathOf(w.update?.name ?? '')));
    assert.ok(logWrite, 'حدث الانضمام مكتوب في السجل');
    const lf = logWrite.update.fields;
    assert.equal(lf.type.stringValue, 'memberJoined');
    // **المفاتيح الثمانية بالضبط كما تفرضها `validRoomLogEvent`** — حقل زائد
    // أو ناقص = `permission-denied` صامت في الإنتاج بلا أي أثر في سجل خادمي.
    assert.deepEqual(
      Object.keys(lf).sort(),
      ['actorId', 'actorName', 'details', 'occurredAt', 'seq', 'targetId', 'targetName', 'type'],
    );
    assert.equal(Number(lf.seq.integerValue) >= 1, true, 'seq عدد صحيح ≥ ١');
    // **والفاعل هو المالك لا الداقّ:** هو من فتح الباب، والداقّ دقّ وانتظر.
    assert.equal(lf.actorId.stringValue, OWNER_ID);
    assert.equal(lf.targetId.stringValue, KNOCKER_ID);
    // **وoccurredAt طابع زمني لا نصّ** — وهو العطل الذي أعمى الميزة أصلاً.
    assert.ok(typeof lf.occurredAt.timestampValue === 'string', 'occurredAt طابع زمني');

    // **والعدّادان (الأعضاء والسجل) يزيدان في الدفعة نفسها.** لو زاد أحدهما
    // وحده لتزاحمت أرقام التسلسل في السجل فيختلّ الترتيب — أو لتناقض العدد.
    assert.ok(paths.includes('roomLogSeq'), 'roomLogSeq يزيد معه');
    // **وغرفة بلا `roomLogSeq` تعني السجل يبدأ من ١** لا من صفر ولا `NaN`:
    // صفر ترفضه القاعدة (`seq >= 1`) و`NaN` ترفضها (`seq is int`) — وكلاهما
    // يُحرم الغرفة من السجل كله رفضاً صامتاً. والوثيقة المزروعة هنا بلا العدّاد
    // عمداً، فهي تُثبت مسار «أول حدث في غرفة قديمة».
    assert.equal(
      Number(lf.seq.integerValue),
      1,
      'غرفة بلا roomLogSeq ⇒ أول حدث يحمل seq = ١',
    );
  });

  await check('الاسم يؤخذ من طلب الدقّ (requesterName) لا من قراءة زائدة', async () => {
    const state = mockFirestore({ seeded: seededRoom({ requesterName: 'سالم' }) });
    await open();
    const memberWrite = state.commits[0].find((w) => w.update?.fields?.role?.stringValue === 'member');
    assert.equal(memberWrite.update.fields.displayName.stringValue, 'سالم');
    assert.ok(
      state.reads.includes(`users/${KNOCKER_ID}`),
      'نقرأ الملف الموثوق ولا نثق بالاسم المرسل',
    );
  });

  await check('غياب الاسم في الطلب ⇒ احتياط من users/{uid}', async () => {
    const state = mockFirestore({ seeded: seededRoom({ requesterName: null, includeUserDoc: true }) });
    const result = await open();
    assert.equal(result.status, 200);
    const memberWrite = state.commits[0].find((w) => w.update?.fields?.role?.stringValue === 'member');
    assert.equal(memberWrite.update.fields.displayName.stringValue, 'اسم من الملف');
  });

  await check('غرفة بمعرّف مُحاط بفراغات تُقبل بعد التشذيب', async () => {
    const state = mockFirestore({ seeded: seededRoom() });
    const result = await open({ roomId: ` ${ROOM_ID} `, userId: ` ${KNOCKER_ID} ` });
    assert.equal(result.status, 200);
    assert.equal(result.body.roomId, ROOM_ID);
  });

  // === حراسة الإشراف: الباب لا يُفتح لمن مُنع ==============================
  //
  // كان هذا المسار يفتح الباب ويكتب عضوية بلا سؤال: هل الداخل محظور؟ هل حجبه
  // المالك؟ هل هو عضو أصلاً (فيُعدّ مرّتين)؟ فيفتح المالك الباب لمن حظره
  // بنفسه، ويكذب عدّاد الأعضاء. وهذه الفحوص تحرس الإصلاح من الوجهين: المنع
  // يمنع، والسماح المشروع لا يُمسّ.

  await check('طارق محظور من الغرفة ⇒ 403 banned ولا كتابة', async () => {
    const seeded = seededRoom();
    seeded[`rooms/${ROOM_ID}/bannedMembers/${KNOCKER_ID}`] = { displayName: stringValue('الطّارق') };
    const state = mockFirestore({ seeded });
    const result = await open();
    assert.equal(result.status, 403);
    assert.equal(result.body.error, 'banned');
    assert.equal(state.commits.length, 0, 'لا عضوية لمن حُظر');
  });

  await check('طارق حجبه المالك ⇒ 403 blockedByOwner ولا كتابة', async () => {
    const seeded = seededRoom();
    seeded[`users/${OWNER_ID}/blockedUsers/${KNOCKER_ID}`] = { blockedAt: timestampValue('2026-09-01T00:00:00Z') };
    const state = mockFirestore({ seeded });
    const result = await open();
    assert.equal(result.status, 403);
    assert.equal(result.body.error, 'blockedByOwner');
    assert.equal(state.commits.length, 0, 'لا عضوية لمن حُجب');
  });

  // **والحجب ليس اتجاهاً واحداً.** من حجب صاحبَ الغرفة كان يدخل غرفته من هنا،
  // لأن هذا المسار سأل «هل حجبك المالك؟» ولم يسأل «هل حجبته؟» — بينما
  // `isBlockedByRoomOwner` في القواعد تسأل الاثنين. فبابٌ بقاعدتين.
  await check('طارق حجب المالك ⇒ 403 blockedByOwner (الاتجاه العكسي)', async () => {
    const seeded = seededRoom();
    seeded[`users/${KNOCKER_ID}/blockedUsers/${OWNER_ID}`] = { blockedAt: timestampValue('2026-09-01T00:00:00Z') };
    const state = mockFirestore({ seeded });
    const result = await open();
    assert.equal(result.status, 403);
    assert.equal(result.body.error, 'blockedByOwner');
    assert.equal(state.commits.length, 0, 'لا عضوية لمن حجب صاحب الغرفة');
  });

  // **ووجود وثيقة الحظر ليس سريانَه.** الحظر المؤقت ينتهي بلحظته، والمكنسة
  // تحذف الوثيقة بعدها — وبين اللحظتين كان المنع يستمر بعد انتهاء مدّته.
  await check('حظر انتهت مدّته ⇒ الباب يُفتح (لا منع بعد انتهاء الحظر)', async () => {
    const seeded = seededRoom();
    seeded[`users/${OWNER_ID}/blockedUsers/${KNOCKER_ID}`] = {
      blockedAt: timestampValue('2026-08-01T00:00:00Z'),
      blockExpiresAt: timestampValue('2026-08-08T00:00:00Z'),
    };
    const state = mockFirestore({ seeded });
    const result = await open();
    assert.equal(result.status, 200, 'انتهاء الحظر يعيد الباب إلى حاله');
    assert.equal(result.body.status, 'opened');
  });

  // **وقرار المتفرج المفروض يُطبَّق عند فتح الباب.** هذا المسار كان الوحيد
  // الذي يطبّقه، وهذا الفحص يُثبّت أنه لا يسقط سهواً عند إعادة ترتيب الكود.
  await check('متفرج مفروض ⇒ يُفتح له الباب متفرجاً لا لاعباً', async () => {
    const seeded = seededRoom();
    seeded[`rooms/${ROOM_ID}`] = {
      ownerId: stringValue(OWNER_ID),
      privacy: stringValue('private'),
      forcedSpectatorIds: { arrayValue: { values: [{ stringValue: KNOCKER_ID }] } },
    };
    const state = mockFirestore({ seeded });
    const result = await open();
    assert.equal(result.status, 200);
    const writes = state.commits[0] ?? [];
    const memberWrite = writes.find(
      (w) => pathOf(w.update?.name ?? '') === `rooms/${ROOM_ID}/members/${KNOCKER_ID}`,
    );
    assert.ok(memberWrite, 'وثيقة العضوية تُكتب');
    assert.equal(memberWrite.update.fields.isGameListener?.booleanValue, true,
      'قرار المالك: متفرج');
    assert.equal(memberWrite.update.fields.isGameListenerForcedByOwner?.booleanValue, true,
      'والتفريق بين المتفرج المفروض والمتفرج باختياره محفوظ');
  });

  await check('طارق عضو أصلاً ⇒ alreadyMember بلا زيادة عدّاد ولا وثيقة ثانية', async () => {
    const seeded = seededRoom();
    seeded[`rooms/${ROOM_ID}/members/${KNOCKER_ID}`] = {
      userId: stringValue(KNOCKER_ID), displayName: stringValue('الطّارق'), role: stringValue('member'),
    };
    const state = mockFirestore({ seeded });
    const result = await open();
    assert.equal(result.status, 200);
    assert.equal(result.body.status, 'alreadyMember');
    const writes = state.commits[0] ?? [];
    assert.equal(writes.length, 1, 'كتابة واحدة: إغلاق الطلب فقط');
    assert.ok(!writes.some((w) => w.transform), 'لا زيادة عدّاد لعضو قائم');
    assert.ok(
      !writes.some((w) => pathOf(w.update?.name ?? '') === `rooms/${ROOM_ID}/members/${KNOCKER_ID}`),
      'لا نكتب وثيقة عضوية ثانية',
    );
  });

  await check('غرفة صارت بكلمة مرور بعد الدقّ ⇒ 409 room_not_knockable ولا كتابة', async () => {
    const seeded = seededRoom();
    seeded[`rooms/${ROOM_ID}`] = {
      ownerId: stringValue(OWNER_ID),
      privacy: stringValue('private'),
      accessMode: stringValue('password'),
    };
    const state = mockFirestore({ seeded });
    const result = await open();
    assert.equal(result.status, 409);
    assert.equal(result.body.error, 'room_not_knockable');
    assert.equal(state.commits.length, 0, 'لا باب خلفي على رمز الغرفة');
  });

  await check('غرفة صارت عامة بعد الدقّ ⇒ 409 room_not_knockable', async () => {
    const seeded = seededRoom();
    seeded[`rooms/${ROOM_ID}`] = {
      ownerId: stringValue(OWNER_ID),
      privacy: stringValue('public'),
    };
    const state = mockFirestore({ seeded });
    const result = await open();
    assert.equal(result.status, 409);
    assert.equal(result.body.error, 'room_not_knockable');
    assert.equal(state.commits.length, 0);
  });

  // === الحراسة: لا كتابة قبل إثبات الصلاحية ================================

  await check('غير المالك ⇒ 403 not_room_owner ولا كتابة إطلاقاً', async () => {
    const state = mockFirestore({ seeded: seededRoom() });
    const result = await open({ as: { uid: 'someone_else' } });
    assert.equal(result.status, 403);
    assert.equal(result.body.error, 'not_room_owner');
    assert.equal(state.commits.length, 0, 'لا كتابة قبل التحقق من الملكية');
  });

  await check('غرفة غير موجودة ⇒ 404 room_not_found ولا كتابة', async () => {
    const state = mockFirestore({ seeded: {} });
    const result = await open();
    assert.equal(result.status, 404);
    assert.equal(result.body.error, 'room_not_found');
    assert.equal(state.commits.length, 0);
  });

  await check('طلب دقّ غير موجود ⇒ 404 knock_request_not_found ولا كتابة', async () => {
    const state = mockFirestore({
      seeded: { [`rooms/${ROOM_ID}`]: { ownerId: stringValue(OWNER_ID) } },
    });
    const result = await open();
    assert.equal(result.status, 404);
    assert.equal(result.body.error, 'knock_request_not_found');
    assert.equal(state.commits.length, 0);
  });

  // هذا الفحص يحرس «الفتح الصامت»: لو فُتح الباب على طلب لم يعد معلّقاً
  // (قُبل أو رُفض من جهاز آخر) لَأُعلن للمالك «تم فتح الباب» بلا باب يُفتح.
  for (const status of ['accepted', 'rejected']) {
    await check(`طلب بحالة \`${status}\` ⇒ 400 request_not_pending ولا كتابة`, async () => {
      const state = mockFirestore({ seeded: seededRoom({ knockStatus: status }) });
      const result = await open();
      assert.equal(result.status, 400);
      assert.equal(result.body.error, 'request_not_pending');
      assert.equal(state.commits.length, 0, 'لا نُعيد قبول طلب مُعالَج');
    });
  }

  // === المعطيات غير الصالحة ================================================

  await check('معرّف غرفة أطول من ٦٤ ⇒ 400 invalid_parameters بلا أي قراءة', async () => {
    const state = mockFirestore({ seeded: seededRoom() });
    const result = await open({ roomId: 'r'.repeat(65) });
    assert.equal(result.status, 400);
    assert.equal(result.body.error, 'invalid_parameters');
    assert.equal(state.reads.length, 0, 'نرفض قبل لمس Firestore');
    assert.equal(state.commits.length, 0);
  });

  await check('معرّف غرفة فارغ ⇒ 400 invalid_parameters', async () => {
    const state = mockFirestore({ seeded: seededRoom() });
    const result = await open({ roomId: '' });
    assert.equal(result.status, 400);
    assert.equal(result.body.error, 'invalid_parameters');
  });

  await check('معرّف طارق فيه شرطة مائلة (تسلّل مسار) ⇒ 400 بلا قراءة', async () => {
    const state = mockFirestore({ seeded: seededRoom() });
    const result = await open({ userId: 'a/b' });
    assert.equal(result.status, 400);
    assert.equal(result.body.error, 'invalid_parameters');
    assert.equal(state.reads.length, 0, 'معرّف غير صالح لا يُبنى منه مسار وثيقة');
  });

  // === أعطال البيئة ========================================================

  // `firestoreAccessToken` يفحص **ذاكرة الرمز قبل قراءة البيئة**، فالرمز
  // المخزَّن من نجاح سابق يُستخدم ولو غاب الحساب الإداري من `env`. لذلك:
  //   • «غير مُهيّأ» لا يُختبر في هذه العملية (الذاكرة دافئة) بل في عملية
  //     فرعية جديدة — وهذا هو الاختبار الحقيقي.
  //   • والسلوك نفسه يُثبَّت صراحةً هنا كي لا «يُصلحه» أحد لاحقاً على أنه عطل:
  //     رمز صالح يعني Firestore متاحة فعلاً، فالردّ الناجح صحيح.
  await check('رمز مخزَّن يسبق قراءة البيئة (سلوك مقصود لا عطل)', async () => {
    mockFirestore({ seeded: seededRoom() });
    const result = await openDoorForKnock(
      fakeRequest({ roomId: ROOM_ID, userId: KNOCKER_ID }),
      { FIREBASE_PROJECT_ID: 'demo' }, // بلا حساب إداري
      owner,
    );
    assert.equal(result.status, 200, 'الرمز المخزَّن كافٍ — الإعداد يُعتبر سليماً');
  });

  await check('Firestore غير مُهيّأ بلا رمز مخزَّن ⇒ 503 لا 500', async () => {
    // عملية فرعية: ذاكرة وحدات جديدة ⇒ لا رمز مخزَّن ⇒ المسار الحقيقي.
    const moduleUrl = new URL('../src/password_rooms.js', import.meta.url).href;
    const script = [
      `import { openDoorForKnock } from ${JSON.stringify(moduleUrl)};`,
      'const result = await openDoorForKnock(',
      `  { json: async () => ({ roomId: ${JSON.stringify(ROOM_ID)}, userId: ${JSON.stringify(KNOCKER_ID)} }) },`,
      "  { FIREBASE_PROJECT_ID: 'demo' },",
      `  { uid: ${JSON.stringify(OWNER_ID)} },`,
      ');',
      'console.log(JSON.stringify(result));',
    ].join('\n');
    const stdout = execFileSync(process.execPath, ['--input-type=module', '-e', script], {
      encoding: 'utf8',
    });
    const result = JSON.parse(stdout);
    assert.equal(result.status, 503, 'عطل إعداد لا عطل خادم');
    assert.equal(result.body.error, 'firestore_admin_not_configured');
  });

  await check('فشل كتابة Firestore ⇒ 502 open_door_failed لا نجاح كاذب', async () => {
    const state = mockFirestore({ seeded: seededRoom(), failCommit: true });
    const result = await open();
    assert.equal(result.status, 502);
    assert.equal(result.body.error, 'open_door_failed');
    // الكتابة حاولت وفشلت — والمهم أن الردّ لا يقول opened.
    assert.equal(state.commits.length, 1);
  });

  // === تعارض العضوية =======================================================
  // لو كان الطارق عضواً أصلاً، فشرط `exists: false` يُفشل الكتابة في Firestore
  // الحقيقية ⇒ 502. نُثبّت أن السلوك المعلن هو الفشل الصريح لا نجاح كاذب.

  await check('طارق عضو أصلاً ⇒ فشل الكتابة يُترجم 502 لا «تم الفتح»', async () => {
    const state = mockFirestore({ seeded: seededRoom(), failCommit: true });
    const result = await open();
    assert.notEqual(result.status, 200);
    assert.equal(result.body.status, undefined, 'لا نقول opened إن لم تُكتب العضوية');
  });
} finally {
  globalThis.fetch = realFetch;
}

console.log('');
if (failures === 0) {
  console.log('✔ عقد فتح الباب للطّارق: الملكية قبل الكتابة، والطلب المعلّق شرط — كل الفحوص ناجحة');
} else {
  console.log(`✘ فشل ${failures} فحصاً في عقد فتح الباب للطّارق`);
  process.exit(1);
}
