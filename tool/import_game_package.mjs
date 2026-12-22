#!/usr/bin/env node
/**
 * GamePlanet imported-game package tool.
 *
 * This tool treats package files as data. It validates and copies them; it
 * never executes package code and never deploys Worker/Firebase/Play assets.
 */
import { cp, mkdir, readFile, writeFile, access } from 'node:fs/promises';
import { constants as fsConstants } from 'node:fs';
import path from 'node:path';
import process from 'node:process';
import { createInterface } from 'node:readline/promises';
import { fileURLToPath } from 'node:url';
import { injectUniversalBotsSupport } from './game_import/universal_bots_injector.mjs';
import { validateImplementationQuality } from './game_import/quality_gate.mjs';
import {
  validateAudioAsset,
  validatePackageSafety,
  validateTraceabilityDocument,
} from './game_import/package_safety.mjs';
import { ensureImportedGameAudioAssetDirectory } from './game_import/pubspec_assets.mjs';
import {
  auditPackageStrings,
  dictionaryPathFor,
  mergeGameStrings,
  stringsFilePath,
  targetLanguages,
  validateStringsPayload,
} from './game_import/strings_contract.mjs';
import {
  auditHookTypeWiring,
  dartFunctionBody,
  missingGameHooks,
  requiredGameHooks,
  wiredReturnTypes,
} from './game_import/room_integration.mjs';
// **دوال الإزالة تُستعمل في `--update` أيضاً، لا في الحذف وحده.**
//
// كان التحديث يترك التسجيل القديم كما هو ويكتب الملفات الجديدة فقط، فأي
// خطّاف أُضيف إلى الحزمة (`setMemberSpectator` أو `transferOwnership` مثلاً)
// أو أي تغيير في عدد اللاعبين أو العنوان **لا يصل إلى سجل Flutter أبداً** —
// تبقى الحزمة الجديدة في القرص والسجل يصف الحزمة القديمة. والتحديث الصحيح
// إزالةٌ ثم إدراج، لا إدراجٌ فوق القديم (فتتكرر التسجيلات ويفشل البناء).
import {
  removeCatalogEntry,
  removeFlutterImports,
  removeFlutterRegistration,
  removeWorkerRegistration,
} from './game_import/uninstall_game.mjs';

const thisDirectory = path.dirname(fileURLToPath(import.meta.url));
const projectRoot = path.resolve(thisDirectory, '..');
const marker = {
  flutterImports: '// GAME_IMPORT:IMPORTS',
  flutterRegistrations: '// GAME_IMPORT:REGISTRATIONS',
  roomTypes: '// GAME_IMPORT:ROOM_TYPES',
  catalog: '// GAME_IMPORT:CATALOG',
  workerRoutes: '// GAME_IMPORT:ROUTES',
  workerExports: '// GAME_IMPORT:EXPORTS',
  workerBindings: '// GAME_IMPORT:BINDINGS',
  bindings: '# GAME_IMPORT:DO_BINDINGS',
  migrations: '# GAME_IMPORT:MIGRATIONS',
};

function usage(exitCode = 0) {
  console.log(`
استيراد حزمة لعبة GamePlanet

الاستخدام:
  node tool/import_game_package.mjs --package <مجلد_الحزمة> --dry-run
  node tool/import_game_package.mjs --package <مجلد_الحزمة>
  node tool/import_game_package.mjs --package <مجلد_الحزمة> --bots
  node tool/import_game_package.mjs --package <مجلد_الحزمة> --no-bots
  node tool/import_game_package.mjs --package <مجلد_الحزمة> --update --dry-run
  node tool/import_game_package.mjs --package <مجلد_الحزمة> --update

الخيار --bots يفعل البوتات الـ ٨٠ الموحّدة (١٠ عادي + ١٠ صعب × ٤ لغات) ويربطها
تلقائياً باللعبة المستوردة، بينما --no-bots يستوردها دون بوتات. عند التشغيل
التفاعلي بدون علم صريح يظهر لك السؤال للاختيار مباشرة.
الخطوة الأولى تستعرض التغييرات ولا تكتب شيئاً. الخطوة الثانية تنشئ نسخة
احتياطية محلية ثم تنسخ الملفات وتسجل اللعبة. يستعمل --update فقط لتحديث
لعبة مستوردة موجودة بالهوية التقنية نفسها. لا ينشر الخادم أو Firebase.
`);
  process.exit(exitCode);
}

function parseArguments(argv) {
  const result = { dryRun: false, update: false, packageDirectory: null, botsOverride: null };
  for (let index = 0; index < argv.length; index += 1) {
    const argument = argv[index];
    if (argument === '--help' || argument === '-h') usage(0);
    if (argument === '--dry-run') {
      result.dryRun = true;
      continue;
    }
    if (argument === '--update') {
      result.update = true;
      continue;
    }
    if (argument === '--bots') {
      result.botsOverride = true;
      continue;
    }
    if (argument === '--no-bots') {
      result.botsOverride = false;
      continue;
    }
    if (argument === '--package') {
      result.packageDirectory = argv[index + 1] ?? null;
      index += 1;
      continue;
    }
    throw new Error(`خيار غير معروف: ${argument}`);
  }
  if (!result.packageDirectory) {
    throw new Error('اكتب --package ثم مسار مجلد الحزمة.');
  }
  return result;
}

async function resolveBotsOptionForImport(specification, arguments_) {
  if (arguments_.botsOverride !== null) {
    return arguments_.botsOverride;
  }
  const manifestDefault = specification.features?.bots === true;
  if (!process.stdin.isTTY) {
    return manifestDefault;
  }
  const rl = createInterface({ input: process.stdin, output: process.stdout });
  try {
    console.log('\n── خيارات البوتات عند استيراد اللعبة ──');
    console.log(`الحالة الحالية في البيان (game-package.json): ${manifestDefault ? 'نعم (بها بوتات)' : 'لا (بدون بوتات)'}`);
    console.log('  1) نعم — اللعبة تدعم البوتات (يضيف المولّد الـ ٨٠ بوتاً الموحّدة مع واجهة الغرفة تلقائياً)');
    console.log('  2) لا  — استيراد اللعبة بدون بوتات');
    const answer = (
      await rl.question(`هل هذه اللعبة بها بوتات؟ [1/2] (Enter للإبقاء على ${manifestDefault ? '1' : '2'}): `)
    )
      .trim()
      .toLowerCase();
    if (!answer) return manifestDefault;
    if (answer === '1' || answer === 'نعم' || answer === 'y' || answer === 'yes' || answer === 'true') {
      return true;
    }
    if (answer === '2' || answer === 'لا' || answer === 'n' || answer === 'no' || answer === 'false') {
      return false;
    }
    return manifestDefault;
  } finally {
    rl.close();
  }
}

function assertIdentifier(value, expression, label) {
  if (typeof value !== 'string' || !expression.test(value)) {
    throw new Error(`${label} غير صالح: ${String(value)}`);
  }
}

function assertPackageRelativePath(value, label) {
  if (typeof value !== 'string' || !value.trim()) {
    throw new Error(`${label} مطلوب.`);
  }
  const withForwardSlashes = value.replaceAll('\\', '/');
  if (withForwardSlashes.includes('//')) {
    throw new Error(`${label} يجب أن يبقى داخل مجلد الحزمة ولا يحتوي // .`);
  }
  const normalized = path.posix.normalize(withForwardSlashes);
  if (
    path.isAbsolute(value) ||
    normalized === '..' ||
    normalized.startsWith('../') ||
    normalized.includes('/../') ||
    normalized.includes('//') ||
    normalized.startsWith('/') ||
    value.trim().startsWith('/')
  ) {
    throw new Error(`${label} يجب أن يبقى داخل مجلد الحزمة.`);
  }
  return normalized;
}

