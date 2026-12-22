import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gameplanet/src/core/audio/audio_feedback_service.dart';
import 'package:gameplanet/src/features/auth/application/session_controller.dart';
import 'package:gameplanet/src/features/rooms/application/active_room_controller.dart';
import 'package:gameplanet/src/features/rooms/data/firestore_rooms_repository.dart';
import 'package:gameplanet/src/shared/models/app_session.dart';
import 'package:gameplanet/src/shared/models/app_user.dart';
import 'package:gameplanet/src/shared/models/room.dart';
import 'package:gameplanet/src/shared/models/room_join_request.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TestAudioFeedbackService extends Fake implements AudioFeedbackService {
  final List<AppSound> playedSounds = [];

  @override
  Future<void> play(AppSound sound, {double speed = 1.0}) async {
    playedSounds.add(sound);
  }

  /// يحاكي تسلسل الدخول الحقيقي في [AudioFeedbackService]:
  /// غرفة خاصة أو «دقّ الباب» تُسمع صوت فتح الباب ثم انضمام العضو،
  /// والغرفة العامة تُسمع انضمام العضو فقط.
  @override
  Future<void> playRoomEntrySequence({required bool isPrivateOrKnock}) async {
    if (isPrivateOrKnock) {
      playedSounds.add(AppSound.doorOpen);
    }
    playedSounds.add(AppSound.roomMemberJoined);
  }
}

class FakeRoomsRepository extends Fake implements RoomsRepository {
  final _roomControllers = <String, StreamController<Room?>>{};
  final _lastRooms = <String, Room?>{};
  final _joinRequestControllers =
      <String, StreamController<List<RoomJoinRequest>>>{};
  final _lastJoinRequests = <String, List<RoomJoinRequest>>{};

  StreamController<Room?> _getRoomController(String roomId) {
    return _roomControllers.putIfAbsent(
      roomId,
      () => StreamController<Room?>.broadcast(onListen: () {
        if (_lastRooms.containsKey(roomId)) {
          _roomControllers[roomId]?.add(_lastRooms[roomId]);
        }
      }),
    );
  }

  StreamController<List<RoomJoinRequest>> _getJoinRequestController(
    String roomId,
  ) {
    return _joinRequestControllers.putIfAbsent(
      roomId,
      () => StreamController<List<RoomJoinRequest>>.broadcast(onListen: () {
        if (_lastJoinRequests.containsKey(roomId)) {
          _joinRequestControllers[roomId]?.add(_lastJoinRequests[roomId]!);
        }
      }),
    );
  }

  void emitRoom(Room? room, {required String roomId}) {
    _lastRooms[roomId] = room;
    _getRoomController(roomId).add(room);
  }

  void emitJoinRequests(List<RoomJoinRequest> requests, {required String roomId}) {
    _lastJoinRequests[roomId] = requests;
    _getJoinRequestController(roomId).add(requests);
  }

  @override
  Stream<Room?> watchRoom(String roomId) {
    return _getRoomController(roomId).stream;
  }

  /// يعيد آخر غرفة بُثّت لهذا المعرّف — أي نفس ما كان سيراه `watchRoom`
  /// لو استمع أحدهم. يكفي لأن الاختبارات هنا لا تختبر شبكة حقيقية، وإنما
  /// تُبرهن أن الشاشة تسلك مسار المستودع لا مسار Firestore المباشر.
  @override
  Future<Room?> getRoom(String roomId) async => _lastRooms[roomId];

  @override
  Stream<List<RoomJoinRequest>> watchJoinRequests(String roomId) {
    return _getJoinRequestController(roomId).stream;
  }

  void dispose() {
    for (final c in _roomControllers.values) {
      c.close();
    }
    for (final c in _joinRequestControllers.values) {
      c.close();
    }
  }
}

class FakeAuthController extends AuthController {
  FakeAuthController(this._user);
  final AppUser _user;

  @override
  AppSession build() {
    return AppSession(
      status: SessionStatus.authenticated,
      user: _user,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
  });

  final currentUser = AppUser(
    id: 'user-me',
    email: 'me@example.com',
    displayName: 'أنا',
    handle: 'me_1',
    gender: Gender.preferNotToSay,
    birthDate: DateTime(2000),
    bio: '',
    presence: Presence.online,
    country: 'المغرب',
  );

