// محاكاة سلوك الملكية عند خروج المالك من الغرفة (قتل التطبيق / فقد الاتصال).
// الهدف: التأكد من أن الغرفة لا تبقى «معلّقة» بمالك غائب بينما فيها لاعبون.
//
// نفرّق بين مسارين مستقلين على الخادم:
//   المسار A: منبّه الـ Durable Object (room_presence.js) — ينقل الملكية.
//   المسار B: المتصفّح الدوري (index.js sweepStaleRooms) — الإصلاح الذاتي.
//
// نُنفّذ المنطق فعلياً في JS ببيانات وثائق Firestore مزيّفة (نفس شكل REST).

// **تُستورد لا تُعاد كتابتها.** أرقام حضور الغرفة في `room_presence.js` مصدرها
// الوحيد؛ نسخها هنا تقادمت بصمت مرة (بقيت 45 ثانية و5 دقائق بعد أن تغيّرت)
// فصار الاختبار يشهد لسلوك لم يعد موجوداً.
import {
  LOST_AFTER_MS,
  RESTORE_GRACE_MS,
  CLIENT_HEARTBEAT_MS,
  LONG_DISCONNECT_MS,
} from '../agora_token_worker/src/room_presence.js';

const STALE_ROOM_THRESHOLD_MS = 5 * 60 * 1000;
const MAX_ROOM_AGE_WITHOUT_HEARTBEAT_MS = 15 * 60 * 1000;

// نقطة مرجعية زمنية واحدة لكل السيناريوهات.
const T0 = Date.parse('2026-09-13T12:00:00.000Z');

let pass = 0;
let fail = 0;
const assertEq = (label, actual, expected) => {
  const ok = JSON.stringify(actual) === JSON.stringify(expected);
  if (ok) { pass++; console.log(`  ✓ ${label}`); }
  else { fail++; console.log(`  ✗ ${label}\n      متوقع: ${JSON.stringify(expected)}\n      فعلي : ${JSON.stringify(actual)}`); }
};
const assertTrue = (label, cond) => assertEq(label, Boolean(cond), true);

// ---------- أدوات بناء وثائق بنفس شكل Firestore REST ----------
const iso = (ms) => new Date(ms).toISOString();
const memberDoc = (id, { joinedAt, status, lastSeenAt, isBot = false }) => ({
  name: `projects/p/databases/(default)/documents/rooms/R1/members/${id}`,
  fields: {
    joinedAt: { timestampValue: iso(joinedAt) },
    displayName: { stringValue: id },
    ...(status ? { roomConnectionStatus: { stringValue: status } } : {}),
    ...(lastSeenAt ? { lastSeenAt: { timestampValue: iso(lastSeenAt) } } : {}),
    ...(isBot ? { isBot: { booleanValue: true } } : {}),
  },
});
// ملاحظة مهمة: في index.js يكون المتغيّر fields هو **خريطة الحقول الداخلية**
// (document.fields)، لا غلاف الوثيقة. لذلك roomFields تُرجع الخريطة مباشرة.
const roomFields = ({ ownerId, ownerDisplayName, name, privacy = 'public', updatedAt }) => ({
  ownerId: { stringValue: ownerId },
  ownerDisplayName: { stringValue: ownerDisplayName },
  name: { stringValue: name },
  privacy: { stringValue: privacy },
  updatedAt: { timestampValue: iso(updatedAt) },
});

// ---------- نسخة من منطق index.js (المسار B) ----------
function compareMemberDocuments(left, right) {
  const l = Date.parse(left.fields?.joinedAt?.timestampValue || '');
  const r = Date.parse(right.fields?.joinedAt?.timestampValue || '');
  const lt = Number.isFinite(l) ? l : Number.MAX_SAFE_INTEGER;
  const rt = Number.isFinite(r) ? r : Number.MAX_SAFE_INTEGER;
  return lt - rt || left.name.localeCompare(right.name);
}

