// حراسات العطلين ١ و٢ في «جزيرة الظلام»: قفل الهجوم المتجمّد، وخانة الإنذار الواحدة.
//
// **العطل ١ — التجمّد بعد أول ضربة:**
//
// كان `useAttack` يرفض أي هجوم لمجرّد أن `attackLock.kind === "attack"` **دون
// أن ينظر في `until`**. وفي مباراة بلا بوتات لا شيء يُشغّل `_alarm` بعد
// ثانيتَي القفل: `useAttack` لم تكن تُجدول إنذاراً (و`emitEvents` تبثّ ولا
// تجدول)، و`scheduleBotAction` تعود فوراً عند غياب البوتات. فيبقى القفل في
// الحالة أبداً، ويُرفض كل هجوم بعده بـ`retryAfterMs: 0` — أي برسالة تقول
// «انتظر صفراً» ثم لا تقبل شيئاً. والهارب يفقد مخرجه الوحيد للهجوم في المراحل
// ١–٣ بعد ضربة واحدة.
//
// **والعلاج جزءان لا جزء:** مسحٌ للقفل المنتهي **قبل** الفحص، وجدولةٌ للقفل
// الجديد **بعد** ضبط `until`. ولو أُصلح أحدهما وحده لبقي نصف العطل: المسح بلا
// جدولة يُنجي من هاجم بعد ثانيتين بنفسه، ويُبقي من انتظر `attack_available`
// صامتاً؛ والجدولة بلا مسح تُنقذ مباراة البوتات وتترك مباراة البشر كما هي.
//
// **العطل ٢ — الإنذار خانة واحدة:**
//
// `state.storage.setAlarm` خانة واحدة: من يكتب آخراً يمحو ما قبله. وكانت ستة
// مواضع تكتب فيها مباشرةً (موعد البوت ×٢ · بدء الاشتباك · الضربة التالية ·
// جدولة الصندوق · إنشاء الصندوق)، فكلٌّ منها يمحو موعداً أقرب كُتب قبله. فمثلاً
// صندوق يُجدَّل بعد ٣٠ ثانية كان يمحو ضربة اشتباك بعد ثانيتين ⇒ **لا ضربة ثانية
// ولا إعلانها**، والاشتباك يتجمّد بلا سبب مسموع.
//
// **والحراسة على مستويين، ولا يُغني أحدهما عن الآخر:**
//   · بنيوي: `storage.setAlarm` لا يظهر في الملف كله إلا داخل `scheduleNextAlarm`،
//     وكل حقل زمني مذكور في قائمتها. وهذا يمنع **عودة** الكتابة المباشرة.
//   · سلوكي: يُقاس أن موعداً أقرب يبقى بعد جدولة أبعد، وأن الضربة والصندوق
//     يُنفَّذان في موعدهما فعلاً.
//
// **ولماذا الإعادة إلى الماضي مقبولة هنا؟** لأن ما يُقاس هو **أيّ موعد تسلّح**،
// لا مرور الزمن. والانتظار الحقيقي (٣٠ ثانية للصندوق) يجعل الحراسة بطيئة
// وهشّة بلا أن يقيس شيئاً إضافياً. والمقابل: أن كل إعادة تأريخ هنا يقابلها
// فحصٌ على القيمة نفسها قبلها (أن الموعد كان صحيحاً حين كُتب).
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';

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

function lastErrorPayload(socket) {
  const message = socket.sent.at(-1);
  return message?.type === 'error' ? message.payload : null;
}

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

/// مباراة جارية بشرية بالكامل — **بلا بوت واحد**.
///
/// وهذا شرط العطل نفسه لا تسهيلاً: في مباراة البوتات يُشغّل `scheduleBotAction`
/// الإنذار باستمرار، فيُمسح القفل المنتهي في `_alarm` ولو بقي الفحص ناقصاً.
/// فالعطل لا يظهر إلا حيث لا بوتات — وهو حال اللعب البشري الكامل.
async function startHumanMatch({ runnerIds = ['r'] } = {}) {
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

  await send(match, owner, 'start', { ownerId: 'g', guardianId: 'g', runnerIds });
  assert.equal(lastError(owner), null, 'البدء يجب أن ينجح');

  for (const id of runnerIds) {
    await send(match, runnerSockets.get(id), 'jump_from_plane', {}, `jump-${id}`);
  }
  assert.equal(match.game.planeDrop.active, false, 'الهبوط يجب أن ينتهي بعد قفز الجميع');

  // **ولا بوتات ولا صندوق ولا موعد بوت** — فتبقى خانة الإنذار لقفل الهجوم وحده،
  // ويصير الحكم على «هل جُدِّل القفل؟» دقيقاً بلا متغيّرات مزاحمة.
  match.game.airdropSpawnAt = null;
  match.game.botActionAt = null;

  return { match, state, owner, runnerSockets };
}

