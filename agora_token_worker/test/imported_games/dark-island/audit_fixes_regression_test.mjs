import assert from 'node:assert/strict';

const { DarkIslandMatchObject } = await import(
  new URL('../../../src/imported_games/dark-island/match.js', import.meta.url),
);
const { handleGameRoute } = await import(
  new URL('../../../src/imported_games/dark-island/route.js', import.meta.url),
);

globalThis.WebSocket = { OPEN: 1 };

class MemoryStorage {
  constructor() {
    this.values = new Map();
    this.alarm = null;
    this.putCalls = 0;
    this.deleteCalls = 0;
  }
  async get(key) { return this.values.get(key); }
  async put(key, value) {
    this.putCalls += 1;
    this.values.set(key, structuredClone(value));
  }
  async setAlarm(value) { this.alarm = value; }
  async deleteAlarm() {
    this.alarm = null;
    this.deleteCalls += 1;
  }
}

class FakeState {
  constructor() { this.storage = new MemoryStorage(); }
  async blockConcurrencyWhile(fn) { return fn(); }
}

class FakeSocket {
  constructor() { this.readyState = 1; this.sent = []; }
  send(value) { this.sent.push(JSON.parse(value)); }
  addEventListener() {}
}

function makeMatch() {
  const state = new FakeState();
  const match = new DarkIslandMatchObject(state, {});
  return { match, state };
}

