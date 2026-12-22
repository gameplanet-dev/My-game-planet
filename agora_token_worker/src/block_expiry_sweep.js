/// مِكنسة الحظر المنتهي.
///
/// **ولماذا مِكنسة أصلاً، وليس حقل انتهاء فقط:** قاعدة أمان Firestore تستعمل
/// `exists()` للإجابة عن سؤال «هل يوجد حظر؟»، و`exists()` لا تقرأ حقلاً —
/// تجيب بنعم/لا عن وجود الوثيقة وحدها. فلا يمكن للقاعدة أن تقارن
/// `blockExpiresAt` بـ`request.time`. ومعنى ذلك أن حقل الانتهاء **لا يكفي**:
/// ما دامت وثيقة الحظر موجودة فالحظر سارٍ في القواعد مهما كان تاريخها.
/// فالوثيقة يجب أن **تُحذف** فعلاً — وهذا هو العمل الذي لا بديل عنه.
///
/// **ولماذا استعلام `collectionGroup`:** `blockedUsers` مجموعة فرعية تحت كل
/// مستخدم (`users/{uid}/blockedUsers/{otherId}`)، و`listFirestoreDocuments`
/// تقرأ المجموعات الجذرية وحدها فلا تصلها. والاستعلام بـ`allDescendants: true`
/// يقرأها، وهو النمط المستعمل في `account_deletion.js`.
///
/// **والحذف لا ينتظر الكرون دائماً:** الكرون كل ٥ دقائق، وقد يمرّ لاعب أطول
/// من ذلك. فحذف الوثيقة يجعل «الدائم» يبقى بلا حقل انتهاء، «والمنتهي» يختفي
/// من الوثائق — فيتساوى سلوك القواعد مع الواقع في الحالتين.

import {
  deleteFirestoreDocument,
  patchFirestoreDocument,
  queryFirestoreDocuments,
  readFirestoreDocument,
} from './firestore_admin.js';
import { isBlockExpired, resolveBlockDuration } from './block_duration.js';

/// المجموعة الفرعية التي تُقرأ عبر كل المستخدمين.
export const BLOCKED_USERS_COLLECTION = 'blockedUsers';

/// الحقول التي تُمسَح من وثيقة الصداقة عند رفع الحظر المنتهي.
///
/// **والقناع صريح لا مستنتَج:** `patchFirestoreDocument` يكتب الحقول المذكورة
/// في `updateMask` وحدها، فحقل يُرسَل بلا ذكر في القناع **لا يُكتب** — وهو
/// العطل نفسه الذي كان يجعل حظراً بمدّة يبدو دائماً في `social_moderation.js`.
export const EXPIRED_BLOCK_FRIENDSHIP_FIELD_PATHS = [
  'status',
  'blockedBy',
  'blockDuration',
  'blockExpiresAt',
  'updatedAt',
];

/// يبني استعلام `collectionGroup` على `blockedUsers`.
///
/// **بلا شرط `where`:** لا يمكن تصفية «المنتهية وحدها» على الخادم، لأن
/// المقارنة تحتاج `request.time` الذي لا وجود له في استعلام إداري. فيُقرأ
/// الكل ثم يُقرَّر محلياً. والعدد صغير بطبيعته (وثيقة لكل حظر فعّال)، فالتكلفة
/// لا تبرّر تعقيداً، والحذف الفوري بعد الانتهاء هو ما يهم.
export function expiredBlocksQuery() {
  return {
    from: [
      {
        collectionId: BLOCKED_USERS_COLLECTION,
        allDescendants: true,
      },
    ],
  };
}

/// يستخرج مسار وثيقة الحظر ولحظة انتهائها من وثيقة Firestore خام، أو `null`.
///
/// **والمسار يُشتق من `name` لا يُركَّب:** `name` يعطي
/// `.../documents/users/{uid}/blockedUsers/{otherId}`، ومنه يُستخرج الجزء
/// بعد `/documents/`. وتركيب المسار من `parent` عرضة لاختلاف شكل الرد.
export function blockExpiryOf(document) {
  const documentPath = String(document?.name || '').split('/documents/')[1];
  if (!documentPath) return null;
  const fields = document.fields || {};
  const rawExpiry = fields.blockExpiresAt?.timestampValue;
  let expiresAt = null;
  if (typeof rawExpiry === 'string' && rawExpiry.length > 0) {
    const parsed = new Date(rawExpiry);
    if (!Number.isNaN(parsed.getTime())) expiresAt = parsed;
  }
  return {
    documentPath,
    // الغياب أو القيمة غير الصالحة تعنيان «لم ينتهِ»: وثيقة تالفة لا تُحذف
    // بصمت. والحذف الخاطئ يفتح الباب لمن أراد صاحبه حظره — وهو الخطأ الأخطر
    // في هذه الميزة، فيُرجَّح البقاء على الفتح.
    expiresAt,
    blockDuration: fields.blockDuration?.stringValue,
  };
}

