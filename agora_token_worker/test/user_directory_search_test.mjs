// عقد البحث في دليل المستخدمين.
//
// **الشكوى التي يحرسها هذا الملف (حرفياً):**
//   «أضغط على إضافة صديق، أكتب اسمه في المنصة، أضغط بحث، يقول لي لا يوجد
//    مستخدم بهذا الاسم وأنا متأكد أنه يوجد.»
//
// **السبب المُقاس على ٢٩ مستخدماً حقيقياً في الإنتاج:** المطابقة كانت
// `toLowerCase().includes()` بلا تطبيع عربي، فسقطت ثلاثة أسماء فعلية:
//   «إسلام» ✗ «اسلام الجندي» · «أحمد» ✗ «احمد محمد درغام» · «يحيي» ✗ «يحيى الجزائري»
//
// الأسماء في هذا الملف **منسوخة من قاعدة البيانات الحقيقية** لا مُختلقة،
// لأن عطل التطبيع لا يظهر إلا بأشكال كتابة حقيقية.
//
// **حدّ هذا الفحص:** لا يلمس Firestore ولا الشبكة ولا التحقق من الرمز. يغطي
// المطابقة وحدها — وهي موضع العطل. أما الترقيم فيُغطّى بحارس منفصل أدناه.
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';

import { matchesUserQuery, normalizeArabic } from '../src/arabic_text.js';

let passed = 0;
const failures = [];

function check(name, fn) {
  try {
    fn();
    passed += 1;
    console.log(`  ✓ ${name}`);
  } catch (error) {
    failures.push({ name, error });
    console.log(`  ✗ ${name}\n      ${error.message}`);
  }
}

/// أسماء حقيقية من `users` في الإنتاج (٢٩ وثيقة، ١٩ منها لها اسم).
const REAL_USERS = [
  { displayName: 'medo medo', handle: 'medo' },
  { displayName: 'احمد محمد درغام', handle: 'uiopasdfghjklzx' },
  { displayName: 'karim Ammar', handle: 'r3dwhhh7tlf3xxx' },
  { displayName: 'زياد علام', handle: 'zyadalam' },
  { displayName: 'اسلام الجندي', handle: 'mmm' },
  { displayName: 'يحيى الجزائري', handle: 'yahiayahia54321' },
  { displayName: 'player2026', handle: 'tester2026' },
  { displayName: 'وليد', handle: 'wali54' },
];

/// المطابقة **القديمة** — تُبقى هنا لتُثبت أن العطل حقيقي لا مُتخيَّل.
function legacyMatch(user, query) {
  const q = query.trim().toLowerCase();
  if (!q) return true;
  return (
    user.handle.toLowerCase().includes(q) ||
    user.displayName.toLowerCase().includes(q)
  );
}

const find = (query) => REAL_USERS.filter((u) => matchesUserQuery(u, query));
const findLegacy = (query) => REAL_USERS.filter((u) => legacyMatch(u, query));

console.log('\n— العطل الحقيقي: أشكال الألف والياء —');

check('«إسلام» تجد «اسلام الجندي» (إ ← ا)', () => {
  assert.equal(find('إسلام').length, 1);
  assert.equal(find('إسلام')[0].handle, 'mmm');
});

check('«أحمد» تجد «احمد محمد درغام» (أ ← ا)', () => {
  assert.equal(find('أحمد').length, 1);
  assert.equal(find('أحمد')[0].handle, 'uiopasdfghjklzx');
});

check('«يحيي» تجد «يحيى الجزائري» (ي ← ى)', () => {
  assert.equal(find('يحيي').length, 1);
  assert.equal(find('يحيي')[0].handle, 'yahiayahia54321');
});

check('**الكود القديم كان يفشل في الثلاثة** — العطل مُثبَت لا مُفترَض', () => {
  assert.equal(findLegacy('إسلام').length, 0, 'القديم كان يجب أن يفشل');
  assert.equal(findLegacy('أحمد').length, 0, 'القديم كان يجب أن يفشل');
  assert.equal(findLegacy('يحيي').length, 0, 'القديم كان يجب أن يفشل');
});

check('الأسماء بلا اختلاف شكل ما زالت تعمل (لا انحدار)', () => {
  assert.equal(find('وليد').length, 1);
  assert.equal(find('الجزائري').length, 1);
  assert.equal(find('medo').length, 1);
  assert.equal(find('karim').length, 1);
});

check('الاتجاه المعاكس أيضاً: البحث بالأصل يجد المُطبَّع', () => {
  // من كتب «اسلام» وجد من كُتب «إسلام»؟ لا يوجد هنا، لكن المطابقة يجب أن
  // تكون متماثلة: التوحيد يطبَّق على الطرفين.
  assert.equal(find('اسلام').length, 1);
  assert.equal(find('احمد').length, 1);
  assert.equal(find('يحيى').length, 1);
});

console.log('\n— التطبيع: الحالات المفردة —');

check('التشكيل يُحذف', () => {
  assert.equal(normalizeArabic('مُحَمَّد'), normalizeArabic('محمد'));
  assert.equal(normalizeArabic('أَحْمَد'), 'احمد');
});

check('التطويل يُحذف', () => {
  assert.equal(normalizeArabic('محـــمد'), 'محمد');
});

check('كل صور الألف تُوحَّد', () => {
  for (const form of ['أ', 'إ', 'آ', 'ٱ']) {
    assert.equal(normalizeArabic(form), 'ا', `فشل ${form}`);
  }
});

check('التاء المربوطة تصير هاءً', () => {
  assert.equal(normalizeArabic('فاطمة'), 'فاطمه');
});

