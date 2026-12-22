part of 'firestore_rooms_repository.dart';

class InMemoryRoomsRepository implements RoomsRepository {
  final _rooms = <Room>[];
  final _bannedMemberIdsByRoom = <String, Set<String>>{};
  final _bannedMembersByRoom = <String, Map<String, BannedRoomMember>>{};
  final _moderationStatesByRoom = <String, Map<String, Map<String, bool>>>{};
  final _joinRequests = <String, Map<String, RoomJoinRequest>>{};
  final _roomChanges = StreamController<List<Room>>.broadcast();
  final _messages = <String, List<ChatMessage>>{};
  final _messageChanges = <String, StreamController<List<ChatMessage>>>{};
  final _joinRequestChanges =
      <String, StreamController<List<RoomJoinRequest>>>{};
  final _bannedMemberChanges =
      <String, StreamController<List<BannedRoomMember>>>{};
  final _roomLog = <String, List<RoomLogEvent>>{};
  final _roomLogChanges =
      <String, StreamController<List<RoomLogEvent>>>{};
  final _roomLogSeqByRoom = <String, int>{};
  final _moveOffers = <String, List<RoomMoveOffer>>{};
  final _moveOfferChanges =
      <String, StreamController<List<RoomMoveOffer>>>{};

  @override
  Stream<List<Room>> watchRooms() async* {
    yield List.unmodifiable(_rooms);
    yield* _roomChanges.stream;
  }

  @override
  Stream<Room?> watchRoom(String roomId) {
    return watchRooms().map((rooms) {
      for (final room in rooms) {
        if (room.id == roomId) {
          return room;
        }
      }
      return null;
    });
  }

  /// قراءة واحدة: تقرأ الحالة الحالية في الذاكرة بلا اشتراك.
  /// مطابقة لسلوك قراءة Firestore لمرة واحدة، فلا يتصرّف الاختبار ولا
  /// الوضع بلا Firebase تصرّفاً مختلفاً عن الإنتاج.
  @override
  Future<Room?> getRoom(String roomId) async {
    for (final room in _rooms) {
      if (room.id == roomId) return room;
    }
    return null;
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String roomId) async* {
    yield List.unmodifiable(_messages[roomId] ?? const []);
    yield* _messageChanges
        .putIfAbsent(
          roomId,
          () => StreamController<List<ChatMessage>>.broadcast(),
        )
        .stream;
  }

  @override
  Stream<List<RoomJoinRequest>> watchJoinRequests(String roomId) async* {
    // **`isActionable` لا `!isExpired` وحدها.**
    //
    // كان الفلتر هنا `!isExpired` فقط، بخلاف النسخة الحقيقية التي تشترط
    // `pending` أيضاً. فالنسختان كانتا تختلفان في سلوك يراه المستخدم: طلب
    // مقبول أو مرفوض أو **مسحوب** يبقى ظاهراً عند المالك في هذه النسخة دون
    // تلك. وهو عطل يظهر في التطوير والاختبار ولا يظهر في الإنتاج — أي أن
    // الأسوأ فيه أنه يُخفي نفسه.
    //
    // و`isActionable` = `pending && !isExpired`، وهي الشرط الذي يُسأل عنه
    // المالك فعلاً: «هل أمامي ما يستحقّ فتحاً أو رفضاً؟».
    List<RoomJoinRequest> requests() => List.unmodifiable(
      _joinRequests[roomId]?.values.where((r) => r.isActionable).toList() ??
          const <RoomJoinRequest>[],
    );
    yield requests();
    yield* _joinRequestChanges
        .putIfAbsent(
          roomId,
          () => StreamController<List<RoomJoinRequest>>.broadcast(),
        )
        .stream;
  }

  @override
  Stream<RoomJoinRequest?> watchJoinRequest({
    required String roomId,
    required String userId,
  }) => watchJoinRequests(roomId).map(
    (requests) =>
        requests.where((request) => request.userId == userId).firstOrNull,
  );

  @override
  Stream<List<BannedRoomMember>> watchBannedMembers(String roomId) async* {
    List<BannedRoomMember> members() => List.unmodifiable(
      _bannedMembersByRoom[roomId]?.values.toList() ??
          const <BannedRoomMember>[],
    );
    yield members();
    yield* _bannedMemberChanges
        .putIfAbsent(
          roomId,
          () => StreamController<List<BannedRoomMember>>.broadcast(),
        )
        .stream;
  }

