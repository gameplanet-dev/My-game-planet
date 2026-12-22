// عقد الحضور ومعاينة الرسائل الخاصة.
//
// هذا الملف يحرس إصلاحين متلازمين ظهرا كعطلين منفصلين في الواجهة:
//
//   1) **تأخّر الحالة في قائمة الأصدقاء ودليل المتصلين.** الجذر واحد:
//      الغرفة لم تكن تُنشر مع النبضة، فبقي الأصدقاء يرون الغرفة القديمة.
//      الحلّ يبدأ من تحليل المسار الصحيح: `roomIdFromPath`. خطأ واحد فيه
//      يعني إعلان غرفة خاطئة أو عدم إعلانها إطلاقاً.
//
//   2) **معاينة الرسائل الخاصة.** كانت تعرض آخر رسالة وحدها، ومع الإصلاح
//      تعرض أحدث رسالتين مع جهة كل واحدة. الجهة تُشتق لحظة العرض من
//      `senderId` ولا تُخزَّن، لأن المخزَّن يكون صحيحاً لطرف وخاطئاً للآخر.

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gameplanet/src/app/gameplanet_app.dart';
import 'package:gameplanet/src/shared/models/app_user.dart';
import 'package:gameplanet/src/shared/models/direct_message.dart';

const me = 'user-me';
const peer = 'user-peer';

AppUser user(String id, String name) => AppUser(
      id: id,
      email: '$id@example.com',
      displayName: name,
      handle: id,
      gender: Gender.preferNotToSay,
      birthDate: DateTime.utc(2000, 1, 1),
      bio: '',
      presence: Presence.online,
    );