  test('تتبع انضمام وخروج الأعضاء وتشغيل الأصوات المناسبة عالمياً', () async {
    final fakeAudio = TestAudioFeedbackService();
    final fakeRepo = FakeRoomsRepository();

    final container = ProviderContainer(
      overrides: [
        audioFeedbackProvider.overrideWithValue(fakeAudio),
        roomsRepositoryProvider.overrideWithValue(fakeRepo),
        authControllerProvider.overrideWith(() => FakeAuthController(currentUser)),
      ],
    );
    addTearDown(() {
      fakeRepo.dispose();
      container.dispose();
    });

    // الاستماع للمراقب العام للغرفة
    container.listen(activeRoomControllerProvider, (_, _) {});

    final roomId = 'room-101';
    final initialRoom = Room(
      id: roomId,
      name: 'غرفة الاختبار',
      ownerId: currentUser.id,
      ownerDisplayName: currentUser.displayName,
      topic: 'محادثة',
      privacy: RoomPrivacy.public,
      requiresKnock: false,
      members: [
        RoomMember(
          userId: currentUser.id,
          displayName: currentUser.displayName,
          handle: currentUser.handle,
          role: RoomMemberRole.owner,
          joinedAt: DateTime.utc(2026, 9, 11),
        ),
      ],
      createdAt: DateTime.utc(2026, 9, 11),
    );

    // تفعيل الغرفة النشطة
    container.read(activeRoomIdProvider.notifier).setActiveRoom(roomId);
    fakeRepo.emitRoom(initialRoom, roomId: roomId);
    await pumpEventQueue();

    // في البداية لا توجد أصوات انضمام لأن المستخدم هو العضو الأولي
    expect(fakeAudio.playedSounds, isEmpty);

    // انضمام عضو جديد إلى الغرفة العامة
    final updatedRoomWithGuest = Room(
      id: roomId,
      name: 'غرفة الاختبار',
      ownerId: currentUser.id,
      ownerDisplayName: currentUser.displayName,
      topic: 'محادثة',
      privacy: RoomPrivacy.public,
      requiresKnock: false,
      members: [
        ...initialRoom.members,
        RoomMember(
          userId: 'user-guest',
          displayName: 'الضيف الأول',
          handle: 'guest_1',
          role: RoomMemberRole.member,
          joinedAt: DateTime.utc(2026, 9, 11, 0, 1),
        ),
      ],
      createdAt: DateTime.utc(2026, 9, 11),
    );

    fakeRepo.emitRoom(updatedRoomWithGuest, roomId: roomId);
    await pumpEventQueue();

    // تحقق من تشغيل صوت انضمام العضو فوراً
    expect(fakeAudio.playedSounds, contains(AppSound.roomMemberJoined));
    fakeAudio.playedSounds.clear();

    // خروج العضو
    fakeRepo.emitRoom(initialRoom, roomId: roomId);
    await pumpEventQueue();

    // تحقق من تشغيل صوت مغادرة العضو فوراً
    expect(fakeAudio.playedSounds, contains(AppSound.roomMemberLeft));
    fakeAudio.playedSounds.clear();
  });

  test('تشغيل صوت فتح الباب عند انضمام عضو لغرفة خاصة', () async {
    final fakeAudio = TestAudioFeedbackService();
    final fakeRepo = FakeRoomsRepository();

    final container = ProviderContainer(
      overrides: [
        audioFeedbackProvider.overrideWithValue(fakeAudio),
        roomsRepositoryProvider.overrideWithValue(fakeRepo),
        authControllerProvider.overrideWith(() => FakeAuthController(currentUser)),
      ],
    );
    addTearDown(() {
      fakeRepo.dispose();
      container.dispose();
    });

    container.listen(activeRoomControllerProvider, (_, _) {});

    final roomId = 'room-private';
    final privateRoom = Room(
      id: roomId,
      name: 'غرفة خاصة',
      ownerId: currentUser.id,
      ownerDisplayName: currentUser.displayName,
      topic: 'خاص',
      privacy: RoomPrivacy.private,
      requiresKnock: true,
      members: [
        RoomMember(
          userId: currentUser.id,
          displayName: currentUser.displayName,
          handle: currentUser.handle,
          role: RoomMemberRole.owner,
          joinedAt: DateTime.utc(2026, 9, 11),
        ),
      ],
      createdAt: DateTime.utc(2026, 9, 11),
    );

    container.read(activeRoomIdProvider.notifier).setActiveRoom(roomId);
    fakeRepo.emitRoom(privateRoom, roomId: roomId);
    await pumpEventQueue();

    expect(fakeAudio.playedSounds, isEmpty);

    // انضمام عضو جديد للغرفة الخاصة
    final roomWithGuest = Room(
      id: roomId,
      name: 'غرفة خاصة',
      ownerId: currentUser.id,
      ownerDisplayName: currentUser.displayName,
      topic: 'خاص',
      privacy: RoomPrivacy.private,
      requiresKnock: true,
      members: [
        ...privateRoom.members,
        RoomMember(
          userId: 'user-friend',
          displayName: 'صديق',
          handle: 'friend_1',
          role: RoomMemberRole.member,
          joinedAt: DateTime.utc(2026, 9, 11, 0, 1),
        ),
      ],
      createdAt: DateTime.utc(2026, 9, 11),
    );

    fakeRepo.emitRoom(roomWithGuest, roomId: roomId);
    await pumpEventQueue();

    // في الغرفة الخاصة يتم تشغيل صوت فتح الباب
    expect(fakeAudio.playedSounds, contains(AppSound.doorOpen));
  });

