// ═════════════════════════════════════════════════════════════════════════════
//  عقد حالة التطبيق — `appStatusFor`
// ═════════════════════════════════════════════════════════════════════════════
//
// **لماذا هذا الملف؟** `appStatusFor` هي الدالة التي تقرّر **هل يُقفل التطبيق
// على كل مستخدميه ويرسلهم إلى شاشة التحديث**. وكانت **بلا أي اختبار** — صفر.
// وهذا بالضبط الصنف الذي يمرّ فيه العطل صامتاً: القيمة الخطأ لا ترمي استثناء،
// بل تُقفل الناس أو تُتركهم بلا حماية، ولا شيء يشكو.
//
// ## العطل الحقيقي الذي كشفته الحاجة إلى هذا الملف
//
// قِستُ الخادم المنشور بعد `wrangler deploy` مباشرةً، فأعاد
// `minimumSupportedVersion: "1.0.3"` رغم أن `wrangler.toml` يقول `"1.0.4"`.
// **السبب** في الترتيب هنا:
//
//     override.minimumSupportedVersion || env.GAMEPLAN_MIN_SUPPORTED_VERSION
//
// فـ`override` (القيمة المحفوظة في Durable Object) **يتقدّم على الملف** بلا
// إشارة ولا تحذير. فمن يعدّل الملف يظنّ أنه فعّل القفل، **وهو لم يفعّله**.
//
// فالمجموعة أدناه تُثبّت هذا السلوك **نصًّا** — لا لتُباركه بل ليكون معروفاً
// ومقصوداً، فيكفي قراءة هذا الملف لمعرفة أن تعديل الملف وحده لا يكفي.

import { strict as assert } from 'node:assert';
import { appStatusFor } from '../src/app_status.js';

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

console.log('\n══ حالة التطبيق: القيمة الفعّالة وأولوية المصادر ══');

// ── ١ · أولوية المصادر: القيمة المحفوظة تتقدّم على الملف ─────────────────────
//
// **هذا هو العطل المقيس، مثبَّتاً كسلوك معروف.** لو تغيّر الترتيب يوماً
// (فصار الملف يتقدّم) لسقط هذا الفحص، فيعرف من غيّره أنه غيّر **سياسة نشر**.
test('القيمة المحفوظة (override) تتقدّم على متغيّر البيئة', () => {
  const status = appStatusFor(
    { GAMEPLAN_MIN_SUPPORTED_VERSION: '1.0.4' },
    '1.0.4',
    { minimumSupportedVersion: '1.0.3' },
  );
  assert.equal(
    status.minimumSupportedVersion,
    '1.0.3',
    'القيمة المحفوظة يجب أن تتقدّم — وهذا سبب أن تعديل wrangler.toml وحده لا يكفي.',
  );
});

test('بغيب القيمة المحفوظة يعود الاحتياطي إلى متغيّر البيئة', () => {
  const status = appStatusFor({ GAMEPLAN_MIN_SUPPORTED_VERSION: '2.5.0' }, '2.5.0');
  assert.equal(status.minimumSupportedVersion, '2.5.0');
});

test('بغياب الاثنين يعود إلى الاحتياطي الأدنى 1.0.0 — لا إلى قفل عشوائي', () => {
  const status = appStatusFor({}, '1.0.4');
  assert.equal(status.minimumSupportedVersion, '1.0.0');
});

// ── ٢ · قرار القفل: الحدّ الفاصل ─────────────────────────────────────────────
console.log('\n══ الحدّ الفاصل للقفل ══');

test('إصدار أدنى من الحدّ ⇒ updateRequired', () => {
  const status = appStatusFor({ GAMEPLAN_MIN_SUPPORTED_VERSION: '1.0.4' }, '1.0.3');
  assert.equal(status.status, 'updateRequired');
});

test('الإصدار المساوي للحدّ ⇒ online (لا يُقفل نفسه)', () => {
  const status = appStatusFor({ GAMEPLAN_MIN_SUPPORTED_VERSION: '1.0.4' }, '1.0.4');
  assert.equal(status.status, 'online');
});

test('إصدار أعلى ⇒ online', () => {
  const status = appStatusFor({ GAMEPLAN_MIN_SUPPORTED_VERSION: '1.0.4' }, '1.1.0');
  assert.equal(status.status, 'online');
});

test('مقارنة أرقام لا نصوص: 1.0.10 أعلى من 1.0.9', () => {
  // ولو قُورنت نصوصاً لكان '1.0.10' < '1.0.9' — فيُقفل أحدث إصدار!
  const status = appStatusFor({ GAMEPLAN_MIN_SUPPORTED_VERSION: '1.0.9' }, '1.0.10');
  assert.equal(status.status, 'online');
});

// ── ٣ · الأثر المقيس على القيمة الحالية 1.0.3 ────────────────────────────────
console.log('\n══ الأثر المقيس: القيمة الفعّالة الحالية ══');

