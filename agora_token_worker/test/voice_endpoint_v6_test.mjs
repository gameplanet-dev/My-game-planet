import assert from 'node:assert/strict';
import {generateKeyPairSync} from 'node:crypto';
import {createRequire} from 'node:module';
import worker from '../src/index.js';
const require=createRequire(import.meta.url);const {AccessToken2}=require('agora-token/src/AccessToken2.js');
const {privateKey}=generateKeyPairSync('rsa',{modulusLength:2048,privateKeyEncoding:{type:'pkcs8',format:'pem'},publicKeyEncoding:{type:'spki',format:'pem'}});
const env={AGORA_APP_ID:'a'.repeat(32),AGORA_APP_CERTIFICATE:'b'.repeat(32),AGORA_COHOST_AUTH_ENABLED:'true',FIREBASE_PROJECT_ID:'demo',FIREBASE_WEB_API_KEY:'test',FIREBASE_ADMIN_SERVICE_ACCOUNT_JSON:JSON.stringify({client_email:'test@example.com',private_key:privateKey})};
let muted=true,banned=false,member=true;const realFetch=globalThis.fetch;
globalThis.fetch=async(url,o={})=>{url=String(url);let data={},status=200;if(url.includes('accounts:lookup'))data={users:[{localId:'user',email:'user@example.test'}]};else if(url.includes('oauth2.googleapis.com'))data={access_token:'fake',expires_in:3600};else if(url.endsWith('/rooms/R/members/user')&&member)data={fields:{userId:{stringValue:'user'},isVoiceMutedByOwner:{booleanValue:muted}}};else if(url.endsWith('/rooms/R'))data={fields:{ownerId:{stringValue:'owner'}}};else if(url.endsWith('/rooms/R/bannedMembers/user')&&banned)data={fields:{}};else status=404;return new Response(JSON.stringify(data),{status})};
const req=()=>new Request('https://unit.test/v1/agora/token',{method:'POST',headers:{Authorization:'Bearer test-only'},body:JSON.stringify({roomId:'R',userId:'owner'})});
try {
let r=await worker.fetch(req(),{...env,AGORA_COHOST_AUTH_ENABLED:undefined});assert.equal(r.status,200);console.log('PASS unset cohost configuration keeps voice available');
for(muted of [true,false]){r=await worker.fetch(req(),env);assert.equal(r.status,200);const d=await r.json();const t=new AccessToken2();t.from_string(d.token);assert.equal(t.expire,60);assert.equal(t.services[1].__privileges[1],60);assert.equal(t.services[1].__privileges[2],muted?undefined:60);assert.equal(d.canPublish,!muted);console.log('PASS real token endpoint '+(muted?'muted subscriber':'unmuted publisher'))}
banned=true;r=await worker.fetch(req(),env);assert.equal(r.status,403);console.log('PASS banned member refused despite stale membership');
banned=false;member=false;r=await worker.fetch(req(),env);assert.equal(r.status,403);console.log('PASS removed member refused');
console.log('TOTAL 5 endpoint checks passed');
}finally{globalThis.fetch=realFetch}
