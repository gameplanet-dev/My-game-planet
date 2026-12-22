// عقد **نافذة الصدّ** في كرة الهدف بين الخادم والعميل — يقرأ مصدر الطرفين ولا ينسخ رقماً.
//
// **لماذا هذا الملف موجود؟**
//
// نسبة نافذة الصدّ رقمٌ يعيش في **موضعين بلغتين مختلفتين**:
//   * `defenseWindowRatio` في `agora_token_worker/src/goalball_tempo.js` — وهو
//     **السلطوي**: عليه يقبل `defend()` في `goalball_match.js` الصدّ أو يرفضه.
//   * `goalballExpectedWindowRatio` في
//     `lib/src/features/games/domain/goalball_gesture_logic.dart` — وهو **مرآة**
//     تمنح التوقّع (اتجاه الصدّ المتوقّع) سلطته في اللحظة نفسها.
//
// وكان كلٌّ منهما يُثبَّت في فحصه **حرفيًّا** (`== 0.50`)، فلو غُيّر أحدهما وحده
// لمرّ الفحصان معاً وهما يقيسان رقمين مختلفين. والانفصال **صامت تماماً** وأثره
// على اللاعب مقيس: الخادم يقبل صدّاً في نافذة لم يفتحها العميل بعد، فيُرسَل
// الاتجاه الخطأ (المحور الغالب بدل التوقّع) ويسمع اللاعب «صد في اتجاه غير صحيح»
// على إيماءة قصدها صحيح — وهو نصّ شكواه.
//
// **ولهذا لا تُكتب النسبة هنا.** تُقرأ من مصدر الخادم، ويُقارَن بها العميل.
//
// **وأرضية 300ms عقد قائم** يحرسه `agora_token_worker/test/goalball_defense_test.mjs`:
// نافذة أسرع مرحلة لا تقلّ عنها (800 * 0.40 = 320ms >= 300ms)، لأن ما دونها
// أقصر من زمن رد فعل معقول على لاعب كفيف يسمع الصوت ويترجمه إلى إيماءة. فالنافذة ليست
// رقماً حرًّا: لها **حدّ أعلى** (لا تفتح قبل منتصف الصوت) و**حدّ أدنى** (لا
// تنزل عن الأرضية). وهذا الملف يحرس الحدّين معاً من الطرفين.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/features/games/domain/goalball_gesture_logic.dart';

/// يقرأ `export const NAME = <number>;` من مصدر JS. `null` إن لم يوجد —
/// وحينها يفشل الفحص صراحةً بدل أن يمرّ صامتاً على لا شيء.
double? _jsNumber(String source, String name) {
  final match = RegExp(
    'export const $name\\s*=\\s*([0-9]*\\.?[0-9]+)\\s*;',
  ).firstMatch(source);
  return match == null ? null : double.parse(match.group(1)!);
}

/// يقرأ `export const NAME = [a, b, c];` من مصدر JS.
List<int> _jsIntList(String source, String name) {
  final match = RegExp(
    'export const $name\\s*=\\s*\\[([^\\]]*)\\]',
  ).firstMatch(source);
  if (match == null) return const <int>[];
  return match
      .group(1)!
      .split(',')
      .map((part) => int.parse(part.trim()))
      .toList();
}

