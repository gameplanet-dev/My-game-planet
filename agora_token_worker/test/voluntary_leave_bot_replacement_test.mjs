import assert from 'node:assert/strict';
import test from 'node:test';

import { pickReplacementBot } from '../src/game_bots.js';
import { GoalballMatchObject } from '../src/goalball_match.js';
import { NinetyNineMatchObject } from '../src/ninety_nine_match.js';
import { ClashOfGeniusesMatchObject } from '../src/imported_games/clash-of-geniuses/match.js';
import { RockPaperScissorsMatchObject } from '../src/imported_games/rock-paper-scissors/match.js';
import { DarkIslandMatchObject } from '../src/imported_games/dark-island/match.js';
import { RoomPresenceObject } from '../src/room_presence.js';

globalThis.WebSocket ||= { OPEN: 1 };

class MemoryStorage {
  constructor() {
    this.map = new Map();
    this.alarm = null;
  }
  async get(key) {
    return this.map.get(key) ?? null;
  }
  async put(key, val) {
    this.map.set(key, structuredClone(val));
  }
  async setAlarm(at) {
    this.alarm = at;
  }
  async deleteAlarm() {
    this.alarm = null;
  }
}

function createFakeCtx() {
  const storage = new MemoryStorage();
  const sockets = [];
  return {
    storage,
    sockets,
    getWebSockets: () => sockets,
    acceptWebSocket: () => {},
    blockConcurrencyWhile: async (fn) => fn(),
  };
}

function createSocket(uid, { isOwner = false, roomId = 'room-leave-1', languageCode = 'ar', roomMembers = [] } = {}) {
  const sent = [];
  const attachment = {
    uid,
    authenticatedUid: uid,
    isOwner,
    canManageGame: isOwner,
    roomId,
    languageCode,
    roomMembers,
  };
  const sock = {
    readyState: 1,
    sent,
    closed: null,
    deserializeAttachment: () => attachment,
    serializeAttachment: (data) => Object.assign(attachment, data),
    send: (msg) => sent.push(JSON.parse(msg)),
    close: (code, reason) => {
      sock.closed = { code, reason };
    },
    addEventListener: () => {},
  };
  return sock;
}

test('pickReplacementBot excludes banned & active IDs and supports fallback', () => {
  const banned = Array.from({ length: 10 }, (_, i) => `bot_ar_${i + 1}`);
  const picked = pickReplacementBot({
    languageCode: 'ar',
    bannedIds: banned,
    existingIds: ['u1', 'u2'],
    preferredDifficulty: 'normal',
  });
  assert.ok(picked, 'يجب أن يجد بوتاً احتياطياً عند استنفاد العادي العربي');
  assert.ok(!banned.includes(picked.id), 'البوت المحظور ممنوع تماماً');
});

test('RoomPresenceObject sends X-GamePlanet-Removal-Reason: voluntary_leave only on leave action', async () => {
  const calls = [];
  const binding = {
    idFromName: (id) => `id:${id}`,
    get: () => ({
      fetch: async (req) => {
        calls.push({
          url: req.url,
          internal: req.headers.get('X-GamePlanet-Internal'),
          uid: req.headers.get('X-GamePlanet-User-Id'),
          reason: req.headers.get('X-GamePlanet-Removal-Reason'),
        });
        return new Response('ok');
      },
    }),
  };
  const ctx = createFakeCtx();
  const presence = new RoomPresenceObject(ctx, { GOALBALL_MATCH: binding });

  await presence.notifyGameServerMemberRemoved(
    'room-1',
    { type: { stringValue: 'goalball' } },
    'u1',
    { reason: 'voluntary_leave' },
  );
  await presence.notifyGameServerMemberRemoved(
    'room-1',
    { type: { stringValue: 'goalball' } },
    'u2',
  );

  assert.equal(calls.length, 2);
  assert.equal(calls[0].reason, 'voluntary_leave');
  assert.equal(calls[1].reason, null);
});

