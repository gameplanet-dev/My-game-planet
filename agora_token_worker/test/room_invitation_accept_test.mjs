// عقد قبول الدعوة في غرفة محميّة بكلمة مرور — **والحدث في سجل الغرفة**.
//
// **العطل الذي وُلد منه هذا الملف:** كان `acceptRoomInvitation` طريقاً ثالثاً
// للدخول (بجانب «فتح الباب للداقّ» و«الدخول بكلمة المرور») **بلا كتابة سجل**.
// فالمدعوّ يدخل الغرفة ولا يظهر دخوله في تبويبة «الانضمام والمغادرة» — وهي
// **التبويبة الافتراضية** في شاشة السجل. والنتيجة أن السجل يناقض «من في
// الغرفة»: يعدّ الحاضرين ولا يروي كيف دخلوا.
//
// وكل المسارات الثلاثة تمرّ عبر **Admin SDK** (تتجاوز القواعد)، فلا قاعدة
// تمنع نسيان الحدث ولا خطأ يظهر في أي سجل — ولهذا كان العطل غير مرئي.
//
// والصمت هو الخطر الأكبر: `permission-denied` في Firestore **لا يظهر في أي
// سجل** (لا Cloud Functions ولا Worker ولا وحدة تحكّم)، فحقل زائد أو ناقص في
// الحدث يُسقط الميزة كلها بلا أثر. ولهذا نُطابق **المفاتيح الثمانية بالضبط**
// كما تفرضها `validRoomLogEvent` في `firestore.rules`.
import assert from 'node:assert/strict';
import { generateKeyPairSync } from 'node:crypto';

import { acceptRoomInvitation } from '../src/password_rooms.js';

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

const ROOM_ID = 'room_invite_1';
const OWNER_ID = 'owner_invite_1';
const INVITEE_ID = 'invitee_invite_1';
const INVITATION_ID = 'invitation_invite_1';

const stringValue = (value) => ({ stringValue: value });
const booleanValue = (value) => ({ booleanValue: value });
const integerValue = (value) => ({ integerValue: `${value}` });

// **يُحفظ قبل الاستبدال ويُعاد في `finally`:** المحاكي يُثبّت `globalThis.fetch`
// عالمياً، فنسيانه يتركه لبقية العملية — وسلسلة اختبارات تُشغَّل بعدنا كانت
// ستتحدّث إلى مُحاكي ميّت بلا أن تعرف السبب.
const realFetch = globalThis.fetch;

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

/// Firestore مُحاكى يسجّل القراءات والكتابات كي يُفحَص **ما كُتب فعلاً**.
function mockFirestore({ seeded = {}, failCommit = false } = {}) {
  const documents = new Map(Object.entries(seeded));
  const state = { reads: [], commits: [] };
  globalThis.fetch = async (url, options = {}) => {
    const target = typeof url === 'string' ? url : url.toString();
    const json = (body, status = 200) =>
      new Response(JSON.stringify(body), {
        status,
        headers: { 'Content-Type': 'application/json' },
      });

    if (target.startsWith('https://oauth2.googleapis.com')) {
      return json({ access_token: 'fake-token', expires_in: 3600 });
    }
    // قبول الدعوة صار معاملة غرفة في v7: يبدأ بـ`:beginTransaction`، يقرأ عبر
    // `:batchGet`، ويُنهي بـ`:commit` (أو `:rollback` عند الفشل).
    if (target.includes('/documents:batchGet')) {
      const payload = JSON.parse(options.body);
      const result = await globalThis.fetch('https://firestore.googleapis.com/v1/' + payload.documents[0], {});
      if (!result.ok && result.status !== 404) return result;
      return new Response(JSON.stringify([result.ok ? { found: await result.json() } : { missing: payload.documents[0] }]));
    }
    if (target.includes('/documents:beginTransaction')) return new Response(JSON.stringify({ transaction: 'test-room-transaction' }));
    if (target.includes('/documents:rollback')) return new Response('{}');
    if (target.includes('/documents:commit')) {
      state.commits.push(options.body ? JSON.parse(options.body).writes ?? [] : []);
      if (failCommit) return json({ error: { code: 500 } }, 500);
      return json({ writeResults: [] });
    }
    const match = /\/documents\/(.+?)(\?|$)/.exec(target);
    const path = match ? decodeURIComponent(match[1]) : '';
    state.reads.push(path);
    if (!documents.has(path)) return json({ error: { code: 404 } }, 404);
    return json({
      name: `projects/demo/databases/(default)/documents/${path}`,
      fields: documents.get(path),
    });
  };
  return state;
}

