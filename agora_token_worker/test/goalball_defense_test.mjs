// عقد الصد في كرة الهدف على الخادم.
//
// **الشكوى التي يحرسها هذا الملف (حرفياً):**
//   «عند محاولة صد بعض الكرات لا تتم الاستجابة ويظهر خطأ في الخادم يمنع الصد.»
//   «اجعل نافذة صد الكرة السريعة 50% من الصوت (يمكن احتساب الصد عند 50% أو 45%).»
//
// سببان مختلفان تماماً كانا يُنتجان العَرَض نفسه، وكلاهما مُصلَح هنا:
//
//  1. **النافذة كانت ضيّقة.** كانت آخر 30% من صوت الكرة، وفي مرحلة الكرة
//     السريعة (700ms) = 210ms فقط — أقصر من زمن رد فعل معقول. فصدٌّ سليم
//     يصل قبل فتح النافذة كان يُهمَل بصمت تام: «لا تتم الاستجابة».
//     النسبة الآن 0.45 (نافذة 360ms في أسرع مرحلة، وهي 800ms).
//     **و«350ms» التي كانت مكتوبة هنا كانت بائتة:** هي 700 × 0.50، أي من عهد
//     أسرع مرحلة 700ms. ثم صارت المرحلة 800ms فصارت النافذة 400ms بـ0.50،
//     وهي اليوم 360ms بـ0.45. والرقم الحي الوحيد هو ما يشتقّه الفحص أدناه.
//
//  2. **خطأ مرئي على صدٍّ متأخر.** كان فحص الهوية (`uid !== defenderId`) **قبل**
//     فحص وجود الرمية، وحسم الجولة يُصفّر `defenderId`. فصدٌّ يصل بعد الحسم
//     بأجزاء من الثانية — بتأخّر الشبكة أو لأن الإيماءة لم تبلغ عتبة الإلتزام
//     إلا متأخرة — كان يُترجَم إلى `not_allowed`، فيرى اللاعب «تعذر إكمال
//     العملية» أثناء محاولته الصد ويظن أن الخادم منعه من الصد.
//
// **حدّ هذا الفحص، بصراحة:** لا يغطي `setTimeout`/`alarm()` (لا يعملان في
// Node)، ولا `fetch`. يغطي منطق `defend` و`resolveThrowAtDeadline` وحدهما.
import assert from 'node:assert/strict';

import { GoalballMatchObject } from '../src/goalball_match.js';
import { defenseWindowRatio } from '../src/goalball_tempo.js';

class MemoryStorage {
  value = null;

  async get() {
    return this.value;
  }

  async put(_, value) {
    this.value = structuredClone(value);
  }

  async setAlarm() {}

  async deleteAlarm() {}
}

function makeMatch() {
  const sent = [];
  const sockets = [];
  const context = {
    storage: new MemoryStorage(),
    getWebSockets: () => sockets,
    acceptWebSocket: () => {},
  };
  const match = new GoalballMatchObject(context, {});
  const socket = (uid, isOwner) => ({
    readyState: 1,
    send: (raw) => sent.push(JSON.parse(String(raw))),
    deserializeAttachment: () => ({ uid, isOwner, roomId: 'r1' }),
  });
  const ownerSocket = socket('p1', true);
  const defenderSocket = socket('p2', false);
  sockets.push(ownerSocket, defenderSocket);
  return { match, sent, ownerSocket, defenderSocket };
}

const attacker = { uid: 'p1', isOwner: true };
const defender = { uid: 'p2', isOwner: false };

/** يبدأ مباراة ويرمي رمية واحدة، ثم يوقف مؤقت الحسم ليبقى الزمن تحت سيطرتنا. */
async function startedMatchWithThrow(direction = 'down') {
  const harness = makeMatch();
  await harness.match.ensureState();
  await harness.match.start(harness.ownerSocket, attacker, {
    roomId: 'r1',
    playerOne: { id: 'p1', name: 'الأول' },
    playerTwo: { id: 'p2', name: 'الثاني' },
    gameMode: 'normal',
  });
  await harness.match.throwBall(harness.ownerSocket, attacker, direction);
  // المؤقت الحقيقي يجعل الاختبار يعتمد على الجدار الزمني؛ نُلغي المؤقت ونضبط
  // الأزمنة يدوياً في كل فحص.
  harness.match.cancelGoalTimer();
  return harness;
}

/** رسائل وصلت بعد نقطة مرجعية. */
function after(sent, index) {
  return sent.slice(index);
}

console.log('── نافذة الصد: آخر 40% من صوت الكرة ──');

