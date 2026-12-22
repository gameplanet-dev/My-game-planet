/**
 * عقد التكامل بين أي لعبة مستوردة والغرفة المشتركة — **منطق خالص مشترك**.
 *
 * يُستورَد من مكانين:
 *  - `tool/import_game_package.mjs` — بوابة ترفض الحزمة قبل كتابة أي ملف.
 *  - `tool/check_game_import_readiness.mjs` — فحص ما قبل الاستيراد، ليتمكّن
 *    كاتب اللعبة من تكرار العمل دون أن يستورد ويكسر البناء.
 *
 * **ولماذا وحدة مشتركة لا نسختان؟** لأن نسختين تنحرفان: تُشدَّد إحداهما وتُنسى
 * الأخرى، فيمرّ ما يجب رفضه من الباب غير المحروس. وهذا بعينه ما كان يحدث —
 * بوابة المستورد كانت تقول «مكتمل» عن قالب فارغ.
 */

// **والفحص الشكليّ لنتيجة المباراة مُستعار من بوابة الجودة ولا يُكرَّر هنا.**
// والسبب هو سبب هذه الوحدة المشتركة نفسها (انظر شرحها أعلاه): نسختان تنحرفان.
// والعيب واحد ينطبق على الحزمة الجديدة وعلى المثال المرجعي معاً.
// ولا دورة استيراد: `quality_gate.mjs` لا يستورد شيئاً.
import { matchResultProblems } from './quality_gate.mjs';

/**
 * الخطّافات التي **لا تُبنى اللعبة بدونها**.
 *
 * القائمة تُقرأ من قالب التسجيل في المستورد حرفياً: كل خطّاف يُوصَّل هناك بلا
 * شرط يجب أن يكون هنا. وإلا كُتب استدعاء لدالة غير موجودة فأفسد البناء في ملف
 * مشترك — أي منع بناء كل الألعاب لا هذه اللعبة وحدها.
 */
export const requiredGameHooks = [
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
];

/**
 * خطّافات البوتات: إلزامية **فقط** إذا أعلنت اللعبة `features.bots = true`.
 *
 * ولماذا اثنان معاً؟ لأن إضافة بوت بلا `botParticipants` تُنتج غرفة تُضاف فيها
 * البوتات ولا يراها أحد — فلا يمكن طردها ولا حظرها، ويبدو البوت لاعباً لا
 * يعرف أحد من أضافه. وهي نفس الخطّاف الذي تعرضه بوتات كرة الهدف و٩٩ وحجر ورقة
 * مقص في «من في الغرفة».
 */
export const botsRequiredHooks = ['showGameAddBot', 'botParticipants'];

/**
 * خريطة **دالة اللعبة ← مفتاح التسجيل** — العقد مكتوباً صراحةً.
 *
 * وهي ضرورية لأن الاسمين **ليسا متطابقين** في ثلاثة مواضع (`ensureConnection`
 * ← `connect` · `disposeForRoom` ← `dispose` · `showGameAddBot` ← `showAddBot`)،
 * وبقية المواضع متطابقة. فمطالبة الاسمين بالتشابه — كما كان الفحص يفعل — تُنتج
 * بلاغاً كاذباً عن مشروع سليم. والاعتماد على التطابق ضمناً يجعل الفحص يمرّ على
 * الاسم ويغفل عن **الوصل**: أن المفتاح مكتوب فعلاً في القالب.
 *
 * وبجعل الخريطة صريحة صار الفحص قادراً على السؤال الصحيح: هل وُصل الخطّاف؟
 */
export const hookRegistrationKeys = {
  showGameHowToPlay: 'showHowToPlay',
  showGameStartGame: 'showStartGame',
  activePlayerIds: 'activePlayerIds',
  replacePlayer: 'replacePlayer',
  ensureConnection: 'connect',
  events: 'events',
  announcementFor: 'announcementFor',
  liveStatus: 'liveStatus',
  isPlayingMatch: 'isPlayingMatch',
  disposeForRoom: 'dispose',
  showGameAddBot: 'showAddBot',
  botParticipants: 'botParticipants',
};

/**
 * يستخرج نصّ دالة Dart بالاسم — **بعدّ الأقواس لا بالبحث عن `\n}`.**
 *
 * كان التنفيذ السابق `source.indexOf('\n}', declaration.index)`، وهو خطأ
 * **صامت** لا يظهر في أي اختبار: قائمة المعاملات المتعددة الأسطر تُغلق بسطر
 * يبدأ بـ`})`، فينتهي «الجسم» عند نهاية التوقيع **قبل أول سطر داخل الدالة**.
 * ونتيجته أن فحص `UnimplementedError` لا يُطلق أبداً على أي دالة متعددة
 * الأسطر — أي أن البوابة كانت تقول «القالب مكتمل» عن قالب فارغ. وللدوال
 * السهمية كان يتجاوز الحدّ إلى الدالة التالية.
 *
 * والآن: تُتجاوز قائمة المعاملات بعدّ الأقواس، ثم يُقرأ إمّا جسم `=> ...;`
 * أو جسم `{ ... }` بعدّ الأقواس المعقوفة حتى إغلاقها المطابق.
 */
export function dartFunctionBody(source, name) {
  let searchFrom = 0;
  let declaration = null;
  // تجاوز أسطر التعليق التي تذكر الاسم متبوعاً بقوس.
  while (searchFrom < source.length) {
    declaration = new RegExp(`(?:^|\\n)[^\\n]*\\b${name}\\s*\\(`).exec(
      source.slice(searchFrom),
    );
    if (!declaration) return null;
    const at = searchFrom + declaration.index;
    const lineStart = at === 0 ? 0 : at + 1;
    const lineEnd = source.indexOf('\n', lineStart);
    const line = source.slice(
      lineStart,
      lineEnd === -1 ? source.length : lineEnd,
    );
    if (!/^\s*(\/\/|\*)/.test(line)) {
      declaration = { index: at };
      break;
    }
    searchFrom = lineEnd === -1 ? source.length : lineEnd + 1;
  }
  if (!declaration) return null;

  const start = declaration.index;
  const open = source.indexOf('(', start);
  if (open === -1) return null;

  let depth = 0;
  for (let i = open; i < source.length; i += 1) {
    const ch = source[i];
    if (ch === '(') {
      depth += 1;
    } else if (ch === ')') {
      depth -= 1;
      if (depth !== 0) continue;
      const rest = source.slice(i + 1);
      if (/^\s*(?:async\s*\*?\s*)?=>/.test(rest)) {
        const semi = source.indexOf(';', i);
        return source.slice(start, semi === -1 ? source.length : semi + 1);
      }
      const brace = source.indexOf('{', i);
      if (brace === -1) return source.slice(start);
      let braces = 0;
      for (let j = brace; j < source.length; j += 1) {
        if (source[j] === '{') {
          braces += 1;
        } else if (source[j] === '}') {
          braces -= 1;
          if (braces === 0) return source.slice(start, j + 1);
        }
      }
      return source.slice(start);
    }
  }
  return null;
}

/**
 * أسماء خطّافات اللعبة الناقصة أو غير المنفَّذة.
 *
 * ورسالة «غير منفَّذ» ليست تجميلاً: القالب المولَّد يصدّر كل الخطّافات ويترك
 * الثلاثة التي تحتاج كلام كاتب اللعبة (`showGameHowToPlay` ·
 * `showGameStartGame` · `showGameAddBot`) ترمي `UnimplementedError`. فالفحص
 * يميّز «الخطّاف غائب» عن «الخطّاف موجود ولم يُكتب بعد» — وكلاهما يرفض.
 */
export function missingGameHooks(roomActionsText, { botsEnabled = false } = {}) {
  const problems = [];
  const required = botsEnabled
    ? [...requiredGameHooks, ...botsRequiredHooks]
    : requiredGameHooks;
  for (const name of required) {
    const body = dartFunctionBody(roomActionsText, name);
    if (body === null) {
      problems.push(
        `لا تُصدّر ${name}` +
          (botsEnabled && botsRequiredHooks.includes(name)
            ? ' — واجبة لأن specification.features.bots = true'
            : ''),
      );
    } else if (/UnimplementedError/.test(body)) {
      problems.push(`${name} ما زالت قالباً غير منفَّذ (UnimplementedError)`);
    }
  }
  return problems;
}

/**
 * أنواع الإرجاع التي **يعرفها** المستورد في `exportsDartFunction`.
 *
 * وهي منسوخةٌ هنا **بقصد** لا استيراداً، لأنها الحقيقة التي يحكم بها المستورد
 * الوصل. ولو استوردناها من `import_game_package.mjs` لصار الفحص يسأل المصدر عن
 * نفسه — أي «هل يطابق نفسه؟» — وهو سؤال لا يفشل أبداً. ودور `auditHookTypeWiring`
 * أدناه أن يقارن **القائمة الحيّة في المستورد** بهذه، فينذر إن تباعدتا.
 */
