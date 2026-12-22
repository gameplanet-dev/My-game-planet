const googleTokenUrl = 'https://oauth2.googleapis.com/token';
const firestoreScope = 'https://www.googleapis.com/auth/datastore';
const identityScope = 'https://www.googleapis.com/auth/identitytoolkit';

/**
 * حذف حساب موثق. لا يقبل uid من التطبيق؛ يعتمد حصراً على uid داخل رمز Firebase
 * الذي تحققت منه نقطة الدخول في Worker. يتطلب إعادة تحقق لا تزيد على خمس دقائق.
 */
export async function handleAccountDeletion(request, env, firebaseUser) {
  if (!env.FIREBASE_ADMIN_SERVICE_ACCOUNT_JSON) {
    return jsonResponse({ error: 'account_deletion_not_configured' }, 503);
  }
  let body;
  try {
    body = await request.json();
  } catch (_) {
    return jsonResponse({ error: 'invalid_confirmation' }, 400);
  }
  if (body?.confirm !== 'DELETE_MY_GAMEPLANET_ACCOUNT') {
    return jsonResponse({ error: 'invalid_confirmation' }, 400);
  }
  if (!hasRecentAuthentication(request.headers.get('Authorization'))) {
    return jsonResponse({ error: 'recent_login_required' }, 401);
  }

  try {
    const serviceAccount = JSON.parse(env.FIREBASE_ADMIN_SERVICE_ACCOUNT_JSON);
    const accessToken = await getAdminAccessToken(serviceAccount);
    await deleteAccountData(env, firebaseUser.uid, accessToken);
    await deleteAuthenticationUser(env.FIREBASE_PROJECT_ID, firebaseUser.uid, accessToken);
    return new Response(null, { status: 204, headers: corsHeaders() });
  } catch (error) {
    console.error('account_deletion_failed', error);
    return jsonResponse({ error: 'account_deletion_failed' }, 502);
  }
}

function hasRecentAuthentication(authorization) {
  const token = authorization?.startsWith('Bearer ')
    ? authorization.slice(7)
    : '';
  const payload = token.split('.')[1];
  if (!payload) return false;
  try {
    const normalized = payload.replace(/-/g, '+').replace(/_/g, '/');
    const claims = JSON.parse(atob(normalized));
    const authTime = Number(claims.auth_time ?? 0);
    return authTime > 0 && Date.now() / 1000 - authTime <= 5 * 60;
  } catch (_) {
    return false;
  }
}

