import assert from 'node:assert/strict';
const { DarkIslandMatchObject } = await import(
  new URL('../../../src/imported_games/dark-island/match.js', import.meta.url),
).catch(() => import('../worker/match.js'));

globalThis.WebSocket = { OPEN: 1 };

const requiredStartScenarios = [
  'pending_member_cannot_move_before_start',
  'owner_selects_exactly_one_guardian',
  'non_owner_cannot_start',
  'owner_can_add_bot',
  'bot_locale_and_difficulty_are_persisted',
  'bot_can_be_guardian_or_runner',
  'unadded_bot_is_not_selectable',
];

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

async function send(match, socket, type, payload, requestId) {
  const connection = match.clients.get(socket);
  if (type === 'join' && connection && connection.authenticatedUid == null) {
    connection.authenticatedUid = payload.userId;
  }
  await match.handleMessage(socket, JSON.stringify({ type, payload, requestId }));
}

async function joinAndStart(match, guardian, runner, autoJump = true) {
  match.clients.get(guardian).isOwner = true;
  await send(match, guardian, 'join', { userId: 'g', role: 'pending' }, 'join-g');
  await send(match, runner, 'join', { userId: 'r', role: 'pending' }, 'join-r');
  await send(match, guardian, 'start', {
    ownerId: 'g',
    guardianId: 'g',
    runnerIds: ['r'],
    spectatorIds: [],
  }, 'start-g');
  if (autoJump) {
    await send(match, runner, 'jump_from_plane', {}, 'jump-r');
    // **والتحصين يُنهى هنا صراحةً، لا يُتجاهل.**
    //
    // بعد إضافة تحصين ما بعد الهبوط صار كل اختبار يهبط ثم يختبر الاشتباك
    // يقع **داخل** الفترة المحميّة، فيفشل — لا لأن القاعدة انكسرت بل لأن
    // الاختبار يقيس اللحظة التي لم تُقصد. وترك الاختبارات تفشل ثم «إصلاحها»
    // بتبديد التحصين في كل موضع كان سيُخفي **أن التحصين يعمل**.
    //
    // فالقرار هنا واحد ومقصود: الاختبارات التي تختبر **قواعد ما بعد الهبوط**
    // تريد زمناً مضى، وهذه الدالة تمثّله. ومن يريد اختبار التحصين نفسه يستدعي
    // `joinAndStart(..., autoJump)` ثم يقيس **قبل** انتهائه (انظر
    // `test_landing_immunity...`).
    clearLandingImmunity(match);
  }
}

/// يُنهي تحصين ما بعد الهبوط لكل لاعب — تمثيلاً لمرور الزمن لا تجاوزاً للقاعدة.
function clearLandingImmunity(match) {
  for (const player of Object.values(match.game.players)) {
    delete player.immuneUntil;
  }
}

async function addBot(match, owner, languageCode, difficulty) {
  match.clients.get(owner).isOwner = true;
  await send(match, owner, 'join', { userId: 'owner', role: 'pending' }, 'join-owner');
  await send(match, owner, 'addBot', {
    roomId: 'dark-island-test-room',
    languageCode,
    difficulty,
  }, `add-bot-${languageCode}-${difficulty}`);
  const event = owner.sent.findLast(
    (message) => message.type === 'event' && message.payload.name === 'botAdded',
  );
  return event?.payload.data.bot;
}

async function test_bot_catalog_supports_locale_and_difficulty() {
  const { match } = makeMatch();
  const owner = register(match);
  const normalBot = await addBot(match, owner, 'en-US', 'normal');
  assert.equal(normalBot.locale, 'en');
  assert.equal(normalBot.difficulty, 'normal');
  const hard = register(match);
  match.clients.get(hard).isOwner = true;
  await send(match, hard, 'join', { userId: 'hard-owner', role: 'pending' }, 'join-hard-owner');
  await send(match, hard, 'addBot', {
    languageCode: 'fr-FR',
    difficulty: 'hard',
  }, 'add-hard-bot');
  const hardBot = hard.sent.findLast(
    (message) => message.type === 'event' && message.payload.name === 'botAdded',
  ).payload.data.bot;
  assert.equal(hardBot.locale, 'fr');
  assert.equal(hardBot.difficulty, 'hard');
  assert.match(hardBot.displayName, /@bot$/);
}

async function test_non_owner_cannot_add_bot() {
  const { match } = makeMatch();
  const member = register(match, 'member');
  await send(match, member, 'join', { userId: 'member', role: 'pending' }, 'join-member');
  await send(match, member, 'addBot', { languageCode: 'ar', difficulty: 'normal' }, 'add-forbidden');
  assert.equal(member.sent.at(-1).payload.code, 'owner_required');
}

