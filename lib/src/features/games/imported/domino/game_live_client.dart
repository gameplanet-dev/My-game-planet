import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:gameplanet/src/features/games/imported/imported_game_worker_endpoint.dart';
import 'package:gameplanet/src/shared/models/room.dart';
import 'package:web_socket_channel/io.dart';

/// عميل ${id} الحيّ — **المصدر الوحيد** لكل قرار تتخذه الغرفة المشتركة عن
/// هذه اللعبة: حالة المباراة، من لاعب فيها، والبوت الحاضر.
///
/// والقاعدة التي تحمي من أعطال صامتة: الغرفة المشتركة لا تعرف اسم اللعبة ولا
/// تقرأ حالة من عندها؛ تسأل هذا العميل عبر خطّافات `room_actions.dart`.
///
/// **إعادة الاتصال:** عند انقطاع القناة (خطأ أو إغلاق) يُجدول العميل محاولة
/// جديدة بتراجع أسّي حتى [GameLiveClient.reconnectMaxDelay]، ويُبثّ حدثان
/// محليان: `connection_lost` عند الانقطاع و`connection_restored` عند نجاح
/// العودة — فيُعلَن للاعب ما يجري بدل أن يموت الاتصال بصمت. وبعد كل عودة
/// ناجحة يُعاد إرسال `join` فيأتي معه `snapshot` جديد من الخادم.
class GameLiveClient {
  GameLiveClient({required this.room});

  /// أطول مهلة بين محاولتَي إعادة اتصال. التراجع الأسّي يبلغه ويثبت عنده.
  ///
  /// **عضو ساكن لا دالة حرّة:** الدوال الحرّة في هذا الملف تُستورد بلا بادئة
  /// داخل لوحة اللعبة، فاسم حرّ عام قد يتصادم مع لعبة أخرى. والعضو الساكن
  /// يُنسب إلى صفّه فلا يتصادم، ويبقى قابلًا للقياس المباشر في الاختبار
  /// (`GameLiveClient.reconnectDelay(3)`) بلا انتظار حقيقي.
  static const Duration reconnectMaxDelay = Duration(seconds: 8);

  /// مهلة المحاولة رقم `attempt` (تبدأ من صفر) في التراجع الأسّي: ١ · ٢ · ٤ · ٨
  /// ثم تثبت عند [reconnectMaxDelay].
  ///
  /// **حساب خالص لا مؤقّتاً حقيقيًا** — لتُقاس باختبار مباشر بلا انتظار. وهي
  /// نفس صيغة اللعبة الشقيقة «جزيرة الظلام»، فلا يفترق سلوك اللعبتين عند
  /// انقطاع الشبكة.
  static Duration reconnectDelay(int attempt) {
    final exponential = Duration(seconds: 1 << attempt.clamp(0, 8));
    return exponential > reconnectMaxDelay ? reconnectMaxDelay : exponential;
  }


  final Room room;
  IOWebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  Completer<void>? _connecting;
  final _events = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get events => _events.stream;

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

  /// هل أُغلق الاتصال **من الخادم بحسم** (طرد أو منع)؟
  ///
  /// **والفرق عن `_closed` جوهري:** `_closed` قرار المستخدم (غادر الشاشة)،
  /// وهذا قرار الخادم (لا تعُد). وكان العميل يعيد الاتصال بعد كل إغلاق بلا
  /// سؤال، فأي طرد يُلغي نفسه: يُغلق الخادم المقبس فيفتحه العميل بعد ثانية،
  /// ويعود المطرود إلى مقعده. والخادم يُعلن الحسم برمز 4001
  /// (`removed_from_room`) أو 1008 (سياسة) — وهما الرمزان الوحيدان اللذان
  /// يعنيان «لا تُعِد المحاولة»، بخلاف 1000 و1001 و1006 التي تعني انقطاعاً.
  bool _permanentlyClosed = false;

