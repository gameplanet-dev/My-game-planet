#!/usr/bin/env node
// ─────────────────────────────────────────────────────────────────────────────
// إبطال فحص «تغطية نصوص جزيرة الظلام» (panel_strings_coverage_contract_test).
//
// **لماذا؟** لأن فحصاً لم يُثبت أنه يرى العطل **يشهد للعطل بالسلامة**. والفحص
// هنا يحرس عطلاً صامتاً: مفتاح يُمرَّر إلى `AppStrings.text` بلا مدخل في المعجم
// فيسقط إلى العربية — بلا خطأ بناء ولا استثناء ولا اختبار فاشل.
//
// **وما يزرعه هذا الملف:** عطلاً واحداً بعينه في كل مرّة، ويتحقّق من **اسم
// الفحص الذي سقط** لا من «سقط شيء». فزرعة تُسقط الفحوص كلها لا تُثبت أن الفحص
// رأى **هذا** العطل. وكل زرعة تُستعاد بالمطابقة الحرفية (md5).
//
// **والزرعة (د) تُبطل الحارس نفسه:** ترفع عتبة الضابط الموجب، فيجب أن يسقط —
// وإلا كان الضابط زينة لا فحصاً.
//
// الاستعمال:
//     node tool/falsify_panel_strings_coverage.mjs
// ─────────────────────────────────────────────────────────────────────────────

import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const repoRoot = path.resolve(here, '..');

const GUARD_TEST =
  'test/imported_games/dark-island/panel_strings_coverage_contract_test.dart';
const PANEL = 'lib/src/features/games/imported/dark-island/game_panel.dart';

// ⚠️ **والمفتاح لا يُعرَّف في `english.dart`.** تعريفه في `rps_match.dart`
// (خرائط `englishRpsMatch` · `frenchRpsMatch` · `spanishRpsMatch`)، وجزيرة
// الظلام **تستعير** المفتاح نفسه.
//
// **وهذا هو الدرس المقيس:** النسخة الأولى من هذا الملف زرعت الحذف في
// `english.dart`، **فلم يسقط الفحص** — لأن المفتاح لم يكن هناك أصلاً. وزرعة
// في موضع ميت لا تُبطل شيئاً، وتُوهم أن الحارس أعمى وهو سليم. فموضع الزرعة
// **يُقاس**: هو الملف الذي يحلّ منه المعجم القيمة فعلاً.
const RPS_MATCH = 'lib/src/core/l10n/strings/rps_match.dart';

const PAUSE_KEY = 'تم إيقاف اللعبة مؤقتاً من قبل المالك';

const TEST_COVERAGE = 'كل مفتاح عربي في الملفين له ترجمة';
const TEST_ARABIC = 'لا ترجمة تحمل حروفاً عربية';
const TEST_CONTROL = 'الاستخراج يرى المفاتيح فعلاً';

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
    if (md5(file) !== before) {
      throw new Error('فشلت الاستعادة — الملف لم يعد مطابقاً (md5 مختلف).');
    }
  }
  if (result.ok) {
    throw new Error('الفحص عبر على عطل مزروع ⇒ الفحص أعمى.');
  }
  if (!result.output.includes(expectedTestName)) {
    throw new Error(
      `سقط شيء لكن ليس الفحص المتوقّع «${expectedTestName}» — `
        + 'فالزرعة أسقطت الفحص الخطأ أو كسرت التحميل.',
    );
  }
  console.log(`    ← أُمسك بالفحص: ${expectedTestName}`);
}

console.log('١) زرعات العطل:');

check('زرعة (أ): انزياح حرف واحد في مفتاح اللوحة ⇒ يُمسك', () => {
  plant({
    file: PANEL,
    label: 'انزياح المفتاح في المصدر',
    expectedTestName: TEST_COVERAGE,
    mutate: (text) => {
      const anchor = 'تم إيقاف اللعبة مؤقتاً من قبل المالك';
      if (!text.includes(anchor)) throw new Error('لم أجد مفتاح الإيقاف في اللوحة.');
      // حرف واحد: «من قبل» ⇒ «من قِبل» — وهو الصنف الذي يُسقط الترجمة بصمت.
      return text.replaceAll(anchor, 'تم إيقاف اللعبة مؤقتاً من قِبل المالك');
    },
  });
});

