// إزالة لعبة مستوردة **بلا لمس أي لعبة أخرى**.
//
// ## لماذا لا نستعيد نسخة احتياطية؟
//
// أغرى الحلّ أن نستعيد ملفات المشروع من `.game-import-backups/` (المستورد
// يحفظها قبل كل كتابة). وهو **خطأ فادح**: لو استوردتَ لعبة «أ» ثم لعبة «ب»
// ثم أردت التراجع عن «أ» وحدها، فالنسخة الاحتياطية الأحدث تخصّ «ب» —
// فاستعادتها **تمحو «ب»**، وتُعيد كل تعديل مشروع آخر جرى في الأثناء.
//
// فالتراجع الصحيح **إزالة مُستهدَفة**: نعرف بالضبط ما كتبه المستورد للعبة
// هذه، فنحذفه وحده. ولا يُلمس حرف من لعبة أخرى، ولا تعديل يدوي لاحق.
//
// ## والعلامات هي العقد
//
// المستورد يكتب كل شيء **عند علامة معروفة**، فيكفي أن نحذف ما بين العلامة
// وما أُدرج تحتها. ولو تغيّر شكل الإدراج في المستقبل، يسقط الفحص (`problems`)
// بدل أن يحذف حذفاً أعمى.

import { dictionaryPathFor, targetLanguages } from './strings_contract.mjs';

/** الأقواس المتوازنة: موضع ما بعد القوس المغلق المطابق. */
function closeOf(text, openIndex) {
  const pairs = { '(': ')', '{': '}', '[': ']' };
  const opener = text[openIndex];
  const closer = pairs[opener];
  if (closer === undefined) return -1;
  let depth = 0;
  let quote = null;
  for (let i = openIndex; i < text.length; i += 1) {
    const ch = text[i];
    if (quote !== null) {
      if (ch === '\\') {
        i += 1;
      } else if (ch === quote) {
        quote = null;
      }
      continue;
    }
    if (ch === "'" || ch === '"' || ch === '`') {
      quote = ch;
      continue;
    }
    if (ch === opener) depth += 1;
    else if (ch === closer) {
      depth -= 1;
      if (depth === 0) return i + 1;
    }
  }
  return -1;
}

/**
 * يحذف كتلة تبدأ بإعلان معطى (`GameDefinition(`, `ImportedGameRegistration(`)
 * وتنتهي بقوسها المطابق، **مع السطر كاملاً وبلا سطر فارغ زائد**.
 *
 * ولماذا التوازن لا `indexOf('\n  ),')`: الإعلان يحتوي أقواساً داخلية كثيرة
 * (`titleTranslations: {…}`)، وأي بحث نصّي بسيط يقطع في منتصف الكتلة فيترك
 * نصفها ويُفسد الملف — وهو أسوأ من عدم التراجع.
 */
function removeBlock(source, declaration, occurrenceText) {
  const at = source.indexOf(declaration);
  if (at === -1) return { text: source, removed: false, reason: 'لا يوجد إعلان' };
  if (occurrenceText !== undefined && !source.slice(at, at + 400).includes(occurrenceText)) {
    return { text: source, removed: false, reason: 'الإعلان ليس لهذه اللعبة' };
  }
  const open = source.indexOf('(', at);
  const close = closeOf(source, open);
  if (close === -1) return { text: source, removed: false, reason: 'أقواس غير متوازنة' };

  let start = source.lastIndexOf('\n', at) + 1;
  let end = close;
  const lineEnd = source.indexOf('\n', end);
  // السطر كاملاً: `  ),` أو `    ),`
  end = lineEnd === -1 ? source.length : lineEnd + 1;
  // واحذف السطر الفارغ الذي يسبق الكتلة إن وُجد، لئلا تتراكم فراغات.
  const before = source.slice(0, start);
  if (/\n[ \t]*\n$/.test(before)) {
    const trimmed = before.replace(/\n[ \t]*\n$/, '\n');
    start = trimmed.length;
  }
  return { text: source.slice(0, start) + source.slice(end), removed: true, reason: '' };
}