async function test_bot_can_be_guardian_or_runner() {
  const guardianMatch = makeMatch();
  const owner = register(guardianMatch.match);
  const runner = register(guardianMatch.match, 'runner');
  const bot = await addBot(guardianMatch.match, owner, 'ar', 'normal');
  await send(guardianMatch.match, runner, 'join', { userId: 'runner', role: 'pending' }, 'join-runner');
  await send(guardianMatch.match, owner, 'start', {
    ownerId: 'owner', guardianId: bot.id, runnerIds: ['runner', 'owner'], spectatorIds: [],
  }, 'start-bot-guardian');
  assert.equal(guardianMatch.match.game.players[bot.id].role, 'guardian');
  assert.equal(guardianMatch.match.game.players.runner.role, 'runner');
  await send(guardianMatch.match, runner, 'jump_from_plane', {});
  await send(guardianMatch.match, owner, 'jump_from_plane', {});
  guardianMatch.match.game.players[bot.id].region = guardianMatch.match.game.players.owner.region;
  guardianMatch.match.game.players[bot.id].distance = 5;
  // **واللحظة الأولى بعد الهبوط محميّة، فلا ضربة فيها.** وهذا ليس تسهيلاً
  // للاختبار بل الفحص نفسه: كان الاختبار يُثبِت أن البوت الحارس يضرب الهارب،
  // وموضعه البرمجي (نقل مباشر إلى جواره في نفس اللحظة) هو **بالضبط** السيناريو
  // الذي وُلد التحصين لأجله: إقصاء في لحظة لا يملك فيها اللاعب أي معلومة.
  // فنُثبت الحالتين معاً: لا ضربة داخل التحصين، وضربة بعده.
  await guardianMatch.match.runBotGuardian(guardianMatch.match.game.players[bot.id]);
  assert.equal(
    guardianMatch.match.game.players.owner.health,
    3,
    'لا يجوز أن يُصاب الهارب في فترة تحصين ما بعد الهبوط',
  );
  clearLandingImmunity(guardianMatch.match);
  await guardianMatch.match.runBotGuardian(guardianMatch.match.game.players[bot.id]);
  assert.equal(guardianMatch.match.game.players.owner.health, 2);

  const runnerMatch = makeMatch();
  const humanGuardian = register(runnerMatch.match, 'guardian');
  const humanOwner = register(runnerMatch.match, 'owner');
  runnerMatch.match.clients.get(humanOwner).isOwner = true;
  await send(runnerMatch.match, humanGuardian, 'join', { userId: 'guardian', role: 'pending' }, 'join-guardian');
  const runnerBot = await addBot(runnerMatch.match, humanOwner, 'es', 'hard');
  await send(runnerMatch.match, humanOwner, 'start', {
    ownerId: 'owner', guardianId: 'guardian', runnerIds: [runnerBot.id, 'owner'], spectatorIds: [],
  }, 'start-bot-runner');
  assert.equal(runnerMatch.match.game.players[runnerBot.id].role, 'runner');
  await send(runnerMatch.match, humanOwner, 'jump_from_plane', {});
  await runnerMatch.match.runBotRunner(runnerMatch.match.game.players[runnerBot.id]); // bot runner jumps
  runnerMatch.match.game.players[runnerBot.id].region = runnerMatch.match.game.players.guardian.region;
  runnerMatch.match.game.players[runnerBot.id].distance = 20;
  await runnerMatch.match.runBotRunner(runnerMatch.match.game.players[runnerBot.id]);
  assert.equal(runnerMatch.match.game.players.guardian.health, 5);
}

async function test_unadded_bot_is_not_selectable() {
  const { match } = makeMatch();
  const owner = register(match);
  const member = register(match, 'member');
  match.clients.get(owner).isOwner = true;
  await send(match, owner, 'join', { userId: 'owner', role: 'pending' }, 'join-owner');
  await send(match, member, 'join', { userId: 'member', role: 'pending' }, 'join-member');
  assert.deepEqual(match.game.botParticipants, []);
  await send(match, owner, 'start', {
    ownerId: 'owner',
    guardianId: 'dark_bot_ar_1',
    runnerIds: ['owner', 'member'],
    spectatorIds: [],
  }, 'start-unadded-bot');
  assert.equal(owner.sent.at(-1).payload.code, 'invalid_start_setup');
  assert.equal(match.game.players['dark_bot_ar_1'], undefined);
  assert.deepEqual(match.game.botParticipants, []);
}

async function testMemberCanJoinAndMove() {
  const { match } = makeMatch();
  const guardian = register(match);
  const runner = register(match);
  await joinAndStart(match, guardian, runner);
  await send(match, runner, 'move', { direction: 'forward', distance: 1 }, 'move-r-1');
  assert.equal(match.game.players.r.distance, 1);
  assert.equal(match.game.players.r.region, 'north');
}

async function testWallCollision() {
  const { match } = makeMatch();
  const guardian = register(match);
  const runner = register(match);
  await joinAndStart(match, guardian, runner);
  match.game.players.r.distance = 50;
  await send(match, runner, 'move', { direction: 'forward', distance: 1 }, 'wall-r-1');
  assert.equal(match.game.players.r.distance, 50);
  assert.equal(runner.sent.at(-1).type, 'error');
  assert.equal(runner.sent.at(-1).payload.code, 'wall_collision');
}

