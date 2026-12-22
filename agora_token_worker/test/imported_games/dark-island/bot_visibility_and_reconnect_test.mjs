// حراسات العطلين ٣ و٤ و٥ في «جزيرة الظلام»: اختيار البوت أثناء الإنزال،
// وعمى الحارس البوت عن المختفي، وبثّ الانقطاع واستعادة اللقطة عند العودة.
//
// **العطل ٣ — الهارب البوت يُقصى بقرعة:**
//
// كان `runDueBotAction` يختار من **كل** البوتات بلا تصفية. وأثناء الإنزال
// يعود `runBotGuardian` فوراً، ويعود `runBotRunner` إن كان الهارب قد قفز —
// فكل اختيار من هذين **يُهدر دورة كاملة**، والهارب الذي لم يقفز ينتظر دوره في
// قرعة عشوائية بينما مهلة العشر ثوانٍ تنقص. وإذا كان في المباراة بوت حارس
// وبوت هارب معاً، فاحتمال ألّا يُختار الهارب قبل انتهاء المهلة حقيقي — فيُقصى
// بـ`plane_crash` بلا أن يلعب دوراً واحداً. وهذا عطل لا صعوبة: اللعبة تقتل
// لاعباً لأن قرعة عشوائية لم تصبه.
//
// **العطل ٤ — الحارس البوت يرى المختفي:**
//
// كان يقرأ **كل** الهاربين الأحياء بلا استثناء، فيضرب المختفي من عشرة أمتار.
// وهذا يُبطل بطاقة الاختفاء من طرف واحد: اللاعب يدفع بطاقته الوحيدة في
// المرحلة، ويسمع «اختفيت»، ثم يُضرب في اللحظة نفسها — فيتعلّم أن البطاقة كذب.
// و`RULES.ar.md` §7 تقول إن الاختفاء لا يخفي الخطوات ولا الاصطدامات، أي أن
// **قناة الكشف المشروعة هي الصوت لا موقع اللقطة**؛ والبوت لا يسمع خطوات، فحقه
// في الموقع هو حق اللقطة — وهو ما أُخفي عنه.
//
// **العطل ٥ — انقطاع صامت:**
//
// كان `_removeClient` يكتب `connected = false` ويحفظ في التخزين **دون أي بثّ**.
// فبقية اللاعبين يلعبون مباراة ناقصة بلا أن يعرفوا: الهارب المنتظر للإنقاذ لا
// يعرف أن رفيقه خرج، والحارس يطارد هدفاً لا يتحرك، واللعبة تبدو «متجمّدة» بلا
// سبب مسموع.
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

/// هل جاءت لقطة **بعد** آخر حدث بهذا الاسم؟ (ترتيب الرسائل هو المقيس.)
function snapshotFollowsEvent(socket, name) {
  let eventIndex = -1;
  for (let i = 0; i < socket.sent.length; i += 1) {
    const message = socket.sent[i];
    if (message.type === 'event' && message.payload.name === name) eventIndex = i;
  }
  if (eventIndex < 0) return false;
  return socket.sent.slice(eventIndex + 1).some((message) => message.type === 'snapshot');
}

async function addBot(match, owner, difficulty = 'normal') {
  await send(match, owner, 'add_bot', { difficulty });
  assert.equal(lastError(owner), null, 'إضافة البوت يجب أن تنجح');
  return match.game.botParticipants.at(-1).id;
}

// ─────────────────────────────────────────────────────────────────────────────
// ٣) الهارب البوت يقفز — ولو كان في المباراة بوت حارس
// ─────────────────────────────────────────────────────────────────────────────

