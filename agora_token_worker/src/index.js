import { voicePolicy, kickVoiceSession, buildVoiceToken, VOICE_TOKEN_TTL_SECONDS } from './voice_policy.js';
import { handleAccountDeletion } from './account_deletion.js';
import {
  commitFirestoreWrites,
  deleteFirestoreDocument,
  firestoreDocumentName,
  listFirestoreDocuments,
  patchFirestoreDocument,
  queryFirestoreDocuments,
  readFirestoreDocument,
  serviceAccountAccessToken,
  writeFirestoreDocument,
} from './firestore_admin.js';
import { resolveDeviceOutcome } from './moderation_outcome.js';
import { planBannedOwnerExit } from './banned_owner_outcome.js';
import { ApplicationPresenceObject } from './application_presence.js';
import { appStatusFor } from './app_status.js';
import { MaintenanceControlObject } from './maintenance_control.js';
import { deliverMaintenanceBroadcast } from './fcm_notifications.js';
import { ReportEvidenceStore } from './report_evidence_store.js';
import { sweepExpiredBlocks } from './block_expiry_sweep.js';
import { sweepExpiredReports } from './report_retention.js';
import {
  deliverSupportTicketEmail,
  normalizeEmailSecret,
  resolveSupportFromAddress,
} from './support_email.js';

import {
  createPasswordRoom,
  configurePasswordRoom,
  unlockPasswordRoom,
  acceptRoomInvitation,
  openDoorForKnock,
  passwordJoinDecision,
  GUARD_KIND_ROOM,
  GUARD_KIND_USER,
  GUARD_OUTCOME_PROBE,
  GUARD_OUTCOME_VERIFY,
  GUARD_OUTCOME_SUCCEEDED,
} from './password_rooms.js';
import { RoomPresenceObject, deleteRoomDataFromFirestore } from './room_presence.js';
import { listOnlineDirectory, searchUserDirectory } from './user_directory.js';
import { moderateSocialConnection } from './social_moderation.js';
import { dispatchImportedGameRequest } from './imported_games/imported_games_registry.js';
import { resolveTicketReplyNotification } from './ticket_reply_notification.js';
import { resolveVoiceCallNotification } from './voice_call_notification.js';
import { resolveRoomMoveOfferNotification } from './room_move_notification.js';
import { corsOriginFor, response } from './http_helpers.js';
import { stripInternalHeaders } from './internal_headers.js';
import {
  hasRoomMembersHmacSecret,
  signRoomMembers,
} from './room_members_hmac.js';
import { handleAppStatus, handleAssetsManifest, handleAssetsControl, handleMaintenanceControl } from './maintenance_assets.js';
export { GoalballMatchObject } from './goalball_match.js';
export { NinetyNineMatchObject } from './ninety_nine_match.js';
export { NotificationDeliveryObject } from './notification_delivery.js';
export { RoomPasswordGuardObject } from './password_rooms.js';
export { ApplicationPresenceObject } from './application_presence.js';
export { RoomPresenceObject } from './room_presence.js';
export { MaintenanceControlObject } from './maintenance_control.js';
export { VoiceMessagesObject } from './voice_messages.js';
export { ReportEvidenceStore } from './report_evidence_store.js';
export * from './imported_games/imported_games_registry.js';

// --- حماية: ذاكرة مؤقتة وحدود معدل للتحقق من Firebase ومنع إساءة الاستخدام ---
const firebaseUserCache = new Map();
const rateLimitStore = new Map();
const FIREBASE_CACHE_TTL_MS = 5 * 60 * 1000;

/// **لا قائمة بريد مشرفين بعد اليوم.** كان هنا مسار تمهيدي ببريدي مالكين
/// يمنح الإشراف في `verifyFirebaseUser` ويحميهما من الحظر، وحُذف في
/// المرحلة الأمنية الأولى مع نظيريه في قواعد Firestore والعميل: الإشراف
/// من حقل `role` في وثيقة المستخدم أو وثيقة جهاز مصرّحة مربوطة بصاحبها،
/// لا من بريد مكتوب في الشيفرة. بوابة النشر في
/// `docs/SECURITY_DEPLOYMENT_GATES_AR.md` بالمستودع.

function checkRateLimit(key, max, windowMs) {
  const now = Date.now();
  const entry = rateLimitStore.get(key);
  if (!entry || now - entry.windowStart > windowMs) {
    rateLimitStore.set(key, { count: 1, windowStart: now });
    if (rateLimitStore.size > 1000) {
      const firstKey = rateLimitStore.keys().next().value;
      rateLimitStore.delete(firstKey);
    }
    return true;
  }
  if (entry.count >= max) return false;
  entry.count += 1;
  return true;
}

/// يُعيد بناء طلب رفع الدليل بحمولة **يُعاد فيها كتابة `reporterId`** من الرمز
/// المُتحقَّق منه.
///
/// **ولماذا لا يُمرَّر طلب العميل كما هو:** المخزن يقبل `reporterId` من الجسم.
/// ولو وصل الجسم كما أرسله العميل لأمكن لمُبلِّغ أن يكتب فيه معرّف شخص آخر
/// (أو يتركه فارغاً) فيُنسب الدليل إلى غير صاحبه، فيصير الدليل نفسه غير موثوق.
/// فنسلبه من العميل ونكتبه من الهوية — وهذا **تحقّق لا تفضيل**، لأن الرمز هو
/// الشيء الوحيد الذي لا يستطيع العميل تزويره.
///
/// **وإن كان الجسم تالفاً نرفض** بدل أن نمضي بحمولة فارغة، لأن المضي يخزّن
/// دليلاً بلا معرّف صاحب.
async function withEvidenceOwner(request, uid) {
  let payload;
  try {
    payload = await request.json();
  } catch (_) {
    return new Request(request.url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({}),
    });
  }
  payload.reporterId = uid;
  return new Request(request.url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload),
  });
}

/// يُعيد بناء طلب رفع الرسالة الصوتية بـ`senderId` موثوق.
///
/// **ولا يُقبل ما يرسله العميل:** حقل `senderId` يُستبدل بمعرّف صاحب الرمز.
/// وهو الحقل نفسه الذي يُخزّنه الكائن ويُقارن به عند الحذف، فلو بقي من العميل
/// لأمكن لحساب أن يرفع مقطعاً منسوباً لغيره ثم يحذفه — أو أن يمنع صاحبه من
/// حذفه.
async function withVoiceSender(request, uid) {
  let payload;
  try {
    payload = await request.json();
  } catch (_) {
    payload = {};
  }
  payload.senderId = uid;
  return new Request(request.url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify(payload),
  });
}