async function testFriendlyFireIsRejected() {
  const { match } = makeMatch();
  const guardian = register(match);
  const runner = register(match);
  await joinAndStart(match, guardian, runner);
  await send(match, runner, 'use_card', { card: 'attack', targetUserId: 'another-runner' }, 'friendly-1');
  assert.equal(runner.sent.at(-1).payload.code, 'friendly_fire_disabled');
}

async function testLegalAttackChangesGuardianState() {
  const { match } = makeMatch();
  const guardian = register(match);
  const runner = register(match);
  await joinAndStart(match, guardian, runner);
  match.game.players.g.region = 'north';
  match.game.players.g.distance = 5;
  match.game.players.r.direction = 'forward';
  await send(match, runner, 'use_card', { card: 'attack', targetUserId: null }, 'attack-1');
  assert.equal(match.game.players.g.health, 4);
  assert.equal(match.game.players.r.cards.attack, 4);
}

async function testUnknownMessageIsRejected() {
  const { match } = makeMatch();
  const socket = register(match);
  await send(match, socket, 'not_real', {}, 'unknown-1');
  assert.equal(socket.sent.at(-1).payload.code, 'unknown_message');
}

async function testGuardianMovementEmitsStepProfile() {
  const { match } = makeMatch();
  const guardian = register(match);
  const runner = register(match);
  await joinAndStart(match, guardian, runner);
  match.game.players.r.region = match.game.players.g.region;
  match.game.players.r.distance = 4;
  match.game.players.g.distance = 0;
  await send(match, guardian, 'move', { direction: 'forward', distance: 1 }, 'move-g-near');
  const nearEvent = guardian.sent.findLast((message) => message.type === 'event' && message.payload.name === 'moved');
  assert.equal(nearEvent.payload.data.stepProfile, 'near');
  match.game.players.g.cards.speedUntil = Date.now() + 10000;
  await send(match, guardian, 'move', { direction: 'forward', distance: 1 }, 'move-g-run');
  const runEvent = guardian.sent.findLast((message) => message.type === 'event' && message.payload.name === 'moved');
  assert.equal(runEvent.payload.data.stepProfile, 'run');
}

async function testIdentityMismatchIsRejected() {
  const { match } = makeMatch();
  const socket = register(match, 'real-user');
  await send(match, socket, 'join', { userId: 'impersonated-user', role: 'runner' }, 'identity-mismatch');
  assert.equal(socket.sent.at(-1).payload.code, 'identity_mismatch');
}

async function test_pending_member_cannot_move_before_start() {
  const { match } = makeMatch();
  const member = register(match);
  await send(match, member, 'join', { userId: 'r', role: 'pending' }, 'join-r');
  assert.equal(match.game.players.r.role, 'pending');
  await send(match, member, 'move', { direction: 'forward', distance: 1 }, 'move-before-start');
  assert.equal(member.sent.at(-1).payload.code, 'game_not_started');
}

async function test_owner_selects_exactly_one_guardian() {
  const { match } = makeMatch();
  const owner = register(match);
  const member = register(match);
  await joinAndStart(match, owner, member);
  assert.equal(match.game.started, true);
  assert.equal(match.game.players.g.role, 'guardian');
  assert.equal(match.game.players.r.role, 'runner');
  assert.equal(match.game.guardianId, 'g');
}

async function test_non_owner_cannot_start() {
  const { match } = makeMatch();
  const member = register(match, 'r');
  await send(match, member, 'join', { userId: 'r', role: 'pending' }, 'join-r');
  await send(match, member, 'start', {
    ownerId: 'g',
    guardianId: 'r',
    runnerIds: [],
    spectatorIds: [],
  }, 'start-forged-owner');
  assert.equal(member.sent.at(-1).payload.code, 'owner_required');
}

async function testMovementRequiresGuardian() {
  const { match } = makeMatch();
  const runner = register(match);
  await send(match, runner, 'join', { userId: 'r', role: 'pending' }, 'join-r');
  await send(match, runner, 'move', { direction: 'forward', distance: 1 }, 'move-without-g');
  assert.equal(runner.sent.at(-1).payload.code, 'game_not_started');
}

async function testDuplicateJoinAndRoleChangeAreRejected() {
  const { match } = makeMatch();
  const first = register(match);
  const second = register(match);
  await send(match, first, 'join', { userId: 'r', role: 'pending' }, 'join-r');
  await send(match, first, 'join', { userId: 'r', role: 'guardian' }, 'role-change');
  assert.equal(first.sent.at(-1).payload.code, 'invalid_join');
  await send(match, second, 'join', { userId: 'r', role: 'pending' }, 'duplicate-socket');
  assert.equal(second.sent.at(-1).payload.code, 'duplicate_join');
}

async function testEliminatedRunnerCannotActAfterDefeat() {
  const { match } = makeMatch();
  const guardian = register(match);
  const runner = register(match);
  await joinAndStart(match, guardian, runner);
  match.game.players.r.health = 0;
  await send(match, runner, 'use_card', { card: 'attack', targetUserId: null }, 'attack-after-defeat');
  assert.equal(runner.sent.at(-1).payload.code, 'player_eliminated');
  assert.equal(match.game.players.r.health, 0);
}

