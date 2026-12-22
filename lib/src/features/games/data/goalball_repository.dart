import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_runtime.dart';
import '../../../shared/models/goalball_match.dart';
import '../../../shared/models/room.dart';

final goalballRepositoryProvider = Provider<GoalballRepository>((ref) {
  return ref.watch(firebaseRuntimeProvider).isReady
      ? FirestoreGoalballRepository(FirebaseFirestore.instance)
      : InMemoryGoalballRepository();
});

final goalballMatchProvider = StreamProvider.autoDispose
    .family<GoalballMatch?, String>(
      (ref, roomId) => ref.watch(goalballRepositoryProvider).watchMatch(roomId),
    );

abstract interface class GoalballRepository {
  Stream<GoalballMatch?> watchMatch(String roomId);
  Future<GoalballMatch> startMatch({
    required Room room,
    required String ownerId,
  });
  Future<void> stopMatch({required String roomId, required String ownerId});
}

class FirestoreGoalballRepository implements GoalballRepository {
  FirestoreGoalballRepository(this._firestore);

  final FirebaseFirestore _firestore;

  DocumentReference<Map<String, dynamic>> _match(String roomId) => _firestore
      .collection('rooms')
      .doc(roomId)
      .collection('goalballMatch')
      .doc('current');

  @override
  Stream<GoalballMatch?> watchMatch(String roomId) => _match(roomId)
      .snapshots()
      .map((snapshot) {
        final data = snapshot.data();
        if (!snapshot.exists || data == null) return null;
        return GoalballMatch.fromData(
          roomId: roomId,
          data: data,
          createdAt:
              (data['createdAt'] as Timestamp?)?.toDate() ??
              DateTime.now().toUtc(),
        );
      });

