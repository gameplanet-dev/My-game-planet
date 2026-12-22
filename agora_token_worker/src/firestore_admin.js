let cachedAccessToken = null;
let cachedAccessTokenExpiresAt = 0;

const googleScopes = [
  'https://www.googleapis.com/auth/datastore',
  'https://www.googleapis.com/auth/firebase.messaging',
  'https://www.googleapis.com/auth/identitytoolkit',
].join(' ');

// عناوين Google قابلة للتجاوز اختيارياً حتى يمكن تشغيل اختبار تكامل حقيقي
// على runtime الإنتاج نفسه. القيمة الافتراضية هي العنوان الإنتاجي دائماً.
const tokenEndpoint = (env) =>
  `${env?.FIREBASE_OAUTH_BASE_URL || 'https://oauth2.googleapis.com'}/token`;

const firestoreBase = (env) =>
  env?.FIREBASE_FIRESTORE_BASE_URL || 'https://firestore.googleapis.com';

/// يقرأ وثيقة Firestore بحساب خدمة مخزّن كسِرّ في Cloudflare، لا في المصدر.
export async function readFirestoreDocument(env, documentPath) {
  const accessToken = await firestoreAccessToken(env);
  if (!accessToken) return { configured: false, ok: false, data: null };
  let response;
  if (env.__roomTransaction) {
    response = await fetch(`${firestoreBase(env)}/v1/projects/${env.FIREBASE_PROJECT_ID}/databases/(default)/documents:batchGet`, {
      method: 'POST',
      headers: { Authorization: `Bearer ${accessToken}`, 'Content-Type': 'application/json' },
      body: JSON.stringify({ documents: [firestoreDocumentName(env, documentPath)], transaction: env.__roomTransaction }),
    });
    if (response.ok) {
      const data = await response.json();
      const result = Array.isArray(data) ? data[0] : data;
      return { configured: true, ok: Boolean(result?.found), data: result?.found || null };
    }
  } else {
    response = await fetch(documentUrl(env, documentPath), {
      headers: { Authorization: `Bearer ${accessToken}` },
    });
  }
  if (!response.ok) {
    if (env.__roomTransaction && [409, 412].includes(response.status)) {
      const error = new Error('room_transaction_conflict'); error.retryRoomTransaction = true; throw error;
    }
    return { configured: response.status === 404, ok: false, data: null };
  }
  return { configured: true, ok: true, data: await response.json() };
}

