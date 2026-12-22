export async function handleGameRoute(request, env, url, shared) {
  if (request.method !== 'GET') {
    return shared.response({ type: 'error', code: 'method_not_allowed' }, 405);
  }
  if (!url.pathname.startsWith('/v1/quality-fixture/')) {
    return shared.response({ type: 'error', code: 'not_found' }, 404);
  }
  const firebaseUser = await shared.verifyFirebaseUser(request, env);
  // `rateLimited` كائن صحيح منطقياً بلا `uid`، فيمرّ من `if (!firebaseUser)`
  // ويُكمل الطلب بهوية مجهولة. وفحص `uid` يمنع أي كائن آخر بلا هوية.
  //
  // **وهذا الملف مثالٌ مرجعي يُنسخ عنه كل لعبة مستوردة**، فالثغرة فيه تنتشر
  // مع كل استيراد جديد. ولذلك يُصلَح هنا كما في المسارات الحقيقية.
  if (firebaseUser?.rateLimited) {
    return shared.response({ type: 'error', code: 'rate_limited' }, 429);
  }
  if (!firebaseUser || !firebaseUser.uid) {
    return shared.response({ type: 'error', code: 'unauthenticated' }, 401);
  }
  const roomId = url.pathname.substring('/v1/quality-fixture/'.length);
  const membership = await shared.verifyRoomMembership(env, roomId, firebaseUser.uid);
  if (!membership.configured) {
    return shared.response({ type: 'error', code: 'firestore_unavailable' }, 503);
  }
  if (!membership.isMember) {
    return shared.response({ type: 'error', code: 'room_membership_required' }, 403);
  }
  const durableId = env.QUALITY_FIXTURE_MATCH.idFromName(roomId);
  return env.QUALITY_FIXTURE_MATCH.get(durableId).fetch(request);
}
