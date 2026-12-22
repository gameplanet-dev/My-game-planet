// عقد موعد الدور في 99 — النجاة من إخراج الكائن من الذاكرة.
//
// **العطل الذي يحرسه هذا الملف:**
//   `setTimeout`/`setInterval` تعيشان في **ذاكرة الكائن فقط**. مع واجهة
//   WebSocket Hibernation (`ctx.acceptWebSocket`) يُخرَج الكائن من الذاكرة بعد
//   فترة خمول، فتموت مؤقّتاته بلا أثر ولا يُنادى `alarm()` — لأن لا شيء
//   يُسلِّحه. النتيجة: لاعب يغيب فلا يلعب دوره أحد، أو دور بوت لا يأتي أبداً،
//   **والمباراة معلّقة إلى الأبد بلا أي رسالة خطأ**.
//
// كان `ninety_nine_match.js` يملك **صفر** `setAlarm`/`alarm`:
//   - `setTimeout(…, NINETY_NINE_BOT_TURN_DELAY_MS)` عند دور البوت
//   - `setTimeout(…, 22000)` عند دور الإنسان
// كلاهما يموت مع الكائن. الإصلاح: الموعد يُحفظ في الحالة المخزّنة
// (`turnDeadlineAt`/`turnDeadlineKind`/`turnDeadlinePlayerId`) ويُسلَّح له
// `ctx.storage.setAlarm`، ويستأنفه `alarm()` عبر `enforceTurnDeadline()`.
//
// **ماذا نتحقق هنا (وما لا نتحقق منه):**
//   نتحقق من **العقد الخالص** لموعد الدور عبر محاكاة صريحة لإخراج الكائن
//   (كائن جديد تماماً يقرأ من نفس التخزين) — وهذا ما يكشف العطل فعلاً.
//   **لا** نتحقق من تسليم `alarm()` نفسه عبر workerd: `setAlarm` هنا دالة
//   محاكاة تُسجّل الوقت فقط. التسليم الحقيقي يحتاج `npm run test:integration`.
import assert from 'node:assert/strict';

import {
  NinetyNineMatchObject,
  NINETY_NINE_BOT_TURN_DELAY_MS,
  NINETY_NINE_HUMAN_TURN_TIMEOUT_MS,
} from '../src/ninety_nine_match.js';

class MemoryStorage {
  value = null;
  alarmTime = null;
  alarmSetCount = 0;

  async get() {
    return this.value;
  }

  async put(_, value) {
    this.value = structuredClone(value);
  }

  async setAlarm(time) {
    this.alarmTime = time;
    this.alarmSetCount += 1;
  }

  async deleteAlarm() {
    this.alarmTime = null;
  }
}

/// كل كائنات المباراة التي أُنشئت في هذا الملف، لإلغاء مؤقتاتها في النهاية.
/// بلا هذا ينتهي الملف ومؤقتات حقيقية ما زالت مسلَّحة، فتنتظر Node أطولها
/// (22000 مللي ثانية لمهلة الدور البشري) قبل أن تسمح للعملية بالخروج.
const liveMatches = [];

/// كائن حيّ واحد + تخزين مشترك. نُعيد دالة تصنع **كائناً جديداً** على نفس
/// التخزين لمحاكاة الاستيقاظ بعد hibernation (لا كائن ساخن واحد لكل السيناريو —
/// الاختبار الذي يستخدم كائناً ساخناً لن يكشف العطل أبداً).
function makeEnv() {
  const storage = new MemoryStorage();
  const sent = [];
  const sockets = [];
  const context = {
    storage,
    getWebSockets: () => sockets,
    acceptWebSocket: () => {},
  };

  const makeObject = () => {
    const match = new NinetyNineMatchObject(context, {});
    // كل كائن يُنشأ هنا يُتتبّع، لإلغاء مؤقتاته في نهاية الملف.
    // اختبارات هذا الملف تُسلّح مؤقتات حقيقية (`scheduleBotTurn` بمدى ثانيتين،
    // و`scheduleHumanTurnTimeout` بمدى 22 ثانية)، ولا يلغيها أحد لأن الكائنات
    // محلية داخل الدوال. بدون التتبّع تنتظر عملية Node انتهاء أطول مؤقّت،
    // فيتوقف `npm run test:worker` نحو 36 ثانية بلا رسالة. انظر `cleanupAll`.
    liveMatches.push(match);
    return match;
  };

  const ownerSocket = {
    readyState: 1,
    send: (raw) => sent.push(JSON.parse(String(raw))),
    deserializeAttachment: () => ({ uid: 'p1', isOwner: true, roomId: 'r1' }),
  };
  sockets.push(ownerSocket);

  return { storage, sent, makeObject, ownerSocket, context, sockets };
}

