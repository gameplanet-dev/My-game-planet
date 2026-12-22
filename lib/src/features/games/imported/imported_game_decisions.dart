// **هذا الملف بلا أي استيراد — عن قصد. لا تُضِف إليه استيراداً أبداً.**
//
// السبب: هذه قرارات خالصة (حالة نصّية ← قرار) لا تحتاج Flutter ولا Firebase،
// ويجب أن تُشغَّل بـ`dart run` في مرآة تحرسها. و`dart run` لا يستطيع قراءة
// `dart:ui` إطلاقاً، فلو استورد هذا الملف أي شيء يجرّ Flutter لفشلت المرآة
// بـ«Dart library 'dart:ui' is not available on this platform».
//
// وهذا العطل وقع فعلاً (مقيس 2026-09-23): كانت هذه القرارات داخل
// `imported_game_integration.dart` الذي يستورد `package:flutter/widgets.dart`
// لاحتياجه إلى `BuildContext` و`Room` و`AppSound` في typedefs الخاصة به.
// فصار حارس `tool/rps_ambient_sync_check.dart` **غير قابل للتشغيل** (رمز
// الخروج 254)، ولم ينتبه أحد لأن لا شيء يشغّله.
//
// فالقاعدة الآن: **القرارات هنا، وأنواع الواجهة في `imported_game_integration.dart`.**
// ويستهلكها الاثنان: التطبيق عبر `ImportedGameIntegration` (وهو يفوّض إلى هنا)،
// والمرآة عبر `rock-paper-scissors/match_activity.dart` (وهو يفوّض إلى هنا).
// فلا توجد نسختان تنحرف إحداهما عن الأخرى.

/// قرارات الشاشة المشتركة تجاه لعبة مستوردة.
///
/// كانت `ImportedGameIntegration` تحملها، ونُقلت هنا لتبقى قابلة للتشغيل
/// بلا Flutter. و`ImportedGameIntegration` ما زالت الأسماء العامة التي تناديها
/// مواضع النداء القائمة (‎57‎ موضعاً)، وهي تفوّض كل دالة إلى هنا.
abstract final class ImportedGameDecisions {
  /// الحالات التي تعني «مباراة قائمة الآن».
  ///
  /// الحالتان الوحيدتان بلا مباراة هما `waiting` (قبل البدء) و`finished`
  /// (بعد النهاية). أما `paused` فمباراة قائمة توقّفت لحظةً: إبقاء المؤثرات
  /// موقوفة فيها هو الصواب — وهو سلوك كرة الهدف نفسه. لو عُدَّت `paused` غير
  /// جارية لعادت مؤثرات الخلفية في منتصف المباراة عند كل استراحة.
  static const activeStatuses = <String>{'in_progress', 'paused'};

  /// أي حالة غير معروفة أو `null` أو فارغة تُعدّ **غير جارية**: الأصل ألا
  /// نُسكت مؤثرات الخلفية، ولا نعرض «إيقاف اللعبة»، بلا سبب مؤكَّد.
  static bool isMatchActive(String? status) =>
      activeStatuses.contains(status ?? '');

  /// مباراة قائمة لكن موقوفة مؤقتاً — يقلب زرّ الإيقاف المؤقت إلى استئناف.
  static bool isPaused(String? status) => status == 'paused';

  /// يُعرض «بدء اللعبة» لمن يملك صلاحية إدارة المباريات، وفقط إن كانت اللعبة لا تجري.
  ///
  /// والشرط `hasStartGame` ليس تحصيلاً: لعبة بلا `showStartGame` لا تعرف كيف
  /// تبدأ، فإظهار الزرّ لها يفتح نافذة فارغة.
  static bool shouldOfferStartGame({
    required bool hasStartGame,
    bool? isOwner,
    bool? canManage,
    required bool isMatchActive,
  }) {
    final allowed = canManage ?? isOwner ?? false;
    return hasStartGame && allowed && !isMatchActive;
  }

  /// يُعرض «إضافة بوت» للمالك، خارج المباراة، ولا يُعرض وبوتٌ حاضر بالفعل.
  ///
  /// وهذا يطابق سلوك حجر ورقة مقص المنشور: `botParticipant == null && !isLive`.
  /// لعبة لا تدعم البوتات (`supportsBots == false`) لا يُعرض لها الزرّ أصلاً،
  /// ولو كان لها `showAddBot`.
  static bool shouldOfferAddBot({
    required bool supportsBots,
    required bool hasAddBot,
    required bool isOwner,
    required bool isMatchActive,
    required int presentBots,
    int maxBots = 1,
  }) =>
      supportsBots &&
      hasAddBot &&
      isOwner &&
      !isMatchActive &&
      presentBots < maxBots;

  /// أزرار المباراة الجارية (إيقاف · إيقاف مؤقت) تُعرض لمن يملك صلاحية الإدارة وفقط إن كانت
  /// اللعبة تجري **وتعرف كيف تُوقف**. لعبة بلا `stopGame` لا تُعرض لها أزرار
  /// لا تُنفَّذ.
  static bool shouldOfferLiveControls({
    required bool hasStopGame,
    bool? isOwner,
    bool? canManage,
    required bool isMatchActive,
  }) {
    final allowed = canManage ?? isOwner ?? false;
    return hasStopGame && allowed && isMatchActive;
  }

  /// هل يُعرض زرّ الإيقاف المؤقت/الاستئناف؟ يحتاج الأمرين معاً: لعبة تعرف
  /// الإيقاف المؤقت وحده بلا استئناف تُجمّد المباراة بلا مخرج.
  static bool shouldOfferPauseControl({
    required bool hasPauseGame,
    required bool hasResumeGame,
    bool? isOwner,
    bool? canManage,
    required bool isMatchActive,
  }) {
    final allowed = canManage ?? isOwner ?? false;
    return hasPauseGame && hasResumeGame && allowed && isMatchActive;
  }
}
