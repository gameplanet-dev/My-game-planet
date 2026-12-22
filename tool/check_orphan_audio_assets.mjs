// **الحارس المعاكس: كل صوت على القرص يجب أن يشير إليه كود.**
//
// **العطل المقيس:** `check_audio_references.mjs` يفحص اتجاهاً واحداً —
// «مرجع في الكود ⇒ ملف على القرص». وهو يمرّ بنجاح تام على لعبة فيها أصوات
// صُنعت خصيصاً ولا يشير إليها سطر واحد. وقِيس في «جزيرة الظلام» أنّ
// `guardian_distance_5m.wav` و`8m` و`10m` و`guardian_far_cue.wav` موجودة على
// القرص، **وقياس مسافة الحارسة معطَّل تماماً** — وهي المعلومة التي يقوم عليها
// قرار الهارب الكفيف: أيقترب أم يبتعد. وكذلك `wall_collision_runner.wav`
// و`wall_collision_guardian.wav` (الكود يستعمل `island_stone_impact.wav`
// للجميع)، و`rescue_start.wav`، و`island_card_whoosh.wav`، و`island_guardian_growl.wav`.
//
// **ولماذا هذا أخطر من العطل الأول؟** لأن الاتجاه الأول يُنتج **صوتاً لا يُسمع
// حين يُطلب**، وهذا يُنتج **معلومة غائبة أصلاً عن اللاعب**. وكلا الفشلين صامت:
// المسارات لا تُحلّ إلى ملف، والتشغيل يلتقط الاستثناء في `catch (_) {}`، فيمرّ
// البناء والتحليل والاختبارات. فلا يُكتشف النقص إلا بالسمع — ولا يُكتشف أبداً
// ما لم يُطلَب قطّ.
//
// **ولا يُصلح تلقائياً ولا يُحذف الأصل.** الصوت الذي لا يُشار إليه اليوم قد يكون
// مقصوداً لميزة قادمة (كما في `INITIAL_SPAWN_CONFIG.runners` الفتحة الرابعة
// المُبقاة عمداً)، والحذف قرار مالك. فالحارس يُبلِّغ ويشرح، والقرار له.
//
// **والحلّ يستعمل محمّل المراجع نفسه** (`audioReferencesIn`) لا نسخة ثانية منه،
// فلا يفترق الاتجاهان عند أول تغيير في قواعد المطابقة.
import { readdirSync, readFileSync } from 'node:fs';
import path from 'node:path';
import process from 'node:process';
import { fileURLToPath } from 'node:url';
import { audioReferencesIn } from './game_import/audio_reference.mjs';
import { stripDartComments, dartFilesUnder } from './check_audio_references.mjs';

const projectRoot = path.resolve(
  path.dirname(fileURLToPath(import.meta.url)),
  '..',
);

/** كل ملفات الصوت تحت مجلد، بنسبتها من المجلد. لا ترمي إن غاب. */
export function audioFilesUnder(directory) {
  const files = [];
  const walk = (current) => {
    let entries;
    try {
      entries = readdirSync(current, { withFileTypes: true });
    } catch {
      return;
    }
    for (const entry of entries) {
      const full = path.join(current, entry.name);
      if (entry.isDirectory()) {
        walk(full);
        continue;
      }
      if (entry.isFile() && /\.(wav|mp3|ogg|m4a|aac|flac|aif|aiff)$/i.test(entry.name)) {
        files.push(path.relative(directory, full).split(path.sep).join('/'));
      }
    }
  };
  walk(directory);
  return files;
}

