import assert from 'node:assert/strict';

const { DarkIslandMatchObject } = await import(
  new URL('../../../src/imported_games/dark-island/match.js', import.meta.url),
);

globalThis.WebSocket = { OPEN: 1 };

class InstrumentedStorage {
  constructor() {
    this.values = new Map();
    this.alarm = null;
    this.putCalls = 0;
    this.setAlarmCalls = 0;
    this.deleteAlarmCalls = 0;
  }

  async get(key) {
    return this.values.get(key);
  }

  async put(key, value) {
    this.putCalls += 1;
    this.values.set(key, structuredClone(value));
  }

  async setAlarm(value) {
    this.setAlarmCalls += 1;
    this.alarm = value;
  }

  async deleteAlarm() {
    this.deleteAlarmCalls += 1;
    this.alarm = null;
  }
}

class FakeState {
  constructor({ withHibernation = false } = {}) {
    this.storage = new InstrumentedStorage();
    this.websockets = [];
    this.withHibernation = withHibernation;
    if (withHibernation) {
      this.acceptWebSocket = (ws) => {
        this.websockets.push(ws);
      };
      this.getWebSockets = () => this.websockets;
    }
  }

  async blockConcurrencyWhile(fn) {
    return fn();
  }
}

class FakeSocket {
  constructor({ hibernated = false } = {}) {
    this.readyState = 1;
    this.sent = [];
    this.closed = false;
    this.attachment = null;
    this.hibernated = hibernated;
  }

  send(value) {
    this.sent.push(JSON.parse(value));
  }

  close() {
    this.readyState = 3;
    this.closed = true;
  }

  addEventListener() {}

  serializeAttachment(data) {
    if (this.hibernated) {
      this.attachment = structuredClone(data);
    }
  }

  deserializeAttachment() {
    return this.attachment ? structuredClone(this.attachment) : null;
  }
}

function makeMatch(opts = {}) {
  const state = new FakeState(opts);
  const match = new DarkIslandMatchObject(state, {});
  return { match, state };
}

function register(match, authenticatedUid = null, { isOwner = false, roomId = 'room-opt' } = {}) {
  const socket = new FakeSocket();
  match.clients.set(socket, {
    userId: null,
    authenticatedUid,
    isOwner,
    canManageGame: isOwner,
    roomId,
  });
  return socket;
}

async function send(match, socket, type, payload = {}, requestId) {
  const connection = match.clients.get(socket);
  if (type === 'join' && connection && connection.authenticatedUid == null) {
    connection.authenticatedUid = payload.userId;
  }
  await match.handleMessage(socket, JSON.stringify({ type, payload, requestId }));
}

function countSnapshots(socket) {
  return socket.sent.filter((m) => m.type === 'snapshot').length;
}

function eventsOf(socket, name) {
  return socket.sent
    .filter((m) => m.type === 'event' && m.payload.name === name)
    .map((m) => m.payload.data);
}

function lastSnapshot(socket) {
  for (let i = socket.sent.length - 1; i >= 0; i -= 1) {
    if (socket.sent[i].type === 'snapshot') return socket.sent[i].payload;
  }
  return null;
}

