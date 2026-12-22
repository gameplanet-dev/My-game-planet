import 'package:flutter/widgets.dart';

import 'strings/ambient_sounds.dart';
import 'strings/appearance_options.dart';
import 'strings/block_duration.dart';
import 'strings/english.dart';
import 'strings/french.dart';
import 'strings/goalball_start_settings.dart';
import 'strings/report_parties.dart';
import 'strings/room_log.dart';
import 'strings/rps_match.dart';
import 'strings/settings_screen_strings.dart';
import 'strings/speaking_announcements.dart';
import 'strings/spanish.dart';
import 'strings/spatial_audio.dart';
import 'strings/voice_quality.dart';
import 'strings/voice_effects.dart';
import 'strings/voice_calls.dart';
import 'strings/phone_audio.dart';
import 'strings/room_move.dart';

/// Central, context-aware UI strings for GamePlanet.
/// Arabic remains the source language; untranslated keys intentionally fall
/// back to Arabic until their reviewed translations are added.
class AppStrings {
  const AppStrings._(this._languageCode);

  final String _languageCode;

  static AppStrings of(BuildContext context) {
    return AppStrings._(Localizations.localeOf(context).languageCode);
  }

  static AppStrings forLanguageCode(String languageCode) {
    return AppStrings._(languageCode);
  }

  /// Returns the reviewed localized copy for an Arabic source string.
  /// Use `{name}` placeholders for values that are only known at runtime.
  String text(String arabic, [Map<String, Object?> parameters = const {}]) {
    final value = _catalog[_languageCode]?[arabic] ?? arabic;
    if (parameters.isEmpty) return value;
    // استبدال آمن عبر RegExp في تمريرة واحدة حتى لا تُعاد معالجة قيم تحتوي {key}.
    return value.replaceAllMapped(RegExp(r'\{(\w+)\}'), (match) {
      final key = match.group(1)!;
      if (parameters.containsKey(key)) {
        return '${parameters[key]}';
      }
      return match.group(0)!;
    });
  }

  /// يترجم رسائل الأخطاء القادمة من الخدمات إن وُجد مفتاحها في المعجم.
  /// عند وصول خطأ تقني غير معروف لا يعرض نصاً عربياً خاماً للمستخدم غير العربي.
  String errorText(
    String arabic, [
    Map<String, Object?> parameters = const {},
  ]) {
    final translated = _catalog[_languageCode]?[arabic];
    if (translated != null || _languageCode == 'ar') {
      return text(arabic, parameters);
    }
    return text('تعذر إكمال العملية. حاول مرة أخرى.', parameters);
  }

  /// معجم كل لغة — متاح للاختبارات فقط.
  ///
  /// **لماذا نكشفه؟** ليكون فحص التغطية **شاملاً** لا انتقائياً. القائمة
  /// اليدوية من المفاتيح في الاختبار تفلت منها أي إضافة جديدة، أما هنا
  /// فيمكن فحص كل مفتاح في المعجم: قيمة غير فارغة، وخالية من الحروف
  /// العربية في اللغات الثلاث. أي مفتاح يُنسى سُقوطه إلى العربية يُكشف
  /// تلقائياً في `flutter test` بلا حاجة لتشغيل أداة خارجية.
  @visibleForTesting
  static Map<String, Map<String, String>> get catalog => _catalog;

