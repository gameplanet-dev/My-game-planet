// سكربت تحقّق يُشغَّل من سطر الأوامر: الطبع على stdout هو مُخرَجه المقصود،
// فقاعدة `avoid_print` موجَّهة لشيفرة الإنتاج لا لأداة مخرجاتها هي الطبع.
// ignore_for_file: avoid_print
/// فحص نصوص مباراة حجر ورقة مقص — يستورد `AppStrings` الحقيقي ولا ينسخ منطقه.
///
/// ## موقع هذا الفحص بين الحرّاس
///
/// ثلاثة حرّاس يحرسون النصوص، وكلٌّ منها أعمى عمّا يراه الآخر:
///
/// | الحارس | يسأل عن | أعمى عن |
/// |---|---|---|
/// | `audit_missing_keys.py` | نصّ **داخل `.text`** هل له مفتاح؟ | نصّ خارج `.text` تماماً |
/// | `rps_strings_audit.py` | نصّ **معروض** هل يمرّ بـ`.text`؟ | مفتاح غائب عن المعجم |
/// | هذا الملف | نصّ داخل `.text` **بوسيط شرطي** هل له مفتاح؟ | ما سبق |
///
/// والسطر الأخير هو سبب وجود هذا الملف: `audit_missing_keys.py` يشترط أن
/// تلي `.text(` سلسلةٌ **مباشرة**، فلا يرى `text(isMe ? 'أ' : 'ب')`. وهذه
/// الصيغة مستعملة في هذه اللعبة في مواضع الفوز والخسارة.
///
// ignore_for_file: invalid_use_of_visible_for_testing_member

// **لماذا هذا التجاهل صريح؟** لأن هذا الملف **حارس** لا شيفرة إنتاج: يقرأ
// `AppStrings.catalog` في القسم ٧ ليتأكد ألّا قيمة عربية تسرّبت إلى معجم
// لاتيني. والوصول إلى المعجم الخام هو غرضه، فارتفاع التحذير عنه كان يُنتج
// ‏`flutter analyze` برمز خروج ١ دائماً — وهو ما يجعل فحص الجاهزية قبل
// النشر يقول «فشل فحص محلي» بلا عطل حقيقي. فالتجاهُل يوثّق القرار بدل أن
// يُبقيه تحذيراً مؤقتاً يُقرأ كعطل.
///
/// ## ولماذا لا `flutter test`
/// معطّل في هذه البيئة (التفصيل في `run_flutter_script.sh`). يُشغَّل بـ:
///   bash tool/run_flutter_script.sh tool/rps_strings_check.dart
library;

import 'dart:io';

import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/core/l10n/strings/rps_match.dart';

const List<String> _rpsFiles = <String>[
  'lib/src/features/games/imported/rock-paper-scissors/game_panel.dart',
  'lib/src/features/games/imported/rock-paper-scissors/room_actions.dart',
  'lib/src/features/games/imported/rock-paper-scissors/game_live_client.dart',
];

const List<String> _languages = <String>['en', 'fr', 'es'];

/// يحلّ محلّ كل استيفاء `$x` أو `${...}` عند فحص العربية.
///
/// ومحرف من منطقة الاستعمال الخاصّ لا `\u0000`: لأن `\0` نصّي في المصدر
/// يُفكّ هروبه إلى المحرف نفسه، فيلتبس بالموضع المحايد ويُفسد المقارنة.
const String _hole = '\uE000';

/// رموز الهروب كما تفكّها Dart.
const Map<String, String> _escapes = <String, String>{
  'n': '\n',
  'r': '\r',
  't': '\t',
  'f': '\f',
  'b': '\b',
  'v': '\v',
  '0': '\u0000',
  '\\': '\\',
  "'": "'",
  '"': '"',
  r'$': r'$',
};

