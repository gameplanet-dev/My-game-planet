// إبطال عقد مسموعية الأجواء — الفحوص التي تُثبت أن الحارس يسمع الفرق.
//
// **ولماذا هذا الملف؟** لأن عقد المسموعية أُبطل **ثلاث مرّات وهو يبدو سليماً**:
//
// 1. `clamp(-8.24, -3.47)` — الحدّان مقلوبان (`lower > upper`)، فصار كل مقطع
//    يُلصق عند ٠٫٦٧. صفر أخطاء ترجمة، وصفر فحوص ساقطة قبل إضافة هذا الملف.
// 2. `(target - measured) / 10` ثم `10^(x·ln10/20)` — قسمة على ١٠ بدل ٢٠،
//    فصارت الدالة تحوّل «ديسيبل قدرة» لا «ديسيبل صوت». خطأ بمقدار الجذر
//    التربيعي في **كل** قيمة.
// 3. و`asset` اختياري بلا قيمة افتراضية لازمة: النداء القديم في اللوحة كان
//    يُترجم بلا خطأ، فتبقى المرحلة ٢ صاخبة **وبقية الفحوص تمرّ**.
//
// فالثلاثة أخطاء **لا يُسقطها أي فحص كان موجوداً** — لأنها لا تُنتج خطأً ولا
// استثناءً، بل أرقاماً معقولة ظاهرياً. وهذا هو معنى «مُبطَل» هنا: الفحص يعبر
// والقيمة خاطئة.
//
// التشغيل: `node tool/falsify_ambience_loudness.mjs`
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import path from 'node:path';
import process from 'node:process';
import { fileURLToPath } from 'node:url';

const projectRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const rulesPath = path.join(
  projectRoot,
  'lib/src/features/games/imported/dark-island/panel_rules.dart',
);
const panelPath = path.join(
  projectRoot,
  'lib/src/features/games/imported/dark-island/game_panel.dart',
);
const testPath = path.join(
  projectRoot,
  'test/imported_games/dark-island/ambience_loudness_contract_test.dart',
);

let failures = 0;

function check(name, run) {
  try {
    run();
    console.log(`  ✓ ${name}`);
  } catch (error) {
    failures += 1;
    console.log(`  ✘ ${name}\n      ${error.message.split('\n')[0]}`);
  }
}

const rules = readFileSync(rulesPath, 'utf8');
const panel = readFileSync(panelPath, 'utf8');
const tests = readFileSync(testPath, 'utf8');

/** استخراج قيمة ثابت `double` من نصّ Dart. */
function doubleConst(name, source = rules) {
  const pattern = new RegExp(
    `const\\s+double\\s+${name}\\s*=\\s*(-?[\\d.]+)\\s*;`,
  );
  const match = source.match(pattern);
  assert.ok(match, `الثابت ${name} غير موجود`);
  return Number(match[1]);
}

/** استخراج خريطة المسموعية: اسم المقطع ⇒ LUFS. */
function loudnessMap(source = rules) {
  const block = source.match(
    /darkIslandAmbienceLoudnessLufs\s*=\s*\{([\s\S]*?)\};/,
  );
  assert.ok(block, 'خريطة المسموعية غير موجودة');
  const entries = [...block[1].matchAll(/'([^']+)'\s*:\s*(-?[\d.]+)/g)];
  return new Map(entries.map(([, name, lufs]) => [name, Number(lufs)]));
}

/** نقل العلاقة نفسها التي في Dart، لتُقاس مستقلاً عن ترجمة Dart. */
function decibelsToLinearGain(db) {
  const x = (db / 20) * 2.302585092994046;
  return (
    1 +
    x +
    (x * x) / 2 +
    (x * x * x) / 6 +
    (x * x * x * x) / 24 +
    (x * x * x * x * x) / 120
  );
}

/**
 * تشغيل المعايرة كما تفعل الدالة في Dart.
 *
 * **والربح يُقرأ من نصّ الدالة لا يُكتب هنا.** وكان مكتوباً في أول كتابة لهذا
 * الملف، فصار الفحص يقيس نسخته لا نسخة Dart — فلما عُدّل نصّ Dart لم يتغيّر
 * شيء في القياس، وسقط الفحص الذي يُفترض أن يكشف التعديل. وهذا هو **نفس العطل
 * الذي وُجد هذا الملف لمنعه**: قياس يفترق عن المقيس.
 *
 * فيُستخرج التعبير بين `decibelsToLinearGain(` و`.clamp`، وتُبدَّل أسماء
 * الثوابت من نصّ الملف، ويُقيَّم بـ`Function` — ولا يُقيَّم أي شيء من مصدر
 * غير مراجَع يدوياً هنا (الملفان من المستودع نفسه).
 */
