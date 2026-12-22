// عقد توقيت الاتصال بين الخادم والعميل — **يقرأ مصدر الطرفين ولا ينسخ أرقاماً**.
//
// **لماذا هذا الاختبار موجود؟**
//
// مهلة فقد الاتصال بالغرفة رقمٌ يعيش في موضعين بلغتين مختلفتين: `LOST_AFTER_MS`
// في `agora_token_worker/src/room_presence.js` (JavaScript)، و
// `roomLogConnectionGrace` في `active_room_controller.dart` (Dart) الذي **يجب**
// أن يساويه بتصريح مكتوب في تعليقه: «فالسجل ينتظر ما ينتظره الخادم». وكان
// الرقمان ٤٠ و٤٠، فرُفع الأول إلى ٧٠ ولو نُسي الثاني لانفصل السجل عن الواقع
// **بصمت**: يُكتب «فقد فلان الاتصال» في السجل بينما قائمة الحاضرين ما زالت
// تعدّه حاضراً — شاشتان تتناقضان عن اللحظة نفسها.
//
// **والدرس الذي بنى هذا الملف:** كان اختبار الخادم يُثبّت `40 * 1000` و
// `90 * 1000` **حرفيًّا**، فأي تعديل مشروع يكسر الاختبار، وأي تعديل خاطئ يمرّ
// ما دام الرقم لم يُمسّ. والعلاقات هي التي تحمي السلوك:
//
//   * هامش التسامح ≥ ٣ نبضات (وإلا أُعلن فقد الاتصال لكل عضو سليم عند تعثّر)
//   * «الانقطاع الطويل» أطول من نبضة وأقصر من المهلة (وإلا لم تُقرأ أبداً)
//   * نافذة النشاط مشتقّة من المهلتين لا مكتوبة بجانبهما
//   * نبضة العميل في المصدرين تساوي النبضة المرجعية في عقد الخادم
//
// **ولا تُنسخ القيم هنا.** تُقرأ من الملفين، فلو غُيّر رقم في الخادم وحده سقط
// هذا الملف باسم الملف الذي تخلف.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// يقرأ `export const NAME = <n> * <unit>;` من مصدر JS ويعيده بالمللي ثانية.
/// `null` إن لم يوجد — وحينها يفشل الفحص صراحةً بدل أن يمرّ صامتاً.
int? _jsConstMs(String source, String name) {
  final match = RegExp(
    'export const $name\\s*=\\s*([0-9_]+)\\s*\\*\\s*([0-9_]+)\\s*;',
  ).firstMatch(source);
  if (match == null) return null;
  return int.parse(match.group(1)!.replaceAll('_', '')) *
      int.parse(match.group(2)!.replaceAll('_', ''));
}

/// يقرأ `Duration(seconds: <n>)` المنسوب إلى رمز محدّد في مصدر Dart.
int? _dartDurationSeconds(String source, String anchor) {
  final anchorIndex = source.indexOf(anchor);
  if (anchorIndex < 0) return null;
  final match = RegExp(
    r'Duration\(seconds:\s*([0-9]+)\)',
  ).firstMatch(source.substring(anchorIndex));
  return match == null ? null : int.parse(match.group(1)!);
}

/// أسطر الشيفرة الحيّة: تُسقَط أسطر التعليق التي تبدأ بـ`//`.
///
/// **ولماذا؟** تعليقات هذا المشروع تشرح **ما أُزيل**، فتُقرأ خطأً كأنه قائم —
/// وهي نفس المصيدة الموثّقة في `system_sound_wiring_test.dart`.
List<String> _liveLines(String source) => source
    .split(RegExp(r'\r?\n'))
    .map((line) => line.trim())
    .where((line) => line.isNotEmpty && !line.startsWith('//'))
    .toList();

