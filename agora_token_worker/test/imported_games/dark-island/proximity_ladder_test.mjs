// حراسات سلّم الاقتراب في جزيرة الظلام.
//
// **العطل الذي وُلدت منه:** الميزة كانت مبنية **حتى ٣ أمتار فقط**. اللاعب
// الكفيف يسمع خطوة الحارس «قريبة أو بعيداً» (`guardianStepProfile`، حدّه ١٠
// أمتار) ثم يقفز الحكم إلى الاشتباك عند ٣ — **بلا شيء بينهما**. والقياس على
// القرص: `guardian_distance_10m` · `_8m` · `_5m` موجودة بلا مرجع واحد في
// الكود، بينما `guardian_engagement_3m` يعمل. أي أن السلّم بُني ثم توقّف.
//
// **وما يُقاس هنا أربعة أشياء، وكلها تسقط لو حُذف سطر واحد:**
//
// 1. **حدود النطاق صحيحة.** `PROXIMITY_BANDS = [10, 8, 5]` مرتّبة من الأبعد
//    إلى الأقرب، فقراءتها بالترتيب تُعيد ١٠ عند مسافة ٤ أمتار (لأن `4 <= 10`
//    صحيحة) — أي أن اللاعب على بعد خطوة من الاشتباك يُخبَر أنه على عشرة أمتار.
//    والفحص يثبّت أن ٤ أمتار ← ٥ لا ١٠.
// 2. **لا إعلان إلا عند تغيّر النطاق.** الحارس يتحرك كل ثانية تقريباً، فإعلان
//    لكل حركة يعني كلاماً لا يتوقف يضيع فيه الصوت الذي يحمل المعلومة الجديدة.
// 3. **الابتعاد مرة واحدة.** التراجع من ٥ إلى ما بعد ١٠ أمتار **ثلاثة تغيّرات**
//    في النطاق، والمطلوب إعلانٌ واحد لا ثلاثة.
// 4. **الإعلان شخصيّ.** «الحارس على ٨ أمتار منك» صحيحة لها ربٌّ واحد؛ وبثّها
//    لمن لا يقترب منه الحارس يعلّمه أن يخاف ممّن لا يقترب منه.
//
// **والفحص سلوكيّ لا نصّي:** يبنى كائن المباراة الحقيقي ويُحرَّك اللاعبون
// ويُقرأ ما وصل إلى المقابس فعلاً. وحراسة النصّ وحدها كانت ستشهد للميزة
// بالسلامة وهي لا تُبثّ أصلاً.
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
  async deleteAlarm() { this.alarm = null; }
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

function eventNames(socket) {
  return socket.sent
    .filter((message) => message.type === 'event')
    .map((message) => message.payload.name);
}

function proximityNotices(socket) {
  return socket.sent
    .filter((message) => message.type === 'event' && message.payload.name === 'guardian_proximity')
    .map((message) => message.payload.data);
}

function clearSent(...sockets) {
  for (const socket of sockets) socket.sent.length = 0;
}

/// مباراة جارية بحارس `g` وهارِبَين `r1` و`r2`، وقد نزلا من الطائرة.
///
/// **والهاربان اثنان لا واحد على قصد:** التوجيه الشخصيّ لا يُقاس بهاربٍ وحيد،
/// لأن بثّ الإعلان للجميع وعدمه سيان حين لا يوجد إلا سامع واحد. والثاني هو
/// الضابط الذي يكشف البثّ.
async function startLadderMatch() {
  const { match, state } = makeMatch();
  const owner = register(match);
  const runner = register(match);
  const other = register(match);
  match.clients.get(owner).isOwner = true;
  await send(match, owner, 'join', { userId: 'g', role: 'pending' }, 'join-g');
  await send(match, runner, 'join', { userId: 'r1', role: 'pending' }, 'join-r1');
  await send(match, other, 'join', { userId: 'r2', role: 'pending' }, 'join-r2');
  await send(match, owner, 'start', {
    ownerId: 'g', guardianId: 'g', runnerIds: ['r1', 'r2'], spectatorIds: [],
  });
  // ولا حركة قبل أن ينزل الاثنان: `planeDrop.active` ترفض الحركة حتى ينزل الجميع.
  await send(match, runner, 'jump_from_plane');
  await send(match, other, 'jump_from_plane');
  return { match, state, owner, runner, other };
}

