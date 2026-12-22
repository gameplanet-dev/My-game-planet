import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:gameplanet/src/features/games/imported/imported_game_worker_endpoint.dart';
import 'package:gameplanet/src/shared/models/room.dart';
import 'package:web_socket_channel/io.dart';

/// عميل الاتصال المباشر بلعبة حجر ورقة مقص عبر WebSocket.
class GameLiveClient {
  GameLiveClient({required this.room});

  final Room room;
  IOWebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  final _events = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get events => _events.stream;

  /// يحقن حدثاً كأنه وصل من الخادم (للاختبارات فقط).
  void emitEventForTest(Map<String, dynamic> event) {
    _handleIncomingEvent(event);
    _events.add(event);
  }

  static final Map<String, GameLiveClient> _instances = {};

  static GameLiveClient getForRoom(Room room) {
    return _instances.putIfAbsent(room.id, () => GameLiveClient(room: room));
  }

  static void disposeForRoom(String roomId) {
    final client = _instances.remove(roomId);
    unawaited(client?.dispose());
  }

  String _gameStatus = 'waiting';
  String get gameStatus => _gameStatus;
  int _currentRound = 0;
  int get currentRound => _currentRound;

  Map<String, dynamic>? _botParticipant;
  Map<String, dynamic>? get botParticipant => _botParticipant;

  /// جميع البوتات الحاضرة في الغرفة/الطاولة (قد تصل إلى 3 في وضع الفرق 2 ضد 2).
  List<Map<String, dynamic>> get botParticipants {
    final bots = _players
        .where((p) => p['isBot'] == true)
        .map((p) => Map<String, dynamic>.from(p))
        .toList();
    if (bots.isNotEmpty) {
      return List.unmodifiable(bots);
    }
    final single = _botParticipant;
    if (single == null) return const <Map<String, dynamic>>[];
    return List.unmodifiable([Map<String, dynamic>.from(single)]);
  }

  /// يزيل بوتاً محدداً بالمعرّف من قائمة اللاعبين مع إبقاء بقية البوتات، أو
  /// يزيل آخر بوت فقط إذا لم يُحدَّد معرّف.
  static List<Map<String, dynamic>> removeBotFromPlayers(
    List<Map<String, dynamic>> players,
    String? botId,
  ) {
    final id = botId?.trim();
    if (id != null && id.isNotEmpty) {
      return players
          .where((p) => !(p['isBot'] == true && p['id']?.toString() == id))
          .toList();
    }
    final next = List<Map<String, dynamic>>.from(players);
    for (var i = next.length - 1; i >= 0; i -= 1) {
      if (next[i]['isBot'] == true) {
        next.removeAt(i);
        break;
      }
    }
    return next;
  }

  List<Map<String, dynamic>> _players = [];
  List<Map<String, dynamic>> get players => List.unmodifiable(_players);

  List<Map<String, dynamic>> _bannedBots = [];
  List<Map<String, dynamic>> get bannedBots => List.unmodifiable(_bannedBots);

  // ── وضع الفرق 2v2 ────────────────────────────────────────────────────────
  String _teamMode = 'individual';
  String get teamMode => _teamMode;

  List<Map<String, dynamic>> _teams = [];
  List<Map<String, dynamic>> get teams => List.unmodifiable(_teams);

  List<Map<String, dynamic>> _duels = [];
  List<Map<String, dynamic>> get duels => List.unmodifiable(_duels);

  String? _winnerTeamId;
  String? get winnerTeamId => _winnerTeamId;

  bool _goldenRound = false;
  bool get goldenRound => _goldenRound;

  String? _myTeamId;
  String? get myTeamId => _myTeamId;

  String? _myOpponentId;
  String? get myOpponentId => _myOpponentId;

  String? _myOpponentName;
  String? get myOpponentName => _myOpponentName;

  Completer<void>? _connectingCompleter;
  bool get isConnected => _channel != null && _channel?.closeCode == null;

  bool isPlayer(String userId) {
    if (_players.isNotEmpty) {
      return _players.any((p) => p['id'] == userId);
    }
    return room.members
        .where((m) => !m.isListener)
        .take(2)
        .any((m) => m.userId == userId);
  }

  bool isSpectator(String userId) => !isPlayer(userId);

