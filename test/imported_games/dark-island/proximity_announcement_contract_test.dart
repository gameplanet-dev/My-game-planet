import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';

String _readSrcWithParts(String path) {
  final main = File(path).readAsStringSync();
  final dir = path.substring(0, path.lastIndexOf('/') + 1);
  final buf = StringBuffer(main);
  for (final m in RegExp("^part '([^']+)';", multiLine: true).allMatches(main)) {
    buf
      ..writeln()
      ..write(File(dir + m.group(1)!).readAsStringSync());
  }
  return buf.toString();
}

/// عقد **إعلان اقتراب الحارس** في جزيرة الظلام.
///
/// ---
/// **العطل الذي وُلد منه هذا الملف، ومقيسٌ على القرص:**
///
/// الميزة كانت مبنية **حتى ٣ أمتار فقط**. ثلاثة مقاطع
/// (`guardian_distance_10m` · `_8m` · `_5m`) و`guardian_far_cue` كانت على
/// القرص **بلا مرجع واحد في الكود**، بينما `guardian_engagement_3m` يعمل.
/// والأثر في اللعبة: اللاعب الكفيف يسمع خطوة الحارس «قريبة أو بعيدة»
/// (`guardianStepProfile`، حدّه ١٠ أمتار) ثم يقفز الحكم إلى الاشتباك عند ٣ —
/// **بلا شيء بينهما**. أي أنه لا يعرف أن الخطر يقترب إلا في اللحظة التي صار
/// فيها الاشتباك واقعاً.
///
/// **فالنصف الأول من الإصلاح في `match.js`** (كشف عبور النطاق وبثّ الحدث)،
/// **والنصف الثاني هنا** (ربط الصوت والنطق). وفحصُ نصفٍ وحده يشهد للآخر
/// بالسلامة كاذباً: حدثٌ يُبثّ ولا صوت له = صمت، وصوتٌ بلا حدث = ملف ميت.
///
/// ---
/// **ولماذا يُفحص المصدر ولا يُشغَّل الإعلان؟** رفعُ اللوحة يستدعي مشغّل صوت
/// حقيقيّاً ومقبساً يُغذّيها، وكلاهما غير متاح في `flutter test` (في هذا
/// المشروع: `flutter test` المباشر يفشل أصلاً). فما يُقاس: **الربط والتغطية**،
/// لا نطقٌ فعلي — وهذا ما يمكن قياسه بصدق.
///
/// **والمسح على النصّ المشطوب:** التعليقات تُستبدل بفراغ **مع حفظ الأسطر**،
/// لأن الملف **يشرح مفاتيحه في تعليقات تذكر نصوصها حرفاً** — ومسحٌ خام يجدها
/// هناك ويشهد بالسلامة كاذباً.
const moduleFiles = <String>[
  'lib/src/features/games/imported/dark-island/game_panel.dart',
  'lib/src/features/games/imported/dark-island/room_actions.dart',
];

/// المقاطع الأربعة التي كانت معزولة، وموضع كل واحد من السلّم.
const proximityAssets = <String>[
  'guardian_distance_10m.wav',
  'guardian_distance_8m.wav',
  'guardian_distance_5m.wav',
  'guardian_far_cue.wav',
];

const proximityKeys = <String>[
  'تحذير: الحارس يقترب، {distance} أمتار',
  'الحارس يبتعد، {distance} أمتار',
  'الحارس يبتعد',
];

const targetLanguages = <String>['en', 'fr', 'es'];

final arabic = RegExp(r'[\u0600-\u06FF]');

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
        if (c == "'") state = 'string';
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
      default:
        if (c == r'\') {
          i += 2;
          continue;
        }
        if (c == "'") state = 'code';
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

/// كل قيم `key:` في ملف واحد، مع دمج النصوص المتجاورة.
///
/// **والدمج بلا `+`:** نصوص Dart المتجاورة تُدمج تلقائياً، ومُستخرِج يشترط
/// المُعامِل `+` يعطي «مفتاحاً» بطول سطر واحد — قياس كاذب.
List<String> recordKeys(String path) {
  final source = maskComments(_readSrcWithParts(path));
  final found = <String>[];
  final pattern = RegExp(r'key\s*:');
  for (final match in pattern.allMatches(source)) {
    var cursor = match.end;
    while (cursor < source.length && ' \t\r\n'.contains(source[cursor])) {
      cursor += 1;
    }
    if (cursor >= source.length || source[cursor] != "'") continue;
    final parts = <String>[];
    while (cursor < source.length) {
      while (cursor < source.length && ' \t\r\n'.contains(source[cursor])) {
        cursor += 1;
      }
      if (cursor >= source.length || source[cursor] != "'") break;
      final (value, next) = readLiteral(source, cursor);
      parts.add(value);
      cursor = next;
    }
    if (parts.isNotEmpty) found.add(parts.join());
  }
  return found;
}