/**
 * **أسماء الملفات التي يشير إليها كود Dart تحت `lib/` فعلينا.**
 *
 * والأسماء تُقارن **بلا امتداد**، لأن هذا هو المعنى الذي يهمّ هنا: ملف
 * `island_stone_impact.wav` مُشار إليه ولو كُتب في الكود `.mp3` — فالتشغيل
 * يجرّب الامتداد البديل بنفسه (انظر `fallbackOf`). فالمقارنة بالاسم الكامل
 * كانت ستُنتج بلاغاً كاذباً عن صوت يعمل فعلاً.
 *
 * **والأسماء المبنيّة من متغيّر تُطابَق بنمط، لا تُهمَل.** وكان إهمال ما فيه
 * `$` (وهو ما يفعله `audioReferencesIn` عمداً لفحص الاتجاه الأول) سيُنتج هنا
 * بلاغين كاذبين صافيين: `runner_step_grass_one.wav` يُبنى
 * `'runner_step_${surface}_one.wav'`، و`island_ocean_night_background.mp3` يُبنى
 * `'${_assetPrefix}island_ocean_night_background.mp3'`. وكلاهما **يُشغَّل فعلاً**.
 * والبلاغ الكاذب يُفقد الحارس قيمته أكثر مما تُفقدها ثغرة.
 *
 * **ولا يُقبل كل نصّ فيه `$` نمطاً.** هذا هو الفخّ الذي أُبطل هنا مرّتين:
 * `'$messageId.m4a'` و`'$_base/$name.m4a'` — في أصوات المجتمع والصيانة —
 * تنتج `^[^/]*\.wav$` التي **تطابق كل ملف في أي مجلد**، فيُختم الحارس بأن كل
 * أصل مُشار إليه ويصير الفحص أعمى تماماً. فالنمط يُقبل بشرطين:
 *
 * 1. **ألّا يكون الاسم كله متغيّراً** — فلا بدّ من جزء ثابت يُعرّفه
 *    (`runner_step_..._one` ثابت، و`$messageId` ليس اسماً بل مشهد).
 * 2. **أن يُذكر المجلد المستهدف في النصّ نفسه** (`games/dark-island`)
 *    أو ألّا يحمل النصّ أي مجلد أصلاً (فيُحلّ في مجلد اللعبة عند التشغيل).
 *    وهكذا لا يتسرّب نمط من أصوات الغرف أو رمية كرة الهدف إلى أصوات اللعبة.
 */
