// ignore_for_file: avoid_print
//
// **أداة تشخيص سردية.** تُعيد إنتاج شكوى اللاعب بالمسار الحقيقي للأحداث،
// وتطبع ما يحدث خطوة بخطوة ليُقرأ لا ليُؤكَّد فقط (التأكيد في
// `tool/goalball_logic_check.dart`).
//
// شكوى اللاعب:
//   «أنا اللاعب الثاني، أحضّر لليمين وأرمي لليسار (الوسط). فعندما أحضّر لليمين
//    فقط وأرفع إصبعي أقل من 1 ملم إلى الأعلى، تُحسب كأنني رميتُها للوسط.»
//   «وكذلك الصد للأسفل لا يعمل … في بعض الأحيان لا تصد، يسمع إهتزاز ولا تصد.»
//
// شغّلها: dart run tool/goalball_gesture_bug_repro.dart
//
// ⚠️ **هذا الملف كان ينسخ المنطق** (`resolveDirection` و`Client` مكتوبان
// يدوياً). والنسخ المكتوبة يدوياً تتباعد حتماً: عُدِّل العقد مرتين (عتبتان بدل
// عتبة، ثم التوقّع، ثم حارس المخالفة) وبقيت النسخة هنا تحرس **عقداً ميتاً** —
// فتُظهر عطلاً مُصلَحاً وتُخفي العطل القائم. الآن **يستورد المنطق الحقيقي**
// فلا يمكن أن يتباعدا. القاعدة نفسها مطبَّقة في `goalball_logic_check.dart`.
import 'dart:math' as math;

import 'package:gameplanet/src/features/games/domain/goalball_gesture_logic.dart';

/// **نموذج دقيق لحلقة الودجة**: إيماءة واحدة من الوضع إلى الرفع، `_start` ثابت،
/// الإزاحة **تراكمية**، و`_handled` يُقفل عند أول إجراء. والأحداث تُقاس على
/// **الموضع** لا على طول المسار — وهذا ما يجعل محصّلة القوس تكذب في أوله.
class WidgetLoop {
  WidgetLoop({required this.expected, this.onPrepare});

  final String? expected;
  final bool Function(String)? onPrepare;

  double _sx = 0, _sy = 0;
  bool _handled = false;
  bool _preparedHorizontal = false;
  bool _startedOnButton = false;

  final List<String> sent = [];

  void down(double x, double y, {bool onButton = false}) {
    _sx = x;
    _sy = y;
    _handled = false;
    _preparedHorizontal = false;
    _startedOnButton = onButton;
  }

  void move(double x, double y) => _evaluate(x - _sx, y - _sy, isRelease: false);

  void up(double x, double y) => _evaluate(x - _sx, y - _sy, isRelease: true);

  void _evaluate(double dx, double dy, {required bool isRelease}) {
    if (_handled) return;
    final decision = evaluateGoalballGesture(
      dx,
      dy,
      startedOnButton: _startedOnButton,
      expected: expected,
      preparedHorizontal: _preparedHorizontal,
      isRelease: isRelease,
      onPrepare: (direction) => onPrepare?.call(direction) ?? false,
    );
    if (decision.prepare != null) _preparedHorizontal = true;
    if (decision.handled) _handled = true;
    final action = decision.action;
    if (action != null) sent.add(action);
  }
}

/// مسار قوس: اتجاه الإصبع اللحظي يبدأ بميل [startAngleDeg] عن الرأسي وينتهي
/// بميل [endAngleDeg] (‎0‎ = رأسي، ‎90‎ = جانبي). `start == end` ⇒ مسار مستقيم.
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
    final angleDeg = startAngleDeg + (endAngleDeg - startAngleDeg) * progress;
    final angle = angleDeg * math.pi / 180;
    x += math.sin(angle) * step;
    y += math.cos(angle) * step;
    travelled += step;
    path.add([x, y]);
  }
  return path;
}

/// يشغّل مساراً كاملاً على حلقة الودجة ويعيد ما أُرسل فعلاً.
///
/// [releaseAtEnd] كاذباً = الإيماءة تُقطع في منتصفها (كأن الإصبع رُفع عند آخر
/// نقطة في المسار بلا تقييم رفع). صادقاً = تُقيَّم محصّلة الرفع كما تفعل
/// `_finishPointer`.
String play(
  List<List<double>> path, {
  required String? expected,
  bool releaseAtEnd = true,
  bool Function(String)? onPrepare,
}) {
  if (path.isEmpty) return '—';
  final loop = WidgetLoop(expected: expected, onPrepare: onPrepare);
  loop.down(0, 0);
  final last = path.length - 1;
  for (var i = 0; i < path.length; i++) {
    final point = path[i];
    if (i == last && releaseAtEnd) {
      loop.up(point[0], point[1]);
    } else {
      loop.move(point[0], point[1]);
    }
  }
  return loop.sent.isEmpty ? 'لا شيء' : loop.sent.join(', ');
}

