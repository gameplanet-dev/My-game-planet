/**
 * حارس إغلاقات v9 بمحرّك القواعد نفسه (محاكي Firestore):
 *   ١. البريد/تاريخ الميلاد/بصمة الجهاز لا تُكتب في `users/{uid}` العام.
 *   ٢. `users/{uid}/private/profile`: قراءة المالك والمشرف وحدهما.
 *   ٣. استعلام المشرف على المجموعة `private` يعمل، ولغير المشرف يُرفض.
 *   ٤. البريد وحده لا يمنح الإشراف (حُذف المسار التمهيدي في المرحلة الأمنية الأولى).
 */
import fs from 'node:fs';
import {initializeTestEnvironment,assertSucceeds,assertFails} from '@firebase/rules-unit-testing';
import {doc,setDoc,updateDoc,getDoc,getDocs,deleteDoc,collection,collectionGroup,query,serverTimestamp} from 'firebase/firestore';

const env=await initializeTestEnvironment({projectId:'demo-room-review',firestore:{host:'127.0.0.1',port:8088,rules:fs.readFileSync('../../firestore.rules','utf8')}});
const user=env.authenticatedContext('user1',{email:'user@example.com',email_verified:true}).firestore();
const other=env.authenticatedContext('user2',{email:'o@example.com',email_verified:true}).firestore();
const adminRole=env.authenticatedContext('admin1',{email:'admin@example.com',email_verified:true}).firestore();
const ownerVerified=env.authenticatedContext('own1',{email:'oussammatouil@gmail.com',email_verified:true}).firestore();
const ownerUnverified=env.authenticatedContext('own2',{email:'oussammatouil@gmail.com',email_verified:false}).firestore();
const ownerNoClaim=env.authenticatedContext('own3',{email:'oussammatouil@gmail.com'}).firestore();
const anon=env.unauthenticatedContext().firestore();

