// حرّاس المرحلة الأمنية الأولى في الخادم:
// 1. HMAC قائمة الأعضاء يفشل مغلقاً بلا سر مخصص، ولا يقبل شهادة Agora.
// 2. الترويسات الداخلية من العميل تُجرَّد عند الحدود العامة والموجّهات.
// 3. عضوية الألعاب المستوردة تفشل مغلقة عند تعذّر التحقق.
import assert from 'node:assert/strict';

import {
  hasRoomMembersHmacSecret,
  signRoomMembers,
  verifyRoomMembersHmac,
} from '../src/room_members_hmac.js';
import {
  isInternalHeader,
  stripInternalHeaders,
} from '../src/internal_headers.js';
import { handleGameRoute as dominoRoute } from '../src/imported_games/domino/route.js';
import { handleGameRoute as rpsRoute } from '../src/imported_games/rock-paper-scissors/route.js';
import { handleGameRoute as clashRoute } from '../src/imported_games/clash-of-geniuses/route.js';
import { handleGameRoute as darkIslandRoute } from '../src/imported_games/dark-island/route.js';

const membersJson = JSON.stringify([{ uid: 'u1', role: 'owner' }]);
const ctx = { roomId: 'room1', uid: 'u1', membersJson };

// ── HMAC: غياب السر رفض، لا مرور ──────────────────────────────────────────
assert.equal(hasRoomMembersHmacSecret({}), false);
assert.equal(await signRoomMembers({}, ctx), '');
assert.equal(
  await verifyRoomMembersHmac({}, { ...ctx, providedSig: 'anything' }),
  false,
  'بلا سر يجب أن يُرفض أي توقيع',
);
assert.equal(
  await verifyRoomMembersHmac({}, { ...ctx, providedSig: '' }),
  false,
);

// شهادة Agora وحدها ليست سراً بديلاً بعد الآن.
const agoraOnly = { AGORA_APP_CERTIFICATE: 'a'.repeat(32) };
assert.equal(hasRoomMembersHmacSecret(agoraOnly), false);
assert.equal(await signRoomMembers(agoraOnly, ctx), '');

// ── HMAC: الصحيح يُقبل، والمعدَّل وسياق آخر يُرفضان ───────────────────────
const env = { ROOM_MEMBERS_HMAC_KEY: 'test-only-hmac-key' };
const sig = await signRoomMembers(env, ctx);
assert.ok(sig.length > 0);
assert.equal(await verifyRoomMembersHmac(env, { ...ctx, providedSig: sig }), true);
assert.equal(
  await verifyRoomMembersHmac(env, {
    ...ctx,
    membersJson: JSON.stringify([{ uid: 'attacker', role: 'owner' }]),
    providedSig: sig,
  }),
  false,
  'قائمة معدّلة بعد التوقيع تُرفض',
);
assert.equal(
  await verifyRoomMembersHmac(env, { ...ctx, roomId: 'room2', providedSig: sig }),
  false,
  'توقيع غرفة أخرى يُرفض',
);
assert.equal(
  await verifyRoomMembersHmac(env, { ...ctx, uid: 'u2', providedSig: sig }),
  false,
  'توقيع مستخدم آخر يُرفض',
);
assert.equal(
  await verifyRoomMembersHmac(
    { ROOM_MEMBERS_HMAC_KEY: 'other-key' },
    { ...ctx, providedSig: sig },
  ),
  false,
);

// ── تجريد الترويسات الداخلية ──────────────────────────────────────────────
for (const name of [
  'X-GamePlanet-Internal',
  'x-gameplanet-removal-reason',
  'X-GamePlanet-User-Id',
  'x-gameplanet-is-owner',
  'X-Requester-Id',
  'x-requester-admin',
]) {
  assert.equal(isInternalHeader(name), true, name);
}
for (const name of [
  'Authorization',
  'X-Device-Fingerprint',
  'X-GamePlanet-Admin-Token',
  'X-GamePlanet-Language',
  'Upgrade',
]) {
  assert.equal(isInternalHeader(name), false, name);
}

