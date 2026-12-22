/**
 * اختبار سكربت الترحيل `tool/backfill_users_v9.mjs` على المحاكي نفسه:
 * تجربة جافة لا تكتب، تنفيذ، تكرار التنفيذ (idempotent)، التعارض، وعدم
 * الكتابة فوق قيمة خاصة موجودة.
 */
import {execFileSync} from 'node:child_process';
import fs from 'node:fs';
import {initializeTestEnvironment} from '@firebase/rules-unit-testing';
import {doc,getDoc,setDoc} from 'firebase/firestore';

const env=await initializeTestEnvironment({projectId:'demo-room-review',firestore:{host:'127.0.0.1',port:8088,rules:fs.readFileSync('../../firestore.rules','utf8')}});
const run=(...a)=>JSON.parse(execFileSync('node',['../../tool/backfill_users_v9.mjs','--emulator','127.0.0.1:8088','--project','demo-room-review',...a],{encoding:'utf8',stdio:['ignore','pipe','pipe']}).split('\n(')[0]);
let n=0;function ok(c,m){if(!c)throw new Error('FAIL '+m);n++;console.log('PASS '+m)}
try{
await env.clearFirestore();
await env.withSecurityRulesDisabled(async c=>{
  const f=c.firestore();
  await setDoc(doc(f,'users/u1'),{displayName:'A',handle:'Alice',email:'a@x.com',birthDate:'2000-01-01',deviceFingerprint:'fpA'});
  await setDoc(doc(f,'users/u2'),{displayName:'B',handle:'bob'});
  await setDoc(doc(f,'users/u3'),{displayName:'C',handle:'alice',email:'c@x.com'});          // نفس معرّف u1 بعد التطبيع
  await setDoc(doc(f,'users/u4'),{displayName:'D',handle:'dan',email:'old@x.com'});
  await setDoc(doc(f,'users/u4/private/profile'),{email:'new@x.com'});                      // الخاص يتقدّم
  await setDoc(doc(f,'users/u5'),{displayName:'E'});                                          // بلا معرّف
  await setDoc(doc(f,'handles/dan'),{uid:'u4'});                                              // حجز قائم صحيح
});
const get=async p=>env.withSecurityRulesDisabled(async c=>{const s=await getDoc(doc(c.firestore(),p));return s.exists()?s.data():null}).then(()=>null);
async function read(p){let out;await env.withSecurityRulesDisabled(async c=>{const s=await getDoc(doc(c.firestore(),p));out=s.exists()?s.data():null});return out}

const dry=run();
ok(dry.mode==='dry-run'&&dry.users===5,'dry-run: يعدّ 5 مستخدمين');
ok(await read('handles/alice')===null&&await read('users/u1/private/profile')===null,'dry-run: لا كتابة');
ok((await read('users/u1')).email==='a@x.com','dry-run: الوثيقة العامة لم تتغيّر');

const r1=run('--apply');
ok(r1.handles.created===2,'apply: أُنشئ حجزان (alice وbob)');
ok(r1.handles.alreadyOk===1,'apply: حجز dan القائم يُتخطّى');
ok(r1.handles.conflicts.length===1&&r1.handles.conflicts[0].uid==='u3','apply: تعارض u3/alice يُسجَّل ولا يُغيَّر');
ok((await read('handles/alice')).uid==='u1','apply: حجز alice بقي لأول مستخدم');
ok(r1.handles.skippedNoHandle===1,'apply: مستخدم بلا معرّف يُتخطّى');
const p1=await read('users/u1/private/profile');
ok(p1.email==='a@x.com'&&p1.deviceFingerprint==='fpA'&&p1.birthDate==='2000-01-01','apply: الحقول الثلاثة انتقلت إلى private/profile');
const u1=await read('users/u1');
ok(!('email' in u1)&&!('birthDate' in u1)&&!('deviceFingerprint' in u1)&&u1.displayName==='A'&&u1.handle==='Alice','apply: حُذفت الثلاثة من العامة وبقي غيرها');
ok((await read('users/u4/private/profile')).email==='new@x.com','apply: القيمة الخاصة الموجودة لم تُستبدل');
ok(!('email' in await read('users/u4')),'apply: القديم حُذف من العامة رغم وجود الخاص');

const r2=run('--apply');
ok(r2.handles.created===0&&r2.private.moved===0,'تكرار التنفيذ: لا شيء يتغيّر (idempotent)');
ok((await read('users/u1/private/profile')).email==='a@x.com','تكرار التنفيذ: القيم سليمة');

// keep-legacy
await env.withSecurityRulesDisabled(async c=>{await setDoc(doc(c.firestore(),'users/u6'),{displayName:'F',handle:'fay',email:'f@x.com'})});
const r3=run('--apply','--keep-legacy','--phase','private');
ok(r3.private.legacyKept===1&&(await read('users/u6')).email==='f@x.com'&&(await read('users/u6/private/profile')).email==='f@x.com','--keep-legacy: ينسخ ولا يحذف');
console.log('TOTAL '+n+' backfill checks passed');
}catch(e){console.error(e);process.exitCode=1}finally{await env.cleanup()}
