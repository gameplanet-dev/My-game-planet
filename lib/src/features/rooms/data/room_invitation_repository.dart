import 'dart:async';

import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../../../core/firebase/firebase_runtime.dart';
import '../../../core/notifications/gameplanet_notification_service.dart';
import '../../../shared/models/app_user.dart';
import '../../../shared/models/block_expiry_firestore.dart';
import '../../../shared/models/room_invitation.dart';

/// هل وثيقة الحظر سارية عند [now]؟
///
/// **و`exists` وحدها لا تكفي:** وثيقة الحظر المؤقت تبقى قائمة حتى تحذفها
/// مِكنسة الخادم كل ٥ دقائق. فالاعتماد على الوجود وحده يمنع دعوة صديق بعد أن
/// انتهى حظره فعلاً — الباب يبقى مغلقاً بعد أن مرّ وقته.
///
/// **والغياب يعني «دائم»:** كل وثيقة حظر قديمة بلا `blockExpiresAt` تبقى
/// سارية كما كانت — وهذا هو الترحيل نفسه في بقية المسارات.
bool _isBlockActive(
  DocumentSnapshot<Map<String, dynamic>> snapshot, {
  required DateTime now,
}) =>
    isBlockDocumentActive(snapshot, now: now);

final roomInvitationRepositoryProvider = Provider<RoomInvitationRepository>((
  ref,
) {
  return ref.watch(firebaseRuntimeProvider).isReady
      ? FirestoreRoomInvitationRepository(
          FirebaseFirestore.instance,
          NotificationTriggerClient(),
        )
      : InMemoryRoomInvitationRepository();
});

const _invitationEndpoint = String.fromEnvironment(
  'ROOM_INVITATION_ENDPOINT',
  defaultValue: 'https://gameplanet-agora-token.oussamma6767.workers.dev/v1/rooms/invitations/accept',
);

final receivedRoomInvitationsProvider = StreamProvider.autoDispose
    .family<List<RoomInvitation>, String>(
      (ref, recipientId) => ref
          .watch(roomInvitationRepositoryProvider)
          .watchReceivedInvitations(recipientId),
    );

abstract interface class RoomInvitationRepository {
  Stream<List<RoomInvitation>> watchReceivedInvitations(String recipientId);

  Future<void> sendInvitation({
    required AppUser sender,
    required AppUser recipient,
    required String roomId,
    required String roomName,
  });

  Future<InvitationStatus> acceptInvitation({
    required String invitationId,
    required String recipientId,
  });

  Future<InvitationStatus> rejectInvitation({
    required String invitationId,
    required String recipientId,
  });
}

class FirestoreRoomInvitationRepository implements RoomInvitationRepository {
  static final List<DateTime> _recentInvitationTimestamps = <DateTime>[];

  static void _checkAndRecordRateLimit() {
    final now = DateTime.now();
    _recentInvitationTimestamps.removeWhere(
      (time) => now.difference(time) > const Duration(minutes: 1),
    );
    if (_recentInvitationTimestamps.length >= 5) {
      throw StateError('أرسلت عدداً كبيراً من الدعوات. انتظر قليلاً ثم حاول مجدداً.');
    }
    _recentInvitationTimestamps.add(now);
  }
  FirestoreRoomInvitationRepository(this._firestore, this._notificationTrigger);

  final FirebaseFirestore _firestore;
  final NotificationTriggerClient _notificationTrigger;

  CollectionReference<Map<String, dynamic>> get _invitations =>
      _firestore.collection('invitations');