  test('تشغيل صوت الدق عند وصول طلب استئذان للمالك', () async {
    final fakeAudio = TestAudioFeedbackService();
    final fakeRepo = FakeRoomsRepository();

    final container = ProviderContainer(
      overrides: [
        audioFeedbackProvider.overrideWithValue(fakeAudio),
        roomsRepositoryProvider.overrideWithValue(fakeRepo),
        authControllerProvider.overrideWith(() => FakeAuthController(currentUser)),
      ],
    );
    addTearDown(() {
      fakeRepo.dispose();
      container.dispose();
    });

    container.listen(activeRoomControllerProvider, (_, _) {});

    final roomId = 'room-private-knock';
    final privateRoom = Room(
      id: roomId,
      name: 'غرفة خاصة',
      ownerId: currentUser.id,
      ownerDisplayName: currentUser.displayName,
      topic: 'خاص',
      privacy: RoomPrivacy.private,
      requiresKnock: true,
      members: [
        RoomMember(
          userId: currentUser.id,
          displayName: currentUser.displayName,
          handle: currentUser.handle,
          role: RoomMemberRole.owner,
          joinedAt: DateTime.utc(2026, 9, 11),
        ),
      ],
      createdAt: DateTime.utc(2026, 9, 11),
    );

    container.read(activeRoomIdProvider.notifier).setActiveRoom(roomId);
    fakeRepo.emitRoom(privateRoom, roomId: roomId);
    fakeRepo.emitJoinRequests([], roomId: roomId);
    await pumpEventQueue();

    expect(fakeAudio.playedSounds, isEmpty);

    // وصول طلب استئذان جديد — داقّ واحد، فالطرق مرّة واحدة.
    fakeRepo.emitJoinRequests([
      RoomJoinRequest(
        roomId: roomId,
        userId: 'knocker-1',
        displayName: 'طارق الباب',
        handle: 'knocker',
        status: RoomJoinRequestStatus.pending,
        requestedAt: DateTime.utc(2026, 9, 11, 0, 2),
      ),
    ], roomId: roomId);
    await pumpEventQueue();

    // **العقد:** طرقٌ واحد لكل داقّ — لا مرّتين. والعدد واحد بالضبط لا
    // «واحد على الأقلّ»، لأن تكرار الطرق لنفس الشخص إزعاج لا تأكيد.
    //
    // وكان هنا `equals(2)` منذ الالتزام الأول: يزعم أن الطرق يُسمع مرّتين
    // لداقٍّ واحد. **ولا سبيل لأن يتحقّق أصلاً** — هذا الاختبار يبثّ إشارة
    // واحدة (`emitJoinRequests`)، و`FakeRoomsRepository` لا يُعرّف
    // `watchModerationEvents` فمسار حدث الإشراف (الذي يحمل `doorKnock`
    // احتياطاً) لا يُشغَّل هنا إطلاقاً. فالرقم كان خطأً مكتوباً لا سلوكاً
    // مقصوداً، و`flutter test` لم يكن يُشغَّل محلياً فبقي سنتين بلا كشف.
    // كشفه CI في أول تشغيل — وهذا بالضبط ما وُجد له.
    expect(
      fakeAudio.playedSounds.where((s) => s == AppSound.doorKnock).length,
      equals(1),
      reason: 'طرقٌ واحد لكل داقّ، لا تكرار',
    );
  });

