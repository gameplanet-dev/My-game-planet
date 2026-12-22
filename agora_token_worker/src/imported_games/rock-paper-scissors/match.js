/**
 * Durable Object authority for Rock-Paper-Scissors.
 * Handles 1v1 turns, 10-second timer, bots, clashes, pauses, spectators, and replacements.
 */

import {
  chooseRandomBot,
  normalizeBotLocale,
  pickReplacementBot,
  publicBot,
} from '../../game_bots.js';
// الصلاحيات المنقولة عبر ترويسات الاتصال تشيخ — انظر `game_permissions.js`.
import { refreshGamePermissions } from '../../game_permissions.js';

export const TURN_TIMEOUT_SECONDS = 10;
export const VALID_CHOICES = ['rock', 'paper', 'scissors'];
/// الفاصل بين كشف نتيجة الجولة وبدء الجولة التالية.
export const ROUND_RESOLUTION_MS = 5500;
/// مهلة انتظار عودة لاعب انقطع اتصاله قبل إنهاء المباراة.
export const DISCONNECT_GRACE_MS = 25000;
/// عدد الجولات المتتالية التي يتجاهلها الجميع قبل إيقاف المباراة تلقائياً.
export const MAX_IDLE_ROUNDS = 3;

/** الحالة الابتدائية لغرفة جديدة. */
function createInitialState(roomId = '') {
  return {
    roomId,
    ownerId: null,
    status: 'waiting', // 'waiting' | 'in_progress' | 'paused' | 'finished'
    targetScore: 5,
    currentRound: 0,
    roundState: 'idle', // 'idle' | 'choosing' | 'clashing'
    remainingSeconds: TURN_TIMEOUT_SECONDS,
    roundDeadlineAt: 0, // موعد انتهاء الدور الحالي (epoch ms)
    roundResolveAt: 0, // موعد بدء الجولة التالية بعد كشف النتيجة (epoch ms)
    players: [], // [{ id, name, isBot, botDifficulty, score }]
    choices: {}, // { [playerId]: choice }
    history: [], // [{ round, choices, winnerId, clashType }]
    humanHistoryForBot: [], // [{ humanChoice, botChoice, outcome }]
    winnerId: null,
    // ── وضع الفرق 2v2 ──────────────────────────────────────────────────────
    // فريقا المباراة عند teamMode === 'teams'. في الوضع الفردي تبقى المصفوفة
    // فارغة حتى لا تنكسر العملاء الحاليون. كل فريق: { id, name, memberIds, score }.
    teamMode: 'individual', // 'individual' | 'teams'
    teams: [],
    duels: [], // [{ playerOneId, playerTwoId }] — مبارزتان متوازيتان في كل جولة
    winnerTeamId: null,
    goldenRound: false, // جولة ذهبية «أول فريق يحرز نقطة يفوز فوراً»
    teamStreaks: {}, // { [teamId]: عدد مبارزات الفوز المتتالية } للإعلان عن السلسلة
    teamBotHistories: {}, // { [botId]: [{ humanChoice, outcome }] } ضد الخصم المباشر
    paused: false,
    pausedRemainingMs: 0, // ما تبقّى من ساعة الجولة لحظة الإيقاف المؤقت
    disconnectGrace: null, // { playerIds, expiresAt } أثناء انتظار عودة لاعب منقطع
    graceRemainingMs: 0, // ساعة الجولة المجمَّدة أثناء الانتظار
    idleRounds: 0, // جولات متتالية تجاهلها الجميع
    botParticipant: null,
    bannedBots: [],
    bannedBotIds: [],
  };
}

/**
 * يعيد حالة محمّلة من التخزين إلى شكل كامل متوافق مع الإصدار الحالي.
 *
 * قد تعود الحالة من إصدار أقدم ينقصه حقل أو مصفوفة، وكانت قراءة حقل ناقص
 * لاحقاً كافية لإسقاط الطلب في مسار الخطأ العام فيرى اللاعب server_error.
 */
function normalizeStoredState(stored, roomId = '') {
  const source = stored && typeof stored === 'object' ? stored : {};
  const state = { ...createInitialState(roomId), ...source };
  if (!state.roomId) state.roomId = roomId;
  if (!Array.isArray(state.players)) state.players = [];
  if (!Array.isArray(state.history)) state.history = [];
  if (!Array.isArray(state.humanHistoryForBot)) state.humanHistoryForBot = [];
  if (!Array.isArray(state.bannedBots)) state.bannedBots = [];
  if (!Array.isArray(state.bannedBotIds)) state.bannedBotIds = [];
  if (!state.choices || typeof state.choices !== 'object') state.choices = {};
  // وضع الفرق: الحقول الجديدة قد تكون ناقصة في حالات محفوظة أقدم، فنكملها
  // بلا رمي حتى تعود المباريات القديمة (1v1) للعمل كما كانت.
  if (!Array.isArray(state.teams)) state.teams = [];
  if (!Array.isArray(state.duels)) state.duels = [];
  if (state.teamMode !== 'teams') state.teamMode = 'individual';
  if (!state.teamStreaks || typeof state.teamStreaks !== 'object') state.teamStreaks = {};
  if (!state.teamBotHistories || typeof state.teamBotHistories !== 'object') state.teamBotHistories = {};
  if (typeof state.goldenRound !== 'boolean') state.goldenRound = false;
  if (!Number.isFinite(Number(state.pausedRemainingMs))) state.pausedRemainingMs = 0;
  if (!Number.isFinite(Number(state.graceRemainingMs))) state.graceRemainingMs = 0;
  if (!Number.isFinite(Number(state.idleRounds))) state.idleRounds = 0;
  if (!state.disconnectGrace || !Array.isArray(state.disconnectGrace.playerIds)) {
    state.disconnectGrace = null;
  }
  state.players = state.players.filter((p) => p && typeof p === 'object');
  if (!Number.isFinite(Number(state.roundDeadlineAt))) state.roundDeadlineAt = 0;
  if (!Number.isFinite(Number(state.roundResolveAt))) state.roundResolveAt = 0;
  return state;
}

export function evaluateRpsClash(choiceA, choiceB) {
  if (!VALID_CHOICES.includes(choiceA) || !VALID_CHOICES.includes(choiceB)) {
    return { valid: false, winner: null, clashType: 'invalid' };
  }
  if (choiceA === choiceB) {
    return { valid: true, winner: 'draw', clashType: 'draw' };
  }
  if (
    (choiceA === 'rock' && choiceB === 'scissors') ||
    (choiceA === 'scissors' && choiceB === 'paper') ||
    (choiceA === 'paper' && choiceB === 'rock')
  ) {
    const clashType = `${choiceA}_${choiceB}`;
    return { valid: true, winner: 'playerA', clashType };
  }
  const clashType = `${choiceB}_${choiceA}`;
  return { valid: true, winner: 'playerB', clashType };
}

const BEAT = { rock: 'paper', paper: 'scissors', scissors: 'rock' };

function randomChoice(rng = Math.random) {
  return VALID_CHOICES[Math.floor(rng() * VALID_CHOICES.length) % VALID_CHOICES.length];
}

/// النموذج الأول: انحيازات البشر المعروفة بعد الفوز/الخسارة/التعادل.
function heuristicMove(playerHistory) {
  const lastRound = playerHistory[playerHistory.length - 1] || {};
  const lastHumanChoice = lastRound.humanChoice;
  const lastOutcome = lastRound.outcome; // 'win', 'loss', 'draw'
  let predictedNextHumanChoice;
  if (lastOutcome === 'win') {
    // اللاعب يكرر الحركة الفائزة غالباً.
    predictedNextHumanChoice = lastHumanChoice;
  } else if (lastOutcome === 'loss') {
    // بعد الخسارة ينتقل إلى ما يغلب ما هزمه.
    predictedNextHumanChoice = BEAT[lastHumanChoice] || 'rock';
  } else {
    // بعد التعادل ينتقل غالباً للحركة التالية في الدورة.
    predictedNextHumanChoice = BEAT[lastHumanChoice] || 'paper';
  }
  return BEAT[predictedNextHumanChoice] || 'rock';
}

/// النموذج الثاني: الحركة الأكثر تكراراً في آخر ست جولات.
function frequencyMove(playerHistory, rng) {
  const recent = playerHistory.slice(-6).map((r) => r && r.humanChoice).filter((c) => VALID_CHOICES.includes(c));
  if (recent.length === 0) return randomChoice(rng);
  const counts = { rock: 0, paper: 0, scissors: 0 };
  for (const c of recent) counts[c] += 1;
  const max = Math.max(...Object.values(counts));
  const top = VALID_CHOICES.filter((c) => counts[c] === max);
  const likely = top[Math.floor(rng() * top.length) % top.length];
  return BEAT[likely];
}

/// البوت الصعب. **لم يعد دالة حتمية** من نتيجة الجولة الأخيرة: كان من يعرف
/// القاعدة يفوز بكل جولة (100 من 100). الآن في 35% من الجولات تكون حركته
/// عشوائية، وفي الباقي يختار عشوائياً بين نموذجين مختلفين للتنبؤ.
export function predictChampionMove(playerHistory, rng = Math.random) {
  if (!Array.isArray(playerHistory) || playerHistory.length === 0) {
    return randomChoice(rng);
  }
  if (rng() < 0.35) return randomChoice(rng);
  return rng() < 0.5 ? heuristicMove(playerHistory) : frequencyMove(playerHistory, rng);
}

/**
 * يشكّل فريقَي وضع 2v2 من أربعة مشاركين.
 *
 * النمط مطابق لنظيره في لعبة 99 (`createTeams`): المالك يختار زميلاً عبر
 * `teammateId`، والاثنان المتبقيان يشكلان الفريق الثاني تلقائياً. تعيد `null`
 * عند أي تشكيل غير قانوني ليُرجع الخادم رسالة خطأ مفهومة بدل رمي استثناء.
 */
export function createRpsTeams(participants, ownerId, teammateId) {
  if (!Array.isArray(participants) || participants.length !== 4) return null;
  if (typeof ownerId !== 'string' || !ownerId) return null;
  if (typeof teammateId !== 'string' || !teammateId || teammateId === ownerId) return null;
  const owner = participants.find((p) => p && p.id === ownerId);
  const teammate = participants.find((p) => p && p.id === teammateId);
  if (!owner || !teammate) return null;
  const opponents = participants.filter((p) => p && p.id !== ownerId && p.id !== teammateId);
  if (opponents.length !== 2) return null;
  return [
    {
      id: 'team_one',
      name: `${owner.name} / ${teammate.name}`,
      memberIds: [owner.id, teammate.id],
      score: 0,
    },
    {
      id: 'team_two',
      name: `${opponents[0].name} / ${opponents[1].name}`,
      memberIds: opponents.map((p) => p.id),
      score: 0,
    },
  ];
}

/**
 * المبارزتان المتوازيتان في كل جولة فريق: العضو الأول لكل فريق ضد الأول،
 * والثاني ضد الثاني — تماماً كترتيب الأدوار في لعبة 99 (`createTurnOrder`).
 */
export function createRpsDuels(teams) {
  if (!Array.isArray(teams) || teams.length !== 2) return [];
  const [a, b] = teams;
  if (!Array.isArray(a.memberIds) || !Array.isArray(b.memberIds) || a.memberIds.length !== 2 || b.memberIds.length !== 2) return [];
  return [
    { playerOneId: a.memberIds[0], playerTwoId: b.memberIds[0] },
    { playerOneId: a.memberIds[1], playerTwoId: b.memberIds[1] },
  ];
}

/// الأوامر التي تُغيّر المباراة أو تشكيلها — وحدها تستحق قراءة الصلاحية.
///
/// **ولماذا لا كل رسالة:** `make_choice` تُرسَل في كل جولة من كل لاعب؛ ولو
/// قرأت الصلاحية لصار كل اختيار قراءة Firestore. والقائمة هنا هي الحدّ
/// الأدنى الذي يغطّي كل ما يحكمه `isOwner`/`canManage` أدناه.
const adminCommands = new Set([
  'start_game',
  'stop_game',
  'pause_game',
  'resume_game',
  'add_bot',
  'remove_bot',
  'ban_bot',
  'unban_bot',
  'remove_player',
  'replace_player',
  'set_spectator',
  'transfer_ownership',
]);

