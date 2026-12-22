// v9: كل IconButton في ملفّي غرفة كرة الهدف ومركز الإدارة له تسمية
// (tooltip ⇒ Semantics label لقارئ الشاشة) بالعربية والإنجليزية والإسبانية
// والفرنسية. الأزرار الخمسة التي كانت بلا تسمية: ثلاثة أزرار إغلاق في حوار
// إعدادات مباراة كرة الهدف، وزرّا «مسح البحث» في مركز الإدارة.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';

const _files = [
  'lib/src/features/rooms/presentation/room_detail/room_detail_goalball.dart',
  'lib/src/features/admin/presentation/admin_center_screen.dart',
];

/// (رقم السطر، نص الكتلة) لكل `IconButton(...)` بمطابقة الأقواس.
List<(int, String)> _iconButtons(String source) {
  final out = <(int, String)>[];
  for (final m in RegExp(r'IconButton(?:\.\w+)?\(').allMatches(source)) {
    var depth = 1;
    var i = m.end;
    while (depth > 0 && i < source.length) {
      if (source[i] == '(') depth++;
      if (source[i] == ')') depth--;
      i++;
    }
    out.add((
      '\n'.allMatches(source.substring(0, m.start)).length + 1,
      source.substring(m.start, i),
    ));
  }
  return out;
}

void main() {
  for (final path in _files) {
    test('كل IconButton في $path له tooltip', () {
      final source = File(path).readAsStringSync();
      final buttons = _iconButtons(source);
      expect(buttons, isNotEmpty);
      final unlabeled = [
        for (final (line, block) in buttons)
          if (!block.contains('tooltip:')) line,
      ];
      expect(unlabeled, isEmpty, reason: 'أزرار أيقونة بلا تسمية في الأسطر $unlabeled');
    });
  }

  test('أزرار الإغلاق الثلاثة في حوار إعدادات المباراة تحمل «إغلاق»', () {
    final source = File(_files[0]).readAsStringSync();
    final closeButtons = _iconButtons(source)
        .where((b) => b.$2.contains('Icons.close'))
        .toList();
    expect(closeButtons.length, greaterThanOrEqualTo(3));
    for (final (line, block) in closeButtons) {
      expect(block.contains("text('إغلاق')"), isTrue, reason: 'السطر $line');
    }
  });

  test('زرّا مسح البحث في مركز الإدارة يحملان «مسح البحث»', () {
    final source = File(_files[1]).readAsStringSync();
    final clears = _iconButtons(source)
        .where((b) => b.$2.contains('Icons.clear'))
        .toList();
    expect(clears.length, 2);
    for (final (line, block) in clears) {
      expect(block.contains("text('مسح البحث')"), isTrue, reason: 'السطر $line');
    }
  });

  test('«إغلاق» و«مسح البحث» مترجمان في اللغات الأربع (لا سقوط إلى العربية)', () {
    final arabic = RegExp(r'[\u0600-\u06FF]');
    for (final key in ['إغلاق', 'مسح البحث']) {
      for (final lang in ['en', 'es', 'fr']) {
        final value = AppStrings.forLanguageCode(lang).text(key);
        expect(value.isNotEmpty && !arabic.hasMatch(value), isTrue,
            reason: '$key في $lang = "$value"');
      }
      expect(AppStrings.forLanguageCode('ar').text(key), key);
    }
  });
}
