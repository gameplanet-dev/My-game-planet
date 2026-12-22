import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/async/serial_operation_queue.dart';

import '../tool/falsify_serial_chain_shape.dart' as falsify;
import '../tool/serial_chain_shape_check.dart' as shape;

/// عقد **المواضع الثلاثة** التي وُجد فيها الشكل المسموم بعد إصلاح الصوت.
///
/// **كيف وُجدت؟** لا بالبحث عن كلمة «queue» — بل بالبحث عن **العلاقة**:
/// حقل يُسند من نفسه ثم `.then(`. والبحث الأول عن الاسم أعطى **موضعاً واحداً**
/// وظننت المسح انتهى؛ والبحث عن الشكل أعطى **ثلاثة** أخرى. والفرق بين المسحين
/// هو الدرس، وهو مُثبَت في `«الحارس يقيس الشكل لا الاسم»` أدناه.
///
/// | الموضع | أخطر ما فيه |
/// |---|---|
/// | `room_detail_screen.dart` / `room_detail_presence.dart` (`_recoveryWrite`) | يُنتظر **قبل** تنظيف الخروج ⇒ تعطّله يُبقي غرفة شبح وحضوراً في غرفة غادرها اللاعب وميكروفوناً معلّقاً |
/// | `audio_feedback_service.dart` (`_ninetyNineQueue`) | نداءات مشغّل أصلي بلا حدّ ⇒ تتوقف أصوات بطاقة ٩٩ لبقية الجلسة |
/// | `settings_controller.dart` (`_saveQueue`) | يتوقف كل حفظ تفضيل ⇒ تبدو الإعدادات كأنها تُحفظ ثم ترتدّ |
void main() {
  group('الحارس يقيس الشكل لا الاسم — إبطال مُصدَّر', () {
    // المجموعة مُصدَّرة من `tool/falsify_serial_chain_shape.dart` حتى لا
    // تتفرّع نسختان تتباعدان. وكل حالة تُشغَّل هنا كاختبار مستقل.
    for (final c in falsify.shapeFalsificationCases()) {
      test(c.mustBeCaught ? 'يُلتقط: ${c.name}' : 'يمرّ: ${c.name}', () {
        final found = shape.findSelfChainingThen(c.source);
        if (c.mustBeCaught) {
          expect(
            found,
            isNotEmpty,
            reason:
                'حارس لا يرى هذا الشكل **أعمى**: يفشل في منع عودة العطل. '
                'والمصدر المزروع: ${c.source.replaceAll('\n', ' ⏎ ')}',
          );
        } else {
          expect(
            found,
            isEmpty,
            reason:
                'حارس يرفض هذا الشكل **كاذب**: يمنع إعادة الهيكلة السليمة '
                'فيُطوّق المستودع ولا يحميه.',
          );
        }
      });
    }
  });

  group('المستودع الحقيقي — الفحص الحيّ', () {
    test('لا سلسلة متسلسلة مسمومة في `lib/` كلها', () {
      final root = Directory('lib');
      expect(root.existsSync(), isTrue, reason: 'الاختبار يُشغَّل من جذر المشروع');

      final violations = <String>[];
      for (final file in root
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))) {
        for (final v in shape.findSelfChainingThen(file.readAsStringSync())) {
          violations.add('${file.path}:${v.lineIn(file.readAsStringSync())}');
        }
      }

      expect(
        violations,
        isEmpty,
        reason:
            'حقل يُسند من نفسه ثم `.then(` = سلسلة لا تنطلق خطوة فيها حتى تنتهي '
            'سابقتها. فإن لم تنتهِ سابقتها أبداً (نداء أصلي متعطّل) توقف كل ما '
            'بعده إلى نهاية جلسة التطبيق. **ولا يُستثنى ملف**: العلاج هو '
            '`SerialOperationQueue` من `core/async/`.',
      );
    });
  });

  group('عقد المواضع الثلاثة — لا رجوع إلى السلسلة الخام', () {
    /// **القراءة تنزع التعليقات والنصوص أولاً — وهذا ليس ترفاً.**
    ///
    /// أول كتابة لهذه المجموعة قرأت الملف خاماً، فسقط فحص «لا حقل مستقبل خام
    /// يُسمّى طابوراً» على **تعليق توثيقي يقتبس الشكل القديم**:
    /// `/// كان `Future<void> _saveQueue = Future<void>.value();``
    /// — أي أن الفحص **عدّ الشرح دليلاً**. وهي نفس العلّة التي نُصلحها، فلو
    /// تركتها لصار الحارس يمنع **توثيق** العطل لا العطل نفسه. (وقد أفلت مني
    /// هذا مرّة في `check_release_readiness` أيضاً.)
    String read(String path) =>
        shape.stripCommentsAndStrings(File(path).readAsStringSync());

    const settings = 'lib/src/features/settings/application/settings_controller.dart';
    const screen = 'lib/src/features/rooms/presentation/room_detail_screen.dart';
    const presence =
        'lib/src/features/rooms/presentation/room_detail/room_detail_presence.dart';
    const audio = 'lib/src/core/audio/audio_feedback_service.dart';

    test('حفظ التفضيلات يستعمل الطابور المحدود', () {
      final source = read(settings);
      expect(source.contains('final SerialOperationQueue _saveQueue'), isTrue);
      expect(
        source.contains('_saveQueue.run(operation)'),
        isTrue,
        reason: 'بدون `.run` يُدسّ العمل في الطابور بلا مهلة فلا يُشفى',
      );
      // **الضابط المعاكس:** لا حقل مستقبل خام يُسمّى طابوراً. هذا هو الشرط
      // الذي كان عمياء في أول كتابة (كان يبحث عن اسم فيه «queue» فقط).
      expect(
        RegExp(r'Future<void>\s+_\w*[Qq]ueue\w*\s*=').hasMatch(source),
        isFalse,
        reason: 'ذيل الطابور يجب أن يكون **داخل** الطابور حيث المهلة مضمونة',
      );
    });

    test('طابور الاستعادة مُعلَن بطابور محدود بمهلة ١٠ث', () {
      final source = read(screen);
      expect(
        source.contains('final SerialOperationQueue _recoveryWrite'),
        isTrue,
        reason: 'تعطّله يُجمّد خروج الغرفة كله (انظر وثيقة الملف)',
      );
      expect(
        RegExp(
          r'final SerialOperationQueue _recoveryWrite\s*=\s*'
          r'SerialOperationQueue\(\s*operationTimeout:\s*const Duration\(seconds: 10\)',
        ).hasMatch(source),
        isTrue,
        reason:
            'المدة صريحة لا افتراضية: ١٠ث لأن الكتابة محلية (لا محرّك وسائط)، '
            'ولأن الكتابة التالية تُصلح ما قبلها فلا ضرر من المهلة',
      );
    });

    test('مواضع كتابة الاستعادة تستعمل `.run` وتنتظر بـ`.pending`', () {
      final source = read(presence);
      expect(
        source.contains('_recoveryWrite = _recoveryWrite'),
        isFalse,
        reason: 'هذا هو الشكل المسموم نفسه — الإسناد من الحقل',
      );
      // **بنمط يسمح بكسر السطر**: الموضعان الأول والثالث يكتبان
      // `_recoveryWrite` ثم `.run(` على سطر تالٍ، فالبحث عن النصّ المتّصل
      // `_recoveryWrite.run(` يعطي **١** بدل **٣** — وهو خطأ في القياس لا في
      // الكود (وقد وقع فعلاً في أول تشغيل).
      expect(
        RegExp(r'_recoveryWrite\s*\.run\(').allMatches(source).length,
        greaterThanOrEqualTo(3),
        reason:
            'المواضع الثلاثة كلها (`Save` / `Clear` / `Touch`) يجب أن تمرّ من '
            'الطابور، وإلا تسابقت الكتابات على المفاتيح نفسها',
      );
      expect(
        source.contains('await _recoveryWrite.pending;'),
        isTrue,
        reason:
            '**وهذا أهمّ سطر في الملف**: خروج الغرفة ينتظر الكتابات قبل مسح '
            'الذاكرة والقلب `clearActiveRoom` و`disconnect`. فإن انتظر سلسلة '
            'مسمومة، بقيت الغرفة الشبح والحضور القديم والميكروفون معلّقاً.',
      );
    });

    test('طابور أصوات ٩٩ محدود بمهلة تعلو أسوأ حالة مشروعة', () {
      final source = read(audio);
      expect(
        source.contains('final SerialOperationQueue _ninetyNineQueue'),
        isTrue,
      );
      final match = RegExp(
        r'final SerialOperationQueue _ninetyNineQueue\s*=\s*'
        r'SerialOperationQueue\(\s*operationTimeout:\s*const Duration\(seconds: (\d+)\)',
      ).firstMatch(source);
      expect(match, isNotNull, reason: 'المدة يجب أن تكون صريحة لا افتراضية');
      final seconds = int.parse(match!.group(1)!);
      // أسوأ حالة مشروعة = ٣ أصوات × مهلة داخلية ٥ث ≈ ١٦ث.
      expect(
        seconds,
        greaterThan(16),
        reason:
            'أطول تسلسل ٣ أصوات، وكل صوت ينتظر انتهاءه بمهلة داخلية ٥ث، فمهلة '
            'أقل من ذلك **تقطع تسلسلاً سليماً** — والعلاج يصير عطلاً',
      );
      expect(
        seconds,
        lessThanOrEqualTo(60),
        reason: 'ومهلة طويلة جداً تُبطئ الشفاء بلا داع',
      );
      expect(
        source.contains('_ninetyNineQueue.run('),
        isTrue,
        reason: 'الأصوات تُدسّ في الطابور المحدود لا في سلسلة خام',
      );
    });
  });

  group('سلوك `.pending` — الانتظار بلا رمي', () {
    test('ينتهي بانتهاء ما دُسّ قبله', () async {
      final queue = SerialOperationQueue(
        operationTimeout: const Duration(seconds: 2),
      );
      final done = <int>[];
      unawaited(queue.run(() async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        done.add(1);
      }));
      unawaited(queue.run(() async => done.add(2)));

      await queue.pending;
      expect(
        done,
        equals([1, 2]),
        reason:
            'خروج الغرفة يعتمد على هذا: ينتظر الكتابات ثم يمسح الذاكرة ويقلب '
            '`clearActiveRoom` ويفصل الصوت. فإن لم ينتظر، وقعت الكتابة **بعد** '
            'المسح فأُعيدت ذاكرة غرفة غادرها اللاعب.',
      );
    });

    test('لا يرمي ولو فشلت خطوة فشلاً حقيقياً', () async {
      final queue = SerialOperationQueue(
        operationTimeout: const Duration(seconds: 2),
      );
      unawaited(
        queue.run(() async => throw StateError('فشل حقيقي')).catchError((_) {}),
      );
      await expectLater(
        queue.pending,
        completes,
        reason:
            'لو رمى `pending` لانكسر التنظيف بعده — وهو نفس سبب عدم رمي مهلة '
            'الخطوة (انظر وثيقة الطابور)',
      );
    });

    test('لا يرمي بعد مهلة خطوة متعطّلة', () async {
      final queue = SerialOperationQueue(
        operationTimeout: const Duration(milliseconds: 30),
      );
      final hang = Completer<void>();
      await queue.run(() => hang.future);
      await expectLater(queue.pending, completes);
      expect(queue.timedOutSteps, 1, reason: 'التعطّل يُحصى ولا يبتلع نفسه');
      hang.complete();
    });
  });
}