const workerCore = {
  async fetch(request, env) {
    if (request.method === 'OPTIONS') {
      const origin = corsOriginFor(request, env);
      return new Response(null, { status: 204, headers: { 'Access-Control-Allow-Origin': origin, 'Access-Control-Allow-Headers': 'Authorization, Content-Type, X-Device-Fingerprint', 'Access-Control-Allow-Methods': 'GET, POST, OPTIONS', 'Vary': 'Origin' } });
    }
    const url = new URL(request.url);
    if (url.pathname === '/health' && request.method === 'GET') {
      return response({ status: 'ok' });
    }
    if (url.pathname === '/v1/app/status' && request.method === 'GET') {
      return handleAppStatus(request, env, url);
    }
    if (url.pathname === '/v1/app/assets-manifest' && request.method === 'GET') {
      return handleAssetsManifest(env);
    }
    if (url.pathname === '/v1/admin/moderate-user' && request.method === 'POST') {
      return handleModerateUser(request, env);
    }
    // **مكنسة الغرف الخاملة كانت مفتوحة لأي مستخدم مسجّل:**
    // كان الشرط هنا `if (!firebaseUser)` وحده، فلا فحص لدور المشرف أصلاً — أي
    // عضو عادي يستطيع تشغيل مسح دوري على كل الغرف. والفحص الآن ثلاثي: حدّ
    // المعدل، ثم الهوية، ثم الصلاحية.
    if (url.pathname === '/v1/admin/sweep-rooms' && request.method === 'POST') {
      const firebaseUser = await verifyFirebaseUser(request, env);
      // `rateLimited` كائن صحيح منطقياً بلا `uid`، فيمرّ من `if (!firebaseUser)`
      // ويُكمل الطلب بهوية مجهولة. لذلك يُفحص صراحةً قبل فحص الهوية.
      if (firebaseUser?.rateLimited) return response({ error: 'rate_limited' }, 429, request, env);
      if (!firebaseUser || !firebaseUser.uid) return response({ error: 'unauthenticated' }, 401, request, env);
      if (!firebaseUser.isAdmin) return response({ error: 'forbidden' }, 403, request, env);
      await sweepStaleRooms(env);
      return response({ status: 'swept' }, 200, request, env);
    }
    if (url.pathname === '/v1/admin/maintenance' && (request.method === 'POST' || request.method === 'GET')) {
      return handleMaintenanceControl(request, env, verifyFirebaseUser);
    }
    if (url.pathname === '/v1/admin/assets' && request.method === 'POST') {
      return handleAssetsControl(request, env);
    }
    if (url.pathname === '/v1/support/ticket' && request.method === 'POST') {
      return handleSupportTicket(request, env);
    }
    if (url.pathname === '/v1/account/delete' && request.method === 'POST') {
      const firebaseUser = await verifyFirebaseUser(request, env);
      // الحارس الموحّد: `rateLimited` أولاً، فهو كائن بلا `uid` يمرّ من فحص
      // `!firebaseUser` فيُكمل الطلب بهوية مجهولة.
      if (firebaseUser?.rateLimited) {
        return response({ error: 'rate_limited' }, 429);
      }
      if (!firebaseUser || !firebaseUser.uid) {
        return response({ error: 'unauthenticated' }, 401);
      }
      return handleAccountDeletion(request, env, firebaseUser);
    }
    if (url.pathname === '/v1/social/moderate' && request.method === 'POST') {
      const firebaseUser = await verifyFirebaseUser(request, env);
      if (firebaseUser?.rateLimited) return response({ error: 'rate_limited' }, 429);
      if (!firebaseUser || !firebaseUser.uid) return response({ error: 'unauthenticated' }, 401);
      const result = await moderateSocialConnection(request, env, firebaseUser);
      return response(result.body, result.status);
    }
    if (url.pathname === '/v1/notifications/device' && request.method === 'POST') {
      return handleNotificationDevice(request, env);
    }
    if (url.pathname === '/v1/notifications/trigger' && request.method === 'POST') {
      return handleNotificationTrigger(request, env);
    }
    if (url.pathname === '/v1/voice-messages/upload' && request.method === 'POST') {
      const firebaseUser = await verifyFirebaseUser(request, env);
      if (firebaseUser?.rateLimited) return response({ error: 'rate_limited' }, 429);
      if (!firebaseUser || !firebaseUser.uid) return response({ error: 'unauthenticated' }, 401);
      const doId = env.VOICE_MESSAGES.idFromName('global_voice_storage');
      const doStub = env.VOICE_MESSAGES.get(doId);
      // **المرسل يُكتب من الرمز لا من الجسم:** كان الطلب يُمرَّر كما هو، فحقل
      // `senderId` يأتي من العميل. وحقلٌ يكتبه العميل لا يصلح أساساً لصلاحية
      // حذف المقطع (المسار الجديد أدناه). نُعيد بناء الحمولة بنفس نمط
      // `withEvidenceOwner`.
      const doRes = await doStub.fetch(await withVoiceSender(request, firebaseUser.uid));
      const data = await doRes.json();
      if (data.ok) {
        return response({
          ok: true,
          id: data.id,
          durationMs: data.durationMs,
          url: `https://gameplanet-agora-token.oussamma6767.workers.dev/v1/voice-messages/${data.id}.m4a`,
        });
      }
      return response(data, doRes.status);
    }
    // ── حذف مقطع صوتي رفعه صاحبه ─────────────────────────────────────────
    //
    // **لماذا يوجد هذا المسار:** إرسال الرسالة الصوتية يرفع المقطع **قبل**
    // معاملة Firestore، لأن المعاملة تحتاج رابطاً جاهزاً. فإن فشلت المعاملة
    // (صداقة غير مقبولة، حظر، تعارض كتابة) بقي المقطع على الخادم سبعة أيام
    // بلا رسالة تشير إليه — صوت شخص أرسل ولم تُقبل رسالته، يبقى قابلاً
    // للسماع لمن عرف المعرّف.
    //
    // **والصلاحية للمرسل وحده:** الكائن يتحقق أن `senderId` المخزَّن هو طالب
    // الحذف. ولو لم يُتحقَّق لصار أي حساب مسجّل قادراً على محو صوت غيره.
    if (url.pathname.startsWith('/v1/voice-messages/') && request.method === 'DELETE') {
      const firebaseUser = await verifyFirebaseUser(request, env);
      if (firebaseUser?.rateLimited) return response({ error: 'rate_limited' }, 429);
      if (!firebaseUser || !firebaseUser.uid) return response({ error: 'unauthenticated' }, 401);
      const doId = env.VOICE_MESSAGES.idFromName('global_voice_storage');
      const doStub = env.VOICE_MESSAGES.get(doId);
      const doRes = await doStub.fetch(
        new Request(request.url, {
          method: 'DELETE',
          headers: { 'X-Requester-Id': firebaseUser.uid },
        }),
      );
      const data = await doRes.json().catch(() => ({ ok: false }));
      return response(data, doRes.status);
    }
    if (url.pathname.startsWith('/v1/voice-messages/') && request.method === 'GET') {
      const doId = env.VOICE_MESSAGES.idFromName('global_voice_storage');
      const doStub = env.VOICE_MESSAGES.get(doId);
      return doStub.fetch(request);
    }
    // ── أدلة البلاغ ───────────────────────────────────────────────────────
    //
    // **الرفع موقوف على صاحب الحساب:** لا يقدر أحد أن يرفع دليلاً منسوباً
    // لغيره، لأن `reporterId` يُكتب من الرمز المُتحقَّق منه لا من جسم الطلب
    // (انظر التعليق عند بناء الحمولة أدناه).
    if (url.pathname === '/v1/report-evidence/upload' && request.method === 'POST') {
      const firebaseUser = await verifyFirebaseUser(request, env);
      if (firebaseUser?.rateLimited) return response({ error: 'rate_limited' }, 429);
      if (!firebaseUser || !firebaseUser.uid) return response({ error: 'unauthenticated' }, 401);
      const forwarded = await withEvidenceOwner(request, firebaseUser.uid);
      const doId = env.REPORT_EVIDENCE.idFromName('global_report_evidence');
      const doStub = env.REPORT_EVIDENCE.get(doId);
      // **لا نُمرّر طلب العميل كما هو:** نُعيد بناء الطلب بحمولة يُعاد فيها
      // كتابة `reporterId` من الرمز. ولو مرّرناه كما هو لاستطاع مُبلِّغ أن
      // يكتب `reporterId` لشخص آخر فينسب إليه دليلاً لم يرفعه.
      const doRes = await doStub.fetch(forwarded);
      return response(await doRes.json(), doRes.status);
    }
    // **القراءة للمشرف وحده:** هذا مقطع صوتي من محادثة خاصة بين طرفين، وكان
    // مسار الرسائل العادي يقدمه لكل من عرف المعرّف. فهنا الشرط صريح: هوية
    // صحيحة **و** دور مشرف، وإلا 403 ولا يُكشف حتى وجود المعرّف.
    if (url.pathname.startsWith('/v1/report-evidence/') && request.method === 'GET') {
      const firebaseUser = await verifyFirebaseUser(request, env);
      if (firebaseUser?.rateLimited) return response({ error: 'rate_limited' }, 429);
      if (!firebaseUser || !firebaseUser.uid) return response({ error: 'unauthenticated' }, 401);
      if (!firebaseUser.isAdmin) return response({ error: 'forbidden' }, 403);
      const doId = env.REPORT_EVIDENCE.idFromName('global_report_evidence');
      const doStub = env.REPORT_EVIDENCE.get(doId);
      return doStub.fetch(request);
    }
    // **وحذف الدليل كان ممنوعاً من الأمام: الكائن يعرف DELETE والموجّه لا
    // يمرّره.** فبقي كل مقطع مرفوعاً أبداً — حتى بعد حذف تذكرته — لأن
    // التعليق في المخزن يقول «التخلص منه مسؤولية حذف التذكرة»، وحذف التذكرة
    // لم يكن يملك طريقاً إلى هنا. والأثر تراكمي: كل بلاغ ملغى يترك مقاطعه.
    //
    // **ومن يحذف:** المشرف (لتنظيف تذكرة معالَجة)، أو المُبلِّغ نفسه (لأن
    // التخلي عن بلاغ قبل إرساله حقّه). والهوية تُمرَّر إلى الكائن في ترويسة
    // يكتبها الموجّه من الرمز المُتحقَّق منه — لا من جسم الطلب.
    if (url.pathname.startsWith('/v1/report-evidence/') && request.method === 'DELETE') {
      const firebaseUser = await verifyFirebaseUser(request, env);
      if (firebaseUser?.rateLimited) return response({ error: 'rate_limited' }, 429);
      if (!firebaseUser || !firebaseUser.uid) return response({ error: 'unauthenticated' }, 401);
      const doId = env.REPORT_EVIDENCE.idFromName('global_report_evidence');
      const doStub = env.REPORT_EVIDENCE.get(doId);
      const forwarded = new Request(request.url, {
        method: 'DELETE',
        headers: {
          'X-Requester-Id': firebaseUser.uid,
          'X-Requester-Admin': firebaseUser.isAdmin ? 'true' : 'false',
        },
      });
      const doRes = await doStub.fetch(forwarded);
      return response(await doRes.json(), doRes.status);
    }
    if (url.pathname === '/v1/rooms/password/create' && request.method === 'POST') {
      const firebaseUser = await verifyFirebaseUser(request, env);
      if (firebaseUser?.rateLimited) return response({ error: 'rate_limited' }, 429);
      if (!firebaseUser || !firebaseUser.uid) return response({ error: 'unauthenticated' }, 401);
      const result = await createPasswordRoom(request, env, firebaseUser);
      return response(result.body, result.status);
    }
    if (url.pathname === '/v1/rooms/password/configure' && request.method === 'POST') {
      const firebaseUser = await verifyFirebaseUser(request, env);
      if (firebaseUser?.rateLimited) return response({ error: 'rate_limited' }, 429);
      if (!firebaseUser || !firebaseUser.uid) return response({ error: 'unauthenticated' }, 401);
      const result = await configurePasswordRoom(request, env, firebaseUser);
      return response(result.body, result.status);
    }
    if (url.pathname === '/v1/rooms/password/unlock' && request.method === 'POST') {
      const firebaseUser = await verifyFirebaseUser(request, env);
      if (firebaseUser?.rateLimited) return response({ error: 'rate_limited' }, 429);
      if (!firebaseUser || !firebaseUser.uid) return response({ error: 'unauthenticated' }, 401);
      const result = await unlockPasswordRoom(request, env, firebaseUser);
      return response(result.body, result.status);
    }
    if (url.pathname === '/v1/rooms/password/join' && request.method === 'POST') {
      return handlePasswordRoomJoin(request, env);
    }
    if (url.pathname === '/v1/rooms/invitations/accept' && request.method === 'POST') {
      const firebaseUser = await verifyFirebaseUser(request, env);
      if (firebaseUser?.rateLimited) return response({ error: 'rate_limited' }, 429);
      if (!firebaseUser || !firebaseUser.uid) return response({ error: 'unauthenticated' }, 401);
      const result = await acceptRoomInvitation(request, env, firebaseUser);
      return response(result.body, result.status);
    }
    if (url.pathname === '/v1/rooms/open-door' && request.method === 'POST') {
      const firebaseUser = await verifyFirebaseUser(request, env);
      if (firebaseUser?.rateLimited) return response({ error: 'rate_limited' }, 429);
      if (!firebaseUser || !firebaseUser.uid) return response({ error: 'unauthenticated' }, 401);
      const result = await openDoorForKnock(request, env, firebaseUser);
      return response(result.body, result.status);
    }
    if (url.pathname === '/v1/rooms/cleanup-abandoned' && request.method === 'POST') {
      const firebaseUser = await verifyFirebaseUser(request, env);
      if (firebaseUser?.rateLimited) return response({ error: 'rate_limited' }, 429);
      if (!firebaseUser || !firebaseUser.uid) return response({ error: 'unauthenticated' }, 401);
      const result = await cleanupAbandonedRoom(request, env, firebaseUser);
      return response(result.body, result.status);
    }
    if (url.pathname === '/v1/rooms/presence' && request.method === 'POST') {
      return handleRoomPresence(request, env);
    }
    if (url.pathname === '/v1/app/presence' && request.method === 'POST') {
      return handleApplicationPresence(request, env);
    }
    if (url.pathname === '/v1/admin/rooms/purge-all' && (request.method === 'POST' || request.method === 'GET')) {
      return handlePurgeAllRooms(request, env, url);
    }
    if (url.pathname === '/v1/users/online' && request.method === 'GET') {
      return handleOnlineUserDirectory(request, env, url);
    }
    if (url.pathname === '/v1/users/search' && request.method === 'GET') {
      return handleUserSearch(request, env, url);
    }
    if (url.pathname.startsWith('/v1/goalball/') && request.method === 'GET') {
      return connectGoalball(request, env, url);
    }
    if (url.pathname.startsWith('/v1/ninety-nine/') && request.method === 'GET') {
      return connectNinetyNine(request, env, url);
    }
    const importedGameResponse = await dispatchImportedGameRequest(
      request,
      env,
      url,
      {
        verifyFirebaseUser: (request) => verifyFirebaseUser(request, env),
        verifyRoomMembership: (_request, roomId, uid) =>
          verifyRoomMembership(env, roomId, uid),
        verifyRoomOwner: (_request, roomId, uid) =>
          verifyRoomOwner(env, roomId, uid),
        verifyRoomGameManager: (_request, roomId, uid) =>
          verifyRoomGameManager(env, roomId, uid),
        readRoomMemberEligibility: (roomId) =>
          readRoomMemberEligibility(env, roomId),
        response,
      },
    );
    if (importedGameResponse != null) return importedGameResponse;
    if (url.pathname === '/v1/rooms/voice/enforce' && request.method === 'POST') {
      const actor = await verifyFirebaseUser(request, env);
      if (actor?.rateLimited) return response({ error: 'rate_limited' }, 429);
      if (!actor?.uid) return response({ error: 'unauthenticated' }, 401);
      const payload = await request.json().catch(() => ({}));
      const { roomId, userId } = payload;
      if (!isDocumentId(roomId) || !isDocumentId(userId)) return response({ error: 'invalid_request' }, 400);
      if (!await verifyRoomOwner(env, roomId, actor.uid)) return response({ error: 'owner_required' }, 403);
      if (!checkRateLimit(`voice-enforce:${actor.uid}`, 30, 60000)) return response({ error: 'rate_limited' }, 429);
      const policy = await voicePolicy(env, roomId, userId);
      if (policy.unavailable) return response({ error: 'firestore_unavailable' }, 503);
      if (policy.allowed && policy.canPublish) return response({ enforced: false, reason: 'no_restriction' });
      return response(await kickVoiceSession(env, roomId, userId));
    }

    if (url.pathname !== '/v1/agora/token' || request.method !== 'POST') {
      return response({ error: 'not_found' }, 404);
    }
    if (env.AGORA_COHOST_AUTH_ENABLED !== 'true') {
      console.warn('Agora service-side publish restrictions require Console Co-host Authentication and AGORA_COHOST_AUTH_ENABLED=true');
    }
    if (!env.AGORA_APP_CERTIFICATE) {
      return response({ error: 'server_not_configured' }, 503);
    }

    const firebaseUser = await verifyFirebaseUser(request, env);
    if (firebaseUser?.rateLimited) {
      return response({ error: 'rate_limited' }, 429, request, env);
    }
    if (!firebaseUser || !firebaseUser.uid) {
      return response({ error: 'unauthenticated' }, 401, request, env);
    }

    let payload;
    try {
      payload = await request.json();
    } catch (_) {
      return response({ error: 'invalid_request' }, 400);
    }
    const roomId = typeof payload.roomId === 'string' ? payload.roomId : '';
    if (!/^[A-Za-z0-9_-]{1,64}$/.test(roomId)) {
      return response({ error: 'invalid_room' }, 400, request, env);
    }

    if (!checkRateLimit(`agora:${firebaseUser.uid}`, 10, 60 * 1000)) {
      return response({ error: 'rate_limited' }, 429, request, env);
    }
    const policy = await voicePolicy(env, roomId, firebaseUser.uid);
    if (policy.unavailable) return response({ error: 'firestore_admin_not_configured' }, 503, request, env);
    if (!policy.allowed) return response({ error: 'room_membership_required' }, 403, request, env);
    const uid = await deterministicUid(firebaseUser.uid);
    const channelId = `gp_room_${roomId}`;
    const expiresInSeconds = VOICE_TOKEN_TTL_SECONDS;
    const cleanAppId = env.AGORA_APP_ID.trim();
    const cleanCert = env.AGORA_APP_CERTIFICATE.trim();
    const token = buildVoiceToken({ appId: cleanAppId, certificate: cleanCert,
      channelId, uid, canPublish: policy.canPublish });
    return response({
      appId: cleanAppId || "MISSING",
      channelId: channelId || "MISSING",
      uid: uid || 0,
      token: token || "MISSING",
      expiresAt: Math.floor(Date.now() / 1000) + expiresInSeconds,
      canPublish: policy.canPublish,
    });
  },
  async scheduled(event, env, ctx) {
    const scheduledTime = Number.isFinite(Number(event?.scheduledTime))
      ? Number(event.scheduledTime)
      : Date.now();
    const runHourlyMaintenance = new Date(scheduledTime).getUTCMinutes() < 5;
    const tasks = [
      cleanupExpiredRoomInvitations(env),
      sweepStaleRooms(env),
    ];
    if (runHourlyMaintenance) {
      tasks.push(sweepExpiredBlocks(env), sweepExpiredReports(env));
    }
    ctx.waitUntil(Promise.allSettled(tasks));
  },
};

/// سجلّ الإدارة (v12): كل طلب إلى `/v1/admin/*` يُسجَّل في `adminAuditLog`:
/// الوقت، المسار، الطريقة، النتيجة، ومن فعله (معرّف الحساب أو «رمز الصيانة»).
///
/// **ما لا يُسجَّل عمداً:** الرمز نفسه، ولا عنوان IP، ولا جسم الطلب كاملاً.
/// من جسم الإشراف يُحفظ فقط `userId` المستهدف و`action`.
/// **التسجيل لا يُفشل الطلب:** خطأ فيه يُبتلع، وإلا صار تعطّل السجلّ يعطّل
/// الإدارة. وقواعد Firestore ترفض أي قراءة/كتابة من العميل لهذه المجموعة.
async function recordAdminAction(env, request, pathname, status, requestCopy) {
  try {
    const authorization = request.headers.get('Authorization') || '';
    const supplied = authorization.startsWith('Bearer ')
      ? authorization.slice(7)
      : request.headers.get('X-GamePlanet-Admin-Token') || '';
    let actor = 'unknown';
    if (env.MAINTENANCE_ADMIN_TOKEN && supplied === env.MAINTENANCE_ADMIN_TOKEN) {
      actor = 'maintenance_token';
    } else {
      const user = await verifyFirebaseUser(request, env);
      if (user?.uid) actor = `uid:${user.uid}`;
    }
    const fields = {
      at: { timestampValue: new Date().toISOString() },
      path: { stringValue: pathname },
      method: { stringValue: request.method },
      status: { integerValue: String(status) },
      actor: { stringValue: actor },
    };
    if (requestCopy && pathname === '/v1/admin/moderate-user') {
      try {
        const body = await requestCopy.json();
        if (typeof body?.userId === 'string') fields.targetUserId = { stringValue: body.userId.slice(0, 128) };
        if (typeof body?.action === 'string') fields.action = { stringValue: body.action.slice(0, 64) };
      } catch (_) {}
    }
    await writeFirestoreDocument(env, `adminAuditLog/${crypto.randomUUID()}`, fields);
  } catch (_) {}
}

export default {
  async fetch(rawRequest, env, ctx) {
    // حدود عامة واحدة: لا ترويسة داخلية من العميل تعبر إلى أي موجّه أو
    // كائن. الترويسات الموثوقة يكتبها الموجّه بعد التحقق من الهوية.
    const request = stripInternalHeaders(rawRequest);
    const pathname = new URL(request.url).pathname;
    const isAdminRoute = pathname.startsWith('/v1/admin/') && request.method !== 'OPTIONS';
    const requestCopy = isAdminRoute ? request.clone() : null;
    let result;
    try {
      result = await workerCore.fetch(request, env);
    } catch (error) {
      // آخر خط دفاع: استثناء غير متوقع في أي مسار يعود JSON نظيفاً
      // برمز معلن، لا صفحة 500 خام من بيئة التشغيل تخفي السبب.
      // والسجلّ يحمل اسم الخطأ ومساره: 500 بلا أثر في السجلات عطلٌ
      // يستحيل تشخيصه (حدث في CI مرتين بلا أي دليل).
      console.error('internal_error', pathname, error?.name, error?.message);
      return response({ error: 'internal_error' }, 500, request, env);
    }
    if (isAdminRoute) {
      const task = recordAdminAction(env, requestCopy, pathname, result.status, requestCopy.clone());
      if (ctx && typeof ctx.waitUntil === 'function') ctx.waitUntil(task);
      else await task;
    }
    return result;
  },
  scheduled: workerCore.scheduled,
};

async function handleRoomPresence(request, env) {
  const firebaseUser = await verifyFirebaseUser(request, env);
  if (firebaseUser?.rateLimited) return response({ error: 'rate_limited' }, 429, request, env);
  if (!firebaseUser || !firebaseUser.uid) return response({ error: 'unauthenticated' }, 401, request, env);
  if (!env.ROOM_PRESENCE) return response({ error: 'presence_not_configured' }, 503);
  let payload;
  try {
    payload = await request.json();
  } catch (_) {
    return response({ error: 'invalid_request' }, 400);
  }
  const roomId = typeof payload.roomId === 'string' ? payload.roomId : '';
  if (!/^[A-Za-z0-9_-]{1,64}$/.test(roomId)) {
    return response({ error: 'invalid_room' }, 400);
  }
  const durableId = env.ROOM_PRESENCE.idFromName(roomId);
  const upstream = await env.ROOM_PRESENCE.get(durableId).fetch(
    new Request('https://room-presence.internal/update', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        roomId,
        userId: firebaseUser.uid,
        action: payload.action,
        restoreVoice: payload.restoreVoice === true,
      }),
    }),
  );
  const upstreamBody = await upstream.json().catch(() => ({ error: 'presence_failed' }));
  return response(upstreamBody, upstream.status);
}

async function handleApplicationPresence(request, env) {
  const firebaseUser = await verifyFirebaseUser(request, env);
  if (firebaseUser?.rateLimited) return response({ error: 'rate_limited' }, 429);
  if (!firebaseUser || !firebaseUser.uid) return response({ error: 'unauthenticated' }, 401);
  if (!env.APPLICATION_PRESENCE) {
    return response({ error: 'application_presence_not_configured' }, 503);
  }
  let payload;
  try {
    payload = await request.json();
  } catch (_) {
    return response({ error: 'invalid_request' }, 400);
  }
  const action = typeof payload.action === 'string' ? payload.action : '';
  const activeRoomId = typeof payload.activeRoomId === 'string'
    ? payload.activeRoomId
    : '';
  // `clearActiveRoom` **يجب** أن يُمرَّر: العميل يرسله في `heartbeat` عندما يعود
  // اللاعب للرئيسية وفي `disconnected`. إسقاطه هنا يعني أن الغرفة تُحفظ في
  // الكائن إلى الأبد فيبقى «متصل في حجر ورقة مقص» على شاشة أصدقائه وهو في
  // الرئيسية. كان يُسقَط فعلاً — ولا يُلاحظ من العميل لأن الطلب ينجح بـ200.
  const clearActiveRoom = payload.clearActiveRoom === true;
  const durableId = env.APPLICATION_PRESENCE.idFromName(firebaseUser.uid);
  const upstream = await env.APPLICATION_PRESENCE.get(durableId).fetch(
    new Request('https://application-presence.internal/update', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        userId: firebaseUser.uid,
        action,
        activeRoomId,
        clearActiveRoom,
      }),
    }),
  );
  const upstreamBody = await upstream.json().catch(() => ({ error: 'presence_failed' }));
  return response(upstreamBody, upstream.status);
}