// يُرجع {action, successorId} دون كتابة فعلية — نفس قرار الكود الحقيقي.
function sweeperOwnershipDecision({ now, fields, memberDocs }) {
  const ownerId = fields.ownerId?.stringValue || '';
  if (!ownerId || !memberDocs || memberDocs.length === 0) return { action: 'none' };
  const ownerEntry = memberDocs.find((m) => m.name.endsWith(`/${ownerId}`));
  const ownerStatus = ownerEntry?.fields?.roomConnectionStatus?.stringValue;
  const ownerLastSeen = Date.parse(
    ownerEntry?.fields?.lastSeenAt?.timestampValue ||
    ownerEntry?.fields?.updatedAt?.timestampValue || '',
  ) || 0;
  const ownerGone =
    !ownerEntry ||
    ((now - Math.max(ownerLastSeen, 0) > STALE_ROOM_THRESHOLD_MS) &&
      ownerStatus !== 'connected');
  if (!ownerGone) return { action: 'none' };
  const humanSuccessors = memberDocs
    .filter((m) => !m.name.endsWith(`/${ownerId}`))
    .filter((m) => m.fields?.isBot?.booleanValue !== true)
    .sort(compareMemberDocuments);
  if (humanSuccessors.length === 0) return { action: 'none' };
  return { action: 'reassign', successorId: humanSuccessors[0].name.split('/').pop() };
}

// ---------- نسخة من منطق room_presence.removeMemberAfterGrace (المسار A) ----------
function presenceSuccessor({ fields, memberDocs }) {
  const ownerId = fields.ownerId?.stringValue || '';
  const humans = memberDocs
    .filter((m) => m.fields?.isBot?.booleanValue !== true)
    .filter((m) => m.name.split('/').pop() !== ownerId);
  if (humans.length === 0) return null;
  const ownerEntry = memberDocs.find((m) => m.name.endsWith(`/${ownerId}`));
  const ownerJoined = Date.parse(ownerEntry?.fields?.joinedAt?.timestampValue || '');
  const afterOwner = humans
    .filter((m) => Date.parse(m.fields?.joinedAt?.timestampValue || '') > ownerJoined)
    .sort(compareMemberDocuments);
  const ordered = [...humans].sort(compareMemberDocuments);
  return (afterOwner[0] ?? ordered[0]).name.split('/').pop();
}

// ---------- السيناريوهات ----------
console.log('\n== السيناريو 0: خط الزمن السلطوي للحضور (من room_presence.js) ==');
{
  // **علاقات لا أرقام جامدة.** كانت هذه الأسطر تُثبّت ٤٠ و٩٠ حرفيًّا: فتعديل
  // المهلة كان يُسقط الأداة بلا سبب سلوكي، والمهلة الضيّقة (نبضتان = هامش نبضة
  // واحدة) تمرّ لأن رقمها لم يُمسّ. والعلاقة هي التي تحمي السلوك.
  assertTrue(
    `هامش التسامح ≥ ٣ نبضات (المقيس ${LOST_AFTER_MS / CLIENT_HEARTBEAT_MS})`,
    LOST_AFTER_MS >= 3 * CLIENT_HEARTBEAT_MS,
  );
  assertTrue('الطرد لاحق لفقد الاتصال لا متزامن معه', RESTORE_GRACE_MS > 0);
  assertTrue(
    'عتبة الانقطاع الطويل أطول من النبضة (وإلا صُنّفت نبضة ضائعة انقطاعاً طويلاً)',
    LONG_DISCONNECT_MS > CLIENT_HEARTBEAT_MS,
  );
  assertTrue(
    'مهلة الفقدان أطول من عتبة الانقطاع الطويل (وإلا لم تُقرأ العتبة أبداً)',
    LOST_AFTER_MS > LONG_DISCONNECT_MS,
  );
}

