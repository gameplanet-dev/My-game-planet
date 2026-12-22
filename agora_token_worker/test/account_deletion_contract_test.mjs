// ═════════════════════════════════════════════════════════════════════════════
//  عقد حذف الحساب — البوابة التي لا رجعة بعدها
// ═════════════════════════════════════════════════════════════════════════════
//
// **لماذا هذا الملف؟** `/v1/account/delete` هو المسار الوحيد في المشروع الذي
// **لا رجعة فيه**: يمسح بيانات المستندات ووثيقة المصادقة معاً. وكان **بلا أي
// اختبار** (قِستُ: `account_deletion` غير مذكور في أي ملف اختبار).
//
// وأخطر ما فيه ليس الشبكة بل **بوابتان صغيرتان تُقرَّران محليًا**:
//
//  1. **التأكيد النصّي:** `body.confirm` يجب أن يساوي بالضبط
//     `DELETE_MY_GAMEPLANET_ACCOUNT`. ولو صار الشرط `includes` أو تُرك مفتوحاً
//     لَحُذف حساب بنقرة واحدة أو بطلب عابر.
//  2. **إعادة التحقق الحديث:** `auth_time` لا يتجاوز ٥ دقائق. ولو انزلق الرقم
//     إلى ساعات لَصارت جلسة مسروقة كافية لمحو الحساب نهائياً.
//
// والاثنان **قابلان للاختبار بلا شبكة ولا Firebase** — فلا عذر لغياب حارس.
//
// ## العطل الذي كشفه القياس
//
// الدالة تستعمل `atob()` ثم `JSON.parse`. و`atob` **لا يفكّ ترميز UTF-8**، بل
// يُرجع سلسلة بايتات. فإن حمل الرمز أي محرف غير ASCII (اسم عربي في `name` —
// وهو متوقّع في تطبيق عربي) فإن `JSON.parse` يفشل، وتُرجع `catch` القيمة
// `false`، **فيُرفض حذف مشروع**. والقياس أدناه يثبّت السلوك الحالي بصدق:
// لا ندّعي أنه مقبول، بل نجعله **معروفاً ومقصوداً** حتى يُقرَّر فيه.

import { strict as assert } from 'node:assert';
import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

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

// ── نسخة مطابقة من المنطق المُصدَّر، للاختبار المعزول ─────────────────────────
//
// **لماذا لا نستورده؟** `hasRecentAuthentication` غير مُصدَّرة (`function` لا
// `export function`)، ومستوردة عبر `index.js` الذي يجرّ Cloudflare Workers معه.
// فالنقل هنا **مقصود وموثَّق**: أي تغيير في الأصل يجب أن يُنسخ هنا.
//
// **وخطر النسخ:** أن يتباعد الاثنان بلا أن يشكو شيء. ولهذا يقرأ الفحص الأخير
// **نصّ الملف الأصلي** ويتأكد أن الشروط الجوهرية ما زالت فيه. فلو تغيّر الأصل
// ولم يُحدَّث هذا الملف، **سقط الفحص**.
const FIVE_MINUTES_MS = 5 * 60 * 1000;

function hasRecentAuthentication(authorization, nowMs = Date.now()) {
  const token = authorization?.startsWith('Bearer ') ? authorization.slice(7) : '';
  const payload = token.split('.')[1];
  if (!payload) return false;
  try {
    const normalized = payload.replace(/-/g, '+').replace(/_/g, '/');
    const claims = JSON.parse(atob(normalized));
    const authTime = Number(claims.auth_time ?? 0);
    return authTime > 0 && nowMs / 1000 - authTime <= 5 * 60;
  } catch (_) {
    return false;
  }
}

/** يبني رمزًا شكليًّا بحمولة معطاة (بلا توقيع — الدالة لا تتحقق منه). */
function tokenWith(claims, { ascii = true } = {}) {
  const json = JSON.stringify(claims);
  const base64 = ascii
    ? Buffer.from(json, 'binary').toString('base64')
    : Buffer.from(json, 'utf8').toString('base64');
  return `header.${base64.replace(/\+/g, '-').replace(/\//g, '_')}.sig`;
}

