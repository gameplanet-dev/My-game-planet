import { refreshGamePermissions } from '../../game_permissions.js';
import { chooseRandomBot, pickReplacementBot, publicBot } from '../../game_bots.js';

const REGION_ORDER = ["north", "south", "east", "west", "center"];
const MAX_DISTANCE = 50;

/// **سلّم الاقتراب: ١٠ ← ٨ ← ٥ أمتار، ثم الاشتباك عند ٣.**
///
/// **الأصل الصوتي كان موجودًا ولم يُوصَل.** ثلاثة مقاطع
/// (`guardian_distance_10m.wav` · `_8m.wav` · `_5m.wav`) و`guardian_far_cue.wav`
/// كانت على القرص بلا أي مرجع في الكود، بينما `guardian_engagement_3m.wav`
/// **يعمل** — أي أن الميزة بدأت عند ٣ أمتار وتوقّفت قبل سلّمها.
///
/// **والمعلومة ناقصة فعلًا بدونه:** كان اللاعب الكفيف يسمع خطوات الحارس
/// **قريبًا أو بعيدًا** فقط (`guardianStepProfile`، حدّه ١٠ أمتار)، ثم يقفز
/// الحكم مباشرة إلى الاشتباك عند ٣ — **بلا تحذير بينهما**. فهو لا يعرف أن
/// الخطر يقترب إلا في اللحظة التي يصير فيها الاشتباك واقعًا.
const PROXIMITY_BANDS = [10, 8, 5];

const PHASES = {
  1: { runnerDeathHits: 3 },
  2: { runnerDeathHits: 4 },
  3: { runnerDeathHits: 5 },
  4: { runnerDeathHits: 6 },
  5: { runnerDeathHits: 8 },
};

/// **مدة تحصين ما بعد الهبوط.**
///
/// **العطل المقيس:** الشكوى «أنزل من الطائرة فأموت فوراً — هل الحارسة في نفس
/// المنطقة؟». والقياس يقول: لا، **ليست في نفس المنطقة** (الحارسة في الوسط،
/// والهاربون في الشمال/الجنوب/الشرق/الغرب)، فلا بدّ أن الموت له سبب آخر.
///
/// **والأسباب المقيسة ثلاثة، وكلها حقيقية:**
/// 1. **مهلة الهبوط قاتلة وقصيرة (١٠ ثوانٍ).** من لم يقفز خلالها يُقصى بـ
///    `plane_crash` **بلا أن يُصاب أصلاً**. وهذا وحده يفسّر «أنزل فأموت».
/// 2. **الهبوط الشمالي عند المتر ٠ هو أضيق موضع في اللعبة.** الجدار خلفه
///    (لا مكان للتراجع)، والحارسة قادمة. فحتى بلا إصابة مباشرة يكون اللاعب
///    محصوراً في زاوية منذ اللحظة الأولى.
/// 3. **الحارسة تتحرك أثناء الإنزال ولا شيء يمنعها من الوصول.** فمن نزل أولاً
///    وانتظر رفاقه في الشمال قد يستقبله الحارس قبل أن تبدأ المطاردة أصلاً.
///
/// **والتحصين لا يغيّر توازن اللعبة:** هو ثانيتان لا حركة فيهما للحارسة نحو
/// الواصل، ولا يحمي من ضربة لاحقة — يمنع فقط **الإقصاء في لحظة الهبوط**، وهي
/// اللحظة التي لا يستطيع فيها اللاعب الكفيف أن يفعل شيئاً: لا يرى، ولا يسمع
/// بعد بيئة منطقته، ولا يعرف أن الحارسة قادمة. فالحكم عليه في تلك اللحظة
/// حكم على **زمن رد فعل لا يملكه**، لا على مهارة.
const POST_LANDING_GRACE_MS = 2000;

/// **الفاصل بين ضربتين في سلسلة الاشتباك — وهو رقم القاعدة لا رقم التنفيذ.**
///
/// `RULES.ar.md` §6: «تبدأ سلسلة من ثلاث ضربات بفاصل ثانيتين». أي أن هارباً
/// بصحة ٣ يجب أن يعيش **٦٠٠٠ مللي** من لحظة `engagement_started`، لا أقل — فهذه
/// هي النافذة التي يملكها هو أو رفيقه لاستعمال بطاقة الإنقاذ.
/// ووجود الرقم في ثابت واحد يمنع تباعده: كان `2000` مكتوباً حرفياً في موضعين
/// (`startEngagement` و`applyStrikeIfDue`)، فأي تعديل على أحدهما كان يفسد
/// الجدول بصمت.
const ENGAGEMENT_STRIKE_INTERVAL_MS = 2000;

/// **وتيرة حركة البوت — وهي أكبر بند استهلاك في اللعبة كلها.**
///
/// كل حركة بوت تُجدَّل بإنذار (`setAlarm`)، **وكل إنذار يُحسب طلباً واحداً**
/// على Durable Object. فالوتيرة هي التكلفة حرفياً.
///
/// **والمقيس قبل هذا التغيير** (من إحصاءات Cloudflare على الحساب نفسه):
/// جزيرة الظلام وحدها استهلكت **108,574 طلباً في يوم واحد = 96.9%** من
/// استهلاك المشروع كله، متجاوزةً حدّ الخطة المجانية (100,000/يوم).
/// والسبب أن الوتيرة كانت **750ms للبوت الصعب و1200ms للعادي**، أي 59 و35
/// طلباً في الدقيقة ⇒ **84,293 و50,824 طلباً في اليوم لمباراة واحدة**.
/// فمباراة واحدة كانت تستهلك نصف الحصة المجانية، والصعبة تُنفدها في ساعة.
///
/// **والقيم الجديدة تُبطّئها نحو ثلاثة أضعاف ولا تُلغي السلوك.** والقاعدة التي
/// تُحفظ: **الأقرب يفوز في `scheduleNextAlarm`**، وموعد الإنزال عشر ثوانٍ
/// (`endsAt: now() + 10000`)، فيجب أن يبقى موعد البوت **أقرب من الإنزال**
/// حتى يقفز البوت أثناءه — وهو ما يحرسه `match_lifecycle_test.mjs`.
/// وبأقصى قيمة هنا (3200 + 2000 = 5200ms) يبقى البوت أسرع من الإنزال بفارق
/// 4800ms، فالقفز يقع في وقته.
///
/// **ولماذا لا يضرّ اللعب:** اللعبة استراتيجية بخطوات، لا لعبة ردّ فعل. الفرق
/// بين حركة كل ثانية وكل ثلاث ثوانٍ غير محسوس للاعب، بينما الفرق في
/// الاستهلاك ستّون إلى سبعين في المئة. **ومن أراد لاحقاً تسريع البوت فليعلم
/// أن كل نقص 100ms يكلّف طلبات.**
///
/// **والاختيار هنا مضبوط على القياس لا على الحدس:** بهذه القيم يهبط استهلاك
/// اللعبة من 108,574 إلى ~35,000 طلب/يوم، فيبقى المشروع كله (~38,000) داخل
/// الحدّ المجاني (100,000) بهامش يقارب 2.5 ضعف — أي أن اللاعب لا يحتاج ترقية
/// لمجرد اللعب اليومي.
const BOT_ACTION_FASTEST_NORMAL_MS = 3200;
const BOT_ACTION_SPREAD_NORMAL_MS = 2000;
const BOT_ACTION_FASTEST_HARD_MS = 1900;
const BOT_ACTION_SPREAD_HARD_MS = 1400;

/// هل تنتهي فترة التحصين لهذا اللاعب في هذه اللحظة؟
///
/// **ودالة نقيّة** لتُقاس باختبار بلا انتظار زمن حقيقي، ولأن القرار يُستعمل في
/// موضعين (منع الاشتباك، ومنع الهجوم البعيد) فيجب أن يكون مصدراً واحداً.
function immunityActive(player, at = Date.now()) {
  const until = player?.immuneUntil;
  if (typeof until !== "number") return false;
  return at < until;
}

/// هل الهارب مختفٍ في هذه اللحظة؟
///
/// **دالة نقيّة** مثل `immunityActive`، ولنفس السبب: القرار يُتخذ في موضعين
/// (استهداف البوت الحارس، وتصريح الاختفاء في اللقطات) ويُقاس في اختبار بلا
/// انتظار زمن حقيقي. وهي تقرأ `cards.invisibilityUntil` لأن الاختفاء بطاقة
/// لا حالة مباراة.
function isHiddenRunner(player, at = Date.now()) {
  const until = player?.cards?.invisibilityUntil;
  if (typeof until !== "number") return false;
  return at < until;
}


function phaseGuardianHealth(phase, runnerCount) {
  if (phase === 5) return 12;
  if (phase === 4) return 12;
  if (runnerCount <= 1) {
    const solo = { 1: 5, 2: 8, 3: 10 };
    return solo[phase] || 12;
  }
  const teamMultiplier = { 1: 3, 2: 4, 3: 5 };
  return runnerCount * (teamMultiplier[phase] || 3);
}

function phaseRunnerHealth(phase) {
  return PHASES[phase]?.runnerDeathHits || 3;
}

const INITIAL_SPAWN_CONFIG = {
  guardian: { region: "center", distance: 25, direction: "forward" },
  runners: [
    { region: "north", distance: 0, direction: "forward" },
    { region: "south", distance: 10, direction: "forward" },
    { region: "east", distance: 20, direction: "forward" },
    // **الفتحة الرابعة غير قابلة للوصول اليوم، وهي باقية عمداً.** سقف الأعضاء
    // النشطين أربعة (حارس + ثلاثة هاربين)، فالهارب الرابع في `RULES.ar.md` §2
    // لا يمكن أن يوجد. وحذفها كان سيُخفي الفرق بين «لا يمكن» و«لم يُكتب»،
    // وإبقاؤها يجعل رفع السقف مستقبلاً بلا تعديل هنا.
    { region: "west", distance: 30, direction: "forward" },
  ],
};

/// **موقع هبوط هارب بعينه — بترتيب قائمة المالك لا بترتيب القفز.**
///
/// كان التعيين `jumpedRunnerIds.length % 4`، أي أن **من يقفز أولاً يأخذ
/// الشمال**، وهو سباق لا تذكره القواعد: `RULES.ar.md` §2 تقول «الهارب الأول
/// ... الشمالية عند المتر 0» و«الثاني ... الجنوبية» — أي ترتيب **الأفراد** لا
/// ترتيب أفعالهم. فصار الترتيب هو ما أرسله مالك الغرفة في `runnerIds`.
///
/// **والأثر العملي:** موقع كل هارب صار معلوماً قبل المباراة لا محسوباً بعدها،
/// وهو ما يحتاجه لاعب كفيف يخطّط مساره بالسمع.
///
/// **والسقوط إلى عدد القفزات مقصود:** حالة محفوظة قديمة (إنزال جرى قبل هذا
/// التغيير) لا تحمل `runnerOrder`، فبدل أن يأخذ الجميع الفتحة صفر (موقع
/// واحد للجميع، وهو أسوأ من العطل الأصلي) يعود السلوك السابق.
function spawnForRunner(planeDrop, userId) {
  const order = Array.isArray(planeDrop.runnerOrder) ? planeDrop.runnerOrder : [];
  const listed = order.indexOf(userId);
  const slot = listed >= 0 ? listed : planeDrop.jumpedRunnerIds.length;
  return INITIAL_SPAWN_CONFIG.runners[slot % INITIAL_SPAWN_CONFIG.runners.length];
}

function now() {
  return Date.now();
}

function randomIndex(length) {
  const values = new Uint32Array(1);
  crypto.getRandomValues(values);
  return values[0] % length;
}

function publicDarkIslandBot(bot) {
  return publicBot(bot);
}

function botAsPlayer(bot) {
  return {
    userId: bot.id,
    role: 'pending',
    displayName: bot.displayName,
    isBot: true,
    botLocale: bot.locale,
    botDifficulty: bot.difficulty,
    region: null,
    distance: null,
    // **حالة سلّم الاقتراب: حقلان لا حقل.**
    //
    // **والحقلان يسكنان كائن اللاعب داخل `this.game`** — وهو ما يُحفظ في
    // `storage.put("game", …)`. فوضعُهما هنا لا في متغيّر داخل الكائن هو ما
    // يجعلهما ينجوان من الإسبات: الكائن يُخرَج من الذاكرة بين الحركات، ولو
    // كان النطاق في متغيّر عادي لَنُسي فتُعلَن النطاقات نفسها من جديد بعد كل
    // استيقاظ — أي تحذير يُكرَّر بلا سبب.
    //
    // - `proximityBand`: آخر نطاق أُعلن (١٠ · ٨ · ٥ · أو `null` خارج السلّم).
    // - `proximityRetreatAnnounced`: هل أُعلن الابتعاد منذ آخر اقتراب؟ وهذا
    //   الحقل هو الذي يجعل الابتعاد **مرة واحدة** لا مرة لكل نطاق يجتازه
    //   الحارس: ٥ ← ٨ ← ١٠ ← خارج السلّم ثلاث تغيّرات، وإعلانٌ واحد.
    proximityBand: null,
    proximityRetreatAnnounced: false,
    direction: null,
    health: null,
    cards: null,
    connected: true,
    lastRequestId: null,
    lastAttackAt: null,
  };
}

function isBotPlayer(player) {
  return player?.isBot === true;
}

function phaseCards(phase, runnerCount, role) {
  if (role === "guardian") {
    const cards = {
      1: { count: Math.max(3, runnerCount * 3), damage: 1 },
      2: { count: Math.max(4, runnerCount * 4), damage: 1 },
      3: { count: Math.max(6, runnerCount * 5), damage: 1 },
      4: { count: Math.max(6, runnerCount * 6), damage: 1 },
      5: { count: 6, damage: 2 },
    };
    return cards[phase] || { count: 6, damage: 2 };
  }
  if (phase === 5) {
    return { count: 6, damage: 2 };
  }
  if (phase === 4) {
    return { count: 6, damage: 2 };
  }
  if (runnerCount <= 1) {
    const cards = {
      1: { count: 5, damage: 1 },
      2: { count: 4, damage: 2 },
      3: { count: 5, damage: 2 },
    };
    return cards[phase] || { count: 5, damage: 1 };
  }
  const teamCards = {
    1: { count: 3, damage: 1 },
    2: { count: 4, damage: 1 },
    3: { count: 5, damage: 1 },
  };
  return teamCards[phase] || { count: 3, damage: 1 };
}

function makeCards(phase, runnerCount, role) {
  const spec = phaseCards(phase, runnerCount, role);
  return {
    attack: spec.count,
    attackDamage: spec.damage,
    rescue: role === "runner" && phase < 4 && runnerCount > 1 ? 2 : 0,
    speed: role === "runner" || role === "guardian" ? 1 : 0,
    // **وبطاقة الاختفاء للهارب من المرحلة الرابعة وحدها.**
    //
    // كان الشرط `phase >= 4 || runnerCount <= 1`، أي أن الهارب **الوحيد**
    // يُمنح اختفاءً في المراحل ١-٣. وهو مخالف لـ`RULES.ar.md` §7 نصّاً:
    // «يملك الهارب بطاقة اختفاء واحدة في المرحلة الرابعة وواحدة في المرحلة
    // الخامسة، **ولا يملكها في المراحل الأولى والثانية والثالثة**». ولا يستثني
    // النصّ هارباً وحيداً، ولا يجعل العدد بديلاً عن المرحلة.
    //
    // **والأثر قبل الإصلاح كان تناقضاً مرئياً للمراجع ومسموعاً للاعب:** الخادم
    // يضع في يد الهارب الوحيد بطاقةً يرفض استعمالها هو نفسه (`useInvisibility`
    // شرطها `phase >= 4`)، والواجهة تلمّح له بها (`panel_rules`)، فيسمع
    // «اسحب للإخفاء» ثم `card_not_available`. فالبطاقة كانت موجودة في اللقطة
    // وممنوعة في التنفيذ — أي أن اللعبة تعِد بما تنقضه.
    invisibility: role === "guardian" || (role === "runner" && phase >= 4) ? 1 : 0,
    speedUntil: null,
    invisibilityUntil: null,
  };
}

function initialState() {
  return {
    phase: 1,
    started: false,
    winnerId: null,
    guardianId: null,
    players: {},
    botParticipants: [],
    bannedBotIds: [],
    bannedBots: [],
    botActionAt: null,
    attackLock: null,
    encounterClaim: null,
    planeDrop: null,
    airdrop: null,
    airdropSpawnAt: null,
    sequence: 0,
    // ── الإيقاف المؤقت (قرار المالك: «مثل بقية الألعاب بالضبط») ──────────
    //
    // **`paused` وحدها لا تكفي.** كل مهل هذه اللعبة ساعاتُ جدار لا عدّادات
    // متوقفة: مهلة إنزال الطائرة (`planeDrop.endsAt`)، وموعد البوتات
    // (`botActionAt`)، وقفل الهجوم (`attackLock.until`)، وموعد الضربة في
    // الاشتباك (`attackLock.nextStrikeAt`)، وموعد صندوق الإمداد
    // (`airdropSpawnAt` · `airdrop.endsAt`)، ومدّة السرعة والاختفاء
    // (`cards.speedUntil` · `cards.invisibilityUntil`).
    //
    // فلو أوقفنا الإنذار وحده لَبقي الزمن يمشي: عند الاستئناف صارت كل المواعيد
    // في الماضي، فيُقصى كل من لم يقفز **دفعةً واحدة**، وتنتهي التأثيرات
    // **فوراً**، ويُطلَق صندوق الإمداد في اللحظة نفسها. وهذا ليس إيقافاً بل
    // تأجيل انفجار. فالإيقاف **يُزحزح المواعيد** بمقدار ما دام، و`pausedAt`
    // هو المرجع الذي يُقاس به المقدار.
    paused: false,
    pausedAt: null,
    updatedAt: now(),
  };
}

export class DarkIslandMatchObject {
  constructor(state, env) {
    this.state = state;
    this.env = env;
    this.clients = new Map();
    this.game = initialState();
    this.messageQueue = Promise.resolve();
    this._lastArmedAlarmAt = 0;
    this.ready = this.state.blockConcurrencyWhile(async () => {
      const stored = await this.state.storage.get("game");
      if (stored) {
        this.game = {
          ...initialState(),
          ...stored,
          botParticipants: Array.isArray(stored.botParticipants) ? stored.botParticipants : [],
          bannedBotIds: Array.isArray(stored.bannedBotIds) ? stored.bannedBotIds : [],
          bannedBots: Array.isArray(stored.bannedBots) ? stored.bannedBots : [],
          planeDrop: stored.planeDrop || null,
          airdrop: stored.airdrop || null,
          airdropSpawnAt: stored.airdropSpawnAt || null,
        };
      }
      this.hydrateClientsFromHibernation();
    });
  }

  saveSocketAttachment(socket, info) {
    if (!info || typeof socket?.serializeAttachment !== "function") return;
    try {
      socket.serializeAttachment({
        userId: info.userId ?? info.authenticatedUid ?? null,
        authenticatedUid: info.authenticatedUid ?? null,
        isOwner: Boolean(info.isOwner),
        canManageGame: Boolean(info.canManageGame),
        roomId: info.roomId || "",
      });
    } catch (_) {}
  }

  hydrateClientsFromHibernation() {
    if (typeof this.state?.getWebSockets !== "function") return;
    for (const socket of this.state.getWebSockets()) {
      if (this.clients.has(socket) || typeof socket.deserializeAttachment !== "function") {
        continue;
      }
      const attachment = socket.deserializeAttachment();
      if (attachment && typeof attachment === "object") {
        this.clients.set(socket, { ...attachment });
      }
    }
  }

  /// هل المباراة **جارية الآن**؟ أي بدأت ولم يُعلَن فائز بعد.
  ///
  /// **ولماذا لا تُستعمل `started` وحدها؟** لأنها تُضبط `true` عند أول بدء
  /// (`startMatch`) ولا تُعاد إلى `false` في أي موضع من هذا الملف، فهي حالة
  /// **نهائية** لا حالة راهنة. فاستعمالها بوّابةً يعني أن كل ما يُشترط بـ
  /// «لا مباراة جارية» يبقى مرفوضاً إلى الأبد بعد إعلان الفائز: لا مباراة
  /// ثانية (`game_already_started`)، ولا انضمام، ولا إضافة بوت، ولا طرد بوت.
  /// وهذا بالضبط ما أُبلغ عنه: «بعد انتهاء المباراة الأولى لا تبدأ الثانية».
  ///
  /// والحقيقة الفعلية شرطان: `started && !winnerId`. وهو **مسند واحد**
  /// يُقرأ منه كل موضع، فلا يخالف موضعٌ موضعاً آخر.
  isLive() {
    return this.game.started === true && !this.game.winnerId;
  }

  async fetch(request) {
    await this.ready;
    if ((request.headers.get("Upgrade") || "").toLowerCase() !== "websocket") {
      // **إشعار داخلي من `RoomPresenceObject` وحده.** مسارات العميل العامة
      // تُعيد بناء الترويسات، والطلب غير المرفوع بـ`Upgrade` لا يصل إلى
      // الكائن من خارج العامل.
      if (request.headers.get("x-gameplanet-internal") === "room-presence") {
        const removedUid = request.headers.get("x-gameplanet-user-id") || "";
        if (!removedUid) return new Response("Missing user", { status: 400 });
        const reason = request.headers.get("x-gameplanet-removal-reason") || "";
        await this.enqueueTask(() =>
          this.applyMemberRemoval(removedUid, {
            voluntaryLeave: reason === "voluntary_leave",
          }),
        );
        return new Response("ok");
      }
      return new Response("WebSocket upgrade required", { status: 426 });
    }
    const authenticatedUid = request.headers.get("x-gameplanet-authenticated-uid");
    if (!authenticatedUid) return new Response("Authenticated UID required", { status: 401 });
    const isOwner = request.headers.get("x-gameplanet-is-owner") === "true";
    const canManageGame = isOwner || request.headers.get("x-gameplanet-can-manage-game") === "true";
    // **معرّف الغرفة يُحفظ مع الاتصال لأنه شرط قراءة الصلاحية من المصدر.**
    // كان هذا الملف **الوحيد** بين كائنات الألعاب الخمس الذي لا يعرف غرفته:
    // لا ذكر لـ`roomId` فيه أصلاً، فحُفظت الصلاحية من الترويسة إلى الأبد ولم
    // يكن ممكناً تصحيحها. وبلا هذا المعرّف لا يمكن سؤال Firestore عند الشكّ.
    const roomId = request.headers.get("x-gameplanet-room-id") || "";
    const pair = new WebSocketPair();
    const client = pair[0];
    const server = pair[1];
    const connectionInfo = {
      userId: authenticatedUid,
      authenticatedUid,
      isOwner,
      canManageGame,
      roomId,
    };
    if (typeof this.state?.acceptWebSocket === "function") {
      this.state.acceptWebSocket(server);
      this.saveSocketAttachment(server, connectionInfo);
    } else {
      server.accept();
      server.addEventListener("message", (event) => {
        this.handleMessage(server, event.data).catch((error) => {
          console.error("dark_island_message_failed", error?.stack || error);
          this.sendError(server, "internal_error", "internal_error");
        });
      });
      server.addEventListener("close", () => {
        this.removeClient(server);
      });
    }
    this.clients.set(server, connectionInfo);
    return new Response(null, { status: 101, webSocket: client });
  }

  async webSocketMessage(socket, data) {
    await this.ready;
    this.hydrateClientsFromHibernation();
    try {
      await this.handleMessage(socket, data);
    } catch (error) {
      console.error("dark_island_message_failed", error?.stack || error);
      this.sendError(socket, "internal_error", "internal_error");
    }
  }

  webSocketClose(socket) {
    const task = this.ready
      .then(() => {
        this.hydrateClientsFromHibernation();
        return this.removeClient(socket);
      })
      .catch((error) => console.error("dark_island_close_failed", error?.stack || error));
    if (typeof this.state?.waitUntil === "function") {
      this.state.waitUntil(task);
    }
    return task;
  }

  webSocketError(socket) {
    return this.webSocketClose(socket);
  }

