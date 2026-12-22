// ترحيل v9 لمرة واحدة بصلاحية المسؤول (REST + حساب Firebase CLI المسجَّل).
//
// المرحلتان (كلتاهما آمنة ومتكرّرة التشغيل idempotent):
//
//   handles  حجز `handles/{handle}` لكل مستخدم قديم (قبل v8 لم تكن هناك
//            حجوزات)، فيُغلق احتمال أن يأخذ غيرُه معرّفَه.
//            - الحجز غير موجود  ⇒ يُنشأ بشرط «غير موجود» (لا يكتب فوق شيء).
//            - موجود لنفس uid   ⇒ يُتخطّى.
//            - موجود لحساب آخر  ⇒ **تعارض**: يُسجَّل ولا يُغيَّر شيء (تحلّه أنت
//              يدوياً؛ غالباً معرّفان متطابقان قبل v8).
//
//   private  نقل `email` و`birthDate` و`deviceFingerprint` من `users/{uid}`
//            العامة إلى `users/{uid}/private/profile`، ثم حذفها من الوثيقة العامة.
//            - **الكتابة قبل الحذف**، ولا يُحذف الحقل إلا بعد التأكد أن
//              الوثيقة الخاصة تحمل قيمته.
//            - ما هو موجود في الخاصة يتقدّم على القديم ولا يُستبدل.
//
// الاستعمال (من جذر المشروع؛ يتطلب `firebase login` على الجهاز نفسه):
//   node tool/backfill_users_v9.mjs                      # تجربة جافة: لا كتابة
//   node tool/backfill_users_v9.mjs --apply              # تنفيذ المرحلتين
//   node tool/backfill_users_v9.mjs --apply --phase handles
//   node tool/backfill_users_v9.mjs --apply --phase private
//   node tool/backfill_users_v9.mjs --apply --keep-legacy   # انسخ ولا تحذف من العامة
//
// **التجربة الجافة هي الافتراضي:** لا يُكتب شيء بلا `--apply`.
// **ترتيب النشر:** شغّله بعد نشر القواعد الجديدة وإصدار التطبيق (انظر
// V9_README_AR.md). وللاختبار على المحاكي: `--emulator 127.0.0.1:8088`.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';

const args = process.argv.slice(2);
const flag = (name) => args.includes(name);
const option = (name, fallback) => {
  const i = args.indexOf(name);
  return i >= 0 && args[i + 1] ? args[i + 1] : fallback;
};

const APPLY = flag('--apply');
const KEEP_LEGACY = flag('--keep-legacy');
const PHASE = option('--phase', 'all');
const PROJECT_ID = option('--project', 'game-planet-20e91');
const EMULATOR = option('--emulator', '');
const PAGE_SIZE = 300;
const PRIVATE_FIELDS = ['email', 'birthDate', 'deviceFingerprint'];

if (!['all', 'handles', 'private'].includes(PHASE)) {
  console.error('--phase يجب أن يكون all أو handles أو private');
  process.exit(2);
}

const STORE = path.join(os.homedir(), '.config', 'configstore', 'firebase-tools.json');
const ROOT = EMULATOR
  ? `http://${EMULATOR}/v1/projects/${PROJECT_ID}/databases/(default)`
  : `https://firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)`;
const DOC_NAME = (rel) => `projects/${PROJECT_ID}/databases/(default)/documents/${rel}`;

async function accessToken() {
  if (EMULATOR) return 'owner';
  const raw = JSON.parse(fs.readFileSync(STORE, 'utf8'));
  const tokens = raw?.tokens || {};
  if (tokens.access_token && (Number(tokens.expires_at) || 0) > Date.now() + 60000) {
    return tokens.access_token;
  }
  if (!tokens.refresh_token) throw new Error('لا يوجد refresh token: شغّل firebase login');
  const body = new URLSearchParams({
    grant_type: 'refresh_token',
    refresh_token: tokens.refresh_token,
    client_id: '563584335869-fgrhgmd47bqnekij5i8b5pr03ho849e6.apps.googleusercontent.com',
    client_secret: tokens.client_secret || '',
  });
  const res = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body,
  });
  if (!res.ok) throw new Error(`فشل تجديد الرمز: ${res.status}`);
  return (await res.json()).access_token;
}

let TOKEN = '';
const headers = () => ({ Authorization: `Bearer ${TOKEN}`, 'Content-Type': 'application/json' });

async function listAll(collection) {
  const docs = [];
  let pageToken = '';
  do {
    const q = new URLSearchParams({ pageSize: String(PAGE_SIZE) });
    if (pageToken) q.set('pageToken', pageToken);
    const res = await fetch(`${ROOT}/documents/${collection}?${q}`, { headers: headers() });
    if (res.status === 404) break;
    if (!res.ok) throw new Error(`list ${collection} -> ${res.status} ${await res.text()}`);
    const data = await res.json();
    docs.push(...(data.documents ?? []));
    pageToken = data.nextPageToken || '';
  } while (pageToken);
  return docs;
}

async function getDoc(rel) {
  const res = await fetch(`${ROOT}/documents/${rel}`, { headers: headers() });
  if (res.status === 404) return null;
  if (!res.ok) throw new Error(`get ${rel} -> ${res.status} ${await res.text()}`);
  return res.json();
}

