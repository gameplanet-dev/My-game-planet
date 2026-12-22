import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';

import '../../features/rooms/application/active_room_controller.dart';
import '../../features/settings/application/settings_controller.dart';
import '../../shared/models/app_settings.dart';
import '../../shared/models/room.dart';
import '../async/serial_operation_queue.dart';
import '../network/internal_asset_store.dart';

final ambientSoundServiceProvider = Provider<AmbientSoundService>((ref) {
  final service = AmbientSoundService(ref);
  ref.onDispose(service.dispose);
  return service;
});

/// واجهة مجرّدة لمشغّل الصوت البيئي تتيح حقن مشغّل وهمي في اختبارات الوحدة.
@visibleForTesting
abstract interface class AmbientAudioPlayer {
  bool get playing;
  Future<void> setAndroidAudioAttributes(AndroidAudioAttributes attributes);
  Future<void> setLoopMode(LoopMode mode);
  Future<void> setVolume(double volume);
  Future<void> setAsset(String assetPath);
  Future<void> setFilePath(String filePath);
  Future<void> seek(Duration position);
  Future<void> play();
  Future<void> pause();
  Future<void> stop();
  Future<void> dispose();
}

class _JustAudioAmbientPlayer implements AmbientAudioPlayer {
  _JustAudioAmbientPlayer()
    : _player = AudioPlayer(
        // لا نعبث بسمات جلسة الصوت العالمية الخاصة بـ Agora، ولا نوقف التشغيل
        // بصمت إن رفضت AudioSession أخذ التركيز أثناء TalkBack أو المكالمة.
        androidApplyAudioAttributes: false,
        handleAudioSessionActivation: false,
      );

  final AudioPlayer _player;

  @override
  bool get playing => _player.playing;

  @override
  Future<void> setAndroidAudioAttributes(AndroidAudioAttributes attributes) =>
      _player.setAndroidAudioAttributes(attributes);

  @override
  Future<void> setLoopMode(LoopMode mode) => _player.setLoopMode(mode);

  @override
  Future<void> setVolume(double volume) => _player.setVolume(volume);

  @override
  Future<void> setAsset(String assetPath) => _player.setAsset(assetPath);

  @override
  Future<void> setFilePath(String filePath) => _player.setFilePath(filePath);

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() => _player.dispose();
}

/// خدمة تشغيل المؤثرات الصوتية الطبيعية في الخلفية (نار، مطر، غابة، قرية).
/// تدعم التكرار السلس غير الملحوظ، وتتوقف تلقائياً عند بدء المباريات
/// في غرف الألعاب لمنع التشويش على أصوات اللعب التنافسية.
class AmbientSoundService {
  AmbientSoundService(
    this._ref, {
    @visibleForTesting AmbientAudioPlayer Function()? playerFactory,
    @visibleForTesting InternalAssetStore? assetStore,
  }) : _loopPlayer = (playerFactory ?? _defaultPlayerFactory)(),
       _previewPlayer = (playerFactory ?? _defaultPlayerFactory)(),
       _assetStore = assetStore ?? InternalAssetStore() {
    _init();
  }

  static AmbientAudioPlayer _defaultPlayerFactory() => _JustAudioAmbientPlayer();

  static const _ambientAudioAttributes = AndroidAudioAttributes(
    contentType: AndroidAudioContentType.music,
    usage: AndroidAudioUsage.game,
  );

  final Ref _ref;
  final AmbientAudioPlayer _loopPlayer;
  final AmbientAudioPlayer _previewPlayer;
  final InternalAssetStore _assetStore;
  final SerialOperationQueue _operationQueue = SerialOperationQueue(
    operationTimeout: const Duration(seconds: 10),
  );
  late final Future<void> _audioAttributesFuture;

  bool _isDisposed = false;
  AmbientSoundType? _previewingSound;
  bool _previewLoaded = false;
  int _previewGeneration = 0;
  int _syncGeneration = 0;
  AppSettings? _currentSettings;
  Room? _currentRoom;
  String? _currentlyPlayingLoopAsset;
  double? _appliedLoopVolume;
  bool _loopPaused = false;

  final _previewStateController =
      StreamController<AmbientSoundType?>.broadcast();
  Stream<AmbientSoundType?> get previewStateStream =>
      _previewStateController.stream;
  AmbientSoundType? get previewingSound => _previewingSound;

  void _init() {
    _audioAttributesFuture = _configureAudioPlayers();

    _ref.listen<AppSettings>(settingsControllerProvider, (prev, next) {
      _currentSettings = next;
      _syncPlayback();
    }, fireImmediately: true);

    _ref.listen<Room?>(activeRoomControllerProvider, (prev, next) {
      _currentRoom = next;
      _syncPlayback();
    }, fireImmediately: true);
  }