/// يفكّ رموز الهروب في نصّ مقروء من المصدر.
///
/// **ولماذا يلزم:** التقطيع يقرأ المحارف كما هي في الملف، فالنصّ المتعدّد
/// الأسطر يخرج وفيه `\` ثم `n` حرفين — بينما مفتاح المعجم يحمل سطراً جديداً
/// حقيقياً. فالمقارنة تفشل على كل نصّ متعدّد الأسطر بلا هذا الفكّ، وهي
/// القاعدة لا الاستثناء في نصوص هذه اللعبة.
String _unescape(String raw) {
  final out = StringBuffer();
  var index = 0;
  while (index < raw.length) {
    final char = raw[index];
    if (char == '\\' && index + 1 < raw.length) {
      final following = raw[index + 1];
      out.write(_escapes[following] ?? following);
      index += 2;
      continue;
    }
    out.write(char);
    index++;
  }
  return out.toString();
}

int _passed = 0;
int _failed = 0;

void _check(String label, bool condition, [String? detail]) {
  if (condition) {
    _passed++;
    print('  [OK  ] $label');
  } else {
    _failed++;
    print('  [FAIL] $label');
    if (detail != null) print('         ⟵ $detail');
  }
}

void _section(String title) {
  print('');
  print('── $title ──');
}

/// الحروف العربية — أي واحدة منها في قيمة لغة لاتينية = ترجمة ناقصة.
final RegExp _arabic = RegExp(r'[\u0600-\u06FF]');

String _display(String value) {
  var shown = value.replaceAll(_hole, '⟨…⟩');
  // الأسطر الجديدة تُطوى لتقرير سطريّ واحد.
  shown = shown.replaceAll('\n', r'\n').replaceAll('\r', r'\r');
  return shown.length <= 60 ? shown : '${shown.substring(0, 60)}…';
}

/// سلسلة نصّية في المصدر: مداها، ومحتواها **بقناع** خالٍ من الاستيفاء.
class _Span {
  _Span(this.start, this.end, this.masked);

  final int start;
  final int end;
  final String masked;
}

bool _isIdentChar(String char) {
  final code = char.codeUnitAt(0);
  final isDigit = code >= 0x30 && code <= 0x39;
  final isUpper = code >= 0x41 && code <= 0x5A;
  final isLower = code >= 0x61 && code <= 0x7A;
  return isDigit || isUpper || isLower || char == '_';
}

/// يتجاوز `{...}` متوازنة ابتداءً من القوس، ويعيد ما بعد الإغلاق.
int _skipInterpolation(String source, int index) {
  var depth = 0;
  final length = source.length;
  while (index < length) {
    final char = source[index];
    if (char == '{') {
      depth++;
    } else if (char == '}') {
      depth--;
      if (depth == 0) return index + 1;
    } else if (char == "'" || char == '"') {
      final quote = char;
      index++;
      while (index < length) {
        if (source[index] == '\\') {
          index += 2;
          continue;
        }
        if (source[index] == quote) break;
        index++;
      }
    }
    index++;
  }
  return index;
}

/// كل السلاسل النصّية في المصدر — **بتقطيع حقيقي لا بنمط**.
///
/// ولماذا لا `RegExp("'([^']*)'")`: هذا النمط يخرج عن التزامن على القوالب
/// المتداخلة (`'${AppStrings.of(context).text('س')} $x، '`)، فيقرأ علامة
/// إغلاق السلسلة الداخلية بدايةً لسلسلة وهمية تبتلع ما بعدها — وتلك المواضع
/// هي بالضبط حيث تختبئ الفواصل العربية الثابتة. فالتقطيع هنا يقرأ الاستيفاء
/// ويقفز فوقه، ويستبدله بمحرف محايد فلا يُحسب عربيّ **مترجَم** عربيّاً حرّاً.
List<_Span> _scanStrings(String source) {
  final out = <_Span>[];
  var index = 0;
  final length = source.length;
  while (index < length) {
    final char = source[index];
    if (char == '/' && index + 1 < length) {
      final following = source[index + 1];
      if (following == '/') {
        final newline = source.indexOf('\n', index);
        index = newline < 0 ? length : newline + 1;
        continue;
      }
      if (following == '*') {
        final closing = source.indexOf('*/', index + 2);
        index = closing < 0 ? length : closing + 2;
        continue;
      }
    }
    if (char == "'" || char == '"') {
      final quote = char;
      final start = index;
      var cursor = index + 1;
      final buffer = StringBuffer();
      while (cursor < length) {
        final current = source[cursor];
        if (current == '\\') {
          buffer.write(source.substring(cursor, cursor + 2));
          cursor += 2;
          continue;
        }
        if (current == quote) break;
        if (current == '\$' && cursor + 1 < length) {
          final following = source[cursor + 1];
          if (following == '{') {
            buffer.write(_hole);
            cursor = _skipInterpolation(source, cursor + 1);
            continue;
          }
          if (_isIdentChar(following)) {
            buffer.write(_hole);
            cursor++;
            while (cursor < length && _isIdentChar(source[cursor])) {
              cursor++;
            }
            continue;
          }
        }
        buffer.write(current);
        cursor++;
      }
      out.add(_Span(start, cursor + 1, buffer.toString()));
      index = cursor + 1;
      continue;
    }
    index++;
  }
  return out;
}

