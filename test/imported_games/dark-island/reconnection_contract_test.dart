import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/features/games/imported/dark-island/game_live_client.dart';
import 'package:gameplanet/src/features/games/imported/dark-island/game_panel.dart';

/// عقد إعادة الاتصال في جزيرة الظلام (د٧ — ع٦).
///
/// **العطل الذي يحرسه هذا الملف:** انقطاع المقبس في منتصف مباراة كان
/// **نهاية صامتة** عند لاعب لا يدري. ثلاثة أسباب اجتمعت:
///
/// 1. `onDone` في العميل لم يكن يعيد المحاولة، فبعد الانقطاع **لا عودة أبداً**
///    (`connect` تُنادى مرة واحدة لكل غرفة، محروسةً بـ`_importedGameConnectionRoomId`
///    في الغرفة وبـ`_connecting` في اللوحة).
/// 2. اللوحة **لا تشترك في `connectionChanges`**، والانقطاع النظيف (إغلاق بلا
///    خطأ) لا يُنتج خطأً — فتبقى الحالة «متصل» وهي كذب.
/// 3. `_pendingMessages` تتراكم بصمت: كل إيماءة بعد الانقطاع تُخزَّن ثم
///    **تُنفَّذ كلها دفعةً واحدة** عند أول اتصال لاحق.
///
/// **ولماذا حراسة مصدرية في بعض الفحوص؟** لأن ما يُقاس هناك **وجود نداء** أو
/// **غياب شرط** في مسار لا يستطيع `flutter test` سلوكه: الانقطاع يحتاج مقبساً
/// حقيقياً، و`_openConnection` يرمي `dark_island_auth_required` قبل بناء المقبس
/// (لا Firebase في بيئة الاختبار). وكل فحص مصدري هنا **مُذكَّر بأنه مصدري**
/// لئلا يُظنّ أنه يقيس سلوكاً. وما كان قابلاً للقياس سلوكياً فقد نُقل إلى دالة
/// حرّة وقيس مباشرةً ([darkIslandReconnectDelay] و[darkIslandConnectionAsset]).
///
/// **ويُزيل التعليقات قبل الفحص — وهذا ليس تجميلاً.** الكود المحذوف مذكور في
/// تعليقات تشرح سبب حذفه، فالبحث النصّي بلا تجريد يلتقط الشرح لا الكود. ولو
/// «أُصلح» بتغيير الشرح لصار الاختبار يقيس جودة الكتابة لا سلامة الكود.
String code(String source) => source
    .split('\n')
    .where((line) => !line.trimLeft().startsWith('//'))
    .join('\n');

String read(String path) => code(File(path).readAsStringSync());

const _panelPath =
    'lib/src/features/games/imported/dark-island/game_panel.dart';
const _clientPath =
    'lib/src/features/games/imported/dark-island/game_live_client.dart';
const _assetsDir = 'assets/audio/games/dark-island';

