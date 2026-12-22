// نغمة الاتصال: **أيّ نغمات تُعدّ نغمة اتصال، ومتى تُكتم.**
//
// **لماذا هذا الاختبار موجود؟**
//
// حادثة واحدة قد يصل خبرها من مراقبَين في اللحظة نفسها — مراقب البينغ
// (`server_latency_monitor`) ومراقب وجود الغرفة (`active_room_controller`) —
// فيُشغّل كلٌّ منهما نغمته، ويسمع اللاعب نغمتين لنقرة واحدة. فالمطفأة ضرورة.
//
// **والمطفأة بنوع النغمة لا بالنافذة الزمنية وحدها**، وهذا هو الفرق الذي يحمي
// معلومة حقيقية: «فُقد» بعد «فُقد» تكرار يُسكَت، أما «استُعيد» بعد «فُقد»
// **يُسمع** لأن معناه مختلف — وإسكاته يُخفي أن الاتصال عاد فعلًا. ولو كانت
// المطفأة بالنافذة وحدها («لا نغمة خلال ٣ ثوان من أي نغمة اتصال») لضاع
// الإعلان عن العودة كلما كانت سريعة.
//
// **ولماذا دالّة نقية؟** كان القرار مدفوناً في دالّة تقرأ `DateTime.now()`
// مباشرةً، فلم يكن ممكناً اختبار «استُعيد بعد فُقد» بلا انتظار حقيقي. صار
// القرار يُمرَّر إليه الزمن، فصار مختبَراً بلا مشغّلات صوت ولا ساعة.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/audio/audio_feedback_service.dart';

void main() {
  group('نغمة الاتصال نوعان لا أكثر', () {
    test('النوعان المعرَّفان هما الفقدان والاستعادة', () {
      expect(AudioFeedbackService.isConnectionSound(AppSound.connectionLost), isTrue);
      expect(
        AudioFeedbackService.isConnectionSound(AppSound.connectionRestored),
        isTrue,
      );
    });

    test('ونغمات أخرى لا تُعدّ نغمة اتصال — وإلا كُتمت بغير حقّها', () {
      // لو دخلت نغمة أخرى في المجموعة لَشاركت المطفأة مع الفقدان والاستعادة،
      // فيُكتم إعلان اتصال حقيقي لأن نغمة دخول عضو سُمعت قبله.
      for (final sound in [
        AppSound.loginSuccess,
        AppSound.doorKnock,
        AppSound.doorOpen,
        AppSound.roomMemberJoined,
        AppSound.roomMemberLeft,
        AppSound.maintenanceStarted,
      ]) {
        expect(
          AudioFeedbackService.isConnectionSound(sound),
          isFalse,
          reason: '$sound ليست نغمة اتصال',
        );
      }
    });
  });

  group('متى تُكتم نغمة الاتصال', () {
    final t0 = DateTime(2026, 9, 23, 12);
    const window = AudioFeedbackService.connectionSoundWindow;

    test('أول نغمة اتصال تُسمع دائماً — لا سابقة تُقارن بها', () {
      expect(
        AudioFeedbackService.shouldSuppressConnectionSound(
          sound: AppSound.connectionLost,
          lastSound: null,
          lastAt: null,
          now: t0,
        ),
        isFalse,
      );
    });

    test('النغمة نفسها داخل النافذة تُكتم — خبران لحادثة واحدة', () {
      expect(
        AudioFeedbackService.shouldSuppressConnectionSound(
          sound: AppSound.connectionLost,
          lastSound: AppSound.connectionLost,
          lastAt: t0,
          now: t0.add(window - const Duration(milliseconds: 1)),
        ),
        isTrue,
      );
    });

    test('النغمة نفسها بعد انقضاء النافذة تُسمع — حادثة جديدة', () {
      expect(
        AudioFeedbackService.shouldSuppressConnectionSound(
          sound: AppSound.connectionLost,
          lastSound: AppSound.connectionLost,
          lastAt: t0,
          now: t0.add(window),
        ),
        isFalse,
      );
    });

    test('«استُعيد» بعد «فُقد» تُسمع ولو كانت فورية — وهذا جوهر الإصلاح', () {
      // النافذة لم تنقضِ بعد، والنوعان مختلفان: الإسكات هنا يُخفي أن الاتصال
      // عاد، فيبقى اللاعب يظنّ نفسه مقطوعاً. فالمقارنة بالنوع لا بالنافذة وحدها.
      expect(
        AudioFeedbackService.shouldSuppressConnectionSound(
          sound: AppSound.connectionRestored,
          lastSound: AppSound.connectionLost,
          lastAt: t0,
          now: t0.add(const Duration(milliseconds: 50)),
        ),
        isFalse,
        reason: '«استُعيد» بعد «فُقد» معناه جديد، فإسكاته يُخفي معلومة حقيقية',
      );
    });

    test('«فُقد» بعد «استُعيد» تُسمع أيضاً — الانقطاع الثاني حقيقي', () {
      expect(
        AudioFeedbackService.shouldSuppressConnectionSound(
          sound: AppSound.connectionLost,
          lastSound: AppSound.connectionRestored,
          lastAt: t0,
          now: t0.add(const Duration(milliseconds: 50)),
        ),
        isFalse,
      );
    });

    test('نغمة غير نغمة اتصال لا تُكتم أبداً', () {
      expect(
        AudioFeedbackService.shouldSuppressConnectionSound(
          sound: AppSound.doorKnock,
          lastSound: AppSound.doorKnock,
          lastAt: t0,
          now: t0,
        ),
        isFalse,
      );
    });
  });

  group('المطفأة مربوطة بمسار التشغيل لا معلّقة', () {
    test('play() يستشير المطفأة قبل أي عمل صوتي', () {
      // حارس نصّي مقصود: الدالّة النقية أعلاه لا تُغني إن لم يستدعها
      // `play()`. ولو أُزيل الاستدعاء لبقي كل الاختبار السابق أخضر وهو لا
      // يحمي شيئاً — وهذا بالضبط ما حدث في فحوص أخرى كُتبت بصيغة «ابحث عن
      // نصّ» ثم صارت تبحث عن نصّ لم يعد موجوداً فتمرّ صامتة.
      final source = File(
        'lib/src/core/audio/audio_feedback_service.dart',
      ).readAsStringSync();

      final playIndex = source.indexOf('Future<void> play(AppSound sound');
      expect(playIndex, greaterThanOrEqualTo(0), reason: 'لم يُعثر على play()');

      final playBody = source.substring(playIndex);
      final guardIndex = playBody.indexOf('_isDuplicateConnectionSound(sound)');
      expect(
        guardIndex,
        greaterThanOrEqualTo(0),
        reason: 'play() لم يعد يستشير مطفأة نغمة الاتصال',
      );

      // ويجب أن يسبق أول عمل صوتي (بوّابة الصوت أو تشغيل نغمة)، وإلا كان
      // الكتم بعد أن يكون الصوت قد خرج.
      for (final marker in [
        'if (sound == AppSound.doorOpen)',
        '_playDoorOpen(',
      ]) {
        final markerIndex = playBody.indexOf(marker);
        if (markerIndex < 0) continue;
        expect(
          guardIndex,
          lessThan(markerIndex),
          reason: 'المطفأة يجب أن تسبق «$marker» في play()',
        );
      }
    });
  });
}
