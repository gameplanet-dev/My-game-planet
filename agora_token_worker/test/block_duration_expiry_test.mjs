import assert from 'node:assert/strict';
import {
  BLOCK_DURATION_DAYS,
  MAX_BLOCK_DAYS,
  blockExpiresAt,
  isBlockExpired,
  isKnownBlockDuration,
  resolveBlockDuration,
} from '../src/block_duration.js';
import {
  blockExpiryOf,
  blockParticipants,
  expiredBlocksQuery,
  expiredFriendshipPatch,
  selectExpiredBlocks,
  sweepExpiredBlocks,
} from '../src/block_expiry_sweep.js';

// ── إطار الفحص ──────────────────────────────────────────────────────────
//
// **ولماذا لا `assert` مباشرة:** طفرة واحدة تُسقط أول تأكيد فيتوقف الملف،
// فلا يُرى أي الفحوص الأخرى سقطت أيضاً — والقياس المطلوب هو **أي** الفحوص
// تسقط عند كل إعطال. فتسجيل الفشل ومتابعة الفحص هو ما يجعل التكذيب ممكناً.
//
// **و`✘` بمسافتين في أول السطر** هو العقد مع `falsify_block_duration.py`،
// وهو النمط نفسه في اختبارات المشروع الأخرى.
let checks = 0;
const failures = [];

function check(label, fn) {
  checks++;
  try {
    fn();
  } catch (error) {
    failures.push(label);
    console.log(`  ✘ ${label}`);
  }
}

function eq(actual, expected, extra) {
  assert.deepEqual(actual, expected, extra);
}

// ── ١. المدد: الأرقام التي يعتمد عليها حساب الانتهاء ────────────────────
//
// الشهر ٣٠ يوماً بالضبط لا «شهر تقويمي». والفرق مقصود ومذكور في
// `block_duration.dart`: التقويمي يتراوح بين ٢٨ و٣١ فيصير الحظر أطول في
// يوليو منه في فبراير بلا سبب يفهمه اللاعب.
check('يوم = ٢٤ ساعة', () => eq(BLOCK_DURATION_DAYS.day, 1));
check('أسبوع = ٧ أيام', () => eq(BLOCK_DURATION_DAYS.week, 7));
check('شهر = ٣٠ يوماً بالضبط (لا تقويمي)', () => eq(BLOCK_DURATION_DAYS.month, 30));
check('الدائم بلا عدد أيام', () => eq(BLOCK_DURATION_DAYS.permanent, null));
check('الحدّ الأعلى ٣٠ يوماً', () => eq(MAX_BLOCK_DAYS, 30));

const finiteDays = Object.entries(BLOCK_DURATION_DAYS)
  .filter(([, days]) => days !== null)
  .map(([, days]) => days);

// المدد المحدودة متمايزة: تكرار يعني خيارين بنتيجة واحدة.
check('لا مدّتان بالعدد نفسه', () => eq(new Set(finiteDays).size, finiteDays.length));
check('كل المدد المحدودة داخل الحدّ', () => assert.ok(finiteDays.every((d) => d <= MAX_BLOCK_DAYS)));
check('الترتيب تصاعدي يوم < أسبوع < شهر', () => eq(finiteDays, [1, 7, 30]));

// ── ٢. الحساب ────────────────────────────────────────────────────────────
const base = new Date('2026-09-17T12:00:00.000Z');

check('يوم ⇒ اليوم التالي بالضبط', () =>
  eq(blockExpiresAt('day', base).toISOString(), '2026-09-18T12:00:00.000Z'));
check('أسبوع ⇒ ٧ أيام بالضبط', () =>
  eq(blockExpiresAt('week', base).toISOString(), '2026-09-24T12:00:00.000Z'));
check('شهر ⇒ ٣٠ يوماً بالضبط', () =>
  eq(blockExpiresAt('month', base).toISOString(), '2026-10-17T12:00:00.000Z'));