void main() {
  group('التراجع الأسّي — يُقاس مباشرةً بلا انتظار', () {
    test('المهل ١ · ٢ · ٤ · ٨ ثم تثبت عند الحدّ', () {
      expect(darkIslandReconnectDelay(0), const Duration(seconds: 1));
      expect(darkIslandReconnectDelay(1), const Duration(seconds: 2));
      expect(darkIslandReconnectDelay(2), const Duration(seconds: 4));
      expect(darkIslandReconnectDelay(3), const Duration(seconds: 8));
      // والتثبيت: المحاولة الرابعة والخامسة لا تزيدان.
      expect(darkIslandReconnectDelay(4), kDarkIslandMaxReconnectDelay);
      expect(darkIslandReconnectDelay(50), kDarkIslandMaxReconnectDelay);
    });

    test('لا تتجاوز الحدّ أبداً ولا تتراجع', () {
      var previous = Duration.zero;
      for (var attempt = 0; attempt < 40; attempt += 1) {
        final delay = darkIslandReconnectDelay(attempt);
        expect(
          delay,
          lessThanOrEqualTo(kDarkIslandMaxReconnectDelay),
          reason: 'المهلة تجاوزت الحدّ عند المحاولة $attempt',
        );
        expect(
          delay,
          greaterThanOrEqualTo(previous),
          reason: 'التراجع نزل عند المحاولة $attempt — تراجع متناقص لا يمنح '
              'الشبكة وقتاً أطول بل يقصفها بمحاولات متلاحقة',
        );
        previous = delay;
      }
    });

    test('الحدّ نفسه يتبع الثابت لا رقماً مكتوباً في الشرط', () {
      // لو كان القصّ `clamp(0, 3)` لكان الثابت مجرّد تعليق: تغييره لا يغيّر
      // شيئاً. والقيمة عند المحاولة العاشرة يجب أن تساوي الثابت حرفياً.
      expect(darkIslandReconnectDelay(10), kDarkIslandMaxReconnectDelay);
    });
  });

  group('صوتا الاتصال — مختلفان وموجودان', () {
    test('الفقد والاستعادة صوتان مختلفان', () {
      expect(
        darkIslandConnectionAsset(connected: true),
        isNot(equals(darkIslandConnectionAsset(connected: false))),
        reason: 'صوت واحد للحالتين يجعل اللاعب — وهو لا يرى — لا يعرف هل '
            'انقطع الاتصال أم عاد، فيظنّ نفسه متصلاً ويحرّك بلا أثر',
      );
    });

    test('الملفّان موجودان فعلاً على القرص', () {
      // **وهذا ليس فحصاً شكلياً:** اسم ملفّ خاطئ لا يُنتج خطأً ولا سجلاً — بل
      // صمتاً. فالصوت «يعمل» في الكود ولا يُسمع شيء أبداً.
      for (final connected in [true, false]) {
        final asset = darkIslandConnectionAsset(connected: connected);
        expect(
          File('$_assetsDir/$asset').existsSync(),
          isTrue,
          reason: 'صوت الاتصال ($asset) غير موجود — سيصمت بلا خطأ',
        );
      }
    });

    test('الصوتان محايدان: لا يستعيران معنى من داخل اللعبة', () {
      // صوت ذو معنى لُعبي (انتقال منطقة · إمداد · هجوم) يُقرأ حدثاً في العالم
      // لا في الاتصال — وهو لبس لا يجوز في معلومة يبني عليها اللاعب حركته.
      const gameplaySounds = <String>{
        'region_transition.wav',
        'airdrop_incoming.wav',
        'airdrop_opened.wav',
        'guardian_attack_launch.wav',
        'runner_attack_launch.wav',
        'stage_start_stinger.wav',
        'final_start.wav',
      };
      for (final connected in [true, false]) {
        expect(
          gameplaySounds.contains(
            darkIslandConnectionAsset(connected: connected),
          ),
          isFalse,
          reason: 'صوت الاتصال استعار صوتاً له معنى داخل اللعبة',
        );
      }
    });
  });

  group('العميل: الفقد له موضع واحد', () {
    late String source;

    setUpAll(() {
      source = read(_clientPath);
    });

    test('onError و onDone كلاهما يمرّ على _handleDisconnect', () {
      expect(
        source.contains('onError: (Object error, StackTrace stack) {\n'
            '        _handleDisconnect();'),
        isTrue,
        reason: 'onError لا يمرّ على الموضع الواحد — إصلاح يُضاف في مسار '
            'ويُنسى في الآخر، والانقطاع واحد وإن تعدّدت أبوابه',
      );
      expect(
        source.contains('onDone: _handleDisconnect,'),
        isTrue,
        reason: 'onDone لا يمرّ على الموضع الواحد',
      );
      // والجسم القديم المكرّر لا يعود.
      expect(
        source.contains('_connection.add(false);\n      },\n      onDone'),
        isFalse,
        reason: 'الجسم المكرّر عاد في مسار الانقطاع',
      );
    });

    test('إعلان الفقد يخرج من موضع واحد لا من موضعين', () {
      expect(
        '_connection.add(false)'.allMatches(source).length,
        1,
        reason: 'أكثر من موضع يُخطر بفقد الاتصال — واللوحة ستُعلن مرّتين '
            'لانقطاع واحد',
      );
      expect(
        '_connection.add(true)'.allMatches(source).length,
        1,
        reason: 'أكثر من موضع يُخطر بالاتصال',
      );
    });

    test('الطابور يُفرَّغ عند الانقطاع', () {
      final handler = source.substring(
        source.indexOf('void _handleDisconnect()'),
        source.indexOf('void _scheduleReconnect()'),
      );
      expect(
        handler.contains('_pendingMessages.clear();'),
        isTrue,
        reason: 'بلا تفريغ تُنفَّذ كل إيماءات الانقطاع دفعةً واحدة عند العودة '
            '— حركات قديمة على عالم تغيّر، فيقفز اللاعب قفزة لا يفسّرها شيء',
      );
    });

    test('الانقطاع يُعلَن مرة واحدة لا مرّتين', () {
      final handler = source.substring(
        source.indexOf('void _handleDisconnect()'),
        source.indexOf('void _scheduleReconnect()'),
      );
      expect(
        handler.contains('if (_disconnected) return;'),
        isTrue,
        reason: 'onError و onDone يقعان للانقطاع الواحد ⇒ إعلانان بصوتين',
      );
    });

    test('إعادة الاتصال تحفظ دور المتفرّج', () {
      // متفرّج يعود بـ`pending` يرى الخادمُ دوره مختلفاً فيردّه `role_locked`
      // — إعادة اتصال تبدو ناجحة على المقبس وتفشل على الانضمام.
      expect(
        source.contains('await connect(spectator: _lastSpectator);'),
        isTrue,
        reason: 'إعادة الاتصال لا تعيد الانضمام بالدور نفسه',
      );
      expect(
        source.contains('_lastSpectator = spectator;'),
        isTrue,
        reason: 'الدور لا يُحفظ عند الاتصال الأول فلا شيء يُستعاد',
      );
    });

    test('حارس واحد يمنع محاولتين متزامنتين، ويُفرَّغ قبل المحاولة', () {
      final scheduler = source.substring(
        source.indexOf('void _scheduleReconnect()'),
        source.indexOf('void addBot('),
      );
      expect(
        scheduler.contains('if (_closed || _reconnectTimer != null) return;'),
        isTrue,
        reason: 'بلا الحارس تُجدَّل محاولات متعدّدة متزامنة',
      );
      // **والموضع يُبحث من داخل جسم المؤقّت لا من أول الملف.** ولو بحثنا من
      // الأول لكان `indexOf` يردّ موضعاً في دالة أخرى، ولو حُذف التفريغ من
      // الجسم لردّ `-1` — و`-1` أصغر من موضع `await` فيمرّ الفحص! أي أن
      // الحارس كان يقيس وجود النصّ **في مكان ما** لا **قبل المحاولة**.
      final callbackIndex = scheduler.indexOf('_reconnectTimer = Timer(');
      expect(
        callbackIndex,
        isNot(-1),
        reason: 'جسم المؤقّت تغيّر — راجع هذا الفحص',
      );
      final clearIndex = scheduler.indexOf(
        '_reconnectTimer = null;',
        callbackIndex,
      );
      final awaitIndex = scheduler.indexOf('await connect(', callbackIndex);
      expect(
        clearIndex,
        isNot(-1),
        reason: 'الحارس لا يُفرَّغ بعد انطلاق المحاولة ⇒ يبقى قائماً أبداً فلا '
            'تُجدَّل محاولة ثانية: محاولة واحدة ثم صمت',
      );
      expect(
        clearIndex,
        lessThan(awaitIndex),
        reason: 'الحارس يُفرَّغ بعد المحاولة ⇒ مسار الفشل يرى الحارس قائماً '
            'فلا يُجدول شيئاً: محاولة واحدة ثم صمت أبدي',
      );
    });

    test('فشل المحاولة يُعيد الجدولة (فشل الفتح لا يمرّ على onError)', () {
      final scheduler = source.substring(
        source.indexOf('void _scheduleReconnect()'),
        source.indexOf('void addBot('),
      );
      expect(
        scheduler.contains('_scheduleReconnect();'),
        isTrue,
        reason: 'onError خاصّة بمقبس مفتوح انقطع لا بفتح فاشل — فبلا جدولة هنا '
            'تتوقّف الإعادة عند أول فشل',
      );
    });

    test('المؤقّت يُلغى عند الإغلاق', () {
      // `dispose` آخر دالة في الملف، فلا مرساة بعده — يُقتطع إلى نهايته.
      final dispose = source.substring(source.indexOf('Future<void> dispose()'));
      expect(
        dispose.contains('_reconnectTimer?.cancel();'),
        isTrue,
        reason: 'مؤقّت معلّق يُبقي العميل حيّاً بعد خروجه من الغرفة، وقد يبدأ '
            'اتصالاً على عميل مُغلق',
      );
    });

    test('فشل الفتح لا يُبقي _channel مضبوطاً على مقبس ميت', () {
      final open = source.substring(
        source.indexOf('_channel = channel;'),
        source.indexOf('void _handleDisconnect()'),
      );
      expect(
        open.contains('on TimeoutException'),
        isFalse,
        reason: 'المهلة وحدها تُصفّر _channel: أي فشل آخر (رفض مصافحة · 401 · '
            'خادم غير قابل للوصول) يُبقي isConnected تكذب، فكل connect لاحق '
            'يعود فوراً — طريق مسدود دائم بلا خطأ ظاهر',
      );
      expect(
        open.contains('_channel = null;'),
        isTrue,
      );
    });
  });

  // **والاسم صُحّح مع العقد (ع١٧):** كان «يُعلَن بصوت ونصّ»، والصحيح اليوم
  // «يُسمَع صوتاً» — فالنصّ انتقل إلى المنصّة. واسمٌ يصف عقداً منقوضاً يُقرأ
  // كأنه يوثّقه، وهو أخطر من غيابه.
  group('اللوحة: الانقطاع يُسمَع صوتاً والكلام للمنصّة', () {
    late String source;

    setUpAll(() {
      source = read(_panelPath);
    });

    test('اللوحة تشترك في connectionChanges', () {
      expect(
        source.contains('_client.connectionChanges.listen('),
        isTrue,
        reason: 'بلا اشتراك يبقى الانقطاع النظيف صامتاً: الحالة «متصل» واللاعب '
            'يحرّك ولا يقع شيء ولا صوت ولا نصّ',
      );
      expect(
        source.contains('_connectionSubscription?.cancel();'),
        isTrue,
        reason: 'اشتراك لا يُلغى في dispose',
      );
    });

    // **⛔ والعقد انقلب (ع١٧) — وهذا الاختبار كان «يشهد للسلوك القديم».**
    //
    // كان يشترط ثلاثة أشياء: أن تُكتب `_status`، وأن يقع **النصّ** المسموع
    // (`_announceKey`)، وأن تقع النغمة. وهو وصفٌ لما كان الكود يفعله لا لما
    // **ينبغي** أن يفعله. وبلاغ اللاعب قلبه: «حالة الاتصال من مسؤولية
    // GamePlanet ولا تظهر في اللعبة».
    //
    // **فالعقد الصحيح ثلاثة غيره:**
    //   (١) **النغمة تبقى** — وهي طريق من لا يرى الوحيد بعد الإصلاح.
    //   (٢) **النصّ يذهب** — الكلام للمنصّة، وإعلانه هنا يجعله يُسمَع مرّتين.
    //   (٣) **وحقل الاتصال يذهب معه** — حالة بلا قارئ تُقرأ كأنها مصدر حقيقة.
    //
    // **ولماذا يُعاد كتابته لا يُحذف؟** لأن الحذف يترك الخاصية **بلا حارس**،
    // فيعود النصّ عند أول تعديل. وهذا هو عُرف المشروع: الاختبار الذي يشهد
    // للعطل يُعاد كتابته ليحرس المعنى.
    test('الفقد يُسمَع صوتاً ولا يُنطَق نصّاً من اللعبة', () {
      final listener = source.substring(
        source.indexOf(
          '_connectionSubscription = _client.connectionChanges.listen(',
        ),
        source.indexOf('if (widget.enableConnection)'),
      );
      // (١) النغمة باقية — طريق من لا يرى.
      expect(
        listener.contains('_audioController.onConnectionLost()'),
        isTrue,
        reason: 'انقطاع بلا صوت ⇒ الكفيف يحرّك ولا يقع شيء ولا يسمع لماذا',
      );
      // (٢) ولا نصّ عربي عن الاتصال — الكلام للمنصّة.
      expect(
        listener.contains('_announceKey('),
        isFalse,
        reason: 'نصّ اتصال داخل اللعبة ⇒ يُسمَع مرّتين لنفس الانقطاع، '
            'والإخبار عن الاتصال شأن GamePlanet لا اللعبة',
      );
      // (٣) ولا حقل حالة يُكتب بلا قارئ.
      expect(
        listener.contains('_status'),
        isFalse,
        reason: 'حالة اتصال بلا قارئ تُقرأ كأنها مصدر حقيقة وليست كذلك',
      );
    });

    // **والتلميح: أُزيل صندوقه من اللوحة بقرار المالك (٢٠/٩).**
    //
    // كان هنا صندوق شرح بلا `liveRegion` (بعد إصلاح ع١٧) وزرّ «كيف ألعب؟»
    // يُعلنه بالطلب. وقد طلب المالك إزالة الاثنين: «تظهر الكثير من الأشياء
    // تشتّت اللاعبين… مثل سطح التحكم بالإيماءات»، و«كيفية اللعب تظهر هناك
    // بدون دخول إلى إجراءات الغرفة» — أي أن **لشرح اللعبة مدخلين لعمل واحد**،
    // وهو نفس ما رفضه بقوله: «كل حاجة عندها زر خاص بها».
    //
    // **والحكم تغيّر من «لا يُقاطِع» إلى «لا وجود له في اللوحة، ومعرفته تصل
    // من موضعها الصحيح».** والفرق ليس تجميلاً: الشرط القديم كان يقيس **غياب
    // خاصية**، وهذا يقيس **وجود منفذين**. فلو أُعيد الصندوق لسقط هذا الحارس —
    // بخلاف القديم الذي كان يمرّ عليه ما دام بلا `liveRegion`، فيُعاد صندوقٌ
    // لا يقاطِع لكنه **يزحم** الشاشة التي اشتكى المالك من زحمتها.
    test('شرح الإيماءات أُزيل من اللوحة، ومعرفته تصل من موضعها الصحيح', () {
      // (١) صندوق الشرح وزرّ المساعدة لم يعودا في اللوحة.
      expect(
        source.contains("{mode}. {hints}'"),
        isFalse,
        reason: 'صندوق الشرح عاد إلى اللوحة — وهو ما أُزيل بقرار المالك',
      );
      expect(
        source.contains('كيف ألعب؟'),
        isFalse,
        reason: 'زرّ الشرح عاد — ولشرح اللعبة مدخلان لعمل واحد',
      );
      // (٢) **والمنفذان البديلان قائمان، وإلا فقد اللاعب الكفيف معرفة الإيماءة:**
      //
      //     أ) يُعلَن التلميح **في اللحظة التي تتغيّر فيها الخريطة** — وهي
      //        اللحظة التي يحتاجها: من بدّل إلى الهجوم يجب أن يسمع أن الأعلى
      //        صار للإخفاء لا للإنقاذ، قبل أن ينفّذ إيماءة لم يردها.
      expect(
        source.contains('_announceGestureHint()'),
        isTrue,
        reason: 'حُذف الإعلان كله ⇒ الكفيف لا يعرف ما تفعله كل إيماءة الآن',
      );
      final toggle = source.substring(
        source.indexOf('void _toggleMode()'),
        source.indexOf('void _announceGestureHint()'),
      );
      expect(
        toggle.contains('_announceGestureHint()'),
        isTrue,
        reason: 'تبديل الوضع لا يُعلن الخريطة الجديدة ⇒ إيماءة تُنفَّذ خطأً',
      );
      //     ب) وقائمة إجراءات الغرفة تشرح اللعبة كاملة — وهي المنفذ الذي
      //        أحال إليه المالك صراحةً («بدون دخول إلى إجراءات الغرفة»).
      final room = read(
        'lib/src/features/games/imported/dark-island/room_actions.dart',
      );
      expect(
        room.contains('showGameHowToPlay'),
        isTrue,
        reason: 'لا منفذ لشرح اللعبة إطلاقاً — فيفقد الكفيف الطريق كله',
      );
      expect(
        room.contains('_howToPlayText'),
        isTrue,
        reason: 'حوار الشرح موجود بلا نصّ ⇒ نافذة فارغة',
      );
    });

    test('الاستعادة مشروطة بفقد سابق', () {
      final listener = source.substring(
        source.indexOf('_connectionSubscription = _client.connectionChanges.listen('),
        source.indexOf('if (widget.enableConnection)'),
      );
      expect(
        listener.contains('final wasLost = _connectionLost;'),
        isTrue,
        reason: 'بلا شرط يُعلَن «استُعيد الاتصال» عند أول اتصال — كذبٌ على '
            'اللاعب يُوهمه أن شيئاً انقطع ولم ينقطع',
      );
      expect(
        listener.contains('if (!wasLost) return;'),
        isTrue,
      );
      expect(
        listener.contains('_audioController.onConnectionRestored()'),
        isTrue,
        reason: 'عودة بلا صوت',
      );
    });

    test('connection_error لا يكتب الحالة ولا يُعلَن في مسار الخطأ', () {
      final errors = source.substring(
        source.indexOf('_errorSubscription = _client.errors.listen('),
        source.indexOf('_connectionSubscription = _client.connectionChanges.listen('),
      );
      expect(
        errors.contains('final isConnectionError ='),
        isTrue,
        reason: 'بلا استثناء يسمع اللاعب إعلانين لانقطاع واحد («الاتصال غير '
            'مستقر» ثم «فُقد الاتصال») فيظنّهما انقطاعين',
      );
      expect(
        errors.contains('if (!isConnectionError)'),
        isTrue,
      );
      expect(
        errors.contains("error.messageKey == 'connection_error' ||"),
        isFalse,
        reason: 'كتابة الحالة من مسار الخطأ عادت — والخطأ يصل بعد إعلان الفقد '
            'فيطمسه بحالة أقل دقّة',
      );
    });
  });

  group('نصوص الاتصال مترجمة — من طبقة المنصّة لا من اللعبة', () {
    // **والمفاتيح هنا هي التي تستعملها المنصّة فعلاً**
    // (`active_room_controller.dart` الأسطر ٧٢٩ و٧٣٧ و٧٥٢ و٧٦٢).
    //
    // وكانت ثلاثة أخرى: `فُقد الاتصال` و`فُقد الاتصال باللعبة، تجري محاولة
    // إعادة الاتصال` و`استُعيد الاتصال باللعبة`. وهي **لم تبقَ في أي قاموس —
    // ولا في المصدر العربي نفسه** — لأنها كانت نصوص **اللعبة**، وقد نُقل
    // الإخبار عن الاتصال إلى المنصّة (بلاغ اللاعب: «الاتصال شأن GamePlanet»).
    //
    // فكان الفحص يقيس مفاتيح ميتة: تسقط الثلاثة إلى العربية **بحكم أنها غير
    // موجودة**، لا بحكم عطل في الترجمة. وهذا أسوأ من فحص غائب: فحص يفشل دائماً
    // يُتعلَّم تجاهله، فيمرّ تحته العطل الحقيقي حين يقع.
    const keys = <String>[
      'فقدت الاتصال بالغرفة، تجري محاولة إعادة الاتصال.',
      'استعدت الاتصال بالغرفة.',
      '{name} فقد الاتصال بالغرفة.',
      '{name} استعاد الاتصال بالغرفة.',
    ];

    test('لا تسقط إلى العربية في en/fr/es', () {
      for (final languageCode in ['en', 'fr', 'es']) {
        final strings = AppStrings.forLanguageCode(languageCode);
        for (final key in keys) {
          final value = strings.text(key);
          expect(
            value,
            isNot(equals(key)),
            reason: 'المفتاح «$key» يسقط إلى العربية في $languageCode',
          );
          expect(value.trim(), isNotEmpty);
        }
      }
    });
  });

  group('ع٩ — رسالة لا يعرفها الخادم', () {
    test('start_game أُزيلت من قائمة رسائل العميل', () {
      // الموزّع في الخادم يعرف `"start"` وحدها، والعميل لا يُرسل `start_game`
      // أبداً — فبقاؤها في القائمة يوهم بعقد غير قائم.
      final source = read(_clientPath);
      expect(
        source.contains("'start_game',"),
        isFalse,
        reason: 'رسالة تُوهم بعقد غير قائم مع الخادم',
      );
      expect(source.contains("'start',"), isTrue);
    });
  });
}