/// يمسح كل ما يخصّ الحساب من Firestore ومخازن الكائنات.
///
/// ── ما كان يبقى بعد «حذف الحساب» ────────────────────────────────────────
///
/// الحذف كان يمسح: الغرف المملوكة، ووثائق العضوية، والمحادثات، والدعوات،
/// ورسائل الغرف، ووثيقة المستخدم. **ويترك خمسة أشياء:**
///
///  1. **الصداقة في الاتجاه المقابل** (`users/{الآخر}/friends/{uid}`): فتبقى
///     بطاقة صديق باسم حساب لم يبق له وجود، ولا يستطيع الآخر حذفها لأن
///     واجهة الصداقة تفتح ملفاً لا موجوداً.
///  2. **الحظر في الاتجاه المقابل** (`users/{الآخر}/blockedUsers/{uid}`):
///     أخطر من الأولى — الحظر يمنع صاحب الحساب الجديد (إن عاد بالبريد نفسه)
///     من مراسلة من حظره يوماً، وهو لا يذكر السبب ولا يستطيع رفعه.
///  3. **عدّاد أعضاء الغرف**: يُحذف عضو ولا يُنقص العدّاد، فتبقى الغرفة تعدّ
///     عضواً غائباً إلى الأبد، و«من في الغرفة» تكذب على الحاضرين.
///  4. **تذاكر الدعم ومقاطع أدلتها**: وثيقة بتذكرة عن شخص حُذف حسابه، ومقطع
///     صوتي في `REPORT_EVIDENCE` بلا مهلة انتهاء (بخلاف `VOICE_MESSAGES`)
///     ⇒ يبقى **إلى الأبد**.
///  5. **وثيقة جهاز الإدارة** (`adminDevices/{البصمة}`): لو كان الحساب مشرفاً
///     سابقاً بقيت بصمة جهازه مصرّحة فيمنح `verifyFirebaseUser` صلاحية إشراف
///     لصاحب الحساب التالي على الجهاز نفسه.
///
/// **واثنان آخران أُغلقا لاحقاً، وهما من صنف «الحذف الذي لا يحذف»:**
///
///  6. **مقاطع الرسائل الصوتية في `VOICE_MESSAGES`**: كانت وثائق الرسائل
///     تُحذف والمقاطع تبقى حتى انتهاء `TTL_MS` (سبعة أيام) — وقراءتها بلا
///     مصادقة، فمن حفظ الرابط يسمع صوت حساب حُذف.
///  7. **الغرف المملوكة المأهولة**: كانت تُحذف بكل من فيها. فحذف شخص لحسابه
///     كان يطرد غيره من غرفة يلعبون فيها، بلا إشعار ولا سبب. والآن تُسلَّم
///     لأقدم عضو بشري، ولا تُحذف إلا إن لم يبقَ فيها بشر.
///
/// **والترتيب مقصود:** بصمة الجهاز تُقرأ من وثيقة المستخدم **قبل** جمعها
/// للحذف، لأن بعد الحذف لا وثيقة تُقرأ.
/// **مُصدَّرة للاختبار وحده.** لا يناديها أحد خارج هذا الملف في الإنتاج؛
/// لكنها المسار الذي لا رجعة فيه، فبقاؤها بلا اختبار سلوكي كان ثغرة في
/// التغطية لا في الشيفرة.
export async function deleteAccountData(env, uid, accessToken) {
  const projectId = env.FIREBASE_PROJECT_ID;
  const base = firestoreBase(projectId);
  const deletePaths = new Set();

  // الغرف المملوكة تحذف كاملةً، والعضوية في غرف الآخرين تزال فقط.
  //
  // **إلا غرفة فيها بشر آخرون.** كان الحذف يمحو الغرفة بكل من فيها لأن
  // `ownerId` صار لحساب لم يبق له وجود. والنتيجة: حذف شخص لحسابه يُطرد
  // **غيره** من غرفة كانوا يلعبون فيها — عقوبة على أطراف لم يرتكبوا شيئاً،
  // وبلا أي إشعار. والقاعدة الآن: إن وُجد عضو بشري آخر انتقلت الملكية إليه
  // وبقيت الغرفة، وإن لم يوجد فلا معنى لغرفة بلا مالك فتُحذف.
  const ownedRooms = await runQuery(projectId, accessToken, collectionQuery('rooms', 'ownerId', uid));
  const ownedRoomNames = new Set();
  for (const room of ownedRooms) {
    ownedRoomNames.add(room.name);
    const successorId = await findRoomSuccessor(projectId, accessToken, room.name, uid);
    if (successorId) {
      await transferRoomOwnership(projectId, accessToken, room, successorId, uid, deletePaths);
      await notifyRoomPresenceLeave(env, documentIdOf(room.name), uid);
      continue;
    }
    await collectDocumentRecursively(projectId, accessToken, room.name, deletePaths);
    await notifyRoomPresenceLeave(env, documentIdOf(room.name), uid);
  }
  // وثيقة العضو تحمل uid في المعرّف، لا في حقل userId مخزن. نفحص الغرف
  // غير المملوكة واحدةً واحدة ونحذف وثيقة العضوية إن وُجدت.
  const allRooms = await runQuery(projectId, accessToken, allDocumentsQuery('rooms'));
  for (const room of allRooms) {
    // الغرف المملوكة تُحذف كاملةً أعلاه — ولا معنى لإنقاص عدّاد غرفة تُمسح.
    if (ownedRoomNames.has(room.name)) continue;
    const membershipPath = `${room.name}/members/${uid}`;
    if (await documentExists(projectId, accessToken, membershipPath)) {
      deletePaths.add(membershipPath);
      await decrementRoomMemberCount(projectId, accessToken, room);
      await notifyRoomPresenceLeave(env, documentIdOf(room.name), uid);
    }
  }

  // **وحضور التطبيق يُطفأ.** الغرف تُنبّه عبر `ROOM_PRESENCE` أعلاه (كل غرفة
  // غادرها)، لكن `APPLICATION_PRESENCE` كائن مستقلّ باسم المستخدم يحمل
  // «متصل الآن / في غرفة كذا». فبلا هذا النداء يبقى الحساب المحذوف ظاهراً
  // «متصلًا» في شاشة أصدقائه إلى أن تنتهي مهلة الكائن — أي أن حذف الحساب
  // لا يُخفيه.
  await notifyApplicationPresenceDisconnected(env, uid);

  // **الصداقات: الوثيقة والمقابل.** حذف وثيقة `friendships/{id}` يُنهي
  // العلاقة في السجل المشترك، لكن قوائم الأصدقاء تُقرأ من مجموعات فرعية تحت
  // كل مستخدم — فتبقى بطاقة باسم الحساب المحذوف عند الطرف الآخر.
  const friendships = await runQuery(
    projectId,
    accessToken,
    arrayContainsQuery('friendships', 'participants', uid),
  );
  for (const friendship of friendships) {
    await collectDocumentRecursively(projectId, accessToken, friendship.name, deletePaths);
    const participants = friendship.fields?.participants?.arrayValue?.values ?? [];
    for (const participant of participants) {
      const otherId = participant.stringValue;
      if (!otherId || otherId === uid) continue;
      deletePaths.add(`${base}/users/${otherId}/friends/${uid}`);
      deletePaths.add(`${base}/users/${otherId}/blockedUsers/${uid}`);
    }
  }

  // المحادثات الثنائية وطلباتها ودعواته لا تبقى مرتبطة بحساب محذوف.
  //
  // **والصوت يُحذف من كائنه أيضاً.** حذف وثيقة الرسالة من Firestore يمسح
  // النصّ ويترك **المقطع الصوتي** في `VOICE_MESSAGES` سبعة أيام (مهلة
  // `TTL_MS`) — أي تسجيل صوتي لشخص حُذف حسابه يبقى قابلاً للسماع لمن حفظ
  // رابطه، لأن `GET /v1/voice-messages/:id` بلا مصادقة. وكان
  // `social_moderation.js` يحذفها عند حذف المحادثة، وهذا المسار لا.
  const voiceBlobIds = new Set();
  const conversations = await runQuery(
    projectId,
    accessToken,
    arrayContainsQuery('conversations', 'participants', uid),
  );
  for (const conversation of conversations) {
    for (const messageId of await conversationVoiceMessageIds(projectId, accessToken, conversation.name)) {
      voiceBlobIds.add(messageId);
    }
    await collectDocumentRecursively(projectId, accessToken, conversation.name, deletePaths);
  }
  await deleteVoiceBlobs(env, [...voiceBlobIds]);
  for (const fieldPath of ['senderId', 'recipientId']) {
    const invitations = await runQuery(
      projectId,
      accessToken,
      collectionQuery('invitations', fieldPath, uid),
    );
    for (const invitation of invitations) deletePaths.add(invitation.name);
  }

  // رسائل الغرف التي أرسلها المستخدم.
  const roomMessages = await runQuery(
    projectId,
    accessToken,
    collectionQuery('messages', 'senderId', uid, true),
  );
  for (const message of roomMessages) deletePaths.add(message.name);

  // **تذاكر الدعم وأدلتها.** التذكرة تخصّ صاحبها، والدليل مقطع في
  // `REPORT_EVIDENCE` **لا مهلة انتهاء له** — فبلا هذا السطر يبقى صوتاً
  // لشخص لم يبق له حساب، إلى الأبد.
  const tickets = await runQuery(
    projectId,
    accessToken,
    collectionQuery('supportTickets', 'ownerId', uid),
  );
  const evidenceIds = [];
  for (const ticket of tickets) {
    // v12 (قرار المالك): **البلاغ ضد مستخدم لا يُحذف مع حساب مُبلِّغه** — يبقى
    // مع دليله ٧ أيام من إرساله ثم تحذفه `report_retention.js`. (التذاكر
    // العادية تُحذف كما كانت.)
    if (ticket.fields?.reportedUserId?.stringValue?.trim()) continue;
    await collectDocumentRecursively(projectId, accessToken, ticket.name, deletePaths);
    const values = ticket.fields?.evidenceIds?.arrayValue?.values ?? [];
    for (const value of values) {
      const evidenceId = value.stringValue;
      if (typeof evidenceId === 'string' && evidenceId) evidenceIds.push(evidenceId);
    }
  }
  await deleteReportEvidence(env, uid, evidenceIds);

  // **حجز المعرّف (`handles/{handle}`) يُحذف مع الحساب (v9).**
  // كان المعرّف يبقى محجوزاً لحساب لم يبق له وجود: لا أحد يستطيع أخذ
  // `@handle` أبداً، وتبقى وثيقة صغيرة باسم صاحب الحساب المحذوف (معرّفه
  // العام + uid). والبحث **بحقل `uid`** لا باسم المعرّف المقروء من الملف:
  // يلتقط كل حجز يملكه الحساب (حتى لو تغيّر معرّفه وبقي حجز قديم)، ولا
  // يمسّ حجز غيره أبداً لأن الشرط `uid == حسابي`.
  const claimedHandles = await runQuery(projectId, accessToken, collectionQuery('handles', 'uid', uid));
  for (const claim of claimedHandles) deletePaths.add(claim.name);

  // **بصمة الجهاز قبل حذف الوثيقة** — بعدها لا مصدر لها. (v9: البصمة صارت
  // في `users/{uid}/private/profile`؛ والوثيقة القديمة تُقرأ احتياطاً لحساب
  // لم يُرحَّل بعد.)
  const fingerprint =
    (await readUserDeviceFingerprint(projectId, accessToken, `${base}/users/${uid}/private/profile`)) ||
    (await readUserDeviceFingerprint(projectId, accessToken, `${base}/users/${uid}`));
  if (fingerprint) deletePaths.add(`${base}/adminDevices/${fingerprint}`);

  // وثيقة المستخدم ومجموعاتها الفرعية في النهاية: هي الجذر الذي تُقرأ منه
  // البصمة أعلاه.
  await collectDocumentRecursively(projectId, accessToken, `${base}/users/${uid}`, deletePaths);

  await commitDeletes(projectId, accessToken, [...deletePaths]);
}

