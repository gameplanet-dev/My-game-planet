// وزن أصوات اللعبة المستوردة — الحارس الذي كان غائباً حين شُحنت 76 MB حلقات.
//
// **العطل المقيس:** حزمة «جزيرة الظلام» جاءت بـ70 ملف `wav` مجموعها 156 MB،
// خمسة منها وحدها 76 MB — حلقات محيطة 24-bit/48kHz ستيريو لمدّة 46–60 ثانية،
// تُشغَّل على مستوى 0.18–0.22 من الصوت. ولم يشتكِ فحص واحد: بوابة الجودة
// تتحقّق من **وجود** الأصول لا من **وزنها**، والبناء ينجح، والاختبارات تنجح.
// فيصل العطل إلى أبعد نقطة وأغلاها: **رفع Play** — حدّ تنزيل الوحدة الأساسية
// 200 MB، والـAPK صار 248 MB. وللمقارنة: بقية أصوات المشروع كلها 7 MB.
//
// **ولماذا حدّ على الملف الواحد لا على المجموع وحده؟** لأن البلاغ يجب أن يكون
// **قابلاً للتنفيذ**. «المجموع كبير» لا يقول أيّ ملف يُرمَّز؛ و«هذا الملف 16.5 MB
// وهو غير مضغوط» يقول بالضبط ما يُفعل. والحدّان معاً: الملف يكشف السبب،
// والمجموع يكشف الحالة.
//
// **ولا يُصلح تلقائياً.** إعادة ترميز صوت اللعبة **فقديّة** وتغيّر أصولاً صنعها
// صاحب اللعبة؛ فالحارس يُبلِّغ ويشرح، والقرار له.
import { existsSync, readdirSync, statSync } from 'node:fs';
import path from 'node:path';

/** الميزانية الكلّية لأصوات لعبة واحدة مستوردة، بعدها يُشتبه بتجاوز حدّ Play. */
export const importedGameAudioBudgetBytes = 100 * 1024 * 1024;

/** الحدّ الذي فوقه يُشتبه أن ملفاً غير مضغوط كان يجب ترميزه. */
export const losslessAudioFileLimitBytes = 3 * 1024 * 1024;

/** الامتدادات التي تُخزّن الصوت بلا ضغط (أو بضغط بلا فقد ضئيل). */
const losslessExtensions = ['.wav', '.aif', '.aiff', '.flac'];

const megabytes = (bytes) => `${(bytes / 1048576).toFixed(1)} MB`;

/** كل ملفات الصوت تحت مجلد، بنسبتها وبأحجامها. لا ترمي إن غاب المجلد. */
export function audioFilesUnder(directory) {
  const files = [];
  if (!directory || !existsSync(directory)) return files;
  const walk = (current) => {
    for (const entry of readdirSync(current, { withFileTypes: true })) {
      const full = path.join(current, entry.name);
      if (entry.isDirectory()) {
        walk(full);
        continue;
      }
      if (!entry.isFile()) continue;
      let bytes = 0;
      try {
        bytes = statSync(full).size;
      } catch {
        continue;
      }
      files.push({
        relative: path.relative(directory, full).split(path.sep).join('/'),
        bytes,
        lossless: losslessExtensions.includes(path.extname(entry.name).toLowerCase()),
      });
    }
  };
  walk(directory);
  return files;
}

/**
 * مشاكل وزن الأصوات: ملفات غير مضغوطة ثقيلة، ومجموع يتجاوز الميزانية.
 *
 * ويُعاد الأثقل أولاً لأن القارئ يُصلح من أعلاه.
 */
export function audioWeightProblems({
  directory,
  budgetBytes = importedGameAudioBudgetBytes,
  losslessLimitBytes = losslessAudioFileLimitBytes,
} = {}) {
  const files = audioFilesUnder(directory);
  if (files.length === 0) return [];
  const problems = [];

  const heavyLossless = files
    .filter((file) => file.lossless && file.bytes > losslessLimitBytes)
    .sort((a, b) => b.bytes - a.bytes);
  for (const file of heavyLossless) {
    problems.push(
      `ملف صوت غير مضغوط ثقيل: ${file.relative} (${megabytes(file.bytes)}). ` +
        'الأصوات الطويلة والمحيطة تُرمَّز mp3/ogg بلا فرق مسموع عند مستوى تشغيل ' +
        'منخفض، والحلقة تبقى متّصلة بلا فراغ. وكل ميجابايت هنا تُشحن في كل تنزيل.',
    );
  }

  const total = files.reduce((sum, file) => sum + file.bytes, 0);
  if (total > budgetBytes) {
    problems.push(
      `أصوات اللعبة ${megabytes(total)} في ${files.length} ملفاً، وتتجاوز الميزانية ` +
        `${megabytes(budgetBytes)}. حدّ Play لتنزيل الوحدة الأساسية 200 MB، ` +
        'والأصوات تُشحن معها في كل تنزيل — فراجع الأثقل أولاً.',
    );
  }

  return problems;
}
