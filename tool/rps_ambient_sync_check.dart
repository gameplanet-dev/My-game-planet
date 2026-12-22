// ignore_for_file: avoid_print
// مرآة قابلة للتشغيل لعقد «إسكات مؤثرات الخلفية في مباريات حجر ورقة مقص».
//
// `flutter test` لا يقلع في بيئة البناء هذه، لكن قرار الإسكات **منطق خالص**
// (حالة العميل ← هل مباراة جارية؟) فيمكن تشغيله مباشرة:
//
//   dart run tool/rps_ambient_sync_check.dart
//
// **يُشغَّل من جذر المشروع.** يقرأ `match.js` بمسار نسبي، ومن مجلد آخر يفشل
// صراحةً (`قراءة match.js`) بدل أن ينجح كاذباً — ورمز الخروج غير صفري حينها.
//
// **لا يُعاد تنفيذ المنطق هنا** — يُستورد الملف الحقيقي الذي يستدعيه التطبيق
// (`match_activity.dart`)، فلا تنحرف نسخة عن نسخة. ما يلي يحرس الشكوى:
// «المؤثرات الصوتية لا تتوقف عند بدء مباراة حجر ورقة مقص، بخلاف كرة الهدف و٩٩».
//
// **وإصلاح 2026-09-23 — لماذا كان هذا الملف ميتاً:** كان يستورد
// `match_activity.dart`، وكان ذلك يستورد `imported_game_integration.dart`،
// وذلك يستورد `package:flutter/widgets.dart` ⇒ `dart:ui` — و`dart run` لا
// يستطيع قراءة `dart:ui` إطلاقاً. فكان الفشل برمز الخروج **254** والخطأ
// `Dart library 'dart:ui' is not available on this platform`، **ولم ينتبه
// أحد لأن لا شيء كان يشغّل هذا الملف**: لا `package.json` ولا سكربت ولا CI.
// فحارس مكتوب لا يحرس، وموثَّق في `PROJECT_MAP.md` كأنه يعمل.
// الإصلاح: نُقلت القرارات الخالصة إلى `imported_game_decisions.dart` وهو
// **بلا أي استيراد**، ويستهلكه الطريقان معاً — التطبيق عبر
// `ImportedGameIntegration` (تفويض) وهذا الملف مباشرةً.
//
// **والتكذيب كشف ثغرة ثانية:** طفرة تقلب `isPaused` إلى `finished` **لم تُسقط
// أي فحص** — أي أن عقد زرّ الإيقاف المؤقت/الاستئناف كان مكشوفاً تماماً. فحُرست
// `isPaused` هنا أيضاً.
//
// **العطل الذي يحرسه هذا الملف:** كان `_ensureRpsConnection` يقارن اسم الحدث
// بـ`match_started`/`round_started`/`started`، والبروتوكول يرسل `game_started`
// و`game_stopped` و`match_finished` و`snapshot`. فلا يطابق شيء، ويبقى
// `isGameActive` كاذباً، وتبقى مؤثرات الخلفية تعمل طوال المباراة.
//
// القاعدة: `in_progress` و`paused` مباراة جارية (الاستراحة ليست نهاية)،
// و`waiting`/`finished` ليستا كذلك، وأي شيء آخر (بما فيه `null`) ليس مباراة.
import 'dart:io';

import 'package:gameplanet/src/features/games/imported/imported_game_decisions.dart';
import 'package:gameplanet/src/features/games/imported/rock-paper-scissors/match_activity.dart';

