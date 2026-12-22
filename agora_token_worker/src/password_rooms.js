import {
  commitFirestoreWrites,
  withRoomTransaction,
  firestoreDocumentName,
  listFirestoreDocuments,
  queryFirestoreDocuments,
  readFirestoreDocument,
} from './firestore_admin.js';

// ثلاث محاولات لكل ثماني دقائق. النافذة تبدأ من أول محاولة فاشلة داخل
// المدى (المصفوفة تُنقّى من الأقدم)، ثم تُصفَّر عند أول دخول ناجح.
// مُصدَّرة لتُختبَر بالأرقام: تغييرها دون قصد يكسر وعد المنتج للاعب.
export const ATTEMPT_WINDOW_MS = 8 * 60 * 1000;
export const MAX_FAILED_ATTEMPTS = 3;

// v12 (قرار المالك): الحد الأقصى لأعضاء الغرفة 10 بمن فيهم المالك. يُطبَّق في
// قواعد Firestore (الانضمام المباشر) وفي مسارات الـ Worker الثلاثة
// (كلمة المرور، فتح الباب، قبول الدعوة).
export const MAX_ROOM_MEMBERS = 10;

// سقف الغرفة كاملة: صمّام أمان لا حدّ استعمال.
//
// لماذا نحتاجه أصلاً؟ لأن حدّ المستخدم وحده يترك كلفة الغرفة بلا سقف: صاحب
// مئة حساب يحصل على ٣٠٠ محاولة سليمة على غرفة واحدة، وكل حساب جديد يبدأ بثلاث
// محاولات مجانية تكلّف قراءات Firestore. ولماذا ليس وحده؟ لأن سقفاً على الغرفة
// وحدها يُلغي حدّ المستخدم عملياً: يكفي حساب خبيث يستنزفه فيُقفل الغرفة على
// الجميع (تعطيل سهل). لذلك النظام: حدّ لكل مستخدم **و**سقف للغرفة.
//
// ثلاثون = عشرة أضعاف حدّ المستخدم (٣)، فلا يُفعَّل إلا عند حشو متعمّد لا عند
// عشرة أشخاص يخطئون مرة واحدة (١٠) ولا عند حشو جزئي.
export const MAX_ROOM_FAILED_ATTEMPTS = 30;

/// أنواع الحارس: لكل مستخدم حارس خاص، وللغرفة حارس واحد للسقف.
///
/// **لماذا حارسان لا واحد؟** ليكون الفصل الزمني حقيقياً. لو حُفظت مفاتيح
/// المستخدم في حارس الغرفة لَتراكمت آلاف المفاتيح في كائن واحد يخدم كل من يطرق
/// الباب؛ ولو حُفظ سقف الغرفة في حارس المستخدم لكان **لكل مستخدم سقفه الخاص**
/// وهو ليس سقفاً للغرفة إطلاقاً. الفصل النوعي يعطي كل جمعية نطاقها الصحيح.
export const GUARD_KIND_USER = 'user';
export const GUARD_KIND_ROOM = 'room';

/// ما يطلبه الموجّه من الحارس في هذه النداء:
///   `probe`     → «هل يُسمح بمحاولة؟» بلا تحقق ولا استهلاك.
///   `verify`    → التحقق الكامل (في حارس الغرفة) واستهلاك الحدّ عند الفشل.
///   `succeeded` → أبلغ حارس المستخدم أن المحاولة نجحت ليصفّر عدّاده.
export const GUARD_OUTCOME_PROBE = 'probe';
export const GUARD_OUTCOME_VERIFY = 'verify';
export const GUARD_OUTCOME_SUCCEEDED = 'succeeded';

/// قرار الموجّه من نتيجة **نداء التحقق** في حارس الغرفة.
///
/// دالة حرّة خالصة لتُختبَر بلا Cloudflare ولا Firestore ولا Durable Objects:
/// الخلط بين «رمز خارج المدى» و«عطل داخلي» عطل **رسالة** لا عطل حماية — يُخبَر
/// اللاعب بمشكلة شبكة لا وجود لها، ويُترك عدّاده بلا استهلاك فيُهدر عليه حدّه
/// أو يُمنح محاولات إضافية. كل نتيجة لها قرارها، ولا `default` واحد يبتلعها.
///
/// **`invalid_password_room` من نداء التحقق تعني شيئاً واحداً:** الرمز خرج عن
/// المدى [١, ١٦]، لأن `asTrimmedString` **ترفض ولا تقتطع** فتُرجع `null` فيسقط
/// عند `!password`. وكلمة مرور الغرفة مضمونة داخل المدى — كل مسارات التهيئة
/// (`create`/`configure`) تمرّ بالتحقق نفسه، فلا يمكن أن تُخزَّن كلمة أطول.
/// ⇒ الرمز الأطول **لا يمكن** أن يكون صحيحاً، فالصواب «كلمة مرور خاطئة» (٤٠٣)
/// واستهلاك محاولة كأي رمز خاطئ آخر، لا ٤٢٩ برسالة شبكة.
///
/// معرّف الغرفة لم يعد يصل إلى هنا غير صالح: الموجّه يتحقق منه بنفس حدّ
/// `isRoomId` قبل أي نداء، فلا يبقى سبب آخر لهذا الرمز.
export function passwordJoinDecision(guardResult) {
  if (guardResult?.status === 'joined') {
    return { outcome: 'joined' };
  }
  if (guardResult?.status === 'failed') {
    return { outcome: 'incorrectPassword' };
  }
  if (guardResult?.error === 'invalid_password_room') {
    return { outcome: 'incorrectPassword' };
  }
  // أخطاء الحارس الباقية: سقف الغرفة (`room_attempt_limit`) وحدّ المستخدم
  // (`password_attempt_limit`) — كلاهما ٤٢٩، ورمزاهما يفرّقان بين «الغرفة
  // مزدحمة» و«تجاوزتَ حدّك» في الواجهة.
  if (guardResult?.error) {
    return { outcome: 'guardError', error: guardResult.error, httpStatus: 429 };
  }
  return {
    outcome: 'guardError',
    error: guardResult?.reason || 'joinFailed',
    httpStatus: 403,
  };
}

// مفاتيح التخزين داخل الحارس.
// مفتاح المستخدم يحمل معرّف الغرفة **داخله** كي لا تستهلك الغرفة (أ) محاولات
// الغرفة (ب): العقاب يخصّ الغرفة التي أُخطئ في كلمة مرورها.
const userAttemptKey = (roomId, userId) => `failed:${roomId}:user:${userId}`;
// مفتاح الشبكة يبقى في حارس الغرفة لأنه يخصّ العنوان لا الشخص. لا يحمل معرّف
// الغرفة لأن الكائن نفسه لغرفة واحدة (`room:{roomId}`) — تكراره إسراف.
const ipAttemptKey = (ip) => `failed:${ip}`;
// سقف الغرفة كاملة.
const ROOM_TOTAL_KEY = 'roomAttempts';

const ROOM_CREATE_WINDOW_MS = 60 * 60 * 1000;
const ROOM_CREATE_MAX = 5;

export async function createPasswordRoom(request, env, firebaseUser) {
  // حد إنشاء الغرف: 5 غرف لكل مستخدم كل ساعة
  try {
    const quotaCheck = await queryFirestoreDocuments(env, {
      from: [{ collectionId: 'rooms' }],
      where: { fieldFilter: { field: { fieldPath: 'ownerId' }, op: 'EQUAL', value: { stringValue: firebaseUser.uid } } },
      orderBy: [{ field: { fieldPath: 'createdAt' }, direction: 'DESCENDING' }],
      limit: 10,
    });
    if (quotaCheck.configured && quotaCheck.ok) {
      const now = Date.now();
      const recent = quotaCheck.documents.filter((doc) => {
        const ts = doc.fields?.createdAt?.timestampValue;
        return typeof ts === 'string' && Date.parse(ts) > now - ROOM_CREATE_WINDOW_MS;
      });
      if (recent.length >= ROOM_CREATE_MAX) {
        return { status: 429, body: { error: 'room_create_quota_exceeded' } };
      }
    }
  } catch (_) {}
  let payload;
  try {
    payload = await request.json();
  } catch (_) {
    return { status: 400, body: { error: 'invalid_request' } };
  }
  const name = asTrimmedString(payload.name, 1, 20);
  const topic = asTrimmedString(payload.topic, 1, 30);
  const password = asTrimmedString(payload.password, 1, 16);
  const type = typeof payload.type === 'string' && /^[a-zA-Z0-9_-]{2,40}$/.test(payload.type)
    ? payload.type
    : '';
  if (!name || !topic || !password || !type) {
    return { status: 400, body: { error: 'invalid_password_room' } };
  }
  const profile = await readFirestoreDocument(env, `users/${firebaseUser.uid}`);
  if (!profile.configured) {
    return { status: 503, body: { error: 'firestore_admin_not_configured' } };
  }
  if (!profile.ok) return { status: 403, body: { error: 'profile_required' } };
  const displayName = profile.data.fields?.displayName?.stringValue;
  const handle = profile.data.fields?.handle?.stringValue ?? '';
  if (typeof displayName !== 'string' || displayName.length === 0) {
    return { status: 403, body: { error: 'profile_required' } };
  }
  const roomId = crypto.randomUUID();
  const passwordVersion = crypto.randomUUID();
  const guardConfigured = await configurePasswordGuard(env, roomId, password, passwordVersion);
  if (!guardConfigured) {
    return { status: 503, body: { error: 'password_room_unavailable' } };
  }
  const now = new Date().toISOString();
  const roomPath = `rooms/${roomId}`;
  const memberPath = `${roomPath}/members/${firebaseUser.uid}`;
  const commit = await commitFirestoreWrites(env, [
    createWrite(env, roomPath, {
      name: stringValue(name),
      type: stringValue(type),
      ownerId: stringValue(firebaseUser.uid),
      ownerDisplayName: stringValue(displayName),
      topic: stringValue(topic),
      privacy: stringValue('private'),
      requiresKnock: booleanValue(false),
      accessMode: stringValue('password'),
      passwordVersion: stringValue(passwordVersion),
      memberCount: integerValue(1),
      muteAllMembers: booleanValue(false),
      blockAllText: booleanValue(false),
      createdAt: timestampValue(now),
      updatedAt: timestampValue(now),
    }),
    createWrite(env, memberPath, memberFields({
      userId: firebaseUser.uid,
      displayName,
      handle,
      role: 'owner',
      now,
    })),
  ]);
  if (!commit.configured) {
    return { status: 503, body: { error: 'firestore_admin_not_configured' } };
  }
  if (!commit.ok) return { status: 502, body: { error: 'password_room_create_failed' } };
  return {
    status: 201,
    body: {
      room: {
        id: roomId,
        name,
        ownerId: firebaseUser.uid,
        ownerDisplayName: displayName,
        topic,
        type,
        privacy: 'private',
        requiresKnock: false,
        accessMode: 'password',
        memberCount: 1,
        muteAllMembers: false,
        blockAllText: false,
        createdAt: now,
      },
    },
  };
}