  @override
  Future<GoalballMatch> startMatch({
    required Room room,
    required String ownerId,
  }) async {
    if (room.type != RoomTableType.goalball || room.ownerId != ownerId) {
      throw StateError('لا يملك هذا المستخدم صلاحية بدء مباراة كرة الهدف.');
    }
    // Include bot-aware logic: dead path previously required exactly 2 humans.
    final humanPlayers = room.members
        .where((member) => !member.isListener && !member.isBot)
        .toList();
    final botPlayers = room.members.where((member) => member.isBot).toList();
    if (botPlayers.isNotEmpty) {
      if (humanPlayers.length != 1) {
        throw StateError(
          'عند وجود بوت، يجب أن يبقى لاعب بشري واحد نشط فقط قبل بدء المباراة.',
        );
      }
    } else {
      if (humanPlayers.length != 2) {
        throw StateError(
          'يرجى من اللاعب الذي لن يلعب تفعيل وضع المتفرج قبل بدء المباراة.',
        );
      }
    }
    // This Firestore path is now secondary; live server owns match lifecycle.
    // Keep for offline/in-memory fallback but delegate to live client when available.
    final players = humanPlayers;
    final match = GoalballMatch(
      roomId: room.id,
      status: GoalballMatchStatus.running,
      playerOneId: players.first.userId,
      playerOneName: players.first.displayName,
      playerTwoId: botPlayers.isNotEmpty
          ? botPlayers.first.userId
          : players.last.userId,
      playerTwoName: botPlayers.isNotEmpty
          ? botPlayers.first.displayName
          : players.last.displayName,
      ballHolderId: players.first.userId,
      playerOneScore: 0,
      playerTwoScore: 0,
      targetScore: 5,
      round: 1,
      createdAt: DateTime.now().toUtc(),
      ballSoundIntervalMs: 3100,
      botParticipant: botPlayers.isNotEmpty
          ? GoalballBotParticipant(
              id: botPlayers.first.userId,
              displayName: botPlayers.first.displayName,
              locale: 'ar',
              difficulty: 'standard',
            )
          : null,
    );
    await _match(room.id).set({
      ...match.toData(),
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    return match;
  }

  @override
  Future<void> stopMatch({
    required String roomId,
    required String ownerId,
  }) async {
    final room = await _firestore.collection('rooms').doc(roomId).get();
    if (!room.exists || room.data()?['ownerId'] != ownerId) {
      throw StateError('لا يملك هذا المستخدم صلاحية إيقاف المباراة.');
    }
    await _match(roomId).set({
      'status': GoalballMatchStatus.stopped.name,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}

class InMemoryGoalballRepository implements GoalballRepository {
  final _matches = <String, GoalballMatch>{};
  final _changes = StreamController<Map<String, GoalballMatch>>.broadcast();

  @override
  Stream<GoalballMatch?> watchMatch(String roomId) async* {
    yield _matches[roomId];
    yield* _changes.stream.map((matches) => matches[roomId]);
  }

  @override
  Future<GoalballMatch> startMatch({
    required Room room,
    required String ownerId,
  }) async {
    if (room.type != RoomTableType.goalball || room.ownerId != ownerId) {
      throw StateError('لا يملك هذا المستخدم صلاحية بدء مباراة كرة الهدف.');
    }
    final humanPlayers = room.members
        .where((member) => !member.isListener && !member.isBot)
        .toList();
    final botPlayers = room.members.where((member) => member.isBot).toList();
    if (botPlayers.isNotEmpty) {
      if (humanPlayers.length != 1) {
        throw StateError(
          'عند وجود بوت، يجب أن يبقى لاعب بشري واحد نشط فقط قبل بدء المباراة.',
        );
      }
    } else {
      if (humanPlayers.length != 2) {
        throw StateError(
          'يرجى من اللاعب الذي لن يلعب تفعيل وضع المتفرج قبل بدء المباراة.',
        );
      }
    }
    final players = humanPlayers;
    final match = GoalballMatch(
      roomId: room.id,
      status: GoalballMatchStatus.running,
      playerOneId: players.first.userId,
      playerOneName: players.first.displayName,
      playerTwoId: botPlayers.isNotEmpty
          ? botPlayers.first.userId
          : players.last.userId,
      playerTwoName: botPlayers.isNotEmpty
          ? botPlayers.first.displayName
          : players.last.displayName,
      ballHolderId: players.first.userId,
      playerOneScore: 0,
      playerTwoScore: 0,
      targetScore: 5,
      round: 1,
      createdAt: DateTime.now().toUtc(),
      ballSoundIntervalMs: 3100,
      botParticipant: botPlayers.isNotEmpty
          ? GoalballBotParticipant(
              id: botPlayers.first.userId,
              displayName: botPlayers.first.displayName,
              locale: 'ar',
              difficulty: 'standard',
            )
          : null,
    );
    _matches[room.id] = match;
    _changes.add(Map.unmodifiable(_matches));
    return match;
  }

  @override
  Future<void> stopMatch({
    required String roomId,
    required String ownerId,
  }) async {
    final current = _matches[roomId];
    if (current == null) return;
    _matches[roomId] = GoalballMatch(
      roomId: current.roomId,
      status: GoalballMatchStatus.stopped,
      playerOneId: current.playerOneId,
        teamAIds: current.teamAIds,
        teamBIds: current.teamBIds,
      playerOneName: current.playerOneName,
      playerTwoId: current.playerTwoId,
      playerTwoName: current.playerTwoName,
      ballHolderId: current.ballHolderId,
      playerOneScore: current.playerOneScore,
      playerTwoScore: current.playerTwoScore,
      targetScore: current.targetScore,
      round: current.round,
      createdAt: current.createdAt,
      ballSoundIntervalMs: current.ballSoundIntervalMs,
      direction: current.direction,
      winnerId: current.winnerId,
      botParticipant: current.botParticipant,
      bannedBots: current.bannedBots,
    );
    _changes.add(Map.unmodifiable(_matches));
  }
}
