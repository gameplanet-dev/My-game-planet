import { readFirestoreDocument } from './firestore_admin.js';
import {
  ensureManagePermission,
  ensureOwnerPermission,
} from './game_permissions.js';

import {
  chooseNinetyNineMove,
  chooseRandomBot,
  isBotParticipant,
  pickReplacementBot,
  publicBot,
} from './game_bots.js';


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

const minPlayers = 2;
const maxPlayers = 8;
const minStartingPoints = 1;
const maxStartingPoints = 30;
// لا يجوز أن تقطع حركة البوت تسلسل صوت البطاقة وJack وحدود 33 و66 و99.
export const NINETY_NINE_BOT_TURN_DELAY_MS = 2000;

/// مهلة الدور البشري. كانت 22000 حرفياً داخل `scheduleHumanTurnTimeout`،
/// ونُقلت إلى ثابت مُصدَّر ليُختبَر بالأرقام (نسخ الرقم في الاختبار لا يحرس شيئاً).
export const NINETY_NINE_HUMAN_TURN_TIMEOUT_MS = 22000;
const suits = ['hearts', 'diamonds', 'clubs', 'spades'];
// حزمة 99 المعتمدة: 48 بطاقة. لا توجد Queen في أي توزيع أو إعادة خلط.
const ranks = ['A', '2', '3', '4', '5', '6', '7', '8', '9', '10', 'J', 'K'];

/**
 * نتيجة القاعدة الصافية للبطاقة. تصدر لملف الاختبار وللبوت، ولا تعتمد على
 * Durable Object أو WebSocket، حتى يبقى منطق 33 و66 و99 قابلاً للتحقق.
 */
export function evaluateNinetyNineCard(total, card, choice) {
  const previousTotal = Number(total) || 0;
  const rank = card?.rank;
  let nextTotal;
  if (rank === '2') {
    nextTotal = previousTotal % 2 === 0 && previousTotal > 49
      ? previousTotal / 2
      : previousTotal * 2;
  } else if (rank === '9') {
    nextTotal = previousTotal;
  } else if (rank === '10') {
    if (choice !== 10 && choice !== -10) return { valid: false };
    // v12: لا مجموع سالب في 99 (قرار المالك). الـ -10 غير قانونية تحت 10.
    if (previousTotal + choice < 0) return { valid: false };
    nextTotal = previousTotal + choice;
  } else if (rank === 'A') {
    if (choice !== 1 && choice !== 11) return { valid: false };
    nextTotal = previousTotal + choice;
  } else if (rank === 'J' || rank === 'K') {
    nextTotal = previousTotal + 10;
  } else if (typeof rank === 'string' && /^[3-8]$/.test(rank)) {
    nextTotal = previousTotal + Number(rank);
  } else {
    return { valid: false };
  }
  return {
    valid: true,
    previousTotal,
    nextTotal,
    reversesDirection: rank === '4',
    skipsNextPlayer: rank === 'J',
  };
}

/**
 * يحدد عقوبة الحركة أو مكافأة الحد. لا تطبق النقاط هنا؛ هذا الوصف فقط يبين
 * من يخسر وكم نقطة، لكي يستخدمه كل من الخادم والبوت بالمعنى نفسه.
 */
export function ninetyNineOutcome(previousTotal, nextTotal, rank) {
  if ((nextTotal === 33 || nextTotal === 66) && previousTotal < nextTotal) {
    return { type: 'reachedThreshold', threshold: nextTotal, amount: 1, target: 'others', resetRound: false };
  }
  if (nextTotal === 99) {
    return { type: 'reached99', threshold: 99, amount: 2, target: 'others', resetRound: true };
  }
  if (nextTotal > 99) {
    return {
      type: 'exceeded99',
      threshold: 99,
      amount: rank === '2' ? 3 : 2,
      target: 'self',
      resetRound: true,
    };
  }
  if (nextTotal > 66 && previousTotal < 66 && nextTotal < 99) {
    return { type: 'exceeded66', threshold: 66, amount: 1, target: 'self', resetRound: false };
  }
  if (nextTotal > 33 && previousTotal < 33 && nextTotal < 66) {
    return { type: 'exceeded33', threshold: 33, amount: 1, target: 'self', resetRound: false };
  }
  return { type: 'normal', amount: 0, target: 'none', resetRound: false };
}

export function standardNinetyNineDeck() {
  let serial = 0;
  return suits.flatMap((suit) => ranks.map((rank) => ({
    id: `${rank}-${suit}-${serial++}`,
    rank,
    suit,
    name: cardName({ rank, suit }),
  })));
}

/**
 * حالة لعبة 99 تملكها الغرفة نفسها. لا ترسل اليد الخاصة إلا إلى مالكها؛ أما
 * النتيجة والدور والبطاقة المكشوفة فتصل إلى الجميع في البث نفسه.
 */
export class NinetyNineMatchObject {
  constructor(ctx, env) {
    this.ctx = ctx;
    this.env = env;
    this.state = null;
    this.botTimer = null;
    this.humanTurnTimer = null;
  }