/// دعوة معلّقة صالحة + غرفة + ملف المدعوّ.
/// `senderId` إلزامي منذ v7: القبول يشترط أن يكون مرسل الدعوة مالك الغرفة.
function seededInvitation({ expiresInMs = 60_000, status = 'pending', senderId = OWNER_ID } = {}) {
  return {
    [`invitations/${INVITATION_ID}`]: {
      senderId: stringValue(senderId),
      recipientId: stringValue(INVITEE_ID),
      roomId: stringValue(ROOM_ID),
      status: stringValue(status),
      expiresAt: { timestampValue: new Date(Date.now() + expiresInMs).toISOString() },
    },
    [`rooms/${ROOM_ID}`]: {
      ownerId: stringValue(OWNER_ID),
      privacy: stringValue('private'),
      accessMode: stringValue('password'),
      memberCount: integerValue(3),
      roomLogSeq: integerValue(7),
    },
    [`users/${INVITEE_ID}`]: {
      displayName: stringValue('المدعوّ'),
      handle: stringValue('invitee'),
    },
  };
}

const pathOf = (name) => {
  const marker = '/documents/';
  const index = name.indexOf(marker);
  return index === -1 ? '' : decodeURIComponent(name.slice(index + marker.length));
};

function request(body) {
  return { json: async () => body };
}

const invitee = { uid: INVITEE_ID };