/// يُنقص `memberCount` لوثيقة غرفة غادرها المحذوف.
///
/// **ولا يُفشل الحذف عند تعذّره:** عدّاد ناقص عضوٌ عطلٌ في العرض، وفشل حذف
/// حساب عطلٌ لا رجعة فيه للمستخدم. فالتعذّر يُسجَّل ويُكمَل.
async function decrementRoomMemberCount(projectId, accessToken, room) {
  const current = Number(room.fields?.memberCount?.integerValue ?? 0) || 0;
  const next = Math.max(0, current - 1);
  try {
    await googleFetch(
      `https://firestore.googleapis.com/v1/${room.name}?updateMask.fieldPaths=memberCount`,
      accessToken,
      {
        method: 'PATCH',
        body: JSON.stringify({
          fields: { memberCount: { integerValue: String(next) } },
        }),
      },
    );
  } catch (error) {
    console.error('member_count_decrement_failed', room.name, error?.message ?? error);
  }
}

/// معرّف وثيقة من اسمها الكامل (`.../rooms/abc` ⇒ `abc`).
///
/// **والكائنات الدائمة تُنادى بمعرّف الغرفة لا بمسارها:** `ROOM_PRESENCE`
/// يخزّن حالة غرفة واحدة بمفتاح `roomId`، والمسار الكامل يجعل كل نداء يخصّ
/// غرفة جديدة لا وجود لها.
function documentIdOf(documentName) {
  const segments = String(documentName ?? '').split('/');
  return segments[segments.length - 1] || '';
}

