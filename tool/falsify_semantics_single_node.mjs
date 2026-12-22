// إبطال فحص «عقدة دلالة واحدة لكل إجراء» في بوابة جودة المولّد.
//
// **ولماذا إبطال لا اختبار؟** لأن الفحص الذي لم يُرَ يفشل ليس فحصاً. وفحصُ
// الشكل هنا **وقع في ثلاثة فخاخ** كلها مُثبَّتة أدناه:
//   ١. قالبٌ يُصدّر الشكل المعطوب (فيرثه كل استيراد).
//   ٢. شرحٌ يذكر الشكل الصحيح، فيُعدّ **دليلاً** عند مسح نصّي (يُبلَّغ عن قالب
//      سليم) — ولهذا يُنزع الشرح والنصّ قبل المسح.
//   ٣. قراءة **أول** `Semantics(` في الملف بدل أقرب وسم سابق، فيُقرأ
//      `container` من غلاف اللوحة و`onTap` من الزرّ ⇒ شهادةٌ للعطل بالسلامة.
//
// **والأحكام أدناه مقيسة على شجرة الدلالات الحقيقية**، لا مستنتجة:
//
// | الشكل | العقد | الفعل |
// |---|---|---|
// | `excludeSemantics: true` بلا `onTap` | ١ | **لا فعل** — يُقرأ ولا يُضغط |
// | استثناءٌ مع `onTap` على الوسم | ١ | فعل ✓ |
// | بلا استثناء للطفل | ٢ | عقدتان لعمل واحد |
// | زرّ حقيقي بلا غلاف | ١ | فعل ✓ |
//
// التشغيل: node tool/falsify_semantics_single_node.mjs
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

import { buttonSemanticsProblems } from './game_import/quality_gate.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const repoRoot = path.resolve(here, '..');

let failures = 0;
function check(name, run) {
  try {
    run();
    console.log(`  ✓ ${name}`);
  } catch (error) {
    failures += 1;
    console.log(`  ✗ ${name}\n      ${error.message}`);
  }
}

function count(source) {
  return buttonSemanticsProblems(source).length;
}

// ── ١) الأشكال المقيسة ───────────────────────────────────────────────────
const OLD_SHAPE = `
  Semantics(
    button: true,
    label: 'حركة قالبية',
    child: FilledButton(onPressed: () {}, child: const Text('إجراء')),
  ),
`;

const BARE_BUTTON = `
  FilledButton(onPressed: () {}, child: const Text('إجراء')),
`;

const CORRECT_SHAPE = `
  Semantics(
    container: true,
    button: true,
    label: 'إجراء',
    hint: 'اضغط مرتين للتنفيذ',
    onTap: () {},
    child: ExcludeSemantics(
      child: GestureDetector(onTap: () {}, child: const Text('إجراء')),
    ),
  ),
`;

const NO_EXCLUDE_WITH_TAP = `
  Semantics(
    container: true,
    button: true,
    label: 'إجراء',
    onTap: () {},
    child: FilledButton(onPressed: () {}, child: const Text('إجراء')),
  ),
`;

const GESTURE_EXCLUDE_FLAG = `
  Semantics(
    container: true,
    button: true,
    label: 'إجراء',
    onTap: () {},
    child: GestureDetector(
      excludeFromSemantics: true,
      onTap: () {},
      child: const Text('إجراء'),
    ),
  ),
`;

// **هذا هو شكل لوحة حجر ورقة مقص المنشورة** — مقيس: عقدة واحدة بلا فعل نقر.
const EXCLUDE_NO_TAP = `
  Semantics(
    button: true,
    label: 'إجراء',
    excludeSemantics: true,
    child: ElevatedButton(onPressed: () {}, child: const Text('إجراء')),
  ),
`;

const EXCLUDE_WITH_TAP = `
  Semantics(
    button: true,
    label: 'إجراء',
    onTap: () {},
    excludeSemantics: true,
    child: ElevatedButton(onPressed: () {}, child: const Text('إجراء')),
  ),
`;