void main() {
  var failures = 0;
  void check(bool ok, String label, {String? reason}) {
    if (!ok) failures++;
    print('${ok ? "ok  " : "FAIL"} : $label${ok ? "" : "  <-- ${reason ?? ""}"}');
  }

  print('── حالات البروتوكول الفعلية (المصدر: match.js) ──');
  check(
    isRpsMatchActive('in_progress'),
    '`game_started` ينقل الحالة إلى in_progress ⇒ المباراة جارية والمؤثرات تُسكت',
  );
  check(
    isRpsMatchActive('paused'),
    '`game_paused` استراحة لا نهاية ⇒ تبقى المؤثرات مكتومة (مطابقة كرة الهدف)',
  );
  check(
    !isRpsMatchActive('waiting'),
    'قبل البدء (`snapshot` بحالة waiting) ⇒ مؤثرات الخلفية تعمل',
  );
  check(
    !isRpsMatchActive('finished'),
    '`game_stopped`/`match_finished` ⇒ تعود مؤثرات الخلفية',
  );

  print('── ما بعد `bot_removed`/`bot_room_banned` بعد نهاية مباراة ──');
  check(
    !isRpsMatchActive('waiting'),
    'الخادم يعيد الحالة إلى waiting ⇒ المؤثرات تعود (لا تبقى مكتومة بلا مباراة)',
  );

  print('── هامش الأمان ──');
  check(!isRpsMatchActive(null), 'حالة غائبة ⇒ لا نُسكت المؤثرات بلا سبب مؤكَّد');
  check(!isRpsMatchActive(''), 'حالة فارغة ⇒ لا إسكات');
  check(!isRpsMatchActive('unknown_status'), 'حالة غير معروفة ⇒ لا إسكات');

  // المجموعة النشطة **بالضبط** اثنتان لا أكثر: لو أُضيفت حالة إلى الدالة بلا
  // مراجعة الخادم لَأُسكتت المؤثرات في حالة لا مباراة فيها (أو العكس).
  check(
    const {'in_progress', 'paused'}.every(isRpsMatchActive) &&
        const ['waiting', 'finished', 'stopped'].every((s) => !isRpsMatchActive(s)),
    'المجموعة النشطة = {in_progress, paused} بالضبط',
  );

  // ── زرّ الإيقاف المؤقت / الاستئناف (`isPaused`) ────────────────────────────
  // `isPaused` هي التي تقلب الزرّ بين «إيقاف مؤقت» و«استئناف» في سجلّ الألعاب
  // المستوردة. وكانت **غير محروسة إطلاقاً** حتى كشفها تكذيب 2026-09-23: طفرة
  // تقلبها إلى `finished` **لم تُسقط أي فحص** (‎0 FAIL‎) — أي أن العقد كان
  // مكشوفاً تماماً. فحُرست هنا، وهي تُستورد من التعريف الخالص نفسه الذي يفوّض
  // إليه `ImportedGameIntegration.isPaused`.
  print('── زرّ الإيقاف المؤقت/الاستئناف (`isPaused`) ──');
  check(
    ImportedGameDecisions.isPaused('paused'),
    'حالة `paused` ⇒ الزرّ يصير «استئناف»',
  );
  check(
    !ImportedGameDecisions.isPaused('in_progress'),
    'مباراة جارية غير موقوفة ⇒ الزرّ يبقى «إيقاف مؤقت»',
  );
  for (final notPaused in const ['waiting', 'finished', 'stopped', 'unknown']) {
    check(
      !ImportedGameDecisions.isPaused(notPaused),
      'حالة `$notPaused` ليست استراحة ⇒ لا يُقلب الزرّ',
    );
  }
  check(
    !ImportedGameDecisions.isPaused(null),
    'حالة غائبة ⇒ لا يُقلب الزرّ (لا استراحة بلا سبب مؤكَّد)',
  );
  check(
    !ImportedGameDecisions.isPaused(''),
    'حالة فارغة ⇒ لا يُقلب الزرّ',
  );
  check(
    const ['in_progress', 'paused', 'waiting', 'finished', 'stopped']
            .where(ImportedGameDecisions.isPaused)
            .length ==
        1,
    'حالة واحدة بالضبط (`paused`) تعني استراحة — لا أكثر',
  );

  // ── حراسة الانحراف عن الخادم ──────────────────────────────────────────────
  // الدالة تشتقّ من حالة يملكها الخادم، فلو غيّر الخادم مفرداته أو تعريفه
  // لِـ«مباراة جارية» لَصارت هذه المرآة تحرس شيئاً لم يعد قائماً — نجاح كاذب.
  // نقرأ ملف الخادم ونؤكّد التطابق بدل الوثوق بأنه لن يتغيّر.
  print('── مطابقة تعريف الخادم (match.js) ──');
  final serverFile = File(
    'agora_token_worker/src/imported_games/rock-paper-scissors/match.js',
  );
  if (!serverFile.existsSync()) {
    // الفشل الصريح مقصود: مسار خاطئ يجب ألا يُترجم «نجاحاً».
    check(false, 'قراءة match.js', reason: 'الملف غير موجود: ${serverFile.path}');
  } else {
    final source = serverFile.readAsStringSync();
    for (final status in const ['waiting', 'in_progress', 'paused', 'finished']) {
      check(
        source.contains("'$status'"),
        'مفردات الخادم تحوي `$status`',
        reason: 'غيّر الخادم اسم الحالة — راجع isRpsMatchActive',
      );
    }
    // التعريف السلطوي: الخادم نفسه يعتبر in_progress أو paused مباراة جارية.
    final canonical = RegExp(
      r"status\s*===\s*'in_progress'\s*\|\|\s*this\.state\.status\s*===\s*'paused'",
    );
    final matches = canonical.allMatches(source).length;
    check(
      matches > 0,
      'تعريف الخادم «مباراة جارية» = in_progress أو paused ($matches موضعاً)',
      reason: 'تغيّر تعريف الخادم — أعد مطابقة isRpsMatchActive',
    );
  }

  print('── أسماء الأحداث القديمة لم تكن لتُطابق شيئاً ──');
  // تحرس سبب العطل صراحةً: لو عاد أحد ليقارن أسماء الأحداث، هذه الأسماء لا
  // تظهر في البروتوكول إطلاقاً فلا بديل عن الحالة.
  for (final legacy in const [
    'match_started',
    'round_started',
    'started',
    'match_ended',
    'match_stopped',
    'stopped',
  ]) {
    check(
      !isRpsMatchActive(legacy),
      'اسم الحدث القديم `$legacy` ليس حالة عميل ولا يجوز الاعتماد عليه',
    );
  }

  print('');
  if (failures == 0) {
    print('✔ عقد إسكات المؤثرات في حجر ورقة مقص: كل الفحوص ناجحة');
  } else {
    print('✘ فشل $failures فحصاً');
    // رمز خروج غير صفري: بدونه يُنهي `dart run` بنجاح دائماً، فلا تصلح المرآة
    // للربط في أي فحص آلي — «نجاح» لا يعني شيئاً إن لم يكن الفشل ممكناً.
    exitCode = 1;
  }
}