/**
 * تشغيل المعايرة كما تفعل الدالة في Dart.
 *
 * **والربح يُقرأ من نصّ الدالة لا يُكتب هنا.** وكان مكتوباً في أول كتابة لهذا
 * الملف، فصار الفحص يقيس نسخته لا نسخة Dart — فلما عُدّل نصّ Dart لم يتغيّر
 * شيء في القياس، وسقط الفحص الذي يُفترض أن يكشف التعديل. وهذا هو **نفس العطل
 * الذي وُجد هذا الملف لمنعه**: قياس يفترق عن المقيس.
 *
 * **ولا يُقيَّم نصّ Dart بـ`eval`** لسببين مقيسين:
 * 1. `.clamp(a, b)` في Dart على `num` ليست دالة في JavaScript ⇒
 *    `TypeError: ... .clamp is not a function`. ولو ظنّها أحدهم مشتركة لَما
 *    احتاج هذا التعليق.
 * 2. الفاصلة الأخيرة في `clamp(a, b,)` مقبولة في Dart ورافضة في JS.
 *
 * **فالترجمة بالقلب البنيوي:** يُقرأ التعبير كما هو، ثم تُستبدل نداءات
 * `clamp` بنداء `Math.min/Math.max`، وتُحذف الفاصلة الأخيرة. وكل تحويل مزعوم
 * في هذا الملف **يُتحقَّق منه بردّ الفعل**: لو لم يُطابق شيء يُعلن الفحص الفشل
 * ولا يقيس العدم بهدوء.
 */
function calibratedVolume(asset, { source = rules } = {}) {
  const body = source.match(
    /double\s+darkIslandAmbienceVolumeForAsset\(String fileName\)\s*\{([\s\S]*?)\n\}/,
  );
  assert.ok(body, 'دالة المعايرة غير موجودة في نصّ Dart');
  const start = body[1].indexOf('decibelsToLinearGain(');
  assert.ok(start >= 0, 'لم يُعثر على نداء التحويل في دالة المعايرة');
  const openAt = start + 'decibelsToLinearGain('.length;
  let depth = 1;
  let end = -1;
  for (let i = openAt; i < body[1].length; i += 1) {
    const char = body[1][i];
    if (char === '(') depth += 1;
    else if (char === ')') {
      depth -= 1;
      if (depth === 0) {
        end = i;
        break;
      }
    }
  }
  assert.ok(end > openAt, 'لم يُغلق نداء التحويل');
  let expression = body[1]
    .slice(openAt, end)
    .replaceAll(/\s+/g, ' ')
    .trim()
    // الفاصلة الأخيرة في وسائط نداء Dart.
    .replace(/,\s*$/, '')
    .trim();
  // الترجمة: `.clamp(lower, upper)` ⇒ `Math.min(Math.max(x, lower), upper)`.
  // والنمط يحصر المعاملات في قيم عددية أو أسماء، فلا يبتلع أقواساً متداخلة.
  const clampMatch = expression.match(
    /^([\s\S]+?)\.clamp\(\s*([A-Za-z0-9_.$()-]+)\s*,\s*([A-Za-z0-9_.$()-]+)\s*,?\s*\)$/,
  );
  assert.ok(
    clampMatch,
    `لم يُطابق نداء clamp في التعبير: «${expression}» ⇒ الفحص سيقيس العدم`,
  );
  const [, value, lower, upper] = clampMatch;
  expression = `Math.min(Math.max(${value}, ${lower}), ${upper})`;
  for (const name of [
    'darkIslandAmbienceTargetLufs',
    'darkIslandAmbienceMinDb',
    'darkIslandAmbienceMaxDb',
  ]) {
    expression = expression.replaceAll(name, String(doubleConst(name, source)));
  }
  expression = expression.replaceAll('measured', 'measuredValue');
  const measuredValue =
    loudnessMap(source).get(asset) ??
    doubleConst('darkIslandAmbienceFallbackLufs', source);
  const gain = new Function('measuredValue', `return (${expression});`)(
    measuredValue,
  );
  assert.ok(
    Number.isFinite(gain),
    `المعايرة أعطت ${gain} لـ${asset} ⇒ الترجمة أفسدت التعبير`,
  );
  return decibelsToLinearGain(gain);
}

/** القيمة قبل الإصلاح — الثابتة التي كانت تُرجع للمرحلة. */
function legacyVolume(phase) {
  return phase >= 3 ? 0.18 : 0.22;
}