  @override
  Stream<List<RoomInvitation>> watchReceivedInvitations(String recipientId) {
    late final StreamController<List<RoomInvitation>> controller;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? subscription;
    Timer? expiryTimer;
    var latest = const <RoomInvitation>[];
    var isDeletingExpired = false;
    Future<void> safeDeleteExpired(List<RoomInvitation> items) async {
      if (isDeletingExpired) return;
      isDeletingExpired = true;
      try {
        await _deleteExpired(items);
      } finally {
        isDeletingExpired = false;
      }
    }

    controller = StreamController<List<RoomInvitation>>(
      onListen: () {
        subscription = _invitations
            .where('recipientId', isEqualTo: recipientId)
            .snapshots()
            .listen((snapshot) {
              latest = snapshot.docs.map(_fromDocument).toList(growable: false)
                ..sort(
                  (first, second) =>
                      second.createdAt.compareTo(first.createdAt),
                );
              unawaited(safeDeleteExpired(latest));
              controller.add(_pendingAndCurrent(latest));
            }, onError: controller.addError);
        // Check expiry every 30s, not every 5s/1s; pause/resume with controller.
        expiryTimer = Timer.periodic(const Duration(seconds: 30), (_) {
          if (controller.isClosed) return;
          final hasPendingExpired = latest.any((inv) => inv.hasExpired);
          if (hasPendingExpired) {
            unawaited(safeDeleteExpired(latest));
          }
          controller.add(_pendingAndCurrent(latest));
        });
      },
      onPause: () {
        expiryTimer?.cancel();
        subscription?.pause();
      },
      onResume: () {
        subscription?.resume();
        expiryTimer?.cancel();
        expiryTimer = Timer.periodic(const Duration(seconds: 30), (_) {
          if (controller.isClosed) return;
          final hasPendingExpired = latest.any((inv) => inv.hasExpired);
          if (hasPendingExpired) {
            unawaited(safeDeleteExpired(latest));
          }
          controller.add(_pendingAndCurrent(latest));
        });
      },
      onCancel: () async {
        expiryTimer?.cancel();
        await subscription?.cancel();
      },
    );
    return controller.stream;
  }

