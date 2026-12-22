import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/friendship.dart';
import '../../auth/application/session_controller.dart';
import '../../social/data/social_repository.dart';

final friendsControllerProvider =
    NotifierProvider<FriendsController, List<Friendship>>(
      FriendsController.new,
    );

class FriendsController extends Notifier<List<Friendship>> {
  StreamSubscription<List<Friendship>>? _sub;
  String? _currentUserId;

  @override
  List<Friendship> build() {
    final session = ref.watch(authControllerProvider);
    final repo = ref.watch(socialRepositoryProvider);
    final userId = session.user?.id;
    
    // Register onDispose exactly once unconditionally
    ref.onDispose(() {
      _sub?.cancel();
      _sub = null;
    });

    if (_currentUserId != userId) {
      _sub?.cancel();
      _sub = null;
      _currentUserId = userId;
      if (userId != null && userId.isNotEmpty) {
        _sub = repo.watchFriendships(userId).listen(
          (friendships) => state = friendships,
          onError: (_, _) {},
        );
      } else {
        state = const [];
      }
    }
    return state;
  }

  void updateStatus(String requestId, FriendshipStatus newStatus) {
    state = [
      for (final relation in state)
        if (relation.requestId == requestId)
          relation.copyWith(status: newStatus)
        else
          relation,
    ];
  }
}