test('Goalball: voluntary leave replaces leaving human with active bot when another human stays, stops when last human leaves', async () => {
  const ctx = createFakeCtx();
  const ownerSock = {
    sent: [],
    readyState: 1,
    deserializeAttachment: () => ({ uid: 'u1', isOwner: true, roomId: 'r-gb' }),
    send: function (m) { this.sent.push(JSON.parse(m)); },
    close: () => {},
  };
  const guestSock = {
    sent: [],
    readyState: 1,
    deserializeAttachment: () => ({ uid: 'u2', isOwner: false, roomId: 'r-gb' }),
    send: function (m) { this.sent.push(JSON.parse(m)); },
    close: () => {},
  };
  ctx.sockets.push(ownerSock, guestSock);

  const match = new GoalballMatchObject(ctx, {});
  await match.ensureState();
  await match.start(ownerSock, { uid: 'u1', isOwner: true, roomId: 'r-gb' }, {
    roomId: 'r-gb',
    playerOne: { id: 'u1', name: 'Owner' },
    playerTwo: { id: 'u2', name: 'Guest' },
  });
  assert.equal(match.state.status, 'running');
  assert.equal(match.state.ballHolderId, 'u1');

  // خروج u1 طوعياً أثناء امتلاكه الكرة: يُستبدل فوراً ببوت ويُجدول دور البوت
  await match.removePlayer(ownerSock, { uid: 'u1', isOwner: true }, {
    playerId: 'u1',
    voluntaryLeave: true,
  });

  assert.equal(match.state.status, 'running');
  assert.ok(match.isBot(match.state.playerOne.id), 'اللاعب الأول صار بوتاً');
  assert.equal(match.state.playerTwo.id, 'u2', 'اللاعب البشري المتبقي محفوظ');
  assert.equal(match.state.ballHolderId, match.state.playerOne.id, 'تنتقل الكرة إلى البوت البديل');
  const replacedEvt = guestSock.sent.find((m) => m.type === 'playerReplaced');
  assert.ok(replacedEvt?.isAutoBot === true);

  match.cancelGoalTimer({ skipRefresh: true });
  match.cancelBotTimers({ skipRefresh: true });
  match.cancelMatchTimer();
  match.cancelShotClock({ skipRefresh: true });

  // خروج آخر لاعب بشري (u2) طوعياً: يجب إيقاف المباراة لا تشغيل بوت ضد بوت
  await match.applyPlayerRemoval('u2', { voluntaryLeave: true });
  assert.equal(match.state.status, 'stopped');

  match.cancelGoalTimer({ skipRefresh: true });
  match.cancelBotTimers({ skipRefresh: true });
  match.cancelMatchTimer();
  match.cancelShotClock({ skipRefresh: true });
});