export function referencedAudioNames({
  root = projectRoot,
  assetFolder = 'dark-island',
  strip = true,
} = {}) {
  const names = new Set();
  const patterns = new Set();
  for (const file of dartFilesUnder(path.join(root, 'lib'))) {
    const raw = strip
      ? stripDartComments(readFileSafe(file))
      : readFileSafe(file);
    // **بيانات الجداول تُنزَع أولاً، لأنها ليست مراجع.**
    //
    // وُجد هذا الثقب بعد أن نُقلت معايرة المسموعية إلى `panel_rules.dart`:
    // الجدول يحمل `'island_bats_night_loop.mp3': -17.4`، والحارس كان يعدّ
    // **مفتاح الجدول** مرجعاً في الكود. فلمّا أُزيل المرجع الحقيقي (توقّف
    // استخدام الحلقة في المرحلة ٢) **بقي الحارس أعمى** وقال «مُشار إليه»
    // وهو ميت. وهذا أسوأ أنواع العمى: بيانات تُقلّد مرجعاً.
    //
    // **والتمييز:** مرجع الكود يُمرَّر إلى مشغّل (`foo.wav` في موضع قيمة)،
    // ومفتاح الجدول يتبعه `:` وقيمة رقمية. فنُنزع أولاً مدخلات الجداول
    // الرقمية: `'name.ext': 123.4` — وهي بلا استثناء **بيانات قياس**.
    const withoutTables = raw.replace(
      /'[^'\\\n]*\.(?:wav|mp3|ogg|m4a|aac|flac|aif|aiff)'\s*:\s*-?[\d.]+/gi,
      '"_table_entry_"',
    );
    // النصوص الحرفية المفردة والمزدوجة، بما فيها ما فيه `$`.
    for (const match of withoutTables.matchAll(/'([^'\\\n]*)'|"([^"\\\n]*)"/g)) {
      const value = (match[1] ?? match[2] ?? '').trim();
      if (!/\.(wav|mp3|ogg|m4a|aac|flac|aif|aiff)$/i.test(value)) continue;
      const base = value.split('/').at(-1);
      const stem = base.replace(/\.[^.]+$/, '');
      if (stem === '') continue;
      // النصّ الخالي من `$` اسم صريح: يُقارن بالجذر مباشرةً.
      if (!value.includes('$')) {
        names.add(stem.toLowerCase());
        continue;
      }
      // وفيه `$`: لا بدّ من جزء ثابت، ومن انتمائه إلى مجلد اللعبة.
      if (stem.replace(/\$\{[^}]*\}|\$[A-Za-z_][A-Za-z0-9_]*/g, '').replace(/\$/g, '') === '') continue;
      // **والانتماء يُثبَت ولا يُفترض.** وهذا الموضع أُبطل مرّتين، فشرطاه
      // مكتوبان بالدليل لا بالغياب:
      //
      // أ) النصّ يسمّي مجلد اللعبة صريحاً (`assets/…/dark-island/…`)، أو
      // ب) النصّ **يبدأ ببادئة متغيّرة ملتصقة بالاسم** (`${_assetPrefix}foo`)،
      //    وهي صيغة هذا المشروع: مجلد اللعبة في متغيّر والاسم يُبنى عليه.
      //
      // **ولماذا رُفض البديل السهل «اسمٌ بلا أي مجلد»؟** لأنه كان يُدخل أنماطاً
      // من أصوات الغرف والمجتمع (`'voice_${id}.m4a'`, `'$messageId.m4a'`)، وهي
      // أسماء لا تنتمي إلى هذه اللعبة، وبعضها ينتج نمطاً يطابق كل ملف فيُعمي
      // الحارس كله. والغياب ليس دليلاً على الانتماء؛ والدليل هو التسمية أو
      // البادئة الملتصقة.
      const declaresFolder = value.split('/').includes(assetFolder);
      // **وبادئة المجلد قد تكون متغيّراً ملتصقاً بالاسم مباشرةً**
      // (`${_assetPrefix}foo`)، وقد تكون **الاسم نفسه جزؤه ثابت مميّز**
      // (`runner_step_${surface}_one` — ثابته `runner_step_` و`_one`).
      //
      // **والفارق بينه وبين اسم الغرفة ليس المزاج بل الطول:** اسم لعبة يحمل
      // دلالة اللعبة (`runner_step_`)، واسم غرفة أو مجتمع عامّ لا يحمل إلا
      // كلمة واحدة (`voice_`, `evidence_`) أو لا يحمل شيئاً (`$messageId`).
      // والحدّ المُقيس هنا **٦ أحرف ثابتة على الأقل قبل أول متغيّر** — وهو ما
      // يفصل `runner_step_` عن `voice_`، ويفصل `island_` عن `$_`. وحدٌّ رقميّ
      // صريح خير من قاعدة ضمنية تفترق عند أول إضافة.
      const stablePrefix = (base.match(/^[A-Za-z0-9_]*/)?.[0] ?? '');
      const startsWithVariablePrefix =
        !value.includes('/') && /^\$\{[^}]+\}/.test(value);
      const hasDistinctName = stablePrefix.length >= 6;
      if (!declaresFolder && !startsWithVariablePrefix && !hasDistinctName) {
        continue;
      }
      patterns.add(dollarPatternToRegExp(base));
    }
  }
  return { names, patterns };
}

function readFileSafe(file) {
  try {
    return readFileSync(file, 'utf8');
  } catch {
    return '';
  }
}

/**
 * يحوّل اسم ملف فيه `${...}` إلى تعبير نمطي يطابق أي اسم في الموضع نفسه.
 *
 * ويُبنى بالإبدال لا بكتابة التعبير مباشرةً، لأن `$` في تعبير نمطي تعني نهاية
 * السطر. وكل `${...}` تصير `[^/]*` — أي «أي شيء داخل الجزء نفسه من المسار»،
 * فلا يعبر المتغيّر فاصل مجلد (`/`).
 *
 * **ويُطبَّق على اسم الملف وحده لا على المسار:** فالمسار يحمل بادئة متغيّرة
 * (`${_assetPrefix}`)، ومطابقة المسار كاملاً كانت ستحتاج تخمين المجلد. والاسم
 * وحده كافٍ، لأن المجلد يُحكم عليه في [referencedAudioNames] قبل الوصول إلى هنا.
 */
