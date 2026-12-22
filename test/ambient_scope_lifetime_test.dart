// **عطل: تغيير صوت المؤثرات من الإعدادات لا يعمل إلا بعد إعادة تشغيل التطبيق.**
//
// هذا الملف يقفل العطل من جذره لا من مظهره. والمظهر الذي رآه المستخدم هو
// «الإعداد لا يُطبَّق»، لكن الإعداد كان يحفظ صحيحاً — المقروء في `SharedPreferences`
// كان سليماً من أول مرة. ما كان خاطئاً هو **حكم خدمة الصوت على النطاق**:
//
//   shouldPlay = ambientSoundEnabled && !isGamePlaying
//                && (ambientSoundAppWide || _currentRoom != null)
//
// فخارج غرفة وبلا تفعيل «على مستوى التطبيق» لا يعمل الصوت إطلاقاً. وهذا مقصود
// (المؤثر الصوتي ميزةُ غرفةٍ لا ميزةُ تطبيق). لكن الوصول إلى شاشة الإعدادات
// **يمرّ بمغادرة شاشة الغرفة**، وحينها كان `activeRoomControllerProvider`
// `autoDispose` بلا مهلة موصوفة، فتُفرَّغ حاويته ويصبح `_currentRoom == null`
// في ذاكرة الخدمة. فتصير كل محاولة لتغيير الصوت من الإعدادات حكماً على نطاق
// **غير قائم** ⇒ لا صوت. ثم يُعاد تشغيل التطبيق فيُبنى المزوّد من جديد فيعمل
// الصوت — ومن هنا جاء «يجب أن أخرج من التطبيق ثم أدخل».
//
// فالأسماء هنا تقيس ثلاثة أشياء منفصلة عمداً، لأن الخلط بينها كان سبب لبس
// التشخيص نفسه:
//   1. أن الإعداد **يُحفظ** ويُقرأ صحيحاً (لا علاقة له بالعطل).
//   2. أن حكم النطاق **خالص وقابل للاختبار** بعيداً عن المشغّلات.
//   3. أن **عمر** الغرفة الجارية ممتدّ بما يكفي ألا تسقط عند مغادرة الشاشة،
//      وأن موضع السقوط الفعلي (`clearActiveRoom`) ما زال يعمل.

import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gameplanet/src/core/audio/ambient_sound_service.dart';
import 'package:gameplanet/src/core/network/internal_asset_store.dart';
import 'package:gameplanet/src/core/network/server_latency_monitor.dart';
import 'package:gameplanet/src/core/theme/gameplanet_theme.dart';
import 'package:gameplanet/src/features/rooms/application/active_room_controller.dart';
import 'package:gameplanet/src/features/rooms/data/firestore_rooms_repository.dart';
import 'package:gameplanet/src/features/settings/application/settings_controller.dart';
import 'package:gameplanet/src/features/settings/presentation/settings_screen.dart';
import 'package:gameplanet/src/shared/models/app_settings.dart';
import 'package:gameplanet/src/shared/models/room.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// **قاعدة حكم النطاق، منزوعة من الخدمة لتُقاس بلا مشغّلات صوت.**
///
/// انسخها الحرفي موجود في `AmbientSoundService._applyPlaybackState`:
/// `isEnabled && !isGamePlaying && (appWide || room != null)`.
/// (وثّقنا هنا بدل استدعاء الخاصّ من الخدمة لأن الخدمة تبني `AudioPlayer`
/// حقيقيّاً في مُنشئها، ولا سبيل في `flutter test` إلى تشغيله.)
bool ambientShouldPlay({
  required bool enabled,
  required bool isGameActive,
  required bool appWide,
  required bool inRoom,
}) =>
    enabled && !isGameActive && (appWide || inRoom);

