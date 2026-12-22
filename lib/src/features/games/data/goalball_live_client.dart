import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/io.dart';

import '../../../shared/models/goalball_match.dart';
import '../../../shared/models/room.dart';
import 'goalball_local_engine.dart';

final goalballLiveClientProvider = Provider<GoalballLiveClient>((ref) {
  final client = GoalballLiveClient();
  ref.onDispose(client.dispose);
  return client;
});

class GoalballLiveEvent {
  const GoalballLiveEvent({required this.type, required this.data});

  final String type;
  final Map<String, dynamic> data;
}

/// قناة اللعبة السريعة: تدير اللعب الفردي ضد البوت محلياً (أوفلاين) دون أي استهلاك
/// للخادم ما دام المالك وحده في الغرفة، وتنتقل تلقائياً إلى Durable Object عند وجود
/// لاعبين بشريين أو متفرّجين.
class GoalballLiveClient {
  static const _endpoint = String.fromEnvironment(
    'GOALBALL_ENDPOINT',
    defaultValue:
        'wss://gameplanet-agora-token.oussamma6767.workers.dev/v1/goalball',
  );
  static const int _thrownAckThrottleMs = 30000;

  final _events = StreamController<GoalballLiveEvent>.broadcast();
  final _matches = StreamController<GoalballMatch?>.broadcast();
  final _pendingControlMessages = <Map<String, Object>>[];
  IOWebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  Timer? _reconnectTimer;
  Timer? _pendingOnlineUpgradeTimer;
  Timer? _pendingOfflineDropTimer;
  GoalballLocalEngine? _localEngine;
  bool _localMode = false;
  bool _handoffInProgress = false;
  Room? _pendingOnlineRoom;
  String? _roomId;
  Room? _room;
  GoalballMatch? _current;
  bool _manualDisconnect = false;
  bool _isConnecting = false;
  int _reconnectAttempts = 0;
  int _lastThrownAckSentAtMs = 0;

  Stream<GoalballLiveEvent> get events => _events.stream;
  Stream<GoalballMatch?> get matches => _matches.stream;
  GoalballMatch? get current => _current;
  bool get isLocalMode => _localMode;

  /// تكون الغرفة مؤهّلة للتشغيل المحلّي الأوفلاين متى لم يضمّ أعضاء الغرفة
  /// أيّ بشر إضافيين أو متفرّجين (لاعب بشري واحد أو أقل بدون مستمعين).
  static bool isSoloEligibleRoom(Room room) {
    final humansAndListeners = room.members.where((member) => !member.isBot);
    return humansAndListeners.length <= 1;
  }

  Future<void> connect({required Room room}) async {
    _manualDisconnect = false;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    if (_roomId == room.id && (_localMode || _channel != null)) {
      await syncRoom(room);
      return;
    }
    await _closeSocketOnly();
    _teardownLocalEngine();
    _roomId = room.id;
    _room = room;
    if (isSoloEligibleRoom(room)) {
      _enterLocalMode(room);
      return;
    }
    await _openConnection(room);
  }

  /// يزامن وضع الاتصال مع تغيّر أعضاء الغرفة (دخول أو خروج لاعب/متفرّج).
  Future<void> syncRoom(Room room) async {
    if (_roomId != room.id) return;
    _room = room;
    final soloEligible = isSoloEligibleRoom(room);
    if (_localMode) {
      if (soloEligible) {
        _pendingOnlineRoom = null;
        return;
      }
      if (_handoffInProgress) {
        _pendingOnlineRoom = room;
        return;
      }
      if (_localEngine?.isThrowInFlight == true) {
        // رمية سريعة قيد الطيران (<1ث): نستكملها محلياً ثم نرحّل فوراً للخادم.
        _pendingOnlineRoom = room;
        return;
      }
      await _performOnlineHandoff(room);
      return;
    }

    if (soloEligible && _current?.isLive != true && !_isConnecting) {
      _pendingOfflineDropTimer?.cancel();
      _pendingOfflineDropTimer = null;
      await _closeSocketOnly();
      _enterLocalMode(room);
    }
  }

