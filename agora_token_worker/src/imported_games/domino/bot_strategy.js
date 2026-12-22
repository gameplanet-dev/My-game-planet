// ═══════════════════════════════════════════════════════════════════════════
// عقل بوت الدومينو — دوال نقية بلا Durable Object ولا مقبس ولا ساعة.
//
// **قاعدة لا تُكسر: البوت لا يرى أيدي الخصوم أبدًا.** الدالة العامة
// `chooseBotMove` لا تستقبل إلا ما يراه لاعب بشري على الطاولة:
//   • يده هو،
//   • القطع الملعوبة على الطاولة (السلسلة)،
//   • عدد قطع كل خصم وعدد قطع المخزون،
//   • سجلّ علني بالمرور والسحب (من مرّ أو سحب وكان الطرفان كذا).
// لا توجد معاملات لأيدي الخصوم، فيستحيل أن يتسرب إليها شيء. واختبار مباشر
// يغيّر أيدي الخصوم الحقيقية ويثبت أن القرار لا يتغير.
//
// المستويان:
//   • normal (وكذلك standard): لا يلعب عشوائيًا. يتتبع القطع الملعوبة، ويقدّر
//     ما بقي مجهولًا، ويلاحظ من مرّ على رقم، ويقيّم كل حركة بتقدير سريع
//     بعمق واحد. وأحيانًا «يخمّن» فيختار ثاني أفضل حركة كما يفعل لاعب عادي.
//   • hard (وكذلك champion): يحسب حتى نهاية الجولة. يأخذ عيّنات من أيدي
//     الخصوم المحتملة المتسقة مع كل ما شوهد (القطع الملعوبة، المرور، السحب)،
//     ويجرّب كل حركة قانونية في كل عالم محتمل حتى نهاية الجولة، وفي النهاية
//     (المخزون فارغ وقطع قليلة) يحلّ اللعبة بحثًا كاملًا ألفا-بيتا. فيحجب
//     الخصم ويحسب عيون النهاية ويتجنب فتح ما مرّ عليه الخصم.
// ═══════════════════════════════════════════════════════════════════════════

/// يطبّع اسم الصعوبة: النظام المشترك يستعمل `normal`/`hard` في الغرفة و
/// `standard`/`champion` في كتالوج الأسماء. كلاهما مفهوم.
export function normalizeBotLevel(value) {
  return value === 'hard' || value === 'champion' ? 'hard' : 'normal';
}

const ALL_TILES = (() => {
  const tiles = [];
  for (let a = 0; a <= 6; a += 1) {
    for (let b = a; b <= 6; b += 1) tiles.push({ id: `${a}-${b}`, a, b, pips: a + b });
  }
  return tiles;
})();

function pipsOf(hand) {
  let sum = 0;
  for (const tile of hand) sum += tile.pips;
  return sum;
}

/// الحركات القانونية. حين يتساوى الطرفان تُعاد جهة واحدة لأن الجهتين متكافئتان.
export function legalMoves(hand, ends) {
  const moves = [];
  if (!ends) return moves;
  // الطاولة الفارغة (الثنائي): أي قطعة تُلعب، بجهة واحدة.
  if (ends.left === null && ends.right === null) {
    for (const tile of hand) moves.push({ tile, side: 'left' });
    return moves;
  }
  if (ends.left === null || ends.right === null) return moves;
  for (const tile of hand) {
    const leftOk = ends.left === tile.a || ends.left === tile.b;
    const rightOk = ends.right === tile.a || ends.right === tile.b;
    if (leftOk) moves.push({ tile, side: 'left' });
    if (rightOk && !(leftOk && ends.left === ends.right)) {
      moves.push({ tile, side: 'right' });
    }
  }
  return moves;
}

function endAfter(end, tile) {
  return end === tile.a ? tile.b : tile.a;
}

function newEnds(ends, move) {
  if (ends.left === null && ends.right === null) {
    return { left: move.tile.a, right: move.tile.b };
  }
  return move.side === 'left'
    ? { left: endAfter(ends.left, move.tile), right: ends.right }
    : { left: ends.left, right: endAfter(ends.right, move.tile) };
}

