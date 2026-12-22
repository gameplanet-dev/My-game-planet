import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// عقود مصدر إصلاحات v7 الخمسة عشر. الفحوص السلوكية الكاملة للقواعد في
/// `tests/room_security/rules_test.mjs` (٧٥ فحصاً على المحاكي)، وللعامل في
/// `agora_token_worker/test/`، وهنا يُثبَّت أن مواضع الإصلاح في العميل لم
/// تنزلق إلى نمط v6.
void main() {
  final repoSource = File(
    'lib/src/features/rooms/data/firestore_rooms_repository_firestore.dart',
  ).readAsStringSync();
  final roomsScreenSource = File(
    'lib/src/features/rooms/presentation/rooms_screen.dart',
  ).readAsStringSync();
  final activeRoomSource = File(
    'lib/src/features/rooms/application/active_room_controller.dart',
  ).readAsStringSync();
  final voiceControllerSource = File(
    'lib/src/features/rooms/application/voice_room_controller.dart',
  ).readAsStringSync();
  final workerPasswordRooms = File(
    'agora_token_worker/src/password_rooms.js',
  ).readAsStringSync();
  final workerVoicePolicy = File(
    'agora_token_worker/src/voice_policy.js',
  ).readAsStringSync();

  test('F1: worker rejects invitations not sent by the room owner', () {
    expect(workerPasswordRooms, contains('invitation_not_from_owner'));
  });

  test('F4: join succeeds before the old room is left', () {
    final openRoomStart = roomsScreenSource.indexOf('Future<void> _openRoom');
    final openRoomEnd = roomsScreenSource.indexOf(
      'Future<void> _showPasswordDialog',
    );
    final body = roomsScreenSource.substring(openRoomStart, openRoomEnd);
    final joinCall = body.indexOf('.join(roomId: room.id, user: user)');
    final leaveCall = body.indexOf('leaveActiveRoomBeforeJoining');
    expect(joinCall, greaterThan(-1), reason: 'لم يُعثر على استدعاء join');
    expect(leaveCall, greaterThan(-1), reason: 'لم يُعثر على ترك الغرفة');
    expect(
      leaveCall,
      greaterThan(joinCall),
      reason: 'الغرفة القديمة تُترك قبل محاولة الانضمام — فشل الدخول يُيتّم المستخدم',
    );
  });

  test('F5: knock entry detaches from the previous room on entry', () {
    final knockStart = roomsScreenSource.indexOf('Future<void> _knockAndWait');
    final body = roomsScreenSource.substring(knockStart);
    final alreadyMember = body.indexOf('RoomJoinResult.alreadyMember');
    final entered = body.indexOf('KnockWaitOutcome.entered');
    expect(alreadyMember, greaterThan(-1));
    expect(entered, greaterThan(-1));
    expect(
      body.substring(alreadyMember).contains('leaveActiveRoomBeforeJoining'),
      isTrue,
      reason: 'دخول العضو القائم لا يفصله من غرفته السابقة',
    );
    expect(
      body.substring(entered).contains('leaveActiveRoomBeforeJoining'),
      isTrue,
      reason: 'فتح الباب لا يفصل الداخل من غرفته السابقة',
    );
  });

  test('F6: moderation state lives on the members-only state doc', () {
    expect(repoSource, contains('_moderationStateReference'));
    expect(
      repoSource,
      contains(".collection('state').doc('moderation')"),
      reason: 'وثيقة حالة الإشراف ليست على المسار المتفق عليه',
    );
    // لا كتابة لحقول الإشراف على وثيقة الغرفة في أي معاملة.
    expect(
      repoSource.contains("update(roomReference, {\n        'lastModerationEvent'"),
      isFalse,
      reason: 'حدث إشراف ما زال يُكتب على وثيقة الغرفة المكشوفة',
    );
    expect(
      repoSource.contains("update(roomReference, {\n        'forcedSpectatorIds'"),
      isFalse,
      reason: 'قائمة المتفرجين ما زالت تُكتب على وثيقة الغرفة المكشوفة',
    );
    // دمج وثيقة الحالة في النموذج حتى لا تتغيّر واجهة المستهلكين.
    expect(repoSource, contains('moderationData'));
  });

  test('F7: room message sender name is pinned to the member document', () {
    expect(
      repoSource,
      contains("membership.data()?['displayName'] as String? ?? senderDisplayName"),
    );
  });

  test('F10: voice token renews every 30s with one retry before dropping', () {
    expect(
      voiceControllerSource,
      contains('Timer.periodic(const Duration(seconds: 30)'),
    );
    expect(
      voiceControllerSource,
      contains('for (var attempt = 0; attempt < 2'),
      reason: 'فشل تجديد واحد يُسقط الجلسة بلا محاولة ثانية',
    );
  });

  test('F11: kick and ban preserve the owner moderation state', () {
    expect(
      repoSource.contains(
        'transaction.delete(\n        roomReference.collection(\n          \'moderationStates\'',
      ),
      isFalse,
      reason: 'الطرد ما زال يحذف حالة الإشراف فيرفع كتم المالك عن المطرود',
    );
    expect(
      repoSource.contains(
        "transaction.delete(\n        roomReference.collection('moderationStates').doc(memberId),\n      )",
      ),
      isFalse,
    );
  });

  test('F12: voice token TTL is 60 seconds', () {
    expect(workerVoicePolicy, contains('VOICE_TOKEN_TTL_SECONDS = 60'));
  });

  test('F14: knock withdrawal has a single announcement source', () {
    expect(
      activeRoomSource.contains('_announceDepartingKnock'),
      isFalse,
      reason: 'إعلان التراجع المزدوج عاد: قائمة الطلبات تُعلن مع حدث الإشراف',
    );
  });

  test('F3: deleteRoom cleans the moderation state subcollection', () {
    final deleteStart = repoSource.indexOf('Future<void> deleteRoom');
    final body = repoSource.substring(deleteStart, deleteStart + 3000);
    expect(
      body.contains("'state'"),
      isTrue,
      reason: 'حذف الغرفة يترك وثيقة state/moderation يتيمة',
    );
  });
}