// الدائم لا لحظة انتهاء له — غياب الحقل هو ما يجعله دائماً في كل قارئ.
check('الدائم ⇒ لا لحظة انتهاء', () => eq(blockExpiresAt('permanent', base), null));
check('مدّة مجهولة ⇒ لا لحظة مُختلقة', () => eq(blockExpiresAt('forever', base), null));

// الحساب بالملّي ثانية على أساس UTC: لا يتأثر بتوقيت الخادم ولا بالتوقيت
// الصيفي. ولو حُسب بـ`setDate` لكان يوم تبديل الساعة ٢٣ أو ٢٥ ساعة.
check('الحساب بالملّي ثانية ثابت لا بالتوقيت المحلي', () =>
  eq(blockExpiresAt('day', base).getTime() - base.getTime(), 24 * 60 * 60 * 1000));

// ── ٣. الحدّ الفاصل — أدقّ موضع في الميزة ────────────────────────────────
const oneDayExpiry = blockExpiresAt('day', base);

check('قبل الحدّ بجزء من الثانية ⇒ ما زال سارياً', () =>
  eq(isBlockExpired(oneDayExpiry, new Date(oneDayExpiry.getTime() - 1)), false));
check('عند الحدّ بالضبط ⇒ منتهٍ', () =>
  eq(isBlockExpired(oneDayExpiry, new Date(oneDayExpiry.getTime())), true));
check('بعد الحدّ بجزء من الثانية ⇒ منتهٍ', () =>
  eq(isBlockExpired(oneDayExpiry, new Date(oneDayExpiry.getTime() + 1)), true));

// ── ٤. الترحيل: وثيقة قديمة بلا حقل انتهاء ──────────────────────────────
//
// هذا أهمّ فحص في الملف: كل وثيقة حظر كُتبت قبل هذه الميزة بلا `blockExpiresAt`
// يجب أن تبقى سارية. ولو عاد `true` هنا لَفُكّ حظر كل الحظر القديم في الدفعة
// الأولى من المِكنسة — بلا أن يطلب أحد.
check('غياب expiresAt ⇒ لا ينتهي أبداً (السلوك القديم محفوظ)', () =>
  eq(isBlockExpired(null, base), false));
check('undefined ⇒ لا ينتهي', () => eq(isBlockExpired(undefined, base), false));
check('نصّ فارغ ⇒ لا ينتهي', () => eq(isBlockExpired('', base), false));
check('لا ينتهي ولو بزمن بعيد جداً', () =>
  eq(isBlockExpired(null, new Date('2099-01-01T00:00:00Z')), false));
check('قيمة تالفة ⇒ لا تُحذف بصمت', () =>
  eq(isBlockExpired('ليس تاريخاً', base), false));

// ── ٥. حلّ المدّة القادمة من الطلب ──────────────────────────────────────
check('"day" ⇒ يوم', () => eq(resolveBlockDuration('day'), { ok: true, duration: 'day' }));
check('"week" ⇒ أسبوع', () => eq(resolveBlockDuration('week'), { ok: true, duration: 'week' }));
check('"month" ⇒ شهر', () => eq(resolveBlockDuration('month'), { ok: true, duration: 'month' }));
check('"permanent" ⇒ دائم', () =>
  eq(resolveBlockDuration('permanent'), { ok: true, duration: 'permanent' }));

// الغياب يعني «دائم» — لأن كل عميل قديم لا يرسل مدّة، وسلوكه كان دائماً.
// تفسيره «يوماً» يقلب حظراً دائماً إلى حظر ينتهي غداً بلا علم صاحبه.
check('الغياب ⇒ دائم (توافق مع العملاء القدامى)', () =>
  eq(resolveBlockDuration(undefined), { ok: true, duration: 'permanent' }));
check('null ⇒ دائم', () => eq(resolveBlockDuration(null), { ok: true, duration: 'permanent' }));
check('فراغ ⇒ دائم', () => eq(resolveBlockDuration(''), { ok: true, duration: 'permanent' }));

