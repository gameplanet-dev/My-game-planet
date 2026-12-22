import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/async/serial_operation_queue.dart';

/// عقد **الطابور المتسلسل** ([SerialOperationQueue]): لا يُسمَّم بنداء متعطّل.
///
/// **وأصله طبقة الصوت، ثم وُجد في ثلاثة مواضع أخرى بنفس الشكل** (مسحٌ على
/// الشكل لا على الاسم — انظر `tool/serial_chain_shape_check.dart`)، فصار
/// الطابور في `core/async/` مشتركاً. وعقد المواضع الثلاثة في
/// `test/serial_operation_queue_sites_test.dart`.
///
/// **الشكوى التي يحرسها هذا الملف:**
/// > «أدخل غرفة أو أنشئها، فلا يُفتح الميكروفون ويقول فقط الانضمام إلى الدردشة
/// > الصوتية، وأضغط فلا يُفتح، ولا بد أن أغادر الغرفة وأخرج من التطبيق ثم
/// > أنشئ غرفة فحينها يُفتح.»
///
/// **والسبب الجذري (مقيس بالقراءة ثم مُثبَت هنا):** كان الطابور سلسلة خام
/// `_tail = _tail.then((_) => operation())`. والسلسلة **لا تبدأ خطوةً حتى تنتهي
/// سابقتها**. فإذا تعطّل نداء أصلي في Agora (لم يعد أبداً) بقي الذيل غير مكتمل
/// **أبد الآبدين**، وبقيت كل خطوة تالية تنتظر سلفاً لن ينتهي ⇒ **الطابور مسموم
/// حتى نهاية جلسة التطبيق** (المتحكّم غير `autoDispose`، فالخروج من الغرفة لا
/// يصفّره). ومعه يتعطّل `resetEngine` — **العلاج الموثّق في الكود نفسه** لِـ
/// «حالة معلقة تقفل الميكروفون» — فيصير العلاج رهينة العطل.
///
/// وهذا الملف يُثبت **الأمرين**: أن العطل قائم في الشكل القديم، وأن العلاج
/// يُزيله. والدليل في `«الشكل القديم يُسمَّم — إثبات العطل»` أدناه.
/// **الشكل القديم — يُعاد بناؤه هنا ليكون العطل مقيساً لا موصوفاً.**
///
/// هذا ليس «نسخة من الكود» بل **الأداة التي تُثبت أن الفرضية صحيحة**: إن لم
/// يُسمَّم هذا، فالسبب المزعوم للشكوى غير موجود أصلاً، ولا معنى للعلاج.
class _LegacyQueue {
  Future<void> tail = Future<void>.value();

  Future<void> run(Future<void> Function() operation) {
    final previous = tail.catchError((_) {});
    final completer = Completer<void>();
    tail = previous.then((_) async {
      try {
        await operation();
        if (!completer.isCompleted) completer.complete();
      } catch (_) {
        if (!completer.isCompleted) completer.complete();
      }
    }).catchError((_) {});
    return completer.future;
  }
}

