// ═════════════════════════════════════════════════════════════════════════════
//  قرار مصير غرفة حُظر مالكها — دالّة خالصة
// ═════════════════════════════════════════════════════════════════════════════
//
// **لماذا ملف مستقل:** القرار له ثلاثة فروع (حذف الغرفة، نقل الملكية، إبقاء
// الغرفة)، وكلٌّ منها يترتّب عليه كتابة في Firestore. ولو بقي القرار داخل
// `index.js` لاحتاج اختباره بيئة Cloudflare كاملة — وهي غير متاحة هنا — فبقي
// بلا حارس. وهذا نفس السبب الذي جعل `resolveDeviceOutcome` في ملفه.
//
// **العطل الذي يخدمه:** كان `removeBannedUserFromRoom` تُرجع `false` فوراً
// إذا كان المحظور مالكاً. والنيّة سليمة (لا تحذف وثيقة المالك فتُيتَّم الغرفة)
// لكن النتيجة أن المالك المحظور يبقى مالكاً حتى بعد منعه من الدخول: غرفة لا
// يستطيع فتحها ولا يستطيع غيره إدارتها، تنتظر منبّه الكنس ١٢٠ ثانية — أو
// تبقى معلّقة أبداً إن كان هو العضو الوحيد.

/// يقرّر ما يُفعل بغرفة مالكها محظور.
///
/// @param {{ ownerId: string, members: Array<object> }} input
///   `members` وثائق Firestore كما يعيدها `listFirestoreDocuments`.
/// @returns {{ action: 'deleteRoom'|'transfer', successorId?: string,
///             ownerHadMembership: boolean }}
///
/// **`ownerHadMembership` ليست تفصيلاً:** عدّاد `memberCount` يعدّ وثائق
/// العضوية لا الأشخاص. فمالكٌ يملك غرفة بلا وثيقة عضو (غادرها وبقيت باسمه)
/// ليس معدوداً فيها، وإنقاص العدّاد عنه يجعله ناقصاً بمقدار واحد — أي أن
/// «إصلاح» العدّاد يصنع خطأً جديداً في الاتجاه المعاكس.
export function planBannedOwnerExit({ ownerId, members }) {
  const documents = Array.isArray(members) ? members : [];
  const ownerSuffix = `/${ownerId}`;
  const ownerHadMembership = documents.some(
    (document) => typeof document?.name === 'string' && document.name.endsWith(ownerSuffix),
  );

  // **البشر وحدهم يصلحون خلفاء.** البوت لا يفتح تطبيقاً ولا يدير غرفة، ونقل
  // الملكية إليه يجعل الغرفة ملكاً لمن لا وجود له — وهو نفس العطل بصيغة أخرى.
  const humanSuccessors = documents
    .filter((document) => typeof document?.name === 'string')
    .filter((document) => !document.name.endsWith(ownerSuffix))
    .filter((document) => document?.fields?.isBot?.booleanValue !== true)
    .sort(compareMemberDocuments);

  if (humanSuccessors.length === 0) {
    return { action: 'deleteRoom', ownerHadMembership };
  }
  const successorId = humanSuccessors[0].name.split('/').pop();
  return { action: 'transfer', successorId, ownerHadMembership };
}

/// ترتيب الأعضاء حسب وقت الانضمام (الأقدم أولاً)، ثم بالاسم للثبات عند
/// تعادل الأوقات. نسخة محلية لأن هذا الملف لا يستورد `index.js`.
export function compareMemberDocuments(left, right) {
  const leftJoinedAt = Date.parse(left?.fields?.joinedAt?.timestampValue || '');
  const rightJoinedAt = Date.parse(right?.fields?.joinedAt?.timestampValue || '');
  const leftTime = Number.isFinite(leftJoinedAt) ? leftJoinedAt : Number.MAX_SAFE_INTEGER;
  const rightTime = Number.isFinite(rightJoinedAt) ? rightJoinedAt : Number.MAX_SAFE_INTEGER;
  return leftTime - rightTime || String(left?.name ?? '').localeCompare(String(right?.name ?? ''));
}
