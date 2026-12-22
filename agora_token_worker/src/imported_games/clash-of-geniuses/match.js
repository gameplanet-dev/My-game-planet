import { CATEGORY_IDS, getQuestionBank, loadQuestionBank } from './categories_registry.js';
// الصلاحيات المنقولة عبر ترويسات الاتصال تشيخ — انظر `game_permissions.js`.
import { refreshGamePermissions } from '../../game_permissions.js';
import { chooseRandomBot, pickReplacementBot } from '../../game_bots.js';
/**
 * Durable Object authority for Clash of Geniuses (صراع العباقرة).
 * Manages 1-4 players, questions, answer submissions, round timer, bots, score tracking,
 * pauses, spectators, and replacements.
 */

export const QUESTION_BANK = getQuestionBank('finance');

export const READING_SECONDS = 5;
export const COMEBACK_STREAK_TARGET = 4;

/** يحسب نقاط البقاء الابتدائية تبعًا لعدد الأسئلة المختار (10→4 .. 30→8). */
export function startingLivesForQuestionCount(questionCount) {
  const count = Number(questionCount) || 10;
  if (count <= 10) return 4;
  if (count <= 15) return 5;
  if (count <= 20) return 6;
  if (count <= 25) return 7;
  return 8;
}

/**
 * يشكّل فريقَي وضع 2 ضد 2 من أربعة مشاركين (بشر أو بوتات):
 * يختار المالك زميله (`teammateId`) والاثنان الباقيان يشكلان الفريق الثاني.
 */
export function createCogTeams({
  players,
  ownerId,
  teammateId,
  startingLives = 4,
}) {
  if (!Array.isArray(players) || players.length !== 4) return null;
  if (typeof ownerId !== 'string' || !ownerId) return null;
  if (typeof teammateId !== 'string' || !teammateId || teammateId === ownerId) {
    return null;
  }
  const owner = players.find((p) => p && p.id === ownerId);
  const teammate = players.find((p) => p && p.id === teammateId);
  if (!owner || !teammate) return null;
  const opponents = players.filter(
    (p) => p && p.id !== ownerId && p.id !== teammateId,
  );
  if (opponents.length !== 2) return null;

  const label = (p) => p.name || p.displayName || p.id;
  return [
    {
      id: 'team_one',
      name: `${label(owner)} / ${label(teammate)}`,
      memberIds: [owner.id, teammate.id],
      score: startingLives,
      streak: 0,
      eliminated: false,
    },
    {
      id: 'team_two',
      name: `${label(opponents[0])} / ${label(opponents[1])}`,
      memberIds: [opponents[0].id, opponents[1].id],
      score: startingLives,
      streak: 0,
      eliminated: false,
    },
  ];
}

/**
 * التناوب المتقاطع لمبارزة 2 ضد 2:
 * الجولة 1: A1×B1 · الجولة 2: A2×B2 · الجولة 3: A1×B2 · الجولة 4: A2×B1.
 * وإن غادر أحد الزميلين بلا بديل، يتولّى الباقي مواجهات فريقه تلقائياً.
 */
export function activePairForCogRound(teams, roundNumber, activePlayers = []) {
  if (!Array.isArray(teams) || teams.length !== 2) return [];
  const activeIds = new Set(
    (activePlayers || []).filter((p) => p && !p.eliminated).map((p) => p.id),
  );
  const pickMember = (team, preferredIndex) => {
    const candidates = (team?.memberIds || []).filter((id) =>
      activeIds.size === 0 ? true : activeIds.has(id),
    );
    if (candidates.length === 0) return null;
    const preferred = team?.memberIds?.[preferredIndex];
    if (preferred && candidates.includes(preferred)) return preferred;
    return candidates[0];
  };
  const step = (Math.max(1, Number(roundNumber) || 1) - 1) % 4;
  const idxA = step % 2 === 0 ? 0 : 1;
  const idxB = step === 0 || step === 3 ? 0 : 1;
  return [pickMember(teams[0], idxA), pickMember(teams[1], idxB)].filter(Boolean);
}


/// خلط فيشر–ييتس: كل تباديل الخيارات الثلاثة متساوية الاحتمال.
/// `sort(() => Math.random() - 0.5)` كانت متحيّزة، والخيار الأول كان يبقى
/// في مكانه أكثر من غيره فيكسب ميزة غير عادلة.
export function shuffleIndices(count = 3) {
  const indices = Array.from({ length: count }, (_, i) => i);
  for (let i = indices.length - 1; i > 0; i -= 1) {
    const j = Math.floor(Math.random() * (i + 1));
    const swap = indices[i];
    indices[i] = indices[j];
    indices[j] = swap;
  }
  return indices;
}

export function prepareShuffledQuestion(rawQuestion) {
  if (!rawQuestion) return null;
  const indices = shuffleIndices(3);
  if (rawQuestion.t) {
    const origAnswer = rawQuestion.a !== undefined ? rawQuestion.a : 0;
    const newAnswer = indices.indexOf(origAnswer);
    const translations = {};
    for (const lang of ['ar', 'en', 'fr', 'es']) {
      const t = rawQuestion.t[lang] || rawQuestion.t.ar || ['', ['', '', '']];
      translations[lang] = {
        prompt: t[0],
        options: indices.map((idx) => t[1][idx])
      };
    }
    return { id: rawQuestion.id, answer: newAnswer, translations };
  }
  const newAnswer = indices.indexOf(rawQuestion.answer);
  const translations = {};
  for (const lang of ['ar', 'en', 'fr', 'es']) {
    const t = rawQuestion.translations[lang] || rawQuestion.translations.ar;
    translations[lang] = {
      prompt: t.prompt,
      options: indices.map((idx) => t.options[idx])
    };
  }
  return {
    id: rawQuestion.id,
    answer: newAnswer,
    translations
  };
}

// Legacy helper preserved for module compatibility; rounds now use the exact
// configured `roundDurationSeconds` without adding extra reading overhead.
export function questionReadingSeconds(question) {
  const lengths = Object.values(question?.translations || {}).map((translation) => {
    const text = [translation.prompt, ...(translation.options || [])].join(' ');
    return text.trim().split(/\s+/u).filter(Boolean).length;
  });
  return Math.max(5, Math.min(120, Math.ceil(Math.max(0, ...lengths) / 2) + 3));
}

export class ClashOfGeniusesMatchObject {
  static protocolServerMessages = [
    'snapshot',
    'game_started',
    'game_stopped',
    'new_round',
    'answer_submitted',
    'round_result',
    'game_paused',
    'game_resumed',
    'match_won',
    'player_replaced',
    'player_role_changed',
    'spectator_ambience',
    'bot_added',
    'bot_removed',
    'bot_room_banned',
    'bot_room_unbanned',
    'player_eliminated',
    'error'
  ];

  constructor(ctx, env) {
    this.ctx = ctx;
    this.env = env;
    this.state = null;
    this.roundTimer = null;
    this.botTimers = [];
    this.interRoundTimer = null;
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
    const uid = request.headers.get('X-GamePlanet-User-Id') || '';
    if (!uid) return new Response('Unauthenticated', { status: 401 });

    const isOwner = request.headers.get('X-GamePlanet-Is-Owner') === 'true' || request.headers.get('x-gameplanet-is-owner') === 'true';
    const canManageGame = isOwner || request.headers.get('X-GamePlanet-Can-Manage-Game') === 'true' || request.headers.get('x-gameplanet-can-manage-game') === 'true';
    const roomId = request.headers.get('X-GamePlanet-Room-Id') || '';
    const ownerIdHeader = request.headers.get('X-GamePlanet-Room-Owner-Id') || '';
    const membersJson = request.headers.get('X-GamePlanet-Room-Members') || '[]';
    const rawLang = (
      request.headers.get('X-GamePlanet-Language') ||
      request.headers.get('x-gameplanet-language') ||
      'ar'
    ).trim().toLowerCase();
    const languageCode = ['ar', 'en', 'fr', 'es'].includes(rawLang) ? rawLang : 'ar';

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
    server.serializeAttachment({ uid, isOwner, canManageGame, roomId, roomMembers, ownerId: ownerIdHeader, languageCode });

    await this.ensureState(roomId);
    this.handleMemberConnect(uid, isOwner, roomMembers, ownerIdHeader);
    this.broadcastSnapshot();
    await this.persistState();

    return new Response(null, { status: 101, webSocket: client });
  }

  async ensureState(roomId = '') {
    if (this.state) return;
    if (this.loadingState) { await this.loadingState; return; }
    let loaded;
    this.loadingState = new Promise((resolve) => { loaded = resolve; });
    let stored;
    try { stored = this.ctx?.storage ? await this.ctx.storage.get('cogState') : null; }
    catch (error) { this.loadingState = null; loaded(); throw error; }
    if (stored) {
      this.state = stored;
      // **ترحيل الحالة المخزَّنة.** الغرف القائمة كُتبت قبل إضافة القائمة،
      // فـ`undefined` هنا تُسقط `.some` عند أول حظر برمز لا علاقة له بالسبب.
      if (!Array.isArray(this.state.bannedBots)) this.state.bannedBots = [];
      if (!Array.isArray(this.state.bots)) this.state.bots = [];
      if (!Array.isArray(this.state.teams)) this.state.teams = [];
      if (!Array.isArray(this.state.activePairIds)) this.state.activePairIds = [];
      if (this.state.teamMode !== 'teams') this.state.teamMode = 'individual';
      if (this.state.winnerTeamId === undefined) this.state.winnerTeamId = null;
      if (!this.state.streaks || typeof this.state.streaks !== 'object') this.state.streaks = {};
      if (!Number.isFinite(this.state.configuredRounds) || this.state.configuredRounds < 1) {
        this.state.configuredRounds = this.state.totalRounds || 10;
      }
      if (!Number.isFinite(this.state.startingLives) || this.state.startingLives < 1) {
        this.state.startingLives = startingLivesForQuestionCount(this.state.configuredRounds);
      }
      if (typeof this.state.isDeciderPhase !== 'boolean') {
        this.state.isDeciderPhase = false;
      }
      if (!this.state.phaseDeadline && this.state.status === 'in_progress') {
        const readingMs = this.state.roundState === 'answering'
          ? Math.max(0, (Number(this.state.readingSeconds) || 0) * 1000)
          : 0;
        if (readingMs > 0 && !this.state.readingEndsAt) {
          this.state.readingEndsAt = Date.now() + readingMs;
        }
        this.state.phaseDeadline = Date.now() + (this.state.roundState === 'revealed'
          ? 4000
          : (readingMs + Math.max(0, this.state.remainingSeconds || 0) * 1000));
        this.armAlarm(this.state.phaseDeadline);
      }
      if (this.state.status === 'in_progress' && this.state.category) {
        await loadQuestionBank(this.state.category, this.env);
      }
      loaded();
      this.loadingState = null;
      return;
    }
    this.state = {
      roomId,
      status: 'waiting', // 'waiting' | 'in_progress' | 'paused' | 'finished'
      category: 'finance',
      targetLanguage: 'ar',
      ownerId: '',
      teamMode: 'individual', // 'individual' | 'teams'
      teams: [], // [{ id, name, memberIds, score, streak, eliminated }]
      activePairIds: [], // معرّفات المبارزَين في الجولة الحالية بوضع الفرق
      winnerTeamId: null,
      totalRounds: 10,
      configuredRounds: 10,
      startingLives: 4,
      isDeciderPhase: false,
      roundDurationSeconds: 15,
      currentRound: 0,
      remainingSeconds: 0,
      roundState: 'idle', // 'idle' | 'answering' | 'revealed'
      currentQuestion: null,
      selectedQuestions: [],
      players: [], // [{ id, name, isBot, botDifficulty, score }]
      bots: [],
      answers: {}, // { [playerId]: answerIndex }
      scores: {}, // { [playerId]: score }
      streaks: {}, // { [playerId]: consecutiveCorrectCount }
      winnerId: null,
      paused: false,
      pausedAt: null,
      // **قائمة البوتات المحظورة تبقى بين المباريات** — وهي حالة دائمة لا
      // تخصّ مباراة بعينها، فلا تُصفَّر مع `resetMatchToWaiting`.
      bannedBots: []
    };
    loaded();
    this.loadingState = null;
  }

