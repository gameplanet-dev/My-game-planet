import 'package:cloud_firestore/cloud_firestore.dart';

enum RoomPrivacy { public, private }

/// يطبق على الغرف الخاصة فقط. لا تعني كلمة المرور أن الرمز موجود في نموذج Room.
enum RoomAccessMode { knock, password }

/// يحدد محتوى الطاولة مع بقاء العضوية والصوت والخصوصية مشتركة بين الأنواع.
enum RoomTableType {
  voiceTable,
  goalball,
  ninetyNine,
    rockPaperScissors,
  darkIsland,
  clashOfGeniuses,
  domino,
// GAME_IMPORT:ROOM_TYPES
}

RoomTableType? roomTableTypeFromName(String? value) {
  for (final type in RoomTableType.values) {
    if (type.name == value) return type;
  }
  return null;
}

enum RoomMemberRole { owner, host, member, listener }

const int maxRoomMembers = 10;

enum RoomJoinResult {
  joined,
  alreadyMember,
  knockRequired,
  knockSubmitted,
  banned,
  blockedByOwner,
  ownerFriendsOnly,
  notFound,
  passwordRequired,
  roomFull,
}

/// الحالة المنشورة لوجود العضو في الدردشة الصوتية داخل الغرفة.
enum RoomVoiceConnectionStatus { disconnected, connected, connectionLost }

/// حضور العضو في الغرفة نفسها، منفصل عن فتح أو إغلاق الميكروفون.
enum RoomConnectionStatus { connected, connectionLost }

enum RoomModerationEventType {
  memberKicked,
  memberBanned,
  ownershipTransferred,
  gameManagerGranted,
  gameManagerRevoked,
  spectatorEnabled,
  spectatorDisabled,
  /// أصبحت الغرفة خاصة بالاستئذان (دق الباب).
  privacyMadePrivate,
  /// أصبحت الغرفة عامة (يدخلها أي شخص).
  privacyMadePublic,
  /// أصبحت الغرفة محميّة بكلمة مرور.
  privacyMadePassword,
  /// إجراء إشراف عام من المالك (كتم الجميع، حظر النص، …).
  ownerModerationChanged,
  /// دقّ شخصٌ باب الغرفة طالباً الانضمام.
  ///
  /// يُبَثّ لكل الحاضرين لا للمالك وحده — والمفتاح `details['name']` يحمل اسم
  /// الداقّ كي ينطقه قارئ الشاشة لكل واحد بلغته: «فلان يدق الباب».
  joinRequestKnocked,
  /// غادر الداقّ الباب قبل أن يُفتح له (انتهت مهلة الدق أو تراجع).
  joinRequestWithdrawn,
  /// طُرد عضو من الغرفة **لفقدان الاتصال** (90 ثانية بلا نبضة).
  ///
  /// نوع مستقل عن `memberKicked` لأن السبب جزء من الخبر: «طُرد لفقد الاتصال»
  /// ليست «طُرد» — من كان ينتظر عودة زميله يجب أن يعرف أنه فُقد اتصاله لا أنه
  /// غادر باختياره. ويحمل `details['successorId']`/`details['successorName']`
  /// إن انتقلت الملكية مع الطرد، لأن `lastModerationEvent` موضع واحد فلا
  /// يُبَثّ حدثان معاً.
  memberRemovedConnectionLost,
}

class RoomModerationEvent {
  const RoomModerationEvent({
    required this.id,
    required this.type,
    required this.memberId,
    required this.memberDisplayName,
    this.details = const {},
  });

  final String id;
  final RoomModerationEventType type;
  final String memberId;
  final String memberDisplayName;

  /// بيانات إضافية للإجراء (مثل تفاصيل تغيير الخصوصية).
  final Map<String, String> details;

  Map<String, Object> toData() => {
        'id': id,
        'type': type.name,
        'memberId': memberId,
        'memberDisplayName': memberDisplayName,
        'details': details,
      };

