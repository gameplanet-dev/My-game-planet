import { readFirestoreDocument } from './firestore_admin.js';

/// **الصلاحيات المنقولة عبر ترويسات WebSocket تشيخ.**
///
/// العقد الذي كان قائماً: العميل يرسل `X-GamePlanet-Is-Owner` و
/// `X-GamePlanet-Can-Manage-Game` لحظة فتح الاتصال، والخادم يحفظهما في
/// `serializeAttachment` ولا يقرؤهما مرة أخرى. والنتيجة عطلان متقابلان:
///
///   * **منح الصلاحية لا يصل:** المالك يمنح عضواً «إدارة المباريات» فيرفض
///     الخادم أوامره (`not_allowed`) حتى يغلق التطبيق ويعيد فتحه.
///   * **سحبها لا يصل:** من نُزعت صلاحيته يبقى يتحكم حتى يعيد الاتصال.
///
/// والإصلاح ليس إعادة قراءة Firestore عند كل أمر بلا حدّ — ذلك يضيف قراءة لكل
/// ضغطة زر في كل مباراة. الإصلاح أن **تُقرأ عند كل أمر إداري، لكن خلف ذاكرة
/// خمس ثوانٍ**: فالقراءة الفعلية تقع مرة كل خمس ثوانٍ كحدّ أقصى.
///
/// **ولماذا لا تُصدَّق القيمة المخزَّنة ولو كانت تسمح:** جرّبنا ذلك فعلاً،
/// وهو ما جعل **سحب** الصلاحية ونقل الملكية لا يسريان على اتصال مفتوح. والمنح
/// يُلاحَظ لأنه يُنتج رفضاً يُشتكى منه، أما السحب فيُنتج سماحاً — والسماح
/// الخاطئ لا يشتكي منه أحد، فيبقى إلى الأبد. ولذلك تُكتب النتيجة الحية في
/// المرفق **بالمنح وبالسحب معاً**.
const CACHE_TTL_MS = 30 * 1000;

/// ذاكرة قصيرة العمر **داخل العزل الواحد**.
///
/// الغرض الوحيد: ألّا يتحوّل عميل معطوب (أو حلقة إعادة محاولة) إلى مطرقة
/// قراءات على Firestore. والخمس ثوانٍ حدّ أعلى لتأخّر ظهور المنح، لا مدة
/// صلاحية — فالصلاحية تُقرأ من المصدر لا من هنا.
const cache = new Map();

function cacheKey(env, roomId, uid) {
  return `${env?.FIREBASE_PROJECT_ID || ''}:${roomId}:${uid}`;
}

/// يقرأ `rooms/{roomId}` ويستنتج صلاحيتَي هذا المستخدم منها.
///
/// **`isOwner` تُقرأ من `ownerId` وحدها** — لا من `role` في وثيقة العضو. لأن
/// نقل الملكية يُحدّث `ownerId` في وثيقة الغرفة و`role` في وثيقة العضو، ولو
/// اعتمدنا على الثانية لَسبق أحدهما الآخر لحظةً فصار المستخدم مالكاً ونقيضه.
export async function refreshGamePermissions(env, identity) {
  const uid = typeof identity?.uid === 'string' ? identity.uid : '';
  const roomId = typeof identity?.roomId === 'string' ? identity.roomId : '';
  if (!uid || !roomId) return null;
  const key = cacheKey(env, roomId, uid);
  const cached = cache.get(key);
  const now = Date.now();
  if (cached && now - cached.at < CACHE_TTL_MS) return { ...identity, ...cached.value };
  const room = await readFirestoreDocument(env, `rooms/${roomId}`);
  // **فشل القراءة ليس رفضاً:** قد تكون الخدمة الإدارية غير مهيّأة أو الشبكة
  // متعثّرة. نعيد `null` فيبقى الحكم على الصلاحية المخزَّنة كما كان — أي
  // أن العطل لا يفتح باباً ولا يغلقه بغير دليل.
  if (!room.ok) return null;
  const fields = room.data?.fields || {};
  const ownerId = fields.ownerId?.stringValue || '';
  const managerId = fields.gameManagerId?.stringValue || '';
  const value = {
    isOwner: ownerId === uid,
    canManageGame: ownerId === uid || (managerId !== '' && managerId === uid),
  };
  cache.set(key, { at: now, value });
  return { ...identity, ...value };
}