  @override
  Future<void> sendInvitation({
    required AppUser sender,
    required AppUser recipient,
    required String roomId,
    required String roomName,
  }) async {
    if (sender.id == recipient.id) {
      throw StateError('لا يمكنك دعوة نفسك إلى الغرفة.');
    }
    // Spam guard: فحص محلي فوري لمنع الرسائل المزعجة بدون إضاعة ثوانٍ في استعلامات شبكية ثقيلة
    _checkAndRecordRateLimit();

    final roomReference = _firestore.collection('rooms').doc(roomId);
    final invitationReference = _invitations.doc();
    await _firestore.runTransaction((transaction) async {
      // قراءة كل وثائق المعاملة السبع بالتوازي في حزمة شبكية واحدة خاطفة
      final results = await Future.wait([
        transaction.get(roomReference),
        transaction.get(roomReference.collection('members').doc(sender.id)),
        transaction.get(roomReference.collection('members').doc(recipient.id)),
        transaction.get(_firestore.collection('users').doc(sender.id).collection('friends').doc(recipient.id)),
        transaction.get(_firestore.collection('users').doc(sender.id).collection('blockedUsers').doc(recipient.id)),
        transaction.get(_firestore.collection('users').doc(recipient.id).collection('blockedUsers').doc(sender.id)),
        // حظر الغرفة نفسها: مالكها قد يمنع عضواً من دخولها، ودعوته إياه
        // تنتج إشعاراً بزر «قبول» يفشل حتماً — فيبدو العطل للطرفين بلا سبب.
        transaction.get(roomReference.collection('bannedMembers').doc(recipient.id)),
      ]);
      final room = results[0];
      final senderMembership = results[1];
      final recipientMembership = results[2];
      final friendship = results[3];
      final senderBlocked = results[4];
      final recipientBlocked = results[5];
      final recipientBanned = results[6];
      final now = Timestamp.now().toDate();
      if (_isBlockActive(senderBlocked, now: now) ||
          _isBlockActive(recipientBlocked, now: now)) {
        throw StateError('لا يمكن إرسال دعوة إلى مستخدم قام بحظرك أو قمت بحظره.');
      }
      if (recipientBanned.exists) {
        throw StateError('لا يمكن دعوة هذا المستخدم لأنه محظور من هذه الغرفة.');
      }
      if (!room.exists || !senderMembership.exists) {
        throw StateError('لا يمكنك إرسال دعوة من غرفة لم تعد عضواً فيها.');
      }
      if (recipientMembership.exists) {
        throw StateError('هذا العضو في الغرفة بالفعل.');
      }
      if (!friendship.exists) {
        throw StateError('يمكن دعوة الأصدقاء فقط.');
      }
      transaction.set(invitationReference, {
        'senderId': sender.id,
        'senderDisplayName': sender.displayName,
        'recipientId': recipient.id,
        'roomId': roomId,
        'roomName': roomName,
        'expiresAt': Timestamp.fromDate(
          DateTime.now().toUtc().add(const Duration(minutes: 3)),
        ),
        'status': InvitationStatus.pending.name,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
    unawaited(
      _notificationTrigger.trigger(
        type: 'roomInvitation',
        parentId: roomId,
        documentId: invitationReference.id,
      ),
    );
  }

  @override
  Future<InvitationStatus> acceptInvitation({
    required String invitationId,
    required String recipientId,
  }) async {
    // Avoid forced refresh; use cached token and refresh only on 401.
    var token = await FirebaseAuth.instance.currentUser?.getIdToken(false);
    if (token == null || token.isEmpty) {
      token = await FirebaseAuth.instance.currentUser?.getIdToken(true);
    }
    if (token == null || token.isEmpty) {
      throw StateError('انتهت جلسة تسجيل الدخول. سجّل الدخول ثم حاول مجدداً.');
    }
    try {
      http.Response response = await http
          .post(
            Uri.parse(_invitationEndpoint),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'invitationId': invitationId}),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode == 401) {
        final refreshed = await FirebaseAuth.instance.currentUser?.getIdToken(true);
        if (refreshed != null && refreshed.isNotEmpty && refreshed != token) {
          token = refreshed;
          response = await http
              .post(
                Uri.parse(_invitationEndpoint),
                headers: {
                  'Authorization': 'Bearer $token',
                  'Content-Type': 'application/json',
                },
                body: jsonEncode({'invitationId': invitationId}),
              )
              .timeout(const Duration(seconds: 20));
        }
      }
      final data =
          jsonDecode(response.body) as Map<String, dynamic>? ?? const {};
      if (response.statusCode == 200) return InvitationStatus.accepted;
      throw StateError(switch (data['error']) {
        'invitation_expired' => 'انتهت صلاحية الدعوة أو تم استخدامها من قبل.',
        'notFound' => 'لم تعد الغرفة المدعو إليها متاحة.',
        'banned' => 'أنت محظور من هذه الغرفة.',
        'blockedByOwner' => 'لا يمكنك دخول هذه الغرفة لأن مالكها قام بحظرك.',
        'profile_required' => 'أكمل ملفك الشخصي قبل دخول الغرفة.',
        'room_full' => 'الغرفة ممتلئة (الحد الأقصى 10 أعضاء).',
        _ => 'تعذر قبول الدعوة حاليًا. تحقق من الاتصال ثم حاول مرة أخرى.',
      });
    } on StateError {
      rethrow;
    } catch (_) {
      throw StateError(
        'تعذر الاتصال بخدمة الدعوات. تحقق من الإنترنت ثم حاول مجدداً.',
      );
    }
  }

  @override
  Future<InvitationStatus> rejectInvitation({
    required String invitationId,
    required String recipientId,
  }) => _respond(
    invitationId: invitationId,
    recipientId: recipientId,
    status: InvitationStatus.rejected,
  );

  Future<InvitationStatus> _respond({
    required String invitationId,
    required String recipientId,
    required InvitationStatus status,
  }) => _firestore.runTransaction((transaction) async {
    final reference = _invitations.doc(invitationId);
    final snapshot = await transaction.get(reference);
    final data = snapshot.data();
    if (!snapshot.exists || data?['recipientId'] != recipientId) {
      return InvitationStatus.expired;
    }
    final expiresAt = (data?['expiresAt'] as Timestamp?)?.toDate();
    if (expiresAt == null || DateTime.now().toUtc().isAfter(expiresAt.toUtc())) {
      transaction.update(reference, {
        'status': InvitationStatus.expired.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return InvitationStatus.expired;
    }
    if (data?['status'] != InvitationStatus.pending.name) {
      return InvitationStatus.values.firstWhere(
        (candidate) => candidate.name == data?['status'],
        orElse: () => InvitationStatus.expired,
      );
    }
    transaction.update(reference, {
      'status': status.name,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return status;
  });

  List<RoomInvitation> _pendingAndCurrent(List<RoomInvitation> invitations) =>
      invitations
          .where(
            (invitation) =>
                invitation.status == InvitationStatus.pending &&
                !invitation.hasExpired,
          )
          .toList(growable: false);

  Future<void> _deleteExpired(List<RoomInvitation> invitations) async {
    final expiredIds = invitations
        .where((invitation) => invitation.hasExpired)
        .map((invitation) => invitation.id)
        .toList(growable: false);
    if (expiredIds.isEmpty) return;
    final batch = _firestore.batch();
    for (final invitationId in expiredIds) {
      batch.delete(_invitations.doc(invitationId));
    }
    try {
      await batch.commit();
    } on FirebaseException {
      // يبقى الإخفاء المحلي فعالاً حتى ينفذ تنظيف Worker الدوري أو تتاح الشبكة.
    }
  }

  RoomInvitation _fromDocument(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data()!;
    return RoomInvitation(
      id: document.id,
      senderId: data['senderId'] as String? ?? '',
      senderDisplayName: data['senderDisplayName'] as String? ?? 'مستخدم',
      recipientId: data['recipientId'] as String? ?? '',
      roomId: data['roomId'] as String? ?? '',
      roomName: data['roomName'] as String? ?? 'غرفة الدردشة',
      expiresAt:
          (data['expiresAt'] as Timestamp?)?.toDate() ??
          DateTime.fromMillisecondsSinceEpoch(0),
      status: InvitationStatus.values.firstWhere(
        (status) => status.name == data['status'],
        orElse: () => InvitationStatus.expired,
      ),
      createdAt:
          (data['createdAt'] as Timestamp?)?.toDate() ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

class InMemoryRoomInvitationRepository implements RoomInvitationRepository {
  final _invitations = <String, RoomInvitation>{};
  final _changes = StreamController<void>.broadcast();

  @override
  Stream<List<RoomInvitation>> watchReceivedInvitations(
    String recipientId,
  ) async* {
    List<RoomInvitation> items() =>
        _invitations.values
            .where(
              (invitation) =>
                  invitation.recipientId == recipientId &&
                  invitation.status == InvitationStatus.pending &&
                  !invitation.hasExpired,
            )
            .toList()
          ..sort(
            (first, second) => second.createdAt.compareTo(first.createdAt),
          );
    yield items();
    await for (final _ in _changes.stream) {
      yield items();
    }
  }

  @override
  Future<void> sendInvitation({
    required AppUser sender,
    required AppUser recipient,
    required String roomId,
    required String roomName,
  }) async {
    final now = DateTime.now().toUtc();
    final id = now.microsecondsSinceEpoch.toString();
    _invitations[id] = RoomInvitation(
      id: id,
      senderId: sender.id,
      senderDisplayName: sender.displayName,
      recipientId: recipient.id,
      roomId: roomId,
      roomName: roomName,
      expiresAt: now.add(const Duration(minutes: 3)),
      status: InvitationStatus.pending,
      createdAt: now,
    );
    _changes.add(null);
  }

  @override
  Future<InvitationStatus> acceptInvitation({
    required String invitationId,
    required String recipientId,
  }) => _respond(invitationId, recipientId, InvitationStatus.accepted);

  @override
  Future<InvitationStatus> rejectInvitation({
    required String invitationId,
    required String recipientId,
  }) => _respond(invitationId, recipientId, InvitationStatus.rejected);

  Future<InvitationStatus> _respond(
    String invitationId,
    String recipientId,
    InvitationStatus target,
  ) async {
    final invitation = _invitations[invitationId];
    if (invitation == null || invitation.recipientId != recipientId) {
      return InvitationStatus.expired;
    }
    final status = invitation.hasExpired ? InvitationStatus.expired : target;
    _invitations[invitationId] = RoomInvitation(
      id: invitation.id,
      senderId: invitation.senderId,
      senderDisplayName: invitation.senderDisplayName,
      recipientId: invitation.recipientId,
      roomId: invitation.roomId,
      roomName: invitation.roomName,
      expiresAt: invitation.expiresAt,
      status: status,
      createdAt: invitation.createdAt,
    );
    _changes.add(null);
    return status;
  }
}