test('Ninety-Nine: voluntary leave replaces leaving human in-place keeping turn and cards, stops if last human leaves', async () => {
  const ctx = createFakeCtx();
  const s1 = {
    sent: [],
    readyState: 1,
    deserializeAttachment: () => ({ uid: 'u1', isOwner: true, roomId: 'r-99' }),
    send: function (m) { this.sent.push(JSON.parse(m)); },
    close: () => {},
  };
  const s2 = {
    sent: [],
    readyState: 1,
    deserializeAttachment: () => ({ uid: 'u2', isOwner: false, roomId: 'r-99' }),
    send: function (m) { this.sent.push(JSON.parse(m)); },
    close: () => {},
  };
  ctx.sockets.push(s1, s2);

  const match = new NinetyNineMatchObject(ctx, {});
  await match.ensureState();
  await match.start(s1, { uid: 'u1', isOwner: true, roomId: 'r-99' }, {
    roomId: 'r-99',
    startingPoints: 10,
    teamMode: 'individual',
    players: [
      { id: 'u1', name: 'One' },
      { id: 'u2', name: 'Two' },
    ],
  });
  match.cancelBotTimer();
  // نثبّت أن الدور على u1 وبيده بطاقات معلومة
  match.state.turnIndex = match.state.turnOrder.indexOf('u1');
  const originalCards = structuredClone(match.state.hands['u1']);

  const res = await match.fetch(
    new Request('https://game.internal/member-removed', {
      method: 'POST',
      headers: {
        'X-GamePlanet-Internal': 'room-presence',
        'X-GamePlanet-User-Id': 'u1',
        'X-GamePlanet-Removal-Reason': 'voluntary_leave',
      },
    }),
  );
  assert.equal(res.status, 200);
  assert.equal(match.state.status, 'running');
  const currentId = match.currentPlayerId();
  assert.ok(match.isBot(currentId), 'حلّ البوت مكان u1 في نفس خانة الدور');
  assert.deepEqual(match.state.hands[currentId], originalCards, 'ورث البوت بطاقات اللاعب');
  assert.equal(match.state.turnDeadlineKind, 'bot', 'تمت جدولة دور البوت فوراً');
  assert.ok(s2.sent.some((m) => m.type === 'playerReplaced' && m.isAutoBot === true));

  match.cancelBotTimer();

  // خروج آخر إنسان u2 يوقف المباراة ولا يستبدل ببوت
  await match.removePlayer(s2, { uid: 'u2', isOwner: false }, {
    playerId: 'u2',
    voluntaryLeave: true,
  });
  assert.equal(match.state.status, 'stopped');
  match.cancelBotTimer();
});

test('Clash of Geniuses: voluntary leave mid-match swaps human with bot in-place, last human still ends match', async () => {
  const ctx = createFakeCtx();
  const s1 = createSocket('u1', { isOwner: true, roomId: 'r-cog' });
  const s2 = createSocket('u2', { isOwner: false, roomId: 'r-cog' });
  const game = new ClashOfGeniusesMatchObject(ctx, {});
  game.isTest = true;
  game.getSockets = () => [s1, s2];
  await game.ensureState('r-cog');
  game.state.players = [
    { id: 'u1', name: 'One', isBot: false, score: 4 },
    { id: 'u2', name: 'Two', isBot: false, score: 4 },
  ];
  await game.handleStartGame(s1, 'u1', true, { questionCount: 5 });
  game.clearAllTimers();
  game.state.scores['u1'] = 3;
  game.state.players[0].score = 3;

  await game.webSocketMessage(
    s1,
    JSON.stringify({
      type: 'remove_player',
      payload: { playerId: 'u1', voluntaryLeave: true },
    }),
  );
  assert.equal(game.state.status, 'in_progress');
  assert.equal(game.state.players.length, 2);
  assert.equal(game.state.players[0].isBot, true);
  assert.equal(game.state.players[0].score, 3);
  assert.ok(s2.sent.some((m) => m.type === 'player_replaced' && m.isAutoBot === true));

  // خروج u2 (آخر إنسان أمام البوت): لا يولد بوتاً جديداً وتُحسم المباراة
  await game.webSocketMessage(
    s2,
    JSON.stringify({
      type: 'remove_player',
      payload: { playerId: 'u2', voluntaryLeave: true },
    }),
  );
  assert.notEqual(game.state.status, 'in_progress');
  game.clearAllTimers();
});

