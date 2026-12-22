import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';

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

/// عقد دورة حياة مباراة جزيرة الظلام — جهة العميل.
///
/// **ما يحرسه هذا الملف ثلاثة أشياء تغيّرت بقرار من المالك:**
///
/// 1. **صوت الفوز يُسمعه الجميع.** كان مشروطاً بأن يكون المستمع هو الفائز أو
///    من دور الفائز، فيصمت عند الخاسر وعند المتفرّج — أي أن من خسر لا يسمع أن
///    المباراة انتهت. والحلّ حذف الشرط لا قلبه.
/// 2. **رمز `match_in_progress` له نصّ.** رمز بلا نصّ في `announcementFor`
///    يُعلَن فشلاً بلا سبب مسموع، وهو ما يجعل المالك يعيد الضغط بلا فائدة.
/// 3. **الخادم يُجدول مهلة إنزال الطائرة عند البدء.** كان البدء بلا بوتات
///    لا يُجدول شيئاً، فتتجمّد المباراة بلا رسالة. والحراسة السلوكية لهذا في
///    `agora_token_worker/test/imported_games/dark-island/match_lifecycle_test.mjs`،
///    وهذه حراسة مصدرية تُشغَّل مع بقية اختبارات Flutter فلا يُنسى النداء.
///
/// **ولماذا حراسة مصدرية أصلاً؟** لأن ما يُقاس هنا **غياب شرط** و**وجود نداء**
/// في ملفّ لا يستطيع `flutter test` تشغيله (الخادم Worker، والصوت يحتاج
/// `AudioPlayer` حقيقياً). فالفحص النصّي هو المتاح، وهو مكتوب صريحاً لئلا
/// يُظنّ أنه يقيس سلوكاً.
/// **يُزيل التعليقات قبل الفحص — وهذا ليس تجميلاً.**
///
/// الفحص النصّي الأول سقط لأن الكود المحذوف مذكور **في تعليق يشرح سبب حذفه**،
/// فالتقط البحثُ التعليقَ لا الكود. ولو «أُصلح» الفحص بتغيير التعليق لصار
/// الاختبار يقيس جودة الشرح لا سلامة الكود — وهذا أسوأ من غيابه، لأنه يوهم
/// بحراسة قائمة. فالحلّ أن يُقاس الكود وحده: تُحذف كل الأسطر التي تبدأ بـ`//`
/// أو `///` (وهي صيغة تعليقات Dart كلها هنا) قبل أي بحث.
String code(String source) => source
    .split('\n')
    .where((line) {
      final trimmed = line.trimLeft();
      return !trimmed.startsWith('//');
    })
    .join('\n');

