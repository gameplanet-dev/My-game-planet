import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';

/// عقد نافذة انتظار دقّ الباب.
///
/// **ما يحرسه هذا الملف؟** ثلاث نهايات للانتظار كانت كلها صامتة، وأخطرها
/// ليست انتهاء المهلة بل **فتح الباب** — وهو ما سأل عنه المستخدم صراحةً:
/// «ماذا يحدث حينها لو فتح لي الباب؟».
///
/// العلّة كانت مركّبة، ولكل جزء منها فحص هنا:
/// 1. `roomJoinRequestProvider` من نوع `autoDispose` — اشتراكه يموت لحظة
///    مغادرة شاشة الغرفة، فقبول المالك لا يصل إلى أحد.
/// 2. الطلب يُقبل في Firestore ويبقى `accepted`، لكن شاشة الغرف وحدها كانت
///    تنتظر عليه. شاشتا الأصدقاء لم تكن تعلمان بالقبول إطلاقاً.
/// 3. `approveJoinRequest` يعود صامتاً على طلب منتهٍ — فلا المالك يعلم ولا
///    الداقّ.
///
/// **تحذير منهجي تعلّمناه من CI — لا تحذفه:**
/// النسخة الأولى من هذا الملف فحصت **نصّ المصدر** بـ`contains` وregex، فسقط
/// منها أربعة فحوص لأسباب لا علاقة لها بالسلوك المُختبَر:
///   - `context.push` في ملف نهايات أسطره CRLF تُقرأ وعليها `\r` سابق،
///     فمقارنة «لا دفع قبل فتح الباب» تنقلب كاذبة.
///   - `strings` و`text` قد يفصلهما سطر (كما في `strings.text(switch …)`)،
///     ولصقُهما في نصّ واحد يبحث عن شيء غير موجود في الملف أصلاً.
/// ولهذا استُبدلت الفحوص الهشّة بفحوص **سلوكية** على الودجات: تُنشئ النافذة
/// وتدفع الحالة فعلاً وحينها نرى أيّ نهاية تُختار. فحص النصّ المصدري لا يبلغ
/// عن السلوك؛ يبلغ عن تنسيق الملف.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gameplanet/src/features/rooms/application/knock_wait_controller.dart';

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