async function readText(filePath, label) {
  try {
    return await readFile(filePath, 'utf8');
  } catch (_) {
    throw new Error(`تعذر قراءة ${label}: ${filePath}`);
  }
}

async function assertFile(filePath, label) {
  try {
    await access(filePath, fsConstants.R_OK);
  } catch (_) {
    throw new Error(`الملف المطلوب غير موجود: ${label}`);
  }
}

function assertTranslations(value, label) {
  if (value == null || typeof value !== 'object') {
    throw new Error(`${label} مطلوب باللغات ar وen وfr وes.`);
  }
  for (const language of ['ar', 'en', 'fr', 'es']) {
    if (typeof value[language] !== 'string' || !value[language].trim()) {
      throw new Error(`${label}.${language} مطلوب.`);
    }
  }
}

function validateSpecification(specification) {
  if (specification?.schemaVersion !== 1) {
    throw new Error('schemaVersion يجب أن يساوي 1.');
  }
  assertIdentifier(specification.id, /^[a-z][a-z0-9-]{1,30}$/, 'id');
  assertIdentifier(
    specification.roomType,
    /^[a-z][A-Za-z0-9]{1,30}$/,
    'roomType',
  );
  assertTranslations(specification.titles, 'titles');
  assertTranslations(specification.descriptions, 'descriptions');
  if (specification.features?.playerReplacement !== true) {
    throw new Error('features.playerReplacement يجب أن يساوي true لأن كل لعبة يجب أن تدعم استبدال اللاعب.');
  }
  const players = specification.players;
  if (
    !Number.isInteger(players?.minimum) ||
    !Number.isInteger(players?.maximum) ||
    players.minimum < 1 ||
    players.maximum < players.minimum ||
    players.maximum > 8
  ) {
    throw new Error('players يجب أن يحتوي minimum وmaximum صحيحين بين 1 و8.');
  }
  const worker = specification.worker;
  if (worker == null || typeof worker !== 'object') {
    throw new Error('worker مطلوب.');
  }
  if (worker.routePrefix !== `/v1/${specification.id}`) {
    throw new Error(`worker.routePrefix يجب أن يساوي /v1/${specification.id}.`);
  }
  assertIdentifier(worker.binding, /^[A-Z][A-Z0-9_]{2,63}$/, 'worker.binding');
  assertIdentifier(
    worker.className,
    /^[A-Z][A-Za-z0-9]{2,63}$/,
    'worker.className',
  );
  const flutter = specification.flutter;
  if (flutter == null || typeof flutter !== 'object') {
    throw new Error('flutter مطلوب.');
  }
  if (flutter.strings !== stringsFilePath) {
    throw new Error(
      `flutter.strings يجب أن يساوي "${stringsFilePath}" — وهو ملف ترجمة ` +
        'نصوص اللعبة (أزرار اللوحة وكيفية اللعب وحالات المباراة والإعلانات) ' +
        'إلى en و fr و es. بدونه تُعرض اللعبة بالعربية لغير قارئها، ' +
        'ولا يفشل أي فحص.',
    );
  }
  for (const [label, value] of [
    ['rulesFile', specification.rulesFile],
    ['flutter.panel', flutter.panel],
    ['flutter.client', flutter.client],
    ['flutter.roomActions', flutter.roomActions],
    // **`flutter.strings` واجب لا اختياري.** بدونه تُشحن اللعبة بنصوص عربية
    // وحدها، ويقرؤها لاعب en/fr/es عربيةً خامّة — بلا خطأ ولا شكوى.
    ['flutter.strings', flutter.strings],
    ['worker.match', worker.match],
    ['worker.route', worker.route],
    ['assets.audioDirectory', specification.assets?.audioDirectory],
  ]) {
    assertPackageRelativePath(value, label);
  }
  if (!Array.isArray(specification.assets?.required) || !specification.assets.required.length) {
    throw new Error('assets.required يجب أن يحتوي ملفاً صوتياً واحداً على الأقل.');
  }
  for (const audio of specification.assets.required) {
    assertPackageRelativePath(audio, 'assets.required');
    if (!/\.(wav|mp3)$/i.test(audio)) {
      throw new Error(`صيغة الصوت غير مدعومة: ${audio}. استخدم WAV أو MP3.`);
    }
  }
  const tests = specification.tests ?? {};
  for (const testType of ['flutter', 'worker']) {
    if (!Array.isArray(tests[testType]) || tests[testType].length === 0) {
      throw new Error(`tests.${testType} يجب أن تحتوي اختبارًا واحدًا على الأقل.`);
    }
    for (const test of tests[testType]) {
      assertPackageRelativePath(test, `tests.${testType}`);
    }
  }
  const qualityGate = specification.qualityGate;
  if (qualityGate == null || typeof qualityGate !== 'object') {
    throw new Error('qualityGate مطلوب. أنشئ الحزمة بالقالب الجديد أو أضف بوابة الجودة.');
  }
    assertPackageRelativePath(qualityGate.protocolFile, 'qualityGate.protocolFile');
  if (qualityGate.traceabilityFile !== 'RULES_TRACEABILITY.md') {
    throw new Error('qualityGate.traceabilityFile يجب أن يساوي RULES_TRACEABILITY.md.');
  }
  if (qualityGate.requiresSemantics !== true) {

    throw new Error('qualityGate.requiresSemantics يجب أن يساوي true.');
  }
  const locales = qualityGate.requiredLocales;
  if (
    !Array.isArray(locales) ||
    locales.length !== 4 ||
    !['ar', 'en', 'fr', 'es'].every((locale) => locales.includes(locale))
  ) {
    throw new Error('qualityGate.requiredLocales يجب أن يحتوي ar وen وfr وes فقط.');
  }
  if (!Array.isArray(qualityGate.requiredManualChecks) || !qualityGate.requiredManualChecks.length) {
    throw new Error('qualityGate.requiredManualChecks يجب أن يحتوي فحصاً بشرياً واحداً على الأقل.');
  }
}

function assertStringArray(value, label, { minimum = 1 } = {}) {
  if (!Array.isArray(value) || value.length < minimum) {
    throw new Error(`${label} يجب أن تكون قائمة نصوص غير فارغة.`);
  }
  const seen = new Set();
  for (const item of value) {
    if (typeof item !== 'string' || !/^[a-z][a-z0-9_:-]{1,63}$/.test(item)) {
      throw new Error(`${label} يحتوي اسم رسالة أو سيناريو غير صالح: ${String(item)}`);
    }
    if (seen.has(item)) throw new Error(`${label} يحتوي قيمة مكررة: ${item}`);
    seen.add(item);
  }
}

function messageIsReferenced(source, message) {
  const escaped = message.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
  return new RegExp(`['\"\`]${escaped}['\"\`]`).test(source);
}

function validateQualityGate({ specification, protocol, panelText, clientText, matchText, routeText, workerTestText }) {
  const cleanClientText = stripComments(clientText);
  const cleanMatchText = stripComments(matchText);
  const cleanRouteText = stripComments(routeText);
  const cleanWorkerTestText = stripComments(workerTestText);
  if (protocol?.schemaVersion !== 1) {
    throw new Error('game-protocol.json يجب أن يحتوي schemaVersion يساوي 1.');
  }
  assertStringArray(protocol.clientToServer, 'game-protocol.clientToServer');
  assertStringArray(protocol.serverToClient, 'game-protocol.serverToClient');
  assertStringArray(protocol.requiredScenarios, 'game-protocol.requiredScenarios');

  for (const message of protocol.clientToServer) {
    if (!messageIsReferenced(cleanClientText, message)) {
      throw new Error(`رسالة العميل ${message} موجودة في game-protocol.json لكنها غير موجودة داخل flutter.game_live_client.`);
    }
  }
  for (const message of protocol.serverToClient) {
    if (!messageIsReferenced(`${cleanMatchText}\n${cleanRouteText}`, message)) {
      throw new Error(`رسالة الخادم ${message} موجودة في game-protocol.json لكنها غير موجودة داخل worker.match أو worker.route.`);
    }
  }
  for (const scenario of protocol.requiredScenarios) {
    if (!messageIsReferenced(cleanWorkerTestText, scenario)) {
      throw new Error(`السيناريو ${scenario} مطلوب في game-protocol.json وغير مغطى نصياً داخل اختبار Worker.`);
    }
  }
  if (specification.qualityGate.requiresSemantics) {
    if (!panelText.includes('Semantics(') || !/label\s*:/.test(panelText)) {
      throw new Error('flutter.game_panel لا يملك Semantics مع label؛ لا يمكن اعتماد الإتاحة.');
    }
  }
  return {
    protocol: {
      clientToServer: protocol.clientToServer,
      serverToClient: protocol.serverToClient,
      requiredScenarios: protocol.requiredScenarios,
    },
    accessibility: {
      requiresSemantics: specification.qualityGate.requiresSemantics,
      requiredLocales: specification.qualityGate.requiredLocales,
      staticSemanticsCheck: 'passed',
    },
    requiredManualChecks: specification.qualityGate.requiredManualChecks,
  };
}

