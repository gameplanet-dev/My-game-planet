#!/usr/bin/env node
// ─────────────────────────────────────────────────────────────────────────────
// إبطال «حراسة المثال المرجعي» في `tool/check_game_import_readiness.mjs`.
//
// **لماذا هذا الملف؟** لأن الفجوة التي كُشف بها عطلٌ حقيقي كانت في **نصف عقد
// يُقاس**: التدقيق كان يشغّل `missingGameHooks` و`clientShapeProblems` فقط،
// بينما المستورد الحقيقي يشغّل **عقد النصوص** كذلك. فأُضيف في المثال المرجعي
// `_statusKey = 'مبروك الفوز'` بلا غلاف، فقال التدقيق **«يستوفي العقد كاملاً»**
// وقال المستورد **«ترجمة نصوص اللعبة ناقصة»**. أي **حارس أعمى شهد للعطل
// بالسلامة** — وهو الصنف الذي بُني القسم نفسه لملاحقته.
//
// **والإبطال شرط لا تحسين:** حارسٌ جديد بلا إبطال هو دعوى لا قياس. وهذا الملف
// يثبت ثلاثة أمور: (١) المثال السليم يمرّ، (٢) نصّ عربي معروض بلا ترجمة
// **يُمسَك برسالته**، (٣) غياب `flutter/strings.json` **يُمسَك برسالته**.
//
// والاستعادة تُتحقّق **بالبصمة (md5)** لا بالطمأنينة.
//
// الاستعمال:
//     node tool/falsify_reference_fixture_guard.mjs
// ─────────────────────────────────────────────────────────────────────────────

import { execFileSync } from 'node:child_process';
import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const repoRoot = path.resolve(here, '..');
const fixtureDirectory = path.join(here, 'game_import', 'fixtures', 'quality-fixture');
const panelPath = path.join(fixtureDirectory, 'flutter', 'game_panel.dart');
const stringsPath = path.join(fixtureDirectory, 'flutter', 'strings.json');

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

/** يشغّل التدقيق ويعيد نصّ مخرَجه (نجح أو فشل — نقرأ النصّ لا رمز الخروج). */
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

const PASS_LINE = 'المثال المرجعي يستوفي العقد كاملاً';
const UNTRANSLATED = 'نصّ عربي معروض بلا ترجمة';
const MISSING_STRINGS = 'بلا flutter/strings.json';

// ── (٠) ضابط موجب: المثال السليم يمرّ ─────────────────────────────────────
console.log('٠) ضابط موجب:');
check('المثال المرجعي السليم ⇒ التدقيق يشهد باستيفاء العقد', () => {
  const output = runAudit();
  if (!output.includes(PASS_LINE)) {
    throw new Error(`لم يشهد بالاستيفاء. المخرَج:\n${output.slice(-600)}`);
  }
});

// ── (١) زرع: نصّ عربي معروض بلا ترجمة (وهو العطل الحقيقي الذي وقع) ─────────
console.log('\n١) الزرع:');
const panelOriginal = fs.readFileSync(panelPath, 'utf8');
const panelHash = md5(panelOriginal);
const eol = panelOriginal.includes('\r\n') ? '\r\n' : '\n';
const anchor = "    Accessibility.announce(context, title);";

check('المرساة موجودة في المثال المرجعي (وإلا فالزرعة لا تصف شيئاً)', () => {
  if (!panelOriginal.includes(anchor)) {
    throw new Error('لم أجد مرساة الزرع في اللوحة — تغيّر المثال المرجعي');
  }
});

try {
  const planted = [
    anchor,
    '    setState(() {',
    "      _statusKey = won ? 'مبروك الفوز' : 'حظ موفق في المرة القادمة';",
    '    });',
  ].join(eol);
  const panelLf = panelOriginal.split('\r\n').join('\n');
  const mutated = panelLf.replace(anchor, planted.split('\r\n').join('\n'));
  if (mutated === panelLf) throw new Error('الزرعة لم تغيّر شيئاً');
  fs.writeFileSync(panelPath, eol === '\r\n' ? mutated.split('\n').join('\r\n') : mutated);

  check('نصّ عربي معروض بلا ترجمة ⇒ يُمسَك برسالته', () => {
    const output = runAudit();
    if (!output.includes(UNTRANSLATED)) {
      throw new Error(`لم يُمسَك. المخرَج:\n${output.slice(-600)}`);
    }
    if (!output.includes('مبروك الفوز')) {
      throw new Error(`أُمسك لكن بلا اسم النصّ. المخرَج:\n${output.slice(-600)}`);
    }
    if (output.includes(PASS_LINE)) {
      throw new Error('قال «يستوفي العقد كاملاً» وهو يحمل عطلاً — حارس يكذب');
    }
  });
} finally {
  fs.writeFileSync(panelPath, panelOriginal);
}

check('اللوحة استُعيدت بالمطابقة الحرفية (md5)', () => {
  const restored = fs.readFileSync(panelPath, 'utf8');
  if (md5(restored) !== panelHash) {
    throw new Error('اللوحة لم تُستعد كما كانت — الزرعة تركت أثراً');
  }
});

// ── (٢) زرع: غياب ملف الترجمات ────────────────────────────────────────────
console.log('\n٢) الزرع: غياب ملف الترجمات:');
const stringsOriginal = fs.readFileSync(stringsPath, 'utf8');
const stringsHash = md5(stringsOriginal);
const hiddenPath = `${stringsPath}.falsify-hidden`;

try {
  fs.renameSync(stringsPath, hiddenPath);
  check('غياب flutter/strings.json ⇒ يُمسَك برسالته', () => {
    const output = runAudit();
    if (!output.includes(MISSING_STRINGS)) {
      throw new Error(`لم يُمسَك. المخرَج:\n${output.slice(-600)}`);
    }
  });
} finally {
  if (fs.existsSync(hiddenPath)) fs.renameSync(hiddenPath, stringsPath);
}

check('ملف الترجمات استُعيد بالمطابقة الحرفية (md5)', () => {
  const restored = fs.readFileSync(stringsPath, 'utf8');
  if (md5(restored) !== stringsHash) {
    throw new Error('ملف الترجمات لم يُستعد كما كان');
  }
});

// ── (٣) ضابط بعد الاستعادة: عاد أخضر ──────────────────────────────────────
console.log('\n٣) ضابط بعد الاستعادة:');
check('بعد الاستعادة ⇒ التدقيق يعود ويشهد بالاستيفاء', () => {
  const output = runAudit();
  if (!output.includes(PASS_LINE)) {
    throw new Error(`لم يُستعد الحكم الأخضر. المخرَج:\n${output.slice(-600)}`);
  }
});

console.log('');
if (failures > 0) {
  console.log(`فشل ${failures} فحصاً.`);
  process.exit(1);
}
console.log('كل الفحوص نجحت — حارس المثال المرجعي يرى عقد النصوص ولا يكذب.');