  @override
  Future<Room> create(Room room) async {
    _rooms.insert(0, room);
    _emitRooms();
    return room;
  }

  @override
  Future<RoomJoinResult> join({
    required String roomId,
    required AppUser user,
  }) => _joinInternal(roomId: roomId, user: user);

  @override
  Future<RoomJoinResult> joinViaMoveOffer({
    required String sourceRoomId,
    required String targetRoomId,
    required AppUser user,
  }) => _joinInternal(
    roomId: targetRoomId,
    user: user,
    moveSourceRoomId: sourceRoomId,
  );

  Future<RoomJoinResult> _joinInternal({
    required String roomId,
    required AppUser user,
    String? moveSourceRoomId,
  }) async {
    final index = _rooms.indexWhere((room) => room.id == roomId);
    if (index < 0) {
      return RoomJoinResult.notFound;
    }
    final room = _rooms[index];
    if (room.isMember(user.id)) {
      return RoomJoinResult.alreadyMember;
    }
    if (_bannedMemberIdsByRoom[roomId]?.contains(user.id) ?? false) {
      return RoomJoinResult.banned;
    }
    if (room.members.length >= maxRoomMembers) {
      return RoomJoinResult.roomFull;
    }
    final isAuthorizedMoveJoin =
        moveSourceRoomId != null &&
        moveSourceRoomId.isNotEmpty &&
        room.moveSourceRoomId == moveSourceRoomId;
    if (!isAuthorizedMoveJoin && room.privacy == RoomPrivacy.private) {
      return room.accessMode == RoomAccessMode.password
          ? RoomJoinResult.passwordRequired
          : RoomJoinResult.knockRequired;
    }
    _rooms[index] = room.copyWith(
      members: [
        ...room.members,
        _newMemberForRoom(
          room: room,
          userId: user.id,
          displayName: user.displayName,
          handle: user.handle,
        ),
      ],
    );
    _emitRooms();
    return RoomJoinResult.joined;
  }

  @override
  Stream<List<RoomMoveOffer>> watchMoveOffers(String roomId) async* {
    yield List.unmodifiable(_moveOffers[roomId] ?? const <RoomMoveOffer>[]);
    yield* _moveOfferChanges
        .putIfAbsent(
          roomId,
          () => StreamController<List<RoomMoveOffer>>.broadcast(),
        )
        .stream;
  }

  @override
  Future<void> publishMoveOffer({
    required String sourceRoomId,
    required RoomMoveOffer offer,
  }) async {
    final list = _moveOffers.putIfAbsent(sourceRoomId, () => []);
    list.insert(0, offer);
    _moveOfferChanges
        .putIfAbsent(
          sourceRoomId,
          () => StreamController<List<RoomMoveOffer>>.broadcast(),
        )
        .add(List.unmodifiable(list));
  }

  @override
  Future<RoomJoinResult> requestToJoin({
    required String roomId,
    required AppUser user,
  }) async {
    final index = _rooms.indexWhere((room) => room.id == roomId);
    if (index < 0) {
      return RoomJoinResult.notFound;
    }
    final room = _rooms[index];
    if (room.isMember(user.id)) {
      return RoomJoinResult.alreadyMember;
    }
    if (_bannedMemberIdsByRoom[roomId]?.contains(user.id) ?? false) {
      return RoomJoinResult.banned;
    }
    if (room.members.length >= maxRoomMembers) {
      return RoomJoinResult.roomFull;
    }
    if (room.privacy != RoomPrivacy.private) {
      _rooms[index] = room.copyWith(
        members: [
          ...room.members,
          _newMemberForRoom(
            room: room,
            userId: user.id,
            displayName: user.displayName,
            handle: user.handle,
          ),
        ],
      );
      _emitRooms();
      return RoomJoinResult.joined;
    }
    if (room.accessMode == RoomAccessMode.password) {
      return RoomJoinResult.passwordRequired;
    }
    _joinRequests.putIfAbsent(roomId, () => {})[user.id] = RoomJoinRequest(
      roomId: roomId,
      userId: user.id,
      displayName: user.displayName,
      handle: user.handle,
      status: RoomJoinRequestStatus.pending,
      requestedAt: DateTime.now().toUtc(),
    );
    _emitJoinRequests(roomId);
    // نفس ما يكتبه مسار Firestore: حدث دقّ باسم الداقّ على وثيقة الغرفة،
    // حتى يسلّك الاختبار والوضع بلا شبكة المسار نفسه بالضبط.
    final roomIndex = _rooms.indexWhere((item) => item.id == roomId);
    if (roomIndex >= 0) {
      _rooms[roomIndex] = _rooms[roomIndex].copyWith(
        lastModerationEvent: RoomModerationEvent(
          id:
              'knock-${user.id}-${DateTime.now().toUtc().microsecondsSinceEpoch}',
          type: RoomModerationEventType.joinRequestKnocked,
          memberId: user.id,
          memberDisplayName: user.displayName,
          details: {'name': user.displayName},
        ),
      );
      _emitRooms();
    }
    return RoomJoinResult.knockSubmitted;
  }