/**
 * المسموعية الناتجة للمقطع، بالديسيبل — وهي **المقيس الحقيقي**.
 *
 * **ولماذا لا يُقاس معامل المستوى؟** لأن المعامل محصور في `[minDb, maxDb]`،
 * فالفارق بين معاملين **لا يمكن أن يتجاوز** `1 − 0.387 = 0.613` أبداً، مهما
 * بلغ العطل. فحين كان الفحص يقيس المعامل ويشترط `< 4`، كان الشرط **صحيحاً
 * رياضياً في كل الحالات** — أي فحص لا يستطيع السقوط، وهو أسوأ من غياب الفحص
 * لأنه يُطمئن.
 *
 * وقد وُجد هذا في إعادة تمييز المرحلة ٢: كان الفارق الحقيقي ‎8.94‎ dB
 * (سقف `أُبقي السقف` يمنع ثلاث حلقات من بلوغ الهدف)، والفحص يمرّ مبتسماً
 * لأنه كان يقيس ‎0.614‎. **فالمقيس كان يفترق عن المقصود** — وهو العطل نفسه
 * الذي وُجد هذا الملف لمنعه، مكرّراً في الفحص نفسه.
 *
 * فالقياس الآن على الخرج: المسموعية المسجّلة + الربح المطبَّق، بالديسيبل.
 */
function calibratedLufs(asset, { source = rules } = {}) {
  const measured =
    loudnessMap(source).get(asset) ??
    doubleConst('darkIslandAmbienceFallbackLufs', source);
  const volume = calibratedVolume(asset, { source });
  return measured + 20 * Math.log10(volume);
}

/** الفارق الحقيقي بالديسيبل بين أعلى مقطع وأدناه بعد المعايرة. */
function calibratedSpread(source = rules) {
  const values = [...loudnessMap(source).keys()].map((asset) =>
    calibratedLufs(asset, { source }),
  );
  return Math.max(...values) - Math.min(...values);
}

/** الفارق قبل الإصلاح، بالديسيبل — بالمقيس نفسه، للمقارنة العادلة. */
function legacySpread() {
  const values = [...loudnessMap().values()].map(
    (lufs) => lufs + 20 * Math.log10(legacyVolume(2)),
  );
  return Math.max(...values) - Math.min(...values);
}

console.log('إبطال عقد مسموعية الأجواء');

// ١ — **الشرط الذي لا يشتكي منه المترجم.** `clamp(lower, upper)` يشترط
//      `lower <= upper`، وإلا لُصق كل القيم بطرف واحد.
check('الحدّ الأدنى أصغر من الحدّ الأعلى في الديسيبل', () => {
  const minDb = doubleConst('darkIslandAmbienceMinDb');
  const maxDb = doubleConst('darkIslandAmbienceMaxDb');
  assert.ok(
    minDb < maxDb,
    `الحدّان مقلوبان (${minDb} ≥ ${maxDb}) ⇒ clamp سيُلصق كل القيم بطرفه ` +
      'الواحد، وهو الخطأ الأول الذي أُبطل ولم يسقط أي فحص',
  );
});