// الدقّة: الوسم يستثني الطفل بلا `onTap`، والطفل له `onTap` — فيبدو «سليماً»
// لفحصٍ يبحث عن `onTap:` في الكتلة كلها. والحقيقة: عقدة بلا فعل.
const CHILD_ONLY_TAP = `
  Semantics(
    button: true,
    label: 'إجراء',
    excludeSemantics: true,
    child: GestureDetector(onTap: () {}, child: const Text('إجراء')),
  ),
`;

const OUTER_TRAP = `
  Semantics(
    container: true,
    label: 'منطقة اللعبة',
    child: Column(
      children: [
        Semantics(
          button: true,
          label: 'حركة',
          child: FilledButton(onPressed: () {}, child: const Text('إجراء')),
        ),
      ],
    ),
  ),
`;

console.log('١) الأشكال المقيسة:');
check('بلا استثناء للطفل يُرفض (عقدتان)', () => {
  assert.equal(count(OLD_SHAPE), 1, 'الفحص أعمى عن العقدتين');
});
check('زرّ حقيقي بلا غلاف يمرّ (نصّه هو وسمه)', () => {
  assert.equal(count(BARE_BUTTON), 0, 'رفض زرّاً سليماً');
});
check('استثناء + onTap على الوسم يمرّ', () => {
  assert.equal(count(CORRECT_SHAPE), 0, 'رفض الشكل الصحيح');
});
check('استثناء بـ ExcludeSemantics وحده بلا onTap يُرفض', () => {
  assert.equal(count(CORRECT_SHAPE.replace('onTap: () {},\n', '')), 1, 'قبل عقدةً بلا فعل');
});
check('container بلا استثناء يُرفض (لا يدمج زرّاً حقيقياً)', () => {
  assert.equal(count(NO_EXCLUDE_WITH_TAP), 1, 'قبل عقدتين');
});
check('excludeFromSemantics على GestureDetector مع onTap يمرّ', () => {
  assert.equal(count(GESTURE_EXCLUDE_FLAG), 0, 'رفض استثناءً سليماً');
});
check('excludeSemantics بلا onTap يُرفض (عقدة بلا فعل)', () => {
  assert.equal(count(EXCLUDE_NO_TAP), 1, 'قبل زرّاً يُقرأ ولا يُضغط');
});
check('excludeSemantics مع onTap يمرّ', () => {
  assert.equal(count(EXCLUDE_WITH_TAP), 0, 'رفض شكلاً صالحاً');
});
check('onTap على الطفل وحده لا يُحتسب (الدقّة)', () => {
  assert.equal(count(CHILD_ONLY_TAP), 1, 'ظنّ فعل الطفل فعلَ الوسم');
});

console.log('٢) الفخاخ التي تُعمي الفحص النصّي:');
check('يُبلَّغ عن الوسم المعطوب الداخلي (٧) لا عن الغلاف الشامل (٢)', () => {
  const problems = buttonSemanticsProblems(OUTER_TRAP);
  assert.equal(problems.length, 1, 'لم يجد العطل الداخلي');
  assert.match(problems[0], /:7\b/, `أشار إلى الغلاف لا إلى الوسم: ${problems[0]}`);
});
check('الشرح لا يعدّ دليلاً: نصّ يذكر الشكل داخل تعليق لا يُبلَّغ عنه', () => {
  const commented = `
  // Semantics(
  //   button: true,
  //   label: 'مثال في شرح',
  //   child: FilledButton(onPressed: () {}, child: const Text('x')),
  // ),
  FilledButton(onPressed: () {}, child: const Text('إجراء')),
`;
  assert.equal(buttonSemanticsProblems(commented).length, 0, 'الشكل في شرحٍ عُدّ دليلاً');
});
check('الشكل داخل نصّ (لا تعليق) لا يُبلَّغ عنه', () => {
  const inString = `
  const example = "Semantics(button: true, label: 'x', child: FilledButton())";
  FilledButton(onPressed: () {}, child: const Text('إجراء')),
`;
  assert.equal(buttonSemanticsProblems(inString).length, 0, 'نصٌّ عُدّ كوداً');
});

