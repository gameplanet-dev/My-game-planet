// ═════════════════════════════════════════════════════════════════════════════
//  عقد حرّاس الإشراف — ما لا يجوز أن يُحظر، وما يجب أن يُنظَّف عند الحظر
// ═════════════════════════════════════════════════════════════════════════════
//
// **لماذا عقدٌ على المصدر لا اختبار سلوكي؟** لأن `handleModerateUser` ليست
// مُصدَّرة، وهي تستدعي `verifyFirebaseUser` الذي يفكّ رمز Firebase حقيقياً.
// فاختبارها سلوكياً يحتاج `wrangler dev` وشبكة (انظر `test/integration/`،
// وهو لا يعمل في بيئة بلا شبكة). والعقد النصّي هنا **أضعف من اختبار سلوكي
// بصدق**، لكنه يمنع بالضبط العطل الذي حدث: أن يُحذف الحارس أو يُعاد ترتيبه
// في صمت. والسلوك الفعلي مُثبَّت حيث يمكن: القواعد في
// `tool/verify_firestore_rules.py`، ومنطق أثر الجهاز في
// `test/moderation_outcome_test.mjs`.
//
// **العطلان المحروسان:**
//
// 1. **حظر مشرف أو حظر النفس.** لم يكن هناك حارس أصلاً. فمشرف يستطيع حظر
//    مشرف آخر — وقد يكون هو المسؤول الوحيد القادر على فكّ الحظر، فيُقفل
//    المركز على الجميع. وحظر النفس يعطّل حساب من بيده المفتاح.
//    ومصدر الخطر ليس الواجهة: شاشة تفاصيل البلاغ تعرض زرّ حظر لمعرّف يكتبه
//    **المُبلِّغ**، ثم يُقنع مشرفاً آخر بالضغط عليه. فالمنع في الخادم.
//
// 2. **حظرٌ لا يُنظّف.** كان الحظر يكتب `isBanned` ويترك `presence: 'online'`
//    و`activeRoomId` كما هي، ويترك وثيقة العضوية في الغرفة. فيظهر المحظور
//    «متصل الآن» في قوائم الآخرين، ويبقى شبحاً في غرفة، وعدّاد أعضائها
//    لا ينقص. فالحظر يجب أن يقطع الحضور ويُخرجه من غرفته.
//
// **والترتيب محروس أيضاً:** الحارس يجب أن يقع **قبل** أي كتابة. ولو وقع بعدها
// لكان الحظر قد نُفِّذ ثم رُفض الطلب — أسوأ من عدم الحارس.
// ═════════════════════════════════════════════════════════════════════════════

import { strict as assert } from 'node:assert';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

const here = dirname(fileURLToPath(import.meta.url));
const source = readFileSync(join(here, '..', 'src', 'index.js'), 'utf8');
const store = readFileSync(
  join(here, '..', 'src', 'report_evidence_store.js'),
  'utf8',
);

let failures = 0;
function check(name, body) {
  try {
    body();
    console.log(`  ✔ ${name}`);
  } catch (error) {
    failures += 1;
    console.log(`  ✘ ${name}\n      ${error.message}`);
  }
}

/// موضع أول ظهور، أو -1.
function at(needle) {
  return source.indexOf(needle);
}

console.log('');
console.log('حرّاس الإشراف — الحظر الذاتي وحظر المشرفين');

check('الحارس يرفض حظر النفس برمز معلن', () => {
  assert.ok(at("cannot_ban_self") > 0, 'غاب رمز cannot_ban_self');
  assert.ok(
    source.includes('targetUserId === firebaseUser.uid'),
    'غاب شرط «الهدف هو نفس المستخدم»',
  );
});

check('الحارس يرفض حظر مشرف آخر', () => {
  assert.ok(at('cannot_ban_admin') > 0, 'غاب رمز cannot_ban_admin');
  assert.ok(
    source.includes("targetRole === 'admin'"),
    'غاب فحص دور الهدف',
  );
  assert.ok(
    !source.includes('SYSTEM_ADMIN_EMAILS'),
    'عادت قائمة بريد المشرفين — حُذفت في المرحلة الأمنية الأولى',
  );
  assert.ok(
    source.includes('cannot_remove_last_admin') &&
      source.includes('cannot_remove_own_admin'),
    'غاب حارسا عزل الذات وآخر مشرف',
  );
});