// 1) النافذة تفتح عند 60% من الصوت (آخر 40%).
{
  const { match, sent, defenderSocket } = await startedMatchWithThrow('down');
  const interval = match.state.ballSoundIntervalMs;
  const available = match.state.throwDeadline - match.state.defenseOpensAt;
  assert.equal(defenseWindowRatio, 0.40, 'the ratio constant must be 0.40');
  assert.equal(
    available,
    Math.round(interval * 0.40),
    `the defend window must be the last 40% of the sound, got ${available}ms of ${interval}ms`,
  );
  // المدة المطلقة هي ما يشعر به اللاعب: آخر 40% من الصوت.
  assert.ok(
    available >= 300,
    `the shortest stage must still grant a usable window, got ${available}ms`,
  );
  console.log(`ok: window is the last 40% of the sound (${available}ms of ${interval}ms)`);

  // 1b) صدّ في أول 55% من الصوت يُرفض كمبكر (early)، وعند 60% يُقبل.
  const thrownAt = match.state.throwDeadline - interval;
  const realNow = Date.now;
  Date.now = () => thrownAt + Math.round(interval * 0.55);
  const before55 = sent.length;
  await match.defend(defenderSocket, defender, 'down');
  assert.deepEqual(
    after(sent, before55),
    [{ type: 'defend_rejected', reason: 'early' }],
    'defending at 55% elapsed must be rejected as early when window is last 40%',
  );
  Date.now = () => match.state.defenseOpensAt;
  await match.defend(defenderSocket, defender, 'down');
  assert.equal(match.state.pendingDefenderId, 'p2', 'defending at 60% opening must be accepted');
  Date.now = realNow;
}

// 2) صدّ صحيح داخل النافذة: يُسجَّل بلا أي رسالة خطأ، والحسم يُنتج صدّاً.
{
  const { match, sent, defenderSocket } = await startedMatchWithThrow('down');
  match.state.defenseOpensAt = Date.now() - 100;
  match.state.throwDeadline = Date.now() + 10_000;
  const before = sent.length;
  await match.defend(defenderSocket, defender, 'down');
  const emitted = after(sent, before);
  assert.equal(match.state.pendingDefenderId, 'p2', 'a correct defend must be recorded');
  assert.equal(
    emitted.filter((m) => m.type === 'error').length,
    0,
    `a correct defend must not answer with an error, got ${JSON.stringify(emitted)}`,
  );
  await match.resolveThrowAtDeadline('p1');
  assert.equal(match.state.pendingDefenderId, '', 'resolution consumes the pending defend');
  assert.equal(
    sent[sent.length - 1].type,
    'blocked',
    'a recorded defend must resolve as a block, not a goal',
  );
  console.log('ok: an in-window correct defend is recorded and resolves as a block');
}

// 3) صدّ في اتجاه خاطئ داخل النافذة: `missed_defense` صريحة، لا خطأ عام.
{
  const { match, sent, defenderSocket } = await startedMatchWithThrow('down');
  match.state.defenseOpensAt = Date.now() - 100;
  match.state.throwDeadline = Date.now() + 10_000;
  const before = sent.length;
  await match.defend(defenderSocket, defender, 'up');
  const emitted = after(sent, before);
  assert.equal(emitted.length, 1, 'a wrong defend must produce exactly one message');
  assert.equal(emitted[0].type, 'missed_defense');
  assert.equal(emitted[0].expected, 'down', 'the player must be told the expected direction');
  assert.equal(match.state.pendingDefenderId, '', 'a wrong defend must not be recorded');
  console.log('ok: a wrong-direction defend answers missed_defense with the expected direction');
}

// 4) صدّ **قبل** فتح النافذة: صمت. هذا ما كان اللاعب يصفه بـ«لا تتم الاستجابة».
{
  const { match, sent, defenderSocket } = await startedMatchWithThrow('down');
  match.state.defenseOpensAt = Date.now() + 5_000;
  match.state.throwDeadline = Date.now() + 6_000;
  const before = sent.length;
  await match.defend(defenderSocket, defender, 'down');
  const early = after(sent, before);
  assert.deepEqual(early, [{ type: 'defend_rejected', reason: 'early' }], 'v10: an early defend gets an explicit rejection');
  assert.equal(match.state.pendingDefenderId, '', 'an early defend must not be recorded');
  console.log('ok: an early defend is NOT counted (still rejected) but now answers defend_rejected/early');
}

// 5) صدّ بعد انتهاء النافذة (وقبل حسم المؤقت بجزء من الميلي ثانية): صمت.
{
  const { match, sent, defenderSocket } = await startedMatchWithThrow('down');
  match.state.defenseOpensAt = Date.now() - 5_000;
  match.state.throwDeadline = Date.now() - 1;
  const before = sent.length;
  await match.defend(defenderSocket, defender, 'down');
  assert.deepEqual(after(sent, before), [{ type: 'defend_rejected', reason: 'late' }], 'v10: a late defend gets an explicit rejection');
  assert.equal(match.state.pendingDefenderId, '', 'a late defend must not be recorded');
  console.log('ok: a defend after throwDeadline is NOT counted but now answers defend_rejected/late');
}