/// إلغاء حماية كلمة المرور: يعيد الغرفة عامة.
/// لا يمكن للمالك فعل ذلك من العميل مباشرة لأن قواعد Firestore تشترط
/// بقاء accessMode دون تغيير في تحديث المالك العادي؛ لذلك يمرّ عبر الـ
/// Admin SDK الذي يتجاوز القواعد، مع التحقق من الملكية أولاً.
export async function unlockPasswordRoom(request, env, firebaseUser) {
  const payload = await request.json().catch(() => null);
  if (!payload) return { status: 400, body: { error: 'invalid_request' } };
  return withRoomTransaction(env, scoped => unlockPasswordRoomTransaction({ json: async () => payload }, scoped, firebaseUser));
}

async function unlockPasswordRoomTransaction(request, env, firebaseUser) {
  let payload;
  try {
    payload = await request.json();
  } catch (_) {
    return { status: 400, body: { error: 'invalid_request' } };
  }
  const roomId = typeof payload.roomId === 'string' ? payload.roomId.trim() : '';
  if (!isRoomId(roomId)) {
    return { status: 400, body: { error: 'invalid_password_room' } };
  }
  const room = await readFirestoreDocument(env, `rooms/${roomId}`);
  if (!room.configured) {
    return { status: 503, body: { error: 'firestore_admin_not_configured' } };
  }
  if (!room.ok) return { status: 404, body: { error: 'notFound' } };
  if (room.data.fields?.ownerId?.stringValue !== firebaseUser.uid) {
    return { status: 403, body: { error: 'owner_required' } };
  }
  // Historical verifier versions cannot authorize a public room. Do not reset
  // a shared guard before this transaction commits or race a new configuration.
  const now = new Date().toISOString();
  const roomLogSeq = readIntegerField(room, 'roomLogSeq');
  const commit = await commitFirestoreWrites(env, [
    updateMaskedWrite(env, `rooms/${roomId}`, {
      privacy: stringValue('public'),
      requiresKnock: booleanValue(false),
      accessMode: stringValue('knock'),
      roomLogSeq: integerValue(roomLogSeq + 1),
      updatedAt: timestampValue(now),
    }),
    // الطرف الآخر للعطل نفسه: رفع كلمة المرور يُعيد الغرفة عامة، فليسمع
    // الحاضرون «أصبحت الغرفة عامة» كما يسمعونها حين يفتحها المالك من
    // الإعدادات. بلا الحدث يُغلق الباب ويُفتح بصمت.
    // **وفي v7 يُكتب على وثيقة حالة الإشراف** (`state/moderation`) التي
    // يقرؤها الأعضاء فقط — لا على وثيقة الغرفة المكشوفة لكل مستخدم.
    updateMaskedWrite(env, `rooms/${roomId}/state/moderation`, {
      lastModerationEvent: moderationEventValue('privacyMadePublic'),
      updatedAt: timestampValue(now),
    }),
    // ونظيره في السجل — كما في مسار التهيئة، وإلا سُجّل الإغلاق بالرمز ولم
    // يُسجَّل فتحه، فيقرأ المرء نصف القصة.
    roomLogEventWrite(env, roomId, {
      seq: roomLogSeq + 1,
      type: 'privacyMadePublic',
      actorId: firebaseUser.uid,
    }),
  ]);
  if (!commit.configured) {
    return { status: 503, body: { error: 'firestore_admin_not_configured' } };
  }
  if (!commit.ok) {
    return { status: 502, body: { error: 'password_room_unlock_failed' } };
  }
  return { status: 200, body: { status: 'unlocked', roomId } };
}

export async function configurePasswordRoom(request, env, firebaseUser) {
  const payload = await request.json().catch(() => null);
  if (!payload) return { status: 400, body: { error: 'invalid_request' } };
  return withRoomTransaction(env, scoped => configurePasswordRoomTransaction({ json: async () => payload }, scoped, firebaseUser));
}

async function configurePasswordRoomTransaction(request, env, firebaseUser) {
  let payload;
  try {
    payload = await request.json();
  } catch (_) {
    return { status: 400, body: { error: 'invalid_request' } };
  }
  const roomId = typeof payload.roomId === 'string' ? payload.roomId : '';
  const password = asTrimmedString(payload.password, 1, 16);
  if (!isRoomId(roomId) || !password) {
    return { status: 400, body: { error: 'invalid_password_room' } };
  }
  const room = await readFirestoreDocument(env, `rooms/${roomId}`);
  if (!room.configured) {
    return { status: 503, body: { error: 'firestore_admin_not_configured' } };
  }
  if (!room.ok) return { status: 404, body: { error: 'notFound' } };
  if (room.data.fields?.ownerId?.stringValue !== firebaseUser.uid) {
    return { status: 403, body: { error: 'owner_required' } };
  }
  const passwordVersion = crypto.randomUUID();
  const guardConfigured = await configurePasswordGuard(env, roomId, password, passwordVersion);
  if (!guardConfigured) {
    return { status: 503, body: { error: 'password_room_unavailable' } };
  }
  // نظّف طلبات الدق المعلّقة: الغرفة لم تعد غرفة استئذان، ولو بقيت الطلبات
  // لاستطاع المالك "فتح الباب" لطالب لم يعد مسموحاً له بالدخول بدون الرمز.
  // Old requests are rejected by access mode and age; no unversioned deletes
  // here, which could erase a fresh request in a concurrent owner operation.
  const now = new Date().toISOString();
  // الرقم التسلسلي من وثيقة الغرفة — والقراءة هنا **قبل** الدفعة لأن الدفعة
  // لا تقرأ. والتزاحم محسوم بأن Admin SDK وحده يكتب هذا المسار (مسارات كلمة
  // المرور كلها هنا)، فلا كاتب ينافس.
  const roomLogSeq = readIntegerField(room, 'roomLogSeq');
  const commit = await commitFirestoreWrites(env, [
    updateMaskedWrite(env, `rooms/${roomId}`, {
      privacy: stringValue('private'),
      requiresKnock: booleanValue(false),
      accessMode: stringValue('password'),
      passwordVersion: stringValue(passwordVersion),
      roomLogSeq: integerValue(roomLogSeq + 1),
      updatedAt: timestampValue(now),
    }),
    // **يُعلَن لكل من في الغرفة بلغته.** كان هذا المسار يغيّر الخصوصية بلا
    // حدث، فلا يسمع الحاضرون صوتاً ولا إعلاناً بأن الباب أُغلق برمز — بينما
    // مسار «خاصة بالاستئذان» و«عامة» في العميل يكتب الحدث فيُسمع. فيكتشف
    // الأعضاء التغيير لاحقاً فقط حين يحاول صديقهم الانضمام.
    // **وفي v7 يُكتب على وثيقة حالة الإشراف** (`state/moderation`) التي
    // يقرؤها الأعضاء فقط — لا على وثيقة الغرفة المكشوفة لكل مستخدم.
    updateMaskedWrite(env, `rooms/${roomId}/state/moderation`, {
      lastModerationEvent: moderationEventValue('privacyMadePassword'),
      updatedAt: timestampValue(now),
    }),
    // **ونظيره في السجل** — بلا هذا السطر يُعلَن التغيير ولا يُسجَّل، فتبويبة
    // «الخصوصية» في السجل لا تعرف أن غرفة صارت محمية بكلمة مرور قطّ.
    roomLogEventWrite(env, roomId, {
      seq: roomLogSeq + 1,
      type: 'privacyMadePassword',
      actorId: firebaseUser.uid,
    }),
  ]);
  if (!commit.configured) {
    return { status: 503, body: { error: 'firestore_admin_not_configured' } };
  }
  if (!commit.ok) {
    return { status: 502, body: { error: 'password_room_configure_failed' } };
  }
  return { status: 200, body: { status: 'configured' } };
}

/// قبول الدعوة يمنح العضوية مباشرة. هذا المسار مخصص للدعوات فقط؛ لا يغير
/// سلوك الانضمام العادي الذي يظل خاضعًا لكلمة المرور أو دق الباب.
///
/// **والمسار كله في معاملة غرفة واحدة** (`withRoomTransaction`): كان رقم
/// تسلسل السجل يُقرأ ثم تُرتَّب الدفعة، فيتطابق رقما حدثين عند قبول دعوتين
/// متزامنتين. داخل المعاملة يُعاد التنفيذ عند التعارض فيحصل كل قبول على
/// رقمه.
export async function acceptRoomInvitation(request, env, firebaseUser) {
  const payload = await request.json().catch(() => null);
  if (!payload) return { status: 400, body: { error: 'invalid_request' } };
  return withRoomTransaction(env, scoped => acceptRoomInvitationTransaction({ json: async () => payload }, scoped, firebaseUser));
}

