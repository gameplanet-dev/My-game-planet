#!/usr/bin/env node
// محاكاة قوة بوتات الدومينو: random / normal / hard — مباريات كاملة بنظام
// العقوبة (النقاط تُضاف على اللاعب ومن يبلغ الحدّ يخسر) بالقواعد نفسها
// (dealRound + blockedWinner من match.js) وبمعلومات علنية فقط للبوتات.
// الاستعمال: node tool/simulate_domino_bots.mjs [--matches 100] [--target 100]
//   [--seed 1] [--draw] [--three]
import { blockedWinner, dealRound, pipTotal, playableSides, nextEndValue } from '../src/imported_games/domino/match.js';
import { chooseBotMove, legalMoves } from '../src/imported_games/domino/bot_strategy.js';

function mulberry32(a) {
  return () => {
    a |= 0; a = (a + 0x6d2b79f5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

function randomMove(hand, ends, drawRules, boneyardCount, rng) {
  const moves = legalMoves(hand, ends);
  if (!moves.length) return drawRules && boneyardCount > 0 ? { action: 'draw' } : { action: 'pass' };
  const m = moves[Math.floor(rng() * moves.length)];
  return { action: 'play', tileId: m.tile.id, side: m.side };
}

export function playRound({ ids, levels, settings, rng, shift, scores = null, limit = 0 }) {
  const order = ids.map((_, i) => ids[(i + shift) % ids.length]);
  const dealt = dealRound({ playerIds: order, settings, rng });
  const g = { order, turn: 0, hands: dealt.hands, boneyard: dealt.boneyard, ends: { ...dealt.ends },
    chain: dealt.startTile ? [dealt.startTile] : [], passes: 0, history: [] };
  for (let guard = 0; guard < 500; guard += 1) {
    const pid = g.order[g.turn];
    const level = levels[pid];
    const ctxBase = {
      myId: pid, order: g.order, hand: g.hands[pid], ends: { ...g.ends }, chain: g.chain,
      opponents: g.order.filter((i) => i !== pid).map((i) => ({ id: i, count: g.hands[i].length })),
      boneyardCount: g.boneyard.length, history: g.history, passes: g.passes,
      drawRules: settings.drawRules, blockScoring: settings.blockScoring, rng,
      scores: scores ? { ...scores } : null, limit,
    };
    const d = level === 'random'
      ? randomMove(g.hands[pid], g.ends, settings.drawRules, g.boneyard.length, rng)
      : chooseBotMove({ ...ctxBase, difficulty: level });
    if (d.action === 'play') {
      const tile = g.hands[pid].find((t) => t.id === d.tileId);
      if (!tile || !playableSides(tile, g.ends).includes(d.side)) throw new Error(`illegal bot move ${JSON.stringify(d)} by ${level}`);
      g.hands[pid] = g.hands[pid].filter((t) => t !== tile);
      if (g.ends.left === null && g.ends.right === null) {
        g.ends = { left: tile.a, right: tile.b };
      } else {
        g.ends = d.side === 'left'
          ? { left: nextEndValue(g.ends.left, tile), right: g.ends.right }
          : { left: g.ends.left, right: nextEndValue(g.ends.right, tile) };
      }
      g.chain.push({ ...tile, side: d.side });
      g.passes = 0;
      g.history.push({ t: 'play', p: pid, tileId: tile.id, side: d.side });
      if (!g.hands[pid].length) {
        const penalties = Object.fromEntries(g.order.map((i) => [i, i === pid ? 0 : pipTotal(g.hands[i])]));
        return { winner: pid, penalties };
      }
    } else if (d.action === 'draw') {
      if (!settings.drawRules || !g.boneyard.length || legalMoves(g.hands[pid], g.ends).length) throw new Error('illegal draw');
      g.history.push({ t: 'draw', p: pid, ends: { ...g.ends } });
      g.hands[pid].push(g.boneyard.shift());
      continue;
    } else {
      if (legalMoves(g.hands[pid], g.ends).length || (settings.drawRules && g.boneyard.length)) throw new Error('illegal pass');
      g.history.push({ t: 'pass', p: pid, ends: { ...g.ends } });
      g.passes += 1;
      if (g.passes >= g.order.length) {
        const w = blockedWinner({ hands: g.hands, order: g.order });
        const penalties = Object.fromEntries(g.order.map((i) => [i, settings.blockScoring && i !== w ? pipTotal(g.hands[i]) : 0]));
        return { winner: w, penalties, blocked: true };
      }
    }
    g.turn = (g.turn + 1) % g.order.length;
  }
  throw new Error('round did not end');
}

/// مباراة كاملة بنظام العقوبة. يعيد `winner` (الفائز بالمباراة) و`loser`.
/// الثنائي: الجولة الأولى يبدأها الأول، وبعدها فائز الجولة السابقة؛
/// الثلاثي: البداية تدور. تعادل الحدّ أو أقلّ نقاط يعني جولة إضافية.
export function playMatch({ levels, target, settings, rng }) {
  const ids = Object.keys(levels);
  const scores = Object.fromEntries(ids.map((i) => [i, 0]));
  let round = 0;
  let starter = 0;
  const roundWins = Object.fromEntries(ids.map((i) => [i, 0]));
  while (round < 400) {
    const shift = ids.length === 2 ? starter : round % ids.length;
    const r = playRound({ ids, levels, settings, rng, shift, scores, limit: target });
    round += 1;
    roundWins[r.winner] += 1;
    for (const id of ids) scores[id] += r.penalties[id] || 0;
    if (ids.length === 2) starter = ids.indexOf(r.winner);
    const reached = ids.filter((id) => scores[id] >= target);
    if (!reached.length) continue;
    const top = Math.max(...reached.map((id) => scores[id]));
    const losers = reached.filter((id) => scores[id] === top);
    if (losers.length > 1) continue;
    const loser = losers[0];
    const others = ids.filter((id) => id !== loser);
    const low = Math.min(...others.map((id) => scores[id]));
    const lowest = others.filter((id) => scores[id] === low);
    if (lowest.length > 1) continue;
    return { winner: lowest[0], loser, roundWins, rounds: round, scores };
  }
  return { winner: ids[0], loser: '', roundWins, rounds: round, scores };
}

function wilson(w, n) {
  const z = 1.96, p = w / n;
  const d = 1 + z * z / n;
  const c = p + z * z / (2 * n);
  const m = z * Math.sqrt(p * (1 - p) / n + z * z / (4 * n * n));
  return [((c - m) / d) * 100, ((c + m) / d) * 100];
}

function main() {
  const args = process.argv.slice(2);
  const get = (k, d) => { const i = args.indexOf(k); return i >= 0 ? Number(args[i + 1]) : d; };
  const matches = get('--matches', 100);
  const target = get('--target', 100);
  const seed = get('--seed', 1);
  const settings = { drawRules: args.includes('--draw'), blockScoring: true, startMethod: 'zero' };
  const three = args.includes('--three');
  const pairs = [['hard', 'random'], ['hard', 'normal'], ['normal', 'random']];
  console.log(`matches=${matches} target=${target} draw=${settings.drawRules} players=${three ? 3 : 2} seed=${seed}`);
  for (const [a, b] of pairs) {
    const rng = mulberry32(seed);
    let wins = 0, roundsA = 0, roundsB = 0;
    const t0 = Date.now();
    for (let m = 0; m < matches; m += 1) {
      const swap = m % 2 === 1;
      const levels = three
        ? (swap ? { p1: b, p2: b, p3: a } : { p1: a, p2: b, p3: b })
        : (swap ? { p1: b, p2: a } : { p1: a, p2: b });
      const r = playMatch({ levels, target, settings, rng });
      const aId = Object.keys(levels).find((id) => levels[id] === a);
      if (r.winner === aId) wins += 1;
      roundsA += r.roundWins[aId];
      roundsB += Object.entries(r.roundWins).filter(([id]) => id !== aId).reduce((s, [, v]) => s + v, 0);
    }
    const [lo, hi] = wilson(wins, matches);
    console.log(`${a} vs ${b}: ${a} wins ${wins}/${matches} = ${(wins / matches * 100).toFixed(1)}% (95% CI ${lo.toFixed(1)}-${hi.toFixed(1)}), round wins ${roundsA}:${roundsB}, ${((Date.now() - t0) / 1000).toFixed(1)}s`);
  }
}
if (process.argv[1] && process.argv[1].endsWith('simulate_domino_bots.mjs')) main();