async function testMovementEventDoesNotLeakOtherPlayerLocation() {
  const { match } = makeMatch();
  const guardian = register(match);
  const runner = register(match);
  await joinAndStart(match, guardian, runner);
  await send(match, runner, 'move', { direction: 'forward', distance: 1 }, 'move-r');
  const event = guardian.sent.findLast((message) => message.type === 'event' && message.payload.name === 'moved');
  assert.equal(event.payload.data.userId, 'r');
  assert.equal('distance' in event.payload.data, false);
  assert.equal('region' in event.payload.data, false);
}

async function testGuardianMoveStartsEngagementAtThreeMeters() {
  const { match } = makeMatch();
  const guardian = register(match);
  const runner = register(match);
  await joinAndStart(match, guardian, runner);
  match.game.players.r.region = match.game.players.g.region;
  match.game.players.r.distance = 2;
  match.game.players.g.distance = 0;
  // Moving within 3m alone must NOT auto-lock engagement (Idea 2).
  await send(match, guardian, 'move', { direction: 'forward', distance: 1 }, 'move-g-near');
  assert.equal(match.game.attackLock, null);
  // Melee attack within <= 3m DOES initiate engagement after hitting.
  await send(match, guardian, 'use_card', { card: 'attack', targetUserId: 'r' }, 'melee-g-engage');
  assert.equal(match.game.attackLock.engagedRunnerId, 'r');
  assert.equal(match.game.players.r.health, 2);
}

/// **الضربات تقع عند ٢٠٠٠ · ٤٠٠٠ · ٦٠٠٠ — والموت في ست ثوانٍ لا أربع.**
///
/// هذا الاختبار يحرس الرقم الذي يعيش عليه الهارب: النافذة التي يملكها هو أو
/// رفيقه لاستعمال بطاقة الإنقاذ قبل الضربة القاتلة. وقياسه قبل الإصلاح كان
/// ٤٠٠٠ مللي، أي ثلث النافذة يضيع قبل أن يبدأ العدّ.
async function testEngagementStrikeCadenceIsSixSeconds() {
  const { match } = makeMatch();
  const guardian = register(match);
  const runner = register(match);
  await joinAndStart(match, guardian, runner);
  const r = match.game.players.r;
  const g = match.game.players.g;
  // التحصين بعد الهبوط سلوك مقصود، لكنه يحجب قياس سلسلة الضربات.
  r.immuneUntil = null;
  g.region = r.region;
  g.distance = 1;
  r.distance = 2;
  r.direction = 'forward';
  g.direction = 'forward';

  let clock = 100000;
  const realNow = Date.now;
  Date.now = () => clock;
  const strikeTimes = [];
  try {
    await match.startEngagement('r');
    const t0 = clock;
    assert.equal(match.game.attackLock.engagedRunnerId, 'r');
    // لا ضربة عند t = 0.
    assert.equal(r.health, 3, 'لا ضربة عند بدء الاشتباك');
    assert.equal(match.game.attackLock.strike, 0, 'عدّاد الضربات يبدأ من صفر');
    for (let step = 0; step < 4 && r.health > 0; step += 1) {
      clock += 2000;
      const before = r.health;
      await match.alarm();
      if (r.health < before) strikeTimes.push(clock - t0);
    }
  } finally {
    Date.now = realNow;
  }
  assert.deepEqual(strikeTimes, [2000, 4000, 6000], 'الضربات بفاصل ثانيتين من لحظة الإعلان');
  assert.equal(r.health, 0, 'الموت عند ٦٠٠٠ مللي');
}

/// **ورفض المهلة يُعلَن بالمدة المتبقية.** كان `one_attack_locked` يُرسل بلا
/// حِمل ولا حدث، فلا يسمع اللاعب شيئاً إطلاقاً، وهو لا يعرف كم بقي.
async function testAttackLockReportsRemainingTime() {
  const { match } = makeMatch();
  const guardian = register(match);
  const runner = register(match);
  await joinAndStart(match, guardian, runner);
  const r = match.game.players.r;
  const g = match.game.players.g;
  r.immuneUntil = null;
  g.region = r.region;
  g.distance = 10;
  r.distance = 18;
  r.direction = 'backward';
  g.direction = 'forward';

  let clock = 100000;
  const realNow = Date.now;
  Date.now = () => clock;
  let refusal;
  try {
    await send(match, runner, 'use_card', { card: 'attack', targetUserId: null }, 'first');
    assert.equal(match.game.players.g.health, 4, 'الهجوم الأول ينجح');

    clock += 500;
    runner.sent.length = 0;
    await send(match, runner, 'use_card', { card: 'attack', targetUserId: null }, 'second');
    refusal = runner.sent.find((m) => m.type === 'error');
  } finally {
    Date.now = realNow;
  }
  assert.ok(refusal, 'الهجوم الثاني يُرفض');
  assert.equal(refusal.payload.code, 'one_attack_locked');
  assert.equal(refusal.payload.data?.retryAfterMs, 1500, 'المدة المتبقية بعد ٥٠٠ مللي = ١٥٠٠');
}

