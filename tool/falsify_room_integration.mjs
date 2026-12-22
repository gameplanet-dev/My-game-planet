/**
 * تكذيب حرّاس عقد تكامل الألعاب المستوردة.
 *
 * **ولماذا التكذيب لا التشغيل وحده؟** لأن الحارس الذي لا يُسقَط لا يحرس: قد
 * يكون معطّلاً أو أعمى أو مطابقاً لنصّ لم يعد موجوداً، فيمرّ أخضر أبداً. وكل
 * طفرة هنا **يجب** أن تُسقط الفحص الصحيح، والأصل النظيف **يجب** ألا يُبلَّغ عنه.
 *
 * وثلاثة أعطال حقيقية كشفها هذا الملف في الحارس نفسه:
 *  1. استخراج جسم الدالة كان يتوقّف عند `\n}` في قائمة معاملات متعدّدة الأسطر،
 *     ففحص `UnimplementedError` لا يُطلق أبداً.
 *  2. الخطّافات الاختيارية مكتوبة داخل `wire('name', \`...\`)` فلا تبدأ السطر،
 *     ففاتت فحص المسافة البادئة — وكان الحارس أعمى عن ثلاثة عشر خطّافاً.
 *  3. الحارس كان يطالب اسم دالة اللعبة بأن يساوي مفتاح التسجيل، وهما مختلفان
 *     بحكم التصميم في ثلاثة مواضع ⇒ بلاغ كاذب عن مشروع سليم.
 *
 * التشغيل: `node tool/falsify_room_integration.mjs`
 */
