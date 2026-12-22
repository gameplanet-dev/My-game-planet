// إبطال عقد صوت الاصطدام بالجدار — «مَن اصطدم؟»
//
// **ولماذا هذا الملف؟** لأن العطل كان **صوتين مخصّصين لا يُشغَّلان قطّ**،
// والكود يُطلق صوتاً واحداً لكل من اصطدم. وهذا من نوع «عطل لا يشتكي»:
// كل شيء يعمل، و`dart analyze` نظيف، واللاعب يسمع ارتطاماً — لكنه لا يسمع
// **مَن** ارتطم. والمعلومة تُفقد بلا رسالة خطأ.
//
// **وفيه عطل ثانٍ وُجد أثناء الإصلاح:** كان في `_eventAsset` فرع
// `'wall_collision' => …` وهو **ميت تماماً** — الخادم يُرسل الاصطدام بـ
// `sendError` (النوع `error`) لا بـ`saveAndBroadcast`، ولا اسم `wall_collision`
// في أي حدث مُذاع. فلو كان الإصلاح وُضع هناك وحده لَما وصل أبداً، ولبقيت
// الفحوص خضراء. **فالفحص يتحقّق من المسار الحيّ لا من وجود السطر.**
//
// التشغيل: `node tool/falsify_wall_collision_audio.mjs`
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
const matchPath = path.join(
  projectRoot,
  'agora_token_worker/src/imported_games/dark-island/match.js',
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

function readDartWithParts(filePath) {
  const main = readFileSync(filePath, 'utf8');
  const dir = path.dirname(filePath);
  let combined = main;
  for (const m of main.matchAll(/^part\s+'([^']+)';/gm)) {
    combined += '\n' + readFileSync(path.join(dir, m[1]), 'utf8');
  }
  return combined;
}

const rules = readFileSync(rulesPath, 'utf8');
const panel = readDartWithParts(panelPath);
const match = readFileSync(matchPath, 'utf8');

/** تقويم دالة اختيار صوت الاصطدام كما في Dart، من نصّها. */
function wallCollisionAsset(role) {
  // نقرأ الشرط من نصّ Dart: هل 'guardian' هو المميّز؟ ولا نكتبه هنا.
  const body = rules.match(
    /String\s+darkIslandWallCollisionAsset\(String\? role\)\s*=>\s*([\s\S]*?);/,
  );
  assert.ok(body, 'دالة اختيار صوت الاصطدام غير موجودة في `panel_rules.dart`');
  const source = body[1];
  const guardianAsset = source.match(
    /role\s*==\s*'guardian'\s*\?\s*'([^']+)'/,
  );
  assert.ok(
    guardianAsset,
    `لم يُطابق الشرط في نصّ الدالة: «${source.trim()}» ⇒ الفحص سيقيس العدم`,
  );
  const fallback = source.match(/:\s*'([^']+)'\s*$/m) ?? source.match(/:\s*'([^']+)'/);
  assert.ok(fallback, 'لم يُعثر على صوت الافتراضي');
  const fallbackAsset = fallback[1];
  // **والأصلان مختلفان** — وإلا فالدالة ترجع صوتاً واحداً ولا تمييز فيها.
  assert.notEqual(
    guardianAsset[1],
    fallbackAsset,
    'الفرعان يرجعان الأصل نفسه ⇒ الدالة لا تميّز شيئاً',
  );
  return role === 'guardian' ? guardianAsset[1] : fallbackAsset;
}

console.log('إبطال عقد صوت الاصطدام بالجدار');

// ١ — **الأصلان مختلفان فعلاً.** الحارس والهارب لهما صوتان، لا صوت واحد.
check('للدورين صوتان مختلفان لا صوت واحد مشترك', () => {
  const guardian = wallCollisionAsset('guardian');
  const runner = wallCollisionAsset('runner');
  assert.notEqual(
    guardian,
    runner,
    'الدوران يُشغّلان الأصل نفسه ⇒ لا تمييز، وهو العطل الأصلي',
  );
  assert.match(guardian, /guardian/, `صوت الحارس ليس صوت حارس: ${guardian}`);
  assert.match(runner, /runner/, `صوت الهارب ليس صوت هارب: ${runner}`);
});