// القيمة الغريبة تُرفَض ولا تُفسَّر كدائم: الغياب متوقَّع ومقصود، أما القيمة
// الغريبة فدليل عميل مخالف أو تلاعب — والصمت عليها يُخفي العطل.
check('قيمة مجهولة ⇒ تُرفَض لا تُفسَّر كدائم', () =>
  eq(resolveBlockDuration('forever').ok, false));
check('رقم ⇒ يُرفَض', () => eq(resolveBlockDuration(7).ok, false));
check('حساس لحالة الأحرف', () => eq(resolveBlockDuration('Day').ok, false));
check('لا Trim للقيم الغريبة', () => eq(resolveBlockDuration(' day ').ok, false));
check('كائن ⇒ يُرفَض', () => eq(resolveBlockDuration({ duration: 'day' }).ok, false));
check('رمز الخطأ صريح', () => eq(resolveBlockDuration(7).error, 'invalid_block_duration'));

// حارس `hasOwnProperty` ضد تلوّث prototype: 'constructor' ليست مدّة.
check('"constructor" ليست مدّة', () => eq(isKnownBlockDuration('constructor'), false));
check('"toString" ليست مدّة', () => eq(isKnownBlockDuration('toString'), false));
check('"constructor" تُرفَض في الحلّ', () =>
  eq(resolveBlockDuration('constructor').ok, false));

// ── ٦. الاستعلام: المجموعة الفرعية تحتاج allDescendants ─────────────────
const query = expiredBlocksQuery();
check('الاستعلام على مجموعة blockedUsers', () =>
  eq(query.from[0].collectionId, 'blockedUsers'));
check('allDescendants مفعّل (بدونه لا يُقرأ أي حظر)', () =>
  assert.ok(query.from[0].allDescendants === true));
check('بلا شرط where (المقارنة تحتاج request.time)', () =>
  eq(query.where, undefined));

// ── ٧. استخراج لحظة الانتهاء من وثيقة خام ───────────────────────────────
const documentName =
  'projects/x/databases/(default)/documents/users/u1/blockedUsers/u2';

check('المسار يُشتق من name', () =>
  eq(
    blockExpiryOf({
      name: documentName,
      fields: { blockExpiresAt: { timestampValue: '2026-09-24T12:00:00Z' } },
    }).documentPath,
    'users/u1/blockedUsers/u2',
  ));

// وثيقة الدائم: لا حقل انتهاء ⇒ `expiresAt` فارغ ⇒ لا تُحذف أبداً.
check('وثيقة الدائم ⇒ لا لحظة انتهاء', () =>
  eq(blockExpiryOf({ name: documentName, fields: { blockDuration: { stringValue: 'permanent' } } }).expiresAt, null));
check('حقول فارغة ⇒ لا لحظة', () =>
  eq(blockExpiryOf({ name: documentName, fields: {} }).expiresAt, null));
check('بلا حقل fields ⇒ لا لحظة', () =>
  eq(blockExpiryOf({ name: documentName }).expiresAt, null));

// وثيقة تالفة: قيمة انتهاء ليست تاريخاً ⇒ لا لحظة ⇒ لا تُحذف بصمت.
check('لحظة تالفة ⇒ لا تُقرأ ولا تُحذف', () =>
  eq(blockExpiryOf({ name: documentName, fields: { blockExpiresAt: { timestampValue: 'بلا معنى' } } }).expiresAt, null));
check('وثيقة بلا مسار ⇒ null', () => eq(blockExpiryOf({ name: '', fields: {} }), null));
check('null ⇒ null', () => eq(blockExpiryOf(null), null));

// ── ٨. اختيار المنتهي — قلب المِكنسة ───────────────────────────────────
const now = new Date('2026-10-01T00:00:00.000Z');

