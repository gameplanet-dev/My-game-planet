// **إيقاع الكرة: أربع مراحل، كل واحدة أسرع من سابقتها.**
//
// كانت [1500, 1300, 1200, 700] — قفزة 500ms بين المرحلة الثالثة والرابعة
// تُشعر اللاعب بتغيّر مفاجئ لا تدرّج. الجدول الآن [1000, 900, 850, 800]:
//
//   المرحلة الأولى  1000ms  (كانت 1500 — البداية أسرع، فالانتظار 1.5 ثانية
//                            على لاعب كفيف يسمع الكرة تقترب طويل ومُمل)
//   الثانية          900ms
//   الثالثة          850ms
//   الرابعة           800ms  (كانت 700 — لم تعد 700، وهي أرضية اليوم)
//
// **وقصد اللاعب محفوظ حرفياً:** «أريد أن أجعل الكرة الأبطأ فقط بـ1000 ميلي
// ثانية، والثانية 900، والثالثة 850، والأخيرة 800 وليس 700.»
//
// **والتدرّج الآن ناعم:** الفروق 50ms، فالتسارع يُحسّ كتسارع لا كقفزة. وهذا
// يهمّ لاعباً كفيفاً أكثر من غيره: السرعة عنده **إحساس** بالزمن لا رقم يُقرأ،
// وكل ما يحتاجه هو أن يسمع الكرة «تقترب أكثر» لا أن تتغيّر فجأة.
//
// **وكل المشتقات تتبع هذا الجدول تلقائياً:** نافذة الصدّ (`defenseWindowRatio`)
// واليوت (يستورد الجدول) ومسار الملف الصوتي في العميل (يطابق أقرب مرحلة).
export const initialBallSoundIntervalMs = 1000;
export const minimumBallSoundIntervalMs = 800;
export const noGoalThrowsPerTempoStep = 3;
export const ballSoundTempoStagesMs = [1000, 900, 850, 800];
// لا يقبل الخادم الصد إلا في آخر 40% من صوت الكرة (يفتح عند 60%).
//
// **اتجاه النسبة — يُقرأ مرة واحدة ولا يُنسى:**
// النافذة = [المدة × (1 − النسبة)، المدة]. فالنسبة هي **طول** النافذة مقيساً من
// نهاية الصوت، وليست موضع بدايتها. لذلك:
//   رفع النسبة  ⇒ نافذة أوسع وتفتح أبكر.
//   خفض النسبة  ⇒ نافذة أضيق وتفتح **أبعد** في الصوت (أكثر إثارة، وأصعب).
//
//   النسبة | نافذة 1000 | 900 | 850 | 800 (الأسرع)
//   -------|-----------|-----|-----|-------------
//   0.40   |   400ms   | 360 | 340 | 320ms   (آخر 40% من الصوت)
//
// **طلب اللاعب صراحةً:** تضييق نافذة الصد لزيادة التحدي بحيث يُرفض الصد المبكر
// في بداية الصوت وتُقبل آخر 40% فقط (فتح عند 60%، فوق أرضية 300ms).
export const defenseWindowRatio = 0.40;

// مدد الملفات الصوتية الفعلية بالمللي ثانية، **مقيسة لا مقدَّرة**.
//
// الملفات الأربعة لكل جهة قُصّت بدقة على أزمنة المراحل الجديدة، فالمدة تساوي
// اسم المرحلة بالضبط لكل جهة ولكل اتجاه:
//
//   1000ms · 900ms · 850ms · 800ms  ×  {up, down, center}
//
// **والدقة هنا شرط صحة لا تحسين:** `throwDeadline` يُحسب من هذه المدة، ونافذة
// الصدّ من نصفيها. فملف أطول من رقمه يمدّد الرمية عن زمنها المُعلن ويؤخّر
// لحظة الحسم، وملف أقصر يقطع صوت الكرة قبل أن تنتهي النافذة التي وعدنا بها.
// (الرمية الوحيدة التي كانت أقصر من اسمها في الجدول القديم: `up` في مرحلة
// 1500 بمدة 1476.984 — وقد زال ذلك مع القص الجديد.)
export const throwSoundDurationMs = {
  1000: { up: 1000, down: 1000, center: 1000 },
  900: { up: 900, down: 900, center: 900 },
  850: { up: 850, down: 850, center: 850 },
  800: { up: 800, down: 800, center: 800 },
};

export function ballSoundIntervalFor(noGoalRounds, direction = 'center') {
  const throwsWithoutGoal = Math.max(
    0,
    Number.isFinite(noGoalRounds) ? Math.floor(noGoalRounds) : 0,
  );
  const stageIndex = Math.min(
    Math.floor(throwsWithoutGoal / noGoalThrowsPerTempoStep),
    ballSoundTempoStagesMs.length - 1,
  );
  const stage = ballSoundTempoStagesMs[stageIndex];
  return throwSoundDurationMs[stage][direction] ?? throwSoundDurationMs[stage].center;
}

export function resetBallSoundTempo() {
  return initialBallSoundIntervalMs;
}

export function defenseOpensAtFor(thrownAt, intervalMs) {
  const duration = Number.isFinite(intervalMs)
    ? Math.max(minimumBallSoundIntervalMs, intervalMs)
    : initialBallSoundIntervalMs;
  return thrownAt + Math.round(duration * (1 - defenseWindowRatio));
}
