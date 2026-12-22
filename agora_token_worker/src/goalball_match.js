/// v10: ثوابت تسامح الشبكة (مللي ثانية). لا تغيّر سرعة الكرة ولا طول النافذة.
export const goalballPrepareThrowToleranceMs = 100;
export const goalballLatencyGraceMaxMs = 150;
export const goalballLatencyGraceMinMs = 20;

import { readFirestoreDocument } from './firestore_admin.js';
import {
  ensureManagePermission,
  ensureOwnerPermission,
} from './game_permissions.js';
import {
  ballSoundIntervalFor,
  defenseOpensAtFor,
  initialBallSoundIntervalMs,
} from './goalball_tempo.js';
import {
  chooseGoalballThrow,
  chooseRandomBot,
  goalballBotBlockPrepareOverlapMs,
  goalballBotReactionMs,
  goalballBotThrowDelayMs,
  isBotParticipant,
  pickReplacementBot,
  publicBot,
  shouldGoalballBotBlock,
} from './game_bots.js';

/// كل كم يُعاد التحقق من عضوية مرسل الأمر في الغرفة (5 دقائق: الطرد يُغلق المقبس فوراً).
const membershipCheckTtlMs = 5 * 60 * 1000;


async function verifyMembersHmac(env, membersJson, providedSig) {
  const secret = env.ROOM_MEMBERS_HMAC_KEY || env.AGORA_APP_CERTIFICATE || '';
  if (!secret) return true; // إذا لم يُضبط المفتاح، اسمح مؤقتاً للتوافق
  if (!providedSig) return false;
  const key = await crypto.subtle.importKey('raw', new TextEncoder().encode(secret), { name: 'HMAC', hash: 'SHA-256' }, false, ['sign']);
  const sig = await crypto.subtle.sign('HMAC', key, new TextEncoder().encode(membersJson));
  const bytes = new Uint8Array(sig);
  let binary = '';
  for (const b of bytes) binary += String.fromCharCode(b);
  const expected = btoa(binary).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/g, '');
  // مقارنة ثابتة الزمن
  if (expected.length !== providedSig.length) return false;
  let diff = 0;
  for (let i=0;i<expected.length;i++) diff |= expected.charCodeAt(i) ^ providedSig.charCodeAt(i);
  return diff === 0;
}

const memberCache = new Map();
const MEMBER_CACHE_TTL_MS = 30 * 1000;

async function cachedRoomMembers(env, roomId, fetcher) {
  const key = `members:${roomId}`;
  const cached = memberCache.get(key);
  if (cached && cached.expiresAt > Date.now()) return cached.value;
  const value = await fetcher();
  memberCache.set(key, { value, expiresAt: Date.now() + MEMBER_CACHE_TTL_MS });
  return value;
}

const targetScore = 5;
const goalResolutionSoundMs = 819;
const blockResolutionSoundMs = 331;

// مهلة الرمية: إن لم يرمِ حامل الكرة خلالها تُرمى الكرة تلقائياً باتجاه عشوائي.
const shotClockMs = 22000;
// تحذير مسموع قبل انتهاء المهلة، حتى لا يفاجأ اللاعب برمية لم يقم بها.
const shotClockWarningMs = 5000;
// إذا انقطع حامل الكرة تبقى الكرة باسمه (كما تنص التعليمات)، لكن بحدّ أقصى
// حتى لا تتجمّد المباراة على الخصم إلى الأبد إن لم يعد.
const shotClockHoldAfterDisconnectMs = 45000;

/**
 * طاولة مباراة واحدة لكل غرفة. تبقى الجهات ثابتة في الحالة المخزنة ولا تعاد
 * عند انقطاع اتصال لاعب. لا تقبل الأوامر إلا من WebSocket سبق توثيقه في Worker.
 */
export class GoalballMatchObject {
  constructor(ctx, env) {
    this.ctx = ctx;
    this.env = env;
    this.state = null;
    this.goalTimer = null;
    this.matchTimer = null;
    this.botDefenseTimer = null;
    this.botPrepareTimer = null;
    this.botThrowTimer = null;
    this.shotClockTimer = null;
    this.shotClockWarningTimer = null;
    this.shotClockHoldTimer = null;
    this.shotClockPlayerId = '';
    this._armedAlarmAt = 0;
  }

  hasOpenSockets() {
    if (typeof this.ctx?.getWebSockets !== 'function') return false;
    return this.ctx.getWebSockets().some((socket) => socket.readyState === 1);
  }

  async fetch(request) {
    const upgrade = request.headers.get('Upgrade');
    if (upgrade !== 'websocket') {
      // **إشعار داخلي من `RoomPresenceObject` وحده.** مسارات العميل العامة
      // تُعيد بناء الترويسات في `connectGoalball` ولا تُمرِّر هذه القيمة،
      // والطلب غير المرفوع بـ`Upgrade` لا يصل إلى الكائن من خارج العامل.
      if (request.headers.get('X-GamePlanet-Internal') === 'room-presence') {
        const removedUid = request.headers.get('X-GamePlanet-User-Id') || '';
        if (!removedUid) return new Response('Missing user', { status: 400 });
        const reason = request.headers.get('X-GamePlanet-Removal-Reason') || '';
        await this.ensureState();
        await this.applyPlayerRemoval(removedUid, {
          voluntaryLeave: reason === 'voluntary_leave',
        });
        return new Response('ok');
      }
      return new Response('Expected WebSocket', { status: 426 });
    }
    const uid = request.headers.get('X-GamePlanet-User-Id') || '';
    if (!uid) return new Response('Unauthenticated', { status: 401 });
    const isOwner = request.headers.get('X-GamePlanet-Is-Owner') === 'true';
    const canManageGame = isOwner || request.headers.get('X-GamePlanet-Can-Manage-Game') === 'true';
    const roomId = request.headers.get('X-GamePlanet-Room-Id') || '';
    const membersJson = request.headers.get('X-GamePlanet-Room-Members') || '[]';
    const providedSig = request.headers.get('X-GamePlanet-Room-Members-Sig') || '';
    // تحقق HMAC لمنع التلاعب بقائمة الأعضاء المرسلة من Worker
    if (!await verifyMembersHmac(this.env, membersJson, providedSig)) {
      return new Response('Invalid room members signature', { status: 401 });
    }
    let roomMembers = [];
    try {
      const parsed = JSON.parse(membersJson);
      if (Array.isArray(parsed)) roomMembers = parsed;
    } catch (_) {
      return new Response('Invalid room members', { status: 503 });
    }
    const [client, server] = Object.values(new WebSocketPair());
    this.ctx.acceptWebSocket(server);
    server.serializeAttachment({ uid, isOwner, canManageGame, roomId, roomMembers });
    await this.ensureState();
    // ترتيب الردهة يحدد المباراة المقبلة فقط. عند العودة أثناء مباراة جارية
    // نحدّث هذا الترتيب للمباراة التالية، ولا نمس playerOne/playerTwo الحالية.
    await this.recordLobbyConnection(uid);
    this.send(server, { type: 'snapshot', match: this.publicState() });
    this.resumeMatchAfterConnection().catch((error) =>
      console.error('goalball_resume_after_connection_failed', error),
    );
    this.broadcastPresence();
    return new Response(null, { status: 101, webSocket: client });
  }

  async webSocketMessage(socket, message) {
    try {
      await this.handleMessage(socket, message);
    } catch (error) {
      console.error('goalball_message_failed', error);
      this.send(socket, { type: 'error', code: 'server_error' });
    }
  }

  webSocketClose(socket) {
    const task = this.handleSocketClose(socket).catch((error) =>
      console.error('goalball_socket_close_failed', error?.stack || error),
    );
    if (typeof this.ctx?.waitUntil === 'function') {
      this.ctx.waitUntil(task);
    }
  }

  webSocketError(socket) {
    this.webSocketClose(socket);
  }

  /**
   * إغلاق السوكت مدخلٌ مثل `fetch`، فالحالة قد تكون أُخرجت من الذاكرة
   * (WebSocket Hibernation) و`this.state = null`. وكان الشرط `&& this.state`
   * يحمي من الانهيار لكنه **يفقد الانقطاع بصمت**: لا `disconnectedAt` ⇒ لا
   * `holdMatchForDisconnectedHolder` ولا إبلاغ للخصم، فتبقى المباراة معلّقة
   * إلى الأبد بعد إغلاق التطبيق قسراً. وهو العطل نفسه الذي أُصلح في حجر ورقة
   * مقص (`handleSocketClose` هناك) — والعقد: تُستدعى من كل مدخل وإغلاق السوكت منه.
   */
  async handleSocketClose(socket) {
    const identity = socket.deserializeAttachment() || {};
    const uid = identity?.uid || '';
    try {
      socket.close(1000, 'closed');
    } catch (_) {}
    await this.ensureState();
    if (uid && !this.isBot(uid) && this.state) {
      this.state.disconnectedAt ||= {};
      this.state.disconnectedAt[uid] = Date.now();
      this.ctx.storage.put('match', this.state).catch(() => {});
      this.holdMatchForDisconnectedHolder(uid);
    }
    this.broadcastPresence();
  }

  async ensureState() {
    if (this.state) return;
    this.state = (await this.ctx.storage.get('match')) || {
      status: 'waitingForPlayers',
      roomId: '',
      playerOne: null,
      playerTwo: null,
      ballHolderId: '',
      playerOneScore: 0,
      playerTwoScore: 0,
      targetScore,
      gameMode: 'normal',
      durationMinutes: 0,
      endsAt: 0,
      endedByTime: false,
      isDraw: false,
      round: 0,
      blockStreak: 0,
      maxBlockStreak: 0,
      noGoalRounds: 0,
      ballSoundIntervalMs: initialBallSoundIntervalMs,
      direction: null,
      attackerId: '',
      defenderId: '',
      defenseOpensAt: 0,
      throwDeadline: 0,
      inputReadyAt: 0,
      throwReadyAt: 0,
      shotClockEndsAt: 0,
      winnerId: null,
      botParticipant: null,
      extraBots: [],
      bannedBotIds: [],
      bannedBots: [],
      lobbyPlayerOrder: [],
      disconnectedAt: {},
      // ── الموعد المعلّق: الحقل الواحد الذي ينجو من إخراج الكائن ────────────
      //
      // `setTimeout` يعيش في **ذاكرة الكائن وحده**، وواجهة WebSocket Hibernation
      // (`ctx.acceptWebSocket`) تُخرج الكائن بعد خمول فتموت مؤقّتاته بلا أثر.
      // وسبق أن أُصلح هذا العطل نفسه في `ninety_nine_match.js` وفي حجر ورقة
      // مقص، والعقد هناك واحد: **الموعد يُحفظ، ويُسلَّح له `setAlarm`، ويستأنفه
      // `alarm()`**. وكانت كرة الهدف الوحيدة التي سلّحت منبّهًا لنهاية المباراة
      // الموقوتة وحدها، فسبعة مؤقّتات من ثمانية تموت مع الكائن: ساعة الرمية
      // (٢٢ ثانية) وتحذيرها (١٧)، ودور البوت، وصدّ البوت، وحسم الرمية، ومهلة
      // الانتظار بعد الانقطاع (٤٥). والنتيجة عطل **صامت دائم**: اللاعب ينتظر
      // الرمية التلقائية فلا تأتي، ولا رسالة خطأ، ولا شيء يخبره أن عليه فعلًا.
      //
      // والحقل واحد لا خمسة لأن المؤقّتات **متنافية**: `throwFor` يُلغي ساعة
      // الرمية وصدّ البوت وحسم الرمية قبل أن يبدأ، فلا يكون موعدان معلّقان
      // معًا إلا نهاية المباراة الموقوتة — وهي لها حقلها (`endsAt`) ومنبّهها
      // يُسلَّح على **أقرب** الموعدين.
      pending: null,
    };
    this.state.defenseOpensAt ||= 0;
    this.state.inputReadyAt ||= 0;
    this.state.throwReadyAt ||= 0;
    this.state.pendingDefenderId ||= '';
    this.state.lobbyPlayerOrder ||= [];
    this.state.disconnectedAt ||= {};
    this.state.extraBots ||= [];
    this.state.pending ||= null;
  }

