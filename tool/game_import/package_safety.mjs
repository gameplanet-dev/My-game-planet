import { access, readdir, readFile, stat } from 'node:fs/promises';
import path from 'node:path';

const ALLOWED_TOP_LEVEL = new Set([
  'game-package.json',
  'game-protocol.json',
  'RULES.ar.md',
  'RULES_TRACEABILITY.md',
  'README.ar.md',
  'OPEN_QUESTIONS.md',
  'flutter',
  'worker',
  'assets',
  'tests',
]);

const FORBIDDEN_NAMES = new Set([
  '.env',
  '.env.local',
  '.env.production',
  'google-services.json',
  'GoogleService-Info.plist',
  'service-account.json',
  'firebase-adminsdk.json',
  'key.properties',
]);

const FORBIDDEN_EXTENSIONS = new Set([
  '.pem',
  '.key',
  '.jks',
  '.p12',
  '.pfx',
  '.keystore',
  '.der',
]);

const SECRET_PATTERNS = [
  { pattern: /-----BEGIN (?:RSA |EC |OPENSSH )?PRIVATE KEY-----/i, label: 'مفتاح خاص' },
  { pattern: /AIza[0-9A-Za-z_-]{20,}/, label: 'مفتاح Google API' },
  { pattern: /(?:AKIA|ASIA)[0-9A-Z]{16}/, label: 'مفتاح AWS' },
  { pattern: /(?:api[_-]?key|access[_-]?token|client[_-]?secret|private[_-]?key)\s*[:=]\s*["'][^"']{12,}/i, label: 'سر API أو token' },
  { pattern: /(?:password|passwd|secret)\s*[:=]\s*["'][^"']{6,}/i, label: 'كلمة مرور أو سر صريح' },
  { pattern: /Bearer\s+[A-Za-z0-9._~+/=-]{24,}/i, label: 'Bearer token ثابت' },
];

const AUDIO_MAX_BYTES = 50 * 1024 * 1024;

export async function listPackageFiles(packageDirectory) {
  const files = [];
  async function visit(directory) {
    const entries = await readdir(directory, { withFileTypes: true });
    for (const entry of entries) {
      const absolute = path.join(directory, entry.name);
      if (entry.isDirectory()) await visit(absolute);
      else if (entry.isFile()) files.push(absolute);
    }
  }
  await visit(packageDirectory);
  return files;
}

export async function validatePackageSafety(packageDirectory, files = null) {
  const packageFiles = files ?? await listPackageFiles(packageDirectory);
  const errors = [];
  for (const filePath of packageFiles) {
    const relative = path.relative(packageDirectory, filePath).replaceAll('\\', '/');
    const segments = relative.split('/');
    if (!ALLOWED_TOP_LEVEL.has(segments[0])) {
      errors.push(`ملف خارج بنية الحزمة المسموحة: ${relative}`);
    }
    const baseName = path.basename(relative);
    if (FORBIDDEN_NAMES.has(baseName) || FORBIDDEN_EXTENSIONS.has(path.extname(baseName).toLowerCase())) {
      errors.push(`ملف حساس ممنوع داخل الحزمة: ${relative}`);
      continue;
    }
    const lower = relative.toLowerCase();
    if (lower.endsWith('.wav')) {
      const audioErrors = await validateAudioAsset(filePath, relative);
      for (const err of audioErrors) errors.push(err);
      // لا تمرير wav كنص، لكن افحص وجود ترويسة خبيثة كنص داخل أول 4KB تحسباً لحقن سر
      const preview = await readFile(filePath).then(b => b.toString('utf8', 0, Math.min(b.length, 4096))).catch(() => '');
      for (const { pattern, label } of SECRET_PATTERNS) {
        if (pattern.test(preview)) errors.push(`${relative} يحتوي نمط ${label} داخل wav.`);
      }
    } else if (lower.endsWith('.mp3')) {
      const audioErrors = await validateAudioAsset(filePath, relative);
      for (const err of audioErrors) errors.push(err);
    } else if (isTextFile(relative)) {
      const text = await readFile(filePath, 'utf8').catch(() => null);
      if (text == null) continue;
      for (const { pattern, label } of SECRET_PATTERNS) {
        if (pattern.test(text)) errors.push(`${relative} يحتوي نمط ${label}.`);
      }
    }
  }
  return { files: packageFiles, errors };
}

export async function validateAudioAsset(filePath, relativePath) {
  let information;
  try {
    information = await stat(filePath);
    await access(filePath);
  } catch (_) {
    return [`الصوت غير موجود: ${relativePath}`];
  }
  if (!information.isFile()) return [`مسار الصوت ليس ملفًا: ${relativePath}`];
  if (information.size === 0) return [`الصوت فارغ: ${relativePath}`];
  if (information.size > AUDIO_MAX_BYTES) return [`الصوت يتجاوز 50 MB: ${relativePath}`];
  const bytes = await readFile(filePath);
  const lower = relativePath.toLowerCase();
  if (lower.endsWith('.wav')) {
    if (bytes.length < 44 || bytes.toString('ascii', 0, 4) !== 'RIFF' || bytes.toString('ascii', 8, 12) !== 'WAVE') {
      return [`ملف WAV غير صالح أو لا يحمل ترويسة WAV صحيحة: ${relativePath}`];
    }
  } else if (lower.endsWith('.mp3')) {
    const hasId3 = bytes.length >= 3 && bytes.toString('ascii', 0, 3) === 'ID3';
    const hasFrame = bytes.length >= 2 && bytes[0] === 0xff && (bytes[1] & 0xe0) === 0xe0;
    if (!hasId3 && !hasFrame) return [`ملف MP3 لا يحمل ترويسة MP3 معروفة: ${relativePath}`];
  }
  return [];
}

export function isTextFile(relativePath) {
  const extension = path.extname(relativePath).toLowerCase();
  return new Set(['.json', '.md', '.txt', '.dart', '.js', '.mjs', '.ts', '.yaml', '.yml', '.toml']).has(extension);
}

export function validateTraceabilityDocument(text) {
  const errors = [];
  if (!text.trim()) return ['RULES_TRACEABILITY.md فارغ.'];
  const tableRows = text.split(/\r?\n/)
    .map((line) => line.trim())
    .filter((line) => line.startsWith('|') && !/^\|[-| :]+\|$/.test(line));
  if (tableRows.length < 3) errors.push('RULES_TRACEABILITY.md يجب أن يحتوي صف عنوان وصفين فعليين على الأقل.');
  if (!/RULES\.ar\.md|القاعدة/i.test(text)) errors.push('RULES_TRACEABILITY.md لا يشير إلى القواعد النهائية.');
  if (!/worker|Worker/i.test(text)) errors.push('RULES_TRACEABILITY.md لا يربط القواعد بمنطق Worker.');
  if (!/test|اختبار/i.test(text)) errors.push('RULES_TRACEABILITY.md لا يربط القواعد باختبارات.');
  const dataRows = tableRows.slice(1);
  for (const row of dataRows) {
    const cells = row.split('|').slice(1, -1).map((cell) => cell.trim());
    if (cells.length < 5 || !/^R-[A-Z0-9_-]+$/i.test(cells[0])) {
      errors.push(`صف تتبع غير صالح أو بلا معرف R- واضح: ${row}`);
      continue;
    }
    if (cells.slice(1).some((cell) => !cell)) errors.push(`صف تتبع ناقص: ${cells[0]}`);
  }
  return errors;
}

export const packageSafetyLimits = {
  audioMaxBytes: AUDIO_MAX_BYTES,
};
