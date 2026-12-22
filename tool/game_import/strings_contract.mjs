/**
 * عقد **ترجمة نصوص اللعبة** — التحقّق والدمج والمسح.
 *
 * ## العطل الذي يمنعه هذا الملف
 *
 * كانت الحزمة تُعلن ترجماتها في `titles` و`descriptions` فقط، وهما اسم اللعبة
 * ووصفها في قائمة الغرف. أما **نصوص اللعبة نفسها** — أزرار اللوحة، وكيفية
 * اللعب، وحالات المباراة، والإعلانات — فتسكن في كود Dart على هيئة
 * `AppStrings.of(context).text('نصّ عربي')`، **ولا آلية لإيصال ترجماتها إلى
 * معاجم التطبيق**.
 *
 * والنتيجة: كاتب اللعبة يرفق ترجمته (كما طُلب منه)، والمستورد لا يقرؤها،
 * واللاعب الإنجليزي يقرأ عربيًا — **ولا شيء يفشل**. لا المحلّل ولا بوابة
 * الجودة ولا أي حارس: النصّ العربي صحيح نحواً ومكاناً، والناقص حلقة **العرض**.
 *
 * ## ثلاث وظائف، وكل واحدة تسدّ ثقباً مختلفاً
 *
 * | الدالة | السؤال |
 * |---|---|
 * | `validateStringsPayload` | هل الترجمة المرفقة كاملة؟ (مفتاح بلا `fr` = ثقب) |
 * | `mergeGameStrings` | إيصالها إلى المعاجم بلا كسر بناء ولا تكرار مفتاح |
 * | `scanUntranslatedArabic` | هل كتبت اللعبة نصاً عربيًا لا يمرّ بالترجمة أصلاً؟ |
 *
 * والثالثة هي الأخطر، لأن الأولى والثانية تفحصان ما **أُرفق**، والثالثة تفحص
 * ما **كُتب**. لعبة بلا `strings.json` تمرّ من الأولى إن لم يُشترط، وتكشفها
 * الثالثة وحدها.
 */

/** اللغات الثلاث التي تحتاج ترجمة صريحة (العربية هي المفتاح). */
export const targetLanguages = ['en', 'fr', 'es'];

/** موضع ملف الترجمات داخل الحزمة. */
export const stringsFilePath = 'flutter/strings.json';

/** لغات المشروع كاملة، بترتيب ثابت. */
export const allLanguages = ['ar', ...targetLanguages];

const ARABIC = /[\u0600-\u06FF]/;

/** أسماء معاجم المشروع التي يُدمج فيها كل لغة. */
const dictionaryFileFor = {
  en: 'lib/src/core/l10n/strings/english.dart',
  fr: 'lib/src/core/l10n/strings/french.dart',
  es: 'lib/src/core/l10n/strings/spanish.dart',
};

export function dictionaryPathFor(language) {
  return dictionaryFileFor[language] ?? null;
}

/** علامة بداية كتلة لعبة داخل معجم. */
export function stringsBlockMarker(id, language) {
  return `// GAME_IMPORT:STRINGS:${id}:${language}`;
}

function normalized(text) {
  return text.replaceAll('\r\n', '\n');
}

/**
 * يتحقّق أن ملف الترجمات كامل: كل مفتاح له اللغات الثلاث، ولا قيمة فارغة.
 *
 * والصرامة مقصودة: **نقص ترجمة يوقف الاستيراد**. النصّ العربي الخام يصل
 * لمستخدم en/fr/es بلا أن يشكو شيء، ولا يُكتشف إلا ببلاغ من لاعب — وثمن
 * رفض الاستيراد دقيقة، وثمن النقص تجربة مكسورة صامتة.
 *
 * ويُرفض أيضاً مفتاح بلا حرف عربي: المفتاح هو **النصّ العربي نفسه** (كما في
 * كل معاجم المشروع)، فمفتاح إنجليزي لا يُطابق أي نداء `.text(` أبداً.
 */