  test('تتبع أحداث الإشراف وتغييرات اتصال الصوت والحضور عالمياً', () async {
    final fakeAudio = TestAudioFeedbackService();
    final fakeRepo = FakeRoomsRepository();

    final container = ProviderContainer(
      overrides: [
        audioFeedbackProvider.overrideWithValue(fakeAudio),
        roomsRepositoryProvider.overrideWithValue(fakeRepo),
        authControllerProvider.overrideWith(() => FakeAuthController(currentUser)),
      ],
    );
    addTearDown(() {
      fakeRepo.dispose();
      container.dispose();
    });

    container.listen(activeRoomControllerProvider, (_, _) {});

    final roomId = 'room-moderation';
    final initialRoom = Room(
      id: roomId,
      name: 'غرفة الإشراف',
      ownerId: currentUser.id,
      ownerDisplayName: currentUser.displayName,
      topic: 'إشراف',
      privacy: RoomPrivacy.public,
      requiresKnock: false,
      members: [
        RoomMember(
          userId: currentUser.id,
          displayName: currentUser.displayName,
          handle: currentUser.handle,
          role: RoomMemberRole.owner,
          joinedAt: DateTime.utc(2026, 9, 11),
        ),
        RoomMember(
          userId: 'user-member-2',
          displayName: 'عضو 2',
          handle: 'member_2',
          role: RoomMemberRole.member,
          joinedAt: DateTime.utc(2026, 9, 11),
          voiceConnectionStatus: RoomVoiceConnectionStatus.connected,
          roomConnectionStatus: RoomConnectionStatus.connected,
        ),
      ],
      createdAt: DateTime.utc(2026, 9, 11),
    );

    container.read(activeRoomIdProvider.notifier).setActiveRoom(roomId);
    fakeRepo.emitRoom(initialRoom, roomId: roomId);
    await pumpEventQueue();

    expect(fakeAudio.playedSounds, isEmpty);

    // حدث إشراف: تفعيل وضع المتفرج
    final roomWithSpectator = Room(
      id: roomId,
      name: 'غرفة الإشراف',
      ownerId: currentUser.id,
      ownerDisplayName: currentUser.displayName,
      topic: 'إشراف',
      privacy: RoomPrivacy.public,
      requiresKnock: false,
      members: initialRoom.members,
      createdAt: DateTime.utc(2026, 9, 11),
      lastModerationEvent: const RoomModerationEvent(
        id: 'mod-1',
        memberId: 'user-member-2',
        memberDisplayName: 'عضو 2',
        type: RoomModerationEventType.spectatorEnabled,
      ),
    );

    fakeRepo.emitRoom(roomWithSpectator, roomId: roomId);
    await pumpEventQueue();

    expect(fakeAudio.playedSounds, contains(AppSound.spectatorModeEnabled));
    fakeAudio.playedSounds.clear();

    // فقدان اتصال الصوت لعضو 2
    final roomWithVoiceLost = Room(
      id: roomId,
      name: 'غرفة الإشراف',
      ownerId: currentUser.id,
      ownerDisplayName: currentUser.displayName,
      topic: 'إشراف',
      privacy: RoomPrivacy.public,
      requiresKnock: false,
      members: [
        initialRoom.members.first,
        RoomMember(
          userId: 'user-member-2',
          displayName: 'عضو 2',
          handle: 'member_2',
          role: RoomMemberRole.member,
          joinedAt: DateTime.utc(2026, 9, 11),
          voiceConnectionStatus: RoomVoiceConnectionStatus.connectionLost,
          roomConnectionStatus: RoomConnectionStatus.connected,
        ),
      ],
      createdAt: DateTime.utc(2026, 9, 11),
      lastModerationEvent: roomWithSpectator.lastModerationEvent,
    );

    fakeRepo.emitRoom(roomWithVoiceLost, roomId: roomId);
    await pumpEventQueue();

    // **ولا نغمة لفقدان غيره — وهذا تغيير مقصود.**
    //
    // كانت النغمة الواحدة تعني **أربعة** معانٍ: فقداني أنا، وفقدان عضو آخر،
    // وفقدان صوته، وتعثّر خادم اللعبة. فمن انقطع عضو آخر ظنّ أن اتصاله هو الذي
    // انقطع. والقاعدة الآن: **النغمة تعني اتصالي أنا وحده**؛ وما يخصّ غيري
    // يُقال بالكلام لأن المعلومة المهمّة فيه **من** لا **ماذا**.
    expect(
      fakeAudio.playedSounds,
      isNot(contains(AppSound.connectionLost)),
      reason: 'نغمة فقدان غيري تُلبس على السامع انقطاع اتصاله هو',
    );
    fakeAudio.playedSounds.clear();

    // استعادة اتصال الصوت
    final roomWithVoiceRestored = Room(
      id: roomId,
      name: 'غرفة الإشراف',
      ownerId: currentUser.id,
      ownerDisplayName: currentUser.displayName,
      topic: 'إشراف',
      privacy: RoomPrivacy.public,
      requiresKnock: false,
      members: [
        initialRoom.members.first,
        RoomMember(
          userId: 'user-member-2',
          displayName: 'عضو 2',
          handle: 'member_2',
          role: RoomMemberRole.member,
          joinedAt: DateTime.utc(2026, 9, 11),
          voiceConnectionStatus: RoomVoiceConnectionStatus.connected,
          roomConnectionStatus: RoomConnectionStatus.connected,
        ),
      ],
      createdAt: DateTime.utc(2026, 9, 11),
      lastModerationEvent: roomWithSpectator.lastModerationEvent,
    );

    fakeRepo.emitRoom(roomWithVoiceRestored, roomId: roomId);
    await pumpEventQueue();

    // ولا نغمة لاستعادته هو أيضاً: الصوت كله لاتصالي أنا.
    expect(
      fakeAudio.playedSounds,
      isNot(contains(AppSound.connectionRestored)),
      reason: 'نغمة استعادة غيري تُلبس على السامع عودة اتصاله هو',
    );
  });

