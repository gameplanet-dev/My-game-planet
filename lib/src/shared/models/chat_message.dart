import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessage {
  const ChatMessage({
    required this.id,
    required this.roomId,
    required this.senderId,
    required this.senderDisplayName,
    required this.body,
    required this.sentAt,
  });

  final String id;
  final String roomId;
  final String senderId;
  final String senderDisplayName;
  final String body;
  final DateTime sentAt;

  factory ChatMessage.fromData({
    required String id,
    required String roomId,
    required Map<String, dynamic> data,
  }) {
    String s(dynamic v, String fallback) => v is String && v.trim().isNotEmpty ? v.trim() : fallback;

    DateTime parseDate(dynamic v) {
      if (v is Timestamp) return v.toDate().toUtc();
      if (v is DateTime) return v.toUtc();
      if (v is String) return DateTime.tryParse(v)?.toUtc() ?? DateTime.now().toUtc();
      if (v is int) return DateTime.fromMillisecondsSinceEpoch(v, isUtc: true);
      return DateTime.now().toUtc();
    }

    final rawBody = data['body'];
    String body = '';
    if (rawBody is String) {
      final t = rawBody.trim();
      body = t.length > 300 ? t.substring(0, 300) : t;
    }

    return ChatMessage(
      id: id.trim().isNotEmpty ? id.trim() : s(data['id'], ''),
      roomId: roomId.trim().isNotEmpty ? roomId.trim() : s(data['roomId'], ''),
      senderId: s(data['senderId'], ''),
      senderDisplayName: s(data['senderDisplayName'], 'مستخدم'),
      body: body,
      sentAt: parseDate(data['createdAt'] ?? data['sentAt']),
    );
  }

  Map<String, dynamic> toData() {
    final safeBody = body.trim();
    if (safeBody.isEmpty) throw StateError('نص الرسالة لا يمكن أن يكون فارغاً.');
    if (safeBody.length > 300) throw StateError('الرسالة يجب ألا تتجاوز 300 حرف.');
    return {
      'senderId': senderId,
      'senderDisplayName': senderDisplayName.trim().isEmpty ? 'مستخدم' : senderDisplayName.trim(),
      'body': safeBody.length > 300 ? safeBody.substring(0, 300) : safeBody,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }
}