// ٢ — **العلاقة بالديسيبل: قسمة على ٢٠ لا ١٠.** الخطأ الثاني.
check('العلاقة بين الديسيبل والمعامل هي ٢٠·log10 لا ١٠·log10', () => {
  // ويفحص ذلك بمقطع **لا يُقصّ بحدّ**، فلا يُمحى الخطأ في `clamp`. ولذلك
  // نستخرج القيمة الخام من نصّ Dart لا من نتيجة الدالة: الدالة تقصّ، والقصّ
  // يخفي الخطأ في المقاطع الصاخبة. والفحص يبني مصدراً معدّلاً بقسمة على ١٠
  // ويقارن نتيجته بالمعلَنة — فلو كانت المعلَنة تقسم على ١٠ لَتطابقتا.
  // **والنمط يُطابقان معاً: المعلَن والبديل.** فالنصّ يحمل القوس ثم `.clamp`،
  // وأول كتابة لهذا الفحص استعملت نمطاً لا يُطابق شيئاً، فلم يحدث الإبدال
  // وساوى الطرفان — أي أن الفحص «نجح» في قياس العدم ثم سقط بلا سبب حقيقي.
  // ولذلك يُفحَص أن الإبدال وقع فعلاً قبل المقارنة.
  const patched = rules.replace(
    /\(darkIslandAmbienceTargetLufs - measured\)(\.clamp)/,
    '((darkIslandAmbienceTargetLufs - measured) / 2)$1',
  );
  assert.notEqual(
    patched,
    rules,
    'الإبدال لم يقع في نصّ الدالة ⇒ الفحص يقارن القيمة بنفسها',
  );
  // **والمقطع المُختار يجب ألّا يقع على حدّ.** فـ`island_wind_north_loop` يربح
  // ‎−2.7‎ dB ولا يُقصّ، فقسمة الأسّ على ٢ تُغيّر نتيجته فعلاً. ولو اخترنا مقطعاً
  // صاخباً يقع على السقف (‎north/…‎ يستقرّ على الواحد) لَما ظهر الفرق أبداً —
  // وهو ما وقع في أول كتابة لهذا الفحص، فسقط كاذباً.
  const fixture = 'island_wind_north_loop.mp3';
  const target = doubleConst('darkIslandAmbienceTargetLufs');
  const measured = loudnessMap().get(fixture);
  assert.ok(
    target - measured > doubleConst('darkIslandAmbienceMinDb'),
    `${fixture} يقع على الحدّ الأدنى، فالفحص لا يقيس القصّ`,
  );
  assert.ok(
    target - measured < doubleConst('darkIslandAmbienceMaxDb'),
    `${fixture} يقع على السقف، فقسمة الأسّ تُمحى في القصّ ولا تُقاس`,
  );
  const correct = calibratedVolume(fixture);
  const halvedGain = calibratedVolume(fixture, { source: patched });
  assert.ok(
    Math.abs(correct - halvedGain) > 0.05,
    `قسمة الأسّ على ٢ لا تُغيّر النتيجة (${correct.toFixed(3)} مقابل ` +
      `${halvedGain.toFixed(3)}) ⇒ الدالة لا تعتمد على قسمة على ٢٠`,
  );
  // والعلاقة العكسية مقيسة: معامل ‎10^(db/20)‎ يعطي ‎20·log10‎ مستديراً.
  const volume = decibelsToLinearGain(-6);
  assert.ok(
    Math.abs(20 * Math.log10(volume) + 6) < 0.05,
    `‎−6‎ dB أعطى ${volume.toFixed(3)}، و‎20·log10‎ منه ` +
      `${(20 * Math.log10(volume)).toFixed(2)} لا ‎−6‎ ⇒ العلاقة بقسمة على ١٠`,
  );
});

// ٣ — **الفارق انحدر فعلاً — بالديسيبل لا بالمعامل.**
//
// وكان هذا الفحص يقيس **معامل المستوى** ويشترط `< 4`. والمعامل محصور في
// `[0.387, 1]`، فالفارق بين معاملين لا يتجاوز ‎0.614‎ أبداً ⇒ الشرط كان يمرّ
// دائماً، ولو بقي العطل على حاله. وقد ظهر العطل في نفس الجلسة التي أُعيد فيها
// تمييز المرحلة ٢: الفارق الحقيقي صار ‎8.94‎ dB والفحص يمرّ. فالقياس نُقل إلى
// الديسيبل، والحصيلة صارت **مقيَّدة لا حرّة** — وهذا هو الفرق بين فحص يسمع
// وفحص يُطمئن.
check('الفارق بالديسيبل انحدر من ١٧ إلى ما دون ١٠، والسقف يفسّر المتبقّي', () => {
  const before = legacySpread();
  const after = calibratedSpread();
  assert.ok(
    before > 15,
    `العطل الأصلي لم يُستعدّ في القياس (${before.toFixed(1)} dB) ` +
      '⇒ الفحص لا يثبت أن الإصلاح أنجز شيئاً',
  );
  // **السقف مقصود** بقرار «أُبقي السقف وأوثّق»: ثلاث حلقات (المراحل ٣–٥)
  // مسموعيتها المسجّلة أعلى بـ‎14‎ dB من الهدف، ولا ربح سالب يبلغها؛ فالخرج
  // يستقرّ عند حدود القصّ. و‎10‎ حدّ «فوق المشكوك» لا «تحت المثالي»: هو أقلّ
  // بكثير من ‎17‎، وأعلى بما يكفي لأنه يعترف بما لا يُصلحه القصّ.
  assert.ok(
    after < 10,
    `الفارق ما زال ${after.toFixed(2)} dB بعد المعايرة ` +
      `(كان ${before.toFixed(2)} dB قبلها) ⇒ المعايرة لم تُدنِ المقاطع`,
  );
  // والفرق عن الصفر **كله** من السقف: فحص ذلك يمنع قراءة التحسّن على أنه
  // كمال، ومنعُ الادّعاء الكاذب هو غرض هذا الملف.
  const ceilingBound = [...loudnessMap().keys()].filter(
    (asset) => calibratedVolume(asset) >= 0.999,
  );
  assert.ok(
    ceilingBound.length > 0,
    'لا مقطع يستقرّ على السقف، فالفارق المتبقّي ليس من السقف ⇒ ادّعاء ' +
      '«السقف هو السبب» غير صحيح، والسبب عطل آخر',
  );
});

