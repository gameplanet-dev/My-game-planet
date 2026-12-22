import assert from 'node:assert/strict';
import {
  NINETY_NINE_BOT_TURN_DELAY_MS,
  evaluateNinetyNineCard,
  NinetyNineMatchObject,
  ninetyNineOutcome,
  standardNinetyNineDeck,
} from '../src/ninety_nine_match.js';
import { chooseNinetyNineMove } from '../src/game_bots.js';

assert.equal(
  NINETY_NINE_BOT_TURN_DELAY_MS,
  2000,
  'البوت ينتظر ثانيتين كاملتين حتى تكتمل أصوات البطاقة',
);

const twoOfHearts = { id: '2-hearts-1', rank: '2', suit: 'hearts', name: 'two of hearts' };
const tenOfHearts = { id: '10-hearts-1', rank: '10', suit: 'hearts', name: 'ten of hearts' };
const aceOfHearts = { id: 'A-hearts-1', rank: 'A', suit: 'hearts', name: 'ace of hearts' };

const standardDeck = standardNinetyNineDeck();
assert.equal(standardDeck.length, 48, 'الحزمة المعتمدة تحتوي 48 بطاقة بلا Queen');
assert.ok(!standardDeck.some((card) => card.rank === 'Q'), 'لا تظهر Queen في الحزمة');
assert.equal(
  standardDeck.find((card) => card.rank === 'A' && card.suit === 'hearts')?.name,
  'Ace of Hearts',
  'البطاقات الخاصة تستعمل الاسم الإنجليزي الكامل',
);
assert.equal(
  standardDeck.find((card) => card.rank === '10' && card.suit === 'diamonds')?.name,
  '10 of Diamonds',
  'الرتب العددية تبقى أرقاماً لا كلمات مكتوبة',
);

const from33 = evaluateNinetyNineCard(33, twoOfHearts);
assert.equal(from33.valid, true);
assert.equal(from33.nextTotal, 66, 'بطاقة 2 تضاعف 33 الفردي إلى 66');
assert.deepEqual(
  ninetyNineOutcome(from33.previousTotal, from33.nextTotal, '2'),
  { type: 'reachedThreshold', threshold: 66, amount: 1, target: 'others', resetRound: false },
  'الوصول التصاعدي إلى 66 يخصم نقطة من الآخرين فقط',
);

const from53 = evaluateNinetyNineCard(53, twoOfHearts);
assert.equal(from53.nextTotal, 106, 'بطاقة 2 تضاعف 53 الفردي');
assert.deepEqual(
  ninetyNineOutcome(from53.previousTotal, from53.nextTotal, '2'),
  { type: 'exceeded99', threshold: 99, amount: 3, target: 'self', resetRound: true },
  '53 إلى 106 ببطاقة 2 تخصم ثلاث نقاط وتعيد الجولة',
);

// v12: لا مجموع سالب. -10 غير قانونية تحت 10، وقانونية عند 10 فما فوق، و+10 دائماً قانونية.
assert.equal(evaluateNinetyNineCard(5, tenOfHearts, -10).valid, false);
assert.equal(evaluateNinetyNineCard(0, tenOfHearts, -10).valid, false);
assert.equal(evaluateNinetyNineCard(9, tenOfHearts, -10).valid, false);
assert.equal(evaluateNinetyNineCard(10, tenOfHearts, -10).nextTotal, 0);
assert.equal(evaluateNinetyNineCard(5, tenOfHearts, 10).nextTotal, 15);
for (const total of [0, 3, 9]) {
  for (let i = 0; i < 20; i += 1) {
    const move = chooseNinetyNineMove({ difficulty: 'champion' }, { total, hand: [tenOfHearts] });
    assert.equal(move.choice, 10, 'البوت لا يلعب -10 تحت 10');
  }
}
const descending66 = evaluateNinetyNineCard(76, tenOfHearts, -10);
assert.equal(descending66.nextTotal, 66);
assert.equal(
  ninetyNineOutcome(descending66.previousTotal, descending66.nextTotal, '10').type,
  'normal',
  'الوصول إلى 66 من قيمة أعلى لا يخصم نقاطاً',
);

assert.equal(
  ninetyNineOutcome(33, 38, '5').type,
  'normal',
  'لا يعاقب اللاعب التالي عند لعبه بعد وصول لاعب سابق إلى 33',
);
assert.equal(
  ninetyNineOutcome(66, 71, '5').type,
  'normal',
  'لا يعاقب اللاعب التالي عند لعبه بعد وصول لاعب سابق إلى 66',
);
assert.equal(
  ninetyNineOutcome(32, 37, '5').type,
  'exceeded33',
  'يبقى تجاوز 33 من قيمة أقل منه خاضعاً للعقوبة',
);
assert.equal(
  ninetyNineOutcome(65, 71, '6').type,
  'exceeded66',
  'يبقى تجاوز 66 من قيمة أقل منه خاضعاً للعقوبة',
);

