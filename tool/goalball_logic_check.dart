// ignore_for_file: avoid_print
//
// أداة تحقق مستقلة من منطق إيماءات كرة الهدف.
//
// **لماذا ملف مستقل؟** `flutter test` لا يستطيع الإقلاع في بيئة البناء الحالية
// (`WebSocketException` عند تشغيل `flutter_tester`)، واختبارات الودجة تحتاج
// محرك Flutter كاملاً. لكن قرار الإيماءة نفسه **منطق خالص بلا ودجة**، فيمكن
// تشغيله بـ`dart run` مباشرة:
//
//   dart run tool/goalball_logic_check.dart
//
// **وهذا الملف يستورد المنطق الحقيقي** من
// `lib/src/features/games/domain/goalball_gesture_logic.dart` — لا ينسخه.
// كان ينسخه، والنسختان المكتوبتان يدوياً تتباعدان حتماً: تُعدَّل الودجة وتبقى
// المرآة تحرس عقداً ميتاً فتبدو التغطية قائمة وهي وهم. ولهذا يجب أن يبقى ملف
// المنطق **بلا `package:flutter`** وإلا فشل الاستيراد هنا (وهو فشل صاخب مقصود).
//
// **العقد الحالي: ثلاث عتبات، والتفريق بين الرمية والصدّ مقصود.**
//  - `goalballPrepCommit = 1.0`    ← التحضير فوري (بلا أثر، قابل للتكرار).
//  - `goalballActionCommit = 18.0` ← **الصدّ** (‎≈ 2.86 مم‎) — «أما الصد يبقى
//    كما هو». **لا عتبة أصغر عند الإفراج**: جُرِّبت ‎9‎ بكسل فكانت في مدى
//    اهتزاز الإصبع، فتُنتج رمية وسط عرضية لمن أراد التحضير فقط.
//  - `goalballThrowCommit = 120.0` ← **الرمية الحرّة** (‎≈ 19.05 مم‎) — بقرار
//    المالك: «غيرتها حتى تسحب إلى نهاية الشاشة، حينها يمكنك الرمي»، لأن
//    الرميات كانت تُقرأ وسطاً. والرمية الحرّة = لا توقّع (لا رمية في الهواء
//    أو الكرة بيد اللاعب).
// و**لا إجراء على أي محور قبل عتبته**، والتوقّع يحسم التباس المحور.
import 'dart:io';
import 'dart:math' as math;

import 'package:gameplanet/src/features/games/domain/goalball_gesture_logic.dart';

int failures = 0;
void check(String name, bool ok, {String? detail}) {
  if (!ok) {
    failures++;
    print('FAIL: $name${detail == null ? '' : '  → $detail'}');
  } else {
    print('ok  : $name');
  }
}

/// يقرّر كما تفعل الودجة: يُمرّر الإزاحة إلى المنطق الحقيقي ويعيد قراره.
///
/// [expectationLive] يُمرَّر كما يمرّره المستدعي في الودجة، فالافتراضي `true`
/// يعني «النافذة مفتوحة» — نفس سلوك ما قبل نافذة التوقّع، فتبقى كل الحالات
/// القديمة في هذا الملف تحرس ما كانت تحرسه بلا تعديل.
GoalballGestureDecision decide(
  double dx,
  double dy, {
  bool startedOnButton = false,
  String? expected,
  bool Function(String)? onPrepare,
  bool preparedHorizontal = false,
  bool isRelease = false,
  bool expectationLive = true,
}) {
  return evaluateGoalballGesture(
    dx,
    dy,
    startedOnButton: startedOnButton,
    expected: expected,
    expectationLive: expectationLive,
    preparedHorizontal: preparedHorizontal,
    isRelease: isRelease,
    onPrepare: onPrepare ?? (_) => false,
  );
}

/// **يحاكي حلقة الودجة على مسار إصبع**، لا إزاحة واحدة.
///
/// هذا هو الفرق الذي أخفى العطل: الاختبارات كانت تُدخل إيماءة واحدة، والودجة
/// تُقيّم عند **كل** حدث حركة وتقفل الإيماءة عند أول إجراء. فمسارٌ أوله جانبي
/// كان يُسقط كل ما بعده بلا أن يظهر في أي حالة مفردة.
///
/// يعيد الإجراء الذي أُرسل فعلاً، ومعه موضع المحصّلة عنده، و**رقم الخطوة** —
/// ورقم الخطوة هو ما يميّز «أُرسل أثناء الحركة» من «أُرسل عند الرفع»، وهو فرق
/// جوهري لا يظهر في القيمة وحدها.
({String? sent, double atX, double atY, int step}) runTrajectory(
  List<List<double>> path, {
  String? expected,
  bool Function(String)? onPrepare,
}) {
  var handled = false;
  var preparedHorizontal = false;
  for (var i = 0; i < path.length; i++) {
    if (handled) break;
    final decision = evaluateGoalballGesture(
      path[i][0],
      path[i][1],
      startedOnButton: false,
      expected: expected,
      preparedHorizontal: preparedHorizontal,
      onPrepare: onPrepare ?? (_) => false,
    );
    if (decision.prepare != null) preparedHorizontal = true;
    if (decision.handled) handled = true;
    if (decision.action != null) {
      return (sent: decision.action, atX: path[i][0], atY: path[i][1], step: i);
    }
  }
  return (sent: null, atX: 0, atY: 0, step: -1);
}

/// **وإعادة تشغيل المسار نفسه مع تقييم الرفع في آخره** — كما تفعل الودجة تماماً
/// (`_finishPointer` يقيّم المحصّلة النهائية مع `isRelease: true`). بها نتحقق أن
/// القوس الذي أُسقط أثناء الحركة **يُصدَّق عند رفعه**.
({String? sent, double atX, double atY, int step}) runTrajectoryToRelease(
  List<List<double>> path, {
  String? expected,
}) {
  var handled = false;
  var preparedHorizontal = false;
  for (var i = 0; i < path.length; i++) {
    if (handled) break;
    final isLast = i == path.length - 1;
    final decision = evaluateGoalballGesture(
      path[i][0],
      path[i][1],
      startedOnButton: false,
      expected: expected,
      preparedHorizontal: preparedHorizontal,
      isRelease: isLast,
      onPrepare: (_) => false,
    );
    if (decision.prepare != null) preparedHorizontal = true;
    if (decision.handled) handled = true;
    if (decision.action != null) {
      return (sent: decision.action, atX: path[i][0], atY: path[i][1], step: i);
    }
  }
  return (sent: null, atX: 0, atY: 0, step: -1);
}

/// مسار قوس: اتجاه الإصبع اللحظي يبدأ بميل [startAngleDeg] عن الرأسي وينتهي
/// بميل [endAngleDeg] (‎0‎ = رأسي صراحةً، و‎90‎ = جانبي صراحةً). **المحصّلة
/// تراكم لا خط مستقيم** — وهذا جوهر العطل.
///
/// `startAngleDeg == endAngleDeg` يعطي مساراً **مستقيماً**، وهو ما يلزم لتمثيل
/// إيماءة جانبية حقيقية: قوسٌ يستقيم كلما تقدم تقترب محصّلته النهائية من الرأسي
/// حتى لو بدأ بميل ‎88°‎، فلا يصلح شاهداً على «جانبية واضحة».
List<List<double>> arcedSwipe({
  required double lengthPx,
  required double startAngleDeg,
  double endAngleDeg = 0,
  double step = 1.0,
}) {
  final path = <List<double>>[];
  var x = 0.0;
  var y = 0.0;
  var travelled = 0.0;
  while (travelled < lengthPx) {
    final progress = (travelled / lengthPx).clamp(0.0, 1.0);
    final angleDeg =
        startAngleDeg + (endAngleDeg - startAngleDeg) * progress;
    final angle = angleDeg * math.pi / 180;
    x += math.sin(angle) * step;
    y += math.cos(angle) * step;
    travelled += step;
    path.add([x, y]);
  }
  return path;
}