/// يُبلّغ كائن حضور الغرفة بأن المستخدم غادرها.
///
/// **ولماذا صراحةً:** حذف وثيقة العضوية من Firestore لا يُشعر أحداً. الكائن
/// يحتفظ بقائمة الحاضرين في ذاكرته، فتبقى صورة المحذوف في «من في الغرفة»
/// عند الباقين، ويبقى عدّاده زائداً واحداً، إلى أن ينتهي عمر الجلسة.
///
/// **ولا يُفشل الحذف عند تعذّره:** الغرفة قد تكون فارغة والكائن غير منشور
/// في بيئة التطوير — وكلاهما لا يستحقّ إفشال مسار لا رجعة فيه.
async function notifyRoomPresenceLeave(env, roomId, uid) {
  if (!env.ROOM_PRESENCE || !roomId) return;
  try {
    const durableId = env.ROOM_PRESENCE.idFromName(roomId);
    await env.ROOM_PRESENCE.get(durableId).fetch(
      new Request('https://room-presence.internal/update', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ roomId, userId: uid, action: 'leave' }),
      }),
    );
  } catch (error) {
    console.error('room_presence_leave_failed', roomId, error?.message ?? error);
  }
}

/// يُبلّغ كائن حضور التطبيق بأن المستخدم انقطع، ويُفرغ غرفته النشطة.
///
/// **و`clearActiveRoom` مقصود:** بدونه يُحفظ `activeRoomId` الأخير في الكائن،
/// فيظهر المحذوف «في غرفة كذا» عند أصدقائه بعد أن لا وجود له.
async function notifyApplicationPresenceDisconnected(env, uid) {
  if (!env.APPLICATION_PRESENCE || !uid) return;
  try {
    const durableId = env.APPLICATION_PRESENCE.idFromName(uid);
    await env.APPLICATION_PRESENCE.get(durableId).fetch(
      new Request('https://application-presence.internal/update', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({
          userId: uid,
          action: 'disconnected',
          activeRoomId: '',
          clearActiveRoom: true,
        }),
      }),
    );
  } catch (error) {
    console.error('application_presence_disconnect_failed', uid, error?.message ?? error);
  }
}

/// يقرأ بصمة الجهاز من وثيقة المستخدم. غيابها أو تعذّر القراءة ⇒ نصّ فارغ.
async function readUserDeviceFingerprint(projectId, accessToken, documentName) {
  try {
    const response = await fetch(`https://firestore.googleapis.com/v1/${documentName}`, {
      headers: { Authorization: `Bearer ${accessToken}` },
    });
    if (!response.ok) return '';
    const data = await response.json();
    const value = data.fields?.deviceFingerprint?.stringValue;
    return typeof value === 'string' ? value.trim() : '';
  } catch (_) {
    return '';
  }
}

/// يحذف مقاطع أدلة البلاغ من `REPORT_EVIDENCE` بهوية صاحبها.
///
/// **والهوية تُمرَّر صراحةً:** الكائن يرفض الحذف إن لم يكن الطالب مشرفاً أو
/// صاحب الدليل نفسه. وحذف الحساب يجري بهوية صاحبه — فلا يُحذف دليل بلاغ
/// قدّمه غيره عن هذا الحساب (وهو دليل قضية لا ملك شخصي).
async function deleteReportEvidence(env, uid, evidenceIds) {
  if (!env.REPORT_EVIDENCE || evidenceIds.length === 0) return;
  const durableId = env.REPORT_EVIDENCE.idFromName('global_report_evidence');
  const stub = env.REPORT_EVIDENCE.get(durableId);
  await Promise.allSettled(
    evidenceIds.map((evidenceId) =>
      stub.fetch(
        new Request(
          `https://report-evidence.internal/v1/report-evidence/${evidenceId}`,
          {
            method: 'DELETE',
            headers: {
              'X-Requester-Id': uid,
              'X-Requester-Admin': 'false',
            },
          },
        ),
      ),
    ),
  );
}

