// حارس زمن ردّ بوت كرة الهدف مقابل النافذة السلطوية.
//
// **العطل الذي وُلد منه هذا الملف:** كان `game_bots.js` يكتب نافذة الدفاع
// يدوياً (0.70) وأرضية زمنية (`Math.max(1000, …)`) لا علاقة لهما بالنافذة
// الحقيقية في `goalball_tempo.js` (0.50 **آنذاك** — وهي اليوم 0.45). فصار البوت يضع ردّه عند 727–829ms
// على كرة زمنها 700ms — أي **بعد** لحظة الحسم — فيُسقطه حارس
// `scheduleBotDefense` (`Date.now() <= throwDeadline`) صامتاً.
// النتيجة: لا بوت يصدّ الكرة السريعة إطلاقاً، لا العادي ولا البطل.
//
// الحارس سلوكيّ أولاً: يقيس زمن الردّ فعلياً ويقارنه بالنافذة المشتقّة من
// `defenseWindowRatio` نفسها، فلا يهمّه كيف كُتب التنفيذ.
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';
import {
  goalballBotBlockPrepareOverlapMs,
  goalballBotReactionMs,
  goalballBotThrowDelayMs,
  shouldGoalballBotBlock,
} from '../src/game_bots.js';
import {
  ballSoundTempoStagesMs,
  throwSoundDurationMs,
  defenseWindowRatio,
  minimumBallSoundIntervalMs,
  initialBallSoundIntervalMs,
} from '../src/goalball_tempo.js';

let passed = 0;
let failed = 0;
function check(label, condition, detail = '') {
  if (condition) {
    passed += 1;
    console.log(`  ✓ ${label}`);
  } else {
    failed += 1;
    console.log(`  ✗ ${label}${detail ? ` — ${detail}` : ''}`);
  }
}

const SAMPLES = 40000;
const directions = ['center', 'up', 'down'];
const standard = { difficulty: 'standard' };
const champion = { difficulty: 'champion' };

/// النافذة كما يفحصها `defend()` في `goalball_match.js`.
function authoritativeWindow(intervalMs) {
  const duration = Math.max(minimumBallSoundIntervalMs, intervalMs);
  return {
    opensAt: Math.round(duration * (1 - defenseWindowRatio)),
    closesAt: intervalMs,
  };
}

function sampleReactions(bot, intervalMs) {
  let inside = 0;
  let late = 0;
  let early = 0;
  let willBlock = 0;
  let max = -Infinity;
  let min = Infinity;
  for (let i = 0; i < SAMPLES; i += 1) {
    if (shouldGoalballBotBlock(bot, intervalMs)) willBlock += 1;
    const r = goalballBotReactionMs(bot, intervalMs);
    if (r > max) max = r;
    if (r < min) min = r;
    const w = authoritativeWindow(intervalMs);
    if (r < w.opensAt) early += 1;
    else if (r > w.closesAt) late += 1;
    else inside += 1;
  }
  return { inside, late, early, willBlock, max, min };
}

console.log('— زمن ردّ البوت داخل النافذة السلطوية (كل المراحل) —');
for (const stage of ballSoundTempoStagesMs) {
  for (const direction of directions) {
    const intervalMs = throwSoundDurationMs[stage][direction];
    const w = authoritativeWindow(intervalMs);
    for (const [name, bot] of [['العادي', standard], ['البطل', champion]]) {
      const s = sampleReactions(bot, intervalMs);
      check(
        `${name} @ ${intervalMs}ms: كل الردود داخل [${w.opensAt}, ${w.closesAt}] (مدى ${s.min}..${s.max})`,
        s.late === 0 && s.early === 0 && s.inside === SAMPLES,
        `متأخر=${s.late} مبكر=${s.early}`,
      );
    }
  }
}