  /// **هل هذا الاتصال مديرٌ للمباراة؟ — والحكم يُقرأ من المصدر دائماً.**
  ///
  /// **العطل الذي يُصلحه هذا:** الصلاحية كانت تُحفظ من ترويسة WebSocket لحظة
  /// فتح الاتصال ولا تُقرأ بعدها. فمنح «إدارة المباريات» لا يصل حتى يُعاد فتح
  /// التطبيق، وسحبها لا يصل أبداً — أي أن التفويض غير قابل للتغيير عملياً.
  ///
  /// **وكانت القراءة تقع عند الرفض وحده**، وهو ما يترك السحب بلا أثر: القيمة
  /// القديمة `true` تُصدَّق فتُكمل. والمنح يُشتكى منه لأنه يُنتج رفضاً ظاهراً،
  /// أما السحب فيُنتج سماحاً لا يشتكي منه أحد. فصارت القراءة في كل فحص،
  /// محمية بذاكرة خمس ثوانٍ داخل `refreshGamePermissions`.
  async isCallerManager(connection) {
    if (!connection) return false;
    // الشرط الأصلي كما هو: لا يُعتمد على `userId` بعد أن غيّره العميل بنفسه
    // (يُضبط في `join`)، بل على الهوية الموثَّقة التي جاءت من العامل.
    if (connection.userId !== connection.authenticatedUid) return false;
    if (!connection.roomId) {
      return Boolean(connection.isOwner || connection.canManageGame);
    }
    const refreshed = await refreshGamePermissions(this.env, {
      uid: connection.userId,
      roomId: connection.roomId,
    });
    // فشل القراءة ليس رفضاً ولا سماحاً: يبقى الحكم المخزَّن كما هو.
    if (!refreshed) return Boolean(connection.isOwner || connection.canManageGame);
    // **ويُحدَّث الاتصال في مكانه — بالمنح وبالسحب معاً.** لأن `startMatch`
    // يفحص `canManageGame` بعده مباشرة، ولو لم يُكتب هنا لبقي الحكم القديم.
    connection.isOwner = refreshed.isOwner === true;
    connection.canManageGame = refreshed.canManageGame === true;
    this.saveSocketAttachmentForConnection(connection);
    return connection.isOwner || connection.canManageGame;
  }

  saveSocketAttachmentForConnection(connection) {
    for (const [sock, info] of this.clients) {
      if (info === connection) {
        this.saveSocketAttachment(sock, info);
      }
    }
  }

  /// **هل هذا الاتصال مالك الغرفة؟ — لا مديرها.**
  ///
  /// أوامر البوتات (`addBot`/`removeBot`/`unbanBot`) واستبدال اللاعبين ليست
  /// «تشغيل مباراة» بل **تغيير تشكيل الغرفة**. وكان مدير المباريات يستطيع
  /// إدخال بوتات وطردها وحظرها واستبدال لاعبين — أي أن تفويضاً محدوداً صار
  /// ملكية كاملة على من يلعب. والقصر على المالك هو ما يجعل التفويض تفويضاً.
  async isCallerOwner(connection) {
    if (!connection) return false;
    if (connection.userId !== connection.authenticatedUid) return false;
    if (!connection.roomId) return Boolean(connection.isOwner);
    const refreshed = await refreshGamePermissions(this.env, {
      uid: connection.userId,
      roomId: connection.roomId,
    });
    if (!refreshed) return Boolean(connection.isOwner);
    connection.isOwner = refreshed.isOwner === true;
    connection.canManageGame = refreshed.canManageGame === true;
    this.saveSocketAttachmentForConnection(connection);
    return connection.isOwner;
  }

  enqueueTask(fn) {
    const task = this.messageQueue.then(fn);
    this.messageQueue = task.catch(() => {});
    return task;
  }

  handleMessage(socket, raw) {
    return this.enqueueTask(() => this._handleMessage(socket, raw));
  }

  async _handleMessage(socket, raw) {
    let message;
    try {
      message = JSON.parse(raw);
    } catch {
      return this.sendError(socket, "invalid_json", "invalid_json");
    }
    if (!message || typeof message.type !== "string") {
      return this.sendError(socket, "unknown_message", "unknown_message");
    }
    const payload = message.payload || {};
    // ── حارس الإيقاف المؤقت: موضع واحد لا خمسة ────────────────────────────
    //
    // الأوامر التي **تُحرّك العالم** تُرفض كلها من هنا، فلا يُنسى مسار جديد عند
    // إضافة أمر سادس. **والبحث بالاسم هنا مقصود** خلافاً لقاعدة «امسح بالشكل
    // لا بالاسم»: تلك القاعدة للبحث عن عطل مجهول الموضع، وهذا **حارس** يجب أن
    // يسمّي ما يحرسه صراحةً — وإلا صار غامضاً يُسقط ما لا يقصد إسقاطه.
    //
    // **وما ليس في القائمة يبقى ممكناً، وهو مقصود:**
    //   · `join` — انضمام عضو أثناء استراحة مشروع.
    //   · الأوامر الثلاثة — وإلا صار الإيقاف **قفلاً بلا مفتاح**.
    //   · `query_*` — فهي **قراءة** لا كتابة، والموقوف يحتاج أن يعرف أين الحارسة.
    //
    // **ويردّ سبباً مسموعاً لا صمتاً:** الصمت يُظنّ عطلاً فيُعاد الإيماءة،
    // والسبب الحقيقي أن المالك أوقف المباراة — وهي معلومة يحتاجها اللاعب.
    if (this.game.paused && [
      "move",
      "turn",
      "use_card",
      "jump_from_plane",
      "claim_encounter",
      "claim_airdrop",
    ].includes(message.type)) {
      return this.sendError(socket, "match_paused", "match_paused");
    }
    switch (message.type) {
      case "join": return this.join(socket, payload);
      case "start": return this.startMatch(socket, payload);
      case "adopt_local_match":
      case "adoptLocalMatch": return this.adoptLocalMatch(socket, payload);
      // ── أوامر المالك على المباراة الجارية ──────────────────────────────
      //
      // **وبالأسماء نفسها في حجر ورقة مقص** (`stop_game` · `pause_game` ·
      // `resume_game`)، لأن الغرفة المشتركة تعرض الزرّ من عقد واحد لكل
      // الألعاب (`ImportedGameLiveCommand`). فاختلافُ الاسم هنا يعني زرّاً
      // يعمل في لعبة ويصمت في أخرى — وهو ما أُبلغ عنه نصّاً: «عندما نبدأ
      // المباراة لا يمكننا إيقافها في جزيرة الظلام».
      case "stop_game": return this.stopGame(socket);
      case "pause_game": return this.pauseGame(socket);
      case "resume_game": return this.resumeGame(socket);
      case "add_bot":
      case "addBot": return this.addBot(socket, payload);
      case "kick_bot":
      case "kickBot": return this.removeBot(socket, payload, false);
      case "ban_bot":
      case "banBot": return this.removeBot(socket, payload, true);
      case "unban_bot":
      case "unbanBot": return this.unbanBot(socket, payload);
      case "replace_player":
      case "replacePlayer": return this.replacePlayer(socket, payload);
      case "remove_player":
      case "removePlayer": return this.removePlayer(socket, payload);
      case "transfer_ownership":
      case "transferOwnership": return this.transferOwnership(socket, payload);
      case "set_spectator":
      case "setSpectator": return this.setSpectator(socket, payload);
      case "move": return this.move(socket, payload, message.requestId);
      case "turn": return this.turnPlayer(socket, payload, message.requestId);
      case "use_card": return this.useCard(socket, payload, message.requestId);
      case "query_guardian": return this.queryGuardian(socket);
      case "query_runners": return this.queryRunners(socket);
      case "query_effect_time": return this.queryEffectTime(socket, payload);
      case "claim_encounter": return this.claimEncounter(socket, message.requestId);
      case "claim_airdrop": return this.claimAirdrop(socket, payload, message.requestId);
      case "jump_from_plane": return this.jumpFromPlane(socket);
      default: return this.sendError(socket, "unknown_message", "unknown_message");
    }
  }

  activeParticipantCount() {
    const botIds = new Set((this.game.botParticipants || []).map((bot) => bot.id));
    const activeHumans = Object.values(this.game.players).filter(
      (player) => !isBotPlayer(player) && !botIds.has(player.userId) && player.role !== "spectator",
    ).length;
    return activeHumans + botIds.size;
  }

  async join(socket, payload) {
    const connection = this.clients.get(socket);
    if (!connection || payload.userId !== connection.authenticatedUid) return this.sendError(socket, "identity_mismatch", "identity_mismatch");
    if (typeof payload.userId !== "string" || !payload.userId.trim() || !["pending", "spectator"].includes(payload.role)) {
      return this.sendError(socket, "invalid_join", "invalid_join");
    }
    // **ولا يُرفض الانضمام لأن مباراة انتهت.** كان هنا
    // `if (this.game.winnerId) return match_finished`، فمن انقطع عند لحظة
    // إعلان الفائز لا يستطيع العودة إلى غرفته، ولا يدخل عضو جديد إلى غرفة
    // ستبدأ مباراتها الثانية. والحالتان مشروعتان لأن الغرفة أطول عمراً من
    // المباراة. والبوّابة الصحيحة هي `isLive` وحدها (أدنى)، وهي التي تمنع
    // الدخول **أثناء** مباراة جارية.
    const existing = this.game.players[payload.userId];
    const duplicateSocket = [...this.clients.entries()].some(([client, info]) => client !== socket && info.userId === payload.userId);
    if (existing && duplicateSocket) return this.sendError(socket, "duplicate_join", "duplicate_join");
    if (existing && payload.role !== "pending" && existing.role !== payload.role) return this.sendError(socket, "role_locked", "role_locked");
    if (existing) {
      existing.connected = true;
      const conn = this.clients.get(socket);
      conn.userId = payload.userId;
      this.saveSocketAttachment(socket, conn);
      // **والعائد يستقبل لقطته كاملةً في النداء نفسه.**
      // `saveAndBroadcast` تبثّ الحدث **وكل اللقطات** (`broadcastSnapshots`)،
      // والمقبس الجديد مسجَّل في `this.clients` قبل رسالة `join`، فهو داخل
      // البثّ. ولذلك لا يُرسَل هنا شيء ثانٍ: نسخة إضافية تعني `setState`
      // مزدوجاً على العميل، وبناء لقطة مرّتين في مسار حساس للتوقيت.
      return this.saveAndBroadcast("member_reconnected", { userId: payload.userId, role: existing.role });
    }
    // `isLive` لا `started`: منع الدخول كلاعب يخصّ **مباراة جارية**، لا مباراة
    // انتهت (`started` تبقى `true` بعد الفوز، فكانت تمنع الدخول إلى الأبد).
    if (this.isLive() && payload.role !== "spectator") return this.sendError(socket, "game_already_started", "game_already_started");
    if (!this.game.players[payload.userId] && payload.role === "pending" && this.activeParticipantCount() >= 4) {
      return this.sendError(socket, "room_full", "room_full");
    }
    this.game.players[payload.userId] = {
      userId: payload.userId,
      role: payload.role,
      region: payload.role === "spectator" ? null : "north",
      distance: payload.role === "spectator" ? null : 0,
      direction: payload.role === "spectator" ? null : "forward",
      // **وسلّم الاقتراب يبدأ صفراً عند كل دخول.**
      //
      // **وهذا الموضع هو الثاني الذي يُبنى فيه كائن لاعب** (الأول
      // `botAsPlayer`)، ونسيانُه هنا كان سيُنتج تفاوتاً لا عطلاً صارخاً: اللاعب
      // البشري بلا `proximityBand` يُقارَن في `proximityNoticeFor` بـ`undefined`
      // لا بـ`null`، و`undefined === null` غير صحيحة، فيُعلن نطاقه عند **أول
      // فحص** ولو كان الحارس في الطرف الآخر من الجزيرة. والقياس هو ما يكشف هذا
      // لا القراءة: `undefined` تمرّ من الفحوص كلها بلا خطأ.
      proximityBand: null,
      proximityRetreatAnnounced: false,
      health: null,
      cards: null,
      connected: true,
      lastRequestId: null,
      lastAttackAt: null,
    };
    const conn = this.clients.get(socket);
    conn.userId = payload.userId;
    this.saveSocketAttachment(socket, conn);
    await this.saveAndBroadcast("member_joined", { userId: payload.userId, role: payload.role });
  }

  async replacePlayer(socket, payload) {
    const connection = this.clients.get(socket);
    if (!(await this.isCallerOwner(connection))) {
      return this.sendError(socket, "owner_required", "owner_required");
    }
    const outgoingId = typeof payload.outgoingPlayerId === "string" ? payload.outgoingPlayerId : "";
    const incomingId = typeof payload.incomingPlayerId === "string" ? payload.incomingPlayerId : "";
    const incomingName = typeof payload.incomingPlayerName === "string"
      ? payload.incomingPlayerName.trim().slice(0, 80)
      : "";
    const outgoing = this.game.players[outgoingId];
    const incoming = this.game.players[incomingId];
    const incomingConnection = [...this.clients.values()].find(
      (entry) => entry.userId === incomingId && entry.authenticatedUid === incomingId,
    );
    if (!this.isLive() || !outgoing || !isBotPlayer(outgoing) ||
        outgoing.health === null || outgoing.health <= 0 ||
        !["guardian", "runner"].includes(outgoing.role) ||
        !incoming || incoming.role !== "spectator" || !incomingConnection ||
        !incomingName || outgoingId === incomingId) {
      return this.sendError(socket, "replacement_not_eligible", "replacement_not_eligible");
    }
    const replacement = {
      ...outgoing,
      userId: incomingId,
      displayName: incomingName,
      isBot: false,
      connected: true,
      role: outgoing.role,
    };
    delete replacement.botLocale;
    delete replacement.botDifficulty;
    this.game.players[incomingId] = replacement;
    delete this.game.players[outgoingId];
    this.game.botParticipants = this.game.botParticipants.filter((bot) => bot.id !== outgoingId);
    if (this.game.guardianId === outgoingId) this.game.guardianId = incomingId;
    if (this.game.finalistId === outgoingId) this.game.finalistId = incomingId;
    if (this.game.attackLock?.engagedRunnerId === outgoingId) {
      this.game.attackLock.engagedRunnerId = incomingId;
    }
    if (this.game.attackLock?.userId === outgoingId) {
      this.game.attackLock.userId = incomingId;
    }
    if (this.game.encounterClaim?.userId === outgoingId) {
      this.game.encounterClaim.userId = incomingId;
    }
    if (this.game.airdrop?.claimedBy === outgoingId) {
      this.game.airdrop.claimedBy = incomingId;
    }
    if (this.game.planeDrop) {
      if (Array.isArray(this.game.planeDrop.jumpedRunnerIds)) {
        this.game.planeDrop.jumpedRunnerIds = this.game.planeDrop.jumpedRunnerIds.map(
          (id) => (id === outgoingId ? incomingId : id),
        );
      }
      if (Array.isArray(this.game.planeDrop.runnerOrder)) {
        this.game.planeDrop.runnerOrder = this.game.planeDrop.runnerOrder.map(
          (id) => (id === outgoingId ? incomingId : id),
        );
      }
    }
    await this.saveAndBroadcast("player_replaced", {
      outgoingPlayerId: outgoingId,
      incomingPlayerId: incomingId,
      incomingPlayerName: incomingName,
      role: outgoing.role,
    });
  }

  async addBot(socket, payload) {
    const connection = this.clients.get(socket);
    if (!(await this.isCallerOwner(connection))) {
      return this.sendError(socket, "owner_required", "owner_required");
    }
    // `isLive` لا `started`: إضافة بوت تخصّ «أثناء مباراة جارية»، أما بين
    // مباراتين فهي مشروعة (وهي لازمة لقرار المالك: البوتات تبقى بين المباريات).
    if (this.isLive()) return this.sendError(socket, "cannot_add_bot_during_match", "cannot_add_bot_during_match");
    const bots = Array.isArray(this.game.botParticipants) ? this.game.botParticipants : [];
    if (this.activeParticipantCount() >= 4) return this.sendError(socket, "maximum_players_reached", "maximum_players_reached");
    const difficulty = payload.difficulty === "hard" ? "hard" : "normal";
    const picked = chooseRandomBot(
      payload.languageCode,
      [...this.game.bannedBotIds, ...bots.map((entry) => entry.id)],
      difficulty,
    );
    const bot = picked ? { ...picked, difficulty } : null;
    if (!bot) return this.sendError(socket, "no_available_bot", "no_available_bot");
    this.game.botParticipants = [...bots, bot];
    await this.saveAndBroadcast("botAdded", { bot: publicDarkIslandBot(bot) });
  }

  async removeBot(socket, payload, ban) {
    const connection = this.clients.get(socket);
    if (!(await this.isCallerOwner(connection))) {
      return this.sendError(socket, "owner_required", "owner_required");
    }
    if (this.isLive()) return this.sendError(socket, "cannot_remove_bot_during_match", "cannot_remove_bot_during_match");
    const botId = typeof payload.botId === "string" ? payload.botId : "";
    const bots = Array.isArray(this.game.botParticipants) ? this.game.botParticipants : [];
    const bot = bots.find((entry) => entry.id === botId);
    if (!bot) return this.sendError(socket, "bot_not_found", "bot_not_found");
    this.game.botParticipants = bots.filter((entry) => entry.id !== botId);
    // **ويُحذف البوت من `players` أيضاً.** `startMatch` تدمج البوتات في
    // `players` (سطر `for (const player of botPlayers)`)، فبعد مباراة أولى
    // يصبح البوت في **الاثنين**. وحذفه من `botParticipants` وحدها يتركه في
    // `players`، فيصير في `participants` ولا يرسله المالك في `requestedIds`
    // ⇒ فشل بدء المباراة الثانية بـ`invalid_start_setup` — عطل صامت يُنسب
    // إلى إعداد المالك لا إلى بقايا البوت.
    delete this.game.players[botId];
    if (ban && !this.game.bannedBotIds.includes(botId)) {
      this.game.bannedBotIds.push(botId);
      this.game.bannedBots.push(publicDarkIslandBot(bot));
    }
    await this.saveAndBroadcast(ban ? "botRoomBanned" : "botRemoved", {
      bot: publicDarkIslandBot(bot),
    });
  }

  async unbanBot(socket, payload) {
    const connection = this.clients.get(socket);
    if (!(await this.isCallerOwner(connection))) {
      return this.sendError(socket, "owner_required", "owner_required");
    }
    const botId = typeof payload.botId === "string" ? payload.botId : "";
    const banned = this.game.bannedBots.find((entry) => entry.id === botId);
    if (!banned) return this.sendError(socket, "bot_not_banned", "bot_not_banned");
    this.game.bannedBotIds = this.game.bannedBotIds.filter((id) => id !== botId);
    this.game.bannedBots = this.game.bannedBots.filter((entry) => entry.id !== botId);
    await this.saveAndBroadcast("botRoomUnbanned", { bot: publicDarkIslandBot(banned) });
  }

  /// **إزالة عضو من المباراة — رسالة `remove_player`.**
  ///
  /// تُرسَل من واجهة الغرفة عند الطرد أو الحظر، ومن `RoomPresenceObject` عند
  /// انقضاء مهلة الانقطاع. وكان هذا الملف **بلا معالج أصلاً**، فالمطرود يبقى
  /// في `players` ويُحسب في `participants` عند البدء فيفشل بـ
  /// `invalid_start_setup` — وهو عطل يُنسب إلى إعداد المالك لا إلى عضو غادر.
  async transferOwnership(socket, payload) {
    const connection = this.clients.get(socket);
    if (!(await this.isCallerOwner(connection))) {
      return this.sendError(socket, "owner_required", "owner_required");
    }
    const newOwnerId = typeof payload.newOwnerId === "string" ? payload.newOwnerId : "";
    if (!newOwnerId) return this.sendError(socket, "invalid_player", "invalid_player");
    // **كانت الرسالة تسقط في `unknown_message` بينما اللعبان الآخران يعالجانها.**
    // نقل الملكية في مستند الغرفة يتم عبر Firestore، وهنا يُحدَّث علم المالك
    // على الاتصالات الحية فوراً حتى لا تنتظر الصلاحيات الجديدة أول إعادة فحص
    // من `refreshGamePermissions`.
    for (const [sock, info] of this.clients) {
      info.isOwner = info.userId === newOwnerId;
      if (info.isOwner) info.canManageGame = true;
      this.saveSocketAttachment(sock, info);
    }
    await this.saveAndBroadcast("ownership_transferred", { newOwnerId });
  }
  async removePlayer(socket, payload) {
    const connection = this.clients.get(socket);
    const targetId = typeof payload.playerId === "string"
      ? payload.playerId.trim()
      : (typeof payload.userId === "string" ? payload.userId.trim() : "");
    if (!targetId) return this.sendError(socket, "invalid_player", "invalid_player");
    const isSelf = Boolean(connection?.userId && connection.userId === targetId);
    if (!isSelf && !(await this.isCallerOwner(connection))) {
      return this.sendError(socket, "owner_required", "owner_required");
    }
    const voluntaryLeave = isSelf && payload?.voluntaryLeave === true;
    await this.applyMemberRemoval(targetId, { voluntaryLeave });
  }

  /// **الإزالة الفعلية — مصدر واحد لأمر المالك وللإشعار الداخلي.**
  async applyMemberRemoval(targetId, { voluntaryLeave = false } = {}) {
    const player = this.game.players[targetId];
    const wasParticipant = Boolean(player) && player.role !== "spectator";
    const remainingActiveHumans = Object.values(this.game.players).filter(
      (entry) =>
        entry &&
        entry.userId !== targetId &&
        entry.role !== "spectator" &&
        !isBotPlayer(entry) &&
        (entry.health === null || entry.health > 0),
    );

    if (
      voluntaryLeave &&
      this.isLive() &&
      wasParticipant &&
      !isBotPlayer(player) &&
      (player.health === null || player.health > 0) &&
      remainingActiveHumans.length >= 1
    ) {
      const bots = Array.isArray(this.game.botParticipants)
        ? this.game.botParticipants
        : [];
      const picked = pickReplacementBot({
        languageCode:
          [...this.clients.values()].find((c) => c.languageCode)?.languageCode ||
          "ar",
        bannedIds: this.game.bannedBotIds || [],
        existingIds: [
          ...Object.keys(this.game.players || {}),
          ...bots.map((entry) => entry.id),
        ],
        preferredDifficulty: "normal",
      });
      if (picked) {
        const diff = picked.botDifficulty === "hard" ? "hard" : "normal";
        const bot = { ...picked, difficulty: diff, isAutoReplacement: true };
        const outgoingName = player.displayName || targetId;
        const replacement = {
          ...player,
          userId: bot.id,
          displayName: bot.displayName,
          isBot: true,
          botLocale: bot.locale,
          botDifficulty: diff,
          connected: true,
          isAutoReplacement: true,
        };
        this.game.players[bot.id] = replacement;
        delete this.game.players[targetId];
        this.game.botParticipants = [...bots, bot];

        if (this.game.guardianId === targetId) this.game.guardianId = bot.id;
        if (this.game.finalistId === targetId) this.game.finalistId = bot.id;
        if (this.game.attackLock?.engagedRunnerId === targetId) {
          this.game.attackLock.engagedRunnerId = bot.id;
        }
        if (this.game.attackLock?.userId === targetId) {
          this.game.attackLock.userId = bot.id;
        }
        if (this.game.encounterClaim?.userId === targetId) {
          this.game.encounterClaim.userId = bot.id;
        }
        if (this.game.airdrop?.claimedBy === targetId) {
          this.game.airdrop.claimedBy = bot.id;
        }
        if (this.game.planeDrop) {
          if (Array.isArray(this.game.planeDrop.jumpedRunnerIds)) {
            this.game.planeDrop.jumpedRunnerIds =
              this.game.planeDrop.jumpedRunnerIds.map((id) =>
                id === targetId ? bot.id : id,
              );
          }
          if (Array.isArray(this.game.planeDrop.runnerOrder)) {
            this.game.planeDrop.runnerOrder =
              this.game.planeDrop.runnerOrder.map((id) =>
                id === targetId ? bot.id : id,
              );
          }
        }
        if (!this.game.paused) {
          this.scheduleBotAction(true);
        }
        await this.saveAndBroadcast("playerReplaced", {
          outgoingPlayerId: targetId,
          outgoingPlayerName: outgoingName,
          incomingPlayerId: bot.id,
          incomingPlayerName: bot.displayName,
          role: player.role,
          bot: publicDarkIslandBot(bot),
          isAutoBot: true,
        });
        return;
      }
    }

    if (player) delete this.game.players[targetId];
    this.game.botParticipants = (this.game.botParticipants || [])
      .filter((bot) => bot.id !== targetId);
    if (wasParticipant && this.isLive()) {
      // **مباراة فيها مقعد لمن غادر ليست مباراة.** تُلغى كما يُلغيها المالك
      // ولا يُعلَن فائز كاذب — إعلان الفوز لمن لم يفز أسوأ من إلغاء المباراة.
      this._lastArmedAlarmAt = 0;
      await this.state.storage.deleteAlarm?.();
      this.preparePlayersForNewMatch(this.preservedSpectatorIds());
      this.game.started = false;
      this.game.winnerId = null;
      this.game.guardianId = null;
      this.game.finalistId = null;
      this.game.phase = 1;
      this.game.paused = false;
      this.game.pausedAt = null;
      this.game.planeDrop = null;
      this.game.airdrop = null;
      this.game.airdropSpawnAt = null;
      this.game.botActionAt = null;
      this.game.attackLock = null;
      this.game.encounterClaim = null;
      await this.saveAndBroadcast("game_stopped", {});
      return;
    }
    await this.saveAndBroadcast("member_removed", { userId: targetId });
  }

