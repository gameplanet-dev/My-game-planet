import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/accessibility/clean_material_localizations.dart';
import 'package:gameplanet/src/core/accessibility/game_announcer.dart';
import 'package:gameplanet/src/core/accessibility/modal_accessibility.dart';
import 'package:gameplanet/src/core/audio/audio_feedback_service.dart';
import 'package:gameplanet/src/core/calls/call_notifications_service.dart';
import 'package:gameplanet/src/core/calls/private_call_audio_cue_service.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/core/network/server_latency_monitor.dart';
import 'package:gameplanet/src/core/presence/application_presence_controller.dart';
import 'package:gameplanet/src/core/theme/gameplanet_theme.dart';
import 'package:gameplanet/src/features/auth/application/session_controller.dart';
import 'package:gameplanet/src/features/rooms/application/voice_room_controller.dart';
import 'package:gameplanet/src/features/rooms/data/firestore_rooms_repository.dart';
import 'package:gameplanet/src/features/rooms/presentation/room_detail_screen.dart';
import 'package:gameplanet/src/features/settings/application/settings_controller.dart';
import 'package:gameplanet/src/shared/models/app_session.dart';
import 'package:gameplanet/src/shared/models/app_settings.dart';
import 'package:gameplanet/src/shared/models/app_user.dart';
import 'package:gameplanet/src/shared/models/room.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestAudioFeedbackService extends Fake implements AudioFeedbackService {
  @override
  Future<void> play(AppSound sound, {double speed = 1.0}) async {}

  @override
  Future<void> playRoomEntrySequence({required bool isPrivateOrKnock}) async {}

  @override
  Future<void> stopAllRoomGameAudio() async {}
}

class _TestGameAnnouncer extends Fake implements GameAnnouncer {
  /// ما نُطق فعلاً — يُقرأ في الاختبارات التي تتحقّق من الإعلان.
  final List<String> spoken = [];

  @override
  void configure({
    required bool enabled,
    required String languageCode,
    required int volume,
  }) {}

  @override
  Future<void> announce(
    String message, {
    AnnouncePriority priority = AnnouncePriority.normal,
  }) async {
    spoken.add(message);
  }

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {}
}

class _TestAuthController extends AuthController {
  _TestAuthController(this._user);

  final AppUser _user;

  @override
  AppSession build() =>
      AppSession(status: SessionStatus.authenticated, user: _user);
}

class _TestSettingsController extends SettingsController {
  _TestSettingsController(this._settings);

  final AppSettings _settings;

  @override
  AppSettings build() => _settings;
}

class _TestLatencyMonitor extends ServerLatencyMonitor {
  @override
  ServerLatencyState build() => const ServerLatencyState(
    isOnline: true,
    isChecking: false,
    latencyMs: 25,
    isWeak: false,
  );
}

class _TestPresenceController extends ApplicationPresenceController {
  @override
  Future<void> publishActiveRoom(String? roomId) async {
    state = roomId;
  }
}

class _TestVoiceController extends VoiceRoomController {
  @override
  VoiceRoomState build() => const VoiceRoomState.disconnected();

  @override
  bool isDisconnectingFor(String roomId) => false;

  // **ولماذا نُجاوز هذه الثلاثة صراحةً؟** لأن `build()` هنا لا يُنشئ خدمة
  // Agora (وهو ما يفعله الأصل)، فتبقى `_voiceService` فارغة ويُرمى
  // `Null check operator used on a null value` لحظة بناء قائمة الإجراءات.
  // والمُقلَّد يجب أن يُقلّد كل ما تقرأه الواجهة، لا بعضه.
  @override
  bool get isPhoneAudioSharing => false;

  @override
  bool get isPhoneAudioPermissionDenied => false;

  @override
  int get phoneAudioVolume => 80;

  @override
  Future<void> connect(String roomId, {bool mutedByRoomOwner = false}) async {
    state = VoiceRoomState(
      status: VoiceConnectionStatus.connected,
      roomId: roomId,
      isMicrophoneMuted: mutedByRoomOwner,
      isMutedByRoomOwner: mutedByRoomOwner,
    );
  }

  @override
  Future<void> disconnect({String? expectedRoomId}) async {
    state = const VoiceRoomState.disconnected();
  }
}

