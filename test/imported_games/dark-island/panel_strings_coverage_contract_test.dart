import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';

/// عقد تغطية نصوص جزيرة الظلام: **كل مفتاح يُمرَّر إلى `text(...)` له ترجمة**.
///
/// **لماذا هذا الملف، وقد وُجد `localization_layout_contract_test.dart`؟**
/// لأن ذاك مصدره **المعجم**: يفحص المفاتيح المُدرَجة ويشهد أنها مترجمة. فهو
/// **أعمى عن مفتاح مستعمل في الكود وغائب عن المعجم**، لأن الغائب لا يراه أصلاً.
/// والمطابقة في `AppStrings.text` حرفية مع سقوط إلى العربية:
///
/// ```dart
/// final value = _catalog[_languageCode]?[arabic] ?? arabic;
/// ```
///
/// فمفتاح ناقص = **اللاعب يسمع العربية وهو يظنّ أنه اختار الإنجليزية**، بلا خطأ
/// بناء ولا اختبار فاشل ولا استثناء. وهذا صنف العطل الذي بُني عليه المشروع.
///
/// **والدليل على أن الثغرة حقيقية لا نظرية:** وُجد بهذا الفحص مفتاح
/// `تم إيقاف اللعبة مؤقتاً من قبل المالك` (سطر ١٧٤١ في `game_panel.dart`) —
/// إعلان **حالة الإيقاف المؤقت**، أي في اللحظة التي طلبها المالك صراحةً —
/// **غائباً عن المعاجم الثلاثة كلها**، بينما جيرانه في الملف مترجمون. فلاعب
/// الإنجليزية كان يسمع العربية في منتصف مباراة موقوفة. أُضيفت الترجمات الثلاث،
/// وهذا الملف يمنع عودته ويمنع مثيله في أي مفتاح آخر من الملفين.
///
/// **ولماذا فحص مصدري لا سلوكي؟** لأن رفع اللوحة يستدعي مشغّل صوت حقيقياً في
/// `flutter test`. فما يُقاس: **تغطية المفاتيح**، لا نطقٌ فعلي.
///
/// **والحارس يقيس على النصّ المشطوب:** التعليقات تُستبدل بفراغ مع حفظ الأسطر،
/// لأن الملف **يشرح مفاتيحه في تعليقات تذكر نصوصها حرفاً**، فمسحٌ خام يجدها
/// هناك ويشهد بالسلامة كاذباً (وهو عطل وقع فعلاً في حارس آخر في هذا المشروع).
const moduleFiles = <String>[
  'lib/src/features/games/imported/dark-island/game_panel.dart',
  'lib/src/features/games/imported/dark-island/room_actions.dart',
];

const targetLanguages = <String>['en', 'fr', 'es'];

/// يستبدل محتوى التعليقات بفراغ **مع حفظ المواضع وأسطر السطور**.
String maskComments(String source) {
  final chars = source.split('');
  var state = 'code';
  var i = 0;
  while (i < chars.length) {
    final c = chars[i];
    final n = i + 1 < chars.length ? chars[i + 1] : '';
    switch (state) {
      case 'code':
        if (c == '/' && n == '/') {
          chars[i] = ' ';
          chars[i + 1] = ' ';
          state = 'line';
          i += 2;
          continue;
        }
        if (c == '/' && n == '*') {
          chars[i] = ' ';
          chars[i + 1] = ' ';
          state = 'block';
          i += 2;
          continue;
        }
        if (c == "'") {
          state = 'string';
        }
        i += 1;
        continue;
      case 'line':
        if (c == '\n') {
          state = 'code';
          i += 1;
          continue;
        }
        chars[i] = ' ';
        i += 1;
        continue;
      case 'block':
        if (c == '*' && n == '/') {
          chars[i] = ' ';
          chars[i + 1] = ' ';
          state = 'code';
          i += 2;
          continue;
        }
        if (c != '\n') chars[i] = ' ';
        i += 1;
        continue;
      default: // string
        if (c == r'\') {
          i += 2;
          continue;
        }
        if (c == "'") {
          state = 'code';
        }
        i += 1;
        continue;
    }
  }
  return chars.join();
}

/// يقرأ نصّاً واحداً بدءاً من علامة تنصيص، ويُرجع (القيمة، الموضع التالي).
(String, int) readLiteral(String source, int quoteIndex) {
  final buffer = StringBuffer();
  var i = quoteIndex + 1;
  while (i < source.length) {
    final c = source[i];
    if (c == r'\') {
      final next = i + 1 < source.length ? source[i + 1] : '';
      if (next == 'n') {
        buffer.write('\n');
      } else if (next == 't') {
        buffer.write('\t');
      } else {
        buffer.write(next);
      }
      i += 2;
      continue;
    }
    if (c == "'") return (buffer.toString(), i + 1);
    buffer.write(c);
    i += 1;
  }
  return (buffer.toString(), i);
}