  preservedSpectatorIds() {
    return Object.values(this.game.players)
      .filter((p) => p.role === "spectator" && p.health === null)
      .map((p) => p.userId);
  }

  /// **وضع المتفرج — طلب العضو نفسه أو أمر المالك.**
  ///
  /// `setMemberSpectator` في العميل كانت تُنادى على السجل ولا تجد معالجاً
  /// هنا: فمن يُفعِّل وضع المتفرج بعد دخوله يبقى في `players` كلاعب، ومن
  /// يدخل متفرجاً ثم يلغي الوضع **لا يُنشأ له لاعب أصلاً** فيستحيل أن يُختار
  /// في `startMatch`.
  async setSpectator(socket, payload) {
    const connection = this.clients.get(socket);
    if (!connection || !connection.userId) {
      return this.sendError(socket, "not_joined", "not_joined");
    }
    const requestedId = typeof payload.playerId === "string" && payload.playerId.trim()
      ? payload.playerId.trim()
      : (typeof payload.userId === "string" && payload.userId.trim()
        ? payload.userId.trim()
        : connection.userId);
    const wantsSpectator = payload.spectator === true || payload.isSpectator === true;
    // غير المالك لا يغيّر إلا نفسه.
    if (requestedId !== connection.userId && !(await this.isCallerOwner(connection))) {
      return this.sendError(socket, "owner_required", "owner_required");
    }
    // **وتغيير الدور أثناء مباراة جارية ممنوع:** اللاعب الحالي قد يكون حارساً
    // أو هارباً، ونقله إلى المتفرجين يترك المباراة بلا طرف. والإيقاف ثم
    // التغيير ثم البدء هو المسار المشروع.
    if (this.isLive()) {
      return this.sendError(socket, "match_in_progress", "match_in_progress");
    }
    const existing = this.game.players[requestedId];
    if (wantsSpectator) {
      if (existing) {
        existing.role = "spectator";
        existing.region = null;
        existing.distance = null;
        existing.direction = null;
        existing.health = null;
        existing.cards = null;
      }
    } else if (!existing) {
      if (this.activeParticipantCount() >= 4) {
        return this.sendError(socket, "room_full", "room_full");
      }
      // **ونفس شكل كائن `join` بالضبط** — بما فيه `proximityBand` و
      // `proximityRetreatAnnounced`، لأن `undefined` تمرّ من فحص النطاق
      // فتُعلن النطاق عند أول خطوة (انظر تعليق `join`).
      this.game.players[requestedId] = {
        userId: requestedId,
        role: "pending",
        region: "north",
        distance: 0,
        direction: "forward",
        proximityBand: null,
        proximityRetreatAnnounced: false,
        health: null,
        cards: null,
        connected: true,
        lastRequestId: null,
        lastAttackAt: null,
      };
    } else {
      if (existing.role === "spectator" && this.activeParticipantCount() >= 4) {
        return this.sendError(socket, "room_full", "room_full");
      }
      existing.role = "pending";
      existing.region = "north";
      existing.distance = 0;
      existing.direction = "forward";
    }
    await this.saveAndBroadcast("member_spectator_changed", {
      userId: requestedId,
      role: wantsSpectator ? "spectator" : "pending",
    });
  }

  /// **يُعيد اللاعبين إلى ما كانوا عليه قبل مباراة** — يُنادى عند بدء مباراة
  /// بعد انتهاء سابقتها، **قبل** فحص الإعداد لا بعده.
  ///
  /// **ولماذا قبل الفحص؟** لأن الفحص أدناه يشترط أن يكون الحارس والهاربون
  /// `pending`، وأن يكون المتفرّجون `spectator`. وبعد مباراة صارت الأدوار
  /// `guardian`/`runner`، ومن أُقصى صار `spectator` (وهو ليس متفرّجاً حقيقياً
  /// بل مُقصى). فبلا هذا التصفير ترفض المباراة الثانية دائماً بـ
  /// `invalid_start_setup` — عطل صامت لأن رمزه يبدو كخطأ إعداد من المالك.
  ///
  /// **ويُحذف من غادر.** اللاعب المنقطع يبقى في `game.players` بـ
  /// `connected: false` (`_removeClient`)، فيصير في `participants` ولا يرسله
  /// المالك في `requestedIds` ⇒ فشل الفحص مرة أخرى. وحذفه هو قرار المالك:
  /// «من غادر يُزال من المباراة». وهو قابل للاستعادة: إن عاد فـ`join` يعيده.
  ///
  /// **ولا يُلمس `botParticipants` ولا `bannedBotIds`/`bannedBots`** — قرار
  /// المالك: البوتات المضافة وقائمة المحظورين تبقى بين المباريات.
  preparePlayersForNewMatch(spectatorIds) {
    this.game.botParticipants = (this.game.botParticipants || []).filter(
      (bot) => bot?.isAutoReplacement !== true,
    );
    for (const [userId, player] of Object.entries(this.game.players)) {
      if (player?.isAutoReplacement === true || (!isBotPlayer(player) && player.connected !== true)) {
        delete this.game.players[userId];
      }
    }
    for (const player of Object.values(this.game.players)) {
      const spectator = spectatorIds.includes(player.userId);
      player.role = spectator ? "spectator" : "pending";
      player.health = null;
      player.cards = null;
      player.region = spectator ? null : "north";
      player.distance = spectator ? null : 0;
      player.direction = spectator ? null : "forward";
      player.lastAttackAt = null;
      player.lastRequestId = null;
      player.immuneUntil = null;
      // **وسلّم الاقتراب يُصفَّر مع بقية حالة المباراة.**
      //
      // **وهذا هو الموضع الوحيد الصحيح له:** المباراة الثانية **تعيد استعمال
      // كائن اللاعب نفسه**، فبلا تصفير هنا يبدأ اللاعب مباراته الجديدة بالنطاق
      // الذي انتهت عليه السابقة — فيُسكَت أول تحذير حقيقي لأنه «أُعلن من قبل».
      // وهو **نفس صنف عطل توريث الحالة بين المباريات** الذي أُصلح في `phase`
      // (كانت مباراة ثانية تبدأ بالمرحلة الخامسة)، فيُعالَج في الموضع نفسه
      // الذي عُولج فيه ذاك: دالة إعادة التهيئة، لا موضع البدء.
      this.resetProximity(player);
    }
  }

  /// ── أوامر المالك على المباراة الجارية ──────────────────────────────────
  ///
  /// **وهي ثلاث، بأسماء حجر ورقة مقص نفسها** (`stop_game` · `pause_game` ·
  /// `resume_game`)، لأن الغرفة المشتركة تعرض الزرّ من عقد واحد لكل الألعاب.
  ///
  /// **والبوّابة فيها `isLive` لا `started`** — لنفس سبب `isLive` نفسها: بعد
  /// إعلان الفائز تبقى `started` صحيحة، فكان الإيقاف سيُقبل على مباراة منتهية
  /// والاستئناف على مباراة لم تُوقف أصلاً.
  ///
  /// **وغياب الحالة يُرفض بالصمت لا برمز خطأ** — كما في حجر ورقة مقص بالضبط.
  /// السبب: الزرّ لا يُعرض أصلاً إلا والمباراة جارية (`shouldOfferLiveControls`)،
  /// فوصول أمر لا محلّ له يعني عميلاً قديماً لا يعني اللاعب. ورمز خطأ هنا
  /// يُسمع اللاعب فشلاً في لحظة نجح فيها فعله هو.

  /// إيقاف نهائي: تُلغى المباراة وتعود الغرفة إلى حال ما قبل البدء.
  ///
  /// **ولماذا `started = false` بلا فائز مُعلَن؟** لأن إعلان فائز كاذب: من لم
  /// يفز يسمع صوت فوز، واللوحة تُعلن فائزاً لا وجود له. و`winnerId` معناها
  /// «حُسمت المباراة»، أما هذا الموضع فمعناه «أُلغيت».
  ///
  /// **و`preparePlayersForNewMatch` ليست تجميلاً بل شرط.** `startMatch` تشترط
  /// أن يكون دور كل مشارك `pending`؛ ومن أُلغيت مباراته وهو `guardian` أو
  /// `runner` يبقى بدوره القديم، فيُرفض كل بدء لاحق بـ`invalid_start_setup`.
  /// أي أن الإيقاف **بلا هذه الدعوة** يمنع المباراة التالية — وهو العطل نفسه
  /// الذي أُصلح في `isLive` («بعد انتهاء المباراة الأولى لا تبدأ الثانية»).
  async stopGame(socket) {
    const connection = this.clients.get(socket);
    if (!(await this.isCallerManager(connection))) {
      return this.sendError(socket, "owner_required", "owner_required");
    }
    if (!this.isLive()) return;
    this._lastArmedAlarmAt = 0;
    await this.state.storage.deleteAlarm?.();
    this.preparePlayersForNewMatch(this.preservedSpectatorIds());
    this.game.started = false;
    this.game.winnerId = null;
    this.game.guardianId = null;
    this.game.finalistId = null;
    this.game.phase = 1;
    this.game.paused = false;
    this.game.pausedAt = null;
    this.game.planeDrop = null;
    this.game.airdrop = null;
    this.game.airdropSpawnAt = null;
    this.game.botActionAt = null;
    this.game.attackLock = null;
    this.game.encounterClaim = null;
    await this.saveAndBroadcast("game_stopped", {});
  }

  /// إيقاف مؤقت: تُجمَّد كل المواعيد وتُزحزح عند الاستئناف.
  async pauseGame(socket) {
    const connection = this.clients.get(socket);
    if (!(await this.isCallerManager(connection))) {
      return this.sendError(socket, "owner_required", "owner_required");
    }
    if (!this.isLive() || this.game.paused) return;
    this.game.paused = true;
    this.game.pausedAt = now();
    // **وإلغاء الإنذار شرط لا تحسين.** لو بقي لاستيقظ في موعده والمباراة
    // موقوفة، فنفّذ ما في `_alarm`: يُقصى من لم يقفز من الطائرة، وتنتهي
    // السرعة والاختفاء — أي أن الإيقاف يُنفّذ **عكس مقصوده**.
    this._lastArmedAlarmAt = 0;
    await this.state.storage.deleteAlarm();
    await this.saveAndBroadcast("game_paused", {});
  }

  /// استئناف: **يُزحزح كل موعد بمقدار ما دام الإيقاف** ثم يُعاد الجدولة.
  async resumeGame(socket) {
    const connection = this.clients.get(socket);
    if (!(await this.isCallerManager(connection))) {
      return this.sendError(socket, "owner_required", "owner_required");
    }
    if (!this.game.paused) return;
    const pausedFor = Math.max(0, now() - (this.game.pausedAt ?? now()));
    this.shiftDeadlines(pausedFor);
    this.game.paused = false;
    this.game.pausedAt = null;
    await this.saveAndBroadcast("game_resumed", {});
    this.scheduleNextAlarm();
  }

  /// **يُقدّم كل موعد زمني بمقدار `delta`** — وهو ما يجعل الإيقاف إيقافاً.
  ///
  /// **ولماذا لا يُكتفى بإلغاء الإنذار:** لأن المهل تُقرأ بـ`now()` في مواضع
  /// كثيرة (`_alarm` · `move` · `useCard` · `snapshotFor`). فبلا زحزحة يمرّ
  /// الزمن الحقيقي على مواعيد ثابتة، وعند الاستئناف صارت كلها في الماضي ⇒
  /// يُقصى كل من لم يقفز **دفعةً واحدة** (`planeDrop.endsAt` ماضٍ)، وتنتهي
  /// السرعة والاختفاء **فوراً**، ويُطلَق صندوق الإمداد في اللحظة نفسها.
  /// فالإيقاف بلا زحزحة ليس إيقافاً بل **تأجيل انفجار**.
  ///
  /// **وهو تعديل متمّم لا ناقص:** كل موعد يُزحزح بنفس المقدار، فلا يبقى موعد
  /// واحد في الماضي بينما البقية في المستقبل — وهذا هو معنى «توقّف الوقت».
  shiftDeadlines(delta) {
    if (!Number.isFinite(delta) || delta <= 0) return;
    const shift = (value) =>
      Number.isFinite(value) && value > 0 ? value + delta : value;
    if (this.game.planeDrop) this.game.planeDrop.endsAt = shift(this.game.planeDrop.endsAt);
    if (this.game.attackLock) {
      this.game.attackLock.until = shift(this.game.attackLock.until);
      this.game.attackLock.nextStrikeAt = shift(this.game.attackLock.nextStrikeAt);
    }
    this.game.airdropSpawnAt = shift(this.game.airdropSpawnAt);
    if (this.game.airdrop) this.game.airdrop.endsAt = shift(this.game.airdrop.endsAt);
    if (this.game.encounterClaim) {
      this.game.encounterClaim.claimedAt = shift(this.game.encounterClaim.claimedAt);
    }
    this.game.botActionAt = shift(this.game.botActionAt);
    for (const player of Object.values(this.game.players)) {
      if (player.cards) {
        player.cards.speedUntil = shift(player.cards.speedUntil);
        player.cards.invisibilityUntil = shift(player.cards.invisibilityUntil);
      }
      player.immuneUntil = shift(player.immuneUntil);
      player.lastAttackAt = shift(player.lastAttackAt);
    }
  }

  async startMatch(socket, payload) {
    const connection = this.clients.get(socket);
    if (!connection || !connection.userId) return this.sendError(socket, "not_joined", "not_joined");
    if (!(await this.isCallerManager(connection)) ||
        (!connection.canManageGame && connection.userId !== payload.ownerId)) {
      return this.sendError(socket, "owner_required", "owner_required");
    }
    // **`isLive` لا `started`.** كانت `started` ترفض المباراة الثانية إلى
    // الأبد برمز `game_already_started`، وهو رمز كاذب هنا: اللعبة **منتهية**
    // لا «بدأت»، والمطلوب أن يبدأها المالك من جديد. ورمز الرفض الصحيح للحالة
    // الجارية فعلاً هو `match_in_progress`.
    if (this.isLive()) return this.sendError(socket, "match_in_progress", "match_in_progress");
    const guardianId = payload.guardianId;
    const runnerIds = Array.isArray(payload.runnerIds) ? payload.runnerIds : [];
    const spectatorIds = Array.isArray(payload.spectatorIds) ? payload.spectatorIds : [];
    // **إعادة التهيئة في كل بدء، لا عند وجود فائز فقط.**
    //
    // كان الشرط `if (this.game.winnerId)`. وبعد `stop_game` تُصفَّر
    // `winnerId` (وهو إلغاء لا فوز)، فيُتخطّى التنظيف. وكذلك قبل المباراة
    // الأولى إذا غيّر لاعبٌ وضعه إلى متفرج أو غادر. والنتيجة أن
    // `participants` يضمّ منقطعاً بـ`connected: false` لم يرسله المالك في
    // `requestedIds`، ومن دوره `guardian` من مباراة ملغاة — فيرفض الفحص
    // التالي كل بدء بـ`invalid_start_setup`، وهو الرمز الذي يرى المالك بلا
    // سبب ظاهر. والتنظيف هنا هو الموضع الصحيح: قبل الفحص لا بعده.
    this.preparePlayersForNewMatch(spectatorIds);
    const requestedIds = [guardianId, ...runnerIds, ...spectatorIds];
    if (typeof guardianId !== "string" || runnerIds.length < 1 || new Set(requestedIds).size !== requestedIds.length) {
      return this.sendError(socket, "invalid_start_setup", "invalid_start_setup");
    }
    const botPlayers = this.game.botParticipants
      .filter((bot) => !this.game.players[bot.id])
      .map(botAsPlayer);
    const participants = [...Object.values(this.game.players), ...botPlayers];
    const requested = new Set(requestedIds);
    const participantIds = new Set(participants.map((player) => player.userId));
    if (participants.some((p) => !requested.has(p.userId)) ||
        requestedIds.some((id) => !participantIds.has(id))) {
      return this.sendError(socket, "invalid_start_setup", "invalid_start_setup");
    }
    const guardian = participants.find((player) => player.userId === guardianId);
    const runners = runnerIds.map((id) =>
      participants.find((player) => player.userId === id),
    );
    if (!guardian || guardian.role !== "pending" ||
        runners.some((player) => !player || player.role !== "pending") ||
        spectatorIds.some((id) =>
          participants.find((player) => player.userId === id)?.role !== "spectator")) {
      return this.sendError(socket, "invalid_start_setup", "invalid_start_setup");
    }
    for (const player of botPlayers) this.game.players[player.userId] = player;
    this.game.guardianId = guardianId;
    this.game.started = true;
    // **`phase` تُعاد إلى ١ صراحةً.** كانت تُترك كما هي، فمباراة ثانية بعد
    // مباراة بلغت المرحلة الخامسة تبدأ في المرحلة الخامسة: صحة الحارسة ١٢
    // وبطاقاتها وبطاقات الهاربين بأرقام المرحلة الأخيرة. وهذا هو المعنى الذي
    // حذّر منه ع٨: `startMatch` لم تكن إعادة تهيئة.
    this.game.phase = 1;
    this.game.winnerId = null;
    this.game.finalistId = null;
    this.game.attackLock = null;
    this.game.encounterClaim = null;
    // ولا أثر من المباراة السابقة: صندوق الإمداد وموعده، وموعد البوتات،
    // وإنزال الطائرة — كلها تعود إلى `null` ثم يُبنى إنزال جديد أدناه.
    this.game.airdrop = null;
    this.game.airdropSpawnAt = null;
    this.game.botActionAt = null;
    this.game.planeDrop = {
      active: true,
      endsAt: now() + 10000,
      jumpedRunnerIds: [],
      // **ترتيب المالك محفوظ مع الإنزال نفسه.** ولو خُزّن في حقل مستقل لاحتاج
      // تصريحاً في التهيئة وفي القراءة من التخزين، ولَما كان هناك ما يضمن
      // مسحه مع كل مباراة — وهو ما يفعله إعادةُ بناء `planeDrop` هنا.
      runnerOrder: [...runnerIds],
    };
    for (const player of participants) {
      if (spectatorIds.includes(player.userId)) {
        player.role = "spectator";
        player.health = null;
        player.cards = null;
        player.region = null;
        player.distance = null;
        player.direction = null;
        continue;
      }
      const isGuardian = player.userId === guardianId;
      const role = isGuardian ? "guardian" : "runner";
      player.role = role;
      if (isGuardian) {
        player.region = INITIAL_SPAWN_CONFIG.guardian.region;
        player.distance = INITIAL_SPAWN_CONFIG.guardian.distance;
        player.direction = INITIAL_SPAWN_CONFIG.guardian.direction;
      } else {
        // Runner is in the airplane awaiting drop
        player.region = null;
        player.distance = null;
        player.direction = null;
      }
      player.health = isGuardian ? phaseGuardianHealth(1, runnerIds.length) : phaseRunnerHealth(1);
      player.cards = makeCards(1, runnerIds.length, role);
    }
    this.computeNextBotActionAt();
    await this.saveAndBroadcast("started", {
      guardianId,
      runnerIds,
      spectatorIds,
      bots: this.game.botParticipants.map(publicDarkIslandBot),
      planeDrop: {
        active: true,
        endsAt: this.game.planeDrop.endsAt,
      },
    });
    // **ولا تُترك مهلة إنزال الطائرة بلا جدولة.** `scheduleBotAction` وحدها
    // لا تُجدول شيئاً حين لا بوتات: تردّ فوراً عند `if (!activeBots.length)`
    // بعد أن تُفرّغ `botActionAt` — بلا `setAlarm`. فتبقى مهلة العشر ثوانٍ
    // (`planeDrop.endsAt`) مكتوبة في الحالة ولا **من ينفّذها**: لا يصل إلى
    // `_alarm` أحد، فلا يُقصى من لم يقفز، ولا يُنادى `finishPlaneDrop`،
    // والمباراة تتجمّد إلى الأبد **بلا رسالة خطأ**.
    //
    // والعطل ليس «مهلة منسيّة» بل **مسار زمني لا يُجدَّل أبداً**؛ ولذلك موضعه
    // هنا لا في `_alarm` (الذي يعالج المهلة لكن لا أحد يستدعيه).
    await this.scheduleNextAlarm();
  }