void main() {
  group('تحليل مسار الغرفة', () {
    test('مسار غرفة مباشر يُقرأ غرفةً', () {
      expect(roomIdFromPath('/rooms/rps-room-1'), 'rps-room-1');
    });

    test('مسار فرعي داخل الغرفة يُقرأ الغرفة نفسها لا المسار الفرعي', () {
      expect(roomIdFromPath('/rooms/room-9/chat'), 'room-9');
      expect(roomIdFromPath('/rooms/room-9/settings/x'), 'room-9');
    });

    test('الرئيسية وبقية المسارات ليست غرفاً', () {
      expect(roomIdFromPath('/'), isNull);
      expect(roomIdFromPath('/home'), isNull);
      expect(roomIdFromPath('/friends'), isNull);
      expect(roomIdFromPath('/messages/private'), isNull);
    });

    test('مسار غرفة بلا معرّف لا يُعتبر غرفة', () {
      // `/rooms/` عارية: إعلان غرفة فارغة أسوأ من عدم الإعلان، لأن العمر
      // يُلحق بالغرفة الخطأ فيظهر اللاعب «في غرفة» وهو في الرئيسية.
      expect(roomIdFromPath('/rooms/'), isNull);
      expect(roomIdFromPath('/rooms'), isNull);
    });

    test('البادئة المشابهة لا تُخلط بالغرفة', () {
      // `/roomsomething` ليس `/rooms/...`. قبولها يعني أن أي مسار يبدأ
      // بالحروف نفسها يُعلَن غرفةً.
      expect(roomIdFromPath('/roomsomething'), isNull);
      expect(roomIdFromPath('/room/legacy'), isNull);
    });

    test('شرطة الاستعلام والجزء لا يدخلان في معرّف الغرفة', () {
      // GoRouter يُمرّر `uri.path` عادةً بلا استعلام، لكن حماية المعرّف
      // مقصودة: `room-1?x=2` يُرسل إلى Firestore ويُكتب في نسخ الأصدقاء،
      // فيصير غرفة لا وجود لها ويظهر اللاعب «في غرفة» بينما مساره الرئيسية.
      expect(roomIdFromPath('/rooms/room-1?tab=chat'), 'room-1');
      expect(roomIdFromPath('/rooms/room-1#top'), 'room-1');
    });
  });

  group('معاينة محادثة قبل الترقية (توافق خلفي)', () {
    test('محادثة بلا recentMessages تُنتج سطراً واحداً من lastMessage', () {
      final conversation = DirectConversation(
        id: 'c1',
        peer: user(peer, 'أيمن'),
        lastMessage: 'إلى اللقاء',
        updatedAt: DateTime.utc(2026, 9, 13, 10),
        unreadCount: 0,
      );
      final lines = conversation.previewLines;
      expect(lines, hasLength(1));
      expect(lines.single.body, 'إلى اللقاء');
    });

    test('محادثة بلا رسائل وبلا نص لا تُنتج سطوراً', () {
      final conversation = DirectConversation(
        id: 'c1',
        peer: user(peer, 'أيمن'),
        lastMessage: '   ',
        updatedAt: DateTime.utc(2026, 9, 13, 10),
        unreadCount: 0,
      );
      expect(conversation.previewLines, isEmpty);
    });
  });

  group('قراءة recentMessages من Firestore', () {
    test('تُقرأ أحدث رسالتين بترتيبهما المحفوظ', () {
      final data = <String, dynamic>{
        'lastMessage': 'الرسالة الثانية',
        'updatedAt': Timestamp.fromDate(DateTime.utc(2026, 9, 13, 12)),
        'recentMessages': [
          {
            'body': 'الرسالة الثانية',
            'senderId': peer,
            'sentAt': Timestamp.fromDate(DateTime.utc(2026, 9, 13, 12)),
          },
          {
            'body': 'الرسالة الأولى',
            'senderId': me,
            'sentAt': Timestamp.fromDate(DateTime.utc(2026, 9, 13, 11)),
          },
        ],
      };
      final conversation = DirectConversation.fromData(
        id: 'c1',
        data: data,
        peer: user(peer, 'أيمن'),
      );
      final lines = conversation.previewLines;
      expect(lines, hasLength(2));
      expect(lines[0].body, 'الرسالة الثانية');
      expect(lines[1].body, 'الرسالة الأولى');
    });

    test('الجهة تُشتق من senderId لا من ترتيب الرسالة', () {
      // هذا هو الفخّ: لو خزّنّا «مرسلة/مستلمة» في الوثيقة لكانت صحيحة
      // لطرف وخاطئة للآخر. الاستنتاج لحظة العرض يجعلها صحيحة للطرفين.
      final data = <String, dynamic>{
        'lastMessage': 'مني',
        'updatedAt': Timestamp.fromDate(DateTime.utc(2026, 9, 13, 12)),
        'recentMessages': [
          {'body': 'مني', 'senderId': me},
          {'body': 'منه', 'senderId': peer},
        ],
      };
      final conversation = DirectConversation.fromData(
        id: 'c1',
        data: data,
        peer: user(peer, 'أيمن'),
      );
      final lines = conversation.previewLines;
      expect(lines[0].isMine(me), isTrue, reason: 'الأولى أرسلتُها');
      expect(lines[1].isMine(me), isFalse, reason: 'الثانية وردت من الصديق');
      // وبالمقابل: نفس المحادثة من جهة الصديق تنقلب النتيجة — وهذا صحيح.
      expect(lines[0].isMine(peer), isFalse);
      expect(lines[1].isMine(peer), isTrue);
    });

    test('مدخلات مشوّهة تُتجاهل بلا انهيار', () {
      // بيانات من إصدار قديم أو كتابة جزئية: لا نُسقط العرض كله.
      final data = <String, dynamic>{
        'lastMessage': 'احتياط',
        'updatedAt': Timestamp.fromDate(DateTime.utc(2026, 9, 13, 12)),
        'recentMessages': [
          {'body': '', 'senderId': me}, // فارغة
          'نصّ خام', // ليست خريطة
          {'senderId': me}, // بلا نصّ
          {'body': 'صالحة', 'senderId': peer},
        ],
      };
      final conversation = DirectConversation.fromData(
        id: 'c1',
        data: data,
        peer: user(peer, 'أيمن'),
      );
      final lines = conversation.previewLines;
      expect(lines, hasLength(1));
      expect(lines.single.body, 'صالحة');
    });

    test('recentMessages غير قائمة تُتجاهل', () {
      final data = <String, dynamic>{
        'lastMessage': 'احتياط',
        'updatedAt': Timestamp.fromDate(DateTime.utc(2026, 9, 13, 12)),
        'recentMessages': 'ليست قائمة',
      };
      final conversation = DirectConversation.fromData(
        id: 'c1',
        data: data,
        peer: user(peer, 'أيمن'),
      );
      expect(conversation.recentMessages, isEmpty);
      expect(conversation.previewLines.single.body, 'احتياط');
    });

    test('copyWith يحمل recentMessages ولا يُسقطها', () {
      // `copyWith` يُستعمل في إزالة التكرار داخل صندوق الرسائل. لو أسقط
      // الحقل لظهرت المعاينة سطراً واحداً بعد أول دمج — وهو عطل صامت.
      final conversation = DirectConversation(
        id: 'c1',
        peer: user(peer, 'أيمن'),
        lastMessage: 'الأحدث',
        updatedAt: DateTime.utc(2026, 9, 13, 12),
        unreadCount: 0,
        recentMessages: const [
          ConversationPreview(body: 'الأحدث', senderId: me),
          ConversationPreview(body: 'قبلها', senderId: peer),
        ],
      );
      final copy = conversation.copyWith(unreadCount: 3);
      expect(copy.recentMessages, hasLength(2));
      expect(copy.previewLines, hasLength(2));
      expect(copy.unreadCount, 3);
    });

    test('toData يحفظ الرسالتين بشكل صالح للقراءة مرة أخرى', () {
      final conversation = DirectConversation(
        id: 'c1',
        peer: user(peer, 'أيمن'),
        lastMessage: 'الأحدث',
        updatedAt: DateTime.utc(2026, 9, 13, 12),
        unreadCount: 0,
        recentMessages: [
          ConversationPreview(
            body: 'الأحدث',
            senderId: me,
            sentAt: DateTime.utc(2026, 9, 13, 12),
          ),
        ],
      );
      final data = conversation.toData();
      final raw = data['recentMessages'];
      expect(raw, isA<List<dynamic>>());
      final roundTrip = ConversationPreview.listFrom(raw);
      expect(roundTrip, hasLength(1));
      expect(roundTrip.single.body, 'الأحدث');
      expect(roundTrip.single.senderId, me);
      expect(roundTrip.single.sentAt, DateTime.utc(2026, 9, 13, 12));
    });
  });
}
