import assert from 'node:assert/strict';
import {
  ATTEMPT_WINDOW_MS,
  MAX_FAILED_ATTEMPTS,
  MAX_ROOM_FAILED_ATTEMPTS,
  RoomPasswordGuardObject,
  passwordJoinDecision,
} from '../src/password_rooms.js';

// ---------------------------------------------------------------------------
// عقد محاولات كلمة المرور: ثلاث محاولات لكل مستخدم كل ثماني دقائق، وسقف
// ثلاثين محاولة فاشلة للغرفة كاملة (صمّام أمان لا حدّ استعمال).
//
// الوعد المعلن للاعب في الواجهة («بلغت الحد الأقصى: ثلاث محاولات خلال ثماني
// دقائق») يجب أن يطابق أرقام الحرّاس حرفاً برقم.
//
// المعمار: **حارسان مستقلان لكل غرفة** —
//   `room:{id}`   → **موضع السرّ وحده**: يتحقق من الكلمة، ويحمل سقف الغرفة
//                   (٣٠/٨د) ومفتاح حظر عنوان الشبكة.
//   `user:{uid}`  → **عدّاد خالص** (٣/٨د): لا يقرأ Firestore ولا يمسّ السرّ.
// كان التحقق في حارس المستخدم قبل فصل الحارسين، وهذا ممتنع بعده: نسخة رمز في
// حارس لا يزوره أحد تبقى صالحة بعد تغيير كلمة المرور — باب خلفي.
// الاختبار يشغّل الحارسين الحقيقيين مع Firestore مُحاكى على مستوى `fetch`،
// فيبقى فحص كلمة المرور ومسار النجاح كما في الإنتاج تماماً.
// ---------------------------------------------------------------------------
assert.equal(MAX_FAILED_ATTEMPTS, 3, 'عدد محاولات المستخدم ثلاث');
assert.equal(MAX_ROOM_FAILED_ATTEMPTS, 30, 'سقف الغرفة ثلاثون محاولة');
assert.equal(ATTEMPT_WINDOW_MS, 8 * 60 * 1000, 'نافذة المحاولات ثماني دقائق');

const ROOM_ID = 'room_attempt_limit_1';
const USER_ID = 'user_attempt_limit_1';
const OWNER_ID = 'owner_attempt_limit_1';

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

// ---------------------------------------------------------------------------
// Firestore مُحاكى: يخدم OAuth و Firestore REST معاً.
// ---------------------------------------------------------------------------
const realFetch = globalThis.fetch;

const fields = (value) => {
  const output = {};
  for (const [key, raw] of Object.entries(value)) {
    if (typeof raw === 'string') output[key] = { stringValue: raw };
    else if (raw === true || raw === false) output[key] = { booleanValue: raw };
    else if (typeof raw === 'number') output[key] = { integerValue: `${raw}` };
  }
  return output;
};

/// غرفة بكلمة مرور + كل الوثائق التي يقرأها مسار الدخول الناجح.
///
/// القائمة يجب أن تطابق `verifyJoin` حرفاً بحرف: ناقص واحد منها يُرجع
/// `profile_required` أو `firestore_admin_not_configured` بدل `joined`، فيظنّ
/// القارئ أن الحارس مكسور وهو سليم. الوثائق:
///   rooms/{id} · users/{owner} · users/{me} · moderationStates/{me}
/// والمجموعات التي **يجب ألا** تكون موجودة: members · bannedMembers ·
/// blockedUsers — غيابها هو ما يعنّي «غير عضو ولا محظور».
function seedDocuments() {
  return new Map([
    [`rooms/${ROOM_ID}`, { privacy: 'private', accessMode: 'password', ownerId: OWNER_ID }],
    [`users/${OWNER_ID}`, { displayName: 'المالك', handle: 'owner' }],
    [`rooms/${ROOM_ID}/moderationStates/${USER_ID}`, {}],
  ]);
}

/// ملفات المستخدمين تُولَّد عند الطلب بدل تعدادها سلفاً: كل اختبار يستعمل
/// معرّفات مختلفة (`innocent_user`، `attacker_٣`، `fresh_knocker`…)، فنمنح كل
/// معرّف يطلبه الاختبار ملفاً صالحاً — وهو ما يحاكي واقع الإنتاج حيث لكل
/// لاعب موثَّق ملفٌ في `users`.
function userProfileFor(userId) {
  return { displayName: `مستخدم ${userId}`.slice(0, 20), handle: userId };
}