  /// يتبنّى حالة مباراة بدأت محلياً أوفلاين (أو بوتات جالسة) عند دخول صديق/متفرّج للغرفة.
  async adoptLocalMatch(socket, payload) {
    const connection = this.clients.get(socket);
    if (!(await this.isCallerManager(connection))) {
      return this.sendError(socket, "owner_required", "owner_required");
    }
    if (this.isLive()) {
      this.sendSnapshotToSocket(socket);
      return;
    }
    const incomingBots = Array.isArray(payload.botParticipants) ? payload.botParticipants : [];
    const botParticipants = [];
    for (const raw of incomingBots) {
      if (!raw || typeof raw !== "object") continue;
      const id = typeof raw.id === "string" ? raw.id.trim().slice(0, 60) : "";
      const displayName = typeof raw.displayName === "string" ? raw.displayName.trim().slice(0, 60) : "";
      if (!id || !displayName || !id.startsWith("bot_")) continue;
      const locale = typeof raw.locale === "string" && raw.locale.trim() ? raw.locale.trim().slice(0, 8) : "ar";
      const difficulty = raw.difficulty === "hard" || raw.difficulty === "champion" ? "hard" : "normal";
      botParticipants.push({ id, displayName, locale, difficulty, isBot: true });
    }
    const mergedBannedMap = new Map();
    for (const raw of [...(this.game.bannedBots || []), ...(Array.isArray(payload.bannedBots) ? payload.bannedBots : [])]) {
      if (!raw || typeof raw !== "object") continue;
      const id = typeof raw.id === "string" ? raw.id.trim().slice(0, 60) : "";
      const displayName = typeof raw.displayName === "string" ? raw.displayName.trim().slice(0, 60) : "";
      if (!id || !displayName || !id.startsWith("bot_")) continue;
      const locale = typeof raw.locale === "string" && raw.locale.trim() ? raw.locale.trim().slice(0, 8) : "ar";
      const difficulty = raw.difficulty === "hard" || raw.difficulty === "champion" ? "hard" : "normal";
      mergedBannedMap.set(id, { id, displayName, locale, difficulty, isBot: true });
    }
    this.game.bannedBots = [...mergedBannedMap.values()];
    this.game.bannedBotIds = [...mergedBannedMap.keys()];

    if (payload.started !== true) {
      if (botParticipants.length > 0 && (this.game.botParticipants || []).length === 0) {
        this.game.botParticipants = botParticipants.slice(0, 3);
      }
      await this.saveAndBroadcast("adopted_local_match", {});
      return;
    }

    const rawPlayers = Array.isArray(payload.players) ? payload.players : [];
    const guardianId = typeof payload.guardianId === "string" ? payload.guardianId : "";
    if (!guardianId || rawPlayers.length < 2) {
      return this.sendError(socket, "invalid_start_setup", "invalid_start_setup");
    }
    const phase = Math.max(1, Math.min(5, Math.floor(Number(payload.phase) || 1)));
    const currentNow = now();
    const parseNonNeg = (val, fallback, max) => {
      const n = Number(val);
      return Number.isFinite(n) && n >= 0 ? Math.min(max, Math.floor(n)) : fallback;
    };
    const nextPlayers = {};
    for (const existing of Object.values(this.game.players)) {
      if (!isBotPlayer(existing)) {
        nextPlayers[existing.userId] = {
          ...existing,
          role: "spectator",
          health: null,
          cards: null,
          region: null,
          distance: null,
          direction: null,
        };
      }
    }
    for (const p of rawPlayers) {
      if (!p || typeof p !== "object") continue;
      const uid = typeof p.userId === "string" ? p.userId.trim() : "";
      if (!uid) continue;
      const isBot = p.isBot === true || uid.startsWith("bot_");
      const role = p.role === "guardian" || p.role === "runner" ? p.role : "spectator";
      const region = REGION_ORDER.includes(p.region) ? p.region : null;
      const distance = Number.isFinite(Number(p.distance))
        ? Math.max(0, Math.min(MAX_DISTANCE, Math.floor(Number(p.distance))))
        : null;
      const direction = p.direction === "backward" ? "backward" : (p.direction === "forward" ? "forward" : null);
      const cardsRaw = p.cards && typeof p.cards === "object" ? p.cards : null;
      const speedRemainingMs = parseNonNeg(p.speedRemainingMs, 0, 120000);
      const invisRemainingMs = parseNonNeg(p.invisibilityRemainingMs, 0, 60000);
      const immuneRemainingMs = parseNonNeg(p.immuneRemainingMs, 0, 2000);
      const attackRemainingMs = parseNonNeg(p.lastAttackRemainingMs, 0, 2000);
      const playerObj = {
        userId: uid,
        role,
        ...(p.displayName ? { displayName: String(p.displayName).slice(0, 80) } : {}),
        ...(isBot ? {
          isBot: true,
          botLocale: typeof p.botLocale === "string" ? p.botLocale.slice(0, 8) : "ar",
          botDifficulty: p.botDifficulty === "hard" ? "hard" : "normal",
        } : {}),
        region,
        distance,
        direction,
        proximityBand: [10, 8, 5].includes(Number(p.proximityBand)) ? Number(p.proximityBand) : null,
        proximityRetreatAnnounced: p.proximityRetreatAnnounced === true,
        health: role === "spectator" ? null : parseNonNeg(p.health, 1, 50),
        cards: cardsRaw ? {
          attack: parseNonNeg(cardsRaw.attack, 0, 20),
          attackDamage: Math.max(1, parseNonNeg(cardsRaw.attackDamage, 1, 5)),
          rescue: parseNonNeg(cardsRaw.rescue, 0, 5),
          speed: parseNonNeg(cardsRaw.speed, 0, 5),
          invisibility: parseNonNeg(cardsRaw.invisibility, 0, 5),
          speedUntil: speedRemainingMs > 0 ? currentNow + speedRemainingMs : null,
          invisibilityUntil: invisRemainingMs > 0 ? currentNow + invisRemainingMs : null,
        } : null,
        connected: true,
        lastRequestId: null,
        lastAttackAt: attackRemainingMs > 0 ? currentNow - (2000 - attackRemainingMs) : null,
        ...(immuneRemainingMs > 0 ? { immuneUntil: currentNow + immuneRemainingMs } : {}),
      };
      nextPlayers[uid] = playerObj;
    }
    if (!nextPlayers[guardianId] || nextPlayers[guardianId].role !== "guardian") {
      return this.sendError(socket, "invalid_start_setup", "invalid_start_setup");
    }

    const paused = payload.paused === true;
    const rawDrop = payload.planeDrop && typeof payload.planeDrop === "object" ? payload.planeDrop : null;
    const dropRemainingMs = rawDrop?.active ? parseNonNeg(rawDrop.remainingMs, 10000, 10000) : 0;
    const planeDrop = rawDrop ? {
      active: Boolean(rawDrop.active),
      endsAt: paused ? currentNow + dropRemainingMs : (rawDrop.active ? currentNow + Math.max(500, dropRemainingMs) : currentNow),
      jumpedRunnerIds: Array.isArray(rawDrop.jumpedRunnerIds) ? rawDrop.jumpedRunnerIds.filter((x) => typeof x === "string") : [],
      runnerOrder: Array.isArray(rawDrop.runnerOrder) ? rawDrop.runnerOrder.filter((x) => typeof x === "string") : [],
    } : null;

    const rawLock = payload.attackLock && typeof payload.attackLock === "object" ? payload.attackLock : null;
    let attackLock = null;
    if (rawLock?.kind === "attack") {
      const rem = parseNonNeg(rawLock.remainingMs, 0, 2000);
      if (rem > 0) {
        attackLock = { kind: "attack", userId: typeof rawLock.userId === "string" ? rawLock.userId : "", until: currentNow + rem };
      }
    } else if (rawLock?.kind === "engagement" && typeof rawLock.engagedRunnerId === "string") {
      const rem = parseNonNeg(rawLock.nextStrikeRemainingMs, ENGAGEMENT_STRIKE_INTERVAL_MS, ENGAGEMENT_STRIKE_INTERVAL_MS);
      attackLock = {
        kind: "engagement",
        engagedRunnerId: rawLock.engagedRunnerId,
        strike: parseNonNeg(rawLock.strike, 0, 10),
        nextStrikeAt: currentNow + Math.max(100, rem),
      };
    }

    const rawAirdrop = payload.airdrop && typeof payload.airdrop === "object" ? payload.airdrop : null;
    const airdropRemMs = rawAirdrop && !rawAirdrop.claimed ? parseNonNeg(rawAirdrop.remainingMs, 60000, 60000) : 0;
    const airdrop = rawAirdrop ? {
      id: typeof rawAirdrop.id === "string" ? rawAirdrop.id : `airdrop_${currentNow}`,
      region: REGION_ORDER.includes(rawAirdrop.region) ? rawAirdrop.region : "center",
      distance: parseNonNeg(rawAirdrop.distance, 25, MAX_DISTANCE),
      reward: ["attack", "speed", "invisibility", "health"].includes(rawAirdrop.reward) ? rawAirdrop.reward : "attack",
      spawnedAt: currentNow,
      endsAt: currentNow + airdropRemMs,
      claimed: rawAirdrop.claimed === true,
      claimedBy: typeof rawAirdrop.claimedBy === "string" ? rawAirdrop.claimedBy : null,
    } : null;
    const airdropSpawnRemMs = parseNonNeg(payload.airdropSpawnRemainingMs, 0, 30000);

    this.game = {
      ...initialState(),
      phase,
      started: true,
      paused,
      pausedAt: paused ? currentNow : null,
      winnerId: null,
      finalistId: typeof payload.finalistId === "string" ? payload.finalistId : null,
      guardianId,
      players: nextPlayers,
      botParticipants,
      bannedBotIds: this.game.bannedBotIds,
      bannedBots: this.game.bannedBots,
      botActionAt: null,
      attackLock,
      encounterClaim: payload.encounterClaim?.userId ? { userId: String(payload.encounterClaim.userId), claimedAt: currentNow } : null,
      planeDrop,
      airdrop,
      airdropSpawnAt: airdropSpawnRemMs > 0 ? currentNow + airdropSpawnRemMs : null,
      sequence: (this.game.sequence || 0) + 1,
      updatedAt: currentNow,
    };
    this._lastArmedAlarmAt = 0;
    if (!paused) {
      this.computeNextBotActionAt(true);
      await this.saveAndBroadcast("adopted_local_match", {});
      await this.scheduleNextAlarm();
    } else {
      await this.deleteAlarmIfArmed();
      await this.saveAndBroadcast("adopted_local_match", {});
    }
  }

  async jumpFromPlane(socket) {
    const player = this.playerFor(socket);
    if (!player) return this.sendError(socket, "not_joined", "not_joined");
    if (!this.game.started) return this.sendError(socket, "game_not_started", "game_not_started");
    if (!this.game.planeDrop?.active) return this.sendError(socket, "plane_drop_inactive", "plane_drop_inactive");
    if (player.role !== "runner") return this.sendError(socket, "not_allowed", "not_allowed");
    if (this.game.planeDrop.jumpedRunnerIds.includes(player.userId)) {
      return this.sendError(socket, "already_jumped", "already_jumped");
    }
    const spawn = spawnForRunner(this.game.planeDrop, player.userId);
    player.region = spawn.region;
    player.distance = spawn.distance;
    player.direction = spawn.direction;
    // **تحصين لحظة الهبوط.** يُمنح هنا لأن هذه هي اللحظة التي يدخل فيها اللاعب
    // إلى أرض الجزيرة بلا أي معلومة سمعية بعد (لم يُعزف له صوت منطقته بعد).
    player.immuneUntil = now() + POST_LANDING_GRACE_MS;
    this.game.planeDrop.jumpedRunnerIds.push(player.userId);

    await this.saveAndBroadcast("runner_jumped", {
      userId: player.userId,
      region: player.region,
      distance: player.distance,
    });

    const activeRunners = Object.values(this.game.players).filter((p) => p.role === "runner" && p.health > 0);
    if (activeRunners.length > 0 && activeRunners.every((p) => this.game.planeDrop.jumpedRunnerIds.includes(p.userId))) {
      await this.finishPlaneDrop();
    }
  }

  clearMatchTimers() {
    this.game.attackLock = null;
    this.game.encounterClaim = null;
    this.game.airdrop = null;
    this.game.airdropSpawnAt = null;
    this.game.botActionAt = null;
    if (this.game.planeDrop) this.game.planeDrop.active = false;
    for (const player of Object.values(this.game.players)) {
      player.immuneUntil = null;
      if (player.cards) {
        player.cards.speedUntil = null;
        player.cards.invisibilityUntil = null;
      }
    }
  }

  async finishPlaneDrop() {
    if (!this.game.planeDrop || !this.game.planeDrop.active) return;
    this.game.planeDrop.active = false;
    const activeRunners = Object.values(this.game.players).filter((p) => p.role === "runner" && p.health > 0);
    if (activeRunners.length === 0) {
      this.clearMatchTimers();
      this.game.winnerId = this.game.guardianId;
      this._lastArmedAlarmAt = 0;
      await this.state.storage.deleteAlarm?.();
      await this.saveAndBroadcast("match_won", {
        winnerId: this.game.guardianId,
        winnerRole: "guardian",
        reason: "all_runners_defeated",
      });
    } else {
      this.computeNextBotActionAt(true);
      await this.saveAndBroadcast("plane_drop_ended", { active: false });
      await this.scheduleNextAlarm();
    }
  }

  computeNextBotActionAt(force = false) {
    if (!this.game.started || this.game.winnerId) {
      this.game.botActionAt = null;
      return false;
    }
    const activeBots = Object.values(this.game.players).filter(
      (player) => isBotPlayer(player) && player.health > 0 &&
        (player.role === "guardian" || player.role === "runner"),
    );
    if (!activeBots.length) {
      this.game.botActionAt = null;
      return false;
    }
    if (!force && this.game.botActionAt && this.game.botActionAt > now()) return false;
    if (this.game.planeDrop?.active) {
      const unjumpedBotRunners = activeBots.filter(
        (b) => b.role === "runner" && !this.game.planeDrop.jumpedRunnerIds.includes(b.userId)
      );
      if (!unjumpedBotRunners.length) {
        this.game.botActionAt = null;
        return true;
      }
      const remainingWindowMs = Math.max(400, (this.game.planeDrop.endsAt || (now() + 10000)) - now());
      const perBotWindowMs = Math.max(600, Math.min(2400, Math.floor((remainingWindowMs * 0.5) / unjumpedBotRunners.length)));
      this.game.botActionAt = now() + 400 + Math.floor(Math.random() * perBotWindowMs);
      return true;
    }
    const fastest = activeBots.some((player) => player.botDifficulty === "hard")
      ? BOT_ACTION_FASTEST_HARD_MS
      : BOT_ACTION_FASTEST_NORMAL_MS;
    const spread = activeBots.some((player) => player.botDifficulty === "hard")
      ? BOT_ACTION_SPREAD_HARD_MS
      : BOT_ACTION_SPREAD_NORMAL_MS;
    const guardian = this.game.players[this.game.guardianId];
    const hasHiddenOnly = guardian && isBotPlayer(guardian) &&
      Object.values(this.game.players).some((p) => p.role === "runner" && p.health > 0) &&
      !Object.values(this.game.players).some((p) => p.role === "runner" && p.health > 0 && !isHiddenRunner(p));
    const anyoneNearOrUrgent = Boolean(
      this.game.airdrop ||
      this.game.attackLock?.engagedRunnerId ||
      (guardian && Object.values(this.game.players).some(
        (p) => p.role === "runner" && p.health > 0 && p.region === guardian.region,
      )),
    );
    const adaptiveFactor = (hasHiddenOnly || !anyoneNearOrUrgent) ? 1.4 : 1.0;
    this.game.botActionAt = now() + Math.round(fastest * adaptiveFactor) + Math.floor(Math.random() * spread);
    return true;
  }

  scheduleBotAction(force = false) {
    this.computeNextBotActionAt(force);
    // **ولا `setAlarm` مباشرةً هنا.** الإنذار خانة واحدة: كتابة موعد البوت
    // مباشرةً تمحو موعداً أقرب كُتب قبله (مهلة إنزال، أو ضربة اشتباك، أو صندوق
    // إمداد). و`scheduleNextAlarm` تجمع كل الاستحقاقات وتأخذ الأقرب، ومنها
    // `botActionAt` نفسه — فلا يضيع موعد البوت ولا يمحو غيره.
    this.scheduleNextAlarm();
  }

  async runDueBotAction() {
    if (!this.game.started || this.game.winnerId) {
      this.game.botActionAt = null;
      return;
    }
    if (!this.game.botActionAt || now() < this.game.botActionAt) return;
    this.game.botActionAt = null;
    const bots = Object.values(this.game.players).filter(
      (player) => isBotPlayer(player) && player.health > 0 &&
        (player.role === "guardian" || player.role === "runner"),
    );
    // **وأثناء الإنزال لا يُختار إلا هارب بوت لم يقفز بعد.**
    //
    // كان الاختيار عشوائياً من **كل** البوتات، فيقع الدور على الحارس (ويعود
    // فوراً من `runBotGuardian`)، أو على هارب قفز بالفعل (ويعود من
    // `runBotRunner`). وكل اختيار من هذين يُهدر دورة كاملة من دور البوتات،
    // والهارب الذي لم يقفز ينتظر دوره في قرعة عشوائية **بينما مهلة العشر
    // ثوانٍ تنقص**. وإذا كان في المباراة بوت حارس وبوت هارب معاً، فاحتمال
    // ألّا يُختار الهارب قبل انتهاء المهلة حقيقي — فيُقصى بـ`plane_crash`
    // بلا أن يلعب دوراً واحداً. وهذا عطل لا صعوبة: اللعبة تقتل لاعباً لأن
    // قرعة عشوائية لم تصبه.
    //
    // **وإن لم يبقَ هارب بوت لم يقفز فلا دور بوت إطلاقاً قبل انتهاء الإنزال:**
    // لا شيء يفعله البوت حينها، وجدولة دور له تُزاحم `planeDrop.endsAt` وهو
    // الاستحقاق الوحيد ذو المعنى في هذه النافذة.
    if (this.game.planeDrop?.active) {
      const unjumpedBotRunners = bots.filter(
        (bot) => bot.role === "runner" && !this.game.planeDrop.jumpedRunnerIds.includes(bot.userId)
      );
      if (!unjumpedBotRunners.length) return;
      await this.runBotRunner(unjumpedBotRunners[randomIndex(unjumpedBotRunners.length)]);
      return;
    }
    const bot = bots[randomIndex(bots.length)];
    if (!bot) return;
    if (bot.role === "guardian") await this.runBotGuardian(bot);
    else await this.runBotRunner(bot);
  }

  async runBotGuardian(bot) {
    if (this.game.planeDrop?.active) return;
    if (await this.tryBotClaimAirdrop(bot)) return;
    const engagedId = this.game.attackLock?.engagedRunnerId;
    const engaged = engagedId ? this.game.players[engagedId] : null;
    // **والمشتبَك مستثنى من شرط الاختفاء عمداً:** بطاقة الاختفاء ممنوعة على
    // الهارب أثناء الاشتباك (`useCard` تردّ بـ`engagement_disables_defense`)،
    // فالحالة «مشتبَك ومختفٍ» لا تُنتجها اللعبة. وإبقاء الاستثناء يمنع أن
    // يتجمّد اشتباك قائم إن وُجدت حالة شاذّة من نسخة خادم أقدم.
    if (engaged?.health > 0 && this.sameRegion(bot, engaged) && Math.abs(bot.distance - engaged.distance) <= 10) {
      bot.direction = engaged.distance >= bot.distance ? "forward" : "backward";
      // **والتحذير قبل الهجوم لا بعده.** التفصيل في `announceRangeAttack`.
      await this.broadcastProximityNotices(await this.announceRangeAttack(bot, engaged));
      await this.useAttack(bot, engaged.userId);
      return;
    }
    // **ولا يرى الحارس البوت هارباً مختفياً.**
    //
    // كان يقرأ **كل** الهاربين الأحياء بلا استثناء، فيضرب المختفي من عشرة
    // أمتار. وهذا يُبطل البطاقة كلها من طرف واحد: اللاعب يدفع بطاقته الوحيدة
    // في المرحلة، ويسمع «اختفيت»، ثم يُضرب في اللحظة نفسها — فيتعلّم أن
    // البطاقة كذب. والقواعد (§7) تقول إن الاختفاء لا يخفي الخطوات ولا
    // الاصطدامات، أي أن **قناة الكشف المشروعة هي الصوت لا موقع اللقطة**؛
    // والبوت لا يسمع خطوات، فحقه في الموقع هو حق اللقطة — وهو ما أُخفي عنه.
    //
    // **والمحصَّن لا يُهاجَم أيضاً** (`immunityActive`): التحصين لحظتان بعد
    // الهبوط، والهجوم عليه يُهدر بطاقة ويُعيد خطأً لا يسمعه أحد — فالبوت
    // يتحرك أو ينتظر بدل أن يضيع دوره.
    const livingRunners = Object.values(this.game.players).filter(
      (player) => player.role === "runner" && player.health > 0,
    );
    const visibleRunners = livingRunners.filter((player) => !isHiddenRunner(player));
    if (!visibleRunners.length) {
      // **كل الهاربين مختفون ⇒ دورية عمياء لا تتبّع.** ولا «انتظار» صامت هنا:
      // الحارس الذي يقف ساكناً دقيقة كاملة يجعل اللعبة تبدو متجمّدة، وهو نفس
      // انطباع العطل. فالدورية تُبقيه متحركاً ومسموعاً (خطواته هي المعلومة
      // المكانية الوحيدة للهارب) بلا أن تكشف موقع أحد.
      await this.patrolBot(bot);
      return;
    }
    const target = visibleRunners.sort(
      (left, right) => this.botDistanceTo(bot, left) - this.botDistanceTo(bot, right),
    )[0];
    if (!target) return;
    if (immunityActive(target)) {
      // **لا هجوم على محصَّن، ولا تجميد للدور.** يتحرك خطوة واحدة في اتجاه
      // الهدف (أو إلى منطقته) ثم ينتهي دوره؛ والتحصين لحظتان فقط، فالدورة
      // التالية تجده هدفاً مشروعاً.
      if (bot.region !== target.region) await this.moveBot(bot, "next_region", 1);
      else await this.moveBot(bot, target.distance >= bot.distance ? "forward" : "backward", 1);
      return;
    }
    if (bot.botDifficulty === "hard" && bot.cards?.speed > 0 && !(bot.cards.speedUntil > now())) {
      await this.useSpeed(bot);
    }
    if (bot.region !== target.region) {
      // **والانتقال باتجاه واحد — وهذا هو القاعدة لا نقصاً في التنفيذ.**
      // `RULES.ar.md` §2 يثبّت ترتيب المناطق دائرياً (§3)، و§3 لا يعرّف إلا
      // «السحب إلى اليسار: انتقال إلى المنطقة التالية». ولا يوجد في الخادم
      // ولا في العميل أمر `previous_region` أصلاً، فإضافة اتجاه ثانٍ للبوت
      // وحده تمنحه حركة لا يملكها اللاعب — وهو تفاوت في القاعدة نفسها، لا
      // ذكاءً إضافياً. فيبقى `next_region` حتى يُعتمد اتجاه عكسي في القواعد
      // ويُضاف للاعبين معاً.
      await this.moveBot(bot, "next_region", 1);
      return;
    }
    const direction = target.distance >= bot.distance ? "forward" : "backward";
    bot.direction = direction;
    const gap = Math.abs(target.distance - bot.distance);
    if (gap <= 10 && bot.cards?.attack > 0 && this.attackCooldownRemaining(bot) === 0) {
      // **والتحذير قبل الهجوم البعيد.** التفصيل في `announceRangeAttack`.
      await this.broadcastProximityNotices(await this.announceRangeAttack(bot, target));
      await this.useAttack(bot, target.userId);
      return;
    }
    await this.moveBot(bot, direction, gap > 2 ? 2 : 1);
  }

  /// دورية عمياء للبوت الحارس حين لا هدف مرئي.
  ///
  /// **والاتجاه من العشوائية وحدها، لا من موقع هارب مختفٍ.** لو اختير الاتجاه
  /// «نحو أقرب هارب» لكان الاختفاء قد كُشف من مسار الحركة نفسه: اللاعب يسمع
  /// خطوات الحارس تقترب منه هو، فيعرف أن البطاقة لم تُخفِ موقعه. والدورية
  /// تُبقي الحارس مسموعاً ومتحركاً بلا أن تحمل معلومة عن أحد.
  async patrolBot(bot) {
    if (Math.random() < 0.35) {
      await this.moveBot(bot, "next_region", 1);
      return;
    }
    const direction = bot.direction === "backward" ? "backward" : "forward";
    await this.moveBot(bot, direction, 1);
  }