check('زرعة (ب): حذف مدخل الإنجليزية من ملفه الحقيقي ⇒ يُمسك', () => {
  plant({
    file: RPS_MATCH,
    label: 'حذف مدخل الإنجليزية',
    expectedTestName: TEST_COVERAGE,
    mutate: (text) => {
      const start = text.indexOf('const englishRpsMatch = {');
      if (start < 0) throw new Error('لم أجد `englishRpsMatch`.');
      const end = text.indexOf('const frenchRpsMatch = {');
      const section = text.slice(start, end);
      const lines = section.split('\n');
      const index = lines.findIndex(
        (line) => line.includes(PAUSE_KEY) && line.includes(':'),
      );
      if (index < 0) throw new Error('لم أجد مدخل المفتاح في englishRpsMatch.');
      lines.splice(index, 1);
      return text.slice(0, start) + lines.join('\n') + text.slice(end);
    },
  });
});

check('زرعة (ج): ترجمة إسبانية تحمل العربية ⇒ يُمسك', () => {
  plant({
    file: RPS_MATCH,
    label: 'ترجمة جزئية بالإسبانية',
    expectedTestName: TEST_ARABIC,
    mutate: (text) => {
      const start = text.indexOf('const spanishRpsMatch = {');
      if (start < 0) throw new Error('لم أجد `spanishRpsMatch`.');
      const lines = text.split('\n');
      const keyLine = lines.findIndex(
        (line, index) =>
          index > lines.findIndex((l) => l.includes('const spanishRpsMatch = {'))
          && line.includes(PAUSE_KEY),
      );
      if (keyLine < 0) throw new Error('لم أجد مدخل المفتاح في spanishRpsMatch.');
      // القيمة على السطر التالي (المفتاح مقسّم على سطرين في هذا الملف).
      lines[keyLine + 1] = "      'La partida pausada من قبل المالك',";
      return lines.join('\n');
    },
  });
});

check('زرعة (د): إبطال الضابط الموجب في الحارس نفسه ⇒ يُمسك', () => {
  plant({
    file: GUARD_TEST,
    label: 'رفع عتبة الضابط الموجب',
    expectedTestName: TEST_CONTROL,
    mutate: (text) => {
      const anchor = 'greaterThan(20)';
      if (!text.includes(anchor)) throw new Error('لم أجد عتبة الضابط الموجب.');
      return text.replace(anchor, 'greaterThan(10000)');
    },
  });
});

console.log('');
console.log('٢) ضابط بعد الاستعادة:');
check('بعد استعادة كل الزرعات ⇒ الفحص يعود ويعبر', () => {
  const result = runGuard();
  if (!result.ok) {
    throw new Error(`الفحص ما زال ساقطاً بعد الاستعادة:\n${result.output.slice(-600)}`);
  }
});

console.log('');
console.log('٣) سلامة الشجرة:');
check('كل الملفات الملموسة استُعيدت بالمطابقة الحرفية', () => {
  // الاستعادة تُتحقَّق داخل `plant` بـmd5؛ وهنا نؤكّد أن الشجرة لم تُوسّخ بملف
  // مسبار أو بقايا زرعة.
  const status = execFileSync('git', ['status', '--short'], {
    cwd: repoRoot,
    encoding: 'utf8',
  });
  const suspicious = status
    .split('\n')
    .filter((line) => line.includes('probe') || line.includes('tmp_'));
  if (suspicious.length > 0) {
    throw new Error(`بقايا مسبار في الشجرة:\n${suspicious.join('\n')}`);
  }
});

console.log('');
if (failures === 0) {
  console.log('كل الفحوص نجحت — حارس تغطية نصوص جزيرة الظلام يرى الأعطال الأربعة ولا يكذب.');
  process.exit(0);
} else {
  console.log(`${failures} زرعة لم تُثبت أن الحارس يراها.`);
  process.exit(1);
}
