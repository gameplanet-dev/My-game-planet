#!/usr/bin/env node
// ─────────────────────────────────────────────────────────────────────────────
// إبطال «حراسة القالب» في `tool/check_game_import_readiness.mjs`.
//
// **لماذا هذا الملف؟** لأن الحراسة الجديدة دعوى حتى تُبطَل. والقالب كان يخالف
// المستورد فعلاً: لا يذكر `flutter.strings` إطلاقاً والمستورد يفرضه «واجباً لا
// اختيارياً» ⇒ **كل حزمة مولَّدة تُرفض عند الاستيراد** برسالة عن ملف لم يذكره
// القالب قطّ. **ولا فحص كان يرى ذلك**، لأن كل الفحوص تنظر إلى حزمة قائمة لا
// إلى **مُخرَج المولّد**.
//
// **وثلاثة زروع، كلٌّ منها عطل حقيقي بعينه:**
//   (١) حقل `flutter.strings` أُزيل من البيان       ⇒ تصريح ناقص.
//   (٢) الحقل باقٍ والملف لم يُصدر                 ⇒ تصريح بلا ملف.
//   (٣) نصّ عربي معروض في اللوحة بلا مدخل ترجمة    ⇒ شحنٌ عربي لكل اللغات.
//
// وضابط موجب قبلهنّ، واستعادة تُتحقَّق **بالبصمة (md5)** لا بالطمأنينة.
//
// الاستعمال:
//     node tool/falsify_template_output_guard.mjs
// ─────────────────────────────────────────────────────────────────────────────

import { execFileSync } from 'node:child_process';
import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const repoRoot = path.resolve(here, '..');
const templatePath = path.join(here, 'create_game_package_template.mjs');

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

const md5 = (text) => crypto.createHash('md5').update(text).digest('hex');

/** يشغّل التدقيق ويعيد نصّ مخرَجه (نقرأ النصّ لا رمز الخروج). */
function runAudit() {
  try {
    return execFileSync(
      process.execPath,
      ['tool/check_game_import_readiness.mjs', '--audit-shared-room'],
      { cwd: repoRoot, encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] },
    );
  } catch (error) {
    return `${error.stdout ?? ''}${error.stderr ?? ''}`;
  }
}

const PASS_LINE = 'القالب يولّد حزمة تستوفي ما يفرضه المستورد';
const templateOriginal = fs.readFileSync(templatePath, 'utf8');
const templateHash = md5(templateOriginal);

// ── (٠) ضابط موجب ─────────────────────────────────────────────────────────
console.log('٠) ضابط موجب:');
check('القالب كما هو ⇒ الحراسة تشهد باستيفاء ما يفرضه المستورد', () => {
  const output = runAudit();
  if (!output.includes(PASS_LINE)) {
    throw new Error(`لم يشهد بالاستيفاء. المخرَج:\n${output.slice(-700)}`);
  }
});

// ── (١..٣) الزروع ────────────────────────────────────────────────────────
console.log('\n١) الزروع:');

const plants = [
  {
    label: 'حقل flutter.strings أُزيل من البيان',
    from: "strings: 'flutter/strings.json',",
    to: '// أُزيل للاختبار',
    expect: 'لا يُصرّح flutter.strings',
  },
  {
    label: 'الحقل باقٍ وملف الترجمات لم يُصدر',
    from: "['flutter/strings.json', stringsJson()],",
    to: '',
    expect: 'ولا يُصدره',
  },
  {
    label: 'نصّ عربي معروض في اللوحة بلا مدخل ترجمة',
    from: "String _statusKey = 'استبدل هذه الحالة بدورة اللعبة الفعلية.';",
    to: "String _statusKey = 'نصّ قالب بلا ترجمة.';",
    expect: 'نصّ عربي معروض بلا ترجمة',
  },
];

for (const plant of plants) {
  check(`«${plant.label}» ⇒ يُمسَك`, () => {
    const occurrences = templateOriginal.split(plant.from).length - 1;
    if (occurrences !== 1) {
      throw new Error(`المرساة تظهر ${occurrences} مرة لا مرة واحدة — الزرعة لا تصف شيئاً`);
    }
    try {
      fs.writeFileSync(templatePath, templateOriginal.replace(plant.from, plant.to));
      const output = runAudit();
      if (!output.includes(plant.expect)) {
        throw new Error(`لم يُمسَك. المخرَج:\n${output.slice(-700)}`);
      }
      if (output.includes(PASS_LINE)) {
        throw new Error('قال «يستوفي» وهو يحمل عطلاً — حارس يكذب');
      }
    } finally {
      fs.writeFileSync(templatePath, templateOriginal);
    }
    if (md5(fs.readFileSync(templatePath, 'utf8')) !== templateHash) {
      throw new Error('القالب لم يُستعد كما كان — الزرعة تركت أثراً');
    }
  });
}

// ── (٤) ضابط بعد الاستعادة ───────────────────────────────────────────────
console.log('\n٢) ضابط بعد الاستعادة:');
check('بعد الاستعادة ⇒ الحراسة تعود وتشهد بالاستيفاء', () => {
  const output = runAudit();
  if (!output.includes(PASS_LINE)) {
    throw new Error(`لم يُستعد الحكم الأخضر. المخرَج:\n${output.slice(-700)}`);
  }
});

console.log('');
if (failures > 0) {
  console.log(`فشل ${failures} فحصاً.`);
  process.exit(1);
}
console.log('كل الفحوص نجحت — حارس القالب يرى الأعطال الثلاثة ولا يكذب.');