  async recordLobbyConnection(uid) {
    if (!uid || this.isBot(uid)) return;
    const existing = Array.isArray(this.state.lobbyPlayerOrder)
      ? this.state.lobbyPlayerOrder
      : [];
    this.state.disconnectedAt ||= {};
    const disconnectedAt = this.state.disconnectedAt[uid] || 0;
    const elapsed = disconnectedAt ? Date.now() - disconnectedAt : 0;
    const wasLongDisconnect = Boolean(disconnectedAt && elapsed >= 16000);
    const nextOrder = [...existing.filter((id) => id !== uid), uid];
    const orderChanged =
      nextOrder.length !== existing.length ||
      nextOrder.some((id, idx) => existing[idx] !== id);
    this.state.lobbyPlayerOrder = nextOrder;
    let swapped = false;
    // إذا كانت المباراة متوقفة أو منتهية، يتبدل الترتيب والجهات فوراً عند الغياب الطويل
    if (wasLongDisconnect && this.state.status !== 'running' && this.state.playerOne && this.state.playerTwo) {
      if (this.state.playerOne.id === uid) {
        const temp = this.state.playerOne;
        this.state.playerOne = this.state.playerTwo;
        this.state.playerTwo = temp;
        this.state.ballHolderId = this.state.playerOne.id;
        this.broadcast({ type: 'snapshot', match: this.publicState() });
        swapped = true;
      }
    }
    const hadDisconnectMarker = Boolean(this.state.disconnectedAt[uid]);
    // مسح وقت الانقطاع عند إعادة الاتصال
    if (hadDisconnectMarker) {
      delete this.state.disconnectedAt[uid];
    }
    if (orderChanged || hadDisconnectMarker || swapped) {
      await this.persist();
    }
  }

  orderNextHumanSeats(firstPlayer, secondPlayer) {
    const order = this.state.lobbyPlayerOrder || [];
    const rank = (id) => {
      const index = order.indexOf(id);
      return index < 0 ? Number.MAX_SAFE_INTEGER : index;
    };
    return rank(secondPlayer.id) < rank(firstPlayer.id)
      ? [secondPlayer, firstPlayer]
      : [firstPlayer, secondPlayer];
  }

  async handleMessage(socket, rawMessage) {
    let message;
    try {
      message = JSON.parse(String(rawMessage));
    } catch (_) {
      return this.send(socket, { type: 'error', code: 'invalid_message' });
    }
    await this.ensureState();
    const identity = typeof socket.deserializeAttachment === 'function' ? (socket.deserializeAttachment() || {}) : {};
    // ── العضوية قبل الأمر ────────────────────────────────────────────────
    //
    // كان الخادم يثق بالهيدر الذي قُرئ لحظة فتح السوكت ولا يسأل بعدها. ومن
    // طُرد من الغرفة تبقى وثيقته محذوفة وسوكتُه مفتوحاً، فيرسل `throw`
    // و`defend` ويُلعب له. والفحص هنا دوريّ (٣٠ ثانية) لا لكل أمر — انظر
    // `isStillRoomMember`.
    if (!(await this.isStillRoomMember(socket, identity))) {
      return this.send(socket, { type: 'error', code: 'room_membership_required' });
    }
    if (this.isTimedMode() && this.state?.status === 'running' && Date.now() >= this.state.endsAt) {
      await this.finishTimedMatch();
      return;
    }
    switch (message.type) {
      case 'start':
        return this.start(socket, identity, message);
      case 'adoptLocalMatch':
        return this.adoptLocalMatch(socket, identity, message);
      case 'replacePlayer':
        return this.replacePlayer(socket, identity, message);
      case 'stop':
        return this.stop(socket, identity);
      case 'pause':
        return this.pause(socket, identity);
      case 'resume':
        return this.resume(socket, identity);
      case 'addBot':
        return this.addBot(socket, identity, message);
      case 'kickBot':
        return this.kickBot(socket, identity);
      case 'banBot':
        return this.banBot(socket, identity);
      case 'unbanBot':
        return this.unbanBot(socket, identity, message.botId);
      case 'removePlayer':
        // يُرسَل من الواجهة عند طرد عضو أو حظره: العضوية انتهت في Firestore،
        // والسوكت ما زال مفتوحاً.
        return this.removePlayer(socket, identity, message);
      case 'prepare':
        return this.prepare(socket, identity);
      case 'throw':
        return this.throwBall(socket, identity, message.direction);
      case 'defend':
        return this.defend(socket, identity, message.gesture);
      case 'thrownAck':
        return this.thrownAck(identity);
      case 'requestSnapshot':
        return this.send(socket, { type: 'snapshot', match: this.publicState() });
      case 'checkTimedFinish':
        if (this.isTimedMode() && this.state?.status === 'running' && Date.now() >= this.state.endsAt) {
          return this.finishTimedMatch();
        }
        return;
      default:
        return this.send(socket, { type: 'error', code: 'unknown_command' });
    }
  }

  async start(socket, identity, message) {
    // الصلاحية المخزَّنة قد تشيخ: المالك يمنح «إدارة المباريات» بعد فتح
    // الاتصال، فتبقى `false` هنا حتى إعادة الاتصال. النسخة الحقيقية تُقرأ
    // عند الشك وحده (لا عند كل أمر) — انظر `game_permissions.js`.
    if (!(await ensureManagePermission(this.env, socket, identity))) {
      return this.forbidden(socket);
    }
    if (this.state.status === 'running') {
      return this.send(socket, { type: 'error', code: 'game_already_running' });
    }
    let playerOne = sanitizePlayer(message.playerOne);
    let playerTwo = sanitizePlayer(message.playerTwo);
    if (Array.isArray(message.players)) {
      if (!playerOne && message.players.length >= 1) {
        playerOne = sanitizePlayer(message.players[0]);
      }
      if (!playerTwo && message.players.length >= 2) {
        playerTwo = sanitizePlayer(message.players[1]);
      }
    }
    const botParticipant = this.state.botParticipant || null;
    if (playerOne && playerTwo) {
      // Two human players are starting the match directly.
      // Bot stays seated in the room without playing or being kicked.
    } else if (botParticipant && playerOne && !playerTwo) {
      playerTwo = botAsPlayer(botParticipant);
    }
    let isTeamMode = false;
    let teamA = [];
    let teamB = [];
    let activePairIndex = 0;
    let teamTurnCount = 0;

    if (message.teamMateId && message.players && message.players.length === 4) {
      const leader = message.players.find(p => p.id === identity.uid) || message.players[0];
      const teamMate = message.players.find(p => p.id === message.teamMateId);
      const opponents = message.players.filter(p => p.id !== leader.id && p.id !== message.teamMateId);

      if (leader && teamMate && opponents.length === 2) {
        isTeamMode = true;
        teamA = [leader, teamMate];
        teamB = [opponents[0], opponents[1]];
        playerOne = leader;
        playerTwo = opponents[0];
      }
    }

    if (!playerOne || !playerTwo || playerOne.id === playerTwo.id) {
      return this.send(socket, { type: 'error', code: 'two_players_required' });
    }
    // لا نستنتج وجود البوت من خاصية غير موجودة على كائن اللاعب؛ نطابق المعرّف
    // صراحةً مع البوت الجالس في الغرفة.
    const isPlayingAgainstBot = Boolean(botParticipant) &&
      (playerTwo.id === botParticipant.id || playerOne.id === botParticipant.id);
    const [nextPlayerOne, nextPlayerTwo] = (isPlayingAgainstBot || isTeamMode)
      ? [playerOne, playerTwo]
      : this.orderNextHumanSeats(playerOne, playerTwo);
    this.cancelGoalTimer({ skipRefresh: true });
    this.cancelBotTimers({ skipRefresh: true });
    this.cancelMatchTimer();
    const gameMode = message.gameMode === 'freeGoals' ? 'freeGoals' : 'normal';
    const orientation = message.orientation || 'standard';
    const durationMinutes = Number(message.durationMinutes) || (gameMode === 'freeGoals' ? 3 : 0);
    if (gameMode === 'freeGoals' && (durationMinutes <= 0 || durationMinutes > 30)) {
      return this.send(socket, { type: 'error', code: 'invalid_free_goal_duration' });
    }
    // سقف الأهداف قابل للتخصيص في النمط العادي فقط. الخادم يقبل ١..٢٠
    // ويسقط بصمت للافتراضي (٥) عند أي قيمة غير صالحة.
    const customTargetScore = Number(message.targetScore);
    const effectiveTargetScore = (gameMode === 'normal'
      && Number.isInteger(customTargetScore)
      && customTargetScore >= 1
      && customTargetScore <= 20)
      ? customTargetScore
      : targetScore;
    const startsAt = Date.now();
    const endsAt = gameMode === 'freeGoals'
      ? startsAt + durationMinutes * 60 * 1000
      : 0;
    this.state = {
      status: 'running',
      roomId: typeof message.roomId === 'string' ? message.roomId : this.state.roomId,
      playerOne: nextPlayerOne,
      playerTwo: nextPlayerTwo,
      ballHolderId: nextPlayerOne.id,
      playerOneScore: 0,
      playerTwoScore: 0,
      targetScore: effectiveTargetScore,
      gameMode,
      // الاتجاه المخزَّن هو ما يقرؤه `expectedDefenseGesture()`. كان
      // المتغيّر المحلي يُقرأ من الرسالة ثم **يُهمَل**: لا سطر يكتبه في
      // `this.state`، فيبقى `this.state.orientation` غائباً ويسقط
      // التعبير دائماً إلى النافذة القياسية — أي أن الميزة لم تكن تعمل
      // من طرف الخادم وحده، حتى قبل أن يصل إليها العميل.
      orientation,
      durationMinutes: gameMode === 'freeGoals' ? durationMinutes : 0,
      endsAt,
      endedByTime: false,
      isDraw: false,
      round: 1,
      blockStreak: 0,
      maxBlockStreak: 0,
      noGoalRounds: 0,
      ballSoundIntervalMs: initialBallSoundIntervalMs,
      direction: null,
      attackerId: '',
      defenderId: '',
      defenseOpensAt: 0,
      throwDeadline: 0,
      inputReadyAt: 0,
      throwReadyAt: 0,
      shotClockEndsAt: 0,
      winnerId: null,
      botParticipant,
      extraBots: [],
      isTeamMode,
      teamA,
      teamB,
      activePairIndex,
      teamTurnCount,
      bannedBotIds: this.state.bannedBotIds || [],
      bannedBots: this.state.bannedBots || [],
      lobbyPlayerOrder: this.state.lobbyPlayerOrder || [],
      disconnectedAt: this.state.disconnectedAt || {},
      startedAt: Date.now(),
    };
    this.scheduleMatchEnd({ skipRefresh: true });
    if (!this.isBot(nextPlayerOne.id)) {
      this.scheduleShotClock(nextPlayerOne.id, { persistPending: false });
    } else {
      this.scheduleBotTurn({ persistPending: false });
    }
    await this.persist();
    this.broadcast({ type: 'started', match: this.publicState() });
  }

