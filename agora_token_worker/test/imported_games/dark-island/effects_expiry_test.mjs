// حراسات التأثيرات الزمنية في جزيرة الظلام (د١٢ · د١١ · د٩).
//
// **والمشكلة التي وُلدت منها هذه الحراسات صنفٌ ثالث من صنف ع٣:**
// «مكتوب» ليست «مُجدَّل»، و«يُقرأ» ليست «يُبلَّغ». كان `speedUntil` يُكتب في
// `useSpeed` ويُقرأ في كل موضع بـ`> now()`، فينتهي التأثير **فعلاً في الحساب**
// — لكن لا يُجدَّل له موعد، ولا يُمسح حقله، ولا يُبلَّغ صاحبه. والدليل على أن
// الإبلاغ كان **مقصوداً** لا مخترعاً: العميل يربط `speed_expired` بـ
// `speed_end.wav` و`invisibility_expired` بـ`invisibility_end.wav`، وملفّاهما
// موجودان في `assets/audio/games/dark-island/` — فالصوت مربوط ينتظر حدثاً لا
// يُصدره الخادم.
//
// **وتقسيم الأدوار بين الحراسات هنا مقصود وصريح:**
//   · حراسة «الجدولة» تقرأ `state.storage.alarm` و`alarmCalls` — أي تفحص
//     **من سلّح الموعد**، لا أن المعالجة صحيحة.
//   · وحراسة «المعالجة» تُعيد تأريخ الموعد ثم تنادي `_alarm` يدوياً — وهي
//     الطريقة التي عجزت وحدها عن كشف ع٣، فلا تُقبل هنا إلا **مع** حراسة جدولة
//     تقابلها. فمن قرأ واحدة منهما وحدها فقد قرأ نصف الحكم.
import assert from 'node:assert/strict';

const { DarkIslandMatchObject } = await import(
  new URL('../../../src/imported_games/dark-island/match.js', import.meta.url),
).catch(() => import('../worker/match.js'));

globalThis.WebSocket = { OPEN: 1 };

class MemoryStorage {
  constructor() { this.values = new Map(); this.alarm = null; this.alarmCalls = []; }
  async get(key) { return this.values.get(key); }
  async put(key, value) { this.values.set(key, structuredClone(value)); }
  async setAlarm(value) { this.alarm = value; this.alarmCalls.push(value); }
}

class FakeState {
  constructor() { this.storage = new MemoryStorage(); }
  async blockConcurrencyWhile(fn) { return fn(); }
}

class FakeSocket {
  constructor() { this.readyState = 1; this.sent = []; }
  send(value) { this.sent.push(JSON.parse(value)); }
  addEventListener() {}
}

function makeMatch() {
  const state = new FakeState();
  const match = new DarkIslandMatchObject(state, {});
  return { match, state };
}

function register(match, authenticatedUid = null) {
  const socket = new FakeSocket();
  match.clients.set(socket, { userId: null, authenticatedUid, isOwner: false });
  return socket;
}

async function send(match, socket, type, payload = {}, requestId) {
  const connection = match.clients.get(socket);
  if (type === 'join' && connection && connection.authenticatedUid == null) {
    connection.authenticatedUid = payload.userId;
  }
  await match.handleMessage(socket, JSON.stringify({ type, payload, requestId }));
}

function lastError(socket) {
  const message = socket.sent.at(-1);
  return message?.type === 'error' ? message.payload.code : null;
}

/// كل ما وصل لهذا المقبس من حدث باسم معيّن.
function eventsOf(socket, name) {
  return socket.sent
    .filter((message) => message.type === 'event' && message.payload.name === name)
    .map((message) => message.payload.data);
}

function lastSnapshot(socket) {
  for (let i = socket.sent.length - 1; i >= 0; i -= 1) {
    if (socket.sent[i].type === 'snapshot') return socket.sent[i].payload;
  }
  return null;
}