/// الغرفة تُسلَّم لأقدم عضو بشري فيها — أو تُحذف إن لم يبقَ بشر.
///
/// **ولماذا «الأقدم»:** هو من بقي فيها أطول وقت، وأقرب من يعرف قواعدها
/// وأسماء الحاضرين. والبديل — اختيار عشوائي أو ترك الغرفة بلا مالك — إمّا
/// يظلم الحاضرين وإمّا يُنشئ غرفة لا يستطيع أحد إدارتها ولا حذفها.
///
/// **والبوتات لا تُورَّث:** ملكية غرفة لبوت تعني غرفة لا يستطيع أي إنسان
/// تعديلها، وهو نفس السبب الذي يمنع `transferOwnership` في العميل من نقلها
/// إلى بوت.
///
/// يعيد معرّف الخليفة، أو نصّاً فارغاً إن لم يوجد بشر آخر.
async function findRoomSuccessor(projectId, accessToken, roomName, uid) {
  const members = await listAllDocuments(
    projectId,
    accessToken,
    `${relativePathOf(projectId, roomName)}/members`,
  );
  const candidates = [];
  for (const member of members) {
    const memberId = member.name?.split('/').pop() || '';
    if (!memberId || memberId === uid) continue;
    if (member.fields?.isBot?.booleanValue === true) continue;
    candidates.push({
      id: memberId,
      joinedAt: member.fields?.joinedAt?.timestampValue || '',
    });
  }
  if (candidates.length === 0) return '';
  candidates.sort((first, second) => {
    if (first.joinedAt && second.joinedAt && first.joinedAt !== second.joinedAt) {
      return first.joinedAt < second.joinedAt ? -1 : 1;
    }
    // عضو بلا تاريخ انضمام يُعدّ أحدث من صاحبه: الأقدمية تُشترط لا تُفترض.
    if (first.joinedAt && !second.joinedAt) return -1;
    if (!first.joinedAt && second.joinedAt) return 1;
    return first.id < second.id ? -1 : first.id > second.id ? 1 : 0;
  });
  return candidates[0].id;
}