  /// يستكمل مباراة فردية بدأت أوفلاين على جهاز المالك (أو ينقل البوت الجالس) بمجرد دخول عضو أو متفرّج.
  async adoptLocalMatch(socket, identity, message) {
    if (!(await ensureManagePermission(this.env, socket, identity))) {
      return this.forbidden(socket);
    }
    if (this.state.status === 'running' || this.state.status === 'paused') {
      return this.send(socket, { type: 'snapshot', match: this.publicState() });
    }
    const mergedBannedMap = new Map();
    for (const raw of [...(this.state.bannedBots || []), ...(Array.isArray(message.bannedBots) ? message.bannedBots : [])]) {
      const sanitized = sanitizeBotParticipant(raw);
      if (sanitized) mergedBannedMap.set(sanitized.id, sanitized);
    }
    const bannedBots = [...mergedBannedMap.values()];
    const bannedBotIds = [...mergedBannedMap.keys()];
    const botParticipant = sanitizeBotParticipant(message.botParticipant);

    if (message.status === 'waitingForPlayers' || message.status === 'stopped') {
      if (typeof message.roomId === 'string' && message.roomId) {
        this.state.roomId = message.roomId;
      }
      if (botParticipant && !this.state.botParticipant) {
        this.state.botParticipant = botParticipant;
      }
      this.state.bannedBots = bannedBots;
      this.state.bannedBotIds = bannedBotIds;
      await this.persist();
      this.broadcast({ type: 'matchAdopted', match: this.publicState() });
      return;
    }

    const playerOne = sanitizePlayer(message.playerOne);
    if (!playerOne || !botParticipant || playerOne.id === botParticipant.id) {
      return this.send(socket, { type: 'error', code: 'two_players_required' });
    }
    const gameMode = message.gameMode === 'freeGoals' ? 'freeGoals' : 'normal';
    const rawDuration = Number(message.durationMinutes);
    const durationMinutes = gameMode === 'freeGoals'
      ? (Number.isInteger(rawDuration) && rawDuration >= 1 && rawDuration <= 30 ? rawDuration : 3)
      : 0;
    const rawTarget = Number(message.targetScore);
    const effectiveTargetScore = (gameMode === 'normal'
      && Number.isInteger(rawTarget)
      && rawTarget >= 1
      && rawTarget <= 20)
      ? rawTarget
      : targetScore;
    const orientation = ['standard', 'sameRight', 'sameLeft'].includes(message.orientation)
      ? message.orientation
      : 'standard';
    const adoptedStatus = message.status === 'paused' ? 'paused' : 'running';
    const parseNonNegInt = (val, fallback, max) => {
      const n = Number(val);
      return Number.isFinite(n) && n >= 0 ? Math.min(max, Math.floor(n)) : fallback;
    };
    const playerOneScore = parseNonNegInt(message.playerOneScore, 0, 10000);
    const playerTwoScore = parseNonNegInt(message.playerTwoScore, 0, 10000);
    const round = Math.max(1, parseNonNegInt(message.round, 1, 1000000));
    const noGoalRounds = parseNonNegInt(message.noGoalRounds, 0, 1000000);
    const blockStreak = parseNonNegInt(message.blockStreak, 0, 1000000);
    const maxBlockStreak = Math.max(blockStreak, parseNonNegInt(message.maxBlockStreak, 0, 1000000));
    const remainingMatchTimeMs = gameMode === 'freeGoals'
      ? parseNonNegInt(message.remainingMatchTimeMs, durationMinutes * 60 * 1000, 30 * 60 * 1000)
      : 0;
    const now = Date.now();
    const endsAt = (gameMode === 'freeGoals' && adoptedStatus === 'running')
      ? now + Math.max(1000, remainingMatchTimeMs)
      : 0;
    const ballHolderId = message.ballHolderId === botParticipant.id
      ? botParticipant.id
      : playerOne.id;
    const remainingThrowReadyMs = parseNonNegInt(message.remainingThrowReadyMs, 0, 5000);
    const remainingInputReadyMs = parseNonNegInt(message.remainingInputReadyMs, 0, 5000);

    this.cancelGoalTimer({ skipRefresh: true });
    this.cancelBotTimers({ skipRefresh: true });
    this.cancelMatchTimer();

    this.state = {
      status: adoptedStatus,
      roomId: typeof message.roomId === 'string' && message.roomId ? message.roomId : this.state.roomId,
      playerOne,
      playerTwo: botAsPlayer(botParticipant),
      ballHolderId,
      playerOneScore,
      playerTwoScore,
      targetScore: effectiveTargetScore,
      gameMode,
      orientation,
      durationMinutes,
      endsAt,
      endedByTime: false,
      isDraw: false,
      round,
      blockStreak,
      maxBlockStreak,
      noGoalRounds,
      ballSoundIntervalMs: ballSoundIntervalFor(noGoalRounds),
      direction: null,
      attackerId: '',
      defenderId: '',
      pendingDefenderId: '',
      defenseOpensAt: 0,
      throwDeadline: 0,
      inputReadyAt: remainingInputReadyMs > 0 ? now + remainingInputReadyMs : 0,
      throwReadyAt: remainingThrowReadyMs > 0 ? now + remainingThrowReadyMs : 0,
      shotClockEndsAt: 0,
      ...(adoptedStatus === 'paused' && gameMode === 'freeGoals'
        ? { remainingMatchTimeMs }
        : {}),
      winnerId: null,
      botParticipant,
      extraBots: [],
      isTeamMode: false,
      teamA: [],
      teamB: [],
      activePairIndex: 0,
      teamTurnCount: 0,
      bannedBotIds,
      bannedBots,
      lobbyPlayerOrder: this.state.lobbyPlayerOrder || [],
      disconnectedAt: this.state.disconnectedAt || {},
      startedAt: now,
    };
    if (adoptedStatus === 'running') {
      this.scheduleMatchEnd({ skipRefresh: true });
      if (!this.isBot(ballHolderId)) {
        this.scheduleShotClock(ballHolderId, { persistPending: false });
      } else {
        this.scheduleBotTurn({ persistPending: false });
      }
    }
    await this.persist();
    this.broadcast({ type: 'matchAdopted', match: this.publicState() });
  }

  async replacePlayer(socket, identity, message) {
    // **المالك وحده، لا مدير المباريات.** إدخال بوت أو طرده أو حظره أو
    // استبدال لاعب يغيّر تشكيل من يلعب، لا تشغيل مباراة — وهو ما يجعل
    // التفويض محدوداً فعلاً.
    if (!(await ensureOwnerPermission(this.env, socket, identity))) {
      return this.forbidden(socket);
    }
    if (this.state.status !== 'running') {
      return this.send(socket, { type: 'error', code: 'match_not_running' });
    }
    const currentTime = Date.now();
    const hasActiveResolutionTimer =
      (this.state.defenseOpensAt > currentTime) ||
      (this.state.throwDeadline > currentTime) ||
      (this.state.inputReadyAt > currentTime) ||
      (this.state.throwReadyAt > currentTime);
    if (this.state.direction !== null || hasActiveResolutionTimer ||
        this.state.attackerId || this.state.defenderId ||
        this.state.pendingDefenderId) {
      return this.send(socket, { type: 'error', code: 'replacement_not_safe_now' });
    }
    const outgoingPlayerId = typeof message.outgoingPlayerId === 'string'
      ? message.outgoingPlayerId
      : '';
    const incomingPlayerId = typeof message.incomingPlayerId === 'string'
      ? message.incomingPlayerId
      : '';
    const incomingPlayerName = typeof message.incomingPlayerName === 'string'
      ? message.incomingPlayerName.trim().slice(0, 80)
      : '';
    if (!outgoingPlayerId || !incomingPlayerId || outgoingPlayerId === incomingPlayerId) {
      return this.send(socket, { type: 'error', code: 'invalid_replacement' });
    }
    const outgoingInSlot = this.state.playerOne?.id === outgoingPlayerId
      ? 'playerOne'
      : this.state.playerTwo?.id === outgoingPlayerId
      ? 'playerTwo'
      : null;
    const outgoingInTeam = (this.state.teamA || []).some((p) => p?.id === outgoingPlayerId) ||
      (this.state.teamB || []).some((p) => p?.id === outgoingPlayerId);
    if (!outgoingInSlot && !outgoingInTeam) {
      return this.send(socket, { type: 'error', code: 'player_not_in_match' });
    }
    const incomingInMatch = this.state.playerOne?.id === incomingPlayerId ||
      this.state.playerTwo?.id === incomingPlayerId ||
      (this.state.teamA || []).some((p) => p?.id === incomingPlayerId) ||
      (this.state.teamB || []).some((p) => p?.id === incomingPlayerId);
    if (incomingInMatch) {
      return this.send(socket, { type: 'error', code: 'replacement_already_in_match' });
    }
    const slot = outgoingInSlot;
    const roomMember = (identity.roomMembers || []).find((member) =>
      member?.uid === incomingPlayerId,
    );
    // ── **المصدر الحيّ، لا لقطة لحظة الاتصال** ──────────────────────────
    //
    // كان الشرط `!roomMember` أيضاً، و`roomMember` تُقرأ من `identity.roomMembers`
    // — قائمة الأعضاء التي أرسلها الـWorker لحظة فتح **سوكت المالك**. ولو
    // كان المالك أول من فتح الغرفة (وهو الغالب) فالقائمة فيه وحده، فأي عضو
    // انضمّ بعده يُرفض استبداله بـ`replacement_not_eligible` **دائماً**.
    // أي أن الميزة كانت تعمل فقط على من كان موجوداً قبل المالك — وهو لا يقع.
    //
    // والقراءة الحيّة أدناه تكفي: هي تقول هل الوثيقة موجودة، وهل صاحبها بوت،
    // وهل هو متفرّج. واللقطة القديمة تُستعمل الآن **للإسراع فقط**: إن كان
    // العضو فيها بوتاً فلا حاجة لسؤال الشبكة.
    const membership = await this.readRoomMember(
      identity.roomId || this.state.roomId || '',
      incomingPlayerId,
    );
    if (!membership.configured) {
      return this.send(socket, { type: 'error', code: 'service_unavailable' });
    }
    if (!membership.ok) {
      return this.send(socket, { type: 'error', code: 'replacement_not_eligible' });
    }
    const fields = membership.data?.fields || {};
    if (roomMember?.isBot === true || fields.isBot?.booleanValue === true) {
      return this.send(socket, { type: 'error', code: 'replacement_not_eligible' });
    }
    if (fields.isGameListener?.booleanValue === true ||
        fields.role?.stringValue === 'listener') {
      return this.send(socket, { type: 'error', code: 'replacement_not_eligible' });
    }
    const incomingConnected = this.ctx.getWebSockets().some((candidate) =>
      candidate.readyState === WebSocket.OPEN &&
      candidate.deserializeAttachment()?.uid === incomingPlayerId,
    );
    if (!incomingConnected) {
      return this.send(socket, { type: 'error', code: 'replacement_not_connected' });
    }
    const previous = slot ? this.state[slot] : null;
    const outgoingPlayerName = (previous?.name || '').trim() ||
      (this.state.teamA || []).find((p) => p?.id === outgoingPlayerId)?.name ||
      (this.state.teamB || []).find((p) => p?.id === outgoingPlayerId)?.name || '';
    const trustedIncomingName = fields.displayName?.stringValue ||
      fields.name?.stringValue || incomingPlayerId;
    if (slot) {
      this.state[slot] = {
        ...previous,
        id: incomingPlayerId,
        name: trustedIncomingName.trim().slice(0, 60),
      };
    }
    // **والفرق تُحدَّث مع الخانات.** في وضع ٢ ضد ٢ تُقرأ الجهة من
    // `teamA`/`teamB` عند كل تبديل دور (`activePairIndex`)، لا من
    // `playerOne`/`playerTwo`. فلو غُيّر اللاعب في الخانتين وحدهما لبقي
    // الاسم القديم في الفريق، ويعود في الدور التالي — ويُحسب الهدف لشخص غادر.
    for (const key of ['teamA', 'teamB']) {
      const team = this.state[key];
      if (!Array.isArray(team)) continue;
      this.state[key] = team.map((player) =>
        player?.id === outgoingPlayerId
          ? { ...player, id: incomingPlayerId, name: trustedIncomingName.trim().slice(0, 60) }
          : player,
      );
    }
    for (const key of ['ballHolderId', 'attackerId', 'defenderId', 'pendingDefenderId']) {
      if (this.state[key] === outgoingPlayerId) this.state[key] = incomingPlayerId;
    }
    // إن كان اللاعب المستبدل هو حامل الكرة، أعد جدولة ساعة الرمية باسم اللاعب
    // الجديد. بلا هذا يبقى shotClockPlayerId باسم القديم، فتفشل الساعة عند
    // انتهاء المهلة لأن ballHolderId !== playerId.
    if (this.state.ballHolderId === incomingPlayerId &&
        this.state.status === 'running' &&
        this.state.direction === null &&
        !this.isBot(incomingPlayerId)) {
      this.scheduleShotClock(incomingPlayerId, { force: true });
    }
    this.state.lobbyPlayerOrder = [
      ...(this.state.lobbyPlayerOrder || []).filter((id) => id !== incomingPlayerId),
      incomingPlayerId,
    ];
    await this.persist();
    this.broadcast({
      type: 'playerReplaced',
      outgoingPlayerId,
      // **الاسم من الخادم لا المعرّف الخام:** الواجهة كانت تقرأ
      // `event.data['outgoingPlayerId']` وتضعه في جملة «تم استبدال اللاعب
      // {outgoing}» — فيُقرأ للمستخدم معرّف Firebase الخام (‎`Xk29f…`‎) بدل
      // اسم. والاسم موجود هنا قبل الكتابة، فإرساله أرخص من مطابقة في الواجهة.
      outgoingPlayerName,
      incomingPlayerId,
      incomingPlayerName: trustedIncomingName.trim().slice(0, 60),
      match: this.publicState(),
    });
  }