export class RockPaperScissorsMatchObject {
  static protocolServerMessages = [
    'snapshot',
    'game_started',
    'game_stopped',
    'turn_timer',
    'choice_made',
    'clash_revealed',
    'game_paused',
    'game_resumed',
    'match_finished',
    'player_replaced',
    'player_disconnected',
    'player_reconnected',
    'round_replayed',
    'spectator_ambience',
    'bot_added',
    'bot_removed',
    'bot_room_banned',
    'bot_room_unbanned',
    'error'
  ];

  constructor(ctx, env) {
    this.ctx = ctx;
    this.env = env;
    this.state = null;
    this.turnTimerInterval = null;
    this.botTimer = null;
    this.botTimers = [];
    this.roundResolutionTimer = null;
    this.graceTimer = null;
  }

  async fetch(request) {
    if (request.headers.get('Upgrade') !== 'websocket') {
      // **إشعار داخلي من `RoomPresenceObject` وحده.** مسارات العميل العامة
      // تُعيد بناء الترويسات، والطلب غير المرفوع بـ`Upgrade` لا يصل إلى
      // الكائن من خارج العامل.
      if (request.headers.get('X-GamePlanet-Internal') === 'room-presence') {
        const removedUid = request.headers.get('X-GamePlanet-User-Id') || '';
        if (!removedUid) return new Response('Missing user', { status: 400 });
        const reason = request.headers.get('X-GamePlanet-Removal-Reason') || '';
        await this.ensureState();
        await this.applyMemberRemoval(removedUid, {
          voluntaryLeave: reason === 'voluntary_leave',
        });
        return new Response('ok');
      }
      return new Response('Expected WebSocket', { status: 426 });
    }
    const uid = request.headers.get('X-GamePlanet-User-Id') ||
        request.headers.get('x-gameplanet-user-id') ||
        request.headers.get('x-gameplanet-authenticated-uid') || '';
    if (!uid) return new Response('Unauthenticated', { status: 401 });

    const isOwner = (request.headers.get('X-GamePlanet-Is-Owner') ||
        request.headers.get('x-gameplanet-is-owner')) === 'true';
    const canManageGame = isOwner || (request.headers.get('X-GamePlanet-Can-Manage-Game') ||
        request.headers.get('x-gameplanet-can-manage-game')) === 'true';
    const roomId = request.headers.get('X-GamePlanet-Room-Id') ||
        request.headers.get('x-gameplanet-room-id') || '';
    const ownerIdHeader = request.headers.get('X-GamePlanet-Room-Owner-Id') ||
        request.headers.get('x-gameplanet-room-owner-id') || '';
    const membersJson = request.headers.get('X-GamePlanet-Room-Members') ||
        request.headers.get('x-gameplanet-room-members') || '[]';

    let roomMembers = [];
    try {
      const parsed = JSON.parse(membersJson);
      if (Array.isArray(parsed)) roomMembers = parsed;
    } catch (_) {
      return new Response('Invalid room members', { status: 400 });
    }

    const [client, server] = Object.values(new WebSocketPair());
    if (this.ctx && typeof this.ctx.acceptWebSocket === 'function') {
      this.ctx.acceptWebSocket(server);
    }
    server.serializeAttachment({ uid, isOwner, canManageGame, roomId, roomMembers });

    await this.ensureState(roomId);
    this.handleMemberConnect(uid, isOwner, roomMembers, ownerIdHeader);
    this.sendSnapshot(server, uid);
    this.broadcastSnapshots();

    return new Response(null, { status: 101, webSocket: client });
  }

  /**
   * يضمن وجود الحالة قبل أي قراءة أو كتابة لها.
   *
   * كائن Durable Object قد يُخرَج من الذاكرة بين رسالتين وأخرى (WebSocket
   * Hibernation) بينما تبقى سوكتات اللاعبين مفتوحة، فيُعاد إنشاء الكائن عند
   * الاستيقاظ وتصبح this.state = null. ورسائل WebSocket لا تمرّ عبر fetch()
   * حتى تُحمَّل الحالة من التخزين، لذلك تُستدعى هذه الدالة من كل مدخل:
   * fetch، handleMessage، alarm، وإغلاق السوكت — لا من fetch وحده.
   *
   * @returns {Promise<boolean>} true إذا أُعيد تحميل الحالة من التخزين للتو.
   */
  /// **الإزالة الفعلية للعضو — مصدر واحد لأمر المالك وللإشعار الداخلي.**
  ///
  /// كان هذا الجسم مكتوباً داخل `case 'remove_player'` وحدها، وهو مسار يحتاج
  /// سوكتاً حيّاً. وحين ينقضي مهلة الانقطاع في `RoomPresenceObject` لا يوجد
  /// سوكت — لا للمطرود ولا لمدير — فيبقى اللاعب في `state.players` ويُحتسب
  /// في الأدوار والنتائج. والفصل يجعل المسارين يتشاركان المنطق لا النسخة.
  async applyMemberRemoval(targetId, { voluntaryLeave = false } = {}) {
    if (!targetId) return;
    const pIndex = this.state.players.findIndex((p) => p.id === targetId);
    const isMatchLive =
      this.state.status === 'in_progress' || this.state.status === 'paused';
    const remainingHumans = this.state.players.filter(
      (p) => p.id !== targetId && !p.isBot,
    );

    if (
      voluntaryLeave &&
      pIndex !== -1 &&
      !this.state.players[pIndex].isBot &&
      isMatchLive &&
      remainingHumans.length >= 1
    ) {
      const leavingPlayer = this.state.players[pIndex];
      const attachment = this.getSockets()
        .map((s) => s.deserializeAttachment?.() || null)
        .find((a) => a && (a.languageCode || a.roomMembers?.[0]?.locale));
      const locale = normalizeBotLocale(
        attachment?.languageCode || attachment?.roomMembers?.[0]?.locale || 'ar',
      );
      const picked = pickReplacementBot({
        languageCode: locale,
        bannedIds: this.state.bannedBotIds || [],
        existingIds: this.state.players.map((p) => p.id),
        preferredDifficulty: 'normal',
      });
      if (picked) {
        const botPlayer = {
          ...publicBot(picked),
          name: picked.displayName,
          isBot: true,
          botDifficulty: picked.botDifficulty || 'normal',
          score: leavingPlayer.score || 0,
          isAutoReplacement: true,
        };
        this.state.players[pIndex] = botPlayer;
        if (this.state.choices[targetId] !== undefined) {
          this.state.choices[botPlayer.id] = this.state.choices[targetId];
          delete this.state.choices[targetId];
        }
        if (this.isTeamMode()) {
          for (const team of this.state.teams || []) {
            if (Array.isArray(team.memberIds)) {
              team.memberIds = team.memberIds.map((id) =>
                id === targetId ? botPlayer.id : id,
              );
            }
          }
          for (const duel of this.state.duels || []) {
            if (duel.playerOneId === targetId) duel.playerOneId = botPlayer.id;
            if (duel.playerTwoId === targetId) duel.playerTwoId = botPlayer.id;
          }
          if (this.state.teamBotHistories?.[targetId]) {
            this.state.teamBotHistories[botPlayer.id] =
              this.state.teamBotHistories[targetId];
            delete this.state.teamBotHistories[targetId];
          }
        }
        for (const s of this.getSockets()) {
          const a = s.deserializeAttachment() || {};
          if (a.uid === targetId) {
            try { s.close(4001, 'removed_from_room'); } catch (_) {}
          }
        }
        this.broadcast({
          type: 'player_replaced',
          outgoingPlayerId: targetId,
          outgoingPlayerName: leavingPlayer.name || leavingPlayer.displayName || '',
          incomingPlayerId: botPlayer.id,
          incomingPlayerName: botPlayer.displayName,
          bot: botPlayer,
          isAutoBot: true,
        });
        this.broadcastSnapshots();
        await this.persistState();
        if (
          this.state.status === 'in_progress' &&
          this.state.roundState === 'choosing' &&
          !this.state.choices[botPlayer.id]
        ) {
          this.scheduleBotChoice();
        }
        return;
      }
    }

    if (pIndex !== -1) {
      this.state.players.splice(pIndex, 1);
      delete this.state.choices[targetId];
      if (this.state.status === 'in_progress' || this.state.status === 'paused') {
        this.stopMatchSafely('player_removed', { playerId: targetId });
      }
    }
    for (const s of this.getSockets()) {
      const a = s.deserializeAttachment() || {};
      if (a.uid === targetId) {
        // **`4001` لا `1000`.** العميل يميّز هذا الرمز عن الانقطاع الشبكي
        // فلا يعيد الاتصال تلقائياً — وإعادة الاتصال هي بالضبط ما لا نريده
        // لمن أُخرج.
        try { s.close(4001, 'removed_from_room'); } catch (_) {}
      }
    }
    this.broadcast({ type: 'player_removed', playerId: targetId, players: this.state.players });
    this.broadcastSnapshots();
    await this.persistState();
  }

  async ensureState(roomId = '') {
    if (this.state) return false;
    const stored = this.ctx?.storage ? await this.ctx.storage.get('rpsState') : null;
    this.state = stored ? normalizeStoredState(stored, roomId) : createInitialState(roomId);
    return true;
  }

  async persistState() {
    if (!this.ctx?.storage || !this.state) return;
    try {
      await this.ctx.storage.put('rpsState', this.state);
    } catch (error) {
      // فشل الحفظ لا يجب أن يُسقط الطلب نفسه: الحالة في الذاكرة سليمة
      // والمحاولة التالية قد تنجح. رمي الخطأ هنا كان يظهر للاعب كـ
      // server_error ويعطّل حركة سليمة تماماً.
      console.error('rps_persist_failed', error?.stack || error);
    }
  }

  getSockets() {
    if (this.ctx && typeof this.ctx.getWebSockets === 'function') {
      return this.ctx.getWebSockets();
    }
    return [];
  }

  /** هل المباراة الحالية بنمط الفرق 2v2؟ */
  isTeamMode() {
    return this.state.teamMode === 'teams' && Array.isArray(this.state.teams) && this.state.teams.length === 2;
  }

  /** الفريق الذي ينتمي إليه اللاعب، أو null إن لم يوجد. */
  teamForPlayer(playerId) {
    return (this.state.teams || []).find((t) => Array.isArray(t.memberIds) && t.memberIds.includes(playerId)) || null;
  }

  /** المبارزة التي يخوضها اللاعب، أو null. */
  duelForPlayer(playerId) {
    return (this.state.duels || []).find((d) => d.playerOneId === playerId || d.playerTwoId === playerId) || null;
  }

  /** خصم اللاعب المباشر في مبارزته ضمن وضع الفرق. */
  duelOpponentId(playerId) {
    const duel = this.duelForPlayer(playerId);
    if (!duel) return null;
    return duel.playerOneId === playerId ? duel.playerTwoId : duel.playerOneId;
  }

  /** هل اختار كل المشاركين في الجولة الحالية؟ (وضع الفرق) */
  allActivePlayersChosen() {
    return this.state.players.every((p) => Boolean(this.state.choices[p.id]));
  }

  /** نقاط الفريقين بصيغة ثابتة `{ team_one: n, team_two: n }`. */
  teamScores() {
    const scores = {};
    for (const team of this.state.teams || []) {
      scores[team.id] = team.score || 0;
    }
    return scores;
  }

  /// معرّفات البشر الموثوقة: كل متصل (عضويته تحققت في المسار)، وأعضاء الغرفة
  /// المذكورون في قوائم الاتصالات، واللاعبون الحاليون.
  knownHumanIds(attachment = {}) {
    const ids = new Set();
    const addMembers = (members) => {
      for (const m of members || []) {
        const id = m && (m.uid || m.userId || m.id);
        if (id) ids.add(id);
      }
    };
    addMembers(attachment.roomMembers);
    for (const s of this.getSockets()) {
      const a = s.deserializeAttachment() || {};
      if (a.uid) ids.add(a.uid);
      addMembers(a.roomMembers);
    }
    for (const p of this.state.players) {
      if (!p.isBot) ids.add(p.id);
    }
    return ids;
  }