  Future<void> _configureAudioPlayers() async {
    try {
      await Future.wait([
        _loopPlayer.setAndroidAudioAttributes(_ambientAudioAttributes),
        _previewPlayer.setAndroidAudioAttributes(_ambientAudioAttributes),
      ]);
    } catch (_) {
      // المنصات غير Android أو مشغلات الاختبار قد لا تدعم سمات Android.
    }
  }

  Future<void> _setPlayerSource(
    AmbientAudioPlayer player,
    String assetPath,
  ) async {
    String? localPath;
    try {
      localPath = await _assetStore.resolveLocalPath(assetPath);
    } catch (_) {
      localPath = null;
    }
    if (localPath != null) {
      await player.setFilePath(localPath);
    } else {
      await player.setAsset(assetPath);
    }
  }

  /// مسار كل نوع داخل الحزمة.
  ///
  /// **تحذير (١):** هذا المسار يُستخدم أيضاً مفتاحاً في مخزن الأصول الداخلية
  /// (`InternalAssetStore.resolveLocalPath`) وفي مانيفست الخادم الذي يبنيه
  /// `tools/publish_internal_assets.ps1`. فتغيير اسم ملف قائم يكسر الملفات
  /// المنزّلة عند المستخدمين القدامى، ويلزمه تحديث المانيفست لا الحزمة فقط.
  ///
  /// **تحذير (٢):** غياب ملف عن الحزمة لا يظهر خطأً عند البناء — تنجح `setAsset`
  /// ثم تفشل القراءة وقت التشغيل، ويُبتلع الخطأ في `catch` أدناه فيصير العطل
  /// «صمتاً» لا رسالة. ولذلك يقابل كل مسار هنا ملفٌّ فعلي في
  /// `assets/audio/ambient/` ويقيسه اختبار العقد.
  static String assetFor(AmbientSoundType type) => switch (type) {
    AmbientSoundType.campfire => 'assets/audio/ambient/campfire.wav',
    AmbientSoundType.rain => 'assets/audio/ambient/gentle_rain.wav',
    AmbientSoundType.forest => 'assets/audio/ambient/night_forest.wav',
    AmbientSoundType.village => 'assets/audio/ambient/day_village_birds.ogg',
  };

  Future<void> startPreview(AmbientSoundType type, {int? volume}) async {
    if (_isDisposed) return;
    _previewingSound = type;
    final previewGen = ++_previewGeneration;
    ++_syncGeneration;
    _previewStateController.add(type);

    return _operationQueue.run(() async {
      if (_isDisposed ||
          previewGen != _previewGeneration ||
          _previewingSound != type) {
        return;
      }

      try {
        await _audioAttributesFuture;
        if (_isDisposed ||
            previewGen != _previewGeneration ||
            _previewingSound != type) {
          return;
        }

        if (_loopPlayer.playing) {
          await _loopPlayer.pause();
          _loopPaused = true;
        }

        final vol =
            ((volume ?? _currentSettings?.ambientSoundVolume ?? 15) / 100.0)
                .clamp(0.0, 1.0);
        await _previewPlayer.stop();
        await _previewPlayer.setLoopMode(LoopMode.one);
        await _previewPlayer.setVolume(vol);
        await _setPlayerSource(_previewPlayer, assetFor(type));
        if (_isDisposed ||
            previewGen != _previewGeneration ||
            _previewingSound != type) {
          return;
        }
        await _previewPlayer.seek(Duration.zero);
        _previewLoaded = true;
        unawaited(
          _previewPlayer.play().catchError((_) {
            _previewLoaded = false;
          }),
        );
      } on PlayerException {
        _previewLoaded = false;
      } on PlayerInterruptedException {
        _previewLoaded = false;
      } catch (_) {
        _previewLoaded = false;
      }
    });
  }

  Future<void> updatePreviewVolume(int volume) async {
    if (_isDisposed || _previewingSound == null) return;
    return _operationQueue.run(() async {
      if (_isDisposed || _previewingSound == null) return;
      try {
        final vol = (volume / 100.0).clamp(0.0, 1.0);
        await _previewPlayer.setVolume(vol);
      } catch (_) {
        // ضبط الصوت عملية ثانوية.
      }
    });
  }

  Future<void> stopPreview() async {
    if (_isDisposed) return;
    final hadPreview =
        _previewingSound != null || _previewLoaded || _previewPlayer.playing;
    _previewingSound = null;
    ++_previewGeneration;
    final syncGen = ++_syncGeneration;
    _previewStateController.add(null);

    return _operationQueue.run(() async {
      if (_isDisposed) return;
      if (hadPreview || _previewLoaded || _previewPlayer.playing) {
        try {
          await _previewPlayer.stop();
        } catch (_) {
          // إيقاف المشغل عملية غير حرجة.
        }
        _previewLoaded = false;
      }
      await _applyPlaybackStateLocked(syncGen);
    });
  }