/// يضع الهارب والحارس في مواجهة مشروعة: منطقة واحدة، مسافة ≤ ١٠، اتجاه صحيح.
function faceGuardian(match, runnerId = 'r') {
  const runner = match.game.players[runnerId];
  const guardian = match.game.players[match.game.guardianId];
  guardian.region = 'north';
  guardian.distance = 8;
  guardian.direction = 'forward';
  runner.region = 'north';
  runner.distance = 5;
  runner.direction = 'forward';
  // **والتحصين يُلغى صراحةً:** الهبوط يمنح لحظتين محصّنتين، وبقاؤه يجعل الحراسة
  // تقيس التحصين لا القفل.
  runner.immuneUntil = null;
  return { runner, guardian };
}

// ─────────────────────────────────────────────────────────────────────────────
// ١) القفل المتجمّد — الضربة الثانية بعد ثانيتين تمرّ
// ─────────────────────────────────────────────────────────────────────────────

async function test_first_attack_arms_the_lock_deadline() {
  const { match, state, runnerSockets } = await startHumanMatch();
  const { guardian } = faceGuardian(match);
  const before = guardian.health;

  await send(match, runnerSockets.get('r'), 'use_card', { card: 'attack' });

  assert.equal(lastError(runnerSockets.get('r')), null, 'الهجوم الأول يجب أن ينجح');
  assert.equal(guardian.health, before - 1, 'الضربة الأولى يجب أن تنقص صحة الحارسة');

  const lock = match.game.attackLock;
  assert.equal(lock?.kind, 'attack', 'القفل الجديد يجب أن يكون قفل هجوم');
  assert.equal(typeof lock.until, 'number', 'القفل بلا `until` لا يمكن أن ينتهي');

  // **جوهر الإصلاح:** القفل الجديد يُسلَّح في خانة الإنذار. ولو حُذف نداء
  // `scheduleNextAlarm` من `useAttack` لسقط هذا الحكم — ولا مسار آخر يسلّحه في
  // مباراة بلا بوتات.
  assert.equal(
    state.storage.alarm,
    lock.until,
    'قفل الهجوم لم يُجدَّل ⇒ لا `_alarm` يمسحه، فيتجمّد الهجوم أبداً',
  );
}

async function test_second_attack_after_the_lock_expires_succeeds() {
  const { match, runnerSockets } = await startHumanMatch();
  const { runner, guardian } = faceGuardian(match);

  await send(match, runnerSockets.get('r'), 'use_card', { card: 'attack' });
  assert.equal(lastError(runnerSockets.get('r')), null);
  const afterFirst = guardian.health;

  // **>٢ ثانية فعلياً:** القفل ومهلة الضربة معاً. ولا يُعاد تأريخ أحدهما وحده،
  // لأن `attackCooldownRemaining` تأخذ الأقصى بينهما — فإبقاء `lastAttackAt`
  // حديثاً يجعل الرفض مشروعاً بمهلة الضربة، ويُخفي عطل القفل.
  const twoSecondsAgo = Date.now() - 2001;
  match.game.attackLock.until = twoSecondsAgo;
  runner.lastAttackAt = twoSecondsAgo;

  await send(match, runnerSockets.get('r'), 'use_card', { card: 'attack' });

  assert.equal(
    lastError(runnerSockets.get('r')),
    null,
    `الهجوم الثاني رُفض بـ${lastError(runnerSockets.get('r'))} — القفل المنتهي لم يُمسح قبل الفحص`,
  );
  assert.equal(guardian.health, afterFirst - 1, 'الضربة الثانية يجب أن تصل');
  assert.notEqual(match.game.attackLock?.until, twoSecondsAgo, 'القفل يجب أن يُجدَّد بموعد جديد');
}