  /// ثواني الجولة المتبقية (للإشارات الخالية من المحتوى).
  remainingTimeSeconds() {
    if (this.state.roundState !== 'choosing') return 0;
    const deadline = Number(this.state.roundDeadlineAt) || 0;
    if (this.state.paused || this.state.disconnectGrace || !deadline) {
      return Math.max(0, Number(this.state.remainingSeconds) || 0);
    }
    return Math.max(0, Math.ceil((deadline - Date.now()) / 1000));
  }

  /// **المتفرّج يسمع أجواء المباراة فقط.** بدل أحداث المباراة تصله إشارة خالية
  /// من أي محتوى: مرحلة وتوقيت. بلا اختيارات ولا نتائج ولا نقاط ولا فائز ولا
  /// أسماء فرق. وما يكشف من اختار أو من انقطع يُسقَط كلياً بلا إشارة.
  send(socket, message) {
    const privateMatchEvents = new Set([
      'game_started', 'game_stopped', 'turn_timer', 'choice_made',
      'clash_revealed', 'game_paused', 'game_resumed', 'match_finished',
      'player_replaced', 'round_replayed', 'golden_round',
      'golden_round_replay', 'player_disconnected', 'player_reconnected',
    ]);
    const uid = socket.deserializeAttachment?.()?.uid;
    const isParticipant = this.state && this.state.players.some((p) => p.id === uid);
    if (this.state && !isParticipant) {
      if (privateMatchEvents.has(message.type)) {
        let phase = null;
        if (message.type === 'game_started') phase = 'game_started';
        else if (message.type === 'turn_timer' && message.roundStart === true) phase = 'round_started';
        else if (message.type === 'clash_revealed') phase = 'round_ended';
        else if (message.type === 'game_paused') phase = 'paused';
        else if (message.type === 'game_resumed') phase = 'resumed';
        else if (message.type === 'match_finished') phase = 'match_finished';
        else if (message.type === 'game_stopped') phase = 'stopped';
        if (phase) {
          const cue = { type: 'spectator_ambience', phase };
          if (phase === 'round_started' || phase === 'resumed') {
            cue.remainingSeconds = this.remainingTimeSeconds();
          }
          try { socket.send(JSON.stringify(cue)); } catch (_) {}
        }
        return;
      }
      // رسائل الغرفة التي تحمل قائمة اللاعبين كانت تحمل نقاطهم.
      if (Array.isArray(message.players)) {
        message = {
          ...message,
          players: message.players.map((p) => ({
            id: p.id, name: p.name, isBot: Boolean(p.isBot),
          })),
        };
      }
    }
    try {
      socket.send(JSON.stringify(message));
    } catch (_) {}
  }

  broadcast(message) {
    for (const socket of this.getSockets()) {
      this.send(socket, message);
    }
  }

  sendSnapshot(socket, targetUid) {
    const attachment = socket.deserializeAttachment() || {};
    const uid = targetUid || attachment.uid;
    const isPlayer = this.state.players.some((p) => p.id === uid);
    const isSpectator = !isPlayer;
    const isTeamMode = this.isTeamMode();

    if (isSpectator) {
      // لقطة المتفرّج خالية من المحتوى: لا نقاط ولا اختيارات ولا فائز ولا
      // فرق. تحمل مرحلة المباراة وتوقيتها فقط ليستأنف الصوت بعد إعادة الاتصال.
      const state = {
        roomId: this.state.roomId,
        status: 'waiting',
        isSpectator: true,
        players: this.state.players.map((p) => ({
          id: p.id, name: p.name, isBot: Boolean(p.isBot),
        })),
        bannedBots: this.state.bannedBots || [],
      };
      if (this.state.status === 'in_progress') {
        state.ambience = {
          phase: this.state.paused || this.state.disconnectGrace
              ? 'paused'
              : (this.state.roundState === 'choosing' ? 'round_started' : 'round_ended'),
          remainingSeconds: this.remainingTimeSeconds(),
        };
      } else if (this.state.status === 'finished') {
        state.ambience = { phase: 'match_finished' };
      }
      this.send(socket, { type: 'snapshot', state });
      return;
    }

    const safeChoices = {};
    for (const [playerId, choice] of Object.entries(this.state.choices)) {
      if (this.state.roundState === 'clashing' || playerId === uid) {
        safeChoices[playerId] = choice;
      }
    }

    // استهداف شخصي: في وضع الفرق يسمع كل لاعب نتيجة مبارزته هو، فنُرفق
    // فريقَهُ وخصمه المباشر في اللقطة الخاصة به وحده.
    const myTeam = isTeamMode ? this.teamForPlayer(uid) : null;
    const myOpponentId = isTeamMode ? this.duelOpponentId(uid) : null;
    const myOpponent = myOpponentId ? this.state.players.find((p) => p.id === myOpponentId) : null;

    const hasOpponentChosen = isTeamMode
      ? Boolean(myOpponentId && this.state.choices[myOpponentId])
      : this.state.players
          .filter((p) => p.id !== uid)
          .some((p) => Boolean(this.state.choices[p.id]));

    const payload = {
      type: 'snapshot',
      state: {
        roomId: this.state.roomId,
        status: this.state.status,
        targetScore: this.state.targetScore,
        currentRound: this.state.currentRound,
        roundState: this.state.roundState,
        remainingSeconds: this.state.remainingSeconds,
        players: this.state.players.map((p) => ({
          id: p.id,
          name: p.name,
          isBot: Boolean(p.isBot),
          botDifficulty: p.botDifficulty || 'normal',
          score: p.score || 0
        })),
        isSpectator: isSpectator,
        myChoice: this.state.choices[uid] || null,
        hasOpponentChosen,
        revealedChoices: safeChoices,
        winnerId: this.state.winnerId,
        // ── حقول وضع الفرق (تبقى فارغة/افتراضية في 1v1 للتوافق الخلفي) ──
        teamMode: this.state.teamMode,
        teams: (this.state.teams || []).map((t) => ({
          id: t.id,
          name: t.name,
          memberIds: t.memberIds || [],
          score: t.score || 0
        })),
        duels: this.state.duels || [],
        winnerTeamId: this.state.winnerTeamId,
        goldenRound: this.state.goldenRound === true,
        myTeamId: myTeam ? myTeam.id : null,
        myOpponentId: myOpponentId,
        myOpponentName: myOpponent ? (myOpponent.name || '') : null,
        paused: this.state.paused,
        disconnectedPlayerIds: this.state.disconnectGrace ? this.state.disconnectGrace.playerIds : [],
        lastRoundOutcome: this.state.history[this.state.history.length - 1] || null,
        botParticipant: this.state.players.find((p) => p.isBot) || this.state.botParticipant || null,
        bannedBots: this.state.bannedBots || []
      }
    };
    this.send(socket, payload);
  }

  broadcastSnapshots() {
    for (const socket of this.getSockets()) {
      this.sendSnapshot(socket);
    }
  }

  handleMemberConnect(uid, isOwner, roomMembers = [], ownerIdHeader = '') {
    this.onPlayerReconnected(uid);
    const ownerMember = (roomMembers || []).find((m) => m.role === 'owner');
    if (ownerIdHeader) {
      this.state.ownerId = ownerIdHeader;
    } else if (ownerMember) {
      this.state.ownerId = ownerMember.uid || ownerMember.userId || ownerMember.id;
    } else if (isOwner && !this.state.ownerId) {
      // **`||` كانت تمنح الملكية لمن ليس مالكاً.** الشرط `isOwner || !ownerId`
      // يعني: إن لم يكن في الحالة مالك بعد، فأول متصل — ولو كان لاعباً
      // عادياً — يصير مالكاً ويثبّت معرّفه في الحالة. والترقية التلقائية
      // المشروعة واحدة فقط: **المالك الموثّق** يملأ خانة فارغة. أما غير
      // المالك فلا يملؤها أبداً، ولو بقيت فارغة فالخادم يرسلها في الطلب
      // التالي (`x-gameplanet-room-owner-id`).
      this.state.ownerId = uid;
    }
    const connectingMember = roomMembers.find((m) => m.uid === uid || m.userId === uid || m.id === uid);
    // المستمع (listener) أو من يصل أثناء مباراة جارية يبقى متفرجاً: لا يُحوَّل
    // تلقائياً إلى لاعب.
    const matchLive = this.state.status === 'in_progress' || this.state.status === 'paused';
    if (this.state.players.length < 2 && !matchLive &&
        !(connectingMember && connectingMember.isListener === true) &&
        !this.state.players.some((p) => p.id === uid)) {
      const member = connectingMember;
      const name = member?.displayName || member?.name || (isOwner ? 'المالك' : 'لاعب');
      this.state.players.push({
        id: uid,
        name,
        isBot: false,
        score: 0
      });
      this.persistState();
    }
  }

  async webSocketMessage(socket, rawMessage) {
    let messageType = 'unknown';
    try {
      const message = JSON.parse(String(rawMessage));
      messageType = message?.type || 'unknown';
      await this.handleMessage(socket, message);
    } catch (error) {
      // نسجّل نوع الرسالة الفاشلة حتى يمكن تشخيصها من wrangler tail مباشرة.
      console.error('rps_message_error', messageType, error?.stack || error);
      this.send(socket, { type: 'error', message: 'server_error', code: 'server_error' });
    }
  }

  stopMatchSafely(reason = 'stopped', extra = {}) {
    this.clearTimers();
    this.clearAlarm();
    this.clearGrace();
    if (this.state.status === 'in_progress' || this.state.status === 'paused') {
      this.state.status = 'finished';
      this.state.paused = false;
      this.state.roundState = 'idle';
      this.state.roundDeadlineAt = 0;
      this.state.roundResolveAt = 0;
      this.state.choices = {};
      for (const p of this.state.players) {
        p.score = 0;
      }
      this.resetTeamState();
      this.state.idleRounds = 0;
      this.state.pausedRemainingMs = 0;
      // السبب يُعلَن للاعبين حتى لا تنتهي المباراة بصمت.
      this.broadcast({ type: 'game_stopped', reason, ...extra });
    }
  }

  // ── ساعة الجولة: تجميد واستئناف ────────────────────────────────────────

  /// ما تبقّى من ساعة الجولة الحالية بالمللي ثانية.
  captureRemainingMs() {
    const now = Date.now();
    if (this.state.roundState === 'choosing') {
      const deadline = Number(this.state.roundDeadlineAt) || 0;
      if (deadline) return Math.max(0, deadline - now);
      return Math.max(0, (Number(this.state.remainingSeconds) || 0) * 1000);
    }
    if (this.state.roundState === 'clashing') {
      const resolveAt = Number(this.state.roundResolveAt) || 0;
      return resolveAt ? Math.max(0, resolveAt - now) : ROUND_RESOLUTION_MS;
    }
    return 0;
  }

  /// يعيد تشغيل الساعة بزحزحة المواعيد من الآن: بلا هذا يبقى موعد الجولة
  /// القديم في الماضي فتُحسم الجولة لحظة الاستئناف، أو لا تبدأ التالية أبداً.
  restoreClock(remainingMs) {
    if (this.state.status !== 'in_progress' || this.state.paused || this.state.disconnectGrace) return;
    const now = Date.now();
    const ms = Math.max(0, Number(remainingMs) || 0);
    if (this.state.roundState === 'choosing') {
      this.state.roundDeadlineAt = now + ms;
      this.state.remainingSeconds = Math.max(1, Math.ceil(ms / 1000));
      this.persistState();
      this.startTurnCountdown();
      this.scheduleBotChoice();
      this.armAlarm(this.state.roundDeadlineAt);
    } else if (this.state.roundState === 'clashing') {
      this.state.roundResolveAt = now + ms;
      this.persistState();
      this.scheduleRoundResolution(this.state.roundResolveAt);
    }
  }

  // ── انقطاع لاعب: مهلة عودة بدل إنهاء فوري ───────────────────────────────

  clearGrace() {
    clearTimeout(this.graceTimer);
    this.graceTimer = null;
    this.state.disconnectGrace = null;
    this.state.graceRemainingMs = 0;
  }