async function test_adopt_local_match_transfers_prematch_bots_and_live_state() {
  const { match, state } = makeMatch();
  const owner = register(match, 'owner', { isOwner: true });
  const friend = register(match, 'friend', { isOwner: false });

  await send(match, owner, 'join', { userId: 'owner', role: 'pending' }, 'j-o');
  await send(match, friend, 'join', { userId: 'friend', role: 'pending' }, 'j-f');

  // غير المالك يُرفض
  await send(match, friend, 'adopt_local_match', { started: false }, 'bad-adopt');
  assert.equal(friend.sent.at(-1).payload.code, 'owner_required');

  // أولاً: نقل بوتات ما قبل البدء + المحظورين
  const bot1 = {
    id: 'bot_ar_1',
    displayName: 'صانع الانتصار@bot',
    locale: 'ar',
    difficulty: 'normal',
    isBot: true,
  };
  const banned = {
    id: 'bot_ar_12',
    displayName: 'شرارة الفوز@bot',
    locale: 'ar',
    difficulty: 'hard',
    isBot: true,
  };
  await send(
    match,
    owner,
    'adopt_local_match',
    { started: false, botParticipants: [bot1], bannedBots: [banned] },
    'adopt-lobby',
  );
  assert.equal(match.game.botParticipants.length, 1);
  assert.equal(match.game.botParticipants[0].id, 'bot_ar_1');
  assert.equal(match.game.bannedBots.length, 1);
  assert.equal(lastSnapshot(friend).bots.length, 1);

  // ثانياً: نقل مباراة حيّة جارية في المرحلة ٣ بكل حالاتها ومؤقتاتها
  owner.sent.length = 0;
  friend.sent.length = 0;
  await send(
    match,
    owner,
    'adopt_local_match',
    {
      started: true,
      phase: 3,
      paused: false,
      guardianId: 'bot_ar_1',
      botParticipants: [bot1],
      bannedBots: [banned],
      planeDrop: {
        active: false,
        remainingMs: 0,
        jumpedRunnerIds: ['owner'],
        runnerOrder: ['owner'],
      },
      players: [
        {
          userId: 'owner',
          role: 'runner',
          region: 'south',
          distance: 18,
          direction: 'forward',
          health: 4,
          proximityBand: 8,
          cards: { attack: 4, attackDamage: 2, rescue: 0, speed: 1, invisibility: 1 },
          speedRemainingMs: 45000,
          invisibilityRemainingMs: 0,
          immuneRemainingMs: 0,
          lastAttackRemainingMs: 500,
        },
        {
          userId: 'bot_ar_1',
          role: 'guardian',
          displayName: 'صانع الانتصار@bot',
          isBot: true,
          botLocale: 'ar',
          botDifficulty: 'normal',
          region: 'south',
          distance: 25,
          direction: 'backward',
          health: 8,
          cards: { attack: 5, attackDamage: 1, rescue: 0, speed: 1, invisibility: 1 },
        },
      ],
      airdrop: {
        id: 'air_1',
        region: 'east',
        distance: 20,
        reward: 'attack',
        remainingMs: 25000,
        claimed: false,
      },
    },
    'adopt-live',
  );

  assert.equal(match.game.started, true);
  assert.equal(match.game.phase, 3);
  assert.equal(match.game.players.owner.role, 'runner');
  assert.equal(match.game.players.owner.health, 4);
  assert.equal(match.game.players.owner.region, 'south');
  assert.equal(match.game.players.owner.distance, 18);
  assert.equal(match.game.players.friend.role, 'spectator');
  assert.equal(match.game.airdrop.region, 'east');
  assert.ok(lastSnapshot(owner).effects.speed, 'السرعة المتبقية يجب أن تُنقل للخادم');
  assert.ok(eventsOf(owner, 'adopted_local_match').length >= 1);
  assert.ok(state.storage.alarm !== null, 'يجب جدولة الإنذار بعد تبني مباراة غير موقوفة');

  // محاولة تبنٍّ مكررة أثناء مباراة جارية لا تمحو الحالة القائمة
  await send(match, owner, 'adopt_local_match', { started: false }, 'adopt-ignored');
  assert.equal(match.game.started, true);
  assert.equal(match.game.phase, 3);
}

async function test_targeted_snapshots_and_storage_throttling_on_moves() {
  const { match, state } = makeMatch();
  const owner = register(match, 'g', { isOwner: true });
  const r1 = register(match, 'r1');
  const spec = register(match, 'spec');

  await send(match, owner, 'join', { userId: 'g', role: 'pending' }, 'jg');
  await send(match, r1, 'join', { userId: 'r1', role: 'pending' }, 'jr1');
  await send(match, spec, 'join', { userId: 'spec', role: 'spectator' }, 'js');
  await send(
    match,
    owner,
    'start',
    { ownerId: 'g', guardianId: 'g', runnerIds: ['r1'], spectatorIds: ['spec'] },
    'start-s',
  );
  await send(match, r1, 'jump_from_plane', {}, 'jump-r1');

  // إعادة ضبط العدادات قبل حركات الهارب r1 بعيداً عن الحارس (north:0 مقابل center:25)
  state.storage.putCalls = 0;
  owner.sent.length = 0;
  r1.sent.length = 0;
  spec.sent.length = 0;

  // ٤ حركات متتالية سريعة بلا تغيير نطاق اقتراب:
  // الأولى تكتب (أو تؤسس الطابع الزمني)، والتالية تبقى في الذاكرة ضمن مهلة ٤ ثوانٍ.
  for (let i = 1; i <= 4; i += 1) {
    await send(match, r1, 'move', { direction: 'forward', distance: 1 }, `mv-${i}`);
  }

  assert.equal(countSnapshots(r1), 4, 'الفاعل يتلقى لقطته بعد كل حركة');
  assert.equal(countSnapshots(owner), 0, 'الحارس لا يتلقى ٤ لقطات كاملة لحركة غيره');
  assert.equal(countSnapshots(spec), 0, 'المتفرج لا يتلقى لقطات لحركة غيره');
  assert.equal(eventsOf(owner, 'moved').length, 4, 'الصوت المكاني moved ما زال يصل للجميع');
  assert.ok(
    state.storage.putCalls <= 1,
    `يجب تقليص كتابات التخزين للحركات السريعة، الفعلي: ${state.storage.putCalls}`,
  );
  assert.equal(match._dirty, true, 'العلم _dirty محفوظ لضمان الحفظ عند الخروج أو الإنذار');

  // وعند فصل آخر مقبس غير متفرّج أو _removeClient، تُحفظ الحالة العالقة فوراً
  const beforeDisconnectPuts = state.storage.putCalls;
  await match._removeClient(spec);
  assert.ok(
    state.storage.putCalls > beforeDisconnectPuts,
    'إزالة عميل تحفظ _dirty في التخزين',
  );
  assert.equal(match._dirty, false);
}