import {
  existsSync,
  mkdirSync,
  mkdtempSync,
  readFileSync,
  rmSync,
  writeFileSync,
} from 'node:fs';
import { readFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const projectRoot = path.resolve(
  path.dirname(fileURLToPath(import.meta.url)),
  '..',
);

import {
  announcementCoverageProblems,
  auditContractWiring,
  auditPromptContract,
  auditSharedRoom,
  clientShapeProblems,
  connectionReentrancyProblems,
  currentUserIdentityProblems,
  importedGameIdentifiers,
  inertCommandHookProblems,
  missingGameHooks,
  roomCommandErrorCodes,
} from './game_import/room_integration.mjs';
import {
  ensureImportedGameAudioAssetDirectory,
  hasImportedGameAudioAssetDirectory,
} from './game_import/pubspec_assets.mjs';
import {
  auditPackageStrings,
  mergeGameStrings,
  scanUntranslatedArabic,
  validateStringsPayload,
} from './game_import/strings_contract.mjs';
import {
  correctDeployCommand,
  shadowingConfigs,
  workerDeployProblems,
} from './game_import/worker_deploy.mjs';
import {
  audioWeightProblems,
  importedGameAudioBudgetBytes,
  losslessAudioFileLimitBytes,
} from './game_import/audio_weight.mjs';
import {
  audioReferencesIn,
  fallbackOf,
  missingAudioAssetProblems,
} from './game_import/audio_reference.mjs';
import {
  dartFilesUnder,
  projectDartSources,
  projectMissingAudioReferences,
  stripDartComments,
} from './check_audio_references.mjs';
import { isHostFile } from './game_import/host_surface.mjs';

// ملفات Dart في هذا المشروع CRLF وملفات JS بـLF. التطبيع هنا ضروري لأن
// الطفرات تُبنى بنصوص حرفية فيها `\n`، فتفشل المطابقة صامتةً على CRLF ويبدو
// الحارس معطّلاً وهو سليم — وهو بالضبط ما حدث أول مرة.
const read = async (path) =>
  (await readFile(path, 'utf8')).replaceAll('\r\n', '\n');

const importerText = await read('tool/import_game_package.mjs');
const registryText = await read(
  'lib/src/features/games/imported/imported_games_registry.dart',
);
const roomsFile = await read(
  'lib/src/features/rooms/presentation/rooms_screen.dart',
);

// المثال المرجعي: يُفحص في مكانه لأن كل كاتب لعبة جديدة ينسخه، فعيبه يتكاثر.
const fixtureRoot = 'tool/game_import/fixtures/quality-fixture/flutter';
const fixtureActions = await read(`${fixtureRoot}/room_actions.dart`);
const fixturePanel = await read(`${fixtureRoot}/game_panel.dart`);
const fixtureClient = await read(`${fixtureRoot}/game_live_client.dart`);

// اللعبة المستوردة الحقيقية: يُفحص ملفّها المُشحَن لا نسخة طبق الأصل، فلو
// عاد أحدهم إلى شكل الجمود في المشروع نفسه لسقط هذا الفحص فوراً.
const darkIslandClient = await read(
  'lib/src/features/games/imported/dark-island/game_live_client.dart',
);
const darkIslandActions = await read(
  'lib/src/features/games/imported/dark-island/room_actions.dart',
);
const darkIslandWorker = [
  await read('agora_token_worker/src/imported_games/dark-island/match.js'),
  await read('agora_token_worker/src/imported_games/dark-island/route.js'),
].join('\n');
const darkIslandSources = [
  darkIslandClient,
  await read('lib/src/features/games/imported/dark-island/game_panel.dart'),
];
const rpsActions = await read(
  'lib/src/features/games/imported/rock-paper-scissors/room_actions.dart',
);
const rpsWorker = [
  await read('agora_token_worker/src/imported_games/rock-paper-scissors/match.js'),
  await read('agora_token_worker/src/imported_games/rock-paper-scissors/route.js'),
].join('\n');
const rpsSources = [
  await read('lib/src/features/games/imported/rock-paper-scissors/game_live_client.dart'),
  await read('lib/src/features/games/imported/rock-paper-scissors/game_panel.dart'),
];

let pass = 0;
let fail = 0;

function check(label, problems, expectFired) {
  const fired = problems.length > 0;
  const ok = fired === expectFired;
  const first = problems.length === 0
    ? 'لا شيء'
    : typeof problems[0] === 'string'
      ? problems[0]
      : String(problems[0].text ?? problems[0].message ?? JSON.stringify(problems[0]));
  console.log(`${ok ? '✔' : '✘'} ${label}  ⇒ ${first.slice(0, 86)}`);
  if (ok) pass += 1;
  else fail += 1;
}

// **والانهيار ليس نتيجة.** هذا الملف شيفرة خطّية في المستوى الأعلى، فالاستثناء
// أثناء **بناء مدخلات فحص** (`missingAudioAssetProblems({...})` يُقيَّم قبل دخول
// `check`) يقتل العملية كلها: ما بعده لا يُشغَّل، ولا يُطبَع سطر النتيجة — فيُقرأ
// الخروج كأن شيئاً لم يحدث. وقد وقع هذا فعلاً: رميٌ من الحلّ أسقط ثلاثة فحوص
// وأخفى ستّة. فيُلتقط هنا ويُحسَب **سقوطاً** مع سطر النتيجة، فلا يمرّ صمت.
process.on('uncaughtException', (error) => {
  fail += 1;
  console.error(`\n✘ انهيار أثناء بناء مدخلات فحص: ${error?.message ?? error}`);
  console.error('  ⇒ الفحوص التالية له لم تُشغَّل. أصلح الرمي قبل قراءة أي نتيجة.');
  console.error(`\nنجحت ${pass} · سقطت ${fail}`);
  process.exitCode = 1;
});

const contract = (importer, registry) =>
  auditContractWiring({ importerText: importer, registryText: registry });

const rooms = (files, importedTypes, importedIds = []) =>
  auditSharedRoom({ roomsFiles: files, importedTypes, importedIds });

const probe = (text, path = 'probe.dart') => [{ path, text }];

// ══ خطّ الأساس ══════════════════════════════════════════════════════════════

check('الأصل سليم — توصيل العقد', contract(importerText, registryText), false);
check(
  'الأصل سليم — الغرفة المشتركة',
  rooms(probe(roomsFile, 'rooms_screen.dart'), ['rockPaperScissors']),
  false,
);
check(
  'الأصل سليم — غرفة بلا أي لعبة مستوردة',
  rooms(probe(roomsFile, 'rooms_screen.dart'), []),
  false,
);

// ══ طفرات عقد التسجيل ═══════════════════════════════════════════════════════

check(
  'المستورد يكتب مفتاحاً لا معامل له في العقد',
  contract(
    importerText.replace(
      '      supportsBots: ',
      '      bogusHook: 1,\n      supportsBots: ',
    ),
    registryText,
  ),
  true,
);

check(
  'معامل واجب في العقد لا يكتبه المستورد',
  contract(
    importerText.replace('      supportsTeams: ', '      '),
    registryText,
  ),
  true,
);

check(
  'خطّاف إلزامي غير موصول في التسجيل',
  contract(
    importerText.replace(
      '      activePlayerIds: ({required room}) =>\n' +
        '          ${dartModuleAlias}_actions.activePlayerIds(room: room),\n',
      '',
    ),
    registryText,
  ),
  true,
);

check(
  'wire يستدعي دالة غير التي أُعلنها',
  contract(
    importerText.replace(
      '      roomIcon: () => ${alias}.roomIcon(),',
      '      roomIcon: () => ${alias}.someOtherThing(),',
    ),
    registryText,
  ),
  true,
);

check(
  'wire لا يكتب مفتاحاً في بداية القالب',
  contract(
    importerText.replace(
      '      roomIcon: () => ${alias}.roomIcon(),',
      '      notAKey at all ${alias}.roomIcon(),',
    ),
    registryText,
  ),
  true,
);

check(
  'اللعبة المرجعية ناقصة خطّافاً',
  contract(
    importerText,
    registryText.replace(
      '      roomIcon: () => rock_paper_scissors_module_actions.roomIcon(),\n',
      '',
    ),
  ),
  true,
);

check(
  'اللعبة المرجعية ناقصة معاملاً واجباً',
  contract(
    importerText,
    registryText.replace(
      '      panelBuilder: ({required room, required currentUserId}) =>',
      '      ',
    ),
  ),
  true,
);

check(
  'العقد يفقد باني التسجيل كلياً — الفحص يعلن نفسه معطّلاً',
  contract(
    importerText,
    registryText.replace('const ImportedGameRegistration({', 'const SomethingElse({'),
  ),
  true,
);

// ══ طفرات الغرفة المشتركة ═══════════════════════════════════════════════════

check(
  'الغرفة المشتركة تذكر نوع لعبة مستوردة',
  rooms(
    probe(`${roomsFile}\nfinal probe = RoomTableType.rockPaperScissors;\n`, 'rooms_screen.dart'),
    ['rockPaperScissors'],
  ),
  true,
);

check(
  'تبديل على نوع الطاولة بلا حالة احتياطية',
  rooms(
    probe(
      'IconData f(RoomTableType t) => switch (t) {\n' +
        '  RoomTableType.voiceTable => Icons.a,\n' +
        '  RoomTableType.goalball => Icons.b,\n' +
        '  RoomTableType.ninetyNine => Icons.c,\n' +
        '};\n',
    ),
    [],
  ),
  true,
);

check(
  'استيراد وحدة لعبة مستوردة مباشرةً',
  rooms(
    probe(
      "import '../../games/imported/rock-paper-scissors/game_live_client.dart';\n",
    ),
    [],
  ),
  true,
);

// ── الفحص الرابع: اسم اللعبة **نصًّا** لا نوعاً ──────────────────────────────
// وهذا هو العمى الذي كشفه التدقيق على المشروع نفسه: الغرفة كانت تقارن بنصّ
// `'rockPaperScissors'`، والفحص الأول يبحث عن `RoomTableType.` وحده فأبلغ
// «سليم». والطفرة هنا تُمرّر الاسم بالشكلين لأن الخادم يرسل المعرّف النصّي
// بينما الـenum يستعمل نوعه — وكلاهما يجب أن يُكشف.

check(
  'الغرفة تذكر نوع اللعبة نصًّا (اسم الـenum)',
  rooms(
    probe("final t = dir.room?.type == 'rockPaperScissors';\n"),
    ['rockPaperScissors'],
    ['rock-paper-scissors'],
  ),
  true,
);

check(
  'الغرفة تذكر معرّف اللعبة نصًّا (شكل المسار)',
  rooms(
    probe("final t = dir.room?.type == 'rock-paper-scissors';\n"),
    ['rockPaperScissors'],
    ['rock-paper-scissors'],
  ),
  true,
);

check(
  'الغرفة تفرّع على اسم اللعبة في switch نصّي',
  rooms(
    probe(
      "return switch (type) {\n" +
        "  'rockPaperScissors' || 'rock-paper-scissors' => strings.text('في اللعبة'),\n" +
        "  _ => strings.text('في غرفة عامة'),\n" +
        '};\n',
    ),
    ['rockPaperScissors'],
    ['rock-paper-scissors'],
  ),
  true,
);

// ── الفحص الخامس: تبديل **وله** حالة احتياطية ───────────────────────────────
// أخطر من «بلا حالة احتياطية»: الأول يكسر البناء فيُرى، وهذا ينجح ويسقط
// اللعبة المستوردة في الاحتياطي فتُوصف بغير اسمها. والطفرات هنا بالترتيب:
// العلّة كما وقعت · العلّة بصيغة `_ =>` لا `default:` · التبديل المشروع
// (المبرَّأ بوجود السجلّ) · ملف بلا تبديل إطلاقاً.

check(
  'تبديل على نوع الطاولة بحالة احتياطية — العلّة كما وقعت في شاشة المتصلين',
  rooms(
    probe(
      'String roomLabel(RoomTableType t) {\n' +
        '  switch (t) {\n' +
        "    case RoomTableType.chatRoom:\n      return 'غرفة دردشة';\n" +
        "    case RoomTableType.goalball:\n      return 'غرفة كرة الهدف';\n" +
        "    case RoomTableType.ninetyNine:\n      return 'غرفة ٩٩';\n" +
        "    case RoomTableType.private:\n      return 'غرفة خاصة';\n" +
        "    default:\n      return 'غرفة';\n" +
        '  }\n' +
        '}\n',
      'online_users_screen.dart',
    ),
    ['rockPaperScissors', 'darkIsland'],
    ['rock-paper-scissors', 'dark-island'],
  ),
  true,
);

check(
  'تبديل على نوع الطاولة بحالة احتياطية `_ =>`',
  rooms(
    probe(
      'String roomLabel(RoomTableType t) => switch (t) {\n' +
        '  RoomTableType.voiceTable => strings.text(\'غرفة صوتية\'),\n' +
        '  _ => strings.text(\'غرفة\'),\n' +
        '};\n',
      'online_users_screen.dart',
    ),
    ['rockPaperScissors', 'darkIsland'],
  ),
  true,
);

check(
  'تبديل على نوع الطاولة **يسأل السجلّ** — مشروع ولا يجب أن يُبلَّغ',
  rooms(
    probe(
      "import 'imported_games_registry.dart';\n" +
        'String roomLabel(RoomTableType t) {\n' +
        '  final imported = ImportedGamesRegistry.tryResolve(t);\n' +
        '  if (imported != null) return imported.roomLabel;\n' +
        '  switch (t) {\n' +
        "    case RoomTableType.chatRoom:\n      return 'غرفة دردشة';\n" +
        "    default:\n      return 'غرفة';\n" +
        '  }\n' +
        '}\n',
      'room_table_screen.dart',
    ),
    ['rockPaperScissors', 'darkIsland'],
  ),
  false,
);

check(
  'ملف بلا تبديل على نوع الطاولة — لا يُبلَّغ',
  rooms(
    probe("final label = strings.text('غرفة');\n", 'online_users_screen.dart'),
    ['rockPaperScissors', 'darkIsland'],
  ),
  false,
);

// وهذه هي الشاشة التي وقعت فيها العلّة فعلاً، تُقرأ من المشروع لا من نصّ
// مصنوع: لو عاد أحدهم إلى التبديل اليدوي فيها لسقط هذا الفحص فوراً.
check(
  'شاشة المتصلين الآن في المشروع لا تفرّع على نوع الطاولة يدوياً',
  rooms(
    probe(
      await read('lib/src/features/users/presentation/online_users_screen.dart'),
      'online_users_screen.dart',
    ),
    ['rockPaperScissors', 'darkIsland'],
    ['rock-paper-scissors', 'dark-island'],
  ),
  false,
);

check(
  'وملف حالة الصديق (المصدر الواحد) لا يفرّع على نوع الطاولة يدوياً',
  rooms(
    probe(
      await read('lib/src/features/users/presentation/friend_room_status.dart'),
      'friend_room_status.dart',
    ),
    ['rockPaperScissors', 'darkIsland'],
    ['rock-paper-scissors', 'dark-island'],
  ),
  false,
);

// **ولماذا تمرّ الواجهة المضيفة كلّها لا ملفّين بأسمائهما؟** لأن الفحص الذي
// يعدّد ملفّين بالاسم هو نفسه العمى الذي ولّد العلّة: الشاشة الثالثة لم تكن في
// القائمة، فلم يفحصها أحد. و`check_game_import_readiness.mjs` يفعل الصواب
// (`readDartTree(libRoot)` + `isHostFile`)، فهنا يُعاد استخدام الحكم نفسه على
// الشجرة نفسها — فلا تنحرف قائمتان بعد اليوم.
check(
  'الواجهة المضيفة كلّها (lib/** عدا features/games) لا تفرّع على نوع الطاولة يدوياً',
  (() => {
    const hostFiles = dartFilesUnder(path.join(projectRoot, 'lib'))
      .map((file) => path.relative(projectRoot, file).split(path.sep).join('/'))
      .filter((relPath) => isHostFile(relPath))
      .map((relPath) => ({
        path: relPath,
        text: stripDartComments(readFileSync(relPath, 'utf8')),
      }));
    if (hostFiles.length < 100) {
      return [`قرأت ${hostFiles.length} ملفاً فقط — الحكم المشترك أو الشجرة تغيّرا`];
    }
    const importedTypes = importedGameIdentifiers(registryText).types;
    return rooms(hostFiles, [...importedTypes, 'rockPaperScissors', 'darkIsland']);
  })(),
  false,
);

check(
  'الأسماء تُقرأ من السجلّ لا تُكتب في الفحص',
  (() => {
    const ids = importedGameIdentifiers(registryText);
    const fired = ids.types.includes('rockPaperScissors') &&
      ids.ids.includes('rock-paper-scissors');
    return fired ? [] : ['لم يُستخرج الاسمان من السجلّ'];
  })(),
  false,
);

// ══ جمود الاتصال الذاتي — حارس جديد، فيُكذَّب صراحةً ═══════════════════════
//
// العطل الذي يحرسه **صامت تماماً**: لا خطأ بناء، ولا سطر في أي سجلّ، ولا شاشة
// خطأ. فقط `await` لا يعود — فلا `add_bot` ولا `start`، والواجهة على «جارٍ
// الاتصال» إلى الأبد. ولا يُكتشف بقراءة الكود، فيُثبَّت بحارس واختبار معاً.

// الشكل الذي كان في حزمة جزيرة الظلام فعلاً: `ensureConnected` تُنشئ الحارس
// ثم تنتظر `connect` التي تقرأ الحارس نفسه وتُعيده بلا أن تفتح مقبساً.
const deadlockShape = [
  'class GameLiveClient {',
  '  Completer<void>? _connecting;',
  '  bool get isConnected => _socket != null;',
  '',
  '  Future<void> ensureConnected({bool spectator = false}) async {',
  '    if (_closed || isConnected) return;',
  '    final pending = _connecting;',
  '    if (pending != null && !pending.isCompleted) return pending.future;',
  '    final completer = Completer<void>();',
  '    _connecting = completer;',
  '    try {',
  '      await connect(spectator: spectator);',
  '      if (!completer.isCompleted) completer.complete();',
  '    } finally {',
  '      _connecting = null;',
  '    }',
  '  }',
  '',
  '  Future<void> connect({bool spectator = false}) async {',
  '    if (_closed || isConnected) return;',
  '    if (_connecting != null && !_connecting!.isCompleted) {',
  '      return _connecting!.future;',
  '    }',
  '  }',
  '}',
].join('\n');

// الشكل الصحيح: `ensureConnected` تفويض خالص، والحارس في `connect` وحدها.
const delegatedShape = [
  'class GameLiveClient {',
  '  Completer<void>? _connecting;',
  '  bool get isConnected => _socket != null;',
  '',
  '  Future<void> ensureConnected({bool spectator = false}) async {',
  '    if (_closed || isConnected) return;',
  '    await connect(spectator: spectator);',
  '  }',
  '',
  '  Future<void> connect({bool spectator = false}) async {',
  '    if (_closed || isConnected) return;',
  '    final pending = _connecting;',
  '    if (pending != null && !pending.isCompleted) return pending.future;',
  '    final completer = Completer<void>();',
  '    _connecting = completer;',
  '    try {',
  '      await _openConnection(spectator: spectator);',
  '      if (!completer.isCompleted) completer.complete();',
  '    } finally {',
  '      _connecting = null;',
  '    }',
  '  }',
  '}',
].join('\n');

check(
  'جمود ذاتي: ensureConnected تُنشئ الحارس ثم تنتظر connect',
  connectionReentrancyProblems({ client: deadlockShape }),
  true,
);

check(
  'الشكل الصحيح (تفويض خالص) لا يُبلَّغ عنه',
  connectionReentrancyProblems({ client: delegatedShape }),
  false,
);

check(
  'عميل المثال المرجعي سليم من الجمود',
  connectionReentrancyProblems({ client: fixtureClient }),
  false,
);

check(
  'عميل جزيرة الظلام المستورد سليم من الجمود',
  connectionReentrancyProblems({ client: darkIslandClient }),
  false,
);

check(
  'الحارس موصول في clientShapeProblems لا معزولاً',
  clientShapeProblems({ panel: fixturePanel, client: deadlockShape }),
  true,
);

// ══ هوية المستخدم الحالي ═══════════════════════════════════════════════════
//
// خطّافات الغرفة تُنادى بـ`Room` وحده، فيأخذ كاتب اللعبة `room.ownerId` هويةً
// — وهي صحيحة للمالك وحده. والخادم يرفض `join` بغير هوية الرمز، فلا ينضمّ
// أحد سوى المالك، ثم يفشل `start` لأن الخادم يطالب بكل من يعرفه.

// الشكل الذي كان في حزمة جزيرة الظلام فعلاً.
const ownerIdentityShape = [
  'String _currentUserId(Room room) {',
  '  final owner = room.ownerId;',
  '  if (owner.isNotEmpty) return owner;',
  "  return '';",
  '}',
  '',
  'Future<void> ensureConnection({required Room room}) async {',
  '  await GameLiveClient.getForRoom(',
  '    room,',
  '    currentUserId: _currentUserId(room),',
  '  ).ensureConnected();',
  '}',
].join('\n');

// الشكل الصحيح: المصادقة أولاً، والمالك رجوعاً احتياطياً.
const authIdentityShape = [
  'String _currentUserId(Room room) {',
  '  String? authenticated;',
  '  try {',
  '    authenticated = FirebaseAuth.instance.currentUser?.uid;',
  '  } catch (_) {',
  '    authenticated = null;',
  '  }',
  '  if (authenticated != null && authenticated.isNotEmpty) return authenticated;',
  '  return room.ownerId;',
  '}',
].join('\n');

check(
  'هوية: دالة currentUser تُعيد room.ownerId بلا سؤال المصادقة',
  currentUserIdentityProblems({ roomActions: ownerIdentityShape }),
  true,
);

check(
  'هوية: الشكل الصحيح (المصادقة أولاً) لا يُبلَّغ عنه',
  currentUserIdentityProblems({ roomActions: authIdentityShape }),
  false,
);

check(
  'هوية: إنشاء العميل بـcurrentUserId: room.ownerId صراحةً',
  currentUserIdentityProblems({
    roomActions:
      'final c = GameLiveClient.getForRoom(room, currentUserId: room.ownerId);',
  }),
  true,
);

check(
  'هوية: room_actions المثال المرجعي سليم',
  currentUserIdentityProblems({ roomActions: fixtureActions }),
  false,
);

check(
  'هوية: room_actions جزيرة الظلام المستورد سليم',
  currentUserIdentityProblems({ roomActions: darkIslandActions }),
  false,
);

// ══ المثال المرجعي ═════════════════════════════════════════════════════════

const fixture = (actions, panel, client) => [
  ...missingGameHooks(actions, { botsEnabled: false }),
  ...clientShapeProblems({ panel, client }),
];

check(
  'المثال المرجعي سليم — لا يُبلَّغ عنه',
  fixture(fixtureActions, fixturePanel, fixtureClient),
  false,
);

check(
  'المثال المرجعي ناقص خطّافاً',
  fixture(
    fixtureActions.replace('Future<void> ensureConnection(', '// Future<void> ensureConnection('),
    fixturePanel,
    fixtureClient,
  ),
  true,
);

check(
  'لوحة المثال تُنشئ عميلاً خاصاً بها',
  fixture(
    fixtureActions,
    fixturePanel.replace(
      'GameLiveClient.getForRoom(widget.room)',
      'GameLiveClient(room: widget.room)',
    ),
    fixtureClient,
  ),
  true,
);

check(
  'لوحة المثال تُغلق العميل بنفسها',
  fixture(
    fixtureActions,
    fixturePanel.replace(
      '_eventSubscription.cancel();',
      '_eventSubscription.cancel();\n    _client.dispose();',
    ),
    fixtureClient,
  ),
  true,
);

check(
  'عميل المثال بلا getForRoom',
  fixture(
    fixtureActions,
    fixturePanel,
    fixtureClient.replace('static GameLiveClient getForRoom(', 'static GameLiveClient forRoom('),
  ),
  true,
);

check(
  'عميل المثال بلا gameStatus — خطّاف liveStatus يقرؤه',
  fixture(
    fixtureActions,
    fixturePanel,
    fixtureClient.replace("String get gameStatus =>", 'String get status =>'),
  ),
  true,
);

check(
  'لوحة تستعمل StreamSubscription بلا dart:async',
  fixture(
    fixtureActions,
    fixturePanel.replace("import 'dart:async';\n", ''),
    fixtureClient,
  ),
  true,
);

// ══ تسجيل أصول صوت اللعبة ═══════════════════════════════════════════════════
//
// العطل الذي يحرسه هذا القسم **صامت تمامًا**: Flutter لا يُدرج مجلدات فرعية عند
// تسجيل مجلد أصول، فسطر `- assets/audio/games/` يحزم `.gitkeep` وحده. والمستورد
// كان يسجّله ويظنّ الأصوات محزومة — والأصوات على القرص، والمعاينة تذكرها، ولا
// شيء يشكو حتى تُشغّل اللعبة صوتها فيفشل تحميل الأصل.
//
// فالفحص الحاسم هنا ليس «هل أُضيف سطر؟» بل **«هل يُعدّ المجلد مسجّلًا وهو ليس
// كذلك؟»** — أي أن السلوك القديم يجب أن يسقط أمام الفحص الجديد.

const pubspecParentOnly = [
  'flutter:',
  '  uses-material-design: true',
  '  assets:',
  '    - assets/audio/system/',
  '    - assets/audio/games/',
  '    - assets/images/',
  '',
].join('\n');

const pubspecBare = ['flutter:', '  assets:', '    - assets/images/', ''].join('\n');

const audioRegistered = (pubspec, id) =>
  hasImportedGameAudioAssetDirectory(pubspec, id)
    ? []
    : [`لم يُسجَّل assets/audio/games/${id}/`];

check(
  'الأب وحده لا يكفي — يُضاف مجلد اللعبة',
  audioRegistered(ensureImportedGameAudioAssetDirectory(pubspecParentOnly, 'domino'), 'domino'),
  false,
);

check(
  'pubspec بلا أي سجل — يُضاف الأب ومجلد اللعبة',
  audioRegistered(ensureImportedGameAudioAssetDirectory(pubspecBare, 'domino'), 'domino'),
  false,
);

check(
  'التشغيل مرتين لا يُكرّر السطر',
  (() => {
    const once = ensureImportedGameAudioAssetDirectory(pubspecParentOnly, 'domino');
    const twice = ensureImportedGameAudioAssetDirectory(once, 'domino');
    if (once !== twice) return ['السطر تكرّر عند التشغيل الثاني'];
    const count = twice
      .split('\n')
      .filter((line) => line.trim() === '- assets/audio/games/domino/').length;
    return count === 1 ? [] : [`عدد أسطر مجلد اللعبة = ${count}`];
  })(),
  false,
);

check(
  'بلا معرّف ⇒ يرفض بدل أن يعيد العطل صامتًا',
  (() => {
    try {
      ensureImportedGameAudioAssetDirectory(pubspecParentOnly);
      return ['قبل الطلب بلا معرّف ولم يشتكِ'];
    } catch {
      return [];
    }
  })(),
  false,
);

check(
  'السلوك القديم (الأب وحده) يسقط أمام الفحص الجديد',
  hasImportedGameAudioAssetDirectory(pubspecParentOnly, 'domino')
    ? ['كشف كاذب: عُدّ مجلد اللعبة مسجّلًا وهو ليس كذلك']
    : [],
  false,
);

check(
  'CRLF محفوظ كما كان',
  (() => {
    const crlf = 'flutter:\r\n  assets:\r\n    - assets/images/\r\n';
    const out = ensureImportedGameAudioAssetDirectory(crlf, 'domino');
    if (!out.includes('\r\n')) return ['حُوّلت نهايات الأسطر'];
    if (/(?<!\r)\n/.test(out)) return ['خلط بين CRLF وLF'];
    return [];
  })(),
  false,
);

check(
  'pubspec الحقيقي يسجّل مجلد اللعبة المرجعية',
  audioRegistered(await read('pubspec.yaml'), 'rock-paper-scissors'),
  false,
);

// وهذا العطل ظهر عند أول استيراد فعلي: السطر الجديد دخل **بعد** السطر الفارغ
// الذي يلي الكتلة، فانفصل عن قائمته وصار ملاصقًا لكتلة التعليقات. وYAML يقبله
// لكنه هشّ: أي مفتاح أو تعليق يُضاف في الفراغ يقطع القائمة صامتًا.
check(
  'الإدراج بعد آخر سطر أصل لا بعد الفراغ',
  (() => {
    const withGap = [
      'flutter:',
      '  assets:',
      '    - assets/audio/system/',
      '    - assets/images/',
      '',
      '  # An image asset can refer to one or more resolution-specific variants.',
      '',
    ].join('\n');
    const out = ensureImportedGameAudioAssetDirectory(withGap, 'domino').split('\n');
    const entryIndex = out.findIndex((l) => l.trim() === '- assets/audio/games/domino/');
    if (entryIndex < 0) return ['لم يُضف سطر اللعبة'];
    // الخاصية المقصودة: **لا فراغ قبله** — أي أنه ملتصق بقائمته لا معلَّق بعد
    // الفراغ ملاصقًا لكتلة التعليقات.
    const before = out[entryIndex - 1];
    if (!before.startsWith('    - ')) {
      return [`السطر الذي قبله ليس أصلاً: ${JSON.stringify(before)}`];
    }
    return [];
  })(),
  false,
);

// ══ ضوابط سلبية: ما يجب ألا يُبلَّغ عنه ══════════════════════════════════════

// **هذا الضابط انقلب.** كان يقول «تبديل فيه حالة احتياطية لا يُبلَّغ عنه»، وكان
// صحيحاً ما دام الفحص الوحيد هو «التبديل الذي يكسر البناء». ثم ظهرت العلّة
// الحقيقية: التبديل الاحتياطي في `online_users_screen.dart` **نجح بناؤه** ووصف
// صديقاً في «جزيرة الظلام» بـ«غرفة دردشة». أي أن الضابط القديم كان يُثبّت العمى
// لا السلامة — فصارت الحالة نفسها **إيجابية تُبلَّغ** (انظر الفحص الخامس أعلاه).
//
// والفرق تشخيصي: التبديل على الألعاب **المدمجة** وله `_` لم يعد مقبولاً في ملف
// مضيف، لأن اللعبة القادمة ستسقط فيه. فما يجب ألا يُبلَّغ عنه اليوم هو الملف
// الذي **يسأل السجلّ**، أو الملف الذي لا تبديل فيه أصلاً.
check(
  'تبديل على نوع الطاولة بلا ذكر أي لعبة مستوردة — ما زال يُبلَّغ (الاحتياطي نفسه خطر)',
  rooms(
    probe(
      'IconData f(RoomTableType t) => switch (t) {\n' +
        '  RoomTableType.voiceTable => Icons.a,\n' +
        '  _ => Icons.z,\n' +
        '};\n',
    ),
    [],
  ),
  true,
);

check(
  'استيراد وحدة لعبة مدمجة (كرة الهدف) — مسموح',
  rooms(probe("import '../../games/goalball/game_live_client.dart';\n"), []),
  false,
);

check(
  'ذكر اسم لعبة مدمجة نصًّا — مسموح (ليست مستوردة)',
  rooms(
    probe("final t = dir.room?.type == 'goalball' || dir.room?.type == 'ninetyNine';\n"),
    ['rockPaperScissors'],
    ['rock-paper-scissors'],
  ),
  false,
);

check(
  'اسم اللعبة في تعليق — لا يُبلَّغ عنه',
  rooms(
    probe("// 'rockPaperScissors' كان هنا ثم حُذف\nfinal x = 1;\n"),
    ['rockPaperScissors'],
    ['rock-paper-scissors'],
  ),
  false,
);

check(
  'اسم لعبة لا يشبه اسماً مسجّلاً — لا يُبلَّغ عنه',
  rooms(
    probe("final s = 'rockPaperScissorsAndMore';\n"),
    ['rockPaperScissors'],
    ['rock-paper-scissors'],
  ),
  false,
);

check(
  'قائمة الأسماء فارغة (لا لعبة مستوردة) — لا يُبلَّغ عن أيّ نصّ',
  rooms(
    probe("final s = 'rockPaperScissors';\n"),
    [],
    [],
  ),
  false,
);

// ══ ترجمات نصوص اللعبة ══════════════════════════════════════════════════════
//
// العطل الذي تحرسه هذه المجموعة **صامت بالكامل**: نصّ عربي في كود اللعبة يُعرض
// للاعب الإنجليزي عربياً، ولا يفشل شيء — لا بناء ولا تحليل ولا اختبار. ولا
// يُكتشف إلا ببلاغ من مستخدم لا يقرأ العربية.

const goodPayload = {
  'ابدأ اللعبة': { en: 'Start game', fr: 'Démarrer', es: 'Empezar' },
  'دورك الآن': { en: 'Your turn', fr: 'À vous', es: 'Tu turno' },
};

check(
  'ملف ترجمات سليم — لا يُبلَّغ عنه',
  validateStringsPayload(goodPayload).problems,
  false,
);

check(
  'ترجمة لغة ناقصة',
  validateStringsPayload({
    'ابدأ اللعبة': { en: 'Start game', fr: 'Démarrer' },
  }).problems,
  true,
);

check(
  'ترجمة فارغة (مسافات فقط)',
  validateStringsPayload({
    'ابدأ اللعبة': { en: '   ', fr: 'Démarrer', es: 'Empezar' },
  }).problems,
  true,
);

check(
  'مفتاح بلا حرف عربي',
  validateStringsPayload({
    'start-game': { en: 'Start', fr: 'Démarrer', es: 'Empezar' },
  }).problems,
  true,
);

check(
  'ملف ترجمات فارغ',
  validateStringsPayload({}).problems,
  true,
);

// ── الدمج: الشكل الحقيقي للمعجم — `const english = {` بلا نوع معلَن،
// وإغلاق مُزاح (`  };`) كما في englishDialogs، وعدّة خرائط في الملف نفسه ──

const dictionaryStub = [
  'const english = {',
  "  'مرحباً': 'Welcome',",
  '  };',
  '',
  'const englishV1 = {',
  "  'إضافة': 'Add',",
  '};',
  '',
].join('\n');

const mergePayload = new Map([
  ['ابدأ اللعبة', { en: 'Start game', fr: 'Démarrer', es: 'Empezar' }],
  ['مرحباً', { en: 'Should be skipped', fr: 'Ignoré', es: 'Ignorado' }],
]);

const merged = mergeGameStrings(dictionaryStub, {
  id: 'probegame',
  language: 'en',
  translations: mergePayload,
});

check(
  'الدمج: مفتاح موجود في المعجم يُتخطّى لا يُكرَّر',
  merged.skipped.length === 1 && merged.skipped[0] === 'مرحباً' ? [] : ['لم يُتخطَّ'],
  false,
);
check(
  'الدمج: المفتاح الجديد يُضاف',
  merged.added.length === 1 && merged.added[0] === 'ابدأ اللعبة' ? [] : ['لم يُضف'],
  false,
);
check(
  'الدمج: الإدراج داخل الخريطة (قبل الإغلاق)',
  merged.text.indexOf('ابدأ اللعبة') < merged.text.indexOf('};')
    ? []
    : ['دخل بعد الإغلاق'],
  false,
);
check(
  'الدمج: الإغلاق المُزاح `  };` لا يُفشل الإدراج',
  merged.text.includes("'مرحباً': 'Welcome',") ? [] : ['ضاع المفتاح الأصلي'],
  false,
);

const twice = mergeGameStrings(merged.text, {
  id: 'probegame',
  language: 'en',
  translations: mergePayload,
});

check(
  'إعادة الدمج: لا تُضاعف الكتلة',
  (twice.text.match(/GAME_IMPORT:STRINGS:probegame:en/g) ?? []).length === 2
    ? []
    : ['عدد العلامات غير متوقّع'],
  false,
);
check(
  'إعادة الدمج: مطابقة بايتاً (لا تضخّم في كل تشغيل)',
  twice.text === merged.text ? [] : ['المحتوى تغيّر'],
  false,
);

const changed = mergeGameStrings(merged.text, {
  id: 'probegame',
  language: 'en',
  translations: new Map([
    ['ابدأ اللعبة', { en: 'Play now', fr: 'Jouer', es: 'Jugar' }],
  ]),
});

check(
  'إعادة الدمج بترجمة معدَّلة: تستبدل الكتلة ولا تحذفها',
  changed.text.includes("'ابدأ اللعبة': 'Play now',") ? [] : ['الترجمة لم تُحدَّث'],
  false,
);
check(
  'إعادة الدمج بترجمة معدَّلة: لا تترك الكتلة القديمة',
  changed.text.includes("'ابدأ اللعبة': 'Start game',") ? ['بقيت القديمة'] : [],
  false,
);

// ── مسح النصوص العربية غير المترجَمة ──

check(
  'نصّ عربي عارٍ في كود اللعبة',
  scanUntranslatedArabic("final s = 'ابدأ اللعبة';\n"),
  true,
);
check(
  'نصّ عربي داخل .text() — مترجَم فلا يُبلَّغ عنه',
  scanUntranslatedArabic(
    "AppStrings.of(context).text('ابدأ اللعبة');\n",
  ),
  false,
);
check(
  'نصّ عربي في تعليق — لا يُبلَّغ عنه',
  scanUntranslatedArabic("// 'ابدأ اللعبة' أُضيفت لاحقاً\nfinal x = 1;\n"),
  false,
);
check(
  'نصّ عربي في سلسلة بلا عربية خارجياً (استيفاء متداخل)',
  scanUntranslatedArabic(
    "final s = 'الحالة: \${on ? 'جاهز' : 'منتظر'}';\n",
  ),
  true,
);
check(
  'نصّ موسوم بـi18n-key لا يُبلَّغ عنه',
  scanUntranslatedArabic(
    "// i18n-key: مفتاح ديناميكي\nfinal s = 'ابدأ اللعبة';\n",
  ),
  false,
);

// ── التدقيق المجمَّع على الحزمة ──

const packageDart = [
  { path: 'flutter/game_panel.dart', text: "final s = 'دورك الآن';\n" },
];

const audited = auditPackageStrings({
  dartFiles: packageDart,
  payload: goodPayload,
});
check('تدقيق الحزمة: النصّ المعروض له ترجمة — لا مشكلة', audited.problems, false);
check(
  'تدقيق الحزمة: الترجمة غير المستعملة تُذكر في الملاحظات',
  audited.notes,
  true,
);

check(
  'تدقيق الحزمة: نصّ معروض بلا ترجمة يُبلَّغ عنه',
  auditPackageStrings({
    dartFiles: [
      { path: 'flutter/game_panel.dart', text: "final s = 'نصّ بلا ترجمة';\n" },
    ],
    payload: goodPayload,
  }).problems,
  true,
);

check(
  'تدقيق الحزمة: نصّ داخل .text() لا يحتاج مدخلاً في الملف',
  auditPackageStrings({
    dartFiles: [
      {
        path: 'flutter/game_panel.dart',
        text: "AppStrings.of(context).text('نصّ مترجم من المعجم العام');\n",
      },
    ],
    payload: goodPayload,
  }).problems,
  false,
);

// ══ حارس المطالبة: يمنع تقادم `GAME_PACKAGE_PROMPT.md` عن العقد ═══════════════

const promptText = await read('tool/game_import/GAME_PACKAGE_PROMPT.md');
const importerSource = await read('tool/import_game_package.mjs');

check(
  'المطالبة الحقيقية تطابق العقد',
  auditPromptContract({ promptText, importerText: importerSource }),
  false,
);

check(
  'المطالبة لا تذكر خطّافاً إلزامياً',
  auditPromptContract({
    promptText: promptText.replaceAll('ensureConnection', 'X'),
    importerText: importerSource,
  }),
  true,
);

check(
  'المطالبة لا تذكر مفتاح تسجيل',
  auditPromptContract({
    promptText: promptText.replaceAll('announcementFor', 'X'),
    importerText: importerSource,
  }),
  true,
);

check(
  'المطالبة لا تذكر شرطاً من شكل العميل',
  auditPromptContract({
    promptText: promptText.replaceAll('botParticipant', 'X'),
    importerText: importerSource,
  }),
  true,
);

check(
  'المطالبة لا تذكر playerReplacement',
  auditPromptContract({
    promptText: promptText.replaceAll('playerReplacement', 'X'),
    importerText: importerSource,
  }),
  true,
);

check(
  'المطالبة لا تذكر flutter/strings.json',
  auditPromptContract({
    promptText: promptText.replaceAll('flutter/strings.json', 'X'),
    importerText: importerSource,
  }),
  true,
);

check(
  'المطالبة لا تذكر replace_player',
  auditPromptContract({
    promptText: promptText.replaceAll('replace_player', 'X'),
    importerText: importerSource,
  }),
  true,
);

check(
  'المطالبة لا تذكر test(',
  auditPromptContract({
    promptText: promptText.replaceAll('test(', 'X'),
    importerText: importerSource,
  }),
  true,
);

check(
  'جدول المطالبة يربط دالة بمفتاح خاطئ',
  auditPromptContract({
    promptText: promptText.replace(
      '| `ensureConnection` | `connect` |',
      '| `ensureConnection` | `kaboom` |',
    ),
    importerText: importerSource,
  }),
  true,
);

check(
  'المطالبة بلا جدول الخطّافات',
  auditPromptContract({
    promptText: promptText.replace('| دالة اللعبة | مفتاح التسجيل |', '| X | Y |'),
    importerText: importerSource,
  }),
  true,
);

check(
  'نصّ المطالبة فارغ — الفحص نفسه معطّل',
  auditPromptContract({ promptText: '', importerText: importerSource }),
  true,
);

// ══ تغطية رموز الأخطاء ═════════════════════════════════════════════════════
//
// العطل: الخادم يرسل رمزاً على أمر غرفة (إضافة بوت · طرد · حظر · بدء) والعميل
// لا يترجمه، فيضغط المالك الزرّ فلا يحدث شيء **ولا يُسمع سبب**. وهو نفس صنف
// «البوتات لا تُضاف» الذي أُبلغ عنه، فلا يجوز أن يعود عبر حزمة جديدة.

const coverage = ({ worker, client, clientSources = [] }) =>
  announcementCoverageProblems({ worker, client, clientSources });

check(
  'الأصل سليم — تغطية رموز الأخطاء في جزيرة الظلام',
  coverage({
    worker: darkIslandWorker,
    client: darkIslandActions,
    clientSources: darkIslandSources,
  }),
  false,
);
check(
  'الأصل سليم — تغطية رموز الأخطاء في حجر ورقة مقص',
  coverage({
    worker: rpsWorker,
    client: rpsActions,
    clientSources: rpsSources,
  }),
  false,
);
check(
  'رمز «لا يوجد بوت متاح» يُبلَع بلا نصّ',
  coverage({
    worker: darkIslandWorker,
    client: darkIslandActions.replace(
      "'no_available_bot' =>",
      "'zzz_removed' =>",
    ),
    clientSources: darkIslandSources,
  }),
  true,
);
check(
  'رمز «الحد الأقصى للاعبين» يُبلَع بلا نصّ',
  coverage({
    worker: darkIslandWorker,
    client: darkIslandActions.replace(
      "'maximum_players_reached' =>",
      "'zzz_removed' =>",
    ),
    clientSources: darkIslandSources,
  }),
  true,
);
check(
  'مفتاح ميت: يُترجَم رمز لا يرسله الخادم',
  coverage({
    worker: darkIslandWorker,
    client: darkIslandActions.replace(
      "    'room_full' =>",
      "    'match_full' => ImportedGameAnnouncement(\n      text: strings.text('x'),\n    ),\n    'room_full' =>",
    ),
    clientSources: darkIslandSources,
  }),
  true,
);
check(
  'رمز يُرمى من العميل لا يُعدّ مفتاحاً ميتاً',
  // `dark_island_auth_required` يرميه العميل نفسه (`StateError`) ولا يرسله
  // الخادم؛ فلو حُكم عليه من نصّ الخادم وحده لكان «ميتاً» وهو حيّ. والفحص
  // يسأل عن **محتوى البلاغ** لا عن وجوده، وإلا أثبت النتيجة للسبب الخطأ.
  coverage({
    worker: darkIslandWorker,
    client: darkIslandActions,
    clientSources: darkIslandSources,
  }).some((problem) => problem.includes('dark_island_auth_required'))
    ? ['حُكم على رمز ينتجه العميل بأنه مفتاح ميت']
    : [],
  false,
);
check(
  'استخراج الرمز من تعريف الدالة لا من موضع ندائها',
  // كان المستخرج يقع على `case "addBot": return this.addBot(...)` فيقرأ سطر
  // التوجيه ويقول «addBot بلا رموز» — ويمرّ العطل من الحارس.
  roomCommandErrorCodes(darkIslandWorker).has('maximum_players_reached')
    ? []
    : ['addBot لم يُقرأ: الرمز مفقود من الاستخراج'],
  false,
);
check(
  'استخراج الرمز من مقطع case في موجّه الرسائل',
  // حجر ورقة مقص لا تفصل الأوامر في دوال: كل المنطق في switch واحد.
  roomCommandErrorCodes(rpsWorker).has('only_owner_can_add_bot')
    ? []
    : ['مقطع case لم يُقرأ: الرمز مفقود من الاستخراج'],
  false,
);

// ══ الخطّاف الفارغ ══════════════════════════════════════════════════════════

const inertProbe = (body) =>
  `import 'x.dart';\n\nvoid pauseGame({required Room room}) ${body}\n`;

check(
  'الأصل سليم — لا خطّافات أوامر فارغة',
  inertCommandHookProblems({ roomActions: darkIslandActions }),
  false,
);
check(
  'pauseGame مسجَّلة وجسمها فارغ',
  inertCommandHookProblems({ roomActions: inertProbe('{}') }),
  true,
);
check(
  'pauseGame فارغة وقوس داخل المعاملات',
  // الانحدار الذي كشفه الفحص نفسه: قراءة «الجسم» من **أول** قوس تقرأ التوقيع
  // `{required Room room}` وتشهد لدالة فارغة تماماً بأنها غير فارغة.
  inertCommandHookProblems({
    roomActions: `import 'x.dart';\n\nvoid pauseGame({required Room room, bool force = false}) {}\n`,
  }),
  true,
);
check(
  'pauseGame فارغة وتعليق فقط',
  inertCommandHookProblems({ roomActions: inertProbe('{ /* لاحقاً */ }') }),
  true,
);
check(
  'pauseGame تنفّذ شيئاً فعلاً',
  inertCommandHookProblems({
    roomActions: inertProbe('{ _client(room).pauseGame(); }'),
  }),
  false,
);

// ══ تضارب إعداد النشر ═══════════════════════════════════════════════════════
//
// العطل المقيس: `npx wrangler deploy` من داخل agora_token_worker/ نشر
// `ame-lanet-source` (عامل الويب الثابت، إعدادُه في جذر المشروع) لا
// `gameplanet-agora-token` — وقال «نجح». وكل أمر wrangler آخر قرأ الإعداد نفسه،
// ومنه `wrangler secret list` الذي أعاد قائمة فارغة عن عامل اللعبة.
//
// **وعُولج السبب لا العَرَض:** أُعيدت تسمية `wrangler.jsonc` الجذري إلى
// `wrangler.web.jsonc` — اسم لا يعرفه wrangler فلا يراه. وبذلك صار
// `cd agora_token_worker && npx wrangler deploy` صحيحاً بذاته (مُتحقَّق بـ
// `--dry-run` بلا `--config`: ربط DARK_ISLAND_MATCH وكل ارتباطات العامل).
//
// فلم يبق للفحص الأول أن يقرأ المشروع الحقيقي — **وهذا أفضل**: كان يمرّ لأن
// صدفةً في المشروع إعدادٌ متضارب. الآن يُبنى التضارب في مجلد مؤقت، فيفحص
// الميكانيزم نفسه لا حالة المشروع.

const shadowFixture = mkdtempSync(path.join(tmpdir(), 'wrangler-shadow-'));
mkdirSync(path.join(shadowFixture, 'agora_token_worker'), { recursive: true });
writeFileSync(path.join(shadowFixture, 'wrangler.jsonc'), '{ "name": "web" }\n');
writeFileSync(
  path.join(shadowFixture, 'agora_token_worker', 'wrangler.toml'),
  'name = "game-worker"\n',
);
check(
  'تضارب إعداد wrangler في مسار أعلى يُكتشف',
  workerDeployProblems({
    projectRoot: shadowFixture,
    workerDirectory: path.join(shadowFixture, 'agora_token_worker'),
  }),
  true,
);
rmSync(shadowFixture, { recursive: true, force: true });

// **وحارسان على الأصل الحقيقي يمنعان عودة الفخّ صامتاً.** من يعيد تسمية
// `wrangler.web.jsonc` إلى `wrangler.jsonc` يُسقطهما، فيعود الفخّ معلوماً لا
// مخفياً. وهذا هو الفرق بين إصلاحٍ وتذكير.
check(
  'لا إعداد مُظلِّل فوق إعداد العامل في المشروع الحقيقي',
  shadowingConfigs({
    projectRoot,
    workerDirectory: path.join(projectRoot, 'agora_token_worker'),
  }),
  false,
);
check(
  'إعداد الويب باقٍ باسم لا يقرأه wrangler تلقائياً',
  existsSync(path.join(projectRoot, 'wrangler.web.jsonc')) &&
    !existsSync(path.join(projectRoot, 'wrangler.jsonc'))
    ? []
    : [
        'إعداد الويب عاد إلى اسم يقرأه wrangler تلقائياً — الفخّ عاد: ' +
          'أعِد تسميته إلى wrangler.web.jsonc',
      ],
  false,
);
check(
  'لا تضارب في مسار بلا إعداد',
  workerDeployProblems({
    projectRoot: tmpdir(),
    workerDirectory: tmpdir(),
  }),
  false,
);
check(
  'أمر النشر يمرّر الإعداد صراحةً',
  correctDeployCommand.includes('--config wrangler.toml')
    ? []
    : ['الأمر لا يمرّر --config فيبقى الترتيب الضمني يحكم'],
  false,
);

// ══ وزن الأصوات ═════════════════════════════════════════════════════════════
//
// العطل المقيس: حزمة «جزيرة الظلام» بـ156 MB أصوات `wav`، خمسة ملفات وحدها
// 76 MB (حلقات محيطة 24-bit/48kHz لمدّة 46–60 ثانية تُشغَّل على مستوى 0.2).
// ولم يشتكِ فحص واحد: بوابة الجودة تفحص **وجود** الأصول لا **وزنها**، والبناء
// ينجح، والاختبارات تنجح. فيظهر العطل عند رفع Play (حدّ تنزيل الوحدة الأساسية
// 200 MB) بعد أن صار الـAPK 248 MB — أي في أغلى موضع ممكن.

const audioFixture = mkdtempSync(path.join(tmpdir(), 'audio-weight-'));
const writeSized = (name, bytes) =>
  writeFileSync(path.join(audioFixture, name), Buffer.alloc(bytes));

writeSized('island_forest_east_loop.wav', losslessAudioFileLimitBytes + 1048576);
check(
  'ملف غير مضغوط يتجاوز الحدّ يُبلَّغ عنه',
  audioWeightProblems({ directory: audioFixture }),
  true,
);
// **ولا يكفي أن يُبلَّغ، بل أن يسمّي الملف.** فحصٌ يكتفي بوجود بلاغ يمرّ على
// بلاغٍ عن ملف آخر — وهو نفس الخطأ الذي سقط فيه فحص سابق في هذا الملف:
// أثبت النتيجة للسبب الخطأ.
check(
  'البلاغ يسمّي الملف الثقيل صراحةً',
  audioWeightProblems({ directory: audioFixture }).some((problem) =>
    problem.includes('island_forest_east_loop.wav'),
  )
    ? []
    : ['البلاغ لا يسمّي الملف الثقيل فلا يُنفَّذ'],
  false,
);

// **والمضغوط لا يُبلَّغ عنه ولو كان كبيراً.** الحارس يستهدف **عدم الضغط** لا
// الحجم وحده؛ وإلا لطارد ملفات mp3 مشروعة وصار ضجيجاً يُتجاهَل — والضجيج
// يُعطّل الحارس كله.
writeSized(
  'island_ocean_night_background.mp3',
  losslessAudioFileLimitBytes + 1048576,
);
check(
  'ملف مضغوط كبير لا يُبلَّغ عنه',
  audioWeightProblems({ directory: audioFixture }).some((problem) =>
    problem.includes('island_ocean_night_background.mp3'),
  )
    ? ['مضغوط كبير بُلِّغ عنه — الحارس يطارد الحجم لا عدم الضغط']
    : [],
  false,
);

// المجموع يُفحص بميزانية مصغّرة في مجلد مؤقت، فلا نبني 100 MB على القرص.
const budgetFixture = mkdtempSync(path.join(tmpdir(), 'audio-budget-'));
writeFileSync(path.join(budgetFixture, 'a.mp3'), Buffer.alloc(2 * 1024 * 1024));
writeFileSync(path.join(budgetFixture, 'b.mp3'), Buffer.alloc(2 * 1024 * 1024));
check(
  'المجموع فوق الميزانية يُبلَّغ عنه',
  audioWeightProblems({
    directory: budgetFixture,
    budgetBytes: 3 * 1024 * 1024,
  }),
  true,
);
check(
  'المجموع داخل الميزانية لا يُبلَّغ عنه',
  audioWeightProblems({
    directory: budgetFixture,
    budgetBytes: 5 * 1024 * 1024,
  }),
  false,
);
// **ومجلد فارغ تماماً.** ولا نستعمل `tmpdir()` نفسه: مجلد النظام المؤقت ليس
// فارغاً — فيه بقايا عمل حقيقية (رصدنا فيه `gp_goalball/ytwav/*.wav` بحجم
// 11.6 MB)، فيسقط الفحص على ملف ليس من الفحص. القاعدة: كل فحص يبني مدخلاته.
const emptyFixture = mkdtempSync(path.join(tmpdir(), 'audio-empty-'));
check(
  'مجلد بلا أصوات لا يُبلَّغ عنه',
  audioWeightProblems({ directory: emptyFixture }),
  false,
);

// **والميزانية الافتراضية يجب أن تكون دون حدّ Play**، وإلا صار الحارس أعمى
// عن العطل الذي وُلد من أجله: 156 MB «داخل الميزانية» وPlay يرفض.
check(
  'الميزانية الافتراضية دون حدّ Play (200 MB)',
  importedGameAudioBudgetBytes < 200 * 1024 * 1024
    ? []
    : ['الميزانية الافتراضية تبلغ حدّ Play فلا تحرس شيئاً'],
  false,
);

rmSync(audioFixture, { recursive: true, force: true });
rmSync(budgetFixture, { recursive: true, force: true });
rmSync(emptyFixture, { recursive: true, force: true });

// ══ مراجع الصوت ════════════════════════════════════════════════════════════
//
// العطل الذي وُلد منه هذا القسم (وأُصلح): `AppSound.memberMuted` و
// `AppSound.memberUnmuted` كانا يشيران إلى `member_muted.mp3` و
// `member_unmuted.mp3` ولا وجود لهما بأي امتداد — ولا في أي التزام منذ أول
// التزام. والفشل **كان صامتاً**: `catch (_) {}` يلتقطه، فيمرّ البناء والتحليل
// والاختبارات ولا يُكتشف النقص إلا بالسمع.
//
// **وحرّاس هذا القسم تُكذَّب على الحالتين معاً**: أن يُبلَّغ عمّا يجب أن يُبلَّغ
// عنه (وإلا فهو أعمى)، وأن **يُسكت عمّا لا يجب** — فالبلاغ الكاذب عن صوت يعمل
// فعلاً يُفقد الحارس ثقته ويُدفن بلاغه الصحيح بين الضجيج.

const referenceFixture = mkdtempSync(path.join(tmpdir(), 'audio-reference-'));
const fixtureAssets = path.join(referenceFixture, 'assets', 'audio', 'rooms');
mkdirSync(fixtureAssets, { recursive: true });
writeFileSync(path.join(fixtureAssets, 'present.mp3'), Buffer.alloc(16));
// ملف `wav` وحده، بلا `mp3` بجانبه — لإثبات مطابقة الامتداد البديل.
writeFileSync(path.join(fixtureAssets, 'only_wav.wav'), Buffer.alloc(16));

const refProblems = (text) =>
  missingAudioAssetProblems({
    sources: probe(text, 'probe.dart'),
    projectRoot: referenceFixture,
    assetDirectory: fixtureAssets,
  });

check(
  'مرجع كامل إلى ملف غير موجود يُبلَّغ عنه',
  refProblems("'assets/audio/rooms/absent.mp3'"),
  true,
);
check(
  'مرجع كامل إلى ملف موجود لا يُبلَّغ عنه',
  refProblems("'assets/audio/rooms/present.mp3'"),
  false,
);
// **وهذا هو الشرط الذي لو سقط لصار الحارس ضجيجاً**: التشغيل يجرّب الامتداد
// الآخر بنفس الاسم (`mp3` ↔ `wav`)، فصوت يعمل فعلاً يجب ألا يُبلَّغ عنه.
check(
  'مرجع mp3 يرضيه ملف wav قائم — مطابقةً لسلوك التشغيل',
  refProblems("'assets/audio/rooms/only_wav.mp3'"),
  false,
);
check(
  'مرجع wav يرضيه ملف mp3 قائم — في الاتجاه المعاكس',
  refProblems("'assets/audio/rooms/present.wav'"),
  false,
);
// `assetPath.endsWith('.mp3')` في `audio_feedback_service.dart` ليس مرجعاً بل
// منطق اختيار الامتداد البديل. ولو عُدّ مرجعاً لبُلِّغ عن ملف اسمه `.mp3`.
check(
  'امتداد مجرّد ليس مرجعاً صوتياً',
  refProblems("final isMp3 = path.endsWith('.mp3');"),
  false,
);
// مسار مبنيّ من متغيّر لا يمكن الحكم عليه ساكناً، والإبلاغ عنه بلاغ كاذب.
check(
  'مسار فيه متغيّر لا يُحكم عليه ساكناً',
  refProblems("final p = 'assets/audio/rooms/\$name.mp3';"),
  false,
);
// **والاسم المجرّد يُفحَص أو يُتجاهَل بحسب الطلب — والمجلد قائم في الحالتين.**
// ولا يُغني أن يُحذف المجلد: عندها يصير الاسم المجرّد غير قابل للحلّ فيُتجاهَل
// بحكم **الحلّ** لا بحكم **الطلب**، فيمرّ الفحص ولو نُزع شرط الطلب — وهو ما وقع
// فعلاً عند تكذيب هذا الحارس: طفرةٌ أُزيل بها الشرط مرّت خضراء لأنها لم تغيّر
// السلوك. فيُمرَّر المجلد صراحةً ليُعزل الشرط وحده.
check(
  'الاسم المجرّد يُتجاهَل حين يُطلب تجاهله — والمجلد قائم',
  missingAudioAssetProblems({
    sources: probe("'absent_bare.wav'", 'probe.dart'),
    projectRoot: referenceFixture,
    assetDirectory: fixtureAssets,
    resolveBareNames: false,
  }),
  false,
);
check(
  'الاسم المجرّد يُحلّ في مجلد اللعبة حين يُطلب ذلك',
  missingAudioAssetProblems({
    sources: probe("'absent_bare.wav'", 'probe.dart'),
    projectRoot: referenceFixture,
    assetDirectory: fixtureAssets,
  }),
  true,
);
// **والحلّ لا يرمي.** هذا الفحص وُلد من تكذيب حقيقي: الاسم المجرّد بلا مجلد كان
// يُمرَّر إلى `path.join(null, …)` فيرمي أثناء **بناء مدخلات الفحص** لا داخله،
// فسقط ثلاثة فحوص وستّة لم تُشغَّل أصلاً ولم يُطبَع سطر النتيجة. ومدخل غريب واحد
// لا يجوز أن يُسقط الفحص كله.
let bareWithoutDirectory = [];
let bareThrew = false;
try {
  bareWithoutDirectory = missingAudioAssetProblems({
    sources: probe("'absent_bare.wav'", 'probe.dart'),
    projectRoot: referenceFixture,
    resolveBareNames: false,
  });
} catch (error) {
  bareThrew = true;
}
check(
  'الاسم المجرّد بلا مجلد لا يُسقط الفاحص',
  bareThrew || bareWithoutDirectory.length > 0
    ? ['الفاحص يرمي أو يُبلِّغ حين لا مجلد يحلّ الاسم المجرّد']
    : [],
  false,
);
// الشرح الذي يذكر ملفاً محذوفاً ليس مرجعاً. ولو قُرئت التعليقات لبُلِّغ عن كل
// ملف يتحدث عنه الكود في شرحه — وهو نفس الفخّ المُوثَّق في مولّد الاستيراد.
check(
  'التعليقات لا تُعدّ مراجع صوت',
  refProblems(
    stripDartComments(
      "// حُذف assets/audio/rooms/legacy_removed.mp3 ولم يعد مستخدماً\nfinal x = 1;",
    ),
  ),
  false,
);
check(
  'دالة استخراج المراجع ترفض الامتداد المجرّد وتقبل الاسم',
  audioReferencesIn("'a.mp3' '' '.wav' 'assets/b.wav'").length === 2
    ? []
    : ['استخراج المراجع يخطئ في التمييز بين الامتداد المجرّد والاسم'],
  false,
);
check(
  'الامتداد البديل مطابق للسلوك (mp3 ↔ wav)',
  fallbackOf('a.mp3') === 'a.wav' &&
    fallbackOf('a.wav') === 'a.mp3' &&
    fallbackOf('a.ogg') === null
    ? []
    : ['الامتداد البديل لا يطابق ما يجرّبه التشغيل فعلاً'],
  false,
);

// **والربط نفسه يُحرَس.** حارسٌ سليم لا يُستدعى لا يحرس شيئاً — وهذا بالضبط ما
// حدث مع عطل الصمت: لا فحص قائم كان يسأل «هل كل مرجع له ملف؟».
const readinessSource = await read('tool/check_game_import_readiness.mjs');
const wiringProblems = [];
if (!readinessSource.includes('projectMissingAudioReferences(')) {
  wiringProblems.push('تقرير الجاهزية لا يستدعي فحص مراجع الصوت');
}
if (!readinessSource.includes('audioReferenceProblems')) {
  wiringProblems.push('تقرير الجاهزية لا يعرض نتائج فحص مراجع الصوت');
}
const checkerSource = await read('tool/check_audio_references.mjs');
if (!checkerSource.includes('process.exitCode = 1')) {
  wiringProblems.push('الفاحص المستقل لا يُرجع رمز خروج عند وجود بلاغ');
}
check('فحص مراجع الصوت مربوط بتقرير الجاهزية', wiringProblems, false);

// **والفحص الشامل يرى الشيفرة المشتركة.** وهذا جوهر العطل: المرجعان في
// `audio_feedback_service.dart` لا في لعبة، ففحصٌ يقتصر على مجلد لعبة لا يراهما
// أبداً. والفحص يسأل عن **النطاق** لا عن العطل: لو كُتب «البلاغان في الملف
// المشترك» لسقط يوم يُصلَح العطل — أي ينهار الحارس عند أول نجاح، وهو أسوأ
// أشكال الفحص. فيُسأل بدلاً منه: هل تُقرأ الشيفرة المشتركة أصلاً؟
const scannedSources = projectDartSources();
check(
  'الفحص الشامل يمرّ على الشيفرة المشتركة لا الألعاب وحدها',
  scannedSources.some(
    (source) => source.path === 'lib/src/core/audio/audio_feedback_service.dart',
  ) && scannedSources.length > 1
    ? []
    : ['الفحص الشامل لا يقرأ الشيفرة المشتركة — فحطّه على الألعاب يفوّت عطل الصمت'],
  false,
);

rmSync(referenceFixture, { recursive: true, force: true });

// **حاملات اختبار التكامل تُشغّل workerd بنفس `wrangler dev`، فهي مصابة بالعلّة
// نفسها.** وضررها أشدّ لأنه **صامت**: كانت مجموعة حجر ورقة مقص تسقط كاملة
// (9 فحوص · 0 نجاح) برسالة تتحدث عن «تاريخ التوافق» واسم عامل آخر — فتُوجَّه
// المطاردة إلى ترقية wrangler أو تغيير التاريخ، والسبب إعدادٌ آخر يُقرأ.
const integrationHarnesses = [
  'agora_token_worker/test/integration/rps_room_flow_test.mjs',
  'agora_token_worker/test/integration/dark_island_room_flow_test.mjs',
];
const harnessProblems = [];
for (const harness of integrationHarnesses) {
  const text = await read(harness);
  if (!text.includes("'--config'")) {
    harnessProblems.push(`${harness} يشغّل wrangler dev بلا --config`);
  }
}
check('حاملات اختبار التكامل تمرّر الإعداد صراحةً', harnessProblems, false);

console.log(`\nنجحت ${pass} · سقطت ${fail}`);
process.exitCode = fail ? 1 : 0;
