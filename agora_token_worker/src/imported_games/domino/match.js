import { refreshGamePermissions } from '../../game_permissions.js';
import { handleSharedBotMessage, pickReplacementBot, publicBot } from '../../game_bots.js';
import { chooseBotMove } from './bot_strategy.js';

// ═══════════════════════════════════════════════════════════════════════════
// الدومينو التقليدي — المرحلة الأولى
//
// **هذا الملف هو المصدر السلطوي الوحيد** لدورة المباراة: من يلعب، ومن دوره،
// وما في يده، وما على الطاولة، ومن فاز، وكم نقطة. والعميل يعرض ما يصل منه
// فقط، ولا يحسب قاعدة بنفسه.
//
// **والقواعد النقية أدناه مُصدَّرة** (`buildTileSet` · `dealRound` ·
// `normalizeStartSettings` · …) لتُختبر بلا Durable Object ولا مقبس: القاعدة
// التي لا تُقاس باختبار مباشر تنحرف بصمت.
// ═══════════════════════════════════════════════════════════════════════════

/// حدّا هدف النقاط. **٥ لأن ما دونه مباراة تنتهي بجولة واحدة**، و١٠٠٠ سقف
/// يمنع مباراة لا تنتهي في جلسة.
export const TARGET_SCORE_MIN = 5;
export const TARGET_SCORE_MAX = 1000;
export const TARGET_SCORE_DEFAULT = 100;

/// نصيب كل لاعب: ٧ في الاثنين، ٩ في الثلاثي (٢٧ قطعة + قطعة البداية = ٢٨).
export const HAND_SIZE_TWO_PLAYERS = 7;
export const HAND_SIZE_THREE_PLAYERS = 9;

/// أقصى عدد مشاركين في المرحلة الأولى. **الثلاثي هو سقفها**، والرابع مؤجَّل
/// إلى مرحلة لاحقة بطلب صريح من المالك.
export const MAX_PARTICIPANTS = 3;

/// قيم القطع المزدوجة التي يجوز أن تبدأ بها الطاولة في الوضع الثلاثي.
const DOUBLE_VALUES = [0, 1, 2, 3, 4, 5, 6];

/// **قرار المالك (٩ ديسمبر):** إن تعادل أصحاب أقل نقاط في الثلاثي عند نهاية
/// المباراة تُلعب جولة إضافية. هذا القرار لم يؤكده المالك صراحةً، فهو معزول
/// في هذا الثابت وحده: اجعله `false` فيفوز الأسبق في الدور بدل جولة إضافية.
export const THREE_PLAYER_LOWEST_TIE_EXTRA_ROUND = true;

/// الطاولة الفارغة: لا قطعة عليها، فأي قطعة تُلعب أولاً.
export function isEmptyTable(ends) {
  return Boolean(ends) && ends.left === null && ends.right === null;
}

/// مجموعة الدومينو القياسية: كل زوج (a,b) حيث a ≤ b من ٠ إلى ٦ = ٢٨ قطعة.
export function buildTileSet() {
  const tiles = [];
  for (let a = 0; a <= 6; a += 1) {
    for (let b = a; b <= 6; b += 1) {
      tiles.push({ id: `${a}-${b}`, a, b, pips: a + b });
    }
  }
  return tiles;
}

/// خلط Fisher–Yates على نسخة جديدة. `rng` قابل للحقن ليصير التوزيع مقيساً.
export function shuffleTiles(tiles, rng = Math.random) {
  const copy = [...tiles];
  for (let i = copy.length - 1; i > 0; i -= 1) {
    const j = Math.floor(rng() * (i + 1));
    const tmp = copy[i];
    copy[i] = copy[j];
    copy[j] = tmp;
  }
  return copy;
}

/// مجموع نقاط اليد. هو أساس احتساب نقاط الجولة.
export function pipTotal(tiles) {
  return (tiles || []).reduce((sum, tile) => sum + (Number(tile?.pips) || 0), 0);
}

/// الجهات التي تقبل القطعة على الطاولة.
///
/// **وتُعاد جهتان معاً** حين يتساوى طرفا الطاولة (بداية ٠-٠ مثلاً) أو حين
/// تحمل القطعة الرقم نفسه على وجهيها — وعندها **يجب أن يختار اللاعب**، ولا
/// يجوز للخادم أن يختار عنه.
export function playableSides(tile, ends) {
  if (!tile || !ends) return [];
  // **الطاولة الفارغة (الثنائي):** أي قطعة تُلعب، وجهة واحدة فلا يُسأل أحد.
  if (isEmptyTable(ends)) return ['left'];
  if (ends.left === null || ends.right === null) return [];
  const sides = [];
  if (ends.left === tile.a || ends.left === tile.b) sides.push('left');
  if (ends.right === tile.a || ends.right === tile.b) sides.push('right');
  return sides;
}

/// قيمة الطرف بعد وضع القطعة عليه. تُعيد `null` إن لم تكن مطابقة.
export function nextEndValue(currentEnd, tile) {
  if (currentEnd === tile.a) return tile.b;
  if (currentEnd === tile.b) return tile.a;
  return null;
}

/// هل في اليد قطعة تُلعب الآن؟
export function hasPlayableTile(hand, ends) {
  return (hand || []).some((tile) => playableSides(tile, ends).length > 0);
}

/// فائز الجولة المغلقة: أقل مجموع نقاط، ثم أقل عدد قطع، ثم الأسبق في الدور.
export function blockedWinner({ hands, order }) {
  let best = null;
  for (const id of order || []) {
    const tiles = hands?.[id] || [];
    const candidate = { id, pips: pipTotal(tiles), count: tiles.length };
    if (
      !best ||
      candidate.pips < best.pips ||
      (candidate.pips === best.pips && candidate.count < best.count)
    ) {
      best = candidate;
    }
  }
  return best ? best.id : '';
}

