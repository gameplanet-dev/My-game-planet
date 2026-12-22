import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/features/games/imported/dark-island/game_live_client.dart';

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

/// عقد التأثيرات الزمنية والاستعلامات في جزيرة الظلام (د٩ · د١١ · د١٢).
///
/// **وأربعة أشياء تُحرس هنا، وكلها بقرار من المالك:**
///
/// 1. **انتهاء التأثير يُبلَّغ عنه.** الحدثان `speed_expired` و
///    `invisibility_expired` كانا **مربوطين بالصوت في العميل** (`speed_end.wav`
///    و`invisibility_end.wav`) ولا يُصدرهما الخادم قطّ. فالنقص كان من طرف
///    الخادم وحده، والدليل أن الملفّين موجودان فعلاً — ولذلك يُفحص وجودهما
///    **على القرص** لا في النصّ: ربطُ حدث بملفّ غير موجود ليس إصلاحاً.
/// 2. **زرّا التأثيرين عند الحاجة فقط.** كانا معروضين دائماً ولو لم يكن للتأثير
///    وجود، فيُعلن «المتبقي ٠ دقيقة و٠ ثانية».
/// 3. **الهارد يسأل عن رفاقه.** كان `queryRunners` موصداً في وجهه بلا سبب.
/// 4. **الحقلان الجديدان في اللقطة** (`runnerCount` · `effects`) يُقرآن
///    ويُنقلان في `copyWith` — وهو **موضع سقط فعلاً** أثناء كتابة هذا التغيير:
///    حقل يُضاف إلى الباني ويُنسى في `copyWith` يُصفَّر عند كل تحديث صامتاً.
///
/// **وحراسة المصدر هنا للبنية، والحراسة السلوكية في**
/// `agora_token_worker/test/imported_games/dark-island/effects_expiry_test.mjs`
/// — لأن `flutter test` لا يشغّل Worker ولا يملك مقبساً يُغذّي اللوحة بلقطة.
/// **ويُزيل التعليقات قبل الفحص:** الكود المحذوف مذكور في تعليق يشرح حذفه،
/// فالبحث النصّي الساذج يلتقط الشرح لا الكود — وقد وقع هذا فعلاً في هذا الملف.
String code(String source) => source
    .split('\n')
    .where((line) => !line.trimLeft().startsWith('//'))
    .join('\n');

String read(String path) => code(_readSrcWithParts(path));

