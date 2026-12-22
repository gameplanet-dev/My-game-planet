#!/usr/bin/env node
// حارس أسرار: يفحص الملفات المتتبعة في Git ويُفشل CI عند أي مؤشر سرّ حقيقي.
//
// **لماذا سكربت محلي لا أداة خارجية؟** لا اعتماد جديد ولا مفتاح خدمة فحص،
// والقواعد هنا مضبوطة على واقع المشروع: مفتاح Firebase العام بالتصميم
// (يُشحن داخل التطبيق) وحساب خدمة الاختبار الوهمي استثناءان موثقان
// بالمسار، وكل ما عداهما إنذار. يطبع النوع والمكان فقط، لا القيمة أبداً.
import { execFileSync } from 'node:child_process';
import { readFileSync } from 'node:fs';
import path from 'node:path';
import process from 'node:process';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');

// استثناءات موثقة بالمسار الدقيق:
// - مفتاح Firebase Web API عام بالتصميم في إعدادات Worker وملف Android.
// - حساب خدمة وهمي مولّد لاختبارات التكامل (مشروع fake).
const ALLOWLIST = new Set([
  'agora_token_worker/wrangler.toml',
  'android/app/google-services.json',
  'agora_token_worker/test/integration/fixtures/service_account.json',
  'agora_token_worker/test/integration/fixtures/service_account_key.pem',
  // هذا الحارس نفسه يحمل أنماط الفحص نصاً.
  'tool/check_no_secrets.mjs',
  // مفاتيح اختبار مولّدة وموثقة في ملفاتها، لا تخص أي حساب حقيقي.
  'agora_token_worker/test/test_service_account_key.mjs',
  'agora_token_worker/test/knock_open_door_test.mjs',
  'agora_token_worker/test/password_attempt_limit_test.mjs',
  // قالب بلا قيم حقيقية، وقراءة كلمات السر من ملف خصائص خارجي.
  'android/key.properties.example',
  'android/app/build.gradle.kts',
  // مفتاح debug ثابت لبناءات CI التجريبية فقط (كلمة سر قياسية android،
  // بصمة SHA مسجلة في Firebase لتسجيل دخول Google، لا يوقّع إنتاجًا).
  'android/app/debug.keystore',
]);

const FORBIDDEN_FILENAME =
  /(^|\/)(\.env(\..*)?|key\.properties|.*\.(jks|keystore|p12|pfx))$/i;
const SERVICE_ACCOUNT_FILENAME = /(^|\/)service[-_]?account.*\.json$/i;

const CONTENT_PATTERNS = [
  // الجسم مطلوب: الترويسة وحدها تظهر في شيفرة تجريد/بناء PEM شرعية.
  [
    'مفتاح خاص PEM',
    /-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----\s*[A-Za-z0-9+/=]{40,}/,
  ],
  ['مفتاح AWS', /\bAKIA[0-9A-Z]{16}\b/],
  ['رمز GitHub', /\bgh[pousr]_[A-Za-z0-9]{30,}\b/],
  ['رمز Slack', /\bxox[baprs]-[A-Za-z0-9-]{10,}\b/],
  [
    'كلمة سر توقيع مكتوبة',
    /\b(?:storePassword|keyPassword)\s*=\s*(?!["']?(?:\$\{|<|your|example|placeholder|change))["']?[^\s"']{4,}/,
  ],
  [
    'سر Worker مكتوب',
    /\b(?:AGORA_APP_CERTIFICATE|ROOM_MEMBERS_HMAC_KEY|MAINTENANCE_ADMIN_TOKEN)\s*[:=]\s*["'](?!test|fake|example)[A-Za-z0-9+/=_-]{16,}["']/,
  ],
];

const BINARY_EXT = /\.(png|jpe?g|gif|webp|ico|mp3|wav|ogg|m4a|zip|gz|jar|so|dll|exe|pdf|ttf|otf|woff2?)$/i;

function trackedFiles() {
  return execFileSync('git', ['ls-files', '-z'], { cwd: root })
    .toString('utf8')
    .split('\0')
    .filter(Boolean);
}

function scan(files, read) {
  const findings = [];
  for (const file of files) {
    if (ALLOWLIST.has(file)) continue;
    if (FORBIDDEN_FILENAME.test(file) && !file.endsWith('.example')) {
      findings.push(`${file}: اسم ملف سرّي ممنوع`);
      continue;
    }
    if (SERVICE_ACCOUNT_FILENAME.test(file)) {
      findings.push(`${file}: ملف حساب خدمة خارج استثناء الاختبار`);
      continue;
    }
    if (BINARY_EXT.test(file)) continue;
    let text;
    try {
      text = read(file);
    } catch {
      continue;
    }
    if (text.includes('\0')) continue;
    for (const [label, pattern] of CONTENT_PATTERNS) {
      if (pattern.test(text)) findings.push(`${file}: ${label}`);
    }
  }
  return findings;
}

if (process.argv.includes('--self-test')) {
  const samples = new Map([
    ['bad.pem.txt', '-----BEGIN PRIVATE KEY-----\n' + 'A'.repeat(64)],
    ['android/key.properties', 'storePassword=hunter2hunter2'],
    ['.env', 'X=1'],
    ['ok.txt', 'لا سر هنا'],
  ]);
  const findings = scan([...samples.keys()], (f) => samples.get(f));
  if (findings.length !== 3) {
    console.error('فشل الاختبار الذاتي لحارس الأسرار:', findings);
    process.exit(1);
  }
  console.log('check_no_secrets self-test: OK');
  process.exit(0);
}

const findings = scan(trackedFiles(), (file) =>
  readFileSync(path.join(root, file), 'utf8'),
);
if (findings.length) {
  console.error('مؤشرات أسرار في الملفات المتتبعة (النوع والمكان فقط):');
  for (const finding of findings) console.error(`  ✗ ${finding}`);
  process.exit(1);
}
console.log('check_no_secrets: لا مؤشرات أسرار في الملفات المتتبعة');
