import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/features/games/imported/domino/domino_sounds.dart';

/// قواعد أصوات الدومينو المعتمدة من صاحب المشروع (2026-12-22):
/// صوت واحد لكل حدث، الفائز وحده يسمع الفوز، الخاسر المشارك يسمع الخسارة
/// في اللحظة نفسها، والمتفرج لا يسمع فوزًا ولا خسارة.
void main() {
  group('dominoRoundResultSound', () {
    test('الفائز المشارك يسمع صوت الفوز وحده', () {
      expect(
        dominoRoundResultSound(
          winnerId: 'me',
          currentUserId: 'me',
          isParticipant: true,
        ),
        dominoRoundWinSound,
      );
    });

    test('الخاسر المشارك يسمع صوت الخسارة', () {
      expect(
        dominoRoundResultSound(
          winnerId: 'other',
          currentUserId: 'me',
          isParticipant: true,
        ),
        dominoRoundLoseSound,
      );
    });

    test('المتفرج لا يسمع فوزًا ولا خسارة أيًا كان الفائز', () {
      for (final winner in <String>['me', 'other']) {
        expect(
          dominoRoundResultSound(
            winnerId: winner,
            currentUserId: 'me',
            isParticipant: false,
          ),
          isNull,
        );
      }
    });

    test('لا صوت عند تعادل أو غياب فائز', () {
      for (final winner in <Object?>[null, '', 42]) {
        expect(
          dominoRoundResultSound(
            winnerId: winner,
            currentUserId: 'me',
            isParticipant: true,
          ),
          isNull,
        );
      }
    });
  });

  group('أصول الأصوات الثمانية', () {
    test('كل أصل موجود في مسار أصوات الدومينو وغير فارغ', () {
      expect(dominoSoundAssets, hasLength(8));
      expect(dominoSoundAssets.toSet(), hasLength(8));
      for (final asset in dominoSoundAssets) {
        expect(asset, startsWith('assets/games/domino/sounds/'));
        final file = File(asset);
        expect(file.existsSync(), isTrue, reason: asset);
        expect(file.lengthSync(), greaterThan(10000), reason: asset);
      }
    });

    test('مسار الأصول مُعلن في pubspec', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, contains('- assets/games/domino/sounds/'));
    });

    test('إسناد CC-BY موثق في ملف التراخيص', () {
      final licenses = File(
        'docs/imported_games/domino/domino-sounds-licenses.md',
      ).readAsStringSync();
      expect(licenses, contains('FreqMan'));
      expect(licenses, contains('CC-BY 4.0'));
      for (final asset in dominoSoundAssets) {
        expect(licenses, contains(asset.split('/').last), reason: asset);
      }
    });
  });

  group('التسلسل', () {
    test('كنس الانسداد يسبق نتيجة الجولة بمدة كافية', () {
      expect(
        dominoBlockedSoundDuration,
        greaterThan(const Duration(seconds: 2)),
      );
    });

    test('مدة نتيجة الجولة تغطي الصوتين', () {
      expect(
        dominoRoundResultDuration(dominoRoundWinSound),
        greaterThan(const Duration(seconds: 2)),
      );
      expect(
        dominoRoundResultDuration(dominoRoundLoseSound),
        greaterThan(dominoRoundResultDuration(dominoRoundWinSound)),
      );
      expect(dominoRoundResultDuration(null), Duration.zero);
    });
  });

  group('ربط اللوحة بالأحداث', () {
    final panel = File('lib/src/features/games/imported/domino/game_panel.dart')
        .readAsStringSync();
    final code = panel
        .split('\n')
        .where((line) => !line.trimLeft().startsWith('//'))
        .join('\n');

    test('كل حدث مربوط بصوته المعتمد', () {
      for (final asset in <String>[
        'dominoRoundShuffleSound',
        'dominoPlaceSound',
        'dominoDrawSound',
        'dominoNoPlayableSound',
        'dominoTurnSound',
        'dominoRoundBlockedSound',
      ]) {
        expect(code, contains(asset), reason: asset);
      }
      expect(code, contains('dominoRoundResultSound('));
    });

    test('صوت الوضع لا يعود مبكرًا عن وضع اللاعب نفسه', () {
      final tilePlayed = code.substring(
        code.indexOf('void _onTilePlayed'),
        code.indexOf('void _onTurnChanged'),
      );
      expect(
        tilePlayed.indexOf('dominoPlaceSound'),
        lessThan(tilePlayed.indexOf('playerId == widget.currentUserId')),
      );
    });
  });
}