async function acceptRoomInvitationTransaction(request, env, firebaseUser) {
  let payload;
  try {
    payload = await request.json();
  } catch (_) {
    return { status: 400, body: { error: 'invalid_request' } };
  }
  const invitationId = typeof payload.invitationId === 'string'
    ? payload.invitationId.trim()
    : '';
  if (!/^[A-Za-z0-9_-]{1,128}$/.test(invitationId)) {
    return { status: 400, body: { error: 'invalid_invitation' } };
  }

  const invitation = await readFirestoreDocument(env, `invitations/${invitationId}`);
  if (!invitation.configured) {
    return { status: 503, body: { error: 'firestore_admin_not_configured' } };
  }
  if (!invitation.ok) return { status: 404, body: { error: 'invitation_expired' } };
  const invitationFields = invitation.data.fields ?? {};
  const recipientId = invitationFields.recipientId?.stringValue;
  const roomId = invitationFields.roomId?.stringValue;
  const status = invitationFields.status?.stringValue;
  const expiresAt = invitationFields.expiresAt?.timestampValue;
  if (recipientId !== firebaseUser.uid || status !== 'pending' ||
      typeof roomId !== 'string' || !isRoomId(roomId) ||
      typeof expiresAt !== 'string' || Date.parse(expiresAt) <= Date.now()) {
    return { status: 409, body: { error: 'invitation_expired' } };
  }

  const room = await readFirestoreDocument(env, `rooms/${roomId}`);
  if (!room.configured) {
    return { status: 503, body: { error: 'firestore_admin_not_configured' } };
  }
  if (!room.ok) return { status: 404, body: { error: 'notFound' } };
  const roomFields = room.data.fields ?? {};
  const ownerId = roomFields.ownerId?.stringValue;
  if (typeof ownerId !== 'string' || !isDocumentId(ownerId)) {
    return { status: 404, body: { error: 'notFound' } };
  }
  // **الدعوة امتياز المالك وحده — هنا كما في القواعد.** كانت القواعد تسمح
  // لأي عضو بإنشاء دعوة، وهذا المسار يقبلها بلا سؤال عن مرسلها: فيتسلل
  // أصدقاء العضو إلى غرفة استئذان أو غرفة رمز ملتفّين على الباب. والشرط على
  // **المالك الحالي**: دعوة من مالك سابق نُقلت منه الملكية لا يقبلها بابٌ
  // لا يملكه.
  const senderId = invitationFields.senderId?.stringValue;
  if (senderId !== ownerId) {
    return { status: 403, body: { error: 'invitation_not_from_owner' } };
  }
  // **والحظر يُقرأ في الاتجاهين، وبلحظته لا بوجوده.**
  // كان يُقرأ `users/{ownerId}/blockedUsers/{uid}` وحده — أي «هل حجبه المالك؟»
  // — دون السؤال العكسي: «هل حجب هو المالك؟». والقواعد في `firestore.rules`
  // تسأل الاثنين (`isBlockedByRoomOwner`)، فكان في المنظومة بابان بقاعدتين
  // مختلفتين: من حجب المالك يُمنع من الدخول بالواجهة، ويدخل بالدعوة.
  // **و`blocked.ok` كان يعني «الوثيقة موجودة» لا «الحظر ساري»**، فيبقى
  // المنتهي حظرُه ممنوعاً حتى تمرّ المكنسة.
  const [member, banned, blocked, reverseBlocked, moderationState, profile, moderationDoc] = await Promise.all([
    readFirestoreDocument(env, `rooms/${roomId}/members/${firebaseUser.uid}`),
    readFirestoreDocument(env, `rooms/${roomId}/bannedMembers/${firebaseUser.uid}`),
    readFirestoreDocument(env, `users/${ownerId}/blockedUsers/${firebaseUser.uid}`),
    readFirestoreDocument(env, `users/${firebaseUser.uid}/blockedUsers/${ownerId}`),
    readFirestoreDocument(env, `rooms/${roomId}/moderationStates/${firebaseUser.uid}`),
    readFirestoreDocument(env, `users/${firebaseUser.uid}`),
    readFirestoreDocument(env, `rooms/${roomId}/state/moderation`),
  ]);
  if ([member, banned, blocked, reverseBlocked, moderationState, profile, moderationDoc]
    .some((item) => !item.configured)) {
    return { status: 503, body: { error: 'firestore_admin_not_configured' } };
  }
  if (banned.ok) return { status: 403, body: { error: 'banned' } };
  if (isActiveBlockDocument(blocked) || isActiveBlockDocument(reverseBlocked)) {
    return { status: 403, body: { error: 'blockedByOwner' } };
  }
  if (!profile.ok) return { status: 403, body: { error: 'profile_required' } };
  const displayName = profile.data.fields?.displayName?.stringValue;
  const handle = profile.data.fields?.handle?.stringValue ?? '';
  if (typeof displayName !== 'string' || displayName.length === 0) {
    return { status: 403, body: { error: 'profile_required' } };
  }
  const now = new Date().toISOString();
  const moderationFlags = memberModerationFlags(
    roomFields,
    moderationState.data?.fields,
    ownerId,
  );
  if (member.ok) {
    const invitationUpdate = await commitFirestoreWrites(env, [
      updateMaskedWrite(env, `invitations/${invitationId}`, {
        status: stringValue('accepted'),
        updatedAt: timestampValue(now),
      }),
    ]);
    if (!invitationUpdate.configured) {
      return { status: 503, body: { error: 'firestore_admin_not_configured' } };
    }
    if (!invitationUpdate.ok) {
      return { status: 502, body: { error: 'invitation_accept_failed' } };
    }
    return { status: 200, body: { status: 'alreadyMember', roomId } };
  }

  if (readIntegerField(room, 'memberCount') >= MAX_ROOM_MEMBERS) {
    return { status: 409, body: { error: 'room_full' } };
  }

  // **وحدث الانضمام في السجل** — الدعوة طريق ثالث للدخول كان بلا سجل،
  // فالمدعوّ يدخل ولا يظهر دخوله في تبويبة «الانضمام والمغادرة».
  const roomLogSeq = readIntegerField(room, 'roomLogSeq');
  // **وقرار المتفرج المفروض يسري هنا أيضاً.** كان يُطبَّق في فتح الباب وحده،
  // فالعضو الذي فرض عليه المالك المتفرج يخرج ويعود بدعوة فيصير لاعباً نشطاً —
  // أي أن قرار المالك يسقط بمجرّد تغيير طريق الدخول. والمنع في مسار واحد
  // والسماح في مسارين ليس حماية بل ثقبٌ في الشكل.
  // **والقائمة تُقرأ من وثيقة حالة الإشراف** (`state/moderation`) في v7،
  // مع سقوط على حقل الغرفة القديم للغرف التي سبقت الترحيل.
  const forcedSpectator = forcedSpectatorIds(moderationDoc, room)
    .includes(firebaseUser.uid);
  const commit = await commitFirestoreWrites(env, [
    createWrite(env, `rooms/${roomId}/members/${firebaseUser.uid}`, memberFields({
      userId: firebaseUser.uid,
      displayName,
      handle,
      role: 'member',
      now,
      ...moderationFlags,
      isGameListener: forcedSpectator,
      isGameListenerForcedByOwner: forcedSpectator,
    })),
    updateMaskedWrite(env, `invitations/${invitationId}`, {
      status: stringValue('accepted'),
      updatedAt: timestampValue(now),
    }),
    {
      transform: {
        document: firestoreDocumentName(env, `rooms/${roomId}`),
        fieldTransforms: [
          { fieldPath: 'memberCount', increment: integerValue(1) },
          { fieldPath: 'roomLogSeq', increment: integerValue(1) },
          { fieldPath: 'updatedAt', setToServerValue: 'REQUEST_TIME' },
        ],
      },
    },
    // **والفاعل هو المدعوّ نفسه** — خلافاً لفتح الباب: هنا الدعوة هي الإذن
    // السابق، فدخوله فعلُه لا فعل أحد غيره. وحتى المالك في سجل «من دخل ومن
    // خرج» يجب أن يقرأ من دخل فعلاً.
    roomLogEventWrite(env, roomId, {
      seq: roomLogSeq + 1,
      type: 'memberJoined',
      actorId: firebaseUser.uid,
      targetId: firebaseUser.uid,
      targetName: displayName,
    }),
  ]);
  if (!commit.configured) {
    return { status: 503, body: { error: 'firestore_admin_not_configured' } };
  }
  if (!commit.ok) return { status: 502, body: { error: 'invitation_accept_failed' } };
  return {
    status: 200,
    body: {
      status: 'joined',
      roomId,
      roomType: roomFields.type?.stringValue ?? '',
    },
  };
}

export async function openDoorForKnock(request, env, firebaseUser) {
  const payload = await request.json().catch(() => null);
  if (!payload) return { status: 400, body: { error: 'invalid_request' } };
  return withRoomTransaction(env, scoped => openDoorForKnockTransaction({ json: async () => payload }, scoped, firebaseUser));
}

