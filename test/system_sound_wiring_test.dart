// أصوات النظام: **السلوك الحقيقي، والأسلاك كاملة، والإعداد الذي يحكم البقاء.**
//
// **لماذا هذا الملف؟** بعد إصلاح نظام الاتصال صارت أصوات المنصّة على مستوى
// مستقلّ (`systemVolume`) وأُضيف منزلق ثالث. والسلك طويل:
//
//   منزلق ← `copyWith` ← متحكّم الإعدادات ← التخزين ← مستمع التطبيق ← خدمة الصوت
//
// **وكل حلقة في هذا السلك تُكسَر بصمت**: لو أُزيل `updateSystemVolume` من
// مستمع التطبيق لتحرّك المنزلق ولم يتغيّر صوت واحد — بلا خطأ ولا استثناء ولا
// اختبار أحمر. وهو **نفس صنف العطل المُصلَح في هذا المشروع** («موضعان يفترض
// كلٌّ منهما أن الآخر يفعل»). فهذا الملف يقيس السلك كلّه، طرفاً بطرف.
//
// **وثلاثة أشياء مقيسة هنا لا تُقاس بالنصّ وحدها:**
//   1. سلوك `AppSettings.fromData` حقيقةً — أُدخل كائناً وأقرأ الحقل.
//      وأهمّها: **غياب المفتاح يُقرأ ٨٠ لا صفراً**، وإلا صمتت أصوات كل مستخدم
//      قديم عند الترقية بلا أن يعلم.
//   2. **«السماح بالخلفية» يحكم البقاء** — ويجب أن يسبق إيقاف النبضة، لا أن
//      يليه. ولو انعكس الترتيب لأُوقفت النبضة ثم قُرئ الإعداد: فقدانٌ رغم
//      الإعداد المفعّل.
//   3. **طبقات الألعاب لا تُشغّل نغمة الاتصال** — وهنا فخّ: تعليقاتها تذكر
//      `AppSound.connectionLost` **شرحاً لما أُزيل**. فبحثٌ نصّي ساذج يجد الاسم
//      في التعليق ويظنّ النغمة ما زالت تُشغَّل. ولهذا تُسقَط أسطر التعليق أولاً
//      (`_liveLines`) قبل الفحص.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/shared/models/app_settings.dart';

/// أسطر الشيفرة الحيّة: تُسقَط أسطر التعليق التي تبدأ بـ`//`.
///
/// والتعليقات في هذا المشروع تشرح **ما أُزيل**، فتُقرأ خطأً كأنه قائم. وهذا
/// الفصل كافٍ لأن تعليقات هذه الملفات تقع في أسطرها الخاصة (لا تعليق في ذيل
/// سطر شيفرة)، وهو حدّ أعرفه وأُعلنه بدل أن أدّعي تغطيةً أوسع.
List<String> _liveLines(String source) => source
    .split(RegExp(r'\r?\n'))
    .map((line) => line.trim())
    .where((line) => line.isNotEmpty && !line.startsWith('//'))
    .toList();

String _read(String relativePath) => File(relativePath).readAsStringSync();

/// الشيفرة الحيّة وحدها، مجمّعةً نصّاً واحداً — **وهذا هو ما يُفحَص**.
///
/// وسبب وجودها: لو فُحص النصّ الخام لمرّت أسلاكٌ **مُعلَّقة** بوصفها سليمة.
/// تعليقُ السطر `// unawaited(...updateSystemVolume...)` يُبقي الاسم في
/// الملف، فيجد الفحص ما يبحث عنه ويمرّ — والسلك مقطوع. وهي **نفس المصيدة**
/// التي أُصلحت في `tool/check_network_voice.py` حيث كان فحصٌ يبحث عن نصّ
/// لم يعد موجوداً فيمرّ صامتاً.
String _live(String relativePath) => _liveLines(_read(relativePath)).join('\n');

/// مقطع الشيفرة الحيّة بعد رمز معيّن (لا التعليق الذي يشرحه).
String _liveRegion(String source, String anchor) {
  final lines = source.split(RegExp(r'\r?\n'));
  final index = lines.indexWhere((line) => line.contains(anchor));
  expect(index, greaterThanOrEqualTo(0), reason: 'لم يُعثر على «$anchor»');
  return _liveLines(lines.sublist(index).join('\n')).join('\n');
}

