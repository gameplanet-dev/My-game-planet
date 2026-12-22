// **عقد الإيقاع بين العميل والخادم لكرة الهدف.**
//
// القاعدة التي وُلد منها هذا الملف: **رقم في ملفين يتباعد حتماً.** إيقاع الكرة
// معرَّف في `agora_token_worker/src/goalball_tempo.js`، والعميل يحتاج الأرقام
// نفسها في ثلاثة مواضع: قائمة المراحل في `audio_feedback_service.dart`،
// والاحتياطيات في `goalball_match.dart` و`room_detail_goalball.dart`، ومسار
// الملف الصوتي المبني من اسم المرحلة.
//
// **والتباعد هنا ليس تجميلاً بل عطل مسموع:**
//  - مرحلة يرسلها الخادم ولا ملف لها في العميل ⇒ يسقط التشغيل إلى الصوت
//    الاحتياطي، فتختلف المدة المسموعة عن المُعلنة وتتزحزح نافذة الصدّ.
//  - احتياطي في العميل أبطأ من أي مرحلة ⇒ حقل ناقص يمدّد الرمية ويؤخّر
//    نافذة التوقّع التي بُنيت على المدة.
//  - ملف أطول من اسم مرحلته ⇒ يُسمع الصوت بعد لحظة الحسم فيبدو الصد مرفوضاً.
//
// **الفحص يشتقّ من ملف الخادم نفسه** لا من قائمة منسوخة في الاختبار — وإلا
// لصار الاختبار نسخة ثالثة تتباعد بدورها (وهو الدرس نفسه الذي جعل
// `tool/goalball_logic_check.dart` يستورد المنطق بدل نسخه).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// يقرأ جدول الإيقاع من ملف الخادم — **المصدر السلطوي**.
///
/// يُقرأ نصّاً لا باستيراد (فلا يمكن استيراد JavaScript في Dart)، ولهذا
/// تُفحَص العلامات نفسها التي يستعملها الملف حتى يبقى الربط حقيقيّاً.
String _tempoSource() {
  final file = File('agora_token_worker/src/goalball_tempo.js');
  expect(
    file.existsSync(),
    isTrue,
    reason: 'ملف إيقاع الخادم غير موجود — مسار الجذر تغيّر أو حُذف الملف',
  );
  return file.readAsStringSync();
}

/// يستخرج قيمة عددية من تصدير مُسمّى في ملف الخادم.
double _exportedNumber(String source, String name) {
  final match = RegExp('export const $name\\s*=\\s*([0-9.]+)').firstMatch(source);
  expect(match, isNotNull, reason: 'التصدير `$name` غير موجود في goalball_tempo.js');
  return double.parse(match!.group(1)!);
}

/// يستخرج مصفوفة المراحل من ملف الخادم.
List<double> _exportedStages(String source) {
  final match =
      RegExp(r'export const ballSoundTempoStagesMs\s*=\s*\[([^\]]*)\]')
          .firstMatch(source);
  expect(match, isNotNull, reason: '`ballSoundTempoStagesMs` غير موجود أو ليس مصفوفة');
  return match!
      .group(1)!
      .split(',')
      .map((part) => double.parse(part.trim()))
      .toList();
}

/// يستخرج مفاتيح `throwSoundDurationMs` (أسماء المراحل).
List<double> _durationKeys(String source) {
  final block = RegExp(
    r'export const throwSoundDurationMs\s*=\s*\{([\s\S]*?)\n\};',
  ).firstMatch(source);
  expect(block, isNotNull, reason: '`throwSoundDurationMs` غير موجود');
  final keys = RegExp(r'^\s*([0-9]+)\s*:', multiLine: true)
      .allMatches(block!.group(1)!)
      .map((m) => double.parse(m.group(1)!))
      .toList();
  return keys;
}