  @override
  Future<void> approveJoinRequest({
    required String roomId,
    required String userId,
  }) async {
    final request = _joinRequests[roomId]?[userId];
    final index = _rooms.indexWhere((room) => room.id == roomId);
    if (request == null ||
        request.status != RoomJoinRequestStatus.pending ||
        index < 0) {
      return;
    }
    final room = _rooms[index];
    if (!room.isMember(userId)) {
      if (room.members.length >= maxRoomMembers) {
        throw StateError('الغرفة ممتلئة (الحد الأقصى 10 أعضاء).');
      }
      _rooms[index] = room.copyWith(
        members: [
          ...room.members,
          _newMemberForRoom(
            room: room,
            userId: userId,
            displayName: request.displayName,
            handle: request.handle,
          ),
        ],
      );
      _emitRooms();
    }
    _joinRequests[roomId]![userId] = RoomJoinRequest(
      roomId: roomId,
      userId: request.userId,
      displayName: request.displayName,
      handle: request.handle,
      status: RoomJoinRequestStatus.accepted,
    );
    _emitJoinRequests(roomId);
  }

  @override
  Future<void> rejectJoinRequest({
    required String roomId,
    required String userId,
  }) async {
    final request = _joinRequests[roomId]?[userId];
    if (request == null) {
      return;
    }
    _joinRequests[roomId]![userId] = RoomJoinRequest(
      roomId: roomId,
      userId: request.userId,
      displayName: request.displayName,
      handle: request.handle,
      status: RoomJoinRequestStatus.rejected,
    );
    _emitJoinRequests(roomId);
  }

  @override
  Future<void> withdrawJoinRequest({
    required String roomId,
    required String userId,
  }) async {
    final request = _joinRequests[roomId]?[userId];
    // الشرط `pending` نفسه في النسخة الحقيقية: لا سحب بعد حكم.
    if (request == null ||
        request.status != RoomJoinRequestStatus.pending) {
      return;
    }
    _joinRequests[roomId]![userId] = RoomJoinRequest(
      roomId: roomId,
      userId: request.userId,
      displayName: request.displayName,
      handle: request.handle,
      status: RoomJoinRequestStatus.cancelled,
    );
    _emitJoinRequests(roomId);
  }

  @override
  Future<void> leave({required String roomId, required String userId}) async {
    final index = _rooms.indexWhere((room) => room.id == roomId);
    if (index < 0) return;
    final room = _rooms[index];
    final otherHumans = room.members
        .where((m) => m.userId != userId && !m.isBot)
        .toList();
    if (otherHumans.isEmpty) {
      await deleteRoom(roomId: roomId);
      return;
    }
    if (room.isOwner(userId)) {
      final successor = otherHumans.first;
      await transferOwnership(roomId: roomId, newOwnerId: successor.userId);
    }
    final updatedIndex = _rooms.indexWhere((r) => r.id == roomId);
    if (updatedIndex >= 0) {
      _rooms[updatedIndex] = _rooms[updatedIndex].copyWith(
        members: _rooms[updatedIndex].members
            .where((member) => member.userId != userId)
            .toList(),
      );
      _emitRooms();
    }
  }

  @override
  Future<void> leaveIfNotDeleted({
    required String roomId,
    required String userId,
  }) async {
    // في الذاكرة لا يوجد خادم ولا وثائق شبح؛ يكفي مسار الخروج العادي.
    try {
      await leave(roomId: roomId, userId: userId);
    } catch (_) {}
    _rooms.removeWhere((room) => room.id == roomId);
    _emitRooms();
  }