  /// آخر لقطة سلطوية من الخادم. كل ما يُشتقّ أدناه يقرأ منها.
  Map<String, dynamic> snapshot = const <String, dynamic>{};

  /// حالة اللعبة كما يراها الخادم: `waiting` · `in_progress` · `paused` ·
  /// `finished`. الغرفة المشتركة تعرف الحالتين `in_progress` و`paused`
  /// وحدها (انظر `ImportedGameIntegration.activeStatuses`) — فلا تُسمِّ
  /// حالة جارية باسم آخر وإلا بقيت مؤثرات الخلفية تعمل طوال المباراة.
  String get gameStatus => snapshot['status'] as String? ?? 'waiting';

  /// اللاعبون المشاركون في المباراة الحالية، بأعرافهم من Firebase Auth.
  Set<String> get playerIds =>
      (snapshot['players'] as List?)?.whereType<String>().toSet() ??
      const <String>{};

  bool isPlayer(String userId) => playerIds.contains(userId);

  List<Map<String, dynamic>> _bots = const [];
  List<Map<String, dynamic>> get bots => _bots;

  /// أول بوت حاضر، إن وُجد — بصيغة موحّدة `{id, displayName, name}`.
  Map<String, dynamic>? get botParticipant {
    if (_bots.isNotEmpty) return _bots.first;
    final bot = snapshot['bot'];
    return bot is Map ? Map<String, dynamic>.from(bot) : null;
  }

  List<Map<String, dynamic>> _bannedBots = const [];
  List<Map<String, dynamic>> get bannedBots => _bannedBots;

  static final _clients = <String, GameLiveClient>{};

  /// عميل واحد لكل غرفة. تعدد العملاء يعني اتصالات مكرّرة وحالتين متناقضتين.
  static GameLiveClient getForRoom(Room room) =>
      _clients.putIfAbsent(room.id, () => GameLiveClient(room: room));

  /// يُغلق العميل عند مغادرة الشاشة. يأخذ `roomId` لأن `dispose()` لا
  /// يملك نموذج الغرفة ولا يقرأ مزوّداً.
  static void disposeForRoom(String roomId) {
    final client = _clients.remove(roomId);
    if (client != null) unawaited(client.dispose());
  }

  static const protocolClientMessages = <String>[
    'join',
    'start_game',
    'stop_game',
    'pause_game',
    'resume_game',
    'add_bot',
    'remove_bot',
    'ban_bot',
    'unban_bot',
    'move',
    'replace_player',
    'remove_player',
    'set_spectator',
    'transfer_ownership',
  ];

  bool get isConnected => _channel != null && _channel?.closeCode == null;

  bool isSpectator(String userId) => !isPlayer(userId);

  void setMemberSpectator(String memberId, bool isSpectator) {
    _send({
      'type': 'set_spectator',
      'payload': {'playerId': memberId, 'isSpectator': isSpectator},
    });
  }

  /// يفتح الاتصال إن لم يكن مفتوحاً. **مأمونة النداء المتكرر.**
  Future<void> ensureConnected({bool spectator = false}) async {
    if (isConnected) return;
    await connect(spectator: spectator);
  }