async function seed(){
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async c=>{
    const f=c.firestore();
    await setDoc(doc(f,'users/admin1'),{displayName:'a',handle:'a1',role:'admin'});
    await setDoc(doc(f,'users/user1'),{displayName:'u',handle:'u1',country:'MA',joinedAt:new Date()});
    await setDoc(doc(f,'users/user1/private/profile'),{email:'user@example.com',deviceFingerprint:'fp1'});
    await setDoc(doc(f,'users/user2'),{displayName:'o',handle:'o1',country:'MA',joinedAt:new Date()});
    await setDoc(doc(f,'users/user2/private/profile'),{email:'o@example.com',deviceFingerprint:'fp2'});
  });
}
let n=0;async function check(name,fn){await fn();n++;console.log('PASS '+name)}
try{
await seed();
// ١. الوثيقة العامة
await check('users: تحديث ملف المالك بالحقول العامة يمرّ',()=>assertSucceeds(updateDoc(doc(user,'users/user1'),{bio:'hi',updatedAt:serverTimestamp()})));
await check('users: كتابة email في الوثيقة العامة تُرفض',()=>assertFails(updateDoc(doc(user,'users/user1'),{email:'x@example.com'})));
await check('users: كتابة birthDate في الوثيقة العامة تُرفض',()=>assertFails(updateDoc(doc(user,'users/user1'),{birthDate:'2000-01-01'})));
await check('users: كتابة deviceFingerprint في الوثيقة العامة تُرفض',()=>assertFails(updateDoc(doc(user,'users/user1'),{deviceFingerprint:'fpx'})));
await check('users: إنشاء وثيقة جديدة بلا الحقول الخاصة يمرّ',()=>assertSucceeds(setDoc(doc(env.authenticatedContext('new1',{email:'n@e.com',email_verified:true}).firestore(),'users/new1'),{displayName:'n',handle:'n1',country:'MA',joinedAt:serverTimestamp()})));
await check('users: إنشاء وثيقة جديدة تحمل email يُرفض',()=>assertFails(setDoc(doc(env.authenticatedContext('new2',{email:'n@e.com',email_verified:true}).firestore(),'users/new2'),{displayName:'n',handle:'n2',country:'MA',joinedAt:serverTimestamp(),email:'n@e.com'})));
// ٢. الوثيقة الخاصة
await check('private: المالك يقرأ وثيقته',()=>assertSucceeds(getDoc(doc(user,'users/user1/private/profile'))));
await check('private: مسجّل آخر لا يقرأ وثيقة غيره',()=>assertFails(getDoc(doc(other,'users/user1/private/profile'))));
await check('private: غير المسجّل لا يقرأ',()=>assertFails(getDoc(doc(anon,'users/user1/private/profile'))));
await check('private: المشرف (role) يقرأ وثيقة أي مستخدم',()=>assertSucceeds(getDoc(doc(adminRole,'users/user1/private/profile'))));
await check('private: المالك يكتب البريد والبصمة',()=>assertSucceeds(setDoc(doc(user,'users/user1/private/profile'),{email:'user@example.com',deviceFingerprint:'fp1b',updatedAt:serverTimestamp()},{merge:true})));
await check('private: كتابة وثيقة مستخدم آخر تُرفض',()=>assertFails(setDoc(doc(other,'users/user1/private/profile'),{email:'evil@example.com'},{merge:true})));
await check('private: حقل زائد يُرفض (role)',()=>assertFails(setDoc(doc(user,'users/user1/private/profile'),{role:'admin'},{merge:true})));
await check('private: بصمة فارغة تُرفض',()=>assertFails(setDoc(doc(user,'users/user1/private/profile'),{deviceFingerprint:''},{merge:true})));
await check('private: بصمة أطول من 100 تُرفض',()=>assertFails(setDoc(doc(user,'users/user1/private/profile'),{deviceFingerprint:'x'.repeat(101)},{merge:true})));
await check('private: معرّف وثيقة غير profile يُرفض',()=>assertFails(setDoc(doc(user,'users/user1/private/other'),{email:'a@b.com'})));
await check('private: الحذف ممنوع',()=>assertFails(deleteDoc(doc(user,'users/user1/private/profile'))));
await check('private: المشرف لا يكتب وثيقة غيره',()=>assertFails(setDoc(doc(adminRole,'users/user1/private/profile'),{email:'x@y.com'},{merge:true})));
// ٣. استعلام المجموعة
await check('private: المشرف يسرد collectionGroup',async()=>{const s=await assertSucceeds(getDocs(query(collectionGroup(adminRole,'private'))));if(s.size!==2)throw new Error('size '+s.size)});
await check('private: غير المشرف لا يسرد collectionGroup',()=>assertFails(getDocs(query(collectionGroup(user,'private')))));
await check('private: غير المشرف لا يسرد المجموعة الفرعية لغيره',()=>assertFails(getDocs(collection(other,'users/user1/private'))));
// ٤. لا إشراف بالبريد بعد حذف المسار التمهيدي
await check('admin-email: موثَّق بلا دور ⇒ ليس مشرفاً (لا يقرأ وثيقة خاصة)',()=>assertFails(getDoc(doc(ownerVerified,'users/user1/private/profile'))));
await check('admin-email: غير موثَّق ⇒ ليس مشرفاً',()=>assertFails(getDoc(doc(ownerUnverified,'users/user1/private/profile'))));
await check('admin-email: بلا ادّعاء email_verified ⇒ ليس مشرفاً',()=>assertFails(getDoc(doc(ownerNoClaim,'users/user1/private/profile'))));
await check('admin-email: غير موثَّق لا يسرد users',()=>assertFails(getDocs(collection(ownerUnverified,'users'))));
await check('admin-email: موثَّق بلا دور لا يسرد users',()=>assertFails(getDocs(collection(ownerVerified,'users'))));
console.log('TOTAL '+n+' v9 rules checks passed');
}catch(e){console.error('FAIL after '+n+' checks',e);process.exitCode=1}finally{await env.cleanup()}