async function handleOnlineUserDirectory(request, env, url) {
  const firebaseUser = await verifyFirebaseUser(request, env);
  if (firebaseUser?.rateLimited) return response({ error: 'rate_limited' }, 429);
  if (!firebaseUser || !firebaseUser.uid) return response({ error: 'unauthenticated' }, 401);
  const result = await listOnlineDirectory(
    env,
    firebaseUser.uid,
    url.searchParams.get('q') || '',
  );
  if (!result.configured || !result.ok) {
    return response({ error: 'directory_unavailable' }, 503);
  }
  return response({ users: result.users });
}

async function handleUserSearch(request, env, url) {
  const firebaseUser = await verifyFirebaseUser(request, env);
  if (firebaseUser?.rateLimited) return response({ error: 'rate_limited' }, 429);
  if (!firebaseUser || !firebaseUser.uid) return response({ error: 'unauthenticated' }, 401);
  const result = await searchUserDirectory(
    env,
    firebaseUser.uid,
    url.searchParams.get('q') || '',
  );
  if (!result.configured || !result.ok) {
    return response({ error: 'directory_unavailable' }, 503);
  }
  return response({ users: result.users });
}

/// تنظيف دفاعي للدعوات المنتهية حتى إن لم يفتح المستلم شاشة الدعوات.
async function cleanupExpiredRoomInvitations(env) {
  const now = Date.now();
  const cutoffIso = new Date(now).toISOString();
  const result = await queryFirestoreDocuments(env, {
    from: [{ collectionId: 'invitations' }],
    where: {
      fieldFilter: {
        field: { fieldPath: 'expiresAt' },
        op: 'LESS_THAN_OR_EQUAL',
        value: { timestampValue: cutoffIso },
      },
    },
    limit: 200,
  });
  if (!result.configured || !result.ok) return;
  await Promise.all(
    result.documents.map(async (document) => {
      const documentPath = String(document.name || '')
        .split('/documents/')[1];
      const expiresAt = document.fields?.expiresAt?.timestampValue;
      if (!documentPath || typeof expiresAt !== 'string' || Date.parse(expiresAt) > now) {
        return;
      }
      await deleteFirestoreDocument(env, documentPath);
    }),
  );
}

async function handleSupportTicket(request, env) {
  const resendApiKey = normalizeEmailSecret(env.RESEND_API_KEY);
  const supportRecipients = normalizeEmailSecret(env.SUPPORT_RECIPIENT_EMAIL)
    .split(',')
    .map((entry) => entry.trim())
    .filter(Boolean);
  if (!resendApiKey || supportRecipients.length === 0) {
    return response({ error: 'support_not_configured' }, 503, request, env);
  }
  const firebaseUser = await verifyFirebaseUser(request, env);
  if (firebaseUser?.rateLimited) {
    return response({ error: 'rate_limited' }, 429, request, env);
  }
  if (!firebaseUser || !firebaseUser.uid) {
    return response({ error: 'unauthenticated' }, 401, request, env);
  }
  if (!checkRateLimit(`support:${firebaseUser.uid}`, 3, 60 * 60 * 1000)) {
    return response({ error: 'rate_limited' }, 429, request, env);
  }
  let payload;
  try {
    payload = await request.json();
  } catch (_) {
    return response({ error: 'invalid_request' }, 400);
  }
  const type = typeof payload.type === 'string' ? payload.type : '';
  const subject = typeof payload.subject === 'string' ? payload.subject.trim() : '';
  const description = typeof payload.description === 'string' ? payload.description.trim() : '';
  const ticketId = typeof payload.ticketId === 'string' ? payload.ticketId.trim() : '';
  // **`reportUser` أُزيل نهائياً** بعد نقل الإبلاغ عن المستخدم إلى الملف
  // الشخصي، حيث يرفق صاحب البلاغ الدليل من محادثته نفسها. وإبقاؤه هنا يعني
  // مسارين للبلاغ الواحد: هذا بلا دليل، وذاك بدليل — فيتفرق البلاغ بين موضعين.
  const allowedTypes = new Set(['suggestion', 'appProblem', 'accountProblem']);
  // ── حدود التذكرة: السقف مضروب في اثنين لأن العدّ يختلف ──────────────────
  //
  // **الحدّ المعروض للمستخدم ٨٠ و١٥٠٠ حرفاً** (في `SupportTicket` في Dart،
  // ويقيس **نقاط الترميز**). وهنا `String.length` في JavaScript يقيس **وحدات
  // UTF-16**، والرمز خارج المستوى الأساسي (emoji) يشغل وحدتين. فلو كتبنا
  // 1500 هنا لكان الخادم يرفض وصفاً من ٨٠٠ رمز تعبيري مرّ من الشاشة بنجاح.
  //
  // **فالسقف ٢× = ٣٠٠٠ وحدة**، وهو يعلو أقصى ما يمكن أن ينتج عن ١٥٠٠ نقطة
  // ترميز، فيقبل الخادم كل ما قبله العميل ولا يبقى إلا منع الإغراق.
  // والحدّ الأدنى ٢٠ لا يحتاج مضاعفة: كل نصّ من ٢٠ نقطة ترميز له ٢٠ وحدة على
  // الأقل، فلا يُرفض نصّ صالح.
  if (
    !allowedTypes.has(type) ||
    subject.length < 1 ||
    subject.length > 160 ||
    description.length < 20 ||
    description.length > 3000 ||
    !/^[A-Za-z0-9_-]{8,80}$/.test(ticketId)
  ) {
    return response({ error: 'invalid_ticket' }, 400, request, env);
  }
  const senderEmail = typeof firebaseUser.email === 'string' ? firebaseUser.email.trim().toLowerCase() : '';
  // لا يسمح بانتحال email عبر payload؛ نستخدم فقط بريد المستخدم الموثق
  if (typeof payload.email === 'string' && payload.email.trim().toLowerCase() !== senderEmail) {
    // تجاهل محاولة انتحال صامتة، لا نستخدم payload.email
  }
  if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(senderEmail)) {
    return response({ error: 'missing_sender_email' }, 400, request, env);
  }
  const html = `
    <h2>تذكرة دعم جديدة — GamePlanet</h2>
    <p><strong>رقم التذكرة:</strong> ${escapeHtml(ticketId)}</p>
    <p><strong>النوع:</strong> ${escapeHtml(type)}</p>
    <p><strong>المستخدم:</strong> ${escapeHtml(firebaseUser.uid)}</p>
    <p><strong>البريد:</strong> ${escapeHtml(senderEmail)}</p>
    <p><strong>العنوان:</strong> ${escapeHtml(subject)}</p>
    <p><strong>الوصف:</strong><br>${escapeHtml(description).replace(/\n/g, '<br>')}</p>
  `;
  // الإرسال عبر Resend. التصنيف وإعادة المحاولة في `support_email.js` المُختبَر،
  // وهنا يبقى التفاعل مع الشبكة وحده.
  const delivery = await deliverSupportTicketEmail({
    configuredFrom: resolveSupportFromAddress(env),
    ticketId,
    log: console,
    send: async (from) => {
      const res = await fetch('https://api.resend.com/emails', {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${resendApiKey}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          from,
          to: supportRecipients,
          reply_to: senderEmail,
          subject: `[GamePlanet] ${subject}`,
          html,
        }),
      });
      // **نقرأ الجسم دائماً.** إسقاطه كان يجعل كل الأعطال تبدو عطلاً واحداً
      // غامضاً: لا نعرف أهو نطاق غير موثّق أم مفتاح منتهٍ أم حدّ استهلاك.
      const raw = await res.text().catch(() => '');
      return { ok: res.ok, status: res.status, raw };
    },
  });
  if (!delivery.ok) {
    return response({ error: delivery.code, resendStatus: delivery.status }, 502, request, env);
  }
  return response({ status: 'sent' }, 201, request, env);
}

/// يقتصر على رمز جهاز حساب صاحب الطلب. لا يسمح هذا المسار بإرسال Push أو
/// تعيين مستلم، لذلك لا يستطيع العميل إساءة استخدامه لإزعاج مستخدم آخر.
async function handleNotificationDevice(request, env) {
  const firebaseUser = await verifyFirebaseUser(request, env);
  if (firebaseUser?.rateLimited) return response({ error: 'rate_limited' }, 429, request, env);
  if (!firebaseUser || !firebaseUser.uid) return response({ error: 'unauthenticated' }, 401, request, env);
  if (!checkRateLimit(`device:${firebaseUser.uid}`, 10, 60 * 1000)) {
    return response({ error: 'rate_limited' }, 429, request, env);
  }
  let payload;
  try {
    payload = await request.json();
  } catch (_) {
    return response({ error: 'invalid_request' }, 400, request, env);
  }
  if (typeof payload.userId === 'string' && payload.userId !== firebaseUser.uid) {
    return response({ error: 'invalid_request' }, 400, request, env);
  }
  const token = typeof payload.token === 'string' ? payload.token.trim() : '';
  const enabled = payload.enabled === true;
  const language = typeof payload.language === 'string' ? payload.language : 'arabic';
  const platform = typeof payload.platform === 'string' ? payload.platform : '';
  if (!/^[A-Za-z0-9:_-]{20,4096}$/.test(token) || platform !== 'android') {
    return response({ error: 'invalid_device' }, 400, request, env);
  }
  if (!new Set(['arabic', 'english', 'french', 'spanish']).has(language)) {
    return response({ error: 'invalid_language' }, 400, request, env);
  }
  const tokenId = await sha256Base64Url(token);
  const devicePath = `users/${firebaseUser.uid}/privateDevices/${tokenId}`;
  const operation = enabled
    ? await writeFirestoreDocument(env, devicePath, {
        token: { stringValue: token },
        platform: { stringValue: platform },
        language: { stringValue: language },
        updatedAt: { timestampValue: new Date().toISOString() },
      })
    : await deleteFirestoreDocument(env, devicePath);
  console.log('notification_device_sync', JSON.stringify({
    configured: operation.configured,
    ok: operation.ok,
    upstreamStatus: operation.status || 0,
    platform,
    language,
    enabled,
  }));
  if (!operation.configured) {
    return response({ error: 'firestore_admin_not_configured' }, 503, request, env);
  }
  if (!operation.ok) {
    return response({
      error: 'device_update_failed',
      upstreamStatus: operation.status || 0,
    }, 502, request, env);
  }
  return response(null, 204, request, env);
}

async function handleNotificationTrigger(request, env) {
  const firebaseUser = await verifyFirebaseUser(request, env);
  if (firebaseUser?.rateLimited) return response({ error: 'rate_limited' }, 429);
  if (!firebaseUser || !firebaseUser.uid) return response({ error: 'unauthenticated' }, 401);
  if (!env.NOTIFICATION_DELIVERY) {
    return response({ error: 'notifications_not_configured' }, 503);
  }
  let payload;
  try {
    payload = await request.json();
  } catch (_) {
    return response({ error: 'invalid_request' }, 400);
  }
  const type = typeof payload.type === 'string' ? payload.type : '';
  const documentId = typeof payload.documentId === 'string' ? payload.documentId : '';
  const parentId = typeof payload.parentId === 'string' ? payload.parentId : '';
  if (!/^[A-Za-z0-9_-]{1,128}$/.test(documentId) ||
      !/^[A-Za-z0-9_-]{1,128}$/.test(parentId)) {
    return response({ error: 'invalid_notification_event' }, 400);
  }
  // **رفض غير المشرف قبل أي قراءة أو تسليم.** إشعار ردّ التذكرة للمشرف
  // وحده، فلا معنى لأن يمرّ طلب غير مشرف بقراءة Firestore أو كائن
  // التسليم أصلاً: أي عطل عابر في تلك الطبقات كان يحوّل الرفض النظيف
  // 403 إلى 500 (حدث في أول CI: بريد مالك غير موثَّق بلا دور حصل على
  // 500 بدل 403). الفحص نفسه موجود في `notificationEventFromFirestore`
  // دفاعاً ثانياً، لكن البوابة هنا تجعل الرفض مستقلاً عن سلامة ما بعدها.
  if (type === 'ticketReply' && firebaseUser.isAdmin !== true) {
    return response({ error: 'notification_not_allowed' }, 403);
  }
  let event;
  try {
    event = await notificationEventFromFirestore(
      env,
      firebaseUser.uid,
      firebaseUser.isAdmin === true,
      type,
      parentId,
      documentId,
    );
  } catch (_) {
    // عطل غير متوقع في قراءة الحدث: فشل مغلق برمز واضح، لا 500 خام
    // من المعالج الأعلى يخفي السبب عن العميل والسجلات معاً.
    return response({ error: 'notification_event_failed' }, 502);
  }
  if (!event.configured) return response({ error: 'firestore_admin_not_configured' }, 503);
  if (!event.value) return response({ error: 'notification_not_allowed' }, 403);
  let delivery;
  try {
    const durableId = env.NOTIFICATION_DELIVERY.idFromName(event.value.idempotencyKey);
    delivery = await env.NOTIFICATION_DELIVERY.get(durableId).fetch(
      new Request('https://notifications.internal/deliver', {
        method: 'POST',
        body: JSON.stringify(event.value),
      }),
    );
  } catch (_) {
    return response({ error: 'notification_delivery_failed' }, 502);
  }
  if (!delivery.ok) return response({ error: 'notification_delivery_failed' }, 502);
  return response(null, 204);
}

