// حراسات v5 لحجر ورقة مقص: مهلة العودة بعد الانقطاع، الإيقاف المؤقت،
// الجولة التي يتجاهلها الجميع، البوت الصعب، أسباب الإيقاف، وأجواء المتفرج.
import assert from 'node:assert/strict';
import test from 'node:test';
import {
  RockPaperScissorsMatchObject as Match,
  predictChampionMove,
  DISCONNECT_GRACE_MS,
  MAX_IDLE_ROUNDS,
  ROUND_RESOLUTION_MS,
} from '../../../src/imported_games/rock-paper-scissors/match.js';

const realNow = Date.now;
const realSetTimeout = globalThis.setTimeout;
const realSetInterval = globalThis.setInterval;
const realClearTimeout = globalThis.clearTimeout;
const realClearInterval = globalThis.clearInterval;

/// ساعة وهمية: تقدّم الزمن والمؤقتات معاً بلا انتظار حقيقي.
function installClock() {
  let now = 1_800_000_000_000;
  let seq = 0;
  const timers = new Map();
  Date.now = () => now;
  globalThis.setTimeout = (fn, ms = 0) => { const id = ++seq; timers.set(id, { fn, at: now + ms, every: 0 }); return id; };
  globalThis.setInterval = (fn, ms = 0) => { const id = ++seq; timers.set(id, { fn, at: now + ms, every: ms }); return id; };
  globalThis.clearTimeout = (id) => timers.delete(id);
  globalThis.clearInterval = (id) => timers.delete(id);
  return {
    async advance(ms) {
      const end = now + ms;
      for (;;) {
        let next = null;
        for (const [id, t] of timers) if (t.at <= end && (!next || t.at < next[1].at)) next = [id, t];
        if (!next) break;
        const [id, t] = next;
        now = Math.max(now, t.at);
        if (t.every) t.at += t.every; else timers.delete(id);
        await t.fn();
        await Promise.resolve();
      }
      now = end;
    },
    restore() {
      Date.now = realNow;
      globalThis.setTimeout = realSetTimeout;
      globalThis.setInterval = realSetInterval;
      globalThis.clearTimeout = realClearTimeout;
      globalThis.clearInterval = realClearInterval;
    },
    pending: () => timers.size,
  };
}

const MEMBERS = [{ uid: 'A', role: 'owner' }, { uid: 'B' }, { uid: 'C' }, { uid: 'D' }];

function room() {
  const sockets = [];
  const store = new Map();
  const ctx = {
    storage: {
      get: async (k) => store.get(k),
      put: async (k, v) => { store.set(k, structuredClone(v)); },
      setAlarm: async () => {},
      deleteAlarm: async () => {},
    },
    getWebSockets: () => sockets,
    acceptWebSocket() {},
    waitUntil() {},
  };
  const match = new Match(ctx, {});
  const connect = (uid, extra = {}) => {
    const s = {
      uid, log: [],
      att: { uid, isOwner: uid === 'A', roomId: 'r', roomMembers: MEMBERS, ...extra },
      send(m) { this.log.push(JSON.parse(m)); },
      close() { const i = sockets.indexOf(this); if (i >= 0) sockets.splice(i, 1); },
      deserializeAttachment() { return this.att; },
      serializeAttachment(a) { this.att = a; },
    };
    sockets.push(s);
    return s;
  };
  return { match, sockets, store, connect };
}

async function started({ target = 5, bot = false } = {}) {
  const r = room();
  await r.match.ensureState('r');
  const A = r.connect('A');
  r.match.handleMemberConnect('A', true, MEMBERS, 'A');
  let B = null;
  if (!bot) {
    B = r.connect('B');
    r.match.handleMemberConnect('B', false, MEMBERS, 'A');
  }
  const C = r.connect('C');
  r.match.handleMemberConnect('C', false, MEMBERS, 'A');
  const send = (s, m) => r.match.webSocketMessage(s, JSON.stringify(m));
  if (bot) await send(A, { type: 'add_bot', difficulty: 'normal' });
  await send(A, { type: 'start_game', targetScore: target });
  return { ...r, A, B, C, send };
}
const types = (s) => s.log.map((m) => m.type);