/// جسم دالّة بمطابقة الأقواس — **لا ذيل الملف**.
///
/// كان الفحص يقرأ من رمز الدالّة إلى **نهاية الملف**، فأي دالّة تالية تُرسل
/// خبر الانقطاع — وكالخروج من الغرفة (`dispose`) — كانت تُسقط الفحص على ملف
/// سليم. والفحص الصحيح يخصّ **المعالج وحده**. (وقد كشف هذا النقص `functionBody`
/// في `tool/phone_audio_dialog_shape.dart` عند فحص `catch` فارغ.)
String _methodBody(String source, String signatureFragment) {
  final start = source.indexOf(signatureFragment);
  if (start < 0) return '';
  final paramsEnd = source.indexOf(')', start);
  if (paramsEnd < 0) return '';
  final open = source.indexOf('{', paramsEnd);
  if (open < 0) return '';
  var depth = 0;
  var quote = '';
  for (var i = open; i < source.length; i++) {
    final c = source[i];
    if (quote.isNotEmpty) {
      if (c == r'\') {
        i++;
        continue;
      }
      if (c == quote) quote = '';
      continue;
    }
    if (c == "'" || c == '"') {
      quote = c;
      continue;
    }
    if (c == '{') {
      depth++;
      continue;
    }
    if (c == '}') {
      depth--;
      if (depth == 0) return source.substring(open, i + 1);
    }
  }
  return '';
}