  void _enterLocalMode(Room room) {
    _teardownLocalEngine();
    _localMode = true;
    _handoffInProgress = false;
    _pendingOnlineRoom = null;
    _pendingOfflineDropTimer?.cancel();
    _pendingOfflineDropTimer = null;
    _roomId = room.id;
    _room = room;
    _reconnectAttempts = 0;
    _lastThrownAckSentAtMs = 0;
    _localEngine = GoalballLocalEngine(
      roomId: room.id,
      onEmit: _handleLocalEngineEvent,
    );
    _localEngine!.emitSnapshot();
  }

  void _teardownLocalEngine() {
    _pendingOnlineUpgradeTimer?.cancel();
    _pendingOnlineUpgradeTimer = null;
    _pendingOfflineDropTimer?.cancel();
    _pendingOfflineDropTimer = null;
    _handoffInProgress = false;
    _localEngine?.dispose();
    _localEngine = null;
    _localMode = false;
    _pendingOnlineRoom = null;
  }

  Future<void> _performOnlineHandoff(Room targetRoom) async {
    final engine = _localEngine;
    if (!_localMode || engine == null || _handoffInProgress) return;
    if (engine.isThrowInFlight) {
      _pendingOnlineRoom = targetRoom;
      return;
    }
    final snapshot = engine.suspendForHandoff();
    if (snapshot == null) {
      _pendingOnlineRoom = null;
      _teardownLocalEngine();
      await _openConnection(targetRoom);
      return;
    }

    _handoffInProgress = true;
    _pendingOnlineRoom = null;
    _pendingControlMessages.removeWhere((m) => m['type'] == 'adoptLocalMatch');
    _pendingControlMessages.add(<String, Object>{
      'type': 'adoptLocalMatch',
      for (final entry in snapshot.entries)
        if (entry.value != null) entry.key: entry.value!,
    });

    try {
      await _openConnection(targetRoom);
    } catch (_) {
      _pendingControlMessages.removeWhere((m) => m['type'] == 'adoptLocalMatch');
      _handoffInProgress = false;
      if (_localMode && identical(_localEngine, engine)) {
        engine.resumeFromHandoff();
      }
    }
  }

  void _handleLocalEngineEvent(GoalballLiveEvent event, GoalballMatch match) {
    _current = match;
    if (!_matches.isClosed) _matches.add(match);
    if (!_events.isClosed) _events.add(event);

    final pendingRoom = _pendingOnlineRoom;
    if (pendingRoom == null || _handoffInProgress) return;

    if ((event.type == 'blocked' ||
            event.type == 'goal' ||
            event.type == 'paused') &&
        _localEngine?.isLive == true &&
        _localEngine?.isThrowInFlight != true) {
      _pendingOnlineRoom = null;
      unawaited(_performOnlineHandoff(pendingRoom));
      return;
    }

    if ((event.type == 'stopped' || event.type == 'finished') &&
        !(_localEngine?.isLive ?? false)) {
      _pendingOnlineRoom = null;
      _pendingOnlineUpgradeTimer?.cancel();
      // تأجيل بسيط عند الانتهاء ليُعرض حوار النتيجة بلقطة المباراة المنتهية أولاً.
      final delay = event.type == 'finished'
          ? const Duration(milliseconds: 1200)
          : Duration.zero;
      _pendingOnlineUpgradeTimer = Timer(delay, () {
        if (_manualDisconnect || _roomId != pendingRoom.id) return;
        if (isSoloEligibleRoom(_room ?? pendingRoom)) return;
        unawaited(_performOnlineHandoff(pendingRoom));
      });
    }
  }

  Future<void> _closeSocketOnly() async {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    await _subscription?.cancel();
    _subscription = null;
    await _channel?.sink.close();
    _channel = null;
  }