  /// **يُعلن اقتراب الحارس القادم من بعيد، قبل أن يضرب.**
  ///
  /// **العطل المقيس:** كان البوت الحارس يضرب من مدى عشرة أمتار **وينتهي دوره**
  /// (`return`)، ولم يكن أي مسار في هذا الملف يُعلن الاقتراب إلا من `moveBot`.
  /// فالنتيجة أن **لاعبًا كفيفًا يموت بثلاث ضربات دون تحذير واحد**. والقياس:
  /// في محاكاة مباراة كاملة (حارس بوت صعب ضد هارب واحد) كان عدد إعلانات
  /// `guardian_proximity` التي وصلت اللاعب أثناء مطاردته وموته = **صفر**، بينما
  /// وصلته `guardian_attack_launched` ثلاث مرات و`runner_struck_by_guardian`
  /// ثلاثًا. أي أن أول معلومة عن الخطر وصلته **بعد أن وقع**, وهي بالضبط
  /// اللحظة التي لا تنفعه فيها.
  ///
  /// **ولماذا هذا عطل لا صعوبة لعبة؟** لأن سلّم الاقتراب (١٠ · ٨ · ٥) بُني
  /// ليكون المعلومة المكانية التي يبني عليها اللاعب قراره، وهو مبنيّ حول
  /// `moveBot`. فالبوت الذي يفضّل الضرب من بعيد على الاقتراب **يتخطّى السلّم
  /// كله** — وهو السلوك الافتراضي لكل بوت حارس. فالتحذير كان يعمل في الحالة
  /// الأقلّ وقوعًا (حارس يمشي) ويصمت في الأكثر وقوعًا (حارس يضرب من مدى).
  ///
  /// **وهو نفس موضع الإصلاح في `checkProximityAfterMove`:** هناك يصمت السلّم
  /// عند الاشتباك (≤ ٣ أمتار) لأن اللاعب في وسط قتال ولا ينتفع بأرقام مسافات.
  /// وهنا يُنطق عند المدى البعيد لأن اللاعب لم يسمع شيئًا بعد. والفرق معبّر:
  /// عند ٣ أمتار القتال قائم وموثّق بحدثه، وعند ١٠ أمتار **لا شيء يوصل الخبر**.
  ///
  /// **ولا يُعلن بالضربات:** `guardian_attack_launched` توصل بعده فقط، وتوجيهها
  /// (`eventDataForRecipient`) تُبلغ بها المهاجم والهدف والمراقب بجُمَل مختلفة
  /// — لكنها **لا تحمل مسافة ولا نطاقًا**، وهي مصمَّمة للإصابة لا للإنذار.
  ///
  /// **والنطاق المكتوم لا يُعاد نطقه:** يُعاد استخدام `proximityNoticeFor`
  /// نفسها، فهي التي تحفظ `proximityBand` وتمنع التكرار داخل السَّلّم ذاته
  /// (`if (band === previous) return null`). فالنتيجة أن الحارس الذي يثبت عند
  /// عشرة أمتار ويضرب **يُعلن مرة واحدة** لا مرة كل حركة — وهو شرط ألّا يصير
  /// التحذير ضجيجًا يُخفي صوت الخطوات (وهي المعلومة المكانية الوحيدة للاعب).
  ///
  /// **وتُرجَع الإعلانات لا تُبثّ، بنفس حكمة `checkProximityAfterMove`:** البثّ
  /// هنا يضع التحذير **بعد** صوت الضربة، فيسمع اللاعب «ضُربت» ثم «الحارس
  /// يقترب» — أي إنذارًا يصل بعد سببه. فيُرجَع الإعلان ليُبثّ بعد حدث الحركة
  /// أو بعده إن لا حركة.
  /// **ويُبثّ التحذير قبل الضربة لا بعدها.**
  ///
  /// **وهذا ترتيب مقصود لا تفصيلًا:** القياس كشف أن الجملة الأولى التي تُسمع
  /// فور التعديل هي «الحارس يقترب» — لكنها كانت تصل **بعد** أول ضربة، لأن
  /// البثّ كان مؤجّلًا إلى بعد `useAttack`. والأثر أن اللاعب يسمع صوت إصابة
  /// ثم يُخبَر أن الخطر **يقترب**، أي خبرًا في زمن غير زمنه: قد يكون الخطر
  /// وقع لا اقترب. والإنذار الذي يصل بعد سببه أسوأ من الصمت لأنه يبني قرارًا
  /// على زمن باطل.
  ///
  /// **والفرق عن `checkProximityAfterMove` أن الترتيب هنا معكوس القصد:** هناك
  /// الحركة سببٌ والتحذير أثرها فيَتبعها؛ وهنا يجب أن يسبق التحذير الهجوم،
  /// لأن غرضه أن تُتاح للاعب فرصة التصرّف **قبل** أن يُصاب. فحجب التحذير إلى
  /// ما بعد الضربة يجعله إشعار وفاة لا فرصةً للهرب.
  async announceRangeAttack(guardian, runner) {
    if (!guardian || !runner || !(runner.health > 0)) return [];
    if (guardian.region !== runner.region) {
      this.resetProximity(runner);
      return [];
    }
    // **والمشتبَك يُسكَت ولا يُصفَّر** — نفس قاعدة `proximityNoticesForGuardianMove`:
    // اللاعب في وسط قتال قائم لا ينتفع بأرقام مسافات، وتصفيره كان سيجعل ما بعد
    // الاشتباك «أول دخول» فيُعلَن اقترابٌ والحارس يبتعد.
    if (this.isEngaged(runner.userId)) return [];
    const notice = this.proximityNoticeFor(runner, guardian);
    return notice ? [{ runnerId: runner.userId, notice }] : [];
  }

  async runBotRunner(bot) {
    if (this.game.planeDrop?.active) {
      if (!this.game.planeDrop.jumpedRunnerIds.includes(bot.userId)) {
        const spawn = spawnForRunner(this.game.planeDrop, bot.userId);
        bot.region = spawn.region;
        bot.distance = spawn.distance;
        bot.direction = spawn.direction;
        // **نفس تحصين ما بعد الهبوط للاعب البشري.** بلاها كان الحارس يستطيع
        // ضرب البوت في لحظة هبوطه، خلافاً لقاعدة POST_LANDING_GRACE_MS.
        bot.immuneUntil = now() + POST_LANDING_GRACE_MS;
        this.game.planeDrop.jumpedRunnerIds.push(bot.userId);
        await this.saveAndBroadcast("runner_jumped", {
          userId: bot.userId,
          region: bot.region,
          distance: bot.distance,
        });
        const activeRunners = Object.values(this.game.players).filter((p) => p.role === "runner" && p.health > 0);
        if (activeRunners.length > 0 && activeRunners.every((p) => this.game.planeDrop.jumpedRunnerIds.includes(p.userId))) {
          await this.finishPlaneDrop();
        }
      }
      return;
    }
    const guardian = this.game.players[this.game.guardianId];
    if (!guardian || guardian.health <= 0) return;
    const guardianHidden = guardian.cards?.invisibilityUntil &&
      guardian.cards.invisibilityUntil > now();
    if (guardianHidden && this.game.attackLock?.engagedRunnerId !== bot.userId) {
      await this.moveBot(bot, Math.random() < 0.5 ? "forward" : "backward", 1);
      return;
    }
    await this.releaseEncounterIfAbandoned();
    if (this.game.attackLock?.engagedRunnerId === bot.userId) {
      bot.direction = guardian.distance >= bot.distance ? "forward" : "backward";
      if (bot.cards?.attack > 0 && this.attackCooldownRemaining(bot) === 0) {
        await this.useAttack(bot);
      }
      return;
    }
    if (await this.tryBotClaimAirdrop(bot)) return;
    const rescueTarget = Object.values(this.game.players).find(
      (player) => player.role === "runner" && player.health > 0 &&
        player.userId !== bot.userId && this.isEngaged(player.userId) &&
        this.sameRegion(player, bot),
    );
    if (rescueTarget && bot.cards?.rescue > 0 && bot.botDifficulty === "hard") {
      await this.useRescue(bot, rescueTarget.userId);
      return;
    }
    if (bot.botDifficulty === "hard" && this.game.phase >= 4 &&
        bot.cards?.invisibility > 0 && !(bot.cards.invisibilityUntil > now()) &&
        guardian.region === bot.region && Math.abs(guardian.distance - bot.distance) <= 8) {
      await this.useInvisibility(bot);
      return;
    }
    if (bot.botDifficulty === "hard" && bot.cards?.speed > 0 && !(bot.cards.speedUntil > now())) {
      await this.useSpeed(bot);
    }
    if (guardian.region !== bot.region) {
      await this.moveBot(bot, "next_region", 1);
      return;
    }
    const gap = Math.abs(guardian.distance - bot.distance);
    const towardDirection = guardian.distance >= bot.distance ? "forward" : "backward";
    const awayDirection = towardDirection === "forward" ? "backward" : "forward";
    if (this.game.phase === 4 && !this.isEngaged(bot.userId)) {
      const claim = this.game.encounterClaim;
      if (claim && claim.userId !== bot.userId) {
        if (gap <= 10) {
          await this.moveBot(bot, awayDirection, bot.botDifficulty === "hard" ? 2 : 1);
          return;
        }
      } else if (!claim) {
        if (gap <= 6) {
          bot.direction = towardDirection;
          this.game.encounterClaim = { userId: bot.userId, claimedAt: now() };
          await this.saveAndBroadcast("encounter_claimed", { userId: bot.userId });
          if (bot.cards?.attack > 0 && this.attackCooldownRemaining(bot) === 0) {
            await this.useAttack(bot);
          }
          return;
        }
        if (gap <= 10) {
          await this.moveBot(bot, towardDirection, bot.botDifficulty === "hard" ? 2 : 1);
          return;
        }
      }
    }
    if (gap <= 10 && bot.cards?.attack > 0 && this.attackCooldownRemaining(bot) === 0) {
      bot.direction = towardDirection;
      await this.useAttack(bot);
      return;
    }
    await this.moveBot(bot, awayDirection, bot.botDifficulty === "hard" ? 2 : 1);
  }

  botDistanceTo(left, right) {
    const leftIdx = REGION_ORDER.indexOf(left.region);
    const rightIdx = REGION_ORDER.indexOf(right.region);
    if (leftIdx < 0 || rightIdx < 0) return Number.MAX_SAFE_INTEGER;
    const regionDistance = (rightIdx - leftIdx + REGION_ORDER.length) % REGION_ORDER.length;
    return regionDistance * 51 + Math.abs((left.distance ?? 0) - (right.distance ?? 0));
  }

  async releaseEngagementIfGuardianLeft(guardian) {
    if (!guardian || guardian.role !== "guardian") return;
    if (this.game.attackLock?.kind !== "engagement") return;
    const engagedRunner = this.game.players[this.game.attackLock.engagedRunnerId];
    if (!engagedRunner || engagedRunner.health <= 0 ||
        !this.sameRegion(guardian, engagedRunner) ||
        Math.abs(guardian.distance - engagedRunner.distance) > 3) {
      const runnerId = this.game.attackLock.engagedRunnerId;
      this.game.attackLock = null;
      await this.saveAndBroadcast("engagement_ended", { runnerId });
    }
  }

  async moveBot(bot, direction, distance) {
    if (direction === "next_region") {
      const index = REGION_ORDER.indexOf(bot.region);
      const prevBand = new Map(
        Object.values(this.game.players)
          .filter((p) => p.role === "runner")
          .map((p) => [p.userId, p.proximityBand ?? null]),
      );
      bot.region = REGION_ORDER[(index + 1) % REGION_ORDER.length];
      await this.releaseEngagementIfGuardianLeft(bot);
      // **ولا تُصفَّر مسافة البوت أيضاً.** كان `bot.distance = 0` هنا، وهو نفس
      // عطل مسار اللاعب. وتركُه كان سيُنتج **تفاوتاً بين اللاعب والبوت في
      // القواعد نفسها** — والبوت يُقارَن به اللاعب في `runBotRunner`، فتفاوت
      // القاعدة يفترق في القياس لا في السلوك فقط.
      const proximityNotices = await this.checkProximityAfterMove(bot);
      const bandReset = Object.values(this.game.players).some(
        (p) => p.role === "runner" && prevBand.get(p.userId) !== (p.proximityBand ?? null),
      );
      const events = [
        [
          "region_changed",
          {
            userId: bot.userId,
            role: bot.role,
            region: bot.region,
            surface: this.surfaceForRegion(bot.region),
            distance: bot.distance,
          },
        ],
        ...this.proximityNoticeEvents(proximityNotices),
      ];
      return this.emitEvents(events, {
        skipPersist: !bandReset && proximityNotices.length === 0,
        snapshotRecipients: [],
      });
    }
    const speedActive = Boolean(bot.cards?.speedUntil && bot.cards.speedUntil > now());
    let actual = speedActive ? 2 : distance;
    if (speedActive) {
      if (direction === "forward" && bot.distance === MAX_DISTANCE - 1) actual = 1;
      if (direction === "backward" && bot.distance === 1) actual = 1;
    }
    const delta = direction === "forward" ? actual : -actual;
    const next = bot.distance + delta;
    if (next < 0 || next > MAX_DISTANCE) {
      bot.direction = direction === "forward" ? "backward" : "forward";
      return this.moveBot(bot, bot.direction, 1);
    }
    const prevBand = new Map(
      Object.values(this.game.players)
        .filter((p) => p.role === "runner")
        .map((p) => [p.userId, p.proximityBand ?? null]),
    );
    bot.direction = direction;
    bot.distance = next;
    await this.releaseEngagementIfGuardianLeft(bot);
    const proximityNotices = await this.checkProximityAfterMove(bot);
    const bandReset = Object.values(this.game.players).some(
      (p) => p.role === "runner" && prevBand.get(p.userId) !== (p.proximityBand ?? null),
    );
    const stepProfile = bot.role === "guardian" ? this.guardianStepProfile(bot) : null;
    const events = [
      [
        "moved",
        {
          userId: bot.userId,
          role: bot.role,
          region: bot.region,
          surface: this.surfaceForRegion(bot.region),
          distance: bot.distance,
          direction: bot.direction,
          ...(stepProfile ? { stepProfile } : {}),
        },
      ],
      ...this.proximityNoticeEvents(proximityNotices),
    ];
    return this.emitEvents(events, {
      skipPersist: !bandReset && proximityNotices.length === 0,
      snapshotRecipients: [],
    });
  }

  async move(socket, payload, requestId) {
    const player = this.playerFor(socket);
    if (!player) return this.sendError(socket, "not_joined", "not_joined");
    if (player.health !== null && player.health <= 0) return this.sendError(socket, "player_eliminated", "player_eliminated");
    if (player.role === "spectator") return this.sendError(socket, "spectator_cannot_move", "spectator_cannot_move");
    if (player.role === "pending") return this.sendError(socket, "game_not_started", "game_not_started");
    if (this.game.planeDrop?.active) return this.sendError(socket, "plane_drop_in_progress", "plane_drop_in_progress");
    if (this.game.winnerId) return this.sendError(socket, "match_finished", "match_finished");
    if (!this.game.guardianId || !Object.values(this.game.players).some((p) => p.role === "runner" && p.health > 0)) return this.sendError(socket, "game_not_ready", "game_not_ready");
    await this.releaseEncounterIfAbandoned();
    if (this.game.phase === 4 && player.role === "runner" && this.game.encounterClaim && this.game.encounterClaim.userId !== player.userId) {
      const guardian = this.game.players[this.game.guardianId];
      const isCompetingForClaim = guardian && player.region === guardian.region && Math.abs(player.distance - guardian.distance) <= 6;
      if (isCompetingForClaim) return this.sendError(socket, "encounter_claimed", "encounter_claimed");
    }
    if (player.role === "runner" && this.isEngaged(player.userId)) {
      return this.sendError(socket, "engagement_disables_defense", "engagement_disables_defense");
    }
    if (requestId && player.lastRequestId === requestId) return this.sendError(socket, "duplicate_request", "duplicate_request");
    player.lastRequestId = requestId || null;
    if (!["forward", "backward", "next_region"].includes(payload.direction)) {
      return this.sendError(socket, "invalid_move", "invalid_move");
    }
    if (payload.direction === "next_region") {
      const index = REGION_ORDER.indexOf(player.region);
      const prevBand = player.proximityBand ?? null;
      const hadEngagement = this.game.attackLock?.kind === "engagement";
      player.region = REGION_ORDER[(index + 1) % REGION_ORDER.length];
      await this.releaseEngagementIfGuardianLeft(player);
      const proximityNotices = await this.checkProximityAfterMove(player);
      const bandChanged = prevBand !== (player.proximityBand ?? null) ||
        hadEngagement !== (this.game.attackLock?.kind === "engagement");
      const events = [
        [
          "region_changed",
          {
            userId: player.userId,
            role: player.role,
            region: player.region,
            surface: this.surfaceForRegion(player.region),
            distance: player.distance,
          },
        ],
        ...this.proximityNoticeEvents(proximityNotices),
      ];
      return this.emitEvents(events, {
        skipPersist: !bandChanged && proximityNotices.length === 0,
        snapshotRecipients: [player.userId],
      });
    }
    const distance = Number(payload.distance ?? 1);
    if (![1, 2].includes(distance)) return this.sendError(socket, "invalid_distance", "invalid_distance");
    const speedActive = Boolean(player.cards?.speedUntil && player.cards.speedUntil > now());
    if (distance === 2 && !speedActive) {
      return this.sendError(socket, "invalid_distance", "invalid_distance");
    }
    let actual = speedActive ? 2 : distance;
    if (speedActive) {
      if (payload.direction === "forward" && player.distance === MAX_DISTANCE - 1) actual = 1;
      if (payload.direction === "backward" && player.distance === 1) actual = 1;
    }
    const delta = payload.direction === "forward" ? actual : -actual;
    const next = player.distance + delta;
    if (next < 0 || next > MAX_DISTANCE) {
      return this.sendError(socket, "wall_collision", "wall_collision");
    }
    const prevBand = player.proximityBand ?? null;
    const hadEngagement = this.game.attackLock?.kind === "engagement";
    player.direction = payload.direction;
    player.distance = next;
    await this.releaseEngagementIfGuardianLeft(player);
    const proximityNotices = await this.checkProximityAfterMove(player);
    const bandChanged = prevBand !== (player.proximityBand ?? null) ||
      hadEngagement !== (this.game.attackLock?.kind === "engagement");
    const stepProfile = player.role === "guardian" ? this.guardianStepProfile(player) : null;
    const events = [
      [
        "moved",
        {
          userId: player.userId,
          role: player.role,
          region: player.region,
          surface: this.surfaceForRegion(player.region),
          distance: player.distance,
          direction: player.direction,
          ...(stepProfile ? { stepProfile } : {}),
        },
      ],
      ...this.proximityNoticeEvents(proximityNotices),
    ];
    return this.emitEvents(events, {
      skipPersist: !bandChanged && proximityNotices.length === 0,
      snapshotRecipients: [player.userId],
    });
  }

  async turnPlayer(socket, payload, requestId) {
    const player = this.playerFor(socket);
    if (!player) return this.sendError(socket, "not_joined", "not_joined");
    if (player.health !== null && player.health <= 0) return this.sendError(socket, "player_eliminated", "player_eliminated");
    if (player.role === "spectator") return this.sendError(socket, "spectator_cannot_move", "spectator_cannot_move");
    if (player.role === "pending") return this.sendError(socket, "game_not_started", "game_not_started");
    if (this.game.planeDrop?.active) return this.sendError(socket, "plane_drop_in_progress", "plane_drop_in_progress");
    if (this.game.winnerId) return this.sendError(socket, "match_finished", "match_finished");
    if (requestId && player.lastRequestId === requestId) return this.sendError(socket, "duplicate_request", "duplicate_request");
    player.lastRequestId = requestId || null;
    if (!["forward", "backward"].includes(payload.direction)) {
      return this.sendError(socket, "invalid_move", "invalid_move");
    }
    player.direction = payload.direction;
    await this.saveAndBroadcast(
      "turned",
      {
        userId: player.userId,
        role: player.role,
        direction: player.direction,
      },
      { skipPersist: true, snapshotRecipients: [player.userId] },
    );
  }

  useCard(socket, payload, requestId) {
    const player = this.playerFor(socket);
    // فُصل الفحصان ليتقدّم `player_eliminated`: كانا مدموجين مع `!player`،
    // وبعد د٤ صار المُقصى `spectator` فكان سيسقط في `not_allowed` العام.
    if (!player) return this.sendError(socket, "not_allowed", "not_allowed");
    if (player.health !== null && player.health <= 0) return this.sendError(socket, "player_eliminated", "player_eliminated");
    if (player.role === "spectator") return this.sendError(socket, "not_allowed", "not_allowed");
    if (this.game.planeDrop?.active) return this.sendError(socket, "plane_drop_in_progress", "plane_drop_in_progress");
    if (this.game.winnerId) return this.sendError(socket, "match_finished", "match_finished");
    if (!this.game.guardianId || !Object.values(this.game.players).some((p) => p.role === "runner" && p.health > 0)) return this.sendError(socket, "game_not_ready", "game_not_ready");
    if (requestId && player.lastRequestId === requestId) return this.sendError(socket, "duplicate_request", "duplicate_request");
    player.lastRequestId = requestId || null;
    const card = payload.card;
    if (!["attack", "rescue", "speed", "invisibility"].includes(card)) return this.sendError(socket, "unknown_card", "unknown_card");
    if (player.role === "runner" && this.isEngaged(player.userId) && card !== "attack") return this.sendErrorToPlayer(player.userId, "engagement_disables_defense", "engagement_disables_defense");
    // كان هنا `this.game.started = true;` — كتابة **لا أثر لها**: الفحص أعلاه
    // يشترط `this.game.guardianId`، ولا يُضبط `guardianId` إلا في `startMatch`
    // حيث تُضبط `started` معه. فالسطر يوهم بأن «استعمال بطاقة يُبدأ المباراة»،
    // وهو ما لم يحدث قطّ. وحُذف ليبقى `started` مكتوبةً في موضع واحد.
    if (card === "speed") return this.useSpeed(player);
    if (card === "invisibility") return this.useInvisibility(player);
    if (card === "rescue") return this.useRescue(player, payload.targetUserId);
    if (card === "attack") return this.useAttack(player, payload.targetUserId);
  }

  /// **التفعيل يُجدول انتهاءه بنفسه (د١٢).**
  ///
  /// كان `speedUntil` يُكتب هنا ولا يُجدَّل له استحقاق: `saveAndBroadcast` لا
  /// يجدول، و`scheduleNextAlarm` لا يعرف هذا الحقل. فالتأثير **ينتهي فعلاً** في
  /// الحساب (كل موضع يقرؤه يفحص `> now()`)، لكن **لا أحد يُبلَّغ** ولا يُمسح
  /// الحقل. وهذا هو الصنف نفسه الذي أنتج ع٣ (مهلة الإنزال بلا من ينفّذها):
  /// حالة زمنية تُكتب ولا تُجدَّل. فالنداء هنا ليس تجميلاً بل شرطُ وصول الحدث.
  useSpeed(player) {
    if (!player.cards || player.cards.speed < 1) return this.sendErrorToPlayer(player.userId, "out_of_cards", "out_of_cards");
    if (player.cards.speedUntil && player.cards.speedUntil > now()) {
      return this.sendErrorToPlayer(player.userId, "effect_already_active", "effect_already_active");
    }
    player.cards.speed -= 1;
    player.cards.speedUntil = now() + 120000;
    return this.saveAndBroadcast("speed_activated", { userId: player.userId, until: player.cards.speedUntil }).then(() => this.scheduleNextAlarm());
  }

  /// **بطاقة الاختفاء: للمرحلة، لا لعدد الهاربين.**
  ///
  /// `RULES.ar.md` §7: بطاقة اختفاء للهارب في المرحلة الرابعة وواحدة في
  /// الخامسة، ولا يملكها في المراحل ١-٣. والشرط هنا `phase >= 4` وحده — وهو
  /// مطابق لِما يمنحه `makeCards` بعد إصلاحه، ومطابق لِما تلمّح به الواجهة
  /// بعد إصلاحها. **وكانت المواضع الثلاثة تتفق على خطأ واحد:** `makeCards`
  /// تمنح الهارب الوحيد اختفاءً في المراحل ١-٣، والواجهة تلمّح له به، وهذا
  /// الشرط يرفضه — فيسمع اللاعب وعداً ثم رفضاً في الفعل نفسه.
  useInvisibility(player) {
    const runnerCanHide = player.role === "runner" && this.game.phase >= 4;
    const guardianCanHide = player.role === "guardian";
    if ((!runnerCanHide && !guardianCanHide) || !player.cards || player.cards.invisibility < 1) return this.sendErrorToPlayer(player.userId, "card_not_available", "card_not_available");
    if (player.cards.invisibilityUntil && player.cards.invisibilityUntil > now()) {
      return this.sendErrorToPlayer(player.userId, "effect_already_active", "effect_already_active");
    }
    player.cards.invisibility -= 1;
    player.cards.invisibilityUntil = now() + 60000;
    return this.saveAndBroadcast("invisibility_activated", { userId: player.userId, until: player.cards.invisibilityUntil }).then(() => this.scheduleNextAlarm());
  }

