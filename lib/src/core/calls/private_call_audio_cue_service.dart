import 'dart:async';

import 'package:just_audio/just_audio.dart';

/// مشغل نغمات المكالمة الصوتية الخاصة (نغمة الرنين الوارد، نغمة الاتصال الصادر،
/// ونغمة إنهاء المكالمة) بمسار منفصل عن مؤثرات الغرف والألعاب.
class PrivateCallAudioCueService {
  AudioPlayer? _loopPlayer;
  AudioPlayer? _cuePlayer;
  int _playGeneration = 0;

  Future<void> startIncomingRingtone() async {
    await _startLoopAsset('assets/audio/system/call_ringtone.wav');
  }

  Future<void> startOutgoingRingback() async {
    await _startLoopAsset('assets/audio/system/call_ringback.wav');
  }

  Future<void> _startLoopAsset(String assetPath) async {
    final generation = ++_playGeneration;
    await _stopLoopOnly();
    if (generation != _playGeneration) return;
    try {
      final player = AudioPlayer();
      _loopPlayer = player;
      await player.setAsset(assetPath);
      if (generation != _playGeneration) {
        await player.dispose();
        return;
      }
      await player.setLoopMode(LoopMode.one);
      await player.setVolume(0.85);
      unawaited(player.play().catchError((_) {}));
    } catch (_) {}
  }

  Future<void> stopRinging() async {
    ++_playGeneration;
    await _stopLoopOnly();
  }

  Future<void> _stopLoopOnly() async {
    final player = _loopPlayer;
    _loopPlayer = null;
    if (player == null) return;
    try {
      await player.stop();
    } catch (_) {}
    try {
      await player.dispose();
    } catch (_) {}
  }

  Future<void> playCallConnected() =>
      _playCueAsset('assets/audio/system/call_connected.wav', volume: 0.72);

  Future<void> playCallEnded() =>
      _playCueAsset('assets/audio/system/call_ended.wav', volume: 0.85);

  Future<void> _playCueAsset(String assetPath, {double volume = 0.85}) async {
    await stopRinging();
    try {
      await _cuePlayer?.dispose();
    } catch (_) {}
    try {
      final player = AudioPlayer();
      _cuePlayer = player;
      await player.setAsset(assetPath);
      await player.setVolume(volume);
      unawaited(player.play().catchError((_) {}));
    } catch (_) {}
  }

  Future<void> dispose() async {
    await stopRinging();
    final cue = _cuePlayer;
    _cuePlayer = null;
    if (cue != null) {
      try {
        await cue.dispose();
      } catch (_) {}
    }
  }
}