  async persistState() {
    if (this.ctx?.storage && this.state) {
      await this.ctx.storage.put('cogState', this.state);
    }
  }

  getSockets() {
    if (this.ctx && typeof this.ctx.getWebSockets === 'function') {
      return this.ctx.getWebSockets();
    }
    return [];
  }

  /// معرّفات اللاعبين الذين لهم اتصال حيّ الآن.
  ///
  /// **ولماذا هذا موجود؟** كان انتظار «أجاب جميع الأحياء» يُحسب على كل من في
  /// `players`، ومن يغادر الغرفة يبقى فيها إلى الأبد ولا يجيب أبدًا — فتنتهي
  /// كل جولة بمهلتها الكاملة بدل أن تُحسم بمجرد إجابة الحاضرين. والآن الانتظار
  /// محصور بمن له اتصال فعلي (أو بوت يديره الخادم).
  connectedPlayerIds() {
    const ids = new Set();
    for (const socket of this.getSockets()) {
      const attachment = socket.deserializeAttachment?.() || {};
      if (attachment.uid) ids.add(attachment.uid);
    }
    return ids;
  }

  isTeamMode() {
    return (
      this.state?.teamMode === 'teams' &&
      Array.isArray(this.state?.teams) &&
      this.state.teams.length === 2
    );
  }

  teamForPlayer(uid) {
    if (!this.isTeamMode() || !uid) return null;
    return this.state.teams.find((t) => (t.memberIds || []).includes(uid)) || null;
  }

  buildTeamScoresMap() {
    const out = {};
    for (const t of this.state?.teams || []) {
      out[t.id] = t.score || 0;
    }
    return out;
  }

  activeDuelistsMeta() {
    const pair = this.state?.activePairIds || [];
    return pair
      .map((id) => {
        const player = (this.state?.players || []).find((p) => p.id === id);
        if (!player) return null;
        const team = this.teamForPlayer(id);
        return {
          id: player.id,
          name: player.name || player.displayName || player.id,
          teamId: team?.id || null,
          isBot: player.isBot === true,
        };
      })
      .filter(Boolean);
  }

  syncTeamPlayerViews() {
    if (!this.isTeamMode()) return;
    for (const team of this.state.teams) {
      for (const memberId of team.memberIds || []) {
        const player = this.state.players.find((p) => p.id === memberId);
        if (player) {
          player.score = team.score || 0;
          player.eliminated = team.eliminated === true;
          player.teamId = team.id;
        }
        this.state.scores[memberId] = team.score || 0;
        this.state.streaks[memberId] = team.streak || 0;
      }
    }
  }

  /// من يجب أن ننتظر إجابته في الجولة الحالية: الأحياء المتصلون + البوتات.
  /// في وضع الفرق ننتظر طرفَي المواجهة الحالية وحدهم لا الزميلين المنتظرَين.
  waitingForIds(excludeUid = null) {
    const connected = this.connectedPlayerIds();
    if (excludeUid) connected.delete(excludeUid);
    const activePairSet = this.isTeamMode()
      ? new Set(this.state.activePairIds || [])
      : null;
    return this.state.players
      .filter(
        (p) =>
          !p.eliminated &&
          (!activePairSet || activePairSet.has(p.id)) &&
          (p.isBot || connected.has(p.id)),
      )
      .map((p) => p.id);
  }

  /// إنهاء الجولة مبكرًا حين يفرغ الانتظار.
  ///
  /// حارس `this.interRoundTimer` ضروري: لو استُدعيت مرتين لتُجدول تقييمان
  /// فالثاني يُلغي الأول في `clearAllTimers`، ويبقى الأول حيًّا فيُقيَّم الدور
  /// مرتين وتُخصم نقطتان على خطأ واحد.
  maybeEvaluateEarly(excludeUid = null) {
    if (this.state.status !== 'in_progress' || this.state.paused) return;
    if (this.state.roundState !== 'answering') return;
    if (this.interRoundTimer) return;
    const waitingFor = this.waitingForIds(excludeUid);
    if (waitingFor.length === 0) return;
    const answered = waitingFor.filter(
      (id) => this.state.answers[id] !== undefined,
    ).length;
    if (answered < waitingFor.length) return;
    this.clearRoundTimer();
    if (this.isTest) {
      this.evaluateRound();
    } else {
      const delay = Math.min(6000, Math.max(0, (this.state.phaseDeadline || Date.now() + 6000) - Date.now()));
      this.state.phaseDeadline = Date.now() + delay;
      this.armAlarm(this.state.phaseDeadline);
      this.interRoundTimer = setTimeout(() => this.evaluateRound(), delay);
      this.persistState();
    }
  }