function packageFile(packageDirectory, relativePath, label) {
  const safePath = assertPackageRelativePath(relativePath, label);
  return path.join(packageDirectory, safePath);
}

function packageChildPath(packageDirectory, filePath, parentDirectory) {
  const relative = path.relative(packageDirectory, filePath).replaceAll('\\', '/');
  const prefix = `${parentDirectory}/`;
  return relative.startsWith(prefix) ? relative.slice(prefix.length) : path.basename(filePath);
}

/**
 * يُدرج الكتلة **قبل** العلامة، مع **حفظ المسافة البادئة لسطر العلامة**.
 *
 * ولماذا الإزاحة لا `String.replace` المجرّد: ثابت العلامة مكتوب بلا مسافة
 * (`// GAME_IMPORT:CATALOG`)، وسطر العلامة في `game_definition.dart` مُزاح
 * بمسافتين لأنه داخل قائمة. فالمطابقة من `//` تترك المسافتين **قبل** الكتلة
 * فيصير سطرها الأول بأربع مسافات، ثم حين يُحذف الاستيراد تبقى العلامة بلا
 * إزاحة — فيخرج الملف **مخالفاً بايتاً** لما كان عليه قبل الاستيراد، بلا أن
 * يفشل بناء ولا فحص. فالمرجع هنا **بداية السطر** لا موضع العلامة.
 */
function replaceMarker(source, currentMarker, insertion, label) {
  const count = source.split(currentMarker).length - 1;
  if (count !== 1) {
    throw new Error(`علامة ${label} مفقودة أو مكررة؛ أوقف الاستيراد لحماية المشروع.`);
  }
  const at = source.indexOf(currentMarker);
  const lineStart = source.lastIndexOf('\n', at) + 1;
  const indent = source.slice(lineStart, at);
  // القوالب تنتهي بسطر جديد؛ وإضافة سطر آخر تُنتج **فراغاً زائداً** لا يعرف
  // التراجع أنه من صنعه فيبقى بعد الإزالة، ويفشل فحص «عاد الملف مطابقاً».
  const block = insertion.replace(/\n+$/, '');
  return (
    source.slice(0, lineStart) +
    block +
    '\n' +
    indent +
    currentMarker +
    source.slice(at + currentMarker.length)
  );
}

/**
 * الخطّافات التي لا تعمل اللعبة بدونها.
 *
 * تُفحص وجوداً **وخلوّاً من `UnimplementedError`**، لأن خطّافاً موجوداً يرمي
 * استثناءً أسوأ من خطّاف غائب: الغائب لا يُعرض له زرّ، والرامي يُعرض له زرّ
 * يسقط عند الضغط. والفحص هنا قبل الكتابة، فلا يصل مشروع مكسور إلى القرص.
 */
/** هل يصدّر ملف Dart دالة بهذا الاسم؟ يقرأ الإعلان لا النداء. */
export function exportsDartFunction(source, name) {
  return new RegExp(
    `(?:^|\\n)[^\\n]*\\b(?:Future<void>|void|Set<String>|String|bool|IconData` +
    `|List<Map<String, dynamic>>|Stream<Map<String, dynamic>>` +
    `|ImportedGameAnnouncement\\?|Widget)\\s+${name}\\s*\\(`,
  ).test(source);
}

/**
 * **حارس تطابق قائمة الأنواع** بين هذه الدالة و`wiredReturnTypes` في
 * `tool/game_import/room_integration.mjs`.
 *
 * القائمة منسوخة هناك **بقصد** (كي لا تسأل الدالة المصدر عن نفسه)، والنسخ
 * يتباعد حتماً عند أول إضافة نوع. وحينها يصير فحص «الثقب الصامت» **أعمى عن
 * النوع الجديد**: يقبل نوعاً لا يعرفه هذا المستورد، أو يرفض نوعاً صار معروفاً.
 * فالخلاف يُكشف هنا بصوت عالٍ لا بصمت.
 */
export function assertWiredReturnTypesMatch(liveList) {
  const inSource = [
    'Future<void>',
    'void',
    'Set<String>',
    'String',
    'bool',
    'IconData',
    'List<Map<String, dynamic>>',
    'Stream<Map<String, dynamic>>',
    'ImportedGameAnnouncement?',
    'Widget',
  ];
  if ([...inSource].sort().join('|') !== [...liveList].sort().join('|')) {
    throw new Error(
      'قائمة أنواع الخطّافات في `wiredReturnTypes` تباعدت عن `exportsDartFunction`:\n' +
        `  في المستورد: ${inSource.join(' · ')}\n` +
        `  في الحارس:   ${liveList.join(' · ')}\n` +
        'حدّث القائمة في `tool/game_import/room_integration.mjs`.',
    );
  }
}


/**
 * يبني نصّ الخطّافات الاختيارية التي يوصّلها المستورد.
 *
 * **الخطّاف يُوصَّل فقط إن كانت الوحدة تصدّره.** وربط خطّاف لدالة غير موجودة
 * يُفسد البناء في سجل Flutter — وهو ملف مشترك، أي أن عطلاً في لعبة واحدة
 * يمنع بناء كل الألعاب. والوحدة تقول ما تدعمه، والمستورد يوصّل ما قيل.
 */
