import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:gameplanet/src/core/network/server_latency_monitor.dart';
import 'package:gameplanet/src/core/theme/gameplanet_theme.dart';
import 'package:gameplanet/src/core/voice/voice_storage_service.dart';
import 'package:gameplanet/src/features/auth/application/session_controller.dart';
import 'package:gameplanet/src/features/auth/data/user_profile_repository.dart';
import 'package:gameplanet/src/features/messages/presentation/direct_chat_screen.dart';
import 'package:gameplanet/src/features/messages/presentation/voice_message_card.dart';
import 'package:gameplanet/src/features/social/data/social_repository.dart';
import 'package:gameplanet/src/shared/models/app_session.dart';
import 'package:gameplanet/src/shared/models/app_user.dart';

class _FakeAuthController extends AuthController {
  _FakeAuthController(this._user);
  final AppUser _user;

  @override
  AppSession build() => AppSession(status: SessionStatus.authenticated, user: _user);
}

class _FakeServerLatencyMonitor extends ServerLatencyMonitor {
  @override
  ServerLatencyState build() => const ServerLatencyState(
    isOnline: true,
    isChecking: false,
    latencyMs: 20,
  );
}

AppUser _makeUser(String id, String name) => AppUser(
  id: id,
  email: '$id@example.com',
  displayName: name,
  handle: id,
  gender: Gender.preferNotToSay,
  birthDate: DateTime(2000),
  bio: '',
  presence: Presence.online,
);

Future<void> _seedFriendship(
  InMemorySocialRepository repo,
  AppUser a,
  AppUser b,
) async {
  await repo.sendFriendRequest(requester: a, recipient: b);
  await repo.acceptFriendRequest(
    requestId: socialConversationId(a.id, b.id),
    recipientId: b.id,
  );
}

