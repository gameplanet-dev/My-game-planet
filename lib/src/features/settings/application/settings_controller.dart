import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/async/serial_operation_queue.dart';
import '../../../shared/models/app_settings.dart';

final settingsControllerProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);

class SettingsController extends Notifier<AppSettings> {
  static const _appearanceKey = 'gameplanet.appearance';
  static const _autoEnableMicrophoneKey = 'gameplanet.auto_enable_microphone';
  static const _gameVolumeKey = 'gameplanet.game_volume';
  static const _voiceVolumeKey = 'gameplanet.voice_volume';
  static const _systemVolumeKey = 'gameplanet.system_volume';
  static const _showLeaveWarningKey = 'gameplanet.show_leave_warning';
  static const _allowBackgroundWorkKey = 'gameplanet.allow_background_work';
  static const _allowPushNotificationsKey =
      'gameplanet.allow_push_notifications';
  static const _spokenGameAnnouncementsKey =
      'gameplanet.spoken_game_announcements';
  static const _spokenSpeakerAnnouncementsKey =
      'gameplanet.spoken_speaker_announcements';
  static const _voiceQualityKey = 'gameplanet.voice_quality';
  static const _spatialAudioKey = 'gameplanet.spatial_audio';
  static const _ambientSoundEnabledKey = 'gameplanet.ambient_sound_enabled';
  static const _ambientSoundTypeKey = 'gameplanet.ambient_sound_type';
  static const _ambientSoundVolumeKey = 'gameplanet.ambient_sound_volume';
  static const _ambientSoundAppWideKey = 'gameplanet.ambient_sound_app_wide';
  static const _voiceBeautifierKey = 'gameplanet.voice_beautifier';
  static const _languageKey = 'gameplanet.language';
  static const _languageSelectedKey = 'gameplanet.language.user_selected';
  final _dirtyKeys = <String>{};

  /// طابور حفظ التفضيلات — **محدود المهلة** لا سلسلة خام.
  ///
  /// كان `Future<void> _saveQueue = Future<void>.value();` ثم
  /// `_saveQueue = _saveQueue.catchError((_) {}).then((_) => operation());`
  /// — وهو **نفس الشكل المسموم** الذي عطّل الميكروفون (انظر
  /// `core/async/serial_operation_queue.dart`). والفرق أن الأثر هنا أهون:
  /// لا أحد ينتظر هذا الطابور (`unawaited`)، فالضرر لا يجاوز أن **يتوقف كل
  /// حفظ تفضيل لاحق** حتى نهاية الجلسة — فيبدو للاعب أن الإعدادات تُحفظ ثم
  /// ترتدّ عند إعادة التشغيل.
  ///
  /// **ولماذا ١٠ث لا ٢٠ث (مهلة الصوت)؟** لا محرّك وسائط هنا: كتابة على القرص
  /// المحلي عبر `SharedPreferences`. وكتابة محلية لم تعد خلال ١٠ث فهي معلّقة
  /// فعلاً لا بطيئة. **والمهلة هنا بلا ضرر** لأن `_savePreferences` يكتب
  /// **كل** المفاتيح في كل مرة، فالكتابة التالية تصلح ما قبلها.
  final SerialOperationQueue _saveQueue = SerialOperationQueue(
    operationTimeout: const Duration(seconds: 10),
  );
  int _restoreGeneration = 0;

  @override
  AppSettings build() {
    ref.onDispose(() {
      _restoreGeneration++;
    });
    Future.microtask(() async {
      if (!ref.mounted) return;
      await _restorePreferences();
    });
    return const AppSettings.defaults().copyWith(
      language: _languageForDevice(),
    );
  }

  void update(AppSettings value) {
    final previous = state;
    state = value;
    _markChangedKeys(previous, value);
    _enqueueSave(() => _savePreferences(value));
  }