  async fetch(request) {
    if (request.headers.get('Upgrade') !== 'websocket') {
      // **إشعار داخلي من `RoomPresenceObject` وحده.** مسارات العميل العامة
      // تُعيد بناء الترويسات في `connectNinetyNine`، والطلب غير المرفوع
      // بـ`Upgrade` لا يصل إلى الكائن من خارج العامل.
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
    if (!roomId) return new Response('Invalid room', { status: 400 });
    const [client, server] = Object.values(new WebSocketPair());
    this.ctx.acceptWebSocket(server);
    server.serializeAttachment({ uid, isOwner, canManageGame, roomId, roomMembers });
    await this.ensureState();
    await this.recordLobbyConnection(uid);
    this.sendSnapshot(server);
    await this.enforceTurnDeadline();
    await this.resumeBotTurn();
    this.broadcastPresence();
    return new Response(null, { status: 101, webSocket: client });
  }

  /// مدخل الhibernation. **رسائل WebSocket لا تمرّ بـ`fetch()`**، فالكائن قد
  /// يُخرَج ويُعاد بـ`state = null` ثم يستيقظ هنا — ولهذا أول سطر حتماً
  /// `ensureState()`، وهو الدرس نفسه الذي هبط في حجر ورقة مقص.
  /// ثم نستأنف موعد الدور من الحالة المخزّنة لا من ذاكرة الكائن.
  async alarm() {
    await this.ensureState();
    await this.enforceTurnDeadline();
  }

  async webSocketMessage(socket, rawMessage) {
    try {
      const message = JSON.parse(String(rawMessage));
      await this.handleMessage(socket, message);
    } catch (error) {
      console.error('ninety_nine_message_failed', error);
      this.send(socket, { type: 'error', code: 'server_error' });
    }
  }

  webSocketClose(socket) {
    const task = this.handleSocketClose(socket).catch((error) =>
      console.error('ninety_nine_socket_close_failed', error?.stack || error),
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
   * يفقد الانقطاع بصمت (لا `disconnectedAt` ⇒ لا إبلاغ للخصم ولا مهلة استئناف)،
   * **وأسوأ منه** أنّ `broadcastPresence()` يمرّ بـ`broadcast` ⇒ `publicStateFor`
   * الذي يقرأ `this.state` بلا حارس ⇒ **يرمي** فيسقط الإغلاق كله.
   * والعقد: تُستدعى من كل مدخل وإغلاق السوكت منه (كما في حجر ورقة مقص).
   */
  async handleSocketClose(socket) {
    const identity = socket.deserializeAttachment() || {};
    const uid = identity?.uid || '';
    try {
      socket.close(1000, 'closed');
    } catch (_) {}
    await this.ensureState();
    if (uid && this.state) {
      this.state.disconnectedAt ||= {};
      this.state.disconnectedAt[uid] = Date.now();
      this.ctx.storage.put('ninetyNineMatch', this.state).catch(() => {});
    }
    this.broadcastPresence();
  }

  async ensureState() {
    if (this.state) return;
    this.state = (await this.ctx.storage.get('ninetyNineMatch')) || {
      status: 'waitingForPlayers',
      roomId: '',
      participants: [],
      teams: [],
      teamMode: 'individual',
      startingPoints: 10,
      turnOrder: [],
      turnIndex: 0,
      direction: 1,
      total: 0,
      round: 0,
      deck: [],
      discard: [],
      hands: {},
      lastPlayedCard: null,
      winnerTeamId: null,
      botParticipants: [],
      extraBots: [],
      bannedBotIds: [],
      bannedBots: [],
      lobbyPlayerOrder: [],
      disconnectedAt: {},
      lastLongDisconnect: false,
      turnDeadlineAt: 0,
      turnDeadlineKind: '',
      turnDeadlinePlayerId: '',
    };
    this.state.participants ||= [];
    this.state.teams ||= [];
    this.state.turnOrder ||= [];
    this.state.deck ||= [];
    this.state.discard ||= [];
    this.state.hands ||= {};
    this.state.botParticipants ||= [];
    this.state.extraBots ||= [];
    this.state.bannedBotIds ||= [];
    this.state.bannedBots ||= [];
    this.state.lobbyPlayerOrder ||= [];
    this.state.disconnectedAt ||= {};
    this.state.lastLongDisconnect ||= false;
    // حقول موعد الدور قد تأتي `undefined` من مباراة محفوظة قبل إضافة الحارس.
    this.state.turnDeadlineAt ||= 0;
    this.state.turnDeadlineKind ||= '';
    this.state.turnDeadlinePlayerId ||= '';
  }

  async recordLobbyConnection(uid) {
    if (!uid || this.isBot(uid)) return;
    const existing = Array.isArray(this.state.lobbyPlayerOrder) ? this.state.lobbyPlayerOrder : [];
    this.state.disconnectedAt ||= {};
    const disconnectedAt = this.state.disconnectedAt[uid] || 0;
    const elapsed = disconnectedAt ? Date.now() - disconnectedAt : 0;
    const wasLongDisconnect = disconnectedAt && elapsed >= 16000;
    if (wasLongDisconnect || !existing.includes(uid)) {
      this.state.lobbyPlayerOrder = [...existing.filter((id) => id !== uid), uid];
      if (wasLongDisconnect) this.state.lastLongDisconnect = true;
    } else {
      this.state.lobbyPlayerOrder = existing;
    }
    if (this.state.disconnectedAt[uid]) delete this.state.disconnectedAt[uid];
    await this.persist();
  }

  orderParticipantsForNextMatch(participants) {
    const order = this.state.lobbyPlayerOrder || [];
    const rank = (id) => {
      const idx = order.indexOf(id);
      return idx < 0 ? Number.MAX_SAFE_INTEGER : idx;
    };
    // أثناء مباراة جارية لا نغير، فقط نرتب المشاركين للمباراة القادمة حسب الردهة
    return [...participants].sort((a, b) => rank(a.id) - rank(b.id));
  }

  async handleMessage(socket, message) {
    await this.ensureState();
    const identity = socket.deserializeAttachment() || {};
    // استخدم ذاكرة مؤقتة لتجنب قراءة members لكل حركة
    const membership = await cachedRoomMembers(this.env, `member:${identity.roomId}:${identity.uid}`, async () => {
      return readFirestoreDocument(
        this.env,
        `rooms/${identity.roomId || ''}/members/${identity.uid || ''}`,
      );
    });
    if (!membership.configured) {
      return this.send(socket, { type: 'error', code: 'service_unavailable' });
    }
    if (!membership.ok) {
      this.send(socket, { type: 'error', code: 'room_membership_required' });
      try {
        socket.close(1008, 'membership_required');
      } catch (_) {}
      return;
    }
    switch (message?.type) {
      case 'start':
        return this.start(socket, identity, message);
      case 'replacePlayer':
        return this.replacePlayer(socket, identity, message);
      case 'stop':
        return this.stop(socket, identity);
      case 'pause':
        return this.pause(socket, identity);
      case 'resume':
        return this.resume(socket, identity);
      case 'playCard':
        return this.playCard(socket, identity, message);
      case 'addBot':
        return this.addBot(socket, identity, message);
      case 'kickBot':
        return this.kickBot(socket, identity, message.botId);
      case 'banBot':
        return this.banBot(socket, identity, message.botId);
      case 'unbanBot':
        return this.unbanBot(socket, identity, message.botId);
      case 'removePlayer':
        // عضوية العضو انتهت في Firestore (طرد أو حظر) وسوكت اللعبة ما زال
        // مفتوحاً — يُخرَج من المباراة ويُغلق اتصاله.
        return this.removePlayer(socket, identity, message);
      case 'requestSnapshot':
        return this.sendSnapshot(socket);
      default:
        return this.send(socket, { type: 'error', code: 'unknown_command' });
    }
  }

  async start(socket, identity, message) {
    // الصلاحية المخزَّنة قد تشيخ بعد فتح الاتصال — تُقرأ من Firestore عند
    // الشك وحده، لا عند كل أمر (`game_permissions.js`).
    if (!(await ensureManagePermission(this.env, socket, identity))) {
      return this.forbidden(socket);
    }
    if (this.state.status === 'running') {
      return this.send(socket, { type: 'error', code: 'game_already_running' });
    }
    const startingPoints = Number(message.startingPoints);
    if (!Number.isInteger(startingPoints) || startingPoints < minStartingPoints || startingPoints > maxStartingPoints) {
      return this.send(socket, { type: 'error', code: 'invalid_starting_points' });
    }
    let humans = sanitizePlayers(message.players).filter((player) => !player.id.startsWith('bot_'));
    if (!humans.some((player) => player.id === identity.uid) &&
        !(await ensureManagePermission(this.env, socket, identity))) {
      return this.forbidden(socket);
    }
    // ترتيب الردهة يحدد المباراة القادمة فقط بعد غياب 16 ثانية، أثناء مباراة جارية لا نغير
    humans = this.orderParticipantsForNextMatch(humans);
    const bots = this.state.botParticipants || [];
    const participants = uniquePlayers([...humans, ...bots.map(botAsPlayer)]);
    if (participants.length < minPlayers || participants.length > maxPlayers) {
      return this.send(socket, { type: 'error', code: 'player_count_required' });
    }
    const starterId = participants.some((p) => p.id === identity.uid) ? identity.uid : (participants[0]?.id || identity.uid);
    const teamMode = message.teamMode === 'teams' ? 'teams' : 'individual';
    const teammateId = typeof message.teammateId === 'string' ? message.teammateId : '';
    const teams = createTeams({ participants, teamMode, ownerId: starterId, teammateId, startingPoints });
    if (!teams) return this.send(socket, { type: 'error', code: 'invalid_team_setup' });
    let turnOrder = createTurnOrder(teams, teamMode, starterId);
    if (!turnOrder.length) return this.send(socket, { type: 'error', code: 'player_count_required' });
    // إذا كان هناك غياب طويل 16 ثانية، الترتيب الجديد يجعل المتبقي هو البادئ بدل العشوائي
    let turnIndex;
    if (this.state.lastLongDisconnect && turnOrder.length >= 2) {
      // المتبقي (الأول في ترتيب الردهة) يبدأ
      turnIndex = 0;
      this.state.lastLongDisconnect = false;
    } else {
      turnIndex = randomIndex(turnOrder.length);
      this.state.lastLongDisconnect = false;
    }
    this.cancelBotTimer();
    this.state = {
      status: 'running',
      roomId: validRoomId(message.roomId) ? message.roomId : this.state.roomId,
      participants,
      teams,
      teamMode,
      startingPoints,
      turnOrder,
      turnIndex,
      direction: 1,
      total: 0,
      round: 1,
      deck: [],
      discard: [],
      hands: {},
      lastPlayedCard: null,
      winnerTeamId: null,
      botParticipants: bots,
      extraBots: [],
      bannedBotIds: this.state.bannedBotIds || [],
      bannedBots: this.state.bannedBots || [],
      lobbyPlayerOrder: this.state.lobbyPlayerOrder || [],
      disconnectedAt: this.state.disconnectedAt || {},
      lastLongDisconnect: false,
    };
    this.beginRound(this.currentPlayerId());
    await this.persist();
    this.broadcast('started');
    this.broadcast('turnChanged', { playerId: this.currentPlayerId() });
    await this.scheduleBotTurn();
    this.scheduleHumanTurnTimeout();
  }

  async replacePlayer(socket, identity, message) {
    // **المالك وحده:** تشكيل من يلعب ليس تشغيل مباراة.
    if (!(await ensureOwnerPermission(this.env, socket, identity))) {
      return this.forbidden(socket);
    }
    if (this.state.status !== 'running') {
      return this.send(socket, { type: 'error', code: 'match_not_running' });
    }
    if (this.botTimer) {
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
    const outgoing = this.findPlayer(outgoingPlayerId);
    if (!outgoing || outgoing.isBot) {
      return this.send(socket, { type: 'error', code: 'player_not_in_match' });
    }
    if (this.findPlayer(incomingPlayerId)) {
      return this.send(socket, { type: 'error', code: 'replacement_already_in_match' });
    }
    // ── **القراءة الحيّة وحدها تحكم** ───────────────────────────────────
    //
    // كان الشرط `!roomMember` أيضاً، و`roomMember` من `identity.roomMembers`
    // — لقطة الأعضاء لحظة فتح سوكت **المالك**. ومن انضمّ بعد المالك (أي
    // الجميع تقريباً) لا وجود له فيها، فيُرفض استبداله دائماً. أي أن الميزة
    // كانت معطّلة في كل مباراة حقيقية، وتعمل فقط في اختبار يضع القائمة كاملة.
    //
    // والوثيقة الحيّة تقول كل ما نحتاجه: موجود؟ بوت؟ متفرّج؟ واللقطة القديمة
    // تُستعمل للإسراع فقط إن كانت تعرف أنه بوت.
    const roomMember = (identity.roomMembers || []).find((member) =>
      member?.uid === incomingPlayerId,
    );
    const incomingMembership = await this.readRoomMember(
      identity.roomId || this.state.roomId || '',
      incomingPlayerId,
    );
    if (!incomingMembership.configured) {
      return this.send(socket, { type: 'error', code: 'service_unavailable' });
    }
    if (!incomingMembership.ok) {
      return this.send(socket, { type: 'error', code: 'replacement_not_eligible' });
    }
    const fields = incomingMembership.data?.fields || {};
    if (roomMember?.isBot === true || fields.isBot?.booleanValue === true) {
      return this.send(socket, { type: 'error', code: 'replacement_not_eligible' });
    }
    const role = fields.role?.stringValue;
    const isListener = fields.isGameListener?.booleanValue === true || role === 'listener';
    if (isListener) {
      return this.send(socket, { type: 'error', code: 'replacement_not_eligible' });
    }
    const incomingConnected = this.ctx.getWebSockets().some((candidate) =>
      candidate.readyState === WebSocket.OPEN &&
      candidate.deserializeAttachment()?.uid === incomingPlayerId,
    );
    if (!incomingConnected) {
      return this.send(socket, { type: 'error', code: 'replacement_not_connected' });
    }

    const trustedIncomingName = fields.displayName?.stringValue ||
      fields.name?.stringValue || incomingPlayerId;
    const replacement = {
      ...outgoing,
      id: incomingPlayerId,
      name: trustedIncomingName.trim().slice(0, 60),
      isBot: false,
    };
    this.state.participants = this.state.participants.map((participant) =>
      participant.id === outgoingPlayerId ? replacement : participant,
    );
    const participantIds = this.state.participants.map((participant) => participant.id);
    if (new Set(participantIds).size !== participantIds.length) {
      return this.send(socket, { type: 'error', code: 'invalid_match_state' });
    }
    this.state.teams = this.state.teams.map((team) => ({
      ...team,
      memberIds: [...new Set(team.memberIds.map((id) =>
        id === outgoingPlayerId ? incomingPlayerId : id,
      ))],
    }));
    const namesById = new Map(this.state.participants.map((participant) => [participant.id, participant.name]));
    this.state.teams = this.state.teams.map((team) => ({
      ...team,
      name: team.memberIds.map((id) => namesById.get(id) || id).join(' / '),
    }));
    this.state.turnOrder = this.state.turnOrder.map((id) =>
      id === outgoingPlayerId ? incomingPlayerId : id,
    );
    if (new Set(this.state.turnOrder).size !== this.state.turnOrder.length ||
        this.state.turnOrder.some((id) => !this.findPlayer(id))) {
      return this.send(socket, { type: 'error', code: 'invalid_match_state' });
    }
    if (Object.prototype.hasOwnProperty.call(this.state.hands, outgoingPlayerId)) {
      this.state.hands[incomingPlayerId] = this.state.hands[outgoingPlayerId];
      delete this.state.hands[outgoingPlayerId];
    }
    // **`cancelBotTimer` تُلغي مؤقّت الدور البشري أيضاً** — هذا اسم الدالة
    // لا فعلها، فهي تُلغي `humanTurnTimer` معه. وكان بعدها `scheduleBotTurn()`
    // وحدها: فإن كان الدور لدورٍ بشري لا يجد مؤقّتاً، فيبقى اللاعب بلا مهلة
    // حتى يتحرك أحد آخر — أي تعليق المباراة بعد كل استبدال. والإعادة الكاملة
    // هنا هي نفس تسلسل `playCard`/`resume`.
    this.cancelBotTimer();
    await this.persist();
    this.broadcast('playerReplaced', {
      outgoingPlayerId,
      // **الاسم لا المعرّف:** الواجهة كانت تضع `outgoingPlayerId` في جملة
      // «تم استبدال اللاعب {outgoing}»، فيُقرأ معرّف Firebase خاماً.
      outgoingPlayerName: (outgoing.name || '').trim(),
      incomingPlayerId,
      incomingPlayerName: replacement.name,
    });
    await this.scheduleBotTurn();
    this.scheduleHumanTurnTimeout();
  }

  /// يُخرج لاعباً من المباراة بعد انتهاء عضويته في الغرفة.
  ///
  /// **ولماذا الأمر مطلوب:** طرد العضو يحذف وثيقته من `rooms/{id}/members`،
  /// وسوكت اللعبة يبقى مفتوحاً. و`handleMessage` هنا يفحص العضوية فعلاً،
  /// فالمرسل المطرود يُرفض — لكن **خانته تبقى في `participants`**، فيُعاد
  /// الدور إليه ولا يلعب، وتتوقف المباراة عند دوره بلا سبب ظاهر للباقين.
  ///
  /// والإيقاف هنا قرار صريح لا ترك المباراة ناقصة: «99» تُلعب بعدد محدّد،
  /// ونقصان لاعب يجعل الجولة غير قابلة للإكمال.
  async removePlayer(socket, identity, message) {
    const targetId = typeof message.playerId === 'string'
      ? message.playerId.trim()
      : '';
    if (!targetId) {
      return this.send(socket, { type: 'error', code: 'invalid_player' });
    }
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
  /// أمر المالك على سوكت حيّ، وإشعار داخلي من `RoomPresenceObject` حين ينقضي
  /// مهلة الانقطاع بلا أي سوكت. وكتابة الإزالة داخل `removePlayer` وحدها
  /// كانت تُبقي المطرود تلقائياً في `participants` وتُحتسب له الأدوار.
  async applyPlayerRemoval(targetId, { voluntaryLeave = false } = {}) {
    const participant = (this.state.participants || [])
      .find((entry) => entry?.id === targetId);
    const wasPlaying = Boolean(participant) && participant.isBot !== true;
    const isMatchLive = this.state.status === 'running' || this.state.status === 'paused';
    const inTurnOrder = (this.state.turnOrder || []).includes(targetId);
    const remainingHumanTurnPlayers = (this.state.participants || []).filter(
      (entry) =>
        entry?.id &&
        entry.id !== targetId &&
        entry.isBot !== true &&
        !this.isBot(entry.id) &&
        (this.state.turnOrder || []).includes(entry.id),
    );

    if (
      voluntaryLeave &&
      wasPlaying &&
      isMatchLive &&
      inTurnOrder &&
      remainingHumanTurnPlayers.length >= 1
    ) {
      const existingIds = [
        ...(this.state.participants || []).map((p) => p.id),
        ...(this.state.botParticipants || []).map((b) => b.id),
        ...(this.state.extraBots || []).map((b) => b.id),
      ];
      const bot = pickReplacementBot({
        languageCode: 'ar',
        bannedIds: this.state.bannedBotIds || [],
        existingIds,
        preferredDifficulty: 'normal',
      });
      if (bot) {
        const botPlayer = botAsPlayer(bot);
        const outgoingName = (participant.name || '').trim();
        this.state.extraBots = [...(this.state.extraBots || []), bot];
        this.state.participants = (this.state.participants || []).map((entry) =>
          entry?.id === targetId ? botPlayer : entry,
        );
        this.state.teams = (this.state.teams || []).map((team) => ({
          ...team,
          memberIds: (team.memberIds || []).map((id) =>
            id === targetId ? bot.id : id,
          ),
        }));
        const namesById = new Map(
          this.state.participants.map((entry) => [entry.id, entry.name]),
        );
        this.state.teams = this.state.teams.map((team) => ({
          ...team,
          name: team.memberIds.map((id) => namesById.get(id) || id).join(' / '),
        }));
        this.state.turnOrder = (this.state.turnOrder || []).map((id) =>
          id === targetId ? bot.id : id,
        );
        if (this.state.hands && Object.prototype.hasOwnProperty.call(this.state.hands, targetId)) {
          this.state.hands[bot.id] = this.state.hands[targetId];
          delete this.state.hands[targetId];
        }
        if (this.state.turnDeadlinePlayerId === targetId) {
          this.state.turnDeadlinePlayerId = bot.id;
        }
        this.cancelBotTimer();
        await this.persist();
        this.broadcast('playerReplaced', {
          outgoingPlayerId: targetId,
          outgoingPlayerName: outgoingName,
          incomingPlayerId: bot.id,
          incomingPlayerName: bot.displayName,
          isAutoBot: true,
        });
        await this.scheduleBotTurn();
        this.scheduleHumanTurnTimeout();
        this.closeMemberSockets(targetId);
        return;
      }
    }

    this.state.participants = (this.state.participants || [])
      .filter((entry) => entry?.id !== targetId);
    this.state.teams = (this.state.teams || []).map((team) => ({
      ...team,
      memberIds: (team.memberIds || []).filter((id) => id !== targetId),
    }));
    const namesById = new Map(
      this.state.participants.map((entry) => [entry.id, entry.name]),
    );
    this.state.teams = this.state.teams.map((team) => ({
      ...team,
      name: team.memberIds.map((id) => namesById.get(id) || id).join(' / '),
    }));
    this.state.turnOrder = (this.state.turnOrder || [])
      .filter((id) => id !== targetId);
    if (this.state.hands && Object.prototype.hasOwnProperty.call(this.state.hands, targetId)) {
      delete this.state.hands[targetId];
    }
    if (wasPlaying && this.state.status === 'running') {
      this.cancelBotTimer();
      this.state.status = 'stopped';
    }
    await this.persist();
    this.broadcast('playerRemoved', { playerId: targetId });
    if (wasPlaying && this.state.status === 'stopped') {
      this.broadcast('stopped');
    }
    this.closeMemberSockets(targetId);
  }

  /// يُغلق كل سوكت يخصّ هذا المستخدم (`4001` = أُخرج من الغرفة، لا يعيد المحاولة).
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

  async stop(socket, identity) {
    // الصلاحية المخزَّنة قد تشيخ بعد فتح الاتصال — تُقرأ من Firestore عند
    // الشك وحده، لا عند كل أمر (`game_permissions.js`).
    if (!(await ensureManagePermission(this.env, socket, identity))) {
      return this.forbidden(socket);
    }
    this.cancelBotTimer();
    this.state.status = 'stopped';
    await this.persist();
    this.broadcast('stopped');
  }

  async pause(socket, identity) {
    // الصلاحية المخزَّنة قد تشيخ بعد فتح الاتصال — تُقرأ من Firestore عند
    // الشك وحده، لا عند كل أمر (`game_permissions.js`).
    if (!(await ensureManagePermission(this.env, socket, identity))) {
      return this.forbidden(socket);
    }
    if (this.state.status !== 'running') return;
    this.cancelBotTimer();
    this.state.status = 'paused';
    await this.persist();
    this.broadcast('paused');
  }

  async resume(socket, identity) {
    // الصلاحية المخزَّنة قد تشيخ بعد فتح الاتصال — تُقرأ من Firestore عند
    // الشك وحده، لا عند كل أمر (`game_permissions.js`).
    if (!(await ensureManagePermission(this.env, socket, identity))) {
      return this.forbidden(socket);
    }
    if (this.state.status !== 'paused') return;
    this.state.status = 'running';
    await this.persist();
    this.broadcast('resumed');
    await this.scheduleBotTurn();
    this.scheduleHumanTurnTimeout();
  }

  async playCard(socket, identity, message) {
    if (this.state.status !== 'running' || identity.uid !== this.currentPlayerId()) {
      return this.forbidden(socket);
    }
    const cardId = typeof message.cardId === 'string' ? message.cardId : '';
    const hand = this.state.hands[identity.uid] || [];
    const cardIndex = hand.findIndex((card) => card.id === cardId);
    if (cardIndex < 0) return this.send(socket, { type: 'error', code: 'card_not_available' });
    const card = hand[cardIndex];
    const choice = Number(message.choice);
    const evaluation = evaluateNinetyNineCard(
      this.state.total,
      card,
      Number.isFinite(choice) ? choice : undefined,
    );
    if (!evaluation.valid) return this.send(socket, { type: 'error', code: 'card_choice_required' });
    await this.applyMove({
      playerId: identity.uid,
      card,
      evaluation,
    });
  }

  async applyMove({ playerId, card, evaluation }) {
    if (this.state.status !== 'running' || playerId !== this.currentPlayerId()) return;
    const participant = this.findPlayer(playerId);
    const team = this.teamForPlayer(playerId);
    if (!participant || !team || team.eliminated) return;
    const hand = this.state.hands[playerId] || [];
    const index = hand.findIndex((entry) => entry.id === card.id);
    if (index < 0) return;

    hand.splice(index, 1);
    this.state.hands[playerId] = hand;
    this.state.discard.push(card);
    this.state.lastPlayedCard = card;
    this.state.total = evaluation.nextTotal;
    const outcome = ninetyNineOutcome(evaluation.previousTotal, evaluation.nextTotal, card.rank);
    const eliminatedTeamIds = [];
    const eventData = {
      playerId,
      playerName: participant.name,
      cardName: card.name,
      card: publicCard(card),
      previousTotal: evaluation.previousTotal,
      total: evaluation.nextTotal,
      outcome: outcome.type,
      isJack: evaluation.skipsNextPlayer,
    };

    if (outcome.target === 'self') {
      eliminatedTeamIds.push(...this.applyPoints([team.id], outcome.amount));
    } else if (outcome.target === 'others') {
      const targetIds = this.activeTeams().filter((entry) => entry.id !== team.id).map((entry) => entry.id);
      eliminatedTeamIds.push(...this.applyPoints(targetIds, outcome.amount));
    }

    if (evaluation.reversesDirection) {
      this.state.direction *= -1;
    }

    const nowFinished = this.finishIfOnlyOneTeam();
    let deckShuffled = false;
    let nextPlayerId = this.currentPlayerId();
    if (!nowFinished && outcome.resetRound) {
      nextPlayerId = this.nextActivePlayerId(this.state.turnIndex, 1);
      this.beginRound(nextPlayerId);
    } else if (!nowFinished) {
      const draw = this.drawCard();
      if (draw.card) this.state.hands[playerId] = [...(this.state.hands[playerId] || []), draw.card];
      deckShuffled = draw.shuffled;
      // في الفرق، الجاك يتخطى المنافس التالي فقط ثم يمرر الدور مباشرة إلى
      // زميل لاعب الجاك؛ لذلك يمثل دوماً تقدم خطوتين في ترتيب الأدوار.
      const steps = evaluation.skipsNextPlayer ? 2 : 1;
      this.state.turnIndex = this.nextActiveIndex(this.state.turnIndex, steps);
      nextPlayerId = this.currentPlayerId();
    }

    await this.persist();
    this.broadcast('cardPlayed', eventData);
    if (deckShuffled) this.broadcast('deckShuffled');
    if (outcome.type === 'reachedThreshold') {
      this.broadcast('reachedThreshold', { threshold: outcome.threshold, by: playerId, amount: outcome.amount });
    } else if (outcome.type === 'reached99') {
      this.broadcast('reached99', { by: playerId });
    } else if (outcome.type === 'exceeded33' || outcome.type === 'exceeded66' || outcome.type === 'exceeded99') {
      this.broadcast('penalty', { by: playerId, outcome: outcome.type, amount: outcome.amount });
    }
    for (const eliminatedTeamId of eliminatedTeamIds) {
      this.broadcast('eliminated', { teamId: eliminatedTeamId, eliminatedPlayerIds: this.teamById(eliminatedTeamId)?.memberIds || [] });
    }
    if (nowFinished) {
      this.broadcast('finished', { winnerTeamId: this.state.winnerTeamId });
      return;
    }
    if (outcome.resetRound) this.broadcast('roundReset', { nextPlayerId, round: this.state.round });
    this.broadcast('turnChanged', { playerId: this.currentPlayerId() });
    await this.scheduleBotTurn();
    this.scheduleHumanTurnTimeout();
  }

  async addBot(socket, identity, message) {
    // **المالك وحده:** تشكيل من يلعب ليس تشغيل مباراة.
    if (!(await ensureOwnerPermission(this.env, socket, identity))) {
      return this.forbidden(socket);
    }
    if (this.state.status === 'running') {
      return this.send(socket, { type: 'error', code: 'cannot_add_bot_during_match' });
    }
    const activeHumanCount = Number(message.activeHumanCount);
    if (!Number.isInteger(activeHumanCount) || activeHumanCount < 1 || activeHumanCount > maxPlayers) {
      return this.send(socket, { type: 'error', code: 'invalid_player_count' });
    }
    if (activeHumanCount + (this.state.botParticipants || []).length >= maxPlayers) {
      return this.send(socket, { type: 'error', code: 'maximum_players_reached' });
    }
    const requestedDifficulty = message.difficulty === 'hard' ? 'hard' : 'normal';
    const excludedIds = [
      ...(this.state.bannedBotIds || []),
      ...(this.state.botParticipants || []).map((bot) => bot.id),
    ];
    const bot = chooseRandomBot(message.languageCode, excludedIds, requestedDifficulty);
    if (!bot) return this.send(socket, { type: 'error', code: 'no_available_bot' });
    this.state.roomId = validRoomId(message.roomId) ? message.roomId : this.state.roomId;
    this.state.botParticipants = [...(this.state.botParticipants || []), bot];
    await this.persist();
    this.broadcast('botAdded', { bot: publicBot(bot) });
  }

  async kickBot(socket, identity, botId) {
    // **المالك وحده:** تشكيل من يلعب ليس تشغيل مباراة.
    if (!(await ensureOwnerPermission(this.env, socket, identity))) {
      return this.forbidden(socket);
    }
    return this.removeBot(botId, 'botKicked');
  }

  async banBot(socket, identity, botId) {
    // **المالك وحده:** تشكيل من يلعب ليس تشغيل مباراة.
    if (!(await ensureOwnerPermission(this.env, socket, identity))) {
      return this.forbidden(socket);
    }
    return this.removeBot(botId, 'botRoomBanned', true);
  }

  async unbanBot(socket, identity, botId) {
    // **المالك وحده:** تشكيل من يلعب ليس تشغيل مباراة.
    if (!(await ensureOwnerPermission(this.env, socket, identity))) {
      return this.forbidden(socket);
    }
    if (typeof botId !== 'string' || !botId) return this.send(socket, { type: 'error', code: 'invalid_bot' });
    const bot = (this.state.bannedBots || []).find((entry) => entry?.id === botId);
    if (!bot) return this.send(socket, { type: 'error', code: 'bot_not_banned' });
    this.state.bannedBotIds = (this.state.bannedBotIds || []).filter((id) => id !== botId);
    this.state.bannedBots = (this.state.bannedBots || []).filter((entry) => entry?.id !== botId);
    await this.persist();
    this.broadcast('botRoomUnbanned', { bot: publicBot(bot) });
  }

  async removeBot(botId, eventType, ban = false) {
    if (this.state.status === 'running') return;
    const bot = (this.state.botParticipants || []).find((entry) => entry?.id === botId);
    if (!bot) return;
    if (ban && !(this.state.bannedBotIds || []).includes(bot.id)) {
      this.state.bannedBotIds = [...(this.state.bannedBotIds || []), bot.id];
      this.state.bannedBots = [...(this.state.bannedBots || []), publicBot(bot)];
    }
    this.state.botParticipants = (this.state.botParticipants || []).filter((entry) => entry?.id !== bot.id);
    await this.persist();
    this.broadcast(eventType, { bot: publicBot(bot) });
  }

  beginRound(firstPlayerId) {
    this.state.total = 0;
    this.state.round = (this.state.round || 0) + 1;
    this.state.deck = shuffledDeck();
    this.state.discard = [];
    this.state.lastPlayedCard = null;
    this.state.hands = {};
    for (const player of this.activePlayers()) {
      this.state.hands[player.id] = [this.drawCard().card, this.drawCard().card, this.drawCard().card].filter(Boolean);
    }
    const index = this.state.turnOrder.indexOf(firstPlayerId);
    this.state.turnIndex = index >= 0 ? index : this.nextActiveIndex(-1, 1);
  }

  drawCard() {
    let shuffled = false;
    if (!this.state.deck.length) {
      const top = this.state.discard.pop() || null;
      this.state.deck = shuffle([...this.state.discard]);
      this.state.discard = top ? [top] : [];
      shuffled = true;
    }
    return { card: this.state.deck.pop() || null, shuffled };
  }

  applyPoints(teamIds, amount) {
    const eliminated = [];
    for (const teamId of teamIds) {
      const team = this.teamById(teamId);
      if (!team || team.eliminated) continue;
      team.points = Math.max(0, team.points - amount);
      if (team.points === 0) {
        team.eliminated = true;
        eliminated.push(team.id);
      }
    }
    return eliminated;
  }

  finishIfOnlyOneTeam() {
    const active = this.activeTeams();
    if (active.length > 1) return false;
    this.cancelBotTimer();
    this.state.status = 'finished';
    this.state.winnerTeamId = active[0]?.id || null;
    return true;
  }

  currentPlayerId() {
    return this.state.turnOrder[this.state.turnIndex] || '';
  }

  nextActiveIndex(currentIndex, count = 1) {
    const order = this.state.turnOrder;
    if (!order.length) return 0;
    let index = currentIndex < 0 ? (this.state.direction > 0 ? -1 : 0) : currentIndex;
    let found = 0;
    for (let tries = 0; tries < order.length * Math.max(2, count + 1); tries += 1) {
      index = (index + this.state.direction + order.length) % order.length;
      if (!this.isPlayerActive(order[index])) continue;
      found += 1;
      if (found >= count) return index;
    }
    return currentIndex >= 0 ? currentIndex : 0;
  }

  nextActivePlayerId(currentIndex, count = 1) {
    return this.state.turnOrder[this.nextActiveIndex(currentIndex, count)] || '';
  }

  async scheduleBotTurn() {
    this.cancelBotTimer();
    if (this.state.status !== 'running') return;
    const bot = this.allBots().find((entry) => entry.id === this.currentPlayerId());
    if (!bot) return;
    // الموعد يُحفظ في الحالة **قبل** المؤقّت، لأن `setTimeout` يعيش في ذاكرة
    // الكائن وحده؛ الhibernation يُخرجه فيضيع المؤقّت بلا أثر. الحقل المخزّن هو
    // مصدر الحقيقة، و`alarm()` يستأنف منه (انظر `scheduleTurnAlarm`).
    this.state.turnDeadlineAt = Date.now() + NINETY_NINE_BOT_TURN_DELAY_MS;
    this.state.turnDeadlineKind = 'bot';
    this.state.turnDeadlinePlayerId = bot.id;
    this.botTimer = setTimeout(() => {
      this.playBotMove(bot).catch((error) => console.error('ninety_nine_bot_move_failed', error));
    }, NINETY_NINE_BOT_TURN_DELAY_MS);
    // بلا هذا السطر يبقى `turnDeadlineAt` رقماً ميتاً في التخزين لا يقرأه أحد:
    // الكائن يُخرَج فتموت `botTimer` ولا شيء يُنبّه `alarm()`. الاختبار كشف
    // السهو (`ok: bot turn stores deadline and arms the alarm`).
    this.scheduleTurnAlarm();
    // والحفظ إلزامي: `setAlarm` وحده لا يكفي بعد إخراج الكائن، لأن الاستيقاظ
    // يقرأ `turnDeadlineAt` من التخزين — وحقل لم يُحفظ يُقرأ 0 فيُنزَّل الموعد
    // بصمت ويعلق الدور. الاختبار كشف هذا أيضاً (`survives object eviction`).
    await this.persist();
  }

  async resumeBotTurn() {
    if (this.state?.status === 'running') {
      await this.scheduleBotTurn();
      this.scheduleHumanTurnTimeout();
    }
  }

  scheduleHumanTurnTimeout() {
    if (this.humanTurnTimer) clearTimeout(this.humanTurnTimer);
    this.humanTurnTimer = null;
    if (this.state?.status !== 'running') return;
    const currentId = this.currentPlayerId();
    if (!currentId) return;
    const isBot = this.isBot(currentId);
    if (isBot) return;

    // نفس السبب: مهلة الدور البشري **يجب** أن تنجو من إخراج الكائن، وإلا جمدت
    // المباراة إلى الأبد عند غياب اللاعب (لا أحد يلعب دوره ولا أحد يُنبَّه).
    this.state.turnDeadlineAt = Date.now() + NINETY_NINE_HUMAN_TURN_TIMEOUT_MS;
    this.state.turnDeadlineKind = 'human';
    this.state.turnDeadlinePlayerId = currentId;
    this.humanTurnTimer = setTimeout(() => {
      this.playAutoMoveForHuman(currentId).catch((error) =>
        console.error('ninety_nine_human_timeout_failed', error),
      );
    }, NINETY_NINE_HUMAN_TURN_TIMEOUT_MS);
    this.scheduleTurnAlarm();
    // الدالة تبقى متزامنة (تُنادى من أماكن كثيرة بلا `await`)، فنُطلق الحفظ
    // بلا انتظار — الفشل يُسجَّل ولا يُسقِط الدور. الحفظ ضروري للسبب نفسه:
    // الاستيقاظ بعد إخراج الكائن يقرأ الموعد من التخزين لا من الذاكرة.
    this.persist().catch((error) => console.error('ninety_nine_persist_failed', error));
  }

  /// يُسلِّح `alarm()` على أقرب موعد دور — وهو المنقذ الوحيد بعد إخراج الكائن.
  /// بلا هذا السطر يفقد الكائن مؤقّتاته إلى الأبد ويبقى `turnDeadlineAt` رقماً
  /// ميتاً في التخزين لا يقرأه أحد.
  scheduleTurnAlarm() {
    const deadline = this.state?.turnDeadlineAt;
    if (!deadline) return;
    if (this.ctx?.storage?.setAlarm) {
      this.ctx.storage.setAlarm(deadline).catch((error) =>
        console.error('ninety_nine_set_alarm_failed', error),
      );
    }
  }

  /// حارس الوقت: يُستدعى من `alarm()` (بعد hibernation) ومن `fetch()` (عند
  /// إعادة الاتصال) لأن `alarm` وحده لا يكفي — قد يصل لاعب قبل الموعد فلا بدّ
  /// من تقييم الوضع الراهن. القرار **من الحالة المخزّنة** لا من متغيّرات الذاكرة.
  async enforceTurnDeadline() {
    if (this.state?.status !== 'running') return;
    const deadline = this.state.turnDeadlineAt || 0;
    const kind = this.state.turnDeadlineKind || '';
    const playerId = this.state.turnDeadlinePlayerId || '';
    if (!deadline || !kind || !playerId) return;
    // الدور تغيّر منذ التسليح؟ الموعد قديم لا يخصّ أحداً → أنزله.
    if (this.currentPlayerId() !== playerId) {
      this.clearTurnDeadline();
      await this.persist();
      return;
    }
    if (Date.now() < deadline) {
      // ما زال في وقته — أعِد التسليح (قد يكون الكائن أُخرج ومات alarmه).
      this.scheduleTurnAlarm();
      return;
    }
    this.clearTurnDeadline();
    if (kind === 'bot') {
      const bot = this.allBots().find((entry) => entry.id === playerId);
      if (bot) {
        await this.playBotMove(bot).catch((error) =>
          console.error('ninety_nine_bot_move_failed', error),
        );
      }
    } else {
      await this.playAutoMoveForHuman(playerId).catch((error) =>
        console.error('ninety_nine_human_timeout_failed', error),
      );
    }
  }

  /// يُصفّر موعد الدور ويُلغي تسليح الـalarm. يُنادى في كل انتقال دور وفي
  /// الإيقاف/الانتهاء، وإلا بقي alarm قديم يُنبّه على دور انتهى.
  clearTurnDeadline() {
    this.state.turnDeadlineAt = 0;
    this.state.turnDeadlineKind = '';
    this.state.turnDeadlinePlayerId = '';
    if (this.ctx?.storage?.deleteAlarm) {
      this.ctx.storage.deleteAlarm().catch(() => {});
    }
  }

  async playAutoMoveForHuman(playerId) {
    if (this.state?.status !== 'running' || this.currentPlayerId() !== playerId) return;
    const hand = this.state.hands[playerId] || [];
    if (!hand.length) return;
    const fakeBot = { id: playerId, difficulty: 'normal' };
    let move = chooseNinetyNineMove(fakeBot, {
      total: this.state.total,
      hand,
    });
    let card = null;
    let evaluation = null;
    if (move) {
      card = hand.find((c) => c.id === move.cardId);
      if (card) {
        evaluation = evaluateNinetyNineCard(this.state.total, card, move.choice);
      }
    }
    if (!evaluation || !evaluation.valid) {
      for (const candidate of hand) {
        const choice = candidate.rank === '10' ? -10 : candidate.rank === 'A' ? 1 : undefined;
        const evalCandidate = evaluateNinetyNineCard(this.state.total, candidate, choice);
        if (evalCandidate.valid) {
          card = candidate;
          evaluation = evalCandidate;
          break;
        }
      }
    }
    if (!evaluation || !evaluation.valid) {
      card = hand[0];
      const choice = card.rank === '10' ? 10 : card.rank === 'A' ? 1 : undefined;
      evaluation = evaluateNinetyNineCard(this.state.total, card, choice);
    }
    if (card && evaluation) {
      await this.applyMove({ playerId, card, evaluation });
    }
  }

  async playBotMove(bot) {
    if (this.state.status !== 'running' || this.currentPlayerId() !== bot.id) return;
    const move = chooseNinetyNineMove(bot, {
      total: this.state.total,
      hand: this.state.hands[bot.id] || [],
    });
    if (!move) return;
    const card = (this.state.hands[bot.id] || []).find((entry) => entry.id === move.cardId);
    if (!card) return;
    const evaluation = evaluateNinetyNineCard(this.state.total, card, move.choice);
    if (!evaluation.valid) return;
    await this.applyMove({ playerId: bot.id, card, evaluation });
  }

  activeTeams() {
    return (this.state.teams || []).filter((team) => !team.eliminated);
  }

  activePlayers() {
    return (this.state.participants || []).filter((player) => this.isPlayerActive(player.id));
  }

  isPlayerActive(playerId) {
    const team = this.teamForPlayer(playerId);
    return Boolean(team && !team.eliminated);
  }

  findPlayer(playerId) {
    return (this.state.participants || []).find((player) => player.id === playerId) || null;
  }

  teamForPlayer(playerId) {
    return (this.state.teams || []).find((team) => team.memberIds.includes(playerId)) || null;
  }

  teamById(teamId) {
    return (this.state.teams || []).find((team) => team.id === teamId) || null;
  }

  publicStateFor(uid) {
    const activePlayerId = this.currentPlayerId();
    return {
      roomId: this.state.roomId,
      status: this.state.status,
      teamMode: this.state.teamMode,
      startingPoints: this.state.startingPoints,
      total: this.state.total,
      round: this.state.round,
      direction: this.state.direction,
      currentPlayerId: activePlayerId,
      currentPlayerName: this.findPlayer(activePlayerId)?.name || '',
      participants: (this.state.participants || []).map((player) => ({
        id: player.id,
        name: player.name,
        teamId: this.teamForPlayer(player.id)?.id || '',
        isBot: this.isBot(player.id),
      })),
      teams: (this.state.teams || []).map((team) => ({
        id: team.id,
        name: team.name,
        memberIds: team.memberIds,
        points: team.points,
        eliminated: team.eliminated === true,
      })),
      yourHand: this.isPlayerActive(uid) ? (this.state.hands[uid] || []) : [],
      handCount: this.isPlayerActive(uid) ? (this.state.hands[uid] || []).length : 0,
      lastPlayedCard: publicCard(this.state.lastPlayedCard),
      winnerTeamId: this.state.winnerTeamId,
      botParticipants: (this.state.botParticipants || []).map(publicBot),
      bannedBots: (this.state.bannedBots || []).map(publicBot),
    };
  }

  allBots() {
    return [
      ...(this.state?.botParticipants || []),
      ...(this.state?.extraBots || []),
    ];
  }

  isBot(playerId) {
    return this.allBots().some((bot) => isBotParticipant(bot, playerId));
  }

  async readRoomMember(roomId, uid) {
    return cachedRoomMembers(this.env, `member:${roomId}:${uid}`, async () => {
      return readFirestoreDocument(this.env, `rooms/${roomId}/members/${uid}`);
    });
  }

  async persist() {
    await this.ctx.storage.put('ninetyNineMatch', this.state);
  }

  broadcast(type, fields = {}) {
    // **دفاع في العمق:** `publicStateFor` يقرأ `this.state` بلا حارس، فبثٌّ قبل
    // تحميل الحالة يرمي — وأسوأ ما أصاب ذلك: الرمي داخل `webSocketClose`، فيسقط
    // إغلاق السوكت كله. ولا معنى لبثٍّ بلا حالة محمَّلة أصلاً.
    if (!this.state) return;
    for (const socket of this.ctx.getWebSockets()) {
      const uid = socket.deserializeAttachment()?.uid || '';
      this.send(socket, { type, ...fields, match: this.publicStateFor(uid) });
    }
  }

  broadcastPresence() {
    const connectedUserIds = [...new Set(this.ctx.getWebSockets()
      .map((socket) => socket.deserializeAttachment()?.uid)
      .filter(Boolean))];
    this.broadcast('presence', { connectedUserIds });
  }

  sendSnapshot(socket) {
    const uid = socket.deserializeAttachment()?.uid || '';
    this.send(socket, { type: 'snapshot', match: this.publicStateFor(uid) });
  }

  send(socket, message) {
    try {
      socket.send(JSON.stringify(message));
    } catch (_) {}
  }

  forbidden(socket) {
    return this.send(socket, { type: 'error', code: 'not_allowed' });
  }

  /// يُلغي مؤقّتات الذاكرة. `scheduleBotTurn` و`scheduleHumanTurnTimeout`
  /// يُعيدان التسليح بعده مباشرة (فالموعد الجديد يُكتب فوق القديم)، والإيقاف/
  /// الإيقاف المؤقت/الاستبدال لا يُعيدان التسليح — ولهذا يُصفَّر الموعد هنا
  /// أيضاً، وإلا بقي alarm قديم يُنبّه على دور انتهى بعد أن توقفت المباراة.
  cancelBotTimer() {
    if (this.botTimer) clearTimeout(this.botTimer);
    this.botTimer = null;
    if (this.humanTurnTimer) clearTimeout(this.humanTurnTimer);
    this.humanTurnTimer = null;
    if (this.state) {
      this.state.turnDeadlineAt = 0;
      this.state.turnDeadlineKind = '';
      this.state.turnDeadlinePlayerId = '';
    }
    if (this.ctx?.storage?.deleteAlarm) {
      this.ctx.storage.deleteAlarm().catch(() => {});
    }
  }
}

function createTeams({ participants, teamMode, ownerId, teammateId, startingPoints }) {
  if (teamMode === 'teams') {
    if (participants.length !== 4 || !teammateId || teammateId === ownerId) return null;
    const owner = participants.find((player) => player.id === ownerId);
    const teammate = participants.find((player) => player.id === teammateId);
    if (!owner || !teammate) return null;
    const opponents = participants.filter((player) => player.id !== ownerId && player.id !== teammateId);
    if (opponents.length !== 2) return null;
    return [
      { id: 'team_one', name: `${owner.name} / ${teammate.name}`, memberIds: [owner.id, teammate.id], points: startingPoints, eliminated: false },
      { id: 'team_two', name: `${opponents[0].name} / ${opponents[1].name}`, memberIds: opponents.map((player) => player.id), points: startingPoints, eliminated: false },
    ];
  }
  return participants.map((player) => ({
    id: player.id,
    name: player.name,
    memberIds: [player.id],
    points: startingPoints,
    eliminated: false,
  }));
}

function createTurnOrder(teams, teamMode, ownerId) {
  if (teamMode !== 'teams') return teams.map((team) => team.memberIds[0]);
  const ownerTeam = teams.find((team) => team.memberIds.includes(ownerId)) || teams[0];
  const otherTeam = teams.find((team) => team.id !== ownerTeam.id) || teams[1];
  return [ownerTeam.memberIds[0], otherTeam.memberIds[0], ownerTeam.memberIds[1], otherTeam.memberIds[1]];
}

function sanitizePlayers(value) {
  if (!Array.isArray(value)) return [];
  return uniquePlayers(value.map(sanitizePlayer).filter(Boolean));
}

function sanitizePlayer(value) {
  if (!value || typeof value.id !== 'string' || typeof value.name !== 'string') return null;
  const id = value.id.trim();
  const name = value.name.trim().slice(0, 60);
  return id && name ? { id, name } : null;
}

function uniquePlayers(players) {
  const ids = new Set();
  return players.filter((player) => !ids.has(player.id) && ids.add(player.id));
}

function botAsPlayer(bot) {
  return { id: bot.id, name: bot.displayName };
}

function publicCard(card) {
  if (!card) return null;
  return { rank: card.rank, suit: card.suit, name: card.name };
}

function cardName(card) {
  const specialRanks = {
    A: 'Ace',
    J: 'Jack',
    K: 'King',
  };
  const suitNames = {
    hearts: 'Hearts',
    diamonds: 'Diamonds',
    clubs: 'Clubs',
    spades: 'Spades',
  };
  // من 2 إلى 10 تبقى رموزاً رقمية، لا كلمات إنجليزية مكتوبة.
  const rankName = specialRanks[card.rank] ?? card.rank;
  return `${rankName} of ${suitNames[card.suit] ?? card.suit}`;
}

function shuffledDeck() {
  return shuffle(standardNinetyNineDeck());
}

function shuffle(cards) {
  const copy = [...cards];
  for (let index = copy.length - 1; index > 0; index -= 1) {
    const swapIndex = randomIndex(index + 1);
    [copy[index], copy[swapIndex]] = [copy[swapIndex], copy[index]];
  }
  return copy;
}

function randomIndex(length) {
  const values = new Uint32Array(1);
  crypto.getRandomValues(values);
  return values[0] % length;
}

function validRoomId(value) {
  return typeof value === 'string' && /^[A-Za-z0-9_-]{1,64}$/.test(value);
}
