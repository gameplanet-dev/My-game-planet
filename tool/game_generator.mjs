#!/usr/bin/env node
/**
 * Unified GamePlanet game-package workflow.
 * This wrapper never deploys Worker/Firebase/Play by itself.
 */
import { spawn } from 'node:child_process';
import path from 'node:path';
import process from 'node:process';
import { fileURLToPath } from 'node:url';

const toolDirectory = path.dirname(fileURLToPath(import.meta.url));
const projectRoot = path.resolve(toolDirectory, '..');

function usage(exitCode = 0) {
  console.log(`
مولد ألعاب GamePlanet الموحد

الأوامر:
  node tool/game_generator.mjs new --id <id> --room-type <roomType> --directory <مجلد_الحزم> [--bots | --no-bots] [--spectators] [--teams] [--min-players <n>] [--max-players <n>]
  node tool/game_generator.mjs validate --package <مجلد_الحزمة> [--bots | --no-bots]
  node tool/game_generator.mjs preview --package <مجلد_الحزمة> [--bots | --no-bots]
  node tool/game_generator.mjs import --package <مجلد_الحزمة> [--bots | --no-bots]
  node tool/game_generator.mjs update --package <مجلد_الحزمة> [--bots | --no-bots]
  node tool/game_generator.mjs remove --id <id>            معاينة الإزالة (لا تكتب)
  node tool/game_generator.mjs remove --id <id> --apply    إزالة اللعبة فعلاً
  node tool/game_generator.mjs doctor --id <id>

الخياران --bots و --no-bots يحددان هل تُفعَّل وتُضاف البوتات الـ ٨٠ الموحّدة
(١٠ عادي + ١٠ صعب لكل لغة) مع واجهة الغرفة المشتركة أم لا.
عند التشغيل التفاعلي بدون تحديدهما يسألك المولد مباشرة هل اللعبة بها بوتات أم لا.
validate وpreview معاينة آمنة ولا يكتبان إلى مصدر GamePlanet.
import وupdate ينسخان بعد فحوص البوابة وينشئان نسخة احتياطية محلية.
remove (واسمها البديل rollback) تحذف لعبة واحدة **بالمعرّف** ولا تلمس أي لعبة أخرى،
وتستعيد كل ملف مشترك إلى ما كان عليه قبل استيرادها — والمجلدات التي تملكها وحدها.
doctor يشغل فحوص اللعبة المستوردة فقط، ولا ينشر Worker أو Firebase أو Play.
`);
  process.exit(exitCode);
}

function parse(argv) {
  const command = argv[0];
  if (!command || command === '--help' || command === '-h') usage();
  const values = {
    command,
    id: null,
    roomType: null,
    directory: null,
    packageDirectory: null,
    apply: false,
    botsFlag: null,
    spectatorsFlag: null,
    teams: false,
    minPlayers: null,
    maxPlayers: null,
  };
  for (let index = 1; index < argv.length; index += 1) {
    const argument = argv[index];
    if (argument === '--id') values.id = argv[++index] ?? null;
    else if (argument === '--room-type') values.roomType = argv[++index] ?? null;
    else if (argument === '--directory') values.directory = argv[++index] ?? null;
    else if (argument === '--package') values.packageDirectory = argv[++index] ?? null;
    else if (argument === '--apply') values.apply = true;
    else if (argument === '--bots') values.botsFlag = '--bots';
    else if (argument === '--no-bots') values.botsFlag = '--no-bots';
    else if (argument === '--spectators') values.spectatorsFlag = '--spectators';
    else if (argument === '--no-spectators') values.spectatorsFlag = '--no-spectators';
    else if (argument === '--teams') values.teams = true;
    else if (argument === '--min-players') values.minPlayers = argv[++index] ?? null;
    else if (argument === '--max-players') values.maxPlayers = argv[++index] ?? null;
    else if (argument === '--help' || argument === '-h') usage();
    else throw new Error(`خيار غير معروف: ${argument}`);
  }
  return values;
}

function quoteArg(arg) {
  if (arg.includes(' ') || arg.includes('\t') || arg.includes('"')) {
    return `"${arg.replace(/"/g, '\\"')}"`;
  }
  return arg;
}

function run(script, args) {
  return new Promise((resolve, reject) => {
    const scriptPath = path.join(toolDirectory, script);
    // استخدم مساراً محاطاً بعلامات اقتباس على Windows إذا احتوى على مسافات
    const child = spawn(process.execPath, [scriptPath, ...args], {
      cwd: projectRoot,
      stdio: 'inherit',
      shell: false,
      windowsVerbatimArguments: false,
    });
    child.on('error', reject);
    child.on('close', (code) => resolve(code ?? 1));
  });
}

async function main() {
  const values = parse(process.argv.slice(2));
  let script;
  let args;
  switch (values.command) {
    case 'new':
      if (!values.id || !values.roomType || !values.directory) {
        throw new Error('new يحتاج --id و--room-type و--directory.');
      }
      script = 'create_game_package_template.mjs';
      args = ['--id', values.id, '--room-type', values.roomType, '--directory', values.directory];
      if (values.botsFlag) args.push(values.botsFlag);
      if (values.spectatorsFlag) args.push(values.spectatorsFlag);
      if (values.teams) args.push('--teams');
      if (values.minPlayers) args.push('--min-players', values.minPlayers);
      if (values.maxPlayers) args.push('--max-players', values.maxPlayers);
      break;
    case 'validate':
    case 'preview':
      if (!values.packageDirectory) throw new Error(`${values.command} يحتاج --package.`);
      script = 'import_game_package.mjs';
      args = ['--package', values.packageDirectory, '--dry-run'];
      if (values.botsFlag) args.push(values.botsFlag);
      break;
    case 'import':
      if (!values.packageDirectory) throw new Error('import يحتاج --package.');
      script = 'import_game_package.mjs';
      args = ['--package', values.packageDirectory];
      if (values.botsFlag) args.push(values.botsFlag);
      break;
    case 'update':
      if (!values.packageDirectory) throw new Error('update يحتاج --package.');
      script = 'import_game_package.mjs';
      args = ['--package', values.packageDirectory, '--update'];
      if (values.botsFlag) args.push(values.botsFlag);
      break;
    case 'remove':
    case 'rollback':
      if (!values.id) throw new Error(`${values.command} يحتاج --id.`);
      script = 'uninstall_game_package.mjs';
      args = ['--id', values.id];
      if (values.apply) args.push('--apply');
      break;
    case 'doctor':
      if (!values.id) throw new Error('doctor يحتاج --id.');
      script = 'check_game_import_readiness.mjs';
      args = ['--id', values.id, '--run'];
      break;
    default:
      throw new Error(`أمر غير معروف: ${values.command}`);
  }
  const code = await run(script, args);
  process.exitCode = code;
}

main().catch((error) => {
  console.error(`\nأوقف المولد الموحد العملية: ${error.message}`);
  process.exitCode = 1;
});
