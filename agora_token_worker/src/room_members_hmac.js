// توقيع قائمة أعضاء الغرفة بين موجّه الـWorker وكائن اللعبة (Durable Object).
//
// **يفشل مغلقاً دائماً:** غياب `ROOM_MEMBERS_HMAC_KEY` يعني الرفض، لا
// المرور «مؤقتاً للتوافق». وكان التحقق قبل المرحلة الأمنية الأولى يقبل أي
// قائمة عند غياب السر، ويعيد استخدام شهادة Agora سراً بديلاً — خلط مفاتيح
// يجعل تدوير أيٍّ منهما أو تسرّبه يمسّ نظامين. الآن سرٌّ واحد مخصص،
// وبوابة النشر موثقة في `docs/SECURITY_DEPLOYMENT_GATES_AR.md` بالمستودع:
// اضبط السر في بيئة Worker **قبل** نشر هذه الشيفرة، وإلا رُفض اتصال
// كرة الهدف وتسعة وتسعين بـ503 صريحة بدل قبول صامت.
//
// والتوقيع مربوط بالسياق (الغرفة والمستخدم) لا بالقائمة وحدها، فلا يصلح
// توقيعٌ التُقط من غرفة أو مستخدم لآخر حتى لو وُجد مسار تمرير مستقبلاً.

function roomMembersSecret(env) {
  const secret = env?.ROOM_MEMBERS_HMAC_KEY;
  return typeof secret === 'string' && secret.length > 0 ? secret : '';
}

export function hasRoomMembersHmacSecret(env) {
  return roomMembersSecret(env).length > 0;
}

function signedPayload({ roomId, uid, membersJson }) {
  return `${roomId}\n${uid}\n${membersJson}`;
}

async function hmacBase64Url(secret, payload) {
  const key = await crypto.subtle.importKey(
    'raw',
    new TextEncoder().encode(secret),
    { name: 'HMAC', hash: 'SHA-256' },
    false,
    ['sign'],
  );
  const sig = await crypto.subtle.sign(
    'HMAC',
    key,
    new TextEncoder().encode(payload),
  );
  const bytes = new Uint8Array(sig);
  let binary = '';
  for (const b of bytes) binary += String.fromCharCode(b);
  return btoa(binary).replace(/\+/g, '-').replace(/\//g, '_').replace(/=+$/g, '');
}

/// يوقّع القائمة، أو يعيد '' عند غياب السر — وعلى المستدعي أن يرفض عندها
/// (503) لا أن يرسل توقيعاً فارغاً.
export async function signRoomMembers(env, { roomId, uid, membersJson }) {
  const secret = roomMembersSecret(env);
  if (!secret) return '';
  return hmacBase64Url(secret, signedPayload({ roomId, uid, membersJson }));
}

/// يتحقق من التوقيع. غياب السر أو التوقيع أو أي اختلاف ⇒ false.
export async function verifyRoomMembersHmac(
  env,
  { roomId, uid, membersJson, providedSig },
) {
  const secret = roomMembersSecret(env);
  if (!secret || !providedSig) return false;
  const expected = await hmacBase64Url(
    secret,
    signedPayload({ roomId, uid, membersJson }),
  );
  // مقارنة ثابتة الزمن.
  if (expected.length !== providedSig.length) return false;
  let diff = 0;
  for (let i = 0; i < expected.length; i++) {
    diff |= expected.charCodeAt(i) ^ providedSig.charCodeAt(i);
  }
  return diff === 0;
}