// ── المعرفة العلنية ───────────────────────────────────────────────────────

/// يبني ما يعرفه اللاعب عن الخصوم من السجل العلني فقط.
/// `strict[p]`: أرقام لا يملكها p الآن يقينًا (مرّ ولا مخزون).
/// `loose[p]`: أرقام لم يملكها حين سحب، وقد يكون سحب قطعة تحملها بعد ذلك.
/// `draws[p]`: عدد سحباته (يحدّ ما قد يحمله من الأرقام المحذوفة «الرخوة»).
export function readHistory(history, playerIds) {
  const knowledge = { strict: {}, loose: {}, draws: {} };
  for (const id of playerIds) {
    knowledge.strict[id] = new Set();
    knowledge.loose[id] = new Set();
    knowledge.draws[id] = 0;
  }
  for (const entry of history || []) {
    if (!entry || !knowledge.strict[entry.p] || !entry.ends) continue;
    if (entry.t === 'pass') {
      knowledge.strict[entry.p].add(entry.ends.left);
      knowledge.strict[entry.p].add(entry.ends.right);
    } else if (entry.t === 'draw') {
      knowledge.loose[entry.p].add(entry.ends.left);
      knowledge.loose[entry.p].add(entry.ends.right);
      knowledge.draws[entry.p] += 1;
    }
  }
  return knowledge;
}

function unseenTiles(chain, hand) {
  const seen = new Set();
  for (const tile of chain || []) seen.add(tile.id);
  for (const tile of hand || []) seen.add(tile.id);
  return ALL_TILES.filter((tile) => !seen.has(tile.id));
}

function shuffle(list, rng) {
  const copy = list.slice();
  for (let i = copy.length - 1; i > 0; i -= 1) {
    const j = Math.floor(rng() * (i + 1));
    const t = copy[i];
    copy[i] = copy[j];
    copy[j] = t;
  }
  return copy;
}

function touches(tile, set) {
  return set.has(tile.a) || set.has(tile.b);
}

/// عالم محتمل: يوزّع المجهول على الخصوم والمخزون بما يتسق مع المعرفة العلنية.
/// يعيد `null` إن لم ينجح التوزيع بعد محاولات (فيُخفَّف الشرط).
function sampleWorld({ unseen, opponents, boneyardCount, knowledge }, rng, level) {
  const caps = {};
  for (const opp of opponents) caps[opp.id] = opp.count;
  const order = shuffle(unseen, rng);
  const eligible = (tile) => {
    const list = [];
    for (const opp of opponents) {
      if (level >= 1 && touches(tile, knowledge.strict[opp.id])) continue;
      list.push(opp.id);
    }
    return list;
  };
  const scored = order.map((tile, index) => ({ tile, index, holders: eligible(tile) }));
  scored.sort((x, y) => x.holders.length - y.holders.length || x.index - y.index);
  const hands = {};
  for (const opp of opponents) hands[opp.id] = [];
  const left = { ...caps };
  let boneyardLeft = boneyardCount;
  const boneyard = [];
  for (const entry of scored) {
    const open = entry.holders.filter((id) => left[id] > 0);
    // يُفضَّل الخصم الأكثر حاجة، ثم عشوائيًا، والمخزون إن بقيت له سعة.
    const options = [...open];
    if (boneyardLeft > 0) options.push('__boneyard__');
    if (!options.length) return null;
    const pick = options[Math.floor(rng() * options.length)];
    if (pick === '__boneyard__') {
      boneyard.push(entry.tile);
      boneyardLeft -= 1;
    } else {
      hands[pick].push(entry.tile);
      left[pick] -= 1;
    }
  }
  if (level >= 2) {
    for (const opp of opponents) {
      const loose = knowledge.loose[opp.id];
      if (!loose.size) continue;
      const allowance = knowledge.draws[opp.id];
      let count = 0;
      for (const tile of hands[opp.id]) if (touches(tile, loose)) count += 1;
      if (count > allowance) return null;
    }
  }
  return { hands, boneyard: shuffle(boneyard, rng) };
}

