// عقد مواقيت كرة الهدف — النجاة من إخراج الكائن من الذاكرة.
//
// **العطل الذي يحرسه هذا الملف:**
//   `setTimeout`/`setInterval` تعيشان في **ذاكرة الكائن فقط**. ومع واجهة
//   WebSocket Hibernation (`ctx.acceptWebSocket`) يُخرَج الكائن بعد خمول فتموت
//   مؤقّتاته بلا أثر. وكانت كرة الهدف تُسلِّح منبّهًا (`setAlarm`) لنهاية
//   المباراة **الموقوتة** وحدها — وهي لا توجد في الوضع العادي (الافتراضي).
//   فسبعة مؤقّتات من ثمانية تموت مع الكائن:
//     · ساعة الرمية (٢٢ ثانية) وتحذيرها (١٧)
//     · دور البوت (تحضير ثم رمي)
//     · صدّ البوت
//     · حسم الرمية في الهواء
//     · مهلة الانتظار بعد انقطاع الحامل (٤٥ ثانية)
//   **والنتيجة عطل صامت دائم**: اللاعب يمسك الكرة فلا تُرمى تلقائيًا، أو دور
//   البوت لا يأتي، ولا رسالة خطأ ولا شيء يخبر اللاعب أن عليه فعلًا.
//
// الإصلاح (وهو عقد `ninety_nine_match.js` نفسه): الموعد يُحفظ في الحالة
// (`state.pending = { kind, playerId, at }`)، ويُسلَّح له `setAlarm` على **أقرب**
// موعد، ويستأنفه `alarm()` عبر `enforcePending()`.
//
// **ماذا نتحقق هنا وما لا نتحقق منه:**
//   نتحقق من **العقد الخالص** عبر محاكاة صريحة لإخراج الكائن (كائن جديد تمامًا
//   يقرأ من نفس التخزين) — وهذا ما يكشف العطل فعلًا. **لا** نتحقق من تسليم
//   `alarm()` عبر workerd: `setAlarm` هنا دالة محاكاة تُسجّل الوقت فقط.
import assert from 'node:assert/strict';

import { GoalballMatchObject } from '../src/goalball_match.js';

class MemoryStorage {
  value = null;
  alarmTime = null;
  alarmSetCount = 0;

