import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final systemAudioServiceProvider = Provider<SystemAudioService>((ref) {
  final service = SystemAudioService.instance;
  return service;
});

class CallAudioState {
  const CallAudioState({
    required this.audioMode,
    required this.inCallMode,
    required this.inCommunicationMode,
    required this.hasCommunicationCapture,
    required this.activeRecordingCount,
  });

  factory CallAudioState.fromMap(Map<Object?, Object?> map) => CallAudioState(
    audioMode: (map['audioMode'] as num?)?.toInt() ?? 0,
    inCallMode: map['inCallMode'] == true,
    inCommunicationMode: map['inCommunicationMode'] == true,
    hasCommunicationCapture: map['hasCommunicationCapture'] == true,
    activeRecordingCount: (map['activeRecordingCount'] as num?)?.toInt() ?? 0,
  );

  final int audioMode;
  final bool inCallMode;
  final bool inCommunicationMode;
  final bool hasCommunicationCapture;
  final int activeRecordingCount;
}

/// خدمة الربط مع عتاد صوت هاتف أندرويد الحقيقي (STREAM_MUSIC).
///
/// تتحكم مباشرة في مستوى صوت الوسائط والمؤثرات الفيزيائي للهاتف،
/// وترصد التغييرات القادمة من أزرار الصوت الجانبية للهاتف لمزامنتها
/// مع واجهة التطبيق في جزء من الثانية دون أي انقطاع.
class SystemAudioService {
  SystemAudioService._() {
    _initChannel();
  }

  static final SystemAudioService instance = SystemAudioService._();

  static const MethodChannel _channel = MethodChannel('gameplanet/system_audio');

  final StreamController<int> _volumeChangedController =
      StreamController<int>.broadcast();
  final StreamController<CallAudioState> _callAudioStateController =
      StreamController<CallAudioState>.broadcast();

  Stream<int> get onVolumeChanged => _volumeChangedController.stream;
  Stream<CallAudioState> get onCallAudioStateChanged =>
      _callAudioStateController.stream;

  int? _lastReportedVolume;
  int? get lastReportedVolume => _lastReportedVolume;

  int? _lastSetVolume;
  bool _isSettingHardware = false;

  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  void _initChannel() {
    if (!isSupported) return;

    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onVolumeChanged') {
        final raw = call.arguments;
        final volume = raw is int
            ? raw
            : (raw is Map ? (raw['volume'] as int?) : null);
        if (volume != null) {
          _lastReportedVolume = volume;
          if (!_isSettingHardware || _lastSetVolume != volume) {
            _volumeChangedController.add(volume);
          }
        }
      } else if (call.method == 'onCallAudioStateChanged') {
        final raw = call.arguments;
        if (raw is Map<Object?, Object?>) {
          _callAudioStateController.add(CallAudioState.fromMap(raw));
        }
      }
    });
  }

  /// قراءة حالة وضع المكالمات من AudioManager (بدون READ_PHONE_STATE).
  Future<CallAudioState?> getCallAudioState() async {
    if (!isSupported) return null;
    try {
      final raw = await _channel.invokeMapMethod<Object?, Object?>(
        'getCallAudioState',
      );
      if (raw == null) return null;
      return CallAudioState.fromMap(raw);
    } catch (_) {
      return null;
    }
  }

  /// قراءة مستوى صوت الوسائط الفعلي للهاتف (نسبة مئوية 0..100).
  Future<int?> getMediaVolume() async {
    if (!isSupported) return null;
    try {
      final result = await _channel.invokeMethod<int>('getMediaVolume');
      if (result != null) {
        _lastReportedVolume = result;
      }
      return result;
    } catch (_) {
      return null;
    }
  }

  /// ضبط مستوى صوت الوسائط الفعلي للهاتف الحقيقي (نسبة مئوية 0..100).
  Future<int?> setMediaVolume(int percentage, {bool showUI = false}) async {
    final clamped = percentage.clamp(0, 100);
    if (!isSupported) {
      _lastReportedVolume = clamped;
      return clamped;
    }
    try {
      _isSettingHardware = true;
      _lastSetVolume = clamped;
      final result = await _channel.invokeMethod<int>('setMediaVolume', {
        'volume': clamped,
        'showUI': showUI,
      });
      if (result != null) {
        _lastReportedVolume = result;
      }
      return result ?? clamped;
    } catch (_) {
      return clamped;
    } finally {
      // نافذة أمان قصيرة لتفادي الارتداد من مراقب نظام التشغيل
      Future<void>.delayed(const Duration(milliseconds: 250), () {
        _isSettingHardware = false;
      });
    }
  }

  void dispose() {
    _volumeChangedController.close();
  }
}