  static const protocolClientMessages = <String>[
    'join',
    'start_game',
    'stop_game',
    'make_choice',
    'pause_game',
    'resume_game',
    'add_bot',
    'remove_bot',
    'replace_player',
  ];

  bool _disconnected = false;

  Future<void> connect() async {
    if (isConnected) return;
    if (_connectingCompleter != null) {
      return _connectingCompleter!.future;
    }
    _connectingCompleter = Completer<void>();
    try {
      var token = await FirebaseAuth.instance.currentUser?.getIdToken(false);
      if (token == null || token.isEmpty) {
        token = await FirebaseAuth.instance.currentUser?.getIdToken(true);
      }
      final baseUri = ImportedGameWorkerEndpoint.webSocketUri(
        routePrefix: '/v1/rock-paper-scissors',
        roomId: room.id,
      );
      final uri = token != null && token.isNotEmpty
          ? baseUri.replace(queryParameters: {'token': token})
          : baseUri;
      final headers = <String, dynamic>{
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };
      final channel = IOWebSocketChannel.connect(
        uri,
        headers: headers.isNotEmpty ? headers : null,
        pingInterval: const Duration(seconds: 25),
        connectTimeout: const Duration(seconds: 10),
      );
      try {
        await channel.ready.timeout(const Duration(seconds: 8));
      } catch (err) {
        try {
          await channel.sink.close();
        } catch (_) {}
        rethrow;
      }
      _channel = channel;
      _disconnected = false;
      _subscription = channel.stream.listen(
        (raw) {
          try {
            final decoded = jsonDecode(raw as String);
            if (decoded is Map<String, dynamic>) {
              _handleIncomingEvent(decoded);
              _events.add(decoded);
            }
          } catch (_) {}
        },
        onError: (Object error) {
          _handleInterrupted();
          _events.addError(error);
        },
        onDone: () {
          _handleInterrupted();
        },
      );
      _send({'type': 'join'});
      _flushPendingMessages();
      _reconnectAttempts = 0;
      _reconnectTimer?.cancel();
      _reconnectTimer = null;
      _connectingCompleter?.complete();
    } catch (e) {
      _handleInterrupted();
      _connectingCompleter?.completeError(e);
      _events.addError(e);
    } finally {
      _connectingCompleter = null;
    }
  }

  Timer? _reconnectTimer;
  int _reconnectAttempts = 0;
  bool _manualDisconnect = false;

