#!/usr/bin/env node
/**
 * إزالة لعبة مستوردة إزالةً **مُستهدَفة** — بلا لمس أي لعبة أخرى.
 *
 * الاستعمال:
 *   node tool/uninstall_game_package.mjs --id <id>              # معاينة (لا تكتب)
 *   node tool/uninstall_game_package.mjs --id <id> --apply      # التنفيذ
 *
 * والافتراض **معاينة** لا تنفيذ، على قاعدة المشروع نفسها: لا كتابة بلا طلب
 * صريح. والمعاينة تطبع كل ملف سيُعدَّل وكل مجلد سيُحذف.
 */
import { readFile, readdir, rm, writeFile } from 'node:fs/promises';
import path from 'node:path';
import process from 'node:process';
import { fileURLToPath } from 'node:url';

import { dictionaryPathFor, targetLanguages } from './game_import/strings_contract.mjs';
import { ownedDirectories, uninstallPlan } from './game_import/uninstall_game.mjs';

const toolDirectory = path.dirname(fileURLToPath(import.meta.url));
const projectRoot = path.resolve(toolDirectory, '..');

/** الملفات المشتركة التي قد تحمل أثر اللعبة. */
const SHARED_FILES = {
  flutterRegistry: 'lib/src/features/games/imported/imported_games_registry.dart',
  roomModel: 'lib/src/shared/models/room.dart',
  gameDefinition: 'lib/src/shared/models/game_definition.dart',
  workerRegistry: 'agora_token_worker/src/imported_games/imported_games_registry.js',
  wrangler: 'agora_token_worker/wrangler.toml',
  pubspec: 'pubspec.yaml',
};

function parse(argv) {
  const values = { id: null, apply: false };
  for (let index = 0; index < argv.length; index += 1) {
    const argument = argv[index];
    if (argument === '--id') values.id = argv[++index] ?? null;
    else if (argument === '--apply') values.apply = true;
    else if (argument === '--help' || argument === '-h') {
      console.log(`
إزالة لعبة مستوردة من GamePlanet

  node tool/uninstall_game_package.mjs --id <id>            معاينة فقط (لا تكتب)
  node tool/uninstall_game_package.mjs --id <id> --apply    تنفيذ الإزالة

الإزالة تستهدف لعبة واحدة بالمعرّف، ولا تلمس أي لعبة أخرى.
`);
      process.exit(0);
    } else throw new Error(`خيار غير معروف: ${argument}`);
  }
  if (!values.id) throw new Error('الإزالة تحتاج --id <معرّف اللعبة>.');
  return values;
}

async function readIfPresent(relative) {
  try {
    return await readFile(path.join(projectRoot, relative), 'utf8');
  } catch {
    return undefined;
  }
}

async function main() {
  const { id, apply } = parse(process.argv.slice(2));

  // ── ١ · جمع النصوص ────────────────────────────────────────────────────
  const sources = {};
  for (const [key, relative] of Object.entries(SHARED_FILES)) {
    const text = await readIfPresent(relative);
    if (text !== undefined) sources[key] = text;
  }
  for (const language of targetLanguages) {
    const relative = dictionaryPathFor(language);
    if (relative === null) continue;
    const text = await readIfPresent(relative);
    if (text !== undefined) sources[relative] = text;
  }

  // ── ٢ · الخطة (بلا لمس القرص) ─────────────────────────────────────────
  const plan = uninstallPlan({ id, sources });

  console.log(`\n══ إزالة اللعبة \`${id}\` ══`);
  console.log(apply ? 'الوضع: تنفيذ' : 'الوضع: معاينة (لا يُكتب شيء — أضف --apply للتنفيذ)');

  if (plan.problems.length > 0) {
    console.log('\n✘ موانع:');
    for (const problem of plan.problems) console.log(`   • ${problem}`);
    console.log('\nلم يُكتب شيء. أصلح المعرّف أو تأكّد أن اللعبة مستوردة فعلاً.');
    process.exitCode = 1;
    return;
  }

  console.log('\n── ملفات مشتركة ستُعدَّل ──');
  if (plan.files.length === 0) console.log('   (لا شيء)');
  for (const file of plan.files) console.log(`   ${file.path}`);

  console.log('\n── مجلدات اللعبة وحدها ستُحذف ──');
  const directories = ownedDirectories(id);
  for (const directory of directories) console.log(`   ${directory}/`);

  console.log(`\nالخلاصة: ${plan.files.length} ملفاً مشتركاً · ${directories.length} مجلداً · نوع الغرفة \`${plan.roomType ?? '؟'}\``);
  console.log('ولا تُلمس أي لعبة أخرى: الحذف بالمُعرّف لا بالنسخة الاحتياطية.');

  if (!apply) {
    console.log('\n(معاينة فقط — لم يُكتب شيء.)');
    return;
  }

  // ── ٣ · الكتابة ───────────────────────────────────────────────────────
  for (const file of plan.files) {
    await writeFile(path.join(projectRoot, file.path), file.next, 'utf8');
  }
  for (const directory of directories) {
    await rm(path.join(projectRoot, directory), { recursive: true, force: true });
  }

  // ── تنظيف الآباء الفارغة ──────────────────────────────────────────────
  //
  // المجلدات المملوكة للعبة أبناء (`test/imported_games/<id>`)، وحذف الابن
  // يترك الأب فارغاً في المشروع إلى الأبد. ومجلد فارغ لا يضرّ البناء لكنه
  // **أثر استيراد لا يُنظَّف** — ومن ينظر إلى الشجرة يظنّ أن لعبة ما زالت هنا.
  // ولا يُحذف الأب إن كان يحمل شيئاً (لعبة أخرى استُوردت بعده).
  const parents = new Set(
    directories.map((directory) => path.posix.dirname(directory)),
  );
  const removedParents = [];
  for (const parent of parents) {
    const absolute = path.join(projectRoot, parent);
    try {
      const remaining = await readdir(absolute);
      if (remaining.length === 0) {
        await rm(absolute, { recursive: true, force: true });
        removedParents.push(parent);
      }
    } catch {
      // الأب غير موجود أصلاً — لا شيء يُنظَّف.
    }
  }

  console.log('\n✔ اكتملت الإزالة:');
  for (const label of plan.changed) console.log(`   • ${label}`);
  console.log('\nالخطوة التالية: شغّل `flutter analyze` للتأكّد، ثم ابنِ نسخة جديدة.');
}

main().catch((error) => {
  console.error(`\nأوقفت الإزالة: ${error.message}`);
  process.exitCode = 1;
});