console.log('\n== السيناريو 1: المالك يقتل التطبيق، والغرفة فيها لاعبون آخرون ==');
{
  const fields = roomFields({ ownerId: 'owner1', ownerDisplayName: 'سعد', name: 'غرفة سعد', updatedAt: T0 });
  const members = [
    memberDoc('owner1', { joinedAt: T0 - 600000, status: 'connectionLost', lastSeenAt: T0 }),
    memberDoc('p2', { joinedAt: T0 - 500000, status: 'connected', lastSeenAt: T0 + 350000 }),
    memberDoc('p3', { joinedAt: T0 - 400000, status: 'connected', lastSeenAt: T0 + 350000 }),
  ];
  // عند مرحلة فقد الاتصال الملكية تبقى للمالك: مهلة الاستعادة فرصة للعودة،
  // ونزعها فوراً يسلّم غرفة لاعب قد يعود بعد ثوانٍ.
  // **والعنوان يُشتقّ من الثابت لا يُكتب رقماً.** كان يقول «عند 40ث» وبقي بعد
  // رفع المهلة إلى ٧٠، فصار يسمّي لحظةً ليست هي لحظة الفقدان. والفحص نفسه كان
  // سليماً (`now: T0 + LOST_AFTER_MS`) — العنوان وحده كان يكذب.
  assertTrue(`عند ${LOST_AFTER_MS / 1000}ث لا يُنقل فوراً (الملكية تبقى خلال مهلة الاستعادة)`,
    sweeperOwnershipDecision({ now: T0 + LOST_AFTER_MS, fields, memberDocs: members }).action === 'none');
  // المتصفّح الدوري له مهلته الخاصة للجمود (5 دقائق) وهي مسار إصلاح ذاتي
  // مستقل عن الـ DO — لا تُخلط بمهل الحضور.
  const d = sweeperOwnershipDecision({ now: T0 + 345000, fields, memberDocs: members });
  assertEq('بعد تجاوز مهلة جمود المتصفّح تُنقل الملكية لأقدم عضو بشري', d, { action: 'reassign', successorId: 'p2' });
}

console.log('\n== السيناريو 2: المالك يقتل التطبيق، ولا يوجد سوى روبوتات ==');
{
  const fields = roomFields({ ownerId: 'owner1', ownerDisplayName: 'سعد', name: 'غرفة سعد', updatedAt: T0 });
  const members = [
    memberDoc('owner1', { joinedAt: T0 - 600000, status: 'connectionLost', lastSeenAt: T0 }),
    memberDoc('bot1', { joinedAt: T0 - 300000, status: 'connected', lastSeenAt: T0 + 350000, isBot: true }),
  ];
  assertEq('لا تُنقل الملكية لروبوت', sweeperOwnershipDecision({ now: T0 + 345000, fields, memberDocs: members }), { action: 'none' });
  assertEq('مسار الـ DO أيضاً لا يسلّمها لروبوت', presenceSuccessor({ fields, memberDocs: members }), null);
}

console.log('\n== السيناريو 3: المالك عاد خلال مهلة الاستعادة (فقد اتصال فقط) ==');
{
  const fields = roomFields({ ownerId: 'owner1', ownerDisplayName: 'سعد', name: 'غرفة سعد', updatedAt: T0 });
  const members = [
    memberDoc('owner1', { joinedAt: T0 - 600000, status: 'connected', lastSeenAt: T0 + 200000 }),
    memberDoc('p2', { joinedAt: T0 - 500000, status: 'connected', lastSeenAt: T0 + 200000 }),
  ];
  assertEq('المالك المتصل لا تُنزع منه الملكية أبداً',
    sweeperOwnershipDecision({ now: T0 + 600000, fields, memberDocs: members }), { action: 'none' });
}

