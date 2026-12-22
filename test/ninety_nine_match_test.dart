import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/shared/models/ninety_nine_match.dart';

void main() {
  test('إعلان نتيجة 99 يذكر الهدف النهائي الذي اختاره المالك', () {
    const match = NinetyNineMatch(
      roomId: 'room-99',
      status: NinetyNineMatchStatus.running,
      teamMode: 'individual',
      startingPoints: 15,
      total: 42,
      round: 2,
      direction: 1,
      currentPlayerId: 'mohamed',
      currentPlayerName: 'محمد',
      participants: [],
      teams: [
        NinetyNineTeam(
          id: 'mohamed',
          name: 'محمد',
          memberIds: ['mohamed'],
          points: 4,
          eliminated: false,
        ),
        NinetyNineTeam(
          id: 'aymen',
          name: 'أيمن',
          memberIds: ['aymen'],
          points: 5,
          eliminated: false,
        ),
      ],
      yourHand: [],
      handCount: 0,
    );

    expect(
      match.scoreAnnouncement(finalScoreLabel: 'النتيجة النهائية'),
      'محمد 4, أيمن 5، النتيجة النهائية 15.',
    );
  });
}