export const wiredReturnTypes = [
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

/**
 * **الثقب الصامت: خطّاف مكتوب ولا يُوصَّل إطلاقاً.**
 *
 * ## العطل الذي يمنعه هذا الفحص
 *
 * المستورد يقرّر وصل الخطّاف بـ`exportsDartFunction`، وهي **تعبير نمطي يشترط
 * صيغة نوع بعينها قبل اسم الدالة**. فالخطّاف الإلزامي إن تغيّر نوعه يبقى
 * «موجوداً» عند `missingGameHooks` (التي تفحص الاسم والجسم) **ولا يُوصَّل** —
 * فيُبنى المشروع، وتظهر اللعبة، ولا يعمل الخطّاف. ولا بوابة تشكو، ولا اختبار
 * يسقط، ولا رسالة واحدة. وهذا أخطر صنف في المنظومة كلها: **عطل بلا عرض**.
 *
 * ونفسه في الخطّافات **الاختيارية**: كاتب اللعبة يضيف `stopGame` بصيغة
 * `Future<void> stopGame(...)` (وهي صيغة معقولة تماماً)، فلا تُوصَّل، فيكتب
 * أن الإيقاف مدعوم ولا يُعرض له زرّ «إيقاف اللعبة» أبداً.
 *
 * ## والفرق عن `missingGameHooks`
 *
 * | الدالة | السؤال |
 * |---|---|
 * | `missingGameHooks` | هل الخطّاف **موجود** ومكتوب؟ |
 * | `auditHookTypeWiring` | هل **سيُوصَّل** فعلاً بالنوع المكتوب؟ |
 *
 * فلا تكرار بينهما: خطّاف موجود بنوع خاطئ **يمرّ** الأولى **ويسقط** الثانية.
 */
export function auditHookTypeWiring(
  roomActionsText,
  { botsEnabled = false, declaredHookNames = null } = {},
) {
  const problems = [];
  if (typeof roomActionsText !== 'string' || roomActionsText.length === 0) {
    return ['`room_actions.dart` فارغ — الفحص نفسه معطّل.'];
  }

  // الأسماء التي لها **مقابل تسجيل** — والباقي لا يُوصَّل بحكم التصميم (مثل
  // `roomIcon` الذي يُوصَّل بمسار آخر)، فلا نُنذر عنه.
  const wireable = new Set([
    ...requiredGameHooks,
    ...botsRequiredHooks,
    ...Object.keys(hookRegistrationKeys),
    // الاختيارية المعروفة في `optionalHookWiring`.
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
    'wrapControls',
  ]);

  const names = declaredHookNames ?? [...wireable];
  for (const name of names) {
    if (!wireable.has(name)) continue;
    // البوتات وحدها مشروطة بالإعلان — أما الباقي فيُفحص متى كان مكتوباً.
    if (botsEnabled === false && botsRequiredHooks.includes(name)) continue;

    const signature = dartFunctionSignature(roomActionsText, name);
    if (signature === null) continue; // غيابُه شأن `missingGameHooks` لا هذا.
    const { returnType } = signature;
    if (returnType === null) {
      problems.push(
        `\`${name}\` مكتوب بلا صيغة نوع يعرفها المستورد قبل اسمه — ` +
          '**لن يُوصَّل** بالغرفة المشتركة، ولن يفشل شيء. ' +
          'الأنواع المعروفة: ' + wiredReturnTypes.join(' · ') + '.',
      );
      continue;
    }
    if (!wiredReturnTypes.includes(returnType)) {
      problems.push(
        `\`${name}\` بنوع إرجاع \`${returnType}\` **لا يعرفه المستورد** — ` +
          'لن يُوصَّل، ولن يفشل شيء.',
      );
    }
  }
  return problems;
}

/**
 * صيغة نوع الإرجاع قبل اسم الدالة، أو `null` إن لم يُذكر الاسم أصلاً.
 *
 * **والفرق حاسم:** `null` تعني «الدالة غير مكتوبة» وتُترك لمن يفحص الوجود.
 * أما «مكتوبة بلا نوع معروف» فتُرجع `{returnType: null}` وهي الثقب الصامت —
 * فلا يجوز الخلط بينهما، وإلا صار الفحص يُنذر عن دوالٍّ غائبة عن اللعبة أصلاً.
 */
export function dartFunctionSignature(source, name) {
  const declaration = new RegExp(
    `(?:^|\\n)([^\\n]*?)\\b${name}\\s*\\(`,
  ).exec(source);
  if (declaration === null) return null;
  const prefix = declaration[1];
  const trimmed = prefix.trim();
  // تعليقٌ يذكر الاسم — ليس تعريفاً.
  if (
    trimmed.startsWith('///') ||
    trimmed.startsWith('//') ||
    trimmed.startsWith('*')
  ) {
    return null;
  }
  for (const type of wiredReturnTypes) {
    if (prefix.trimEnd().endsWith(type)) return { returnType: type };
  }
  return { returnType: null };
}

/**
 * أنواع الطاولات التي تعود إلى ألعاب **مستوردة**، مقروءةً من سجلّ التسجيل.
 *
 * تُقرأ من الملف لا من قائمة مكتوبة بخط اليد: القائمة المكتوبة تنسى اللعبة
 * الجديدة، فتصير الحماية منقوصة في اللحظة التي تُضاف فيها لعبة.
 */
export function importedRoomTypes(registryText) {
  const found = new Set();
  for (const match of registryText.matchAll(
    /roomType:\s*RoomTableType\.([A-Za-z0-9_]+)/g,
  )) {
    found.add(match[1]);
  }
  return [...found];
}

/**
 * كل الأسماء التي تُعرّف لعبة مستوردة: نوعها في الـenum ومعرّفها النصّي.
 *
 * **ولماذا المعرّف النصّي أيضًا؟** لأن الغرفة تقرأ نوعها من الخادم **نصًّا**
 * (`dir.room.type` في دليل المستخدمين)، فقد تُقارَن اللعبة بمعرّفها لا بنوعها.
 * وكان في المشروع موضعان يفعلان ذلك بالضبط:
 *
 * ```dart
 * 'rockPaperScissors' || 'rock-paper-scissors' => …   // حالة ميتة
 * ```
 *
 * والفحص الأول كان يبحث عن `RoomTableType.<النوع>` وحده، فمرّ هذا **وأبلغ
 * «سليم»**. ولذلك يُجمَع الاسمان هنا ويُفحَص كلاهما.
 */
export function importedGameIdentifiers(registryText) {
  const types = new Set(importedRoomTypes(registryText));
  const ids = new Set();
  for (const match of registryText.matchAll(/^\s*id:\s*'([^']+)'/gm)) {
    ids.add(match[1]);
  }
  return { types: [...types], ids: [...ids] };
}

/** يستخرج نصّ كتلة `switch` التي تبدأ عند `from` بعدّ الأقواس المعقوفة. */
function switchBlock(source, from) {
  const brace = source.indexOf('{', from);
  if (brace === -1) return null;
  let depth = 0;
  for (let i = brace; i < source.length; i += 1) {
    if (source[i] === '{') depth += 1;
    else if (source[i] === '}') {
      depth -= 1;
      if (depth === 0) return source.slice(brace, i + 1);
    }
  }
  return source.slice(brace);
}