/// ينقل الغرفة إلى [successorId] ويحذف عضوية المحذوف منها.
///
/// **والاسم يُعاد اشتقاقه بنفس قاعدة العميل** (`transferOwnership` في
/// `firestore_rooms_repository`): الاسم المشتقّ من اسم المالك السابق
/// («غرفة فلان») يُحدَّث، والاسم الذي اختاره الناس بأنفسهم لا يُمسّ. ولو
/// خالفنا القاعدة هنا لصارت الغرفة تحمل اسم شخص لم يبق له حساب.
async function transferRoomOwnership(projectId, accessToken, room, successorId, removedOwnerId, deletePaths) {
  const relativeRoom = relativePathOf(projectId, room.name);
  const members = await listAllDocuments(projectId, accessToken, `${relativeRoom}/members`);
  const successor = members.find(
    (member) => (member.name?.split('/').pop() || '') === successorId,
  );
  const successorName = (successor?.fields?.displayName?.stringValue || '').trim() || 'مستخدم';
  const oldOwnerName = (room.fields?.ownerDisplayName?.stringValue || '').trim();
  const currentName = (room.fields?.name?.stringValue || '').trim();
  const derivedName =
    !currentName || currentName.startsWith('غرفة ') || currentName === oldOwnerName;
  const nextName = derivedName ? `غرفة ${successorName}` : currentName;

  const currentCount = Number(room.fields?.memberCount?.integerValue ?? 0) || 0;
  const ownerHadMembership = members.some(
    (member) => (member.name?.split('/').pop() || '') === removedOwnerId,
  );
  const currentSeq = Number(room.fields?.roomLogSeq?.integerValue ?? 0) || 0;
  const nextSeq = currentSeq + 1;
  const now = new Date().toISOString();

  // ── قيود المالك السابق تُرفع معه ─────────────────────────────────────
  //
  // **العطل الذي يُغلق:** كانت الملكية تنتقل وبقيت `muteAllMembers` و
  // `blockAllText` و`forcedSpectatorIds` كما هي. أي أن غرفة انتقلت إلى مالك
  // جديد تبقى **مكتومة ومغلقة الكتابة** لأن من فرض ذلك غادر التطبيق. ومن
  // دخلها بعد النقل يجدها معطّلة بلا سبب ظاهر ولا زرّ يرفع القيود (الزرّ
  // يظهر للمالك الجديد، لكنه لا يعرف أنها مفروضة أصلاً).
  //
  // ونفس القاعدة في العميل (`transferOwnership`): «مالك جديد يعني قرارات
  // إشراف جديدة».
  const fields = {
    ownerId: { stringValue: successorId },
    ownerDisplayName: { stringValue: successorName },
    muteAllMembers: { booleanValue: false },
    blockAllText: { booleanValue: false },
    roomLogSeq: { integerValue: String(nextSeq) },
    updatedAt: { timestampValue: now },
  };
  const fieldPaths = [
    'ownerId',
    'ownerDisplayName',
    'muteAllMembers',
    'blockAllText',
    'roomLogSeq',
    'updatedAt',
  ];
  // **إعلان النقل وقائمة المتفرجين على وثيقة حالة الإشراف في v7**
  // (`state/moderation`): يقرؤها الأعضاء فقط. **حدث إشراف يقرؤه كل عضو:**
  // بدونه يرى الحاضرون مالكاً تبدّل فجأة بلا تفسير. والنوع نفسه الذي يكتبه
  // العميل عند التسليم الطوعي.
  const stateFields = {
    forcedSpectatorIds: { arrayValue: { values: [] } },
    lastModerationEvent: {
      mapValue: {
        fields: {
          id: { stringValue: crypto.randomUUID() },
          type: { stringValue: 'ownershipTransferred' },
          memberId: { stringValue: successorId },
          memberDisplayName: { stringValue: successorName },
          details: { mapValue: { fields: {} } },
        },
      },
    },
    updatedAt: { timestampValue: now },
  };
  if (nextName && nextName !== currentName) {
    fields.name = { stringValue: nextName };
    fieldPaths.push('name');
  }
  // **العدّاد يُنقص فقط إن كان المحذوف معدوداً فعلاً** — نفس حارس
  // `decrementRoomMemberCount`: مالك بلا وثيقة عضوية ليس عضواً.
  if (ownerHadMembership) {
    fields.memberCount = { integerValue: String(Math.max(0, currentCount - 1)) };
    fieldPaths.push('memberCount');
    deletePaths.add(`${firestoreBase(projectId)}/${relativeRoom}/members/${removedOwnerId}`);
  }

  // **ووثائق الأعضاء تُحدَّث مع النقل، لا تُترك كما هي.**
  //
  // الخليفة كان يبقى `role: 'member'` — أي مالكاً في وثيقة الغرفة وعضواً
  // عادياً في قائمة الأعضاء. والواجهة تقرأ الدور من وثيقة العضو، فتظهر له
  // أدوات عضو وتغيب عنه أدوات مالك، وتُرفض أفعاله في القواعد. وكان يبقى
  // أيضاً مكتوماً أو محجوب الكتابة إن كان المالك السابق قد فعل ذلك به.
  const writes = [
    { update: { name: room.name, fields }, updateMask: { fieldPaths } },
    // وثيقة الحالة: `update` مع `updateMask` يُنشئها إن لم تكن (غرفة سبقت v7).
    {
      update: {
        name: `${firestoreBase(projectId)}/${relativeRoom}/state/moderation`,
        fields: stateFields,
      },
      updateMask: { fieldPaths: Object.keys(stateFields) },
    },
    {
      update: {
        name: `${firestoreBase(projectId)}/${relativeRoom}/roomLog/${crypto.randomUUID()}`,
        fields: {
          seq: { integerValue: String(nextSeq) },
          type: { stringValue: 'ownershipTransferred' },
          // الفاعل هو المالك السابق: الملكية انتقلت لأنه حُذف حسابه.
          actorId: { stringValue: removedOwnerId },
          actorName: { stringValue: oldOwnerName },
          targetId: { stringValue: successorId },
          targetName: { stringValue: successorName },
          occurredAt: { timestampValue: now },
          details: { mapValue: { fields: {} } },
        },
      },
      currentDocument: { exists: false },
    },
  ];
  for (const member of members) {
    const memberId = member.name?.split('/').pop() || '';
    if (!memberId || memberId === removedOwnerId) continue;
    const memberFields = {
      isVoiceMutedByOwner: { booleanValue: false },
      isTextBlocked: { booleanValue: false },
      isGameListener: { booleanValue: false },
      isGameListenerForcedByOwner: { booleanValue: false },
    };
    const memberPaths = [
      'isVoiceMutedByOwner',
      'isTextBlocked',
      'isGameListener',
      'isGameListenerForcedByOwner',
    ];
    if (memberId === successorId) {
      memberFields.role = { stringValue: 'owner' };
      memberPaths.push('role');
    }
    writes.push({
      update: { name: member.name, fields: memberFields },
      updateMask: { fieldPaths: memberPaths },
    });
  }

  try {
    await commitWrites(projectId, accessToken, writes);
  } catch (error) {
    // **الفشل يُسجَّل ويُكمل:** تعذّر النقل يعني بقاء الغرفة باسم حساب
    // محذوف — عطل في العرض، لا سبب لإفشال حذف الحساب كله.
    console.error('room_ownership_transfer_failed', room.name, error?.message ?? error);
  }

  // **حالات الإشراف تُحذف:** وثائق `moderationStates/{uid}` تُقيّد العضو
  // (كتم، حجب نص). ولو بقيت بعد رحيل من فرضها لبقيت سارية على الأعضاء
  // الجدد بالمعرّف نفسه — ولا واجهة تُلغيها لأن صاحبها لم يبق.
  const moderationStates = await listAllDocuments(
    projectId,
    accessToken,
    `${relativeRoom}/moderationStates`,
  );
  for (const state of moderationStates) {
    deletePaths.add(state.name);
  }
}