async function openDoorForKnockTransaction(request, env, firebaseUser) {
  let payload;
  try {
    payload = await request.json();
  } catch (_) {
    return { status: 400, body: { error: 'invalid_request' } };
  }
  const roomId = typeof payload.roomId === 'string' ? payload.roomId.trim() : '';
  const targetUserId = typeof payload.userId === 'string' ? payload.userId.trim() : '';
  if (!isRoomId(roomId) || !isDocumentId(targetUserId)) {
    return { status: 400, body: { error: 'invalid_parameters' } };
  }

  // تحقق من وجود الغرفة وأن الطالب هو مالكها
  const roomDoc = await readFirestoreDocument(env, `rooms/${roomId}`);
  if (!roomDoc.configured) return { status: 503, body: { error: 'firestore_admin_not_configured' } };
  if (!roomDoc.ok) return { status: 404, body: { error: 'room_not_found' } };
  const roomFields = roomDoc.data.fields || {};
  if (roomFields.ownerId?.stringValue !== firebaseUser.uid) {
    return { status: 403, body: { error: 'not_room_owner' } };
  }
  const ownerId = roomFields.ownerId.stringValue;

  // تحقق من طلب الدق
  const knockDoc = await readFirestoreDocument(env, `rooms/${roomId}/joinRequests/${targetUserId}`);
  if (!knockDoc.ok) {
    return { status: 404, body: { error: 'knock_request_not_found' } };
  }
  const knockFields = knockDoc.data.fields || {};
  if (knockFields.status?.stringValue !== 'pending') {
    return { status: 400, body: { error: 'request_not_pending' } };
  }

  const requestedAt = Date.parse(knockFields.requestedAt?.timestampValue || '');
  if (!Number.isFinite(requestedAt) || requestedAt > Date.now() + 5000 ||
      Date.now() - requestedAt >= 120000) {
    return { status: 409, body: { error: 'request_expired' } };
  }
  // **الباب لا يُفتح إلا في غرفة استئذان.** كان الفحص الوحيد هو الملكية ووجود
  // طلب معلّق. فلو تغيّر نوع الغرفة بين الدقّ والفتح — إلى كلمة مرور، أو إلى
  // غرفة عامة — بقي الطلب في `joinRequests`، وبقي هذا المسار يفتح الباب
  // ويكتب عضوية. أي أن غرفة صارت محميّة برمز كان يُدخِلها من دقّ قبل التغيير.
  //
  // **وموضع الفحص بعد وجود الطلب عمداً:** غياب الطلب يعني «لا شيء ليُفتح»،
  // وردّه ٤٠٤ هو الجواب الصحيح للمالك. ولو قدّمنا فحص النوع لصار ردّ غرفة
  // تغيّر نوعها ٤٠٩ حتى لو لم يكن هناك طلب أصلاً — رسالة عن الغرفة لا عن
  // الطلب، تُربك المالك الذي يرى اسماً في القائمة ولا يعرف لماذا لا يُفتح.
  if (roomFields.privacy?.stringValue !== 'private' ||
      roomFields.accessMode?.stringValue === 'password') {
    return { status: 409, body: { error: 'room_not_knockable' } };
  }

  // **كل ما يقرّره الإشراف يُقرأ قبل الكتابة، وفي نداء واحد متوازٍ.**
  // كان هذا المسار يفتح الباب ويكتب وثيقة عضو بلا سؤال: هل الداخل محظور؟
  // هل حجبه المالك؟ هل هو عضو أصلاً (فيُعدّ مرّتين)؟ وما سياسة الكتم والمتفرج
  // المفروضة عليه؟ فكان المالك يفتح الباب لمن حظره بنفسه — وهو تناقض يُربك
  // اللاعب: يُطرد ثم يُدعى. وعدّاد الأعضاء كان يزيد لغير الأعضاء فيكذب العدد.
  const [memberDoc, bannedDoc, blockedDoc, reverseBlockedDoc, moderationDoc, roomModerationDoc] = await Promise.all([
    readFirestoreDocument(env, `rooms/${roomId}/members/${targetUserId}`),
    readFirestoreDocument(env, `rooms/${roomId}/bannedMembers/${targetUserId}`),
    readFirestoreDocument(env, `users/${ownerId}/blockedUsers/${targetUserId}`),
    readFirestoreDocument(env, `users/${targetUserId}/blockedUsers/${ownerId}`),
    readFirestoreDocument(env, `rooms/${roomId}/moderationStates/${targetUserId}`),
    readFirestoreDocument(env, `rooms/${roomId}/state/moderation`),
  ]);
  if ([memberDoc, bannedDoc, blockedDoc, reverseBlockedDoc, moderationDoc, roomModerationDoc]
    .some((item) => !item.configured)) {
    return { status: 503, body: { error: 'firestore_admin_not_configured' } };
  }
  if (bannedDoc.ok) return { status: 403, body: { error: 'banned' } };
  // **والاتجاهان معاً، وبسريان الحظر لا بوجوده** — نفس السبب المشروح في
  // `acceptRoomInvitation`: بابان بقاعدتين مختلفتين يعنيان أن المحجوب يدخل
  // من الباب الأضعف.
  if (isActiveBlockDocument(blockedDoc) || isActiveBlockDocument(reverseBlockedDoc)) {
    return { status: 403, body: { error: 'blockedByOwner' } };
  }

  const userDoc = await readFirestoreDocument(env, `users/${targetUserId}`);
  if (!userDoc.configured) return { status: 503, body: { error: 'firestore_admin_not_configured' } };
  const displayName = userDoc.data?.fields?.displayName?.stringValue;
  const handle = userDoc.data?.fields?.handle?.stringValue || '';
  if (!userDoc.ok || !displayName) return { status: 403, body: { error: 'profile_required' } };

  const now = new Date().toISOString();

  // **عضو بالفعل: لا عدّ ثانٍ ولا وثيقة ثانية.** كان العدّاد يزيد ولو كان
  // الداخل عضواً، فيصير عدد الأعضاء أكبر من عددهم الحقيقي — ويكذب كل ما
  // يُبنى عليه. نُغلق الطلب فقط ونعيد «عضو بالفعل».
  if (memberDoc.ok) {
    const close = await commitFirestoreWrites(env, [
      updateMaskedWrite(env, `rooms/${roomId}/joinRequests/${targetUserId}`, {
        status: stringValue('accepted'),
        respondedAt: timestampValue(now),
      }),
    ]);
    if (!close.configured) return { status: 503, body: { error: 'firestore_admin_not_configured' } };
    if (!close.ok) return { status: 502, body: { error: 'open_door_failed' } };
    return { status: 200, body: { status: 'alreadyMember', roomId, userId: targetUserId } };
  }

  if (readIntegerField(roomDoc, 'memberCount') >= MAX_ROOM_MEMBERS) {
    return { status: 409, body: { error: 'room_full' } };
  }

  // **وسياسة الإشراف تُطبَّق هنا كما في الدعوة والموافقة على الدقّ.**
  // بدونها يدخل من فتح له الباب بكتمٍ مفروض أو بمتفرجٍ مفروض **حرّاً**،
  // فيتجاوز قرار المالك لمجرد أن طريقه كان الدقّ لا الدعوة.
  const moderationFlags = memberModerationFlags(
    roomFields,
    moderationDoc.data?.fields,
    ownerId,
  );
  // **وفي v7 تُقرأ قائمة المتفرجين من وثيقة حالة الإشراف**
  // (`state/moderation`)، مع سقوط على حقل الغرفة القديم للغرف التي سبقت
  // الترحيل — نفس الدلالة في مسارَي الدعوة وكلمة المرور.
  const forcedSpectator = forcedSpectatorIds(roomModerationDoc, roomDoc)
    .includes(targetUserId);
  // **وحدث الانضمام في السجل** — كان هذا المسار يُضيف العضو ويزيد العدّاد
  // **ولا يكتب سجلاً**. والعضو الذي يُفتح له الباب لا يظهر في تبويبة
  // «الانضمام والمغادرة»، وهي التبويبة الافتراضية — فالسجل يناقض نفسه: يعدّ
  // الأعضاء الحاضرين في «من في الغرفة» ولا يروي كيف دخلوا.
  const roomLogSeq = readIntegerField(roomDoc, 'roomLogSeq');
  const commit = await commitFirestoreWrites(env, [
    createWrite(env, `rooms/${roomId}/members/${targetUserId}`, memberFields({
      userId: targetUserId,
      displayName,
      handle,
      role: 'member',
      now,
      ...moderationFlags,
      isGameListener: forcedSpectator,
      isGameListenerForcedByOwner: forcedSpectator,
    })),
    updateMaskedWrite(env, `rooms/${roomId}/joinRequests/${targetUserId}`, {
      status: stringValue('accepted'),
      respondedAt: timestampValue(now),
    }),
    {
      transform: {
        document: firestoreDocumentName(env, `rooms/${roomId}`),
        fieldTransforms: [
          { fieldPath: 'memberCount', increment: integerValue(1) },
          { fieldPath: 'roomLogSeq', increment: integerValue(1) },
          { fieldPath: 'updatedAt', setToServerValue: 'REQUEST_TIME' },
        ],
      },
    },
    // **الفاعل هو المالك لا الداخل:** هو من فتح الباب. ولو نُسب إلى الداخل
    // لكذب السجل — فالداخل دقّ وانتظر، ولم يكن له أن يدخل بغير إذن.
    roomLogEventWrite(env, roomId, {
      seq: roomLogSeq + 1,
      type: 'memberJoined',
      actorId: firebaseUser.uid,
      targetId: targetUserId,
      targetName: displayName,
    }),
  ]);

  if (!commit.configured) return { status: 503, body: { error: 'firestore_admin_not_configured' } };
  if (!commit.ok) return { status: 502, body: { error: 'open_door_failed' } };

  return {
    status: 200,
    body: {
      status: 'opened',
      roomId,
      userId: targetUserId,
    },
  };
}