  factory RoomModerationEvent.fromData(Map<String, dynamic> data) {
    String s(dynamic v, String fallback) => v is String && v.trim().isNotEmpty ? v.trim() : fallback;
    final rawType = data['type'] as String?;
    final type = RoomModerationEventType.values.firstWhere((e) => e.name == rawType, orElse: () => RoomModerationEventType.ownerModerationChanged);
    final rawDetails = data['details'];
    final details = <String, String>{};
    if (rawDetails is Map) {
      for (final entry in rawDetails.entries) {
        details['${entry.key}'] = '${entry.value}';
      }
    }
    return RoomModerationEvent(
      id: s(data['id'], ''),
      type: type,
      memberId: s(data['memberId'], ''),
      memberDisplayName: s(data['memberDisplayName'], 'مستخدم'),
      details: details,
    );
  }
}

class RoomMember {
  const RoomMember({
    required this.userId,
    required this.displayName,
    required this.handle,
    required this.role,
    required this.joinedAt,
    this.isBot = false,
    this.isVoiceMutedByOwner = false,
    this.isTextBlocked = false,
    this.isGameListener = false,
    this.isGameListenerForcedByOwner = false,
    this.voiceConnectionStatus = RoomVoiceConnectionStatus.disconnected,
    this.roomConnectionStatus = RoomConnectionStatus.connected,
  });

  final String userId;
  final String displayName;
  final String handle;
  final RoomMemberRole role;
  final DateTime joinedAt;

  /// البوتات تخص المباراة ولا تصلح أبدًا لوراثة ملكية الغرفة.
  final bool isBot;
  final bool isVoiceMutedByOwner;
  final bool isTextBlocked;

  /// يحدد وضع المتفرج ولا يغير المحادثة الصوتية.
  final bool isGameListener;

  /// يحدد أن مالك الغرفة فرض وضع المتفرج، فلا يحق للاعب إلغاؤه ذاتياً.
  final bool isGameListenerForcedByOwner;

  final RoomVoiceConnectionStatus voiceConnectionStatus;
  final RoomConnectionStatus roomConnectionStatus;

  bool get isListener => isGameListener || role == RoomMemberRole.listener;
  bool get isVoiceConnected => voiceConnectionStatus == RoomVoiceConnectionStatus.connected;

  factory RoomMember.fromData({
    required String userId,
    required Map<String, dynamic> data,
  }) {
    String s(dynamic v, String fallback) => v is String && v.trim().isNotEmpty ? v.trim() : fallback;

    final display = s(data['displayName'], 'مستخدم');
    final safeDisplay = display.length > 100 ? display.substring(0, 100) : display;
    final handleRaw = data['handle'];
    String safeHandle = '';
    if (handleRaw is String) {
      final t = handleRaw.trim().toLowerCase();
      safeHandle = t.length > 100 ? t.substring(0, 100) : t;
    }
    final roleRaw = data['role'] as String?;
    final role = RoomMemberRole.values.firstWhere((e) => e.name == roleRaw, orElse: () => RoomMemberRole.member);

    DateTime joinedAt;
    final rawJoined = data['joinedAt'];
    if (rawJoined is Timestamp) {
      joinedAt = rawJoined.toDate().toUtc();
    } else if (rawJoined is DateTime) {
      joinedAt = rawJoined.toUtc();
    } else if (rawJoined is String) {
      joinedAt = DateTime.tryParse(rawJoined)?.toUtc() ?? DateTime.now().toUtc();
    } else {
      // لا نستخدم 1970 placeholder — نستخدم الوقت الحالي أو serverTimestamp منطقياً
      joinedAt = DateTime.now().toUtc();
    }

    return RoomMember(
      userId: userId.trim().isNotEmpty ? userId.trim() : s(data['userId'], ''),
      displayName: safeDisplay,
      handle: safeHandle,
      role: role,
      joinedAt: joinedAt,
      isBot: data['isBot'] == true,
      isVoiceMutedByOwner: data['isVoiceMutedByOwner'] == true,
      isTextBlocked: data['isTextBlocked'] == true,
      isGameListener: data['isGameListener'] == true || role == RoomMemberRole.listener,
      isGameListenerForcedByOwner: data['isGameListenerForcedByOwner'] == true || role == RoomMemberRole.listener,
      voiceConnectionStatus: RoomVoiceConnectionStatus.values.firstWhere(
        (e) => e.name == data['voiceConnectionStatus'],
        orElse: () => RoomVoiceConnectionStatus.disconnected,
      ),
      roomConnectionStatus: RoomConnectionStatus.values.firstWhere(
        (e) => e.name == data['roomConnectionStatus'],
        orElse: () => RoomConnectionStatus.connected,
      ),
    );
  }