  /// **قاعدة النشر:** كل خريطة لغة مُعلَنة في `strings/` تُنشَر هنا، وإلا
  /// سقطت مفاتيحها إلى العربية عند المستخدم الأجنبي. وقد وقع ذلك فعلاً:
  /// `englishBlockDuration` و`spanishBlockDuration` كُتبا واستُوردا **ونُسيا
  /// هنا**، فسقطت إحدى عشرة عبارة إلى العربية في الإنجليزية والإسبانية.
  /// ويحرس ذلك فحصٌ في `test/localization_layout_contract_test.dart` يقارن
  /// **أسماء** الخرائط المُعلَنة بأسماء المنشورة — لا مفاتيحها، لأن قراءة
  /// المفاتيح من المصدر تُنتج إنذارات كاذبة عند مفتاح مبنيّ من نصّين
  /// متجاورين على سطرين (وهو نمط موجود في `french.dart`).
  ///
  /// **والقاموس المتخصّص لا يُعيد تعريف مفتاح يملكه قاموس عام.** فترتيب
  /// الانتشار هو ما يحدّد الفائز عند تكرار المفتاح، و`blockDuration` كان
  /// يُعيد تعريف «حظر» و«رجوع»، فاختطف نصّ سبعة مواضع أخرى لا علاقة لها
  /// بالحظر المؤقّت (ثلاثة أزرار في لوحة الإدارة وأربعة أزرار رجوع). والقاعدة:
  /// **المتخصّص يُكمل ما لا يملكه غيره، ولا يُصحّح غيره.**
  static final Map<String, Map<String, String>> _catalog = {
    'en': {
      ...english,
      ...englishV1,
      ...englishGoalball,
      // تُبثّ **مبكّرًا** بعد كرة الهدف عمداً: كانت في `englishDarkIsland` وهي
      // تُبثّ متأخّرة فتختطف مفاتيح يملكها غيرها. والبثّ المبكّر يضمن أن
      // المالك يفوز دائمًا.
      ...englishGoalballStartSettings,
      ...englishV2,
      ...englishV3,
      ...englishV4,
      ...englishAdmin,
      ...englishV5,
      ...englishDialogs,
      ...englishVoiceMessages,
      ...englishRockPaperScissors,
      ...englishLocalizationUpdates,
      ...englishCoverageFixes,
      ...englishSpeakingAnnouncements,
      ...englishAppearanceOptions,
      ...englishVoiceQuality,
      ...englishSpatialAudio,
      ...englishAmbientSounds,
      ...englishConnectionLossRemoval,
      ...englishKnockWait,
      ...englishRoomLog,
      ...englishReportParties,
      ...englishRpsMatch,
      ...englishBlockDuration,
      ...englishVoiceEffects,
      ...englishPhoneAudio,
      // جزيرة الظلام تُبثّ **أخيراً** عمداً: مفاتيحها جديدة كلها، والبثّ
      // الأخير هو الفائز عند أي تكرار — فلا تُختطف بترتيب قديم.
      ...englishDarkIsland,
      ...englishSettingsScreenStrings,
      ...englishVoiceCalls,
      ...englishRoomMove,
    },
    'fr': {
      ...french,
      ...frenchV1,
      ...frenchGoalball,
      ...frenchGoalballStartSettings,
      ...frenchV2,
      ...frenchV3,
      ...frenchV4,
      ...frenchAdmin,
      ...frenchV5,
      ...frenchDialogs,
      ...frenchVoiceMessages,
      ...frenchRockPaperScissors,
      ...frenchLocalizationUpdates,
      ...frenchCoverageFixes,
      ...frenchSpeakingAnnouncements,
      ...frenchAppearanceOptions,
      ...frenchVoiceQuality,
      ...frenchSpatialAudio,
      ...frenchAmbientSounds,
      ...frenchConnectionLossRemoval,
      ...frenchKnockWait,
      ...frenchRoomLog,
      ...frenchReportParties,
      ...frenchRpsMatch,
      ...frenchBlockDuration,
      ...frenchVoiceEffects,
      ...frenchPhoneAudio,
      ...frenchDarkIsland,
      ...frenchSettingsScreenStrings,
      ...frenchVoiceCalls,
      ...frenchRoomMove,
    },
    'es': {
      ...spanish,
      ...spanishV1,
      ...spanishGoalball,
      ...spanishGoalballStartSettings,
      ...spanishV2,
      ...spanishV3,
      ...spanishV4,
      ...spanishAdmin,
      ...spanishV5,
      ...spanishDialogs,
      ...spanishVoiceMessages,
      ...spanishRockPaperScissors,
      ...spanishLocalizationUpdates,
      ...spanishCoverageFixes,
      ...spanishSpeakingAnnouncements,
      ...spanishAppearanceOptions,
      ...spanishVoiceQuality,
      ...spanishSpatialAudio,
      ...spanishAmbientSounds,
      ...spanishConnectionLossRemoval,
      ...spanishKnockWait,
      ...spanishRoomLog,
      ...spanishReportParties,
      ...spanishRpsMatch,
      ...spanishBlockDuration,
      ...spanishVoiceEffects,
      ...spanishPhoneAudio,
      ...spanishDarkIsland,
      ...spanishSettingsScreenStrings,
      ...spanishVoiceCalls,
      ...spanishRoomMove,
    },
  };




































}