/// حارس محاولات كلمة المرور. يُعمَّل بنوعين من المعرّفات:
/// `user:{uid}` لحارس المستخدم (عدّاد ٣/٨د فقط) و`room:{roomId}` لحارس الغرفة
/// (التحقق الفعلي + سقف ٣٠/٨د + مفتاح حظر الشبكة). راجع [GUARD_KIND_USER].
///
/// حارس واحد لكل معرّف يعني أن كل فحوص الحدّ **مُسلسَلة** داخل كائن واحد، فلا
/// يمكن تجاوز الحد بالطلبات المتوازية (وهذا جوهر Durable Object هنا).
///
/// **لماذا التحقق من الكلمة في حارس الغرفة لا في حارس المستخدم؟** لأن الرمز
/// (`verifier`: الملح والمتحقق) سرّ **للغرفة**، لا للمستخدم. لو نسخناه إلى كل
/// حارس مستخدم لَوجب تحديث آلاف النسخ عند كل تغيير لكلمة المرور، ولبقيت نسخة
/// قديمة صالحة في حارس مستخدم لم يزره أحد منذ التغيير — أي باب خلفي يفتح
/// بالكلمة الملغاة. موضع واحد للسرّ = إبطال فوري لا يشذّ منه أحد.
/// مفتاح توثيق **مستخدم بعينه** داخل حارس الغرفة.
///
/// **كان المفتاح `verifiedDevice` واحداً للغرفة كلها، وهو أخطر ما في هذا
/// الملف.** أول من يدخل بكلمة المرور الصحيحة يكتب أثراً واحداً يقرؤه كل من
/// يطرق الباب بعدها، فيُردّ `trusted` لأي مستخدم آخر — حتى لو أرسل كلمة مرور
/// خاطئة — لأن الأثر لا يحمل هوية صاحبه. فصار المفتاح يحمل معرّف صاحبه:
/// `verifiedUser:{uid}`، فلا يقرأ أحدٌ توثيق غيره.
const verifiedUserKey = (uid) => `verifiedUser:${uid}`;

export class RoomPasswordGuardObject {
  constructor(state, env) {
    this.state = state;
    this.env = env;
  }

  /// يقرأ مصفوفة طوابع زمنية، يُسقط ما خرج من النافذة، ويكتب النتيجة
  /// المُنقّاة (أو يحذف المفتاح إن فرغ). التقليم إلزامي وإلا نما التخزين.
  async _prune(key, nowMs) {
    const stored = (await this.state.storage.get(key)) ?? [];
    const recent = Array.isArray(stored)
      ? stored.filter((value) => typeof value === 'number' && value > nowMs - ATTEMPT_WINDOW_MS)
      : [];
    if (recent.length !== 0) {
      await this.state.storage.put(key, recent);
    } else {
      await this.state.storage.delete(key);
    }
    return recent;
  }

  async _append(key, nowMs) {
    const recent = await this._prune(key, nowMs);
    recent.push(nowMs);
    await this.state.storage.put(key, recent);
    return recent.length;
  }

  /// الحدّ الخاص بحارس المستخدم: `{ok, attemptsRemaining}`.
  async _checkUserLimit({ roomId, userId }) {
    const key = userAttemptKey(roomId, userId);
    const recent = await this._prune(key, Date.now());
    return {
      key,
      used: recent.length,
      blocked: recent.length >= MAX_FAILED_ATTEMPTS,
      attemptsRemaining: Math.max(0, MAX_FAILED_ATTEMPTS - recent.length),
    };
  }

  /// سقف حارس الغرفة + مفتاح حظر الشبكة، كلاهما في هذه الجولة.
  async _checkRoomCeiling({ ip }) {
    const nowMs = Date.now();
    const ipUsed = (await this._prune(ipAttemptKey(ip), nowMs)).length;
    const total = (await this._prune(ROOM_TOTAL_KEY, nowMs)).length;
    return {
      // حظر الشبكة عند حدّ المستخدم نفسه: عنوان واحد لا يخمّن أسرع من شخص واحد.
      ipBlocked: ipUsed >= MAX_FAILED_ATTEMPTS,
      totalBlocked: total >= MAX_ROOM_FAILED_ATTEMPTS,
    };
  }

  async fetch(request) {
    let input;
    try {
      input = await request.json();
    } catch (_) {
      return json({ error: 'invalid_request' }, 400);
    }
    const roomId = typeof input.roomId === 'string' ? input.roomId : '';
    const userId = typeof input.userId === 'string' ? input.userId : '';
    const password = asTrimmedString(input.password, 1, 16);

    // إجراءات المالك (تهيئة/إزالة كلمة المرور) تصل دائماً إلى حارس الغرفة
    // لأن verifier محفوظ فيه، فتتجاهل نوع الحارس.
    if (input.action === 'reset') {
      // إزالة verifier كلمة المرور عند إعادة الغرفة لعامة.
      if (!isRoomId(roomId)) {
        return json({ error: 'invalid_password_room' }, 400);
      }
      // الموضع المخصص للرمز يُحفظ داخل verifier، فيُمسح معه — لا حاجة لمسح
      // كل التخزين (وهو ما كان يمسح عدّادات المحاولات أيضاً بلا سبب).
      await this.state.storage.delete('verifier');
      await this._clearVerifiedUsers();
      return json({ status: 'reset' });
    }
    if (input.action === 'configure') {
      if (!isRoomId(roomId) || !password) {
        return json({ error: 'invalid_password_room' }, 400);
      }
      const salt = randomBase64Url(24);
      const passwordHash = await derivePasswordVerifier(password, salt);
      // تغيير كلمة المرور يُبطل موضع الرمز: أجهزة دخلت بالكلمة القديمة يجب أن
      // تُثبت نفسها من جديد بالكلمة الجديدة.
      const version = typeof input.version === 'string' ? input.version : '';
      if (!version) {
        await this.state.storage.delete('verifier');
        await this._clearVerifiedUsers();
      }
      await this.state.storage.put(version ? `verifier:${version}` : 'verifier', {
        passwordHash,
        salt,
        kdf: 'pbkdf2',
      });
      return json({ status: 'configured' });
    }

    // إشعار حارس الغرفة بمحاولة فاشلة. يرسله **الموجّه** لا حارس المستخدم،
    // لأن العنوان (`ip`) يعيش في الطلب الأصلي لا في حارس المستخدم — فلو أرسله
    // الحارس لاحتاج أن يمرَّر إليه العنوان في كل نداء، وهي معرفة لا تخصّه.
    if (input.action === 'record-room-failure') {
      const total = await this._recordRoomFailure({
        ip: typeof input.ip === 'string' ? input.ip : 'unknown',
      });
      return json({ status: 'recorded', total });
    }

    // نداءات الحارس الثلاثة تمرّ بـ`guardKind` صريحاً و`outcome` صريحاً.
    // كليهما مطلوب: بدونهما لا يُعرف أي جمعية تخدم ولا أي قرار يُطلب.
    const kind = input.guardKind === GUARD_KIND_ROOM
      ? GUARD_KIND_ROOM
      : GUARD_KIND_USER;
    const outcome = typeof input.outcome === 'string' ? input.outcome : GUARD_OUTCOME_PROBE;

    if (kind === GUARD_KIND_ROOM) {
      // التحقق يحتاج الكلمة والغرفة؛ `probe` يحتاج الغرفة فقط.
      if (!isRoomId(roomId)) {
        return json({ error: 'invalid_password_room' }, 400);
      }
      if (outcome !== GUARD_OUTCOME_PROBE &&
          (!isUserId(userId) || !password)) {
        return json({ error: 'invalid_password_room' }, 400);
      }
      return this._handleRoomGuard({ request, roomId, userId, password, outcome });
    }

    // حارس المستخدم عدّاد خالص: لا كلمة مرور ولا غرفة مطلوبة لمسح العدّاد.
    if (!isUserId(userId)) {
      return json({ error: 'invalid_password_room' }, 400);
    }
    if (outcome !== GUARD_OUTCOME_SUCCEEDED && !isRoomId(roomId)) {
      return json({ error: 'invalid_password_room' }, 400);
    }
    return this._handleUserGuard({ roomId, userId, outcome });
  }

  /// حارس المستخدم: **عدّاد خالص**. لا يقرأ Firestore ولا يمسّ السرّ.
  ///
  /// يستقبل نتيجة المحاولة من الموجّه (`outcome`) فيحسبها ويردّ بالعدّاد:
  ///   `probe`     → هل يُسمح لهذه المحاولة أصلاً؟ (يُسأل قبل التحقق)
  ///   `succeeded` → صفّر العدّاد (نجحت المحاولة).
  ///   غير ذلك    → أضف محاولة فاشلة وأرجع «المتبقي» بعد الزيادة.
  ///
  /// الفصل مقصود: هذا الكائن هو **الشيء الوحيد** الذي يعرف «كم جرّب فلان»؛
  /// فلا يمكن تجاوز العدّ بطلب متوازٍ لأنه مُسلسَل هنا، ولا يتسرّب المعنى إلى
  /// حارس الغرفة الذي يخدم كل اللاعبين.
  async _handleUserGuard({ roomId, userId, outcome }) {
    const limit = await this._checkUserLimit({ roomId, userId });

    if (outcome === 'probe') {
      return json({
        status: limit.blocked ? 'blocked' : 'allowed',
        attemptsRemaining: limit.attemptsRemaining,
      }, limit.blocked ? 429 : 200);
    }

    if (outcome === 'succeeded') {
      await this.state.storage.delete(limit.key);
      return json({ status: 'succeeded' });
    }

    // فشل: سجّل وأعد «المتبقي» بعد الزيادة كي يُعلن للاعب برقم صحيح.
    const total = await this._append(limit.key, Date.now());
    return json({
      status: 'failed',
      attemptsRemaining: Math.max(0, MAX_FAILED_ATTEMPTS - total),
    });
  }