/// مفاتيح `text(...)` العربية في ملف واحد، مع رقم السطر.
///
/// **والدمج بلا `+`:** نصوص Dart المتجاورة تُدمج تلقائياً، فمُستخرِج يشترط
/// المُعامِل `+` يتوقّف عند القطعة الأولى ويعطي «مفتاحاً» بطول سطر واحد —
/// قياس كاذب وقع فعلاً أثناء كتابة هذا الملف.
Map<String, int> keysInFile(String path) {
  final raw = File(path).readAsStringSync();
  final source = maskComments(raw);
  final lineOf = <int>[];
  for (var i = 0; i < source.length; i++) {
    if (source[i] == '\n') lineOf.add(i);
  }
  int lineAt(int position) {
    var count = 1;
    for (final offset in lineOf) {
      if (offset < position) {
        count += 1;
      } else {
        break;
      }
    }
    return count;
  }

  final found = <String, int>{};
  final callPattern = RegExp(r'text\s*\(');
  for (final match in callPattern.allMatches(source)) {
    var cursor = match.end;
    // القفز فوق الوسائط غير النصّية: نبحث عن أول علامة تنصيص داخل النداء.
    final limit = source.length;
    while (cursor < limit && source[cursor] != "'" && source[cursor] != ')') {
      cursor += 1;
    }
    if (cursor >= limit || source[cursor] != "'") continue;
    final parts = <String>[];
    var keyStart = cursor;
    while (cursor < limit) {
      while (cursor < limit && RegExp(r'\s').hasMatch(source[cursor])) {
        cursor += 1;
      }
      if (cursor >= limit || source[cursor] != "'") break;
      if (parts.isEmpty) keyStart = cursor;
      final (value, next) = readLiteral(source, cursor);
      parts.add(value);
      cursor = next;
    }
    final key = parts.join();
    if (key.isEmpty) continue;
    if (!RegExp(r'[\u0600-\u06FF]').hasMatch(key)) continue;
    found.putIfAbsent(key, () => lineAt(keyStart));
  }
  return found;
}

void main() {
  final perFile = <String, Map<String, int>>{
    for (final path in moduleFiles) path: keysInFile(path),
  };
  final allKeys = <String, int>{
    for (final entry in perFile.entries)
      for (final key in entry.value.keys) key: entry.value[key]!,
  };

  group('تغطية نصوص جزيرة الظلام', () {
    test('الاستخراج يرى المفاتيح فعلاً (ضابط موجب)', () {
      // **بلا هذا الضابط يمرّ الفحص على صفر مفاتيح** ويشهد بالسلامة عن عقد لا
      // وجود له — وهو صنف «الأداة العمياء» الذي وقع في هذا المشروع.
      for (final entry in perFile.entries) {
        expect(
          entry.value.length,
          greaterThan(20),
          reason: 'استخرجت ${entry.value.length} مفتاحاً فقط من ${entry.key} '
              '— تغيّر شكل النداء أو صار الملف بلا نصوص.',
        );
      }
    });

    test('كل مفتاح عربي في الملفين له ترجمة في en/fr/es', () {
      final missing = <String>[];
      for (final key in allKeys.keys) {
        final line = allKeys[key];
        for (final code in targetLanguages) {
          final translated = AppStrings.forLanguageCode(code).text(key);
          if (translated == key) {
            missing.add('$code ← سطر $line: «${key.replaceAll('\n', '⏎')}»');
          }
        }
      }
      expect(
        missing,
        isEmpty,
        reason: 'مفاتيح تسقط إلى العربية بصمت (تُقرأ عربية في لغة أجنبية):\n'
            '${missing.join('\n')}',
      );
    });

    test('لا ترجمة تحمل حروفاً عربية (لا ترجمة جزئية)', () {
      final arabic = RegExp(r'[\u0600-\u06FF]');
      final mixed = <String>[];
      for (final key in allKeys.keys) {
        for (final code in targetLanguages) {
          final translated = AppStrings.forLanguageCode(code).text(key);
          if (translated != key && arabic.hasMatch(translated)) {
            mixed.add('$code: «${translated.replaceAll('\n', '⏎')}»');
          }
        }
      }
      expect(mixed, isEmpty, reason: 'ترجمات مختلطة اللسان:\n${mixed.join('\n')}');
    });
  });
}
