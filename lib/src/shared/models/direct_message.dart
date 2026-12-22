import 'package:cloud_firestore/cloud_firestore.dart';

import 'app_user.dart';

enum MessageDeliveryStatus {
  sent,
  delivered,
  read,
  listened,
}

class DirectMessage {
  const DirectMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.recipientId,
    required this.senderDisplayName,
    required this.body,
    required this.sentAt,
    this.type = 'text',
    this.audioUrl,
    this.durationMs,
    this.isDelivered = false,
    this.isRead = false,
    this.isListened = false,
    this.deletedFor = const <String>{},
  });

  final String id;
  final String conversationId;
  final String senderId;
  final String recipientId;
  final String senderDisplayName;
  final String body;
  final DateTime sentAt;
  final String type;
  final String? audioUrl;
  final int? durationMs;
  final bool isDelivered;
  final bool isRead;
  final bool isListened;
  final Set<String> deletedFor;

  bool isDeletedFor(String userId) =>
      userId.isNotEmpty && deletedFor.contains(userId);

  bool get isVoice => type == 'voice' || (audioUrl != null && audioUrl!.isNotEmpty);

  MessageDeliveryStatus get status {
    if (isListened) return MessageDeliveryStatus.listened;
    if (isRead) return MessageDeliveryStatus.read;
    if (isDelivered) return MessageDeliveryStatus.delivered;
    return MessageDeliveryStatus.sent;
  }

  factory DirectMessage.fromData({
    required String id,
    required String conversationId,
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

    final rawAudio = data['audioUrl'];
    final audioUrl = rawAudio is String && rawAudio.trim().isNotEmpty ? rawAudio.trim() : null;
    final rawType = data['type'];
    final type = rawType is String && rawType.trim().isNotEmpty
        ? rawType.trim()
        : (audioUrl != null ? 'voice' : 'text');
    final durationMs = (data['durationMs'] as num?)?.toInt();
    final isListened = data['isListened'] == true;
    final isRead = data['isRead'] == true || isListened;
    final isDelivered = data['isDelivered'] == true || isRead || isListened;
    final deletedFor = <String>{};
    final rawDeletedFor = data['deletedFor'];
    if (rawDeletedFor is Map) {
      rawDeletedFor.forEach((key, value) {
        if (key is String && key.isNotEmpty && value == true) {
          deletedFor.add(key);
        }
      });
    }

    return DirectMessage(
      id: id.trim().isNotEmpty ? id.trim() : s(data['id'], ''),
      conversationId: conversationId.trim().isNotEmpty ? conversationId.trim() : s(data['conversationId'], ''),
      senderId: s(data['senderId'], ''),
      recipientId: s(data['recipientId'], ''),
      senderDisplayName: s(data['senderDisplayName'], 'مستخدم'),
      body: body.isNotEmpty ? body : (type == 'voice' ? '🎤 رسالة صوتية' : ''),
      sentAt: parseDate(data['createdAt'] ?? data['sentAt']),
      type: type,
      audioUrl: audioUrl,
      durationMs: durationMs,
      isDelivered: isDelivered,
      isRead: isRead,
      isListened: isListened,
      deletedFor: Set<String>.unmodifiable(deletedFor),
    );
  }

  Map<String, dynamic> toData() {
    final safeBody = body.trim().isNotEmpty
        ? (body.trim().length > 300 ? body.trim().substring(0, 300) : body.trim())
        : (type == 'voice' ? '🎤 رسالة صوتية' : '');
    if (safeBody.isEmpty) throw StateError('نص الرسالة لا يمكن أن يكون فارغاً.');
    final map = <String, dynamic>{
      'conversationId': conversationId,
      'senderId': senderId,
      'recipientId': recipientId,
      'senderDisplayName': senderDisplayName.trim().isEmpty ? 'مستخدم' : senderDisplayName.trim(),
      'body': safeBody,
      'type': type,
      'createdAt': FieldValue.serverTimestamp(),
    };
    if (audioUrl != null && audioUrl!.isNotEmpty) {
      map['audioUrl'] = audioUrl;
    }
    if (durationMs != null && durationMs! > 0) {
      map['durationMs'] = durationMs;
    }
    if (isDelivered) {
      map['isDelivered'] = true;
    }
    if (isRead) {
      map['isRead'] = true;
    }
    if (isListened) {
      map['isListened'] = true;
    }
    if (deletedFor.isNotEmpty) {
      map['deletedFor'] = {for (final uid in deletedFor) uid: true};
    }
    return map;
  }

  DirectMessage copyWith({
    String? id,
    String? conversationId,
    String? senderId,
    String? recipientId,
    String? senderDisplayName,
    String? body,
    DateTime? sentAt,
    String? type,
    String? audioUrl,
    int? durationMs,
    bool? isDelivered,
    bool? isRead,
    bool? isListened,
    Set<String>? deletedFor,
  }) {
    return DirectMessage(
      id: id ?? this.id,
      conversationId: conversationId ?? this.conversationId,
      senderId: senderId ?? this.senderId,
      recipientId: recipientId ?? this.recipientId,
      senderDisplayName: senderDisplayName ?? this.senderDisplayName,
      body: body ?? this.body,
      sentAt: sentAt ?? this.sentAt,
      type: type ?? this.type,
      audioUrl: audioUrl ?? this.audioUrl,
      durationMs: durationMs ?? this.durationMs,
      isDelivered: isDelivered ?? this.isDelivered,
      isRead: isRead ?? this.isRead,
      isListened: isListened ?? this.isListened,
      deletedFor: deletedFor ?? this.deletedFor,
    );
  }
}

