import assert from 'node:assert/strict';
import test from 'node:test';

import {
  ONLINE_PRESENCE_MAX_AGE_MS,
  hasFreshOnlinePresence,
  isHiddenFromDirectory,
  listOnlineDirectory,
} from '../src/user_directory.js';
import testPrivateKey from './test_service_account_key.mjs';

const now = Date.parse('2026-08-24T12:00:00.000Z');

function documentWithPresence(presence, updatedAt) {
  return {
    fields: {
      presence: { stringValue: presence },
      presenceUpdatedAt: { timestampValue: updatedAt },
    },
  };
}

test('directory includes an online account with a fresh server timestamp', () => {
  const document = documentWithPresence(
    'online',
    new Date(now - ONLINE_PRESENCE_MAX_AGE_MS + 1).toISOString(),
  );
  assert.equal(hasFreshOnlinePresence(document, now), true);
});

test('directory rejects stale, offline, and timestamp-less presence records', () => {
  assert.equal(
    hasFreshOnlinePresence(
      documentWithPresence(
        'online',
        new Date(now - ONLINE_PRESENCE_MAX_AGE_MS - 1).toISOString(),
      ),
      now,
    ),
    false,
  );
  assert.equal(
    hasFreshOnlinePresence(documentWithPresence('offline', new Date(now).toISOString()), now),
    false,
  );
  assert.equal(hasFreshOnlinePresence({ fields: { presence: { stringValue: 'online' } } }, now), false);
});

// ── وضع التخفي: من طلب ألّا يظهر لا يظهر ────────────────────────────────
//
// **العطل الذي يحرسه هذا القسم:** العميل كان لا يكتب `invisibleMode` أصلاً،
// وحتى بعد كتابته تبقى وثائق قديمة بحضور `online` وتخفي `true`. فالاعتماد
// على `presence` وحده يجعل ظهور المستخدم مرهوناً بإصدار تطبيقه — والخصوصية
// لا تُترك لسلوك طرف آخر.

test('a document that declares invisible is hidden from the online list', () => {
  assert.equal(
    isHiddenFromDirectory({
      fields: { presence: { stringValue: 'online' }, invisibleMode: { booleanValue: true } },
    }),
    true,
  );
});

test('absence, false, or a malformed value keeps the account visible', () => {
  // **الفحص المضاد:** الغياب لا يعني «أخفِه». لو عُومل الغياب كتخفي
  // لاختفى كل مستخدم قديم من قائمة المتصلين بعد التحديث.
  assert.equal(isHiddenFromDirectory({ fields: { presence: { stringValue: 'online' } } }), false);
  assert.equal(
    isHiddenFromDirectory({ fields: { invisibleMode: { booleanValue: false } } }),
    false,
  );
  assert.equal(
    isHiddenFromDirectory({ fields: { invisibleMode: { stringValue: 'true' } } }),
    false,
  );
  assert.equal(isHiddenFromDirectory({}), false);
  assert.equal(isHiddenFromDirectory(undefined), false);
});

test('empty online query result does not fall back to scanning all users', async () => {
  const realFetch = globalThis.fetch;
  const requestedUrls = [];
  const env = {
    FIREBASE_PROJECT_ID: 'demo',
    FIREBASE_ADMIN_SERVICE_ACCOUNT_JSON: JSON.stringify({
      client_email: 'test@example.com',
      private_key: testPrivateKey,
    }),
  };
  globalThis.fetch = async (url) => {
    const href = String(url);
    requestedUrls.push(href);
    if (href.includes('oauth2.googleapis.com/token')) {
      return new Response(
        JSON.stringify({ access_token: 'tok', expires_in: 3600 }),
        { status: 200 },
      );
    }
    if (href.includes(':runQuery')) {
      return new Response(JSON.stringify([{ readTime: '2026-01-01T00:00:00Z' }]), {
        status: 200,
      });
    }
    throw new Error(`Unexpected full collection request: ${href}`);
  };
  try {
    const result = await listOnlineDirectory(env, 'requester-1');
    assert.equal(result.ok, true);
    assert.deepEqual(result.users, []);
    assert.equal(
      requestedUrls.some((href) => href.endsWith('/documents/users?pageSize=300')),
      false,
    );
  } finally {
    globalThis.fetch = realFetch;
  }
});
