import 'package:cloud_firestore/cloud_firestore.dart';

class BannedRoomMember {
  const BannedRoomMember({
    required this.userId,
    required this.displayName,
    required this.handle,
    required this.bannedAt,
  });

  final String userId;
  final String displayName;
  final String handle;
  final DateTime bannedAt;

  factory BannedRoomMember.fromData({
    required String userId,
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

    final display = s(data['displayName'], 'مستخدم');
    final safeDisplay = display.length > 100 ? display.substring(0, 100) : display;
    final handleRaw = data['handle'];
    String handle = '';
    if (handleRaw is String) {
      final t = handleRaw.trim().toLowerCase();
      handle = t.length > 100 ? t.substring(0, 100) : t;
    }

    return BannedRoomMember(
      userId: userId.trim().isNotEmpty ? userId.trim() : s(data['userId'], ''),
      displayName: safeDisplay,
      handle: handle,
      bannedAt: parseDate(data['bannedAt']),
    );
  }

  Map<String, dynamic> toData() => {
        'displayName': displayName.trim().isEmpty ? 'مستخدم' : displayName.trim(),
        'handle': handle.trim().toLowerCase(),
        'bannedAt': FieldValue.serverTimestamp(),
      };
}