// ── ٣) اللوحات الحقيقية ─────────────────────────────────────────────────
console.log('٣) اللوحات الحقيقية:');
check('لوحة dark-island نظيفة', () => {
  const panel = fs.readFileSync(
    path.join(repoRoot, 'lib', 'src', 'features', 'games', 'imported', 'dark-island', 'game_panel.dart'),
    'utf8',
  );
  const problems = buttonSemanticsProblems(panel);
  assert.equal(problems.length, 0, problems.join(' | '));
});

// **عطلٌ قائم في لعبة منشورة، لا في عملي** — يُعرَض ولا يُسقط الفحص، لأن
// حارساً أحمر دائماً يعلّم الناس تجاهل المجموعة. ويُصلَح بقرار صاحب المشروع.
{
  const panel = fs.readFileSync(
    path.join(repoRoot, 'lib', 'src', 'features', 'games', 'imported', 'rock-paper-scissors', 'game_panel.dart'),
    'utf8',
  );
  const problems = buttonSemanticsProblems(panel);
  if (problems.length === 0) {
    console.log('  ✓ لوحة rock-paper-scissors نظيفة (كان العطل قائماً — صُحّح)');
  } else {
    console.log('  ⚠️  لوحة rock-paper-scissors فيها عطل قائم في المستودع:');
    for (const problem of problems) console.log(`      ${problem}`);
  }
}

// ── ٤) مخرَج المولّد نفسه (الطرف إلى الطرف) ──────────────────────────────
// **وهذا ما يمنع تكرار العطل:** يُولَّد قالب جديد فعلاً، ويُقرأ `game_panel.dart`
// الذي كتبه المولّد — لا نصّ القالب (فالنصّ قد يُعاد صياغته).
console.log('٤) مخرَج المولّد نفسه:');
// **والقالب المولَّد يُكتب في مجلد مؤقّت خارج المستودع، لا في `tool/`.**
// والسبب مقيس: الكتابة في المستودع تُلزم الملف بحذف شجرة كاملة في `finally`،
// وحارس الحذف الجماعي في هذه البيئة يرفض الحذف بعد تجاوز حدّ الحذف في الجولة
// ⇒ **الإبطال يسقط في تنظيفه لا في فحصه** (`rmSync` هنا أسقط الملف فعلاً)،
// ويترك شجرة مولَّدة تُوسّخ `git status`. والمجلد المؤقّت يحلّ الأمرين: لا شيء
// يُوسّخ المستودع أصلاً، والتنظيف **أفضل جهد** لا يُسقط الفحص إن مُنع.
const probeBase = process.env.TEMP ?? process.env.TMPDIR ?? '/tmp';
const probeRoot = fs.mkdtempSync(path.join(probeBase, 'gp-semantics-probe-'));
const probeId = 'semanticsprobe';
try {
  execFileSync(
    process.execPath,
    [
      path.join(here, 'create_game_package_template.mjs'),
      '--id', probeId,
      '--room-type', probeId,
      '--directory', probeRoot,
    ],
    { cwd: repoRoot, stdio: 'pipe' },
  );
  const generated = fs.readFileSync(
    path.join(probeRoot, probeId, 'flutter', 'game_panel.dart'),
    'utf8',
  );
  check('اللوحة التي كتبها المولّد لا تحمل الشكل المعطوب', () => {
    const problems = buttonSemanticsProblems(generated);
    assert.equal(problems.length, 0, problems.join(' | '));
  });
  check('الفحص يرى المخرَج فعلاً (اللوحة المولَّدة غير فارغة)', () => {
    assert.ok(generated.includes('class GamePanel'), 'لم تُقرأ لوحة مولَّدة');
    assert.ok(generated.includes('FilledButton'), 'اللوحة المولَّدة بلا زرّ');
  });
} finally {
  try {
    fs.rmSync(probeRoot, { recursive: true, force: true });
  } catch {
    console.log(`   (تنبيه: تعذّر حذف المجلد المؤقّت ${probeRoot} — لا يمسّ نتيجة الفحص)`);
  }
}

console.log('');
if (failures > 0) {
  console.log(`فشل ${failures} فحصاً.`);
  process.exit(1);
}
console.log('كل الفحوص نجحت.');
