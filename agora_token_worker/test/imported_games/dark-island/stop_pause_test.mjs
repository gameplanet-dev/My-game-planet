// حراسات أوامر المالك على مباراة جزيرة الظلام الجارية.
//
// وهذه الحراسات وُلدت من بلاغ نصّي واحد: **«عندما نبدأ المباراة لا يمكننا
// إيقافها في جزيرة الظلام»** — بينما حجر ورقة مقص يعرف «إيقاف اللعبة» و«إيقاف
// مؤقت». والسبب لم يكن في الواجهة بل في الخادم: موزّع الرسائل لم يكن يعرف
// `stop_game` ولا `pause_game` ولا `resume_game` أصلاً.
//
// **وما يُقاس هنا ثلاثة أشياء، وكلها تسقط لو حُذف سطر واحد:**
//
// 1. **الإيقاف المؤقت يُلغي الإنذار.** لو بقي لاستيقظ في موعده والمباراة
//    موقوفة، فنفّذ ما في `_alarm`: أقصى من لم يقفز من الطائرة، وأنهى السرعة
//    والاختفاء — أي أن الإيقاف نفّذ **عكس مقصوده**.
// 2. **الاستئناف يُزحزح كل موعد زمني** بمقدار ما دام الإيقاف. وهذا هو الفرق
//    بين «إيقاف» و«تأجيل انفجار»: المهل في هذه اللعبة ساعاتُ جدار لا عدّادات،
//    فبلا زحزحة صارت كلها في الماضي لحظة الاستئناف.
// 3. **الإيقاف النهائي يُعيد المباراة إلى حال ما قبل البدء** — وإلا بقي دور
//    كل لاعب `guardian`/`runner`، فرفض `startMatch` المباراة التالية
//    بـ`invalid_start_setup` إلى الأبد. وهو العطل نفسه الذي أُصلح في `isLive`.
import assert from 'node:assert/strict';

const { DarkIslandMatchObject } = await import(
  new URL('../../../src/imported_games/dark-island/match.js', import.meta.url),
).catch(() => import('../worker/match.js'));

globalThis.WebSocket = { OPEN: 1 };