async function test_expired_lock_is_cleared_not_reported_as_zero_wait() {
  const { match, runnerSockets } = await startHumanMatch();
  const { runner } = faceGuardian(match);

  // **الحالة التي رآها اللاعب:** قفل بقي في الحالة بعد انتهاء موعده (لأن لا
  // أحد مسحه). الرفض حينها كان `one_attack_locked` مع `retryAfterMs: 0` — رسالة
  // تقول «انتظر صفراً» ثم لا تقبل شيئاً.
  match.game.attackLock = { kind: 'attack', userId: 'r', until: Date.now() - 5000 };
  runner.lastAttackAt = Date.now() - 5000;

  await send(match, runnerSockets.get('r'), 'use_card', { card: 'attack' });

  assert.equal(
    lastError(runnerSockets.get('r')),
    null,
    'القفل المنتهي لا يجوز أن يمنع هجوماً — وقد مُنع',
  );
  assert.notEqual(lastErrorPayload(runnerSockets.get('r'))?.code, 'one_attack_locked');
}

async function test_alarm_announces_that_attack_is_available_again() {
  const { match, state, runnerSockets, owner } = await startHumanMatch();
  faceGuardian(match);

  await send(match, runnerSockets.get('r'), 'use_card', { card: 'attack' });
  const callsBeforeAlarm = state.storage.alarmCalls.length;

  // الموعد صار ماضياً ثم يُنفَّذ الإنذار — وهو المسار الحقيقي بعد ثانيتين.
  const expiredAt = Date.now() - 1;
  match.game.attackLock.until = expiredAt;
  await match._alarm();

  assert.equal(match.game.attackLock, null, 'القفل المنتهي يجب أن يُمسح في `_alarm`');
  assert.equal(
    eventsOf(runnerSockets.get('r'), 'attack_available').length,
    1,
    'لم يُعلَن `attack_available` ⇒ اللاعب لا يعرف أن هجومه عاد',
  );
  // **والحارس يسمع أيضاً:** القفل يخصّه كما يخصّ المهاجم (هو من يُضرب).
  assert.equal(eventsOf(owner, 'attack_available').length, 1);
  // **ولا يُعاد تسليح موعد ميت:** بلا مسح الحقل يعود الإنذار إلى اللحظة نفسها
  // في كل مرة ⇒ عاصفة إنذارات. فبعد المسح لا يُسلَّح الموعد المنتهي من جديد.
  const callsAfterAlarm = state.storage.alarmCalls.slice(callsBeforeAlarm);
  assert.ok(
    !callsAfterAlarm.includes(expiredAt),
    `أُعيد تسليح الموعد المنتهي (${expiredAt}) ⇒ عاصفة إنذارات`,
  );
}