/**
 * حراسة الغرفة المشتركة: **ألّا تعرف اسم لعبة مستوردة بعينها.**
 *
 * هذه هي القاعدة التي تجعل إضافة لعبة «بلا لمس أي ملف غرفة». وخرقها لا يظهر
 * كخطأ: يظهر كسطرين يعملان اليوم، ثم لعبة جديدة لا تعمل غداً. ولهذا تُفحص
 * آلياً لا بالمراجعة.
 *
 * خمسة فحوص، كلّها على **ملفات الواجهة المضيفة** (`lib/**` عدا `features/games`):
 *
 * 1. **تبديل مُستنفِد على `RoomTableType` بلا `_`.** إضافة قيمة إلى التعداد
 *    تكسر البناء فوراً (`non_exhaustive_switch_expression`) — وهو ما حدث فعلاً
 *    عند اختبار `probeGame`.
 * 2. **ذكر نوع طاولة لعبة مستوردة.** الغرفة المشتركة تفرّع على الألعاب
 *    المدمجة (الدردشة · كرة الهدف · ٩٩) وهذا مشروع؛ أما `rockPaperScissors`
 *    فقد صار لعبة مستوردة، وذكره هنا يعني أن الغرفة تعرف لعبة بعينها.
 * 3. **استيراد وحدة لعبة مستوردة مباشرةً.** الاستيراد المسموح:
 *    `imported_games_registry.dart` (العقد) و`imported_game_integration.dart`
 *    (القرارات). أي مسار آخر يعني تجاوز العقد.
 * 4. **ذكر اسم لعبة مستوردة نصًّا** (معرّفها مثل `'dark-island'`).
 * 5. **تبديل على نوع الطاولة وله حالة احتياطية** — أخطر من الأول، لأن البناء
 *    **ينجح**. الفحص 1 لا يراه (البناء لا يُكسر)، والفحصان 2 و4 لا يريانه إذا
 *    حُصر التبديل على الألعاب **المدمجة**، والنتيجة:
 *
 *      - اللعبة المستوردة تسقط إلى «الحالة الاحتياطية» فتُوصف بغير اسمها؛
 *      - ومن يقرأ الملف يظنّ التبديل هو الطريقة، فينسخه في ملف ثالث.
 *
 *    وهذا ليس افتراضاً — وقع فعلاً في `online_users_screen.dart`: تبديل على
 *    `RoomTableType` بأربع حالات مدمجة وحالة `default:` تُرجع «غرفة دردشة»،
 *    فكان صديق في «جزيرة الظلام» يُقرأ عليه **«في غرفة دردشة»** في شاشة
 *    «المتصلون الآن». وأبلغ `auditSharedRoom` «سليم»، لأن `_ =>` كان في
 *    `default:` ولأن `darkIsland` لم يكن مذكوراً بالاسم. أي أن `darkIsland`
 *    يمرّ من كل الفحوص الخمسة هنا، والوصف الخاطئ يمرّ معه.
 *
 *    **ولماذا يُعدّ وجود الحالة الاحتياطية دليلاً لا تبرئة؟** لأن الواجهة
 *    المضيفة كُتبت قبل استيراد أي لعبة، فقيم التبديل فيها كلها **مدمجة**.
 *    فذِكر `RoomTableType` في ملف مضيف يعني اليومَ أن اللعبة الجديدة ستسقط إلى
 *    الاحتياطي، وإن غداً — حين يضيف كاتب اللعبة اسمه — صار الملف يعرف لعبة
 *    بعينها. سدُّ هذا السقوط هو `ImportedGamesRegistry.tryResolve`، الذي يُنفَّذ
 *    قبل التبديل في `room_table_screen.dart`.
 *
 *    **والفحص لا يكتفي بالنمط العام.** «تبديل على `RoomTableType`» في ملف
 *    غرفة مشتركة مشروع ما دام يسأل السجلّ أولاً — فوجود `tryResolve` في الملف
 *    يبرّئه. التبديل في ملف **لا يعرف السجلّ** هو العلّة، لأن لا شيء يمنع
 *    اللعبة المستوردة من السقوط فيه.
 */