test('انقطاع لاعب يجمّد الجولة ولا ينهي المباراة، وعودته تستأنف بما تبقى من الوقت', async () => {
  const clock = installClock();
  try {
    const t = await started();
    await clock.advance(3000);
    const before = t.match.state.remainingSeconds;
    t.sockets.splice(t.sockets.indexOf(t.B), 1);
    await t.match.handleSocketClose(t.B);
    assert.equal(t.match.state.status, 'in_progress', 'المباراة لا تُنهى فوراً');
    assert.ok(t.match.state.disconnectGrace);
    assert.ok(types(t.A).includes('player_disconnected'));
    await clock.advance(20000); // أقل من المهلة، والجولة كانت ستنتهي لو لم تتجمد
    assert.equal(t.match.state.status, 'in_progress');
    assert.equal(t.match.state.history.length, 0, 'لا حسم أثناء الانتظار');
    assert.ok(Math.abs(t.match.state.remainingSeconds - before) <= 1, 'العدّاد مجمَّد');
    const B2 = t.connect('B');
    t.match.handleMemberConnect('B', false, MEMBERS, 'A');
    assert.equal(t.match.state.disconnectGrace, null);
    assert.ok(types(t.A).includes('player_reconnected'));
    await clock.advance(1500);
    assert.equal(t.match.state.history.length, 0, 'ما زال وقت الجولة متاحاً بعد العودة');
    await t.send(t.A, { type: 'make_choice', choice: 'rock' });
    await t.send(B2, { type: 'make_choice', choice: 'scissors' });
    assert.equal(t.match.state.history.length, 1);
    t.match.clearTimers();
  } finally { clock.restore(); }
});

test('انتهاء مهلة العودة يوقف المباراة بسبب player_disconnected', async () => {
  const clock = installClock();
  try {
    const t = await started();
    t.sockets.splice(t.sockets.indexOf(t.B), 1);
    await t.match.handleSocketClose(t.B);
    await clock.advance(DISCONNECT_GRACE_MS + 500);
    assert.equal(t.match.state.status, 'finished');
    const stop = t.A.log.find((m) => m.type === 'game_stopped');
    assert.equal(stop.reason, 'player_disconnected');
    assert.equal(stop.playerId, 'B');
  } finally { clock.restore(); }
});

test('لا اختيار أثناء انتظار لاعب منقطع', async () => {
  const clock = installClock();
  try {
    const t = await started();
    t.sockets.splice(t.sockets.indexOf(t.B), 1);
    await t.match.handleSocketClose(t.B);
    await t.send(t.A, { type: 'make_choice', choice: 'rock' });
    assert.equal(t.A.log.at(-1).message, 'waiting_for_reconnect');
    t.match.clearGrace(); t.match.clearTimers();
  } finally { clock.restore(); }
});

test('الإيقاف المؤقت الطويل لا يحسم الجولة عند الاستئناف', async () => {
  const clock = installClock();
  try {
    const t = await started();
    await clock.advance(1500);
    await t.send(t.A, { type: 'pause_game' });
    const remaining = t.match.state.pausedRemainingMs;
    assert.ok(remaining > 7000 && remaining <= 9000);
    await clock.advance(60_000);
    assert.equal(t.match.state.history.length, 0);
    await t.send(t.A, { type: 'resume_game' });
    assert.ok(Math.abs(t.match.state.roundDeadlineAt - Date.now() - remaining) < 1100);
    await t.match.alarm(); // لو بقي موعد قديم لحُسمت الجولة هنا
    assert.equal(t.match.state.history.length, 0);
    assert.equal(t.match.state.roundState, 'choosing');
    t.match.clearTimers();
  } finally { clock.restore(); }
});