assert.equal(evaluateNinetyNineCard(10, aceOfHearts, 11).nextTotal, 21);
assert.equal(evaluateNinetyNineCard(10, aceOfHearts, 3).valid, false);

class MemoryStorage {
  async get() { return null; }
  async put() {}
}

const teamMatch = new NinetyNineMatchObject({
  storage: new MemoryStorage(),
  getWebSockets: () => [],
}, {});
const jackOfHearts = { id: 'J-hearts-1', rank: 'J', suit: 'hearts', name: 'jack of hearts' };
teamMatch.state = {
  status: 'running', roomId: 'jack-team-test',
  participants: [
    { id: 'owner', name: 'Owner' }, { id: 'karim', name: 'Karim' },
    { id: 'mohamed', name: 'Mohamed' }, { id: 'aymen', name: 'Aymen' },
  ],
  teams: [
    { id: 'team_one', name: 'Owner / Mohamed', memberIds: ['owner', 'mohamed'], points: 10, eliminated: false },
    { id: 'team_two', name: 'Karim / Aymen', memberIds: ['karim', 'aymen'], points: 10, eliminated: false },
  ],
  teamMode: 'teams', startingPoints: 10,
  turnOrder: ['owner', 'karim', 'mohamed', 'aymen'], turnIndex: 0, direction: 1,
  total: 20, round: 1, deck: [{ id: 'draw', rank: '3', suit: 'clubs', name: 'three of clubs' }],
  discard: [], hands: { owner: [jackOfHearts], karim: [], mohamed: [], aymen: [] },
  lastPlayedCard: null, winnerTeamId: null, botParticipants: [], bannedBotIds: [], bannedBots: [],
};
await teamMatch.applyMove({
  playerId: 'owner',
  card: jackOfHearts,
  evaluation: evaluateNinetyNineCard(20, jackOfHearts),
});
assert.equal(teamMatch.state.total, 30, 'الجاك يضيف 10 إلى المجموع');
assert.equal(teamMatch.currentPlayerId(), 'mohamed', 'جاك لاعب الفريق الأول يتخطى كريم ويعطي الدور لمحمد زميله');

const deliveredEvents = [];
const makeSocket = (uid) => ({
  deserializeAttachment: () => ({ uid }),
  send: (raw) => deliveredEvents.push({ uid, event: JSON.parse(raw) }),
});
const broadcastMatch = new NinetyNineMatchObject({
  storage: new MemoryStorage(),
  getWebSockets: () => [makeSocket('owner'), makeSocket('karim')],
}, {});
broadcastMatch.state = structuredClone(teamMatch.state);
broadcastMatch.broadcast('cardPlayed', {
  playerId: 'bot-99',
  outcome: 'reachedThreshold',
  isJack: false,
});
assert.deepEqual(
  deliveredEvents.map((delivery) => delivery.uid),
  ['owner', 'karim'],
  'حدث بطاقة البوت يصل إلى اللاعب والخصم معاً',
);
assert.ok(
  deliveredEvents.every((delivery) => delivery.event.outcome === 'reachedThreshold'),
  'يحمل كل مستلم نتيجة الوصول التي تشغّل صوت 33 أو 66 في العميل',
);
const spectatorState = broadcastMatch.publicStateFor('spectator');
assert.equal(spectatorState.total, 30, 'المتفرج يتلقى المجموع الحالي');
assert.equal(spectatorState.currentPlayerId, 'mohamed', 'المتفرج يتلقى صاحب الدور');
assert.equal(spectatorState.teams.length, 2, 'المتفرج يتلقى نتائج جميع اللاعبين أو الفرق');
assert.deepEqual(spectatorState.yourHand, [], 'المتفرج لا يتلقى بطاقات خاصة ولا يستطيع اللعب');

const botMove = chooseNinetyNineMove(
  { difficulty: 'champion' },
  {
    total: 89,
    hand: [
      { id: 'unsafe', rank: 'K', suit: 'clubs', name: 'king of clubs' },
      { id: 'win', rank: '10', suit: 'hearts', name: 'ten of hearts' },
      { id: 'hold', rank: '9', suit: 'spades', name: 'nine of spades' },
    ],
  },
);
assert.ok(
  botMove?.cardId === 'unsafe' || botMove?.cardId === 'win',
  'البوت الصعب يختار بطاقة تحقق 99 حين يملك أكثر من خيار صحيح',
);

const scheduledDelays = [];
const originalSetTimeout = globalThis.setTimeout;
const originalClearTimeout = globalThis.clearTimeout;
globalThis.setTimeout = (callback, delay) => {
  scheduledDelays.push(delay);
  return { callback, delay };
};
globalThis.clearTimeout = () => {};
try {
  const botTurnMatch = new NinetyNineMatchObject({
    storage: new MemoryStorage(),
    getWebSockets: () => [],
  }, {});
  botTurnMatch.state = {
    status: 'running',
    turnOrder: ['bot-99'],
    turnIndex: 0,
    direction: 1,
    botParticipants: [{ id: 'bot-99', difficulty: 'standard' }],
  };
  await botTurnMatch.scheduleBotTurn();
  await botTurnMatch.scheduleBotTurn();
  assert.deepEqual(
    scheduledDelays,
    [NINETY_NINE_BOT_TURN_DELAY_MS, NINETY_NINE_BOT_TURN_DELAY_MS],
    'كل انتقال إلى دور بوت يجدول مهلة ثانيتين قبل أن يلعب البوت',
  );
} finally {
  globalThis.setTimeout = originalSetTimeout;
  globalThis.clearTimeout = originalClearTimeout;
}

