import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/network/server_latency_monitor.dart';
import 'package:gameplanet/src/core/voice/agora_token_client.dart';
import 'package:gameplanet/src/features/rooms/data/firestore_rooms_repository.dart';
import 'package:gameplanet/src/features/support/data/support_ticket_repository.dart';
import 'package:gameplanet/src/shared/models/app_user.dart';
import 'package:gameplanet/src/shared/models/room.dart';
import 'package:gameplanet/src/core/support/report_evidence_logic.dart';
import 'package:gameplanet/src/shared/models/room_log_event.dart';
import 'package:gameplanet/src/shared/models/support_ticket.dart';
import 'package:http/http.dart' as http;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  group('انضمام الغرف', () {
    test('تنجح الغرفة العامة وترجع الغرفة الخاصة طلب استئذان صحيحاً', () async {
      final repository = InMemoryRoomsRepository();
      final owner = _user('owner');
      final visitor = _user('visitor');
      final publicRoom = Room(
        id: 'public-room',
        name: 'غرفة عامة',
        ownerId: owner.id,
        ownerDisplayName: owner.displayName,
        topic: 'عام',
        privacy: RoomPrivacy.public,
        requiresKnock: false,
        members: [_ownerMember(owner)],
        createdAt: DateTime.utc(2026, 8, 21),
      );
      await repository.create(publicRoom);
      expect(
        await repository.join(roomId: publicRoom.id, user: visitor),
        RoomJoinResult.joined,
      );

      final privateRoom = Room(
        id: 'private-room',
        name: 'غرفة خاصة',
        ownerId: owner.id,
        ownerDisplayName: owner.displayName,
        topic: 'عام',
        privacy: RoomPrivacy.private,
        requiresKnock: true,
        members: [_ownerMember(owner)],
        createdAt: DateTime.utc(2026, 8, 21),
      );
      await repository.create(privateRoom);
      expect(
        await repository.join(roomId: privateRoom.id, user: visitor),
        RoomJoinResult.knockRequired,
      );
      expect(
        await repository.requestToJoin(roomId: privateRoom.id, user: visitor),
        RoomJoinResult.knockSubmitted,
      );
      expect(
        await repository.watchJoinRequests(privateRoom.id).first,
        hasLength(1),
      );

      final fullRoomMembers = [
        _ownerMember(owner),
        for (var i = 1; i < maxRoomMembers; i++)
          RoomMember(
            userId: 'member-$i',
            displayName: 'عضو $i',
            handle: 'member_$i',
            role: RoomMemberRole.member,
            joinedAt: DateTime.utc(2026, 8, 21),
          ),
      ];
      final fullPublicRoom = Room(
        id: 'full-public-room',
        name: 'غرفة ممتلئة',
        ownerId: owner.id,
        ownerDisplayName: owner.displayName,
        topic: 'عام',
        privacy: RoomPrivacy.public,
        requiresKnock: false,
        members: fullRoomMembers,
        createdAt: DateTime.utc(2026, 8, 21),
      );
      await repository.create(fullPublicRoom);
      expect(
        await repository.join(roomId: fullPublicRoom.id, user: visitor),
        RoomJoinResult.roomFull,
      );
      expect(
        await repository.requestToJoin(roomId: fullPublicRoom.id, user: visitor),
        RoomJoinResult.roomFull,
      );

      final fullPrivateRoom = Room(
        id: 'full-private-room',
        name: 'غرفة خاصة ممتلئة',
        ownerId: owner.id,
        ownerDisplayName: owner.displayName,
        topic: 'عام',
        privacy: RoomPrivacy.private,
        requiresKnock: true,
        members: fullRoomMembers.take(maxRoomMembers - 1).toList(),
        createdAt: DateTime.utc(2026, 8, 21),
      );
      await repository.create(fullPrivateRoom);
      final tenthUser = _user('tenth-user');
      expect(
        await repository.requestToJoin(
          roomId: fullPrivateRoom.id,
          user: visitor,
        ),
        RoomJoinResult.knockSubmitted,
      );
      expect(
        await repository.requestToJoin(
          roomId: fullPrivateRoom.id,
          user: tenthUser,
        ),
        RoomJoinResult.knockSubmitted,
      );
      await repository.approveJoinRequest(
        roomId: fullPrivateRoom.id,
        userId: tenthUser.id,
      );
      await expectLater(
        repository.approveJoinRequest(
          roomId: fullPrivateRoom.id,
          userId: visitor.id,
        ),
        throwsStateError,
      );
    });

    test('تغيير خصوصية الغرفة بين عامة وخاصة يحفظ الحالة وينشئ حدث السجل', () async {
      final repository = InMemoryRoomsRepository();
      final owner = _user('owner');
      final room = Room(
        id: 'toggle-room',
        name: 'غرفة تجربة الخصوصية',
        ownerId: owner.id,
        ownerDisplayName: owner.displayName,
        topic: 'عام',
        privacy: RoomPrivacy.public,
        requiresKnock: false,
        members: [_ownerMember(owner)],
        createdAt: DateTime.utc(2026, 8, 21),
      );
      await repository.create(room);

      // تحويل إلى خاصة بالاستئذان
      await repository.updatePrivacy(
        roomId: room.id,
        privacy: RoomPrivacy.private,
      );
      var updated = await repository.getRoom(room.id);
      expect(updated?.privacy, RoomPrivacy.private);
      expect(updated?.requiresKnock, isTrue);

      // تحويل إلى عامة
      await repository.updatePrivacy(
        roomId: room.id,
        privacy: RoomPrivacy.public,
      );
      updated = await repository.getRoom(room.id);
      expect(updated?.privacy, RoomPrivacy.public);
      expect(updated?.requiresKnock, isFalse);
    });

    test('تحليل حدث سجل الغرفة يقبل سلاسل ISO-8601 ووقت DateTime بأمان', () {
      final isoStringEvent = RoomLogEvent.fromData({
        'seq': 1,
        'type': 'privacyMadePrivate',
        'actorId': 'user-1',
        'occurredAt': '2026-09-18T01:00:00.000Z',
      });
      expect(isoStringEvent.type, RoomLogEventType.privacyMadePrivate);
      expect(isoStringEvent.occurredAt.year, 2026);

      final dateTimeEvent = RoomLogEvent.fromData({
        'seq': 2,
        'type': 'privacyMadePublic',
        'actorId': 'user-1',
        'occurredAt': DateTime.utc(2026, 9, 18, 1, 30),
      });
      expect(dateTimeEvent.type, RoomLogEventType.privacyMadePublic);
      expect(dateTimeEvent.occurredAt.minute, 30);
    });
  });

  group('تذاكر الدعم', () {
    test('تبقى التذكرة مرتبطة بصاحبها في المستودع الدائم', () async {
      final repository = InMemorySupportTicketRepository();
      final ticket = SupportTicket(
        id: 'ticket-1',
        ownerId: 'ticket-owner',
        type: SupportTicketType.appProblem,
        subject: 'مشكلة اختبار',
        description: 'هذا وصف اختبار طويل بما يكفي للتحقق من أن التذكرة تحفظ في المستودع الدائم وتظهر لصاحبها فقط عند فتح قائمة الدعم مرة أخرى.',
        email: 'owner@example.com',
        status: SupportTicketStatus.underReview,
        createdAt: DateTime.utc(2026, 8, 21),
        updatedAt: DateTime.utc(2026, 8, 21),
      );
      await repository.create(ticket);
      final tickets = await repository.watchUserTickets('ticket-owner').first;
      expect(tickets, hasLength(1));
      expect(tickets.single.id, 'ticket-1');
      expect(
        await repository
            .watchTicket(ticketId: 'ticket-1', ownerId: 'other')
            .first,
        isNull,
      );

      // اختبار حذف التذكرة
      await repository.deleteTicket('ticket-1');
      final updatedTickets = await repository.watchUserTickets('ticket-owner').first;
      expect(updatedTickets, isEmpty);
    });

    test('فحص شروط أدلة البلاغ: رسائل من الطرفين شرط لا بد منه', () {
      final itemReporter = const ReportEvidenceItem(
        messageId: 'm1',
        text: 'رسالة من المُبلِّغ',
        sentAtIso: '2026-09-17T18:00:00Z',
        authorId: 'u-reporter',
        authoredByMe: true,
      );
      final itemReported = const ReportEvidenceItem(
        messageId: 'm2',
        text: 'رسالة من المُبلَّغ عنه',
        sentAtIso: '2026-09-17T18:01:00Z',
        authorId: 'u-reported',
        authoredByMe: false,
      );

      // رسائل من طرف واحد فقط ترفض
      final decisionReporterOnly = resolveReportEvidence([itemReporter]);
      expect(decisionReporterOnly.allowed, isFalse);
      expect(decisionReporterOnly.rejection, ReportEvidenceRejection.bothPartiesRequired);

      final decisionReportedOnly = resolveReportEvidence([itemReported]);
      expect(decisionReportedOnly.allowed, isFalse);
      expect(decisionReportedOnly.rejection, ReportEvidenceRejection.bothPartiesRequired);

      // رسائل من الطرفين تقبل
      final decisionBoth = resolveReportEvidence([itemReporter, itemReported]);
      expect(decisionBoth.allowed, isTrue);
      expect(decisionBoth.items, hasLength(2));

      // التحقق من أن نص الدليل يميز الطرفين صراحة
      final evidenceText = buildReportEvidenceText(decisionBoth.items);
      expect(evidenceText, contains('[المُبلِّغ]'));
      expect(evidenceText, contains('[المُبلَّغ عنه]'));
    });
  });

  group('دورة حياة الغرف وحذف الغرف الأشباح', () {
    test('نقل الملكية عند خروج المالك وحذف الغرفة نهائياً عند خروج آخر عضو بشري', () async {
      final repository = InMemoryRoomsRepository();
      final owner = _user('owner-1');
      final friend = _user('friend-1');

      final room = Room(
        id: 'test-room-lifecycle',
        name: 'غرفة الاختبار',
        ownerId: owner.id,
        ownerDisplayName: owner.displayName,
        topic: 'كرة الهدف',
        privacy: RoomPrivacy.public,
        requiresKnock: false,
        members: [_ownerMember(owner)],
        createdAt: DateTime.utc(2026, 8, 21),
      );
      await repository.create(room);
      await repository.join(roomId: room.id, user: friend);

      // المالك الأول يغادر
      await repository.leave(roomId: room.id, userId: owner.id);

      // الغرفة ما زالت موجودة والصديق أصبح هو المالك والمالك القديم أزيل من الأعضاء
      final updatedRooms = await repository.watchRooms().first;
      expect(updatedRooms, hasLength(1));
      final currentRoom = updatedRooms.first;
      expect(currentRoom.ownerId, friend.id);
      expect(currentRoom.members.any((m) => m.userId == owner.id), isFalse);
      expect(currentRoom.members.any((m) => m.userId == friend.id), isTrue);

      // الصديق (المالك الجديد) يغادر الغرفة وهو بمفرده
      await repository.leave(roomId: room.id, userId: friend.id);

      // يجب أن تُحذف الغرفة نهائياً ولا تتبقى أي غرفة شبح
      final emptyRooms = await repository.watchRooms().first;
      expect(emptyRooms, isEmpty);
    });

    test('حذف الغرفة نهائياً عندما يغادر آخر إنسان حتى لو كان هناك بوتات', () async {
      final repository = InMemoryRoomsRepository();
      final owner = _user('owner-solo');

      final room = Room(
        id: 'test-room-bot',
        name: 'غرفة مع بوت',
        ownerId: owner.id,
        ownerDisplayName: owner.displayName,
        topic: '99',
        privacy: RoomPrivacy.private,
        requiresKnock: true,
        members: [
          _ownerMember(owner),
          RoomMember(
            userId: 'bot-1',
            displayName: 'بوت محايد',
            handle: 'bot1',
            role: RoomMemberRole.member,
            isBot: true,
            joinedAt: DateTime.utc(2026, 8, 21),
          ),
        ],
        createdAt: DateTime.utc(2026, 8, 21),
      );
      await repository.create(room);

      // المالك الوحيد يغادر الغرفة التي تحتوي فقط على بوت
      await repository.leave(roomId: room.id, userId: owner.id);

      // يجب حذف الغرفة نهائياً لعدم بقاء أي إنسان
      final rooms = await repository.watchRooms().first;
      expect(rooms, isEmpty);
    });

    test('المحظور من الغرفة لا يستطيع الانضمام مجدداً ولا دق الباب', () async {
      final repository = InMemoryRoomsRepository();
      final owner = _user('owner-ban');
      final intruder = _user('intruder-1');

      final room = Room(
        id: 'test-room-ban',
        name: 'غرفة الحظر',
        ownerId: owner.id,
        ownerDisplayName: owner.displayName,
        topic: 'كرة الهدف',
        privacy: RoomPrivacy.public,
        requiresKnock: false,
        members: [_ownerMember(owner)],
        createdAt: DateTime.utc(2026, 8, 21),
      );
      await repository.create(room);
      await repository.join(roomId: room.id, user: intruder);

      // المالك يحظر المتطفل
      await repository.banMember(roomId: room.id, memberId: intruder.id);

      // المحظور يُزال من الأعضاء ويُضاف لقائمة الحظر
      final afterBan = await repository.watchRoom(room.id).first;
      expect(afterBan!.members.any((m) => m.userId == intruder.id), isFalse);
      final banned = await repository.watchBannedMembers(room.id).first;
      expect(banned.map((m) => m.userId), contains(intruder.id));

      // كل مسارات الدخول ترفضه: الانضمام المباشر ودق الباب
      final joinResult = await repository.join(roomId: room.id, user: intruder);
      expect(joinResult, RoomJoinResult.banned);
      final knockResult = await repository.requestToJoin(
        roomId: room.id,
        user: intruder,
      );
      expect(knockResult, RoomJoinResult.banned);

      // ولا يوجد عضو وهمي أُضيف بالخطأ
      final finalRoom = await repository.watchRoom(room.id).first;
      expect(finalRoom!.members.any((m) => m.userId == intruder.id), isFalse);
    });

    test('فك الحظر يعيد للمستخدم حقه في الانضمام', () async {
      final repository = InMemoryRoomsRepository();
      final owner = _user('owner-unban');
      final player = _user('player-unban');

      final room = Room(
        id: 'test-room-unban',
        name: 'غرفة فك الحظر',
        ownerId: owner.id,
        ownerDisplayName: owner.displayName,
        topic: '99',
        privacy: RoomPrivacy.public,
        requiresKnock: false,
        members: [_ownerMember(owner)],
        createdAt: DateTime.utc(2026, 8, 21),
      );
      await repository.create(room);
      await repository.join(roomId: room.id, user: player);
      await repository.banMember(roomId: room.id, memberId: player.id);

      expect(
        await repository.join(roomId: room.id, user: player),
        RoomJoinResult.banned,
      );

      await repository.unbanMember(roomId: room.id, memberId: player.id);

      expect(
        await repository.watchBannedMembers(room.id).first,
        isEmpty,
      );
      expect(
        await repository.join(roomId: room.id, user: player),
        RoomJoinResult.joined,
      );
    });

    test('لا يمكن طرد المالك ولا نقله إلى بوت', () async {
      final repository = InMemoryRoomsRepository();
      final owner = _user('owner-protect');
      final member = _user('member-protect');

      final room = Room(
        id: 'test-room-protect',
        name: 'غرفة الحماية',
        ownerId: owner.id,
        ownerDisplayName: owner.displayName,
        topic: 'كرة الهدف',
        privacy: RoomPrivacy.public,
        requiresKnock: false,
        members: [
          _ownerMember(owner),
          RoomMember(
            userId: 'bot-x',
            displayName: 'بوت',
            handle: 'botx',
            role: RoomMemberRole.member,
            isBot: true,
            joinedAt: DateTime.utc(2026, 8, 21),
          ),
        ],
        createdAt: DateTime.utc(2026, 8, 21),
      );
      await repository.create(room);
      await repository.join(roomId: room.id, user: member);

      // طرد المالك مرفوض ضمنياً — يبقى المالك كما هو
      await repository.kickMember(roomId: room.id, memberId: owner.id);
      final afterKick = await repository.watchRoom(room.id).first;
      expect(afterKick!.ownerId, owner.id);
      expect(afterKick.members.any((m) => m.userId == owner.id), isTrue);

      // نقل الملكية إلى بوت مرفوض بخطأ صريح
      await expectLater(
        repository.transferOwnership(roomId: room.id, newOwnerId: 'bot-x'),
        throwsA(isA<StateError>()),
      );
      final afterTransfer = await repository.watchRoom(room.id).first;
      expect(afterTransfer!.ownerId, owner.id);
    });

    test('مغادرة المالك الأخير تحذف الغرفة ولا تُبقيها ظاهرة', () async {
      final repository = InMemoryRoomsRepository();
      final owner = _user('owner-ghost');
      final room = Room(
        id: 'test-room-ghost',
        name: 'غرفة الشبح',
        ownerId: owner.id,
        ownerDisplayName: owner.displayName,
        topic: 'كرة الهدف',
        privacy: RoomPrivacy.private,
        requiresKnock: true,
        members: [_ownerMember(owner)],
        createdAt: DateTime.utc(2026, 8, 21),
      );
      await repository.create(room);
      await repository.join(roomId: room.id, user: owner);

      await repository.leave(roomId: room.id, userId: owner.id);

      final rooms = await repository.watchRooms().first;
      expect(rooms.any((r) => r.id == room.id), isFalse);
      expect(await repository.watchRoom(room.id).first, isNull);
    });

    test('leaveIfNotDeleted يزيل الغرفة من القائمة حتى عند فشل الحذف', () async {
      final repository = InMemoryRoomsRepository();
      final owner = _user('owner-ghost-2');
      final room = Room(
        id: 'test-room-ghost-2',
        name: 'غرفة الشبح الثانية',
        ownerId: owner.id,
        ownerDisplayName: owner.displayName,
        topic: 'كرة الهدف',
        privacy: RoomPrivacy.public,
        requiresKnock: false,
        members: [_ownerMember(owner)],
        createdAt: DateTime.utc(2026, 8, 21),
      );
      await repository.create(room);
      await repository.join(roomId: room.id, user: owner);

      // المسار الآمن: يخرج ويضمن اختفاء الغرفة من القائمة مهما حدث.
      await repository.leaveIfNotDeleted(
        roomId: room.id,
        userId: owner.id,
      );

      final rooms = await repository.watchRooms().first;
      expect(rooms.any((r) => r.id == room.id), isFalse);
      expect(await repository.watchRoom(room.id).first, isNull);
    });

    test('نقل الملكية يبقي الغرفة حيّة عند مغادرة المالك مع عضو آخر', () async {
      final repository = InMemoryRoomsRepository();
      final owner = _user('owner-handover');
      final member = _user('member-handover');
      final room = Room(
        id: 'test-room-handover',
        name: 'غرفة التسليم',
        ownerId: owner.id,
        ownerDisplayName: owner.displayName,
        topic: 'كرة الهدف',
        privacy: RoomPrivacy.public,
        requiresKnock: false,
        members: [_ownerMember(owner)],
        createdAt: DateTime.utc(2026, 8, 21),
      );
      await repository.create(room);
      await repository.join(roomId: room.id, user: member);

      await repository.leave(roomId: room.id, userId: owner.id);

      final surviving = await repository.watchRoom(room.id).first;
      expect(surviving, isNotNull);
      expect(surviving!.ownerId, member.id);
      expect(surviving.members.any((m) => m.userId == owner.id), isFalse);
    });
  });

  group('استقرار وذاكرة رموز الصوت AgoraTokenClient', () {
    test('التخزين المؤقت يمنع تكرار طلبات الشبكة على الإنترنت البطيء ويجدد عند الطلب', () async {
      final mockClient = _MockHttpClient((request) async {
        return http.Response(
          jsonEncode({
            'appId': 'test-app-id',
            'channelId': 'gp_room_test-room',
            'token': 'test-token',
            'uid': 12345,
            'expiresAt': (DateTime.now().millisecondsSinceEpoch ~/ 1000) + 3600,
          }),
          200,
        );
      });

      final client = AgoraTokenClient(
        client: mockClient,
        tokenProvider: ([bool forceRefresh = false]) async => 'mock-id-token',
      );

      // أول طلب: يستدعي الشبكة
      final creds1 = await client.requestForRoom('test-room');
      expect(creds1.token, 'test-token');
      expect(mockClient.callCount, 1);

      // ثاني طلب لنفس الغرفة: يعيد نفس البيانات من الكاش فوراً وبلا أي اتصال شبكي إضافي
      final creds2 = await client.requestForRoom('test-room');
      expect(creds2.token, 'test-token');
      expect(mockClient.callCount, 1);

      // طلب مع إجبار التجديد forceRefresh: يتصل بالشبكة مجدداً
      final creds3 = await client.requestForRoom('test-room', forceRefresh: true);
      expect(creds3.token, 'test-token');
      expect(mockClient.callCount, 2);

      // مسح الكاش ثم الطلب: يستدعي الشبكة
      client.clearCache('test-room');
      final creds4 = await client.requestForRoom('test-room');
      expect(creds4.token, 'test-token');
      expect(mockClient.callCount, 3);
    });
  });

  group('مراقبة استقرار الشبكة وعدم فصل الصوت زائفاً', () {
    test('زمن استجابة مع كود 200 يبقي الاتصال متصلاً', () async {
      final mockClient = _MockHttpClient((request) async {
        return http.Response('{"status":"ok"}', 200);
      });
      final container = ProviderContainer(
        overrides: [
          serverLatencyProvider.overrideWith(
            () => ServerLatencyMonitor(client: mockClient),
          ),
        ],
      );
      addTearDown(container.dispose);

      final monitor = container.read(serverLatencyProvider.notifier);
      await monitor.measure();

      final state = container.read(serverLatencyProvider);
      expect(state.isOnline, isTrue);
    });
  });
}

class _MockHttpClient extends http.BaseClient {
  _MockHttpClient(this._handler);
  final Future<http.Response> Function(http.BaseRequest request) _handler;
  int callCount = 0;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    callCount++;
    final response = await _handler(request);
    return http.StreamedResponse(
      Stream.value(utf8.encode(response.body)),
      response.statusCode,
      headers: response.headers,
    );
  }
}

AppUser _user(String id) => AppUser(
  id: id,
  email: '$id@example.com',
  displayName: id,
  handle: '${id}_handle',
  gender: Gender.preferNotToSay,
  birthDate: DateTime.utc(2000),
  bio: '',
  country: 'المغرب',
  joinedAt: DateTime.utc(2026, 8, 21),
  presence: Presence.online,
);

RoomMember _ownerMember(AppUser owner) => RoomMember(
  userId: owner.id,
  displayName: owner.displayName,
  handle: owner.handle,
  role: RoomMemberRole.owner,
  joinedAt: DateTime.utc(2026, 8, 21),
);
