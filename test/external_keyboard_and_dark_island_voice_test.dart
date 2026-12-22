import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/features/games/imported/dark-island/dark_island_voice_pack.dart';

void main() {
  group('DarkIslandVoicePack', () {
    test('builds localized asset paths with di_voice_ prefix', () {
      for (final lang in ['ar', 'en', 'fr', 'es']) {
        final paths = DarkIslandVoicePack.assetPathsFor(lang, const [
          'plane_welcome_guardian',
          'region_west',
          'num_12',
          'unit_meters',
        ]);
        expect(paths, [
          'assets/audio/games/dark-island/voices/$lang/di_voice_plane_welcome_guardian.mp3',
          'assets/audio/games/dark-island/voices/$lang/di_voice_region_west.mp3',
          'assets/audio/games/dark-island/voices/$lang/di_voice_num_12.mp3',
          'assets/audio/games/dark-island/voices/$lang/di_voice_unit_meters.mp3',
        ]);
      }
      expect(DarkIslandVoicePack.normalizeLanguage('en_US'), 'en');
      expect(DarkIslandVoicePack.normalizeLanguage('fr-CA'), 'fr');
      expect(DarkIslandVoicePack.normalizeLanguage('es_ES'), 'es');
      expect(DarkIslandVoicePack.normalizeLanguage(null), 'ar');
    });

    test('maps combat, proximity, error, and radar events without usernames', () {
      expect(
        DarkIslandVoicePack.cuesForEvent(
          eventName: 'runner_attack_launched',
          data: {'attackerId': 'u1'},
          currentUserId: 'u1',
          currentRole: 'runner',
        ),
        ['runner_attack_hit_self'],
      );
      expect(
        DarkIslandVoicePack.cuesForEvent(
          eventName: 'guardian_attack_launched',
          data: {'targetId': 'u2', 'guardianId': 'g1'},
          currentUserId: 'g1',
          currentRole: 'guardian',
        ),
        ['guardian_attack_hit_other'],
      );
      expect(
        DarkIslandVoicePack.cuesForEvent(
          eventName: 'guardian_attack_launched',
          data: {'runnerId': 'u2', 'guardianId': 'g1'},
          currentUserId: 'u2',
          currentRole: 'runner',
        ),
        ['guardian_attack_hit_self'],
      );
      expect(
        DarkIslandVoicePack.cuesForEvent(
          eventName: 'started',
          data: {'guardianId': 'g1'},
          currentUserId: 'spec1',
          currentRole: 'spectator',
        ),
        isNull,
      );
      expect(
        DarkIslandVoicePack.cuesForEvent(
          eventName: 'attack_available',
          data: const {},
          currentUserId: 'spec1',
          currentRole: 'spectator',
        ),
        isNull,
      );
      expect(
        DarkIslandVoicePack.cuesForEvent(
          eventName: 'attack_available',
          data: const {},
          currentUserId: 'u1',
          currentRole: 'runner',
        ),
        ['attack_available'],
      );
      expect(
        DarkIslandVoicePack.cuesForEvent(
          eventName: 'guardian_damaged',
          data: {'remaining': 2},
          currentUserId: 'u1',
          currentRole: 'runner',
        ),
        ['num_2', 'unit_strikes_left_guardian'],
      );
      expect(
        DarkIslandVoicePack.cuesForEvent(
          eventName: 'runner_struck',
          data: {'runnerId': 'u1', 'strike': 2},
          currentUserId: 'u1',
          currentRole: 'runner',
        ),
        ['unit_strike_num_prefix', 'num_2', 'runner_struck_self_next'],
      );
      expect(
        DarkIslandVoicePack.cuesForEvent(
          eventName: 'guardian_proximity',
          data: {'kind': 'approach', 'band': 5},
          currentUserId: 'u1',
          currentRole: 'runner',
        ),
        ['prox_approach_5'],
      );
      expect(
        DarkIslandVoicePack.cuesForEvent(
          eventName: 'runner_struck_by_guardian',
          data: {'runnerId': 'u1', 'remainingHealth': 2},
          currentUserId: 'u1',
          currentRole: 'runner',
        ),
        ['guardian_attack_hit_self', 'num_2', 'unit_strikes_left_self'],
      );
      expect(
        DarkIslandVoicePack.cuesForEvent(
          eventName: 'runners_query_result',
          data: {
            'runners': [
              {'userId': 'secretName', 'region': 'west', 'distance': 15},
            ],
          },
          currentUserId: 'g1',
          currentRole: 'guardian',
        ),
        ['unit_radar_runner_in', 'region_west', 'num_15', 'unit_meters'],
      );
      expect(
        DarkIslandVoicePack.cuesForEvent(
          eventName: 'effect_time_result',
          data: {'remainingMs': 65000},
          currentUserId: 'u1',
          currentRole: 'runner',
        ),
        ['num_1', 'unit_minutes_left', 'num_5', 'unit_seconds_left'],
      );
      expect(
        DarkIslandVoicePack.cuesForStaticKey(
          'الحارسة في منطقة أخرى — انتقل إلى منطقتها أولًا ثم اهجم',
        ),
        ['err_wrong_region'],
      );
      expect(
        DarkIslandVoicePack.cuesForStaticKey('مبروك الفوز'),
        ['result_win'],
      );
    });

    test('maps mode hints and full status summaries cleanly', () {
      expect(
        DarkIslandVoicePack.cuesForModeHint(
          mode: 'defense',
          role: 'runner',
          phase: 1,
          runnerCount: 2,
        ),
        ['hint_defense_full'],
      );
      expect(
        DarkIslandVoicePack.cuesForModeHint(
          mode: 'attack',
          role: 'runner',
          phase: 4,
          runnerCount: 2,
        ),
        ['hint_attack_stealth'],
      );
      expect(
        DarkIslandVoicePack.cuesForStatusSummary(
          phase: 2,
          mode: 'attack',
          region: 'center',
          distance: 25,
          direction: 'backward',
          guardianHealth: 3,
          runnerHealth: 2,
          speedActive: true,
          invisibilityActive: false,
          airdropNear: true,
        ),
        [
          'unit_phase_prefix',
          'num_2',
          'mode_attack',
          'region_center',
          'num_25',
          'unit_meters',
          'turn_backward',
          'num_3',
          'unit_strikes_left_guardian',
          'num_2',
          'unit_strikes_left_self',
          'status_effect_speed',
          'airdrop_near_hint',
        ],
      );
    });

    test('spectator audio and announcement isolation contracts hold', () {
      final panelSrc = File(
        'lib/src/features/games/imported/dark-island/game_panel.dart',
      ).readAsStringSync();
      final audioSrc = File(
        'lib/src/features/games/imported/dark-island/game_panel_audio.dart',
      ).readAsStringSync();

      expect(
        panelSrc,
        contains('!isSpectator && gameStatus == \'in_progress\''),
      );
      expect(panelSrc, contains("canRunnerAttack: !_isSpectator && _snapshot.role == 'runner'"));
      expect(
        panelSrc,
        contains("currentRole: _isSpectator ? 'spectator' : _snapshot.role"),
      );
      expect(panelSrc, contains('spectatorIds.contains(widget.currentUserId)'));
      expect(
        audioSrc,
        contains("canRunnerAttack ? 'island_card_whoosh.wav' : null"),
      );
    });
  });

  group('External keyboard wiring contract', () {
    test('Goalball, 99, RPS, and Clash expose keyboard shortcuts', () {
      final roomDetail = File(
        'lib/src/features/rooms/presentation/room_detail_screen.dart',
      ).readAsStringSync();
      final goalball = File(
        'lib/src/features/rooms/presentation/room_detail/room_detail_goalball.dart',
      ).readAsStringSync();
      final ninetyNine = File(
        'lib/src/features/rooms/presentation/room_detail/room_detail_ninety_nine.dart',
      ).readAsStringSync();
      final rps = File(
        'lib/src/features/games/imported/rock-paper-scissors/game_panel.dart',
      ).readAsStringSync();
      final clash = File(
        'lib/src/features/games/imported/clash-of-geniuses/game_panel.dart',
      ).readAsStringSync();

      expect(roomDetail, contains('_handleGoalballArrowKey'));
      expect(goalball, contains('_handleGoalballArrowKey'));
      expect(roomDetail, contains('LogicalKeyboardKey.digit1'));
      expect(roomDetail, contains('_playNinetyNineCardAtIndex'));
      expect(ninetyNine, contains('_playNinetyNineCardAtIndex'));
      expect(rps, contains('LogicalKeyboardKey.keyR'));
      expect(rps, contains('LogicalKeyboardKey.keyP'));
      expect(rps, contains('LogicalKeyboardKey.keyS'));
      expect(clash, contains('LogicalKeyboardKey.digit1'));
      expect(clash, contains('_wrapWithCogShortcuts'));
    });
  });
}
