import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/features/games/domain/goalball_gesture_logic.dart';
import 'package:gameplanet/src/features/games/presentation/goalball_gesture_layer.dart';

/// v10: عقد آلة إيماءات كرة الهدف (الرمية بعد تحضير، والصدّ).
///
/// تحاكي هذه الاختبارات ما يفعله الغرفة (`room_detail_goalball.dart`):
///  • فريق A يحضّر **يساراً** ورمية الوسط له إيماءة **اليمين**، والتحضير يُقبل
///    مرة واحدة في الجولة ثم يُرفض.
///  • الرمية (up/down/وسط) تُسقَط بصمت إن لم يسبقها تحضير مقبول في الجولة.
/// أي أن ما يُعدّ "نجاحاً" هنا هو ما يصل الخادم فعلاً.
class _Round {
  _Round({this.prepSide = 'left'});
  final String prepSide;
  bool prepared = false;
  String? thrown; // up | down | center
  String? droppedGesture;
  final List<String> log = [];

  String get centre => prepSide == 'left' ? 'right' : 'left';

  bool onPrepare(String side) {
    if (prepared) return false;
    if (side != prepSide) return false;
    prepared = true;
    log.add('prep:$side');
    return true;
  }

  void onGesture(String g) {
    log.add('gesture:$g');
    if (!prepared) {
      droppedGesture = g;
      return;
    }
    if (thrown != null) return;
    if (g == 'up' || g == 'down') {
      thrown = g;
    } else if (g == centre) {
      thrown = 'center';
    }
  }
}

class _P {
  const _P(this.x, this.y);
  final double x, y;
}

/// يبني مساراً من مقاطع (dx, dy, خطوات) بدءاً من (200, 300).
List<_P> _path(List<List<num>> segs, {double x0 = 200, double y0 = 300}) {
  var x = x0, y = y0;
  final out = [_P(x, y)];
  for (final s in segs) {
    final n = s[2].toInt();
    for (var k = 1; k <= n; k++) {
      out.add(_P(x + s[0] * k / n, y + s[1] * k / n));
    }
    x += s[0];
    y += s[1];
  }
  return out;
}

_Round _throwRun(List<_P> path, {String prepSide = 'left', int dtMs = 8}) {
  final r = _Round(prepSide: prepSide);
  final m = GoalballGestureMachine(
    expected: () => null,
    expectationLive: () => true,
    onPrepare: r.onPrepare,
    onAction: r.onGesture,
  );
  m.down(path.first.x, path.first.y);
  for (var i = 1; i < path.length - 1; i++) {
    m.move(path[i].x, path[i].y, i * dtMs);
  }
  m.up(path.last.x, path.last.y, (path.length - 1) * dtMs);
  return r;
}

({List<String> sent, int? firstAtMs}) _defendRun(
  List<_P> path,
  String expected, {
  bool live = true,
  int dtMs = 8,
}) {
  final sent = <String>[];
  int? at;
  var i = 0;
  final m = GoalballGestureMachine(
    expected: () => expected,
    expectationLive: () => live,
    onPrepare: (_) => false,
    onAction: (g) {
      sent.add(g);
      at ??= i * dtMs;
    },
  );
  m.down(path.first.x, path.first.y);
  for (i = 1; i < path.length - 1; i++) {
    m.move(path[i].x, path[i].y, i * dtMs);
  }
  i = path.length - 1;
  m.up(path.last.x, path.last.y, i * dtMs);
  return (sent: sent, firstAtMs: at);
}