  /// **الموضع الواحد الذي يُنهي تأثيراً زمنياً (د١٢).**
  ///
  /// والدليل على أن الحدثين **مقصودان** لا مخترعان: العميل يربط
  /// `invisibility_expired` بـ`invisibility_end.wav` و`speed_expired`
  /// بـ`speed_end.wav` — وملفّان بهذين الاسمين موجودان فعلاً في
  /// `assets/audio/games/dark-island/` **ولا يُشغَّلان قطّ**، لأن الخادم لا
  /// يُصدر الحدثين أصلاً. فالنقص من طرف الخادم وحده، والصوت مربوط ينتظر.
  ///
  /// والمسح **داخل** هذه الدالة لا عند المنادي: لأن الاستحقاق المنتهي يبقى
  /// أصغر عنصر في `scheduleNextAlarm`، فإن بقي الحقل بعد الإبلاغ عاد الإنذار
  /// إلى اللحظة نفسها في كل مرة ⇒ **عاصفة إنذارات** لا تنتهي. فالمسح شرطٌ
  /// لصحّة الجدولة، لا تنظيفاً.
  ///
  /// **وحدّ هذه الدالة اليوم: الانتهاء بالمهلة وحده.** والاختفاء ينتهي أيضاً
  /// بمهاجمة صاحبه (`useAttack` و`clearInvisibilityIfGuardian` يمحوان الحقل
  /// بصمت) — وهو **قرار معلّق** لا سهو، انظر ع٧ في تقرير المشاكل.
  expireEffect(player, effect) {
    if (!player?.cards) return Promise.resolve();
    const field = effect === "speed" ? "speedUntil" : "invisibilityUntil";
    if (!player.cards[field]) return Promise.resolve();
    player.cards[field] = null;
    return this.saveAndBroadcast(`${effect}_expired`, { userId: player.userId });
  }

  useRescue(player, targetUserId) {
    if (this.game.phase >= 4 || player.role !== "runner" || !player.cards || player.cards.rescue < 1) return this.sendErrorToPlayer(player.userId, "rescue_unavailable", "rescue_unavailable");
    if (!targetUserId || targetUserId === player.userId) return this.sendErrorToPlayer(player.userId, "self_rescue_rejected", "self_rescue_rejected");
    const target = this.game.players[targetUserId];
    if (!target || target.role !== "runner" || !this.isEngaged(targetUserId)) return this.sendErrorToPlayer(player.userId, "no_rescue_target", "no_rescue_target");
    if (!this.sameRegion(player, target)) return this.sendErrorToPlayer(player.userId, "rescue_out_of_range", "rescue_out_of_range");
    player.cards.rescue -= 1;
    target.health = Math.max(1, target.health || 1);
    target.region = "center";
    target.distance = 0;
    this.resetProximity(target);
    this.game.attackLock = null;
    this.game.encounterClaim = null;
    return this.saveAndBroadcast("runner_rescued", { rescuerId: player.userId, targetUserId, safeRegion: target.region, safeDistance: target.distance });
  }

  /// **المهلة المتبقية على اللاعب قبل أن يُقبل هجومه — بالميلي ثانية.**
  ///
  /// اللعبة تعتمد قفلين متوازيين على الهجوم، وكلاهما ٢٠٠٠ مللي:
  /// ١) `player.lastAttackAt` — يمنع اللاعب نفسه من الهجوم مرّتين متتاليتين.
  /// ٢) `game.attackLock.kind === "attack"` — يمنع تسليط هجومين على الحارسة في
  ///    اللحظة نفسها (وهو أيضاً ما يحرس `RULES.ar.md` §10: «لا يسمح الخادم
  ///    بتراكم هجمات متزامنة على الحارسة»).
  ///
  /// **والقفلان مضمونهما الزمني واحد، فالمدة المُعلَنة هي الأقصى بينهما** —
  /// لا أحد منهما منفرداً. إعلانُ أحدهما فقط كان يترك اللاعب معلّقاً: يقول له
  /// الخادم «بقي ٤٠٠ مللي»، فيسحب فيقع على القفل الآخر.
  attackCooldownRemaining(player) {
    let remaining = 0;
    if (player.lastAttackAt) {
      remaining = Math.max(remaining, 2000 - (now() - player.lastAttackAt));
    }
    if (player.role !== "guardian" && this.game.attackLock?.kind === "attack" && this.game.attackLock.until) {
      remaining = Math.max(remaining, this.game.attackLock.until - now());
    }
    if (remaining <= 0) return 0;
    return Math.ceil(remaining);
  }

  async useAttack(player, targetUserId = null) {
    if (!player.cards || player.cards.attack < 1) return this.sendErrorToPlayer(player.userId, "out_of_cards", "out_of_cards");
    // **ومهلة الهجوم تُعلَن بالمدة المتبقية لا بجملة صامتة.**
    // كان الرفض هنا `one_attack_locked` **بلا أي حِمل ولا أي حدث**، فالتسلسل
    // الواقعي — تهجم بنجاح، فيبدأ الاشتباك فورًا، فتسحب للأسفل مرة أخرى — كان
    // يقع **قبل أي بثّ**، فلا يسمع اللاعب لا صوت إطلاق ولا صوت رفض. والقياس:
    // `الأحداث الجديدة = []` ونصٌّ يقول «انتظر ثانيتين» وهو لا يعرف كم مضى.
    // والأثر على لاعب كفيف أنه يظنّ الاشتباك عطّل هجومه فيكفّ عن المحاولة —
    // والمهلة هي مخارجُه الوحيدة في المراحل ١-٣.
    // فالمدة المتبقية تُحسب الآن وتُرسل، والصوت يأتي من رمز الرفض نفسه في
    // `game_panel.dart` (`runner_attack_reject.wav`) لا من حدث جديد.
    const attackLockLeft = this.attackCooldownRemaining(player);
    if (attackLockLeft > 0) {
      return this.sendErrorToPlayer(player.userId, "one_attack_locked", "one_attack_locked", {
        retryAfterMs: attackLockLeft,
      });
    }
    const guardian = this.game.players[this.game.guardianId];
    if (!guardian) return this.sendErrorToPlayer(player.userId, "guardian_unavailable", "guardian_unavailable");

    if (player.role === "guardian") {
      const target = this.selectGuardianAttackTarget(player, targetUserId);
      if (!target) return this.sendErrorToPlayer(player.userId, "no_attack_target", "no_attack_target");
      // **ولا هجوم بعيد داخل فترة تحصين الهدف.** الهجوم البعيد مدى آخر
      // (١٠ أمتار) لا يحتاج اقتراباً، فبدون هذا الفحص يبقى مخرج كامل من
      // مخارج الإقصاء مفتوحاً في اللحظة التي وُضع التحصين لأجلها.
      if (immunityActive(target)) return this.sendErrorToPlayer(player.userId, "no_attack_target", "no_attack_target");
      if (!this.sameRegion(player, target) || Math.abs(player.distance - target.distance) > 10) {
        return this.sendErrorToPlayer(player.userId, "attack_out_of_range", "attack_out_of_range");
      }
      if (!this.facing(player, target)) {
        return this.sendErrorToPlayer(player.userId, "attack_wrong_direction", "attack_wrong_direction");
      }
      const hadInvisibility = Boolean(player.cards.invisibilityUntil && player.cards.invisibilityUntil > now());
      const meleeRange = Math.abs(player.distance - target.distance) <= 3;
      player.cards.attack -= 1;
      this.clearInvisibilityIfGuardian(player);
      player.lastAttackAt = now();
      const damage = player.cards.attackDamage || 1;
      target.health = Math.max(0, target.health - damage);
      const launchData = {
        guardianId: player.userId,
        runnerId: target.userId,
        region: target.region,
        distance: Math.abs(player.distance - target.distance),
        damage,
      };
      const struckData = {
        guardianId: player.userId,
        runnerId: target.userId,
        remainingHealth: target.health,
      };
      const expiryPrefix = hadInvisibility ? [["invisibility_expired", { userId: player.userId }]] : [];
      if (target.health === 0) {
        await this.emitEvents([
          ...expiryPrefix,
          ["guardian_attack_launched", launchData],
          ["runner_struck_by_guardian", struckData],
        ]);
        return this.runnerDefeated(target.userId);
      }
      await this.emitEvents([
        ...expiryPrefix,
        ["guardian_attack_launched", launchData],
        ["runner_struck_by_guardian", struckData],
      ]);
      // Skill-based melee engagement (Idea 2): Guardian initiates grapple engagement
      // only upon landing a close-range strike (<= 3m) against an eligible runner.
      if (meleeRange && !this.game.attackLock?.engagedRunnerId && !immunityActive(target)) {
        await this.startEngagement(target.userId);
      }
      return;
    }

    if (targetUserId !== null && targetUserId !== this.game.guardianId) return this.sendErrorToPlayer(player.userId, "friendly_fire_disabled", "friendly_fire_disabled");
    await this.releaseEncounterIfAbandoned();
    let autoClaimPhase4 = false;
    if (this.game.phase === 4 && this.game.encounterClaim?.userId !== player.userId && !this.isEngaged(player.userId)) {
      const canClaimWithinSix =
        !this.game.encounterClaim &&
        this.sameRegion(player, guardian) &&
        this.facing(player, guardian) &&
        Math.abs(player.distance - guardian.distance) <= 6;
      if (!canClaimWithinSix) {
        return this.sendErrorToPlayer(player.userId, "encounter_not_available", "encounter_not_available");
      }
      autoClaimPhase4 = true;
    }
    // **والقفل المنتهي يُمسح قبل الفحص، لا يُرفض.** كان الفحص التالي يرفض أي
    // هجوم لمجرّد أن `attackLock.kind === "attack"`، **دون أن ينظر في `until`**.
    // وفي مباراة بلا بوتات لا شيء يُنفّذ `_alarm` بعد ثانيتَي القفل: `useAttack`
    // لم تكن تُجدول إنذاراً أصلاً (`emitEvents` تبثّ ولا تجدول)، و`scheduleBotAction`
    // تعود فوراً عند غياب البوتات. فالقفل يبقى في الحالة أبداً، ويُرفض كل هجوم
    // بعده بـ`retryAfterMs: 0` — أي برسالة تقول «انتظر صفراً» ثم لا يقبل شيئاً.
    // والأثر على لاعب كفيف أنه يفقد مخرجه الوحيد للهجوم في المراحل ١-٣ بعد
    // ضربة واحدة، ولا يسمع سبباً مفهوماً.
    if (this.game.attackLock?.kind === "attack" && now() >= (this.game.attackLock.until || 0)) {
      this.game.attackLock = null;
    }
    if (this.game.attackLock?.kind === "attack") {
      const lockLeft = Math.max(0, (this.game.attackLock.until || 0) - now());
      return this.sendErrorToPlayer(player.userId, "one_attack_locked", "one_attack_locked", {
        retryAfterMs: lockLeft,
      });
    }
    if (!this.sameRegion(player, guardian)) return this.sendErrorToPlayer(player.userId, "attack_wrong_region", "attack_wrong_region");
    const engagedCounterattack = this.isEngaged(player.userId) && Math.abs(player.distance - guardian.distance) <= 3;
    if (engagedCounterattack) {
      player.direction = guardian.distance >= player.distance ? "forward" : "backward";
    } else if (!this.facing(player, guardian)) {
      return this.sendErrorToPlayer(player.userId, "attack_wrong_direction", "attack_wrong_direction");
    }
    if (Math.abs(player.distance - guardian.distance) > 10) return this.sendErrorToPlayer(player.userId, "attack_out_of_range", "attack_out_of_range");
    if (this.game.attackLock?.kind === "engagement" && !this.isEngaged(player.userId)) return this.sendErrorToPlayer(player.userId, "guardian_engaged", "guardian_engaged");

    if (autoClaimPhase4) {
      this.game.encounterClaim = { userId: player.userId, claimedAt: now() };
    }
    const runnerWasHidden = Boolean(player.cards.invisibilityUntil && player.cards.invisibilityUntil > now());
    const guardianWasHidden = Boolean(guardian.cards?.invisibilityUntil && guardian.cards.invisibilityUntil > now());
    const wasEngagedCounter = this.isEngaged(player.userId);
    player.cards.attack -= 1;
    if (player.cards.invisibilityUntil) player.cards.invisibilityUntil = null;
    player.lastAttackAt = now();
    guardian.health = Math.max(0, guardian.health - player.cards.attackDamage);
    this.clearInvisibilityIfGuardian(guardian);
    const launchData = {
      attackerId: player.userId,
      region: guardian.region,
      distance: Math.abs(player.distance - guardian.distance),
      damage: player.cards.attackDamage,
    };
    const claimPrefix = autoClaimPhase4
      ? [["encounter_claimed", { userId: player.userId }]]
      : [];
    const invisPrefix = [
      ...(runnerWasHidden ? [["invisibility_expired", { userId: player.userId }]] : []),
      ...(guardianWasHidden ? [["invisibility_expired", { userId: guardian.userId }]] : []),
    ];
    if (guardian.health === 0) {
      await this.emitEvents([
        ...claimPrefix,
        ...invisPrefix,
        ["runner_attack_launched", launchData],
        ["guardian_damaged", {
          attackerId: player.userId,
          damage: player.cards.attackDamage,
          remaining: guardian.health,
        }],
      ]);
      return this.guardianDefeated(player.userId);
    }
    // Engaged counterattack (Idea 3): a successful counter-strike breaks the grapple
    // and knocks the Guardian back 5m away from the runner.
    const counterBreakEvents = [];
    if (wasEngagedCounter) {
      const awaySign = guardian.distance > player.distance
        ? 1
        : (guardian.distance < player.distance
          ? -1
          : (player.direction === "forward" ? 1 : -1));
      guardian.distance = Math.max(0, Math.min(50, guardian.distance + awaySign * 5));
      this.game.attackLock = { kind: "attack", userId: player.userId, until: now() + 2000 };
      counterBreakEvents.push([
        "engagement_ended",
        { runnerId: player.userId, reason: "counterattack", knockback: 5 },
      ]);
    } else if (this.game.attackLock?.kind !== "engagement") {
      this.game.attackLock = { kind: "attack", userId: player.userId, until: now() + 2000 };
    }
    // **والقفل الجديد يُجدَّل لا يُترك للصدفة.** `emitEvents` تبثّ وتحفظ ولا
    // تُجدول؛ فبلا هذا النداء لا يصل `_alarm` في مباراة بلا بوتات، فلا يُبثّ
    // `attack_available` ولا يُمسح القفل — وهو أصل التجمّد أعلاه. والنداء هنا
    // **بعد** ضبط `until` حتى يدخل الموعد في `Math.min` في `scheduleNextAlarm`.
    await this.emitEvents([
      ...claimPrefix,
      ...invisPrefix,
      ["runner_attack_launched", launchData],
      ["guardian_damaged", {
        attackerId: player.userId,
        damage: player.cards.attackDamage,
        remaining: guardian.health,
      }],
      ...counterBreakEvents,
    ]);
    return this.scheduleNextAlarm();
  }

  selectGuardianAttackTarget(guardian, targetUserId) {
    if (targetUserId) {
      const target = this.game.players[targetUserId];
      // **المُحصَّن ليس هدفاً حتى بالاختيار الصريح.** والفحص هنا لا في
      // `useAttack` وحدها، لأن `checkProximityAfterMove` تختار هدفاً بنفسها
      // ثم تُشعل اشتباكاً — فلو تُرك الاختيار بلا تصفية لعاد الإقصاء من الباب
      // الذي أُغلق لتوّه.
      if (immunityActive(target)) return null;
      return target?.role === "runner" && target.health > 0 ? target : null;
    }
    const engaged = this.game.attackLock?.engagedRunnerId ? this.game.players[this.game.attackLock.engagedRunnerId] : null;
    if (engaged && engaged.health > 0 && !immunityActive(engaged)) return engaged;
    return Object.values(this.game.players)
      .filter(
        (p) =>
          p.role === "runner" &&
          p.health > 0 &&
          !immunityActive(p) &&
          this.sameRegion(guardian, p) &&
          (!isHiddenRunner(p) || (Math.abs(p.distance - guardian.distance) <= 3 && this.facing(guardian, p))),
      )
      .sort((a, b) => Math.abs(a.distance - guardian.distance) - Math.abs(b.distance - guardian.distance))[0] || null;
  }

  async guardianDefeated(attackerId) {
    const defeatedPhase = this.game.phase;
    if (defeatedPhase === 5) {
      this.clearMatchTimers();
      this.game.winnerId = attackerId;
      this._lastArmedAlarmAt = 0;
      await this.state.storage.deleteAlarm?.();
      return this.emitEvents([
        ["guardian_defeated", { attackerId, phase: defeatedPhase }],
        ["match_won", { winnerId: attackerId, winnerRole: "runner", reason: "final_guardian_defeated" }],
      ]);
    }

    if (defeatedPhase === 4) {
      const finalistId = attackerId;
      this.game.phase = 5;
      this.game.finalistId = finalistId;
      this.game.attackLock = null;
      this.game.encounterClaim = null;
      const guardian = this.game.players[this.game.guardianId];
      for (const p of Object.values(this.game.players)) {
        if (p.role !== "runner") continue;
        if (p.userId === finalistId) {
          p.health = phaseRunnerHealth(5);
          p.cards = makeCards(5, 1, "runner");
          p.region = "north";
          p.distance = 0;
          p.direction = "forward";
          this.resetProximity(p);
        } else {
          // **وهذا هو الموضع الشاذّ الذي كان يُبقي الدور `"runner"`.** فغير
          // المتأهّل في المرحلة ٤ كان يُقصى حياةً لا دوراً، فيظهر حيّاً في
          // استعلام الحارسة، ويُسمع صوت فوز دوره. و`markRunnerEliminated`
          // تجعل أثره كأثر أي مُقصى آخر — وهو قرار المالك د٤: «متفرّج كأي مُقصى».
          this.markRunnerEliminated(p);
          this.resetProximity(p);
        }
      }
      if (guardian) {
        guardian.health = phaseGuardianHealth(5, 1);
        guardian.cards = makeCards(5, 1, "guardian");
        guardian.region = INITIAL_SPAWN_CONFIG.guardian.region;
        guardian.distance = INITIAL_SPAWN_CONFIG.guardian.distance;
        guardian.direction = INITIAL_SPAWN_CONFIG.guardian.direction;
        this.resetProximity(guardian);
      }
      await this.emitEvents([
        ["guardian_defeated", { attackerId, phase: defeatedPhase }],
        ["finalist_qualified", { finalistId, phase: 5 }],
        ["final_start", { finalistId, phase: 5 }],
      ]);
      return this.scheduleNextAlarm();
    }

    this.game.phase = defeatedPhase + 1;
    this.game.attackLock = null;
    this.game.encounterClaim = null;
    this.game.airdrop = null;
    this.game.airdropSpawnAt = null;
    const guardian = this.game.players[this.game.guardianId];
    const runnerCount = Object.values(this.game.players).filter((p) => p.role === "runner" && p.health > 0).length;
    if (guardian) {
      guardian.health = phaseGuardianHealth(this.game.phase, runnerCount);
      guardian.cards = makeCards(this.game.phase, runnerCount, "guardian");
      guardian.region = INITIAL_SPAWN_CONFIG.guardian.region;
      guardian.distance = INITIAL_SPAWN_CONFIG.guardian.distance;
      guardian.direction = INITIAL_SPAWN_CONFIG.guardian.direction;
      this.resetProximity(guardian);
    }
    let runnerIdx = 0;
    for (const p of Object.values(this.game.players)) {
      if (p.role === "runner" && p.health > 0) {
        p.health = phaseRunnerHealth(this.game.phase);
        p.cards = makeCards(this.game.phase, runnerCount, "runner");
        const spawn = INITIAL_SPAWN_CONFIG.runners[runnerIdx % INITIAL_SPAWN_CONFIG.runners.length];
        p.region = spawn.region;
        p.distance = spawn.distance;
        p.direction = spawn.direction;
        this.resetProximity(p);
        runnerIdx += 1;
      }
    }
    this.scheduleAirdrop(this.game.phase);
    await this.emitEvents([
      ["guardian_defeated", { attackerId, phase: defeatedPhase }],
      ["phase_started", { phase: this.game.phase, guardianHealth: guardian?.health ?? phaseGuardianHealth(this.game.phase, runnerCount), attackerId }],
    ]);
    return this.scheduleNextAlarm();
  }

  surfaceForRegion(region) {
    switch (region) {
      case "south": return "wet";
      case "west": return "stone";
      case "east":
      case "north": return "grass";
      case "center":
      default: return "stone";
    }
  }

  guardianStepProfile(guardian) {
    if (guardian.cards?.speedUntil && guardian.cards.speedUntil > now()) return "run";
    const nearest = Object.values(this.game.players)
      .filter((p) => p.role === "runner" && p.health > 0 && p.region === guardian.region)
      .reduce((best, runner) => Math.min(best, Math.abs(runner.distance - guardian.distance)), Infinity);
    return nearest <= 10 ? "near" : "far";
  }

  /// **يُصفّر سلّم الاقتراب بلا إعلان.**
  ///
  /// **ويُستدعى عند الخروج من منطقة الحارس:** المسافة بين موضعين في منطقتين
  /// مختلفتين **لا معنى لها** (`Math.abs` لرقمين يقيسان مسارين منفصلين)،
  /// فإعلان «ابتعاد» هنا كذب صريح — الحارس قد يكون واقفاً عند حدّ منطقته تماماً.
  ///
  /// **والتصفير لازم لا تجميلي:** بلا تصفير يبقى النطاق القديم محفوظاً، فإذا
  /// عاد الحارس إلى المنطقة أُعلن «ابتعاد» **في لحظة العودة** — أي عكس الخبر
  /// الصحيح تماماً. وهذا أسوأ من الصمت.
  resetProximity(player) {
    if (!player) return;
    player.proximityBand = null;
    player.proximityRetreatAnnounced = false;
  }

  /// **أضيق نطاق يقع فيه اللاعب، أو `null` إن كان خارج السلّم (> ١٠ أمتار).**
  ///
  /// **والمرور معكوس على قصد:** `PROXIMITY_BANDS` مرتّبة من الأبعد إلى الأقرب
  /// (١٠ · ٨ · ٥)، فالمرور عليها **من آخرها** يعطي أضيق نطاق مطابق. ولو مرّ
  /// عليها من أولها لَعاد `10` عند مسافة ٤ أمتار (لأن `4 <= 10` صحيحة) —
  /// أي أن اللاعب على بعد خطوة من الاشتباك يُخبَر أنه على عشرة أمتار.
  proximityBandFor(distance) {
    if (!Number.isFinite(distance)) return null;
    for (let i = PROXIMITY_BANDS.length - 1; i >= 0; i -= 1) {
      if (distance <= PROXIMITY_BANDS[i]) return PROXIMITY_BANDS[i];
    }
    return null;
  }

  /// **يحدّث سلّم الاقتراب ويُرجع الإعلان الواجب، أو `null` إن لا إعلان.**
  ///
  /// **ولا يُعلن إلا عند تغيّر النطاق.** وهذا هو الفرق بين تحذير ومصدر إزعاج:
  /// الحارس يتحرك كل ثانية تقريباً، فلو أُعلن عند كل حركة لَغرق اللاعب الكفيف
  /// في كلام لا يتوقف، وضاع الصوت الذي يحمل المعلومة الجديدة بين تكرارها.
  /// والقياس على السلّم: مسافة تتراوح بين ١٠ و٥ أمتار تُنتج **ثلاثة إعلانات**
  /// على الأكثر، لا ثلاثين.
  ///
  /// **والاتجاهان يُعلنان بقصّة مختلفة:**
  /// - **اقتراب** (نطاق أضيق، أو أول دخول إلى السلّم): «تحذير: الحارس يقترب».
  /// - **ابتعاد** (نطاق أوسع، أو خروج من السلّم): إعلان **واحد** ثم صمت.
  ///   و«واحد» هنا حرفيّة لا تقديرية: `proximityRetreatAnnounced` يمنع
  ///   التكرار، فتراجعٌ من ٥ إلى ما بعد ١٠ أمتار (ثلاثة تغيّرات) يُعلَن مرة.
  ///
  /// **وأول دخول يُعدّ اقتراباً** لأن اللاعب كان — قبل لحظة — بلا أي معلومة عن
  /// قرب الحارس، ولأن الدخول إلى السلّم نفسه يعني أن المسافة نزلت إلى ١٠ أو أقل.
  proximityNoticeFor(runner, guardian) {
    if (!guardian || !(guardian.health > 0) || guardian.region !== runner.region) {
      this.resetProximity(runner);
      return null;
    }
    const distance = Math.abs(guardian.distance - runner.distance);
    const band = this.proximityBandFor(distance);
    const previous = runner.proximityBand ?? null;
    if (band === previous) return null;
    runner.proximityBand = band;
    if (band !== null && (previous === null || band < previous)) {
      runner.proximityRetreatAnnounced = false;
      return { kind: "approach", band, distance };
    }
    if (runner.proximityRetreatAnnounced) return null;
    runner.proximityRetreatAnnounced = true;
    return { kind: "retreat", band, distance };
  }