const expiredDoc = {
  name: documentName,
  fields: {
    blockDuration: { stringValue: 'day' },
    blockExpiresAt: { timestampValue: '2026-09-18T12:00:00Z' },
  },
};
const freshDoc = {
  name: 'projects/x/databases/(default)/documents/users/u3/blockedUsers/u4',
  fields: {
    blockDuration: { stringValue: 'month' },
    blockExpiresAt: { timestampValue: '2026-11-17T12:00:00Z' },
  },
};
const permanentDoc = {
  name: 'projects/x/databases/(default)/documents/users/u5/blockedUsers/u6',
  fields: {
    blockDuration: { stringValue: 'permanent' },
    blockedAt: { timestampValue: '2026-01-01T00:00:00Z' },
  },
};
const legacyDoc = {
  name: 'projects/x/databases/(default)/documents/users/u7/blockedUsers/u8',
  fields: {
    blockedUserId: { stringValue: 'u8' },
    blockedAt: { timestampValue: '2025-01-01T00:00:00Z' },
  },
};

check('المنتهي ⇒ يُختار للحذف', () =>
  eq(selectExpiredBlocks([expiredDoc], now), ['users/u1/blockedUsers/u2']));
check('غير المنتهي ⇒ لا يُحذف', () => eq(selectExpiredBlocks([freshDoc], now), []));
check('الدائم ⇒ لا يُحذف أبداً', () => eq(selectExpiredBlocks([permanentDoc], now), []));
check('ترحيل: بلا حقل انتهاء ⇒ يبقى', () =>
  eq(selectExpiredBlocks([legacyDoc], now), []));
check('قائمة فارغة ⇒ لا حذف', () => eq(selectExpiredBlocks([], now), []));
check('null ⇒ لا انهيار', () => eq(selectExpiredBlocks(null, now), []));

// خلط: المنتهي وحده يُنتقى، والبقية تُترك — وهذا هو العطل الأخطر لو انعكس:
// حذف وثيقة سارية يفتح الباب لمن أراد اللاعب حظره.
check('خلط: المنتهي وحده يُنتقى', () =>
  eq(
    selectExpiredBlocks([freshDoc, expiredDoc, permanentDoc, legacyDoc], now),
    ['users/u1/blockedUsers/u2'],
  ));

// قيمة مدّة غريبة ⇒ تُتخطّى ولا تُحذف: حارس ضد وثيقة بصيغة إصدار أقدم.
check('مدّة غريبة ⇒ تُتخطّى لا تُحذف', () =>
  eq(
    selectExpiredBlocks(
      [{ ...expiredDoc, fields: { ...expiredDoc.fields, blockDuration: { stringValue: 'forever' } } }],
      now,
    ),
    [],
  ));

// بلا حقل مدّة أصلاً لكن مع لحظة انتهاء سالفة: غياب المدّة يعني «دائم»،
// والافتراضي من `resolveBlockDuration` هو permanent ⇒ لا تُحذف. وهذا يحمي
// من وثيقة نصف مكتوبة.
check('بلا حقل مدّة ⇒ يُعامَل كدائم ولا يُحذف', () =>
  eq(
    selectExpiredBlocks(
      [{ name: documentName, fields: { blockExpiresAt: { timestampValue: '2020-01-01T00:00:00Z' } } }],
      now,
    ),
    [],
  ));

// ── ٩. تنظيف وثيقة الصداقة بعد الحظر المنتهي ────────────────────────────
//
// **العطل الذي وُجد هذا القسم لأجله:** المِكنسة كانت تحذف
// `users/{blockerId}/blockedUsers/{blockedId}` وتترك `friendships/{id}` على
// `status: 'blocked'` إلى الأبد. فتُغلق شاشة الملف العام على الطرفين، ويُرفض
// كل طلب صداقة جديد، ولا يظهر زر «فك الحظر» لأن الصفحة تُغلق قبل الأزرار.
check('المسار يُفكَّك إلى طرفين ووثيقة صداقة مرتَّبة', () =>
  eq(blockParticipants('users/u1/blockedUsers/u2'), {
    blockerId: 'u1',
    blockedId: 'u2',
    friendshipPath: 'friendships/u1__u2',
  }));

