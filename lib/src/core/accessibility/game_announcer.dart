import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../features/settings/application/settings_controller.dart';
import '../../shared/models/app_settings.dart';
import 'accessibility.dart';

/// أولوية الرسالة داخل قناة الإعلان.
enum AnnouncePriority {
  /// تصف لحظة حرجة أثناء اللعب: تُقاطع أي نطق جارٍ وتُلغي ما في الطابور.
  critical,

  /// تُنطق بالترتيب بعد انتهاء النطق الجاري.
  normal,
}

final gameAnnouncerProvider = Provider<GameAnnouncer>((ref) {
  final announcer = GameAnnouncer();
  ref.onDispose(() => unawaited(announcer.dispose()));

  void applySettings(AppSettings settings) {
    announcer.configure(
      enabled: settings.spokenGameAnnouncements,
      languageCode: _announcementLanguageCode(settings.language),
      volume: settings.gameVolume,
    );
  }

  applySettings(ref.read(settingsControllerProvider));
  ref.listen<AppSettings>(
    settingsControllerProvider,
    (_, next) => applySettings(next),
  );
  return announcer;
});

String _announcementLanguageCode(AppLanguage language) => switch (language) {
  AppLanguage.english => 'en',
  AppLanguage.french => 'fr',
  AppLanguage.spanish => 'es',
  AppLanguage.arabic => 'ar',
};

/// قناة إعلان مستقلة عن قارئ الشاشة.
///
/// [Accessibility.announce] تعتمد على `SemanticsService`، وهي لا تنطق شيئاً ما لم
/// يكن TalkBack أو VoiceOver مفعّلاً. لكن ألعاب المنصة تطلب من اللاعب إطفاء قارئ
/// الشاشة لأجل أسرع استجابة، فيصبح كل إعلان أثناء اللعب الفعلي صامتاً تماماً.
///
/// هذا المخدّم يغلق تلك الفجوة: إذا كان قارئ الشاشة مفعّلاً نعتمد عليه وحده حتى
/// لا يسمع المستخدم الرسالة مرتين، وإذا كان مُطفأً ننطق مباشرة عبر محرّك النطق
/// في النظام (TTS). النطق مُسلسَل ولا يتقاطع مع نفسه، والرسائل الحرجة تقاطع ما
/// قبلها كي تصل في لحظتها.
class GameAnnouncer {
  /// نافذة كبت التكرار: الرسالة نفسها لا تُنطق مرتين خلال هذه المدة.
  static const _dedupeWindowMs = 1500;

  /// أقصى عدد رسائل في الطابور حتى لا يتأخر الإعلان الحرِج خلف تراكم قديم.
  static const _maxQueued = 6;

  /// سقف زمني لكل نطق؛ يمنع توقّف الطابور إذا لم يُبلّغ المحرّك عن انتهائه.
  static const _utteranceTimeout = Duration(seconds: 6);

  /// مهلة إعادة محاولة تهيئة محرّك النطق بعد فشل أو تأخّر.
  static const Duration _ttsRetryCooldown = Duration(seconds: 30);

  FlutterTts? _tts;
  Future<FlutterTts?>? _ttsInit;

  /// **بديل القفل الأبدي `_ttsUnavailable`:**
  ///
  /// كان الحقل السابق يُضبط `true` عند أي استثناء عابر (قناة المنصّة غير جاهزة،
  /// تعارض جلسة صوت، أول نداء قبل تسجيل الملحق) أو عند تأخّر محرّك النطق في
  /// أندرويد عن إرجاع قائمة اللغات لحظة الإقلاع، **ولا يعود `false` أبداً**
  /// طوال الجلسة. فأي فشل واحد يُسكِت كل إعلانات الألعاب لبقية الجلسة، ولا
  /// شفاء إلا بإعادة تشغيل التطبيق.
  ///
  /// والآن نحفظ **وقتاً** لا حكماً دائماً: بعد [_ttsRetryCooldown] تُعاد
  /// المحاولة تلقائياً. والحقل `null` يعني «لا حظر، جرّب الآن».
  DateTime? _ttsRetryAfter;

  final Queue<String> _queue = Queue<String>();
  bool _draining = false;
  int _speechEpoch = 0;

  bool _enabled = true;
  String _languageCode = 'ar';
  int _volume = 80;

  String? _lastMessage;
  int _lastMessageAt = 0;

  void configure({
    required bool enabled,
    required String languageCode,
    required int volume,
  }) {
    _enabled = enabled;
    _volume = volume;
    if (languageCode == _languageCode) return;
    _languageCode = languageCode;
    final tts = _tts;
    if (tts != null) unawaited(_applyLanguage(tts));
  }

  /// ينطق [message] بأسرع قناة متاحة.
  ///
  /// تُستدعى هذه الدالة من مسارات اللعب الحرجة، لذلك لا ترمي استثناءً أبداً.
  Future<void> announce(
    String message, {
    AnnouncePriority priority = AnnouncePriority.normal,
  }) async {
    final text = message.trim();
    if (text.isEmpty) return;

    // قارئ الشاشة مفعّل: هو المسؤول عن النطق، ولا داعي لمحرّك النظام.
    if (SemanticsBinding.instance.semanticsEnabled) {
      Accessibility.announceGlobal(text);
      return;
    }
    if (!_enabled) return;

    final now = DateTime.now().millisecondsSinceEpoch;
    if (text == _lastMessage && now - _lastMessageAt < _dedupeWindowMs) return;
    _lastMessage = text;
    _lastMessageAt = now;

    if (priority == AnnouncePriority.critical) {
      _queue.clear();
      await _interruptCurrentSpeech();
    }
    if (_queue.length >= _maxQueued) _queue.removeFirst();
    _queue.add(text);
    unawaited(_drain());
  }