  /// Marks the language as a deliberate user preference, so future launches
  /// preserve it instead of consulting the phone language again.
  void selectLanguage(AppLanguage language) {
    state = state.copyWith(language: language);
    _dirtyKeys.add(_languageKey);
    _dirtyKeys.add(_languageSelectedKey);
    _enqueueSave(() => _saveSelectedLanguage(language));
  }

  Future<void> _restorePreferences() async {
    final generation = ++_restoreGeneration;
    final preferences = await SharedPreferences.getInstance();
    if (generation != _restoreGeneration || !ref.mounted) return;
    final stored = preferences.getString(_appearanceKey);
    final storedLanguage = preferences.getString(_languageKey);
    final wasLanguageSelected =
        preferences.getBool(_languageSelectedKey) ?? storedLanguage != null;
    final appearance = AppAppearance.values.firstWhere(
      (candidate) => candidate.name == stored,
      orElse: () => AppAppearance.dark,
    );
    final restored = AppSettings.defaults().copyWith(
      appearance: appearance,
      language: wasLanguageSelected
          ? AppLanguage.values.firstWhere(
              (candidate) => candidate.name == storedLanguage,
              orElse: _languageForDevice,
            )
          : _languageForDevice(),
      autoEnableMicrophone:
          preferences.getBool(_autoEnableMicrophoneKey) ?? true,
      gameVolume: preferences.getInt(_gameVolumeKey) ?? 80,
      voiceVolume: preferences.getInt(_voiceVolumeKey) ?? 80,
      systemVolume: preferences.getInt(_systemVolumeKey) ?? 80,
      showLeaveWarning: preferences.getBool(_showLeaveWarningKey) ?? true,
      allowBackgroundWork:
          preferences.getBool(_allowBackgroundWorkKey) ?? false,
      allowPushNotifications:
          preferences.getBool(_allowPushNotificationsKey) ?? false,
      spokenGameAnnouncements:
          preferences.getBool(_spokenGameAnnouncementsKey) ?? false,
      spokenSpeakerAnnouncements:
          preferences.getBool(_spokenSpeakerAnnouncementsKey) ?? false,
      voiceQuality: VoiceQuality.values.firstWhere(
        (candidate) => candidate.name == preferences.getString(_voiceQualityKey),
        orElse: () => VoiceQuality.high,
      ),
      spatialAudio: preferences.getBool(_spatialAudioKey) ?? false,
      ambientSoundEnabled:
          preferences.getBool(_ambientSoundEnabledKey) ?? false,
      ambientSoundType: AmbientSoundType.values.firstWhere(
        (candidate) =>
            candidate.name == preferences.getString(_ambientSoundTypeKey),
        orElse: () => AmbientSoundType.rain,
      ),
      ambientSoundVolume: preferences.getInt(_ambientSoundVolumeKey) ?? 15,
      ambientSoundAppWide:
          preferences.getBool(_ambientSoundAppWideKey) ?? false,
      voiceBeautifierEnabled:
          preferences.getBool(_voiceBeautifierKey) ?? false,
    );
    if (generation != _restoreGeneration || !ref.mounted) return;
    final current = state;
    state = current.copyWith(
      appearance: _dirtyKeys.contains(_appearanceKey)
          ? current.appearance
          : restored.appearance,
      language: _dirtyKeys.contains(_languageKey) ||
              _dirtyKeys.contains(_languageSelectedKey)
          ? current.language
          : restored.language,
      autoEnableMicrophone: _dirtyKeys.contains(_autoEnableMicrophoneKey)
          ? current.autoEnableMicrophone
          : restored.autoEnableMicrophone,
      gameVolume: _dirtyKeys.contains(_gameVolumeKey)
          ? current.gameVolume
          : restored.gameVolume,
      voiceVolume: _dirtyKeys.contains(_voiceVolumeKey)
          ? current.voiceVolume
          : restored.voiceVolume,
      systemVolume: _dirtyKeys.contains(_systemVolumeKey)
          ? current.systemVolume
          : restored.systemVolume,
      showLeaveWarning: _dirtyKeys.contains(_showLeaveWarningKey)
          ? current.showLeaveWarning
          : restored.showLeaveWarning,
      allowBackgroundWork: _dirtyKeys.contains(_allowBackgroundWorkKey)
          ? current.allowBackgroundWork
          : restored.allowBackgroundWork,
      allowPushNotifications: _dirtyKeys.contains(_allowPushNotificationsKey)
          ? current.allowPushNotifications
          : restored.allowPushNotifications,
      spokenGameAnnouncements:
          _dirtyKeys.contains(_spokenGameAnnouncementsKey)
          ? current.spokenGameAnnouncements
          : restored.spokenGameAnnouncements,
      spokenSpeakerAnnouncements:
          _dirtyKeys.contains(_spokenSpeakerAnnouncementsKey)
          ? current.spokenSpeakerAnnouncements
          : restored.spokenSpeakerAnnouncements,
      voiceQuality: _dirtyKeys.contains(_voiceQualityKey)
          ? current.voiceQuality
          : restored.voiceQuality,
      spatialAudio: _dirtyKeys.contains(_spatialAudioKey)
          ? current.spatialAudio
          : restored.spatialAudio,
      ambientSoundEnabled: _dirtyKeys.contains(_ambientSoundEnabledKey)
          ? current.ambientSoundEnabled
          : restored.ambientSoundEnabled,
      ambientSoundType: _dirtyKeys.contains(_ambientSoundTypeKey)
          ? current.ambientSoundType
          : restored.ambientSoundType,
      ambientSoundVolume: _dirtyKeys.contains(_ambientSoundVolumeKey)
          ? current.ambientSoundVolume
          : restored.ambientSoundVolume,
      ambientSoundAppWide: _dirtyKeys.contains(_ambientSoundAppWideKey)
          ? current.ambientSoundAppWide
          : restored.ambientSoundAppWide,
      voiceBeautifierEnabled: _dirtyKeys.contains(_voiceBeautifierKey)
          ? current.voiceBeautifierEnabled
          : restored.voiceBeautifierEnabled,
    );
  }