class MemoryStorage {
  constructor() { this.values = new Map(); this.alarm = null; this.alarmCalls = []; this.deleteCalls = 0; }
  async get(key) { return this.values.get(key); }
  async put(key, value) { this.values.set(key, structuredClone(value)); }
  async setAlarm(value) { this.alarm = value; this.alarmCalls.push(value); }
  /// **و`deleteAlarm` ليست تفصيلاً في الحارس:** لو لم تكن موجودة لرمى الخادم
  /// عند الإيقاف، فكان الفشل ظاهراً هنا لا في الإنتاج.
  async deleteAlarm() { this.alarm = null; this.deleteCalls += 1; }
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

function eventNames(socket) {
  return socket.sent
    .filter((message) => message.type === 'event')
    .map((message) => message.payload.name);
}

function lastSnapshot(socket) {
  return socket.sent.filter((message) => message.type === 'snapshot').at(-1)?.payload ?? null;
}

/// مباراة جارية بحارس `g` وهارب `r` — بلا بوتات، فمهلة الإنزال مُجدَّلة.
async function startLiveMatch() {
  const { match, state } = makeMatch();
  const owner = register(match);
  const runner = register(match);
  match.clients.get(owner).isOwner = true;
  await send(match, owner, 'join', { userId: 'g', role: 'pending' }, 'join-g');
  await send(match, runner, 'join', { userId: 'r', role: 'pending' }, 'join-r');
  await send(match, owner, 'start', {
    ownerId: 'g', guardianId: 'g', runnerIds: ['r'], spectatorIds: [],
  });
  return { match, state, owner, runner };
}

// ─────────────────────────────────────────────────────────────────────────────
// ١) الإيقاف المؤقت: يُلغي الإنذار، ويُصدَّر في اللقطة، ويرفض الأوامر
// ─────────────────────────────────────────────────────────────────────────────

async function test_pause_clears_the_alarm_and_announces() {
  const { match, state, owner, runner } = await startLiveMatch();
  assert.notEqual(state.storage.alarm, null, 'المباراة الجارية يجب أن تُجدَّل');

  await send(match, owner, 'pause_game');

  assert.equal(match.game.paused, true, 'الإيقاف المؤقت لم يُضبط');
  assert.notEqual(match.game.pausedAt, null, 'بلا `pausedAt` لا يُقاس مقدار الإيقاف');
  assert.equal(state.storage.alarm, null, 'الإنذار باقٍ — سيستيقظ والمباراة موقوفة');
  assert.ok(eventNames(runner).includes('game_paused'), 'الهارب لم يُعلَم بالإيقاف');
  assert.equal(lastSnapshot(runner)?.paused, true, 'اللقطة لم تحمل `paused`');
}

async function test_paused_snapshot_status_is_paused_not_finished() {
  const { match, owner, runner } = await startLiveMatch();
  await send(match, owner, 'pause_game');
  const snapshot = lastSnapshot(runner);
  // **و`started` تبقى صحيحة أثناء الإيقاف.** ولو صُفّرت لَعُدّت المباراة
  // **غير جارية** في الغرفة المشتركة: عادت مؤثرات الخلفية، واختفت أزرار
  // المالك، وتعذّر الاستئناف من الشاشة أصلاً.
  assert.equal(snapshot.started, true, '`started` صُفّرت — المباراة خرجت من «جارية»');
  assert.equal(snapshot.winnerId, null, 'الإيقاف المؤقت أعلن فائزاً');
}

async function test_moves_and_cards_are_refused_while_paused() {
  const { match, owner, runner } = await startLiveMatch();
  // الهارب يقفز أولاً حتى يصير الأمر الذي نفحصه هو الحركة لا الإنزال.
  await send(match, runner, 'jump_from_plane');
  await send(match, owner, 'pause_game');

  for (const [type, payload] of [
    ['move', { direction: 'forward', distance: 1 }],
    ['use_card', { card: 'attack' }],
    ['claim_encounter', {}],
    ['claim_airdrop', {}],
    ['jump_from_plane', {}],
  ]) {
    runner.sent.length = 0;
    await send(match, runner, type, payload);
    assert.equal(
      lastError(runner),
      'match_paused',
      `${type} نُفِّذ والمباراة موقوفة — الإيقاف لا يحمي`,
    );
  }
}

async function test_queries_still_work_while_paused() {
  const { match, owner, runner } = await startLiveMatch();
  await send(match, owner, 'pause_game');
  runner.sent.length = 0;
  await send(match, runner, 'query_runners');
  // **الاستعلام قراءةٌ لا كتابة، والموقوف يحتاج أن يعرف أين الآخرون.**
  assert.equal(lastError(runner), null, 'الاستعلام رُفض أثناء الإيقاف');
  assert.ok(eventNames(runner).includes('runners_query_result'), 'لا جواب للاستعلام');
}

async function test_resume_and_stop_stay_possible_while_paused() {
  const { match, owner } = await startLiveMatch();
  await send(match, owner, 'pause_game');
  owner.sent.length = 0;
  await send(match, owner, 'resume_game');
  // **ولو رُفض الاستئناف لصار الإيقاف قفلاً بلا مفتاح.**
  assert.equal(lastError(owner), null, 'الاستئناف مرفوض');
  assert.equal(match.game.paused, false);
  assert.ok(eventNames(owner).includes('game_resumed'), 'لا إعلان استئناف');
}

async function test_non_owner_cannot_pause() {
  const { match, runner } = await startLiveMatch();
  runner.sent.length = 0;
  await send(match, runner, 'pause_game');
  assert.equal(lastError(runner), 'owner_required');
  assert.equal(match.game.paused, false, 'غير المالك أوقف المباراة');
}

async function test_pause_outside_a_live_match_is_silent() {
  const { match } = makeMatch();
  const owner = register(match);
  match.clients.get(owner).isOwner = true;
  await send(match, owner, 'join', { userId: 'g', role: 'pending' }, 'join-g');
  owner.sent.length = 0;
  await send(match, owner, 'pause_game');
  // **صمتٌ لا خطأ:** الزرّ لا يُعرض إلا والمباراة جارية، فالوصول هنا يعني
  // عميلاً قديماً لا يعني اللاعب — وإسماعه فشلاً في لحظة نجاح فعله أسوأ.
  assert.equal(lastError(owner), null);
  assert.equal(match.game.paused, false);
}

// ─────────────────────────────────────────────────────────────────────────────
// ٢) الاستئناف يُزحزح المواعيد — «إيقاف» لا «تأجيل انفجار»
// ─────────────────────────────────────────────────────────────────────────────

async function test_shift_deadlines_moves_every_field() {
  const { match } = await startLiveMatch();
  const runner = match.game.players.r;
  const base = Date.now();
  match.game.planeDrop = { active: true, endsAt: base + 1000, jumpedRunnerIds: [], runnerOrder: ['r'] };
  match.game.attackLock = { kind: 'attack', until: base + 2000 };
  match.game.airdropSpawnAt = base + 3000;
  match.game.airdrop = { region: 'north', distance: 5, reward: 'speed', claimed: false, endsAt: base + 4000 };
  match.game.botActionAt = base + 5000;
  runner.cards = { speedUntil: base + 6000, invisibilityUntil: base + 7000 };
  runner.immuneUntil = base + 8000;

  match.shiftDeadlines(1000);

  const shifted = {
    planeDrop: match.game.planeDrop.endsAt,
    attackUntil: match.game.attackLock.until,
    airdropSpawnAt: match.game.airdropSpawnAt,
    airdropEndsAt: match.game.airdrop.endsAt,
    botActionAt: match.game.botActionAt,
    speedUntil: runner.cards.speedUntil,
    invisibilityUntil: runner.cards.invisibilityUntil,
    immuneUntil: runner.immuneUntil,
  };
  for (const [name, value] of Object.entries(shifted)) {
    assert.equal(
      Number.isFinite(value),
      true,
      `${name} ليس رقماً بعد الزحزحة (${value})`,
    );
  }
  assert.equal(shifted.planeDrop, base + 2000, 'موعد إنزال الطائرة لم يُزحزح');
  assert.equal(shifted.attackUntil, base + 3000, 'قفل الهجوم لم يُزحزح');
  assert.equal(shifted.airdropSpawnAt, base + 4000, 'موعد الإمداد لم يُزحزح');
  assert.equal(shifted.airdropEndsAt, base + 5000, 'نهاية الإمداد لم تُزحزح');
  assert.equal(shifted.botActionAt, base + 6000, 'موعد البوتات لم يُزحزح');
  assert.equal(shifted.speedUntil, base + 7000, 'مدّة السرعة لم تُزحزح');
  assert.equal(shifted.invisibilityUntil, base + 8000, 'مدّة الاختفاء لم تُزحزح');
  assert.equal(shifted.immuneUntil, base + 9000, 'التحصين لم يُزحزح');
}

async function test_shift_ignores_non_positive_delta() {
  const { match } = await startLiveMatch();
  const before = match.game.planeDrop.endsAt;
  match.shiftDeadlines(0);
  match.shiftDeadlines(-500);
  match.shiftDeadlines(null);
  assert.equal(match.game.planeDrop.endsAt, before, 'زحزحة بلا مقدار غيّرت الموعد');
}

async function test_resume_shifts_by_the_paused_duration() {
  const { match, owner } = await startLiveMatch();
  const originalEndsAt = match.game.planeDrop.endsAt;
  await send(match, owner, 'pause_game');
  // إيقاف بمقدار معلوم: نُقدّم `pausedAt` في الماضي بدل الانتظار الحقيقي.
  match.game.pausedAt = Date.now() - 400;
  await send(match, owner, 'resume_game');

  const delta = match.game.planeDrop.endsAt - originalEndsAt;
  assert.ok(
    delta >= 380 && delta <= 700,
    `الزحزحة ${delta} ملّي ثانية خارج مدى الإيقاف (٤٠٠±) — المواعيد لم تُزحزح بمقدار الإيقاف`,
  );
  assert.notEqual(match.state.storage.alarm, null, 'الاستئناف لم يُعد الجدولة');
}

async function test_plane_crash_does_not_fire_while_paused() {
  const { match, owner } = await startLiveMatch();
  await send(match, owner, 'pause_game');
  // مهلة الإنزال صارت في الماضي، ثم انطلق إنذار شاذّ.
  match.game.planeDrop.endsAt = Date.now() - 1000;
  await match._alarm();
  // **ولا يُقصى أحد:** الإيقاف يوقف الزمن، فمهلةٌ «مضت» أثناءه لم تمض فعلاً.
  assert.equal(match.game.players.r.health > 0, true, 'انهيار الطائرة وقع والمباراة موقوفة');
  assert.equal(match.game.winnerId, null, 'المباراة حُسمت أثناء الإيقاف');
}

// ─────────────────────────────────────────────────────────────────────────────
// ٣) الإيقاف النهائي: تُلغى المباراة وتُبدأ أخرى
// ─────────────────────────────────────────────────────────────────────────────

async function test_stop_resets_the_room_and_announces() {
  const { match, state, owner, runner } = await startLiveMatch();
  await send(match, owner, 'stop_game');

  assert.equal(match.game.started, false, 'الإيقاف النهائي أبقى المباراة «بدأت»');
  assert.equal(match.game.winnerId, null, 'الإيقاف النهائي أعلن فائزاً كاذباً');
  assert.equal(match.game.guardianId, null, 'الحارس لم يُنزع');
  assert.equal(state.storage.alarm, null, 'إنذار المباراة الملغاة باقٍ');
  assert.ok(eventNames(runner).includes('game_stopped'), 'اللاعب لم يُعلَم بالإيقاف');
  assert.equal(lastSnapshot(runner)?.started, false, 'اللقطة تُعلن مباراة قائمة');
}

async function test_stop_lets_the_next_match_start() {
  const { match, owner, runner } = await startLiveMatch();
  await send(match, owner, 'stop_game');
  // **وهذا هو جوهر العطل:** لولا `preparePlayersForNewMatch` لبقيت الأدوار
  // `guardian`/`runner`، فرفض البدء التالي بـ`invalid_start_setup`.
  assert.equal(match.game.players.g.role, 'pending', 'دور الحارس لم يُعَد');
  assert.equal(match.game.players.r.role, 'pending', 'دور الهارب لم يُعَد');

  owner.sent.length = 0;
  await send(match, owner, 'start', {
    ownerId: 'g', guardianId: 'g', runnerIds: ['r'], spectatorIds: [],
  });
  assert.equal(lastError(owner), null, 'المباراة التالية مرفوضة بعد الإيقاف');
  assert.equal(match.game.started, true);
  assert.equal(match.game.phase, 1, 'المباراة التالية بدأت في مرحلة قديمة');
  assert.ok(eventNames(owner).includes('started'));
  assert.notEqual(match.state.storage.alarm, null, 'المباراة الجديدة بلا جدولة');
  void runner;
}

async function test_stop_outside_a_live_match_is_silent() {
  const { match, owner } = await startLiveMatch();
  await send(match, owner, 'stop_game');
  owner.sent.length = 0;
  await send(match, owner, 'stop_game');
  assert.equal(lastError(owner), null, 'إيقاف مباراة ملغاة أعلن فشلاً');
}

async function test_non_owner_cannot_stop() {
  const { match, runner } = await startLiveMatch();
  runner.sent.length = 0;
  await send(match, runner, 'stop_game');
  assert.equal(lastError(runner), 'owner_required');
  assert.equal(match.game.started, true, 'غير المالك أوقف المباراة');
}

const tests = [
  test_pause_clears_the_alarm_and_announces,
  test_paused_snapshot_status_is_paused_not_finished,
  test_moves_and_cards_are_refused_while_paused,
  test_queries_still_work_while_paused,
  test_resume_and_stop_stay_possible_while_paused,
  test_non_owner_cannot_pause,
  test_pause_outside_a_live_match_is_silent,
  test_shift_deadlines_moves_every_field,
  test_shift_ignores_non_positive_delta,
  test_resume_shifts_by_the_paused_duration,
  test_plane_crash_does_not_fire_while_paused,
  test_stop_resets_the_room_and_announces,
  test_stop_lets_the_next_match_start,
  test_stop_outside_a_live_match_is_silent,
  test_non_owner_cannot_stop,
];

for (const test of tests) {
  await test();
  console.log(`  ✓ ${test.name}`);
}
console.log('stop_pause_test.mjs: all assertions passed');