  async get(key) {
    return key === 'match' ? this.value : null;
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

/// كل كائنات المباراة التي أُنشئت هنا، لإلغاء مؤقّتاتها في نهاية الملف.
/// بلا هذا تنتظر Node أطول مؤقّت حقيقي (٤٥ ثانية لمهلة ما بعد الانقطاع).
const liveMatches = [];

/// كائن حيّ + تخزين مشترك. نُعيد دالة تصنع **كائنًا جديدًا** على نفس التخزين
/// لمحاكاة الاستيقاظ بعد الإخراج — والاختبار الذي يستعمل كائنًا ساخنًا واحدًا
/// لن يكشف العطل أبدًا.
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
    const match = new GoalballMatchObject(context, {});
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
const noOpSocket = { readyState: 1, send: () => {}, deserializeAttachment: () => ({ uid: 'p1', isOwner: true }) };

// ── ١) ساعة الرمية: موعد محفوظ + منبّه مسلَّح ────────────────────────────────
{
  const { storage, makeObject, ownerSocket } = makeEnv();
  const match = makeObject();
  await match.ensureState();
  await match.start(noOpSocket, owner, {
    roomId: 'r1',
    playerOne: { id: 'p1', name: 'الأول' },
    playerTwo: { id: 'p2', name: 'الثاني' },
  });

  assert.equal(match.state.status, 'running', 'المباراة يجب أن تكون جارية');
  assert.equal(match.state.gameMode, 'normal', 'الوضع الافتراضي هو normal');
  assert.equal(match.isTimedMode(), false, 'لا نهاية موقوتة في الوضع العادي');

  // **هذا هو جوهر العطل**: في الوضع العادي لا توجد نهاية موقوتة، فكان الكائن
  // يبقى بلا أي منبّه أصلًا.
  assert.ok(storage.alarmTime, 'يجب تسليح منبّه حتى في الوضع العادي');
  assert.equal(
    match.state.pending?.kind,
    'shotClock',
    'حامل الكرة البشرية ⇒ موعد ساعة رمية معلّق',
  );
  assert.equal(
    match.state.pending.playerId,
    match.state.ballHolderId,
    'الموعد المعلّق يسمّي حامل الكرة',
  );
  assert.equal(
    storage.alarmTime,
    match.state.pending.at,
    'المنبّه مسلَّح على موعد ساعة الرمية',
  );
  assert.ok(
    match.state.pending.at > Date.now(),
    'الموعد في المستقبل لا في الماضي',
  );
  console.log('ok: ساعة الرمية تحفظ موعدها وتُسلّح له منبّهًا (الوضع العادي)');
}

// ── ٢) الموعد ينجو من إخراج الكائن ──────────────────────────────────────────
{
  const { storage, makeObject, ownerSocket } = makeEnv();
  const match = makeObject();
  await match.ensureState();
  await match.start(noOpSocket, owner, {
    roomId: 'r2',
    playerOne: { id: 'p1', name: 'الأول' },
    playerTwo: { id: 'p2', name: 'الثاني' },
  });
  const storedAt = match.state.pending.at;

  // إخراج الكائن: كائن جديد تمامًا، نفس التخزين.
  const revived = makeObject();
  await revived.ensureState();

  assert.equal(revived.state.pending?.kind, 'shotClock', 'نوع الموعد ينجو');
  assert.equal(revived.state.pending.at, storedAt, 'قيمة الموعد تنجو بالضبط');
  assert.equal(
    revived.state.pending.playerId,
    match.state.ballHolderId,
    'صاحب الموعد ينجو',
  );
  console.log('ok: موعد ساعة الرمية ينجو من إخراج الكائن (كائن جديد، نفس التخزين)');
}

// ── ٣) الموعد المنقضي **يُنفَّذ** عند الاستيقاظ لا يُهمَل ───────────────────
{
  const { storage, makeObject, ownerSocket } = makeEnv();
  const match = makeObject();
  await match.ensureState();
  await match.start(noOpSocket, owner, {
    roomId: 'r3',
    playerOne: { id: 'p1', name: 'الأول' },
    playerTwo: { id: 'p2', name: 'الثاني' },
  });
  const holderId = match.state.ballHolderId;

  // نُخرج الكائن، ثم نُقدّم الموعد إلى الماضي لمحاكاة انقضاء المهلة أثناء
  // الخمول (وهذا ما يحدث فعلًا: الكائن مُخرَج والزمن يمضي).
  const revived = makeObject();
  await revived.ensureState();
  assert.equal(revived.state.direction, null, 'لا رمية في الهواء قبل الاستيقاظ');
  revived.state.pending.at = Date.now() - 1;

  await revived.alarm();

  assert.notEqual(
    revived.state.direction,
    null,
    'ساعة رمية منقضية ⇒ تُرمى الكرة تلقائيًا عند الاستيقاظ',
  );
  // والرمية نفسها تفتح موعدًا جديدًا (حسم الرمية)، فالموعد المعلّق لا يصير
  // فارغًا بل ينتقل إلى المرحلة التالية — وهذا هو السلوك الصحيح.
  assert.equal(
    revived.state.pending?.kind,
    'goal',
    'الرمية التلقائية تُسلِّح موعد حسم الرمية',
  );
  assert.equal(revived.state.pending.playerId, holderId, 'الحسم باسم الرامي');
  assert.ok(storage.alarmTime, 'ومنبّه مسلَّح للموعد الجديد');
  assert.ok(holderId, 'حامل الكرة معروف');
  console.log('ok: ساعة رمية منقضية تُنفَّذ عند الاستيقاظ وتُسلِّح موعد الحسم');
}

// ── ٤) الموعد الذي لم يحلّ **يُعاد تسليحه** لا يُنفَّذ ───────────────────────
{
  const { storage, makeObject, ownerSocket } = makeEnv();
  const match = makeObject();
  await match.ensureState();
  await match.start(noOpSocket, owner, {
    roomId: 'r4',
    playerOne: { id: 'p1', name: 'الأول' },
    playerTwo: { id: 'p2', name: 'الثاني' },
  });

  const revived = makeObject();
  await revived.ensureState();
  const before = storage.alarmTime;
  await revived.alarm();

  assert.equal(revived.state.direction, null, 'الموعد لم يحلّ ⇒ لا رمية');
  assert.equal(revived.state.pending?.kind, 'shotClock', 'الموعد ما زال معلّقًا');
  assert.equal(storage.alarmTime, before, 'المنبّه أُعيد تسليحه على الموعد نفسه');
  console.log('ok: موعد لم يحلّ يُعاد تسليح المنبّه عليه ولا يُنفَّذ');
}

// ── ٥) دور البوت: موعد محفوظ ومنبّه مسلَّح، وينجو من الإخراج ─────────────────
{
  const { storage, makeObject, ownerSocket } = makeEnv();
  const match = makeObject();
  await match.ensureState();
  await match.addBot(noOpSocket, owner, { roomId: 'r5', languageCode: 'ar' });
  await match.start(noOpSocket, owner, {
    roomId: 'r5',
    playerOne: { id: 'p1', name: 'الأول' },
  });
  const botId = match.state.botParticipant.id;

  // نجعل البوت حاملًا للكرة: رمية من البشر ثم حسمها.
  await match.throwFor('p1', 'center');
  match.state.defenseOpensAt = Date.now() - 1;
  await match.defend(noOpSocket, { isOwner: false, uid: botId }, 'left');
  await match.resolveThrowAtDeadline('p1');
  assert.equal(match.state.ballHolderId, botId, 'البوت صار حامل الكرة');

  assert.equal(
    match.state.pending?.kind,
    'botTurn',
    'دور البوت ⇒ موعد معلّق من نوع botTurn',
  );
  assert.equal(match.state.pending.playerId, botId, 'الموعد يسمّي البوت');
  assert.ok(storage.alarmTime, 'منبّه مسلَّح لدور البوت');

  const revived = makeObject();
  await revived.ensureState();
  assert.equal(revived.state.pending?.kind, 'botTurn', 'نوع موعد البوت ينجو');
  assert.equal(revived.state.pending.playerId, botId, 'البوت ينجو');

  // ولو حلّ الموعد أثناء الخمول، الاستيقاظ يُعيد جدولة دور البوت.
  revived.state.pending.at = Date.now() - 1;
  await revived.alarm();
  assert.ok(
    revived.botPrepareTimer || revived.botThrowTimer,
    'دور بوت منقضٍ ⇒ يُعاد جدولته عند الاستيقاظ',
  );
  console.log('ok: دور البوت ينجو من إخراج الكائن ويُستأنف عند الاستيقاظ');
}

// ── ٦) الإيقاف يُلغي الموعد والمنبّه ────────────────────────────────────────
{
  const { storage, makeObject, ownerSocket } = makeEnv();
  const match = makeObject();
  await match.ensureState();
  await match.start(noOpSocket, owner, {
    roomId: 'r6',
    playerOne: { id: 'p1', name: 'الأول' },
    playerTwo: { id: 'p2', name: 'الثاني' },
  });
  assert.ok(match.state.pending, 'موعد معلّق قبل الإيقاف');

  await match.stop(noOpSocket, owner);

  assert.equal(match.state.pending, null, 'الإيقاف يُلغي الموعد المعلّق');
  assert.equal(storage.alarmTime, null, 'الإيقاف يحذف المنبّه');
  console.log('ok: الإيقاف يُلغي الموعد المعلّق والمنبّه معًا');
}

// إلغاء المؤقّتات الحقيقية حتى لا تنتظر Node انتهاءها.
for (const match of liveMatches) {
  try {
    match.cancelShotClock?.();
    match.cancelGoalTimer?.();
    match.cancelBotTimers?.();
    match.cancelMatchTimer?.();
  } catch (_) {}
}

console.log('\ngoalball deadline eviction checks passed');
