import 'package:cloud_firestore/cloud_firestore.dart';

class RoomJoinRequest {
  const RoomJoinRequest({
    required this.roomId,
    required this.userId,
    required this.displayName,
    required this.handle,
    required this.status,
    this.requestedAt,
    this.respondedAt,
  });

  final String roomId;
  final String userId;
  final String displayName;
  final String handle;
  final RoomJoinRequestStatus status;
  final DateTime? requestedAt;
  final DateTime? respondedAt;

  /// تنتهي صلاحية طلب دق الباب بعد دقيقتين (120 ثانية) إذا لم يتم الرد عليه
  bool get isExpired {
    if (requestedAt == null) return false;
    return DateTime.now().toUtc().difference(requestedAt!).inSeconds >= 120;
  }

  /// هل يمكن للمالك أن يفتح أو يرفض الآن؟
  ///
  /// **الشرطان معاً، لا أحدهما:** `pending` وحدها لا تكفي، لأن طلباً مضت
  /// مهلته يبقى `pending` في الخادم حتى يردّ المالك (والردّ بعده مرفوض في
  /// [FirestoreRoomsRepository.approveJoinRequest] فيرجع صامتاً). فالسؤال
  /// الصحيح عن الطلب هو: «منتظر **وما زال صالحاً**؟».
  bool get isActionable =>
      status == RoomJoinRequestStatus.pending && !isExpired;

  /// طلب انتهى بلا أن يُفتح له الباب: تراجع صاحبه أو مضت مهلته.
  bool get isClosed =>
      status == RoomJoinRequestStatus.cancelled || isExpired;

  factory RoomJoinRequest.fromData({
    required String roomId,
    required String userId,
    required Map<String, dynamic> data,
  }) {
    String s(dynamic v, String fallback) => v is String && v.trim().isNotEmpty ? v.trim() : fallback;
    DateTime? parseDate(dynamic v) {
      if (v is Timestamp) return v.toDate().toUtc();
      if (v is DateTime) return v.toUtc();
      if (v is String) return DateTime.tryParse(v)?.toUtc();
      if (v is int) return DateTime.fromMillisecondsSinceEpoch(v, isUtc: true);
      return null;
    }

    final rawStatus = data['status'] as String?;
    final status = RoomJoinRequestStatus.values.firstWhere((e) => e.name == rawStatus, orElse: () => RoomJoinRequestStatus.pending);

    return RoomJoinRequest(
      roomId: roomId.trim().isNotEmpty ? roomId.trim() : s(data['roomId'], ''),
      userId: userId.trim().isNotEmpty ? userId.trim() : s(data['userId'], ''),
      displayName: s(data['requesterName'] ?? data['displayName'], 'مستخدم'),
      handle: s(data['requesterHandle'] ?? data['handle'], ''),
      status: status,
      requestedAt: parseDate(data['requestedAt']),
      respondedAt: parseDate(data['respondedAt']),
    );
  }

  Map<String, dynamic> toData() => {
        'requesterName': displayName.trim().isEmpty ? 'مستخدم' : displayName.trim(),
        'requesterHandle': handle.trim().toLowerCase(),
        'status': status.name,
        'requestedAt': requestedAt != null ? Timestamp.fromDate(requestedAt!.toUtc()) : FieldValue.serverTimestamp(),
        if (respondedAt != null) 'respondedAt': Timestamp.fromDate(respondedAt!.toUtc()),
      };
}

/// حالات طلب الانضمام.
///
/// **ولماذا `cancelled` حالة مستقلة لا مجرّد حذف الوثيقة:** لأن الغياب لا يحمل
/// سبباً. لو حذفنا الوثيقة عند تراجع الداقّ لظهر للمالك أن الطلب «اختفى»، وهو
/// يقرأ الاختفاء على وجهين متناقضين: انتهاء المهلة (لم يرَ أحد شيئاً) أو
/// تراجع صاحبه (كان على الباب ثم مضى). والفرق يهمّه: الأول لا يقتضي منه
/// فعلاً، والثاني يعني أنه أضاع فرصة فتح الباب على شخص كان ينتظره فعلاً.
///
/// **والحالة تحلّ عطلاً حقيقياً:** كانت مهلة الدقّ دقيقتين، ومن يخرج قبلها
/// يُغلق نافذة الانتظار **محلياً** فقط، فيبقى الطلب `pending` في Firestore حتى
/// تنتهي المهلتان. فيظل المالك يرى «هناك أحد يدق» على بابٍ خالٍ، ويضغط ليفتح
/// فلا يجد أحداً.
enum RoomJoinRequestStatus {
  /// دقّ وينتظر ردّاً. هو الحالة الوحيدة التي تظهر للمالك.
  pending,
  /// فتح المالك الباب.
  accepted,
  /// ردّ المالك بالرفض.
  rejected,
  /// **تراجع الداقّ أو انتهت مهلته قبل أي ردّ.** لا يُفتح بعده شيء، ولا
  /// تظهر الوثيقة في قائمة المالك.
  cancelled,
}