// **الترتيب الأبجدي هو الفحص الذي يكشف العطل الأخطر:** لو رُكّب المعرّف
// بترتيب الحظر لَما وُجدت الوثيقة إلا حين يكون الحاظر أصغر معرّفاً — أي في
// نصف الحالات بلا سبب ظاهر. و`social_moderation.js` يرتّب فعلاً.
check('الحاظر الأكبر معرّفاً ⇒ نفس المسار المرتَّب', () =>
  eq(
    blockParticipants('users/z9/blockedUsers/a1').friendshipPath,
    'friendships/a1__z9',
  ));

check('مسار ناقص ⇒ null', () =>
  eq(blockParticipants('users/u1/blockedUsers'), null));
check('مسار زائد ⇒ null', () =>
  eq(blockParticipants('users/u1/blockedUsers/u2/extra'), null));
check('مجموعة غير blockedUsers ⇒ null', () =>
  eq(blockParticipants('users/u1/friends/u2'), null));
check('جذر غير users ⇒ null', () =>
  eq(blockParticipants('rooms/u1/blockedUsers/u2'), null));
check('حظر النفس ⇒ null', () =>
  eq(blockParticipants('users/u1/blockedUsers/u1'), null));
check('فراغ ⇒ null', () => eq(blockParticipants(''), null));
check('null ⇒ null', () => eq(blockParticipants(null), null));

const blockedFriendshipFields = {
  status: { stringValue: 'blocked' },
  blockedBy: { stringValue: 'u1' },
  blockDuration: { stringValue: 'day' },
  blockExpiresAt: { timestampValue: '2026-09-18T12:00:00Z' },
};

const releasePatch = expiredFriendshipPatch(blockedFriendshipFields, {
  blockerId: 'u1',
  now: new Date('2026-10-01T00:00:00.000Z'),
});

check('الصداقة المحظورة تُعاد «مرفوضة»', () =>
  eq(releasePatch.fields.status, { stringValue: 'rejected' }));
check('blockedBy يُمسَح بـnull لا بقيمة أخرى', () =>
  eq(releasePatch.fields.blockedBy, { nullValue: null }));
check('blockDuration يُمسَح (وإلا بقي «يوماً» على صداقة مرفوضة)', () =>
  eq(releasePatch.fields.blockDuration, { nullValue: null }));
check('blockExpiresAt يُمسَح', () =>
  eq(releasePatch.fields.blockExpiresAt, { nullValue: null }));
check('updatedAt يُكتب بلحظة المِكنسة', () =>
  eq(releasePatch.fields.updatedAt, { timestampValue: '2026-10-01T00:00:00.000Z' }));
check('القناع يذكر الحقول الخمسة صراحةً', () =>
  eq(releasePatch.fieldPaths, [
    'status',
    'blockedBy',
    'blockDuration',
    'blockExpiresAt',
    'updatedAt',
  ]));

// **الحظر المتبادل:** إن كان `blockedBy` هو الطرف الآخر فحظره ما زال قائماً،
// ورفع حظر المنتهي يجب ألّا يفكّه. هذا أخطر خطأ ممكن هنا: يفكّ حظراً لم يرفعه
// صاحبه.
check('blockedBy طرف آخر ⇒ لا تعديل', () =>
  eq(
    expiredFriendshipPatch(
      { ...blockedFriendshipFields, blockedBy: { stringValue: 'u2' } },
      { blockerId: 'u1', now: new Date() },
    ),
    null,
  ));

check('صداقة مقبولة ⇒ لا تُلمَس', () =>
  eq(
    expiredFriendshipPatch(
      { ...blockedFriendshipFields, status: { stringValue: 'accepted' } },
      { blockerId: 'u1', now: new Date() },
    ),
    null,
  ));
