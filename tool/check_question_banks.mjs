// حارس اتساق بنوك أسئلة صراع العباقرة — GamePlanet
// ===================================================
//
// **الخطر الذي وُلد منه:** البنك يعيش بصيغتين: مصدر بأربع لغات في
// `questions/<category>/`، ونسخة مدمجة منشورة في
// `agora_token_worker/public/cog_banks/` يقرأها الإنتاج. لا شيء كان يمنع
// انحرافهما صامتاً: تعديل المصدر دون إعادة توليد المنشور يعني أن اللاعبين
// يرون أسئلة قديمة، وتعديل المنشور وحده يعني أن التوليد القادم يمحو الإصلاح.
//
// يفحص هذا الحارس لكل فئة:
//   1. معرّفات المصدر (العربية) = معرّفات المنشور، بنفس الترتيب.
//   2. نص السؤال العربي متطابق، ونص الإجابة الصحيحة متطابق (ترتيب الخيارات
//      قد يختلف بين الصيغتين عمداً، فالمقارنة على النص لا الفهرس).
//   3. فئة `psychology` المدمجة = اتحاد فئات `psy_*` الثماني بالمعرّفات.
//
// التشغيل: node tool/check_question_banks.mjs  (يفشل عند أي انحراف)

import { readFileSync, readdirSync, existsSync } from 'node:fs';
import { join } from 'node:path';

const ROOT = process.cwd();
const SOURCE_DIR = join(ROOT, 'questions');
const PUBLIC_DIR = join(ROOT, 'agora_token_worker', 'public', 'cog_banks');

const readJson = (path) => JSON.parse(readFileSync(path, 'utf8'));
const categories = readdirSync(PUBLIC_DIR)
  .filter((name) => name.endsWith('.json'))
  .map((name) => name.slice(0, -5))
  .sort();

let failures = 0;
const fail = (message) => {
  failures += 1;
  console.error(`✘ ${message}`);
};

for (const category of categories) {
  const sourcePath = join(SOURCE_DIR, category, 'arabic.json');
  if (!existsSync(sourcePath)) {
    fail(`${category}: لا مصدر عربي في questions/${category}/arabic.json`);
    continue;
  }
  const source = readJson(sourcePath);
  const published = readJson(join(PUBLIC_DIR, `${category}.json`));
  if (source.length !== published.length) {
    fail(`${category}: عدد الأسئلة مصدر=${source.length} منشور=${published.length}`);
    continue;
  }
  for (let i = 0; i < source.length; i += 1) {
    const s = source[i];
    const p = published[i];
    if (s.id !== p.id) {
      fail(`${category}[${i}]: معرّف مصدر=${s.id} منشور=${p.id}`);
      break;
    }
    const publishedQuestion = p.t?.ar?.[0];
    const publishedOptions = p.t?.ar?.[1] ?? [];
    if (s.question !== publishedQuestion) {
      fail(`${category}/${s.id}: نص السؤال منحرف بين المصدر والمنشور`);
      break;
    }
    if (s.options[s.answer] !== publishedOptions[p.a]) {
      fail(`${category}/${s.id}: نص الإجابة الصحيحة منحرف بين المصدر والمنشور`);
      break;
    }
  }
}

// psychology = اتحاد psy_*
const psyCategories = categories.filter((c) => c.startsWith('psy_'));
const unionIds = new Set();
for (const category of psyCategories) {
  for (const q of readJson(join(PUBLIC_DIR, `${category}.json`))) unionIds.add(q.id);
}
const psychologyIds = new Set(
  readJson(join(PUBLIC_DIR, 'psychology.json')).map((q) => q.id),
);
const missing = [...unionIds].filter((id) => !psychologyIds.has(id));
const extra = [...psychologyIds].filter((id) => !unionIds.has(id));
if (missing.length > 0 || extra.length > 0) {
  fail(
    `psychology ليست اتحاد psy_*: ناقص=${missing.length} زائد=${extra.length}`,
  );
}

if (failures > 0) {
  console.error(`\n✘ انحراف بنوك الأسئلة: ${failures} مشكلة. أعد توليد المنشور من المصدر أو صحّح المصدر.`);
  process.exit(1);
}
console.log(
  `✔ بنوك الأسئلة متسقة: ${categories.length} فئة، psychology = اتحاد ${psyCategories.length} فئات psy_*.`,
);