/** يحذف سطوراً تحتوي مقطعاً معيّناً — للإدراجات السطرية (imports/exports). */
function dropLinesContaining(source, needle) {
  const lines = source.split('\n');
  const kept = lines.filter((line) => !line.includes(needle));
  const removed = lines.length - kept.length;
  return { text: kept.join('\n'), removed: removed > 0, count: removed };
}

/** قيمة `RoomTableType.<x>` المسجّلة لهذه اللعبة. */
export function registeredRoomType(flutterRegistryText, id) {
  const at = flutterRegistryText.indexOf(`id: '${id}'`);
  if (at === -1) return null;
  const window = flutterRegistryText.slice(at, at + 300);
  const match = /roomType:\s*RoomTableType\.([A-Za-z0-9_]+)/.exec(window);
  return match === null ? null : match[1];
}

/** اسم صنف الـDurable Object من سجل الـWorker. */
export function registeredClassName(workerRegistryText, id) {
  const match = new RegExp(
    `export\\s*\\{\\s*([A-Za-z0-9_]+)\\s*\\}\\s*from\\s*'\\./${id}/match\\.js'`,
  ).exec(workerRegistryText);
  return match === null ? null : match[1];
}

/** اسم الـbinding من `wrangler.toml` عبر اسم الصنف. */
export function registeredBinding(wranglerText, className) {
  const blocks = wranglerText.split('[[durable_objects.bindings]]');
  for (const block of blocks.slice(1)) {
    const name = /name\s*=\s*"([^"]+)"/.exec(block);
    const cls = /class_name\s*=\s*"([^"]+)"/.exec(block);
    if (cls !== null && cls[1] === className && name !== null) return name[1];
  }
  return null;
}

// ═══════════════════════════════════════════════════════════════════════════
// الحذف لكل ملف — دوال خالصة، كل واحدة تُخبر بما فعلت
// ═══════════════════════════════════════════════════════════════════════════

export function removeFlutterImports(text, id) {
  let out = text;
  const results = [];
  for (const file of ['game_panel.dart', 'room_actions.dart']) {
    const r = dropLinesContaining(out, `'${id}/${file}'`);
    out = r.text;
    results.push(r.removed);
  }
  return { text: out, removed: results.some(Boolean) };
}

export function removeFlutterRegistration(text, id) {
  const at = text.indexOf(`id: '${id}'`);
  if (at === -1) return { text, removed: false, reason: 'لا تسجيل بهذا المعرّف' };
  const declaration = text.lastIndexOf('ImportedGameRegistration(', at);
  if (declaration === -1) return { text, removed: false, reason: 'لا إعلان تسجيل قبل المعرّف' };
  const open = text.indexOf('(', declaration);
  const close = closeOf(text, open);
  if (close === -1) return { text, removed: false, reason: 'أقواس غير متوازنة' };
  let start = text.lastIndexOf('\n', declaration) + 1;
  const lineEnd = text.indexOf('\n', close);
  let end = lineEnd === -1 ? text.length : lineEnd + 1;
  const before = text.slice(0, start);
  if (/\n[ \t]*\n$/.test(before)) start = before.replace(/\n[ \t]*\n$/, '\n').length;
  return { text: text.slice(0, start) + text.slice(end), removed: true };
}

export function removeRoomTypeValue(text, roomType) {
  if (roomType === null || roomType === undefined) {
    return { text, removed: false, reason: 'نوع الغرفة غير معروف' };
  }
  const lines = text.split('\n');
  const kept = lines.filter((line) => line.trim() !== `${roomType},`);
  const removed = kept.length !== lines.length;
  return { text: kept.join('\n'), removed };
}