check('صداقة مرفوضة أصلاً ⇒ لا تُلمَس', () =>
  eq(
    expiredFriendshipPatch(
      { ...blockedFriendshipFields, status: { stringValue: 'rejected' } },
      { blockerId: 'u1', now: new Date() },
    ),
    null,
  ));
check('طلب معلّق ⇒ لا يُلمَس', () =>
  eq(
    expiredFriendshipPatch(
      { ...blockedFriendshipFields, status: { stringValue: 'pending' } },
      { blockerId: 'u1', now: new Date() },
    ),
    null,
  ));
check('حقول فارغة ⇒ null', () =>
  eq(expiredFriendshipPatch({}, { blockerId: 'u1', now: new Date() }), null));
check('null ⇒ null', () =>
  eq(expiredFriendshipPatch(null, { blockerId: 'u1', now: new Date() }), null));
check('بلا blockedBy ⇒ null', () =>
  eq(
    expiredFriendshipPatch(
      { status: { stringValue: 'blocked' } },
      { blockerId: 'u1', now: new Date() },
    ),
    null,
  ));

// ── ١٠. المِكنسة كاملةً: الحذف ثم التنظيف — بشبكة مزيّفة ────────────────
//
// السلوك المحروس هو **أي وثيقة تُعدَّل وبأي حقول وبأي ترتيب**، لا «هل نادينا
// Firestore». وبحقن الشبكة يُقاس ذلك بلا حساب خدمة ولا مفتاح RSA — ويسقط
// الفحص فوراً لو حُذف تنظيف الصداقة من المِكنسة.
async function checkAsync(label, fn) {
  checks++;
  try {
    await fn();
  } catch (error) {
    failures.push(label);
    console.log(`  ✘ ${label}`);
  }
}

function fakeSweepIo({
  documents = [],
  friendshipFields = null,
  deleteOk = true,
  patchOk = true,
} = {}) {
  const calls = { order: [], deleted: [], patched: [], read: [] };
  return {
    calls,
    io: {
      async queryFirestoreDocuments() {
        return { configured: true, ok: true, documents };
      },
      async deleteFirestoreDocument(_env, documentPath) {
        calls.order.push('delete');
        calls.deleted.push(documentPath);
        return { configured: true, ok: deleteOk };
      },
      async readFirestoreDocument(_env, documentPath) {
        calls.order.push('read');
        calls.read.push(documentPath);
        // يُقبل كائن واحد أو دالة تُرجع حقول كل مسار — فحظران مختلفان يحتاجان
        // `blockedBy` مختلفاً، وردٌّ واحد للاثنين يجعل الفحص يمرّ على غير المراد.
        const fields = typeof friendshipFields === 'function'
          ? friendshipFields(documentPath)
          : friendshipFields;
        if (!fields) return { configured: true, ok: false, data: null };
        return { configured: true, ok: true, data: { fields } };
      },
      async patchFirestoreDocument(_env, documentPath, fields, fieldPaths) {
        calls.order.push('patch');
        calls.patched.push({ documentPath, fields, fieldPaths });
        return { configured: true, ok: patchOk };
      },
    },
  };
}

const sweepNow = new Date('2026-10-01T00:00:00.000Z');
const sweepExpiredDoc = {
  name: 'projects/x/databases/(default)/documents/users/u1/blockedUsers/u2',
  fields: {
    blockDuration: { stringValue: 'day' },
    blockExpiresAt: { timestampValue: '2026-09-18T12:00:00Z' },
  },
};

await checkAsync('الحذف يسبق التنظيف (لا صداقة «مرفوضة» وحظر قائم)', async () => {
  const { io, calls } = fakeSweepIo({
    documents: [sweepExpiredDoc],
    friendshipFields: blockedFriendshipFields,
  });
  await sweepExpiredBlocks({}, sweepNow, io);
  eq(calls.order, ['delete', 'read', 'patch']);
});