AppUser _testUser(String id, String name) => AppUser(
  id: id,
  email: '$id@example.com',
  displayName: name,
  handle: id,
  gender: Gender.preferNotToSay,
  birthDate: DateTime(2000),
  bio: '',
  presence: Presence.online,
  country: 'المغرب',
);

Room _testRoom({
  required String id,
  required RoomTableType type,
  required List<RoomMember> members,
  RoomPrivacy privacy = RoomPrivacy.public,
}) => Room(
  id: id,
  name: 'غرفة الاختبار',
  ownerId: members.first.userId,
  ownerDisplayName: members.first.displayName,
  topic: 'عام',
  privacy: privacy,
  requiresKnock: privacy == RoomPrivacy.private,
  members: members,
  createdAt: DateTime.utc(2026, 12, 1),
  type: type,
);

RoomMember _testMember(
  String id,
  String name, {
  RoomMemberRole role = RoomMemberRole.member,
  DateTime? joinedAt,
}) => RoomMember(
  userId: id,
  displayName: name,
  handle: id,
  role: role,
  joinedAt: joinedAt ?? DateTime.utc(2026, 12, 1),
);

/// يُفرّغ مؤقّتات إعادة المحاولة التي يزرعها عميل حضور الغرفة.
///
/// **ولماذا نحتاجه؟** نداءات `RoomPresenceClient` هنا «أطلق وانسَ»: ترمي في
/// بيئة الاختبار (لا شبكة ولا جلسة Firebase) فتعيد المحاولة بتأخير متزايد،
/// فينتهي الاختبار ومؤقّت المحاولة التالية ما زال حياً، فيفشل بقاعدة
/// `!timersPending` — مع أن السلوك المُختبَر سليم. وثلاث ثوانٍ تغطّي محاولات
/// العميل الثلاث (٣٥٠ + ٧٠٠ مللي تقريباً).
Future<void> _drainPresenceRetries(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 3));
}

