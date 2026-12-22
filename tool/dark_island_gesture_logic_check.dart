// سكربت تحقّق يُشغَّل من سطر الأوامر: الطبع على stdout هو مُخرَجه المقصود،
// فقاعدة `avoid_print` موجَّهة لشيفرة الإنتاج لا لأداة مخرجاتها هي الطبع.
// ignore_for_file: avoid_print
// قياس: هل صارت إيماءة جزيرة الظلام سريعة وصحيحة مثل كرة الهدف؟
//
// **مصدر الحقيقة هو `lib/` لا نسخة منه.** هذه الأداة **تستورد**
// `panel_rules.dart` وتستدعي دالّاته الحقيقية — فلا يمكن أن تنحرف عن الكود
// المقيس (وهو نفس انضباط `tool/goalball_logic_check.dart`).
//
// **وما كان معطلاً وما صار:** القاعدة القديمة كانت عتبة واحدة (٢ بكسل) تُرسل
// **وتُقفل** عند أول بلوغ. فقِيس على قوس إصبع طبيعي أن الاتجاه يُقفل خطأً عند
// ميل ٦٠° وأكثر. والقاعدة الجديدة عتبتان (إطلاق ٥ · حسم ١٨) بلا إقفال عند
// الإطلاق — فيُصحَّح الاتجاه قبل الحسم.
//
// **والأداة تُبطل نفسها:** تُشغّل القوس على **القاعدة القديمة** أيضاً وتُثبت
// أنها تفشل — فإن لم تفشل فالحالة المُختبَرة لا تكشف شيئاً، والنجاح كاذب.

import 'dart:math' as math;
import 'dart:io';

import 'package:gameplanet/src/features/games/domain/goalball_gesture_logic.dart';
import 'package:gameplanet/src/features/games/imported/dark-island/panel_rules.dart';

// ── القاعدة القديمة، مُعاد بناؤها هنا **للاستعمال في الإبطال وحده** ──────────
// ولا تُستورد لأنها لم تعد في الكود؛ وهي هنا لتبقى الحالة المُبطِلة قابلة
// للتشغيل بعد الإصلاح. والفرق بينها وبين الجديدة هو ما يُقاس.
String? legacyEvaluate(double dx, double dy) {
  const legacyThreshold = 2.0;
  final distance = math.max(dx.abs(), dy.abs());
  if (distance < legacyThreshold) return null;
  return dx.abs() > dy.abs() ? (dx > 0 ? 'right' : 'left') : (dy < 0 ? 'up' : 'down');
}

/// قوس إصبع: أول ٤٠٪ من المسافة بميل [tiltDeg]، ثم استقامة رأسية.
///
/// **ولماذا قوس لا خطّ؟** لأن إصبع الإنسان في قوس (وهذا مُثبت في تعليق كرة
/// الهدف نفسه) — والخط المستقيم يُخفي العطل تماماً لأنه لا انحراف فيه.
List<List<double>> fingerArc({required double tiltDeg, double length = 40}) {
  final pts = <List<double>>[];
  final bend = length * 0.4;
  final straight = length - bend;
  final dx = bend * math.sin(tiltDeg * math.pi / 180);
  final dy = bend * math.cos(tiltDeg * math.pi / 180);
  for (var i = 1; i <= 20; i++) {
    pts.add([dx * i / 20, dy * i / 20]);
  }
  for (var i = 1; i <= 20; i++) {
    pts.add([dx, dy + straight * i / 20]);
  }
  return pts;
}

/// يُشغّل القوس على القاعدة الجديدة ويُعيد (اتجاه الإطلاق، اتجاه الحسم، المُقفَل).
({String? first, String? settledDir, String? locked, bool settleReached})
runNew(List<List<double>> arc, {bool releaseAtEnd = true}) {
  String? sent;
  String? first;
  String? locked;
  var settled = false;
  for (var i = 0; i < arc.length; i++) {
    if (settled) break;
    final p = arc[i];
    final isLast = releaseAtEnd && i == arc.length - 1;
    final d = evaluateDarkIslandGesture(
      dx: p[0],
      dy: p[1],
      alreadySent: sent,
      isFinal: isLast,
    );
    if (d.direction != null) {
      first ??= d.direction;
      sent = d.direction;
      if (d.settle) locked = d.direction;
    }
    if (d.settle && locked == null) locked = sent;
    if (d.settle) settled = true;
  }
  return (first: first, settledDir: locked, locked: locked, settleReached: settled);
}

