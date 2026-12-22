import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../tool/goalball_audio_contract_check.dart' as contract;

/// عقد **أصوات كرة الهدف** — المدد الحقيقية، ومرآتها في الكود، وترتيب التشغيل.
///
/// **عطلان حقيقيان وقعا هنا، ولم يكن لواحد منهما حارس:**
///
/// (١) **مدد بائتة.** `_goalballBlockSoundMs = 384` و`_goalballGoalSoundMs = 888`
///     مكتوبان يدويًّا، والمقيس من الملف نفسه **330.104** و**818.688**. والرقم
///     الأطول من الملف يُنتج **فجوة صمت** بعد انتهاء صوت الحسم — وهي شكوى اللاعب
///     بنصّها: «لا أريد أي فجوات بين نهاية الكرة والهدف أو نهاية الكرة والصد».
///
/// (٢) **ترتيب التشغيل معكوس.** كان `playGoalballResolution` **ينتظر أولاً**
///     ثم يُجهّز المشغّل بعده، والتجهيز فيه `resolveLocalPath` و`setFilePath`
///     وكلاهما نداء منصّة. فيبدأ صوت الحسم متأخراً بعد نهاية صوت الكرة ⇒ فجوة
///     مسموعة. والإصلاح: التجهيز في الوقت الميّت، و`play()` وحده في اللحظة.
///
/// **ولماذا لم يمنعهما شيء؟** لأن ملف المدد `Goalball-Durations.txt` يصرّح عن
/// نفسه: «ملف توثيقي بشري — **لا يقرأه التطبيق ولا أي اختبار**». فالعقد كان
/// **موثَّقاً وغير مُنفَّذ** — وهو نفس الصنف الذي كلّف هذا المشروع أغلى أعطاله.
///
/// **والقياس بلا أداة خارجية:** المدة تُقرأ من رأس ملف WAV حسابيًّا، وقد قوبلت
/// الطريقة بـ`ffprobe` على **18 ملفاً** فجاء الفرق **صفراً في كلها**. فالفحص
/// يعمل في `flutter test` على أي جهاز بلا `ffmpeg`.
void main() {
  const root = 'assets/audio/games/goalball';
  const docPath = '$root/Goalball-Durations.txt';
  const screenPath =
      'lib/src/features/rooms/presentation/room_detail/room_detail_goalball.dart';
  const audioPath = 'lib/src/core/audio/audio_feedback_service.dart';

  /// المدد المقيسة من الملفات نفسها — لا من التوثيق.
  Map<String, double> measureAll() {
    final out = <String, double>{};
    for (final entry in Directory(root).listSync().whereType<File>()) {
      final name = entry.uri.pathSegments.last;
      if (!name.endsWith('.wav')) continue;
      final ms = contract.wavDurationMs(entry.readAsBytesSync());
      if (ms != null) out[name] = ms;
    }
    return out;
  }

  final measured = measureAll();
  final doc = contract.parseDurationsDoc(File(docPath).readAsStringSync());
  final screen = File(screenPath).readAsStringSync();

  group('الحارس يقيس الشكل لا النيّة — إبطال مُصدَّر', () {
    for (final c in contract.orderingFalsificationCases()) {
      test(c.mustBeCaught ? 'يُلتقط: ${c.name}' : 'يمرّ: ${c.name}', () {
        final found = contract.auditResolutionOrdering(c.source);
        if (c.mustBeCaught) {
          expect(
            found,
            isNotEmpty,
            reason:
                'حارس لا يرى هذا الترتيب **أعمى**: يفشل في منع عودة الفجوة. '
                'والمصدر المزروع: ${c.source.replaceAll('\n', ' ⏎ ')}',
          );
        } else {
          expect(
            found,
            isEmpty,
            reason:
                'حارس يرفض الترتيب السليم **كاذب**: يمنع إصلاحاً مشروعاً. '
                'والتقط: ${found.map((v) => v.code).toList()}',
          );
        }
      });
    }
  });

  group('المدد: التوثيق = الملفات الحقيقية', () {
    test('كل مدّة موثَّقة تطابق مدّة الملف نفسه', () {
      final mismatches = <String>[];
      for (final entry in doc.entries) {
        if (!entry.key.endsWith('.wav')) continue;
        final actual = measured[entry.key];
        if (actual == null) {
          mismatches.add('${entry.key}: الملف غير موجود أو ليس WAV سليماً');
        } else if ((actual - entry.value).abs() >= 0.05) {
          mismatches.add(
            '${entry.key}: الموثَّق ${entry.value} والمقيس $actual',
          );
        }
      }
      expect(
        mismatches,
        isEmpty,
        reason:
            'التوثيق البشري بلا حارس **يبلى** — وقد بلى فعلاً مرّة (384 و888 '
            'مقابل 330.104 و818.688).\n${mismatches.join('\n')}',
      );
    });

    test('كل ملف رمية مساوٍ لاسمه بالمللي ثانية', () {
      // **وهذا شرط لا مصادفة**: اسم الملف هو طول النافذة التي يمنحها للاعب.
      final wrong = <String>[];
      for (final entry in measured.entries) {
        final m = RegExp(r'^goalball_throw_(\w+)_(\d+)_stereo\.wav$')
            .firstMatch(entry.key);
        if (m == null) continue;
        final named = double.parse(m.group(2)!);
        if ((entry.value - named).abs() >= 0.05) {
          wrong.add('${entry.key}: الاسم $named والمقيس ${entry.value}');
        }
      }
      expect(wrong, isEmpty, reason: wrong.join('\n'));
    });

    test('ثلاث جهات × أربع مراحل = 12 ملفاً موجوداً', () {
      for (final direction in ['up', 'down', 'center']) {
        for (final stage in [1000, 900, 850, 800]) {
          final name = 'goalball_throw_${direction}_${stage}_stereo.wav';
          expect(
            measured.containsKey(name),
            isTrue,
            reason:
                'ملف مفقود ⇒ الصوت لن يُشغَّل، واللاعب يسمع صمتاً في موضع '
                'حاسم. (وقد وقع ذلك: السلّم القديم [1500,1300,1200,700] وملفاته '
                'لم تعد موجودة.)',
          );
        }
      }
    });
  });

  group('المرآة في الكود — وهي التي كانت بلا حارس', () {
    test('`_goalballBlockSoundMs` و`_goalballGoalSoundMs` = سقف المقيس', () {
      for (final pair in [
        ('_goalballBlockSoundMs', 'goalball_block_stereo.wav'),
        ('_goalballGoalSoundMs', 'goalball_goal_stereo.wav'),
      ]) {
        final inCode = contract.dartIntConst(screen, pair.$1);
        final real = measured[pair.$2];
        expect(inCode, isNotNull, reason: 'لم يُقرأ `${pair.$1}` من الكود');
        expect(real, isNotNull, reason: 'لم تُقَس `${pair.$2}` من الملف');

        final expected = real!.ceil();
        expect(
          inCode,
          expected,
          reason: inCode! < expected
              ? '`${pair.$1}` = $inCode أقصر من الملف ($real) ⇒ يُقطع الصوت '
                  'قبل أن يُغلق، فيبدو كأنه انقطع من نفسه.'
              : '`${pair.$1}` = $inCode أطول من الملف ($real) ⇒ **فجوة صمت** '
                  'بعد انتهاء صوت الحسم، وهي شكوى اللاعب بنصّها.',
        );
      }
    });

    test('سلّم العميل يطابق السلّم السلطوي', () {
      final stages = contract.dartIntListConst(
        File(audioPath).readAsStringSync(),
        'stages',
      );
      expect(
        stages?.join(','),
        '1000,900,850,800',
        reason:
            'السلّم هو نافذة اللاعب: تغييره بلا تغيير أسماء الملفات يعني طلب '
            'ملف غير موجود (صمت)، أو نافذة أقصر من الصوت (قطع).',
      );
    });
  });

  group('ترتيب التشغيل — عقد الفجوة', () {
    test('`playGoalballResolution`: تجهيز ← انتظار ← play', () {
      final found = contract.auditResolutionOrdering(
        File(audioPath).readAsStringSync(),
      );
      expect(
        found,
        isEmpty,
        reason:
            'أي عكس في هذا الترتيب يُعيد الفجوة المسموعة:\n'
            '${found.join('\n')}',
      );
    });

    test('الانتظار لا يقع في أول الدالة قبل التجهيز', () {
      final body = contract.functionBody(
        File(audioPath).readAsStringSync(),
        'playGoalballResolution',
      );
      expect(body, isNotNull, reason: 'لم يُعثر على الدالة');
      final waitAt = body!.indexOf('Future<void>.delayed(');
      final prepAt = body.indexOf('_setPlayerSource(');
      expect(waitAt, greaterThan(prepAt),
          reason: 'الانتظار قبل التجهيز = زمن التجهيز يُضاف بعد نهاية صوت الكرة');
      final remainingAt = body.indexOf('final remaining');
      expect(
        remainingAt,
        greaterThan(prepAt),
        reason:
            'حساب المتبقّي قبل التجهيز يخصم زمن التجهيز من اللحظة المطلوبة '
            'فيبدأ الصوت متأخراً بمقداره',
      );
    });
  });
}