/// توزيع جولة كاملة: قطعة البداية على الطاولة، والبقية على الأيدي ثم السحب.
export function dealRound({ playerIds, settings, rng = Math.random }) {
  const set = buildTileSet();
  // **الثنائي بلا قطعة بداية:** ٧ + ٧ والمخزون ١٤ والطاولة فارغة (قرار المالك).
  // والثلاثي: قطعة البداية ٠-٠ أو دوبل عشوائي من ٠-٠ إلى ٦-٦.
  const threePlayers = playerIds.length >= 3;
  const startValue = settings?.startMethod === 'random'
    ? DOUBLE_VALUES[Math.floor(rng() * DOUBLE_VALUES.length) % DOUBLE_VALUES.length]
    : 0;
  const startTile = threePlayers
    ? (set.find((tile) => tile.a === startValue && tile.b === startValue) || null)
    : null;
  const pool = shuffleTiles(
    set.filter((tile) => tile.id !== (startTile ? startTile.id : '')),
    rng,
  );
  const handSize = playerIds.length >= 3 ? HAND_SIZE_THREE_PLAYERS : HAND_SIZE_TWO_PLAYERS;
  const hands = {};
  for (const id of playerIds) hands[id] = [];
  let cursor = 0;
  for (let dealt = 0; dealt < handSize; dealt += 1) {
    for (const id of playerIds) {
      const tile = pool[cursor];
      cursor += 1;
      if (tile) hands[id].push(tile);
    }
  }
  return {
    hands,
    boneyard: pool.slice(cursor),
    startTile,
    ends: startTile
      ? { left: startTile.a, right: startTile.b }
      : { left: null, right: null },
  };
}

/// يُحقّق إعدادات البدء ويعيدها مطبَّعة، أو رمز خطأ يشرح الرفض.
///
/// **ولا يُصحَّح الخطأ بصمت:** هدف ٤ نقاط يُرفض ولا يُرفع إلى ٥، لأن المالك
/// حين يطلب ٤ يتوقع ٤، فيرى مباراة تنتهي عند ٥ بلا سبب مفهوم.
export function normalizeStartSettings(raw, playerCount) {
  const payload = raw && typeof raw === 'object' ? raw : {};
  const rawTarget = payload.targetScore ?? payload.target ?? TARGET_SCORE_DEFAULT;
  const targetScore = Number(rawTarget);
  if (
    !Number.isFinite(targetScore) ||
    !Number.isInteger(targetScore) ||
    targetScore < TARGET_SCORE_MIN ||
    targetScore > TARGET_SCORE_MAX
  ) {
    return { ok: false, error: 'invalid_target_score' };
  }

  const threePlayers = playerCount === 3;
  // **الوضع الثلاثي لا يُختار في غرفة من لاعبين**، ولا يُختار طريقة بدء
  // فيها: قطعتان على الطاولة لثلاثة لاعبين ليست «خياراً» بل قاعدة.
  if (threePlayers && payload.threePlayerMode === false) {
    return { ok: false, error: 'three_player_mode_required' };
  }

  return {
    ok: true,
    settings: {
      targetScore,
      drawRules: payload.drawRules === true,
      // **الاحتساب عند الإغلاق مفعّل افتراضاً**: إغلاق بلا نقاط يجعل الجولة
      // عبثاً، والتعطيل قرار صريح من المالك لا نتيجة صمت.
      blockScoring: payload.blockScoring !== false,
      threePlayerMode: threePlayers,
      startMethod: threePlayers
        ? (payload.startMethod === 'random' ? 'random' : 'zero')
        : 'zero',
    },
  };
}

export class DominoMatchObject {
  static protocolServerMessages = [
    'snapshot',
    'event',
    'game_started',
    'game_stopped',
    'game_paused',
    'game_resumed',
    'bot_added',
    'bot_removed',
    'bot_room_banned',
    'bot_room_unbanned',
    'player_replaced',
    'player_removed',
    'ownership_transferred',
    'error',
  ];

