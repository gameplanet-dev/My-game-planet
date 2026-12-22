// **لا تستورد هنا شيئاً يجرّ Flutter — عن قصد.**
//
// هذا الملف يُستورد من `tool/rps_ambient_sync_check.dart` ليُشغَّل بـ`dart run`،
// و`dart run` لا يستطيع قراءة `dart:ui` إطلاقاً. وكان هذا الملف يستورد
// `../imported_game_integration.dart` — وهو يستورد `package:flutter/widgets.dart`
// — فكانت المرآة **غير قابلة للتشغيل**: رمز الخروج 254 والخطأ
// `Dart library 'dart:ui' is not available on this platform` (مقيس 2026-09-23).
// والسبب أن القرارات الخالصة كانت محبوسة في ملف يحمل أنواع الواجهة، فنُقلت إلى
// `imported_game_decisions.dart` وهو بلا أي استيراد.
import '../imported_game_decisions.dart';

/// هل مباراة حجر ورقة مقص جارية الآن؟
///
/// **دالة حرّة خالصة بلا أي اعتماد على Flutter أو Firebase.** قرارها هو ما
/// يوقف مؤثرات الخلفية، وهو قرار يُحرس بالأرقام لا بالعين.
///
/// **من يستدعيها فعلاً؟** مرآة واحدة: `tool/rps_ambient_sync_check.dart`.
/// (كانت الوثيقة هنا تقول إن `room_detail_presence.dart` يناديها **أيضاً**،
/// وهذا غير صحيح بالقياس: ذلك الملف يمرّ عبر `registration.isMatchActive(room)`
/// أي عبر `imported_games_registry.dart` ثم `ImportedGameIntegration`. صُحّح
/// 2026-09-23.)
///
/// **وكيف لا تنحرف عن مسار التطبيق؟** لأن الطريقين ينتهيان إلى **تعريف واحد**:
///
/// - التطبيق: registry ← `ImportedGameIntegration.isMatchActive` ← `ImportedGameDecisions`
/// - المرآة: هذا الملف ← `ImportedGameDecisions`
///
/// **لماذا لا نقرأ أسماء الأحداث مباشرة؟** لأن العطل الأصلي كان بالضبط هذا:
/// كان الفحص يبحث عن `match_started` و`round_started` و`started`، وبروتوكول
/// حجر ورقة مقص لا يرسل أياً منها — يرسل `game_started` و`game_stopped` و
/// `match_finished`. فلم يطابق الفحص شيئاً أبداً، وبقيت مؤثرات الخلفية تعمل
/// طوال المباراة بينما تتوقف في كرة الهدف و٩٩. الحالة (`gameStatus`) هي
/// الحقيقة الوحيدة الجامعة: كل حدث يُحدّثها، ثم نشتق منها القرار مرة واحدة.
///
/// الحالتان الوحيدتان بلا مباراة هما `waiting` (قبل البدء) و`finished`
/// (بعد النهاية). أما `paused` فمباراة قائمة توقّفت لحظةً: إبقاء المؤثرات
/// موقوفة فيها هو الصواب — وهو سلوك كرة الهدف نفسه الذي لا يغيّر `isGameActive`
/// عند `paused` ولا عند `resumed`. لو عُدَّت `paused` غير جارية لعادت مؤثرات
/// الخلفية في منتصف المباراة عند كل استراحة.
///
/// أي حالة غير معروفة أو `null` تُعدّ **غير جارية**: الأصل ألا نُسكت مؤثرات
/// الخلفية بلا سبب مؤكَّد.
bool isRpsMatchActive(String? gameStatus) =>
    ImportedGameDecisions.isMatchActive(gameStatus);