  @override
  Future<void> deleteRoom({required String roomId}) async {
    _rooms.removeWhere((room) => room.id == roomId);
    _bannedMemberIdsByRoom.remove(roomId);
    _bannedMembersByRoom.remove(roomId);
    _moderationStatesByRoom.remove(roomId);
    _joinRequests.remove(roomId);
    _messages.remove(roomId);
    await _messageChanges.remove(roomId)?.close();
    await _joinRequestChanges.remove(roomId)?.close();
    await _bannedMemberChanges.remove(roomId)?.close();
    _emitRooms();
  }

  @override
  Future<void> transferOwnership({
    required String roomId,
    required String newOwnerId,
  }) async {
    final index = _rooms.indexWhere((room) => room.id == roomId);
    if (index < 0 || !_rooms[index].isMember(newOwnerId)) {
      return;
    }
    final room = _rooms[index];
    final newOwner = room.members.firstWhere(
      (member) => member.userId == newOwnerId,
    );
    if (newOwner.isBot) {
      throw StateError('لا يمكن نقل ملكية الغرفة إلى بوت.');
    }
    final oldOwnerDisplayName = room.ownerDisplayName;
    final currentName = room.name;
    final isPrivate = room.privacy == RoomPrivacy.private;
    final shouldUpdateName = isPrivate ||
        currentName.isEmpty ||
        currentName == oldOwnerDisplayName ||
        currentName == 'غرفة $oldOwnerDisplayName';
    final newRoomName = currentName.startsWith('غرفة ') || isPrivate
        ? 'غرفة ${newOwner.displayName}'
        : newOwner.displayName;
    _moderationStatesByRoom.remove(roomId);
    _rooms[index] = room.copyWith(
      name: shouldUpdateName ? newRoomName : currentName,
      ownerId: newOwnerId,
      muteAllMembers: false,
      blockAllText: false,
      ownerDisplayName: newOwner.displayName,
      lastModerationEvent: _newModerationEvent(
        type: RoomModerationEventType.ownershipTransferred,
        memberId: newOwnerId,
        memberDisplayName: newOwner.displayName,
      ),
      members: room.members.map((member) {
        final isNewOwner = member.userId == newOwnerId;
        final wasOwner = member.userId == room.ownerId;
        return member.copyWith(
          role: isNewOwner
              ? RoomMemberRole.owner
              : wasOwner
              ? RoomMemberRole.member
              : member.role,
          isVoiceMutedByOwner: false,
          isTextBlocked: false,
          isGameListener: false,
          isGameListenerForcedByOwner: false,
        );
      }).toList(),
    );
    _emitRooms();
  }

  @override
  Future<void> kickMember({
    required String roomId,
    required String memberId,
  }) async {
    final room = _rooms.where((item) => item.id == roomId).firstOrNull;
    final member = room?.members
        .where((item) => item.userId == memberId)
        .firstOrNull;
    if (member == null) {
      return;
    }
    await _removeMember(
      roomId: roomId,
      memberId: memberId,
      moderationEvent: _newModerationEvent(
        type: RoomModerationEventType.memberKicked,
        memberId: memberId,
        memberDisplayName: member.displayName,
      ),
    );
  }

  @override
  Future<void> banMember({
    required String roomId,
    required String memberId,
  }) async {
    final room = _rooms.where((item) => item.id == roomId).firstOrNull;
    final member = room?.members
        .where((item) => item.userId == memberId)
        .firstOrNull;
    if (member == null) {
      return;
    }
    _bannedMemberIdsByRoom.putIfAbsent(roomId, () => {}).add(memberId);
    _bannedMembersByRoom.putIfAbsent(
      roomId,
      () => {},
    )[memberId] = BannedRoomMember(
      userId: member.userId,
      displayName: member.displayName,
      handle: member.handle,
      bannedAt: DateTime.now().toUtc(),
    );
    _emitBannedMembers(roomId);
    await _removeMember(
      roomId: roomId,
      memberId: memberId,
      moderationEvent: _newModerationEvent(
        type: RoomModerationEventType.memberBanned,
        memberId: memberId,
        memberDisplayName: member.displayName,
      ),
    );
  }

