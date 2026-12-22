const PLACEHOLDER_MARKERS = [
  ['flutter/game_panel.dart', [
    'حركة تجريبية',
    'استبدلها بحركة',
    // **وهذا هو نصّ القالب الحالي**، وكان **غير مذكور هنا** ⇒ حزمة تُشحن
    // بالزرّ القالبي كما هو تمرّ بلا اعتراض. والقائمة كانت تشير إلى نصّ
    // **لم يبقَ في القالب** ('حركة تجريبية' صار في README وحده) — فحارسٌ
    // يبحث عن نصٍّ انقرض يشهد للحزمة بالسلامة.
    'إجراء قالبي',
    'game_not_implemented',
    'CreateRoomScreen',
    'RoomAccessMode',
  ]],
  ['flutter/game_live_client.dart', ['استبدل هذا', 'TODO: implement']],
  // **والمؤشّرات هنا أسماءُ دوالٍّ لا نصوصٌ عربية.** كان الحارس يبحث عن نصّ
  // الرسالة العربية داخل `UnimplementedError` — وهو نصّ **عرض** لا يُترجَم،
  // فترفضه بوابة النصوص من جهة وتبحث عنه بوابة الجودة من جهة. والقالب صار
  // يرمي `UnimplementedError` **فارغاً** والتعليمة في `TODO(game-author)`
  // (و`stripComments` تُسقطها) ⇒ فالحارس يفحص **السلوك** لا نصّاً قد يتغيّر.
  ['flutter/room_actions.dart', ['UnimplementedError', 'TODO(game-author)']],
  ['worker/match.js', ['game_not_implemented', 'TODO: implement']],
  ['worker/route.js', ['fixture_only', 'game_not_implemented', 'TODO: implement']],
  ['tests/game_panel_test.dart', ['expect(true, isTrue)', 'استبدل هذا الاختبار']],
  ['tests/game_rules_test.mjs', ['assert.equal(true, true)', 'assert(true)', 'استبدل هذا']],
];