  Future<void> _openConnection(Room room) async {
    if (_isConnecting) return;
    _isConnecting = true;
    try {
      var token = await FirebaseAuth.instance.currentUser?.getIdToken(false);
      if (token == null || token.isEmpty) {
        token = await FirebaseAuth.instance.currentUser?.getIdToken(true);
      }
      if (token == null || token.isEmpty) {
        throw const GoalballLiveException('انتهت جلسة تسجيل الدخول.');
      }
      final baseUri = Uri.parse('$_endpoint/${room.id}');
      final uri = baseUri.replace(
        queryParameters: {
          ...baseUri.queryParameters,
          'token': token,
        },
      );
      final channel = IOWebSocketChannel.connect(
        uri,
        headers: {'Authorization': 'Bearer $token'},
        pingInterval: const Duration(seconds: 25),
        connectTimeout: const Duration(seconds: 10),
      );
      _channel = channel;
      _roomId = room.id;
      _room = room;
      _lastThrownAckSentAtMs = 0;
      final wasReconnecting = _reconnectAttempts > 0;
      _reconnectAttempts = 0;
      _subscription = channel.stream.listen(
        _onMessage,
        onError: (Object error, StackTrace stackTrace) =>
            _handleSocketInterrupted(channel),
        onDone: () => _handleSocketInterrupted(channel),
      );
      _flushPendingControlMessages();
      if (wasReconnecting) {
        _events.add(
          const GoalballLiveEvent(type: 'connectionRestored', data: {}),
        );
      }
    } on GoalballLiveException {
      _channel = null;
      _scheduleReconnect();
      rethrow;
    } catch (_) {
      _channel = null;
      _scheduleReconnect();
      throw const GoalballLiveException(
        'تعذر الاتصال بخادم كرة الهدف. تحقق من الإنترنت ثم حاول مرة أخرى.',
      );
    } finally {
      _isConnecting = false;
    }
  }

  void _handleSocketInterrupted([IOWebSocketChannel? interruptedChannel]) {
    if (_handoffInProgress) {
      _handoffInProgress = false;
      _channel = null;
      _subscription = null;
      _pendingControlMessages.removeWhere((m) => m['type'] == 'adoptLocalMatch');
      if (_localMode) {
        _localEngine?.resumeFromHandoff();
      }
      return;
    }
    if (_localMode) return;
    if (interruptedChannel != null &&
        !identical(_channel, interruptedChannel)) {
      return;
    }
    _channel = null;
    _subscription = null;
    final closeCode = interruptedChannel?.closeCode;
    if (closeCode == 4001 || closeCode == 1008) {
      _manualDisconnect = true;
      _events.add(
        const GoalballLiveEvent(type: 'connectionClosed', data: {'code': 4001}),
      );
      return;
    }
    _scheduleReconnect();
  }

  void _scheduleReconnect({bool force = false}) {
    final room = _room;
    if (_localMode || _manualDisconnect || room == null || _reconnectTimer != null) {
      return;
    }
    const maxAttempts = 8;
    if (_reconnectAttempts >= maxAttempts) {
      if (!force) {
        _events.add(
          const GoalballLiveEvent(
            type: 'connectionFailed',
            data: {'maxAttempts': maxAttempts},
          ),
        );
        return;
      }
      _reconnectAttempts = 0;
    }
    _reconnectAttempts += 1;
    final delaySeconds = switch (_reconnectAttempts) {
      1 => 1,
      2 => 2,
      3 => 4,
      4 => 8,
      _ => 16,
    };
    _reconnectTimer = Timer(Duration(seconds: delaySeconds), () async {
      _reconnectTimer = null;
      try {
        await _openConnection(room);
      } on GoalballLiveException {
        if (_reconnectAttempts >= 3) {
          _events.add(
            const GoalballLiveEvent(type: 'connectionError', data: {}),
          );
        }
        _scheduleReconnect();
      } catch (_) {
        _scheduleReconnect();
      }
    });
  }

  String _activeLocalPlayerId() {
    String? authUid;
    try {
      authUid = FirebaseAuth.instance.currentUser?.uid;
    } catch (_) {
      authUid = null;
    }
    if (authUid != null && authUid.isNotEmpty) return authUid;
    return _current?.ballHolderId.isNotEmpty == true
        ? _current!.ballHolderId
        : (_room?.ownerId ?? '');
  }

