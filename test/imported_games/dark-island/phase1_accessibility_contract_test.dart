import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/features/games/imported/dark-island/panel_rules.dart';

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

/// عقد المرحلة الأولى من جزيرة الظلام — جهة العميل وقارئ الشاشة.
///
/// **ما يحرسه هذا الملف خمسة عيوب مقيسة، لا مخاوف نظرية.** وكلها وُجدت بتدقيق
/// المرحلة الأولى، وأخطرها لم يكن في المرحلة الأولى وحدها لكنه **يبدأ فيها**:
///
/// 1. **عاصفة إعلان الموقع.** اللوحة كانت تُعلن موقع اللاعب عند كل لقطة تصلها،
///    واللقطة تصل عند كل فعل من **أي** لاعب (`broadcastSnapshots` تبثّ إلى كل
///    المقابس). فقِيس أن خطوة واحدة من الحارس تُنتج لقطة إلى هارب ساكن لا
///    تغيّر في حالته شيء، وأن الحارس الساكن في `center:25` يستقبل ثلاث لقطات
///    أثناء الإنزال وحده. والأثر المركّب أخطر من الضجيج: كل إعلان يخفض صوت
///    اللعبة إلى ٠٫٢٢ لمدة ١٤٠٠ مللي ويُعيد المؤقّت من أوله، وبوت الحارس
///    الصعب يتصرّف كل ٧٥٠–١٣٠٠ مللي — فالخفض يصير دائماً، ووقع الخطوات
///    وأجواء المنطقة (وهي المعلومة المكانية الوحيدة للاعب الكفيف) تبقى عند ٢٢٪.
/// 2. **لا عدّاد للعشر ثوانٍ.** `planeDrop.endsAt` كان يُقرأ من الخادم ويُخزَّن
///    ولا يُستعمل في أي موضع — والمهلة قاتلة (`plane_crash`).
/// 3. **صوت الطائرة على مشغل المؤثرات الواحد.** فأول هبوط هارب آخر يقتله،
///    والهارب في الطائرة (`region == null`) كان يسمع أجواء **غابة الشرق** —
///    دلالة مكان كاذبة في لعبة الصوت فيها هو الملاحة.
/// 4. **ثقب إعادة الاتصال.** حدث `started` لا يُعاد إرساله، فمن انقطع ثانيةً
///    كان يرى زرّ النزول بلا إعلان ومع مهلة قاتلة.
/// 5. **خمسة عشر رمز خطأ بلا نصّ** تنهار إلى «تعذر تنفيذ العملية»، وأخطرها في
///    المرحلة الأولى `already_jumped` و`plane_drop_inactive` — والنقر المزدوج
///    على زرّ النزول متوقّع من لاعب لا يرى أن نقرته الأولى نجحت.
///
/// **ولماذا دالة نقيّة لكل قرار؟** لأن `_announceSnapshot` و`_syncPlaneDropCountdown`
/// خاصّتان ولا تُقاسان بلا تشغيل شبكة وFirebase. فالقرار يُخرَج إلى دالة
/// نقيّة تُقاس، ويبقى في الواجهة **تنفيذه** لا **حكمه** — وهو النمط نفسه في
/// `shouldShowDarkIslandPanel` و`darkIslandConnectionAsset`.
void main() {
  /// يُزيل التعليقات قبل أي فحص نصّي.
  ///
  /// **وهذا ليس تجميلاً:** الكود المحذوف مذكور في تعليق يشرح سبب حذفه، فالبحث
  /// يلتقط التعليق لا الكود. ولو «أُصلح» الفحص بتغيير التعليق لصار يقيس جودة
  /// الشرح لا سلامة الكود — وهذا أسوأ من غيابه لأنه يوهم بحراسة قائمة.
  String code(String source) => source
      .split('\n')
      .where((line) => !line.trimLeft().startsWith('//'))
      .join('\n');

  String panelSource() => code(
    _readSrcWithParts('lib/src/features/games/imported/dark-island/game_panel.dart'),
  );

  /// موضع القوس المقابل لـ[openIndex]، مع تجاهل النصوص والتعليقات.
  ///
  /// ويعيد `-1` إن لم يُغلق — فلا يُخفي الفشل وراء جسم مقطوع.
  int matchingBrace(String source, int openIndex, String open, String close) {
    var depth = 0;
    var quote = '';
    for (var index = openIndex; index < source.length; index++) {
      final char = source[index];
      if (quote.isNotEmpty) {
        // `\'` داخل النصّ ليس إغلاقاً، و`\"` مثله.
        if (char == r'\') {
          index++;
        } else if (char == quote) {
          quote = '';
        }
        continue;
      }
      if (char == "'" || char == '"') {
        quote = char;
        continue;
      }
      if (char == '/' &&
          index + 1 < source.length &&
          source[index + 1] == '/') {
        final newline = source.indexOf('\n', index);
        if (newline < 0) break;
        index = newline;
        continue;
      }
      if (char == open) depth++;
      if (char == close) {
        depth--;
        if (depth == 0) return index;
      }
    }
    return -1;
  }

  /// جسم دالة من المصدر، **بمطابقة قوسها المفتوح بقوسه المقابل**.
  ///
  /// **ولا يستعمل `expect`:** فبعض النداءات تقع في `setUpAll` حيث لا سياق
  /// اختبار، فيُرمى استثناء لا علاقة له بالفحص. ويرمي `StateError` بدلاً من
  /// ذلك، فيظهر السبب الحقيقي: التوقيع لم يوجد.
  ///
  /// **ولماذا مطابقة لا بحثاً عن `\n  }`؟** لأن قاعدة «أول قوس في العمود
  /// الثاني هو نهاية الدالة» صحيحة لدالة لا تُغلق كتلةً في العمود الثاني —
  /// **وكاذبة على `announcementFor`**: كتل `if` فيه تُغلق في العمود الثاني
  /// نفسه، فانتهى الجسم عند أولها، وقرأ الفحص **ربع الدالة** ثم أبلغ عن
  /// اثني عشر رمزاً «بلا نصّ» **وكلّها لها نصوص في الأسطر التي لم يُقرأها**.
  ///
  /// **وهذا هو العطل الذي يجب أن يُخاف منه:** فحصٌ يقرأ جزءاً من مرجعه
  /// يُحمّرّ على كود سليم فيُدفن، أو يُخضِرّ على كود معطوب فيُطمئن — والحالتان
  /// أسوأ من غياب الفحص، لأن الغياب معلوم. وقد ظهر هنا **إيجاباً كاذباً**،
  /// وهو أخفّ الوجهين: كُشف بالنظر في المرجع لا بتعديل الفحص حتى يخضرّ.
  ///
  /// ويبدأ الجسم من قوسه لا من قائمة وسائطه: `announcementFor({...})` يحمل
  /// `{` في وسائطه، فلو عُدّ من التوقيع لانتهى عند `})`.
  String functionBody(String source, String signature) {
    final start = source.indexOf(signature);
    if (start < 0) throw StateError('لم يُوجد التوقيع: $signature');
    final params = source.indexOf('(', start);
    if (params < 0) throw StateError('لا قائمة وسائط: $signature');
    final paramsEnd = matchingBrace(source, params, '(', ')');
    if (paramsEnd < 0) throw StateError('قائمة وسائط غير مُغلقة: $signature');
    final body = source.indexOf('{', paramsEnd);
    if (body < 0) throw StateError('لا جسم للدالة: $signature');
    final bodyEnd = matchingBrace(source, body, '{', '}');
    if (bodyEnd < 0) throw StateError('جسم غير مُغلق: $signature');
    return source.substring(start, bodyEnd + 1);
  }

  group('إعلان الموقع — عند تغيّره وحده', () {
    test('البصمة تدمج المنطقة والمسافة في قيمة واحدة', () {
      // ولماذا دمج لا مقارنة حقلين: فرعان يعنيان فرعاً يُنسى، فيعود الإعلان
      // الزائد بصورة أصغر. والقيمة الواحدة تجعل القرار مقارنة لا يمكن أن
      // يُنسى نصفها.
      expect(
        darkIslandPositionSignature(region: 'south', distance: 10),
        'south:10',
      );
      expect(
        darkIslandPositionSignature(region: 'north', distance: 0),
        isNot(darkIslandPositionSignature(region: 'north', distance: 1)),
      );
    });

    test('الموقع نفسه ⇒ لا إعلان (وهذا هو العطل المقيس)', () {
      expect(
        shouldAnnounceDarkIslandPosition(current: 'south:10', last: 'south:10'),
        isFalse,
        reason: 'هذا ما كان يسمعه هارب ساكن عند كل خطوة للحارس',
      );
    });

    test('أول موقع ⇒ إعلان، فالغياب ليس تغيّراً بل لم يُقل شيء بعد', () {
      expect(
        shouldAnnounceDarkIslandPosition(current: 'north:0', last: null),
        isTrue,
      );
    });

    test('تغيّر المسافة وحدها ⇒ إعلان', () {
      expect(
        shouldAnnounceDarkIslandPosition(current: 'south:10', last: 'south:9'),
        isTrue,
      );
    });

    test('تغيّر المنطقة وحدها ⇒ إعلان', () {
      expect(
        shouldAnnounceDarkIslandPosition(current: 'east:0', last: 'south:0'),
        isTrue,
      );
    });

    test('الحارس الساكن في الوسط لا يُعلَن له شيء أثناء الإنزال', () {
      // محاكاة اللقطات الثلاث التي يستقبلها الحارس في مهلة الإنزال (قفزة ×٢
      // ثم `plane_drop_ended`): البصمة لا تتغيّر، فالإعلان يقع **مرّة واحدة**
      // لا ثلاثاً. وهذا هو الفرق بين ١ و٣ إعلانات في عشر ثوانٍ.
      const guardianPosition = 'center:25';
      String? last;
      var announcements = 0;
      for (var i = 0; i < 3; i += 1) {
        if (shouldAnnounceDarkIslandPosition(
          current: guardianPosition,
          last: last,
        )) {
          announcements += 1;
          last = guardianPosition;
        }
      }
      expect(announcements, 1);
    });

    test('اللوحة تستشير الحارس قبل الإعلان — والشرط قبل النداء', () {
      final body = functionBody(panelSource(), 'void _announceSnapshot(');
      final guardAt = body.indexOf('shouldAnnounceDarkIslandPosition(');
      final announceAt = body.indexOf("_announceKey('المنطقة {region}، {distance} متر'");
      expect(guardAt, greaterThanOrEqualTo(0), reason: 'الحارس غائب');
      expect(announceAt, greaterThan(guardAt), reason: 'الحارس بعد الإعلان — لا يمنع شيئاً');
    });

    test('إعلان الحدث يُثبت البصمة ولا يُلغيها', () {
      // لو لم تُسجَّل بصمة الحدث لظنّت اللقطة التالية أن الموقع «جديد» فأعلنته
      // ثانيةً — أي أن الإصلاح كان سيُنقض من داخل الحارس نفسه.
      final body = functionBody(panelSource(), 'void _announceSnapshot(');
      final flagAt = body.indexOf('_positionAnnouncedByEvent');
      expect(flagAt, greaterThanOrEqualTo(0));
      final tail = body.substring(flagAt);
      expect(
        tail.contains('_lastAnnouncedPosition ='),
        isTrue,
        reason: 'فرع الحدث يخرج بلا تسجيل بصمة ⇒ الإعلان يتكرّر بعد لقطة',
      );
    });

    test('منارة الإمداد لا تُشغَّل عند كل لقطة', () {
      final body = functionBody(panelSource(), 'void _announceSnapshot(');
      expect(
        body.contains('_lastBeaconGap'),
        isTrue,
        reason: 'المنارة كانت تُشغَّل عند كل لقطة ما دام الفرق ≤ ١٠',
      );
    });
  });

  group('عدّاد مهلة الإنزال — مشتقّ من موعد الخادم', () {
    test('المتبقّي يُحسب من endsAt لا من رقم في المعجم', () {
      expect(darkIslandPlaneDropSecondsLeft(endsAt: 10000, nowMs: 0), 10);
      expect(darkIslandPlaneDropSecondsLeft(endsAt: 10000, nowMs: 5000), 5);
    });

    test('التقريب لأعلى: ٤٫٢ ثانية متبقية تُعلَن ٥ لا ٤', () {
      // التقريب للأسفل يوهم بوقت أقلّ مما بقي، وهو الخطأ الذي يقتل لاعباً
      // واثقاً أنه بقي له وقت.
      expect(darkIslandPlaneDropSecondsLeft(endsAt: 10000, nowMs: 5800), 5);
    });

    test('انتهت المهلة ⇒ صفر لا سالب', () {
      expect(darkIslandPlaneDropSecondsLeft(endsAt: 10000, nowMs: 10000), 0);
      expect(darkIslandPlaneDropSecondsLeft(endsAt: 10000, nowMs: 60000), 0);
    });

    test('بلا موعد ⇒ صفر (لا انفجار بطرح null)', () {
      expect(darkIslandPlaneDropSecondsLeft(endsAt: null, nowMs: 1000), 0);
      expect(darkIslandPlaneDropSecondsLeft(endsAt: 0, nowMs: 1000), 0);
    });

    test('الإعلان عند ٥ و٣ و١ وحدها', () {
      for (final second in [5, 3, 1]) {
        expect(
          shouldAnnounceDarkIslandPlaneDropCountdown(second),
          isTrue,
          reason: 'الثانية $second يجب أن تُعلَن',
        );
      }
      // ولا إعلان كل ثانية: كل إعلان يخفض الصوت ١٤٠٠ مللي، فإعلان كل ثانية
      // يجعل الخفض دائماً — وهو العطل الذي جاء الإصلاح ليعالجه.
      for (final second in [10, 9, 8, 7, 6, 4, 2, 0]) {
        expect(
          shouldAnnounceDarkIslandPlaneDropCountdown(second),
          isFalse,
          reason: 'الثانية $second إعلان زائد',
        );
      }
    });

    test('العدّاد يُلغى في dispose', () {
      final body = functionBody(panelSource(), 'void dispose() {');
      expect(
        body.contains('_planeDropTicker?.cancel()'),
        isTrue,
        reason: 'مؤقّت يعيش بعد dispose ينادي الإعلان على context ميت',
      );
    });

    test('العدّاد للهارب وحده — لا للحارس', () {
      final body = functionBody(panelSource(), 'void _syncPlaneDropCountdown(');
      expect(body.contains("snapshot.role == 'runner'"), isTrue);
      expect(
        body.contains("snapshot.role == 'guardian'"),
        isFalse,
        reason: 'الحارس بلا مهلة ولا فعل مطلوب، فإعلان رقم له صوت بلا فعل',
      );
    });
  });

  group('أجواء المرحلة الأولى — خانة واحدة للطائرة والمنطقة', () {
    test('أثناء الإنزال: صوت الطائرة مهما كانت المنطقة', () {
      // والمنطقة `null` هي حال الهارب الذي لم يقفز — وهي الحال التي كانت
      // تسقط على `island_forest_east_loop` فيسمع غابة الشرق وهو في الطائرة.
      for (final region in <String?>[
        'north',
        'south',
        'east',
        'west',
        'center',
        null,
      ]) {
        expect(
          darkIslandAmbienceAsset(
            phase: 1,
            region: region,
            planeDropActive: true,
          ),
          'airplane_overflight_loop.wav',
          reason: 'المنطقة $region أثناء الإنزال',
        );
      }
    });

    test('بعد الإنزال: أجواء المنطقة', () {
      expect(
        darkIslandAmbienceAsset(
          phase: 1,
          region: 'north',
          planeDropActive: false,
        ),
        'island_wind_north_loop.mp3',
      );
      expect(
        darkIslandAmbienceAsset(
          phase: 1,
          region: null,
          planeDropActive: false,
        ),
        isNot('airplane_overflight_loop.wav'),
      );
    });

    test('صوت المحرك أعلى من الأجواء الخلفية', () {
      expect(
        darkIslandAmbienceVolume(
          phase: 1,
          planeDropActive: true,
          asset: 'airplane_overflight_loop.wav',
        ),
        greaterThan(
          darkIslandAmbienceVolume(
            phase: 1,
            planeDropActive: false,
            asset: 'island_wind_north_loop.mp3',
          ),
        ),
      );
    });

    test('صوت المحرك لا يُشغَّل من مشغل المؤثرات', () {
      // `playImportedGameEffect` تنادي `stop()` أولاً، فأول هبوط هارب آخر يقتل
      // صوت المحرك لمن لم يقفز — وقد قِيس أن مدّته ٥٫٠٠ ثانية بالضبط.
      final controller = code(
        File('lib/src/features/games/imported/dark-island/game_panel_audio.dart')
            .readAsStringSync(),
      );
      expect(
        controller.contains("_play('airplane_overflight_loop.wav'"),
        isFalse,
        reason: 'صوت المحرك عاد إلى مشغل المؤثرات الواحد',
      );
      expect(controller.contains('darkIslandAmbienceAsset('), isTrue);
    });
  });

  group('تعليمات الإنزال — تُسمَع دائماً، مرّة واحدة', () {
    test('لا رقم مكتوب في نصّ التعليمات', () {
      final source = panelSource();
      expect(
        source.contains(
          'لقد وصلت إلى الجزيرة، يرجى النزول من الطائرة خلال {seconds} ثوانٍ',
        ),
        isTrue,
        reason: 'المدة تُشتقّ من موعد الخادم لا من رقم في المعجم',
      );
      expect(
        source.contains('خلال 10 ثوانٍ'),
        isFalse,
        reason: 'رقم مكتوب في موضع ثانٍ ⇒ الإعلان يكذب إن تغيّرت المدة',
      );
    });

    test('مسار اللقطة يُعلن التعليمات إن فاتت — وهو ما يغطّي إعادة الاتصال', () {
      // حدث `started` لا يُعاد إرساله، فمن انقطع ثانيةً كان يرى الزرّ بلا
      // إعلان ومع مهلة قاتلة.
      final source = panelSource();
      expect(source.contains('void _briefPlaneDropIfMissed('), isTrue);
      expect(
        source.contains('_briefPlaneDropIfMissed(snapshot)'),
        isTrue,
        reason: 'الدالة موجودة ولا يناديها أحد ⇒ وثيقة لا حماية',
      );
      final body = functionBody(source, 'void _briefPlaneDropIfMissed(');
      expect(
        body.contains('_planeDropBriefed'),
        isTrue,
        reason: 'بلا حارس تُعلَن التعليمات مرّتين في المسار العادي',
      );
    });

    test('حدث البدء يُثبت العلم فلا تكرار', () {
      final body = functionBody(panelSource(), 'void _handleEvent(');
      expect(
        body.contains("if (event.name == 'started') _planeDropBriefed = true;"),
        isTrue,
      );
    });

    test('زرّ النزول له وسم صريح وتلميح', () {
      // الزرّ يظهر في مهلة قاتلة عشر ثوانٍ، ومن لا يرى الشاشة يحتاج أن يعرف
      // **اسم الزرّ** و**أن النقر المزدوج هو التنفيذ** عند بلوغه بالاستكشاف.
      final body = functionBody(
        panelSource(),
        'Widget build(BuildContext context)',
      );
      final labelAt = body.indexOf("strings.text('نزول من الطائرة')");
      expect(labelAt, greaterThanOrEqualTo(0));
      // **والوسم يُحدّ بكتلته لا بـ«ما بعد الزرّ»:** اللوحة فيها وسوم أخرى
      // بعده (وسم الإمداد مثلاً) تحمل `hint:`، فبحثٌ مفتوح يمرّ بلا أن يكون
      // للزرّ تلميح — وهو ما كان يحدث قبل إصلاح `functionBody`.
      final semanticsAt = body.lastIndexOf('Semantics(', labelAt);
      expect(semanticsAt, greaterThanOrEqualTo(0));
      final semanticsEnd = matchingBrace(
        body,
        body.indexOf('(', semanticsAt),
        '(',
        ')',
      );
      expect(semanticsEnd, greaterThan(labelAt));
      final block = body.substring(semanticsAt, semanticsEnd);
      expect(
        block.contains('hint:'),
        isTrue,
        reason: 'بلا تلميح لا يُعرف أن النقر المزدوج هو التنفيذ',
      );
      expect(block.contains('button: true'), isTrue);
      expect(block.contains('onTap:'), isTrue);
      // **ومنفّذ واحد لا منفّذان.** كان الوسم بلا `container`، فيُنشئ عقدةً
      // **أباً** للزرّ الذي يُنشئ عقدته، فيقف قارئ الشاشة عند الزرّ مرّتين
      // (قِيس بشجرة الدلالات: عقدتان بفعل نقر). والإصلاح `container: true` +
      // استثناء دلالات الزرّ الداخلي — فيبقى الوسم والتلميح والفعل في **عقدة
      // واحدة**. والحراسة السلوكية لهذا في
      // `panel_single_action_contract_test.dart`.
      expect(
        RegExp(r'\bcontainer:\s*true').hasMatch(block),
        isTrue,
        reason: 'بلا `container` يُنشئ الوسم عقدةً أباً ⇒ الزرّ مرّتين',
      );
      expect(
        block.contains('ExcludeSemantics('),
        isTrue,
        reason: 'بلا استثناء للزرّ الداخلي تبقى عقدتان للعمل الواحد',
      );
    });
  });

  group('رموز أخطاء الخادم — لكل رمز نصّ', () {
    late Set<String> serverCodes;
    late Set<String> handled;

    setUpAll(() {
      final matchSource = File(
        'agora_token_worker/src/imported_games/dark-island/match.js',
      ).readAsStringSync();
      serverCodes = RegExp(r'sendError(?:ToPlayer)?\([^,]+,\s*"([a-z_]+)"')
          .allMatches(matchSource)
          .map((match) => match.group(1)!)
          .toSet();

      final panel = panelSource();
      final panelErrors = functionBody(panel, 'String _errorText(String key) {');
      final room = code(
        File(
          'lib/src/features/games/imported/dark-island/room_actions.dart',
        ).readAsStringSync(),
      );
      final roomAnnouncements = functionBody(
        room,
        'ImportedGameAnnouncement? announcementFor(',
      );

      handled = <String>{
        ...RegExp(r"case '([a-z_]+)'").allMatches(panelErrors).map((m) => m.group(1)!),
        ...RegExp(r"'([a-z_]+)' =>").allMatches(roomAnnouncements).map((m) => m.group(1)!),
      };
    });

    test('قراءة الرموز من الخادم تنجح (الفحص نفسه لا يخضرّ فارغاً)', () {
      // **فحص لا يقرأ مرجعه فحصٌ أعمى.** لو تغيّرت صيغة `sendError` لصار
      // `serverCodes` فارغاً فيمرّ الفحص التالي بلا أن يفحص شيئاً.
      expect(serverCodes.length, greaterThan(40));
      expect(handled.length, greaterThan(40));
    });

    test('كل رمز يرسله الخادم له نصّ — لا سقوط إلى «تعذر تنفيذ العملية»', () {
      final textless = serverCodes.difference(handled).toList()..sort();
      expect(
        textless,
        isEmpty,
        reason:
            'رموز بلا نصّ = فشل بلا سبب مسموع، واللاعب لا يعرف أيّ شيء فشل ولا '
            'هل يُعيد: $textless',
      );
    });

    test('رمزا المرحلة الأولى لهما نصّ خاصّ بهما', () {
      // والنقر المزدوج على زرّ النزول متوقّع من لاعب لا يرى أن نقرته نجحت.
      expect(handled.contains('already_jumped'), isTrue);
      expect(handled.contains('plane_drop_inactive'), isTrue);
    });

    test('كل نصّ يُرجعه _errorText مترجم في اللغات الثلاث', () {
      // `AppStrings.text` يسقط إلى العربية عند غياب المفتاح، فلا يفشل شيء ولا
      // يظهر نقص — والمستخدم غير العربي يقرأ عربيةً بلا أن يعلم أحد.
      final panelErrors = functionBody(
        panelSource(),
        'String _errorText(String key) {',
      );
      final keys = RegExp(r"return '([^']+)'")
          .allMatches(panelErrors)
          .map((match) => match.group(1)!)
          .toSet();
      expect(keys, isNotEmpty);
      for (final language in ['en', 'fr', 'es']) {
        final catalog = AppStrings.catalog[language]!;
        for (final key in keys) {
          expect(
            catalog.containsKey(key),
            isTrue,
            reason: '«$key» غير مترجم في $language',
          );
          expect(catalog[key]!.trim(), isNotEmpty);
        }
      }
    });
  });

  group('مفاتيح المرحلة الأولى — مترجمة ومقروءة', () {
    const phase1Keys = [
      'لقد وصلت إلى الجزيرة، يرجى النزول من الطائرة خلال {seconds} ثوانٍ',
      'متبقٍ {seconds} ثانية للنزول من الطائرة',
      'اضغط مرتين للنزول من الطائرة الآن',
      'سبق أن نزلت من الطائرة؛ انتظر بقية الهاربين',
      'انتهت مهلة النزول من الطائرة',
    ];

    test('مترجمة في en/fr/es ولا تسقط إلى العربية', () {
      for (final language in ['en', 'fr', 'es']) {
        final strings = AppStrings.forLanguageCode(language);
        for (final key in phase1Keys) {
          expect(
            strings.text(key),
            isNot(equals(key)),
            reason: '«$key» يسقط إلى العربية في $language',
          );
        }
      }
    });

    test('القيم تحلّ في موضعها بعد الاستبدال', () {
      final text = AppStrings.forLanguageCode('en')
          .text('متبقٍ {seconds} ثانية للنزول من الطائرة', {'seconds': 3});
      expect(text.contains('3'), isTrue);
      expect(text.contains('{seconds}'), isFalse);
    });
  });
}