  void _markChangedKeys(AppSettings previous, AppSettings next) {
    if (previous.appearance != next.appearance) _dirtyKeys.add(_appearanceKey);
    if (previous.language != next.language) {
      _dirtyKeys.add(_languageKey);
      _dirtyKeys.add(_languageSelectedKey);
    }
    if (previous.autoEnableMicrophone != next.autoEnableMicrophone) {
      _dirtyKeys.add(_autoEnableMicrophoneKey);
    }
    if (previous.gameVolume != next.gameVolume) _dirtyKeys.add(_gameVolumeKey);
    if (previous.voiceVolume != next.voiceVolume) {
      _dirtyKeys.add(_voiceVolumeKey);
    }
    if (previous.systemVolume != next.systemVolume) {
      _dirtyKeys.add(_systemVolumeKey);
    }
    if (previous.showLeaveWarning != next.showLeaveWarning) {
      _dirtyKeys.add(_showLeaveWarningKey);
    }
    if (previous.allowBackgroundWork != next.allowBackgroundWork) {
      _dirtyKeys.add(_allowBackgroundWorkKey);
    }
    if (previous.allowPushNotifications != next.allowPushNotifications) {
      _dirtyKeys.add(_allowPushNotificationsKey);
    }
    if (previous.spokenGameAnnouncements != next.spokenGameAnnouncements) {
      _dirtyKeys.add(_spokenGameAnnouncementsKey);
    }
    if (previous.spokenSpeakerAnnouncements !=
        next.spokenSpeakerAnnouncements) {
      _dirtyKeys.add(_spokenSpeakerAnnouncementsKey);
    }
    if (previous.voiceQuality != next.voiceQuality) {
      _dirtyKeys.add(_voiceQualityKey);
    }
    if (previous.spatialAudio != next.spatialAudio) {
      _dirtyKeys.add(_spatialAudioKey);
    }
    if (previous.ambientSoundEnabled != next.ambientSoundEnabled) {
      _dirtyKeys.add(_ambientSoundEnabledKey);
    }
    if (previous.ambientSoundType != next.ambientSoundType) {
      _dirtyKeys.add(_ambientSoundTypeKey);
    }
    if (previous.ambientSoundVolume != next.ambientSoundVolume) {
      _dirtyKeys.add(_ambientSoundVolumeKey);
    }
    if (previous.ambientSoundAppWide != next.ambientSoundAppWide) {
      _dirtyKeys.add(_ambientSoundAppWideKey);
    }
    if (previous.voiceBeautifierEnabled != next.voiceBeautifierEnabled) {
      _dirtyKeys.add(_voiceBeautifierKey);
    }
  }