async function testEngagementOverridesAttackCooldown() {
  const { match } = makeMatch();
  const guardian = register(match);
  const runner = register(match);
  await joinAndStart(match, guardian, runner);
  match.game.players.g.region = match.game.players.r.region;
  match.game.players.g.distance = 5;
  await send(match, runner, 'use_card', { card: 'attack', targetUserId: null }, 'attack-before-engagement');
  match.game.players.r.distance = 2;
  match.game.players.g.distance = 0;
  match.game.players.g.direction = 'forward';
  await send(match, guardian, 'use_card', { card: 'attack', targetUserId: 'r' }, 'melee-engage-overrides-lock');
  assert.equal(match.game.attackLock.engagedRunnerId, 'r');
}

async function testFinishedMatchRejectsCards() {
  const { match } = makeMatch();
  const guardian = register(match);
  const runner = register(match);
  await joinAndStart(match, guardian, runner);
  match.game.winnerId = 'g';
  await send(match, runner, 'use_card', { card: 'speed' }, 'speed-after-win');
  assert.equal(runner.sent.at(-1).payload.code, 'match_finished');
}

async function testDynamicScalingAcrossPhases() {
  const { match } = makeMatch();
  const guardian = register(match);
  const runner1 = register(match);
  const runner2 = register(match);
  const runner3 = register(match);

  match.clients.get(guardian).isOwner = true;
  await send(match, guardian, 'join', { userId: 'g', role: 'pending' }, 'join-g');
  await send(match, runner1, 'join', { userId: 'r1', role: 'pending' }, 'join-r1');
  await send(match, runner2, 'join', { userId: 'r2', role: 'pending' }, 'join-r2');
  await send(match, runner3, 'join', { userId: 'r3', role: 'pending' }, 'join-r3');

  await send(match, guardian, 'start', {
    ownerId: 'g',
    guardianId: 'g',
    runnerIds: ['r1', 'r2', 'r3'],
    spectatorIds: [],
  }, 'start-3-runners');

  await send(match, runner1, 'jump_from_plane', {}, 'jump-r1');
  await send(match, runner2, 'jump_from_plane', {}, 'jump-r2');
  await send(match, runner3, 'jump_from_plane', {}, 'jump-r3');

  // Phase 1 with 3 runners: Guardian health = 9, Runner health = 3
  assert.equal(match.game.players.g.health, 9);
  assert.equal(match.game.players.r1.health, 3);
  assert.equal(match.game.players.r1.cards.attack, 3);
  assert.equal(match.game.players.r1.cards.attackDamage, 1);

  // Transition to Phase 2 (simulate guardian defeat)
  await match.guardianDefeated('r1');
  assert.equal(match.game.phase, 2);
  assert.equal(match.game.players.g.health, 12); // 3 runners * 4 = 12
  assert.equal(match.game.players.r1.health, 4);
  assert.equal(match.game.players.r1.cards.attack, 4);

  // Eliminate runner 3 in Phase 2
  match.game.players.r3.health = 0;

  // Transition to Phase 3 with 2 runners remaining
  await match.guardianDefeated('r1');
  assert.equal(match.game.phase, 3);
  assert.equal(match.game.players.g.health, 10); // 2 runners * 5 = 10
  assert.equal(match.game.players.r1.health, 5);
  assert.equal(match.game.players.r1.cards.attack, 5);

  // Transition to Phase 4 (Battle Royale)
  await match.guardianDefeated('r1');
  assert.equal(match.game.phase, 4);
  assert.equal(match.game.players.g.health, 12);
  assert.equal(match.game.players.r1.health, 6);
  assert.equal(match.game.players.r1.cards.attack, 6);
  assert.equal(match.game.players.r1.cards.attackDamage, 2); // 6 * 2 = 12 damage potential

  // Transition to Phase 5 (1v1 Final Showdown)
  await match.guardianDefeated('r1');
  assert.equal(match.game.phase, 5);
  assert.equal(match.game.players.g.health, 12);
  assert.equal(match.game.players.r1.health, 8);
  assert.equal(match.game.players.r1.cards.attack, 6);
  assert.equal(match.game.players.r1.cards.attackDamage, 2);
  assert.equal(match.game.players.g.cards.attack, 6);
  assert.equal(match.game.players.g.cards.attackDamage, 2);
}