  beginDisconnectGrace(uid) {
    const existing = this.state.disconnectGrace;
    if (existing) {
      if (!existing.playerIds.includes(uid)) existing.playerIds.push(uid);
    } else {
      const frozen = this.state.paused
        ? Number(this.state.pausedRemainingMs) || 0
        : this.captureRemainingMs();
      this.clearTimers();
      this.clearAlarm();
      this.state.graceRemainingMs = frozen;
      this.state.disconnectGrace = {
        playerIds: [uid],
        expiresAt: Date.now() + DISCONNECT_GRACE_MS,
      };
      this.armGraceExpiry();
    }
    this.broadcast({
      type: 'player_disconnected',
      playerId: uid,
      playerName: (this.state.players.find((p) => p.id === uid) || {}).name || '',
      graceSeconds: Math.max(1, Math.ceil((this.state.disconnectGrace.expiresAt - Date.now()) / 1000)),
    });
    this.broadcastSnapshots();
    return this.persistState();
  }

  armGraceExpiry() {
    const grace = this.state.disconnectGrace;
    if (!grace) return;
    clearTimeout(this.graceTimer);
    const delay = Math.max(0, grace.expiresAt - Date.now());
    this.graceTimer = setTimeout(() => {
      this.expireDisconnectGrace().catch((error) =>
        console.error('rps_grace_expire_failed', error?.stack || error));
    }, delay);
    this.armAlarm(grace.expiresAt);
  }

  async expireDisconnectGrace() {
    const grace = this.state.disconnectGrace;
    if (!grace) return;
    if (Date.now() < grace.expiresAt) {
      this.armGraceExpiry();
      return;
    }
    const playerId = grace.playerIds[0];
    this.stopMatchSafely('player_disconnected', { playerId });
    this.broadcastSnapshots();
    await this.persistState();
  }

  onPlayerReconnected(uid) {
    const grace = this.state && this.state.disconnectGrace;
    if (!grace || !grace.playerIds.includes(uid)) return;
    grace.playerIds = grace.playerIds.filter((id) => id !== uid);
    this.broadcast({
      type: 'player_reconnected',
      stillWaiting: grace.playerIds.length > 0,
      paused: this.state.paused,
      playerId: uid,
      playerName: (this.state.players.find((p) => p.id === uid) || {}).name || '',
    });
    if (grace.playerIds.length > 0) {
      this.persistState();
      return;
    }
    const remaining = Number(this.state.graceRemainingMs) || 0;
    this.clearGrace();
    this.clearAlarm();
    if (this.state.paused) {
      this.state.pausedRemainingMs = remaining;
      this.persistState();
    } else {
      this.restoreClock(remaining);
    }
  }

  /** يُصفّر حقول وضع الفرق عند إيقاف المباراة أو بدء مباراة جديدة. */
  resetTeamState() {
    this.state.teamMode = 'individual';
    this.state.teams = [];
    this.state.duels = [];
    this.state.winnerTeamId = null;
    this.state.goldenRound = false;
    this.state.teamStreaks = {};
    this.state.teamBotHistories = {};
  }

  webSocketClose(socket) {
    const task = this.handleSocketClose(socket).catch((error) =>
      console.error('rps_socket_close_failed', error?.stack || error),
    );
    if (typeof this.ctx?.waitUntil === 'function') {
      this.ctx.waitUntil(task);
    }
  }

  webSocketError(socket) {
    this.webSocketClose(socket);
  }

  /**
   * يعالج انقطاع اللاعب بعد استرجاع الحالة.
   *
   * كانت هذه المعالجة مكتوبة داخل try/catch صامت يقرأ this.state مباشرة،
   * فإذا وصل الإغلاق بعد إخراج الكائن من الذاكرة فشل كل شيء بصمت: لا إيقاف
   * للمباراة ولا إبلاغ للخصم، وتبقى المباراة معلّقة إلى الأبد.
   */
  async handleSocketClose(socket) {
    const attachment = socket.deserializeAttachment() || {};
    const uid = attachment.uid;
    try { socket.close(1000, 'closed'); } catch (_) {}

    await this.ensureState(attachment.roomId || '');
    if (!uid || uid === 'anon') return;

    // لحظة استدعاء webSocketClose يكون السوكت المُغلق نفسه ما زال ضمن
    // ctx.getWebSockets()، فمطابقة المعرّف وحده تجد هذا السوكت وتستنتج أن
    // اللاعب ما زال متصلاً — فلا تتوقف المباراة أبداً وتبقى معلّقة. لذلك
    // نستثني السوكت الجاري إغلاقه بالهوية لا بالمعرّف.
    const remainingSockets = this.getSockets().filter((s) => {
      if (s === socket) return false;
      const a = s.deserializeAttachment() || {};
      return a.uid === uid;
    });
    if (remainingSockets.length > 0) return;

    const isPlaying = this.state.players.some((p) => p.id === uid && !p.isBot);
    if (isPlaying && (this.state.status === 'in_progress' || this.state.status === 'paused')) {
      // **مهلة عودة لا إنهاء فوري:** انقطاع شبكة الهاتف لثانية كان يلغي المباراة
      // ويصفّر النقاط. الآن تتجمد الجولة وننتظر عودته حتى انتهاء المهلة.
      await this.beginDisconnectGrace(uid);
      return;
    }
    // المباراة ما زالت جارية (خرج متفرج مثلاً): نعيد تسليح مؤقتات الدور
    // لأنها لا تنجو من إخراج الكائن من الذاكرة.
    this.resumeInterruptedRound();
  }