test('الإيقاف المؤقت أثناء كشف النتيجة ثم الاستئناف يبدأ الجولة التالية', async () => {
  const clock = installClock();
  try {
    const t = await started();
    await t.send(t.A, { type: 'make_choice', choice: 'rock' });
    await t.send(t.B, { type: 'make_choice', choice: 'paper' });
    assert.equal(t.match.state.roundState, 'clashing');
    await t.send(t.A, { type: 'pause_game' });
    await clock.advance(30_000);
    assert.equal(t.match.state.currentRound, 1);
    await t.send(t.A, { type: 'resume_game' });
    await clock.advance(ROUND_RESOLUTION_MS + 200);
    assert.equal(t.match.state.currentRound, 2, 'الجولة التالية بدأت');
    assert.equal(t.match.state.roundState, 'choosing');
    t.match.clearTimers();
  } finally { clock.restore(); }
});

test('تجاهل الجميع للجولة يعيدها بلا نقاط، وبعد ثلاث مرات تتوقف المباراة', async () => {
  const clock = installClock();
  try {
    const t = await started();
    await clock.advance(10_300);
    assert.deepEqual(t.match.state.players.map((p) => p.score), [0, 0]);
    assert.equal(t.match.state.history.length, 0);
    assert.ok(types(t.A).includes('round_replayed'));
    assert.equal(t.match.state.currentRound, 1, 'رقم الجولة لا يزيد');
    await clock.advance(10_300);
    await clock.advance(10_300);
    assert.equal(t.match.state.status, 'finished');
    assert.equal(t.A.log.findLast((m) => m.type === 'game_stopped').reason, 'inactivity');
    assert.equal(MAX_IDLE_ROUNDS, 3);
  } finally { clock.restore(); }
});

test('جولة لُعبت فعلاً تصفّر عدّاد الجولات المهملة', async () => {
  const clock = installClock();
  try {
    const t = await started();
    await clock.advance(10_300);
    assert.equal(t.match.state.idleRounds, 1);
    await t.send(t.A, { type: 'make_choice', choice: 'rock' });
    await t.send(t.B, { type: 'make_choice', choice: 'paper' });
    assert.equal(t.match.state.idleRounds, 0);
    t.match.clearTimers();
  } finally { clock.restore(); }
});

test('البوت الصعب لم يعد حتمياً: من يعرف القاعدة القديمة لا يفوز دائماً', () => {
  const beat = { rock: 'paper', paper: 'scissors', scissors: 'rock' };
  const hist = [];
  let humanWins = 0; let botWins = 0;
  const N = 6000;
  for (let i = 0; i < N; i += 1) {
    const bot = predictChampionMove(hist);
    // المستغلّ يحسب حركة البوت بالقاعدة القديمة (win-stay/lose-shift) ويغلبها.
    let guess = 'paper';
    if (hist.length) {
      const last = hist.at(-1);
      const pred = last.outcome === 'win' ? last.humanChoice : (beat[last.humanChoice] || 'rock');
      guess = beat[pred] || 'rock';
    }
    const human = beat[guess];
    let outcome = 'draw';
    if (human !== bot) outcome = beat[bot] === human ? 'win' : 'loss';
    if (outcome === 'win') humanWins += 1;
    if (outcome === 'loss') botWins += 1;
    hist.push({ humanChoice: human, outcome });
  }
  assert.ok(humanWins / N < 0.6, `المستغلّ ما زال يفوز كثيراً: ${humanWins / N}`);
  assert.ok(botWins / N > 0.1, 'البوت يفوز أحياناً');
});

test('البوت الصعب أمام لاعب عشوائي متعادل تقريباً ويلعب الحركات الثلاث', () => {
  const beat = { rock: 'paper', paper: 'scissors', scissors: 'rock' };
  const ch = ['rock', 'paper', 'scissors'];
  const hist = []; const seen = new Set(); let h = 0; let b = 0; const N = 20000;
  for (let i = 0; i < N; i += 1) {
    const bot = predictChampionMove(hist); seen.add(bot);
    const human = ch[Math.floor(Math.random() * 3)];
    let outcome = 'draw';
    if (human !== bot) outcome = beat[bot] === human ? 'win' : 'loss';
    if (outcome === 'win') h += 1; if (outcome === 'loss') b += 1;
    hist.push({ humanChoice: human, outcome });
  }
  assert.equal(seen.size, 3);
  assert.ok(Math.abs(h - b) / N < 0.03);
});