async function handlePasswordRoomJoin(request, env) {
  const firebaseUser = await verifyFirebaseUser(request, env);
  if (firebaseUser?.rateLimited) return response({ error: 'rate_limited' }, 429);
  if (!firebaseUser || !firebaseUser.uid) return response({ error: 'unauthenticated' }, 401);
  if (!env.ROOM_PASSWORD_GUARD) {
    return response({ error: 'password_rooms_not_configured' }, 503);
  }
  let payload;
  try {
    payload = await request.json();
  } catch (_) {
    return response({ error: 'invalid_request' }, 400);
  }
  const roomId = typeof payload.roomId === 'string' ? payload.roomId : '';
  const password = typeof payload.password === 'string' ? payload.password : '';
  // الحدّ ٦٤ لا ١٢٨: يجب أن يطابق `isRoomId` في حارس الغرفة حرفاً بحرف. لو
  // وسّعنا هنا وضيّقنا هناك لَعاد ردّ الحارس `invalid_password_room` على معرّف
  // غرفة غير صالح، ثم فسّرناه أدناه «كلمة مرور خاطئة» — أي اتهام اللاعب بخطأ
  // ليس خطأه. معرّفات الغرف الفعلية UUID (٣٦) أو معرّفات Firestore (٢٠).
  if (!/^[A-Za-z0-9_-]{1,64}$/.test(roomId)) {
    return response({ error: 'invalid_password_room' }, 400);
  }

  // حارسان مستقلان. لكل واحد دور واحد:
  //   `room:{id}`  → يملك السرّ فيتحقق من الكلمة، ويحمل سقف الغرفة (٣٠/٨د)
  //                  ومفتاح حظر عنوان الشبكة.
  //   `user:{uid}` → **عدّاد خالص** (٣/٨د) لا يقرأ Firestore ولا يمسّ السرّ.
  //
  // الترتيب مقصود: البروبات أرخص من التحقق. لو تحقّقنا من الكلمة قبل أن نسأل
  // «هل انتهى عدّاد اللاعب؟» لأكلنا قراءة Firestore كاملة على لاعب محجوب بلا
  // فائدة. ولو ردّت الغرفة قبل اللاعب لَأُعلن «الغرفة مزدحمة» على لاعب هو نفسه
  // المحجوب — تشويش في الرسالة لا في الحماية.
  //
  // **السرّ لا يُنسخ.** كان التحقق في حارس المستخدم قبل هذا الإصلاح، وهذا
  // مستحيل بعد فصل الحارسين: نسخة الرمز في حارس مستخدم لا يزوره أحد تبقى صالحة
  // بعد تغيير كلمة المرور — باب خلفي. موضع واحد للسرّ = إبطال فوري لا يشذّ عنه
  // أحد. لذلك `guardKind` و`outcome` يُرسَلان صراحةً: استخراجهما من اسم الكائن
  // يُكرّر منطق `idFromName` في موضعين يتباعدان بمرور الوقت.
  // انتبه: الأسماء الداخلية لا تُظلّل `request` (طلب المسار) ولا أي اسم خارجي —
  // تظليلها هنا كان سيمرّر عنوان الفتحة الأولى إلى كل نداء لاحق.
  const callGuard = async (
    name,
    guardKind,
    outcome,
    { withPassword = false, withIp = false } = {},
  ) => {
    const guardRequest = new Request('https://password-room.internal/join', {
      method: 'POST',
      body: JSON.stringify({
        roomId,
        userId: firebaseUser.uid,
        password: withPassword ? password : undefined,
        guardKind,
        outcome,
      }),
      headers: withIp ? ipForwardingHeaders(request) : undefined,
    });
    const stub = env.ROOM_PASSWORD_GUARD.get(env.ROOM_PASSWORD_GUARD.idFromName(name));
    return (await stub.fetch(guardRequest)).json().catch(() => ({ error: 'joinFailed' }));
  };

  // ١) بروب الغرفة: سقف الغرفة كاملة + حظر عنوان الشبكة.
  const roomProbe = await callGuard(`room:${roomId}`, GUARD_KIND_ROOM, GUARD_OUTCOME_PROBE);
  if (roomProbe.status === 'roomBlocked') {
    // سبب مختلف عن حدّ المستخدم: الغرفة كلها تحت ضغط، لا اللاعب بعينه.
    // الرسالة تُترجم في الواجهة من `error` لا من نص عربي جاهز.
    return response({ error: 'room_attempt_limit' }, 429);
  }
  if (roomProbe.error) {
    return response({ error: roomProbe.error }, 429);
  }

  // ٢) بروب اللاعب: هل استنفد حدّه (٣/٨د)؟
  const userProbe = await callGuard(`user:${firebaseUser.uid}`, GUARD_KIND_USER, GUARD_OUTCOME_PROBE);
  if (userProbe.status === 'blocked') {
    return response({ error: 'password_attempt_limit', attemptsRemaining: 0 }, 429);
  }
  if (userProbe.error) return response({ error: userProbe.error }, 429);

  // ٣أ) جهاز موثوق: أثبت كلمة المرور على هذه الغرفة سابقاً. لا نُعيد التحقق
  //     ولا نستهلك محاولة — وهذا ما يمنع الاختناق التام عند كل إعادة فتح
  //     للتطبيق من داخل الغرفة. التوثيق يسقط تلقائياً عند تغيير الكلمة.
  //
  //     **والاختصار آمن الآن لأن شرطه في الحارس ثلاثة لا واحد:** توثيق يخصّ
  //     هذا المستخدم بعينه (لا أثراً مشتركاً للغرفة)، مطابق للكلمة الحالية،
  //     **ووثيقة عضوية قائمة في Firestore**. فحين نُنهي الطلب هنا بلا
  //     `verifyJoin`، لا نُسقط إنشاء عضوية: العضوية موجودة أصلاً — وهذا هو
  //     معنى الشرط الثالث. وقبل الإصلاح كان `trusted` يُردّ لكل من يطرق
  //     الباب بمجرد أن يدخله شخص واحد بكلمة صحيحة، فلا يُفحص شيء ولا
  //     تُنشأ عضوية، ويظهر الغريب في الغرفة بلا وثيقة عضوية.
  if (roomProbe.status === 'trusted') {
    return response({ status: 'joined' }, 200);
  }

  // ٣) التحقق الفعلي في حارس الغرفة (موضع السرّ).
  const verified = await callGuard(`room:${roomId}`, GUARD_KIND_ROOM, GUARD_OUTCOME_VERIFY, {
    withPassword: true,
    withIp: true,
  });

  // ٤) أخبر عدّاد اللاعب بالنتيجة. فشل النداء لا يُفسد الردّ: الكائن سليم
  //    ويُعاد بناؤه في النداء التالي، والأسوأ أن يتحرك العدّاد محاولة واحدة.
  //    `roomId` مطلوب حتى في مسح العدّاد: المفتاح يخصّ غرفة بعينها
  //    (`failed:{roomId}:user:{uid}`)، فنداء بلا غرفة يمسح مفتاحاً آخر.
  //
  //    القرار نفسه دالة حرّة خالصة (`passwordJoinDecision`) لتُختبَر بلا
  //    Cloudflare: كان «رمز خارج المدى» يعود ٤٢٩ فيُترجم في الواجهة «تعذر
  //    التحقق … تحقق من الإنترنت» — أي إخبار اللاعب بمشكلة شبكة لا وجود لها.
  const decision = passwordJoinDecision(verified);
  if (decision.outcome === 'joined') {
    await callGuard(`user:${firebaseUser.uid}`, GUARD_KIND_USER, GUARD_OUTCOME_SUCCEEDED)
      .catch(() => ({}));
    return response({ status: 'joined' }, 200);
  }
  if (decision.outcome === 'incorrectPassword') {
    const counted = await callGuard(`user:${firebaseUser.uid}`, GUARD_KIND_USER, 'failed')
      .catch(() => ({ attemptsRemaining: 0 }));
    return response({
      error: 'incorrect_password',
      attemptsRemaining: counted.attemptsRemaining ?? 0,
    }, 403);
  }
  return response({ error: decision.error }, decision.httpStatus);
}

/// Tells the guard which address is knocking: the CF header is set by the edge
/// and cannot be spoofed; the fallback is only for local/dev runs.
function ipForwardingHeaders(request) {
  const ip = request.headers.get('CF-Connecting-IP')
    || request.headers.get('X-Forwarded-For');
  return ip ? { 'CF-Connecting-IP': ip } : {};
}

// **`isAdmin` يُمرَّر صراحةً لا يُقرأ من نطاق المستدعي.** كانت الدالة تشير
// إلى `firebaseUser` — متغيّرٌ موجود في `handleNotificationTrigger` لا في
// نطاقها هي — فأي طلب `ticketReply` كان يرمي `ReferenceError` ويُسقط الطلب
// كله بـ500: وُلدت الميزة ميتة ولم يصل إشعار ردّ إدارةٍ إلى لاعب قط. والدرس:
// ما تستخدمه الدالة يدخل من توقيعها، فالمراجعة والاختبار يمسكانه.
async function notificationEventFromFirestore(env, senderId, isAdmin, type, parentId, documentId) {
  if (type === 'directMessage') {
    if (!/^[A-Za-z0-9_-]{1,128}$/.test(parentId) || !/^[A-Za-z0-9_-]{1,128}$/.test(documentId)) {
      return { configured: true, value: null };
    }
    let document = await readFirestoreDocument(
      env,
      `conversations/${parentId}/messages/${documentId}`,
    );
    if (!document.configured) return { configured: false, value: null };
    if (!document.ok || !document.data) {
      await new Promise((resolve) => setTimeout(resolve, 300));
      document = await readFirestoreDocument(
        env,
        `conversations/${parentId}/messages/${documentId}`,
      );
      if (!document.configured) return { configured: false, value: null };
      if (!document.ok || !document.data) {
        await new Promise((resolve) => setTimeout(resolve, 600));
        document = await readFirestoreDocument(
          env,
          `conversations/${parentId}/messages/${documentId}`,
        );
        if (!document.configured) return { configured: false, value: null };
      }
    }
    // تحقق أن parentId يطابق المسار الفعلي للوثيقة
    const docName = document.data?.name || '';
    if (docName && !docName.includes(`conversations/${parentId}/messages/${documentId}`)) {
      return { configured: true, value: null };
    }
    const fields = document.data?.fields;
    const recipientId = fields?.recipientId?.stringValue;
    if (!document.ok || fields?.senderId?.stringValue !== senderId ||
        typeof recipientId !== 'string' || recipientId.length === 0) {
      return { configured: true, value: null };
    }
    return {
      configured: true,
      value: {
        idempotencyKey: `message:${parentId}:${documentId}`,
        type: 'directMessage',
        recipientId,
          data: {
            type: 'directMessage',
            peerId: senderId,
            senderDisplayName: fields?.senderDisplayName?.stringValue ?? 'مستخدم',
            messageBody: fields?.body?.stringValue ?? '',
          },
      },
    };
  }
  if (type === 'roomMessage') {
    if (!/^[A-Za-z0-9_-]{1,64}$/.test(parentId)) {
      return { configured: true, value: null };
    }
    const document = await readFirestoreDocument(
      env,
      `rooms/${parentId}/messages/${documentId}`,
    );
    if (!document.configured) return { configured: false, value: null };
    const docName = document.data?.name || '';
    if (docName && !docName.includes(`rooms/${parentId}/messages/${documentId}`)) {
      return { configured: true, value: null };
    }
    const fields = document.data?.fields;
    const senderIdField = fields?.senderId?.stringValue;
    const messageBody = fields?.body?.stringValue;
    const senderDisplayName = fields?.senderDisplayName?.stringValue;
    if (!document.ok || typeof senderIdField !== 'string' ||
        typeof messageBody !== 'string' || messageBody.length === 0 ||
        senderIdField !== senderId) {
      return { configured: true, value: null };
    }
    // v12: السطر `const senderId = senderIdField;` حُذف. كان يُعرِّف `senderId`
    // داخل الكتلة نفسها فيحجب معامل الدالة، فالمقارنة أعلاه كانت تقرأه قبل
    // تعريفه (ReferenceError) وكل إشعار رسالة غرفة يسقط بـ500. القيمتان متساويتان
    // بعد المقارنة، فيكفي المعامل.
    const [room, members] = await Promise.all([
      readFirestoreDocument(env, `rooms/${parentId}`),
      listFirestoreDocuments(env, `rooms/${parentId}/members`),
    ]);
    if (!room.configured || !members.configured) {
      return { configured: false, value: null };
    }
    if (!room.ok || !members.ok) return { configured: true, value: null };
    const recipientIds = members.documents
      .map((member) => {
        const explicitId = member.fields?.userId?.stringValue;
        if (typeof explicitId === 'string' && explicitId.length > 0) {
          return explicitId;
        }
        const segments = typeof member.name === 'string'
          ? member.name.split('/')
          : [];
        return segments.at(-1) ?? '';
      })
      .filter((id) => typeof id === 'string' && id.length > 0 && id !== senderId);
    if (recipientIds.length === 0) return { configured: true, value: null };
    return {
      configured: true,
      value: {
        idempotencyKey: `room-message:${parentId}:${documentId}`,
        type: 'roomMessage',
        recipientIds,
        data: {
          type: 'roomMessage',
          roomId: parentId,
          roomName: room.data?.fields?.name?.stringValue ?? '',
          senderDisplayName: senderDisplayName ?? 'مستخدم',
          messageBody,
        },
      },
    };
  }
  if (type === 'roomMoveOffer') {
    if (!/^[A-Za-z0-9_-]{1,128}$/.test(parentId) ||
        !/^[A-Za-z0-9_-]{1,128}$/.test(documentId)) {
      return { configured: true, value: null };
    }
    const [offer, members] = await Promise.all([
      readFirestoreDocument(
        env,
        `rooms/${parentId}/moveOffers/${documentId}`,
      ),
      listFirestoreDocuments(env, `rooms/${parentId}/members`),
    ]);
    if (!offer.configured || !members.configured) {
      return { configured: false, value: null };
    }
    if (!offer.ok || !members.ok) return { configured: true, value: null };
    const fields = offer.data?.fields;
    const expiresAtRaw = fields?.expiresAt?.timestampValue;
    const expiresAtMs = typeof expiresAtRaw === 'string'
      ? Date.parse(expiresAtRaw)
      : NaN;
    const memberIds = members.documents.map((member) => {
      const explicitId = member.fields?.userId?.stringValue;
      if (typeof explicitId === 'string' && explicitId.length > 0) {
        return explicitId;
      }
      const segments = typeof member.name === 'string'
        ? member.name.split('/')
        : [];
      return segments.at(-1) ?? '';
    });
    const decision = resolveRoomMoveOfferNotification({
      type,
      senderId,
      offerDocumentOk: offer.ok === true,
      roomId: parentId,
      offerId: documentId,
      initiatorId: fields?.initiatorId?.stringValue,
      initiatorName: fields?.initiatorName?.stringValue,
      targetRoomId: fields?.targetRoomId?.stringValue,
      targetRoomName: fields?.targetRoomName?.stringValue,
      targetRoomType: fields?.targetRoomType?.stringValue,
      expiresAtMs,
      recipientIds: memberIds,
      nowMs: Date.now(),
    });
    if (!decision.allowed) return { configured: true, value: null };
    return {
      configured: true,
      value: {
        idempotencyKey: decision.idempotencyKey,
        type: 'roomMoveOffer',
        recipientIds: decision.recipientIds,
        data: decision.data,
      },
    };
  }
  if (type === 'roomInvitation') {
    const document = await readFirestoreDocument(env, `invitations/${documentId}`);
    if (!document.configured) return { configured: false, value: null };
    const fields = document.data?.fields;
    const recipientId = fields?.recipientId?.stringValue;
    const roomId = fields?.roomId?.stringValue;
    const senderDisplayName = fields?.senderDisplayName?.stringValue;
    const status = fields?.status?.stringValue;
    const expiresAt = fields?.expiresAt?.timestampValue;
    const hasExpired = typeof expiresAt === 'string' && Date.parse(expiresAt) <= Date.now();
    // تحقق أن parentId يطابق roomId الخاص بالدعوة إذا أرسل
    if (parentId && roomId && parentId !== roomId && parentId !== 'invitations') {
      return { configured: true, value: null };
    }
    if (!document.ok || fields?.senderId?.stringValue !== senderId ||
        status !== 'pending' || hasExpired || typeof recipientId !== 'string' ||
        typeof roomId !== 'string' || roomId.length === 0) {
      return { configured: true, value: null };
    }
    return {
      configured: true,
      value: {
        idempotencyKey: `invite:${documentId}`,
        type: 'roomInvitation',
        recipientId,
        data: {
          type: 'roomInvitation',
          invitationId: documentId,
          roomId,
          // اسم المُرسِل ضروري لأن الإعلان الأمامي (foreground) يعرضه للاعب،
          // وكان غيابه يجعل الرسالة عامة بلا اسم صديق — تراجع وصولي للكفيف.
          ...(senderDisplayName ? { senderDisplayName } : {}),
        },
      },
    };
  }
  if (type === 'friendRequest') {
    if (!/^[A-Za-z0-9_-]{1,128}$/.test(documentId)) {
      return { configured: true, value: null };
    }
    let document = await readFirestoreDocument(
      env,
      `friendships/${documentId}`,
    );
    if (!document.configured) return { configured: false, value: null };
    if (!document.ok || !document.data) {
      await new Promise((resolve) => setTimeout(resolve, 300));
      document = await readFirestoreDocument(
        env,
        `friendships/${documentId}`,
      );
      if (!document.configured) return { configured: false, value: null };
    }
    const fields = document.data?.fields;
    const status = fields?.status?.stringValue;
    const requestedBy = fields?.requestedBy?.stringValue;
    const requestedTo = fields?.requestedTo?.stringValue;
    if (!document.ok || requestedBy !== senderId ||
        status !== 'pending' || typeof requestedTo !== 'string' || requestedTo.length === 0) {
      return { configured: true, value: null };
    }
    const senderProfile = fields?.profiles?.mapValue?.fields?.[senderId]?.mapValue?.fields;
    const senderDisplayName = senderProfile?.displayName?.stringValue ?? 'مستخدم';
    return {
      configured: true,
      value: {
        idempotencyKey: `friend-request:${documentId}`,
        type: 'friendRequest',
        recipientId: requestedTo,
        data: {
          type: 'friendRequest',
          requestId: documentId,
          senderId,
          senderDisplayName,
        },
      },
    };
  }
  // ── رد الإدارة على تذكرة دعم ────────────────────────────────────────────
  //
  // **لماذا هذا النوع موجود:** كان النظام يكتب `adminReply` على التذكرة ويرد
  // العميل بلا إشعار إطلاقاً، فيظهر الرد للاعب **فقط إن فتح التطبيق**. ومن
  // أرسل بلاغاً وأغلق التطبيق لا يعلم أن الإدارة ردّت، فيفترض الإهمال ويتوقف
  // عن الإبلاغ — وهذا خراب صامت للثقة لا يظهر في أي إحصاء.
  //
  // **القرار مفصول في `ticket_reply_notification.js`** ليُختبَر بـ`node` بلا
  // بيئة Cloudflare (٣٥ حالة). وهنا **القراءة فقط** — والفرع الخطر
  // (`isAdmin`) يُفحَص في الدالة الخالصة **قبل** أي قراءة Firestore، لأن غير
  // المسؤول لا يجب أن يعرف حتى إن كان معرّف التذكرة صالحاً.
  if (type === 'ticketReply') {
    if (!isAdmin) {
      return { configured: true, value: null };
    }
    if (!/^[A-Za-z0-9_-]{1,128}$/.test(documentId)) {
      return { configured: true, value: null };
    }
    const document = await readFirestoreDocument(
      env,
      `supportTickets/${documentId}`,
    );
    if (!document.configured) return { configured: false, value: null };
    const fields = document.data?.fields;
    const decision = resolveTicketReplyNotification({
      isAdmin,
      ticketDocumentOk: document.ok === true,
      ownerId: fields?.ownerId?.stringValue,
      adminReply: fields?.adminReply?.stringValue,
      ticketSubject: fields?.subject?.stringValue,
      updatedAt: fields?.updatedAt?.timestampValue,
      documentId,
    });
    if (!decision.allowed) return { configured: true, value: null };
    return {
      configured: true,
      value: {
        idempotencyKey: decision.idempotencyKey,
        type: 'ticketReply',
        recipientId: decision.recipientId,
        data: {
          type: 'ticketReply',
          ticketId: documentId,
          // الموضوع يُرسَل ليُبنى منه نص الإشعار بلغة الجهاز في
          // `fcm_notifications.js`؛ ولا نُرسل نص الرد نفسه لأن الإشعار يظهر
          // على شاشة القفل، ونص تذكرة قد يحمل ما لا يصلح للعرض العلني.
          ...(decision.subject ? { ticketSubject: decision.subject } : {}),
        },
      },
    };
  }
  if (type === 'incomingCall' || type === 'callCanceled') {
    if (!/^[A-Za-z0-9_-]{1,128}$/.test(documentId)) {
      return { configured: true, value: null };
    }
    let document = await readFirestoreDocument(
      env,
      `voiceCalls/${documentId}`,
    );
    if (!document.configured) return { configured: false, value: null };
    if (!document.ok || !document.data) {
      await new Promise((resolve) => setTimeout(resolve, 300));
      document = await readFirestoreDocument(
        env,
        `voiceCalls/${documentId}`,
      );
      if (!document.configured) return { configured: false, value: null };
    }
    const fields = document.data?.fields;
    const decision = resolveVoiceCallNotification({
      type,
      senderId,
      callDocumentOk: document.ok === true,
      callerId: fields?.callerId?.stringValue,
      calleeId: fields?.calleeId?.stringValue,
      callerDisplayName: fields?.callerDisplayName?.stringValue,
      status: fields?.status?.stringValue,
      updatedAt: fields?.updatedAt?.timestampValue,
      documentId,
    });
    if (!decision.allowed) return { configured: true, value: null };
    return {
      configured: true,
      value: {
        idempotencyKey: decision.idempotencyKey,
        type,
        recipientId: decision.recipientId,
        dataOnly: true,
        data: decision.data,
      },
    };
  }
  return { configured: true, value: null };
}