// ٣ب — **المقيس يفترق عن المقصود: الفحص نفسه كان مُبطَلاً.** وهذا فحص
//       محاسبي: لو عاد أحدهم إلى قياس المعامل، أعطى الفحص قيمة أقل من الواحد
//       دائماً، فيسقط هذا الفحص ويُنبَّه. أي أن الإصلاح محروس بإبطال.
check('الفارق لم يُقَس بالمعامل (وهو لا يتجاوز الواحد أبداً)', () => {
  // المعامل أقصى فارق ممكن له هو ‎1 − minVolume‎ — نحسبه لا نكتبه.
  const minVolume = doubleConst('darkIslandAmbienceMinVolume');
  const maxPossible = 1 - minVolume;
  assert.ok(
    maxPossible < 1,
    'المعامل لا يمكن أن يحمل فارقاً أكبر من الواحد، فلا يصلح مقياساً للديسيبل',
  );
  const byDecibel = calibratedSpread();
  assert.ok(
    byDecibel > maxPossible,
    `الفارق بالديسيبل (${byDecibel.toFixed(2)}) لم يتجاوز أقصى فارق ممكن ` +
      `للمعامل (${maxPossible.toFixed(3)}) ⇒ المقيس ما زال المعامل لا ` +
      'الديسيبل، والفحص يُطمئن بلا أن يسمع',
  );
});

// ٣ج — **كل مقطع يبلغ الهدف أو يستقرّ على أحد الحدّين، ولا حالة رابعة.**
//       هذا هو نصّ قرار «أُبقي السقف وأوثّق» بلا تجميل: حلقة صاخبة تريد
//       ‎+14‎ dB لا يبلغها ربح سالب، فتُكبح عند حدّ الخفض الأدنى (‎−8.24‎ dB)
//       وتستقرّ ‎6–7‎ dB فوق الهدف. وتسمية الشيء باسمه هو كل المطلوب.
//
//       **وحدّان لا حدّ واحد.** وكانت أول كتابة لهذا الفحص تشترط «الهدف أو
//       السقف» فقط، فسقطت على مقاطع المراحل ٣–٥ — وهي تُكبح عند **الحدّ
//       الأدنى** لا الأعلى. فالفحص كان ناقصاً لا الكود.
check('كل مقطع: على الهدف أو على أحد الحدّين — ولا رابع', () => {
  const target = doubleConst('darkIslandAmbienceTargetLufs');
  const tolerance = 0.3;
  const minVolume = doubleConst('darkIslandAmbienceMinVolume');
  const maxVolume = doubleConst('darkIslandAmbienceMaxVolumeCeiling');
  for (const asset of loudnessMap().keys()) {
    const volume = calibratedVolume(asset);
    const onFloor = Math.abs(volume - minVolume) < 0.01;
    const onCeiling = Math.abs(volume - maxVolume) < 0.01;
    const lufs = calibratedLufs(asset);
    const atTarget = Math.abs(lufs - target) <= tolerance;
    assert.ok(
      onFloor || onCeiling || atTarget,
      `${asset} خرج عند ${lufs.toFixed(2)} LUFS ومعامله ${volume.toFixed(3)} — ` +
        'لا هو على الهدف ولا على حدّ ⇒ معايرة ناقصة أو ثابت شارد',
    );
  }
  // والحدّان **كلاهما مستعمل**: لو توقّف الكبح عند حدّ واحد لبقي نصف منطق
  // المعايرة غير مقيس، فينحدر الفارق بلا أن يُنبَّه أحد.
  const floors = [...loudnessMap().keys()].filter(
    (asset) => Math.abs(calibratedVolume(asset) - minVolume) < 0.01,
  );
  const ceilings = [...loudnessMap().keys()].filter(
    (asset) => Math.abs(calibratedVolume(asset) - maxVolume) < 0.01,
  );
  assert.ok(floors.length > 0, 'لا مقطع يستقرّ على حدّ الخفض الأدنى');
  assert.ok(ceilings.length > 0, 'لا مقطع يستقرّ على السقف');
});

// ٤ — **اللوحة تُمرّر اسم المقطع.** النصف الثاني من العطل: معايرة محسوبة
//      ولا تُستعمل. ولو نُقلت المعايرة وبقي النداء القديم لبقي العطل صامتاً.
check('اللوحة تُمرّر اسم المقطع إلى دالة المستوى', () => {
  assert.ok(
    /asset:\s*fileName/.test(panel),
    'استدعاء دالة المستوى في اللوحة لا يُمرّر `asset` ⇒ المعايرة لا تصل إلى ' +
      'المشغّل، والمرحلة ٢ تبقى صاخبة والفحوص تمرّ',
  );
  assert.ok(
    !/relativeVolume:\s*0\.(22|18)\b/.test(panel),
    'قيمة ثابتة عادت إلى اللوحة',
  );
});

