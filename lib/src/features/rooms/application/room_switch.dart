import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/accessibility/game_announcer.dart';
import '../../../core/audio/audio_feedback_service.dart';
import '../../../core/presence/application_presence_client.dart';
import '../../../core/rooms/room_presence_client.dart';
import '../../../core/rooms/room_recovery_memory.dart';
import '../../../shared/models/room.dart';
import '../../auth/application/session_controller.dart';
import '../../games/data/goalball_live_client.dart';
import '../../games/data/ninety_nine_live_client.dart';
import '../../games/imported/imported_games_registry.dart';
import 'active_room_controller.dart';
import 'rooms_controller.dart';
import 'voice_room_controller.dart';

/// **يُغلق قنوات الألعاب الحيّة للغرفة السابقة.**
///
/// **ولماذا لا يكفي قطع الصوت:** قناة اللعبة (كرة الهدف، ٩٩، والألعاب
/// المستوردة) اتصال WebSocket مستقل عن قناة Agora وعن الحضور. وبقاؤه مفتوحاً
/// بعد الانتقال يعني أن الخادم يرى اللاعب «حاضراً» في مباراة غرفة غادرها،
/// فينتظر دوره ورميته. وهو أسوأ من عضو شبح في القائمة: المباراة تتوقف على
/// لاعب لا يراها.
///
/// **والنوع يأتي من الغرفة النشطة** لا من اسم مكتوب هنا: تسجيل اللعبة المستوردة
/// هو من يعرف عميلها (`dispose`).
void disposeGameConnectionsForRoom(
  WidgetRef ref, {
  required String roomId,
  required RoomTableType? roomType,
}) {
  unawaited(ref.read(audioFeedbackProvider).stopAllRoomGameAudio());
  unawaited(ref.read(gameAnnouncerProvider).stop());
  unawaited(ref.read(goalballLiveClientProvider).disconnect());
  unawaited(ref.read(ninetyNineLiveClientProvider).disconnect());
  if (roomType != null) {
    ImportedGamesRegistry.byRoomType(roomType)?.dispose?.call(roomId: roomId);
  }
}

/// **الانتقال إلى غرفة أخرى يترك الأولى خلفه — كاملةً.**
///
/// **العطل المقيس:** الانضمام من شاشة الأصدقاء أو الواردات أو المتصلين كان
/// يستدعي `join` وحدها. فمن كان في غرفة ثم دخل غرفة صديقه صار **عضواً في
/// الاثنتين**، وبقي صوتُه في قناة الأولى (Agora لا تعرف «غرفة» بل قناة)،
/// وبقي نبض الحضور على الأولى، وبقيت `RoomRecoveryMemory` تحمل معرّفها —
/// فيعيد التطبيق فتح الغرفة **الخطأ** عند الإقلاع التالي.
///
/// **والنتيجة أسوأ من مجرّد عضويتين:** المالك القديم يرى عضواً حاضراً لا
/// يسمع ولا يتكلّم، والخادم لا يكتب له «فقد الاتصال» لأن نبضاً ما زال يصل.
///
/// **والترتيب مقصود:**
/// 1. الصوت أولاً — قبل أن تُحذف العضوية، لأن قطع القناة يحتاج أن يكون
///    المستخدم ما زال معروفاً للغرفة.
/// 2. الذاكرة — وإلا أعاد التطبيق فتح الغرفة القديمة.
/// 3. الحضور — إبلاغ خادم الحضور بالخروج قبل مسح المعرّف النشط.
/// 4. مسح المعرّف النشط — فتصير الغرفة الجديدة هي النشطة وحدها.
/// 5. العضوية أخيراً — لأنها الوحيدة التي قد تحذف الغرفة (آخر إنسان فيها)،
///    ولا يصحّ حذف غرفة قبل أن يُقطع الصوت عنها.
Future<void> detachFromRoomBeforeSwitch({
  required String previousRoomId,
  required String userId,
  required bool invisibleMode,
  required RoomsController roomsController,
  required VoiceRoomController voiceController,
  required ActiveRoomIdNotifier activeRoomIdNotifier,
  /// **صحيح عند الانتقال إلى غرفة أخرى، لا عند الخروج إلى الرئيسية.**
  ///
  /// `heartbeat(clearActiveRoom: true)` لا يُنتظَر (unawaited)، فقد يصل
  /// الخادم **بعد** أن تنشر الغرفة الجديدة معرّفها النشط — فيمسحه. والنتيجة:
  /// اللاعب في غرفة وأصدقاؤه يرونه في الرئيسية، ونبضة الغرفة الجديدة تُعاد
  /// كتابتها في النبضة التالية لكن النافذة بينهما كافية لظهور خطأ. وعند
  /// الانتقال لا داعي للمسح أصلاً: الغرفة الجديدة ستكتب معرّفها.
  bool headingToAnotherRoom = false,
}) async {
  try {
    await voiceController.disconnect(expectedRoomId: previousRoomId);
  } catch (_) {
    // فشل قطع الصوت لا يمنع الانتقال: البقاء في الغرفة القديمة أسوأ.
  }

  await RoomRecoveryMemory().clear();

  unawaited(RoomPresenceClient().leave(roomId: previousRoomId).catchError((_) {}));

  // **المتخفّي لا يُبلَّغ عنه شيء.** إبلاغ `ApplicationPresenceObject`
  // بـ`clearActiveRoom` يكتب لأصدقائه «في الرئيسية الآن»، فيصير الإخفاء
  // إعلاناً بوجود — وهو نقيض مقصوده.
  if (!invisibleMode && !headingToAnotherRoom) {
    unawaited(
      ApplicationPresenceClient().heartbeat(clearActiveRoom: true).catchError(
        (_) {},
      ),
    );
  }

  activeRoomIdNotifier.markVoluntaryLeave(previousRoomId);
  activeRoomIdNotifier.clearIf(previousRoomId);

  try {
    await roomsController.leave(roomId: previousRoomId, userId: userId);
  } catch (_) {
    // **لا `leaveIfNotDeleted` هنا:** ذاك مسار شاشة الغرفة حين يفشل الحذف،
    // وهنا الانتقال يمضي قدماً على أي حال — والفشل الصامت مقبول لأن الخادم
    // ينظّف الغرف المهجورة.
  }
}