/// هذه الكتابة الإدارية لا يستدعيها العميل مباشرة، بل Worker بعد توثيق هويته.
export async function writeFirestoreDocument(env, documentPath, fields) {
  const accessToken = await firestoreAccessToken(env);
  if (!accessToken) return { configured: false, ok: false };
  const response = await fetch(documentUrl(env, documentPath), {
    method: 'PATCH',
    headers: {
      Authorization: `Bearer ${accessToken}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ fields }),
  });
    return { configured: true, ok: response.ok, status: response.status };
}

export async function patchFirestoreDocument(env, documentPath, fields, fieldPaths) {
  const accessToken = await firestoreAccessToken(env);
  if (!accessToken) return { configured: false, ok: false };
  const query = Array.isArray(fieldPaths) && fieldPaths.length > 0
    ? '?' + fieldPaths.map((p) => `updateMask.fieldPaths=${encodeURIComponent(p)}`).join('&')
    : '';
  const response = await fetch(`${documentUrl(env, documentPath)}${query}`, {
    method: 'PATCH',
    headers: {
      Authorization: `Bearer ${accessToken}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({ fields }),
  });
  return { configured: true, ok: response.ok, status: response.status };
}

export async function deleteFirestoreDocument(env, documentPath) {
  const accessToken = await firestoreAccessToken(env);
  if (!accessToken) return { configured: false, ok: false };
  const response = await fetch(documentUrl(env, documentPath) + (env.__roomTransaction
    ? `?transaction=${encodeURIComponent(env.__roomTransaction)}` : ''), {
    method: 'DELETE',
    headers: { Authorization: `Bearer ${accessToken}` },
  });
  const body = await response.text();
  return { configured: true, ok: response.ok || response.status === 404, status: response.status, body };
}

export async function listFirestoreDocuments(env, collectionPath, pageToken = '') {
  const accessToken = await firestoreAccessToken(env);
  if (!accessToken) return { configured: false, ok: false, documents: [] };
  const query = new URLSearchParams({ pageSize: '300' });
  if (env.__roomTransaction) query.set('transaction', env.__roomTransaction);
  if (pageToken) query.set('pageToken', pageToken);
  const response = await fetch(`${documentUrl(env, collectionPath)}?${query}`, {
    headers: { Authorization: `Bearer ${accessToken}` },
  });
  if (response.status === 404) {
    return { configured: true, ok: true, documents: [], nextPageToken: '' };
  }
  if (!response.ok) {
    if (env.__roomTransaction && [409, 412].includes(response.status)) {
      const error = new Error('room_transaction_conflict'); error.retryRoomTransaction = true; throw error;
    }
    return { configured: false, ok: false, documents: [] };
  }
  const data = await response.json();
  return {
    configured: true,
    ok: true,
    documents: Array.isArray(data.documents) ? data.documents : [],
    nextPageToken: typeof data.nextPageToken === 'string'
      ? data.nextPageToken
      : '',
  };
}

/// استعلام إداري محدود يستخدمه Worker لقراءة دليل المستخدمين المتصلين دون
/// فتح قراءة قائمة المستخدمين كاملة للتطبيق.
export async function queryFirestoreDocuments(env, structuredQuery) {
  const accessToken = await firestoreAccessToken(env);
  if (!accessToken) return { configured: false, ok: false, documents: [] };
  const response = await fetch(
    `${firestoreBase(env)}/v1/projects/${env.FIREBASE_PROJECT_ID}` +
      '/databases/(default)/documents:runQuery',
    {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${accessToken}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ structuredQuery }),
    },
  );
  if (!response.ok) {
    if (env.__roomTransaction && [409, 412].includes(response.status)) {
      const error = new Error('room_transaction_conflict'); error.retryRoomTransaction = true; throw error;
    }
    return { configured: false, ok: false, documents: [] };
  }
  const entries = await response.json();
  return {
    configured: true,
    ok: true,
    documents: Array.isArray(entries)
      ? entries.map((entry) => entry.document).filter(Boolean)
      : [],
  };
}

/// يُعاد استعمال رمز OAuth قصير العمر ذاته لعمليات Firestore وFCM.
export async function serviceAccountAccessToken(env) {
  return firestoreAccessToken(env);
}

export async function commitFirestoreWrites(env, writes) {
  const accessToken = await firestoreAccessToken(env);
  if (!accessToken) return { configured: false, ok: false };
  const response = await fetch(
    `${firestoreBase(env)}/v1/projects/${env.FIREBASE_PROJECT_ID}` +
      '/databases/(default)/documents:commit',
    {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${accessToken}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({ writes, ...(env.__roomTransaction ? { transaction: env.__roomTransaction } : {}) }),
    },
  );
  if (!response.ok) {
    const errorBody = await response.text();
    console.error('commitFirestoreWrites failed:', response.status, errorBody);
  }
  if (response.ok && env.__roomTransactionState) env.__roomTransactionState.committed = true;
  if (!response.ok && env.__roomTransaction && [409, 412].includes(response.status)) {
    const error = new Error('room_transaction_conflict'); error.retryRoomTransaction = true; throw error;
  }
  return { configured: true, ok: response.ok };
}

export function firestoreDocumentName(env, documentPath) {
  return `projects/${env.FIREBASE_PROJECT_ID}/databases/(default)/documents/${documentPath}`;
}

function documentUrl(env, documentPath) {
  return `${firestoreBase(env)}/v1/projects/${env.FIREBASE_PROJECT_ID}` +
    `/databases/(default)/documents/${documentPath}`;
}