function mockFirestore() {
  const documents = seedDocuments();
  const live = { url: '' };
  globalThis.fetch = async (url, options = {}) => {
    const target = typeof url === 'string' ? url : url.toString();
    if (target.startsWith('https://oauth2.googleapis.com')) {
      return new Response(JSON.stringify({ access_token: 'fake-token', expires_in: 3600 }), {
        status: 200, headers: { 'Content-Type': 'application/json' },
      });
    }
    const jsonBody = (body, status = 200) =>
      new Response(JSON.stringify(body), { status, headers: { 'Content-Type': 'application/json' } });

    // `documents:commit` يحمل كلمة `documents` بلا مسار بعده، ولا بدّ من
    // التقاطه **قبل** استخراج المسار وإلا صار مساراً فارغاً وحُسب 404، فيفشل
    // الدخول الناجح عند الكتابة ويعود 403 بدل 200.
    if (target.includes('/documents:batchGet')) {
      const payload = JSON.parse(options.body);
      const result = await globalThis.fetch('https://firestore.googleapis.com/v1/' + payload.documents[0], {});
      if (!result.ok && result.status !== 404) return result;
      return new Response(JSON.stringify([result.ok ? { found: await result.json() } : { missing: payload.documents[0] }]));
    }
    if (target.includes('/documents:beginTransaction')) return new Response(JSON.stringify({ transaction: 'test-room-transaction' }));
    if (target.includes('/documents:rollback')) return new Response('{}');
    if (target.includes('/documents:commit')) {
      live.url = target;
      const body = options.body ? JSON.parse(options.body) : {};
      for (const write of body.writes ?? []) {
        const name = write.update?.name || write.transform?.document || '';
        const path = documentPathFromName(name);
        if (path && write.update?.fields) documents.set(path, write.update.fields);
      }
      return jsonBody({ writeResults: [] });
    }
    // `documents:runQuery` يستعلم على المجموعات؛ لا تحتاجه هذه الاختبارات
    // (لا حدّ لإنشاء الغرف هنا) فنُجيبه بقائمة فارغة صحيحة.
    if (target.includes('/documents:runQuery')) {
      return jsonBody([]);
    }

    const match = /\/documents\/(.+?)(\?|$)/.exec(target);
    const path = match ? decodeURIComponent(match[1]) : '';
    if (!path) return jsonBody({ error: { code: 404 } }, 404);

    if (options.method === 'PATCH' || options.method === 'POST') {
      const body = options.body ? JSON.parse(options.body) : {};
      if (body.fields) documents.set(path, body.fields);
      return jsonBody({});
    }
    // أي لاعب موثَّق له ملف، وأي طارق له موضع تهيئة افتراضي — نولّدهما عند
    // الطلب، كما تفعل Firestore الحقيقية مع وثيقة أنشأها التطبيق مسبقاً.
    if (!documents.has(path)) {
      const userMatch = /^(users\/[A-Za-z0-9_-]+)$/.exec(path);
      const stateMatch = /^(rooms\/[A-Za-z0-9_-]+\/moderationStates\/[A-Za-z0-9_-]+)$/.exec(path);
      if (userMatch) documents.set(path, userProfileFor(path.slice('users/'.length)));
      else if (stateMatch) documents.set(path, {});
      else return jsonBody({ error: { code: 404 } }, 404);
    }
    const stored = documents.get(path);
    return jsonBody(stored.fields ? stored : { name: 'projects/demo/x', fields: fields(stored) });
  };
  return { documents, live };
}

/// يستخرج مسار الوثيقة من الاسم الكامل الذي يُرسله `firestoreDocumentName`.
function documentPathFromName(name) {
  const marker = '/documents/';
  const index = name.indexOf(marker);
  return index === -1 ? '' : decodeURIComponent(name.slice(index + marker.length));
}

/// تخزين في الذاكرة يحاكي `state.storage` مع دعم `list({prefix})`.
class FakeStorage {
  constructor() {
    this.map = new Map();
  }
  async get(key) {
    if (Array.isArray(key)) {
      return Object.fromEntries(key.filter((k) => this.map.has(k)).map((k) => [k, this.map.get(k)]));
    }
    return this.map.get(key);
  }
  async put(key, value) {
    this.map.set(key, value);
  }
  async delete(key) {
    if (Array.isArray(key)) {
      for (const k of key) this.map.delete(k);
      return key.filter((k) => !this.map.has(k)).length;
    }
    const had = this.map.has(key);
    this.map.delete(key);
    return had ? 1 : 0;
  }
  async deleteAll() {
    this.map.clear();
  }
  async list({ prefix = '' } = {}) {
    return new Map([...this.map.entries()].filter(([k]) => k.startsWith(prefix)));
  }
}

/// منصة الحارسين كما يفعل الموجّه: مساحتان مستقلتان من التخزين.
class GuardPlatform {
  constructor() {
    this.storages = new Map();
    this.created = [];
  }
  storageFor(name) {
    if (!this.storages.has(name)) this.storages.set(name, new FakeStorage());
    return this.storages.get(name);
  }
  /// ينشئ الحارس المسمّى (يُسجَّل إنشاءه كي يتحقّق الاختبار من الفصل).
  guard(name) {
    if (!this.created.includes(name)) this.created.push(name);
    return new RoomPasswordGuardObject({ storage: this.storageFor(name) }, ENV);
  }
}