console.log('');
console.log('── العطل: خطأ خادم مرئي على صدٍّ متأخر ──');

// 6) **قلب العطل.** بعد حسم الجولة (هدف) لا توجد رمية في الهواء، فصدٌّ متأخر
//    من المدافع الشرعي نفسه يجب أن يُهمَل **بصمت**. كان يُرسل `not_allowed`
//    فيُظهر للاعب «تعذر إكمال العملية» في أثناء محاولته الصد.
{
  const { match, sent, defenderSocket } = await startedMatchWithThrow('down');
  // حسم الجولة كهدف: يُصفّر direction و defenderId وينقل الكرة للمدافع.
  await match.resolveThrowAtDeadline('p1');
  assert.equal(match.state.direction, null, 'resolution must clear the throw');
  assert.equal(match.state.defenderId, '', 'resolution must clear the defender');
  assert.equal(match.state.ballHolderId, 'p2', 'the ball moves to the defender');

  const before = sent.length;
  await match.defend(defenderSocket, defender, 'down');
  const emitted = after(sent, before);
  assert.equal(
    emitted.length,
    0,
    `a late defend from the legitimate defender must be silent, got ${JSON.stringify(emitted)}`,
  );
  assert.ok(
    !emitted.some((m) => m.code === 'not_allowed'),
    'a late defend must never answer not_allowed',
  );
  console.log('ok: a late defend after resolution is silent (no not_allowed)');
}

// 7) وكذلك بعد **صدٍّ ناجح**: الصدّة الثانية (إيماءة مكرّرة) صامتة.
{
  const { match, sent, defenderSocket } = await startedMatchWithThrow('down');
  match.state.defenseOpensAt = Date.now() - 100;
  match.state.throwDeadline = Date.now() + 10_000;
  await match.defend(defenderSocket, defender, 'down');
  await match.resolveThrowAtDeadline('p1');
  assert.equal(sent[sent.length - 1].type, 'blocked');
  const before = sent.length;
  await match.defend(defenderSocket, defender, 'down');
  assert.equal(
    after(sent, before).length,
    0,
    'a repeated defend after a block must be silent',
  );
  console.log('ok: a repeated defend after a successful block is silent');
}

// 8) وبعد الإيقاف: `pause` يصفّر الرمية، فالصدّ صامت لا خطأ.
{
  const { match, sent, defenderSocket } = await startedMatchWithThrow('down');
  await match.pause(
    { readyState: 1, send: () => {}, deserializeAttachment: () => ({ uid: 'p1' }) },
    attacker,
  );
  assert.equal(match.state.direction, null, 'pause must clear the throw in flight');
  const before = sent.length;
  await match.defend(defenderSocket, defender, 'down');
  assert.equal(after(sent, before).length, 0, 'a defend while paused must be silent');
  console.log('ok: a defend after pause is silent');
}

// 9) لكن الاستخدام الخاطئ الحقيقي **لا** يُهمَل: صدٌّ من غير المدافع بينما
//    الرمية في الهواء يبقى `not_allowed`. الإصلاح أعلاه لم يُسقط الحماية،
//    بل نقلها إلى الشرط الصحيح (وجود رمية في الهواء).
{
  const { match, sent, ownerSocket } = await startedMatchWithThrow('down');
  match.state.defenseOpensAt = Date.now() - 100;
  match.state.throwDeadline = Date.now() + 10_000;
  const before = sent.length;
  // المهاجم نفسه يحاول الصد.
  await match.defend(ownerSocket, attacker, 'down');
  const emitted = after(sent, before);
  assert.equal(emitted.length, 1, 'a non-defender defend must answer');
  assert.equal(emitted[0].type, 'error');
  assert.equal(emitted[0].code, 'not_allowed');
  assert.equal(match.state.pendingDefenderId, '', 'a non-defender must not record a defend');
  console.log('ok: a non-defender defend during a live throw still answers not_allowed');
}



console.log('');
console.log('── v10: تعويض زمن الشبكة (إزاحة لا توسيع) ──');