  @override
  Future<void> unbanMember({
    required String roomId,
    required String memberId,
  }) async {
    _bannedMemberIdsByRoom[roomId]?.remove(memberId);
    _bannedMembersByRoom[roomId]?.remove(memberId);
    _emitBannedMembers(roomId);
  }

  @override
  Future<void> setMemberListener({
    required String roomId,
    required String memberId,
    required bool enabled,
  }) async {
    final index = _rooms.indexWhere((room) => room.id == roomId);
    if (index < 0) {
      return;
    }
    final room = _rooms[index];
    final member = room.members
        .where((item) => item.userId == memberId)
        .firstOrNull;
    if (member == null) {
      return;
    }
    _rooms[index] = room.copyWith(
      lastModerationEvent: _newModerationEvent(
        type: enabled
            ? RoomModerationEventType.spectatorEnabled
            : RoomModerationEventType.spectatorDisabled,
        memberId: memberId,
        memberDisplayName: member.displayName,
      ),
      members: room.members
          .map(
            (current) => current.userId == memberId
                ? current.copyWith(
                    role: current.role == RoomMemberRole.listener && !enabled
                        ? RoomMemberRole.member
                        : current.role,
                    isGameListener: enabled,
                    isGameListenerForcedByOwner: enabled,
                  )
                : current,
          )
          .toList(),
    );
    _emitRooms();
  }

  @override
  Future<void> setSelfGameListener({
    required String roomId,
    required String userId,
    required bool enabled,
  }) async {
    final room = _rooms.where((item) => item.id == roomId).firstOrNull;
    final member = room?.members
        .where((item) => item.userId == userId)
        .firstOrNull;
    if (member == null) {
      throw StateError('أنت لست عضواً في هذه الغرفة.');
    }
    if (member.isGameListenerForcedByOwner && !enabled) {
      throw StateError('لا يمكنك إلغاء وضع المتفرج لأن مالك الغرفة فعّله لك.');
    }
    await _updateMember(
      roomId: roomId,
      memberId: userId,
      update: (current) => current.copyWith(isGameListener: enabled),
    );
  }

  @override
  Future<void> setMemberVoiceMuted({
    required String roomId,
    required String memberId,
    required bool muted,
  }) => _setInMemoryModerationFlag(
    roomId: roomId,
    memberId: memberId,
    field: 'isVoiceMutedByOwner',
    enabled: muted,
  );

  @override
  Future<void> setAllMembersVoiceMuted({
    required String roomId,
    required List<String> memberIds,
    required bool muted,
  }) => _setAllInMemoryModerationFlag(
    roomId: roomId,
    memberIds: memberIds,
    field: 'isVoiceMutedByOwner',
    enabled: muted,
    updateRoom: (room) => room.copyWith(muteAllMembers: muted),
  );

  @override
  Future<void> setAllMembersTextBlocked({
    required String roomId,
    required List<String> memberIds,
    required bool blocked,
  }) => _setAllInMemoryModerationFlag(
    roomId: roomId,
    memberIds: memberIds,
    field: 'isTextBlocked',
    enabled: blocked,
    updateRoom: (room) => room.copyWith(blockAllText: blocked),
  );

  @override
  Future<void> setMemberTextBlocked({
    required String roomId,
    required String memberId,
    required bool blocked,
  }) => _setInMemoryModerationFlag(
    roomId: roomId,
    memberId: memberId,
    field: 'isTextBlocked',
    enabled: blocked,
  );

  @override
  Future<void> setMemberVoiceConnectionStatus({
    required String roomId,
    required String memberId,
    required RoomVoiceConnectionStatus status,
  }) => _updateMember(
    roomId: roomId,
    memberId: memberId,
    update: (member) => member.copyWith(voiceConnectionStatus: status),
  );

  Future<void> _removeMember({
    required String roomId,
    required String memberId,
    RoomModerationEvent? moderationEvent,
  }) async {
    final index = _rooms.indexWhere((room) => room.id == roomId);
    if (index < 0 || _rooms[index].isOwner(memberId)) {
      return;
    }
    _moderationStatesByRoom[roomId]?.remove(memberId);
    _rooms[index] = _rooms[index].copyWith(
      lastModerationEvent: moderationEvent,
      members: _rooms[index].members
          .where((member) => member.userId != memberId)
          .toList(),
    );
    _emitRooms();
  }