async function firestoreAccessToken(env) {
  const now = Math.floor(Date.now() / 1000);
  if (cachedAccessToken && cachedAccessTokenExpiresAt > now + 60) {
    return cachedAccessToken;
  }
  // استخدم الحساب الإداري المخصص أولًا للقراءة والكتابة والإرسال،
  // مع إبقاء الحساب القديم كبديل توافقًا مع البيئات السابقة.
  const rawServiceAccount =
    env.FIREBASE_ADMIN_SERVICE_ACCOUNT_JSON ||
    env.FIREBASE_SERVICE_ACCOUNT_JSON;
  if (!rawServiceAccount) return null;
  let serviceAccount;
  try {
    serviceAccount = JSON.parse(rawServiceAccount);
  } catch (_) {
    return null;
  }
  const clientEmail = serviceAccount.client_email;
  const privateKey = serviceAccount.private_key;
  if (typeof clientEmail !== 'string' || typeof privateKey !== 'string') {
    return null;
  }
  try {
    const issuedAt = Math.floor(Date.now() / 1000);
    const unsignedToken = `${base64UrlJson({ alg: 'RS256', typ: 'JWT' })}.` +
      base64UrlJson({
        iss: clientEmail,
        scope: googleScopes,
        aud: tokenEndpoint(env),
        iat: issuedAt,
        exp: issuedAt + 3600,
      });
    const key = await crypto.subtle.importKey(
      'pkcs8',
      pemToBytes(privateKey),
      { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
      false,
      ['sign'],
    );
    const signature = await crypto.subtle.sign(
      'RSASSA-PKCS1-v1_5',
      key,
      new TextEncoder().encode(unsignedToken),
    );
    const assertion = `${unsignedToken}.${base64UrlBytes(signature)}`;
    const response = await fetch(tokenEndpoint(env), {
      method: 'POST',
      headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
      body: new URLSearchParams({
        grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
        assertion,
      }),
    });
    if (!response.ok) return null;
    const tokenData = await response.json();
    if (typeof tokenData.access_token !== 'string') return null;
    cachedAccessToken = tokenData.access_token;
    cachedAccessTokenExpiresAt = issuedAt + (Number(tokenData.expires_in) || 3600);
    return cachedAccessToken;
  } catch (_) {
    return null;
  }
}

function pemToBytes(pem) {
  const base64 = pem
    .replace(/-----BEGIN PRIVATE KEY-----/g, '')
    .replace(/-----END PRIVATE KEY-----/g, '')
    .replace(/\s/g, '');
  const binary = atob(base64);
  const bytes = new Uint8Array(binary.length);
  for (let index = 0; index < binary.length; index += 1) {
    bytes[index] = binary.charCodeAt(index);
  }
  return bytes.buffer;
}

function base64UrlJson(value) {
  return base64UrlBytes(new TextEncoder().encode(JSON.stringify(value)));
}

function base64UrlBytes(value) {
  const bytes = new Uint8Array(value);
  let binary = '';
  for (const byte of bytes) binary += String.fromCharCode(byte);
  return btoa(binary)
    .replace(/\+/g, '-')
    .replace(/\//g, '_')
    .replace(/=+$/g, '');
}

// Every policy read and write shares one Firestore snapshot. Admin credentials
// do not turn a separate read followed by a batch into a transaction.
export async function withRoomTransaction(env, operation) {
  if (env.__roomTransaction) return operation(env);
  const accessToken = await firestoreAccessToken(env);
  if (!accessToken) return { status: 503, body: { error: 'firestore_admin_not_configured' } };
  const base = `${firestoreBase(env)}/v1/projects/${env.FIREBASE_PROJECT_ID}/databases/(default)/documents`;
  const headers = { Authorization: `Bearer ${accessToken}`, 'Content-Type': 'application/json' };
  for (let attempt = 0; attempt < 4; attempt++) {
    const begin = await fetch(`${base}:beginTransaction`, {
      method: 'POST', headers, body: JSON.stringify({ options: { readWrite: {} } }),
    });
    if (!begin.ok) return { status: 503, body: { error: 'room_transaction_unavailable' } };
    const { transaction } = await begin.json();
    if (!transaction) return { status: 503, body: { error: 'room_transaction_unavailable' } };
    const state = { committed: false };
    try {
      return await operation({ ...env, __roomTransaction: transaction, __roomTransactionState: state });
    } catch (error) {
      if (!error.retryRoomTransaction) throw error;
      if (attempt === 3) return { status: 409, body: { error: 'room_changed_retry' } };
      await new Promise(resolve => setTimeout(resolve, 25 * (attempt + 1)));
    } finally {
      if (!state.committed) {
        try { await fetch(`${base}:rollback`, { method: 'POST', headers, body: JSON.stringify({ transaction }) }); } catch (_) {}
      }
    }
  }
}
