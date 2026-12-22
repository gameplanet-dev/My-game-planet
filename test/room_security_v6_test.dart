import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/shared/models/room_join_request.dart';
import 'package:gameplanet/src/core/voice/agora_token_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'dart:convert';

void main() {
  test('request timestamp determines two-minute expiry', () {
    final expired = RoomJoinRequest(
      roomId: 'R',
      userId: 'u',
      displayName: 'u',
      handle: 'u',
      status: RoomJoinRequestStatus.pending,
      requestedAt: DateTime.now().toUtc().subtract(const Duration(minutes: 3)),
    );
    expect(expired.isActionable, isFalse);
  });
  test(
    'Firestore request mapper includes both timestamps and expiry timer',
    () {
      final source = File(
        'lib/src/features/rooms/data/firestore_rooms_repository_firestore.dart',
      ).readAsStringSync();
      expect(
        source,
        contains("requestedAt: (data['requestedAt'] as Timestamp?)?.toDate()"),
      );
      expect(
        source,
        contains("respondedAt: (data['respondedAt'] as Timestamp?)?.toDate()"),
      );
      expect(source, contains('Timer.periodic(const Duration(seconds: 1)'));
    },
  );
  test(
    'short-lived credentials cache and subscriber policy are respected',
    () async {
      var calls = 0;
      final client = AgoraTokenClient(
        tokenProvider: ([bool forceRefresh = false]) async => 'test',
        client: MockClient((request) async {
          calls++;
          return http.Response(
            jsonEncode({
              'appId': 'test',
              'channelId': 'gp_room_R',
              'uid': 12,
              'token': 'test',
              'canPublish': false,
              'expiresAt': DateTime.now().millisecondsSinceEpoch ~/ 1000 + 120,
            }),
            200,
          );
        }),
      );
      final a = await client.requestForRoom('R');
      final b = await client.requestForRoom('R');
      expect(a.canPublish, isFalse);
      expect(b.canPublish, isFalse);
      expect(calls, 1);
      await client.requestForRoom('R', forceRefresh: true);
      expect(calls, 2);
      client.dispose();
    },
  );
  test('room authority uses canonical owner ID in participant controls', () {
    final source = File(
      'lib/src/features/rooms/presentation/room_detail/room_detail_dialogs.dart',
    ).readAsStringSync();
    expect(source, contains('currentRoom.isOwner(userId)'));
    expect(source, contains('!room.isOwner(member.userId)'));
    expect(source, isNot(contains('member.role != RoomMemberRole.owner')));
  });
}