void main() {
  const presencePath = 'agora_token_worker/src/room_presence.js';
  const controllerPath =
      'lib/src/features/rooms/application/active_room_controller.dart';
  const presenceUiPath =
      'lib/src/features/rooms/presentation/room_detail/room_detail_presence.dart';

  late String presence;
  late String controller;
  late String presenceUi;

  setUpAll(() {
    presence = File(presencePath).readAsStringSync();
    controller = File(controllerPath).readAsStringSync();
    presenceUi = File(presenceUiPath).readAsStringSync();
  });

  group('أرقام حضور الغرفة تُقرأ من مصدر الخادم', () {
    test('الثوابت الخمسة موجودة بصيغة مقروءة', () {
      for (final name in [
        'LOST_AFTER_MS',
        'RESTORE_GRACE_MS',
        'CLIENT_HEARTBEAT_MS',
        'LONG_DISCONNECT_MS',
      ]) {
        expect(
          _jsConstMs(presence, name),
          isNotNull,
          reason: '$name غير موجودة أو لم تعد بصيغة `<n> * <unit>` في $presencePath',
        );
      }
    });

    test('نافذة النشاط مشتقّة من المهلتين لا مكتوبة بجانبهما', () {
      // كانت `90000` ثابتة، فلمّا تغيّرت `LOST_AFTER_MS` بقي الرقم وحده يشير
      // إلى ماضٍ — وصار أقصر من المهلة، أي أن عضواً **قبل** إعلان فقده كان
      // يُعدّ غائباً. فالاشتقاق هو الحارس، لا الرقم.
      expect(
        RegExp(
          r'export const ACTIVE_WINDOW_MS\s*=\s*LOST_AFTER_MS\s*\+\s*RESTORE_GRACE_MS\s*;',
        ).hasMatch(presence),
        isTrue,
        reason: 'نافذة النشاط يجب أن تُشتقّ من المهلتين، لا أن تُكتب رقماً',
      );
      expect(
        RegExp(r'now - p\.lastSeenAt < ACTIVE_WINDOW_MS').hasMatch(presence),
        isTrue,
        reason: 'الفحص في /status يجب أن يستعمل الثابت المشتقّ',
      );
    });

    test('«الانقطاع الطويل» يستعمل الثابت المسمّى لا رقماً في مكانه', () {
      // كان `16000` مكتوباً مباشرةً في `room_presence.js` — **أقلّ من النبضة
      // (20000)** — فنبضة واحدة ضائعة تُقرأ «انقطاعاً طويلاً».
      expect(
        RegExp(r'now - previous\.lastSeenAt >= LONG_DISCONNECT_MS').hasMatch(presence),
        isTrue,
        reason: 'عتبة الانقطاع الطويل يجب أن تكون الثابت المسمّى',
      );
      expect(
        RegExp(r'now - previous\.lastSeenAt >= 16000').hasMatch(presence),
        isFalse,
        reason: 'الرقم الحرفي 16000 عاد إلى room_presence.js',
      );
    });

    test('ولا يُنسخ الرقم إلى ملفات اللعبة — رقمها آخر بمعنى آخر', () {
      // `16000` في `goalball_match.js` و`ninety_nine_match.js` هو **تدوير
      // ترتيب اللاعبين** عند عودة من انقطع (قاعدة لعب)، لا مهلة حضور.
      // وتشابه الأرقام لا يعني وحدة المعنى: توحيدهما يُفسد قواعد اللعب.
      for (final path in [
        'agora_token_worker/src/goalball_match.js',
        'agora_token_worker/src/ninety_nine_match.js',
      ]) {
        final source = File(path).readAsStringSync();
        expect(
          source.contains('16000'),
          isTrue,
          reason:
              '$path تغيّر: عتبة تدوير الترتيب رقم لعب مستقلّ عن مهلة الحضور. '
              'إن كان التغيير مقصوداً فحدّث هذا التعليل معه.',
        );
        expect(
          source.contains('LOST_AFTER_MS'),
          isFalse,
          reason: '$path استورد مهلة الحضور — وهي ليست معناه',
        );
      }
    });
  });

  group('العلاقات التي تحمي السلوك', () {
    test('هامش التسامح ≥ ٣ نبضات', () {
      final lostAfter = _jsConstMs(presence, 'LOST_AFTER_MS')!;
      final heartbeat = _jsConstMs(presence, 'CLIENT_HEARTBEAT_MS')!;
      final tolerance = lostAfter / heartbeat;
      expect(
        tolerance,
        greaterThanOrEqualTo(3),
        reason:
            'هامش التسامح $tolerance نبضة: أقلّ من ثلاث يُعلن فقد الاتصال لكل '
            'عضو سليم عند أي تعثّر شبكة عابر — وهو العطل الذي رُفعت المهلة من أجله',
      );
    });

    test('«الانقطاع الطويل» بين النبضة والمهلة', () {
      final lostAfter = _jsConstMs(presence, 'LOST_AFTER_MS')!;
      final heartbeat = _jsConstMs(presence, 'CLIENT_HEARTBEAT_MS')!;
      final longDisconnect = _jsConstMs(presence, 'LONG_DISCONNECT_MS')!;
      expect(
        longDisconnect,
        greaterThan(heartbeat),
        reason: 'عتبة أقصر من النبضة تُصنّف نبضة ضائعة انقطاعاً طويلاً',
      );
      expect(
        longDisconnect,
        lessThan(lostAfter),
        reason: 'عتبة أطول من المهلة لا تُقرأ أبداً',
      );
    });

    test('مهلة الاستعادة موجبة ولا تتجاوز المهلة نفسها', () {
      final lostAfter = _jsConstMs(presence, 'LOST_AFTER_MS')!;
      final grace = _jsConstMs(presence, 'RESTORE_GRACE_MS')!;
      expect(grace, greaterThan(0));
      expect(
        grace,
        lessThanOrEqualTo(lostAfter),
        reason: 'مهلة استعادة أطول من مهلة الفقدان تعني انتظاراً أطول للعودة '
            'من الانتظار للإعلان — وهي غير متّسقة',
      );
    });
  });

  group('العميل يطابق عقد الخادم', () {
    test('سجل الاتصال يُكتب من الخادم وحده، لا من العميل', () {
      // ── العقد انقلب، والسبب مقيس ────────────────────────────────────────
      //
      // كان هنا اختبار يسأل: «هل `roomLogConnectionGrace` في العميل يساوي
      // `LOST_AFTER_MS` في الخادم؟». وكان الجواب نعم، ومع ذلك لم يُكتب حدث
      // اتصال واحد في السجل أبداً: المؤقّت المحلي كان ينتظر مهلة الخادم
      // **زائد** سبعين ثانية أخرى، وأول نبضة بعد العودة تُعيد الحالة
      // `connected` وتُلغي المؤقّت قبل أن يكتب. فالشرط الذي كان الاختبار
      // يحرسه لم يكن الشرط الذي يحكم السلوك.
      //
      // والعقد الصحيح الآن: الانتقال (connected ⇄ connectionLost) يعرفه
      // `RoomPresenceObject` وحده، فهو من يكتب الحدثين. والعميل يجب ألّا
      // يملك المسار أصلاً — لأن مساراً لا يُنفَّذ يُقرأ كأنه يعمل.
      expect(
        controller.contains('roomLogConnectionGrace'),
        isFalse,
        reason:
            'بقي في العميل مؤقّت لتسجيل فقد الاتصال — وهو المسار الذي كان '
            'يُلغي نفسه قبل أن يكتب، فتبويبة «الاتصال» تبقى فارغة',
      );
      expect(
        controller.contains('_trackOwnConnectionForLog'),
        isFalse,
        reason: 'بقي استدعاء المسار الميت في `_processRoomUpdates`',
      );
      expect(
        presence.contains("'memberConnectionLost'"),
        isTrue,
        reason: 'لا أحد يكتب حدث فقد الاتصال — السجل سيبقى فارغاً',
      );
      expect(
        presence.contains("'memberConnectionRestored'"),
        isTrue,
        reason: 'لا أحد يكتب حدث استعادة الاتصال',
      );
    });

    test('نبضة العميل في المصدرين تساوي النبضة المرجعية في العقد', () {
      final heartbeat = _jsConstMs(presence, 'CLIENT_HEARTBEAT_MS')!;
      final uiSeconds =
          _dartDurationSeconds(presenceUi, '_roomPresenceTimer = Timer.periodic(');
      final controllerSeconds = _dartDurationSeconds(
        controller,
        '_presenceHeartbeatTimer = Timer.periodic(',
      );
      expect(uiSeconds, isNotNull,
          reason: 'نبضة `room_detail_presence` غير مقروءة');
      expect(controllerSeconds, isNotNull,
          reason: 'نبضة `active_room_controller` غير مقروءة');
      expect(
        uiSeconds! * 1000,
        heartbeat,
        reason: 'نبضة الواجهة ($uiSeconds s) خالفت النبضة المرجعية في العقد',
      );
      expect(
        controllerSeconds! * 1000,
        heartbeat,
        reason: 'نبضة المتحكّم ($controllerSeconds s) خالفت النبضة المرجعية',
      );
    });

    test('نبضة العميل ≤ ثلث المهلة (شرط الهامش نفسه)', () {
      final lostAfter = _jsConstMs(presence, 'LOST_AFTER_MS')!;
      final uiSeconds =
          _dartDurationSeconds(presenceUi, '_roomPresenceTimer = Timer.periodic(')!;
      expect(
        uiSeconds * 1000 * 3,
        lessThanOrEqualTo(lostAfter),
        reason: 'نبضة أبطأ من ثلث المهلة تُهدر الهامش الذي بُني عليه الإصلاح',
      );
    });
  });

  group('الإخفاء ليس فقداناً', () {
    test('مسار دورة الحياة لا يُرسل disconnected', () {
      const screenPath =
          'lib/src/features/rooms/presentation/room_detail_screen.dart';
      final screen = File(screenPath).readAsStringSync();
      final body = _methodBody(screen, 'void didChangeAppLifecycleState');
      expect(body, isNotEmpty, reason: 'لم يُعثر على معالج دورة الحياة');
      final lifecycle = _liveLines(body).join('\n');
      expect(
        lifecycle.contains('disconnected('),
        isFalse,
        reason:
            'الإخفاء خروج مقصود لا انقطاع: إرسال `disconnected` يُعلن «فقد الاتصال» '
            'أمام كل من في الغرفة لمجرد قفل الشاشة، ثم «استعادة» لصاحبه بلا فقدان',
      );
      expect(
        lifecycle.contains('_pauseRoomPresenceHeartbeat()'),
        isTrue,
        reason: 'الإخفاء يجب أن يوقف النبضة عمداً',
      );
      expect(
        lifecycle.contains('_resumeRoomPresenceHeartbeat()'),
        isTrue,
        reason: 'العودة يجب أن تعيد النبضة وتسأل الخادم عن الحالة الحقيقية',
      );
    });
  });
}
