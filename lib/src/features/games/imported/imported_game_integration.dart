// Design reminder: every decision the shared room screen must make about an
// imported game lives here as a pure function, so it can be guarded by a check
// instead of being re-derived — and re-forgotten — at each call site.
//
// **والقرارات نفسها لم تعد في هذا الملف.** انتقلت إلى
// `imported_game_decisions.dart` لأنه **بلا أي استيراد**، فيمكن لمرآة أن
// تشغّله بـ`dart run`. أما هذا الملف فيستورد `package:flutter/widgets.dart`
// لأنه يحمل typedefs تأخذ `BuildContext` و`Room` و`AppSound` — فلو بقيت
// القرارات هنا لتعذّر تشغيل أي مرآة لها. وهذا وقع فعلاً (مقيس 2026-09-23:
// `tool/rps_ambient_sync_check.dart` كان يفشل برمز الخروج 254 لأن سلسلة
// الاستيراد تنتهي إلى `dart:ui`).
//
// فالأسماء العامة أدناه محفوظة كما هي (‎57‎ موضع نداء قائم)، وكل دالة تفوّض
// إلى `ImportedGameDecisions`. والتفويض آمن ضد الانحراف: لو تغيّر توقيع في
// الملف الخالص لامتنع البناء هنا، فلا يمكن أن ينحرفا صامتين.
import 'package:flutter/widgets.dart';

import '../../../core/audio/audio_feedback_service.dart';
import '../../../shared/models/room.dart';
import 'imported_game_decisions.dart';

/// القرارات الخالصة — **تفويض لا تعريف.**
///
/// الشرح الكامل لكل قرار (وسبب اعتبار `paused` مباراةً جارية، ولماذا لا يُعرض
/// زرّ البدء لغير المالك…) في `imported_game_decisions.dart`. **ولا يُكرَّر هنا
/// كي لا تنحرف نسختان**: ملف بلا استيراد يُشغَّل بـ`dart run`، وهذا الملف
/// يحمل أنواع الواجهة.
///
/// وهذه الأسماء العامة محفوظة كما هي لأن ‎57‎ موضع نداء قائماً يناديها — في
/// التطبيق والاختبارات.
abstract final class ImportedGameIntegration {
  /// الحالات التي تعني «مباراة قائمة الآن» — التعريف في الملف الخالص.
  static const activeStatuses = ImportedGameDecisions.activeStatuses;

  static bool isMatchActive(String? status) =>
      ImportedGameDecisions.isMatchActive(status);

  static bool isPaused(String? status) =>
      ImportedGameDecisions.isPaused(status);

  static bool shouldOfferStartGame({
    required bool hasStartGame,
    bool? isOwner,
    bool? canManage,
    required bool isMatchActive,
  }) => ImportedGameDecisions.shouldOfferStartGame(
    hasStartGame: hasStartGame,
    isOwner: isOwner,
    canManage: canManage,
    isMatchActive: isMatchActive,
  );

  static bool shouldOfferAddBot({
    required bool supportsBots,
    required bool hasAddBot,
    required bool isOwner,
    required bool isMatchActive,
    required int presentBots,
    int maxBots = 1,
  }) => ImportedGameDecisions.shouldOfferAddBot(
    supportsBots: supportsBots,
    hasAddBot: hasAddBot,
    isOwner: isOwner,
    isMatchActive: isMatchActive,
    presentBots: presentBots,
    maxBots: maxBots,
  );

  static bool shouldOfferLiveControls({
    required bool hasStopGame,
    bool? isOwner,
    bool? canManage,
    required bool isMatchActive,
  }) => ImportedGameDecisions.shouldOfferLiveControls(
    hasStopGame: hasStopGame,
    isOwner: isOwner,
    canManage: canManage,
    isMatchActive: isMatchActive,
  );

  static bool shouldOfferPauseControl({
    required bool hasPauseGame,
    required bool hasResumeGame,
    bool? isOwner,
    bool? canManage,
    required bool isMatchActive,
  }) => ImportedGameDecisions.shouldOfferPauseControl(
    hasPauseGame: hasPauseGame,
    hasResumeGame: hasResumeGame,
    isOwner: isOwner,
    canManage: canManage,
    isMatchActive: isMatchActive,
  );
}

/// ما يجب أن يُقال ويُعزَف عند حدث من اللعبة.
///
/// **لماذا لا تتولّى الوحدة الإعلان بنفسها؟** لأن العزف يمرّ بمزوّد Riverpod
/// والإعلان يحتاج حالة الشاشة الحيّة (`mounted`). فتقول الوحدة *ماذا*، وتقول
/// الشاشة *كيف* — وهذا يبقي نصوص اللعبة داخل وحدتها، ويبقي دورة الحياة في
/// الشاشة التي تملكها.
class ImportedGameAnnouncement {
  const ImportedGameAnnouncement({required this.text, this.sound});

  final String text;
  final AppSound? sound;
}

/// يضمن اتصال اللعبة بخادمها. تُنادى مرة واحدة لكل غرفة.
typedef ImportedGameConnect = Future<void> Function({required Room room});

/// يُغلق عميل اللعبة عند مغادرة الشاشة.
///
/// يأخذ `roomId` لا `Room`: تُنادى من `dispose()` حيث لا يُقرأ مزوّد ولا
/// يُبنى نموذج — وهي آخر لحظة يملك فيها أحد مرجعاً للغرفة.
typedef ImportedGameDispose = void Function({required String roomId});

/// دفق أحداث اللعبة الخام من خادمها السلطوي.
typedef ImportedGameEvents = Stream<Map<String, dynamic>> Function({
  required Room room,
});

/// نصّ الإعلان وصوته لحدثٍ ما — يُبنى بسياق الواجهة لأنه نصّ مترجم.
typedef ImportedGameAnnouncementFor =
    ImportedGameAnnouncement? Function({
      required BuildContext context,
      required Map<String, dynamic> event,
    });

/// هل هذا المستخدم لاعب في المباراة الجارية الآن؟
typedef ImportedGameIsPlaying = bool Function({
  required Room room,
  required String userId,
});

/// حالة اللعبة الحالية كما يراها عميلها.
typedef ImportedGameLiveStatus = String Function({required Room room});

/// أمر مباشر لخادم اللعبة (إيقاف · إيقاف مؤقت · استئناف).
typedef ImportedGameLiveCommand = void Function({required Room room});

/// بوتات اللعبة بصيغة موحّدة: `{id, name|displayName, ...}`.
typedef ImportedGameBots = List<Map<String, dynamic>> Function({
  required Room room,
});