/// يضع الثلاثة في المنطقة الوسطى بمسافات محدّدة، ويُصفّر السلّم والمقابس.
///
/// **و`direction: 'forward'` للحارس مقصود:** `facing(guardian, runner)` تصير
/// صحيحة حين `runner.distance >= guardian.distance`، فبإبقاء الهارب **قبل**
/// الحارس على المسار يبقى الاشتباك خارج الفحص — والمقيس هنا السلّم لا الاشتباك.
function place(match, owner, runner, other, guardianDistance, r1Distance, r2Distance) {
  const g = match.game.players.g;
  const r1 = match.game.players.r1;
  const r2 = match.game.players.r2;
  for (const [player, distance] of [[g, guardianDistance], [r1, r1Distance], [r2, r2Distance]]) {
    player.region = 'center';
    player.distance = distance;
    player.direction = 'forward';
    match.resetProximity(player);
  }
  clearSent(owner, runner, other);
}

function step(match, socket, direction = 'forward') {
  return send(match, socket, 'move', { direction, distance: 1 });
}

// ─────────────────────────────────────────────────────────────────────────────
// ١) حدود النطاق — الضابط السلبيّ لترتيب `PROXIMITY_BANDS`
// ─────────────────────────────────────────────────────────────────────────────

async function test_band_boundaries_pick_the_closest_band() {
  const { match } = makeMatch();
  const cases = [
    [11, null], [10, 10], [9, 10],
    [8, 8], [7, 8],
    [5, 5], [4, 5], [0, 5],
  ];
  for (const [distance, expected] of cases) {
    assert.equal(
      match.proximityBandFor(distance),
      expected,
      `المسافة ${distance} أعطت نطاقاً خاطئاً — الترتيب معكوس`,
    );
  }
  // **والقيمة غير الرقمية لا تُنتج نطاقاً.** `distance` قد تكون `null` في
  // كائن لاعب لم يُضبط بعد، و`null <= 10` صحيحة في جافاسكربت (تُحوَّل إلى ٠) —
  // فبلا الفحص الصريح يُعلَن «الحارس على ٥ أمتار» لمسافة مجهولة.
  assert.equal(match.proximityBandFor(null), null, '`null` أُعطيت نطاقاً');
  assert.equal(match.proximityBandFor(Number.NaN), null, '`NaN` أُعطيت نطاقاً');
}

// ─────────────────────────────────────────────────────────────────────────────
// ٢) الاقتراب: ثلاثة إعلانات على السلّم، لا واحد لكل حركة
// ─────────────────────────────────────────────────────────────────────────────