  /// الأوامر التي تُعيد قراءة الصلاحية من المصدر قبل تنفيذها.
  ///
  /// **ولا تُضاف إليها الحركة العادية:** كل أمر هنا يكلّف قراءة Firestore
  /// (محمية بخمس ثوانٍ)، واللعب ليس أمراً إدارياً.
  static adminCommands = new Set([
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

  constructor(state, env) {
    this.state = state;
    this.env = env;
    this.sessions = new Set();
    this.players = [];
    this.bots = [];
    this.bannedBots = [];
    this.status = 'waiting';
    this.settings = {
      targetScore: TARGET_SCORE_DEFAULT,
      drawRules: false,
      blockScoring: true,
      threePlayerMode: false,
      startMethod: 'zero',
    };
    this.game = null;
    this.matchWinnerId = '';
    this.matchLoserId = '';
    this.rng = Math.random;
    this.botTimer = null;
    if (state && typeof state.blockConcurrencyWhile === 'function') {
      state.blockConcurrencyWhile(async () => {
        await this.restore();
      });
    }
  }

  // ── التخزين: المباراة تعيش أطول من المقبس ────────────────────────────────

  async restore() {
    try {
      const saved = await this.state?.storage?.get('domino_state');
      if (!saved || typeof saved !== 'object') return;
      this.players = Array.isArray(saved.players) ? saved.players : [];
      this.bots = Array.isArray(saved.bots) ? saved.bots : [];
      this.bannedBots = Array.isArray(saved.bannedBots) ? saved.bannedBots : [];
      this.status = typeof saved.status === 'string' ? saved.status : 'waiting';
      this.settings = saved.settings || this.settings;
      this.game = saved.game || null;
      this.matchWinnerId = saved.matchWinnerId || '';
      this.matchLoserId = saved.matchLoserId || '';
    } catch (_) {
      // فشل القراءة ليس عطلاً: تُستأنف الغرفة في حالة الانتظار.
    }
  }

  async persist() {
    try {
      await this.state?.storage?.put('domino_state', {
        players: this.players,
        bots: this.bots,
        bannedBots: this.bannedBots,
        status: this.status,
        settings: this.settings,
        game: this.game,
        matchWinnerId: this.matchWinnerId,
        matchLoserId: this.matchLoserId,
      });
    } catch (_) {
      // **ولا يُسقَط الطلب:** المباراة تستمر في الذاكرة، والكتابة محاولة.
    }
  }

  // ── اللقطة: شخصية لكل جلسة ────────────────────────────────────────────────

  /// لقطة اللاعب. **اليد شخصية**: لقطة واحدة للجميع تعني أن كل لاعب يرى
  /// قطع خصومه — وهذا ليس عطلاً بصرياً بل كشف كامل للعبة.
  snapshotFor(uid) {
    const game = this.game;
    const isPlayer = this.players.some((player) => player.id === uid);
    const hand = game && isPlayer ? (game.hands?.[uid] || []) : [];
    const handCounts = {};
    if (game) {
      for (const player of this.players) {
        handCounts[player.id] = (game.hands?.[player.id] || []).length;
      }
    }
    const state = {
      status: this.status,
      players: this.players.map((player) => player.id),
      participants: this.players.map((player) => ({
        id: player.id,
        name: player.name || '',
        isBot: player.isBot === true,
        botDifficulty: player.botDifficulty || '',
      })),
      bots: this.bots.map(publicBot),
      bot: this.bots[0] ? publicBot(this.bots[0]) : null,
      bannedBots: this.bannedBots.map(publicBot),
      settings: this.settings,
      targetScore: this.settings.targetScore,
      round: game ? game.round : 0,
      scores: game ? { ...game.scores } : {},
      hand,
      handCounts,
      turnPlayerId: this.currentPlayerId(),
      ends: game ? { ...game.ends } : { left: null, right: null },
      boneyardCount: game ? (game.boneyard || []).length : 0,
      passes: game ? game.passes : 0,
      // **القطع اللي خرجو في هذه الجولة** (قرار المالك: لوحة معلومات الجولة).
      // الـchain يُبنى أصلاً بترتيب اللعب ويُصفَّر كل جولة، ولم يكن يُرسل.
      // وقطعة بداية الطاولة في الوضع الثلاثي بلا playerId، فتُعلَم بـstartTileId
      // ولا تُنسب إلى لاعب.
      playedTiles: game && Array.isArray(game.chain)
        ? game.chain.map((t) => ({
            id: t.id,
            a: t.a,
            b: t.b,
            side: typeof t.side === 'string' ? t.side : '',
            playerId: typeof t.playerId === 'string' ? t.playerId : '',
          }))
        : [],
      startTileId:
        game && Array.isArray(game.chain) && game.chain.length && !game.chain[0].playerId
          ? game.chain[0].id
          : '',
      roundResult: game ? game.roundResult : null,
      winnerId: this.matchWinnerId || '',
      loserId: this.matchLoserId || '',
      matchLoserId: this.matchLoserId || '',
      spectator: !isPlayer,
    };
    return { type: 'snapshot', state, ...state };
  }

  broadcastSnapshot() {
    for (const session of this.sessions) {
      this.send(session.socket, this.snapshotFor(session.uid));
    }
  }

  broadcastEvent(name, fields = {}) {
    this.broadcast({ type: 'event', name, ...fields });
  }

  // ── الاتصال ───────────────────────────────────────────────────────────────

  async fetch(request) {
    // **إشعار داخلي من `RoomPresenceObject` وحده — ويُفحص قبل `Upgrade`.**
    // العضو الذي انقضت مهلة سماحه لا يملك جهازاً يرسل `remove_player`، فبلا
    // هذا الفرع يبقى مقعده مشغولاً وتُحتسب له الأدوار إلى الأبد.
    if (
      request.headers.get('x-gameplanet-internal') === 'room-presence' &&
      new URL(request.url).pathname === '/member-removed'
    ) {
      const removedUid = request.headers.get('x-gameplanet-user-id') || '';
      if (!removedUid) {
        return new Response(JSON.stringify({ error: 'missing_user' }), {
          status: 400,
          headers: { 'Content-Type': 'application/json' },
        });
      }
      const reason = request.headers.get('x-gameplanet-removal-reason') || '';
      this.removeMemberCompletely(removedUid, {
        voluntaryLeave: reason === 'voluntary_leave',
      });
      return new Response(JSON.stringify({ ok: true }), {
        status: 200,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    if (request.headers.get('Upgrade')?.toLowerCase() !== 'websocket') {
      return new Response(JSON.stringify({ error: 'websocket_required' }), {
        status: 426,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    const uid = request.headers.get('x-gameplanet-user-id') ||
      request.headers.get('X-GamePlanet-User-Id') || '';
    if (!uid) {
      return new Response(JSON.stringify({ error: 'unauthenticated' }), {
        status: 401,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    const isOwner = (request.headers.get('x-gameplanet-is-owner') ||
      request.headers.get('X-GamePlanet-Is-Owner')) === 'true';
    const canManageGame = isOwner || (request.headers.get('x-gameplanet-can-manage-game') ||
      request.headers.get('X-GamePlanet-Can-Manage-Game')) === 'true';
    const roomId = request.headers.get('x-gameplanet-room-id') ||
      request.headers.get('X-GamePlanet-Room-Id') || '';

    const url = new URL(request.url);
    const isSpectator = url.searchParams.get('spectator') === 'true';

    const pair = new WebSocketPair();
    const [client, server] = Object.values(pair);

    if (this.state && typeof this.state.acceptWebSocket === 'function') {
      this.state.acceptWebSocket(server);
    } else {
      server.accept();
    }

    const session = {
      socket: server,
      uid,
      isOwner,
      canManageGame,
      roomId,
      isSpectator,
    };
    if (typeof server.serializeAttachment === 'function') {
      server.serializeAttachment(session);
    }
    this.sessions.add(session);

    server.addEventListener('message', async (event) => {
      try {
        const message = JSON.parse(event.data);
        await this.handleMessage(session, message);
      } catch (_) {
        this.send(server, { type: 'error', message: 'invalid_json' });
      }
    });

    server.addEventListener('close', () => {
      this.sessions.delete(session);
    });

    this.send(server, this.snapshotFor(uid));

    return new Response(null, { status: 101, webSocket: client });
  }

  send(socket, data) {
    // **`socket` قد يكون `null` عن قصد:** البوت يلعب بلا مقبس، والمسار
    // نفسه هو مسار الإنسان. والصمت هنا ليس إخفاءً لعطل بل غياب مستلم.
    if (!socket) return;
    try {
      socket.send(JSON.stringify(data));
    } catch (_) {}
  }

  broadcast(data) {
    for (const session of this.sessions) {
      this.send(session.socket, data);
    }
  }

  // ── العضوية ───────────────────────────────────────────────────────────────

  removeMemberCompletely(uid, { voluntaryLeave = false } = {}) {
    for (const session of [...this.sessions]) {
      if (session.uid !== uid) continue;
      this.sessions.delete(session);
      try {
        session.socket.close(4001, 'removed_from_room');
      } catch (_) {}
    }
    this.replaceOrRemoveActivePlayer(uid, { voluntaryLeave });
  }

  replaceOrRemoveActivePlayer(uid, { voluntaryLeave = false } = {}) {
    const outgoingIndex = this.players.findIndex((p) => p.id === uid && !p.isBot);
    const remainingHumans = [...this.sessions].filter(
      (s) => s.uid !== uid && !s.isSpectator,
    );
    if (
      voluntaryLeave &&
      outgoingIndex >= 0 &&
      this.status === 'in_progress' &&
      remainingHumans.length >= 1
    ) {
      const existingIds = [
        ...this.players.map((p) => p.id),
        ...this.bots.map((b) => b.id),
      ];
      const replacement = pickReplacementBot({
        languageCode: 'ar',
        bannedIds: this.bannedBots.map((b) => b.id),
        existingIds,
        preferredDifficulty: 'normal',
      });
      if (replacement) {
        const addedBot = {
          id: replacement.id,
          displayName: replacement.displayName || replacement.name || replacement.id,
          difficulty: replacement.botDifficulty || 'normal',
          isBot: true,
        };
        if (!this.bots.some((b) => b.id === addedBot.id)) {
          this.bots.push(addedBot);
        }
        this.players = this.players.map((player, index) =>
          index === outgoingIndex
            ? {
                id: addedBot.id,
                name: addedBot.displayName,
                isBot: true,
                isSpectator: false,
              }
            : player,
        );
        // **ومقعد اللاعب في المباراة ينتقل معه:** بلا هذا الترحيل يصير
        // البديل لاعباً بلا يد ولا دور، والمباراة تتوقف عند أول دوره.
        this.transferSeat(uid, addedBot.id);
        this.broadcast({ type: 'bot_added', bot: publicBot(addedBot) });
        this.broadcast({
          type: 'player_replaced',
          outgoingPlayerId: uid,
          outgoingPlayerName: uid,
          incomingPlayerId: addedBot.id,
          incomingPlayerName: addedBot.displayName,
        });
        this.broadcastSnapshot();
        this.scheduleBotTurn();
        return;
      }
    }

    this.players = this.players.filter((p) => p.id !== uid);
    if (remainingHumans.length === 0 && this.status === 'in_progress') {
      this.status = 'waiting';
      this.game = null;
    }
    this.dropSeat(uid);
    this.broadcast({ type: 'player_removed', playerId: uid });
    this.broadcastSnapshot();
  }

  /// ينقل يد اللاعب ودوره ونقاطه إلى المعرّف الجديد.
  transferSeat(fromId, toId) {
    if (!this.game) return;
    const game = this.game;
    if (game.hands && game.hands[fromId]) {
      game.hands[toId] = game.hands[fromId];
      delete game.hands[fromId];
    }
    if (game.scores && Object.prototype.hasOwnProperty.call(game.scores, fromId)) {
      game.scores[toId] = game.scores[fromId];
      delete game.scores[fromId];
    }
    game.order = (game.order || []).map((id) => (id === fromId ? toId : id));
  }

  /// يُخرج اللاعب من المباراة الجارية، ويُغلقها إن لم يبق من يلعب.
  ///
  /// **والمباراة المنتهية لا تُمسّ.** كان الشرط الوحيد «أقل من مقعدين ⇒
  /// انتظار»، فلمّا غادر الخاسر (أو الفائز) بعد إعلان النتيجة انمحت اللوحة
  /// والنقاط من شاشة من بقي، وبدت المباراة كأنها لم تبدأ — وهي محسوبة
  /// ومحفوظة. والنقاط حقّ لمن بقي يقرأها، فتبقى حتى تُبدأ مباراة جديدة.
  dropSeat(playerId) {
    if (!this.game) return;
    if (this.status === 'finished') return;
    const game = this.game;
    delete game.hands?.[playerId];
    delete game.scores?.[playerId];
    const index = (game.order || []).indexOf(playerId);
    if (index >= 0) {
      game.order.splice(index, 1);
      if (game.turnIndex >= game.order.length) game.turnIndex = 0;
    }
    if (game.order.length < 2) {
      this.status = 'waiting';
      this.game = null;
    }
  }

  // ── دورة المباراة ─────────────────────────────────────────────────────────

  currentPlayerId() {
    const game = this.game;
    if (!game || !game.order || !game.order.length) return '';
    return game.order[game.turnIndex] || '';
  }

  participantName(playerId) {
    const player = this.players.find((entry) => entry.id === playerId);
    if (!player) return '';
    return player.name || '';
  }

  startMatch(settings) {
    this.settings = settings;
    this.matchWinnerId = '';
    this.matchLoserId = '';
    this.game = {
      round: 0,
      order: [],
      turnIndex: 0,
      hands: {},
      boneyard: [],
      ends: { left: null, right: null },
      chain: [],
      passes: 0,
      history: [],
      scores: {},
      roundResult: null,
    };
    for (const player of this.players) this.game.scores[player.id] = 0;
    this.status = 'in_progress';
    this.dealNextRound();
  }

  dealNextRound() {
    const ids = this.players.map((player) => player.id);
    if (ids.length < 2) return;
    const starterId = this.chooseStarter(ids);
    const startIndex = Math.max(0, ids.indexOf(starterId));
    const order = ids.map((_, index) => ids[(index + startIndex) % ids.length]);
    const dealt = dealRound({ playerIds: order, settings: this.settings, rng: this.rng });
    this.game.round += 1;
    this.game.order = order;
    this.game.turnIndex = 0;
    this.game.hands = dealt.hands;
    this.game.boneyard = dealt.boneyard;
    this.game.ends = dealt.ends;
    this.game.chain = dealt.startTile ? [dealt.startTile] : [];
    this.game.passes = 0;
    // سجل علني بالمرور والسحب يقرؤه البوت الصعب؛ يبدأ فارغًا كل جولة.
    this.game.history = [];
    this.game.roundResult = null;
  }

  /// من يبدأ الجولة.
  ///
  /// **الثنائي (قرار المالك):** الجولة الأولى يبدأها لاعب عشوائي بأي قطعة،
  /// وما بعدها يبدأها فائز الجولة السابقة (من لم تُضَف له نقاط، أو صاحب أقل
  /// يد في الإغلاق). **الثلاثي:** البداية تدور بين اللاعبين كما كانت.
  chooseStarter(ids) {
    const game = this.game;
    if (ids.length === 2) {
      if (game.round === 0) {
        return ids[Math.floor(this.rng() * ids.length) % ids.length];
      }
      const last = game.roundResult && game.roundResult.winnerId;
      if (last && ids.includes(last)) return last;
    }
    return ids[game.round % ids.length];
  }

  advanceTurn() {
    if (!this.game || !this.game.order.length) return;
    this.game.turnIndex = (this.game.turnIndex + 1) % this.game.order.length;
  }

  /// **نظام العقوبة (قرار المالك، ٩ ديسمبر):** النقاط تُضاف على اللاعب لا له.
  /// من يفرغ يده يأخذ ٠ ويُضاف على كل خصم مجموع قطع يده. وفي الإغلاق المحتسب
  /// يأخذ صاحب أقل يد ٠ ويُضاف على الباقين مجموع قطعهم، وبلا احتساب لا يُضاف
  /// شيء لأحد. ومن يبلغ حدّ الخسارة أو يتجاوزه يخسر المباراة كلها.
  finishRound({ blocked, winnerId }) {
    const game = this.game;
    if (!game) return;
    const totals = {};
    for (const id of game.order) totals[id] = pipTotal(game.hands[id] || []);
    const scored = Boolean(winnerId) && (!blocked || this.settings.blockScoring);
    const penalties = {};
    for (const id of game.order) {
      penalties[id] = scored && id !== winnerId ? totals[id] || 0 : 0;
      game.scores[id] = (game.scores[id] || 0) + penalties[id];
    }
    const points = Object.values(penalties).reduce((sum, value) => sum + value, 0);
    game.roundResult = {
      blocked: blocked === true,
      winnerId: winnerId || '',
      points,
      penalties,
      scored,
      totals,
      scores: { ...game.scores },
      round: game.round,
    };
    this.broadcastEvent('round_finished', { ...game.roundResult });

    const verdict = this.matchVerdict();
    if (verdict.over) {
      this.status = 'finished';
      this.matchLoserId = verdict.loserId;
      this.matchWinnerId = verdict.winnerId;
      this.broadcastEvent('match_won', {
        winnerId: this.matchWinnerId,
        loserId: this.matchLoserId,
        scores: { ...game.scores },
      });
      this.broadcastSnapshot();
      void this.persist();
      return;
    }
    if (verdict.tieReason) {
      this.broadcastEvent('tie_round', { reason: verdict.tieReason });
    }

    this.dealNextRound();
    this.broadcastEvent('round_started', {
      round: game.round,
      starterId: this.currentPlayerId(),
      emptyTable: isEmptyTable(game.ends),
    });
    this.broadcastSnapshot();
    void this.persist();
    this.scheduleBotTurn();
  }

  /// حكم المباراة بعد كل جولة.
  ///
  /// * لا أحد بلغ الحدّ: تستمر.
  /// * بلغ الحدّ أكثر من لاعب: يخسر الأعلى نقاطاً (**معتمد**). وتعادل الأعلى
  ///   يعني جولة إضافية (**معتمد**).
  /// * الفائز في الثنائي هو الخصم، وفي الثلاثي صاحب أقل نقاط. وتعادل أقلّ
  ///   نقاط في الثلاثي جولة إضافية (**غير مؤكَّد**، معزول في
  ///   `THREE_PLAYER_LOWEST_TIE_EXTRA_ROUND`).
  matchVerdict() {
    const game = this.game;
    const order = game.order;
    const limit = this.settings.targetScore;
    const reached = order.filter((id) => (game.scores[id] || 0) >= limit);
    if (!reached.length) return { over: false };
    const top = Math.max(...reached.map((id) => game.scores[id] || 0));
    const losers = reached.filter((id) => (game.scores[id] || 0) === top);
    if (losers.length > 1) return { over: false, tieReason: 'limit_tie' };
    const loserId = losers[0];
    const others = order.filter((id) => id !== loserId);
    const low = Math.min(...others.map((id) => game.scores[id] || 0));
    const lowest = others.filter((id) => (game.scores[id] || 0) === low);
    if (lowest.length > 1 && THREE_PLAYER_LOWEST_TIE_EXTRA_ROUND) {
      return { over: false, tieReason: 'lowest_tie' };
    }
    return { over: true, loserId, winnerId: lowest[0] };
  }

  // ── الأوامر ───────────────────────────────────────────────────────────────

  async handleMessage(session, message) {
    const { socket, uid } = session;
    // **الصلاحية تُقرأ من المصدر قبل كل أمر إداري — لا مرة واحدة عند الفتح.**
    // القراءة محمية بخمس ثوانٍ داخل `game_permissions.js`.
    if (DominoMatchObject.adminCommands.has(message.type)) {
      const refreshed = await refreshGamePermissions(this.env, {
        uid,
        roomId: session.roomId,
        fallbackIsOwner: session.isOwner,
        fallbackCanManageGame: session.canManageGame,
      });
      if (refreshed) {
        session.isOwner = refreshed.isOwner === true;
        session.canManageGame = refreshed.canManageGame === true;
        if (typeof session.socket?.serializeAttachment === 'function') {
          try {
            session.socket.serializeAttachment(session);
          } catch (_) {}
        }
      }
    }
    const { isOwner, canManageGame } = session;
    const payload = message.payload && typeof message.payload === 'object'
      ? message.payload
      : message;

    switch (message.type) {
      case 'join':
        this.send(socket, this.snapshotFor(uid));
        break;

      case 'start_game': {
        if (!canManageGame) {
          this.send(socket, { type: 'error', message: 'forbidden' });
          return;
        }
        // **التشكيل يُبنى من الجلسات والبوتات، لا من رسالة العميل.** قائمة
        // لاعبين يرسلها العميل تعني أن أي عضو يختار من يلعب ويحذف من يشاء.
        const humans = [...this.sessions]
          .filter((s) => !s.isSpectator)
          .map((s) => ({ id: s.uid, isBot: false, name: '' }));
        const botSeats = this.bots.map((bot) => ({
          id: bot.id,
          name: bot.displayName || bot.name || bot.id,
          isBot: true,
          botDifficulty: bot.difficulty,
        }));
        const seen = new Set();
        const participants = [];
        for (const entry of [...humans, ...botSeats]) {
          if (seen.has(entry.id)) continue;
          seen.add(entry.id);
          participants.push(entry);
        }
        if (participants.length < 2) {
          this.send(socket, { type: 'error', message: 'not_enough_players' });
          return;
        }
        if (participants.length > MAX_PARTICIPANTS) {
          this.send(socket, { type: 'error', message: 'too_many_players' });
          return;
        }
        const normalized = normalizeStartSettings(payload, participants.length);
        if (!normalized.ok) {
          this.send(socket, { type: 'error', message: normalized.error });
          return;
        }
        this.players = participants;
        this.startMatch(normalized.settings);
        this.broadcast({
          type: 'game_started',
          settings: this.settings,
          starterId: this.currentPlayerId(),
          emptyTable: isEmptyTable(this.game && this.game.ends),
        });
        this.broadcastSnapshot();
        void this.persist();
        this.scheduleBotTurn();
        break;
      }

      case 'stop_game':
        if (!canManageGame) {
          this.send(socket, { type: 'error', message: 'forbidden' });
          return;
        }
        this.cancelBotTimer();
        this.status = 'waiting';
        this.game = null;
        this.matchWinnerId = '';
        this.matchLoserId = '';
        this.broadcast({ type: 'game_stopped' });
        this.broadcastSnapshot();
        void this.persist();
        break;

      case 'pause_game':
        if (!canManageGame) {
          this.send(socket, { type: 'error', message: 'forbidden' });
          return;
        }
        if (this.status !== 'in_progress') {
          this.send(socket, { type: 'error', message: 'no_match_running' });
          return;
        }
        this.cancelBotTimer();
        this.status = 'paused';
        this.broadcast({ type: 'game_paused' });
        this.broadcastSnapshot();
        void this.persist();
        break;

      case 'resume_game':
        if (!canManageGame) {
          this.send(socket, { type: 'error', message: 'forbidden' });
          return;
        }
        if (this.status !== 'paused') {
          this.send(socket, { type: 'error', message: 'no_match_paused' });
          return;
        }
        this.status = 'in_progress';
        this.broadcast({ type: 'game_resumed' });
        this.broadcastSnapshot();
        this.scheduleBotTurn();
        void this.persist();
        break;

      // ── التشكيل: للمالك وحده ─────────────────────────────────────────────
      case 'add_bot': {
        if (!isOwner) {
          this.send(socket, { type: 'error', message: 'owner_only' });
          return;
        }
        if (this.status === 'in_progress' || this.status === 'paused') {
          this.send(socket, { type: 'error', message: 'cannot_add_bot_during_match' });
          return;
        }
        const occupied = this.players.length > 0
          ? this.players.length
          : [...this.sessions].filter((s) => !s.isSpectator).length;
        if (occupied + this.bots.length >= MAX_PARTICIPANTS) {
          this.send(socket, { type: 'error', message: 'room_full' });
          return;
        }
        handleSharedBotMessage({
          target: this,
          socket,
          isOwner,
          message,
          send: (sock, data) => this.send(sock, data),
          broadcast: (data) => this.broadcast(data),
          buildSnapshot: () => this.snapshotFor(uid),
        });
        break;
      }

      case 'remove_bot':
      case 'ban_bot':
      case 'unban_bot': {
        if (!isOwner) {
          this.send(socket, { type: 'error', message: 'owner_only' });
          return;
        }
        const expectedEvent = message.type === 'ban_bot'
          ? 'bot_room_banned'
          : message.type === 'unban_bot'
          ? 'bot_room_unbanned'
          : undefined;
        handleSharedBotMessage({
          target: this,
          socket,
          isOwner,
          message: expectedEvent ? { ...message, expectedEvent } : message,
          send: (sock, data) => this.send(sock, data),
          broadcast: (data) => this.broadcast(data),
          buildSnapshot: () => this.snapshotFor(uid),
        });
        break;
      }

      case 'remove_player': {
        const targetId = payload.playerId || '';
        const selfRemoval = uid === targetId;
        if (!isOwner && !selfRemoval) {
          this.send(socket, { type: 'error', message: 'owner_only' });
          return;
        }
        const voluntaryLeave = selfRemoval && payload.voluntaryLeave === true;
        if (voluntaryLeave) {
          this.removeMemberCompletely(targetId, { voluntaryLeave: true });
          break;
        }
        if (selfRemoval) {
          for (const s of this.sessions) {
            if (s.uid === targetId) s.isSpectator = true;
          }
          this.replaceOrRemoveActivePlayer(targetId, { voluntaryLeave: false });
          break;
        }
        this.removeMemberCompletely(targetId);
        break;
      }

      case 'transfer_ownership': {
        if (!isOwner) {
          this.send(socket, { type: 'error', message: 'forbidden' });
          return;
        }
        const newOwnerId = payload.newOwnerId || '';
        for (const s of this.sessions) {
          s.isOwner = s.uid === newOwnerId;
          if (s.isOwner) s.canManageGame = true;
        }
        this.broadcast({ type: 'ownership_transferred', ownerId: newOwnerId });
        break;
      }

      case 'replace_player': {
        if (!isOwner) {
          this.send(socket, { type: 'error', message: 'owner_only' });
          return;
        }
        const outgoingPlayerId = payload.outgoingPlayerId || '';
        const incomingPlayerId = payload.incomingPlayerId || '';
        // **الاستبدال نقلُ مقعد، فلا بدّ من مقعدٍ يُنقل.**
        //
        // بلا هذه الحرّاس كان الاستبدال يُبثّ ويُسجَّل «تم استبدال اللاعب» ثم
        // لا ينتقل شيء: لأن `transferSeat` تعود صامتةً إن لم تجد يداً، والمتفرّج
        // لا يد له. فيسمع الجميع خبراً لم يقع، ويظنّ المالك أن المقعد انتقل.
        if (!outgoingPlayerId || !incomingPlayerId) {
          this.send(socket, { type: 'error', message: 'invalid_replacement' });
          return;
        }
        if (outgoingPlayerId === incomingPlayerId) {
          this.send(socket, { type: 'error', message: 'invalid_replacement' });
          return;
        }
        if (!this.players.some((p) => p.id === outgoingPlayerId)) {
          this.send(socket, { type: 'error', message: 'replacement_target_not_player' });
          return;
        }
        if (this.players.some((p) => p.id === incomingPlayerId)) {
          this.send(socket, { type: 'error', message: 'replacement_incoming_is_player' });
          return;
        }
        // **مباراة منتهية لا تُستبدَل فيها المقاعد:** استبدالٌ بعد `finished`
        // يُعيد إحياء جلسة على نتيجة محسومة، فيرى اللاعبون يداً جديدة فوق نتيجة
        // نهائية. والفائز يُعلن مرة واحدة، فلا يُعاد فتح الباب بعده.
        if (this.status === 'finished') {
          this.send(socket, { type: 'error', message: 'match_finished' });
          return;
        }
        this.transferSeat(outgoingPlayerId, incomingPlayerId);
        // **وقائمة اللاعبين تُحدَّث مع المقعد:** كانت اليد تنتقل والاسم يبقى
        // على المعرّف القديم، فيُنادى اللاعب الجديد باسم من حلّ محلّه.
        this.players = this.players.map((entry) =>
          entry.id === outgoingPlayerId
            ? { ...entry, id: incomingPlayerId, name: payload.incomingPlayerName || entry.name }
            : entry,
        );
        this.broadcast({
          type: 'player_replaced',
          outgoingPlayerId,
          incomingPlayerId,
          incomingPlayerName: payload.incomingPlayerName || '',
        });
        this.broadcastSnapshot();
        this.scheduleBotTurn();
        break;
      }

      case 'set_spectator': {
        const targetId = payload.playerId || uid;
        const targetIsSpectator = payload.isSpectator === true;
        if (!isOwner && uid !== targetId) {
          this.send(socket, { type: 'error', message: 'owner_only' });
          return;
        }
        for (const s of this.sessions) {
          if (s.uid === targetId) s.isSpectator = targetIsSpectator;
        }
        this.broadcastEvent('player_role_changed', {
          playerId: targetId,
          isSpectator: targetIsSpectator,
        });
        break;
      }

      case 'move':
        this.handleMove(session, payload);
        break;

      default:
        this.send(socket, { type: 'error', message: 'unknown_message' });
        break;
    }
  }

  // ── الحركة ────────────────────────────────────────────────────────────────

  handleMove(session, payload) {
    const { socket, uid } = session;
    if (session.isSpectator) {
      this.send(socket, { type: 'error', message: 'spectators_cannot_choose' });
      return;
    }
    if (!this.game || this.status !== 'in_progress') {
      this.send(socket, { type: 'error', message: 'no_match_running' });
      return;
    }
    if (this.currentPlayerId() !== uid) {
      this.send(socket, { type: 'error', message: 'out_of_turn' });
      return;
    }

    const action = payload.action || 'play';
    if (action === 'play') {
      this.applyPlay(session, payload);
      return;
    }
    if (action === 'draw') {
      this.applyDraw(session);
      return;
    }
    if (action === 'pass') {
      this.applyPass(session);
      return;
    }
    this.send(socket, { type: 'error', message: 'unknown_action' });
  }

  applyPlay(session, payload) {
    const { socket, uid } = session;
    const game = this.game;
    const hand = game.hands[uid] || [];
    const tileId = typeof payload.tileId === 'string' ? payload.tileId : '';
    const tile = hand.find((entry) => entry.id === tileId);
    if (!tile) {
      this.send(socket, { type: 'error', message: 'tile_not_in_hand' });
      return;
    }
    const sides = playableSides(tile, game.ends);
    if (!sides.length) {
      this.send(socket, { type: 'error', message: 'illegal_move' });
      return;
    }
    const emptyTable = isEmptyTable(game.ends);
    let side = payload.side === 'left' || payload.side === 'right' ? payload.side : '';
    // الطاولة الفارغة بلا جهات: القطعة الأولى تضع الطرفين.
    if (emptyTable) side = 'left';
    if (!side) {
      // **الخادم لا يختار الجهة حين تجوز اثنتان.** اختياره يعني أن اللاعب
      // يرى النتيجة بعد وقوعها بلا قدرة على الترجيح بين طرفين.
      if (sides.length > 1) {
        this.send(socket, { type: 'error', message: 'side_required' });
        return;
      }
      side = sides[0];
    }
    if (!sides.includes(side)) {
      this.send(socket, { type: 'error', message: 'illegal_side' });
      return;
    }

    game.hands[uid] = hand.filter((entry) => entry.id !== tileId);
    if (emptyTable) {
      game.ends = { left: tile.a, right: tile.b };
    } else {
      game.ends = side === 'left'
        ? { left: nextEndValue(game.ends.left, tile), right: game.ends.right }
        : { left: game.ends.left, right: nextEndValue(game.ends.right, tile) };
    }
    game.chain.push({ ...tile, side, playerId: uid });
    game.passes = 0;
    this.recordHistory({ t: 'play', p: uid, tileId: tile.id, side });

    this.broadcastEvent('tile_played', {
      playerId: uid,
      playerName: this.participantName(uid),
      tile: { id: tile.id, a: tile.a, b: tile.b },
      side,
      ends: { ...game.ends },
      remaining: game.hands[uid].length,
    });

    if (!game.hands[uid].length) {
      this.finishRound({ blocked: false, winnerId: uid });
      return;
    }

    this.advanceTurn();
    this.afterTurnChange();
  }

  applyDraw(session) {
    const { socket, uid } = session;
    const game = this.game;
    // **السحب مشروط بعدم القدرة على اللعب.** من عنده قطعة صالحة يسحب ليطيل
    // اللعبة بلا سبب، والبطولة التقليدية تمنعه.
    if (!this.settings.drawRules) {
      this.send(socket, { type: 'error', message: 'draw_not_allowed' });
      return;
    }
    if (!(game.boneyard || []).length) {
      this.send(socket, { type: 'error', message: 'boneyard_empty' });
      return;
    }
    if (hasPlayableTile(game.hands[uid], game.ends)) {
      this.send(socket, { type: 'error', message: 'must_play' });
      return;
    }
    this.recordHistory({ t: 'draw', p: uid, ends: { ...game.ends } });
    const tile = game.boneyard.shift();
    game.hands[uid] = [...(game.hands[uid] || []), tile];
    this.broadcastEvent('tile_drawn', {
      playerId: uid,
      playerName: this.participantName(uid),
      remaining: game.boneyard.length,
      handCount: game.hands[uid].length,
    });
    // **القطعة المسحوبة لصاحبها وحده:** الحدث العلني لا يحملها (يراه الخصم).
    if (socket) {
      this.send(socket, {
        type: 'event',
        name: 'you_drew',
        tile: { id: tile.id, a: tile.a, b: tile.b },
        remaining: game.boneyard.length,
      });
    }
    // **الدور لا ينتقل بالسحب:** اللاعب يسحب حتى يجد ما يلعب أو ينفد المخزون.
    this.broadcastSnapshot();
    void this.persist();
  }

  applyPass(session) {
    const { socket, uid } = session;
    const game = this.game;
    if (hasPlayableTile(game.hands[uid], game.ends)) {
      this.send(socket, { type: 'error', message: 'must_play' });
      return;
    }
    if (this.settings.drawRules && (game.boneyard || []).length) {
      this.send(socket, { type: 'error', message: 'must_draw' });
      return;
    }
    this.recordHistory({ t: 'pass', p: uid, ends: { ...game.ends } });
    game.passes += 1;
    this.broadcastEvent('passed', {
      playerId: uid,
      playerName: this.participantName(uid),
    });
    if (game.passes >= game.order.length) {
      // **إغلاق الطاولة:** لا أحد يقدر على اللعب، فتُحسم الجولة بأقل نقاط —
      // ويُحسم الفائز دائماً (للعرض والإعلان)، ويُحتسب له أو لا يُحتسب بحسب
      // `blockScoring` وحده. خلط الاثنين كان يجعل الإعلان يكذب على الاحتساب.
      this.finishRound({
        blocked: true,
        winnerId: blockedWinner({ hands: game.hands, order: game.order }),
      });
      return;
    }
    this.advanceTurn();
    this.afterTurnChange();
  }

  afterTurnChange() {
    this.broadcastEvent('turn_changed', {
      playerId: this.currentPlayerId(),
      playerName: this.participantName(this.currentPlayerId()),
    });
    this.broadcastSnapshot();
    void this.persist();
    this.scheduleBotTurn();
  }

  // ── البوت ─────────────────────────────────────────────────────────────────

  cancelBotTimer() {
    if (this.botTimer) {
      clearTimeout(this.botTimer);
      this.botTimer = null;
    }
  }

  isBotSeat(playerId) {
    const player = this.players.find((entry) => entry.id === playerId);
    return Boolean(player && player.isBot);
  }

  scheduleBotTurn() {
    this.cancelBotTimer();
    if (!this.game || this.status !== 'in_progress') return;
    if (!this.isBotSeat(this.currentPlayerId())) return;
    this.botTimer = setTimeout(() => {
      this.botTimer = null;
      this.runBotTurns();
    }, 700);
  }

  /// يُشغّل أدوار البوتات المتتالية. **متزامن ومحدود بعدّاد** ليُقاس باختبار
  /// مباشر بلا انتظار، وليستحيل أن يدور في حلقة لا تنتهي إن أخطأ منطق.
  runBotTurns() {
    let guard = 0;
    while (this.game && this.status === 'in_progress' && guard < 80) {
      guard += 1;
      const playerId = this.currentPlayerId();
      if (!this.isBotSeat(playerId)) return;
      this.botAct(playerId);
    }
  }

  recordHistory(entry) {
    if (!this.game) return;
    if (!Array.isArray(this.game.history)) this.game.history = [];
    this.game.history.push(entry);
  }

  botDifficultyOf(playerId) {
    const player = this.players.find((entry) => entry.id === playerId);
    const bot = this.bots.find((entry) => entry.id === playerId);
    return (player && player.botDifficulty) || (bot && bot.difficulty) || 'normal';
  }

  /// قرار البوت. **يمرَّر إليه ما يراه لاعب على الطاولة فقط**: يده، السلسلة،
  /// عدد قطع كل خصم، وسجل المرور والسحب. لا تمرَّر أيدي الخصوم أبدًا.
  decideBotMove(playerId) {
    const game = this.game;
    return chooseBotMove({
      myId: playerId,
      order: game.order.slice(),
      hand: game.hands[playerId] || [],
      ends: { ...game.ends },
      chain: game.chain,
      opponents: game.order
        .filter((id) => id !== playerId)
        .map((id) => ({ id, count: (game.hands[id] || []).length })),
      boneyardCount: (game.boneyard || []).length,
      history: Array.isArray(game.history) ? game.history : [],
      passes: game.passes || 0,
      drawRules: this.settings.drawRules === true,
      blockScoring: this.settings.blockScoring !== false,
      scores: { ...game.scores },
      limit: this.settings.targetScore,
      difficulty: this.botDifficultyOf(playerId),
    });
  }

  botAct(playerId) {
    const game = this.game;
    if (!game) return;
    let decision = null;
    try {
      decision = this.decideBotMove(playerId);
    } catch (_) {
      decision = null;
    }
    const hand = game.hands[playerId] || [];
    if (decision && decision.action === 'play') {
      const tile = hand.find((entry) => entry.id === decision.tileId);
      if (tile && playableSides(tile, game.ends).includes(decision.side)) {
        this.applyPlay(
          { socket: null, uid: playerId },
          { action: 'play', tileId: tile.id, side: decision.side },
        );
        return;
      }
    }
    // احتياطي آمن: لو فشل القرار أو أعاد حركة غير قانونية نعود لأبسط سياسة
    // (الأثقل أولًا) فلا يتجمد دور البوت أبدًا.
    const playable = hand
      .map((tile) => ({ tile, sides: playableSides(tile, game.ends) }))
      .filter((entry) => entry.sides.length > 0)
      .sort((a, b) => b.tile.pips - a.tile.pips);
    if (playable.length) {
      const choice = playable[0];
      this.applyPlay(
        { socket: null, uid: playerId },
        { action: 'play', tileId: choice.tile.id, side: choice.sides[0] },
      );
      return;
    }
    if (this.settings.drawRules && (game.boneyard || []).length) {
      this.applyDraw({ socket: null, uid: playerId });
      return;
    }
    this.applyPass({ socket: null, uid: playerId });
  }
}