function optionalHookWiring(source, alias, { botsEnabled = false } = {}) {
  const wire = (name, text) => (exportsDartFunction(source, name) ? [text] : []);
  const bots = (name, text) =>
    botsEnabled ? wire(name, text) : [];
  return [
    ...bots('showGameAddBot', `      showAddBot: ({required context, required room, required currentUserId}) =>
          ${alias}.showGameAddBot(
            context: context,
            room: room,
            currentUserId: currentUserId,
          ),`),
    ...wire('bannedBots', `      bannedBots: ({required room}) =>
          ${alias}.bannedBots(room: room),`),
    ...wire('banBot', `      banBot: ({required room, required botId}) =>
          ${alias}.banBot(room: room, botId: botId),`),
    ...wire('unbanBot', `      unbanBot: ({required room, required botId}) =>
          ${alias}.unbanBot(room: room, botId: botId),`),
    ...wire('kickBot', `      kickBot: ({required room, required botId}) =>
          ${alias}.kickBot(room: room, botId: botId),`),
    ...wire('handleMemberRemoved', `      handleMemberRemoved: ({required room, required memberId}) =>
          ${alias}.handleMemberRemoved(room: room, memberId: memberId),`),
    ...wire('handleVoluntaryLeave', `      handleVoluntaryLeave: ({required room, required memberId}) =>
          ${alias}.handleVoluntaryLeave(room: room, memberId: memberId),`),
    ...wire('setMemberSpectator', `      setMemberSpectator: ({required room, required memberId, required isSpectator}) =>
          ${alias}.setMemberSpectator(
            room: room,
            memberId: memberId,
            isSpectator: isSpectator,
          ),`),
    ...wire('transferOwnership', `      transferOwnership: ({required room, required newOwnerId}) =>
          ${alias}.transferOwnership(room: room, newOwnerId: newOwnerId),`),
    ...wire('stopGame', `      stopGame: ({required room}) =>
          ${alias}.stopGame(room: room),`),
    ...wire('pauseGame', `      pauseGame: ({required room}) =>
          ${alias}.pauseGame(room: room),`),
    ...wire('resumeGame', `      resumeGame: ({required room}) =>
          ${alias}.resumeGame(room: room),`),
    ...bots('botParticipants', `      botParticipants: ({required room}) =>
          ${alias}.botParticipants(room: room),`),
    ...wire('roomIcon', `      roomIcon: () => ${alias}.roomIcon(),`),
    ...wire('wrapControls', `      wrapControls: ({required context, required room, required currentUserId, required child}) =>
          ${alias}.wrapControls(
            context: context,
            room: room,
            currentUserId: currentUserId,
            child: child,
          ),`),
    // مدخل معلومات الجولة اختياري: يُوصَّل فقط إن صدّرته الوحدة، وإلا لا
    // يظهر عنصر في قائمة إجراءات الغرفة لهذه اللعبة.
    ...wire('roundInfoEntry', `      roundInfoEntry: ({required room, required currentUserId}) =>
          ${alias}.roundInfoEntry(
            room: room,
            currentUserId: currentUserId,
          ),`),
  ].join('\n');
}
function normalizeForDart(value) {
  return value.replaceAll('\\', '\\\\').replaceAll("'", "\\'");
}

function dartMap(value) {
  // **بلا `const` أمام الخريطة:** البطاقة تُدرج في `const gameCatalog`، فالسياق
  // يجعلها ثابتة أصلاً، و`const` الزائدة تُنتج تحذير `unnecessary_const` في
  // كل تحديث — وهو تحذير حقيقي في مشروع لا يسمح بتعطيل القواعد.
  return `<String, String>{\n${['ar', 'en', 'fr', 'es']
    .map((language) => `        '${language}': '${normalizeForDart(value[language])}',`)
    .join('\n')}\n      }`;
}

function latestMigrationTag(wrangler) {
  const tags = [...wrangler.matchAll(/tag\s*=\s*"v(\d+)"/g)].map((match) =>
    Number(match[1]),
  );
  return tags.length ? Math.max(...tags) : 0;
}

async function copyFileSafely(source, target, dryRun, operations, { overwrite = false } = {}) {
  operations.push(`${dryRun ? 'سيفعل' : overwrite ? 'تحديث' : 'نسخ'}: ${path.relative(projectRoot, target)}`);
  if (dryRun) return;
  await mkdir(path.dirname(target), { recursive: true });
  await cp(source, target, { force: overwrite, errorOnExist: !overwrite });
}

async function isReadable(filePath) {
  try {
    await access(filePath, fsConstants.R_OK);
    return true;
  } catch (_) {
    return false;
  }
}

async function writePackageFileSafely(sourcePath, content, originalContent, targetPath, dryRun, operations, { overwrite = false } = {}) {
  if (content === originalContent) {
    return copyFileSafely(sourcePath, targetPath, dryRun, operations, { overwrite });
  }
  operations.push(`${dryRun ? 'سيحدّث مع البوتات' : overwrite ? 'تحديث مع البوتات' : 'نسخ مع البوتات'}: ${path.relative(projectRoot, targetPath)}`);
  if (dryRun) return;
  await mkdir(path.dirname(targetPath), { recursive: true });
  await writeFile(targetPath, content, { encoding: 'utf8', flag: overwrite ? 'w' : 'wx' });
}

async function createBackup(files, dryRun, operations) {
  if (dryRun) return;
  const stamp = new Date().toISOString().replaceAll(':', '-').replaceAll('.', '-');
  const backupRoot = path.join(projectRoot, '.game-import-backups', stamp);
  for (const file of files) {
    const relative = path.relative(projectRoot, file);
    const target = path.join(backupRoot, relative);
    await mkdir(path.dirname(target), { recursive: true });
    await cp(file, target);
  }
  operations.push(`نسخة احتياطية: ${path.relative(projectRoot, backupRoot)}`);
}

