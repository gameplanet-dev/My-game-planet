import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/features/users/data/user_directory_client.dart';
import 'package:gameplanet/src/features/users/presentation/friend_room_status.dart';

/// عقد نصّ «أين يقف صديقي» في قوائم الاتصال.
///
/// **الشكوى:** «يظهر لي مثلاً أحمد متصل في غرفة خاصة ولا يذكر لي أي غرفة، وفي
/// العامة يذكر مثلاً حجر ورقة مقص. لو كانت خاصة يقول هذا مع غرفة خاصة مثلاً
/// بالاستئذان أو كلمة مرور».
///
/// **والسبب الجذري:** الخادم كان يُرجع الغرفة الخاصة بـ`{ visibility: 'private' }`
/// **بلا نوع**، فترتدّ كل الغرف الخاصة إلى نص واحد مبهم. وكان المنطق مكتوباً في
/// **موضعين** (شاشة الأصدقاء المتصلين، وورقة دعوة الأصدقاء)، فأي إصلاح في أحدهما
/// يترك الآخر قديماً.
///
/// **وما لا يُكشف عمداً:** اسم الغرفة الخاصة. النوع وطريقة الدخول **بمستوى النوع
/// لا الهوية**، فلا يدلّان على غرفة بعينها.
void main() {
  String status({
    required String languageCode,
    OnlineRoomSummary? room,
    String displayName = 'أحمد',
  }) => friendRoomStatus(
    strings: AppStrings.forLanguageCode(languageCode),
    languageCode: languageCode,
    displayName: displayName,
    room: room,
  );

  const privateKnockRps = OnlineRoomSummary(
    visibility: OnlineRoomVisibility.private,
    type: 'rockPaperScissors',
    accessMode: OnlineRoomAccessMode.knock,
  );
  const privatePasswordRps = OnlineRoomSummary(
    visibility: OnlineRoomVisibility.private,
    type: 'rockPaperScissors',
    accessMode: OnlineRoomAccessMode.password,
  );
  const publicRps = OnlineRoomSummary(
    visibility: OnlineRoomVisibility.public,
    type: 'rockPaperScissors',
  );

  group('سلوك النص فعلاً — في اللغات الأربع', () {
    /// عنوان اللعبة **بلغة العرض**، لا بالإنجليزية دائماً.
    ///
    /// **خطأ وقعت فيه أول مرة:** كتبت الفحص يبحث عن `Rock Paper Scissors`
    /// ويقارنه بمخرج عربي، فسقط الفحص والنصّ سليم. والدرس أن يُقاس ما تراه
    /// عين اللاعب بلغته، لا عنوان إنجليزي ثابت.
    const rpsTitles = <String>[
      'حجر ورقة مقص', // ar — المصدر
      'Rock Paper Scissors', // en
      'Pierre Papier Ciseaux', // fr
      'Piedra Papel Tijera', // es
    ];

    void expectNamesRps(String text, String languageCode) {
      expect(
        rpsTitles.any(text.contains),
        isTrue,
        reason: 'لغة $languageCode: نوع الغرفة غائب — عاد الإبهام: $text',
      );
    }

    test('**الخاصة تُسمّى بنوعها وطريقة دخولها** — وهي الشكوى', () {
      for (final code in ['ar', 'en', 'fr', 'es']) {
        final knock = status(languageCode: code, room: privateKnockRps);
        final password = status(languageCode: code, room: privatePasswordRps);
        // النوع ظاهر…
        expectNamesRps(knock, code);
        expectNamesRps(password, code);
        // …وطريقة الدخول تفرّق بين الاستئذان وكلمة المرور.
        expect(
          knock,
          isNot(equals(password)),
          reason: 'لغة $code: الاستئذان وكلمة المرور بنص واحد — لا فرق يُذكر: $knock',
        );
        expect(knock.contains('{'), isFalse, reason: 'لغة $code: متغيّر غير مستبدل');
        expect(password.contains('{'), isFalse);
      }
    });

    test('**اسم الغرفة لا يظهر** — لأن الغرفة الخاصة لا ترسله أصلاً', () {
      for (final code in ['ar', 'en', 'fr', 'es']) {
        final text = status(languageCode: code, room: privateKnockRps);
        // الاسم الوحيد المسموح في النص هو اسم الصديق، لا اسم الغرفة.
        expect(text.contains('سرّ') || text.contains('غرفة أحمد'), isFalse);
        expect(text.contains('{'), isFalse, reason: 'لغة $code: متغيّر غير مستبدل');
      }
    });

    test('العامة تُسمّى نوعاً وصفتاً صراحةً', () {
      for (final code in ['ar', 'en', 'fr', 'es']) {
        expectNamesRps(status(languageCode: code, room: publicRps), code);
        expect(status(languageCode: code, room: publicRps).contains('{'), isFalse);
      }
      // وفي العربية تُصرَّح «عامة».
      expect(status(languageCode: 'ar', room: publicRps), contains('عامة'));
      expect(status(languageCode: 'ar', room: privateKnockRps), contains('خاصة'));
    });

    test('**خادم قديم لا يُنتج نصاً خاطئاً** — غياب accessMode يعني استئذاناً', () {
      // الخادم قبل التحديث لا يرسل `accessMode` ولا النوع للخاصة. غياب النوع
      // وحده ← الصيغة الآمنة العامة. وغياب طريقة الدخول مع وجود النوع ← استئذان.
      const noAccessMode = OnlineRoomSummary(
        visibility: OnlineRoomVisibility.private,
        type: 'rockPaperScissors',
      );
      expect(
        status(languageCode: 'ar', room: noAccessMode),
        equals(
          status(languageCode: 'ar', room: privateKnockRps),
        ),
        reason: 'الغياب يجب أن يُقرأ «استئذان» لا أن يُنتج نصاً آخر',
      );
      const noType = OnlineRoomSummary(
        visibility: OnlineRoomVisibility.private,
      );
      expect(
        status(languageCode: 'ar', room: noType),
        contains('غرفة خاصة'),
        reason: 'بلا نوع لا نخترع اسماً',
      );
    });

    test('بلا غرفة ← الرئيسية', () {
      for (final code in ['ar', 'en', 'fr', 'es']) {
        final text = status(languageCode: code, room: null);
        expect(text.trim(), isNotEmpty);
        expect(text.contains('{'), isFalse);
      }
    });

    test('النوع المجهول لا يُسمّى باسم لعبة خاطئة', () {
      // لعبة أحدث من التطبيق: لا نرمي اسماً، نكتفي بأن الغرفة عامة.
      const unknown = OnlineRoomSummary(
        visibility: OnlineRoomVisibility.public,
        type: 'gameFromTheFuture',
      );
      final text = status(languageCode: 'ar', room: unknown);
      expect(text.contains('gameFromTheFuture'), isFalse);
      expect(text.contains('غرفة عامة'), isTrue);
    });
  });

  group('المفاتيح مترجمة ولا تسقط إلى العربية', () {
    const keys = <String>[
      '{name} متصل في غرفة خاصة',
      '{name} متصل في غرفة عامة',
      '{name} متصل في غرفة {game} خاصة بالاستئذان',
      '{name} متصل في غرفة {game} خاصة بكلمة مرور',
      '{name} متصل في غرفة {game} عامة',
    ];

    test('كل مفتاح مترجم في en/fr/es ويحفظ {placeholders}', () {
      Set<String> placeholders(String text) =>
          RegExp(r'\{(\w+)\}').allMatches(text).map((m) => m.group(1)!).toSet();
      for (final key in keys) {
        for (final code in ['en', 'fr', 'es']) {
          final value = AppStrings.forLanguageCode(code).text(key);
          expect(
            value,
            isNot(equals(key)),
            reason: 'المفتاح «$key» يسقط إلى العربية في اللغة $code',
          );
          expect(
            placeholders(value),
            equals(placeholders(key)),
            reason: 'اللغة $code لا تحفظ متغيّرات «$key»: $value',
          );
        }
      }
    });
  });

  group('الكود — مصدر واحد لا نسختان', () {
    final friends = File(
      'lib/src/features/home/presentation/online_friends_screen.dart',
    ).readAsStringSync();
    final dialogs = File(
      'lib/src/features/rooms/presentation/room_detail/room_detail_dialogs.dart',
    ).readAsStringSync();
    final helper = File(
      'lib/src/features/users/presentation/friend_room_status.dart',
    ).readAsStringSync();

    test('**المنطق لا يُنسخ في الشاشات** — وإلا عاد العطل في إحداهما', () {
      // كان في الموضعين `visibility == OnlineRoomVisibility.private` مباشرةً
      // فينتج «غرفة خاصة» بلا نوع. الآن كلاهما يستدعي المصدر الواحد.
      expect(
        friends.contains('friendRoomStatus('),
        isTrue,
        reason: 'شاشة الأصدقاء يجب أن تستدعي المصدر الواحد',
      );
      expect(
        dialogs.contains('friendRoomStatus('),
        isTrue,
        reason: 'ورقة دعوة الأصدقاء يجب أن تستدعي المصدر الواحد',
      );
      expect(
        friends.contains('OnlineRoomVisibility.private'),
        isFalse,
        reason: 'بقاء التفرّع في الشاشة يعني نسخة ثانية تتقادم بصمت',
      );
      expect(
        dialogs.contains('OnlineRoomVisibility.private'),
        isFalse,
        reason: 'بقاء التفرّع في الورقة يعني نسخة ثانية تتقادم بصمت',
      );
    });

    test('الخادم يمرّر النوع وطريقة الدخول للغرفة الخاصة', () {
      final directory = File(
        'agora_token_worker/src/user_directory.js',
      ).readAsStringSync();
      expect(
        RegExp(r"visibility: 'private', type, accessMode").hasMatch(directory),
        isTrue,
        reason: 'بلا تمرير النوع تعود كل الغرف الخاصة إلى نص واحد',
      );
      // والاسم لا يُرسل — وهذا مقصود لا سهو.
      expect(
        directory.contains('roomName') || directory.contains('name:'),
        isFalse,
        reason: 'اسم الغرفة الخاصة يجب ألّا يُسرَّب إلى العميل',
      );
    });

    test('لا تبديل على أسماء الألعاب في المصدر الواحد', () {
      // **التعليقات تُنزع أولاً.** في الملف تعليقٌ يشرح أن `'goalball'`
      // و`'ninetyNine'` كانا حالة ميتة، فلو فُحص النص الخام لسقط الفحص
      // **بسبب التوثيق نفسه** — وهذا إنذار كاذب لا عطل.
      final code = helper
          .split('\n')
          .where((line) => !line.trimLeft().startsWith('//'))
          .join('\n');
      for (final literal in ["'goalball'", "'ninetyNine'"]) {
        expect(
          code.contains(literal),
          isFalse,
          reason: '«$literal» حالة ميتة وتُنسخ؛ القراءة من gameCatalog تكفي',
        );
      }
      // والقراءة من المعجم فعلاً موجودة.
      expect(code.contains('gameCatalog'), isTrue);
    });

    /// **كل شاشة تُبني فيها جملة «أين صديقي» يجب أن تستدعي المصدر الواحد.**
    ///
    /// **وهذا الفحص وُلد من ثغرة حقيقية.** كان الفحصان أعلاه يسمّيان
    /// `online_friends_screen.dart` و`room_detail_dialogs.dart` **بالاسم**.
    /// و`online_users_screen.dart` كان يحمل **نسخة ثالثة** مكتوبة بيده —
    /// تبديلٌ على `'goalball'`/`'ninetyNine'`/`'voiceTable'` **بلا أي لعبة
    /// مستوردة** — فلم يمسّها الإصلاح، ولم يقرأها الفحص، فبقي صديق داخل
    /// «جزيرة الظلام» يُوصف **«في غرفة دردشة»**: اسم لعبة **خاطئ** لا مبهم.
    ///
    /// **والدرس أن التعداد بالاسم ثقب دائم:** كل شاشة جديدة تُضاف لا يعلم
    /// بها الفحص. فالفحص هنا **يكتشف** الملفات: كل ملف يعرض الجملة
    /// (`متصل في الرئيسية` أو ما يقوم مقامها) يجب أن يذكر `friendRoomStatus(`
    /// أو يكون المصدر نفسه.
    test('كل شاشة تعرض نصّ «أين صديقي» تستدعي المصدر الواحد', () {
      const helperPath =
          'lib/src/features/users/presentation/friend_room_status.dart';
      // **والنمط يقيس النسخة المكتوبة بيد، لا مجرد ذكر المكان.**
      //
      // أُبطل هذا الفحص مرّتين قبل أن يصلح، وكل إبطال علّم شيئاً:
      // 1. أنماط كانت `متصل في غرفة` — وهي صياغة **المصدر الواحد**، لا
      //    صياغة النسخة. فمرّت النسخة المزروعة.
      // 2. ثم صار يقيس «هل يستدعي الملف المصدر؟» — وهذا سؤال خاطئ: ملف
      //    يستدعي المصدر **وأيضاً** يبني نسخة هو أسوأ من ملف لا يستدعيه،
      //    لأنه يبدو سليماً فيمرّ.
      //
      // **فالسؤال الصحيح: هل يبنى نصّ حالة لعبة محلياً؟** وذلك يقتضي
      // **علامتين معاً**: تبديل على اسم نوع لعبة (`'goalball' =>`)، وجملة
      // مكان مكتوبة بيد. وواحدة منهما لا تكفي — ولهذا لا يُبلَّغ عن رسالة
      // «ليس في غرفة حالياً» في `online_friends_screen` (وهي رسالة فشل
      // فتح الغرفة، حالة مختلفة مشروعة).
      // **والصيغة `switch` ليست الوحيدة — وهذه ثغرة أُغلقت بالتفنيد.**
      //
      // النمط الأول كان يقيس `'goalball' =>` وحدها. فزرعتُ نسخة مكتوبة بيد
      // **على شكل شرط ثلاثي** في `online_users_screen`:
      //
      //   `user.room?.type == 'goalball' ? 'في غرفة كرة الهدف' : friendRoomStatus(...)`
      //
      // **فمرّت الحارس ولم يسقط شيء** — والحارس كان يقيس `=>` لا `?`. أي أن
      // من يكتب النسخة بـ`if/else` أو بشرط ثلاثي **لا يراه أحد**. وهذا أخطر
      // من غياب الحارس: يبدو حارساً وهو أعمى عن نصف الصيغ.
      //
      // فالعلاج أن يُقاس **اسم نوع اللعبة** في موضع قرار، لا شكل القرار:
      // تبديل (`=>`) أو شرط ثلاثي (`?`) أو مقارنة (`==` / `!=`) — كلها نسخ.
      final hardcodedTypeSwitch = <RegExp>[
        // صيغة `switch`
        RegExp(r"'goalball'\s*=>"),
        RegExp(r"'ninetyNine'\s*=>"),
        RegExp(r"'voiceTable'\s*=>"),
        RegExp(r"'darkIsland'\s*=>"),
        // صيغة الشرط ثلاثي — الثغرة التي كشفها التفنيد
        RegExp(r"'goalball'\s*\?"),
        RegExp(r"'ninetyNine'\s*\?"),
        RegExp(r"'voiceTable'\s*\?"),
        RegExp(r"'darkIsland'\s*\?"),
        // صيغة المقارنة: `== 'goalball'` و`!= 'goalball'`
        RegExp(r"==\s*'goalball'"),
        RegExp(r"!=\s*'goalball'"),
        RegExp(r"==\s*'ninetyNine'"),
        RegExp(r"!=\s*'ninetyNine'"),
        RegExp(r"==\s*'voiceTable'"),
        RegExp(r"!=\s*'voiceTable'"),
        RegExp(r"==\s*'darkIsland'"),
        RegExp(r"!=\s*'darkIsland'"),
        // وبأسماء الأنواع بالنمط نفسه (لأنواع جديدة تُكتب هكذا)
        RegExp(r"'rockPaperScissors'\s*(=>|\?)"),
        RegExp(r"(==|!=)\s*'rockPaperScissors'"),
        RegExp(r"'geniusWar'\s*(=>|\?)"),
      ];
      // **وجملة المكان تُقاس بأشكالها أيضاً لا بصيغة واحدة.**
      //
      // كان النمط يقيس `'في غرفة كرة الهدف` (بالاقتباس المفرد المفتوح). ونسخة
      // بجملة «متصل في غرفة كرة الهدف» — وهي **صياغة المستخدم الشائعة** —
      // قد لا تُطابق إن اختلف الاقتباس أو سبقت «متصل». فنقيس **جوهر الجملة**:
      // «في غرفة» أو «في دردشة» متبوعتين باسم نوع.
      final hardcodedSentence = <RegExp>[
        RegExp("'في غرفة كرة الهدف"),
        RegExp("'في غرفة 99"),
        RegExp("'في دردشة صوتية"),
        RegExp("'في غرفة دردشة"),
        // جوهر الجملة بأي اقتباس أو بادئة
        RegExp(r'في غرفة (كرة الهدف|99|حجر ورقة مقص|جزيرة الظلام|دردشة)'),
        RegExp(r'متصل في غرفة'),
      ];
      final offenders = <String>[];
      final screens = Directory('lib/src/features')
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.path.endsWith('.dart'));
      for (final file in screens) {
        final path = file.path.replaceAll(r'\', '/');
        if (path.endsWith(helperPath)) continue;
      /// **والتعليقات تُستبعد استبعاداً كاملاً، لا سطراً بسطر.**
      ///
      /// أول نسخة من الاستبعاد كانت `.where((line) => !line.trimLeft()
      /// .startsWith('//'))` — أي تُسقط **الأسطر** التي تبدأ بتعليق. وهذا
      /// يترك ثقبين:
      ///  - **التعليق الذيلّي**: `const x = 1; // 'goalball' => 'في غرفة ...'`
      ///    يبدأ بشيفرة، فيمرّ — ومَن يوثّق العلّة التي أصلحناها يكتب هذا
      ///    بالضبط. فيُبلَّغ عن ملف سليم، فيُعطَّل الحارس بدل أن يُصلَح.
      ///  - **تعليق الكتلة** `/* … */` كاملاً.
      ///
      /// ولذلك صار التطهير تعبيراً نمطياً على النصّ كلّه: يُحذف `/* … */`
      /// ثم من `//` إلى آخر السطر — فيبقى **الكود وحده**، وهو المقصود.
      final code = file.readAsStringSync();
      final stripped = code
          .replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '')
          .replaceAll(RegExp(r'//[^\n]*'), '');
        final switchesOnType = hardcodedTypeSwitch.any(
          (pattern) => pattern.hasMatch(stripped),
        );
        final buildsSentence = hardcodedSentence.any(
          (pattern) => pattern.hasMatch(stripped),
        );
        if (switchesOnType && buildsSentence) offenders.add(path);
      }
      expect(
        offenders,
        isEmpty,
        reason:
            'هذه ملفات تبني اسم اللعبة وجملة مكانها بنفسها بدل المصدر '
            'الواحد: ${offenders.join(', ')} — وكل نسخة تتقادم بصمت وتُخفي '
            'نوع الغرفة (وهو ما صار في online_users_screen)',
      );
    });
  });
}
