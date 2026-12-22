// قياس دفاع البوت ضد النافذة السلطوية — قراءة فقط، بلا تعديل أي ملف.
//
// السؤال: هل يقع زمن ردّ البوت داخل النافذة التي يقبلها الخادم فعلاً
// [defenseOpensAt, throwDeadline]؟ أم خلفها فيُسقط `scheduleBotDefense` الصدّ
// صامتاً (السطر: `Date.now() <= this.state.throwDeadline`)؟
import {
  shouldGoalballBotBlock,
  goalballBotReactionMs,
} from '../src/game_bots.js';
import {
  ballSoundTempoStagesMs,
  throwSoundDurationMs,
  defenseWindowRatio,
  ballSoundIntervalFor,
} from '../src/goalball_tempo.js';

const SAMPLES = 20000;
const difficulties = ['standard', 'champion'];
const directions = ['center', 'up', 'down'];

function windowFor(intervalMs) {
  const opensAt = Math.round(intervalMs * (1 - defenseWindowRatio));
  return { opensAt, closesAt: intervalMs };
}

console.log('النافذة السلطوية: من %d%% إلى 100%% من زمن الصوت', (1 - defenseWindowRatio) * 100);
console.log('');

// نمرّ على كل مراحل الإيقاع، ونستعمل الطول الحقيقي لكل اتجاه.
for (let stageIndex = 0; stageIndex < ballSoundTempoStagesMs.length; stageIndex += 1) {
  const stage = ballSoundTempoStagesMs[stageIndex];
  for (const direction of directions) {
    const intervalMs = throwSoundDurationMs[stage][direction];
    const w = windowFor(intervalMs);
    const row = [];
    for (const difficulty of difficulties) {
      const bot = { difficulty: difficulty === 'champion' ? 'champion' : 'standard' };
      let inside = 0;
      let late = 0;
      let early = 0;
      let willBlock = 0;
      let minReaction = Infinity;
      let maxReaction = -Infinity;
      for (let i = 0; i < SAMPLES; i += 1) {
        if (shouldGoalballBotBlock(bot, intervalMs)) willBlock += 1;
        const reaction = goalballBotReactionMs(bot, intervalMs);
        minReaction = Math.min(minReaction, reaction);
        maxReaction = Math.max(maxReaction, reaction);
        if (reaction < w.opensAt) early += 1;
        else if (reaction > w.closesAt) late += 1;
        else inside += 1;
      }
      row.push({
        difficulty,
        willBlock: ((willBlock / SAMPLES) * 100).toFixed(1),
        inside: ((inside / SAMPLES) * 100).toFixed(1),
        late: ((late / SAMPLES) * 100).toFixed(1),
        early: ((early / SAMPLES) * 100).toFixed(1),
        range: `${minReaction}..${maxReaction}`,
      });
    }
    console.log(`مرحلة ${stage} / ${direction}  ⇒  زمن الصوت ${intervalMs}ms · النافذة [${w.opensAt}, ${w.closesAt}]`);
    for (const r of row) {
      console.log(
        `   ${r.difficulty.padEnd(9)} ينوي الصد ${r.willBlock.padStart(5)}% | داخل النافذة ${r.inside.padStart(5)}% | متأخر ${r.late.padStart(5)}% | مبكر ${r.early.padStart(5)}% | مدى ${r.range}ms`,
      );
    }
    console.log('');
  }
}

// والمرحلة الفعلية كما يحسبها الخادم بعد عدة رميات بلا هدف.
console.log('— المرحلة المحسوبة عبر ballSoundIntervalFor(noGoalRounds) —');
for (const rounds of [0, 3, 6, 9, 12]) {
  const intervalMs = ballSoundIntervalFor(rounds, 'center');
  const w = windowFor(intervalMs);
  const bot = { difficulty: 'standard' };
  let inside = 0;
  let late = 0;
  for (let i = 0; i < SAMPLES; i += 1) {
    const r = goalballBotReactionMs(bot, intervalMs);
    if (r > w.closesAt) late += 1;
    else if (r >= w.opensAt) inside += 1;
  }
  console.log(
    `noGoalRounds=${String(rounds).padStart(2)} ⇒ ${intervalMs}ms · النافذة [${w.opensAt}, ${w.closesAt}] · العادي: داخل ${((inside / SAMPLES) * 100).toFixed(1)}% متأخر ${((late / SAMPLES) * 100).toFixed(1)}%`,
  );
}
