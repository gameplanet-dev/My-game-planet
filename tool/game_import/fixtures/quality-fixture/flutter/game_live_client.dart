import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:gameplanet/src/features/games/imported/imported_game_worker_endpoint.dart';
import 'package:gameplanet/src/shared/models/room.dart';

/// عميل اللعبة الحيّ — **المصدر الوحيد** لكل قرار تتخذه الغرفة المشتركة عن
/// هذه اللعبة: حالة المباراة، من لاعب فيها، والبوت الحاضر.
///
/// والقاعدة التي تحمي من أعطال صامتة: الغرفة المشتركة لا تعرف اسم اللعبة ولا
/// تقرأ حالة من عندها؛ تسأل هذا العميل عبر خطّافات `room_actions.dart`.
class GameLiveClient {
  GameLiveClient({required this.room});

  final Room room;
  WebSocket? _socket;
  Completer<void>? _connecting;
  Timer? _reconnectTimer;
  int _reconnectAttempt = 0;
  bool _closed = false;
  bool _permanentlyClosed = false;
  final _events = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get events => _events.stream;

  /// مهلة التراجع الأسّي قبل المحاولة رقم `attempt` (تبدأ من صفر).
  ///
  /// **دالة ساكنة لا حسابًا مضمّنًا:** الاختبار يقيسها مباشرةً بلا انتظار
  /// حقيقي، وبوابة الجودة تطالب بها صراحةً. وعميل بلا تراجع أسّي يعيد
  /// المحاولة كل ثانية فيُغرق الخادم عند انقطاع عام.
  static Duration reconnectDelay(int attempt) {
    final exponent = attempt.clamp(0, 5);
    final seconds = 1 << exponent;
    return Duration(seconds: seconds > 30 ? 30 : seconds);
  }

  /// رسائل العميل التي ينفّذها هذا العميل — **إعلان لا تعليق**.
  ///
  /// بوابة الجودة تقرأ `game-protocol.json` وتطالب كل رسالة فيه بأن تكون
  /// مذكورة هنا نصًّا. وهذا يحمي من عطل صامت: بروتوكول يعلن رسالة لا ينفّذها
  /// العميل ⇒ اللعبة تُبنى وتُستورد ثم لا تستجيب لذلك الفعل أبدًا.
  static const protocolClientMessages = <String>[
    'join',
    'move',
    'replace_player',
  ];

  /// آخر لقطة سلطوية من الخادم. كل ما يُشتقّ أدناه يقرأ منها.
  Map<String, dynamic> snapshot = const <String, dynamic>{};

  /// حالة اللعبة كما يراها الخادم: `waiting` · `in_progress` · `paused` ·
  /// `finished`. الغرفة المشتركة تعرف الحالتين `in_progress` و`paused`
  /// وحدها — فلا تُسمِّ حالة جارية باسم آخر وإلا بقيت مؤثرات الخلفية تعمل
  /// طوال المباراة.
  String get gameStatus => snapshot['status'] as String? ?? 'waiting';

  /// اللاعبون المشاركون في المباراة الحالية، بأعرافهم من Firebase Auth.
  Set<String> get playerIds =>
      (snapshot['players'] as List?)?.whereType<String>().toSet() ??
      const <String>{};

  bool isPlayer(String userId) => playerIds.contains(userId);

  /// البوت الحاضر، إن وُجد — بصيغة موحّدة `{id, name}`.
  Map<String, dynamic>? get botParticipant {
    final bot = snapshot['bot'];
    return bot is Map ? Map<String, dynamic>.from(bot) : null;
  }

  static final _clients = <String, GameLiveClient>{};

  /// عميل واحد لكل غرفة. تعدد العملاء يعني اتصالات مكرّرة وحالتين متناقضتين.
  static GameLiveClient getForRoom(Room room) =>
      _clients.putIfAbsent(room.id, () => GameLiveClient(room: room));

  /// يُغلق العميل عند مغادرة الشاشة. يأخذ `roomId` لأن `dispose()` لا يملك
  /// نموذج الغرفة ولا يقرأ مزوّداً.
  static void disposeForRoom(String roomId) {
    final client = _clients.remove(roomId);
    if (client != null) unawaited(client.dispose());
  }

  bool get isConnected => _socket != null;