test('جعل لاعب متفرجاً أو طرده أثناء المباراة يعلن السبب واللاعب', async () => {
  const clock = installClock();
  try {
    const t = await started();
    await t.send(t.A, { type: 'set_spectator', playerId: 'B', isSpectator: true });
    const stop = t.A.log.find((m) => m.type === 'game_stopped');
    assert.equal(stop.reason, 'player_became_spectator');
    assert.equal(stop.playerId, 'B');
    const t2 = await started();
    await t2.send(t2.A, { type: 'remove_player', playerId: 'B' });
    const stop2 = t2.A.log.find((m) => m.type === 'game_stopped');
    assert.equal(stop2.reason, 'player_removed');
    t.match.clearTimers(); t2.match.clearTimers();
  } finally { clock.restore(); }
});

test('المستمع والواصل أثناء المباراة لا يصيران لاعبين تلقائياً', async () => {
  const r = room();
  await r.match.ensureState('r');
  const members = [{ uid: 'A', role: 'owner' }, { uid: 'L', isListener: true }, { uid: 'B' }];
  r.match.handleMemberConnect('A', true, members, 'A');
  r.match.handleMemberConnect('L', false, members, 'A');
  assert.deepEqual(r.match.state.players.map((p) => p.id), ['A']);
  r.match.handleMemberConnect('B', false, members, 'A');
  assert.deepEqual(r.match.state.players.map((p) => p.id), ['A', 'B']);
  r.match.state.status = 'in_progress';
  r.match.state.players = [{ id: 'A' }];
  r.match.handleMemberConnect('B', false, members, 'A');
  assert.deepEqual(r.match.state.players.map((p) => p.id), ['A'], 'لا انضمام أثناء مباراة جارية');
});

test('start_game يرفض لاعباً ليس في الغرفة وبوتاً لم يُضف', async () => {
  const clock = installClock();
  try {
    const t = await started();
    await t.send(t.A, { type: 'stop_game' });
    await t.send(t.A, { type: 'start_game', players: [{ id: 'A', name: 'a' }, { id: 'ZZZ', name: 'x' }] });
    assert.equal(t.A.log.at(-1).message, 'invalid_players');
    await t.send(t.A, { type: 'start_game', players: [{ id: 'A', name: 'a' }, { id: 'bot_fake', name: 'x', isBot: true }] });
    assert.equal(t.A.log.at(-1).message, 'invalid_players');
    await t.send(t.A, { type: 'start_game', players: [{ id: 'A', name: 'a' }, { id: 'B', name: 'b' }] });
    assert.equal(t.match.state.status, 'in_progress');
    t.match.clearTimers();
  } finally { clock.restore(); }
});

test('نقل الملكية يحدّث state.ownerId ويرفض من ليس في الغرفة؛ والاستبدال يرفض غريباً', async () => {
  const clock = installClock();
  try {
    const t = await started();
    await t.send(t.A, { type: 'transfer_ownership', newOwnerId: 'NOBODY' });
    assert.equal(t.A.log.at(-1).message, 'invalid_new_owner');
    await t.send(t.A, { type: 'transfer_ownership', newOwnerId: 'B' });
    assert.equal(t.match.state.ownerId, 'B');
    await t.send(t.B, { type: 'replace_player', outgoingPlayerId: 'A', incomingPlayerId: 'STRANGER' });
    assert.equal(t.B.log.at(-1).message, 'incoming_player_not_in_room');
    t.match.clearTimers();
  } finally { clock.restore(); }
});

