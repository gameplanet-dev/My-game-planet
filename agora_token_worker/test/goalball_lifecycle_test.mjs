// عقد دورة حياة مباراة كرة الهدف على الخادم.
//
// **العطل الذي يحرسه هذا الملف (شكوى اللاعب):**
//   «في بعض الأحيان نلعب المباراة الأولى جيداً، نعيد الثانية فتحدث مشاكل في
//   الصد والتحضير حيث تعلق.»
//
// جذر العطل كان في العميل (`resumed` لم تُصفّر أقفال الإيماء)، لكن الجانب
// الخادمي له عقد صريح: **كل انتقال حالة يجب أن يُعيد أزمنة الجاهزية إلى قيمة
// متسقة مع الوضع الجديد**. إن نسي أحدهم ذلك، يبقى `throwReadyAt` في المستقبل
// فيُسقَط كل رمي بصمت — ويبدو للاعب أن اللعبة تجمّدت.
//
// نتحقق هنا من:
//  1. `start` يُصفّر `inputReadyAt` و`throwReadyAt` تماماً (لا وراثة من مباراة سابقة).
//  2. `stop` يُصفّرهما.
//  3. `resume` يُعطي ثانية واحدة فقط (١٠٠٠ms) لا أكثر — وإلا طال الانتظار.
//  4. `prepare` مرفوض قبل `inputReadyAt` ومقبول بعده.
//  5. `throw` مرفوض قبل `throwReadyAt` ومقبول بعده.
//  6. مباراة ثانية بعد `stop` تُقبل رمياً فوراً بلا أقفال موروثة.
import assert from 'node:assert/strict';

import { GoalballMatchObject } from '../src/goalball_match.js';

class MemoryStorage {
  value = null;
  alarmTime = null;
  putCount = 0;
  setAlarmCount = 0;
  deleteAlarmCount = 0;

  async get() {
    return this.value;
  }

  async put(_, value) {
    this.putCount += 1;
    this.value = structuredClone(value);
  }

  async setAlarm(time) {
    this.setAlarmCount += 1;
    this.alarmTime = time;
  }

  async deleteAlarm() {
    this.deleteAlarmCount += 1;
    this.alarmTime = null;
  }
}

function makeMatch() {
  const sent = [];
  const storage = new MemoryStorage();
  const sockets = [];
  const context = {
    storage,
    getWebSockets: () => sockets,
    acceptWebSocket: () => {},
  };
  const match = new GoalballMatchObject(context, {});
  const ownerSocket = {
    readyState: 1,
    send: (raw) => sent.push(JSON.parse(String(raw))),
    deserializeAttachment: () => ({ uid: 'p1', isOwner: true, roomId: 'r1' }),
  };
  const defenderSocket = {
    readyState: 1,
    send: (raw) => sent.push(JSON.parse(String(raw))),
    deserializeAttachment: () => ({ uid: 'p2', isOwner: false, roomId: 'r1' }),
  };
  sockets.push(ownerSocket, defenderSocket);
  return { match, storage, sent, ownerSocket, defenderSocket, sockets };
}

const owner = { isOwner: true, uid: 'p1' };

async function startMatch(match, ownerSocket, roomId) {
  await match.start(ownerSocket, owner, {
    roomId,
    playerOne: { id: 'p1', name: 'الأول' },
    playerTwo: { id: 'p2', name: 'الثاني' },
    gameMode: 'normal',
  });
}

// 1) start يصفّر أزمنة الجاهزية تماماً
{
  const { match, ownerSocket } = makeMatch();
  await match.ensureState();
  // لوّث الحالة كأن مباراة سابقة تركت أقفالاً في المستقبل.
  match.state.inputReadyAt = Date.now() + 60_000;
  match.state.throwReadyAt = Date.now() + 60_000;
  await startMatch(match, ownerSocket, 'r-start');
  assert.equal(match.state.status, 'running');
  assert.equal(match.state.inputReadyAt, 0, 'start must clear inputReadyAt');
  assert.equal(match.state.throwReadyAt, 0, 'start must clear throwReadyAt');
  console.log('ok: start clears readiness locks');
}