async function verifyRoomMembership(env, roomId, uid) {
  let membership = await readFirestoreDocument(
    env,
    `rooms/${roomId}/members/${uid}`,
  );
  if (membership.configured && !membership.ok) {
    await new Promise((resolve) => setTimeout(resolve, 500));
    membership = await readFirestoreDocument(
      env,
      `rooms/${roomId}/members/${uid}`,
    );
  }
  return {
    configured: membership.configured,
    isMember: membership.ok,
  };
}

async function verifyRoomOwner(env, roomId, uid) {
  let room = await readFirestoreDocument(env, `rooms/${roomId}`);
  if (room.configured && !room.ok) {
    await new Promise((resolve) => setTimeout(resolve, 500));
    room = await readFirestoreDocument(env, `rooms/${roomId}`);
  }
  if (!room.configured || !room.ok) return false;
  return room.data?.fields?.ownerId?.stringValue === uid;
}

async function verifyRoomGameManager(env, roomId, uid) {
  let room = await readFirestoreDocument(env, `rooms/${roomId}`);
  if (room.configured && !room.ok) {
    await new Promise((resolve) => setTimeout(resolve, 500));
    room = await readFirestoreDocument(env, `rooms/${roomId}`);
  }
  if (!room.configured || !room.ok) return false;
  const ownerId = room.data?.fields?.ownerId?.stringValue ?? '';
  const gameManagerId = room.data?.fields?.gameManagerId?.stringValue ?? '';
  return ownerId === uid || (Boolean(gameManagerId) && gameManagerId === uid);
}

function isDocumentId(value) {
  return typeof value === 'string' && /^[A-Za-z0-9_-]{1,128}$/.test(value);
}

/// تنظيف غرفة مهجورة بطلب من مالكها.
/// يُستخدم عندما يفشل العميل في حذف الغرفة محليًا (بقاء وثيقة الغرفة)،
/// وهي الحالة التي تُنتج «غرفة شبح» تظهر للناس ولا تُحذف. نتأكد من الملكية
/// ومن عدم وجود أعضاء بشريين فعليين قبل الحذف، ثم نتحقق أن الوثيقة اختفت.
async function cleanupAbandonedRoom(request, env, firebaseUser) {
  let body = {};
  try {
    body = await request.json();
  } catch (_) {
    return { status: 400, body: { error: 'invalid_request' } };
  }
  const roomId = typeof body.roomId === 'string' ? body.roomId : '';
  if (!isDocumentId(roomId)) {
    return { status: 400, body: { error: 'invalid_room' } };
  }

  const room = await readFirestoreDocument(env, `rooms/${roomId}`);
  if (!room.configured) {
    return { status: 503, body: { error: 'firestore_unavailable' } };
  }
  // الغرفة غير موجودة أصلًا: هذا نجاح من وجهة نظر المستدعي.
  if (!room.ok) {
    return { status: 200, body: { status: 'already_deleted', roomId } };
  }
  const ownerId = room.data?.fields?.ownerId?.stringValue || '';
  const uid = firebaseUser.uid || '';
  if (ownerId !== uid) {
    // ليست غرفته: لا نسمح له بحذفها.
    return { status: 403, body: { error: 'owner_required' } };
  }

  // نتأكد أنه لم يبق عضو بشري حقيقي. نتحقق من العضوية الفعلية لا من العدّاد،
  // لأن العدّاد قد يكون مُصفّرًا بينما الأعضاء موجودون، أو العكس.
  const members = await listFirestoreDocuments(env, `rooms/${roomId}/members`, '');
  if (!members.ok) {
    return { status: 503, body: { error: 'membership_unavailable' } };
  }
  const otherHumans = (members.documents || []).filter((document) => {
    const pathName = typeof document.name === 'string' ? document.name : '';
    const memberId = pathName.split('/').pop();
    if (!memberId || memberId === uid) return false;
    return document.fields?.isBot?.booleanValue !== true;
  });
  if (otherHumans.length > 0) {
    // ما زال فيها بشر آخرون: لا نحذف الغرفة تحت أقدامهم.
    return {
      status: 409,
      body: { error: 'room_not_empty', remainingHumans: otherHumans.length },
    };
  }

  await deleteRoomDataFromFirestore(env, roomId);

  // التحقق النهائي: هل اختفت الوثيقة فعلًا؟
  const verification = await readFirestoreDocument(env, `rooms/${roomId}`);
  if (verification.configured && verification.ok) {
    console.error(`[cleanup-abandoned] room ${roomId} still exists after deletion`);
    return { status: 500, body: { error: 'room_delete_failed', roomId } };
  }
  console.log(`[cleanup-abandoned] room ${roomId} deleted for owner ${uid}`);
  return { status: 200, body: { status: 'deleted', roomId } };
}

async function readRoomMemberEligibility(env, roomId) {
  const result = await listFirestoreDocuments(env, `rooms/${roomId}/members`);
  if (!result.configured || !result.ok) {
    return { configured: result.configured, ok: false, members: [] };
  }
  const members = result.documents.map((document) => {
    const fields = document.fields || {};
    const pathName = typeof document.name === 'string' ? document.name : '';
    const uid = pathName.split('/').at(-1) || '';
    const booleanValue = (field) => field?.booleanValue === true;
    const role = fields.role?.stringValue;
    return {
      uid,
      displayName: fields.displayName?.stringValue || fields.name?.stringValue || uid,
      role: role || 'member',
      isListener: booleanValue(fields.isGameListener) || role === 'listener',
      isBot: booleanValue(fields.isBot),
    };
  }).filter((member) => /^[A-Za-z0-9_-]{1,128}$/.test(member.uid));
  return { configured: true, ok: true, members };
}

async function connectGoalball(request, env, url) {
  if (request.headers.get('Upgrade') !== 'websocket' || !env.GOALBALL_MATCH) {
    return response({ error: 'goalball_not_configured' }, 503);
  }
  const roomId = url.pathname.slice('/v1/goalball/'.length);
  if (!/^[A-Za-z0-9_-]{1,64}$/.test(roomId)) {
    return response({ error: 'invalid_room' }, 400);
  }
  const firebaseUser = await verifyFirebaseUser(request, env);
  if (firebaseUser?.rateLimited) return response({ error: 'rate_limited' }, 429);
  if (!firebaseUser || !firebaseUser.uid) return response({ error: 'unauthenticated' }, 401);
  const membership = await verifyRoomMembership(env, roomId, firebaseUser.uid);
  if (!membership.configured) {
    return response({ error: 'firestore_admin_not_configured' }, 503);
  }
  if (!membership.isMember) return response({ error: 'room_membership_required' }, 403);
  const room = await readFirestoreDocument(env, `rooms/${roomId}`);
  if (!room.configured) {
    return response({ error: 'firestore_admin_not_configured' }, 503);
  }
  const roomData = room.ok ? room.data : {};
  const ownerId = roomData.fields?.ownerId?.stringValue ?? '';
  const gameManagerId = roomData.fields?.gameManagerId?.stringValue ?? '';
  const isOwner = ownerId === firebaseUser.uid;
  const canManageGame = isOwner || (Boolean(gameManagerId) && gameManagerId === firebaseUser.uid);
  const roomMembers = await readRoomMemberEligibility(env, roomId);
  if (!roomMembers.configured || !roomMembers.ok) {
    return response({ error: 'firestore_members_not_available' }, 503);
  }
  const membersJson = JSON.stringify(roomMembers.members);
  // فشل مغلق: بلا سر HMAC مخصص لا اتصال، ولا بديل من شهادة Agora.
  // بوابة النشر: اضبط ROOM_MEMBERS_HMAC_KEY قبل نشر هذه الشيفرة.
  if (!hasRoomMembersHmacSecret(env)) {
    return response({ error: 'server_not_configured' }, 503);
  }
  const membersHmac = await signRoomMembers(env, {
    roomId,
    uid: firebaseUser.uid,
    membersJson,
  });
  const durableId = env.GOALBALL_MATCH.idFromName(roomId);
  return env.GOALBALL_MATCH.get(durableId).fetch(
    new Request('https://goalball.internal/connect', {
      headers: {
        Upgrade: 'websocket',
        'X-GamePlanet-User-Id': firebaseUser.uid,
        'X-GamePlanet-Is-Owner': String(isOwner),
        'X-GamePlanet-Can-Manage-Game': String(canManageGame),
        'X-GamePlanet-Room-Id': roomId,
        'X-GamePlanet-Room-Members': membersJson,
        'X-GamePlanet-Room-Members-Sig': membersHmac,
      },
    }),
  );
}

async function connectNinetyNine(request, env, url) {
  if (request.headers.get('Upgrade') !== 'websocket' || !env.NINETY_NINE_MATCH) {
    return response({ error: 'ninety_nine_not_configured' }, 503);
  }
  const roomId = url.pathname.slice('/v1/ninety-nine/'.length);
  if (!/^[A-Za-z0-9_-]{1,64}$/.test(roomId)) {
    return response({ error: 'invalid_room' }, 400);
  }
  const firebaseUser = await verifyFirebaseUser(request, env);
  if (firebaseUser?.rateLimited) return response({ error: 'rate_limited' }, 429);
  if (!firebaseUser || !firebaseUser.uid) return response({ error: 'unauthenticated' }, 401);
  const membership = await verifyRoomMembership(env, roomId, firebaseUser.uid);
  if (!membership.configured) return response({ error: 'firestore_admin_not_configured' }, 503);
  if (!membership.isMember) return response({ error: 'room_membership_required' }, 403);
  const room = await readFirestoreDocument(env, `rooms/${roomId}`);
  if (!room.configured) return response({ error: 'firestore_admin_not_configured' }, 503);
  const roomData = room.ok ? room.data : {};
  const ownerId = roomData.fields?.ownerId?.stringValue ?? '';
  const gameManagerId = roomData.fields?.gameManagerId?.stringValue ?? '';
  const isOwner = ownerId === firebaseUser.uid;
  const canManageGame = isOwner || (Boolean(gameManagerId) && gameManagerId === firebaseUser.uid);
  const roomMembers = await readRoomMemberEligibility(env, roomId);
  if (!roomMembers.configured || !roomMembers.ok) {
    return response({ error: 'firestore_members_not_available' }, 503);
  }
  const membersJson99 = JSON.stringify(roomMembers.members);
  if (!hasRoomMembersHmacSecret(env)) {
    return response({ error: 'server_not_configured' }, 503);
  }
  const membersHmac99 = await signRoomMembers(env, {
    roomId,
    uid: firebaseUser.uid,
    membersJson: membersJson99,
  });
  const durableId = env.NINETY_NINE_MATCH.idFromName(roomId);
  return env.NINETY_NINE_MATCH.get(durableId).fetch(
    new Request('https://ninety-nine.internal/connect', {
      headers: {
        Upgrade: 'websocket',
        'X-GamePlanet-User-Id': firebaseUser.uid,
        'X-GamePlanet-Is-Owner': String(isOwner),
        'X-GamePlanet-Can-Manage-Game': String(canManageGame),
        'X-GamePlanet-Room-Id': roomId,
        'X-GamePlanet-Room-Members': membersJson99,
        'X-GamePlanet-Room-Members-Sig': membersHmac99,
      },
    }),
  );
}

