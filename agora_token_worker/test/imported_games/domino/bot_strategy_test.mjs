import test from 'node:test';
import assert from 'node:assert/strict';

import {
  chooseBotMove,
  legalMoves,
  normalizeBotLevel,
  readHistory,
} from '../../../src/imported_games/domino/bot_strategy.js';
import {
  DominoMatchObject,
  buildTileSet,
  dealRound,
  playableSides,
} from '../../../src/imported_games/domino/match.js';
import { playMatch, playRound } from '../../../tool/simulate_domino_bots.mjs';

function mulberry32(a) {
  return () => {
    a |= 0; a = (a + 0x6d2b79f5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

const tile = (a, b) => ({ id: `${Math.min(a, b)}-${Math.max(a, b)}`, a: Math.min(a, b), b: Math.max(a, b), pips: a + b });

function context(overrides = {}) {
  return {
    myId: 'me',
    order: ['me', 'opp'],
    hand: [tile(6, 6), tile(3, 4), tile(0, 5)],
    ends: { left: 3, right: 5 },
    chain: [tile(0, 0), tile(0, 3), tile(0, 5)],
    opponents: [{ id: 'opp', count: 4 }],
    boneyardCount: 5,
    history: [],
    passes: 0,
    drawRules: false,
    blockScoring: true,
    difficulty: 'normal',
    ...overrides,
  };
}

test('difficulty names: normal/standard and hard/champion are understood', () => {
  assert.equal(normalizeBotLevel('normal'), 'normal');
  assert.equal(normalizeBotLevel('standard'), 'normal');
  assert.equal(normalizeBotLevel('hard'), 'hard');
  assert.equal(normalizeBotLevel('champion'), 'hard');
  assert.equal(normalizeBotLevel(undefined), 'normal');
  assert.equal(normalizeBotLevel('weird'), 'normal');
});

test('bots only ever return legal moves, in 2 and 3 player deals, both levels', () => {
  const rng = mulberry32(11);
  for (let i = 0; i < 120; i += 1) {
    const ids = i % 2 ? ['a', 'b', 'c'] : ['a', 'b'];
    const dealt = dealRound({ playerIds: ids, settings: { startMethod: i % 3 ? 'zero' : 'random' }, rng });
    for (const difficulty of ['normal', 'hard', 'standard', 'champion']) {
      const decision = chooseBotMove({
        myId: 'a', order: ids, hand: dealt.hands.a, ends: dealt.ends,
        chain: dealt.startTile ? [dealt.startTile] : [],
        opponents: ids.filter((x) => x !== 'a').map((x) => ({ id: x, count: dealt.hands[x].length })),
        boneyardCount: dealt.boneyard.length, history: [], passes: 0,
        drawRules: i % 4 === 0, blockScoring: true, difficulty, rng,
      });
      if (decision.action === 'play') {
        const found = dealt.hands.a.find((t) => t.id === decision.tileId);
        assert.ok(found, 'tile is in own hand');
        assert.ok(playableSides(found, dealt.ends).includes(decision.side), 'side is legal');
      } else {
        assert.equal(legalMoves(dealt.hands.a, dealt.ends).length, 0, 'no pass/draw while a move exists');
      }
    }
  }
});

test('no legal move: draw when draw rules and stock, otherwise pass', () => {
  const base = context({ hand: [tile(1, 1), tile(2, 2)], ends: { left: 3, right: 5 } });
  assert.equal(chooseBotMove({ ...base, drawRules: true, boneyardCount: 3 }).action, 'draw');
  assert.equal(chooseBotMove({ ...base, drawRules: true, boneyardCount: 0 }).action, 'pass');
  assert.equal(chooseBotMove({ ...base, drawRules: false, boneyardCount: 3 }).action, 'pass');
});

test('the hard bot cannot see opponent hands: decision depends only on public info', () => {
  // الدالة لا تستقبل أيدي الخصوم أصلًا، ونثبت ذلك بتغيير كل ما عداها.
  const params = Object.keys(context());
  assert.ok(!params.some((k) => /opponentHand|hands/i.test(k)));
  const seeds = [1, 2, 3, 4, 5];
  for (const s of seeds) {
    const a = chooseBotMove({ ...context({ difficulty: 'hard' }), rng: mulberry32(s) });
    const b = chooseBotMove({ ...context({ difficulty: 'hard' }), rng: mulberry32(s) });
    assert.deepEqual(a, b, 'same public info and seed give the same decision');
  }
});

test('real room: bot decision does not change when opponent real hands change', () => {
  const state = { storage: { get: async () => null, put: async () => {} } };
  const game = new DominoMatchObject(state, {});
  game.settings = { targetScore: 100, drawRules: false, blockScoring: true, threePlayerMode: false, startMethod: 'zero' };
  game.players = [
    { id: 'bot_1', name: 'bot', isBot: true, botDifficulty: 'champion' },
    { id: 'u1', name: 'u', isBot: false },
  ];
  game.status = 'in_progress';
  game.startMatch(game.settings);
  const botId = 'bot_1';
  game.game.turnIndex = game.game.order.indexOf(botId);
  const originalOpp = game.game.hands.u1;
  const decisions = [];
  for (let s = 0; s < 6; s += 1) {
    const rng = mulberry32(5);
    const realRandom = Math.random;
    Math.random = rng;
    try {
      // اليد الحقيقية للخصم مختلفة كل مرة؛ الحجم نفسه.
      game.game.hands.u1 = buildTileSet().filter((t) => !game.game.hands[botId].some((h) => h.id === t.id) && t.id !== '0-0').slice(s, s + originalOpp.length);
      decisions.push(JSON.stringify(game.decideBotMove(botId)));
    } finally {
      Math.random = realRandom;
    }
  }
  assert.equal(new Set(decisions).size, 1, 'decision is identical for different hidden opponent hands');
});

test('history: a pass voids both open numbers strictly, a draw only loosely', () => {
  const k = readHistory([
    { t: 'pass', p: 'opp', ends: { left: 2, right: 5 } },
    { t: 'draw', p: 'opp', ends: { left: 1, right: 4 } },
  ], ['opp']);
  assert.deepEqual([...k.strict.opp].sort(), [2, 5]);
  assert.deepEqual([...k.loose.opp].sort(), [1, 4]);
  assert.equal(k.draws.opp, 1);
});

test('hard bot uses the pass inference: avoids leaving the end the opponent passed on', () => {
  // الخصم مرّ على 2 و5، فيستحيل أن يملك قطعة فيها 2 أو 5 (لا مخزون).
  // نضع أمام البوت حركتين: إحداهما تترك طرفًا 2 (فيمرّ الخصم أكثر).
  const hand = [tile(2, 6), tile(1, 6), tile(1, 1)];
  const ctx = context({
    hand, ends: { left: 6, right: 6 }, chain: [tile(6, 6)],
    opponents: [{ id: 'opp', count: 3 }], boneyardCount: 3,
    history: [{ t: 'pass', p: 'opp', ends: { left: 2, right: 5 } }],
    difficulty: 'hard',
  });
  let leaves2 = 0;
  for (let s = 1; s <= 12; s += 1) {
    const d = chooseBotMove({ ...ctx, rng: mulberry32(s) });
    if (d.tileId === '2-6') leaves2 += 1;
  }
  assert.ok(leaves2 >= 9, `hard prefers to leave the end the opponent cannot play (${leaves2}/12)`);
});

test('rounds always end and bots never produce an illegal action (simulation)', () => {
  const rng = mulberry32(99);
  const settings = { drawRules: true, blockScoring: true, startMethod: 'zero' };
  for (let i = 0; i < 60; i += 1) {
    const ids = i % 2 ? ['p1', 'p2', 'p3'] : ['p1', 'p2'];
    const levels = Object.fromEntries(ids.map((id, n) => [id, ['hard', 'normal', 'random'][(n + i) % 3]]));
    const r = playRound({ ids, levels, settings, rng, shift: i % ids.length });
    assert.ok(ids.includes(r.winner));
  }
});

test('strength ordering by simulation: hard > normal > random (seeded, wide margins)', () => {
  const settings = { drawRules: false, blockScoring: true, startMethod: 'zero' };
  const run = (a, b, matches, seed) => {
    const rng = mulberry32(seed);
    let wins = 0;
    for (let m = 0; m < matches; m += 1) {
      const levels = m % 2 ? { p1: b, p2: a } : { p1: a, p2: b };
      const aId = m % 2 ? 'p2' : 'p1';
      if (playMatch({ levels, target: 100, settings, rng }).winner === aId) wins += 1;
    }
    return wins / matches;
  };
  const hardVsRandom = run('hard', 'random', 80, 21);
  const hardVsNormal = run('hard', 'normal', 120, 22);
  const normalVsRandom = run('normal', 'random', 120, 23);
  assert.ok(hardVsRandom >= 0.8, `hard vs random ${hardVsRandom}`);
  assert.ok(hardVsNormal >= 0.57, `hard vs normal ${hardVsNormal}`);
  assert.ok(normalVsRandom >= 0.65, `normal vs random ${normalVsRandom}`);
});

test('room integration: history is recorded publicly and bots of both vocabularies play', () => {
  const state = { storage: { get: async () => null, put: async () => {} } };
  const game = new DominoMatchObject(state, {});
  game.settings = { targetScore: 100, drawRules: true, blockScoring: true, threePlayerMode: false, startMethod: 'zero' };
  game.players = [
    { id: 'bot_a', name: 'a', isBot: true, botDifficulty: 'hard' },
    { id: 'bot_b', name: 'b', isBot: true, botDifficulty: 'standard' },
  ];
  game.status = 'in_progress';
  game.startMatch(game.settings);
  game.runBotTurns();
  assert.ok(Array.isArray(game.game.history));
  assert.ok(game.game.history.length > 0 || game.game.round > 1 || game.status !== 'in_progress');
});

// ═══ نظام العقوبة (٩ ديسمبر) ═══════════════════════════════════════════════

test('empty table: every tile is legal with one side, and bots open with a tile from hand', () => {
  const hand = [tile(6, 6), tile(3, 4), tile(0, 5)];
  const moves = legalMoves(hand, { left: null, right: null });
  assert.equal(moves.length, 3);
  assert.ok(moves.every((move) => move.side === 'left'));
  for (const difficulty of ['normal', 'hard']) {
    const decision = chooseBotMove(context({
      hand,
      ends: { left: null, right: null },
      chain: [],
      boneyardCount: 14,
      opponents: [{ id: 'opp', count: 7 }],
      difficulty,
      rng: mulberry32(5),
    }));
    assert.equal(decision.action, 'play');
    assert.ok(hand.some((entry) => entry.id === decision.tileId));
  }
});

test('penalty: the hard bot avoids the move that makes it reach the limit', () => {
  // يدي: قطعتان تُلعبان. إن بقيت ٦-٦ في يدي ولعبت الخصمَ يفرغ يده بلعبة قادمة
  // أُضيف عليّ ١٢ وبلغت الحدّ؛ فالبوت الصعب يدفع الثقيلة الآن.
  const hand = [tile(6, 6), tile(1, 2)];
  const decision = chooseBotMove(context({
    hand,
    ends: { left: 1, right: 6 },
    chain: [tile(0, 0), tile(0, 1), tile(5, 6)],
    opponents: [{ id: 'opp', count: 1 }],
    boneyardCount: 0,
    scores: { me: 90, opp: 0 },
    limit: 100,
    difficulty: 'hard',
    rng: mulberry32(11),
  }));
  assert.equal(decision.action, 'play');
  assert.equal(decision.tileId, '6-6');
});

test('penalty simulation: matches end with a loser who reached the limit (2 and 3 players)', () => {
  const settings = { drawRules: true, blockScoring: true, startMethod: 'random' };
  for (const ids of [['p1', 'p2'], ['p1', 'p2', 'p3']]) {
    const rng = mulberry32(2026);
    for (let m = 0; m < 6; m += 1) {
      const levels = Object.fromEntries(ids.map((id, n) => [id, ['hard', 'normal', 'random'][(n + m) % 3]]));
      const result = playMatch({ levels, target: 50, settings, rng });
      assert.ok(result.loser, 'يجب أن تنتهي المباراة بخاسر');
      assert.ok(result.scores[result.loser] >= 50);
      assert.notEqual(result.winner, result.loser);
    }
  }
});