export function validateStringsPayload(payload) {
  const problems = [];
  const translations = new Map();

  if (payload === null || typeof payload !== 'object' || Array.isArray(payload)) {
    return {
      problems: [`${stringsFilePath} يجب أن يكون كائناً: { "نصّ عربي": { "en": …, "fr": …, "es": … } }`],
      translations,
    };
  }

  for (const [key, value] of Object.entries(payload)) {
    if (key.trim() === '') {
      problems.push('مفتاح فارغ في ملف الترجمات.');
      continue;
    }
    if (!ARABIC.test(key)) {
      problems.push(
        `المفتاح «${key}» بلا حرف عربي — والمفتاح هو النصّ العربي كما ` +
          'تستعمله الواجهة، فمفتاح غير عربي لا يُطابق أي نداء ترجمة.',
      );
      continue;
    }
    if (value === null || typeof value !== 'object' || Array.isArray(value)) {
      problems.push(`«${key}»: القيمة يجب أن تكون كائناً فيه en و fr و es.`);
      continue;
    }
    const entry = {};
    for (const language of targetLanguages) {
      const text = value[language];
      if (typeof text !== 'string' || text.trim() === '') {
        problems.push(`«${key}»: الترجمة ${language} ناقصة أو فارغة.`);
        continue;
      }
      entry[language] = text;
    }
    const extra = Object.keys(value).filter((k) => !targetLanguages.includes(k));
    if (extra.length > 0) {
      problems.push(`«${key}»: لغات غير معروفة ${extra.join(', ')} (المتوقّع en, fr, es).`);
    }
    if (Object.keys(entry).length === targetLanguages.length) {
      translations.set(key, entry);
    }
  }

  if (translations.size === 0 && problems.length === 0) {
    problems.push(`${stringsFilePath} فارغ — لا ترجمة واحدة.`);
  }
  return { problems, translations };
}

/** يقرأ المفاتيح الموجودة في نصّ معجم Dart: `'مفتاح': 'قيمة',`. */
export function dictionaryKeys(dictionaryText) {
  const keys = new Set();
  const source = normalized(dictionaryText);
  for (const match of source.matchAll(/(?:^|\n)\s*'((?:[^'\\]|\\.)*)'\s*:/g)) {
    keys.add(match[1].replaceAll("\\'", "'"));
  }
  return keys;
}

/**
 * يدمج ترجمات لعبة في معجم واحد، داخل كتلة موسومة باسمها.
 *
 * **ثلاثة حرّاس، وكلها من أعطال حقيقية:**
 *
 * ١. **المفاتيح الموجودة تُتخطّى.** تكرار مفتاح في خريطة `const` **خطأ
 *    ترجمة في Dart** لا تحذير — أي أن «الدمج الساذج» يكسر البناء. والموجود
 *    يفوز: ترجمته راجعها إنسان في سياق المشروع.
 *
 * ٢. **إعادة الاستيراد تستبدل الكتلة لا تُضاعفها.** والبحث عن العلامة يسبق
 *    أي إدراج، وإلا نما الملف بكتلة ثانية في كل تشغيل حتى يفشل البناء.
 *
 * ٣. **الإدراج قبل إغلاق الخريطة، لا في نهاية الملف.** المعجم قد يحمل أكثر
 *    من خريطة (`english`, `englishV1`, …)، ونهاية الملف تلي آخرها — فالإدراج
 *    هناك يضع المفاتيح خارج أي خريطة فيسقط البناء.
 *
 * @returns {{ text: string, added: string[], skipped: string[], replaced: boolean }}
 */
export function mergeGameStrings(dictionaryText, { id, language, translations }) {
  const startMarker = stringsBlockMarker(id, language);
  const endMarker = `${startMarker}:END`;
  const hadCrLf = dictionaryText.includes('\r\n');

  let text = normalized(dictionaryText);

  // ٢ · كتلة سابقة لهذه اللعبة تُستبدل كاملةً — **وقبل حساب «الموجود».**
  //
  // والترتيب هو العطل نفسه: لو حُسبت المفاتيح الموجودة والكتلة السابقة
  // قائمة، لَعُدّت مفاتيح اللعبة «موجودة» فصارت `added` فارغة، ثم حُذفت
  // الكتلة ولم يُكتب بديلها ⇒ **إعادة استيراد لعبة تمحو ترجماتها**. ولهذا
  // يُزال النصّ السابق أولاً، ثم يُقرأ ما بقي.
  const previous = new RegExp(
    `[ \\t]*${escapeRegExp(startMarker)}[\\s\\S]*?${escapeRegExp(endMarker)}[^\\n]*\\n?`,
  );
  const hadPrevious = previous.test(text);
  if (hadPrevious) {
    text = text.replace(previous, '');
  }

  const existing = dictionaryKeys(text);
  const added = [];
  const skipped = [];

  for (const [key, entry] of translations) {
    if (existing.has(key)) {
      skipped.push(key);
      continue;
    }
    added.push(key);
  }

  const block = added.length === 0
    ? ''
    : [
        `  ${startMarker}`,
        ...added.map((key) => `  ${dartString(key)}: ${dartString(translations.get(key)[language])},`),
        `  ${endMarker}`,
      ].join('\n');

  if (block === '') {
    return {
      text: finish(text, hadCrLf),
      added,
      skipped,
      replaced: hadPrevious,
    };
  }

  // ٣ · الإدراج قبل إغلاق أول خريطة.
  const closing = findFirstMapClosing(text);
  if (closing === -1) {
    throw new Error(
      `لم أجد نهاية خريطة المعجم في ${language} — الإدراج بلا موضع صحيح ` +
        'قد يضع المفاتيح خارج الخريطة فيسقط البناء.',
    );
  }
  text = `${text.slice(0, closing)}${block}\n${text.slice(closing)}`;

  return { text: finish(text, hadCrLf), added, skipped, replaced: hadPrevious };
}