/// مباراة **جارية حقيقية** بلا مواعيد أخرى تشوّش على موعد التأثير.
///
/// ولا يُتجاوز فيها مسار: الهبوط يُنهى بـ`jump_from_plane` — وهو مساره الحقيقي.
/// ثم يُفرَّغ `airdropSpawnAt` و`botActionAt` وحدهما، لأنهما **مواعيد مستقلة عن
/// التأثير**: تركُهما يجعل الخانة الزمنية تحمل الأقرب منهما (٣٠ ثانية للإنزال)
/// لا موعد التأثير (١٢٠ ثانية)، فيسقط الحكم الدقيق على «هل جُدِّل موعد التأثير
/// نفسه؟». فالتفريغ **لعزل المتغيّر** لا لتسهيل الاختبار.
async function startLiveMatch({ runnerIds = ['r'], spectatorIds = [] } = {}) {
  const { match, state } = makeMatch();
  const owner = register(match);
  match.clients.get(owner).isOwner = true;
  await send(match, owner, 'join', { userId: 'g', role: 'pending' }, 'join-g');

  const runnerSockets = new Map();
  for (const id of runnerIds) {
    const socket = register(match);
    runnerSockets.set(id, socket);
    await send(match, socket, 'join', { userId: id, role: 'pending' }, `join-${id}`);
  }
  const spectatorSockets = new Map();
  for (const id of spectatorIds) {
    const socket = register(match);
    spectatorSockets.set(id, socket);
    // **والمتفرّج ينضم بدور `spectator` لا `pending`.** وفحص البدء يشترط أن
    // يكون المتفرّج `spectator` **قبل** البدء، فلا يكفي أن يُدرج في
    // `spectatorIds`: من دخل `pending` ثم أُدرج متفرّجاً يرفض البدء بـ
    // `invalid_start_setup` — وهو الرمز الذي أضلّني في هذه الحراسة أول مرة.
    await send(match, socket, 'join', { userId: id, role: 'spectator' }, `join-${id}`);
  }

  await send(match, owner, 'start', { ownerId: 'g', guardianId: 'g', runnerIds, spectatorIds });
  assert.equal(lastError(owner), null, 'البدء يجب أن ينجح');

  for (const id of runnerIds) {
    await send(match, runnerSockets.get(id), 'jump_from_plane', {}, `jump-${id}`);
  }
  assert.equal(match.game.planeDrop.active, false, 'الهبوط يجب أن ينتهي بعد قفز الجميع');

  match.game.airdropSpawnAt = null;
  match.game.botActionAt = null;

  return { match, state, owner, runnerSockets, spectatorSockets };
}

// ─────────────────────────────────────────────────────────────────────────────
// ١) الجدولة — «التأثير ينتهي» لا يعني «أحد يُبلّغ بانتهائه»
// ─────────────────────────────────────────────────────────────────────────────

async function test_activating_speed_arms_its_own_expiry_deadline() {
  const { match, state, owner } = await startLiveMatch();

  await send(match, owner, 'use_card', { card: 'speed' });

  const until = match.game.players.g.cards.speedUntil;
  assert.equal(typeof until, 'number', 'بطاقة السرعة يجب أن تُفعّل التأثير');

  // **جوهر الحراسة:** الخانة الزمنية تحمل موعد انتهاء التأثير.
  // ولو حُذف نداء الجدولة من `useSpeed` لسقط هذا الحكم، لأنه لا مسار آخر
  // يسلّح هذا الموعد: `saveAndBroadcast` لا يجدول، و`scheduleNextAlarm` لا
  // تُنادى من تلقاء نفسها.
  assert.equal(
    state.storage.alarm,
    until,
    'تفعيل السرعة لم يُجدول موعد انتهائها — التأثير ينتهي في الحساب بلا من يُبلّغ اللاعب',
  );
  assert.ok(
    state.storage.alarmCalls.includes(until),
    'موعد انتهاء السرعة لم يُسلَّح في أي نداء على الإطلاق',
  );
}

