import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('two-to-four player limit and survival rules use the same UI contestant count', () {
    final source = File(
      'lib/src/features/games/imported/clash-of-geniuses/room_actions.dart',
    ).readAsStringSync();
    expect(source, contains('validateClashStartContestants'));
    expect(source, contains('clashStartingLivesForRounds'));
    expect(source, contains('if (totalContestants < 2)'));
    expect(source, contains('if (totalContestants > 4)'));
    expect(source, isNot(contains('if (totalContestants < 1)')));
    expect(source, contains('تتناسب أرواح البقاء مع عدد الأسئلة'));
    expect(source, contains('جولات الحسم'));
  });
}
