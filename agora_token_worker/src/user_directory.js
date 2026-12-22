import {
  listFirestoreDocuments,
  queryFirestoreDocuments,
  readFirestoreDocument,
} from './firestore_admin.js';
import { matchesUserQuery } from './arabic_text.js';

const MAX_RESULTS = 200;
// مهلة Durable Object هي 90 ثانية. الهامش القصير يسمح بزمن النقل والكتابة
// فقط، ويمنع ظهور حساب بقيت له قيمة "online" قديمة.
export const ONLINE_PRESENCE_MAX_AGE_MS = 10 * 60 * 1000;

/// لا يعيد هذا الدليل البريد أو تاريخ الميلاد أو السيرة. وهو لا يكشف حساباً
/// محظوراً في أي اتجاه، حتى لو عرف العميل معرّفه مسبقاً.
export async function listOnlineDirectory(env, requesterId, query = '') {
  let candidates = await queryFirestoreDocuments(env, {
    from: [{ collectionId: 'users' }],
    where: {
      fieldFilter: {
        field: { fieldPath: 'presence' },
        op: 'EQUAL',
        value: { stringValue: 'online' },
      },
    },
    limit: MAX_RESULTS,
  });
  if (!candidates.configured || !candidates.ok) {
    const fallback = await listFirestoreDocuments(env, 'users');
    if (fallback.configured && fallback.ok) {
      candidates = fallback;
    } else {
      return { configured: candidates.configured, ok: false, users: [] };
    }
  }
  if (!Array.isArray(candidates.documents) || candidates.documents.length === 0) {
    return { configured: true, ok: true, users: [] };
  }
  const requesterBlocked = await blockedIds(env, requesterId);
  const acceptedFriendIds = await acceptedFriendIdsFor(env, requesterId);
  const users = [];
  const seenUserIds = new Set();
  for (const document of candidates.documents) {
    const userId = document.name?.split('/').pop() || '';
    if (!isDocumentId(userId) || userId === requesterId) continue;
    if (seenUserIds.has(userId) || !hasFreshOnlinePresence(document)) continue;
    // **حارس التخفي — دفاع ثانٍ لا أول.**
    //
    // السطر أعلاه يفحص `presence` وحده، والعميل صار يكتب `offline` لمن فعّل
    // التخفي. لكن هناك حالتان لا يغطّيهما: (١) وثيقة كُتبت قبل الإصلاح
    // فحضورها `online` وتخفيها `true`، و(٢) عميل قديم أو مُعدَّل لا يمرّ
    // بالكتابة المصحَّحة. والخصوصية لا تُترك لسلوك طرف آخر — فالمستخدم
    // الذي طلب ألّا يظهر لا يجوز أن يعتمد ظهوره على إصدار تطبيقه.
    //
    // **ولا يُطبَّق في `searchUserDirectory`:** البحث بالاسم ميزة مستقلة عن
    // الحضور، وإخفاء صاحب الحساب منها يجعله غير موجود لمن يبحث عنه بالاسم
    // الذي يعرفه — وهذا نقض لميزة لا حماية لخصوصية.
    if (isHiddenFromDirectory(document)) continue;
    if (requesterBlocked.has(userId)) continue;
    const user = publicUser(document, userId);
    // **نفس المطابقة المُطبَّعة** المستخدمة في البحث، وإلا اختلف ما يجده
    // المستخدم في «المستخدمون المتصلون» عمّا يجده في «إضافة صديق» بالاسم نفسه.
    if (!matchesUserQuery(user, query)) continue;
    // v12: قراءة مستند الحظر بعد المطابقة المحلية: للمطابقين فقط (النتيجة نفسها).
    if (await blocksRequester(env, userId, requesterId)) continue;
    seenUserIds.add(userId);
    const activeRoomId = document.fields?.activeRoomId?.stringValue || '';
    const roomSummary = await publicRoomSummary(env, activeRoomId);
    // إتاحة معرف الغرفة للتتبع الموثوق:
    // إذا كانت الغرفة عامة يُتاح المعرف، وإذا كانت خاصة يُتاح للأصدقاء المقبولين
    // لتنفيذ دق الباب أو طلب كلمة المرور وفق سياسة الخصوصية
    const canShareRoomId = isDocumentId(activeRoomId) &&
      (roomSummary?.visibility === 'public' || acceptedFriendIds.has(userId));
    users.push({
      ...user,
      room: roomSummary,
      friendRoomId: canShareRoomId ? activeRoomId : '',
    });
  }
  users.sort((first, second) => first.displayName.localeCompare(second.displayName));
  return { configured: true, ok: true, users };
}

