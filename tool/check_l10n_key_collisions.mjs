// فحص تعارض المفاتيح بين قواميس اللغة — GamePlanet
// ================================================
//
// **العطل الذي وُلد منه:** مفتاح يعرّفه قاموسان في نفس اللغة، فيفوز الأخير
// في ترتيب الانتشار **صامتاً**. وقد وقع فعلاً: `block_duration` كان يعرّف
// «حظر» بـ`Block` بينما `englishAdmin` يعرّفه بـ`Ban`، فكان أحد التعريفين
// يختفي بلا أن يشكو أحد — والفرنسية كانت تعرض `Bloquer` بينما بقية التطبيق
// تعرض `Bannir`.
//
// **ولماذا لا يكشفه أي فحص آخر:** المعجم يدمج الخرائط بـ`...`، والدمج
// **لا يُخطئ عند التكرار** — بل يُسكت الأول. فلا البناء ولا `flutter analyze`
// ولا فحص التغطية يرى شيئاً.
//
// **ما يميّزه هذا الفحص:** يعطي كل مفتاح قيمته **واسم الخريطة التي كتبته**،
// ويقارن. فالتكرار بقيمة متطابقة عيب تجميلي، أما التكرار **بقيمة مختلفة**
// فعطل: نصّ كُتب ثم لم يُقرأ قطّ.
//
// التشغيل:  node tool/check_l10n_key_collisions.mjs
//           node tool/check_l10n_key_collisions.mjs --strict   (يفشل عند وجود تعارض)
//           node tool/check_l10n_key_collisions.mjs --baseline=tool/l10n_collision_baseline.json
//           node tool/check_l10n_key_collisions.mjs --write-baseline=tool/l10n_collision_baseline.json
//
// **ولماذا `--strict` اختياري ولا يفشل افتراضاً:** التعارضات القائمة قرار
// مفردات لا عطل بناء: أيّ كلمة تُعتمد لـ«حظر» — `Block` أم `Ban`؟ وفحص يفشل
// افتراضاً يُنتج أحمر دائماً فيُتجاهَل. فالوضع الافتراضي **تقرير**، و`--strict`
// لمن أراد تثبيت النتيجة بعد حسم المفردات.
//
// **و`--baseline` هو الحلّ الوسط المستعمل فعلاً:** التعارضات القائمة تُثبَّت في
// ملف خط أساس، والفحص يفشل عند **تعارض جديد** وحده. فالقرار المفرداتي القديم
// يبقى مفتوحاً بلا أن يوقف العمل، لكن **إضافة** تعارض جديد صامت تصبح مستحيلة.
//
// **وهذا هو ما لم يكن محروساً:** الأداة كانت موجودة وسليمة وغير موصولة بأي
// شيء، فلم تمنع شيئاً قطّ. فشغّلها قبل الدفع — أداةٌ لا يناديها أحد ليست حماية
// بل وثيقة.
//
// **ولماذا مُحلِّل رموز لا تعبير نمطي:** التعبير النمطي **أسقط ٦١ مُدخلاً**
// في أول نسخة. والسبب أن مُدخلاً واحداً يمتدّ على سطرين:
//
//     'مفتاح': 'الجزء الأول من القيمة '
//         'والجزء الثاني',
//
// فالقارئ بالسطر يقرأ `'الجزء الأول من القيمة '` وحده، فيظنّ القيمة ناقصة
// ويُبلغ عن تعارض كاذب. والأسوأ من ذلك مفاتيح مبنيّة من نصّين متجاورين
// (`french.dart:1912`)، وهي **سليمة تماماً** لأن Dart يدمجها وقت الترجمة.
// ولذلك نُحلّل الرموز: النصّ نصٌّ، والنقطتان والفواصل فواصل، والتعليق يُقطع.
// وبهذا لا يفرّق القارئ بين `'أ' 'ب'` و`'أب'` — وهو الصواب.

import { readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';

const ROOT = process.cwd();
const STRINGS_DIR = join(ROOT, 'lib', 'src', 'core', 'l10n', 'strings');

const PREFIX_TO_LANGUAGE = { english: 'en', french: 'fr', spanish: 'es' };
const DECLARATION = /^const (\w+) = \{/;
const ARABIC = /[\u0600-\u06FF]/;

/// رموز السطر: نصوص، ونقطتان، وفاصلة، وقوس إغلاق. والتعليق يُقطع.
function* tokens(line) {
  let index = 0;
  while (index < line.length) {
    const char = line[index];
    if (char === "'") {
      let cursor = index + 1;
      let literal = '';
      while (cursor < line.length) {
        if (line[cursor] === '\\') {
          literal += line[cursor] + (line[cursor + 1] ?? '');
          cursor += 2;
          continue;
        }
        if (line[cursor] === "'") break;
        literal += line[cursor];
        cursor += 1;
      }
      yield { type: 'string', value: literal };
      index = cursor + 1;
      continue;
    }
    // تعليق: يُقطع ما بعده. والنصوص استُهلكت أعلاه فلا يُقطع `//` داخل نصّ.
    if (char === '/' && line[index + 1] === '/') return;
    if (char === ':' || char === ',' || char === '}') yield { type: char };
    index += 1;
  }
}

/// يستخرج من كل ملف خرائط اللغة: الاسم ⇒ (المفتاح ⇒ القيمة).
function readDictionaries() {
  const dictionaries = new Map();
  for (const name of readdirSync(STRINGS_DIR)) {
    if (!name.endsWith('.dart')) continue;
    const lines = readFileSync(join(STRINGS_DIR, name), 'utf8').split(/\r?\n/);
    let current = null;
    let entries = null;
    let key = null;
    let keyParts = [];
    let valueParts = [];

    const flush = () => {
      if (key !== null && ARABIC.test(key)) entries.set(key, valueParts.join(''));
      key = null;
      keyParts = [];
      valueParts = [];
    };

    for (const line of lines) {
      const declaration = DECLARATION.exec(line);
      if (declaration !== null) {
        flush();
        const mapName = declaration[1];
        const prefix = Object.keys(PREFIX_TO_LANGUAGE).find((candidate) =>
          mapName.startsWith(candidate),
        );
        // خرائط اللغات وحدها؛ وقوائم مفاتيح المصدر (`…ArKeys`) ليست قواميس.
        current = prefix === undefined ? null : mapName;
        if (current !== null) {
          entries = new Map();
          dictionaries.set(current, { file: name, entries });
        }
        continue;
      }
      if (current === null) continue;

      for (const token of tokens(line)) {
        if (token.type === 'string') {
          if (key === null) keyParts.push(token.value);
          else valueParts.push(token.value);
          continue;
        }
        if (token.type === ':') {
          // النقطتان تُغلقان المفتاح — والنصوص المتجاورة قبله صارت مفتاحاً
          // واحداً، وهو ما لا يفعله تعبير نمطي.
          if (key === null) {
            key = keyParts.join('');
            keyParts = [];
          }
          continue;
        }
        // فاصلة أو قوس إغلاق: نهاية المُدخل.
        flush();
      }
    }
    flush();
  }
  return dictionaries;
}

const dictionaries = readDictionaries();

if (dictionaries.size === 0) {
  console.error('✘ لم تُقرأ أي خريطة لغة — الفحص لا يفحص شيئاً.');
  process.exit(1);
}

let entriesRead = 0;
let identical = 0;
let differing = 0;
let empty = 0;
const report = [];

for (const [prefix, language] of Object.entries(PREFIX_TO_LANGUAGE)) {
  /// المفتاح ⇒ [{ map, value }] بترتيب القراءة.
  const owners = new Map();
  for (const [mapName, { entries }] of dictionaries) {
    if (!mapName.startsWith(prefix)) continue;
    entriesRead += entries.size;
    for (const [key, value] of entries) {
      if (!owners.has(key)) owners.set(key, []);
      owners.get(key).push({ map: mapName, value });
    }
  }
  for (const [key, list] of owners) {
    if (list.length < 2) continue;
    // قيمة فارغة في اللغة الأجنبية عطل قائم بذاته (سقوط إلى العربية)،
    // ولا يُحسب «تعارضاً» هنا لأن الفحص الآخر يتولّاه.
    if (list.some((owner) => owner.value === '')) {
      empty += 1;
      continue;
    }
    const values = new Set(list.map((owner) => owner.value));
    if (values.size === 1) {
      identical += 1;
      continue;
    }
    differing += 1;
    report.push({ language, key, list });
  }
}

console.log(`قواميس مقروءة: ${dictionaries.size} · مُدخلات مقروءة: ${entriesRead}`);
console.log(`تكرار بقيمة متطابقة (تجميلي): ${identical}`);
console.log(`تكرار بقيمة مختلفة (عطل):     ${differing}`);
console.log(`قيمة فارغة في لغة أجنبية:     ${empty}`);

const byLanguage = {};
for (const entry of report) {
  byLanguage[entry.language] = (byLanguage[entry.language] ?? 0) + 1;
}
console.log(`التوزيع: ${JSON.stringify(byLanguage)}`);

if (report.length > 0) {
  console.log('\nالمفاتيح المتعارضة — النصّ الذي كُتب ولم يُقرأ قطّ:');
  for (const { language, key, list } of report) {
    console.log(`\n  [${language}] «${key}»`);
    for (const owner of list) {
      console.log(`      ${owner.map.padEnd(30)} ${owner.value}`);
    }
    console.log(`      ⇒ يفوز: ${list[list.length - 1].map} (آخر انتشار)`);
  }
}

/// بصمة التعارض: اللغة + المفتاح، **بلا القيمة**. تغيير صياغة ترجمة متعارضة
/// قائمة قرار مفردات لا يستحقّ إيقاف البناء، أما **ظهور مفتاح متعارض جديد**
/// فعطل: نصّ جديد سيُكتب ثم لا يُقرأ. وهذا هو ما يحرسه خط الأساس.
const fingerprint = ({ language, key }) => `${language}::${key}`;
const currentConflicts = new Set(report.map(fingerprint));

const argument = (name) => {
  const found = process.argv.find((value) => value.startsWith(`${name}=`));
  return found === undefined ? null : found.slice(name.length + 1);
};

const writeBaselinePath = argument('--write-baseline');
if (writeBaselinePath !== null) {
  const payload = {
    note:
      'خط أساس تعارضات مفاتيح الترجمة. كل مُدخل هنا تعارض قائم بين قاموسين ' +
      'بنفس اللغة بقيمتين مختلفتين — أي نصّ كُتب ثم لم يُقرأ قطّ. هذه قرارات ' +
      'مفردات مفتوحة، لا أخطاء بناء. الفحص يفشل عند **تعارض جديد** وحده. ' +
      'لحسم تعارض: احذف تعريفه من القاموس الأقدم في ترتيب `app_strings.dart`، ' +
      'ثم أعد توليد هذا الملف بـ`--write-baseline`.',
    generatedBy: 'node tool/check_l10n_key_collisions.mjs --write-baseline=<هذا الملف>',
    conflicts: [...currentConflicts].sort(),
  };
  writeFileSync(writeBaselinePath, `${JSON.stringify(payload, null, 2)}\n`, 'utf8');
  console.log(`\n✔ كُتب خط الأساس: ${writeBaselinePath} (${currentConflicts.size} تعارضاً)`);
  process.exit(0);
}

const baselinePath = argument('--baseline');
if (baselinePath !== null) {
  let recorded;
  try {
    const parsed = JSON.parse(readFileSync(baselinePath, 'utf8'));
    if (!Array.isArray(parsed.conflicts)) throw new Error('لا حقل `conflicts` مصفوفةً');
    recorded = new Set(parsed.conflicts);
  } catch (error) {
    // **لا سقوط إلى «لا تعارض» عند فشل القراءة:** فحص بلا مرجع يخضرّ كذباً،
    // وهو أسوأ من فحص غائب لأنه يُطمئن.
    console.error(`✘ تعذّر قراءة خط الأساس «${baselinePath}»: ${error.message}`);
    console.error('  أعد توليده بـ`--write-baseline` — لا تُتابع بمرجع مفقود.');
    process.exit(1);
  }

  const added = [...currentConflicts].filter((item) => !recorded.has(item)).sort();
  const resolved = [...recorded].filter((item) => !currentConflicts.has(item)).sort();

  if (resolved.length > 0) {
    console.log(
      `\n✔ حُسم ${resolved.length} تعارضاً منذ خط الأساس — قلّصه بإعادة توليده:`,
    );
    for (const item of resolved) console.log(`    ${item}`);
  }

  if (added.length > 0) {
    console.error(`\n✘ ${added.length} تعارضاً جديداً لم يكن في خط الأساس:`);
    for (const item of added) console.error(`    ${item}`);
    console.error('');
    console.error('  المفتاح المكرَّر يفوز فيه آخر قاموس في ترتيب `app_strings.dart`');
    console.error('  صامتاً — فلا البناء ولا `flutter analyze` يرى شيئاً.');
    console.error('  احسم المفردة (احذف التعريف الأقدم)، أو — إن كان التكرار مقصوداً —');
    console.error('  حدّث خط الأساس عمداً بـ`--write-baseline`.');
    process.exit(1);
  }

  console.log(
    `\n✔ لا تعارض جديد (خط الأساس: ${recorded.size} · الحالي: ${currentConflicts.size}).`,
  );
  process.exit(0);
}

const strict = process.argv.includes('--strict');
if (strict && differing > 0) {
  console.error(`\n✘ ${differing} مفتاحاً متعارضاً.`);
}
process.exitCode = strict && differing > 0 ? 1 : 0;