/// يترك الغرفة النشطة **قبل إنشاء** غرفة جديدة — والمعرّف الجديد لم يُعرف بعد.
///
/// **ولماذا دالة مستقلة:** `leaveActiveRoomBeforeJoining` تحتاج `targetRoomId`
/// لتتجنّب الخروج من الغرفة نفسها، ولا معرّف هنا قبل `create`. ونسيان هذا
/// المسار يُنتج المالك في غرفتين: يملك الجديدة وصوته في القديمة.
Future<void> leaveActiveRoomBeforeCreating({required WidgetRef ref}) async {
  final user = ref.read(authControllerProvider).user;
  if (user == null) return;
  final previousRoomId = ref.read(activeRoomIdProvider);
  if (previousRoomId == null || previousRoomId.isEmpty) return;
  final previousRoom = ref.read(activeRoomControllerProvider);
  disposeGameConnectionsForRoom(
    ref,
    roomId: previousRoomId,
    roomType: previousRoom?.type,
  );
  await detachFromRoomBeforeSwitch(
    previousRoomId: previousRoomId,
    userId: user.id,
    invisibleMode: user.invisibleMode,
    roomsController: ref.read(roomsControllerProvider.notifier),
    voiceController: ref.read(voiceRoomControllerProvider.notifier),
    activeRoomIdNotifier: ref.read(activeRoomIdProvider.notifier),
    headingToAnotherRoom: true,
  );
}

/// الغلاف الذي تستدعيه الشاشات: يقرأ الغرفة النشطة ويخرج منها إن كانت غير
/// الغرفة المقصودة.
///
/// **ولا يخرج إن كانت الغرفة النشطة هي نفسها المقصودة** — فإعادة الدخول إلى
/// الغرفة التي أنت فيها ليست انتقالاً، وإخراج المستخدم منها ثم إدخاله إياها
/// يفقده مقعده في اللعبة وصوته بلا سبب.
Future<void> leaveActiveRoomBeforeJoining({
  required WidgetRef ref,
  required String targetRoomId,
}) async {
  final user = ref.read(authControllerProvider).user;
  if (user == null) return;
  final previousRoomId = ref.read(activeRoomIdProvider);
  if (previousRoomId == null || previousRoomId.isEmpty) return;
  if (previousRoomId == targetRoomId) return;
  // **قبل قطع الصوت:** قناة اللعبة تُغلق أولاً حتى لا يبقى الخادم ينتظر
  // رمية من لاعب انتقل. والنوع من الغرفة النشطة لا من اسم مكتوب.
  final previousRoom = ref.read(activeRoomControllerProvider);
  disposeGameConnectionsForRoom(
    ref,
    roomId: previousRoomId,
    roomType: previousRoom?.type,
  );
  await detachFromRoomBeforeSwitch(
    previousRoomId: previousRoomId,
    userId: user.id,
    invisibleMode: user.invisibleMode,
    roomsController: ref.read(roomsControllerProvider.notifier),
    voiceController: ref.read(voiceRoomControllerProvider.notifier),
    activeRoomIdNotifier: ref.read(activeRoomIdProvider.notifier),
    headingToAnotherRoom: true,
  );
}