  /// حارس الغرفة: **المُتحقِّق والصمّام**.
  ///
  /// يملك السرّ (`verifier`) فيتحقق من كلمة المرور مرة واحدة، ويحمل سقف الغرفة
  /// ومفتاح حظر عنوان الشبكة. لا يخزّن شيئاً يخصّ فرداً — كل ما فيه يخصّ
  /// الغرفة أو عنواناً.
  ///
  /// يستقبل `outcome` من الموجّه:
  ///   `probe` → افحص السقفين فقط وأجب «هل نسمح؟».
  ///   `verify` → افحص، ثم تحقّق من الكلمة، وأعد النتيجة (مع تسجيل الفشل هنا
  ///              لأن سقف الغرفة ومفتاح العنوان يعيشان في هذا الكائن).
  async _handleRoomGuard({ request, roomId, userId, password, outcome }) {
    const ip = request.headers.get('CF-Connecting-IP')
      || request.headers.get('X-Forwarded-For')
      || 'unknown';
    const ceiling = await this._checkRoomCeiling({ ip });
    if (ceiling.totalBlocked) {
      // سقف الغرفة كاملة: يوقف الجميع مؤقتاً حتى تنقضي النافذة — وهذا هو
      // الغرض من كونه صمّاماً لا حدّ استعمال.
      return json({ status: 'roomBlocked', error: 'room_attempt_limit' }, 429);
    }
    if (ceiling.ipBlocked) {
      // عنوان شبكة استنزف محاولاته: يُردّ من مصدره قبل أي استعلام.
      return json({
        status: 'ipBlocked',
        error: 'password_attempt_limit',
        attemptsRemaining: 0,
      }, 429);
    }
    if (outcome === 'probe') {
      // الجهاز الموثوق يمرّ بلا تحقق: كلمة المرور أُثبتت على هذا الجهاز من
      // قبل في هذه الغرفة، وطلب الرمز مرة أخرى كلما أعاد التطبيق الفتح هو
      // بالضبط الاختناق التام الذي نمنعه. الرمز يُمسح عند تغيير الكلمة (راجع
      // `configure`)، فيسقط التوثيق تلقائياً عند إبطال الكلمة القديمة.
      //
      // **وليس لأي طارق:** التوثيق صار مقترناً بهوية صاحبه (`verifiedUser:{uid}`)
      // وبعضويته الفعلية في الغرفة. فمن لم يدخلها بكلمة صحيحة من قبل لا يرى
      // `trusted` مهما كان غيره موثقاً.
      if (isUserId(userId) && (await this._isVerifiedUser(roomId, userId))) {
        return json({ status: 'trusted' });
      }
      return json({ status: 'allowed' });
    }

    let verifier;
    const decision = await withRoomTransaction(this.env, async scoped => {
      const result = await verifyJoin(scoped, { roomId, userId, password,
        verifierStore: this.state.storage });
      verifier = result.verifier;
      return result;
    });
    // جهاز موثوق لكن الكلمة المُرسلة غير مطابقة: لا نمنح دخولاً بكلمة خاطئة
    // حتى لو كان الجهاز موثوقاً (قد يكون شخص آخر أخذ الجهاز). نُكمل التحقق
    // ونسجّل الفشل كالمعتاد، فيبقى «الرمز لا يتجاوز التحقق» صحيحاً.
    if (decision.status === 'incorrectPassword') {
      await this._recordRoomFailure({ ip });
      return json({ status: 'failed' }, 403);
    }
    // `alreadyMember` نجاح لا رفض: العضو موجود في الغرفة أصلاً، وهي الحالة
    // النهائية نفسها التي يطلبها الدخول. إرجاعه رفضاً كان يمنع أي عضو من
    // «إعادة الدخول» إلى غرفة هو فيها — وهذا عطل حقيقي يُصادف عند كل عودة
    // من الخلفية. العميل يعتبره `joined` (راجع room_password_client.dart).
    if (decision.status === 'joined' || decision.status === 'alreadyMember') {
      // الرمز للجهاز: يمنحه حارس الغرفة لأنه موضع السرّ، ويُقرأ في `probe`
      // كي يعرف الموجّه أن يمنح «النجاح» بلا تحقق من الكلمة.
      if (verifier?.passwordHash) {
        await this.state.storage.put(verifiedUserKey(userId), verifier.passwordHash);
      }
      // لا تُصفَّر مفاتيح الغرفة عند النجاح: العدّاد يسجّل محاولات فاشلة فقط،
      // والمفاتيح تُنقّى من نفسها بعد انتهاء النافذة.
      return json({ status: 'joined' });
    }
    return json({ status: 'refused', reason: decision.status }, decision.httpStatus ?? 403);
  }

  /// هل يُعتبر هذا **المستخدم** موثوقاً في هذه الغرفة؟ يُسأل في وضع `probe`
  /// حتى لا يُستهلك حدّ اللاعب بسبب كلمة يعرفها جهازه أصلاً.
  ///
  /// ثلاثة شروط لا شرطان، وكلها لازمة:
  ///   ١) للمستخدم أثر توثيق خاص به — لا أثر الغرفة المشترك الذي كان يمنح
  ///      كل من يطرق الباب دخولاً بكلمة خاطئة.
  ///   ٢) الأثر يطابق كلمة المرور الحالية — فإبطال الكلمة يُسقطه تلقائياً.
  ///   ٣) **وهو عضو فعلي في الغرفة الآن.** وهذا الشرط ليس تجميلاً: الموجّه
  ///      يُنهي الطلب عند `trusted` بلا استدعاء `verifyJoin`، أي بلا إنشاء
  ///      وثيقة عضوية. فلو منحنا `trusted` لموثّق ليس عضواً لدخل «موثوقاً»
  ///      وبقيت وثيقة عضويته غير موجودة أبداً — يظهر في الغرفة بلا أن يكون
  ///      فيها. فالفحص هنا يجعل `trusted` مرادفاً لـ«عضو دخل سابقاً بكلمة
  ///      صحيحة» لا أكثر.
  async _isVerifiedUser(roomId, userId) {
    const room = await readFirestoreDocument(this.env, `rooms/${roomId}`);
    const fields = room.data?.fields;
    if (!room.ok || fields?.privacy?.stringValue !== 'private' ||
        fields?.accessMode?.stringValue !== 'password') return false;
    const version = fields.passwordVersion?.stringValue;
    const verifier = await this.state.storage.get(version ? `verifier:${version}` : 'verifier');
    if (!verifier?.passwordHash) return false;
    const stamp = await this.state.storage.get(verifiedUserKey(userId));
    if (!stamp || stamp !== verifier.passwordHash) return false;
    // تعذّر قراءة Firestore ⇒ لا نمنح الاختصار. الأسوأ أن يُطلب من اللاعب
    // كلمة المرور مرة أخرى، وهو سلوك سليم؛ وأما منح الثقة بلا دليل فعضوية
    // وهمية. الفشل هنا يُغلق الباب لا يفتحه.
    const member = await readFirestoreDocument(this.env, `rooms/${roomId}/members/${userId}`);
    return Boolean(member.configured && member.ok);
  }

  /// يمسح توثيق **كل** المستخدمين في هذه الغرفة.
  ///
  /// **لماذا المسح الكامل لا مفتاح واحد:** المفتاح صار لكل مستخدم على حدة،
  /// فإبطال كلمة المرور أو إزالتها يجب أن يُسقط توثيق الجميع — لا توثيق من
  /// غيّرها. ولو بقي مفتاح مستخدم واحد لبقي قادراً على المرور بالكلمة
  /// الملغاة بعد إبطالها، وهو الباب الخلفي نفسه بصيغة أخرى.
  async _clearVerifiedUsers() {
    const keys = await this.state.storage.list({ prefix: 'verifiedUser:' });
    if (keys.size > 0) {
      await this.state.storage.delete([...keys.keys()]);
    }
  }

  /// يسجّل المحاولة الفاشلة في سقف الغرفة **وفي مفتاح عنوان الشبكة**.
  async _recordRoomFailure({ ip }) {
    const nowMs = Date.now();
    await this._append(ipAttemptKey(ip), nowMs);
    const total = await this._append(ROOM_TOTAL_KEY, nowMs);
    return total;
  }
}