  async handleMessage(socket, message) {
    const attachment = socket.deserializeAttachment() || {};
    const uid = attachment.uid;
    // جذر المشكلة: يجب استرجاع الحالة قبل أي قراءة لها. رسائل WebSocket لا تمرّ
    // عبر fetch()، فقد يصل الطلب إلى كائن أُعيد إنشاؤه بعد إخراجه من الذاكرة
    // (WebSocket Hibernation) و this.state = null — فتكون أول قراءة لـ
    // this.state.ownerId أدناه استثناءً يصل للاعب كـ server_error عند بدء
    // المباراة أو عند طرد البوت، خصوصاً بعد فترة انتظار أو بعد مباراة سابقة.
    const rehydrated = await this.ensureState(attachment.roomId || '');
    if (rehydrated) this.resumeInterruptedRound();
    // **الملكية من الخادم وحده.** كان آخر شرط في هذا التعبير يرقّي «أول لاعب
    // بشري» إلى مالك عندما تكون `ownerId` فارغة — فمن يصل أولاً (أو من يعيد
    // الاتصال أولاً بعد إعادة إنشاء الكائن) يستحوذ على إدارة المباراة: يبدأ
    // ويوقف ويطرد. وهو نفس النمط الذي أُصلح في `clash-of-geniuses`. فالمصادر
    // الآن ثلاثة موثّقة كلها: ترويسة الخادم (`attachment.isOwner`)، أو صلاحية
    // إدارة اللعبة الممنوحة (`canManageGame`)، أو مطابقة `state.ownerId`.
    let isOwner = Boolean(
      attachment.isOwner ||
      (this.state.ownerId && uid === this.state.ownerId) ||
      (attachment.roomMembers || []).some((m) => (m.uid || m.userId || m.id) === uid && m.role === 'owner')
    );
    let canManage = Boolean(isOwner || attachment.canManageGame);
    // ── **الصلاحية المخزَّنة قد تشيخ** ────────────────────────────────────
    //
    // `attachment` لقطة لحظة فتح الاتصال. وكانت القراءة تقع **عندما تمنع
    // الصلاحية وحدها**، فسحب الصلاحية ونقل الملكية لا يسريان أبداً: القيمة
    // القديمة `true` تبقى تُصدَّق. والمنح يُشتكى منه (رفض ظاهر)، أما السحب
    // فيُنتج سماحاً لا يشتكي منه أحد. فالقراءة الآن على **كل أمر إداري**،
    // محمية بذاكرة خمس ثوانٍ في `refreshGamePermissions`، ولا تُضاف قراءة
    // إلى `make_choice` أو أي رسالة لعب.
    if (adminCommands.has(message.type)) {
      const refreshed = await refreshGamePermissions(this.env, {
        uid,
        roomId: attachment.roomId || this.state.roomId || '',
      });
      if (refreshed) {
        // **النتيجة الحية تحلّ محلّ المخزَّنة — لا تُضاف إليها بـ`||`.**
        // كان `isOwner = isOwner || refreshed.isOwner`، فمن نُقلت منه
        // الملكية يبقى مالكاً في هذا الشرط إلى الأبد.
        isOwner = refreshed.isOwner === true;
        canManage = refreshed.isOwner === true || refreshed.canManageGame === true;
        if (typeof socket.serializeAttachment === 'function') {
          try {
            socket.serializeAttachment({
              ...attachment,
              isOwner,
              canManageGame: canManage,
            });
          } catch (_) {}
        }
      }
    }

    switch (message.type) {
      case 'join':
        this.sendSnapshot(socket, uid);
        break;

      case 'start_game': {
        // **ولا ترقية تلقائية لأول لاعب بشري.** كان الشرط الأخير يمنح من يصل
        // أولاً حقّ بدء المباراة عند غياب `ownerId`، وهو استحواذ لا استحقاق.
        // البدء الآن لمن يملكه الخادم: مالك الغرفة أو من فُوّض بإدارة اللعبة.
        const canStart = Boolean(
          canManage
        );
        if (!canStart) {
          this.send(socket, { type: 'error', message: 'only_owner_can_start' });
          return;
        }
        const payload = message.payload || message;
        // ننقّي قائمة اللاعبين القادمة من العميل: أي عنصر غير صالح (null أو
        // بلا معرّف) كان يُسقط الدالة في مسار الخطأ العام فيظهر server_error
        // بدل سلوك مفهوم. القائمة المشوّهة تُتجاهل ونرجع للمسار الاحتياطي.
        const providedPlayers = Array.isArray(payload.players) ? payload.players : [];
        const normalizedProvided = providedPlayers
          .filter((p) => p && typeof p === 'object')
          .map((p) => ({
            id: String(p.id ?? p.userId ?? '').trim(),
            name: String(p.name ?? p.displayName ?? 'لاعب'),
            isBot: Boolean(p.isBot),
            botDifficulty: p.botDifficulty || 'normal',
            score: 0,
          }))
          .filter((p) => p.id.length > 0);

        // **لا نصدّق قائمة لاعبين من العميل بلا تحقق.** اللاعب البشري يجب أن
        // يكون متصلاً بالغرفة (المسار تحقق من عضويته) أو في قائمة أعضائها،
        // والبوت يجب أن يكون قد أُضيف فعلاً عبر add_bot.
        const knownIds = this.knownHumanIds(attachment);
        const knownBotIds = new Set([
          ...this.state.players.filter((p) => p.isBot).map((p) => p.id),
          ...(this.state.botParticipant ? [this.state.botParticipant.id] : []),
        ]);
        const invalidProvided = normalizedProvided.some((p) =>
          p.isBot ? !knownBotIds.has(p.id) : !knownIds.has(p.id));
        if (invalidProvided) {
          this.send(socket, { type: 'error', message: 'invalid_players' });
          return;
        }

        const target = Number(payload.targetScore) || Number(message.targetScore) || 5;
        const validTargets = [1, 3, 5, 10];
        const targetScore = validTargets.includes(target) ? target : 5;

        const requestedTeamMode = payload.teamMode === 'teams' || message.teamMode === 'teams';
        const teammateIdRaw = payload.teammateId ?? message.teammateId;
        const teammateId = typeof teammateIdRaw === 'string' ? teammateIdRaw : '';

        if (requestedTeamMode) {
          // وضع الفرق إلزامي لأربعة مشاركين بالضبط (بشر أو بشر + بوتات).
          const teamPlayers = normalizedProvided.slice(0, 4);
          if (teamPlayers.length !== 4) {
            this.send(socket, { type: 'error', message: 'cannot_start_without_four_players' });
            return;
          }
          const ownerId = this.state.ownerId || uid;
          const teams = createRpsTeams(teamPlayers, ownerId, teammateId);
          if (!teams) {
            this.send(socket, { type: 'error', message: 'invalid_team_setup' });
            return;
          }
          this.state.players = teamPlayers;
          this.state.teamMode = 'teams';
          this.state.teams = teams;
          this.state.duels = createRpsDuels(teams);
          this.state.winnerTeamId = null;
          this.state.goldenRound = false;
          this.state.teamStreaks = {};
          this.state.teamBotHistories = {};
        } else {
          // الوضع الفردي 1v1: السلوك الحالي دون أي تغيير في البروتوكول.
          this.resetTeamState();
          const hasTwoDistinctPlayers = normalizedProvided.length >= 2
            && normalizedProvided[0].id !== normalizedProvided[1].id;
          if (hasTwoDistinctPlayers) {
            this.state.players = normalizedProvided.slice(0, 2);
          } else if (this.state.players.length >= 2) {
            for (const p of this.state.players) p.score = 0;
          } else if (this.state.players.length === 1 && this.state.botParticipant) {
            const human = this.state.players[0];
            human.score = 0;
            const bot = { ...this.state.botParticipant, score: 0 };
            this.state.players = [human, bot];
          } else if (this.state.players.length < 2) {
            const otherMember = (attachment.roomMembers || []).find(
              (m) => (m.uid || m.userId || m.id) !== uid && !m.isListener,
            );
            if (otherMember) {
              const otherUid = otherMember.uid || otherMember.userId || otherMember.id;
              const otherName = otherMember.displayName || otherMember.name || 'لاعب';
              this.state.players.push({
                id: otherUid,
                name: otherName,
                isBot: false,
                score: 0,
              });
            }
          }
          if (this.state.players.length < 2) {
            this.send(socket, { type: 'error', message: 'cannot_start_with_less_than_two_players' });
            return;
          }
        }

        this.clearTimers();
        this.clearAlarm();
        this.state.paused = false;
        this.state.targetScore = targetScore;
        this.state.idleRounds = 0;
        this.state.pausedRemainingMs = 0;
        this.clearGrace();
        this.state.status = 'in_progress';
        this.state.currentRound = 0;
        this.state.winnerId = null;
        this.state.history = [];
        this.state.humanHistoryForBot = [];
        this.state.choices = {};
        for (const p of this.state.players) p.score = 0;

        const activeBot = this.state.players.find((p) => p.isBot);
        if (activeBot) {
          this.state.botParticipant = activeBot;
        }

        this.broadcast({
          type: 'game_started',
          targetScore: this.state.targetScore,
          players: this.state.players,
          teamMode: this.state.teamMode,
          teams: this.state.teams,
          duels: this.state.duels
        });
        await this.startNextRound();
        break;
      }

      case 'stop_game': {
        if (!canManage) {
          this.send(socket, { type: 'error', message: 'only_owner_can_stop' });
          return;
        }
        if (this.state.status !== 'in_progress' && this.state.status !== 'paused') return;
        this.clearTimers();
        this.clearAlarm();
        this.clearGrace();
        this.state.status = 'finished';
        this.state.paused = false;
        this.state.pausedRemainingMs = 0;
        this.state.idleRounds = 0;
        this.state.roundState = 'idle';
        this.state.roundDeadlineAt = 0;
        this.state.roundResolveAt = 0;
        this.state.choices = {};
        for (const p of this.state.players) {
          p.score = 0;
        }
        this.resetTeamState();
        this.broadcast({ type: 'game_stopped', reason: 'owner_stopped' });
        this.broadcastSnapshots();
        await this.persistState();
        break;
      }

      case 'make_choice': {
        if (this.state.status !== 'in_progress' || this.state.paused) {
          this.send(socket, { type: 'error', message: 'game_not_active' });
          return;
        }
        if (this.state.disconnectGrace) {
          this.send(socket, { type: 'error', message: 'waiting_for_reconnect' });
          return;
        }
        if (this.state.roundState !== 'choosing') {
          this.send(socket, { type: 'error', message: 'round_not_choosing' });
          return;
        }
        const player = this.state.players.find((p) => p.id === uid);
        if (!player) {
          this.send(socket, { type: 'error', message: 'spectators_cannot_choose' });
          return;
        }
        const choice = String(message.choice || message.payload?.choice || '').toLowerCase();
        if (!VALID_CHOICES.includes(choice)) {
          this.send(socket, { type: 'error', message: 'invalid_choice' });
          return;
        }
        if (this.state.choices[uid]) {
          this.send(socket, { type: 'error', message: 'already_chosen' });
          return;
        }

        this.state.choices[uid] = choice;
        this.broadcast({ type: 'choice_made', playerId: uid });
        await this.persistState();

        if (this.isTeamMode()) {
          // في وضع الفرق تُحسم الجولة عندما يختار الأربعة جميعاً (نافذة واحدة).
          if (this.allActivePlayersChosen()) {
            await this.resolveTeamRound();
          }
        } else if (Object.keys(this.state.choices).length >= 2) {
          await this.resolveClash();
        }
        break;
      }

      case 'pause_game': {
        if (!canManage) {
          this.send(socket, { type: 'error', message: 'only_owner_can_pause' });
          return;
        }
        if (this.state.status !== 'in_progress' || this.state.paused) return;
        // نحفظ ما تبقّى من ساعة الجولة (أو ساعة الانتظار المجمَّدة) لنزحزح
        // المواعيد عند الاستئناف بدل ترك موعد قديم في الماضي.
        this.state.pausedRemainingMs = this.state.disconnectGrace
          ? Number(this.state.graceRemainingMs) || 0
          : this.captureRemainingMs();
        this.state.paused = true;
        this.clearTimers();
        if (this.state.disconnectGrace) {
          this.armGraceExpiry();
        } else {
          this.clearAlarm();
        }
        this.broadcast({ type: 'game_paused' });
        await this.persistState();
        break;
      }

      case 'resume_game': {
        if (!canManage) {
          this.send(socket, { type: 'error', message: 'only_owner_can_resume' });
          return;
        }
        if (!this.state.paused) return;
        this.state.paused = false;
        const remainingMs = Number(this.state.pausedRemainingMs) || 0;
        this.state.pausedRemainingMs = 0;
        if (this.state.disconnectGrace) {
          // ما زلنا ننتظر عودة لاعب: الساعة تبقى مجمَّدة.
          this.state.graceRemainingMs = remainingMs;
        }
        this.restoreClock(remainingMs);
        if (!this.state.disconnectGrace) this.broadcast({ type: 'game_resumed' });
        this.broadcastSnapshots();
        await this.persistState();
        break;
      }

      case 'add_bot': {
        if (!isOwner) {
          this.send(socket, { type: 'error', message: 'only_owner_can_add_bot' });
          return;
        }
        if (this.state.status === 'in_progress') {
          this.send(socket, { type: 'error', message: 'cannot_add_bot_during_match' });
          return;
        }
        const difficulty = message.difficulty || message.payload?.difficulty || 'normal';
        // اللغة كانت تُقرأ من قائمة أعضاء لا تحمل حقل locale أصلاً، فكانت تعود
        // دائماً إلى العربية. الآن يرسلها العميل كما في كرة الهدف، مع locale
        // العضو كاحتياط.
        const locale = normalizeBotLocale(
          message.languageCode ||
            message.payload?.languageCode ||
            attachment.roomMembers?.[0]?.locale ||
            'ar',
        );
        const bannedIds = this.state.bannedBotIds || [];
        const activeBotIds = this.state.players.filter((p) => p.isBot).map((p) => p.id);
        // كتالوج موحّد لجميع الألعاب من game_bots.js بدل نسخ مكررة.
        const bot = chooseRandomBot(locale, [...bannedIds, ...activeBotIds], difficulty);
        if (!bot) {
          this.send(socket, {
            type: 'error',
            message: 'all_bots_banned',
          });
          return;
        }
        const botPlayer = {
          ...publicBot(bot),
          name: bot.displayName,
          isBot: true,
          botDifficulty: difficulty,
          score: 0,
        };
        // Maximum 4 participants total (humans + bots).
        // In a lobby with only 1 human (the owner), allow up to 3 bots (for 2v2).
        // In a lobby with 2 humans, allow 2 bots. Etc.
        const humans = this.state.players.filter((p) => !p.isBot);
        const currentBots = this.state.players.filter((p) => p.isBot);
        const maxBots = Math.max(1, 4 - humans.length);
        if (currentBots.length >= maxBots) {
          // Already at max bots: replace the last-added bot with the new one.
          this.state.players = [...humans, ...currentBots.slice(0, maxBots - 1), botPlayer];
        } else {
          // Room for one more bot.
          this.state.players = [...humans, ...currentBots, botPlayer];
        }
        this.state.botParticipant = botPlayer;
        this.broadcast({ type: 'bot_added', bot: botPlayer });

        this.broadcastSnapshots();
        await this.persistState();

        if (this.state.status === 'in_progress' && this.state.roundState === 'choosing') {
          this.scheduleBotChoice();
        }
        break;
      }

      case 'remove_bot': {
        if (!isOwner) {
          this.send(socket, { type: 'error', message: 'only_owner_can_remove_bot' });
          return;
        }
        const targetBotId = String(message.botId || message.payload?.botId || '').trim();
        let botIndex = -1;
        if (targetBotId) {
          botIndex = this.state.players.findIndex((p) => p.isBot && p.id === targetBotId);
        } else {
          for (let i = this.state.players.length - 1; i >= 0; i -= 1) {
            if (this.state.players[i].isBot) {
              botIndex = i;
              break;
            }
          }
        }
        const fallbackBot =
          this.state.botParticipant &&
          (!targetBotId || this.state.botParticipant.id === targetBotId)
            ? this.state.botParticipant
            : null;
        if (botIndex === -1 && !fallbackBot) {
          this.send(socket, { type: 'error', message: 'no_bot_present' });
          return;
        }
        let removedId = '';
        let removedBot = null;
        if (botIndex !== -1) {
          removedBot = this.state.players.splice(botIndex, 1)[0];
          removedId = removedBot.id;
          delete this.state.choices[removedBot.id];
        } else if (fallbackBot) {
          removedBot = fallbackBot;
          removedId = fallbackBot.id;
        }
        const remainingBots = this.state.players.filter((p) => p.isBot);
        if (remainingBots.length === 0) {
          clearTimeout(this.botTimer);
          this.botTimer = null;
          this.clearTeamBotTimers();
        }
        if (this.state.status === 'in_progress' || this.state.status === 'paused') {
          this.stopMatchSafely('bot_removed');
        }
        if (this.state.status === 'finished' || this.state.status === 'stopped') {
          this.state.status = 'waiting';
          this.state.roundState = 'idle';
          this.state.currentRound = 0;
          this.state.winnerId = null;
          this.state.roundDeadlineAt = 0;
          this.state.roundResolveAt = 0;
          this.state.choices = {};
          for (const p of this.state.players) {
            p.score = 0;
          }
          this.resetTeamState();
        }
        this.state.botParticipant = remainingBots[0] || null;
        this.broadcast({
          type: 'bot_removed',
          botId: removedId,
          ...(removedBot ? { bot: removedBot } : {}),
        });
        this.broadcastSnapshots();
        await this.persistState();
        break;
      }

      case 'ban_bot': {
        if (!isOwner) {
          this.send(socket, { type: 'error', message: 'only_owner_can_ban_bot' });
          return;
        }
        const targetBotId = String(message.botId || message.payload?.botId || '').trim();
        let botIndex = -1;
        if (targetBotId) {
          botIndex = this.state.players.findIndex((p) => p.isBot && p.id === targetBotId);
        } else {
          for (let i = this.state.players.length - 1; i >= 0; i -= 1) {
            if (this.state.players[i].isBot) {
              botIndex = i;
              break;
            }
          }
        }
        let botObj =
          this.state.botParticipant &&
          (!targetBotId || this.state.botParticipant.id === targetBotId)
            ? this.state.botParticipant
            : null;
        if (botIndex !== -1) {
          const removed = this.state.players.splice(botIndex, 1)[0];
          botObj = removed;
          delete this.state.choices[removed.id];
        }
        const remainingBots = this.state.players.filter((p) => p.isBot);
        const finalBotId = targetBotId || botObj?.id || 'rps_bot';
        const finalBotName = botObj?.displayName || botObj?.name || 'بوت محظور';
        const bannedEntry = { id: finalBotId, displayName: finalBotName, name: finalBotName, isBot: true };
        this.state.bannedBotIds = [...new Set([...(this.state.bannedBotIds || []), finalBotId])];
        this.state.bannedBots = [
          ...(this.state.bannedBots || []).filter((b) => b.id !== finalBotId),
          bannedEntry,
        ];
        if (remainingBots.length === 0) {
          clearTimeout(this.botTimer);
          this.botTimer = null;
          this.clearTeamBotTimers();
        }
        if (this.state.status === 'in_progress' || this.state.status === 'paused') {
          this.stopMatchSafely('bot_removed');
        }
        if (this.state.status === 'finished' || this.state.status === 'stopped') {
          this.state.status = 'waiting';
          this.state.roundState = 'idle';
          this.state.currentRound = 0;
          this.state.winnerId = null;
          this.state.roundDeadlineAt = 0;
          this.state.roundResolveAt = 0;
          this.state.choices = {};
          for (const p of this.state.players) {
            p.score = 0;
          }
          this.resetTeamState();
        }
        this.state.botParticipant = remainingBots[0] || null;
        this.broadcast({ type: 'bot_room_banned', botId: finalBotId, bot: bannedEntry, bannedBots: this.state.bannedBots });
        this.broadcastSnapshots();
        await this.persistState();
        break;
      }

      case 'unban_bot': {
        if (!isOwner) {
          this.send(socket, { type: 'error', message: 'only_owner_can_unban_bot' });
          return;
        }
        const targetBotId = message.botId || message.payload?.botId;
        if (targetBotId) {
          this.state.bannedBotIds = (this.state.bannedBotIds || []).filter((id) => id !== targetBotId);
          this.state.bannedBots = (this.state.bannedBots || []).filter((b) => b.id !== targetBotId);
          this.broadcast({ type: 'bot_room_unbanned', botId: targetBotId, bannedBots: this.state.bannedBots });
          this.broadcastSnapshots();
          await this.persistState();
        }
        break;
      }

      case 'remove_player': {
        const targetId = message.playerId || message.payload?.playerId;
        if (!targetId) return;
        const isSelf = uid === targetId;
        if (!isOwner && !isSelf) {
          this.send(socket, { type: 'error', message: 'forbidden' });
          return;
        }
        const voluntaryLeave =
          isSelf &&
          (message.voluntaryLeave === true ||
            message.payload?.voluntaryLeave === true);
        await this.applyMemberRemoval(targetId, { voluntaryLeave });
        break;
      }

      case 'set_spectator': {
        const targetId = message.playerId || message.payload?.playerId;
        const targetIsSpectator = message.isSpectator === true || message.payload?.isSpectator === true;
        if (!targetId) return;
        if (!canManage && uid !== targetId) {
          this.send(socket, { type: 'error', message: 'forbidden' });
          return;
        }
        if (targetIsSpectator) {
          const pIndex = this.state.players.findIndex((p) => p.id === targetId);
          if (pIndex !== -1) {
            this.state.players.splice(pIndex, 1);
            delete this.state.choices[targetId];
            if (this.state.status === 'in_progress' || this.state.status === 'paused') {
              this.stopMatchSafely('player_became_spectator', { playerId: targetId });
            }
          }
        }
        this.broadcast({ type: 'player_role_changed', playerId: targetId, isSpectator: targetIsSpectator, players: this.state.players });
        this.broadcastSnapshots();
        await this.persistState();
        break;
      }

      case 'transfer_ownership': {
        if (!isOwner) {
          this.send(socket, { type: 'error', message: 'only_owner_can_transfer' });
          return;
        }
        const newOwnerId = message.newOwnerId || message.payload?.newOwnerId;
        if (!newOwnerId) return;
        if (!this.knownHumanIds(attachment).has(newOwnerId)) {
          this.send(socket, { type: 'error', message: 'invalid_new_owner' });
          return;
        }
        this.state.ownerId = newOwnerId;
        for (const s of this.getSockets()) {
          const a = s.deserializeAttachment() || {};
          a.isOwner = (a.uid === newOwnerId);
          if (a.uid === uid) a.canManageGame = false;
          a.roomMembers = (a.roomMembers || []).map((m) => ({
            ...m,
            role: (m.uid || m.userId || m.id) === newOwnerId
              ? 'owner' : (m.role === 'owner' ? 'member' : m.role),
          }));
          s.serializeAttachment(a);
        }
        this.broadcast({ type: 'ownership_transferred', newOwnerId });
        this.broadcastSnapshots();
        await this.persistState();
        break;
      }

      case 'replace_player': {
        if (!isOwner) {
          this.send(socket, { type: 'error', message: 'only_owner_can_replace' });
          return;
        }
        const payload = message.payload || message;
        const outgoingId = payload.outgoingPlayerId;
        const incomingId = payload.incomingPlayerId;
        const incomingName = payload.incomingPlayerName || 'لاعب جديد';

        if (this.state.status === 'finished') {
          this.send(socket, { type: 'error', message: 'match_already_finished' });
          return;
        }
        const outgoingIndex = this.state.players.findIndex((p) => p.id === outgoingId);
        if (outgoingIndex === -1) {
          this.send(socket, { type: 'error', message: 'outgoing_player_not_in_match' });
          return;
        }
        if (this.state.players.some((p) => p.id === incomingId)) {
          this.send(socket, { type: 'error', message: 'incoming_player_already_active' });
          return;
        }
        if (!incomingId || !this.knownHumanIds(attachment).has(incomingId)) {
          this.send(socket, { type: 'error', message: 'incoming_player_not_in_room' });
          return;
        }

        const outgoingPlayer = this.state.players[outgoingIndex];
        const previousScore = outgoingPlayer.score || 0;
        const previousChoice = this.state.choices[outgoingId];

        this.state.players[outgoingIndex] = {
          id: incomingId,
          name: incomingName,
          isBot: false,
          score: previousScore
        };

        if (previousChoice) {
          this.state.choices[incomingId] = previousChoice;
          delete this.state.choices[outgoingId];
        }

        // **ووضع الفرق يُحدَّث معه — لا `players` وحدها.**
        //
        // كان الاستبدال يغيّر `state.players` ويترك `state.teams` و
        // `state.duels` تحملان المعرّف القديم. فـ`computeTeamDuelResults`
        // تقرأ اختيار `outgoingId` (لم يعد موجوداً ⇒ `undefined`)، فتُحسب
        // المبارزة لصالح الخصم، ويُعلَن البديل خاسراً بانتهاء المهلة في كل
        // جولة — وهو يلعب فعلاً. الخطأ يبدو «فوزاً مقنعاً» فلا يُشتبه به.
        if (Array.isArray(this.state.teams)) {
          const namesById = new Map(this.state.players.map((p) => [p.id, p.name]));
          this.state.teams = this.state.teams.map((team) => {
            const memberIds = (team.memberIds || [])
              .map((id) => (id === outgoingId ? incomingId : id));
            return {
              ...team,
              memberIds,
              name: memberIds.map((id) => namesById.get(id) || id).join(' / '),
            };
          });
        }
        if (Array.isArray(this.state.duels)) {
          this.state.duels = this.state.duels.map((duel) => ({
            ...duel,
            playerOneId: duel.playerOneId === outgoingId ? incomingId : duel.playerOneId,
            playerTwoId: duel.playerTwoId === outgoingId ? incomingId : duel.playerTwoId,
          }));
        }
        // **وتاريخ البوت المرتبط بالمعرّف القديم ينتقل إلى البديل.** التاريخ
        // مفتاحه معرّف اللاعب، فبقاؤه على القديم يجعل تنبؤ البوت يبدأ من
        // صفر ضد خصم «جديد» لم يلعب، وهو عكس ما يفعله الاستبدال: نفس المقعد
        // ونفس النقاط.
        if (this.state.teamBotHistories &&
            Object.prototype.hasOwnProperty.call(this.state.teamBotHistories, outgoingId)) {
          this.state.teamBotHistories[incomingId] =
            this.state.teamBotHistories[outgoingId];
          delete this.state.teamBotHistories[outgoingId];
        }

        this.broadcast({
          type: 'player_replaced',
          outgoingPlayerId: outgoingId,
          incomingPlayerId: incomingId,
          incomingPlayerName: incomingName
        });
        this.broadcastSnapshots();
        await this.persistState();
        break;
      }

      default:
        this.send(socket, { type: 'error', message: 'unknown_message_type' });
        break;
    }
  }

