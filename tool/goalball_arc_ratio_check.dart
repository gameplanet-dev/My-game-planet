// ignore_for_file: avoid_print
//
// **قياس سيناريوهات اللاعب الحرفية على مسارات قوسية — ويحرس عتبتي الحسم.**
// يُشغَّل بـ: dart run tool/goalball_arc_ratio_check.dart
//
// **لماذا فحص منفصل عن `tool/goalball_logic_check.dart`؟** لأن الحالات هناك
// تُقيّم **إزاحة واحدة**، وهنا نحاكي **حلقة الودجة** كاملة: تقييم عند كل خطوة،
// قفل عند أول إجراء، وتصفير نقطة الأصل عند استهلاك التحضير — وهو جوهر شكوى
// اللاعب («أحب أن أحضّر بسرعة ثم أرمي بنفس الإيماءة»).
//
// **وهو مصدر الأرقام المكتوبة في تعليقات المنطق:** جدول النسب عند لحظة العبور
// الذي بُنيت عليه `goalballHorizontalDominanceRatio = 3.0`. فأي تعديل على تلك
// العتبة يجب أن يُعاد قياسه هنا أولاً — وإلا صار الرقم رأياً.
//
// **ويفشل الفحص** (رمز خروج ‎1‎) إن أرسل أي مسار اتجاهاً غير الصواب.
import 'dart:io';
import 'dart:math' as math;

import 'package:gameplanet/src/features/games/domain/goalball_gesture_logic.dart';

/// **طول قوس الرمية الحرّة — مُشتقّ لا مكتوب.**
///
/// القيمة الحاملة في هذا الملف ليست طول القوس بل **موضع العبور**: النسبة تُقاس
/// عند أول لحظة تبلغ فيها المحصّلة عتبة الحسم، أي عند `عتبة / طول`.
/// وكان القوس ‎45px‎ والعتبة ‎18px‎ ⇒ العبور عند **‎0.4‎** من القوس، وهناك تكون
/// النسبة **متوسّطة** فيكون القياس حسّاساً لعتبة المحور.
///
/// **والعطل المقيس الذي جاء هذا الثابت لإصلاحه:** لمّا فُصلت عتبة الرمية الحرّة
/// (‎120px‎) رُفع الطول إلى ‎150px‎ وحده، فصار العبور عند ‎0.8‎ — أي قرب نهاية
/// القوس حيث النسبة **متطرّفة** (‎∞‎ تقريباً). والنتيجة المقيسة:
/// `tool/falsify_goalball_gesture.py` مرّت طفراته ‎8‎ و‎9‎ و‎10‎ (بوابة المحور
/// وعتبتاه) **بلا أن تسقط حالة واحدة** — أي صار المكذِّب يزرع العطل ولا يسمع
/// صراخاً. فالطول يُحسب من النسبة نفسها: `120 / 0.4 = 300`.
const double _arcCrossingFraction = 18 / 45;

/// طول قوس الرمية الحرّة بحيث يقع العبور عند [_arcCrossingFraction] نفسها.
final double _freeThrowArcLen = goalballThrowCommit / _arcCrossingFraction;

/// المحصّلة عند لحظة بلوغ المسافة [atDistance] من نقطة الأصل.
List<double> cumulativeAt(List<List<double>> path, double atDistance) {
  var x = 0.0, y = 0.0;
  for (final p in path) {
    x = p[0];
    y = p[1];
    if (math.sqrt(x * x + y * y) >= atDistance) break;
  }
  return [x, y];
}

/// النسبة بين المحورين عند لحظة بلوغ المسافة [atDistance].
double ratioAt(List<List<double>> path, double atDistance) {
  final c = cumulativeAt(path, atDistance);
  final h = c[0].abs(), v = c[1].abs();
  final lo = math.min(h, v);
  if (lo <= 0) return double.infinity;
  return math.max(h, v) / lo;
}