check('الهمزة على ياء وواو', () => {
  assert.equal(normalizeArabic('مسئول'), normalizeArabic('مسيول'));
  assert.equal(normalizeArabic('مؤمن'), normalizeArabic('مومن'));
});

check('الأرقام العربية والفارسية تصير لاتينية', () => {
  assert.equal(normalizeArabic('٠١٢٣٤٥٦٧٨٩'), '0123456789');
  assert.equal(normalizeArabic('۰۱۲۳۴۵'), '012345');
  assert.equal(normalizeArabic('player٢٠٢٦'), 'player2026');
});

check('المسافات تُضغط وتُقصّ', () => {
  assert.equal(normalizeArabic('  محمد   علي  '), 'محمد علي');
  assert.equal(normalizeArabic('محمد\tعلي\nحسن'), 'محمد علي حسن');
});

check('اللاتينية تُصغَّر', () => {
  assert.equal(normalizeArabic('MeDo'), 'medo');
});

check('المدخل الفارغ/غير النصي آمن', () => {
  assert.equal(normalizeArabic(null), '');
  assert.equal(normalizeArabic(undefined), '');
  assert.equal(normalizeArabic(''), '');
  assert.equal(normalizeArabic('   '), '');
});

check('الكاف الفارسية والهاء الأردية', () => {
  assert.equal(normalizeArabic('کريم'), normalizeArabic('كريم'));
  assert.equal(normalizeArabic('ہ'), normalizeArabic('ه'));
});

console.log('\n— المطابقة: سلوك الدالة —');

check('نص فارغ يطابق الجميع (القائمة غير المفلترة)', () => {
  assert.equal(find('').length, REAL_USERS.length);
  assert.equal(find('   ').length, REAL_USERS.length);
});

check('نص لا يطابق أحداً يعيد صفراً', () => {
  assert.equal(find('زززززز').length, 0);
  assert.equal(find('qqqq').length, 0);
});

check('المطابقة بالمعرّف (handle) تعمل', () => {
  assert.equal(find('mmm').length, 1);
  assert.equal(find('yahiayahia').length, 1);
});

check('المطابقة بالمعرّف مع اختلاف الحالة اللاتينية', () => {
  assert.equal(find('MMM').length, 1);
  assert.equal(find('YaHiA').length, 1);
});

check('المطابقة جزئية (جزء من الاسم)', () => {
  assert.equal(find('درغام').length, 1);
  assert.equal(find('الجندي').length, 1);
});

check('مستخدم بلا اسم ولا معرّف لا يُطابق نصاً غير فارغ', () => {
  const nameless = { displayName: '', handle: '' };
  assert.equal(matchesUserQuery(nameless, 'محمد'), false);
  assert.equal(matchesUserQuery(nameless, ''), true);
});

check('مستخدم بلا حقول (undefined) لا يرمي استثناءً', () => {
  assert.equal(matchesUserQuery(null, 'محمد'), false);
  assert.equal(matchesUserQuery({}, 'محمد'), false);
  assert.equal(matchesUserQuery(undefined, ''), true);
});

check('حقول غير نصية لا تُسقط المطابقة', () => {
  assert.equal(matchesUserQuery({ displayName: 123, handle: null }, '123'), true);
});

console.log('\n— حارس الترقيم (دَين تقني لا يُنسى) —');

check('البحث يمرّ على كل الصفحات لا الأولى وحدها', () => {
  const source = fs.readFileSync(
    path.join(process.cwd(), 'src', 'user_directory.js'),
    'utf8',
  ).replace(/\r\n/g, '\n');
  assert.ok(
    source.includes('listAllUsers'),
    'البحث لم يعد يستخدم جمع كل الصفحات',
  );
  assert.ok(
    source.includes('nextPageToken'),
    'لم يعد هناك تعامل مع nextPageToken — أي أن البحث سقط إلى الصفحة الأولى',
  );
  assert.ok(
    source.includes('SEARCH_MAX_PAGES'),
    'لا سقف لعدد الصفحات — استعلام قد لا ينتهي',
  );
  // **لا نسخة محلية للمطابقة:** نسختان تعنيان انحرافاً صامتاً بين البحث
  // وقائمة المتصلين (وهو بالضبط ما كان يحدث قبل هذا الإصلاح).
  assert.ok(
    !source.includes('function matchesQuery('),
    'وُجدت نسخة محلية قديمة من المطابقة — احذفها واستخدم matchesUserQuery',
  );
  assert.ok(
    source.includes('matchesUserQuery'),
    'الخادم لا يستخدم المطابقة المُطبَّعة',
  );
});

check('قائمة المتصلين تستخدم نفس المطابقة المُطبَّعة', () => {
  const source = fs.readFileSync(
    path.join(process.cwd(), 'src', 'user_directory.js'),
    'utf8',
  ).replace(/\r\n/g, '\n');
  const onlineBody = source.slice(
    source.indexOf('export async function listOnlineDirectory'),
    source.indexOf('export async function searchUserDirectory'),
  );
  assert.ok(
    onlineBody.includes('matchesUserQuery'),
    'قائمة المتصلين ما زالت تستخدم مطابقة مختلفة عن البحث',
  );
});

console.log(
  `\n${failures.length === 0 ? 'ALL PASS' : 'FAILED'} — ${passed} نجحت، ${failures.length} فشلت`,
);
if (failures.length > 0) {
  for (const { name, error } of failures) {
    console.log(`\n✗ ${name}\n${error.stack}`);
  }
  process.exitCode = 1;
}