function sampleWorlds(context, count, rng) {
  const worlds = [];
  let attempts = 0;
  // المستوى ٢ = كل القيود، ثم نُخفّف إن تعذّر التوزيع.
  const levels = [2, 1, 0];
  let levelIndex = 0;
  let failures = 0;
  while (worlds.length < count && attempts < count * 40) {
    attempts += 1;
    const world = sampleWorld(context, rng, levels[levelIndex]);
    if (world) {
      worlds.push(world);
      failures = 0;
    } else {
      failures += 1;
      if (failures > 25 && levelIndex < levels.length - 1) {
        levelIndex += 1;
        failures = 0;
      }
    }
  }
  return worlds;
}

// ── محاكاة الجولة ─────────────────────────────────────────────────────────

function buildState(context, world) {
  const hands = { [context.myId]: context.hand.slice() };
  for (const opp of context.opponents) hands[opp.id] = world.hands[opp.id].slice();
  return {
    order: context.order,
    turn: context.order.indexOf(context.myId),
    hands,
    boneyard: world.boneyard.slice(),
    ends: { left: context.ends.left, right: context.ends.right },
    passes: context.passes || 0,
    drawRules: context.drawRules,
    blockScoring: context.blockScoring,
    scores: context.scores || null,
    limit: Number(context.limit) || 0,
  };
}

function cloneState(state) {
  const hands = {};
  for (const id of state.order) hands[id] = state.hands[id].slice();
  return {
    order: state.order,
    turn: state.turn,
    hands,
    boneyard: state.boneyard.slice(),
    ends: { left: state.ends.left, right: state.ends.right },
    passes: state.passes,
    drawRules: state.drawRules,
    blockScoring: state.blockScoring,
    scores: state.scores,
    limit: state.limit,
  };
}

function blockedWinnerOf(state) {
  let best = null;
  for (const id of state.order) {
    const hand = state.hands[id];
    const cand = { id, pips: pipsOf(hand), count: hand.length };
    if (!best || cand.pips < best.pips || (cand.pips === best.pips && cand.count < best.count)) {
      best = cand;
    }
  }
  return best.id;
}

/// منفعة `me` عند نهاية الجولة في نظام العقوبة: **النقاط تُضاف على اللاعب**،
/// فالمنفعة = متوسط ما يُضاف على الخصوم − ما يُضاف عليّ. ومن يبلغ حدّ
/// الخسارة يخسر المباراة، فيُثقَل ذلك بقيمة كبيرة حتى يتجنّبه البوت.
function terminalUtility(state, me, winnerId, blocked) {
  const n = state.order.length;
  const counts = !blocked || state.blockScoring;
  const penalty = {};
  for (const id of state.order) {
    penalty[id] = counts && id !== winnerId ? pipsOf(state.hands[id]) : 0;
  }
  let others = 0;
  for (const id of state.order) if (id !== me) others += penalty[id];
  let value = others / (n - 1) - penalty[me];
  if (state.limit > 0 && state.scores) {
    const mine = (state.scores[me] || 0) + penalty[me];
    if (mine >= state.limit) {
      value -= 500;
    } else if (
      state.order.some(
        (id) => id !== me && (state.scores[id] || 0) + penalty[id] >= state.limit,
      )
    ) {
      value += 500;
    }
  }
  return value;
}

function applyMoveInPlace(state, pid, move) {
  const hand = state.hands[pid];
  const index = hand.indexOf(move.tile);
  hand.splice(index, 1);
  state.ends = newEnds(state.ends, move);
  state.passes = 0;
}

function heavyScore(move) {
  return move.tile.pips + (move.tile.a === move.tile.b ? 1 : 0);
}

/// سياسة اللعب الافتراضية داخل المحاكاة: الأثقل أولًا مع كسر التعادل عشوائيًا.
function rolloutPolicy(state, pid, moves, rng) {
  let best = null;
  let bestScore = -1;
  for (const move of moves) {
    const score = heavyScore(move) + rng() * 0.5;
    if (score > bestScore) {
      bestScore = score;
      best = move;
    }
  }
  return best;
}