  // **⛔ ثغرة ع١٧: انقطاعي أنا لم يكن يُعلَن.** كان `_trackRoomPresenceChanges`
  // يُعلن انقطاع **الآخرين** ثم `continue` على نفسي بلا مقابل. وكان ذلك
  // مخفياً لأن **اللعبة** كانت تُعلنه («فُقد الاتصال باللعبة…»)، فلمّا نُقل
  // الإخبار عن الاتصال إلى المنصّة ظهرت الثغرة. **والاختبار يحرس الموضعين
  // معاً:** أن «أنا» صار لي نصّ، وأن النصّ **بلا اسم** (لأن الاسم يعني غيره).
  //
  // **ثم اتّسعت الثغرة إلى النغمة:** كان فرعي **بلا `AppSound.`** بتعليل أنّ
  // اللعبة تُشغّل النغمة — والتعليل صحيح في اللعبة وحدها. فمن كان في غرفة
  // دردشة بلا لعبة (وهي الأكثر شيوعاً) لم يسمع نغمة فقدان اتصاله إطلاقاً.
  // فصارت النغمة **حصريّة لهذا الفرع**، وأُزيلت من فقدان الآخرين ومن طبقات
  // اللعبة معاً — فلا ازدواج ولا التباس.
  test('انقطاع اتصالي أنا يُعلَن — لا انقطاع الآخرين فقط', () async {
    final fakeAudio = TestAudioFeedbackService();
    final fakeRepo = FakeRoomsRepository();

    final container = ProviderContainer(
      overrides: [
        audioFeedbackProvider.overrideWithValue(fakeAudio),
        roomsRepositoryProvider.overrideWithValue(fakeRepo),
        authControllerProvider.overrideWith(() => FakeAuthController(currentUser)),
      ],
    );
    addTearDown(() {
      fakeRepo.dispose();
      container.dispose();
    });

    container.listen(activeRoomControllerProvider, (_, _) {});

    final roomId = 'room-self-connection';
    Room roomWithRoomStatus(RoomConnectionStatus mine) => Room(
          id: roomId,
          name: 'غرفة الفقد',
          ownerId: currentUser.id,
          ownerDisplayName: currentUser.displayName,
          topic: 'اختبار',
          privacy: RoomPrivacy.public,
          requiresKnock: false,
          members: [
            RoomMember(
              userId: currentUser.id,
              displayName: currentUser.displayName,
              handle: currentUser.handle,
              role: RoomMemberRole.owner,
              joinedAt: DateTime.utc(2026, 9, 11),
              roomConnectionStatus: mine,
            ),
          ],
          createdAt: DateTime.utc(2026, 9, 11),
        );

    container.read(activeRoomIdProvider.notifier).setActiveRoom(roomId);
    // اللقطة الأولى تُثبّت الأساس (و`previousStatuses == null` تُخرج بلا إعلان).
    fakeRepo.emitRoom(roomWithRoomStatus(RoomConnectionStatus.connected),
        roomId: roomId);
    await pumpEventQueue();
    expect(fakeAudio.playedSounds, isEmpty, reason: 'حالة أولى لا تُعلَن');

    // أفقد أنا الاتصال.
    fakeRepo.emitRoom(
      roomWithRoomStatus(RoomConnectionStatus.connectionLost),
      roomId: roomId,
    );
    await pumpEventQueue();

    // **والنصّ يُعلَن لي أنا.** `Accessibility.announceGlobal` لا يُسجَّل في
    // الاختبار (طبقة المنصّة)، فيُقاس **نصّ المعجم الذي بُني** بالبحث عن
    // الفرع الصحيح في ملفّ التحكم.
    //
    // **⚠️ والقصّ يجب أن يستهدف الموضع الصحيح.** `indexOf` يعطي **أول**
    // occurrence، و`if (member.userId == currentUserId)` يظهر في **دالّتين**
    // (دالّة حضور الصوت ودالّة تغيّر الاتصال). فالقصّ على الأول يقيس فرعاً
    // آخر ويصير الجسم فارغاً ⇒ بلاغ كاذب «لا نصّ». **والحلّ: اربط البحث
    // بالدالّة المستهدفة** (`_trackRoomPresenceChanges`) ثم خُذ الفرع داخلها.
    final controllerSrc =
        File('lib/src/features/rooms/application/active_room_controller.dart')
            .readAsStringSync();
    final fnStart = controllerSrc.indexOf('void _trackRoomPresenceChanges(');
    expect(fnStart >= 0, isTrue, reason: 'الدالة غير موجودة — تغيّر الاسم');
    final fnBody = controllerSrc.substring(fnStart);
    final ownStart = fnBody.indexOf('if (member.userId == currentUserId) {');
    final ownEnd = fnBody.indexOf('final previous =');
    expect(ownStart >= 0 && ownEnd > ownStart, isTrue,
        reason: 'لم يُعثر على فرع «أنا» داخل الدالة');
    final ownBranch = fnBody.substring(ownStart, ownEnd);
    expect(
      ownBranch.contains('فقدت الاتصال بالغرفة، تجري محاولة إعادة الاتصال.'),
      isTrue,
      reason: 'لا نصّ لانقطاعي أنا ⇒ من انقطع عنه الاتصال لا يسمع كلمة، '
          'وهو أهمّ من يُخبَر',
    );
    expect(
      ownBranch.contains('استعدت الاتصال بالغرفة.'),
      isTrue,
      reason: 'فقدٌ بلا عودة ⇒ اللاعب يظنّ الانقطاع دائماً',
    );
    // **وبلا اسم:** الاسم في النصّ يعني «عضو آخر»، وأنا لا أسمّي نفسي.
    expect(
      ownBranch.contains('{name}'),
      isFalse,
      reason: 'نصّي يحمل {name} ⇒ سيُقرأ باسم عضو آخر',
    );
    // **والنغمة تُشغَّل هنا — وهذا هو الإصلاح.**
    //
    // كان الشرط معكوساً: «لا `AppSound.` في فرعي»، بتعليل أنّ اللعبة تُشغّل
    // نغمة الانقطاع. والتعليل صحيح في اللعبة وحدها: من كان في غرفة دردشة بلا
    // لعبة — وهي الحالة الأكثر شيوعاً — لم يسمع نغمة فقدان اتصاله إطلاقاً، بل
    // كلاماً قد يُقطع. فصارت النغمة حصريّة لهذا الموضع.
    expect(
      ownBranch.contains('AppSound.connectionLost'),
      isTrue,
      reason: 'لا نغمة لفقداني أنا ⇒ من انقطع اتصاله لا يسمع شيئاً بلا لعبة',
    );
    expect(
      ownBranch.contains('AppSound.connectionRestored'),
      isTrue,
      reason: 'فقدٌ بلا نغمة عودة ⇒ اللاعب يظنّ الانقطاع دائماً',
    );
  });