async function verifyJoin(env, { roomId, userId, password, verifierStore }) {
  const room = await readFirestoreDocument(env, `rooms/${roomId}`);
  if (!room.configured) return { status: 'firestore_admin_not_configured', httpStatus: 503 };
  if (!room.ok) return { status: 'notFound', httpStatus: 404 };
  const roomFields = room.data.fields ?? {};
  if (roomFields.privacy?.stringValue !== 'private' ||
      roomFields.accessMode?.stringValue !== 'password') {
    return { status: 'passwordUnavailable', httpStatus: 400 };
  }
  const ownerId = roomFields.ownerId?.stringValue;
  if (typeof ownerId !== 'string' || ownerId.length === 0) {
    return { status: 'notFound', httpStatus: 404 };
  }
  const member = await readFirestoreDocument(env, `rooms/${roomId}/members/${userId}`);
  if (member.ok) return { status: 'alreadyMember', httpStatus: 200 };
  const [banned, blocked, reverseBlocked, ownerProfile, moderationState, userProfile, moderationDoc] =
    await Promise.all([
      readFirestoreDocument(env, `rooms/${roomId}/bannedMembers/${userId}`),
      readFirestoreDocument(env, `users/${ownerId}/blockedUsers/${userId}`),
      readFirestoreDocument(env, `users/${userId}/blockedUsers/${ownerId}`),
      readFirestoreDocument(env, `users/${ownerId}`),
      readFirestoreDocument(env, `rooms/${roomId}/moderationStates/${userId}`),
      readFirestoreDocument(env, `users/${userId}`),
      readFirestoreDocument(env, `rooms/${roomId}/state/moderation`),
    ]);
  if (!ownerProfile.configured || !moderationState.configured || !userProfile.configured) {
    return { status: 'firestore_admin_not_configured', httpStatus: 503 };
  }
  if (banned.ok) return { status: 'banned' };
  // **والاتجاهان معاً، وبسريان الحظر لا بوجوده** — كما في مسارَي الدعوة
  // وفتح الباب. وهذا ثالث مسار كان يقرأ اتجاهاً واحداً، فأي إصلاح في اثنين
  // وحدهما يترك الثالث باباً خلفياً.
  if (isActiveBlockDocument(blocked) || isActiveBlockDocument(reverseBlocked)) {
    return { status: 'blockedByOwner' };
  }
  if (!userProfile.ok) return { status: 'profile_required' };
  if (ownerProfile.data.fields?.roomJoinPrivacy?.stringValue === 'friendsOnly' &&
      userId !== ownerId) {
    const friendship = await readFirestoreDocument(env, `users/${ownerId}/friends/${userId}`);
    if (!friendship.configured) {
      return { status: 'firestore_admin_not_configured', httpStatus: 503 };
    }
    if (!friendship.ok) return { status: 'ownerFriendsOnly' };
  }
  if (readIntegerField(room, 'memberCount') >= MAX_ROOM_MEMBERS) {
    return { status: 'room_full', httpStatus: 409 };
  }
  const version = roomFields.passwordVersion?.stringValue;
  const verifier = await verifierStore.get(version ? `verifier:${version}` : 'verifier');
  const hash = verifier?.passwordHash;
  const salt = verifier?.salt;
  if (typeof hash !== 'string' || typeof salt !== 'string') {
    return { status: 'passwordUnavailable', httpStatus: 503 };
  }
  const suppliedHash = verifier?.kdf === 'pbkdf2'
    ? await derivePasswordVerifier(password, salt)
    : await deriveLegacyPasswordVerifier(password, salt);
  if (!timingSafeEqual(hash, suppliedHash)) return { status: 'incorrectPassword' };

  const now = new Date().toISOString();
  const displayName = userProfile.data.fields?.displayName?.stringValue;
  const handle = userProfile.data.fields?.handle?.stringValue ?? '';
  if (typeof displayName !== 'string' || displayName.length === 0) {
    return { status: 'profile_required' };
  }
  const roomPath = `rooms/${roomId}`;
  const moderationFlags = memberModerationFlags(
    roomFields,
    moderationState.data?.fields,
    ownerId,
  );
  // **وحدث الانضمام في السجل.** كان هذا المسار يُضيف العضو ويزيد العدّاد
  // **ولا يكتب سجلاً** — والعضو الذي يدخل بكلمة مرور لا يظهر في تبويبة
  // «الانضمام والمغادرة»، وهي التبويبة **الافتراضية** في شاشة السجل. فمن
  // يفتح السجل ليعرف «من دخل ومن خرج» لا يجد دخول الداخلين بالرمز إطلاقاً.
  //
  // **والعدّاد يُقرأ من الوثيقة المقروءة أصلاً** (`room`)، والزيادة تحدث في
  // الدفعة نفسها — فلا قراءة إضافية على الشبكة ولا تعادل، لأن الدخول بكلمة
  // المرور لا يتمّ إلا من هنا (حارس كلمة المرور يمنع التجديد المتزامن).
  const roomLogSeq = readIntegerField(room, 'roomLogSeq');
  // **وقرار المتفرج المفروض يُطبَّق في مسار كلمة المرور أيضاً.** كان في فتح
  // الباب وحده؛ فمن فُرض عليه المتفرج يخرج ويعود بالرمز فيصير لاعباً — أي أن
  // الخروج والدخول كانا يمحوان قرار المالك. **وفي v7 تُقرأ القائمة من وثيقة
  // حالة الإشراف** (`state/moderation`)، مع سقوط على حقل الغرفة القديم للغرف
  // التي سبقت الترحيل.
  const forcedSpectator = forcedSpectatorIds(moderationDoc, room)
    .includes(userId);
  const commit = await commitFirestoreWrites(env, [
    createWrite(env, `${roomPath}/members/${userId}`, memberFields({
      userId,
      displayName,
      handle,
      role: 'member',
      now,
      ...moderationFlags,
      isGameListener: forcedSpectator,
      isGameListenerForcedByOwner: forcedSpectator,
    })),
    {
      transform: {
        document: firestoreDocumentName(env, roomPath),
        fieldTransforms: [
          { fieldPath: 'memberCount', increment: integerValue(1) },
          { fieldPath: 'roomLogSeq', increment: integerValue(1) },
          { fieldPath: 'updatedAt', setToServerValue: 'REQUEST_TIME' },
        ],
      },
    },
    // **و`seq` من العدّاد المقروء + ١** — يوافق `transform.increment` أعلاه
    // بالضبط، فالحدث يحمل الرقم الذي وصلت إليه الوثيقة فعلاً.
    roomLogEventWrite(env, roomId, {
      seq: roomLogSeq + 1,
      type: 'memberJoined',
      actorId: ownerId, // الأدوار: الداخل فعلٌ بطلب المالك (فتح الباب له) —
      targetId: userId, // والاسم يُحلّ في الواجهة من قائمة الأعضاء.
      targetName: displayName,
    }),
  ]);
  if (!commit.configured) return { status: 'firestore_admin_not_configured', httpStatus: 503 };
  if (!commit.ok) return { status: 'joinFailed', httpStatus: 502 };
  return { status: 'joined', verifier };
}

function memberFields({
  userId,
  displayName,
  handle,
  role,
  now,
  isVoiceMutedByOwner = false,
  isTextBlocked = false,
  isGameListener = false,
  isGameListenerForcedByOwner = false,
}) {
  return {
    userId: stringValue(userId),
    displayName: stringValue(displayName),
    handle: stringValue(handle),
    role: stringValue(role),
    isBot: booleanValue(false),
    joinedAt: timestampValue(now),
    isVoiceMutedByOwner: booleanValue(isVoiceMutedByOwner),
    isTextBlocked: booleanValue(isTextBlocked),
    isGameListener: booleanValue(isGameListener),
    isGameListenerForcedByOwner: booleanValue(isGameListenerForcedByOwner),
    voiceConnectionStatus: stringValue('disconnected'),
    roomConnectionStatus: stringValue('connected'),
  };
}

function memberModerationFlags(roomFields, stateFields, ownerId) {
  const stateBelongsToOwner = stateFields?.ownerId?.stringValue === ownerId;
  return {
    isVoiceMutedByOwner:
      roomFields.muteAllMembers?.booleanValue === true ||
      (stateBelongsToOwner && stateFields.isVoiceMutedByOwner?.booleanValue === true),
    isTextBlocked:
      roomFields.blockAllText?.booleanValue === true ||
      (stateBelongsToOwner && stateFields.isTextBlocked?.booleanValue === true),
  };
}

function createWrite(env, path, fields) {
  return {
    update: { name: firestoreDocumentName(env, path), fields },
    currentDocument: { exists: false },
  };
}

function updateMaskedWrite(env, path, fields) {
  return {
    update: { name: firestoreDocumentName(env, path), fields },
    updateMask: { fieldPaths: Object.keys(fields) },
  };
}

function asTrimmedString(value, min, max) {
  if (typeof value !== 'string') return null;
  const normalized = value.trim();
  return normalized.length >= min && normalized.length <= max ? normalized : null;
}

function isDocumentId(value) {
  return /^[A-Za-z0-9_-]{1,128}$/.test(value);
}

function isRoomId(value) {
  return /^[A-Za-z0-9_-]{1,64}$/.test(value);
}

function isUserId(value) {
  return /^[A-Za-z0-9_-]{1,128}$/.test(value);
}

function stringValue(value) { return { stringValue: value }; }
function booleanValue(value) { return { booleanValue: value }; }
function integerValue(value) { return { integerValue: String(value) }; }
function timestampValue(value) { return { timestampValue: value }; }
function mapValue(fields) { return { mapValue: { fields } }; }

/// يقرأ حقلاً عددياً من وثيقة Firestore REST (**و`integerValue` نصّ دائماً**).
///
/// **ولماذا `Number` لا `parseInt` بلا فحص:** قد يحمل الحقل قيمة أخرى من كتابة
/// أقدم، أو لا يحمل الحقل أصلاً (غرفة أُنشئت قبل وجود العدّاد). فالناتج صفر
/// في الحالتين، والحدث يأخذ `seq = 1` — وهذا صحيح: السجل يبدأ من واحد.
/// وإلا أنتج `NaN` فرفضته القاعدة (`seq is int`) وحُرمت الغرفة من السجل كله.
function readIntegerField(document, field) {
  const raw = document?.data?.fields?.[field]?.integerValue;
  const parsed = Number(raw);
  return Number.isInteger(parsed) && parsed >= 0 ? parsed : 0;
}