const owner = { isOwner: true, uid: 'p1' };

/// يجعل الدور دور بوت صالحاً للّعب فعلاً. ثلاثة شروط لازمة وإلا مرّ الاختبار
/// «ناجحاً» بلا أن يلعب شيء:
///   1. بوت في `botParticipants` (وإلا `scheduleBotTurn` يخرج مبكراً)،
///   2. **فريق** `t_bot_1` (وإلا `teamForPlayer` يُرجع فارغاً فيبدو غير نشط)،
///   3. **ورقة في اليد** (وإلا `chooseNinetyNineMove` يُرجع null فيخرج).
/// اكتشفنا (2) و(3) بإخراج الحالة فعلاً، لا بالتخمين.
function makeBotTurnCurrent(match) {
  match.state.botParticipants = [{ id: 'bot_1', name: 'بوت', difficulty: 'normal' }];
  match.state.participants.push({ id: 'bot_1', name: 'بوت' });
  match.state.teams.push({
    id: 't_bot_1',
    name: 'بوت',
    memberIds: ['bot_1'],
    points: 10,
    eliminated: false,
  });
  match.state.turnOrder = ['bot_1', ...match.state.turnOrder.filter((id) => id !== 'bot_1')];
  match.state.turnIndex = 0;
  match.state.hands = { ...(match.state.hands || {}), bot_1: [{ id: 'c_bot_1', rank: '5', suit: 'hearts' }] };
}

async function startMatch(match, ownerSocket) {
  await match.start(ownerSocket, owner, {
    roomId: 'r1',
    players: [
      { id: 'p1', name: 'الأول' },
      { id: 'p2', name: 'الثاني' },
    ],
    teamMode: 'individual',
    startingPoints: 10,
  });
}

// 1) دور البوت يُخزَّن موعده ويُسلَّح له alarm — لا مؤقّت ذاكرة وحده
{
  const { storage, makeObject, ownerSocket } = makeEnv();
  const match = makeObject();
  await match.ensureState();
  await startMatch(match, ownerSocket);
  assert.equal(match.state.status, 'running', 'match should be running');

  // نجبر الدور على بوت لنتحقق من فرع البوت بعينه.
  makeBotTurnCurrent(match);
  await match.scheduleBotTurn();

  assert.equal(match.state.turnDeadlineKind, 'bot', 'deadline kind must be bot');
  assert.equal(match.state.turnDeadlinePlayerId, 'bot_1', 'deadline must name the bot');
  assert.ok(
    match.state.turnDeadlineAt > Date.now(),
    'deadline must be in the future',
  );
  assert.ok(storage.alarmTime, 'setAlarm must have been called for a bot turn');
  assert.equal(
    storage.alarmTime,
    match.state.turnDeadlineAt,
    'alarm must be armed on exactly the stored deadline',
  );
  console.log('ok: bot turn stores deadline and arms the alarm');
}

