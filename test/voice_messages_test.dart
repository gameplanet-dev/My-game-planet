import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/features/social/data/social_repository.dart';
import 'package:gameplanet/src/shared/models/app_user.dart';
import 'package:gameplanet/src/shared/models/direct_message.dart';

void main() {
  group('DirectMessage Voice Model & 3-Stage Delivery Status Tests', () {
    test('يتم إنشاء نموذج الرسالة الصوتية والتحقق من خصائصه وحالات التسليم الثلاث', () {
      final now = DateTime.now().toUtc();
      
      // 1. Initial State: Sent
      final msgSent = DirectMessage(
        id: 'msg_1',
        conversationId: 'u1__u2',
        senderId: 'u1',
        recipientId: 'u2',
        senderDisplayName: 'أحمد',
        body: '🎤 رسالة صوتية',
        sentAt: now,
        type: 'voice',
        audioUrl: 'https://example.com/audio/msg_1.m4a',
        durationMs: 12500,
        isDelivered: false,
        isRead: false,
        isListened: false,
      );

      expect(msgSent.isVoice, isTrue);
      expect(msgSent.durationMs, 12500);
      expect(msgSent.audioUrl, 'https://example.com/audio/msg_1.m4a');
      expect(msgSent.status, MessageDeliveryStatus.sent);

      // 2. Stage 1: Delivered
      final msgDelivered = msgSent.copyWith(isDelivered: true);
      expect(msgDelivered.status, MessageDeliveryStatus.delivered);

      // 3. Stage 2: Read (automatically implies delivered)
      final msgRead = msgDelivered.copyWith(isRead: true);
      expect(msgRead.status, MessageDeliveryStatus.read);

      // 4. Stage 3: Listened (automatically implies read and delivered)
      final msgListened = msgRead.copyWith(isListened: true);
      expect(msgListened.status, MessageDeliveryStatus.listened);
    });

    test('التحقق من fromData واشتقاق الحالات التلقائي', () {
      final now = DateTime.now().toUtc();

      // Delivered only
      final fromDataDelivered = DirectMessage.fromData(
        id: 'msg_del',
        conversationId: 'u1__u2',
        data: {
          'senderId': 'u1',
          'recipientId': 'u2',
          'body': '🎤 رسالة صوتية',
          'type': 'voice',
          'audioUrl': 'https://example.com/audio/msg.m4a',
          'durationMs': 3000,
          'isDelivered': true,
          'isRead': false,
          'isListened': false,
          'createdAt': now,
        },
      );
      expect(fromDataDelivered.status, MessageDeliveryStatus.delivered);

      // Read implies delivered
      final fromDataRead = DirectMessage.fromData(
        id: 'msg_read',
        conversationId: 'u1__u2',
        data: {
          'senderId': 'u1',
          'recipientId': 'u2',
          'body': '🎤 رسالة صوتية',
          'type': 'voice',
          'audioUrl': 'https://example.com/audio/msg.m4a',
          'durationMs': 3000,
          'isRead': true,
          'createdAt': now,
        },
      );
      expect(fromDataRead.isDelivered, isTrue);
      expect(fromDataRead.status, MessageDeliveryStatus.read);

      // Listened implies read and delivered
      final fromDataListened = DirectMessage.fromData(
        id: 'msg_listened',
        conversationId: 'u1__u2',
        data: {
          'senderId': 'u1',
          'recipientId': 'u2',
          'body': '🎤 رسالة صوتية',
          'type': 'voice',
          'audioUrl': 'https://example.com/audio/msg.m4a',
          'durationMs': 3000,
          'isListened': true,
          'createdAt': now,
        },
      );
      expect(fromDataListened.isDelivered, isTrue);
      expect(fromDataListened.isRead, isTrue);
      expect(fromDataListened.status, MessageDeliveryStatus.listened);
    });

    test('الرسائل النصية تحافظ على type: text و isVoice: false', () {
      final msg = DirectMessage(
        id: 'msg_text',
        conversationId: 'u1__u2',
        senderId: 'u1',
        recipientId: 'u2',
        senderDisplayName: 'أحمد',
        body: 'مرحباً بك',
        sentAt: DateTime.now().toUtc(),
      );

      expect(msg.isVoice, isFalse);
      expect(msg.type, 'text');
    });
  });

  group('InMemorySocialRepository 3-Stage Delivery Tests', () {
    test('انتقال الرسائل الصوتية عبر المراحل الثلاث: تسليم -> قراءة -> استماع', () async {
      final repo = InMemorySocialRepository();
      final user1 = _user('u1', 'مستخدم 1');
      final user2 = _user('u2', 'مستخدم 2').copyWith(presence: Presence.offline);

      await repo.sendFriendRequest(requester: user1, recipient: user2);
      final friendshipId = socialConversationId(user1.id, user2.id);
      await repo.acceptFriendRequest(requestId: friendshipId, recipientId: user2.id);

      // 1. Send Voice Message (Sent stage)
      await repo.sendVoiceMessage(
        sender: user1,
        recipient: user2,
        audioBytes: [10, 20, 30],
        durationMs: 4500,
      );

      var messages = await repo.watchMessages(friendshipId).first;
      expect(messages.length, 1);
      final voiceMsg = messages.first;
      expect(voiceMsg.status, MessageDeliveryStatus.sent);
      expect(voiceMsg.isDelivered, isFalse);
      expect(voiceMsg.isRead, isFalse);
      expect(voiceMsg.isListened, isFalse);

      // 2. Mark Delivered
      await repo.markMessageDelivered(
        conversationId: friendshipId,
        messageId: voiceMsg.id,
      );
      messages = await repo.watchMessages(friendshipId).first;
      expect(messages.first.status, MessageDeliveryStatus.delivered);
      expect(messages.first.isDelivered, isTrue);
      expect(messages.first.isRead, isFalse);

      // 3. Mark Read
      await repo.markMessageRead(
        conversationId: friendshipId,
        messageId: voiceMsg.id,
      );
      messages = await repo.watchMessages(friendshipId).first;
      expect(messages.first.status, MessageDeliveryStatus.read);
      expect(messages.first.isRead, isTrue);

      // 4. Mark Listened
      await repo.markVoiceMessageListened(
        conversationId: friendshipId,
        messageId: voiceMsg.id,
      );
      messages = await repo.watchMessages(friendshipId).first;
      expect(messages.first.status, MessageDeliveryStatus.listened);
      expect(messages.first.isListened, isTrue);
      expect(messages.first.isRead, isTrue);
      expect(messages.first.isDelivered, isTrue);
    });

    test('حذف الرسائل الصوتية والكتابية بشكل منفصل', () async {
      final repo = InMemorySocialRepository();
      final user1 = _user('u1', 'مستخدم 1');
      final user2 = _user('u2', 'مستخدم 2');

      await repo.sendFriendRequest(requester: user1, recipient: user2);
      final friendshipId = socialConversationId(user1.id, user2.id);
      await repo.acceptFriendRequest(requestId: friendshipId, recipientId: user2.id);

      await repo.sendDirectMessage(sender: user1, recipient: user2, body: 'رسالة نصية 1');
      await repo.sendVoiceMessage(sender: user1, recipient: user2, audioBytes: [1, 2, 3], durationMs: 5000);
      await repo.sendDirectMessage(sender: user2, recipient: user1, body: 'رسالة نصية 2');

      final initialMessages = await repo.watchMessages(friendshipId).first;
      expect(initialMessages.length, 3);
      expect(initialMessages.where((m) => m.isVoice).length, 1);
      expect(initialMessages.where((m) => !m.isVoice).length, 2);

      // حذف الرسائل الصوتية فقط
      await repo.deleteVoiceMessages(conversationId: friendshipId, userId: user1.id, otherUserId: user2.id);
      final afterVoiceDelete = await repo.watchMessages(friendshipId).first;
      expect(afterVoiceDelete.length, 2);
      expect(afterVoiceDelete.where((m) => m.isVoice).isEmpty, isTrue);

      // حذف الرسائل الكتابية فقط
      await repo.deleteTextMessages(conversationId: friendshipId, userId: user1.id, otherUserId: user2.id);
      final afterTextDelete = await repo.watchMessages(friendshipId).first;
      expect(afterTextDelete.isEmpty, isTrue);
    });
  });

  group('AppStrings Voice Messages Localization in 4 Languages', () {
    testWidgets('التحقق من ترجمة المراحل الثلاث ومفاتيح الرسائل الصوتية في اللغات الأربع', (tester) async {
      const locales = [
        Locale('ar'),
        Locale('en'),
        Locale('fr'),
        Locale('es'),
      ];

      for (final locale in locales) {
        await tester.pumpWidget(
          Localizations(
            locale: locale,
            delegates: const [
              DefaultWidgetsLocalizations.delegate,
            ],
            child: Builder(
              builder: (context) {
                final strings = AppStrings.of(context);

                // Common Keys
                expect(strings.text('الرسائل القديمة').isNotEmpty, isTrue);
                expect(strings.text('الرسائل الصوتية').isNotEmpty, isTrue);
                expect(strings.text('الرسائل الكتابية').isNotEmpty, isTrue);
                expect(strings.text('حذف كل الرسائل الصوتية').isNotEmpty, isTrue);
                expect(strings.text('حذف كل الرسائل الكتابية').isNotEmpty, isTrue);
                expect(strings.text('تسجيل رسالة صوتية، اضغط مطولاً للتسجيل ثم أفلت للإرسال').isNotEmpty, isTrue);
                expect(strings.text('تم إلغاء التسجيل لأن المدة قصيرة جداً.').isNotEmpty, isTrue);
                expect(strings.text('غير مشغلة').isNotEmpty, isTrue);
                expect(strings.text('تم الاستماع').isNotEmpty, isTrue);

                // 3 Stages Keys
                expect(strings.text('تم الإرسال').isNotEmpty, isTrue);
                expect(strings.text('تم التسليم').isNotEmpty, isTrue);
                expect(strings.text('تمت القراءة').isNotEmpty, isTrue);
                expect(strings.text('تم الاستماع إليها').isNotEmpty, isTrue);
                expect(strings.text('انتهت مدة هذه الرسالة الصوتية ولم تعد متوفرة.').isNotEmpty, isTrue);

                if (locale.languageCode == 'en') {
                  expect(strings.text('الرسائل الصوتية'), 'Voice messages');
                  expect(strings.text('الرسائل الكتابية'), 'Text messages');
                  expect(strings.text('الرسائل القديمة'), 'Old messages');
                  expect(strings.text('غير مشغلة'), 'Unplayed');
                  expect(strings.text('تم الاستماع'), 'Listened');
                  expect(strings.text('تم الإرسال'), 'Sent');
                  expect(strings.text('تم التسليم'), 'Delivered');
                  expect(strings.text('تمت القراءة'), 'Read');
                  expect(strings.text('تم الاستماع إليها'), 'Listened');
                  expect(strings.text('انتهت مدة هذه الرسالة الصوتية ولم تعد متوفرة.'), 'This voice message has expired and is no longer available.');
                  expect(strings.text('متاحة {days} أيام'), 'Available for {days} days');
                  expect(strings.text('متاحة {hours} ساعات'), 'Available for {hours} hours');
                  expect(strings.text('ستنتهي قريباً — متاحة {hours} ساعات'), 'Expiring soon — available for {hours} hours');
                } else if (locale.languageCode == 'fr') {
                  expect(strings.text('الرسائل الصوتية'), 'Messages vocaux');
                  expect(strings.text('الرسائل الكتابية'), 'Messages écrits');
                  expect(strings.text('الرسائل القديمة'), 'Anciens messages');
                  expect(strings.text('غير مشغلة'), 'Non écouté');
                  expect(strings.text('تم الاستماع'), 'Écouté');
                  expect(strings.text('تم الإرسال'), 'Envoyé');
                  expect(strings.text('تم التسليم'), 'Distribué');
                  expect(strings.text('تمت القراءة'), 'Lu');
                  expect(strings.text('تم الاستماع إليها'), 'Écouté');
                  expect(strings.text('انتهت مدة هذه الرسالة الصوتية ولم تعد متوفرة.'), 'Ce message vocal a expiré et n\'est plus disponible.');
                  expect(strings.text('متاحة {days} أيام'), 'Disponible pendant {days} jours');
                  expect(strings.text('متاحة {hours} ساعات'), 'Disponible pendant {hours} heures');
                  expect(strings.text('ستنتهي قريباً — متاحة {hours} ساعات'), 'Expire bientôt — disponible pendant {hours} heures');
                } else if (locale.languageCode == 'es') {
                  expect(strings.text('الرسائل الصوتية'), 'Mensajes de voz');
                  expect(strings.text('الرسائل الكتابية'), 'Mensajes de texto');
                  expect(strings.text('الرسائل القديمة'), 'Mensajes antiguos');
                  expect(strings.text('غير مشغلة'), 'No reproducido');
                  expect(strings.text('تم الاستماع'), 'Escuchado');
                  expect(strings.text('تم الإرسال'), 'Enviado');
                  expect(strings.text('تم التسليم'), 'Entregado');
                  expect(strings.text('تمت القراءة'), 'Leído');
                  expect(strings.text('تم الاستماع إليها'), 'Escuchado');
                  expect(strings.text('انتهت مدة هذه الرسالة الصوتية ولم تعد متوفرة.'), 'Este mensaje de voz ha caducado y ya no está disponible.');
                  expect(strings.text('متاحة {days} أيام'), 'Disponible durante {days} días');
                  expect(strings.text('متاحة {hours} ساعات'), 'Disponible durante {hours} horas');
                  expect(strings.text('ستنتهي قريباً — متاحة {hours} ساعات'), 'Caduca pronto — disponible durante {hours} horas');
                }

                return const SizedBox();
              },
            ),
          ),
        );
      }
    });
  });
}

AppUser _user(String id, String displayName) => AppUser(
  id: id,
  email: '$id@example.com',
  displayName: displayName,
  handle: id,
  gender: Gender.preferNotToSay,
  birthDate: DateTime(2000),
  bio: '',
  presence: Presence.online,
);
