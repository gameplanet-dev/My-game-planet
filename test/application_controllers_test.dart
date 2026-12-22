import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gameplanet/src/features/auth/application/session_controller.dart';
import 'package:gameplanet/src/features/auth/data/user_profile_repository.dart';
import 'package:gameplanet/src/features/social/data/social_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:gameplanet/src/features/rooms/application/room_chat_controller.dart';
import 'package:gameplanet/src/features/rooms/application/rooms_controller.dart';
import 'package:gameplanet/src/features/games/data/goalball_repository.dart';
import 'package:gameplanet/src/core/voice/agora_voice_service.dart';
import 'package:gameplanet/src/features/rooms/data/room_invitation_repository.dart';
import 'package:gameplanet/src/features/rooms/application/voice_room_controller.dart';
import 'package:gameplanet/src/shared/models/app_session.dart';
import 'package:gameplanet/src/shared/models/app_user.dart';
import 'package:gameplanet/src/shared/models/friendship.dart';
import 'package:gameplanet/src/shared/models/room.dart';
import 'package:gameplanet/src/shared/models/room_invitation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() => SharedPreferences.setMockInitialValues({}));

  group('تدفق الهوية', () {
    test('يكمل ملف اللاعب بعد المصادقة التمهيدية', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(authControllerProvider.notifier);

      await controller.beginAuthenticationPreview(email: 'player@example.com');
      expect(
        container.read(authControllerProvider).status,
        SessionStatus.profileIncomplete,
      );

      await controller.completeProfile(
        displayName: 'لاعب',
        handle: 'player_1',
        gender: Gender.preferNotToSay,
        bio: 'نبذة اختبارية',
        country: 'المغرب',
      );

      final session = container.read(authControllerProvider);
      expect(session.status, SessionStatus.authenticated);
      expect(session.user?.handle, 'player_1');
      expect(session.user?.country, 'المغرب');
    });

    test('يرفض استكمال الملف الشخصي عندما تكون الدولة فارغة', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(authControllerProvider.notifier);
      await controller.beginAuthenticationPreview(email: 'country@example.com');

      await expectLater(
        controller.completeProfile(
          displayName: 'لاعب',
          handle: 'country_1',
          gender: Gender.preferNotToSay,
          bio: '',
          country: ' ',
        ),
        throwsA(isA<StateError>()),
      );
      expect(
        container.read(authControllerProvider).status,
        SessionStatus.profileIncomplete,
      );
    });

    test('يهيئ تاريخ الانضمام للحساب القديم مرة واحدة فقط', () async {
      final repository = InMemoryUserProfileRepository();
      final legacyUser = _user('legacy-user', 'لاعب قديم');
      await repository.save(legacyUser);

      await repository.ensureJoinedAt(legacyUser.id);
      final migrated = await repository.findById(legacyUser.id);
      expect(migrated?.joinedAt, isNotNull);

      final firstJoinedAt = migrated!.joinedAt;
      await repository.ensureJoinedAt(legacyUser.id);
      final reloaded = await repository.findById(legacyUser.id);
      expect(reloaded?.joinedAt, firstJoinedAt);
    });
  });

  group('الغرف', () {
    test('ينشئ غرفة خاصة من دون حفظ تلقائي للمالك', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(roomsControllerProvider.notifier);
      final owner = _user('owner', 'مالك');

      await Future<void>.delayed(Duration.zero);

      final room = await controller.create(
        owner: owner,
        name: 'غرفة المالك',
        topic: 'عام',
        privacy: RoomPrivacy.private,
        requiresKnock: true,
      );

      expect(container.read(roomsControllerProvider), hasLength(1));
      expect(room.isOwner(owner.id), isTrue);
      expect(room.isMember(owner.id), isTrue);
      expect(room.requiresKnock, isTrue);
    });

    test('يحذف غرفة المالك نهائياً عند طلب الحذف', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(roomsControllerProvider.notifier);
      final owner = _user('owner', 'مالك');

      await Future<void>.delayed(Duration.zero);
      final room = await controller.create(
        owner: owner,
        name: 'غرفة للحذف',
        topic: 'عام',
        privacy: RoomPrivacy.public,
        requiresKnock: false,
      );

      await controller.deleteRoom(roomId: room.id);
      expect(controller.byId(room.id), isNull);
    });

    test(
      'ينقل الملكية ثم يسمح للمالك السابق بالمغادرة عند وجود عضو آخر',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);
        final controller = container.read(roomsControllerProvider.notifier);
        final owner = _user('handoff-owner', 'المالك');
        final member = _user('handoff-member', 'العضو الجديد');

        await Future<void>.delayed(Duration.zero);
        final room = await controller.create(
          owner: owner,
          name: 'غرفة انتقال الملكية',
          topic: 'عام',
          privacy: RoomPrivacy.public,
          requiresKnock: false,
        );
        await controller.join(roomId: room.id, user: member);
        await controller.transferOwnership(
          roomId: room.id,
          newOwnerId: member.id,
        );
        await controller.leave(roomId: room.id, userId: owner.id);

        final remainingRoom = controller.byId(room.id);
        expect(remainingRoom, isNotNull);
        expect(remainingRoom!.ownerId, member.id);
        expect(remainingRoom.members, hasLength(1));
        expect(remainingRoom.members.single.userId, member.id);
        expect(
          remainingRoom.lastModerationEvent?.type,
          RoomModerationEventType.ownershipTransferred,
        );
      },
    );

    test('يطلب دق الباب عند محاولة دخول غرفة خاصة', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(roomsControllerProvider.notifier);
      final owner = _user('owner', 'مالك');
      final visitor = _user('visitor', 'زائر');

      await Future<void>.delayed(Duration.zero);
      final room = await controller.create(
        owner: owner,
        name: 'غرفة خاصة',
        topic: 'اجتماعي',
        privacy: RoomPrivacy.private,
        requiresKnock: true,
      );

      final result = await controller.join(roomId: room.id, user: visitor);
      expect(result, RoomJoinResult.knockRequired);
      expect(controller.byId(room.id)?.members, hasLength(1));
    });

    test('يفصل وضع المستمع للألعاب بين الاختيار الذاتي وفرض المالك', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(roomsControllerProvider.notifier);
      final owner = _user('listener-owner', 'مالك');
      final player = _user('listener-player', 'لاعب');

      await Future<void>.delayed(Duration.zero);
      final room = await controller.create(
        owner: owner,
        name: 'غرفة لعبة',
        topic: 'عام',
        privacy: RoomPrivacy.public,
        requiresKnock: false,
      );
      await controller.join(roomId: room.id, user: player);

      await controller.setSelfGameListener(
        roomId: room.id,
        userId: player.id,
        enabled: true,
      );
      var member = controller
          .byId(room.id)!
          .members
          .firstWhere((item) => item.userId == player.id);
      expect(member.isGameListener, isTrue);
      expect(member.isGameListenerForcedByOwner, isFalse);

      await controller.setMemberListener(
        roomId: room.id,
        memberId: player.id,
        enabled: true,
      );
      member = controller
          .byId(room.id)!
          .members
          .firstWhere((item) => item.userId == player.id);
      expect(member.isGameListenerForcedByOwner, isTrue);
      await expectLater(
        controller.setSelfGameListener(
          roomId: room.id,
          userId: player.id,
          enabled: false,
        ),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('كرة الهدف', () {
    test('يبدأ كرة الهدف بلاعبين نشطين فقط ويثبت ترتيب البداية', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final rooms = container.read(roomsControllerProvider.notifier);
      final goalball = InMemoryGoalballRepository();
      final owner = _user('goalball-owner', 'المالك');
      final player = _user('goalball-player', 'اللاعب الثاني');

      await Future<void>.delayed(Duration.zero);
      final room = await rooms.create(
        owner: owner,
        name: 'كرة الهدف',
        topic: 'كرة الهدف',
        privacy: RoomPrivacy.public,
        requiresKnock: false,
        type: RoomTableType.goalball,
      );
      await rooms.join(roomId: room.id, user: player);
      final match = await goalball.startMatch(
        room: rooms.byId(room.id)!,
        ownerId: owner.id,
      );

      expect(match.playerOneId, owner.id);
      expect(match.playerTwoId, player.id);
      expect(match.ballHolderId, owner.id);
      expect(match.targetScore, 5);
    });

    test('يمنع بدء كرة الهدف مع أكثر من لاعبين نشطين', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final rooms = container.read(roomsControllerProvider.notifier);
      final goalball = InMemoryGoalballRepository();
      final owner = _user('goalball-many-owner', 'المالك');
      final second = _user('goalball-many-second', 'الثاني');
      final third = _user('goalball-many-third', 'الثالث');

      await Future<void>.delayed(Duration.zero);
      final room = await rooms.create(
        owner: owner,
        name: 'كرة هدف مزدحمة',
        topic: 'كرة الهدف',
        privacy: RoomPrivacy.public,
        requiresKnock: false,
        type: RoomTableType.goalball,
      );
      await rooms.join(roomId: room.id, user: second);
      await rooms.join(roomId: room.id, user: third);
      await expectLater(
        goalball.startMatch(room: rooms.byId(room.id)!, ownerId: owner.id),
        throwsA(isA<StateError>()),
      );
    });
  });

  group('الدردشة النصية', () {
    test('يبث رسالة إلى الغرفة الصحيحة فقط', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(roomChatControllerProvider.notifier);

      await controller.send(
        roomId: 'room-a',
        senderId: 'user-a',
        senderDisplayName: 'لاعب',
        body: 'مرحبا بالفريق',
      );

      final roomAMessages = await controller.watchMessages('room-a').first;
      final roomBMessages = await controller.watchMessages('room-b').first;
      expect(roomAMessages, hasLength(1));
      expect(roomAMessages.single.body, 'مرحبا بالفريق');
      expect(roomBMessages, isEmpty);
    });
  });

  group('الصداقات والرسائل الخاصة', () {
    test(
      'ينقل الطلب بين المرسلة والمستلمة ثم يتيح مراسلة الصديق المتصل',
      () async {
        final repository = InMemorySocialRepository();
        final sender = _user('sender', 'مرسل');
        final recipient = _user('recipient', 'مستلم');

        await repository.sendFriendRequest(
          requester: sender,
          recipient: recipient,
        );

        final senderRelations = await repository
            .watchFriendships(sender.id)
            .first;
        final recipientRelations = await repository
            .watchFriendships(recipient.id)
            .first;
        expect(senderRelations.single.status, FriendshipStatus.sent);
        expect(recipientRelations.single.status, FriendshipStatus.received);

        await repository.acceptFriendRequest(
          requestId: senderRelations.single.requestId,
          recipientId: recipient.id,
        );
        final accepted = await repository.watchFriendships(sender.id).first;
        expect(accepted.single.status, FriendshipStatus.accepted);

        await repository.sendDirectMessage(
          sender: sender,
          recipient: recipient,
          body: 'مرحبا يا صديقي',
        );
        final conversationId = socialConversationId(sender.id, recipient.id);
        final messages = await repository.watchMessages(conversationId).first;
        final inbox = await repository.watchConversations(recipient.id).first;
        expect(messages.single.body, 'مرحبا يا صديقي');
        expect(inbox.single.unreadCount, 1);

        await repository.markConversationRead(
          conversationId: conversationId,
          userId: recipient.id,
        );
        final readInbox = await repository
            .watchConversations(recipient.id)
            .first;
        expect(readInbox.single.unreadCount, 0);
      },
    );

    test('يقبل الرسالة الخاصة بطول 300 حرف ويرفض 301 حرفاً', () async {
      final repository = InMemorySocialRepository();
      final sender = _user('limit-sender', 'مرسل');
      final recipient = _user('limit-recipient', 'مستلم');
      await repository.sendFriendRequest(
        requester: sender,
        recipient: recipient,
      );
      final request = await repository
          .watchFriendship(userId: sender.id, otherUserId: recipient.id)
          .first;
      await repository.acceptFriendRequest(
        requestId: request!.requestId,
        recipientId: recipient.id,
      );

      await repository.sendDirectMessage(
        sender: sender,
        recipient: recipient,
        body: 'أ' * 300,
      );
      await expectLater(
        repository.sendDirectMessage(
          sender: sender,
          recipient: recipient,
          body: 'أ' * 301,
        ),
        throwsA(isA<StateError>()),
      );
    });

    test('يلغي الطلب المعلق ثم يزيل الصديق بعد القبول', () async {
      final repository = InMemorySocialRepository();
      final sender = _user('cancel-sender', 'مرسل');
      final recipient = _user('cancel-recipient', 'مستلم');

      await repository.sendFriendRequest(
        requester: sender,
        recipient: recipient,
      );
      var relation = await repository
          .watchFriendship(userId: sender.id, otherUserId: recipient.id)
          .first;
      await repository.cancelFriendRequest(
        requestId: relation!.requestId,
        requesterId: sender.id,
      );
      relation = await repository
          .watchFriendship(userId: sender.id, otherUserId: recipient.id)
          .first;
      expect(relation?.status, FriendshipStatus.rejected);

      await repository.sendFriendRequest(
        requester: sender,
        recipient: recipient,
      );
      relation = await repository
          .watchFriendship(userId: sender.id, otherUserId: recipient.id)
          .first;
      await repository.acceptFriendRequest(
        requestId: relation!.requestId,
        recipientId: recipient.id,
      );
      await repository.removeFriend(
        requestId: relation.requestId,
        userId: sender.id,
        otherUserId: recipient.id,
      );
      relation = await repository
          .watchFriendship(userId: sender.id, otherUserId: recipient.id)
          .first;
      expect(relation?.status, FriendshipStatus.rejected);
    });
  });

  group('دعوات الغرف', () {
    test('تظهر الدعوة المنتهية بالحالة المنتهية حتى إن بقيت في التخزين', () {
      final invitation = RoomInvitation(
        id: 'expired',
        senderId: 'sender',
        senderDisplayName: 'مرسل',
        recipientId: 'recipient',
        roomId: 'room',
        roomName: 'غرفة',
        expiresAt: DateTime.now().subtract(const Duration(seconds: 1)),
        status: InvitationStatus.pending,
        createdAt: DateTime.now().subtract(const Duration(minutes: 3)),
      );
      expect(invitation.hasExpired, isTrue);
      expect(invitation.effectiveStatus, InvitationStatus.expired);
    });

    test('يسمح المستودع الذاكري بدعوة الصديق غير المتصل', () async {
      final repository = InMemoryRoomInvitationRepository();
      final sender = _user('invite-sender', 'مرسل');
      final recipient = _user(
        'invite-recipient',
        'مستلم',
      ).copyWith(presence: Presence.offline);
      await repository.sendInvitation(
        sender: sender,
        recipient: recipient,
        roomId: 'room',
        roomName: 'غرفة',
      );
      final invitations = await repository
          .watchReceivedInvitations(recipient.id)
          .first;
      expect(invitations, hasLength(1));
      expect(invitations.single.status, InvitationStatus.pending);
    });
  });

  group('تحكم المحادثة الصوتية', () {
    test('لا يغير حالة الميكروفون أو الاستماع قبل الاتصال الفعلي', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final controller = container.read(voiceRoomControllerProvider.notifier);

      expect(
        container.read(voiceRoomControllerProvider).isMicrophoneMuted,
        isTrue,
      );
      expect(
        container.read(voiceRoomControllerProvider).isListeningSuspended,
        isFalse,
      );

      final changed = await controller.toggleMicrophone();
      // يجب أن يُرجع false لأنه لم يتصل بعد، فلا يُوهم الواجهة بنجاح.
      expect(changed, isFalse);
      await controller.toggleListening();
      final state = container.read(voiceRoomControllerProvider);
      expect(state.isMicrophoneMuted, isTrue);
      expect(state.isListeningSuspended, isFalse);
      expect(state.speakingUids, isEmpty);
      expect(state.isLocalSpeaking, isFalse);
      expect(state.mutedUids, isEmpty);
    });

    test('يحسب معرّف Agora الرقمي المتوافق ثابتاً من معرّف المستخدم', () {
      final uid1 = agoraUidForUserId('user_123');
      final uid2 = agoraUidForUserId('user_123');
      final uid3 = agoraUidForUserId('other_user');

      expect(uid1, equals(uid2));
      expect(uid1, isPositive);
      expect(uid1, isNot(equals(uid3)));
      expect(uid1, equals(2163974318));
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
