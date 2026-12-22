#!/usr/bin/env node
// مشغّل اختبارات الخادم الكامل — يستمر عند الفشل ويجمع النتائج.
//
// **لماذا لا سلسلة `&&` في package.json؟** لأن أول كسر فيها يوقف كل ما
// بعده، فتختفي حالة بقية الاختبارات خلف فشل واحد (وقع فعلًا: ملف مفقود
// واحد حجب 37 أمرًا). هنا تُشغَّل كل المجموعات دائمًا، ويُطبع ملخص
// بالفاشل منها، ورمز الخروج 1 إن فشل أيٌّ منها.
import { spawnSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import path from 'node:path';
import process from 'node:process';
import { fileURLToPath } from 'node:url';

const workerRoot = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const pkg = JSON.parse(readFileSync(path.join(workerRoot, 'package.json'), 'utf8'));

// مجموعات الاختبار بترتيبها: أوامر test:worker المفردة، ثم الألعاب
// المستوردة، ثم أمن الغرف. تُقرأ الأوامر من package.json نفسه حتى لا
// تنحرف قائمة المشغّل عن قائمة السكربتات.
const workerCommands = pkg.scripts['test:worker']
  .split('&&')
  .map((command) => command.trim())
  .filter(Boolean);

const groups = [
  ...workerCommands.map((command) => ({ name: command, command })),
  { name: 'test:imported-games', command: pkg.scripts['test:imported-games'] },
  { name: 'test:rooms-security', command: pkg.scripts['test:rooms-security'] },
];

const failed = [];
for (const group of groups) {
  console.log(`\n── ${group.name}`);
  const result = spawnSync(group.command, {
    cwd: workerRoot,
    shell: true,
    stdio: 'inherit',
    env: process.env,
  });
  if (result.status !== 0) failed.push(group.name);
}

console.log(
  `\n══ ملخص اختبارات الخادم: ${groups.length - failed.length}/${groups.length} مجموعة ناجحة`,
);
if (failed.length) {
  console.log('المجموعات الفاشلة:');
  for (const name of failed) console.log(`  ✗ ${name}`);
  process.exit(1);
}