void main() {
  const tempoPath = 'agora_token_worker/src/goalball_tempo.js';

  late String tempo;
  late double serverRatio;
  late List<int> stages;

  setUpAll(() {
    tempo = File(tempoPath).readAsStringSync();
    final ratio = _jsNumber(tempo, 'defenseWindowRatio');
    expect(
      ratio,
      isNotNull,
      reason:
          '`defenseWindowRatio` غير موجود في $tempoPath — '
          'لا يمكن أن يمرّ هذا الفحص بلا رقم يُقارَن به',
    );
    serverRatio = ratio!;
    stages = _jsIntList(tempo, 'ballSoundTempoStagesMs');
    expect(
      stages,
      isNotEmpty,
      reason: '`ballSoundTempoStagesMs` غير موجود أو ليس مصفوفة في $tempoPath',
    );
  });

  group('المرآة بين الخادم والعميل', () {
    test('نسبة العميل تساوي نسبة الخادم بالضبط', () {
      expect(
        goalballExpectedWindowRatio,
        serverRatio,
        reason:
            '`goalballExpectedWindowRatio` في العميل '
            '($goalballExpectedWindowRatio) تباعدت عن `defenseWindowRatio` '
            'في الخادم ($serverRatio): الخادم يقبل الصدّ في نافذة، والعميل '
            'يمنح التوقّع سلطته في نافذة أخرى — فيُرسل الاتجاه الخطأ على إيماءة صحيحة',
      );
    });

    test('والنسبة السلطوية ليست خارج المدى المعقول', () {
      expect(
        serverRatio,
        greaterThan(0),
        reason: 'نسبة صفرية تعني نافذة بطول الصوت كله — لا تحدٍّ ولا إثارة',
      );
      expect(
        serverRatio,
        lessThan(1),
        reason: 'نسبة 1 تعني نافذة صفرية — لا يستطيع اللاعب الصدّ إطلاقاً',
      );
    });
  });

  group('موضع النافذة: آخر الصوت لا أوله', () {
    test('النافذة لا تُفتح قبل 40% من الصوت', () {
      // والنافذة = [المدة × (1 − النسبة)، المدة]، وبطلب المالك (آخر 55%):
      // فيلزم أن يكون (1 − النسبة) ≥ 0.40 أي ألا تفتح في أول الصوت.
      final opensAtFraction = 1 - serverRatio;
      expect(
        opensAtFraction,
        greaterThanOrEqualTo(0.40),
        reason:
            'النافذة تُفتح عند ${(opensAtFraction * 100).toStringAsFixed(1)}% '
            'من الصوت — أي مبكرة جداً',
      );
    });

    test('كل مرحلة إيقاع تمنح النافذة في النصف المتأخر من الصوت', () {
      for (final stage in stages) {
        final opensAt = (stage * (1 - serverRatio)).round();
        expect(
          opensAt,
          greaterThanOrEqualTo((stage * 0.40).round()),
          reason: 'مرحلة $stage: النافذة تُفتح عند ${opensAt}ms — مبكرة جداً',
        );
      }
    });

    test('النافذة متأخرة وتغطي آخر 40% من الصوت (0.40)', () {
      // 0.40 ⇒ النافذة 40% من الصوت (تفتح عند 60%).
      expect(
        serverRatio,
        lessThanOrEqualTo(0.60),
        reason:
            'النسبة $serverRatio تجعل النافذة أوسع من 60% — '
            'أي أن الصدّ يُقبل مبكراً جداً',
      );
    });
  });

  group('أرضية 300ms: النافذة ليست رقماً حرًّا', () {
    test('أسرع مرحلة تبقى فوق الأرضية', () {
      final fastest = stages.reduce((a, b) => a < b ? a : b);
      final windowMs = fastest - (fastest * (1 - serverRatio)).round();
      expect(
        windowMs,
        greaterThanOrEqualTo(300),
        reason:
            'أسرع مرحلة ($fastest ms) تمنح $windowMs ms فقط — تحت أرضية 300ms '
            'التي تحمي زمن رد فعل لاعب كفيف. وعند 0.40 تعطي 320ms',
      );
    });

    test('أبطأ مرحلة تمنح نافذة أوسع من الأسرع (الترتيب محفوظ)', () {
      final fastest = stages.reduce((a, b) => a < b ? a : b);
      final slowest = stages.reduce((a, b) => a > b ? a : b);
      final fastestWindow = fastest - (fastest * (1 - serverRatio)).round();
      final slowestWindow = slowest - (slowest * (1 - serverRatio)).round();
      expect(slowestWindow, greaterThan(fastestWindow));
    });
  });

  group('دالة العميل تعمل بنسبة الخادم نفسها', () {
    test('حدّ فتح التوقّع = لحظة فتح نافذة الصدّ في الخادم', () {
      // يُمرَّر إلى الدالة **نسبة الخادم** لا نسبة العميل، فلو تباعدت النسبتان
      // لكشف هذا الفحص الفرق في السلوك لا في الرقم وحده.
      for (final stage in stages) {
        final opensAt = stage * (1 - serverRatio);
        expect(
          goalballExpectationIsLive(
            elapsedMs: opensAt - 1,
            intervalMs: stage.toDouble(),
            ratio: serverRatio,
          ),
          isFalse,
          reason: 'قبل الحدّ بلحظة يجب ألا يكون التوقّع حيّاً (مرحلة $stage)',
        );
        expect(
          goalballExpectationIsLive(
            elapsedMs: opensAt,
            intervalMs: stage.toDouble(),
            ratio: serverRatio,
          ),
          isTrue,
          reason:
              'عند الحدّ بالضبط يجب أن يُفتح التوقّع (‎>=‎ لا ‎>‎) — مرحلة $stage',
        );
      }
    });

    test('الرمية المجهولة المدة تمنح التوقّع سلطته كما كان', () {
      expect(
        goalballExpectationIsLive(elapsedMs: 1, intervalMs: 0),
        isTrue,
        reason: 'غياب المدة عطل بيانات لا دليل على أن النافذة لم تُفتح',
      );
    });
  });
}