/// مباراة فيها **بوت حارس وبوت هارب** ولاعب بشري واحد.
///
/// وهذا التركيب هو شرط العطل لا زينة: ببوت هارب وحده لا يوجد ما يُنافسه في
/// القرعة، فالعطل يختفي. والمنافسة على الدورة هي ما يُهدرها.
async function startMatchWithTwoBots() {
  const { match, state } = makeMatch();
  const owner = register(match);
  match.clients.get(owner).isOwner = true;
  // **المالك متفرّج هنا:** الحارس بوت، فلا يمكن أن يكون المالك لاعباً في الوقت
  // نفسه (البدء يشترط أن يكون كل مشارك في `requestedIds` بدور واحد).
  await send(match, owner, 'join', { userId: 'g', role: 'spectator' }, 'join-g');

  const runnerSocket = register(match);
  await send(match, runnerSocket, 'join', { userId: 'r', role: 'pending' }, 'join-r');

  const guardianBotId = await addBot(match, owner, 'hard');
  const runnerBotId = await addBot(match, owner, 'hard');

  await send(match, owner, 'start', {
    ownerId: 'g',
    guardianId: guardianBotId,
    runnerIds: ['r', runnerBotId],
    spectatorIds: ['g'],
  });
  assert.equal(lastError(owner), null, 'البدء ببوتين يجب أن ينجح');
  assert.equal(match.game.planeDrop.active, true, 'الإنزال يجب أن يكون نشطاً');

  return { match, state, owner, runnerSocket, guardianBotId, runnerBotId };
}

async function test_bot_runner_jumps_even_with_a_guardian_bot_present() {
  const { match, guardianBotId, runnerBotId } = await startMatchWithTwoBots();
  const guardianRegionBefore = match.game.players[guardianBotId].region;

  match.game.botActionAt = Date.now() - 1;
  await match.runDueBotAction();

  // **جوهر الإصلاح:** دورة واحدة تكفي. القرعة العشوائية القديمة كانت تحتاج
  // عدة دورات (وقد لا تصيب الهارب قبل انتهاء المهلة).
  assert.ok(
    match.game.planeDrop.jumpedRunnerIds.includes(runnerBotId),
    'الهارب البوت لم يقفز في دورة البوت الأولى — القرعة اختارت غيرَه',
  );
  // **والحارس لا يتحرك أثناء الإنزال** (`runBotGuardian` تعود فوراً)، فاختياره
  // كان يُهدر الدورة بلا فعل.
  assert.equal(
    match.game.players[guardianBotId].region,
    guardianRegionBefore,
    'الحارس البوت تحرّك أثناء الإنزال — إذًا اختير له دور',
  );
  // **ولا يُقفز هارب بشري بيد البوت:** القفز قرار اللاعب، والبوت لا ينوب عنه.
  assert.ok(!match.game.planeDrop.jumpedRunnerIds.includes('r'));
}

async function test_no_bot_action_once_every_bot_runner_has_jumped() {
  const { match, runnerBotId, state } = await startMatchWithTwoBots();

  match.game.botActionAt = Date.now() - 1;
  await match.runDueBotAction();
  assert.ok(match.game.planeDrop.jumpedRunnerIds.includes(runnerBotId));

  // **وبعد قفز كل البوتات لا دور بوت قبل انتهاء الإنزال:** لا شيء يفعله،
  // وجدولة دور له تُزاحم `planeDrop.endsAt` وهو الاستحقاق الوحيد ذو المعنى.
  match.game.botActionAt = Date.now() - 1;
  await match.runDueBotAction();
  assert.equal(match.game.botActionAt, null, 'جُدول دور بوت بلا فعل');

  // **ومهلة الإنزال باقية هي الأقرب في الخانة** — فالبشري الذي لم يقفز يُقصى
  // في موعده بالضبط.
  await match.scheduleNextAlarm();
  assert.equal(state.storage.alarm, match.game.planeDrop.endsAt);
}

// ─────────────────────────────────────────────────────────────────────────────
// ٤) الحارس البوت لا يرى المختفي
// ─────────────────────────────────────────────────────────────────────────────

