// Real Firestore REST transactions against the emulator. Only OAuth is mocked.
import {generateKeyPairSync} from 'node:crypto';
import assert from 'node:assert/strict';
import {openDoorForKnock} from '../../agora_token_worker/src/password_rooms.js';
const {privateKey}=generateKeyPairSync('rsa',{modulusLength:2048,privateKeyEncoding:{type:'pkcs8',format:'pem'},publicKeyEncoding:{type:'spki',format:'pem'}});
const origin='http://127.0.0.1:8088';
const base=origin+'/v1/projects/demo-room-review/databases/(default)/documents';
const realFetch=globalThis.fetch;
const env={FIREBASE_PROJECT_ID:'demo-room-review',FIREBASE_FIRESTORE_BASE_URL:origin,FIREBASE_ADMIN_SERVICE_ACCOUNT_JSON:JSON.stringify({client_email:'test@example.com',private_key:privateKey})};
const str=v=>({stringValue:v});
async function put(path,fields){const r=await realFetch(base+'/'+path,{method:'PATCH',headers:{Authorization:'Bearer owner','Content-Type':'application/json'},body:JSON.stringify({fields})});assert.equal(r.ok,true,await r.text())}
async function seed(){await put('rooms/R',{ownerId:str('owner'),privacy:str('private'),accessMode:str('knock'),memberCount:{integerValue:'1'},roomLogSeq:{integerValue:'1'}});await put('rooms/R/joinRequests/user',{status:str('pending'),requesterName:str('spoof'),requestedAt:{timestampValue:new Date().toISOString()}});await put('users/user',{displayName:str('verified'),handle:str('user')})}
globalThis.fetch=async(url,opts={})=>{
  if(String(url).includes('oauth2.googleapis.com'))return new Response(JSON.stringify({access_token:'owner',expires_in:3600}));
  return realFetch(url,{...opts,signal:AbortSignal.timeout(8000)});
};
const request=()=>({json:async()=>({roomId:'R',userId:'user',password:'test-only'})});
// The emulator's REST GET byte-string query adapter throws BYTE_STRING.
// batchGet has the same transaction semantics and avoids that adapter bug.
try{
await seed();let result=await openDoorForKnock(request(),env,{uid:'owner'});assert.equal(result.status,200,JSON.stringify(result));console.log('PASS real REST transaction opens door');
console.log('TOTAL 1 real REST transaction integration check passed');
}finally{globalThis.fetch=realFetch}
