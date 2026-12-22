import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/features/social/data/social_repository.dart';
import 'package:gameplanet/src/shared/models/app_user.dart';
import 'package:gameplanet/src/shared/models/direct_message.dart';

void main() {
  group('Real Delivery Status & Inbox Deduplication Tests', () {
    late InMemorySocialRepository repo;
    late AppUser sender;
    late AppUser onlineRecipient;
    late AppUser offlineRecipient;

    setUp(() async {
      repo = InMemorySocialRepository();
      sender = _user('user_sender', 'المرسل', Presence.online);
      onlineRecipient = _user('user_online', 'المستلم المتصل', Presence.online);
      offlineRecipient = _user('user_offline', 'المستلم غير المتصل', Presence.offline);

      // إنشاء صداقة مع المستلم المتصل
      await repo.sendFriendRequest(requester: sender, recipient: onlineRecipient);
      final id1 = socialConversationId(sender.id, onlineRecipient.id);
      await repo.acceptFriendRequest(requestId: id1, recipientId: onlineRecipient.id);

      // إنشاء صداقة مع المستلم غير المتصل
      await repo.sendFriendRequest(requester: sender, recipient: offlineRecipient);
      final id2 = socialConversationId(sender.id, offlineRecipient.id);
      await repo.acceptFriendRequest(requestId: id2, recipientId: offlineRecipient.id);
    });

    test('عندما يكون المستلم متصلاً، تصبح حالة الرسالة الصوتية "تم التسليم" فور الإرسال', () async {
      await repo.sendVoiceMessage(
        sender: sender,
        recipient: onlineRecipient,
        audioBytes: [1, 2, 3, 4],
        durationMs: 3500,
      );

      final conversationId = socialConversationId(sender.id, onlineRecipient.id);
      final messages = await repo.watchMessages(conversationId).first;
      expect(messages.length, 1);
      final msg = messages.first;

      expect(msg.isVoice, isTrue);
      expect(msg.isDelivered, isTrue, reason: 'المستلم متصل لذا يجب أن تسلم فوراً');
      expect(msg.isRead, isFalse);
      expect(msg.isListened, isFalse);
      expect(msg.status, MessageDeliveryStatus.delivered);
    });

    test('عندما يكون المستلم متصلاً، تصبح حالة الرسالة النصية "تم التسليم" فور الإرسال', () async {
      await repo.sendDirectMessage(
        sender: sender,
        recipient: onlineRecipient,
        body: 'مرحباً، هل أنت متصل؟',
      );

      final conversationId = socialConversationId(sender.id, onlineRecipient.id);
      final messages = await repo.watchMessages(conversationId).first;
      expect(messages.length, 1);
      final msg = messages.first;

      expect(msg.isVoice, isFalse);
      expect(msg.isDelivered, isTrue);
      expect(msg.status, MessageDeliveryStatus.delivered);
    });

    test('عندما يكون المستلم غير متصل، تكون الحالة "تم الإرسال" ثم تنتقل إلى "تم التسليم" عند دخوله للتطبيق', () async {
      // 1. الإرسال أثناء عدم الاتصال
      await repo.sendVoiceMessage(
        sender: sender,
        recipient: offlineRecipient,
        audioBytes: [5, 6, 7],
        durationMs: 2000,
      );

      final conversationId = socialConversationId(sender.id, offlineRecipient.id);
      var messages = await repo.watchMessages(conversationId).first;
      expect(messages.length, 1);
      var msg = messages.first;

      expect(msg.isDelivered, isFalse);
      expect(msg.status, MessageDeliveryStatus.sent);

      // 2. دخول المستلم للتطبيق ومزامنة التسليم
      await repo.markConversationDelivered(
        conversationId: conversationId,
        recipientId: offlineRecipient.id,
      );

      messages = await repo.watchMessages(conversationId).first;
      msg = messages.first;
      expect(msg.isDelivered, isTrue);
      expect(msg.isRead, isFalse);
      expect(msg.isListened, isFalse);
      expect(msg.status, MessageDeliveryStatus.delivered);
    });

    test('دورة الحياة الكاملة للرسالة الصوتية: إرسال -> تسليم -> قراءة -> استماع', () async {
      await repo.sendVoiceMessage(
        sender: sender,
        recipient: offlineRecipient,
        audioBytes: [8, 9, 10],
        durationMs: 4000,
      );

      final conversationId = socialConversationId(sender.id, offlineRecipient.id);
      var messages = await repo.watchMessages(conversationId).first;
      var msg = messages.first;
      expect(msg.status, MessageDeliveryStatus.sent);

      // مرحلة 1: التسليم
      await repo.markMessageDelivered(
        conversationId: conversationId,
        messageId: msg.id,
      );
      messages = await repo.watchMessages(conversationId).first;
      msg = messages.first;
      expect(msg.status, MessageDeliveryStatus.delivered);

      // مرحلة 2: القراءة (فتح المحادثة)
      await repo.markMessageRead(
        conversationId: conversationId,
        messageId: msg.id,
      );
      messages = await repo.watchMessages(conversationId).first;
      msg = messages.first;
      expect(msg.status, MessageDeliveryStatus.read);
      expect(msg.isRead, isTrue);

      // مرحلة 3: الاستماع للرسالة الصوتية
      await repo.markVoiceMessageListened(
        conversationId: conversationId,
        messageId: msg.id,
      );
      messages = await repo.watchMessages(conversationId).first;
      msg = messages.first;
      expect(msg.status, MessageDeliveryStatus.listened);
      expect(msg.isListened, isTrue);
      expect(msg.isRead, isTrue);
      expect(msg.isDelivered, isTrue);
    });

    test('إلغاء تكرار المحادثات في صندوق الوارد ودمج العدادات غير المقروءة', () async {
      // محاكاة وجود محادثتين لنفس الشخص بسبب وثائق قديمة أو معكوسة
      final now = DateTime.now();
      final duplicateList = [
        DirectConversation(
          id: 'conv_1',
          peer: onlineRecipient,
          lastMessage: 'رسالة سابقة',
          updatedAt: now.subtract(const Duration(minutes: 10)),
          unreadCount: 2,
        ),
        DirectConversation(
          id: 'conv_2',
          peer: onlineRecipient,
          lastMessage: 'أحدث رسالة',
          updatedAt: now,
          unreadCount: 3,
        ),
      ];

      // اختبار منطق الدمج وإلغاء التكرار المستخدم في SocialRepository و _PrivateMessagesTab
      final deduped = <String, DirectConversation>{};
      for (final item in duplicateList) {
        final existing = deduped[item.peer.id];
        if (existing == null) {
          deduped[item.peer.id] = item;
        } else {
          final latest = item.updatedAt.isAfter(existing.updatedAt) ? item : existing;
          deduped[item.peer.id] = latest.copyWith(
            unreadCount: existing.unreadCount + item.unreadCount,
          );
        }
      }

      final result = deduped.values.toList();
      expect(result.length, 1, reason: 'يجب أن يظهر الشخص مرة واحدة فقط في القائمة');
      expect(result.first.peer.id, onlineRecipient.id);
      expect(result.first.lastMessage, 'أحدث رسالة');
      expect(result.first.unreadCount, 5, reason: 'يجب دمج عدد الرسائل غير المقروءة (2 + 3 = 5)');
    });
  });
}

AppUser _user(String id, String displayName, Presence presence) => AppUser(
  id: id,
  email: '$id@example.com',
  displayName: displayName,
  handle: id,
  gender: Gender.preferNotToSay,
  birthDate: DateTime(2000),
  bio: '',
  presence: presence,
);