void main() {
  const matchInProgressKey =
      'هناك مباراة جارية الآن؛ انتظر انتهاءها قبل بدء مباراة جديدة.';

  group('نصّ رمز match_in_progress', () {
    test('مترجم في en/fr/es ولا يسقط إلى العربية', () {
      for (final code in ['en', 'fr', 'es']) {
        final value = AppStrings.forLanguageCode(code).text(matchInProgressKey);
        expect(
          value,
          isNot(equals(matchInProgressKey)),
          reason: 'الرمز يسقط إلى العربية في اللغة $code',
        );
        expect(value.trim(), isNotEmpty);
      }
    });

    test('معجم room_actions يربط الرمز بنصّ فعلاً', () {
      final source = code(File(
        'lib/src/features/games/imported/dark-island/room_actions.dart',
      ).readAsStringSync());
      expect(
        source.contains("'match_in_progress' =>"),
        isTrue,
        reason: 'رمز بلا نصّ = فشل بلا سبب مسموع',
      );
      expect(
        source.contains(matchInProgressKey),
        isTrue,
        reason: 'النصّ المُعلن لا يطابق المفتاح المُترجم — سيسقط إلى العربية',
      );
      // والرمز القديم يبقى: حالته مختلفة (انضمام أثناء مباراة).
      expect(source.contains("'game_already_started' =>"), isTrue);
    });
  });

  group('صوت الفوز — للجميع بلا شرط', () {
    late String source;

    setUpAll(() {
      source = code(_readSrcWithParts('lib/src/features/games/imported/dark-island/game_panel.dart'));
    });

    test('شرط «الفائز أو دور الفائز» لم يبقَ', () {
      expect(
        source.contains('winnerId != currentUserId'),
        isFalse,
        reason: 'الشرط المحذوف عاد — صوت الفوز سيصمت عند الخاسر والمتفرّج',
      );
      expect(
        source.contains('currentRole != winnerRole'),
        isFalse,
        reason: 'الشرط المحذوف عاد بصيغة أخرى',
      );
    });

    test('الصوت ما زال يتبع دور الفائز ولا يعود null', () {
      expect(source.contains("'win_guardian.wav'"), isTrue);
      expect(source.contains("'win_runner.wav'"), isTrue);
      // التوقيع بلا معاملات اختيارية: `_matchWonAsset(data)`.
      expect(
        source.contains('String _matchWonAsset(Map<String, dynamic> data)'),
        isTrue,
        reason: 'التوقيع تغيّر — تأكّد أن الشرط لم يعد باسم آخر',
      );
    });

    test('المعامل الميت currentRole أُزيل من onEvent', () {
      final onEvent = source.substring(
        source.indexOf('Future<void> onEvent('),
        source.indexOf('Future<void> duckForAnnouncement()'),
      );
      expect(
        onEvent.contains('currentRole'),
        isFalse,
        reason: 'معامل لا يُقرأ يوهم بأن الصوت ما زال مشروطاً بالدور',
      );
      expect(
        onEvent.contains('_matchWonAsset(data)'),
        isTrue,
        reason: 'النداء يجب أن يكون بلا معاملات دور',
      );
    });
  });

  group('الإقصاء: دفاع العميل أمام خادم لم يُحدَّث', () {
    test('شرط «runner بلا حياة» باقٍ في اللوحة', () {
      final source = code(_readSrcWithParts('lib/src/features/games/imported/dark-island/game_panel.dart'));
      expect(
        source.contains("_snapshot.role == 'runner'") &&
            source.contains('_snapshot.runnerHealth! <= 0'),
        isTrue,
        reason: 'حذفه «تنظيفاً» يكسر التحديث الجزئي: عميل جديد على خادم قديم '
            'يستقبل `runner` بحياة صفر فتظهر اللوحة كاملة لمن أُقصى',
      );
    });

    test('توحيد الإقصاء في الخادم: مسار واحد لا ثلاثة أشكال', () {
      final source = code(File(
        'agora_token_worker/src/imported_games/dark-island/match.js',
      ).readAsStringSync());
      expect(
        source.contains('markRunnerEliminated(player)'),
        isTrue,
        reason: 'موضع الإقصاء الواحد مفقود — الأثر سيعود مختلفاً بحسب المسار',
      );
      // ولا يبقى إقصاء يدوي مكتوب في موضع آخر.
      expect(
        source.contains('p.health = 0;\n          p.cards = null;'),
        isFalse,
        reason: 'إقصاء يدوي بلا تغيير الدور — وهو الشكل الشاذّ بعينه',
      );
    });
  });

  group('الخادم: الجدولة وبوّابة «مباراة جارية»', () {
    late String source;

    setUpAll(() {
      source = code(File(
        'agora_token_worker/src/imported_games/dark-island/match.js',
      ).readAsStringSync());
    });

    test('startMatch يُجدول الموعد — وإلا تجمّدت المباراة بلا بوتات', () {
      final startMatch = source.substring(
        source.indexOf('async startMatch(socket, payload)'),
        source.indexOf('async jumpFromPlane(socket)'),
      );
      expect(
        startMatch.contains('this.scheduleNextAlarm();'),
        isTrue,
        reason: 'بدء بلا بوتات لا يُجدول شيئاً ⇒ مهلة الإنزال بلا من ينفّذها',
      );
    });

    test('isLive هي البوّابة في المواضع الأربعة', () {
      final startMatch = source.substring(
        source.indexOf('async startMatch(socket, payload)'),
        source.indexOf('async jumpFromPlane(socket)'),
      );
      expect(
        startMatch.contains('if (this.isLive())'),
        isTrue,
        reason: 'العودة إلى `started` تمنع المباراة الثانية إلى الأبد',
      );
      expect(
        source.contains(
          'if (this.isLive() && payload.role !== "spectator")',
        ),
        isTrue,
        reason: 'الانضمام بعد انتهاء المباراة يجب ألا يُرفض',
      );
      expect(
        source.contains('if (this.isLive()) return this.sendError(socket, "cannot_add_bot_during_match"'),
        isTrue,
      );
      expect(
        source.contains('if (this.isLive()) return this.sendError(socket, "cannot_remove_bot_during_match"'),
        isTrue,
      );
    });

    test('إعادة التهيئة قبل الفحص، وإلا رفضت المباراة الثانية إعداداً سليماً', () {
      final startMatch = source.substring(
        source.indexOf('async startMatch(socket, payload)'),
        source.indexOf('const requestedIds = [guardianId'),
      );
      expect(
        startMatch.contains('this.preparePlayersForNewMatch(spectatorIds)'),
        isTrue,
        reason: 'بلا تصفير الأدوار يبقى الحارس `guardian` فيُرفض بـinvalid_start_setup',
      );
    });

    test('البوت المطرود يُزال من players أيضاً', () {
      final removeBot = source.substring(
        source.indexOf('async removeBot(socket, payload, ban)'),
        source.indexOf('async unbanBot(socket, payload)'),
      );
      expect(
        removeBot.contains('delete this.game.players[botId]'),
        isTrue,
        reason: 'بقايا البوت في players تكسر بدء المباراة الثانية',
      );
    });
  });

  group('نتيجة المباراة: نافذة النظام وصوتها (ع١٦)', () {
    late String panel;

    setUpAll(() {
      panel = code(_readSrcWithParts('lib/src/features/games/imported/dark-island/game_panel.dart'));
    });

    test('صوتا نظام اللعبة موجودان — لا صوت جزيرة بديلاً عنهما', () {
      // **العطل الذي أُغلق:** كانت المباراة تنتهي بلا إشارة نتيجة شخصية.
      // صوت الجزيرة (`win_runner.wav`) يعلن **أن مباراة انتهت ومن فاز** — لا
      // **هل فزتُ أنا**. فاللاعب الكفيف لا يجد ما يعرف به نتيجته، بخلاف حجر
      // ورقة مقص وكرة الهدف و٩٩ التي تشغّل هذين الصوتين بعينهما.
      expect(panel.contains('AppSound.gameWin'), isTrue, reason: 'لا صوت فوز نظام');
      expect(panel.contains('AppSound.gameLoss'), isTrue, reason: 'لا صوت خسارة نظام');
    });

    test('الصوتان مقترنان بشرط واحد — وإلا سمع الخاسر صوت الفوز', () {
      // والوجود وحده لا يكفي: صوتان متتاليان بلا شرط يعني أن **الخاسر يسمع
      // صوت الفوز أيضاً**، وهو أسوأ من الصمت لأنه معلومة كاذبة عن نتيجته.
      expect(
        panel.contains('won ? AppSound.gameWin : AppSound.gameLoss'),
        isTrue,
        reason: 'الصوتان غير مقترنين بشرط ⇒ الخاسر يسمع صوت الفوز',
      );
    });

    test('عنوانا نظام اللعبة معروضان بالحرف فيُترجمان', () {
      // والعنوانان مفتاحان في المترجمات الأربع؛ ولو اخترعت اللعبة عنواناً
      // خاصّاً بها لصار على اللاعب أن يتعلّم عنواناً جديداً في كل لعبة.
      for (final title in ['مبروك الفوز', 'حظ موفق في المرة القادمة']) {
        expect(
          panel.contains(title),
          isTrue,
          reason: 'عنوان النظام «$title» مفقود',
        );
      }
    });

    test('الحكم من معرّف الفائز الخادمي لا من الدور', () {
      expect(
        panel.contains("event.data['winnerId'] == widget.currentUserId"),
        isTrue,
        reason: 'الحكم بالدور يجعل الفائز يسمع صوت الخسارة في مباراة فاز بها',
      );
    });

    test('الدالة تُنادى — ولا تكون كوداً ميتاً', () {
      // دالة نتيجة معرَّفة ولا تُنادى = نافذة لا تظهر أبداً بلا أن يشتكي أحد.
      expect(
        RegExp(r'_showMatchResult\(').allMatches(panel).length,
        greaterThanOrEqualTo(2),
        reason: 'تعريفٌ بلا نداء ⇒ النافذة لا تظهر',
      );
    });

    test('والمتفرّج لا نافذة نتيجة له ولا صوت خسارة', () {
      expect(
        panel.contains('if (_isSpectator)'),
        isTrue,
        reason: '«حظ موفق» على مباراة لم يلعبها المتفرّج معلومة كاذبة',
      );
    });

    test('شرط المتفرّج من مصدر واحد لا مشتقّاً في موضعين', () {
      // صار للمتفرّج موضعان يقرؤانه (إخفاء اللوحة، وصوت النتيجة)، واشتقاقه
      // مرّتين يجعل شرطاً يُصلَح في أحدهما ويُنسى في الآخر — وهو صنف العطل
      // نفسه (ع٣): حالة تُكتب ولا يُجدَّل لها من ينفّذها.
      expect(
        panel.contains('final isSpectator = _isSpectator;'),
        isTrue,
        reason: 'اللوحة تعيد اشتقاق شرط المتفرّج بدل قراءته من موضع واحد',
      );
      expect(
        RegExp(r'_snapshot\.runnerHealth! <= 0').allMatches(panel).length,
        1,
        reason: 'شرط المتفرّج مكرَّر ⇒ مصدران لحقيقة واحدة',
      );
    });
  });
}