/// مباراة جارية: بوت حارس + هارب بشري واحد، والحارس في نفس منطقة الهارب.
///
/// **والالتصاق (٣ أمتار) هو الوضع الافتراضي، وهو مقصود:** في هذا الموضع يجب أن
/// يهاجم لو كان يرى — فأي هجوم هنا دليل على أن الاختفاء لم يُحترم، لا صعوبة
/// لعبة. ومن يحتاج مسافة أبعد (فحص الدورية) يمرّرها صراحةً.
async function startGuardianBotMatch({ botDistance = 8, runnerDistance = 5 } = {}) {
  const { match, state } = makeMatch();
  const owner = register(match);
  match.clients.get(owner).isOwner = true;
  await send(match, owner, 'join', { userId: 'g', role: 'spectator' }, 'join-g');

  const runnerSocket = register(match);
  await send(match, runnerSocket, 'join', { userId: 'r', role: 'pending' }, 'join-r');

  const guardianBotId = await addBot(match, owner, 'hard');
  await send(match, owner, 'start', {
    ownerId: 'g',
    guardianId: guardianBotId,
    runnerIds: ['r'],
    spectatorIds: ['g'],
  });
  assert.equal(lastError(owner), null, 'البدء يجب أن ينجح');
  await send(match, runnerSocket, 'jump_from_plane', {}, 'jump-r');
  assert.equal(match.game.planeDrop.active, false, 'الإنزال يجب أن ينتهي');

  const bot = match.game.players[guardianBotId];
  const runner = match.game.players.r;
  bot.region = 'north';
  bot.distance = botDistance;
  bot.direction = 'forward';
  runner.region = 'north';
  runner.distance = runnerDistance;
  runner.direction = 'forward';
  runner.immuneUntil = null;

  return { match, state, owner, runnerSocket, bot, runner };
}

async function test_guardian_bot_does_not_attack_a_hidden_runner() {
  const { match, runnerSocket, bot, runner } = await startGuardianBotMatch();
  runner.cards.invisibilityUntil = Date.now() + 60000;
  const healthBefore = runner.health;

  await match.runBotGuardian(bot);

  assert.equal(runner.health, healthBefore, 'الحارس ضرب هارباً مختفياً — البطاقة صارت كذباً');
  assert.equal(
    eventsOf(runnerSocket, 'guardian_attack_launched').length,
    0,
    'أُعلن هجوم على هارب مختفٍ',
  );
}

async function test_the_same_position_attacks_when_the_runner_is_visible() {
  // **الضابط الموجب:** بلا هذا الفحص يمرّ «لا هجوم» لو كان البوت لا يهاجم أصلاً
  // في هذا الموضع لأي سبب — فيشهد الفحص السابق بالسلامة عن عطل آخر.
  const { match, runnerSocket, bot, runner } = await startGuardianBotMatch();
  assert.equal(runner.cards.invisibilityUntil, null, 'الهارب ليس مختفياً هنا');
  const healthBefore = runner.health;

  await match.runBotGuardian(bot);

  assert.equal(runner.health, healthBefore - 1, 'البوت لم يهاجم هارباً مرئياً ملتصقاً به');
  assert.equal(eventsOf(runnerSocket, 'guardian_attack_launched').length, 1);
}

async function test_hidden_runner_gets_patrol_instead_of_a_frozen_guardian() {
  // **والحارس بعيد ١٥ متراً هنا — والمسافة جزءٌ من القياس لا تنويعاً.**
  // لو بقي على ٣ أمتار لبدأت دوريته بخطوة تُلامس الهارب، فيُشتبك معه عبر
  // **قناة الاصطدام** (انظر الفحص التالي)، ويصير «لا هجوم» نتيجة الاشتباك لا
  // نتيجة الاحتجاب. والمسافة تُعزل المتغيّر: هنا يُقاس قرار **الاستهداف** وحده.
  const { match, bot, runner } = await startGuardianBotMatch({
    botDistance: 20,
    runnerDistance: 5,
  });
  runner.cards.invisibilityUntil = Date.now() + 60000;
  const before = { region: bot.region, distance: bot.distance };
  const healthBefore = runner.health;

  // **والدورية لا الوقوف:** حارس ساكن دقيقة كاملة يجعل اللعبة تبدو متجمّدة،
  // وهو نفس انطباع العطل. فالدورية تُبقيه مسموعاً (خطواته هي المعلومة المكانية
  // الوحيدة للهارب) بلا أن تكشف موقع أحد.
  for (let i = 0; i < 6; i += 1) await match.runBotGuardian(bot);

  assert.ok(
    bot.region !== before.region || bot.distance !== before.distance,
    'الحارس لم يتحرك إطلاقاً — اللعبة تبدو متجمّدة للاعب',
  );
  assert.equal(runner.health, healthBefore, 'الدورية يجب ألّا تُصيب أحداً');
  assert.equal(match.game.attackLock, null, 'بدأ اشتباك مع هارب مختفٍ من بعيد');
}