test('Rock Paper Scissors: voluntary leave mid-match swaps human with bot in-place and schedules bot choice', async () => {
  const ctx = createFakeCtx();
  const rps = new RockPaperScissorsMatchObject(ctx, {});
  const members = [
    { uid: 'u1', role: 'owner', name: 'One' },
    { uid: 'u2', role: 'member', name: 'Two' },
  ];
  const s1 = createSocket('u1', { isOwner: true, roomId: 'r-rps', roomMembers: members });
  const s2 = createSocket('u2', { isOwner: false, roomId: 'r-rps', roomMembers: members });
  ctx.sockets.push(s1, s2);
  await rps.ensureState('r-rps');
  rps.handleMemberConnect('u1', true, members, 'u1');
  rps.handleMemberConnect('u2', false, members, 'u1');

  await rps.webSocketMessage(
    s1,
    JSON.stringify({
      type: 'start_game',
      payload: {
        targetScore: 3,
        players: [
          { id: 'u1', name: 'One', isBot: false },
          { id: 'u2', name: 'Two', isBot: false },
        ],
      },
    }),
  );
  assert.equal(rps.state.status, 'in_progress');
  rps.state.players[0].score = 2;

  await rps.webSocketMessage(
    s1,
    JSON.stringify({
      type: 'remove_player',
      payload: { playerId: 'u1', voluntaryLeave: true },
    }),
  );
  assert.equal(rps.state.status, 'in_progress');
  assert.equal(rps.state.players.length, 2);
  assert.equal(rps.state.players[0].isBot, true);
  assert.equal(rps.state.players[0].score, 2);
  assert.ok(s2.sent.some((m) => m.type === 'player_replaced' && m.isAutoBot === true));

  // خروج آخر بشري (u2): يوقف المباراة ولا يستبدل ببوت
  await rps.webSocketMessage(
    s2,
    JSON.stringify({
      type: 'remove_player',
      payload: { playerId: 'u2', voluntaryLeave: true },
    }),
  );
  assert.notEqual(rps.state.status, 'in_progress');
  rps.clearTimers();
  rps.clearAlarm();
});

test('Dark Island: voluntary leave mid-match replaces human guardian/runner with active bot, stops if last human leaves', async () => {
  const ctx = createFakeCtx();
  const di = new DarkIslandMatchObject(ctx, {});
  const s1 = createSocket('u1', { isOwner: true, roomId: 'r-di' });
  const s2 = createSocket('u2', { isOwner: false, roomId: 'r-di' });
  di.clients.set(s1, { userId: 'u1', authenticatedUid: 'u1', isOwner: true, languageCode: 'ar' });
  di.clients.set(s2, { userId: 'u2', authenticatedUid: 'u2', isOwner: false, languageCode: 'ar' });

  await di.ready;
  di.game.players = {
    u1: { userId: 'u1', displayName: 'Guard', role: 'guardian', isBot: false, health: 5, connected: true, region: 'center', distance: 0 },
    u2: { userId: 'u2', displayName: 'Run', role: 'runner', isBot: false, health: 3, connected: true, region: 'north', distance: 20 },
  };
  di.game.started = true;
  di.game.guardianId = 'u1';
  di.game.winnerId = null;

  const res = await di.fetch(
    new Request('https://game.internal/member-removed', {
      method: 'POST',
      headers: {
        'x-gameplanet-internal': 'room-presence',
        'x-gameplanet-user-id': 'u1',
        'x-gameplanet-removal-reason': 'voluntary_leave',
      },
    }),
  );
  assert.equal(res.status, 200);
  assert.equal(di.isLive(), true, 'المباراة مستمرة بعد مغادرة أحد اللاعبين');
  assert.ok(!di.game.players['u1']);
  const newGuardId = di.game.guardianId;
  assert.ok(di.game.players[newGuardId]?.isBot === true, 'تم تعيين بوت حارس بديلاً');
  assert.equal(di.game.players[newGuardId]?.health, 5, 'ورث البوت نفس الصحة والموضع');
  assert.ok(
    s2.sent.some(
      (m) =>
        (m.name || m.type) === 'playerReplaced' ||
        (m.type === 'event' && m.payload?.name === 'playerReplaced' && m.payload?.data?.isAutoBot === true),
    ),
  );

  // مغادرة u2 آخر بشري أمام البوت -> توقف المباراة
  await di.removePlayer(s2, { playerId: 'u2', voluntaryLeave: true });
  assert.equal(di.game.started, false, 'عند مغادرة آخر إنسان تتوقف المباراة');
  await ctx.storage.deleteAlarm();
});