/// سطر معاينة واحد في قائمة المحادثات: نصّ الرسالة ومن أرسلها ومتى.
///
/// لا يُخزَّن «مُرسَلة/مستلمة» كحقل: القائمة لها طرفان مختلفان، فحقل واحد
/// سيكون صحيحاً لأحدهما وكاذباً للآخر. تُستنتج الجهة عند العرض بمقارنة
/// [senderId] بمعرّف المستخدم الحالي — وهي الحقيقة الوحيدة الصالحة للطرفين.
class ConversationPreview {
  const ConversationPreview({
    required this.body,
    this.senderId = '',
    this.sentAt,
  });

  final String body;
  final String senderId;
  final DateTime? sentAt;

  /// `true` إن أرسلها المستخدم الحالي. يعود `false` عند غياب `senderId`
  /// (محادثات ما قبل الترقية) وهو الاحتياط الآمن: «رسالة من الطرف الآخر»
  /// أقل إساءة من نسبة رسالة الصديق إلى اللاعب.
  bool isMine(String currentUserId) =>
      senderId.isNotEmpty && senderId == currentUserId;

  Map<String, dynamic> toData() => {
        'body': body,
        'senderId': senderId,
        if (sentAt != null) 'sentAt': Timestamp.fromDate(sentAt!),
      };

  static List<ConversationPreview> listFrom(dynamic raw) {
    if (raw is! List) return const <ConversationPreview>[];
    final entries = <ConversationPreview>[];
    for (final item in raw) {
      if (item is! Map) continue;
      final body = item['body'];
      if (body is! String || body.trim().isEmpty) continue;
      final sentAt = item['sentAt'];
      entries.add(
        ConversationPreview(
          body: body.trim(),
          senderId: item['senderId'] is String ? item['senderId'] as String : '',
          sentAt: sentAt is Timestamp
              ? sentAt.toDate().toUtc()
              : (sentAt is DateTime ? sentAt.toUtc() : null),
        ),
      );
    }
    return List<ConversationPreview>.unmodifiable(entries);
  }
}

class DirectConversation {
  const DirectConversation({
    required this.id,
    required this.peer,
    required this.lastMessage,
    required this.updatedAt,
    required this.unreadCount,
    this.recentMessages = const <ConversationPreview>[],
    this.isHiddenForViewer = false,
  });

  final String id;
  final AppUser peer;
  final String lastMessage;
  final DateTime updatedAt;
  final int unreadCount;

  /// أحدث رسالتين (الأحدث أولاً) مع جهة كل واحدة، لعرض سطرَي معاينة.
  /// فارغة في المحادثات القديمة التي سبقت هذا الحقل — والعرض يسقط بأمان إلى
  /// [lastMessage] عندئذٍ.
  final List<ConversationPreview> recentMessages;

  /// `true` عندما يكون المستخدم الحالي قد حذف كل رسائل المحادثة «من عنده»،
  /// ولم تصل رسالة جديدة بعدها بعد.
  final bool isHiddenForViewer;

  /// سطرا المعاينة الجاهزان للعرض: إن توفّرت `recentMessages` فهما منها،
  /// وإلا فسطر واحد من `lastMessage` (توافق مع محادثات ما قبل الترقية).
  List<ConversationPreview> get previewLines {
    if (recentMessages.isNotEmpty) return recentMessages;
    if (lastMessage.trim().isEmpty) return const <ConversationPreview>[];
    return <ConversationPreview>[ConversationPreview(body: lastMessage, sentAt: updatedAt)];
  }