test('المتفرج لا يصله أي محتوى مباراة: أجواء خالية فقط', async () => {
  const clock = installClock();
  try {
    const t = await started({ target: 1 });
    t.C.log.length = 0;
    await t.send(t.A, { type: 'stop_game' });
    await t.send(t.A, { type: 'start_game', targetScore: 1 });
    await t.send(t.A, { type: 'pause_game' });
    await clock.advance(1000);
    await t.send(t.A, { type: 'resume_game' });
    await t.send(t.A, { type: 'make_choice', choice: 'rock' });
    await t.send(t.B, { type: 'make_choice', choice: 'scissors' });
    await clock.advance(1000);
    const all = JSON.stringify(t.C.log);
    for (const word of ['rock', 'paper', 'scissors', 'choices', 'winner', 'scores', 'score', 'teams', 'duels', 'clashType', 'myChoice', 'revealedChoices', 'lastRoundOutcome', 'choice_made', 'clash_revealed']) {
      assert.ok(!all.includes(word), `تسرّب إلى المتفرج: ${word}`);
    }
    const kinds = new Set(t.C.log.map((m) => m.type));
    for (const k of kinds) assert.ok(['spectator_ambience', 'snapshot'].includes(k), `نوع غير مسموح للمتفرج: ${k}`);
    const phases = t.C.log.filter((m) => m.type === 'spectator_ambience').map((m) => m.phase);
    for (const p of ['game_started', 'round_started', 'paused', 'resumed', 'round_ended', 'match_finished', 'stopped']) {
      assert.ok(phases.includes(p), `ينقص إشارة ${p}`);
    }
    for (const cue of t.C.log.filter((m) => m.type === 'spectator_ambience')) {
      assert.ok(Object.keys(cue).every((k) => ['type', 'phase', 'remainingSeconds'].includes(k)));
    }
    const snap = t.C.log.filter((m) => m.type === 'snapshot').at(-1).state;
    assert.equal(snap.isSpectator, true);
    assert.ok(snap.players.every((p) => Object.keys(p).sort().join() === 'id,isBot,name'));
  } finally { clock.restore(); }
});

test('لقطة المتفرج أثناء جولة جارية تحمل المرحلة والتوقيت فقط', async () => {
  const clock = installClock();
  try {
    const t = await started();
    await t.send(t.A, { type: 'make_choice', choice: 'rock' });
    await clock.advance(2000);
    t.match.sendSnapshot(t.C, 'C');
    const snap = t.C.log.at(-1).state;
    assert.equal(snap.ambience.phase, 'round_started');
    assert.ok(snap.ambience.remainingSeconds > 0 && snap.ambience.remainingSeconds <= 10);
    assert.equal(snap.status, 'waiting');
    assert.equal(snap.currentRound, undefined);
    assert.equal(snap.myChoice, undefined);
    assert.equal(snap.hasOpponentChosen, undefined);
    t.match.clearTimers();
  } finally { clock.restore(); }
});

test('رسائل الغرفة لا تحمل نقاط اللاعبين إلى المتفرج', async () => {
  const clock = installClock();
  try {
    const t = await started();
    t.state = null;
    t.match.state.players[0].score = 3;
    t.C.log.length = 0;
    await t.send(t.A, { type: 'remove_player', playerId: 'B' });
    const removed = t.C.log.find((m) => m.type === 'player_removed');
    assert.ok(removed.players.every((p) => !('score' in p)));
    t.match.clearTimers();
  } finally { clock.restore(); }
});


test('ownership transfer revokes old owner without live refresh', async () => {
  const clock = installClock();
  try {
    const t = await started();
    await t.send(t.A, { type: 'transfer_ownership', newOwnerId: 'B' });
    await t.send(t.A, { type: 'pause_game' });
    assert.equal(t.A.log.at(-1).message, 'only_owner_can_pause');
    await t.send(t.B, { type: 'pause_game' });
    assert.equal(t.match.state.paused, true);
    t.match.clearTimers();
  } finally { clock.restore(); }
});

