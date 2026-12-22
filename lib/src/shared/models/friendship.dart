import 'app_user.dart';

enum FriendshipStatus {
  pending,
  sent,
  received,
  accepted,
  rejected,
  blocked,
  blockedByOther,
}

class Friendship {
  const Friendship({
    required this.requestId,
    required this.user,
    required this.status,
    required this.createdAt,
  });

  final String requestId;
  final AppUser user;
  final FriendshipStatus status;
  final DateTime createdAt;

  Friendship copyWith({FriendshipStatus? status}) {
    return Friendship(
      requestId: requestId,
      user: user,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  factory Friendship.fromData({
    required String requestId,
    required Map<String, dynamic> data,
    required AppUser user,
    required DateTime createdAt,
  }) {
    final raw = data['status'] as String?;
    final normalized = _statusFrom(raw);
    return Friendship(
      requestId: requestId,
      user: user,
      status: normalized,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toData() {
    String stored;
    switch (status) {
      case FriendshipStatus.pending:
      case FriendshipStatus.sent:
      case FriendshipStatus.received:
        stored = 'pending';
        break;
      case FriendshipStatus.accepted:
        stored = 'accepted';
        break;
      case FriendshipStatus.rejected:
        stored = 'rejected';
        break;
      case FriendshipStatus.blocked:
      case FriendshipStatus.blockedByOther:
        stored = 'blocked';
        break;
    }
    return {
      'status': stored,
      'userId': user.id,
      'createdAt': createdAt.toUtc().toIso8601String(),
    };
  }

  static FriendshipStatus _statusFrom(String? raw) {
    if (raw == null || raw.trim().isEmpty) return FriendshipStatus.pending;
    final t = raw.trim();
    for (final v in FriendshipStatus.values) {
      if (v.name == t) return v;
    }
    if (t == 'received' || t == 'sent') return FriendshipStatus.pending;
    return FriendshipStatus.pending;
  }
}