  /// **كل إعلانات الاقتراب الواجبة بعد حركة الحارس.**
  ///
  /// **والمسح شامل لا مقصور على الهدف.** من يقترب منه الحارس ليس بالضرورة من
  /// سيقع عليه الاشتباك: الحارس قد يكون بين هاربين، والتحذير يخصّ **كل من صار
  /// الحارس في نطاقه**. وحصرُه في `target` كان سيُبقي التحذير صامتاً في
  /// الحالة الأكثر شيوعاً — الحارس يمشي نحو هاربٍ آخر في منطقة فيها غيره.
  ///
  /// **ومن كان في منطقة أخرى يُصفَّر سلّمه صامتاً** (داخل `proximityNoticeFor`)،
  /// وهذا هو ما يجعل خروج الحارس من المنطقة **لا** يُعلَن «ابتعاداً» كاذباً.
  proximityNoticesForGuardianMove(guardian) {
    const notices = [];
    for (const runner of Object.values(this.game.players)) {
      if (runner.role !== "runner" || !(runner.health > 0)) continue;
      // **والمشتبَك يُسكَت ولا يُصفَّر** — التفصيل في موضع نداءه من حركة الهارب.
      if (this.isEngaged(runner.userId)) continue;
      const notice = this.proximityNoticeFor(runner, guardian);
      if (notice) notices.push({ runnerId: runner.userId, notice });
    }
    return notices;
  }

  /// **يفحص الاشتباك والاقتراب معاً، ويُرجع إعلانات الاقتراب الواجبة.**
  ///
  /// **ولماذا يُرجع ولا يبثّ بنفسه؟** لأنها تُنادى **قبل** حدث الحركة الذي
  /// سبّبها (`moved` · `region_changed`). فلو بثّت لسمع اللاعب «الحارس يقترب»
  /// **ثم** سمع خطوته هو — أي تحذيراً يسبق سببه. فيُرجع الإعلانات، ويبثّها
  /// المنادي **بعد** حدث الحركة، فيقع التحذير في موضعه من الزمن.
  ///
  /// **والقيمة المُرجَعة مصفوفة دائماً** (لا `undefined`) لأن المنادي يمرّ
  /// عليها، فمسار `return;` عارٍ كان سيُسقطه بـ`TypeError` في أوّل حركة.
  async checkProximityAfterMove(player) {
    const guardian = this.game.players[this.game.guardianId];
    if (!guardian || guardian.health <= 0) return [];
    if (player.role === "guardian") {
      return this.proximityNoticesForGuardianMove(guardian);
    }
    if (player.role !== "runner") return [];
    if (guardian.region !== player.region) {
      this.resetProximity(player);
      return [];
    }
    const distance = Math.abs(guardian.distance - player.distance);
    if (this.game.phase === 4 && distance <= 6 && this.facing(player, guardian) && !this.game.encounterClaim) {
      this.game.encounterClaim = { userId: player.userId, claimedAt: now() };
      await this.saveAndBroadcast("encounter_claimed", { userId: player.userId });
    }
    if (this.isEngaged(player.userId)) {
      return [];
    }
    const notice = this.proximityNoticeFor(player, guardian);
    return notice ? [{ runnerId: player.userId, notice }] : [];
  }

  /// **يبثّ إعلانات الاقتراب — لكل هاربٍ إعلانه وحده.**
  ///
  /// **ولماذا لكل هارب وحده؟** لأن المعلومة **شخصية**: «الحارس على ٨ أمتار منك»
  /// صحيحة لها ربٌّ واحد. وبثّها للجميع يجعل هارباً في الطرف الآخر من الجزيرة
  /// يسمع تحذيراً لا يخصّه — وهذا أسوأ من الصمت، لأنه يعلّمه أن يخاف ممّن لا
  /// يقترب منه. والتوجيه يتمّ في `eventDataForRecipient` (تُرجع `null` لغير
  /// صاحبها فتُتخطّى المقبس أصلاً، لا يُرسَل إليه حدث فارغ).
  ///
  /// **و`saveAndBroadcast` لا `broadcastEvent` وحدها** لأن النطاق الجديد يجب أن
  /// **يُحفظ**: الكائن يُخرَج من الذاكرة بين الحركات، ولو بقي النطاق في الذاكرة
  /// وحدها لأُعيد الإعلان نفسه بعد كل استيقاظ — وهو العطل الذي بُني عليه
  /// إصلاح `goalball_match.js` نفسه.
  proximityNoticeEvents(notices) {
    if (!notices || !notices.length) return [];
    return notices.map(({ runnerId, notice }) => [
      "guardian_proximity",
      {
        userId: runnerId,
        kind: notice.kind,
        band: notice.band,
        distance: Math.round(notice.distance),
      },
    ]);
  }

  async broadcastProximityNotices(notices) {
    if (!notices || !notices.length) return;
    await this.emitEvents(this.proximityNoticeEvents(notices));
  }

  async releaseEncounterIfAbandoned() {
    const claim = this.game.encounterClaim;
    if (!claim) return;
    const claimant = this.game.players[claim.userId];
    const guardian = this.game.players[this.game.guardianId];
    if (!claimant || !guardian || claimant.health <= 0 || claimant.region !== guardian.region || Math.abs(claimant.distance - guardian.distance) > 8) {
      this.game.encounterClaim = null;
      await this.saveAndBroadcast("encounter_released", { userId: claim.userId });
    }
  }

  async startEngagement(runnerId) {
    if (this.isEngaged(runnerId)) return;
    if (this.game.attackLock && this.game.attackLock.engagedRunnerId) return;
    // **ولا اشتباك داخل فترة التحصين.** الفحص هنا لا في `checkProximityAfterMove`
    // وحده، لأن الاشتباك له مدخلان: الحركة، والإنذار الدوري (`applyStrikeIfDue`
    // عبر `_alarm`). فحصُ مدخل واحد يترك الباب الآخر مفتوحاً.
    const target = this.game.players[runnerId];
    if (immunityActive(target)) return;
    // **والضربة الأولى بعد مهلة كاملة، لا في اللحظة صفر.**
    // كان `nextStrikeAt: now()` مع نداء `applyStrikeIfDue()` بعده مباشرة،
    // و`applyStrikeIfDue` تشترط `now() < lock.nextStrikeAt` للانسحاب — فالشرط
    // `now() < now()` كاذب، فتقع الضربة الأولى **داخل `startEngagement` نفسه**.
    // القياس قبل الإصلاح: هارب صحيحه ٣ يُصاب مرّتين في اللحظة صفر ولحظة ٢٠٠٠،
    // ويموت في ٤٠٠٠ مللي بدل ٦٠٠٠ الموثّقة في `RULES.ar.md` §6 («سلسلة من ثلاث
    // ضربات بفاصل ثانيتين»). والأثر على لاعب كفيف أسوأ من رقم: هو لا يرى شريط
    // صحة، فإحساسه «مِتُّ في ثانية» صحيح مقابل ما تُصرّح به القواعد.
    // فالمهلة تُحسب الآن من لحظة الإعلان، ويُترك `applyStrikeIfDue` بلا نداء
    // فوري: المنبّه وحده هو من يضرب، فيقع التوقيت ٢٠٠٠ · ٤٠٠٠ · ٦٠٠٠.
    const firstStrikeAt = now() + ENGAGEMENT_STRIKE_INTERVAL_MS;
    this.game.attackLock = { kind: "engagement", engagedRunnerId: runnerId, strike: 0, nextStrikeAt: firstStrikeAt };
    await this.saveAndBroadcast("engagement_started", { runnerId });
    // **والإنذار من الموضع الواحد لا من هنا.** كان `setAlarm(firstStrikeAt)`
    // مباشراً، فإذا كان في الحالة استحقاق أقرب (صندوق إمداد، أو مهلة إنزال)
    // محاه هذا السطر: خانة الإنذار واحدة. و`scheduleNextAlarm` تأخذ الأقرب بين
    // الجميع، فتُبقي الضربة الأولى في موعدها ولا تُلغي غيرها.
    await this.scheduleNextAlarm();
  }

  async applyStrikeIfDue() {
    if (!this.game.started || this.game.winnerId) return;
    const lock = this.game.attackLock;
    if (!lock || !lock.engagedRunnerId || now() < lock.nextStrikeAt) return;
    const runner = this.game.players[lock.engagedRunnerId];
    const guardian = this.game.players[this.game.guardianId];
    if (!runner || runner.health <= 0 || !guardian || guardian.health <= 0) {
      // **الهارب المشتبك لم يعد موجوداً (أُزيل أو أُقصي من مسار آخر):**
      // بقاء القفل كان يُبقي الإنذارات تتكرر بلا فائدة ويمنع أي اشتباك جديد.
      this.game.attackLock = null;
      await this.saveAndBroadcast("engagement_ended", { runnerId: lock.engagedRunnerId });
      return;
    }
    if (!this.sameRegion(guardian, runner) || Math.abs(guardian.distance - runner.distance) > 3) {
      this.game.attackLock = null;
      await this.saveAndBroadcast("engagement_ended", { runnerId: runner.userId });
      return;
    }
    // **والتحصين يُلغي الاشتباك ولا يُجمّده.** لو انتظرناه لبقيت الحارسة
    // ملتصقة بالهارب وتنقضّ عليه في اللحظة التي ينتهي فيها التحصين — أي أن
    // المنحة تصير تأجيلاً لا حماية. فالإلغاء يعيده إلى موقف البداية.
    if (immunityActive(runner)) {
      this.game.attackLock = null;
      await this.saveAndBroadcast("engagement_ended", { runnerId: runner.userId });
      return;
    }
    lock.strike += 1;
    runner.health -= 1;
    if (runner.health <= 0) {
      await this.runnerDefeated(runner.userId);
      return;
    }
    lock.nextStrikeAt = now() + ENGAGEMENT_STRIKE_INTERVAL_MS;
    // **والضربة التالية تُجدَّل بالأقرب لا بموعدها هي.** الكتابة المباشرة كانت
    // تمحو موعداً أقرب (انتهاء اختفاء، أو صندوق إمداد، أو مهلة إنزال) فيتأخّر
    // إعلانه أو يُلغى. و`nextStrikeAt` داخل `scheduleNextAlarm` أصلاً، فلا
    // يضيع موعد الضربة بهذا التغيير.
    await this.scheduleNextAlarm();
    await this.saveAndBroadcast("runner_struck", { runnerId: runner.userId, strike: lock.strike, remainingHealth: runner.health });
  }

  alarm() {
    const task = this.messageQueue.then(() => this._alarm());
    this.messageQueue = task.catch(() => {});
    return task;
  }

  async _alarm() {
    await this.ready;
    this.hydrateClientsFromHibernation();
    this._lastArmedAlarmAt = 0;
    this._wroteStorageInAlarm = false;
    // **ولا ينفّذ إنذارٌ والمباراة موقوفة.** إلغاء الإنذار في `pauseGame` يمنع
    // الجدولة أصلاً، فهذا حارسٌ للحالة الشاذّة وحدها: إنذار كُتب قبل الإيقاف
    // ثم انطلق بعده. ولو نفّذ لَنفّذ **عكس مقصود الإيقاف** بالضبط — يُقصى من
    // لم يقفز من الطائرة، وتنتهي السرعة والاختفاء، ويُطلَق صندوق الإمداد.
    if (this.game.paused) return;
    if (!this.game.started || this.game.winnerId) {
      await this.state.storage.deleteAlarm?.();
      return;
    }
    if (this.game.planeDrop?.active && now() >= this.game.planeDrop.endsAt) {
      const unjumped = Object.values(this.game.players).filter(
        (p) => p.role === "runner" && p.health > 0 && !this.game.planeDrop.jumpedRunnerIds.includes(p.userId)
      );
      for (const p of unjumped) {
        this.markRunnerEliminated(p);
        await this.saveAndBroadcast("runner_defeated", {
          runnerId: p.userId,
          strike: 3,
          remainingHealth: 0,
          reason: "plane_crash",
        });
      }
      await this.finishPlaneDrop();
    }
    if (!this.game.started || this.game.winnerId) {
      await this.state.storage.deleteAlarm?.();
      return;
    }
    const lock = this.game.attackLock;
    if (lock?.kind === "attack") {
      if (now() >= lock.until) {
        this.game.attackLock = null;
        await this.saveAndBroadcast("attack_available", {});
      }
    } else if (lock?.kind === "engagement") {
      await this.applyStrikeIfDue();
    }
    if (!this.game.started || this.game.winnerId) {
      await this.state.storage.deleteAlarm?.();
      return;
    }
    if (this.game.airdropSpawnAt && now() >= this.game.airdropSpawnAt) {
      this.game.airdropSpawnAt = null;
      await this.spawnAirdrop();
    }
    if (this.game.airdrop && !this.game.airdrop.claimed && now() >= this.game.airdrop.endsAt) {
      this.game.airdrop = null;
      await this.saveAndBroadcast("airdrop_expired", {});
      this.scheduleDeficitAirdropIfNeeded();
    }
    // **انتهاء التأثيرات الزمنية (د١٢).**
    // والمسح شرطٌ هنا لا اختيار: الاستحقاق الماضي يبقى أصغر عنصر في
    // `scheduleNextAlarm`، فلو أبلغنا ولم نمسح لعاد الإنذار إلى اللحظة نفسها
    // في كل مرة ⇒ عاصفة إنذارات. (والمسح داخل `expireEffect` نفسها.)
    for (const player of Object.values(this.game.players)) {
      if (player.cards?.speedUntil && now() >= player.cards.speedUntil) {
        await this.expireEffect(player, "speed");
      }
      if (player.cards?.invisibilityUntil && now() >= player.cards.invisibilityUntil) {
        await this.expireEffect(player, "invisibility");
      }
    }
    await this.runDueBotAction();
    if (!this.game.started || this.game.winnerId) {
      await this.state.storage.deleteAlarm?.();
      return;
    }
    const botScheduleChanged = this.computeNextBotActionAt(true);
    if (botScheduleChanged && (!this._wroteStorageInAlarm || !this.hasOpenSockets())) {
      this._dirty = false;
      this._lastPersistedAt = now();
      await this.state.storage.put("game", this.game);
    } else if (this._dirty && !this.hasOpenSockets()) {
      this._dirty = false;
      this._lastPersistedAt = now();
      await this.state.storage.put("game", this.game);
    }
    return this.scheduleNextAlarm();
  }

  async deleteAlarmIfArmed() {
    this._lastArmedAlarmAt = 0;
    await this.state.storage.deleteAlarm?.();
  }

  hasOpenSockets() {
    for (const socket of this.clients.keys()) {
      if (socket.readyState === WebSocket.OPEN) return true;
    }
    if (typeof this.state?.getWebSockets === "function") {
      return this.state.getWebSockets().some((s) => s.readyState === 1);
    }
    return false;
  }

  /// **الموضع الواحد الذي يجدول أقرب استحقاق زمني.**
  ///
  /// كان هذا الحساب مكتوباً في نهاية `_alarm` وحدها، فكل مسار يُنتج استحقاقاً
  /// زمنياً ولا يمرّ بـ`_alarm` يبقى **بلا جدولة**: بدء المباراة أنتج مهلة
  /// الإنزال ولم يجدولها (ع٣). ونقله إلى دالة واحدة يجعل الجدولة **قاعدة
  /// بنيوية** لا مصادفة: من يكتب حالة زمنية جديدة يضيف استحقاقها إلى القائمة
  /// هنا، فيُجدَّل من أي مسار.
  ///
  /// **والأقرب يفوز** لأن `setAlarm` خانة واحدة: من يكتب آخراً يمحو ما قبله.
  /// ولذلك **لا تُنادى `setAlarm` مباشرةً في أي مسار**، بل من هنا بعد جمع
  /// الاستحقاقات كلها. وكانت `scheduleBotAction` وحدها تكتب مباشرةً «مساراً
  /// سريعاً»، وقد أُزيل ذلك: الكتابة المباشرة تمحو موعداً أقرب كُتب قبلها
  /// (مهلة إنزال، أو ضربة اشتباك، أو صندوق إمداد) — وهو العطل نفسه الذي جاءت
  /// هذه الدالة لتُنهيه. والآن `setAlarm` لا يظهر في الملف كله إلا هنا، وهو
  /// ما يقيسه `test/imported_games/dark-island/scheduling_single_slot_test.mjs`.
  ///
  /// **والاستحقاقات المنتهية (`<= now`) تُجدَّل كما هي**، فتُنفَّذ فوراً — وهذا
  /// مقصود: النوم على قرعة حيّة ثم الاستيقاظ عليها. **ولكن بشرط**: أن يكون في
  /// `_alarm` من **يمسح** ذلك الاستحقاق. وإلا بقي أصغر عنصر أبداً، فعاد الإنذار
  /// إلى اللحظة نفسها في كل مرة ⇒ عاصفة إنذارات. فكل سطر يُضاف هنا يحتاج
  /// مُنفِّذاً في `_alarm` يمحو حقله.
  ///
  /// **وواجبان على من يكتب حالة زمنية جديدة، لا واجب واحد:** أن يُضيف استحقاقه
  /// إلى القائمة **هنا**، وأن **ينادي هذه الدالة** من موضعه. فالقائمة وحدها لا
  /// تُجدِّل شيئاً: `saveAndBroadcast` لا يجدول، ومن كتب حالة زمنية ثم اكتفى
  /// بالبثّ بقي استحقاقه بلا من ينفّذه — وهو ع٣ نفسه.
  scheduleNextAlarm() {
    // **ولا يُجدَّل شيء والمباراة موقوفة.** وهذا ليس استثناءً بل القاعدة:
    // المواعيد مجمّدة أثناء الإيقاف، فجدولتها تعني تنفيذها في موعدها القديم —
    // أي أن الإيقاف لا يُلغي إلا نفسه. والاستئناف يزحزحها **ثم** ينادي هذه
    // الدالة، فيعود الجدول على المواعيد الجديدة.
    if (this.game.paused) return Promise.resolve();
    const dueTimes = [
      this.game.planeDrop?.active ? this.game.planeDrop.endsAt : null,
      this.game.attackLock?.kind === "attack" ? this.game.attackLock.until : null,
      this.game.attackLock?.kind === "engagement" ? this.game.attackLock.nextStrikeAt : null,
      this.game.airdropSpawnAt,
      this.game.airdrop && !this.game.airdrop.claimed ? this.game.airdrop.endsAt : null,
      this.game.botActionAt,
      // التأثيرات الزمنية **لكل لاعب**، لا حالة واحدة للمباراة: فأربعة هاربين
      // قد يملكون أربعة استحقاقات مختلفة. والمسح في `_alarm` يمنع عاصفة
      // الإنذارات بعد انتهائها.
      ...Object.values(this.game.players).flatMap((p) => [p.cards?.speedUntil, p.cards?.invisibilityUntil]),
    ].filter((value) => Number.isFinite(value) && value > 0);
    if (dueTimes.length) {
      const nextDue = Math.min(...dueTimes);
      if (nextDue === this._lastArmedAlarmAt) return Promise.resolve();
      this._lastArmedAlarmAt = nextDue;
      return this.state.storage.setAlarm(nextDue);
    }
    return Promise.resolve();
  }

  /// **الموضع الواحد لإقصاء هارب** — تُنادى من كل مسار يُقصي فيه هارب.
  ///
  /// وكان الإقصاء مكتوباً في ثلاثة مواضع بأثرين مختلفين:
  ///
  /// | المسار | ما كان يضبطه |
  /// |---|---|
  /// | `runnerDefeated` (الإقصاء بالضربات) | `health = 0` · `cards = null` · **`role = "spectator"`** |
  /// | انهيار الطائرة (`_alarm`) | `health = 0` · `cards = null` · **`role = "spectator"`** |
  /// | انتقال المرحلة ٤ ← ٥ (`guardianDefeated`) | `health = 0` · `cards = null` · **بلا `role`** |
  ///
  /// فبقيت الأرواح صفراً والدور `"runner"`، وترتّب على ذلك أثران — أحدهما مسموع:
  ///
  /// 1. **صوت فوز كاذب:** كان صوت الفوز يُشترط بـ`currentRole == winnerRole`،
  ///    والمُقصى دوره ما زال `"runner"`، فكان يسمع صوت فوز الهارب وهو خارج
  ///    اللعب من مرحلتين. (وهذا الأثر بعينه زال بحذف الشرط، لكن **السبب**
  ///    بقي: الدور يكذب على بقية المواضع.)
  /// 2. **المُقصى يظهر حيّاً في استعلام الحارسة** «أين الهاربون؟» في المرحلة
  ///    الخامسة، لأن الاستعلام كان يقرأ الدور لا الحياة.
  ///
  /// **ولماذا `"spectator"` هي الشكل الصحيح؟** لأنها الحالة الوحيدة التي
  /// يعرفها العميل للخارج من اللعب: `isSpectator` في اللوحة تقرأ
  /// `role == 'spectator'`، وكذلك `isPlayingMatch`. فإبقاء `"runner"` يجعل
  /// من خرج يُعدّ لاعباً في كل موضع يقرأ الدور — والخلل يتكرّر بعدد المواضع.
  ///
  /// **وهي تُضبط الشكل لا تُقرّر الإقصاء:** لا تُصدر حدثاً ولا تعلن فوزاً —
  /// الإعلان مسؤولية المستدعي، لأن كل مسار يُعلن بصيغته (`reason` مختلف).
  markRunnerEliminated(player) {
    if (!player) return;
    player.health = 0;
    player.cards = null;
    player.role = "spectator";
  }

  teamHasAttackDeficit() {
    if (!this.isLive() || this.game.phase > 3) return false;
    const guardian = this.game.players[this.game.guardianId];
    if (!guardian || guardian.health <= 0) return false;
    const activeRunners = Object.values(this.game.players).filter((p) => p.role === "runner" && p.health > 0);
    if (activeRunners.length === 0) return false;
    const potential = activeRunners.reduce(
      (sum, p) => sum + ((p.cards?.attack || 0) * (p.cards?.attackDamage || 1)),
      0,
    );
    return potential < guardian.health;
  }

  scheduleDeficitAirdropIfNeeded() {
    if (!this.teamHasAttackDeficit()) return;
    if (this.game.airdrop && !this.game.airdrop.claimed && this.game.airdrop.endsAt > now()) return;
    if (this.game.airdropSpawnAt && this.game.airdropSpawnAt > now()) return;
    this.game.airdropSpawnAt = now() + 5000;
  }

  async runnerDefeated(userId) {
    const runner = this.game.players[userId];
    this.markRunnerEliminated(runner);
    if (this.game.attackLock?.engagedRunnerId === userId || this.game.attackLock?.userId === userId) {
      this.game.attackLock = null;
    }
    if (this.game.encounterClaim?.userId === userId) {
      this.game.encounterClaim = null;
    }
    await this.saveAndBroadcast("runner_defeated", { runnerId: userId });
    const activeRunners = Object.values(this.game.players).filter((p) => p.role === "runner" && p.health > 0);
    if (activeRunners.length === 0) {
      this.clearMatchTimers();
      this.game.winnerId = this.game.guardianId;
      this._lastArmedAlarmAt = 0;
      await this.state.storage.deleteAlarm?.();
      await this.saveAndBroadcast("match_won", { winnerId: this.game.guardianId, winnerRole: "guardian", reason: "all_runners_defeated" });
      return;
    }
    this.scheduleDeficitAirdropIfNeeded();
    await this.scheduleNextAlarm();
  }