String panelSource() =>
    moduleFiles.map((path) => _readSrcWithParts(path)).join('\n');

/// النصّ من `signature` إلى أول قوس مُغلق في العمود نفسه (`\n  }`).
///
/// **ولماذا لا يُبحث في الملف كله؟** لأن هذا الحارس **سقط في هذا الفخّ فعلاً**:
/// كُتب أولاً `contains("'guardian_proximity'")` على المصدر كلّه، فمرّ الفحص
/// **وحالة النصّ وحدها موجودة** — أي أنه شهد بالسلامة لربط صوتي محذوف. والدرس
/// المقيس: **`contains` على الملف كله يقيس وجود النصّ لا موضعه**، والنصّ نفسه
/// يظهر في موضعين مختلفين لهما وظيفتان مختلفتان.
String bodyOf(String source, String signature) {
  final start = source.indexOf(signature);
  if (start < 0) return '';
  final end = source.indexOf('\n  }', start);
  return end < 0 ? source.substring(start) : source.substring(start, end);
}

/// كتلة خريطة «حدث ← أصل صوتي» وحدها.
String assetMapBlock(String source) {
  const signature = 'final asset = switch (event.name) {';
  final start = source.indexOf(signature);
  if (start < 0) return '';
  final end = source.indexOf('\n    };', start);
  return end < 0 ? source.substring(start) : source.substring(start, end);
}

/// **والعنوان يحمل نوع الإرجاع لا الاسم وحده** لأن الاسم يظهر أولاً في **موضع
/// النداء** (`final text = _eventText(event);`)، و`indexOf` تلتقط أول مطابقة —
/// فتُقتطع كتلة لا تحتوي حالة واحدة، **ويفشل الفحص على كود سليم** (وهو ما وقع
/// فعلاً هنا). والبحث بنوع الإرجاع يقع على التعريف وحده.
const eventTextSignature = '}) _eventText(';