/// **الحكم القديم حرفياً**: التوقّع له سلطة على كل الإيماءة بحدّ
/// `across <= along × 1.5`، ثم المحور الغالب، **بلا بوابة التباس**.
String legacyResolve(double dx, double dy, String? expected) {
  if (expected != null && expected.isNotEmpty) {
    final along = goalballAlongAxis(dx, dy, expected);
    if (along >= goalballExpectedFloor) {
      final across = goalballAcrossAxis(dx, dy, expected);
      if (across <= along * 1.5) return expected;
    }
  }
  if (dy.abs() > dx.abs()) return dy > 0 ? 'down' : 'up';
  return dx >= 0 ? 'right' : 'left';
}

/// يحاكي حلقة الودجة الحقيقية — مطابقة لـ`_evaluate` سطراً بسطر.
({
  String? sent,
  String? atDelta,
  String? legacyAtCrossing,
  String? nowAtCrossing,
  List<double>? crossAt,
})
simulate(
  List<List<double>> path, {
  String? expected,
  String? prepareSide,
}) {
  var handled = false;
  var preparedHorizontal = false;
  var originX = 0.0;
  var originY = 0.0;
  String? legacyAtCrossing;
  String? nowAtCrossing;
  List<double>? crossAt;

  for (var i = 0; i < path.length; i++) {
    if (handled) break;
    final isLast = i == path.length - 1;
    final dx = path[i][0] - originX;
    final dy = path[i][1] - originY;
    final distance = math.sqrt(dx * dx + dy * dy);

    // ما كان يُرسل **عند لحظة العبور** (أول إزاحة تبلغ 18px) ثم يُقفل الإيماءة،
    // وما تُحسمه القاعدة الجديدة في اللحظة نفسها — للمقارنة.
    if (crossAt == null && distance >= goalballActionCommit) {
      crossAt = [dx, dy];
      final legacy = legacyResolve(dx, dy, expected);
      final isPrepareOnly = isGoalballHorizontalDirection(legacy) &&
          legacy == prepareSide &&
          !preparedHorizontal;
      if (!isPrepareOnly) legacyAtCrossing = legacy;
      nowAtCrossing = resolveGoalballDirection(dx, dy, expected: expected);
    }

    var prepareOffered = false;
    var consumedNow = false;
    final decision = evaluateGoalballGesture(
      dx,
      dy,
      startedOnButton: false,
      expected: expected,
      preparedHorizontal: preparedHorizontal,
      isRelease: isLast,
      onPrepare: (direction) {
        prepareOffered = true;
        if (prepareSide == null) return false;
        if (preparedHorizontal) return false;
        if (direction != prepareSide) return false;
        consumedNow = true;
        return true;
      },
    );

    // مطابقة `_evaluate`: التصفير يحدث **مرة واحدة**، في حدث العرض نفسه،
    // ومشروط بالاستهلاك — لا في كل خطوة.
    if (prepareOffered) {
      preparedHorizontal = true;
      if (consumedNow) {
        originX = path[i][0];
        originY = path[i][1];
      }
    }
    if (decision.handled) handled = true;
    if (decision.action != null) {
      return (
        sent: decision.action,
        atDelta: '(${dx.toStringAsFixed(1)}, ${dy.toStringAsFixed(1)})',
        legacyAtCrossing: legacyAtCrossing,
        nowAtCrossing: nowAtCrossing,
        crossAt: crossAt,
      );
    }
  }
  return (
    sent: null,
    atDelta: null,
    legacyAtCrossing: legacyAtCrossing,
    nowAtCrossing: nowAtCrossing,
    crossAt: crossAt,
  );
}

