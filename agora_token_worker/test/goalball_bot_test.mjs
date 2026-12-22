import assert from 'node:assert/strict';

import { GoalballMatchObject } from '../src/goalball_match.js';
import { chooseRandomBot } from '../src/game_bots.js';

class MemoryStorage {
  value = null;
  alarmTime = null;

  async get() {
    return this.value;
  }

  async put(_, value) {
    this.value = structuredClone(value);
  }

  async setAlarm(time) {
    this.alarmTime = time;
  }

  async deleteAlarm() {
    this.alarmTime = null;
  }
}

const storage = new MemoryStorage();
const context = {
  storage,
  getWebSockets: () => [],
  acceptWebSocket: () => {},
};
const owner = { isOwner: true, uid: 'human-owner' };
const nonOwner = { isOwner: false, uid: 'human-member' };
const noOpSocket = { send: () => {} };

const arBot = chooseRandomBot('ar', [], 'normal');
const frBot = chooseRandomBot('fr');
const hardBot = chooseRandomBot('ar', [], 'hard');
assert.equal(arBot.locale, 'ar');
assert.equal(frBot.locale, 'fr');
assert.match(arBot.displayName, /@bot$/);
assert.match(frBot.displayName, /@bot$/);
assert.equal(arBot.difficulty, 'standard');
assert.equal(hardBot.difficulty, 'champion');

const match = new GoalballMatchObject(context, {});
await match.ensureState();
await match.addBot(noOpSocket, owner, { roomId: 'goalball-bot-test', languageCode: 'ar' });
assert.equal(match.state.botParticipant.locale, 'ar');
assert.equal(match.state.status, 'waitingForPlayers');

await match.start(noOpSocket, owner, {
  roomId: 'goalball-bot-test',
  playerOne: { id: 'human-owner', name: 'Human owner' },
});
assert.equal(match.state.status, 'running');
assert.equal(match.state.playerOne.id, 'human-owner');
assert.equal(match.state.playerTwo.id, match.state.botParticipant.id);

const botId = match.state.botParticipant.id;
await match.throwFor('human-owner', 'center');
match.state.defenseOpensAt = Date.now() - 1;
await match.defend(noOpSocket, { isOwner: false, uid: botId }, 'left');
assert.equal(match.state.pendingDefenderId, botId);
assert.equal(match.state.ballHolderId, 'human-owner');
assert.equal(match.state.direction, 'center');
await match.resolveThrowAtDeadline('human-owner');
assert.equal(match.state.ballHolderId, botId);
assert.equal(match.state.direction, null);
assert.equal(match.state.pendingDefenderId, '');
assert.ok(
  match.state.inputReadyAt <= Date.now(),
  'يُسمح بالتحضير فور بدء صوت الصد',
);
assert.ok(
  match.state.throwReadyAt > Date.now(),
  'لا تبدأ الرمية التالية قبل انتهاء صوت الصد',
);
await match.throwFor(botId, 'center');
assert.equal(match.state.direction, null, 'تظل الرمية محجوبة أثناء صوت الصد');

await match.kickBot(noOpSocket, nonOwner);
assert.ok(match.state.botParticipant, 'Non-owner must not remove the bot');
await match.kickBot(noOpSocket, owner);
assert.equal(match.state.botParticipant, null);
assert.equal(match.state.status, 'stopped');

await match.addBot(noOpSocket, owner, {
  roomId: 'goalball-bot-test',
  languageCode: 'ar',
});
const bannedBotId = match.state.botParticipant.id;
await match.banBot(noOpSocket, owner);
assert.ok(match.state.bannedBotIds.includes(bannedBotId));
assert.equal(match.state.bannedBots[0].id, bannedBotId);
await match.unbanBot(noOpSocket, owner, bannedBotId);
assert.ok(!match.state.bannedBotIds.includes(bannedBotId));
assert.equal(match.state.bannedBots.length, 0);