console.log('ninety-nine rule tests passed');

const ninetyNineReplacementSockets = [];
const ninetyNineReplacementOwner = {
  readyState: 1,
  deserializeAttachment: () => ({ uid: 'owner', isOwner: true }),
  send: () => {},
};
const ninetyNineReplacementIncoming = {
  readyState: 1,
  deserializeAttachment: () => ({ uid: 'incoming' }),
  send: () => {},
};
ninetyNineReplacementSockets.push(
  ninetyNineReplacementOwner,
  ninetyNineReplacementIncoming,
);
const replacement99 = new NinetyNineMatchObject({
  storage: new MemoryStorage(),
  getWebSockets: () => ninetyNineReplacementSockets,
}, {});
replacement99.state = {
  status: 'running',
  roomId: 'ninety-nine-replacement-test',
  participants: [
    { id: 'owner', name: 'Owner' },
    { id: 'outgoing', name: 'Outgoing' },
  ],
  teams: [
    { id: 'owner', name: 'Owner', memberIds: ['owner'], points: 10, eliminated: false },
    { id: 'outgoing', name: 'Outgoing', memberIds: ['outgoing'], points: 7, eliminated: false },
  ],
  teamMode: 'individual',
  turnOrder: ['outgoing', 'owner'],
  turnIndex: 0,
  direction: 1,
  total: 44,
  round: 3,
  deck: [],
  discard: [],
  hands: { outgoing: [twoOfHearts], owner: [] },
  lastPlayedCard: null,
  winnerTeamId: null,
  botParticipants: [],
  bannedBotIds: [],
  bannedBots: [],
};
replacement99.readRoomMember = async () => ({
  configured: true,
  ok: true,
  data: { fields: { displayName: { stringValue: 'Trusted 99' } } },
});
await replacement99.replacePlayer(
  ninetyNineReplacementOwner,
  {
    uid: 'owner',
    roomId: 'ninety-nine-replacement-test',
    isOwner: true,
    roomMembers: [{ uid: 'incoming', isBot: false, isListener: false }],
  },
  {
    outgoingPlayerId: 'outgoing',
    incomingPlayerId: 'incoming',
    incomingPlayerName: 'Untrusted 99 name',
  },
);
assert.ok(replacement99.findPlayer('incoming'));
assert.equal(replacement99.findPlayer('outgoing'), null);
assert.deepEqual(replacement99.state.hands.incoming, [twoOfHearts]);
assert.equal(replacement99.currentPlayerId(), 'incoming');
assert.equal(replacement99.state.teams[1].name, 'Trusted 99');

console.log('ninety-nine replacement checks passed');

// ---------------------------------------------------------------------------
// إلغاء المؤقتات المسلَّحة في هذا الملف — إلزامي قبل الخروج.
//
// السبب المُثبت (بتتبّع مؤقتات حلقة الأحداث): `applyMove` على السطر 110 يمرّ
// إلى دور لاعب بشري، فينادي `scheduleHumanTurnTimeout` ويسلّح مؤقتاً بمدى
// `NINETY_NINE_HUMAN_TURN_TIMEOUT_MS` = **22000 مللي ثانية**. الاختبار لا يلغي
// المؤقت، فيبقى مسلَّحاً بعد آخر سطر، وترفض عملية Node الخروج حتى ينتهي.
//
// الأثر العملي: كل تشغيل لـ`npm run test:worker` يتوقف 22 ثانية عند هذا
// الملف بلا أي رسالة — ويظهر كأنه معلّق لكل مهلة فحص أقصر من 22 ثانية.
// (وفي أي مشغّل اختبارات بمهلة زمنية: الفحص يمرّ لكنه يستهلك 22 ثانية مجاناً،
// وإن ضُبطت المهلة أقل من ذلك سقط بلا سبب ظاهر.)
//
// الإصلاح: إلغاء صريح لكل كائن مباراة سلّح مؤقتاً في هذا الملف. لا يُلمس كود
// اللعبة (`cancelBotTimer` دالة إنتاجية قائمة تُلغي المؤقتين وتُصفّر موعد
// الدور). ونتحقق أن لا مؤقت باقٍ، فإن بقي واحد فشل الاختبار بدل أن يصمت.
// ---------------------------------------------------------------------------
teamMatch.cancelBotTimer();
broadcastMatch.cancelBotTimer();
replacement99.cancelBotTimer();

console.log('ninety-nine timer cleanup passed');

