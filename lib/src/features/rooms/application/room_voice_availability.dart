import '../../../shared/models/room.dart';

/// Minimum number of real (non-bot) members required in a room before
/// activating an Agora voice channel. Bots do not join Agora audio, so solo
/// human sessions avoid opening a billable Agora connection.
const int minHumansForVoiceChannel = 2;

/// Number of real (human, non-bot) members currently present in [room].
int humanRoomMemberCount(Room room) =>
    room.members.where((member) => !member.isBot).length;

/// Whether an Agora voice channel may be active for [room] right now.
///
/// Requires at least [minHumansForVoiceChannel] human members, and when
/// [userId] is supplied, requires that user to be an active non-bot member
/// of [room].
bool canUseRoomVoiceChannel(Room? room, {String? userId}) {
  if (room == null) return false;
  if (humanRoomMemberCount(room) < minHumansForVoiceChannel) {
    return false;
  }
  if (userId != null && userId.isNotEmpty) {
    return room.members.any(
      (member) => !member.isBot && member.userId == userId,
    );
  }
  return true;
}