void main() {
  group('رمية بعد تحضير: المسارات التي كانت تسقط في v9', () {
    test('T1 تحضير يسار ثم أعلى نظيف', () {
      final r = _throwRun(_path([[-30, 0, 6], [0, -40, 8]]));
      expect(r.thrown, 'up');
    });

    test('T3 اهتزازة أولى لجهة التحضير الخاطئة ثم تحضير صحيح ثم أعلى', () {
      // v9: التحضير يُحرق في أول بكسل فتسقط الرمية. v10: يُعاد العرض.
      final r = _throwRun(_path([[8, 0, 2], [-40, 0, 6], [0, -40, 8]]));
      expect(r.prepared, isTrue);
      expect(r.thrown, 'up');
    });

    test('T2 الإصبع يرتفع وهو ما زال يتجه لجهة التحضير = أعلى لا "left"', () {
      final r = _throwRun(_path([[-30, 0, 6], [-10, -40, 8]]));
      expect(r.thrown, 'up', reason: 'الاستمرار في جهة التحضير ليس رمية وسط');
    });

    test('تحضير يسار ثم أسفل مع انحراف لجهة التحضير', () {
      final r = _throwRun(_path([[-30, 0, 6], [-8, 40, 8]]));
      expect(r.thrown, 'down');
    });

    test('تحضير ثم انعكاس لليمين = رمية وسط', () {
      expect(_throwRun(_path([[-30, 0, 6], [40, 0, 8]])).thrown, 'center');
      expect(_throwRun(_path([[-30, 0, 6], [40, -8, 8]])).thrown, 'center');
      expect(_throwRun(_path([[-30, 0, 6], [40, 8, 8]])).thrown, 'center');
    });

    test('فريق B (تحضير يمين، وسط = يسار) متماثل', () {
      expect(
        _throwRun(_path([[30, 0, 6], [0, -40, 8]]), prepSide: 'right').thrown,
        'up',
      );
      expect(
        _throwRun(_path([[30, 0, 6], [-40, 0, 8]]), prepSide: 'right').thrown,
        'center',
      );
    });

    test('تحضير قصير (حوالي 7px) ثم أعلى', () {
      expect(_throwRun(_path([[-7, 0, 2], [0, -30, 6]])).thrown, 'up');
    });

    test('قوس صاعد من جهة التحضير بعد تحضير = أعلى', () {
      final r = _throwRun(_path([[-30, 0, 6], [-14, -14, 3], [0, -30, 6]]));
      expect(r.thrown, 'up');
    });

    test('الرمية تقصر المسافة: 9px كافية لا 120 ولا 18', () {
      expect(_throwRun(_path([[-30, 0, 6], [0, -9, 3]])).thrown, 'up');
      expect(_throwRun(_path([[-30, 0, 6], [0, 8, 3]])).thrown, isNull);
    });

    test('لا رمية وسط عرضية: ارتداد 6px بعد التحضير لا يرمي', () {
      final r = _throwRun(_path([[-30, 0, 6], [6, 0, 2]]));
      expect(r.thrown, isNull);
    });

    test('بلا تحضير: الرمية تُرفض لكنها تُرسل للغرفة كي تُنبّه (لا صمت)', () {
      final r = _throwRun(_path([[0, -40, 8]]));
      expect(r.thrown, isNull);
      expect(r.droppedGesture, 'up',
          reason: 'الغرفة تتلقّى الإيماءة وتُصدر اهتزازاً بدل الصمت');
    });
  });

  group('عشوائي: النية الرأسية لا تتأثر بأول اهتزازة ولا بالمعدل', () {
    test('1000 مسار "تحضير يسار ثم أعلى/أسفل" بأطوال وتعرّج مختلفة', () {
      final rnd = math.Random(7);
      var fails = <String>[];
      for (var n = 0; n < 1000; n++) {
        final dy = (rnd.nextBool() ? -1 : 1);
        final prepLen = 8 + rnd.nextInt(120).toDouble();
        final wob = (rnd.nextDouble() - 0.5) * 6; // اهتزاز عمودي أثناء التحضير
        final throwLen = 14 + rnd.nextInt(60).toDouble();
        final drift = -rnd.nextDouble() * throwLen * 0.5; // انجراف لجهة التحضير
        final dt = [8, 16, 33][rnd.nextInt(3)];
        final steps = 3 + rnd.nextInt(8);
        final r = _throwRun(
          _path([
            [-prepLen, wob, steps],
            [drift, dy * throwLen, steps],
          ]),
          dtMs: dt,
        );
        final want = dy < 0 ? 'up' : 'down';
        if (r.thrown != want) {
          fails.add('prep=$prepLen wob=$wob throw=$throwLen drift=$drift got=${r.thrown}');
        }
      }
      expect(fails, isEmpty, reason: fails.take(5).join('\n'));
    });

    test('التحضير ينجح رغم اهتزازة بداية لأي جهة (500 مسار)', () {
      final rnd = math.Random(11);
      var bad = 0;
      for (var n = 0; n < 500; n++) {
        final jx = (rnd.nextDouble() - 0.3) * 4; // اهتزازة أولى قد تكون يميناً
        final jy = (rnd.nextDouble() - 0.5) * 4;
        final r = _throwRun(
          _path([[jx, jy, 1], [-40 - jx, 0, 6], [0, -40, 8]]),
        );
        if (r.thrown != 'up') bad++;
      }
      expect(bad, 0);
    });
  });

  group('صدّ', () {
    test('المطابق للتوقّع يُرسل فور 18px دون انتظار غلبة المحور', () {
      final r = _defendRun(_path([[-12, -8, 2], [-8, -8, 2]]), 'left');
      expect(r.sent, ['left']);
    });

    test('قوس جانبي لصدّ أسفل: يُرسل down لا اتجاهاً خاطئاً', () {
      final r = _defendRun(_path([[16, 9, 3], [7, 20, 4], [0, 10, 2]]), 'down');
      expect(r.sent, ['down']);
    });

    test('أقل من عتبة الصدّ لا يُرسل وعتبة 9px تُرسل فوراً', () {
      expect(_defendRun(_path([[0, 8, 4]]), 'down').sent, isEmpty);
      expect(_defendRun(_path([[0, 9, 4]]), 'down').sent, ['down']);
    });

    test('زمن الإرسال: خفيف (≤ 40ms) على سحبة 40px مستقيمة', () {
      final r = _defendRun(_path([[0, 40, 8]]), 'down');
      expect(r.firstAtMs, lessThanOrEqualTo(40));
    });

    test('النافذة المتأخرة في العميل لا تقلب الاتجاه (توقّع غير حيّ يمرّر الغالب)', () {
      final r = _defendRun(_path([[0, 40, 8]]), 'down', live: false);
      expect(r.sent, ['down']);
    });

    test('اتجاه خاطئ صريح يُرسل عند الرفع فقط ثم يردّ الخادم', () {
      final r = _defendRun(_path([[40, 0, 8]]), 'down');
      expect(r.sent, ['right']);
    });
  });

  group('هامش التوقّع في العميل', () {
    test('الفتح المبكّر بمقدار goalballExpectationLeadMs لا يلمس نسبة الخادم', () {
      const interval = 1000.0;
      final opens = interval * (1 - goalballExpectedWindowRatio);
      expect(
        goalballExpectationIsLive(
            elapsedMs: opens - 1 + goalballExpectationLeadMs,
            intervalMs: interval),
        isTrue,
      );
      expect(
        goalballExpectationIsLive(
            elapsedMs: opens - goalballExpectationLeadMs - 1 + goalballExpectationLeadMs,
            intervalMs: interval),
        isFalse,
      );
    });
  });

  group('طولي وعرضي: المسافات فيزيائية لا نسبية للشاشة', () {
    for (final size in const [Size(360, 800), Size(800, 360), Size(320, 480), Size(1280, 800)]) {
      testWidgets('رمية بعد تحضير ${size.width.toInt()}x${size.height.toInt()}', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);
        final r = _Round();
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: GoalballGestureLayer(
                active: true,
                onHorizontalTouch: r.onPrepare,
                onGesture: r.onGesture,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        );
        final c = Offset(size.width / 2, size.height / 2);
        // تحضير 20px لليسار ثم 14px للأعلى فقط: لا حاجة للوصول لحافة الشاشة.
        final g = await tester.startGesture(c);
        await g.moveBy(const Offset(-20, 0));
        await g.moveBy(const Offset(0, -14));
        await g.up();
        expect(r.thrown, 'up');

        final r2 = _Round();
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: GoalballGestureLayer(
                active: true,
                onHorizontalTouch: r2.onPrepare,
                onGesture: r2.onGesture,
                child: const SizedBox.expand(),
              ),
            ),
          ),
        );
        final g2 = await tester.startGesture(c);
        await g2.moveBy(const Offset(-20, 0));
        await g2.moveBy(const Offset(14, 0));
        await g2.up();
        expect(r2.thrown, 'center');
      });
    }

    testWidgets('إصبع ثانٍ (قارئ الشاشة بإصبعين) لا يُفسد اللمسة الأولى', (tester) async {
      final r = _Round();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: GoalballGestureLayer(
              active: true,
              onHorizontalTouch: r.onPrepare,
              onGesture: r.onGesture,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      );
      final a = await tester.startGesture(const Offset(100, 300), pointer: 1);
      final b = await tester.startGesture(const Offset(180, 300), pointer: 2);
      await a.moveBy(const Offset(-20, 0));
      await b.moveBy(const Offset(0, -30)); // الإصبع الثاني لا يُحسب
      await a.moveBy(const Offset(0, -16));
      await a.up();
      await b.up();
      expect(r.thrown, 'up');
    });
  });
}
