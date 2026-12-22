import assert from 'node:assert/strict';
import {
  PREVIEW_LIMIT,
  newestSurvivors,
  planConversationCleanup,
  survivorSummary,
} from '../src/conversation_cleanup.js';

// ---------------------------------------------------------------------------
// عقد «متى تبقى وثيقة المحادثة ومتى تُحذف؟»
//
// يحرس الشكوى: «أحذف الكل، أخرج، أعود إلى الرسائل الخاصة فأجده هناك برغم أنني
// حذفت رسائلي معه».
//
// العطل الذي يحرسه هذا الملف: شاشة المحادثة تحذف الرسائل (صوتية/كتابية) عبر
// Worker، لكن وثيقة `conversations/{id}` كانت تبقى دائماً — لأن `deleteConversation`
// لم يكن يُنادَى من أي واجهة. والوثيقة هي **مصدر** ظهور الطرف في القائمة:
// الاستعلام `participants arrayContains(uid)`. فحذف الرسائل وحده لا يُخرج أحداً.
//
// والعطل المقابل — الذي يمنعه القرار من الجهة الأخرى: لو حُذفت الوثيقة وفيها
// رسالة، صارت الرسالة يتيمة، لأن قاعدة قراءة الرسائل تشترط وجود وثيقة
// المحادثة (`firestore.rules:604`). فالحذف مشروط بعدّ.
// ---------------------------------------------------------------------------

let failures = 0;
async function check(name, body) {
  try {
    await body();
    console.log(`  ✔ ${name}`);
  } catch (error) {
    failures += 1;
    console.log(`  ✘ ${name}\n      ${error.message}`);
  }
}

console.log('');
console.log('عقد مصير وثيقة المحادثة بعد حذف رسائلها');

await check('المسار الكامل ⇒ حذف الوثيقة، بلا قفل ثانٍ ولا إعادة عدّ', () => {
  const plan = planConversationCleanup({ filterType: null, remainingMessages: 0 });
  assert.equal(plan.deleteDocument, true);
  // القفل مكتوب قبل حذف الرسائل في هذا المسار؛ وكتابته ثانيةً ليست خطأً لكنها
  // تعني أن أحداً نسي الترتيب — فنُثبّت أنه لا يُطلب.
  assert.equal(plan.closeBeforeDelete, false);
  assert.equal(plan.recheckAfterClose, false);
});

await check('المسار الكامل لا يُسأل عن الباقي (لا يُبقي شيئاً أصلاً)', () => {
  // **مدخل غير واقعي عمداً:** عدد غير صفري مع `filterType: null`. في الإنتاج
  // لا يحدث (الحلقة تحذف كل وثيقة مُدرجة)، لكن تمريره يثبّت أن المسار الكامل
  // لا يعتمد على عدّ — فلا يُكسر إن أُضيف عدّ لاحقاً بنتيجة خاطئة.
  const plan = planConversationCleanup({ filterType: null, remainingMessages: 7 });
  assert.equal(plan.deleteDocument, true);
});

await check('filterType غائب ⇒ يُعامل كمسار كامل لا كمفلتر', () => {
  // حارس «وسيط مفقود»: نداء نسي `filterType` يجب ألا يُنتج حذفاً نوعياً صامتاً
  // على محادثة كاملة. `undefined` و`null` تعنيان الشيء نفسه: «كل شيء».
  const plan = planConversationCleanup({ remainingMessages: 0 });
  assert.equal(plan.deleteDocument, true);
  assert.equal(plan.recheckAfterClose, false);
});

await check('حذف نوع وبقي الآخر ⇒ الوثيقة تبقى (وإلا فُقد الباقي)', () => {
  const plan = planConversationCleanup({ filterType: 'text', remainingMessages: 5 });
  assert.equal(plan.deleteDocument, false, 'حذف الكتابية والصور الصوتية باقية: المحادثة قائمة');
  assert.equal(plan.closeBeforeDelete, false, 'قفل بلا حذف يُجمّد المحادثة للطرفين');
  assert.equal(plan.recheckAfterClose, false);
});

