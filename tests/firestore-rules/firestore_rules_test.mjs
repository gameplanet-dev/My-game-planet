// اختبارات آلية لقواعد Firestore على المحاكي المحلي.
//
// القواعد ١٨٥٤ سطراً وكانت بلا اختبار آلي في CI؛ أداة
// `tool/verify_firestore_rules.py` تتحقق عبر Rules API الحية وتحتاج حساباً،
// فلا تصلح بوابة مستمرة. هنا تُشغَّل القواعد نفسها على محاكي Firestore
// بحالات حرجة: رفض افتراضي، مالك/عضو/مشرف/غريب/مجهول، تزوير ردّ الإدارة
// وطلبات الصداقة، قوائم الحقول، ومسار الأدوار الرسمي وحده بعد حذف مسار
// بريد المشرف الاحتياطي في المرحلة الأمنية الأولى.
//
// التشغيل: `npm test` هنا (يحتاج JDK للمحاكي؛ في CI يُثبَّت Temurin).
import { readFileSync } from 'node:fs';
import { after, before, beforeEach, describe, it } from 'node:test';

import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from '@firebase/rules-unit-testing';
import {
  collection,
  deleteDoc,
  doc,
  getDoc,
  getDocs,
  serverTimestamp,
  setDoc,
  Timestamp,
  updateDoc,
} from 'firebase/firestore';

const rules = readFileSync(
  new URL('../../firestore.rules', import.meta.url),
  'utf8',
);

let testEnv;

const ADMIN = 'admin1';
const OWNER = 'owner1';
const MEMBER = 'member1';
const STRANGER = 'stranger1';
const VICTIM = 'victim1';
const FINGERPRINT = 'ab'.repeat(32);

function ctx(uid, claims = {}) {
  return testEnv.authenticatedContext(uid, claims).firestore();
}
const unauth = () => testEnv.unauthenticatedContext().firestore();

async function seed() {
  await testEnv.withSecurityRulesDisabled(async (context) => {
    const db = context.firestore();
    const user = (extra = {}) => ({
      displayName: 'لاعب',
      handle: 'player',
      country: 'MA',
      joinedAt: Timestamp.fromMillis(1700000000000),
      ...extra,
    });
    await setDoc(doc(db, 'users', ADMIN), user({ role: 'admin' }));
    await setDoc(doc(db, 'users', OWNER), user());
    await setDoc(doc(db, 'users', MEMBER), user());
    await setDoc(doc(db, 'users', STRANGER), user());
    await setDoc(doc(db, 'users', VICTIM), user());
    await setDoc(doc(db, 'users', VICTIM, 'private', 'profile'), {
      email: 'victim@example.com',
      deviceFingerprint: FINGERPRINT,
    });
    await setDoc(doc(db, 'rooms', 'room1'), {
      ownerId: OWNER,
      ownerDisplayName: 'المالك',
      privacy: 'public',
      memberCount: 2,
    });
    const member = (userId, role) => ({
      userId,
      displayName: 'لاعب',
      handle: 'player',
      role,
      isBot: false,
      isVoiceMutedByOwner: false,
      isTextBlocked: false,
      isGameListener: false,
      isGameListenerForcedByOwner: false,
      voiceConnectionStatus: 'disconnected',
      roomConnectionStatus: 'connected',
      joinedAt: Timestamp.fromMillis(1700000000000),
    });
    await setDoc(doc(db, 'rooms', 'room1', 'members', OWNER), member(OWNER, 'owner'));
    await setDoc(doc(db, 'rooms', 'room1', 'members', MEMBER), member(MEMBER, 'member'));
    await setDoc(doc(db, 'supportTickets', 'ticket1'), {
      ownerId: VICTIM,
      type: 'appProblem',
      subject: 'مشكلة',
      description: 'وصف طويل بما يكفي لاجتياز الحد الأدنى',
      email: 'victim@example.com',
      status: 'underReview',
      createdAt: Timestamp.fromMillis(1700000000000),
      updatedAt: Timestamp.fromMillis(1700000000000),
    });
    await setDoc(doc(db, 'friendships', `${MEMBER}__${VICTIM}`), {
      participants: [MEMBER, VICTIM],
      requestedBy: MEMBER,
      requestedTo: VICTIM,
      status: 'pending',
      blockedBy: null,
      profiles: { [MEMBER]: {}, [VICTIM]: {} },
    });
    await setDoc(doc(db, 'bannedDevices', FINGERPRINT), {
      bannedAt: Timestamp.fromMillis(1700000000000),
    });
    await setDoc(doc(db, 'adminDevices', FINGERPRINT), {
      authorized: true,
      userId: ADMIN,
    });
    await setDoc(doc(db, 'system', 'maintenance'), { active: false });
  });
}

