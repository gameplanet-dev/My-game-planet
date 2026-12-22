// نظام شخصيات البوتات الموحّد لجميع ألعاب GamePlanet (كرة الهدف، 99،
// حجر ورقة مقص، جزيرة الظلام، صراع العباقرة، وأي لعبة مستقبلية مستوردة).
// ٨٠ بوتاً عاماً بأسماء محايدة عبر ٤ لغات: ٢٠ لكل لغة (١٠ عادي + ١٠ صعب).

// **لماذا نستورد الإيقاع بدل كتابة الأرقام هنا؟** كان هذا الملف يكتب نافذة
// الدفاع يدوياً (`0.70`) وأرضية زمنية (`Math.max(1000, …)`) لا علاقة لهما
// بالنافذة السلطوية في `goalball_tempo.js` (`defenseWindowRatio` — ولا
// تُكتب قيمتها هنا كي لا تبلى: كانت ‎0.50‎ ثم ‎0.45‎، وهي اليوم ‎0.40‎). فأصبح البوت يضع
// ردّه عند 727–829ms على كرة زمنها **700ms** — أي **بعد** لحظة الحسم دائماً،
// فيُسقطه `scheduleBotDefense` صامتاً (شرطه `Date.now() <= throwDeadline`)
// ولا يصدّ البوت الكرة السريعة أبداً، لا العادي ولا البطل.
//
// الرقم الثاني في ملفين هو بالضبط الصنف الذي حذّرت منه تعليقات
// `goalball_match.js`: «لا تكتب النسبة هنا يدوياً». الآن المصدر واحد، فأي
// تعديل على النافذة يسري على البوت تلقائياً.
import {
  ballSoundTempoStagesMs,
  defenseWindowRatio,
  initialBallSoundIntervalMs,
  minimumBallSoundIntervalMs,
} from './goalball_tempo.js';

const botSuffix = '@bot';
export const BOTS_PER_LOCALE = 20;
export const NORMAL_BOTS_PER_LOCALE = 10;
export const HARD_BOTS_PER_LOCALE = 10;

export const UNIVERSAL_BOT_CATALOG = {
  // الفهرس ٠–٩: ١٠ بوتات للمستوى العادي | الفهرس ١٠–١٩: ١٠ بوتات للمستوى الصعب
  ar: [
    'صانع الانتصار', 'المنافس الصامت', 'حارس التفوّق', 'برق التحدّي', 'العقل المدبّر',
    'صقر الميدان', 'عاصفة الحسم', 'فارس الجولات', 'وميض الليل', 'سيّد الإيقاع',
    'صدى المجد', 'شرارة الفوز', 'درع التكتيك', 'الذكي الهادئ', 'نجم الساحة',
    'النبض السريع', 'رعد التنافس', 'القائد الهادئ', 'قمة التحدي', 'أسطورة اللعب',
  ],
  fr: [
    'Artisan du Succès', 'Rival Silencieux', 'Maître Stratège', 'Éclair du Défi', 'Esprit Tactique',
    'Faucon de l’Arène', 'Tempête Décisive', 'Chevalier des Manches', 'Lueur Nocturne', 'Maître du Rythme',
    'Écho de Gloire', 'Étincelle Gagnante', 'Bouclier Tactique', 'Génie Calme', 'Étoile de l’Arène',
    'Pouls Rapide', 'Tonnerre du Défi', 'Chef Serein', 'Sommet du Jeu', 'Légende du Jeu',
  ],
  en: [
    'Victory Crafter', 'Silent Rival', 'Master Strategist', 'Challenge Spark', 'Bright Tactician',
    'Arena Falcon', 'Storm Decider', 'Round Knight', 'Night Gleam', 'Tempo Master',
    'Glory Echo', 'Winning Flash', 'Tactic Shield', 'Calm Genius', 'Arena Star',
    'Swift Pulse', 'Rival Thunder', 'Calm Captain', 'Peak Challenger', 'Play Legend',
  ],
  es: [
    'Artífice del Triunfo', 'Rival Silencioso', 'Maestro Estratega', 'Rayo del Reto', 'Mente Táctica',
    'Halcón de la Arena', 'Tormenta Decisiva', 'Caballero de Rondas', 'Destello Nocturno', 'Maestro del Ritmo',
    'Eco de Gloria', 'Chispa Ganadora', 'Escudo Táctico', 'Genio Sereno', 'Estrella de la Arena',
    'Pulso Veloz', 'Trueno del Reto', 'Capitán Sereno', 'Cima del Desafío', 'Leyenda del Juego',
  ],
};

