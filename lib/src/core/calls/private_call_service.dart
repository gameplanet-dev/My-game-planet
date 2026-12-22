import 'dart:async';
import 'dart:convert';

import 'package:audio_session/audio_session.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:permission_handler/permission_handler.dart';

/// محرك الصوت P2P لمكالمات GamePlanet الخاصة عبر `flutter_webrtc`.
///
/// يعتمد Non-Trickle ICE مع خوادم STUN مجانية لتجميع مرشّحي الشبكة داخل
/// وثيقة واحدة (`voiceCalls/{callId}`) دون أي خادم إضافي أو مجموعات فرعية.
class PrivateCallService {
  RTCPeerConnection? _peerConnection;
  MediaStream? _localStream;
  RTCDataChannel? _controlChannel;
  Completer<void>? _iceGatheringCompleter;
  bool _connectedFired = false;
  bool _disposing = false;

  static const Map<String, dynamic> _rtcConfig = <String, dynamic>{
    'iceServers': <Map<String, dynamic>>[
      <String, dynamic>{
        'urls': <String>[
          'stun:stun.l.google.com:19302',
          'stun:stun1.l.google.com:19302',
          'stun:stun2.l.google.com:19302',
        ],
      },
    ],
    'sdpSemantics': 'unified-plan',
  };

  static const Map<String, dynamic> _audioConstraints = <String, dynamic>{
    'audio': <String, dynamic>{
      'echoCancellation': true,
      'noiseSuppression': true,
      'autoGainControl': true,
    },
    'video': false,
  };