  async startNextRound() {
    if (this.isTeamMode()) {
      await this.startNextTeamRound();
      return;
    }
    this.clearTimers();
    this.state.currentRound += 1;
    this.state.roundState = 'choosing';
    this.state.remainingSeconds = TURN_TIMEOUT_SECONDS;
    // نحفظ موعد انتهاء الدور: setTimeout/setInterval لا ينجوان من إخراج الكائن
    // من الذاكرة، فالموعد المخزَّن هو ما يسمح باستئناف الدور بعد العودة.
    this.state.roundDeadlineAt = Date.now() + TURN_TIMEOUT_SECONDS * 1000;
    this.state.roundResolveAt = 0;
    this.state.choices = {};

    this.broadcastSnapshots();
    this.broadcast({
      type: 'turn_timer',
      remainingSeconds: this.state.remainingSeconds,
      round: this.state.currentRound,
      roundStart: true
    });
    await this.persistState();

    this.scheduleBotChoice();
    this.startTurnCountdown();
    this.armAlarm(this.state.roundDeadlineAt);
  }

  /** بدء جولة فريق: نفس نافذة الـ10 ثوان، ومبارزتان متوازيتان. */
  async startNextTeamRound() {
    this.clearTimers();
    this.state.currentRound += 1;
    this.state.roundState = 'choosing';
    this.state.remainingSeconds = TURN_TIMEOUT_SECONDS;
    this.state.roundDeadlineAt = Date.now() + TURN_TIMEOUT_SECONDS * 1000;
    this.state.roundResolveAt = 0;
    this.state.choices = {};

    this.broadcastSnapshots();
    this.broadcast({
      type: 'turn_timer',
      remainingSeconds: this.state.remainingSeconds,
      round: this.state.currentRound,
      roundStart: true,
      teamMode: 'teams',
      goldenRound: this.state.goldenRound === true,
      duels: this.state.duels
    });
    await this.persistState();

    this.scheduleTeamBotChoices();
    this.startTurnCountdown();
    this.armAlarm(this.state.roundDeadlineAt);
  }

  /**
   * يعيد تسليح مؤقتات الجولة بعد عودة الكائن من إخراج الذاكرة، أو يحسم ما فات
   * موعده فوراً. من دونها تتجمد المباراة: لا انتهاء دور ولا حركة بوت تلقائية.
   */
  resumeInterruptedRound() {
    if (this.state && this.state.disconnectGrace &&
        (this.state.status === 'in_progress' || this.state.status === 'paused')) {
      // الجولة مجمَّدة: لا نحسم شيئاً قبل عودة اللاعب أو انتهاء المهلة.
      if (Date.now() >= this.state.disconnectGrace.expiresAt) {
        this.expireDisconnectGrace().catch((error) =>
          console.error('rps_grace_expire_failed', error?.stack || error));
      } else {
        this.armGraceExpiry();
      }
      return;
    }
    if (!this.state || this.state.status !== 'in_progress' || this.state.paused) return;

    if (this.state.roundState === 'clashing') {
      const resolveAt = Number(this.state.roundResolveAt) || 0;
      if (resolveAt && Date.now() >= resolveAt) {
        this.startNextRound().catch((error) =>
          console.error('rps_resume_next_round_failed', error?.stack || error),
        );
      } else {
        this.scheduleRoundResolution(resolveAt);
      }
      return;
    }

    if (this.state.roundState !== 'choosing') return;

    const deadline = Number(this.state.roundDeadlineAt) || 0;
    if (deadline && Date.now() >= deadline) {
      this.handleTurnTimeout().catch((error) =>
        console.error('rps_resume_timeout_failed', error?.stack || error),
      );
      return;
    }
    if (deadline) {
      // نعيد ضبط العدّاد على الوقت المتبقي الحقيقي لا على قيمة قديمة.
      this.state.remainingSeconds = Math.max(1, Math.ceil((deadline - Date.now()) / 1000));
    }
    this.startTurnCountdown();
    this.scheduleBotChoice();
    this.armAlarm(deadline);
  }