  RoomMember _newMemberForRoom({
    required Room room,
    required String userId,
    required String displayName,
    required String handle,
  }) {
    final state = _moderationStatesByRoom[room.id]?[userId];
    return RoomMember(
      userId: userId,
      displayName: displayName,
      handle: handle,
      role: RoomMemberRole.member,
      joinedAt: DateTime.now().toUtc(),
      isVoiceMutedByOwner:
          room.muteAllMembers || state?['isVoiceMutedByOwner'] == true,
      isTextBlocked: room.blockAllText || state?['isTextBlocked'] == true,
    );
  }

  RoomModerationEvent _newModerationEvent({
    required RoomModerationEventType type,
    required String memberId,
    required String memberDisplayName,
  }) {
    final timestamp = DateTime.now().toUtc().microsecondsSinceEpoch;
    return RoomModerationEvent(
      id: '$timestamp-${type.name}-$memberId',
      type: type,
      memberId: memberId,
      memberDisplayName: memberDisplayName,
    );
  }

  Future<void> _setInMemoryModerationFlag({
    required String roomId,
    required String memberId,
    required String field,
    required bool enabled,
  }) async {
    final index = _rooms.indexWhere((room) => room.id == roomId);
    if (index < 0) return;
    final room = _rooms[index];
    if (room.ownerId == memberId) {
      throw StateError('لا يمكن تطبيق هذا الإجراء على مالك الغرفة.');
    }
    final member = room.members
        .where((item) => item.userId == memberId)
        .firstOrNull;
    if (member == null) {
      throw StateError('تعذر العثور على العضو في هذه الغرفة.');
    }
    _moderationStatesByRoom.putIfAbsent(roomId, () => {})[memberId] ??= {};
    _moderationStatesByRoom[roomId]![memberId]![field] = enabled;
    final updatedRoom = (!enabled && field == 'isVoiceMutedByOwner' && room.muteAllMembers)
        ? room.copyWith(muteAllMembers: false)
        : (!enabled && field == 'isTextBlocked' && room.blockAllText)
            ? room.copyWith(blockAllText: false)
            : room;
    _rooms[index] = updatedRoom.copyWith(
      members: updatedRoom.members
          .map(
            (current) => current.userId == memberId
                ? field == 'isVoiceMutedByOwner'
                      ? current.copyWith(isVoiceMutedByOwner: enabled)
                      : current.copyWith(isTextBlocked: enabled)
                : current,
          )
          .toList(),
    );
    _emitRooms();
  }

  Future<void> _setAllInMemoryModerationFlag({
    required String roomId,
    required List<String> memberIds,
    required String field,
    required bool enabled,
    required Room Function(Room room) updateRoom,
  }) async {
    final index = _rooms.indexWhere((room) => room.id == roomId);
    if (index < 0) return;
    final room = _rooms[index];
    final targets = memberIds.toSet()..remove(room.ownerId);
    if (targets.isEmpty) {
      _rooms[index] = updateRoom(room);
      _emitRooms();
      return;
    }
    final states = _moderationStatesByRoom.putIfAbsent(roomId, () => {});
    for (final memberId in targets) {
      states.putIfAbsent(memberId, () => {})[field] = enabled;
    }
    _rooms[index] = updateRoom(
      room.copyWith(
        members: room.members
            .map(
              (member) => targets.contains(member.userId)
                  ? field == 'isVoiceMutedByOwner'
                        ? member.copyWith(isVoiceMutedByOwner: enabled)
                        : member.copyWith(isTextBlocked: enabled)
                  : member,
            )
            .toList(),
      ),
    );
    _emitRooms();
  }

  Future<void> _updateMember({
    required String roomId,
    required String memberId,
    required RoomMember Function(RoomMember member) update,
  }) async {
    final index = _rooms.indexWhere((room) => room.id == roomId);
    if (index < 0) {
      return;
    }
    _rooms[index] = _rooms[index].copyWith(
      members: _rooms[index].members
          .map((member) => member.userId == memberId ? update(member) : member)
          .toList(),
    );
    _emitRooms();
  }

  @override
  Future<void> updatePrivacy({
    required String roomId,
    required RoomPrivacy privacy,
  }) async {
    final index = _rooms.indexWhere((room) => room.id == roomId);
    if (index < 0) {
      return;
    }
    _rooms[index] = _rooms[index].copyWith(
      privacy: privacy,
      requiresKnock: privacy == RoomPrivacy.private,
      accessMode: RoomAccessMode.knock,
    );
    _emitRooms();
  }