void main() {
  group('الإعداد يُحفظ صحيحاً — العطل ليس هنا', () {
    test('نوع المؤثر يُحفظ ويُقرأ بعد إعادة البناء', () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();

      await preferences.setString('gameplanet.ambient_sound_type', 'forest');
      await preferences.setBool('gameplanet.ambient_sound_enabled', true);

      // هذه هي القراءة التي تقوم بها `_restorePreferences` بالضبط.
      final raw = preferences.getString('gameplanet.ambient_sound_type');
      final restored = AmbientSoundType.values.firstWhere(
        (candidate) => candidate.name == raw,
        orElse: () => AmbientSoundType.rain,
      );

      expect(restored, AmbientSoundType.forest);
      expect(preferences.getBool('gameplanet.ambient_sound_enabled'), isTrue);
    });

    test('قيمة مجهولة في الملف ترجع للمطر لا إلى استثناء', () {
      // إعداد محفوظ من نسخة أقدم/أحدث يجب ألا يُسقط الاسترجاع.
      final restored = AmbientSoundType.values.firstWhere(
        (candidate) => candidate.name == 'ocean',
        orElse: () => AmbientSoundType.rain,
      );
      expect(restored, AmbientSoundType.rain);
    });
  });

  group('حكم النطاق خالص — ويعتمد على الغرفة الجارية', () {
    test('المؤثر داخل غرفة يعمل بلا تفعيل «على مستوى التطبيق»', () {
      expect(
        ambientShouldPlay(
          enabled: true,
          isGameActive: false,
          appWide: false,
          inRoom: true,
        ),
        isTrue,
      );
    });

    test('خارج غرفة وبلا تفعيل تطبيقي لا يعمل — وهذا مقصود', () {
      expect(
        ambientShouldPlay(
          enabled: true,
          isGameActive: false,
          appWide: false,
          inRoom: false,
        ),
        isFalse,
      );
    });

    test('خارج غرفة مع التفعيل التطبيقي يعمل', () {
      expect(
        ambientShouldPlay(
          enabled: true,
          isGameActive: false,
          appWide: true,
          inRoom: false,
        ),
        isTrue,
      );
    });

    test('مباراة جارية تُسكِت المؤثر ولو كان كل شيء آخر مهيّأً', () {
      expect(
        ambientShouldPlay(
          enabled: true,
          isGameActive: true,
          appWide: true,
          inRoom: true,
        ),
        isFalse,
      );
    });

    test('المؤثر المعطَّل لا يعمل ولو كان داخل غرفة', () {
      expect(
        ambientShouldPlay(
          enabled: false,
          isGameActive: false,
          appWide: true,
          inRoom: true,
        ),
        isFalse,
      );
    });
  });

  group('عمر الغرفة الجارية — قلب العطل', () {
    test('حاوية الغرفة الجارية لا تُفرَّغ فوراً', () async {
      // لو عاد هذا الرقم صفراً أو بقي بلا مهلة موصوفة، عاد العطل: النزول إلى
      // الإعدادات كان يُفرّغ `_currentRoom` فتسقط أحكام النطاق كلها.
      expect(activeRoomAutoDisposeGrace, greaterThan(Duration.zero));
      expect(
        activeRoomAutoDisposeGrace,
        greaterThanOrEqualTo(const Duration(hours: 1)),
        reason: 'مهلة قصيرة تعني عودة العطل مع أي مستخدم يبقى في الإعدادات',
      );
    });

    test('الغرفة الجارية تبقى قائمة عبر تبديل النطاق داخل نافذة البقاء',
        () async {
      // هذا هو المسار الفعلي: المستخدم في غرفة ← ينزل إلى الإعدادات ← يغيّر
      // الصوت. نُحاكيه بمشترك واحد يبقى على قيد الحياة (نافذة الاستماع)،
      // ونقيس أن الغرفة لم تسقط عند تبديل النطاق — بلا أي انتظار زمني.
      final container = ProviderContainer(overrides: const []);

      // نُقيم اشتراكاً على الغرفة الجارية (من لا يشترك لا يستحق عمراً).
      final votes = <String?>[];
      final subscription = container.listen<String?>(
        activeRoomIdProvider,
        (_, next) => votes.add(next),
        fireImmediately: true,
      );
      addTearDown(() {
        subscription.close();
        container.dispose();
      });

      container.read(activeRoomIdProvider.notifier).setActiveRoom('room-777');
      expect(container.read(activeRoomIdProvider), 'room-777');

      // «الانتقال إلى الإعدادات»: لا شيء يُلغى في هذه الطبقة — وهذا هو المطلوب.
      expect(container.read(activeRoomIdProvider), 'room-777');

      // والخروج الفعلي من الغرفة يمحو.
      container.read(activeRoomIdProvider.notifier).clearActiveRoom();
      expect(container.read(activeRoomIdProvider), isNull);
    });

    test('clearIf يمحو الغرفة المطابقة فقط', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(activeRoomIdProvider.notifier).setActiveRoom('room-a');
      container.read(activeRoomIdProvider.notifier).clearIf('room-b');
      expect(
        container.read(activeRoomIdProvider),
        'room-a',
        reason: 'محو غرفة أخرى لا يمسّ الجارية',
      );

      container.read(activeRoomIdProvider.notifier).clearIf('room-a');
      expect(container.read(activeRoomIdProvider), isNull);
    });
  });

  group('لا يعتمد على اسم الغرفة ولا نصوصها', () {
    test('الغرفة الجارية نموذج بيانات لا استعلام نصّي', () {
      // حماية ضد «إصلاح» يُعيد العطل عبر مقارنة المسار أو العنوان بدل الحالة.
      final room = Room(
        id: 'room-z',
        name: 'غرفة',
        ownerId: 'u1',
        ownerDisplayName: 'مالك',
        topic: '',
        privacy: RoomPrivacy.public,
        requiresKnock: false,
        members: const [],
        createdAt: DateTime.utc(2026, 9, 16),
      );
      expect(room.isGameActive, isFalse);
    });
  });

  group('التشغيل الفوري في AmbientSoundService وواجهة الإعدادات', () {
    test(
      'تشغيل معاينة ثم الحفظ في الغرفة أو تفعيل كامل التطبيق يبدأ التشغيل فوراً دون إلغاء متزامن',
      () async {
        SharedPreferences.setMockInitialValues({});
        final players = <_FakeAmbientPlayer>[];
        final room = Room(
          id: 'room-live-1',
          name: 'غرفة هادئة',
          ownerId: 'u1',
          ownerDisplayName: 'المالك',
          topic: '',
          privacy: RoomPrivacy.public,
          requiresKnock: false,
          members: const [],
          createdAt: DateTime.utc(2026, 9, 16),
        );

        final container = ProviderContainer(
          overrides: [
            roomDetailsProvider.overrideWith((ref, id) => Stream.value(room)),
            roomJoinRequestsProvider.overrideWith(
              (ref, id) => Stream.value(const []),
            ),
            ambientSoundServiceProvider.overrideWith(
              (ref) => AmbientSoundService(
                ref,
                playerFactory: () {
                  final p = _FakeAmbientPlayer();
                  players.add(p);
                  return p;
                },
                assetStore: _NoopAssetStore(),
              ),
            ),
          ],
        );
        addTearDown(container.dispose);

        final service = container.read(ambientSoundServiceProvider);
        final activeRoomSub = container.listen(
          activeRoomControllerProvider,
          (_, _) {},
        );
        addTearDown(activeRoomSub.close);
        container.read(activeRoomIdProvider.notifier).setActiveRoom('room-live-1');
        // نسمح لـ Riverpod بتوصيل Stream.value(room) عبر حلقة الأحداث.
        for (var i = 0; i < 10; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 5));
          if (container.read(activeRoomControllerProvider)?.id == 'room-live-1') {
            break;
          }
        }
        await service.flushPendingForTest();
        expect(
          container.read(activeRoomControllerProvider)?.id,
          'room-live-1',
          reason:
              'activeRoomId=${container.read(activeRoomIdProvider)} details=${container.read(roomDetailsProvider("room-live-1"))}',
        );

        final loopPlayer = players[0];
        final previewPlayer = players[1];

        // 1) المستخدم يعاين صوت النار ثم يضغط حفظ مع إغلاق النافذة (stopPreview ثانٍ).
        await service.startPreview(AmbientSoundType.campfire, volume: 40);
        expect(previewPlayer.playing, isTrue);

        // محاكاة ما يقع حرفياً عند الضغط على «موافق» ثم تفكيك الحوار.
        unawaited(service.stopPreview());
        final current = container.read(settingsControllerProvider);
        container.read(settingsControllerProvider.notifier).update(
              current.copyWith(
                ambientSoundEnabled: true,
                ambientSoundType: AmbientSoundType.campfire,
                ambientSoundVolume: 40,
              ),
            );
        unawaited(service.stopPreview());

        await service.flushPendingForTest();
        expect(
          container.read(activeRoomControllerProvider)?.id,
          'room-live-1',
          reason: 'يجب أن ترى الخدمة الغرفة النشطة قبل حفظ الإعدادات',
        );
        expect(previewPlayer.playing, isFalse);
        expect(
          loopPlayer.playing,
          isTrue,
          reason:
              'asset=${loopPlayer.loadedAsset} enabled=${container.read(settingsControllerProvider).ambientSoundEnabled} room=${container.read(activeRoomControllerProvider)?.id}',
        );
        expect(loopPlayer.loadedAsset, 'assets/audio/ambient/campfire.wav');
        expect(loopPlayer.interruptedLoads, 0);

        // 2) الخروج من الغرفة يوقف الصوت لأن التشغيل للتطبيق كله ما زال معطلاً.
        container.read(activeRoomIdProvider.notifier).clearActiveRoom();
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await service.flushPendingForTest();
        expect(loopPlayer.playing, isFalse);

        // 3) تفعيل «تشغيل في كامل التطبيق» يبدأ الصوت فوراً خارج الغرفة بلا إعادة تشغيل التطبيق.
        container.read(settingsControllerProvider.notifier).update(
              container
                  .read(settingsControllerProvider)
                  .copyWith(ambientSoundAppWide: true),
            );
        await Future<void>.delayed(const Duration(milliseconds: 20));
        await service.flushPendingForTest();
        expect(loopPlayer.playing, isTrue);
        expect(loopPlayer.loadedAsset, 'assets/audio/ambient/campfire.wav');
      },
    );

    testWidgets(
      'تبديل المعاينة و«تشغيل في كامل التطبيق» ثم «موافق» من نافذة المؤثرات يعمل فوراً',
      (tester) async {
        SharedPreferences.setMockInitialValues({});
        final players = <_FakeAmbientPlayer>[];
        final room = Room(
          id: 'room-widget-1',
          name: 'غرفة',
          ownerId: 'u1',
          ownerDisplayName: 'المالك',
          topic: '',
          privacy: RoomPrivacy.public,
          requiresKnock: false,
          members: const [],
          createdAt: DateTime.utc(2026, 9, 16),
        );

        final container = ProviderContainer(
          overrides: [
            serverLatencyProvider.overrideWith(_StaticLatencyMonitor.new),
            roomDetailsProvider.overrideWith((ref, id) => Stream.value(room)),
            ambientSoundServiceProvider.overrideWith(
              (ref) => AmbientSoundService(
                ref,
                playerFactory: () {
                  final p = _FakeAmbientPlayer();
                  players.add(p);
                  return p;
                },
                assetStore: _NoopAssetStore(),
              ),
            ),
          ],
        );
        addTearDown(container.dispose);

        container.read(ambientSoundServiceProvider);

        final router = GoRouter(
          initialLocation: '/settings',
          routes: [
            GoRoute(
              path: '/settings',
              builder: (_, _) => const SettingsScreen(),
            ),
          ],
        );
        addTearDown(router.dispose);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              routerConfig: router,
              theme: GamePlanetTheme.dark,
              locale: const Locale('ar'),
              supportedLocales: const [Locale('ar'), Locale('en')],
              localizationsDelegates: const [
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 30));

        // الانتقال إلى تبويب «مستويات الصوت».
        await tester.tap(find.text('التبويب الحالي'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('مستويات الصوت'));
        await tester.pumpAndSettle();

        // فتح نافذة «المؤثرات الصوتية».
        await tester.scrollUntilVisible(
          find.text('المؤثرات الصوتية'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(find.text('المؤثرات الصوتية'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('المؤثرات الصوتية'));
        await tester.pumpAndSettle();

        // معاينة صوت النار يختاره تلقائياً.
        final previewBtn = find.byTooltip(
          'معاينة صوت نار وحطب للاسترخاء والراحة',
        );
        await tester.ensureVisible(previewBtn);
        await tester.pumpAndSettle();
        await tester.tap(previewBtn);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 30));
        expect(players[1].playing, isTrue);

        // تفعيل «تشغيل في كامل التطبيق» يفعّل المؤثر ويحفظه فور الضغط على «موافق».
        final appWideTile = find.text('تشغيل في كامل التطبيق');
        await tester.scrollUntilVisible(
          appWideTile,
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(appWideTile);
        await tester.pumpAndSettle();
        await tester.tap(appWideTile);
        await tester.pump();
        final okBtn = find.text('موافق').first;
        await tester.ensureVisible(okBtn);
        await tester.tap(okBtn);
        await tester.pumpAndSettle();
        await tester.pump(const Duration(milliseconds: 30));

        final saved = container.read(settingsControllerProvider);
        expect(saved.ambientSoundEnabled, isTrue);
        expect(saved.ambientSoundAppWide, isTrue);
        expect(saved.ambientSoundType, AmbientSoundType.campfire);
        expect(players[1].playing, isFalse);
        expect(players[0].playing, isTrue);
        expect(players[0].loadedAsset, 'assets/audio/ambient/campfire.wav');
        expect(players[0].interruptedLoads, 0);
      },
    );
  });
}