  Future<void> _ensureMicAndAudioSession() async {
    var status = await Permission.microphone.status;
    if (!status.isGranted) {
      status = await Permission.microphone.request();
    }
    if (!status.isGranted) {
      throw StateError('يرجى السماح بالميكروفون');
    }
    try {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.speech());
      await session.setActive(true);
    } catch (_) {}
  }

  Future<String> startAsCaller({
    required void Function() onPeerConnected,
    required void Function() onPeerHangup,
    required void Function() onConnectionFailed,
  }) async {
    await disposeCall();
    _disposing = false;
    _connectedFired = false;

    await _ensureMicAndAudioSession();
    final pc = await createPeerConnection(_rtcConfig);
    _peerConnection = pc;
    _wireConnectionCallbacks(
      pc,
      onPeerConnected: onPeerConnected,
      onPeerHangup: onPeerHangup,
      onConnectionFailed: onConnectionFailed,
    );

    final stream = await navigator.mediaDevices.getUserMedia(_audioConstraints);
    _localStream = stream;
    for (final track in stream.getAudioTracks()) {
      await pc.addTrack(track, stream);
    }

    final channel = await pc.createDataChannel(
      'control',
      RTCDataChannelInit()..ordered = true,
    );
    _wireDataChannel(channel, onPeerHangup: onPeerHangup);

    final gatherWaiter = Completer<void>();
    _iceGatheringCompleter = gatherWaiter;
    final offer = await pc.createOffer(<String, dynamic>{
      'offerToReceiveAudio': 1,
      'offerToReceiveVideo': 0,
    });
    await pc.setLocalDescription(offer);
    await _waitForIceGathering(pc, gatherWaiter);

    final completeLocal = await pc.getLocalDescription();
    final sdp = completeLocal?.sdp ?? offer.sdp ?? '';
    if (sdp.isEmpty) {
      throw StateError('تعذر إنشاء اتصال المكالمة.');
    }
    await applySpeakerphone(false);
    return sdp;
  }

  Future<void> applyAnswerSdp(String answerSdp) async {
    final pc = _peerConnection;
    if (pc == null || answerSdp.trim().isEmpty) return;
    await pc.setRemoteDescription(
      RTCSessionDescription(answerSdp, 'answer'),
    );
  }

  Future<String> acceptOfferAsCallee({
    required String offerSdp,
    required void Function() onPeerConnected,
    required void Function() onPeerHangup,
    required void Function() onConnectionFailed,
  }) async {
    await disposeCall();
    _disposing = false;
    _connectedFired = false;

    await _ensureMicAndAudioSession();
    final pc = await createPeerConnection(_rtcConfig);
    _peerConnection = pc;
    _wireConnectionCallbacks(
      pc,
      onPeerConnected: onPeerConnected,
      onPeerHangup: onPeerHangup,
      onConnectionFailed: onConnectionFailed,
    );

    final stream = await navigator.mediaDevices.getUserMedia(_audioConstraints);
    _localStream = stream;
    for (final track in stream.getAudioTracks()) {
      await pc.addTrack(track, stream);
    }

    await pc.setRemoteDescription(RTCSessionDescription(offerSdp, 'offer'));

    final gatherWaiter = Completer<void>();
    _iceGatheringCompleter = gatherWaiter;
    final answer = await pc.createAnswer(<String, dynamic>{
      'offerToReceiveAudio': 1,
      'offerToReceiveVideo': 0,
    });
    await pc.setLocalDescription(answer);
    await _waitForIceGathering(pc, gatherWaiter);

    final completeLocal = await pc.getLocalDescription();
    final sdp = completeLocal?.sdp ?? answer.sdp ?? '';
    if (sdp.isEmpty) {
      throw StateError('تعذر قبول اتصال المكالمة.');
    }
    await applySpeakerphone(false);
    return sdp;
  }

  void _wireConnectionCallbacks(
    RTCPeerConnection pc, {
    required void Function() onPeerConnected,
    required void Function() onPeerHangup,
    required void Function() onConnectionFailed,
  }) {
    pc.onIceGatheringState = (state) {
      if (state == RTCIceGatheringState.RTCIceGatheringStateComplete) {
        final pending = _iceGatheringCompleter;
        if (pending != null && !pending.isCompleted) {
          pending.complete();
        }
      }
    };

    pc.onIceCandidate = (candidate) {
      final raw = candidate.candidate ?? '';
      if (raw.contains('typ srflx')) {
        // أول ما يظهر مرشّح STUN الخارجي يكفي غالباً لاختصار زمن الانتظار بعد 350ms.
        Future<void>.delayed(const Duration(milliseconds: 350), () {
          final pending = _iceGatheringCompleter;
          if (pending != null && !pending.isCompleted) {
            pending.complete();
          }
        });
      }
    };

    pc.onDataChannel = (channel) {
      _wireDataChannel(channel, onPeerHangup: onPeerHangup);
    };

    void handleState({
      RTCPeerConnectionState? pcState,
      RTCIceConnectionState? iceState,
    }) {
      if (_disposing) return;
      final connected =
          pcState == RTCPeerConnectionState.RTCPeerConnectionStateConnected ||
          iceState == RTCIceConnectionState.RTCIceConnectionStateConnected;
      if (connected && !_connectedFired) {
        _connectedFired = true;
        onPeerConnected();
        return;
      }
      final failed =
          pcState == RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
          pcState == RTCPeerConnectionState.RTCPeerConnectionStateClosed ||
          iceState == RTCIceConnectionState.RTCIceConnectionStateFailed ||
          iceState == RTCIceConnectionState.RTCIceConnectionStateClosed;
      if (failed) {
        onConnectionFailed();
      }
    }

    pc.onConnectionState = (state) => handleState(pcState: state);
    pc.onIceConnectionState = (state) => handleState(iceState: state);
  }

  void _wireDataChannel(
    RTCDataChannel channel, {
    required void Function() onPeerHangup,
  }) {
    _controlChannel = channel;
    channel.onMessage = (message) {
      if (_disposing) return;
      try {
        final parsed = jsonDecode(message.text);
        if (parsed is Map && parsed['type'] == 'hangup') {
          onPeerHangup();
        }
      } catch (_) {}
    };
  }

  Future<void> _waitForIceGathering(
    RTCPeerConnection pc,
    Completer<void> completer,
  ) async {
    final current = pc.iceGatheringState;
    if (current == RTCIceGatheringState.RTCIceGatheringStateComplete) {
      if (!completer.isCompleted) completer.complete();
      return;
    }
    await completer.future.timeout(
      const Duration(milliseconds: 1800),
      onTimeout: () {},
    );
  }

  Future<void> setMicrophoneMuted(bool muted) async {
    final stream = _localStream;
    if (stream == null) return;
    for (final track in stream.getAudioTracks()) {
      track.enabled = !muted;
      try {
        await Helper.setMicrophoneMute(muted, track);
      } catch (_) {}
    }
  }

  Future<void> applySpeakerphone(bool speakerOn) async {
    try {
      if (speakerOn) {
        await Helper.setSpeakerphoneOn(true);
      } else {
        await Helper.setSpeakerphoneOn(false);
        await Helper.setSpeakerphoneOnButPreferBluetooth();
      }
    } catch (_) {}
  }

  Future<bool> sendHangupControl() async {
    final channel = _controlChannel;
    if (channel == null ||
        channel.state != RTCDataChannelState.RTCDataChannelOpen) {
      return false;
    }
    try {
      await channel.send(
        RTCDataChannelMessage(jsonEncode({'type': 'hangup'})),
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> disposeCall() async {
    _disposing = true;
    final pendingGather = _iceGatheringCompleter;
    _iceGatheringCompleter = null;
    if (pendingGather != null && !pendingGather.isCompleted) {
      pendingGather.complete();
    }

    final channel = _controlChannel;
    _controlChannel = null;
    if (channel != null) {
      try {
        await channel.close();
      } catch (_) {}
    }

    final stream = _localStream;
    _localStream = null;
    if (stream != null) {
      for (final track in stream.getTracks()) {
        try {
          await track.stop();
        } catch (_) {}
      }
      try {
        await stream.dispose();
      } catch (_) {}
    }

    final pc = _peerConnection;
    _peerConnection = null;
    if (pc != null) {
      try {
        await pc.close();
      } catch (_) {}
      try {
        await pc.dispose();
      } catch (_) {}
    }

    try {
      final session = await AudioSession.instance;
      await session.setActive(false);
    } catch (_) {}
    _connectedFired = false;
  }
}