async function test_lock_still_blocks_within_its_two_seconds() {
  const { match, runnerSockets } = await startHumanMatch();
  faceGuardian(match);

  await send(match, runnerSockets.get('r'), 'use_card', { card: 'attack' });
  await send(match, runnerSockets.get('r'), 'use_card', { card: 'attack' });

  // **الحارس على الاتجاه المعاكس:** لو أُزيل القفل كلّه «إصلاحاً» لمرّ هذا
  // الفحص، ولصار الهارب يضرب بلا حدّ. فالإصلاح مسحُ **المنتهي** لا إلغاء القفل.
  assert.equal(lastError(runnerSockets.get('r')), 'one_attack_locked');
  assert.ok(
    lastErrorPayload(runnerSockets.get('r')).data.retryAfterMs > 0,
    'المهلة المتبقية يجب أن تكون موجبة داخل الثانيتين',
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// ٢) خانة الإنذار الواحدة — بنيوي
// ─────────────────────────────────────────────────────────────────────────────

async function readMatchSource() {
  return readFile(
    new URL('../../../src/imported_games/dark-island/match.js', import.meta.url),
    'utf8',
  );
}

function normalize(source) {
  return source.replace(/\s+/g, ' ');
}

function bodyOf(source, signature) {
  const start = source.indexOf(signature);
  assert.notEqual(start, -1, `لم أجد ${signature} في match.js`);
  const end = source.indexOf('\n  }', start);
  assert.notEqual(end, -1, `لم أجد نهاية ${signature}`);
  return source.slice(start, end);
}

async function test_set_alarm_is_called_only_from_schedule_next_alarm() {
  const source = await readMatchSource();
  const calls = [...source.matchAll(/storage\.setAlarm\s*\(/g)];
  assert.equal(
    calls.length,
    1,
    `\`storage.setAlarm\` يُنادى ${calls.length} مرة — خانة واحدة لا تحتمل أكثر من كاتب`,
  );
  const body = bodyOf(source, 'scheduleNextAlarm() {');
  assert.ok(
    body.includes('storage.setAlarm('),
    'النداء الوحيد ليس داخل `scheduleNextAlarm` — فهو يمحو مواعيد غيره',
  );
}

async function test_every_time_field_is_registered_in_the_single_slot() {
  const source = await readMatchSource();
  const body = normalize(bodyOf(source, 'scheduleNextAlarm() {'));
  // **كل حقل زمني في اللعبة يجب أن يظهر هنا**، وإلا بقي موعده بلا من ينفّذه
  // (وهو ع٣: مهلة الإنزال مكتوبة ولا أحد يستيقظ لها).
  const fields = [
    'this.game.planeDrop?.active ? this.game.planeDrop.endsAt : null',
    'this.game.attackLock?.kind === "attack" ? this.game.attackLock.until : null',
    'this.game.attackLock?.kind === "engagement" ? this.game.attackLock.nextStrikeAt : null',
    'this.game.airdropSpawnAt',
    'this.game.airdrop && !this.game.airdrop.claimed ? this.game.airdrop.endsAt : null',
    'this.game.botActionAt',
    'p.cards?.speedUntil',
    'p.cards?.invisibilityUntil',
  ];
  for (const field of fields) {
    assert.ok(
      body.includes(normalize(field)),
      `الحقل الزمني «${field}» غائب عن قائمة الاستحقاقات ⇒ موعده لن يُنفَّذ`,
    );
  }
}

async function test_every_registered_field_has_a_clearing_path() {
  const source = await readMatchSource();
  const alarmBody = normalize(bodyOf(source, 'async _alarm() {'));
  const strikeBody = normalize(bodyOf(source, 'async applyStrikeIfDue() {'));
  const botBody = normalize(bodyOf(source, 'async runDueBotAction() {'));
  // **والشرط الثاني على من يكتب حالة زمنية:** أن يكون في `_alarm` من **يمسحها**.
  // وإلا بقيت أصغر عنصر في الجدولة، فعاد الإنذار إلى اللحظة نفسها أبداً.
  //
  // **و`where` تسمّي الدالة التي تحوي الماسح لا `_alarm` وحدها:** بعض الماسحات
  // في دوال تناديها `_alarm` (`applyStrikeIfDue` للضربة التالية، و`runDueBotAction`
  // لموعد البوت). فالحراسة تقيس **سلسلة النداء** لا الموضع الحرفي — وإلا لَحرسَت
  // تنظيماً لا سلوكاً.
  const clearers = [
    { name: 'planeDrop.endsAt', needle: 'await this.finishPlaneDrop()', where: alarmBody },
    { name: 'attackLock.until', needle: 'this.game.attackLock = null', where: alarmBody },
    { name: 'attackLock.nextStrikeAt', needle: 'lock.nextStrikeAt = now()', where: strikeBody },
    { name: 'airdropSpawnAt', needle: 'this.game.airdropSpawnAt = null', where: alarmBody },
    { name: 'airdrop.endsAt', needle: 'this.game.airdrop = null', where: alarmBody },
    { name: 'speedUntil', needle: 'expireEffect(player, "speed")', where: alarmBody },
    { name: 'invisibilityUntil', needle: 'expireEffect(player, "invisibility")', where: alarmBody },
    { name: 'botActionAt', needle: 'this.game.botActionAt = null', where: botBody },
  ];
  for (const clearer of clearers) {
    assert.ok(
      clearer.where.includes(clearer.needle),
      `لا ماسح لـ«${clearer.name}» ⇒ الإنذار يعود إلى اللحظة نفسها أبداً`,
    );
  }
  // **والربط بين الماسح والمنفّذ:** ماسحٌ في دالة لا تناديها `_alarm` كودٌ ميت.
  assert.ok(
    alarmBody.includes('await this.runDueBotAction()'),
    '`_alarm` لا تنادي `runDueBotAction` ⇒ ماسح موعد البوت لا يُنفَّذ أبداً',
  );
  assert.ok(
    alarmBody.includes('await this.applyStrikeIfDue()'),
    '`_alarm` لا تنادي `applyStrikeIfDue` ⇒ ضربة الاشتباك لا تقع أبداً',
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// ٣) خانة الإنذار الواحدة — سلوكي
// ─────────────────────────────────────────────────────────────────────────────

async function test_airdrop_during_engagement_keeps_the_nearest_alarm() {
  const { match, state } = await startHumanMatch();
  const { runner } = faceGuardian(match);
  match.game.phase = 2;

  await match.startEngagement('r');
  const nextStrikeAt = match.game.attackLock.nextStrikeAt;
  assert.equal(state.storage.alarm, nextStrikeAt, 'الاشتباك يجب أن يسلّح ضربته الأولى');

  // **الصندوق بعد ٣٠ ثانية، والضربة بعد ثانيتين.** الكتابة المباشرة كانت تمحو
  // الضربة، فيتجمّد الاشتباك بلا ضربة ثانية ولا إعلان.
  match.scheduleAirdrop(2);
  assert.equal(
    state.storage.alarm,
    nextStrikeAt,
    'جدولة الصندوق محت موعد الضربة — خانة الإنذار كُتبت مباشرةً',
  );
  assert.ok(match.game.airdropSpawnAt > nextStrikeAt, 'موعد الصندوق يجب أن يبقى في حاله');
  assert.ok(runner.health > 0);
}

async function test_strike_executes_on_time_after_airdrop_was_scheduled() {
  const { match, state } = await startHumanMatch();
  const { runner } = faceGuardian(match);
  match.game.phase = 2;
  await match.startEngagement('r');
  match.scheduleAirdrop(2);

  const healthBefore = runner.health;
  match.game.attackLock.nextStrikeAt = Date.now() - 1;
  await match._alarm();

  assert.equal(runner.health, healthBefore - 1, 'الضربة لم تقع في موعدها — أُلغيت بجدولة الصندوق');
  assert.ok(match.game.attackLock?.nextStrikeAt > Date.now(), 'الضربة التالية يجب أن تُجدَّل');
  assert.equal(
    state.storage.alarm,
    match.game.attackLock.nextStrikeAt,
    'الضربة التالية لم تُسلَّح في الخانة',
  );
}

async function test_airdrop_spawns_on_time_while_engagement_is_live() {
  const { match, runnerSockets } = await startHumanMatch();
  faceGuardian(match);
  match.game.phase = 2;
  await match.startEngagement('r');
  match.game.airdropSpawnAt = Date.now() - 1;

  await match._alarm();

  assert.notEqual(match.game.airdrop, null, 'الصندوق لم يُنشأ في موعده');
  assert.equal(eventsOf(runnerSockets.get('r'), 'airdrop_spawned').length, 1);
  assert.equal(match.game.airdropSpawnAt, null, 'موعد الإنشاء يجب أن يُمسح بعد التنفيذ');
}

async function test_plane_drop_deadline_survives_an_airdrop_schedule() {
  // **النافذة التي قتلت هارباً بلا لعب:** أثناء الإنزال، جدولة موعد أبعد
  // (٣٠ ثانية للصندوق) كانت تمحو مهلة `planeDrop.endsAt` (١٠ ثوانٍ)، فلا يُقصى
  // من لم يقفز ولا يُنادى `finishPlaneDrop` — والمباراة تبقى «في الطائرة» أبداً.
  const { match, state } = await startHumanMatch({ runnerIds: ['r', 'r2'] });
  // إعادة إنزال حيّة لاختبار النافذة نفسها.
  match.game.planeDrop = {
    active: true,
    endsAt: Date.now() + 10000,
    jumpedRunnerIds: ['r'],
    runnerOrder: ['r', 'r2'],
  };
  match.game.airdropSpawnAt = Date.now() + 30000;
  await match.scheduleNextAlarm();

  assert.equal(
    state.storage.alarm,
    match.game.planeDrop.endsAt,
    'مهلة الإنزال لم تعد الأقرب في الخانة ⇒ الهارب الثاني يُقصى متأخراً أو لا يُقصى',
  );
}

// ─────────────────────────────────────────────────────────────────────────────

const tests = [
  test_first_attack_arms_the_lock_deadline,
  test_second_attack_after_the_lock_expires_succeeds,
  test_expired_lock_is_cleared_not_reported_as_zero_wait,
  test_alarm_announces_that_attack_is_available_again,
  test_lock_still_blocks_within_its_two_seconds,
  test_set_alarm_is_called_only_from_schedule_next_alarm,
  test_every_time_field_is_registered_in_the_single_slot,
  test_every_registered_field_has_a_clearing_path,
  test_airdrop_during_engagement_keeps_the_nearest_alarm,
  test_strike_executes_on_time_after_airdrop_was_scheduled,
  test_airdrop_spawns_on_time_while_engagement_is_live,
  test_plane_drop_deadline_survives_an_airdrop_schedule,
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
  console.error(`\nفشل ${failed} من ${tests.length} حراسة في قفل الهجوم وخانة الإنذار.`);
  process.exit(1);
}
console.log(`\nنجحت ${tests.length} حراسة في قفل الهجوم وخانة الإنذار.`);
