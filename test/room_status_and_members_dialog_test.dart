import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/core/theme/gameplanet_theme.dart';
import 'package:gameplanet/src/features/rooms/data/firestore_rooms_repository.dart';
import 'package:gameplanet/src/features/rooms/presentation/rooms_screen.dart';
import 'package:gameplanet/src/shared/models/room.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Room model and repository game status', () {
    test('Room.fromData parses isGameActive correctly', () {
      final roomActive = Room.fromData(
        id: 'r1',
        data: {'isGameActive': true, 'name': 'غرفة أيمن', 'ownerId': 'u1'},
        members: const [],
      );
      expect(roomActive.isGameActive, isTrue);

      final roomWaiting = Room.fromData(
        id: 'r2',
        data: {'isGameActive': false, 'name': 'غرفة أيمن', 'ownerId': 'u1'},
        members: const [],
      );
      expect(roomWaiting.isGameActive, isFalse);
    });

    test('Room.toData and copyWith preserve isGameActive', () {
      final room = Room(
        id: 'r1',
        name: 'غرفة أيمن',
        ownerId: 'u1',
        ownerDisplayName: 'أيمن',
        topic: 'عام',
        privacy: RoomPrivacy.public,
        requiresKnock: false,
        members: const [],
        createdAt: DateTime.utc(2026, 9, 14),
        isGameActive: true,
      );
      expect(room.toData()['isGameActive'], isTrue);

      final updated = room.copyWith(isGameActive: false);
      expect(updated.isGameActive, isFalse);
      expect(updated.toData()['isGameActive'], isFalse);
    });

    test('InMemoryRoomsRepository.updateGameActive updates room state', () async {
      final repo = InMemoryRoomsRepository();
      final room = Room(
        id: 'r1',
        name: 'غرفة أيمن',
        ownerId: 'u1',
        ownerDisplayName: 'أيمن',
        topic: 'عام',
        privacy: RoomPrivacy.public,
        requiresKnock: false,
        members: const [],
        createdAt: DateTime.utc(2026, 9, 14),
        isGameActive: false,
      );
      await repo.create(room);

      final before = await repo.watchRoom('r1').first;
      expect(before?.isGameActive, isFalse);

      await repo.updateGameActive(roomId: 'r1', isGameActive: true);
      final after = await repo.watchRoom('r1').first;
      expect(after?.isGameActive, isTrue);
    });
  });

  group('Localization parity for game status and room privacy', () {
    final languages = ['ar', 'en', 'fr', 'es'];

    test('All status keys are translated and non-empty across all languages', () {
      for (final lang in languages) {
        final strings = AppStrings.forLanguageCode(lang);

        final inPlay = strings.text('قيد اللعب');
        final waiting = strings.text('قيد الانتظار');
        final publicLabel = strings.text('عامة');
        final passwordLabel = strings.text('خاصة بكلمة مرور');
        final knockLabel = strings.text('خاصة بالاستئذان');

        expect(inPlay.trim(), isNotEmpty);
        expect(waiting.trim(), isNotEmpty);
        expect(publicLabel.trim(), isNotEmpty);
        expect(passwordLabel.trim(), isNotEmpty);
        expect(knockLabel.trim(), isNotEmpty);

        if (lang != 'ar') {
          final arabic = RegExp(r'[\u0600-\u06FF]');
          expect(arabic.hasMatch(inPlay), isFalse, reason: 'inPlay in $lang contains Arabic');
          expect(arabic.hasMatch(waiting), isFalse, reason: 'waiting in $lang contains Arabic');
          expect(arabic.hasMatch(publicLabel), isFalse, reason: 'public in $lang contains Arabic');
          expect(arabic.hasMatch(passwordLabel), isFalse, reason: 'password in $lang contains Arabic');
          expect(arabic.hasMatch(knockLabel), isFalse, reason: 'knock in $lang contains Arabic');
        }
      }
    });

    test('Announcement template formats properly in all 4 languages', () {
      final expectations = {
        'ar': (String text) => text.contains('غرفة كرة الهدف أيمن عامة قيد اللعب'),
        'en': (String text) => text.contains('Goalball room Ayman Public In play'),
        'fr': (String text) => text.contains('Salon Goalball Ayman Public En cours de jeu'),
        'es': (String text) => text.contains('Sala de Goalball Ayman Pública En juego'),
      };

      for (final entry in expectations.entries) {
        final lang = entry.key;
        final strings = AppStrings.forLanguageCode(lang);
        final roomName = lang == 'ar' ? 'أيمن' : 'Ayman';
        final privacy = strings.text('عامة');
        final state = strings.text('قيد اللعب');

        final announcement = strings.text(
          'غرفة كرة الهدف {room} {privacy} {state}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.',
          {
            'room': roomName,
            'privacy': privacy,
            'state': state,
            'count': 2,
          },
        );

        expect(entry.value(announcement), isTrue, reason: 'Failed for $lang: $announcement');
        expect(announcement.contains('{'), isFalse, reason: 'Unreplaced placeholder in $lang: $announcement');
      }
    });
  });

  group('Room members dialog UI and accessibility', () {
    testWidgets('Displays room members list with role badges and close button', (tester) async {
      final owner = RoomMember(
        userId: 'u1',
        displayName: 'أيمن',
        handle: 'ayman',
        role: RoomMemberRole.owner,
        joinedAt: DateTime.utc(2026, 9, 14),
      );
      final member = RoomMember(
        userId: 'u2',
        displayName: 'سارة',
        handle: 'sara',
        role: RoomMemberRole.member,
        joinedAt: DateTime.utc(2026, 9, 14),
      );
      final listener = RoomMember(
        userId: 'u3',
        displayName: 'خالد',
        handle: 'khaled',
        role: RoomMemberRole.listener,
        isGameListener: true,
        joinedAt: DateTime.utc(2026, 9, 14),
      );

      final room = Room(
        id: 'r1',
        name: 'الأبطال',
        ownerId: 'u1',
        ownerDisplayName: 'أيمن',
        topic: 'عام',
        privacy: RoomPrivacy.public,
        requiresKnock: false,
        members: [owner, member, listener],
        createdAt: DateTime.utc(2026, 9, 14),
      );

      final repository = InMemoryRoomsRepository();
      await repository.create(room);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            roomsRepositoryProvider.overrideWithValue(repository),
          ],
          child: MaterialApp(
            theme: GamePlanetTheme.dark,
            debugShowCheckedModeBanner: false,
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    showDialog<void>(
                      context: context,
                      builder: (_) => RoomMembersDialog(room: room),
                    );
                  },
                  child: const Text('Open Dialog'),
                ),
              ),
            ),
          ),
        ),
      );

      // Open dialog
      await tester.tap(find.text('Open Dialog'));
      await tester.pumpAndSettle();

      // Check dialog header
      expect(find.text('أعضاء غرفة الأبطال'), findsOneWidget);
      expect(find.text('عدد الأعضاء: 3'), findsOneWidget);

      // Check member names
      expect(find.text('أيمن'), findsOneWidget);
      expect(find.text('سارة'), findsOneWidget);
      expect(find.text('خالد'), findsOneWidget);

      // Check roles
      expect(find.text('المالك'), findsOneWidget);
      expect(find.text('عضو'), findsOneWidget);
      expect(find.text('مستمع'), findsOneWidget);

      // Check close button and dismiss
      final closeButton = find.text('إغلاق');
      expect(closeButton, findsOneWidget);
      await tester.tap(closeButton);
      await tester.pumpAndSettle();

      // Dialog closed
      expect(find.text('أعضاء غرفة الأبطال'), findsNothing);
    });
  });
}