// 2) دور الإنسان يُخزَّن موعده ويُسلَّح له alarm (كان 22000 حرفياً بلا تسليح)
{
  const { storage, makeObject, ownerSocket } = makeEnv();
  const match = makeObject();
  await match.ensureState();
  await startMatch(match, ownerSocket);
  match.state.botParticipants = [];
  match.state.turnOrder = ['p1', 'p2'];
  match.state.turnIndex = 0;
  match.scheduleHumanTurnTimeout();

  assert.equal(match.state.turnDeadlineKind, 'human', 'deadline kind must be human');
  assert.equal(match.state.turnDeadlinePlayerId, 'p1', 'deadline must name the human');
  const delta = match.state.turnDeadlineAt - Date.now();
  assert.ok(
    delta > NINETY_NINE_HUMAN_TURN_TIMEOUT_MS - 1000 &&
      delta <= NINETY_NINE_HUMAN_TURN_TIMEOUT_MS,
    `human deadline should be ~${NINETY_NINE_HUMAN_TURN_TIMEOUT_MS}ms out, got ${delta}`,
  );
  assert.ok(storage.alarmTime, 'setAlarm must have been called for a human turn');
  console.log('ok: human turn stores deadline and arms the alarm');
}

// 3) **الجوهر:** الموعد ينجو من إخراج الكائن — كائن جديد يقرأ من نفس التخزين
{
  const { storage, makeObject, ownerSocket } = makeEnv();
  const first = makeObject();
  await first.ensureState();
  await startMatch(first, ownerSocket);
  makeBotTurnCurrent(first);
  await first.scheduleBotTurn();
  const storedDeadline = first.state.turnDeadlineAt;
  assert.ok(storedDeadline > 0, 'deadline must be stored');

  // إخراج الكائن من الذاكرة: كائن **جديد** لا يعرف شيئاً عن ذاكرة الأول.
  const revived = makeObject();
  assert.equal(revived.state, null, 'a fresh object starts with state = null');
  await revived.ensureState();
  assert.equal(
    revived.state.turnDeadlineAt,
    storedDeadline,
    'the deadline must survive hibernation via storage (not memory)',
  );
  assert.equal(revived.state.turnDeadlineKind, 'bot', 'the kind must survive');
  assert.equal(
    revived.state.turnDeadlinePlayerId,
    'bot_1',
    'the player must survive',
  );
  console.log('ok: deadline survives object eviction (fresh object, same storage)');
}

// 4) alarm على كائن مُخرَج ثم أُعيد يُنفّذ دور البوت (لا يبقى الدور معلّقاً)
{
  const { makeObject, ownerSocket, sent } = makeEnv();
  const first = makeObject();
  await first.ensureState();
  await startMatch(first, ownerSocket);
  makeBotTurnCurrent(first);
  await first.scheduleBotTurn();
  // انتهى الموعد (نتقدّم بالزمن لا بالانتظار)
  first.state.turnDeadlineAt = Date.now() - 1;
  await first.persist();

  const revived = makeObject();
  assert.equal(revived.state, null);
  sent.length = 0;
  // `alarm()` يجب أن يسترجع الحالة أولاً ثم ينفّذ الدور
  await revived.alarm();

  // `applyMove` يبثّ `cardPlayed` — هذا أثر الدور المنفَّذ فعلاً.
  const played = sent.some((m) => m.type === 'cardPlayed');
  assert.ok(
    played,
    'a bot move (cardPlayed) should have been played after the deadline elapsed',
  );
  // الموعد **القديم** انتهى ولا يُعاد. لكن الدور التالي يُسلِّح موعداً **جديداً**
  // (بوت ثم إنسان: `applyMove` ينقل الدور ويستدعي `scheduleBotTurn`/
  // `scheduleHumanTurnTimeout`). لذلك الصحيح ليس «صفراً» بل «موعد مستقبلي
  // يتعلّق بالدور الجديد» — كنت أتوقّع صفراً خطأً في أول كتابة للاختبار.
  assert.ok(
    revived.state.turnDeadlineAt > Date.now(),
    'the new turn must arm a fresh future deadline, not reuse the stale one',
  );
  assert.ok(
    revived.state.turnDeadlinePlayerId,
    'the fresh deadline must name the new current player',
  );
  console.log('ok: alarm enforces the bot turn on a revived object');
}