int failures = 0;
void check(String name, bool ok, {String? detail}) {
  if (!ok) {
    failures++;
    print('FAIL: $name${detail == null ? '' : '  → $detail'}');
  } else {
    print('ok  : $name');
  }
}

/// أول نقطة بلغت **عتبة الإلتزام** (‎18pt‎) — وهي اللحظة التي كان الإجراء يقع
/// فيها قبل الإصلاح ويقفل الإيماءة.
///
/// **ولا تُستبدل بفهرس ثابت** كـ`path[17]`: المسار قوس، فمحصّلة النقطة رقم ‎18‎
/// أقصر من ‎18pt‎ (‎17.7‎ عند ميل ‎75°‎) فلا تبلغ العتبة أصلاً. وقطعُ الإيماءة عند
/// نقطة **دون** العتبة يجعل الفحص ينجح لأي سبب — أي **نجاحاً أوسع من أثره**.
int firstCommittedIndex(List<List<double>> path) {
  for (var i = 0; i < path.length; i++) {
    final x = path[i][0];
    final y = path[i][1];
    if (math.sqrt(x * x + y * y) >= goalballActionCommit) return i;
  }
  return -1;
}

void main() {
  print('════════════════════════════════════════════════════════════');
  print(' 1. الصدّ لأسفل: العطل الباقي — الحسم في منتصف القوس');
  print('════════════════════════════════════════════════════════════');
  print('  التوقّع على المدافع down. مسار قوسه طوله 40pt، وميله الابتدائي');
  print('  عن الرأسي متغيّر — وهو ما يجعل الشكوى «أحياناً».');
  print('');
  print('  «العبور» = أول مسافة تبلغ عتبة الإلتزام ‎18pt‎، وهي اللحظة التي كان');
  print('  الإجراء يقع فيها **ويقفل الإيماءة**.');
  print('');
  for (final angle in <double>[0, 20, 40, 60, 70, 75, 80, 85]) {
    final path = arcedSwipe(lengthPx: 40, startAngleDeg: angle);
    final last = path.last;
    final crossing = firstCommittedIndex(path);
    final point = path[crossing];
    final pointDirection = resolveGoalballDirection(
      point[0],
      point[1],
      expected: 'down',
    );
    // ما يُرسله المنطق إن قُطعت الإيماءة عند العبور (بلا تقييم رفع).
    final mid = play(
      path.take(crossing + 1).toList(),
      expected: 'down',
      releaseAtEnd: false,
    );
    final full = play(path, expected: 'down');
    print(
      '  ميل ${angle.toStringAsFixed(0).padLeft(2)}°  '
      'العبور (${point[0].toStringAsFixed(1).padLeft(5)}, '
      '${point[1].toStringAsFixed(1).padLeft(5)}) '
      'يُقرأ ${pointDirection.padRight(5)}  '
      '← عند العبور: ${mid.padRight(6)}  |  حتى الرفع: $full',
    );
    print(
      '        الرفع (${last[0].toStringAsFixed(1).padLeft(5)}, '
      '${last[1].toStringAsFixed(1).padLeft(5)})',
    );
  }
  print('');
  print('  ↳ عمود «عند العبور» يجب أن يبقى **لا شيء** لكل قوس مخالف للتوقّع:');
  print('    فالمحصّلة لم تكتمل، والحسم عندها يقرأ بداية القوس لا قصده.');
  print('    (وقوس الميل ‎0°‎ يُرسل down فوراً — لأنه مطابق للتوقّع، فالقاعدة');
  print('     ليست تأجيلاً شاملاً بل حارساً على **المخالفة** وحدها.)');
  print('');

  final arc75 = arcedSwipe(lengthPx: 40, startAngleDeg: 75);
  final arc75Crossing = firstCommittedIndex(arc75);
  check(
    'قوس ‎75°‎ يُصدَّق down عند الرفع',
    play(arc75, expected: 'down') == 'down',
  );
  check(
    'ومحصّلته عند العبور وحدها جانبية (سند العطل الأصلي)',
    resolveGoalballDirection(
          arc75[arc75Crossing][0],
          arc75[arc75Crossing][1],
          expected: 'down',
        ) !=
        'down',
    detail: resolveGoalballDirection(
        arc75[arc75Crossing][0], arc75[arc75Crossing][1],
        expected: 'down'),
  );
  check(
    'وقطعُه عند العبور لا يُرسل شيئاً (لا إهتزاز كاذب)',
    play(
          arc75.take(arc75Crossing + 1).toList(),
          expected: 'down',
          releaseAtEnd: false,
        ) ==
        'لا شيء',
  );

  print('');
  print('════════════════════════════════════════════════════════════');
  print(' 2. الحدّ: إيماءة جانبية حقيقية تبقى جانبية (اللعبة لعبة)');
  print('════════════════════════════════════════════════════════════');
  print('  سحب مستقيم جانبي (ميل ثابت ‎90°‎) مع توقّع down:');
  final straightSide = play(
    arcedSwipe(lengthPx: 40, startAngleDeg: 90, endAngleDeg: 90),
    expected: 'down',
  );
  print('    → $straightSide');
  check('السحب الجانبي المستقيم يُمرَّر كما هو', straightSide == 'right');

  print('');
  print('════════════════════════════════════════════════════════════');
  print(' 3. التحضير ثم الرفع: التحضير لحظي، والإجراء لا يقع قبل ‎18‎pt');
  print('════════════════════════════════════════════════════════════');
  print('  اللاعب الثاني: جهة تحضيره right، وجهة رمي الوسط left.');
  print('');

  // إيماءة التحضير وحدها: 12pt أفقي — تحضير بلا إجراء.
  var preparedCalls = 0;
  final prepSent = play(
    arcedSwipe(lengthPx: 12, startAngleDeg: 90, endAngleDeg: 90),
    expected: null,
    onPrepare: (_) {
      preparedCalls++;
      return true;
    },
  );
  print('  تحضير 12pt → عُرض التحضير $preparedCalls مرة، وأُرسل: $prepSent');
  check(
    'التحضير يقع عند ‎1px‎ ولا يُرسل إجراءً',
    preparedCalls == 1 && prepSent == 'لا شيء',
    detail: 'prep=$preparedCalls sent=$prepSent',
  );

  // والرفع القليل بعده لا يُنتج وسطاً: عتبة الإلتزام 18pt.
  for (final raise in <double>[1, 2, 3, 4, 5, 10]) {
    final sent = play(
      arcedSwipe(lengthPx: raise, startAngleDeg: 75),
      expected: null,
    );
    print('  إيماءة جديدة بارتفاع ${raise.toStringAsFixed(0)}pt → $sent');
  }
  print('  ↳ لا واحدة منها تُنتج وسطاً: المسافة القصيرة لا تُنتج إجراءً أبداً.');
  check(
    'رفعٌ قصير لا يُنتج رمية وسط',
    <double>[1, 2, 3, 4, 5, 10].every(
      (raise) =>
          play(arcedSwipe(lengthPx: raise, startAngleDeg: 75), expected: null) ==
          'لا شيء',
    ),
  );

  print('');
  print('════════════════════════════════════════════════════════════');
  print(' 4. الرمي الحرّ (بلا توقّع): الفحوص أعلاه كلها على مسار المدافع');
  print('════════════════════════════════════════════════════════════');
  print('  وهذا نصف العقد الذي لم يكن محروساً هنا: كل ما سبق يضبط التوقّع،');
  print('  فحارسٌ يقيس مسار المدافع وحده يبقى **أخضر** ولو صارت عتبة الرمي');
  print('  تمنع كل رمية. وهذا وقع فعلاً مرّتين، بالاتجاهين:');
  print('   • حين رُفعت العتبة إلى ‎120.0‎ بقي هذا الملف أخضر، وسقط ‎17‎ اختبار');
  print('     إيماءة و‎19‎ فحصاً في `tool/goalball_logic_check.dart` — لأنها كانت');
  print('     تكتب العتبة الواحدة.');
  print('   • وحين أُعيدت ‎120.0‎ (بقرار المالك) سقط **هذا الفحص** لأنه كان');
  print('     يقيس رمية حرّة عند ‎40pt‎ — أي دون العتبة.');
  print('  فالتأكيد الإيجابي يمنع الصنف: حارس يقيس النفي وحده لا يحرس الميزة.');
  print('  **والرقم يُقرأ من العتبة لا يُكتب:** `goalballThrowCommit` + هامش.');
  print('');
  final freeThrow = play(
    arcedSwipe(lengthPx: goalballThrowCommit + 30, startAngleDeg: 0),
    expected: null,
  );
  print('  سحب رأسي فوق عتبة الرمية الحرّة بلا توقّع → $freeThrow');
  check(
    'والرمي الحرّ المشروع يقع فعلاً (سحب فوق العتبة يُرسل down)',
    freeThrow == 'down',
    detail: freeThrow,
  );

  print('');
  print('════════════════════════════════════════════════════════════');
  print(' الخلاصة');
  print('════════════════════════════════════════════════════════════');
  print('  1. العقد: ثلاث عتبات (تحضير ‎1px‎ · صدّ ‎18px‎ · رمية حرّة ‎120px‎)');
  print('     والتوقّع يحسم المحور.');
  print('  2. والإيماءة **المخالفة للتوقّع لا تُحسم في منتصفها**: محصّلة أول');
  print('     ‎18‎pt من قوس الإصبع جانبية حتى على سحب رأسي مقصود، والحسم عندها');
  print('     يقرأ بداية القوس لا قصده ثم يقفل الإيماءة فيُسقِط النزول القادم.');
  print('  3. والاتجاه الصحيح يُرسل **فور أن تطابق المحصّلة** أثناء الحركة،');
  print('     فلا تأخير على صدّ سليم.');
  print('');
  print(failures == 0 ? '  كل الفحوص أعلاه نجحت.' : '  $failures فحصاً فاشلاً.');
}