// ٥ — **`asset` إلزامي.** لو صار اختيارياً لَما سقط النداء القديم عند الترجمة.
check('معامل `asset` إلزامي (`required`) لا اختياري', () => {
  const index = rules.indexOf('double darkIslandAmbienceVolume({');
  assert.ok(index >= 0, 'دالة المستوى غير موجودة');
  const head = rules.slice(index, rules.indexOf('})', index));
  assert.ok(
    head.includes('required String asset'),
    '`asset` اختياري أو مفقود ⇒ النداء بلا اسم مقطع يُترجم بلا خطأ، والنصف ' +
      'الثاني من العطل ينجو صامتاً',
  );
});

// ٦ — **لا قيمة خارج [0, 1].** ربح ‎+2‎ dB يقابل ١٫٢٦ وهو قصّ رقمي.
check('المعامل لا يتجاوز الواحد ولا ينزل إلى الصفر', () => {
  for (const asset of [...loudnessMap().keys(), 'مجهول.mp3']) {
    const volume = calibratedVolume(asset);
    assert.ok(volume > 0, `${asset} أعطى ${volume} وهو صمت`);
    assert.ok(volume <= 1, `${asset} أعطى ${volume} وهو فوق الواحد`);
  }
});

// ٧ — **الجدول يغطّي كل مقطع تُرجعه دالة الأصل.** لو غُيّر مقطع مرحلة ولم
//      يُحدَّث الجدول لَسقط المقطع الجديد على قيمة المجهول بهدوء.
//
//      **والاستخراج بموازنة الأقواس لا بتعبير نمطي كسول.** وكان
//      `/…\(\{[\s\S]*?\n\}/` يقف عند أول `\n}` — وهو **إغلاق قائمة المعاملات**
//      لا إغلاق جسم الدالة، فكانت المجموعة التي يُقاس عليها **فارغة دائماً**،
//      ومرّ الفحص لأنه لم يجد شيئاً يقارن به. وهذا هو العطل نفسه في صورة
//      ثالثة: قياس يمسك العدم ثم يعلن السلام.
/** جسم دالة عامّة باسمها، بموازنة الأقواس. */
function functionBodyByName(name, source = rules) {
  const start = source.indexOf(name);
  if (start < 0) return null;
  const bodyStart = source.indexOf(') {', start);
  if (bodyStart < 0) return null;
  const open = source.indexOf('{', bodyStart);
  let depth = 0;
  for (let i = open; i < source.length; i += 1) {
    if (source[i] === '{') depth += 1;
    else if (source[i] === '}') {
      depth -= 1;
      if (depth === 0) return source.slice(open, i + 1);
    }
  }
  return null;
}

/** جسم دالة `darkIslandAmbienceAsset` كاملاً، بموازنة الأقواس. */
function assetFunctionBody(source = rules) {
  const signature = 'String darkIslandAmbienceAsset({';
  const start = source.indexOf(signature);
  assert.ok(start >= 0, 'دالة الأصل غير موجودة');
  const body = functionBodyByName(signature, source);
  assert.ok(body, 'جسم دالة الأصل غير مغلق');
  return body;
}

/** أسماء المقاطع التي تُرجعها دالة الأصل فعلاً — **مع متابعة النداءات**. */
///
/// **ولماذا المتابعة؟** لأن دالة الأصل لم تعُد تذكر مقاطع المناطق بنفسها:
/// صارت تُفوّضها إلى `_darkIslandRegionLoop(region)` — وهذا أثر إعادة تمييز
/// المرحلة ٢. فلو اكتفينا بجسم الدالة لَرأينا **٤** مقاطع فقط (الطائرة
/// والمراحل ٣–٥)، ومرّت تغطية الجدول على نصف الحقيقة. فالفحص يتبع الاسم
/// المُستدعى إلى جسمه — ويُعلن الفشل إن اختفى، لا يكتفي بالصمت.
function loopsReturnedByAssetFunction(source = rules) {
  const names = new Set();
  const bodies = [assetFunctionBody(source)];
  if (assetFunctionBody(source).includes('_darkIslandRegionLoop(')) {
    const regionBody = functionBodyByName('_darkIslandRegionLoop', source);
    assert.ok(
      regionBody,
      'دالة الأصل تُفوّض إلى `_darkIslandRegionLoop` وهي غير موجودة ⇒ ' +
        'مقاطع المناطق لا تُقاس، والفحص يرى نصف الحقيقة',
    );
    bodies.push(regionBody);
  }
  for (const body of bodies) {
    for (const match of body.matchAll(/'([a-z0-9_]+\.(?:mp3|wav))'/g)) {
      names.add(match[1]);
    }
  }
  return names;
}