export function removeCatalogEntry(text, id) {
  const at = text.indexOf(`id: '${id}'`);
  if (at === -1) return { text, removed: false, reason: 'لا مدخل في المعجم بهذا المعرّف' };
  const declaration = text.lastIndexOf('GameDefinition(', at);
  if (declaration === -1) return { text, removed: false, reason: 'لا إعلان GameDefinition قبل المعرّف' };
  const open = text.indexOf('(', declaration);
  const close = closeOf(text, open);
  if (close === -1) return { text, removed: false, reason: 'أقواس غير متوازنة' };
  let start = text.lastIndexOf('\n', declaration) + 1;
  const lineEnd = text.indexOf('\n', close);
  let end = lineEnd === -1 ? text.length : lineEnd + 1;
  const before = text.slice(0, start);
  if (/\n[ \t]*\n$/.test(before)) start = before.replace(/\n[ \t]*\n$/, '\n').length;
  return { text: text.slice(0, start) + text.slice(end), removed: true };
}

export function removeWorkerRegistration(text, id) {
  let out = text;
  const flags = [];
  // **وسطر ربط النوع بالـbinding داخل القائمة.** إنه السطر الذي يجعل مهلة
  // السماح تعرف كائن اللعبة؛ ولو بقي بعد الإزالة لأشار إلى binding محذوف من
  // `wrangler.toml` — فلا يُنشأ ولا يُنظَّف. ووسمه `GAME_IMPORT:<id>` هو ما
  // يجعل حذفه دقيقاً بلا مساس بسطر لعبة أخرى.
  for (const needle of [
    `'./${id}/route.js'`,
    `'./${id}/match.js'`,
    `GAME_IMPORT:${id}`,
  ]) {
    const r = dropLinesContaining(out, needle);
    out = r.text;
    flags.push(r.removed);
  }
  // كتلة المسار: `if (url.pathname.startsWith('<prefix>/')) { … }`
  const guard = new RegExp(
    `[ \\t]*if\\s*\\(url\\.pathname\\.startsWith\\('\\/v1\\/${id.replace(/[.*+?^${}()|[\\]\\\\]/g, '\\\\$&')}\\/'\\)\\)\\s*\\{`,
  ).exec(out);
  if (guard !== null) {
    const open = out.indexOf('{', guard.index);
    const close = closeOf(out, open);
    if (close !== -1) {
      let end = out.indexOf('\n', close);
      end = end === -1 ? out.length : end + 1;
      out = out.slice(0, guard.index) + out.slice(end);
      flags.push(true);
    }
  }
  return { text: out, removed: flags.some(Boolean) };
}

export function removeWranglerBinding(text, { binding, className }) {
  if (className === null) return { text, removed: false, reason: 'اسم الصنف غير معروف' };
  let out = text;
  let removed = false;

  // **حلقة بلا زيادة تلقائية.** كان `continue` في حلقة `for` يزيد `i` **بعد**
  // أن يتوقّف `while` عند سطر العلامة، فيُسقط سطر العلامة نفسه. والإزالة تبدو
  // ناجحة والملف يتشوّه بلا علامة — فيصير **غير قابل للاستيراد** بعدها، ولا شيء
  // يشكو. ولذلك لا زيادة هنا: `i` يقف على أول سطر لا يخصّ القسم فيُحفظ.
  //
  // **ونافذة القسم تُحسب بحدوده لا برقم ثابت.** كان الشرط يقرأ
  // `lines.slice(i, i + 6)` — ستة أسطر من رأس القسم. والقسم نفسه ثلاثة أسطر
  // (`[[durable_objects.bindings]]` + `name` + `class_name`)، فالنافذة كانت
  // **تبتلع القسم التالي كاملاً**. وأثره مقيس: إزالة لعبة أُضيفت بعد أخرى كانت
  // تحذف binding وmigration **اللعبة السابقة** — فتُبنى اللعبة الأخرى وتفشل في
  // النشر، أو تُحذف من `wrangler.toml` وهي قائمة في الكود. وهذا ما كشفه مسبار
  // الذهاب-والإياب على `wrangler.toml` (٨/٩ بدل ٩/٩).
  const dropSection = (header, predicate) => {
    const lines = out.split('\n');
    const kept = [];
    for (let i = 0; i < lines.length; ) {
      if (lines[i].trim() !== header) {
        kept.push(lines[i]);
        i += 1;
        continue;
      }
      // نهاية القسم: أول سطر فارغ أو رأس جديد أو تعليق (العلامات تعليقات).
      let end = i + 1;
      while (
        end < lines.length &&
        lines[end].trim() !== '' &&
        !lines[end].startsWith('[') &&
        !lines[end].startsWith('#')
      ) {
        end += 1;
      }
      if (predicate(lines.slice(i, end).join('\n'))) {
        removed = true;
        i = end;
        continue;
      }
      for (let k = i; k < end; k += 1) kept.push(lines[k]);
      i = end;
    }
    out = kept.join('\n');
  };

  dropSection('[[durable_objects.bindings]]', (block) => block.includes(`"${className}"`));
  if (binding !== null && binding !== undefined) {
    dropSection('[[durable_objects.bindings]]', (block) => block.includes(`"${binding}"`));
  }
  dropSection('[[migrations]]', (block) => block.includes(`"${className}"`));
  return { text: out, removed };
}