async function test_approach_announces_once_per_band() {
  const { match, owner, runner, other } = await startLadderMatch();
  place(match, owner, runner, other, 40, 27, 5);

  const seen = [];
  // الهارب من المتر ٢٧ إلى ٣٦: المسافة إلى الحارس (٤٠) تنزل من ١٣ إلى ٤.
  for (let i = 0; i < 9; i += 1) {
    clearSent(runner);
    await step(match, runner);
    for (const notice of proximityNotices(runner)) seen.push(notice.band);
  }

  assert.deepEqual(
    seen,
    [10, 8, 5],
    `السلّم أعطى ${JSON.stringify(seen)} بدل [10, 8, 5] — إعلان زائد أو ناقص`,
  );
  const kinds = proximityNotices(runner).length === 0 ? [] : null;
  assert.equal(kinds, null === kinds ? [] : kinds, 'ضبط داخلي');
  assert.equal(match.game.players.r1.proximityBand, 5, 'النطاق المحفوظ ليس الأقرب');
  assert.equal(
    match.game.players.r1.proximityRetreatAnnounced,
    false,
    'راية الابتعاد رُفعت واللاعب يقترب',
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// ٣) الإعلان شخصيّ: لا يصل من لا يقترب منه الحارس
// ─────────────────────────────────────────────────────────────────────────────

async function test_notice_reaches_only_the_runner_it_concerns() {
  const { match, owner, runner, other } = await startLadderMatch();
  // r2 في المنطقة نفسها لكن على الطرف الآخر (مسافة ٣٥) — فهو السامع الذي
  // يكشف البثّ: أي إعلان يصل إليه هو إعلان لا يخصّه.
  place(match, owner, runner, other, 40, 27, 5);

  let total = 0;
  for (let i = 0; i < 9; i += 1) {
    clearSent(runner, other, owner);
    await step(match, runner);
    total += proximityNotices(runner).length;
    assert.equal(
      proximityNotices(other).length,
      0,
      'إعلان اقتراب وصل إلى هاربٍ لا يقترب منه الحارس',
    );
    assert.equal(
      proximityNotices(owner).length,
      0,
      'إعلان اقتراب وصل إلى الحارس نفسه',
    );
  }
  assert.equal(total, 3, `عدد الإعلانات ${total} بدل ٣`);
}

// ─────────────────────────────────────────────────────────────────────────────
// ٤) الابتعاد: مرة واحدة لا مرة لكل نطاق
// ─────────────────────────────────────────────────────────────────────────────

async function test_retreat_announces_exactly_once() {
  const { match, owner, runner, other } = await startLadderMatch();
  place(match, owner, runner, other, 40, 36, 5);
  // نبدأ من نطاق ٥: المسافة ٤ أمتار.
  const first = match.proximityNoticeFor(match.game.players.r1, match.game.players.g);
  assert.equal(first?.kind, 'approach', 'الدخول الأول لم يُعلَن اقتراباً');
  assert.equal(first?.band, 5, 'الدخول الأول أُعلن على نطاق خاطئ');

  const seen = [];
  const notices = [];
  // ثم يتراجع الهارب من المتر ٣٦ إلى ٢٧: المسافة تعلو من ٤ إلى ١٣.
  for (let i = 0; i < 9; i += 1) {
    clearSent(runner);
    await step(match, runner, 'backward');
    for (const notice of proximityNotices(runner)) {
      seen.push(notice.kind);
      notices.push(notice);
    }
  }

  assert.deepEqual(
    seen,
    ['retreat'],
    `الابتعاد أُعلن ${seen.length} مرة بدل مرة واحدة`,
  );
  assert.equal(
    match.game.players.r1.proximityBand,
    null,
    'الخروج من السلّم لم يُصفّر النطاق',
  );
  // **والرقم المعلَن هو النطاق الذي تراجع إليه الهارب لا اللحظة الأخيرة.**
  // التراجع من ٤ أمتار يمرّ بـ٥ ثم ٨ ثم ١٠ ثم خارج السلّم — **أربعة تغيّرات**
  // — ويُعلَن عند أولها (٧ أمتار ⇒ نطاق ٨)، ثم يصمت الباقي. ولو كان الإعلان
  // عند كل تغيّر لسمع اللاعب أربع جمل متلاحقة عن تراجع واحد.
  assert.equal(notices[0]?.band, 8, 'إعلان الابتعاد لم يحمل نطاق التراجع الأول');
  assert.equal(match.game.players.r1.proximityRetreatAnnounced, true, 'راية الابتعاد لم تُرفع');
}

async function test_a_new_approach_after_a_retreat_is_announced_again() {
  const { match, owner, runner, other } = await startLadderMatch();
  place(match, owner, runner, other, 40, 36, 5);
  match.proximityNoticeFor(match.game.players.r1, match.game.players.g);

  // تراجع خطوتين: المسافة ٤ ← ٦ أمتار، والنطاق ٥ ← ٨. فالابتعاد يُعلن وترتفع
  // الراية. (والحدّ **عتبة لا خانة**: ٦ أمتار تقع في نطاق ٨ لأنها تجاوزت ٥.)
  await step(match, runner, 'backward');
  await step(match, runner, 'backward');
  assert.equal(match.game.players.r1.proximityBand, 8, 'التراجع لم يُوسّع النطاق');
  assert.equal(match.game.players.r1.proximityRetreatAnnounced, true, 'راية الابتعاد لم تُرفع');

  // **وعودة الحارس تُعلَن من جديد.** لو بقيت الراية مرفوعة لَصمت التحذير في
  // أخطر لحظة — لحظة عودة الخطر بعد أن ظنّ اللاعب أنه انفرج.
  clearSent(runner);
  await step(match, runner, 'forward');
  const back = proximityNotices(runner)[0];
  assert.equal(back?.kind, 'approach', 'العودة لم تُعلَن اقتراباً');
  assert.equal(back?.band, 5, 'العودة أُعلنت على نطاق خاطئ');
  assert.equal(
    match.game.players.r1.proximityRetreatAnnounced,
    false,
    'العودة لم تُصفّر راية الابتعاد',
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// ٥) الخروج من المنطقة يُصفّر صامتاً — لا «ابتعاد» كاذب
// ─────────────────────────────────────────────────────────────────────────────

async function test_leaving_the_region_resets_silently() {
  const { match, owner, runner, other } = await startLadderMatch();
  place(match, owner, runner, other, 40, 36, 5);
  match.proximityNoticeFor(match.game.players.r1, match.game.players.g);
  assert.equal(match.game.players.r1.proximityBand, 5, 'التهيئة لم تضع النطاق على ٥');

  // الحارس يخرج من المنطقة: المسافة بين موضعين في منطقتين لا معنى لها.
  match.game.players.g.region = 'north';
  clearSent(runner);
  await step(match, runner);
  assert.equal(
    proximityNotices(runner).length,
    0,
    'الخروج من المنطقة أُعلن ابتعاداً — وهو كذب، الحارس قد يكون عند الحدّ',
  );
  assert.equal(match.game.players.r1.proximityBand, null, 'الخروج لم يُصفّر النطاق');
}

async function test_returning_after_a_region_exit_reannounces_the_ladder() {
  const { match, owner, runner, other } = await startLadderMatch();
  place(match, owner, runner, other, 40, 27, 5);
  const g = match.game.players.g;
  const r1 = match.game.players.r1;

  // الحارس يخرج ثم يعود والهارب في المتر ٢٩ (المسافة ١١ — خارج السلّم).
  g.region = 'north';
  r1.distance = 29;
  match.resetProximity(r1);
  g.region = 'center';
  assert.equal(match.proximityNoticeFor(r1, g), null, 'الدخول من خارج السلّم أُعلن');

  // ثم يقترب إلى المتر ٣٠: المسافة ١٠ ⇒ النطاق الأول.
  r1.distance = 30;
  const notice = match.proximityNoticeFor(r1, g);
  assert.equal(notice?.kind, 'approach', 'العودة إلى السلّم لم تُعلَن');
  assert.equal(notice?.band, 10, 'العودة أُعلنت على نطاق خاطئ');
}

// ─────────────────────────────────────────────────────────────────────────────
// ٦) حركة الحارس تُطلق الإعلان، وتأتي بعده لا قبله
// ─────────────────────────────────────────────────────────────────────────────

async function test_guardian_move_triggers_the_notice_after_the_step_event() {
  const { match, owner, runner, other } = await startLadderMatch();
  // الهارب على المتر ٣١ والحارس على ٤٠: المسافة ٩ ⇒ نطاق ١٠.
  place(match, owner, runner, other, 40, 31, 5);
  // الحارس يتحرك نحو الهارب: `backward` تُنقص المتر، و`facing` تصير صحيحة —
  // والمسافة تبقى فوق ٣ فلا اشتباك.
  match.game.players.g.direction = 'backward';
  match.game.players.r1.proximityBand = 10;

  clearSent(runner);
  await step(match, owner, 'backward');
  assert.equal(match.game.players.g.distance, 39, 'الحارس لم يتحرك كما هو متوقَّع');

  const names = eventNames(runner);
  const stepIndex = names.indexOf('moved');
  const noticeIndex = names.indexOf('guardian_proximity');
  assert.notEqual(stepIndex, -1, 'حدث الخطوة لم يصل إلى الهارب');
  assert.notEqual(noticeIndex, -1, 'حركة الحارس لم تُطلق إعلان الاقتراب');
  assert.ok(
    stepIndex < noticeIndex,
    'التحذير سبق الخطوة التي سبّبته — يسمع اللاعب التحذير قبل سببه',
  );
  // المسافة صارت ٨ ⇒ نطاق ٨، والرقم المُرسَل هو المسافة الفعلية مقرَّبة.
  assert.deepEqual(proximityNotices(runner)[0], {
    userId: 'r1', kind: 'approach', band: 8, distance: 8,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
// ٧) النطاق يُحفظ في التخزين فينجو من إخراج الكائن من الذاكرة
// ─────────────────────────────────────────────────────────────────────────────

async function test_the_band_is_persisted_so_it_survives_eviction() {
  const { match, state, owner, runner, other } = await startLadderMatch();
  place(match, owner, runner, other, 40, 27, 5);

  for (let i = 0; i < 3; i += 1) await step(match, runner);
  assert.equal(match.game.players.r1.proximityBand, 10, 'النطاق لم يُضبط على ١٠');
  assert.equal(
    state.storage.values.get('game')?.players?.r1?.proximityBand,
    10,
    'النطاق في الذاكرة لا في التخزين — سيُعاد الإعلان بعد كل استيقاظ',
  );

  // والكائن الجديد يقرأ النطاق من التخزين نفسه فلا يُعيد الإعلان.
  // **وإعادة البناء هي أقرب تمثيل لإخراج الكائن من الذاكرة:** الكائن القديم
  // يذهب كاملاً (`this.game` معه)، والجديد يُبنى من التخزين وحده.
  const revived = new DarkIslandMatchObject(state, {});
  await revived.ready;
  assert.equal(
    revived.game.players.r1.proximityBand,
    10,
    'الكائن الجديد لم يقرأ النطاق من التخزين',
  );
  const notice = revived.proximityNoticeFor(revived.game.players.r1, revived.game.players.g);
  assert.equal(notice, null, 'الكائن المستيقظ أعاد إعلان النطاق نفسه');
}

// ─────────────────────────────────────────────────────────────────────────────
// ٨) الاشتباك يُسكِت التحذير ولا يُصفّر السلّم
// ─────────────────────────────────────────────────────────────────────────────

async function test_engagement_silences_but_keeps_the_ladder() {
  const { match, owner, runner, other } = await startLadderMatch();
  place(match, owner, runner, other, 40, 36, 5);
  const g = match.game.players.g;
  const r1 = match.game.players.r1;
  match.proximityNoticeFor(r1, g);
  assert.equal(r1.proximityBand, 5, 'التهيئة لم تضع النطاق على ٥');

  // الحارس يشتبك عن قرب (<= 3م) وهو مواجه ⇒ الاشتباك يُسكِت التحذير ويحفظ النطاق.
  r1.immuneUntil = 0;
  g.distance = 33;
  await match.startEngagement(r1.userId);
  const notices = await match.checkProximityAfterMove(r1);
  assert.equal(match.isEngaged(r1.userId), true, 'الاشتباك لم يقع — الفحص يقيس مساراً آخر');
  assert.deepEqual(notices, [], 'التحذير لم يُسكَت مع الاشتباك');
  assert.equal(
    r1.proximityBand,
    5,
    'الاشتباك صفّر السلّم — فيُعلَن بعده «اقتراب» والحارس يبتعد',
  );
}

// ─────────────────────────────────────────────────────────────────────────────
// ٩) المباراة التالية تبدأ بسلّم نظيف
// ─────────────────────────────────────────────────────────────────────────────

async function test_a_new_match_starts_with_a_clean_ladder() {
  const { match, owner, runner, other } = await startLadderMatch();
  place(match, owner, runner, other, 40, 36, 5);
  match.proximityNoticeFor(match.game.players.r1, match.game.players.g);
  assert.equal(match.game.players.r1.proximityBand, 5, 'التهيئة لم تضع النطاق على ٥');

  await send(match, owner, 'stop_game');
  assert.equal(
    match.game.players.r1.proximityBand,
    null,
    'الإيقاف ترك النطاق — فتبدأ المباراة التالية بسلّم المباراة السابقة',
  );
  assert.equal(
    match.game.players.r1.proximityRetreatAnnounced,
    false,
    'الإيقاف ترك راية الابتعاد مرفوعة',
  );
}

const tests = [
  test_band_boundaries_pick_the_closest_band,
  test_approach_announces_once_per_band,
  test_notice_reaches_only_the_runner_it_concerns,
  test_retreat_announces_exactly_once,
  test_a_new_approach_after_a_retreat_is_announced_again,
  test_leaving_the_region_resets_silently,
  test_returning_after_a_region_exit_reannounces_the_ladder,
  test_guardian_move_triggers_the_notice_after_the_step_event,
  test_the_band_is_persisted_so_it_survives_eviction,
  test_engagement_silences_but_keeps_the_ladder,
  test_a_new_match_starts_with_a_clean_ladder,
];

for (const test of tests) {
  await test();
  console.log(`  ✓ ${test.name}`);
}
console.log('proximity_ladder_test.mjs: all assertions passed');
