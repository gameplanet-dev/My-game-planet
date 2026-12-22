import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/models/chat_message.dart';
import '../data/firestore_rooms_repository.dart';

final roomChatControllerProvider = NotifierProvider<RoomChatController, void>(
  RoomChatController.new,
);

class RoomChatController extends Notifier<void> {
  @override
  void build() {}

  Stream<List<ChatMessage>> watchMessages(String roomId) =>
      ref.read(roomsRepositoryProvider).watchMessages(roomId);

  Future<void> send({
    required String roomId,
    required String senderId,
    required String senderDisplayName,
    required String body,
  }) {
    final normalized = body.trim();
    if (normalized.isEmpty) {
      throw StateError('نص الرسالة لا يمكن أن يكون فارغاً.');
    }
    if (normalized.runes.length > 300) {
      throw StateError('لا يمكن أن تتجاوز رسالة الغرفة 300 حرفاً.');
    }
    return ref
        .read(roomsRepositoryProvider)
        .sendMessage(
          roomId: roomId,
          senderId: senderId,
          senderDisplayName: senderDisplayName,
          body: normalized,
        );
  }
}