  send(socket, message) {
    // A non-participant must never receive live match content, even through
    // direct sends or reconnects. Eliminated contestants remain participants.
    const privateMatchEvents = new Set([
      'game_started', 'game_stopped', 'new_round', 'answer_submitted',
      'round_result', 'game_paused', 'game_resumed', 'match_won',
      'player_eliminated', 'player_replaced',
    ]);
    // **المتفرّج يسمع أجواء المباراة فقط.** بدل إسقاط أحداث المباراة كلها
    // تُرسَل له إشارة خالية من أي محتوى: مرحلة وتوقيت فقط، بلا سؤال ولا
    // خيارات ولا إجابات ولا نتائج ولا نقاط ولا فائز ولا أسماء لاعبين. وما
    // يكشف نتيجة أو إجابة (`answer_submitted`, `player_eliminated`,
    // `player_replaced`) يُسقَط كليًّا بلا إشارة.
    const spectatorAmbiencePhases = {
      game_started: 'game_started',
      new_round: 'round_started',
      round_result: 'round_ended',
      game_paused: 'paused',
      game_resumed: 'resumed',
      match_won: 'match_finished',
      game_stopped: 'stopped',
    };
    const uid = socket.deserializeAttachment?.()?.uid;
    if (privateMatchEvents.has(message.type) &&
        !this.state.players.some((player) => player.id === uid)) {
      const phase = spectatorAmbiencePhases[message.type];
      if (phase) {
        const cue = { type: 'spectator_ambience', phase };
        if (message.type === 'new_round' || message.type === 'game_resumed') {
          cue.remainingSeconds = this.remainingReadingSeconds() + this.remainingTimeSeconds();
        }
        try {
          socket.send(JSON.stringify(cue));
        } catch (_) {}
      }
      return;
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

  getEffectiveQuestionLanguage(playerLanguageCode) {
    if (this.state.category === 'languages' && this.state.targetLanguage) {
      return this.state.targetLanguage;
    }
    if (this.state.targetLanguage && this.state.targetLanguage !== 'ar') {
      return this.state.targetLanguage;
    }
    return playerLanguageCode || 'ar';
  }

  /// **القراءة من المصدر في كل فحص — لا عند الرفض وحده.**
  ///
  /// كانت تُصدَّق القيمة المخزَّنة أولاً (`attachment.isOwner`)، فسحب صلاحية
  /// «إدارة المباريات» ونقل الملكية لا يسريان على اتصال مفتوح: يبقى المالك
  /// القديم يُدير حتى يغلق التطبيق. والمنح يُشتكى منه لأنه يُنتج رفضاً ظاهراً،
  /// أما السحب فيُنتج سماحاً لا يشتكي منه أحد — فيبقى إلى الأبد.
  ///
  /// والكلفة محسوبة: `refreshGamePermissions` تحمل ذاكرة خمس ثوانٍ داخل
  /// العزل، فقراءة Firestore الفعلية تقع مرة كل خمس ثوانٍ كحدّ أقصى.
  async isCallerOwner(uid, isOwner, attachment = {}) {
    const refreshed = await refreshGamePermissions(this.env, {
      uid,
      roomId: attachment.roomId || this.state.roomId || '',
    });
    if (refreshed) {
      // **النتيجة الحية تحلّ محلّ المخزَّنة، وتُكتب في المرفق.**
      attachment.isOwner = refreshed.isOwner === true;
      attachment.canManageGame = refreshed.canManageGame === true;
      return refreshed.isOwner === true || refreshed.canManageGame === true;
    }
    // **فشل القراءة ليس رفضاً:** يبقى الحكم المخزَّن كما هو.
    if (isOwner || attachment.isOwner || attachment.canManageGame) return true;
    if (this.state.ownerId && uid === this.state.ownerId) return true;
    if (attachment.ownerId && uid === attachment.ownerId) return true;
    // **حُذفت ترقية «أول لاعب بشري».** كانت `firstHuman.id === uid` تُعيد
    // `true` بلا شرط، فيستحوذ أول من يدخل الغرفة على سلطة إدارتها حتى لو كان
    // مالك الغرفة معروفًا ومخالفًا. والآن الملكية تأتي من الخادم فقط:
    // `verifyRoomOwner` في route.js، أو معرّف المالك الموثوق، أو صلاحية
    // مدير المباريات. وحين يتعذّر تحديد المالك لا يُمنح أحد سلطة تلقائيًا —
    // وهذا هو السلوك الآمن المقصود.
    return false;
  }

  /// **مالك الغرفة وحده — بلا «إدارة المباريات».**
  ///
  /// `isCallerOwner` تقبل `canManageGame` لأنها تحكم تشغيل المباراة
  /// (بدء/إيقاف/إيقاف مؤقت). أما إضافة بوت أو طرده أو استبدال لاعب فتغيّر
  /// **من يلعب**، وهي صلاحية المالك في الغرفة لا في المباراة. وكان مدير
  /// المباريات يستطيع ذلك كله — أي أن التفويض المحدود صار ملكية كاملة.
  ///
  /// **وتُقرأ الملكية من المصدر هنا أيضاً** لأن نقل الملكية يجعل المالك
  /// القديم غير مالك، ويجعل مدير المباريات مالكاً — وكلاهما يجب أن يسري بلا
  /// إعادة اتصال.
  async isCallerRoomOwner(uid, isOwner, attachment = {}) {
    const refreshed = await refreshGamePermissions(this.env, {
      uid,
      roomId: attachment.roomId || this.state.roomId || '',
    });
    if (refreshed) {
      attachment.isOwner = refreshed.isOwner === true;
      attachment.canManageGame = refreshed.canManageGame === true;
      return refreshed.isOwner === true;
    }
    if (isOwner || attachment.isOwner) return true;
    if (this.state.ownerId && uid === this.state.ownerId) return true;
    if (attachment.ownerId && uid === attachment.ownerId) return true;
    return false;
  }

  sendSnapshot(socket, targetUid) {
    const attachment = socket.deserializeAttachment() || {};
    const uid = targetUid || attachment.uid;
    const isPlayer = this.state.players.some((p) => p.id === uid);

    if (!isPlayer) {
      const state = {
        roomId: this.state.roomId,
        status: 'waiting',
        isSpectator: true,
        players: this.state.players.map((player) => player.id),
        bots: this.state.bots,
        bannedBots: this.state.bannedBots,
      };
      // **إعادة الاتصال وسط مباراة لا تُفقد المتفرّج الأجواء.** اللقطة تبقى
      // خالية من المحتوى، لكنها تحمل مرحلة المباراة وتوقيتها فقط حتى يستأنف
      // العميل موسيقى الخلفية وتكتكة العدّ — بلا سؤال ولا نتائج ولا نقاط.
      if (this.state.status === 'in_progress') {
        state.ambience = {
          phase: this.state.paused
              ? 'paused'
              : (this.state.roundState === 'answering' ? 'round_started' : 'round_ended'),
          remainingSeconds: this.remainingReadingSeconds() + this.remainingTimeSeconds(),
        };
      } else if (this.state.status === 'finished') {
        state.ambience = { phase: 'match_finished' };
      }
      this.send(socket, { type: 'snapshot', state });
      return;
    }

    const lang = this.getEffectiveQuestionLanguage(attachment.languageCode);
    const isTeams = this.isTeamMode();
    const myTeam = this.teamForPlayer(uid);
    const isTurnActive =
      !isTeams ||
      this.state.status !== 'in_progress' ||
      (this.state.activePairIds || []).includes(uid);
    // في وضع الفرق 2 ضد 2 لا يُرسَل السؤال ولا الخيارات ولا تكتكة الوقت للزميل المنتظر.
    const localizedQuestion = isTurnActive
      ? this.formatQuestionForLocale(this.state.currentQuestion, lang)
      : null;

    const payload = {
      type: 'snapshot',
      state: {
        roomId: this.state.roomId,
        status: this.state.status,
        category: this.state.category,
        targetLanguage: this.state.targetLanguage || 'ar',
        teamMode: this.state.teamMode || 'individual',
        teams: (this.state.teams || []).map((t) => ({
          id: t.id,
          name: t.name,
          memberIds: t.memberIds || [],
          score: t.score || 0,
          streak: t.streak || 0,
          eliminated: t.eliminated === true,
        })),
        myTeamId: myTeam?.id || null,
        winnerTeamId: this.state.winnerTeamId || null,
        activePairIds: this.state.activePairIds || [],
        activeDuelists: isTeams ? this.activeDuelistsMeta() : [],
        isTurnActive,
        teamScores: this.buildTeamScoresMap(),
        totalRounds: this.state.totalRounds,
        configuredRounds: this.state.configuredRounds || this.state.totalRounds,
        startingLives: this.state.startingLives || startingLivesForQuestionCount(this.state.configuredRounds || this.state.totalRounds),
        isDeciderRound: this.state.isDeciderPhase === true,
        readingSeconds: isTurnActive ? this.remainingReadingSeconds() : 0,
        answerBudgetSeconds: this.state.roundDurationSeconds,
        currentRound: this.state.currentRound,
        roundState: this.state.roundState,
        remainingSeconds: isTurnActive ? this.remainingTimeSeconds() : 0,
        question: localizedQuestion,
        players: this.state.players.map((p) => p.id),
        bots: this.state.bots,
        bannedBots: this.state.bannedBots,
        eliminatedPlayerIds: this.state.players.filter((p) => p.eliminated).map((p) => p.id),
        scores: this.state.scores,
        streaks: this.state.streaks || {},
        isSpectator: !isPlayer,
        myAnswer: isTurnActive && this.state.answers[uid] !== undefined ? this.state.answers[uid] : null,
        winnerId: this.state.winnerId,
        paused: this.state.paused
      }
    };
    this.send(socket, payload);
  }

  formatQuestionForLocale(question, locale = 'ar') {
    if (!question) return null;
    const lang = ['ar', 'en', 'fr', 'es'].includes(locale) ? locale : 'ar';
    const translation = question.translations[lang] || question.translations.ar;
    return {
      id: question.id,
      prompt: translation.prompt,
      options: translation.options,
      correctAnswerIndex: this.state.roundState === 'revealed' ? question.answer : undefined
    };
  }

  handleMemberConnect(uid, isOwner, roomMembers = [], ownerIdHeader = '') {
    if (ownerIdHeader) {
      this.state.ownerId = ownerIdHeader;
    } else if (!this.state.ownerId && isOwner) {
      this.state.ownerId = uid;
    }
    const ownerMember = (roomMembers || []).find((m) => m.role === 'owner');
    if (ownerMember && !this.state.ownerId) {
      this.state.ownerId = ownerMember.uid || ownerMember.userId || ownerMember.id;
    }
    console.log(`[COG] Member connect: uid=${uid}, isOwner=${isOwner}, ownerId=${this.state.ownerId}, roomMembersCount=${roomMembers?.length || 0}`);
    const memberInfo = (roomMembers || []).find((m) => (m.userId || m.uid || m.id) === uid);
    const isListener = memberInfo?.isListener === true;
    const existing = this.state.players.find((p) => p.id === uid);
    // Reconcile a pre-match role from the trusted room membership on reconnect.
    // During a running match, contestant membership remains fixed.
    if (existing && isListener && ['waiting', 'finished'].includes(this.state.status)) {
      this.state.players = this.state.players.filter((player) => player.id !== uid);
      delete this.state.scores[uid];
      delete this.state.answers[uid];
      return;
    }
    if (!existing) {
      if (!isListener && this.state.players.length < 4 && ['waiting', 'finished'].includes(this.state.status)) {
        const name = memberInfo?.displayName || memberInfo?.name || (isOwner ? 'المالك' : 'لاعب');
        this.state.players.push({
          id: uid,
          name,
          isBot: false,
          score: 0
        });
        this.state.scores[uid] = 0;
        console.log(`[COG] Added player to match: ${name} (${uid})`);
      }
    }
  }

  async handleJoin(socket, uid, isOwner, payload = {}) {
    const rawLang = typeof payload?.languageCode === 'string'
      ? payload.languageCode.trim().toLowerCase()
      : '';
    if (
      ['ar', 'en', 'fr', 'es'].includes(rawLang) &&
      typeof socket?.deserializeAttachment === 'function'
    ) {
      const attachment = socket.deserializeAttachment() || {};
      if (
        attachment.languageCode !== rawLang &&
        typeof socket.serializeAttachment === 'function'
      ) {
        socket.serializeAttachment({ ...attachment, languageCode: rawLang });
      }
    }
    this.sendSnapshot(socket, uid);
  }

  remainingReadingMs() {
    if (this.state.status === 'paused') {
      return Math.max(0, Number(this.state.pausedReadingMs) || 0);
    }
    if (
      this.state.status === 'in_progress' &&
      this.state.roundState === 'answering' &&
      this.state.readingEndsAt
    ) {
      return Math.max(0, this.state.readingEndsAt - Date.now());
    }
    return 0;
  }

  remainingReadingSeconds() {
    return Math.ceil(this.remainingReadingMs() / 1000);
  }

  remainingTimeSeconds() {
    if (this.state.status === 'paused') {
      return Math.max(0, Number(this.state.remainingSeconds) || 0);
    }
    if (this.state.status === 'in_progress' && this.state.roundState === 'answering' && this.state.phaseDeadline) {
      const effectiveNow = this.state.readingEndsAt
        ? Math.max(Date.now(), this.state.readingEndsAt)
        : Date.now();
      return Math.max(0, Math.ceil((this.state.phaseDeadline - effectiveNow) / 1000));
    }
    return this.state.remainingSeconds;
  }

  armAlarm(at) {
    const when = Number(at) || 0;
    if (!when || typeof this.ctx?.storage?.setAlarm !== 'function') return;
    this.ctx.storage.setAlarm(when).catch((error) =>
      console.error('[COG] setAlarm failed', error?.stack || error),
    );
  }

  clearAlarm() {
    if (typeof this.ctx?.storage?.deleteAlarm !== 'function') return;
    this.ctx.storage.deleteAlarm().catch(() => {});
  }

  async alarm() {
    await this.ensureState();
    if (!this.state || this.state.status !== 'in_progress') {
      this.clearAlarm();
      return;
    }
    // **الإيقاف المؤقت لا يُلغي المنبّه.** كان الشرط يمسح المنبّه عند
    // `paused`، و`handleResumeGame` لا يُعيد تسليحه — فتضيع مهلة الجولة
    // نهائيًا إن أُخرج الخادم من الذاكرة. والآن يبقى المنبّه، والاستئناف
    // يُعيد تسليحه بزمن متبقٍّ صحيح.
    if (this.state.paused) return;
    if (this.state.phaseDeadline && Date.now() < this.state.phaseDeadline) {
      this.armAlarm(this.state.phaseDeadline);
      return;
    }
    if (this.state.roundState === 'answering') {
      this.triggerRoundTimeout();
    } else if (this.state.roundState === 'revealed') {
      if (this.shouldFinishMatch()) {
        this.checkMatchFinished();
      } else {
        this.startRound();
      }
    }
  }

  async handleStartGame(socket, uid, isOwner, payload = {}) {
    const attachment = socket.deserializeAttachment() || {};
    const canStart = (await this.isCallerOwner(uid, isOwner, attachment));
    if (!canStart) {
      this.send(socket, { type: 'error', message: 'owner_only_can_start' });
      return;
    }
    this.state.players = (this.state.players || []).filter(
      (p) => p?.isAutoReplacement !== true,
    );
    this.state.bots = (this.state.bots || []).filter(
      (b) => b?.isAutoReplacement !== true,
    );
    if (this.state.players.length < 2) {
      this.send(socket, { type: 'error', message: 'minimum_two_players_required' });
      return;
    }
    if (this.state.players.length > 4) {
      this.send(socket, { type: 'error', message: 'too_many_players_without_spectator' });
      return;
    }
    if (this.state.status === 'in_progress') {
      // Clear any previous running match and restart cleanly
      this.clearAllTimers();
      this.clearAlarm();
    }

    const rawCount = Number(payload.questionCount);
    const questionCount = Number.isInteger(rawCount) && rawCount >= 5 && rawCount <= 30 ? rawCount : 10;
    const roundDurationSeconds = [15, 20].includes(payload.roundDurationSeconds) ? payload.roundDurationSeconds : 15;
    const category = typeof payload.category === 'string' && CATEGORY_IDS.includes(payload.category) ? payload.category : 'finance';
    const targetLanguage = ['ar', 'en', 'fr', 'es'].includes(payload.targetLanguage) ? payload.targetLanguage : 'ar';
    const teamMode = payload.teamMode === 'teams' ? 'teams' : 'individual';

    const startingLives = startingLivesForQuestionCount(questionCount);
    let teams = [];
    if (teamMode === 'teams') {
      if (this.state.players.length !== 4) {
        this.send(socket, { type: 'error', message: 'team_requires_four_contestants' });
        return;
      }
      const starterId = this.state.players.some((p) => p.id === uid)
        ? uid
        : (this.state.ownerId || this.state.players[0]?.id || '');
      teams = createCogTeams({
        players: this.state.players,
        ownerId: starterId,
        teammateId: payload.teammateId,
        startingLives,
      });
      if (!teams) {
        this.send(socket, { type: 'error', message: 'invalid_team_setup' });
        return;
      }
    }

    // Pick random questions without duplicate
    const bank = await loadQuestionBank(category, this.env);
    const pool = bank && bank.length > 0 ? bank : QUESTION_BANK;
    const shuffled = shuffleIndices(pool.length).map((index) => pool[index]);
    if (shuffled.length === 0) {
      this.send(socket, { type: 'error', message: 'question_bank_empty' });
      return;
    }
    const configuredCount = Math.min(questionCount, shuffled.length);
    this.state.selectedQuestions = shuffled.slice(0, configuredCount);
    this.state.totalRounds = this.state.selectedQuestions.length;
    this.state.configuredRounds = this.state.totalRounds;
    this.state.startingLives = startingLives;
    this.state.isDeciderPhase = false;
    this.state.teamMode = teamMode;
    this.state.teams = teams;
    this.state.activePairIds = [];
    this.state.winnerTeamId = null;
    this.state.roundDurationSeconds = roundDurationSeconds;
    this.state.category = category;
    this.state.targetLanguage = targetLanguage;
    this.state.currentRound = 0;
    this.state.status = 'in_progress';
    this.state.winnerId = null;
    this.state.readingSeconds = 0;
    this.state.readingEndsAt = null;
    this.state.pausedReadingMs = null;
    this.state.pausedPhaseMs = null;
    // **تصفير علم الإيقاف واجب هنا.** كان يبقى `paused = true` من مباراة
    // سابقة أُوقفت وهي موقوفة مؤقتًا، فيصبح `alarm()` يخرج فورًا ويمسح منبّهه
    // في كل جولة — أي أن مهلة الوقت تموت في المباراة الجديدة كلها.
    this.state.paused = false;
    this.state.pausedAt = null;
    this.state.answers = {};
    this.state.streaks = {};
    this.state.currentQuestion = null;
    this.state.roundState = 'idle';

    for (const p of this.state.players) {
      p.score = startingLives;
      p.eliminated = false;
      this.state.scores[p.id] = startingLives;
      this.state.streaks[p.id] = 0;
      if (teamMode === 'teams') {
        const myTeam = teams.find((t) => t.memberIds.includes(p.id));
        p.teamId = myTeam?.id || null;
      } else {
        delete p.teamId;
      }
    }

    this.broadcast({
      type: 'game_started',
      teamMode,
      teams: teams.map((t) => ({ ...t })),
      totalRounds: this.state.totalRounds,
      configuredRounds: this.state.configuredRounds,
      startingLives,
      isDeciderRound: false,
      roundDurationSeconds,
      category: this.state.category,
      targetLanguage: this.state.targetLanguage
    });
    this.broadcastSnapshot();

    await this.persistState();
    this.clearAllTimers();
    this.startRound();
  }

  startRound() {
    if (this.state.status !== 'in_progress') return;
    const baseRounds = this.state.configuredRounds || this.state.totalRounds;
    if (this.shouldFinishMatch()) {
      this.checkMatchFinished();
      return;
    }

    let rawQuestion = this.state.selectedQuestions[this.state.currentRound];
    if (!rawQuestion) {
      // في جولات الحسم المفتوحة (حتى 100+ سؤال) نعيد خلط بنك الأسئلة دون تكرار فوري.
      const bank = getQuestionBank(this.state.category);
      const pool = bank && bank.length > 0 ? bank : QUESTION_BANK;
      const prevId = this.state.currentQuestion?.id;
      const extra = shuffleIndices(pool.length).map((index) => pool[index]);
      if (extra.length > 1 && extra[0]?.id === prevId) {
        extra.push(extra.shift());
      }
      this.state.selectedQuestions.push(...extra);
      rawQuestion = this.state.selectedQuestions[this.state.currentRound];
    }

    const question = prepareShuffledQuestion(rawQuestion);
    this.state.currentQuestion = question;
    this.state.currentRound += 1;
    if (this.state.currentRound > baseRounds) {
      this.state.isDeciderPhase = true;
      for (const id of Object.keys(this.state.streaks || {})) {
        this.state.streaks[id] = 0;
      }
      if (this.isTeamMode()) {
        for (const t of this.state.teams) {
          t.streak = 0;
        }
      }
    }
    this.state.activePairIds = this.isTeamMode()
      ? activePairForCogRound(this.state.teams, this.state.currentRound, this.state.players)
      : [];
    this.state.roundState = 'answering';
    // تُمنح 5 ثوانٍ إضافية لقراءة السؤال عند ظهوره قبل أن يظهر ويبدأ المؤقت الحقيقي (15 أو 20 ثانية).
    this.state.readingSeconds = READING_SECONDS;
    this.state.remainingSeconds = this.state.roundDurationSeconds;
    this.state.answers = {};

    this.clearAllTimers();
    const roundStartMs = Date.now();
    this.state.readingEndsAt = roundStartMs + READING_SECONDS * 1000;
    this.state.phaseDeadline =
      this.state.readingEndsAt + this.state.remainingSeconds * 1000;
    this.state.pausedReadingMs = null;
    this.state.pausedPhaseMs = null;
    this.persistState();

    const startingLives =
      this.state.startingLives || startingLivesForQuestionCount(baseRounds);
    const isDeciderRound = this.state.isDeciderPhase === true;
    const isTeams = this.isTeamMode();
    const activeDuelists = isTeams ? this.activeDuelistsMeta() : [];
    const activePairSet = isTeams ? new Set(this.state.activePairIds) : null;

    for (const socket of this.getSockets()) {
      const attachment = socket.deserializeAttachment() || {};
      const uid = attachment.uid;
      const isTurnActive = !isTeams || (activePairSet && activePairSet.has(uid));
      const lang = this.getEffectiveQuestionLanguage(attachment.languageCode);
      const localized = isTurnActive
        ? this.formatQuestionForLocale(question, lang)
        : null;
      const myTeam = isTeams ? this.teamForPlayer(uid) : null;
      this.send(socket, {
        type: 'new_round',
        roundNumber: this.state.currentRound,
        totalRounds: this.state.totalRounds,
        configuredRounds: baseRounds,
        startingLives,
        isDeciderRound,
        teamMode: this.state.teamMode || 'individual',
        teams: isTeams ? this.state.teams.map((t) => ({ ...t })) : [],
        activePairIds: this.state.activePairIds,
        activeDuelists,
        myTeamId: myTeam?.id || null,
        isTurnActive,
        streaks: this.state.streaks || {},
        readingSeconds: isTurnActive ? this.remainingReadingSeconds() : 0,
        answerBudgetSeconds: this.state.roundDurationSeconds,
        durationSeconds: isTurnActive ? this.state.remainingSeconds : 0,
        question: localized
      });
    }

    this.broadcastSnapshot();

    if (!this.isTest) {
      this.startRoundCountdown();
      this.scheduleBotsAnswers(question);
    }
  }

  startRoundCountdown() {
    this.clearRoundTimer();
    if (!this.state.phaseDeadline) {
      const readingMs = Math.max(0, Number(this.state.readingSeconds) || 0) * 1000;
      const answerMs = Math.max(0, Number(this.state.remainingSeconds) || 0) * 1000;
      const now = Date.now();
      this.state.readingEndsAt = readingMs > 0 ? now + readingMs : null;
      this.state.phaseDeadline = now + readingMs + answerMs;
    }
    this.armAlarm(this.state.phaseDeadline);
    this.roundTimer = setInterval(() => {
      if (this.state.status !== 'in_progress' || this.state.roundState !== 'answering') return;
      this.state.readingSeconds = this.remainingReadingSeconds();
      this.state.remainingSeconds = this.remainingTimeSeconds();
      if (this.state.phaseDeadline && Date.now() >= this.state.phaseDeadline) {
        this.triggerRoundTimeout();
      }
    }, 250);
  }

  scheduleBotsAnswers(question, botsOverride = null) {
    const activePairSet = this.isTeamMode()
      ? new Set(this.state.activePairIds || [])
      : null;
    const bots =
      botsOverride ||
      this.state.players.filter(
        (p) =>
          p.isBot &&
          !p.eliminated &&
          (!activePairSet || activePairSet.has(p.id)),
      );
    for (const bot of bots) {
      const isHard = bot.botDifficulty === 'hard';
      const rawDelay = isHard
        ? Math.floor(Math.random() * 4000) + 2000 // 2-6s
        : Math.floor(Math.random() * 5000) + 4000; // 4-9s
      // ينتظر البوت انتهاء ثواني قراءة السؤال أولاً، ولا يتجاوز تأخيره ما تبقّى من الجولة.
      const readingMs = this.remainingReadingMs();
      const remainingAnswerMs = Math.max(0, (Number(this.remainingTimeSeconds()) || 0) * 1000);
      const totalRemainingMs = readingMs + remainingAnswerMs;
      const delayMs = totalRemainingMs > 0
        ? Math.min(readingMs + rawDelay, Math.max(100, totalRemainingMs - 100))
        : rawDelay;

      const timer = setTimeout(() => {
        if (this.state.status !== 'in_progress' || this.state.roundState !== 'answering') return;
        if (this.state.paused || !this.state.players.some((player) => player.id === bot.id && player.isBot)) return;
        const accuracy = isHard ? 0.70 : 0.50;
        const isCorrect = Math.random() < accuracy;
        let answerIndex = question.answer;
        if (!isCorrect) {
          const wrongOptions = [0, 1, 2].filter((idx) => idx !== question.answer);
          answerIndex = wrongOptions[Math.floor(Math.random() * wrongOptions.length)];
        }
        this.submitAnswerInternal(bot.id, answerIndex);
      }, delayMs);
      this.botTimers.push(timer);
    }
  }

  /// إعادة جدولة البوتات التي لم تُجب بعد.
  ///
  /// **ولماذا؟** مؤقّت البوت ينسحب بلا إجابة إن صادف الإيقاف المؤقت لحظة
  /// تفكيره، ولا يُعاد جدولته أبدًا — فيخسر البوت دوره في تلك الجولة كاملة.
  /// والاستئناف يعيد جدولة المتبقّين.
  reschedulePendingBots() {
    if (!this.state.currentQuestion) return;
    const activePairSet = this.isTeamMode()
      ? new Set(this.state.activePairIds || [])
      : null;
    const pending = this.state.players.filter(
      (p) =>
        p.isBot &&
        !p.eliminated &&
        (!activePairSet || activePairSet.has(p.id)) &&
        this.state.answers[p.id] === undefined,
    );
    if (pending.length === 0) return;
    this.scheduleBotsAnswers(this.state.currentQuestion, pending);
  }

  submitAnswerInternal(playerId, answerIndex) {
    if (this.state.roundState !== 'answering' || this.state.status !== 'in_progress') return false;
    if (this.state.phaseDeadline && Date.now() >= this.state.phaseDeadline) {
      this.triggerRoundTimeout();
      return false;
    }
    // اللعبة الموقوفة مؤقتًا متجمّدة: لا تُقبل إجابة أثناءها.
    if (this.state.status === 'paused' || this.state.paused) return false;
    if (this.isTeamMode() && !(this.state.activePairIds || []).includes(playerId)) {
      return false;
    }
    const player = this.state.players.find((p) => p.id === playerId);
    if (!player || player.eliminated) return false;
    if (this.state.answers[playerId] !== undefined) return false;
    if (![0, 1, 2].includes(answerIndex)) return false;

    this.state.answers[playerId] = answerIndex;
    this.broadcast({
      type: 'answer_submitted',
      playerId
    });

    // الانتظار محصور بمن له اتصال حيّ + البوتات (انظر waitingForIds).
    this.maybeEvaluateEarly();
    this.persistState();
    return true;
  }

  async handleSubmitAnswer(socket, uid, payload = {}) {
    const { questionId, answerIndex } = payload;
    if (!this.state.players.some((p) => p.id === uid)) {
      this.send(socket, { type: 'error', message: 'not_an_active_player' });
      return;
    }
    if (this.isTeamMode() && !(this.state.activePairIds || []).includes(uid)) {
      this.send(socket, { type: 'error', message: 'not_your_turn' });
      return;
    }
    if (this.state.currentQuestion?.id !== questionId) {
      this.send(socket, { type: 'error', message: 'invalid_question_id' });
      return;
    }
    // رسالة صريحة بدل `illegal_answer_rejected` الغامضة: الإيقاف المؤقت سبب
    // مفهوم للاعب، لا «إجابة غير قانونية».
    if (this.state.status === 'paused' || this.state.paused) {
      this.send(socket, { type: 'error', message: 'game_paused' });
      return;
    }
    const success = this.submitAnswerInternal(uid, answerIndex);
    if (!success) {
      this.send(socket, { type: 'error', message: 'illegal_answer_rejected' });
    }
  }

  evaluateRound() {
    // حارس ضد التقييم المزدوج: تقييم الجولة مرتين يخصم نقطتين على خطأ واحد
    // ويبثّ `round_result` مرتين. وهذا يقع لو تُجدول تقييمان متوازيان (منبّه
    // ومؤقّت) ولم يُلغِ أحدهما الآخر.
    if (this.state.roundState !== 'answering' || this.state.status !== 'in_progress' || this.state.paused) return;
    this.clearAllTimers();
    this.state.remainingSeconds = 0;
    this.state.roundState = 'revealed';

    const question = this.state.currentQuestion;
    const correctAnswerIndex = question?.answer ?? 0;
    const playerResults = {};
    const baseRounds = this.state.configuredRounds || this.state.totalRounds;
    const startingLives =
      this.state.startingLives || startingLivesForQuestionCount(baseRounds);
    const isDeciderRound =
      this.state.isDeciderPhase === true || this.state.currentRound > baseRounds;
    if (!this.state.streaks || typeof this.state.streaks !== 'object') {
      this.state.streaks = {};
    }

    if (this.isTeamMode()) {
      this.evaluateTeamRound({
        correctAnswerIndex,
        baseRounds,
        startingLives,
        isDeciderRound,
      });
      return;
    }

    const comebacks = [];
    const pendingEliminations = [];

    for (const player of this.state.players) {
      if (player.eliminated) {
        playerResults[player.id] = {
          name: player.name || player.displayName || player.id,
          answerIndex: null,
          isCorrect: false,
          points: 0,
          streak: 0,
          comeback: false,
          isEliminated: true
        };
        continue;
      }

      const ans = this.state.answers[player.id];
      const isCorrect = ans === correctAnswerIndex;
      let earnedComeback = false;

      if (isCorrect) {
        if (!isDeciderRound) {
          const nextStreak = (this.state.streaks[player.id] || 0) + 1;
          if (
            nextStreak >= COMEBACK_STREAK_TARGET &&
            (player.score || 0) < startingLives
          ) {
            player.score = Math.min(startingLives, (player.score || 0) + 1);
            this.state.scores[player.id] = player.score;
            this.state.streaks[player.id] = 0;
            earnedComeback = true;
            comebacks.push({
              playerId: player.id,
              playerName: player.name || player.displayName || player.id,
              newScore: player.score,
              maxLives: startingLives
            });
          } else {
            this.state.streaks[player.id] = nextStreak;
          }
        } else {
          // في جولات الحسم تتوقف استعادة الأرواح نهائيًا.
          this.state.streaks[player.id] = 0;
        }
      } else {
        this.state.streaks[player.id] = 0;
        player.score = Math.max(0, (player.score || 0) - 1);
        this.state.scores[player.id] = player.score;
        if (player.score === 0) {
          pendingEliminations.push(player);
        }
      }

      playerResults[player.id] = {
        name: player.name || player.displayName || player.id,
        answerIndex: ans !== undefined ? ans : null,
        isCorrect,
        points: player.score,
        streak: this.state.streaks[player.id] || 0,
        comeback: earnedComeback,
        isEliminated: player.score === 0
      };
    }

    const aliveAfterRound = this.state.players.filter(
      (p) => !p.eliminated && p.score > 0
    );
    let deciderClashSurvived = false;
    if (
      isDeciderRound &&
      aliveAfterRound.length === 0 &&
      pendingEliminations.length > 0
    ) {
      // في جولات الحسم يُمنع التعادل بالانهيار الجماعي المتزامن عند آخر روح:
      // يبقى المتنافسون في هذه الجولة بروح واحدة لمواصلة جولات الحسم حتى فائز وحيد.
      deciderClashSurvived = true;
      for (const player of pendingEliminations) {
        player.score = 1;
        player.eliminated = false;
        this.state.scores[player.id] = 1;
        if (playerResults[player.id]) {
          playerResults[player.id].points = 1;
          playerResults[player.id].isEliminated = false;
        }
      }
    } else {
      for (const player of pendingEliminations) {
        player.eliminated = true;
        this.broadcast({
          type: 'player_eliminated',
          playerId: player.id,
          playerName: player.name || player.displayName || player.id
        });
      }
    }

    const survivors = this.state.players.filter((p) => !p.eliminated);
    const shouldFinish = this.shouldFinishMatch();
    let deciderStarted = false;
    if (
      !shouldFinish &&
      !this.state.isDeciderPhase &&
      this.state.currentRound >= baseRounds &&
      survivors.length > 1
    ) {
      this.state.isDeciderPhase = true;
      deciderStarted = true;
      for (const id of Object.keys(this.state.streaks)) {
        this.state.streaks[id] = 0;
      }
    }

    this.broadcast({
      type: 'round_result',
      roundNumber: this.state.currentRound,
      correctAnswerIndex,
      scores: this.state.scores,
      streaks: this.state.streaks,
      startingLives,
      teamMode: 'individual',
      comebacks,
      isDeciderRound: this.state.isDeciderPhase === true,
      deciderStarted,
      deciderClashSurvived,
      playerResults
    });

    this.scheduleNextRoundOrFinish(shouldFinish);
  }

  scheduleNextRoundOrFinish(shouldFinish) {
    this.persistState();

    if (!this.isTest) {
      const nextDelay = 4000;
      this.state.phaseDeadline = Date.now() + nextDelay;
      this.armAlarm(this.state.phaseDeadline);
      this.persistState();
      if (shouldFinish) {
        this.interRoundTimer = setTimeout(() => {
          this.checkMatchFinished();
        }, nextDelay);
      } else {
        this.interRoundTimer = setTimeout(() => {
          this.startRound();
        }, nextDelay);
      }
    } else {
      if (shouldFinish) {
        this.checkMatchFinished();
      }
    }
  }

  evaluateTeamRound({
    correctAnswerIndex,
    baseRounds,
    startingLives,
    isDeciderRound,
  }) {
    const activePair = this.state.activePairIds || [];
    const activeDuelists = this.activeDuelistsMeta();
    const playerResults = {};
    const comebacks = [];
    const pendingEliminatedTeams = [];

    for (const team of this.state.teams) {
      if (team.eliminated) continue;
      const duelistId =
        activePair.find((id) => (team.memberIds || []).includes(id)) ||
        (team.memberIds || []).find((id) =>
          this.state.players.some((p) => p.id === id && !p.eliminated),
        );
      const duelist = duelistId
        ? this.state.players.find((p) => p.id === duelistId)
        : null;
      const ans = duelistId ? this.state.answers[duelistId] : undefined;
      const isCorrect = duelistId ? ans === correctAnswerIndex : false;
      let earnedComeback = false;

      if (isCorrect) {
        if (!isDeciderRound) {
          const nextStreak = (team.streak || 0) + 1;
          if (
            nextStreak >= COMEBACK_STREAK_TARGET &&
            (team.score || 0) < startingLives
          ) {
            team.score = Math.min(startingLives, (team.score || 0) + 1);
            team.streak = 0;
            earnedComeback = true;
            comebacks.push({
              teamId: team.id,
              teamName: team.name,
              playerId: duelistId,
              playerName:
                duelist?.name || duelist?.displayName || duelistId || team.name,
              newScore: team.score,
              maxLives: startingLives,
            });
          } else {
            team.streak = nextStreak;
          }
        } else {
          team.streak = 0;
        }
      } else {
        team.streak = 0;
        team.score = Math.max(0, (team.score || 0) - 1);
        if (team.score === 0) {
          pendingEliminatedTeams.push(team);
        }
      }

      if (duelistId && duelist) {
        playerResults[duelistId] = {
          name: duelist.name || duelist.displayName || duelistId,
          teamId: team.id,
          answerIndex: ans !== undefined ? ans : null,
          isCorrect,
          points: team.score,
          streak: team.streak || 0,
          comeback: earnedComeback,
          isEliminated: team.score === 0,
        };
      }
    }

    const aliveTeamsAfter = this.state.teams.filter(
      (t) => !t.eliminated && (t.score || 0) > 0,
    );
    let deciderClashSurvived = false;
    if (
      isDeciderRound &&
      aliveTeamsAfter.length === 0 &&
      pendingEliminatedTeams.length > 0
    ) {
      deciderClashSurvived = true;
      for (const team of pendingEliminatedTeams) {
        team.score = 1;
        team.eliminated = false;
        for (const memberId of team.memberIds || []) {
          if (playerResults[memberId]) {
            playerResults[memberId].points = 1;
            playerResults[memberId].isEliminated = false;
          }
        }
      }
    } else {
      for (const team of pendingEliminatedTeams) {
        team.eliminated = true;
        for (const memberId of team.memberIds || []) {
          const member = this.state.players.find((p) => p.id === memberId);
          if (member) member.eliminated = true;
        }
        this.broadcast({
          type: 'player_eliminated',
          playerId: team.memberIds?.[0] || team.id,
          playerName: team.name,
          teamId: team.id,
        });
      }
    }

    this.syncTeamPlayerViews();
    const survivorTeams = this.state.teams.filter((t) => !t.eliminated);
    const shouldFinish = this.shouldFinishMatch();
    let deciderStarted = false;
    if (
      !shouldFinish &&
      !this.state.isDeciderPhase &&
      this.state.currentRound >= baseRounds &&
      survivorTeams.length > 1
    ) {
      this.state.isDeciderPhase = true;
      deciderStarted = true;
      for (const team of this.state.teams) {
        team.streak = 0;
      }
      this.syncTeamPlayerViews();
    }

    this.broadcast({
      type: 'round_result',
      roundNumber: this.state.currentRound,
      correctAnswerIndex,
      teamMode: 'teams',
      teams: this.state.teams.map((t) => ({ ...t })),
      teamScores: this.buildTeamScoresMap(),
      activePairIds: activePair,
      activeDuelists,
      scores: this.state.scores,
      streaks: this.state.streaks,
      startingLives,
      comebacks,
      isDeciderRound: this.state.isDeciderPhase === true,
      deciderStarted,
      deciderClashSurvived,
      playerResults,
    });

    this.scheduleNextRoundOrFinish(shouldFinish);
  }

  shouldFinishMatch() {
    if (this.isTeamMode()) {
      const survivorTeams = this.state.teams.filter((t) => !t.eliminated);
      if (survivorTeams.length <= 1) return true;
      const baseRounds = this.state.configuredRounds || this.state.totalRounds;
      if (this.state.isDeciderPhase) return false;
      if (this.state.currentRound < baseRounds) return false;
      return survivorTeams[0].score !== survivorTeams[1].score;
    }
    const survivors = this.state.players.filter((p) => !p.eliminated);
    if (survivors.length === 0) return true;
    if (this.state.players.length > 1 && survivors.length === 1) return true;
    const baseRounds = this.state.configuredRounds || this.state.totalRounds;
    if (this.state.isDeciderPhase) {
      // في جولات الحسم لا تنتهي المباراة بتعادل؛ تستمر حتى يبقى متسابق واحد فقط.
      return false;
    }
    if (this.state.currentRound < baseRounds) return false;
    let maxScore = -1;
    let leadersCount = 0;
    for (const p of survivors) {
      if ((p.score || 0) > maxScore) {
        maxScore = p.score || 0;
        leadersCount = 1;
      } else if ((p.score || 0) === maxScore) {
        leadersCount += 1;
      }
    }
    return leadersCount === 1;
  }

  triggerRoundTimeout() {
    this.clearRoundTimer();
    this.evaluateRound();
  }

  checkMatchFinished() {
    if (this.state.status === 'finished') return;
    this.clearAllTimers();
    this.state.phaseDeadline = null;
    this.state.status = 'finished';
    this.state.roundState = 'idle';
    this.state.paused = false;
    this.state.pausedAt = null;

    if (this.isTeamMode()) {
      const survivorTeams = this.state.teams.filter((t) => !t.eliminated);
      let winnerTeam = null;
      let maxScore = 0;
      if (survivorTeams.length === 1) {
        winnerTeam = survivorTeams[0];
        maxScore = winnerTeam.score || 0;
      } else if (survivorTeams.length >= 2) {
        if (survivorTeams[0].score !== survivorTeams[1].score) {
          winnerTeam =
            survivorTeams[0].score > survivorTeams[1].score
              ? survivorTeams[0]
              : survivorTeams[1];
          maxScore = winnerTeam.score || 0;
        }
      }
      this.state.winnerTeamId = winnerTeam ? winnerTeam.id : null;
      this.state.winnerId = winnerTeam ? winnerTeam.id : null;
      this.broadcast({
        type: 'match_won',
        teamMode: 'teams',
        teams: this.state.teams.map((t) => ({ ...t })),
        winnerTeamId: this.state.winnerTeamId,
        winnerTeamName: winnerTeam ? winnerTeam.name : null,
        winnerMemberIds: winnerTeam ? [...(winnerTeam.memberIds || [])] : [],
        winnerId: this.state.winnerId,
        winnerName: winnerTeam ? winnerTeam.name : null,
        allEliminated: survivorTeams.length === 0,
        maxScore: Math.max(0, maxScore),
        teamScores: this.buildTeamScoresMap(),
        scores: this.state.scores,
      });
      this.persistState();
      return;
    }

    const survivors = this.state.players.filter((p) => !p.eliminated);
    let maxScore = -1;
    let topPlayer = null;
    let isTie = false;

    if (survivors.length === 1) {
      topPlayer = survivors[0];
      maxScore = survivors[0].score;
      isTie = false;
    } else {
      const candidates = survivors;
      for (const player of candidates) {
        if (player.score > maxScore) {
          maxScore = player.score;
          topPlayer = player;
          isTie = false;
        } else if (player.score === maxScore) {
          isTie = true;
        }
      }
    }

    const winnerId = (!isTie && topPlayer) ? topPlayer.id : null;
    const winnerName = (!isTie && topPlayer) ? (topPlayer.name || topPlayer.displayName || topPlayer.id) : null;
    this.state.winnerId = winnerId;

    this.broadcast({
      type: 'match_won',
      teamMode: 'individual',
      winnerId,
      winnerName,
      allEliminated: survivors.length === 0,
      maxScore: Math.max(0, maxScore),
      scores: this.state.scores
    });

    this.persistState();
  }

  async handlePauseGame(socket, isOwner) {
    const attachment = socket.deserializeAttachment() || {};
    if (!(await this.isCallerOwner(attachment.uid, isOwner, attachment))) {
      this.send(socket, { type: 'error', message: 'owner_only' });
      return;
    }
    if (this.state.status !== 'in_progress') return;
    this.state.pausedReadingMs = this.remainingReadingMs();
    this.state.readingSeconds = Math.ceil(this.state.pausedReadingMs / 1000);
    this.state.remainingSeconds = this.remainingTimeSeconds();
    this.state.pausedPhaseMs = this.state.phaseDeadline
      ? Math.max(0, this.state.phaseDeadline - Date.now())
      : (this.state.pausedReadingMs + this.state.remainingSeconds * 1000);
    this.clearAllTimers();
    this.state.status = 'paused';
    this.state.paused = true;
    this.state.pausedAt = Date.now();
    // المنبّه يُمسح صراحةً حتى لا يصل أثناء التجميد؛ والاستئناف يُعيد تسليحه
    // بزمن متبقٍّ صحيح، وهذا هو «زحزحة الموعد بمدة الإيقاف» المنصوص عليه.
    this.clearAlarm();
    this.broadcast({ type: 'game_paused' });
    this.persistState();
  }

  async handleResumeGame(socket, isOwner) {
    const attachment = socket.deserializeAttachment() || {};
    if (!(await this.isCallerOwner(attachment.uid, isOwner, attachment))) {
      this.send(socket, { type: 'error', message: 'owner_only' });
      return;
    }
    if (this.state.status !== 'paused') return;
    this.state.status = 'in_progress';
    this.state.paused = false;
    const pausedForMs = this.state.pausedAt ? Date.now() - this.state.pausedAt : 0;
    this.state.pausedAt = null;
    this.broadcast({ type: 'game_resumed' });
    // إعادة تسليح المؤقّت والمنبّه بالزمن المتبقّي (لا بالزمن الأصلي)، فتكون
    // مدة الإيقاف قد زُحزحت فعلًا. وبدونها تفقد الجولة مهلة انتهائها إن أُخرج
    // الخادم من الذاكرة.
    if (
      this.state.roundState === 'answering' &&
      ((this.state.pausedPhaseMs || 0) > 0 || this.state.remainingSeconds > 0)
    ) {
      const readingMs = Math.max(0, Number(this.state.pausedReadingMs) || 0);
      const totalMs = Math.max(
        readingMs,
        Number(this.state.pausedPhaseMs) ||
          (readingMs + this.state.remainingSeconds * 1000),
      );
      const now = Date.now();
      this.state.readingSeconds = Math.ceil(readingMs / 1000);
      this.state.readingEndsAt = readingMs > 0 ? now + readingMs : null;
      this.state.phaseDeadline = now + totalMs;
      this.state.pausedReadingMs = null;
      this.state.pausedPhaseMs = null;
      this.startRoundCountdown();
      this.reschedulePendingBots();
    }
    if (this.state.roundState === 'revealed') {
      const delay = Math.max(0, this.state.pausedPhaseMs ?? 4000);
      this.state.phaseDeadline = Date.now() + delay;
      this.armAlarm(this.state.phaseDeadline);
      if (!this.isTest) this.interRoundTimer = setTimeout(() => this.alarm(), delay);
    }
    // لقطة تُعيد ضبط عدّاد العميل على قيمة الخادم (العدّادان كانا ينحرفان).
    this.broadcastSnapshot();
    console.log(`[COG] Resumed after ${pausedForMs}ms pause, remaining=${this.state.remainingSeconds}s`);
    this.persistState();
  }

  /**
   * إعادة المباراة إلى حالة «الانتظار» بتنظيف كامل، وبثّ الحدث واللقطة.
   *
   * **ولماذا دالة مستقلّة وليست داخل `handleStopGame`؟** لأن
   * `handleRemovePlayer` تحتاجها أيضًا: إزالة آخر لاعب من مباراة جارية يجب أن
   * تُعيد الحالة إلى الانتظار بنفس التنظيف، وإلا بقيت مباراة «جارية» بلا
   * لاعبين وبسؤال معلّق ومنبّه مسلَّح — أي حالة لا تُخرجها أي رسالة أخرى.
   * والتفريع إلى نسخة ثانية من التنظيف هو الطريق المضمون لانحراف النسختين.
   */
  resetMatchToWaiting() {
    this.clearAllTimers();
    this.state.status = 'waiting';
    this.state.phaseDeadline = null;
    this.state.readingEndsAt = null;
    this.state.pausedReadingMs = null;
    this.state.pausedPhaseMs = null;
    this.state.readingSeconds = 0;
    this.state.currentRound = 0;
    this.state.roundState = 'idle';
    this.state.winnerId = null;
    this.state.winnerTeamId = null;
    this.state.teamMode = 'individual';
    this.state.teams = [];
    this.state.activePairIds = [];
    // **تنظيف كامل.** كان الإيقاف يترك علم التجميد وإجابات الجولة وسؤالها
    // وأرصدة اللاعبين كما هي، فيبدأ ما بعد الإيقاف من حالة مباراة سابقة.
    this.state.paused = false;
    this.state.pausedAt = null;
    this.state.answers = {};
    this.state.streaks = {};
    this.state.currentQuestion = null;
    this.state.selectedQuestions = [];
    this.state.remainingSeconds = 0;
    this.state.totalRounds = 0;
    this.state.configuredRounds = 10;
    this.state.startingLives = 4;
    this.state.isDeciderPhase = false;
    this.state.players = (this.state.players || []).filter(
      (p) => p?.isAutoReplacement !== true,
    );
    this.state.bots = (this.state.bots || []).filter(
      (b) => b?.isAutoReplacement !== true,
    );
    for (const p of this.state.players) {
      p.score = 0;
      p.eliminated = false;
      delete p.teamId;
      this.state.scores[p.id] = 0;
      this.state.streaks[p.id] = 0;
    }
    this.broadcast({ type: 'game_stopped' });
    this.broadcastSnapshot();
  }

  async handleStopGame(socket, isOwner) {
    const attachment = socket.deserializeAttachment() || {};
    if (!(await this.isCallerOwner(attachment.uid, isOwner, attachment))) {
      this.send(socket, { type: 'error', message: 'owner_only' });
      return;
    }
    this.resetMatchToWaiting();
    this.persistState();
  }

  /**
   * إزالة عضو من المباراة — رسالة `remove_player`.
   *
   * **ولماذا رسالة صريحة ولا يكفي إغلاق المقبس؟** إغلاق المقبس يُغطّي من
   * غادر: يُنادى `webSocketClose` فيُستثنى من `waitingForIds` فورًا. أما
   * **المطرود** فمقبسه يبقى مفتوحًا حتى يقرّر عميله أن يُغلقه — وقد يتأخّر
   * ثوانيَ. وخلال ذلك يُحسب من «الحيّين المنتظَرين»، فلا تُحسم الجولة بإجابة
   * الحاضرين وتنتهي بمهلتها الكاملة. والغرفة المشتركة تنادي هذا الخطّاف
   * **قبل** تنفيذ الطرد (`room_detail_dialogs.dart`)، فتصل الإزالة إلى الخادم
   * قبل أن يعلم المقبس أنه صار خارج الغرفة.
   *
   * والاسم `remove_player` ليس اختيارًا حرًّا: هو عقد المشروع نفسه — القالب
   * المولِّد (`create_game_package_template.mjs`) و«حجر ورقة مقص» يسمّيانه
   * بهذا الاسم، وخريطة التتبّع تعرفه في R-010.
   *
   * **ولا يُغلق المقبس هنا عمدًا.** إغلاقه من الخادم يُطلق `onDone` في عميل
   * صراع العباقرة، وهو يُجدول إعادة اتصال تلقائيًا — فيدخل المطرود في حلقة
   * إعادة اتصال يرفضها `route.js` في كل محاولة (`room_membership_required`).
   * والإزالة من `state.players` وحدها كافية: `sendSnapshot` تحسب
   * `isSpectator` من القائمة، فينتقل المطرود إلى شاشة المتفرّج بلا حلقة، ثم
   * يُغلق عميله المقبس بنفسه عند مغادرة الغرفة (`disposeForRoom`).
   */
  async handleRemovePlayer(socket, isOwner, payload = {}) {
    const attachment = socket.deserializeAttachment() || {};
    const targetId = payload.playerId;
    if (!targetId) {
      this.send(socket, { type: 'error', message: 'missing_ids' });
      return;
    }
    // المالك يُزيل غيره، ولكل أحد أن يُزيل نفسه (انسحاب طوعي). ولا يُزيل
    // لاعبٌ لاعبًا آخر.
    const isSelf = attachment.uid === targetId;
    if (!isSelf && !(await this.isCallerOwner(attachment.uid, isOwner, attachment))) {
      this.send(socket, { type: 'error', message: 'owner_only' });
      return;
    }
    const index = this.state.players.findIndex((p) => p.id === targetId);
    // متفرّج، أو عضو أُزيل قبلاً: لا شيء يُفعل ولا خطأ يُقال. الإزالة عملية
    // ترميمية، وتكرارها ليس جريمة تستحق رسالة خطأ تُقلق اللاعب.
    if (index < 0) return;
    await this.applyMemberRemoval(targetId, {
      voluntaryLeave: isSelf && payload?.voluntaryLeave === true,
    });
  }

  /// **الإزالة الفعلية — مصدر واحد لأمر المالك وللإشعار الداخلي.**
  ///
  /// كان الجسم مكتوباً داخل `handleRemovePlayer` وحدها، وهو مسار يحتاج سوكتاً
  /// حيّاً. وحين ينقضي مهلة الانقطاع في `RoomPresenceObject` لا يوجد سوكت —
  /// لا للمطرود ولا لمدير — فيبقى اللاعب في `players` ويُحسب في
  /// `waitingForIds` فتنتهي كل جولة بمهلتها الكاملة، ويُحتسب في الفائز.
  async applyMemberRemoval(targetId, { voluntaryLeave = false } = {}) {
    if (!targetId) return;
    const index = this.state.players.findIndex((p) => p.id === targetId);
    if (index < 0) return;
    const running =
      this.state.status === 'in_progress' || this.state.status === 'paused';
    const candidate = this.state.players[index];
    const remainingActiveHumans = this.state.players.filter(
      (p) => p.id !== targetId && !p.isBot && p.eliminated !== true,
    );

    if (
      voluntaryLeave &&
      running &&
      candidate &&
      !candidate.isBot &&
      candidate.eliminated !== true &&
      remainingActiveHumans.length >= 1
    ) {
      const socketLang =
        this.getSockets()
          .map((s) => s.deserializeAttachment?.()?.languageCode)
          .find((l) => typeof l === 'string' && l.trim()) ||
        this.state.targetLanguage ||
        'ar';
      const excludedIds = [
        ...this.state.players.map((p) => p.id),
        ...this.state.players.map((p) => p.name).filter(Boolean),
        ...(this.state.bannedBots || []).flatMap((entry) => [entry.id, entry.name]).filter(Boolean),
      ];
      const picked = pickReplacementBot({
        languageCode: socketLang,
        bannedIds: excludedIds,
        existingIds: this.state.players.map((p) => p.id),
        preferredDifficulty: 'normal',
      });
      if (picked) {
        const diff = picked.botDifficulty === 'hard' ? 'hard' : 'normal';
        const botObj = {
          id: picked.id,
          name: picked.displayName,
          displayName: picked.displayName,
          isBot: true,
          botDifficulty: diff,
          score: candidate.score ?? (this.state.scores[targetId] ?? 0),
          eliminated: candidate.eliminated === true,
          ...(candidate.teamId ? { teamId: candidate.teamId } : {}),
          isAutoReplacement: true,
        };
        this.state.players[index] = botObj;
        this.state.bots = [
          ...(this.state.bots || []).filter((b) => b.id !== targetId),
          botObj,
        ];
        this.state.scores[botObj.id] =
          this.state.scores[targetId] ?? (candidate.score ?? 0);
        delete this.state.scores[targetId];
        if (!this.state.streaks) this.state.streaks = {};
        this.state.streaks[botObj.id] = this.state.streaks[targetId] || 0;
        delete this.state.streaks[targetId];
        if (this.state.answers[targetId] !== undefined) {
          this.state.answers[botObj.id] = this.state.answers[targetId];
          delete this.state.answers[targetId];
        }
        if (this.isTeamMode()) {
          for (const team of this.state.teams) {
            const mIdx = (team.memberIds || []).indexOf(targetId);
            if (mIdx >= 0) {
              team.memberIds[mIdx] = botObj.id;
              team.name = team.memberIds
                .map((id) => {
                  const member = this.state.players.find((p) => p.id === id);
                  return member ? (member.name || member.displayName || id) : id;
                })
                .join(' / ');
            }
          }
          this.state.activePairIds = (this.state.activePairIds || []).map((id) =>
            id === targetId ? botObj.id : id,
          );
        }
        this.broadcast({
          type: 'player_replaced',
          outgoingPlayerId: targetId,
          outgoingPlayerName: candidate.name || candidate.displayName || '',
          incomingPlayerId: botObj.id,
          incomingPlayerName: botObj.displayName,
          isAutoBot: true,
        });
        if (
          this.state.status === 'in_progress' &&
          this.state.roundState === 'answering' &&
          !botObj.eliminated &&
          (!this.isTeamMode() || (this.state.activePairIds || []).includes(botObj.id)) &&
          this.state.answers[botObj.id] === undefined &&
          !this.isTest &&
          this.state.currentQuestion
        ) {
          this.scheduleBotsAnswers(this.state.currentQuestion, [botObj]);
        } else {
          this.maybeEvaluateEarly();
        }
        this.broadcastSnapshot();
        this.persistState();
        return;
      }
    }

    const removed = this.state.players.splice(index, 1)[0];
    delete this.state.scores[targetId];
    delete this.state.answers[targetId];
    if (this.state.streaks) delete this.state.streaks[targetId];
    this.state.bots = (this.state.bots || []).filter((b) => b.id !== targetId);

    if (this.isTeamMode()) {
      const wasActiveDuelist = (this.state.activePairIds || []).includes(targetId);
      let replacementDuelistId = null;
      for (const team of this.state.teams) {
        if ((team.memberIds || []).includes(targetId)) {
          team.memberIds = team.memberIds.filter((id) => id !== targetId);
          team.name = team.memberIds
            .map((id) => {
              const member = this.state.players.find((p) => p.id === id);
              return member ? (member.name || member.displayName || id) : id;
            })
            .join(' / ');
          if (running && team.memberIds.length === 0) {
            team.eliminated = true;
          } else if (
            wasActiveDuelist &&
            running &&
            this.state.roundState === 'answering'
          ) {
            const candidate = team.memberIds.find((id) =>
              this.state.players.some((p) => p.id === id && !p.eliminated),
            );
            if (candidate) replacementDuelistId = candidate;
          }
        }
      }
      this.state.activePairIds = (this.state.activePairIds || []).filter(
        (id) => id !== targetId,
      );
      if (
        replacementDuelistId &&
        !this.state.activePairIds.includes(replacementDuelistId)
      ) {
        this.state.activePairIds.push(replacementDuelistId);
        if (!this.isTest && this.state.currentQuestion && this.state.status === 'in_progress') {
          this.reschedulePendingBots(this.state.currentQuestion);
        }
      }
    }

    if (running && this.state.players.length === 0) {
      // لم يبقَ أحد: لا فائز يُعلَن ولا سؤال معلّق. تُعاد المباراة إلى
      // الانتظار بنفس تنظيف الإيقاف (وهي تبثّ الحدث واللقطة).
      this.resetMatchToWaiting();
    } else {
      this.broadcast({
        type: 'player_removed',
        playerId: targetId,
        playerName: removed.name,
      });
      this.broadcastSnapshot();
      if (running) {
        // من بقي واحد غير مُقصى (أو فريق واحد في وضع الفرق) فقد حُسمت المباراة.
        const teamEliminatedMatchOver =
          this.isTeamMode() &&
          this.state.teams.filter(
            (t) => !t.eliminated && (t.memberIds || []).length > 0,
          ).length <= 1;
        if (
          teamEliminatedMatchOver ||
          this.state.players.filter((p) => !p.eliminated).length <= 1
        ) {
          this.checkMatchFinished();
        } else {
          this.maybeEvaluateEarly();
        }
      }
    }
    this.persistState();
  }

  async handleAddBot(socket, isOwner, payload = {}) {
    const attachment = socket.deserializeAttachment() || {};
    if (!(await this.isCallerRoomOwner(attachment.uid, isOwner, attachment))) {
      console.log('[COG] handleAddBot rejected: caller is not room owner');
      this.send(socket, { type: 'error', message: 'owner_only' });
      return;
    }
    // **البوتات تُضاف قبل المباراة فقط.** بوت يدخل مباراة جارية يبدأ برصيد
    // صفر بينما غيره على رصيد عدد الأسئلة، فيُقصى عند أول إجابة خاطئة بلا
    // أن يدري المالك. (RULES.ar.md §6: الإضافة قبل بدء المباراة.)
    if (this.state.status === 'in_progress' || this.state.status === 'paused') {
      console.log('[COG] handleAddBot rejected: match is running');
      this.send(socket, { type: 'error', message: 'bots_locked_during_match' });
      return;
    }
    if (this.state.players.length >= 4) {
      console.log(`[COG] handleAddBot rejected: max_players_reached (${this.state.players.length}/4)`);
      this.send(socket, { type: 'error', message: 'max_players_reached' });
      return;
    }
    const diff = payload.difficulty === 'hard' ? 'hard' : 'normal';
    const excludedIds = [
      ...this.state.players.map((p) => p.id),
      ...this.state.players.map((p) => p.name).filter(Boolean),
      // **والمحظور لا يُعاد توليده.** القائمة دائمة بين المباريات، فبلا هذا
      // الفحص يعود البوت المحظور باسمه نفسه عند أول إضافة — وهو بالضبط ما
      // يشتكي منه المالك.
      ...(this.state.bannedBots || []).flatMap((entry) => [entry.id, entry.name]).filter(Boolean),
    ];
    const picked = chooseRandomBot(payload.languageCode, excludedIds, diff);
    if (!picked) {
      this.send(socket, { type: 'error', message: 'no_available_bot' });
      return;
    }

    const botObj = {
      id: picked.id,
      name: picked.displayName,
      displayName: picked.displayName,
      isBot: true,
      botDifficulty: diff,
      score: 0
    };

    const randomName = botObj.displayName;
    const botId = botObj.id;

    this.state.players.push(botObj);
    this.state.bots.push(botObj);
    this.state.scores[botId] = 0;

    console.log(`[COG] Bot added successfully: ${randomName} (${botId}), diff=${diff}, totalContestants=${this.state.players.length}`);

    this.broadcast({
      type: 'bot_added',
      difficulty: diff,
      bot: botObj
    });
    this.broadcastSnapshot();
    this.persistState();
  }

  async handleRemoveBot(socket, isOwner, payload = {}) {
    const attachment = socket.deserializeAttachment() || {};
    if (!(await this.isCallerRoomOwner(attachment.uid, isOwner, attachment))) {
      console.log('[COG] handleRemoveBot rejected: caller is not room owner');
      this.send(socket, { type: 'error', message: 'owner_only' });
      return;
    }
    // ولا تُحذف أثناء المباراة أيضًا: الحذف يمحو رصيد البوت من `scores`
    // ويقلب «من ننتظره» في منتصف جولة.
    if (this.state.status === 'in_progress' || this.state.status === 'paused') {
      console.log('[COG] handleRemoveBot rejected: match is running');
      this.send(socket, { type: 'error', message: 'bots_locked_during_match' });
      return;
    }
    const botId = payload.botId;
    const index = this.state.players.findIndex((p) => p.isBot && (!botId || p.id === botId));
    if (index >= 0) {
      const removed = this.state.players.splice(index, 1)[0];
      this.state.bots = this.state.bots.filter((b) => b.id !== removed.id);
      delete this.state.scores[removed.id];
      delete this.state.answers[removed.id];

      console.log(`[COG] Bot removed: ${removed.name} (${removed.id}), remaining=${this.state.players.length}`);

      this.broadcast({
        type: 'bot_removed',
        botId: removed.id
      });
      this.broadcastSnapshot();
      this.persistState();
    }
  }

  async handleReplacePlayer(socket, isOwner, payload = {}) {
    const attachment = socket.deserializeAttachment() || {};
    if (!(await this.isCallerRoomOwner(attachment.uid, isOwner, attachment))) {
      this.send(socket, { type: 'error', message: 'owner_only_can_replace' });
      return;
    }
    const { outgoingPlayerId, incomingPlayerId, incomingPlayerName } = payload;
    if (!outgoingPlayerId || !incomingPlayerId) {
      this.send(socket, { type: 'error', message: 'missing_ids' });
      return;
    }
    if (this.state.players.some((p) => p.id === incomingPlayerId)) {
      this.send(socket, { type: 'error', message: 'replacement_rejects_spectator_or_active_member' });
      return;
    }
    // R-REPLACE-15: يُرفض الاستبدال بعد النهاية **وأثناء مرحلة كشف النتيجة**.
    // كان الفحص يقتصر على `finished`، فيُسمح بتغيير لاعب في اللحظة التي
    // يُعلَن فيها الجواب الصحيح — وهو ما يمنعه النصّ المنصوص عليه.
    if (this.state.status === 'finished' || this.state.roundState === 'revealed') {
      this.send(socket, { type: 'error', message: 'replacement_rejects_unsafe_transition' });
      return;
    }

    const playerIndex = this.state.players.findIndex((p) => p.id === outgoingPlayerId);
    if (playerIndex < 0) {
      this.send(socket, { type: 'error', message: 'outgoing_player_not_found' });
      return;
    }

    const incomingSocket = this.getSockets().find((candidate) => candidate.deserializeAttachment?.()?.uid === incomingPlayerId);
    const incomingMember = (incomingSocket?.deserializeAttachment?.()?.roomMembers || attachment.roomMembers || []).find((member) => (member.userId || member.uid || member.id) === incomingPlayerId);
    if (!incomingSocket || !incomingMember || incomingMember.isListener === true) {
      this.send(socket, { type: 'error', message: 'replacement_rejects_spectator_or_active_member' });
      return;
    }
    const oldPlayer = this.state.players[playerIndex];
    const inheritedScore = oldPlayer.score || 0;

    const replacement = {
      id: incomingPlayerId,
      name: incomingPlayerName || 'لاعب بديل',
      isBot: false,
      score: inheritedScore,
      // **وراثة حالة الإقصاء.** كان البديل يُبنى بلا `eliminated`، فيعود
      // حيًّا برصيد صفر ويُقصى عند أول إجابة خاطئة — أي أن استبدال لاعب مُقصى
      // كان بلا فائدة عملية.
      eliminated: oldPlayer.eliminated === true
    };
    if (oldPlayer.botDifficulty) {
      replacement.botDifficulty = oldPlayer.botDifficulty;
    }
    if (this.isTeamMode()) {
      for (const team of this.state.teams) {
        const idx = (team.memberIds || []).indexOf(outgoingPlayerId);
        if (idx >= 0) {
          team.memberIds[idx] = incomingPlayerId;
          team.name = team.memberIds
            .map((id) => {
              if (id === incomingPlayerId) return replacement.name;
              const member = this.state.players.find((p) => p.id === id);
              return member ? (member.name || member.displayName || id) : id;
            })
            .join(' / ');
          replacement.teamId = team.id;
          replacement.score = team.score || 0;
          replacement.eliminated = team.eliminated === true;
        }
      }
      this.state.activePairIds = (this.state.activePairIds || []).map((id) =>
        id === outgoingPlayerId ? incomingPlayerId : id,
      );
    }
    this.state.players[playerIndex] = replacement;
    this.state.bots = this.state.bots.filter((bot) => bot.id !== outgoingPlayerId);

    delete this.state.scores[outgoingPlayerId];
    this.state.scores[incomingPlayerId] = inheritedScore;
    if (!this.state.streaks) this.state.streaks = {};
    this.state.streaks[incomingPlayerId] = this.state.streaks[outgoingPlayerId] || 0;
    delete this.state.streaks[outgoingPlayerId];

    if (this.state.answers[outgoingPlayerId] !== undefined) {
      this.state.answers[incomingPlayerId] = this.state.answers[outgoingPlayerId];
      delete this.state.answers[outgoingPlayerId];
    }

    this.broadcast({
      type: 'player_replaced',
      outgoingPlayerId,
      outgoingPlayerName: oldPlayer.name,
      incomingPlayerId,
      incomingPlayerName: incomingPlayerName || 'لاعب بديل'
    });

    this.maybeEvaluateEarly();
    this.broadcastSnapshot();
    this.persistState();
  }

  broadcastSnapshot() {
    for (const socket of this.getSockets()) {
      this.sendSnapshot(socket);
    }
  }

  clearRoundTimer() {
    if (this.roundTimer) {
      clearInterval(this.roundTimer);
      this.roundTimer = null;
    }
  }

  clearAllTimers() {
    this.clearRoundTimer();
    this.clearAlarm();
    for (const timer of this.botTimers) {
      clearTimeout(timer);
    }
    this.botTimers = [];
    if (this.interRoundTimer) {
      clearTimeout(this.interRoundTimer);
      this.interRoundTimer = null;
    }
  }

  /// **وضع المتفرج — طلب العضو نفسه أو أمر المالك.**
  ///
  /// كانت اللعبة بلا معالج `set_spectator` أصلاً، و`setMemberSpectator` في
  /// `ImportedGamesRegistry` غير مسجَّلة لها. فالنتيجة: من يُفعِّل وضع
  /// المتفرج بعد دخوله يبقى في `state.players` كلاعب، ومن يدخل متفرجاً ثم
  /// يلغي الوضع **لا يُضاف إلى `state.players`** فيستحيل أن يُختار في
  /// `start_game`.
  async handleSetSpectator(socket, isOwner, payload = {}) {
    const attachment = socket.deserializeAttachment() || {};
    const targetId = payload.playerId || payload.userId || attachment.uid || '';
    if (!targetId) {
      this.send(socket, { type: 'error', message: 'missing_ids' });
      return;
    }
    const isSelf = targetId === attachment.uid;
    if (!isSelf &&
        !(await this.isCallerRoomOwner(attachment.uid, isOwner, attachment))) {
      this.send(socket, { type: 'error', message: 'owner_only' });
      return;
    }
    // **تغيير الدور أثناء مباراة جارية ممنوع:** اللاعب قد يكون بين الأسئلة
    // برصيد محسوب، ونقله إلى المتفرجين يُفسد حساب الفائز.
    if (this.state.status === 'in_progress' || this.state.status === 'paused') {
      this.send(socket, { type: 'error', message: 'match_in_progress' });
      return;
    }
    const wantsSpectator =
      payload.spectator === true || payload.isSpectator === true;
    const index = this.state.players.findIndex((p) => p.id === targetId);
    if (wantsSpectator) {
      if (index >= 0) {
        this.state.players.splice(index, 1);
        this.state.bots = (this.state.bots || []).filter((b) => b.id !== targetId);
        delete this.state.scores[targetId];
        delete this.state.answers[targetId];
      }
    } else if (index < 0) {
      const targetSocket = this.getSockets().find((candidate) => candidate.deserializeAttachment?.()?.uid === targetId);
      if (!targetSocket) {
        this.send(socket, { type: 'error', message: 'not_an_active_player' });
        return;
      }
      if (this.state.players.length >= 4) {
        this.send(socket, { type: 'error', message: 'max_players_reached' });
        return;
      }
      const name = payload.playerName || payload.displayName || targetId;
      // **ونفس شكل كائن اللاعب في `handleAddBot`** — بلا `eliminated`
      // (تُقرأ كـ`undefined` فتُعدّ `false`، وهذا مقصود) ومع `score: 0`.
      this.state.players.push({
        id: targetId,
        name,
        displayName: name,
        isBot: false,
        botDifficulty: 'normal',
        score: 0,
      });
      this.state.scores[targetId] = 0;
    }
    this.broadcast({
      type: 'player_role_changed',
      playerId: targetId,
      isSpectator: wantsSpectator,
    });
    this.broadcastSnapshot();
    this.persistState();
  }

  /// **حظر بوت — يُبقى محظوراً بين المباريات.**
  ///
  /// كان الحظر في العميل محلياً وحده: لا يُرسَل للخادم ولا يُخزَّن، فالبوت
  /// المحظور يعود عند أول `add_bot` تالٍ، والقائمة تُفقد مع إعادة فتح الشاشة.
  async handleBanBot(socket, isOwner, payload = {}) {
    const attachment = socket.deserializeAttachment() || {};
    if (!(await this.isCallerRoomOwner(attachment.uid, isOwner, attachment))) {
      this.send(socket, { type: 'error', message: 'owner_only' });
      return;
    }
    const botId = payload.botId;
    if (!botId) {
      this.send(socket, { type: 'error', message: 'missing_ids' });
      return;
    }
    if (this.state.status === 'in_progress' || this.state.status === 'paused') {
      this.send(socket, { type: 'error', message: 'bots_locked_during_match' });
      return;
    }
    const bot =
      (this.state.players || []).find((p) => p.id === botId) ||
      (this.state.bots || []).find((b) => b.id === botId);
    if (!bot || bot.isBot !== true) {
      this.send(socket, { type: 'error', message: 'bot_not_found' });
      return;
    }
    this.state.players = (this.state.players || []).filter((p) => p.id !== botId);
    this.state.bots = (this.state.bots || []).filter((b) => b.id !== botId);
    delete this.state.scores[botId];
    delete this.state.answers[botId];
    if (!Array.isArray(this.state.bannedBots)) this.state.bannedBots = [];
    if (!this.state.bannedBots.some((entry) => entry.id === botId)) {
      this.state.bannedBots.push(bot);
    }
    this.broadcast({ type: 'bot_room_banned', botId, botName: bot.name });
    this.broadcastSnapshot();
    this.persistState();
  }

  async handleUnbanBot(socket, isOwner, payload = {}) {
    const attachment = socket.deserializeAttachment() || {};
    if (!(await this.isCallerRoomOwner(attachment.uid, isOwner, attachment))) {
      this.send(socket, { type: 'error', message: 'owner_only' });
      return;
    }
    const botId = payload.botId;
    if (!botId) {
      this.send(socket, { type: 'error', message: 'missing_ids' });
      return;
    }
    const banned = (this.state.bannedBots || []).find((entry) => entry.id === botId);
    if (!banned) {
      this.send(socket, { type: 'error', message: 'bot_not_banned' });
      return;
    }
    this.state.bannedBots = this.state.bannedBots.filter((entry) => entry.id !== botId);
    this.broadcast({ type: 'bot_room_unbanned', botId, botName: banned.name });
    this.broadcastSnapshot();
    this.persistState();
  }

  /// **نقل الملكية داخل كائن اللعبة.**
  ///
  /// الملكية في هذا الملف تُقرأ من `state.ownerId` أولاً، ثم من ترويسة
  /// الاتصال. فبلا تحديثها يبقى المالك القديم يُمرّر أوامر الإدارة بعد أن
  /// نقل ملكية الغرفة فعلاً.
  async handleTransferOwnership(socket, isOwner, payload = {}) {
    const attachment = socket.deserializeAttachment() || {};
    if (!(await this.isCallerRoomOwner(attachment.uid, isOwner, attachment))) {
      this.send(socket, { type: 'error', message: 'owner_only' });
      return;
    }
    const newOwnerId = payload.newOwnerId || payload.ownerId || '';
    if (!newOwnerId) {
      this.send(socket, { type: 'error', message: 'missing_ids' });
      return;
    }
    this.state.ownerId = newOwnerId;
    this.broadcast({ type: 'ownership_transferred', newOwnerId });
    this.broadcastSnapshot();
    this.persistState();
  }

  async webSocketMessage(socket, raw) {
    await this.ensureState();
    const attachment = socket.deserializeAttachment() || {};
    const { uid, isOwner } = attachment;

    let message;
    try {
      message = JSON.parse(raw);
    } catch (_) {
      this.send(socket, { type: 'error', message: 'invalid_json' });
      return;
    }

    if (!message || typeof message !== 'object' || Array.isArray(message) || (message.payload != null && (typeof message.payload !== 'object' || Array.isArray(message.payload)))) {
      this.send(socket, { type: 'error', message: 'invalid_json' });
      return;
    }
    const type = message.type;
    const payload = message.payload || {};

    switch (type) {
      case 'join':
        await this.handleJoin(socket, uid, isOwner, payload);
        break;
      case 'start_game':
        await this.handleStartGame(socket, uid, isOwner, payload);
        break;
      case 'submit_answer':
        await this.handleSubmitAnswer(socket, uid, payload);
        break;
      case 'pause_game':
        await this.handlePauseGame(socket, isOwner);
        break;
      case 'resume_game':
        await this.handleResumeGame(socket, isOwner);
        break;
      case 'stop_game':
        await this.handleStopGame(socket, isOwner);
        break;
      case 'add_bot':
        await this.handleAddBot(socket, isOwner, payload);
        break;
      case 'remove_bot':
        await this.handleRemoveBot(socket, isOwner, payload);
        break;
      case 'replace_player':
        await this.handleReplacePlayer(socket, isOwner, payload);
        break;
      case 'remove_player':
        // الغرفة المشتركة تُبلّغ عن مغادرة عضو أو طرده (`handleMemberRemoved`).
        await this.handleRemovePlayer(socket, isOwner, payload);
        break;
      case 'set_spectator':
        await this.handleSetSpectator(socket, isOwner, payload);
        break;
      case 'ban_bot':
        await this.handleBanBot(socket, isOwner, payload);
        break;
      case 'unban_bot':
        await this.handleUnbanBot(socket, isOwner, payload);
        break;
      case 'transfer_ownership':
        await this.handleTransferOwnership(socket, isOwner, payload);
        break;
      default:
        this.send(socket, { type: 'error', message: 'unknown_message_type' });
    }
    await this.persistState();
  }

  async webSocketClose(socket) {
    // انقطاع لاعب قد يكون هو آخر من ننتظره، فلا داعي أن تنتظر الجولة مهلتها
    // الكاملة بعده. و`getSockets` قد لا يزال يُدرج المقبس المُغلَق، فنستثنيه
    // صراحةً.
    try {
      const attachment = socket?.deserializeAttachment?.() || {};
      await this.ensureState();
      this.maybeEvaluateEarly(attachment.uid || null);
    } catch (_) {
      // مسار الإغلاق لا يرمي استثناءً أبدًا.
    }
  }
}
