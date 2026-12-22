import test from 'node:test';
import assert from 'node:assert/strict';

// **يستورد `match.js` الحقيقي** لا نسخة منه: القاعدة التي تُختبر على مرآة
// تنحرف عن الأصل بصمت، فتمر الاختبارات ويفشل الخادم.
let matchModule;
try {
  matchModule = await import('../../../src/imported_games/domino/match.js');
} catch (_) {
  matchModule = await import('../worker/match.js');
}

let routeModule;
try {
  routeModule = await import('../../../src/imported_games/domino/route.js');
} catch (_) {
  routeModule = await import('../worker/route.js');
}

const {
  DominoMatchObject,
  buildTileSet,
  dealRound,
  normalizeStartSettings,
  playableSides,
  blockedWinner,
  pipTotal,
  HAND_SIZE_TWO_PLAYERS,
  HAND_SIZE_THREE_PLAYERS,
} = matchModule;

// ── أدوات الاختبار ─────────────────────────────────────────────────────────

function createGame() {
  const state = { storage: { get: async () => null, put: async () => {} } };
  const game = new DominoMatchObject(state, {});
  // **البادئ في الجولة الأولى عشوائي في الثنائي:** أول نداء يعيد ٠ فيبدأ
  // اللاعب الأول بثبات، وما بعده خلط حقيقي.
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

/// يُجلس لاعباً في الكائن الحقيقي بلا مقبس حقيقي. الجلسة هي ما يقرأه
/// `handleMessage`، فالاختبار يمرّ بالمسار الإنتاجي نفسه لا بدالة موازية.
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

const lastOfType = (sent, type) =>
  [...sent].reverse().find((entry) => entry.type === type);

const lastEvent = (sent, name) =>
  [...sent].reverse().find((entry) => entry.type === 'event' && entry.name === name);

const sessionOf = (game, uid) => [...game.sessions].find((s) => s.uid === uid);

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

/// قطعة في يد اللاعب تُلعب على الطرف الأيسر من الطاولة الحالية.
function findLeftPlayable(hand, ends) {
  return hand.find((tile) => playableSides(tile, ends).includes('left'));
}

/// يضع قطعة معيّنة في اليد **بلا تكرارها**.
///
/// **والحذف قبل الإضافة ليس تزييناً:** القطعة قد تكون في اليد أصلاً من
/// التوزيع، فإضافتها ثانيةً تجعلها نسختين، ثم يحذف اللعب **الاثنتين** لأن
/// الحذف بالمعرّف — فينقص عدد القطع قطعتين ويصير الاختبار متذبذباً.
function injectTile(game, playerId, tile) {
  const rest = (game.game.hands[playerId] || []).filter(
    (entry) => entry.id !== tile.id,
  );
  game.game.hands[playerId] = [tile, ...rest];
  return tile;
}

/// يضع طاولة قائمة (بعد القطعة الأولى) بالطرفين المعطيين.
function setTable(game, left, right = left) {
  game.game.ends = { left, right };
  game.game.chain = [{ id: `${left}-${right}`, a: left, b: right, pips: left + right }];
}

function otherOf(game, id) {
  return game.players.map((p) => p.id).find((pid) => pid !== id);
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

// ── القواعد النقية ─────────────────────────────────────────────────────────

test('buildTileSet يعطي ٢٨ قطعة دومينو قياسية', () => {
  const set = buildTileSet();
  assert.equal(set.length, 28);
  assert.equal(new Set(set.map((tile) => tile.id)).size, 28);
  assert.ok(set.some((tile) => tile.id === '0-0'));
  assert.ok(set.some((tile) => tile.id === '6-6'));
});

test('dealRound يوزّع ٧ لاثنين (مخزون ١٤ وطاولة فارغة) و٩ لثلاثة مع قطعة بداية', () => {
  const two = dealRound({ playerIds: ['a', 'b'], settings: { startMethod: 'zero' } });
  assert.equal(two.hands.a.length, HAND_SIZE_TWO_PLAYERS);
  assert.equal(two.hands.b.length, HAND_SIZE_TWO_PLAYERS);
  // قرار المالك: الثنائي بلا قطعة بداية، المخزون ١٤ والطاولة فارغة.
  assert.equal(two.startTile, null);
  assert.deepEqual(two.ends, { left: null, right: null });
  assert.equal(two.boneyard.length, 14);

  const three = dealRound({
    playerIds: ['a', 'b', 'c'],
    settings: { startMethod: 'random' },
  });
  assert.equal(three.hands.a.length, HAND_SIZE_THREE_PLAYERS);
  assert.equal(three.hands.c.length, HAND_SIZE_THREE_PLAYERS);
  // ٢٧ في الأيدي + قطعة البداية = ٢٨، فلا يبقى مخزون للسحب في الوضع الثلاثي.
  assert.equal(three.boneyard.length, 0);
  assert.equal(three.startTile.a, three.startTile.b);
});

test('dealRound لا يكرّر قطعة بين الأيدي والمخزون', () => {
  const dealt = dealRound({ playerIds: ['a', 'b'], settings: { startMethod: 'zero' } });
  const all = [
    ...dealt.hands.a,
    ...dealt.hands.b,
    ...dealt.boneyard,
  ].map((tile) => tile.id);
  assert.equal(all.length, 28);
  assert.equal(new Set(all).size, 28);
});

test('normalizeStartSettings يرفض هدفاً خارج ٥..١٠٠٠ بلا تصحيح صامت', () => {
  assert.equal(normalizeStartSettings({ targetScore: 4 }, 2).ok, false);
  assert.equal(normalizeStartSettings({ targetScore: 1001 }, 2).ok, false);
  assert.equal(normalizeStartSettings({ targetScore: 7.5 }, 2).ok, false);
  const ok = normalizeStartSettings({ targetScore: 1000 }, 2);
  assert.equal(ok.ok, true);
  assert.equal(ok.settings.targetScore, 1000);
});

test('normalizeStartSettings يجبر البداية ٠-٠ في غرفة الاثنين', () => {
  const result = normalizeStartSettings({ targetScore: 100, startMethod: 'random' }, 2);
  assert.equal(result.ok, true);
  assert.equal(result.settings.startMethod, 'zero');
  assert.equal(result.settings.threePlayerMode, false);
});

test('blockedWinner يختار أقل النقاط ثم أقل القطع', () => {
  const winner = blockedWinner({
    order: ['a', 'b', 'c'],
    hands: {
      a: [{ id: '6-6', a: 6, b: 6, pips: 12 }],
      b: [{ id: '1-1', a: 1, b: 1, pips: 2 }],
      c: [{ id: '2-2', a: 2, b: 2, pips: 4 }],
    },
  });
  assert.equal(winner, 'b');
  assert.equal(pipTotal([{ pips: 3 }, { pips: 4 }]), 7);
});

// ── سيناريوهات البروتوكول ─────────────────────────────────────────────────

test('member_can_join', async () => {
  const game = createGame();
  const a = seat(game, 'u1', { owner: true });
  await send(game, a, { type: 'join' });
  const snapshot = lastOfType(a.socket.sent, 'snapshot');
  assert.ok(snapshot, 'يجب أن يصل snapshot عند الانضمام');
  assert.equal(snapshot.state.status, 'waiting');
  assert.deepEqual(snapshot.state.hand, []);
});

test('non_member_is_rejected', async () => {
  // مسار الطريق الحقيقي: بلا مستخدم موثّق ٤٠١، وعضو غير منتمٍ ٤٠٣.
  const shared = {
    verifyFirebaseUser: async () => null,
    response: (body, status) =>
      new Response(JSON.stringify(body), {
        status,
        headers: { 'Content-Type': 'application/json' },
      }),
  };
  const unauthenticated = await routeModule.handleGameRoute(
    new Request('https://example.test/v1/domino/room1'),
    {},
    new URL('https://example.test/v1/domino/room1'),
    shared,
  );
  assert.equal(unauthenticated.status, 401);

  const outsider = await routeModule.handleGameRoute(
    new Request('https://example.test/v1/domino/room1'),
    { DOMINO_MATCH: { idFromName: () => 'id', get: () => ({ fetch: async () => new Response('x') }) } },
    new URL('https://example.test/v1/domino/room1'),
    {
      ...shared,
      verifyFirebaseUser: async () => ({ uid: 'intruder' }),
      verifyRoomMembership: async () => ({ configured: true, isMember: false }),
    },
  );
  assert.equal(outsider.status, 403);
});

test('owner_can_start_game', async () => {
  const game = createGame();
  const { a } = await startTwo(game);
  assert.equal(game.status, 'in_progress');
  assert.equal(game.players.length, 2);
  assert.equal(game.game.hands.u1.length, HAND_SIZE_TWO_PLAYERS);
  assert.ok(lastOfType(a.socket.sent, 'snapshot'));
  assert.ok(a.socket.sent.some((entry) => entry.type === 'game_started'));
});

test('non_owner_start_is_rejected', async () => {
  const game = createGame();
  const a = seat(game, 'u1', { owner: true });
  const b = seat(game, 'u2');
  await send(game, a, { type: 'join' });
  await send(game, b, { type: 'join' });
  await send(game, b, { type: 'start_game', payload: { targetScore: 100 } });
  assert.equal(game.status, 'waiting');
  assert.equal(lastOfType(b.socket.sent, 'error').message, 'forbidden');
});

test('start_requires_two_players', async () => {
  const game = createGame();
  const a = seat(game, 'u1', { owner: true });
  await send(game, a, { type: 'start_game', payload: { targetScore: 100 } });
  assert.equal(lastOfType(a.socket.sent, 'error').message, 'not_enough_players');
});

test('invalid_target_score_is_rejected', async () => {
  const game = createGame();
  const a = seat(game, 'u1', { owner: true });
  seat(game, 'u2');
  await send(game, a, { type: 'start_game', payload: { targetScore: 4 } });
  assert.equal(lastOfType(a.socket.sent, 'error').message, 'invalid_target_score');
  assert.equal(game.status, 'waiting');
});

test('three_player_mode_deals_nine_tiles', async () => {
  const game = createGame();
  const a = seat(game, 'u1', { owner: true });
  seat(game, 'u2');
  seat(game, 'u3');
  await send(game, a, {
    type: 'start_game',
    payload: { targetScore: 100, threePlayerMode: true, startMethod: 'random' },
  });
  assert.equal(game.players.length, 3);
  for (const player of game.players) {
    assert.equal(game.game.hands[player.id].length, HAND_SIZE_THREE_PLAYERS);
  }
  assert.equal(game.settings.threePlayerMode, true);
});

test('three_player_mode_required_when_three_players', async () => {
  const game = createGame();
  const a = seat(game, 'u1', { owner: true });
  seat(game, 'u2');
  seat(game, 'u3');
  await send(game, a, {
    type: 'start_game',
    payload: { targetScore: 100, threePlayerMode: false },
  });
  assert.equal(lastOfType(a.socket.sent, 'error').message, 'three_player_mode_required');
  assert.equal(game.status, 'waiting');
});

test('out_of_turn_move_is_rejected', async () => {
  const game = createGame();
  const { a, b } = await startTwo(game);
  const current = game.currentPlayerId();
  const idle = current === 'u1' ? b : a;
  await send(game, idle, { type: 'move', payload: { action: 'pass' } });
  assert.equal(lastOfType(idle.socket.sent, 'error').message, 'out_of_turn');
});

test('legal_move_changes_state', async () => {
  const game = createGame();
  const { a } = await startTwo(game);
  const playerId = game.currentPlayerId();
  const session = sessionOf(game, playerId);
  // **الطاولة فارغة في الثنائي:** أول قطعة تضع الطرفين، ولا تُنتظر من الخلط.
  const tile = { id: '0-4', a: 0, b: 4, pips: 4 };
  injectTile(game, playerId, tile);
  const handSize = game.game.hands[playerId].length;
  assert.deepEqual(game.game.ends, { left: null, right: null });
  await send(game, session, {
    type: 'move',
    payload: { action: 'play', tileId: tile.id },
  });
  assert.equal(game.game.hands[playerId].length, handSize - 1);
  assert.deepEqual(game.game.ends, { left: 0, right: 4 });
  assert.equal(game.game.chain.length, 1);
  assert.ok(lastEvent(a.socket.sent, 'tile_played'));
});

test('empty_table_accepts_any_tile_and_does_not_ask_for_side', async () => {
  const game = createGame();
  await startTwo(game);
  const playerId = game.currentPlayerId();
  const hand = game.game.hands[playerId];
  assert.ok(hand.every((tile) => playableSides(tile, game.game.ends).length === 1));
  const session = sessionOf(game, playerId);
  const tile = hand[0];
  await send(game, session, {
    type: 'move',
    payload: { action: 'play', tileId: tile.id, side: 'right' },
  });
  assert.deepEqual(game.game.ends, { left: tile.a, right: tile.b });
  assert.equal(game.currentPlayerId() === playerId, false);
});

test('side_is_required_when_both_ends_match', async () => {
  const game = createGame();
  const { a } = await startTwo(game);
  const playerId = game.currentPlayerId();
  // طرفان متساويان (٠-٠ على الطاولة): القطعة تُلعب على الجهتين.
  game.game.ends = { left: 0, right: 0 };
  game.game.chain = [{ id: '0-0', a: 0, b: 0, pips: 0 }];
  const tile = { id: '0-3', a: 0, b: 3, pips: 3 };
  injectTile(game, playerId, tile);
  const handSize = game.game.hands[playerId].length;
  await send(game, a.uid === playerId ? a : sessionOf(game, playerId), {
    type: 'move',
    payload: { action: 'play', tileId: tile.id },
  });
  assert.equal(
    lastOfType(sessionOf(game, playerId).socket.sent, 'error').message,
    'side_required',
  );
  assert.equal(game.game.hands[playerId].length, handSize);
});

test('illegal_move_is_rejected', async () => {
  const game = createGame();
  const { a } = await startTwo(game);
  const playerId = game.currentPlayerId();
  game.game.ends = { left: 6, right: 6 };
  game.game.hands[playerId] = [{ id: '1-2', a: 1, b: 2, pips: 3 }];
  await send(game, a, {
    type: 'move',
    payload: { action: 'play', tileId: '1-2', side: 'left' },
  });
  assert.equal(lastOfType(a.socket.sent, 'error').message, 'illegal_move');
});

test('round_can_finish', async () => {
  const game = createGame();
  const { a } = await startTwo(game);
  const playerId = game.currentPlayerId();
  setTable(game, 3, 3);
  const ends = game.game.ends;
  const tile = { id: `${ends.left}-0`, a: ends.left, b: 0, pips: ends.left };
  game.game.hands[playerId] = [tile];
  await send(game, a, {
    type: 'move',
    payload: { action: 'play', tileId: tile.id, side: 'left' },
  });
  const finished = lastEvent(a.socket.sent, 'round_finished');
  assert.ok(finished, 'يجب أن تُعلَن نهاية الجولة');
  assert.equal(finished.winnerId, playerId);
  assert.equal(finished.blocked, false);
  // الجولة التالية تبدأ فوراً بأيدٍ جديدة.
  assert.equal(game.game.hands[playerId].length, HAND_SIZE_TWO_PLAYERS);
  assert.equal(game.status, 'in_progress');
});

test('duplicate_move_is_rejected', async () => {
  const game = createGame();
  const { a } = await startTwo(game);
  const playerId = game.currentPlayerId();
  const tile = { id: '0-5', a: 0, b: 5, pips: 5 };
  injectTile(game, playerId, tile);
  const move = { type: 'move', payload: { action: 'play', tileId: tile.id, side: 'left' } };
  await send(game, a, move);
  const errorsBefore = a.socket.sent.filter((entry) => entry.type === 'error').length;
  await send(game, a, move);
  const errorsAfter = a.socket.sent.filter((entry) => entry.type === 'error').length;
  assert.ok(errorsAfter > errorsBefore, 'الحركة المكررة يجب أن تُرفض');
});

test('unknown_message_is_rejected', async () => {
  const game = createGame();
  const a = seat(game, 'u1', { owner: true });
  await send(game, a, { type: 'teleport' });
  assert.equal(lastOfType(a.socket.sent, 'error').message, 'unknown_message');
});

test('spectator_cannot_move', async () => {
  const game = createGame();
  await startTwo(game);
  const spectator = seat(game, 'watcher', { spectator: true });
  await send(game, spectator, { type: 'move', payload: { action: 'pass' } });
  assert.equal(
    lastOfType(spectator.socket.sent, 'error').message,
    'spectators_cannot_choose',
  );
});

test('draw_rules_allow_drawing_when_blocked', async () => {
  const game = createGame();
  await startTwo(game, { drawRules: true });
  const playerId = game.currentPlayerId();
  // يد بلا قطعة صالحة على ٠-٠، ومخزون غير فارغ.
  setTable(game, 0, 0);
  game.game.hands[playerId] = [{ id: '5-6', a: 5, b: 6, pips: 11 }];
  game.game.boneyard = [{ id: '0-4', a: 0, b: 4, pips: 4 }];
  await send(game, sessionOf(game, playerId), { type: 'move', payload: { action: 'draw' } });
  assert.equal(game.game.hands[playerId].length, 2);
  assert.equal(game.game.boneyard.length, 0);
});

test('draw_without_draw_rules_is_rejected', async () => {
  const game = createGame();
  const { a } = await startTwo(game, { drawRules: false });
  const playerId = game.currentPlayerId();
  setTable(game, 0, 0);
  game.game.hands[playerId] = [{ id: '5-6', a: 5, b: 6, pips: 11 }];
  await send(game, a, { type: 'move', payload: { action: 'draw' } });
  assert.equal(lastOfType(a.socket.sent, 'error').message, 'draw_not_allowed');
});

test('blocked_round_awards_lowest_hand', async () => {
  const game = createGame();
  await startTwo(game, { drawRules: false, blockScoring: true });
  const first = game.currentPlayerId();
  const second = game.players.map((p) => p.id).find((id) => id !== first);
  game.game.hands[first] = [{ id: '6-6', a: 6, b: 6, pips: 12 }];
  game.game.hands[second] = [{ id: '1-2', a: 1, b: 2, pips: 3 }];
  game.game.ends = { left: 0, right: 0 };
  game.game.passes = 0;
  const firstSession = sessionOf(game, first);
  await send(game, firstSession, { type: 'move', payload: { action: 'pass' } });
  await send(game, sessionOf(game, second), { type: 'move', payload: { action: 'pass' } });
  const finished = lastEvent(firstSession.socket.sent, 'round_finished');
  assert.ok(finished);
  assert.equal(finished.blocked, true);
  assert.equal(finished.winnerId, second);
  // نظام العقوبة: صاحب أقل يد ٠ ويُضاف على الآخر مجموع يده.
  assert.equal(finished.points, 12);
  assert.equal(finished.scored, true);
  assert.equal(finished.penalties[second], 0);
  assert.equal(finished.penalties[first], 12);
  assert.equal(game.game.scores[first], 12);
  assert.equal(game.game.scores[second], 0);
});

test('blocked_round_without_scoring_awards_nothing', async () => {
  const game = createGame();
  await startTwo(game, { drawRules: false, blockScoring: false });
  const first = game.currentPlayerId();
  const second = game.players.map((p) => p.id).find((id) => id !== first);
  game.game.hands[first] = [{ id: '6-6', a: 6, b: 6, pips: 12 }];
  game.game.hands[second] = [{ id: '1-2', a: 1, b: 2, pips: 3 }];
  game.game.ends = { left: 0, right: 0 };
  game.game.passes = 0;
  const firstSession = sessionOf(game, first);
  await send(game, firstSession, { type: 'move', payload: { action: 'pass' } });
  await send(game, sessionOf(game, second), { type: 'move', payload: { action: 'pass' } });
  const finished = lastEvent(firstSession.socket.sent, 'round_finished');
  assert.equal(finished.scored, false);
  assert.equal(finished.points, 0);
  assert.equal(game.game.scores[second], 0);
  assert.equal(game.game.scores[first], 0);
});

test('target_score_ends_match', async () => {
  // نظام العقوبة: من يبلغ الحدّ يخسر المباراة، والخصم يفوز.
  const game = createGame();
  const { a } = await startTwo(game, { targetScore: 10 });
  const playerId = game.currentPlayerId();
  setTable(game, 3, 3);
  const other = otherOf(game, playerId);
  game.game.scores[other] = 0;
  game.game.hands[other] = [{ id: '6-6', a: 6, b: 6, pips: 12 }];
  game.game.hands[playerId] = [{ id: '3-0', a: 3, b: 0, pips: 3 }];
  await send(game, a, {
    type: 'move',
    payload: { action: 'play', tileId: '3-0', side: 'left' },
  });
  assert.equal(game.status, 'finished');
  assert.equal(game.matchLoserId, other);
  assert.equal(game.matchWinnerId, playerId);
  const won = lastEvent(a.socket.sent, 'match_won');
  assert.ok(won);
  assert.equal(won.loserId, other);
  assert.equal(game.game.scores[playerId], 0);
  assert.equal(game.game.scores[other], 12);
});

// **عطل مقيس (بلاغ صاحب المشروع):** بعد إعلان النتيجة النهائية كان الخاسر
// يغادر الغرفة، فتمحو `dropSeat` اللوحة والنقاط من شاشة من بقي، وتبدو المباراة
// كأنها لم تبدأ: الأصوات تُسمع والنظام حسب كل شيء ثم تختفي الأرقام.
test('finished_result_survives_player_departure', async () => {
  const game = createGame();
  const { a } = await startTwo(game, { targetScore: 10 });
  const playerId = game.currentPlayerId();
  setTable(game, 3, 3);
  const other = otherOf(game, playerId);
  game.game.hands[other] = [{ id: '6-6', a: 6, b: 6, pips: 12 }];
  game.game.hands[playerId] = [{ id: '3-0', a: 3, b: 0, pips: 3 }];
  await send(game, a, {
    type: 'move',
    payload: { action: 'play', tileId: '3-0', side: 'left' },
  });
  assert.equal(game.status, 'finished');
  const loserScore = game.game.scores[other];
  assert.ok(loserScore >= 10);

  game.dropSeat(other);

  assert.equal(game.status, 'finished', 'مغادرة لاعب لا تُلغي نتيجة محسومة');
  assert.ok(game.game, 'اللوحة تبقى للقراءة بعد النهاية');
  assert.equal(game.game.scores[other], loserScore);
  assert.ok(game.game.roundResult, 'نتيجة الجولة الأخيرة تبقى في اللقطة');
  const snapshot = game.snapshotFor(playerId);
  assert.equal(snapshot.status, 'finished');
  assert.equal(snapshot.scores[other], loserScore);
  assert.equal(snapshot.winnerId, playerId);
  assert.equal(snapshot.loserId, other);
});

test('dropSeat_ends_running_match_when_seats_run_out', async () => {
  const game = createGame();
  await startTwo(game);
  const playerId = game.currentPlayerId();
  game.dropSeat(playerId);
  // **والاستثناء محصور بالمنتهية:** مباراة جارية بلا مقعدين لا تُترك معلّقة.
  assert.equal(game.status, 'waiting');
  assert.equal(game.game, null);
});

test('bot_plays_its_turn', async () => {  const game = createGame();
  const a = seat(game, 'u1', { owner: true });
  game.bots.push({ id: 'bot_1', displayName: 'بوت', difficulty: 'normal' });
  await send(game, a, {
    type: 'start_game',
    payload: { targetScore: 100, drawRules: true },
  });
  assert.equal(game.players.length, 2);
  assert.ok(game.players.some((player) => player.isBot));
  // يُشغّل أدوار البوتات حتى يعود الدور إلى بشري أو تنتهي الجولة.
  game.runBotTurns();
  const botId = game.players.find((player) => player.isBot).id;
  const botHand = game.game ? game.game.hands[botId] || [] : [];
  assert.ok(botHand.length <= HAND_SIZE_TWO_PLAYERS, 'البوت يلعب ولا يزيد يده');
});

test('snapshot_hand_is_personal', async () => {
  const game = createGame();
  const { a, b } = await startTwo(game);
  const snapshotA = lastOfType(a.socket.sent, 'snapshot');
  const snapshotB = lastOfType(b.socket.sent, 'snapshot');
  assert.equal(snapshotA.state.hand.length, HAND_SIZE_TWO_PLAYERS);
  assert.equal(snapshotB.state.hand.length, HAND_SIZE_TWO_PLAYERS);
  const idsA = snapshotA.state.hand.map((tile) => tile.id).sort().join(',');
  const idsB = snapshotB.state.hand.map((tile) => tile.id).sort().join(',');
  assert.notEqual(idsA, idsB, 'يد كل لاعب خاصة به');
  assert.equal(snapshotA.state.handCounts.u2, HAND_SIZE_TWO_PLAYERS);
});

// ── صلاحية البدء والاستبدال ────────────────────────────────────────────────

test('game_manager_can_start_game', async () => {
  // **مدير المباريات لا المالك:** الغرفة تمنح `canManageGame` لمن يُعيَّن
  // مديراً، ولو قرأ الخادم `isOwner` وحده لبقي زر البدء عند المالك فقط —
  // وهو ما يجعل المدير يضغط ولا يحدث شيء بلا سبب مفهوم.
  const game = createGame();
  const manager = seat(game, 'm1');
  manager.canManageGame = true;
  const other = seat(game, 'u2');
  await send(game, manager, { type: 'start_game', payload: { targetScore: 100 } });
  assert.ok(lastOfType(other.socket.sent, 'game_started'));
  assert.equal(game.status, 'in_progress');
  assert.equal(game.players.length, 2);
});

test('owner_can_replace_player', async () => {
  const game = createGame();
  const { a } = await startTwo(game);
  await send(game, a, {
    type: 'replace_player',
    payload: {
      outgoingPlayerId: 'u2',
      incomingPlayerId: 'u9',
      incomingPlayerName: 'لاعب جديد',
    },
  });
  const replaced = lastOfType(a.socket.sent, 'player_replaced');
  assert.ok(replaced, 'يجب أن يُعلَن الاستبدال');
  assert.equal(replaced.incomingPlayerId, 'u9');
  assert.ok(game.players.some((p) => p.id === 'u9'));
  assert.ok(!game.players.some((p) => p.id === 'u2'));
  // والاسم يتبع المقعد: اللاعب الجديد يُنادى باسمه لا باسم من حلّ محلّه.
  assert.equal(game.participantName('u9'), 'لاعب جديد');
});

test('replacement_inherits_authoritative_state', async () => {
  const game = createGame();
  const { a } = await startTwo(game);
  const inheritedHand = game.game.hands.u2.map((tile) => tile.id).sort().join(',');
  const inheritedScore = game.game.scores.u2;
  await send(game, a, {
    type: 'replace_player',
    payload: { outgoingPlayerId: 'u2', incomingPlayerId: 'u9', incomingPlayerName: 'بديل' },
  });
  // **اليد والنقاط والدور تنتقل كما هي** — لا تُعاد التوزيع: الاستبدال جلوسٌ
  // في مقعد قائم، ولو أُعيد التوزيع لصار تغييرُ لاعبٍ إعادةَ مباراة.
  assert.equal(game.game.hands.u9.map((tile) => tile.id).sort().join(','), inheritedHand);
  assert.equal(game.game.scores.u9, inheritedScore);
  assert.ok(game.game.order.includes('u9'));
  assert.ok(!game.game.order.includes('u2'));
  assert.equal(game.game.hands.u2, undefined);
});

test('replacement_rejects_spectator_or_active_member', async () => {
  const game = createGame();
  const { a } = await startTwo(game);
  // (١) المتفرّج لا مقعد له فلا يُستبدَل.
  await send(game, a, {
    type: 'replace_player',
    payload: { outgoingPlayerId: 'watcher', incomingPlayerId: 'u9' },
  });
  assert.equal(
    lastOfType(a.socket.sent, 'error').message,
    'replacement_target_not_player',
  );
  // (٢) ومن هو لاعب بالفعل لا يُجلَس في مقعد غيره.
  await send(game, a, {
    type: 'replace_player',
    payload: { outgoingPlayerId: 'u2', incomingPlayerId: 'u1' },
  });
  assert.equal(
    lastOfType(a.socket.sent, 'error').message,
    'replacement_incoming_is_player',
  );
  // (٣) والنقل إلى المقعد نفسه ليس نقلاً.
  await send(game, a, {
    type: 'replace_player',
    payload: { outgoingPlayerId: 'u2', incomingPlayerId: 'u2' },
  });
  assert.equal(lastOfType(a.socket.sent, 'error').message, 'invalid_replacement');
  // والحالة لم تتغيّر بأي من الثلاثة.
  assert.ok(game.players.some((p) => p.id === 'u2'));
  assert.ok(game.game.hands.u2);
});

test('replacement_rejects_unsafe_transition', async () => {
  const game = createGame();
  const { a } = await startTwo(game);
  game.status = 'finished';
  game.matchWinnerId = 'u1';
  await send(game, a, {
    type: 'replace_player',
    payload: { outgoingPlayerId: 'u2', incomingPlayerId: 'u9', incomingPlayerName: 'بديل' },
  });
  assert.equal(lastOfType(a.socket.sent, 'error').message, 'match_finished');
  assert.equal(game.status, 'finished');
  assert.equal(game.matchWinnerId, 'u1');
  assert.ok(!game.players.some((p) => p.id === 'u9'));
});

// ═══ نظام العقوبة وقرارات ٩ ديسمبر ═══════════════════════════════════════

/// يُنهي جولة بفوز [winner] بخروجه من قطعه وخصمه/خصومه بأيدٍ معلومة.
async function finishByEmptying(game, winner, hands) {
  setTable(game, 3, 3);
  for (const [id, hand] of Object.entries(hands)) game.game.hands[id] = hand;
  game.game.hands[winner] = [{ id: '3-0', a: 3, b: 0, pips: 3 }];
  game.game.turnIndex = game.game.order.indexOf(winner);
  await send(game, sessionOf(game, winner), {
    type: 'move',
    payload: { action: 'play', tileId: '3-0', side: 'left' },
  });
}

test('penalty_out_adds_loser_pips_and_winner_gets_zero', async () => {
  const game = createGame();
  await startTwo(game, { targetScore: 100 });
  const winner = game.currentPlayerId();
  const other = otherOf(game, winner);
  await finishByEmptying(game, winner, {
    [other]: [{ id: '4-5', a: 4, b: 5, pips: 9 }, { id: '1-1', a: 1, b: 1, pips: 2 }],
  });
  assert.equal(game.game.scores[winner], 0);
  assert.equal(game.game.scores[other], 11);
  assert.equal(game.status, 'in_progress');
  const finished = lastEvent(sessionOf(game, winner).socket.sent, 'round_finished');
  assert.equal(finished.penalties[other], 11);
  assert.equal(finished.penalties[winner], 0);
});

test('two_player_round_two_starts_with_previous_winner_and_empty_table', async () => {
  const game = createGame();
  await startTwo(game, { targetScore: 100 });
  const winner = game.currentPlayerId();
  const other = otherOf(game, winner);
  await finishByEmptying(game, winner, { [other]: [{ id: '4-5', a: 4, b: 5, pips: 9 }] });
  assert.equal(game.game.round, 2);
  assert.equal(game.currentPlayerId(), winner);
  assert.deepEqual(game.game.ends, { left: null, right: null });
  assert.equal(game.game.boneyard.length, 14);
  // وبعد جولة ثانية يفوز فيها الآخر يبدأ هو.
  await finishByEmptying(game, other, { [winner]: [{ id: '4-6', a: 4, b: 6, pips: 10 }] });
  assert.equal(game.game.round, 3);
  assert.equal(game.currentPlayerId(), other);
});

test('two_player_first_round_starter_is_random', async () => {
  const seen = new Set();
  for (const value of [0, 0.99]) {
    const game = createGame();
    game.rng = () => value;
    await startTwo(game);
    seen.add(game.currentPlayerId());
  }
  assert.equal(seen.size, 2, 'الرقم العشوائي يختار البادئ في الجولة الأولى');
});

test('limit_tie_between_two_players_plays_extra_round', async () => {
  const game = createGame();
  await startTwo(game, { targetScore: 10 });
  const winner = game.currentPlayerId();
  const other = otherOf(game, winner);
  game.game.scores[winner] = 10;
  game.game.scores[other] = 0;
  // الخصم يتلقى ١٠ فيتعادلان عند الحدّ بعشرة لكل منهما.
  await finishByEmptying(game, winner, {
    [other]: [{ id: '4-6', a: 4, b: 6, pips: 10 }],
  });
  assert.equal(game.status, 'in_progress', 'التعادل عند الحدّ جولة إضافية');
  assert.ok(lastEvent(sessionOf(game, winner).socket.sent, 'tie_round'));
  assert.equal(game.matchLoserId, '');
  // الجولة الإضافية: يفرغ الآخر يده فيخسر الأعلى (winner) المباراة.
  await finishByEmptying(game, other, {
    [winner]: [{ id: '1-2', a: 1, b: 2, pips: 3 }],
  });
  assert.equal(game.status, 'finished');
  assert.equal(game.matchLoserId, winner);
  assert.equal(game.matchWinnerId, other);
});

test('higher_score_loses_when_two_reach_limit_in_three_player', async () => {
  const game = createGame();
  await startThree(game, { targetScore: 20 });
  const ids = game.game.order.slice();
  const [w, x, y] = ids;
  game.game.scores[w] = 0;
  game.game.scores[x] = 15;
  game.game.scores[y] = 12;
  await finishByEmptying(game, w, {
    [x]: [{ id: '4-6', a: 4, b: 6, pips: 10 }],
    [y]: [{ id: '5-5', a: 5, b: 5, pips: 10 }],
  });
  // x: 25 و y: 22 كلاهما بلغ الحدّ؛ الأعلى x يخسر، والفائز أقلّهم (w).
  assert.equal(game.status, 'finished');
  assert.equal(game.matchLoserId, x);
  assert.equal(game.matchWinnerId, w);
});

test('three_player_first_to_limit_loses_and_lowest_wins', async () => {
  const game = createGame();
  await startThree(game, { targetScore: 20 });
  const [w, x, y] = game.game.order.slice();
  game.game.scores[w] = 3;
  game.game.scores[x] = 0;
  game.game.scores[y] = 10;
  await finishByEmptying(game, w, {
    [x]: [{ id: '1-1', a: 1, b: 1, pips: 2 }],
    [y]: [{ id: '5-6', a: 5, b: 6, pips: 11 }],
  });
  assert.equal(game.status, 'finished');
  assert.equal(game.matchLoserId, y);
  assert.equal(game.matchWinnerId, x, 'الفائز أقل نقاطاً (٢ مقابل ٣)');
});

test('three_player_lowest_tie_is_isolated_extra_round', async () => {
  const game = createGame();
  await startThree(game, { targetScore: 20 });
  const [w, x, y] = game.game.order.slice();
  game.game.scores[w] = 0;
  game.game.scores[x] = 0;
  game.game.scores[y] = 15;
  // w يفرغ، x يأخذ ٠ (يده فارغة المجموع) فيتعادل w و x عند ٠ وy يبلغ الحد.
  await finishByEmptying(game, w, {
    [x]: [{ id: '0-0', a: 0, b: 0, pips: 0 }],
    [y]: [{ id: '5-6', a: 5, b: 6, pips: 11 }],
  });
  assert.equal(game.game.scores[y], 26);
  assert.equal(game.status, 'in_progress', 'تعادل الأقل نقاطاً: جولة إضافية');
  const tie = lastEvent(sessionOf(game, w).socket.sent, 'tie_round');
  assert.equal(tie.reason, 'lowest_tie');
  assert.equal(matchModule.THREE_PLAYER_LOWEST_TIE_EXTRA_ROUND, true);
});

test('three_player_random_start_covers_zero_to_six_doubles', () => {
  const values = new Set();
  for (let i = 0; i < 7; i += 1) {
    const dealt = dealRound({
      playerIds: ['a', 'b', 'c'],
      settings: { startMethod: 'random' },
      rng: () => (i + 0.01) / 7,
    });
    assert.equal(dealt.startTile.a, dealt.startTile.b);
    values.add(dealt.startTile.a);
  }
  assert.deepEqual([...values].sort(), [0, 1, 2, 3, 4, 5, 6]);
  const zero = dealRound({ playerIds: ['a', 'b', 'c'], settings: { startMethod: 'zero' } });
  assert.equal(zero.startTile.id, '0-0');
});

test('failed_draw_with_empty_boneyard_changes_nothing_and_does_not_pass', async () => {
  const game = createGame();
  await startTwo(game, { drawRules: true });
  const playerId = game.currentPlayerId();
  const session = sessionOf(game, playerId);
  setTable(game, 0, 0);
  game.game.hands[playerId] = [{ id: '5-6', a: 5, b: 6, pips: 11 }];
  game.game.boneyard = [];
  const before = {
    turn: game.game.turnIndex,
    passes: game.game.passes,
    history: game.game.history.length,
    hand: game.game.hands[playerId].length,
  };
  const passedBefore = session.socket.sent.filter(
    (m) => m.type === 'event' && m.name === 'passed',
  ).length;
  await send(game, session, { type: 'move', payload: { action: 'draw' } });
  assert.equal(lastOfType(session.socket.sent, 'error').message, 'boneyard_empty');
  assert.equal(game.game.turnIndex, before.turn, 'الدور لا يتغيّر');
  assert.equal(game.game.passes, before.passes, 'لا تمرير تلقائي');
  assert.equal(game.game.history.length, before.history);
  assert.equal(game.game.hands[playerId].length, before.hand);
  const passedAfter = session.socket.sent.filter(
    (m) => m.type === 'event' && m.name === 'passed',
  ).length;
  assert.equal(passedAfter, passedBefore, 'لا يُبثّ حدث تمرير');
  // والتمرير أمر منفصل يصحّ بعده.
  await send(game, session, { type: 'move', payload: { action: 'pass' } });
  assert.equal(game.game.passes, 1);
});

test('drawn_tile_is_private_to_the_drawer', async () => {
  const game = createGame();
  await startTwo(game, { drawRules: true });
  const playerId = game.currentPlayerId();
  const session = sessionOf(game, playerId);
  const otherSession = sessionOf(game, otherOf(game, playerId));
  setTable(game, 0, 0);
  game.game.hands[playerId] = [{ id: '5-6', a: 5, b: 6, pips: 11 }];
  game.game.boneyard = [{ id: '2-4', a: 2, b: 4, pips: 6 }];
  await send(game, session, { type: 'move', payload: { action: 'draw' } });
  const mine = lastEvent(session.socket.sent, 'you_drew');
  assert.ok(mine);
  assert.equal(mine.tile.id, '2-4');
  assert.equal(lastEvent(otherSession.socket.sent, 'you_drew'), undefined);
  const publicEvent = lastEvent(otherSession.socket.sent, 'tile_drawn');
  assert.ok(publicEvent);
  assert.equal(publicEvent.tile, undefined, 'الحدث العلني لا يحمل القطعة');
});

test('three_player_pass_when_no_tile_and_no_draw', async () => {
  const game = createGame();
  await startThree(game, { drawRules: true });
  assert.equal(game.game.boneyard.length, 0);
  const playerId = game.currentPlayerId();
  game.game.hands[playerId] = [{ id: '5-6', a: 5, b: 6, pips: 11 }];
  setTable(game, 0, 0);
  const session = sessionOf(game, playerId);
  await send(game, session, { type: 'move', payload: { action: 'draw' } });
  assert.equal(lastOfType(session.socket.sent, 'error').message, 'boneyard_empty');
  await send(game, session, { type: 'move', payload: { action: 'pass' } });
  assert.equal(game.game.passes, 1);
});

test('block_scoring_on_gives_others_their_pips_and_off_gives_nothing', async () => {
  for (const blockScoring of [true, false]) {
    const game = createGame();
    await startTwo(game, { drawRules: false, blockScoring });
    const first = game.currentPlayerId();
    const second = otherOf(game, first);
    setTable(game, 0, 0);
    game.game.hands[first] = [{ id: '6-6', a: 6, b: 6, pips: 12 }];
    game.game.hands[second] = [{ id: '1-2', a: 1, b: 2, pips: 3 }];
    await send(game, sessionOf(game, first), { type: 'move', payload: { action: 'pass' } });
    await send(game, sessionOf(game, second), { type: 'move', payload: { action: 'pass' } });
    assert.equal(game.game.scores[first], blockScoring ? 12 : 0);
    assert.equal(game.game.scores[second], 0);
  }
});