  void _syncPlayback() {
    if (_isDisposed) return;
    final syncGen = ++_syncGeneration;
    unawaited(_operationQueue.run(() => _applyPlaybackStateLocked(syncGen)));
  }

  Future<void> _applyPlaybackStateLocked(int syncGen) async {
    if (_isDisposed || syncGen != _syncGeneration) return;
    if (_previewingSound != null) return;

    final settings = _currentSettings;
    if (settings == null) return;

    final isEnabled = settings.ambientSoundEnabled;
    final isGamePlaying = _currentRoom?.isGameActive == true;
    final isAllowedByScope =
        settings.ambientSoundAppWide || _currentRoom != null;

    final shouldPlay = isEnabled && !isGamePlaying && isAllowedByScope;

    try {
      if (!shouldPlay) {
        if (_loopPlayer.playing ||
            _currentlyPlayingLoopAsset != null ||
            _loopPaused) {
          await _loopPlayer.stop();
          _currentlyPlayingLoopAsset = null;
          _appliedLoopVolume = null;
          _loopPaused = false;
        }
        return;
      }

      final asset = assetFor(settings.ambientSoundType);
      final targetVolume = (settings.ambientSoundVolume / 100.0).clamp(
        0.0,
        1.0,
      );

      if (_currentlyPlayingLoopAsset == asset && _loopPlayer.playing) {
        if (_appliedLoopVolume == null ||
            (_appliedLoopVolume! - targetVolume).abs() > 0.001) {
          await _loopPlayer.setVolume(targetVolume);
          _appliedLoopVolume = targetVolume;
        }
        return;
      }

      await _audioAttributesFuture;
      if (_isDisposed || syncGen != _syncGeneration || _previewingSound != null) {
        return;
      }

      if (_currentlyPlayingLoopAsset == asset && _loopPaused) {
        if (_appliedLoopVolume == null ||
            (_appliedLoopVolume! - targetVolume).abs() > 0.001) {
          await _loopPlayer.setVolume(targetVolume);
          _appliedLoopVolume = targetVolume;
        }
        _loopPaused = false;
        unawaited(
          _loopPlayer.play().catchError((_) {
            _currentlyPlayingLoopAsset = null;
            _loopPaused = false;
          }),
        );
        return;
      }

      _currentlyPlayingLoopAsset = null;
      _appliedLoopVolume = null;
      _loopPaused = false;

      await _loopPlayer.stop();
      await _loopPlayer.setLoopMode(LoopMode.one);
      await _loopPlayer.setVolume(targetVolume);
      await _setPlayerSource(_loopPlayer, asset);
      if (_isDisposed || syncGen != _syncGeneration || _previewingSound != null) {
        return;
      }
      await _loopPlayer.seek(Duration.zero);
      _currentlyPlayingLoopAsset = asset;
      _appliedLoopVolume = targetVolume;
      _loopPaused = false;
      unawaited(
        _loopPlayer.play().catchError((_) {
          _currentlyPlayingLoopAsset = null;
          _loopPaused = false;
        }),
      );
    } on PlayerException {
      _currentlyPlayingLoopAsset = null;
      _loopPaused = false;
    } on PlayerInterruptedException {
      _currentlyPlayingLoopAsset = null;
      _loopPaused = false;
    } catch (_) {
      _currentlyPlayingLoopAsset = null;
      _loopPaused = false;
    }
  }

  Future<void> pauseForBackground() async {
    if (_isDisposed) return;
    ++_syncGeneration;
    return _operationQueue.run(() async {
      if (_isDisposed) return;
      try {
        if (_loopPlayer.playing) {
          await _loopPlayer.pause();
          _loopPaused = true;
        }
        if (_previewPlayer.playing) {
          await _previewPlayer.pause();
        }
      } catch (_) {
        // إيقاف مؤقت للخلفية غير حرج.
      }
    });
  }

  void resumeFromBackground() {
    if (_isDisposed) return;
    _syncPlayback();
  }

  /// ينتظر إتمام العمليات المعلّقة — للاستخدام في الاختبارات فقط.
  @visibleForTesting
  Future<void> flushPendingForTest() => _operationQueue.pending;

  Future<void> dispose() async {
    if (_isDisposed) return;
    _isDisposed = true;
    _previewingSound = null;
    _previewLoaded = false;
    _currentlyPlayingLoopAsset = null;
    _loopPaused = false;
    ++_previewGeneration;
    ++_syncGeneration;
    try {
      await _previewStateController.close();
    } catch (_) {
      // إغلاق stream controller.
    }
    try {
      await Future.wait([_loopPlayer.dispose(), _previewPlayer.dispose()]);
    } catch (_) {
      // التخلص من المشغلات.
    }
  }
}