console.log('');
console.log('— الكرة السريعة: هل يستطيع البوت صدّها فعلاً؟ —');
const fastestStage = ballSoundTempoStagesMs[ballSoundTempoStagesMs.length - 1];
const fastInterval = throwSoundDurationMs[fastestStage].center;
{
  const fastStandard = sampleReactions(standard, fastInterval);
  const fastChampion = sampleReactions(champion, fastInterval);
  const standardRate = fastStandard.willBlock / SAMPLES;
  const championRate = fastChampion.willBlock / SAMPLES;

  check(
    `البوت العادي يصدّ الكرة السريعة (${fastInterval}ms) بمعدّل معقول (${(standardRate * 100).toFixed(1)}%)`,
    standardRate >= 0.7,
    `المعدّل ${standardRate}`,
  );
  check(
    `البطل يصدّ معظم الكرات السريعة (${(championRate * 100).toFixed(1)}%)`,
    championRate >= 0.9,
    `المعدّل ${championRate}`,
  );
  check(
    'البطل أقوى من العادي بفارق واضح (≥5 نقاط)',
    championRate - standardRate >= 0.05,
    `الفرق ${(championRate - standardRate).toFixed(3)}`,
  );
  check(
    'البطل لا يصدّ كل الكرات (يبقى «إلا كرات قليلة»)',
    championRate < 1,
  );

  console.log('');
  console.log('— البطل يبقى الأصعب على الكرات البطيئة أيضاً —');
  const slowInterval = throwSoundDurationMs[ballSoundTempoStagesMs[0]].center;
  const slowStandard = sampleReactions(standard, slowInterval);
  const slowChampion = sampleReactions(champion, slowInterval);
  const slowStandardRate = slowStandard.willBlock / SAMPLES;
  const slowChampionRate = slowChampion.willBlock / SAMPLES;
  check(
    `البطل (${(slowChampionRate * 100).toFixed(1)}%) يتفوّق على العادي (${(slowStandardRate * 100).toFixed(1)}%) على ${slowInterval}ms`,
    slowChampionRate > slowStandardRate,
  );
  check(
    'البوت العادي قوي على الكرات البطيئة (≥80%)',
    slowStandardRate >= 0.8,
    `المعدّل ${slowStandardRate}`,
  );
}

console.log('');
console.log('— لا رقم مكرّر: النافذة تُشتق من المصدر السلطوي —');
{
  const here = dirname(fileURLToPath(import.meta.url));
  const source = readFileSync(join(here, '..', 'src', 'game_bots.js'), 'utf8');
  // نجرّد التعليقات، لأن الشرح يذكر الأرقام القديمة بالضرورة (وهو يوثّق العطل).
  const code = source
    .replace(/\/\*[\s\S]*?\*\//g, '')
    .replace(/^\s*\/\/.*$/gm, '');
  check(
    'يستورد defenseWindowRatio من goalball_tempo.js',
    /defenseWindowRatio/.test(source) && /from '\.\/goalball_tempo\.js'/.test(source),
  );
  check(
    'لا يكتب أرضية 1000ms في الكود (لا تعليقاً)',
    !/Math\.max\(\s*1000/.test(code),
  );
  check(
    'لا يكتب نسبة النافذة 0.70 في الكود',
    !/0\.70/.test(code),
  );
  check(
    'لا يستعمل 1800 كعتبة سرعة (كانت صحيحة على كل المراحل)',
    !/1800/.test(code),
  );
}

console.log('');
console.log('— ثوابت الإيقاع مرجع واحد —');
check(
  'أسرع مرحلة هي الحد الأدنى المسموح به',
  Math.min(...ballSoundTempoStagesMs) === minimumBallSoundIntervalMs,
);
check(
  'أبطأ مرحلة هي الزمن الابتدائي',
  Math.max(...ballSoundTempoStagesMs) === initialBallSoundIntervalMs,
);

console.log('');
console.log('— سرعة رمي البوتين المتوسط والصعب —');
{
  let stdMin = Infinity;
  let stdMax = -Infinity;
  let stdSum = 0;
  let chMin = Infinity;
  let chMax = -Infinity;
  let chSum = 0;
  const N = 2000;
  for (let i = 0; i < N; i += 1) {
    const s = goalballBotThrowDelayMs(standard);
    const c = goalballBotThrowDelayMs(champion);
    stdMin = Math.min(stdMin, s);
    stdMax = Math.max(stdMax, s);
    stdSum += s;
    chMin = Math.min(chMin, c);
    chMax = Math.max(chMax, c);
    chSum += c;
  }
  const stdAvg = stdSum / N;
  const chAvg = chSum / N;
  check(
    `البوت الصعب يرمي فور انتهاء التحضير [${chMin}..${chMax}]ms`,
    chMin >= 330 && chMax <= 365,
    `المدى الفعلي [${chMin}..${chMax}]`,
  );
  check(
    `البوت المتوسط أسرع بكثير من السابق [${stdMin}..${stdMax}]ms`,
    stdMin >= 370 && stdMax <= 430,
    `المدى الفعلي [${stdMin}..${stdMax}]`,
  );
  check(
    `متوسط الصعب (${chAvg.toFixed(1)}ms) أسرع من المتوسط (${stdAvg.toFixed(1)}ms)`,
    chAvg < stdAvg,
  );
  check(
    'تداخل التحضير مع صوت الصد أكبر لدى البوت الصعب مقارنة بالمتوسط',
    goalballBotBlockPrepareOverlapMs(champion) > goalballBotBlockPrepareOverlapMs(standard) &&
      goalballBotBlockPrepareOverlapMs(standard) > 0,
  );
}

console.log('');
if (failed === 0) {
  console.log(`ALL PASS — ${passed} نجحت، 0 فشلت`);
  process.exit(0);
}
console.log(`FAILED — ${passed} نجحت، ${failed} فشلت`);
process.exit(1);
