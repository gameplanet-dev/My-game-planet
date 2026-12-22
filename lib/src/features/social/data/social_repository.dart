import '../../../core/voice/voice_storage_service.dart';
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_runtime.dart';
import '../../../core/social/social_moderation_client.dart';
import '../../../core/voice/voice_message_client.dart';
import '../../../core/notifications/gameplanet_notification_service.dart';
import '../../../shared/models/app_user.dart';
import '../../../shared/models/block_duration.dart';
import '../../../shared/models/block_expiry_firestore.dart';
import '../../../shared/models/direct_message.dart';
import '../../../shared/models/friendship.dart';

final socialRepositoryProvider = Provider<SocialRepository>((ref) {
  return ref.watch(firebaseRuntimeProvider).isReady
      ? FirestoreSocialRepository(
          FirebaseFirestore.instance,
          NotificationTriggerClient(),
        )
      : InMemorySocialRepository();
});

/// هل وثيقة حظر ما زالت سارية عند [now]؟
///
/// **ولماذا لا يكفي `exists`:** وجود الوثيقة يعني «حُظر مرةً»، لا «محظور الآن».
/// وحظر الأسبوع تبقى وثيقته قائمة حتى تحذفها مِكنسة الخادم (كل ٥ دقائق). ففي
/// تلك النافذة يرى العميل وثيقة حظر منتهية ويحجب التواصل بلا سبب — وهو أسوأ
/// ما في الميزة: الباب يبقى مغلقاً بعد أن مرّ وقته.
///
/// **والغياب يعني «دائم»** — وهو الترحيل نفسه: كل وثيقة بلا حقل انتهاء تبقى
/// سارية كما كانت.
///
/// **والحساب هنا للاستجابة الفورية فقط:** المصدر الموثوق هو حذف الوثيقة على
/// الخادم، لأن القواعد تقرأ الوجود وحده. فمهمّتنا أن نُقارب السلوك في التطبيق
/// المفتوح، لا أن نستبدل المِكنسة.
// (المنطق في `block_expiry_firestore.dart` ليُختبر بلا Flutter.)

/// الساعة المرجعية لحساب الانتهاء.
///
/// **`Timestamp.now()` لا `DateTime.now()`:** الثاني يعطي توقيتاً محلياً،
/// والأول يعطي لحظة UTC من النوع نفسه الذي يُخزَّن في الحقل — فلا نُقارن
/// قيمة من مرجع بوقت من مرجع آخر. وأي انحراف في ساعة الجهاز يبقى محصوراً:
/// الحكم النهائي بحذف الوثيقة على الخادم لا هنا.
DateTime _blockNow() => Timestamp.now().toDate();

bool _isBlockDocumentActive(
  DocumentSnapshot<Map<String, dynamic>> snapshot, {
  required DateTime now,
}) =>
    isBlockDocumentActive(snapshot, now: now);

class BlockRelationState {
  const BlockRelationState({
    this.blockedByMe = false,
    this.blockedByOther = false,
  });

  final bool blockedByMe;
  final bool blockedByOther;

  bool get isAnyBlocked => blockedByMe || blockedByOther;
}

final blockRelationProvider = StreamProvider.autoDispose
    .family<BlockRelationState, ({String userId, String otherUserId})>(
      (ref, key) => ref
          .watch(socialRepositoryProvider)
          .watchBlockRelation(userId: key.userId, otherUserId: key.otherUserId),
    );

final friendshipsProvider = StreamProvider.autoDispose
    .family<List<Friendship>, String>(
      (ref, userId) =>
          ref.watch(socialRepositoryProvider).watchFriendships(userId),
    );

final friendshipProvider = StreamProvider.autoDispose
    .family<Friendship?, ({String userId, String otherUserId})>(
      (ref, key) => ref
          .watch(socialRepositoryProvider)
          .watchFriendship(userId: key.userId, otherUserId: key.otherUserId),
    );

final directConversationsProvider = StreamProvider.autoDispose
    .family<List<DirectConversation>, String>(
      (ref, userId) =>
          ref.watch(socialRepositoryProvider).watchConversations(userId),
    );

final directMessagesProvider = StreamProvider.autoDispose
    .family<List<DirectMessage>, String>(
      (ref, conversationId) =>
          ref.watch(socialRepositoryProvider).watchMessages(conversationId),
    );

abstract interface class SocialRepository {
  Stream<BlockRelationState> watchBlockRelation({
    required String userId,
    required String otherUserId,
  });
  Future<bool> hasActiveBlock({
    required String userId,
    required String otherUserId,
  });
  Stream<List<Friendship>> watchFriendships(String userId);
  Stream<Friendship?> watchFriendship({
    required String userId,
    required String otherUserId,
  });
  Future<void> sendFriendRequest({
    required AppUser requester,
    required AppUser recipient,
  });
  Future<void> acceptFriendRequest({
    required String requestId,
    required String recipientId,
  });
  Future<void> rejectFriendRequest({
    required String requestId,
    required String recipientId,
  });
  Future<void> cancelFriendRequest({
    required String requestId,
    required String requesterId,
  });
  Future<void> removeFriend({
    required String requestId,
    required String userId,
    required String otherUserId,
  });
  Future<void> blockUser({
    required AppUser blocker,
    required AppUser blocked,
    required BlockDuration duration,
  });
  Future<void> unblockUser({
    required String requestId,
    required String blockerId,
  });
  Stream<List<DirectConversation>> watchConversations(String userId);
  Stream<List<DirectMessage>> watchMessages(String conversationId);
  Future<void> deleteConversation({
    required String conversationId,
    required String userId,
    required String otherUserId,
  });
  Future<void> deleteVoiceMessages({
    required String conversationId,
    required String userId,
    required String otherUserId,
  });
  Future<void> deleteTextMessages({
    required String conversationId,
    required String userId,
    required String otherUserId,
  });
  Future<void> deleteMessagesForBoth({
    required String conversationId,
    required String userId,
    required String otherUserId,
    required List<String> messageIds,
  });
  Future<void> deleteMessagesForMe({
    required String conversationId,
    required String userId,
    required String otherUserId,
    required List<String> messageIds,
  });
  Future<void> sendDirectMessage({
    required AppUser sender,
    required AppUser recipient,
    required String body,
  });
  Future<void> sendVoiceMessage({
    required AppUser sender,
    required AppUser recipient,
    required List<int> audioBytes,
    required int durationMs,
  });
  Future<void> markConversationRead({
    required String conversationId,
    required String userId,
  });
  Future<void> markMessageDelivered({
    required String conversationId,
    required String messageId,
  });
  Future<void> markConversationDelivered({
    required String conversationId,
    required String recipientId,
  });
  Future<void> markMessageRead({
    required String conversationId,
    required String messageId,
  });
  Future<void> markVoiceMessageListened({
    required String conversationId,
    required String messageId,
  });
}

String socialConversationId(String firstUserId, String secondUserId) {
  final participants = [firstUserId, secondUserId]..sort();
  return '${participants.first}__${participants.last}';
}

class FirestoreSocialRepository implements SocialRepository {
  FirestoreSocialRepository(this._firestore, this._notificationTrigger);

  final FirebaseFirestore _firestore;
  final NotificationTriggerClient _notificationTrigger;

  CollectionReference<Map<String, dynamic>> get _friendships =>
      _firestore.collection('friendships');
  CollectionReference<Map<String, dynamic>> get _conversations =>
      _firestore.collection('conversations');
  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  @override
  Stream<BlockRelationState> watchBlockRelation({
    required String userId,
    required String otherUserId,
  }) {
    if (userId.isEmpty || otherUserId.isEmpty || userId == otherUserId) {
      return Stream.value(const BlockRelationState());
    }
    var myBlockLoaded = false;
    var otherBlockLoaded = false;
    var blockedByMe = false;
    var blockedByOther = false;
    final controller = StreamController<BlockRelationState>();

    void emitIfReady() {
      if (!controller.isClosed && (myBlockLoaded || otherBlockLoaded)) {
        controller.add(
          BlockRelationState(
            blockedByMe: blockedByMe,
            blockedByOther: blockedByOther,
          ),
        );
      }
    }

    final mySub = _users
        .doc(userId)
        .collection('blockedUsers')
        .doc(otherUserId)
        .snapshots()
        .listen(
          (snap) {
            myBlockLoaded = true;
            blockedByMe = _isBlockDocumentActive(snap, now: _blockNow());
            emitIfReady();
          },
          onError: (_) {
            myBlockLoaded = true;
            emitIfReady();
          },
        );

    final otherSub = _users
        .doc(otherUserId)
        .collection('blockedUsers')
        .doc(userId)
        .snapshots()
        .listen(
          (snap) {
            otherBlockLoaded = true;
            blockedByOther = _isBlockDocumentActive(snap, now: _blockNow());
            emitIfReady();
          },
          onError: (_) {
            otherBlockLoaded = true;
            emitIfReady();
          },
        );

    controller.onCancel = () async {
      await mySub.cancel();
      await otherSub.cancel();
    };
    return controller.stream;
  }