async function test_activating_invisibility_arms_its_own_expiry_deadline() {
  const { match, state, owner } = await startLiveMatch();

  await send(match, owner, 'use_card', { card: 'invisibility' });

  const until = match.game.players.g.cards.invisibilityUntil;
  assert.equal(typeof until, 'number', 'بطاقة الاختفاء يجب أن تُفعّل التأثير');
  assert.equal(
    state.storage.alarm,
    until,
    'تفعيل الاختفاء لم يُجدول موعد انتهائه',
  );
  assert.ok(state.storage.alarmCalls.includes(until));
}

// ─────────────────────────────────────────────────────────────────────────────
// ٢) المعالجة — الإبلاغ والمسح
// ─────────────────────────────────────────────────────────────────────────────

async function test_expired_speed_is_announced_and_cleared() {
  const { match, runnerSockets, owner } = await startLiveMatch();
  await send(match, owner, 'use_card', { card: 'speed' });

  // **إعادة التأريخ للخلف هنا مقبولة، وهي الطريقة التي عجزت وحدها عن كشف ع٣.**
  // وسبب قبولها: أن جدولة هذا الموعد يحرسها الاختبار الأول أعلاه. فالمزيج
  // (حراسة جدولة + حراسة معالجة) هو ما يغطّي المسار كاملاً.
  match.game.players.g.cards.speedUntil = Date.now() - 1;
  await match._alarm();

  assert.equal(
    match.game.players.g.cards.speedUntil,
    null,
    'حقل التأثير لم يُمسح بعد انتهائه — فسيبقى أصغر موعد في الجدولة أبداً',
  );

  const toRunner = eventsOf(runnerSockets.get('r'), 'speed_expired');
  assert.equal(toRunner.length, 1, 'لم يُبلَّغ اللاعب بانتهاء زيادة السرعة');
  assert.equal(toRunner[0].userId, 'g', 'الحدث يجب أن يحمل صاحب التأثير');
}

async function test_expired_invisibility_is_announced_and_cleared() {
  const { match, runnerSockets, owner } = await startLiveMatch();
  await send(match, owner, 'use_card', { card: 'invisibility' });

  match.game.players.g.cards.invisibilityUntil = Date.now() - 1;
  await match._alarm();

  assert.equal(match.game.players.g.cards.invisibilityUntil, null);
  const toRunner = eventsOf(runnerSockets.get('r'), 'invisibility_expired');
  assert.equal(toRunner.length, 1, 'لم يُبلَّغ اللاعب بانتهاء الاختفاء');
  assert.equal(toRunner[0].userId, 'g');
}

async function test_effect_before_its_deadline_is_left_alone() {
  const { match, runnerSockets, owner } = await startLiveMatch();
  await send(match, owner, 'use_card', { card: 'speed' });
  const until = match.game.players.g.cards.speedUntil;

  await match._alarm();

  // الحارس هنا **على الاتجاه المعاكس**: ألّا يكون الإبلاغ مبكراً. ولولاه لمرّ
  // «الإبلاغ عند الانتهاء» لو أبلغ عند كل نداء.
  assert.equal(match.game.players.g.cards.speedUntil, until, 'التأثير ساري ولم يكن يجب مسحه');
  assert.equal(eventsOf(runnerSockets.get('r'), 'speed_expired').length, 0, 'أُعلن الانتهاء قبل موعده');
}

// ─────────────────────────────────────────────────────────────────────────────
// ٣) عاصفة الإنذارات — الثمن الخفيّ لإضافة موعد إلى الجدولة
// ─────────────────────────────────────────────────────────────────────────────

