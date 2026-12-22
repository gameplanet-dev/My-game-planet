import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/features/games/presentation/rps_gesture_layer.dart';

/// عقد إيماءات حجر ورقة مقص.
///
/// الحرجة هنا أن **الجهات الأربع كلها** تصل إلى اللعبة. كان السحب لأسفل
/// مُسقَطاً سابقاً، فلم يستطع اللاعب سماع تفاصيل الجولة الجارية إطلاقاً —
/// وهذا ما يحرسه هذا الملف.
void main() {
  testWidgets('سحب بإصبعين إلى اليمين يُرسل right (نتيجة المباراة)', (tester) async {
    final gestures = <String>[];
    await tester.pumpWidget(_layer(gestures.add));
    final origin = tester.getTopLeft(find.byType(RpsGestureLayer));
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
  });

  testWidgets('سحب بإصبعين إلى اليسار يُرسل left (الجولة والجولات المتبقية)', (
    tester,
  ) async {
    final gestures = <String>[];
    await tester.pumpWidget(_layer(gestures.add));
    final origin = tester.getTopLeft(find.byType(RpsGestureLayer));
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

  testWidgets('السحب بإصبع واحد إلى أعلى يُرسل up (النتيجة الرقمية)', (
    tester,
  ) async {
    final gestures = <String>[];
    await tester.pumpWidget(_layer(gestures.add));
    final origin = tester.getTopLeft(find.byType(RpsGestureLayer));
    final gesture = await tester.startGesture(
      origin + const Offset(100, 100),
      pointer: 31,
    );
    await gesture.moveBy(const Offset(0, -48));
    await gesture.up();
    await tester.pump();

    expect(gestures, <String>['up']);
  });

  // انحدار: السحب لأسفل كان يُسقَط في الطبقة فلا تصل الإيماءة للوحة اللعبة.
  testWidgets('السحب بإصبع واحد إلى أسفل يُرسل down (تفاصيل الجولة)', (
    tester,
  ) async {
    final gestures = <String>[];
    await tester.pumpWidget(_layer(gestures.add));
    final origin = tester.getTopLeft(find.byType(RpsGestureLayer));
    final gesture = await tester.startGesture(
      origin + const Offset(100, 60),
      pointer: 41,
    );
    await gesture.moveBy(const Offset(0, 48));
    await gesture.up();
    await tester.pump();

    expect(gestures, <String>['down']);
  });

  testWidgets('السحب بإصبعين إلى أسفل يُرسل down أيضاً (قارئ شاشة مفتوح)', (
    tester,
  ) async {
    final gestures = <String>[];
    await tester.pumpWidget(_layer(gestures.add));
    final origin = tester.getTopLeft(find.byType(RpsGestureLayer));
    final first = await tester.startGesture(
      origin + const Offset(60, 60),
      pointer: 51,
    );
    final second = await tester.startGesture(
      origin + const Offset(100, 72),
      pointer: 52,
    );
    await first.moveBy(const Offset(0, 44));
    await second.moveBy(const Offset(1, 12));
    await first.up();
    await second.up();
    await tester.pump();

    expect(gestures, <String>['down']);
  });

  testWidgets('الطبقة خاملة لا تُرسل أي إيماءة عندما تكون active=false', (
    tester,
  ) async {
    final gestures = <String>[];
    await tester.pumpWidget(_layer(gestures.add, active: false));
    final origin = tester.getTopLeft(find.byType(RpsGestureLayer));
    final gesture = await tester.startGesture(
      origin + const Offset(100, 100),
      pointer: 61,
    );
    await gesture.moveBy(const Offset(0, -48));
    await gesture.up();
    await tester.pump();

    expect(gestures, isEmpty);
  });
}

Widget _layer(ValueChanged<String> onGesture, {bool active = true}) =>
    MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 240,
            height: 220,
            child: RpsGestureLayer(
              active: active,
              onGesture: onGesture,
              child: const SizedBox.expand(),
            ),
          ),
        ),
      ),
    );