  @override
  Future<bool> hasActiveBlock({
    required String userId,
    required String otherUserId,
  }) async {
    if (userId.isEmpty || otherUserId.isEmpty || userId == otherUserId) {
      return false;
    }
    final pairId = socialConversationId(userId, otherUserId);
    final results = await Future.wait([
      _users.doc(userId).collection('blockedUsers').doc(otherUserId).get(),
      _users.doc(otherUserId).collection('blockedUsers').doc(userId).get(),
      _friendships.doc(pairId).get(),
    ]);
    final now = _blockNow();
    if (_isBlockDocumentActive(results[0], now: now) ||
        _isBlockDocumentActive(results[1], now: now)) {
      return true;
    }
    final friendshipSnap = results[2];
    if (friendshipSnap.exists) {
      final data = friendshipSnap.data()!;
      if ((data['status'] == 'blocked' || data['blockedBy'] != null) &&
          !isFriendshipBlockExpired(data, now: now)) {
        return true;
      }
    }
    return false;
  }

  @override
  Stream<List<Friendship>> watchFriendships(String userId) => _friendships
      .where('participants', arrayContains: userId)
      .snapshots()
      .map((snapshot) {
        final relations = snapshot.docs
            .map((document) => _friendshipFrom(document, userId))
            .toList();
        relations.sort(
          (first, second) => second.createdAt.compareTo(first.createdAt),
        );
        return relations;
      });

