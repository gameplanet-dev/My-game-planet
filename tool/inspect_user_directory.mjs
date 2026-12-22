// فحص للقراءة فقط: يشرح لماذا يفشل البحث عن مستخدم موجود.
//
// **الشكوى:** «أضغط بحث يقول لي لا يوجد مستخدم بهذا الاسم وأنا متأكد أنه يوجد.»
//
// ثلاثة مرشّحين، والفحص يحسم أيّهم الفعلي:
//   1. **الترقيم**: `listFirestoreDocuments` تجلب صفحة واحدة من 300 وتُرجع
//      `nextPageToken` والخادم يتجاهله ⇒ كل من بعد الوثيقة 300 غير مرئي.
//   2. **التطبيع العربي**: المطابقة `toLowerCase().includes()` لا توحّد الألف
//      (أ إ آ ٱ ← ا) ولا التاء المربوطة (ة ← ه) ولا الياء (ى ← ي) ولا التشكيل
//      ولا الأرقام العربية. فباحثٌ يكتب «إسلام» لا يجد «اسلام».
//   3. **وثائق بلا اسم**: حسابات بلا `displayName`/`handle` لا يمكن مطابقتها أصلاً.
//
// لا يكتب شيئاً إطلاقاً.
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';

const PROJECT_ID = 'game-planet-20e91';
const STORE = path.join(os.homedir(), '.config', 'configstore', 'firebase-tools.json');
const PAGE_SIZE = 300;

async function accessToken() {
  const raw = JSON.parse(fs.readFileSync(STORE, 'utf8'));
  const tokens = raw?.tokens || {};
  const expiresAt = Number(tokens.expires_at) || 0;
  if (tokens.access_token && expiresAt > Date.now() + 60000) {
    return tokens.access_token;
  }
  const refreshToken = tokens.refresh_token;
  if (!refreshToken) throw new Error('no refresh token in firebase CLI store');
  const body = new URLSearchParams({
    grant_type: 'refresh_token',
    refresh_token: refreshToken,
    client_id: '563584335869-fgrhgmd47bqnekij5i8b5pr03ho849e6.apps.googleusercontent.com',
    client_secret: tokens.client_secret || '',
  });
  const res = await fetch('https://oauth2.googleapis.com/token', {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body,
  });
  if (!res.ok) throw new Error(`token exchange failed: ${res.status} ${await res.text()}`);
  return (await res.json()).access_token;
}

function docUrl(pathName, query = '') {
  return `https://firestore.googleapis.com/v1/projects/${PROJECT_ID}/databases/(default)/documents/${pathName}${query}`;
}

async function listDocs(token, collectionPath, pageToken = '') {
  const q = new URLSearchParams({ pageSize: String(PAGE_SIZE) });
  if (pageToken) q.set('pageToken', pageToken);
  const res = await fetch(docUrl(collectionPath, `?${q}`), {
    headers: { Authorization: `Bearer ${token}` },
  });
  if (res.status === 404) return { docs: [], next: '' };
  if (!res.ok) throw new Error(`list ${collectionPath} -> ${res.status}`);
  const data = await res.json();
  return {
    docs: Array.isArray(data.documents) ? data.documents : [],
    next: data.nextPageToken || '',
  };
}

/// نسخة طبق الأصل من `matchesQuery` الحالية في الخادم (السلوك المُشكَى منه).
function matchesQueryToday(user, query) {
  if (!query) return true;
  return (
    user.handle.toLowerCase().includes(query) ||
    user.displayName.toLowerCase().includes(query)
  );
}

/// تطبيع عربي — ما يجب أن تفعله المطابقة.
function arNormalize(value) {
  return String(value || '')
    .replace(/[\u064B-\u0652\u0670]/g, '')      // تشكيل
    .replace(/\u0640/g, '')                      // تطويل
    .replace(/[\u0623\u0625\u0622\u0671]/g, '\u0627') // أ إ آ ٱ ← ا
    .replace(/\u0649/g, '\u064A')                // ى ← ي
    .replace(/\u0626/g, '\u064A')                // ئ ← ي
    .replace(/\u0624/g, '\u0648')                // ؤ ← و
    .replace(/\u0629/g, '\u0647')                // ة ← ه
    .replace(/[\u0660-\u0669]/g, (d) => String(d.charCodeAt(0) - 0x0660))
    .replace(/[\u06F0-\u06F9]/g, (d) => String(d.charCodeAt(0) - 0x06F0))
    .replace(/\s+/g, ' ')
    .trim()
    .toLowerCase();
}