/// هل أخفى صاحب هذه الوثيقة نفسه عن «المتصلين الآن»؟
///
/// **دالة مستقلة ليُختبر الحكم بلا Firestore:** الحارس كان شرطاً مدفوناً
/// داخل حلقة تستدعي القاعدة أربع مرات، فلا يمكن اختباره إلا ببيئة كاملة.
/// والحكم هنا خالص: `true` فقط إن كان الحقل موجوداً و`true` بعينه — فأي شكل
/// آخر (غياب، نصّ، رقم) يعني «ظاهر»، لأن الخصوصية تُشترط لا تُفترض.
export function isHiddenFromDirectory(document) {
  return document?.fields?.invisibleMode?.booleanValue === true;
}

/// سقف صفحات جمع المستخدمين.
///
/// **ليس تجميلاً:** `listFirestoreDocuments` تجلب صفحة واحدة من ٣٠٠ وترجع
/// `nextPageToken`، وكان الخادم **يتجاهله**. فأي مستخدم يقع بعد الوثيقة ٣٠٠
/// يصير غير مرئي للبحث تماماً — «لا يوجد مستخدم بهذا الاسم» وهو موجود.
/// (مقيس اليوم: ٢٩ مستخدماً فقط، فالخطر كامن لا فعّال — وسيضرب عند ٣٠٠.)
/// السقف ٢٠×٣٠٠ = ٦٠٠٠ مستخدم يمنع استعلاماً لا ينتهي على مجموعة ضخمة.
const SEARCH_MAX_PAGES = 20;

/// يجمع وثائق `users` من **كل** الصفحات (بسقف)، بدل الصفحة الأولى وحدها.
async function listAllUsers(env) {
  const documents = [];
  let pageToken = '';
  for (let page = 0; page < SEARCH_MAX_PAGES; page += 1) {
    const result = await listFirestoreDocuments(env, 'users', pageToken);
    if (!result.configured || !result.ok) {
      // فشل صفحة لاحقة لا يُلغي ما جُمع؛ نُبلّغ بالفشل فقط إن كانت الأولى.
      return { configured: result.configured, ok: page > 0, documents };
    }
    documents.push(...result.documents);
    pageToken = result.nextPageToken || '';
    if (!pageToken) break;
  }
  return { configured: true, ok: true, documents };
}

export async function searchUserDirectory(env, requesterId, query = '') {
  // نص فارغ (أو مسافات فقط) لا يُبحث به: البحث يحتاج مدخلاً حقيقياً.
  // أما الأشكال العربية المتكافئة فتتولاها `matchesUserQuery` بالتوحيد.
  if (query.trim().length < 1) {
    return { configured: true, ok: true, users: [] };
  }
  // TODO: Migrate to Algolia for full-text search
  const candidates = await listAllUsers(env);
  if (!candidates.configured || !candidates.ok) {
    return { configured: candidates.configured, ok: false, users: [] };
  }
  const requesterBlocked = await blockedIds(env, requesterId);
  const users = [];
  for (const document of candidates.documents) {
    const userId = document.name?.split('/').pop() || '';
    if (!isDocumentId(userId) || userId === requesterId) continue;
    if (requesterBlocked.has(userId)) continue;
    // v12 (قرار المالك): من فعّل وضع الخفاء لا يظهر في البحث بالاسم.
    if (isHiddenFromDirectory(document)) continue;
    const user = publicUser(document, userId);
    if (!matchesUserQuery(user, query)) continue;
    // v12: قراءة مستند الحظر بعد المطابقة المحلية: للمطابقين فقط (النتيجة نفسها).
    if (await blocksRequester(env, userId, requesterId)) continue;
    users.push(user);
  }
  users.sort((first, second) => first.displayName.localeCompare(second.displayName));
  return { configured: true, ok: true, users: users.slice(0, 100) };
}

export function hasFreshOnlinePresence(document, now = Date.now()) {
  const fields = document?.fields || {};
  if (fields.presence?.stringValue !== 'online') return false;
  const rawTimestamp = fields.presenceUpdatedAt?.timestampValue || fields.updatedAt?.timestampValue;
  if (!rawTimestamp) return false;
  const timestamp = Date.parse(rawTimestamp);
  if (!Number.isFinite(timestamp)) return false;
  return timestamp >= now - ONLINE_PRESENCE_MAX_AGE_MS && timestamp <= now + 60 * 1000;
}