List<String> _collectSemanticLabels(SemanticsNode? root) {
  final labels = <String>[];
  void visit(SemanticsNode node) {
    final data = node.getSemanticsData();
    if (data.label.isNotEmpty) {
      labels.add(data.label);
    }
    if (data.tooltip.isNotEmpty) {
      labels.add(data.tooltip);
    }
    node.visitChildren((child) {
      visit(child);
      return true;
    });
  }

  if (root != null) visit(root);
  return labels;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('تعطيل الطبقات الخلفية وتمويه/رفض في Android 11–16', () {
    testWidgets('GamePlanetMaterialLocalizations يزيل تمويه ورفض في كل اللغات', (
      tester,
    ) async {
      final semanticsHandle = tester.ensureSemantics();
      try {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('ar'),
            supportedLocales: const [
              Locale('ar'),
              Locale('en'),
              Locale('fr'),
              Locale('es'),
            ],
            localizationsDelegates: const [
              GamePlanetMaterialLocalizationsDelegate(),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ElevatedButton(
                        onPressed: () {
                          unawaited(
                            showGamePlanetDialog<void>(
                              context: context,
                              barrierDismissible: true,
                              builder: (dCtx) => AlertDialog(
                                title: const Text('حوار اختباري'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.of(dCtx).pop(),
                                    child: const Text('حسناً'),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                        child: const Text('فتح حوار'),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          unawaited(
                            showGamePlanetModalBottomSheet<void>(
                              context: context,
                              isDismissible: true,
                              builder: (sCtx) => SafeArea(
                                child: ListTile(
                                  title: const Text('عنصر قائمة'),
                                  onTap: () => Navigator.of(sCtx).pop(),
                                ),
                              ),
                            ),
                          );
                        },
                        child: const Text('فتح قائمة'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );

        // **ولماذا ننتظر هنا؟** لأن مُفوِّض الترجمة `load` غير متزامن، فأول
        // إطار يرسم حاوية فارغة حتى تُحمَّل الموارد؛ وبغير هذا الانتظار يبحث
        // الاختبار عن نص لم يُبنَ بعد فيفشل بـ«No element».
        await tester.pumpAndSettle();

        final ctx = tester.element(find.text('فتح حوار'));
        final loc = MaterialLocalizations.of(ctx);
        expect(loc.scrimLabel, isEmpty);
        expect(loc.modalBarrierDismissLabel, isEmpty);
        expect(loc.scrimOnTapHint('نافذة'), isEmpty);

        // حوار مع barrierDismissible: true — لا عقدة "رفض" أو "تمويه".
        await tester.tap(find.text('فتح حوار'));
        await tester.pumpAndSettle();
        var labels = _collectSemanticLabels(
          tester.binding.rootPipelineOwner.semanticsOwner?.rootSemanticsNode,
        );
        expect(labels.any((l) => l.contains('تمويه') || l.contains('رفض')), isFalse);
        await tester.tap(find.text('حسناً'));
        await tester.pumpAndSettle();

        // قائمة سفلية مع isDismissible: true — لا عقدة "تمويه" أو "رفض".
        await tester.tap(find.text('فتح قائمة'));
        await tester.pumpAndSettle();
        labels = _collectSemanticLabels(
          tester.binding.rootPipelineOwner.semanticsOwner?.rootSemanticsNode,
        );
        expect(labels.any((l) => l.contains('تمويه') || l.contains('رفض')), isFalse);
      } finally {
        semanticsHandle.dispose();
      }
    });

    test('Android styles-v31 يعطل android:windowBlurBehindEnabled', () {
      final styles = File(
        'android/app/src/main/res/values-v31/styles.xml',
      ).readAsStringSync();
      expect(
        styles.contains('android:windowBlurBehindEnabled">false</item>'),
        isTrue,
      );
    });
  });

  group('أصوات المكالمات الاحترافية وقناة الإشعار', () {
    test('نغمة الاستقبال والاتصال مختلفان عن نغمة الانتظار ومزامنان مع raw', () {
      final ringtone = File(
        'assets/audio/system/call_ringtone.wav',
      ).readAsBytesSync();
      final ringtoneRaw = File(
        'android/app/src/main/res/raw/call_ringtone.wav',
      ).readAsBytesSync();
      final ringback = File(
        'assets/audio/system/call_ringback.wav',
      ).readAsBytesSync();
      final connected = File(
        'assets/audio/system/call_connected.wav',
      ).readAsBytesSync();
      final ended = File(
        'assets/audio/system/call_ended.wav',
      ).readAsBytesSync();

      expect(ringtone, equals(ringtoneRaw));
      expect(ringtone, isNot(equals(ringback)));
      expect(connected, isNot(equals(ringtone)));
      expect(connected, isNot(equals(ringback)));
      expect(connected, isNot(equals(ended)));
      expect(String.fromCharCodes(connected.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(connected.sublist(8, 12)), 'WAVE');
      expect(kCallsNotificationChannelId, 'gameplanet_calls_v2');

      final mainActivity = File(
        'android/app/src/main/kotlin/com/oussama/gameplanet/MainActivity.kt',
      ).readAsStringSync();
      expect(mainActivity.contains('"gameplanet_calls_v2"'), isTrue);
      expect(
        mainActivity.contains('deleteNotificationChannel(LEGACY_CALLS_NOTIFICATION_CHANNEL)'),
        isTrue,
      );

      final callControllerSrc = File(
        'lib/src/core/calls/private_call_controller.dart',
      ).readAsStringSync();
      expect(callControllerSrc.contains('_cueService.playCallConnected()'), isTrue);
      // تأكيد وجود الدالة على الصنف
      expect(PrivateCallAudioCueService.new, isA<Function>());
    });
  });

  group('مزامنة قالب مولد الألعاب ومستورد الحزم', () {
    test('القالب يوقف الصوت في dispose ويدعم handleVoluntaryLeave وبوت البديل', () {
      final templateSrc = File(
        'tool/create_game_package_template.mjs',
      ).readAsStringSync();
      expect(templateSrc.contains('stopImportedGameLoop()'), isTrue);
      expect(templateSrc.contains('stopImportedGameEffects()'), isTrue);
      expect(templateSrc.contains('_announcer.stop()'), isTrue);
      expect(templateSrc.contains('void handleVoluntaryLeave('), isTrue);
      expect(templateSrc.contains('pickReplacementBot'), isTrue);
      expect(templateSrc.contains("reason === 'voluntary_leave'"), isTrue);
      expect(templateSrc.contains("type == 'player_replaced'"), isTrue);

      final importerSrc = File(
        'tool/import_game_package.mjs',
      ).readAsStringSync();
      expect(importerSrc.contains("wire('handleVoluntaryLeave'"), isTrue);

      final integrationSrc = File(
        'tool/game_import/room_integration.mjs',
      ).readAsStringSync();
      expect(integrationSrc.contains("'handleVoluntaryLeave'"), isTrue);
    });
  });

  group('ميزة الانتقال إلى لعبة أخرى (نموذج، مستودع، ترجمات، وواجهات)', () {
    test('ترجمات اللغات الأربع كاملة وتحافظ على المتغيرات', () {
      const keys = <String>[
        'الانتقال إلى لعبة أخرى',
        'اختيار اللعبة المراد الانتقال إليها',
        'لا توجد ألعاب أخرى متاحة حالياً.',
        'هل تريد الانتقال إلى {game}؟',
        'هل تريد الانتقال مع {name} إلى {game}؟',
        'جارٍ الانتقال إلى {game}...',
        'طلب انتقال جماعي',
        'تعذر إتمام الانتقال إلى الغرفة الجديدة.',
        '{name} ينتقل إلى {game} الآن.',
        'فتح الغرفة',
        'لاحقاً',
      ];
      final arabic = RegExp(r'[\u0600-\u06FF]');
      for (final key in keys) {
        for (final lang in ['en', 'fr', 'es']) {
          final translated = AppStrings.forLanguageCode(lang).text(key, {
            'game': 'Goalball',
            'name': 'Ali',
          });
          expect(translated.trim(), isNotEmpty);
          expect(arabic.hasMatch(translated), isFalse, reason: '$lang:$key');
          if (key.contains('{game}')) {
            expect(translated.contains('Goalball'), isTrue);
          }
          if (key.contains('{name}')) {
            expect(translated.contains('Ali'), isTrue);
          }
        }
      }
    });

    test('InMemoryRoomsRepository يتيح الدخول التلقائي عبر moveOffer ويمنع المتطفل والمحظور', () async {
      final repo = InMemoryRoomsRepository();
      final peer = _testUser('u2', 'خالد');
      final bannedPeer = _testUser('u3', 'عمر');

      final source = _testRoom(
        id: 'room-src',
        type: RoomTableType.voiceTable,
        privacy: RoomPrivacy.private,
        members: [
          _testMember('u1', 'أيمن', role: RoomMemberRole.owner),
          _testMember('u2', 'خالد'),
        ],
      );
      await repo.create(source);

      final target = _testRoom(
        id: 'room-dst',
        type: RoomTableType.goalball,
        privacy: RoomPrivacy.private,
        members: [_testMember('u1', 'أيمن', role: RoomMemberRole.owner)],
      ).copyWith(moveSourceRoomId: 'room-src');
      await repo.create(target);

      // الدخول العادي لغرفة خاصة يطلب استئذاناً ولا يسمح بالتسلل.
      final regularJoin = await repo.join(roomId: 'room-dst', user: peer);
      expect(regularJoin, RoomJoinResult.knockRequired);

      // الدخول عبر عرض الانتقال يدخل العضو تلقائياً مباشرة.
      final emitted = <List<RoomMoveOffer>>[];
      final sub = repo.watchMoveOffers('room-src').listen(emitted.add);
      await repo.publishMoveOffer(
        sourceRoomId: 'room-src',
        offer: RoomMoveOffer(
          id: 'offer-1',
          initiatorId: 'u1',
          initiatorName: 'أيمن',
          targetRoomId: 'room-dst',
          targetRoomName: 'كرة الهدف',
          targetRoomType: RoomTableType.goalball,
          createdAt: DateTime.now().toUtc(),
          expiresAt: DateTime.now().toUtc().add(const Duration(minutes: 3)),
        ),
      );
      await Future<void>.delayed(Duration.zero);
      expect(emitted.last, hasLength(1));
      expect(emitted.last.first.targetRoomId, 'room-dst');

      final moveJoin = await repo.joinViaMoveOffer(
        sourceRoomId: 'room-src',
        targetRoomId: 'room-dst',
        user: peer,
      );
      expect(moveJoin, RoomJoinResult.joined);

      // الحظر يبقى سارياً حتى عبر عرض الانتقال.
      final sourceWithBanned = source.copyWith(
        members: [
          ...source.members,
          _testMember('u3', 'عمر'),
        ],
      );
      await repo.joinViaMoveOffer(
        sourceRoomId: 'room-src',
        targetRoomId: 'room-dst',
        user: bannedPeer,
      );
      await repo.banMember(roomId: 'room-dst', memberId: 'u3');
      final rejoinBanned = await repo.joinViaMoveOffer(
        sourceRoomId: sourceWithBanned.id,
        targetRoomId: 'room-dst',
        user: bannedPeer,
      );
      expect(rejoinBanned, RoomJoinResult.banned);
      await sub.cancel();
    });

    Future<GoRouter> pumpRoom(
      WidgetTester tester, {
      required InMemoryRoomsRepository repo,
      required AppUser currentUser,
      required String roomId,
    }) async {
      final router = GoRouter(
        initialLocation: '/rooms/$roomId',
        routes: [
          GoRoute(
            path: '/rooms/:roomId',
            builder: (_, state) => RoomDetailScreen(
              roomId: state.pathParameters['roomId']!,
            ),
          ),
        ],
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            audioFeedbackProvider.overrideWithValue(_TestAudioFeedbackService()),
            gameAnnouncerProvider.overrideWithValue(_TestGameAnnouncer()),
            roomsRepositoryProvider.overrideWithValue(repo),
            voiceRoomControllerProvider.overrideWith(_TestVoiceController.new),
            applicationPresenceControllerProvider.overrideWith(
              _TestPresenceController.new,
            ),
            serverLatencyProvider.overrideWith(_TestLatencyMonitor.new),
            authControllerProvider.overrideWith(
              () => _TestAuthController(currentUser),
            ),
            settingsControllerProvider.overrideWith(
              () => _TestSettingsController(
                const AppSettings.defaults().copyWith(
                  language: AppLanguage.arabic,
                  autoEnableMicrophone: false,
                ),
              ),
            ),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            locale: const Locale('ar'),
            supportedLocales: const [
              Locale('ar'),
              Locale('en'),
              Locale('fr'),
              Locale('es'),
            ],
            localizationsDelegates: const [
              GamePlanetMaterialLocalizationsDelegate(),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: GamePlanetTheme.light,
          ),
        ),
      );
      return router;
    }

    testWidgets('العضو العادي يرى الانتقال قبل المغادرة ويستبعد الغرفة الحالية في كل الغرف', (
      tester,
    ) async {
      final repo = InMemoryRoomsRepository();
      final memberUser = _testUser('u2', 'سارة');
      final now = DateTime.now().toUtc();
      await repo.create(
        _testRoom(
          id: 'r-chat',
          type: RoomTableType.voiceTable,
          members: [
            _testMember('u1', 'أيمن', role: RoomMemberRole.owner, joinedAt: now),
            _testMember('u2', 'سارة', joinedAt: now),
          ],
        ),
      );
      final router = await pumpRoom(
        tester,
        repo: repo,
        currentUser: memberUser,
        roomId: 'r-chat',
      );
      addTearDown(router.dispose);
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('إجراءات الغرفة'));
      await tester.pumpAndSettle();

      final moveFinder = find.text('الانتقال إلى لعبة أخرى');
      final leaveFinder = find.text('مغادرة الغرفة');
      expect(moveFinder, findsOneWidget);
      expect(leaveFinder, findsOneWidget);
      // يظهر مباشرة قبل «مغادرة الغرفة»
      expect(
        tester.getTopLeft(moveFinder).dy < tester.getTopLeft(leaveFinder).dy,
        isTrue,
      );

      await tester.tap(moveFinder);
      await tester.pumpAndSettle();

      expect(find.text('اختيار اللعبة المراد الانتقال إليها'), findsOneWidget);
      // يستبعد الغرفة الحالية (غرفة الدردشة) ويعرض باقي الألعاب
      final sheetScope = find.byType(BottomSheet);
      expect(
        find.descendant(of: sheetScope, matching: find.text('غرفة الدردشة')),
        findsNothing,
      );
      expect(
        find.descendant(of: sheetScope, matching: find.text('كرة الهدف')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: sheetScope, matching: find.text('حجر ورقة مقص')),
        findsOneWidget,
      );

      // تأكيد الانتقال بنعم
      await tester.tap(find.text('كرة الهدف'));
      await tester.pumpAndSettle();
      expect(find.text('هل تريد الانتقال إلى كرة الهدف؟'), findsOneWidget);
      await tester.tap(find.text('نعم'));
      await tester.pumpAndSettle();

      // أنشأ الغرفة الجديدة ونشر العرض للأعضاء وبثّه
      final allRooms = await repo.watchRooms().first;
      final created = allRooms.where((r) => r.type == RoomTableType.goalball).firstOrNull;
      expect(created, isNotNull);
      expect(created!.moveSourceRoomId, 'r-chat');
      expect(created.ownerId, 'u2');
      final offers = await repo.watchMoveOffers('r-chat').first;
      expect(offers, isNotEmpty);
      expect(offers.first.targetRoomId, created.id);

      await _drainPresenceRetries(tester);
    });

    testWidgets('تظهر النافذة التلقائية للمتلقي ويدخل تلقائياً عند الضغط على نعم', (
      tester,
    ) async {
      final repo = InMemoryRoomsRepository();
      final recipient = _testUser('u2', 'سارة');
      final now = DateTime.now().toUtc();
      await repo.create(
        _testRoom(
          id: 'r-99',
          type: RoomTableType.ninetyNine,
          members: [
            _testMember('u1', 'أيمن', role: RoomMemberRole.owner, joinedAt: now),
            _testMember('u2', 'سارة', joinedAt: now),
          ],
        ),
      );
      await repo.create(
        _testRoom(
          id: 'r-target-private',
          type: RoomTableType.goalball,
          privacy: RoomPrivacy.private,
          members: [
            _testMember('u1', 'أيمن', role: RoomMemberRole.owner, joinedAt: now),
          ],
        ).copyWith(moveSourceRoomId: 'r-99'),
      );

      final router = await pumpRoom(
        tester,
        repo: repo,
        currentUser: recipient,
        roomId: 'r-99',
      );
      addTearDown(router.dispose);
      await tester.pumpAndSettle();

      // في غرفة 99 أيضاً يوجد الزر
      await tester.tap(find.byTooltip('إجراءات الغرفة'));
      await tester.pumpAndSettle();
      expect(find.text('الانتقال إلى لعبة أخرى'), findsOneWidget);
      await tester.tap(find.byTooltip('إغلاق'));
      await tester.pumpAndSettle();

      // وصول طلب انتقال من أيمن يفتح النافذة تلقائياً في المقدمة
      await repo.publishMoveOffer(
        sourceRoomId: 'r-99',
        offer: RoomMoveOffer(
          id: 'offer-auto-1',
          initiatorId: 'u1',
          initiatorName: 'أيمن',
          targetRoomId: 'r-target-private',
          targetRoomName: 'كرة الهدف',
          targetRoomType: RoomTableType.goalball,
          createdAt: now.add(const Duration(seconds: 2)),
          expiresAt: now.add(const Duration(minutes: 3)),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('هل تريد الانتقال مع أيمن إلى كرة الهدف؟'),
        findsOneWidget,
      );
      await tester.tap(find.text('لا'));
      await tester.pumpAndSettle();

      final stillOld = await repo.getRoom('r-99');
      expect(stillOld?.isMember('u2'), isTrue);

      // طلب ثانٍ يضغط عليه المتلقي "نعم" -> يدخل الغرفة الجديدة الخاصة تلقائياً ويغادر القديمة
      await repo.publishMoveOffer(
        sourceRoomId: 'r-99',
        offer: RoomMoveOffer(
          id: 'offer-auto-2',
          initiatorId: 'u1',
          initiatorName: 'أيمن',
          targetRoomId: 'r-target-private',
          targetRoomName: 'كرة الهدف',
          targetRoomType: RoomTableType.goalball,
          createdAt: now.add(const Duration(seconds: 5)),
          expiresAt: now.add(const Duration(minutes: 3)),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('هل تريد الانتقال مع أيمن إلى كرة الهدف؟'),
        findsOneWidget,
      );
      await tester.tap(find.text('نعم'));
      await tester.pumpAndSettle();

      final joinedTarget = await repo.getRoom('r-target-private');
      expect(joinedTarget?.isMember('u2'), isTrue);
      final oldAfterLeave = await repo.getRoom('r-99');
      expect(oldAfterLeave?.isMember('u2') ?? false, isFalse);

      await _drainPresenceRetries(tester);
    });

    test('Goalball يظهر الانتقال إلى لعبة أخرى بدون استيراد ألعاب مستوردة', () {
      final goalballSheet = File(
        'lib/src/features/rooms/presentation/room_detail/room_detail_goalball.dart',
      ).readAsStringSync();
      expect(goalballSheet.contains('_buildMoveToAnotherGameTile('), isTrue);
      final ninetyNineSheet = File(
        'lib/src/features/rooms/presentation/room_detail/room_detail_ninety_nine.dart',
      ).readAsStringSync();
      expect(ninetyNineSheet.contains('_buildMoveToAnotherGameTile('), isTrue);
      final dialogsSheet = File(
        'lib/src/features/rooms/presentation/room_detail/room_detail_dialogs.dart',
      ).readAsStringSync();
      expect(dialogsSheet.contains('_buildMoveToAnotherGameTile('), isTrue);
    });

    // ── الإشعار: العرض يصل إلى من ليس في شاشة الغرفة ─────────────────────
    //
    // **ولماذا فحص نصّي لا اختبار واجهة؟** لأن هذا السلك يعبر ثلاث طبقات لا
    // تجتمع في اختبار واحد: متحكّم الغرف (يُطلق)، والـWorker (يقرأ ويوزّع)،
    // والتطبيق (يُعلم). وتفكّكه لا يُنتج خطأً بل صمتاً: عرضٌ يُنشر ولا يصل.
    group('إشعار عرض الانتقال', () {
      test('نشر العرض يُطلق إشعاراً بمفاتيح صحيحة', () {
        final controller = File(
          'lib/src/features/rooms/application/rooms_controller.dart',
        ).readAsStringSync();
        expect(controller.contains("type: 'roomMoveOffer'"), isTrue,
            reason: 'العرض يُنشر بلا إشعار ⇒ لا يصل إلا لمن شاشته مفتوحة');
        expect(controller.contains('parentId: sourceRoomId'), isTrue,
            reason: 'الـWorker يقرأ العرض من rooms/{parentId}/moveOffers');
        expect(controller.contains('documentId: offer.id'), isTrue,
            reason: 'الـWorker يحتاج معرّف العرض ليقرأ وثيقته');
      });

      test('الـWorker يعرف النوع ويقرأ الوثيقة والأعضاء', () {
        final index = File('agora_token_worker/src/index.js').readAsStringSync();
        expect(index.contains("type === 'roomMoveOffer'"), isTrue);
        expect(
          index.contains('rooms/\${parentId}/moveOffers/\${documentId}'),
          isTrue,
          reason: 'بلا قراءة العرض لا يمكن التحقق من المبادر ولا من الانتهاء',
        );
        expect(index.contains('rooms/\${parentId}/members'), isTrue,
            reason: 'المستلمون هم أعضاء الغرفة المصدر');
        expect(index.contains('resolveRoomMoveOfferNotification'), isTrue);
        expect(
          File('agora_token_worker/src/room_move_notification.js').existsSync(),
          isTrue,
        );
      });

      test('التطبيق يعالج النوع ولا يقبل الانتقال من الإشعار نفسه', () {
        final app = File('lib/src/app/gameplanet_app.dart').readAsStringSync();
        expect(app.contains("data['type'] == 'roomMoveOffer'"), isTrue);
        expect(app.contains('_promptRoomMoveOffer('), isTrue);
        // **مسارات القبول واحد لا اثنان.** لو قبل الإشعار الانتقال لصار
        // للانضمام طريقان يُصانان معاً، وأحدهما سيُنسى عند أول تعديل.
        expect(
          app.contains('joinViaMoveOffer'),
          isFalse,
          reason: 'القبول يبقى في شاشة الغرفة وحدها',
        );
        expect(app.contains('AppRoutes.roomDetail(roomId)'), isTrue,
            reason: 'زرّ الإشعار يفتح الغرفة حيث نافذة العرض');
      });

      test('نصوص الإشعار مترجمة في اللغات الأربع', () {
        final arabic = RegExp(r'[\u0600-\u06FF]');
        for (final key in ['{name} ينتقل إلى {game} الآن.', 'فتح الغرفة', 'لاحقاً']) {
          for (final lang in ['en', 'fr', 'es']) {
            final translated = AppStrings.forLanguageCode(lang).text(key, {
              'name': 'Ali',
              'game': 'Goalball',
            });
            expect(translated.trim(), isNotEmpty, reason: '$lang:$key');
            expect(arabic.hasMatch(translated), isFalse, reason: '$lang:$key');
          }
        }
      });
    });
  });
}
