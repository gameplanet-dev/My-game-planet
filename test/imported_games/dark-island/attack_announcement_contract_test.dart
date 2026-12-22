import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/features/games/imported/dark-island/panel_rules.dart';

/// عقد إعلان الهجوم في جزيرة الظلام (ع١٣).
///
/// **ما يحرسه هذا الملف: أن يصل خبر الهجوم إلى من وقع عليه، لا إلى من فعلته فقط.**
///
/// كان الخادم يبثّ `runner_attack_launched` و`guardian_attack_launched` إلى **كل
/// من في الغرفة** (`broadcastEvent`)، وكان لهما **أصل صوتي مربوط** في
/// `_audioController` — **ولا حالة نصّ واحدة في `_eventText`**. فالنتيجة على
/// اللاعب الكفيف: المهاجم يسمع طقّةً، والمستهدَف يسمع طقّةً، ولا أحد يعرف من
/// هاجم من. والصوت في لعبة موجَّهة لقارئ الشاشة **لا يُنشئ معلومة** بذاته.
///
/// **ولماذا فحص مصدري وليس سلوكياً؟** لأن السلوك الحقيقي يقتضي مقبساً حيّاً
/// وخادماً حيّاً، ورفع اللوحة في `flutter test` يستدعي `AudioPlayer` حقيقياً.
/// فما يُقاس هنا **وجود الحالات واتّصالها بالحقل الصحيح**، مكتوباً صريحاً لئلا
/// يُظنّ أنه يقيس نطقاً فعلياً. والحراسة السلوكية للخادم في
/// `agora_token_worker/test/` حيث يُشغَّل الملف فعلاً.
///
/// **يُزيل التعليقات قبل الفحص** — لأن شرح «لماذا أُضيف النصّ» يذكر اسم الحدث،
/// فالتقاطُ التعليق يوهم بحراسة قائمة بعد حذف الكود. وهذا نفس السبب الموثَّق في
/// `match_lifecycle_contract_test.dart`.
String code(String source) => source
    .split('\n')
    .where((line) {
      final trimmed = line.trimLeft();
      return !trimmed.startsWith('//');
    })
    .join('\n');

const panelPath =
    'lib/src/features/games/imported/dark-island/game_panel.dart';