  factory DirectConversation.fromData({
    required String id,
    required Map<String, dynamic> data,
    required AppUser peer,
    String? viewerId,
  }) {
    String s(dynamic v, String fallback) => v is String && v.trim().isNotEmpty ? v.trim() : fallback;
    DateTime? parseNullableDate(dynamic v) {
      if (v is Timestamp) return v.toDate().toUtc();
      if (v is DateTime) return v.toUtc();
      if (v is String) return DateTime.tryParse(v)?.toUtc();
      if (v is int) return DateTime.fromMillisecondsSinceEpoch(v, isUtc: true);
      return null;
    }
    DateTime parseDate(dynamic v) => parseNullableDate(v) ?? DateTime.now().toUtc();

    final rawMsg = data['lastMessage'];
    String sharedMsg = '';
    if (rawMsg is String) {
      final t = rawMsg.trim();
      sharedMsg = t.length > 300 ? t.substring(0, 300) : t;
    }
    final sharedRecent = ConversationPreview.listFrom(data['recentMessages']);

    var resolvedMsg = sharedMsg;
    var resolvedRecent = sharedRecent;
    var hiddenForViewer = false;

    final rawOverrides = data['previewOverridesFor'];
    if (viewerId != null &&
        viewerId.isNotEmpty &&
        rawOverrides is Map &&
        rawOverrides[viewerId] is Map) {
      final overrideMap = Map<String, dynamic>.from(
        rawOverrides[viewerId] as Map,
      );
      final asOf = parseNullableDate(overrideMap['asOf']);
      final hiddenAll = overrideMap['hiddenAll'] == true;
      final overrideRecent = ConversationPreview.listFrom(
        overrideMap['recentMessages'],
      );
      final overrideLastRaw = overrideMap['lastMessage'];
      final overrideLast = overrideLastRaw is String
          ? (overrideLastRaw.trim().length > 300
              ? overrideLastRaw.trim().substring(0, 300)
              : overrideLastRaw.trim())
          : '';
      final headSentAt =
          sharedRecent.isNotEmpty ? sharedRecent.first.sentAt : null;
      final noNewMessageSinceOverride =
          asOf == null ||
          headSentAt == null ||
          headSentAt.isAtSameMomentAs(asOf);
      if (noNewMessageSinceOverride) {
        hiddenForViewer = hiddenAll;
        resolvedMsg = overrideLast;
        resolvedRecent = overrideRecent;
      } else {
        final newEntries = sharedRecent
            .takeWhile(
              (entry) =>
                  entry.sentAt == null || !entry.sentAt!.isAtSameMomentAs(asOf),
            )
            .toList(growable: false);
        if (newEntries.isNotEmpty) {
          resolvedRecent = List<ConversationPreview>.unmodifiable(
            [...newEntries, ...overrideRecent].take(2),
          );
          resolvedMsg = resolvedRecent.first.body;
          hiddenForViewer = false;
        } else {
          hiddenForViewer = hiddenAll;
          resolvedMsg = overrideLast;
          resolvedRecent = overrideRecent;
        }
      }
    }

    return DirectConversation(
      id: id.trim().isNotEmpty ? id.trim() : s(data['id'], ''),
      peer: peer,
      lastMessage: resolvedMsg,
      updatedAt: parseDate(data['updatedAt']),
      unreadCount: (data['unreadCount'] as num?)?.toInt() ?? 0,
      recentMessages: resolvedRecent,
      isHiddenForViewer: hiddenForViewer,
    );
  }

  DirectConversation copyWith({
    String? id,
    AppUser? peer,
    String? lastMessage,
    DateTime? updatedAt,
    int? unreadCount,
    List<ConversationPreview>? recentMessages,
    bool? isHiddenForViewer,
  }) {
    return DirectConversation(
      id: id ?? this.id,
      peer: peer ?? this.peer,
      lastMessage: lastMessage ?? this.lastMessage,
      updatedAt: updatedAt ?? this.updatedAt,
      unreadCount: unreadCount ?? this.unreadCount,
      recentMessages: recentMessages ?? this.recentMessages,
      isHiddenForViewer: isHiddenForViewer ?? this.isHiddenForViewer,
    );
  }

  Map<String, dynamic> toData() => {
        'lastMessage': lastMessage.length > 300 ? lastMessage.substring(0, 300) : lastMessage,
        'updatedAt': FieldValue.serverTimestamp(),
        'unreadCount': unreadCount,
        'recentMessages': recentMessages
            .map((preview) => preview.toData())
            .toList(growable: false),
      };
}