/// ملخّص الغرفة الذي يُعرض لأي مستخدم متصل.
///
/// **ما لا يُرسل عمداً:** اسم الغرفة. الغرفة الخاصة بابها مغلق، واسمها قد يكون
/// اسم صاحبها أو وصفاً يكشف علاقة أو موضوعاً — فلا يُسرَّب لأي متصل لا صلة له.
///
/// **وما يُرسل:** `type` (نوع الطاولة) و`accessMode` (طريقة الدخول). كلاهما
/// **بمستوى النوع لا الهوية**: «ورقة مقص» و«يُستأذن» صفتان تصفان أي غرفة من
/// ذلك النوع، ولا تدلّان على غرفة بعينها. وهما لازمان ليُقال للصديق «متصل في
/// غرفة ورقة مقص خاصة بالاستئذان» بدل «متصل في غرفة خاصة» المبهمة.
///
/// **وكان `type` يُحجب عن الخاصة** فترتدّ كل الغرف الخاصة إلى نص واحد؛ وهذا
/// سبب الشكوى («لا يذكر لي أيّ غرفة»).
async function publicRoomSummary(env, roomId) {
  if (!isDocumentId(roomId)) return null;
  const room = await readFirestoreDocument(env, `rooms/${roomId}`);
  if (!room.ok) return null;
  return roomSummaryFromFields(room.data?.fields || {});
}

/// قرار الملخّص **معزولاً عن القراءة** ليكون قابلاً للاختبار بلا شبكة.
///
/// **لماذا فُصل؟** لأن ما يُرسل وما يُحجب سياسةٌ لا ينبغي أن تُختبَر عبر
/// Firestore مزيّف. وهذه أخصّ نقطة في الشكوى: نوع الغرفة الخاصة وطريقة دخولها
/// يُرسلان، واسمها لا يُرسل.
export function roomSummaryFromFields(fields) {
  const type = fields.type?.stringValue || 'voiceTable';
  if (fields.privacy?.stringValue !== 'public') {
    // `accessMode` غائب في وثائق قديمة؛ والافتراضي في النموذج `knock`،
    // فالغياب يعني «يُستأذن» لا «غير معروف».
    const accessMode = fields.accessMode?.stringValue === 'password'
      ? 'password'
      : 'knock';
    return { visibility: 'private', type, accessMode };
  }
  return {
    visibility: 'public',
    type,
  };
}

async function blockedIds(env, userId) {
  const result = await listFirestoreDocuments(env, `users/${userId}/blockedUsers`);
  if (!result.ok) return new Set();
  return new Set(
    result.documents
      .map((document) => document.name?.split('/').pop())
      .filter(isDocumentId),
  );
}

async function acceptedFriendIdsFor(env, userId) {
  const ids = new Set();
  const friendSubcollection = await listFirestoreDocuments(env, `users/${userId}/friends`);
  if (friendSubcollection.ok && Array.isArray(friendSubcollection.documents)) {
    for (const doc of friendSubcollection.documents) {
      const friendId = doc.name?.split('/').pop();
      if (isDocumentId(friendId)) ids.add(friendId);
    }
  }
  if (ids.size === 0) {
    const relationships = await listFirestoreDocuments(env, 'friendships');
    if (relationships.ok && Array.isArray(relationships.documents)) {
      for (const document of relationships.documents) {
        const fields = document.fields || {};
        if (fields.status?.stringValue !== 'accepted') continue;
        const participantIds = (fields.participants?.arrayValue?.values || [])
          .map((entry) => entry?.stringValue)
          .filter(isDocumentId);
        if (!participantIds.includes(userId)) continue;
        for (const participantId of participantIds) {
          if (participantId !== userId) ids.add(participantId);
        }
      }
    }
  }
  return ids;
}

async function blocksRequester(env, userId, requesterId) {
  const block = await readFirestoreDocument(
    env,
    `users/${userId}/blockedUsers/${requesterId}`,
  );
  return block.ok;
}

function publicUser(document, userId) {
  const fields = document.fields || {};
  return {
    id: userId,
    displayName: fields.displayName?.stringValue || 'مستخدم',
    handle: fields.handle?.stringValue || '',
    presence: fields.presence?.stringValue || 'offline',
  };
}

// المطابقة انتقلت إلى `arabic_text.js` (`matchesUserQuery`) لأن النسخة القديمة
// كانت `toLowerCase().includes()` بلا تطبيع عربي — وهي التي جعلت «إسلام» لا يجد
// «اسلام الجندي». لا تُعِد نسخة محلية هنا: نسختان تعنيان انحرافاً صامتاً بين
// البحث وقائمة المتصلين.

function isDocumentId(value) {
  return typeof value === 'string' && /^[A-Za-z0-9_-]{1,128}$/.test(value);
}
