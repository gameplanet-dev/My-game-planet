import tokenModule from 'agora-token/src/AccessToken2.js';
// Voice credentials expire quickly; room policy is checked at every renewal.
// A subscriber token contains no publishing privilege, not a zero-TTL privilege.
import { readFirestoreDocument } from './firestore_admin.js';

// **٦٠ ثانية لا ١٢٠:** بقايا الصلاحية بعد الطرد تُقاس بعمر الرمز — عميل
// معدَّل كان يبقى يتكلم حتى دقيقتين بعد طرده. مع تجديد كل ٣٠ ثانية في
// العميل (مع إعادة محاولة عند الفشل) لا يشعر العضو السليم بالفرق، وتنصفل
// نافذة البقايا.
export const VOICE_TOKEN_TTL_SECONDS = 60;
export async function voicePolicy(env, roomId, userId) {
  const [room, member, ban] = await Promise.all([
    readFirestoreDocument(env, `rooms/${roomId}`),
    readFirestoreDocument(env, `rooms/${roomId}/members/${userId}`),
    readFirestoreDocument(env, `rooms/${roomId}/bannedMembers/${userId}`),
  ]);
  if (![room, member, ban].every(d => d.configured)) return { allowed: false, unavailable: true };
  if (!room.ok || !member.ok || ban.ok) return { allowed: false };
  const f = room.data.fields || {};
  const m = member.data.fields || {};
  const owner = f.ownerId?.stringValue === userId;
  return { allowed: true, canPublish: owner ||
    !(f.muteAllMembers?.booleanValue || m.isVoiceMutedByOwner?.booleanValue) };
}

export async function deterministicVoiceUid(userId) {
  const digest = await crypto.subtle.digest('SHA-256', new TextEncoder().encode(userId));
  const view = new DataView(digest);
  return view.getUint32(0, false) || view.getUint32(4, false) || 1;
}

// Optional immediate disconnect, never a global/IP ban. The short-lived token
// remains the fallback if management credentials or the service are unavailable.
export async function kickVoiceSession(env, roomId, userId) {
  if (!env.AGORA_CUSTOMER_ID || !env.AGORA_CUSTOMER_SECRET || !env.AGORA_APP_ID) {
    return { enforced: false, reason: 'voice_management_not_configured' };
  }
  try {
    const result = await fetch('https://api.agora.io/dev/v1/kicking-rule', {
      method: 'POST',
      headers: {
        Authorization: `Basic ${btoa(`${env.AGORA_CUSTOMER_ID}:${env.AGORA_CUSTOMER_SECRET}`)}`,
        'Content-Type': 'application/json',
      },
      signal: AbortSignal.timeout(21000),
      body: JSON.stringify({ appid: env.AGORA_APP_ID.trim(), cname: `gp_room_${roomId}`,
        uid: await deterministicVoiceUid(userId), time: 0, privileges: ['join_channel'] }),
    });
    const body = await result.json().catch(() => ({}));
    return result.ok && body.status === 'success'
      ? { enforced: true } : { enforced: false, reason: 'voice_management_failed' };
  } catch (_) { return { enforced: false, reason: 'voice_management_failed' }; }
}

export function buildVoiceToken({ appId, certificate, channelId, uid, canPublish }) {
  const { AccessToken2, ServiceRtc } = tokenModule;
  const token = new AccessToken2(appId, certificate, 0, VOICE_TOKEN_TTL_SECONDS);
  const service = new ServiceRtc(channelId, uid);
  service.add_privilege(ServiceRtc.kPrivilegeJoinChannel, VOICE_TOKEN_TTL_SECONDS);
  if (canPublish) service.add_privilege(ServiceRtc.kPrivilegePublishAudioStream, VOICE_TOKEN_TTL_SECONDS);
  token.add_service(service);
  return token.build();
}
