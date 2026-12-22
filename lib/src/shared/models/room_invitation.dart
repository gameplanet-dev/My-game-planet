import 'package:cloud_firestore/cloud_firestore.dart';

enum InvitationStatus { pending, accepted, rejected, expired }

class RoomInvitation {
  const RoomInvitation({
    required this.id,
    required this.senderId,
    required this.senderDisplayName,
    required this.recipientId,
    required this.roomId,
    required this.roomName,
    required this.expiresAt,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String senderId;
  final String senderDisplayName;
  final String recipientId;
  final String roomId;
  final String roomName;
  final DateTime expiresAt;
  final InvitationStatus status;
  final DateTime createdAt;

  bool get hasExpired {
    if (status == InvitationStatus.expired) return true;
    return DateTime.now().toUtc().isAfter(expiresAt.toUtc());
  }

  bool hasExpiredAt(DateTime? serverTime) {
    if (status == InvitationStatus.expired) return true;
    final now = (serverTime ?? DateTime.now()).toUtc();
    return now.isAfter(expiresAt.toUtc());
  }

  InvitationStatus get effectiveStatus {
    if (hasExpired && status == InvitationStatus.pending) {
      return InvitationStatus.expired;
    }
    return status;
  }

  InvitationStatus effectiveStatusAt(DateTime? serverTime) {
    if (hasExpiredAt(serverTime) && status == InvitationStatus.pending) {
      return InvitationStatus.expired;
    }
    return status;
  }

  factory RoomInvitation.fromData({
    required String id,
    required Map<String, dynamic> data,
  }) {
    String s(dynamic v, String fallback) => v is String && v.trim().isNotEmpty ? v.trim() : fallback;

    DateTime parseDate(dynamic v, DateTime fallback) {
      if (v is Timestamp) return v.toDate().toUtc();
      if (v is DateTime) return v.toUtc();
      if (v is String) return DateTime.tryParse(v)?.toUtc() ?? fallback;
      if (v is int) return DateTime.fromMillisecondsSinceEpoch(v, isUtc: true);
      return fallback;
    }

    final nowFallback = DateTime.now().toUtc();
    final expires = parseDate(data['expiresAt'], nowFallback.add(const Duration(minutes: 3)));
    final created = parseDate(data['createdAt'] ?? data['createdAtTs'], nowFallback);

    final rawStatus = data['status'] as String?;
    final status = InvitationStatus.values.firstWhere((e) => e.name == rawStatus, orElse: () => InvitationStatus.pending);

    return RoomInvitation(
      id: id.trim().isNotEmpty ? id.trim() : s(data['id'], ''),
      senderId: s(data['senderId'], ''),
      senderDisplayName: s(data['senderDisplayName'], 'مستخدم'),
      recipientId: s(data['recipientId'], ''),
      roomId: s(data['roomId'], ''),
      roomName: s(data['roomName'], 'غرفة'),
      expiresAt: expires,
      status: status,
      createdAt: created,
    );
  }

  Map<String, dynamic> toData() => {
        'senderId': senderId,
        'senderDisplayName': senderDisplayName.trim().isEmpty ? 'مستخدم' : senderDisplayName.trim(),
        'recipientId': recipientId,
        'roomId': roomId,
        'roomName': roomName.trim().isEmpty ? 'غرفة' : roomName.trim(),
        'expiresAt': Timestamp.fromDate(expiresAt.toUtc()),
        'status': status.name,
        'createdAt': Timestamp.fromDate(createdAt.toUtc()),
        'updatedAt': FieldValue.serverTimestamp(),
      };
}