  scheduleRoundResolution(resolveAt) {
    clearTimeout(this.roundResolutionTimer);
    const target = Number(resolveAt) || 0;
    const delay = target ? Math.max(0, target - Date.now()) : ROUND_RESOLUTION_MS;
    this.roundResolutionTimer = setTimeout(async () => {
      if (this.state.status === 'in_progress' && !this.state.paused) {
        await this.startNextRound();
      }
    }, delay);
    this.armAlarm(target);
  }

  /** منبّه يوقظ الكائن بعد إخراجه من الذاكرة ليكمل الدور أو الجولة المعلّقة. */
  armAlarm(at) {
    const when = Number(at) || 0;
    if (!when || typeof this.ctx?.storage?.setAlarm !== 'function') return;
    this.ctx.storage.setAlarm(when).catch((error) =>
      console.error('rps_set_alarm_failed', error?.stack || error),
    );
  }

  clearAlarm() {
    if (typeof this.ctx?.storage?.deleteAlarm !== 'function') return;
    this.ctx.storage.deleteAlarm().catch(() => {});
  }

  async alarm() {
    await this.ensureState();
    this.resumeInterruptedRound();
  }

  scheduleBotChoice() {
    if (this.isTeamMode()) {
      this.scheduleTeamBotChoices();
      return;
    }
    const bot = this.state.players.find((p) => p.isBot);
    if (!bot || this.state.choices[bot.id]) return;

    const delayMs = bot.botDifficulty === 'hard' ? 2000 : 1000;
    clearTimeout(this.botTimer);
    this.botTimer = setTimeout(async () => {
      if (this.state.status !== 'in_progress' || this.state.paused || this.state.roundState !== 'choosing') {
        return;
      }
      let botChoice;
      if (bot.botDifficulty === 'hard') {
        botChoice = predictChampionMove(this.state.humanHistoryForBot);
      } else {
        botChoice = VALID_CHOICES[Math.floor(Math.random() * VALID_CHOICES.length)];
      }
      this.state.choices[bot.id] = botChoice;
      this.broadcast({ type: 'choice_made', playerId: bot.id });
      await this.persistState();

      if (Object.keys(this.state.choices).length >= 2) {
        await this.resolveClash();
      }
    }, delayMs);
  }

  /**
   * جدولة اختيار كل بوت في وضع الفرق. البوت الصعب يقرأ تاريخ خصمه المباشر في
   * المبارزة (teamBotHistories) بدل تاريخ 1v1 العام.
   */
  scheduleTeamBotChoices() {
    this.clearTeamBotTimers();
    const bots = this.state.players.filter((p) => p.isBot);
    for (const bot of bots) {
      if (this.state.choices[bot.id]) continue;
      const delayMs = bot.botDifficulty === 'hard' ? 2000 : 1000;
      const timer = setTimeout(async () => {
        if (this.state.status !== 'in_progress' || this.state.paused || this.state.roundState !== 'choosing') {
          return;
        }
        let botChoice;
        if (bot.botDifficulty === 'hard') {
          botChoice = predictChampionMove(this.state.teamBotHistories[bot.id] || []);
        } else {
          botChoice = VALID_CHOICES[Math.floor(Math.random() * VALID_CHOICES.length)];
        }
        this.state.choices[bot.id] = botChoice;
        this.broadcast({ type: 'choice_made', playerId: bot.id });
        await this.persistState();

        if (this.isTeamMode() && this.allActivePlayersChosen()) {
          await this.resolveTeamRound();
        }
      }, delayMs);
      this.botTimers.push(timer);
    }
  }

  clearTeamBotTimers() {
    for (const timer of this.botTimers) clearTimeout(timer);
    this.botTimers = [];
  }

  startTurnCountdown() {
    clearInterval(this.turnTimerInterval);
    this.turnTimerInterval = setInterval(async () => {
      if (this.state.paused || this.state.status !== 'in_progress' || this.state.roundState !== 'choosing') {
        return;
      }
      this.state.remainingSeconds -= 1;
      this.broadcast({
        type: 'turn_timer',
        remainingSeconds: this.state.remainingSeconds,
        round: this.state.currentRound
      });

      if (this.state.remainingSeconds <= 0) {
        clearInterval(this.turnTimerInterval);
        await this.handleTurnTimeout();
      }
    }, 1000);
  }

  resumeRoundTimer() {
    if (this.state.roundState === 'choosing' && this.state.remainingSeconds > 0) {
      this.startTurnCountdown();
      this.scheduleBotChoice();
      this.armAlarm(this.state.roundDeadlineAt);
    }
  }

  async handleTurnTimeout() {
    // حماية من الحسم المزدوج: قد تصل مهلة الدور ومؤقت الحسم في اللحظة نفسها.
    if (this.state.roundState !== 'choosing') return;

    if (this.isTeamMode()) {
      await this.handleTeamTurnTimeout();
      return;
    }

    // اللاعب الذي انتهى وقته بلا اختيار يخسر الجولة، والنقطة تذهب للخصم مباشرة.
    // كان السلوك السابق يمنح اللاعب المتراخي حركة عشوائية، فقد يفوز بالجولة
    // رغم أنه لم يلعب إطلاقاً — وهذا غير عادل ومعاكس لتوقّع اللاعبين.
    const timedOutPlayers = this.state.players.filter(
      (p) => !this.state.choices[p.id],
    );

    if (timedOutPlayers.length > 0 && timedOutPlayers.length < this.state.players.length) {
      await this.resolveTimeoutForfeit(timedOutPlayers);
      return;
    }

    // كل اللاعبين تجاهلوا الجولة: كانت تُملأ بحركات عشوائية فيحرز أحدهم نقطة
    // دون أن يلعب. الآن تُعاد الجولة بلا نقاط (كما في وضع الفرق).
    await this.replayRound();
  }

  /**
   * يحسم جولة انتهى وقتها بمنح النقطة لمن اختار في الوقت المحدد.
   *
   * نُسجّل الجولة في السجل باختيار الخصم فقط، ونُبلّغ بنفس رسالة كشف الجولة
   * (`clash_revealed`) مع سبب واضح (`reason: 'timeout'`) حتى يتمكن العميل من
   * نطق «انتهى وقتك» بدل نطق حركة لم تُلعب.
   */
  async resolveTimeoutForfeit(timedOutPlayers) {
    if (this.state.roundState !== 'choosing') return;
    this.clearTimers();
    this.clearAlarm();
    this.state.roundState = 'clashing';
    this.state.idleRounds = 0;

    const p1 = this.state.players[0];
    const p2 = this.state.players[1];
    if (!p1 || !p2) {
      this.state.status = 'waiting';
      this.state.roundState = 'idle';
      this.state.choices = {};
      this.state.roundDeadlineAt = 0;
      this.state.roundResolveAt = 0;
      this.broadcastSnapshots();
      await this.persistState();
      return;
    }

    const timedOutIds = new Set(timedOutPlayers.map((p) => p.id));
    // الخصم هو اللاعب الذي اختار فعلاً في الوقت المحدد.
    const winner = [p1, p2].find((p) => !timedOutIds.has(p.id));
    if (!winner) {
      // لا فائز واضح (الطرفان انتهى وقتهما): تُعاد الجولة بلا نقاط.
      this.state.roundState = 'choosing';
      await this.replayRound();
      return;
    }

    winner.score = (winner.score || 0) + 1;

    const roundRecord = {
      round: this.state.currentRound,
      choices: { ...this.state.choices },
      winnerId: winner.id,
      clashType: 'timeout',
      reason: 'timeout',
      timedOutPlayerId: timedOutPlayers[0].id,
    };
    this.state.history.push(roundRecord);

    const humanPlayer = this.state.players.find((p) => !p.isBot);
    const botPlayer = this.state.players.find((p) => p.isBot);
    if (humanPlayer && botPlayer) {
      const humanChoice = this.state.choices[humanPlayer.id] || null;
      const botChoice = this.state.choices[botPlayer.id] || null;
      const outcome = winner.id === humanPlayer.id
        ? 'win'
        : winner.id === botPlayer.id
          ? 'loss'
          : 'draw';
      this.state.humanHistoryForBot.push({ humanChoice, botChoice, outcome });
    }

    const scores = { [p1.id]: p1.score, [p2.id]: p2.score };

    this.broadcast({
      type: 'clash_revealed',
      round: this.state.currentRound,
      choices: this.state.choices,
      winnerId: winner.id,
      clashType: 'timeout',
      reason: 'timeout',
      timedOutPlayerId: timedOutPlayers[0].id,
      scores,
      targetScore: this.state.targetScore,
    });

    if (p1.score >= this.state.targetScore || p2.score >= this.state.targetScore) {
      const matchWinnerId = p1.score >= this.state.targetScore ? p1.id : p2.id;
      this.clearTimers();
      this.clearAlarm();
      this.state.status = 'finished';
      this.state.winnerId = matchWinnerId;
      this.state.roundState = 'idle';
      this.state.roundDeadlineAt = 0;
      this.state.roundResolveAt = 0;
      this.broadcast({
        type: 'match_finished',
        winnerId: matchWinnerId,
        scores,
      });
      this.broadcastSnapshots();
      await this.persistState();
    } else {
      this.state.roundResolveAt = Date.now() + ROUND_RESOLUTION_MS;
      await this.persistState();
      this.scheduleRoundResolution(this.state.roundResolveAt);
    }
  }

  async resolveClash() {
    if (this.isTeamMode()) {
      await this.resolveTeamRound();
      return;
    }
    // نفس الحماية: اختيار اللاعب ومؤقت البوت والمهلة قد تتصادم، ولا يجوز أن
    // تُحتسب الجولة والنقاط مرتين.
    if (this.state.roundState !== 'choosing') return;
    this.clearTimers();
    this.clearAlarm();
    this.state.roundState = 'clashing';
    this.state.idleRounds = 0;

    const p1 = this.state.players[0];
    const p2 = this.state.players[1];
    if (!p1 || !p2) {
      // حالة مشوّهة لا يمكن حسمها؛ نعيد الردهة إلى الانتظار بدل رمي استثناء
      // يصل للاعب على شكل server_error.
      this.state.status = 'waiting';
      this.state.roundState = 'idle';
      this.state.choices = {};
      this.state.roundDeadlineAt = 0;
      this.state.roundResolveAt = 0;
      this.broadcastSnapshots();
      await this.persistState();
      return;
    }
    const choice1 = this.state.choices[p1.id];
    const choice2 = this.state.choices[p2.id];

    const clash = evaluateRpsClash(choice1, choice2);
    let roundWinnerId = null;

    if (clash.winner === 'playerA') {
      roundWinnerId = p1.id;
      p1.score = (p1.score || 0) + 1;
    } else if (clash.winner === 'playerB') {
      roundWinnerId = p2.id;
      p2.score = (p2.score || 0) + 1;
    }

    const roundRecord = {
      round: this.state.currentRound,
      choices: { ...this.state.choices },
      winnerId: roundWinnerId,
      clashType: clash.clashType
    };
    this.state.history.push(roundRecord);

    const humanPlayer = this.state.players.find((p) => !p.isBot);
    const botPlayer = this.state.players.find((p) => p.isBot);
    if (humanPlayer && botPlayer) {
      const humanChoice = this.state.choices[humanPlayer.id];
      const botChoice = this.state.choices[botPlayer.id];
      const outcome = roundWinnerId === humanPlayer.id ? 'win' : roundWinnerId === botPlayer.id ? 'loss' : 'draw';
      this.state.humanHistoryForBot.push({ humanChoice, botChoice, outcome });
    }

    const scores = {
      [p1.id]: p1.score,
      [p2.id]: p2.score
    };

    this.broadcast({
      type: 'clash_revealed',
      round: this.state.currentRound,
      choices: this.state.choices,
      winnerId: roundWinnerId,
      clashType: clash.clashType,
      scores,
      targetScore: this.state.targetScore
    });

    if (p1.score >= this.state.targetScore || p2.score >= this.state.targetScore) {
      const matchWinnerId = p1.score >= this.state.targetScore ? p1.id : p2.id;
      this.clearTimers();
      this.clearAlarm();
      this.state.status = 'finished';
      this.state.winnerId = matchWinnerId;
      this.state.roundState = 'idle';
      this.state.roundDeadlineAt = 0;
      this.state.roundResolveAt = 0;
      this.broadcast({
        type: 'match_finished',
        winnerId: matchWinnerId,
        scores
      });
      this.broadcastSnapshots();
      await this.persistState();
    } else {
      // نحفظ موعد الجولة التالية ونضبط منبّهاً احتياطياً: لو أُخرج الكائن من
      // الذاكرة خلال هذه الفترة لاستأنف alarm() الجولة بدل أن تتجمد المباراة.
      this.state.roundResolveAt = Date.now() + ROUND_RESOLUTION_MS;
      await this.persistState();
      this.scheduleRoundResolution(this.state.roundResolveAt);
    }
  }

