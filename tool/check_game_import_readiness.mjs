/**
 * Local pre-deploy readiness checker for an already imported GamePlanet game.
 * It never calls wrangler deploy and never reads secrets.
 *
 * ثلاثة أوضاع:
 *   --id <game-id> [--run]     بعد الاستيراد: تقرير جاهزية النشر.
 *   --package <directory>      **قبل الاستيراد**: يفحص الحزمة نفسها.
 *   --audit-shared-room        أن الغرفة المشتركة لا تعرف اسم لعبة مستوردة.
 *
 * **ولماذا وضع «قبل الاستيراد»؟** لأن المستورد يكتب في ملفات مشتركة. فلو كان
 * الفحص بعده وحده، لكان أول اكتشاف لنقصٍ في اللعبة **بعد** أن يكون البناء قد
 * انكسر في ملف يخصّ كل الألعاب. وهذا الوضع يفحص الحزمة على القرص بلا كتابة.
 */
import { access, mkdir, readFile, readdir, writeFile } from 'node:fs/promises';
import { constants as fsConstants, mkdtempSync, rmSync } from 'node:fs';
import { spawn, spawnSync } from 'node:child_process';
import os from 'node:os';
import path from 'node:path';
import process from 'node:process';
import { fileURLToPath } from 'node:url';
import { hasImportedGameAudioAssetDirectory } from './game_import/pubspec_assets.mjs';
import { audioWeightProblems } from './game_import/audio_weight.mjs';
import { projectMissingAudioReferences } from './check_audio_references.mjs';
import { isHostFile } from './game_import/host_surface.mjs';
import {
  announcementCoverageProblems,
  auditContractWiring,
  auditHookTypeWiring,
  auditPromptContract,
  auditSharedRoom,
  clientShapeProblems,
  currentUserIdentityProblems,
  importedGameIdentifiers,
  importedRoomTypes,
  inertCommandHookProblems,
  inheritedRoomCapabilities,
  missingGameHooks,
} from './game_import/room_integration.mjs';
import {
  correctDeployCommand,
  workerDeployProblems,
  workerDirectoryName,
} from './game_import/worker_deploy.mjs';
import { auditPackageStrings } from './game_import/strings_contract.mjs';
import { botsImplementationProblems } from './game_import/quality_gate.mjs';

const thisDirectory = path.dirname(fileURLToPath(import.meta.url));
const projectRoot = path.resolve(thisDirectory, '..');

/** كل الخطّافات التي قد تصدّرها `room_actions.dart` — يُبلَّغ عن الموجود منها. */
const candidateIntegrationHooks = [
  'ensureConnection',
  'events',
  'announcementFor',
  'liveStatus',
  'isPlayingMatch',
  'disposeForRoom',
  'showGameHowToPlay',
  'showGameStartGame',
  'showGameAddBot',
  'botParticipants',
  'bannedBots',
  'banBot',
  'unbanBot',
  'kickBot',
  'handleMemberRemoved',
  'handleVoluntaryLeave',
  'setMemberSpectator',
  'transferOwnership',
  'stopGame',
  'pauseGame',
  'resumeGame',
  'roomIcon',
  'wrapControls',
  'roundInfoEntry',
];

/**
 * نصّ Dart بلا تعليقات.
 *
 * الفحص الذي يقرأ التعليقات يُثبت ما ليس موجوداً: شرحٌ يذكر `pauseGame()`
 * المحذوفة يجعلها تبدو مصدَّرة. وهذا الفخّ نفسه موثّق في مولّد الاستيراد
 * («فحص التضارب يقرأ نصّ الملف كلّه بما فيه التعليقات»)، فلا يُكرَّر هنا.
 */
