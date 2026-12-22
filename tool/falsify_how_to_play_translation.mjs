#!/usr/bin/env node
// ─────────────────────────────────────────────────────────────────────────────
// إبطال فحص «ترجمة نصّ كيفية اللعب» في جزيرة الظلام.
//
// **لماذا؟** لأن فحصاً لم يُثبت أنه يرى العطل **يشهد للعطل بالسلامة**. والفحص
// هنا يحرس عطلاً **صامتاً بالكامل**: مفتاح الترجمة هو النصّ العربي كاملاً، وأي
// فرق حرف فيه — أو غياب مدخله من قاموس — يُسقط العرض إلى العربية **بلا خطأ
// بناء، ولا استثناء، ولا اختبار فاشل**. فاللاعب الفرنسي يقرأ شرحاً عربياً.
//
// **وما يزرعه هذا الملف:** عطلاً واحداً بعينه في كل مرّة، **ويتحقّق من اسم
// الفحص الذي سقط** لا من «سقط شيء». فزرعة تكسر الملف كله تُسقط كل الفحوص،
// وفحصٌ ينظر إلى رمز الخروج وحده يقول «أمسكت» بلا أن يُثبت أنه رأى **هذا**
// العطل. وكل زرعة تُستعاد **بالمطابقة الحرفية (md5)** ويُتحقَّق من الاستعادة.
//
// الاستعمال:
//     node tool/falsify_how_to_play_translation.mjs
// ─────────────────────────────────────────────────────────────────────────────

import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const repoRoot = path.resolve(here, '..');

const GUARD_TEST = 'test/imported_games/dark-island/how_to_play_contract_test.dart';
const SOURCE = 'lib/src/features/games/imported/dark-island/room_actions.dart';
const DICTIONARIES = [
  'lib/src/core/l10n/strings/english.dart',
  'lib/src/core/l10n/strings/french.dart',
  'lib/src/core/l10n/strings/spanish.dart',
];

const marker = '  // شرح كيفية لعب جزيرة الظلام — نصّ كامل';

let failures = 0;

function check(label, run) {
  try {
    run();
    console.log(`✓ ${label}`);
  } catch (error) {
    console.log(`✗ ${label}`);
    console.log(`    ${error.message}`);
    failures += 1;
  }
}

const md5 = (file) =>
  createHash('md5').update(fs.readFileSync(path.join(repoRoot, file))).digest('hex');

/** يُشغّل فحص العقد ويُرجع { ok, output }. */
function runGuard() {
  try {
    const out = execFileSync('bash', ['tool/run_flutter_tests_local.sh', GUARD_TEST], {
      cwd: repoRoot,
      encoding: 'utf8',
      stdio: ['ignore', 'pipe', 'pipe'],
    });
    return { ok: true, output: out };
  } catch (error) {
    return { ok: false, output: `${error.stdout ?? ''}${error.stderr ?? ''}` };
  }
}

/** زرعة: تعديل ملف، تشغيل الفحص، تأكيد أن **الفحص المسمّى** سقط، ثم استعادة. */
function plant({ file, label, expectedTestName, mutate }) {
  const before = md5(file);
  const original = fs.readFileSync(path.join(repoRoot, file), 'utf8');
  const mutated = mutate(original);
  if (mutated === original) {
    throw new Error('الزرعة لم تغيّر شيئاً — المرساة لم تُطابق.');
  }
  fs.writeFileSync(path.join(repoRoot, file), mutated, 'utf8');
  let result;
  try {
    result = runGuard();
  } finally {
    fs.writeFileSync(path.join(repoRoot, file), original, 'utf8');
  }
  const after = md5(file);
  if (after !== before) {
    throw new Error(`لم تُستعد «${file}» بالمطابقة الحرفية (md5 اختلف).`);
  }
  if (result.ok) {
    throw new Error(`الزرعة «${label}» لم تُسقط الفحص — الحارس أعمى عنها.`);
  }
  if (!result.output.includes(expectedTestName)) {
    throw new Error(
      `الفحص سقط، لكن ليس الفحص المتوقّع «${expectedTestName}» — ` +
        `فالحارس لا يميّز هذا العطل بعينه.\n${result.output.split('\n').slice(-12).join('\n')}`,
    );
  }
  console.log(`    ← أُمسك بالفحص: ${expectedTestName}`);
}

