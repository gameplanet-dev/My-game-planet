import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/io.dart';

import '../../../shared/models/ninety_nine_match.dart';
import '../../../shared/models/room.dart';

final ninetyNineLiveClientProvider = Provider<NinetyNineLiveClient>((ref) {
  final client = NinetyNineLiveClient();
  ref.onDispose(client.dispose);
  return client;
});

class NinetyNineLiveEvent {
  const NinetyNineLiveEvent({required this.type, required this.data});

  final String type;
  final Map<String, dynamic> data;
}

class NinetyNineLiveClient {
  static const _endpoint = String.fromEnvironment(
    'NINETY_NINE_ENDPOINT',
    defaultValue:
        'wss://gameplanet-agora-token.oussamma6767.workers.dev/v1/ninety-nine',
  );

  final _events = StreamController<NinetyNineLiveEvent>.broadcast();
  final _matches = StreamController<NinetyNineMatch?>.broadcast();
  final _pendingControlMessages = <Map<String, Object?>>[];
  IOWebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  Timer? _reconnectTimer;
  Room? _room;
  String? _roomId;
  NinetyNineMatch? _current;
  bool _manualDisconnect = false;
  bool _isConnecting = false;
  int _reconnectAttempts = 0;

  Stream<NinetyNineLiveEvent> get events => _events.stream;
  Stream<NinetyNineMatch?> get matches => _matches.stream;
  NinetyNineMatch? get current => _current;

  Future<void> connect({required Room room}) async {
    _manualDisconnect = false;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    if (_roomId == room.id && _channel != null) return;
    await _subscription?.cancel();
    await _channel?.sink.close();
    _channel = null;
    _room = room;
    _roomId = room.id;
    await _openConnection(room);
  }