  test('إغلاق الغرفة من المالك ينظف الغرفة النشطة فوراً', () async {
    final fakeAudio = TestAudioFeedbackService();
    final fakeRepo = FakeRoomsRepository();

    final container = ProviderContainer(
      overrides: [
        audioFeedbackProvider.overrideWithValue(fakeAudio),
        roomsRepositoryProvider.overrideWithValue(fakeRepo),
        authControllerProvider.overrideWith(() => FakeAuthController(currentUser)),
      ],
    );
    addTearDown(() {
      fakeRepo.dispose();
      container.dispose();
    });

    container.listen(activeRoomControllerProvider, (_, _) {});

    final roomId = 'room-to-delete';
    final initialRoom = Room(
      id: roomId,
      name: 'غرفة للحذف',
      ownerId: 'owner-other',
      ownerDisplayName: 'المالك',
      topic: 'عام',
      privacy: RoomPrivacy.public,
      requiresKnock: false,
      members: [
        RoomMember(
          userId: currentUser.id,
          displayName: currentUser.displayName,
          handle: currentUser.handle,
          role: RoomMemberRole.member,
          joinedAt: DateTime.utc(2026, 9, 11),
        ),
      ],
      createdAt: DateTime.utc(2026, 9, 11),
    );

    container.read(activeRoomIdProvider.notifier).setActiveRoom(roomId);
    fakeRepo.emitRoom(initialRoom, roomId: roomId);
    await pumpEventQueue();

    expect(container.read(activeRoomIdProvider), equals(roomId));

    // إغلاق الغرفة (حذفها من Firestore وإرجاع null)
    fakeRepo.emitRoom(null, roomId: roomId);
    await pumpEventQueue();

    // يتم تفريغ معرف الغرفة النشطة فوراً
    expect(container.read(activeRoomIdProvider), isNull);
  });