await match.addBot(noOpSocket, owner, {
  roomId: 'goalball-bot-test',
  languageCode: 'ar',
});
await match.start(noOpSocket, owner, {
  roomId: 'goalball-bot-test',
  playerOne: { id: 'human-owner', name: 'Human owner' },
});
await match.handoffHumanToBot('human-owner');
assert.equal(match.state.playerOne.id, 'human-owner');
assert.equal(match.state.playerTwo.id, match.state.botParticipant.id);
assert.equal(match.state.ballHolderId, 'human-owner');

match.state.direction = 'center';
match.state.attackerId = 'human-owner';
match.state.defenderId = match.state.botParticipant.id;
match.state.pendingDefenderId = match.state.botParticipant.id;
match.state.throwDeadline = Date.now() - 1;
await match.resumeMatchAfterConnection();
assert.equal(match.state.ballHolderId, match.state.botParticipant.id);
assert.equal(match.state.direction, null);
assert.equal(match.state.playerOne.id, 'human-owner');
assert.equal(match.state.playerTwo.id, match.state.botParticipant.id);
match.cancelBotTimers();

// عند عودة أحمد خارج مباراة جارية يصبح آخر الواصلين في ترتيب الردهة،
// فيبدأ كريم المباراة التالية لاعباً أول مع بقاء أحمد مالكاً.
storage.value = null;
const seatMatch = new GoalballMatchObject(context, {});
await seatMatch.ensureState();
await seatMatch.recordLobbyConnection('ahmed');
await seatMatch.recordLobbyConnection('karim');
await seatMatch.recordLobbyConnection('ahmed');
await seatMatch.start(noOpSocket, owner, {
  roomId: 'goalball-seat-test',
  playerOne: { id: 'ahmed', name: 'Ahmed' },
  playerTwo: { id: 'karim', name: 'Karim' },
});
assert.equal(seatMatch.state.playerOne.id, 'karim');
assert.equal(seatMatch.state.playerTwo.id, 'ahmed');

// لا يغيّر اتصال كريم اللاحق مقاعد المباراة الجارية، لكنه يجهز ترتيب
// المباراة التالية فقط.
await seatMatch.recordLobbyConnection('karim');
assert.equal(seatMatch.state.playerOne.id, 'karim');
assert.equal(seatMatch.state.playerTwo.id, 'ahmed');
await seatMatch.stop(noOpSocket, owner);
await seatMatch.start(noOpSocket, owner, {
  roomId: 'goalball-seat-test',
  playerOne: { id: 'ahmed', name: 'Ahmed' },
  playerTwo: { id: 'karim', name: 'Karim' },
});
assert.equal(seatMatch.state.playerOne.id, 'ahmed');
assert.equal(seatMatch.state.playerTwo.id, 'karim');
seatMatch.cancelBotTimers();