  Map<String, dynamic> toData() => {
        'userId': userId,
        'displayName': displayName.trim().isEmpty ? 'مستخدم' : displayName.trim(),
        'handle': handle.trim().toLowerCase(),
        'role': role.name,
        'isBot': isBot,
        'isVoiceMutedByOwner': isVoiceMutedByOwner,
        'isTextBlocked': isTextBlocked,
        'isGameListener': isGameListener,
        'isGameListenerForcedByOwner': isGameListenerForcedByOwner,
        'voiceConnectionStatus': voiceConnectionStatus.name,
        'roomConnectionStatus': roomConnectionStatus.name,
        'joinedAt': FieldValue.serverTimestamp(),
      };

  RoomMember copyWith({
    RoomMemberRole? role,
    bool? isBot,
    bool? isVoiceMutedByOwner,
    bool? isTextBlocked,
    bool? isGameListener,
    bool? isGameListenerForcedByOwner,
    RoomVoiceConnectionStatus? voiceConnectionStatus,
    RoomConnectionStatus? roomConnectionStatus,
  }) =>
      RoomMember(
        userId: userId,
        displayName: displayName,
        handle: handle,
        role: role ?? this.role,
        joinedAt: joinedAt,
        isBot: isBot ?? this.isBot,
        isVoiceMutedByOwner: isVoiceMutedByOwner ?? this.isVoiceMutedByOwner,
        isTextBlocked: isTextBlocked ?? this.isTextBlocked,
        isGameListener: isGameListener ?? this.isGameListener,
        isGameListenerForcedByOwner: isGameListenerForcedByOwner ?? this.isGameListenerForcedByOwner,
        voiceConnectionStatus: voiceConnectionStatus ?? this.voiceConnectionStatus,
        roomConnectionStatus: roomConnectionStatus ?? this.roomConnectionStatus,
      );
}

class Room {
  const Room({
    required this.id,
    required this.name,
    required this.ownerId,
    required this.ownerDisplayName,
    required this.topic,
    required this.privacy,
    required this.requiresKnock,
    required this.members,
    required this.createdAt,
    this.type = RoomTableType.voiceTable,
    this.accessMode = RoomAccessMode.knock,
    this.memberCount,
    this.lastModerationEvent,
    this.muteAllMembers = false,
    this.blockAllText = false,
    this.isGameActive = false,
    this.phoneAudioSharerId,
    this.phoneAudioRequest,
    this.gameManagerId,
    this.moveSourceRoomId,
  });

  final String id;
  final String name;
  final String ownerId;
  final String ownerDisplayName;
  final String topic;
  final RoomPrivacy privacy;
  final bool requiresKnock;
  final List<RoomMember> members;
  final DateTime createdAt;
  final RoomTableType type;
  final RoomAccessMode accessMode;
  final int? memberCount;
  final RoomModerationEvent? lastModerationEvent;
  final bool muteAllMembers;
  final bool blockAllText;
  final bool isGameActive;
  final String? phoneAudioSharerId;
  final Map<String, dynamic>? phoneAudioRequest;
  final String? gameManagerId;
  final String? moveSourceRoomId;

  int get visibleMemberCount => memberCount ?? members.length;

