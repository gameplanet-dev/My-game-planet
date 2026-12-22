import test from 'node:test';
import assert from 'node:assert/strict';
import {generateKeyPairSync} from 'node:crypto';
import {createRequire} from 'node:module';
import {openDoorForKnock,configurePasswordRoom,RoomPasswordGuardObject} from '../src/password_rooms.js';
import {RoomPresenceObject,RESTORE_GRACE_MS} from '../src/room_presence.js';
import {voicePolicy,kickVoiceSession,buildVoiceToken,VOICE_TOKEN_TTL_SECONDS} from '../src/voice_policy.js';
import {withRoomTransaction,readFirestoreDocument} from '../src/firestore_admin.js';
const require=createRequire(import.meta.url);
const {AccessToken2}=require('agora-token/src/AccessToken2.js');
const {privateKey}=generateKeyPairSync('rsa',{modulusLength:2048,privateKeyEncoding:{type:'pkcs8',format:'pem'},publicKeyEncoding:{type:'spki',format:'pem'}});
const env={FIREBASE_PROJECT_ID:'demo',FIREBASE_ADMIN_SERVICE_ACCOUNT_JSON:JSON.stringify({client_email:'test@example.com',private_key:privateKey})};
const str=v=>({stringValue:v}),bool=v=>({booleanValue:v});
const documentName=p=>'projects/demo/databases/(default)/documents/'+p;
const fields=()=>({'rooms/R':{ownerId:str('owner'),privacy:str('private'),accessMode:str('knock'),memberCount:{integerValue:'2'},roomLogSeq:{integerValue:'1'},type:str('rockPaperScissors')},'rooms/R/joinRequests/user':{status:str('pending'),requesterName:str('forged'),requestedAt:{timestampValue:new Date().toISOString()}},'users/user':{displayName:str('verified'),handle:str('user')},'rooms/R/members/owner':{userId:str('owner'),displayName:str('owner')},'rooms/R/members/existing':{userId:str('existing'),displayName:str('existing')}});
let realFetch=globalThis.fetch;
function mock({extra={},race=null,failCommit=false}={}){
 const docs=new Map(Object.entries({...fields(),...extra}));let version=0,next=0;const snapshots=new Map();const txReads=new Map();const writes=[];let gameNotices=0,kicks=0;
 globalThis.fetch=async(url,options={})=>{url=String(url);const json=(d,s=200)=>new Response(JSON.stringify(d),{status:s});
  if(url.includes('oauth2.googleapis.com'))return json({access_token:'fake',expires_in:3600});
  if(url.includes('api.agora.io')){kicks++;return json({status:'success',id:1})}
  if(url.includes(':beginTransaction')){const tx='tx'+(++next);snapshots.set(tx,{docs:structuredClone(docs),version});txReads.set(tx,[]);return json({transaction:tx})}
  if(url.includes(':batchGet')){const body=JSON.parse(options.body);const p=body.documents[0].split('/documents/')[1];const snap=snapshots.get(body.transaction);txReads.get(body.transaction)?.push(p);const data=snap?.docs||docs;return json([data.has(p)?{found:{name:documentName(p),fields:structuredClone(data.get(p))}}:{missing:body.documents[0]}])}
  if(url.includes(':rollback'))return json({});
  if(url.includes(':commit')){const body=JSON.parse(options.body);if(failCommit)return json({error:{code:500}},500);if(race){const fn=race;race=null;fn(docs);version++}const snap=snapshots.get(body.transaction);if(snap&&snap.version!==version)return json({error:{status:'ABORTED'}},409);writes.push(body);for(const w of body.writes){if(w.delete)docs.delete(w.delete.split('/documents/')[1]);if(w.update){const p=w.update.name.split('/documents/')[1];if(w.currentDocument?.exists===false&&docs.has(p))return json({error:{}},409);docs.set(p,{...(docs.get(p)||{}),...w.update.fields})}}version++;return json({writeResults:[]})}
  const u=new URL(url);const p=decodeURIComponent(u.pathname.split('/documents/')[1]||'');const tx=u.searchParams.get('transaction');const snap=snapshots.get(tx);if(tx)txReads.get(tx)?.push(p);const data=snap?.docs||docs;
  if(u.searchParams.has('pageSize'))return json({documents:[...data].filter(([k])=>k.startsWith(p+'/')&&k.slice(p.length+1).indexOf('/')<0).map(([k,f])=>({name:documentName(k),fields:f}))});
  return data.has(p)?json({name:documentName(p),fields:structuredClone(data.get(p))}):json({},404);
 };
 return {docs,writes,txReads,get attempts(){return next},get kicks(){return kicks}};
}
const req=()=>({json:async()=>({roomId:'R',userId:'user',password:'local-test'})});
function memory(initial={}){const map=new Map(Object.entries(initial));return {map,get:async k=>structuredClone(map.get(k)),put:async(k,v)=>map.set(k,structuredClone(v)),delete:async k=>{for(const key of Array.isArray(k)?k:[k])map.delete(key)},list:async({prefix})=>new Map([...map].filter(([k])=>k.startsWith(prefix))),setAlarm:async t=>map.set('_alarm',t),deleteAlarm:async()=>map.delete('_alarm')}}
try {
await test('knock uses verified profile and a transaction',async()=>{const m=mock();const r=await openDoorForKnock(req(),env,{uid:'owner'});assert.equal(r.status,200);assert.equal(m.docs.get('rooms/R/members/user').displayName.stringValue,'verified');assert.ok(m.writes[0].transaction);assert.ok([...m.txReads.values()].flat().includes('rooms/R/bannedMembers/user'))});
for(const [name,race] of [['ban',d=>d.set('rooms/R/bannedMembers/user',{bannedAt:{timestampValue:new Date().toISOString()}})],['owner',d=>{d.get('rooms/R').ownerId=str('newowner')}],['password',d=>{d.get('rooms/R').accessMode=str('password')}]]){
 await test('concurrent '+name+' invalidates stale open-door authorization',async()=>{const m=mock({race});const r=await openDoorForKnock(req(),env,{uid:'owner'});assert.notEqual(r.status,200);assert.equal(m.docs.has('rooms/R/members/user'),false);assert.equal(m.attempts,2)});
}
await test('expired knock is denied',async()=>{const m=mock({extra:{'rooms/R/joinRequests/user':{status:str('pending'),requestedAt:{timestampValue:'2026-01-01T00:00:00Z'}}}});assert.equal((await openDoorForKnock(req(),env,{uid:'owner'})).status,409);assert.equal(m.writes.length,0)});
await test('password configure after ownership transfer cannot publish stale policy',async()=>{const staged=[];const m=mock({race:d=>{d.get('rooms/R').ownerId=str('newowner')}});const e={...env,ROOM_PASSWORD_GUARD:{idFromName:x=>x,get:()=>({fetch:async r=>{staged.push(await r.json());return new Response('{}')}})}};const r=await configurePasswordRoom(req(),e,{uid:'owner'});assert.equal(r.status,403);assert.equal(m.docs.get('rooms/R').accessMode.stringValue,'knock');assert.equal(staged.length,1);assert.ok(staged[0].version)});
await test('guard versions coexist until room commits its active version',async()=>{const storage=memory();const guard=new RoomPasswordGuardObject({storage},env);for(const version of ['one','two']){await guard.fetch({json:async()=>({action:'configure',roomId:'R',password:version,version})})}assert.ok(storage.map.has('verifier:one'));assert.ok(storage.map.has('verifier:two'));assert.notEqual(storage.map.get('verifier:one').passwordHash,storage.map.get('verifier:two').passwordHash)});
await test('muted member receives subscriber policy, owner remains publisher',async()=>{mock({extra:{'rooms/R/members/user':{isVoiceMutedByOwner:bool(true)}}});assert.deepEqual(await voicePolicy(env,'R','user'),{allowed:true,canPublish:false});assert.deepEqual(await voicePolicy(env,'R','owner'),{allowed:true,canPublish:true});assert.equal(VOICE_TOKEN_TTL_SECONDS,60)});
await test('decoded subscriber token omits audio privilege, publisher audio only',async()=>{for(const canPublish of [false,true]){const token=new AccessToken2();token.from_string(buildVoiceToken({appId:'a'.repeat(32),certificate:'b'.repeat(32),channelId:'gp_room_R',uid:12,canPublish}));assert.equal(token.expire,60);assert.equal(token.services[1].__privileges[1],60);assert.equal(token.services[1].__privileges[2],canPublish?60:undefined);assert.equal(token.services[1].__privileges[3],undefined);assert.equal(token.services[1].__privileges[4],undefined)}});
await test('ban denies voice even if stale membership remains',async()=>{mock({extra:{'rooms/R/members/user':{},'rooms/R/bannedMembers/user':{}}});assert.deepEqual(await voicePolicy(env,'R','user'),{allowed:false})});
await test('management kick is single user+channel and disabled without credentials',async()=>{const m=mock();assert.equal((await kickVoiceSession(env,'R','user')).enforced,false);assert.equal(m.kicks,0);assert.equal((await kickVoiceSession({...env,AGORA_APP_ID:'app',AGORA_CUSTOMER_ID:'id',AGORA_CUSTOMER_SECRET:'test-only'},'R','user')).enforced,true);assert.equal(m.kicks,1)});
await test('failed eviction retains tracking and retry alarm, no game notice',async()=>{mock({failCommit:true});let notified=0;const storage=memory({roomId:'R',members:{existing:{status:'connectionLost',lastSeenAt:Date.now()-RESTORE_GRACE_MS-100}}});const object=new RoomPresenceObject({storage},env);object.notifyGameServerMemberRemoved=async()=>{notified++};await object.alarm();assert.ok(storage.map.get('members').existing);assert.ok(storage.map.get('_alarm')>Date.now());assert.equal(notified,0)});
await test('successful eviction notifies only after commit',async()=>{const m=mock();let notified=0;const storage=memory({roomId:'R',members:{existing:{status:'connectionLost',lastSeenAt:Date.now()-RESTORE_GRACE_MS-100}}});const object=new RoomPresenceObject({storage},env);object.notifyGameServerMemberRemoved=async()=>{assert.equal(m.docs.has('rooms/R/members/existing'),false);notified++};await object.alarm();assert.equal(notified,1);assert.equal(storage.map.get('members').existing,undefined)});
await test('transaction backend failure is closed, not authorized from stale data',async()=>{globalThis.fetch=async()=>new Response('{}',{status:503});assert.equal((await withRoomTransaction(env,()=>{throw Error('must not execute')})).status,503)});
} finally {globalThis.fetch=realFetch}