  @override
  Future<void> updateTopic({
    required String roomId,
    required String topic,
  }) async {
    final index = _rooms.indexWhere((room) => room.id == roomId);
    if (index < 0 || topic.trim().isEmpty) {
      return;
    }
    _rooms[index] = _rooms[index].copyWith(topic: topic.trim());
    _emitRooms();
  }

  @override
  Future<void> updateGameActive({
    required String roomId,
    required bool isGameActive,
  }) async {
    final index = _rooms.indexWhere((room) => room.id == roomId);
    if (index < 0) {
      return;
    }
    _rooms[index] = _rooms[index].copyWith(isGameActive: isGameActive);
    _emitRooms();
  }

  @override
  Future<void> requestPhoneAudioSharing({
    required String roomId,
    required AppUser user,
  }) async {
    final index = _rooms.indexWhere((room) => room.id == roomId);
    if (index < 0) return;
    _rooms[index] = _rooms[index].copyWith(
      phoneAudioRequest: {
        'userId': user.id,
        'displayName': user.displayName.trim().isEmpty ? 'مستخدم' : user.displayName.trim(),
        'requestedAt': DateTime.now().toUtc(),
      },
    );
    _emitRooms();
  }

  @override
  Future<void> grantPhoneAudioSharing({
    required String roomId,
    required String userId,
  }) async {
    final index = _rooms.indexWhere((room) => room.id == roomId);
    if (index < 0) return;
    _rooms[index] = _rooms[index].copyWith(
      phoneAudioSharerId: userId,
      clearPhoneAudioRequest: true,
    );
    _emitRooms();
  }

  @override
  Future<void> acceptPhoneAudioSharingRequest({
    required String roomId,
    required String userId,
  }) async {
    final index = _rooms.indexWhere((room) => room.id == roomId);
    if (index < 0) return;
    _rooms[index] = _rooms[index].copyWith(
      phoneAudioSharerId: userId,
      clearPhoneAudioRequest: true,
    );
    _emitRooms();
  }

  @override
  Future<void> rejectPhoneAudioSharingRequest({
    required String roomId,
  }) async {
    final index = _rooms.indexWhere((room) => room.id == roomId);
    if (index < 0) return;
    _rooms[index] = _rooms[index].copyWith(
      clearPhoneAudioRequest: true,
    );
    _emitRooms();
  }

  @override
  Future<void> revokePhoneAudioSharing({
    required String roomId,
  }) async {
    final index = _rooms.indexWhere((room) => room.id == roomId);
    if (index < 0) return;
    _rooms[index] = _rooms[index].copyWith(
      clearPhoneAudioSharer: true,
      clearPhoneAudioRequest: true,
    );
    _emitRooms();
  }

  @override
  Future<void> grantGameManagement({
    required String roomId,
    required String userId,
    String userDisplayName = '',
  }) async {
    final index = _rooms.indexWhere((room) => room.id == roomId);
    if (index < 0) return;
    _rooms[index] = _rooms[index].copyWith(
      gameManagerId: userId,
      lastModerationEvent: userDisplayName.isNotEmpty
          ? _newModerationEvent(
              type: RoomModerationEventType.gameManagerGranted,
              memberId: userId,
              memberDisplayName: userDisplayName,
            )
          : _rooms[index].lastModerationEvent,
    );
    _emitRooms();
  }

  @override
  Future<void> revokeGameManagement({
    required String roomId,
    String userId = '',
    String userDisplayName = '',
  }) async {
    final index = _rooms.indexWhere((room) => room.id == roomId);
    if (index < 0) return;
    _rooms[index] = _rooms[index].copyWith(
      clearGameManager: true,
      lastModerationEvent: userDisplayName.isNotEmpty
          ? _newModerationEvent(
              type: RoomModerationEventType.gameManagerRevoked,
              memberId: userId.isNotEmpty ? userId : roomId,
              memberDisplayName: userDisplayName,
            )
          : _rooms[index].lastModerationEvent,
    );
    _emitRooms();
  }

