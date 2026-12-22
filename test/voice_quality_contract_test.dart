// ignore_for_file: experimental_member_use

import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:record/record.dart';

import 'package:gameplanet/src/core/audio/voice_recorder_service.dart';
import 'package:gameplanet/src/core/voice/agora_voice_service.dart';
import 'package:gameplanet/src/shared/models/app_settings.dart';

/// عقد درجات جودة المايك.
///
/// **ما يحرسه هذا الملف؟** أن الدرجات الثلاث تبقى **مرتّبة تصاعدياً** في
/// الجودة، وأن سلوك من لم يغيّر الإعداد لا ينحدر.
///
/// **لماذا اختبار على enum بسيط؟** لأن الترتيب ليس ذوقياً بل **محروصٌ عليه**:
/// الواجهة تعرض الخيارات بترتيب `VoiceQuality.values`، والقيمة الافتراضية
/// إحداها. فلو أُعيد ترتيب الأعضاء يوماً (أو أُدخل عضو في الوسط) لتغيّر
/// **معنى القيمة المخزَّنة** لِمن حفظ إعداده سابقاً — وهو عطل صامت: اللاعب
/// يفتح الإعدادات فيجد جودة غير التي اختارها.
///
/// **ولماذا لا يُختبر ما يفعله الرفع فعلاً؟** لأن ذلك كله داخل
/// `AgoraVoiceService` ويحتاج محرّك Agora حقيقياً؛ ولا يعمل `flutter test`
/// في هذا الصندوق أصلاً. ما يُختبر هنا هو **العقد القابل للفصل**: الترتيب
/// والافتراضي والتسمية والتسلسل. أما سلوك المحرّك فمحمي بالتعليقات في
/// `_applyVoiceQuality` (الحماية تُثبَّت أولاً، والجودة تُطبَّق أخيراً).
void main() {
  group('VoiceQuality', () {
    test('الترتيب تصاعدي: متوازن ← عالٍ ← أقصى', () {
      // الترتيب جزء من العقد: الواجهة تعرضه كما هو، والقيمة المخزَّنة
      // في SharedPreferences تُحفظ بالاسم لا بالرقم، لكن انحدار الترتيب
      // يكشف نفسه عند إدخال عضو جديد في الوسط بلا مراجعة.
      expect(
        VoiceQuality.values,
        orderedEquals(<VoiceQuality>[
          VoiceQuality.balanced,
          VoiceQuality.high,
          VoiceQuality.maximum,
        ]),
      );
    });

    test('الافتراضي `عالٍ`', () {
      // الافتراضي ليس `maximum` عن قصد: الأعلى يستهلك بيانات أكثر ويحتاج
      // شبكة أقوى، وقد يُعيد التفاف صوت قارئ الشاشة. فيُختار الأفضل توازناً
      // لا الأقوى، ويُترك `maximum` لِمن يطلبه صراحةً.
      expect(AppSettings.defaults().voiceQuality, VoiceQuality.high);
    });

    test('الأسماء الثلاثة فريدة وتُحفظ كنصّ', () {
      final names = VoiceQuality.values.map((e) => e.name).toList();
      expect(names.toSet().length, names.length, reason: 'اسم مكرَّر = إعداد لا يُميَّز');
      expect(names, containsAll(<String>['balanced', 'high', 'maximum']));
    });

    test('`copyWith` ينقل الجودة ولا يُسقطها', () {
      final base = AppSettings.defaults();
      final changed = base.copyWith(voiceQuality: VoiceQuality.maximum);
      expect(changed.voiceQuality, VoiceQuality.maximum);
      // الحقول الأخرى لا تتغيّر: إسقاط أي حقل عند نسخ الجودة عطل صامت.
      expect(changed.gameVolume, base.gameVolume);
      expect(changed.voiceVolume, base.voiceVolume);
      expect(changed.appearance, base.appearance);
      expect(changed.language, base.language);
    });

    test('الرحلة الكاملة: toData ← fromData تحفظ الجودة', () {
      for (final quality in VoiceQuality.values) {
        final data = AppSettings.defaults()
            .copyWith(voiceQuality: quality)
            .toData();
        expect(data['voiceQuality'], quality.name);
        expect(AppSettings.fromData(data).voiceQuality, quality);
      }
    });

    test('قيمة مخزَّنة تالفة أو مجهولة تسقط إلى `عالٍ` لا إلى عطل', () {
      // لاعب من نسخة أقدم أو قيمة كتبها إصدار مستقبلي: لا يجوز أن يرمي
      // التحويل، ولا أن يمنع فتح الإعدادات. الاحتياط هو الافتراضي.
      final data = AppSettings.defaults().toData()..['voiceQuality'] = 'turbo';
      expect(AppSettings.fromData(data).voiceQuality, VoiceQuality.high);
    });
  });

  group('التحسين التلقائي لجودة المايك والرسائل الصوتية', () {
    test('تعرّف الأجهزة يميّز السماعات والبلوتوث عن مكبر الهاتف', () {
      expect(isHeadphoneAudioDeviceType(AudioDeviceType.wiredHeadphones), isTrue);
      expect(isHeadphoneAudioDeviceType(AudioDeviceType.wiredHeadset), isTrue);
      expect(isHeadphoneAudioDeviceType(AudioDeviceType.bluetoothA2dp), isTrue);
      expect(isHeadphoneAudioDeviceType(AudioDeviceType.bluetoothSco), isTrue);
      expect(isHeadphoneAudioDeviceType(AudioDeviceType.bluetoothLe), isTrue);
      expect(isHeadphoneAudioDeviceType(AudioDeviceType.usbAudio), isTrue);
      expect(isHeadphoneAudioDeviceType(AudioDeviceType.builtInSpeaker), isFalse);
      expect(isHeadphoneAudioDeviceType(AudioDeviceType.builtInMic), isFalse);
      expect(isHeadphoneAudioDeviceType(AudioDeviceType.builtInEarpiece), isFalse);
    });

    test('على مكبر الهاتف تبقى حماية TalkBack القصوى عبر Chatroom وAGC', () {
      final plan = buildAgoraMicCapturePlan(
        quality: VoiceQuality.high,
        headphonesConnected: false,
        beautifierEnabled: false,
      );
      expect(plan.profile, AudioProfileType.audioProfileMusicHighQuality);
      expect(plan.scenario, AudioScenarioType.audioScenarioChatroom);
      expect(plan.ainsMode, AudioAinsMode.ainsModeBalanced);
      expect(plan.agcEnabled, isTrue);
      expect(plan.recordingSignalVolume, 105);
      expect(
        plan.equalizationBands[AudioEqualizationBandFrequency.audioEqualizationBand4k],
        2,
      );
    });

    test('عند توصيل السماعات يفتح GameStreaming ويعطّل ضخ AGC ويرفع الكسب بلطف', () {
      final plan = buildAgoraMicCapturePlan(
        quality: VoiceQuality.high,
        headphonesConnected: true,
        beautifierEnabled: false,
      );
      expect(plan.profile, AudioProfileType.audioProfileMusicHighQuality);
      expect(plan.scenario, AudioScenarioType.audioScenarioGameStreaming);
      expect(plan.ainsMode, AudioAinsMode.ainsModeBalanced);
      expect(plan.agcEnabled, isFalse);
      expect(plan.recordingSignalVolume, 115);
      expect(
        plan.equalizationBands[AudioEqualizationBandFrequency.audioEqualizationBand62],
        -2,
      );
      expect(
        plan.equalizationBands[AudioEqualizationBandFrequency.audioEqualizationBand4k],
        2,
      );
    });

    test('تفعيل تجميل الصوت يصفّر معادل الترددات اليدوي منعاً لتراكب التضخيم', () {
      final plan = buildAgoraMicCapturePlan(
        quality: VoiceQuality.maximum,
        headphonesConnected: true,
        beautifierEnabled: true,
      );
      expect(plan.profile, AudioProfileType.audioProfileMusicHighQualityStereo);
      expect(plan.scenario, AudioScenarioType.audioScenarioGameStreaming);
      expect(plan.equalizationBands.values.every((gain) => gain == 0), isTrue);
    });

    test('الدرجة المتوازنة تبقي Chatroom وعزل الضوضاء القوي حتى مع السماعات', () {
      final plan = buildAgoraMicCapturePlan(
        quality: VoiceQuality.balanced,
        headphonesConnected: true,
        beautifierEnabled: false,
      );
      expect(plan.profile, AudioProfileType.audioProfileSpeechStandard);
      expect(plan.scenario, AudioScenarioType.audioScenarioChatroom);
      expect(plan.ainsMode, AudioAinsMode.ainsModeAggressive);
      expect(plan.agcEnabled, isTrue);
      expect(plan.equalizationBands.values.every((gain) => gain == 0), isTrue);
    });

    test('الرسائل الصوتية تستخدم 48 kHz و 64 Kbps ومصدر mic بلا echoCancel/autoGain', () {
      const cfg = VoiceRecorderService.defaultRecordConfig;
      expect(cfg.encoder, AudioEncoder.aacLc);
      expect(cfg.sampleRate, 48000);
      expect(cfg.bitRate, 64000);
      expect(cfg.numChannels, 1);
      expect(cfg.autoGain, isFalse);
      expect(cfg.echoCancel, isFalse);
      expect(cfg.noiseSuppress, isTrue);
      expect(cfg.androidConfig.audioSource, AndroidAudioSource.mic);
    });
  });
}
