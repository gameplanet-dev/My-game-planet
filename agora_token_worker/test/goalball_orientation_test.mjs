// عقد «اللعب في اتجاه واحد» في كرة الهدف — الجهة المشتركة على الخادم.
//
// **لماذا هذا الملف؟** لأن هذه الميزة **ماتت صامتة** بلا أي حارس:
//   - الخادم كان يقرأ `message.orientation` في متغيّر محلي ثم **لا يكتبه في
//     `this.state`** أبداً، فيبقى `expectedDefenseGesture()` على القاعدة القياسية.
//   - والعميل كان يفكّ `orientation` في متغيّر محلي ولا يمرّره إلى الباني
//     (`flutter analyze` كان يشير إلى ذلك بـ`unused_local_variable`).
//   - والعميل كان يثبّت القاعدة القياسية في ثلاثة مواضع.
//   وكل انقطاع كافٍ وحده. ولا اختبار واحد في المشروع كله كان يذكر `orientation`.
//
// **وخطرها الخاص:** إصلاح الخادم وحده **أضرّ** من تركه. `defend()` ترفض أي
// إيماءة لا تطابق المتوقّع وتردّ `missed_defense`؛ فلو صار الخادم يطلب جهة
// لا يعرفها العميل، لفشل **كل صدّ**. ولذلك يُثبَّت هنا الجانبان معاً: الجهة
// المخالفة تُرفض، والموافقة تُسجَّل.
//
// **العقد المقيس** (من سكربتات المشروع نفسها: `fix_defense.js` و`fix_prepare.js`
// و`fix_throw.js`): `sameRight` ⇒ الصدّ المتوقّع `left`، و`sameLeft` ⇒ `right`،
// و`standard` تُشتقّ من هوية المهاجم كما كانت.
//
// **حدّ هذا الفحص، بصراحة:** لا يغطي منطق الإيماءة على العميل (لا حارس له بعد)،
// ولا `setTimeout`/`fetch`. يغطي `start` و`expectedDefenseGesture` و`defend`.
import assert from 'node:assert/strict';

import { GoalballMatchObject } from '../src/goalball_match.js';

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

/// يبدأ مباراة بالاتجاه المطلوب (أو بلا حقل اتجاه أصلاً) ويرمي رمية وسطى.
async function started(orientation) {
  const harness = makeMatch();
  await harness.match.ensureState();
  const payload = {
    roomId: 'r1',
    playerOne: { id: 'p1', name: 'الأول' },
    playerTwo: { id: 'p2', name: 'الثاني' },
    gameMode: 'normal',
  };
  if (orientation !== undefined) payload.orientation = orientation;
  await harness.match.start(harness.ownerSocket, attacker, payload);
  await harness.match.throwBall(harness.ownerSocket, attacker, 'center');
  harness.match.cancelGoalTimer();
  // نافذة الصدّ مفتوحة يدوياً: هذا الفحص لعقد الجهة لا للنافذة الزمنية
  // (`goalball_defense_test.mjs` هو حارس النافذة).
  harness.match.state.defenseOpensAt = Date.now() - 100;
  harness.match.state.throwDeadline = Date.now() + 10_000;
  return harness;
}

console.log('── الاتجاه المخزَّن: الانقطاع الأول ──');

// ١) الاتجاه يجب أن يُخزَّن في الحالة وأن يصل في اللقطة العامة.
{
  const { match } = await started('sameRight');
  assert.equal(match.state.orientation, 'sameRight', 'الاتجاه يجب أن يُخزَّن في الحالة');
  assert.equal(match.publicState().orientation, 'sameRight', 'واللقطة العامة تحمله');
  console.log('ok: الاتجاه المخزَّن يصل إلى اللقطة العامة (sameRight)');
}

console.log('── sameRight: المتوقّع left ──');

// ٢) الإيماءة المطلوبة تُسجَّل، والمعاكسة تُرفض برسالة تحمل الجهة.
{
  const { match, sent, defenderSocket } = await started('sameRight');
  assert.equal(match.expectedDefenseGesture(), 'left', 'sameRight ⇒ left');
  await match.defend(defenderSocket, defender, 'right');
  const missed = sent.filter((m) => m.type === 'missed_defense');
  assert.equal(missed.length, 1, 'الإيماءة المعاكسة تُرفض بـmissed_defense');
  assert.equal(missed[0].expected, 'left', 'والرسالة تحمل الجهة المتوقّعة');
  await match.defend(defenderSocket, defender, 'left');
  assert.equal(match.state.pendingDefenderId, 'p2', 'والإيماءة المطلوبة تُسجَّل');
  console.log('ok: sameRight ⇒ المتوقّع left، والصدّ بها يُسجَّل والمعاكسة تُرفض');
}

console.log('── sameLeft: المتوقّع right ──');

// ٣) الجانب الآخر من العقد.
{
  const { match, defenderSocket } = await started('sameLeft');
  assert.equal(match.expectedDefenseGesture(), 'right', 'sameLeft ⇒ right');
  await match.defend(defenderSocket, defender, 'right');
  assert.equal(match.state.pendingDefenderId, 'p2', 'والصدّ بها يُسجَّل');
  console.log('ok: sameLeft ⇒ المتوقّع right، والصدّ بها يُسجَّل');
}

console.log('── النمط القياسي: لا يتغيّر شيء ──');

// ٤) الافتراضي يبقى كما كان: يُشتقّ من هوية المهاجم، والغائب آمن.
{
  const explicit = await started('standard');
  assert.equal(explicit.match.state.orientation, 'standard', 'standard صريحة');
  assert.equal(explicit.match.expectedDefenseGesture(), 'left', 'المهاجم الأول ⇒ left');

  const absent = await started(undefined);
  assert.equal(absent.match.state.orientation, 'standard', 'الحقل الغائب ⇒ standard');
  assert.equal(absent.match.expectedDefenseGesture(), 'left', 'وسلوكه كسلوك القياسي');

  const asSecond = await started('standard');
  asSecond.match.state.attackerId = 'p2';
  assert.equal(asSecond.match.expectedDefenseGesture(), 'right', 'المهاجم الثاني ⇒ right');
  console.log('ok: القياسي بلا تغيير — الأول left والثاني right والحقل الغائب آمن');
}

console.log('');
console.log('كل فحوص الاتجاه نجحت.');