void main() {
  print('── العتبات: معايرة بالبكسل تعني مسافة فيزيائية واحدة ──');

  check(
    'actionCommit = 18 logical px ≈ 2.86mm',
    goalballActionCommit == 18.0 && (goalballActionCommitMillimetres - 2.86).abs() < 0.01,
    detail: '${goalballActionCommitMillimetres}mm',
  );
  check('prepCommit is 1px (instant prepare)', goalballPrepCommit == 1.0);
  check(
    'logical px per mm is 160/25.4',
    (goalballLogicalPxPerMillimetre - 160 / 25.4).abs() < 1e-9,
    detail: '$goalballLogicalPxPerMillimetre',
  );
  check(
    'expectedFloor أصغر من عتبة الإلتزام (وإلا لما نفع التوقّع)',
    goalballExpectedFloor < goalballActionCommit,
    detail: '$goalballExpectedFloor < $goalballActionCommit',
  );

  print('');
  print('── نفس الإيماءة الفيزيائية على شاشات مختلفة الكثافة ──');
  print('(البكسل المنطقي = ‎1/160‎ بوصة، فالعتبة مسافة ثابتة لا عدّاد)');

  // إيماءة إصبعها ‎20.0‎ مم على الزجاج: نفس الحركة الفيزيائية على كل جهاز.
  //
  // **ولماذا ‎20‎ لا ‎3؟** لأن ‎3.0mm‎ = ‎18.9‎ بكسل منطقي — وهي فوق عتبة
  // **الصدّ** (‎18px‎) ودون عتبة **الرمية الحرّة** (‎120px‎ ≈ ‎19.05mm‎). وهذا
  // المقطع بلا توقّع ⇒ رمية حرّة ⇒ فـ‎3mm‎ لم تعد تُنتج إجراءً بعد أن فُصلت
  // العتبتان. والمسافة رُفعت إلى ‎20mm‎ (≈ ‎126px‎) ليقيس المقطع ما جاء له:
  // **ثبات الوحدة الفيزيائية** عبر الكثافات، لا قيمة العتبة نفسها.
  final fingerTravelLogicalPx = 20.0 * goalballLogicalPxPerMillimetre; // ≈ 126
  for (final dpr in <double>[1.0, 1.5, 2.0, 2.625, 3.0, 3.5]) {
    final physical = fingerTravelLogicalPx * dpr;
    final decision = decide(fingerTravelLogicalPx, 0, onPrepare: (_) => false);
    check(
      '‎20.0mm‎ تُنتج نفس القرار عند كثافة $dpr (${physical.toStringAsFixed(1)} بكسل فيزيائي)',
      decision.action == 'right',
      detail: 'action=${decision.action}',
    );
  }

  // المعايرة **الخاطئة** الشائعة: ضرب العتبة في كثافة الجهاز. عندها تصير
  // ‎2.86 مم‎ مساوية ‎1.6‎ بكسل منطقي على ‎dpr=3.5‎ — أي تحت عتبة الاهتزاز نفسها،
  // فيرمي اللاعب بلا قصد على الشاشات الحديثة وحدها.
  final naiveLogical = (goalballActionCommitMillimetres * 3.5) / goalballLogicalPxPerMillimetre;
  check(
    'المعايرة الخاطئة (مم × كثافة) تُنزل العتبة تحت الاهتزاز على ‎dpr=3.5‎',
    naiveLogical < goalballPrepCommit * 2,
    detail: '‎${naiveLogical.toStringAsFixed(2)}‎ بكسل منطقي',
  );

  print('');
  print('── العقد: عتبتان — رمية حرّة (بلا توقّع) وصدّ (بتوقّع) ──');

  // **الرمية الحرّة:** عتبتها `goalballThrowCommit` (‎120px‎) بقرار المالك:
  // «غيرتها حتى تسحب إلى نهاية الشاشة، حينها يمكنك الرمي».
  var d = decide(0, goalballThrowCommit, onPrepare: (_) => false);
  check('الرمية الحرّة: ‎120px‎ لأسفل تُنتج إجراءً', d.action == 'down',
      detail: 'action=${d.action}');

  d = decide(0, -goalballThrowCommit, onPrepare: (_) => false);
  check('الرمية الحرّة: ‎120px‎ لأعلى تُنتج إجراءً', d.action == 'up',
      detail: 'action=${d.action}');

  d = decide(0, goalballThrowCommit - 0.1, onPrepare: (_) => false);
  check('الرمية الحرّة: ‎119.9px‎ لا تُنتج إجراءً أثناء الحركة', d.action == null,
      detail: 'action=${d.action}');

  // **والصدّ يبقى كما هو:** عتبته `goalballActionCommit` (‎18px‎).
  d = decide(0, goalballActionCommit, expected: 'down', onPrepare: (_) => false);
  check('الصدّ: ‎18px‎ مع توقّع تُنتج إجراءً', d.action == 'down',
      detail: 'action=${d.action}');

  d = decide(0, goalballActionCommit - 0.1, expected: 'down',
      onPrepare: (_) => false);
  check('الصدّ: ‎17.9px‎ لا تُنتج إجراءً', d.action == null,
      detail: 'action=${d.action}');

  // **ونفس العتبة عند الإفراج** — لا تخفيض لها عند رفع الإصبع.
  d = decide(0, goalballThrowCommit - 0.1, onPrepare: (_) => false,
      isRelease: true);
  check('الرمية الحرّة: ‎119.9px‎ لا تُنتج إجراءً عند الإفراج أيضاً',
      d.action == null, detail: 'action=${d.action}');

  d = decide(0, goalballThrowCommit + 0.2, onPrepare: (_) => false,
      isRelease: true);
  check('الرمية الحرّة: ‎120.2px‎ تُنتج إجراءً عند الإفراج (خطفة سريعة)',
      d.action == 'down', detail: 'action=${d.action}');

  d = decide(0.4, 0.4, onPrepare: (_) => false);
  check('sub-pixel jitter is ignored', d.action == null);

  print('');
  print('── العطل: الأفقي كان يُنتج إجراءً عند 1px ──');
  print('«أنزل إصبعي لأسفل لصدّ كرة موجّهة للأسفل فلا تُصدّ»');

  // **قلب العطل.** انحراف جانبي صغير في بداية سحب رأسي: كان يُرسل صدّاً أفقياً
  // فوراً ويُقفل الإيماءة، فلا يصل الرأسي المقصود أبداً.
  for (final drift in <double>[1, 2, 3, 5, 8, 12, 17]) {
    d = decide(-drift, 0, onPrepare: (_) => false);
    check('انحراف أفقي ${drift}pt لا يُرسل شيئاً', d.action == null,
        detail: 'action=${d.action}');
  }

  // وحدّ الفحص نفسه: عند عتبة الرمية الحرّة يصير إجراءً. لو لم يكن كذلك لكانت
  // الحلقة أعلاه تمرّ لأي سبب، لا لأن العتبة تعمل.
  //
  // **وتنبيه على قوّة هذا المقطع:** صار الحارس هنا **العتبة** (‎120px‎) لا
  // التماثل بين المحورين — فانحراف ‎1pt‎ لا يُرسل لأن الرمية الحرّة تحتاج
  // ‎120px‎ أصلاً. وأما عطل «الأفقي يُرسل عند ‎1px‎» فحرّاسه الباقية:
  // `test/goalball_gesture_layer_test.dart` (الانحراف ‎1pt‎ في صدّ بتوقّع)
  // والطفرة ‎8‎ في `tool/falsify_goalball_gesture.py` (بوابة المحور).
  d = decide(-goalballThrowCommit, 0, onPrepare: (_) => false);
  check('و ‎120pt‎ أفقياً تصير إجراءً (سند أن الحلقة أعلاه ليست فارغة)',
      d.action == 'left', detail: 'action=${d.action}');

  // أما السحب الرأسي الكامل المقصود: يصل رغم الانحراف الجانبي في أوله.
  d = decide(-3, 20, expected: 'down', onPrepare: (_) => false);
  check('سحب لأسفل 20pt مع انحراف 3pt يصل كـ down (صدّ بتوقّع)',
      d.action == 'down', detail: 'action=${d.action}');

  print('');
  print('── التوقّع يحسم التباس المحور ──');
  print('«أنا اللاعب الثاني وأنتقل لليسار ثم أرفع إصبعي قليلاً نحو اتجاه معيّن»');

  // صدّ رمية **وسط** من اللاعب الأول: التوقّع ‎left‎. اللاعب ينزلق لليسار
  // انزلاقاً غالباً ثم يرتفع إصبعه **قليلاً** عند الرفع ⇒ القصد أفقي.
  //
  // **والأرقام صُحّحت (٢٠٢٦-٠٩-٢٣).** كانت الحالة ‎(-12, -15)‎ ونصّها يقول
  // «يرتفع إصبعيه قليلاً» — وهي لا تقول ذلك: ‎15 > 12‎ فالمكوّن **الرأسي هو
  // الأكبر**. فكانت الحالة تحرس سلوكاً يناقض وصفها، وهو السلوك الذي شكا منه
  // اللاعب («أريد الأعلى فتُسدَّد إلى الوسط»). فصارت ‎(-25, -8)‎: انزلاق أفقي
  // غالب وانحراف رأسي صغير — وهذا هو الوصف حرفياً.
  d = decide(-25, -8, expected: 'left', onPrepare: (_) => false, isRelease: true);
  check('التوقّع left يحسم انزلاقاً أفقياً غالباً ‎(-25, -8)‎ إلى left',
      d.action == 'left', detail: 'action=${d.action}');

  // وبلا توقّع: المحور الغالب وحده — وهو أفقي هنا أيضاً فيبقى left.
  // (‎-125,-40‎ لا ‎-25,-8‎: النسبة نفسها ‎3.125×‎، والمسافة فوق عتبة الرمية.)
  d = decide(-125, -40, onPrepare: (_) => false, isRelease: true);
  check('بلا توقّع يبقى المحور الغالب هو الحاكم (‎left‎)',
      d.action == 'left', detail: 'action=${d.action}');

  // **ودور التوقّع الباقي: حسم التعادل بالضبط** (‎|dx| == |dy|‎). لأن شرطه
  // `across <= along` — أي «محور التوقّع أقوى أو مساوٍ» — فلا يغلب محوراً
  // أقوى منه أبداً، ويثبت عند التساوي وحده.
  //
  // والملاحظة الدقيقة: التعادل **بلا توقّع** يمضي للأفقي (لأن الفرع الرأسي
  // يشترط `dy.abs() > dx.abs()` بصرامة، والمساواة تسقط إلى الأفقي). فالتوقّع
  // هو ما يقلبه رأسياً عند التساوي — وهذه هي قيمته الباقية مقيسةً.
  d = decide(-20, 20, expected: 'down', onPrepare: (_) => false, isRelease: true);
  check('تعادل تام ‎(-20, 20)‎ يُحسم للتوقّع (‎down‎)',
      d.action == 'down', detail: 'action=${d.action}');
  d = decide(-85, 85, onPrepare: (_) => false, isRelease: true);
  check('ونفس التعادل بلا توقّع يمضي للأفقي (‎left‎) — فالتوقّع هو ما يقلبه',
      d.action == 'left', detail: 'action=${d.action}');

  // صدّ كرة موجّهة **للأسفل** مع انحراف جانبي: التوقّع down.
  d = decide(-8, 18, expected: 'down', onPrepare: (_) => false);
  check('التوقّع down يحسم إيماءة قُطرية لأسفل إلى down',
      d.action == 'down', detail: 'action=${d.action}');

  d = decide(10, 20, expected: 'down', onPrepare: (_) => false);
  check('التوقّع down يغلب انحرافاً جانبياً أصغر منه',
      d.action == 'down', detail: 'action=${d.action}');

  print('');
  print('── والتوقّع لا يُفرض: التحدّي باقٍ ──');
  print('(تُقاس عند **الرفع** — فالمخالفة لا تُحسم أثناء الحركة، والقيمة لا تتغيّر)');

  // إيماءة جانبية واضحة عكس التوقّع: المكوّن على محور التوقّع سالب ⇒ لا حسم.
  d = decide(20, 4, expected: 'left', onPrepare: (_) => false, isRelease: true);
  check('إيماءة يمين واضحة تبقى right رغم توقّع left',
      d.action == 'right', detail: 'action=${d.action}');

  // مكوّن ضئيل على محور التوقّع (3pt < 9pt) ⇒ لا افتراض حسن نية.
  d = decide(-3, -25, expected: 'left', onPrepare: (_) => false, isRelease: true);
  check('مكوّن 3pt على محور التوقّع لا يكفي ⇒ up',
      d.action == 'up', detail: 'action=${d.action}');

  // مكوّن كافٍ لكن العمودي أضعاف المكوّن المتوقّع (‎20 > 10×1.5‎) ⇒ جانبية صراحةً.
  d = decide(20, 10, expected: 'down', onPrepare: (_) => false, isRelease: true);
  check('عمودي أضعاف المتوقّع ⇒ الإيماءة تُمرَّر كما هي (right)',
      d.action == 'right', detail: 'action=${d.action}');

  // **وحدّ التوقّع الجديد: ‎across == along‎ بالضبط.**
  //
  // كان الحدّ ‎across = along × 1.5‎ (فيفوز التوقّع على محور أقوى منه بـ1.4×).
  // وهو ما جعل مدافعاً يريد **الأعلى** يُقرأ له **وسط**. الآن التوقّع يحسم
  // التساوي ويسقط عند أول تجاوز.
  d = decide(18, 18, expected: 'down', onPrepare: (_) => false, isRelease: true);
  check('حدّ التوقّع ‎across == along‎ يُحسم للتوقّع (‎down‎)',
      d.action == 'down', detail: 'action=${d.action}');

  d = decide(20, 18, expected: 'down', onPrepare: (_) => false, isRelease: true);
  check('وبتجاوز الحدّ ‎across = 20 > along = 18‎ يسقط التوقّع (‎right‎)',
      d.action == 'right', detail: 'action=${d.action}');

  print('');
  print('── نافذة التوقّع الزمنية: لا سلطة على ما قبل نافذة الصدّ ──');
  print('«أنا هو الذي أحضر إلى اليسار وأرمي إلى اليمين … وعندما أريد أن');
  print(' أرمي أنا أيضا للأعلى، في بعض الأحيان كأنني فقط أرفع إصبعي قليلا');
  print(' للأعلى وهو يرمي للوسط»');

  // **العطل المقيس:** التوقّع كان يُمنح سلطته على **طول الإيماءة كلها**.
  // فإيماءة يسارية صريحة (‎40°‎–‎45°‎ عن الرأسي بإزاحة ‎40pt‎) تُقرأ `up`،
  // وهما مكوّنان يعطيان `along ≥ 9` على محور التوقّع مع عمودي صغير ⇒ حسم للتوقّع.
  //
  // ‎40°‎: ‎dx = -25.7‎ و‎dy = -30.6‎ ← المحور الغالب `up`، والتوقّع `up` يوافقه.
  // ‎45°‎: ‎dx = -28.3‎ و‎dy = -28.3‎ ← تعادل، و`dy.abs() > dx.abs()` كاذب
  //        فيُحسم `right‎…` لا: `dy = -28.3` و`dx = -28.3` ⇒ لا غالب ⇒ `left`.
  final sweep = <double>[30, 40, 45, 50, 60];
  for (final angle in sweep) {
    final rad = angle * math.pi / 180;
    final dx = -40 * math.sin(rad);
    final dy = -40 * math.cos(rad);
    final without = resolveGoalballDirection(dx, dy);
    final unlimited = resolveGoalballDirection(dx, dy, expected: 'up');
    final windowed = resolveGoalballDirection(
      dx,
      dy,
      expected: 'up',
      expectationLive: false,
    );
    print(
      '  ${angle.toStringAsFixed(0).padLeft(2)}°  '
      'بلا توقّع ${without.padRight(5)} | '
      'التوقّع=up بسلطة دائمة ${unlimited.padRight(5)} | '
      'خارج النافذة ${windowed.padRight(5)}',
    );
  }

  // والقياس نفسه كحالات دائمة.
  //
  // **ولا تُعمَّم على ‎40°‎:** عند ‎40°‎ المحور الغالب `up` أصلاً
  // (‎dx=-25.7, dy=-30.6‎)، فالتوقّع يوافقه ولا يقلب شيئاً — وقياسي الأسبق
  // («‎40°‎→`up` وهي يجب أن تكون `left`») كان **خطأً**: `left` ليست القراءة
  // الطبيعية عند ‎40°‎ أصلاً. العطل الحقيقي يبدأ عند **‎45°‎** حيث يتعادل
  // المكوّنان ويحكمها المحور الغالب `left`، فيقلبها التوقّع إلى `up`.
  // فالحالات الدائمة تُكتب على ما قِيس فعلاً لا على ما ظُنّ.
  // ‎45°‎ تعادل تام ⇒ التوقّع يحسمه (وهذا ما بقي من دوره)، والنافذة تُبطله.
  {
    final rad = 45 * math.pi / 180;
    final dx = -40 * math.sin(rad);
    final dy = -40 * math.cos(rad);
    final unlimited = resolveGoalballDirection(dx, dy, expected: 'up');
    final windowed = resolveGoalballDirection(
      dx, dy, expected: 'up', expectationLive: false);
    final plain = resolveGoalballDirection(dx, dy);
    check(
      '‎45°‎ (تعادل تام): سلطة دائمة تقلبها (سند دور التوقّع الباقي)',
      unlimited != plain,
      detail: 'بلا توقّع=$plain · بسلطة دائمة=$unlimited',
    );
    check(
      '‎45°‎: خارج النافذة تصل كما قصدها اللاعب',
      windowed == plain,
      detail: 'خارج النافذة=$windowed · بلا توقّع=$plain',
    );
  }

  // **و‎50°‎: التوقّع لم يعد يقلبها أصلاً.** المحور الجانبي فيها أقوى
  // (‎30.6‎ مقابل ‎25.7‎)، فشرط التوقّع الجديد (`across <= along`) لا ينطبق.
  //
  // **وهذا هو الإصلاح نفسه مقيساً:** كان الحدّ القديم ‎1.5×‎ فيسمح للتوقّع
  // بغلب محور أقوى منه (‎30.6 ≤ 38.6‎)، فتصل إيماءة جانبية صريحة رأسيةً.
  // الآن يسقط التوقّع عند أول تجاوز، فلا حاجة إلى النافذة الزمنية هنا —
  // والنافذة تبقى طبقةً ثانية تحرس حالات التعادل (‎45°‎ أعلاه).
  {
    final rad = 50 * math.pi / 180;
    final dx = -40 * math.sin(rad);
    final dy = -40 * math.cos(rad);
    final unlimited = resolveGoalballDirection(dx, dy, expected: 'up');
    final plain = resolveGoalballDirection(dx, dy);
    check(
      '‎50°‎: المحور الجانبي أقوى ⇒ التوقّع لا يقلبها (إصلاح ٢٠٢٦-٠٩-٢٣)',
      unlimited == plain,
      detail: 'بلا توقّع=$plain · بسلطة دائمة=$unlimited',
    );
  }

  // و‎40°‎ تُثبَّت كحالة **حدّية** لا كعطل: لا توقّع ولا نافذة يغيّرانها، لأن
  // المحور الغالب يحكمها أصلاً — ووجودها يمنع «توسيع» الإصلاح إلى ما لم يُقَس.
  check(
    '‎40°‎: لا توقّع ولا نافذة يغيّرانها (المحور الغالب يحكمها أصلاً)',
    resolveGoalballDirection(-25.7, -30.6) ==
            resolveGoalballDirection(-25.7, -30.6, expected: 'up') &&
        resolveGoalballDirection(-25.7, -30.6, expected: 'up',
                expectationLive: false) ==
            resolveGoalballDirection(-25.7, -30.6),
    detail: resolveGoalballDirection(-25.7, -30.6),
  );

  // **وداخل النافذة لا يتغيّر شيء** — السلطة المقيَّدة لا تُلغي التوقّع، لأن
  // النافذة هي اللحظة التي جاء التوقّع لأجلها (فيها يقبل الخادم الصدّ).
  d = decide(-8, 18, expected: 'down', onPrepare: (_) => false, expectationLive: true);
  check('داخل النافذة: التوقّع down يحسم كما كان',
      d.action == 'down', detail: 'action=${d.action}');
  d = decide(-18, -18, expected: 'left', onPrepare: (_) => false,
      expectationLive: true, isRelease: true);
  check('داخل النافذة: التوقّع left يحسم التعادل القُطري كما كان',
      d.action == 'left', detail: 'action=${d.action}');

  // **وحدّ النافذة نفسه** — الحدّ دالة خالصة، فتُقاس قيمته لا تُوصف.
  // **والحدّ يُشتقّ من النسبة نفسها** كي لا يبقى رقماً بائتاً بعد أي تعديل
  // عليها: كان مكتوباً ‎750‎ (نصف 1500) وهو صحيح على 0.50، وصار الحدّ ‎900‎
  // (‎60%‎) بعد أن صارت النسبة 0.40. فرقم مكتوب هنا كان سيصير كذبة صامتة.
  final windowBoundaryMs = 1500 * (1 - goalballExpectedWindowRatio);
  check('قبل حدّ النافذة بجزء من المللي ثانية: التوقّع ليس حيّاً',
      !goalballExpectationIsLive(
          elapsedMs: windowBoundaryMs - 1, intervalMs: 1500));
  check('عند حدّ النافذة بالضبط: يُفتح التوقّع (‎>=‎ لا ‎>‎)',
      goalballExpectationIsLive(
          elapsedMs: windowBoundaryMs, intervalMs: 1500));
  check('بعد حدّ النافذة: التوقّع حيّ',
      goalballExpectationIsLive(elapsedMs: 1200, intervalMs: 1500));
  check('المدة المجهولة تمنح التوقّع سلطته (عطل بيانات لا دليل)',
      goalballExpectationIsLive(elapsedMs: 10, intervalMs: 0));
  check('نسبة الفتح مطابقة لنافذة صدّ الخادم (‎0.40‎)',
      goalballExpectedWindowRatio == 0.40,
      detail: '$goalballExpectedWindowRatio');

  print('');
  print('── التحضير ──');

  var prepCalls = 0;
  // **رمية وسط = رمية حرّة ⇒ العتبة `goalballThrowCommit`.** وكانت ‎40pt‎
  // تكفي حين كانت العتبة واحدة؛ وصارت تُقاس من العتبة نفسها فلا تَبلى.
  d = decide(goalballThrowCommit + 10, -2,
      onPrepare: (s) { prepCalls++; return true; });
  check('إيماءة فوق عتبة الرمية أفقياً: تحضير + وسط بإيماءة واحدة',
      prepCalls == 1 && d.action == 'right', detail: 'prep=$prepCalls action=${d.action}');

  // التحضير لا يُعرض مرتين في اللمسة الواحدة.
  prepCalls = 0;
  decide(4, 0, onPrepare: (s) { prepCalls++; return true; });
  decide(10, 0, preparedHorizontal: true, onPrepare: (s) { prepCalls++; return true; });
  check('التحضير لا يُعرض مرتين في اللمسة الواحدة', prepCalls == 1, detail: 'prepCalls=$prepCalls');

  // التحضير المستهلك دون إلتزام: يُعرض مرة، ولا يُرسل شيء في خطوته.
  //
  // **والعنوان القديم كان «يُقفل الإيماءة» — وهو غير صحيح مقيساً.** قِسْت
  // الحالتين على الكود: بعد تحضير **مستهلك** وبعد تحضير **مرفوض**، سحبٌ رأسي
  // ‎130px‎ يصل `down` في **كلتيهما** — أي لا قفل في أي منهما. وكان الفحصان
  // يعنونان سلوكين متعاكسين («يُقفل» و«لا يُقفل») ويقيسان الشيء نفسه.
  // والاسم صُحّح ليقول ما يُقاس: التحضير يُعرض مرة واحدة ولا يُرسل في خطوته.
  prepCalls = 0;
  d = decide(-12, 0, onPrepare: (s) { prepCalls++; return true; });
  check('تحضير مستهلك دون إلتزام: يُعرض مرة ولا يُرسل في خطوته',
      prepCalls == 1 && d.action == null, detail: 'prep=$prepCalls action=${d.action}');

  // ولا يمنع ما بعده: الإيماءة تكمل، والقياس خطوتان لا خطوة.
  //
  // **ولماذا خطوتان؟** لأن الخطوة الواحدة صارت فارغة الدلالة بعد فصل العتبة:
  // ‎12px‎ لا تبلغ عتبة الرمية الحرّة، فيمرّ «action == null» **لسبب المسافة
  // لا لسبب أن التحضير المرفوض لا يمنع**. والخطوة الثانية تقيس الدلالة نفسها.
  d = decide(-12, 0, onPrepare: (_) => false);
  check('تحضير مرفوض لا يُرسل في خطوته', d.action == null,
      detail: 'action=${d.action}');
  d = decide(-12, goalballThrowCommit + 10, onPrepare: (_) => false);
  check('وتكمل الإيماءة بعده: السحب الرأسي يصل down',
      d.action == 'down', detail: 'action=${d.action}');

  print('');
  print('── الأزرار ──');
  print('(والمسافة **فوق عتبة الرمية الحرّة** — وإلا مرّ الفحص لأن المسافة');
  print(' قصيرة لا لأن الزر يحمي، وهي دلالة فارغة. والاسم يقول: «مهما بلغت».)');

  d = decide(0, goalballThrowCommit + 10, startedOnButton: true,
      onPrepare: (_) => false);
  check('لمسة على زر لا ترمي', d.action == null, detail: 'action=${d.action}');

  d = decide(-(goalballThrowCommit + 10), 0, startedOnButton: true,
      onPrepare: (_) => false);
  check('لمسة على زر لا ترسل وسطاً', d.action == null,
      detail: 'action=${d.action}');

  prepCalls = 0;
  d = decide(-8, 0, startedOnButton: true, onPrepare: (s) { prepCalls++; return true; });
  check('لمسة على زر تحضّر (بلا أثر على النتيجة)', prepCalls == 1, detail: 'prep=$prepCalls');

  print('');
  print('── مسار الإصبع لا إزاحة واحدة: العطل الثاني من الجذر نفسه ──');
  print('«في بعض الأحيان لا تصد … يسمع إهتزاز ولا تصد في الأسفل»');

  // **قياس العطل قبل إصلاحه** (‎tool/goalball_arc_ratio_check.dart‎): قوس طوله ‎40‎pt
  // وميله الابتدائي عن الرأسي ‎75°‎ تعطي محصّلته عند **لحظة العبور** ‎(15.9, 9.9)‎
  // أي ‎58°‎ عن الرأسي ⇒ تُقرأ جانبية ⇒ يُرسل صدّ أفقي خاطئ **ويُقفل الإيماءة**،
  // ثم لا يُقيَّم النزول الذي جاء بعده أبداً. ومحصّلة **الرفع** ‎(23.1, 29.1)‎ أي
  // ‎38°‎ فقط ⇒ رأسية بلا لبس. فالحسم الفوري هو الخطأ لا الإيماءة.
  //
  // و«أحياناً» ليست صدفة: الوقوع يعتمد على ميل القوس وطوله معاً — مسار ‎70°‎
  // ينجو عند طول ‎40‎pt ويسقط عند ‎60‎pt.
  final arc40 = arcedSwipe(lengthPx: 40, startAngleDeg: 75);
  final crossing = runTrajectory(arc40, expected: 'down');
  check(
    'قوس ‎75°‎: **لا إجراء أثناء الحركة** — المحور ملتبس فيُنتظر (إصلاح ٢٠٢٦-٠٩-٢٣)',
    crossing.sent == null,
    detail: 'sent=${crossing.sent}',
  );
  check(
    'المحصّلة عند العبور وحدها تُقلب إلى غير down (وهو ما كان يُرسل قبل الإصلاح)',
    resolveGoalballDirection(15.9, 9.9, expected: 'down') != 'down',
    detail: resolveGoalballDirection(15.9, 9.9, expected: 'down'),
  );
  check(
    'والمحصّلة عند الرفع رأسية صراحةً — فالإيماءة كانت صحيحة',
    resolveGoalballDirection(23.1, 29.1, expected: 'down') == 'down',
  );

  // **الإصلاح:** كل قوس يقصد النزول يصل down — ولا واحد منها يُسقَط.
  // والفاشل يُجمَع في تفصيل الحالة الواحدة بدل طباعة `FAIL` لكل زاوية: سطر ساقط
  // واحد لكل حالة يجعل المقارنة المجموعية في `tool/falsify_goalball_gesture.py`
  // دقيقة، ويُبقي مخرجات الأداة مقروءة.
  final arcFailures = <String>[];
  for (final angle in <double>[0, 10, 20, 30, 40, 50, 60, 70, 75, 80, 85]) {
    final result = runTrajectoryToRelease(
      arcedSwipe(lengthPx: 40, startAngleDeg: angle),
      expected: 'down',
    );
    if (result.sent != 'down') {
      arcFailures.add('${angle.toStringAsFixed(0)}°→${result.sent}');
    }
  }
  check(
    'كل قوس يقصد النزول (‎0°–85°‎) يُصدَّق كـ down',
    arcFailures.isEmpty,
    detail: arcFailures.isEmpty ? null : arcFailures.join(' '),
  );

  // **ولم نُلغِ التحدّي:** إيماءة جانبية حقيقية تبقى جانبية عند رفعها.
  //
  // **ملاحظة على بناء الحالة:** قوسٌ **يستقيم** كلما تقدم لا يصلح لهذا الفحص،
  // لأن محصّلته النهائية تقترب من الرأسي حتى لو بدأ بميل ‎88°‎: قوس ‎88°‎ يعطي
  // عند الرفع ‎(25.1, 26.0)‎ أي ‎44°‎ عن الرأسي، فيُحسم للتوقّع **بحق** ضمن حدّ
  // ‎1.5×‎. فالحالة الصحيحة هنا سحب **مستقيم جانبي** (ميل ثابت ‎90°‎).
  final sideways = runTrajectoryToRelease(
    arcedSwipe(lengthPx: 40, startAngleDeg: 90, endAngleDeg: 90),
    expected: 'down',
  );
  check(
    'سحب جانبي مستقيم يبقى جانبياً عند الرفع — اللعبة لعبة',
    sideways.sent == 'right',
    detail: '${sideways.sent}',
  );

  // **ولا تأخير على الصدّ الصحيح:** حين تطابق المحصّلة التوقّع أثناء الحركة
  // يُرسل فوراً ولا ينتظر الرفع.
  var immediate = 0;
  for (final angle in <double>[0, 20, 40, 60]) {
    final path = arcedSwipe(lengthPx: 40, startAngleDeg: angle);
    var handled = false;
    var preparedHorizontal = false;
    for (var i = 0; i < path.length - 1; i++) {
      if (handled) break;
      final decision = decide(
        path[i][0],
        path[i][1],
        expected: 'down',
        preparedHorizontal: preparedHorizontal,
      );
      if (decision.prepare != null) preparedHorizontal = true;
      if (decision.handled) handled = true;
      if (decision.action != null) {
        immediate++;
        break;
      }
    }
  }
  check(
    'القوس المطابق للتوقّع يُرسَل **أثناء الحركة** لا عند الرفع',
    immediate == 4,
    detail: '$immediate/4',
  );

  print('');
  print('── حارس المخالفة: لا حسم في منتصف الإيماءة ──');

  check(
    'المخالفة تُكتشف بدالة صريحة (والتوقّع الغائب لا يُخالَف)',
    contradictsGoalballExpectation('down', 'right') &&
        !contradictsGoalballExpectation('down', 'down') &&
        !contradictsGoalballExpectation(null, 'right') &&
        !contradictsGoalballExpectation('', 'right'),
  );

  // إيماءة رأسية مخالفة أثناء الحركة: لا إرسال ولا قفل.
  d = decide(0, -25, expected: 'down', onPrepare: (_) => false);
  check(
    'إيماءة up مخالفة لتوقّع down: لا إرسال ولا قفل أثناء الحركة',
    d.action == null && !d.handled,
    detail: 'action=${d.action} handled=${d.handled}',
  );

  // وعند الرفع تُمرَّر كما هي — فالتحدّي باقٍ.
  d = decide(0, -25, expected: 'down', onPrepare: (_) => false, isRelease: true);
  check(
    'ونفسها عند الرفع تُمرَّر up (لا يُفرض التوقّع أبداً)',
    d.action == 'up' && d.handled,
    detail: 'action=${d.action}',
  );

  // والأفقي المخالف أثناء الحركة لا يُقفل الإيماءة — وهذا هو موضع العطل.
  //
  // **وملاحظة لازمة:** نسبتها ‎2.0×‎ أي **دون عتبة الإجراء الأفقي** (‎3.0×‎)،
  // فبوابة المحور تحجبها وحدها. أي أن هذه الحالة صارت تُنجح **لسببين**، فلا
  // تعزل حارس المخالفة. والحالتان بعدها بنسبة ‎8.0×‎ (فوق العتبة) لعزله.
  d = decide(-20, 10, expected: 'down', onPrepare: (_) => false);
  check(
    'أفقي مخالف لتوقّع down: لا يُرسل ولا يُقفل (الإيماءة تكمل)',
    d.action == null && !d.handled,
    detail: 'action=${d.action} handled=${d.handled}',
  );

  d = decide(-20, 10, expected: 'down', onPrepare: (_) => false, isRelease: true);
  check(
    'والمخالفة الجانبية عند الرفع تُمرَّر right/left',
    d.action == 'left',
    detail: 'action=${d.action}',
  );

  // **وعزل حارس المخالفة: نسبة ‎8.0×‎ فوق عتبة الأفقي ‎3.0×‎.**
  //
  // البوابة مفتوحة هنا، فلو نُزع `contradictsGoalballExpectation` وحده لأُرسل
  // `left` أثناء الحركة — وهي بعينها رمية الوسط على لاعب يصدّ رمية سفلية.
  // وهذا ما تكذّبه الطفرة ١ و٣ في `tool/falsify_goalball_gesture.py`.
  d = decide(-40, 5, expected: 'down', onPrepare: (_) => false);
  check(
    'أفقي مخالف بنسبة ‎8.0×‎ (فوق عتبة المحور): حارس المخالفة وحده يمنعه',
    d.action == null && !d.handled,
    detail: 'action=${d.action} handled=${d.handled}',
  );

  d = decide(-40, 5, expected: 'down', onPrepare: (_) => false, isRelease: true);
  check(
    'ونفسه عند الرفع يُمرَّر left (التحدّي باقٍ)',
    d.action == 'left',
    detail: 'action=${d.action}',
  );

  // **ولا مساس بالرمي:** بلا توقّع (اللاعب حامل الكرة) الحسم فوري كما كان.
  //
  // **والحالة كانت `(-25, 10)` فصارت `(-40, 5)` — والسبب مقيس لا تبرير.**
  // `(-25, 10)` نسبتها ‎2.5‎، وهي **داخل نطاق الالتباس** الذي جاءت عتبة
  // الإجراء الأفقي (‎3.0‎) لتحجبه: أشدّ قوس مقيس بلغ ‎2.48‎ عند العبور وهو
  // **يُقرأ `left` وقصدُه `up`**. فأبقاؤها «فورية» كان يُثبّت العطل لا يمنعه.
  // والقصد الأصلي للحالة («التوقّع الغائب لا يُدخل حارس المخالفة») محفوظ في
  // `(-40, 5)`: نسبتها ‎8.0‎ فمحسومة بلا لبس، فتُرسل أثناء الحركة — وهو ما
  // يُثبت أن غياب التوقّع لا يُنتج تأخيراً أصلاً.
  //
  // **ثم صارت `(-120, 15)`:** النسبة نفسها ‎8.0×‎ والزاوية نفسها، والمسافة
  // رُفعت فوق عتبة الرمية الحرّة (‎120px‎) — فالحالة رمية لا صدّ، ولو بقيت
  // ‎40pt‎ لما أُرسل شيء **لسبب العتبة** لا لسبب الحسم الفوري، فيسقط معنى
  // الفحص («غياب التوقّع لا يُنتج تأخيراً») ويمرّ لأجل خاطئ.
  d = decide(-120, 15, onPrepare: (_) => false);
  check(
    'بلا توقّع (رمية حرة) السحبة الصريحة فورية ولا تنتظر الرفع',
    d.action == 'left' && d.handled,
    detail: 'action=${d.action}',
  );

  // **والمحصّلة الملتبسة بلا توقّع تنتظر — وهذا هو الإصلاح لا العطل.**
  // كانت `(-25, 10)` تُرسل `left` فوراً وتقفل الإيماءة. وهي بعينها شكل بدء
  // قوس قصدُه رأسي (انحراف رأسي ‎10‎ على أفقي ‎25‎) — فيُسدَّد وسطاً على لاعب
  // أراد الأعلى. الآن لا تُرسل، وتُترك مفتوحة حتى تستقيم أو يُرفع الإصبع.
  // **والمسافة مرفوعة فوق عتبة الرمية الحرّة والنسبة محفوظة (‎2.5×‎).**
  // كانت ‎(-25, 10)‎ وطولها ‎26.9px‎ — دون العتبة الآن، فصار الفحص فارغ الدلالة:
  // يمرّ لأن المسافة قصيرة لا لأن البوابة تحجب. ودليل الفراغ مقيس في المكذِّب
  // (الطفرتان ‎8‎ و‎9‎ لم تُسقطا هذه الحالة). و‎(-120, 48)‎ = ‎129.2px‎ بنسبتها.
  d = decide(-120, 48, onPrepare: (_) => false);
  check(
    'محصّلة ملتبسة بلا توقّع (‎2.5×‎): لا إرسال ولا قفل أثناء الحركة',
    d.action == null && !d.handled,
    detail: 'action=${d.action} handled=${d.handled}',
  );

  // والنسبة نفسها ‎2.5×‎ مع مسافة فوق عتبة الرمية الحرّة ⇒ تُمرَّر عند الرفع.
  d = decide(-120, 48, onPrepare: (_) => false, isRelease: true);
  check(
    'ونفسها عند الرفع تُمرَّر left (لا تُبتلع إيماءة)',
    d.action == 'left',
    detail: 'action=${d.action}',
  );

  // **ولا مساس بالصدّ الأفقي الصحيح:** مطابق للتوقّع ⇒ فوري.
  d = decide(-25, 5, expected: 'left', onPrepare: (_) => false);
  check(
    'صدّ وسط صحيح (مطابق للتوقّع) يُرسل أثناء الحركة',
    d.action == 'left' && d.handled,
    detail: 'action=${d.action}',
  );

  // **ولمسة الزر لا تُفلت من الحارس:** تُفحص بعد حارس المخالفة لا قبله.
  d = decide(0, 40, startedOnButton: true, expected: 'down', onPrepare: (_) => false);
  check(
    'لمسة على زر مطابقة للتوقّع لا ترمي',
    d.action == null && d.handled,
    detail: 'action=${d.action}',
  );
  d = decide(
    0,
    40,
    startedOnButton: true,
    expected: 'down',
    onPrepare: (_) => false,
    isRelease: true,
  );
  check(
    'ولمسة على زر مخالفة عند الرفع لا ترمي أيضاً',
    d.action == null && d.handled,
    detail: 'action=${d.action}',
  );

  print('');
  print('── مسار الودجة نفسه: ثلاث حالات من الشاشة (تطابق اختبار الودجة) ──');
  print('(رقم الخطوة هو ما يميّز «أُرسل أثناء الحركة» من «أُرسل عند الرفع»)');

  // نفس الحالات الثلاث المكتوبة في `test/goalball_gesture_layer_test.dart`،
  // لكن بـ`dart run` الذي يعمل في هذه البيئة (`flutter test` لا يُقلع هنا).
  // القيمة المتوقّعة هنا ورقم خطوتها معاً — فالقيمة وحدها لا تكفي.
  final widgetArc = runTrajectoryToRelease(
    <List<double>>[
      [16, 9], // قوس جانبي: ‎18.4pt‎ ⇒ بلغ العتبة، ويُقرأ right
      [23, 29], // ثم استقام ⇒ down، وهي خطوة الرفع
    ],
    expected: 'down',
  );
  check(
    'مسار الودجة: قوس (16,9) ثم (23,29) مع توقّع down ⇒ down عند الرفع',
    widgetArc.sent == 'down' && widgetArc.step == 1,
    detail: 'sent=${widgetArc.sent} step=${widgetArc.step}',
  );

  final straightAgainst = runTrajectoryToRelease(
    <List<double>>[
      [25, 0], // سحب جانبي مستقيم: مخالف طول الإيماءة
      [25, 0], // والرفع بلا استقامة
    ],
    expected: 'down',
  );
  check(
    'مسار الودجة: المخالفة المستقيمة لا تُرسل أثناء الحركة وتُمرَّر عند الرفع',
    straightAgainst.sent == 'right' && straightAgainst.step == 1,
    detail: 'sent=${straightAgainst.sent} step=${straightAgainst.step}',
  );

  final immediateMatch = runTrajectoryToRelease(
    <List<double>>[
      [0, 25], // مطابقة للتوقّع: تُرسل فوراً عند خطوة الحركة
      [0, 25],
    ],
    expected: 'down',
  );
  check(
    'مسار الودجة: المطابقة للتوقّع تُرسل أثناء الحركة لا عند الرفع',
    immediateMatch.sent == 'down' && immediateMatch.step == 0,
    detail: 'sent=${immediateMatch.sent} step=${immediateMatch.step}',
  );

  print('');
  print('── العطل: الرأسي يُقرأ أفقيًّا (شكوى اللاعب ٢٠٢٦-٠٩-٢٣) ──');
  print('«أنا أحضر من اليمين وأريد أن أرمي للأعلى، ولكن يدي جاء بين الوسط');
  print(' والأعلى … فتُسدَّد إلى الوسط وأنا لا أريد ذلك»');
  print('«أريد حتى يتأكد أين أسدد بالضبط في أي اتجاه»');

  // **قياس العطل** (`tool/goalball_arc_ratio_check.dart`): إيماءة قوسها يبدأ
  // مائلاً عن الرأسي **نحو الوسط** ثم يستقيم، ومحصّلتها النهائية رأسية صراحةً.
  //
  // ويُقاس الوجهان معاً: **مدافعاً** (التوقّع `left` لأن الخصم رمى وسطاً)
  // و**رامياً** (لا توقّع، فالحسم بمحور الإيماءة وحده). كان الاثنان يُرسلان
  // `left` — أي رمية/صدّ وسط — عند أول عبور للعتبة، ثم تُقفل الإيماءة.
  final verticalFailures = <String>[];
  final freeThrowFailures = <String>[];
  for (final angle in <double>[30, 45, 60, 70, 80, 85]) {
    // `arcedSwipe` يرسم نحو اليمين وأسفل؛ نقلب الإشارتين ليصير **نحو الوسط
    // وأعلى** — وهو مسار اللاعب الثاني حرفياً.
    //
    // **ومساران لا مسار واحد:** المدافع يُقاس على قوس ‎45pt‎ كما كان (عتبته
    // ‎18px‎)، والرامي على قوس فوق عتبة الرمية الحرّة (‎120px‎). ولو شُورك
    // المسار الطويل لَما قِس المدافع ما كان يقيسه: لحظة العبور عنده تتغيّر
    // بتغيّر طول القوس، فيتبدّل الحكم لسبب هندسي لا لسبب العطل.
    // **والطول مُشتقّ لا مكتوب.** الحامل في هذا القياس هو **موضع العبور**
    // (`عتبة / طول`)، وكان ‎18/45 = 0.4‎ — وهناك تكون النسبة متوسّطة فيكون
    // القياس حسّاساً لعتبة المحور. ولو رُفع الطول قليلاً (‎150px‎) لوقع العبور
    // عند ‎0.8‎ حيث النسبة متطرّفة، فمرّت طفرات بوابة المحور **بلا أن تسقط
    // حالة** (مقيس في `tool/falsify_goalball_gesture.py`: الطفرات ‎8‎ و‎9‎
    // و‎10‎). فـ‎120 / 0.4 = 300‎ هو الطول الذي يحفظ الموضع نفسه.
    final defensePath = arcedSwipe(lengthPx: 45, startAngleDeg: angle)
        .map((p) => <double>[-p[0], -p[1]])
        .toList();
    final throwPath = arcedSwipe(
      lengthPx: goalballThrowCommit / (18 / 45),
      startAngleDeg: angle,
    ).map((p) => <double>[-p[0], -p[1]]).toList();
    final defense = runTrajectoryToRelease(defensePath, expected: 'left');
    if (defense.sent != 'up') {
      verticalFailures.add('مدافع ${angle.toStringAsFixed(0)}°→${defense.sent}');
    }
    final freeThrow = runTrajectoryToRelease(throwPath);
    if (freeThrow.sent != 'up') {
      freeThrowFailures.add('رمية ${angle.toStringAsFixed(0)}°→${freeThrow.sent}');
    }
  }
  check(
    'كل قوس يريد الأعلى (‎30°–85°‎) يُقرأ up — مدافعاً ورمياً',
    verticalFailures.isEmpty,
    detail: verticalFailures.isEmpty ? null : verticalFailures.join(' '),
  );
  check(
    'وكل قوس رمية حرة (‎30°–85°‎) يُقرأ up — بلا توقّع',
    freeThrowFailures.isEmpty,
    detail: freeThrowFailures.isEmpty ? null : freeThrowFailures.join(' '),
  );

  // **حدّ الإجراء الأفقي ‎3.0×‎ — وهو ما يجعل المدى ‎80°–85°‎ يعمل.**
  //
  // القوسان ‎80°‎ و‎85°‎ محصّلتهما عند العبور **أفقية غالباً** بنسبة ‎2.05‎ و‎2.48‎
  // (مقيسة في `tool/goalball_arc_ratio_check.dart`)، فعتبة الرأسي ‎1.5‎ لا
  // تحجبهما: يمرّان فيُرسلان وسطاً. والعتبة الأعلى للأفقي هي التي تحجبهما.
  // وهذه الحالات تُثبّت الحدّ من الطرفين معاً كي لا يُخفَّض لاحقاً بلا قياس.
  // (أ) أقواس يجب أن تُحجب: نسبة محصّلتها عند العبور دون ‎3.0‎.
  //
  // **والنسب محفوظة والمسافات مرفوعة فوق عتبة الرمية الحرّة.** كانت الأزواج
  // ‎(-14,-12.6)‎ وأخواتها — طولها ‎19px‎ — وهي دون العتبة الآن، فصار الفحص
  // **فارغ الدلالة**: يمرّ لأن المسافة قصيرة لا لأن البوابة تعمل. ودليل الفراغ
  // مقيس: `tool/falsify_goalball_gesture.py` بنزع بوابة المحور (الطفرة ‎8‎)
  // **لم تُسقط هذه الحالة** — أي أنها لم تكن تحرس البوابة إطلاقاً.
  // والمعامل ‎6.5‎ يرفعها فوق ‎120px‎ ويحفظ النسبة كما هي.
  final horizontalBoundary = <String>[];
  for (final pair in <List<double>>[
    <double>[-91.0, -81.9], // قوس ‎60°‎ — نسبة ‎1.11‎ · ‎122.4px‎
    <double>[-101.4, -68.25], // قوس ‎70°‎ — نسبة ‎1.49‎ · ‎122.2px‎
    <double>[-109.2, -53.3], // قوس ‎80°‎ — نسبة ‎2.05‎ · ‎121.5px‎
    <double>[-112.45, -45.5], // قوس ‎85°‎ — نسبة ‎2.47‎ · ‎121.3px‎
  ]) {
    // القوس يبدأ نحو الوسط ثم يرتفع؛ والمحصّلة أفقية ⇒ لا إرسال أثناء الحركة.
    final mid = decide(pair[0], pair[1], onPrepare: (_) => false);
    if (mid.action != null) {
      horizontalBoundary.add(
        '(${pair[0]}, ${pair[1]}) أُرسل ${mid.action}',
      );
    }
  }
  check(
    'محصّلات الأقواس الأفقية (‎1.11×‎–‎2.48×‎) لا تُرسل وسطاً أثناء الحركة',
    horizontalBoundary.isEmpty,
    detail: horizontalBoundary.isEmpty ? null : horizontalBoundary.join(' '),
  );

  // (ب) سحبات وسط صريحة يجب ألا تتأخّر: نسبتها فوق ‎3.0‎.
  //
  // **والنسب محفوظة والمسافات مرفوعة فوق عتبة الرمية الحرّة** (‎120px‎):
  // كانت ‎25pt‎ و‎40pt‎ تكفي حين كانت العتبة ‎18px‎، وصارت دون العتبة فتمرّ
  // الحالات **لسبب خاطئ** (لم تُرسل لأن المسافة قصيرة لا لأنها محسومة).
  var cleanHorizontal = 0;
  for (final pair in <List<double>>[
    <double>[-120, -29], // نسبة ‎4.14‎
    <double>[-120, -38], // نسبة ‎3.16‎
    <double>[-120, -15], // نسبة ‎8.00‎
  ]) {
    final sent = decide(pair[0], pair[1], onPrepare: (_) => false);
    if (sent.action != null) cleanHorizontal++;
  }
  check(
    'سحبات الوسط الصريحة (‎3.16×‎ و‎4.14×‎ و‎8.0×‎) تُرسل أثناء الحركة',
    cleanHorizontal == 3,
    detail: '$cleanHorizontal/3',
  );

  // **والانحراف الجانبي وحده لا يقلبها** — حتى ‎24pt‎ انحرافاً مع ‎30pt‎ صعوداً.
  // هذا هو أثر إسقاط حدّ التوقّع من ‎1.5×‎ إلى «أقوى أو مساوٍ».
  final driftFailures = <String>[];
  for (final drift in <double>[2, 5, 8, 12, 16, 20, 24]) {
    final drifted = decide(-drift, -30, expected: 'left',
        onPrepare: (_) => false, isRelease: true);
    if (drifted.action != 'up') driftFailures.add('${drift}pt→${drifted.action}');
  }
  check(
    'انحراف جانبي حتى ‎24pt‎ مع صعود ‎30pt‎ يبقى up',
    driftFailures.isEmpty,
    detail: driftFailures.isEmpty ? null : driftFailures.join(' '),
  );

  // **والبوابة لا تُبطئ المحسوم:** الإيماءات الصريحة تُرسل أثناء الحركة كما كانت.
  // والمسافات فوق عتبة الرمية الحرّة (‎120px‎) لأن الثلاثة **رميات بلا توقّع**.
  var stillImmediate = 0;
  for (final pair in <List<double>>[
    <double>[0, -120], // رأسية صريحة
    <double>[-120, 0], // أفقية صريحة
    <double>[120, -6], // سحبة وسط صريحة (تحضير + رمي بإيماءة واحدة)
  ]) {
    final decided = decide(pair[0], pair[1], onPrepare: (_) => true);
    if (decided.action != null) stillImmediate++;
  }
  check(
    'الإيماءات الصريحة تُرسل أثناء الحركة (البوابة لا تُبطئها)',
    stillImmediate == 3,
    detail: '$stillImmediate/3',
  );

  // **والبوابة تنتظر الملتبس ولا تقفله** — وهذا جوهر الإصلاح: كان الحسم عند
  // العبور يقرأ **بداية** القوس ثم يقفل الإيماءة، فلا يُقيَّم الارتفاع أبداً.
  final ambiguous = decide(-14, -12.6, expected: 'left', onPrepare: (_) => false);
  check(
    'إيماءة ملتبسة ‎(-14, -12.6)‎: لا إرسال ولا قفل أثناء الحركة',
    ambiguous.action == null && !ambiguous.handled,
    detail: 'action=${ambiguous.action} handled=${ambiguous.handled}',
  );

  print('');
  print(failures == 0 ? 'ALL PASS' : '$failures FAILURE(S)');
  exitCode = failures == 0 ? 0 : 1;
}