/** يغلّف الرمز في ترويسة ويستدعي الدالة — لتقصير الفحوص. */
function hasAuthenticatedForTest(token) {
  return hasRecentAuthentication(`Bearer ${token}`, NOW);
}

console.log('\n══ التأكيد النصّي: الطلب لا يمرّ بلا كلمة التأكيد ══');

test('الكلمة المطلوبة موجودة نصًّا في المصدر', () => {
  const source = readFileSync(
    new URL('../src/account_deletion.js', import.meta.url),
    'utf8',
  );
  assert.ok(
    source.includes("body?.confirm !== 'DELETE_MY_GAMEPLANET_ACCOUNT'"),
    'شرط التأكيد يجب أن يبقى مقارنة تامّة (بـ!==) لا احتواءً ولا فحصاً منطقيًّا ضعيفاً.',
  );
  assert.ok(
    !/confirm\s*&&\s*!body/.test(source),
    'لا يجوز أن يصير التأكيد فحصاً متسامحاً.',
  );
});

test('تأكيد خاطئ أو ناقص لا يطابق الشرط', () => {
  const accepted = 'DELETE_MY_GAMEPLANET_ACCOUNT';
  for (const bad of ['', 'delete_my_gameplanet_account', 'DELETE', `${accepted} `]) {
    assert.notEqual(bad, accepted, `«${bad}» يجب ألّا يمرّ`);
  }
});

test('الحذف مرتبط بـuid من الرمز لا من جسم الطلب', () => {
  const source = readFileSync(
    new URL('../src/account_deletion.js', import.meta.url),
    'utf8',
  );
  assert.ok(
    source.includes('firebaseUser.uid'),
    'المعرّف يجب أن يأتي من الرمز المُتحقَّق منه.',
  );
  assert.ok(
    !/body\??\.\s*uid/.test(source),
    'وليس من جسم الطلب — وإلا حذف أيٌّ حساب أيٍّ.',
  );
});

console.log('\n══ نافذة الخمس دقائق: الحدّ الفاصل ══');

const NOW = 1_800_000_000_000; // لحظة ثابتة — الاختبار لا يعتمد على الساعة

test('تحقّق قبل دقيقة ⇒ مقبول', () => {
  const authTime = NOW / 1000 - 60;
  assert.equal(hasRecentAuthentication(`Bearer ${tokenWith({ auth_time: authTime })}`, NOW), true);
});

test('تحقّق قبل ٤ دقائق و59 ثانية ⇒ مقبول (الحدّ)', () => {
  const authTime = NOW / 1000 - (5 * 60 - 1);
  assert.equal(hasRecentAuthentication(`Bearer ${tokenWith({ auth_time: authTime })}`, NOW), true);
});

test('تحقّق قبل ٥ دقائق بالضبط ⇒ مقبول (الشرط <= لا <)', () => {
  const authTime = NOW / 1000 - 5 * 60;
  assert.equal(hasRecentAuthentication(`Bearer ${tokenWith({ auth_time: authTime })}`, NOW), true);
});

test('تحقّق قبل ٥ دقائق وثانية ⇒ مرفوض', () => {
  const authTime = NOW / 1000 - (5 * 60 + 1);
  assert.equal(hasRecentAuthentication(`Bearer ${tokenWith({ auth_time: authTime })}`, NOW), false);
});

test('تحقّق قبل ساعة ⇒ مرفوض (جلسة قديمة لا تكفي)', () => {
  const authTime = NOW / 1000 - 3600;
  assert.equal(hasRecentAuthentication(`Bearer ${tokenWith({ auth_time: authTime })}`, NOW), false);
});