export function normalizeBotLocale(locale) {
  const language = typeof locale === 'string' ? locale.toLowerCase().slice(0, 2) : '';
  return Object.hasOwn(UNIVERSAL_BOT_CATALOG, language) ? language : 'ar';
}

export function chooseRandomBot(locale, bannedIds = [], difficulty = 'normal') {
  const language = normalizeBotLocale(locale);
  const blocked = new Set(Array.isArray(bannedIds) ? bannedIds : []);
  const requestedHard = difficulty === 'hard';
  const requestedDifficulty = requestedHard ? 'champion' : 'standard';
  const candidates = UNIVERSAL_BOT_CATALOG[language]
    .map((name, index) => ({
      id: `bot_${language}_${index + 1}`,
      displayName: `${name}${botSuffix}`,
      locale: language,
      difficulty: index >= NORMAL_BOTS_PER_LOCALE ? 'champion' : 'standard',
    }))
    .filter(
      (bot) =>
        bot.difficulty === requestedDifficulty &&
        !blocked.has(bot.id) &&
        !blocked.has(bot.displayName) &&
        !blocked.has(bot.displayName.slice(0, -botSuffix.length)),
    );
  if (!candidates.length) return null;
  return candidates[randomIndex(candidates.length)];
}

/**
 * يختار بوتاً بديلاً للاعب غادر مباراة جارية طوعياً مع استبعاد المحظورين والمشاركين الحاليين.
 */
export function pickReplacementBot({
  languageCode = 'ar',
  bannedIds = [],
  existingIds = [],
  preferredDifficulty = 'normal',
} = {}) {
  const excluded = [...bannedIds, ...existingIds];
  const primaryDiff = preferredDifficulty === 'hard' ? 'hard' : 'normal';
  const secondaryDiff = primaryDiff === 'hard' ? 'normal' : 'hard';
  const normalizedLang = normalizeBotLocale(languageCode);
  const locales = [normalizedLang, ...['ar', 'en', 'fr', 'es'].filter((l) => l !== normalizedLang)];

  for (const locale of locales) {
    for (const diff of [primaryDiff, secondaryDiff]) {
      const picked = chooseRandomBot(locale, excluded, diff);
      if (picked) {
        return {
          ...picked,
          botDifficulty: diff,
        };
      }
    }
  }
  return null;
}

/**
 * معالج البوتات المشترك للألعاب المستوردة — يُستعمل من القالب والمولّد تلقائياً
 * حتى تحصل أي لعبة جديدة على نفس البوتات الـ ٨٠ دون إعادة كتابتها.
 */
export function ensureSharedBotCollections(target) {
  if (!Array.isArray(target.bots)) target.bots = [];
  if (!Array.isArray(target.bannedBots)) target.bannedBots = [];
  return target;
}

