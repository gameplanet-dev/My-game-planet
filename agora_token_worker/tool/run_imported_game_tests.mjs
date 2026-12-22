#!/usr/bin/env node
// Runs imported-game Worker tests that the developer deliberately invokes.
import { readdir } from 'node:fs/promises';
import { spawnSync } from 'node:child_process';
import path from 'node:path';
import process from 'node:process';
import { fileURLToPath } from 'node:url';

const root = path.resolve(
  path.dirname(fileURLToPath(import.meta.url)),
  '..',
  'test',
  'imported_games',
);

function parseArguments(argv) {
  const result = { id: null };
  for (let index = 0; index < argv.length; index += 1) {
    const argument = argv[index];
    if (argument === '--id') {
      result.id = argv[++index] ?? null;
    } else if (argument === '--help' || argument === '-h') {
      console.log('الاستخدام: npm run test:imported-games [-- --id <game-id>]');
      process.exit(0);
    } else {
      throw new Error(`خيار غير معروف: ${argument}`);
    }
  }
  if (result.id && !/^[a-z][a-z0-9-]{1,30}$/.test(result.id)) {
    throw new Error('معرف اللعبة غير صالح.');
  }
  return result;
}

async function collectTests(directory) {
  let entries;
  try {
    entries = await readdir(directory, { withFileTypes: true });
  } catch (_) {
    return [];
  }
  const files = [];
  for (const entry of entries) {
    const target = path.join(directory, entry.name);
    if (entry.isDirectory()) {
      files.push(...(await collectTests(target)));
    } else if (entry.isFile() && entry.name.endsWith('.mjs')) {
      files.push(target);
    }
  }
  return files.sort();
}

const arguments_ = parseArguments(process.argv.slice(2));
const searchRoot = arguments_.id ? path.join(root, arguments_.id) : root;
const tests = await collectTests(searchRoot);
if (!tests.length) {
  if (arguments_.id) {
    console.error(`لا توجد اختبارات Worker مستوردة للعبة: ${arguments_.id}`);
    process.exit(1);
  }
  console.log('لا توجد اختبارات Worker لألعاب مستوردة بعد.');
  process.exit(0);
}

const result = spawnSync(process.execPath, ['--test', ...tests], {
  stdio: 'inherit',
});
process.exit(result.status ?? 1);
