// عقد «وضع الفرق (٢ ضد ٢)» في كرة الهدف.
//
// **لماذا هذا الملف؟** لأن هذه الميزة — مثل «اللعب في اتجاه واحد» — كانت
// **بلا أي حارس**، وهما بالضبط الميزتان الوحيدتان اللتان تعطّلتا. لا اختبار في
// المشروع كله كان يذكر `isTeamMode` ولا `teamA` ولا `teamDuelSwitched`.
//
// **والعقد الذي يُثبَّت هنا، من الكود نفسه:**
//  ١. أربعة لاعبين + `teamMateId` ⇒ `isTeamMode`، و`teamA = [المالك، رفيقه]`
//     و`teamB` = الآخران، والزوج النشط أولهما (`activePairIndex = 0`).
//  ٢. **كل دورتين يُبدَّل الزوج** (`teamTurnCount % 2 === 0`)، فيتبدّل
//     `activePairIndex` بين ‎0‎ و‎1‎ ويصير اللاعبان من نفس الموضع في الفريقين.
//  ٣. **الكرة تبقى مع الفريق الذي صدّ** — وهو ما يجعل التبديل عادلاً.
//  ٤. التبديل **يصل إلى الواجهة عبر اللقطة** التي تحملها رسالة `blocked`
//     التالية، لا عبر حدث `teamDuelSwitched` (وهو اليوم **بلا مستمع** في
//     `lib/` — يُبثّ ولا يقرؤه أحد). هذا الفحص يثبّت المسار الذي يعمل فعلاً.
//  ٥. **بلا `teamMateId` أو بعدد لاعبين غير ٤ ⇒ لا وضع فرق**، والطلب يُهمَل
//     بصمت بلا عطل.
//
// **حدّ هذا الفحص، بصراحة:** لا يغطي الواجهة (الأسماء المعروضة ولا إعلان
// الصوت)، ولا `setTimeout`/`fetch`. يغطي منطق `start` وتبديل الأزواج وحدهما.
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
  sockets.push(ownerSocket);
  return { match, sent, ownerSocket };
}

const owner = { uid: 'p1', isOwner: true };
const fourPlayers = [{ id: 'p1' }, { id: 'p2' }, { id: 'p3' }, { id: 'p4' }];

async function startedTeamMatch(payload = {}) {
  const harness = makeMatch();
  await harness.match.ensureState();
  await harness.match.start(harness.ownerSocket, owner, {
    roomId: 'r1',
    playerOne: { id: 'p1', name: 'الأول' },
    playerTwo: { id: 'p3', name: 'الثالث' },
    gameMode: 'normal',
    ...payload,
  });
  return harness;
}

const ids = (team) => team.map((p) => p.id).join(',');

console.log('── بدء وضع الفرق: الزوج الأول ──');

// ١) أربعة لاعبين + رفيق ⇒ الفريقان والزوج الأول.
{
  const { match } = await startedTeamMatch({ teamMateId: 'p2', players: fourPlayers });
  assert.equal(match.state.isTeamMode, true, 'وضع الفرق يجب أن يُفعَّل');
  assert.equal(ids(match.state.teamA), 'p1,p2', 'الفريق الأول = المالك ورفيقه');
  assert.equal(ids(match.state.teamB), 'p3,p4', 'والثاني = الآخران');
  assert.equal(match.state.activePairIndex, 0, 'الزوج النشط يبدأ بالأول');
  assert.equal(match.state.teamTurnCount, 0, 'وعدّاد الأدوار يبدأ من صفر');
  assert.equal(match.state.playerOne.id, 'p1', 'اللاعب الأول = teamA[0]');
  assert.equal(match.state.playerTwo.id, 'p3', 'والثاني = teamB[0]');
  console.log('ok: teamA = [p1,p2] · teamB = [p3,p4] · الزوج النشط = p1 ضد p3');
}

console.log('── دورتان ⇒ تبديل الزوج ──');