/// يقرأ حقل قائمة نصوص (`arrayValue`) من وثيقة Firestore بصيغته الخام.
///
/// **لماذا لا `Array.isArray` على قيمة الحقل:** الحقل يصل بصيغة Firestore
/// (`{ arrayValue: { values: [{ stringValue: '…' }] } }`) لا كمصفوفة عادية،
/// فقراءته مباشرةً تعطي كائناً لا قائمة — فيُقرأ «لا متفرجين» دائماً ويضيع
/// قرار المالك بلا أثر ظاهر.
///
/// **والمعامل الأول هو الوثيقة كاملة لا `document.data.fields`.** الدالة
/// تنزل بنفسها إلى `data.fields`، فتمرير الحقول وحدها يجعلها تقرأ
/// `fields.data.fields` — وهو غير موجود، فتعود **قائمة فارغة بصمت** لا خطأ.
/// وهذا وقع فعلاً: `openDoorForKnock` كانت تنادي `readStringListField(
/// roomFields, …)`، فكانت ميزة المتفرج المفروض في فتح الباب **معطّلة منذ
/// كتابتها** ولا شيء يشكو: لا استثناء ولا سجل، فقط قرار مالك يُهمَل. ولم
/// يكشفها إلا اختبار يقرأ وثيقة العضوية المكتوبة ويتحقّق من الحقل.
function readStringListField(document, field) {
  const values = document?.data?.fields?.[field]?.arrayValue?.values;
  if (!Array.isArray(values)) return [];
  return values
    .map((item) => item?.stringValue)
    .filter((value) => typeof value === 'string');
}

/// قائمة المتفرجين المفروضين في v7: من وثيقة حالة الإشراف
/// (`rooms/{roomId}/state/moderation`) إن وُجدت، وإلا من حقل الغرفة القديم
/// (غرف ما قبل الترحيل). **والسقوط إلى القديم ليس ازدواجاً:** وثيقة الحالة
/// تُنشأ عند أول كتابة إشرافية في v7، فغرفة لم تُرحَّل بعد لا تملكها،
/// وقائمتها ما زالت على وثيقة الغرفة.
function forcedSpectatorIds(moderationDoc, roomDoc) {
  if (moderationDoc?.ok) {
    return readStringListField(moderationDoc, 'forcedSpectatorIds');
  }
  return readStringListField(roomDoc, 'forcedSpectatorIds');
}

/// هل وثيقة حظر **سارية الآن**؟ (لا مجرّد موجودة)
///
/// **ولماذا لم يكفِ `doc.ok`؟** لأن وجود الوثيقة يعني «حُظر مرّة»، لا «محظور
/// الآن». والحظر المؤقت ينتهي بلحظته (`blockExpiresAt`)، والمكنسة الدورية
/// تحذف الوثيقة بعدها — لكن بين اللحظة والحذف نافذة تُقاس بالساعات، وفيها
/// يبقى المحظور ممنوعاً بعد أن انتهى حظره. أي أن العقوبة كانت تُنفَّذ أطول
/// من مدّتها، وهو خطأ في الاتجاهين: ظلم للمحظور، وثقة زائفة في المكنسة.
///
/// **والغياب يعني الدوام:** الحظر الدائم لا يحمل `blockExpiresAt` أصلاً
/// (قواعد `blockedUsers` تسمح بغيابه وتمنعه إن وُجد بغير مدّته)، فغياب
/// الطابع الزمني يعني «بلا نهاية» — وهو الحظر الأشدّ لا الأهون. ولو قرأناه
/// «منتهياً» لانقلب المعنى: الحظر الدائم يصير بلا أثر، والمؤقت يصير هو
/// الحارس الوحيد. وطابع زمني غير قابل للتحويل (`Date.parse` ⇒ `NaN`) يُعامل
/// كالدائم أيضاً، لأن الشكّ في وثيقة حظر يُحلّ لصالح المنع لا السماح.
function isActiveBlockDocument(doc) {
  if (!doc || !doc.ok) return false;
  const expiresAt = doc.data?.fields?.blockExpiresAt?.timestampValue;
  if (typeof expiresAt !== 'string' || !expiresAt) return true; // حظر دائم
  const parsed = Date.parse(expiresAt);
  return !Number.isFinite(parsed) || parsed > Date.now();
}

/// حدث إشراف على مستوى الغرفة (لا عضو بعينه).
///
/// الشكل مطابق لما يقرأه العميل في `RoomModerationEvent.fromData` (ونفس ما
/// يكتبه `room_presence.js` عند انتقال الملكية): `id` و`type` و`memberId`
/// و`memberDisplayName`. والمعرّف **جديد كل مرة**، لأن العميل لا يُعلن إلا
/// الحدث الذي تغيّر معرّفه (`_trackModerationEvent`)، فتكرار المعرّف يُسكته.
///
/// **ولماذا `randomUUID` لا ختم زمني؟** كان `toISOString()` بدقة المللي ثانية،
/// فتغييران في المللي ثانية نفسها يُنتجان المعرّف ذاته — فيصمت الإعلان الثاني.
/// وهو عطل حقيقي أوقعه اختبار `password_room_privacy_event_test.mjs`.
function moderationEventValue(type) {
  return mapValue({
    id: stringValue(crypto.randomUUID()),
    type: stringValue(type),
    memberId: stringValue(''),
    memberDisplayName: stringValue(''),
  });
}

/// حدث في **سجل الغرفة** (`rooms/{roomId}/roomLog`) — يكتبه الـWorker.
///
/// **ولماذا صار الـWorker يكتب السجل:** لأن غرف كلمة المرور لا تُنشأ في العميل
/// إطلاقاً — تُنشأ هنا على `/v1/rooms/password/*` بـAdmin SDK. فحدث
/// «أصبحت الغرفة خاصة بكلمة مرور» لا مسار له في Dart؛ والعميل كان يكتب نظيره
/// في `lastModerationEvent` وحده، فتظهر التبويبة المخصّصة فارغة أبداً.
///
/// **والشكل مطابق لما يفرضه `validRoomLogEvent` في `firestore.rules`:** المفاتيح
/// الثمانية بالضبط، و`seq` عدد صحيح ≥ ١، و`type` من القائمة المسموحة،
/// و`occurredAt` **نصّ RFC3339** — وAdmin SDK يكتبه طابعاً زمنياً حقيقياً
/// (`timestampValue`)، وهو ما تقرأه القاعدة (`is timestamp`). ولا `details`
/// بغير خريطة فارغة، لأن `keys().hasOnly` تسمح بها ولا تشترط محتوى.
///
/// **و`seq` يُقرأ من وثيقة الغرفة ويزيد في الدفعة نفسها:** الكتابة هنا وكتابة
/// `lastModerationEvent` في دفعة واحدة، فإن نجحت نجحت معاً وإن فشلت فشلت معاً
/// — فلا يُعلَن تغييرٌ بلا أثر في السجل (وهذا هو الدرس نفسه: «لا نجاح بلا أثر»).
function roomLogEventWrite(env, roomId, { seq, type, actorId, targetId = '', targetName = '' }) {
  return {
    update: {
      name: firestoreDocumentName(env, `rooms/${roomId}/roomLog/${crypto.randomUUID()}`),
      fields: {
        seq: integerValue(seq),
        type: stringValue(type),
        actorId: stringValue(actorId || ''),
        actorName: stringValue(''),
        targetId: stringValue(targetId || ''),
        targetName: stringValue(targetName || ''),
        occurredAt: timestampValue(new Date().toISOString()),
        details: mapValue({}),
      },
    },
    // إنشاء وثيقة جديدة: شرطها ألا تكون موجودة. والاسم عشوائي فلا تصادم عملياً،
    // لكن `currentDocument.exists: false` تُبقي الإنشاء إنشاءً لا تعديلاً —
    // والقواعد تفرّق بينهما (`allow create` مقابل `allow update: if false`).
    currentDocument: { exists: false },
  };
}

/// يحتفظ Durable Object للغرفة بالملح ومتحقق PBKDF2 فقط؛ لا تنتقل كلمة
/// المرور الخام أو المتحقق إلى Firestore أو العميل. تُقبل صيغة SHA-256 القديمة
/// للغرف المنشأة قبل هذا الإصلاح حتى لا تتعطل، بينما كل تهيئة جديدة تستخدم PBKDF2.
async function derivePasswordVerifier(password, salt) {
  const material = await crypto.subtle.importKey(
    'raw',
    new TextEncoder().encode(password),
    { name: 'PBKDF2' },
    false,
    ['deriveBits'],
  );
  const bits = await crypto.subtle.deriveBits(
    {
      name: 'PBKDF2',
      salt: new TextEncoder().encode(salt),
      iterations: 100000,
      hash: 'SHA-256',
    },
    material,
    256,
  );
  return base64UrlBytes(new Uint8Array(bits));
}

async function deriveLegacyPasswordVerifier(password, salt) {
  const source = new TextEncoder().encode(`${salt}:${password}`);
  const digest = await crypto.subtle.digest('SHA-256', source);
  return base64UrlBytes(digest);
}

async function configurePasswordGuard(env, roomId, password, version) {
  if (!env.ROOM_PASSWORD_GUARD) return false;
  try {
    // حارس الغرفة هو موضع الرمز (`verifier`)، فتذهب التهيئة إليه حصراً.
    const durableId = env.ROOM_PASSWORD_GUARD.idFromName(`room:${roomId}`);
    const response = await env.ROOM_PASSWORD_GUARD.get(durableId).fetch(
      new Request('https://password-room.internal/configure', {
        method: 'POST',
        body: JSON.stringify({ action: 'configure', roomId, password, version }),
      }),
    );
    return response.ok;
  } catch (_) {
    return false;
  }
}

function randomBase64Url(size) {
  const bytes = new Uint8Array(size);
  crypto.getRandomValues(bytes);
  return base64UrlBytes(bytes);
}

function base64UrlBytes(value) {
  const bytes = new Uint8Array(value);
  let binary = '';
  for (const byte of bytes) binary += String.fromCharCode(byte);
  return btoa(binary).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/g, '');
}

function timingSafeEqual(first, second) {
  if (first.length !== second.length) return false;
  let difference = 0;
  for (let index = 0; index < first.length; index += 1) {
    difference |= first.charCodeAt(index) ^ second.charCodeAt(index);
  }
  return difference === 0;
}

function json(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json; charset=utf-8' },
  });
}