check('الحارسا يقعان قبل أي كتابة على وثيقة الهدف', () => {
  const banGuard = at('cannot_ban_admin');
  // أول كتابة على الهدف بعد قراءته — يجب أن تكون بعد الحارسين.
  const firstWrite = at('users/${targetUserId}?updateMask');
  assert.ok(banGuard > 0, 'غاب الحارس');
  if (firstWrite > 0) {
    assert.ok(
      banGuard < firstWrite,
      'الحارس بعد الكتابة: يُنفَّذ الحظر ثم يُرفض الطلب',
    );
  }
});

console.log('');
console.log('تنظيف الحظر — الحضور والغرفة والقائمة');

check('الحظر يكتب isBanned ويقطع الحضور ويُخرج من الغرفة', () => {
  for (const field of ['isBanned', 'bannedAt', 'presence', 'activeRoomId']) {
    assert.ok(
      source.includes(`${field}:`),
      `الحظر لا يكتب ${field} — فيبقى المحظور «متاحاً» في قوائم الآخرين`,
    );
  }
  assert.ok(
    source.includes("presence: { stringValue: 'offline' }"),
    'الحضور لا يُقطع إلى offline',
  );
});

check('الحظر يُخرج المحظور من غرفته لا يتركه شبحاً', () => {
  assert.ok(
    source.includes('removeBannedUserFromRoom'),
    'غابت دالة إخراج المحظور من الغرفة',
  );
  assert.ok(
    source.includes('memberCount'),
    'لا تنقيص لعدّاد الأعضاء — تبقى الغرفة تعدّ من ليس فيها',
  );
});

check('إخراج المحظور لا يمسّ مالك الغرفة', () => {
  // حذف وثيقة عضوية المالك يفتح `canDeleteRoom` (القاعدة تبني الحذف على غياب
  // وثيقة المالك) — أي أن حظر مالك غرفة كان سيُسقط غرفته كلها.
  assert.ok(
    source.includes('ownerId') && source.includes('owner'),
    'لا فحص لمالك الغرفة قبل الحذف',
  );
  assert.ok(
    /ownerId[\s\S]{0,400}?(return|if)/.test(source),
    'لا حارس واضح للمالك',
  );
});

console.log('');
console.log('حذف دليل البلاغ — الهوية من الرمز لا من الطلب');

check('مسار الحذف يمرّر الهوية في ترويسة يكتبها الموجّه', () => {
  assert.ok(
    source.includes("'X-Requester-Id': firebaseUser.uid"),
    'الهوية لا تُمرَّر من الرمز — فيستطيع حاذف أن ينتحل غيره',
  );
  assert.ok(
    source.includes("'X-Requester-Admin'"),
    'لا يُمرَّر دور المشرف — فيُرفض المشرف أو يُقبل غير المشرف',
  );
});

check('المخزن يرفض حذف دليل غيره لغير المشرف', () => {
  assert.ok(
    store.includes("error: 'forbidden'") && store.includes('reporterId'),
    'لا فحص لصاحب الدليل في المخزن',
  );
  assert.ok(
    store.includes("X-Requester-Admin"),
    'المخزن لا يقرأ دور المشرف',
  );
});

check('الرفع فوق دليل قائم ممنوع (الدليل لا يُستبدل بعد رفعه)', () => {
  assert.ok(
    store.includes("error: 'evidence_exists'"),
    'غاب منع الكتابة الفوقية — فيُستبدل دليل قضية بدليل آخر بالمعرّف نفسه',
  );
});

console.log('');
if (failures > 0) {
  console.log(`  النتيجة: ${failures} فشل`);
  process.exit(1);
}
console.log('  النتيجة: كل عقود الإشراف سليمة');