const stripped = stripInternalHeaders(
  new Request('https://worker.example/v1/domino/room1', {
    headers: {
      Authorization: 'Bearer token',
      'X-GamePlanet-Internal': 'room-presence',
      'X-GamePlanet-User-Id': 'victim',
      'X-Requester-Admin': 'true',
      'X-GamePlanet-Language': 'ar',
    },
  }),
);
assert.equal(stripped.headers.get('x-gameplanet-internal'), null);
assert.equal(stripped.headers.get('x-gameplanet-user-id'), null);
assert.equal(stripped.headers.get('x-requester-admin'), null);
assert.equal(stripped.headers.get('authorization'), 'Bearer token');
assert.equal(stripped.headers.get('x-gameplanet-language'), 'ar');

// ── عضوية الألعاب المستوردة تفشل مغلقة ────────────────────────────────────
function sharedWith(membership, user = { uid: 'u1' }) {
  return {
    verifyFirebaseUser: async () => user,
    verifyRoomMembership: async () => membership,
    verifyRoomOwner: async () => false,
    verifyRoomGameManager: async () => false,
    readRoomMemberEligibility: async () => ({ ok: true, members: [] }),
    response: (body, status) =>
      new Response(JSON.stringify(body), { status }),
  };
}

const routes = [
  ['domino', dominoRoute, '/v1/domino/room1'],
  ['rock-paper-scissors', rpsRoute, '/v1/rock-paper-scissors/room1'],
  ['clash-of-geniuses', clashRoute, '/v1/clash-of-geniuses/room1'],
  ['dark-island', darkIslandRoute, '/v1/dark-island/room1'],
];

for (const [name, route, path] of routes) {
  const url = new URL(`https://worker.example${path}`);
  const request = new Request(url, { headers: { Upgrade: 'websocket' } });

  const unconfigured = await route(
    request,
    {},
    url,
    sharedWith({ configured: false, isMember: false }),
  );
  assert.equal(
    unconfigured.status,
    503,
    `${name}: تعذّر التحقق من العضوية يجب أن يغلق بـ503 لا أن يسمح`,
  );

  const notMember = await route(
    new Request(url, { headers: { Upgrade: 'websocket' } }),
    {},
    url,
    sharedWith({ configured: true, isMember: false }),
  );
  assert.equal(notMember.status, 403, `${name}: غير العضو يُرفض بـ403`);
}

// الدومينو: rateLimited بلا uid يُرفض بـ429 لا يكمل بهوية مجهولة.
{
  const url = new URL('https://worker.example/v1/domino/room1');
  const res = await dominoRoute(
    new Request(url, { headers: { Upgrade: 'websocket' } }),
    {},
    url,
    sharedWith(
      { configured: true, isMember: true },
      { rateLimited: true },
    ),
  );
  assert.equal(res.status, 429);
}

// الدومينو: ترويسة الإزالة الداخلية من العميل لا تصل الكائن.
{
  let forwarded = null;
  const env = {
    DOMINO_MATCH: {
      idFromName: (name) => name,
      get: () => ({
        fetch: async (req) => {
          forwarded = req;
          return new Response('ok');
        },
      }),
    },
  };
  const shared = sharedWith({ configured: true, isMember: true });
  shared.readRoomMemberEligibility = async () => ({
    ok: true,
    members: [{ uid: 'u1', role: 'owner' }],
  });
  const url = new URL('https://worker.example/v1/domino/room1');
  const res = await dominoRoute(
    new Request(url, {
      headers: {
        Upgrade: 'websocket',
        'X-GamePlanet-Internal': 'room-presence',
        'X-GamePlanet-User-Id': 'victim',
        'X-GamePlanet-Removal-Reason': 'voluntary_leave',
      },
    }),
    env,
    url,
    shared,
  );
  assert.equal(res.status, 200);
  assert.equal(forwarded.headers.get('x-gameplanet-internal'), null);
  assert.equal(forwarded.headers.get('x-gameplanet-removal-reason'), null);
  assert.equal(
    forwarded.headers.get('x-gameplanet-user-id'),
    'u1',
    'الهوية الممررة من الرمز المُتحقَّق منه، لا من ترويسة العميل',
  );
}

console.log('worker_security_phase1_test: all assertions passed');