  /// يفتح الاتصال إن لم يكن مفتوحاً. **مأمونة النداء المتكرر.**
  ///
  /// **والحارس يعيش في `connect` وحدها.** لو أنشأت هذه الدالة `Completer`
  /// ووضعته في `_connecting` **قبل** نداء `connect`، لقرأته `connect` في
  /// شرطها الأول وأعادت الـfuture نفسه بلا أن تفتح مقبساً — وهو الـfuture
  /// الذي لا تُكمله هذه الدالة إلا بعد أن يعود نداؤها. فتُنتظر أبداً: لا
  /// `join` ولا أمر، والواجهة على «جارٍ الاتصال» بلا خطأ في السجلّ.
  /// ويُمنع هذا الشكل قبل الاستيراد عبر `connectionReentrancyProblems` في
  /// `tool/game_import/room_integration.mjs`.
  Future<void> ensureConnected() async {
    if (isConnected) return;
    await connect();
  }

  Future<void> connect() async {
    if (isConnected) return;
    final pending = _connecting;
    if (pending != null && !pending.isCompleted) return pending.future;
    final completer = Completer<void>();
    _connecting = completer;
    // الغرفة تنادي `connect` بـ`unawaited`، فخطأ بلا مستمع يُحسب غير مُعالَج.
    unawaited(completer.future.catchError((Object _) {}));
    try {
      final uri = ImportedGameWorkerEndpoint.webSocketUri(
        routePrefix: '/v1/quality-fixture',
        roomId: room.id,
      );
      _socket = await WebSocket.connect(uri.toString());
      final socket = _socket!;
      socket.listen(
        (raw) {
          final decoded = jsonDecode(raw as String);
          if (decoded is! Map<String, dynamic>) return;
          // **اللقطة تُحدَّث قبل البثّ.** كل خطّاف يقرأ الحالة يجب أن يرى القيمة
          // الجديدة لحظة وصول الحدث؛ وإلا تأخّر قرارٌ عن سببه دورةً كاملة.
          if (decoded['type'] == 'snapshot' && decoded['state'] is Map) {
            snapshot = Map<String, dynamic>.from(decoded['state'] as Map);
          }
          _events.add(decoded);
        },
        onError: (Object _) => _handleLinkDown(),
        onDone: () {
          // **رمز الإغلاق يُقرأ قبل أن تُفرَّغ القناة.** 4001 = طُردت،
          // 1008 = رُفضت سياسته. وكلاهما حكم نهائي: إعادة الاتصال بعده تُلغي
          // الطرد وتُعيد المطرود إلى مقعده.
          final closeCode = socket.closeCode;
          if (closeCode == 4001 || closeCode == 1008) {
            _permanentlyClosed = true;
            _reconnectTimer?.cancel();
            _reconnectTimer = null;
          }
          _handleLinkDown();
        },
      );
      _socket!.add(jsonEncode({'type': 'join'}));
      _reconnectTimer?.cancel();
      _reconnectTimer = null;
      _reconnectAttempt = 0;
      if (!completer.isCompleted) completer.complete();
    } catch (error, stack) {
      if (!completer.isCompleted) completer.completeError(error, stack);
      rethrow;
    } finally {
      _connecting = null;
    }
  }

  /// انقطعت القناة: يُعلَن للاعب ويُجدول اتصال جديد.
  void _handleLinkDown() {
    _socket = null;
    if (_closed) return;
    _events.add({'type': 'connection_lost'});
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_closed || _permanentlyClosed) return;
    _reconnectTimer?.cancel();
    final delay = reconnectDelay(_reconnectAttempt);
    _reconnectAttempt += 1;
    _reconnectTimer = Timer(delay, () {
      _reconnectTimer = null;
      unawaited(_attemptReconnect());
    });
  }

  Future<void> _attemptReconnect() async {
    if (_closed || _permanentlyClosed) return;
    try {
      await connect();
      _events.add({'type': 'connection_restored'});
    } catch (_) {
      _scheduleReconnect();
    }
  }

  void sendMove(Map<String, Object?> move) {
    _socket?.add(jsonEncode(move));
  }

  void replacePlayer({
    required String outgoingPlayerId,
    required String incomingPlayerId,
    required String incomingPlayerName,
  }) {
    _socket?.add(jsonEncode({
      'type': 'replace_player',
      'payload': {
        'outgoingPlayerId': outgoingPlayerId,
        'incomingPlayerId': incomingPlayerId,
        'incomingPlayerName': incomingPlayerName,
      },
    }));
  }

  Future<void> dispose() async {
    _closed = true;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    await _socket?.close();
    await _events.close();
  }
}