  /**
   * يحسب نتيجة المبارزتين في الجولة من الاختيارات الحالية.
   *
   * عند غياب اختيار أحد طرفي المبارزة (مهلة) تُمنح النقطة لخصمه المباشر؛ وعند
   * غياب الطرفين معاً تُلغى المبارزة بلا نقاط — فلا حركة عشوائية للمتراخي.
   */
  computeTeamDuelResults() {
    const results = [];
    for (const duel of this.state.duels) {
      const p1 = duel.playerOneId;
      const p2 = duel.playerTwoId;
      const c1 = this.state.choices[p1];
      const c2 = this.state.choices[p2];
      const result = {
        playerOneId: p1,
        playerTwoId: p2,
        winnerId: null,
        winnerTeamId: null,
        clashType: 'cancelled',
        cancelled: true,
        choices: {},
      };
      if (c1) result.choices[p1] = c1;
      if (c2) result.choices[p2] = c2;

      if (c1 && c2) {
        const clash = evaluateRpsClash(c1, c2);
        result.clashType = clash.clashType;
        result.cancelled = false;
        if (clash.winner === 'playerA') result.winnerId = p1;
        else if (clash.winner === 'playerB') result.winnerId = p2;
      } else if (c1 && !c2) {
        result.winnerId = p1;
        result.clashType = 'timeout';
        result.reason = 'timeout';
        result.timedOutPlayerId = p2;
        result.cancelled = false;
      } else if (!c1 && c2) {
        result.winnerId = p2;
        result.clashType = 'timeout';
        result.reason = 'timeout';
        result.timedOutPlayerId = p1;
        result.cancelled = false;
      }

      if (result.winnerId) {
        const team = this.teamForPlayer(result.winnerId);
        result.winnerTeamId = team ? team.id : null;
      }
      results.push(result);
    }
    return results;
  }

  /** حسم جولة فريق اكتملت اختيارات الأربعة جميعاً. */
  async resolveTeamRound() {
    if (this.state.roundState !== 'choosing') return;
    const results = this.computeTeamDuelResults();
    await this.applyAndFinalizeTeamRound(results);
  }

  /** مهلة جولة فريق: يحسم كل مبارزة على حدة بعدل الفريق. */
  async handleTeamTurnTimeout() {
    if (this.state.roundState !== 'choosing') return;
    // الأربعة انتهى وقتهم معاً: الجولة كلها تُلغى وتُعاد بلا نقاط.
    if (this.state.players.every((p) => !this.state.choices[p.id])) {
      await this.replayTeamRound();
      return;
    }
    const results = this.computeTeamDuelResults();
    await this.applyAndFinalizeTeamRound(results);
  }

  /** إعادة الجولة نفسها بلا زيادة رقمها عندما تنتهي مهلة الأربعة جميعاً. */
  async replayTeamRound() {
    await this.replayRound();
  }

  /**
   * يعيد الجولة (1v1 أو فرق) حين يتجاهلها الجميع: بلا نقاط وبلا حركات
   * عشوائية. وبعد `MAX_IDLE_ROUNDS` جولات متتالية بلا أي لاعب تتوقف المباراة
   * بسبب واضح بدل أن تدور إلى الأبد.
   */
  async replayRound() {
    this.clearTimers();
    this.clearAlarm();
    this.state.idleRounds = (Number(this.state.idleRounds) || 0) + 1;
    if (this.state.idleRounds >= MAX_IDLE_ROUNDS) {
      this.stopMatchSafely('inactivity');
      this.broadcastSnapshots();
      await this.persistState();
      return;
    }
    const teamMode = this.isTeamMode();
    this.state.roundState = 'choosing';
    this.state.remainingSeconds = TURN_TIMEOUT_SECONDS;
    this.state.roundDeadlineAt = Date.now() + TURN_TIMEOUT_SECONDS * 1000;
    this.state.roundResolveAt = 0;
    this.state.choices = {};

    this.broadcast({
      type: 'round_replayed',
      round: this.state.currentRound,
      reason: 'all_timeout',
      goldenRound: this.state.goldenRound === true,
    });
    this.broadcastSnapshots();
    const timer = {
      type: 'turn_timer',
      remainingSeconds: this.state.remainingSeconds,
      round: this.state.currentRound,
      roundStart: true,
    };
    if (teamMode) {
      timer.teamMode = 'teams';
      timer.goldenRound = this.state.goldenRound === true;
      timer.duels = this.state.duels;
    }
    this.broadcast(timer);
    await this.persistState();

    this.scheduleBotChoice();
    this.startTurnCountdown();
    this.armAlarm(this.state.roundDeadlineAt);
  }

  /** يطبّق نقاط المبارزتين، يكتشف التزامن والسلسلة، ثم يقرر نهاية المباراة. */
  async applyAndFinalizeTeamRound(results) {
    this.clearTimers();
    this.clearAlarm();
    this.state.roundState = 'clashing';
    this.state.idleRounds = 0;

    for (const result of results) {
      if (result.winnerTeamId) {
        const team = this.state.teams.find((t) => t.id === result.winnerTeamId);
        if (team) team.score = (team.score || 0) + 1;
        this.state.teamStreaks[result.winnerTeamId] = (this.state.teamStreaks[result.winnerTeamId] || 0) + 1;
        for (const t of this.state.teams) {
          if (t.id !== result.winnerTeamId) this.state.teamStreaks[t.id] = 0;
        }
      } else {
        // تعادل أو إلغاء: يقطع سلسلة الفريقين.
        for (const t of this.state.teams) this.state.teamStreaks[t.id] = 0;
      }
    }

    // التزامن: زميلان اختارا الحركة نفسها بشكل مستقل في الجولة نفسها.
    const syncTeams = [];
    for (const team of this.state.teams) {
      const c0 = this.state.choices[team.memberIds[0]];
      const c1 = this.state.choices[team.memberIds[1]];
      if (c0 && c1 && c0 === c1) syncTeams.push(team.id);
    }

    this.updateTeamBotHistories(results);

    const winnerTeamId = this.roundWinnerTeamId(results);
    this.state.history.push({
      round: this.state.currentRound,
      teamMode: 'teams',
      goldenRound: this.state.goldenRound === true,
      duels: results,
      winnerTeamId,
      scores: this.teamScores(),
      syncTeams,
    });

    this.broadcast({
      type: 'clash_revealed',
      round: this.state.currentRound,
      teamMode: 'teams',
      goldenRound: this.state.goldenRound === true,
      duels: results,
      teams: this.state.teams.map((t) => ({ ...t })),
      winnerTeamId,
      targetScore: this.state.targetScore,
      syncTeams,
      streaks: { ...this.state.teamStreaks },
    });

    const finished = await this.maybeFinishTeamMatch();
    if (!finished) {
      this.state.roundResolveAt = Date.now() + ROUND_RESOLUTION_MS;
      await this.persistState();
      this.scheduleRoundResolution(this.state.roundResolveAt);
    }
  }

  /** الفريق الذي أحرز نقطة في هذه الجولة (null عند التعادل/الإلغاء). */
  roundWinnerTeamId(results) {
    const gained = {};
    for (const result of results) {
      if (result.winnerTeamId) {
        gained[result.winnerTeamId] = (gained[result.winnerTeamId] || 0) + 1;
      }
    }
    const ids = Object.keys(gained);
    return ids.length === 1 ? ids[0] : null;
  }

  /** يحدّث تاريخ خصم كل بوت في مبارزته المباشرة ليتعلّم منه البوت الصعب. */
  updateTeamBotHistories(results) {
    for (const result of results) {
      const p1 = result.playerOneId;
      const p2 = result.playerTwoId;
      const bot = this.state.players.find((p) => (p.id === p1 || p.id === p2) && p.isBot);
      if (!bot) continue;
      const opponentId = bot.id === p1 ? p2 : p1;
      const opponentChoice = this.state.choices[opponentId] || null;
      const outcome = result.winnerId === bot.id
        ? 'win'
        : result.winnerId && result.winnerId !== bot.id
          ? 'loss'
          : 'draw';
      if (!this.state.teamBotHistories[bot.id]) this.state.teamBotHistories[bot.id] = [];
      this.state.teamBotHistories[bot.id].push({ humanChoice: opponentChoice, outcome });
    }
  }

  /** تقرير نهاية مباراة الفرق: جولة ذهبية عند التعادل، أو الفوز بالهدف. */
  async maybeFinishTeamMatch() {
    const t1 = this.state.teams[0];
    const t2 = this.state.teams[1];
    const target = this.state.targetScore;

    if (this.state.goldenRound) {
      if (t1.score !== t2.score) {
        await this.finishTeamMatch(t1.score > t2.score ? t1.id : t2.id);
        return true;
      }
      // جولة ذهبية انتهت بلا حسم: نكرّر جولة ذهبية أخرى.
      this.broadcast({
        type: 'golden_round_replay',
        teams: this.state.teams.map((t) => ({ ...t })),
      });
      return false;
    }

    if (t1.score >= target && t2.score >= target) {
      // وصلا للهدف معاً في الجولة نفسها: جولة ذهبية «أول فريق يحرز نقطة يفوز».
      this.state.goldenRound = true;
      this.broadcast({
        type: 'golden_round',
        teams: this.state.teams.map((t) => ({ ...t })),
      });
      return false;
    }

    if (t1.score >= target || t2.score >= target) {
      await this.finishTeamMatch(t1.score >= target ? t1.id : t2.id);
      return true;
    }
    return false;
  }

  async finishTeamMatch(winnerTeamId) {
    this.clearTimers();
    this.clearAlarm();
    this.state.status = 'finished';
    this.state.winnerTeamId = winnerTeamId;
    this.state.winnerId = null;
    this.state.roundState = 'idle';
    this.state.roundDeadlineAt = 0;
    this.state.roundResolveAt = 0;
    const summary = summarizeTeamMatch(this.state.history);
    this.broadcast({
      type: 'match_finished',
      teamMode: 'teams',
      winnerTeamId,
      teams: this.state.teams.map((t) => ({ ...t })),
      summary,
    });
    this.broadcastSnapshots();
    await this.persistState();
  }

  clearTimers() {
    clearInterval(this.turnTimerInterval);
    clearTimeout(this.botTimer);
    clearTimeout(this.roundResolutionTimer);
    this.clearTeamBotTimers();
    this.turnTimerInterval = null;
    this.botTimer = null;
    this.roundResolutionTimer = null;
  }
}

/**
 * ملخص قصير لنهاية مباراة الفرق يُشتق بالكامل من السجل (`history[]`):
 * أطول سلسلة مبارزات متتالية وعدد مرات التزامن.
 */
export function summarizeTeamMatch(history) {
  const sequence = [];
  let syncCount = 0;
  for (const entry of history || []) {
    if (!entry || !Array.isArray(entry.duels)) continue;
    for (const duel of entry.duels) {
      sequence.push(duel && duel.winnerTeamId ? duel.winnerTeamId : null);
    }
    if (Array.isArray(entry.syncTeams) && entry.syncTeams.length) {
      syncCount += entry.syncTeams.length;
    }
  }
  let longest = 0;
  let current = 0;
  let last = null;
  for (const teamId of sequence) {
    if (teamId && teamId === last) {
      current += 1;
    } else if (teamId) {
      current = 1;
      last = teamId;
    } else {
      current = 0;
      last = null;
    }
    if (current > longest) longest = current;
  }
  return { longestStreak: longest, syncCount };
}