  test('نقل الملكية وكتم الصوت ومنع الكتابة تصدر أصوات الغرفة وتسبق النطق', () async {
    final fakeAudio = TestAudioFeedbackService();
    final fakeRepo = FakeRoomsRepository();

    final container = ProviderContainer(
      overrides: [
        audioFeedbackProvider.overrideWithValue(fakeAudio),
        roomsRepositoryProvider.overrideWithValue(fakeRepo),
        authControllerProvider.overrideWith(() => FakeAuthController(currentUser)),
      ],
    );
    addTearDown(() {
      fakeRepo.dispose();
      container.dispose();
    });

    container.listen(activeRoomControllerProvider, (_, _) {});

    const roomId = 'room-moderation-sounds';
    Room buildRoom({
      String ownerId = 'owner-other',
      bool muted = false,
      bool textBlocked = false,
      RoomModerationEvent? moderationEvent,
    }) =>
        Room(
          id: roomId,
          name: 'غرفة الأصوات',
          ownerId: ownerId,
          ownerDisplayName: ownerId == currentUser.id ? currentUser.displayName : 'المالك',
          topic: 'اختبار',
          privacy: RoomPrivacy.public,
          requiresKnock: false,
          members: [
            RoomMember(
              userId: 'owner-other',
              displayName: 'المالك',
              handle: 'owner_other',
              role: ownerId == 'owner-other'
                  ? RoomMemberRole.owner
                  : RoomMemberRole.member,
              joinedAt: DateTime.utc(2026, 9, 11),
            ),
            RoomMember(
              userId: currentUser.id,
              displayName: currentUser.displayName,
              handle: currentUser.handle,
              role: ownerId == currentUser.id
                  ? RoomMemberRole.owner
                  : RoomMemberRole.member,
              isVoiceMutedByOwner: muted,
              isTextBlocked: textBlocked,
              joinedAt: DateTime.utc(2026, 9, 11),
            ),
          ],
          createdAt: DateTime.utc(2026, 9, 11),
          lastModerationEvent: moderationEvent,
        );

    container.read(activeRoomIdProvider.notifier).setActiveRoom(roomId);
    fakeRepo.emitRoom(buildRoom(), roomId: roomId);
    await pumpEventQueue();
    expect(fakeAudio.playedSounds, isEmpty);

    // 1) كتم العضو من المالك ثم رفعه -> moderationChanged في المرتين.
    fakeRepo.emitRoom(buildRoom(muted: true), roomId: roomId);
    await pumpEventQueue();
    expect(fakeAudio.playedSounds, equals([AppSound.moderationChanged]));
    fakeAudio.playedSounds.clear();

    fakeRepo.emitRoom(buildRoom(muted: false), roomId: roomId);
    await pumpEventQueue();
    expect(fakeAudio.playedSounds, equals([AppSound.moderationChanged]));
    fakeAudio.playedSounds.clear();

    // 2) منع العضو من الكتابة ثم السماح له -> moderationChanged في المرتين.
    fakeRepo.emitRoom(buildRoom(textBlocked: true), roomId: roomId);
    await pumpEventQueue();
    expect(fakeAudio.playedSounds, equals([AppSound.moderationChanged]));
    fakeAudio.playedSounds.clear();

    fakeRepo.emitRoom(buildRoom(textBlocked: false), roomId: roomId);
    await pumpEventQueue();
    expect(fakeAudio.playedSounds, equals([AppSound.moderationChanged]));
    fakeAudio.playedSounds.clear();

    // 3) نقل الملكية والطرد والحظر -> roomOwnerAssigned / roomMemberKicked / roomMemberBanned.
    fakeRepo.emitRoom(
      buildRoom(
        ownerId: currentUser.id,
        moderationEvent: RoomModerationEvent(
          id: 'owner-1',
          type: RoomModerationEventType.ownershipTransferred,
          memberId: currentUser.id,
          memberDisplayName: currentUser.displayName,
        ),
      ),
      roomId: roomId,
    );
    await pumpEventQueue();
    expect(fakeAudio.playedSounds, equals([AppSound.roomOwnerAssigned]));
    fakeAudio.playedSounds.clear();

    fakeRepo.emitRoom(
      buildRoom(
        ownerId: currentUser.id,
        moderationEvent: const RoomModerationEvent(
          id: 'kick-1',
          type: RoomModerationEventType.memberKicked,
          memberId: 'other-1',
          memberDisplayName: 'مطرود',
        ),
      ),
      roomId: roomId,
    );
    await pumpEventQueue();
    expect(fakeAudio.playedSounds, equals([AppSound.roomMemberKicked]));
    fakeAudio.playedSounds.clear();

    fakeRepo.emitRoom(
      buildRoom(
        ownerId: currentUser.id,
        moderationEvent: const RoomModerationEvent(
          id: 'ban-1',
          type: RoomModerationEventType.memberBanned,
          memberId: 'other-2',
          memberDisplayName: 'محظور',
        ),
      ),
      roomId: roomId,
    );
    await pumpEventQueue();
    expect(fakeAudio.playedSounds, equals([AppSound.roomMemberBanned]));
  });