try {
  console.log('— قبول دعوة صالحة —');
  {
    const state = mockFirestore({ seeded: seededInvitation() });
    const result = await acceptRoomInvitation(
      request({ invitationId: INVITATION_ID }),
      ENV,
      invitee,
    );
    check('يعود 200 joined', result.status === 200, `status=${result.status}`);

    const writes = state.commits[0] ?? [];
    check('كتابة واحدة مركّبة', state.commits.length === 1);

    // **حدث الانضمام في السجل.** هذه هي الكتابة الرابعة التي كانت غائبة.
    const logWrite = writes.find((w) => /\/roomLog\//.test(pathOf(w.update?.name ?? '')));
    check('كُتب حدث في سجل الغرفة', logWrite !== undefined, 'لا كتابة على مسار roomLog');

    const f = logWrite?.update?.fields ?? {};
    check('النوع memberJoined', f.type?.stringValue === 'memberJoined', `النوع ${f.type?.stringValue}`);
    // **المفاتيح الثمانية بالضبط** — حقل زائد أو ناقص = رفض صامت في الإنتاج.
    check(
      'المفاتيح الثمانية بالضبط (عقد validRoomLogEvent)',
      JSON.stringify(Object.keys(f).sort()) ===
        JSON.stringify([
          'actorId', 'actorName', 'details', 'occurredAt',
          'seq', 'targetId', 'targetName', 'type',
        ]),
      `وجدنا ${JSON.stringify(Object.keys(f).sort())}`,
    );
    check(
      'seq عدد صحيح ≥ ١',
      Number.isInteger(Number(f.seq?.integerValue)) && Number(f.seq?.integerValue) >= 1,
      `seq=${f.seq?.integerValue}`,
    );
    // **وoccurredAt طابع زمني لا نصّ** — وهو العطل الذي أعمى الميزة أصلاً:
    // العميل يكتب نصّ RFC3339 والمحرّك يفسّره `timestamp`، فشرط `is string`
    // كان كاذباً على كل حدث.
    check(
      'occurredAt طابع زمني (لا نصّ)',
      typeof f.occurredAt?.timestampValue === 'string' && f.occurredAt.timestampValue.length > 0,
      `occurredAt=${JSON.stringify(f.occurredAt)}`,
    );
    check('details خريطة', f.details?.mapValue !== undefined);
    // **الفاعل هو المدعوّ** — خلافاً لفتح الباب: هنا الدعوة هي الإذن السابق،
    // فدخوله فعلُه لا فعل أحد غيره.
    check('الفاعل هو المدعوّ', f.actorId?.stringValue === INVITEE_ID, `actorId=${f.actorId?.stringValue}`);
    check('والهدف هو المدعوّ', f.targetId?.stringValue === INVITEE_ID);

    // **والعدّادان معاً في الدفعة نفسها** — وإلا تزاحمت أرقام التسلسل.
    const transform = writes.find((w) => w.transform)?.transform?.fieldTransforms ?? [];
    const paths = transform.map((t) => t.fieldPath);
    check('memberCount يزيد', paths.includes('memberCount'));
    check('roomLogSeq يزيد', paths.includes('roomLogSeq'));
    // **و`seq` يوافق `roomLogSeq + 1`** — الوثيقة المزروعة تحمل ٧، فيجب أن
    // يحمل الحدث ٨. ولو خالفا لتناقض السجل مع العدّاد فاختلّ الترتيب.
    check(
      'seq يوافق roomLogSeq المقروء + ١',
      Number(f.seq?.integerValue) === 8,
      `seq=${f.seq?.integerValue} والمتوقّع ٨`,
    );
  }

  console.log('');
  console.log('— الحالات الرافضة لا تكتب شيئاً —');
  {
    // **الفحص الجديد في v7 (F1):** دعوة لم يرسلها مالك الغرفة الحالي
    // تُرفض 403 ولا تُنشئ عضوية — كانت تُقبل في v6 فتلتفّ على البوابة.
    const state = mockFirestore({ seeded: seededInvitation({ senderId: 'member_not_owner' }) });
    const result = await acceptRoomInvitation(
      request({ invitationId: INVITATION_ID }),
      ENV,
      invitee,
    );
    check(
      'دعوة من غير المالك ⇒ 403 invitation_not_from_owner',
      result.status === 403 && result.body?.error === 'invitation_not_from_owner',
      `status=${result.status} error=${result.body?.error}`,
    );
    check('ولا كتابة إطلاقاً', state.commits.length === 0);
  }
  {
    const state = mockFirestore({ seeded: seededInvitation({ status: 'accepted' }) });
    const result = await acceptRoomInvitation(
      request({ invitationId: INVITATION_ID }),
      ENV,
      invitee,
    );
    check('دعوة مقبولة سابقاً ⇒ 409', result.status === 409, `status=${result.status}`);
    check('ولا كتابة إطلاقاً', state.commits.length === 0);
  }
  {
    const state = mockFirestore({ seeded: seededInvitation({ expiresInMs: -1000 }) });
    const result = await acceptRoomInvitation(
      request({ invitationId: INVITATION_ID }),
      ENV,
      invitee,
    );
    check('دعوة منتهية ⇒ 409', result.status === 409, `status=${result.status}`);
    check('ولا كتابة إطلاقاً', state.commits.length === 0);
  }
  {
    const state = mockFirestore({ seeded: seededInvitation() });
    const result = await acceptRoomInvitation(
      request({ invitationId: INVITATION_ID }),
      ENV,
      { uid: 'someone_else' },
    );
    check('مستلم آخر ⇒ 409', result.status === 409, `status=${result.status}`);
    check('ولا كتابة إطلاقاً', state.commits.length === 0);
  }
  {
    const state = mockFirestore({ seeded: seededInvitation() });
    const result = await acceptRoomInvitation(
      request({ invitationId: 'bad/../id' }),
      ENV,
      invitee,
    );
    check('معرّف دعوة فيه تسلّل مسار ⇒ 400', result.status === 400, `status=${result.status}`);
    check('ولا قراءة إطلاقاً (الفخ يُغلق قبل الشبكة)', state.reads.length === 0);
  }

  console.log('');
  console.log('— فشل الكتابة لا ينجح كاذباً —');
  {
    const state = mockFirestore({ seeded: seededInvitation(), failCommit: true });
    const result = await acceptRoomInvitation(
      request({ invitationId: INVITATION_ID }),
      ENV,
      invitee,
    );
    check('فشل Firestore ⇒ 502 لا «تم الانضمام»', result.status === 502, `status=${result.status}`);
  }
  // ── المتفرج المفروض والحظر في الاتجاهين ──────────────────────────────────
  //
  // **نفس القرار في كل الأبواب.** كان فتح الباب يطبّق `forcedSpectatorIds`
  // وحده، فمن فرض عليه المالك المتفرج يخرج ويعود بدعوة فيصير لاعباً نشطاً —
  // أي أن قرار المالك يسقط بمجرّد تغيير طريق الدخول. والحجب كان يُقرأ في
  // اتجاه واحد فقط، فمن حجب المالك يدخل غرفته من هنا.
  console.log('');
  console.log('— المتفرج المفروض والحظر —');
  {
    const seeded = seededInvitation();
    seeded[`rooms/${ROOM_ID}`] = {
      ...seeded[`rooms/${ROOM_ID}`],
      forcedSpectatorIds: { arrayValue: { values: [{ stringValue: INVITEE_ID }] } },
    };
    const state = mockFirestore({ seeded });
    const result = await acceptRoomInvitation(
      request({ invitationId: INVITATION_ID }),
      ENV,
      invitee,
    );
    check('الدعوة تُقبل', result.status === 200, `status=${result.status}`);
    const writes = state.commits[0] ?? [];
    const memberWrite = writes.find(
      (w) => pathOf(w.update?.name ?? '') === `rooms/${ROOM_ID}/members/${INVITEE_ID}`,
    );
    const mf = memberWrite?.update?.fields ?? {};
    check('المتفرج المفروض يبقى متفرجاً', mf.isGameListener?.booleanValue === true,
      `isGameListener=${JSON.stringify(mf.isGameListener)}`);
    check('والفرض منسوب للمالك لا للعضو', mf.isGameListenerForcedByOwner?.booleanValue === true);
  }
  {
    const seeded = seededInvitation();
    seeded[`users/${INVITEE_ID}/blockedUsers/${OWNER_ID}`] = {
      blockedAt: { timestampValue: '2026-09-01T00:00:00Z' },
    };
    const state = mockFirestore({ seeded });
    const result = await acceptRoomInvitation(
      request({ invitationId: INVITATION_ID }),
      ENV,
      invitee,
    );
    check('من حجب المالك لا يدخل بدعوة (الاتجاه العكسي)',
      result.status === 403 && result.body.error === 'blockedByOwner',
      `status=${result.status} error=${result.body.error}`);
    check('ولا تُكتب عضوية لداخل مرفوض', state.commits.length === 0);
  }

  console.log('— سقف أعضاء الغرفة: 10 (قرار المالك، v12) —');
  for (const [count, expectJoin] of [[9, true], [10, false], [11, false]]) {
    const seeded = seededInvitation();
    seeded[`rooms/${ROOM_ID}`].memberCount = integerValue(count);
    const state = mockFirestore({ seeded });
    const result = await acceptRoomInvitation(
      request({ invitationId: INVITATION_ID }),
      ENV,
      invitee,
    );
    if (expectJoin) {
      check(`غرفة فيها ${count}: الدعوة تُقبل (العاشر)`, result.status === 200, `status=${result.status}`);
    } else {
      check(`غرفة فيها ${count}: 409 room_full`,
        result.status === 409 && result.body.error === 'room_full',
        `status=${result.status} error=${result.body?.error}`);
      check(`غرفة فيها ${count}: لا كتابة`, state.commits.length === 0);
    }
  }
} finally {
  globalThis.fetch = realFetch;
}

console.log('');
if (failed === 0) {
  console.log(`✔ عقد قبول الدعوة: الانضمام يُسجَّل في السجل — ${passed} نجحت، 0 فشلت`);
  process.exit(0);
} else {
  console.log(`✘ عقد قبول الدعوة: ${passed} نجحت، ${failed} فشلت`);
  process.exit(1);
}
