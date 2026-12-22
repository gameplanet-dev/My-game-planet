import assert from 'node:assert/strict';
import {
  ballSoundIntervalFor,
  ballSoundTempoStagesMs,
  defenseOpensAtFor,
  defenseWindowRatio,
  initialBallSoundIntervalMs,
  minimumBallSoundIntervalMs,
  noGoalThrowsPerTempoStep,
  resetBallSoundTempo,
  throwSoundDurationMs,
} from './goalball_tempo.js';

// ── الجدول نفسه: أربع مراحل بتدرّج ناعم ────────────────────────────────────
//
// كانت [1500, 1300, 1200, 700] — قفزة 500ms بين الثالثة والرابعة. والطلب
// الصريح: «الكرة الأبطأ بـ1000، والثانية 900، والثالثة 850، والأخيرة 800
// وليس 700». فالأرقام تُثبَّت هنا **بالنص** لا بالاشتقاق: اختبار يقرأ الجدول
// من الملف الذي يختبره لا يكتشف تغييراً فيه.
assert.deepEqual(ballSoundTempoStagesMs, [1000, 900, 850, 800]);
assert.equal(initialBallSoundIntervalMs, 1000);
assert.equal(minimumBallSoundIntervalMs, 800);

// المرحلة الرابعة **800 لا 700** — وهو نصّ الطلب.
assert.equal(ballSoundTempoStagesMs[3], 800);
assert.notEqual(ballSoundTempoStagesMs[3], 700);
assert.ok(
  !ballSoundTempoStagesMs.includes(700),
  'لا مرحلة 700 بعد اليوم',
);

// كل مرحلة أسرع من سابقتها، والفروق صغيرة (تدرّج لا قفزة).
for (let i = 1; i < ballSoundTempoStagesMs.length; i += 1) {
  const faster = ballSoundTempoStagesMs[i];
  const slower = ballSoundTempoStagesMs[i - 1];
  assert.ok(faster < slower, `المرحلة ${i} أسرع من سابقتها (${faster} < ${slower})`);
  assert.ok(
    slower - faster <= 100,
    `فرق ${slower - faster}ms بين مرحلتين — التدرّج يجب أن يبقى ناعماً`,
  );
}

// **ومدد الملفات الصوتية تطابق أسماء مراحلها بالضبط** لكل جهة ولكل اتجاه.
// هذا ما يجعل `throwDeadline` ونافذة الصدّ صادقين: ملف أطول من رقمه يمدّد
// الرمية، وأقصر يقطعها قبل انتهاء النافذة.
for (const stage of ballSoundTempoStagesMs) {
  for (const direction of ['up', 'down', 'center']) {
    const duration = throwSoundDurationMs[stage][direction];
    assert.equal(
      duration,
      stage,
      `مدة ${direction} في مرحلة ${stage} يجب أن تساوي اسم المرحلة (وجد ${duration})`,
    );
  }
}

// لا مفتاح ميت في الجدول: كل مدخل يخصّ مرحلة موجودة فعلاً.
for (const key of Object.keys(throwSoundDurationMs)) {
  assert.ok(
    ballSoundTempoStagesMs.includes(Number(key)),
    `مدة المرحلة ${key} بلا مرحلة تقابلها في ballSoundTempoStagesMs`,
  );
}

assert.equal(ballSoundIntervalFor(0), initialBallSoundIntervalMs);
assert.equal(ballSoundIntervalFor(0, 'up'), 1000);
assert.equal(ballSoundIntervalFor(1), 1000);
assert.equal(ballSoundIntervalFor(2), 1000);
assert.equal(ballSoundIntervalFor(3), 900);
assert.equal(ballSoundIntervalFor(5), 900);
assert.equal(ballSoundIntervalFor(6), 850);
assert.equal(ballSoundIntervalFor(8), 850);
assert.equal(ballSoundIntervalFor(9), minimumBallSoundIntervalMs);
assert.equal(ballSoundIntervalFor(11), minimumBallSoundIntervalMs);
assert.equal(ballSoundIntervalFor(12), minimumBallSoundIntervalMs);
assert.equal(ballSoundIntervalFor(15), minimumBallSoundIntervalMs);
assert.equal(ballSoundIntervalFor(40), minimumBallSoundIntervalMs);
assert.equal(resetBallSoundTempo(), initialBallSoundIntervalMs);

// التقاطع على حدود الخطوات لا يُفلت: ٣ رميات بلا هدف لكل خطوة.
assert.equal(noGoalThrowsPerTempoStep, 3);

// كل جهة تُعيد مدتها الخاصة، لا مدة `center` دائماً.
assert.equal(ballSoundIntervalFor(0, 'down'), 1000);
assert.equal(ballSoundIntervalFor(0, 'center'), 1000);
assert.equal(ballSoundIntervalFor(9, 'up'), 800);
assert.equal(ballSoundIntervalFor(9, 'down'), 800);

// ── نافذة الصد: آخر 40% من صوت الكرة ──────────────────────────────────────
//
// والنسبة 0.40 بطلب اللاعب لزيادة التحدي — أي نافذة آخر 40% من صوت الكرة
// (تفتح عند 60%): في أسرع مرحلة (800ms) = 320ms، وفي أبطأ مرحلة (1000ms) = 400ms.
assert.equal(defenseWindowRatio, 0.40);

/** المدة من لحظة فتح النافذة إلى لحظة الحسم (throwDeadline). */
function windowMsFor(intervalMs) {
  return intervalMs - (defenseOpensAtFor(0, intervalMs) - 0);
}

assert.equal(defenseOpensAtFor(1000, 1000), 1600);
assert.equal(defenseOpensAtFor(1000, 800), 1480);
assert.equal(defenseOpensAtFor(0, 1000), 600);

// المدة المتاحة للصد في كل مرحلة إيقاع: آخر 40% بالضبط.
for (const stage of ballSoundTempoStagesMs) {
  const exact = stage * defenseWindowRatio;
  assert.ok(
    Math.abs(windowMsFor(stage) - exact) <= 1,
    `window for ${stage}ms must be ${exact}ms ±1 (rounding of the opening instant), got ${windowMsFor(stage)}ms`,
  );
}
// أسرع مرحلة تمنح 320ms (آخر 40% من 800ms، فوق أرضية 300ms).
assert.equal(windowMsFor(800), 320);
assert.ok(
  windowMsFor(800) >= 300,
  'the fastest stage must grant a usable window (320ms)',
);

// مدة أقل من الأرضية تُرفع إلى minimumBallSoundIntervalMs، فلا تُفتح النافذة
// متأخرة أكثر من اللازم على مدة شاذّة.
assert.equal(defenseOpensAtFor(1000, 200), 1480);
// والقيمة غير الرقمية تعود إلى مدة البداية لا إلى NaN (NaN يُنتج نافذة
// مفتوحة أبداً فيصير الصد مرفوضاً دائماً).
assert.equal(defenseOpensAtFor(1000, Number.NaN), 1600);
assert.equal(defenseOpensAtFor(1000, undefined), 1600);
assert.ok(Number.isFinite(defenseOpensAtFor(1000, null)));

console.log('GOALBALL_TEMPO_TESTS_PASSED');