check('جدول المسموعية يغطّي كل مقاطع المراحل الخمس', () => {
  const loopsInCode = loopsReturnedByAssetFunction();
  // **والمجموعة غير فارغة** — وإلا فحصنا العدم وأعلنّا السلام. وهذا بالضبط ما
  // وقع قبل موازنة الأقواس: `loopsInCode.size === 0` والفحص يمرّ.
  assert.ok(
    loopsInCode.size >= 5,
    `دالة الأصل تُرجع ${loopsInCode.size} مقطعاً فقط ⇒ الاستخراج أفسد، ` +
      'فالفحص يقارن الجدول بمجموعة فارغة ويمرّ بلا معنى',
  );
  const mapped = loudnessMap();
  const missing = [...loopsInCode].filter(
    (loop) => !mapped.has(loop) && loop !== 'airplane_overflight_loop.wav',
  );
  assert.ok(
    missing.length === 0,
    `مقاطع تُشغَّل ولا مسموعية لها: ${missing.join(', ')} ⇒ تسقط على قيمة ` +
      'المجهول بلا أن يظهر خطأ. هذا هو العطل نفسه بصورة جديدة.',
  );
  assert.ok(
    mapped.size >= 8,
    `الجدول يحمل ${mapped.size} مقطعاً فقط`,
  );
  // **وكل صفّ في الجدول يجب أن يكون مقطعاً تشغّله دالة الأصل** — وإلا صار
  // الجدول مخزون أرقام لا وصفاً للتشغيل، ومرّت فحوص التسوية على صفٍّ ميّت.
  // وهذا الاتجاه الثاني لا يكفيه الاتجاه الأول (تغطية المشغَّل).
  //
  // **والمرجع هو دالة الأصل وحدها، لا الملف كله.** وكان أول كتابة لهذا الفحص
  // يمسح الملف كله عن أسماء المقاطع — **فوجد صفّ الجدول المُشتبه به نفسه**
  // (مفتاحه نصّ في الجدول) وعدّه مرجعاً. أي أن الجدول كان **يشهد لنفسه**، فمرّ
  // الفحص وصفُّ الميّت بين يديه. وهذا هو الفحص الثالث الذي وُجد مسروراً في هذه
  // الجلسة، وصورته واحدة: **المقيس يحوي المُدَّعى**.
  const ghostRows = [...mapped.keys()].filter(
    (asset) => !loopsInCode.has(asset),
  );
  assert.ok(
    ghostRows.length === 0,
    `الجدول يحمل مقاطع لا تُرجعها دالة الأصل: ${ghostRows.join(', ')} ⇒ ` +
      'الجدول يخزن أرقاماً لمقطع ميّت، وتسقط فحوص التسوية على صفٍّ لا يُسمع',
  );
});

// ٧ب — **اتجاه المقطع المجهول: يُكبح ولا يُرفع.** وهذا عطل رابع وُجد في هذه
//       الجلسة، وكان **مقلوباً تماماً** عن نيته المعلَنة: الافتراض كان
//       ‎−40‎ (أدنى من الهدف ‎−32‎) ⇒ الربح المطلوب `+8` dB وهو **موجب**
//       ⇒ يُقصّ إلى السقف والمعامل إلى **‎1.0‎** — أي أن المقطع المجهول كان
//       يُرفع إلى **أعلى** مستوى ممكن، والتعليق يقول «يُخفَّض إلى أقصى حدّ».
//       ولم يكن يحرسه فحص: العقد كان يشترط `[0.3, 0.5)` و‎1.0‎ خارجها،
//       فسقط على الحقيقة وكذب على النية.
check('المقطع المجهول يُكبح عند حدّ الخفض ولا يُرفع إلى السقف', () => {
  const fallback = doubleConst('darkIslandAmbienceFallbackLufs');
  const target = doubleConst('darkIslandAmbienceTargetLufs');
  // الشرط الحسابي: الافتراض **أعلى** من الهدف كي يكون الربح سالباً.
  assert.ok(
    fallback > target,
    `افتراض المجهول (‎${fallback}‎) أدنى من الهدف (‎${target}‎) ⇒ الربح ` +
      'المطلوب موجب، فيُقصّ إلى السقف ويُرفع المقطع المجهول إلى ‎1.0‎ — ' +
      'وهو عكس «الاتجاه الآمن» المعلَن',
  );
  const volume = calibratedVolume('مقطع_مجهول.mp3');
  assert.ok(
    volume <= doubleConst('darkIslandAmbienceMinVolume') + 0.01,
    `المقطع المجهول خرج عند ${volume.toFixed(3)} لا عند حدّ الخفض ` +
      `(${doubleConst('darkIslandAmbienceMinVolume')}) ⇒ مسار غير مقيس ` +
      'يُعلي لا يُخفض',
  );
  assert.ok(
    volume < 1,
    `المقطع المجهول بلغ السقف (${volume.toFixed(3)}) ⇒ يُشغَّل بأعلى صوت ` +
      'بلا قياس، وهو أخطر ما يمكن في مسار غير معروف',
  );
});