  /// الحارس الوحيد ضد فتح مقبسين للغرفة نفسها.
  Future<void> connect({bool spectator = false}) async {
    if (isConnected) return;
    // **فتحٌ صريح يُلغي حكم الطرد السابق.** من يعود إلى الشاشة بعد طرده يعود
    // متفرجاً، ولا يُمنع من مشاهدة المباراة إلى الأبد. أما إعادة الاتصال
    // التلقائية فلا تصل إلى هنا أصلاً لأن `_scheduleReconnect` محجوب.
    _permanentlyClosed = false;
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
      final baseUri = ImportedGameWorkerEndpoint.webSocketUri(
        routePrefix: '/v1/domino',
        roomId: room.id,
      );
      final queryParams = <String, String>{
        // **الرمز لا يُرسل في الرابط — في الترويسة وحدها.**
        //
        // الرابط يُسجَّل في سجلات الوسيط وخادم الويب وسجلّات الأخطاء، والرمز
        // هناك اعتماد قابل لإعادة الاستعمال. والترويسة أدناه تحمله، وهي
        // الطريقة الوحيدة التي يقرأها الخادم.
        if (spectator) 'spectator': 'true',
      };
      final uri = queryParams.isNotEmpty
          ? baseUri.replace(queryParameters: queryParams)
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
      await channel.ready.timeout(const Duration(seconds: 8));
      _channel = channel;
      _subscription = channel.stream.listen((raw) {
        try {
          final decoded = jsonDecode(raw as String);
          if (decoded is! Map<String, dynamic>) return;
          if (decoded['type'] == 'snapshot' && decoded['state'] is Map) {
            snapshot = Map<String, dynamic>.from(decoded['state'] as Map);
            final rawBots = snapshot['bots'];
            if (rawBots is List) {
              _bots = rawBots
                  .whereType<Map>()
                  .map((m) => Map<String, dynamic>.from(m))
                  .toList();
            } else {
              final singleBot = snapshot['bot'];
              _bots = singleBot is Map
                  ? <Map<String, dynamic>>[Map<String, dynamic>.from(singleBot)]
                  : const [];
            }
            final rawBanned = snapshot['bannedBots'];
            if (rawBanned is List) {
              _bannedBots = rawBanned
                  .whereType<Map>()
                  .map((m) => Map<String, dynamic>.from(m))
                  .toList();
            }
          } else if (decoded['type'] == 'bot_added' && decoded['bot'] is Map) {
            final added = Map<String, dynamic>.from(decoded['bot'] as Map);
            final id = added['id'] as String?;
            if (id == null || !_bots.any((b) => b['id'] == id)) {
              _bots = <Map<String, dynamic>>[..._bots, added];
            }
          } else if (decoded['type'] == 'bot_removed') {
            final botId = decoded['botId'] as String?;
            _bots = botId == null
                ? (_bots.length <= 1 ? const [] : _bots.sublist(0, _bots.length - 1))
                : _bots.where((b) => b['id'] != botId).toList();
          } else if (decoded['type'] == 'bot_room_banned') {
            final botId = decoded['botId'] as String?;
            if (botId != null) {
              _bots = _bots.where((b) => b['id'] != botId).toList();
              final entry = decoded['bot'] is Map
                  ? Map<String, dynamic>.from(decoded['bot'] as Map)
                  : <String, dynamic>{'id': botId, 'name': botId, 'isBot': true};
              if (!_bannedBots.any((b) => b['id'] == botId)) {
                _bannedBots = <Map<String, dynamic>>[..._bannedBots, entry];
              }
            }
          } else if (decoded['type'] == 'bot_room_unbanned') {
            final botId = decoded['botId'] as String?;
            if (botId != null) {
              _bannedBots = _bannedBots.where((b) => b['id'] != botId).toList();
            }
          }
          _events.add(decoded);
        } catch (e) {
          debugPrint('Error decoding message: $e');
        }
      }, onError: (err) {
        debugPrint('Stream error: $err');
        _handleLinkDown();
      }, onDone: () {
        // **رمز الإغلاق يُقرأ من القناة نفسها قبل أن تُفرَّغ.** `_channel`
        // يُصفَّر في `_handleLinkDown`، فقراءته بعده تعطي `null` دائماً.
        final closeCode = channel.closeCode;
        debugPrint('Stream closed ($closeCode)');
        // 4001 = طُردت من الغرفة، 1008 = رُفضت سياسته. وكلاهما حكم نهائي:
        // إعادة الاتصال بعده تُلغي الحكم.
        if (closeCode == 4001 || closeCode == 1008) {
          _permanentlyClosed = true;
          _reconnectTimer?.cancel();
          _reconnectTimer = null;
        }
        _handleLinkDown();
      });
      _send({'type': 'join'});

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
      debugPrint('connect error: $error');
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
    _channel = null;
    if (_closed || _linkDown) return;
    _linkDown = true;
    _events.add({'type': 'connection_lost'});
    // **ولا إعادة اتصال بعد حكم الطرد.** اللاعب يسمع أنه خرج، ولا يسمع
    // بعدها «استعدت الاتصال» لأنه عاد إلى مقعد أُخرج منه.
    if (_permanentlyClosed) return;
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_closed || _permanentlyClosed) return;
    _reconnectTimer?.cancel();
    final delay = GameLiveClient.reconnectDelay(_reconnectAttempt);
    _reconnectAttempt += 1;
    debugPrint('Reconnecting in ${delay.inSeconds}s (attempt $_reconnectAttempt)');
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
      debugPrint('Reconnect attempt failed: $error');
      _scheduleReconnect();
    }
  }

  void _send(Map<String, dynamic> data) {
    if (_channel != null && _channel?.closeCode == null) {
      _channel!.sink.add(jsonEncode(data));
    } else if (!_closed) {
      // **لا يُسقَط الطلب بصمت.** كان هذا الفرع غائبًا، فيضغط اللاعب على خيار
      // إجابة ولا يحدث شيء ولا يسمع سببًا. الآن يُبثّ خطأ مفهوم، وتُجدول إعادة
      // اتصال إن لم تكن مجدولة.
      debugPrint('Cannot send: channel not connected');
      _events.add({'type': 'error', 'message': 'not_connected'});
      _handleLinkDown();
    }
  }

  void sendMove(Map<String, Object?> move) {
    _send(move);
  }

  void startGame({Map<String, dynamic>? settings}) {
    // **والحمولة تُحذف من الرسالة إن كانت `null`** بعلامة العنصر الواعي
    // بالعدم (`?settings`): إرسال `payload: null` يجعل الخادم يقرأ رسالةً
    // بلا إعدادات فيرفضها بـ`invalid_target_score` بدل أن يستعمل الافتراضي.
    _send({'type': 'start_game', 'payload': ?settings});
  }

  void stopGame() {
    _send({'type': 'stop_game'});
  }

  void pauseGame() {
    _send({'type': 'pause_game'});
  }

  void resumeGame() {
    _send({'type': 'resume_game'});
  }

  void addBot({required String difficulty, String languageCode = 'ar'}) {
    _send({
      'type': 'add_bot',
      'payload': {'difficulty': difficulty, 'languageCode': languageCode},
    });
  }

  void removeBot() {
    _send({'type': 'remove_bot'});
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

  void kickBot(String botId) {
    _send({
      'type': 'remove_bot',
      'payload': {'botId': botId},
    });
  }

  void handleMemberRemoved(String memberId, {bool voluntaryLeave = false}) {
    _send({
      'type': 'remove_player',
      'payload': {
        'playerId': memberId,
        if (voluntaryLeave) 'voluntaryLeave': true,
      },
    });
  }

  void handleVoluntaryLeave(String memberId) =>
      handleMemberRemoved(memberId, voluntaryLeave: true);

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

  /// بثّ حدث محلي على القناة نفسها التي يستمع إليها `GamePanel`.
  ///
  /// **للاختبار وحده.** اختبارات اللوحة لا تستطيع فتح مقبس WebSocket حقيقي،
  /// و`_events` خاصّ؛ فبلا هذه النافذة لا يمكن قياس معالجة أحداث الخادم
  /// (`player_removed` · `connection_lost` · `connection_restored`) إلا
  /// ببدء خادم فعلي. وهي لا تُستدعى من أي مسار إنتاجي.
  @visibleForTesting
  void emitEventForTest(Map<String, dynamic> event) => _events.add(event);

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