export function validateImplementationQuality({
  panelText,
  clientText,
  roomActionsText,
  matchText,
  routeText,
  flutterTestText,
    workerTestText,
  protocol,
  binding,
  workerClassName,
  botsEnabled = false,
}) {

  const sources = new Map([
    ['flutter/game_panel.dart', panelText],
    ['flutter/game_live_client.dart', clientText],
    ['flutter/room_actions.dart', roomActionsText],
    ['worker/match.js', matchText],
    ['worker/route.js', routeText],
    ['tests/game_panel_test.dart', flutterTestText],
    ['tests/game_rules_test.mjs', workerTestText],
  ]);
  const errors = [];

  for (const [label, markers] of PLACEHOLDER_MARKERS) {
    const source = stripComments(sources.get(label) ?? '');
    for (const marker of markers) {
      if (source.includes(marker)) {
        errors.push(`${label} ما زال يحتوي القالب أو المثال غير المكتمل: ${marker}`);
      }
    }
  }

  requirePattern(panelText, /class\s+GamePanel\b/, 'flutter/game_panel.dart يجب أن يصدّر GamePanel.', errors);
  requirePattern(panelText, /Semantics\s*\(/, 'GamePanel يجب أن تحتوي Semantics.', errors);
  requirePattern(panelText, /\blabel\s*:/, 'GamePanel يجب أن تحتوي label قابلاً للفحص.', errors);
  requirePattern(panelText, /\broom\b/, 'GamePanel يجب أن تستعمل Room القادمة من إطار GamePlanet.', errors);
  requirePattern(panelText, /\bcurrentUserId\b/, 'GamePanel يجب أن تستعمل هوية المستخدم القادمة من إطار GamePlanet.', errors);
  requirePattern(panelText, /AppSound\.gameStarted/, 'GamePanel يجب أن تشغل صوت بدء اللعبة المشترك عند حدث game_started.', errors);
  rejectPattern(panelText, /RoomDetailScreen|showModalBottomSheet|CreateRoomScreen|RoomAccessMode/, 'GamePanel يجب أن تعرض محتوى اللعبة فقط، ولا تنشئ غلاف غرفة أو قائمة غرفة بديلة.', errors);
  // **وشكلُ الوسم لا وجودُه:** الشرطان أعلاه (`Semantics(` و`label:`) يمرّان
  // على الشكل المعطوب والشكل الصحيح معاً. وهذا يفحص **الشكل**.
  for (const problem of buttonSemanticsProblems(panelText)) {
    errors.push(problem);
  }
  // **ونتيجة المباراة كذلك (ع١٦):** الوجود لا يكفي، فالاقتران بالشرط هو الشرط.
  for (const problem of matchResultProblems(panelText)) {
    errors.push(problem);
  }
  // **حراسة إتاحة النوافذ المنبثقة:** منع نطق «تمويه ورفضه» في قارئ الشاشة.
  for (const problem of modalBarrierAccessibilityProblems(panelText, 'flutter/game_panel.dart')) {
    errors.push(problem);
  }
  for (const problem of modalBarrierAccessibilityProblems(roomActionsText, 'flutter/room_actions.dart')) {
    errors.push(problem);
  }

  requirePattern(roomActionsText, /Future<void>\s+showGameHowToPlay\s*\(/, 'room_actions.dart يجب أن يصدّر إجراء كيفية اللعب.', errors);
  requirePattern(roomActionsText, /Future<void>\s+showGameStartGame\s*\(/, 'room_actions.dart يجب أن يصدّر إجراء بدء اللعبة.', errors);
  requirePattern(roomActionsText, /Set<String>\s+activePlayerIds\s*\(/, 'room_actions.dart يجب أن يصدّر قائمة اللاعبين النشطين السلطوية.', errors);
  requirePattern(roomActionsText, /Future<void>\s+replacePlayer\s*\(/, 'room_actions.dart يجب أن يصدّر إجراء استبدال اللاعب.', errors);
  requirePattern(clientText, /replacePlayer\s*\(/, 'عميل Flutter يجب أن يرسل أمر استبدال اللاعب.', errors);
  requirePattern(matchText, /replace_player|replacePlayer/, 'Worker يجب أن يعالج أمر استبدال اللاعب.', errors);

  requirePattern(clientText, /ImportedGameWorkerEndpoint\.webSocketUri\s*\(/,
    'عميل Flutter يجب أن يستعمل ImportedGameWorkerEndpoint.webSocketUri.',
    errors,
  );
  requirePattern(clientText, /room\.id|roomId\s*:/, 'عميل Flutter يجب أن يربط الاتصال بمعرّف الغرفة الحالي.', errors);
  requirePattern(clientText, /routePrefix\s*:/, 'عميل Flutter يجب أن يرسل routePrefix الخاص باللعبة.', errors);
  requirePattern(clientText, /WebSocket(?:Channel)?\.connect\s*\(/, 'عميل Flutter يجب أن يفتح WebSocket.', errors);
  requirePattern(clientText, /\.listen\s*\(/, 'عميل Flutter يجب أن يستمع إلى أحداث Worker.', errors);
  requirePattern(clientText, /\.add\s*\(/, 'عميل Flutter يجب أن يرسل رسائل إلى Worker.', errors);
  requirePattern(clientText, /dispose|close/, 'عميل Flutter يجب أن يغلق الاتصال عند التخلص منه.', errors);
  // **وإعادة الاتصال ليست اختيارية.** عميل بلا إعادة اتصال يموت بصمت عند
  // انقطاع الشبكة: يضغط اللاعب على إجابة فلا يحدث شيء ولا يسمع سببًا، ولا
  // سبيل للعودة إلا بإغلاق التطبيق وإعادة فتحه. (وكان قالب المولّد نفسه
  // يصدّر هذا النقص، فيرثه كل استيراد لاحق.)
  requirePattern(
    clientText,
    /\bTimer\b/,
    'عميل Flutter يجب أن يجدول محاولات إعادة الاتصال بمؤقّت (Timer).',
    errors,
  );
  requirePattern(
    clientText,
    /ReconnectDelay\s*\(/i,
    'عميل Flutter يجب أن يحسب مهلة التراجع الأسّي لإعادة الاتصال.',
    errors,
  );
  for (const message of protocol.clientToServer) {
    requireMessage(clientText, message, 'رسالة العميل', errors);
  }

  requirePattern(routeText, /verifyFirebaseUser/, 'route.js يجب أن يتحقق من هوية Firebase.', errors);
  requirePattern(routeText, /verifyRoomMembership/, 'route.js يجب أن يتحقق من عضوية الغرفة.', errors);
  requirePattern(routeText, /handleGameRoute/, 'route.js يجب أن يصدّر handleGameRoute.', errors);
  requirePattern(routeText, /roomId/, 'route.js يجب أن يستخرج roomId للتحقق من غرفة GamePlanet.', errors);
  requirePattern(routeText, /url\.pathname/, 'route.js يجب أن يقرأ roomId من pathname المتفق عليه.', errors);
  requirePattern(
    routeText,
    /\.fetch\(request\)|\.fetch\s*\(/,
    'route.js يجب أن يمرر الطلب إلى Durable Object بعد فحص الهوية والعضوية.',
    errors,
  );
  requirePattern(
    routeText,
    new RegExp(`env\\.${binding}\\.(idFromName|get)`),
    `route.js يجب أن يستعمل binding المطابق ${binding}.`,
    errors,
  );
  // **ولا يُقرأ معرّف المالك من العميل.** الثقة بمعرّف مالك قادم من العميل
  // تمنح أي عضو في الغرفة كل صلاحيات المالك: بدء المباراة وإيقافها وإضافة
  // البوتات وحذفها واستبدال اللاعبين. والملكية تُشتقّ من الخادم وحده.
  // (نُجرّد التعليقات أولًا: لعبة مُصلَحة قد تُبقي السطر الخاطئ موثّقًا في
  // تعليق، فلا يجوز أن يُرفض بسبب توثيقه لإصلاحه.)
  rejectPattern(
    stripComments(routeText),
    /searchParams\.get\(\s*['"]ownerId['"]\s*\)|headers\.get\(\s*['"]x-gameplanet-room-owner-id['"]\s*\)/,
    'route.js يجب ألا يقرأ معرّف المالك من العميل (ownerId) — الملكية تُشتقّ من الخادم وحده.',
    errors,
  );

  requirePattern(matchText, /class\s+\w+MatchObject\b/, 'worker/match.js يجب أن يصدّر Durable Object.', errors);
  requirePattern(matchText, /async\s+fetch\s*\(/, 'Durable Object يجب أن يملك fetch لمعالجة الاتصال والرسائل.', errors);
  requirePattern(matchText, /WebSocketPair|acceptWebSocket|webSocket/, 'Durable Object يجب أن يربط WebSocket أو يقبل الاتصال الحي.', errors);
  for (const message of protocol.serverToClient) {
    requireMessage(matchText, message, 'رسالة الخادم', errors);
  }

  const cleanFlutterTest = stripComments(flutterTestText);
  const cleanWorkerTest = stripComments(workerTestText);
  // **`testWidgets?` لا تعني «test أو testWidgets».** فهي `testWidget` متبوعة
  // بـ`s` اختيارية، فلا تطابق `test(` أبدًا — مع أن الرسالة تعد به. فاختبار
  // صالح تمامًا يُرفض برسالة تناقض سبب الرفض. الصواب تجميع صريح.
  requirePattern(
    cleanFlutterTest,
    /\b(?:test|testWidgets)\s*\(/,
    'اختبار Flutter يجب أن يحتوي test أو testWidgets حقيقيًا.',
    errors,
  );
  requirePattern(cleanFlutterTest, /\bexpect\s*\(/, 'اختبار Flutter يجب أن يحتوي توقعًا واحدًا على الأقل.', errors);
  requirePattern(
    cleanWorkerTest,
    /\b(?:test|it)\s*\(|async\s+function\s+test[A-Z]/,
    'اختبار Worker يجب أن يحتوي test أو it حقيقيًا.',
    errors,
  );
    requirePattern(
    cleanWorkerTest,
    /\b(?:assert|expect)\b/,
    'اختبار Worker يجب أن يحتوي assert أو expect حقيقيًا.',
    errors,
  );
  requirePattern(
    cleanWorkerTest,
    /(?:from\s+["'][^"']*match\.js["']|import\s*\(\s*["'][^"']*match\.js["'])/,
    'اختبار Worker يجب أن يستورد أو يربط match.js الحقيقي، لا أن يختبر كائنًا منفصلًا فقط.',
    errors,
  );
  if (workerClassName) {
    requirePattern(
      cleanWorkerTest,
      new RegExp(`\\b${escapeRegExp(workerClassName)}\\b`),
      `اختبار Worker يجب أن يستخدم Durable Object الحقيقي ${workerClassName}.`,
      errors,
    );
  }

  for (const scenario of protocol.requiredScenarios) {
    requireMessage(cleanWorkerTest, scenario, 'سيناريو Worker', errors);
  }

  errors.push(
    ...botsImplementationProblems({
      botsEnabled,
      matchText,
    }),
  );

  if (errors.length) {
    throw new Error(`فشلت بوابة الجودة التنفيذية:\n- ${errors.join('\n- ')}`);
  }

  return {
    implementation: {
      staticIntegrationCheck: 'passed',
      placeholderCheck: 'passed',
      clientTransportCheck: 'passed',
      workerAuthorizationCheck: 'passed',
      workerAuthorityCheck: 'passed',
      testsShapeCheck: 'passed',
      botsGameplayCheck: botsEnabled ? 'passed' : 'skipped',
    },
  };
}

/**
 * تتحقّق من أن تفعيل `features.bots = true` مقترن بمشاركة البوتات في
 * اللعب الفعلي داخل `worker/match.js`، لا بمجرد وجود قائمة بوتات صامتة
 * في الغرفة عبر `handleSharedBotMessage`.
 *
 * @param {{ botsEnabled?: boolean, matchText?: string }} params
 * @returns {string[]}
 */
export function botsImplementationProblems({
  botsEnabled = false,
  matchText = '',
} = {}) {
  if (!botsEnabled) return [];
  const source = stripComments(matchText ?? '');
  if (!source.trim()) {
    return ['features.bots = true لكن worker/match.js فارغ أو مفقود.'];
  }

  // نجرّد تهيئة الغرفة المشتركة واللقطة التلقائية واستدعاءات إدارة البوتات في اللوبي،
  // لأن الحاقن يضيفها تلقائياً عند الاستيراد؛ فوجودها وحدها لا يعني أن البوت يلعب.
  let gameplayOnly = source
    .replace(/import\s*\{[^}]*\}\s*from\s*['"][^'"]*game_bots\.js['"]\s*;?/g, '')
    .replace(/\bthis\.(?:state\.)?(?:bots|bannedBots)\s*=\s*\[\s*\]\s*;?/g, '')
    .replace(/if\s*\(\s*!Array\.isArray\s*\(\s*this\.state\.bots\s*\)\s*\)\s*this\.state\.bots\s*=\s*\[\s*\]\s*;?/g, '')
    .replace(/\b(?:bots|bot|bannedBots)\s*:\s*[^,\n}]+/g, '');

  for (const fnCall of ['handleSharedBotMessage']) {
    let idx = gameplayOnly.indexOf(fnCall);
    while (idx >= 0) {
      const block = balancedParens(gameplayOnly, idx);
      if (!block) break;
      gameplayOnly = `${gameplayOnly.slice(0, idx)}${gameplayOnly.slice(idx + block.length)}`;
      idx = gameplayOnly.indexOf(fnCall);
    }
  }

  const hasGameplayBotIntegration =
    /\bthis\.(?:state\.)?bots\b/.test(gameplayOnly) ||
    /\bisBot\b/.test(gameplayOnly) ||
    /\b(?:botDifficulty|difficulty)\b/.test(gameplayOnly) ||
    /\b(?:playBot|scheduleBot|scheduleBots|runBot|runBots|chooseBot|botMove|botTurn|botAction|botAnswer)\w*\b/.test(
      gameplayOnly,
    );

  if (!hasGameplayBotIntegration) {
    return [
      'features.bots = true لكن worker/match.js يكتفي بإدارة البوتات في الغرفة المشتركة ولا يُشرك `this.bots` / `isBot` في بدء المباراة وتنفيذ حركات البوت أثناء اللعب.',
    ];
  }
  return [];
}

/**
 * كل وسم زرّ في اللوحة يجب أن يُنتج **عقدة دلالة واحدة** لعمل واحد.
 *
 * **العطل الذي يمنعه:** `Semantics(button: true, label: …)` حول زرّ حقيقي
 * بلا `container: true` ⇒ **عقدتان**: الزرّ الحقيقي **حدُّ دلالات** بذاته،
 * و`container: false` (الافتراضي) **لا يدمج** الوسم فيه. فيقف قارئ الشاشة
 * **مرّتين على عمل واحد** — وهو بلاغ صاحب المشروع: «كل حاجة لها زرّان…
 * هذه مشكلة شائعة».
 *
 * **وهذا الفحص كان ناقصاً تماماً:** البوّابة كانت تشترط **وجود** `Semantics(`
 * و`label:` في نصّ اللوحة فقط (`requirePattern`)، ووجودُهما **لا يقول شيئاً**
 * عن الشكل: الشكل المعطوب والشكل الصحيح **كلاهما يمرّ**. والقوالب نفسها كانت
 * تُصدّر الشكل المعطوب، فيرثه كل استيراد لاحق.
 *
 * @param {string} panelText نصّ `flutter/game_panel.dart` كما هو.
 * @returns {string[]} مشكلة لكل وسم زرّ لا يُنتج عقدة واحدة.
 */
export function buttonSemanticsProblems(panelText) {
  const problems = [];
  // **ولا يُمسح النصّ كما هو — يُنزع منه الشرح والنصوص أوّلاً.**
  // وهذا ليس تحصيلاً: شرحٌ في القالب يذكر الشكل الصحيح جعل هذا الفحص **يبلّغ
  // عن قالب سليم** — لأن الشرح «يعدّ دليلاً» في أي مسح نصّي. وهي قاعدة مسجَّلة
  // في المشروع: انزع التعليقات والنصوص قبل المسح.
  const masked = maskNonCode(panelText);
  // و`ExcludeSemantics(` لا يُطابق `Semantics(` لأن ما قبله حرف (`e`)،
  // والنمط يشترط ألّا يسبقه حرف أو رقم أو `_`.
  const semanticsOpens = [...masked.matchAll(/(?<![A-Za-z0-9_])Semantics\s*\(/g)]
    .map((match) => match.index);

  for (const flag of masked.matchAll(/button\s*:\s*true/g)) {
    // **أقرب `Semantics(` يسبقه — لا أول واحد في الملف.** أخذُ الأول يقرأ
    // `container` من غلاف اللوحة و`onTap` من الزرّ، فيشهد الفحص للعطل
    // بالسلامة (وهذا وقع فعلاً في فحص مكتوب على هذا النمط).
    let blockStart = -1;
    for (const open of semanticsOpens) {
      if (open < flag.index) blockStart = open;
      else break;
    }
    if (blockStart < 0) continue;

    const block = balancedParens(masked, blockStart);
    if (block === null) continue;
    const line = masked.slice(0, blockStart).split('\n').length;

    // **والحكم مقيس على شجرة الدلالات لا مُخمَّن** — الأربعة أشكال قِيست:
    //   بلا استثناء للطفل              ⇒ **عقدتان** (وسم بلا فعل + الزرّ)
    //   استثناءٌ بلا `onTap` على الوسم ⇒ **عقدة واحدة بلا فعل نقر**
    //   استثناءٌ مع `onTap` على الوسم  ⇒ عقدة واحدة بفعل ✓
    //   زرّ حقيقي بلا غلاف             ⇒ عقدة واحدة بفعل ✓ (ونصّه هو وسمه)
    const excludesChild =
      /ExcludeSemantics\s*\(|excludeSemantics\s*:\s*true|excludeFromSemantics\s*:\s*true/
        .test(block);
    // **و`onTap` يجب أن يكون على الوسم نفسه لا على طفله.** فوسمٌ يستثني دلالات
    // الطفل ثم يترك الفعل لـ`GestureDetector` داخله = عقدة بلا فعل. وحُجَج الوسم
    // تأتي قبل `child:`، فالفعل الذي يسبق **أول** `child:` هو فعل الوسم.
    const firstChild = block.indexOf('child:');
    const tapIndex = block.indexOf('onTap:');
    const wrapperTap = tapIndex >= 0 && (firstChild < 0 || tapIndex < firstChild);

    if (!excludesChild) {
      problems.push(
        `flutter/game_panel.dart:${line} وسم زرّ بلا استثناء لدلالات الطفل ⇒ عقدتان لعمل واحد: يقف قارئ الشاشة مرّتين.`,
      );
    } else if (!wrapperTap) {
      problems.push(
        `flutter/game_panel.dart:${line} وسم زرّ يستثني دلالات الطفل بلا onTap عليه ⇒ عقدة واحدة بلا فعل: يُقرأ «زرّ» ولا يُضغط.`,
      );
    }
  }

  return problems;
}

/**
 * **نتيجة المباراة: نافذة النظام وصوتها — ويجب أن تكون مقترنة لا منفصلة (ع١٦).**
 *
 * **العطل الذي يمنعه:** لعبةٌ مستوردة تُنهي المباراة **بلا** نافذة نظام ولا
 * صوت نظام — فيبقى اللاعب الكفيف بلا إشارة يعرف بها أن المباراة انتهت ومن فاز.
 * وأخطر منه أن تُشغَّل **أصوات اللعبة الخاصة** بدل المشتركة، فيتعلّم اللاعب
 * صوتاً جديداً في كل لعبة — وهو عكس غرض تطبيق موجَّه لقارئ الشاشة.
 *
 * **والفحص شكليّ لا وجوديّ** (وهو درس ع١٤/ع١٥ نفسه): وجودُ `AppSound.gameWin`
 * يمرّ على لوحة تُسمع **الخاسر** صوت الفوز. فالشروط أربعة:
 * 1. الصوتان موجودان — الفوز والخسارة **معاً**.
 * 2. وهما **مقترنان بشرط واحد** (`?:` أو `if`/`else` بينهما) لا متتاليان.
 * 3. والعنوانان من نظام اللعبة المشترك لا من نصّ مخترع في اللعبة.
 * 4. والحكم مقروء من `currentUserId` مقابل مسند خادمي — لا ثابتاً.
 * 5. والدالة التي تعرض النتيجة **تُنادى** — وإلا فهي كود ميت والنافذة لا تظهر.
 *
 * @param {string} panelText نصّ `flutter/game_panel.dart` كما هو.
 * @returns {string[]} مشكلة لكل شرط لا يتحقّق.
 */
export function matchResultProblems(panelText) {
  const problems = [];
  // الشرح والنصوص تُشطب قبل مسح الكود — وإلا عُدّ شرحُ القالب دليلاً.
  const masked = maskNonCode(panelText);

  const winIndex = masked.indexOf('AppSound.gameWin');
  const lossIndex = masked.indexOf('AppSound.gameLoss');
  if (winIndex < 0 || lossIndex < 0) {
    problems.push(
      'flutter/game_panel.dart لا يربط نتيجة المباراة بصوتَي النظام المشتركين (AppSound.gameWin / AppSound.gameLoss).',
    );
  } else {
    // **والترتيب لا يكفي — الاقتران هو الشرط.** صوتان متتاليان بلا شرط يعني
    // أن **الخاسر يسمع صوت الفوز أيضاً**، وهو أسوأ من الصمت.
    const between = masked.slice(
      Math.min(winIndex, lossIndex),
      Math.max(winIndex, lossIndex),
    );
    if (!/[?:]|\belse\b|\bif\b/.test(between)) {
      problems.push(
        'flutter/game_panel.dart يشغّل صوتَي الفوز والخسارة بلا شرط بينهما ⇒ الخاسر يسمع صوت الفوز.',
      );
    }
  }

  // العنوانان من نظام اللعبة المشترك. ويُبحث عنهما في النصّ الخام لأن
  // `maskNonCode` يشطب محتوى النصوص (وهو يشطبها لتُشطب الأصوات معها).
  for (const title of ['مبروك الفوز', 'حظ موفق في المرة القادمة']) {
    if (!panelText.includes(title)) {
      problems.push(
        `flutter/game_panel.dart لا يعرض عنوان النظام «${title}» عند نهاية المباراة.`,
      );
    }
  }

  // **الحكم من هوية اللاعب لا من ثابت:** بلا هذه المقارنة تُسمع النافذة
  // نفسها للفائز والخاسر، فلا يعرف اللاعب الكفيف نتيجته.
  if (
    !/(?:==|!=)\s*widget\.currentUserId|widget\.currentUserId\s*(?:==|!=)/.test(masked)
  ) {
    problems.push(
      'flutter/game_panel.dart لا يشتقّ الفوز/الخسارة من مقارنة معرّف الفائز الخادمي بـcurrentUserId.',
    );
  }

  // **ولا كود ميت:** دالة النتيجة يجب أن تُنادى. ويُقرأ اسمها من **أقرب**
  // تعريف يسبق **نداء صوت الفوز**، لا بأول تعريف في الملف (وإلا قُرئ اسم غيرها).
  //
  // **والمرساة هي النداء لا العنوان** — وهو خطأ وقعتُ فيه وقِستُه: البحث عن
  // `'مبروك الفوز'` في **النصّ الخام** يجد شرح الملف الذي يسمّي المفتاح **قبل**
  // أول دالة، فيقفز الموضع فوق كل تعريف ويُرجع `null` ⇒ **إنذار كاذب على مثال
  // مرجعيّ سليم** («يعرض عنوان النتيجة خارج أي دالة» على دالة موجودة). والسبب
  // أن النصّ الخام **لا يميّز الشرح من الكود**.
  //
  // والمعرّفات تنجو من `maskNonCode` والنصوص لا تنجو، فالمرساة على
  // `AppSound.gameWin` تقع **داخل** دالة النتيجة دائماً — شرحاً كان أو نصّاً.
  const resultAnchorIndex = masked.indexOf('AppSound.gameWin');
  if (resultAnchorIndex >= 0) {
    const declarations = [
      ...masked
        .slice(0, resultAnchorIndex)
        .matchAll(/(?:Future<void>|void)\s+(\w+)\s*\(/g),
    ];
    const name = declarations.length
      ? declarations[declarations.length - 1][1]
      : null;
    if (!name) {
      problems.push(
        'flutter/game_panel.dart يشغّل صوت نتيجة المباراة خارج دالة معلَنة (`Future<void> اسم(...)`) ⇒ لا موضع واحد معروف لعرض النافذة.',
      );
    } else {
      const calls =
        masked.split(new RegExp(`(?<![A-Za-z0-9_])${name}\\s*\\(`, 'g')).length - 1;
      if (calls < 2) {
        problems.push(
          `flutter/game_panel.dart: الدالة ${name} التي تعرض نتيجة المباراة معرَّفة ولا تُنادى ⇒ كود ميت والنافذة لا تظهر أبداً.`,
        );
      }
    }
  }

  return problems;
}

/**
 * يستبدل **محتوى** التعليقات والنصوص بفراغات، ويُبقي أسطرها.
 *
 * **ولماذا الفراغات لا الحذف؟** لأن رقم السطر هو ما يُبلَّغ به، ولو حُذف
 * المحتوى لانزاحت الأسطر وأشار التبليغ إلى موضع خاطئ. فالحفاظ على عدد
 * الأسطر شرطٌ لصدق التبليغ، لا تجميل.
 */
function maskNonCode(source) {
  let out = '';
  let index = 0;
  while (index < source.length) {
    const char = source[index];
    const next = source[index + 1];

    if (char === '/' && next === '/') {
      while (index < source.length && source[index] !== '\n') {
        out += ' ';
        index += 1;
      }
      continue;
    }
    if (char === '/' && next === '*') {
      out += '  ';
      index += 2;
      while (index < source.length && !(source[index] === '*' && source[index + 1] === '/')) {
        out += source[index] === '\n' ? '\n' : ' ';
        index += 1;
      }
      out += '  ';
      index += 2;
      continue;
    }
    if (char === "'" || char === '"') {
      const quote = char;
      out += ' ';
      index += 1;
      while (index < source.length && source[index] !== quote) {
        if (source[index] === '\\' && index + 1 < source.length) {
          out += '  ';
          index += 2;
          continue;
        }
        out += source[index] === '\n' ? '\n' : ' ';
        index += 1;
      }
      out += ' ';
      index += 1;
      continue;
    }
    out += char;
    index += 1;
  }
  return out;
}

/**
 * كل نافذة منبثقة أو قائمة سفلية في اللعبة المستوردة يجب أن تضبط
 * `barrierDismissible: false` (للـ Dialog) أو `isDismissible: false` (للـ BottomSheet)
 * لمنع قارئ الشاشة من نطق «تمويه ورفضه».
 *
 * @param {string} sourceText نص الملف المصدري.
 * @param {string} fileName اسم الملف.
 * @returns {string[]} قائمة بالمشاكل المكتشفة إن وجدت.
 */
export function modalBarrierAccessibilityProblems(sourceText, fileName) {
  const problems = [];
  const cleanSource = stripComments(sourceText);

  // فحص showDialog
  let searchIdx = 0;
  while (true) {
    const match = cleanSource.slice(searchIdx).match(/\bshowDialog\s*(?:<[^>]+>)?\s*\(/);
    if (!match) break;
    const start = searchIdx + match.index;
    const block = balancedParens(cleanSource, start);
    if (!block) break;
    if (!/barrierDismissible\s*:\s*false/.test(block)) {
      problems.push(
        `${fileName} يحتوي showDialog بدون 'barrierDismissible: false'. يجب ضبطها لمنع قارئ الشاشة من نطق «تمويه ورفضه».`,
      );
    }
    searchIdx = start + block.length;
  }

  // فحص showModalBottomSheet
  searchIdx = 0;
  while (true) {
    const match = cleanSource.slice(searchIdx).match(/\bshowModalBottomSheet\s*(?:<[^>]+>)?\s*\(/);
    if (!match) break;
    const start = searchIdx + match.index;
    const block = balancedParens(cleanSource, start);
    if (!block) break;
    if (!/isDismissible\s*:\s*false/.test(block)) {
      problems.push(
        `${fileName} يحتوي showModalBottomSheet بدون 'isDismissible: false'. يجب ضبطها لمنع قارئ الشاشة من نطق «تمويه ورفضه».`,
      );
    }
    searchIdx = start + block.length;
  }

  return problems;
}

/** من `openIndex` إلى القوس المُغلق المقابل، أو `null` إن لم يتوازن. */
function balancedParens(text, openIndex) {
  const open = text.indexOf('(', openIndex);
  if (open < 0) return null;
  let depth = 0;
  for (let i = open; i < text.length; i += 1) {
    const ch = text[i];
    if (ch === '(') depth += 1;
    else if (ch === ')') {
      depth -= 1;
      if (depth === 0) return text.slice(openIndex, i + 1);
    }
  }
  return null;
}

function requirePattern(source, pattern, message, errors) {
  if (!pattern.test(source)) errors.push(message);
}

function rejectPattern(source, pattern, message, errors) {
  if (pattern.test(source)) errors.push(message);
}

function requireMessage(source, message, label, errors) {
  if (!new RegExp(`['\"\\\`]${escapeRegExp(message)}['\"\\\`]`).test(source)) {
    errors.push(`${label} ${message} غير موجود في الموضع المطلوب.`);
  }
}

function escapeRegExp(value) {
  return value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

function stripComments(source) {
  return source
    .replace(/\/\*[\s\S]*?\*\//g, '')
    .replace(/^\s*\/\/.*$/gm, '')
    .replace(/^\s*#.*$/gm, '');
}