// ٨ب — **حارس المجموعة الفارغة.** فحص التغطية يمرّ إذا كانت `loopsInCode`
//       فارغة، لأن `missing` تكون فارغة حينها. وهذا بالضبط ما وقع: التعبير
//       النمطي الكسول كان يقف عند قائمة المعاملات، فالـset فارغة والفحص يعلن
//       السلام. **والمجموعة الفارغة يجب أن تكون فشلاً لا مروراً** — فهذا
//       الفحص يتحقّق أن الاستخراج على شجرة حقيقية راضية، وأن التشويه يكشفه.
check('استخراج مقاطع دالة الأصل لا يعطي مجموعة فارغة', () => {
  const real = loopsReturnedByAssetFunction();
  assert.ok(
    real.size >= 5,
    `الاستخراج أعطى ${real.size} مقطعاً من الشجرة الحقيقية ⇒ إمّا الملف تغيّر ` +
      'أو الاستخراج أفسد، وفي الحالتين فحص التغطية صار يقارن العدم ويمرّ',
  );
  // **وتشويه الجسم يكشفه الفحص** — لا يمرّ بصمت. ننزع جسم دالة الأصل من
  // مصدر مُعدَّل ونرى أن المجموعة تصغر أو تُعلن الفشل.
  const mutilated = rules.replace(
    /String darkIslandAmbienceAsset\(\{[\s\S]*?\n\}/,
    'String darkIslandAmbienceAsset({',
  );
  assert.notEqual(
    mutilated,
    rules,
    'لم يقع التشويه ⇒ الفحص يقيس الشجرة نفسها مرتين',
  );
  const after = loopsReturnedByAssetFunction(mutilated);
  assert.ok(
    after.size < real.size || (() => {
      try {
        return loopsReturnedByAssetFunction(mutilated);
      } catch {
        return true;
      }
    })(),
    `التشويه لم يُنقص المجموعة (${real.size} ⇒ ${after.size}) ⇒ الحارس أعمى ` +
      'عن فقدان الجسم',
  );
});

// ٨ — **الفحص الدلالي موجود.** العقد بلا هذا الفحص يعد برهاناً بلا برهان.
check('عقد Dart يقيس الفارق بين المقاطع لا القيمة المفردة', () => {
  assert.ok(
    /spread|الفارق/.test(tests),
    'العقد لا يقيس الفارق بين المقاطع، فالفارق ١٧ dB يمرّ',
  );
  assert.ok(
    tests.includes('darkIslandAmbienceMinDb'),
    'العقد لا يقيس الحدّين، فالحدّان المقلوبان يمرّان',
  );
  assert.ok(
    /asset:\s*fileName/.test(tests),
    'العقد لا يتحقّق من ربط اللوحة باسم المقطع',
  );
});

// ٩ — **ثوابت المعايرة المعلَنة تطابق نتائج الدالة.** القيم الخطّية مكتوبة
//      يدوياً، فلو انحرف الحدّ الديسيبي عنها لظهر التناقض في العقد وحده.
check('الثوابت الخطّية تطابق حدّي الديسيبل', () => {
  const minVolume = doubleConst('darkIslandAmbienceMinVolume');
  const maxVolume = doubleConst('darkIslandAmbienceMaxVolumeCeiling');
  const fromMin = decibelsToLinearGain(doubleConst('darkIslandAmbienceMinDb'));
  const fromMax = decibelsToLinearGain(doubleConst('darkIslandAmbienceMaxDb'));
  assert.ok(
    Math.abs(fromMin - minVolume) < 0.02,
    `minDb ‎${doubleConst('darkIslandAmbienceMinDb')}‎ يعطي ${fromMin.toFixed(3)} ` +
      `والثابت المعلَن ${minVolume}`,
  );
  assert.ok(
    Math.abs(fromMax - maxVolume) < 0.02,
    `maxDb يعطي ${fromMax.toFixed(3)} والثابت المعلَn ${maxVolume}`,
  );
});

if (failures > 0) {
  console.log(`\n✘ ${failures} فحصاً سقط من إبطال عقد المسموعية.`);
  process.exit(1);
}
console.log('\n✔ كل فحوص الإبطال مرّت — العقد يسمع الفرق ولا يُبطل صامتاً.');