// الأهداف الحرة لا تنتهي عند خمسة أهداف؛ تنتهي بالوقت، ثم يفوز المتقدم.
storage.value = null;
const freeGoalsMatch = new GoalballMatchObject(context, {});
await freeGoalsMatch.ensureState();
await freeGoalsMatch.start(noOpSocket, owner, {
  roomId: 'goalball-free-goals-test',
  gameMode: 'freeGoals',
  durationMinutes: 3,
  playerOne: { id: 'human-owner', name: 'Human owner' },
  playerTwo: { id: 'human-member', name: 'Human member' },
});
assert.equal(freeGoalsMatch.state.gameMode, 'freeGoals');
assert.equal(freeGoalsMatch.state.durationMinutes, 3);
assert.ok(freeGoalsMatch.state.endsAt > Date.now());
// المنبّه الواحد يُسلَّح على **أقرب** موعد: نهاية المباراة الموقوتة أو موعدٌ
// معلّق (ساعة الرمية · دور البوت · حسم الرمية · مهلة ما بعد الانقطاع).
//
// كان هذا السطر يشترط `alarmTime === endsAt`، وكان ذلك صحيحًا حين كان المنبّه
// يُسلَّح لنهاية المباراة **وحدها** — وهو بالضبط العطل: في الوضع العادي (الافتراضي)
// لا نهاية موقوتة أصلًا، فيبقى الكائن بلا أي منبّه وتموت مؤقّتاته عند الإخراج.
// فصار الشرط هو العقد الحقيقي: منبّه مسلَّح، ولا يتأخّر عن نهاية المباراة.
assert.ok(storage.alarmTime > 0, 'يجب تسليح منبّه بعد بدء مباراة موقوتة');
assert.ok(
  storage.alarmTime <= freeGoalsMatch.state.endsAt,
  'المنبّه لا يجوز أن يتأخّر عن نهاية المباراة',
);
// وبإلغاء الموعد المعلّق يعود المنبّه إلى نهاية المباراة وحدها.
freeGoalsMatch.clearPending();
assert.equal(
  storage.alarmTime,
  freeGoalsMatch.state.endsAt,
  'بلا موعد معلّق يُسلَّح المنبّه على نهاية المباراة',
);
freeGoalsMatch.cancelMatchTimer();
freeGoalsMatch.state.playerOneScore = 12;
freeGoalsMatch.state.playerTwoScore = 1;
freeGoalsMatch.state.endsAt = Date.now() - 1;
await freeGoalsMatch.finishTimedMatch();
assert.equal(freeGoalsMatch.state.status, 'finished');
assert.equal(freeGoalsMatch.state.winnerId, 'human-owner');
assert.equal(freeGoalsMatch.state.isDraw, false);
assert.equal(freeGoalsMatch.state.endedByTime, true);

// النتيجة المتساوية عند الصفر تعطي تعادلاً ولا تعيّن فائزاً.
storage.value = null;
const drawMatch = new GoalballMatchObject(context, {});
await drawMatch.ensureState();
await drawMatch.start(noOpSocket, owner, {
  roomId: 'goalball-free-draw-test',
  gameMode: 'freeGoals',
  durationMinutes: 5,
  playerOne: { id: 'human-owner', name: 'Human owner' },
  playerTwo: { id: 'human-member', name: 'Human member' },
});
drawMatch.cancelMatchTimer();
drawMatch.state.playerOneScore = 4;
drawMatch.state.playerTwoScore = 4;
drawMatch.state.endsAt = Date.now() - 1;
await drawMatch.finishTimedMatch();
assert.equal(drawMatch.state.status, 'finished');
assert.equal(drawMatch.state.winnerId, null);
assert.equal(drawMatch.state.isDraw, true);
assert.equal(drawMatch.state.endedByTime, true);

// منبه Alarm يوقظ الخادم وينهي المباراة فور انتهاء الوقت تلقائياً
storage.value = null;
const alarmMatch = new GoalballMatchObject(context, {});
await alarmMatch.ensureState();
await alarmMatch.start(noOpSocket, owner, {
  roomId: 'goalball-alarm-test',
  gameMode: 'freeGoals',
  durationMinutes: 3,
  playerOne: { id: 'human-owner', name: 'Human owner' },
  playerTwo: { id: 'human-member', name: 'Human member' },
});
alarmMatch.state.playerOneScore = 3;
alarmMatch.state.playerTwoScore = 1;
alarmMatch.state.endsAt = Date.now() - 1;
await alarmMatch.alarm();
assert.equal(alarmMatch.state.status, 'finished');
assert.equal(alarmMatch.state.winnerId, 'human-owner');

// استدعاء checkTimedFinish من العميل ينهي المباراة فوراً إذا انتهى الوقت
storage.value = null;
const clientCheckMatch = new GoalballMatchObject(context, {});
await clientCheckMatch.ensureState();
await clientCheckMatch.start(noOpSocket, owner, {
  roomId: 'goalball-client-check-test',
  gameMode: 'freeGoals',
  durationMinutes: 3,
  playerOne: { id: 'human-owner', name: 'Human owner' },
  playerTwo: { id: 'human-member', name: 'Human member' },
});
clientCheckMatch.state.playerOneScore = 2;
clientCheckMatch.state.playerTwoScore = 7;
clientCheckMatch.state.endsAt = Date.now() - 1;
await clientCheckMatch.handleMessage(noOpSocket, JSON.stringify({ type: 'checkTimedFinish' }));
assert.equal(clientCheckMatch.state.status, 'finished');
assert.equal(clientCheckMatch.state.winnerId, 'human-member');