// 2) stop يصفّرهما
{
  const { match, ownerSocket } = makeMatch();
  await match.ensureState();
  await startMatch(match, ownerSocket, 'r-stop');
  match.state.inputReadyAt = Date.now() + 30_000;
  match.state.throwReadyAt = Date.now() + 30_000;
  await match.stop(ownerSocket, owner);
  assert.equal(match.state.status, 'stopped');
  assert.equal(match.state.inputReadyAt, 0);
  assert.equal(match.state.throwReadyAt, 0);
  console.log('ok: stop clears readiness locks');
}

// 3) resume يمنح ثانية واحدة فقط
{
  const { match, ownerSocket } = makeMatch();
  await match.ensureState();
  await startMatch(match, ownerSocket, 'r-resume');
  await match.pause(ownerSocket, owner);
  assert.equal(match.state.status, 'paused');
  const before = Date.now();
  await match.resume(ownerSocket, owner);
  const delta = match.state.throwReadyAt - before;
  assert.ok(delta >= 900 && delta <= 1500, `resume lockout should be ~1000ms, got ${delta}`);
  assert.equal(
    match.state.throwReadyAt,
    match.state.inputReadyAt,
    'resume must align input and throw readiness',
  );
  console.log('ok: resume grants a 1s lockout only');
}

// 4) prepare مرفوض قبل inputReadyAt ومقبول بعده
{
  const { match, ownerSocket, sent } = makeMatch();
  await match.ensureState();
  await startMatch(match, ownerSocket, 'r-prepare');
  await match.resume(ownerSocket, owner); // no-op: status is running, not paused
  match.state.inputReadyAt = Date.now() + 5_000;
  const before = sent.length;
  await match.prepare(ownerSocket, { uid: 'p1', isOwner: true });
  assert.equal(
    sent.length,
    before,
    'prepare must be silent before inputReadyAt',
  );
  match.state.inputReadyAt = Date.now() - 1;
  await match.prepare(ownerSocket, { uid: 'p1', isOwner: true });
  assert.ok(
    sent.length > before,
    'prepare must broadcast once inputReadyAt has passed',
  );
  assert.equal(sent[sent.length - 1].type, 'prepared');
  console.log('ok: prepare respects inputReadyAt');
}

// 5) throw مرفوض قبل throwReadyAt ومقبول بعده
{
  const { match, ownerSocket } = makeMatch();
  await match.ensureState();
  await startMatch(match, ownerSocket, 'r-throw');
  match.state.throwReadyAt = Date.now() + 5_000;
  await match.throwBall(ownerSocket, { uid: 'p1', isOwner: true }, 'up');
  assert.equal(
    match.state.direction,
    null,
    'throw must be ignored before throwReadyAt',
  );
  match.state.throwReadyAt = Date.now() - 1;
  await match.throwBall(ownerSocket, { uid: 'p1', isOwner: true }, 'up');
  assert.equal(match.state.direction, 'up', 'throw must be accepted after throwReadyAt');
  console.log('ok: throw respects throwReadyAt');
}

// 6) مباراة ثانية بعد الإيقاف لا ترث أي قفل — هذا جوهر شكوى «تعلق في الثانية»
{
  const { match, ownerSocket } = makeMatch();
  await match.ensureState();
  await startMatch(match, ownerSocket, 'r-second');
  // احسم الجولة الأولى برمية لتدخل الأقفال الزمنية للمؤثرات.
  await match.throwBall(ownerSocket, { uid: 'p1', isOwner: true }, 'down');
  assert.equal(match.state.direction, 'down');
  await match.resolveThrowAtDeadline('p1');
  assert.ok(match.state.throwReadyAt > 0, 'resolution sets a throw lockout');
  await match.stop(ownerSocket, owner);
  // المباراة الثانية
  await startMatch(match, ownerSocket, 'r-second');
  assert.equal(match.state.status, 'running');
  assert.equal(match.state.round, 1, 'a fresh match starts at round 1');
  assert.equal(match.state.inputReadyAt, 0, 'no inherited input lock');
  assert.equal(match.state.throwReadyAt, 0, 'no inherited throw lock');
  // الرمية تعمل فوراً بلا انتظار.
  await match.throwBall(ownerSocket, { uid: 'p1', isOwner: true }, 'center');
  assert.equal(match.state.direction, 'center', 'second match throws immediately');
  console.log('ok: second match inherits no locks');
}