  Future<void> start({
    required Room room,
    required String languageCode,
    GoalballGameMode gameMode = GoalballGameMode.normal,
    int? durationMinutes,
    String orientation = 'standard',
    String? teamMateId,
    int targetScore = 5,
  }) async {
    final nonListeners = room.members
        .where((member) => !member.isListener && !member.isBot)
        .toList();
    final bot = _current?.botParticipant;

    if (nonListeners.length >= 2) {
      if (nonListeners.length > 4) {
        throw const GoalballLiveException(
          'يرجى من اللاعبين الزائدين تفعيل وضع المتفرج قبل بدء المباراة (الحد الأقصى 4 لاعبين).',
        );
      }
      if (teamMateId == null && nonListeners.length > 2) {
        throw const GoalballLiveException(
          'يرجى من اللاعب الذي لن يلعب تفعيل وضع المتفرج قبل بدء المباراة.',
        );
      }
      if (teamMateId != null && nonListeners.length == 3) {
        throw const GoalballLiveException(
          'لا يمكن تنظيم الفريق بهذا العدد من اللاعبين.',
        );
      }
      final sortedHumans = List<RoomMember>.from(nonListeners)
        ..sort((a, b) {
          if (a.userId == room.ownerId) return -1;
          if (b.userId == room.ownerId) return 1;
          return 0;
        });
      _send({
        'type': 'start',
        'roomId': room.id,
        'gameMode': gameMode.name,
        if (gameMode == GoalballGameMode.normal)
          'targetScore': targetScore.clamp(1, 20),
        if (gameMode == GoalballGameMode.freeGoals)
          'durationMinutes': (durationMinutes != null && durationMinutes > 0)
              ? durationMinutes
              : 3,
        'orientation': orientation,
        'teamMateId': ?teamMateId,
        'playerOne': {
          'id': sortedHumans.first.userId,
          'name': sortedHumans.first.displayName,
        },
        if (sortedHumans.length > 1)
          'playerTwo': {
            'id': sortedHumans[1].userId,
            'name': sortedHumans[1].displayName,
          },
        'players': sortedHumans
            .map((h) => {'id': h.userId, 'name': h.displayName})
            .toList(),
      });
      return;
    }

    if (nonListeners.length == 1) {
      if (bot == null) {
        throw const GoalballLiveException(
          'في انتظار اللاعب الثاني أو إضافة بوت لبدء اللعبة.',
        );
      }
      if (_localMode && _localEngine != null) {
        _localEngine!.start(
          playerId: nonListeners.first.userId,
          playerName: nonListeners.first.displayName,
          gameMode: gameMode,
          durationMinutes: durationMinutes,
          orientation: orientation,
          targetScore: targetScore,
        );
        return;
      }
      _send({
        'type': 'start',
        'roomId': room.id,
        'gameMode': gameMode.name,
        if (gameMode == GoalballGameMode.normal)
          'targetScore': targetScore.clamp(1, 20),
        if (gameMode == GoalballGameMode.freeGoals)
          'durationMinutes': (durationMinutes != null && durationMinutes > 0)
              ? durationMinutes
              : 3,
        'orientation': orientation,
        'playerOne': {
          'id': nonListeners.first.userId,
          'name': nonListeners.first.displayName,
        },
      });
      return;
    }

    throw const GoalballLiveException(
      'في انتظار اللاعب الثاني أو إضافة بوت لبدء اللعبة.',
    );
  }

  void addBot({
    required Room room,
    required String languageCode,
    required String difficulty,
  }) {
    if (_localMode && _localEngine != null) {
      _localEngine!.addBot(
        languageCode: languageCode,
        difficulty: difficulty,
      );
      return;
    }
    _send({
      'type': 'addBot',
      'roomId': room.id,
      'languageCode': languageCode,
      'difficulty': difficulty,
    });
  }

  void kickBot() {
    if (_localMode && _localEngine != null) {
      _localEngine!.kickBot();
      return;
    }
    _send({'type': 'kickBot'});
  }

  void banBot() {
    if (_localMode && _localEngine != null) {
      _localEngine!.banBot();
      return;
    }
    _send({'type': 'banBot'});
  }