  async stop(socket, identity) {
    // الصلاحية المخزَّنة قد تشيخ: المالك يمنح «إدارة المباريات» بعد فتح
    // الاتصال، فتبقى `false` هنا حتى إعادة الاتصال. النسخة الحقيقية تُقرأ
    // عند الشك وحده (لا عند كل أمر) — انظر `game_permissions.js`.
    if (!(await ensureManagePermission(this.env, socket, identity))) {
      return this.forbidden(socket);
    }
    this.cancelGoalTimer({ skipRefresh: true });
    this.cancelBotTimers({ skipRefresh: true });
    this.cancelMatchTimer();
    this.cancelShotClock();
    this.state.status = 'stopped';
    this.state.direction = null;
    this.state.attackerId = '';
    this.state.defenderId = '';
    this.state.pendingDefenderId = '';
    this.state.defenseOpensAt = 0;
    this.state.throwDeadline = 0;
    this.state.inputReadyAt = 0;
    this.state.throwReadyAt = 0;
    await this.persist();
    this.broadcast({ type: 'stopped', match: this.publicState() });
  }

  async pause(socket, identity) {
    // الصلاحية المخزَّنة قد تشيخ: المالك يمنح «إدارة المباريات» بعد فتح
    // الاتصال، فتبقى `false` هنا حتى إعادة الاتصال. النسخة الحقيقية تُقرأ
    // عند الشك وحده (لا عند كل أمر) — انظر `game_permissions.js`.
    if (!(await ensureManagePermission(this.env, socket, identity))) {
      return this.forbidden(socket);
    }
    if (this.state.status !== 'running') return;
    this.cancelGoalTimer({ skipRefresh: true });
    this.cancelBotTimers({ skipRefresh: true });
    this.cancelMatchTimer();
    this.cancelShotClock();
    if (this.isTimedMode() && this.state.endsAt > Date.now()) {
      this.state.remainingMatchTimeMs = Math.max(0, this.state.endsAt - Date.now());
    }
    // If a throw was in flight when paused, reset ball to attacker
    if (this.state.direction !== null) {
      this.state.direction = null;
      this.state.defenseOpensAt = 0;
      this.state.throwDeadline = 0;
      this.state.pendingDefenderId = '';
      if (this.state.attackerId) {
        this.state.ballHolderId = this.state.attackerId;
      }
    }
    this.state.status = 'paused';
    await this.persist();
    this.broadcast({ type: 'paused', match: this.publicState() });
  }

  async resume(socket, identity) {
    // الصلاحية المخزَّنة قد تشيخ: المالك يمنح «إدارة المباريات» بعد فتح
    // الاتصال، فتبقى `false` هنا حتى إعادة الاتصال. النسخة الحقيقية تُقرأ
    // عند الشك وحده (لا عند كل أمر) — انظر `game_permissions.js`.
    if (!(await ensureManagePermission(this.env, socket, identity))) {
      return this.forbidden(socket);
    }
    if (this.state.status !== 'paused') return;
    this.state.status = 'running';
    if (this.isTimedMode() && this.state.remainingMatchTimeMs > 0) {
      this.state.endsAt = Date.now() + this.state.remainingMatchTimeMs;
      delete this.state.remainingMatchTimeMs;
      this.scheduleMatchEnd();
    }
    this.state.throwReadyAt = Date.now() + 1000;
    this.state.inputReadyAt = Date.now() + 1000;
    if (this.state.ballHolderId) {
      this.scheduleShotClock(this.state.ballHolderId);
      if (this.isBot(this.state.ballHolderId)) {
        this.scheduleBotTurn();
      }
    }
    await this.persist();
    this.broadcast({ type: 'resumed', match: this.publicState() });
  }

  async prepare(socket, identity) {
    if (this.state.status !== 'running') return;
    if (!this.isCurrentHolder(identity.uid)) return this.forbidden(socket);
    if (this.state.direction !== null) return;
    if (Date.now() < this.state.inputReadyAt) return;
    // إن جاء التحضير والرمي في تتابع سريع (20–50ms)، يبدأ الخادم throwDeadline
    // قبل أن يبدأ صوت الكرة عند المدافع (الذي ينتظر 330ms لئلا يقطع صوت
    // التحضير). اضبط throwReadyAt بحيث لا يبدأ الخادم قبله.
    // v10: هامش تسامح 100ms. الرمية تُرسَل من العميل بعد 330ms من تحضيره، لكن
    // فرق زمن الشبكة بين رسالتي التحضير والرمية كان يُنزل الفاصل على الخادم تحت
    // 330ms فتُسقَط الرمية بصمت ويظنّ اللاعب أن الجولة تجمّدت.
    const minThrowReadyAt = Date.now() + 330 - goalballPrepareThrowToleranceMs;
    if (this.state.throwReadyAt < minThrowReadyAt) {
      this.state.throwReadyAt = minThrowReadyAt;
    }
    this.broadcast({ type: 'prepared', holderId: identity.uid, round: this.state.round });
  }

  async throwBall(socket, identity, direction) {
    if (this.state.status !== 'running') return;
    if (!this.isCurrentHolder(identity.uid)) return this.forbidden(socket);
    return this.throwFor(identity.uid, direction, socket);
  }

  async throwFor(attackerId, direction, socket = null, { fromAlarm = false } = {}) {
    if (this.state.status !== 'running') return;
    if (!['center', 'up', 'down'].includes(direction)) {
      if (socket) this.send(socket, { type: 'error', code: 'invalid_direction' });
      return;
    }
    if (this.state.direction !== null) return;
    if (Date.now() < this.state.throwReadyAt) return;
    if (this.isTimedMode() && Date.now() >= this.state.endsAt) {
      await this.finishTimedMatch();
      return;
    }
    const defenderId = this.otherPlayer(attackerId);
    if (!defenderId) return;
    this.cancelGoalTimer({ skipRefresh: true });
    this.cancelBotDefense({ skipRefresh: true });
    this.cancelShotClock({ skipRefresh: true });
    this.state.direction = direction;
    this.state.ballSoundIntervalMs = ballSoundIntervalFor(
      this.state.noGoalRounds || 0,
      direction,
    );
    this.state.attackerId = attackerId;
    this.state.defenderId = defenderId;
    this.state.pendingDefenderId = '';
    const thrownAt = Date.now();
    this.state.defenseOpensAt = defenseOpensAtFor(
      thrownAt,
      this.state.ballSoundIntervalMs,
    );
    this.state.throwDeadline = thrownAt + this.state.ballSoundIntervalMs;
    const needsEvictionSafety = fromAlarm || !this.hasOpenSockets();
    this.broadcast({
      type: 'thrown',
      direction,
      attackerId,
      defenderId,
      round: this.state.round,
      defenseWindow: this.state.ballSoundIntervalMs,
      defenseOpensAt: this.state.defenseOpensAt,
      ballSoundIntervalMs: this.state.ballSoundIntervalMs,
    });
    this.thrownBroadcastAt = Date.now();
    this.thrownAckApplied = false;
    const serverTimeoutMs = Math.max(150, this.state.ballSoundIntervalMs + 1);
    this.goalTimer = setTimeout(() => {
      this.resolveThrowAtDeadline(attackerId).catch((error) =>
        console.error('goalball_timeout_failed', error),
      );
    }, serverTimeoutMs);
    if (needsEvictionSafety) {
      this.armPending('goal', attackerId, Date.now() + serverTimeoutMs);
    } else if (this.state.pending) {
      this.state.pending = null;
      this.refreshAlarm();
    }
    if (this.isBot(defenderId)) this.scheduleBotDefense({ skipAlarm: !needsEvictionSafety });
  }

  async defend(socket, identity, gesture) {
    if (this.state.direction === null) return;
    if (this.state.status !== 'running' || identity.uid !== this.state.defenderId) {
      return this.forbidden(socket);
    }
    const now = Date.now();
    const earliestDefendAt = this.state.defenseOpensAt || 0;
    const latestDefendAt = this.state.throwDeadline || 0;
    if (now < earliestDefendAt || (latestDefendAt > 0 && now > latestDefendAt)) {
      return this.send(socket, {
        type: 'defend_rejected',
        reason: now < earliestDefendAt ? 'early' : 'late',
      });
    }
    const expected = this.expectedDefenseGesture();
    if (gesture !== expected) {
      return this.send(socket, { type: 'missed_defense', expected });
    }
    return this.markDefensePending(identity.uid);
  }

  async thrownAck(identity) {
    if (this.state?.status !== 'running' || this.state.direction === null) return;
    if (identity.uid !== this.state.defenderId || this.thrownAckApplied) return;
    this.thrownAckApplied = true;
    const rtt = Date.now() - (this.thrownBroadcastAt || Date.now());
    if (!Number.isFinite(rtt) || rtt < goalballLatencyGraceMinMs) return;
    const grace = Math.min(goalballLatencyGraceMaxMs, Math.round(rtt));
    if (grace <= 0) return;
    this.state.defenseOpensAt += grace;
    this.state.throwDeadline += grace;
    const attackerId = this.state.attackerId;
    this.cancelGoalTimer({ skipRefresh: true });
    const delay = Math.max(150, this.state.throwDeadline - Date.now() + 1);
    this.goalTimer = setTimeout(() => {
      this.resolveThrowAtDeadline(attackerId).catch((error) =>
        console.error('goalball_timeout_failed', error),
      );
    }, delay);
    if (this.state.pending?.kind === 'goal' || !this.hasOpenSockets()) {
      this.armPending('goal', attackerId, Date.now() + delay);
    }
  }

  async markDefensePending(defenderId) {
    if (this.state.status !== 'running' || defenderId !== this.state.defenderId) return;
    this.state.pendingDefenderId = defenderId;
  }

  async resolveThrowAtDeadline(attackerId, { fromAlarm = false } = {}) {
    if (this.state.status !== 'running' || this.state.attackerId !== attackerId) return;
    const pendingDefenderId = this.state.pendingDefenderId;
    if (pendingDefenderId && pendingDefenderId === this.state.defenderId) {
      return this.resolveBlock(pendingDefenderId, { fromAlarm });
    }
    return this.scoreGoal(attackerId);
  }

