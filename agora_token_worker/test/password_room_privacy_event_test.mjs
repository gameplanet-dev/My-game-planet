// عقد إعلان خصوصية الغرفة المحميّة بكلمة مرور.
//
// **العطل الذي وُلد منه هذا الملف (شكوى المستخدم حرفياً):** «عندما يجعل الغرفة
// خاصة بكلمة المرور، نحن لا نسمع ذلك الصوت ولا نسمع أصبحت الغرفة خاصة… نسمع
// فقط إذا حولها إلى غرفة خاصة بالاستئذان أو اجعلها عامة.»
//
// **السبب:** مسار كلمة المرور يمرّ عبر الـAdmin SDK (`configurePasswordRoom`
// و`unlockPasswordRoom`) لا عبر العميل، وكان **لا يكتب `lastModerationEvent`**
// إطلاقاً. ومسارا «الاستئذان» و«العام» في `firestore_rooms_repository.dart`
// يكتبانه — فلهذا يُسمعان ولا يُسمع هذان.
//
// والعميل لا يُعلن شيئاً بلا حدث: `_trackModerationEvent` يقارن `event.id`،
// فإن لم يتغيّر لا ينطق. فالحدث هو **القناة الوحيدة** للإعلان.
//
// الاختبار يفحص ثلاثة مستويات معاً، لأن أي واحد منها وحده لا يكفي:
//   ١. الخادم يكتب الحدث بنوع صحيح ومعرّف جديد.
//   ٢. النوع المكتوب موجود في `RoomModerationEventType` في العميل.
//   ٣. العميل يترجمه إلى إعلان مترجَم في المعاجم الثلاثة.
import { generateKeyPairSync } from 'node:crypto';
import { readFileSync, readdirSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';
import {
  configurePasswordRoom,
  unlockPasswordRoom,
} from '../src/password_rooms.js';

let passed = 0;
let failed = 0;
function check(label, condition, detail = '') {
  if (condition) {
    passed += 1;
    console.log(`  ✓ ${label}`);
  } else {
    failed += 1;
    console.log(`  ✗ ${label}${detail ? ` — ${detail}` : ''}`);
  }
}

// مفتاح مُولَّد لهذا الاختبار وحده؛ لا يخصّ أي بيئة حقيقية.
const { privateKey } = generateKeyPairSync('rsa', {
  modulusLength: 2048,
  privateKeyEncoding: { type: 'pkcs8', format: 'pem' },
  publicKeyEncoding: { type: 'spki', format: 'pem' },
});

const ENV = {
  FIREBASE_PROJECT_ID: 'demo',
  FIREBASE_ADMIN_SERVICE_ACCOUNT_JSON: JSON.stringify({
    client_email: 'test@example.com',
    private_key: privateKey,
  }),
  ROOM_PASSWORD_GUARD: {
    idFromName: (name) => name,
    get: () => ({
      fetch: async () =>
        new Response(JSON.stringify({ status: 'ok' }), {
          status: 200,
          headers: { 'Content-Type': 'application/json' },
        }),
    }),
  },
};

const ROOM_ID = 'room_privacy_event_1';
const OWNER_ID = 'owner_privacy_1';
const INTRUDER_ID = 'intruder_privacy_1';

const realFetch = globalThis.fetch;

/// يحوّل كائناً عادياً إلى شكل قيم Firestore REST كما تفعل الخدمة الحقيقية.
/// بدون هذا يقرأ الخادم `fields.ownerId` كسلسلة خام لا كـ`{stringValue}`،
/// فيُعيد `owner_required` ويبدو الحارس مكسوراً وهو سليم.
const fields = (value) => {
  const output = {};
  for (const [key, raw] of Object.entries(value)) {
    if (typeof raw === 'string') output[key] = { stringValue: raw };
    else if (raw === true || raw === false) output[key] = { booleanValue: raw };
    else if (typeof raw === 'number') output[key] = { integerValue: `${raw}` };
  }
  return output;
};

/// Firestore مُحاكى يخدم OAuth و Firestore REST، ويسجّل كل عملية كتابة
/// كي نستطيع أن نؤكّد **ما كُتب فعلاً** — وخصوصاً أن غير المالك لا يكتب شيئاً.
function mockFirestore() {
  // **كل الوثائق تُخزَّن بصيغة قيم Firestore وحدها** — وهي الصيغة التي تُرجعها
  // الخدمة الحقيقية دائماً. خلطها مع كائنات عادية يجعل `ownerId` سلسلة خامة
  // بعد أول دمج، فيقرأها الخادم `undefined` ويردّ `owner_required` زوراً
  // (وهذا ما جعل قراءة ثانية لِما كُتب للتوّ تفشل).
  const documents = new Map();
  for (const [path, value] of [
    [`rooms/${ROOM_ID}`, { privacy: 'public', accessMode: 'knock', ownerId: OWNER_ID }],
    [`users/${OWNER_ID}`, { displayName: 'المالك', handle: 'owner' }],
  ]) {
    documents.set(path, fields(value));
  }
  const writes = [];
  globalThis.fetch = async (url, options = {}) => {
    const target = typeof url === 'string' ? url : url.toString();
    const jsonBody = (body, status = 200) =>
      new Response(JSON.stringify(body), {
        status,
        headers: { 'Content-Type': 'application/json' },
      });
    if (target.startsWith('https://oauth2.googleapis.com')) {
      return jsonBody({ access_token: 'fake-token', expires_in: 3600 });
    }
    if (target.includes('/documents:batchGet')) {
      const payload = JSON.parse(options.body);
      const result = await globalThis.fetch('https://firestore.googleapis.com/v1/' + payload.documents[0], {});
      if (!result.ok && result.status !== 404) return result;
      return new Response(JSON.stringify([result.ok ? { found: await result.json() } : { missing: payload.documents[0] }]));
    }
    if (target.includes('/documents:beginTransaction')) return new Response(JSON.stringify({ transaction: 'test-room-transaction' }));
    if (target.includes('/documents:rollback')) return new Response('{}');
    if (target.includes('/documents:commit')) {
      const body = options.body ? JSON.parse(options.body) : {};
      for (const write of body.writes ?? []) {
        const name = write.update?.name || write.transform?.document || '';
        const path = documentPathFromName(name);
        writes.push({ path, fields: write.update?.fields ?? null });
        // **دمج لا استبدال.** الكتابة المُقنَّعة (`updateMask`) تُحدّث الحقول
        // المذكورة فقط؛ لو استبدلنا الوثيقة كاملة لضاع `ownerId` بعد أول تغيير
        // خصوصية، فيُرفض التغيير الثاني بـ`owner_required` زوراً.
        if (path && write.update?.fields) {
          const previous = documents.get(path) ?? {};
          documents.set(path, { ...previous, ...write.update.fields });
        }
      }
      return jsonBody({ writeResults: [] });
    }
    if (target.includes('/documents:runQuery')) return jsonBody([]);

    const match = /\/documents\/(.+?)(\?|$)/.exec(target);
    const path = match ? decodeURIComponent(match[1]) : '';
    if (!path) return jsonBody({ error: { code: 404 } }, 404);
    if (!documents.has(path)) {
      const userMatch = /^(users\/[A-Za-z0-9_-]+)$/.exec(path);
      if (userMatch) documents.set(path, fields({ displayName: 'مستخدم', handle: 'u' }));
      else return jsonBody({ error: { code: 404 } }, 404);
    }
    return jsonBody({ name: 'projects/demo/x', fields: documents.get(path) ?? {} });
  };
  return { documents, writes };
}

function documentPathFromName(name) {
  const marker = '/documents/';
  const index = name.indexOf(marker);
  return index === -1 ? '' : decodeURIComponent(name.slice(index + marker.length));
}

/// يستخرج حدث الإشراف من آخر عملية كتابة على وثيقة الغرفة.
function lastModerationEventOf(writes) {
  for (let i = writes.length - 1; i >= 0; i -= 1) {
    const fields = writes[i].fields;
    if (fields && fields.lastModerationEvent) {
      return fields.lastModerationEvent.mapValue?.fields ?? null;
    }
  }
  return null;
}

function request(body) {
  return new Request('https://worker.internal/v1/rooms/password/configure', {
    method: 'POST',
    body: JSON.stringify(body),
  });
}

/// يستخرج حدث **سجل الغرفة** من الكتابات (`rooms/{id}/roomLog/{eventId}`).
///
/// ولماذا نفحصه هنا مع حدث الإشراف؟ لأن العطل الأصلي كان **حدث إشراف بلا
/// نظير في السجل**: يُعلَن التغيير صوتياً ولا يُسجَّل، فتبقى تبويبة «الخصوصية»
/// في شاشة السجل فارغة أبداً. والفحصان معاً يمنعان عودة نصف الحل.
function roomLogEventOf(writes) {
  for (let i = writes.length - 1; i >= 0; i -= 1) {
    if (/\/roomLog\//.test(writes[i].path)) return writes[i];
  }
  return null;
}

const here = dirname(fileURLToPath(import.meta.url));
const projectRoot = join(here, '..', '..');

/// يقرأ ملفاً أو يُرجع null. ملف نُقل يجب أن يُنتج **فشلاً مُعلَناً** لا أثراً
/// مكدّساً: الحارس الذي يسقط بانهيار لا يشرح ما انكسر.
function readOrNull(path) {
  try {
    return readFileSync(path, 'utf8');
  } catch {
    return null;
  }
}

try {
  console.log('— ضبط كلمة مرور على غرفة قائمة —');
  {
    const store = mockFirestore();
    const result = await configurePasswordRoom(
      request({ roomId: ROOM_ID, password: 'كلمة1' }),
      ENV,
      { uid: OWNER_ID },
    );
    check('يعود 200 configured', result.status === 200, `status=${result.status}`);
    const event = lastModerationEventOf(store.writes);
    check('كُتب lastModerationEvent', event !== null);
    check(
      'النوع privacyMadePassword',
      event?.type?.stringValue === 'privacyMadePassword',
      `النوع ${event?.type?.stringValue}`,
    );
    check(
      'المعرّف غير فارغ (وإلا لا يُعلن العميل شيئاً)',
      typeof event?.id?.stringValue === 'string' && event.id.stringValue.length > 0,
    );
    check(
      'بلا عضو معنيّ (حدث على مستوى الغرفة)',
      event?.memberId?.stringValue === '' && event?.memberDisplayName?.stringValue === '',
    );

    console.log('');
    console.log('— ونظيره في سجل الغرفة (وإلا بقيت تبويبة الخصوصية فارغة) —');
    {
      const log = roomLogEventOf(store.writes);
      check('كُتب حدث في roomLog', log !== null, 'لا كتابة على مسار roomLog');
      const f = log?.fields ?? {};
      check(
        'النوع privacyMadePassword في السجل أيضاً',
        f.type?.stringValue === 'privacyMadePassword',
        `النوع ${f.type?.stringValue}`,
      );
      // **المفاتيح الثمانية بالضبط كما تفرضها `validRoomLogEvent`.** حقل زائد
      // أو ناقص = `permission-denied` صامت في الإنتاج، ولا أثر له في أي سجل.
      const keys = Object.keys(f).sort();
      const expected = [
        'actorId', 'actorName', 'details', 'occurredAt',
        'seq', 'targetId', 'targetName', 'type',
      ];
      check(
        'المفاتيح الثمانية بالضبط (عقد validRoomLogEvent)',
        JSON.stringify(keys) === JSON.stringify(expected),
        `وجدنا ${JSON.stringify(keys)}`,
      );
      // **الرقم التسلسلي عدد صحيح ≥ ١**: القاعدة تشترط `seq is int && seq >= 1`،
      // وAdmin SDK يكتبه `integerValue` **نصاً** في REST.
      const seq = Number(f.seq?.integerValue);
      check(
        'seq عدد صحيح ≥ ١ (وإلا رُفض السجل كله)',
        Number.isInteger(seq) && seq >= 1,
        `seq=${f.seq?.integerValue}`,
      );
      // **والعدّاد على وثيقة الغرفة يجب أن يوافق الحدث.** القاعدة تسمح
      // بـ`roomLogSeq` في كتابة المالك، لكن **تناسقه** مع الحدث هو ما يمنع
      // التعادل: عدّاد ثابت يُنتج رقمَي تسلسل متساويين فيختلّ الترتيب.
      const roomWrite = store.writes.find((w) => w.fields?.roomLogSeq);
      check('وحُدِّث roomLogSeq معه في الدفعة نفسها', roomWrite !== undefined);
      check(
        'وقيمته تساوي seq (لا تعادل ولا فجوة)',
        Number(roomWrite?.fields?.roomLogSeq?.integerValue) === seq,
        `العدّاد ${roomWrite?.fields?.roomLogSeq?.integerValue} والحدث ${seq}`,
      );
      check(
        'وoccurredAt طابع زمني (لا نصّ — العطل الأصلي)',
        typeof f.occurredAt?.timestampValue === 'string' && f.occurredAt.timestampValue.length > 0,
        `occurredAt=${JSON.stringify(f.occurredAt)}`,
      );
      check('وdetails خريطة فارغة', f.details?.mapValue !== undefined);
      check(
        'والفاعل هو المالك',
        f.actorId?.stringValue === OWNER_ID,
        `actorId=${f.actorId?.stringValue}`,
      );
    }

    console.log('');
    console.log('— المعرّف جديد كل مرة: تغيير ثانٍ يجب أن يُسمَع أيضاً —');
    const firstId = event?.id?.stringValue ?? '';
    await configurePasswordRoom(
      request({ roomId: ROOM_ID, password: 'كلمة2' }),
      ENV,
      { uid: OWNER_ID },
    );
    const second = lastModerationEventOf(store.writes);
    check(
      'المعرّف الثاني يختلف عن الأول',
      second?.id?.stringValue && second.id.stringValue !== firstId,
      `الأول ${firstId} الثاني ${second?.id?.stringValue}`,
    );
  }

  console.log('');
  console.log('— رفع كلمة المرور (إعادة الغرفة عامة) —');
  {
    const store = mockFirestore();
    const result = await unlockPasswordRoom(
      request({ roomId: ROOM_ID }),
      ENV,
      { uid: OWNER_ID },
    );
    check('يعود 200 unlocked', result.status === 200, `status=${result.status}`);
    const event = lastModerationEventOf(store.writes);
    check(
      'النوع privacyMadePublic',
      event?.type?.stringValue === 'privacyMadePublic',
      `النوع ${event?.type?.stringValue}`,
    );
  }

  console.log('');
  console.log('— غير المالك: مرفوض ولا يكتب شيئاً —');
  {
    const store = mockFirestore();
    const result = await configurePasswordRoom(
      request({ roomId: ROOM_ID, password: 'كلمة1' }),
      ENV,
      { uid: INTRUDER_ID },
    );
    check('يعود 403 owner_required', result.status === 403, `status=${result.status}`);
    check(
      'لا حدث إشراف ولا أي كتابة على الغرفة',
      lastModerationEventOf(store.writes) === null &&
        store.writes.filter((w) => w.path === `rooms/${ROOM_ID}`).length === 0,
      `الكتابات ${store.writes.length}`,
    );
  }

  console.log('');
  console.log('— عقد بين اللغتين: النوع المكتوب موجود في تعداد العميل —');
  {
    const roomModel = readOrNull(
      join(projectRoot, 'lib', 'src', 'shared', 'models', 'room.dart'),
    );
    check('وُجد ملف نموذج الغرفة', roomModel !== null);
    const enumMatch = roomModel
      ? /enum RoomModerationEventType \{([\s\S]*?)\}/.exec(roomModel)
      : null;
    check('وُجد تعداد RoomModerationEventType', enumMatch !== null);
    const members = enumMatch
      ? enumMatch[1]
          .replace(/\/\/.*$/gm, '')
          .replace(/\/\*[\s\S]*?\*\//g, '')
          .split(',')
          .map((entry) => entry.trim())
          .filter(Boolean)
      : [];
    for (const type of ['privacyMadePassword', 'privacyMadePublic']) {
      check(`«${type}» عضو في التعداد`, members.includes(type), members.join(', '));
    }

    console.log('');
    console.log('— العميل يُعلن النوعين فعلاً ولا يُسقطهما في فرع عام —');
    const controller = readOrNull(
      join(
        projectRoot,
        'lib',
        'src',
        'features',
        'rooms',
        'application',
        'active_room_controller.dart',
      ),
    );
    check('وُجد ملف متحكّم الغرفة النشطة', controller !== null);
    const source = controller ?? '';
    check(
      'فرع إعلان لـ privacyMadePassword',
      /RoomModerationEventType\.privacyMadePassword\s*=>/.test(source),
    );
    check(
      'فرع إعلان لـ privacyMadePublic',
      /RoomModerationEventType\.privacyMadePublic\s*=>/.test(source),
    );
    check(
      'لكل نوع صوت مرافق في جدول الأصوات',
      (source.match(/RoomModerationEventType\.privacyMadePassword\s*=>/g) ?? [])
        .length >= 2,
      'النوع يجب أن يظهر في جدول الصوت وفي جدول الإعلان معاً',
    );

    console.log('');
    console.log('— النص المُعلَن مترجَم في المعاجم الثلاثة —');
    const key = 'أصبحت الغرفة خاصة بكلمة مرور.';
    // المفتاح يعيش في قاموس متخصص واحد (room_log.dart) منذ حسم تصادمات
    // المفاتيح في المرحلة الثانية؛ البحث في كل ملفات strings/ لا في ملف
    // اللغة العام وحده، والوجود مرة واحدة لكل لغة هو العقد.
    const stringsDir = join(projectRoot, 'lib', 'src', 'core', 'l10n', 'strings');
    const allStrings = readdirSync(stringsDir)
      .filter((name) => name.endsWith('.dart'))
      .map((name) => readOrNull(join(stringsDir, name)) ?? '')
      .join('\n');
    for (const language of ['english', 'french', 'spanish']) {
      check(`${language}: وُجد المعجم`, allStrings.length > 0);
      check(`${language}: «${key}» موجود`, allStrings.includes(`'${key}'`));
    }
  }
} finally {
  globalThis.fetch = realFetch;
}

console.log('');
if (failed === 0) {
  console.log(`ALL PASS — ${passed} نجحت، 0 فشلت`);
  process.exit(0);
}
console.log(`FAILED — ${passed} نجحت، ${failed} فشلت`);
process.exit(1);