/// يختار الوثائق المنتهية وحدها من قائمة وثائق خام.
///
/// **مفصول عن الشبكة ليقبل الاختبار:** منطق «من يُحذف» هو ما يحتاج حراسة،
/// لا استدعاء الشبكة. وبفصله يُختبر بساعة ثابتة بلا خادم ولا اعتماديات.
export function selectExpiredBlocks(documents, now) {
  const expired = [];
  for (const document of documents || []) {
    const parsed = blockExpiryOf(document);
    if (!parsed) continue;
    // حارس الإصدار: قيمة `blockDuration` الغريبة تجعل الوثيقة تُعامَل كدائم
    // فلا تُحذف. وهذا يحمي من وثيقة كتبها إصدار أقدم بصيغة غير معروفة.
    const resolved = resolveBlockDuration(parsed.blockDuration);
    if (!resolved.ok) continue;
    if (resolved.duration === 'permanent') continue;
    if (!isBlockExpired(parsed.expiresAt, now)) continue;
    expired.push(parsed.documentPath);
  }
  return expired;
}

/// يستخرج طرفي الحظر ومسار وثيقة الصداقة المقابلة من مسار وثيقة حظر.
///
/// **والشكل متوقَّع لا مُخمَّن:** `users/{blockerId}/blockedUsers/{blockedId}`
/// أربعة مقاطع بالضبط. أي شكل آخر يُرفَض بـ`null` بدل تركيب مسار صداقة وهمي
/// ثم كتابة فيه — والكتابة في مسار خاطئ تُنشئ وثيقة صداقة لا تخصّ أحداً.
///
/// **و`friendshipId` مرتَّب أبجدياً:** `social_moderation.js` يبني المعرّف بـ
/// `[a, b].sort().join('__')`، فلو رُكّب هنا بترتيب الحظر لَما وُجدت الوثيقة
/// إلا في نصف الحالات — أي كلما حظر الأصغر معرّفاً الأكبر.
export function blockParticipants(documentPath) {
  const segments = String(documentPath || '').split('/');
  if (segments.length !== 4) return null;
  if (segments[0] !== 'users') return null;
  if (segments[2] !== BLOCKED_USERS_COLLECTION) return null;
  const blockerId = segments[1];
  const blockedId = segments[3];
  if (!blockerId || !blockedId || blockerId === blockedId) return null;
  return {
    blockerId,
    blockedId,
    friendshipPath: `friendships/${[blockerId, blockedId].sort().join('__')}`,
  };
}

/// يبني تعديل وثيقة الصداقة الذي يُنهي أثر الحظر المنتهي، أو `null` إن لم يكن
/// لهذه الوثيقة علاقة بالحظر المرفوع.
///
/// **ولماذا لا يكفي حذف وثيقة الحظر:** وثيقة الصداقة تحمل
/// `status: 'blocked'` و`blockedBy` معاً، والقواعد وواجهة الملف العام تقرآن
/// هذين الحقلين لا وثيقة الحظر. فحذف وثيقة الحظر وحده يترك الحالة «محظور»
/// إلى الأبد: الملف العام يعيد «لم يعد متاحاً» للطرفين، ولا يمكن إرسال طلب
/// صداقة جديد، وزر «فك الحظر» لا يظهر لأن الصفحة تُغلق قبله.
///
/// **وثلاثة شروط قبل الكتابة:**
/// - `status === 'blocked'`: صداقة مقبولة أو مرفوضة لا تُلمَس.
/// - `blockedBy === blockerId`: إن كان الحاظر هو الطرف الآخر فالحظر ما زال
///   قائماً بسببه، ورفع حظر المنتهي يجب ألّا يفكّه.
/// - الحقول تُكتب بقيم `null` لا تُحذف الوثيقة: تاريخ الصداقة نفسه (الرسائل،
///   الملفات العامة، `createdAt`) يبقى، والحالة وحدها تعود «مرفوضة».
export function expiredFriendshipPatch(
  friendshipFields,
  { blockerId, now } = {},
) {
  if (!friendshipFields || typeof friendshipFields !== 'object') return null;
  if (friendshipFields.status?.stringValue !== 'blocked') return null;
  if (friendshipFields.blockedBy?.stringValue !== blockerId) return null;
  const updatedAt = now instanceof Date ? now : new Date();
  return {
    fields: {
      status: { stringValue: 'rejected' },
      blockedBy: { nullValue: null },
      blockDuration: { nullValue: null },
      blockExpiresAt: { nullValue: null },
      updatedAt: { timestampValue: updatedAt.toISOString() },
    },
    fieldPaths: EXPIRED_BLOCK_FRIENDSHIP_FIELD_PATHS,
  };
}

