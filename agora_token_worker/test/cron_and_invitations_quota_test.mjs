import assert from 'node:assert/strict';
import test from 'node:test';

import worker from '../src/index.js';
import testPrivateKey from './test_service_account_key.mjs';

const ENV = {
  FIREBASE_PROJECT_ID: 'demo',
  FIREBASE_ADMIN_SERVICE_ACCOUNT_JSON: JSON.stringify({
    client_email: 'test@example.com',
    private_key: testPrivateKey,
  }),
};

async function runScheduledAtIso(isoTimestamp) {
  const realFetch = globalThis.fetch;
  const queries = [];
  const gets = [];
  globalThis.fetch = async (url, options = {}) => {
    const href = String(url);
    if (href.includes('oauth2.googleapis.com/token')) {
      return new Response(
        JSON.stringify({ access_token: 'tok', expires_in: 3600 }),
        { status: 200 },
      );
    }
    if (href.includes(':runQuery')) {
      const parsed = JSON.parse(String(options.body || '{}'));
      queries.push(parsed.structuredQuery);
      return new Response(JSON.stringify([]), { status: 200 });
    }
    gets.push(href);
    return new Response(JSON.stringify({ documents: [] }), { status: 200 });
  };
  try {
    const pending = [];
    await worker.scheduled(
      { scheduledTime: Date.parse(isoTimestamp) },
      ENV,
      { waitUntil: (promise) => pending.push(promise) },
    );
    await Promise.all(pending);
    return { queries, gets };
  } finally {
    globalThis.fetch = realFetch;
  }
}

test('scheduled sweep queries only expired invitations and skips hourly sweeps off the hour', async () => {
  const { queries, gets } = await runScheduledAtIso('2026-11-27T10:15:00.000Z');

  assert.equal(
    gets.some((href) => href.includes('/documents/invitations')),
    false,
    'expired invitation cleanup must use a filtered query instead of listing all invitations',
  );
  const invitationQuery = queries.find(
    (q) => q?.from?.[0]?.collectionId === 'invitations',
  );
  assert.ok(invitationQuery, 'expected filtered query on invitations');
  assert.equal(invitationQuery.where?.fieldFilter?.field?.fieldPath, 'expiresAt');
  assert.equal(invitationQuery.where?.fieldFilter?.op, 'LESS_THAN_OR_EQUAL');

  assert.equal(
    queries.some((q) => q?.from?.[0]?.collectionId === 'blockedUsers'),
    false,
    'blockedUsers sweep runs hourly, not every 5 minutes',
  );
  assert.equal(
    queries.some((q) => q?.from?.[0]?.collectionId === 'supportTickets'),
    false,
    'supportTickets sweep runs hourly, not every 5 minutes',
  );
});

test('scheduled sweep runs hourly block and report retention jobs during minute 00-04', async () => {
  const { queries } = await runScheduledAtIso('2026-11-27T10:00:00.000Z');

  assert.ok(
    queries.some((q) => q?.from?.[0]?.collectionId === 'invitations'),
    'invitations cleanup still runs on the hour',
  );
  assert.ok(
    queries.some((q) => q?.from?.[0]?.collectionId === 'blockedUsers'),
    'expired block sweep runs during the hourly window',
  );
  assert.ok(
    queries.some((q) => q?.from?.[0]?.collectionId === 'supportTickets'),
    'expired report sweep runs during the hourly window',
  );
});