export function auditSharedRoom({ roomsFiles, importedTypes, importedIds = [] }) {
  const problems = [];
  const forbiddenTypes = new Set(importedTypes);
  const forbiddenLiterals = new Set([...importedTypes, ...importedIds]);

  for (const { path: filePath, text } of roomsFiles) {
    const lines = text.split('\n');

    // ── 1 · تبديل مُستنفِد على نوع الطاولة ──
    for (const match of text.matchAll(/\bswitch\s*\(/g)) {
      const block = switchBlock(text, match.index);
      if (block === null || !block.includes('RoomTableType.')) continue;
      const hasFallback = /(^|\n)\s*(?:_|default)\s*(=>|:)/.test(block);
      if (!hasFallback) {
        const line = text.slice(0, match.index).split('\n').length;
        problems.push(
          `${filePath}:${line} — تبديل على RoomTableType بلا حالة احتياطية ` +
            '(`_ =>` أو `default:`)؛ إضافة لعبة جديدة تكسر البناء. ' +
            'اقرأ من `ImportedGamesRegistry` بدل تعداد القيم.',
        );
      }
    }

    // ── 5 · تبديل على نوع الطاولة وله حالة احتياطية ──
    // الفرق عن الفحص 1 فحصٌ واحد فقط: `hasFallback`. وهو الفرق بين بناء يكسر
    // وبناء ينجح ويسقط اللعبة المستوردة صامتاً في الاحتياطي.
    if (!/\bImportedGamesRegistry\b/.test(text)) {
      for (const match of text.matchAll(/\bswitch\s*\(/g)) {
        const block = switchBlock(text, match.index);
        if (block === null || !block.includes('RoomTableType.')) continue;
        const hasFallback = /(^|\n)\s*(?:_|default)\s*(=>|:)/.test(block);
        if (!hasFallback) continue;
        const line = text.slice(0, match.index).split('\n').length;
        problems.push(
          `${filePath}:${line} — تبديل على RoomTableType بحالة احتياطية في ` +
            'ملف لا يعرف `ImportedGamesRegistry`. البناء ينجح واللعبة ' +
            'المستوردة تسقط إلى الاحتياطي فتُوصف بغير اسمها — وهو عطل صامت ' +
            'لا يُكتشف إلا بملاحظة صديق في لعبة مستوردة. اسأل ' +
            '`ImportedGamesRegistry.tryResolve(room.type)` قبل التبديل، أو ' +
            'انقل النصّ إلى مصدر واحد يستدعيه الجميع.',
        );
      }
    }

    // ── 2 · ذكر نوع طاولة لعبة مستوردة ──
    for (const type of forbiddenTypes) {
      const pattern = new RegExp(`RoomTableType\\.${type}\\b`);
      lines.forEach((line, index) => {
        if (/^\s*(\/\/|\*)/.test(line)) return;
        if (!pattern.test(line)) return;
        problems.push(
          `${filePath}:${index + 1} — الغرفة المشتركة تذكر ` +
            `RoomTableType.${type} وهو نوع لعبة **مستوردة**. ` +
            'اسأل تسجيلها عبر `ImportedGamesRegistry.byRoomType(room.type)` ' +
            'بدل ذكر النوع صراحةً.',
        );
      });
    }

    // ── 4 · ذكر اسم لعبة مستوردة **نصًّا** ──
    // الفحص السابق يرى `RoomTableType.<النوع>` وحده. لكن الغرفة تقرأ نوعها من
    // الخادم نصًّا، فالمقارنة النصّية بالاسم شكل وارد — وكان موجودًا فعلًا في
    // موضعين وأبلغ الفحص «سليم». وهذا أخطر من مجرّد عمى: الحالة الميتة تصير
    // **قدوة تُنسخ**، فيضيف كاتب اللعبة الجديدة اسمه في السطر نفسه.
    for (const name of forbiddenLiterals) {
      const pattern = new RegExp(`'${name.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')}'`);
      lines.forEach((line, index) => {
        if (/^\s*(\/\/|\*)/.test(line)) return;
        if (!pattern.test(line)) return;
        problems.push(
          `${filePath}:${index + 1} — الغرفة المشتركة تذكر اسم لعبة مستوردة ` +
            `نصًّا (\`'${name}'\`). اقرأ من \`ImportedGamesRegistry\` أو من ` +
            '`gameCatalog` بدل المقارنة بالاسم؛ وإلا لم تُخدم اللعبة الجديدة.',
        );
      });
    }

    // ── 3 · استيراد وحدة لعبة مستوردة ──
    lines.forEach((line, index) => {
      if (!/^\s*import\s/.test(line)) return;
      const match = /import\s+'([^']*games\/imported\/[^']*)'/.exec(line);
      if (!match) return;
      const allowed = [
        'imported_games_registry.dart',
        'imported_game_integration.dart',
        'imported_game_worker_endpoint.dart',
      ];
      if (allowed.some((name) => match[1].endsWith(name))) return;
      problems.push(
        `${filePath}:${index + 1} — استيراد مباشر لوحدة لعبة مستوردة ` +
          `(${match[1]}). المسموح: العقد في \`imported_games_registry.dart\` ` +
          'والقرارات في `imported_game_integration.dart`.',
      );
    });
  }

  return problems;
}

/**
 * حرّاس الذين لا يعرفهم كاتب اللعبة — تُطبع له ليقرأها لا ليفعلها.
 *
 * الفكرة: أهمّ ما في العقد ليس ما على اللعبة أن تكتبه، بل ما **لا** عليها
 * كتابته. هذه كلها موروثة من الغرفة المشتركة، وإعادة بنائها في اللعبة خطأ
 * يُنتج غرفة موازية لا تظهر في قائمة الغرف ولا تحترم الخصوصية.
 */
export const inheritedRoomCapabilities = [
  'الإنشاء والانضمام والظهور في قائمة الغرف',
  'الخصوصية: عامة · كلمة مرور · استئذان',
  'الدعوات والأصدقاء',
  'الأعضاء والحضور وفقدان الاتصال واستعادته',
  'المتفرجون',
  'الطرد والحظر وفك الحظر',
  'الملكية ونقلها',
  'كتم الصوت الفردي والإسكات ومنع الكتابة',
  'سجل الغرفة بتبويباته',
  'الدردشة النصية والرسائل الصوتية',
  'الإتاحة: الوسوم والأحجام والتباين العالي',
];

/**
 * ما يجب أن يوفّره `game_live_client.dart` — **مصدر واحد**.
 *
 * وهذه ليست تفاصيل اختيارية: الغرفة المشتركة تنادي عليها مباشرةً.
 * `getForRoom`/`disposeForRoom` تُستدعيان من `room_detail_presence.dart`،
 * و`gameStatus`/`isPlayer` يقرؤهما خطّافا `liveStatus`/`isPlayingMatch`،
 * و`botParticipant` يقرؤه «من في الغرفة». فغياب أحدها لا يُسقط البناء —
 * الغرفة تُبنى وتظهر — بل يُنتج غرفةً **تبدو سليمة ولا تعمل**، وهو أسوأ من
 * عطل صريح.
 */
const clientShapeRequirements = [
  {
    name: 'getForRoom',
    pattern: /static\s+GameLiveClient\s+getForRoom\s*\(/,
    label: 'getForRoom (عميل واحد لكل غرفة)',
  },
  {
    name: 'disposeForRoom',
    pattern: /static\s+void\s+disposeForRoom\s*\(/,
    label: 'disposeForRoom',
  },
  {
    name: 'gameStatus',
    pattern: /String\s+get\s+gameStatus\b/,
    label: 'gameStatus (يقرأه خطّاف liveStatus)',
  },
  {
    name: 'isPlayer',
    pattern: /bool\s+isPlayer\s*\(/,
    label: 'isPlayer (يقرأه خطّاف isPlayingMatch)',
  },
  {
    name: 'botParticipant',
    pattern: /Map<String,\s*dynamic>\?\s+get\s+botParticipant\b/,
    label: 'botParticipant',
  },
];

/**
 * عيوب **شكل العميل** — تُفحص للحزمة الجديدة وللمثال المرجعي معاً.
 *
 * وسبب وجودها هنا لا في الفاحص: العيوب نفسها تنطبق على الحزمة وعلى المثال، ولو
 * كُتبت مرّتين لانحرف أحدهما. والمثال المرجعي هو ما ينسخه كل كاتب لعبة، فعيبه
 * يتكاثر بعدد الألعاب القادمة. وكونها **خالصة** يجعل تكذيبها ممكناً بلا لمس
 * ملفات المشروع.
 *
 * والقاعدة التي تحميها: **العميل ملك الغرفة لا اللوحة.** الغرفة المشتركة تفتحه
 * عبر `ensureConnection` وتُغلقه عبر `disposeForRoom`؛ فلو أنشأت اللوحة عميلاً
 * خاصاً بها لصار للغرفة اتصالان وحالتان متناقضتان، ولو أغلقته لقطع الاتصال
 * الذي تعتمد عليه الغرفة نفسها.
 */
export function clientShapeProblems({ panel, client }) {
  const problems = [];

  if (panel !== null) {
    // `dart:async` لا تُصدّره Flutter: استخدامه بلا استيراده خطأ بناء مؤكَّد.
    const usesAsync =
      /\bStreamSubscription\b|\bunawaited\s*\(|\bCompleter\b/.test(panel);
    if (usesAsync && !/import\s+'dart:async'/.test(panel)) {
      problems.push(
        'flutter/game_panel.dart يستعمل StreamSubscription/unawaited بلا ' +
          "`import 'dart:async';` — وFlutter لا تُصدّر dart:async، فالبناء يسقط.",
      );
    }
    if (/GameLiveClient\s*\(\s*room:/.test(panel)) {
      problems.push(
        'flutter/game_panel.dart يُنشئ GameLiveClient بنفسه. استعمل ' +
          '`GameLiveClient.getForRoom(widget.room)` وإلا صار للغرفة اتصالان ' +
          'وحالتان متناقضتان.',
      );
    }
    if (/_client\.dispose\s*\(/.test(panel)) {
      problems.push(
        'flutter/game_panel.dart يُغلق العميل بنفسه. العميل ملك شاشة الغرفة ' +
          'تُغلقه عبر `disposeForRoom`؛ إغلاقه هنا يقطع الاتصال الذي تعتمد ' +
          'عليه الغرفة نفسها.',
      );
    }
    if (/\b_client\.connect\s*\(/.test(panel)) {
      problems.push(
        'flutter/game_panel.dart يستدعي _client.connect() مباشرة. استعمل ' +
          '`_client.ensureConnected()` لمنع فتح اتصال WebSocket مكرر لنفس الغرفة.',
      );
    }
    // **ونتيجة المباراة: نافذة النظام وصوتها (ع١٦).**
    // **وهي في هذا الموضع لا في الفاحص وحده:** العيب نفسه ينطبق على الحزمة
    // الجديدة **وعلى المثال المرجعي** الذي ينسخه كل كاتب لعبة. فلو بقي المثال
    // بلا ربط، تكاثر النقص بعدد الألعاب القادمة ولم يكشفه أي فحص — وهذا هو
    // الغرض المُعلَن لهذه الدالة (انظر شرحها أدناه).
    problems.push(...matchResultProblems(panel));
  }

  if (client === null) {
    problems.push('لا يوجد flutter/game_live_client.dart.');
    return problems;
  }
  if (/\bconnect\s*\([^)]*\)\s*(?:async\s*)?\{/.test(client) && !/\bisConnected\b/.test(client)) {
    problems.push(
      'flutter/game_live_client.dart لا يتحقق من `isConnected` داخل `connect()`. ' +
        'يجب إضافة `if (isConnected) return;` لمنع فتح اتصالات مكررة.',
    );
  }
  for (const { pattern, label } of clientShapeRequirements) {
    if (!pattern.test(client)) {
      problems.push(`flutter/game_live_client.dart لا يوفّر ${label}.`);
    }
  }
  problems.push(...connectionReentrancyProblems({ client }));
  return problems;
}

/**
 * **الجمود الذاتي في الاتصال** — عطل صامت لا يراه أي فحص بنيوي.
 *
 * الحارس الفعلي (منع فتح مقبسين للغرفة نفسها) يعيش في `connect()`. فإذا أنشأت
 * `ensureConnected` حارساً خاصاً بها **ثم** انتظرت `connect()`، قرأت `connect()`
 * حارس `ensureConnected` في شرطها الأول وأعادت `future` **الحارس نفسه** بلا أن
 * تفتح مقبساً — وهو الـfuture الذي لا تُكمله `ensureConnected` إلا بعد أن يعود
 * نداؤها. فينتج انتظار دائري:
 *
 *     await ensureConnected()  ←  لا يعود أبداً
 *         └── await connect()  ←  يُعيد الحارس الذي لم يُكمَل بعد
 *
 * ونتيجته المقيسة على لعبة حقيقية (جزيرة الظلام): العميل لا يتّصل أصلاً، فلا
 * تُقرأ لقطة ولا يُرسَل `add_bot` ولا `start` — «البوتات لا تُضاف واللعبة لا
 * تبدأ» — واللوحة تبقى على «جارٍ الاتصال» بلا خطأ واحد في أي سجلّ.
 *
 * **والمعيار:** `ensureConnected` دالة تفويض لا دالة إدارة. تُنشئ Completer
 * وتنتظر `connect()` في الوقت نفسه = العطل. والحارس في `connect()` وحدها.
 *
 * ولماذا فحص نصّي لا اختبار تشغيلي؟ لأن الفاحص يعمل قبل الاستيراد على حزمة
 * **لا تُبنى** بعد؛ واختبار الجمود يحتاج تشغيل Dart. فالاثنان مطلوبان: هذا
 * يمنع الاستيراد، واختبار الانحدار في الحزمة يمنع التراجع.
 */
export function connectionReentrancyProblems({ client }) {
  const problems = [];
  if (typeof client !== 'string') return problems;
  const body = dartFunctionBody(client, 'ensureConnected');
  // غياب `ensureConnected` يرفضه فحص المفاتيح في موضع آخر — لا نكرّر الرسالة.
  if (body === null) return problems;
  const createsGuard = /\bCompleter\s*</.test(body);
  const awaitsConnect = /\bawait\s+(?:this\.)?connect\s*\(/.test(body);
  if (createsGuard && awaitsConnect) {
    problems.push(
      'flutter/game_live_client.dart: `ensureConnected` تُنشئ Completer وتنتظر ' +
        '`connect()` في الوقت نفسه. و`connect()` تملك حارس النداء المتكرر، فتقرأ ' +
        'الحارس الذي وضعته `ensureConnected` قبل ندائها وتُعيد الـfuture نفسه بلا ' +
        'أن تفتح مقبساً — فيُنتظر أبداً: لا `add_bot` ولا `start` يُرسلان، واللوحة ' +
        'تبقى على «جارٍ الاتصال» بلا خطأ في السجلّ. اجعل `ensureConnected` تفويضاً ' +
        'وحده: `await connect(spectator: spectator);`، وأبقِ الحارس داخل `connect`.',
    );
  }
  return problems;
}

/**
 * **هوية المستخدم الحالي** — الفخّ الذي يقع فيه كل كاتب لعبة تقريباً.
 *
 * خطّافات الغرفة المشتركة تُنادى بـ`Room` وحده: لا `currentUserId` في
 * `ensureConnection` ولا في `events` ولا في `liveStatus`. فيحتاج كاتب اللعبة
 * اسماً يُنشئ به العميل، وأقرب اسم في متناوله هو `room.ownerId` — فيكتبه.
 *
 * **وهو صحيح للمالك وحده، وبالمصادفة.** الخادم لا يثق بالحمولة: يأخذ هوية
 * العضو من رمز Firebase (`x-gameplanet-authenticated-uid`) ويرفض أي `join`
 * يحمل `userId` آخر بـ`identity_mismatch`. فينشأ عميلٌ بهوية المالك لكل عضو
 * آخر، ولا ينضمّ إلى المباراة إلا المالك. ونتيجته على حسابين — وهو فحص
 * إلزامي في كل حزمة — أن اللاعب الثاني لا لقطة له ولا بوت، ثم يفشل `start`
 * بـ`invalid_start_setup` لأن الخادم يطالب بأن تشمل قائمة البدء **كل** من
 * يعرفه، وهو لا يعرف من لم ينضمّ.
 *
 * **والمعيار:** من يشتقّ هويةً بنفسه يجب أن يسأل **المصادقة** أولاً
 * (`FirebaseAuth.instance.currentUser`)، ويكون `room.ownerId` رجوعاً احتياطياً
 * لا أصلاً. ولا يُشترط اسم الدالة، بل سلوكها: أي دالة في اسمها `currentUser`
 * تُعيد `room.ownerId` بلا أن تذكر المصادقة = العطل.
 */
export function currentUserIdentityProblems({ roomActions }) {
  const problems = [];
  if (typeof roomActions !== 'string') return problems;

  // نداء صريح بالهوية الخاطئة — أوضح شكل للعطل.
  if (/currentUserId\s*:\s*room\.ownerId\b/.test(roomActions)) {
    problems.push(
      'room_actions.dart يُنشئ العميل بـ`currentUserId: room.ownerId`. وهذا ' +
        'صحيح للمالك وحده: الخادم يأخذ الهوية من رمز Firebase ويرفض `join` ' +
        'بغيرها بـ`identity_mismatch`، فلا ينضمّ أحد سوى المالك. استعمل ' +
        '`FirebaseAuth.instance.currentUser?.uid`.',
    );
  }

  const consultedAuth = /FirebaseAuth\s*\.\s*instance\s*\.\s*currentUser/.test(
    roomActions,
  );
  if (consultedAuth) return problems;

  // دالة اشتقاق هوية تُعيد المالك بلا سؤال المصادقة.
  for (const match of roomActions.matchAll(
    /(?:^|\n)[^\n]*\b([A-Za-z_][A-Za-z0-9_]*currentUser[A-Za-z0-9_]*)\s*\(/g,
  )) {
    const name = match[1];
    const body = dartFunctionBody(roomActions, name);
    if (body === null) continue;
    if (/room\.ownerId\b/.test(body)) {
      problems.push(
        `room_actions.dart: \`${name}\` تُعيد هوية من \`room.ownerId\` بلا سؤال ` +
          'المصادقة. الخادم يعرف هوية العضو من رمز Firebase وحده ويرفض أي ' +
          '`join` بغيرها، فينشأ عميلٌ بهوية المالك لكل عضو آخر ولا ينضمّ إلا ' +
          'المالك — ثم يفشل `start` بـ`invalid_start_setup`. اسأل ' +
          '`FirebaseAuth.instance.currentUser?.uid` واجعل `room.ownerId` ' +
          'رجوعاً احتياطياً.',
      );
      break;
    }
  }
  return problems;
}

/**
 * **أوامر الغرفة** — أوامر الخادم التي تناديها الشاشة المشتركة مباشرةً.
 *
 * وهي المهمّة هنا لا كل أوامر اللعبة: أخطاء المناورة داخل المباراة
 * (`wall_collision` · `invalid_move` · `out_of_cards`) تُعرَض في **لوحة اللعبة**
 * ولها قاموسها هناك. أما هذه فتُنادى من قائمة الغرفة — وبوتٌ لا يُضاف بلا كلمة
 * هو عطل يقع والمستخدم ينظر إلى قائمة الغرفة لا إلى اللوحة.
 */
const roomCommandHandlers = [
  'join',
  'startMatch',
  'startGame',
  'start',
  'addBot',
  'removeBot',
  'banBot',
  'kickBot',
  'unbanBot',
  'replacePlayer',
];

/** أسماء أوامر الغرفة كما تصل من العميل — بصيغتَي التسمية في هذا المشروع. */
const roomCommandLabels = [
  'join',
  'start',
  'start_game',
  'start_match',
  'add_bot',
  'addBot',
  'remove_bot',
  'removeBot',
  'kick_bot',
  'kickBot',
  'ban_bot',
  'banBot',
  'unban_bot',
  'unbanBot',
  'replace_player',
  'replacePlayer',
];

/**
 * جسم دالة/طريقة JavaScript **بتعريفها لا بموضع ندائها**.
 *
 * ولهذا لا يُعاد استعمال `dartFunctionBody` هنا: بحثه عن `name(` يقع أولاً
 * على سطر التوجيه `case "addBot": return this.addBot(socket, payload);` —
 * فيبدأ «الجسم» من سطر التوجيه وينتهي عند أول `{` بعده، أي **قبل تعريف الدالة
 * كلها**. ونتيجته المقيسة أن `addBot` بدت بلا أي رمز خطأ وهي تحمل أربعة،
 * فمرّ العطل الصامت من الحارس الذي كُتب ليمنعه.
 */
export function jsMethodBody(source, name) {
  const declaration = new RegExp(
    `(?:^|\\n)[ \\t]*(?:async[ \\t]+)?(?:static[ \\t]+)?\\b${name}[ \\t]*\\([^)\\n]*\\)[ \\t]*\\{`,
  ).exec(source);
  if (!declaration) return null;
  const lineStart = declaration[0].startsWith('\n')
    ? declaration.index + 1
    : declaration.index;
  const lineEnd = source.indexOf('\n', lineStart);
  const line = source.slice(
    lineStart,
    lineEnd === -1 ? source.length : lineEnd,
  );
  if (/^[ \t]*(\/\/|\*)/.test(line)) return null;
  // القوس الفاتح هو **آخر محرف في المطابقة** — لا أول قوس بعدها.
  //
  // وكان `indexOf('{', end)`، فيقع على أول قوس **داخل** الجسم (`if (...) {`)
  // ويتوقف التوازن عنده: تُقرأ دالة `join` بطول سطر واحد وتُقال «سليمة» بينما
  // فيها سبعة رموز خطأ. والفحص الذي يقرأ جزءاً من الدالة يقول عنها سليمة.
  const brace = declaration.index + declaration[0].length - 1;
  if (source[brace] !== '{') return null;
  let depth = 0;
  for (let i = brace; i < source.length; i += 1) {
    if (source[i] === '{') depth += 1;
    else if (source[i] === '}') {
      depth -= 1;
      if (depth === 0) return source.slice(brace, i + 1);
    }
  }
  return null;
}

/**
 * مقطع `case '<label>':` من موجّه الرسائل — **بحدّه لا بالبحث عن أقواس.**
 *
 * وسببه أن حجر ورقة مقص (اللعبة المرجعية المنشورة) لا تفصل أوامر الغرفة في
 * دوال: كل المنطق داخل `switch` واحد في `handleMessage`. فالاقتصار على استخراج
 * الدوال يعيد **صفر رموز** عن لعبة كاملة — أي بوابة تقول «سليم» لأنها لم تقرأ
 * شيئاً. وهذا أسوأ من غياب البوابة.
 */
export function jsCaseBlock(source, label) {
  const head = new RegExp(
    `(?:^|\\n)[ \\t]*case[ \\t]*["'\`]${label}["'\`][ \\t]*:`,
  ).exec(source);
  if (!head) return null;
  const from = head.index + head[0].length;
  const rest = source.slice(from);
  const next = /(?:^|\n)[ \t]*(?:case[ \t]*["'`]|default[ \t]*:)/.exec(rest);
  return next ? rest.slice(0, next.index) : rest;
}

/** رموز الخطأ داخل نصّ ما، بالصيغتين المستعملتين في خوادم هذا المشروع. */
function errorCodesIn(text) {
  const codes = new Set();
  if (typeof text !== 'string') return codes;
  for (const match of text.matchAll(
    /sendError\(\s*[^,()]+,\s*["'`]([a-z0-9_]+)["'`]/g,
  )) {
    codes.add(match[1]);
  }
  for (const match of text.matchAll(
    /type:\s*["'`]error["'`][\s\S]{0,240}?message:\s*["'`]([a-z0-9_]+)["'`]/g,
  )) {
    codes.add(match[1]);
  }
  return codes;
}

/** رموز الخطأ التي يرسلها خادم اللعبة على أوامر الغرفة وحدها. */
export function roomCommandErrorCodes(workerText) {
  const codes = new Set();
  if (typeof workerText !== 'string') return codes;
  for (const handler of roomCommandHandlers) {
    for (const code of errorCodesIn(jsMethodBody(workerText, handler))) {
      codes.add(code);
    }
  }
  for (const label of roomCommandLabels) {
    for (const code of errorCodesIn(jsCaseBlock(workerText, label))) {
      codes.add(code);
    }
  }
  return codes;
}

/** رموز الخطأ التي يترجمها العميل في ذيل `announcementFor` (بعد بوابة `error`). */
function announcedErrorCodes(clientText) {
  const body = dartFunctionBody(clientText, 'announcementFor');
  if (body === null) return null;
  // بوابة `if (type != 'error') return null;` تفصل أسماء الأحداث عن رموز
  // الخطأ. ولو لم توجد لاختلطت أسماء الأحداث (`botAdded`) برموز الأخطاء.
  const marker = body.lastIndexOf("!= 'error'");
  const region = marker === -1 ? body : body.slice(marker);
  const codes = new Set();
  for (const match of region.matchAll(/["'`]([a-z0-9_]+)["'`]\s*=>/g)) {
    codes.add(match[1]);
  }
  for (const match of region.matchAll(/case\s+["'`]([a-z0-9_]+)["'`]\s*:/g)) {
    codes.add(match[1]);
  }
  return codes;
}

/**
 * **كل خطأ يرسله الخادم على أمر غرفة يجب أن يُقال، ولا مفتاح ميت.**
 *
 * العطل المقيس (جزيرة الظلام): `addBot` في الخادم يردّ
 * `maximum_players_reached` و`no_available_bot`، و`join` يردّ `room_full`،
 * و`replacePlayer` يردّ `replacement_not_eligible` — ولا واحد منها في قاموس
 * `announcementFor`. فيضغط المالك «إضافة بوت» فلا يُضاف بوت **ولا يُسمع شيء**:
 * لا رسالة ولا صوت. وهذا هو نفس صنف العطل الذي أبلغ عنه المستخدم («البوتات لا
 * تُضاف») — عطل صامت لا يظهر في أي سجلّ.
 *
 * **والاتجاه الثاني مهم بالقدر نفسه: المفتاح الميت.** كان القاموس يعالج
 * `match_full` بينما الخادم لا يرسله أبداً (يرسل `room_full`) — أي أن مفتاحاً
 * واحداً من ثلاثة عشر كان زينة، وكُتب على أساس أنه يحمي. ومفتاحٌ يُظنّ أنه
 * يحمي وهو لا يُنادَى أسوأ من غيابه، لأنه يمنع البحث عن الفجوة الحقيقية.
 *
 * ولماذا يُقرأ `clientSources` كلها؟ لأن رمزاً مثل `dark_island_auth_required`
 * **يرميه العميل نفسه** (`StateError` في `game_live_client.dart`) ولا يرسله
 * الخادم. فلو حكمنا عليه من نصّ الخادم وحده لكان «مفتاحاً ميتاً» وهو حيّ.
 */
export function announcementCoverageProblems({
  worker,
  client,
  clientSources = [],
}) {
  const problems = [];
  if (typeof client !== 'string') return problems;

  const announced = announcedErrorCodes(client);
  // غياب `announcementFor` يرفضه فحص المفاتيح في موضع آخر.
  if (announced === null) return problems;

  const emitted = roomCommandErrorCodes(worker);
  const allWorkerText = [worker, ...clientSources].join('\n');

  const missing = [...emitted].filter((code) => !announced.has(code)).sort();
  if (missing.length > 0) {
    problems.push(
      `room_actions.dart: رموز خطأ يرسلها الخادم على أوامر الغرفة ولا يترجمها ` +
        `\`announcementFor\` — ${missing.join(' · ')}. ونتيجتها فشل صامت: ` +
        'المستخدم يضغط الزرّ فلا يحدث شيء ولا يُسمع سبب. أضف لكل رمز نصّاً في ' +
        'مقطع الأخطاء (بعد بوابة `if (type != \'error\')`).',
    );
  }

  // المفتاح الميت: يُترجَم ولا يرسله الخادم ولا يُنتجه العميل.
  const announcementBody = dartFunctionBody(client, 'announcementFor') ?? '';
  const outsideAnnouncement = [client.replace(announcementBody, ''), ...clientSources]
    .join('\n');
  const dead = [...announced]
    .filter(
      (code) =>
        !allWorkerText.includes(code) && !outsideAnnouncement.includes(code),
    )
    .sort();
  if (dead.length > 0) {
    problems.push(
      `room_actions.dart: \`announcementFor\` تترجم رموزاً لا يرسلها الخادم ` +
        `ولا ينتجها العميل — ${dead.join(' · ')}. والمفتاح الميت أخطر من الغياب: ` +
        'يُظنّ أن الحالة مغطّاة فلا يُبحث عن الرمز الحقيقي. أزل المفتاح أو صحّحه ' +
        'إلى الرمز الذي يرسله الخادم فعلاً.',
    );
  }
  return problems;
}

/**
 * **الخطّاف الذي لا يفعل شيئاً أسوأ من غيابه.**
 *
 * الغرفة تعرض «إيقاف اللعبة» و«إيقاف مؤقت» **بشرط وجود الخطّاف وحده**
 * (`ImportedGameIntegration.shouldOfferLiveControls` يفحص `hasStopGame`، و
 * `shouldOfferPauseControl` يفحص `hasPauseGame && hasResumeGame`). فحزمة
 * تُسجّل `pauseGame() {}` فارغة تُنتج زرّاً يعمل بالكامل… ولا يوقف شيئاً.
 *
 * والأسوأ أن الشاشة **تُعلن النجاح** بعد النداء: «تم إيقاف اللعبة مؤقتاً.
 * يمكنكم التحدث مع بقاء النتيجة.» فالمستخدم يسمع تأكيداً كاذباً والمباراة
 * مستمرة. وغياب الخطّاف أصلاً يمنع الزرّ ويقول الحقيقة بالصمت.
 *
 * والمعيار: خطّاف مسجَّل يجب أن يُنفّذ شيئاً. جسمٌ فارغ أو تعليق فقط = عطل.
 */
export function inertCommandHookProblems({ roomActions }) {
  const problems = [];
  if (typeof roomActions !== 'string') return problems;
  for (const name of ['stopGame', 'pauseGame', 'resumeGame']) {
    const body = dartFunctionBody(roomActions, name);
    if (body === null) continue;
    // قوس الجسم هو **ما يلي قائمة المعاملات**، لا أول قوس في النصّ.
    //
    // و`void pauseGame({required Room room}) {}` يبدأ فيه القوس الأول داخل
    // المعاملات نفسها، فقراءة «الجسم» من أول قوس تقرأ التوقيع وتقول «غير فارغ»
    // عن دالة فارغة تماماً — أي أن الفحص كان يعطي شهادة نظافة للعطل الذي كُتب له.
    const openParen = body.indexOf('(');
    if (openParen === -1) continue;
    let depth = 0;
    let closeParen = -1;
    for (let i = openParen; i < body.length; i += 1) {
      if (body[i] === '(') depth += 1;
      else if (body[i] === ')') {
        depth -= 1;
        if (depth === 0) {
          closeParen = i;
          break;
        }
      }
    }
    if (closeParen === -1) continue;
    const openBrace = body.indexOf('{', closeParen);
    if (openBrace === -1) continue; // دالة سهمية بتعبير — تنفّذ شيئاً بالضرورة.
    const closeBrace = body.lastIndexOf('}');
    if (closeBrace <= openBrace) continue;
    const inner = body.slice(openBrace + 1, closeBrace);
    const withoutComments = inner
      .replace(/\/\/[^\n]*/g, '')
      .replace(/\/\*[\s\S]*?\*\//g, '');
    if (withoutComments.trim().length === 0) {
      problems.push(
        `room_actions.dart: \`${name}\` مسجَّلة لكن جسمها فارغ. والغرفة تعرض ` +
          `الزرّ بمجرّد وجودها، ثم **تعلن النجاح** بعد ندائها — فيسمع المستخدم ` +
          `تأكيداً كاذباً ولا يتغيّر شيء. إما أن تُنفّذ الأمر فعلاً، أو تُحذف ` +
          `وتُفصل من التسجيل فيصمت الزرّ ويقول الغيابُ الحقيقة.`,
      );
    }
  }
  return problems;
}

/**
 * مفاتيح التسجيل المكتوبة في نصّ ما — **بالمسافة البادئة لا بالنمط.**
 *
 * قالب التسجيل يكتب مفتاحه على ستّ مسافات، أما وسائط الدوال الداخلية
 * (`room: room,` · `context: context,`) فعلى اثنتي عشرة. وتجاهل هذا يعني أن
 * الفحص يطالب العقد بمعاملات `room` و`context` — وهي وسائط لا مفاتيح — فينتج
 * ضجيج يدفع إلى تعطيل الفحص، وهو أسوأ من غيابه.
 */
function registrationKeysIn(text) {
  const keys = new Set();
  for (const match of text.matchAll(/(?:^|\n) {6}([a-zA-Z][A-Za-z0-9]*)\s*:/g)) {
    keys.add(match[1]);
  }
  return keys;
}

/**
 * المفاتيح التي يكتبها المستورد في كتلة التسجيل.
 *
 * **والخطّافات الاختيارية لا تُقرأ بالمسافة البادئة.** فهي مكتوبة داخل
 * `wire('name', \`      key: ...\`)`، أي أن المفتاح لا يبدأ السطر — فيفوت فحصَ
 * البادئة **بصمت**. وكان ذلك يجعل الحراسة عمياء عن كل الخطّافات الاختيارية وهي
 * تُبلغ «سليم».
 *
 * **واسم `wire` ليس المفتاح المكتوب، ولا يجب أن يكون.** فـ`wire` يأخذ اسم
 * **دالة اللعبة** في `room_actions.dart` (`showGameAddBot`) والقالب يكتب
 * **مفتاح التسجيل** (`showAddBot`) — والاثنان مختلفان بحكم التصميم في موضع
 * واحد على الأقل. فمطالبتهما بالتشابه تُنتج بلاغاً كاذباً عن مشروع سليم،
 * وبلاغ كاذب واحد يكفي لتعطيل الفحص كلّه. الصواب أن يُفحص **التوصيل**:
 * أن القالب يكتب المفتاح، وأنه يستدعي الدالة التي وُصل بها فعلاً.
 */
function importerRegistrationKeys(importerText) {
  const start = importerText.indexOf('ImportedGameRegistration(');
  const end = importerText.indexOf("'Flutter registrations',");
  if (start === -1 || end === -1 || end < start) return null;
  const template = importerText.slice(start, end);

  const optStart = importerText.indexOf('function optionalHookWiring(');
  const optEnd = optStart === -1 ? -1 : importerText.indexOf('\n}\n', optStart);
  const optional = optStart === -1 || optEnd === -1
    ? ''
    : importerText.slice(optStart, optEnd);

  const keys = registrationKeysIn(template);
  const wireNames = new Set();
  const problems = [];

  const head = /(?:wire|bots)\(\s*'([A-Za-z][A-Za-z0-9]*)'\s*,\s*`/g;
  for (const match of optional.matchAll(head)) {
    const wireName = match[1];
    wireNames.add(wireName);
    const bodyStart = match.index + match[0].length;
    const bodyEnd = optional.indexOf('`', bodyStart);
    const body = optional.slice(bodyStart, bodyEnd === -1 ? optional.length : bodyEnd);

    const emitted = /^\s*([A-Za-z][A-Za-z0-9]*)\s*:/.exec(body);
    if (emitted === null) {
      problems.push(
        `\`wire('${wireName}', ...)\` لا يكتب مفتاحاً في بداية القالب — ` +
          'الخطّاف موصول إلى لا شيء.',
      );
      continue;
    }
    keys.add(emitted[1]);

    // القالب يكتب `${alias}.<wireName>(` — فإن اختلف الاسم استُدعيت دالة
    // أخرى، ومرّ الفحص لأن الاسم الأول موجود. وهذا عطل صامت بعينه.
    if (!body.includes(`.${wireName}(`)) {
      problems.push(
        `\`wire('${wireName}', ...)\` يكتب \`${emitted[1]}:\` لكنه يستدعي ` +
          `دالة أخرى — المفتاح موصول إلى غير ما أُعلن.`,
      );
    }
  }
  return { keys, wireNames, problems };
}

/** معاملات باني `ImportedGameRegistration`، وميّز الواجبة منها. */
function registrationParameters(registryText) {
  const start = registryText.indexOf('const ImportedGameRegistration({');
  if (start === -1) return null;
  const end = registryText.indexOf('});', start);
  if (end === -1) return null;
  const block = registryText.slice(start, end);
  const all = new Set();
  const required = new Set();
  for (const match of block.matchAll(
    /(?:^|\n)\s*(required\s+)?this\.([a-zA-Z][A-Za-z0-9]*)/g,
  )) {
    all.add(match[2]);
    if (match[1]) required.add(match[2]);
  }
  return { all, required };
}

/**
 * كتلة تسجيل حجر ورقة مقص — اللعبة المرجعية التي يجب أن تكون كاملة.
 *
 * البداية من **بداية السطر** لا من موضع `id:`، وإلا فُقد المفتاح الأول: مفتاح
 * التسجيل يُطابق بمسافة بادئة في أوّل السطر، وقطعة تبدأ في وسط السطر تُسقطه
 * فيُبلَّغ عن نقص وهمي في `id`.
 *
 * **والنهاية عند أول تسجيل تالٍ، لا عند علامة الإدراج.** فالمستورد يُدرج
 * اللعبة الجديدة **قبل** العلامة، أي أن كل لعبة مستوردة تقع بين حجر ورقة مقص
 * والعلامة. ولو امتدّت الشريحة إلى العلامة لضمّت كل الألعاب المستوردة، فصار
 * حذف خطّاف من اللعبة المرجعية غير مرئي — لأن لعبة أخرى تُوصّله. وقد حدث هذا
 * فعلاً بعد أول استيراد، ولم يكشفه إلا التكذيب.
 */
function referenceRegistration(registryText) {
  const anchor = registryText.indexOf("id: 'rock-paper-scissors'");
  if (anchor === -1) return null;
  const lineStart = registryText.lastIndexOf('\n', anchor) + 1;

  const candidates = [
    registryText.indexOf('ImportedGameRegistration(', anchor),
    registryText.indexOf('// GAME_IMPORT:REGISTRATIONS', anchor),
  ].filter((index) => index !== -1);
  const end = candidates.length === 0
    ? registryText.length
    : Math.min(...candidates);

  return registryText.slice(lineStart, end);
}

/**
 * حراسة **التوصيل** لا النوايا: أن كل ما يكتبه المستورد له مقابل في العقد،
 * وأن كل معامل **واجب** في العقد يكتبه المستورد، وأن اللعبة المرجعية تسلك
 * العقد كاملاً.
 *
 * وهذا هو العطل الذي لا يظهر في أي اختبار تشغيلي: المستورد يكتب `foo:` في
 * التسجيل و`ImportedGameRegistration` لا تعرف `foo` ⇒ البناء يسقط في
 * `imported_games_registry.dart` — **ملف مشترك** — أي أن إضافة لعبة تمنع بناء
 * كل الألعاب. ويُكتشف بعد الاستيراد، بعد أن يكون قد كُتب.
 *
 * والفحص الثالث هو الأهم على المدى الطويل: لعبة مرجعية ناقصة العقد تصير
 * مثالاً يحتذى به، فينسخ كل كاتب لعبة جديدة النقص نفسه.
 */
export function auditContractWiring({ importerText, registryText }) {
  const problems = [];

  const written = importerRegistrationKeys(importerText);
  if (written === null) {
    return ['لم أجد قالب التسجيل في `tool/import_game_package.mjs` — الفحص نفسه معطّل.'];
  }
  const declared = registrationParameters(registryText);
  if (declared === null) {
    return ['لم أجد باني `ImportedGameRegistration` في السجلّ — الفحص نفسه معطّل.'];
  }

  for (const problem of written.problems) problems.push(problem);

  for (const key of [...written.keys].sort()) {
    if (!declared.all.has(key)) {
      problems.push(
        `المستورد يكتب \`${key}:\` في التسجيل ولا يقابله معامل في ` +
          '`ImportedGameRegistration` — البناء يسقط في ملف مشترك يمنع كل الألعاب.',
      );
    }
  }
  for (const key of [...declared.required].sort()) {
    if (!written.keys.has(key)) {
      problems.push(
        `\`${key}\` معامل **واجب** في العقد ولا يكتبه المستورد — كل لعبة ` +
          'مستوردة لن تُبنى.',
      );
    }
  }

  // كل خطّاف إلزامي يجب أن يكون **موصولاً** في التسجيل، لا أن يكون اسمه في
  // العقد فقط. فحذف سطر من القالب يُنتج لعبة تُبنى وتُستورَد ثم لا تفعل شيئاً
  // عند التشغيل — بلا خطأ واحد في البناء.
  for (const hook of requiredGameHooks) {
    const key = hookRegistrationKeys[hook];
    if (key === undefined) {
      problems.push(
        `\`${hook}\` في قائمة الإلزام ولا مقابل له في \`hookRegistrationKeys\` ` +
          '— الفحص أعمى عنه.',
      );
    } else if (!written.keys.has(key)) {
      problems.push(
        `\`${hook}\` إلزامي ولا يُوصَّل في التسجيل (المفتاح المنتظر: ` +
          `\`${key}\`) — اللعبة تُبنى ثم لا تعمل، بلا خطأ في البناء.`,
      );
    }
  }
  for (const hook of botsRequiredHooks) {
    if (!written.wireNames.has(hook)) {
      problems.push(
        `\`${hook}\` خطّاف بوتات ولا يوصّله المستورد — البوتات تُضاف ولا ` +
          'يراها أحد ولا يمكن طردها.',
      );
    }
  }

  const reference = referenceRegistration(registryText);
  if (reference === null) {
    problems.push('لم أجد تسجيل `rock-paper-scissors` في السجلّ.');
    return problems;
  }
  const referenceKeys = registrationKeysIn(reference);
  for (const key of [...written.keys].sort()) {
    if (!referenceKeys.has(key)) {
      problems.push(
        `تسجيل \`rock-paper-scissors\` لا يوصّل \`${key}\` — اللعبة المرجعية ` +
          'ناقصة العقد، فينسخ كل كاتب لعبة جديدة النقص نفسه.',
      );
    }
  }

  return problems;
}

/**
 * حراسة **المطالبة الجاهزة** (`GAME_PACKAGE_PROMPT.md`).
 *
 * المطالبة صارت الواجهة بين صاحب المشروع وأي وكيل خارجي. وهي **وثيقة** لا
 * يقرؤها المصرّف: إن تغيّر العقد (خطّاف جديد · مفتاح تسجيل جديد · شرط شكل
 * عميل) بقيت المطالبة على حالها، وكل لعبة تُطلب من وكيل خارجي تفشل عنده —
 * بعيداً عن الكود الذي تغيّر. **ولا شيء يشكو: الوثيقة تُقرأ كسليمة.**
 *
 * وهذا نفس صنف «ميزة نصف موصولة» لكن في الاتجاه المعاكس: الكود سليم
 * والوثيقة تكذب. فالفحص هنا **اتجاهي** — من العقد إلى المطالبة لا العكس.
 */
export function auditPromptContract({ promptText, importerText = '' }) {
  const problems = [];
  if (typeof promptText !== 'string' || promptText.length === 0) {
    return ['لم أقرأ `GAME_PACKAGE_PROMPT.md` — الفحص نفسه معطّل.'];
  }

  // **نهايات الأسطر تُوحَّد قبل أي فحص — وإلا عُطِّل حصر الجدول صامتاً.**
  //
  // العطل المقيس: المطالبة المكتوبة على ويندوز نهايات أسطرها `\r\n`، وحصر
  // نهاية الجدول أدناه يبحث عن `\n\n`. ولا وجود لـ`\n\n` في ملف CRLF إطلاقاً
  // (بل `\r\n\r\n`)، فيُرجِع `indexOf` القيمة `-1`، ويُقرأ الجدول **ممتدّاً إلى
  // نهاية الملف**. والنتيجة المقيسة على `gameplanet games promt.txt`: مقتطف
  // مفحوص طوله ١٠٨٢١ حرفاً بدل ٦٤٤ — والصفوف الاثنا عشر استُخرجت سليمة
  // **بالمصادفة** لأن ما بعد الجدول لا يحمل النمط `` `اسم` | `اسم` ``. فأي نصّ
  // يُضاف لاحقاً بهذا النمط يُحتسب صفّاً في الجدول بلا أن يشكو شيء.
  //
  // والتوحيد هنا لا يمسّ المعنى: المقارنات كلها نصّية لا تعتمد على `\r`.
  const prompt = promptText.replaceAll('\r\n', '\n');

  // ── ١ · كل خطّاف إلزامي مذكور بالاسم ──
  for (const hook of [...requiredGameHooks, ...botsRequiredHooks]) {
    if (!prompt.includes(hook)) {
      problems.push(
        `المطالبة لا تذكر الخطّاف الإلزامي \`${hook}\` — وكيل خارجي لن يكتبه.`,
      );
    }
  }

  // ── ٢ · كل مفتاح تسجيل مذكور ──
  for (const [fn, key] of Object.entries(hookRegistrationKeys)) {
    if (!prompt.includes(key)) {
      problems.push(
        `المطالبة لا تذكر مفتاح التسجيل \`${key}\` (مقابل \`${fn}\`) — ` +
          'الحزمة المتولّدة منه لن تُبنى.',
      );
    }
  }

  // ── ٣ · كل شرط في شكل العميل مذكور ──
  for (const { name } of clientShapeRequirements) {
    if (!prompt.includes(name)) {
      problems.push(
        `المطالبة لا تذكر \`${name}\` من شكل العميل — الفحص يرفض الحزمة ` +
          'والمطالبة لا تعلم بذلك.',
      );
    }
  }

  // ── ٤ · الشروط التي لا يعبّر عنها اسم خطّاف ──
  for (const [label, token] of [
    ['features.playerReplacement', 'playerReplacement'],
    ['flutter.strings', 'flutter/strings.json'],
    ['بروتوكول استبدال اللاعب', 'replace_player'],
    ['اختبار حقيقي بـtest()', 'test('],
    // **ونتيجة المباراة (ع١٦):** المطالبة هي الواجهة مع أي وكيل خارجي يكتب
    // لعبة. فلو تغيّر العقد ولم تتغيّر، أنتج الوكيل حزمةً **يرفضها الاستيراد**
    // — بعيداً عن الكود وعن عين من عدّل العقد. وهذا الحارس هو ما يمنع الصمت.
    ['نافذة نتيجة المباراة من نظام اللعبة', 'مبروك الفوز'],
    ['صوت نتيجة المباراة المشترك', 'AppSound.gameWin'],
    ['حدث نهاية المباراة', 'match_won'],
  ]) {
    if (!prompt.includes(token)) {
      problems.push(`المطالبة لا تذكر ${label} (\`${token}\`) وهو إلزامي في العقد.`);
    }
  }

  // ── ٥ · جدول الخطّافات يطابق الخريطة الفعلية ──
  const tableStart = prompt.indexOf('| دالة اللعبة | مفتاح التسجيل |');
  if (tableStart === -1) {
    problems.push('المطالبة لا تحمل جدول «دالة اللعبة → مفتاح التسجيل».');
  } else {
    const tableEnd = prompt.indexOf('\n\n', tableStart);
    const table = prompt.slice(
      tableStart,
      tableEnd === -1 ? prompt.length : tableEnd,
    );
    const rows = new Map();
    for (const match of table.matchAll(
      /\|\s*`([A-Za-z][A-Za-z0-9]*)`\s*\|\s*`([A-Za-z][A-Za-z0-9]*)`\s*\|/g,
    )) {
      rows.set(match[1], match[2]);
    }
    for (const [fn, key] of Object.entries(hookRegistrationKeys)) {
      if (!rows.has(fn)) {
        problems.push(`جدول المطالبة لا يحمل صفّ \`${fn}\`.`);
      } else if (rows.get(fn) !== key) {
        problems.push(
          `جدول المطالبة يربط \`${fn}\` بـ\`${rows.get(fn)}\` والعقد يربطه ` +
            `بـ\`${key}\` — المطالبة تكذب على الوكيل.`,
        );
      }
    }
  }

  // ── ٦ · ما يفرضه المستورد نصًّا يجب أن تذكره المطالبة ──
  for (const token of ['playerReplacement', 'strings']) {
    if (!importerText.includes(token)) continue; // العقد نفسه لا يفرضه
    if (!prompt.includes(token)) {
      problems.push(`المستورد يفرض \`${token}\` والمطالبة لا تذكره.`);
    }
  }

  return problems;
}

