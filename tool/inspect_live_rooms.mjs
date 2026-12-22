// فحص للقراءة فقط: يسرد غرف Firestore الحيّة ويصنّفها بحثاً عن «غرف شبح».
// يستخدم رمز وصول من اعتماد Firebase CLI المحلي. لا يكتب شيئاً إطلاقاً.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';

const PROJECT_ID = 'game-planet-20e91';
const STORE = path.join(os.homedir(), '.config', 'configstore', 'firebase-tools.json');

async function accessToken() {
  const raw = JSON.parse(fs.readFileSync(STORE, 'utf8'));
  const tokens = raw?.tokens || {};
  // 1. الرمز المخزّن صالح الاستخدام إن لم ينتهِ.
  const expiresAt = Number(tokens.expires_at) || 0;
  if (tokens.access_token && expiresAt > Date.now() + 60000) {
    return tokens.access_token;
  }
  // 2. محاولة تجديد عبر refresh_token إن توفّر client_secret.
  const refreshToken = tokens.refresh_token;
  const clientSecret = tokens.client_secret;
  if (!refreshToken) throw new Error('no refresh token in firebase CLI store');
  const body = new URLSearchParams({
    grant_type: 'refresh_token',
    refresh_token: refreshToken,
    client_id: '563584335869-fgrhgmd47bqnekij5i8b5pr03ho849e6.apps.googleusercontent.com',
    client_secret: clientSecret || '',
  });
  const res = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body,
  });
  if (!res.ok) throw new Error(`token exchange failed: ${res.status} ${await res.text()}`);
  const data = await res.json();
  return data.access_token;
}

function docUrl(pathName, query = '') {
  return `https://firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)/documents/${pathName}${query}`;
}

async function listDocs(token, collectionPath, pageToken = '') {
  const q = new URLSearchParams({ pageSize: '300' });
  if (pageToken) q.set('pageToken', pageToken);
  const res = await fetch(docUrl(collectionPath, `?${q}`), {
    headers: { Authorization: `Bearer ${token}` },
  });
  if (res.status === 404) return { docs: [], next: '' };
  if (!res.ok) throw new Error(`list ${collectionPath} -> ${res.status}`);
  const data = await res.json();
  return { docs: Array.isArray(data.documents) ? data.documents : [], next: data.nextPageToken || '' };
}

const int = (v) => Number(v?.integerValue ?? v?.doubleValue ?? 0) || 0;
const ts = (v) => { const t = Date.parse(v?.timestampValue || ''); return Number.isFinite(t) ? t : 0; };

(async () => {
  const token = await accessToken();
  const now = Date.now();

  let pageToken = '';
  const rooms = [];
  do {
    const page = await listDocs(token, 'rooms', pageToken);
    rooms.push(...page.docs);
    pageToken = page.next;
  } while (pageToken && rooms.length < 5000);

  console.log(`\n=== إجمالي الغرف في قاعدة البيانات: ${rooms.length} ===\n`);

  const ghosts = [];
  const healthy = [];

  for (const doc of rooms) {
    const roomId = doc.name.split('/').pop();
    const f = doc.fields || {};
    const memberCount = int(f.memberCount);
    const ownerId = f.ownerId?.stringValue || '';
    const createdAt = ts(f.createdAt);
    const updatedAt = ts(f.updatedAt) || createdAt;
    const ageMin = createdAt ? Math.round((now - createdAt) / 60000) : -1;
    const idleMin = updatedAt ? Math.round((now - updatedAt) / 60000) : -1;

    const membersPage = await listDocs(token, `rooms/${roomId}/members`);
    const realMembers = membersPage.docs.filter(
      (m) => m.fields?.isBot?.booleanValue !== true,
    );

    const reasons = [];
    if (!ownerId) reasons.push('بلا مالك');
    if (realMembers.length === 0) reasons.push('لا أعضاء بشريين');
    if (realMembers.length === 0 && memberCount > 0) reasons.push(`العدّاد ${memberCount} لكن لا أعضاء`);

    const record = {
      roomId, memberCount, realMembers: realMembers.length, ownerId: ownerId || '(فارغ)',
      ageMin, idleMin, name: f.name?.stringValue || '',
    };

    // تصنيف: شبح = لا أعضاء بشريين (أو بلا مالك) ومع ذلك ما زالت موجودة.
    if (realMembers.length === 0 || !ownerId) ghosts.push({ ...record, reasons });
    else healthy.push(record);
  }

  console.log(`--- غرف سليمة (لها مالك وأعضاء): ${healthy.length} ---`);
  for (const r of healthy.slice(0, 20)) {
    console.log(`  ✓ ${r.roomId} | «${r.name}» | عدّاد=${r.memberCount} أعضاء=${r.realMembers} | عمر=${r.ageMin}د خمول=${r.idleMin}د`);
  }
  if (healthy.length > 20) console.log(`  ... و${healthy.length - 20} أخرى`);

  console.log(`\n--- غرف مشتبهة (شبح محتمل): ${ghosts.length} ---`);
  for (const r of ghosts) {
    console.log(`  ✗ ${r.roomId} | «${r.name}» | مالك=${r.ownerId} عدّاد=${r.memberCount} أعضاء=${r.realMembers} | عمر=${r.ageMin}د خمول=${r.idleMin}د`);
    console.log(`      الأسباب: ${r.reasons.join(' · ')}`);
  }

  console.log(`\n=== الخلاصة ===`);
  console.log(`  سليمة: ${healthy.length} | مشتبهة: ${ghosts.length}`);
})();