  bool isOwner(String userId) => ownerId == userId;
  bool get isPasswordProtected => privacy == RoomPrivacy.private && accessMode == RoomAccessMode.password;
  bool isMember(String userId) => members.any((m) => m.userId == userId);

  /// هل هذا المستخدم هو مدير المباريات في الغرفة؟ (خاص بالألعاب فقط لا غرف الدردشة)
  bool isGameManager(String userId) =>
      type != RoomTableType.voiceTable &&
      gameManagerId != null &&
      gameManagerId == userId;

  /// هل يملك صلاحية إدارة المباريات (المالك أو مدير المباريات المعيّن)؟
  bool hasGameManagementPermission(String userId) =>
      isOwner(userId) || isGameManager(userId);

  /// هل يملك هذا المستخدم صلاحية مشاركة صوت الهاتف حالياً؟
  bool hasPhoneAudioPermission(String userId) {
    if (phoneAudioSharerId != null) {
      return phoneAudioSharerId == userId;
    }
    return isOwner(userId);
  }

  /// هل مُنعت مشاركة صوت الهاتف عن المالك لأن الصلاحية ممنوحة لعضو آخر؟
  bool get isOwnerPhoneAudioBlocked =>
      phoneAudioSharerId != null && phoneAudioSharerId != ownerId;

  /// هل يمكن تحويل الغرفة من password إلى knock بإذن المالك (تضارب سابق تم حله)
  bool get canConvertPasswordToKnock => isPasswordProtected;

  factory Room.fromData({
    required String id,
    required Map<String, dynamic> data,
    required List<RoomMember> members,
  }) {
    String s(dynamic v, String fallback) => v is String && v.trim().isNotEmpty ? v.trim() : fallback;

    final nameRaw = data['name'];
    final name = s(nameRaw, 'غرفة الدردشة').substring(0, s(nameRaw, 'غرفة الدردشة').length.clamp(0, 100));
    final topicRaw = data['topic'];
    String topic = s(topicRaw, 'عام');
    if (topic.length > 30) topic = topic.substring(0, 30);
    if (topic.trim().isEmpty) topic = 'عام';

    final privacyRaw = data['privacy'] as String?;
    final privacy = RoomPrivacy.values.firstWhere((e) => e.name == privacyRaw, orElse: () => RoomPrivacy.public);

    final accessRaw = data['accessMode'] as String?;
    RoomAccessMode accessMode = RoomAccessMode.values.firstWhere((e) => e.name == accessRaw, orElse: () => RoomAccessMode.knock);
    // تضارب قديم: private مع requiresKnock/accessMode غير متسق — نطبق توافق:
    // إذا كانت private و accessMode=password فهي محمية بكلمة مرور، وإلا فـ knock
    bool requiresKnock = data['requiresKnock'] as bool? ?? (privacy == RoomPrivacy.private);
    if (privacy == RoomPrivacy.public) {
      requiresKnock = false;
      accessMode = RoomAccessMode.knock;
    } else {
      // private: نحترم accessMode لكن نسمح بتحويل password->knock عبر القواعد، لا نفرض هنا
      if (accessMode == RoomAccessMode.password) {
        requiresKnock = false;
      } else {
        requiresKnock = true;
      }
    }

    DateTime createdAt;
    final rawCreated = data['createdAt'];
    if (rawCreated is Timestamp) {
      createdAt = rawCreated.toDate().toUtc();
    } else if (rawCreated is DateTime) {
      createdAt = rawCreated.toUtc();
    } else if (rawCreated is String) {
      createdAt = DateTime.tryParse(rawCreated)?.toUtc() ?? DateTime.now().toUtc();
    } else {
      createdAt = DateTime.now().toUtc();
    }

    final type = roomTableTypeFromName(data['type'] as String?) ?? RoomTableType.voiceTable;

    final rawEvent = data['lastModerationEvent'];
    RoomModerationEvent? event;
    if (rawEvent is Map) {
      try {
        event = RoomModerationEvent.fromData(Map<String, dynamic>.from(rawEvent));
      } catch (_) {
        event = null;
      }
    }

    final phoneAudioSharerId = data['phoneAudioSharerId'] as String?;
    final gameManagerId = data['gameManagerId'] as String?;
    final rawPhoneRequest = data['phoneAudioRequest'];
    Map<String, dynamic>? phoneAudioRequest;
    if (rawPhoneRequest is Map) {
      phoneAudioRequest = Map<String, dynamic>.from(rawPhoneRequest);
    }

    return Room(
      id: id.trim().isNotEmpty ? id.trim() : s(data['id'], ''),
      name: name,
      ownerId: s(data['ownerId'], ''),
      ownerDisplayName: s(data['ownerDisplayName'], 'مالك الغرفة'),
      topic: topic,
      privacy: privacy,
      requiresKnock: requiresKnock,
      members: members,
      createdAt: createdAt,
      type: type,
      accessMode: accessMode,
      memberCount: (data['memberCount'] as num?)?.toInt(),
      lastModerationEvent: event,
      muteAllMembers: data['muteAllMembers'] == true,
      blockAllText: data['blockAllText'] == true,
      isGameActive: data['isGameActive'] == true ||
          data['isPlaying'] == true ||
          data['isMatchActive'] == true ||
          data['matchInProgress'] == true,
      phoneAudioSharerId: phoneAudioSharerId,
      phoneAudioRequest: phoneAudioRequest,
      gameManagerId: gameManagerId,
      moveSourceRoomId: (data['moveSourceRoomId'] as String?)?.trim(),
    );
  }