before(async () => {
  testEnv = await initializeTestEnvironment({
    projectId: 'demo-gameplanet-rules',
    firestore: { rules },
  });
});

after(async () => {
  await testEnv.cleanup();
});

beforeEach(async () => {
  await testEnv.clearFirestore();
  await seed();
});

describe('الرفض الافتراضي والمجهول', () => {
  it('مجهول لا يقرأ وثيقة مستخدم', async () => {
    await assertFails(getDoc(doc(unauth(), 'users', OWNER)));
  });

  it('مجموعة غير معرّفة مرفوضة قراءة وكتابة حتى للمسجّل', async () => {
    await assertFails(getDoc(doc(ctx(STRANGER), 'unknownCollection', 'x')));
    await assertFails(
      setDoc(doc(ctx(STRANGER), 'unknownCollection', 'x'), { a: 1 }),
    );
  });

  it('مجهول لا يكتب غرفة ولا تذكرة', async () => {
    await assertFails(
      setDoc(doc(unauth(), 'rooms', 'room2'), { ownerId: 'x' }),
    );
    await assertFails(
      setDoc(doc(unauth(), 'supportTickets', 't2'), { ownerId: 'x' }),
    );
  });
});

describe('مسار الأدوار الرسمي وحده', () => {
  it('مشرف بحقل role يسرد المستخدمين ويكتب system', async () => {
    await assertSucceeds(getDocs(collection(ctx(ADMIN), 'users')));
    await assertSucceeds(
      setDoc(doc(ctx(ADMIN), 'system', 'maintenance'), { active: true }),
    );
  });

  it('بريد موثّق بلا role ليس مشرفاً (حُذف المسار الاحتياطي)', async () => {
    const emailOnly = ctx('emailonly1', {
      email: 'someone@example.com',
      email_verified: true,
    });
    await assertFails(getDocs(collection(emailOnly, 'users')));
    await assertFails(
      setDoc(doc(emailOnly, 'system', 'maintenance'), { active: true }),
    );
  });

  it('غريب لا يسرد المستخدمين لكنه يقرأ وثيقة واحدة', async () => {
    await assertFails(getDocs(collection(ctx(STRANGER), 'users')));
    await assertSucceeds(getDoc(doc(ctx(STRANGER), 'users', OWNER)));
  });

  it('مشرف يغيّر دور مستخدم، وغريب لا يستطيع', async () => {
    await assertSucceeds(
      updateDoc(doc(ctx(ADMIN), 'users', MEMBER), { role: 'admin' }),
    );
    await assertFails(
      updateDoc(doc(ctx(STRANGER), 'users', STRANGER), { role: 'admin' }),
    );
  });

  it('إنشاء وثيقة ذاتية بـrole مرفوض، وبلا role مقبول', async () => {
    const base = {
      displayName: 'جديد',
      country: 'MA',
      joinedAt: serverTimestamp(),
    };
    await assertFails(
      setDoc(doc(ctx('newuser1'), 'users', 'newuser1'), {
        ...base,
        role: 'admin',
      }),
    );
    await assertSucceeds(
      setDoc(doc(ctx('newuser1'), 'users', 'newuser1'), base),
    );
  });

  it('حقل خارج القائمة في إنشاء المستخدم مرفوض', async () => {
    await assertFails(
      setDoc(doc(ctx('newuser2'), 'users', 'newuser2'), {
        displayName: 'جديد',
        country: 'MA',
        joinedAt: serverTimestamp(),
        isBanned: false,
      }),
    );
  });
});