/// يدمج السلاسل المتجاورة كما تفعل Dart: `'أ' 'ب'` = `'أب'`.
///
/// الشرط أن تكون الفجوة **فراغاً محضاً** — فوجود فاصلة أو معامل يعني أن
/// السلاسل منفصلة، ودمجها يُنشئ نصّاً لا وجود له.
List<_Span> _mergeAdjacent(String source, List<_Span> spans) {
  final merged = <_Span>[];
  for (final span in spans) {
    if (merged.isNotEmpty) {
      final previous = merged.last;
      if (source.substring(previous.end, span.start).trim().isEmpty) {
        merged[merged.length - 1] =
            _Span(previous.start, span.end, previous.masked + span.masked);
        continue;
      }
    }
    merged.add(span);
  }
  return merged;
}

/// مدى كل نداء `.text(` — بمطابقة الأقواس، مع القفز فوق السلاسل.
List<List<int>> _callRanges(String source, List<_Span> spans) {
  final ranges = <List<int>>[];
  final call = RegExp(r'(?:\.(?:text|errorText)|AppStrings\.of\([^)]*\)\.text)\s*\(');
  for (final match in call.allMatches(source)) {
    var index = match.end - 1;
    var depth = 0;
    while (index < source.length) {
      var jumped = false;
      for (final span in spans) {
        if (span.start == index) {
          index = span.end;
          jumped = true;
          break;
        }
      }
      if (jumped) continue;
      if (index >= source.length) break;
      final char = source[index];
      if (char == '(') {
        depth++;
      } else if (char == ')') {
        depth--;
        if (depth == 0) break;
      }
      index++;
    }
    ranges.add(<int>[match.start, index]);
  }
  return ranges;
}

bool _inside(int position, List<List<int>> ranges) {
  for (final range in ranges) {
    if (position >= range[0] && position <= range[1]) return true;
  }
  return false;
}

/// كل نصّ عربي يُمرَّر فعلاً إلى `.text(` في ملفات اللعبة.
Set<String> _keysUsedInSource() {
  final keys = <String>{};
  for (final path in _rpsFiles) {
    final file = File(path);
    if (!file.existsSync()) {
      print('  (تحذير) ملف غير موجود: $path');
      continue;
    }
    final source = file.readAsStringSync().replaceAll('\r\n', '\n');
    final raw = _scanStrings(source);
    final ranges = _callRanges(source, raw);
    for (final span in _mergeAdjacent(source, raw)) {
      final key = _unescape(span.masked);
      if (!_arabic.hasMatch(key)) continue;
      if (!_inside(span.start, ranges)) continue;
      keys.add(key);
    }
  }
  return keys;
}

