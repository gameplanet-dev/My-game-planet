export async function handleGameRoute(request, env, url, shared) {
  if (url.pathname !== "/v1/dark-island" && !url.pathname.startsWith("/v1/dark-island/")) {
    return new Response("Not found", { status: 404 });
  }

  if (request.method !== "GET") {
    return new Response("Method not allowed", { status: 405 });
  }

  if (!shared || typeof shared.verifyFirebaseUser !== "function" ||
      typeof shared.verifyRoomMembership !== "function" ||
      typeof shared.verifyRoomOwner !== "function") {
    return new Response("GamePlanet shared verification adapter is required", { status: 500 });
  }

  const user = await shared.verifyFirebaseUser(request, env);
  // `rateLimited` كائن صحيح منطقياً بلا `uid`، فيمرّ من `if (!user)` ويُكمل
  // الطلب بهوية مجهولة. وفحص `uid` يمنع أي كائن آخر بلا هوية.
  if (user?.rateLimited) return new Response("Too Many Requests", { status: 429 });
  if (!user || !user.uid) return new Response("Unauthorized", { status: 401 });

  const pathPrefix = "/v1/dark-island/";
  const pathRoomId = url.pathname.startsWith(pathPrefix)
      ? url.pathname.slice(pathPrefix.length)
      : "";
  const roomId = pathRoomId || url.searchParams.get("roomId") || "";
  if (!/^[A-Za-z0-9_-]{1,64}$/.test(roomId)) {
    return new Response("invalid roomId", { status: 400 });
  }

  const membership = await shared.verifyRoomMembership(request, roomId, user.uid);
  // فشل مغلق: تعذّر التحقق من العضوية ليس إذن دخول.
  if (!membership || !membership.configured) {
    return new Response("Membership verification unavailable", { status: 503 });
  }
  if (!membership.isMember) {
    return new Response("Room membership required", { status: 403 });
  }

  let isOwner = await shared.verifyRoomOwner(request, roomId, user.uid);
  if (typeof shared.readRoomMemberEligibility === "function") {
    try {
      const roomMembers = await shared.readRoomMemberEligibility(roomId);
      const membersList = roomMembers && roomMembers.ok && Array.isArray(roomMembers.members)
          ? roomMembers.members
          : [];
      if (!isOwner) {
        const callerMember = membersList.find((m) => (m.uid || m.userId || m.id) === user.uid);
        if (callerMember && callerMember.role === "owner") {
          isOwner = true;
        } else if (membersList.length === 1) {
          // **كان الشرط `<= 1` فيمنح الملكية لأي متصل:** عند تعذّر قراءة الأعضاء
          // من Firestore تعود القائمة فارغة `[]`، و`0 <= 1` صحيحة — فيصير كل من
          // يفتح الاتصال «مالكاً» بكل الصلاحيات. والترقية التلقائية مشروعة في
          // حالة واحدة فقط: عضو واحد فعلي في القائمة **وهو المتصل نفسه**.
          // أما القائمة الفارغة فلا تُرقّي أحداً.
          const onlyMember = membersList[0];
          const onlyMemberId = onlyMember.uid || onlyMember.userId || onlyMember.id;
          if (onlyMemberId === user.uid) isOwner = true;
        }
      }
    } catch (_) {}
  }

  let canManageGame = isOwner;
  if (!canManageGame && typeof shared.verifyRoomGameManager === "function") {
    canManageGame = await shared.verifyRoomGameManager(request, roomId, user.uid);
  }

  if ((request.headers.get("Upgrade") || "").toLowerCase() !== "websocket") {
    return new Response("WebSocket upgrade required", { status: 426 });
  }

  if (!env?.DARK_ISLAND_MATCH) {
    return new Response("Dark Island match service unavailable", { status: 503 });
  }
  const objectId = env.DARK_ISLAND_MATCH.idFromName(roomId);
  const object = env.DARK_ISLAND_MATCH.get(objectId);
  const forwardedHeaders = new Headers(request.headers);
  // **لا نمرّر ترويسات الهوية القادمة من العميل.** `new Headers(request.headers)`
  // تنسخ كل ترويسات الطلب، وكان هذا الملف يضبط ثلاث ترويسات فقط ويترك الباقي
  // كما وصل — فيستطيع عميل معدّل أن يرسل `x-gameplanet-room-members` بقائمة
  // أعضاء مزيفة، أو `x-gameplanet-user-id` بمعرّف غيره، فتصله صلاحيات ليست له.
  // فنمسحها أولاً ثم نضبط الموثوق أدناه من الرمز المُتحقَّق منه وحده.
  // (أسماء الترويسات غير حسّاسة لحالة الأحرف، فاسم واحد لكل ترويسة يكفي.)
  for (const spoofableHeader of [
    "x-gameplanet-user-id",
    "x-gameplanet-authenticated-uid",
    "x-gameplanet-is-owner",
    "x-gameplanet-can-manage-game",
    "x-gameplanet-room-id",
    "x-gameplanet-room-owner-id",
    "x-gameplanet-room-members",
    "x-gameplanet-room-members-sig",
    "x-gameplanet-internal",
    "x-gameplanet-removal-reason",
  ]) {
    forwardedHeaders.delete(spoofableHeader);
  }
  forwardedHeaders.set("x-gameplanet-authenticated-uid", user.uid);
  forwardedHeaders.set("x-gameplanet-is-owner", String(isOwner === true));
  forwardedHeaders.set("x-gameplanet-can-manage-game", String(canManageGame === true));
  forwardedHeaders.set("x-gameplanet-room-id", roomId);
  const forwardedRequest = new Request(request, { headers: forwardedHeaders });
  return object.fetch(forwardedRequest);
}