async function test_expired_deadline_is_not_re_armed_into_an_alarm_storm() {
  const { match, state, owner } = await startLiveMatch();
  await send(match, owner, 'use_card', { card: 'speed' });
  const past = Date.now() - 1;
  match.game.players.g.cards.speedUntil = past;

  const before = state.storage.alarmCalls.length;
  await match._alarm();
  const newlyArmed = state.storage.alarmCalls.slice(before);

  // **ولماذا هذا الحكم لا يفحص `state.storage.alarm`؟** لأن `setAlarm` لم
  // تُناد بعد الانتهاء (لا مواعيد باقية)، فتبقى الخانة حاملةً قيمة قديمة.
  // ولذلك يُفحص **النداءات الجديدة**: تكرار تسليح موعد ماضٍ = استيقاظ فوري
  // ثم تسليحه ثانيةً ⇒ حلقة لا تنتهي تستهلك الوحدة بلا نهاية.
  assert.ok(
    !newlyArmed.includes(past),
    'الموعد المنتهي أُعيد تسليحه بعد مسحه ⇒ عاصفة إنذارات لا تنتهي',
  );
}

async function test_two_players_effects_expire_independently() {
  const { match, state, runnerSockets, owner } = await startLiveMatch({ runnerIds: ['r1', 'r2'] });
  const runnerOne = runnerSockets.get('r1');

  // الحارس يسرع، والهارب r1 يسرع، والموعدان مختلفان.
  await send(match, owner, 'use_card', { card: 'speed' });
  await send(match, runnerOne, 'use_card', { card: 'speed' });

  const guardianUntil = match.game.players.g.cards.speedUntil;
  const runnerUntil = match.game.players.r1.cards.speedUntil;
  assert.equal(typeof guardianUntil, 'number');
  assert.equal(typeof runnerUntil, 'number');

  // ولا يُترك موعدان مختلفان في خانة واحدة: الأقرب هو المُسلَّح.
  assert.equal(state.storage.alarm, Math.min(guardianUntil, runnerUntil));

  // يُنهى تأثيرهما معاً، ويُمسح كلٌّ في موضعه.
  match.game.players.g.cards.speedUntil = Date.now() - 1;
  match.game.players.r1.cards.speedUntil = Date.now() - 1;
  await match._alarm();

  assert.equal(match.game.players.g.cards.speedUntil, null);
  assert.equal(match.game.players.r1.cards.speedUntil, null);

  // **ولكلٍّ حدثه باسمه**: حدثٌ واحد باسم الحارس لا يكفي لو مرّ للهارب أيضاً،
  // ولو كان الفحص على «عدد الأحداث» وحده لمرّ إبلاغٌ خاطئ عن صاحب خاطئ.
  const toR2 = eventsOf(runnerSockets.get('r2'), 'speed_expired').map((d) => d.userId).sort();
  assert.deepEqual(toR2, ['g', 'r1'], 'الإبلاغ يجب أن يكون لكل صاحب تأثير، وباسمه');
}

// ─────────────────────────────────────────────────────────────────────────────
// ٤) د١١ — سريان التأثير محسوب على الخادم
// ─────────────────────────────────────────────────────────────────────────────