test('بالقيمة الفعّالة 1.0.3 لا يُقفل أي إصدار مستخدم', () => {
  // وهذا **واقع الخادم الآن**، ونتيجته: لا مستخدم عالق — لكن الحماية
  // المقصودة في wrangler.toml **غير مفعَّلة**. الفحص يوثّق الفرق.
  for (const version of ['1.0.3', '1.0.4', '1.0.5']) {
    const status = appStatusFor({}, version, { minimumSupportedVersion: '1.0.3' });
    assert.equal(status.status, 'online', `الإصدار ${version} يجب أن يبقى online`);
  }
});

test('ولو فُعِّلت 1.0.4 فعلاً لقُفل 1.0.3', () => {
  // وهو **الهدف المقصود** من تعديل الملف. وهذا الفحص يفصل بين «النيّة»
  // و«الواقع»: النيّة تتحقّق هنا، والواقع في الفحص السابق.
  const status = appStatusFor({}, '1.0.3', { minimumSupportedVersion: '1.0.4' });
  assert.equal(status.status, 'updateRequired');
});

// ── ٤ · الصيانة تتقدّم على التحديث ───────────────────────────────────────────
console.log('\n══ الصيانة تتقدّم على التحديث ══');

test('الصيانة تتقدّم: حتى إصدار قديم يرى maintenance لا updateRequired', () => {
  const status = appStatusFor(
    { GAMEPLAN_MAINTENANCE_MODE: 'true' },
    '1.0.0',
    { minimumSupportedVersion: '9.9.9' },
  );
  assert.equal(status.status, 'maintenance');
});

test('الصيانة تُقرأ من الملف بأشكاله المقبولة', () => {
  for (const value of ['1', 'true', 'on', 'maintenance', 'TRUE']) {
    const status = appStatusFor({ GAMEPLAN_MAINTENANCE_MODE: value }, '9.9.9');
    assert.equal(status.status, 'maintenance', `القيمة ${value} يجب أن تفتح الصيانة`);
  }
});

// ── ٥ · رابط التحديث الفارغ — أثره المقيس ────────────────────────────────────
console.log('\n══ رابط التحديث الفارغ ══');

test('الرابط الفارغ يُمرَّر فارغاً — ولا يُخترع رابط', () => {
  // **وأثره أن زر «فتح صفحة التحديث» لا يظهر أصلاً** في التطبيق
  // (`splash_screen.dart` يشترط `isNotEmpty`) — وهذا مقبول صراحةً من المالك.
  const status = appStatusFor(
    { GAMEPLAN_MIN_SUPPORTED_VERSION: '1.0.4', GAMEPLAN_UPDATE_URL: '' },
    '1.0.3',
  );
  assert.equal(status.status, 'updateRequired');
  assert.equal(status.updateUrl, '');
});

test('رابط من القيمة المحفوظة يتقدّم على الملف', () => {
  const status = appStatusFor(
    { GAMEPLAN_UPDATE_URL: 'https://file.example/1.0.3.apk' },
    '1.0.4',
    { updateUrl: 'https://file.example/1.0.4.apk' },
  );
  assert.equal(status.updateUrl, 'https://file.example/1.0.4.apk');
});

// ── ٦ · latestVersion لا ينزل أبداً ──────────────────────────────────────────
console.log('\n══ latestVersion لا ينزل ══');

test('قيمة محفوظة أقدم من الملف لا تُنزل latestVersion', () => {
  // **الحماية من حلقة مفرغة:** لو نزل الرقم لعُرض على المستخدم تحديث إلى
  // نسخة أقدم مما عنده — وهو أسوأ من عدم التحديث.
  const status = appStatusFor(
    { GAMEPLAN_LATEST_VERSION: '1.0.4' },
    '1.0.4',
    { latestVersion: '1.0.2' },
  );
  assert.equal(status.latestVersion, '1.0.4');
});

test('قيمة محفوظة أحدث ترفع latestVersion', () => {
  const status = appStatusFor(
    { GAMEPLAN_LATEST_VERSION: '1.0.4' },
    '1.0.4',
    { latestVersion: '1.1.0' },
  );
  assert.equal(status.latestVersion, '1.1.0');
});

// ── ٧ · لا يسقط بمدخلات فاسدة ───────────────────────────────────────────────
console.log('\n══ لا يسقط بمدخلات فاسدة ══');

test('إصدار غير صالح يُعامل بالاحتياطي ولا يرمي', () => {
  const status = appStatusFor({}, 'not-a-version');
  assert.equal(status.status, 'online');
  assert.ok(status.minimumSupportedVersion.length > 0);
});

test('بيئة فارغة تماماً لا ترمي', () => {
  const status = appStatusFor({}, null);
  assert.ok(['online', 'updateRequired', 'maintenance'].includes(status.status));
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