// 7) اللقطة تُرسل عند كل اتصال — عقد يعتمد عليه العميل لإعادة المزامنة
//
//    العميل صار يُصفّر أقفاله المحلية عند وصول `snapshot`، لأن اللقطة تصل عند
//    إعادة الاتصال وتحمل مباراة قد تكون جديدة (جولة 1 وحامل كرة آخر) بينما
//    أقفال العميل من المباراة السابقة ما زالت قائمة. لو توقّف الخادم عن إرسال
//    اللقطة يوماً، عاد عطل «تعلق الصد والتحضير» صامتاً بلا أي خطأ ظاهر.
//
//    **حدّ هذا الفحص، بصراحة:** `WebSocketPair` كائن عام في workerd وحده،
//    فتستحيل تهيئته في Node (`ReferenceError: WebSocketPair is not defined`).
//    لذلك نتحقق من **شكل الرسالة واكتمال حالتها**، لا من أن `fetch` أرسلها.
//    إثبات الإرسال الفعلي موجود بالفعل في `test/integration/rps_room_flow_test.mjs`
//    الذي ينتظر `snapshot` بعد كل اتصال على `workerd` حقيقي — فلا نكرّره هنا.
//    لا تدّعِ أن هذا الفحص يغطي مسار `fetch`.
{
  const { match, sent, ownerSocket, sockets } = makeMatch();
  await match.ensureState();
  match.send(ownerSocket, { type: 'snapshot', match: match.publicState() });
  const snapshot = sent.find((m) => m.type === 'snapshot');
  assert.ok(snapshot, 'the snapshot message must be constructible with match state');
  assert.ok(
    snapshot.match && typeof snapshot.match.round === 'number',
    'the snapshot must carry the match state including the round',
  );
  assert.equal(sockets.length, 2, 'the harness must expose both sockets');
  console.log('ok: snapshot shape carries match state (delivery is workerd-only)');
}

// 8) تقليل استهلاك الخادم: لا كتابة ولا منبّه على الرميات المتصلة، وبثّ مضغوط
{
  const { match, storage, sent, ownerSocket, defenderSocket } = makeMatch();
  await match.ensureState();
  const putBeforeStart = storage.putCount;
  const alarmBeforeStart = storage.setAlarmCount;
  await startMatch(match, ownerSocket, 'r-savings');
  assert.equal(storage.putCount - putBeforeStart, 1, 'start should coalesce into 1 storage.put');
  assert.equal(storage.setAlarmCount - alarmBeforeStart, 1, 'start should set alarm once');

  // جولة صدّ كاملة (prepare -> throw -> thrownAck -> defend -> resolve)
  const putsBeforeRally = storage.putCount;
  const alarmsBeforeRally = storage.setAlarmCount;
  const deletesBeforeRally = storage.deleteAlarmCount;
  await match.prepare(ownerSocket, owner);
  const preparedMsg = sent.findLast((m) => m.type === 'prepared');
  assert.equal(preparedMsg?.match, undefined, 'prepared broadcast must omit full match state');

  match.state.throwReadyAt = Date.now() - 1;
  await match.throwBall(ownerSocket, owner, 'up');
  const thrownMsg = sent.findLast((m) => m.type === 'thrown');
  assert.equal(thrownMsg?.match, undefined, 'thrown broadcast must omit full match state');
  assert.equal(typeof thrownMsg?.round, 'number');

  await match.thrownAck({ uid: 'p2', isOwner: false });
  await match.markDefensePending('p2');
  await match.resolveThrowAtDeadline('p1');

  assert.equal(
    storage.putCount - putsBeforeRally,
    0,
    'connected active rally (prepare/throw/thrownAck/defend/block) must perform 0 storage writes',
  );
  assert.equal(
    storage.deleteAlarmCount - deletesBeforeRally,
    0,
    'active rally must perform 0 deleteAlarm calls',
  );
  assert.ok(
    storage.setAlarmCount - alarmsBeforeRally <= 1,
    `active rally should arm shotClock at most once, got ${storage.setAlarmCount - alarmsBeforeRally}`,
  );
  // الهدف يحفظ نقطة التحقّق في كتابة واحدة.
  match.state.throwReadyAt = Date.now() - 1;
  await match.throwBall(defenderSocket, { uid: 'p2', isOwner: false }, 'down');
  const putsBeforeGoal = storage.putCount;
  await match.resolveThrowAtDeadline('p2');
  assert.equal(storage.putCount - putsBeforeGoal, 1, 'scoreGoal must coalesce into 1 storage.put');
  console.log('ok: active connected rally incurs 0 storage writes and compact broadcasts');
}

