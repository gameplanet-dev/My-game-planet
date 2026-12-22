import 'package:material_ui/material_ui.dart';
import 'package:gameplanet/src/features/games/imported/imported_game_integration.dart';
import 'package:gameplanet/src/shared/models/room.dart';

import 'game_live_client.dart';

/// أيقونة الغرفة. **ثابت `Icons.` إلزامي:** Flutter يقصّ خطّ الأيقونات في
/// بناء الإصدار، فأيقونة مبنية من متغيّر أو من نصّ تصير مربّعاً فارغاً في
/// الـAPK. وهذه الأيقونة تعرض في قائمة الغرف وفي شاشة الانضمام.
IconData roomIcon() => Icons.extension_outlined;

// ── الاتصال وحالة المباراة ────────────────────────────────────────────────
//
// عميل واحد لكل غرفة يديره `GameLiveClient.getForRoom`. الغرفة المشتركة
// تُنادي `ensureConnection` مرة عند فتح الغرفة، و`events` للاشتراك،
// و`disposeForRoom` عند المغادرة — واللوحة **لا تُنشئ عميلاً ولا تُغلقه**،
// وإلا صار للغرفة اتصالان وحالتان متناقضتان.

Future<void> ensureConnection({required Room room}) =>
    GameLiveClient.getForRoom(room).connect();

Stream<Map<String, dynamic>> events({required Room room}) =>
    GameLiveClient.getForRoom(room).events;

/// حالة المباراة الخام. الغرفة تشتقّ منها إسكات مؤثرات الخلفية وعرض «إيقاف
/// اللعبة»، فلا تُرجع قيمة مخترعة.
String liveStatus({required Room room}) =>
    GameLiveClient.getForRoom(room).gameStatus;

bool isPlayingMatch({required Room room, required String userId}) {
  final client = GameLiveClient.getForRoom(room);
  return ImportedGameIntegration.isMatchActive(client.gameStatus) &&
      client.isPlayer(userId);
}

Future<void> disposeForRoom({required String roomId}) async =>
    GameLiveClient.disposeForRoom(roomId);

/// نصّ كل حدث في لغات الواجهة. الغرفة تنطقه للمستخدم فوراً، فلا يُترك فارغاً.
ImportedGameAnnouncement? announcementFor({
  required BuildContext context,
  required Map<String, dynamic> event,
}) {
  final message = event['message'];
  if (message is String && message.isNotEmpty) {
    return ImportedGameAnnouncement(text: message);
  }
  return null;
}

// ── المقاعد والاستبدال ───────────────────────────────────────────────────

Set<String> activePlayerIds({required Room room}) =>
    GameLiveClient.getForRoom(room).playerIds;

Future<void> replacePlayer({
  required Room room,
  required String outgoingPlayerId,
  required String incomingPlayerId,
  required String incomingPlayerName,
}) async {
  GameLiveClient.getForRoom(room).replacePlayer(
    outgoingPlayerId: outgoingPlayerId,
    incomingPlayerId: incomingPlayerId,
    incomingPlayerName: incomingPlayerName,
  );
}

// ── إجراءات الغرفة ───────────────────────────────────────────────────────

Future<void> showGameHowToPlay({
  required BuildContext context,
  required Room room,
  required String currentUserId,
}) async {}

Future<void> showGameStartGame({
  required BuildContext context,
  required Room room,
  required String currentUserId,
}) async {}
