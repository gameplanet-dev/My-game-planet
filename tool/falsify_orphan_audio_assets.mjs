// إبطال حارس الأصول الصوتية اليتيمة — الفحوص التي تُثبت أن الحارس يرى.
//
// **ولماذا هذا الملف موجود؟** لأن هذا الحارس **أُبطل مرّتين وهو يبدو سليماً**:
//
// 1. نسخة كانت تُهمل كل نصّ فيه `$`، فبلّغت عن `runner_step_grass_one.wav`
//    و`island_ocean_night_background.mp3` وهما **يُشغَّلان فعلاً** (يُبنيان
//    بقالب نصّي). بلاغ كاذب يُفقد الحارس ثقته.
// 2. نسخة كانت تقبل كل نصّ فيه `$` نمطاً، فدخل نمط `^[^/]*\.wav$` من أصوات
//    المجتمع والصيانة و`'$_base/[^/]*\.m4a'` — وهو يطابق **كل ملف في أي
//    مجلد**، فختم الحارس بأن كل أصل مُشار إليه وصار **أعمى تماماً** والعطل
//    الذي وُلد له بقي في مكانه.
//
// فالحارس يحتاج برهاناً على أنه **يرى** (يكشف يتيماً مزروعاً) و**لا يكذب**
// (لا يبلّغ عن موجود مُشار إليه). وكلاهما هنا.
//
// التشغيل: `node tool/falsify_orphan_audio_assets.mjs`
import assert from 'node:assert/strict';
import { mkdtempSync, mkdirSync, rmSync, writeFileSync, readFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import path from 'node:path';
import {
  unreferencedAudioProblems,
  referencedAudioNames,
} from './check_orphan_audio_assets.mjs';

const PROJECT_ROOT = path.resolve('.');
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

/** مشروع مصغّر: `lib/` فيه ملف Dart، و`assets/…/dark-island/` فيه أصوات. */
function fixture({ dart, assets }) {
  const root = mkdtempSync(path.join(tmpdir(), 'orphan-audio-'));
  const lib = path.join(root, 'lib');
  const audio = path.join(root, 'assets', 'audio', 'games', 'dark-island');
  mkdirSync(lib, { recursive: true });
  mkdirSync(audio, { recursive: true });
  writeFileSync(path.join(lib, 'sample.dart'), dart, 'utf8');
  for (const name of assets) {
    writeFileSync(path.join(audio, name), 'x', 'utf8');
  }
  return root;
}

function problemsIn(setup) {
  const root = fixture(setup);
  try {
    return unreferencedAudioProblems({ root });
  } finally {
    rmSync(root, { recursive: true, force: true });
  }
}

console.log('إبطال حارس الأصول الصوتية اليتيمة');

// ١ — **يرى اليتيم.** هذا هو الفحص الذي لو سقط لكان الحارس زينة.
check('يكشف صوتاً موجوداً ولا يشير إليه الكود', () => {
  const problems = problemsIn({
    dart: "const a = 'something_else.wav';\n",
    assets: ['orphan_sound.wav'],
  });
  assert.equal(problems.length, 1, `توقّعنا بلاغاً واحداً، وجدنا ${problems.length}`);
  assert.ok(problems[0].includes('orphan_sound.wav'));
});

// ٢ — **لا يكذب على المُشار إليه.** الصوت المُشار إليه لا يُبلَّغ عنه.
check('لا يبلّغ عن صوت يشير إليه الكود', () => {
  const problems = problemsIn({
    dart: "const a = 'island_ui_click.wav';\n",
    assets: ['island_ui_click.wav'],
  });
  assert.deepEqual(problems, []);
});

// ٣ — **القالب النصّي مرجع.** `'runner_step_${surface}_one.wav'` يغطّي الثلاثة،
//      وهذا هو العطل الأول الذي أُبطل فيه الحارس.
check('القالب النصّي يُغطّي الأسماء التي ينتجها', () => {
  const problems = problemsIn({
    dart: "String step() => 'runner_step_\${surface}_one.wav';\n",
    assets: [
      'runner_step_grass_one.wav',
      'runner_step_stone_one.wav',
      'runner_step_wet_one.wav',
    ],
  });
  assert.deepEqual(problems, [], `بلاغات كاذبة: ${JSON.stringify(problems)}`);
});

// ٤ — **بادئة متغيّرة لا تُخفي الاسم الثابت.** `${_assetPrefix}island_ocean…`
check('بادئة متغيّرة لا تُسقط الاسم الثابت', () => {
  const problems = problemsIn({
    dart: "const p = '\${_assetPrefix}island_ocean_night_background.mp3';\n",
    assets: ['island_ocean_night_background.mp3'],
  });
  assert.deepEqual(problems, []);
});

// ٥ — **وهذا هو الإبطال الثاني: النمط الفضفاض.** اسم كله متغيّر لا يكون نمطاً،
//      وإلا صار `^[^/]*\.wav$` يُطابق كل شيء ويُعمي الحارس.
check('اسماً كلّه متغيّر لا يُعمي الحارس', () => {
  const problems = problemsIn({
    dart: "const a = '\$messageId.m4a';\nconst b = '\$_base/\$name.wav';\n",
    assets: ['truly_orphan.wav'],
  });
  assert.equal(
    problems.length,
    1,
    'النمط الفضفاض عمّى الحارس فلم يرَ اليتيم',
  );
});

// ٦ — **ولا يتسرّب نمط من مجلد آخر.** صوت الغرف ليس صوت اللعبة.
check('نمط من مجلد آخر لا يُحتسب لهذه اللعبة', () => {
  const problems = problemsIn({
    dart: "const a = 'assets/audio/rooms/voice_\${id}.m4a';\n",
    assets: ['room_like.wav'],
  });
  assert.equal(problems.length, 1, 'نمط من مجلد آخر عمّى الحارس');
});

// ٧ — **الشجرة الحقيقية خالية من الأصول اليتيمة بعدما وُصلت كلها بأحداثها.**
//      ونتحقّق في الوقت نفسه أن أصوات مسافة الحارسة لو فُقِدت في شجرة
//      اصطناعية فسيكشفها الحارس فوراً.
check('الشجرة الحقيقية بلا أصول يتيمة وحراس المسافة محفوظون', () => {
  const realProblems = unreferencedAudioProblems({ root: PROJECT_ROOT });
  assert.deepEqual(
    realProblems,
    [],
    `بقيت أصول يتيمة على القرص: ${JSON.stringify(realProblems)}`,
  );
  const missingDistance = problemsIn({
    dart: "const a = 'other.wav';\n",
    assets: [
      'guardian_distance_5m.wav',
      'guardian_distance_8m.wav',
      'guardian_distance_10m.wav',
    ],
  }).join('\n');
  for (const expected of [
    'guardian_distance_5m.wav',
    'guardian_distance_8m.wav',
    'guardian_distance_10m.wav',
  ]) {
    assert.ok(missingDistance.includes(expected));
  }
});

// ٨ — **ولا بلاغ كاذب على الشجرة الحقيقية.** الأصوات المُشار إليها فعلاً.
//
// **و`island_stone_impact.wav` أُزيل من هذه القائمة عن قصد.** كان فيها حين
// كان الكود يُشغّله لكل اصطدام بالجدار، وهو **لم يكن مُشاراً إليه إلا
// بالمصادفة**: الاسم كان مذكوراً في **تعليق** `panel_rules.dart`، والحارس
// ينزع التعليقات — فلا يحتسبه. فلمّا وُصل الصوتان المخصّصان ونُزعت الأسماء من
// الشرح، صار الحارس يُبلّغ عنه. **والبلاغ صحيح لا كاذب:** `island_stone_impact`
// فعلاً بلا مستعمل اليوم. وقد سُجِّل في `knownOrphanAudioAssets` إنذاراً لا
// حذفاً. وتركُه هنا كان سيُجبرنا على **إبقاء اسمٍ ميت في التعليق** ليبقى
// البلاغ صامتاً — أي أن نُصلح القياس بإفساد الكود.
check('الشجرة الحقيقية بلا بلاغ كاذب على المُشار إليه', () => {
  const problems = unreferencedAudioProblems({ root: PROJECT_ROOT }).join('\n');
  for (const referenced of [
    'island_ocean_night_background.mp3',
    'runner_step_grass_one.wav',
    'wall_collision_runner.wav',
    'wall_collision_guardian.wav',
    'airplane_overflight_loop.wav',
  ]) {
    assert.ok(
      !problems.includes(referenced),
      `بلاغ كاذب عن ${referenced} وهو يُشغَّل فعلاً`,
    );
  }
});

// ٩ — **الحارس لا يرمي على مشروع بلا أصوات.** مدخل غريب لا يُسقط الفحص كله.
check('مشروع بلا أصوات لا يُسقط الفحص', () => {
  const root = mkdtempSync(path.join(tmpdir(), 'orphan-empty-'));
  try {
    mkdirSync(path.join(root, 'lib'), { recursive: true });
    writeFileSync(path.join(root, 'lib', 'a.dart'), "const a = 'x.wav';", 'utf8');
    assert.deepEqual(unreferencedAudioProblems({ root }), []);
  } finally {
    rmSync(root, { recursive: true, force: true });
  }
});

// ١٠ — توثيق صريح: الدالة تُصدَّر للاستعمال من فحص الجاهزية.
check('الدالة والثابت مُصدَّران للاستعمال', () => {
  const source = readFileSync(
    path.join(PROJECT_ROOT, 'tool', 'check_orphan_audio_assets.mjs'),
    'utf8',
  );
  assert.ok(source.includes('export function unreferencedAudioProblems'));
  assert.ok(source.includes('export function referencedAudioNames'));
});

// ١١ — **مفتاح جدول بيانات ليس مرجعاً.** وهذا ثالث عمى أُبطل في هذا الحارس،
//      وأخبثها: لا نمط فضفاض ولا فرع مقلوب، بل **بيانات تُقلّد مرجعاً**.
//
//      وُجد بعد نقل معايرة المسموعية إلى `panel_rules.dart`: الجدول يحمل
//      `'island_bats_night_loop.mp3': -17.4`، فعدّه الحارس مرجعاً. فلمّا أُزيل
//      المرجع الحقيقي (توقّف استخدام الحلقة في المرحلة ٢) بقي الحارس يقول
//      «مُشار إليها» وهي ميتة تماماً — ولم يكشفها إلا قياس الشجرة الحقيقية.
check('مفتاح جدول رقمي لا يُحتسب مرجعاً', () => {
  const problems = problemsIn({
    dart:
      'const loudness = {\n' +
      "  'dead_loop.mp3': -17.4,\n" +
      "  'other_dead.mp3': -26.9,\n" +
      '};\n',
    assets: ['dead_loop.mp3', 'other_dead.mp3'],
  });
  assert.equal(
    problems.length,
    2,
    'مفتاح جدول قياس عُمّي الحارس فلم يرَ الصوتين الميتين — ' +
      'وهذا هو العمى الذي وُجد بعد نقل معايرة المسموعية',
  );
});

// ١٢ — **ولا يُنزع المرجع الحقيقي مع الجدول.** الخطر المقابل: لو نُزع كل ما
//      يتبعه `:` لنُزع أيضاً ما يلي مفتاحاً في جدول **مراجع** حقيقي.
check('حذف الجدول لا يُسقط المرجع الحقيقي', () => {
  const problems = problemsIn({
    dart:
      'const loudness = {\n' +
      "  'playing_loop.mp3': -17.4,\n" +
      '};\n' +
      "String ambience() => 'playing_loop.mp3';\n",
    assets: ['playing_loop.mp3'],
  });
  assert.deepEqual(
    problems,
    [],
    `بلاغ كاذب: ${JSON.stringify(problems)} — الجدول أُزيل مع مرجع حقيقي`,
  );
});

// ١٣ — **الشجرة الحقيقية تربط حلقة الخفافيش وحلقات المناطق بلا بلاغ يتيم.**
check('الشجرة الحقيقية تربط حلقة الخفافيش وحلقات المناطق كلها', () => {
  const problems = unreferencedAudioProblems({ root: PROJECT_ROOT }).join('\n');
  for (const live of [
    'island_bats_night_loop.mp3',
    'island_wind_north_loop.mp3',
    'island_rocks_west_loop.mp3',
    'rescue_start.wav',
    'island_card_whoosh.wav',
    'island_guardian_growl.wav',
    'island_guardian_roar.wav',
    'island_guardian_step_heavy.wav',
    'island_dark_drone.wav',
    'island_water_texture_ambient.wav',
    'island_water_texture_detail.wav',
    'island_stone_impact.wav',
  ]) {
    assert.ok(
      !problems.includes(live),
      `بلاغ يتيم عن ${live} رغم ربطه في اللوحة`,
    );
  }
});

// ١٤ — **الشرح ليس تنفيذاً.** الحارس ينزع تعليقات Dart قبل البحث عن المراجع
//      (وهو صواب: تعليق يذكر `foo.wav` لا يُشغّل شيئاً). لكن النزع يجعل
//      **اسم صوت مذكور في التعليق فقط لا يُحتسب مرجعاً** — فالاسم الحقيقي
//      الوحيد في الملف يجب أن يكون **خارج** التعليقات. وهذا الفحص وُلد من
//      عطل حقيقي: كان اسم `island_stone_impact.wav` يُحتسب مرجعاً **بمحض
//      المصادفة** لأن الشرح يذكره، ولمّا وُصل الصوتان المخصّصان ونُزعت
//      الأسماء من الشرح، صار يُبلَّغ عنه **كذباً** بأنه مُشار إليه.
//      فالفحص يقيس الوصف الذي يهمّ: أن يُدعم الاسم الذي نعتقده، فيُثبت أن
//      الاستخراج يرى **الكود** لا **الشرح**.
check('استخراج المراجع يرى الكود لا التعليقات', () => {
  // (أ) اسم في تعليق وحده لا يُحتسب مرجعاً — وهذا هو السلوك المقصود.
  assert.deepEqual(
    problemsIn({
      dart: "// يُشغَّل foo_bar.wav هنا\nconst a = 1;\n",
      assets: ['foo_bar.wav'],
    }).length,
    1,
    'اسماً في تعليق فقط لا يجوز أن يُحتسب مرجعاً — وإلا صار الشرح تنفيذاً',
  );
  // (ب) والاسم نفسه خارج التعليق يُحتسب — فالنزع لا يُبطل المراجع الحقيقية.
  assert.deepEqual(
    problemsIn({
      dart: "// يُشغَّل foo_bar.wav هنا\nconst a = 'foo_bar.wav';\n",
      assets: ['foo_bar.wav'],
    }),
    [],
    'النزع أُبطل مرجعاً حقيقياً كان خارج التعليق',
  );
});

if (failures > 0) {
  console.log(`\n✘ ${failures} فحصاً سقط من إبطال حارس الأصول اليتيمة.`);
  process.exit(1);
}
console.log('\n✔ كل فحوص الإبطال مرّت — الحارس يرى ولا يكذب.');
