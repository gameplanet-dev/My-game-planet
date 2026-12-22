// كل صوت يطلقه الكود يجب أن يوجد على القرص.
//
// **العطل المقيس:** تحويل أصول الصوت (`wav` → `mp3`) يغيّر اسم الملف، وأي مرجع لم
// يُحدَّث يبقى **صامتاً**: المسار لا يُحلّ إلى ملف، والمشغّل يفشل بلا ضجّة، واللعبة
// تعمل بلا صوت في تلك الحالة بالذات. ولا فحص قائم يمسك هذا: بوابة الجودة تتحقّق من
// **تسجيل المجلد** في `pubspec.yaml` لا من أن كل مرجع يُحلّ إلى ملف.
//
// وهذا فخّ عمليّ لا نظري: الجولة الثانية من ضغط الأصوات حوّلت تسعة امتدادات
// (`wav` → `mp3`) في لحظة. ومرجع واحد يُنسى = صوت مفقود في اللعبة، بلا خطأ ظاهر
// في البناء ولا في التحليل ولا في الاختبارات.
//
// **ويتحقّق في الاتجاهين:** كل مرجع له ملف (وإلا صمت)، وكل ملف غير مُشار إليه
// يُبلَّغ عنه منفصلاً في `audio_weight.mjs` إن كان ثقيلاً — فلا يُخلط عطل الصمت
// بعطل الوزن، لكل واحد سببه وعلاجه.
import { existsSync } from 'node:fs';
import path from 'node:path';

/** امتدادات الصوت التي يعرفها المشروع. */
const audioExtension = /\.(wav|mp3|ogg|m4a|aac|flac|aif|aiff)$/i;

/**
 * مراجع الصوت في نصّ Dart: النصوص الحرفية المفردة والمزدوجة.
 *
 * **والملفات تُقرأ بلا تعليقات** قبل الوصول إلى هنا (كما في بقية الحرّاس):
 * شرحٌ يذكر `foo.wav` المحذوف كان سيُبلَّغ عنه كمرجع مفقود.
 *
 * ويُتجاهل ما فيه `$` لأن مساراً مبنيّاً من متغيّر (`'$_prefix$name'`) لا يمكن
 * الحكم عليه ساكناً — والإبلاغ عنه بلاغ كاذب يُفقد الحارس ثقته.
 *
 * **ويُتجاهل الامتداد المجرّد** (`'.mp3'` وحده). وهو ليس مرجعاً بل جزء من منطق:
 * `assetPath.endsWith('.mp3')` في `audio_feedback_service.dart` يقرّر أيّ امتداد
 * بديل يُجرَّب. ولو عُدّ مرجعاً لَبُلِّغ عن `assets/audio/games/dark-island/.mp3`
 * كملف مفقود — بلاغ كاذب صافٍ.
 */
export function audioReferencesIn(dartText) {
  const references = new Set();
  for (const match of dartText.matchAll(/'([^'\\\n]*)'|"([^"\\\n]*)"/g)) {
    const value = (match[1] ?? match[2] ?? '').trim();
    if (value.includes('$')) continue;
    if (!audioExtension.test(value)) continue;
    // لا اسم قبل الامتداد ⇒ امتداد مجرّد لا ملف.
    if (value.replace(audioExtension, '') === '') continue;
    references.add(value);
  }
  return [...references];
}

/**
 * الامتداد البديل كما يجرّبه التشغيل فعلاً.
 *
 * **وهذا مطابقة للسلوك لا ترفٌ في الحارس:** `_playImportedGameEffect` يلتقط فشل
 * التحميل ثم يجرّب الامتداد الآخر بنفس الاسم (`mp3` ↔ `wav`)، ولا يرمي إلا إذا
 * فشل الاثنان. فحارسٌ يطالب بالامتداد المكتوب وحده يُبلِّغ عن صوت **يعمل فعلاً**
 * — والبلاغ الكاذب يُفقد الحارس قيمته أكثر مما تُفقدها ثغرة.
 */