void main() {
  const template = 'الجولة {round}: اختر حركتك! (متبقي {seconds} ث)';
  const params = {'round': '3', 'seconds': '7'};

  _section('١. استبدال الوسم في القالب العربي (السؤال الحاسم)');

  final ar = AppStrings.forLanguageCode('ar').text(template, params);
  _check('العربية: الوسم يُستبدل', !ar.contains('{'), 'الناتج: $ar');
  _check('العربية: القيمة الأولى حاضرة', ar.contains('3'), 'الناتج: $ar');
  _check('العربية: القيمة الثانية حاضرة', ar.contains('7'), 'الناتج: $ar');

  final arNoParams = AppStrings.forLanguageCode('ar').text(template);
  _check(
    'العربية: بلا معاملات يبقى الوسم حرفياً (وهذا مقصود)',
    arNoParams.contains('{round}'),
    'الناتج: $arNoParams',
  );

  _section('٢. القالب نفسه في اللغات الثلاث');

  for (final code in _languages) {
    final value = AppStrings.forLanguageCode(code).text(template, params);
    _check('$code: مترجم فعلًا', value != template && !_arabic.hasMatch(value),
        'الناتج: $value');
    _check('$code: الوسم يُستبدل', !value.contains('{'), 'الناتج: $value');
  }

  _section('٣. مفتاح غير موجود يسقط إلى العربية (سلوك مقصود)');

  final missing = AppStrings.forLanguageCode('en').text('نصّ ليس في المعجم');
  _check('السقوط إلى العربية يعمل', missing == 'نصّ ليس في المعجم',
      'الناتج: $missing');

  _section('٤. وسوم متكرّرة وقيم تشبه وسومًا');

  final repeated = AppStrings.forLanguageCode('en').text(
    'الجولة {round} — مبارزتك ضد {opponent}.',
    {'round': '2', 'opponent': 'Bot'},
  );
  _check(
    'وسمان مختلفان في قالب واحد',
    repeated.contains('2') && repeated.contains('Bot'),
    'الناتج: $repeated',
  );

  final bracesInValue = AppStrings.forLanguageCode('en').text(
    'الجولة {round}',
    {'round': '{notAParam}'},
  );
  _check(
    'قيمة تحوي وسمًا لا تُعاد معالجتها (تمريرة واحدة)',
    bracesInValue.contains('{notAParam}'),
    'الناتج: $bracesInValue',
  );

  final extra = AppStrings.forLanguageCode('en').text(
    'الجولة {round}',
    {'round': '1', 'unused': 'x'},
  );
  _check('معامل زائد لا يُفسد الناتج', extra.contains('1'), 'الناتج: $extra');

  _section('٥. كل مفتاح تستعمله اللعبة له ترجمة في اللغات الثلاث');

  final used = _keysUsedInSource();
  print('  مفاتيح عربية مارّة بـ`.text` في ملفات اللعبة: ${used.length}');
  print('');

  final untranslated = <String, List<String>>{};
  for (final key in used) {
    final absent = <String>[];
    for (final code in _languages) {
      final value = AppStrings.forLanguageCode(code).text(key);
      if (value == key || _arabic.hasMatch(value)) absent.add(code);
    }
    if (absent.isNotEmpty) untranslated[key] = absent;
  }

  _check(
    'لا مفتاح يسقط إلى العربية في en/fr/es',
    untranslated.isEmpty,
    untranslated.isEmpty
        ? null
        : 'ناقص: ${untranslated.length} مفتاحاً',
  );

  for (final entry in untranslated.entries) {
    print('         «${_display(entry.key)}»  →  ${entry.value.join(", ")}');
  }

  _section('٦. كل مفتاح في معجم المباراة يترجم فعلًا');

  final declared = rpsMatchArKeys.toList();
  final broken = <String>[];
  for (final key in declared) {
    for (final code in _languages) {
      final value = AppStrings.forLanguageCode(code).text(key);
      if (value == key || _arabic.hasMatch(value)) {
        broken.add('$key → $code');
      }
    }
  }
  _check(
    'معجم المباراة: ${declared.length} مفتاحاً كلها مترجمة',
    broken.isEmpty,
    broken.isEmpty ? null : 'مكسور: ${broken.take(3).join(" · ")}',
  );

  _section('٧. لا قيمة عربية في أي معجم لاتيني (فحص شامل للمعجم)');

  for (final code in _languages) {
    final catalog = AppStrings.catalog[code] ?? const <String, String>{};
    final leaking = catalog.entries
        .where((e) => _arabic.hasMatch(e.value))
        .map((e) => e.key)
        .toList();
    _check(
      '$code: ${catalog.length} مفتاحاً بلا قيمة عربية',
      leaking.isEmpty,
      leaking.isEmpty ? null : 'أمثلة: ${leaking.take(3).join(" · ")}',
    );
  }

  print('');
  print('=' * 66);
  print('  النتيجة: $_passed نجحاً · $_failed فشلاً');
  print('=' * 66);

  if (_failed > 0) {
    throw StateError('RPS_STRINGS_TESTS_FAILED');
  }
}