// 7) thrownAck بعد rtt=100ms يُزيح فتح النافذة وإغلاقها بالمقدار نفسه (الطول ثابت).
{
  const { match } = await startedMatchWithThrow('down');
  const lengthBefore = match.state.throwDeadline - match.state.defenseOpensAt;
  const opensBefore = match.state.defenseOpensAt;
  const deadlineBefore = match.state.throwDeadline;
  const realNow = Date.now;
  const t0 = match.thrownBroadcastAt;
  Date.now = () => t0 + 100;
  await match.thrownAck(defender);
  Date.now = realNow;
  assert.equal(match.state.defenseOpensAt - opensBefore, 100, 'opens shifts by rtt');
  assert.equal(match.state.throwDeadline - deadlineBefore, 100, 'deadline shifts by rtt');
  assert.equal(match.state.throwDeadline - match.state.defenseOpensAt, lengthBefore, 'window length is unchanged');
  match.cancelGoalTimer();
  console.log('ok: thrownAck shifts the whole window by the measured round trip, length unchanged');
}

// 8) السقف 150ms، وack من غير المدافع أو مكرر لا يغيّر شيئاً، ورسالة تحت 20ms تُتجاهل.
{
  const { match } = await startedMatchWithThrow('down');
  const opensBefore = match.state.defenseOpensAt;
  const realNow = Date.now;
  const t0 = match.thrownBroadcastAt;
  Date.now = () => t0 + 900;
  await match.thrownAck(attacker); // ليس المدافع
  assert.equal(match.state.defenseOpensAt, opensBefore, 'attacker ack ignored');
  await match.thrownAck(defender);
  Date.now = realNow;
  assert.equal(match.state.defenseOpensAt - opensBefore, 150, 'shift is capped at 150ms');
  const again = match.state.defenseOpensAt;
  await match.thrownAck(defender);
  assert.equal(match.state.defenseOpensAt, again, 'a second ack changes nothing');
  match.cancelGoalTimer();

  const h2 = await startedMatchWithThrow('up');
  const o2 = h2.match.state.defenseOpensAt;
  const rn = Date.now;
  Date.now = () => h2.match.thrownBroadcastAt + 5;
  await h2.match.thrownAck(defender);
  Date.now = rn;
  assert.equal(h2.match.state.defenseOpensAt, o2, 'a tiny rtt (<20ms) does not shift');
  h2.match.cancelGoalTimer();
  console.log('ok: shift capped at 150ms; wrong-player, repeated and tiny acks change nothing');
}

// 9) صدّ يصل بعد deadline الأصلي لكن داخل النافذة المُزاحة يُقبل، وبعد المُزاحة يُرفض.
{
  const { match, sent, defenderSocket } = await startedMatchWithThrow('down');
  const t0 = match.thrownBroadcastAt;
  const realNow = Date.now;
  Date.now = () => t0 + 120;
  await match.thrownAck(defender);
  const deadline = match.state.throwDeadline;
  const opens = match.state.defenseOpensAt;
  Date.now = () => deadline - 10; // بعد deadline الأصلي (+1000) بـ110ms
  await match.defend(defenderSocket, defender, 'down');
  assert.equal(match.state.pendingDefenderId, 'p2', 'inside the shifted window: counted');
  match.state.pendingDefenderId = '';
  Date.now = () => deadline + 1;
  const before = sent.length;
  await match.defend(defenderSocket, defender, 'down');
  assert.equal(match.state.pendingDefenderId, '', 'after the shifted deadline: not counted');
  assert.equal(sent[sent.length - 1].reason, 'late');
  Date.now = () => opens - 1;
  await match.defend(defenderSocket, defender, 'down');
  assert.equal(sent[sent.length - 1].reason, 'early', 'before the shifted opening: still early');
  Date.now = realNow;
  match.cancelGoalTimer();
  console.log('ok: defend accepted inside the shifted window, early/late outside it still rejected');
}

// 10) تسامح التحضير ← الرمية: الرمية تصل بعد 240ms من التحضير تُقبل (كان 330ms صارماً).
{
  const harness = makeMatch();
  const m = harness.match;
  await m.ensureState();
  await m.start(harness.ownerSocket, attacker, {
    roomId: 'r1',
    playerOne: { id: 'p1', name: 'الأول' },
    playerTwo: { id: 'p2', name: 'الثاني' },
    gameMode: 'normal',
  });
  const realNow = Date.now;
  const base = realNow();
  Date.now = () => base;
  m.state.inputReadyAt = 0;
  m.state.throwReadyAt = 0;
  await m.prepare(harness.ownerSocket, attacker);
  Date.now = () => base + 200;
  await m.throwBall(harness.ownerSocket, attacker, 'up');
  assert.equal(m.state.direction, null, '200ms after prepare: still too early (tolerance is 100ms only)');
  Date.now = () => base + 235;
  await m.throwBall(harness.ownerSocket, attacker, 'up');
  Date.now = realNow;
  assert.equal(m.state.direction, 'up', '235ms after prepare: accepted (330 - 100 tolerance)');
  m.cancelGoalTimer();
  console.log('ok: a throw 235ms after prepare is accepted; 200ms is still rejected');
}

console.log('\ngoalball defense checks passed');
process.exit(0);
