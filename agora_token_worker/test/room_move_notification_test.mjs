import test from 'node:test';
import assert from 'node:assert/strict';

import { resolveRoomMoveOfferNotification } from '../src/room_move_notification.js';

const base = {
  type: 'roomMoveOffer',
  senderId: 'u1',
  offerDocumentOk: true,
  roomId: 'room_src',
  offerId: 'offer_1',
  initiatorId: 'u1',
  initiatorName: 'أيمن',
  targetRoomId: 'room_goal',
  targetRoomName: 'كرة الهدف',
  targetRoomType: 'goalball',
  expiresAtMs: 2_000_000,
  recipientIds: ['u1', 'u2', 'u3'],
  nowMs: 1_000_000,
};

test('العرض الحيّ يصل إلى كل عضو غير المبادر مرة واحدة', () => {
  const decision = resolveRoomMoveOfferNotification(base);
  assert.equal(decision.allowed, true);
  assert.deepEqual(decision.recipientIds, ['u2', 'u3']);
  assert.equal(decision.idempotencyKey, 'room-move-offer:room_src:offer_1');
  assert.deepEqual(decision.data, {
    type: 'roomMoveOffer',
    roomId: 'room_src',
    offerId: 'offer_1',
    targetRoomId: 'room_goal',
    targetRoomName: 'كرة الهدف',
    targetRoomType: 'goalball',
    initiatorName: 'أيمن',
  });
});

test('المبادر لا يُشعِر نفسه ولو جاء معرّفه في الأعضاء', () => {
  const decision = resolveRoomMoveOfferNotification({
    ...base,
    recipientIds: ['u1'],
  });
  assert.equal(decision.allowed, false);
  assert.equal(decision.reason, 'no_recipients');
});

test('التكرار في قائمة الأعضاء لا يُنتج إشعاراً مزدوجاً', () => {
  const decision = resolveRoomMoveOfferNotification({
    ...base,
    recipientIds: ['u2', 'u2', 'u2'],
  });
  assert.equal(decision.allowed, true);
  assert.deepEqual(decision.recipientIds, ['u2']);
});

test('عضو آخر لا يستطيع انتحال عرض غيره', () => {
  const decision = resolveRoomMoveOfferNotification({
    ...base,
    senderId: 'u3',
    initiatorId: 'u1',
  });
  assert.equal(decision.allowed, false);
  assert.equal(decision.reason, 'sender_not_initiator');
});

test('العرض المنتهي لا يُنبَّه عليه', () => {
  const decision = resolveRoomMoveOfferNotification({
    ...base,
    expiresAtMs: 1_000_000,
  });
  assert.equal(decision.allowed, false);
  assert.equal(decision.reason, 'offer_expired');
});

test('وثيقة غير مقروءة أو غائبة تُرفض', () => {
  const unreadable = resolveRoomMoveOfferNotification({
    ...base,
    offerDocumentOk: false,
  });
  assert.equal(unreadable.allowed, false);
  assert.equal(unreadable.reason, 'offer_unreadable');
});

test('نوع آخر لا يمرّ من هذا القرار', () => {
  const decision = resolveRoomMoveOfferNotification({
    ...base,
    type: 'roomMessage',
  });
  assert.equal(decision.allowed, false);
  assert.equal(decision.reason, 'unsupported_type');
});

test('اسم طويل يُقصّ ولا يكسر الحمولة', () => {
  const decision = resolveRoomMoveOfferNotification({
    ...base,
    initiatorName: 'ا'.repeat(200),
    targetRoomName: 'ب'.repeat(200),
  });
  assert.equal(decision.allowed, true);
  assert.equal(decision.data.initiatorName.length, 100);
  assert.equal(decision.data.targetRoomName.length, 60);
});

test('اسم فارغ يسقط إلى نصّ افتراضي بدل إشعار بلا معنى', () => {
  const decision = resolveRoomMoveOfferNotification({
    ...base,
    initiatorName: '   ',
    targetRoomName: '',
  });
  assert.equal(decision.data.initiatorName, 'مستخدم');
  assert.equal(decision.data.targetRoomName, 'لعبة أخرى');
});

test('معرّف غرفة هدف غائب يُرفض — الإشعار بلا هدف لا يُفتح', () => {
  const decision = resolveRoomMoveOfferNotification({
    ...base,
    targetRoomId: '',
  });
  assert.equal(decision.allowed, false);
  assert.equal(decision.reason, 'invalid_target');
});