await check('حذف النوع الأخير ⇒ حذف الوثيقة مع قفل وإعادة عدّ', () => {
  // **عطل المستخدم المُبلَّغ عنه.** هذا هو السطر الذي لو غاب لبقي «وليد» في
  // القائمة أبداً بعد حذف كل شيء.
  const plan = planConversationCleanup({ filterType: 'text', remainingMessages: 0 });
  assert.equal(plan.deleteDocument, true);
  assert.equal(plan.closeBeforeDelete, true, 'الحذف بلا قفل يترك نافذة تدخل فيها رسالة فتصير يتيمة');
  assert.equal(plan.recheckAfterClose, true, 'بدون إعادة العدّ لا يُكشف ما دخل قبل القفل');
});

await check('النوعان متكافئان: voice و text يعطيان القرار نفسه', () => {
  for (const remainingMessages of [0, 3]) {
    const voice = planConversationCleanup({ filterType: 'voice', remainingMessages });
    const text = planConversationCleanup({ filterType: 'text', remainingMessages });
    assert.deepEqual(voice, text, `اختلف القرار عند remainingMessages=${remainingMessages}`);
  }
});

await check('عدد مفقود أو غير صفري ⇒ لا حذف (فشلٌ آمن)', () => {
  // «لا أعرف كم بقي» ليست «لم يبقَ شيء». وكل قيمة هنا قد تصل فعلاً: `undefined`
  // من نداء نسي الوسيط، و`NaN` من جمع فاشل، ونصّ `'0'` من JSON غير مُحوَّل.
  for (const remainingMessages of [undefined, null, NaN, '0', '', -1, 1, 300]) {
    const plan = planConversationCleanup({ filterType: 'text', remainingMessages });
    assert.equal(
      plan.deleteDocument,
      false,
      `remainingMessages=${String(remainingMessages)} حُذفت الوثيقة بلا علم بالباقي`,
    );
  }
});

await check('حارس تركيبي: لا حذف لوثيقة في المسار المفلتر بلا قفل', () => {
  const filterTypes = [null, undefined, 'voice', 'text'];
  const remainings = [0, 1, 5, -1, NaN, undefined, null, '0'];
  for (const filterType of filterTypes) {
    for (const remainingMessages of remainings) {
      const plan = planConversationCleanup({ filterType, remainingMessages });
      const label = `filterType=${String(filterType)} remaining=${String(remainingMessages)}`;
      if (plan.deleteDocument && filterType != null) {
        assert.equal(plan.closeBeforeDelete, true, `${label}: حذف بلا قفل`);
        assert.equal(plan.recheckAfterClose, true, `${label}: حذف بلا إعادة عدّ`);
      }
      // قفل بلا حذف = محادثة مجمّدة للطرفين إلى الأبد، وهو أسوأ من العطل الأصلي.
      if (plan.closeBeforeDelete) {
        assert.equal(plan.deleteDocument, true, `${label}: قفل بلا حذف`);
      }
      // إعادة العدّ بلا قفل لا تكشف شيئاً: العدّ الثاني يقرأ ما يقرؤه الأول.
      if (plan.recheckAfterClose) {
        assert.equal(plan.closeBeforeDelete, true, `${label}: إعادة عدّ بلا قفل`);
      }
    }
  }
});

// ── معاينة ما بقي: «لا تعرض القائمة رسالة محذوفة» ─────────────────────────
//
// العطل الذي يحرسه هذا القسم: حذف الرسائل يُنقّي مجموعة `messages` وحدها،
// ويترك `lastMessage`/`recentMessages` على الوثيقة كما كتبهما آخر إرسال. فتبقى
// القائمة تعرض رسائل محذوفة كآخر ما قيل — والحذف «نجح».

const message = (body, senderId, sentAt) => ({
  fields: {
    body: { stringValue: body },
    senderId: { stringValue: senderId },
    ...(sentAt ? { sentAt: { timestampValue: sentAt } } : {}),
  },
});