void main() {
  const settingsScreenPath =
      'lib/src/features/settings/presentation/settings_screen.dart';
  const settingsControllerPath =
      'lib/src/features/settings/application/settings_controller.dart';
  const appPath = 'lib/src/app/gameplanet_app.dart';
  const audioServicePath = 'lib/src/core/audio/audio_feedback_service.dart';
  const screenPath =
      'lib/src/features/rooms/presentation/room_detail_screen.dart';
  const goalballPath =
      'lib/src/features/rooms/presentation/room_detail/room_detail_goalball.dart';
  const ninetyNinePath =
      'lib/src/features/rooms/presentation/room_detail/room_detail_ninety_nine.dart';
  const presencePath =
      'lib/src/features/rooms/presentation/room_detail/room_detail_presence.dart';

  group('مستوى أصوات النظام: السلوك الحقيقي', () {
    test('غياب المفتاح يُقرأ ٨٠ لا صفراً — ترقية إعداد لا تُسكِت أحداً', () {
      // إعداد محفوظ قبل إضافة هذا المستوى لا يحمل المفتاح إطلاقاً. ولو كان
      // الافتراضي صفراً لَصمتت أصوات المنصّة عند **كل** مستخدم قديم، بلا خطأ
      // ولا رسالة — عطل صامت تماماً.
      final settings = AppSettings.fromData(const <String, dynamic>{});
      expect(
        settings.systemVolume,
        80,
        reason: 'غياب المفتاح يجب أن يُقرأ ٨٠ لا صفراً — وإلا صمتت أصوات كل '
            'مستخدم قديم عند الترقية بلا خطأ ولا رسالة',
      );
    });

    test('الصفر المكتوب عن قصد يُحترم — الكتم قرار المستخدم لا نتيجة عطل', () {
      expect(AppSettings.fromData(const {'systemVolume': 0}).systemVolume, 0);
    });

    test('فوق ١٠٠ يُقصّ إلى ١٠٠', () {
      expect(AppSettings.fromData(const {'systemVolume': 150}).systemVolume, 100);
    });

    test('قيمة غير رقمية تُقرأ الافتراضي ولا تُسقط شيئاً', () {
      expect(AppSettings.fromData(const {'systemVolume': 'abc'}).systemVolume, 80);
    });

    test('المستويات الثلاثة مستقلّة: تغيير أحدها لا يمسّ الآخرين', () {
      final settings = AppSettings.fromData(
        const {'gameVolume': 10, 'voiceVolume': 20, 'systemVolume': 30},
      );
      expect(settings.gameVolume, 10);
      expect(settings.voiceVolume, 20);
      expect(settings.systemVolume, 30);
    });

    test('toData وfromData يذهبان ويعودان بالقيمة نفسها', () {
      final original = AppSettings.fromData(const {'systemVolume': 35});
      final restored = AppSettings.fromData(original.toData());
      expect(restored.systemVolume, 35);
    });

    test('copyWith ينقل المستوى ولا يُسقطه إلى الافتراضي', () {
      final base = AppSettings.fromData(const {'systemVolume': 35});
      expect(base.copyWith(systemVolume: 5).systemVolume, 5);
      // ولم يُمرَّر: يبقى كما هو لا يعود ٨٠.
      expect(base.copyWith(gameVolume: 5).systemVolume, 35);
    });
  });

  group('السلك كامل: من المنزلق إلى المشغّل', () {
    test('ثلاثة منازلق، ولكل واحد حقله ومُناديه', () {
      final screen = _read(settingsScreenPath);
      // **العدّ على السطر وحده لا على النصّ.** `_VolumeSetting(` تظهر أيضاً في
      // **تعريف الصنف** (`const _VolumeSetting({`)، فعدٌّ نصّي يعطي أربعة لا
      // ثلاثة — وقد أعطى. ومواضع الاستدعاء وحدها أسطرٌ هي `_VolumeSetting(`
      // تماماً، فهذا هو المقياس الصحيح.
      final sliders = _liveLines(screen)
          .where((line) => line == '_VolumeSetting(')
          .length;
      expect(
        sliders,
        3,
        reason: 'عدد منازلق الصوت تغيّر — راجع أيّها أُضيف أو أُزيل',
      );
      final live = _live(settingsScreenPath);
      for (final pair in const [
        ['settings.gameVolume', 'copyWith(gameVolume: value)'],
        ['settings.voiceVolume', 'copyWith(voiceVolume: value)'],
        ['settings.systemVolume', 'copyWith(systemVolume: value)'],
      ]) {
        expect(live.contains(pair[0]), isTrue, reason: '${pair[0]} غير مربوط');
        expect(live.contains(pair[1]), isTrue, reason: '${pair[1]} غير موجود');
      }
    });

    test('منزلق المحادثات لم يعد يُغذّي أصوات المنصّة', () {
      // كان `updateVoiceVolume` يُنادى من منزلق المحادثات، فيُسكت خفضُ صوت
      // الآخرين نغماتِ فقدان الاتصال معه — بلا أن يعلم المستخدم.
      expect(
        _live(settingsScreenPath).contains('updateVoiceVolume'),
        isFalse,
        reason: 'منزلق المحادثات يُغذّي أصوات المنصّة من جديد',
      );
    });

    test('متحكّم الإعدادات: مفتاح مستقلّ، وافتراضيّ ٨٠، ويُحفظ', () {
      final controller = _live(settingsControllerPath);
      expect(controller.contains("'gameplanet.system_volume'"), isTrue,
          reason: 'مفتاح التخزين المستقلّ غير موجود');
      expect(
        controller.contains('preferences.getInt(_systemVolumeKey) ?? 80'),
        isTrue,
        reason: 'القراءة يجب أن تُرجع ٨٠ عند غياب المفتاح',
      );
      expect(
        controller.contains('preferences.setInt(_systemVolumeKey, settings.systemVolume)'),
        isTrue,
        reason: 'المستوى لا يُحفظ — يضيع عند إعادة التشغيل',
      );
    });

    test('مستمع التطبيق يُمرّر المستوى الجديد إلى خدمة الصوت', () {
      final app = _live(appPath);
      expect(app.contains('updateSystemVolume(next.systemVolume)'), isTrue,
          reason: 'المنزلق يتحرّك ولا يصل الصوت — سلك مقطوع بصمت');
      expect(app.contains('updateGameVolume(next.gameVolume)'), isTrue);
      expect(app.contains('setPlaybackVolume(next.voiceVolume)'), isTrue);
      expect(
        app.contains('updateVoiceVolume'),
        isFalse,
        reason: 'مستوى المحادثات يجب ألّا يُمرَّر إلى أصوات المنصّة',
      );
    });

    test('خدمة الصوت: مشغّل المؤثرات والباب يقرآن مستوى النظام', () {
      final service = _live(audioServicePath);
      expect(service.contains('Future<void> updateSystemVolume(int percentage)'), isTrue,
          reason: 'الدالّة التي يستدعيها المستمع غير موجودة');
      expect(service.contains('_systemVolume = percentage.clamp(0, 100)'), isTrue);
      expect(
        RegExp(r'_doorPlayer\.setVolume\(_systemVolume / 100\)').hasMatch(service),
        isTrue,
        reason: 'نغمة الباب لم تعد تتبع مستوى النظام',
      );
      // **واسم المتغيّر حرّ:** كان `usesGame` ثم صار `isGame` في إعادة تسمية،
      // والسلوك المقصود هو الاختيار بين مستوى اللعبة ومستوى النظام — لا
      // الحرف الذي كُتب به. وتثبيت الاسم هنا يجعل الاختبار يفشل على إعادة
      // تسمية بريئة، وهو فشل كاذب.
      expect(
        RegExp(r'_effectPlayer\.setVolume\(\((?:usesGame|isGame) \? _gameVolume : _systemVolume\) / 100\)')
            .hasMatch(service),
        isTrue,
        reason: 'مشغّل المؤثرات لم يعد يتبع مستوى النظام',
      );
    });
  });

  group('«السماح بالخلفية» يحكم البقاء', () {
    test('الإعداد يُقرأ ويُسبق إيقاف النبضة — لا أن يليه', () {
      final screen = _read(screenPath);
      final lifecycle = _liveRegion(screen, 'void didChangeAppLifecycleState');

      expect(
        lifecycle.contains('allowBackgroundWork'),
        isTrue,
        reason: 'معالج دورة الحياة لم يعد يقرأ إعداد الخلفية — فيُعلن الفقدان '
            'لمن سمح بالعمل في الخلفية',
      );

      final guardIndex = lifecycle.indexOf('allowBackgroundWork');
      final pauseIndex = lifecycle.indexOf('_pauseRoomPresenceHeartbeat()');
      expect(pauseIndex, greaterThanOrEqualTo(0), reason: 'الإيقاف غير موجود');
      expect(
        guardIndex,
        lessThan(pauseIndex),
        reason: 'الإعداد يُقرأ **بعد** الإيقاف: فلو انعكس الترتيب لأُوقفت النبضة '
            'قبل أن يُنظر في الإعداد — فقدانٌ رغم الإعداد المفعّل',
      );
    });
  });

  group('نغمة الاتصال لا تُشغَّل من طبقات الألعاب', () {
    test('كرة الهدف و٩٩: لا تشغيل للنغمة، مع بقاء النطق', () {
      for (final path in [goalballPath, ninetyNinePath]) {
        final live = _liveLines(_read(path)).join('\n');
        expect(
          live.contains('play(AppSound.connection'),
          isFalse,
          reason: '$path يُشغّل نغمة الاتصال من جديد — فتصير نغمتان لانقطاع '
              'واحد (نغمة المنصّة + نغمة اللعبة)، وهو ما أُزيل',
        );
      }
    });

    test('وموضعها المشروع يبقى: الإعلان عن استعادة يؤكّدها الخادم', () {
      // النغمة تُشغَّل عند استعادة **أكّد الخادم أنها كانت مسجَّلة** — لا عند
      // كل دخول. ولو أُزيل الشرط لأُعلنت «استعادة» لم يدخلها فقدان.
      final live = _liveLines(_read(presencePath)).join('\n');
      expect(live.contains('if (!result.restored || !mounted) return;'), isTrue,
          reason: 'شرط تأكيد الخادم أُزيل — استعادة بلا فقدان مُعلَن');
      expect(live.contains('play(AppSound.connectionRestored)'), isTrue,
          reason: 'إعلان الاستعادة المؤكَّدة أُزيل من موضعه المشروع');
    });
  });
}
