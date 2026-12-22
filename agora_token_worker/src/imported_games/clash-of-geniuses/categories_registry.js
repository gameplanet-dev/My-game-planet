// Categories Registry for Clash of Geniuses
// Banks are served via Cloudflare Workers Static Assets (`agora_token_worker/public/cog_banks/*.json`)
// in production and read from disk synchronously in Node tests, keeping the Worker script under 3 MiB.
export const CATEGORY_IDS = [
  'finance',
  'languages',
  'psychology',
  'ai_computing',
  'psy_behavioral',
  'psy_personality',
  'psy_habits',
  'psy_influence',
  'psy_dark',
  'psy_biases',
  'psy_emotions',
  'psy_social',
];

export const CATEGORY_BANKS = {
  finance: null,
  languages: null,
  psychology: null,
  ai_computing: null,
  psy_behavioral: null,
  psy_personality: null,
  psy_habits: null,
  psy_influence: null,
  psy_dark: null,
  psy_biases: null,
  psy_emotions: null,
  psy_social: null,
};

function tryLoadNodeBankSync(categoryId) {
  if (!CATEGORY_IDS.includes(categoryId)) return null;
  try {
    const isRealNode =
      typeof process === 'object' &&
      process !== null &&
      typeof process.versions?.node === 'string' &&
      typeof process.getBuiltinModule === 'function';
    if (!isRealNode) return null;

    const fs = process.getBuiltinModule('node:fs');
    const path = process.getBuiltinModule('node:path');
    const url = process.getBuiltinModule('node:url');
    if (!fs || !path || !url) return null;

    const here = path.dirname(url.fileURLToPath(import.meta.url));
    const jsonPath = path.resolve(
      here,
      '..',
      '..',
      '..',
      '..',
      'public',
      'cog_banks',
      `${categoryId}.json`,
    );
    if (fs.existsSync(jsonPath)) {
      return JSON.parse(fs.readFileSync(jsonPath, 'utf8'));
    }

    const jsPath = path.resolve(here, 'data', `${categoryId}.js`);
    if (fs.existsSync(jsPath)) {
      const raw = fs.readFileSync(jsPath, 'utf8');
      const marker = 'export default ';
      const idx = raw.indexOf(marker);
      if (idx !== -1) {
        let payload = raw.slice(idx + marker.length).trim();
        if (payload.endsWith(';')) payload = payload.slice(0, -1);
        return JSON.parse(payload);
      }
    }
  } catch (_) {
    return null;
  }
  return null;
}

export function getQuestionBank(categoryId = 'finance') {
  const normalized = CATEGORY_IDS.includes(categoryId) ? categoryId : 'finance';
  if (Array.isArray(CATEGORY_BANKS[normalized]) && CATEGORY_BANKS[normalized].length > 0) {
    return CATEGORY_BANKS[normalized];
  }
  const loaded = tryLoadNodeBankSync(normalized);
  if (Array.isArray(loaded) && loaded.length > 0) {
    CATEGORY_BANKS[normalized] = loaded;
    return loaded;
  }
  if (normalized !== 'finance') {
    return getQuestionBank('finance');
  }
  return [];
}

export async function loadQuestionBank(categoryId = 'finance', env = null) {
  const normalized = CATEGORY_IDS.includes(categoryId) ? categoryId : 'finance';
  if (Array.isArray(CATEGORY_BANKS[normalized]) && CATEGORY_BANKS[normalized].length > 0) {
    return CATEGORY_BANKS[normalized];
  }
  if (env && env.ASSETS && typeof env.ASSETS.fetch === 'function') {
    try {
      const res = await env.ASSETS.fetch(
        new Request(`https://assets.local/cog_banks/${normalized}.json`),
      );
      if (res && res.ok) {
        const parsed = await res.json();
        if (Array.isArray(parsed) && parsed.length > 0) {
          CATEGORY_BANKS[normalized] = parsed;
          return parsed;
        }
      }
    } catch (_) {}
  }
  const syncLoaded = tryLoadNodeBankSync(normalized);
  if (Array.isArray(syncLoaded) && syncLoaded.length > 0) {
    CATEGORY_BANKS[normalized] = syncLoaded;
    return syncLoaded;
  }
  return normalized !== 'finance' ? loadQuestionBank('finance', env) : [];
}