/**
 * موضع `};` الذي يُغلق **أول** خريطة في الملف.
 *
 * و**المسافة البادئة مقبولة**: المعاجم الحقيقية تُغلق بعض خرائطها بـ`  };`
 * لا `};` (رأيتها في `englishDialogs`)، فاشتراط بداية السطر يُفقد الموضع
 * ويُسقط الاستيراد على معجم سليم.
 */
function findFirstMapClosing(source) {
  const declaration = /(?:^|\n)const\s+[A-Za-z0-9_]+\s*=\s*\{/.exec(source);
  if (declaration === null) return -1;
  const from = declaration.index + declaration[0].length;
  const closing = /\n[ \t]*\};\s*(?:\n|$)/.exec(source.slice(from));
  if (closing === null) return -1;
  return from + closing.index + 1;
}

function finish(text, hadCrLf) {
  const out = text.endsWith('\n') ? text : `${text}\n`;
  return hadCrLf ? out.replaceAll('\n', '\r\n') : out;
}

function escapeRegExp(text) {
  return text.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

/** سلسلة Dart آمنة: تهريب الاقتباس والمحارف الخاصّة. */
function dartString(value) {
  return `'${value
    .replaceAll('\\', '\\\\')
    .replaceAll("'", "\\'")
    .replaceAll('\n', '\\n')
    .replaceAll('\r', '\\r')
    .replaceAll('$', '\\$')}'`;
}

// ══════════════════════════════════════════════════════════════════════════
//  مسح النصوص العربية التي لا تمرّ بالترجمة
// ══════════════════════════════════════════════════════════════════════════

const HOLE = '\u0000';
const CALL_RE = /(?:\.(?:text|errorText)|AppStrings\.of\([^)]*\)\.text)\s*\(/;
const MARKER = 'i18n-key:';
const MARKER_LOOKBACK = 4;

/**
 * يقرأ سلسلة Dart من موضع علامتها، ويُصدر **كل سلسلة متداخلة** في استيفاءاتها.
 *
 * والإصدار المتداخل ليس تفصيلاً: في
 *
 *     '${isTeam ? 'نصّ عربي' : 'نصّ آخر'}'
 *
 * لا وجود للعربية في أي موضع آخر — السلسلة الخارجية قناعها بلا حرف عربي،
 * والداخلية لا تُرى إن تجاوزنا الاستيفاء كتلةً واحدة. فتسقط من الفحص
 * وتُشحن عربيةً لكل اللغات.
 */
function readString(source, start, out) {
  const quote = source[start];
  let index = start + 1;
  const buffer = [];
  while (index < source.length) {
    const char = source[index];
    if (char === '\\') {
      buffer.push(source.slice(index, index + 2));
      index += 2;
      continue;
    }
    if (char === quote) break;
    if (char === '$' && index + 1 < source.length) {
      const following = source[index + 1];
      if (following === '{') {
        buffer.push(HOLE);
        index = readInterpolation(source, index + 2, out);
        continue;
      }
      if (/[A-Za-z0-9_]/.test(following)) {
        buffer.push(HOLE);
        index += 2;
        while (index < source.length && /[A-Za-z0-9_]/.test(source[index])) index += 1;
        continue;
      }
    }
    buffer.push(char);
    index += 1;
  }
  out.push({ start, end: index + 1, masked: buffer.join('') });
  return index + 1;
}

function readInterpolation(source, index, out) {
  let depth = 1;
  while (index < source.length) {
    const char = source[index];
    if (char === '{') depth += 1;
    else if (char === '}') {
      depth -= 1;
      if (depth === 0) return index + 1;
    } else if (char === "'" || char === '"') {
      index = readString(source, index, out);
      continue;
    }
    index += 1;
  }
  return index;
}

/** كل السلاسل في ملف Dart — بما فيها المتداخلة — مع قناع بلا استيفاء. */
export function scanStrings(source) {
  const out = [];
  let index = 0;
  while (index < source.length) {
    const char = source[index];
    if (char === '/' && index + 1 < source.length) {
      const following = source[index + 1];
      if (following === '/') {
        const newline = source.indexOf('\n', index);
        index = newline < 0 ? source.length : newline + 1;
        continue;
      }
      if (following === '*') {
        const closing = source.indexOf('*/', index + 2);
        index = closing < 0 ? source.length : closing + 2;
        continue;
      }
    }
    if (char === "'" || char === '"') {
      index = readString(source, index, out);
      continue;
    }
    index += 1;
  }
  out.sort((a, b) => a.start - b.start);
  return out;
}

/** يدمج السلاسل المتجاورة كما تفعل Dart: `'أ' 'ب'` = `'أب'`. */
function mergeAdjacent(source, spans) {
  const merged = [];
  for (const span of spans) {
    const last = merged[merged.length - 1];
    if (last && span.start < last.end) {
      merged.push({ ...span });
      continue;
    }
    if (last && source.slice(last.end, span.start).trim() === '') {
      last.end = span.end;
      last.masked += span.masked;
      continue;
    }
    merged.push({ ...span });
  }
  return merged;
}

/** مدى كل نداء ترجمة — بمطابقة الأقواس مع القفز فوق السلاسل. */
function callRanges(source, spans) {
  const out = [];
  const global = new RegExp(CALL_RE.source, 'g');
  for (const match of source.matchAll(global)) {
    let index = match.index + match[0].length - 1;
    let depth = 0;
    while (index < source.length) {
      const span = spans.find((s) => s.start === index);
      if (span) {
        index = span.end;
        continue;
      }
      const char = source[index];
      if (char === '(') depth += 1;
      else if (char === ')') {
        depth -= 1;
        if (depth === 0) break;
      }
      index += 1;
    }
    out.push({ start: match.index, end: index });
  }
  return out;
}

function lineStarts(source) {
  const offsets = [0];
  for (let i = 0; i < source.length; i += 1) {
    if (source[i] === '\n') offsets.push(i + 1);
  }
  return offsets;
}

function lineOf(offsets, position) {
  let low = 0;
  let high = offsets.length - 1;
  while (low < high) {
    const middle = Math.ceil((low + high) / 2);
    if (offsets[middle] <= position) low = middle;
    else high = middle - 1;
  }
  return low;
}

function markedAbove(lines, number) {
  for (let offset = 0; offset < MARKER_LOOKBACK; offset += 1) {
    const index = number - offset;
    if (index < 0) break;
    const stripped = lines[index].trim();
    if (stripped.includes(MARKER)) return true;
    if (offset > 0 && !stripped.startsWith('//')) break;
  }
  return false;
}

/**
 * نصوص عربية **معروضة** لا تمرّ بطبقة الترجمة.
 *
 * وهذا سؤال مختلف عن `validateStringsPayload`: ذاك يسأل «هل الترجمة المرفقة
 * كاملة؟»، وهذا يسأل «هل كُتب نصّ عربي لا يمرّ بالترجمة أصلاً؟». والثاني هو
 * الذي يمسك لعبة لم تُرفق ترجمة، أو أرفقت بعضها ونسيت نصاً في اللوحة.
 *
 * @param {string} source محتوى ملف Dart
 * @param {{ path?: string, includeMarked?: boolean }} [options]
 *   `includeMarked`: يُصدر أيضاً النصوص الموسومة بـ`// i18n-key:` مع `marked:
 *   true`. وهي **ليست** عيوباً — الوسم يعني «مفتاح يُحلّ في موضع العرض» —
 *   لكنها **مستعملة**، فتمريرها يمنع تقرير ترجمة حيّة كميتة.
 * @returns {Array<{line: number, text: string, source: string, marked?: boolean}>}
 */
export function scanUntranslatedArabic(source, { path = '', includeMarked = false } = {}) {
  const text = normalized(source);
  const raw = scanStrings(text);
  const spans = mergeAdjacent(text, raw);
  const ranges = callRanges(text, raw);
  const offsets = lineStarts(text);
  const lines = text.split('\n');
  const offenders = [];

  for (const span of spans) {
    if (!ARABIC.test(span.masked)) continue;
    if (ranges.some((r) => r.start <= span.start && span.start <= r.end)) continue;
    const number = lineOf(offsets, span.start);
    const line = lines[number].trim();
    if (line.startsWith('//')) continue;
    const marked = markedAbove(lines, number);
    if (marked && !includeMarked) continue;
    offenders.push({
      line: number + 1,
      text: span.masked.replaceAll(HOLE, '⟨…⟩'),
      source: line,
      path,
      ...(marked ? { marked: true } : {}),
    });
  }
  return offenders;
}

/**
 * يمسح حزمة كاملة: كل نصّ عربي معروض يجب أن يكون له مدخل في ملف الترجمات.
 *
 * **ولا يُكتفى بالمسح عن الأخطاء:** يُبلَّغ أيضاً عن مفتاح في ملف الترجمات لا
 * تستعمله اللعبة. وهذا ليس خطأً يُوقف البناء — قد يكون نصّاً يُبنى ديناميكياً
 * — لكنه يمنع تراكماً صامتاً من الترجمات الميتة.
 */
export function auditPackageStrings({ dartFiles, payload }) {
  const problems = [];
  const notes = [];
  const { problems: payloadProblems, translations } = validateStringsPayload(payload);
  problems.push(...payloadProblems);

  const used = new Set();
  for (const file of dartFiles) {
    for (const offender of scanUntranslatedArabic(file.text, {
      path: file.path,
      includeMarked: true,
    })) {
      const trimmed = offender.text.trim();
      // الموسوم مفتاح حيّ يُحلّ في موضع العرض ⇒ «مستعمل» لا «ميت».
      if (offender.marked) {
        used.add(trimmed);
        continue;
      }
      if (translations.has(trimmed)) {
        used.add(trimmed);
        continue;
      }
      problems.push(
        `نصّ عربي معروض بلا ترجمة: «${offender.text}»\n` +
          `      ${file.path}:${offender.line}\n` +
          `      ⟵ ${offender.source.slice(0, 88)}\n` +
          `      أضفه إلى ${stringsFilePath}، أو غلّفه بـAppStrings.text، أو ` +
          'وُسمه بـ`// i18n-key:` إن كان مفتاحاً يُحلّ في موضع العرض.',
      );
    }
    // كل نداء `.text('مفتاح')` يعني مفتاحاً **مستعملاً**، أياً كان مستقبِله.
    //
    // والشرط هنا كان `AppStrings.of(...).text(` حرفياً، وهو العطل: المشروع
    // يكتب الغالبية العظمى `strings.text(...)` و`s.text(...)` بعد استخراج
    // المحلّل في متغيّر محلي — ٨٥٨ نداءً في `lib/` لا يطابق منها الشرط
    // **ولا واحداً**. والنتيجة أن المفاتيح الحيّة تُعدّ ميتة، فيُبلَّغ عنها
    // في `unused` ويُدعى إلى حذفها.
    //
    // والاتساع مقصود ومطابق لـ`CALL_RE` أعلاه (يقبل أي `.text(`)، لأن
    // إحصاء «المستعمل» وتمييز «المعروض» يجب أن يقولا الشيء نفسه عن النداء
    // نفسه — وإلا حُكم على نداء واحد بأنه مترجم وغير مستعمل في وقت معاً.
    for (const match of file.text.matchAll(
      /\.(?:text|errorText)\(\s*'((?:[^'\\]|\\.)*)'/g,
    )) {
      used.add(match[1].replaceAll("\\'", "'"));
    }
  }

  const unused = [...translations.keys()].filter((key) => !used.has(key));
  if (unused.length > 0) {
    notes.push(
      `${unused.length} مفتاحاً في ملف الترجمات لا تستعمله اللعبة: ` +
        unused.slice(0, 4).map((k) => `«${k}»`).join(' · ') +
        (unused.length > 4 ? ' …' : ''),
    );
  }

  return { problems, notes, keys: translations.size, used: used.size };
}