export function removeAudioAssetLine(text, id) {
  const lines = text.split('\n');
  const kept = lines.filter((line) => line.trim() !== `- assets/audio/games/${id}/`);
  const removed = kept.length !== lines.length;
  return { text: kept.join('\n'), removed };
}

/** كتلة ترجمات لعبة في معجم لغة — بين علامتي البداية والنهاية. */
export function removeStringsBlock(text, { id, language }) {
  const start = `// GAME_IMPORT:STRINGS:${id}:${language}`;
  const end = `${start}:END`;
  const at = text.indexOf(start);
  if (at === -1) return { text, removed: false };
  const to = text.indexOf(end, at);
  if (to === -1) return { text, removed: false, reason: 'كتلة بلا علامة نهاية' };
  let lineStart = text.lastIndexOf('\n', at) + 1;
  let lineEnd = text.indexOf('\n', to);
  lineEnd = lineEnd === -1 ? text.length : lineEnd + 1;
  const before = text.slice(0, lineStart);
  if (/\n[ \t]*\n$/.test(before)) lineStart = before.replace(/\n[ \t]*\n$/, '\n').length;
  return { text: text.slice(0, lineStart) + text.slice(lineEnd), removed: true };
}

// ═══════════════════════════════════════════════════════════════════════════
// الخطّة الكاملة
// ═══════════════════════════════════════════════════════════════════════════

/**
 * يبني خطّة الإزالة من نصوص الملفات — **بلا لمس القرص**، فتُختبر بحزمة نصوص.
 *
 * @param {object} input
 * @param {string} input.id معرّف اللعبة
 * @param {Record<string, string>} input.sources نصوص الملفات المشتركة
 * @returns {{ files: Array<{path: string, next: string}>, problems: string[], changed: string[] }}
 */