async function test_collision_still_reaches_a_hidden_runner() {
  // **حدّ البطاقة، موثَّقاً لا مسكوتاً عنه:** `RULES.ar.md` §7 تقول إن الاختفاء
  // لا يخفي **الخطوات ولا الاصطدامات**. فالحارس الذي يمشي على موضع الهارب
  // المختفي يُشتبك معه — والقناة هنا **الجسد لا البصر**، وهي مفتوحة للاعب
  // البشري كما للبوت. ولو حجبناها عن البوت وحده لصار للعبة قانونان: الحارس
  // البشري يصطدم، والبوت يمرّ من الجسد.
  //
  // **والفحص يثبّت هذا الحدّ** كي لا يُقرأ إصلاح «لا يرى المختفي» على أنه «لا
  // يصطدم به» فيُحجب لاحقاً بالخطأ، وكي لا يُعاد فتح الباب الآخر (الاستهداف من
  // بعيد) باسم الاصطدام.
  const { match, bot, runner } = await startGuardianBotMatch();
  runner.cards.invisibilityUntil = Date.now() + 60000;
  // **والاصطدام يُقاس على قناته هو، لا على قرعة الدورية.** الدورية تختار بين
  // خطوة (٦٥٪) وانتقال منطقة (٣٥٪)، فقياس الاصطدام عبرها يجعل الفحص يفشل في
  // ثلث التشغيلات بلا عطل — وهو أسوأ من غياب الفحص. والقناة الحقيقية هي
  // `checkProximityAfterMove`، وهي تُنادى بعد كل حركة (بوتاً أو لاعباً).
  bot.distance = 8;
  bot.direction = 'backward';
  runner.distance = 5;

  await match.useAttack(bot);
  assert.equal(
    match.game.attackLock?.engagedRunnerId,
    'r',
    'الاصطدام الهجومي عن قرب بالهارب المختفي لم يُشتبك — والاصطدام قناة مكشوفة في القواعد',
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// ٥) الانقطاع يُبَثّ، والعودة تُعيد الحالة واللقطة
// ─────────────────────────────────────────────────────────────────────────────

async function startLiveHumanMatch() {
  const { match, state } = makeMatch();
  const owner = register(match);
  match.clients.get(owner).isOwner = true;
  await send(match, owner, 'join', { userId: 'g', role: 'pending' }, 'join-g');

  const runnerSocket = register(match);
  await send(match, runnerSocket, 'join', { userId: 'r', role: 'pending' }, 'join-r');

  const spectatorSocket = register(match);
  await send(match, spectatorSocket, 'join', { userId: 's', role: 'spectator' }, 'join-s');

  await send(match, owner, 'start', {
    ownerId: 'g',
    guardianId: 'g',
    runnerIds: ['r'],
    spectatorIds: ['s'],
  });
  assert.equal(lastError(owner), null, 'البدء يجب أن ينجح');
  await send(match, runnerSocket, 'jump_from_plane', {}, 'jump-r');

  return { match, state, owner, runnerSocket, spectatorSocket };
}

async function test_disconnect_during_a_live_match_is_broadcast_with_a_snapshot() {
  const { match, owner, spectatorSocket, runnerSocket } = await startLiveHumanMatch();
  assert.equal(match.game.started, true);
  assert.equal(match.game.winnerId, null, 'المباراة يجب أن تكون جارية');

  await match.removeClient(runnerSocket);

  const toGuardian = eventsOf(owner, 'player_disconnected');
  assert.equal(toGuardian.length, 1, 'الانقطاع لم يُبَثّ ⇒ اللعبة تبدو متجمّدة بلا سبب');
  assert.equal(toGuardian[0].userId, 'r', 'الحدث يجب أن يحمل المنقطع');
  assert.equal(toGuardian[0].role, 'runner');
  // **واللقطة تتبع الحدث** لأن `saveAndBroadcast` تبثّ الاثنين: من لم يقرأ نصّ
  // الحدث يرى الحالة الجديدة في اللقطة التالية بلا مسار خاص.
  assert.ok(
    snapshotFollowsEvent(owner, 'player_disconnected'),
    'الحدث وصل بلا لقطة ⇒ حالة اللاعبين لم تتحدّث عند من بقي',
  );
  assert.equal(eventsOf(spectatorSocket, 'player_disconnected').length, 1, 'المتفرّج أيضاً يجب أن يعرف');
  assert.equal(match.game.players.r.connected, false);
}

async function test_reconnect_restores_the_player_and_sends_a_full_snapshot() {
  const { match, owner, runnerSocket } = await startLiveHumanMatch();
  await match.removeClient(runnerSocket);
  const phaseBefore = match.game.phase;

  const reconnectSocket = register(match);
  await send(match, reconnectSocket, 'join', { userId: 'r', role: 'pending' }, 'join-r-again');

  assert.equal(lastError(reconnectSocket), null, 'العودة يجب أن تُقبل');
  assert.equal(match.game.players.r.connected, true, 'اللاعب بقي منقطعاً بعد عودته');
  assert.equal(match.game.players.r.role, 'runner', 'العودة لا تُغيّر الدور');

  // **واللقطة كاملةً في النداء نفسه:** العائد لا يملك أي حالة، ولو انتظر بثّاً
  // لاحقاً لَبدأ بلوحة فارغة تُعلن «انتظر بدء المباراة» في منتصف مباراة جارية.
  const snapshot = lastSnapshot(reconnectSocket);
  assert.notEqual(snapshot, null, 'العائد لم يستقبل لقطة إطلاقاً');
  assert.equal(snapshot.role, 'runner', 'اللقطة يجب أن تحمل دوره');
  assert.equal(snapshot.phase, phaseBefore, 'اللقطة يجب أن تحمل المرحلة الحالية');
  assert.equal(snapshot.started, true);

  // **والباقي يعرف أنه عاد** — وإلا بقي الحارس يظنّ أن هدفه خرج.
  assert.equal(eventsOf(owner, 'member_reconnected').length, 1, 'لم يُبَثّ `member_reconnected`');
}

async function test_disconnect_before_the_match_is_not_broadcast() {
  // **الحارس على الاتجاه المعاكس:** إعلان الانقطاع خارج مباراة جارية ضجيج —
  // قبل البدء وبعد الفوز يكون الانقطاع شأن غرفة لا شأن مباراة.
  const { match } = makeMatch();
  const owner = register(match);
  match.clients.get(owner).isOwner = true;
  await send(match, owner, 'join', { userId: 'g', role: 'pending' }, 'join-g');
  const other = register(match);
  await send(match, other, 'join', { userId: 'r', role: 'pending' }, 'join-r');

  await match.removeClient(other);

  assert.equal(eventsOf(owner, 'player_disconnected').length, 0, 'أُعلن انقطاع قبل بدء المباراة');
  assert.equal(match.game.players.r.connected, false, 'الحالة يجب أن تُحفظ بلا بثّ');
}

async function test_a_spectator_disconnect_is_not_a_match_event() {
  const { match, owner, spectatorSocket } = await startLiveHumanMatch();

  await match.removeClient(spectatorSocket);

  // **المتفرّج ليس مشاركاً:** لا هارب ولا حارس، فخروجه لا يجعل المباراة ناقصة.
  assert.equal(eventsOf(owner, 'player_disconnected').length, 0, 'أُعلن خروج متفرّج كحدث مباراة');
}

async function test_guardian_wrong_direction_returns_direction_error() {
  const { match, owner } = await startLiveHumanMatch();
  const g = match.game.players.g;
  const r = match.game.players.r;
  r.immuneUntil = null;
  g.region = 'north';
  r.region = 'north';
  g.distance = 20;
  r.distance = 15;
  g.direction = 'forward';

  await send(match, owner, 'use_card', { card: 'attack', targetUserId: 'r' }, 'g-wrong-dir');
  assert.equal(lastError(owner), 'attack_wrong_direction');
}

async function test_phase4_runner_bot_claims_and_attacks_guardian() {
  const { match, runnerSocket } = await startLiveHumanMatch();
  const { match: botMatch, owner, runnerBotId } = await (async () => {
    const setup = makeMatch();
    const o = register(setup.match);
    setup.match.clients.get(o).isOwner = true;
    await send(setup.match, o, 'join', { userId: 'g', role: 'pending' }, 'j-g');
    const bId = await addBot(setup.match, o, 'hard');
    await send(setup.match, o, 'start', {
      ownerId: 'g',
      guardianId: 'g',
      runnerIds: [bId],
      spectatorIds: [],
    });
    const b = setup.match.game.players[bId];
    await setup.match.runBotRunner(b); // bot jumps
    setup.match.game.planeDrop.active = false;
    setup.match.game.phase = 4;
    b.immuneUntil = null;
    b.cards.attackDamage = 2;
    setup.match.game.players.g.region = 'north';
    setup.match.game.players.g.distance = 20;
    setup.match.game.players.g.health = 12;
    b.region = 'north';
    b.distance = 16;
    return { match: setup.match, owner: o, runnerBotId: bId };
  })();

  await botMatch.runBotRunner(botMatch.game.players[runnerBotId]);
  assert.equal(botMatch.game.encounterClaim?.userId, runnerBotId);
  assert.equal(botMatch.game.players.g.health, 10);
  assert.ok(eventsOf(owner, 'encounter_claimed').length >= 1);
  // Suppress unused variable lint in parent helper ref.
  assert.ok(match && runnerSocket);
}

async function test_phase4_stationary_runner_within_six_meters_auto_claims_on_attack() {
  const { match, runnerSocket } = await startLiveHumanMatch();
  match.game.phase = 4;
  const g = match.game.players.g;
  const r = match.game.players.r;
  r.immuneUntil = null;
  g.region = 'north';
  r.region = 'north';
  g.distance = 20;
  r.distance = 15;
  r.direction = 'forward';
  r.cards.attackDamage = 2;
  g.health = 12;

  await send(match, runnerSocket, 'use_card', { card: 'attack', targetUserId: null }, 'p4-auto-claim');
  assert.equal(lastError(runnerSocket), null);
  assert.equal(match.game.encounterClaim?.userId, 'r');
  assert.equal(g.health, 10);
}

// ─────────────────────────────────────────────────────────────────────────────

const tests = [
  test_bot_runner_jumps_even_with_a_guardian_bot_present,
  test_no_bot_action_once_every_bot_runner_has_jumped,
  test_guardian_bot_does_not_attack_a_hidden_runner,
  test_the_same_position_attacks_when_the_runner_is_visible,
  test_hidden_runner_gets_patrol_instead_of_a_frozen_guardian,
  test_collision_still_reaches_a_hidden_runner,
  test_disconnect_during_a_live_match_is_broadcast_with_a_snapshot,
  test_reconnect_restores_the_player_and_sends_a_full_snapshot,
  test_disconnect_before_the_match_is_not_broadcast,
  test_a_spectator_disconnect_is_not_a_match_event,
  test_guardian_wrong_direction_returns_direction_error,
  test_phase4_runner_bot_claims_and_attacks_guardian,
  test_phase4_stationary_runner_within_six_meters_auto_claims_on_attack,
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
  console.error(`\nفشل ${failed} من ${tests.length} حراسة في البوتات والانقطاع.`);
  process.exit(1);
}
console.log(`\nنجحت ${tests.length} حراسة في البوتات والانقطاع.`);
