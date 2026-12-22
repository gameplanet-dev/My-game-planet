import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/notifications/gameplanet_notification_service.dart';
import '../../../core/rooms/room_password_client.dart';
import '../../../shared/models/app_user.dart';
import '../../../shared/models/room.dart';
import '../data/firestore_rooms_repository.dart';

final roomsControllerProvider = NotifierProvider<RoomsController, List<Room>>(
  RoomsController.new,
);

class RoomsController extends Notifier<List<Room>> {
  StreamSubscription<List<Room>>? _roomsSubscription;
  List<Room> _remoteRooms = const [];

  @override
  List<Room> build() {
    final repository = ref.watch(roomsRepositoryProvider);
    _roomsSubscription?.cancel();
    _roomsSubscription = repository.watchRooms().listen(
      (rooms) {
        _remoteRooms = rooms;
        _emit();
      },
      onError: (Object error, StackTrace stackTrace) {
        // Keep last known rooms; do not clear state on transient stream errors.
        // Optionally log error via zone.
      },
    );
    ref.onDispose(() {
      _roomsSubscription?.cancel();
      _roomsSubscription = null;
    });
    return const [];
  }

  Room? byId(String roomId) {
    for (final room in state) {
      if (room.id == roomId) {
        return room;
      }
    }
    return null;
  }

  Future<Room> create({
    required AppUser owner,
    required String name,
    required String topic,
    required RoomPrivacy privacy,
    required bool requiresKnock,
    RoomAccessMode accessMode = RoomAccessMode.knock,
    RoomTableType type = RoomTableType.voiceTable,
    String? moveSourceRoomId,
  }) async {
    final room = Room(
      id: const Uuid().v4(),
      name: name.trim(),
      ownerId: owner.id,
      ownerDisplayName: owner.displayName,
      topic: topic.trim(),
      privacy: privacy,
      requiresKnock: privacy == RoomPrivacy.private && requiresKnock,
      accessMode: accessMode,
      members: [
        RoomMember(
          userId: owner.id,
          displayName: owner.displayName,
          handle: owner.handle,
          role: RoomMemberRole.owner,
          joinedAt: DateTime.now().toUtc(),
        ),
      ],
      createdAt: DateTime.now().toUtc(),
      type: type,
      moveSourceRoomId: moveSourceRoomId,
    );
    final created = await ref.read(roomsRepositoryProvider).create(room);
    // No optimistic insertion: watchRooms stream is source of truth.
    return created;
  }

  Future<Room> createPasswordRoom({
    required AppUser owner,
    required String name,
    required String topic,
    required RoomTableType type,
    required String password,
  }) async {
    final created = await RoomPasswordClient().create(
      owner: owner,
      name: name,
      topic: topic,
      type: type,
      password: password,
    );
    return created;
  }

  Future<void> setRoomPassword({
    required String roomId,
    required String password,
  }) => RoomPasswordClient().configureExistingRoom(
    roomId: roomId,
    password: password,
  );

  /// يلغي حماية كلمة المرور ويعيد الغرفة عامة عبر Worker.
  /// ضروري لأن قواعد Firestore تمنع تغيير accessMode من العميل.
  Future<void> unlockPasswordRoom({required String roomId}) =>
      RoomPasswordClient().unlockPasswordRoom(roomId: roomId);

  Future<RoomJoinResult> join({
    required String roomId,
    required AppUser user,
  }) => ref.read(roomsRepositoryProvider).join(roomId: roomId, user: user);

  Future<RoomJoinResult> joinViaMoveOffer({
    required String sourceRoomId,
    required String targetRoomId,
    required AppUser user,
  }) => ref
      .read(roomsRepositoryProvider)
      .joinViaMoveOffer(
        sourceRoomId: sourceRoomId,
        targetRoomId: targetRoomId,
        user: user,
      );