// رفض مدة أهداف حرة تتجاوز 30 دقيقة
let sentError = null;
const errorSocket = { send(data) { sentError = JSON.parse(data); }, readyState: 1 };
const invalidDurationMatch = new GoalballMatchObject(context, {});
await invalidDurationMatch.ensureState();
await invalidDurationMatch.start(errorSocket, owner, {
  roomId: 'goalball-invalid-duration',
  gameMode: 'freeGoals',
  durationMinutes: 35,
  playerOne: { id: 'human-owner', name: 'Human owner' },
  playerTwo: { id: 'human-member', name: 'Human member' },
});
assert.equal(sentError?.type, 'error');
assert.equal(sentError?.code, 'invalid_free_goal_duration');

console.log('Goalball bot worker tests passed.');

const replacementSockets = [];
const replacementContext = {
  storage: new MemoryStorage(),
  getWebSockets: () => replacementSockets,
};
const replacementOwnerSocket = {
  readyState: WebSocket.OPEN,
  deserializeAttachment: () => ({ uid: 'human-owner', isOwner: true }),
  send: () => {},
};
const replacementIncomingSocket = {
  readyState: WebSocket.OPEN,
  deserializeAttachment: () => ({ uid: 'human-incoming', isOwner: false }),
  send: () => {},
};
replacementSockets.push(replacementOwnerSocket, replacementIncomingSocket);
const replacementMatch = new GoalballMatchObject(replacementContext, {});
await replacementMatch.ensureState();
replacementMatch.readRoomMember = async () => ({
  configured: true,
  ok: true,
  data: { fields: { displayName: { stringValue: 'Trusted Incoming' } } },
});
await replacementMatch.start(replacementOwnerSocket, owner, {
  roomId: 'goalball-replacement-test',
  playerOne: { id: 'human-owner', name: 'Human owner' },
  playerTwo: { id: 'human-two', name: 'Human two' },
});
await replacementMatch.replacePlayer(
  replacementOwnerSocket,
  {
    isOwner: true,
    uid: 'human-owner',
    roomMembers: [{ uid: 'human-incoming', isBot: false, isListener: false }],
  },
  {
    outgoingPlayerId: 'human-two',
    incomingPlayerId: 'human-incoming',
    incomingPlayerName: 'Untrusted client name',
  },
);
assert.equal(replacementMatch.state.playerTwo.id, 'human-incoming');
assert.equal(replacementMatch.state.playerTwo.name, 'Trusted Incoming');

console.log('goalball replacement checks passed');

// Test 2 humans starting with bot present
const twoHumansContext = {
  storage: new MemoryStorage(),
  getWebSockets: () => [],
};
const twoHumansMatch = new GoalballMatchObject(twoHumansContext, {});
await twoHumansMatch.ensureState();
await twoHumansMatch.addBot(noOpSocket, owner, { roomId: 'two-humans-test', languageCode: 'ar' });
assert.ok(twoHumansMatch.state.botParticipant);

await twoHumansMatch.start(noOpSocket, owner, {
  roomId: 'two-humans-test',
  playerOne: { id: 'human-one', name: 'المالك' },
  playerTwo: { id: 'human-two', name: 'الصديق' },
});
assert.equal(twoHumansMatch.state.status, 'running');
assert.equal(twoHumansMatch.state.playerOne.id, 'human-one');
assert.equal(twoHumansMatch.state.playerTwo.id, 'human-two');
assert.ok(twoHumansMatch.state.botParticipant, 'Bot must not be kicked when 2 humans start');
console.log('goalball two humans with bot present test passed');
process.exit(0);