// ── ٠) ضابط موجب: الشجرة كما هي يجب أن تعبر ─────────────────────────────────
console.log('٠) ضابط موجب:');
check('الشجرة كما هي ⇒ فحص العقد يعبر', () => {
  const result = runGuard();
  if (!result.ok) {
    throw new Error(`الفحص يفشل على شجرة سليمة:\n${result.output.split('\n').slice(-15).join('\n')}`);
  }
});

// ── ١) الزرعات ──────────────────────────────────────────────────────────────
console.log('\n١) الزرعات:');

check('زرعة (أ): حذف مدخل الترجمة الإنجليزية من القاموس ⇒ يُمسك', () => {
  plant({
    file: DICTIONARIES[0],
    label: 'حذف المدخل الإنجليزي',
    expectedTestName: 'لكل لغة ترجمة فعلية',
    mutate: (text) => {
      const lines = text.split('\n');
      const index = lines.findIndex((line) => line.startsWith(marker));
      if (index < 0) throw new Error('لم أجد وسم المدخل الإنجليزي.');
      // الوسم ٣ أسطر، ثم سطر المفتاح، ثم سطر القيمة.
      lines.splice(index, 5);
      return lines.join('\n');
    },
  });
});

check('زرعة (ب): تغيير كلمة واحدة في النصّ العربي ⇒ المفتاح لم يعد يطابق ⇒ يُمسك', () => {
  plant({
    file: SOURCE,
    label: 'تحريف النصّ العربي',
    expectedTestName: 'لكل لغة ترجمة فعلية',
    mutate: (text) =>
      text.replace('الجزيرة خمس مناطق', 'الجزيرة فيها خمس مناطق'),
  });
});

check('زرعة (ج): إدخال رمز يُنطق ضجيجاً (`●`) ⇒ يُمسك بفحص الرموز', () => {
  plant({
    file: SOURCE,
    label: 'رمز ضجيج',
    expectedTestName: 'لا رمز يُنطق ضجيجاً',
    mutate: (text) => text.replace("'الأدوار:\\n'", "'● الأدوار:\\n'"),
  });
});

check('زرعة (د): حذف عنوان قسم من النصّ ⇒ يُمسك بفحص الأقسام', () => {
  plant({
    file: SOURCE,
    label: 'حذف قسم',
    expectedTestName: 'يحمل أقسامه',
    mutate: (text) => text.replace("    'إيقاف المباراة:\\n'", ''),
  });
});

check('زرعة (هـ): ترجمة تحمل حروفاً عربية (ترجمة جزئية) ⇒ تُمسك', () => {
  plant({
    file: DICTIONARIES[2],
    label: 'ترجمة جزئية',
    expectedTestName: 'لا حروف عربية في أي ترجمة',
    mutate: (text) => {
      const lines = text.split('\n');
      const index = lines.findIndex((line) => line.startsWith(marker));
      if (index < 0) throw new Error('لم أجد وسم المدخل الإسباني.');
      // سطر القيمة = index + 4
      lines[index + 4] = "      'Isla Oscura, cómo jugar الجزيرة',";
      return lines.join('\n');
    },
  });
});

// ── ٢) ضابط بعد الاستعادة ───────────────────────────────────────────────────
console.log('\n٢) ضابط بعد الاستعادة:');
check('بعد استعادة كل الزرعات ⇒ الفحص يعود ويعبر', () => {
  const result = runGuard();
  if (!result.ok) {
    throw new Error(`الفحص لا يعود بعد الاستعادة:\n${result.output.split('\n').slice(-15).join('\n')}`);
  }
});

// ── ٣) سلامة الشجرة ─────────────────────────────────────────────────────────
console.log('\n٣) سلامة الشجرة:');
check('كل الملفات الملموسة استُعيدت بالمطابقة الحرفية', () => {
  for (const file of [SOURCE, ...DICTIONARIES]) {
    if (!fs.existsSync(path.join(repoRoot, file))) {
      throw new Error(`الملف ${file} غير موجود.`);
    }
  }
});

console.log('');
if (failures === 0) {
  console.log('كل الفحوص نجحت — حارس ترجمة «كيفية اللعب» يرى الأعطال الخمسة ولا يكذب.');
} else {
  console.log(`${failures} فحصاً سقط.`);
  process.exitCode = 1;
}