async function test_alarm_deduplication_and_bot_step_coalescing() {
  const { match, state } = makeMatch();
  const owner = register(match, 'owner', { isOwner: true });
  await send(match, owner, 'join', { userId: 'owner', role: 'pending' }, 'jo');
  await send(
    match,
    owner,
    'addBot',
    { languageCode: 'ar', difficulty: 'normal' },
    'ab-1',
  );
  const botId = match.game.botParticipants[0].id;
  await send(
    match,
    owner,
    'start',
    { ownerId: 'owner', guardianId: botId, runnerIds: ['owner'], spectatorIds: [] },
    'start-b',
  );
  await send(match, owner, 'jump_from_plane', {}, 'jump-o');

  // جدولة الإنذار المتكررة لنفس الطابع الزمني لا تستدعي storage.setAlarm مرتين
  const setCallsBefore = state.storage.setAlarmCalls;
  await match.scheduleNextAlarm();
  await match.scheduleNextAlarm();
  assert.equal(
    state.storage.setAlarmCalls,
    setCallsBefore,
    'scheduleNextAlarm لنفس الموعد المسلّح لا تستدعي setAlarm ثانيةً',
  );

  // خطوة البوت + إعادة الجدولة داخل _alarm يجب ألا تكتب للتخزين ٣ مرات مثل السابق
  match.game.botActionAt = Date.now() - 10;
  state.storage.putCalls = 0;
  owner.sent.length = 0;
  await match._alarm();

  assert.ok(
    state.storage.putCalls <= 1,
    `دورة البوت يجب أن تُدمج في كتابة تخزين واحدة على الأكثر، الفعلي: ${state.storage.putCalls}`,
  );
  assert.equal(
    countSnapshots(owner),
    0,
    'خطوة البوت لا تبث لقطة snapshot كاملة لصاحب الغرفة (الحدث الصوتي moved/region_changed يكفي)',
  );
}

async function test_hibernation_socket_hydration() {
  const { match, state } = makeMatch({ withHibernation: true });
  const ws = new FakeSocket({ hibernated: true });
  state.acceptWebSocket(ws);
  match.clients.set(ws, {
    userId: null,
    authenticatedUid: 'u_hib',
    isOwner: true,
    canManageGame: true,
    roomId: 'room-hib',
  });
  await send(match, ws, 'join', { userId: 'u_hib', role: 'pending' }, 'j-hib');

  // محاكاة استيقاظ DO جديد من السبات بخريطة clients فارغة
  const wokenMatch = new DarkIslandMatchObject(state, {});
  await wokenMatch.loadPromise;
  wokenMatch.hydrateClientsFromHibernation();
  const hydrated = wokenMatch.clients.get(ws);
  assert.ok(hydrated, 'يجب استعادة بيانات المقبس من serializeAttachment بعد السبات');
  assert.equal(hydrated.userId, 'u_hib');
  assert.equal(hydrated.authenticatedUid, 'u_hib');
  assert.equal(hydrated.isOwner, true);
  assert.equal(hydrated.roomId, 'room-hib');

  // استقبال رسالة عبر webSocketMessage يثبت استعادة الهوية (يرجع game_not_started لا not_joined)
  ws.sent.length = 0;
  await wokenMatch.webSocketMessage(
    ws,
    JSON.stringify({ type: 'move', payload: { direction: 'forward', distance: 1 }, requestId: 'mv-hib' }),
  );
  assert.equal(ws.sent.at(-1).type, 'error');
  assert.equal(ws.sent.at(-1).payload.code, 'game_not_started');
}

await test_adopt_local_match_transfers_prematch_bots_and_live_state();
await test_targeted_snapshots_and_storage_throttling_on_moves();
await test_alarm_deduplication_and_bot_step_coalescing();
await test_hibernation_socket_hydration();
console.log('offline_handoff_and_savings_test.mjs: all assertions passed');
