import test from 'node:test';
import assert from 'node:assert/strict';

import { resolveVoiceCallNotification } from '../src/voice_call_notification.js';

test('incomingCall allows caller when call status is ringing', () => {
  const decision = resolveVoiceCallNotification({
    type: 'incomingCall',
    senderId: 'caller_1',
    callDocumentOk: true,
    callerId: 'caller_1',
    calleeId: 'callee_2',
    callerDisplayName: 'أسامة',
    status: 'ringing',
    updatedAt: '2026-12-01T18:00:00Z',
    documentId: 'call_abc_123',
  });
  assert.equal(decision.allowed, true);
  assert.equal(decision.recipientId, 'callee_2');
  assert.equal(decision.dataOnly, true);
  assert.equal(decision.idempotencyKey, 'voice-call:ring:call_abc_123');
  assert.deepEqual(decision.data, {
    type: 'incoming_call',
    callId: 'call_abc_123',
    callerId: 'caller_1',
    callerDisplayName: 'أسامة',
  });
});

test('incomingCall rejects spoofing when senderId is not callerId', () => {
  const decision = resolveVoiceCallNotification({
    type: 'incomingCall',
    senderId: 'attacker_9',
    callDocumentOk: true,
    callerId: 'caller_1',
    calleeId: 'callee_2',
    callerDisplayName: 'Attacker',
    status: 'ringing',
    updatedAt: '2026-12-01T18:00:00Z',
    documentId: 'call_abc_123',
  });
  assert.equal(decision.allowed, false);
  assert.equal(decision.reason, 'sender_not_caller');
});

test('incomingCall rejects non-ringing call', () => {
  const decision = resolveVoiceCallNotification({
    type: 'incomingCall',
    senderId: 'caller_1',
    callDocumentOk: true,
    callerId: 'caller_1',
    calleeId: 'callee_2',
    callerDisplayName: 'Caller',
    status: 'canceled',
    updatedAt: '2026-12-01T18:00:00Z',
    documentId: 'call_abc_123',
  });
  assert.equal(decision.allowed, false);
  assert.equal(decision.reason, 'call_not_ringing');
});

test('incomingCall rejects invalid documentId path traversal', () => {
  const decision = resolveVoiceCallNotification({
    type: 'incomingCall',
    senderId: 'caller_1',
    callDocumentOk: true,
    callerId: 'caller_1',
    calleeId: 'callee_2',
    callerDisplayName: 'Caller',
    status: 'ringing',
    updatedAt: '2026-12-01T18:00:00Z',
    documentId: '../users/victim',
  });
  assert.equal(decision.allowed, false);
  assert.equal(decision.reason, 'invalid_call_id');
});

test('callCanceled notifies callee when caller cancels', () => {
  const decision = resolveVoiceCallNotification({
    type: 'callCanceled',
    senderId: 'caller_1',
    callDocumentOk: true,
    callerId: 'caller_1',
    calleeId: 'callee_2',
    callerDisplayName: 'Caller',
    status: 'canceled',
    updatedAt: '2026-12-01T18:00:10Z',
    documentId: 'call_abc_123',
  });
  assert.equal(decision.allowed, true);
  assert.equal(decision.recipientId, 'callee_2');
  assert.equal(decision.dataOnly, true);
  assert.equal(decision.data.type, 'call_canceled');
  assert.equal(decision.data.callId, 'call_abc_123');
  assert.equal(decision.data.status, 'canceled');
});

test('callCanceled notifies caller when callee rejects', () => {
  const decision = resolveVoiceCallNotification({
    type: 'callCanceled',
    senderId: 'callee_2',
    callDocumentOk: true,
    callerId: 'caller_1',
    calleeId: 'callee_2',
    callerDisplayName: 'Caller',
    status: 'rejected',
    updatedAt: '2026-12-01T18:00:12Z',
    documentId: 'call_abc_123',
  });
  assert.equal(decision.allowed, true);
  assert.equal(decision.recipientId, 'caller_1');
  assert.equal(decision.dataOnly, true);
  assert.equal(decision.data.status, 'rejected');
});

test('callCanceled rejects non-participant and non-terminal statuses', () => {
  const nonParticipant = resolveVoiceCallNotification({
    type: 'callCanceled',
    senderId: 'outsider',
    callDocumentOk: true,
    callerId: 'caller_1',
    calleeId: 'callee_2',
    status: 'ended',
    documentId: 'call_abc_123',
  });
  assert.equal(nonParticipant.allowed, false);
  assert.equal(nonParticipant.reason, 'sender_not_participant');

  const ringing = resolveVoiceCallNotification({
    type: 'callCanceled',
    senderId: 'caller_1',
    callDocumentOk: true,
    callerId: 'caller_1',
    calleeId: 'callee_2',
    status: 'ringing',
    documentId: 'call_abc_123',
  });
  assert.equal(ringing.allowed, false);
  assert.equal(ringing.reason, 'call_not_terminal');
});