function playOut(state, me, rng) {
  const n = state.order.length;
  for (let guard = 0; guard < 400; guard += 1) {
    const pid = state.order[state.turn];
    const moves = legalMoves(state.hands[pid], state.ends);
    if (moves.length) {
      const move = rolloutPolicy(state, pid, moves, rng);
      applyMoveInPlace(state, pid, move);
      if (!state.hands[pid].length) return terminalUtility(state, me, pid, false);
    } else if (state.drawRules && state.boneyard.length) {
      state.hands[pid].push(state.boneyard.shift());
      continue;
    } else {
      state.passes += 1;
      if (state.passes >= n) {
        return terminalUtility(state, me, blockedWinnerOf(state), true);
      }
    }
    state.turn = (state.turn + 1) % n;
  }
  return 0;
}

/// بحث كامل ألفا-بيتا للاعبين (صفري المجموع) حين لا سحب ممكن. يعيد `null`
/// إن تجاوز سقف العُقَد فيُستعمل التقدير بالمحاكاة.
function solveTwoPlayer(state, me, budget) {
  const search = (s, alpha, beta) => {
    if (budget.nodes <= 0) return null;
    budget.nodes -= 1;
    const pid = s.order[s.turn];
    const maximizing = pid === me;
    const moves = legalMoves(s.hands[pid], s.ends);
    if (!moves.length) {
      const passes = s.passes + 1;
      if (passes >= 2) {
        return terminalUtility(s, me, blockedWinnerOf(s), true);
      }
      return search({ ...s, passes, turn: (s.turn + 1) % 2 }, alpha, beta);
    }
    moves.sort((x, y) => heavyScore(y) - heavyScore(x));
    let best = maximizing ? -Infinity : Infinity;
    for (const move of moves) {
      const hands = { ...s.hands };
      hands[pid] = s.hands[pid].filter((tile) => tile !== move.tile);
      let value;
      if (!hands[pid].length) {
        value = terminalUtility({ ...s, hands }, me, pid, false);
      } else {
        value = search(
          {
            ...s,
            hands,
            ends: newEnds(s.ends, move),
            passes: 0,
            turn: (s.turn + 1) % 2,
          },
          alpha,
          beta,
        );
        if (value === null) return null;
      }
      if (maximizing) {
        if (value > best) best = value;
        if (best > alpha) alpha = best;
      } else {
        if (value < best) best = value;
        if (best < beta) beta = best;
      }
      if (alpha >= beta) break;
    }
    return best;
  };
  return search(state, -Infinity, Infinity);
}

// ── قرارات المستويين ──────────────────────────────────────────────────────

function drawOrPass(context) {
  if (context.drawRules && context.boneyardCount > 0) return { action: 'draw' };
  return { action: 'pass' };
}

function toPlay(move) {
  return { action: 'play', tileId: move.tile.id, side: move.side };
}

function numberCounts(tiles) {
  const counts = new Array(7).fill(0);
  for (const tile of tiles) {
    counts[tile.a] += 1;
    if (tile.b !== tile.a) counts[tile.b] += 1;
  }
  return counts;
}

function normalMove(context, moves, rng) {
  const unseen = unseenTiles(context.chain, context.hand);
  const unseenCounts = numberCounts(unseen);
  const knowledge = readHistory(context.history, context.opponents.map((o) => o.id));
  const voidNumbers = new Set();
  for (const opp of context.opponents) {
    for (const value of knowledge.strict[opp.id]) voidNumbers.add(value);
    for (const value of knowledge.loose[opp.id]) voidNumbers.add(value);
  }
  const scored = moves.map((move) => {
    const after = newEnds(context.ends, move);
    const rest = context.hand.filter((tile) => tile !== move.tile);
    const own = numberCounts(rest);
    let score = move.tile.pips * 0.7 + (move.tile.a === move.tile.b ? 2 : 0);
    // مرونة اليد: كم قطعة تبقى قادرة على اللعب على الطرفين الجديدين.
    score += (own[after.left] + (after.right === after.left ? 0 : own[after.right])) * 1.4;
    // تجنّب فتح رقم كثير المجهول عند الخصوم، وتفضيل رقم مرّوا عليه.
    for (const end of after.left === after.right ? [after.left] : [after.left, after.right]) {
      score -= Math.max(0, unseenCounts[end] - own[end]) * 0.5;
      if (voidNumbers.has(end)) score += 3;
    }
    score += rng() * 1.5;
    return { move, score };
  });
  scored.sort((x, y) => y.score - x.score);
  // «التخمين»: لاعب عادي يتردد أحيانًا فيأخذ ثاني خيار.
  if (scored.length > 1 && rng() < 0.12) return scored[1].move;
  return scored[0].move;
}