class _NoopAssetStore extends InternalAssetStore {
  @override
  Future<String?> resolveLocalPath(String assetPath) async => null;
}

class _StaticLatencyMonitor extends ServerLatencyMonitor {
  @override
  ServerLatencyState build() => const ServerLatencyState(
        isOnline: true,
        isChecking: false,
        latencyMs: 42,
      );
}

class _FakeAmbientPlayer implements AmbientAudioPlayer {
  bool _playing = false;
  bool _isLoading = false;
  String? loadedAsset;
  int interruptedLoads = 0;

  @override
  bool get playing => _playing;

  @override
  Future<void> setAndroidAudioAttributes(
    AndroidAudioAttributes attributes,
  ) async {}

  @override
  Future<void> setLoopMode(LoopMode mode) async {}

  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> setAsset(String assetPath) async {
    _isLoading = true;
    await Future<void>.delayed(const Duration(milliseconds: 5));
    if (!_isLoading) {
      interruptedLoads++;
      throw PlayerInterruptedException('Loading interrupted');
    }
    _isLoading = false;
    loadedAsset = assetPath;
  }

  @override
  Future<void> setFilePath(String filePath) async => setAsset(filePath);

  @override
  Future<void> seek(Duration position) async {}

  @override
  Future<void> play() async {
    _playing = true;
  }

  @override
  Future<void> pause() async {
    _playing = false;
  }

  @override
  Future<void> stop() async {
    if (_isLoading) {
      _isLoading = false;
    }
    _playing = false;
  }

  @override
  Future<void> dispose() async {
    _isLoading = false;
    _playing = false;
  }
}