export function uninstallPlan({ id, sources, existingDirectories = [] }) {
  const problems = [];
  const notes = [];
  const files = [];
  const changed = [];

  const roomType = registeredRoomType(sources.flutterRegistry ?? '', id);
  const className = registeredClassName(sources.workerRegistry ?? '', id);
  const binding = className === null ? null : registeredBinding(sources.wrangler ?? '', className);

  // **«لا أثر إطلاقاً» ≠ «أثر ناقص».**
  //
  // الأولى تُوقف: المعرّف غالباً خطأ، فيقول الأمر «نجحت» وهو لم يمسّ شيئاً.
  // والثانية **تُكمل وتُبلّغ**: استيرادٌ انقطع في منتصفه — أو إزالة سابقة
  // أُكمل نصفها — حالة واقعية، ورفضها يجعل المشروع **غير قابل للتنظيف**، وهو
  // أسوأ من الرفض الذي يحمي من خطأ مطبعي. فالناقص يُذكر ولا يُوقف.
  if (roomType === null && className === null && existingDirectories.length === 0) {
    problems.push(
      `لا أثر لـ\`${id}\` في المشروع: لا تسجيل في أي سجل، ولا مجلد باسمه. تأكّد من المعرّف.`,
    );
    return { files, problems, notes, changed, roomType, className, binding };
  }

  // **أسباب «البنية مشوّهة» تُوقف، وأسباب «لا أثر» لا تُوقف.**
  //
  // الأول يعني أن ملفاً مشتركاً تالف أو أن نمط الحذف لم يفهمه ⇒ الاستمرار
  // يكتب فوقه بلا فهم، فيُفسد ملفاً سليماً.
  // والثاني يعني أن الأثر أُزيل فعلًا (استيراد انقطع في منتصفه، أو إزالة
  // سابقة نُفّذ نصفها) ⇒ رفضه يجعل المشروع **غير قابل للتنظيف**، وهو أسوأ
  // من الرفض الذي يحمي من خطأ مطبعي.
  const structuralReasons = new Set([
    'أقواس غير متوازنة',
    'لا إعلان تسجيل قبل المعرّف',
    'لا إعلان GameDefinition قبل المعرّف',
    'كتلة بلا علامة نهاية',
  ]);

  const push = (path_, result, label) => {
    if (result.removed) {
      files.push({ path: path_, next: result.text });
      changed.push(label);
      return;
    }
    const reason = result.reason ?? '';
    if (structuralReasons.has(reason)) {
      problems.push(`${label}: ${reason} — الملف مشوّه، أوقفت الإزالة.`);
    } else {
      notes.push(`${label}: لا أثر (${reason || 'غير موجود'})`);
    }
  };

  if (sources.flutterRegistry !== undefined) {
    const a = removeFlutterImports(sources.flutterRegistry, id);
    const b = removeFlutterRegistration(a.text, id);
    if (b.removed) {
      files.push({ path: 'lib/src/features/games/imported/imported_games_registry.dart', next: b.text });
      changed.push('تسجيل Flutter');
    } else if (structuralReasons.has(b.reason ?? '')) {
      problems.push(`تسجيل Flutter: ${b.reason} — الملف مشوّه، أوقفت الإزالة.`);
    } else {
      notes.push(`تسجيل Flutter: لا أثر (${b.reason ?? 'غير موجود'})`);
    }
  }

  if (sources.roomModel !== undefined) {
    push(
      'lib/src/shared/models/room.dart',
      removeRoomTypeValue(sources.roomModel, roomType),
      'نوع الغرفة في RoomTableType',
    );
  }

  if (sources.gameDefinition !== undefined) {
    push(
      'lib/src/shared/models/game_definition.dart',
      removeCatalogEntry(sources.gameDefinition, id),
      'مدخل المعجم',
    );
  }

  if (sources.workerRegistry !== undefined) {
    push(
      'agora_token_worker/src/imported_games/imported_games_registry.js',
      removeWorkerRegistration(sources.workerRegistry, id),
      'تسجيل الـWorker',
    );
  }

  if (sources.wrangler !== undefined) {
    push(
      'agora_token_worker/wrangler.toml',
      removeWranglerBinding(sources.wrangler, { binding, className }),
      'binding وmigration',
    );
  }

  if (sources.pubspec !== undefined) {
    push('pubspec.yaml', removeAudioAssetLine(sources.pubspec, id), 'سطر أصول الصوت');
  }

  for (const language of targetLanguages) {
    const relative = dictionaryPathFor(language);
    if (relative === null) continue;
    const text = sources[relative];
    if (text === undefined) continue;
    push(relative, removeStringsBlock(text, { id, language }), `ترجمات ${language}`);
  }

  return { files, problems, changed, roomType, className, binding };
}

/** المجلدات التي يملكها المستورد لهذه اللعبة وحدها. */
export function ownedDirectories(id) {
  return [
    `lib/src/features/games/imported/${id}`,
    `agora_token_worker/src/imported_games/${id}`,
    `assets/audio/games/${id}`,
    `test/imported_games/${id}`,
    `agora_token_worker/test/imported_games/${id}`,
    `docs/imported_games/${id}`,
  ];
}