/// قوس: ميله الابتدائي [startDeg] عن الرأسي ويستقيم إلى [endDeg]، طوله [len].
List<List<double>> arc(
  double len,
  double startDeg,
  double endDeg, {
  double signX = 1,
  bool upward = true,
}) {
  final out = <List<double>>[];
  final signY = upward ? -1.0 : 1.0;
  var x = 0.0, y = 0.0, travelled = 0.0;
  const step = 1.0;
  while (travelled < len) {
    final p = (travelled / len).clamp(0.0, 1.0);
    final a = (startDeg + (endDeg - startDeg) * p) * math.pi / 180;
    x += math.sin(a) * step * signX;
    y += math.cos(a) * step * signY;
    travelled += step;
    out.add([x, y]);
  }
  return out;
}

/// **تحضير ثم قوس في الإيماءة نفسها** — وهو ما يفعله اللاعب حرفياً.
///
/// [signPrepare] جهة التحضير (+1 يمين، -1 يسار). التحضير يُستهلك في الخطوة
/// الأولى فيُصفَّر الأصل، ثم يُقاس القوس من نقطة التصفير — كما في `_evaluate`.
List<List<double>> prepareThenArc({
  required double signPrepare,
  required double prepareLen,
  required double arcLen,
  required double startDeg,
  required double endDeg,
  required double signX,
  bool upward = true,
}) {
  final out = <List<double>>[];
  // مرحلة التحضير: خطوة واحدة أفقية تكفي لاستهلاكه (عتبة التحضير 1px).
  var x = signPrepare * prepareLen;
  var y = 0.0;
  out.add([x, y]);
  // مرحلة القوس، مقيسة من نقطة التصفير.
  final signY = upward ? -1.0 : 1.0;
  var travelled = 0.0;
  const step = 1.0;
  while (travelled < arcLen) {
    final p = (travelled / arcLen).clamp(0.0, 1.0);
    final a = (startDeg + (endDeg - startDeg) * p) * math.pi / 180;
    x += math.sin(a) * step * signX;
    y += math.cos(a) * step * signY;
    out.add([x, y]);
    travelled += step;
  }
  return out;
}

int _correct = 0;
int _wrong = 0;
int _legacyWrong = 0;
int _section = 0;

/// يطبع حالة ويحسبها، **ويطبع `FAIL:` عند الخطأ**.
///
/// **و`FAIL:` ليس تزييناً:** `tool/falsify_goalball_gesture.py` يقرأ أسطر
/// `FAIL:` وحدها ليعرف أي الحالات سقطت تحت الطفرة. فحالة تُبلَّغ بـ`[خاطئ]`
/// فقط تكون **غير مرئية للطفرات** — فيبدو الفحص شاملاً وهو لا يحمي شيئاً.
/// وهذا العطل نفسه وقع هنا أول مرة: ‎33/33‎ ثم نُزعت عتبة الرأسي فصار ‎32/33‎
/// ولم يرَ المُطفِّر شيئاً.
void report(
  String label,
  List<List<double>> path, {
  required String shouldBe,
  String? expected,
  String? prepareSide,
}) {
  final r = simulate(path, expected: expected, prepareSide: prepareSide);
  final ok = r.sent == shouldBe;
  final legacyWrong =
      r.legacyAtCrossing != null && r.legacyAtCrossing != shouldBe;
  if (ok) {
    _correct++;
  } else {
    _wrong++;
    print(
      'FAIL: ($_section) $label  → أُرسل ${r.sent ?? "لا شيء"} والصواب $shouldBe',
    );
  }
  if (legacyWrong) _legacyWrong++;
  final c = r.crossAt;
  final ratio = c == null
      ? null
      : (math.min(c[0].abs(), c[1].abs()) <= 0
            ? double.infinity
            : math.max(c[0].abs(), c[1].abs()) /
                  math.min(c[0].abs(), c[1].abs()));
  print(
    '  ${ok ? "[سليم]" : "[خاطئ]"} $label\n'
    '      عند العبور: (${c == null ? "—" : "${c[0].toStringAsFixed(1)}, ${c[1].toStringAsFixed(1)}"})'
    '  النسبة ${ratio == null ? "—" : (ratio == double.infinity ? "∞" : ratio.toStringAsFixed(2))}'
    '   الصواب: $shouldBe\n'
    '      القاعدة القديمة عند العبور: ${r.legacyAtCrossing ?? "—"}'
    '${legacyWrong ? " ←عطل" : ""}'
    '   |   القاعدة الجديدة عند العبور: ${r.nowAtCrossing ?? "—"}\n'
    '      أُرسل فعلاً: ${r.sent ?? "لا شيء"}'
    '${r.atDelta == null ? "" : " عند ${r.atDelta}"}',
  );
}

