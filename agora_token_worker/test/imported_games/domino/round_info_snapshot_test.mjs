import test from 'node:test';
import assert from 'node:assert/strict';

// **يستورد `match.js` الحقيقي** لا نسخة منه: القاعدة التي تُختبر على مرآة
// تنحرف عن الأصل بصمت، فتمر الاختبارات ويفشل الخادم.
const matchModule = await import('../../../src/imported_games/domino/match.js');
const { DominoMatchObject, playableSides } = matchModule;

function createGame() {
  const state = { storage: { get: async () => null, put: async () => {} } };
  const game = new DominoMatchObject(state, {});
  let firstCall = true;
  game.rng = () => {
    if (firstCall) {
      firstCall = false;
      return 0;
    }
    return Math.random();
  };
  return game;
}

function socketStub() {
  const sent = [];
  return {
    sent,
    send(raw) {
      sent.push(JSON.parse(raw));
    },
    close() {},
    serializeAttachment() {},
  };
}

function seat(game, uid, { owner = false, spectator = false } = {}) {
  const socket = socketStub();
  const session = {
    socket,
    uid,
    isOwner: owner,
    canManageGame: owner,
    roomId: 'room1',
    isSpectator: spectator,
  };
  game.sessions.add(session);
  return session;
}

const send = (game, session, message) => game.handleMessage(session, message);

const sessionOf = (game, uid) => [...game.sessions].find((s) => s.uid === uid);

function injectTile(game, playerId, tile) {
  const rest = (game.game.hands[playerId] || []).filter(
    (entry) => entry.id !== tile.id,
  );
  game.game.hands[playerId] = [tile, ...rest];
  return tile;
}

async function startTwo(game, settings = {}) {
  const a = seat(game, 'u1', { owner: true });
  const b = seat(game, 'u2');
  await send(game, a, { type: 'join' });
  await send(game, b, { type: 'join' });
  await send(game, a, {
    type: 'start_game',
    payload: { targetScore: 100, ...settings },
  });
  return { a, b };
}

async function startThree(game, settings = {}) {
  const a = seat(game, 'u1', { owner: true });
  seat(game, 'u2');
  seat(game, 'u3');
  await send(game, a, {
    type: 'start_game',
    payload: { targetScore: 100, threePlayerMode: true, ...settings },
  });
  return a;
}

// ── playedTiles في اللقطة (قرار ١٢ ديسمبر: لوحة معلومات الجولة) ────────────

test('اللقطة تحمل القطع الخارجة بترتيب اللعب وبجهتها وصاحبها', async () => {
  const game = createGame();
  await startTwo(game);
  const playerId = game.currentPlayerId();
  const session = sessionOf(game, playerId);
  // الطاولة فارغة في الثنائي: القطعة الأولى تضع الطرفين وتُنسب إلى اليسار.
  const tile = { id: '0-4', a: 0, b: 4, pips: 4 };
  injectTile(game, playerId, tile);
  await send(game, session, {
    type: 'move',
    payload: { action: 'play', tileId: tile.id },
  });

  const snapshot = game.snapshotFor(playerId);
  assert.equal(Array.isArray(snapshot.playedTiles), true);
  assert.equal(snapshot.playedTiles.length, 1);
  assert.deepEqual(snapshot.playedTiles[0], {
    id: '0-4',
    a: 0,
    b: 4,
    side: 'left',
    playerId,
  });
  assert.equal(snapshot.startTileId, '');
});

test('اللعب المرفوض لا يضيف قطعة إلى القائمة', async () => {
  const game = createGame();
  await startTwo(game);
  const playerId = game.currentPlayerId();
  const session = sessionOf(game, playerId);
  await send(game, session, {
    type: 'move',
    payload: { action: 'play', tileId: '6-6-not-in-hand' },
  });
  const snapshot = game.snapshotFor(playerId);
  assert.equal(snapshot.playedTiles.length, 0);
});

test('الجولة الجديدة تُفرغ القائمة في الثنائي', async () => {
  const game = createGame();
  await startTwo(game);
  const playerId = game.currentPlayerId();
  const session = sessionOf(game, playerId);
  const tile = { id: '0-4', a: 0, b: 4, pips: 4 };
  injectTile(game, playerId, tile);
  await send(game, session, {
    type: 'move',
    payload: { action: 'play', tileId: tile.id },
  });
  assert.equal(game.snapshotFor(playerId).playedTiles.length, 1);

  game.dealNextRound();
  const snapshot = game.snapshotFor(playerId);
  assert.equal(snapshot.playedTiles.length, 0);
  assert.equal(snapshot.startTileId, '');
});

test('قطعة بداية الطاولة في الثلاثي تُعلَم ولا تُنسب إلى لاعب', async () => {
  const game = createGame();
  await startThree(game);
  const snapshot = game.snapshotFor('u1');
  assert.equal(snapshot.playedTiles.length, 1);
  const start = snapshot.playedTiles[0];
  assert.equal(start.id, snapshot.startTileId);
  assert.notEqual(snapshot.startTileId, '');
  assert.equal(start.playerId, '');
  assert.equal(start.side, '');
});

test('المتفرّج الذي يدخل وسط الجولة يرى اللوحة العامة والقطع الخارجة بلا يد', async () => {
  const game = createGame();
  const { a } = await startTwo(game);
  const playerId = game.currentPlayerId();
  const session = sessionOf(game, playerId);
  const tile = { id: '0-4', a: 0, b: 4, pips: 4 };
  injectTile(game, playerId, tile);
  await send(game, session, {
    type: 'move',
    payload: { action: 'play', tileId: tile.id },
  });

  // متفرّج يدخل بعد بدء المباراة: لا مقعد له في players.
  seat(game, 'watcher', { spectator: true });
  const spectator = game.snapshotFor('watcher');
  assert.equal(spectator.spectator, true);
  assert.deepEqual(spectator.hand, []);
  // ما يسمعه المتفرّج في الدومينو: القطع الخارجة، والطاولة، والنقاط، وأعداد الأيدي.
  assert.equal(spectator.playedTiles.length, 1);
  assert.equal(spectator.playedTiles[0].id, '0-4');
  assert.deepEqual(spectator.ends, { left: 0, right: 4 });
  assert.equal(typeof spectator.boneyardCount, 'number');
  assert.equal(spectator.handCounts[playerId] >= 0, true);
  assert.equal(Object.keys(spectator.scores).length >= 2, true);
});