  async resolveBlock(defenderId, { fromAlarm = false } = {}) {
    if (this.state.status !== 'running' || defenderId !== this.state.defenderId) return;
    this.cancelGoalTimer({ skipRefresh: true });
    this.cancelBotDefense({ skipRefresh: true });
    this.state.ballHolderId = defenderId;
    // احسم الجولة أولاً (تصفير direction وزيادة round).
    this.state.direction = null;
    this.state.attackerId = '';
    this.state.defenderId = '';
    this.state.defenseOpensAt = 0;
    this.state.throwDeadline = 0;
    this.state.pendingDefenderId = '';
    this.state.inputReadyAt = Date.now();
    this.state.throwReadyAt = Date.now() + blockResolutionSoundMs;
    this.state.round += 1;
    this.state.blockStreak += 1;
    this.state.maxBlockStreak = Math.max(this.state.maxBlockStreak || 0, this.state.blockStreak);
    this.state.noGoalRounds = (this.state.noGoalRounds || 0) + 1;
    this.state.ballSoundIntervalMs = ballSoundIntervalFor(this.state.noGoalRounds || 0);
    // تبديل الزوج **قبل** بث blocked حتى تحمل اللقطة اللاعبين الجدد،
    // ولكن بث teamDuelSwitched نفسه يُؤجَّل إلى ما بعد blocked حتى لا
    // تتداخل نغمة إعلان التبديل مع صوت الصد.
    let switchedPair = null;
    if (this.state.isTeamMode) {
      this.state.teamTurnCount += 1;
      if (this.state.teamTurnCount % 2 === 0) {
        this.state.activePairIndex = (this.state.activePairIndex + 1) % 2;
        const newPlayerOne = this.state.teamA[this.state.activePairIndex];
        const newPlayerTwo = this.state.teamB[this.state.activePairIndex];
        this.state.playerOne = newPlayerOne;
        this.state.playerTwo = newPlayerTwo;

        const isTeamA = this.state.teamA.some(p => p.id === defenderId);
        this.state.ballHolderId = isTeamA ? newPlayerOne.id : newPlayerTwo.id;

        switchedPair = {
          playerOneId: newPlayerOne.id,
          playerTwoId: newPlayerTwo.id,
          playerOneName: newPlayerOne.name || '',
          playerTwoName: newPlayerTwo.name || '',
          newHolderId: this.state.ballHolderId,
        };
      }
    }
    const shouldPersist = fromAlarm || !this.hasOpenSockets();
    if (shouldPersist) {
      await this.persist();
    }
    // اللقطة الآن تحمل الزوج الجديد (إن بُدِّل).
    this.broadcast({ type: 'blocked', by: defenderId, match: this.publicState() });
    // بث teamDuelSwitched **بعد** blocked — الواجهة تؤجّل نغمته حتى ينتهي صوت الصد.
    if (switchedPair) {
      this.broadcast({
        type: 'teamDuelSwitched',
        ...switchedPair,
        holderId: this.state.ballHolderId,
        match: this.publicState(),
      });
    }
    if (this.isTimedMode() && Date.now() >= this.state.endsAt) {
      await this.finishTimedMatch();
      return;
    }
    // استعمل ballHolderId (المُحدَّث بعد التبديل) لا defenderId القديم.
    const nextHolderId = this.state.ballHolderId;
    if (this.isBot(nextHolderId)) {
      this.scheduleBotTurn();
    } else {
      this.scheduleShotClock(nextHolderId, { persistPending: shouldPersist });
    }
  }

  async scoreGoal(attackerId) {
    if (this.state.status !== 'running' || this.state.attackerId !== attackerId) return;
    this.cancelGoalTimer({ skipRefresh: true });
    this.cancelBotDefense({ skipRefresh: true });
    // احفظ جهة المهاجم **قبل** تبديل الزوج — بعد التبديل يتغير playerOne
    // فيُقرأ attackerScore من الفريق الخاسر ولا تنتهي المباراة عند الهدف الخامس.
    const isAttackerSideOne = attackerId === this.state.playerOne?.id;
    if (isAttackerSideOne) {
      this.state.playerOneScore += 1;
    } else {
      this.state.playerTwoScore += 1;
    }
    const attackerScore = isAttackerSideOne
      ? this.state.playerOneScore
      : this.state.playerTwoScore;
    // احسم فوز المباراة **قبل** تبديل الزوج وبث teamDuelSwitched.
    if (this.state.gameMode === 'normal' && attackerScore >= (this.state.targetScore || targetScore)) {
      this.cancelBotTimers();
      this.cancelMatchTimer();
      this.state.status = 'finished';
      this.state.direction = null;
      this.state.attackerId = '';
      this.state.defenderId = '';
      this.state.defenseOpensAt = 0;
      this.state.throwDeadline = 0;
      this.state.pendingDefenderId = '';
      this.state.inputReadyAt = 0;
      this.state.throwReadyAt = 0;
      this.state.winnerId = attackerId;
      await this.persist();
      this.broadcast({ type: 'finished', winnerId: attackerId, match: this.publicState() });
      return;
    }
    const defenderId = this.otherPlayer(attackerId);
    this.state.ballHolderId = defenderId;
    // احسم الجولة (تصفير direction وزيادة round).
    this.state.direction = null;
    this.state.attackerId = '';
    this.state.defenderId = '';
    this.state.defenseOpensAt = 0;
    this.state.throwDeadline = 0;
    this.state.pendingDefenderId = '';
    this.state.inputReadyAt = Date.now();
    this.state.throwReadyAt = Date.now() + goalResolutionSoundMs;
    this.state.round += 1;
    this.state.blockStreak = 0;
    this.state.noGoalRounds = 0;
    this.state.ballSoundIntervalMs = initialBallSoundIntervalMs;
    // تبديل الزوج **قبل** بث goal حتى تحمل اللقطة اللاعبين الجدد،
    // ولكن بث teamDuelSwitched نفسه يُؤجَّل إلى ما بعد goal حتى لا
    // تتداخل نغمة إعلان التبديل مع صوت الهدف.
    let switchedPair = null;
    if (this.state.isTeamMode) {
      this.state.teamTurnCount += 1;
      if (this.state.teamTurnCount % 2 === 0) {
        this.state.activePairIndex = (this.state.activePairIndex + 1) % 2;
        const newPlayerOne = this.state.teamA[this.state.activePairIndex];
        const newPlayerTwo = this.state.teamB[this.state.activePairIndex];
        this.state.playerOne = newPlayerOne;
        this.state.playerTwo = newPlayerTwo;

        const isTeamA = this.state.teamA.some(p => p.id === defenderId);
        this.state.ballHolderId = isTeamA ? newPlayerOne.id : newPlayerTwo.id;

        switchedPair = {
          playerOneId: newPlayerOne.id,
          playerTwoId: newPlayerTwo.id,
          playerOneName: newPlayerOne.name || '',
          playerTwoName: newPlayerTwo.name || '',
          newHolderId: this.state.ballHolderId,
        };
      }
    }
    // اللقطة الآن تحمل الزوج الجديد (إن بُدِّل).
    this.broadcast({ type: 'goal', scorerId: attackerId, match: this.publicState() });
    // بث teamDuelSwitched **بعد** goal — الواجهة تؤجّل نغمته حتى ينتهي صوت الهدف.
    if (switchedPair) {
      this.broadcast({
        type: 'teamDuelSwitched',
        ...switchedPair,
        holderId: this.state.ballHolderId,
        match: this.publicState(),
      });
    }
    if (this.isTimedMode() && Date.now() >= this.state.endsAt) {
      await this.finishTimedMatch();
      return;
    }
    // استعمل ballHolderId (المُحدَّث بعد التبديل) لا defenderId القديم.
    const nextHolderId = this.state.ballHolderId;
    if (this.isBot(nextHolderId)) {
      this.scheduleBotTurn({ persistPending: false });
    } else {
      this.scheduleShotClock(nextHolderId, { persistPending: false });
    }
    await this.persist();
  }

  async addBot(socket, identity, message) {
    // **المالك وحده، لا مدير المباريات.** إدخال بوت أو طرده أو حظره أو
    // استبدال لاعب يغيّر تشكيل من يلعب، لا تشغيل مباراة — وهو ما يجعل
    // التفويض محدوداً فعلاً.
    if (!(await ensureOwnerPermission(this.env, socket, identity))) {
      return this.forbidden(socket);
    }
    if (this.state.status === 'running') {
      return this.send(socket, { type: 'error', code: 'cannot_add_bot_during_match' });
    }
    if (this.state.botParticipant) {
      return this.send(socket, { type: 'error', code: 'bot_already_present' });
    }
    const bot = chooseRandomBot(
      message.languageCode,
      this.state.bannedBotIds || [],
      message.difficulty,
    );
    if (!bot) return this.send(socket, { type: 'error', code: 'no_available_bot' });
    this.state.roomId = typeof message.roomId === 'string'
      ? message.roomId
      : this.state.roomId;
    this.state.botParticipant = bot;
    await this.persist();
    this.broadcast({ type: 'botAdded', bot: publicBot(bot), match: this.publicState() });
  }

  async kickBot(socket, identity) {
    // **المالك وحده، لا مدير المباريات.** إدخال بوت أو طرده أو حظره أو
    // استبدال لاعب يغيّر تشكيل من يلعب، لا تشغيل مباراة — وهو ما يجعل
    // التفويض محدوداً فعلاً.
    if (!(await ensureOwnerPermission(this.env, socket, identity))) {
      return this.forbidden(socket);
    }
    return this.removeBot('botKicked');
  }

  async banBot(socket, identity) {
    // **المالك وحده، لا مدير المباريات.** إدخال بوت أو طرده أو حظره أو
    // استبدال لاعب يغيّر تشكيل من يلعب، لا تشغيل مباراة — وهو ما يجعل
    // التفويض محدوداً فعلاً.
    if (!(await ensureOwnerPermission(this.env, socket, identity))) {
      return this.forbidden(socket);
    }
    return this.removeBot('botRoomBanned', { ban: true });
  }

  async unbanBot(socket, identity, botId) {
    // **المالك وحده، لا مدير المباريات.** إدخال بوت أو طرده أو حظره أو
    // استبدال لاعب يغيّر تشكيل من يلعب، لا تشغيل مباراة — وهو ما يجعل
    // التفويض محدوداً فعلاً.
    if (!(await ensureOwnerPermission(this.env, socket, identity))) {
      return this.forbidden(socket);
    }
    if (typeof botId !== 'string' || !botId) {
      return this.send(socket, { type: 'error', code: 'invalid_bot' });
    }
    const bannedBots = this.state.bannedBots || [];
    const bot = bannedBots.find((entry) => entry?.id === botId);
    if (!bot) return this.send(socket, { type: 'error', code: 'bot_not_banned' });
    this.state.bannedBots = bannedBots.filter((entry) => entry?.id !== botId);
    this.state.bannedBotIds = (this.state.bannedBotIds || []).filter(
      (id) => id !== botId,
    );
    await this.persist();
    this.broadcast({ type: 'botRoomUnbanned', bot: publicBot(bot), match: this.publicState() });
  }

  /// يُخرج لاعباً من المباراة لأن عضويته في الغرفة انتهت (طرد أو حظر).
  ///
  /// **ولماذا أمرٌ على الخادم:** طرد العضو يحذف وثيقته من `rooms/{id}/members`
  /// ويترك سوكت اللعبة مفتوحاً. فيبقى المطرود يرى المباراة ويرسل `throw`/
  /// `defend` كأنه فيها — و`handleMessage` لا يسأل عن العضوية. والنتيجة أن
  /// من طُرد يستطيع الفوز بمباراة لا يخصّه.
  ///
  /// **وإغلاق السوكت وحده لا يكفي:** اللعبة تعمل على الحالة لا على الاتصال،
  /// فالمطرود قد يعود باتصال جديد (الهيدر يُقرأ من الـWorker فيُرفض هناك)،
  /// لكن خاناته في `playerOne`/`playerTwo` تبقى مملوءة باسمه فيُحسب له هدف
  /// لا يلعبه. فتُفرَّغ الخانات وتُوقف المباراة، ويُعاد اللاعبون إلى الردهة.
  ///
  /// **والمباراة تُوقف لا تُترك ناقصة:** «كرة الهدف» لعبة طرفين؛ إخراج أحدهم
  /// من منتصف رمية يجعل كل نتيجة بعدها بلا معنى. والإيقاف قرارٌ صريح يُسمعه
  /// الجميع (`stopped`) بدل أن يظنّ الباقي أن الخصم انقطع وأنه سيعود.
  async removePlayer(socket, identity, message) {
    const targetId = typeof message.playerId === 'string'
      ? message.playerId.trim()
      : '';
    if (!targetId) {
      return this.send(socket, { type: 'error', code: 'invalid_player' });
    }
    // اسمح للاعب بإزالة نفسه عند المغادرة الطوعية، أو للمالك بإزالة أي لاعب.
    const isSelf = Boolean(identity?.uid && identity.uid === targetId);
    if (!isSelf) {
      const allowed = await ensureOwnerPermission(this.env, socket, identity);
      if (!allowed) return this.forbidden(socket);
    }
    const voluntaryLeave = isSelf && message.voluntaryLeave === true;
    await this.applyPlayerRemoval(targetId, { voluntaryLeave });
  }