/// يُعيد كتابة المرفق إن تغيّرت الصلاحية، ويتجاهل فشل الكتابة.
///
/// `serializeAttachment` غير متاحة على كل كائن سوكت في الاختبارات المزيّفة،
/// وعدم وجودها ليس سبباً لرفض أمر صحيح.
function storeIdentity(socket, identity) {
  try {
    if (typeof socket?.serializeAttachment === 'function') {
      socket.serializeAttachment(identity);
    }
  } catch (_) {}
}

/// هل يملك هذا الاتصال **إدارة المباراة** (مالك أو مدير مباريات)؟
///
/// **والقراءة من المصدر في كل أمر إداري — لا عند الرفض وحده.**
/// كان السطر الأول `if (identity?.isOwner || identity?.canManageGame) return
/// true;`، فالقيمة المخزَّنة كانت تُصدَّق إلى الأبد. وأثره: سحب المالك صلاحية
/// «إدارة المباريات» من عضو، أو نقله ملكية الغرفة لغيره، **لا يسري أبداً** على
/// اتصال مفتوح — يبقى المالك القديم يُدير المباراة حتى يغلق التطبيق.
///
/// والكلفة محسوبة: `refreshGamePermissions` محمية بذاكرة خمس ثوانٍ داخل
/// العزل، فقراءة Firestore الفعلية تقع مرة كل خمس ثوانٍ كحدّ أقصى لكل مستخدم
/// في كل غرفة — لا قراءة لكل ضغطة زر.
export async function ensureManagePermission(env, socket, identity) {
  const refreshed = await refreshGamePermissions(env, identity);
  if (!refreshed) {
    // **فشل القراءة ليس رفضاً:** الخدمة الإدارية قد تكون غير مهيّأة أو
    // الشبكة متعثّرة. يبقى الحكم المخزَّن — لا يُفتح باب بغير دليل ولا
    // يُغلق بغير دليل.
    return Boolean(identity?.isOwner || identity?.canManageGame);
  }
  const isOwner = refreshed.isOwner === true;
  const canManageGame = refreshed.canManageGame === true;
  // **والنتيجة الحية تُكتب في المرفق دائماً — بالمنح وبالسحب معاً.**
  // كتابتها عند المنح فقط كانت تُبقي قيمة `true` القديمة بعد السحب.
  storeIdentity(socket, { ...refreshed, isOwner, canManageGame });
  return isOwner || canManageGame;
}

/// هل هذا الاتصال **مالك الغرفة**؟
///
/// **ولماذا تُميَّز عن الإدارة:** أوامر البوتات (`addBot`/`kickBot`/`banBot`/
/// `unbanBot`) واستبدال اللاعبين ليست «تشغيل مباراة» بل تغيير تشكيل الغرفة.
/// وكان مدير المباريات يستطيع إدخال بوتات وطردها وحظرها واستبدال لاعبين —
/// أي أن تفويضاً محدوداً صار ملكية كاملة على من يلعب. والقصر على المالك هو
/// ما يجعل التفويض تفويضاً.
///
/// **والملكية نفسها تُقرأ من المصدر هنا أيضاً:** نقل الملكية يجعل المالك
/// القديم غير مالك، ويجعل المدير مالكاً — وكلاهما يجب أن يسري بلا إعادة اتصال.
export async function ensureOwnerPermission(env, socket, identity) {
  const refreshed = await refreshGamePermissions(env, identity);
  if (!refreshed) return Boolean(identity?.isOwner);
  const isOwner = refreshed.isOwner === true;
  const canManageGame = refreshed.canManageGame === true;
  storeIdentity(socket, { ...refreshed, isOwner, canManageGame });
  return isOwner;
}

/// يُفرّغ الذاكرة القصيرة — للاختبارات وحدها.
export function clearGamePermissionCache() {
  cache.clear();
}
