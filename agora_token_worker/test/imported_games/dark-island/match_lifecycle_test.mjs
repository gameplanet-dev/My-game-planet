// حراسات دورة حياة المباراة في جزيرة الظلام.
//
// وهذه الحراسات وُلدت من فرق واحد: **«السلوك موجود» ليست «السلوك مُجدَّل».**
// الاختبارات السابقة كانت تُعيد تأريخ `endsAt` إلى الماضي ثم تنادي
// `match._alarm()` يدوياً، فتُثبت أن **المعالجة** صحيحة — وهذا صحيح — لكنها
// لا تلمس السؤال الذي سقط في الإنتاج: **من يُجدول `_alarm` أصلاً؟**
// فبلا بوتات لم تكن `startMatch` تُجدول شيئاً، فتجمّدت المباراة إلى الأبد
// بلا رسالة خطأ. فالحارس هنا يقرأ `state.storage.alarm` — أي يفحص الجدولة
// نفسها لا نتيجتها المفترضة.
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

/// يُنهي المباراة عبر مسار حقيقي: كل من لم يقفز يُقصى ثم يُعلَن الفائز.
/// ولا يُلمس `winnerId` مباشرةً، لأن الغرض اختبار المسار لا تجاوزه.
async function finishByPlaneCrash(match) {
  match.game.planeDrop.endsAt = Date.now() - 100;
  await match._alarm();
  assert.notEqual(match.game.winnerId, null, 'المباراة يجب أن تنتهي بعد إقصاء الجميع');
}