/// معرّفات المقاطع الصوتية داخل محادثة واحدة.
///
/// **الفحص بنفس شرط `social_moderation.js`** (`type === 'voice'` أو وجود
/// `audioUrl`) لأن الاعتماد على حقل واحد يترك مقاطع الرسائل القديمة — التي
/// كُتبت قبل إضافة `type` — بلا حذف.
async function conversationVoiceMessageIds(projectId, accessToken, conversationName) {
  const messages = await listAllDocuments(
    projectId,
    accessToken,
    `${relativePathOf(projectId, conversationName)}/messages`,
  );
  const ids = [];
  for (const message of messages) {
    const audioUrl = message.fields?.audioUrl?.stringValue;
    const isVoice =
      message.fields?.type?.stringValue === 'voice' ||
      (typeof audioUrl === 'string' && audioUrl.length > 0);
    if (!isVoice) continue;
    const messageId = message.name?.split('/').pop();
    if (messageId) ids.push(messageId);
  }
  return ids;
}

/// يحذف المقاطع من الكائن الدائم `VOICE_MESSAGES`.
///
/// **بلا هوية مُمرَّرة:** خلافاً لمخزن أدلة البلاغ (`REPORT_EVIDENCE`) لا
/// يفحص هذا الكائن صلاحية الطالب — المسار داخلي والمفتاح هو معرّف الرسالة.
async function deleteVoiceBlobs(env, messageIds) {
  if (!env.VOICE_MESSAGES || messageIds.length === 0) return;
  const durableId = env.VOICE_MESSAGES.idFromName('global_voice_storage');
  const stub = env.VOICE_MESSAGES.get(durableId);
  await Promise.allSettled(
    messageIds.map((messageId) =>
      stub.fetch(
        new Request(`https://voice-messages.internal/voice-messages/${messageId}`, {
          method: 'DELETE',
        }),
      ),
    ),
  );
}

/// ينفّذ عدة كتابات (تحديثات وإنشاءات) في نداء `:commit` واحد.
///
/// **والوحدة مقصودة:** نقل الملكية يكتب وثيقة الغرفة **و** وثيقة العضو
/// **و** سطر السجل. ولو كتب كل واحدة بنداء منفصل لأمكن أن تنجح الأولى وتفشل
/// الثانية، فتصير الغرفة لشخص لا يحمل دور مالك — وهو أسوأ من فشل كامل.
/// والـ`:commit` إما ينجح كله أو يفشل كله.
async function commitWrites(projectId, accessToken, writes) {
  for (let start = 0; start < writes.length; start += 400) {
    await googleFetch(
      `https://firestore.googleapis.com/v1/projects/${projectId}/databases/(default)/documents:commit`,
      accessToken,
      {
        method: 'POST',
        body: JSON.stringify({ writes: writes.slice(start, start + 400) }),
      },
    );
  }
}

/// كل وثائق مجموعة، عبر الصفحات.
///
/// **والصفحات ليست ترفاً:** واجهة Firestore تعيد ٣٠٠ وثيقة في الصفحة، ومحادثة
/// طويلة تتجاوزها. والاكتفاء بالصفحة الأولى يعني أن مقطعاً صوتياً في الرسالة
/// ٣٠١ يبقى على الخادم بعد «حذف الحساب».
async function listAllDocuments(projectId, accessToken, relativePath) {
  const documents = [];
  let pageToken = '';
  for (let page = 0; page < 20; page += 1) {
    const suffix = pageToken ? `?pageToken=${encodeURIComponent(pageToken)}` : '';
    let data;
    try {
      const response = await googleFetch(
        `https://firestore.googleapis.com/v1/${firestoreBase(projectId)}/${relativePath}${suffix}`,
        accessToken,
      );
      data = await response.json();
    } catch (_) {
      // مجموعة غير موجودة (404) أو صفحة تعذّرت — ما جُمع حتى الآن يكفي.
      break;
    }
    documents.push(...(data.documents ?? []));
    pageToken = data.nextPageToken || '';
    if (!pageToken) break;
  }
  return documents;
}

/// المسار النسبي لوثيقة، وهو ما تقبله واجهة REST بعد اسم المشروع.
function relativePathOf(projectId, documentName) {
  return documentName.replace(`${firestoreBase(projectId)}/`, '');
}

function firestoreBase(projectId) {
  return `projects/${projectId}/databases/(default)/documents`;
}

function collectionQuery(collectionId, fieldPath, value, allDescendants = false) {
  return {
    from: [{ collectionId, ...(allDescendants ? { allDescendants: true } : {}) }],
    where: {
      fieldFilter: {
        field: { fieldPath },
        op: 'EQUAL',
        value: { stringValue: value },
      },
    },
  };
}

function arrayContainsQuery(collectionId, fieldPath, value) {
  return {
    from: [{ collectionId }],
    where: {
      fieldFilter: {
        field: { fieldPath },
        op: 'ARRAY_CONTAINS',
        value: { stringValue: value },
      },
    },
  };
}

function allDocumentsQuery(collectionId) {
  return { from: [{ collectionId }] };
}

