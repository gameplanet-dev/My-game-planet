import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../core/firebase/firebase_runtime.dart';
import '../../../core/notifications/gameplanet_notification_service.dart';
import '../../../core/rooms/room_log_logic.dart';
import '../../../core/rooms/room_presence_client.dart';
import '../../../shared/models/app_user.dart';
import '../../../shared/models/banned_room_member.dart';
import '../../../shared/models/block_expiry_firestore.dart';
import '../../../shared/models/chat_message.dart';
import '../../../shared/models/room.dart';
import '../../../shared/models/room_join_request.dart';

part 'firestore_rooms_repository_firestore.dart';
part 'firestore_rooms_repository_memory.dart';

/// هل وثيقة حظر المالك↔المستخدم ما زالت سارية؟
///
/// **`exists` وحدها لا تكفي:** حظر الأسبوع تبقى وثيقته في Firestore حتى تحذفها
/// مِكنسة الخادم، و`exists` تعني «حُظر مرةً» لا «محظور الآن». فالباب يبقى
/// مغلقاً بعد أن مرّ وقت الحظر — وهو أسوأ ما في الميزة: المنع يستمرّ بلا سبب.
///
/// **والغياب يعني «دائم»:** كل وثيقة بلا حقل انتهاء تبقى سارية كما كانت، وهذا
/// هو ضمان الترحيل للحظر القديم.
///
/// **والحكم النهائي على الخادم:** هنا نُقارب السلوك في التطبيق المفتوح فقط،
/// لأن القواعد تقرأ وجود الوثيقة ولا تقرأ حقلها. فالمنع يشتدّ في العميل لينطبق
/// واقعياً، والمِكنسة تُنهيه رسمياً.
bool _isBlockActive(DocumentSnapshot<Map<String, dynamic>> snapshot) =>
    isBlockDocumentActive(snapshot, now: Timestamp.now().toDate());

final roomsRepositoryProvider = Provider<RoomsRepository>((ref) {
  return ref.watch(firebaseRuntimeProvider).isReady
      ? FirestoreRoomsRepository(
          FirebaseFirestore.instance,
          NotificationTriggerClient(),
        )
      : InMemoryRoomsRepository();
});

final roomMessagesProvider = StreamProvider.autoDispose
    .family<List<ChatMessage>, String>((ref, roomId) {
      return ref.watch(roomsRepositoryProvider).watchMessages(roomId);
    });

final roomDetailsProvider = StreamProvider.autoDispose.family<Room?, String>(
  (ref, roomId) => ref.watch(roomsRepositoryProvider).watchRoom(roomId),
);

final roomJoinRequestsProvider = StreamProvider.autoDispose
    .family<List<RoomJoinRequest>, String>(
      (ref, roomId) =>
          ref.watch(roomsRepositoryProvider).watchJoinRequests(roomId),
    );

final roomJoinRequestProvider = StreamProvider.autoDispose
    .family<RoomJoinRequest?, ({String roomId, String userId})>(
      (ref, key) => ref
          .watch(roomsRepositoryProvider)
          .watchJoinRequest(roomId: key.roomId, userId: key.userId),
    );

final roomBannedMembersProvider = StreamProvider.autoDispose
    .family<List<BannedRoomMember>, String>(
      (ref, roomId) =>
          ref.watch(roomsRepositoryProvider).watchBannedMembers(roomId),
    );

/// سجل الغرفة — **بلا `autoDispose` فارغاً بعد الإغلاق** لأنه يُقرأ عند فتح
/// نافذة السجل فقط. ولو أشرفناه على الإغلاق لبقيت مجموعته مفتوحة على القارئ
/// طوال بقاء الشاشة، والسجل لا يتغيّر إلا بفعل إشرافي نادر.
final roomLogProvider = StreamProvider.autoDispose.family<List<RoomLogEvent>, String>(
  (ref, roomId) => ref.watch(roomsRepositoryProvider).watchRoomLog(roomId),
);

