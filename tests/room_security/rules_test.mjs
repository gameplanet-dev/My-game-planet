import fs from 'node:fs';
import assert from 'node:assert/strict';
import {initializeTestEnvironment,assertSucceeds,assertFails} from '@firebase/rules-unit-testing';
import {doc,setDoc,updateDoc,deleteDoc,getDoc,getDocs,collection,Timestamp,serverTimestamp,writeBatch} from 'firebase/firestore';
const env=await initializeTestEnvironment({projectId:'demo-room-review',firestore:{host:'127.0.0.1',port:8088,rules:fs.readFileSync('../../firestore.rules','utf8')}});
const member=(uid,role='member')=>({userId:uid,displayName:uid,handle:uid,role,isBot:false,isVoiceMutedByOwner:false,isTextBlocked:false,isGameListener:false,isGameListenerForcedByOwner:false,voiceConnectionStatus:'disconnected',roomConnectionStatus:'connected',joinedAt:Timestamp.now()});
const room=(mode='public')=>({ownerId:'owner',ownerDisplayName:'owner',name:'Room',topic:'Test',privacy:mode==='public'?'public':'private',requiresKnock:mode==='knock',accessMode:mode==='password'?'password':'knock',memberCount:2,roomLogSeq:1,muteAllMembers:false,blockAllText:false,forcedSpectatorIds:[]});
// v7 rooms are born with the moderation state doc; legacy rooms (pre-v7) lack it.
const stateDoc=()=>({forcedSpectatorIds:[],updatedAt:Timestamp.now()});
const event=(id,type,memberId,memberDisplayName='')=>({id,type,memberId,memberDisplayName,details:{}});
const owner=env.authenticatedContext('owner').firestore(),user=env.authenticatedContext('user').firestore(),outsider=env.authenticatedContext('outsider').firestore();
async function seed(mode='public',extra={},withState=true){await env.clearFirestore();await env.withSecurityRulesDisabled(async c=>{const b=writeBatch(c.firestore());const docs={'rooms/R':room(mode),'rooms/R/members/owner':member('owner','owner'),'rooms/R/members/user':member('user'),'users/owner':{displayName:'owner',handle:'owner',roomJoinPrivacy:'everyone'},'users/user':{displayName:'user',handle:'user'},'users/outsider':{displayName:'outsider',handle:'outsider'}};if(withState)docs['rooms/R/state/moderation']=stateDoc();Object.assign(docs,extra);for(const [p,d] of Object.entries(docs))b.set(doc(c.firestore(),p),d);await b.commit()})}
let n=0;async function check(name,fn){await fn();n++;console.log('PASS '+name)}
try{
for(const mode of ['public','knock','password']){
 await seed(mode);
 await check(mode+' owner rename',()=>assertSucceeds(updateDoc(doc(owner,'rooms/R'),{name:'New'})));
 await check(mode+' owner mute all',()=>assertSucceeds(updateDoc(doc(owner,'rooms/R'),{muteAllMembers:true})));
 await check(mode+' owner starts game',()=>assertSucceeds(updateDoc(doc(owner,'rooms/R'),{isGameActive:true})));
 await check(mode+' normal member cannot take ownership',()=>assertFails(updateDoc(doc(user,'rooms/R'),{ownerId:'user',ownerDisplayName:'user'})));
 // F6: moderation fields moved to state/moderation in v7.
 await check(mode+' owner cannot write moderation fields on room doc',()=>assertFails(updateDoc(doc(owner,'rooms/R'),{lastModerationEvent:event('x','memberKicked','user','user')})));
 await check(mode+' owner cannot write forcedSpectatorIds on room doc',()=>assertFails(updateDoc(doc(owner,'rooms/R'),{forcedSpectatorIds:['user']})));
 await check(mode+' owner transfer',()=>assertSucceeds((async()=>{let b=writeBatch(owner);b.update(doc(owner,'rooms/R/members/user'),{role:'owner'});b.update(doc(owner,'rooms/R/members/owner'),{role:'member'});b.update(doc(owner,'rooms/R'),{ownerId:'user',ownerDisplayName:'user',muteAllMembers:false,blockAllText:false});b.set(doc(owner,'rooms/R/state/moderation'),{forcedSpectatorIds:[],lastModerationEvent:event('transfer','ownershipTransferred','user','user'),updatedAt:serverTimestamp()},{merge:true});await b.commit()})()));
 await check(mode+' previous owner cannot rename',()=>assertFails(updateDoc(doc(owner,'rooms/R'),{name:'Stale owner'})));
 await check(mode+' old owner can leave after transfer',()=>assertSucceeds((async()=>{const b=writeBatch(owner);b.delete(doc(owner,'rooms/R/members/owner'));b.update(doc(owner,'rooms/R'),{memberCount:1,updatedAt:serverTimestamp()});await b.commit()})()));
 await seed(mode);
 await check(mode+' owner ban removes member atomically',()=>assertSucceeds((async()=>{let b=writeBatch(owner);b.set(doc(owner,'rooms/R/bannedMembers/user'),{displayName:'user',handle:'user',bannedAt:serverTimestamp()});b.delete(doc(owner,'rooms/R/members/user'));b.update(doc(owner,'rooms/R'),{memberCount:1});b.set(doc(owner,'rooms/R/state/moderation'),{lastModerationEvent:event('ban','memberBanned','user','user'),updatedAt:serverTimestamp()},{merge:true});await b.commit()})()));
}
// F6: state doc visibility — members only.
await seed();
await check('member can read moderation state',()=>assertSucceeds(getDoc(doc(user,'rooms/R/state/moderation'))));
await check('outsider cannot read moderation state',()=>assertFails(getDoc(doc(outsider,'rooms/R/state/moderation'))));
await check('outsider cannot list state collection',()=>assertFails(getDocs(collection(outsider,'rooms/R/state'))));
// F6: owner moderation actions on the state doc.
await seed();
await check('owner forces spectator via state doc',()=>assertSucceeds(updateDoc(doc(owner,'rooms/R/state/moderation'),{forcedSpectatorIds:['user'],lastModerationEvent:event('spec','spectatorEnabled','user','user'),updatedAt:serverTimestamp()})));
await check('member cannot write state doc',()=>assertFails(updateDoc(doc(user,'rooms/R/state/moderation'),{forcedSpectatorIds:[],updatedAt:serverTimestamp()})));
// F6: game manager gets spectator-only writes on the state doc.
await seed('public',{'rooms/R':{...room(),gameManagerId:'user'}});
await check('game manager forces spectator',()=>assertSucceeds(updateDoc(doc(user,'rooms/R/state/moderation'),{forcedSpectatorIds:['outsider'],lastModerationEvent:event('spec2','spectatorEnabled','outsider','outsider'),updatedAt:serverTimestamp()})));
await check('game manager cannot target owner as spectator',()=>assertFails(updateDoc(doc(user,'rooms/R/state/moderation'),{forcedSpectatorIds:['owner'],lastModerationEvent:event('spec3','spectatorEnabled','owner','owner'),updatedAt:serverTimestamp()})));
await check('game manager cannot announce a kick',()=>assertFails(updateDoc(doc(user,'rooms/R/state/moderation'),{lastModerationEvent:event('kick','memberKicked','outsider','outsider'),updatedAt:serverTimestamp()})));
// F13: room create caps.
await check('create room with 61-char name rejected',()=>assertFails(setDoc(doc(owner,'rooms/C1'),{...room(),name:'x'.repeat(61)})));
await check('create room with 31-char topic rejected',()=>assertFails(setDoc(doc(owner,'rooms/C1'),{...room(),topic:'x'.repeat(31)})));
await check('create room within caps',()=>assertSucceeds(setDoc(doc(owner,'rooms/C1'),{...room(),name:'x'.repeat(60),topic:'x'.repeat(30),memberCount:1})));
await seed('password');
await check('password owner switches to private knock',()=>assertSucceeds(updateDoc(doc(owner,'rooms/R'),{accessMode:'knock',requiresKnock:true})));
await seed();
await check('public valid join',()=>assertSucceeds(setDoc(doc(outsider,'rooms/R/members/outsider'),{...member('outsider'),joinedAt:serverTimestamp()})));
await seed();
await check('public cannot self assign owner role',()=>assertFails(setDoc(doc(outsider,'rooms/R/members/outsider'),{...member('outsider','owner'),joinedAt:serverTimestamp()})));
await check('public cannot spoof display identity',()=>assertFails(setDoc(doc(outsider,'rooms/R/members/outsider'),{...member('outsider'),displayName:'owner',joinedAt:serverTimestamp()})));
// F6: join enforcement reads the v7 state doc first.
await seed('public',{'rooms/R/state/moderation':{forcedSpectatorIds:['outsider'],updatedAt:Timestamp.now()}});
await check('v7 state doc forces spectator flags at join',()=>assertFails(setDoc(doc(outsider,'rooms/R/members/outsider'),{...member('outsider'),joinedAt:serverTimestamp()})));
await check('v7 state doc restricted join succeeds',()=>assertSucceeds(setDoc(doc(outsider,'rooms/R/members/outsider'),{...member('outsider'),joinedAt:serverTimestamp(),isGameListener:true,isGameListenerForcedByOwner:true})));
// F6 legacy: room-doc list still enforced when no state doc exists.
await seed('public',{'rooms/R/moderationStates/outsider':{ownerId:'owner',isVoiceMutedByOwner:true,isTextBlocked:true,updatedAt:Timestamp.now()},'rooms/R':{...room(),forcedSpectatorIds:['outsider']}},false);
await check('legacy room-doc list still enforced at join',()=>assertFails(setDoc(doc(outsider,'rooms/R/members/outsider'),{...member('outsider'),joinedAt:serverTimestamp()})));
await check('legacy restricted join succeeds',()=>assertSucceeds(setDoc(doc(outsider,'rooms/R/members/outsider'),{...member('outsider'),joinedAt:serverTimestamp(),isVoiceMutedByOwner:true,isTextBlocked:true,isGameListener:true,isGameListenerForcedByOwner:true})));
await check('restricted cannot chat',()=>assertFails(setDoc(doc(outsider,'rooms/R/messages/x'),{senderId:'outsider',senderDisplayName:'outsider',body:'test',createdAt:serverTimestamp()})));
await check('member cannot delete own moderation state',()=>assertFails(deleteDoc(doc(outsider,'rooms/R/moderationStates/outsider'))));
await check('normal leave preserves moderation state',()=>assertSucceeds((async()=>{const b=writeBatch(outsider);b.delete(doc(outsider,'rooms/R/members/outsider'));b.update(doc(outsider,'rooms/R'),{memberCount:1,updatedAt:serverTimestamp()});await b.commit()})()));
await check('restriction remains after leaving',async()=>{assert.equal((await getDoc(doc(outsider,'rooms/R/moderationStates/outsider'))).data().isTextBlocked,true)});
// F7: senderDisplayName pinned to the member doc.
await seed();
await check('member cannot spoof message sender name',()=>assertFails(setDoc(doc(user,'rooms/R/messages/m1'),{senderId:'user',senderDisplayName:'owner',body:'hi',createdAt:serverTimestamp()})));
await check('member cannot backdate message',()=>assertFails(setDoc(doc(user,'rooms/R/messages/m1'),{senderId:'user',senderDisplayName:'user',body:'hi',createdAt:Timestamp.fromMillis(Date.now()-60000)})));
await check('member message with pinned name succeeds',()=>assertSucceeds(setDoc(doc(user,'rooms/R/messages/m1'),{senderId:'user',senderDisplayName:'user',body:'hi',createdAt:serverTimestamp()})));
// Knock flow on the state doc.
await seed('knock');
const knock=()=>({requesterName:'outsider',requesterHandle:'outsider',requestedAt:serverTimestamp(),status:'pending'});
await check('knock cannot spoof profile',()=>assertFails(setDoc(doc(outsider,'rooms/R/joinRequests/outsider'),{...knock(),requesterName:'owner'})));
await check('knock cannot self approve',()=>assertFails(setDoc(doc(outsider,'rooms/R/joinRequests/outsider'),{...knock(),status:'accepted'})));
await check('knock cannot broadcast without request',()=>assertFails(updateDoc(doc(outsider,'rooms/R/state/moderation'),{lastModerationEvent:event('fake','joinRequestKnocked','outsider','outsider'),updatedAt:serverTimestamp()})));
await check('real atomic knock and broadcast',()=>assertSucceeds((async()=>{const b=writeBatch(outsider);b.set(doc(outsider,'rooms/R/joinRequests/outsider'),knock());b.update(doc(outsider,'rooms/R/state/moderation'),{lastModerationEvent:event('real','joinRequestKnocked','outsider','outsider'),updatedAt:serverTimestamp()});await b.commit()})()));
await check('knock immediate repeat rejected',()=>assertFails(setDoc(doc(outsider,'rooms/R/joinRequests/outsider'),knock())));
await check('withdraw own knock and broadcast',()=>assertSucceeds((async()=>{const b=writeBatch(outsider);b.update(doc(outsider,'rooms/R/joinRequests/outsider'),{status:'cancelled',respondedAt:serverTimestamp()});b.update(doc(outsider,'rooms/R/state/moderation'),{lastModerationEvent:event('withdraw','joinRequestWithdrawn','outsider',''),updatedAt:serverTimestamp()});await b.commit()})()));
await check('non-owner list remains private',()=>assertFails(getDocs(collection(user,'rooms/R/joinRequests'))));
// Knock on a legacy room whose owner never wrote the state doc: the knocker creates it.
await seed('knock',{},false);
await check('knock creates state doc on legacy room',()=>assertSucceeds((async()=>{const b=writeBatch(outsider);b.set(doc(outsider,'rooms/R/joinRequests/outsider'),knock());b.set(doc(outsider,'rooms/R/state/moderation'),{lastModerationEvent:event('legacy','joinRequestKnocked','outsider','outsider'),updatedAt:serverTimestamp()},{merge:true});await b.commit()})()));
await check('withdraw on the created state doc',()=>assertSucceeds((async()=>{const b=writeBatch(outsider);b.update(doc(outsider,'rooms/R/joinRequests/outsider'),{status:'cancelled',respondedAt:serverTimestamp()});b.update(doc(outsider,'rooms/R/state/moderation'),{lastModerationEvent:event('withdraw2','joinRequestWithdrawn','outsider',''),updatedAt:serverTimestamp()});await b.commit()})()));
// F1: invitations are owner-only, with skew tolerance for client clock drift.
await seed('public',{'users/owner/friends/f1':{since:Timestamp.now()},'users/user/friends/f1':{since:Timestamp.now()}});
const invite=(sender,offsetMs=120000)=>({senderId:sender,recipientId:'f1',roomId:'R',status:'pending',expiresAt:Timestamp.fromMillis(Date.now()+offsetMs)});
await check('member cannot send room invitation',()=>assertFails(setDoc(doc(user,'invitations/inv1'),invite('user'))));
await check('owner can send room invitation',()=>assertSucceeds(setDoc(doc(owner,'invitations/inv1'),invite('owner'))));
await check('owner invitation tolerates slight client clock skew (+4m)',()=>assertSucceeds(setDoc(doc(owner,'invitations/inv2'),invite('owner',240000))));
await check('owner invitation rejects excessive future expiry (+60m)',()=>assertFails(setDoc(doc(owner,'invitations/inv3'),invite('owner',3600000))));
// F2: conversation id must derive from its participants.
await check('conversation with mismatched id rejected',()=>assertFails(setDoc(doc(user,'conversations/user__outsider'),{participants:['user','outsider']})));
await check('conversation with derived id succeeds',()=>assertSucceeds(setDoc(doc(user,'conversations/outsider__user'),{participants:['user','outsider']})));
await check('injection into a third-party conversation rejected',()=>assertFails(setDoc(doc(user,'conversations/owner__outsider/messages/x'),{senderId:'user',recipientId:'owner',body:'injected',createdAt:serverTimestamp()})));
await check('own conversation message succeeds',()=>assertSucceeds(setDoc(doc(user,'conversations/outsider__user/messages/m1'),{senderId:'user',recipientId:'outsider',body:'hi',createdAt:serverTimestamp()})));
// F8: read receipts are written by the recipient only.
await check('sender cannot mark own message read',()=>assertFails(updateDoc(doc(user,'conversations/outsider__user/messages/m1'),{isRead:true,readAt:serverTimestamp()})));
await check('recipient marks message read',()=>assertSucceeds(updateDoc(doc(outsider,'conversations/outsider__user/messages/m1'),{isRead:true,readAt:serverTimestamp()})));
// Bans and the full join transaction.
await seed('public',{'rooms/R/bannedMembers/outsider':{displayName:'outsider',handle:'outsider',bannedAt:Timestamp.now()}});
await check('banned cannot join',()=>assertFails(setDoc(doc(outsider,'rooms/R/members/outsider'),{...member('outsider'),joinedAt:serverTimestamp()})));
await seed();
await check('full public join transaction with count and log',()=>assertSucceeds((async()=>{const b=writeBatch(outsider);b.set(doc(outsider,'rooms/R/members/outsider'),{...member('outsider'),joinedAt:serverTimestamp()});b.update(doc(outsider,'rooms/R'),{memberCount:3,roomLogSeq:2,updatedAt:serverTimestamp()});b.set(doc(outsider,'rooms/R/roomLog/joined'),{seq:2,type:'memberJoined',actorId:'outsider',actorName:'outsider',targetId:'',targetName:'',occurredAt:Timestamp.now(),details:{}});await b.commit()})()));
console.log(`TOTAL ${n} passed`);
}finally{await env.cleanup()}