await check('ملخّص رسالة سليمة يحمل الجهة والوقت', () => {
  const summary = survivorSummary(
    message('كيف حالك؟', 'peer-1', '2026-09-16T12:00:00Z'),
  );
  assert.equal(summary.body, 'كيف حالك؟');
  assert.equal(summary.senderId, 'peer-1');
  assert.equal(summary.sentAt, '2026-09-16T12:00:00Z');
  assert.equal(summary.sentAtMs, Date.parse('2026-09-16T12:00:00Z'));
});

await check('رسالة بلا جسم لا تُلخَّص (تطابق ما يُسقطه قارئ العميل)', () => {
  // `ConversationPreview.listFrom` يتخطّى ما جسمه فارغ. فلو كتبناها لاختلف
  // عدد السطور المخزَّنة عن المعروضة بلا أن يشكو شيء.
  for (const document of [
    message('', 'peer-1', '2026-09-16T12:00:00Z'),
    message('   ', 'peer-1', '2026-09-16T12:00:00Z'),
    { fields: { senderId: { stringValue: 'peer-1' } } },
    undefined,
    null,
  ]) {
    assert.equal(survivorSummary(document), null, JSON.stringify(document));
  }
});

await check('حقول ناقصة لا تُنتج `undefined` في المخزَّن', () => {
  const summary = survivorSummary(message('نصّ', undefined, undefined));
  assert.equal(summary.senderId, '', 'الجهة الناقصة تصير نصّاً فارغاً لا undefined');
  assert.equal(summary.sentAt, null);
  assert.equal(summary.sentAtMs, 0, 'بلا وقت ⇒ الأقدم، فلا يتصدّر المعاينة');
});

await check('الترتيب بالأرقام لا بالنصّ (فخّ أجزاء الثانية)', () => {
  // مقارنة RFC3339 نصّاً تُخطئ عند حدّ الثانية: `...00.123Z` تُقرأ أقدم من
  // `...00Z` لأن `.` تسبق `Z` — فيُعرض سطر قديم مكان الأحدث.
  const survivors = [
    message('بلا أجزاء', 'peer-1', '2026-09-16T12:00:00Z'),
    message('بأجزاء', 'peer-1', '2026-09-16T12:00:00.123Z'),
  ].map(survivorSummary);
  const newest = newestSurvivors(survivors);
  assert.equal(newest[0].body, 'بأجزاء', 'الترتيب النصّي اختار الأقدم');
});

await check('أحدث اثنتين فقط، مرتّبتين من الأحدث', () => {
  const survivors = [
    '2026-09-16T12:00:01Z',
    '2026-09-16T12:00:03Z',
    '2026-09-16T12:00:02Z',
  ].map((sentAt, index) => survivorSummary(message(`رسالة ${index}`, 'peer-1', sentAt)));
  const newest = newestSurvivors(survivors);
  assert.equal(newest.length, PREVIEW_LIMIT);
  assert.deepEqual(
    newest.map((entry) => entry.body),
    ['رسالة 1', 'رسالة 2'],
  );
});

await check('حدّ غير منطقي لا يفتح الباب لعرض كل الرسائل', () => {
  const survivors = [1, 2, 3, 4].map((index) =>
    survivorSummary(message(`ر${index}`, 'peer-1', `2026-09-16T12:00:0${index}Z`)));
  for (const limit of [undefined, null, 0, -1, 2.5, '2', NaN]) {
    assert.equal(
      newestSurvivors(survivors, limit).length,
      PREVIEW_LIMIT,
      `limit=${String(limit)}`,
    );
  }
});

console.log('');
if (failures === 0) {
  console.log('✔ عقد مصير الوثيقة: لا اسم يبقى في القائمة بلا رسالة، ولا رسالة تُيتَّم بحذف وثيقتها');
} else {
  console.log(`✘ فشل ${failures} فحصاً في عقد مصير الوثيقة`);
  process.exit(1);
}