function matchesQueryFixed(user, query) {
  if (!query) return true;
  return (
    arNormalize(user.handle).includes(arNormalize(query)) ||
    arNormalize(user.displayName).includes(arNormalize(query))
  );
}

function publicUser(doc, userId) {
  const f = doc.fields || {};
  return {
    id: userId,
    displayName: f.displayName?.stringValue || '',
    handle: f.handle?.stringValue || '',
    email: f.email?.stringValue || '',
    presence: f.presence?.stringValue || 'offline',
  };
}

const query = (process.argv[2] || '').trim().toLowerCase();

(async () => {
  const token = await accessToken();

  let pageToken = '';
  const all = [];
  const pageSizes = [];
  do {
    const page = await listDocs(token, 'users', pageToken);
    pageSizes.push(page.docs.length);
    all.push(...page.docs);
    pageToken = page.next;
  } while (pageToken && all.length < 20000);

  const users = all.map((d) => publicUser(d, d.name.split('/').pop()));

  console.log('\n=== دليل المستخدمين: القياس الفعلي ===');
  console.log(`  إجمالي وثائق users : ${all.length}`);
  console.log(`  حجم الصفحات        : ${pageSizes.join(' + ')}  (حجم صفحة الخادم ${PAGE_SIZE})`);

  const named = users.filter((u) => u.displayName.trim() || u.handle.trim());
  const nameless = users.filter((u) => !u.displayName.trim() && !u.handle.trim());
  console.log(`  لها اسم أو معرّف   : ${named.length}`);
  console.log(`  **بلا اسم ولا معرّف: ${nameless.length}** (لا يمكن مطابقتها إطلاقاً)`);

  if (nameless.length > 0) {
    console.log('\n  الوثائق الصامتة (هذه لا يجدها البحث أبداً):');
    for (const u of nameless.slice(0, 12)) {
      console.log(`    • ${u.id} | بريد=${u.email || '(فارغ)'} | حالة=${u.presence}`);
    }
    if (nameless.length > 12) console.log(`    ... و${nameless.length - 12} أخرى`);
  }

  console.log('\n=== المرشّح ١: الترقيم (pagination) ===');
  const firstPage = users.slice(0, PAGE_SIZE);
  const paginationRisk = users.length > PAGE_SIZE;
  console.log(
    paginationRisk
      ? `  ✗ خطر حقيقي: ${users.length} > ${PAGE_SIZE} ⇒ مستخدمون خارج الصفحة الأولى مخفيّون.`
      : `  ✓ غير مؤثّر حالياً: ${users.length} ≤ ${PAGE_SIZE}. (لكنه سيضرب عند تجاوز ${PAGE_SIZE} — دَين تقني.)`,
  );

  console.log('\n=== المرشّح ٢: التطبيع العربي ===');
  console.log(`  نص البحث: «${query}»`);
  if (!query) {
    console.log('  (مرّر نصاً كوسيط لاختبار التطبيع، مثل: إسلام)');
  } else {
    const today = users.filter((u) => matchesQueryToday(u, query));
    const fixed = users.filter((u) => matchesQueryFixed(u, query));
    console.log(`  بالكود الحالي  : ${today.length} مطابقة`);
    console.log(`  بعد التطبيع    : ${fixed.length} مطابقة`);
    const unlocked = fixed.filter((u) => !today.includes(u));
    if (unlocked.length > 0) {
      console.log(`\n  ✗ **${unlocked.length} مستخدم يصير مرئياً بالتطبيع** — هذا هو العطل:`);
      for (const u of unlocked.slice(0, 10)) {
        console.log(`    • «${u.displayName}» @${u.handle}`);
      }
    } else if (fixed.length === today.length) {
      console.log('  ✓ لا فرق لهذا النص تحديداً.');
    }
  }

  console.log('\n=== عرض الأسماء المخزّنة (لاختبار يدوي) ===');
  for (const u of named.slice(0, 25)) {
    console.log(`    «${u.displayName}» | @${u.handle}`);
  }
})();