// 9) ترحيل مباراة أوفلاين جارية للخادم عند دخول صديق أو متفرّج (adoptLocalMatch)
{
  const { match, storage, sent, ownerSocket } = makeMatch();
  await match.ensureState();
  const bot = {
    id: 'bot_ar_1',
    displayName: 'صانع الانتصار@bot',
    locale: 'ar',
    difficulty: 'standard',
    isBot: true,
  };
  const banned = {
    id: 'bot_ar_2',
    displayName: 'المنافس الصامت@bot',
    locale: 'ar',
    difficulty: 'standard',
    isBot: true,
  };

  // رفض غير المخوّل
  await match.adoptLocalMatch(
    { readyState: 1, send: () => {}, deserializeAttachment: () => ({ uid: 'p2', isOwner: false }) },
    { uid: 'p2', isOwner: false },
    { roomId: 'r-handoff', status: 'running', playerOne: { id: 'p1', name: 'الأول' }, botParticipant: bot },
  );
  assert.equal(match.state.status, 'waitingForPlayers', 'non-owner cannot adoptLocalMatch');

  // نقل البوت الجالس قبل بدء المباراة
  await match.adoptLocalMatch(ownerSocket, owner, {
    roomId: 'r-handoff',
    status: 'waitingForPlayers',
    botParticipant: bot,
    bannedBots: [banned],
  });
  assert.equal(match.state.status, 'waitingForPlayers');
  assert.equal(match.state.botParticipant?.id, 'bot_ar_1');
  assert.equal(match.state.bannedBotIds.length, 1);

  // نقل مباراة جارية بكل نقاطها وجولتها ووقتها المتبقي
  const putsBeforeAdopt = storage.putCount;
  await match.adoptLocalMatch(ownerSocket, owner, {
    roomId: 'r-handoff',
    status: 'running',
    playerOne: { id: 'p1', name: 'الأول' },
    botParticipant: bot,
    bannedBots: [banned],
    ballHolderId: 'bot_ar_1',
    playerOneScore: 3,
    playerTwoScore: 2,
    targetScore: 5,
    gameMode: 'freeGoals',
    durationMinutes: 3,
    remainingMatchTimeMs: 90_000,
    orientation: 'sameRight',
    round: 7,
    noGoalRounds: 2,
    blockStreak: 2,
    maxBlockStreak: 3,
  });
  match.cancelBotTimers();
  assert.equal(storage.putCount - putsBeforeAdopt, 1, 'adoptLocalMatch persists once');
  const adoptedMsg = sent.findLast((m) => m.type === 'matchAdopted');
  assert.ok(adoptedMsg, 'adoptLocalMatch broadcasts matchAdopted');
  assert.equal(adoptedMsg.match.status, 'running');
  assert.equal(adoptedMsg.match.playerOneScore, 3);
  assert.equal(adoptedMsg.match.playerTwoScore, 2);
  assert.equal(adoptedMsg.match.round, 7);
  assert.equal(adoptedMsg.match.orientation, 'sameRight');
  assert.equal(adoptedMsg.match.ballHolderId, 'bot_ar_1');

  // الأمان عند التكرار أثناء وجود مباراة جارية: يعيد snapshot ولا يطمس الحالة
  await match.adoptLocalMatch(ownerSocket, owner, {
    roomId: 'r-handoff',
    status: 'running',
    playerOne: { id: 'p1', name: 'الأول' },
    botParticipant: bot,
    playerOneScore: 0,
    playerTwoScore: 0,
  });
  assert.equal(match.state.playerOneScore, 3, 'adoptLocalMatch must not clobber active match');
  console.log('ok: adoptLocalMatch migrates solo offline match seamlessly');
}

console.log('\ngoalball lifecycle checks passed');
process.exit(0);