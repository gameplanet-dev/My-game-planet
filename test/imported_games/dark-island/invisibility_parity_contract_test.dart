import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/features/games/imported/dark-island/panel_rules.dart';

/// **تكافؤ شرط الاختفاء بين العميل والخادم — شرطٌ واحد في ثلاثة مواضع.**
///
/// **العطل المقيس كان تفاوتاً ثلاثياً في القاعدة الواحدة:**
///
/// | الموضع | الشرط قبل الإصلاح |
/// |---|---|
/// | `makeCards` (الخادم — المنح) | `phase >= 4 \|\| runnerCount <= 1` |
/// | `useInvisibility` (الخادم — التنفيذ) | `phase >= 4` |
/// | `game_panel.dart` (العميل — الإرسال) | `phase >= 4 \|\| runnerCount == 1` |
/// | `panel_rules.dart` (العميل — التلميح) | `runnerCount == 1 \|\| phase >= 4` |
///
/// أي أن الخادم **يمنح** الهارب الوحيد بطاقةً في المراحل ١–٣، والواجهة
/// **تلمّح** له بها و**تُرسلها**، ثم **يرفضها** الخادم بـ`card_not_available`.
/// واللاعب الكفيف لا يرى بطاقةً غائبة ليكتشف التناقض: يسمع وعداً ثم رفضاً في
/// الفعل نفسه، فيظنّ أن التحكم عطل.
///
/// **والمرجع ليس الرأي بل `RULES.ar.md`:** §3 «يستخدم بطاقة الإنقاذ فورًا في
/// المراحل الأولى والثانية والثالثة، ويستخدم بطاقة الاختفاء فورًا للهارب في
/// المرحلتين الرابعة والخامسة»، و§7 «يملك الهارب بطاقة اختفاء واحدة في المرحلة
/// الرابعة وواحدة في المرحلة الخامسة، **ولا يملكها في المراحل الأولى والثانية
/// والثالثة**». ولا يستثني النصّ هارباً وحيداً في موضع واحد.
///
/// **ولماذا فحص مصدري لا سلوكي؟** لأن الخادم JavaScript والعميل Dart، فلا اختبار
/// واحد يشغّل الاثنين. فالمقيس هنا **نصّ الشرط في الموضعين** — وهو ما يفترق
/// فعلاً عند أول تعديل. والسلوك مغطّى في `agora_token_worker/test/.../`
/// (`attack_lock_and_alarm_slot_test` و`bot_visibility_and_reconnect_test`)،
/// وفي `panel_rules` بالدوال النقيّة أدناه.
///
/// **والتعليقات تُنزع قبل أي مسح نصّي.** هذا الملف نفسه يشرح الشرط القديم
/// بالحرف، و`match.js` يشرحه في تعليق مطوّل — فمسحٌ خام يجد «runnerCount == 1»
/// في **الشرح** ويشهد ببقاء العطل. (وهو فخّ سقط فيه أكثر من حارس في هذا
/// المستودع.)
void main() {
  /// يُزيل تعليقات `//` و`/* */` مع إبقاء الأسطر — للـDart والـJavaScript معاً.
  String stripComments(String source) {
    final withoutBlocks = source.replaceAll(
      RegExp(r'/\*[\s\S]*?\*/'),
      '',
    );
    return withoutBlocks
        .split('\n')
        .map((line) {
          final index = line.indexOf('//');
          return index < 0 ? line : line.substring(0, index);
        })
        .join('\n');
  }

  String read(String path) => stripComments(File(path).readAsStringSync());

  /// يُرجع جسم دالة من المصدر بموازنة الأقواس — لا بأول `}` بعد التوقيع.
  String bodyOf(String source, String signature) {
    final start = source.indexOf(signature);
    expect(start, isNot(-1), reason: 'لم أجد `$signature` في المصدر');
    var depth = 0;
    var opened = false;
    for (var i = start; i < source.length; i++) {
      final char = source[i];
      if (char == '{') {
        depth++;
        opened = true;
      } else if (char == '}') {
        depth--;
        if (opened && depth == 0) return source.substring(start, i + 1);
      }
    }
    fail('لم أجد نهاية `$signature`');
  }

  /// السطر الذي يحمل مفتاحاً معيّناً داخل جسم دالة.
  String lineWith(String body, String needle) {
    final line = body
        .split('\n')
        .firstWhere((item) => item.contains(needle), orElse: () => '');
    expect(line, isNotEmpty, reason: 'لا سطر يحمل `$needle`');
    return line;
  }

  const matchPath = 'agora_token_worker/src/imported_games/dark-island/match.js';
  const panelPath = 'lib/src/features/games/imported/dark-island/game_panel.dart';
  const rulesPath = 'lib/src/features/games/imported/dark-island/panel_rules.dart';

  group('القاعدة النقيّة (العميل): البطاقة تتبع المرحلة وحدها', () {
    for (final phase in [1, 2, 3]) {
      test('هارب وحيد — المرحلة $phase: إنقاذ لا اختفاء', () {
        expect(
          darkIslandGestureHintKey(
            gesture: 'up',
            mode: 'attack',
            role: 'runner',
            phase: phase,
            runnerCount: 1,
          ),
          'attack:rescue',
          reason: 'النصّ (RULES §3) يمنح الإنقاذ في المراحل ١–٣ بلا استثناء '
              'هارب وحيد — والتلميح يتبع النصّ لا الرغبة',
        );
      });
    }

    for (final phase in [4, 5]) {
      test('هارب وحيد — المرحلة $phase: اختفاء', () {
        expect(
          darkIslandGestureHintKey(
            gesture: 'up',
            mode: 'attack',
            role: 'runner',
            phase: phase,
            runnerCount: 1,
          ),
          'attack:invisibility',
        );
      });
    }

    test('عدد الهاربين لا يغيّر المفتاح في أي مرحلة (١–٥)', () {
      for (var phase = 1; phase <= 5; phase++) {
        for (final count in [1, 2, 3]) {
          expect(
            darkIslandGestureHintKey(
              gesture: 'up',
              mode: 'attack',
              role: 'runner',
              phase: phase,
              runnerCount: count,
            ),
            phase >= 4 ? 'attack:invisibility' : 'attack:rescue',
            reason: 'المرحلة $phase بعدد $count هارباً — البطاقة للمرحلة وحدها',
          );
        }
      }
    });

    test('الحارس يبقى على الاختفاء في المراحل كلها', () {
      for (var phase = 1; phase <= 5; phase++) {
        expect(
          darkIslandGestureHintKey(
            gesture: 'up',
            mode: 'attack',
            role: 'guardian',
            phase: phase,
            runnerCount: 1,
          ),
          'attack:invisibility',
        );
      }
    });
  });

  group('الخادم: المنح والتنفيذ على الشرط نفسه', () {
    late String match;

    setUpAll(() => match = read(matchPath));

    test('المنح (`makeCards`): الاختفاء للمرحلة ٤+ لا لعدد الهاربين', () {
      final cards = bodyOf(match, 'function makeCards(');
      final line = lineWith(cards, 'invisibility:');
      expect(
        line,
        contains('phase >= 4'),
        reason: 'منح البطاقة لا يتبع المرحلة',
      );
      expect(
        line,
        isNot(contains('runnerCount')),
        reason: 'منح البطاقة يتبع عدد الهاربين — وهذا هو التفاوت الأصلي',
      );
    });

    test('المنح (`makeCards`): الإنقاذ يبقى للمراحل ١–٣ مع رفيق', () {
      final cards = bodyOf(match, 'function makeCards(');
      final line = lineWith(cards, 'rescue:');
      // **وهذا ليس تفاوتَاً بل قاعدة أخرى:** بطاقة الإنقاذ **تُنقذ هارباً
      // آخر** (RULES §7)، فمن لا رفيق له لا بطاقة له. والتلميح يبقى «إنقاذ»
      // اتباعاً للنصّ، والنصّ نفسه يشرح غياب الهدف عند الاستعمال.
      expect(line, contains('phase < 4'));
      expect(line, contains('runnerCount > 1'));
    });

    test('التنفيذ (`useInvisibility`): المرحلة وحدها، بلا عدد هاربين', () {
      final body = bodyOf(match, 'useInvisibility(player) {');
      expect(body, contains('this.game.phase >= 4'));
      expect(
        body,
        isNot(contains('runnerCount')),
        reason: 'شرط التنفيذ يقرأ عدد الهاربين — فيفترق عن المنح والتلميح',
      );
    });
  });

  group('العميل: الإرسال والتلميح على الشرط نفسه', () {
    test('اللوحة ترسل `useInvisibility` بشرط المرحلة وحده', () {
      final panel = read(panelPath);
      final body = bodyOf(panel, "case 'up':");
      // **الشرط الحاكم للإرسال:** الدور هارب **و** المرحلة ٤+.
      expect(
        body.replaceAll(RegExp(r'\s+'), ' '),
        contains("_snapshot.role == 'runner' && _snapshot.phase >= 4) { "
            '_client.useInvisibility();'),
        reason: 'إرسال الاختفاء لم يعد محكوماً بالمرحلة وحدها',
      );
      // **ولا يعود الشرط القديم:** `|| runnerCount == 1` كان يُرسل بطاقةً
      // يرفضها الخادم دائماً في المراحل ١–٣.
      expect(
        body.replaceAll(RegExp(r'\s+'), ' '),
        isNot(contains('runnerCount == 1)')),
        reason: 'عاد شرط «الهارب الوحيد» إلى مسار الإرسال',
      );
    });

    test('قاعدة التلميح في `panel_rules` بلا عدد هاربين في الشرط', () {
      // **والفحص على الملف كله لا على جسم الدالة:** موازنة الأقواس تبدأ من
      // `{` معاملات الدالة (`required int phase, …`) فتنتهي عنده — أي أنها
      // تُرجع **التوقيع** لا الجسم، وهو قياس كاذب يمرّ على أي عطل. والسطر
      // المقصود فريد في هذا الملف، فالمسح الكامل أدقّ.
      final rules = read(rulesPath);
      expect(
        rules,
        contains(
          "return phase >= 4 ? 'attack:invisibility' : 'attack:rescue';",
        ),
        reason: 'التلميح لم يعد يتبع المرحلة وحدها',
      );
      expect(
        rules,
        isNot(contains('runnerCount == 1')),
        reason: 'شرط التلميح يقرأ عدد الهاربين — فيفترق عن الخادم',
      );
    });
  });

  group('المرجع: نصّ القواعد يحمل الشرطين', () {
    test('RULES §7 ينصّ على الاختفاء في ٤ و٥ ونفيه في ١–٣', () {
      final rules = File('docs/imported_games/dark-island/RULES.ar.md')
          .readAsStringSync();
      expect(rules, contains('بطاقة اختفاء واحدة في المرحلة الرابعة'));
      expect(rules, contains('ولا يملكها في المراحل الأولى والثانية والثالثة'));
    });

    test('RULES §3 ينصّ على الإنقاذ في ١–٣ والاختفاء في ٤–٥', () {
      final rules = File('docs/imported_games/dark-island/RULES.ar.md')
          .readAsStringSync();
      expect(rules, contains('بطاقة الإنقاذ فورًا في المراحل الأولى والثانية والثالثة'));
      expect(rules, contains('بطاقة الاختفاء فورًا للهارب في المرحلتين الرابعة والخامسة'));
    });
  });
}