function dollarPatternToRegExp(name) {
  const escaped = name.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  return new RegExp(
    `^${escaped.replace(/\\\$\\\{[^}]*\\\}|\\\$[A-Za-z_][A-Za-z0-9_]*/g, '[^/]*')}$`,
    'i',
  );
}

/**
 * الأصوات الموجودة على القرص ولا يشير إليها أي كود.
 *
 * ويُعاد ما هو **أخطر أولاً**: أصوات اللعب التي تُغيّر قراراً (مسافة · اصطدام ·
 * إنقاذ) قبل المؤثرات التجميلية. والترتيب من بادئة الاسم، فالأسماء في هذا
 * المشروع مبنيّة على هذا المعنى (`guardian_distance_` · `wall_collision_`).
 */
export function unreferencedAudioProblems({
  root = projectRoot,
  directory = 'assets/audio/games/dark-island',
} = {}) {
  const absolute = path.join(root, directory);
  const assetFolder = directory.split('/').filter(Boolean).at(-1);
  const { names, patterns } = referencedAudioNames({ root, assetFolder });

  // **ولا يُقصّ الفحص عند غياب المراجع.** كان هنا `return []` حين تفرغ
  // `names` و`patterns` معاً، وهو **مقلوب**: فراغ المراجع يعني أن **كل** أصل
  // يتيم، لا أن لا يتيم فيهم. وكان يُعمي الحارس في الحالة الوحيدة التي يُفترض
  // أن يصرخ فيها بأعلى صوته — مشروعٌ لم يُذكر فيه أي صوت بعد (`lib/` فارغ أو
  // أصواته تُبنى كلها بمتغيّرات لا جزء ثابت فيها).
  //
  // وهذا هو **ثالث** إبطال لهذا الحارس: الأول أسقط القوالب النصّية فبلّغ كاذباً،
  // والثاني قبِلها كلها فعمِي، وهذا أسقطه عند فراغ المراجع فعَمِي في الموضع
  // نفسه من الجهة المعاكسة. والفحص ٥ في `falsify_orphan_audio_assets.mjs` هو
  // الذي يمسك هذا الباب.
  //
  // **والشرط الوحيد المشروع للتوقّف هو فراغ القرص**، وهو ما يتكفّل به السطر
  // التالي. فإن لم يكن في المجلد صوت واحد فلا يتيم هناك — ولو خلا الكود من
  // كل مرجع.
  const files = audioFilesUnder(absolute);
  if (files.length === 0) return [];

  const isReferenced = (file) => {
    const base = file.split('/').at(-1);
    const stem = base.replace(/\.[^.]+$/, '');
    if (names.has(stem.toLowerCase())) return true;
    for (const pattern of patterns) {
      if (pattern.test(base)) return true;
    }
    return false;
  };

  const orphaned = files
    .filter((file) => !isReferenced(file))
    .sort((left, right) => left.localeCompare(right));

  return orphaned.map(
    (file) =>
      `${directory}/${file} موجود على القرص ولا يشير إليه أي كود في lib/ ` +
      '⇒ لن يُشغَّل قطّ ولن يظهر أي خطأ. إمّا أنه أصل مقصود لميزة قادمة ' +
      '(فوثّقه)، أو أنه بقايا مرجع حُذف (فاللاعب يفقد المعلومة التي كان يحملها).',
  );
}

/**
 * **مجموعة مرجعية محروسة:** أُوصلت كل الأصول التي كانت يتيمة سابقاً
 * (مسافات الحارسة · الإنقاذ · هدير/زئير/خطى الحارسة · طائرة/اصطدام صخري ·
 * تفاصيل ومياه الجنوب · خفافيش المرحلة ٢ · درونات التوتر · بطاقات) بأحداثها
 * المناسبة في `game_panel_audio.dart` و`game_panel.dart`، فصارت القائمة فارغة.
 */
export const knownOrphanAudioAssets = [];

if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const problems = unreferencedAudioProblems();
  if (problems.length === 0) {
    console.log('✔ كل صوت على القرص يشير إليه كود في lib/.');
  } else {
    console.log(`✘ ${problems.length} صوتاً بلا مرجع في الكود:`);
    for (const problem of problems) console.log(`  - ${problem}`);
    process.exitCode = 1;
  }
}