async function joinAll(match, owner, others, ownerId = 'g') {
  match.clients.get(owner).isOwner = true;
  await send(match, owner, 'join', { userId: ownerId, role: 'pending' }, `join-${ownerId}`);
  for (const [socket, userId] of others) {
    await send(match, socket, 'join', { userId, role: 'pending' }, `join-${userId}`);
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// ١) الجدولة — العطل الذي لم يكن له حارس
// ─────────────────────────────────────────────────────────────────────────────

async function test_start_without_bots_schedules_plane_drop_deadline() {
  const { match, state } = makeMatch();
  const owner = register(match);
  const runner = register(match);
  await joinAll(match, owner, [[runner, 'r']]);

  await send(match, owner, 'start', {
    ownerId: 'g', guardianId: 'g', runnerIds: ['r'], spectatorIds: [],
  });

  assert.equal(lastError(owner), null, 'البدء يجب أن ينجح');
  assert.equal(match.game.planeDrop.active, true);

  // **جوهر الحراسة:** الخانة الزمنية مشغولة بموعد الإنزال، لا فارغة.
  assert.notEqual(
    state.storage.alarm,
    null,
    'startMatch بلا بوتات لم تُجدول أي شيء — مهلة الإنزال بلا من ينفّذها ⇒ تجمّد دائم',
  );
  assert.equal(
    state.storage.alarm,
    match.game.planeDrop.endsAt,
    'الموعد المُجدَّل ليس موعد إنزال الطائرة',
  );

  // ولا يُجدَّل موعد بعيد بدل الأقرب: الموعد أقرب من عشر ثوانٍ بقليل.
  const remaining = state.storage.alarm - Date.now();
  assert.ok(remaining > 0 && remaining <= 10000, `موعد غير متوقّع: ${remaining}ms`);
}

async function test_start_with_bot_schedules_the_earliest_due_time() {
  const { match, state } = makeMatch();
  const owner = register(match);
  await send(match, owner, 'join', { userId: 'g', role: 'pending' }, 'join-g');
  match.clients.get(owner).isOwner = true;
  await send(match, owner, 'addBot', { languageCode: 'ar', difficulty: 'normal' }, 'bot-1');
  const bot = match.game.botParticipants[0];
  assert.ok(bot, 'البوت يجب أن يُضاف');

  await send(match, owner, 'start', {
    ownerId: 'g', guardianId: 'g', runnerIds: [bot.id], spectatorIds: [],
  });
  assert.equal(lastError(owner), null, 'البدء يجب أن ينجح');

  // مع بوت: الأقرب هو موعد حركة البوت (أقل من عشر ثوانٍ)، وليس الإنزال.
  assert.equal(state.storage.alarm, match.game.botActionAt);
  assert.ok(match.game.botActionAt < match.game.planeDrop.endsAt);
}

// ─────────────────────────────────────────────────────────────────────────────
// ٢) المباراة الثانية — العطل المُبلَّغ عنه
// ─────────────────────────────────────────────────────────────────────────────

async function test_second_match_starts_after_the_first_finishes() {
  const { match, state } = makeMatch();
  const owner = register(match);
  const runner = register(match);
  await joinAll(match, owner, [[runner, 'r']]);

  const startPayload = { ownerId: 'g', guardianId: 'g', runnerIds: ['r'], spectatorIds: [] };
  await send(match, owner, 'start', startPayload);
  assert.equal(lastError(owner), null);

  // المباراة الأولى تنتهي بمسار حقيقي.
  await finishByPlaneCrash(match);
  assert.equal(match.game.phase, 1);
  // والمهلة التي أُقصي بها اللاعب لم تُترك بلا جدولة أيضاً.
  assert.notEqual(state.storage.alarm, null);

  // **والمباراة الثانية تُبدأ.**
  await send(match, owner, 'start', startPayload);
  assert.equal(
    lastError(owner),
    null,
    'المباراة الثانية مرفوضة — وهذا هو العطل المُبلَّغ عنه',
  );
  assert.equal(match.game.planeDrop.active, true, 'إنزال جديد يجب أن يبدأ');
  assert.equal(match.game.winnerId, null);
  assert.equal(match.game.players.g.role, 'guardian');
  assert.equal(match.game.players.r.role, 'runner');
  assert.equal(
    match.game.players.r.health,
    3,
    'هارب أُقصى في المباراة الأولى يجب أن يعود كاملاً في الثانية',
  );
}

async function test_second_match_returns_to_phase_one() {
  const { match } = makeMatch();
  const owner = register(match);
  const runner = register(match);
  await joinAll(match, owner, [[runner, 'r']]);
  const startPayload = { ownerId: 'g', guardianId: 'g', runnerIds: ['r'], spectatorIds: [] };
  await send(match, owner, 'start', startPayload);

  // المرحلة الخامسة: صحة الحارسة ١٢ وبطاقاتها بأرقام المرحلة الأخيرة.
  match.game.phase = 5;
  match.game.players.g.health = 12;
  await finishByPlaneCrash(match);

  await send(match, owner, 'start', startPayload);
  assert.equal(lastError(owner), null);
  assert.equal(match.game.phase, 1, 'المباراة الثانية يجب أن تبدأ من المرحلة الأولى');
  assert.equal(
    match.game.players.g.health,
    5,
    'صحة الحارسة يجب أن تُبنى من المرحلة الأولى لا أن تورَث من المباراة السابقة',
  );
}

async function test_starting_a_live_match_is_refused_with_match_in_progress() {
  const { match } = makeMatch();
  const owner = register(match);
  const runner = register(match);
  await joinAll(match, owner, [[runner, 'r']]);
  const startPayload = { ownerId: 'g', guardianId: 'g', runnerIds: ['r'], spectatorIds: [] };
  await send(match, owner, 'start', startPayload);

  // مباراة جارية: الرفض صحيح، لكن برمز يدلّ على الحالة الحقيقية.
  await send(match, owner, 'start', startPayload);
  assert.equal(
    lastError(owner),
    'match_in_progress',
    'الرفض يجب أن يكون match_in_progress لا game_already_started',
  );
}

async function test_bots_and_ban_list_survive_between_matches() {
  const { match } = makeMatch();
  const owner = register(match);
  await send(match, owner, 'join', { userId: 'g', role: 'pending' }, 'join-g');
  match.clients.get(owner).isOwner = true;
  await send(match, owner, 'addBot', { languageCode: 'ar', difficulty: 'normal' }, 'bot-1');
  const keptBot = match.game.botParticipants[0];
  await send(match, owner, 'addBot', { languageCode: 'en', difficulty: 'hard' }, 'bot-2');
  const bannedBot = match.game.botParticipants[1];
  // `ban_bot` لا `removeBot`: المُوزِّع لا يعرف النوع الثاني، وكان يردّ
  // `unknown_message` — فيمرّ الاختبار لأن `botParticipants` لم تتغيّر فعلاً.
  await send(match, owner, 'ban_bot', { botId: bannedBot.id }, 'ban-bot');
  assert.equal(match.game.bannedBotIds.includes(bannedBot.id), true);

  await send(match, owner, 'start', {
    ownerId: 'g', guardianId: 'g', runnerIds: [keptBot.id], spectatorIds: [],
  });
  assert.equal(lastError(owner), null);
  await finishByPlaneCrash(match);

  // المباراة الثانية: البوت المُضاف وقائمة المحظورين باقيان (قرار المالك).
  assert.equal(
    match.game.botParticipants.some((bot) => bot.id === keptBot.id),
    true,
    'البوت المضاف يجب أن يبقى بين المباراتين',
  );
  assert.equal(
    match.game.bannedBotIds.includes(bannedBot.id),
    true,
    'قائمة المحظورين يجب أن تبقى بين المباراتين',
  );

  await send(match, owner, 'start', {
    ownerId: 'g', guardianId: 'g', runnerIds: [keptBot.id], spectatorIds: [],
  });
  assert.equal(lastError(owner), null, 'المباراة الثانية ببوت يجب أن تنجح');
}

// ─────────────────────────────────────────────────────────────────────────────
// ٣) البقايا التي كانت تكسر المباراة الثانية
// ─────────────────────────────────────────────────────────────────────────────

async function test_departed_player_is_dropped_on_reinit() {
  const { match } = makeMatch();
  const owner = register(match);
  const runnerA = register(match);
  const runnerB = register(match);
  await joinAll(match, owner, [[runnerA, 'rA'], [runnerB, 'rB']]);
  await send(match, owner, 'start', {
    ownerId: 'g', guardianId: 'g', runnerIds: ['rA', 'rB'], spectatorIds: [],
  });
  await finishByPlaneCrash(match);

  // rB غادر الغرفة: يبقى في `players` بـ`connected: false`.
  match.game.players.rB.connected = false;

  // والمالك يبدأ بـrA وحده — بلا rB.
  await send(match, owner, 'start', {
    ownerId: 'g', guardianId: 'g', runnerIds: ['rA'], spectatorIds: [],
  });
  assert.equal(
    lastError(owner),
    null,
    'اللاعب المغادر منع البدء — وهو في players ولا يرسله المالك',
  );
  assert.equal(
    Object.prototype.hasOwnProperty.call(match.game.players, 'rB'),
    false,
    'المغادر يجب أن يُزال من المباراة',
  );
}

async function test_removed_bot_leaves_no_trace_in_players() {
  const { match } = makeMatch();
  const owner = register(match);
  await send(match, owner, 'join', { userId: 'g', role: 'pending' }, 'join-g');
  match.clients.get(owner).isOwner = true;
  await send(match, owner, 'addBot', { languageCode: 'ar', difficulty: 'normal' }, 'bot-1');
  const bot = match.game.botParticipants[0];
  await send(match, owner, 'start', {
    ownerId: 'g', guardianId: 'g', runnerIds: [bot.id], spectatorIds: [],
  });
  await finishByPlaneCrash(match);

  // البوت مدموج في `players` بعد البدء (وهذا مقصود)، فالطرد يجب أن يزيله منهما.
  assert.equal(
    Object.prototype.hasOwnProperty.call(match.game.players, bot.id),
    true,
    'البوت يجب أن يكون مدموجاً في players بعد البدء',
  );
  await send(match, owner, 'ban_bot', { botId: bot.id }, 'remove-bot');
  assert.equal(lastError(owner), null, 'الطرد بين مباراتين يجب أن يكون مسموحاً');
  assert.equal(
    Object.prototype.hasOwnProperty.call(match.game.players, bot.id),
    false,
    'بقايا البوت في players تكسر بدء المباراة الثانية بـinvalid_start_setup',
  );
  assert.equal(match.game.botParticipants.length, 0);
}

// ─────────────────────────────────────────────────────────────────────────────
// ٤) الانضمام بعد الانتهاء — الغرفة أطول عمراً من المباراة
// ─────────────────────────────────────────────────────────────────────────────

async function test_joining_is_allowed_after_the_match_finishes() {
  const { match } = makeMatch();
  const owner = register(match);
  const runner = register(match);
  await joinAll(match, owner, [[runner, 'r']]);
  await send(match, owner, 'start', {
    ownerId: 'g', guardianId: 'g', runnerIds: ['r'], spectatorIds: [],
  });
  await finishByPlaneCrash(match);

  // عضو جديد يدخل الغرفة بعد انتهاء المباراة: مشروع لأن الغرفة باقية.
  const newcomer = register(match);
  await send(match, newcomer, 'join', { userId: 'newcomer', role: 'pending' }, 'join-new');
  assert.equal(
    lastError(newcomer),
    null,
    'الانضمام بعد انتهاء المباراة مرفوض — فالغرفة باقية والمباراة الثانية ممكنة',
  );
  assert.equal(match.game.players.newcomer.role, 'pending');

  // ومباراة ثانية تضمّ العضو الجديد.
  await send(match, owner, 'start', {
    ownerId: 'g', guardianId: 'g', runnerIds: ['r', 'newcomer'], spectatorIds: [],
  });
  assert.equal(lastError(owner), null, 'المباراة الثانية بعضو جديد يجب أن تنجح');
}

async function test_joining_a_live_match_as_player_is_still_refused() {
  const { match } = makeMatch();
  const owner = register(match);
  const runner = register(match);
  await joinAll(match, owner, [[runner, 'r']]);
  await send(match, owner, 'start', {
    ownerId: 'g', guardianId: 'g', runnerIds: ['r'], spectatorIds: [],
  });

  // أثناء مباراة جارية: المنع باقٍ كما كان.
  const late = register(match);
  await send(match, late, 'join', { userId: 'late', role: 'pending' }, 'join-late');
  assert.equal(lastError(late), 'game_already_started');
}

async function test_reconnect_after_finish_is_allowed() {
  const { match } = makeMatch();
  const owner = register(match);
  const runner = register(match);
  await joinAll(match, owner, [[runner, 'r']]);
  await send(match, owner, 'start', {
    ownerId: 'g', guardianId: 'g', runnerIds: ['r'], spectatorIds: [],
  });
  await finishByPlaneCrash(match);

  // انقطاع حقيقي: الاتصال القديم يُغلق قبل أن يعود اللاعب. ولو بقي مفتوحاً
  // لكان الردّ `duplicate_join` — وهذا صحيح، فالمقصود اتصالان لا اتصال عائد.
  match.clients.delete(runner);

  // من كان في المباراة ويعود بعد انتهائها: يُعاد لا يُرفض.
  const returning = register(match, 'r');
  await send(match, returning, 'join', { userId: 'r', role: 'pending' }, 'join-return');
  assert.equal(
    lastError(returning),
    null,
    'إعادة الاتصال بعد نهاية المباراة مرفوضة — فلا سبيل للعودة إلى الغرفة',
  );
}

const tests = [
  test_start_without_bots_schedules_plane_drop_deadline,
  test_start_with_bot_schedules_the_earliest_due_time,
  test_second_match_starts_after_the_first_finishes,
  test_second_match_returns_to_phase_one,
  test_starting_a_live_match_is_refused_with_match_in_progress,
  test_bots_and_ban_list_survive_between_matches,
  test_departed_player_is_dropped_on_reinit,
  test_removed_bot_leaves_no_trace_in_players,
  test_joining_is_allowed_after_the_match_finishes,
  test_joining_a_live_match_as_player_is_still_refused,
  test_reconnect_after_finish_is_allowed,
];

for (const test of tests) {
  await test();
  console.log(`  ✓ ${test.name}`);
}
console.log('match_lifecycle_test.mjs: all assertions passed');
