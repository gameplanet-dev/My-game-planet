/**
 * حارس إغلاقات v8 الثلاثة بمحرّك القواعد نفسه (محاكي Firestore):
 *
 *   ١. إنشاء التذكرة مقيَّد: قائمة حقول مغلقة، بريد مربوط برمز الهوية،
 *      حالة `underReview` حصراً، ولا `adminReply` عند الإنشاء.
 *   ٢. قراءة `users` مفصولة: `get` لكل مسجّل و`list` للمشرف فقط.
 *   ٣. سجلّ `handles` الجديد: حجز بمعرّف الوثيقة، للمالك وحده، بلا سرد.
 *
 * كل حالة سلبية هنا كانت **تمرّ** قبل v8 (أو كانت مساراً شرعياً يُحمى من
 * الكسر)، فسقوط أي منها يعني عودة الثغرة أو كسر مسار العميل.
 */
import fs from 'node:fs';
import {initializeTestEnvironment,assertSucceeds,assertFails} from '@firebase/rules-unit-testing';
import {doc,setDoc,updateDoc,deleteDoc,getDoc,getDocs,collection,query,where,limit,serverTimestamp,Timestamp,writeBatch} from 'firebase/firestore';

const env=await initializeTestEnvironment({projectId:'demo-room-review',firestore:{host:'127.0.0.1',port:8088,rules:fs.readFileSync('../../firestore.rules','utf8')}});

// **البريد في سياق المصادقة:** القاعدة تقارن `email` التذكرة بـ
// `request.auth.token.email.lower()` — فالسياق يحمل البريد كما يفعل الرمز
// الحقيقي، بما فيه حالة الأحرف المختلطة للفحص الثاني.
const user=env.authenticatedContext('user1',{email:'user@example.com'}).firestore();
const mixedCase=env.authenticatedContext('user2',{email:'MixedCase@Example.com'}).firestore();
const other=env.authenticatedContext('outsider',{email:'outsider@example.com'}).firestore();
const admin=env.authenticatedContext('admin1',{email:'admin@example.com'}).firestore();
const anon=env.unauthenticatedContext().firestore();

const ticket=(overrides={})=>({
  ownerId:'user1',
  type:'accountProblem',
  subject:'مشكلة في تسجيل الدخول',
  description:'وصف المشكلة بالتفصيل الكافي ليمرّ من الحدّ الأدنى',
  email:'user@example.com',
  status:'underReview',
  createdAt:serverTimestamp(),
  updatedAt:serverTimestamp(),
  ...overrides,
});

async function seed(){
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async c=>{
    const b=writeBatch(c.firestore());
    b.set(doc(c.firestore(),'users/admin1'),{displayName:'admin',handle:'admin1',role:'admin'});
    b.set(doc(c.firestore(),'users/user1'),{displayName:'user',handle:'user1',email:'user@example.com'});
    b.set(doc(c.firestore(),'users/outsider'),{displayName:'outsider',handle:'outsider',birthDate:'2000-01-01'});
    b.set(doc(c.firestore(),'supportTickets/T1'),{
      ownerId:'user1',type:'suggestion',subject:'اقتراح',description:'وصف طويل كافٍ للحدّ الأدنى',
      email:'user@example.com',status:'underReview',createdAt:Timestamp.now(),updatedAt:Timestamp.now(),
    });
    await b.commit();
  });
}

let n=0;async function check(name,fn){await fn();n++;console.log('PASS '+name)}