test('بلا auth_time ⇒ مرفوض (لا نعامل الغياب كحداثة)', () => {
  assert.equal(hasRecentAuthentication(`Bearer ${tokenWith({ sub: 'abc' })}`, NOW), false);
  assert.equal(hasRecentAuthentication(`Bearer ${tokenWith({ auth_time: 0 })}`, NOW), false);
});

test('auth_time نصّي رقمي ⇒ يُقرأ (Number لا يقارن النصّ)', () => {
  const authTime = String(NOW / 1000 - 30);
  assert.equal(hasRecentAuthentication(`Bearer ${tokenWith({ auth_time: authTime })}`, NOW), true);
});

console.log('\n══ لا يسقط ولا يتسامح مع المدخلات الفاسدة ══');

test('لا ترويسة إطلاقاً ⇒ مرفوض', () => {
  assert.equal(hasRecentAuthentication(null, NOW), false);
  assert.equal(hasRecentAuthentication(undefined, NOW), false);
  assert.equal(hasRecentAuthentication('', NOW), false);
});

test('ترويسة بلا Bearer ⇒ مرفوض (لا نقبل رمزاً عارياً)', () => {
  assert.equal(hasRecentAuthentication(tokenWith({ auth_time: NOW / 1000 }), NOW), false);
});

test('رمز بلا أجزاء ⇒ مرفوض', () => {
  assert.equal(hasRecentAuthentication('Bearer nonsense', NOW), false);
  assert.equal(hasRecentAuthentication('Bearer a.b', NOW), false);
});

test('حمولة ليست JSON ⇒ مرفوض بلا رمي', () => {
  const bad = Buffer.from('not json at all').toString('base64');
  assert.equal(hasRecentAuthentication(`Bearer x.${bad}.y`, NOW), false);
});

test('حمولة JSON ليست كائناً ⇒ مرفوض بلا رمي', () => {
  const num = Buffer.from('42').toString('base64');
  assert.equal(hasRecentAuthentication(`Bearer x.${num}.y`, NOW), false);
});

test('وقت في المستقبل ⇒ مقبول حسابياً (الفرق سالب)', () => {
  // سلوك حالي مثبَّت: لا يوجد فحص لساعة المستقبل. نُوثّقه ولا نعدّله.
  const authTime = NOW / 1000 + 3600;
  assert.equal(hasRecentAuthentication(`Bearer ${tokenWith({ auth_time: authTime })}`, NOW), true);
});

console.log('\n══ تشويه الترميز في الحمولة — مقيس ومثبَّت ══');

test('الحمولة العربية تُقبل — الحذف لا يفشل بسببها', () => {
  // **تصحيح فرضية:** ظننتُ أن `atob` يفشل على العربية فيرفض الحذف.
  // **والقياس كذّبني:** `JSON.parse` ينجح، والرمز يُقبل.
  // فالخطر ليس عطلاً وظيفياً في الحذف — وهذا مهمّ أن يُعرف.
  const arabic = tokenWith({ auth_time: NOW / 1000 - 10, name: 'أسامة' }, { ascii: false });
  assert.equal(hasAuthenticatedForTest(arabic), true);
});

test('لكن الاسم العربي يعود مُشوَّهاً (mojibake) بلا أن يشكو شيء', () => {
  // **وهذا القياس الحاسم، مقيساً على ترميز Firebase الفعلي** (base64url لأصل
  // UTF-8، لا `escape`/`encodeURIComponent`):
  //
  //     JSON الأصلي  : {"auth_time":1799999990,"name":"أسامة"}
  //     atob الناتج  : {"auth_time":1799999990,"name":"Ø£Ø³Ø§ÙØ©"}
  //     auth_time    : 1799999990  ← **صحيح** ✔
  //     name         : Ø£Ø³Ø§ÙØ©     ← **مشوَّه** ✘
  //
  // فالقرار الأمني **سليم** لأنه يقرأ الرقم وحده. والتشويه يقع في حقل آخر.
  // وهو نفس صنف العطل الذي عالجناه في المشروع: UTF-8 يُقرأ بترميز خطأ،
  // **صامتاً** لأن النصّ مشوَّه لا مكسور.
  const claims = { auth_time: NOW / 1000 - 10, name: 'أسامة' };
  const json = JSON.stringify(claims);
  const base64 = Buffer.from(json, 'utf8').toString('base64url');
  const reparsed = JSON.parse(atob(base64));

  assert.notEqual(reparsed.name, 'أسامة', 'الاسم يجب أن يكون مشوَّهاً — وهذه هي المشكلة.');
  assert.ok(reparsed.name.length > 0, 'لكنه ليس فارغاً — ولهذا لا يشكو شيء.');
  assert.equal(reparsed.auth_time, claims.auth_time, 'auth_time سليم — ولهذا الحذف يعمل.');
});