final roomMoveOffersProvider = StreamProvider.autoDispose
    .family<List<RoomMoveOffer>, String>(
      (ref, roomId) =>
          ref.watch(roomsRepositoryProvider).watchMoveOffers(roomId),
    );

abstract interface class RoomsRepository {
  Stream<List<Room>> watchRooms();
  Stream<Room?> watchRoom(String roomId);
  /// قراءة **واحدة** لغرفة، بلا اشتراك حيّ.
  ///
  /// الفرق عن `watchRoom` جوهري لا شكلي: `watchRoom` يفتح ثلاثة اشتراكات
  /// (الغرفة نفسها، والأعضاء، وعضوية الذات) ويُبقيها مفتوحة. وهذا صحيح لشاشة
  /// الغرفة المفتوحة، لكنه خطأ لتتبّع صديق لمرة واحدة: تُفتح ثلاثة اشتراكات
  /// وتُغلق فوراً، فيُحمّل Firestore قراءات لا يحتاجها أحد.
  ///
  /// تُستخدم حين تحتاج بيانات غرفة لمرة واحدة: تتبّع صديق، أو فتح غرفة من
  /// رابط، أو تحقّق قبل الانضمام. تُعاد `null` إن لم تكن الغرفة موجودة أو
  /// حُذفت — وعلى المُنادي التعامل مع ذلك صراحةً لا بافتراض النجاح.
  Future<Room?> getRoom(String roomId);
  Stream<List<ChatMessage>> watchMessages(String roomId);
  Stream<List<RoomJoinRequest>> watchJoinRequests(String roomId);
  Stream<List<BannedRoomMember>> watchBannedMembers(String roomId);
  Stream<RoomJoinRequest?> watchJoinRequest({
    required String roomId,
    required String userId,
  });
  Future<Room> create(Room room);
  Future<RoomJoinResult> join({required String roomId, required AppUser user});
  Future<RoomJoinResult> joinViaMoveOffer({
    required String sourceRoomId,
    required String targetRoomId,
    required AppUser user,
  });
  Stream<List<RoomMoveOffer>> watchMoveOffers(String roomId);
  Future<void> publishMoveOffer({
    required String sourceRoomId,
    required RoomMoveOffer offer,
  });
  Future<RoomJoinResult> requestToJoin({
    required String roomId,
    required AppUser user,
  });
  Future<void> approveJoinRequest({
    required String roomId,
    required String userId,
  });
  Future<void> rejectJoinRequest({
    required String roomId,
    required String userId,
  });
  /// **يسحب الداقّ طلبه بنفسه** قبل أن يردّ المالك.
  ///
  /// يفترق عن [rejectJoinRequest] في ثلاثة أوجه جوهرية:
  ///
  /// ١ · **المُنادي هو الداقّ لا المالك**، فلا يجوز أن يشترط كون الفاعل مالكاً
  ///     — وهذا سبب وجود دالة مستقلة لا معامل في الرفض.
  /// ٢ · **لا يُعلَن كرفض.** الرفض حكم على الطالب («رُفضت»)، والسحب فعل
  ///     اختياري منه («مضى»). الصياغة في [ActiveRoomController] تفرّق بينهما.
  /// ٣ · **يُبَثّ حدث تراجع** ليختفي الزر من شاشة المالك فوراً بدل أن ينتظر
  ///     انتهاء المهلة على بابٍ خالٍ.
  ///
  /// ولا يفشل إن لم يكن للطلب أثر (انتهت مهلته، أو حُذف): النتيجة المطلوبة
  /// «لا طلب قائم» محقّقة أصلاً، فالإخفاق هنا لا معنى له.
  Future<void> withdrawJoinRequest({
    required String roomId,
    required String userId,
  });
  Future<void> leave({required String roomId, required String userId});
  Future<void> deleteRoom({required String roomId});
  /// يُستخدم حين يفشل حذف الغرفة محليًا: يُجرّب الخروج من الغرفة ثم يطلب من
  /// الخادم تنظيف الغرفة المهجورة نهائيًا حتى لا تبقى «غرفة شبح» ظاهرة للناس.
  Future<void> leaveIfNotDeleted({
    required String roomId,
    required String userId,
  });
  Future<void> transferOwnership({
    required String roomId,
    required String newOwnerId,
  });
  Future<void> kickMember({required String roomId, required String memberId});
  Future<void> banMember({required String roomId, required String memberId});
  Future<void> unbanMember({required String roomId, required String memberId});
  Future<void> setMemberListener({
    required String roomId,
    required String memberId,
    required bool enabled,
  });
  Future<void> setSelfGameListener({
    required String roomId,
    required String userId,
    required bool enabled,
  });
  Future<void> setMemberVoiceMuted({
    required String roomId,
    required String memberId,
    required bool muted,
  });
  Future<void> setAllMembersVoiceMuted({
    required String roomId,
    required List<String> memberIds,
    required bool muted,
  });
  Future<void> setAllMembersTextBlocked({
    required String roomId,
    required List<String> memberIds,
    required bool blocked,
  });
  Future<void> setMemberTextBlocked({
    required String roomId,
    required String memberId,
    required bool blocked,
  });
  Future<void> setMemberVoiceConnectionStatus({
    required String roomId,
    required String memberId,
    required RoomVoiceConnectionStatus status,
  });
  Future<void> updatePrivacy({
    required String roomId,
    required RoomPrivacy privacy,
  });
  // لا يوجد `updateRequiresKnock` مستقل: `requiresKnock` **مشتق** من الخصوصية
  // (`requiresKnock == (privacy == 'private')` في قواعد Firestore)، فكتابته وحدها
  // تُخالف الثابت وتُرفض نصف الحالات صامتةً — وكانت تُبَثّ أيضاً حدث
  // «أصبحت الغرفة خاصة/عامة» بلا تغيّر فعلي في الخصوصية. تغيير حالة الدقّ
  // يجري عبر [updatePrivacy] الذي يكتب الحقلين متسقين.
  Future<void> updateTopic({required String roomId, required String topic});
  Future<void> updateGameActive({
    required String roomId,
    required bool isGameActive,
  });
  Future<void> requestPhoneAudioSharing({
    required String roomId,
    required AppUser user,
  });
  Future<void> grantPhoneAudioSharing({
    required String roomId,
    required String userId,
  });
  Future<void> acceptPhoneAudioSharingRequest({
    required String roomId,
    required String userId,
  });
  Future<void> rejectPhoneAudioSharingRequest({
    required String roomId,
  });
  Future<void> revokePhoneAudioSharing({
    required String roomId,
  });
  Future<void> grantGameManagement({
    required String roomId,
    required String userId,
    String userDisplayName = '',
  });
  Future<void> revokeGameManagement({
    required String roomId,
    String userId = '',
    String userDisplayName = '',
  });
  Future<void> sendMessage({
    required String roomId,
    required String senderId,
    required String senderDisplayName,
    required String body,
  });

  /// يبثّ أحداث سجل الغرفة. **يُضاف فقط** ولا يُعدَّل ولا يُحذف — والسجل يموت
  /// مع الغرفة لأن حذف الغرفة يمسح كل مجموعاتها الفرعية.
  ///
  /// **ولماذا دالة واحدة لا دالة لكل حدث:** المالك قد يطرد عشرين عضواً بـ
  /// «كتم الجميع»، وكتابة عشرين حدثاً في عشرين معاملة تُنتج عشرين دورة شبكة
  /// وعشرين فرصة فشل جزئي (نصف الحظر مسجَّل ونصفه لا). الدفعة الواحدة تجعل
  /// السجل إمّا كاملاً أو غائباً، وهو الفرق بين سجل يُصدَّق وسجل يُشكَّك فيه.
  Future<void> appendRoomLogEvents({
    required String roomId,
    required List<RoomLogEvent> events,
  });

  /// يقرأ سجل الغرفة مرتّباً بالأحدث، بحدّ أعلى صريح.
  Stream<List<RoomLogEvent>> watchRoomLog(String roomId);
}

