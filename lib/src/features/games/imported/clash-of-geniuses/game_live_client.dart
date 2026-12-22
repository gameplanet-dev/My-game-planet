import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:gameplanet/src/features/games/imported/imported_game_worker_endpoint.dart';
import 'package:gameplanet/src/shared/models/room.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:web_socket_channel/io.dart';

String clashNormalizeLanguageCode(String? raw) {
  final cleaned = (raw ?? '').trim().toLowerCase();
  if (cleaned == 'english' ||
      cleaned == 'en' ||
      cleaned.startsWith('en_') ||
      cleaned.startsWith('en-')) {
    return 'en';
  }
  if (cleaned == 'french' ||
      cleaned == 'fr' ||
      cleaned.startsWith('fr_') ||
      cleaned.startsWith('fr-')) {
    return 'fr';
  }
  if (cleaned == 'spanish' ||
      cleaned == 'es' ||
      cleaned.startsWith('es_') ||
      cleaned.startsWith('es-')) {
    return 'es';
  }
  return 'ar';
}

/// أطول مهلة بين محاولتَي إعادة اتصال. التراجع الأسّي يبلغه ويثبت عنده.
const Duration kClashReconnectMaxDelay = Duration(seconds: 8);

/// مهلة المحاولة رقم `attempt` (تبدأ من صفر) في التراجع الأسّي: ١ · ٢ · ٤ · ٨
/// ثم تثبت عند [kClashReconnectMaxDelay].
///
/// **دالة حرّة لا حسابًا داخل `Timer`** — لتُقاس باختبار مباشر بلا انتظار حقيقي.
/// وهي نفس صيغة `darkIslandReconnectDelay` في اللعبة الشقيقة، فلا يفترق
/// سلوك اللعبتين عند انقطاع الشبكة.
Duration clashReconnectDelay(int attempt) {
  final exponential = Duration(seconds: 1 << attempt.clamp(0, 8));
  return exponential > kClashReconnectMaxDelay
      ? kClashReconnectMaxDelay
      : exponential;
}

/// عميل الاتصال المباشر بلعبة صراع العباقرة عبر WebSocket.
///
/// **المصادقة:** رمز Firebase يُرسل في ترويسة `Authorization` **فقط**، ولا
/// يُرسل في معامل الرابط. الروابط تُسجَّل في سجلات الوسطاء وشبكات التوزيع،
/// فرَمزٌ في رابط يعني تسرّبه إلى تلك السجلات. والخادم يقرأ الترويسة أولًا
/// (`verifyFirebaseUser`) فحذفه من الرابط لا يُفقد المصادقة.
///
/// **إعادة الاتصال:** عند انقطاع القناة (خطأ أو إغلاق) يُجدول العميل محاولة
/// جديدة بتراجع أسّي حتى [kClashReconnectMaxDelay]، ويُبثّ حدثان محليان:
/// `connection_lost` عند الانقطاع و`connection_restored` عند نجاح العودة —
/// فيُعلن للاعب ما يجري بدل أن يموت الاتصال بصمت. وبعد كل عودة ناجحة يُعاد
/// إرسال `join` ليُعاد بناء الحضور، ويأتي معه `snapshot` جديد من الخادم.
class GameLiveClient {
  GameLiveClient({required this.room});

  final Room room;
  IOWebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  Completer<void>? _connecting;
  final _events = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get events => _events.stream;

  Map<String, dynamic> snapshot = const <String, dynamic>{};
  void Function(String gesture)? gestureHandler;

  /// مؤقّت محاولة إعادة الاتصال القادمة.
  Timer? _reconnectTimer;

  /// رقم المحاولة الحالية؛ يُصفَّر عند كل نجاح حتى يعود التراجع من الصفر.
  int _reconnectAttempt = 0;

  /// هل نجح اتصال سابق؟ يفرّق بين أول اتصال وعودةٍ بعده، فلا يُعلَن
  /// «استعادة الاتصال» لمن لم يتصل أصلًا.
  bool _connectedOnce = false;

  /// هل القناة مقطوعة الآن فعلًا؟ يمنع تكرار `connection_lost` لو أطلق
  /// `onError` و`onDone` كلاهما لنفس الانقطاع.
  bool _linkDown = false;

