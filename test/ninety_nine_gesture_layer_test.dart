import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/features/games/presentation/ninety_nine_gesture_layer.dart';

void main() {
  testWidgets(
    'سحب قارئ الشاشة بإصبعين إلى اليمين يعلن المجموع حتى لو تحرك إصبع أقل',
    (tester) async {
      final gestures = <String>[];
      await tester.pumpWidget(_layer(gestures.add));
      final origin = tester.getTopLeft(find.byType(NinetyNineGestureLayer));
      final first = await tester.startGesture(
        origin + const Offset(50, 100),
        pointer: 11,
      );
      final second = await tester.startGesture(
        origin + const Offset(90, 112),
        pointer: 12,
      );
      await first.moveBy(const Offset(72, 2));
      await second.moveBy(const Offset(13, 1));
      await first.up();
      await second.up();
      await tester.pump();

      expect(gestures, <String>['right']);
    },
  );

  testWidgets('سحب قارئ الشاشة بإصبعين إلى اليسار يعلن النتائج مع رفع متتابع', (
    tester,
  ) async {
    final gestures = <String>[];
    await tester.pumpWidget(_layer(gestures.add));
    final origin = tester.getTopLeft(find.byType(NinetyNineGestureLayer));
    final first = await tester.startGesture(
      origin + const Offset(150, 100),
      pointer: 21,
    );
    final second = await tester.startGesture(
      origin + const Offset(118, 112),
      pointer: 22,
    );
    await first.moveBy(const Offset(-58, 0));
    await second.moveBy(const Offset(-14, 2));
    await second.up();
    await first.up();
    await tester.pump();

    expect(gestures, <String>['left']);
  });

  testWidgets('السحب الأحادي يبقى متاحاً عند غياب قارئ الشاشة', (tester) async {
    final gestures = <String>[];
    await tester.pumpWidget(_layer(gestures.add));
    final origin = tester.getTopLeft(find.byType(NinetyNineGestureLayer));
    final gesture = await tester.startGesture(
      origin + const Offset(100, 100),
      pointer: 31,
    );
    await gesture.moveBy(const Offset(0, -48));
    await gesture.up();
    await tester.pump();

    expect(gestures, <String>['up']);
  });
}

Widget _layer(ValueChanged<String> onGesture) => MaterialApp(
  home: Scaffold(
    body: Center(
      child: SizedBox(
        width: 240,
        height: 220,
        child: NinetyNineGestureLayer(
          active: true,
          onGesture: onGesture,
          child: const SizedBox.expand(),
        ),
      ),
    ),
  ),
);