await checkAsync('الحظر المنتهي يُنظّف صداقته فعلاً', async () => {
  const { io, calls } = fakeSweepIo({
    documents: [sweepExpiredDoc],
    friendshipFields: blockedFriendshipFields,
  });
  const result = await sweepExpiredBlocks({}, sweepNow, io);
  eq(result.deleted, ['users/u1/blockedUsers/u2']);
  eq(result.released, ['users/u1/blockedUsers/u2']);
  eq(calls.patched.length, 1);
  eq(calls.patched[0].documentPath, 'friendships/u1__u2');
  eq(calls.patched[0].fields.status, { stringValue: 'rejected' });
});

await checkAsync('فشل الحذف ⇒ لا تنظيف (الحظر ما زال سارياً في القواعد)', async () => {
  const { io, calls } = fakeSweepIo({
    documents: [sweepExpiredDoc],
    friendshipFields: blockedFriendshipFields,
    deleteOk: false,
  });
  const result = await sweepExpiredBlocks({}, sweepNow, io);
  eq(result.deleted, []);
  eq(result.released, []);
  eq(calls.patched.length, 0);
});

await checkAsync('وثيقة صداقة غائبة ⇒ حذف بلا تعديل ولا انهيار', async () => {
  const { io, calls } = fakeSweepIo({ documents: [sweepExpiredDoc] });
  const result = await sweepExpiredBlocks({}, sweepNow, io);
  eq(result.deleted, ['users/u1/blockedUsers/u2']);
  eq(result.released, []);
  eq(calls.patched.length, 0);
});

await checkAsync('حظر دائم ⇒ لا حذف ولا تنظيف', async () => {
  const { io, calls } = fakeSweepIo({
    documents: [permanentDoc],
    friendshipFields: blockedFriendshipFields,
  });
  const result = await sweepExpiredBlocks({}, sweepNow, io);
  eq(result.deleted, []);
  eq(calls.order, []);
});

await checkAsync('فشل التعديل ⇒ الحذف يبقى ناجحاً ويُبلَّغ عنه', async () => {
  const { io } = fakeSweepIo({
    documents: [sweepExpiredDoc],
    friendshipFields: blockedFriendshipFields,
    patchOk: false,
  });
  const result = await sweepExpiredBlocks({}, sweepNow, io);
  eq(result.deleted, ['users/u1/blockedUsers/u2']);
  eq(result.released, []);
});

await checkAsync('حظران منتهيان ⇒ تنظيفان', async () => {
  const secondDoc = {
    name: 'projects/x/databases/(default)/documents/users/u3/blockedUsers/u4',
    fields: {
      blockDuration: { stringValue: 'week' },
      blockExpiresAt: { timestampValue: '2026-09-20T12:00:00Z' },
    },
  };
  const { io, calls } = fakeSweepIo({
    documents: [sweepExpiredDoc, secondDoc],
    // كل صداقة يحظرها طرفها: `u1` في الأولى و`u3` في الثانية.
    friendshipFields: (path) => ({
      ...blockedFriendshipFields,
      blockedBy: { stringValue: path.includes('u3') ? 'u3' : 'u1' },
    }),
  });
  const result = await sweepExpiredBlocks({}, sweepNow, io);
  eq(result.deleted.length, 2);
  eq(calls.patched.length, 2);
  eq(
    calls.patched.map((p) => p.documentPath).sort(),
    ['friendships/u1__u2', 'friendships/u3__u4'],
  );
});

await checkAsync('لا منتهي ⇒ لا حذف ولا قراءة ولا تعديل', async () => {
  const { io, calls } = fakeSweepIo({ documents: [freshDoc] });
  const result = await sweepExpiredBlocks({}, sweepNow, io);
  eq(result.deleted, []);
  eq(calls.order, []);
});

// ── النتيجة ──────────────────────────────────────────────────────────────
console.log('');
console.log('='.repeat(66));
console.log(`  النتيجة: ${checks} فحصاً · ${failures.length} فشل`);
console.log('='.repeat(66));
console.log('عقد مدد الحظر والمِكنسة');
if (failures.length > 0) {
  process.exitCode = 1;
}