void main() {
  group('إيماءة الهجوم في وضع الهجوم', () {
    test('السحب للأسفل يطلب الهجوم في كل مرحلة وكل دور', () {
      for (final role in ['runner', 'guardian']) {
        for (final phase in [1, 2, 3, 4, 5]) {
          expect(
            darkIslandGestureHintKey(
              gesture: 'down',
              mode: 'attack',
              role: role,
              phase: phase,
              // **و`runnerCount` مطلوب في التوقيع وإن لم يغيّر النتيجة هنا:**
              // كان يفرّق بين «إنقاذ» و«اختفاء» للهارب الوحيد في المراحل ١–٣،
              // وقد أُبطل ذلك لأن `RULES.ar.md` §3 و§7 يعلّقان البطاقة على
              // **المرحلة وحدها**. وهو باقٍ هنا ليُقاس **ثبات** النتيجة عليه:
              // إيماءة الأسفل في الهجوم هجومٌ في كل عدد. والقيمة ٢ = الحال
              // الجماعية.
              runnerCount: 2,
            ),
            'attack:attack',
            reason: 'الدور $role في المرحلة $phase لا يُسحب للأسفل للهجوم',
          );
        }
      }
    });

    test('السحب للأسفل في وضع الهجوم لا يتحوّل إلى تراجع', () {
      // كان العطل الأصلي: لافتة واحدة تصف الإيماءات الأربع بجملة ثابتة، فتكذب
      // في ثلاث من أربع. والفحص يثبّت أن `down` في الهجوم **هجوم** لا حركة.
      expect(
        darkIslandGestureHintKey(
          gesture: 'down',
          mode: 'attack',
          role: 'runner',
          phase: 3,
          runnerCount: 2,
        ),
        isNot('defense:move_backward'),
      );
    });

    test('السحب للأسفل في وضع الدفاع يبقى تراجعاً', () {
      expect(
        darkIslandGestureHintKey(
          gesture: 'down',
          mode: 'defense',
          role: 'runner',
          phase: 3,
          runnerCount: 2,
        ),
        'defense:move_backward',
      );
    });
  });

  group('نصّ إعلان الهجوم موجود للحدثين', () {
    late String source;

    setUpAll(() {
      source = code(File(panelPath).readAsStringSync());
    });

    test('حدث انطلاق هجوم الهارب له حالة نصّ لا صوت فقط', () {
      expect(
        source,
        contains("case 'runner_attack_launched'"),
        reason: 'الحدث يبقى صوتاً بلا كلام — والمستهدَف لا يعرف أنه هُوجم',
      );
    });

    test('حدث انطلاق هجوم الحارس له حالة نصّ لا صوت فقط', () {
      expect(
        source,
        contains("case 'guardian_attack_launched'"),
        reason: 'الحدث يبقى صوتاً بلا كلام — والهارب لا يعرف أنه هُوجم',
      );
    });

    test('حدث إصابة الهارب بالحارس له حالة نصّ', () {
      expect(
        source,
        contains("case 'runner_struck_by_guardian'"),
        reason: 'الهارب يُصاب بصمت — لا يعرف صحته المتبقية',
      );
    });
  });

  group('الإعلان يقرأ حقول الخادم الفعلية', () {
    late String source;

    setUpAll(() {
      source = code(File(panelPath).readAsStringSync());
    });

    test('انطلاق هجوم الهارب يقرأ attackerId وdamage', () {
      // الحقلان موجودان في `launchData` بـ`match.js:1157`. ولو قُرئ اسم غيرهما
      // لأُعلن نصّ بلا قيمة: «أطلقت هجومك على … الضرر ٠» — وهو إعلان يكذب.
      expect(source, contains("data['attackerId']"));
      expect(source, contains("data['damage']"));
    });

    test('انطلاق هجوم الحارس يقرأ guardianId وremainingHealth', () {
      // `launchData` للحارس يحمل `guardianId` و`runnerId` (match.js:1121)،
      // و`remainingHealth` يأتي من `struckData` (match.js:1127) في الحدث التالي.
      expect(source, contains("data['guardianId']"));
      expect(source, contains("data['remainingHealth']"));
    });
  });

  group('الصياغة تتغيّر بموقع السامع', () {
    late String source;

    setUpAll(() {
      source = code(File(panelPath).readAsStringSync());
    });

    test('المهاجم يُخاطَب بصيغة الفعل والمستهدَف بصيغة التحذير', () {
      // الجملة الواحدة لا تُخبر ثلاثة مواضع مختلفة: المهاجم يحتاج تأكيداً،
      // والمستهدَف تحذيراً ومن يُنذره، والمراقب خبراً. والفرق مقصود — وهو
      // نفس مبدأ `_effectEnded`.
      expect(
        source,
        contains('يهاجمك الآن'),
        reason: 'لا صيغة تحذير موجَّهة إلى من وقع عليه الهجوم',
      );
      expect(
        source,
        contains('أطلقت هجومك'),
        reason: 'لا تأكيد للمهاجم بأن هجومه انطلق',
      );
    });
  });

  group('لا إعلانان لضربة واحدة', () {
    late String source;

    setUpAll(() {
      source = code(File(panelPath).readAsStringSync());
    });

    test('إعلان النتيجة يُسكَت حين أُعلن الإطلاق في اللحظة نفسها', () {
      // الخادم يُصدر `runner_attack_launched` و`guardian_damaged` في دفعة واحدة
      // (`emitEvents`, match.js:1174). فلو أعلن كلٌّ نصّه لسمع اللاعب جملتين
      // متلاحقتين عن ضربة واحدة — والثانية تقطع الأولى. والحلّ **دمجٌ لا إسكات
      // كامل**: يُعلَن الإطلاق لأن نصّه صار يحمل النتيجة، ويُسكَت الثاني.
      expect(
        source,
        contains('_attackLaunchedJustAnnounced'),
        reason: 'لا مانع لإعلانين متتاليين عن ضربة واحدة',
      );
      expect(
        source,
        contains("event.name == 'guardian_damaged' && _attackLaunchedJustAnnounced"),
        reason: 'شرط الإسكات غير مربوط بحدث النتيجة',
      );
    });

    test('العلم يُصفَّر في كل حدث آخر فلا يُسكَت حدث نتيجة وقع وحده', () {
      expect(
        source,
        contains("_attackLaunchedJustAnnounced = event.name == 'runner_attack_launched'"),
        reason:
            'العلم لا يُصفَّر — فتُسكَت لاحقاً ضربة حارس على هارب بلا هجوم مسبق',
      );
    });
  });

  group('الإعلان لا يكذب على من لم يُهجَم', () {
    late String source;

    setUpAll(() {
      source = code(File(panelPath).readAsStringSync());
    });

    test('حُفظ معرّف الحارس من حدث started وحده', () {
      // اللقطة لا تحمل `guardianId` (لا في `snapshotFor` على الخادم ولا في
      // `DarkIslandSnapshot`), فحدث `started` هو المصدر الوحيد. وبلا حفظه لا
      // يُعرف من المستهدَف.
      expect(
        source,
        contains('_guardianUserId = guardianId'),
        reason: 'معرّف الحارس غير محفوظ — فلا يُعرف من المستهدَف',
      );
    });

    test('صيغة التحذير «يهاجمك» مشروطة بأن يكون السامع هو الحارس', () {
      // الخطر: المتفرّج وهارب آخر متصلان ويستقبلان الأحداث، فلو أُعلنت
      // «يهاجمك الآن» لكل من ليس المهاجم لكذب الإعلان عليهما — والكذب في
      // تطبيق موجَّه لقارئ الشاشة أسوأ من الصمت.
      expect(
        source,
        contains('final isTarget = _guardianUserId == widget.currentUserId'),
        reason: 'صيغة التحذير غير مشروطة بكون السامع هو المستهدَف',
      );
      expect(
        source,
        contains('الهارب {runner} يهاجم الحارسة، الضرر {damage}'),
        reason: 'لا صيغة للطرف الثالث (متفرّج أو هارب آخر)',
      );
    });

    test('لا مرجع إلى guardianId على اللقطة لأنه غير موجود فيها', () {
      // `_snapshot.guardianId` لا يُترجم — الحقل غير معرّف في
      // `DarkIslandSnapshot`، فذكره عطلُ بناء لا خيار تصميم.
      expect(
        source,
        isNot(contains('_snapshot.guardianId')),
        reason: 'المرجع إلى حقل غير موجود في نموذج اللقطة',
      );
    });
  });

  group('النصوص الجديدة مترجمة لا تسقط إلى العربية', () {
    /// المفاتيح الثمانية المضافة في ع١٣. ولو سقط أحدها لَعُرض عربياً على لاعب
    /// إنجليزي أو فرنسي — وهو صنف «إصلاح يصل لبعض اللاعبين»: الكود سليم والفحص
    /// أخضر، والمستخدم يسمع لغة لا يفهمها. فالترجمة جزء من الإصلاح لا زينة.
    const newKeys = <String>[
      'أطلقت هجومك على {target}، الضرر {damage}',
      '{attacker} يهاجمك الآن، الضرر المتوقّع {damage}',
      'الهارب {runner} يهاجم الحارسة، الضرر {damage}',
      'انطلقت هجمتك، صحة {target} المتبقية {remaining}',
      '{guardian} هاجمك، صحتك المتبقية {remaining}',
      '{guardian} هاجم {runner}، صحته المتبقية {remaining}',
      'تلقت الضربة، صحتك المتبقية {remaining}',
      'الهارب {runner} تلقّى الضربة، صحته المتبقية {remaining}',
    ];

    test('كل مفتاح له نصّ في en/fr/es لا يسقط إلى العربية', () {
      for (final languageCode in ['en', 'fr', 'es']) {
        final strings = AppStrings.forLanguageCode(languageCode);
        for (final key in newKeys) {
          final value = strings.text(key, {
            'target': 'X',
            'attacker': 'X',
            'guardian': 'X',
            'runner': 'X',
            'damage': 1,
            'remaining': 1,
          });
          expect(
            value,
            isNot(equals(key)),
            reason: 'المفتاح يسقط إلى العربية في $languageCode: $key',
          );
          expect(
            value.trim(),
            isNotEmpty,
            reason: 'ترجمة فارغة في $languageCode: $key',
          );
        }
      }
    });

    test('الترجمة تُبقي القيم لا تُهملها', () {
      // المفتاح الذي يُترجم بلا إدراج القيم يُعلن جملة ناقصة: «You launched your
      // attack on , damage » — وهذا يمرّ من فحص «مترجم» أعلاه. فالفحص هنا يقيس
      // **وصول القيم** لا وجود الترجمة.
      final value = AppStrings.forLanguageCode('en').text(
        'أطلقت هجومك على {target}، الضرر {damage}',
        {'target': 'Ahmed', 'damage': 3},
      );
      expect(value, contains('Ahmed'));
      expect(value, contains('3'));
      expect(value, isNot(contains('{')));
    });
  });
}
