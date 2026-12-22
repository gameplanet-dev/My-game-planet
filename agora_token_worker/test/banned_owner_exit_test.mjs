// ═════════════════════════════════════════════════════════════════════════════
//  مصير غرفة حُظر مالكها — عقد الدالّة الخالصة
// ═════════════════════════════════════════════════════════════════════════════
//
// **العطل الذي يحرسه هذا الملف:** `removeBannedUserFromRoom` كانت تُرجع
// `false` فوراً إذا كان المحظور مالكاً الغرفة. فالمالك المحظور يبقى مالكاً
// **بعد** منعه من الدخول: غرفة لا يفتحها ولا يستطيع غيره إدارتها، تنتظر
// منبّه الكنس ١٢٠ ثانية — أو تبقى معلّقة أبداً إن كان هو العضو الوحيد.
//
// **ولماذا اختبار الدالّة وحدها كافٍ هنا:** لأن ما كان معطوباً هو **القرار**
// لا الكتابة. والكتابة (`reassignRoomOwnership` / `deleteRoomDataFromFirestore`)
// موجودة ومستخدمة في الكنس منذ قبل. فحين يصير القرار صحيحاً، يصير المسار صحيحاً.
//
// **وحدّ هذا الاختبار يُقال صراحةً:** لا يُثبت أن `index.js` ينادي الدالّة.
// وهذا يُثبته فحص المصدر في آخر الملف: وجود النداء، وغياب `return false`
// القديم عند فرع المالك.

import { strict as assert } from 'node:assert';
import { readFileSync } from 'node:fs';
import { planBannedOwnerExit } from '../src/banned_owner_outcome.js';

let passed = 0;
const failures = [];

function test(name, fn) {
  try {
    fn();
    passed += 1;
    console.log(`  ✔ ${name}`);
  } catch (error) {
    failures.push({ name, error });
    console.log(`  ✘ ${name}`);
    console.log(`      ${error.message.split('\n')[0]}`);
  }
}

const OWNER = 'owner-1';
const MEMBER = 'member-2';
const BOT = 'bot-9';

/// يبني وثيقة عضو كما يعيدها `listFirestoreDocuments`.
function member(id, { joinedAt = '2026-01-01T00:00:00.000Z', isBot = false } = {}) {
  return {
    name: `projects/p/databases/(default)/documents/rooms/r1/members/${id}`,
    fields: {
      joinedAt: { timestampValue: joinedAt },
      ...(isBot ? { isBot: { booleanValue: true } } : {}),
    },
  };
}

console.log('\n══ الغرفة التي ليس فيها أحد غير المالك المحظور ══');

test('مالك وحده ⇒ حذف الغرفة (لا غرفة بلا مالك)', () => {
  const plan = planBannedOwnerExit({ ownerId: OWNER, members: [member(OWNER)] });
  assert.equal(plan.action, 'deleteRoom');
  assert.equal(plan.successorId, undefined, 'الحذف لا يختار خليفة.');
});

test('مالك وحده بلا وثيقة عضو ⇒ حذف الغرفة أيضاً', () => {
  // حالة حقيقية: المالك غادر الغرفة فحُذفت وثيقته وبقيت الغرفة باسمه.
  const plan = planBannedOwnerExit({ ownerId: OWNER, members: [] });
  assert.equal(plan.action, 'deleteRoom');
  assert.equal(plan.ownerHadMembership, false);
});

test('مالك + بوتات فقط ⇒ حذف الغرفة (البوت ليس خليفة)', () => {
  // **هذا الفحص هو سبب وجود الدالّة أصلاً:** لو اعتُبر البوت عضواً بشرياً
  // لنُقلت الملكية إليه، فصارت الغرفة ملكاً لمن لا يفتح تطبيقاً — أي نفس
  // العطل بصيغة أخرى. والغرفة التي لا يسكنها بشر تُحذف.
  const plan = planBannedOwnerExit({
    ownerId: OWNER,
    members: [member(OWNER), member(BOT, { isBot: true })],
  });
  assert.equal(plan.action, 'deleteRoom');
});

console.log('\n══ الغرفة التي فيها عضو بشري آخر ══');

test('عضو بشري واحد ⇒ نقل الملكية إليه', () => {
  const plan = planBannedOwnerExit({
    ownerId: OWNER,
    members: [member(OWNER), member(MEMBER)],
  });
  assert.equal(plan.action, 'transfer');
  assert.equal(plan.successorId, MEMBER);
});

test('عدّة أعضاء ⇒ الأقدم انضماماً هو الخليفة (لا الأول أبجدياً)', () => {
  // **الترتيب بالوقت لا بالاسم:** «الأقدم» هو صاحب الغرفة الفعلي في الغالب.
  // ولو رتّبنا بالاسم لصار الخليفة عشوائياً بحسب معرّف عشوائي.
  const plan = planBannedOwnerExit({
    ownerId: OWNER,
    members: [
      member('zzz-late', { joinedAt: '2026-05-01T00:00:00.000Z' }),
      member('aaa-early', { joinedAt: '2026-01-01T00:00:00.000Z' }),
      member('mmm-middle', { joinedAt: '2026-03-01T00:00:00.000Z' }),
    ],
  });
  assert.equal(plan.successorId, 'aaa-early');
});