const fallbackOf = (reference) => {
  if (/\.mp3$/i.test(reference)) return reference.replace(/\.mp3$/i, '.wav');
  if (/\.wav$/i.test(reference)) return reference.replace(/\.wav$/i, '.mp3');
  return null;
};

// تُصدَّر لأن الحارس لا يُصدَّق إلا إذا أُثبت أن **مطابقتها للتشغيل** قائمة:
// حارسٌ يطالب بالامتداد المكتوب وحده يُبلِّغ عن صوت يعمل فعلاً.
export { fallbackOf };

/**
 * المراجع التي لا تُحلّ إلى ملف — بأي من الامتدادين.
 *
 * والمرجع قد يكون:
 *  · اسماً مجرّداً (`island_ui_click.wav`) ⇒ يُحلّ في مجلد أصوات اللعبة،
 *  · أو مساراً كاملاً من جذر المشروع (`assets/audio/games/...`) ⇒ يُحلّ هناك.
 *
 * **و`assetDirectory` شرطٌ فقط حين تُفحَص الأسماء المجرّدة.** ومراجع الألعاب
 * المستوردة أسماء مجرّدة (يقرؤها التشغيل من مجلد اللعبة)، فتُفحَص لكل لعبة على
 * حدة ولها مجلدها. أما الشيفرة المشتركة (`audio_feedback_service.dart`) فتكتب
 * المسار الكامل من الجذر، فلا مجلد لعبة لها — وطلبُ مجلد لها كان يُجبر الفاحص
 * على تمرير مجلد لعبة عشوائي ثم **ترشيح البلاغات نصّياً** ليُخفي ما ليس من
 * اختصاصه. والترشيح النصّي يُخفي بلاغاً حقيقياً بمجرد أن تتغيّر صياغته.
 *
 * فصار الاختيار صريحاً: `resolveBareNames: false` تعني «افحص المسارات الكاملة
 * وحدها، وتجاهل الأسماء المجرّدة لأن لا مجلد يحلّها» — لا «رشّح ما نتج».
 */
export function missingAudioAssetProblems({
  sources = [],
  projectRoot,
  assetDirectory,
  resolveBareNames = true,
} = {}) {
  const problems = [];
  if (!projectRoot) return problems;
  if (resolveBareNames && !assetDirectory) return problems;
  const root = path.resolve(projectRoot);
  const assetRoot = assetDirectory ? path.resolve(assetDirectory) : null;
  const isFullPath = (reference) => reference.startsWith('assets/');
  // **والحلّ لا يرمي أبداً.** وهذا ليس ترفاً: الاسم المجرّد بلا مجلد لعبة كان
  // يُمرَّر إلى `path.join(null, …)` فيرمي `ERR_INVALID_ARG_TYPE`، ويرمي أثناء
  // **بناء مدخلات فحص** لا داخله — فيُسقط كل ما بعده صامتاً. وقد وقع هذا فعلاً
  // عند تكذيب الحارس: ثلاثة فحوص سقطت وستّة لم تُشغَّل أصلاً، ولم تُطبَع سطر
  // النتيجة. حارس يرمي على مدخل غريب يكسر الفحص كله، فيُعاد `null` ويُتجاهَل.
  const resolve = (reference) => {
    if (isFullPath(reference)) return path.join(root, reference);
    return assetRoot === null ? null : path.join(assetRoot, reference);
  };

  for (const source of sources) {
    for (const reference of audioReferencesIn(source.text ?? '')) {
      if (!resolveBareNames && !isFullPath(reference)) continue;
      const resolved = resolve(reference);
      if (resolved === null) continue;
      if (existsSync(resolved)) continue;
      const fallback = fallbackOf(reference);
      const resolvedFallback = fallback === null ? null : resolve(fallback);
      if (resolvedFallback !== null && existsSync(resolvedFallback)) continue;
      problems.push(
        `${source.path ?? 'ملف'} يطلب \`${reference}\` ولا وجود له` +
          (fallback ? ` ولا لـ\`${fallback}\`` : '') +
          ' ⇒ الصوت لن يُشغَّل ولن يظهر أي خطأ. إمّا المرجع خطأ أو الأصل مفقود.',
      );
    }
  }
  return problems;
}