// 5) alarm قبل الموعد لا يُنفّذ شيئاً ويعيد التسليح
{
  const { storage, makeObject, ownerSocket } = makeEnv();
  const match = makeObject();
  await match.ensureState();
  await startMatch(match, ownerSocket);
  makeBotTurnCurrent(match);
  await match.scheduleBotTurn();
  const armedBefore = storage.alarmSetCount;
  await match.alarm();

  assert.equal(
    match.state.turnDeadlineAt > Date.now(),
    true,
    'an early alarm must not consume the deadline',
  );
  assert.ok(
    storage.alarmSetCount > armedBefore,
    'an early alarm must re-arm the alarm (the object may wake up again)',
  );
  console.log('ok: early alarm re-arms instead of dropping the turn');
}

// 6) موعد دور قديم (تبدّل الدور) لا يُشعل شيئاً — يُنزَّل بصمت
{
  const { makeObject, ownerSocket } = makeEnv();
  const match = makeObject();
  await match.ensureState();
  await startMatch(match, ownerSocket);
  match.state.turnOrder = ['p1', 'p2'];
  match.state.turnIndex = 0;
  // موعد يتحدّث عن بوت لم يعد دوره
  match.state.turnDeadlineAt = Date.now() - 1;
  match.state.turnDeadlineKind = 'bot';
  match.state.turnDeadlinePlayerId = 'bot_ghost';
  const indexBefore = match.state.turnIndex;
  await match.alarm();

  assert.equal(match.state.turnDeadlineAt, 0, 'a stale deadline must be dropped');
  assert.equal(
    match.state.turnIndex,
    indexBefore,
    'a stale deadline must not advance the turn',
  );
  console.log('ok: stale deadline is dropped without playing');
}

// 7) stop/pause يُصفّران الموعد ويلغيان التسليح (لا alarm ميت لاحقاً)
{
  const { storage, makeObject, ownerSocket } = makeEnv();
  const match = makeObject();
  await match.ensureState();
  await startMatch(match, ownerSocket);
  match.state.turnOrder = ['p1', 'p2'];
  match.state.turnIndex = 0;
  match.scheduleHumanTurnTimeout();
  assert.ok(match.state.turnDeadlineAt > 0, 'deadline armed before stop');

  await match.stop(ownerSocket, owner);
  assert.equal(match.state.turnDeadlineAt, 0, 'stop must clear the deadline');
  assert.equal(match.state.turnDeadlineKind, '', 'stop must clear the kind');
  assert.equal(storage.alarmTime, null, 'stop must delete the alarm');
  console.log('ok: stop clears the deadline and deletes the alarm');
}

// 8) انحدار: الحقول الجديدة تُهيَّأ لمباراة محفوظة قبل إضافتها (لا undefined)
{
  const { storage, makeObject } = makeEnv();
  // حالة قديمة بلا حقول الموعد — كما لو كانت مخزّنة قبل هذا الإصلاح.
  await storage.put('ninetyNineMatch', {
    status: 'running',
    participants: [{ id: 'p1', name: 'الأول' }],
    turnOrder: ['p1'],
    turnIndex: 0,
  });
  const match = makeObject();
  await match.ensureState();
  assert.equal(match.state.turnDeadlineAt, 0, 'missing turnDeadlineAt must default to 0');
  assert.equal(match.state.turnDeadlineKind, '', 'missing kind must default to empty');
  assert.equal(
    match.state.turnDeadlinePlayerId,
    '',
    'missing player must default to empty',
  );
  // الحارس لا يرمي على موعد مجهول
  await match.enforceTurnDeadline();
  console.log('ok: legacy stored state gets safe deadline defaults');
}