async function commit(writes) {
  const res = await fetch(`${ROOT}/documents:commit`, {
    method: 'POST',
    headers: headers(),
    body: JSON.stringify({ writes }),
  });
  return { ok: res.ok, status: res.status, text: res.ok ? '' : await res.text() };
}

const docId = (name) => name.split('/').pop();
const normalizeHandle = (value) => (typeof value === 'string' ? value.trim().toLowerCase() : '');
const validHandleId = (h) => h.length >= 1 && h.length <= 64 && !h.includes('/') && h !== '.' && h !== '..';

const report = {
  mode: APPLY ? 'apply' : 'dry-run',
  users: 0,
  handles: { created: 0, alreadyOk: 0, conflicts: [], skippedNoHandle: 0, skippedInvalid: [], failed: [] },
  private: { moved: 0, alreadyClean: 0, legacyKept: 0, failed: [] },
};

async function handlesPhase(users) {
  for (const user of users) {
    const uid = docId(user.name);
    const handle = normalizeHandle(user.fields?.handle?.stringValue);
    if (!handle) { report.handles.skippedNoHandle++; continue; }
    if (!validHandleId(handle)) { report.handles.skippedInvalid.push({ uid, handle }); continue; }
    const existing = await getDoc(`handles/${encodeURIComponent(handle)}`);
    if (existing) {
      const owner = existing.fields?.uid?.stringValue;
      if (owner === uid) report.handles.alreadyOk++;
      else report.handles.conflicts.push({ handle, uid, claimedBy: owner ?? null });
      continue;
    }
    if (!APPLY) { report.handles.created++; continue; }
    const result = await commit([{
      update: {
        name: DOC_NAME(`handles/${handle}`),
        fields: {
          uid: { stringValue: uid },
          updatedAt: { timestampValue: new Date().toISOString() },
        },
      },
      currentDocument: { exists: false },
    }]);
    if (result.ok) report.handles.created++;
    else if (result.status === 409 || /ALREADY_EXISTS/.test(result.text)) {
      // سباق: حجزه أحد بين القراءة والكتابة. نعيد القراءة لنعرف صاحبه.
      const now = await getDoc(`handles/${encodeURIComponent(handle)}`);
      const owner = now?.fields?.uid?.stringValue;
      if (owner === uid) report.handles.alreadyOk++;
      else report.handles.conflicts.push({ handle, uid, claimedBy: owner ?? null });
    } else report.handles.failed.push({ handle, uid, status: result.status });
  }
}

async function privatePhase(users) {
  for (const user of users) {
    const uid = docId(user.name);
    const legacy = PRIVATE_FIELDS.filter((f) => user.fields && f in user.fields);
    if (legacy.length === 0) { report.private.alreadyClean++; continue; }
    const privateDoc = await getDoc(`users/${uid}/private/profile`);
    const have = privateDoc?.fields ?? {};
    const missing = legacy.filter((f) => !(f in have));
    if (!APPLY) { report.private.moved++; continue; }
    if (missing.length > 0) {
      const fields = Object.fromEntries(missing.map((f) => [f, user.fields[f]]));
      fields.updatedAt = { timestampValue: new Date().toISOString() };
      const written = await commit([{
        update: { name: DOC_NAME(`users/${uid}/private/profile`), fields },
        updateMask: { fieldPaths: [...missing, 'updatedAt'] },
      }]);
      if (!written.ok) { report.private.failed.push({ uid, step: 'write-private', status: written.status }); continue; }
    }
    // تحقّق قبل الحذف: الوثيقة الخاصة تحمل الآن كل ما سنحذفه.
    const verify = await getDoc(`users/${uid}/private/profile`);
    const ok = legacy.every((f) => verify?.fields && f in verify.fields);
    if (!ok) { report.private.failed.push({ uid, step: 'verify', status: 0 }); continue; }
    if (KEEP_LEGACY) { report.private.legacyKept++; continue; }
    const stripped = await commit([{
      update: { name: DOC_NAME(`users/${uid}`), fields: {} },
      updateMask: { fieldPaths: legacy },
      currentDocument: { exists: true },
    }]);
    if (stripped.ok) report.private.moved++;
    else report.private.failed.push({ uid, step: 'strip-public', status: stripped.status });
  }
}

TOKEN = await accessToken();
const users = await listAll('users');
report.users = users.length;
if (PHASE === 'all' || PHASE === 'handles') await handlesPhase(users);
if (PHASE === 'all' || PHASE === 'private') await privatePhase(users);

console.log(JSON.stringify(report, null, 2));
if (!APPLY) console.log('\n(تجربة جافة: لم يُكتب شيء. أضف --apply للتنفيذ.)');
const failures = report.handles.failed.length + report.private.failed.length;
if (failures > 0) { console.error(`\nفشل ${failures} عملية؛ أعد التشغيل (آمن)`); process.exit(1); }
if (report.handles.conflicts.length > 0) {
  console.error(`\nتنبيه: ${report.handles.conflicts.length} معرّف متعارض (حسابان بالمعرّف نفسه). لم يُغيَّر شيء، وتحتاج قراراً يدوياً.`);
}