function stripDartComments(source) {
  return source
    .replace(/\/\*[\s\S]*?\*\//g, '')
    .replace(/\/\/[^\n]*/g, '');
}

const registryPath = path.join(
  projectRoot,
  'lib',
  'src',
  'features',
  'games',
  'imported',
  'imported_games_registry.dart',
);
const libRoot = path.join(projectRoot, 'lib');

function usage(exitCode = 0) {
  console.log(`
فحص جاهزية لعبة مستوردة في GamePlanet

الاستخدام:
  node tool/check_game_import_readiness.mjs --package <directory>
  node tool/check_game_import_readiness.mjs --audit-shared-room
  node tool/check_game_import_readiness.mjs --id <game-id>
  node tool/check_game_import_readiness.mjs --id <game-id> --run

  --package            يفحص حزمة **قبل** استيرادها: الخطّافات الناقصة بالاسم،
                       وملفات الواجهة، وعقد العميل. لا يكتب شيئاً.
  --audit-shared-room  يتحقق أن الغرفة المشتركة لا تذكر نوع أي لعبة مستوردة
                       ولا تستورد وحدتها مباشرةً.
  --id                 بعد الاستيراد: تقرير جاهزية النشر.
  --run                مع --id: ينفّذ تحليل Flutter واختباراته وفحص JS.
                       لا ينشر Worker أو Firebase أو Play في أي وضع.
`);
  process.exit(exitCode);
}

function parseArguments(argv) {
  const result = {
    id: null,
    packageDirectory: null,
    auditSharedRoom: false,
    run: false,
  };
  for (let index = 0; index < argv.length; index += 1) {
    const argument = argv[index];
    if (argument === '--help' || argument === '-h') usage();
    if (argument === '--id') result.id = argv[++index] ?? null;
    else if (argument === '--package') {
      result.packageDirectory = argv[++index] ?? null;
    } else if (argument === '--audit-shared-room') result.auditSharedRoom = true;
    else if (argument === '--run') result.run = true;
    else throw new Error(`خيار غير معروف: ${argument}`);
  }
  const modes = [
    result.id !== null,
    result.packageDirectory !== null,
    result.auditSharedRoom,
  ].filter(Boolean).length;
  if (modes === 0) {
    throw new Error('اختر وضعاً: --package <directory> أو --audit-shared-room أو --id <game-id>.');
  }
  if (modes > 1) {
    throw new Error('وضع واحد في المرة: --package و--audit-shared-room و--id لا تُجمع.');
  }
  if (result.id !== null && !/^[a-z][a-z0-9-]{1,30}$/.test(result.id)) {
    throw new Error('اكتب --id بمعرف لعبة صالح مثل domino أو ludo-audio.');
  }
  return result;
}

async function assertReadable(filePath, label) {
  try {
    await access(filePath, fsConstants.R_OK);
  } catch (_) {
    throw new Error(`${label} غير موجود. استورد اللعبة بنجاح أولاً: ${filePath}`);
  }
}

/** يقرأ ملفاً نصّياً، ويعيد `null` إن كان غائباً بدل أن يرمي. */
async function readIfPresent(filePath) {
  try {
    return await readFile(filePath, 'utf8');
  } catch (_) {
    return null;
  }
}

/** كل ملفات `.dart` تحت مجلد، بمسار نسبي وبنصّها. */
async function readDartTree(directory) {
  const files = [];
  async function walk(current) {
    let entries;
    try {
      entries = await readdir(current, { withFileTypes: true });
    } catch (_) {
      return;
    }
    for (const entry of entries) {
      const full = path.join(current, entry.name);
      if (entry.isDirectory()) {
        await walk(full);
      } else if (entry.name.endsWith('.dart')) {
        files.push({
          path: path.relative(projectRoot, full).replaceAll('\\', '/'),
          text: await readFile(full, 'utf8'),
        });
      }
    }
  }
  await walk(directory);
  return files;
}

function executable(command) {
  if (process.platform !== 'win32') return command;
  if (command === 'flutter') return 'flutter.bat';
  if (command === 'npm') return 'npm.cmd';
  return command;
}

function quoteForCmd(arg) {
  if (/[ \t"]/.test(arg)) {
    return `"${arg.replace(/"/g, '""')}"`;
  }
  return arg;
}

/**
 * بيئة تشغيل الأوامر — **ومعها إصلاحان لا تحسينان.**
 *
 * ### ١ · `PROGRAMFILES(X86)` الغائب
 *
 * `flutter test` على Windows يفشل إن غاب المتغيّر ويطبع سطراً لا يشبه الخطأ:
 *
 *     %PROGRAMFILES(X86)% environment variable not found.
 *
 * و`cmd.exe` يُوسّع `%PROGRAMFILES(X86)%` من بيئة العملية، وNode لا تنسخه من
 * بيئة Windows. فيُبنى صراحةً.
 *
 * ### ٢ · بروكسي الوسيط الذي يعترض `127.0.0.1` — **وهو الأخطر**
 *
 * `flutter test` يشغّل `flutter_tester` كمُضيف محلي، ويتصل به عبر WebSocket
 * على `127.0.0.1`. فإن وُجد `HTTP_PROXY` في البيئة مرّ الطلب المحلي عبر
 * بروكسي الوسيط، فيصل مشوَّهاً:
 *
 *     WebSocketException: Invalid WebSocket upgrade request
 *
 * **وهذا عطل صامت بالمعنى الدقيق:** الرسالة تُشير إلى WebSocket والتوافق،
 * فيبحث المطوّر في كود الاختبار وفي إعدادات Flutter — والعطل في متغيّرات
 * بيئة جلستِه، وكودُه سليم تماماً. والبروكسي هنا يخصّ الجلسة الآلية ولا شأن
 * له بالمشروع، فلا يجوز أن يُفسد حكمه على الكود.
 *
 * **ولا يُلمس أي متغيّر آخر:** لا `--no-pub` ولا تجاوز تحذيرات، فالهدف أن
 * يشغّل الفحصُ الأمرَ الذي سيشغّله المطوّر. وما يُزال هو ما يخصّ الوسيط لا
 * المشروع — ولو أُبقي، لكان الفحص يقيس بيئة الجلسة لا سلامة اللعبة.
 */
function commandEnvironment() {
  const environment = { ...process.env };
  for (const name of [
    'HTTP_PROXY',
    'HTTPS_PROXY',
    'http_proxy',
    'https_proxy',
    'ALL_PROXY',
    'all_proxy',
  ]) {
    // تُستثنى `NO_PROXY` عن قصد: لا تُلمس، ووجودها لا يضرّ.
    delete environment[name];
  }
  if (process.platform !== 'win32') return environment;
  const root = environment.SystemRoot ?? environment.SYSTEMROOT ?? 'C:\\Windows';
  environment.SystemRoot = root;
  environment.SYSTEMROOT = root;
  environment.windir = environment.windir ?? root;
  environment.PROGRAMFILES =
    environment.PROGRAMFILES ?? 'C:\\Program Files';
  environment['PROGRAMFILES(X86)'] =
    environment['PROGRAMFILES(X86)'] ?? 'C:\\Program Files (x86)';
  environment['CommonProgramFiles'] =
    environment['CommonProgramFiles'] ??
    `${environment.PROGRAMFILES}\\Common Files`;
  return environment;
}

/**
 * يحوّل رمز الخروج إلى حكم — مع استثناء واحد **مقصود**: `flutter analyze`.
 *
 * `flutter analyze` يُرجع 1 إذا وجد **أي** ملاحظة، ولو كانت `info` أسلوبية في
 * سكربتات `tool/` (169 ملاحظة قائمة الآن، بلا خطأ ولا تحذير). فكان هذا الفحص
 * أحمر دائماً، ومن اعتاد الأحمر الدائم لم يقرأه — فيمرّ الخطأ الحقيقي معه.
 *
 * فالحكم هنا على **الشدّة** لا على الرمز: خطأ أو تحذير يُسقط، و`info` وحده
 * يُمرّر ويُذكر عدده. ولا يُخفى شيء: النصّ الكامل يبقى في التقرير.
 */
function verdictFor(command, args, code, output) {
  const ok = code === 0;
  if (ok || command !== 'flutter' || args[0] !== 'analyze') {
    return { ok, note: '' };
  }
  const lines = output.split('\n');
  const errors = lines.filter((line) => /^\s*error -/.test(line));
  const warnings = lines.filter((line) => /^\s*warning -/.test(line));
  if (errors.length || warnings.length) {
    return {
      ok: false,
      note: `${errors.length} خطأ · ${warnings.length} تحذير`,
    };
  }
  const infos = lines.filter((line) => /^\s*info -/.test(line)).length;
  return {
    ok: true,
    note: `لا خطأ ولا تحذير — ${infos} ملاحظة أسلوبية (info) لا تُسقط الفحص`,
  };
}

function execute(command, args, cwd) {
  return new Promise((resolve) => {
    const actualCommand = executable(command);
    const spawnCommand = process.platform === 'win32' &&
      (actualCommand.endsWith('.bat') || actualCommand.endsWith('.cmd'))
      ? 'cmd.exe'
      : actualCommand;
    const spawnArgs = spawnCommand === 'cmd.exe'
      ? ['/d', '/s', '/c', [actualCommand, ...args].map(quoteForCmd).join(' ')]
      : args;
    const child = spawn(spawnCommand, spawnArgs, {
      cwd,
      stdio: 'pipe',
      shell: false,
      env: commandEnvironment(),
    });
    let output = '';
    child.stdout.on('data', (chunk) => { output += chunk.toString('utf8'); });
    child.stderr.on('data', (chunk) => { output += chunk.toString('utf8'); });
    child.on('error', (error) => resolve({ command: [command, ...args].map(quoteForCmd).join(' '), ok: false, output: error.message }));
    child.on('close', (code) => {
      const verdict = verdictFor(command, args, code, output);
      resolve({
        command: [command, ...args].map(quoteForCmd).join(' '),
        ok: verdict.ok,
        output,
        note: verdict.note,
      });
    });
  });
}

/**
 * فحوص حزمة **قبل** الاستيراد.
 *
 * كل فحص هنا يقابل عطلاً صامتاً رآه المشروع فعلاً:
 *  - خطّاف ناقص ⇒ غرفة تُبنى وتبدو كاملة ثم لا تعمل.
 *  - `UnimplementedError` باقٍ في القالب ⇒ يمرّ التحليل ويُستورد قالب فارغ.
 *  - `StreamSubscription`/`unawaited` بلا `import 'dart:async'` ⇒ لا يُبنى.
 *  - لوحة تُنشئ `GameLiveClient` بنفسها أو تُغلقه ⇒ اتصالان أو اتصال مقطوع.
 */
async function checkPackage(packageDirectory) {
  const problems = [];
  const notes = [];

  const manifestPath = path.join(packageDirectory, 'game-package.json');
  const manifestText = await readIfPresent(manifestPath);
  if (manifestText === null) {
    throw new Error(`لا يوجد game-package.json في: ${packageDirectory}`);
  }
  let manifest;
  try {
    manifest = JSON.parse(manifestText);
  } catch (error) {
    throw new Error(`game-package.json ليس JSON صالحاً: ${error.message}`);
  }
  const id = manifest.id ?? path.basename(packageDirectory);
  const botsEnabled = manifest.features?.bots === true;

  const flutterRoot = path.join(packageDirectory, 'flutter');
  const roomActionsText = await readIfPresent(
    path.join(flutterRoot, 'room_actions.dart'),
  );
  const panelText = await readIfPresent(path.join(flutterRoot, 'game_panel.dart'));
  const clientText = await readIfPresent(
    path.join(flutterRoot, 'game_live_client.dart'),
  );

  if (roomActionsText === null) {
    problems.push('لا يوجد flutter/room_actions.dart — وهي الجسر الوحيد بين اللعبة والغرفة.');
  } else {
    problems.push(...missingGameHooks(roomActionsText, { botsEnabled }));
    // الخطّاف الموجود بنوع لا يعرفه المستورد لا يُوصَّل — ولا يفشل شيء.
    problems.push(...auditHookTypeWiring(roomActionsText, { botsEnabled }));
  }

  if (panelText === null) {
    problems.push('لا يوجد flutter/game_panel.dart.');
  } else if (!/class\s+GamePanel\b/.test(panelText)) {
    problems.push('flutter/game_panel.dart لا يصدّر class GamePanel.');
  }

  problems.push(
    ...clientShapeProblems({ panel: panelText, client: clientText }),
  );

  // الهوية: خطّافات الغرفة تُنادى بـ`Room` وحده، فيُغرى الكاتب بأخذ
  // `room.ownerId` هويةً — وهي صحيحة للمالك وحده، وبالمصادفة.
  problems.push(...currentUserIdentityProblems({ roomActions: roomActionsText }));

  // الفشل الصامت: كل خطأ يرسله الخادم على أمر غرفة يجب أن يُترجَم في العميل،
  // وكل مفتاح في العميل يجب أن يُرسله الخادم فعلاً (لا مفاتيح ميتة).
  const workerParts = [];
  for (const workerFile of ['match.js', 'route.js']) {
    const text = await readIfPresent(
      path.join(packageDirectory, 'worker', workerFile),
    );
    if (text !== null) workerParts.push(text);
  }
  problems.push(
    ...announcementCoverageProblems({
      worker: workerParts.join('\n'),
      client: roomActionsText,
      clientSources: [panelText, clientText].filter(
        (text) => typeof text === 'string',
      ),
    }),
  );
  problems.push(...inertCommandHookProblems({ roomActions: roomActionsText }));
  const matchSourceText = await readIfPresent(
    path.join(packageDirectory, 'worker', 'match.js'),
  );
  if (botsEnabled && matchSourceText !== null) {
    problems.push(
      ...botsImplementationProblems({
        botsEnabled: true,
        matchText: matchSourceText,
      }),
    );
  }

  if (manifest.roomType && roomActionsText !== null) {
    const declared = new Set(
      [...roomActionsText.matchAll(/\b([A-Za-z_][A-Za-z0-9_]*)\s*\(/g)].map((m) => m[1]),
    );
    for (const hook of [
      'showGameHowToPlay',
      'showGameStartGame',
      'activePlayerIds',
      'replacePlayer',
      'ensureConnection',
      'events',
      'announcementFor',
      'liveStatus',
      'isPlayingMatch',
      'disposeForRoom',
    ]) {
      if (!declared.has(hook)) notes.push(`غير موجود: ${hook}`);
    }
  }

  console.log(`\n══ فحص حزمة ${id} قبل الاستيراد ══`);
  console.log(`المجلد: ${packageDirectory}`);
  console.log(`البوتات: ${botsEnabled ? 'مفعّلة' : 'معطّلة'} · ` +
    `المتفرجون: ${manifest.features?.spectators === true ? 'مفعّل' : 'معطّل'} · ` +
    `الفرق: ${manifest.features?.teams === true ? 'مفعّلة' : 'معطّلة'}`);
  console.log(`اللاعبون: ${manifest.players?.minimum}–${manifest.players?.maximum}`);

  console.log('\n── خطّافات التكامل ──');
  if (problems.length === 0) {
    console.log('   ✔ كل الخطّافات موجودة ومنفَّذة.');
  } else {
    for (const problem of problems) console.log(`   ✘ ${problem}`);
  }

  console.log('\n── موروث من الغرفة المشتركة (لا تكتبه في اللعبة) ──');
  for (const item of inheritedRoomCapabilities) console.log(`   • ${item}`);

  console.log('');
  if (problems.length) {
    console.log(`النتيجة: ${problems.length} مانعاً للاستيراد.`);
    console.log('المستورد سيرفض هذه الحزمة بنفس الفحوص — أصلحها قبل المحاولة.');
    return false;
  }
  console.log('النتيجة: الحزمة تستوفي عقد التكامل. الاستيراد لن يكسر البناء.');
  return true;
}

/**
 * حراسة الغرفة المشتركة: ألّا تعرف اسم لعبة مستوردة.
 *
 * يُشغَّل بعد إضافة أي لعبة. خرق واحد هنا يعني أن اللعبة الجديدة تعمل بمسار
 * خاص لا يسلكه غيرها — أي أن الإصلاحات المستقبلية ستمرّ بجانبها.
 */
async function auditSharedRoomProject() {
  const registryText = await readIfPresent(registryPath);
  if (registryText === null) {
    throw new Error(`سجلّ الألعاب المستوردة غير موجود: ${registryPath}`);
  }
  const hostFiles = (await readDartTree(libRoot)).filter((file) =>
    isHostFile(file.path),
  );
  const { types: importedTypes, ids: importedIds } =
    importedGameIdentifiers(registryText);

  console.log('\n══ حراسة الواجهة المضيفة ══');
  console.log(`ملفات الواجهة المفحوصة: ${hostFiles.length}`);
  console.log(`أنواع ألعاب مستوردة مسجّلة: ${importedTypes.join(', ') || '(لا شيء)'}`);
  console.log(`معرّفاتها النصّية: ${importedIds.join(', ') || '(لا شيء)'}`);

  const problems = auditSharedRoom({ roomsFiles: hostFiles, importedTypes, importedIds });
  console.log('');
  if (problems.length === 0) {
    console.log('✔ لا ملف واجهة يذكر أي لعبة مستوردة — لا بنوعها ولا باسمها نصًّا.');
    console.log('  ⇒ إضافة لعبة جديدة لا تتطلب تعديل أي ملف خارج features/games.');
  } else {
    for (const problem of problems) console.log(`✘ ${problem}`);
  }

  console.log('\n══ حراسة توصيل العقد ══');
  const importerText = await readIfPresent(
    path.join(projectRoot, 'tool', 'import_game_package.mjs'),
  );
  if (importerText === null) {
    console.log('✘ لم أجد tool/import_game_package.mjs.');
    return false;
  }
  const wiringProblems = auditContractWiring({ importerText, registryText });
  if (wiringProblems.length === 0) {
    console.log('✔ كل مفتاح يكتبه المستورد له معامل في العقد، وكل خطّاف إلزامي موصول.');
  } else {
    for (const problem of wiringProblems) console.log(`✘ ${problem}`);
  }

  console.log('\n══ حراسة المثال المرجعي ══');
  // المثال المرجعي هو ما ينسخه كل كاتب لعبة جديدة. فإن انحرف عن العقد صار
  // مثالاً خاطئاً — وهذا لا يظهر في أي فحص آخر: المستورد يقبل القديم لأنه
  // يفحص ما يكتبه هو، لا ما يقدّمه غيره.
  const fixtureDirectory = path.join(
    projectRoot,
    'tool',
    'game_import',
    'fixtures',
    'quality-fixture',
  );
  let fixtureProblems = 0;
  const fixtureManifest = await readIfPresent(
    path.join(fixtureDirectory, 'game-package.json'),
  );
  if (fixtureManifest === null) {
    console.log('✘ لم أجد المثال المرجعي tool/game_import/fixtures/quality-fixture.');
    fixtureProblems = 1;
  } else {
    const fixtureActions = await readIfPresent(
      path.join(fixtureDirectory, 'flutter', 'room_actions.dart'),
    );
    const fixturePanel = await readIfPresent(
      path.join(fixtureDirectory, 'flutter', 'game_panel.dart'),
    );
    const fixtureClient = await readIfPresent(
      path.join(fixtureDirectory, 'flutter', 'game_live_client.dart'),
    );
    if (fixtureActions === null || fixturePanel === null || fixtureClient === null) {
      console.log('✘ المثال المرجعي ناقص ملفات Flutter.');
      fixtureProblems = 1;
    } else {
      // **وعقد النصوص يُقاس هنا أيضاً — وكان لا يُقاس.**
      // كان التدقيق يشغّل `missingGameHooks` و`clientShapeProblems` فقط، بينما
      // المستورد الحقيقي يشغّل **عقد النصوص** كذلك. فعطلٌ في المثال المرجعي
      // (نصّ عربي معروض بلا ترجمة) **يمرّ التدقيق ويُرفض عند الاستيراد** — وهو
      // بعينه الصنف الذي بُني هذا القسم لملاحقته: **حارس يرى نصف العقد ويشهد
      // بالسلامة.** وقد وقع العطل فعلاً: أُضيف في المثال `_statusKey = 'مبروك
      // الفوز'` بلا غلاف، فقال التدقيق «يستوفي العقد كاملاً» وقال المستورد
      // «ترجمة نصوص اللعبة ناقصة».
      const fixtureStringsProblems = [];
      const fixtureStringsText = await readIfPresent(
        path.join(fixtureDirectory, 'flutter', 'strings.json'),
      );
      if (fixtureStringsText === null) {
        fixtureStringsProblems.push(
          'المثال المرجعي بلا flutter/strings.json — والمستورد يفرض `flutter.strings` وهو واجب لا اختياري.',
        );
      } else {
        let fixturePayload;
        try {
          fixturePayload = JSON.parse(fixtureStringsText);
        } catch (error) {
          fixtureStringsProblems.push(
            `flutter/strings.json في المثال المرجعي ليس JSON صالحاً: ${error.message}`,
          );
        }
        if (fixturePayload !== undefined) {
          fixtureStringsProblems.push(
            ...auditPackageStrings({
              dartFiles: await readDartTree(path.join(fixtureDirectory, 'flutter')),
              payload: fixturePayload,
            }).problems,
          );
        }
      }
      const fixtureIssues = [
        ...missingGameHooks(fixtureActions, { botsEnabled: false }),
        ...auditHookTypeWiring(fixtureActions, { botsEnabled: false }),
        ...clientShapeProblems({ panel: fixturePanel, client: fixtureClient }),
        ...fixtureStringsProblems,
      ];
      fixtureProblems = fixtureIssues.length;
      if (fixtureProblems === 0) {
        console.log('✔ المثال المرجعي يستوفي العقد كاملاً — نسخه لا يُنتج لعبة ناقصة.');
      } else {
        for (const issue of fixtureIssues) console.log(`✘ ${issue}`);
      }
    }
  }

  console.log('\n══ حراسة المطالبة المرجعية ══');
  // `GAME_PACKAGE_PROMPT.md` هي الواجهة بين المشروع وأي وكيل خارجي يكتب لعبة.
  // فإذا تغيّر العقد ولم تتغيّر، أنتج الوكيل حزمةً تُرفض عند الاستيراد — بعيداً
  // عن الكود وعن أعين من عدّل العقد. وهذا الحارس هو ما يمنع ذلك الصمت.
  const promptText = await readIfPresent(
    path.join(projectRoot, 'tool', 'game_import', 'GAME_PACKAGE_PROMPT.md'),
  );
  const promptProblems = auditPromptContract({ promptText: promptText ?? '' });
  if (promptProblems.length === 0) {
    console.log('✔ المطالبة تذكر كل ما يفرضه العقد — الوكيل الخارجي لن يُنتج حزمة مرفوضة.');
  } else {
    for (const problem of promptProblems) console.log(`✘ ${problem}`);
  }

  console.log('\n══ حراسة القالب ══');
  // **والقالب هو الضلع الثالث:** المثال المرجعي (ما ينسخه الكاتب) · المطالبة
  // (واجهة الوكيل الخارجي) · **القالب** (ما يولّده المولّد ابتداءً). ولو نقص في
  // القالب حقلٌ إلزامي لَما استُوردت **أي** حزمة تُنشأ به — **ولا فحص يراه**،
  // لأن كل فحص آخر ينظر إلى حزمة قائمة لا إلى **مُخرَج المولّد**.
  //
  // والمقيس: كان القالب لا يذكر `flutter.strings` إطلاقاً والمستورد يفرضه
  // «واجباً لا اختيارياً»، فكل حزمة مولَّدة تُرفض عند الاستيراد برسالة عن ملف
  // لم يذكره القالب قطّ. **ولا يُختبر هذا بقراءة نصّ القالب** — فالنصّ قد يُعاد
  // صياغته — بل **بتوليد حزمة فعلية وقراءة ما كُتب منها**.
  const templateProblems = [];
  const templateRoot = mkdtempSync(path.join(os.tmpdir(), 'gp-template-audit-'));
  const templateId = 'templateprobe';
  try {
    const generated = spawnSync(
      process.execPath,
      [
        path.join(projectRoot, 'tool', 'create_game_package_template.mjs'),
        '--id', templateId,
        '--room-type', templateId,
        '--directory', templateRoot,
      ],
      { cwd: projectRoot, encoding: 'utf8' },
    );
    if (generated.status !== 0) {
      templateProblems.push(
        `القالب لم يولّد حزمة: ${
          (generated.stderr ?? '').trim() || `رمز الخروج ${generated.status}`
        }`,
      );
    } else {
      const templateDirectory = path.join(templateRoot, templateId);
      const specText = await readIfPresent(path.join(templateDirectory, 'game-package.json'));
      let spec;
      if (specText === null) {
        templateProblems.push('القالب لم يُصدر game-package.json.');
      } else {
        try {
          spec = JSON.parse(specText);
        } catch (error) {
          templateProblems.push(`game-package.json المولَّد ليس JSON صالحاً: ${error.message}`);
        }
      }
      if (spec !== undefined && spec !== null) {
        // **والحقول المفروضة على المستورد لا على القالب:** تُكرَّر هنا عمداً
        // بدل استيرادها من المستورد، لأن الحارس يجب أن يفشل إن غُيّر المستورد
        // وحده ولم يتغيّر القالب — وهو العطل نفسه الذي وقع.
        for (const [label, value] of [
          ['rulesFile', spec.rulesFile],
          ['flutter.panel', spec.flutter?.panel],
          ['flutter.client', spec.flutter?.client],
          ['flutter.roomActions', spec.flutter?.roomActions],
          ['flutter.strings', spec.flutter?.strings],
          ['worker.match', spec.worker?.match],
          ['worker.route', spec.worker?.route],
          ['assets.audioDirectory', spec.assets?.audioDirectory],
        ]) {
          if (typeof value !== 'string' || value.trim() === '') {
            templateProblems.push(
              `القالب المولَّد لا يُصرّح ${label} — والمستورد يفرضه، فالحزمة تُرفض عند الاستيراد.`,
            );
          }
        }
        // **وتصريحٌ بلا ملف ليس إصلاحاً:** ينقل العطل من «حقل ناقص» إلى «ملف
        // مفقود» بلا أن يُحلّ، ويبقى الفحص أخضر.
        for (const relative of [
          spec.rulesFile,
          spec.flutter?.panel,
          spec.flutter?.client,
          spec.flutter?.roomActions,
          spec.flutter?.strings,
          spec.worker?.match,
          spec.worker?.route,
        ]) {
          if (typeof relative !== 'string' || relative.trim() === '') continue;
          if ((await readIfPresent(path.join(templateDirectory, relative))) === null) {
            templateProblems.push(
              `القالب يُصرّح \`${relative}\` ولا يُصدره ⇒ الحزمة المولَّدة ناقصة ملفاً.`,
            );
          }
        }

        // **ونصوص اللوحة المولَّدة تُقاس بعقد النصوص نفسه** لا بمسح يدوي:
        // فالقالب يولّد لوحة، ولو عرضت نصّاً عربياً بلا مدخل في ملف الترجمات
        // لَشُحن عربياً لكل اللغات — عطل صامت لا يشكو منه أحد.
        const panelText = await readIfPresent(
          path.join(templateDirectory, 'flutter', 'game_panel.dart'),
        );
        const stringsText = await readIfPresent(
          path.join(templateDirectory, 'flutter', 'strings.json'),
        );
        if (panelText !== null && stringsText !== null) {
          try {
            templateProblems.push(
              ...auditPackageStrings({
                dartFiles: [{ path: 'flutter/game_panel.dart', text: panelText }],
                payload: JSON.parse(stringsText),
              }).problems,
            );
          } catch (error) {
            templateProblems.push(`تعذّر فحص نصوص اللوحة المولَّدة: ${error.message}`);
          }
        }
      }
    }
  } finally {
    try {
      rmSync(templateRoot, { recursive: true, force: true });
    } catch {
      // حارس الحذف الجماعي في البيئة قد يمنع الحذف — ولا يُسقط الفحص.
    }
  }
  if (templateProblems.length === 0) {
    console.log(
      '✔ القالب يولّد حزمة تستوفي ما يفرضه المستورد — ولا حزمة تُرفض برسالة عن ملف لم يذكره.',
    );
  } else {
    for (const problem of templateProblems) console.log(`✘ ${problem}`);
  }

  const total =
    problems.length +
    wiringProblems.length +
    fixtureProblems +
    promptProblems.length +
    templateProblems.length;
  if (total === 0) return true;
  console.log(`\nالنتيجة: ${total} خرقاً للعقد.`);
  return false;
}

function markdownReport(report) {
  const lines = [
    `# تقرير جاهزية ${report.id} قبل النشر`,
    '',
    `الوضع: ${report.mode === 'run' ? 'اختبارات محلية منفذة' : 'تقرير فقط من دون تنفيذ أوامر'}.`,
    '',
    '## بوابة الجودة',
    '',
    `- رسائل العميل إلى الخادم: ${report.qualityGate.protocol.clientToServer.join(', ')}`,
    `- رسائل الخادم إلى العميل: ${report.qualityGate.protocol.serverToClient.join(', ')}`,
    `- السيناريوهات المطلوبة: ${report.qualityGate.protocol.requiredScenarios.join(', ')}`,
    `- فحص Semantics الثابت: ${report.qualityGate.accessibility.staticSemanticsCheck}`,
    `- فحص التكامل التنفيذي: ${report.qualityGate.implementation?.staticIntegrationCheck ?? 'غير موجود في تقرير الاستيراد القديم'}`,
    `- فحص القوالب الشكلية: ${report.qualityGate.implementation?.placeholderCheck ?? 'غير موجود في تقرير الاستيراد القديم'}`,
    `- تسجيل أصول الصوت في pubspec.yaml: تم التحقق من assets/audio/games/${report.id}/.`,
    `- إجراءات الغرفة: ${report.roomActions?.path ?? 'غير موجودة في تقرير الاستيراد القديم'}، وتتطلب كيفية اللعب وبدء اللعبة.`,
    `- خطّافات التكامل: ${report.roomActions?.integrationHooks?.join(' · ')}`,
    '- صوت بدء اللعبة: يجب أن يصل حدث game_started وتستعمل اللوحة AppSound.gameStarted.',
    '',
    '## حالة الأوامر المحلية',
    '',
  ];
  for (const result of report.commands) {
    lines.push(`- [${result.ok ? 'x' : ' '}] ${result.command}${result.skipped ? ' — لم يُنفذ؛ شغّل --run.' : ''}${result.note ? ` — ${result.note}` : ''}`);
  }
  lines.push('', '## فحوص بشرية لازمة قبل النشر', '');
  for (const item of report.manualChecks) lines.push(`- [ ] ${item}`);
  if (report.deployProblems?.length) {
    lines.push('', '## ⚠️ تحذير النشر', '');
    for (const problem of report.deployProblems) lines.push(`- ${problem}`);
  }
  if (report.audioProblems?.length) {
    lines.push(
      '',
      '## ⚠️ وزن الأصوات',
      '',
      '> هذه ليست مشكلة وظيفية: اللعبة تعمل. لكن هذه الميجابايتات تُشحن في كل',
      '> تنزيل، وحدّ Play لتنزيل الوحدة الأساسية 200 MB — فالعطل يظهر عند الرفع',
      '> لا عند البناء. رمّز الأثقل أولاً mp3/ogg.',
      '',
    );
    for (const problem of report.audioProblems) lines.push(`- ${problem}`);
  }
  if (report.audioReferenceProblems?.length) {
    lines.push(
      '',
      '## ⛔ مراجع صوت بلا ملف',
      '',
      '> **صوت مفقود لا يُظهر أي خطأ.** التشغيل يلتقط فشل التحميل في',
      '> `catch (_) {}`، فيمرّ البناء والتحليل والاختبارات، ولا يُكتشف النقص إلا',
      '> بالسمع. وكل مرجع هنا يخصّ الشيفرة المشتركة، فهو يمسّ كل الألعاب والغرف',
      '> معاً ولا يخصّ اللعبة التي بُني لها هذا التقرير.',
      '',
      '> **تحقّق قبل الإصلاح:** هل الأصل مفقود فعلاً، أم أن المرجع خطأ؟ الفحص',
      '> يجرّب الامتدادين (`mp3` ↔ `wav`) مطابقةً لسلوك التشغيل، فبلاغٌ هنا يعني',
      '> أن الاسم نفسه غير موجود بأي امتداد — لا أن الامتداد تغيّر.',
      '',
    );
    for (const problem of report.audioReferenceProblems) lines.push(`- ${problem}`);
    lines.push(
      '',
      'الفحص المستقل: `node tool/check_audio_references.mjs` (يُرجع رمز خروج 1 عند وجود بلاغ).',
    );
  }
  lines.push(
    '',
    '> لا ينشر هذا الفاحص Worker أو Firebase أو Play. لا تنفّذ النشر إلا بعد نجاح الأوامر والفحوص البشرية أعلاه.',
    '',
    '## أمر النشر الصحيح',
    '',
    '```bash',
    `cd ${workerDirectoryName}`,
    correctDeployCommand,
    '```',
    '',
    report.deployProblems?.length
      ? `> **لا تنفّذ \`npx wrangler deploy\` وحدها الآن.** يوجد إعداد wrangler في مسار ` +
        'أعلى من إعداد العامل، وwrangler يقدّمه عليه، فينشر عاملاً آخر ويقول «نجح». ' +
        'تمرير `--config` صراحةً يزيل الالتباس.'
      : '> لا يوجد إعداد wrangler مُظلِّل في أي مسار أعلى، فـ`npx wrangler deploy` ' +
        'من داخل مجلد العامل تنشر العامل الصحيح. وتمرير `--config` صراحةً يبقى ' +
        'الأفضل لأنه يمنع أي التباس لو أُضيف إعداد آخر مستقبلاً.',
    '',
  );
  return lines.join('\n');
}

async function checkImportedGame(id, { run }) {
  const docsRoot = path.join(projectRoot, 'docs', 'imported_games', id);
  const receiptPath = path.join(docsRoot, 'import_receipt.json');
  const qualityPath = path.join(docsRoot, 'quality_gate_report.json');
  const traceabilityPath = path.join(docsRoot, 'RULES_TRACEABILITY.md');
  const pubspecPath = path.join(projectRoot, 'pubspec.yaml');
  const audioTargetRoot = path.join(projectRoot, 'assets', 'audio', 'games', id);

  const flutterRoot = path.join(projectRoot, 'lib', 'src', 'features', 'games', 'imported', id);
  const flutterTestRoot = path.join(projectRoot, 'test', 'imported_games', id);
  const workerRoot = path.join(projectRoot, 'agora_token_worker', 'src', 'imported_games', id);
  await assertReadable(receiptPath, 'إيصال الاستيراد');
  await assertReadable(qualityPath, 'تقرير بوابة الجودة');
  await assertReadable(traceabilityPath, 'خريطة تتبع القواعد');
  await assertReadable(pubspecPath, 'pubspec.yaml');
  await assertReadable(audioTargetRoot, 'مجلد أصوات اللعبة المستوردة');

  const roomActionsPath = path.join(flutterRoot, 'room_actions.dart');
  await assertReadable(roomActionsPath, 'إجراءات غرفة اللعبة');
  await assertReadable(path.join(flutterTestRoot, 'game_panel_test.dart'), 'اختبار Flutter للعبة');
  await assertReadable(path.join(workerRoot, 'match.js'), 'Worker match للعبة');
  await assertReadable(path.join(workerRoot, 'route.js'), 'Worker route للعبة');
  const [receiptText, qualityText, traceabilityText, pubspecText, roomActionsText] = await Promise.all([
    readFile(receiptPath, 'utf8'),
    readFile(qualityPath, 'utf8'),
    readFile(traceabilityPath, 'utf8'),
    readFile(pubspecPath, 'utf8'),
    readFile(roomActionsPath, 'utf8'),
  ]);

  const receipt = JSON.parse(receiptText);
  const qualityGate = JSON.parse(qualityText);
  if (!traceabilityText.trim()) throw new Error('خريطة تتبع القواعد فارغة.');

  // **نفس فحص المستورد، لا نسخة مخفَّفة منه.** لعبة استُوردت قبل هذا العقد
  // تظهر هنا ناقصةً بالاسم بدل أن تبدو سليمة.
  const botsEnabled = qualityGate.features?.bots === true;
  const hookProblems = missingGameHooks(roomActionsText, { botsEnabled });
  // **والثقب الصامت هنا أيضاً لا في المستورد وحده.** لعبة استُوردت قبل هذا
  // الفحص قد تحمل خطّافاً بنوع لا يعرفه المستورد — فتُبنى وتظهر ولا تعمل.
  hookProblems.push(...auditHookTypeWiring(roomActionsText, { botsEnabled }));
  if (hookProblems.length) {
    throw new Error(
      `room_actions.dart ناقص التكامل مع الغرفة المشتركة:\n- ${hookProblems.join('\n- ')}`,
    );
  }
  // **مجلد اللعبة نفسه، لا الأب.** Flutter لا يُدرج مجلدات فرعية عند تسجيل
  // مجلد أصول (`asset.dart`: `listSync()` بلا recursive ثم `whereType<File>()`)
  // فسطر `- assets/audio/games/` يحزم `.gitkeep` وحده. وفحص الأب كان يمرّ
  // والأصوات خارج الحزمة.
  if (!hasImportedGameAudioAssetDirectory(pubspecText, id)) {
    throw new Error(
      `pubspec.yaml لا يسجل assets/audio/games/${id}/؛ ` +
        'والمجلد الأب لا يُدرج مجلدات فرعية، فأصوات اللعبة لن تُحزم في APK.',
    );
  }

  const commands = [
    { command: 'flutter', args: ['analyze', '--no-pub'], cwd: projectRoot },
    { command: 'flutter', args: ['test', `test/imported_games/${id}`], cwd: projectRoot },
    { command: 'node', args: ['--check', `agora_token_worker/src/imported_games/${id}/match.js`], cwd: projectRoot },
    { command: 'node', args: ['--check', `agora_token_worker/src/imported_games/${id}/route.js`], cwd: projectRoot },
    { command: 'npm', args: ['run', 'test:imported-games', '--', '--id', id], cwd: path.join(projectRoot, 'agora_token_worker') },
  ];
  const results = [];
  for (const item of commands) {
    if (!run) {
      results.push({ command: [item.command, ...item.args].join(' '), ok: false, skipped: true, output: '' });
      continue;
    }
    results.push(await execute(item.command, item.args, item.cwd));
  }
  const report = {
    id,
    mode: run ? 'run' : 'report_only',
    generatedAt: new Date().toISOString(),
    importMode: receipt.mode,
    qualityGate,
    roomActions: {
      path: `lib/src/features/games/imported/${id}/room_actions.dart`,
      requiredFunctions: [
        'showGameHowToPlay',
        'showGameStartGame',
        'activePlayerIds',
        'replacePlayer',
      ],
      // **ما تصدّره الوحدة فعلاً، لا ما يُتوقَّع أن تصدّره.**
      //
      // كانت قائمة ثابتة، وهي تسقط `botParticipants` و`showAddBot` من لعبة
      // تستوفيهما — فيُقرأ التقرير كأن خطّافَي البوتات ناقصان، ويُوجَّه البحث
      // إلى موضع سليم. والقائمة الثابتة تُخطئ في الاتجاهين: تُسقط موجوداً
      // وتُثبت غائباً.
      //
      // **وتُقرأ الشيفرة بلا تعليقات.** الشرح المكتوب في `room_actions.dart`
      // يذكر أسماء الخطّافات المحذوفة (`pauseGame`)، فقراءة التعليقات تُثبت
      // خطّافاً غير موجود — وهو نفس الفخّ الذي يُحذَّر منه في مولّد الاستيراد.
      integrationHooks: candidateIntegrationHooks.filter((hook) =>
        new RegExp(`\\b${hook}\\s*\\(`).test(stripDartComments(roomActionsText)),
      ),
    },
    // النشر: تضارب إعداد wrangler يجعل الأمر الشائع ينشر عاملاً آخر ويقول «نجح».
    deployProblems: workerDeployProblems({
      projectRoot,
      workerDirectory: path.join(projectRoot, workerDirectoryName),
    }),
    // الوزن: بوابة الجودة تفحص وجود الأصول لا حجمها، فيمرّ 156 MB أصوات بلا شكوى
    // ويُكتشف العطل عند رفع Play (حدّ 200 MB) — وهو أغلى موضع لاكتشافه.
    audioProblems: audioWeightProblems({ directory: audioTargetRoot }),
    // الصمت: مرجع صوت لا يُحلّ إلى ملف لا يُظهر خطأ في أي موضع — لا في البناء
    // ولا في `flutter analyze` ولا في الاختبارات — لأن التشغيل يلتقط الفشل في
    // `catch (_) {}`. فيُشحن صوت مفقود ويُكتشف بالسمع وحده. وهذا **ليس عطلاً في
    // هذه اللعبة**: مرجع ناقص واحد في `audio_feedback_service.dart` المشترك
    // يمسّ كل الألعاب والغرف معاً، فأينما كُشف العطل فهو عطل المشروع.
    audioReferenceProblems: projectMissingAudioReferences(projectRoot),
    commands: results,
    manualChecks: qualityGate.requiredManualChecks ?? [],
  };
  await mkdir(docsRoot, { recursive: true });
  await writeFile(path.join(docsRoot, 'pre_deploy_readiness_report.json'), `${JSON.stringify(report, null, 2)}\n`, 'utf8');
  await writeFile(path.join(docsRoot, 'pre_deploy_readiness_report.ar.md'), `${markdownReport(report)}\n`, 'utf8');
  console.log(`تم إنشاء تقرير الجاهزية: docs/imported_games/${id}/pre_deploy_readiness_report.ar.md`);
  if (run && results.some((result) => !result.ok)) {
    throw new Error('فشل فحص محلي واحد أو أكثر. لن يوجد نشر تلقائي. اقرأ التقرير أولاً.');
  }
  if (!run) console.log('هذا تقرير فقط. شغّل --run لتنفيذ التحليل والاختبارات المحلية المحددة.');
  return true;
}

async function main() {
  const arguments_ = parseArguments(process.argv.slice(2));

  if (arguments_.packageDirectory) {
    const ok = await checkPackage(path.resolve(arguments_.packageDirectory));
    if (!ok) process.exitCode = 1;
    return;
  }

  if (arguments_.auditSharedRoom) {
    const ok = await auditSharedRoomProject();
    if (!ok) process.exitCode = 1;
    return;
  }

  const ok = await checkImportedGame(arguments_.id, { run: arguments_.run });
  if (!ok) process.exitCode = 1;
}

main().catch((error) => {
  console.error(`أوقف فاحص الجاهزية: ${error.message}`);
  process.exitCode = 1;
});