  Future<void> publishMoveOffer({
    required String sourceRoomId,
    required RoomMoveOffer offer,
  }) async {
    await ref
        .read(roomsRepositoryProvider)
        .publishMoveOffer(sourceRoomId: sourceRoomId, offer: offer);
    // **الإشعار بعد النشر لا قبله:** لو أُرسل أولاً لَوصَل تنبيهٌ إلى عرضٍ لم
    // تُكتب وثيقته، فيفتح الضغط غرفةً بلا نافذة. والنشر أولاً يجعل الإشعار
    // إعلاناً عن حالة قائمة.
    //
    // **وهو ما يغطّي من ليس في شاشة الغرفة:** المستمع في
    // `room_detail_presence` لا يعمل إلا والشاشة مفتوحة، فمن كان في الخلفية
    // أو في شاشة أخرى لم يكن يعلم بالانتقال حتى تنتهي صلاحية العرض.
    //
    // والخطأ مُسكَت عمداً: فشل الإشعار لا يجوز أن يُفشل انتقالاً ناجحاً،
    // فالعرض مكتوب والغرفة قائمة، والمستمع المحلي يبقى يعمل.
    NotificationTriggerClient()
        .trigger(
          type: 'roomMoveOffer',
          parentId: sourceRoomId,
          documentId: offer.id,
        )
        .ignore();
  }

  Future<RoomJoinResult> requestToJoin({
    required String roomId,
    required AppUser user,
  }) => ref
      .read(roomsRepositoryProvider)
      .requestToJoin(roomId: roomId, user: user);

  Future<void> approveJoinRequest({
    required String roomId,
    required String userId,
  }) => ref
      .read(roomsRepositoryProvider)
      .approveJoinRequest(roomId: roomId, userId: userId);

  Future<void> rejectJoinRequest({
    required String roomId,
    required String userId,
  }) => ref
      .read(roomsRepositoryProvider)
      .rejectJoinRequest(roomId: roomId, userId: userId);

  Future<void> leave({required String roomId, required String userId}) =>
      ref.read(roomsRepositoryProvider).leave(roomId: roomId, userId: userId);

  Future<void> deleteRoom({required String roomId}) async {
    await ref.read(roomsRepositoryProvider).deleteRoom(roomId: roomId);
    state = state.where((r) => r.id != roomId).toList();
  }

  /// يُستخدم حين يفشل حذف الغرفة محليًا: يخرج من الغرفة ثم يطلب من الخادم
  /// تنظيفها نهائيًا حتى لا تبقى ظاهرة للناس بلا مالك (غرفة شبح).
  Future<void> leaveIfNotDeleted({
    required String roomId,
    required String userId,
  }) async {
    await ref
        .read(roomsRepositoryProvider)
        .leaveIfNotDeleted(roomId: roomId, userId: userId);
    state = state.where((r) => r.id != roomId).toList();
  }

  Future<void> transferOwnership({
    required String roomId,
    required String newOwnerId,
  }) => ref
      .read(roomsRepositoryProvider)
      .transferOwnership(roomId: roomId, newOwnerId: newOwnerId);

  Future<void> kickMember({required String roomId, required String memberId}) =>
      ref
          .read(roomsRepositoryProvider)
          .kickMember(roomId: roomId, memberId: memberId);

  Future<void> banMember({required String roomId, required String memberId}) =>
      ref
          .read(roomsRepositoryProvider)
          .banMember(roomId: roomId, memberId: memberId);

  Future<void> unbanMember({
    required String roomId,
    required String memberId,
  }) => ref
      .read(roomsRepositoryProvider)
      .unbanMember(roomId: roomId, memberId: memberId);

  Future<void> setMemberListener({
    required String roomId,
    required String memberId,
    required bool enabled,
  }) => ref
      .read(roomsRepositoryProvider)
      .setMemberListener(roomId: roomId, memberId: memberId, enabled: enabled);