  Future<void> _openConnection(Room room) async {
    if (_isConnecting) return;
    _isConnecting = true;
    try {
      final token = await FirebaseAuth.instance.currentUser?.getIdToken(true);
      if (token == null || token.isEmpty) {
        throw const NinetyNineLiveException('انتهت جلسة تسجيل الدخول.');
      }
      final channel = IOWebSocketChannel.connect(
        Uri.parse('$_endpoint/${room.id}'),
        headers: {'Authorization': 'Bearer $token'},
        pingInterval: const Duration(seconds: 25),
        connectTimeout: const Duration(seconds: 10),
      );
      _channel = channel;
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
          const NinetyNineLiveEvent(type: 'connectionRestored', data: {}),
        );
      }
    } on NinetyNineLiveException {
      _channel = null;
      rethrow;
    } catch (_) {
      _channel = null;
      throw const NinetyNineLiveException(
        'تعذر الاتصال بخادم لعبة 99. تحقق من الإنترنت ثم حاول مرة أخرى.',
      );
    } finally {
      _isConnecting = false;
    }
  }

  Future<void> start({
    required Room room,
    required int startingPoints,
    required bool teams,
    required String? teammateId,
  }) async {
    final humans = room.members.where((member) => !member.isListener).toList();
    _send({
      'type': 'start',
      'roomId': room.id,
      'startingPoints': startingPoints,
      'teamMode': teams ? 'teams' : 'individual',
      if (teams && teammateId != null) 'teammateId': teammateId,
      'players': humans
          .map((member) => {'id': member.userId, 'name': member.displayName})
          .toList(growable: false),
    });
  }

  void playCard(NinetyNineCard card, {int? choice}) {
    final message = <String, Object?>{'type': 'playCard', 'cardId': card.id};
    if (choice != null) message['choice'] = choice;
    _send(message);
  }

  void addBot({
    required Room room,
    required String languageCode,
    required String difficulty,
  }) => _send({
    'type': 'addBot',
    'roomId': room.id,
    'activeHumanCount': room.members
        .where((member) => !member.isListener)
        .length,
    'languageCode': languageCode,
    'difficulty': difficulty,
  });

  void kickBot(String botId) => _send({'type': 'kickBot', 'botId': botId});
  void banBot(String botId) => _send({'type': 'banBot', 'botId': botId});
  void unbanBot(String botId) => _send({'type': 'unbanBot', 'botId': botId});
  void stop() => _sendControl({'type': 'stop'});
  void pause() => _sendControl({'type': 'pause'});
  void resume() => _sendControl({'type': 'resume'});

  /// يُبلّغ الخادم بأن عضوية لاعب انتهت في الغرفة (طرد أو حظر).
  ///
  /// **ولماذا لا يُرسَل عبر `_send` مباشرةً:** `_send` ترمي إن لم يكن هناك
  /// قناة، وتُجدول إعادة اتصال. والإخراج من الغرفة وقع فعلاً في Firestore؛
  /// فلو رمى هذا النداء لَأوقف الطرد نفسه لأن مباراة غير متصلة. ولو جدول
  /// إعادة اتصال لَفتح قناة في غرفة لا مباراة فيها. فالحالة الوحيدة المعنية
  /// هي «قناة مفتوحة الآن» — والباقي لا شيء يُبلَّغ عنه.
  void notifyMemberRemoved(String playerId, {bool voluntaryLeave = false}) {
    if (playerId.trim().isEmpty || _channel == null) return;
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

  void _send(Map<String, Object?> message) {
    final channel = _channel;
    if (channel == null) {
      _scheduleReconnect();
      throw const NinetyNineLiveException(
        'لم يكتمل الاتصال الحي للعبة 99 بعد.',
      );
    }
    try {
      channel.sink.add(jsonEncode(message));
    } catch (_) {
      _handleSocketInterrupted(channel);
      throw const NinetyNineLiveException(
        'انقطع اتصال لعبة 99 وتجري إعادة المحاولة.',
      );
    }
  }

  void _sendControl(Map<String, Object?> message) {
    if (_channel != null) {
      _send(message);
      return;
    }
    final type = message['type'];
    _pendingControlMessages.removeWhere((item) => item['type'] == type);
    _pendingControlMessages.add(message);
    _scheduleReconnect();
  }

  void _onMessage(dynamic raw) {
    try {
      final data = Map<String, dynamic>.from(jsonDecode(raw as String) as Map);
      final rawMatch = data['match'];
      if (rawMatch is Map) {
        _current = NinetyNineMatch.fromData(
          roomId: rawMatch['roomId'] as String? ?? _roomId ?? '',
          data: Map<String, dynamic>.from(rawMatch),
        );
        _matches.add(_current);
      }
      _events.add(
        NinetyNineLiveEvent(
          type: data['type'] as String? ?? 'unknown',
          data: data,
        ),
      );
    } catch (_) {
      _events.add(
        const NinetyNineLiveEvent(type: 'invalidServerMessage', data: {}),
      );
    }
  }

  void _handleSocketInterrupted([IOWebSocketChannel? channel]) {
    if (channel != null && !identical(channel, _channel)) return;
    _channel = null;
    _subscription = null;
    // **`4001` يعني «أُخرجت من الغرفة» — لا «انقطع الشبكة».**
    // الخادم يُغلق مقبس المطرود بهذا الرمز. وبدون الفحص كان العميل يُعيد
    // الاتصال فيُرفض (`room_membership_required`) ثم يُعيد — حلقة لا تنتهي.
    final closeCode = channel?.closeCode;
    if (closeCode == 4001 || closeCode == 1008) {
      _manualDisconnect = true;
      _events.add(
        const NinetyNineLiveEvent(type: 'connectionClosed', data: {'code': 4001}),
      );
      return;
    }
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_manualDisconnect || _room == null || _reconnectTimer != null) return;
    // **وسقف للمحاولات.** كان التكرار بلا حدّ: كل فشل يُجدول محاولة تالية
    // إلى الأبد، فمن لا يستطيع الاتصال (غرفة أُغلقت، أو حجب شبكي) يُبقي
    // مؤقّتاً يعمل في الخلفية بلا نهاية ويستنزف البطارية. والرقم ٨ هو نفسه
    // في «كرة الهدف» — والقيمتان تُقرآن معاً أو تتباعدان.
    const maxAttempts = 8;
    if (_reconnectAttempts >= maxAttempts) {
      _events.add(
        const NinetyNineLiveEvent(
          type: 'connectionFailed',
          data: {'maxAttempts': 8},
        ),
      );
      return;
    }
    _reconnectAttempts += 1;
    final seconds = switch (_reconnectAttempts) {
      1 => 1,
      2 => 2,
      _ => 4,
    };
    _reconnectTimer = Timer(Duration(seconds: seconds), () async {
      _reconnectTimer = null;
      try {
        await _openConnection(_room!);
      } on NinetyNineLiveException {
        if (_reconnectAttempts >= 3) {
          _events.add(
            const NinetyNineLiveEvent(type: 'connectionError', data: {}),
          );
        }
        _scheduleReconnect();
      }
    });
  }

  void _flushPendingControlMessages() {
    while (_channel != null && _pendingControlMessages.isNotEmpty) {
      _send(_pendingControlMessages.removeAt(0));
    }
  }

  Future<void> disconnect() async {
    _manualDisconnect = true;
    _reconnectTimer?.cancel();
    await _subscription?.cancel();
    await _channel?.sink.close();
    _channel = null;
    _subscription = null;
    _room = null;
    _roomId = null;
    _current = null;
    _pendingControlMessages.clear();
  }

  Future<void> dispose() async {
    await disconnect();
    await Future.wait([_events.close(), _matches.close()]);
  }
}

class NinetyNineLiveException implements Exception {
  const NinetyNineLiveException(this.message);
  final String message;
}