export function handleSharedBotMessage({
  target,
  socket,
  isOwner,
  message,
  send,
  broadcast,
  buildSnapshot,
}) {
  const type = message?.type;
  if (!['add_bot', 'remove_bot', 'ban_bot', 'unban_bot'].includes(type)) {
    return false;
  }
  if (!isOwner) {
    send(socket, { type: 'error', message: 'owner_only' });
    return true;
  }
  ensureSharedBotCollections(target);

  if (type === 'add_bot') {
    const difficulty = message.difficulty || message.payload?.difficulty || 'normal';
    const languageCode = message.languageCode || message.payload?.languageCode || 'ar';
    const excludedIds = [
      ...target.bots.map((b) => b.id),
      ...target.bannedBots.map((b) => b.id),
    ];
    const picked = chooseRandomBot(languageCode, excludedIds, difficulty);
    if (!picked) {
      send(socket, { type: 'error', message: 'no_available_bot' });
      return true;
    }
    const bot = {
      ...publicBot(picked),
      name: picked.displayName,
      difficulty: difficulty === 'hard' ? 'hard' : 'normal',
      isBot: true,
    };
    target.bots.push(bot);
    broadcast({ type: 'bot_added', difficulty: bot.difficulty, bot });
    if (typeof buildSnapshot === 'function') {
      broadcast(buildSnapshot());
    }
    return true;
  }

  if (type === 'remove_bot') {
    const botId = message.botId || message.payload?.botId || '';
    const idx = botId
      ? target.bots.findIndex((b) => b.id === botId)
      : target.bots.length - 1;
    if (idx < 0) {
      send(socket, { type: 'error', message: 'bot_not_found' });
      return true;
    }
    const [removed] = target.bots.splice(idx, 1);
    broadcast({ type: 'bot_removed', botId: removed.id, bot: removed });
    if (typeof buildSnapshot === 'function') {
      broadcast(buildSnapshot());
    }
    return true;
  }

  if (type === 'ban_bot') {
    const botId = message.botId || message.payload?.botId || '';
    const existing = target.bots.find((b) => b.id === botId);
    if (!existing && !botId) {
      send(socket, { type: 'error', message: 'bot_not_found' });
      return true;
    }
    target.bots = target.bots.filter((b) => b.id !== botId);
    const bannedEntry = existing || { id: botId, displayName: botId, name: botId, isBot: true };
    if (!target.bannedBots.some((b) => b.id === botId)) {
      target.bannedBots.push(bannedEntry);
    }
    broadcast({ type: 'bot_room_banned', botId, bot: bannedEntry });
    if (typeof buildSnapshot === 'function') {
      broadcast(buildSnapshot());
    }
    return true;
  }

  // unban_bot
  const botId = message.botId || message.payload?.botId || '';
  const wasBanned = target.bannedBots.some((b) => b.id === botId);
  if (!wasBanned) {
    send(socket, { type: 'error', message: 'bot_not_banned' });
    return true;
  }
  target.bannedBots = target.bannedBots.filter((b) => b.id !== botId);
  broadcast({ type: 'bot_room_unbanned', botId });
  if (typeof buildSnapshot === 'function') {
    broadcast(buildSnapshot());
  }
  return true;
}

export function isBotParticipant(bot, id) {
  return Boolean(bot && typeof id === 'string' && bot.id === id);
}

export function publicBot(bot) {
  if (!bot) return null;
  return {
    id: bot.id,
    displayName: bot.displayName,
    locale: bot.locale,
    difficulty: bot.difficulty,
  };
}

export function chooseGoalballThrow() {
  return ['center', 'up', 'down'][randomIndex(3)];
}

/// أسرع مرحلة إيقاع = «الكرة السريعة». تُشتق من الجدول ولا تُكتب رقماً:
/// كان الشرط `intervalMs <= 1800` صحيحاً على **كل** المراحل (وأقصاها يومها 1500)
/// فتُطبَّق غرامة السرعة على كل رمية وتفقد معناها.
const fastestStageMs = ballSoundTempoStagesMs[ballSoundTempoStagesMs.length - 1];

export function shouldGoalballBotBlock(bot, intervalMs) {
  const champion = bot?.difficulty === 'champion';
  // البوت العادي قوي لكنه يترك مجالاً للهدف، والبطل يصدّ معظم الكرات ويخطئ
  // في القليل — وهو الفرق الذي يجعله البوت الذي يلعب ضد النجوم وحده.
  const base = champion ? 0.96 : 0.83;
  const isFastBall = Number.isFinite(intervalMs) && intervalMs <= fastestStageMs;
  const fastPenalty = isFastBall ? (champion ? 0.015 : 0.045) : 0;
  return randomUnit() < Math.max(0.2, base - fastPenalty);
}

export function goalballBotReactionMs(bot, intervalMs) {
  // نُشتق من النافذة السلطوية نفسها التي يفحصها `defend()`:
  // [defenseOpensAt, throwDeadline] = [النسبة، 100%] من زمن الصوت.
  const duration = Number.isFinite(intervalMs)
    ? Math.max(minimumBallSoundIntervalMs, intervalMs)
    : initialBallSoundIntervalMs;
  const windowStartsAt = Math.round(duration * (1 - defenseWindowRatio));
  const windowMs = duration - windowStartsAt;
  const lowerRatio = bot?.difficulty === 'champion' ? 0.025 : 0.09;
  const spreadRatio = bot?.difficulty === 'champion' ? 0.18 : 0.34;
  const proposed = windowStartsAt + Math.round(
    windowMs * (lowerRatio + randomUnit() * spreadRatio),
  );
  // هامش 35ms يعوّض تأخّر المؤقّت وحده؛ والحارس في `scheduleBotDefense` يقارن
  // بـ`throwDeadline` فلا بد أن يبقى الردّ قبله.
  return Math.min(proposed, duration - 35);
}

