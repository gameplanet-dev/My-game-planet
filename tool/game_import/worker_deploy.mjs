// النشر الصحيح لعامل اللعبة — والتضارب الذي يجعل `npx wrangler deploy` ينشر غيره.
//
// **العطل المقيس:** من داخل `agora_token_worker/` (ومن `agora_token_worker/src/`
// أيضاً) ينفّذ wrangler ملف الإعداد **الموجود في مسار أعلى** لا المحلي:
//
//     cd agora_token_worker && npx wrangler deploy
//     → ✨ Read 119 files from the assets directory …\web
//     → Uploaded ame-lanet-source
//
// أي أنه نشر **عامل الويب الثابت** (`wrangler.jsonc` في جذر المشروع) بدل عامل
// اللعبة (`gameplanet-agora-token`)، وقال «نجح». والنتيجة أن تعديلات الخادم لا
// تصل أبداً، ويظنّ الناشر أنه نشر.
//
// **وضرره يتجاوز النشر:** كل أمر wrangler آخر يقرأ الإعداد نفسه. ولذلك أعاد
// `wrangler secret list` قائمةً فارغة عن عامل اللعبة — لا لأن السرّ مفقود، بل
// لأنه كان يسأل عاملاً آخر لا أسرار له.
//
// **والحلّ الجذري ليس تذكيراً في دليل:** التذكير يُنسى. الحلّ أن يُكتشف التضارب
// ويُبلَّغ عنه، وأن يُكتب الأمر الصحيح صراحةً في كل موضع يُطلب فيه النشر.
//
// **وأُزيل السبب نفسه:** كان `wrangler.jsonc` في جذر المشروع (عامل الويب الثابت
// `ame-lanet-source`) هو ما يُقدَّم على إعداد العامل. فأُعيد تسميته إلى
// `wrangler.web.jsonc` — وwrangler لا يعرف هذا الاسم، فلا يراه أصلاً. وبذلك صار
// `cd agora_token_worker && npx wrangler deploy` **صحيحاً بذاته**: تحقّقنا بـ
// `--dry-run` بلا `--config` فربط `DARK_ISLAND_MATCH` وكل ارتباطات العامل.
//
// ويبقى هذا الحارس قائماً لأنه يحمي من **التكرار**: أي إعداد wrangler يُضاف لاحقاً
// في مسار أعلى (`wrangler.json` أو `wrangler.jsonc` أو `wrangler.toml`) سيُكتشف
// قبل النشر. و`wrangler.web.jsonc` ليس في `configFileNames` **عن قصد**: اسم لا
// يقرأه wrangler تلقائياً، فلا يُبلَّغ عنه كتضارب.
import { existsSync } from 'node:fs';
import path from 'node:path';

/** اسم ملف إعداد عامل اللعبة، ونسبته من جذر المشروع. */
export const workerConfigFileName = 'wrangler.toml';
export const workerDirectoryName = 'agora_token_worker';
export const workerConfigRelative = `${workerDirectoryName}/${workerConfigFileName}`;

/** الأمر الصحيح: يُمرَّر الإعداد صراحةً فلا يبقى للترتيب الضمني أثر. */
export const correctDeployCommand = `npx wrangler deploy --config ${workerConfigFileName}`;

/** أسماء ملفات الإعداد التي يعرفها wrangler. */
const configFileNames = ['wrangler.jsonc', 'wrangler.json', 'wrangler.toml'];

/**
 * ملفات إعداد wrangler في مسار العامل أو في أي مسار أعلى منه — وهي التي
 * تُقدَّم على إعداد العامل عند غياب `--config`.
 */
export function shadowingConfigs({ projectRoot, workerDirectory }) {
  const found = [];
  if (!projectRoot || !workerDirectory) return found;
  const root = path.resolve(projectRoot);
  const target = path.join(path.resolve(workerDirectory), workerConfigFileName);
  let directory = path.resolve(workerDirectory);

  for (;;) {
    for (const name of configFileNames) {
      const candidate = path.join(directory, name);
      if (candidate === target) continue;
      if (existsSync(candidate)) {
        found.push(path.relative(root, candidate).split(path.sep).join('/'));
      }
    }
    if (directory === root) break;
    const parent = path.dirname(directory);
    if (parent === directory) break;
    directory = parent;
  }
  return found;
}

/**
 * مشاكل النشر: تضارب إعداد يجعل الأمر الشائع ينشر غير عامل اللعبة.
 *
 * **ولماذا بلاغ لا إصلاح تلقائي؟** لأن حذف إعداد العامل الآخر أو إعادة تسميته
 * يغيّر طريقة نشر شيء يعمل. البلاغ يقول الحقيقة ويترك القرار لصاحبه، والأمر
 * الصحيح مكتوب فيه فيُنفَّذ كما هو.
 */
export function workerDeployProblems({ projectRoot, workerDirectory }) {
  const problems = [];
  const shadowing = shadowingConfigs({ projectRoot, workerDirectory });
  if (shadowing.length === 0) return problems;
  problems.push(
    `تضارب إعداد wrangler: ${shadowing.join(' · ')} في مسار أعلى من ` +
      `${workerConfigRelative}، وwrangler يقرأه هو عند غياب \`--config\`. ` +
      `فـ\`npx wrangler deploy\` من داخل ${workerDirectoryName}/ ينشر **عاملاً ` +
      `آخر** ويقول «نجح» — فلا تصل تعديلات الخادم ولا يظهر خطأ. ` +
      `النشر الصحيح: \`cd ${workerDirectoryName} && ${correctDeployCommand}\`.`,
  );
  return problems;
}