  Future<void> stop() async {
    _speechEpoch++;
    _queue.clear();
    await _interruptCurrentSpeech();
  }

  Future<void> _interruptCurrentSpeech() async {
    final tts = _tts;
    if (tts == null) return;
    try {
      await tts.stop();
    } catch (_) {
      // إيقاف النطق الجاري ليس حرجاً؛ الطابور سيمضي على أي حال.
    }
  }

  Future<void> _drain() async {
    if (_draining) return;
    _draining = true;
    try {
      while (_queue.isNotEmpty) {
        final epoch = _speechEpoch;
        final text = _queue.removeFirst();
        await _speakNow(text, epoch);
      }
    } finally {
      _draining = false;
    }
  }

  Future<void> _speakNow(String text, int epoch) async {
    if (epoch != _speechEpoch) return;
    final tts = await _ensureTts();
    if (epoch != _speechEpoch) return;
    if (tts == null) {
      // لا يوجد محرّك نطق على الجهاز: نترك القناة الأخرى تحاول ولو كانت مُطفأة.
      Accessibility.announceGlobal(text);
      return;
    }
    try {
      await tts.speak(text).timeout(_utteranceTimeout, onTimeout: () {});
    } catch (_) {
      Accessibility.announceGlobal(text);
    }
  }

  Future<FlutterTts?> _ensureTts() {
    final existing = _tts;
    if (existing != null) return Future<FlutterTts?>.value(existing);

    // داخل مهلة التهدئة: لا نحاول ولا نُنشئ محرّكاً جديداً مع كل إعلان.
    final retryAfter = _ttsRetryAfter;
    if (retryAfter != null && DateTime.now().isBefore(retryAfter)) {
      return Future<FlutterTts?>.value();
    }

    // محاولة جارية: نتشاركها بدل بناء محرّك ثانٍ.
    final pending = _ttsInit;
    if (pending != null) return pending;

    // **وهنا كان القفل الثاني:** `_ttsInit ??= _createTts()` يخزّن `Future`
    // انتهى بـ`null` فلا يُستبدل أبداً — فحتى بعد إزالة العلم الأول تبقى
    // المحاولة ميتة. لذلك يُفرَّغ `_ttsInit` فور انتهاء أي محاولة فاشلة،
    // ليفتح الباب للمحاولة التالية بعد انقضاء المهلة.
    final init = _createTts();
    _ttsInit = init;
    unawaited(init.then((tts) {
      if (tts == null && identical(_ttsInit, init)) _ttsInit = null;
    }));
    return init;
  }

  Future<FlutterTts?> _createTts() async {
    try {
      final tts = FlutterTts();
      await tts.awaitSpeakCompletion(true);
      // يسمح لمحرّك النطق بمشاركة جلسة الصوت بدل إسكات بقية اللعبة.
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        await tts.setSharedInstance(true);
      }
      await _applyLanguage(tts);
      await tts.setVolume(_volume / 100);
      // مقياس السرعة مختلف بين المنصتين: 1.0 هو الطبيعي على Android ونصفه على iOS.
      // SpeechRate override removed to respect user TTS engine defaults.
      // Pitch override removed to respect user TTS engine defaults.
      final languages = await tts.getLanguages;
      if (languages is List && languages.isEmpty) {
        // محرّك النطق غير مثبّت — أو لم يُجهّز قائمة لغاته بعد أثناء الإقلاع.
        // فبدل إسكات القناة للأبد نجدول محاولة أخرى بعد مهلة التهدئة.
        _ttsRetryAfter = DateTime.now().add(_ttsRetryCooldown);
        _ttsInit = null;
        return null;
      }
      _tts = tts;
      // نجحت التهيئة: لا حظر بعد اليوم.
      _ttsRetryAfter = null;
      return tts;
    } catch (_) {
      // **وهذا كان أخطر موضع:** أي استثناء عابر هنا (قناة المنصّة غير جاهزة،
      // تعارض جلسة صوت، أول نداء قبل تسجيل الملحق) كان يُسكِت كل إعلانات
      // التطبيق لبقية الجلسة. الآن يُسجَّل وقت محاولة جديدة فقط.
      _ttsRetryAfter = DateTime.now().add(_ttsRetryCooldown);
      _ttsInit = null;
      return null;
    }
  }

  Future<void> _applyLanguage(FlutterTts tts) async {
    final locale = switch (_languageCode) {
      'en' => 'en-US',
      'fr' => 'fr-FR',
      'es' => 'es-ES',
      _ => 'ar-SA',
    };
    try {
      final available = await tts.isLanguageAvailable(locale);
      await tts.setLanguage(available == true ? locale : _languageCode);
    } catch (_) {
      try {
        await tts.setLanguage(_languageCode);
      } catch (_) {
        // اللغة غير مدعومة: يبقى المحرّك على لغته الافتراضية.
      }
    }
  }

  Future<void> dispose() async {
    _speechEpoch++;
    _queue.clear();
    final tts = _tts;
    _tts = null;
    _ttsInit = null;
    // يُصفَّر الحظر مع بقية الحالة، فلا يورّث كائنٌ جديد مهلةَ كائنٍ هُدم.
    _ttsRetryAfter = null;
    if (tts == null) return;
    try {
      await tts.stop();
    } catch (_) {
      // لا شيء لفعله عند إغلاق المخدّم.
    }
  }
}