  /// **إزالة اللاعب من الحالة — مصدر واحد لمسارين.**
  ///
  /// المسار الأول أمر المالك على سوكت حيّ. والثاني إشعار داخلي من
  /// `RoomPresenceObject` حين ينقضي مهلة الانقطاع ولا يوجد أي سوكت — لا
  /// للمطرود ولا لمدير. وكانت الإزالة مكتوبة داخل `removePlayer` وحدها،
  /// فيبقى المطرود في التشكيل عند الطرد التلقائي، وتُحتسب له الأدوار.
  async applyPlayerRemoval(targetId, { voluntaryLeave = false } = {}) {
    const inSlot = this.state.playerOne?.id === targetId ||
      this.state.playerTwo?.id === targetId;
    const inTeam = (this.state.teamA || []).some((p) => p?.id === targetId) ||
      (this.state.teamB || []).some((p) => p?.id === targetId);
    const wasPlaying = inSlot || inTeam;
    const wasBot = this.isBot(targetId);

    const activeIds = new Set(
      [
        this.state.playerOne?.id,
        this.state.playerTwo?.id,
        ...(this.state.teamA || []).map((p) => p?.id),
        ...(this.state.teamB || []).map((p) => p?.id),
      ].filter(Boolean),
    );
    const remainingHumanIds = [...activeIds].filter(
      (id) => id !== targetId && !this.isBot(id),
    );

    if (
      voluntaryLeave &&
      wasPlaying &&
      !wasBot &&
      (this.state.status === 'running' || this.state.status === 'paused') &&
      remainingHumanIds.length >= 1
    ) {
      const picked = pickReplacementBot({
        languageCode: 'ar',
        bannedIds: this.state.bannedBotIds || [],
        existingIds: [
          ...activeIds,
          ...(this.state.extraBots || []).map((b) => b.id),
          ...(this.state.botParticipant ? [this.state.botParticipant.id] : []),
        ],
        preferredDifficulty: 'normal',
      });
      if (picked) {
        const replacementBot = sanitizeBotParticipant(picked) || {
          id: picked.id,
          displayName: picked.displayName,
          locale: picked.locale || 'ar',
          difficulty: 'standard',
          isBot: true,
        };
        const outgoingName =
          (this.state.playerOne?.id === targetId ? this.state.playerOne?.name : '') ||
          (this.state.playerTwo?.id === targetId ? this.state.playerTwo?.name : '') ||
          (this.state.teamA || []).find((p) => p?.id === targetId)?.name ||
          (this.state.teamB || []).find((p) => p?.id === targetId)?.name ||
          targetId;
        const botSlotPlayer = botAsPlayer(replacementBot);

        this.state.extraBots = [...(this.state.extraBots || []), replacementBot];
        if (this.state.playerOne?.id === targetId) this.state.playerOne = botSlotPlayer;
        if (this.state.playerTwo?.id === targetId) this.state.playerTwo = botSlotPlayer;
        for (const key of ['teamA', 'teamB']) {
          const team = this.state[key];
          if (Array.isArray(team)) {
            this.state[key] = team.map((player) =>
              player?.id === targetId ? botSlotPlayer : player,
            );
          }
        }
        this.state.lobbyPlayerOrder = (this.state.lobbyPlayerOrder || [])
          .filter((id) => id !== targetId);

        if (this.state.ballHolderId === targetId || this.shotClockPlayerId === targetId) {
          this.cancelShotClock({ skipRefresh: true });
        }
        if (this.state.ballHolderId === targetId) this.state.ballHolderId = replacementBot.id;
        if (this.state.attackerId === targetId) this.state.attackerId = replacementBot.id;
        if (this.state.defenderId === targetId) this.state.defenderId = replacementBot.id;
        if (this.state.pendingDefenderId === targetId) {
          this.state.pendingDefenderId = replacementBot.id;
        }

        if (this.state.status === 'running') {
          if (this.state.direction !== null && this.state.attackerId === replacementBot.id) {
            const remainingThrowMs = Math.max(20, (this.state.throwDeadline || 0) - Date.now());
            const botId = replacementBot.id;
            this.cancelGoalTimer({ skipRefresh: true });
            this.goalTimer = setTimeout(() => {
              this.resolveThrowAtDeadline(botId).catch((error) =>
                console.error('goalball_timeout_failed', error),
              );
            }, remainingThrowMs);
            if (this.state.pending?.kind === 'goal' || !this.hasOpenSockets()) {
              this.armPending('goal', botId, Date.now() + remainingThrowMs);
            }
          }
          if (
            this.state.direction !== null &&
            this.state.defenderId === replacementBot.id &&
            !this.state.pendingDefenderId
          ) {
            this.scheduleBotDefense({ skipAlarm: !this.hasOpenSockets() });
          } else if (
            this.state.direction === null &&
            this.state.ballHolderId === replacementBot.id
          ) {
            this.scheduleBotTurn();
          }
        }

        await this.persist();
        this.broadcast({
          type: 'playerReplaced',
          outgoingPlayerId: targetId,
          outgoingPlayerName: (outgoingName || '').trim(),
          incomingPlayerId: replacementBot.id,
          incomingPlayerName: replacementBot.displayName,
          isAutoBot: true,
          match: this.publicState(),
        });
        this.closeMemberSockets(targetId);
        return;
      }
    }

    if (this.state.playerOne?.id === targetId) this.state.playerOne = null;
    if (this.state.playerTwo?.id === targetId) this.state.playerTwo = null;
    for (const key of ['teamA', 'teamB']) {
      const team = this.state[key];
      if (Array.isArray(team)) {
        this.state[key] = team.filter((player) => player?.id !== targetId);
      }
    }
    this.state.lobbyPlayerOrder = (this.state.lobbyPlayerOrder || [])
      .filter((id) => id !== targetId);
    if (this.state.ballHolderId === targetId) this.state.ballHolderId = '';
    if (this.state.attackerId === targetId) this.state.attackerId = '';
    if (this.state.defenderId === targetId) this.state.defenderId = '';
    if (this.state.pendingDefenderId === targetId) this.state.pendingDefenderId = '';

    if (wasPlaying && !wasBot && this.state.status === 'running') {
      this.cancelGoalTimer();
      this.cancelMatchTimer();
      this.cancelBotTimers();
      this.cancelShotClock();
      this.state.status = 'stopped';
      this.state.direction = null;
      this.state.defenseOpensAt = 0;
      this.state.throwDeadline = 0;
      this.state.inputReadyAt = 0;
      this.state.throwReadyAt = 0;
    }
    await this.persist();
    this.broadcast({
      type: 'playerRemoved',
      playerId: targetId,
      match: this.publicState(),
    });
    if (wasPlaying && !wasBot && this.state.status === 'stopped') {
      this.broadcast({ type: 'stopped', match: this.publicState() });
    }
    this.closeMemberSockets(targetId);
  }

  /// يُغلق كل سوكت يخصّ هذا المستخدم.
  ///
  /// `4001` رمز خاص بالتطبيق (‎4000–4999 متاحة للتطبيقات): العميل يميّزه عن
  /// الانقطاع الشبكي فلا يعيد المحاولة تلقائياً — وإعادة المحاولة هي بالضبط
  /// ما لا نريده لمن أُخرج.
  closeMemberSockets(uid) {
    if (!uid) return;
    for (const candidate of this.ctx.getWebSockets()) {
      const attachment = candidate.deserializeAttachment() || {};
      if (attachment.uid !== uid) continue;
      try {
        candidate.close(4001, 'removed_from_room');
      } catch (_) {}
    }
  }

  /// هل ما زال مرسل الأمر عضواً في الغرفة؟
  ///
  /// **الفحص دوريّ لا لكل أمر:** القراءة من Firestore عند كل ضغطة زر تُضيف
  /// قراءة لكل رمية في كل مباراة. فالنتيجة تُحفظ في المرفق مع ختم وقت،
  /// وتُعاد القراءة بعد `membershipCheckTtlMs` أو عند أول رفض.
  ///
  /// **ولا يُمنع أحد عند تعذّر التحقق:** إن لم تكن الخدمة الإدارية مهيّأة أو
  /// تعذّرت القراءة، نُكمل — الـWorker تحقّق من العضوية عند فتح الاتصال
  /// (HMAC)، فالمنع هنا حزام إضافي لا الحارس الوحيد.
  async isStillRoomMember(socket, identity) {
    const uid = identity?.uid || '';
    const roomId = identity?.roomId || this.state?.roomId || '';
    if (!uid || !roomId) return true;
    const checkedAt = Number(identity.membershipCheckedAt) || 0;
    if (identity.member === true && Date.now() - checkedAt < membershipCheckTtlMs) {
      return true;
    }
    const membership = await this.readRoomMember(roomId, uid);
    if (!membership.configured) return true;
    try {
      if (typeof socket.serializeAttachment === 'function') {
        socket.serializeAttachment({
          ...identity,
          member: membership.ok,
          membershipCheckedAt: Date.now(),
        });
      }
    } catch (_) {}
    return membership.ok;
  }

  // لا تبدّل إعادة الاتصال أو فقدانه جهات اللاعبين: تبقى الجهتان وحامل الكرة
  // ثابتين طوال المباراة، ويعاد تشغيل العمل الآلي فقط عند عودة القناة.
  // تُبقى هذه نقطة عقد صريحة (no-op) لأن اختبارات الردهة تتحقق من أن استدعاءها
  // لا يزحزح اللاعب البشري من الجهة الأولى ولا يسلّم الكرة إلى البوت.
  async handoffHumanToBot(userId) {
    return;
  }

  async removeBot(eventType, { ban = false } = {}) {
    const bot = this.state.botParticipant;
    if (!bot) return;
    this.cancelGoalTimer();
    this.cancelBotTimers();
    if (ban && !(this.state.bannedBotIds || []).includes(bot.id)) {
      this.state.bannedBotIds = [...(this.state.bannedBotIds || []), bot.id];
      this.state.bannedBots = [...(this.state.bannedBots || []), publicBot(bot)];
    }
    const botWasActive = this.isBot(this.state.playerOne?.id || '') ||
      this.isBot(this.state.playerTwo?.id || '');
    if (this.state.status === 'running' && botWasActive) {
      this.state.status = 'stopped';
      this.state.direction = null;
      this.state.attackerId = '';
      this.state.defenderId = '';
      this.state.defenseOpensAt = 0;
      this.state.throwDeadline = 0;
    }
    this.state.botParticipant = null;
    await this.persist();
    this.broadcast({ type: eventType, bot: publicBot(bot), match: this.publicState() });
  }

  // لا تبدّل إعادة الاتصال أو فقدانه جهات اللاعبين. عند عودة لاعب تُستأنف
  // اللقطة المخزنة نفسها، ويعاد فقط تشغيل مؤقت البوت أو حسم الرمية التي انتهى
  // موعدها بينما كانت القناة مقطوعة.
  async resumeMatchAfterConnection() {
    if (this.state?.status !== 'running') return;
    if (this.isTimedMode()) {
      if (Date.now() >= this.state.endsAt) {
        await this.finishTimedMatch();
        return;
      }
      this.scheduleMatchEnd();
    }
    if (this.state.direction !== null) {
      if (
        this.state.throwDeadline > 0 &&
        Date.now() >= this.state.throwDeadline &&
        this.state.attackerId
      ) {
        await this.resolveThrowAtDeadline(this.state.attackerId);
        return;
      }
      if (this.state.throwDeadline > 0 && this.state.attackerId) {
        this.cancelGoalTimer();
        const attackerId = this.state.attackerId;
        this.goalTimer = setTimeout(() => {
          this.resolveThrowAtDeadline(attackerId).catch((error) =>
            console.error('goalball_resumed_timeout_failed', error),
          );
        }, Math.max(0, this.state.throwDeadline - Date.now()));
        this.armPending('goal', attackerId, this.state.throwDeadline);
      }
      if (
        this.isBot(this.state.defenderId) &&
        !this.state.pendingDefenderId
      ) {
        this.scheduleBotDefense({ skipAlarm: this.hasOpenSockets() });
      }
      return;
    }
    if (this.isBot(this.state.ballHolderId)) {
      this.scheduleBotTurn();
    } else {
      this.scheduleShotClock(this.state.ballHolderId);
    }
  }