/// غلاف إعادة محاولة واحدة حول التحقق: عطل عابر في الشبكة أو التشفير
/// أثناء التحقق (حدث في أول CI: طلب غير مشرف سقط بـ500 خام بدل رفض
/// نظيف) لا يجب أن يُسقط الطلب كله ولا أن يمنح شيئاً. المحاولة الثانية
/// تنجح عادةً فيصل الرفض الصحيح (403 لغير المشرف)، وإن فشلت أيضاً
/// نعيد `null` — فشل مغلق 401، لا صلاحية ولا 500 غير مفسَّر.
async function verifyFirebaseUser(request, env) {
  // ثلاث محاولات بفاصل قصير: عطل شبكة عابر في بيئة مزدحمة (CI) قد
  // يصيب محاولتين متتاليتين، والثالثة بعد مهلة تنجح عادةً.
  for (let attempt = 0; attempt < 3; attempt += 1) {
    try {
      return await verifyFirebaseUserOnce(request, env);
    } catch (error) {
      console.error('verify_firebase_user_failed', attempt, error?.name, error?.message);
      if (attempt < 2) {
        await new Promise((resolve) => setTimeout(resolve, 150 * (attempt + 1)));
      }
    }
  }
  return null;
}

async function verifyFirebaseUserOnce(request, env) {
  const authorization = request.headers.get('Authorization') ?? '';
  let token = authorization.startsWith('Bearer ') ? authorization.slice(7) : '';
  if (!token) {
    try {
      const url = new URL(request.url);
      token = url.searchParams.get('token') || '';
    } catch (_) {}
  }
  if (!token || !env.FIREBASE_WEB_API_KEY) return null;

  const tokenHash = await sha256Base64Url(token);
  const cached = firebaseUserCache.get(tokenHash);
  if (cached && cached.expiresAt > Date.now()) {
    return { uid: cached.uid, email: cached.email, isAdmin: Boolean(cached.isAdmin) };
  }

  // حد معدل للطلبات غير المخزنة مؤقتاً لكل IP لتجنب إغراق Google Identity Toolkit
  const ip = request.headers.get('CF-Connecting-IP') || request.headers.get('X-Forwarded-For') || 'unknown';
  if (!checkRateLimit(`verify:${ip}`, 60, 60 * 1000)) return { rateLimited: true };

  try {
    const identityBase = env.FIREBASE_IDENTITY_BASE_URL || 'https://identitytoolkit.googleapis.com';
    const identityResponse = await fetch(
      `${identityBase}/v1/accounts:lookup?key=${env.FIREBASE_WEB_API_KEY}`,
      {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ idToken: token }),
      },
    );
    if (!identityResponse.ok) return null;
    const data = await identityResponse.json();
    const firebaseProfile = data.users?.[0];
    const uid = firebaseProfile?.localId;
    if (typeof uid !== 'string' || uid.length === 0) return null;
    const email = typeof firebaseProfile.email === 'string' ? firebaseProfile.email.trim().toLowerCase() : '';
    // الإشراف من حقل الدور وحده (ثم وثيقة الجهاز المربوطة أدناه).
    let isAdmin = false;
    {
      const userDoc = await readFirestoreDocument(env, `users/${uid}`);
      if (userDoc && userDoc.ok && userDoc.data?.fields?.role?.stringValue === 'admin') {
        isAdmin = true;
      }
    }
    if (!isAdmin) {
      const deviceFingerprint = request.headers.get('X-Device-Fingerprint') || '';
      if (deviceFingerprint) {
        const deviceDoc = await readFirestoreDocument(env, `adminDevices/${deviceFingerprint}`);
        if (deviceDoc && deviceDoc.ok && deviceDoc.data?.fields?.authorized?.booleanValue === true) {
          // **والوثيقة وحدها لا تكفي: لا بدّ أن تكون لك.**
          // كانت البصمة ترويسةً يرسلها العميل، فأي حساب يعرف بصمة جهاز
          // مشرف يرسلها فيصير مشرفاً — والبصمة ليست سرّاً: تُكتب في وثيقة
          // المستخدم، وتظهر في قائمة الأجهزة، وتُقرأ من أي نسخة من التطبيق.
          // فصار الشرط: الوثيقة مصرّحة **و** `userId` فيها هو صاحب التوكن.
          // ووثيقة بلا `userId` (أُنشئت يدوياً قبل هذا القيد) لا تمنح شيئاً؛
          // مخرج المالك عند القفل هو تحرير `role` من وحدة تحكم Firebase.
          const deviceUserId = deviceDoc.data?.fields?.userId?.stringValue;
          if (deviceUserId === uid) isAdmin = true;
        }
      }
    }
    const result = {
      uid,
      email,
      isAdmin,
    };
    firebaseUserCache.set(tokenHash, { uid: result.uid, email: result.email, isAdmin: result.isAdmin, expiresAt: Date.now() + FIREBASE_CACHE_TTL_MS });
    // تنظيف دوري بسيط
    if (firebaseUserCache.size > 1000) {
      const firstKey = firebaseUserCache.keys().next().value;
      firebaseUserCache.delete(firstKey);
    }
    return result;
  } catch (error) {
    // لا نبتلع الخطأ هنا: الغلاف أعلاه يعيد المحاولة مرة ثم يفشل مغلقاً.
    // أما الرمز غير الصالح فيعود `null` من مساراته الصريحة بلا استثناء،
    // فلا تُهدر إعادة محاولة على رفض حقيقي.
    throw error;
  }
}

/// يزيل المحظور من غرفته فوراً: يحذف وثيقة العضوية، ويُنقص العدّاد، ويكتب
/// الحدث في سجل الغرفة.
///
/// **ولماذا لا نكتفي بتصفير `activeRoomId`:** تصفيرُ الحقل يُصلح وثيقة
/// المستخدم ولا يُصلح الغرفة — فيبقى المحظور عضواً في قائمة الحاضرين،
/// ويبقى عدّاد الأعضاء يعدّه، ويبقى اسمه في «من في الغرفة» دقيقتين حتى
/// تنتهي مهلة الحضور. والحظر يعني «اخرج الآن» لا «اخرج بعد دقيقتين».
async function removeBannedUserFromRoom(env, roomId, uid, actorId) {
  if (typeof roomId !== 'string' || !roomId) return false;
  if (typeof uid !== 'string' || !uid) return false;
  const room = await readFirestoreDocument(env, `rooms/${roomId}`);
  if (!room.configured || !room.ok) return false;
  const fields = room.data?.fields ?? {};
  const count = Number(fields.memberCount?.integerValue ?? 0) || 0;
  const seq = Number(fields.roomLogSeq?.integerValue ?? 0) || 0;
  const now = new Date().toISOString();
  // **الاسم يُقرأ قبل حذف وثيقة العضو.** بعد الحذف لا يبقى ما ننطق منه،
  // فيقول السجل «حُظر أحدهم من الغرفة» ولو كان الاسم مكتوباً في الوثيقة التي
  // حذفناها للتوّ. وهذا أسوأ من غياب الاسم: يوهم أن الاسم غير معروف.
  const removedMember = await readFirestoreDocument(env, `rooms/${roomId}/members/${uid}`);
  const removedDisplayName =
    removedMember?.ok ? (removedMember.data?.fields?.displayName?.stringValue || 'مستخدم') : 'مستخدم';

  // ── المالك المحظور: لا يُترك مالكاً ولا تُترك غرفته معلّقة ──────────────
  //
  // **كان هنا `return false`.** والنيّة كانت سليمة: «لا تحذف وثيقة المالك
  // وإلا صارت الغرفة بلا مالك». لكن النتيجة كانت أسوأ من الحذف: المالك
  // المحظور يبقى مالكاً **حتى بعد أن مُنع من الدخول**، فيقود غرفة لا يستطيع
  // فتحها، ولا يستطيع أحد إدارتها أو حذفها. والغرفة تنتظر منبّه الكنس
  // (١٢٠ ثانية) — وإن كان هو العضو الوحيد فيها فلا منبّه أصلاً: تبقى معلّقة
  // باسمه إلى الأبد.
  //
  // **والحلّ ليس استثناءً بل مسارين معروفين في المشروع نفسه:**
  //   • لا عضو بشري آخر ⇒ الغرفة بلا معنى ⇒ تُحذف كاملةً الآن.
  //   • هناك عضو بشري ⇒ نقل الملكية فوراً (`reassignRoomOwnership`، نفس
  //     الدالة التي يستعملها الكنس) ثم حذف عضويته وإنقاص العدّاد.
  if (fields.ownerId?.stringValue === uid) {
    return removeBannedOwnerFromRoom(env, { roomId, fields, uid, actorId, count, seq, now });
  }

  const result = await commitFirestoreWrites(env, [
    { delete: firestoreDocumentName(env, `rooms/${roomId}/members/${uid}`) },
    {
      update: {
        name: firestoreDocumentName(env, `rooms/${roomId}`),
        fields: {
          memberCount: { integerValue: String(Math.max(0, count - 1)) },
          roomLogSeq: { integerValue: String(seq + 1) },
          updatedAt: { timestampValue: now },
        },
      },
      updateMask: { fieldPaths: ['memberCount', 'roomLogSeq', 'updatedAt'] },
    },
    // **والحدث يُكتب وإلا اختفى عضو بلا سبب.** السجل هو ما يقرؤه الحاضرون
    // ليعرفوا لماذا نقص العدد؛ وغيابه يجعل الحظر يبدو «مغادرة» كاذبة.
    {
      update: {
        name: firestoreDocumentName(env, `rooms/${roomId}/roomLog/${crypto.randomUUID()}`),
        fields: {
          seq: { integerValue: String(seq + 1) },
          type: { stringValue: 'memberBanned' },
          actorId: { stringValue: actorId || '' },
          actorName: { stringValue: '' },
          targetId: { stringValue: uid },
          // **والاسم محمول من وثيقة العضو قبل حذفها** — انظر `removedDisplayName`.
          targetName: { stringValue: removedDisplayName },
          occurredAt: { timestampValue: now },
          details: { mapValue: { fields: {} } },
        },
      },
      currentDocument: { exists: false },
    },
  ]);
  // **وإخراجه من كائن الحضور أيضاً.** حذف وثيقة العضوية يُخفيه من قوائم
  // Firestore، لكن `RoomPresenceObject` يحتفظ بعدّاد خاص به — ولو بقي فيه
  // لَظنّ المتصفّح الدوري أن الغرفة فيها عضو نشط فلا ينظّفها، ولَظهر اسمه
  // في «من في الغرفة» حتى انتهاء المهلة.
  await notifyRoomPresenceLeave(env, roomId, uid);
  return Boolean(result && result.ok);
}

/// ينقل غرفة المالك المحظور إلى عضو بشري آخر، أو يحذفها إن لم يبقَ أحد.
///
/// **ولماذا تُحذف الغرفة حين لا يبقى بشر:** البديل هو غرفة بلا مالك تُحسب
/// «نشطة» في كل إحصاء، ولا يستطيع حذفها أحد لأن الحذف يتطلّب مالكاً. والكنس
/// لا ينقذها: `reassignRoomOwnership` لا يجد خليفة، والحذف يشترط انتهاء
/// مهلة الخمول. فحذفها الآن هو الخروج الوحيد من حلقة مفرغة.
async function removeBannedOwnerFromRoom(env, { roomId, fields, uid, actorId, count, seq, now }) {
  const members = await listFirestoreDocuments(env, `rooms/${roomId}/members`);
  if (!members.ok) return false;
  const documents = members.documents || [];
  // **واسم المالك المحظور من وثيقة الغرفة** — لا من وثيقة العضو، فقد تكون
  // محذوفة أصلاً (مالك غادر وبقيت الغرفة باسمه).
  const removedDisplayName = fields.ownerDisplayName?.stringValue || 'مستخدم';
  // **القرار في دالّة خالصة** (`planBannedOwnerExit`) ليُختبر بلا بيئة
  // Cloudflare — وهذا الملف ينفّذ فقط، لا يقرّر.
  const plan = planBannedOwnerExit({ ownerId: uid, members: documents });

  if (plan.action === 'deleteRoom') {
    console.log(`[Moderation] Banned owner ${uid} was alone in ${roomId}; deleting room`);
    const removed = await deleteRoomDataFromFirestore(env, roomId);
    await notifyRoomPresenceLeave(env, roomId, uid);
    return Boolean(removed && removed.ok);
  }

  const successorId = plan.successorId;
  console.log(`[Moderation] Transferring ${roomId} from banned owner ${uid} to ${successorId}`);
  const reassigned = await reassignRoomOwnership(env, {
    roomId,
    roomFields: fields,
    members: documents,
    successorId,
    removedOwnerId: uid,
  });
  if (!reassigned) return false;

  // **العدّاد يُنقص فقط إن كان المالك معدوداً فعلاً.** المالك قد يملك غرفة
  // بلا وثيقة عضو (غادرها وبقيت باسمه)، وإنقاص العدّاد حينها يجعله يعدّ
  // ناقصاً عضواً لم يكن موجوداً — فيصير الخطأ في الاتجاه المعاكس.
  // **الرقم التسلسلي يبدأ مما استهلكه نقل الملكية.** الحدثان في المعاملة
  // نفسها، فلو أخذ كلٌّ منهما `seq + 1` لتعادلا واختلّ ترتيب السجل.
  const banSeq = (reassigned.logSeq ?? seq) + 1;
  const roomFields = {
    ...(plan.ownerHadMembership
      ? { memberCount: { integerValue: String(Math.max(0, count - 1)) } }
      : {}),
    roomLogSeq: { integerValue: String(banSeq) },
    updatedAt: { timestampValue: now },
  };
  const result = await commitFirestoreWrites(env, [
    {
      update: {
        name: firestoreDocumentName(env, `rooms/${roomId}`),
        fields: roomFields,
      },
      updateMask: { fieldPaths: Object.keys(roomFields) },
    },
    {
      update: {
        name: firestoreDocumentName(env, `rooms/${roomId}/roomLog/${crypto.randomUUID()}`),
        fields: {
          seq: { integerValue: String(seq + 1) },
          type: { stringValue: 'memberBanned' },
          actorId: { stringValue: actorId || '' },
          actorName: { stringValue: '' },
          targetId: { stringValue: uid },
          // **والاسم محمول من وثيقة العضو قبل حذفها** — انظر `removedDisplayName`.
          targetName: { stringValue: removedDisplayName },
          occurredAt: { timestampValue: now },
          details: {
            mapValue: {
              fields: {
                // **والحدث يقول إن الملكية انتقلت.** بدونه يقرأ الحاضرون
                // «عضو حُظر» فيظنّون الغرفة بلا مالك، ويبدأ كلٌّ منهم
                // يسأل من يديرها.
                ownershipTransferredTo: { stringValue: successorId },
              },
            },
          },
        },
      },
      currentDocument: { exists: false },
    },
  ]);
  await notifyRoomPresenceLeave(env, roomId, uid);
  return Boolean(result && result.ok);
}

/// يُخرج مستخدماً من عدّاد الحضور في `RoomPresenceObject` بلا حذف وثيقته.
///
/// **ولماذا `leave` لا `disconnected`:** `disconnected` تُبقي الاسم في العدّاد
/// بحالة `connectionLost` وتشغّل مؤقّت الاستعادة. والمحظور لا يعود، فإبقاؤه
/// «منقطعاً» يعني عدّاداً كاذباً ومؤقّتاً يعمل بلا سبب.
async function notifyRoomPresenceLeave(env, roomId, uid) {
  if (!env.ROOM_PRESENCE) return;
  try {
    const durableId = env.ROOM_PRESENCE.idFromName(roomId);
    await env.ROOM_PRESENCE.get(durableId).fetch(
      new Request('https://room-presence.internal/update', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ roomId, userId: uid, action: 'leave' }),
      }),
    );
  } catch (_) {
    // تعذّر الإبلاغ لا يُبطل الحظر: وثيقة العضوية حُذفت، والمهلة تكنس الاسم.
  }
}