  Map<String, dynamic> toData() => {
        'name': name.trim().length > 100 ? name.trim().substring(0, 100) : name.trim(),
        'ownerId': ownerId,
        'ownerDisplayName': ownerDisplayName.trim().isEmpty ? 'مالك الغرفة' : ownerDisplayName.trim(),
        'topic': topic.trim().isEmpty ? 'عام' : (topic.trim().length > 30 ? topic.trim().substring(0, 30) : topic.trim()),
        'privacy': privacy.name,
        'requiresKnock': privacy == RoomPrivacy.private ? (accessMode == RoomAccessMode.knock) : false,
        'accessMode': accessMode.name,
        'type': type.name,
        if (memberCount != null) 'memberCount': memberCount,
        if (lastModerationEvent != null) 'lastModerationEvent': lastModerationEvent!.toData(),
        'muteAllMembers': muteAllMembers,
        'blockAllText': blockAllText,
        'isGameActive': isGameActive,
        if (phoneAudioSharerId != null) 'phoneAudioSharerId': phoneAudioSharerId,
        if (phoneAudioRequest != null) 'phoneAudioRequest': phoneAudioRequest,
        if (gameManagerId != null) 'gameManagerId': gameManagerId,
        if (moveSourceRoomId != null && moveSourceRoomId!.isNotEmpty)
          'moveSourceRoomId': moveSourceRoomId,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

  Room copyWith({
    String? name,
    String? ownerId,
    String? ownerDisplayName,
    String? topic,
    RoomPrivacy? privacy,
    bool? requiresKnock,
    List<RoomMember>? members,
    RoomTableType? type,
    RoomAccessMode? accessMode,
    int? memberCount,
    RoomModerationEvent? lastModerationEvent,
    bool? muteAllMembers,
    bool? blockAllText,
    bool? isGameActive,
    String? phoneAudioSharerId,
    bool clearPhoneAudioSharer = false,
    Map<String, dynamic>? phoneAudioRequest,
    bool clearPhoneAudioRequest = false,
    String? gameManagerId,
    bool clearGameManager = false,
    String? moveSourceRoomId,
  }) {
    // السماح بتحويل password -> knock بإذن المالك: إذا كان privacy private و accessMode الحالي password و الجديد knock فمسموح
    RoomAccessMode effectiveAccess = accessMode ?? this.accessMode;
    final RoomPrivacy effectivePrivacy = privacy ?? this.privacy;
    if (effectivePrivacy == RoomPrivacy.private && this.accessMode == RoomAccessMode.password && effectiveAccess == RoomAccessMode.knock) {
      // تحويل مسموح - نحتفظ بالقيمة الجديدة
    }
    if (effectivePrivacy == RoomPrivacy.public) {
      effectiveAccess = RoomAccessMode.knock;
    }
    return Room(
      id: id,
      name: name ?? this.name,
      ownerId: ownerId ?? this.ownerId,
      ownerDisplayName: ownerDisplayName ?? this.ownerDisplayName,
      topic: topic ?? this.topic,
      privacy: effectivePrivacy,
      requiresKnock: requiresKnock ?? (effectivePrivacy == RoomPrivacy.private ? effectiveAccess == RoomAccessMode.knock : false),
      members: members ?? this.members,
      createdAt: createdAt,
      type: type ?? this.type,
      accessMode: effectiveAccess,
      memberCount: memberCount ?? this.memberCount,
      lastModerationEvent: lastModerationEvent ?? this.lastModerationEvent,
      muteAllMembers: muteAllMembers ?? this.muteAllMembers,
      blockAllText: blockAllText ?? this.blockAllText,
      isGameActive: isGameActive ?? this.isGameActive,
      phoneAudioSharerId: clearPhoneAudioSharer ? null : (phoneAudioSharerId ?? this.phoneAudioSharerId),
      phoneAudioRequest: clearPhoneAudioRequest ? null : (phoneAudioRequest ?? this.phoneAudioRequest),
      gameManagerId: clearGameManager ? null : (gameManagerId ?? this.gameManagerId),
      moveSourceRoomId: moveSourceRoomId ?? this.moveSourceRoomId,
    );
  }
}

/// طلب انتقال جماعي من الغرفة الحالية إلى غرفة لعبة أخرى أو غرفة دردشة.
class RoomMoveOffer {
  const RoomMoveOffer({
    required this.id,
    required this.initiatorId,
    required this.initiatorName,
    required this.targetRoomId,
    required this.targetRoomName,
    required this.targetRoomType,
    required this.createdAt,
    required this.expiresAt,
  });