  void _handleInterrupted() {
    final ch = _channel;
    _channel = null;
    try {
      ch?.sink.close();
    } catch (_) {}
    _subscription?.cancel();
    _subscription = null;
    if (_disconnected) return;
    _disconnected = true;
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_manualDisconnect || _reconnectTimer != null) return;
    const maxAttempts = 8;
    if (_reconnectAttempts >= maxAttempts) return;
    _reconnectAttempts += 1;
    final delaySeconds = switch (_reconnectAttempts) {
      1 => 1,
      2 => 2,
      3 => 4,
      _ => 8,
    };
    _reconnectTimer = Timer(Duration(seconds: delaySeconds), () async {
      _reconnectTimer = null;
      try {
        await connect();
      } catch (_) {
        _scheduleReconnect();
      }
    });
  }

  Future<void> ensureConnected() async {
    if (!isConnected) {
      await connect();
    }
  }

  void _handleIncomingEvent(Map<String, dynamic> event) {
    final type = event['type'] as String?;
    if (type == 'snapshot') {
      final state = event['state'] as Map<String, dynamic>?;
      if (state != null) {
        _gameStatus = state['status'] as String? ?? _gameStatus;
        _currentRound = state['currentRound'] as int? ?? _currentRound;
        final rawPlayers = state['players'] as List<dynamic>?;
        if (rawPlayers != null) {
          _players = rawPlayers.map((p) => Map<String, dynamic>.from(p as Map)).toList();
          final bot = _players.where((p) => p['isBot'] == true).firstOrNull;
          _botParticipant = bot ?? (state['botParticipant'] is Map ? Map<String, dynamic>.from(state['botParticipant'] as Map) : null);
        } else if (state['botParticipant'] is Map) {
          _botParticipant = Map<String, dynamic>.from(state['botParticipant'] as Map);
        }
        final rawBanned = state['bannedBots'] as List<dynamic>?;
        if (rawBanned != null) {
          _bannedBots = rawBanned.map((b) => Map<String, dynamic>.from(b as Map)).toList();
        }
        // ── وضع الفرق ──
        _teamMode = state['teamMode'] as String? ?? 'individual';
        final rawTeams = state['teams'] as List<dynamic>?;
        if (rawTeams != null) {
          _teams = rawTeams.map((t) => Map<String, dynamic>.from(t as Map)).toList();
        } else {
          _teams = [];
        }
        final rawDuels = state['duels'] as List<dynamic>?;
        if (rawDuels != null) {
          _duels = rawDuels.map((d) => Map<String, dynamic>.from(d as Map)).toList();
        } else {
          _duels = [];
        }
        _winnerTeamId = state['winnerTeamId'] as String?;
        _goldenRound = state['goldenRound'] == true;
        _myTeamId = state['myTeamId'] as String?;
        _myOpponentId = state['myOpponentId'] as String?;
        _myOpponentName = state['myOpponentName'] as String?;
      }
    } else if (type == 'bot_added') {
      final bot = event['bot'] as Map<String, dynamic>?;
      if (bot != null) {
        _players = [
          ..._players.where((p) => p['id'] != bot['id']),
          bot,
        ];
        _botParticipant =
            _players.where((p) => p['isBot'] == true).firstOrNull ?? bot;
      }
    } else if (type == 'bot_removed') {
      final rawId =
          event['botId'] ??
          (event['bot'] is Map ? (event['bot'] as Map)['id'] : null);
      _players = removeBotFromPlayers(_players, rawId?.toString());
      _botParticipant = _players.where((p) => p['isBot'] == true).firstOrNull;
      if (_gameStatus == 'finished') {
        _gameStatus = 'waiting';
        _currentRound = 0;
      }
    } else if (type == 'bot_room_banned') {
      final bot = event['bot'] as Map<String, dynamic>?;
      final rawBanned = event['bannedBots'] as List<dynamic>?;
      if (rawBanned != null) {
        _bannedBots = rawBanned.map((b) => Map<String, dynamic>.from(b as Map)).toList();
      } else if (bot != null && !_bannedBots.any((b) => b['id'] == bot['id'])) {
        _bannedBots = [..._bannedBots, bot];
      }
      final rawId = event['botId'] ?? bot?['id'];
      _players = removeBotFromPlayers(_players, rawId?.toString());
      _botParticipant = _players.where((p) => p['isBot'] == true).firstOrNull;
      if (_gameStatus == 'finished') {
        _gameStatus = 'waiting';
        _currentRound = 0;
      }
    } else if (type == 'bot_room_unbanned') {
      final botId = event['botId'] as String?;
      final rawBanned = event['bannedBots'] as List<dynamic>?;
      if (rawBanned != null) {
        _bannedBots = rawBanned.map((b) => Map<String, dynamic>.from(b as Map)).toList();
      } else if (botId != null) {
        _bannedBots = _bannedBots.where((b) => b['id'] != botId).toList();
      }
    } else if (type == 'player_removed') {
      final playerId = event['playerId'] as String?;
      if (playerId != null) {
        _players = _players.where((p) => p['id'] != playerId).toList();
      }
    } else if (type == 'player_role_changed') {
      final rawPlayers = event['players'] as List<dynamic>?;
      if (rawPlayers != null) {
        _players = rawPlayers.map((p) => Map<String, dynamic>.from(p as Map)).toList();
      }
    } else if (type == 'game_started') {
      _gameStatus = 'in_progress';
      _currentRound = 1;
      final rawPlayers = event['players'] as List<dynamic>?;
      if (rawPlayers != null) {
        _players = rawPlayers.map((p) => Map<String, dynamic>.from(p as Map)).toList();
        final bot = _players.where((p) => p['isBot'] == true).firstOrNull;
        if (bot != null) {
          _botParticipant = bot;
        }
      }
    } else if (type == 'game_paused') {
      _gameStatus = 'paused';
    } else if (type == 'game_resumed') {
      _gameStatus = 'in_progress';
    } else if (type == 'game_stopped' || type == 'match_finished') {
      _gameStatus = 'finished';
    }
  }

  /// للاختبارات فقط: يعترض الرسائل الصادرة بدل فتح مقبس أو استدعاء FirebaseAuth.
  void Function(Map<String, dynamic> data)? debugOnSend;

  final List<Map<String, dynamic>> _pendingMessages = [];

  void _send(Map<String, dynamic> data) {
    final hook = debugOnSend;
    if (hook != null) {
      hook(data);
      return;
    }
    final channel = _channel;
    if (channel != null && channel.closeCode == null) {
      try {
        channel.sink.add(jsonEncode(data));
        return;
      } catch (_) {
        _handleInterrupted();
      }
    }
    _pendingMessages.add(data);
    unawaited(ensureConnected());
  }

  void _flushPendingMessages() {
    final channel = _channel;
    if (channel != null && channel.closeCode == null && _pendingMessages.isNotEmpty) {
      final queued = List<Map<String, dynamic>>.from(_pendingMessages);
      _pendingMessages.clear();
      for (final msg in queued) {
        try {
          channel.sink.add(jsonEncode(msg));
        } catch (_) {
          _pendingMessages.add(msg);
          _handleInterrupted();
          break;
        }
      }
    }
  }

  void join() {
    _send({'type': 'join'});
  }

  Future<void> startGame({
    required int targetScore,
    List<Map<String, dynamic>>? players,
    String teamMode = 'individual',
    String? teammateId,
  }) async {
    await ensureConnected();
    _send({
      'type': 'start_game',
      'payload': {
        'targetScore': targetScore,
        if (players != null && players.isNotEmpty) 'players': players,
        'teamMode': teamMode,
        if (teammateId != null && teammateId.isNotEmpty) 'teammateId': teammateId,
      },
    });
  }

  void makeChoice(String choice) {
    _send({
      'type': 'make_choice',
      'payload': {'choice': choice},
    });
  }

  void stopGame() {
    _gameStatus = 'finished';
    _events.add({'type': 'game_stopped'});
    _send({'type': 'stop_game'});
  }

  void pauseGame() {
    _send({'type': 'pause_game'});
  }

  void resumeGame() {
    _send({'type': 'resume_game'});
  }

  /// يطلب بوتاً جديداً من الخادم.
  ///
  /// لا نبني بوتاً محلياً باسم مُخمَّن كما كان سابقاً: الأسماء السابقة كانت
  /// عربية ثابتة («البطل@bot» و«خصم آلي@bot») فتظهر عربية للاعب الإنجليزي أو
  /// الفرنسي، كما أن معرّفها المحلي كان يخالف معرّف الخادم. الخادم الآن يختار
  /// الاسم من كتالوج اللغات نفسه المستخدم في كرة الهدف، ويرسل الحدث فوراً.
  void addBot({required String difficulty, required String languageCode}) {
    _send({
      'type': 'add_bot',
      'languageCode': languageCode,
      'payload': {'difficulty': difficulty, 'languageCode': languageCode},
    });
  }

  void removeBot({String? botId}) {
    _send({
      'type': 'remove_bot',
      if (botId != null && botId.isNotEmpty) 'payload': {'botId': botId},
    });
  }

  void banBot(String botId) {
    _send({
      'type': 'ban_bot',
      'payload': {'botId': botId},
    });
  }

  void unbanBot(String botId) {
    _send({
      'type': 'unban_bot',
      'payload': {'botId': botId},
    });
  }

  void handleMemberRemoved(String memberId, {bool voluntaryLeave = false}) {
    _players = _players.where((p) => p['id'] != memberId).toList();
    _send({
      'type': 'remove_player',
      'payload': {
        'playerId': memberId,
        if (voluntaryLeave) 'voluntaryLeave': true,
      },
    });
  }

  void setMemberSpectator(String memberId, bool isSpectator) {
    if (isSpectator) {
      _players = _players.where((p) => p['id'] != memberId).toList();
    }
    _send({
      'type': 'set_spectator',
      'payload': {'playerId': memberId, 'isSpectator': isSpectator},
    });
  }

  void transferOwnership(String newOwnerId) {
    _send({
      'type': 'transfer_ownership',
      'payload': {'newOwnerId': newOwnerId},
    });
  }

  void replacePlayer({
    required String outgoingPlayerId,
    required String incomingPlayerId,
    required String incomingPlayerName,
  }) {
    _send({
      'type': 'replace_player',
      'payload': {
        'outgoingPlayerId': outgoingPlayerId,
        'incomingPlayerId': incomingPlayerId,
        'incomingPlayerName': incomingPlayerName,
      },
    });
  }

  Future<void> dispose() async {
    _manualDisconnect = true;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _handleInterrupted();
    await _events.close();
  }
}