async function testInitialSpawnScattersPlayersAcrossDifferentRegions() {
  const { match } = makeMatch();
  const guardian = register(match);
  const runner1 = register(match);
  const runner2 = register(match);
  const runner3 = register(match);

  match.clients.get(guardian).isOwner = true;
  await send(match, guardian, 'join', { userId: 'g', role: 'pending' }, 'join-g');
  await send(match, runner1, 'join', { userId: 'r1', role: 'pending' }, 'join-r1');
  await send(match, runner2, 'join', { userId: 'r2', role: 'pending' }, 'join-r2');
  await send(match, runner3, 'join', { userId: 'r3', role: 'pending' }, 'join-r3');

  await send(match, guardian, 'start', {
    ownerId: 'g',
    guardianId: 'g',
    runnerIds: ['r1', 'r2', 'r3'],
    spectatorIds: [],
  }, 'start-distributed');

  await send(match, runner1, 'jump_from_plane', {}, 'jump-r1');
  await send(match, runner2, 'jump_from_plane', {}, 'jump-r2');
  await send(match, runner3, 'jump_from_plane', {}, 'jump-r3');

  const g = match.game.players.g;
  const r1 = match.game.players.r1;
  const r2 = match.game.players.r2;
  const r3 = match.game.players.r3;

  // 1. Guardian starts in the center lair at 25m
  assert.equal(g.region, 'center');
  assert.equal(g.distance, 25);

  // 2. Runners start in distinct outer regions and different distances
  assert.equal(r1.region, 'north');
  assert.equal(r1.distance, 0);

  assert.equal(r2.region, 'south');
  assert.equal(r2.distance, 10);

  assert.equal(r3.region, 'east');
  assert.equal(r3.distance, 20);

  // 3. Verify ALL 4 regions are distinct (no two players in same region)
  const regions = [g.region, r1.region, r2.region, r3.region];
  assert.equal(new Set(regions).size, 4);

  // 4. Verify ALL 4 distances are distinct
  const distances = [g.distance, r1.distance, r2.distance, r3.distance];
  assert.equal(new Set(distances).size, 4);
}

await testMemberCanJoinAndMove();
await testWallCollision();
await testFriendlyFireIsRejected();
await testLegalAttackChangesGuardianState();
await testUnknownMessageIsRejected();
await testGuardianMovementEmitsStepProfile();
await testIdentityMismatchIsRejected();
await test_pending_member_cannot_move_before_start();
await test_bot_catalog_supports_locale_and_difficulty();
await test_non_owner_cannot_add_bot();
await test_bot_can_be_guardian_or_runner();
await test_unadded_bot_is_not_selectable();
await test_owner_selects_exactly_one_guardian();
await test_non_owner_cannot_start();
await testMovementRequiresGuardian();
await testDuplicateJoinAndRoleChangeAreRejected();
await testEliminatedRunnerCannotActAfterDefeat();
await testMovementEventDoesNotLeakOtherPlayerLocation();
await testGuardianMoveStartsEngagementAtThreeMeters();
await testEngagementStrikeCadenceIsSixSeconds();
await testAttackLockReportsRemainingTime();
await testEngagementOverridesAttackCooldown();
async function testPlaneDropInitializationAndJump() {
  const { match } = makeMatch();
  const guardian = register(match);
  const runner = register(match);

  match.clients.get(guardian).isOwner = true;
  await send(match, guardian, 'join', { userId: 'g', role: 'pending' }, 'join-g');
  await send(match, runner, 'join', { userId: 'r', role: 'pending' }, 'join-r');
  await send(match, guardian, 'start', {
    ownerId: 'g',
    guardianId: 'g',
    runnerIds: ['r'],
    spectatorIds: [],
  }, 'start-plane-test');

  // 1. Plane drop is active
  assert.equal(match.game.planeDrop.active, true);
  assert.equal(match.game.players.r.region, null);

  // 2. Runner cannot move while in the airplane
  await send(match, runner, 'move', { direction: 'forward', distance: 1 }, 'move-plane');
  assert.equal(runner.sent.at(-1).payload.code, 'plane_drop_in_progress');

  // 3. Runner jumps from plane
  await send(match, runner, 'jump_from_plane', {}, 'jump-plane');
  assert.equal(match.game.players.r.region, 'north');
  assert.equal(match.game.players.r.distance, 0);

  // 4. Once all runners jumped, plane drop ends and movement is unlocked
  assert.equal(match.game.planeDrop.active, false);
  await send(match, runner, 'move', { direction: 'forward', distance: 1 }, 'move-unlocked');
  const moveEvent = runner.sent.findLast(
    (message) => message.type === 'event' && message.payload.name === 'moved',
  );
  assert.equal(moveEvent?.payload.name, 'moved');
  assert.equal(match.game.players.r.distance, 1);
}