const WORLDS_MIDGAME = 40;
const WORLDS_ENDGAME = 24;
const EXACT_TILE_LIMIT = 12;
const EXACT_NODE_BUDGET = 60000;

function hardMove(context, moves, rng) {
  const ids = context.opponents.map((o) => o.id);
  const knowledge = readHistory(context.history, ids);
  const unseen = unseenTiles(context.chain, context.hand);
  const sampler = {
    unseen,
    opponents: context.opponents,
    boneyardCount: context.boneyardCount,
    knowledge,
  };
  const totalTiles = context.hand.length +
    context.opponents.reduce((sum, opp) => sum + opp.count, 0);
  const noDraw = !context.drawRules || context.boneyardCount === 0;
  const exactCandidate = context.order.length === 2 && noDraw && totalTiles <= EXACT_TILE_LIMIT;
  const worldCount = exactCandidate ? WORLDS_ENDGAME : WORLDS_MIDGAME;
  const worlds = sampleWorlds(sampler, worldCount, rng);
  if (!worlds.length) return normalMove(context, moves, rng);

  const totals = moves.map(() => 0);
  const budget = { nodes: EXACT_NODE_BUDGET * worlds.length };
  for (const world of worlds) {
    const base = buildState(context, world);
    for (let i = 0; i < moves.length; i += 1) {
      const move = moves[i];
      const state = cloneState(base);
      // نعيد ربط القطعة بنسخة اليد المبنية لتعمل `indexOf`.
      const mine = state.hands[context.myId];
      const tile = mine.find((t) => t.id === move.tile.id);
      const bound = { tile, side: move.side };
      applyMoveInPlace(state, context.myId, bound);
      let value;
      if (!state.hands[context.myId].length) {
        value = terminalUtility(state, context.myId, context.myId, false);
      } else {
        state.turn = (state.turn + 1) % state.order.length;
        value = null;
        if (exactCandidate) {
          value = solveTwoPlayer(state, context.myId, budget);
        }
        if (value === null) value = playOut(cloneState(state), context.myId, rng);
      }
      totals[i] += value;
    }
  }
  let bestIndex = 0;
  let bestValue = -Infinity;
  for (let i = 0; i < moves.length; i += 1) {
    // كسر التعادل بالأثقل ثم بمرونة اليد.
    const value = totals[i] / worlds.length + heavyScore(moves[i]) * 1e-6;
    if (value > bestValue) {
      bestValue = value;
      bestIndex = i;
    }
  }
  return moves[bestIndex];
}

/// القرار العام. كل مدخل علني.
///
/// @param {object} context
///   myId, order (معرّفات بترتيب الدور)، hand (يدي)، ends، chain (الملعوب)،
///   opponents [{id,count}]، boneyardCount، history (سجل علني)، passes،
///   drawRules، blockScoring، difficulty، rng (اختياري).
export function chooseBotMove(context) {
  const rng = typeof context.rng === 'function' ? context.rng : Math.random;
  const moves = legalMoves(context.hand, context.ends);
  if (!moves.length) return drawOrPass(context);
  if (moves.length === 1) return toPlay(moves[0]);
  const level = normalizeBotLevel(context.difficulty);
  const move = level === 'hard'
    ? hardMove(context, moves, rng)
    : normalMove(context, moves, rng);
  return toPlay(move);
}