async function handleModerateUser(request, env) {
  const firebaseUser = await verifyFirebaseUser(request, env);
  if (firebaseUser?.rateLimited) return response({ error: 'rate_limited' }, 429, request, env);
  if (!firebaseUser || !firebaseUser.uid) return response({ error: 'unauthenticated' }, 401, request, env);
  if (!firebaseUser.isAdmin) return response({ error: 'forbidden' }, 403, request, env);

  let payload;
  try {
    payload = await request.json();
  } catch (_) {
    return response({ error: 'invalid_request' }, 400, request, env);
  }
  const targetUserId = typeof payload.userId === 'string' ? payload.userId.trim() : '';
  const action = typeof payload.action === 'string' ? payload.action.trim() : '';
  if (!targetUserId || (action !== 'ban' && action !== 'unban' && action !== 'makeAdmin' && action !== 'removeAdmin')) {
    return response({ error: 'invalid_request' }, 400, request, env);
  }

  // ── حارس الهوية المستهدفة ────────────────────────────────────────────
  // **هنا لا في الواجهة.** شاشة تفاصيل البلاغ تعرض زرّ «حظر المُبلَّغ عنه»
  // لمعرّف يكتبه المُبلِّغ نفسه؛ فمستخدم خبيث يرفع بلاغاً عن حساب مشرف ثم
  // يُقنع مشرفاً آخر بالضغط. وإخفاء الزرّ إصلاحٌ للعرض لا للسلطة: هذا
  // المسار يُنادى بـHTTP مباشرة بلا واجهة. فالمنع في الخادم، وإخفاء الزرّ
  // في العميل تنبيهٌ للمشرف لا حماية.
  const targetDoc = await readFirestoreDocument(env, `users/${targetUserId}`);
  const targetFields = targetDoc && targetDoc.ok ? (targetDoc.data?.fields ?? {}) : {};
  const targetRole = targetFields.role?.stringValue || '';
  // v9: البريد والبصمة صارا في `users/{uid}/private/profile` (لا تُقرأ إلا
  // لصاحبها وللمشرف). الوثيقة العامة القديمة تبقى احتياطاً لحساب لم يُرحَّل.
  const targetPrivateDoc = await readFirestoreDocument(env, `users/${targetUserId}/private/profile`);
  const targetPrivate = targetPrivateDoc && targetPrivateDoc.ok ? (targetPrivateDoc.data?.fields ?? {}) : {};
  const targetEmail = (
    targetPrivate.email?.stringValue || targetFields.email?.stringValue || ''
  ).trim().toLowerCase();
  const targetFingerprint =
    targetPrivate.deviceFingerprint?.stringValue || targetFields.deviceFingerprint?.stringValue || '';
  const targetActiveRoomId = targetFields.activeRoomId?.stringValue || '';

  if (action === 'ban') {
    if (targetUserId === firebaseUser.uid) {
      return response({ error: 'cannot_ban_self' }, 400, request, env);
    }
    if (targetRole === 'admin') {
      return response({ error: 'cannot_ban_admin' }, 400, request, env);
    }
  }

  if (action === 'removeAdmin') {
    // **حارسا العزل، وكانا غائبين لأن قائمة البريد كانت مخرجاً دائماً.**
    // بلا قائمة، عزل الذات أو عزل آخر مشرف بالدور قفلٌ حقيقي لا يفتحه إلا
    // تحرير يدوي من وحدة تحكم Firebase. فالمنع هنا في الخادم لا الواجهة.
    if (targetUserId === firebaseUser.uid) {
      return response({ error: 'cannot_remove_own_admin' }, 400, request, env);
    }
    if (targetRole === 'admin') {
      let adminCount = 0;
      let pageToken = '';
      let listed = true;
      do {
        const page = await listFirestoreDocuments(env, 'users', pageToken);
        if (!page.ok) { listed = false; break; }
        for (const docEntry of page.documents) {
          if (docEntry.fields?.role?.stringValue === 'admin') adminCount += 1;
        }
        pageToken = page.nextPageToken || '';
      } while (pageToken);
      if (!listed) {
        // تعذّر العدّ ليس إذناً بالعزل: فشل مغلق.
        return response({ error: 'firestore_unavailable' }, 503, request, env);
      }
      if (adminCount <= 1) {
        return response({ error: 'cannot_remove_last_admin' }, 400, request, env);
      }
    }
  }

  if (action === 'makeAdmin' || action === 'removeAdmin') {
    const roleValue = action === 'makeAdmin' ? 'admin' : 'user';
    const patchRes = await patchFirestoreDocument(
      env,
      `users/${targetUserId}`,
      { role: { stringValue: roleValue } },
      ['role'],
    );
    if (!patchRes.ok) {
      return response({ error: 'firestore_update_failed' }, 500, request, env);
    }
    // **ووثيقة الجهاز تُكتب وتُحذف من هنا، لا من العميل وحده.**
    // كان سحب الإشراف يُغيّر `role` ويترك `adminDevices/{fingerprint}`
    // مصرّحة، فيحتفظ المشرف المعزول بصلاحيات الخادم كاملة (حظر، ترقية
    // نفسه، صيانة، مسح غرف، قراءة أدلة) — لأن `verifyFirebaseUser` تمنح
    // `isAdmin` من وثيقة الجهاز. والعميل صار يكتبها أيضاً، لكن الاعتماد
    // عليه وحده يعني أن أي نسخة قديمة أو نداء مباشر يترك الباب مفتوحاً.
    let deviceUpdated = false;
    if (targetFingerprint) {
      const deviceRes = action === 'makeAdmin'
        ? await writeFirestoreDocument(env, `adminDevices/${targetFingerprint}`, {
            fields: {
              authorized: { booleanValue: true },
              fingerprint: { stringValue: targetFingerprint },
              userId: { stringValue: targetUserId },
              updatedAt: { timestampValue: new Date().toISOString() },
            },
          })
        : await deleteFirestoreDocument(env, `adminDevices/${targetFingerprint}`);
      deviceUpdated = Boolean(deviceRes && deviceRes.ok);
    }
    // **والكاش يُمسح، وإلا بقي قرار الإشراف القديم نافذاً خمس دقائق.**
    // المفتاح رمز الهوية، والقيمة تحمل `isAdmin` — فسحب الإشراف لا يُرى
    // حتى ينتهي عمر المدخل، أي أن «الإزالة» كانت مؤجّلة لا فورية.
    firebaseUserCache.clear();
    return response({
      status: 'success',
      action: action,
      userId: targetUserId,
      role: roleValue,
      deviceUpdated: deviceUpdated,
    }, 200, request, env);
  }

  // استخدام REST API الخاص بـ Firebase Auth
  const token = await serviceAccountAccessToken(env);
  if (!token) return response({ error: 'internal_error' }, 500, request, env);

  const projectId = env.FIREBASE_PROJECT_ID;
  const authApiUrl = `https://identitytoolkit.googleapis.com/v1/projects/${projectId}/accounts:update`;
  const disableFlag = action === 'ban';

  // **تُعلَن قبل `try` لا داخله:** `let` محصورة بنطاق الكتلة، فإعلانها داخل
  // `try` يجعلها غير معرّفة عند `return` بعده ⇒ `ReferenceError` وقت التشغيل
  // (و`node --check` لا يكشفه لأنه فحص صياغة لا نطاق).
  let deviceApplied = false;
  let deviceReason = null;

  try {
    const authRes = await fetch(authApiUrl, {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${token}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        localId: targetUserId,
        disableUser: disableFlag
      }),
    });
    
    if (!authRes.ok) {
      const err = await authRes.text();
      console.error('Failed to moderate user auth', err);
      return response({ error: 'auth_update_failed' }, 500, request, env);
    }

    // إضافة/إزالة البصمة من قائمة الأجهزة المحظورة.
    //
    // **ولا يُسقَط ناتج هذه الخطوة.** كان الردّ `success` دائماً ولو لم تُكتب
    // `bannedDevices` أصلاً (الحقل غائب عن وثيقة اللاعب)، فيقرأ المسؤول «تم حظر
    // المستخدم بنجاح» والحساب وحده محظور والجهاز حرّ ⇒ عطل صامت في الميزة نفسها:
    // حظر الجهاز هو ما يصمد لإعادة التثبيت، وهو ما لا يعرفه المسؤول.
    // فتُعاد الآن نتيجة الخطوة **وسببها** ليعرضها العميل.
    const userDocumentOk = Boolean(targetDoc && targetDoc.ok);
    const fingerprint = targetFingerprint;
    let writeOk = false;
    if (userDocumentOk && fingerprint) {
      const result = action === 'ban'
        ? await writeFirestoreDocument(env, `bannedDevices/${fingerprint}`, {
            fields: { bannedAt: { timestampValue: new Date().toISOString() } }
          })
        : await deleteFirestoreDocument(env, `bannedDevices/${fingerprint}`);
      writeOk = Boolean(result && result.ok);
    }
    // القرار خالص في `moderation_outcome.js` ليُختبَر بلا بيئة Cloudflare.
    const deviceOutcome = resolveDeviceOutcome({
      userDocumentOk,
      fingerprint,
      writeOk,
    });
    deviceApplied = deviceOutcome.applied;
    deviceReason = deviceOutcome.reason;

    // **وحالة الحظر تُكتب على وثيقة المستخدم أيضاً.**
    // كانت القائمة المحظورة تعيش في `SharedPreferences` على جهاز المشرف
    // الذي حظر، وفي `bannedDevices` ببصمة الجهاز — فمشرف آخر (أو نفس
    // المشرف على جهاز ثانٍ) يرى المحظور «غير محظور». والوثيقة هي المصدر
    // الذي يقرؤه كل مشرف، ويقرؤه التطبيق ليُخرج المحظور من جلسته.
    //
    // **والحضور يُطهَّر في الكتابة نفسها:** محظورٌ يظهر «متصل» في قائمة
    // أصدقائه تناقضٌ يراه الجميع، و`activeRoomId` المتروك يجعل «من في
    // الغرفة» يعدّ من لا يستطيع الكلام.
    const banPatchFields = action === 'ban'
      ? {
          isBanned: { booleanValue: true },
          bannedAt: { timestampValue: new Date().toISOString() },
          presence: { stringValue: 'offline' },
          ...(targetActiveRoomId ? { activeRoomId: { nullValue: null } } : {}),
        }
      : {
          isBanned: { booleanValue: false },
        };
    await patchFirestoreDocument(
      env,
      `users/${targetUserId}`,
      banPatchFields,
      Object.keys(banPatchFields),
    );

    // **وإخراجه من غرفته فوراً.** حذف العضوية هو ما يجعله يختفي من قائمة
    // الحاضرين ومن «من في الغرفة»، بدل أن يبقى جسماً صامتاً حتى تنتهي
    // مهلة الحضور (دقيقتان) أو يعيد تشغيل التطبيق.
    if (action === 'ban' && targetActiveRoomId) {
      await removeBannedUserFromRoom(env, targetActiveRoomId, targetUserId, firebaseUser.uid);
    }

    // **والكاش يُمسح بعد الحظر أيضاً:** مدخل الرمز يحمل `isAdmin`، ولو كان
    // المحظور مشرفاً لبقيت صلاحياته نافذة خمس دقائق بعد حظره.
    firebaseUserCache.clear();
  } catch (err) {
    console.error('Failed to moderate user', err);
    return response({ error: 'internal_error' }, 500, request, env);
  }

  return response({
    status: 'success',
    action: action,
    userId: targetUserId,
    // `deviceApplied` تعني: `ban` أضاف الجهاز إلى `bannedDevices`، و`unban`
    // أزاله منها. و`deviceReason` تفسّر `false` بحقل صريح لا برسالة حرّة.
    deviceApplied: deviceApplied,
    deviceReason: deviceReason,
  }, 200, request, env);
}

/// ترتيب وثائق الأعضاء حسب وقت الانضمام (الأقدم أولاً)، ثم بالاسم
/// للثبات عند تعادل الأوقات. نسخة محلية لأن index.js لا يستوردها.
function compareMemberDocuments(left, right) {
  const leftJoinedAt = Date.parse(left.fields?.joinedAt?.timestampValue || '');
  const rightJoinedAt = Date.parse(right.fields?.joinedAt?.timestampValue || '');
  const leftTime = Number.isFinite(leftJoinedAt) ? leftJoinedAt : Number.MAX_SAFE_INTEGER;
  const rightTime = Number.isFinite(rightJoinedAt) ? rightJoinedAt : Number.MAX_SAFE_INTEGER;
  return leftTime - rightTime || left.name.localeCompare(right.name);
}

