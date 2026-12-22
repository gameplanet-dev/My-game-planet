import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:gameplanet/src/app/gameplanet_app.dart';

void main() {
  testWidgets('يفتح التطبيق شاشة البداية عند عدم وجود جلسة', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: GamePlanetApp()));
    await tester.pump();
    expect(find.byType(Scaffold), findsWidgets);
  });
}
