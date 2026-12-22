import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/features/games/imported/dark-island/panel_rules.dart';

String _readSrcWithParts(String path) {
  final main = File(path).readAsStringSync();
  final dir = path.substring(0, path.lastIndexOf('/') + 1);
  final buf = StringBuffer(main);
  for (final m in RegExp("^part '([^']+)';", multiLine: true).allMatches(main)) {
    buf
      ..writeln()
      ..write(File(dir + m.group(1)!).readAsStringSync());
  }
  return buf.toString();
}

String _stripComments(String source) => source
    .replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '')
    .replaceAll(RegExp(r'//[^\n]*'), '');

void main() {
  const panelPath = 'lib/src/features/games/imported/dark-island/game_panel.dart';
  const audioPath =
      'lib/src/features/games/imported/dark-island/game_panel_audio.dart';

  group('تحسينات تدقيق جزيرة الظلام — الصوت والترجمة والاشتباك', () {
    test('onSnapshot يوقف حلقة الأجواء عند الإيقاف المؤقت ولا يعيد تشغيلها', () {
      final audioSource = _stripComments(File(audioPath).readAsStringSync());
      final onSnapshotStart = audioSource.indexOf('Future<void> onSnapshot(');
      final onSnapshotEnd = audioSource.indexOf('Future<void> dispose()');
      final onSnapshotBody = audioSource.substring(onSnapshotStart, onSnapshotEnd);
      expect(
        onSnapshotBody.contains('snapshot.paused'),
        isTrue,
        reason: 'بدون فحص snapshot.paused تعيد اللقطة تشغيل الأجواء فور الإيقاف المؤقت',
      );
      expect(
        audioSource.contains('stopImportedGameEffects()'),
        isTrue,
        reason: 'عند مغادرة الغرفة يجب إيقاف مؤثرات جزيرة الظلام الجارية أيضاً',
      );
    });

    test('DarkIslandAudioController يميّز نقرة الهجوم عن الدفاع ويوقف التكتكة عند الإلغاء', () {
      final audioSource = _stripComments(File(audioPath).readAsStringSync());
      final modeStart = audioSource.indexOf('Future<void> onModeChanged(');
      final modeEnd = audioSource.indexOf('Future<void> onQuery(');
      final modeBody = audioSource.substring(modeStart, modeEnd);
      expect(
        modeBody.contains("mode == 'attack'"),
        isTrue,
        reason: 'تمييز سرعة/نغمة النقرة يساعد الكفيف على سماع الوضع فوراً',
      );
      expect(
        modeBody.contains('speed:'),
        isTrue,
        reason: 'يجب اختلاف نغمة/سرعة نقرة الهجوم عن الدفاع فعلاً',
      );
      expect(
        audioSource.contains('stopAirdropTicking()'),
        isTrue,
      );
      final panel = _stripComments(_readSrcWithParts(panelPath));
      expect(
        panel.contains('_cancelAirdropUnlock(') &&
            panel.contains('onLongPressCancel:') &&
            panel.contains('onLongPressEnd:'),
        isTrue,
        reason: 'سطح الإمداد يجب أن يوقف التكتكة عند رفع الإصبع أو إلغاء اللمس مبكراً',
      );
    });

    test('لا نداءات _announce بنص عربي غير مترجم في _toggleMode و_handleGesture', () {
      final panel = _stripComments(_readSrcWithParts(panelPath));
      final toggleStart = panel.indexOf('void _toggleMode()');
      final toggleEnd = panel.indexOf('void _announceGestureHint()');
      final toggleBody = panel.substring(toggleStart, toggleEnd);
      expect(
        RegExp(r'\b_announce\(').hasMatch(toggleBody),
        isFalse,
        reason: '_toggleMode كان يمرر مفاتيح عربية غير مترجمة إلى _announce مباشرة',
      );

      final gestureStart = panel.indexOf('void _handleGesture(');
      final gestureEnd = panel.indexOf('String? get _firstEngagedRunnerId');
      final gestureBody = panel.substring(gestureStart, gestureEnd);
      expect(
        RegExp(r'\b_announce\(').hasMatch(gestureBody),
        isFalse,
        reason: '_handleGesture يجب أن يستعمل _announceKey لتصل اللغة المختارة',
      );
    });

    test('_syncPlaneDropCountdown يتوقف أثناء الإيقاف المؤقت', () {
      final panel = _stripComments(_readSrcWithParts(panelPath));
      final start = panel.indexOf('void _syncPlaneDropCountdown(');
      final end = panel.indexOf('void _announceSnapshot(');
      final body = panel.substring(start, end);
      expect(
        body.contains('!snapshot.paused'),
        isTrue,
        reason: 'بدون !snapshot.paused يستمر العد التنازلي والنطق أثناء الإيقاف المؤقت',
      );
    });

    test('ضربة الحارس لا تكرر نطقين وأحداث الحسم لها نصوص مترجمة', () {
      final panel = _stripComments(_readSrcWithParts(panelPath));
      expect(
        panel.contains("event.name == 'runner_struck_by_guardian'"),
        isTrue,
      );
      expect(
        panel.contains('runner_struck_by_guardian') &&
            panel.contains('_attackLaunchedJustAnnounced'),
        isTrue,
      );
      for (final eventName in [
        'finalist_qualified',
        'encounter_released',
        'attack_available',
      ]) {
        expect(
          panel.contains("case '$eventName':"),
          isTrue,
          reason: 'الحدث $eventName كان يسقط إلى الصمت في _eventText',
        );
      }

      const newKeys = <String>[
        'تأهلت إلى المرحلة الخامسة النهائية!',
        'تأهل {player} إلى المرحلة الخامسة النهائية',
        'تحرّر حجز المواجهة',
        'الهجوم متاح الآن',
        'الهدف بعيد عنك — اقترب حتى عشرة أمتار ثم اهجم',
        'التفت نحو الهدف — تحرّك خطوة في اتجاهه ثم اهجم',
        'حجز المواجهة',
      ];
      for (final lang in ['en', 'fr', 'es']) {
        final strings = AppStrings.forLanguageCode(lang);
        for (final key in newKeys) {
          final translated = strings.text(key, const {'player': 'Ali'});
          expect(
            translated,
            isNot(equals(key)),
            reason: 'المفتاح «$key» غير مترجم في $lang',
          );
          expect(translated.trim(), isNotEmpty);
        }
      }
    });

    test('بلا اهتزازات HapticFeedback والأصوات العشرة المربوطة حيّة والإيماءة المنحنية لا تقلب الوضع', () {
      final darkIslandDir = Directory('lib/src/features/games/imported/dark-island');
      for (final file in darkIslandDir.listSync().whereType<File>()) {
        if (!file.path.endsWith('.dart')) continue;
        expect(
          file.readAsStringSync().contains('HapticFeedback'),
          isFalse,
          reason: '${file.path} ما يزال يحتوي HapticFeedback',
        );
      }

      final audioSource = _stripComments(File(audioPath).readAsStringSync());
      for (final asset in const [
        'rescue_start.wav',
        'island_card_whoosh.wav',
        'island_guardian_growl.wav',
        'island_guardian_roar.wav',
        'island_guardian_step_heavy.wav',
        'island_dark_drone.wav',
        'island_water_texture_ambient.wav',
        'island_water_texture_detail.wav',
        'island_bats_night_loop.mp3',
        'island_stone_impact.wav',
      ]) {
        expect(
          audioSource.contains("'$asset'"),
          isTrue,
          reason: 'الأصل الصوتي $asset غير مربوط في game_panel_audio.dart',
        );
        expect(
          File('assets/audio/games/dark-island/$asset').existsSync(),
          isTrue,
          reason: 'الملف $asset غير موجود على القرص',
        );
      }

      // محاكاة قوس منحني يتجه للأسفل بعد ميل أفقي عابر: لا يجوز إرسال right.
      final first = evaluateDarkIslandGesture(
        dx: 12.0,
        dy: -0.5,
        alreadySent: null,
        isFinal: false,
      );
      expect(first.direction, isNull);
      final settled = evaluateDarkIslandGesture(
        dx: 12.0,
        dy: 39.5,
        alreadySent: first.direction,
        isFinal: true,
      );
      expect(settled.direction, 'down');
      expect(settled.settle, isTrue);
    });
  });
}