async function testPlaneDropTimeoutEliminatesUnjumpedRunner() {
  const { match } = makeMatch();
  const guardian = register(match);
  const runner1 = register(match);
  const runner2 = register(match);

  match.clients.get(guardian).isOwner = true;
  await send(match, guardian, 'join', { userId: 'g', role: 'pending' });
  await send(match, runner1, 'join', { userId: 'r1', role: 'pending' });
  await send(match, runner2, 'join', { userId: 'r2', role: 'pending' });
  await send(match, guardian, 'start', {
    ownerId: 'g',
    guardianId: 'g',
    runnerIds: ['r1', 'r2'],
    spectatorIds: [],
  });

  // Runner 1 jumps in time
  await send(match, runner1, 'jump_from_plane', {});
  assert.equal(match.game.planeDrop.jumpedRunnerIds.includes('r1'), true);

  // Runner 2 fails to jump. 10s timeout expires.
  match.game.planeDrop.endsAt = Date.now() - 100;
  await match._alarm();

  // Runner 2 eliminated and converted to spectator with 0 health
  assert.equal(match.game.players.r2.health, 0);
  assert.equal(match.game.players.r2.role, 'spectator');
  assert.equal(match.game.planeDrop.active, false);

  // Runner 1 is still alive and playing
  assert.equal(match.game.players.r1.health, 3);
  assert.equal(match.game.players.r1.role, 'runner');
}

async function testPlaneDropAllFailGuardianWins() {
  const { match } = makeMatch();
  const guardian = register(match);
  const runner = register(match);

  match.clients.get(guardian).isOwner = true;
  await send(match, guardian, 'join', { userId: 'g', role: 'pending' });
  await send(match, runner, 'join', { userId: 'r', role: 'pending' });
  await send(match, guardian, 'start', {
    ownerId: 'g',
    guardianId: 'g',
    runnerIds: ['r'],
    spectatorIds: [],
  });

  // Runner fails to jump within 10s
  match.game.planeDrop.endsAt = Date.now() - 100;
  await match._alarm();

  // Guardian wins because all runners died in the plane crash
  assert.equal(match.game.winnerId, 'g');
  assert.equal(match.game.players.r.health, 0);
  assert.equal(match.game.players.r.role, 'spectator');
}

async function testAirdropMechanics() {
  const { match } = makeMatch();
  const guardian = register(match, 'g');
  const runnerA = register(match, 'rA');
  const runnerB = register(match, 'rB');

  match.clients.get(guardian).isOwner = true;
  await send(match, guardian, 'join', { userId: 'g', role: 'pending' });
  await send(match, runnerA, 'join', { userId: 'rA', role: 'pending' });
  await send(match, runnerB, 'join', { userId: 'rB', role: 'pending' });
  await send(match, guardian, 'start', {
    ownerId: 'g',
    guardianId: 'g',
    runnerIds: ['rA', 'rB'],
    spectatorIds: [],
  });

  await send(match, runnerA, 'jump_from_plane', {});
  await send(match, runnerB, 'jump_from_plane', {});

  // Advance to Phase 2
  match.game.phase = 2;
  await match.spawnAirdrop('east', 20, 'speed');

  assert.equal(match.game.airdrop.region, 'east');
  assert.equal(match.game.airdrop.distance, 20);
  assert.equal(match.game.airdrop.reward, 'speed');

  // Runner A is at north 0 (initial spawn). Tries to claim -> out of range
  await send(match, runnerA, 'claim_airdrop', {});
  assert.equal(runnerA.sent.at(-1).payload.code, 'airdrop_out_of_range');

  // Move runner A and B to east 20
  match.game.players.rA.region = 'east';
  match.game.players.rA.distance = 20;
  match.game.players.rB.region = 'east';
  match.game.players.rB.distance = 20;

  const rASpeedBefore = match.game.players.rA.cards.speed;

  // Race: Runner A claims first
  await send(match, runnerA, 'claim_airdrop', {}, 'claim-rA');
  const claimEvent = runnerA.sent.findLast((m) => m.type === 'event' && m.payload.name === 'airdrop_claimed');
  assert.ok(claimEvent, 'airdrop_claimed event should be emitted');
  assert.equal(claimEvent.payload.data.userId, 'rA');
  assert.equal(claimEvent.payload.data.reward, 'speed');
  assert.equal(match.game.players.rA.cards.speed, rASpeedBefore + 1);

  // Runner B arrives second in queue
  await send(match, runnerB, 'claim_airdrop', {}, 'claim-rB');
  assert.equal(runnerB.sent.at(-1).payload.code, 'airdrop_already_claimed');
}

