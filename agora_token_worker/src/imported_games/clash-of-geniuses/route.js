export async function handleGameRoute(request, env, url, shared) {
  if (request.method !== 'GET') {
    return shared.response({ error: 'method_not_allowed' }, 405);
  }
  const firebaseUser = await shared.verifyFirebaseUser(request, env);
  // `rateLimited` كائن صحيح منطقياً بلا `uid`، فيمرّ من `if (!firebaseUser)`
  // ويُكمل الطلب بهوية مجهولة. وفحص `uid` يمنع أي كائن آخر بلا هوية.
  if (firebaseUser?.rateLimited) {
    return shared.response({ error: 'rate_limited' }, 429);
  }
  if (!firebaseUser || !firebaseUser.uid) {
    return shared.response({ error: 'unauthenticated' }, 401);
  }

  const roomId = url.pathname.substring('/v1/clash-of-geniuses/'.length);
  if (!/^[A-Za-z0-9_-]{1,64}$/.test(roomId)) {
    return shared.response({ error: 'invalid_room' }, 400);
  }
  const membership = await shared.verifyRoomMembership(request, roomId, firebaseUser.uid);
  // فشل مغلق: تعذّر التحقق من العضوية (حساب خدمة غائب أو خطأ Firestore)
  // ليس إذن دخول. كان الشرط يسمح عندها لأي موثّق بدخول أي غرفة.
  if (!membership || !membership.configured) {
    return shared.response({ error: 'firestore_admin_not_configured' }, 503);
  }
  if (!membership.isMember) {
    return shared.response({ error: 'room_membership_required' }, 403);
  }
  if (!env.CLASH_OF_GENIUSES_MATCH) {
    return shared.response({ error: 'game_not_configured' }, 503);
  }

  let isOwner = await shared.verifyRoomOwner(request, roomId, firebaseUser.uid);
  const roomMembers = await shared.readRoomMemberEligibility(roomId);
  const membersList = roomMembers && roomMembers.ok && Array.isArray(roomMembers.members)
      ? roomMembers.members
      : [];
  const ownerMember = membersList.find((m) => m.role === 'owner');
  const ownerMemberId = ownerMember
      ? (ownerMember.uid || ownerMember.userId || ownerMember.id)
      : '';
  // **لم يُعد معرّف المالك يُقرأ من العميل إطلاقًا.**
  // كان السطر التالي موجودًا هنا:
  //   const clientOwnerId = url.searchParams.get('ownerId') || ...;
  //   if (clientOwnerId && clientOwnerId === firebaseUser.uid) isOwner = true;
  // أي أن أي عضو في الغرفة يستطيع أن يفتح الاتصال بـ`?ownerId=<معرّفه هو>`
  // فيصبح «مالكًا» بكل الصلاحيات: بدء المباراة وإيقافها وإضافة البوتات
  // وحذفها واستبدال اللاعبين. والملكية الآن تُشتقّ من الخادم وحده.
  if (!isOwner) {
    const callerMember = membersList.find((m) => (m.uid || m.userId || m.id) === firebaseUser.uid);
    if (callerMember && callerMember.role === 'owner') {
      isOwner = true;
    } else if (membersList.length === 1) {
      // القائمة مقروءة وفيها عضو واحد فقط وهو المتصل نفسه: هذه الحالة المشروعة
      // الوحيدة للترقية التلقائية. أما القائمة **الفارغة** (تعذّرت القراءة) فلا
      // تُرقّي أحدًا؛ وكان الشرط `<= 1` يمنح الملكية لأي متصل عند فشل القراءة.
      const onlyMember = membersList[0];
      const onlyMemberId = onlyMember.uid || onlyMember.userId || onlyMember.id;
      if (onlyMemberId === firebaseUser.uid) isOwner = true;
    }
  }
  // **كان هذا الحساب قبل كتلة الترقية أعلاه**، فيُرسل معرّف المالك بقيمته
  // القديمة إذا صار المتصل مالكًا من قائمة الأعضاء. والمستلم كان يتدارك ذلك
  // (يقرأ المالك من القائمة أو من راية الملكية)، لكن الرسالة يجب أن تكون
  // متسقة: المعرّف يُشتقّ من الملكية **النهائية** بعد كل الترقيات.
  const ownerId = isOwner ? firebaseUser.uid : ownerMemberId;
  let canManageGame = isOwner;
  if (!canManageGame && typeof shared.verifyRoomGameManager === 'function') {
    canManageGame = await shared.verifyRoomGameManager(request, roomId, firebaseUser.uid);
  }
  const membersJson = JSON.stringify(membersList);

  if (request.headers.get('Upgrade') !== 'websocket') {
    return new Response('WebSocket upgrade required', { status: 426 });
  }

  const durableId = env.CLASH_OF_GENIUSES_MATCH.idFromName(roomId);
  const forwardedHeaders = new Headers(request.headers);
  // **لا نمرّر ترويسات الهوية القادمة من العميل.** `new Headers(request.headers)`
  // تنسخ كل ترويسات الطلب، فيستطيع عميل معدّل أن يرسل `X-GamePlanet-Is-Owner`
  // أو معرّف مستخدم غيره، ويصل إلى كائن اللعبة كأنه صادر من الخادم. فنمسحها
  // أولاً ثم نضبط الموثوق أدناه من الرمز المُتحقَّق منه وحده.
  // (أسماء الترويسات غير حسّاسة لحالة الأحرف، فاسم واحد لكل ترويسة يكفي.)
  for (const spoofableHeader of [
    'x-gameplanet-user-id',
    'x-gameplanet-authenticated-uid',
    'x-gameplanet-is-owner',
    'x-gameplanet-can-manage-game',
    'x-gameplanet-room-id',
    'x-gameplanet-room-owner-id',
    'x-gameplanet-room-members',
    'x-gameplanet-room-members-sig',
    'x-gameplanet-internal',
    'x-gameplanet-removal-reason',
  ]) {
    forwardedHeaders.delete(spoofableHeader);
  }
  forwardedHeaders.set('Upgrade', 'websocket');
  forwardedHeaders.set('X-GamePlanet-User-Id', firebaseUser.uid);
  forwardedHeaders.set('x-gameplanet-user-id', firebaseUser.uid);
  forwardedHeaders.set('x-gameplanet-authenticated-uid', firebaseUser.uid);
  forwardedHeaders.set('X-GamePlanet-Is-Owner', String(isOwner === true));
  forwardedHeaders.set('x-gameplanet-is-owner', String(isOwner === true));
  forwardedHeaders.set('X-GamePlanet-Can-Manage-Game', String(canManageGame === true));
  forwardedHeaders.set('x-gameplanet-can-manage-game', String(canManageGame === true));
  forwardedHeaders.set('X-GamePlanet-Room-Id', roomId);
  forwardedHeaders.set('x-gameplanet-room-id', roomId);
  forwardedHeaders.set('X-GamePlanet-Room-Owner-Id', ownerId);
  forwardedHeaders.set('x-gameplanet-room-owner-id', ownerId);
  forwardedHeaders.set('X-GamePlanet-Room-Members', membersJson);
  forwardedHeaders.set('x-gameplanet-room-members', membersJson);
  const rawLang = (request.headers.get('X-GamePlanet-Language') || url.searchParams.get('lang') || '').trim().toLowerCase();
  if (['ar', 'en', 'fr', 'es'].includes(rawLang)) {
    forwardedHeaders.set('X-GamePlanet-Language', rawLang);
    forwardedHeaders.set('x-gameplanet-language', rawLang);
  }

  const forwardedRequest = new Request(request, { headers: forwardedHeaders });
  return env.CLASH_OF_GENIUSES_MATCH.get(durableId).fetch(forwardedRequest);
}