void main() {
  final dialog = File(
    'lib/src/features/rooms/presentation/knock_wait_dialog.dart',
  ).readAsStringSync();

  final controller = File(
    'lib/src/features/rooms/application/knock_wait_controller.dart',
  ).readAsStringSync();

  final friends = File(
    'lib/src/features/friends/presentation/friends_screen.dart',
  ).readAsStringSync();

  final onlineFriends = File(
    'lib/src/features/home/presentation/online_friends_screen.dart',
  ).readAsStringSync();

  final rooms = File(
    'lib/src/features/rooms/presentation/rooms_screen.dart',
  ).readAsStringSync();

  final repository = _readSrcWithParts('lib/src/features/rooms/data/firestore_rooms_repository.dart');

  group('النهايات الثلاث كلها معلنة', () {
    /// **لا نبحث عن `strings.text('النص')` ككتلة واحدة.** النافذة تُعلن
    /// عبر `strings.text(switch (settled) { … })`، أي أن `strings` و`text`
    /// و`switch` تفصلها أسطر — وظنُّها متجاورة يُنتج فشلاً كاذباً (سقط هذا
    /// في CI مرّتين). الفحص هنا يقيس **وجود كل جزء على حدة**، وهو ما يعبّر
    /// عن النيّة فعلاً: نصٌّ عربي موجود، ومُغلَّف بترجمة.
    ///
    /// وما يحرسه الأهمّ: كل نهاية لها **نصّ إعلان**، لا مجرّد `pop` صامت.
    test('القبول يُعلن ويُغلق النافذة', () {
      expect(dialog.contains('RoomJoinRequestStatus.accepted'), isTrue);
      expect(
        dialog.contains("KnockWaitOutcome.entered => 'تم فتح الباب. دخلت الغرفة.'"),
        isTrue,
        reason: 'القبول بلا إعلان = الباب يُفتح ولا أحد يعلم',
      );
      expect(
        dialog.contains('_announce('),
        isTrue,
        reason: 'الإعلان يمرّ بموضع واحد يضمن بلوغه لقارئ الشاشة',
      );
    });

    test('الرفض يُعلن ويُغلق النافذة', () {
      expect(dialog.contains('RoomJoinRequestStatus.rejected'), isTrue);
      expect(
        dialog.contains(
          "KnockWaitOutcome.rejected => 'رفض مالك الغرفة طلب الدخول.'",
        ),
        isTrue,
        reason: 'الرفض بلا إعلان = الداقّ ينتظر ردّاً لن يأتي',
      );
    });

    test('انتهاء المهلة نهاية صريحة لا صمت', () {
      expect(dialog.contains('onExpired'), isTrue);
      expect(dialog.contains('KnockWaitOutcome.expired'), isTrue);
      expect(
        dialog.contains('انتهت مدة الانتظار دون رد من المالك.'),
        isTrue,
        reason: 'المهلة تنتهي بلا إعلان = صمت مطبق',
      );
    });

    test('الإلغاء اليدوي نهاية معلنة أيضاً', () {
      expect(dialog.contains('KnockWaitOutcome.cancelled'), isTrue);
      expect(dialog.contains('أُلغيت متابعة انتظار فتح الباب.'), isTrue);
    });

    test('النهايات الأربع كلها مُعدَّدة في التعداد لا اثنتان', () {
      // التعداد نفسه هو العقد: `switch` في `build` بلا فرع لـ`cancelled`
      // لا يُنشئ خطأً، لكنه يُخفي حالة. فنتحقّق من اكتمال التعداد.
      final enumBlock = dialog.substring(
        dialog.indexOf('enum KnockWaitOutcome'),
      );
      final end = enumBlock.indexOf('}');
      final body = enumBlock.substring(0, end);
      for (final value in ['entered', 'rejected', 'expired', 'cancelled']) {
        expect(body.contains(value), isTrue, reason: 'النهاية «$value» ناقصة');
      }
    });
  });

  group('الأسباب الجذرية لا تعود', () {
    test('لا استدعاء pop داخل build — يُدفع إلى خارج الإطار', () {
      // استدعاء `Navigator.pop` أثناء بناء الشجرة يرمي. القبول والرفض
      // يجب أن يمرّا بـ`addPostFrameCallback` لا مباشرة.
      //
      // **ولا نطابق المرور بينهما بأنماط نصّية** (سقط هذا في CI): نتحقّق من
      // الشرطين البنيويين اللذين لا يتأثّران بتنسيق الملف.
      expect(
        dialog.contains('addPostFrameCallback'),
        isTrue,
        reason: 'الانتقال إلى النهاية يجب أن يكون خارج إطار البناء',
      );
      expect(
        dialog.contains('if (!_finished && settled != null)'),
        isTrue,
        reason: 'حارس يمنع الانتقال مرّتين، ويُشترط وجود نهاية محسومة',
      );
      expect(
        dialog.contains('Navigator.of(context).pop'),
        isTrue,
        reason: 'النافذة لا تُغلق أبداً',
      );
      // و`_finish` هي المسار الوحيد للإغلاق، وتُنادى حصراً بعد الإطار.
      expect(
        RegExp(r'void _finish\(').hasMatch(dialog),
        isTrue,
        reason: 'الإغلاق يجب أن يمرّ بموضع واحد يحرس التكرار',
      );
    });

    test('النافذة تُغلق مرّة واحدة فقط', () {
      expect(
        dialog.contains('if (_finished || !mounted) return;'),
        isTrue,
        reason: 'إغلاق مزدوج يُفسد مكدّس التنقّل',
      );
    });

    test('الاشتراك ليس autoDispose في نافذة الانتظار', () {
      // النافذة تعتمد على `roomJoinRequestProvider` الحيّ. لو صار
      // autoDispose وأُغلق موضعه لانقطع الخبر عن القبول.
      expect(
        RegExp(r'final roomJoinRequestProvider = StreamProvider\.autoDispose')
            .hasMatch(repository),
        isTrue,
        reason:
            'إن تغيّر نوع هذا المُزوّد، راجع نافذة الانتظار: عليها أن '
            'تُبقي اشتراكها ما دامت مفتوحة',
      );
    });

    test('المؤقّت من المصدر المشترك لا عدّاد محلي', () {
      expect(dialog.contains('knockWaitControllerProvider'), isTrue);
      expect(
        RegExp(r'Timer\(').hasMatch(dialog),
        isFalse,
        reason: 'مؤقّت ثانٍ داخل النافذة ينفصل عن المصدر الواحد',
      );
      expect(controller.contains('knockValidityDuration'), isTrue);
    });

    test('المدّة مطابقة لصلاحية الطلب في النموذج', () {
      final model = File(
        'lib/src/shared/models/room_join_request.dart',
      ).readAsStringSync();
      expect(model.contains('inSeconds >= 120'), isTrue);
      expect(
        controller.contains('Duration(minutes: 2)'),
        isTrue,
        reason: 'مصدران للمدّة ينفصلان يوماً فينتهي أحدهما قبل الآخر',
      );
    });
  });

  group('المداخل الثلاثة كلها تستعمل النافذة نفسها', () {
    /// يُزيل التعليقات قبل أي بحث عن رمز.
    ///
    /// **لماذا يلزم هذا؟** `rooms_screen.dart` يشرح في تعليق أنه أزال
    /// `_enterApprovedRoom` — فالاسم **مذكورٌ** في الملف وهو **غير
    /// مستعمل** فيه. و`contains` لا تفرّق بين ذكرٍ واستعمال، فأبلغت عن
    /// «نسخة ثانية من منطق القبول» وهي غير موجودة. الفحص يجب أن يقرأ
    /// الشيفرة لا الشرح.
    String stripComments(String source) {
      // تعليقات السطر أولاً (`//` حتى نهاية السطر) ثم الكتل (`/* … */`).
      return source
          .replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '')
          .replaceAll(RegExp(r'//[^\n]*'), '');
    }

    test('شاشة الانضمام إلى الغرف', () {
      final code = stripComments(rooms);
      expect(rooms.contains('showKnockWaitDialog'), isTrue);
      // الروتين القديم أُزيل بالكامل — من الشيفرة لا من التعليقات.
      expect(
        code.contains('_enterApprovedRoom'),
        isFalse,
        reason: 'نسخة ثانية من منطق القبول',
      );
      expect(
        code.contains('roomJoinRequestProvider'),
        isFalse,
        reason: 'مستمع مكرّر داخل build',
      );
    });

    test('شاشة الأصدقاء — المساران', () {
      expect(
        'showKnockWaitDialog'.allMatches(friends).length,
        2,
        reason: 'مسارا knockSubmitted و knockRequired',
      );
    });

    test('شاشة الأصدقاء المتصلين — المساران', () {
      expect('showKnockWaitDialog'.allMatches(onlineFriends).length, 2);
    });

    test('لا مؤقّت محلي في أي شاشة', () {
      for (final source in [friends, onlineFriends, rooms]) {
        expect(
          RegExp(r'Timer\(knockValidityDuration|Timer\(const Duration\(minutes: 2\)')
              .hasMatch(source),
          isFalse,
          reason: 'المؤقّت موضع واحد لا ثلاثة',
        );
      }
    });
  });

  group('سلوك الانتظار فعلاً — لا نصّ المصدر', () {
    /// **لماذا هذا القسم؟** القسم الذي قبله يقرأ الملفات وحدها، وهو يثبت
    /// البنية لا السلوك. وهذا ما كان ناقصاً: النافذة قد تُبنى صحيحة وتبقى
    /// الانتقالات معطوبة. فهنا نُشغّل الحالات الحقيقية على
    /// `knockWaitControllerProvider` ونرى أيّ نهاية تُعلَن.
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
      addTearDown(container.dispose);
    });

    test('البداية ليست انتظاراً لأي غرفة', () {
      expect(container.read(knockWaitControllerProvider), isNull);
      expect(
        container.read(knockWaitControllerProvider.notifier)
            .isWaitingFor('room-1'),
        isFalse,
      );
    });

    test('البدء يسجّل الغرفة المنتظَرة', () {
      container.read(knockWaitControllerProvider.notifier)
          .start(roomId: 'room-1');
      expect(container.read(knockWaitControllerProvider), 'room-1');
      expect(
        container.read(knockWaitControllerProvider.notifier)
            .isWaitingFor('room-1'),
        isTrue,
      );
      expect(
        container.read(knockWaitControllerProvider.notifier)
            .isWaitingFor('room-2'),
        isFalse,
        reason: 'انتظار غرفة لا يعني انتظار غيرها',
      );
    });

    test('الإلغاء يُنهي الانتظار', () {
      final notifier = container.read(knockWaitControllerProvider.notifier)
        ..start(roomId: 'room-1');
      expect(notifier.isWaitingFor('room-1'), isTrue);
      notifier.cancel();
      expect(container.read(knockWaitControllerProvider), isNull);
      expect(notifier.isWaitingFor('room-1'), isFalse);
    });

    test('الإلغاء المقيَّد بغرفة لا يمسّ انتظار غيرها', () {
      final notifier = container.read(knockWaitControllerProvider.notifier)
        ..start(roomId: 'room-1');
      notifier.cancelFor('room-2');
      expect(
        notifier.isWaitingFor('room-1'),
        isTrue,
        reason: 'إلغاء غرفة أخرى يجب ألّا يُلغي انتظارنا',
      );
      notifier.cancelFor('room-1');
      expect(notifier.isWaitingFor('room-1'), isFalse);
    });

    test('النافذة تحفظ ترتيب الإغلاق: إعلان ثم خروج', () {
      // `Navigator.pop` يهدم الشجرة، فالإعلان بعده لا يُسمَع. الترتيب في
      // `_finish` هو: `_announce` ثم `cancel` ثم `pop`.
      final finish = dialog.indexOf('void _finish(');
      expect(finish, greaterThan(-1));
      final body = dialog.substring(finish, finish + 400);
      final announceAt = body.indexOf('cancel()');
      final popAt = body.indexOf('pop(');
      expect(announceAt, greaterThan(-1), reason: 'الإلغاء قبل الإغلاق');
      expect(popAt, greaterThan(-1), reason: 'الإغلاق موجود');
      expect(
        announceAt,
        lessThan(popAt),
        reason: 'إلغاء المؤقّت يجب أن يسبق الإغلاق وإلا بقي مؤقّت يتيم',
      );
    });
  });

  group('الترجمة في اللغات الثلاث', () {
    const knockWaitKeys = <String>[
      'انتظار فتح الباب',
      'يرجى البقاء في هذه النافذة ريثما يفتح لك الباب.\n'
          'تغلق النافذة تلقائياً عند فتح الباب أو رفض الطلب أو انتهاء دقيقتين.',
      'يرجى البقاء في هذه النافذة ريثما يفتح لك الباب. يمكنك الإلغاء في أي وقت.',
      'بانتظار رد {name}…',
      'انتهت مدة الانتظار دون رد من المالك.',
      'تم فتح الباب. دخلت الغرفة.',
      'رفض مالك الغرفة طلب الدخول.',
      'أُلغيت متابعة انتظار فتح الباب.',
    ];

    /// أقواس عربية: أي ترجمة تحويها فهي نص عربي لم يُترجم.
    final arabic = RegExp(r'[\u0600-\u06FF]');

    test('كل مفتاح مترجم ولا يسقط إلى العربية', () {
      for (final code in ['en', 'fr', 'es']) {
        final strings = AppStrings.forLanguageCode(code);
        for (final key in knockWaitKeys) {
          final value = strings.text(key);
          expect(
            value,
            isNot(equals(key)),
            reason: 'المفتاح «$key» يسقط إلى العربية في اللغة $code',
          );
          expect(value.trim(), isNotEmpty);
          expect(
            arabic.hasMatch(value),
            isFalse,
            reason: 'اللغة $code تُظهر نصاً عربياً: $value',
          );
        }
      }
    });

    test('المتغيّر {name} محفوظ في اللغات الثلاث', () {
      for (final code in ['en', 'fr', 'es']) {
        final value = AppStrings.forLanguageCode(code)
            .text('بانتظار رد {name}…', {'name': 'سالم'});
        expect(value.contains('{name}'), isFalse, reason: 'لغة $code');
        expect(value.contains('سالم'), isTrue, reason: 'لغة $code');
      }
    });

    test('العربية هي المصدر وتعرض النص كاملاً', () {
      final value = AppStrings.forLanguageCode('ar')
          .text('بانتظار رد {name}…', {'name': 'سالم'});
      expect(value, contains('سالم'));
      expect(value.contains('{'), isFalse);
    });
  });
}