  @override
  Stream<Friendship?> watchFriendship({
    required String userId,
    required String otherUserId,
  }) {
    final id = socialConversationId(userId, otherUserId);
    return _friendships
        .doc(id)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.exists ? _friendshipFrom(snapshot, userId) : null,
        );
  }

  @override
  Future<void> sendFriendRequest({
    required AppUser requester,
    required AppUser recipient,
  }) async {
    if (requester.id == recipient.id) {
      throw StateError('لا يمكنك إرسال طلب صداقة إلى حسابك.');
    }
    final id = socialConversationId(requester.id, recipient.id);
    final reference = _friendships.doc(id);
    await _firestore.runTransaction((transaction) async {
      // Check global blockedUsers in both directions and existing relationship in parallel.
      final results = await Future.wait([
        transaction.get(_users.doc(requester.id).collection('blockedUsers').doc(recipient.id)),
        transaction.get(_users.doc(recipient.id).collection('blockedUsers').doc(requester.id)),
        transaction.get(reference),
      ]);
      final blockedByRequester = results[0];
      final blockedByRecipient = results[1];
      final existing = results[2];

      if (_isBlockDocumentActive(blockedByRequester, now: _blockNow()) ||
          _isBlockDocumentActive(blockedByRecipient, now: _blockNow())) {
        throw StateError('لا يمكن إرسال طلب صداقة إلى هذا اللاعب بسبب الحظر.');
      }
      if (existing.exists) {
        final data = existing.data()!;
        final status = data['status'] as String? ?? '';
        // **الحظر المنتهي لا يمنع:** وثيقة الصداقة تبقى `blocked` حتى تمرّ
        // المِكنسة، فلو مُنع الطلب هنا لَما أمكن إعادة التواصل إلا بعد الكرون —
        // وقد يمرّ لاعب أطول من ذلك. والانتهاء يُقرأ من الحقل مباشرة.
        final blockExpired = isFriendshipBlockExpired(data, now: _blockNow());
        if (status == 'accepted') {
          throw StateError('هذا اللاعب موجود بالفعل في قائمة أصدقائك.');
        }
        if (status == 'blocked' && !blockExpired) {
          throw StateError('لا يمكن إرسال طلب صداقة إلى هذا اللاعب.');
        }
        if (data['blockedBy'] != null && !blockExpired) {
          throw StateError('لا يمكن إرسال طلب صداقة إلى هذا اللاعب بسبب الحظر.');
        }
        if (status == 'pending' && data['requestedBy'] == requester.id) {
          throw StateError('تم إرسال طلب صداقة سابقاً.');
        }
        if (status == 'pending' && data['requestedBy'] == recipient.id) {
          transaction.update(reference, {
            'status': 'accepted',
            'updatedAt': FieldValue.serverTimestamp(),
          });
          transaction.set(
            _users.doc(requester.id).collection('friends').doc(recipient.id),
            {'friendId': recipient.id, 'acceptedAt': FieldValue.serverTimestamp()},
          );
          transaction.set(
            _users.doc(recipient.id).collection('friends').doc(requester.id),
            {'friendId': requester.id, 'acceptedAt': FieldValue.serverTimestamp()},
          );
          return;
        }
      }
      transaction.set(reference, {
        'participants': [requester.id, recipient.id],
        'requestedBy': requester.id,
        'requestedTo': recipient.id,
        'status': 'pending',
        'profiles': {
          requester.id: _publicUserData(requester),
          recipient.id: _publicUserData(recipient),
        },
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'blockedBy': null,
      });
    });
    unawaited(
      _notificationTrigger.trigger(
        type: 'friendRequest',
        parentId: requester.id,
        documentId: id,
      ),
    );
  }

  @override
  Future<void> acceptFriendRequest({
    required String requestId,
    required String recipientId,
  }) => _firestore.runTransaction((transaction) async {
    final reference = _friendships.doc(requestId);
    final snapshot = await transaction.get(reference);
    if (!snapshot.exists ||
        snapshot.data()?['status'] != 'pending' ||
        snapshot.data()?['requestedTo'] != recipientId) {
      throw StateError('تعذر قبول طلب الصداقة هذا.');
    }
    transaction.update(reference, {
      'status': 'accepted',
      'updatedAt': FieldValue.serverTimestamp(),
    });
    final data = snapshot.data()!;
    final requesterId = data['requestedBy'] as String;
    transaction.set(
      _users.doc(recipientId).collection('friends').doc(requesterId),
      {'friendId': requesterId, 'acceptedAt': FieldValue.serverTimestamp()},
    );
    transaction.set(
      _users.doc(requesterId).collection('friends').doc(recipientId),
      {'friendId': recipientId, 'acceptedAt': FieldValue.serverTimestamp()},
    );
  });

  @override
  Future<void> rejectFriendRequest({
    required String requestId,
    required String recipientId,
  }) => _firestore.runTransaction((transaction) async {
    final reference = _friendships.doc(requestId);
    final snapshot = await transaction.get(reference);
    if (!snapshot.exists || snapshot.data()?['requestedTo'] != recipientId) {
      throw StateError('تعذر رفض طلب الصداقة هذا.');
    }
    transaction.update(reference, {
      'status': 'rejected',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  });

  @override
  Future<void> cancelFriendRequest({
    required String requestId,
    required String requesterId,
  }) => _firestore.runTransaction((transaction) async {
    final reference = _friendships.doc(requestId);
    final snapshot = await transaction.get(reference);
    if (!snapshot.exists ||
        snapshot.data()?['status'] != 'pending' ||
        snapshot.data()?['requestedBy'] != requesterId) {
      throw StateError('تعذر إلغاء طلب الصداقة هذا.');
    }
    transaction.update(reference, {
      'status': 'rejected',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  });

  @override
  Future<void> removeFriend({
    required String requestId,
    required String userId,
    required String otherUserId,
  }) => SocialModerationClient().execute(
    action: SocialModerationAction.removeFriend,
    otherUserId: otherUserId,
  );

  @override
  Future<void> blockUser({
    required AppUser blocker,
    required AppUser blocked,
    required BlockDuration duration,
  }) => SocialModerationClient().execute(
    action: SocialModerationAction.block,
    otherUserId: blocked.id,
    duration: duration,
  );

  @override
  Future<void> unblockUser({
    required String requestId,
    required String blockerId,
  }) => _firestore.runTransaction((transaction) async {
    final reference = _friendships.doc(requestId);
    final snapshot = await transaction.get(reference);
    if (!snapshot.exists || snapshot.data()?['blockedBy'] != blockerId) {
      return;
    }
    final participants = List<String>.from(
      snapshot.data()?['participants'] as List? ?? const <String>[],
    );
    final blockedUserId = participants.firstWhere(
      (id) => id != blockerId,
      orElse: () => '',
    );
    if (blockedUserId.isNotEmpty) {
      transaction.delete(
        _users.doc(blockerId).collection('blockedUsers').doc(blockedUserId),
      );
    }
    transaction.update(reference, {
      'status': 'rejected',
      'blockedBy': null,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  });

  @override
  Stream<List<DirectConversation>> watchConversations(String userId) =>
      _conversations
          .where('participants', arrayContains: userId)
          .snapshots()
          .map((snapshot) {
            final conversations = snapshot.docs
                .map((document) => _conversationFrom(document, userId))
                .where((conversation) => !conversation.isHiddenForViewer)
                .toList();
            return _deduplicateConversations(conversations);
          });

  @override
  Stream<List<DirectMessage>> watchMessages(String conversationId) =>
      _conversations
          .doc(conversationId)
          .collection('messages')
          .orderBy('sentAt', descending: true)
          .limit(200)
          .snapshots()
          .map(
            (snapshot) => snapshot.docs
                .map((document) => _messageFrom(document, conversationId))
                .toList().reversed.toList(),
          );

  @override
  Future<void> sendDirectMessage({
    required AppUser sender,
    required AppUser recipient,
    required String body,
  }) async {
    final normalized = body.trim();
    if (normalized.isEmpty) {
      return;
    }
    if (normalized.runes.length > 300) {
      throw StateError('لا يمكن أن تتجاوز الرسالة الخاصة 300 حرفاً.');
    }
    final conversationId = socialConversationId(sender.id, recipient.id);
    final friendshipReference = _friendships.doc(conversationId);
    final conversationReference = _conversations.doc(conversationId);
    final messageReference = conversationReference.collection('messages').doc();
    await _firestore.runTransaction((transaction) async {
      // Parallelize all 5 transaction reads in a single network burst.
      final results = await Future.wait([
        transaction.get(friendshipReference),
        transaction.get(_users.doc(recipient.id)),
        transaction.get(_users.doc(sender.id).collection('blockedUsers').doc(recipient.id)),
        transaction.get(_users.doc(recipient.id).collection('blockedUsers').doc(sender.id)),
        transaction.get(conversationReference),
      ]);
      final friendship = results[0];
      final recipientProfile = results[1];
      final senderBlocked = results[2];
      final recipientBlocked = results[3];
      final previousConversation = results[4];

      final recipientPrivacy =
          recipientProfile.data()?['messagePrivacy'] as String? ??
          PlayerPrivacy.everyone.name;
      if ((!friendship.exists || friendship.data()?['status'] != 'accepted') &&
          recipientPrivacy == PlayerPrivacy.friendsOnly.name) {
        throw StateError('لا يمكن المراسلة قبل قبول الصداقة.');
      }
      if (_isBlockDocumentActive(senderBlocked, now: _blockNow()) ||
          _isBlockDocumentActive(recipientBlocked, now: _blockNow())) {
        throw StateError('لا يمكنك إرسال رسالة إلى هذا المستخدم.');
      }
      final recipientPresence =
          recipientProfile.data()?['presence'] as String?;
      final isRecipientOnline = recipientPresence == 'online' ||
          recipient.presence == Presence.online;
      transaction.set(messageReference, {
        'senderId': sender.id,
        'recipientId': recipient.id,
        'senderDisplayName': sender.displayName,
        'body': normalized,
        'isDelivered': isRecipientOnline,
        'isRead': false,
        'isListened': false,
        'sentAt': FieldValue.serverTimestamp(),
        if (isRecipientOnline) 'deliveredAt': FieldValue.serverTimestamp(),
      });
      final sortedParticipants = [sender.id, recipient.id]..sort();
      final previousData = previousConversation.data();
      final previousUnread = Map<String, dynamic>.from(
        previousData?['unreadFor'] as Map? ?? const <String, dynamic>{},
      );
      final currentRecipientUnread =
          (previousUnread[recipient.id] as num? ?? 0).toInt();
      final updatedUnread = <String, dynamic>{
        ...previousUnread,
        sender.id: 0,
        recipient.id: currentRecipientUnread + 1,
      };

      // أحدث رسالتين، كل واحدة بجهتها، ليُعرض في القائمة سطران لا سطر واحد.
      // نبنيها من **القراءة السابقة** (المعاملة تضمن عدم تغيّر الوثيقة) فلا
      // نحتاج قراءة إضافية لكل رسالة جديدة.
      //
      // لماذا لا نقرأ آخر رسالتين من مجموعة الرسائل عند العرض؟ لأن ذلك يعني
      // استعلاماً (وربما استعلامين) لكل محادثة في القائمة — عشرة أصدقاء =
      // عشرون قراءة عند كل فتح للرسائل. تخزينهما على الوثيقة يكلّف صفراً.
      final recentMessages = _appendRecentMessage(
        previousData?['recentMessages'],
        body: normalized,
        senderId: sender.id,
        sentAt: DateTime.now().toUtc(),
      );

      transaction.set(
        conversationReference,
        {
          'participants': previousData?['participants'] ?? sortedParticipants,
          'profiles': {
            sender.id: _publicUserData(sender),
            recipient.id: _publicUserData(recipient),
          },
          'lastMessage': normalized,
          'recentMessages': recentMessages,
          'updatedAt': FieldValue.serverTimestamp(),
          'unreadFor': updatedUnread,
        },
        SetOptions(merge: true),
      );
    });
    unawaited(
      _notificationTrigger.trigger(
        type: 'directMessage',
        parentId: conversationId,
        documentId: messageReference.id,
      ),
    );
  }

  @override
  Future<void> sendVoiceMessage({
    required AppUser sender,
    required AppUser recipient,
    required List<int> audioBytes,
    required int durationMs,
  }) async {
    final conversationId = socialConversationId(sender.id, recipient.id);
    final friendshipReference = _friendships.doc(conversationId);
    final conversationReference = _conversations.doc(conversationId);
    final messageReference = conversationReference.collection('messages').doc();

    // تشغيل حفظ النسخة المحلية بالتزامن مع الرفع إلى السحابة لعدم إضاعة أي وقت
    //
    // **والعميل يُغلق في نهاية الدالة لا بعد الرفع:** كان `whenComplete(dispose)`
    // يُغلق العميل بمجرّد انتهاء الرفع، فتصير محاولة حذف المقطع عند فشل
    // المعاملة (أدناه) على عميل مغلق — أي لا تحذف شيئاً.
    final voiceClient = VoiceMessageClient();
    try {
      final uploadFuture = voiceClient.upload(
        messageId: messageReference.id,
        recipientId: recipient.id,
        audioBytes: audioBytes,
        durationMs: durationMs,
      );
      final localSaveFuture = VoiceStorageService.saveLocalVoiceBytes(
        messageReference.id,
        audioBytes,
      );

      final uploadResult = await uploadFuture;
      unawaited(localSaveFuture);

      await _firestore.runTransaction((transaction) async {
        // قراءة كل وثائق المعاملة بالتوازي في حزمة شبكية واحدة
        final results = await Future.wait([
          transaction.get(friendshipReference),
          transaction.get(_users.doc(recipient.id)),
          transaction.get(_users.doc(sender.id).collection('blockedUsers').doc(recipient.id)),
          transaction.get(_users.doc(recipient.id).collection('blockedUsers').doc(sender.id)),
          transaction.get(conversationReference),
        ]);
        final friendship = results[0];
        final recipientProfile = results[1];
        final senderBlocked = results[2];
        final recipientBlocked = results[3];
        final previousConversation = results[4];

        final recipientPrivacy =
            recipientProfile.data()?['messagePrivacy'] as String? ??
            PlayerPrivacy.everyone.name;
        if ((!friendship.exists || friendship.data()?['status'] != 'accepted') &&
            recipientPrivacy == PlayerPrivacy.friendsOnly.name) {
          throw StateError('لا يمكن المراسلة قبل قبول الصداقة.');
        }
        if (_isBlockDocumentActive(senderBlocked, now: _blockNow()) ||
            _isBlockDocumentActive(recipientBlocked, now: _blockNow())) {
          throw StateError('لا يمكنك إرسال رسالة إلى هذا المستخدم.');
        }
        final recipientPresence =
            recipientProfile.data()?['presence'] as String?;
        final isRecipientOnline = recipientPresence == 'online' ||
            recipient.presence == Presence.online;
        transaction.set(messageReference, {
          'senderId': sender.id,
          'recipientId': recipient.id,
          'senderDisplayName': sender.displayName,
          'body': '🎤 رسالة صوتية',
          'type': 'voice',
          'audioUrl': uploadResult.url,
          'durationMs': uploadResult.durationMs,
          'isDelivered': isRecipientOnline,
          'isRead': false,
          'isListened': false,
          'sentAt': FieldValue.serverTimestamp(),
          if (isRecipientOnline) 'deliveredAt': FieldValue.serverTimestamp(),
        });
        final sortedParticipants = [sender.id, recipient.id]..sort();
        final previousData = previousConversation.data();
        final previousUnread = Map<String, dynamic>.from(
          previousData?['unreadFor'] as Map? ?? const <String, dynamic>{},
        );
        final currentRecipientUnread =
            (previousUnread[recipient.id] as num? ?? 0).toInt();
        final updatedUnread = <String, dynamic>{
          ...previousUnread,
          sender.id: 0,
          recipient.id: currentRecipientUnread + 1,
        };
        // ── معاينة صندوق الوارد: `recentMessages` لا `lastMessage` وحده ──────
        //
        // **العطل الذي يُغلق:** كانت هذه الدالة تكتب `lastMessage` فقط. وشاشة
        // صندوق الوارد (`messages_inbox_screen`) تقرأ `recentMessages` **أولاً**
        // وتتجاهل `lastMessage` متى كانت غير فارغة. فأي محادثة سبق فيها رسالة
        // نصية تبقى معاينتها سطراً نصياً قديماً إلى الأبد، ولا تظهر الرسالة
        // الصوتية فيها أبداً — بينما داخل المحادثة تُعرض وتُسمع طبيعية.
        //
        // **والفرق عن `sendDirectMessage` كان سطراً واحداً**، وهو نفس السطر
        // الموجود في النسخة الاختبارية `InMemorySocialRepository.sendVoiceMessage`
        // — أي أن الاختبار كان يمرّ على سلوك لا يحدث في الإنتاج.
        final recentMessages = _appendRecentMessage(
          previousData?['recentMessages'],
          body: '🎤 رسالة صوتية',
          senderId: sender.id,
          sentAt: DateTime.now().toUtc(),
        );

        transaction.set(
          conversationReference,
          {
            'participants': previousData?['participants'] ?? sortedParticipants,
            'profiles': {
              sender.id: _publicUserData(sender),
              recipient.id: _publicUserData(recipient),
            },
            'lastMessage': '🎤 رسالة صوتية',
            'recentMessages': recentMessages,
            'updatedAt': FieldValue.serverTimestamp(),
            'unreadFor': updatedUnread,
          },
          SetOptions(merge: true),
        );
      });
      unawaited(
        _notificationTrigger.trigger(
          type: 'directMessage',
          parentId: conversationId,
          documentId: messageReference.id,
        ),
      );
    } catch (_) {
      // ── الرسالة الفاشلة لا تترك مقطعاً ───────────────────────────────
      //
      // **العطل الذي يُغلق:** الرفع يسبق المعاملة، لأن المعاملة تحتاج رابطاً
      // جاهزاً. فإن رفضت المعاملة (لا صداقة مقبولة، حظر، تعارض) لم توجد
      // رسالة تشير إلى المقطع، وبقي على الخادم **سبعة أيام** يُقرأ بلا
      // مصادقة، وفي مجلد التطبيق المحلي بلا حدّ. أي أن كل محاولة إرسال
      // مرفوضة كانت تترك تسجيلاً صوتياً كاملاً خلفها.
      await VoiceStorageService.deleteLocalVoice(messageReference.id);
      await voiceClient.delete(messageId: messageReference.id);
      rethrow;
    } finally {
      voiceClient.dispose();
    }
  }

  @override
  Future<void> deleteConversation({
    required String conversationId,
    required String userId,
    required String otherUserId,
  }) async {
    // **المعرّفات تُجمع أولاً، والحذف الخادمي بعده، والملفات آخراً.**
    //
    // **العطل الذي يُغلق:** كان الجمع يجري **بعد** نداء الخادم. والخادم
    // (`social_moderation.js`) يحذف وثائق الرسائل — وفي حذف المحادثة يحذف
    // وثيقة `conversations/{id}` نفسها. فالاستعلام التالي يعود بـ**صفر**
    // وثيقة (أو بـ`permission-denied` بعد أن ذهبت الوثيقة الأب)، فتصير
    // قائمة المعرّفات فارغة **دائماً** ولا يُحذف ملف محلي واحد. أي أن
    // «حذف المحادثة» كان يمسح كل شيء إلا الصوت على الجهاز — وهو بالضبط
    // ما جاء الإصلاح السابق ليمنعه، فجاء الترتيب فأبطله بصمت.
    final localVoiceIds = await _collectLocalVoiceIdsIn(conversationId);
    await SocialModerationClient().execute(
      action: SocialModerationAction.deleteConversation,
      otherUserId: otherUserId,
    );
    // **ومقاطع المحادثة المحلية تُحذف معها.** الخادم يمسح وثائق الرسائل
    // ومقاطع `VOICE_MESSAGES`، والجهاز يحتفظ بنسخها إلى الأبد — فتبقى
    // المحادثة المحذوفة قابلة للسماع من مخزن التطبيق.
    await _deleteLocalVoices(localVoiceIds);
  }

  @override
  Future<void> deleteVoiceMessages({
    required String conversationId,
    required String userId,
    required String otherUserId,
  }) async {
    // **ومقاطع هذه المحادثة وحدها.**
    //
    // كان السطر هنا `deleteAllLocalVoices()` — يحذف **كل** مقاطع الجهاز:
    // محادثة أخرى، ومقطعاً جارٍ تشغيله، وتسجيلات لم تُرسل. والمستخدم طلب
    // حذف الرسائل الصوتية **من محادثة واحدة**، فدفع الثمن في مكان آخر.
    final localVoiceIds = await _collectLocalVoiceIdsIn(conversationId);
    await SocialModerationClient().execute(
      action: SocialModerationAction.deleteVoiceMessages,
      otherUserId: otherUserId,
    );
    await _deleteLocalVoices(localVoiceIds);
  }

  /// معرّفات الرسائل الصوتية في محادثة — **قبل** أن يمسحها الخادم.
  ///
  /// **ولماذا استعلامان:** شرط الرسالة الصوتية في النموذج هو
  /// `type == 'voice'` **أو** وجود `audioUrl` (`DirectMessage.isVoice`)،
  /// لأن الرسائل القديمة كُتبت قبل إضافة `type`. والاعتماد على أحدهما يترك
  /// النصف الآخر من المقاطع على الجهاز.
  ///
  /// **ولا يرمي عند تعذّره:** فهرس ناقص أو `permission-denied` يعني أن
  /// الملفات المحلية تبقى — وهي زائدة بحجمها، لا عطل يستحقّ منع الحذف.
  Future<Set<String>> _collectLocalVoiceIdsIn(String conversationId) async {
    final collection = _conversations.doc(conversationId).collection('messages');
    final ids = <String>{};
    for (final query in <Query<Map<String, dynamic>>>[
      collection.where('type', isEqualTo: 'voice'),
      collection.where('audioUrl', isGreaterThan: ''),
    ]) {
      try {
        final snapshot = await query.get();
        for (final document in snapshot.docs) {
          ids.add(document.id);
        }
      } catch (_) {
        // فهرس ناقص أو تعذّر قراءة — الملف المحلي يبقى، ولا شيء يتعطّل.
      }
    }
    return ids;
  }

  /// يحذف نسخاً محلية بمعرّفاتها. لا يعتمد على Firestore، فلا يتأثر بما حذفه
  /// الخادم للتوّ.
  Future<void> _deleteLocalVoices(Set<String> messageIds) async {
    for (final id in messageIds) {
      await VoiceStorageService.deleteLocalVoice(id);
    }
  }

  @override
  Future<void> deleteTextMessages({
    required String conversationId,
    required String userId,
    required String otherUserId,
  }) => SocialModerationClient().execute(
    action: SocialModerationAction.deleteTextMessages,
    otherUserId: otherUserId,
  );

  @override
  Future<void> deleteMessagesForBoth({
    required String conversationId,
    required String userId,
    required String otherUserId,
    required List<String> messageIds,
  }) async {
    final ids = messageIds.where((id) => id.trim().isNotEmpty).toList();
    if (ids.isEmpty) return;
    await SocialModerationClient().execute(
      action: SocialModerationAction.deleteMessagesForBoth,
      otherUserId: otherUserId,
      messageIds: ids,
    );
    await _deleteLocalVoices(ids.toSet());
  }

  @override
  Future<void> deleteMessagesForMe({
    required String conversationId,
    required String userId,
    required String otherUserId,
    required List<String> messageIds,
  }) async {
    final ids = messageIds.where((id) => id.trim().isNotEmpty).toList();
    if (ids.isEmpty) return;
    await SocialModerationClient().execute(
      action: SocialModerationAction.deleteMessagesForMe,
      otherUserId: otherUserId,
      messageIds: ids,
    );
    await _deleteLocalVoices(ids.toSet());
  }

  @override
  Future<void> markConversationRead({
    required String conversationId,
    required String userId,
  }) async {
    try {
      await _firestore.runTransaction((transaction) async {
        final reference = _conversations.doc(conversationId);
        final snapshot = await transaction.get(reference);
        if (!snapshot.exists) return;
        final data = snapshot.data();
        final unread = Map<String, dynamic>.from(
          data?['unreadFor'] as Map? ?? const <String, dynamic>{},
        );
        if ((unread[userId] as num? ?? 0) == 0) return;
        unread[userId] = 0;
        transaction.update(reference, {
          'unreadFor': unread,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
    } catch (_) {}
  }

  @override
  Future<void> markMessageDelivered({
    required String conversationId,
    required String messageId,
  }) async {
    try {
      final messageRef = _conversations
          .doc(conversationId)
          .collection('messages')
          .doc(messageId);
      await messageRef.update({
        'isDelivered': true,
        'deliveredAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  @override
  Future<void> markConversationDelivered({
    required String conversationId,
    required String recipientId,
  }) async {
    try {
      final query = await _conversations
          .doc(conversationId)
          .collection('messages')
          .where('recipientId', isEqualTo: recipientId)
          .where('isDelivered', isEqualTo: false)
          .limit(50)
          .get();
      if (query.docs.isEmpty) return;
      final batch = _firestore.batch();
      for (final doc in query.docs) {
        batch.update(doc.reference, {
          'isDelivered': true,
          'deliveredAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    } catch (_) {}
  }

  @override
  Future<void> markMessageRead({
    required String conversationId,
    required String messageId,
  }) async {
    try {
      final messageRef = _conversations
          .doc(conversationId)
          .collection('messages')
          .doc(messageId);
      await messageRef.update({
        'isRead': true,
        'isDelivered': true,
        'readAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  @override
  Future<void> markVoiceMessageListened({
    required String conversationId,
    required String messageId,
  }) async {
    try {
      final messageRef = _conversations
          .doc(conversationId)
          .collection('messages')
          .doc(messageId);
      await messageRef.update({
        'isListened': true,
        'isRead': true,
        'isDelivered': true,
        'listenedAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {}
  }

  Friendship _friendshipFrom(
    DocumentSnapshot<Map<String, dynamic>> document,
    String userId,
  ) {
    final data = document.data()!;
    final participants = List<String>.from(
      data['participants'] as List? ?? const [],
    );
    final otherUserId = participants.firstWhere(
      (participant) => participant != userId,
      orElse: () => userId,
    );
    final profiles = Map<String, dynamic>.from(
      data['profiles'] as Map<String, dynamic>? ?? const <String, dynamic>{},
    );
    final peer = _userFromMap(otherUserId, profiles[otherUserId] as Map?);
    final status = data['status'] as String? ?? 'rejected';
    // **الحظر المنتهي ليس حظراً:** وثيقة الصداقة تُنظَّف على الخادم في المِكنسة
    // كل ٥ دقائق، وقبل ذلك تمرّ نافذة يرى فيها العميل `blocked` بلا سبب.
    // وقراءة الانتهاء هنا تُقارب السلوك فوراً بلا انتظار الكرون.
    final blockExpired = isFriendshipBlockExpired(data, now: _blockNow());
    final mappedStatus = switch (status) {
      'accepted' => FriendshipStatus.accepted,
      'blocked' when blockExpired => FriendshipStatus.rejected,
      'blocked' when data['blockedBy'] == userId => FriendshipStatus.blocked,
      'blocked' => FriendshipStatus.blockedByOther,
      'pending' when data['requestedBy'] == userId => FriendshipStatus.sent,
      'pending' => FriendshipStatus.received,
      _ => FriendshipStatus.rejected,
    };
    return Friendship(
      requestId: document.id,
      user: peer,
      status: mappedStatus,
      createdAt: _date(data['createdAt']),
    );
  }

  DirectConversation _conversationFrom(
    DocumentSnapshot<Map<String, dynamic>> document,
    String userId,
  ) {
    final data = document.data()!;
    final participants = List<String>.from(
      data['participants'] as List? ?? const [],
    );
    final otherUserId = participants.firstWhere(
      (participant) => participant != userId,
      orElse: () => userId,
    );
    final profiles = Map<String, dynamic>.from(
      data['profiles'] as Map<String, dynamic>? ?? const <String, dynamic>{},
    );
    final unread = Map<String, dynamic>.from(
      data['unreadFor'] as Map<String, dynamic>? ?? const <String, dynamic>{},
    );
    return DirectConversation.fromData(
      id: document.id,
      peer: _userFromMap(otherUserId, profiles[otherUserId] as Map?),
      viewerId: userId,
      data: {
        ...data,
        'unreadCount': (unread[userId] as num? ?? 0).toInt(),
      },
    );
  }

  DirectMessage _messageFrom(
    DocumentSnapshot<Map<String, dynamic>> document,
    String conversationId,
  ) {
    return DirectMessage.fromData(
      id: document.id,
      conversationId: conversationId,
      data: document.data() ?? const <String, dynamic>{},
    );
  }
}

class InMemorySocialRepository implements SocialRepository {
  final Map<String, Map<String, dynamic>> _friendships = {};
  final Map<String, List<DirectMessage>> _messages = {};
  final Map<String, Map<String, dynamic>> _conversations = {};
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _lastTickUs = 0;

  DateTime _nextTimestamp() {
    final nowUs = DateTime.now().toUtc().microsecondsSinceEpoch;
    _lastTickUs = nowUs > _lastTickUs ? nowUs : _lastTickUs + 1000;
    return DateTime.fromMicrosecondsSinceEpoch(_lastTickUs, isUtc: true);
  }

  BlockRelationState _blockStateFor(String userId, String otherUserId) {
    final existing = _relationFor(userId, otherUserId);
    if (existing?.status == FriendshipStatus.blocked) {
      return const BlockRelationState(blockedByMe: true);
    }
    if (existing?.status == FriendshipStatus.blockedByOther) {
      return const BlockRelationState(blockedByOther: true);
    }
    return const BlockRelationState();
  }

  @override
  Stream<BlockRelationState> watchBlockRelation({
    required String userId,
    required String otherUserId,
  }) async* {
    yield _blockStateFor(userId, otherUserId);
    await for (final _ in _changes.stream) {
      yield _blockStateFor(userId, otherUserId);
    }
  }

  @override
  Future<bool> hasActiveBlock({
    required String userId,
    required String otherUserId,
  }) async => _blockStateFor(userId, otherUserId).isAnyBlocked;

  @override
  Stream<List<Friendship>> watchFriendships(String userId) async* {
    yield _relationsFor(userId);
    await for (final _ in _changes.stream) {
      yield _relationsFor(userId);
    }
  }

  @override
  Stream<Friendship?> watchFriendship({
    required String userId,
    required String otherUserId,
  }) async* {
    yield _relationFor(userId, otherUserId);
    await for (final _ in _changes.stream) {
      yield _relationFor(userId, otherUserId);
    }
  }

  @override
  Future<void> sendFriendRequest({
    required AppUser requester,
    required AppUser recipient,
  }) async {
    final id = socialConversationId(requester.id, recipient.id);
    final existing = _friendships[id];
    if (existing != null) {
      if (existing['status'] == 'blocked' || existing['blockedBy'] != null) {
        throw StateError('لا يمكن إرسال طلب صداقة إلى هذا اللاعب بسبب الحظر.');
      }
      if (existing['status'] == 'accepted') {
        throw StateError('هذا اللاعب موجود بالفعل في قائمة أصدقائك.');
      }
      if (existing['status'] == 'pending' && existing['requestedBy'] == requester.id) {
        throw StateError('تم إرسال طلب صداقة سابقاً.');
      }
    }
    // Simulate global blockedUsers check via friendships blocked entries.
    final blockedEntries = _friendships.values.where(
      (f) => f['status'] == 'blocked' && f['blockedBy'] != null,
    );
    for (final entry in blockedEntries) {
      final participants = entry['participants'] as List;
      if (participants.contains(requester.id) && participants.contains(recipient.id)) {
        throw StateError('لا يمكن إرسال طلب صداقة إلى هذا اللاعب بسبب الحظر.');
      }
    }
    _friendships[id] = {
      'participants': [requester.id, recipient.id],
      'requestedBy': requester.id,
      'requestedTo': recipient.id,
      'status': 'pending',
      'profiles': {
        requester.id: _publicUserData(requester),
        recipient.id: _publicUserData(recipient),
      },
      'createdAt': DateTime.now().toUtc(),
      'blockedBy': null,
    };
    _changes.add(null);
  }

  @override
  Future<void> acceptFriendRequest({
    required String requestId,
    required String recipientId,
  }) async {
    _friendships[requestId]?['status'] = 'accepted';
    _changes.add(null);
  }

  @override
  Future<void> rejectFriendRequest({
    required String requestId,
    required String recipientId,
  }) async {
    _friendships[requestId]?['status'] = 'rejected';
    _changes.add(null);
  }

  @override
  Future<void> cancelFriendRequest({
    required String requestId,
    required String requesterId,
  }) async {
    final relation = _friendships[requestId];
    if (relation?['status'] == 'pending' &&
        relation?['requestedBy'] == requesterId) {
      relation!['status'] = 'rejected';
      _changes.add(null);
    }
  }

  @override
  Future<void> removeFriend({
    required String requestId,
    required String userId,
    required String otherUserId,
  }) async {
    if (_friendships[requestId]?['status'] == 'accepted') {
      _friendships[requestId]!['status'] = 'rejected';
      _deleteConversation(socialConversationId(userId, otherUserId));
      _changes.add(null);
    }
  }

  @override
  Future<void> blockUser({
    required AppUser blocker,
    required AppUser blocked,
    required BlockDuration duration,
  }) async {
    final id = socialConversationId(blocker.id, blocked.id);
    // المدّة تُخزَّن كما تُخزَّن في Firestore: الاسم الإنجليزي، و`null`
    // للدائم. وحفظها هنا يجعل النسخة في الذاكرة تحمل الفرق نفسه الذي تحمله
    // النسخة الحقيقية — وإلا اختُبر سلوك غير السلوك.
    _friendships[id] = {
      'participants': [blocker.id, blocked.id],
      'requestedBy': blocker.id,
      'requestedTo': blocked.id,
      'status': 'blocked',
      'blockedBy': blocker.id,
      'blockDuration': duration.storageKey,
      'blockExpiresAt': duration.expiresAtFrom(DateTime.now().toUtc()),
      'profiles': {
        blocker.id: _publicUserData(blocker),
        blocked.id: _publicUserData(blocked),
      },
      'createdAt': DateTime.now().toUtc(),
    };
    _deleteConversation(id);
    _changes.add(null);
  }

  @override
  Future<void> unblockUser({
    required String requestId,
    required String blockerId,
  }) async {
    _friendships[requestId]?['status'] = 'rejected';
    _changes.add(null);
  }

  @override
  Stream<List<DirectConversation>> watchConversations(String userId) async* {
    yield _conversationsFor(userId);
    await for (final _ in _changes.stream) {
      yield _conversationsFor(userId);
    }
  }

  @override
  Stream<List<DirectMessage>> watchMessages(String conversationId) async* {
    yield _messages[conversationId] ?? const [];
    await for (final _ in _changes.stream) {
      yield _messages[conversationId] ?? const [];
    }
  }

  @override
  Future<void> sendDirectMessage({
    required AppUser sender,
    required AppUser recipient,
    required String body,
  }) async {
    final id = socialConversationId(sender.id, recipient.id);
    final friendship = _friendships[id];
    if (friendship?['status'] != 'accepted') {
      throw StateError('لا يمكن المراسلة قبل قبول الصداقة.');
    }
    final normalized = body.trim();
    if (normalized.isEmpty) {
      return;
    }
    if (normalized.runes.length > 300) {
      throw StateError('لا يمكن أن تتجاوز الرسالة الخاصة 300 حرفاً.');
    }
    final conversation = _conversations.putIfAbsent(
      id,
      () => {
        'participants': [sender.id, recipient.id],
        'profiles': {
          sender.id: _publicUserData(sender),
          recipient.id: _publicUserData(recipient),
        },
        'unreadFor': <String, int>{sender.id: 0, recipient.id: 0},
      },
    );
    final unread = Map<String, int>.from(
      conversation['unreadFor'] as Map<String, int>? ?? const <String, int>{},
    );
    unread[sender.id] = 0;
    unread[recipient.id] = (unread[recipient.id] ?? 0) + 1;
    final sentAt = _nextTimestamp();
    conversation['lastMessage'] = normalized;
    conversation['updatedAt'] = sentAt;
    conversation['unreadFor'] = unread;
    conversation['recentMessages'] = _appendRecentMessage(
      conversation['recentMessages'],
      body: normalized,
      senderId: sender.id,
      sentAt: sentAt,
    );
    _messages
        .putIfAbsent(id, () => [])
        .add(
          DirectMessage(
            id: sentAt.microsecondsSinceEpoch.toString(),
            conversationId: id,
            senderId: sender.id,
            recipientId: recipient.id,
            senderDisplayName: sender.displayName,
            body: normalized,
            sentAt: sentAt,
            isDelivered: recipient.presence == Presence.online,
          ),
        );
    _changes.add(null);
  }

  @override
  Future<void> sendVoiceMessage({
    required AppUser sender,
    required AppUser recipient,
    required List<int> audioBytes,
    required int durationMs,
  }) async {
    final id = socialConversationId(sender.id, recipient.id);
    final friendship = _friendships[id];
    if (friendship?['status'] != 'accepted') {
      throw StateError('لا يمكن المراسلة قبل قبول الصداقة.');
    }
    final conversation = _conversations.putIfAbsent(
      id,
      () => {
        'participants': [sender.id, recipient.id],
        'profiles': {
          sender.id: _publicUserData(sender),
          recipient.id: _publicUserData(recipient),
        },
        'unreadFor': <String, int>{sender.id: 0, recipient.id: 0},
      },
    );
    final unread = Map<String, int>.from(
      conversation['unreadFor'] as Map<String, int>? ?? const <String, int>{},
    );
    unread[sender.id] = 0;
    unread[recipient.id] = (unread[recipient.id] ?? 0) + 1;
    final sentAt = _nextTimestamp();
    conversation['lastMessage'] = '🎤 رسالة صوتية';
    conversation['updatedAt'] = sentAt;
    conversation['unreadFor'] = unread;
    conversation['recentMessages'] = _appendRecentMessage(
      conversation['recentMessages'],
      body: '🎤 رسالة صوتية',
      senderId: sender.id,
      sentAt: sentAt,
    );
    final msgId = sentAt.microsecondsSinceEpoch.toString();
    _messages
        .putIfAbsent(id, () => [])
        .add(
          DirectMessage(
            id: msgId,
            conversationId: id,
            senderId: sender.id,
            recipientId: recipient.id,
            senderDisplayName: sender.displayName,
            body: '🎤 رسالة صوتية',
            sentAt: sentAt,
            type: 'voice',
            audioUrl:
                'https://gameplanet-agora-token.oussamma6767.workers.dev/v1/voice-messages/$msgId.m4a',
            durationMs: durationMs,
            isDelivered: recipient.presence == Presence.online,
          ),
        );
    _changes.add(null);
  }

  @override
  Future<void> markConversationRead({
    required String conversationId,
    required String userId,
  }) async {
    final conversation = _conversations[conversationId];
    if (conversation == null) {
      return;
    }
    final unread = Map<String, int>.from(
      conversation['unreadFor'] as Map<String, int>? ?? const <String, int>{},
    );
    if ((unread[userId] ?? 0) == 0) return;
    unread[userId] = 0;
    conversation['unreadFor'] = unread;
    conversation['updatedAt'] = DateTime.now().toUtc();
    _changes.add(null);
  }

  List<Friendship> _relationsFor(String userId) => _friendships.entries
      .where((entry) => (entry.value['participants'] as List).contains(userId))
      .map((entry) => _relationFrom(entry.key, entry.value, userId))
      .toList();

  Friendship? _relationFor(String userId, String otherUserId) {
    final id = socialConversationId(userId, otherUserId);
    final data = _friendships[id];
    return data == null ? null : _relationFrom(id, data, userId);
  }

  void _deleteConversation(String conversationId) {
    _messages.remove(conversationId);
    _conversations.remove(conversationId);
  }

  @override
  Future<void> markMessageDelivered({
    required String conversationId,
    required String messageId,
  }) async {
    final list = _messages[conversationId];
    if (list != null) {
      final idx = list.indexWhere((m) => m.id == messageId);
      if (idx != -1 && !list[idx].isDelivered) {
        list[idx] = list[idx].copyWith(isDelivered: true);
        _changes.add(null);
      }
    }
  }

  @override
  Future<void> markConversationDelivered({
    required String conversationId,
    required String recipientId,
  }) async {
    final list = _messages[conversationId];
    if (list != null) {
      bool changed = false;
      for (var i = 0; i < list.length; i++) {
        if (list[i].recipientId == recipientId && !list[i].isDelivered) {
          list[i] = list[i].copyWith(isDelivered: true);
          changed = true;
        }
      }
      if (changed) _changes.add(null);
    }
  }

  @override
  Future<void> markMessageRead({
    required String conversationId,
    required String messageId,
  }) async {
    final list = _messages[conversationId];
    if (list != null) {
      final idx = list.indexWhere((m) => m.id == messageId);
      if (idx != -1 && (!list[idx].isRead || !list[idx].isDelivered)) {
        list[idx] = list[idx].copyWith(isRead: true, isDelivered: true);
        _changes.add(null);
      }
    }
  }

  @override
  Future<void> markVoiceMessageListened({
    required String conversationId,
    required String messageId,
  }) async {
    final list = _messages[conversationId];
    if (list != null) {
      final idx = list.indexWhere((m) => m.id == messageId);
      if (idx != -1 &&
          (!list[idx].isListened || !list[idx].isRead || !list[idx].isDelivered)) {
        list[idx] = list[idx].copyWith(
          isListened: true,
          isRead: true,
          isDelivered: true,
        );
        _changes.add(null);
      }
    }
  }

  @override
  Future<void> deleteConversation({
    required String conversationId,
    required String userId,
    required String otherUserId,
  }) async {
    _deleteConversation(conversationId);
    _changes.add(null);
  }

  @override
  Future<void> deleteVoiceMessages({
    required String conversationId,
    required String userId,
    required String otherUserId,
  }) async {
    _messages[conversationId]?.removeWhere((msg) => msg.isVoice);
    _dropConversationIfEmpty(conversationId);
    _refreshConversationPreview(conversationId);
    _changes.add(null);
  }

  @override
  Future<void> deleteTextMessages({
    required String conversationId,
    required String userId,
    required String otherUserId,
  }) async {
    _messages[conversationId]?.removeWhere((msg) => !msg.isVoice);
    _dropConversationIfEmpty(conversationId);
    _refreshConversationPreview(conversationId);
    _changes.add(null);
  }

  @override
  Future<void> deleteMessagesForBoth({
    required String conversationId,
    required String userId,
    required String otherUserId,
    required List<String> messageIds,
  }) async {
    final targetIds = messageIds.toSet();
    final list = _messages[conversationId];
    if (list == null || targetIds.isEmpty) return;
    final targets = list.where((m) => targetIds.contains(m.id)).toList();
    if (targets.any((m) => m.senderId != userId)) {
      throw StateError('لا يمكنك حذف رسالة الطرف الآخر من عند الطرفين.');
    }
    var deletedUnreadOther = 0;
    for (final msg in targets) {
      if (!msg.isRead && !msg.isDeletedFor(otherUserId)) {
        deletedUnreadOther += 1;
      }
      if (msg.isVoice) {
        await VoiceStorageService.deleteLocalVoice(msg.id);
      }
    }
    list.removeWhere((m) => targetIds.contains(m.id));
    final conv = _conversations[conversationId];
    if (conv != null && deletedUnreadOther > 0) {
      final unread = Map<String, int>.from(
        conv['unreadFor'] as Map<String, int>? ?? const <String, int>{},
      );
      unread[otherUserId] =
          ((unread[otherUserId] ?? 0) - deletedUnreadOther).clamp(0, 999999);
      conv['unreadFor'] = unread;
    }
    _dropConversationIfEmpty(conversationId);
    _refreshConversationPreview(conversationId);
    _changes.add(null);
  }

  @override
  Future<void> deleteMessagesForMe({
    required String conversationId,
    required String userId,
    required String otherUserId,
    required List<String> messageIds,
  }) async {
    final targetIds = messageIds.toSet();
    final list = _messages[conversationId];
    if (list == null || targetIds.isEmpty) return;
    var deletedUnreadForMe = 0;
    var physicallyDeleted = 0;
    for (var i = 0; i < list.length; i++) {
      final msg = list[i];
      if (!targetIds.contains(msg.id)) continue;
      if (!msg.isDeletedFor(userId) && msg.senderId != userId && !msg.isRead) {
        deletedUnreadForMe += 1;
      }
      final nextDeletedFor = <String>{...msg.deletedFor, userId};
      list[i] = msg.copyWith(deletedFor: Set.unmodifiable(nextDeletedFor));
    }
    final conv = _conversations[conversationId];
    final participants = conv != null
        ? List<String>.from(conv['participants'] as List)
        : [userId, otherUserId];
    list.removeWhere((msg) {
      final remove = participants.every(msg.deletedFor.contains);
      if (remove) physicallyDeleted += 1;
      return remove;
    });
    for (final id in targetIds) {
      await VoiceStorageService.deleteLocalVoice(id);
    }
    if (conv != null && deletedUnreadForMe > 0) {
      final unread = Map<String, int>.from(
        conv['unreadFor'] as Map<String, int>? ?? const <String, int>{},
      );
      unread[userId] =
          ((unread[userId] ?? 0) - deletedUnreadForMe).clamp(0, 999999);
      conv['unreadFor'] = unread;
    }
    _dropConversationIfEmpty(conversationId);
    _refreshConversationPreview(
      conversationId,
      updateSharedPreview: physicallyDeleted > 0,
      forceAsOfUid: userId,
    );
    _changes.add(null);
  }

  /// **نفس عقد الـWorker** (`deleteConversation` هناك): حذف الرسائل لا يُخرج
  /// الطرف من قائمة «الرسائل الخاصة» — الذي يُخرجه هو **حذف وثيقة المحادثة**،
  /// لأن القائمة استعلام على `participants` لا على الرسائل.
  ///
  /// ووجودها هنا ليس ترفاً: `socialRepositoryProvider` يعود إلى هذا البديل حين
  /// لا يكون Firebase جاهزاً، فلو خالف الإنتاج لمرّ فحصٌ أخضر على سلوك لا
  /// يوجد في التطبيق — أو أسوأ، لأبلغ عن عطل لا وجود له.
  void _dropConversationIfEmpty(String conversationId) {
    final messages = _messages[conversationId];
    if (messages != null && messages.isNotEmpty) return;
    _conversations.remove(conversationId);
  }

  /// **ونفس عقد تصحيح المعاينة أيضاً:** حذف الرسائل لا يُحدّث `lastMessage`
  /// و`recentMessages` (يكتبهما الإرسال وحده)، فتبقى القائمة تعرض رسائل
  /// محذوفة كآخر ما قيل — والحذف «نجح». تُبنى هنا من `_messages` الباقية.
  ///
  /// والترتيب **بترتيب الإدراج معكوساً لا بترتيب `sentAt`**: القائمة تُبنى
  /// بالإضافة في التسلسل الزمني، وساعة النظام الخشنة (دقّة المللي ثانية على
  /// ويندوز) تُنتج رسائل بنفس الطابع الزمني فيتساوى الاثنان ويصير الترتيب
  /// عشوائياً. وترتيب الإدراج دقيق أبداً.
  void _refreshConversationPreview(
    String conversationId, {
    bool updateSharedPreview = true,
    String? forceAsOfUid,
  }) {
    final conversation = _conversations[conversationId];
    if (conversation == null) return;
    final all = _messages[conversationId] ?? const <DirectMessage>[];
    final newest = all.reversed.take(kConversationPreviewLimit).toList();
    if (updateSharedPreview) {
      conversation['lastMessage'] = newest.isEmpty ? '' : newest.first.body;
      conversation['recentMessages'] = [
        for (final message in newest)
          <String, dynamic>{
            'body': message.body,
            'senderId': message.senderId,
            'sentAt': message.sentAt,
          },
      ];
    }

    final sharedRecent = ConversationPreview.listFrom(
      conversation['recentMessages'],
    );
    final sharedHeadSentAt =
        sharedRecent.isNotEmpty
            ? sharedRecent.first.sentAt
            : (newest.isNotEmpty ? newest.first.sentAt : null);
    final existingOverrides = Map<String, dynamic>.from(
      conversation['previewOverridesFor'] as Map? ?? const <String, dynamic>{},
    );
    final nextOverrides = <String, dynamic>{};
    final participants = List<String>.from(
      conversation['participants'] as List? ?? const [],
    );
    for (final participant in participants) {
      if (!all.any((msg) => msg.isDeletedFor(participant))) continue;
      final visible = all.where((msg) => !msg.isDeletedFor(participant)).toList();
      final visibleNewest =
          visible.reversed.take(kConversationPreviewLimit).toList();
      final prevEntry = existingOverrides[participant] as Map?;
      final prevAsOf = prevEntry?['asOf'] as DateTime?;
      final hiddenAll = visible.isEmpty;
      final asOf =
          (participant == forceAsOfUid ||
                  updateSharedPreview ||
                  (hiddenAll && participant != forceAsOfUid))
              ? sharedHeadSentAt
              : (prevAsOf ?? sharedHeadSentAt);
      nextOverrides[participant] = <String, dynamic>{
        'asOf': asOf,
        'hiddenAll': hiddenAll,
        'lastMessage': visibleNewest.isEmpty ? '' : visibleNewest.first.body,
        'recentMessages': [
          for (final message in visibleNewest)
            <String, dynamic>{
              'body': message.body,
              'senderId': message.senderId,
              'sentAt': message.sentAt,
            },
        ],
      };
    }
    conversation['previewOverridesFor'] = nextOverrides;
  }

  List<DirectConversation> _conversationsFor(String userId) {
    final conversations = _conversations.entries
        .where(
          (entry) => (entry.value['participants'] as List).contains(userId),
        )
        .map((entry) {
          final data = entry.value;
          final participants = List<String>.from(data['participants'] as List);
          final peerId = participants.firstWhere(
            (participant) => participant != userId,
          );
          final profiles = data['profiles'] as Map;
          final unread = Map<String, int>.from(
            data['unreadFor'] as Map<String, int>? ?? const <String, int>{},
          );
          return DirectConversation.fromData(
            id: entry.key,
            peer: _userFromMap(peerId, profiles[peerId] as Map?),
            viewerId: userId,
            data: {
              ...data,
              'unreadCount': unread[userId] ?? 0,
            },
          );
        })
        .where((conversation) => !conversation.isHiddenForViewer)
        .toList();
    return _deduplicateConversations(conversations);
  }

  Friendship _relationFrom(
    String id,
    Map<String, dynamic> data,
    String userId,
  ) {
    final otherUserId = (data['participants'] as List<String>).firstWhere(
      (id) => id != userId,
    );
    final peer = _userFromMap(
      otherUserId,
      (data['profiles'] as Map)[otherUserId] as Map?,
    );
    final status = data['status'] as String;
    // البديل في الذاكرة يجب أن يحكم بالانتهاء كما يحكم به الحقيقي، وإلا مرّ
    // فحصٌ أخضر على سلوك لا يوجد في الإنتاج.
    final blockExpired = isFriendshipBlockExpired(data, now: _blockNow());
    return Friendship(
      requestId: id,
      user: peer,
      status: status == 'accepted'
          ? FriendshipStatus.accepted
          : status == 'blocked' && blockExpired
          ? FriendshipStatus.rejected
          : status == 'blocked' && data['blockedBy'] == userId
          ? FriendshipStatus.blocked
          : status == 'blocked'
          ? FriendshipStatus.blockedByOther
          : status == 'pending' && data['requestedBy'] == userId
          ? FriendshipStatus.sent
          : status == 'pending'
          ? FriendshipStatus.received
          : FriendshipStatus.rejected,
      createdAt: data['createdAt'] as DateTime,
    );
  }
}

Map<String, dynamic> _publicUserData(AppUser user) => {
  'displayName': user.displayName,
  'handle': user.handle,
  'gender': user.gender.name,
  // `birthDate` لم يُعد يُنسخ إلى الملفات العامة: كان يُخزَّن في وثيقة الصداقة
  // والمحادثة ليُعرض للآخرين، والمطلوب ألا يظهر لأي شخص.
  'bio': user.bio,
  'country': user.country,
  'presence': user.presence.name,
  'messagePrivacy': user.messagePrivacy.name,
  'roomJoinPrivacy': user.roomJoinPrivacy.name,
  'callPrivacy': user.callPrivacy.name,
};

/// أقصى عدد رسائل محفوظة للمعاينة في قائمة المحادثات.
///
/// اثنتان لا واحدة: سطر واحد لا يُظهر الحوار، فيظنّ اللاعب أن الرد لم يصل
/// أو أن رسالته لم تُرسل. اثنتان تُظهر «ما قلته» و«ما قيل لك». ولماذا لا أكثر؟
/// لأن القائمة تُقرأ بقارئ الشاشة سطراً سطراً، وثلاث رسائل لكل صديق تجعل
/// التنقّل بين الأصدقاء مؤلماً بلا فائدة تُذكر.
const kConversationPreviewLimit = 2;

/// يُضيف رسالة إلى معاينة المحادثة ويُبقي أحدث [kConversationPreviewLimit]
/// فقط، مرتّبة من الأحدث إلى الأقدم.
///
/// الشكل المخزَّن بسيط عن عمد (`{body, senderId, sentAt}`) لا كائن `DirectMessage`
/// كامل: الوثيقة تُقرأ من كل مستمعي القائمة، وكل حقل زائد يُضاعف حجم القراءة.
/// الجهة (مُرسَلة/مستلمة) تُستنتج عند العرض بمقارنة `senderId` بالمستخدم
/// الحالي، فلا نحتاج تخزينها (وهي قابلة للكذب لو خزّناها لكل مستقبل).
List<Map<String, dynamic>> _appendRecentMessage(
  dynamic existing, {
  required String body,
  required String senderId,
  required DateTime sentAt,
}) {
  final entries = <Map<String, dynamic>>[];
  if (existing is List) {
    for (final item in existing) {
      if (item is Map) {
        entries.add(Map<String, dynamic>.from(item));
      }
    }
  }
  entries.insert(0, {
    'body': body,
    'senderId': senderId,
    'sentAt': Timestamp.fromDate(sentAt),
  });
  return entries.take(kConversationPreviewLimit).toList(growable: false);
}

AppUser _userFromMap(String userId, Map? raw) {
  final data = Map<String, dynamic>.from(raw ?? const <String, dynamic>{});
  return AppUser(
    id: userId,
    email: '',
    displayName: data['displayName'] as String? ?? 'مستخدم',
    handle: data['handle'] as String? ?? '',
    gender: Gender.values.firstWhere(
      (gender) => gender.name == data['gender'],
      orElse: () => Gender.preferNotToSay,
    ),
    bio: data['bio'] as String? ?? '',
    country: data['country'] as String? ?? '',
    presence: Presence.values.firstWhere(
      (presence) => presence.name == data['presence'],
      orElse: () => Presence.offline,
    ),
    messagePrivacy: PlayerPrivacy.values.firstWhere(
      (privacy) => privacy.name == data['messagePrivacy'],
      orElse: () => PlayerPrivacy.everyone,
    ),
    roomJoinPrivacy: PlayerPrivacy.values.firstWhere(
      (privacy) => privacy.name == data['roomJoinPrivacy'],
      orElse: () => PlayerPrivacy.everyone,
    ),
    callPrivacy: parseCallPrivacy(data['callPrivacy'] as String?),
  );
}

DateTime _date(Object? value) => value is Timestamp
    ? value.toDate()
    : value is DateTime
    ? value
    : DateTime.fromMillisecondsSinceEpoch(0);

List<DirectConversation> _deduplicateConversations(
  List<DirectConversation> list,
) {
  final Map<String, DirectConversation> byPeerId = {};
  for (final conv in list) {
    final existing = byPeerId[conv.peer.id];
    if (existing == null) {
      byPeerId[conv.peer.id] = conv;
    } else {
      final newest =
          conv.updatedAt.isAfter(existing.updatedAt) ? conv : existing;
      final older = identical(newest, conv) ? existing : conv;
      // `copyWith` لا بناء كائن جديد: البناء الجديد يسقط **كل** حقل لم يُذكر،
      // وهو ما وقع لـ`recentMessages` — ميزة كاملة تعمل في الكتابة والنموذج
      // والعرض، ويُسقطها سطر دمج واحد بلا أن يشكو شيء. و`copyWith` يحمل كل
      // حقل لا يُذكر، فحقلٌ يُضاف غداً يُحمَل بلا تعديل هنا.
      byPeerId[conv.peer.id] = newest.copyWith(
        lastMessage: newest.lastMessage.isNotEmpty
            ? newest.lastMessage
            : older.lastMessage,
        unreadCount: existing.unreadCount + conv.unreadCount,
        recentMessages: newest.recentMessages.isNotEmpty
            ? newest.recentMessages
            : older.recentMessages,
      );
    }
  }
  final result = byPeerId.values.toList();
  result.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  return result;
}