// ٢ — **الافتراضي آمن.** دور مجهول أو متفرّج يجب أن يأخذ صوتاً لا صمتاً ولا
//      الأصل الأعلى خطراً على اللاعب المطارَد.
check('دور مجهول لا يُسقط الصوت إلى صمت', () => {
  for (const role of [null, undefined, '', 'spectator', 'unknown']) {
    const asset = wallCollisionAsset(role);
    assert.ok(
      asset && asset.endsWith('.wav'),
      `الدور «${role}» أعطى «${asset}» ⇒ صمت أو اسم مشوّه`,
    );
  }
});

// ٣ — **الوصلة في المسار الحيّ.** الاصطدام خطأ لا حدث؛ فالإصلاح يجب أن يكون
//      في `onError`. وهذا يمنع تكرار العطل الميت الذي وُجد أثناء الإصلاح.
check('الاختيار موصول في `onError` — وهو المسار الحيّ للاصطدام', () => {
  const onError = panel.match(/Future<void> onError\(String messageKey[^)]*\)\s*\{([\s\S]*?)\n  \}/);
  assert.ok(onError, 'دالة `onError` غير موجودة');
  assert.ok(
    /'wall_collision'\s*=>\s*darkIslandWallCollisionAsset\(role\)/.test(onError[1]),
    '`onError` لا يستعمل دالة الاختيار للجدار ⇒ الإصلاح لا يصل للاعب',
  );
  assert.ok(
    !/'wall_collision'\s*=>\s*'island_stone_impact\.wav'/.test(onError[1]),
    'صوت الاصطدام الواحد عاد إلى `onError` ⇒ التمييز ضاع',
  );
});

// ٤ — **والفرع الميت لا يعود.** وجود `'wall_collision'` في `_eventAsset` يوهم
//      أن الصوت يُشغَّل من هناك، وهو لا يُنفَّذ قطّ.
check('لا فرع ميت للجدار في مسار الأحداث', () => {
  // نقرأ جسم `_eventAsset` ونتحقّق أنه لا يذكر wall_collision كحالة.
  const eventAsset = panel.match(/final asset = switch \(event\.name\) \{([\s\S]*?)\n    \};/);
  assert.ok(eventAsset, 'مفتاح أصول الأحداث غير موجود');
  assert.ok(
    !/^\s*'wall_collision'\s*=>/m.test(eventAsset[1]),
    'فرع `wall_collision` عاد إلى مسار الأحداث — وهو ميت ولا يُنفَّذ، ' +
      'فيوهم أن الصوت يُشغَّل من هناك',
  );
});

// ٥ — **والفرع الميت كان ميتاً بالفعل: نحقّقه من الخادم.** هذا يثبت السبب لا
//      الظنّ — لو صار الاصطدام حدثاً مُذاعاً مستقبلاً سقط هذا الفحص ونبّهنا.
check('الخادم يُرسل الاصطدام كخطأ لا كحدث مُذاع', () => {
  assert.ok(
    /sendError\(socket,\s*"wall_collision"/.test(match),
    'الخادم لم يعد يُرسل `wall_collision` كخطأ ⇒ الفرضية تغيّرت، ' +
      'وراجع موضع الوصل في اللوحة',
  );
  const broadcast = [...match.matchAll(/saveAndBroadcast\("([a-z_]+)"/g)].map(
    (m) => m[1],
  );
  assert.ok(broadcast.length > 0, 'لم يُقرأ أي حدث مُذاع ⇒ الاستخراج أفسد');
  assert.ok(
    !broadcast.includes('wall_collision'),
    '`wall_collision` صار حدثاً مُذاعاً ⇒ المسار تغيّر، فيجب وصل الصوت ' +
      'هناك أيضاً وإلا فُقد',
  );
});

// ٦ — **الأصلان مذكوران في مكان واحد على الأقل.** قاعدة بلا أصل = صمت عند
//      التشغيل، ولا يكشفه أي مترجم.
check('الأصلان مذكوران في القاعدة', () => {
  for (const asset of ['wall_collision_runner', 'wall_collision_guardian']) {
    assert.ok(
      rules.includes(asset),
      `${asset} غير مذكور في ملف panel_rules.dart`,
    );
  }
});

if (failures > 0) {
  console.log(`\n✘ ${failures} فحصاً سقط من إبطال صوت الاصطدام.`);
  process.exit(1);
}
console.log('\n✔ كل فحوص الإبطال مرّت — صوت الاصطدام يميّز مَن ارتطم.');