// 9) الثابتان مُصدَّران ليُختبَرا بالأرقام (لا رقم منسوخ في الاختبار)
{
  assert.equal(typeof NINETY_NINE_BOT_TURN_DELAY_MS, 'number');
  assert.equal(typeof NINETY_NINE_HUMAN_TURN_TIMEOUT_MS, 'number');
  assert.ok(
    NINETY_NINE_HUMAN_TURN_TIMEOUT_MS > NINETY_NINE_BOT_TURN_DELAY_MS,
    'human timeout should exceed the bot delay',
  );
  console.log('ok: turn timing constants are exported and ordered');
}

// 10) ترتيب العمليات: `cancelBotTimer` (deleteAlarm) ثم setAlarm ثم put.
// مسار `scheduleBotTurn` يبدأ بـ`cancelBotTimer` الذي يستدعي `deleteAlarm` — فلو
// جاء التسليح **قبل** التنظيف لبقي alarm غير مسلَّح تماماً، وهي علّة صامتة تماماً
// (الموعد مخزّن والنظام يبدو سليماً، ولا شيء يستيقظ). نتحقق من **الترتيب** لا من
// النتيجة وحدها، لأن النتيجة الصحيحة قد تأتي بالمصادفة من ترتيب خاطئ في حالة أخرى.
{
  const { storage, makeObject, ownerSocket } = makeEnv();
  const ops = [];
  const originalSet = storage.setAlarm.bind(storage);
  const originalDelete = storage.deleteAlarm.bind(storage);
  storage.setAlarm = async (t) => {
    ops.push('setAlarm');
    return originalSet(t);
  };
  storage.deleteAlarm = async () => {
    ops.push('deleteAlarm');
    return originalDelete();
  };

  const match = makeObject();
  await match.ensureState();
  await startMatch(match, ownerSocket);
  makeBotTurnCurrent(match);
  ops.length = 0;
  await match.scheduleBotTurn();

  assert.deepEqual(
    ops,
    ['deleteAlarm', 'setAlarm'],
    'scheduleBotTurn must cancel first, then arm — never arm before cancelling',
  );
  assert.equal(
    storage.alarmTime,
    match.state.turnDeadlineAt,
    'the alarm must end up armed on the stored deadline',
  );
  console.log('ok: scheduleBotTurn cancels before arming (order matters)');
}

console.log('');
console.log('ninety-nine turn deadline checks passed');

// ---------------------------------------------------------------------------
// إلغاء كل المؤقتات التي سلّحتها اختبارات هذا الملف.
//
// المشكلة: كل سيناريو هنا ينشئ كائن مباراة محلياً، و`scheduleBotTurn` /
// `scheduleHumanTurnTimeout` تُسلّح مؤقتات حقيقية في حلقة أحداث Node. الكائنات
// محلية فلا يصل إليها شيء بعد انتهاء الدالة، والمؤقتات تبقى حيّة.
//
// الأثر المقيس: الملف كان يتوقف **36 ثانية** قبل أن يسمح بالخروج (وهو زمن
// أطول مؤقّت: 22000 مللي ثانية لمهلة الدور البشري). وفي `npm run test:worker`
// يظهر ذلك كتوقّف طويل بلا أي رسالة، ويُفسَّر خطأً كتعليق.
//
// `cancelBotTimer` دالة إنتاجية قائمة تُلغي المؤقتين وتُصفّر موعد الدور وتُزيل
// الـalarm. لا نغيّر كود اللعبة، بل ننادي دالة التنظيف الموجودة أصلاً.
// ---------------------------------------------------------------------------
for (const match of liveMatches) {
  match.cancelBotTimer();
}

// تحقّق: إن نجا أي مؤقّت فشل الاختبار صراحةً بدل أن يتوقف صامتاً 22 ثانية.
const stragglers = liveMatches.filter(
  (match) => match.botTimer !== null || match.humanTurnTimer !== null,
);
assert.deepEqual(
  stragglers,
  [],
  'كل مؤقتات المباريات يجب أن تكون ملغاة قبل نهاية الملف، وإلا انتظرت Node طويلاً',
);
console.log('ninety-nine deadline timer cleanup passed');