void main() {
  const panelPath =
      'lib/src/features/games/imported/dark-island/game_panel.dart';
  const matchPath =
      'agora_token_worker/src/imported_games/dark-island/match.js';

  // ── د١٢: انتهاء التأثيرات ────────────────────────────────────────────────
  group('د١٢ — انتهاء التأثير يُبلَّغ عنه', () {
    late String panel;

    setUpAll(() => panel = read(panelPath));

    test('الحدثان مُعالجان في إعلان العميل', () {
      for (final event in ['speed_expired', 'invisibility_expired']) {
        expect(
          panel.contains("case '$event':"),
          isTrue,
          reason: 'حدث يُصدره الخادم ولا يعرف العميل كيف يُعلنه = صمت',
        );
      }
    });

    test('صوت كل حدث موجود على القرص لا في النصّ وحده', () {
      // **وهذا هو الدليل على أن الحدثين مقصودان لا مخترعان**: العميل كان
      // يربطهما بملفّين موجودين فعلاً وينتظر حدثاً لا يأتي. فحذف الملفّ أو
      // تغيير اسمه يجعل الحراسة تسقط، وكذلك حذف الربط من العميل.
      for (final entry in const {
        'speed_expired': 'speed_end.wav',
        'invisibility_expired': 'invisibility_end.wav',
      }.entries) {
        expect(
          panel.contains("'${entry.key}' => '${entry.value}'"),
          isTrue,
          reason: 'ربط ${entry.key} بصوته أُزيل',
        );
        expect(
          File('assets/audio/games/dark-island/${entry.value}').existsSync(),
          isTrue,
          reason: 'صوت ${entry.key} غير موجود على القرص — الحدث سيُعلن صامتاً',
        );
      }
    });

    test('صياغة الانتهاء تسمّي صاحبه لغيره وتخاطب صاحبه', () {
      // ولو كانت الصياغة عامّة كما في `speed_activated` لما عرف الحارس **مَن**
      // عاد مرئياً في لعبة فيها خمسة لاعبين، وعليه يُبنى قرار مطاردة.
      //
      // **والحكم على كل حدث على حدة لا على الملف.** وأول كتابة لهذا الحارس
      // كانت `panel.contains('_effectEnded(')` — وهي تمرّ لو نادى عليه حدث
      // واحد وبقي الآخر عامّاً. وقد كشف ذلك **تكذيبُ الحراسة**: نُزع النداء من
      // `invisibility_expired` وحده فنجح الاختبار. فالحكم الآن يستخرج كتلة كل
      // حدث ويطلب النداء **فيها**، فلا يمرّ نصفُ الإصلاح.
      for (final event in const ['speed_expired', 'invisibility_expired']) {
        final start = panel.indexOf("case '$event':");
        expect(start, isNot(-1), reason: 'الحدث $event غير مُعالج في العميل');

        final rest = panel.substring(start + 1);
        final next = RegExp(r"case '").firstMatch(rest);
        final block = next == null ? rest : rest.substring(0, next.start);

        expect(
          block.contains('_effectEnded('),
          isTrue,
          reason: 'حدث $event يُعلن صياغة عامّة — «انتهى الاختفاء» بلا اسم '
              'لا يقول لمن سمعه عمّن يتحدث',
        );
      }
      expect(panel.contains("'player': _displayNameFor(userId)"), isTrue);
    });

    test('الخادم يُصدر الحدثين ويمسح حقلهما', () {
      final match = read(matchPath);
      expect(
        // سلسلة خام: `${effect}` نصّ في جافاسكربت لا استيفاء في دارت.
        match.contains(r'`${effect}_expired`'),
        isTrue,
        reason: 'الخادم لا يُصدر حدث الانتهاء',
      );
      // **والمسح شرطٌ للجدولة لا تنظيف**: بلا مسح يبقى الموعد المنتهي أصغر
      // عنصر في `scheduleNextAlarm`، فيُعاد تسليحه أبداً ⇒ عاصفة إنذارات.
      expect(
        match.contains('player.cards[field] = null;'),
        isTrue,
        reason: 'بلا مسح للحقل يعود الموعد المنتهي أصغرَ عنصر في الجدولة',
      );
    });

    test('موعد التأثير مُدرج في الجدولة ومُسلَّح عند التفعيل', () {
      final match = read(matchPath);
      expect(
        match.contains('p.cards?.speedUntil, p.cards?.invisibilityUntil'),
        isTrue,
        reason: 'استحقاق التأثيرات خارج قائمة الجدولة — لا أحد يُبلّغ عند الانتهاء',
      );
      // ولا تكفي القائمة: `saveAndBroadcast` لا يجدول، فمن كتب الحالة الزمنية
      // عليه أن ينادي الجدولة من موضعه.
      final useSpeed = match.substring(
        match.indexOf('useSpeed(player) {'),
        match.indexOf('useInvisibility(player) {'),
      );
      expect(
        useSpeed.contains('scheduleNextAlarm()'),
        isTrue,
        reason: 'تفعيل السرعة يُكتب بلا جدولة ⇒ ع٣ نفسه: حالة زمنية بلا من ينفّذها',
      );
    });
  });

  // ── د١١: الأزرار عند الحاجة ──────────────────────────────────────────────
  group('د١١ — زرّا التأثيرين عند الحاجة فقط', () {
    late String panel;

    setUpAll(() => panel = read(panelPath));

    test('كل إجراء استعلام مشروط بسياقه — لا إجراء دائم بلا معنى', () {
      // في واجهة الإيماءات الموحدة، تجمعت أوامر الاستعلام في
      // `_buildCustomSemanticsActions` لـ TalkBack (و`_handleTwoFingerGesture`
      // للسحب بإصبعين). كل إجراء استعلام في `CustomSemanticsAction` لا بدّ أن
      // يسبقه `if (` يضمن ملاءمته للدور والحالة (الرفاق عند `runnerCount > 1`،
      // والتأثيرات عند سريانها فقط).
      final lines = panel.split('\n');
      final actionLines = RegExp(
        r"CustomSemanticsAction\(label: strings\.text\('(?:أين |كم يتبقى )",
      )
          .allMatches(panel)
          .map((match) => panel.substring(0, match.start).split('\n').length)
          .toList();

      expect(
        actionLines.length,
        5,
        reason: 'عدد إجراءات الاستعلام تغيّر — راجع شروطها معه',
      );
      for (final lineNumber in actionLines) {
        final before = lines.sublist(lineNumber - 4, lineNumber - 1);
        expect(
          before.any((line) => line.trimLeft().startsWith('if (')),
          isTrue,
          reason: 'إجراء استعلام في السطر $lineNumber بلا شرط — سيُعرض دائماً',
        );
      }
    });

    test('الشرطان محسوبان على الخادم لا على ساعة الجهاز', () {
      expect(
        panel.contains("if (_snapshot.effects['speed'] == true)") &&
            panel.contains("if (_snapshot.effects['invisibility'] == true)"),
        isTrue,
        reason: 'الحكم على تأثير قائم يجب أن يقرأ `effects` المحسوب على الخادم',
      );
      // **ومقارنة مؤقّت التأثير بساعة الجهاز هي البديل المرفوض:** جهاز متقدّم
      // يُخفي الزر قبل انتهاء التأثير فيفقد اللاعب قدرة قائمة.
      //
      // **وكان الفحص يمنع `DateTime.now()` في اللوحة كلها — وهو أوسع من
      // مقصوده.** فاللوحة تستعمل ساعة الجهاز استعمالاً مشروعاً: **عدّاد إنزال
      // الطائرة** (`darkIslandPlaneDropSecondsLeft`) الذي يُعلَن للاعب. فمنعها
      // كليًّا جعل هذا الفحص **لا يمرّ أبداً** ما دام العدّاد قائماً — أي حارس
      // يفشل دائماً، فيُتعلَّم تجاهله ويمرّ تحته العطل الحقيقي حين يقع.
      //
      // **والضبط الصحيح:** كل استعمال لساعة الجهاز في اللوحة يجب أن يقع **داخل
      // نداء عدّاد الطائرة** — وإلا فهو استعمال غير معلَن. وهذا يقيس ما قُصد
      // فعلاً، ويسقط لو عاد الحكم على التأثير إلى ساعة الجهاز.
      final lines = panel.split('\n');
      var clockUses = 0;
      for (var i = 0; i < lines.length; i++) {
        if (!lines[i].contains('DateTime.now().millisecondsSinceEpoch')) {
          continue;
        }
        clockUses++;
        final context = lines
            .sublist((i - 5).clamp(0, lines.length), i + 1)
            .join('\n');
        expect(
          context.contains('darkIslandPlaneDropSecondsLeft('),
          isTrue,
          reason:
              'ساعة الجهاز في السطر ‎${i + 1}‎ خارج عدّاد إنزال الطائرة — '
              'جهاز مضبوط خطأً قد يُخفي قدرة قائمة',
        );
      }
      expect(
        clockUses,
        greaterThan(0),
        reason: 'لا ساعة جهاز في اللوحة أصلاً — تغيّر العدّاد أو أُزيل',
      );
    });
  });

  // ── د٩: زر الرفاق ────────────────────────────────────────────────────────
  group('د٩ — الهارب يسأل عن رفاقه', () {
    late String panel;
    late String match;

    setUpAll(() {
      panel = read(panelPath);
      match = read(matchPath);
    });

    test('الخادم يسمح للهارب ويمنع المتفرّج بالبناء', () {
      expect(
        match.contains('!["guardian", "runner"].includes(player.role)'),
        isTrue,
        reason: 'الاستعلام ما زال موصداً في وجه الهارب',
      );
      // **والقائمة المسموح بها لا «ما ليس حارساً»**: الشرط الأول يمنع
      // المتفرّج والمُقصى بالبناء، لا بالمصادفة.
      expect(
        match.contains('player.role !== "guardian") return this.sendError(socket, "not_allowed"'),
        isFalse,
        reason: 'عاد الشرط القديم — المتفرّج سيسأل عن الهاربين',
      );
    });

    test('إجراء الرفاق مشروط بعدد الرفاق لا معروضاً دائماً', () {
      expect(
        panel.contains("if (_snapshot.role == 'runner' && _snapshot.runnerCount > 1)"),
        isTrue,
        reason: 'إجراء بلا رفيق يسأل عن نفسه — وهو ما يعرفه أصلاً',
      );
      expect(panel.contains("strings.text('أين الرفاق؟')"), isTrue);
    });

    test('المعامل الميت visibleToRunner أُزيل', () {
      expect(
        panel.contains('visibleToRunner'),
        isFalse,
        reason: 'معامل يُكتب في النداء ولا يُقرأ يوهم بأنه يحكم ظهور الزر',
      );
    });

    test('runnerCount يُصدَّر في اللقطة ويُقرأ في العميل', () {
      final snapshotFor = match.substring(
        match.indexOf('snapshotFor(player) {'),
        match.indexOf('broadcast(message) {'),
      );
      expect(
        snapshotFor.contains('runnerCount,'),
        isTrue,
        reason: 'العدد يُحسب لصحة الحارسة ثم يُرمى — ولا يصل إلى العميل',
      );
      expect(snapshotFor.contains('effects: {'), isTrue);

      final client = read(
        'lib/src/features/games/imported/dark-island/game_live_client.dart',
      );
      expect(client.contains("json['runnerCount']"), isTrue);
      expect(client.contains("json['effects']"), isTrue);
    });
  });

  // ── الحقلان الجديدان: القراءة والنقل ────────────────────────────────────
  group('لقطة العميل تقرأ الحقلين الجديدين وتنقلهما', () {
    test('fromJson يقرأ runnerCount وeffects', () {
      final snapshot = DarkIslandSnapshot.fromJson(const {
        'runnerCount': 3,
        'effects': {'speed': true, 'invisibility': false},
      });

      expect(snapshot.runnerCount, 3);
      expect(snapshot.effects['speed'], isTrue);
      expect(snapshot.effects['invisibility'], isFalse);
    });

    test('غياب الحقلين لا يُسقط القراءة: صفر وبلا تأثير', () {
      // وهو ما يحدث فعلاً مع **خادم قديم** ولقطة لم تُحدَّث: العميل الجديد
      // يقرأ لقطة بلا الحقلين، فلا يجوز أن ينهار ولا أن يظهر زرّان دائمان.
      final snapshot = DarkIslandSnapshot.fromJson(const {});

      expect(snapshot.runnerCount, 0);
      expect(snapshot.effects, isEmpty);
    });

    test('copyWith ينقل الحقلين — وإلا صُفِّرا عند كل تحديث', () {
      // **وهذا موضع سقط فعلاً** أثناء كتابة هذا التغيير: الحقل يُضاف إلى
      // الباني ويُنسى في `copyWith`، فيعود صفراً في كل نسخة **بصمت** — وأثره
      // أن زرّ الرفاق يختفي دائماً وزرّي التأثيرين كذلك. فالحارس هنا.
      final base = DarkIslandSnapshot.fromJson(const {
        'runnerCount': 3,
        'effects': {'speed': true},
      });

      final copy = base.copyWith(phase: 4);

      expect(copy.phase, 4);
      expect(copy.runnerCount, 3, reason: 'الحقل سقط في copyWith — صار صفراً');
      expect(copy.effects['speed'], isTrue, reason: 'الحقل سقط في copyWith');
    });
  });

  // ── النصوص: لا سقوط إلى العربية ──────────────────────────────────────────
  group('نصوص التأثيرات والرفاق مترجمة', () {
    test('لا مفتاح يسقط إلى العربية في en/fr/es', () {
      const keys = [
        'أين الرفاق؟',
        'انتهت زيادة سرعة {player}',
        'انتهت زيادة سرعتك، عادت حركتك عادية',
        'انتهى اختفاء {player}',
        'انتهى اختفاؤك، عدت مرئياً',
      ];

      for (final language in ['en', 'fr', 'es']) {
        final strings = AppStrings.forLanguageCode(language);
        for (final key in keys) {
          final value = strings.text(key);
          expect(
            value,
            isNot(equals(key)),
            reason: '«$key» يسقط إلى العربية في $language',
          );
          expect(value.trim(), isNotEmpty);
        }
      }
    });

    test('كل مفتاح يحفظ معامله في الترجمات', () {
      // ولو أُسقط `{player}` من ترجمة لَبقي الاسم خارج الجملة، وهو أسوأ من
      // غيابه: جملة تُعلن اسم شخص لا موضع له فيها.
      for (final language in ['en', 'fr', 'es']) {
        final strings = AppStrings.forLanguageCode(language);
        for (final key in const [
          'انتهت زيادة سرعة {player}',
          'انتهى اختفاء {player}',
        ]) {
          expect(
            strings.text(key, {'player': 'X'}),
            contains('X'),
            reason: 'الترجمة في $language أسقطت معامل {player}',
          );
        }
      }
    });
  });
}