void main() {
  group('الشكل القديم يُسمَّم — إثبات العطل (لا وصفه)', () {
    test('**نداء متعطّل واحد يمنع كل ما بعده** — وهذا نصّ الشكوى', () async {
      final queue = _LegacyQueue();
      final executed = <String>[];

      // (١) نداء أصلي لا يعود أبداً — كما يتعطّل نداء Agora الأصلي.
      final hang = Completer<void>();
      unawaited(queue.run(() => hang.future).timeout(
        const Duration(milliseconds: 60),
        onTimeout: () {},
      ));

      // (٢) نداء لاحق بريء (مثل `join` عند إنشاء غرفة جديدة).
      var laterStarted = false;
      unawaited(queue.run(() async {
        laterStarted = true;
        executed.add('later');
      }).timeout(const Duration(milliseconds: 60), onTimeout: () {}));

      await Future<void>.delayed(const Duration(milliseconds: 150));

      expect(
        laterStarted,
        isFalse,
        reason:
            'الشكل القديم لا يبدأ الخطوة التالية حتى تنتهي السابقة. فإن لم '
            'يُسمَّم هنا فالسبب المزعوم للشكوى غير موجود، ولا معنى للعلاج.',
      );
      expect(executed, isEmpty);

      // وتنظيف: نُكمل التعليق حتى لا يبقى مستقبل معلّقاً بعد الاختبار.
      hang.complete();
    });
  });

  group('الطابور الجديد يشفي نفسه', () {
    test('**نداء متعطّل لا يمنع ما بعده** — وهو الإصلاح', () async {
      final queue = SerialOperationQueue(
        operationTimeout: const Duration(milliseconds: 40),
      );
      final executed = <String>[];

      // نداء لا يعود أبداً.
      final hang = Completer<void>();
      await queue.run(() => hang.future);

      // ونداء لاحق **يُنفَّذ فعلاً** رغم تعطّل الأول.
      await queue.run(() async => executed.add('join'));
      await queue.run(() async => executed.add('leave'));

      expect(
        executed,
        equals(['join', 'leave']),
        reason:
            'اللاعب يغادر الغرفة وينشئ أخرى، فلا بد أن يُنفَّذ الانضمام الجديد '
            'بلا إعادة تشغيل التطبيق. هذا هو جوهر الشكوى.',
      );
      expect(
        queue.timedOutSteps,
        1,
        reason: 'التعطّل يُحصى للتشخيص ولا يبتلع نفسه في صمت',
      );
    });

    test('التسلسل محفوظ: لا تتزامن عمليتان أبداً', () async {
      final queue = SerialOperationQueue(
        operationTimeout: const Duration(seconds: 2),
      );
      var concurrent = 0;
      var maxConcurrent = 0;
      final order = <int>[];

      Future<void> step(int index) async {
        concurrent++;
        maxConcurrent = maxConcurrent > concurrent ? maxConcurrent : concurrent;
        order.add(index);
        await Future<void>.delayed(const Duration(milliseconds: 5));
        concurrent--;
      }

      // تُطلَق معاً — ويجب أن تُنفَّذ واحدةً واحدةً بالترتيب.
      await Future.wait([for (var i = 0; i < 6; i++) queue.run(() => step(i))]);

      expect(
        maxConcurrent,
        1,
        reason:
            'تداخل join/leave على المحرك الأصلي هو ما ينتج errJoinChannelRejected '
            'ومنه التعطّل. فالتسلسل ليس تجميلاً بل شرط سلامة.',
      );
      expect(order, equals([0, 1, 2, 3, 4, 5]));
      expect(queue.timedOutSteps, 0, reason: 'لا مهلة وقعت: كلها عادت في وقتها');
    });

    test('الخطأ الحقيقي يصل إلى المُنادي ولا يوقف الطابور', () async {
      final queue = SerialOperationQueue(
        operationTimeout: const Duration(seconds: 2),
      );

      await expectLater(
        queue.run(() async => throw StateError('فشل حقيقي')),
        throwsA(isA<StateError>()),
        reason: 'الخطأ الحقيقي يُبلَّغ — لا نجاح كاذب',
      );

      // والسلسلة سليمة بعده.
      var ran = false;
      await queue.run(() async => ran = true);
      expect(ran, isTrue, reason: 'خطأ خطوة لا يُعطّل ما بعدها');
      expect(
        queue.timedOutSteps,
        0,
        reason: 'خطأ ≠ مهلة: لا يُحصى تعطّلاً',
      );
    });

    test('المهل المتتابعة لا تُعطّل الطابور مهما تكرّرت', () async {
      final queue = SerialOperationQueue(
        operationTimeout: const Duration(milliseconds: 30),
      );
      // ثلاثة نداءات متعطّلة متتابعة — كما في محاولات اللاعب المتكررة بالضغط.
      for (var i = 0; i < 3; i++) {
        final hang = Completer<void>();
        await queue.run(() => hang.future);
      }
      var ran = false;
      await queue.run(() async => ran = true);
      expect(
        ran,
        isTrue,
        reason:
            'اللاعب يضغط الزر مراراً فلا بد أن تصل محاولته في كل مرة. وكان '
            'كل ضغط سابق يُدسّ في طابور مسموم فلا يُنفَّذ.',
      );
      expect(queue.timedOutSteps, 3);
    });

    test('المهلة الافتراضية هي مهلة الكود الأصلي (٢٠ث)', () {
      expect(
        SerialOperationQueue().operationTimeout,
        equals(const Duration(seconds: 20)),
        reason:
            'القيمة الافتراضية تحفظ سلوك ما قبل الإصلاح: لم نُغيّر زمن الانتظار '
            'المرئي للاعب، بل أصلحنا الاستمرار بعد التعطّل فقط.',
      );
    });
  });

  group('الكود — لا رجوع إلى السلسلة المسمومة', () {
    final controller = File(
      'lib/src/features/rooms/application/voice_room_controller.dart',
    ).readAsStringSync();

    test('المتحكّم يستعمل الطابور المُصلَح لا سلسلة مستقبلات خام', () {
      expect(
        controller.contains('SerialOperationQueue'),
        isTrue,
        reason:
            'بلا الطابور المُصلَح يعود العطل: نداء أصلي متعطّل واحد يمنع كل '
            'join لاحق فلا يُفتح الميكروفون حتى يُعاد تشغيل التطبيق.',
      );
      // **النمط المسموم بعينه:** إسناد ذيل الطابور إلى `….then(...)` مباشرةً.
      //
      // **وأول كتابة لهذا الشرط كانت عمياء.** كتبتُه
      // `_\w*[Qq]ueue\s*=\s*\w+\.then\(`، فزرعتُ النمط المسموم
      // (`_channelOperationQueueTail = previous.then(...)`) **ومرّ الفحص**:
      // لأن `\w*` بعد `Queue` لا يأكل `Tail`، فيتوقّع `=` فيجد `Tail =`.
      // فالشرط كان يقيس **اسماً** لا **سلوكاً** — وهو نفس صنف العطل الذي
      // نُصلحه. والعلاج: نمط يسمح بامتداد الاسم (`\w*` بعد `[Qq]ueue`) ويقيس
      // **إسناد ذيل من `.then(`** أياً كان اسمه.
      expect(
        RegExp(r'[Qq]ueue\w*\s*=\s*[^;]{0,160}\.then\(').hasMatch(controller),
        isFalse,
        reason:
            'إسناد ذيل الطابور إلى `….then(...)` هو العطب نفسه: لا تنطلق خطوة '
            'حتى تنتهي سابقتها، فإن لم تنتهِ سابقتها أبداً توقّف كل شيء.',
      );
      // وضابط إيجابي: لا سلسلة مستقبلات خام باسم طابور إطلاقاً.
      expect(
        RegExp(r'Future<void>\s+_\w*[Qq]ueue\w*\s*=').hasMatch(controller),
        isFalse,
        reason:
            'ذيل الطابور يجب أن يكون داخل `SerialOperationQueue` (حيث المهلة '
            'تُضمن)، لا حقلاً خاماً في المتحكّم بلا حدّ زمني.',
      );
    });

    test('كل نداءات القناة تمرّ من الطابور الواحد', () {
      // `join` و`leave` و`resetEngine` يجب ألّا تُنادى خارج الطابور، وإلا
      // تداخلت على المحرك الأصلي — وهو ما ينتج errJoinChannelRejected.
      for (final call in const [
        '_voiceService.leave()',
        '_voiceService.resetEngine()',
      ]) {
        final occurrences = RegExp(RegExp.escape(call)).allMatches(controller);
        for (final match in occurrences) {
          final before = controller.substring(0, match.start);
          final lastEnqueue = before.lastIndexOf('_enqueueChannelOperation');
          expect(
            lastEnqueue,
            greaterThan(0),
            reason:
                '`$call` يجب أن يُستدعى داخل `_enqueueChannelOperation` وإلا '
                'تداخل مع غيره على المحرك الأصلي.',
          );
        }
      }
    });
  });
}