void main() {
  print('══════════════════════════════════════════════════════════════════');
  print('قياس سيناريوهات اللاعب — «أين أسدد بالضبط؟» (٢٠٢٦-٠٩-٢٣)');
  print('y موجب = أسفل، x موجب = يمين، المحصّلة مقيسة من نقطة الأصل');
  print('══════════════════════════════════════════════════════════════════');

  print('');
  _section = 1;
  print('── (١) رمي حر، الجهة الثانية: حضّر يميناً ثم رمى أعلى ──');
  print('   شكوى اللاعب: «يدي ذهب إلى الوسط وصعد للأعلى فتُرمى للوسط»');
  for (final startDeg in <double>[30, 45, 60, 70, 80, 85]) {
    report(
      'قوس ${startDeg.toStringAsFixed(0)}°→0°',
      prepareThenArc(
        signPrepare: 1,
        prepareLen: 14,
        // **‎300px‎ لا ‎45px‎:** هذه الأقسام **رميات حرّة** (بلا `expected`)،
        // فعتبتها `goalballThrowCommit` (‎120px‎) — وقوس ‎45px‎ لم يعد يبلغها،
        // فكانت الحالات تسقط **لسبب العتبة لا لسبب العطل**. والطول مشتقّ من
        // `_freeThrowArcLen` ليبقى **موضع العبور** عند ‎0.4‎ من القوس، وإلا
        // ضعفت حسّاسية القياس لعتبة المحور. والزوايا كما هي.
        arcLen: _freeThrowArcLen,
        startDeg: startDeg,
        endDeg: 0,
        signX: -1,
      ),
      shouldBe: 'up',
      prepareSide: 'right',
    );
  }

  print('');
  _section = 2;
  print('── (٢) رمي حر، الجهة الأولى: حضّر يساراً ثم رمى أعلى ──');
  for (final startDeg in <double>[30, 45, 60, 70, 80, 85]) {
    report(
      'قوس ${startDeg.toStringAsFixed(0)}°→0°',
      prepareThenArc(
        signPrepare: -1,
        prepareLen: 14,
        // **‎300px‎ لا ‎45px‎:** هذه الأقسام **رميات حرّة** (بلا `expected`)،
        // فعتبتها `goalballThrowCommit` (‎120px‎) — وقوس ‎45px‎ لم يعد يبلغها،
        // فكانت الحالات تسقط **لسبب العتبة لا لسبب العطل**. والطول مشتقّ من
        // `_freeThrowArcLen` ليبقى **موضع العبور** عند ‎0.4‎ من القوس، وإلا
        // ضعفت حسّاسية القياس لعتبة المحور. والزوايا كما هي.
        arcLen: _freeThrowArcLen,
        startDeg: startDeg,
        endDeg: 0,
        signX: 1,
      ),
      shouldBe: 'up',
      prepareSide: 'left',
    );
  }

  print('');
  _section = 3;
  print('── (٣) رمي حر: حضّر يميناً ثم رمى أسفل بقوس جانبي ──');
  for (final startDeg in <double>[45, 60, 70, 80, 85]) {
    report(
      'قوس ${startDeg.toStringAsFixed(0)}°→0° نازل',
      prepareThenArc(
        signPrepare: 1,
        prepareLen: 14,
        // **‎300px‎ لا ‎45px‎:** هذه الأقسام **رميات حرّة** (بلا `expected`)،
        // فعتبتها `goalballThrowCommit` (‎120px‎) — وقوس ‎45px‎ لم يعد يبلغها،
        // فكانت الحالات تسقط **لسبب العتبة لا لسبب العطل**. والطول مشتقّ من
        // `_freeThrowArcLen` ليبقى **موضع العبور** عند ‎0.4‎ من القوس، وإلا
        // ضعفت حسّاسية القياس لعتبة المحور. والزوايا كما هي.
        arcLen: _freeThrowArcLen,
        startDeg: startDeg,
        endDeg: 0,
        signX: -1,
        upward: false,
      ),
      shouldBe: 'down',
      prepareSide: 'right',
    );
  }

  print('');
  _section = 4;
  print('── (٤) صدّ (لا تحضير): الكرة وسط، التوقّع left، واللاعب يريد الأعلى ──');
  for (final startDeg in <double>[30, 45, 60, 70, 80, 85]) {
    report(
      'قوس ${startDeg.toStringAsFixed(0)}°→0°',
      arc(45, startDeg, 0, signX: -1),
      shouldBe: 'up',
      expected: 'left',
    );
  }

  print('');
  _section = 5;
  print('── (٥) صدّ: الكرة وسط، التوقّع right، واللاعب يريد الأعلى ──');
  for (final startDeg in <double>[30, 45, 60, 70, 80, 85]) {
    report(
      'قوس ${startDeg.toStringAsFixed(0)}°→0°',
      arc(45, startDeg, 0, signX: 1),
      shouldBe: 'up',
      expected: 'right',
    );
  }

  print('');
  _section = 6;
  print('── (٦) الانعكاس: يريد الوسط (أفقي) وإصبعه يرتفع أولاً ──');
  print('   لم يُشكِ منه اللاعب، لكن البوابة يجب أن تحميه أيضاً');
  for (final startDeg in <double>[30, 45, 60, 70]) {
    report(
      'قوس ${startDeg.toStringAsFixed(0)}°→0° ثم أفقي',
      prepareThenArc(
        signPrepare: 1,
        prepareLen: 14,
        // **‎300px‎ لا ‎45px‎:** هذه الأقسام **رميات حرّة** (بلا `expected`)،
        // فعتبتها `goalballThrowCommit` (‎120px‎) — وقوس ‎45px‎ لم يعد يبلغها،
        // فكانت الحالات تسقط **لسبب العتبة لا لسبب العطل**. والطول مشتقّ من
        // `_freeThrowArcLen` ليبقى **موضع العبور** عند ‎0.4‎ من القوس، وإلا
        // ضعفت حسّاسية القياس لعتبة المحور. والزوايا كما هي.
        arcLen: _freeThrowArcLen,
        startDeg: startDeg,
        endDeg: 90,
        signX: -1,
      ),
      shouldBe: 'left',
      prepareSide: 'right',
    );
  }

  print('');
  print('── (٧) الكلفة: الإيماءات الصريحة يجب ألا تتأخّر ──');
  for (final c in <List<double>>[
    [0, 25],
    [2, 25],
    [-8, 25],
    [25, 0],
    [25, -6],
    [-12, 20],
  ]) {
    print(
      '  إزاحة (${c[0].toStringAsFixed(0)}, ${c[1].toStringAsFixed(0)})'
      ' ⇒ ${goalballAxisIsDecided(c[0], c[1]) ? "محسومة: فورية" : "ملتبسة: تنتظر الرفع"}',
    );
  }

  print('');
  print('══════════════════════════════════════════════════════════════════');
  print('النتيجة: $_correct سليم من ${_correct + _wrong}');
  print('  أخطاء الآن: $_wrong');
  print('  حالات كان الحكم القديم فيها خاطئاً: $_legacyWrong');
  print('══════════════════════════════════════════════════════════════════');
  print(_wrong == 0 ? 'ALL PASS' : '$_wrong FAILURE(S)');
  exitCode = _wrong == 0 ? 0 : 1;
}