function register(match, authenticatedUid = null) {
  const socket = new FakeSocket();
  match.clients.set(socket, {
    userId: null,
    authenticatedUid,
    isOwner: false,
    canManageGame: false,
    roomId: 'room-1',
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

function lastError(socket) {
  const message = socket.sent.at(-1);
  return message?.type === 'error' ? message.payload.code : null;
}

function eventsOf(socket, name) {
  return socket.sent
    .filter((message) => message.type === 'event' && message.payload.name === name)
    .map((message) => message.payload.data);
}

function lastSnapshot(socket) {
  for (let i = socket.sent.length - 1; i >= 0; i -= 1) {
    if (socket.sent[i].type === 'snapshot') return socket.sent[i].payload;
  }
  return null;
}

async function startHumanMatch({ runnerIds = ['r'], spectatorIds = [] } = {}) {
  const { match, state } = makeMatch();
  const owner = register(match);
  match.clients.get(owner).isOwner = true;
  await send(match, owner, 'join', { userId: 'g', role: 'pending' }, 'join-g');

  const runnerSockets = new Map();
  for (const id of runnerIds) {
    const s = register(match);
    runnerSockets.set(id, s);
    await send(match, s, 'join', { userId: id, role: 'pending' }, `join-${id}`);
  }

  const spectatorSockets = new Map();
  for (const id of spectatorIds) {
    const s = register(match);
    spectatorSockets.set(id, s);
    await send(match, s, 'join', { userId: id, role: 'spectator' }, `join-${id}`);
  }

  await send(match, owner, 'start', {
    ownerId: 'g',
    guardianId: 'g',
    runnerIds,
    spectatorIds,
  }, 'start-match');
  assert.equal(lastError(owner), null);

  for (const id of runnerIds) {
    await send(match, runnerSockets.get(id), 'jump_from_plane', {}, `jump-${id}`);
  }
  for (const player of Object.values(match.game.players)) {
    delete player.immuneUntil;
  }
  return { match, state, owner, runnerSockets, spectatorSockets };
}

async function test_route_forwards_room_id_and_guards_binding() {
  let forwardedHeaders = null;
  const fakeStub = {
    async fetch(req) {
      forwardedHeaders = req.headers;
      return new Response('ok', { status: 200 });
    },
  };
  const shared = {
    verifyFirebaseUser: async () => ({ uid: 'u1' }),
    verifyRoomMembership: async () => ({ configured: true, isMember: true }),
    verifyRoomOwner: async () => true,
  };
  const req = new Request('https://example.com/v1/dark-island/room_42', {
    method: 'GET',
    headers: {
      Upgrade: 'WebSocket',
      'x-gameplanet-room-id': 'spoofed',
      'x-gameplanet-is-owner': 'false',
    },
  });
  const missingRes = await handleGameRoute(req, {}, new URL(req.url), shared);
  assert.equal(missingRes.status, 503);

  const env = {
    DARK_ISLAND_MATCH: {
      idFromName: (id) => id,
      get: () => fakeStub,
    },
  };
  const res = await handleGameRoute(req, env, new URL(req.url), shared);
  assert.equal(res.status, 200);
  assert.equal(forwardedHeaders.get('x-gameplanet-room-id'), 'room_42');
  assert.equal(forwardedHeaders.get('x-gameplanet-authenticated-uid'), 'u1');
  assert.equal(forwardedHeaders.get('x-gameplanet-is-owner'), 'true');
}

async function test_phase5_win_clears_engagement_and_blocks_alarm_reversal() {
  const { match, state, owner, runnerSockets } = await startHumanMatch();
  const rSocket = runnerSockets.get('r');
  const g = match.game.players.g;
  const r = match.game.players.r;
  match.game.phase = 5;
  g.health = 2;
  r.cards.attackDamage = 2;
  g.region = 'north';
  g.distance = 8;
  g.direction = 'backward';
  r.region = 'north';
  r.distance = 6;
  r.direction = 'forward';

  await match.startEngagement('r');
  assert.equal(match.game.attackLock?.kind, 'engagement');

  await send(match, rSocket, 'use_card', { card: 'attack' }, 'kill-p5-g');
  assert.equal(lastError(rSocket), null);
  assert.equal(match.game.winnerId, 'r');
  assert.equal(match.game.attackLock, null);
  assert.equal(state.storage.alarm, null);

  match.game.attackLock = { kind: 'engagement', engagedRunnerId: 'r', strike: 1, nextStrikeAt: Date.now() - 10 };
  r.health = 1;
  await match._alarm();
  assert.equal(match.game.winnerId, 'r');
  assert.equal(eventsOf(owner, 'match_won').length, 1);
}

async function test_speed_cheat_boundary_clamp_wall_direction_and_turn() {
  const { match, owner, runnerSockets } = await startHumanMatch();
  const rSocket = runnerSockets.get('r');
  const r = match.game.players.r;
  r.region = 'north';
  r.distance = 10;
  r.direction = 'forward';

  await send(match, rSocket, 'move', { direction: 'forward', distance: 2 }, 'cheat-dist-2');
  assert.equal(lastError(rSocket), 'invalid_distance');
  assert.equal(r.distance, 10);

  await send(match, rSocket, 'use_card', { card: 'speed' }, 'use-speed');
  assert.equal(lastError(rSocket), null);

  r.distance = 49;
  r.direction = 'forward';
  await send(match, rSocket, 'move', { direction: 'forward', distance: 1 }, 'clamp-to-50');
  assert.equal(lastError(rSocket), null);
  assert.equal(r.distance, 50);

  await send(match, rSocket, 'move', { direction: 'backward', distance: 1 }, 'step-back-2');
  assert.equal(r.distance, 48);

  r.distance = 50;
  r.direction = 'backward';
  await send(match, rSocket, 'move', { direction: 'forward', distance: 1 }, 'wall-hit');
  assert.equal(lastError(rSocket), 'wall_collision');
  assert.equal(r.direction, 'backward', 'wall collision must not silently mutate direction');

  await send(match, rSocket, 'turn', { direction: 'forward' }, 'turn-in-place');
  assert.equal(lastError(rSocket), null);
  assert.equal(r.direction, 'forward');
  assert.equal(eventsOf(rSocket, 'turned').length, 1);
  assert.equal(lastSnapshot(rSocket).direction, 'forward');
  void owner;
}

async function test_combat_cooldown_damage_invisibility_and_engaged_counterattack() {
  const { match, owner, runnerSockets } = await startHumanMatch();
  const rSocket = runnerSockets.get('r');
  const g = match.game.players.g;
  const r = match.game.players.r;

  g.region = 'north';
  g.distance = 15;
  g.direction = 'backward';
  r.region = 'north';
  r.distance = 12;
  r.direction = 'forward';

  await send(match, rSocket, 'use_card', { card: 'attack' }, 'r-attack-1');
  assert.equal(lastError(rSocket), null);

  // Guardian can still attack immediately even when runner attackLock is active
  await send(match, owner, 'use_card', { card: 'invisibility' }, 'g-hide');
  await send(match, owner, 'use_card', { card: 'attack', targetUserId: 'r' }, 'g-attack-during-r-lock');
  assert.equal(lastError(owner), null);
  assert.equal(g.cards.invisibilityUntil, null, 'guardian attack breaks own invisibility');
  assert.ok(eventsOf(rSocket, 'invisibility_expired').length >= 1);

  // Phase 5 guardian attack uses attackDamage (2)
  match.game.phase = 5;
  g.cards.attackDamage = 2;
  g.lastAttackAt = null;
  r.health = 5;
  await send(match, owner, 'use_card', { card: 'attack', targetUserId: 'r' }, 'g-p5-attack');
  assert.equal(r.health, 3);

  // Idea 2: moving near <= 3m does NOT auto-engage; Guardian melee attack at <= 3m DOES engage.
  match.game.phase = 1;
  g.distance = 10;
  g.direction = 'forward';
  r.distance = 12;
  r.direction = 'forward';
  match.game.attackLock = null;
  g.lastAttackAt = null;
  await send(match, owner, 'move', { direction: 'forward', distance: 1 }, 'g-walk-near-no-lock');
  assert.equal(match.game.attackLock, null, 'walking within 3m must not auto-engage');
  await send(match, owner, 'use_card', { card: 'attack', targetUserId: 'r' }, 'g-melee-lock');
  assert.equal(match.game.attackLock?.kind, 'engagement');

  // Engaged runner caught from behind can counterattack, breaks engagement, and knocks guardian back 5m (Idea 3)
  r.direction = 'forward'; // facing AWAY from guardian
  r.lastAttackAt = null;
  const gBeforeKnockback = g.distance;
  await send(match, rSocket, 'use_card', { card: 'attack' }, 'engaged-backwards-counter');
  assert.equal(lastError(rSocket), null);
  assert.equal(r.direction, 'backward');
  assert.equal(match.game.attackLock?.kind, 'attack', 'counterattack must break engagement');
  assert.equal(g.distance, gBeforeKnockback - 5, 'counterattack must push guardian back 5m');
  assert.ok(
    eventsOf(rSocket, 'engagement_ended').some((e) => e.reason === 'counterattack'),
  );

  // Guardian moving out of 3m also ends engagement cleanly
  r.distance = 12;
  g.distance = 10;
  g.direction = 'forward';
  await match.startEngagement('r');
  g.distance = 5;
  await send(match, owner, 'move', { direction: 'backward', distance: 1 }, 'g-leaves-engage');
  assert.equal(match.game.attackLock, null);
  assert.ok(eventsOf(rSocket, 'engagement_ended').length >= 2);
}

async function test_bots_airdrop_userId_directed_distance_and_hard_runner_phase2() {
  const { match } = makeMatch();
  const owner = register(match);
  match.clients.get(owner).isOwner = true;
  await send(match, owner, 'join', { userId: 'g', role: 'spectator' }, 'join-g');
  await send(match, owner, 'add_bot', { difficulty: 'hard' }, 'bot-1');
  await send(match, owner, 'add_bot', { difficulty: 'hard' }, 'bot-2');
  const gBot = match.game.botParticipants[0];
  const rBot = match.game.botParticipants[1];

  await send(match, owner, 'start', {
    ownerId: 'g',
    guardianId: gBot.id,
    runnerIds: [rBot.id],
    spectatorIds: ['g'],
  }, 'start-bots');
  await match.runBotRunner(match.game.players[rBot.id]);
  match.game.planeDrop.active = false;

  // Directed circular distance test: north (0) -> south (1) = 1, north (0) -> center (4) = 4
  assert.ok(
    match.botDistanceTo({ region: 'north', distance: 0 }, { region: 'south', distance: 0 }) <
    match.botDistanceTo({ region: 'north', distance: 0 }, { region: 'center', distance: 0 }),
  );

  // Bot airdrop claim writes bot.userId (never undefined)
  const rPlayer = match.game.players[rBot.id];
  const gPlayer = match.game.players[gBot.id];
  match.game.phase = 2;
  await match.spawnAirdrop('south', 15, 'invisibility');
  rPlayer.region = 'south';
  rPlayer.distance = 15;
  await match.tryBotClaimAirdrop(rPlayer);
  assert.equal(match.game.airdrop.claimedBy, rBot.id);

  // Hard bot runner in phase 2 carrying invisibility card must move instead of no-op loop
  gPlayer.region = 'south';
  gPlayer.distance = 18;
  rPlayer.region = 'south';
  rPlayer.distance = 11;
  rPlayer.cards.attack = 0;
  const distBefore = rPlayer.distance;
  await match.runBotRunner(rPlayer);
  assert.notEqual(rPlayer.distance, distBefore);
}

async function test_capacity_stop_spectators_replace_migration_batching_and_privacy() {
  const { match, state, owner, runnerSockets, spectatorSockets } = await startHumanMatch({
    runnerIds: ['r1'],
    spectatorIds: ['s1'],
  });
  // Stop game preserves genuine spectator while resetting runner to pending
  await send(match, owner, 'stop_game', {}, 'stop-1');
  assert.equal(match.game.players.s1.role, 'spectator');
  assert.equal(match.game.players.r1.role, 'pending');

  // Adding 2 bots + g + r1 reaches max 4 active -> 5th human join or spectator flip rejected
  await send(match, owner, 'add_bot', { difficulty: 'normal' }, 'b1');
  await send(match, owner, 'add_bot', { difficulty: 'normal' }, 'b2');
  const extra = register(match);
  await send(match, extra, 'join', { userId: 'u5', role: 'pending' }, 'join-u5');
  assert.equal(lastError(extra), 'room_full');
  const s1Socket = spectatorSockets.get('s1');
  await send(match, s1Socket, 'set_spectator', { spectator: false }, 's1-unspec');
  assert.equal(lastError(s1Socket), 'room_full');

  // replacePlayer migrates planeDrop and clears eliminated check
  const b1Id = match.game.botParticipants[0].id;
  await send(match, owner, 'ban_bot', { botId: match.game.botParticipants[1].id }, 'ban-b2');
  await send(match, owner, 'start', {
    ownerId: 'g',
    guardianId: 'g',
    runnerIds: ['r1', b1Id],
    spectatorIds: ['s1'],
  }, 'start-2');
  await send(match, runnerSockets.get('r1'), 'jump_from_plane', {}, 'j1');
  await send(match, owner, 'replace_player', {
    outgoingPlayerId: b1Id,
    incomingPlayerId: 's1',
    incomingPlayerName: 'SubPlayer',
  }, 'replace-b1');
  assert.equal(lastError(owner), null);
  assert.equal(match.game.planeDrop.runnerOrder.includes('s1'), true);
  assert.equal(match.game.planeDrop.runnerOrder.includes(b1Id), false);
  await send(match, s1Socket, 'jump_from_plane', {}, 's1-jump');
  assert.equal(match.game.players.s1.region, 'south');

  // Batched emitEvents writes storage once
  const beforePuts = state.storage.putCalls;
  await match.emitEvents([['e1', {}], ['e2', {}]]);
  assert.equal(state.storage.putCalls - beforePuts, 1);

  // Privacy: third-party movement hides region & distance but includes acousticGain & acousticPan
  const gPlayer = match.game.players.g;
  const rPlayer = match.game.players.r1;
  gPlayer.region = 'north';
  gPlayer.distance = 10;
  rPlayer.region = 'north';
  rPlayer.distance = 20;
  s1Socket.sent.length = 0;
  owner.sent.length = 0;
  await send(match, runnerSockets.get('r1'), 'move', { direction: 'forward', distance: 1 }, 'privacy-move');
  const thirdPartyMove = eventsOf(owner, 'moved').at(-1);
  assert.equal('region' in thirdPartyMove, false);
  assert.equal('distance' in thirdPartyMove, false);
  assert.equal(typeof thirdPartyMove.acousticGain, 'number');
  assert.equal(typeof thirdPartyMove.acousticPan, 'number');

  // Attack deficit catch-up airdrop scheduled if surviving runners lack enough cards to beat guardian
  match.game.phase = 2;
  gPlayer.health = 10;
  rPlayer.cards.attack = 1;
  rPlayer.cards.attackDamage = 1;
  match.game.airdrop = null;
  match.game.airdropSpawnAt = null;
  await match.runnerDefeated('s1');
  assert.ok(match.game.airdropSpawnAt > Date.now());
}

const tests = [
  test_route_forwards_room_id_and_guards_binding,
  test_phase5_win_clears_engagement_and_blocks_alarm_reversal,
  test_speed_cheat_boundary_clamp_wall_direction_and_turn,
  test_combat_cooldown_damage_invisibility_and_engaged_counterattack,
  test_bots_airdrop_userId_directed_distance_and_hard_runner_phase2,
  test_capacity_stop_spectators_replace_migration_batching_and_privacy,
];

let failed = 0;
for (const testFn of tests) {
  try {
    await testFn();
    console.log(`  ✓ ${testFn.name}`);
  } catch (error) {
    failed += 1;
    console.error(`  ✗ ${testFn.name}`);
    console.error(`      ${error.stack || error.message}`);
  }
}

if (failed) {
  process.exit(1);
}
console.log(`audit_fixes_regression_test.mjs: ${tests.length} assertions passed`);