console.log('\n== السيناريو 4: وثيقة وثيقة المالك مفقودة كلياً (ضياع حالة) ==');
{
  const fields = roomFields({ ownerId: 'owner1', ownerDisplayName: 'سعد', name: 'غرفة سعد', updatedAt: T0 });
  const members = [
    memberDoc('p2', { joinedAt: T0 - 500000, status: 'connected', lastSeenAt: T0 + 350000 }),
    memberDoc('p3', { joinedAt: T0 - 400000, status: 'connected', lastSeenAt: T0 + 350000 }),
  ];
  assertEq('وثيقة مالك مفقودة -> تصحيح ذاتي لأقدم عضو',
    sweeperOwnershipDecision({ now: T0 + 60000, fields, memberDocs: members }),
    { action: 'reassign', successorId: 'p2' });
}

console.log('\n== السيناريو 5: المالك غائب والغرفة لا يوجد فيها بشر (تُحذف لا تُنقل) ==');
{
  const fields = roomFields({ ownerId: 'owner1', ownerDisplayName: 'سعد', name: 'غرفة سعد', updatedAt: T0 });
  const members = [
    memberDoc('owner1', { joinedAt: T0 - 600000, status: 'connectionLost', lastSeenAt: T0 }),
  ];
  assertEq('لا يوجد بشر -> لا نقل ملكية (تُترك للحذف)',
    sweeperOwnershipDecision({ now: T0 + 345000, fields, memberDocs: members }), { action: 'none' });
  assertEq('مسار الـ DO أيضاً لا يجد خلفاً', presenceSuccessor({ fields, memberDocs: members }), null);
}

console.log('\n== السيناريو 6: ترتيب الخلافة صحيح (أقدم انضماماً يفوز) ==');
{
  const fields = roomFields({ ownerId: 'owner1', ownerDisplayName: 'سعد', name: 'غرفة سعد', updatedAt: T0 });
  const members = [
    memberDoc('owner1', { joinedAt: T0 - 900000, status: 'connectionLost', lastSeenAt: T0 }),
    memberDoc('pNew', { joinedAt: T0 - 100000, status: 'connected', lastSeenAt: T0 + 350000 }),
    memberDoc('pOld', { joinedAt: T0 - 700000, status: 'connected', lastSeenAt: T0 + 350000 }),
  ];
  // pOld الأقدم بعد المالك (انضم قبل pNew).
  assertEq('يُختار الأقدم انضماماً بين البشر',
    sweeperOwnershipDecision({ now: T0 + 345000, fields, memberDocs: members }),
    { action: 'reassign', successorId: 'pOld' });
}

console.log('\n== السيناريو 7: idempotency — بعد النقل تصبح الغرفة سليمة ==');
{
  const fields = roomFields({ ownerId: 'owner1', ownerDisplayName: 'سعد', name: 'غرفة سعد', updatedAt: T0 });
  const members = [
    memberDoc('owner1', { joinedAt: T0 - 600000, status: 'connectionLost', lastSeenAt: T0 }),
    memberDoc('p2', { joinedAt: T0 - 500000, status: 'connected', lastSeenAt: T0 + 350000 }),
  ];
  // جولة أولى: نقل.
  const d1 = sweeperOwnershipDecision({ now: T0 + 345000, fields, memberDocs: members });
  assertEq('الجولة الأولى تنقل', d1.action, 'reassign');
  // نحاكي نتيجة النقل: المالك صار p2، وحُذفت وثيقة owner1.
  const after = roomFields({ ownerId: 'p2', ownerDisplayName: 'p2', name: 'غرفة p2', updatedAt: T0 + 345000 });
  const afterMembers = [
    { ...memberDoc('p2', { joinedAt: T0 - 500000, status: 'connected', lastSeenAt: T0 + 350000 }),
      fields: { ...memberDoc('p2', { joinedAt: T0 - 500000 }).fields, role: { stringValue: 'owner' } } },
  ];
  assertEq('الجولة الثانية لا تفعل شيئاً (لا تكرار)',
    sweeperOwnershipDecision({ now: T0 + 400000, fields: after, memberDocs: afterMembers }), { action: 'none' });
}

console.log(`\n──────── النتيجة: ${pass} ناجح · ${fail} فاشل ────────`);
process.exit(fail === 0 ? 0 : 1);