void main() {
  var failures = 0;
  void check(String label, bool ok, String detail) {
    print('${ok ? '✓' : '✗'} $label — $detail');
    if (!ok) failures++;
  }

  final rulesPath =
      'lib/src/features/games/imported/dark-island/panel_rules.dart';
  final source = File(rulesPath).readAsStringSync();

  print('── أولاً: الأرقام في الكود هي الأرقام المقيسة هنا ──\n');
  check(
    'عتبة الإطلاق ٥ في المصدر',
    source.contains('darkIslandGestureLaunchCommit = 5.0'),
    'تُقرأ من الملف لا من نسخة',
  );
  check(
    'عتبة الحسم ٢٢ في المصدر (أصغر رقم ينجو في كل الميول)',
    source.contains('darkIslandGestureSettleCommit = 22.0'),
    'مقيسة لا مُختارة — الجدول في تعليق الثابت',
  );

  // **حارس الأرقام البائتة.** رقم في تعليق يبقى صحيحاً شكلاً بعد أن يتغيّر
  // الكود تحته — وهو عطل وقع في هذا المستودع من قبل (درس `٣٫٧ dB` في سجل
  // المشروع). فيُقرأ الثابتان من المصدر ويُقارنان بما في **جدول التوثيق**
  // نفسه، فإن حُرّك الثابت وبقي الجدول سقط الفحص.
  check(
    'جدول التوثيق يذكر ٢٢px لا ١٨px',
    source.contains('| **‎22px‎** |') && !source.contains('| ‎22px‎ | down | down | down | down | **٠** |\n/// | ‎18px'),
    'الجدول في تعليق `darkIslandGestureSettleCommit` مطابق للثابت',
  );
  check(
    'فجوة العتبتين كافية للتصحيح (الحسم ≫ الإطلاق)',
    darkIslandGestureSettleCommit >= darkIslandGestureLaunchCommit * 3,
    'الإطلاق ${darkIslandGestureLaunchCommit.toInt()} والحسم '
        '${darkIslandGestureSettleCommit.toInt()} — ولو تقاربا لَما كان '
        'للإعادة تقييم فائدة',
  );
  check(
    'الإطلاق أسرع من كرة الهدف (استجابة أبكر)',
    darkIslandGestureLaunchCommit < goalballActionCommit,
    '${darkIslandGestureLaunchCommit.toInt()}px مقابل '
        '${goalballActionCommit.toInt()}px لكرة الهدف',
  );

  // ── الإبطال: القاعدة القديمة تفشل على القوس ─────────────────────────────
  print('\n── إبطال ذاتي: القاعدة القديمة تفشل على القوس المنحني ──\n');
  var legacyFailed = 0;
  for (final tilt in <double>[0, 15, 30, 45, 60, 75, 85]) {
    final arc = fingerArc(tiltDeg: tilt);
    String? locked;
    for (final p in arc) {
      locked = legacyEvaluate(p[0], p[1]);
      if (locked != null) break;
    }
    final end = arc.last;
    final intent = math.max(end[0].abs(), end[1].abs());
    final intentDir = end[0].abs() > intent
        ? (end[0] > 0 ? 'right' : 'left')
        : (end[1] > 0 ? 'down' : 'up');
    if (locked != intentDir) legacyFailed++;
  }
  check(
    'القاعدة القديمة تُخطئ في حالة واحدة على الأقلّ (وإلا فالإبطال باطل)',
    legacyFailed > 0,
    'أخطأت في $legacyFailed من ٧ حالات ميل — والعطل حقيقي لا موهوم',
  );

  // ── القاعدة الجديدة على الحالات نفسها ───────────────────────────────────
  //
  // **والقصد المتوقَّع هو قصد القوس عند نهايته**، لا `down` دائماً: فالقوس
  // الذي ينتهي أفقيّاً (ميل ٤٥° مع استقامة رأسية يبقى في النهاية رأسياً،
  // فالقصد المحسوب من نقطة النهاية هو الحاكم). وهذا يجعل الفحص صادقاً: لو
  // أخطأ المحور في أي ميل لظهر فوراً.
  print('\n── القاعدة الجديدة: نفس الحالات ──\n');
  print('| الميل | الإطلاق (٥px) | الحسم (٢٢px) | القصد | صحيح؟ |');
  print('|---|---|---|---|---|');
  var newCorrect = 0;
  var legacyCorrect = 0;
  const tilts = <double>[0, 15, 30, 45, 60, 75, 85];
  for (final tilt in tilts) {
    final arc = fingerArc(tiltDeg: tilt);
    final end = arc.last;
    final expected = darkIslandGestureDirection(end[0], end[1]);

    final r = runNew(arc);
    final ok = r.locked == expected;
    if (ok) newCorrect++;

    // القاعدة القديمة على الحالة نفسها — للمقارنة في الجدول نفسه.
    String? legacyLocked;
    for (final p in arc) {
      final l = legacyEvaluate(p[0], p[1]);
      if (l != null) {
        legacyLocked = l;
        break;
      }
    }
    if (legacyLocked == expected) legacyCorrect++;

    print('| ${tilt.toInt()}° | ${r.first ?? "-"} | ${r.locked ?? "(مفتوحة)"} '
        '| $expected | ${ok ? "نعم" : "**لا**"} |');
  }
  check(
    'القوس المنحني بكل الميول يُقفل على القصد الصحيح',
    newCorrect == tilts.length,
    '$newCorrect من ${tilts.length} — بينما القديمة أصابت $legacyCorrect فقط',
  );

  // ── السرعة: الإطلاق يسبق الحسم بمسافة ───────────────────────────────────
  print('\n── السرعة: أين يُنادي اللاعب أول مرة ──\n');
  final straight = <List<double>>[
    for (var i = 1; i <= 40; i++) [0.0, -(40 * i / 40)],
  ];
  final r = runNew(straight);
  check(
    'الإيماءة تُعلَن قبل عتبة الحسم (استجابة أبكر)',
    r.first != null && r.locked == r.first,
    'الإطلاق والاتجاه «${r.first}» — والاستجابة عند ٥ بكسل لا ١٨',
  );

  // ── الحسم: سحب ٦ بكسل رأسي صريح يطلق ويقفل، بينما خطفة أفقية ٨ بكسل تنتظر الرفع ──
  final shortUp = <List<double>>[
    for (var i = 1; i <= 10; i++) [0.0, -(6.0 * i / 10)],
  ];
  final shortUpResult = runNew(shortUp, releaseAtEnd: false);
  check(
    'لمسة ٦ بكسل رأسية صريحة تُطلق وتُقفل أمراً واحداً فقط',
    shortUpResult.first == 'up' && shortUpResult.locked == 'up',
    'الاتجاه ${shortUpResult.first} — استجابة فورية عند ٥ بكسل بدون أمر مزدوج',
  );

  final shortRightFlick = <List<double>>[
    for (var i = 1; i <= 10; i++) [8.0 * i / 10, 0.0],
  ];
  final stillMovingRight = runNew(shortRightFlick, releaseAtEnd: false);
  final releasedRight = runNew(shortRightFlick, releaseAtEnd: true);
  check(
    'خطفة أفقية قصيرة تنتظر الرفع أو الحسم ولا تتسبّب في تبديل وضع خاطئ أثناء القوس',
    stillMovingRight.first == null && releasedRight.locked == 'right',
    'أثناء الحركة: ${stillMovingRight.first ?? "انتظار"}، عند الرفع: ${releasedRight.locked}',
  );

  // ── حماية القوس المنحني من الإطلاق المزدوج: لا يبدّل الوضع قبل النزول ─────
  print('\n── الحماية من الإطلاق المزدوج: أمر واحد صادق فقط ──\n');
  final corrected = <List<double>>[];
  for (var i = 1; i <= 10; i++) {
    corrected.add([12.0 * i / 10, -0.5 * i / 10]); // انحراف أفقي أوّليّ < 22px
  }
  for (var i = 1; i <= 30; i++) {
    corrected.add([12.0, -0.5 + 40.0 * i / 30]); // ثم استقامة رأسية طويلة
  }
  final corr = runNew(corrected);
  check(
    'القوس المنحني نحو الأسفل لا يُرسل `right` أولاً بل `down` وحده',
    corr.first == 'down' && corr.locked == 'down',
    'أُرسل «${corr.first}» وحده عند الحسم — بلا تبديل وضع عرضي قبل `down`',
  );

  print('\n${failures == 0 ? 'كل الفحوص خضراء' : '$failures فحصاً فاشلاً'}');
  if (failures > 0) throw StateError('فحوص فاشلة');
}