void main() {
  group('الحدث مربوط بصوت — لا صمت بعد بثّ', () {
    test('الحدث مذكور في خريطة الأصول الصوتية', () {
      // **ولا يُقنع أن يكون الاسم في الملف.** الاسم يظهر أيضاً في حالة النصّ
      // (`case 'guardian_proximity'`)، فالبحث في الملف كله يمرّ **وربطُ الصوت
      // محذوف** — وهو بالضبط ما كشفه الفحص بعد كتابة الحارس أول مرة.
      final block = assetMapBlock(maskComments(panelSource()));
      expect(block, isNotEmpty, reason: 'كتلة خريطة الأصول لم تُستخرج — الاستخراج معطوب');
      expect(
        block,
        contains("'guardian_proximity'"),
        reason: 'الحدث يُبثّ من الخادم ولا أصل صوتي له ⇒ يُسمع صمتٌ مكان التحذير',
      );
    });

    test('الأربعة المقاطع المعزولة صارت مربوطة بالاسم', () {
      final body = bodyOf(maskComments(panelSource()), 'String? _proximityAsset');
      expect(body, isNotEmpty, reason: 'دالة اختيار المقطع لم تُستخرج');
      for (final asset in proximityAssets) {
        expect(
          body,
          contains(asset),
          reason: '$asset على القرص وبلا مرجع في الكود — ملف ميت',
        );
      }
    });

    test('والمقاطع الأربعة موجودة فعلاً على القرص', () {
      // **والفحص من الطرفين مقصود:** ربطُ اسم غير موجود على القرص يُنتج
      // استثناءً صامتاً في المشغّل (أو لا صوت)، وهو أسوأ من عدم الربط لأنه
      // يبدو إصلاحاً. والقراءة من القرص هي الفرق بين «كُتب الاسم» و«يُسمع».
      const root = 'assets/audio/games/dark-island';
      for (final asset in proximityAssets) {
        expect(
          File('$root/$asset').existsSync(),
          isTrue,
          reason: '$root/$asset مربوط في الكود وغير موجود على القرص',
        );
      }
    });

    test('والمقطع يعود null لنطاق لا مقطع له — لا مسار مخترع', () {
      final body = bodyOf(maskComments(panelSource()), 'String? _proximityAsset');
      expect(
        body,
        contains('_ => null'),
        reason: 'نطاق غير معروف يجب أن يعطي null لا مساراً مخترعاً',
      );
    });
  });

  group('الحدث مربوط بنصّ — لا صوت بلا معلومة', () {
    test('حالة نصّ لحدث الاقتراب موجودة', () {
      final body = bodyOf(maskComments(panelSource()), eventTextSignature);
      expect(body, isNotEmpty, reason: 'دالة النصّ لم تُستخرج');
      expect(
        body,
        contains("case 'guardian_proximity'"),
        reason: 'صوتٌ بلا نصّ لا يقول للاعب كم بقي من مسافة',
      );
    });

    test('النصّ يقرأ حقلي الخادم الفعليين: band وkind', () {
      // الخادم يُرسل `{userId, kind, band, distance}` من
      // `broadcastProximityNotices` في `match.js`. وقراءة حقل غير مرسل تُعطي
      // `null` دائماً ⇒ صمتٌ دائم لا يظهر في أي فحص آخر.
      final body = bodyOf(maskComments(panelSource()), eventTextSignature);
      expect(body, contains("data['band']"), reason: 'النطاق لا يُقرأ');
      expect(body, contains("data['kind']"), reason: 'اتجاه الاقتراب لا يُقرأ');
    });

    test('الاتجاهان مفصولان: اقتراب وابتعاد بنصّين مختلفين', () {
      final body = bodyOf(maskComments(panelSource()), eventTextSignature);
      expect(body, contains("== 'retreat'"), reason: 'الابتعاد لا نصّ له');
      expect(
        body,
        contains('يقترب'),
        reason: 'الاقتراب لا نصّ له — وهو المقصود من الميزة كلها',
      );
    });

    test('وخارج السلّم يُعلن الابتعاد بلا رقم — لا رقم منقضٍ', () {
      // النطاق `null` معناه تجاوز ١٠ أمتار، ولا رقم يُقال. والنطق برقم منقضٍ
      // أكذب من عدم النطق به.
      final body = bodyOf(maskComments(panelSource()), eventTextSignature);
      expect(
        body,
        contains('الحارس يبتعد'),
        reason: 'حالة الخروج من السلّم بلا نصّ',
      );
    });
  });

  group('النصوص مترجمة في اللغات الثلاث', () {
    for (final code in targetLanguages) {
      test('اللغة $code: المفاتيح الثلاثة مترجمة بلا حروف عربية', () {
        final strings = AppStrings.forLanguageCode(code);
        final problems = <String>[];
        for (final key in proximityKeys) {
          final value = strings.text(key);
          if (value.trim().isEmpty) {
            problems.add('«$key» قيمة فارغة');
          } else if (arabic.hasMatch(value)) {
            problems.add('«$key» سقطت إلى العربية');
          }
        }
        expect(problems, isEmpty, reason: problems.join('\n'));
      });
    }

    test('وموضع {distance} محفوظ في الترجمتين ذواتي الرقم', () {
      // لو حُذف `{distance}` من ترجمة، بقيت الجملة بلا رقم — ويُسمع التحذير
      // بلا مسافة، وهو نصف المعلومة.
      final placeholder = RegExp(r'\{(\w+)\}');
      final problems = <String>[];
      for (final key in proximityKeys.where((k) => k.contains('{distance}'))) {
        for (final code in targetLanguages) {
          final value = AppStrings.forLanguageCode(code).text(key);
          if (!placeholder.allMatches(value).any((m) => m.group(1) == 'distance')) {
            problems.add('$code: «$key» فقدت {distance}');
          }
        }
      }
      expect(problems, isEmpty, reason: problems.join('\n'));
    });
  });

  group('حارس عام: كل مفتاح في سجلّ الإعلان له ترجمة', () {
    test('لا مفتاح عربي في `key:` يسقط إلى العربية في لغة أجنبية', () {
      // **وهذه ثغرة كانت قائمة في الحارس الآخر.** `panel_strings_coverage_contract_test`
      // يمسح نداءات `text(...)` وحدها، ومفاتيحُ هذا الملف تُحمل في **سجلّات**
      // (`key: '…'`) وتُحلّ في `_announceKey` عبر `AppStrings.text(key)` — فهي
      // **غير مرئية له**. أي أن لاعب الإنجليزية كان يمكن أن يسمع العربية في
      // إعلان اقتراب الحارس بلا خطأ بناء ولا اختبار فاشل. والمسح هنا للسجلّات.
      final problems = <String>[];
      var checked = 0;
      for (final path in moduleFiles) {
        for (final key in recordKeys(path)) {
          if (!arabic.hasMatch(key)) continue;
          checked += 1;
          for (final code in targetLanguages) {
            final value = AppStrings.forLanguageCode(code).text(key);
            if (value.trim().isEmpty || arabic.hasMatch(value)) {
              problems.add('$code: «$key»');
            }
          }
        }
      }
      expect(
        checked,
        greaterThan(30),
        reason: 'المسح لم يجد مفاتيح — الاستخراج معطوب فيشهد بالسلامة كاذباً',
      );
      expect(problems, isEmpty, reason: problems.join('\n'));
    });
  });
}