try{
// ── ١. إنشاء التذكرة الشرعي يبقى يعمل ────────────────────────────────
await seed();
await check('ticket: الإنشاء الشرعي بالحقول التي يكتبها العميل بالضبط',()=>assertSucceeds(setDoc(doc(user,'supportTickets/ok1'),ticket())));
await check('ticket: الإنشاء الشرعي مع الأدلة والمُبلَّغ عنه',()=>assertSucceeds(setDoc(doc(user,'supportTickets/ok2'),ticket({evidenceIds:['ev1','ev2'],reportedUserId:'outsider'}))));
await check('ticket: اختلاف حالة أحرف البريد عن الرمز يمرّ (مقارنة مصغَّرة)',()=>assertSucceeds(setDoc(doc(mixedCase,'supportTickets/ok3'),ticket({ownerId:'user2',email:'mixedcase@example.com'}))));

// ── الثغرة الأولى: ما كان يمرّ قبل v8 ────────────────────────────────
await check('ticket: حقل زائد يُرفض',()=>assertFails(setDoc(doc(user,'supportTickets/bad1'),ticket({adminNotes:'ملاحظة مزروعة'}))));
await check('ticket: ردّ إدارة مزيّف عند الإنشاء يُرفض',()=>assertFails(setDoc(doc(user,'supportTickets/bad2'),ticket({status:'resolved',adminReply:'رُوجعت وقُبلت'}))));
await check('ticket: تذكرة تولد resolved تُرفض',()=>assertFails(setDoc(doc(user,'supportTickets/bad3'),ticket({status:'resolved'}))));
await check('ticket: بريد منتحَل يُرفض',()=>assertFails(setDoc(doc(user,'supportTickets/bad4'),ticket({email:'someone.else@example.com'}))));
await check('ticket: تذكرة مؤرَّخة في المستقبل تُرفض',()=>assertFails(setDoc(doc(user,'supportTickets/bad5'),ticket({createdAt:Timestamp.fromMillis(Date.now()+3600000)}))));
await check('ticket: تذكرة باسم غيرك تُرفض',()=>assertFails(setDoc(doc(user,'supportTickets/bad6'),ticket({ownerId:'outsider'}))));
await check('ticket: بلا تسجيل دخول تُرفض',()=>assertFails(setDoc(doc(anon,'supportTickets/bad7'),ticket())));

// ── مسار الردّ الحقيقي للمشرف لا يُكسر ───────────────────────────────
await check('ticket: المشرف يردّ ويحوّل الحالة (مسار العميل الإداري)',()=>assertSucceeds(updateDoc(doc(admin,'supportTickets/T1'),{status:'resolved',adminReply:'تمّت المعالجة',updatedAt:serverTimestamp()})));
await check('ticket: المالك يقرأ تذكرته',()=>assertSucceeds(getDoc(doc(user,'supportTickets/T1'))));
await check('ticket: غير المالك لا يقرأها',()=>assertFails(getDoc(doc(other,'supportTickets/T1'))));

// ── ٢. قراءة users مفصولة ────────────────────────────────────────────
await check('users: المسجّل يقرأ وثيقته',()=>assertSucceeds(getDoc(doc(user,'users/user1'))));
await check('users: المسجّل يقرأ وثيقة غيره (ملف لاعب فردي)',()=>assertSucceeds(getDoc(doc(user,'users/outsider'))));
await check('users: غير المسجّل لا يقرأ',()=>assertFails(getDoc(doc(anon,'users/user1'))));
await check('users: المشرف يسرد المجموعة (شاشة الإدارة)',()=>assertSucceeds(getDocs(collection(admin,'users'))));
await check('users: غير المشرف لا يسرد المجموعة — الثغرة المُغلقة',()=>assertFails(getDocs(collection(user,'users'))));
await check('users: استعلام handle القديم مرفوض الآن — يمنع الالتفاف على السرد',()=>assertFails(getDocs(query(collection(user,'users'),where('handle','==','outsider'),limit(2)))));

// ── ٣. سجلّ handles ──────────────────────────────────────────────────
await check('handles: المستخدم يحجز معرّفه',()=>assertSucceeds(setDoc(doc(user,'handles/sa3ed'),{uid:'user1',updatedAt:serverTimestamp()})));
await check('handles: أي مسجّل يقرأ حجزاً قائماً (فحص التفرّد)',()=>assertSucceeds(getDoc(doc(other,'handles/sa3ed'))));
await check('handles: المالك يجدّد حجزه (set بنفس uid)',()=>assertSucceeds(setDoc(doc(user,'handles/sa3ed'),{uid:'user1',updatedAt:serverTimestamp()})));
await check('handles: المالك يحرّر معرّفه',()=>assertSucceeds(deleteDoc(doc(user,'handles/sa3ed'))));
await seed();
await env.withSecurityRulesDisabled(async c=>{const b=writeBatch(c.firestore());b.set(doc(c.firestore(),'handles/sa3ed'),{uid:'user1',updatedAt:Timestamp.now()});await b.commit()});
await check('handles: غير المالك لا يحرّر المعرّف',()=>assertFails(deleteDoc(doc(other,'handles/sa3ed'))));
await check('handles: الحجز باسم حساب آخر يُرفض',()=>assertFails(setDoc(doc(other,'handles/newhandle'),{uid:'user1',updatedAt:serverTimestamp()})));
await check('handles: حقل زائد يُرفض',()=>assertFails(setDoc(doc(user,'handles/newhandle2'),{uid:'user1',updatedAt:serverTimestamp(),email:'x@x.com'})));
await check('handles: ختم قديم لا يمرّ كـserverTimestamp',()=>assertFails(setDoc(doc(user,'handles/newhandle3'),{uid:'user1',updatedAt:Timestamp.fromMillis(Date.now()-60000)})));
await check('handles: السرد ممنوع على الجميع',()=>assertFails(getDocs(collection(user,'handles'))));
await check('handles: السرد ممنوع حتى للمشرف',()=>assertFails(getDocs(collection(admin,'handles'))));

console.log(`TOTAL ${n} v8 rules checks passed`);
}finally{
  await env.cleanup();
}