  scheduleBotDefense({ skipAlarm = false } = {}) {
    this.cancelBotDefense({ skipRefresh: true });
    const defenderId = this.state.defenderId;
    const bot = this.botFor(defenderId);
    if (!bot || !shouldGoalballBotBlock(bot, this.state.ballSoundIntervalMs)) return;
    const thrownAt = this.state.throwDeadline - this.state.ballSoundIntervalMs;
    const elapsedMs = Math.max(0, Date.now() - thrownAt);
    const delay = Math.max(
      0,
      goalballBotReactionMs(bot, this.state.ballSoundIntervalMs) - elapsedMs,
    );
    this.botDefenseTimer = setTimeout(() => {
      if (this.state?.defenderId === defenderId && Date.now() <= this.state.throwDeadline) {
        this.markDefensePending(defenderId).catch((error) =>
          console.error('goalball_bot_defense_failed', error),
        );
      }
    }, delay);
    if (!skipAlarm) {
      this.armPending('botDefense', defenderId, Date.now() + delay);
    }
  }

  scheduleBotTurn({ persistPending = true } = {}) {
    this.cancelBotTurn({ skipRefresh: true });
    const bot = this.botFor(this.state.ballHolderId);
    if (!bot || !this.isBot(this.state.ballHolderId)) return;
    const now = Date.now();
    const startWait = (this.state.round === 1 && this.state.startedAt)
      ? Math.max(0, this.state.startedAt + 800 - now)
      : 0;
    const throwReadyRemaining = Math.max(0, (this.state.throwReadyAt || 0) - now);
    const inputReadyRemaining = Math.max(0, (this.state.inputReadyAt || 0) - now);
    // بعد الصد مباشرة (`inputReadyRemaining === 0` والمدة المتبقية ضمن صوت الصد)،
    // نسمح للبوت ببدء التحضير أثناء ذيل صوت الصد كما يفعل اللاعب البشري السريع،
    // بينما يظل الرمي الفعلي محروساً بأن ينتهي `throwReadyAt` أولاً.
    const canOverlapPrepare =
      startWait === 0 &&
      inputReadyRemaining === 0 &&
      throwReadyRemaining > 0 &&
      throwReadyRemaining <= blockResolutionSoundMs;
    const effectiveThrowReadyWait = canOverlapPrepare
      ? Math.max(0, throwReadyRemaining - goalballBotBlockPrepareOverlapMs(bot))
      : throwReadyRemaining;
    const readyDelay = Math.max(0, startWait, effectiveThrowReadyWait, inputReadyRemaining);
    this.botPrepareTimer = setTimeout(() => {
      if (this.state?.status !== 'running' || !this.isBot(this.state.ballHolderId)) return;
      const fireAt = Date.now();
      if (
        fireAt < (this.state.inputReadyAt || 0) ||
        (startWait > 0 && fireAt < this.state.startedAt + 800) ||
        (!canOverlapPrepare && fireAt < (this.state.throwReadyAt || 0))
      ) {
        this.scheduleBotTurn();
        return;
      }
      this.broadcast({ type: 'prepared', holderId: bot.id, round: this.state.round });
      const throwDelay = Math.max(
        goalballBotThrowDelayMs(bot),
        (this.state.throwReadyAt || 0) - Date.now(),
      );
      this.botThrowTimer = setTimeout(() => {
        if (this.state?.status === 'running' && this.isBot(this.state.ballHolderId)) {
          this.throwFor(bot.id, chooseGoalballThrow()).catch((error) =>
            console.error('goalball_bot_throw_failed', error),
          );
        }
      }, throwDelay);
      // المرحلة الثانية قصيرة (<1ث): نحفظها ونُسلّحها فقط إن لم يكن هناك اتصال مفتوح.
      if (!this.hasOpenSockets()) {
        this.armPending('botTurn', bot.id, Date.now() + throwDelay);
      }
    }, readyDelay);
    this.armPending('botTurn', bot.id, Date.now() + readyDelay, { persistPending });
  }

  botFor(uid) {
    if (!uid) return null;
    if (isBotParticipant(this.state?.botParticipant, uid)) {
      return this.state.botParticipant;
    }
    const extra = (this.state?.extraBots || []).find((entry) =>
      isBotParticipant(entry, uid),
    );
    return extra || null;
  }

  isBot(uid) {
    return Boolean(this.botFor(uid));
  }

  expectedDefenseGesture() {
    if (this.state.direction === 'up' || this.state.direction === 'down') {
      return this.state.direction;
    }
    if (this.state.orientation === 'sameRight') return 'left';
    if (this.state.orientation === 'sameLeft') return 'right';
    return this.state.attackerId === this.state.playerOne?.id ? 'left' : 'right';
  }

  isCurrentHolder(uid) {
    return this.state.status === 'running' && this.state.ballHolderId === uid;
  }

  otherPlayer(uid) {
    if (uid === this.state.playerOne?.id) return this.state.playerTwo?.id || '';
    if (uid === this.state.playerTwo?.id) return this.state.playerOne?.id || '';
    return '';
  }

  publicState() {
    return {
      roomId: this.state.roomId,
      status: this.state.status,
      playerOneId: this.state.playerOne?.id || '',
      playerOneName: this.state.playerOne?.name || 'اللاعب الأول',
      playerTwoId: this.state.playerTwo?.id || '',
      playerTwoName: this.state.playerTwo?.name || 'اللاعب الثاني',
      ballHolderId: this.state.ballHolderId,
      playerOneScore: this.state.playerOneScore,
      playerTwoScore: this.state.playerTwoScore,
      targetScore: this.state.targetScore,
      gameMode: this.state.gameMode || 'normal',
      durationMinutes: this.state.durationMinutes || 0,
      endsAt: this.state.endsAt || 0,
      endedByTime: this.state.endedByTime === true,
      isDraw: this.state.isDraw === true,
      round: this.state.round,
      noGoalRounds: this.state.noGoalRounds || 0,
      blockStreak: this.state.blockStreak || 0,
      maxBlockStreak: this.state.maxBlockStreak || 0,
      // القيمة المخزّنة هي نفسها التي بُثّت في حدث thrown، وتحمل مدة الاتجاه
      // الفعلي — وقد تتفرّع بين الجهات لو اختلفت مددها في `throwSoundDurationMs`
      // (اليوم كل المدد تساوي أسماء مراحلها، فالاتجاه لا يغيّر الرقم). إعادة
      // حسابها بلا اتجاه كانت تجعل كل عميل يسمع رمية بمدة مختلفة عن الآخر.
      ballSoundIntervalMs:
        this.state.ballSoundIntervalMs || ballSoundIntervalFor(this.state.noGoalRounds || 0),
      orientation: this.state.orientation || 'standard',
      isTeamMode: this.state.isTeamMode === true,
      teamAIds: (this.state.teamA || []).map((p) => p.id),
      teamBIds: (this.state.teamB || []).map((p) => p.id),
      teamANames: (this.state.teamA || []).map((p) => p.name || ""),
      teamBNames: (this.state.teamB || []).map((p) => p.name || ""),
      defenseOpensAt: this.state.defenseOpensAt || 0,
      inputReadyAt: this.state.inputReadyAt || 0,
      throwReadyAt: this.state.throwReadyAt || 0,
      shotClockEndsAt: this.state.shotClockEndsAt || 0,
      remainingMatchTimeMs: this.state.remainingMatchTimeMs || 0,
      direction: this.state.direction,
      winnerId: this.state.winnerId,
      botParticipant: publicBot(this.state.botParticipant),
      bannedBots: (this.state.bannedBots || []).map(publicBot),
    };
  }

  async readRoomMember(roomId, uid) {
    return cachedRoomMembers(this.env, `member:${roomId}:${uid}`, async () => {
      return readFirestoreDocument(this.env, `rooms/${roomId}/members/${uid}`);
    });
  }

  async persist() {
    await this.ctx.storage.put('match', this.state);
  }

  forbidden(socket) {
    return this.send(socket, { type: 'error', code: 'not_allowed' });
  }

  cancelShotClock({ skipRefresh = false } = {}) {
    if (this.shotClockTimer) clearTimeout(this.shotClockTimer);
    if (this.shotClockWarningTimer) clearTimeout(this.shotClockWarningTimer);
    if (this.shotClockHoldTimer) clearTimeout(this.shotClockHoldTimer);
    this.shotClockTimer = null;
    this.shotClockWarningTimer = null;
    this.shotClockHoldTimer = null;
    this.shotClockPlayerId = '';
    if (this.state) this.state.shotClockEndsAt = 0;
    // إلغاء المؤقّتات في الذاكرة **لا يكفي**: الموعد المعلّق يعيش في التخزين
    // أيضًا، فلو بقي لاستأنفه `alarm()` بعد الإخراج وأعاد ساعةً أُلغيت.
    this.clearPending('shotClock', { skipRefresh: true });
    this.clearPending('shotClockHold', { skipRefresh });
  }

  scheduleShotClock(playerId, { force = false, persistPending = true } = {}) {
    if (!playerId || this.isBot(playerId)) return;
    // إعادة الاتصال كانت تُعيد تشغيل الساعة من الصفر، فيستطيع اللاعب تأخير رميته
    // بلا حد بمجرد قطع الشبكة وإعادتها. لا نعيد الجدولة إلا إذا تغيّر حامل الكرة
    // أو طُلب ذلك صراحةً بعد انقطاع مطوّل.
    if (!force && this.shotClockTimer && this.shotClockPlayerId === playerId) {
      return;
    }
    this.cancelShotClock({ skipRefresh: true });
    const remainingThrowWait = Math.max(0, (this.state.throwReadyAt || 0) - Date.now());
    const delay = remainingThrowWait + shotClockMs;
    this.shotClockPlayerId = playerId;
    this.state.shotClockEndsAt = Date.now() + delay;
    const warnAt = delay - shotClockWarningMs;
    if (warnAt > 0) {
      this.shotClockWarningTimer = setTimeout(() => {
        if (this.state?.status !== 'running') return;
        if (this.state.ballHolderId !== playerId || this.state.direction !== null) return;
        this.broadcast({
          type: 'shotClockWarning',
          holderId: playerId,
          remainingMs: shotClockWarningMs,
          match: this.publicState(),
        });
      }, warnAt);
    }
    this.shotClockTimer = setTimeout(() => {
      if (this.state?.status === 'running' && this.state.ballHolderId === playerId && this.state.direction === null) {
        // انتهت مهلة الـ 22 ثانية دون رمي: ترمى الكرة تلقائياً باتجاه عشوائي صالح
        const directions = ['center', 'up', 'down'];
        const randomDir = directions[Math.floor(Math.random() * directions.length)];
        this.throwFor(playerId, randomDir).catch((error) =>
          console.error('goalball_shotclock_throw_failed', error)
        );
      }
    }, delay);
    // ساعة الرمية موعدٌ محفوظ، لا مؤقّت ذاكرة وحده: بلا هذا السطر يبقى الكائن
    // بلا منبّه في الوضع العادي (الافتراضي)، فيُخرَج بعد خمول وتموت الساعة،
    // فيمسك اللاعب الكرة ولا تُرمى أبدًا ولا يصل أي خطأ.
    this.armPending('shotClock', playerId, this.state.shotClockEndsAt, { persistPending });
  }

  /**
   * التعليمات تَعِد بأن الكرة تبقى محفوظة باسم اللاعب المنقطع حتى يعود، لكن
   * ساعة الرمية كانت تظل تعمل فتُرمى الكرة باسمه بعد 22 ثانية. نوقف الساعة هنا،
   * مع حدّ زمني أقصى يعيدها إن لم يعد اللاعب حتى لا تتعطّل المباراة على الخصم.
   */
  holdMatchForDisconnectedHolder(uid) {
    if (this.state?.status !== 'running') return;
    if (this.state.ballHolderId !== uid) return;
    this.cancelShotClock();
    this.shotClockHoldTimer = setTimeout(() => {
      this.shotClockHoldTimer = null;
      if (this.state?.status !== 'running') return;
      if (this.state.ballHolderId !== uid) return;
      if (this.isUserConnected(uid)) return;
      this.scheduleShotClock(uid, { force: true });
    }, shotClockHoldAfterDisconnectMs);
    // مهلة الانتظار ٤٥ ثانية — أطول من نافذة الإسبات بكثير، فهي **أولى**
    // المؤقّتات موتًا مع الكائن إن لم يُسلَّح لها منبّه.
    this.armPending('shotClockHold', uid, Date.now() + shotClockHoldAfterDisconnectMs);
  }