void main() {
  group('إيقاع كرة الهدف: العميل يطابق الخادم', () {
    late String tempo;
    late List<double> stages;

    setUp(() {
      tempo = _tempoSource();
      stages = _exportedStages(tempo);
    });

    test('الجدول هو ما طلبه اللاعب: 1000 · 900 · 850 · 800', () {
      // الطلب بالنصّ: «الكرة الأبطأ فقط بـ1000 ميلي ثانية، والثانية 900،
      // والثالثة 850، والأخيرة 800 وليس 700».
      expect(stages, [1000, 900, 850, 800]);
    });

    test('المرحلة الأخيرة 800 لا 700 — وهو نصّ الطلب', () {
      expect(stages.last, 800);
      expect(
        stages.contains(700),
        isFalse,
        reason: 'مرحلة 700 يجب أن تكون قد زالت مع القص الجديد',
      );
    });

    test('البطء الابتدائي والأرضية مطابقان لطرفي الجدول', () {
      expect(
        _exportedNumber(tempo, 'initialBallSoundIntervalMs'),
        stages.first,
        reason: 'البطء الابتدائي يجب أن يساوي أبطأ مرحلة',
      );
      expect(
        _exportedNumber(tempo, 'minimumBallSoundIntervalMs'),
        stages.last,
        reason: 'الأرضية يجب أن تساوي أسرع مرحلة',
      );
    });

    test('كل مرحلة أسرع من سابقتها والفروق تدرّج لا قفزة', () {
      for (var i = 1; i < stages.length; i++) {
        expect(
          stages[i],
          lessThan(stages[i - 1]),
          reason: 'المرحلة $i يجب أن تكون أسرع من سابقتها',
        );
        expect(
          stages[i - 1] - stages[i],
          lessThanOrEqualTo(100),
          reason: 'فرق ${stages[i - 1] - stages[i]}ms بين مرحلتين — قفزة لا تدرّج',
        );
      }
    });

    test('مدد الملفات تساوي أسماء مراحلها لكل جهة', () {
      // ملف أطول من رقمه يمدّد الرمية عن زمنها المُعلن، وأقصر يقطعها قبل
      // انتهاء نافذة الصدّ التي وعدنا بها اللاعب.
      for (final stage in stages) {
        final block = RegExp(
          '\\b${stage.toInt()}\\s*:\\s*\\{([^}]*)\\}',
        ).firstMatch(tempo);
        expect(block, isNotNull, reason: 'لا مدد مكتوبة للمرحلة $stage');
        for (final direction in ['up', 'down', 'center']) {
          final m = RegExp(
            '$direction\\s*:\\s*([0-9.]+)',
          ).firstMatch(block!.group(1)!);
          expect(m, isNotNull, reason: 'مدى $direction ناقص في مرحلة $stage');
          expect(
            double.parse(m!.group(1)!),
            stage,
            reason:
                'مدة $direction في مرحلة $stage يجب أن تساوي اسم المرحلة',
          );
        }
      }
    });

    test('مفاتيح المدد هي المراحل نفسها — لا مفتاح ميت ولا مرحلة بلا مدة', () {
      expect(
        _durationKeys(tempo).toSet(),
        stages.toSet(),
        reason: 'مفتاح بلا مرحلة يعني مدى ميتة، ومرحلة بلا مفتاح تعني مرمية بلا مدة',
      );
    });

    test('قائمة مراحل العميل في audio_feedback_service تطابق الخادم', () {
      // القائمة تُبنى من المسار: `goalball_throw_${direction}_${stage}_stereo`
      // ويُختار **أقرب** مرحلة. فمرحلة خادمية غير موجودة في قائمة العميل
      // تُقرَّب إلى جارة لها، فيُشغَّل ملف بزمن مختلف عن المُعلن.
      final service = File('lib/src/core/audio/audio_feedback_service.dart')
          .readAsStringSync();
      final match = RegExp(
        r'const stages = \[([^\]]*)\];',
        multiLine: true,
      ).firstMatch(service);
      expect(match, isNotNull, reason: 'قائمة `stages` غير موجودة في خدمة الصوت');
      final clientStages = match!
          .group(1)!
          .split(',')
          .map((part) => double.parse(part.trim()))
          .toList();
      expect(
        clientStages,
        stages,
        reason: 'قائمة مراحل العميل تباعدت عن `ballSoundTempoStagesMs` في الخادم',
      );
    });

    test('كل ملف صوتي يحتاجه العميل موجود فعلاً — ٣ جهات × ٤ مراحل', () {
      for (final direction in ['up', 'down', 'center']) {
        for (final stage in stages) {
          final path =
              'assets/audio/games/goalball/'
              'goalball_throw_${direction}_${stage.toInt()}_stereo.wav';
          expect(
            File(path).existsSync(),
            isTrue,
            reason: 'الملف مفقود — سيُسمع الصوت الاحتياطي بمدة مختلفة عن المُعلنة',
          );
        }
      }
    });

    test('ملفات المراحل القديمة زالت — لا ملف بلا مرحلة تحيل إليه', () {
      for (final direction in ['up', 'down', 'center']) {
        for (final oldStage in [1500, 1300, 1200, 700]) {
          final path =
              'assets/audio/games/goalball/'
              'goalball_throw_${direction}_${oldStage}_stereo.wav';
          expect(
            File(path).existsSync(),
            isFalse,
            reason: 'ملف المرحلة القديمة $oldStage باقٍ — يُنفخ حجم التطبيق بلا مستعمل',
          );
        }
      }
    });

    test('الاحتياطيات في العميل تساوي البطء الابتدائي الخادمي', () {
      // احتياطي أبطأ من أي مرحلة يمدّد الرمية عند غياب الحقل، فيؤخّر نافذة
      // الصدّ ونافذة التوقّع معاً — أي عطل اتساق لا مجرد رقم بائت.
      final initial = _exportedNumber(tempo, 'initialBallSoundIntervalMs');
      final initialInt = initial.toInt();

      final model =
          File('lib/src/shared/models/goalball_match.dart').readAsStringSync();
      expect(
        RegExp(
          "parseDouble\\(data\\['ballSoundIntervalMs'\\],\\s*$initialInt\\)",
        ).hasMatch(model),
        isTrue,
        reason: 'احتياطي النموذج يجب أن يكون $initialInt',
      );

      final goalball = File(
        'lib/src/features/rooms/presentation/room_detail/room_detail_goalball.dart',
      ).readAsStringSync();
      expect(
        RegExp(
          "event\\.data\\['ballSoundIntervalMs'\\] as num\\?\\)\\?\\.toDouble\\(\\) \\?\\? $initialInt",
        ).hasMatch(goalball),
        isTrue,
        reason: 'احتياطي حدث thrown يجب أن يكون $initialInt',
      );
    });

    test('مسارات الاحتياطي في خدمة الصوت تشير إلى مرحلة موجودة', () {
      final service = File('lib/src/core/audio/audio_feedback_service.dart')
          .readAsStringSync();
      for (final direction in ['center', 'up', 'down']) {
        final match = RegExp(
          'goalball_throw_${direction}_([0-9]+)_stereo\\.wav',
        ).firstMatch(service);
        expect(
          match,
          isNotNull,
          reason: 'لا مسار احتياطي لجهة $direction في خدمة الصوت',
        );
        final stage = double.parse(match!.group(1)!);
        expect(
          stages.contains(stage),
          isTrue,
          reason:
              'مسار الاحتياطي لجهة $direction يشير إلى مرحلة $stage غير موجودة في الجدول',
        );
      }
    });

    test('نسبة نافذة الصدّ تُقرأ من الخادم لا تُنسخ — العقد واحد', () {
      // كانت مكرّرة يدوياً في `game_bots.js` (0.70) مقابل (0.50) في الخادم،
      // فصار البوت لا يصدّ الكرة السريعة أبداً. الحارس هنا يثبّت أن المصدر واحد.
      //
      // **والقيمة 0.40 مثبّتة هنا حرفيًّا عن قصد:** غرض هذا السطر أن يُلاحَظ
      // تغيير الرقم في الخادم، لا أن يمرّ بلا أثر. وصار 0.40 بطلب المالك الصريح:
      // النافذة في آخر 40% من صوت الرمية، أي بعد 60% من بدايته. **ومرآة العميل نفسها لا تُفحص هنا** بل في
      // `test/goalball_window_contract_test.dart`، ومعه حدّا النافذة: ألا تفتح
      // قبل منتصف الصوت، وألا تنزل عن الأرضية.
      expect(_exportedNumber(tempo, 'defenseWindowRatio'), 0.40);
      final bots = File('agora_token_worker/src/game_bots.js').readAsStringSync();
      expect(
        bots.contains("from './goalball_tempo.js'"),
        isTrue,
        reason: 'ملف البوتات يجب أن يستورد الإيقاع بدل كتابة النسبة يدوياً',
      );
      expect(
        bots.contains('defenseWindowRatio'),
        isTrue,
        reason: 'ملف البوتات يجب أن يستعمل النسبة المستوردة',
      );
    });
  });
}