async function test_snapshot_reports_effect_state_authoritatively() {
  const { match, owner } = await startLiveMatch();

  assert.deepEqual(
    lastSnapshot(owner).effects,
    { speed: false, invisibility: false },
    'قبل التفعيل لا يوجد تأثير سارٍ',
  );

  await send(match, owner, 'use_card', { card: 'speed' });
  assert.deepEqual(
    lastSnapshot(owner).effects,
    { speed: true, invisibility: false },
    'التأثير الساري يجب أن يُعلن سارياً في اللقطة',
  );

  // وبعد الانتهاء يعود كاذباً — **وهذا ما يجعل الزر يختفي بنفس الحكم الذي
  // أظهره**، فلا يُعلن اللاعب «المتبقي ٠ دقيقة و٠ ثانية».
  match.game.players.g.cards.speedUntil = Date.now() - 1;
  await match._alarm();
  assert.deepEqual(
    lastSnapshot(owner).effects,
    { speed: false, invisibility: false },
    'بعد الانتهاء يجب أن يعود التأثير غير سارٍ',
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// ٥) د٩ — الهارب يسأل عن رفاقه
// ─────────────────────────────────────────────────────────────────────────────

async function test_runner_may_query_the_live_runners() {
  const { match, runnerSockets, spectatorSockets } = await startLiveMatch({
    runnerIds: ['r1', 'r2'],
    spectatorIds: ['s'],
  });
  const runnerOne = runnerSockets.get('r1');

  await send(match, runnerOne, 'query_runners');

  assert.equal(lastError(runnerOne), null, 'الهارب يجب أن يستطيع السؤال عن رفاقه (د٩)');
  const results = eventsOf(runnerOne, 'runners_query_result');
  assert.equal(results.length, 1, 'لم يصل نتيجة الاستعلام');
  const ids = results[0].runners.map((r) => r.userId).sort();
  assert.deepEqual(ids, ['r1', 'r2'], 'النتيجة يجب أن تحمل الهاربين الأحياء');
}

async function test_spectator_may_not_query_the_runners() {
  const { match, spectatorSockets } = await startLiveMatch({
    runnerIds: ['r1'],
    spectatorIds: ['s'],
  });
  const spectator = spectatorSockets.get('s');

  await send(match, spectator, 'query_runners');

  // **والحارس على الدور لا على الفتح:** فتح الباب للهارب (د٩) يجب ألّا يفتحه
  // للمتفرج، والفحص على **الرموز المسموح بها** لا على «ما ليس حارساً» هو ما
  // يجعل هذا صحيحاً بالبناء لا بالمصادفة.
  assert.equal(lastError(spectator), 'not_allowed', 'المتفرج لا يسأل عن الهاربين');
}

async function test_snapshot_exposes_the_runner_count() {
  const { match, owner } = await startLiveMatch({ runnerIds: ['r1', 'r2'] });

  assert.equal(lastSnapshot(owner).runnerCount, 2, 'عدد الهاربين يجب أن يُصدَّر في اللقطة');

  // **ولا يُترك الرقم بلا حقيقة:** الإقصاء يمرّ بمساره الحقيقي
  // (`runnerDefeated`) لا بكتابة `health = 0` يدوياً — فالكتابة اليدوية
  // **لا تبثّ لقطة**، فيبقى المقبس على آخر لقطة قديمة ويمرّ الحكم كاذباً
  // في الاتجاهين. (وهذا ما حدث فعلاً في أول كتابة لهذه الحراسة.)
  await match.runnerDefeated('r1');

  assert.equal(match.game.players.r1.role, 'spectator', 'المُقصى يجب أن يصير متفرّجاً');
  assert.equal(lastSnapshot(owner).runnerCount, 1, 'العدد يجب أن يتبع الإقصاء');
}

// ─────────────────────────────────────────────────────────────────────────────

const tests = [
  test_activating_speed_arms_its_own_expiry_deadline,
  test_activating_invisibility_arms_its_own_expiry_deadline,
  test_expired_speed_is_announced_and_cleared,
  test_expired_invisibility_is_announced_and_cleared,
  test_effect_before_its_deadline_is_left_alone,
  test_expired_deadline_is_not_re_armed_into_an_alarm_storm,
  test_two_players_effects_expire_independently,
  test_snapshot_reports_effect_state_authoritatively,
  test_runner_may_query_the_live_runners,
  test_spectator_may_not_query_the_runners,
  test_snapshot_exposes_the_runner_count,
];

let failed = 0;
for (const test of tests) {
  try {
    await test();
    console.log(`  ✓ ${test.name}`);
  } catch (error) {
    failed += 1;
    console.error(`  ✗ ${test.name}`);
    console.error(`      ${error.message}`);
  }
}

if (failed) {
  console.error(`\nفشل ${failed} من ${tests.length} حراسة في التأثيرات الزمنية.`);
  process.exit(1);
}
console.log(`\nنجحت ${tests.length} حراسة في التأثيرات الزمنية.`);
