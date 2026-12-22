// مسارات إقصاء الهارب — ثلاثة مداخل، أثر واحد.
//
// كانت ثلاثة مسارات تُقصي الهارب، ومسار واحد منها **لا يُغيّر الدور**: انتقال
// المرحلة ٤ ← ٥ كان يضبط `health = 0` و`cards = null` ويترك `role = "runner"`.
// فبقيت الأرواح صفراً والدور يكذب، وترتّب على ذلك: صوت فوز كاذب لمن خرج من
// مرحلتين، وظهوره حيّاً في استعلام الحارسة «أين الهاربون؟» في المرحلة الخامسة.
//
// **والحارس هنا لا يفحص كل مسار على حدة**، بل يُقصي نفس اللاعب من المداخل
// الثلاثة **ويقارن الأثر**: لو اختلف مسار واحد عن الآخرين سقط الاختبار. وهذا
// هو الفرق بين «كل مسار يعمل» و«المسارات متطابقة» — والثاني هو المطلوب.
import assert from 'node:assert/strict';

const { DarkIslandMatchObject } = await import(
  new URL('../../../src/imported_games/dark-island/match.js', import.meta.url),
).catch(() => import('../worker/match.js'));

globalThis.WebSocket = { OPEN: 1 };

class MemoryStorage {
  constructor() { this.values = new Map(); this.alarm = null; }
  async get(key) { return this.values.get(key); }
  async put(key, value) { this.values.set(key, structuredClone(value)); }
  async setAlarm(value) { this.alarm = value; }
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

/// مباراة جارية بحارس (g) وهارِبَين (rA · rB)، بلا بوتات.
async function startedMatch() {
  const state = new FakeState();
  const match = new DarkIslandMatchObject(state, {});
  const owner = register(match);
  const runnerA = register(match);
  const runnerB = register(match);
  match.clients.get(owner).isOwner = true;
  await send(match, owner, 'join', { userId: 'g', role: 'pending' }, 'join-g');
  await send(match, runnerA, 'join', { userId: 'rA', role: 'pending' }, 'join-rA');
  await send(match, runnerB, 'join', { userId: 'rB', role: 'pending' }, 'join-rB');
  await send(match, owner, 'start', {
    ownerId: 'g', guardianId: 'g', runnerIds: ['rA', 'rB'], spectatorIds: [],
  }, 'start-1');
  assert.equal(lastError(owner), null, 'الإعداد: البدء يجب أن ينجح');
  return { match, state, owner, runnerA, runnerB };
}

/// الشكل الذي يجب أن يكون عليه **أي** هارب مُقصى — بلا استثناء.
function eliminatedShape(player) {
  return { health: player.health, cards: player.cards, role: player.role };
}

const EXPECTED_ELIMINATED = { health: 0, cards: null, role: 'spectator' };

// ─────────────────────────────────────────────────────────────────────────────
// ١) الأثر نفسه من المداخل الثلاثة
// ─────────────────────────────────────────────────────────────────────────────

async function test_all_three_paths_produce_the_same_eliminated_shape() {
  // المدخل الأول: الإقصاء بالضربات.
  const byStrikes = await startedMatch();
  await byStrikes.match.runnerDefeated('rB');
  const strikesShape = eliminatedShape(byStrikes.match.game.players.rB);

  // المدخل الثاني: انهيار الطائرة (rA قفز، rB لم يقفز).
  const byPlane = await startedMatch();
  await send(byPlane.match, byPlane.runnerA, 'jump_from_plane', {}, 'jump-rA');
  byPlane.match.game.planeDrop.endsAt = Date.now() - 100;
  await byPlane.match._alarm();
  const planeShape = eliminatedShape(byPlane.match.game.players.rB);

  // المدخل الثالث: انتقال المرحلة ٤ ← ٥ (rA المتأهّل، وrB خارج النهائي).
  const byPhase = await startedMatch();
  byPhase.match.game.phase = 4;
  await byPhase.match.guardianDefeated('rA');
  const phaseShape = eliminatedShape(byPhase.match.game.players.rB);

  assert.deepEqual(strikesShape, EXPECTED_ELIMINATED, 'مسار الإقصاء بالضربات');
  assert.deepEqual(planeShape, EXPECTED_ELIMINATED, 'مسار انهيار الطائرة');
  assert.deepEqual(
    phaseShape,
    EXPECTED_ELIMINATED,
    'مسار المرحلة ٤ ← ٥: هذا هو الشاذّ الذي كان يُبقي الدور runner',
  );
  assert.deepEqual(
    strikesShape,
    planeShape,
    'مساران يُقصيان الهارب بأثرين مختلفين',
  );
  assert.deepEqual(
    strikesShape,
    phaseShape,
    'مساران يُقصيان الهارب بأثرين مختلفين',
  );
}

async function test_phase_transition_keeps_the_finalist_alive() {
  const { match } = await startedMatch();
  match.game.phase = 4;
  await match.guardianDefeated('rA');
  assert.equal(match.game.phase, 5);
  assert.equal(match.game.finalistId, 'rA');
  // ولا يُقصى المتأهّل مع غيره: التصفير لا يجرف من بقي.
  assert.equal(match.game.players.rA.role, 'runner');
  assert.ok(match.game.players.rA.health > 0, 'المتأهّل يجب أن يبقى حيّاً');
  assert.equal(match.game.players.g.role, 'guardian');
}

// ─────────────────────────────────────────────────────────────────────────────
// ٢) الأثر المسموع: المُقصى لا يُعلَن حيّاً
// ─────────────────────────────────────────────────────────────────────────────

/// وهذا الحارس يقيس **توحيد الإقصاء** (الدور صار `spectator` فاستُبعد)، لا
/// الفلتر. وحراسة الفلتر وحده هي التالية — لأن التكذيب أثبت أن هذا الحارس
/// يمرّ حتى مع فلتر بلا `health`.
async function test_guardian_query_excludes_dead_runners() {
  const { match, owner, runnerB } = await startedMatch();
  match.game.phase = 4;
  await match.guardianDefeated('rA');   // rB خارج النهائي
  assert.equal(match.game.players.rB.role, 'spectator');

  await send(match, owner, 'query_runners', {}, 'query-1');
  const result = owner.sent.findLast(
    (message) => message.type === 'event' && message.payload.name === 'runners_query_result',
  );
  assert.ok(result, 'استعلام الحارسة يجب أن يردّ');
  const ids = result.payload.data.runners.map((runner) => runner.userId);
  assert.deepEqual(
    ids,
    ['rA'],
    'الاستعلام يعرض هارباً مُقصىً — معلومة كاذبة تُبنى عليها قرارات المطاردة',
  );
  assert.equal(
    ids.includes('rB'),
    false,
    'المُقصى ظهر في «أين الهاربون؟» رغم أن حياته صفر',
  );

  // ولا يتأثّر الحيّ: المتأهّل ما زال يُعلَن بموقعه.
  const finalist = result.payload.data.runners[0];
  assert.equal(typeof finalist.region, 'string');
  assert.equal(typeof finalist.distance, 'number');
  // والمُقصى أرواحه صفر فعلاً — لا أنه غائب عن الاستعلام فقط.
  assert.equal(match.game.players.rB.health, 0);
}

/// **حراسة دفاعية لحالة غير قانونية تُبنى يدوياً.**
///
/// وهذا الموضع كشفه التكذيب: أزلتُ `health > 0` من فلتر الاستعلام فمرّ الاختبار
/// — لأن توحيد الإقصاء (د٤) صار يجعل الدور `spectator` عند الإقصاء، فالدور وحده
/// يكفي في المسار الحقيقي. أي أن الحارس الأول كان يقيس التوحيد لا الفلتر.
///
/// والفلتر **يبقى** لأن الدور قد يكذب: مسار مستقبلي ينسى `markRunnerEliminated`
/// يعيد المعلومة الكاذبة صامتة. ولذلك تُبنى هنا الحالة التي ينتجها ذلك النسيان
/// (دور `runner` وحياة صفر) ويُطلب من الاستعلام ألا يعرضها. فهذا الحارس يفشل
/// حين يُزال الفلتر **وحده** — وهو ما لم يفعله الأول.
async function test_query_never_reports_a_dead_runner_even_if_the_role_lies() {
  const { match, owner } = await startedMatch();
  match.game.players.rB.health = 0;
  match.game.players.rB.cards = null;
  // الدور يُترك `runner` عن قصد — هذه هي «الكذبة» التي يحمي منها الفلتر.
  assert.equal(match.game.players.rB.role, 'runner');

  await send(match, owner, 'query_runners', {}, 'query-lying-role');
  const result = owner.sent.findLast(
    (message) => message.type === 'event' && message.payload.name === 'runners_query_result',
  );
  const ids = result.payload.data.runners.map((runner) => runner.userId);
  assert.deepEqual(
    ids,
    ['rA'],
    'الاستعلام عرض هارباً حياته صفر — معلومة كاذبة تُبنى عليها قرارات المطاردة',
  );
}

async function test_eliminated_runner_still_hears_that_he_is_eliminated() {
  const { match, runnerB } = await startedMatch();
  match.game.phase = 4;
  await match.guardianDefeated('rA');

  // وبعد د٤ صار المُقصى `spectator`، فيجب ألا يطغى نصّ المتفرّج على نصّ الإقصاء.
  await send(match, runnerB, 'move', { direction: 'forward' }, 'move-eliminated');
  assert.equal(
    lastError(runnerB),
    'player_eliminated',
    'المُقصى يسمع «أنت متفرّج» بدل «تم إقصاؤك» — فقدان معلومة',
  );

  await send(match, runnerB, 'use_card', { card: 'attack' }, 'card-eliminated');
  assert.equal(lastError(runnerB), 'player_eliminated');

  await send(match, runnerB, 'claim_airdrop', {}, 'airdrop-eliminated');
  assert.equal(lastError(runnerB), 'player_eliminated');
}

async function test_real_spectator_keeps_the_spectator_message() {
  const { match, runnerB } = await startedMatch();
  // متفرّج حقيقي: `health` تبقى `null` فلا يُخلط بالمُقصى.
  match.game.players.rB.role = 'spectator';
  match.game.players.rB.health = null;
  match.game.players.rB.cards = null;

  await send(match, runnerB, 'move', { direction: 'forward' }, 'move-spectator');
  assert.equal(
    lastError(runnerB),
    'spectator_cannot_move',
    'نصّ المتفرّج الحقيقي يجب ألا يتغيّر — الشرط `health !== null` هو الفاصل',
  );
}

async function test_living_runner_is_untouched() {
  const { match, runnerA } = await startedMatch();
  const before = { ...eliminatedShape(match.game.players.rA) };
  match.game.phase = 4;
  await match.guardianDefeated('rA');
  const after = eliminatedShape(match.game.players.rA);
  assert.notDeepEqual(after, EXPECTED_ELIMINATED, 'المتأهّل يجب ألا يُقصى');
  assert.equal(after.role, 'runner');
  assert.ok(after.health > 0);
  assert.ok(before.health > 0);
}

async function test_elimination_still_ends_the_match_when_nobody_is_left() {
  const { match } = await startedMatch();
  await match.runnerDefeated('rA');
  assert.equal(match.game.winnerId, null, 'بقي هارب حيّ فلا تنتهي المباراة');
  await match.runnerDefeated('rB');
  assert.equal(
    match.game.winnerId,
    'g',
    'بإقصاء آخر هارب تنتهي المباراة للحارسة — والإقصاء الموحَّد لم يُخلّ بذلك',
  );
}

const tests = [
  test_all_three_paths_produce_the_same_eliminated_shape,
  test_phase_transition_keeps_the_finalist_alive,
  test_guardian_query_excludes_dead_runners,
  test_query_never_reports_a_dead_runner_even_if_the_role_lies,
  test_eliminated_runner_still_hears_that_he_is_eliminated,
  test_real_spectator_keeps_the_spectator_message,
  test_living_runner_is_untouched,
  test_elimination_still_ends_the_match_when_nobody_is_left,
];

for (const test of tests) {
  await test();
  console.log(`  ✓ ${test.name}`);
}
console.log('elimination_paths_test.mjs: all assertions passed');