  test('المغادرة الطوعية للمالك لا تنطق طرداً ولا تعيد تفعيل الغرفة بينما الطرد والحظر يعلنان بوضوح', () async {
    final fakeAudio = TestAudioFeedbackService();
    final fakeRepo = FakeRoomsRepository();

    final container = ProviderContainer(
      overrides: [
        audioFeedbackProvider.overrideWithValue(fakeAudio),
        roomsRepositoryProvider.overrideWithValue(fakeRepo),
        authControllerProvider.overrideWith(() => FakeAuthController(currentUser)),
      ],
    );
    addTearDown(() {
      fakeRepo.dispose();
      container.dispose();
    });

    container.listen(activeRoomControllerProvider, (_, _) {});

    const ownRoomId = 'owner-self-leave-room';
    Room buildOwnRoom({required List<RoomMember> members}) => Room(
          id: ownRoomId,
          name: 'غرفتي',
          ownerId: currentUser.id,
          ownerDisplayName: currentUser.displayName,
          topic: 'تجربة',
          privacy: RoomPrivacy.public,
          requiresKnock: false,
          members: members,
          createdAt: DateTime.utc(2026, 9, 11),
        );

    final ownerMember = RoomMember(
      userId: currentUser.id,
      displayName: currentUser.displayName,
      handle: currentUser.handle,
      role: RoomMemberRole.owner,
      joinedAt: DateTime.utc(2026, 9, 11),
    );

    final notifier = container.read(activeRoomIdProvider.notifier);
    notifier.setActiveRoom(ownRoomId);
    fakeRepo.emitRoom(buildOwnRoom(members: [ownerMember]), roomId: ownRoomId);
    await pumpEventQueue();
    expect(container.read(activeRoomIdProvider), equals(ownRoomId));

    // المالك يغادر غرفته طوعاً، وتُرسل وثيقة فارغة من الأعضاء أثناء حذف الغرفة
    // ثم تُحذف الوثيقة، أو يصل نداء إطاري عابر يعيد setActiveRoom.
    notifier.markVoluntaryLeave(ownRoomId);
    notifier.setActiveRoom(ownRoomId);
    expect(container.read(activeRoomIdProvider), isNull);

    fakeRepo.emitRoom(buildOwnRoom(members: const []), roomId: ownRoomId);
    await pumpEventQueue();
    fakeRepo.emitRoom(null, roomId: ownRoomId);
    await pumpEventQueue();

    expect(
      fakeAudio.playedSounds,
      isEmpty,
      reason: 'المغادرة الطوعية للمالك يجب ألا تشغّل نغمة الطرد أو إغلاق المالك',
    );
    expect(container.read(activeRoomIdProvider), isNull);

    // عند الانضمام للغرفة نفسها لاحقاً يُزال وسم المغادرة وتعمل الغرفة طبيعياً.
    notifier.clearVoluntaryLeave(ownRoomId);
    notifier.setActiveRoom(ownRoomId);
    expect(container.read(activeRoomIdProvider), equals(ownRoomId));

    // أمّا إذا طرد مالكٌ آخر المستخدمَ أو حظره من غير مغادرة طوعية، فالنغمات والإعلان تعمل.
    const otherRoomId = 'other-owner-kick-ban-room';
    notifier.setActiveRoom(otherRoomId);
    Room buildOtherRoom({
      bool includeSelf = true,
      RoomModerationEvent? moderationEvent,
    }) =>
        Room(
          id: otherRoomId,
          name: 'غرفة أخرى',
          ownerId: 'owner-other',
          ownerDisplayName: 'مالك آخر',
          topic: 'تجربة',
          privacy: RoomPrivacy.public,
          requiresKnock: false,
          members: [
            RoomMember(
              userId: 'owner-other',
              displayName: 'مالك آخر',
              handle: 'other_owner',
              role: RoomMemberRole.owner,
              joinedAt: DateTime.utc(2026, 9, 11),
            ),
            if (includeSelf)
              RoomMember(
                userId: currentUser.id,
                displayName: currentUser.displayName,
                handle: currentUser.handle,
                role: RoomMemberRole.member,
                joinedAt: DateTime.utc(2026, 9, 11),
              ),
          ],
          createdAt: DateTime.utc(2026, 9, 11),
          lastModerationEvent: moderationEvent,
        );

    fakeRepo.emitRoom(buildOtherRoom(), roomId: otherRoomId);
    await pumpEventQueue();

    fakeRepo.emitRoom(
      buildOtherRoom(
        includeSelf: false,
        moderationEvent: RoomModerationEvent(
          id: 'self-kick-1',
          type: RoomModerationEventType.memberKicked,
          memberId: currentUser.id,
          memberDisplayName: currentUser.displayName,
        ),
      ),
      roomId: otherRoomId,
    );
    await pumpEventQueue();
    expect(fakeAudio.playedSounds, equals([AppSound.roomMemberKicked]));
    fakeAudio.playedSounds.clear();

    const thirdRoomId = 'other-owner-ban-room';
    notifier.setActiveRoom(thirdRoomId);
    fakeRepo.emitRoom(buildOtherRoom(), roomId: thirdRoomId);
    await pumpEventQueue();
    fakeRepo.emitRoom(
      buildOtherRoom(
        includeSelf: false,
        moderationEvent: RoomModerationEvent(
          id: 'self-ban-1',
          type: RoomModerationEventType.memberBanned,
          memberId: currentUser.id,
          memberDisplayName: currentUser.displayName,
        ),
      ),
      roomId: thirdRoomId,
    );
    await pumpEventQueue();
    expect(fakeAudio.playedSounds, equals([AppSound.roomMemberBanned]));

    final presenceSrc = File(
      'lib/src/features/rooms/presentation/room_detail/room_detail_presence.dart',
    ).readAsStringSync();
    expect(presenceSrc.contains("text('لقد غادرت الغرفة.')"), isTrue);
    expect(presenceSrc.contains('markVoluntaryLeave(room.id)'), isTrue);
  });
}
