import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../../shared/models/app_user.dart';
import '../notifications/gameplanet_notification_service.dart';
import 'private_call_models.dart';

/// مستودع إشارات المكالمات الصوتية الخاصة على Firestore.
///
/// يعتمد مبدأ Zero Idle Reads: لا ينشئ أي مستمع دائم أثناء الخمول، ويحصر
/// تبادل WebRTC SDP + ICE في وثيقة واحدة `voiceCalls/{callId}` (بكتابتين
/// فقط طوال المكالمة عند استخدام Non-Trickle ICE)، مع إشعار الطرف الآخر عبر FCM.
class PrivateCallRepository {
  PrivateCallRepository({
    FirebaseFirestore? firestore,
    NotificationTriggerClient? notificationTrigger,
  }) : _firestore = firestore ?? FirebaseFirestore.instance,
       _notificationTrigger =
           notificationTrigger ?? NotificationTriggerClient();

  final FirebaseFirestore _firestore;
  final NotificationTriggerClient _notificationTrigger;

  CollectionReference<Map<String, dynamic>> get _calls =>
      _firestore.collection('voiceCalls');

  String allocateCallId() => _calls.doc().id;

  Future<PrivateCallRecord?> getCall(String callId) async {
    final doc = await _calls.doc(callId).get();
    if (!doc.exists) return null;
    return PrivateCallRecord.fromFirestore(doc);
  }

  Stream<PrivateCallRecord?> watchCall(String callId) => _calls
      .doc(callId)
      .snapshots()
      .map((doc) => doc.exists ? PrivateCallRecord.fromFirestore(doc) : null);

  Future<void> createCallOffer({
    required String callId,
    required AppUser caller,
    required AppUser callee,
    required String offerSdp,
  }) async {
    final expiresAt = DateTime.now().toUtc().add(const Duration(minutes: 2));
    await _calls.doc(callId).set({
      'callerId': caller.id,
      'calleeId': callee.id,
      'callerDisplayName': caller.displayName.trim().isEmpty
          ? 'مستخدم'
          : caller.displayName.trim(),
      'calleeDisplayName': callee.displayName.trim().isEmpty
          ? 'مستخدم'
          : callee.displayName.trim(),
      'status': PrivateCallStatus.ringing.name,
      'offerSdp': offerSdp,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'expiresAt': Timestamp.fromDate(expiresAt),
    });

    unawaited(
      _notificationTrigger.trigger(
        type: 'incomingCall',
        parentId: 'voiceCalls',
        documentId: callId,
      ),
    );
  }

  Future<void> acceptCall({
    required String callId,
    required String answerSdp,
  }) async {
    await _calls.doc(callId).update({
      'status': PrivateCallStatus.accepted.name,
      'answerSdp': answerSdp,
      'answeredAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateTerminalStatus({
    required String callId,
    required PrivateCallStatus status,
    String? endReason,
    bool notifyPeer = false,
  }) async {
    final data = <String, dynamic>{
      'status': status.name,
      'endedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
    if (endReason != null && endReason.trim().isNotEmpty) {
      data['endReason'] = endReason.trim();
    }
    await _calls.doc(callId).update(data);
    if (notifyPeer) {
      unawaited(
        _notificationTrigger.trigger(
          type: 'callCanceled',
          parentId: 'voiceCalls',
          documentId: callId,
        ),
      );
    }
  }
}