  cancelGoalTimer({ skipRefresh = false } = {}) {
    if (this.goalTimer) clearTimeout(this.goalTimer);
    this.goalTimer = null;
    this.clearPending('goal', { skipRefresh });
  }

  isTimedMode() {
    return this.state?.gameMode === 'freeGoals' && this.state.endsAt > 0;
  }

  /**
   * المنبّه الوحيد يُسلَّح على **أقرب** موعد: نهاية المباراة الموقوتة أو الموعد
   * المعلّق. كان `setAlarm` يُستدعى في موضع واحد (نهاية المباراة الموقوتة)،
   * فيبقى الكائن بلا أي منبّه في الوضع العادي — وهو الافتراضي — وتموت مؤقّتاته
   * عند الإخراج بلا حدث يوقظه أصلًا.
   */
  refreshAlarm() {
    if (typeof this.ctx?.storage?.setAlarm !== 'function') return;
    const times = [];
    if (this.isTimedMode() && this.state?.status === 'running' && this.state.endsAt > 0) {
      times.push(this.state.endsAt);
    }
    const pendingAt = Number(this.state?.pending?.at) || 0;
    if (pendingAt > 0) times.push(pendingAt);
    if (!times.length) {
      if (this._armedAlarmAt !== 0 && typeof this.ctx?.storage?.deleteAlarm === 'function') {
        this._armedAlarmAt = 0;
        this.ctx.storage.deleteAlarm().catch(() => {});
      }
      return;
    }
    const nextTime = Math.min(...times);
    if (nextTime === this._armedAlarmAt) return;
    this._armedAlarmAt = nextTime;
    this.ctx.storage.setAlarm(nextTime).catch((error) =>
      console.error('goalball_set_alarm_failed', error),
    );
  }

  /**
   * يسجّل موعداً معلّقاً **في التخزين** ثم يُسلِّح المنبّه.
   *
   * الترتيب إلزامي: الحفظ **قبل** التسليح. لو استيقظ الكائن ولم يجد الموعد في
   * التخزين لقرأه `0` فنُزِّل بصمت وعلق الدور — وهو ما وثّقه `ninety_nine_match.js`
   * («`setAlarm` وحده لا يكفي بعد إخراج الكائن»).
   *
   * والدالة متزامنة لأن مناداتها من مواضع كثيرة بلا `await`، فالحفظ يُطلق بلا
   * انتظار، وفشله يُسجَّل ولا يُسقط الدور.
   */
  armPending(kind, playerId, at, { persistPending = true } = {}) {
    if (!this.state) return;
    this.state.pending = { kind, playerId: playerId || '', at: Number(at) || 0 };
    if (persistPending) {
      this.persist().catch((error) => console.error('goalball_pending_persist_failed', error));
    }
    this.refreshAlarm();
  }

  /// يُلغي الموعد المعلّق إن كان من النوع المذكور (أو أي نوع إن لم يُذكر).
  clearPending(kind, { skipRefresh = false } = {}) {
    const pending = this.state?.pending;
    if (!pending) return;
    if (kind && pending.kind !== kind) return;
    this.state.pending = null;
    if (!skipRefresh) {
      this.refreshAlarm();
    }
  }

  /**
   * يُنفّذ الموعد المعلّق إن حلّ أجله، أو يُعيد تسليح المنبّه عليه.
   *
   * **وهذا هو المنقذ بعد إخراج الكائن**: هو يقرأ القرار **من الحالة المخزّنة**
   * لا من متغيّرات الذاكرة، فلا يهمّ أن المؤقّت مات مع الكائن.
   */
  async enforcePending() {
    const pending = this.state?.pending;
    if (!pending || !pending.at) return;
    if (this.state.status !== 'running') {
      this.state.pending = null;
      await this.persist();
      return;
    }
    if (Date.now() < pending.at) {
      this.refreshAlarm();
      return;
    }
    const { kind, playerId } = pending;
    this.state.pending = null;
    switch (kind) {
      case 'shotClock': {
        // انتهت مهلة الـ٢٢ ثانية دون رمي: تُرمى الكرة تلقائياً باتجاه صالح
        if (this.state.ballHolderId !== playerId || this.state.direction !== null) return;
        const directions = ['center', 'up', 'down'];
        const randomDir = directions[Math.floor(Math.random() * directions.length)];
        await this.throwFor(playerId, randomDir, null, { fromAlarm: true });
        return;
      }
      case 'shotClockHold': {
        if (this.state.ballHolderId !== playerId) return;
        if (this.isUserConnected(playerId)) return;
        this.scheduleShotClock(playerId, { force: true });
        return;
      }
      case 'botDefense': {
        if (this.state.defenderId !== playerId) return;
        if (this.state.pendingDefenderId) return;
        if (Date.now() > this.state.throwDeadline) return;
        await this.markDefensePending(playerId);
        // ── **إعادة تسليح حسم الرمية بعد ردّ البوت** ──────────────────
        //
        // `state.pending` موضعٌ **واحد** لا طابور. و`scheduleBotDefense`
        // تُسلّح `botDefense` فوق `goal` الذي سلّحه `throwFor` قبلها —
        // فيُلغى موعد حسم الرمية. فإن دخل الكائن في الإسبات (Hibernation)
        // بين ردّ البوت ووصول نداء الحسم، لا يبقى في التخزين ما يوقظه:
        // تبقى الكرة في الهواء والمباراة معلّقة حتى نبضة عميل أو أمر جديد.
        //
        // والإعادة هنا آمنة: `enforcePending` صفّر `pending` قبل التبديل،
        // فالموعد الجديد لا يمحو شيئاً قائماً.
        if (this.state.attackerId) {
          this.armPending('goal', this.state.attackerId, this.state.throwDeadline);
        }
        return;
      }
      case 'botTurn': {
        if (!this.isBot(this.state.ballHolderId)) return;
        this.scheduleBotTurn();
        return;
      }
      case 'goal': {
        if (this.state.direction === null || this.state.attackerId !== playerId) return;
        await this.resolveThrowAtDeadline(playerId, { fromAlarm: true });
        return;
      }
      default:
        return;
    }
  }

  scheduleMatchEnd({ skipRefresh = false } = {}) {
    this.cancelMatchTimer({ skipRefresh: true });
    if (!this.isTimedMode() || this.state?.status !== 'running') return;
    const delay = Math.max(0, this.state.endsAt - Date.now());
    this.matchTimer = setTimeout(() => {
      this.finishTimedMatch().catch((error) =>
        console.error('goalball_timed_finish_failed', error),
      );
    }, delay);
    if (!skipRefresh) {
      this.refreshAlarm();
    }
  }

  cancelMatchTimer({ skipRefresh = false } = {}) {
    if (this.matchTimer) clearTimeout(this.matchTimer);
    this.matchTimer = null;
    if (!skipRefresh) {
      this.refreshAlarm();
    }
  }

  async alarm() {
    await this.ensureState();
    // نهاية المباراة الموقوتة أولاً: لها الأولوية لأنها **تُنهي** المباراة،
    // فلا معنى لاستئناف دور بعدها.
    if (this.isTimedMode() && this.state?.status === 'running') {
      if (Date.now() >= this.state.endsAt) {
        await this.finishTimedMatch();
        return;
      }
      this.scheduleMatchEnd();
    }
    await this.enforcePending();
  }

  async finishTimedMatch() {
    if (!this.isTimedMode() || this.state.status !== 'running') return;
    // الرمية التي بدأت قبل الصفر تُحسم أولاً، ثم تقفل المباراة مباشرة.
    if (this.state.direction !== null && this.state.throwDeadline > Date.now()) {
      this.cancelMatchTimer();
      this.matchTimer = setTimeout(() => {
        this.finishTimedMatch().catch((error) =>
          console.error('goalball_timed_throw_settlement_failed', error),
        );
      }, this.state.throwDeadline - Date.now() + 1);
      return;
    }
    this.cancelGoalTimer({ skipRefresh: true });
    this.cancelBotTimers({ skipRefresh: true });
    this.cancelMatchTimer();
    this.state.status = 'finished';
    this.state.direction = null;
    this.state.attackerId = '';
    this.state.defenderId = '';
    this.state.pendingDefenderId = '';
    this.state.defenseOpensAt = 0;
    this.state.throwDeadline = 0;
    this.state.inputReadyAt = 0;
    this.state.throwReadyAt = 0;
    this.state.endedByTime = true;
    if (this.state.playerOneScore === this.state.playerTwoScore) {
      this.state.winnerId = null;
      this.state.isDraw = true;
    } else {
      this.state.winnerId = this.state.playerOneScore > this.state.playerTwoScore
        ? this.state.playerOne?.id || null
        : this.state.playerTwo?.id || null;
      this.state.isDraw = false;
    }
    await this.persist();
    this.broadcast({
      type: 'finished',
      winnerId: this.state.winnerId,
      isDraw: this.state.isDraw,
      match: this.publicState(),
    });
  }

  cancelBotDefense({ skipRefresh = false } = {}) {
    if (this.botDefenseTimer) clearTimeout(this.botDefenseTimer);
    this.botDefenseTimer = null;
    this.clearPending('botDefense', { skipRefresh });
  }

  cancelBotTurn({ skipRefresh = false } = {}) {
    if (this.botPrepareTimer) clearTimeout(this.botPrepareTimer);
    if (this.botThrowTimer) clearTimeout(this.botThrowTimer);
    this.botPrepareTimer = null;
    this.botThrowTimer = null;
    this.clearPending('botTurn', { skipRefresh });
  }

  cancelBotTimers({ skipRefresh = false } = {}) {
    this.cancelShotClock({ skipRefresh: true });
    this.cancelBotDefense({ skipRefresh: true });
    this.cancelBotTurn({ skipRefresh });
  }

  isUserConnected(userId) {
    return this.ctx
      .getWebSockets()
      .some((socket) => socket.deserializeAttachment()?.uid === userId);
  }

  broadcast(message) {
    for (const socket of this.ctx.getWebSockets()) this.send(socket, message);
  }

  broadcastPresence() {
    const connectedUserIds = [
      ...new Set(
        this.ctx
          .getWebSockets()
          .map((socket) => socket.deserializeAttachment()?.uid)
          .filter(Boolean),
      ),
    ];
    this.broadcast({ type: 'presence', connectedUserIds });
  }

  send(socket, message) {
    try {
      socket.send(JSON.stringify(message));
    } catch (_) {
      // قد يغلق العميل اتصاله بين الوصول والبث؛ لا يؤثر ذلك في حالة المباراة.
    }
  }
}

function sanitizePlayer(value) {
  if (!value || typeof value.id !== 'string' || typeof value.name !== 'string') {
    return null;
  }
  const id = value.id.trim();
  const name = value.name.trim().slice(0, 60);
  return id && name ? { id, name } : null;
}

function botAsPlayer(bot) {
  return { id: bot.id, name: bot.displayName };
}

function sanitizeBotParticipant(raw) {
  if (!raw || typeof raw !== 'object') return null;
  const id = typeof raw.id === 'string' ? raw.id.trim().slice(0, 60) : '';
  const displayName = typeof raw.displayName === 'string' ? raw.displayName.trim().slice(0, 60) : '';
  if (!id || !displayName || !id.startsWith('bot_')) return null;
  const locale = typeof raw.locale === 'string' && raw.locale.trim()
    ? raw.locale.trim().slice(0, 8)
    : 'ar';
  const difficulty = raw.difficulty === 'champion' || raw.difficulty === 'hard'
    ? 'champion'
    : 'standard';
  return { id, displayName, locale, difficulty, isBot: true };
}