  async claimEncounter(socket, requestId) {
    const player = this.playerFor(socket);
    if (!player) return this.sendError(socket, "not_allowed", "not_allowed");
    if (player.health !== null && player.health <= 0) return this.sendError(socket, "player_eliminated", "player_eliminated");
    if (player.role !== "runner") return this.sendError(socket, "not_allowed", "not_allowed");
    if (this.game.winnerId) return this.sendError(socket, "match_finished", "match_finished");
    if (this.game.phase !== 4) return this.sendError(socket, "encounter_not_available", "encounter_not_available");
    await this.releaseEncounterIfAbandoned();
    const guardian = this.game.players[this.game.guardianId];
    if (!guardian || !this.sameRegion(player, guardian) || Math.abs(player.distance - guardian.distance) > 6 || !this.facing(player, guardian)) {
      return this.sendError(socket, "encounter_conditions_failed", "encounter_conditions_failed");
    }
    if (this.game.encounterClaim && this.game.encounterClaim.userId !== player.userId) {
      return this.sendError(socket, "encounter_claimed", "encounter_claimed");
    }
    this.game.encounterClaim = { userId: player.userId, claimedAt: now(), requestId: requestId || null };
    return this.saveAndBroadcast("encounter_claimed", { userId: player.userId });
  }

  scheduleAirdrop(phase) {
    if (phase !== 2 && phase !== 3) return;
    this.game.airdropSpawnAt = now() + 30000;
    // **ولا يمحو هذا الموعد ضربةً أو مهلة إنزال أقرب.** `scheduleNextAlarm`
    // تجمع الجميع وتأخذ الأقرب، فيبقى الصندوق في موعده ولا يُلغى غيره.
    this.scheduleNextAlarm();
  }

  async spawnAirdrop(forcedRegion = null, forcedDistance = null, forcedReward = null) {
    if (!this.game.started || this.game.winnerId) return;
    const region = forcedRegion || REGION_ORDER[randomIndex(REGION_ORDER.length)];
    const distance = forcedDistance ?? (15 + (randomIndex(5) * 5));
    const rewards = this.game.phase >= 4
      ? ["attack", "speed", "invisibility", "health"]
      : ["attack", "speed", "health"];
    const reward = forcedReward || (this.teamHasAttackDeficit() ? "attack" : rewards[randomIndex(rewards.length)]);
    const id = `airdrop_${now()}`;
    this.game.airdrop = {
      id,
      region,
      distance,
      reward,
      spawnedAt: now(),
      endsAt: now() + 60000,
      claimed: false,
      claimedBy: null,
    };
    await this.saveAndBroadcast("airdrop_spawned", {
      id,
      region,
      distance,
      reward,
    });
    // **وانتهاء الصندوق يُجدَّل بالأقرب.** الكتابة المباشرة كانت تمحو ضربة
    // اشتباك قائمة أو مهلة إنزال أقرب من دقيقة الصندوق.
    await this.scheduleNextAlarm();
  }

  async claimAirdrop(socket, payload = {}, requestId = null) {
    const player = this.playerFor(socket);
    if (!player) return this.sendError(socket, "not_joined", "not_joined");
    // و`player_eliminated` متقدّم هنا كذلك، ولنفس سبب `move` و`useCard`.
    if (player.health !== null && player.health <= 0) return this.sendError(socket, "player_eliminated", "player_eliminated");
    if (player.role === "spectator") return this.sendError(socket, "spectator_cannot_claim", "spectator_cannot_claim");
    if (player.role === "pending") return this.sendError(socket, "game_not_started", "game_not_started");
    if (this.game.winnerId) return this.sendError(socket, "match_finished", "match_finished");
    if (player.role === "runner" && this.isEngaged(player.userId)) {
      return this.sendError(socket, "engagement_disables_defense", "engagement_disables_defense");
    }
    if (requestId && player.lastRequestId === requestId) return this.sendError(socket, "duplicate_request", "duplicate_request");
    player.lastRequestId = requestId || null;

    const airdrop = this.game.airdrop;
    if (!airdrop || now() > airdrop.endsAt) {
      return this.sendError(socket, "no_active_airdrop", "no_active_airdrop");
    }
    if (airdrop.claimed) {
      return this.sendError(socket, "airdrop_already_claimed", "airdrop_already_claimed");
    }

    if (player.region !== airdrop.region || Math.abs(player.distance - airdrop.distance) > 1) {
      return this.sendError(socket, "airdrop_out_of_range", "airdrop_out_of_range");
    }

    airdrop.claimed = true;
    airdrop.claimedBy = player.userId;

    const reward = airdrop.reward;
    if (player.role === "runner") {
      if (!player.cards) player.cards = makeCards(this.game.phase, 1, "runner");
      if (reward === "attack") player.cards.attack += 1;
      else if (reward === "speed") player.cards.speed += 1;
      else if (reward === "invisibility") player.cards.invisibility += 1;
      else if (reward === "health") {
        const maxHp = phaseRunnerHealth(this.game.phase);
        player.health = Math.min(maxHp, (player.health || 1) + 1);
      }
    } else if (player.role === "guardian") {
      if (!player.cards) player.cards = makeCards(this.game.phase, 1, "guardian");
      if (reward === "attack" || reward === "health") player.cards.attack += 1;
      else if (reward === "speed") player.cards.speed += 1;
      else if (reward === "invisibility") player.cards.invisibility += 1;
    }

    await this.saveAndBroadcast("airdrop_claimed", {
      userId: player.userId,
      role: player.role,
      reward,
      region: airdrop.region,
      distance: airdrop.distance,
    });
    this.scheduleDeficitAirdropIfNeeded();
    await this.scheduleNextAlarm();
  }

  async tryBotClaimAirdrop(bot) {
    const airdrop = this.game.airdrop;
    if (!airdrop || airdrop.claimed || now() > airdrop.endsAt) return false;
    if (bot.region !== airdrop.region) return false;
    if (Math.abs(bot.distance - airdrop.distance) <= 1) {
      airdrop.claimed = true;
      airdrop.claimedBy = bot.userId;
      const reward = airdrop.reward;
      if (bot.role === "runner") {
        if (!bot.cards) bot.cards = makeCards(this.game.phase, 1, "runner");
        if (reward === "attack") bot.cards.attack += 1;
        else if (reward === "speed") bot.cards.speed += 1;
        else if (reward === "invisibility") bot.cards.invisibility += 1;
        else if (reward === "health") {
          const maxHp = phaseRunnerHealth(this.game.phase);
          bot.health = Math.min(maxHp, (bot.health || 1) + 1);
        }
      } else if (bot.role === "guardian") {
        if (!bot.cards) bot.cards = makeCards(this.game.phase, 1, "guardian");
        if (reward === "attack" || reward === "health") bot.cards.attack += 1;
        else if (reward === "speed") bot.cards.speed += 1;
        else if (reward === "invisibility") bot.cards.invisibility += 1;
      }
      await this.saveAndBroadcast("airdrop_claimed", {
        userId: bot.userId,
        role: bot.role,
        reward,
        region: airdrop.region,
        distance: airdrop.distance,
      });
      this.scheduleDeficitAirdropIfNeeded();
      await this.scheduleNextAlarm();
      return true;
    }
    return false;
  }

  queryGuardian(socket) {
    const player = this.playerFor(socket);
    if (!player || player.role !== "runner") return this.sendError(socket, "not_allowed", "not_allowed");
    const guardian = this.game.players[this.game.guardianId];
    if (!guardian) return this.sendError(socket, "guardian_unavailable", "guardian_unavailable");
    const hidden = guardian.cards?.invisibilityUntil && guardian.cards.invisibilityUntil > now();
    return this.sendEventToPlayer(player.userId, "guardian_query_result", hidden ? { hidden: true } : { hidden: false, region: guardian.region, distance: guardian.distance });
  }

  queryRunners(socket) {
    const player = this.playerFor(socket);
    // **والهارب يسأل عن رفاقه أيضاً (د٩).** كان الباب موصداً في وجهه بـ
    // `not_allowed`، وهو الباب الوحيد في اللعبة الذي كان يخصّ دوراً واحداً بلا
    // سبب: «أين الحارسة؟» مفتوح للهارب، ولم يكن للهارب مقابل يسأل به عن رفاقه.
    // ولا تسريب في الفتح: الناتج **هاربون لا حارسة**، ولا يكشف إلا ما يعرفه
    // الفريق عن نفسه. ولو كان القصد إخفاء المواقع عن الرفاق لكان الأنسب إخفاؤها
    // عنهم جميعاً لا عن السائل وحده.
    if (!player || !["guardian", "runner"].includes(player.role)) return this.sendError(socket, "not_allowed", "not_allowed");
    // **و`health > 0` شرطٌ لا بدّ منه هنا.** كان الفلتر يقرأ الدور وحده، فكان
    // الحارس يسمع في المرحلة الخامسة أسماء **هاربين موتى** في مواقعهم القديمة —
    // معلومة كاذبة تُبنى عليها قرارات المطاردة. وكل موضع آخر في هذا الملف يفحص
    // `health > 0` مع الدور، فهذا الموضع كان شاذّاً عن قاعدة الملف نفسه.
    const runners = Object.values(this.game.players)
      .filter((p) => p.role === "runner" && p.health > 0)
      .map((p) => {
        const hidden = p.cards?.invisibilityUntil && p.cards.invisibilityUntil > now();
        return hidden
          ? { userId: p.userId, hidden: true }
          : { userId: p.userId, region: p.region, distance: p.distance, health: p.health };
      });
    return this.sendEventToPlayer(player.userId, "runners_query_result", { runners });
  }

  queryEffectTime(socket, payload) {
    const player = this.playerFor(socket);
    if (!player || !["runner", "guardian"].includes(player.role)) return this.sendError(socket, "not_allowed", "not_allowed");
    if (!["speed", "invisibility"].includes(payload.effect)) return this.sendError(socket, "invalid_effect", "invalid_effect");
    const until = payload.effect === "speed" ? player.cards?.speedUntil : player.cards?.invisibilityUntil;
    const remainingMs = until ? Math.max(0, until - now()) : 0;
    return this.sendEventToPlayer(player.userId, "effect_time_result", { effect: payload.effect, remainingMs });
  }

  isEngaged(userId) {
    return Boolean(this.game.attackLock?.engagedRunnerId === userId);
  }

  sameRegion(a, b) {
    return a.region === b.region;
  }

  facing(a, b) {
    if (!a || !b || a.region !== b.region) return false;
    if (a.direction === "forward") return b.distance >= a.distance;
    if (a.direction === "backward") return b.distance <= a.distance;
    return false;
  }

  clearInvisibilityIfGuardian(player) {
    if (player.role === "guardian" && player.cards) player.cards.invisibilityUntil = null;
  }

  playerFor(socket) {
    const userId = this.clients.get(socket)?.userId;
    return userId ? this.game.players[userId] : null;
  }

  removeClient(socket) {
    const task = this.messageQueue.then(() => this._removeClient(socket));
    this.messageQueue = task.catch(() => {});
    return task;
  }

  async _removeClient(socket) {
    const userId = this.clients.get(socket)?.userId;
    const player = userId ? this.game.players[userId] : null;
    // **`wasConnected` قبل الكتابة**، وإلا صار كل انقطاع «انقطاعاً أولاً»:
    // مقبس مكرّر يُغلق بعد مقبس حيّ كان سيُعلن انقطاعاً كاذباً عن لاعب متصل.
    const wasConnected = player ? player.connected !== false : false;
    if (player) player.connected = false;
    this.clients.delete(socket);
    if (userId && this.game.encounterClaim?.userId === userId) {
      this.game.encounterClaim = null;
      await this.saveAndBroadcast("encounter_released", { userId });
    }
    // **والانقطاع يُبَثّ لا يُحفظ صامتاً.**
    //
    // كان المسار يكتب `connected = false` ويحفظ في التخزين **دون أي بثّ**.
    // فالنتيجة أن بقية اللاعبين يلعبون مباراة ناقصة بلا أن يعرفوا: الهارب
    // الذي ينتظر الإنقاذ لا يعرف أن رفيقه خرج، والحارس يطارد هدفاً لا يتحرك،
    // والمباراة تبدو «متجمّدة» بلا سبب مسموع. والحدث هنا **إخبار** لا حكم:
    // لا يوقف المباراة ولا يُقصي أحداً — القرار للمالك، والمعلومة للاعبين.
    //
    // **ولا يُبَثّ خارج مباراة جارية:** قبل البدء وبعد الفوز يكون الانقطاع
    // شأن غرفة لا شأن مباراة، وإعلانه حينها ضجيج.
    const liveMatch = this.game.started && !this.game.winnerId;
    const isParticipant = player && (player.role === "runner" || player.role === "guardian");
    if (userId && wasConnected && isParticipant && liveMatch) {
      // `saveAndBroadcast` تحفظ وتبثّ الحدث **واللقطات** معاً، فمن لم يقرأ
      // نصّ الحدث يرى الحالة الجديدة في اللقطة التالية بلا مسار خاص.
      return this.saveAndBroadcast("player_disconnected", {
        userId,
        role: player.role,
      });
    }
    this._dirty = false;
    this._lastPersistedAt = now();
    return this.state.storage.put("game", this.game);
  }

  async persistIfNeeded({ force = true } = {}) {
    const t = now();
    if (!force && this._lastPersistedAt && t - this._lastPersistedAt < 4000 && this.hasOpenSockets()) {
      this._dirty = true;
      return false;
    }
    this._dirty = false;
    this._lastPersistedAt = t;
    this._wroteStorageInAlarm = true;
    await this.state.storage.put("game", this.game);
    return true;
  }

  async emitEvents(events, { skipPersist = false, snapshotRecipients = "all" } = {}) {
    if (!events || !events.length) return;
    this.game.updatedAt = now();
    const sequenced = events.map(([name, data]) => {
      this.game.sequence += 1;
      return [name, data, this.game.sequence];
    });
    await this.persistIfNeeded({ force: !skipPersist });
    for (const [name, data, sequence] of sequenced) {
      this.broadcastEvent(name, data, sequence);
    }
    this.broadcastSnapshots(snapshotRecipients);
  }

  async saveAndBroadcast(name, data, { skipPersist = false, snapshotRecipients = "all" } = {}) {
    this.game.sequence += 1;
    this.game.updatedAt = now();
    await this.persistIfNeeded({ force: !skipPersist });
    this.broadcastEvent(name, data, this.game.sequence);
    this.broadcastSnapshots(snapshotRecipients);
  }

  broadcastEvent(name, data, sequence = this.game.sequence) {
    for (const [socket, info] of this.clients) {
      if (socket.readyState !== WebSocket.OPEN) continue;
      const visibleData = this.eventDataForRecipient(name, data, info.userId);
      if (visibleData === null) continue;
      socket.send(JSON.stringify({ type: "event", payload: { name, data: visibleData, sequence } }));
    }
  }

  eventDataForRecipient(name, data, recipientId) {
    const recipient = recipientId ? this.game.players[recipientId] : null;
    if (name === "runner_jumped") {
      if (data.userId === recipientId) return data;
      return { userId: data.userId };
    }
    if (name === "runner_rescued") {
      if (data.targetUserId === recipientId || data.rescuerId === recipientId) return data;
      return { rescuerId: data.rescuerId, targetUserId: data.targetUserId };
    }
    if (name === "runner_attack_launched") {
      if (data.attackerId === recipientId || this.game.guardianId === recipientId) return data;
      return { attackerId: data.attackerId, damage: data.damage };
    }
    if (name === "guardian_attack_launched") {
      if (data.guardianId === recipientId || data.runnerId === recipientId) return data;
      return { guardianId: data.guardianId, runnerId: data.runnerId, remainingHealth: data.remainingHealth, ...(data.damage ? { damage: data.damage } : {}) };
    }
    if (name === "airdrop_claimed") {
      if (data.userId === recipientId) return data;
      return { userId: data.userId, role: data.role, reward: data.reward };
    }
    // **إعلان الاقتراب شخصيّ بالكامل: يُسلَّم لصاحبه وحده، ولغيره لا شيء.**
    //
    // **و`null` ليست «حدثاً فارغاً» بل تخطّي المقبس** (`broadcastEvent` تُكمل
    // عند `null`)، وهذا هو الفرق المقصود: لو أرسلنا حدثاً بلا بيانات لسمع
    // اللاعبون الأربعة صوت تحذير لا يخصّهم، ثم لا يجدون له نصّاً — وهو أسوأ
    // من الصمت لأنه يعلّمهم أن يخافوا ممّن لا يقترب منهم.
    //
    // **ولا يُعاد استخدام شرط `moved` أدناه** لأن ذاك يبني نسخة منقوصة تُرسَل
    // للجميع (بلا `distance`)، وهنا المطلوب ألّا يُرسَل شيء أصلاً. فالمسارات
    // مختلفة في القصد لا في الشكل.
    if (name === "guardian_proximity") {
      return data.userId === recipientId ? data : null;
    }
    if (name === "turned") {
      if (data.userId === recipientId) return data;
      return { userId: data.userId, role: data.role, direction: data.direction };
    }
    if (name !== "moved" && name !== "region_changed") return data;
    if (data.userId === recipientId) return data;
    const sameRegion = Boolean(recipient && recipient.region && recipient.region === data.region);
    let stepProfile = data.stepProfile;
    let acousticGain = 0.68;
    let acousticPan = 0.0;
    if (name === "moved" && recipient && Number.isFinite(recipient.distance) && Number.isFinite(data.distance)) {
      if (!sameRegion) {
        acousticGain = 0.16;
        if (data.role === "guardian" && stepProfile !== "run") {
          stepProfile = "far";
        }
      } else {
        const signed = data.distance - recipient.distance;
        const absGap = Math.abs(signed);
        acousticPan = Math.max(-0.85, Math.min(0.85, Number((signed / 20).toFixed(2))));
        acousticGain = Number(Math.max(0.24, Math.min(0.72, 0.72 - (absGap / 50) * 0.44)).toFixed(2));
        if (data.role === "guardian" && stepProfile !== "run") {
          stepProfile = absGap <= 10 ? "near" : "far";
        }
      }
    }
    return {
      userId: data.userId,
      role: data.role,
      surface: data.surface,
      direction: data.direction,
      sameRegion,
      acousticGain,
      acousticPan,
      ...(stepProfile ? { stepProfile } : {}),
    };
  }

  sendSnapshotToSocket(socket) {
    if (!socket || socket.readyState !== WebSocket.OPEN) return;
    const info = this.clients.get(socket);
    const p = info?.userId ? this.game.players[info.userId] : null;
    socket.send(JSON.stringify({ type: "snapshot", payload: this.snapshotFor(p) }));
  }

  broadcastSnapshots(recipients = "all") {
    if (Array.isArray(recipients) && recipients.length === 0) return;
    const filterSet = Array.isArray(recipients) ? new Set(recipients) : null;
    for (const [socket, info] of this.clients) {
      if (socket.readyState !== WebSocket.OPEN) continue;
      if (filterSet && !filterSet.has(info.userId)) continue;
      const p = info.userId ? this.game.players[info.userId] : null;
      socket.send(JSON.stringify({ type: "snapshot", payload: this.snapshotFor(p) }));
    }
  }

  snapshotFor(player) {
    // و`runnerCount` **يُحسب هنا لصحة الحارسة** (`phaseGuardianHealth`) لا للعرض،
    // ويُصدَّر اليوم إلى اللقطة أيضاً (د٩) ليعرف اللاعب عدد الهاربين بلا استعلام.
    // **وتعريفه ليس تعريف `queryRunners`**: هذا يعدّ `health === null` (هارباً
    // لم يُضبط بعد) وذاك يشترط `health > 0`. ولا يُوحَّد الاثنان لأن هذا الرقم
    // **يدخل في حساب صحة الحارسة**، فتغيير تعريفه يغيّر توازن اللعبة — وهو قرار
    // مالك لا قرار تنظيف. والفرق لا يظهر أثناء مباراة جارية (لا `health === null`
    // إلا بين المباريات، واللوحة مخفية حينها).
    const runnerCount = Object.values(this.game.players).filter((p) => p.role === "runner" && (p.health === null || p.health > 0)).length;
    return {
      phase: this.game.phase,
      started: this.game.started,
      // **الإيقاف المؤقت يُصدَّر في اللقطة** لأن الغرفة المشتركة تسأل عن **نصّ
      // حالة** لا عن أعلام، و`paused` حالةُ مباراةٍ قائمة في
      // `ImportedGameIntegration.activeStatuses` لا نهاية. وبلا تصديره
      // لَعُدّت المباراة الموقوفة **غير جارية**: عادت مؤثرات الخلفية في منتصف
      // الاستراحة، واختفت أزرار المالك، وتعذّر الاستئناف من الشاشة أصلاً.
      paused: this.game.paused === true,
      guardianId: this.game.guardianId,
      role: player?.role || null,
      region: player?.region || null,
      distance: player?.distance ?? null,
      direction: player?.direction || null,
      mode: "defense",
      guardianHealth: this.game.players[this.game.guardianId]?.health ?? phaseGuardianHealth(this.game.phase, Math.max(1, runnerCount)),
      runnerHealth: player?.role === "runner" ? player.health : null,
      runnerCount,
      cards: player?.cards || null,
      attackCooldownMs: player ? this.attackCooldownRemaining(player) : 0,
      encounterClaim: this.game.encounterClaim ? { userId: this.game.encounterClaim.userId } : null,
      // **والتحصين يُعلَن كما تُعلَن التأثيرات.** اللاعب الكفيف لا يرى عدّاداً،
      // فبقاء التحصين داخلياً يجعله يسمع غياب الهجوم بلا سبب ويظنّه عطلاً.
      // والقيمة **متبقية بالميلي ثانية** لا وقتاً مطلقاً — لنفس سبب `effects`
      // أعلاه: ساعة الجهاز ليست ساعة الخادم.
      immuneMsLeft: (() => {
        const until = player?.immuneUntil;
        if (typeof until !== "number") return 0;
        return Math.max(0, until - now());
      })(),
      // **سريان التأثير محسوب على الخادم لا على الجهاز (د١١).**
      // `speedUntil` قيمة زمنية بميقات الخادم، فلو قارنها العميل بساعته لكانت
      // المقارنة بين ساعتين مختلفتين: جهاز متقدّم يُخفي الزر قبل انتهاء التأثير
      // (فيفقد اللاعب قدرة قائمة)، وجهاز متأخّر يُبقيه بعده (ضرر صغير). والفشلان
      // غير متكافئين، والحكم هنا يزيلهما معاً — واللقطة تنادي `now()` أصلاً
      // (في `airdrop.active`)، فلا جديد في المبدأ.
      effects: {
        speed: Boolean(player?.cards?.speedUntil && player.cards.speedUntil > now()),
        invisibility: Boolean(player?.cards?.invisibilityUntil && player.cards.invisibilityUntil > now()),
      },
      engagement: this.game.attackLock?.engagedRunnerId ? { runnerId: this.game.attackLock.engagedRunnerId, strike: this.game.attackLock.strike, nextStrikeAt: this.game.attackLock.nextStrikeAt } : null,
      winnerId: this.game.winnerId,
      bots: this.game.botParticipants.map(publicDarkIslandBot),
      bannedBots: (this.game.bannedBots || []).map(publicDarkIslandBot),
      planeDrop: this.game.planeDrop ? {
        active: this.game.planeDrop.active,
        endsAt: this.game.planeDrop.endsAt,
        jumped: Boolean(player && this.game.planeDrop.jumpedRunnerIds.includes(player.userId)),
      } : null,
      airdrop: this.game.airdrop ? {
        active: !this.game.airdrop.claimed && this.game.airdrop.endsAt > now(),
        region: this.game.airdrop.region,
        distance: this.game.airdrop.distance,
        reward: this.game.airdrop.reward,
        claimed: this.game.airdrop.claimed,
      } : null,
    };
  }

  broadcast(message) {
    for (const socket of this.clients.keys()) {
      if (socket.readyState === WebSocket.OPEN) socket.send(JSON.stringify(message));
    }
  }

  sendEventToPlayer(userId, name, data) {
    for (const [socket, info] of this.clients) {
      if (info.userId === userId && socket.readyState === WebSocket.OPEN) {
        socket.send(JSON.stringify({ type: "event", payload: { name, data, sequence: this.game.sequence } }));
      }
    }
  }

  sendErrorToPlayer(userId, code, messageKey, data = null) {
    for (const [socket, info] of this.clients) {
      if (info.userId === userId) this.sendError(socket, code, messageKey, data);
    }
  }

  sendError(socket, code, messageKey, data = null) {
    if (socket.readyState === WebSocket.OPEN) {
      socket.send(JSON.stringify({ type: "error", payload: { code, messageKey, data } }));
    }
  }
}