describe('البيانات الخاصة', () => {
  it('صاحبها والمشرف يقرآن private/profile، والغريب لا', async () => {
    const path = ['users', VICTIM, 'private', 'profile'];
    await assertSucceeds(getDoc(doc(ctx(VICTIM), ...path)));
    await assertSucceeds(getDoc(doc(ctx(ADMIN), ...path)));
    await assertFails(getDoc(doc(ctx(STRANGER), ...path)));
    await assertFails(getDoc(doc(unauth(), ...path)));
  });
});

describe('تذاكر الدعم: لا ردّ إدارة مزيّف', () => {
  const ticket = (extra = {}) => ({
    ownerId: VICTIM,
    type: 'suggestion',
    subject: 'اقتراح',
    description: 'وصف طويل بما يكفي لاجتياز الحد الأدنى المطلوب',
    email: 'victim@example.com',
    status: 'underReview',
    createdAt: serverTimestamp(),
    updatedAt: serverTimestamp(),
    ...extra,
  });
  const victimCtx = () =>
    ctx(VICTIM, { email: 'victim@example.com', email_verified: true });

  it('إنشاء سليم مقبول', async () => {
    await assertSucceeds(
      setDoc(doc(victimCtx(), 'supportTickets', 'ticket2'), ticket()),
    );
  });

  it('حقن adminReply أو status resolved عند الإنشاء مرفوض', async () => {
    await assertFails(
      setDoc(
        doc(victimCtx(), 'supportTickets', 'ticket3'),
        ticket({ adminReply: 'رد مزيّف' }),
      ),
    );
    await assertFails(
      setDoc(
        doc(victimCtx(), 'supportTickets', 'ticket4'),
        ticket({ status: 'resolved' }),
      ),
    );
  });

  it('صاحب التذكرة لا يعدّلها، والمشرف يردّ', async () => {
    await assertFails(
      updateDoc(doc(victimCtx(), 'supportTickets', 'ticket1'), {
        adminReply: 'رد مزيّف',
        status: 'resolved',
      }),
    );
    await assertSucceeds(
      updateDoc(doc(ctx(ADMIN), 'supportTickets', 'ticket1'), {
        adminReply: 'رد حقيقي',
        status: 'resolved',
      }),
    );
  });

  it('غريب لا يقرأ تذكرة غيره', async () => {
    await assertFails(getDoc(doc(ctx(STRANGER), 'supportTickets', 'ticket1')));
    await assertSucceeds(getDoc(doc(victimCtx(), 'supportTickets', 'ticket1')));
  });
});

describe('طلبات الصداقة: لا قبول ذاتي ولا تزوير طرف', () => {
  const friendshipId = `${MEMBER}__${VICTIM}`;

  it('المطلوب إليه يقبل، والطالب لا يقبل طلبه بنفسه', async () => {
    await assertFails(
      updateDoc(doc(ctx(MEMBER), 'friendships', friendshipId), {
        status: 'accepted',
      }),
    );
    await assertSucceeds(
      updateDoc(doc(ctx(VICTIM), 'friendships', friendshipId), {
        status: 'accepted',
      }),
    );
  });

  it('غريب لا يقرأ ولا يعدّل صداقة غيره', async () => {
    await assertFails(getDoc(doc(ctx(STRANGER), 'friendships', friendshipId)));
    await assertFails(
      updateDoc(doc(ctx(STRANGER), 'friendships', friendshipId), {
        status: 'accepted',
      }),
    );
  });

  it('إنشاء طلب بمعرّف لا يطابق الطرفين مرفوض', async () => {
    await assertFails(
      setDoc(doc(ctx(STRANGER), 'friendships', 'wrong-id'), {
        participants: [STRANGER, VICTIM],
        requestedBy: STRANGER,
        requestedTo: VICTIM,
        status: 'pending',
        blockedBy: null,
        profiles: { [STRANGER]: {}, [VICTIM]: {} },
      }),
    );
  });

  it('إنشاء طلب مقبول جاهزاً مرفوض', async () => {
    await assertFails(
      setDoc(doc(ctx(STRANGER), 'friendships', `${STRANGER}__${VICTIM}`), {
        participants: [STRANGER, VICTIM],
        requestedBy: STRANGER,
        requestedTo: VICTIM,
        status: 'accepted',
        blockedBy: null,
        profiles: { [STRANGER]: {}, [VICTIM]: {} },
      }),
    );
  });
});