test('persisted disconnect grace resumes after object recreation', async () => {
  const clock = installClock();
  try {
    const t = await started();
    t.sockets.splice(t.sockets.indexOf(t.B), 1);
    await t.match.handleSocketClose(t.B);
    const restored = new Match(t.match.ctx, {});
    await restored.ensureState('r');
    assert.ok(restored.state.disconnectGrace);
    t.match.clearTimers(); clearTimeout(t.match.graceTimer);
    await clock.advance(DISCONNECT_GRACE_MS + 1);
    await restored.alarm();
    await Promise.resolve();
    assert.equal(restored.state.status, 'finished');
    assert.equal(restored.state.disconnectGrace, null);
  } finally { clock.restore(); }
});

test('إضافة عدة بوتات تحفظها جميعاً في الغرفة، وطرد أو حظر أحدها يزيله وحده', async () => {
  const r = room();
  await r.match.ensureState('r');
  const membersWithListener = [{ uid: 'A', role: 'owner' }, { uid: 'L', isListener: true }];
  const A = r.connect('A', { roomMembers: membersWithListener });
  r.match.handleMemberConnect('A', true, membersWithListener, 'A');
  const spectator = r.connect('L', { roomMembers: membersWithListener });
  r.match.handleMemberConnect('L', false, membersWithListener, 'A');
  const send = (s, m) => r.match.webSocketMessage(s, JSON.stringify(m));

  await send(A, { type: 'add_bot', payload: { difficulty: 'normal', languageCode: 'ar' } });
  await send(A, { type: 'add_bot', payload: { difficulty: 'normal', languageCode: 'ar' } });
  await send(A, { type: 'add_bot', payload: { difficulty: 'hard', languageCode: 'ar' } });

  const botsAfterAdd = r.match.state.players.filter((p) => p.isBot);
  assert.equal(botsAfterAdd.length, 3, 'يجب بقاء البوتات الثلاثة معاً في الغرفة');
  const [b1, b2, b3] = botsAfterAdd;

  // لقطة المالك ولقطة المتفرج كلاهما تحوي البوتات الثلاثة معاً.
  A.log.length = 0;
  spectator.log.length = 0;
  r.match.sendSnapshot(A, 'A');
  r.match.sendSnapshot(spectator, 'L');
  assert.equal(A.log.at(-1).state.players.filter((p) => p.isBot).length, 3);
  assert.equal(spectator.log.at(-1).state.players.filter((p) => p.isBot).length, 3);

  // طرد البوت الثاني بالمعرّف يزيله وحده ويُبقي البوتين الأول والثالث.
  A.log.length = 0;
  await send(A, { type: 'remove_bot', payload: { botId: b2.id } });
  const kickedEvent = A.log.find((m) => m.type === 'bot_removed');
  assert.equal(kickedEvent.botId, b2.id);
  assert.deepEqual(
    r.match.state.players.filter((p) => p.isBot).map((p) => p.id),
    [b1.id, b3.id],
  );
  assert.equal(r.match.state.botParticipant.id, b1.id);

  // حظر البوت الأول بالمعرّف يحظره وحده ويُبقي البوت الثالث.
  A.log.length = 0;
  await send(A, { type: 'ban_bot', payload: { botId: b1.id } });
  const bannedEvent = A.log.find((m) => m.type === 'bot_room_banned');
  assert.equal(bannedEvent.botId, b1.id);
  assert.equal(bannedEvent.bot.name, b1.name);
  assert.deepEqual(
    r.match.state.players.filter((p) => p.isBot).map((p) => p.id),
    [b3.id],
  );
  assert.ok(r.match.state.bannedBotIds.includes(b1.id));
  assert.equal(r.match.state.botParticipant.id, b3.id);

  // طرد البوت الأخير بلا معرّف يُفرغ البوتات النظيفة.
  A.log.length = 0;
  await send(A, { type: 'remove_bot' });
  assert.equal(A.log.find((m) => m.type === 'bot_removed').botId, b3.id);
  assert.deepEqual(r.match.state.players.map((p) => p.id), ['A']);
  assert.equal(r.match.state.botParticipant, null);
});