function fakeRequest(body, ip = '203.0.113.7') {
  return {
    headers: { get: (name) => (name === 'CF-Connecting-IP' ? ip : null) },
    json: async () => body,
  };
}

/// يهيّئ كلمة المرور عبر **حارس الغرفة** (حيث يُحفظ الرمز)، كما يفعل الإنتاج.
async function configure(platform, password = 'secret') {
  const response = await platform.guard(`room:${ROOM_ID}`).fetch(
    fakeRequest({ action: 'configure', roomId: ROOM_ID, password }),
  );
  assert.equal(response.status, 200, 'تهيئة كلمة المرور تنجح');
}

/// محاولة انضمام كاملة تمرّ بالحارسين بالترتيب نفسه الذي في الموجّه:
/// ١) بروب الغرفة (سقف + عنوان) ٢) بروب اللاعب (عدّاده) ٣) التحقق في حارس
/// الغرفة ٤) إبلاغ عدّاد اللاعب بالنتيجة. كل خطوة نداء منفصل كي ينكشف أي
/// خلل في الترتيب نفسه، لا في النتيجة النهائية وحدها.
async function attempt(platform, { userId = USER_ID, password, ip = '203.0.113.7' } = {}) {
  const call = async (name, body, viaIp = null) => {
    const response = await platform.guard(name).fetch(fakeRequest(body, viaIp ?? ip));
    return { status: response.status, body: await response.json() };
  };

  const roomProbe = await call(`room:${ROOM_ID}`, {
    roomId: ROOM_ID, userId, guardKind: 'room', outcome: 'probe',
  });
  if (roomProbe.status >= 400) return { ...roomProbe, guard: 'room' };
  // جهاز موثوق: يمرّ بلا تحقق وبلا استهلاك محاولة.
  if (roomProbe.body.status === 'trusted') {
    return { status: 200, body: { status: 'joined' }, guard: 'room' };
  }

  const userProbe = await call(`user:${userId}`, {
    roomId: ROOM_ID, userId, guardKind: 'user', outcome: 'probe',
  });
  if (userProbe.body.status === 'blocked') {
    // الموجّه يترجم «blocked» إلى رمز خطأ صريح؛ نطابق ذلك هنا كي تُختبَر
    // الرسالة التي تصل الواجهة لا شكل الردّ الداخلي للحارس.
    return {
      status: 429,
      body: { error: 'password_attempt_limit', attemptsRemaining: 0 },
      guard: 'user',
    };
  }
  if (userProbe.status >= 400) return { ...userProbe, guard: 'user' };

  const verified = await call(`room:${ROOM_ID}`, {
    roomId: ROOM_ID, userId, password, guardKind: 'room', outcome: 'verify',
  });
  // الخطوة ٤ تُنفَّذ بـ**دالة الإنتاج نفسها** لا بنسخة يدوية منها: نسخة ثانية
  // هنا تتباعد عن الموجّه بمرور الوقت فتصير الاختبارات خضراء والسلوك في
  // الإنتاج مختلفاً — وهو أسوأ من غياب الاختبار.
  const decision = passwordJoinDecision(verified.body);
  if (decision.outcome === 'joined') {
    // `roomId` إلزامي هنا: المفتاح يخصّ غرفة بعينها، ونداء بلا غرفة يمسح مفتاحاً
    // آخر (أو لا يمسح شيئاً) فيبقى عدّاد اللاعب مشتعلاً بعد نجاحه.
    await call(`user:${userId}`, {
      roomId: ROOM_ID, userId, guardKind: 'user', outcome: 'succeeded',
    });
    return { status: 200, body: { status: 'joined' }, guard: 'room' };
  }
  if (decision.outcome === 'incorrectPassword') {
    const counted = await call(`user:${userId}`, {
      roomId: ROOM_ID, userId, guardKind: 'user', outcome: 'failed',
    });
    return {
      status: 403,
      body: { error: 'incorrect_password', attemptsRemaining: counted.body.attemptsRemaining },
      guard: 'user',
    };
  }
  return { status: decision.httpStatus, body: { error: decision.error }, guard: 'room' };
}

/// يهيّئ حالة «مستخدم بلغ الحدّ» مباشرة في تخزينه (يعادل ثلاث محاولات فاشلة).
function exhaustUser(platform, userId, count = MAX_FAILED_ATTEMPTS) {
  const storage = platform.storageFor(`user:${userId}`);
  const now = Date.now();
  storage.map.set(
    `failed:${ROOM_ID}:user:${userId}`,
    Array.from({ length: count }, (_, i) => now - i * 1000),
  );
}