async function main() {
  // **أول ما يُفعل: حارس الأنواع.** لو تباعدت قائمة الحارس عن قائمة الوصل
  // الحيّة لصار فحص «الثقب الصامت» أعمى عن النوع الجديد — وهو أسوأ من غيابه،
  // لأنه يشهد للحزمة بالسلامة وهو لا يراها.
  assertWiredReturnTypesMatch(wiredReturnTypes);
  const arguments_ = parseArguments(process.argv.slice(2));
  const packageDirectory = path.resolve(process.cwd(), arguments_.packageDirectory);
    const manifestPath = path.join(packageDirectory, 'game-package.json');
  const safety = await validatePackageSafety(packageDirectory);
  if (safety.errors.length) {
    throw new Error(`فشلت فحوص أمان الحزمة:\n- ${safety.errors.join('\\n- ')}`);
  }
  const manifestText = await readText(manifestPath, 'game-package.json');

  let specification;
  try {
    specification = JSON.parse(manifestText);
  } catch (_) {
    throw new Error('game-package.json ليس JSON صالحاً.');
  }
  validateSpecification(specification);
  const chosenBots = await resolveBotsOptionForImport(specification, arguments_);
  specification.features = {
    ...(specification.features ?? {}),
    bots: chosenBots,
  };

  const flutterPanel = packageFile(packageDirectory, specification.flutter.panel, 'flutter.panel');
  const flutterClient = packageFile(packageDirectory, specification.flutter.client, 'flutter.client');
  const roomActions = packageFile(packageDirectory, specification.flutter.roomActions, 'flutter.roomActions');
  const stringsFile = packageFile(packageDirectory, specification.flutter.strings, 'flutter.strings');
  const workerMatch = packageFile(packageDirectory, specification.worker.match, 'worker.match');
  const workerRoute = packageFile(packageDirectory, specification.worker.route, 'worker.route');
  const rules = packageFile(packageDirectory, specification.rulesFile, 'rulesFile');
    const protocolFile = packageFile(
    packageDirectory,
    specification.qualityGate.protocolFile,
    'qualityGate.protocolFile',
  );
  const traceabilityFile = packageFile(
    packageDirectory,
    specification.qualityGate.traceabilityFile ?? 'RULES_TRACEABILITY.md',
    'qualityGate.traceabilityFile',
  );
  const openQuestionsFile = packageFile(
    packageDirectory,
    'OPEN_QUESTIONS.md',
    'OPEN_QUESTIONS.md',
  );

  const flutterTestFiles = (specification.tests?.flutter ?? []).map((test) =>
    packageFile(packageDirectory, test, 'tests.flutter'),
  );
  const workerTestFiles = (specification.tests?.worker ?? []).map((test) =>
    packageFile(packageDirectory, test, 'tests.worker'),
  );
  await Promise.all([
    assertFile(flutterPanel, 'flutter.panel'),
    assertFile(flutterClient, 'flutter.client'),
    assertFile(roomActions, 'flutter.roomActions'),
    assertFile(stringsFile, 'flutter.strings'),
    assertFile(workerMatch, 'worker.match'),
    assertFile(workerRoute, 'worker.route'),
    assertFile(rules, 'rulesFile'),
        assertFile(protocolFile, 'qualityGate.protocolFile'),
    assertFile(traceabilityFile, 'qualityGate.traceabilityFile'),
    assertFile(openQuestionsFile, 'OPEN_QUESTIONS.md'),

    ...flutterTestFiles.map((file) => assertFile(file, 'اختبار Flutter')),
    ...workerTestFiles.map((file) => assertFile(file, 'اختبار Worker')),
  ]);
  const [
    panelText,
    rawClientText,
    rawRoomActionsText,
    rawMatchText,
    routeText,
        protocolText,
    rawTraceabilityText,
    openQuestionsText,
    ...testTexts

  ] = await Promise.all([
    readText(flutterPanel, 'flutter.panel'),
    readText(flutterClient, 'flutter.client'),
    readText(roomActions, 'flutter.roomActions'),
    readText(workerMatch, 'worker.match'),
    readText(workerRoute, 'worker.route'),
        readText(protocolFile, 'qualityGate.protocolFile'),
    readText(traceabilityFile, 'qualityGate.traceabilityFile'),
        readText(openQuestionsFile, 'OPEN_QUESTIONS.md'),
    ...flutterTestFiles.map((file) => readText(file, 'اختبار Flutter')),

    ...workerTestFiles.map((file) => readText(file, 'اختبار Worker')),
  ]);
    if (openQuestionsText.trim()) {
    throw new Error('الحزمة تحتوي أسئلة مفتوحة في OPEN_QUESTIONS.md. أجب عنها قبل الاستيراد.');
  }
  const flutterTestTexts = testTexts.slice(0, flutterTestFiles.length);

  const workerTestTexts = testTexts.slice(flutterTestFiles.length);

  // ═══ ترجمة نصوص اللعبة ════════════════════════════════════════════════
  //
  // الحزمة تُعلن ترجمات نصوصها (أزرار اللوحة · كيفية اللعب · حالات المباراة ·
  // الإعلانات) في `flutter/strings.json` بمفتاح هو **النصّ العربي نفسه**.
  // وهذا الموضع الوحيد الذي يقرؤها فيه شيء: بلا هذا الفحص تُشحن اللعبة
  // بنصوص عربية وحدها، ويقرؤها لاعب en/fr/es عربيةً خامّة — بلا خطأ ولا شكوى،
  // لأن النصّ العربي صحيح نحواً ومكاناً والناقص حلقة **العرض**.
  const stringsText = await readText(stringsFile, 'flutter.strings');
  let rawStringsPayload;
  try {
    rawStringsPayload = JSON.parse(stringsText);
  } catch (_) {
    throw new Error(`${stringsFilePath} ليس JSON صالحاً.`);
  }
  let rawProtocol;
  try {
    rawProtocol = JSON.parse(protocolText);
  } catch (_) {
    throw new Error('game-protocol.json ليس JSON صالحاً.');
  }
  const autoBots = injectUniversalBotsSupport({
    specification,
    clientText: rawClientText,
    roomActionsText: rawRoomActionsText,
    stringsPayload: rawStringsPayload,
    matchText: rawMatchText,
    protocol: rawProtocol,
    traceabilityText: rawTraceabilityText,
  });
  const clientText = autoBots.clientText;
  const roomActionsText = autoBots.roomActionsText;
  const stringsPayload = autoBots.stringsPayload;
  const matchText = autoBots.matchText;
  const protocol = autoBots.protocol;
  const traceabilityText = autoBots.traceabilityText;
  const stringsAudit = auditPackageStrings({
    dartFiles: [
      { path: specification.flutter.panel, text: panelText },
      { path: specification.flutter.client, text: clientText },
      { path: specification.flutter.roomActions, text: roomActionsText },
    ],
    payload: stringsPayload,
  });
  if (stringsAudit.problems.length) {
    throw new Error(
      'ترجمة نصوص اللعبة ناقصة:\n- ' +
        `${stringsAudit.problems.join('\n- ')}\n` +
        'القاعدة: كل نصّ عربي يقرؤه اللاعب يجب أن يمرّ بـ' +
        "`AppStrings.of(context).text(...)` ويكون له مدخل في " +
        `${stringsFilePath} باللغات ${targetLanguages.join(', ')}.`,
    );
  }

  if (!/class\s+GamePanel\b/.test(panelText)) {
    throw new Error('flutter.panel يجب أن يصدّر class GamePanel.');
  }
  if (specification.features?.bots === true &&
      !/Future<void>\s+showGameAddBot\s*\(/.test(roomActionsText)) {
    throw new Error('flutter.roomActions يجب أن يصدّر showGameAddBot عندما تكون البوتات مفعلة.');
  }
  // **بوابة التكامل: تُفحص هنا قبل كتابة أي ملف.**
  //
  // الغرفة المشتركة لا تعرف اسم اللعبة؛ تسأل تسجيلها عن الاتصال وحالة المباراة
  // ومن لاعب فيها. وغياب خطّاف من هذه لا يُسقط البناء — يُنتج غرفة تُنشأ وتُبنى
  // وتبدو كاملة ثم لا تعمل. وهذا أسوأ من عطل صارخ: لا خطأ ولا سجلّ ولا شكوى
  // تصل. فالرفض هنا، برسالة تسمّي الخطّاف الناقص.
  const hookProblems = missingGameHooks(roomActionsText, {
    botsEnabled: specification.features?.bots === true,
  });
  // **والثقب الصامت: خطّاف موجود ولا يُوصَّل.** `missingGameHooks` تفحص الاسم
  // والجسم، وههنا يُفحص **النوع** — لأن الوصل في `optionalHookWiring` مشروط
  // بـ`exportsDartFunction`، وهي تعبير نمطي يشترط صيغة نوع بعينها. فخطّاف
  // `int stopGame(...)` يمرّ من الأولى ويسقط من هذه، بلا خطأ في البناء ولا في
  // التشغيل: زرّ «إيقاف اللعبة» لا يُعرض أبداً ولا شيء يشكو.
  hookProblems.push(
    ...auditHookTypeWiring(roomActionsText, {
      botsEnabled: specification.features?.bots === true,
    }),
  );
  if (hookProblems.length) {
    throw new Error(
      'flutter.roomActions ناقص التكامل مع الغرفة المشتركة:\n- ' +
      `${hookProblems.join('\n- ')}\n` +
      'راجع tool/game_import/INTEGRATION_DESIGN.md — القالب الكامل في ' +
      'tool/create_game_package_template.mjs.',
    );
  }
  if (!/replacePlayer\s*\(/.test(clientText) || !/replace_player|replacePlayer/.test(matchText)) {
    throw new Error('يجب أن يطبق العميل وWorker بروتوكول استبدال اللاعب.');
  }
  if (!new RegExp(`class\\s+${specification.worker.className}\\b`).test(matchText)) {
    throw new Error('اسم className غير موجود داخل worker.match.');
  }
  if (!/function\s+handleGameRoute\b|const\s+handleGameRoute\b|export\s+\{\s*handleGameRoute\s*\}/.test(routeText)) {
    throw new Error('worker.route يجب أن يصدّر handleGameRoute.');
  }
  const traceabilityErrors = validateTraceabilityDocument(traceabilityText);
  for (const reference of [
    ...protocol.clientToServer ?? [],
    ...protocol.serverToClient ?? [],
    ...protocol.requiredScenarios ?? [],
  ]) {
    if (!traceabilityText.includes(reference)) {
      traceabilityErrors.push(`RULES_TRACEABILITY.md لا يذكر المرجع المطلوب: ${reference}`);
    }
  }
  if (traceabilityErrors.length) {
    throw new Error(`فشلت خريطة تتبع القواعد:\n- ${traceabilityErrors.join('\n- ')}`);
  }
  const protocolQualityReport = validateQualityGate({

    specification,
    protocol,
    panelText,
    clientText,
    matchText,
    routeText,
    workerTestText: workerTestTexts.join('\n'),
  });
  const implementationQualityReport = validateImplementationQuality({
    panelText,
    clientText,
    roomActionsText,
    matchText,
    routeText,
    flutterTestText: flutterTestTexts.join('\n'),
    workerTestText: workerTestTexts.join('\n'),
        protocol,
    binding: specification.worker.binding,
    workerClassName: specification.worker.className,
    botsEnabled: specification.features?.bots === true,
  });

  const qualityReport = {
    ...protocolQualityReport,
    ...implementationQualityReport,
  };

  const audioSources = [];
    for (const audio of specification.assets.required) {
    const audioPath = packageFile(
      packageDirectory,
      path.posix.join(specification.assets.audioDirectory, audio),
      `الصوت ${audio}`,
    );
    await assertFile(audioPath, `الصوت ${audio}`);
    const audioErrors = await validateAudioAsset(audioPath, path.posix.join(specification.assets.audioDirectory, audio));
    if (audioErrors.length) throw new Error(audioErrors.join('\\n'));
    audioSources.push({ relative: audio, name: path.basename(audio), path: audioPath });
  }
  const declaredAudio = new Set(
    specification.assets.required.map((audio) => path.posix.normalize(audio)),
  );
  const audioPrefix = `${path.posix.normalize(specification.assets.audioDirectory)}/`;
  const undeclaredAudio = safety.files
    .map((file) => path.relative(packageDirectory, file).replaceAll('\\', '/'))
    .filter((relative) => relative.startsWith(audioPrefix) && /\.(wav|mp3)$/i.test(relative))
    .filter((relative) => !declaredAudio.has(relative.slice(audioPrefix.length)));
  if (undeclaredAudio.length) {
    throw new Error(`أصوات موجودة لكنها غير معلنة في assets.required:\n- ${undeclaredAudio.join('\n- ')}`);
  }

  const flutterRegistryPath = path.join(

    projectRoot,
    'lib/src/features/games/imported/imported_games_registry.dart',
  );
  const roomModelPath = path.join(projectRoot, 'lib/src/shared/models/room.dart');
  const workerRegistryPath = path.join(
    projectRoot,
    'agora_token_worker/src/imported_games/imported_games_registry.js',
  );
  const wranglerPath = path.join(projectRoot, 'agora_token_worker/wrangler.toml');
  const gameDefinitionPath = path.join(
    projectRoot,
    'lib/src/shared/models/game_definition.dart',
  );
  const workerIndexPath = path.join(
    projectRoot,
    'agora_token_worker/src/index.js',
  );
  const pubspecPath = path.join(projectRoot, 'pubspec.yaml');
  const registrySources = await Promise.all(
    [
      flutterRegistryPath,
      roomModelPath,
      workerRegistryPath,
      wranglerPath,
      gameDefinitionPath,
      workerIndexPath,
      pubspecPath,
    ].map((file) => readText(file, path.relative(projectRoot, file))),
  );
  const [
    flutterRegistry,
    roomModel,
    workerRegistry,
    wrangler,
    gameDefinition,
    workerIndex,
    pubspec,
  ] = registrySources;
  const collisionSources = `${flutterRegistry}\n${roomModel}\n${workerRegistry}\n${wrangler}\n${gameDefinition}\n${workerIndex}`;
  const updatedPubspec = ensureImportedGameAudioAssetDirectory(
    pubspec,
    specification.id,
  );
  const identities = [
    ['id', specification.id],
    ['roomType', specification.roomType],
    ['routePrefix', specification.worker.routePrefix],
    ['binding', specification.worker.binding],
    ['className', specification.worker.className],
  ];
  const collisions = identities.filter(([, value]) => collisionSources.includes(value));
  if (arguments_.update) {
    if (collisions.length !== identities.length) {
      throw new Error('--update يتطلب أن تتطابق هوية اللعبة كلها: id وroomType وroutePrefix وbinding وclassName.');
    }
  } else if (collisions.length) {
    const [label, value] = collisions[0];
    throw new Error(`${label} مستخدم بالفعل داخل GamePlanet: ${value}`);
  }

  if (arguments_.update && !collisionSources.includes(`'${specification.id}'`)) {
    throw new Error('--update لا يجد تسجيل اللعبة داخل سجل Flutter؛ أوقف التحديث لحماية المصدر.');
  }

  const id = specification.id;
  const dartModuleAlias = `${id.replaceAll('-', '_')}_module`;
  const flutterTargetRoot = path.join(projectRoot, 'lib/src/features/games/imported', id);
  const workerTargetRoot = path.join(projectRoot, 'agora_token_worker/src/imported_games', id);
  const audioTargetRoot = path.join(projectRoot, 'assets/audio/games', id);
  const testTargetRoot = path.join(projectRoot, 'test/imported_games', id);
  const workerTestTargetRoot = path.join(
    projectRoot,
    'agora_token_worker/test/imported_games',
    id,
  );
  const docsTargetRoot = path.join(projectRoot, 'docs/imported_games', id);
  const operations = [];
  operations.push(
    specification.features?.bots === true
      ? `البوتات الـ ٨٠ الموحّدة: مفعّلة (١٠ عادي + ١٠ صعب × ٤ لغات)${autoBots.injected.length ? ` · حُقنت تلقائياً في: ${autoBots.injected.join('، ')}` : ' · موصولة مسبقاً'}`
      : 'البوتات: معطّلة لهذه اللعبة',
  );
  operations.push(`بوابة الجودة: توافق بروتوكول ${protocol.clientToServer.length + protocol.serverToClient.length} رسالة، ${protocol.requiredScenarios.length} سيناريو، وإتاحة Flutter ثابتة.`);
  operations.push(`أصول الصوت: مُسجَّل في pubspec.yaml: assets/audio/games/${specification.id}/ (والمجلد الأب لا يُدرج مجلدات فرعية)`);

  // ═══ أساس التسجيل: عند التحديث يُزال القديم أولاً ════════════════════════
  //
  // **والإزالة قبل الإدراج ليست تنظيفاً بل شرط صحة.** الإدراج فوق تسجيل قائم
  // يُنتج تسجيلين لنفس اللعبة (بناءً مكرّراً أو نوع غرفة مكرّراً)، والإبقاء
  // بلا إدراج يُنتج سجلاً يصف حزمة أخرى. والاثنان يظهران عند المستعمل لا هنا.
  //
  // **وحدود الإزالة محصورة في هذه اللعبة:** `remove*` تأخذ `id` ولا تمسّ
  // سطراً لا يخصّها، ومغطّاة بمسبار ذهاب-وإياب يقارن الملفات بايتاً.
  const baseFlutterRegistry = arguments_.update
    ? removeFlutterImports(
        removeFlutterRegistration(flutterRegistry, id).text,
        id,
      ).text
    : flutterRegistry;
  const baseGameDefinition = arguments_.update
    ? removeCatalogEntry(gameDefinition, id).text
    : gameDefinition;
  const baseWorkerRegistry = arguments_.update
    ? removeWorkerRegistration(workerRegistry, id).text
    : workerRegistry;

  const updatedFlutterRegistry = replaceMarker(
    replaceMarker(
      replaceMarker(
        baseFlutterRegistry,
        marker.flutterImports,
        `import '${id}/game_panel.dart' as ${dartModuleAlias};`,
        'Flutter imports',
      ),
      marker.flutterImports,
      `import '${id}/room_actions.dart' as ${dartModuleAlias}_actions;`,
      'Flutter action imports',
    ),
    marker.flutterRegistrations,
    `    ImportedGameRegistration(
      id: '${id}',
      roomType: RoomTableType.${specification.roomType},
      titles: ${dartMap(specification.titles)},
      descriptions: ${dartMap(specification.descriptions)},
      minimumPlayers: ${specification.players.minimum},
      maximumPlayers: ${specification.players.maximum},
      supportsBots: ${specification.features?.bots === true},
      supportsSpectators: ${specification.features?.spectators === true},
      supportsTeams: ${specification.features?.teams === true},
      activePlayerIds: ({required room}) =>
          ${dartModuleAlias}_actions.activePlayerIds(room: room),
      replacePlayer: ({required room, required outgoingPlayerId, required incomingPlayerId, required incomingPlayerName}) =>
          ${dartModuleAlias}_actions.replacePlayer(
            room: room,
            outgoingPlayerId: outgoingPlayerId,
            incomingPlayerId: incomingPlayerId,
            incomingPlayerName: incomingPlayerName,
          ),
      panelBuilder: ({required room, required currentUserId}) =>
          ${dartModuleAlias}.GamePanel(
            room: room,
            currentUserId: currentUserId,
          ),
      showHowToPlay: ({required context, required room, required currentUserId}) =>
          ${dartModuleAlias}_actions.showGameHowToPlay(
            context: context,
            room: room,
            currentUserId: currentUserId,
          ),
      showStartGame: ({required context, required room, required currentUserId}) =>
          ${dartModuleAlias}_actions.showGameStartGame(
            context: context,
            room: room,
            currentUserId: currentUserId,
          ),
${optionalHookWiring(roomActionsText, `${dartModuleAlias}_actions`, {
  botsEnabled: specification.features?.bots === true,
})}
      // خطّافات دورة حياة المباراة — تُقرأ منها الغرفة المشتركة، فلا تعرف أي
      // ملف في features/rooms اسم هذه اللعبة. وجودها إلزامي ويفحصه المستورد
      // قبل الكتابة؛ وغيابها لا يكسر البناء بل يُنتج غرفة تبدو سليمة ولا تعمل.
      connect: ({required room}) =>
          ${dartModuleAlias}_actions.ensureConnection(room: room),
      events: ({required room}) =>
          ${dartModuleAlias}_actions.events(room: room),
      announcementFor: ({required context, required event}) =>
          ${dartModuleAlias}_actions.announcementFor(
            context: context,
            event: event,
          ),
      isPlayingMatch: ({required room, required userId}) =>
          ${dartModuleAlias}_actions.isPlayingMatch(room: room, userId: userId),
      liveStatus: ({required room}) =>
          ${dartModuleAlias}_actions.liveStatus(room: room),
      dispose: ({required roomId}) =>
          ${dartModuleAlias}_actions.disposeForRoom(roomId: roomId),
    ),`,
    'Flutter registrations',
  );
  const updatedRoomModel = arguments_.update ? roomModel : replaceMarker(
    roomModel,
    marker.roomTypes,
    `  ${specification.roomType},`,
    'RoomTableType',
  );
  const updatedGameDefinition = replaceMarker(
    baseGameDefinition,
    marker.catalog,
    `  GameDefinition(
    id: '${id}',
    title: '${specification.titles.ar}',
    description: '${specification.descriptions.ar}',
    availability: GameAvailability.available,
    roomType: RoomTableType.${specification.roomType},
    minimumPlayers: ${specification.players.minimum},
    maximumPlayers: ${specification.players.maximum},
    titleTranslations: ${dartMap(specification.titles)},
    descriptionTranslations: ${dartMap(specification.descriptions)},
    ownerActions: [
      GameRoomAction.members,
      GameRoomAction.startOrStop,
      GameRoomAction.howToPlay,
      ${specification.features?.bots === true ? 'GameRoomAction.addBot,' : ''}
      GameRoomAction.privacy,
      GameRoomAction.inviteFriends,
      GameRoomAction.leave,
    ],
    memberActions: [
      GameRoomAction.members,
      GameRoomAction.howToPlay,
      GameRoomAction.leave,
    ],
  ),
`,
    'gameCatalog',
  );
  const updatedWorkerRegistry = replaceMarker(
    replaceMarker(
      replaceMarker(
        replaceMarker(
          baseWorkerRegistry,
          '// GAME_IMPORT:IMPORTS',
          `import { handleGameRoute as ${specification.roomType}Route } from './${id}/route.js';`,
          'Worker imports',
        ),
        marker.workerRoutes,
        `  if (url.pathname.startsWith('${specification.worker.routePrefix}/')) {
    return ${specification.roomType}Route(request, env, url, shared);
  }`,
        'Worker routes',
      ),
      marker.workerExports,
      `export { ${specification.worker.className} } from './${id}/match.js';`,
      'Worker exports',
    ),
    // **ربط نوع الغرفة بالـbinding — لتصل إليه مهلة السماح.**
    //
    // `room_presence.js` يقرأ هذه الخريطة عند انقضاء مهلة عضو منقطع ليجد
    // كائن اللعبة ويُخرجه من التشكيل. وبلا هذا السطر تبقى اللعبة المستوردة
    // **خارج** نظام الطرد: يُحذف العضو من الغرفة ويبقى مقعده مشغولاً في
    // مباراة جارية إلى الأبد.
    marker.workerBindings,
    `  ${specification.roomType}: '${specification.worker.binding}', // GAME_IMPORT:${id}`,
    'Worker bindings',
  );
  const migrationTag = latestMigrationTag(wrangler) + 1;
  const updatedWrangler = arguments_.update ? wrangler : replaceMarker(
    replaceMarker(
      wrangler,
      marker.bindings,
      `[[durable_objects.bindings]]
name = "${specification.worker.binding}"
class_name = "${specification.worker.className}"
`,
      'Durable Object bindings',
    ),
    marker.migrations,
    `[[migrations]]
tag = "v${migrationTag}"
new_sqlite_classes = ["${specification.worker.className}"]
`,
    'Durable Object migrations',
  );

  // ═══ دمج ترجمات اللعبة في معاجم اللغات الثلاث ═════════════════════════════
  //
  // **هذا هو الموضع الوحيد الذي تعبر فيه نصوص الحزمة إلى التطبيق.** وقبله
  // تُفحص الحزمة (أعلاه) فلا يصل إلى هنا إلا ما له ترجمة كاملة في الثلاث.
  //
  // والدمج في كتلة موسومة `// GAME_IMPORT:STRINGS:<id>:<lang>` تُستبدل عند
  // إعادة الاستيراد. ولو كُتبت بلا وسم لصارت مفاتيح مكرّرة في خريطة `const`،
  // وذلك **خطأ ترجمة لا تحذير**: الملف لا يُصرَّف أصلاً.
  const dictionaryWrites = [];
  {
    const { translations } = validateStringsPayload(stringsPayload);
    for (const language of targetLanguages) {
      const relative = dictionaryPathFor(language);
      if (relative === null) continue;
      const file = path.join(projectRoot, relative);
      const current = await readText(file, relative);
      const merged = mergeGameStrings(current, {
        id,
        language,
        translations,
      });
      if (merged.text === current) {
        operations.push(
          `ترجمات ${language}: لا جديد — كل المفاتيح موجودة مسبقاً في ${relative}`,
        );
        continue;
      }
      dictionaryWrites.push([file, merged.text]);
      operations.push(
        `ترجمات ${language}: أُضيف ${merged.added.length} مفتاحاً إلى ${relative}` +
          (merged.replaced ? ' (استُبدلت كتلة اللعبة السابقة)' : '') +
          (merged.skipped.length
            ? ` · ${merged.skipped.length} مفتاحاً موجود مسبقاً فلم يُلمس`
            : ''),
      );
    }
  }

  // **وتُكتب ملفات التسجيل في التحديث أيضاً.**
  //
  // كان الشرط `arguments_.update ? [] : [...]` يُسقطها كلها، فينسخ الأمر
  // ملفات اللعبة الجديدة ويترك السجلات تصف القديمة. وأثره العملي: خطّاف
  // أُضيف إلى `room_actions.dart` في الحزمة المحدّثة لا يُربط في السجل،
  // فتُبنى اللعبة بلا الخطّاف وتفشل عند أول استخدام له — بلا خطأ بناء.
  const writes = [
    [flutterRegistryPath, updatedFlutterRegistry],
    [roomModelPath, updatedRoomModel],
    [gameDefinitionPath, updatedGameDefinition],
    [workerRegistryPath, updatedWorkerRegistry],
    [wranglerPath, updatedWrangler],
    ...(updatedPubspec === pubspec ? [] : [[pubspecPath, updatedPubspec]]),
    ...dictionaryWrites,
  ];
  const copyTargets = [
    path.join(flutterTargetRoot, 'game_panel.dart'),
    path.join(flutterTargetRoot, 'game_live_client.dart'),
    path.join(flutterTargetRoot, 'room_actions.dart'),
    path.join(workerTargetRoot, 'match.js'),
    path.join(workerTargetRoot, 'route.js'),
        path.join(docsTargetRoot, 'RULES.ar.md'),
    path.join(docsTargetRoot, 'RULES_TRACEABILITY.md'),
    path.join(docsTargetRoot, 'OPEN_QUESTIONS.md'),
    ...audioSources.map((audio) => path.join(audioTargetRoot, audio.relative)),

        ...flutterTestFiles.map((file) => path.join(testTargetRoot, packageChildPath(packageDirectory, file, 'tests'))),
    ...workerTestFiles.map((file) => path.join(workerTestTargetRoot, packageChildPath(packageDirectory, file, 'tests'))),

  ];
  const existingCopyTargets = [];
  for (const target of copyTargets) {
    if (await isReadable(target)) existingCopyTargets.push(target);
  }
  await createBackup(
    [...writes.map(([file]) => file), ...existingCopyTargets],
    arguments_.dryRun,
    operations,
  );
  const copyOptions = { overwrite: arguments_.update };
  await copyFileSafely(flutterPanel, path.join(flutterTargetRoot, 'game_panel.dart'), arguments_.dryRun, operations, copyOptions);
  await writePackageFileSafely(flutterClient, clientText, rawClientText, path.join(flutterTargetRoot, 'game_live_client.dart'), arguments_.dryRun, operations, copyOptions);
  await writePackageFileSafely(roomActions, roomActionsText, rawRoomActionsText, path.join(flutterTargetRoot, 'room_actions.dart'), arguments_.dryRun, operations, copyOptions);
  await writePackageFileSafely(workerMatch, matchText, rawMatchText, path.join(workerTargetRoot, 'match.js'), arguments_.dryRun, operations, copyOptions);
  await copyFileSafely(workerRoute, path.join(workerTargetRoot, 'route.js'), arguments_.dryRun, operations, copyOptions);
    await copyFileSafely(rules, path.join(docsTargetRoot, 'RULES.ar.md'), arguments_.dryRun, operations, copyOptions);
  await writePackageFileSafely(traceabilityFile, traceabilityText, rawTraceabilityText, path.join(docsTargetRoot, 'RULES_TRACEABILITY.md'), arguments_.dryRun, operations, copyOptions);
  await copyFileSafely(openQuestionsFile, path.join(docsTargetRoot, 'OPEN_QUESTIONS.md'), arguments_.dryRun, operations, copyOptions);
  for (const audio of audioSources) {
    await copyFileSafely(audio.path, path.join(audioTargetRoot, audio.relative), arguments_.dryRun, operations, copyOptions);
  }

    for (const test of flutterTestFiles) {
    await copyFileSafely(test, path.join(testTargetRoot, packageChildPath(packageDirectory, test, 'tests')), arguments_.dryRun, operations, copyOptions);
  }
  for (const test of workerTestFiles) {
    await copyFileSafely(test, path.join(workerTestTargetRoot, packageChildPath(packageDirectory, test, 'tests')), arguments_.dryRun, operations, copyOptions);
  }

  for (const [file, content] of writes) {
    operations.push(`${arguments_.dryRun ? 'سيحدّث' : 'تحديث'}: ${path.relative(projectRoot, file)}`);
    if (!arguments_.dryRun) await writeFile(file, content, 'utf8');
  }
  const checklist = [
    `# قائمة تحقق ما قبل نشر لعبة ${id}`,
    '',
    '- [ ] راجعت تقرير بوابة الجودة وgame-protocol.json.',
    '- [ ] نجح flutter analyze.',
    '- [ ] نجح flutter test.',
    '- [ ] نجح npm run test:goalball-bots.',
    '- [ ] نجح npm run test:ninety-nine.',
    '- [ ] نجح npm run test:imported-games.',
    '- [ ] اختبرت حسابين مختلفين على هاتفين.',
    '- [ ] اختبرت TalkBack وكل العناصر التفاعلية مسماة.',
    '- [ ] اختبرت حركة قانونية وحركة مرفوضة والدور ونهاية الجولة.',
    '- [ ] اختبرت فقد الاتصال والعودة.',
    // **بـ`--config` صراحةً.** يوجد `wrangler.jsonc` في جذر المشروع، وwrangler
    // يقدّمه على إعداد العامل، فـ`npx wrangler deploy` وحدها تنشر عاملاً آخر
    // وتقول «نجح» — فلا تصل تعديلات الخادم ولا يظهر خطأ. و`npm run deploy`
    // داخل مجلد العامل يمرّر الإعداد الصريح.
    '- [ ] نفذت النشر يدوياً من مجلد العامل بعد كل ما سبق: `cd agora_token_worker && npm run deploy` (أو `npx wrangler deploy --config wrangler.toml`).',
    '',
    'فحوص بشرية مطلوبة لهذه اللعبة:',
    ...specification.qualityGate.requiredManualChecks.map((item) => `- [ ] ${item}`),
    '',
  ].join('\n');
  const receipt = {
    id,
    mode: arguments_.update ? 'update' : 'new_import',
    roomType: specification.roomType,
    workerRoute: specification.worker.routePrefix,
    workerBinding: specification.worker.binding,
    workerClass: specification.worker.className,
    importedAt: new Date().toISOString(),
    qualityGate: qualityReport,
    nextSteps: [
      'dart format lib/src/features/games/imported',
      'flutter analyze',
      'flutter test',
      'cd agora_token_worker && npm run test:imported-games',
      'أكمل قائمة check_before_deploy.ar.md ثم راجع التغييرات وانفذ npx wrangler deploy يدوياً.',
    ],
  };
  if (!arguments_.dryRun) {
    const receiptPath = path.join(docsTargetRoot, 'import_receipt.json');
    await mkdir(docsTargetRoot, { recursive: true });
    await writeFile(receiptPath, `${JSON.stringify(receipt, null, 2)}\n`, 'utf8');
    await writeFile(path.join(docsTargetRoot, 'quality_gate_report.json'), `${JSON.stringify(qualityReport, null, 2)}\n`, 'utf8');
    await writeFile(path.join(docsTargetRoot, 'check_before_deploy.ar.md'), `${checklist}\n`, 'utf8');
    operations.push(`تقرير الجودة: ${path.relative(projectRoot, path.join(docsTargetRoot, 'quality_gate_report.json'))}`);
    operations.push(`قائمة ما قبل النشر: ${path.relative(projectRoot, path.join(docsTargetRoot, 'check_before_deploy.ar.md'))}`);
    operations.push(`إيصال الاستيراد: ${path.relative(projectRoot, receiptPath)}`);
  }

  console.log(`\n${arguments_.dryRun ? 'معاينة آمنة' : arguments_.update ? 'تم التحديث الآمن' : 'تم الاستيراد'} للعبة: ${id}`);
  for (const operation of operations) console.log(`- ${operation}`);
  console.log('\nلا يوجد نشر تلقائي. راجع تقرير الجودة والاختبارات وقائمة ما قبل النشر قبل نشر Worker أو بناء إصدار جديد.');
}

main().catch((error) => {
  console.error(`\nأوقف المولّد العملية: ${error.message}`);
  process.exitCode = 1;
});

function stripComments(source) {
  return source
    .replace(/\/\*[\s\S]*?\*\//g, '')
    .replace(/^\s*\/\/.*$/gm, '')
    .replace(/^\s*#.*$/gm, '');
}
