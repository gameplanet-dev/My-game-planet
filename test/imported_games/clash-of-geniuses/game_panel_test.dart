import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/features/games/imported/clash-of-geniuses/game_panel.dart';
import 'package:gameplanet/src/shared/models/room.dart';

void main() {
  testWidgets('GamePanel renders waiting status and title', (
    WidgetTester tester,
  ) async {
    final testRoom = Room(
      id: 'test_cog_room',
      name: 'غرفة صراع العباقرة',
      ownerId: 'owner_user',
      ownerDisplayName: 'المالك',
      topic: 'تحدي صراع العباقرة',
      privacy: RoomPrivacy.public,
      requiresKnock: false,
      type: RoomTableType.voiceTable,
      members: [
        RoomMember(
          userId: 'owner_user',
          displayName: 'المالك',
          handle: '@owner',
          role: RoomMemberRole.owner,
          joinedAt: DateTime(2026, 1, 1),
        ),
      ],
      createdAt: DateTime(2026, 1, 1),
    );

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: GamePanel(
              room: testRoom,
              currentUserId: 'owner_user',
              enableConnection: false,
            ),
          ),
        ),
      ),
    );

    await tester.pump();

    expect(find.text('صراع العباقرة'), findsNothing);
    expect(find.byIcon(Icons.psychology_outlined), findsNothing);
  });
}