Widget _buildHistoryHarness({
  required AppUser me,
  required InMemoryUserProfileRepository profileRepo,
  required InMemorySocialRepository socialRepo,
  required String peerId,
}) {
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => DirectHistoryScreen(peerUserId: peerId),
      ),
    ],
  );
  return ProviderScope(
    overrides: [
      authControllerProvider.overrideWith(() => _FakeAuthController(me)),
      userProfileRepositoryProvider.overrideWithValue(profileRepo),
      socialRepositoryProvider.overrideWithValue(socialRepo),
      serverLatencyProvider.overrideWith(_FakeServerLatencyMonitor.new),
    ],
    child: MaterialApp.router(
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: GamePlanetTheme.dark,
      routerConfig: router,
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDocDir;
  String? lastClipboardText;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tempDocDir = Directory.systemTemp.createTempSync('gp_voice_hist_test_');
    VoiceStorageService.debugVoiceDirectoryOverride = tempDocDir;
    lastClipboardText = null;

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            final args = call.arguments as Map?;
            lastClipboardText = args?['text'] as String?;
            return null;
          }
          if (call.method == 'Clipboard.getData') {
            return <String, dynamic>{'text': lastClipboardText ?? ''};
          }
          return null;
        });
  });

  tearDown(() async {
    VoiceStorageService.debugDownloadToDeviceHandler = null;
    VoiceStorageService.debugVoiceDirectoryOverride = null;
    if (tempDocDir.existsSync()) {
      tempDocDir.deleteSync(recursive: true);
    }
  });

  group('DirectHistoryScreen التحديد المتعدد وخيارات الحذف والتنزيل والنسخ', () {
    testWidgets('لا يظهر زر حذف الكل في الأسفل قبل التحديد في التبويبين', (
      tester,
    ) async {
      final me = _makeUser('u1', 'أنا');
      final peer = _makeUser('u2', 'خالد');
      final profileRepo = InMemoryUserProfileRepository();
      await profileRepo.save(me);
      await profileRepo.save(peer);
      final socialRepo = InMemorySocialRepository();
      await _seedFriendship(socialRepo, me, peer);
      await socialRepo.sendVoiceMessage(
        sender: me,
        recipient: peer,
        audioBytes: [1, 2, 3],
        durationMs: 2000,
      );
      await socialRepo.sendDirectMessage(
        sender: me,
        recipient: peer,
        body: 'رسالة كتابية',
      );

      await tester.pumpWidget(
        _buildHistoryHarness(
          me: me,
          profileRepo: profileRepo,
          socialRepo: socialRepo,
          peerId: peer.id,
        ),
      );
      await tester.pumpAndSettle();

      // Voice tab: no fixed bottom button before long press.
      expect(find.text('حذف كل الرسائل الصوتية'), findsNothing);
      expect(find.text('حذف الرسالة من عند الطرفين'), findsNothing);
      expect(find.text('حذف الرسالة من عندي'), findsNothing);
      expect(find.text('تنزيل الرسالة إلى الهاتف'), findsNothing);

      // Switch to Text tab: no fixed bottom button either.
      await tester.tap(find.text('الرسائل الكتابية'));
      await tester.pumpAndSettle();
      expect(find.text('حذف كل الرسائل الكتابية'), findsNothing);
      expect(find.text('نسخ الرسالة إلى الحافظة'), findsNothing);
    });

    testWidgets(
      'الصوتية: رسالة لي تظهر 3 خيارات، رسالة الآخر تظهر خيارين، وتحديد الكل يظهر خياراً واحداً',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final me = _makeUser('u1', 'أنا');
        final peer = _makeUser('u2', 'خالد');
        final profileRepo = InMemoryUserProfileRepository();
        await profileRepo.save(me);
        await profileRepo.save(peer);
        final socialRepo = InMemorySocialRepository();
        await _seedFriendship(socialRepo, me, peer);

        await socialRepo.sendVoiceMessage(
          sender: me,
          recipient: peer,
          audioBytes: [1, 2, 3],
          durationMs: 2000,
        );
        await socialRepo.sendVoiceMessage(
          sender: me,
          recipient: peer,
          audioBytes: [4, 5, 6],
          durationMs: 2500,
        );
        await socialRepo.sendVoiceMessage(
          sender: peer,
          recipient: me,
          audioBytes: [7, 8, 9],
          durationMs: 3000,
        );

        final convId = socialConversationId(me.id, peer.id);
        final allVoice = await socialRepo.watchMessages(convId).first;
        for (final msg in allVoice) {
          await VoiceStorageService.saveLocalVoiceBytes(msg.id, [1, 2, 3, 4]);
        }

        final downloadedNames = <String>[];
        VoiceStorageService.debugDownloadToDeviceHandler = ({
          required sourcePath,
          required fileName,
        }) async {
          downloadedNames.add(fileName);
          return '/Downloads/GamePlanet/$fileName';
        };

        await tester.pumpWidget(
          _buildHistoryHarness(
            me: me,
            profileRepo: profileRepo,
            socialRepo: socialRepo,
            peerId: peer.id,
          ),
        );
        await tester.pumpAndSettle();

        // Default order is newestFirst: index 0 is peer's voice, index 1 & 2 are mine.
        final cards = find.byType(VoiceMessageCard);
        expect(cards, findsNWidgets(3));

        // 1) Long press on my voice message (index 1) => 3 options.
        await tester.longPress(cards.at(1));
        await tester.pumpAndSettle();
        expect(find.text('حذف الرسالة من عند الطرفين'), findsOneWidget);
        expect(find.text('حذف الرسالة من عندي'), findsOneWidget);
        expect(find.text('تنزيل الرسالة إلى الهاتف'), findsOneWidget);
        expect(find.text('حذف كل الرسائل الصوتية'), findsNothing);

        // Tap download button => downloads selected voice to device.
        await tester.tap(find.text('تنزيل الرسالة إلى الهاتف'));
        await tester.pumpAndSettle();
        expect(downloadedNames, hasLength(1));

        // 2) Long press on peer's voice message (index 0) => ONLY 2 options.
        await tester.longPress(cards.at(0));
        await tester.pumpAndSettle();
        expect(find.text('حذف الرسالة من عند الطرفين'), findsNothing);
        expect(find.text('حذف الرسالة من عندي'), findsOneWidget);
        expect(find.text('تنزيل الرسالة إلى الهاتف'), findsOneWidget);

        // Tap 2 more cards to select ALL 3 voice messages => ONLY 1 option.
        await tester.ensureVisible(cards.at(1));
        await tester.tap(cards.at(1));
        await tester.pumpAndSettle();
        // 2 selected (mixed peer + mine) => still 2 options.
        expect(find.text('حذف الرسالة من عند الطرفين'), findsNothing);
        expect(find.text('حذف الرسالة من عندي'), findsOneWidget);
        expect(find.text('تنزيل الرسالة إلى الهاتف'), findsOneWidget);

        await tester.ensureVisible(cards.at(2));
        await tester.tap(cards.at(2));
        await tester.pumpAndSettle();
        // All 3 selected => ONLY 1 option ("حذف كل الرسائل الصوتية").
        expect(find.text('حذف كل الرسائل الصوتية'), findsOneWidget);
        expect(find.text('حذف الرسالة من عند الطرفين'), findsNothing);
        expect(find.text('حذف الرسالة من عندي'), findsNothing);
        expect(find.text('تنزيل الرسالة إلى الهاتف'), findsNothing);

        // Deselect back to just my 2 messages (deselect peer index 0).
        await tester.tap(cards.at(0));
        await tester.pumpAndSettle();
        expect(find.text('حذف الرسالة من عند الطرفين'), findsOneWidget);
        expect(find.text('حذف الرسالة من عندي'), findsOneWidget);
        expect(find.text('تنزيل الرسالة إلى الهاتف'), findsOneWidget);

        // Delete both selected own voice messages "from both sides".
        await tester.tap(find.text('حذف الرسالة من عند الطرفين'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('نعم'));
        await tester.pumpAndSettle();

        // Only peer's 1 voice message remains.
        expect(find.byType(VoiceMessageCard), findsOneWidget);

        // Long-press the single remaining peer message => still shows the 2 options
        // so Download & Delete-for-me stay available when tab has only 1 message.
        await tester.longPress(find.byType(VoiceMessageCard).first);
        await tester.pumpAndSettle();
        expect(find.text('حذف الرسالة من عندي'), findsOneWidget);
        expect(find.text('تنزيل الرسالة إلى الهاتف'), findsOneWidget);
        expect(find.text('حذف كل الرسائل الصوتية'), findsNothing);
      },
    );

    testWidgets(
      'الكتابية: نسخ للحافظة، 3 خيارات لرسائلي (1 أو متعددة)، خياران للآخر، و1 للجميع',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final me = _makeUser('u1', 'أنا');
        final peer = _makeUser('u2', 'سعد');
        final profileRepo = InMemoryUserProfileRepository();
        await profileRepo.save(me);
        await profileRepo.save(peer);
        final socialRepo = InMemorySocialRepository();
        await _seedFriendship(socialRepo, me, peer);

        await socialRepo.sendDirectMessage(sender: me, recipient: peer, body: 'أولى');
        await socialRepo.sendDirectMessage(sender: me, recipient: peer, body: 'ثانية');
        await socialRepo.sendDirectMessage(sender: me, recipient: peer, body: 'ثالثة');
        await socialRepo.sendDirectMessage(sender: peer, recipient: me, body: 'من سعد');

        await tester.pumpWidget(
          _buildHistoryHarness(
            me: me,
            profileRepo: profileRepo,
            socialRepo: socialRepo,
            peerId: peer.id,
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('الرسائل الكتابية'));
        await tester.pumpAndSettle();

        // Order (newestFirst): من سعد, ثالثة, ثانية, أولى.
        expect(find.text('حذف كل الرسائل الكتابية'), findsNothing);

        // Long-press my message 'ثالثة' => 3 options.
        await tester.longPress(find.text('ثالثة'));
        await tester.pumpAndSettle();
        expect(find.text('حذف الرسالة من عند الطرفين'), findsOneWidget);
        expect(find.text('حذف الرسالة من عندي'), findsOneWidget);
        expect(find.text('نسخ الرسالة إلى الحافظة'), findsOneWidget);

        // Select 2 more of my messages ('ثانية' and 'أولى') => 3 selected mine out of 4 => still 3 options.
        await tester.ensureVisible(find.text('ثانية'));
        await tester.tap(find.text('ثانية'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('أولى'));
        await tester.tap(find.text('أولى'));
        await tester.pumpAndSettle();
        expect(find.text('حذف الرسالة من عند الطرفين'), findsOneWidget);
        expect(find.text('حذف الرسالة من عندي'), findsOneWidget);
        expect(find.text('نسخ الرسالة إلى الحافظة'), findsOneWidget);

        // Copy all 3 selected texts to clipboard.
        await tester.tap(find.text('نسخ الرسالة إلى الحافظة'));
        await tester.pumpAndSettle();
        expect(lastClipboardText, 'ثالثة\nثانية\nأولى');
        // Selection clears after copy.
        expect(find.text('نسخ الرسالة إلى الحافظة'), findsNothing);

        // Long-press peer message 'من سعد' => 2 options only.
        await tester.longPress(find.text('من سعد'));
        await tester.pumpAndSettle();
        expect(find.text('حذف الرسالة من عند الطرفين'), findsNothing);
        expect(find.text('حذف الرسالة من عندي'), findsOneWidget);
        expect(find.text('نسخ الرسالة إلى الحافظة'), findsOneWidget);

        // Delete peer message "من عندي" => hidden for me, intact for peer.
        await tester.tap(find.text('حذف الرسالة من عندي'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('نعم'));
        await tester.pumpAndSettle();
        expect(find.text('من سعد'), findsNothing);
        final convId = socialConversationId(me.id, peer.id);
        final rawMessages = await socialRepo.watchMessages(convId).first;
        final peerVisible = rawMessages.where((m) => !m.isDeletedFor(peer.id)).toList();
        expect(peerVisible.any((m) => m.body == 'من سعد'), isTrue);

        // Remaining 3 messages: select all 3 via 'تحديد الكل' after selecting 1 => 1 option ('حذف كل الرسائل الكتابية').
        await tester.longPress(find.text('ثالثة'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('تحديد الكل'));
        await tester.pumpAndSettle();
        expect(find.text('حذف كل الرسائل الكتابية'), findsOneWidget);
        expect(find.text('حذف الرسالة من عند الطرفين'), findsNothing);
        expect(find.text('حذف الرسالة من عندي'), findsNothing);
        expect(find.text('نسخ الرسالة إلى الحافظة'), findsNothing);
      },
    );
  });

  group('DirectConversation و InMemorySocialRepository: حذف من عندي ومن الطرفين', () {
    test('حذف آخر رسالة من عندي يخفيها في صندوقي حتى بعد markConversationRead ويظهر الجديدة عند وصولها', () async {
      final me = _makeUser('u1', 'أنا');
      final peer = _makeUser('u2', 'عمر');
      final repo = InMemorySocialRepository();
      await _seedFriendship(repo, me, peer);

      await repo.sendDirectMessage(sender: peer, recipient: me, body: 'أهلاً');
      final convId = socialConversationId(me.id, peer.id);
      final firstMsgId = (await repo.watchMessages(convId).first).single.id;

      await repo.deleteMessagesForMe(
        conversationId: convId,
        userId: me.id,
        otherUserId: peer.id,
        messageIds: [firstMsgId],
      );

      // Hidden for me even after peer opens chat (markConversationRead updates updatedAt).
      await repo.markConversationRead(conversationId: convId, userId: peer.id);
      expect(await repo.watchConversations(me.id).first, isEmpty);

      // Still visible to peer.
      final peerConvs = await repo.watchConversations(peer.id).first;
      expect(peerConvs, hasLength(1));
      expect(peerConvs.single.lastMessage, 'أهلاً');

      // Peer sends a new message => reappears for me with ONLY the new message.
      await repo.sendDirectMessage(sender: peer, recipient: me, body: 'رسالة جديدة');
      final myConvsAfter = await repo.watchConversations(me.id).first;
      expect(myConvsAfter, hasLength(1));
      expect(myConvsAfter.single.lastMessage, 'رسالة جديدة');
      expect(myConvsAfter.single.previewLines.map((e) => e.body).toList(), ['رسالة جديدة']);

      // When peer ALSO deletes the original message 'أهلاً' for me, it is physically removed.
      await repo.deleteMessagesForMe(
        conversationId: convId,
        userId: peer.id,
        otherUserId: me.id,
        messageIds: [firstMsgId],
      );
      final remaining = await repo.watchMessages(convId).first;
      expect(remaining.map((m) => m.body).toList(), ['رسالة جديدة']);
    });
  });
}