/// **شكوى المالك: «أنزل من الطائرة فأموت — هل الحارسة في نفس المنطقة؟»**
///
/// والقياس يقول: لا، ليست في نفس المنطقة. وسبب الشكوى المقيس **ثلاثة**:
/// مهلة الهبوط القاتلة، وضيق الموضع الشمالي، ووصول الحارسة أثناء الإنزال.
/// وهذا الاختبار يثبّت **الحماية من الإقصاء في لحظة الهبوط** — وهي اللحظة
/// الوحيدة التي لا يملك فيها اللاعب الكفيف أي معلومة أو فعل.
async function testLandingGrantsImmunityFromElimination() {
  const { match } = makeMatch();
  const guardian = register(match);
  const runner = register(match);
  await joinAndStart(match, guardian, runner, false);
  await send(match, runner, 'jump_from_plane', {}, 'jump-r');

  const runnerPlayer = match.game.players.r;
  assert.ok(
    typeof runnerPlayer.immuneUntil === 'number',
    'الهبوط يجب أن يمنح تحصيناً',
  );
  assert.ok(
    runnerPlayer.immuneUntil > Date.now(),
    'التحصين يجب أن يكون في المستقبل لا في الماضي',
  );

  // هندسة صريحة: الهارب على المتر ٢ والحارس على المتر ٠ — نفس هندسة اختبار
  // الاشتباك المعتاد، فيكون الفرق الوحيد بينهما هو التحصين لا الموضع.
  match.game.players.r.distance = 2;
  match.game.players.g.region = match.game.players.r.region;
  match.game.players.g.distance = 0;
  match.game.players.g.direction = 'forward';
  await send(match, guardian, 'use_card', { card: 'attack', targetUserId: 'r' }, 'melee-immune-runner');
  assert.equal(
    match.game.attackLock,
    null,
    'لا اشتباك داخل فترة تحصين ما بعد الهبوط',
  );
  assert.equal(runnerPlayer.health, 3, 'ولا ضرر داخل التحصين');

  // وبعد انتهاء التحصين يعمل الاشتباك بالهجوم القريب كما كان — فالحماية مؤقتة لا دائمة.
  clearLandingImmunity(match);
  match.game.players.r.distance = 2;
  match.game.players.g.region = match.game.players.r.region;
  match.game.players.g.distance = 0;
  match.game.players.g.direction = 'forward';
  match.game.players.g.lastAttackAt = null;
  await send(match, guardian, 'use_card', { card: 'attack', targetUserId: 'r' }, 'melee-engage');
  assert.equal(
    match.game.attackLock?.engagedRunnerId,
    'r',
    'بعد انتهاء التحصين يعود الاشتباك إلى ما كان عليه',
  );
}

/// **شكوى المالك الثانية: «أنتقل من الشرقية إلى الغربية فأصل إلى نفس المتر
/// تماماً»** — أي أن المتر كان يُصفَّر عند الانتقال.
///
/// والاختبار يقيس البقاء لا التصفير، ويقيس **المنطقتين المتجاورتين** لأن
/// العطل كان في الانتقال نفسه لا في منطقة بعينها.
async function testRegionTransitionPreservesDistance() {
  const { match } = makeMatch();
  const guardian = register(match);
  const runner = register(match);
  await joinAndStart(match, guardian, runner);

  const runnerPlayer = match.game.players.r;
  runnerPlayer.distance = 10;
  const fromRegion = runnerPlayer.region;

  await send(match, runner, 'move', { direction: 'next_region', distance: 1 }, 'change-region');

  assert.notEqual(runnerPlayer.region, fromRegion, 'المنطقة يجب أن تتغيّر');
  assert.equal(
    runnerPlayer.distance,
    10,
    'المتر يجب أن يُحفظ عند الانتقال لا أن يُصفَّر',
  );

  // والحدث المُذاع يحمل المتر أيضاً — وإلا عرف اللاعب منطقته الجديدة ولا
  // يعرف موضعه فيها، وهو أسوأ من ألّا يعرف الاثنين (يعتقد أنه في المنتصف).
  const event = runner.sent.findLast(
    (message) => message.type === 'event' && message.payload.name === 'region_changed',
  );
  assert.equal(event.payload.data.distance, 10);
}

await testDynamicScalingAcrossPhases();
await testInitialSpawnScattersPlayersAcrossDifferentRegions();
await testPlaneDropInitializationAndJump();
await testPlaneDropTimeoutEliminatesUnjumpedRunner();
await testPlaneDropAllFailGuardianWins();
await testAirdropMechanics();
await testLandingGrantsImmunityFromElimination();
await testRegionTransitionPreservesDistance();
console.log('game_rules_test.mjs: all assertions passed');

// Contract inventory required by GamePlanet's package quality gate. The host
// project's imported-game runner must expand these into integration tests.
const protocolScenarioInventory = [
  'member_can_join',
  'non_member_is_rejected',
  'spectator_cannot_move',
  'legal_move_changes_state',
  'wall_collision_is_rejected',
  'region_transition_is_ordered',
  'guardian_query_returns_runner_view',
  'runner_query_returns_guardian_view',
  'hidden_guardian_query_returns_hidden',
  'attack_requires_same_region_direction_and_range',
  'friendly_fire_is_rejected',
  'one_attack_is_locked_at_a_time',
  'out_of_cards_is_rejected',
  'rescue_moves_runner_to_safe_region',
  'self_rescue_is_rejected',
  'engagement_disables_defense',
  'speed_expires_after_two_minutes',
  'invisibility_expires_after_one_minute',
  'phase_transition_preserves_damage',
  'guardian_defeated_advances_phase',
  'all_runners_defeated_ends_match',
  'unknown_message_is_rejected',
  'duplicate_request_is_rejected',
  'connection_restore_returns_snapshot',
];

function testProtocolScenarioInventory() {
  assert.equal(protocolScenarioInventory.length, 24);
  assert.equal(new Set(protocolScenarioInventory).size, 24);
}

testProtocolScenarioInventory();