  /// يُدسّ الحفظ في الطابور المحدود المهلة. **ولا يرمي مهلةً** — انظر وثيقة
  /// الطابور: المهلة ضمانة استمرار لا حكم على نجاح الكتابة.
  void _enqueueSave(Future<void> Function() operation) {
    unawaited(_saveQueue.run(operation));
  }

  Future<void> _savePreferences(AppSettings settings) async {
    final preferences = await SharedPreferences.getInstance();
    await Future.wait([
      preferences.setString(_appearanceKey, settings.appearance.name),
      preferences.setString(_languageKey, settings.language.name),
      // Persist selection flag so restore doesn't revert to device language.
      if (_dirtyKeys.contains(_languageSelectedKey) ||
          _dirtyKeys.contains(_languageKey))
        preferences.setBool(_languageSelectedKey, true),
      preferences.setBool(
        _autoEnableMicrophoneKey,
        settings.autoEnableMicrophone,
      ),
      preferences.setInt(_gameVolumeKey, settings.gameVolume),
      preferences.setInt(_voiceVolumeKey, settings.voiceVolume),
      preferences.setInt(_systemVolumeKey, settings.systemVolume),
      preferences.setBool(_showLeaveWarningKey, settings.showLeaveWarning),
      preferences.setBool(
        _allowBackgroundWorkKey,
        settings.allowBackgroundWork,
      ),
      preferences.setBool(
        _allowPushNotificationsKey,
        settings.allowPushNotifications,
      ),
      preferences.setBool(
        _spokenGameAnnouncementsKey,
        settings.spokenGameAnnouncements,
      ),
      preferences.setBool(
        _spokenSpeakerAnnouncementsKey,
        settings.spokenSpeakerAnnouncements,
      ),
      preferences.setString(_voiceQualityKey, settings.voiceQuality.name),
      preferences.setBool(_spatialAudioKey, settings.spatialAudio),
      preferences.setBool(_ambientSoundEnabledKey, settings.ambientSoundEnabled),
      preferences.setString(
        _ambientSoundTypeKey,
        settings.ambientSoundType.name,
      ),
      preferences.setInt(_ambientSoundVolumeKey, settings.ambientSoundVolume),
      preferences.setBool(_ambientSoundAppWideKey, settings.ambientSoundAppWide),
      preferences.setBool(_voiceBeautifierKey, settings.voiceBeautifierEnabled),
    ]);
  }

  Future<void> _saveSelectedLanguage(AppLanguage language) async {
    final preferences = await SharedPreferences.getInstance();
    await Future.wait([
      preferences.setString(_languageKey, language.name),
      preferences.setBool(_languageSelectedKey, true),
    ]);
  }

  static AppLanguage _languageForDevice() {
    return switch (PlatformDispatcher.instance.locale.languageCode
        .toLowerCase()) {
      'en' => AppLanguage.english,
      'fr' => AppLanguage.french,
      'es' => AppLanguage.spanish,
      _ => AppLanguage.arabic,
    };
  }
}