/// يعيد إسناد ملكية غرفة لم يبقَ فيها مالك فاعل، لأقدم عضو بشري نشط.
/// مستقل عن منبّه الـ DO: يُستدعى من المتصفّح الدوري حتى لا تبقى غرفة
/// يتيمة بلا مالك قادر على إدارتها.
async function reassignRoomOwnership(env, {
  roomId,
  roomFields,
  members,
  successorId,
  removedOwnerId,
}) {
  const successor = members.find((m) => m.name.endsWith(`/${successorId}`));
  if (!successor) return null;
  const successorName =
    successor.fields?.displayName?.stringValue || 'مستخدم';
  const oldOwnerName = roomFields.ownerDisplayName?.stringValue || '';
  const oldRoomName = roomFields.name?.stringValue || '';
  const isPrivate = roomFields.privacy?.stringValue === 'private';
  // **نقل الملكية حدثٌ في السجل، لا حقلٌ يُكتب بصمت.**
  // كان هذا المسار يُحدّث `ownerId` ويكتب `lastModerationEvent` وحده — وذاك
  // حقل إعلان لحظي لا سجل. فمن يفتح السجل بعد ساعة لا يجد أثراً للنقل، ويقرأ
  // «عضو حُظر» فقط فيظنّ الغرفة بلا مالك. والرقم التسلسلي يُحجز هنا ويُعاد
  // للمستدعي كي يُسجّل حدثه هو بعده بلا تعادل.
  const logSeq = Number(roomFields.roomLogSeq?.integerValue ?? 0) + 1;

  const fields = {
    ownerId: { stringValue: successorId },
    ownerDisplayName: { stringValue: successorName },
    updatedAt: { timestampValue: new Date().toISOString() },
    // **قيود المالك المغادر تسقط بانتقال الملكية — كما في العميل.**
    // `transferOwnership` في `firestore_rooms_repository.dart` يُصفّر هذه
    // الثلاثة، وهذا المسار (نقل تلقائي عند هجر المالك) لم يكن يفعل، فتبقى
    // «كتم الجميع» و«حجب نصّ الجميع» وقائمة المتفرجين المفروضين سارية على
    // الغرفة بعد أن صار لها مالك آخر. والمالك الجديد لا يجد في واجهته ما
    // يُفسّرها: أزرار الإشراف تقول «غير مفعّل» والغرفة مكتومة فعلاً.
    muteAllMembers: { booleanValue: false },
    blockAllText: { booleanValue: false },
    roomLogSeq: { integerValue: String(logSeq) },
  };
  // **إعلان النقل وقائمة المتفرجين على وثيقة حالة الإشراف في v7**
  // (`state/moderation`): يقرؤها الأعضاء فقط، خلافاً لوثيقة الغرفة
  // المكشوفة لكل مستخدم سجّل دخوله. وقائمة صريحة فارغة لا حذف الحقل —
  // القيمة الفارغة تجعل الحالة مقروءة لمن يفتح الوثيقة.
  const stateFields = {
    lastModerationEvent: {
      mapValue: {
        fields: {
          id: { stringValue: crypto.randomUUID() },
          type: { stringValue: 'ownershipTransferred' },
          memberId: { stringValue: successorId },
          memberDisplayName: { stringValue: successorName },
        },
      },
    },
    forcedSpectatorIds: { arrayValue: { values: [] } },
    updatedAt: { timestampValue: new Date().toISOString() },
  };
  const shouldRename =
    isPrivate ||
    !oldRoomName ||
    oldRoomName === oldOwnerName ||
    oldRoomName === `غرفة ${oldOwnerName}`;
  if (shouldRename) {
    fields.name = {
      stringValue:
        oldRoomName.startsWith('غرفة ') || isPrivate
          ? `غرفة ${successorName}`
          : successorName,
    };
  }

  const writes = [];
  // نقل الدور في وثائق الأعضاء، وتنظيف حالة الكتم/الحجب المرتبطة بالمالك القديم.
  for (const member of members) {
    const memberId = member.name.split('/').pop();
    if (!memberId) continue;
    // إذا كان المالك القديم ما زال له وثيقة عضو في الغرفة، نحذفها: مالك
    // غائب لا يملك وثيقة عضو، وإلا بقي «شبح عضو» بهوية owner إلى الأبد.
    if (removedOwnerId && memberId === removedOwnerId) {
      writes.push({
        delete: firestoreDocumentName(env, `rooms/${roomId}/members/${memberId}`),
      });
      continue;
    }
    const memberFields = {
      role:
        memberId === successorId
          ? { stringValue: 'owner' }
          : { stringValue: 'member' },
      isVoiceMutedByOwner: { booleanValue: false },
      isTextBlocked: { booleanValue: false },
      // **ومتفرج مفروض لا يبقى متفرجاً وهو مالك.** المالك الجديد قد يكون
      // فرض عليه المالك السابق وضع المتفرج؛ فبلا هذين الحقلين يصبح مالكاً
      // لا يستطيع أن يلعب في غرفته، ولا يجد في الواجهة زرّاً يرفع عنه
      // القيد — لأن القيد من مالكٍ لم يعد موجوداً.
      isGameListener: { booleanValue: false },
      isGameListenerForcedByOwner: { booleanValue: false },
    };
    writes.push({
      update: {
        name: firestoreDocumentName(env, `rooms/${roomId}/members/${memberId}`),
        fields: memberFields,
      },
      updateMask: { fieldPaths: Object.keys(memberFields) },
    });
  }
  writes.push({
    update: { name: firestoreDocumentName(env, `rooms/${roomId}`), fields },
    updateMask: { fieldPaths: Object.keys(fields) },
  });
  // وثيقة الحالة: `update` مع `updateMask` يُنشئها إن لم تكن (غرفة سبقت v7).
  writes.push({
    update: {
      name: firestoreDocumentName(env, `rooms/${roomId}/state/moderation`),
      fields: stateFields,
    },
    updateMask: { fieldPaths: Object.keys(stateFields) },
  });
  // **وحالات الإشراف القديمة تُحذف مع المالك السابق.**
  //
  // كل وثيقة في `moderationStates` قرار كتم أو حجب أو متفرج فرضه المالك
  // القديم على عضو. وبقاؤها بعد انتقال الملكية تجعل المالك الجديد يرى قيوداً
  // لم يفرضها، ولا يجد في واجهته ما يُفسّرها — أزرار الإشراف تقول «غير مفعّل»
  // والعضو مكتوم فعلاً. و`transferOwnership` في العميل يحذفها، وهذا المسار
  // التلقائي كان يخالفه بلا سبب.
  //
  // والسقف ٤٠٠ لأن حدّ المعاملة الواحدة ٥٠٠ كتابة، وللأعضاء نصيبهم منها.
  const moderationStates = await listFirestoreDocuments(
    env,
    `rooms/${roomId}/moderationStates`,
  );
  if (moderationStates.ok && Array.isArray(moderationStates.documents)) {
    for (const state of moderationStates.documents.slice(0, 400)) {
      writes.push({ delete: state.name });
    }
  }
  writes.push({
    update: {
      name: firestoreDocumentName(env, `rooms/${roomId}/roomLog/${crypto.randomUUID()}`),
      fields: {
        seq: { integerValue: String(logSeq) },
        type: { stringValue: 'ownershipTransferred' },
        actorId: { stringValue: removedOwnerId || '' },
        actorName: { stringValue: oldOwnerName },
        targetId: { stringValue: successorId },
        targetName: { stringValue: successorName },
        occurredAt: { timestampValue: new Date().toISOString() },
        details: { mapValue: { fields: {} } },
      },
    },
    currentDocument: { exists: false },
  });
  const result = await commitFirestoreWrites(env, writes);
  if (!result.ok) {
    console.error(`[Sweeper] ownership reassign failed for ${roomId}`);
    return null;
  }
  // **الرقم التسلسلي يُعاد للمستدعي** كي يُسجّل حدثه هو التالي بلا تعادل.
  return { logSeq };
}

async function sweepStaleRooms(env) {
  if (!env.ROOM_PRESENCE) return;

  const now = Date.now();
  const STALE_ROOM_THRESHOLD_MS = 5 * 60 * 1000;
  const MAX_ROOM_AGE_WITHOUT_HEARTBEAT_MS = 15 * 60 * 1000;
  // حد أقصى لعدد الغرف التي نفحصها في جولة واحدة، مع تصفّح كل الصفحات حتى
  // لا تبقى غرفة شبح «خالدة» لأنها تجاوزت الصفحة الأولى.
  const MAX_ROOMS_PER_SWEEP = 3000;

  let pageToken = '';
  let examined = 0;
  do {
    const roomsList = await listFirestoreDocuments(env, 'rooms', pageToken);
    if (!roomsList.ok || !Array.isArray(roomsList.documents)) return;
    pageToken = roomsList.nextPageToken || '';

    for (const doc of roomsList.documents) {
      if (examined >= MAX_ROOMS_PER_SWEEP) break;
      examined += 1;
      const roomId = doc.name.split('/').pop();
      if (!roomId) continue;

      const fields = doc.fields || {};
      const memberCount = Number(fields.memberCount?.integerValue || fields.memberCount?.doubleValue || 0) || 0;
      const createdAt = Date.parse(fields.createdAt?.timestampValue || '') || 0;
      const updatedAt = Date.parse(fields.updatedAt?.timestampValue || '') || createdAt;

      // 1. غرف فارغة بعد دقيقة من إنشائها
      if (memberCount <= 0 && (now - createdAt > 60000)) {
        console.log(`[Sweeper] Deleting empty room ${roomId}`);
        await deleteRoomDataFromFirestore(env, roomId);
        continue;
      }

      // 2. إذا كانت الغرفة جديدة جداً (أقل من 3 دقائق) نترك فرصة لدخول اللاعب
      if (now - createdAt < 3 * 60 * 1000) {
        continue;
      }

      // 3. فحص حالة التواجد الحقيقي عبر Durable Object
      let activeCount = 0;
      let presenceMembers = {};
      try {
        const durableId = env.ROOM_PRESENCE.idFromName(roomId);
        const res = await env.ROOM_PRESENCE.get(durableId).fetch(
          new Request('https://room-presence.internal/status', { method: 'GET' })
        );
        if (res.ok) {
          const presence = await res.json();
          activeCount = presence.activeCount || 0;
          presenceMembers = presence.members || {};
        }
      } catch (_) {}

      if (activeCount > 0) {
        continue;
      }

      // 4. لا يوجد أعضاء متصلون في DO؛ افحص أعضاء الغرفة في Firestore
      const membersDoc = await listFirestoreDocuments(env, `rooms/${roomId}/members`);
      if (!membersDoc.ok || !membersDoc.documents || membersDoc.documents.length === 0) {
        console.log(`[Sweeper] Deleting orphaned room with 0 member documents: ${roomId}`);
        await deleteRoomDataFromFirestore(env, roomId);
        continue;
      }

      let hasAnyActiveMember = false;
      for (const m of membersDoc.documents) {
        const status = m.fields?.roomConnectionStatus?.stringValue;
        // نعتمد على آخر نبضة/تحديث فعلي للعضو، لا على حالة 'connected' وحدها.
        // لكن نعتبر 'connectionLost' أيضاً مؤشراً محتملاً على لاعب حيّ يمرّ
        // بقطعة شبكة: حذف غرفة لاعب متصل فعلياً أسوأ بكثير من تأخير حذف غرفة
        // مهجورة، لذا نميل دائماً إلى الأمان.
        const memberUpdatedAt = Math.max(
          // **نفس العطل هنا:** آخر نبضة للعضو في كائن الحضور لا في وثيقته.
          Number(presenceMembers?.[m.name.split('/').pop()]?.lastSeenAt) || 0,
          Date.parse(
            m.fields?.lastSeenAt?.timestampValue ||
              m.fields?.updatedAt?.timestampValue ||
              '',
          ) || 0,
        );
        const freshness = Math.max(memberUpdatedAt, updatedAt);
        const isRecent = now - freshness < MAX_ROOM_AGE_WITHOUT_HEARTBEAT_MS;
        const looksAlive =
          status === 'connected' ||
          status === 'connectionLost' ||
          status === 'reconnecting';
        if (looksAlive && isRecent) {
          hasAnyActiveMember = true;
          break;
        }
      }

      // 4ب. تصحيح الملكية المعلّقة (self-healing).
      // المسار الأساسي لنقل الملكية هو منبّه الـ DO عند خمود المالك. لكن إن
      // فشل ذلك المنبّه (بدء بارد، إعادة نشر، ضياع حالة)، يبقى مالك غائب
      // متحكّماً بغرفة فيها لاعبون نشطون ولا يستطيع أحد إدارتها. نُصحّح ذلك
      // هنا من المسار الدوري المستقل، فلا تعتمد سلامة الغرفة على آلية واحدة.
      const ownerId = fields.ownerId?.stringValue || '';
      if (ownerId && membersDoc.documents && membersDoc.documents.length > 0) {
        const ownerEntry = membersDoc.documents.find((m) =>
          m.name.endsWith(`/${ownerId}`),
        );
        const ownerStatus = ownerEntry?.fields?.roomConnectionStatus?.stringValue;
        // **`lastSeenAt` و`updatedAt` لا وجود لهما في وثيقة العضو.**
        // وثيقة العضو تحمل `joinedAt` وحالة الاتصال فقط؛ وآخر نبضة تعيش في
        // `RoomPresenceObject` (تُقرأ أعلاه في `presenceMembers`). فقراءة
        // الحقلين الغائبين كانت تُعطي صفراً دائماً ⇒
        // `now - Math.max(ownerLastSeen, 0)` يتجاوز العتبة منذ الثانية الأولى
        // ⇒ **نقل ملكية غرفة مالكها متصل الآن** إلى أول عضو آخر. وهذا هو
        // أخطر ما في هذا الملف: يُنزع ملك من لم يغب.
        //
        // والترتيب: نبضة الحضور الحقيقية أولاً، ثم الحقول إن وُجدت، ثم
        // `joinedAt` (الحدّ الأدنى المعروف)، ثم `updatedAt` للغرفة (يُلمس كل
        // نصف ساعة بالحضور). و`Math.max` لأن أي إشارة حديثة تُبقي المالك.
        const presenceLastSeen = Number(presenceMembers?.[ownerId]?.lastSeenAt) || 0;
        const ownerLastSeen = Math.max(
          presenceLastSeen,
          Date.parse(ownerEntry?.fields?.lastSeenAt?.timestampValue || '') || 0,
          Date.parse(ownerEntry?.fields?.updatedAt?.timestampValue || '') || 0,
          Date.parse(ownerEntry?.fields?.joinedAt?.timestampValue || '') || 0,
          updatedAt,
        );
        // المالك غائب منذ مهلة الاستعادة الكاملة (5 دقائق).
        const ownerGone =
          !ownerEntry ||
          ((now - Math.max(ownerLastSeen, 0) > STALE_ROOM_THRESHOLD_MS) &&
            ownerStatus !== 'connected');
        if (ownerGone) {
          const humanSuccessors = membersDoc.documents
            .filter((m) => !m.name.endsWith(`/${ownerId}`))
            .filter((m) => m.fields?.isBot?.booleanValue !== true)
            .sort(compareMemberDocuments);
          if (humanSuccessors.length > 0) {
            const successorId = humanSuccessors[0].name.split('/').pop();
            console.log(
              `[Sweeper] Reassigning ownership of ${roomId} from idle owner ${ownerId} to ${successorId}`,
            );
            await reassignRoomOwnership(env, {
              roomId,
              roomFields: fields,
              members: membersDoc.documents,
              successorId,
              removedOwnerId: ownerEntry ? ownerId : null,
            });
            continue;
          }
        }
      }

      if (!hasAnyActiveMember && (now - updatedAt > STALE_ROOM_THRESHOLD_MS)) {
        console.log(`[Sweeper] Deleting abandoned room: ${roomId}`);
        await deleteRoomDataFromFirestore(env, roomId);
      }
    }
  } while (pageToken && examined < MAX_ROOMS_PER_SWEEP);

  console.log(`[Sweeper] Examined ${examined} rooms`);
}

async function handlePurgeAllRooms(request, env, url) {
  try {
    // **كان الفحص `if (!authHeader)` وحده، وهو ليس فحصاً.** ترويسة `Authorization`
    // بأي قيمة غير فارغة كانت تكفي لتمرير الطلب — بلا التحقق من صلاحيتها أصلاً —
    // فيحذف أي شخص كل الغرف النشطة من Firestore. وكان إلى جانبها سرّ ثابت في
    // الـURL (`?secret=gameplanet_purge_secret_2026`): قيمة مكتوبة في الشيفرة
    // تنتشر مع أي نسخة من المستودع، ولا تُغيَّر إلا بنشر جديد، وتظهر في سجلات
    // الخوادم والوسطاء. والحذف هنا **لا رجعة فيه**: يمسح وثائق الغرف وأعضاءها
    // وسجلاتها. فالبوابة الآن هي بوابة الإدارة نفسها: هوية Firebase موثّقة،
    // ثم `isAdmin` من الخادم لا من العميل.
    const firebaseUser = await verifyFirebaseUser(request, env);
    if (firebaseUser?.rateLimited) {
      return response({ error: 'rate_limited' }, 429, request, env);
    }
    if (!firebaseUser || !firebaseUser.uid) {
      return response({ error: 'unauthenticated' }, 401, request, env);
    }
    if (!firebaseUser.isAdmin) {
      return response({ error: 'forbidden' }, 403, request, env);
    }

    const limit = Math.min(Math.max(Number(url.searchParams.get('limit') || 4), 1), 10);
    const roomsList = await listFirestoreDocuments(env, 'rooms');
    if (!roomsList.ok || !Array.isArray(roomsList.documents)) {
      return response({ error: 'failed_to_list_rooms', details: roomsList }, 500, request, env);
    }

    const totalRooms = roomsList.documents.length;
    const deletedRooms = [];
    for (let i = 0; i < Math.min(roomsList.documents.length, limit); i++) {
      const doc = roomsList.documents[i];
      const roomId = doc.name.split('/').pop();
      if (roomId) {
        console.log(`[Purge] Deleting room: ${roomId}`);
        const delRes = await deleteRoomDataFromFirestore(env, roomId);
        deletedRooms.push({ roomId, ok: delRes?.ok, status: delRes?.status, body: delRes?.body });
      }
    }

    return response({
      ok: true,
      totalRemaining: Math.max(0, totalRooms - deletedRooms.length),
      deletedCount: deletedRooms.length,
      rooms: deletedRooms,
    }, 200, request, env);
  } catch (err) {
    // **`err?.stack` كان يُرسل للعميل.** الـstack يكشف مسارات الملفات وأسماء
    // الدوال وبنية الخادم الداخلية لمن يستدعي المسار — وهي معرفة تُعين على
    // استهداف بقية الثغرات. التفصيل يُسجَّل في سجل العامل حيث يراه المشرف
    // وحده، والعميل يعرف أنه خطأ داخلي لا أكثر.
    console.error('[Purge] failed:', err);
    return response({ error: 'internal_error' }, 500, request, env);
  }
}

async function deterministicUid(firebaseUid) {
  const digest = await crypto.subtle.digest(
    'SHA-256',
    new TextEncoder().encode(firebaseUid),
  );
  const view = new DataView(digest);
  // استخدم 32 بت كاملة (بدون قناع 0x7fffffff) لتقليل التصادم، مع تجنب 0
  const number = view.getUint32(0, false);
  if (number !== 0) return number;
  const second = view.getUint32(4, false);
  return second !== 0 ? second : 1;
}

async function sha256Base64Url(value) {
  const digest = await crypto.subtle.digest(
    'SHA-256',
    new TextEncoder().encode(value),
  );
  return base64UrlBytes(digest);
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

function escapeHtml(value) {
  return String(value)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#039;');
}