// ٢) الدورة الأولى فردية ⇒ لا تبديل. والثانية زوجية ⇒ تبديل.
{
  const { match, sent } = await startedTeamMatch({ teamMateId: 'p2', players: fourPlayers });

  match.state.defenderId = 'p3';
  await match.resolveBlock('p3');
  assert.equal(match.state.teamTurnCount, 1, 'الدورة الأولى تُحسب');
  assert.equal(match.state.activePairIndex, 0, 'وفردية ⇒ لا تبديل');
  assert.equal(match.state.playerOne.id, 'p1', 'فالزوج كما هو');
  assert.equal(match.state.playerTwo.id, 'p3', 'فالزوج كما هو');
  assert.equal(
    sent.filter((m) => m.type === 'teamDuelSwitched').length,
    0,
    'ولا يُبثّ حدث تبديل',
  );
  console.log('ok: الدورة الأولى (فردية) لا تُبدّل الزوج');

  const before = sent.length;
  match.state.defenderId = 'p4';
  await match.resolveBlock('p4');
  assert.equal(match.state.teamTurnCount, 2, 'الدورة الثانية تُحسب');
  assert.equal(match.state.activePairIndex, 1, 'وزوجية ⇒ تبديل');
  assert.equal(match.state.playerOne.id, 'p2', 'واللاعب الأول = teamA[1]');
  assert.equal(match.state.playerTwo.id, 'p4', 'والثاني = teamB[1]');

  const emitted = sent.slice(before);
  const switched = emitted.filter((m) => m.type === 'teamDuelSwitched');
  assert.equal(switched.length, 1, 'وحدث التبديل يُبثّ مرة واحدة');
  assert.equal(switched[0].playerOneId, 'p2', 'بمعرّف اللاعب الأول الجديد');
  assert.equal(switched[0].playerTwoId, 'p4', 'ومعرّف الثاني الجديد');
  console.log('ok: الدورة الثانية (زوجية) تُبدّل الزوج إلى p2 ضد p4');

  // ٣) الكرة تبقى مع الفريق الذي صدّ، و٤) اللقطة تحمل الزوج الجديد.
  assert.equal(match.state.ballHolderId, 'p4', 'الكرة مع الفريق الذي صدّ');
  const blocked = emitted.filter((m) => m.type === 'blocked');
  assert.equal(blocked.length, 1, 'ورسالة الصدّ تُبثّ');
  assert.equal(blocked[0].match.playerOneId, 'p2', 'واللقطة تحمل اللاعب الأول الجديد');
  assert.equal(blocked[0].match.playerTwoId, 'p4', 'والثاني الجديد — وهذا مسار الواجهة');
  console.log('ok: الكرة مع الفريق الذي صدّ، واللقطة تحمل الزوج الجديد');
}

console.log('── ما ليس وضع فرق يبقى بلا وضع فرق ──');

// ٥) بلا رفيق، وبعدد لاعبين غير ٤: يُهمَل بصمت بلا عطل ولا تفعيل.
{
  const noMate = await startedTeamMatch({ players: fourPlayers });
  assert.equal(noMate.match.state.isTeamMode, false, 'بلا teamMateId ⇒ لا وضع فرق');
  assert.equal(noMate.match.state.status, 'running', 'والمباراة تبدأ عادية');

  const threePlayers = await startedTeamMatch({
    teamMateId: 'p2',
    players: [{ id: 'p1' }, { id: 'p2' }, { id: 'p3' }],
  });
  assert.equal(
    threePlayers.match.state.isTeamMode,
    false,
    'وثلاثة لاعبين مع teamMateId ⇒ يُهمَل الطلب ولا يُفعَّل الوضع',
  );
  console.log('ok: بلا رفيق أو بعدد غير ٤ ⇒ لا وضع فرق والمباراة تبدأ عادية');
}

console.log('');
console.log('كل فحوص وضع الفرق نجحت.');

// **`process.exit(0)` هنا ليست ترفاً — وهذا مقيس.**
//
// `start()` في وضع الفرق **تُسلّح مؤقّت مهلة الدور الحقيقي** (كما تفعل في الوضع
// القياسي)، فلا تنتهي حلقة أحداث Node وحدها. وقد توقّف هذا الملف فعلاً ١٢٠
// ثانية في أول تشغيل له داخل `tool/run_worker_tests_with_timeout.sh`، وقتله
// السكربت بمهلته. وهو **نفس المصيدة** الموثّقة في ترويسة ذلك السكربت.
//
// و`process.exit` بعد اكتمال كل الفحوص مقصود: كل `assert` أعلاه قد نُفِّذ فعلاً،
// فالخروج هنا لا يُخفي فشلاً — بل يُطلق مؤقّتاتٍ لا يعنينا انتهاؤها.
// (ونفس العُرف في `goalball_lifecycle_test.mjs` و`goalball_defense_test.mjs`.)
process.exit(0);