async function runQuery(projectId, accessToken, structuredQuery) {
  const response = await googleFetch(
    `https://firestore.googleapis.com/v1/projects/${projectId}/databases/(default)/documents:runQuery`,
    accessToken,
    { method: 'POST', body: JSON.stringify({ structuredQuery }) },
  );
  const rows = await response.json();
  return rows.map((row) => row.document).filter(Boolean);
}

async function listDocuments(projectId, accessToken, relativePath) {
  const response = await googleFetch(
    `https://firestore.googleapis.com/v1/projects/${projectId}/databases/(default)/documents/${relativePath}`,
    accessToken,
  );
  const data = await response.json();
  return data.documents ?? [];
}

async function documentExists(projectId, accessToken, documentName) {
  const response = await fetch(
    `https://firestore.googleapis.com/v1/${documentName}`,
    { headers: { Authorization: `Bearer ${accessToken}` } },
  );
  return response.ok;
}

async function collectDocumentRecursively(projectId, accessToken, documentName, paths) {
  const base = firestoreBase(projectId);
  const relativePath = documentName.replace(`${base}/`, '');
  const collectionsResponse = await googleFetch(
    `https://firestore.googleapis.com/v1/${documentName}:listCollectionIds`,
    accessToken,
    { method: 'POST', body: '{}' },
  );
  const collections = await collectionsResponse.json();
  for (const collectionId of collections.collectionIds ?? []) {
    const children = await listDocuments(
      projectId,
      accessToken,
      `${relativePath}/${collectionId}`,
    );
    for (const child of children) {
      await collectDocumentRecursively(projectId, accessToken, child.name, paths);
    }
  }
  paths.add(documentName);
}

async function commitDeletes(projectId, accessToken, paths) {
  for (let start = 0; start < paths.length; start += 400) {
    const writes = paths.slice(start, start + 400).map((name) => ({ delete: name }));
    await googleFetch(
      `https://firestore.googleapis.com/v1/projects/${projectId}/databases/(default)/documents:commit`,
      accessToken,
      { method: 'POST', body: JSON.stringify({ writes }) },
    );
  }
}

async function deleteAuthenticationUser(projectId, uid, accessToken) {
  await googleFetch(
    'https://identitytoolkit.googleapis.com/v1/accounts:delete',
    accessToken,
    {
      method: 'POST',
      body: JSON.stringify({ localId: uid, targetProjectId: projectId }),
    },
  );
}

async function getAdminAccessToken(serviceAccount) {
  if (!serviceAccount.client_email || !serviceAccount.private_key) {
    throw new Error('invalid_service_account');
  }
  const now = Math.floor(Date.now() / 1000);
  const assertion = await signJwt(
    {
      iss: serviceAccount.client_email,
      scope: `${firestoreScope} ${identityScope}`,
      aud: googleTokenUrl,
      iat: now,
      exp: now + 3600,
    },
    serviceAccount.private_key,
  );
  const response = await fetch(googleTokenUrl, {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams({
      grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
      assertion,
    }),
  });
  if (!response.ok) throw new Error('admin_token_failed');
  const data = await response.json();
  if (!data.access_token) throw new Error('admin_token_missing');
  return data.access_token;
}

async function signJwt(payload, privateKeyPem) {
  const encode = (value) =>
    btoa(unescape(encodeURIComponent(JSON.stringify(value))))
      .replace(/=/g, '')
      .replace(/\+/g, '-')
      .replace(/\//g, '_');
  const unsigned = `${encode({ alg: 'RS256', typ: 'JWT' })}.${encode(payload)}`;
  const pemBody = privateKeyPem
    .replace(/-----BEGIN PRIVATE KEY-----/g, '')
    .replace(/-----END PRIVATE KEY-----/g, '')
    .replace(/\s/g, '');
  const binary = atob(pemBody);
  const bytes = Uint8Array.from(binary, (char) => char.charCodeAt(0));
  const key = await crypto.subtle.importKey(
    'pkcs8',
    bytes.buffer,
    { name: 'RSASSA-PKCS1-v1_5', hash: 'SHA-256' },
    false,
    ['sign'],
  );
  const signature = await crypto.subtle.sign(
    'RSASSA-PKCS1-v1_5',
    key,
    new TextEncoder().encode(unsigned),
  );
  const encodedSignature = btoa(
    String.fromCharCode(...new Uint8Array(signature)),
  )
    .replace(/=/g, '')
    .replace(/\+/g, '-')
    .replace(/\//g, '_');
  return `${unsigned}.${encodedSignature}`;
}

async function googleFetch(url, accessToken, init = {}) {
  const response = await fetch(url, {
    ...init,
    headers: {
      Authorization: `Bearer ${accessToken}`,
      'Content-Type': 'application/json',
      ...(init.headers ?? {}),
    },
  });
  if (!response.ok) {
    throw new Error(`google_api_${response.status}`);
  }
  return response;
}

function corsHeaders() {
  return {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Headers': 'Authorization, Content-Type',
    'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
  };
}

function jsonResponse(body, status) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json; charset=utf-8', ...corsHeaders() },
  });
}
