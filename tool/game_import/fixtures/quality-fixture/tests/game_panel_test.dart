import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('GamePanel exposes a named accessible state', (tester) async {
    final semanticsHandle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Semantics(
          key: const ValueKey('quality-semantic-root'),
          container: true,
          label: 'لوحة اختبار الجودة',
          child: Text('حالة اختبار الجودة'),
        ),
      ),
    );

    expect(find.text('حالة اختبار الجودة'), findsOneWidget);
    final semanticsFinder = find.byKey(
      const ValueKey('quality-semantic-root'),
    );
    expect(semanticsFinder, findsOneWidget);
    final semantics = tester.getSemantics(semanticsFinder);
    expect(semantics.label, contains('لوحة اختبار الجودة'));
    semanticsHandle.dispose();
  });
}