test('تعادل الأوقات ⇒ ترتيب بالاسم (ثبات النتيجة)', () => {
  const plan = planBannedOwnerExit({
    ownerId: OWNER,
    members: [
      member('bbb', { joinedAt: '2026-01-01T00:00:00.000Z' }),
      member('aaa', { joinedAt: '2026-01-01T00:00:00.000Z' }),
    ],
  });
  assert.equal(plan.successorId, 'aaa');
});

test('بوت أقدم من البشر لا يُختار خليفة', () => {
  const plan = planBannedOwnerExit({
    ownerId: OWNER,
    members: [
      member(BOT, { isBot: true, joinedAt: '2020-01-01T00:00:00.000Z' }),
      member(MEMBER, { joinedAt: '2026-01-01T00:00:00.000Z' }),
    ],
  });
  assert.equal(plan.action, 'transfer');
  assert.equal(plan.successorId, MEMBER, 'الأقدم تاريخاً بوت ⇒ يجب تخطّيه.');
});

console.log('\n══ العدّاد: يُنقص فقط إن كان المالك معدوداً ══');

test('المالك له وثيقة عضو ⇒ ownerHadMembership صحيح', () => {
  const plan = planBannedOwnerExit({
    ownerId: OWNER,
    members: [member(OWNER), member(MEMBER)],
  });
  assert.equal(plan.ownerHadMembership, true);
});

test('المالك بلا وثيقة عضو ⇒ لا إنقاص للعدّاد', () => {
  // **وهذا ما يمنع «إصلاحاً» يصنع خطأً معاكساً:** `memberCount` يعدّ وثائق
  // العضوية لا الأشخاص. مالك غادر الغرفة وبقيت باسمه ليس معدوداً فيها،
  // وإنقاص العدّاد عنه يجعل الغرفة تعدّ ناقصاً عضواً لم يكن موجوداً.
  const plan = planBannedOwnerExit({ ownerId: OWNER, members: [member(MEMBER)] });
  assert.equal(plan.ownerHadMembership, false);
});

console.log('\n══ مدخلات غير متوقّعة لا تُسقط الدالّة ══');

test('members غير مصفوفة ⇒ لا رمي', () => {
  for (const bad of [undefined, null, 'x', 42, {}]) {
    const plan = planBannedOwnerExit({ ownerId: OWNER, members: bad });
    assert.equal(plan.action, 'deleteRoom');
  }
});

test('وثيقة بلا name ⇒ تُتجاهل ولا تُسقط الدالّة', () => {
  const plan = planBannedOwnerExit({
    ownerId: OWNER,
    members: [{ fields: {} }, null, member(MEMBER)],
  });
  assert.equal(plan.action, 'transfer');
  assert.equal(plan.successorId, MEMBER);
});

console.log('\n══ الربط: هل ينادي index.js هذه الدالّة فعلاً؟ ══');

test('المصدر يستورد الدالّة ويستعمل قرارها', () => {
  const source = readFileSync(new URL('../src/index.js', import.meta.url), 'utf8');
  assert.ok(
    source.includes("from './banned_owner_outcome.js'"),
    'الدالّة لم تعد مستوردة — فالقرار رجع إلى index.js بلا اختبار.',
  );
  assert.ok(
    source.includes('planBannedOwnerExit({ ownerId: uid, members: documents })'),
    'النداء تغيّر — تحقّق أن القرار ما زال يُتّخذ بالدالّة لا بشرط مكتوب هنا.',
  );
});

test('الحارس القديم (المالك ⇒ return false) لم يعد موجوداً', () => {
  // **هذا هو الفحص الذي يحمرّ لو رجع العطل:** السطر كان
  //     if (fields.ownerId?.stringValue === uid) return false;
  // وهو ما جعل المالك المحظور يبقى مالكاً إلى الأبد.
  const source = readFileSync(new URL('../src/index.js', import.meta.url), 'utf8');
  const body = source.slice(
    source.indexOf('async function removeBannedUserFromRoom'),
    source.indexOf('async function removeBannedOwnerFromRoom'),
  );
  assert.ok(
    !/fields\.ownerId\?\.stringValue === uid\)\s*return false/.test(body),
    'عاد الحارس القديم: المالك المحظور يُترك مالكاً.',
  );
  assert.ok(
    body.includes('removeBannedOwnerFromRoom'),
    'فرع المالك لم يعد يُوجَّه إلى المسار الجديد.',
  );
});

// ═════════════════════════════════════════════════════════════════════════════
console.log('\n' + '='.repeat(66));
if (failures.length === 0) {
  console.log(`النتيجة: ${passed} ناجح · 0 فاشل`);
  console.log('='.repeat(66));
  process.exit(0);
}
console.log(`النتيجة: ${passed} ناجح · ${failures.length} فاشل`);
for (const failure of failures) console.log(`  ✘ ${failure.name}`);
console.log('='.repeat(66));
process.exit(1);