  /// هل أُغلق العميل نهائيًا؟ يمنع إعادة الاتصال وجدولة المحاولات بعده.
  bool _closed = false;

  String _languageCode = 'ar';
  bool _hasExplicitLanguage = false;
  String? _syncedLanguageCode;

  String get languageCode => _languageCode;

  void setLanguageCode(String code) {
    final normalized = clashNormalizeLanguageCode(code);
    _hasExplicitLanguage = true;
    final changed =
        _languageCode != normalized || _syncedLanguageCode != normalized;
    _languageCode = normalized;
    if (changed && isConnected) {
      _syncedLanguageCode = normalized;
      _send({
        'type': 'join',
        'payload': {'languageCode': _languageCode},
      });
    }
  }

  Future<String> _resolveLanguageForConnect() async {
    if (_hasExplicitLanguage) return _languageCode;
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getString('gameplanet.language');
      if (stored != null && stored.trim().isNotEmpty) {
        return clashNormalizeLanguageCode(stored);
      }
    } catch (_) {}
    return clashNormalizeLanguageCode(
      PlatformDispatcher.instance.locale.languageCode,
    );
  }

  final Set<String> _bannedBotIds = <String>{};
  final List<Map<String, dynamic>> _bannedBots = <Map<String, dynamic>>[];

  List<Map<String, dynamic>> get bannedBots =>
      List<Map<String, dynamic>>.unmodifiable(_bannedBots);

  void handleGesture(String gesture) => gestureHandler?.call(gesture);

  String get gameStatus => snapshot['status'] as String? ?? 'waiting';

  Set<String> get playerIds {
    final list = snapshot['players'] as List?;
    if (list != null) {
      return list.whereType<String>().toSet();
    }
    return const <String>{};
  }

  bool isPlayer(String userId) => playerIds.contains(userId);

  List<Map<String, dynamic>> get botParticipants {
    final bots = snapshot['bots'] as List?;
    if (bots != null) {
      return bots
          .whereType<Map>()
          .map((b) => Map<String, dynamic>.from(b))
          .where((b) => !_bannedBotIds.contains(b['id']))
          .toList();
    }
    return const <Map<String, dynamic>>[];
  }

  static final _clients = <String, GameLiveClient>{};

  static GameLiveClient getForRoom(Room room) =>
      _clients.putIfAbsent(room.id, () => GameLiveClient(room: room));

  static void disposeForRoom(String roomId) {
    final client = _clients.remove(roomId);
    if (client != null) unawaited(client.dispose());
  }

  static const protocolClientMessages = <String>[
    'join',
    'start_game',
    'submit_answer',
    'pause_game',
    'resume_game',
    'stop_game',
    'add_bot',
    'remove_bot',
    'ban_bot',
    'unban_bot',
    'set_spectator',
    'transfer_ownership',
    'replace_player',
    'remove_player',
  ];

  bool get isConnected => _channel != null && _channel?.closeCode == null;

  Future<void> ensureConnected() async {
    if (isConnected) return;
    await connect();
  }

  /// ينتظر أول `snapshot` عند فتح الاتصال الجديد حتى تكون قائمة البوتات
  /// محدّثة قبل التحقّق من عدد المتسابقين في شاشة البدء.
  Future<void> waitForSnapshot({
    Duration timeout = const Duration(seconds: 2),
  }) async {
    if (snapshot.isNotEmpty) return;
    try {
      await events
          .firstWhere((e) => e['type'] == 'snapshot')
          .timeout(timeout);
    } catch (_) {}
  }

  Future<void> connect() async {
    if (_closed || isConnected) return;
    final pending = _connecting;
    if (pending != null && !pending.isCompleted) return pending.future;
    final completer = Completer<void>();
    _connecting = completer;
    unawaited(completer.future.catchError((Object _) {}));
    try {
      var token = await FirebaseAuth.instance.currentUser?.getIdToken(false);
      if (token == null || token.isEmpty) {
        token = await FirebaseAuth.instance.currentUser?.getIdToken(true);
      }

      // **ولا معاملات في الرابط.** كان يُرسَل هنا `?token=<الرمز>` و
      // `?ownerId=<معرّف المالك>`: الرمز في الرابط ممارسة خطيرة (يُسجَّل في
      // سجلات الوسطاء)، و`ownerId` لم يعد الخادم يقرأه إطلاقًا لأنه يُشتقّ من
      // حالته وحدها. المصادقة كلها في الترويسة أدناه.
      if (!_hasExplicitLanguage) {
        _languageCode = await _resolveLanguageForConnect();
      }
      final uri = ImportedGameWorkerEndpoint.webSocketUri(
        routePrefix: '/v1/clash-of-geniuses',
        roomId: room.id,
      );
      final headers = <String, dynamic>{
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
        'X-GamePlanet-Language': _languageCode,
      };

      debugPrint('[COG Client] Connecting to $uri...');
      final channel = IOWebSocketChannel.connect(
        uri,
        headers: headers.isNotEmpty ? headers : null,
        pingInterval: const Duration(seconds: 25),
        connectTimeout: const Duration(seconds: 10),
      );

      try {
        await channel.ready.timeout(const Duration(seconds: 8));
      } catch (err) {
        debugPrint(
          '[COG Client] WebSocket connection failed or timed out: $err',
        );
        try {
          await channel.sink.close();
        } catch (_) {}
        rethrow;
      }

      if (_closed) {
        await channel.sink.close();
        if (!completer.isCompleted) completer.complete();
        return;
      }
      await _subscription?.cancel();
      _channel = channel;
      debugPrint('[COG Client] Connected successfully to room: ${room.id}');

      _subscription = channel.stream.listen(
        (raw) {
          try {
            final decoded = jsonDecode(raw as String);
            if (decoded is! Map<String, dynamic>) return;
            debugPrint(
              '[COG Client] Incoming event: ${decoded['type'] ?? decoded['name']}',
            );
            final type = decoded['type'] as String?;
            if (type == 'snapshot' && decoded['state'] is Map) {
              snapshot = Map<String, dynamic>.from(decoded['state'] as Map);
              final banned = snapshot['bannedBots'];
              if (banned is List) {
                _bannedBots
                  ..clear()
                  ..addAll(
                    banned.whereType<Map>().map(
                      (bot) => Map<String, dynamic>.from(bot),
                    ),
                  );
                _bannedBotIds
                  ..clear()
                  ..addAll(
                    _bannedBots.map((bot) => bot['id']).whereType<String>(),
                  );
              }
            } else if (type == 'game_started') {
              final next = Map<String, dynamic>.from(snapshot);
              next['status'] = 'in_progress';
              snapshot = next;
            } else if (type == 'game_stopped') {
              final next = Map<String, dynamic>.from(snapshot);
              next['status'] = 'waiting';
              snapshot = next;
            } else if (type == 'match_won') {
              final next = Map<String, dynamic>.from(snapshot);
              next['status'] = 'finished';
              snapshot = next;
            } else if (type == 'bot_removed' || type == 'botRemoved') {
              final botId = decoded['botId'] as String?;
              if (botId != null && snapshot['bots'] is List) {
                final next = Map<String, dynamic>.from(snapshot);
                next['bots'] = (snapshot['bots'] as List)
                    .whereType<Map>()
                    .map((b) => Map<String, dynamic>.from(b))
                    .where((b) => b['id'] != botId)
                    .toList();
                snapshot = next;
              }
            } else if (type == 'bot_room_banned' || type == 'botRoomBanned') {
              final botId = decoded['botId'] as String?;
              final botName = decoded['botName'] as String? ?? 'بوت محظور';
              if (botId != null) {
                _bannedBotIds.add(botId);
                if (!_bannedBots.any((b) => b['id'] == botId)) {
                  _bannedBots.add(<String, dynamic>{
                    'id': botId,
                    'name': botName,
                    'displayName': botName,
                    'isBot': true,
                  });
                }
                if (snapshot['bots'] is List) {
                  final next = Map<String, dynamic>.from(snapshot);
                  next['bots'] = (snapshot['bots'] as List)
                      .whereType<Map>()
                      .map((b) => Map<String, dynamic>.from(b))
                      .where((b) => b['id'] != botId)
                      .toList();
                  snapshot = next;
                }
              }
            } else if (type == 'bot_room_unbanned' ||
                type == 'botRoomUnbanned') {
              final botId = decoded['botId'] as String?;
              if (botId != null) {
                _bannedBotIds.remove(botId);
                _bannedBots.removeWhere((b) => b['id'] == botId);
              }
            }
            _events.add(decoded);
          } catch (e, st) {
            debugPrint('[COG Client] Error decoding message: $e\n$st');
          }
        },
        onError: (err) {
          debugPrint('[COG Client] Stream error: $err');
          _handleLinkDown();
        },
        onDone: () {
          debugPrint('[COG Client] Stream closed');
          _handleLinkDown();
        },
      );

      _syncedLanguageCode = _languageCode;
      _send({
        'type': 'join',
        'payload': {'languageCode': _languageCode},
      });

      // اتصال ناجح: يُصفَّر التراجع، ويُعلَن «استعادة الاتصال» لمن كان متصلًا
      // قبل ذلك فقط. أول اتصال في الجلسة ليس «استعادة».
      _reconnectTimer?.cancel();
      _reconnectTimer = null;
      _reconnectAttempt = 0;
      final wasReconnect = _connectedOnce && _linkDown;
      _connectedOnce = true;
      _linkDown = false;
      if (wasReconnect && !_closed) {
        _events.add({'type': 'connection_restored'});
      }

      if (!completer.isCompleted) completer.complete();
    } catch (error, stack) {
      debugPrint('[COG Client] connect error: $error\n$stack');
      _channel = null;
      if (!completer.isCompleted) completer.completeError(error, stack);
      rethrow;
    } finally {
      _connecting = null;
    }
  }

  /// انقطعت القناة (خطأ أو إغلاق): يُعلَن للاعب ويُجدول اتصال جديد.
  ///
  /// `_linkDown` هو الحارس ضد التكرار: `onError` و`onDone` قد يطلقان معًا
  /// لنفس الانقطاع، وفي بثّ الحدثين معًا يسمع اللاعب «فقد الاتصال» مرتين.
  void _handleLinkDown() {
    final oldChannel = _channel;
    _channel = null;
    unawaited(_subscription?.cancel());
    _subscription = null;
    unawaited(oldChannel?.sink.close());
    if (_closed || _linkDown) return;
    _linkDown = true;
    _events.add({'type': 'connection_lost'});
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_closed) return;
    _reconnectTimer?.cancel();
    final delay = clashReconnectDelay(_reconnectAttempt);
    _reconnectAttempt += 1;
    debugPrint(
      '[COG Client] Reconnecting in ${delay.inSeconds}s '
      '(attempt $_reconnectAttempt)',
    );
    _reconnectTimer = Timer(delay, () {
      _reconnectTimer = null;
      unawaited(_attemptReconnect());
    });
  }

  Future<void> _attemptReconnect() async {
    if (_closed) return;
    try {
      await connect();
    } catch (error) {
      debugPrint('[COG Client] Reconnect attempt failed: $error');
      _scheduleReconnect();
    }
  }

  void _send(Map<String, dynamic> data) {
    if (_channel != null && _channel?.closeCode == null) {
      debugPrint('[COG Client] Outgoing send: ${data['type']}');
      _channel!.sink.add(jsonEncode(data));
    } else {
      // **لا يُسقَط الطلب بصمت.** كان هذا الفرع يكتفي بطبعة تصحيح، فيضغط
      // اللاعب على خيار إجابة ولا يحدث شيء ولا يسمع سببًا. الآن يُبثّ خطأ
      // مفهوم، وتُجدول إعادة اتصال إن لم تكن مجدولة.
      debugPrint(
        '[COG Client] Cannot send ${data['type']}: channel not connected',
      );
      if (!_closed) {
        _events.add({'type': 'error', 'message': 'not_connected'});
        _handleLinkDown();
      }
    }
  }

  /// بثّ حدث محلي على القناة نفسها التي يستمع إليها `GamePanel`.
  ///
  /// **للاختبار وحده.** اختبارات اللوحة لا تستطيع فتح مقبس WebSocket حقيقي،
  /// و`_events` خاصّ؛ فبلا هذه النافذة لا يمكن قياس معالجة أحداث الخادم
  /// (`player_removed` · `answer_submitted` · `connection_lost`) إلا ببدء
  /// خادم فعلي. وهي لا تُستدعى من أي مسار إنتاجي.
  @visibleForTesting
  void emitEventForTest(Map<String, dynamic> event) => _events.add(event);

  void join() {
    _syncedLanguageCode = _languageCode;
    _send({
      'type': 'join',
      'payload': {'languageCode': _languageCode},
    });
  }

  void startGame({
    String category = 'finance',
    String targetLanguage = 'ar',
    int questionCount = 10,
    int roundDurationSeconds = 15,
    String teamMode = 'individual',
    String? teammateId,
  }) {
    _send({
      'type': 'start_game',
      'payload': {
        'category': category,
        'targetLanguage': targetLanguage,
        'questionCount': questionCount,
        'roundDurationSeconds': roundDurationSeconds,
        'teamMode': teamMode,
        if (teammateId != null && teammateId.isNotEmpty)
          'teammateId': teammateId,
      },
    });
  }

  void submitAnswer({required String questionId, required int answerIndex}) {
    _send({
      'type': 'submit_answer',
      'payload': {'questionId': questionId, 'answerIndex': answerIndex},
    });
  }

  void pauseGame() {
    _send({'type': 'pause_game'});
  }

  void resumeGame() {
    _send({'type': 'resume_game'});
  }

  void stopGame() {
    _send({'type': 'stop_game'});
  }

  void addBot({required String difficulty, String languageCode = 'ar'}) {
    _send({
      'type': 'add_bot',
      'payload': {'difficulty': difficulty, 'languageCode': languageCode},
    });
  }

  void removeBot({String? botId}) {
    _send({
      'type': 'remove_bot',
      'payload': {'botId': ?botId},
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

  /// **وضع المتفرج — يُرسَل للخادم لأنه يغيّر من يلعب.**
  ///
  /// كان تبديل الوضع محلياً في الواجهة وحدها: من يُفعّله بعد دخوله يبقى في
  /// `state.players` كلاعب، ومن يدخل متفرجاً ثم يلغيه لا يُضاف أصلاً.
  void setSpectator({
    required String playerId,
    required bool isSpectator,
    String? playerName,
  }) {
    _send({
      'type': 'set_spectator',
      'payload': {
        'playerId': playerId,
        'isSpectator': isSpectator,
        if (playerName != null && playerName.trim().isNotEmpty)
          'playerName': playerName.trim(),
      },
    });
  }

  /// نقل الملكية داخل كائن اللعبة — الملكية تُقرأ من `state.ownerId` هناك.
  void transferOwnership({required String newOwnerId}) {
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

  /// إزالة عضو من المباراة — يُنادى من خطّاف الغرفة `handleMemberRemoved`.
  ///
  /// الرسالة `remove_player` هي عقد المشروع لهذه الحالة: نفسها في «حجر ورقة
  /// مقص» وفي القالب المولِّد. والخادم يرفضها إن لم يكن المُرسِل مالكًا ولم
  /// يكن الهدف هو المُرسِل نفسه (`owner_only`)، ويقبلها بلا أثر إن كان العضو
  /// متفرّجًا أصلًا.
  ///
  /// **ولماذا لا يكفي أن يُغلق المطرود مقبسه؟** لأنه لا يُغلقه فورًا؛ ومقبسه
  /// المفتوح يُبقيه في «من ننتظر إجابتهم» فتنتهي الجولة بمهلتها الكاملة.
  void removePlayer(String playerId, {bool voluntaryLeave = false}) {
    _send({
      'type': 'remove_player',
      'payload': {
        'playerId': playerId,
        if (voluntaryLeave) 'voluntaryLeave': true,
      },
    });
  }

  Future<void> dispose() async {
    // **الإغلاق قبل كل شيء:** يمنع أي جدولة إعادة اتصال من داخل `onDone`
    // الذي سيُطلق عند إغلاق القناة أدناه، فلا يُعيد العميل فتح قناة لغرفة
    // غادرها اللاعب.
    _closed = true;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    try {
      await _subscription?.cancel();
    } catch (_) {}
    try {
      await _channel?.sink.close();
    } catch (_) {}
    _channel = null;
    await _events.close();
  }
}