  final String id;
  final String initiatorId;
  final String initiatorName;
  final String targetRoomId;
  final String targetRoomName;
  final RoomTableType targetRoomType;
  final DateTime createdAt;
  final DateTime expiresAt;

  bool isActiveAt(DateTime now) => !expiresAt.isBefore(now);

  factory RoomMoveOffer.fromData({
    required String id,
    required Map<String, dynamic> data,
  }) {
    DateTime parseTime(dynamic raw, DateTime fallback) {
      if (raw is Timestamp) return raw.toDate().toUtc();
      if (raw is DateTime) return raw.toUtc();
      if (raw is String) return DateTime.tryParse(raw)?.toUtc() ?? fallback;
      return fallback;
    }

    final now = DateTime.now().toUtc();
    final rawName = (data['initiatorName'] as String? ?? '').trim();
    final rawTargetName = (data['targetRoomName'] as String? ?? '').trim();
    return RoomMoveOffer(
      id: (data['id'] as String?)?.trim().isNotEmpty == true
          ? (data['id'] as String).trim()
          : id,
      initiatorId: (data['initiatorId'] as String? ?? '').trim(),
      initiatorName: rawName.isEmpty ? 'مستخدم' : rawName,
      targetRoomId: (data['targetRoomId'] as String? ?? '').trim(),
      targetRoomName: rawTargetName.isEmpty ? 'غرفة الدردشة' : rawTargetName,
      targetRoomType:
          roomTableTypeFromName(data['targetRoomType'] as String?) ??
          RoomTableType.voiceTable,
      createdAt: parseTime(data['createdAt'], now),
      expiresAt: parseTime(
        data['expiresAt'],
        now.add(const Duration(minutes: 3)),
      ),
    );
  }
}