  Future<void> setSelfGameListener({
    required String roomId,
    required String userId,
    required bool enabled,
  }) => ref
      .read(roomsRepositoryProvider)
      .setSelfGameListener(roomId: roomId, userId: userId, enabled: enabled);

  Future<void> setMemberVoiceMuted({
    required String roomId,
    required String memberId,
    required bool muted,
  }) => ref
      .read(roomsRepositoryProvider)
      .setMemberVoiceMuted(roomId: roomId, memberId: memberId, muted: muted);

  Future<void> setAllMembersVoiceMuted({
    required String roomId,
    required List<String> memberIds,
    required bool muted,
  }) => ref
      .read(roomsRepositoryProvider)
      .setAllMembersVoiceMuted(
        roomId: roomId,
        memberIds: memberIds,
        muted: muted,
      );

  Future<void> setAllMembersTextBlocked({
    required String roomId,
    required List<String> memberIds,
    required bool blocked,
  }) => ref
      .read(roomsRepositoryProvider)
      .setAllMembersTextBlocked(
        roomId: roomId,
        memberIds: memberIds,
        blocked: blocked,
      );

  Future<void> setMemberTextBlocked({
    required String roomId,
    required String memberId,
    required bool blocked,
  }) => ref
      .read(roomsRepositoryProvider)
      .setMemberTextBlocked(
        roomId: roomId,
        memberId: memberId,
        blocked: blocked,
      );

  Future<void> setMemberVoiceConnectionStatus({
    required String roomId,
    required String memberId,
    required RoomVoiceConnectionStatus status,
  }) => ref
      .read(roomsRepositoryProvider)
      .setMemberVoiceConnectionStatus(
        roomId: roomId,
        memberId: memberId,
        status: status,
      );

  Future<void> updatePrivacy({
    required String roomId,
    required RoomPrivacy privacy,
  }) => ref
      .read(roomsRepositoryProvider)
      .updatePrivacy(roomId: roomId, privacy: privacy);

  Future<void> updateTopic({required String roomId, required String topic}) =>
      ref
          .read(roomsRepositoryProvider)
          .updateTopic(roomId: roomId, topic: topic);

  Future<void> requestPhoneAudioSharing({
    required String roomId,
    required AppUser user,
  }) =>
      ref
          .read(roomsRepositoryProvider)
          .requestPhoneAudioSharing(roomId: roomId, user: user);

  Future<void> grantPhoneAudioSharing({
    required String roomId,
    required String userId,
  }) =>
      ref
          .read(roomsRepositoryProvider)
          .grantPhoneAudioSharing(roomId: roomId, userId: userId);

  Future<void> acceptPhoneAudioSharingRequest({
    required String roomId,
    required String userId,
  }) =>
      ref
          .read(roomsRepositoryProvider)
          .acceptPhoneAudioSharingRequest(roomId: roomId, userId: userId);

  Future<void> rejectPhoneAudioSharingRequest({
    required String roomId,
  }) =>
      ref
          .read(roomsRepositoryProvider)
          .rejectPhoneAudioSharingRequest(roomId: roomId);

  Future<void> revokePhoneAudioSharing({
    required String roomId,
  }) =>
      ref
          .read(roomsRepositoryProvider)
          .revokePhoneAudioSharing(roomId: roomId);

  Future<void> grantGameManagement({
    required String roomId,
    required String userId,
    String userDisplayName = '',
  }) =>
      ref
          .read(roomsRepositoryProvider)
          .grantGameManagement(
            roomId: roomId,
            userId: userId,
            userDisplayName: userDisplayName,
          );

  Future<void> revokeGameManagement({
    required String roomId,
    String userId = '',
    String userDisplayName = '',
  }) =>
      ref
          .read(roomsRepositoryProvider)
          .revokeGameManagement(
            roomId: roomId,
            userId: userId,
            userDisplayName: userDisplayName,
          );

  void _emit() {
    state = List.unmodifiable(_remoteRooms);
  }
}