describe('الغرف والأعضاء', () => {
  it('عضو يقرأ أعضاء غرفته، وغريب لا يسردهم', async () => {
    await assertSucceeds(
      getDocs(collection(ctx(MEMBER), 'rooms', 'room1', 'members')),
    );
    await assertFails(
      getDocs(collection(ctx(STRANGER), 'rooms', 'room1', 'members')),
    );
  });

  it('غريب لا يحذف غرفة ولا يصفّر عدّادها', async () => {
    await assertFails(deleteDoc(doc(ctx(STRANGER), 'rooms', 'room1')));
    await assertFails(
      updateDoc(doc(ctx(STRANGER), 'rooms', 'room1'), { memberCount: 0 }),
    );
  });

  it('عضو لا يرقّي نفسه مالكاً في وثيقة عضويته', async () => {
    await assertFails(
      updateDoc(doc(ctx(MEMBER), 'rooms', 'room1', 'members', MEMBER), {
        role: 'owner',
      }),
    );
  });
});

describe('حظر الأجهزة وأجهزة الإدارة والنظام', () => {
  it('فحص حظر الجهاز قبل تسجيل الدخول: get مجهول مقبول، list وكتابة مرفوضان', async () => {
    await assertSucceeds(getDoc(doc(unauth(), 'bannedDevices', FINGERPRINT)));
    await assertFails(getDocs(collection(unauth(), 'bannedDevices')));
    await assertFails(getDocs(collection(ctx(STRANGER), 'bannedDevices')));
    await assertFails(
      setDoc(doc(ctx(STRANGER), 'bannedDevices', 'cd'.repeat(32)), {
        bannedAt: serverTimestamp(),
      }),
    );
    await assertFails(
      deleteDoc(doc(ctx(ADMIN), 'bannedDevices', FINGERPRINT)),
    );
  });

  it('adminDevices: get لصاحب الجهاز أو المشرف، list وكتابة للمشرف وحده', async () => {
    await assertFails(getDoc(doc(ctx(STRANGER), 'adminDevices', FINGERPRINT)));
    await assertSucceeds(getDoc(doc(ctx(ADMIN), 'adminDevices', FINGERPRINT)));
    await assertFails(getDoc(doc(unauth(), 'adminDevices', FINGERPRINT)));
    await assertFails(getDocs(collection(ctx(STRANGER), 'adminDevices')));
    await assertSucceeds(getDocs(collection(ctx(ADMIN), 'adminDevices')));
    await assertFails(
      setDoc(doc(ctx(STRANGER), 'adminDevices', 'ef'.repeat(32)), {
        uid: STRANGER,
      }),
    );
  });

  it('system يُقرأ علناً ويُكتب للمشرف وحده، والسرد مرفوض', async () => {
    await assertSucceeds(getDoc(doc(unauth(), 'system', 'maintenance')));
    await assertFails(getDocs(collection(unauth(), 'system')));
    await assertFails(getDocs(collection(ctx(STRANGER), 'system')));
    await assertFails(
      setDoc(doc(ctx(STRANGER), 'system', 'maintenance'), { active: true }),
    );
  });
});