export function goalballBotThrowDelayMs(bot) {
  // مدة صوت التحضير (321ms مقرّبة إلى 330ms) حتى لا يقطع صوت الرمي صوت التحضير.
  // للبطل: رمي شبه فوري فور انتهاء التحضير (0-35ms).
  // للمتوسط (العادي): رمي سريع ومباشر مع فارق خفيف عن البطل (40-100ms).
  const prepareDuration = 330;
  const isChampion = bot?.difficulty === 'champion';
  const base = isChampion ? 0 : 40;
  const spread = isChampion ? 35 : 60;
  return prepareDuration + base + Math.round(randomUnit() * spread);
}

/// التداخل المسموح به لبدء تحضير البوت في نهاية صوت الصد (331ms)، تماماً كما
/// يبدأ اللاعب البشري التحضير أثناء صدّه للكرة ويرمي فور انتهاء صوت الصد.
export function goalballBotBlockPrepareOverlapMs(bot) {
  return bot?.difficulty === 'champion' ? 220 : 120;
}

/**
 * يختار البوت حركة 99 من يده القانونية. البوت لا يرى أوراق البشر؛ يزن فقط
 * مجموع الطاولة ويده مثل أي لاعب. البطل يختار أفضل نتيجة تقريباً، والعادي
 * قوي لكنه يترك قدراً صغيراً من التنوع حتى لا يصبح متوقعاً تماماً.
 */
export function chooseNinetyNineMove(bot, { total, hand }) {
  if (!Array.isArray(hand) || !hand.length) return null;
  const candidates = [];
  for (const card of hand) {
    for (const choice of possibleChoices(card)) {
      const nextTotal = nextTotalForCard(Number(total) || 0, card.rank, choice);
      if (nextTotal == null) continue;
      const score = scoreNinetyNineMove(Number(total) || 0, nextTotal, card.rank, choice);
      const noise = bot?.difficulty === 'champion' ? randomUnit() * 4 : randomUnit() * 58;
      candidates.push({ cardId: card.id, choice, score: score + noise });
    }
  }
  candidates.sort((left, right) => right.score - left.score);
  const selectionIndex = bot?.difficulty === 'champion'
    ? 0
    : randomUnit() < 0.84
    ? 0
    : Math.min(candidates.length - 1, 1 + randomIndex(Math.min(2, candidates.length)));
  const selection = candidates[selectionIndex];
  return selection ? { cardId: selection.cardId, choice: selection.choice } : null;
}

function possibleChoices(card) {
  if (card?.rank === '10') return [10, -10];
  if (card?.rank === 'A') return [1, 11];
  return [null];
}

function nextTotalForCard(total, rank, choice) {
  if (rank === '2') return total % 2 === 0 && total > 49 ? total / 2 : total * 2;
  if (rank === '9') return total;
  // v12: لا مجموع سالب في 99.
  if (rank === '10') return (choice === 10 || choice === -10) && total + choice >= 0 ? total + choice : null;
  if (rank === 'A') return choice === 1 || choice === 11 ? total + choice : null;
  if (rank === 'J' || rank === 'K') return total + 10;
  if (/^[3-8]$/.test(String(rank))) return total + Number(rank);
  return null;
}

function scoreNinetyNineMove(previousTotal, nextTotal, rank, choice) {
  if (nextTotal === 99) return 2500;
  if (nextTotal === 66) return 1300;
  if (nextTotal === 33) return 1050;
  if (nextTotal > 99) return rank === '2' ? -2300 : -1750;
  if (nextTotal > 66 && previousTotal <= 66) return -900;
  if (nextTotal > 33 && previousTotal <= 33) return -650;
  const targets = [99, 66, 33];
  const nearest = Math.min(...targets.map((target) => Math.abs(target - nextTotal)));
  let score = 360 - nearest * 5;
  if (rank === 'J') score += 100;
  if (rank === '4') score += 50;
  if (rank === '2' && nextTotal < previousTotal) score += 160;
  if (rank === '10' && choice === -10 && previousTotal >= 60) score += 150;
  return score;
}

function randomIndex(length) {
  const values = new Uint32Array(1);
  crypto.getRandomValues(values);
  return values[0] % length;
}

function randomUnit() {
  const values = new Uint32Array(1);
  crypto.getRandomValues(values);
  return values[0] / 0x100000000;
}