  void unbanBot(String botId) {
    if (_localMode && _localEngine != null) {
      _localEngine!.unbanBot(botId);
      return;
    }
    _send({'type': 'unbanBot', 'botId': botId});
  }

  void prepare() {
    if (_localMode && _localEngine != null) {
      _localEngine!.prepare(_activeLocalPlayerId());
      return;
    }
    _send({'type': 'prepare'});
  }

  void throwBall(GoalballDirection direction) {
    if (_localMode && _localEngine != null) {
      _localEngine!.throwBall(_activeLocalPlayerId(), direction);
      return;
    }
    _send({'type': 'throw', 'direction': direction.name});
  }

  void defend(String gesture) {
    if (_localMode && _localEngine != null) {
      _localEngine!.defend(_activeLocalPlayerId(), gesture);
      return;
    }
    _send({'type': 'defend', 'gesture': gesture});
  }

  /// تقيس زمن الذهاب والإياب مع الخادم مرّةً واحدة كل 30 ثانية بدل إرسالها مع كل رمية.
  void ackThrown() {
    if (_localMode) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_lastThrownAckSentAtMs > 0 &&
        now - _lastThrownAckSentAtMs < _thrownAckThrottleMs) {
      return;
    }
    try {
      _lastThrownAckSentAtMs = now;
      _send({'type': 'thrownAck'});
    } on GoalballLiveException {
      // النافذة الافتراضية تعمل بلا تعويض.
    }
  }

  void stop() {
    if (_localMode && _localEngine != null) {
      _localEngine!.stop();
      return;
    }
    _sendControl({'type': 'stop'});
  }

  void pause() {
    if (_localMode && _localEngine != null) {
      _localEngine!.pause();
      return;
    }
    _sendControl({'type': 'pause'});
  }

  void resume() {
    if (_localMode && _localEngine != null) {
      _localEngine!.resume();
      return;
    }
    _sendControl({'type': 'resume'});
  }

  void checkTimedFinish() {
    if (_localMode && _localEngine != null) {
      _localEngine!.checkTimedFinish();
      return;
    }
    _sendControl({'type': 'checkTimedFinish'});
  }

  void notifyMemberRemoved(String playerId, {bool voluntaryLeave = false}) {
    if (_localMode || playerId.trim().isEmpty || _channel == null) return;
    try {
      _send({
        'type': 'removePlayer',
        'playerId': playerId.trim(),
        if (voluntaryLeave) 'voluntaryLeave': true,
      });
    } catch (_) {}
  }

  void replacePlayer({
    required String outgoingPlayerId,
    required String incomingPlayerId,
    required String incomingPlayerName,
  }) => _send({
    'type': 'replacePlayer',
    'outgoingPlayerId': outgoingPlayerId,
    'incomingPlayerId': incomingPlayerId,
    'incomingPlayerName': incomingPlayerName,
  });

  void _send(Map<String, Object> message) {
    final channel = _channel;
    if (channel == null) {
      _scheduleReconnect(force: true);
      throw const GoalballLiveException(
        'لم يكتمل الاتصال الحي لكرة الهدف بعد. حاول بعد لحظات.',
      );
    }
    try {
      channel.sink.add(jsonEncode(message));
    } catch (_) {
      _handleSocketInterrupted(channel);
      throw const GoalballLiveException(
        'انقطع الاتصال الحي لكرة الهدف. تجري إعادة الاتصال الآن.',
      );
    }
  }

  void _sendControl(Map<String, Object> message) {
    if (_channel != null) {
      _send(message);
      return;
    }
    final type = message['type'];
    _pendingControlMessages.removeWhere((pending) => pending['type'] == type);
    _pendingControlMessages.add(message);
    _scheduleReconnect();
  }

  void _flushPendingControlMessages() {
    while (_channel != null && _pendingControlMessages.isNotEmpty) {
      _send(_pendingControlMessages.removeAt(0));
    }
  }

  void retryConnection() {
    if (_localMode || _channel != null || _room == null) return;
    _reconnectAttempts = 0;
    _scheduleReconnect(force: true);
  }

  bool get isConnected => _localMode || _channel != null;

  void _onMessage(dynamic raw) {
    try {
      final data = jsonDecode(raw as String) as Map<String, dynamic>;
      final type = data['type'] as String? ?? 'unknown';
      if (_handoffInProgress) {
        if (type == 'snapshot') {
          final snapStatus = (data['match'] as Map?)?['status'] as String?;
          if (snapStatus == null ||
              snapStatus == 'waitingForPlayers' ||
              snapStatus == 'stopped') {
            // لا نطمس المباراة المحلّية الجارية بلقطة انتظار فارغة قبل تنفيذ adoptLocalMatch.
            return;
          }
          _pendingControlMessages.removeWhere((m) => m['type'] == 'adoptLocalMatch');
          _teardownLocalEngine();
        } else if (type == 'matchAdopted' || type == 'started') {
          _teardownLocalEngine();
        } else if (type == 'error') {
          _handoffInProgress = false;
          _pendingControlMessages.removeWhere((m) => m['type'] == 'adoptLocalMatch');
          final capturedLocal = _localEngine;
          if (_localMode && capturedLocal != null) {
            unawaited(_closeSocketOnly());
            capturedLocal.resumeFromHandoff();
            return;
          }
        }
      }
      final rawMatch = data['match'];
      if (rawMatch is Map) {
        _current = GoalballMatch.fromData(
          roomId: (rawMatch['roomId'] as String?) ?? _roomId ?? '',
          data: Map<String, dynamic>.from(rawMatch),
          createdAt: DateTime.now().toUtc(),
        );
        _matches.add(_current);
      } else if (type == 'thrown' && _current != null) {
        final rawDir = data['direction'] as String?;
        final parsedDir = GoalballDirection.values
            .where((d) => d.name == rawDir)
            .firstOrNull;
        final interval =
            (data['ballSoundIntervalMs'] as num?)?.toDouble() ??
            _current!.ballSoundIntervalMs;
        final round = (data['round'] as num?)?.toInt() ?? _current!.round;
        final attackerId =
            (data['attackerId'] as String?) ?? _current!.ballHolderId;
        _current = _current!.copyWith(
          ballHolderId: attackerId,
          round: round,
          ballSoundIntervalMs: interval,
          direction: parsedDir,
        );
        _matches.add(_current);
      }
      _events.add(GoalballLiveEvent(type: type, data: data));
      _scheduleOfflineDropIfSolo(type);
    } catch (_) {
      _events.add(
        const GoalballLiveEvent(type: 'invalidServerMessage', data: {}),
      );
    }
  }

  void _scheduleOfflineDropIfSolo(String eventType) {
    if (_localMode || (eventType != 'finished' && eventType != 'stopped')) {
      return;
    }
    final room = _room;
    if (room == null || !isSoloEligibleRoom(room)) return;
    _pendingOfflineDropTimer?.cancel();
    final delay = eventType == 'finished'
        ? const Duration(milliseconds: 1200)
        : Duration.zero;
    _pendingOfflineDropTimer = Timer(delay, () async {
      _pendingOfflineDropTimer = null;
      final latestRoom = _room;
      if (_manualDisconnect ||
          latestRoom == null ||
          _roomId != latestRoom.id ||
          _localMode ||
          _current?.isLive == true ||
          !isSoloEligibleRoom(latestRoom)) {
        return;
      }
      await _closeSocketOnly();
      _enterLocalMode(latestRoom);
    });
  }

  Future<void> disconnect() async {
    _manualDisconnect = true;
    _pendingOfflineDropTimer?.cancel();
    _pendingOfflineDropTimer = null;
    _teardownLocalEngine();
    await _closeSocketOnly();
    _roomId = null;
    _room = null;
    _current = null;
    _lastThrownAckSentAtMs = 0;
    _pendingControlMessages.clear();
  }

  Future<void> dispose() async {
    await disconnect();
    await Future.wait([_events.close(), _matches.close()]);
  }
}

class GoalballLiveException implements Exception {
  const GoalballLiveException(this.message);

  final String message;
}