  @override
  Future<void> sendMessage({
    required String roomId,
    required String senderId,
    required String senderDisplayName,
    required String body,
  }) async {
    final messages = _messages.putIfAbsent(roomId, () => []);
    messages.add(
      ChatMessage(
        id: '$roomId-${messages.length + 1}',
        roomId: roomId,
        senderId: senderId,
        senderDisplayName: senderDisplayName,
        body: body.trim(),
        sentAt: DateTime.now().toUtc(),
      ),
    );
    _messageChanges
        .putIfAbsent(
          roomId,
          () => StreamController<List<ChatMessage>>.broadcast(),
        )
        .add(List.unmodifiable(messages));
  }

  void _emitJoinRequests(String roomId) {
    final requests = List<RoomJoinRequest>.unmodifiable(
      _joinRequests[roomId]?.values.toList() ?? const <RoomJoinRequest>[],
    );
    _joinRequestChanges
        .putIfAbsent(
          roomId,
          () => StreamController<List<RoomJoinRequest>>.broadcast(),
        )
        .add(requests);
  }

  void _emitBannedMembers(String roomId) {
    final members = List<BannedRoomMember>.unmodifiable(
      _bannedMembersByRoom[roomId]?.values.toList() ??
          const <BannedRoomMember>[],
    );
    _bannedMemberChanges
        .putIfAbsent(
          roomId,
          () => StreamController<List<BannedRoomMember>>.broadcast(),
        )
        .add(members);
  }

  @override
  Stream<List<RoomLogEvent>> watchRoomLog(String roomId) async* {
    yield List.unmodifiable(_roomLog[roomId] ?? const <RoomLogEvent>[]);
    yield* _roomLogChanges
        .putIfAbsent(
          roomId,
          () => StreamController<List<RoomLogEvent>>.broadcast(),
        )
        .stream;
  }

  @override
  Future<void> appendRoomLogEvents({
    required String roomId,
    required List<RoomLogEvent> events,
  }) async {
    if (events.isEmpty) return;
    // **الغرفة المحذوفة لا سجل لها** — نفس سلوك نسخة Firestore، لأن السجل
    // يموت مع الغرفة. وتجاهل الحدث هنا ليس فقداً: الإجراء نفسه لم يقع لأن
    // الغرفة لم تعد موجودة.
    if (!_rooms.any((room) => room.id == roomId)) return;
    var seq = _roomLogSeqByRoom[roomId] ?? 0;
    final ordered = [...events]..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
    final log = _roomLog.putIfAbsent(roomId, () => []);
    for (final event in ordered) {
      seq += 1;
      log.add(event.copyWith(seq: seq));
    }
    _roomLogSeqByRoom[roomId] = seq;
    _pruneInMemoryRoomLog(roomId);
    _emitRoomLog(roomId);
  }

  /// نفس سقف Firestore: آخر [roomLogMaxEventsPerTab] **لكل تبويب**.
  ///
  /// التطبيق هنا بنفس شكل نسخة Firestore عمداً — نسخة في الذاكرة تتصرّف
  /// بخلاف نسخة الإنتاج تُخفي الأعطال إلى أن تُكتشف على جهاز مستخدم.
  void _pruneInMemoryRoomLog(String roomId) {
    final log = _roomLog[roomId];
    if (log == null || log.isEmpty) return;
    final kept = <RoomLogEvent>[];
    final seen = <RoomLogTab, int>{};
    // المُدخل مرتّب تصاعدياً بالتسلسل، فنمشي من الأحدث للحفاظ عليه.
    for (final event in log.reversed) {
      final tab = roomLogTabForType(event.type);
      if (tab == null) {
        // نوع بلا تبويب يبقى كما هو: إسقاطه يجعل السجل يناقض نفسه.
        kept.add(event);
        continue;
      }
      final count = seen[tab] ?? 0;
      if (count >= roomLogMaxEventsPerTab) continue;
      seen[tab] = count + 1;
      kept.add(event);
    }
    _roomLog[roomId] = kept.reversed.toList(growable: true);
  }

  void _emitRoomLog(String roomId) {
    final events = List<RoomLogEvent>.unmodifiable(
      _roomLog[roomId] ?? const <RoomLogEvent>[],
    );
    _roomLogChanges
        .putIfAbsent(
          roomId,
          () => StreamController<List<RoomLogEvent>>.broadcast(),
        )
        .add(events);
  }

  void _emitRooms() => _roomChanges.add(List.unmodifiable(_rooms));
}