/// عمليات الشبكة التي تحتاجها المِكنسة، مجموعةً في كائن واحد.
///
/// **ولماذا تُحقَن:** السلوك الذي يجب حراسته ليس «هل نادينا Firestore؟» بل
/// **أي وثيقة تُعدَّل وبأي حقول**. ولو بقي الاستدعاء مباشراً لَما أمكن فحص
/// ذلك إلا بخادم حقيقي وحساب خدمة ومفتاح RSA — أي لا يُفحص أصلاً. وبالحقن
/// يُقاس السلوك كاملاً بلا شبكة، ويسقط الفحص فوراً لو حُذف تنظيف الصداقة.
const defaultSweepIo = {
  queryFirestoreDocuments,
  deleteFirestoreDocument,
  readFirestoreDocument,
  patchFirestoreDocument,
};

/// يحذف وثيقة الحظر ثم يُنظّف وثيقة الصداقة المقابلة.
///
/// **والترتيب مقصود:** الحذف أولاً. لو نُظّفت الصداقة ووثيقة الحظر ما زالت
/// قائمة لصار في القواعد تناقض: `exists()` يقول «محظور» والوثيقة تقول
/// «مرفوض». وفشل الحذف يوقف التنظيف كله — الحظر ما زال سارياً في القواعد،
/// فإعلانه منتهياً في الصداقة كذب على الواجهة.
async function deleteBlockAndReleaseFriendship(env, documentPath, now, io) {
  const deletion = await io.deleteFirestoreDocument(env, documentPath);
  if (!deletion.ok) return { deleted: false, released: false };
  const participants = blockParticipants(documentPath);
  if (!participants) return { deleted: true, released: false };
  const friendship = await io.readFirestoreDocument(
    env,
    participants.friendshipPath,
  );
  if (!friendship.ok) return { deleted: true, released: false };
  const patch = expiredFriendshipPatch(friendship.data?.fields, {
    blockerId: participants.blockerId,
    now,
  });
  if (!patch) return { deleted: true, released: false };
  const applied = await io.patchFirestoreDocument(
    env,
    participants.friendshipPath,
    patch.fields,
    patch.fieldPaths,
  );
  return { deleted: true, released: applied.ok === true };
}

/// يُنفَّذ من الكرون: يحذف وثائق الحظر المنتهية ويُعيد حالة الصداقة.
///
/// **والفشل صامت ومقصود:** الكرون يعمل بلا طلب ولا مستخدم ينتظر الرد، والقاء
/// استثناء هنا يُفقد نتيجة بقية المهام في `Promise.allSettled` بلا فائدة.
/// والفشل يُترك للمحاولة التالية بعد ٥ دقائق.
export async function sweepExpiredBlocks(
  env,
  now = new Date(),
  io = defaultSweepIo,
) {
  let result;
  try {
    result = await io.queryFirestoreDocuments(env, expiredBlocksQuery());
  } catch (_) {
    return { configured: true, ok: false, deleted: [], released: [] };
  }
  if (!result.configured || !result.ok) {
    return { configured: result.configured, ok: false, deleted: [], released: [] };
  }
  const expiredPaths = selectExpiredBlocks(result.documents, now);
  if (expiredPaths.length === 0) {
    return { configured: true, ok: true, deleted: [], released: [] };
  }
  const outcomes = await Promise.allSettled(
    expiredPaths.map((documentPath) =>
      deleteBlockAndReleaseFriendship(env, documentPath, now, io),
    ),
  );
  const deleted = [];
  const released = [];
  expiredPaths.forEach((documentPath, index) => {
    const outcome = outcomes[index];
    if (outcome.status !== 'fulfilled') return;
    if (!outcome.value.deleted) return;
    deleted.push(documentPath);
    if (outcome.value.released) released.push(documentPath);
  });
  return { configured: true, ok: true, deleted, released };
}
