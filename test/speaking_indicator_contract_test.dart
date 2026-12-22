import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gameplanet/src/core/theme/gameplanet_theme.dart';
import 'package:gameplanet/src/core/voice/agora_voice_service.dart';
import 'package:gameplanet/src/features/rooms/application/voice_room_controller.dart';
import 'package:gameplanet/src/shared/widgets/gameplanet_speaking_ring.dart';

/// عقد «مؤشر التحدث الحيّ» في GamePlanet.
///
/// هذا الملف يحرس سلسلة كاملة كانت مقطوعة في ثلاث نقاط، وأي انكسار في أي
/// منها يُعيد التطبيق إلى مؤشر ثنائي عادي:
///
/// 1. **Agora** يرسل شدّة صوت لكل متحدث → كانت تُختصر إلى `bool` وتُهمل.
/// 2. **المتحكم** يستقبل الشدّة → كانت بوابته تُسقط أي تحديث لا تتغيّر فيه
///    مجموعة المتحدثين، فتظل الحلقة جامدة على من يتحدث بصوت عالٍ ثم يهمس.
/// 3. **الودجة** ترسم الحلقة → يجب أن تبقى زخرفة صامتة لقارئ الشاشة، وأن
///    تتحوّل إلى حلقة ساكنة عند «تقليل الحركة» بدل أن تختفي أو تنبض.
///
/// الاختبار رقم 3 في المجموعة الثانية هو **اختبار الانحدار الأساسي**: كان
/// يفشل قبل إصلاح البوابة، وينجح بعده.
void main() {
  // ---------------------------------------------------------------------
  // 1. طبقة Agora: تحويل الشدّة الخام إلى مستوى مُدرَك.
  // ---------------------------------------------------------------------
  group('تطبيع شدّة صوت Agora', () {
    test('الصفر والسالِب يعطيان صفراً — الصمت لا يرسم توهّجاً', () {
      expect(normalizeAudioLevel(0), 0);
      expect(normalizeAudioLevel(-5), 0);
      expect(normalizeAudioLevel(-1000), 0);
    });

    test('الحدّ الأقصى يعطي 1 والقيم فوقه تُقصّ إليه', () {
      expect(normalizeAudioLevel(kAgoraMaxVolume), closeTo(1.0, 1e-9));
      expect(normalizeAudioLevel(kAgoraMaxVolume + 500), closeTo(1.0, 1e-9));
      expect(normalizeAudioLevel(100000), lessThanOrEqualTo(1.0));
    });

    test('الترتيب محفوظ: زيادة الشدّة تعني دائماً زيادة المستوى', () {
      var previous = -1.0;
      for (var volume = 0; volume <= kAgoraMaxVolume; volume++) {
        final level = normalizeAudioLevel(volume);
        expect(
          level,
          greaterThanOrEqualTo(previous),
          reason: 'انكسر الترتيب عند الشدّة $volume',
        );
        previous = level;
      }
    });

    test('المدى صالح دائماً بين 0 و1', () {
      for (var volume = -20; volume <= 300; volume += 3) {
        final level = normalizeAudioLevel(volume);
        expect(level, inInclusiveRange(0.0, 1.0));
      }
    });

    test(
      'صوت الكلام العادي يقع في مدى مرئي لا في شريط ضيّق',
      () {
        // ‎40–120‎ هو نطاق الكلام الطبيعي من ‎255‎. لو قسمنا قسمة خطية
        // لكان ‎0.16–0.47‎ أي حلقة شبه ساكنة — وهذا بالضبط ما نمنعه.
        final quiet = normalizeAudioLevel(40);
        final loud = normalizeAudioLevel(120);
        expect(quiet, greaterThan(0.35));
        expect(loud, greaterThan(0.65));
        expect(loud - quiet, greaterThan(0.25));
      },
    );
  });

  // ---------------------------------------------------------------------
  // 2. منطق المتحكم: التكميم وبوابة النشر.
  // ---------------------------------------------------------------------
  group('منطق شدّة الصوت في المتحكم', () {
    test('التكميم: الصفر صفر والواحد واحد والقيم تُقرَّب لدرجة ثابتة', () {
      expect(VoiceAudioLevels.quantize(0), 0);
      expect(VoiceAudioLevels.quantize(-1), 0);
      expect(VoiceAudioLevels.quantize(1), 1);
      expect(VoiceAudioLevels.quantize(2), 1);

      for (var i = 0; i <= 100; i++) {
        final level = i / 100;
        final quantized = VoiceAudioLevels.quantize(level);
        final steps = quantized * VoiceAudioLevels.steps;
        expect(
          steps,
          closeTo(steps.roundToDouble(), 1e-9),
          reason: 'الدرجة $quantized ليست من مضاعفات 1/${VoiceAudioLevels.steps}',
        );
      }
    });

    test('التكميم يمنع عاصفة إعادة البناء', () {
      // محاكاة شدّة صوت متذبذبة كما تصل من Agora: 200 قراءة خام.
      final raw = <double>[
        for (var i = 0; i < 200; i++)
          normalizeAudioLevel((80 + 40 * math.sin(i / 3)).round()),
      ];
      final distinct = raw.map(VoiceAudioLevels.quantize).toSet();
      expect(
        distinct.length,
        lessThanOrEqualTo(VoiceAudioLevels.steps + 1),
        reason: '200 قراءة يجب أن تنكمش إلى درجات معدودة، وإلا أعدنا بناء '
            'الواجهة عشرات المرات في الثانية بلا فائدة مرئية',
      );
      // ومع ذلك يبقى المدى محسوساً فعلاً لا درجة واحدة.
      expect(distinct.length, greaterThan(2));
    });

    test(
      'اختبار الانحدار: تغيّر الشدّة وحده — بنفس المتحدثين ونفس الرايات — '
      'يجب أن ينشر تحديثاً',
      () {
        // نفس المتحدث، نفس «يتحدث»، شدّة مختلفة. هذه هي الحالة التي كانت
        // تسقط في البوابة القديمة (كانت تفحص المجموعة والراية فقط) فيبقى
        // مؤشر المتحدث جامداً رغم أن صوته تغيّر.
        final published = VoiceAudioLevels.shouldPublish(
          previousUids: const {101},
          nextUids: const {101},
          previousLocalSpeaking: false,
          nextLocalSpeaking: false,
          previousLevels: const {101: 0.25},
          nextLevels: const {101: 0.75},
          previousLocalLevel: 0,
          nextLocalLevel: 0,
        );
        expect(published, isTrue);
      },
    );

    test('اختبار الانحدار: تغيّر شدّة صوت المستخدم وحده ينشر تحديثاً', () {
      final published = VoiceAudioLevels.shouldPublish(
        previousUids: const <int>{},
        nextUids: const <int>{},
        previousLocalSpeaking: true,
        nextLocalSpeaking: true,
        previousLevels: const <int, double>{},
        nextLevels: const <int, double>{},
        previousLocalLevel: 0.3125,
        nextLocalLevel: 0.8125,
      );
      expect(published, isTrue);
    });

    test('توثيق العطل الأصلي: البوابة القديمة كانت تُسقط هذا التحديث', () {
      // إعادة بناء الشرط القديم بالحرف كما كان في `voice_room_controller`:
      //
      //   final speakingChanged = previous.length != next.length ||
      //       !previous.containsAll(next);
      //   final localChanged = previousLocal != nextLocal;
      //   if (speakingChanged || localChanged) { … }
      //
      // لا يظهر في الشرط أي ذكر للشدّة، لذلك كانت قراءة الشدّة الواحدة
      // تُسقط بالكامل: نفس المتحدث، نفس «يتحدث»، شدّة مختلفة.
      const previousUids = {101};
      const nextUids = {101};
      const previousLocal = false;
      const nextLocal = false;

      final legacySpeakingChanged =
          previousUids.length != nextUids.length ||
          !previousUids.containsAll(nextUids);
      final legacyLocalChanged = previousLocal != nextLocal;
      final legacyWouldPublish = legacySpeakingChanged || legacyLocalChanged;

      expect(
        legacyWouldPublish,
        isFalse,
        reason: 'هذا هو العطل بعينه: الشدّة تتغيّر ولا شيء يُنشر',
      );

      // ونفس المدخلات تماماً على البوابة الجديدة.
      expect(
        VoiceAudioLevels.shouldPublish(
          previousUids: previousUids,
          nextUids: nextUids,
          previousLocalSpeaking: previousLocal,
          nextLocalSpeaking: nextLocal,
          previousLevels: const {101: 0.25},
          nextLevels: const {101: 0.75},
          previousLocalLevel: 0,
          nextLocalLevel: 0,
        ),
        isTrue,
        reason: 'البوابة الجديدة تنشر نفس التحديث',
      );
    });

    test('لا نشر بلا تغيّر حقيقي — درءاً لإعادة البناء الفارغة', () {
      final published = VoiceAudioLevels.shouldPublish(
        previousUids: const {7},
        nextUids: const {7},
        previousLocalSpeaking: true,
        nextLocalSpeaking: true,
        previousLevels: const {7: 0.5},
        nextLevels: const {7: 0.5},
        previousLocalLevel: 0.5,
        nextLocalLevel: 0.5,
      );
      expect(published, isFalse);
    });

    test('تغيّر مجموعة المتحدثين ينشر تحديثاً', () {
      expect(
        VoiceAudioLevels.shouldPublish(
          previousUids: const {1},
          nextUids: const {1, 2},
          previousLocalSpeaking: false,
          nextLocalSpeaking: false,
          previousLevels: const {1: 0.5},
          nextLevels: const {1: 0.5, 2: 0.5},
          previousLocalLevel: 0,
          nextLocalLevel: 0,
        ),
        isTrue,
      );
    });

    test('تغيّر راية «يتحدث» المحلية ينشر تحديثاً — السلوك القديم محفوظ', () {
      expect(
        VoiceAudioLevels.shouldPublish(
          previousUids: const <int>{},
          nextUids: const <int>{},
          previousLocalSpeaking: false,
          nextLocalSpeaking: true,
          previousLevels: const <int, double>{},
          nextLevels: const <int, double>{},
          previousLocalLevel: 0,
          nextLocalLevel: 0,
        ),
        isTrue,
      );
    });

    test('الشدّة تُشتق من المتحدثين الحاليين فقط فلا تبقى حلقة معلّقة', () {
      // العضو 9 صمت ولم يعد Agora يرسل عنه قراءة، لكن الخريطة القديمة
      // ما زالت تحمل شدّته. الاشتقاق من المجموعة الحالية يمنع بقاء حلقته.
      final levels = VoiceAudioLevels.forSpeakers(
        uids: const {4},
        rawLevels: const {4: 0.5, 9: 0.9},
      );
      expect(levels.keys, equals(<int>[4]));
      expect(levels[9], isNull);
    });

    test('متحدث بلا قراءة شدّة يُعامَل بصفر لا بانهيار', () {
      final levels = VoiceAudioLevels.forSpeakers(
        uids: const {3},
        rawLevels: const <int, double>{},
      );
      expect(levels[3], 0);
    });

    test('مقارنة الخرائط تكشف فرق الطول وفرق القيمة', () {
      expect(
        VoiceAudioLevels.levelsDiffer(const {1: 0.5}, const {1: 0.5, 2: 0.5}),
        isTrue,
      );
      expect(
        VoiceAudioLevels.levelsDiffer(const {1: 0.5}, const {1: 0.75}),
        isTrue,
      );
      expect(
        VoiceAudioLevels.levelsDiffer(const {1: 0.5}, const {1: 0.5}),
        isFalse,
      );
    });

    test('الحالة الابتدائية سليمة: لا شدّة ولا متحدثون', () {
      const state = VoiceRoomState.disconnected();
      expect(state.speakingLevels, isEmpty);
      expect(state.localAudioLevel, 0);
      expect(state.speakingUids, isEmpty);
      expect(state.isLocalSpeaking, isFalse);
    });
  });

  // ---------------------------------------------------------------------
  // 3. الودجة: الزخرفة الصامتة واحترام تقليل الحركة.
  // ---------------------------------------------------------------------
  group('حلقة التحدث', () {
    Widget harness({
      required double level,
      bool dark = true,
      bool reduceMotion = false,
      bool enabled = true,
      double width = 320,
    }) => MaterialApp(
      theme: dark ? GamePlanetTheme.dark : GamePlanetTheme.light,
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
          child: Scaffold(
            body: Center(
              child: SizedBox(
                width: width,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GpSpeakingRing(
                      level: level,
                      enabled: enabled,
                      child: const Icon(Icons.mic, size: 24),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );

    BoxDecoration decorationOf(WidgetTester tester) {
      final box = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(GpSpeakingRing),
          matching: find.byType(DecoratedBox),
        ),
      );
      return box.decoration as BoxDecoration;
    }

    double ringAlpha(WidgetTester tester) {
      final border = decorationOf(tester).border! as Border;
      return border.top.color.a;
    }

    testWidgets('الحلقة محايدة دلالياً: لا تضيف ولا تُسقط دلالة المحتوى', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        MaterialApp(
          theme: GamePlanetTheme.dark,
          home: Scaffold(
            body: Center(
              child: GpSpeakingRing(
                level: 0.8,
                child: const Icon(Icons.mic, semanticLabel: 'ميكروفون'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // دلالة المحتوى تمرّ كما هي: الحلقة لا تُضيف وصفاً من عندها…
      final content = find.bySemanticsLabel('ميكروفون');
      expect(content, findsOneWidget);
      // …ولا تُسقط وصف المحتوى. القيمة المساوية بالضبط تعني أن الحلقة
      // لم تُضف حرفاً: لو أضافت، لكان الوصف نصاً مركّباً لا مطابقاً.
      expect(tester.getSemantics(content).label, 'ميكروفون');

      handle.dispose();
    });

    testWidgets(
      'الحلقة لا تُعلن شدّة الصوت لقارئ الشاشة — القيمة تتغيّر 5 مرات/ثانية',
      (tester) async {
        final handle = tester.ensureSemantics();
        for (final level in <double>[0, 0.35, 0.7, 1]) {
          await tester.pumpWidget(
            MaterialApp(
              theme: GamePlanetTheme.dark,
              home: Scaffold(
                body: Center(
                  child: GpSpeakingRing(
                    level: level,
                    child: const Icon(Icons.mic),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
        }

        // لا يوجد أي وصف يحمل رقماً أو نسبة من الشدّة.
        expect(find.bySemanticsLabel(RegExp(r'\d')), findsNothing);
        handle.dispose();
      },
    );

    testWidgets('عند «تقليل الحركة» تثبت الحلقة ولا تتبع الشدّة', (tester) async {
      await tester.pumpWidget(harness(level: 0.2, reduceMotion: true));
      await tester.pumpAndSettle();
      final quiet = ringAlpha(tester);

      await tester.pumpWidget(harness(level: 0.95, reduceMotion: true));
      await tester.pumpAndSettle();
      final loud = ringAlpha(tester);

      expect(quiet, greaterThan(0), reason: 'الحالة يجب أن تبقى مرئية');
      expect(
        loud,
        quiet,
        reason: 'مع تقليل الحركة تُلغى الحركة وحدها، ولا يُلغى مؤشر الحالة',
      );
    });

    testWidgets('بلا تقليل الحركة تتبع الحلقة الشدّة فعلاً', (tester) async {
      await tester.pumpWidget(harness(level: 0.2));
      await tester.pumpAndSettle();
      final quiet = ringAlpha(tester);

      await tester.pumpWidget(harness(level: 0.95));
      await tester.pumpAndSettle();
      final loud = ringAlpha(tester);

      expect(loud, greaterThan(quiet));
    });

    testWidgets('عند الصمت أو التعطيل لا يرسم ظلاً إطلاقاً', (tester) async {
      await tester.pumpWidget(harness(level: 0, enabled: true));
      await tester.pumpAndSettle();
      expect(decorationOf(tester).boxShadow, isEmpty);

      await tester.pumpWidget(harness(level: 0.9, enabled: false));
      await tester.pumpAndSettle();
      expect(decorationOf(tester).boxShadow, isEmpty);
      expect(ringAlpha(tester), 0);
    });

    testWidgets('النظامان البصريان يعملان: توهّج في الداكن وظل ملوّن في الفاتح', (
      tester,
    ) async {
      await tester.pumpWidget(harness(level: 0.8, dark: true));
      await tester.pumpAndSettle();
      expect(decorationOf(tester).boxShadow, isNotEmpty);

      await tester.pumpWidget(harness(level: 0.8, dark: false));
      await tester.pumpAndSettle();
      expect(decorationOf(tester).boxShadow, isNotEmpty);
    });

    testWidgets('لا تجاوز تخطيط عند أضيق عرض', (tester) async {
      await tester.pumpWidget(harness(level: 1, width: 320));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.pumpWidget(
        harness(level: 1, width: 320, dark: false, reduceMotion: true),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('الحلقة دائرية بحدّ موحّد — لا استثناء Border غير موحّد', (
      tester,
    ) async {
      await tester.pumpWidget(harness(level: 0.6));
      await tester.pumpAndSettle();
      final decoration = decorationOf(tester);
      expect(decoration.shape, BoxShape.circle);
      final border = decoration.border! as Border;
      expect(border.top, border.bottom);
      expect(border.left, border.right);
      expect(tester.takeException(), isNull);
    });
  });
}