/// يهيّئ حالة «الغرفة بلغت سقفها».
function exhaustRoom(platform, count = MAX_ROOM_FAILED_ATTEMPTS) {
  const storage = platform.storageFor(`room:${ROOM_ID}`);
  const now = Date.now();
  storage.map.set('roomAttempts', Array.from({ length: count }, (_, i) => now - i * 1000));
}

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
  // === حدّ المستخدم =========================================================

  await check('كلمة المرور الخاطئة تُرد بـ 403 مع محاولتين متبقيتين', async () => {
    mockFirestore();
    const platform = new GuardPlatform();
    await configure(platform);
    const first = await attempt(platform, { password: 'wrong-1' });
    assert.equal(first.status, 403);
    assert.equal(first.body.error, 'incorrect_password');
    assert.equal(first.body.attemptsRemaining, 2);
  });

  await check('بعد ثلاث محاولات فاشلة يُرفض الدخول بـ 429 حتى بالكلمة الصحيحة', async () => {
    mockFirestore();
    const platform = new GuardPlatform();
    await configure(platform);
    await attempt(platform, { password: 'wrong-1' });
    await attempt(platform, { password: 'wrong-2' });
    const third = await attempt(platform, { password: 'wrong-3' });
    assert.equal(third.body.attemptsRemaining, 0);
    const fourth = await attempt(platform, { password: 'secret' });
    assert.equal(fourth.status, 429);
    assert.equal(fourth.body.error, 'password_attempt_limit');
    assert.equal(fourth.body.attemptsRemaining, 0);
  });

  await check('تبديل عنوان الشبكة لا يفتح محاولات جديدة للمستخدم نفسه', async () => {
    mockFirestore();
    const platform = new GuardPlatform();
    await configure(platform);
    await attempt(platform, { password: 'wrong-1', ip: '203.0.113.7' });
    await attempt(platform, { password: 'wrong-2', ip: '198.51.100.9' });
    await attempt(platform, { password: 'wrong-3', ip: '192.0.2.44' });
    const viaNewIp = await attempt(platform, { password: 'secret', ip: '192.0.2.99' });
    assert.equal(viaNewIp.status, 429, 'الحدّ يخصّ المستخدم لا عنوانه');
  });

  await check('مرور ثماني دقائق يُصفّر محاولات المستخدم القديمة', async () => {
    mockFirestore();
    const platform = new GuardPlatform();
    await configure(platform);
    await attempt(platform, { password: 'wrong-1' });
    await attempt(platform, { password: 'wrong-2' });
    const storage = platform.storageFor(`user:${USER_ID}`);
    const stale = Date.now() - (ATTEMPT_WINDOW_MS + 60 * 1000);
    for (const [key, value] of storage.map.entries()) {
      if (key.startsWith('failed:')) storage.map.set(key, value.map(() => stale));
    }
    const afterWindow = await attempt(platform, { password: 'wrong-3' });
    assert.equal(afterWindow.body.attemptsRemaining, 2);
  });

  await check('الدخول الناجح يصفّر محاولات المستخدم', async () => {
    mockFirestore();
    const platform = new GuardPlatform();
    await configure(platform);
    await attempt(platform, { password: 'wrong-1' });
    await attempt(platform, { password: 'wrong-2' });
    const correct = await attempt(platform, { password: 'secret' });
    assert.equal(correct.status, 200);
    assert.equal(correct.body.status, 'joined');
    const storage = platform.storageFor(`user:${USER_ID}`);
    const leftovers = [...storage.map.keys()].filter((k) => k.startsWith('failed:'));
    assert.deepEqual(leftovers, [], 'لا يبقى أثر لمحاولات فاشلة بعد النجاح');
  });

  await check('الرمز الممنوح عند النجاح يُبطل الاختناق عند إعادة الدخول', async () => {
    mockFirestore();
    const platform = new GuardPlatform();
    await configure(platform);
    const first = await attempt(platform, { password: 'secret' });
    assert.equal(first.status, 200);
    assert.equal(first.body.status, 'joined');
    const second = await attempt(platform, { password: 'secret' });
    assert.equal(second.status, 200, 'الجهاز الموثوق يمرّ بلا فشل');
    assert.equal(second.body.status, 'joined');
  });

  // الرمز **هو** الإثبات: جهاز أثبت كلمة المرور سابقاً يمرّ بلا إعادة تحقق،
  // وهذا مقصود — بدونه يعود الاختناق التام عند كل فتح للتطبيق. الفحصان
  // يتوثّقان من الوجهين: التوثيق يعمل، والإبطال يعمل.
  await check('جهاز موثوق يمرّ بلا استهلاك محاولة (لا اختناق عند إعادة الفتح)', async () => {
    mockFirestore();
    const platform = new GuardPlatform();
    await configure(platform);
    const first = await attempt(platform, { password: 'secret' });
    assert.equal(first.status, 200);
    assert.equal(first.body.status, 'joined');
    // مرّتان كاملتان على الكلمة الصحيحة لا تُنقص العدّاد شيئاً.
    const storage = platform.storageFor(`user:${USER_ID}`);
    for (let i = 0; i < 2; i += 1) {
      const again = await attempt(platform, { password: 'secret' });
      assert.equal(again.status, 200, `المرور ${i + 2} ينجح`);
    }
    assert.deepEqual([...storage.map.keys()], [], 'التوثيق لا يستهلك محاولات');
  });

  // **الثغرة التي كان هذا المفتاح يفتحها:** مفتاح واحد للغرفة كلها يعني أن
  // أول من دخل بكلمة صحيحة يمنح `trusted` لكل من يطرق الباب بعده — ولو بكلمة
  // خاطئة — لأن الأثر لا يحمل هوية صاحبه، فيدخل الغريب بلا فحص وبلا وثيقة
  // عضوية. الفحص هنا من الوجهين: الغريب لا يرث توثيق غيره، وصاحبه لا يفقده.
  await check('التوثيق خاص بصاحبه: طارق جديد لا يرث توثيق من سبقه', async () => {
    mockFirestore();
    const platform = new GuardPlatform();
    await configure(platform);
    const first = await attempt(platform, { password: 'secret' });
    assert.equal(first.body.status, 'joined', 'الداخل الأول يمرّ بكلمته');
    const stranger = await attempt(platform, {
      userId: 'stranger_user',
      password: 'wrong-password',
    });
    assert.notEqual(stranger.body.status, 'joined', 'الغريب لا يمرّ بتوثيق غيره');
    assert.equal(stranger.status, 403, 'الغريب يُحاسَب على كلمته');
    assert.equal(stranger.body.error, 'incorrect_password');
  });

  await check('تغيير كلمة المرور يُسقط التوثيق — فلا يبقى باب بكلمة ملغاة', async () => {
    mockFirestore();
    const platform = new GuardPlatform();
    await configure(platform, 'secret');
    await attempt(platform, { password: 'secret' });
    const roomStorage = platform.storageFor(`room:${ROOM_ID}`);
    assert.ok(roomStorage.map.has(`verifiedUser:${USER_ID}`), 'التوثيق مُنح بعد الدخول الأول');
    // المالك يغيّر الكلمة: الرمز القديم يجب أن يسقط فوراً.
    await configure(platform, 'new-secret');
    assert.equal(roomStorage.map.has(`verifiedUser:${USER_ID}`), false, 'الرمز مُسح عند التغيير');
    // والكلمة الملغاة لم تعد تفتح الباب لطالب جديد.
    const withOld = await attempt(platform, { userId: 'fresh_knocker', password: 'secret' });
    assert.equal(withOld.status, 403, 'الكلمة الملغاة لا تمرّ');
    assert.equal(withOld.body.error, 'incorrect_password');
    // والجديدة تمرّ.
    const withNew = await attempt(platform, { userId: 'fresh_knocker', password: 'new-secret' });
    assert.equal(withNew.status, 200, 'الكلمة الجديدة تمرّ');
  });

  await check('الموضع (verifier) لا يُمسح عند إبطال الرمز — فلا تنكسر الغرفة', async () => {
    mockFirestore();
    const platform = new GuardPlatform();
    await configure(platform);
    const storage = platform.storageFor(`room:${ROOM_ID}`);
    await attempt(platform, { password: 'secret' });
    assert.ok(storage.map.has('verifier'), 'الموضع ما زال محفوظاً بعد دخول ناجح');
  });

  // === سقف الغرفة ===========================================================

  await check('سقف الغرفة يوقف الطارقين بـ 429 مع رمز مختلف عن حدّ المستخدم', async () => {
    mockFirestore();
    const platform = new GuardPlatform();
    await configure(platform);
    exhaustRoom(platform);
    const result = await attempt(platform, { password: 'secret' });
    assert.equal(result.status, 429);
    assert.equal(result.body.error, 'room_attempt_limit');
    assert.equal(result.guard, 'room', 'السقف يُفحص في حارس الغرفة');
  });

  await check('سقف الغرفة يُفحص قبل استعلام Firestore', async () => {
    mockFirestore();
    const platform = new GuardPlatform();
    await configure(platform);
    exhaustRoom(platform);
    globalThis.fetch = async () => {
      throw new Error('لا يجب أن يصل الطلب إلى Firestore بعد نفاد السقف');
    };
    const result = await attempt(platform, { password: 'secret' });
    assert.equal(result.status, 429);
  });

  await check('سقفًا الغرفة والمستخدم منفصلان تماماً (كل لغرفة اسمه)', async () => {
    mockFirestore();
    const platform = new GuardPlatform();
    await configure(platform);
    exhaustRoom(platform);
    const userStorage = platform.storageFor(`user:${USER_ID}`);
    assert.equal(userStorage.map.size, 0, 'سقف الغرفة لا يُخزَّن في حارس المستخدم');
    const roomStorage = platform.storageFor(`room:${ROOM_ID}`);
    assert.equal(roomStorage.map.size, 2, 'الموضع + سقف الغرفة في حارس الغرفة');
  });

  await check('حارسا غرفتين مختلفتين لا يتشاركان التخزين', async () => {
    mockFirestore();
    const platform = new GuardPlatform();
    await configure(platform);
    exhaustRoom(platform);
    const otherStorage = platform.storageFor('room:other_room_1');
    assert.equal(otherStorage.map.size, 0, 'سقف غرفة لا يتسرّب لغرفة أخرى');
  });

  await check('ثلاثون محاولة = سقف الغرفة بالضبط (٢٩ تمرّ، ٣٠ تكتمل، ٣١ تُرفض)', async () => {
    mockFirestore();
    const platform = new GuardPlatform();
    await configure(platform);
    const roomStorage = platform.storageFor(`room:${ROOM_ID}`);
    const now = Date.now();
    // تسع وعشرون محاولة فاشلة سابقة + محاولة جديدة = ٣٠ (لا يزال مسموحاً).
    roomStorage.map.set('roomAttempts', Array.from({ length: 29 }, (_, i) => now - i * 100));
    const atCeiling = await attempt(platform, { password: 'wrong-at-30' });
    assert.equal(atCeiling.status, 403, 'المحاولة الثلاثون تمرّ وتُسجَّل');
    assert.equal(atCeiling.body.error, 'incorrect_password');
    const overCeiling = await attempt(platform, { password: 'secret' });
    assert.equal(overCeiling.status, 429);
    assert.equal(overCeiling.body.error, 'room_attempt_limit');
  });

  await check('لا قفل دائم: سقف الغرفة يُنقّى بعد انتهاء نافذته', async () => {
    mockFirestore();
    const platform = new GuardPlatform();
    await configure(platform);
    exhaustRoom(platform);
    const roomStorage = platform.storageFor(`room:${ROOM_ID}`);
    const stale = Date.now() - (ATTEMPT_WINDOW_MS + 60 * 1000);
    roomStorage.map.set('roomAttempts', roomStorage.map.get('roomAttempts').map(() => stale));
    const afterWindow = await attempt(platform, { password: 'secret' });
    assert.equal(afterWindow.status, 200, 'بعد النافذة تعود الغرفة للحياة');
  });

  // === الحسابات المتعددة ====================================================

  await check('عشرة حسابات كل واحد بحدّه: الغرفة لا تُقفل على أحد', async () => {
    mockFirestore();
    const platform = new GuardPlatform();
    await configure(platform);
    for (let i = 0; i < 10; i += 1) {
      const uid = `attacker_${i}`;
      exhaustUser(platform, uid);
      const blocked = await attempt(platform, { userId: uid, password: 'secret' });
      // الحساب المستنزِف يُوقف عند بروب عدّاده (429) قبل أن يصل للتحقق.
      assert.equal(blocked.status, 429, `الحساب ${uid} يجب أن يبقى محجوباً`);
      assert.equal(blocked.body.error, 'password_attempt_limit');
      assert.equal(blocked.guard, 'user', 'الحدّ يُفحص في حارس المستخدم');
    }
    // لاعب بريء لم يجرّب بعد: يجب ألّا يتأثّر بحشو الحسابات العشرة.
    // (سقف الغرفة ٣٠ لم يُقترب: كل مهاجم توقف عند حدّه هو، ولم يُسجَّل فشل
    //  واحد في عدّاد الغرفة لأن الحجب يقع في البروب لا في التحقق.)
    const innocent = await attempt(platform, { userId: 'innocent_user', password: 'secret' });
    assert.equal(innocent.status, 200, 'البريء لم يُمنع بسبب غيره');
    assert.equal(innocent.body.status, 'joined');
  });

  await check('حشو تجاوز الحدّ الكلي (٣٠ حساباً) يُقفل الغرفة مؤقتاً — صمّام يعمل', async () => {
    mockFirestore();
    const platform = new GuardPlatform();
    await configure(platform);
    exhaustRoom(platform);
    const innocent = await attempt(platform, { userId: 'innocent_user', password: 'secret' });
    assert.equal(innocent.status, 429, 'عند استنزاف السقف يُحمى Firestore ولو بالمنع');
    assert.equal(innocent.body.error, 'room_attempt_limit');
  });

  await check('المفتاح مستقل عن الغرفة داخل حارس المستخدم', async () => {
    mockFirestore();
    const platform = new GuardPlatform();
    await configure(platform);
    exhaustUser(platform, USER_ID);
    // محاولة المستخدم نفسه على غرفة أخرى: لا تشارك مفتاح الغرفة هذه.
    const storage = platform.storageFor(`user:${USER_ID}`);
    const keys = [...storage.map.keys()];
    assert.equal(keys.length, 1);
    assert.ok(keys[0].includes(ROOM_ID), 'المفتاح يحمل معرّف الغرفة داخله');
  });

  // === تناظر مسار كلمة المرور مع مساري الدعوة وفتح الباب ===================
  //
  // القرار الذي يُطبَّق في باب يجب أن يُطبَّق في كل الأبواب. وكل فحص هنا يحرس
  // ثغرة كانت في مسار واحد: من فرض عليه المالك المتفرج يخرج ويعود بالرمز
  // فيصير لاعباً، ومن حجب المالك يدخل غرفته، ومن انتهى حظره يبقى ممنوعاً.

  /// غرفة كلمة المرور بصيغة Firestore الخام (لا يمرّ عليها مُرمِّز الاختبار،
  /// لأن `fields()` يتجاهل المصفوفات والطوابع الزمنية).
  function roomWith(extraFields = {}) {
    return {
      fields: {
        privacy: { stringValue: 'private' },
        accessMode: { stringValue: 'password' },
        ownerId: { stringValue: OWNER_ID },
        ...extraFields,
      },
    };
  }

  await check('المتفرج المفروض يبقى متفرجاً عند الدخول بكلمة المرور', async () => {
    const store = mockFirestore();
    store.documents.set(`rooms/${ROOM_ID}`, roomWith({
      forcedSpectatorIds: { arrayValue: { values: [{ stringValue: USER_ID }] } },
    }));
    const platform = new GuardPlatform();
    await configure(platform);
    const result = await attempt(platform, { password: 'secret' });
    assert.equal(result.status, 200, 'الدخول نفسه يجب أن ينجح');
    const member = store.documents.get(`rooms/${ROOM_ID}/members/${USER_ID}`);
    assert.ok(member, 'وثيقة العضوية تُكتب');
    assert.equal(member.isGameListener?.booleanValue, true,
      'قرار المالك: متفرج لا لاعب');
    assert.equal(member.isGameListenerForcedByOwner?.booleanValue, true,
      'والتفريق بين «متفرج باختياره» و«متفرج مفروض» محفوظ');
  });

  await check('من حجب المالك لا يدخل غرفته بكلمة المرور (الاتجاه العكسي)', async () => {
    const store = mockFirestore();
    store.documents.set(`users/${USER_ID}/blockedUsers/${OWNER_ID}`, {
      fields: { blockedAt: { timestampValue: '2026-09-01T00:00:00Z' } },
    });
    const platform = new GuardPlatform();
    await configure(platform);
    const result = await attempt(platform, { password: 'secret' });
    assert.equal(result.status, 403, 'يُمنع كما يُمنع لو حجبه المالك');
    assert.equal(result.body.error, 'blockedByOwner');
    assert.equal(store.documents.has(`rooms/${ROOM_ID}/members/${USER_ID}`), false,
      'ولا تُكتب عضوية لداخل مرفوض');
  });

  await check('حظر انتهت مدّته لا يمنع الدخول بكلمة المرور', async () => {
    const store = mockFirestore();
    store.documents.set(`users/${OWNER_ID}/blockedUsers/${USER_ID}`, {
      fields: { blockExpiresAt: { timestampValue: '2026-01-01T00:00:00Z' } },
    });
    const platform = new GuardPlatform();
    await configure(platform);
    const result = await attempt(platform, { password: 'secret' });
    assert.equal(result.status, 200, 'انتهاء الحظر يعيد الباب إلى حاله');
    assert.equal(result.body.status, 'joined');
  });

  // === قرار الموجّه من نتيجة التحقق =======================================
  // دالة حرّة خالصة: تُفحص هنا مباشرةً كي لا يعتمد ضمان الرسالة على تشغيل
  // Firestore ولا على شكل ردّ الحارس.

  await check('نجاح التحقق → دخول', async () => {
    assert.deepEqual(passwordJoinDecision({ status: 'joined' }), { outcome: 'joined' });
  });

  await check('فشل التحقق → كلمة مرور خاطئة', async () => {
    assert.deepEqual(passwordJoinDecision({ status: 'failed' }), { outcome: 'incorrectPassword' });
  });

  // هذا هو الفحص الذي يمنع عودة العطل المُبلَّغ عنه: رمز خارج المدى كان
  // يُترجم ٤٢٩ ثم «تعذر التحقق … تحقق من الإنترنت» — رسالة شبكة لعطل إدخال،
  // وبلا استهلاك محاولة. والرمز الأطول من ١٦ **لا يمكن** أن يكون صحيحاً لأن
  // كل مسارات التهيئة تمرّ بالمدى نفسه.
  await check('رمز خارج المدى في التحقق → كلمة مرور خاطئة لا عطل شبكة', async () => {
    assert.deepEqual(
      passwordJoinDecision({ error: 'invalid_password_room' }),
      { outcome: 'incorrectPassword' },
    );
  });

  await check('سقف الغرفة → عطل حارس بـ ٤٢٩ مع رمزه', async () => {
    assert.deepEqual(
      passwordJoinDecision({ status: 'roomBlocked', error: 'room_attempt_limit' }),
      { outcome: 'guardError', error: 'room_attempt_limit', httpStatus: 429 },
    );
  });

  await check('حظر عنوان الشبكة → عطل حارس بـ ٤٢٩ مع رمزه', async () => {
    assert.deepEqual(
      passwordJoinDecision({ status: 'ipBlocked', error: 'password_attempt_limit' }),
      { outcome: 'guardError', error: 'password_attempt_limit', httpStatus: 429 },
    );
  });

  await check('سبب بلا رمز → عطل حارس بـ ٤٠٣ لا ٤٢٩', async () => {
    assert.deepEqual(
      passwordJoinDecision({ reason: 'banned' }),
      { outcome: 'guardError', error: 'banned', httpStatus: 403 },
    );
  });

  // الأمان الافتراضي: ردّ فارغ أو `null` لا يُترجم «كلمة مرور خاطئة» — لو
  // فعل لَعوقب اللاعب على عطل داخلي، ولو تُرجم «دخولاً» لَانفتح الباب بلا
  // تحقق. الافتراضي عطل مغلق برمز صريح.
  await check('ردّ فارغ أو معدوم → عطل حارس مغلق لا دخول ولا اتهام', async () => {
    assert.deepEqual(
      passwordJoinDecision(null),
      { outcome: 'guardError', error: 'joinFailed', httpStatus: 403 },
    );
    assert.deepEqual(
      passwordJoinDecision({}),
      { outcome: 'guardError', error: 'joinFailed', httpStatus: 403 },
    );
    assert.deepEqual(
      passwordJoinDecision(undefined),
      { outcome: 'guardError', error: 'joinFailed', httpStatus: 403 },
    );
  });

  // الترتيب مقصود: الحكم على الكلمة يسبق قراءة `error`. لو انعكس لأُعلن
  // «عطل» على رمز خاطئ إن رافق خطأً ما — والاتهام الصحيح أنسب من عطل وهمي.
  await check('الحكم على الكلمة يسبق قراءة error', async () => {
    assert.deepEqual(
      passwordJoinDecision({ status: 'failed', error: 'room_attempt_limit' }),
      { outcome: 'incorrectPassword' },
    );
    assert.deepEqual(
      passwordJoinDecision({ status: 'joined', error: 'room_attempt_limit' }),
      { outcome: 'joined' },
    );
  });

  // === طرف إلى طرف: المقياس الذي يراه العميل ==============================
  // العميل يقيس `length` (وحدات UTF-16) ويسمح حتى ١٦. الحارس يقيس `.length`
  // أيضاً ويرفض ما زاد. الوعدان يجب أن يتطابقا: ١٦ تعمل، ١٧ تُرفض.

  await check('كلمة بطول ١٦ وحدة تُقبل (حدّ العميل = حدّ الحارس)', async () => {
    mockFirestore();
    const platform = new GuardPlatform();
    const sixteen = 'a'.repeat(16);
    await configure(platform, sixteen);
    const result = await attempt(platform, { password: sixteen });
    assert.equal(result.status, 200);
    assert.equal(result.body.status, 'joined');
  });

  await check('كلمة بطول ١٧ وحدة تُردّ «كلمة مرور خاطئة» وتستهلك محاولة', async () => {
    mockFirestore();
    const platform = new GuardPlatform();
    await configure(platform, 'secret');
    const result = await attempt(platform, { password: 'x'.repeat(17) });
    // لا ٤٢٩ ولا رسالة شبكة: ردّ صريح يستهلك المحاولة كأي رمز خاطئ.
    assert.equal(result.status, 403);
    assert.equal(result.body.error, 'incorrect_password');
    assert.equal(result.body.attemptsRemaining, 2, 'المحاولة استُهلكت فعلاً');
    // والعدّاد تحرّك في حارس المستخدم لا في حارس الغرفة.
    const storage = platform.storageFor(`user:${USER_ID}`);
    assert.equal(storage.map.get(`failed:${ROOM_ID}:user:${USER_ID}`).length, 1);
  });

  // إيموجي: وحدتا UTF-16 لكل رمز، فالحدّ العملي ثمانية رموز. الاختبار يثبّت
  // أن المقياس هو `length` لا `runes.length` — وهو الفرق الذي كان يُنتج
  // «صحيحة لكن يقول خطأ».
  await check('المقياس وحدات UTF-16: ثمانية إيموجي = ١٦ وحدة تُقبل', async () => {
    mockFirestore();
    const platform = new GuardPlatform();
    const emoji = '😀'.repeat(8);
    assert.equal(emoji.length, 16);
    assert.equal(emoji.split('').length, 16, 'وحدات UTF-16 لا رموز');
    await configure(platform, emoji);
    const result = await attempt(platform, { password: emoji });
    assert.equal(result.status, 200);
    assert.equal(result.body.status, 'joined');
  });
} finally {
  globalThis.fetch = realFetch;
}

console.log('');
if (failures === 0) {
  console.log('✔ عقد محاولات كلمة المرور: حارسان — ٣/٨د للمستخدم و٣٠/٨د للغرفة — كل الفحوص ناجحة');
} else {
  console.log(`✘ فشل ${failures} فحصاً في عقد محاولات كلمة المرور`);
  process.exit(1);
}