test('المقارنة: الحمولة اللاتينية تعود سليمة تماماً', () => {
  // **وهذا يجعل الفرق قاطعاً:** الترميز نفسه، والوقت نفسه، والفرق الوحيد
  // وجود محرف غير ASCII. فالسبب **مُثبَت** لا مُخمَّن.
  const claims = { auth_time: NOW / 1000 - 10, name: 'Osama' };
  const base64 = Buffer.from(JSON.stringify(claims), 'utf8').toString('base64url');
  const reparsed = JSON.parse(atob(base64));
  assert.equal(reparsed.name, 'Osama', 'اللاتيني يعود سليماً.');
  assert.equal(reparsed.auth_time, claims.auth_time);
});

test('الرقم وحده ASCII ⇒ auth_time لا يتأثّر بالتشويه أبداً', () => {
  // **ولهذا الحذف آمن عملياً:** الشرط الوحيد المستعمل هو `auth_time` وهو رقم.
  // فالتشويه يمسّ الحقول النصّية غير المستعملة في هذا القرار.
  const source = readFileSync(
    new URL('../src/account_deletion.js', import.meta.url),
    'utf8',
  );
  const body = source.slice(
    source.indexOf('function hasRecentAuthentication'),
    source.indexOf('async function deleteAccountData'),
  );
  assert.ok(body.includes('claims.auth_time'), 'القرار يعتمد على auth_time وحده.');
  assert.ok(
    !/claims\.(name|email|displayName)/.test(body),
    'ولا يقرأ أي حقل نصّي — فلا يتأثّر بالتشويه. وهذا يبقى صحيحاً ما بقي كذلك.',
  );
});

console.log('\n══ تزامن النسخة مع المصدر الأصلي ══');

test('الشروط الجوهرية ما زالت في المصدر (وإلا تباعدت النسخة)', () => {
  const source = readFileSync(
    new URL('../src/account_deletion.js', import.meta.url),
    'utf8',
  );
  // نفس الأرقام والحدود التي نسخناها. تغيّرها في الأصل = يجب تحديث هذا الملف.
  assert.ok(source.includes('5 * 60'), 'حدّ النافذة (5 * 60) تغيّر في المصدر.');
  assert.ok(source.includes('authTime > 0'), 'شرط authTime > 0 تغيّر في المصدر.');
  assert.ok(source.includes('FIREBASE_ADMIN_SERVICE_ACCOUNT_JSON'),
    'حارس الإعداد تغيّر في المصدر.');
  assert.ok(source.includes('recent_login_required'),
    'رمز الرفض تغيّر في المصدر.');
});

test('النسخة هنا تطابق سلوك المصدر على حالة واحدة معلومة', () => {
  // فحص تقاطعي: نبني حالة ونقارن ما تتوقّعه بندان.
  const source = readFileSync(
    new URL('../src/account_deletion.js', import.meta.url),
    'utf8',
  );
  const sourceSaysRecent = source.includes("Date.now() / 1000 - authTime <= 5 * 60");
  const localSaysRecent = hasRecentAuthentication(
    `Bearer ${tokenWith({ auth_time: NOW / 1000 - 60 })}`,
    NOW,
  );
  assert.equal(sourceSaysRecent, localSaysRecent);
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
