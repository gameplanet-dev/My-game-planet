import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:web_socket_channel/io.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

// These two imports must match the existing GamePlanet package paths during import.
import 'package:gameplanet/src/shared/models/room.dart';
import 'package:gameplanet/src/features/games/imported/imported_game_worker_endpoint.dart';
import 'dark_island_local_engine.dart';

class PlaneDropState {
  const PlaneDropState({
    required this.active,
    required this.endsAt,
    required this.jumped,
  });

  final bool active;
  final int endsAt;
  final bool jumped;

  factory PlaneDropState.fromJson(Map<String, dynamic> json) {
    return PlaneDropState(
      active: json['active'] as bool? ?? false,
      endsAt: (json['endsAt'] as num?)?.toInt() ?? 0,
      jumped: json['jumped'] as bool? ?? false,
    );
  }
}

class AirdropState {
  const AirdropState({
    required this.active,
    required this.region,
    required this.distance,
    required this.reward,
    required this.claimed,
  });

  final bool active;
  final String region;
  final int distance;
  final String reward;
  final bool claimed;

  factory AirdropState.fromJson(Map<String, dynamic> json) {
    return AirdropState(
      active: json['active'] as bool? ?? false,
      region: json['region'] as String? ?? 'center',
      distance: (json['distance'] as num?)?.toInt() ?? 25,
      reward: json['reward'] as String? ?? 'attack',
      claimed: json['claimed'] as bool? ?? false,
    );
  }
}

class DarkIslandSnapshot {
  const DarkIslandSnapshot({
    this.phase = 1,
    this.started = false,
    this.paused = false,
    this.guardianId,
    this.role,
    this.region,
    this.distance,
    this.direction,
    this.mode = 'defense',
    this.guardianHealth = 0,
    this.runnerHealth,
    this.runnerCount = 0,
    this.cards = const <String, dynamic>{},
    this.effects = const <String, dynamic>{},
    this.engagement,
    this.attackCooldownMs = 0,
    this.encounterClaim,
    this.immuneMsLeft = 0,
    this.winnerId,
    this.bots = const <Map<String, dynamic>>[],
    this.bannedBots = const <Map<String, dynamic>>[],
    this.planeDrop,
    this.airdrop,
  });

  final int phase;
  final bool started;

  /// **المباراة قائمة لكن موقوفة مؤقتاً.**
  ///
  /// ومنها وحدها يُشتقّ نصّ الحالة `paused` الذي تفهمه الغرفة المشتركة:
  /// `ImportedGameIntegration.activeStatuses` تحمل `in_progress` و`paused`
  /// معاً، فالإيقاف المؤقت لا يُخرج المباراة من «جارية» — وهو الصواب، وإلا
  /// عادت مؤثرات الخلفية واختفت أزرار المالك في منتصف الاستراحة.
  final bool paused;
  final String? guardianId;
  final String? role;
  final String? region;
  final int? distance;
  final String? direction;
  final String mode;
  final int guardianHealth;
  final int? runnerHealth;

  /// عدد الهاربين كما يحسبه الخادم (يشمل من لم يُضبط بعد).
  ///
  /// يُقرأ **لحكم الظهور** لا للعرض: زرّ «أين الرفاق؟» لا معنى له إذا لم يكن
  /// للهارب رفيق، انظر د٩.
  final int runnerCount;
  final Map<String, dynamic> cards;

  /// سريان التأثيرات الزمنية، **محسوباً على الخادم** (`speed` · `invisibility`).
  ///
  /// ولا يُحسب في العميل من `cards['speedUntil']` لأن تلك قيمة بميقات الخادم:
  /// مقارنتها بساعة الجهاز تجعل الحكم على قدرة قائمة رهناً بضبط ساعة المستخدم.
  final Map<String, dynamic> effects;
  final Map<String, dynamic>? engagement;
  final int attackCooldownMs;
  final Map<String, dynamic>? encounterClaim;
  final String? winnerId;
  final List<Map<String, dynamic>> bots;
  final List<Map<String, dynamic>> bannedBots;
  final PlaneDropState? planeDrop;
  final AirdropState? airdrop;

  /// **ما تبقّى من تحصين ما بعد الهبوط، بالميلي ثانية.**
  ///
  /// يُعلن للاعب لأن الإقصاء أثناءه ممنوع على الخادم — فلو بقي صامتاً لسمع
  /// اللاعب أن هجوم الحارسة لا يصل إليه بلا سبب، وظنّه عطلاً لا حماية. وهو
  /// **متبقٍّ لا وقت مطلق** لسبب `effects` نفسه: ساعة الجهاز ليست ساعة الخادم.
  final int immuneMsLeft;

  factory DarkIslandSnapshot.fromJson(Map<String, dynamic> json) {
    return DarkIslandSnapshot(
      phase: (json['phase'] as num?)?.toInt() ?? 1,
      started: json['started'] as bool? ?? false,
      paused: json['paused'] as bool? ?? false,
      guardianId: json['guardianId'] as String?,
      role: json['role'] as String?,
      region: json['region'] as String?,
      distance: (json['distance'] as num?)?.toInt(),
      direction: json['direction'] as String?,
      mode: json['mode'] as String? ?? 'defense',
      guardianHealth: (json['guardianHealth'] as num?)?.toInt() ?? 0,
      runnerHealth: (json['runnerHealth'] as num?)?.toInt(),
      runnerCount: (json['runnerCount'] as num?)?.toInt() ?? 0,
      cards: Map<String, dynamic>.from(json['cards'] as Map? ?? const {}),
      effects: Map<String, dynamic>.from(json['effects'] as Map? ?? const {}),
      engagement: json['engagement'] == null
          ? null
          : Map<String, dynamic>.from(json['engagement'] as Map),
      attackCooldownMs: (json['attackCooldownMs'] as num?)?.toInt() ?? 0,
      encounterClaim: json['encounterClaim'] == null
          ? null
          : Map<String, dynamic>.from(json['encounterClaim'] as Map),
      immuneMsLeft: (json['immuneMsLeft'] as num?)?.toInt() ?? 0,
      winnerId: json['winnerId'] as String?,
      bots: (json['bots'] as List? ?? const [])
          .whereType<Map>()
          .map((bot) => Map<String, dynamic>.from(bot))
          .toList(growable: false),
      bannedBots: (json['bannedBots'] as List? ?? const [])
          .whereType<Map>()
          .map((bot) => Map<String, dynamic>.from(bot))
          .toList(growable: false),
      planeDrop: json['planeDrop'] == null
          ? null
          : PlaneDropState.fromJson(
              Map<String, dynamic>.from(json['planeDrop'] as Map),
            ),
      airdrop: json['airdrop'] == null
          ? null
          : AirdropState.fromJson(
              Map<String, dynamic>.from(json['airdrop'] as Map),
            ),
    );
  }

  DarkIslandSnapshot copyWith({
    int? phase,
    bool? started,
    bool? paused,
    String? guardianId,
    String? role,
    String? region,
    int? distance,
    String? direction,
    String? mode,
    int? guardianHealth,
    int? runnerHealth,
    int? runnerCount,
    Map<String, dynamic>? cards,
    Map<String, dynamic>? effects,
    Map<String, dynamic>? engagement,
    int? attackCooldownMs,
    Map<String, dynamic>? encounterClaim,
    int? immuneMsLeft,
    String? winnerId,
    List<Map<String, dynamic>>? bots,
    List<Map<String, dynamic>>? bannedBots,
    PlaneDropState? planeDrop,
    AirdropState? airdrop,
  }) {
    return DarkIslandSnapshot(
      phase: phase ?? this.phase,
      started: started ?? this.started,
      paused: paused ?? this.paused,
      guardianId: guardianId ?? this.guardianId,
      role: role ?? this.role,
      region: region ?? this.region,
      distance: distance ?? this.distance,
      direction: direction ?? this.direction,
      mode: mode ?? this.mode,
      guardianHealth: guardianHealth ?? this.guardianHealth,
      runnerHealth: runnerHealth ?? this.runnerHealth,
      runnerCount: runnerCount ?? this.runnerCount,
      cards: cards ?? this.cards,
      effects: effects ?? this.effects,
      engagement: engagement ?? this.engagement,
      attackCooldownMs: attackCooldownMs ?? this.attackCooldownMs,
      encounterClaim: encounterClaim ?? this.encounterClaim,
      immuneMsLeft: immuneMsLeft ?? this.immuneMsLeft,
      winnerId: winnerId ?? this.winnerId,
      bots: bots ?? this.bots,
      bannedBots: bannedBots ?? this.bannedBots,
      planeDrop: planeDrop ?? this.planeDrop,
      airdrop: airdrop ?? this.airdrop,
    );
  }
}

class DarkIslandEvent {
  const DarkIslandEvent(this.name, this.data);

  final String name;
  final Map<String, dynamic> data;
}

class DarkIslandError {
  const DarkIslandError(this.code, this.messageKey, [this.data = const {}]);

  final String code;
  final String messageKey;

  /// **حِمل اختياري يرافق الرفض.** بعض الرفض ليس فشلًا بل **انتظار أو انتظار
  /// انتهاء مهلة**، والرسالة النصية وحدها لا تكفي لاعبًا كفيفًا: «انتظر ثانيتين»
  /// لا تقول له كم بقي من الثانية. فيحمل الخادم المدة المتبقية هنا.
  final Map<String, dynamic> data;

  /// المدة المتبقية بالميلي ثانية، إن كان الرفض لأجل مهلة.
  int? get retryAfterMs {
    final value = data['retryAfterMs'];
    if (value is int) return value;
    if (value is num) return value.round();
    return null;
  }
}

/// سجلّ عميل واحد لكل غرفة — **والغرفة هي التي تملكه لا اللوحة.**
///
/// وهذا هو الفرق الذي يحرسه العقد: لو أنشأت اللوحة عميلاً خاصاً بها لصار
/// للغرفة اتصالان وحالتان متناقضان، ولو أغلقته لقطع الاتصال الذي تعتمد عليه
/// الغرفة نفسها (أزرار الإيقاف · إسكات مؤثرات الخلفية · حضور الأصدقاء).
/// فاللوحة **تقرأ** العميل من هنا، والغرفة تفتحه وتُغلقه.
///
/// والتفويض إلى `GameLiveClient.getForRoom` مقصود: مصدر واحد للحقيقة، فلا
/// ينشئ هذا السجلّ نسخة ثانية من العميل نفسه إذا اختلف المساران.
class DarkIslandClientRegistry {
  static GameLiveClient? attachedFor(String roomId) =>
      GameLiveClient._instances[roomId];
}

/// أطول مهلة بين محاولتَي إعادة اتصال. التراجع يبلغه ويثبت عنده.
const Duration kDarkIslandMaxReconnectDelay = Duration(seconds: 8);

/// مهلة المحاولة رقم `attempt` (تبدأ من صفر) في التراجع الأسّي: ١ · ٢ · ٤ · ٨
/// ثم تثبت عند [kDarkIslandMaxReconnectDelay].
///
/// **دالة حرّة لا حساباً داخل `Timer`** — لتُقاس باختبار مباشر. فقيمة تُحسب
/// داخل مؤقّت لا تُقاس إلا بانتظار حقيقي، وانتظار ثماني ثوانٍ في اختبار وحدة
/// يجعل الاختبار لا يُشغَّل أصلاً. فالقيمة هنا، والتوقيت في `_scheduleReconnect`.
///
/// **والقصّ بمقارنة لا بـ`clamp(0, 3)`:** الثلاثة هي لوغاريتم الثمانية، فلو
/// غُيّر الحدّ يوماً لبقيت القصّ عند ثلاث محاولات صامتة — علاقة خفيّة بين
/// رقمين لا يربطهما شيء في الكود. وبالمقارنة يتبع الحدّ نفسُه.
Duration darkIslandReconnectDelay(int attempt) {
  final exponential = Duration(seconds: 1 << attempt.clamp(0, 8));
  return exponential > kDarkIslandMaxReconnectDelay
      ? kDarkIslandMaxReconnectDelay
      : exponential;
}

class GameLiveClient {
  GameLiveClient({required this.room, required this.currentUserId});

  /// أسماء الرسائل الصادرة من العميل والمطابقة لـ game-protocol.json.
  static const protocolClientMessages = <String>[
    'join',
    'start',
    'add_bot',
    'kick_bot',
    'ban_bot',
    'unban_bot',
    'replace_player',
    'move',
    'use_card',
    'query_guardian',
    'query_runners',
    'query_effect_time',
    'claim_encounter',
    'jump_from_plane',
    'claim_airdrop',
  ];

  /// عميل هذه الغرفة، ويُنشأ مرة واحدة عند أول طلب.
  static final Map<String, GameLiveClient> _instances = {};

  static GameLiveClient getForRoom(
    Room room, {
    String? currentUserId,
  }) {
    final uid = currentUserId ?? (room.ownerId.isNotEmpty ? room.ownerId : 'player');
    final existing = _instances[room.id];
    if (existing != null) {
      existing.room = room;
      existing._localEngine?.updateRoom(room);
      if (currentUserId != null && currentUserId.isNotEmpty) {
        existing.currentUserId = currentUserId;
      }
      return existing;
    }
    final created = GameLiveClient(room: room, currentUserId: uid);
    _instances[room.id] = created;
    return created;
  }

  /// تكون الغرفة مؤهّلة للتشغيل المحلّي الأوفلاين متى لم يضمّ أعضاء الغرفة
  /// أيّ بشر إضافيين أو متفرّجين (لاعب بشري واحد أو أقل بدون مستمعين).
  static bool isSoloEligibleRoom(Room room) {
    final humansAndListeners = room.members.where((m) => !m.isBot);
    return humansAndListeners.length <= 1;
  }

  /// يُغلق عميل الغرفة وينزع الاتصال. **يقرؤه `disposeForRoom` في الغرفة.**
  static void disposeForRoom(String roomId) {
    final client = _instances.remove(roomId);
    if (client != null) unawaited(client.dispose());
  }

  Room room;
  String currentUserId;

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  DarkIslandLocalEngine? _localEngine;
  bool _localMode = false;
  bool _handoffInProgress = false;
  Timer? _pendingOfflineDropTimer;
  bool _hasReceivedSnapshot = false;
  bool _fatalAuthFailure = false;
  final _snapshots = StreamController<DarkIslandSnapshot>.broadcast();
  final _events = StreamController<DarkIslandEvent>.broadcast();
  final _errors = StreamController<DarkIslandError>.broadcast();
  final _connection = StreamController<bool>.broadcast();
  final _bots = <Map<String, dynamic>>[];
  final _pendingMessages = <Map<String, dynamic>>[];
  int _requestSequence = 0;
  bool _closed = false;
  Completer<void>? _connecting;

  /// مؤقّت محاولة إعادة الاتصال الجارية — **حارس واحد يمنع محاولتين متزامنتين**.
  ///
  /// ولا يكفي `_connecting` حارساً: هو يمنع فتح مقبسين في اللحظة نفسها، ولا
  /// يمنع أن يُجدَّل مؤقّتان لأن `onError` و`onDone` يقعان للانقطاع الواحد.
  Timer? _reconnectTimer;

  /// عدد المحاولات المتتالية الفاشلة — منه يُشتقّ طول التراجع الأسّي.
  int _reconnectAttempt = 0;

  /// آخر قيمة `spectator` نجح بها اتصال. تُحفظ لأن إعادة الاتصال **يجب أن
  /// تعيد الانضمام بالدور نفسه**.
  ///
  /// **وليس هذا ترفاً:** المتفرّج ينضمّ بـ`role: "spectator"`، ولو أعاد
  /// الاتصال بـ`role: "pending"` لرأى الخادم العضو موجوداً بدور مختلف فردّه
  /// `role_locked` — أي أن المتفرّج **لا يستطيع العودة أصلاً**، وهو عطل صامت
  /// (إعادة اتصال تبدو ناجحة على مستوى المقبس وتفشل على مستوى الانضمام).
  bool _lastSpectator = false;

  /// أُعلن فقد الاتصال ولم يُستعد بعد. يمنع الإعلان مرّتين للانقطاع الواحد.
  bool _disconnected = false;

  Stream<DarkIslandSnapshot> get snapshots => _snapshots.stream;
  Stream<DarkIslandEvent> get events => _events.stream;
  Stream<DarkIslandError> get errors => _errors.stream;
  Stream<bool> get connectionChanges => _connection.stream;
  List<Map<String, dynamic>> get bots => List.unmodifiable(_bots);

  /// آخر لقطة سلطوية وصلت. محفوظة لأنها **مصدر الحالة المشتقّة** أدناه.
  DarkIslandSnapshot _latest = const DarkIslandSnapshot();
  DarkIslandSnapshot get latest => _latest;
  bool get hasSnapshot => _hasReceivedSnapshot;

  /// حالة المباراة بصيغة العقد المشترك: `waiting` · `in_progress` · `finished`.
  ///
  /// **وهي مشتقّة لا مُرسَلة:** خادم جزيرة الظلام يبثّ `started` منطقياً
  /// و`phase` و`winnerId`، بينما الغرفة المشتركة تسأل عن **نصّ حالة** لأن
  /// `ImportedGameIntegration.activeStatuses` مبنية عليه (`in_progress` ·
  /// `paused`). ولو تركتُها فارغة أو أرسلت `started` مكانها لعُدّت المباراة
  /// غير جارية، فعادت مؤثرات الخلفية في منتصف المطاردة — عطل صامت.
  String get gameStatus {
    if (_latest.winnerId != null) return 'finished';
    if (!_latest.started) return 'waiting';
    // **و`paused` حالةُ مباراةٍ قائمة لا نهاية.** الغرفة المشتركة تعدّها جارية
    // (`activeStatuses` تحمل `in_progress` و`paused`)، فيبقى الإيقاف استراحةً
    // **داخل** المباراة لا خروجاً منها — وهو الصواب: مؤثرات الخلفية تبقى
    // موقوفة، وأزرار المالك تبقى ظاهرة، فيمكن الاستئناف من الشاشة نفسها.
    return _latest.paused ? 'paused' : 'in_progress';
  }

  /// هل هذا المستخدم **لاعب فعلي** في المباراة الجارية؟ يقرؤه `isPlayingMatch`.
  ///
  /// ويُبنى على اللقطة السلطوية لا على قائمة أعضاء الغرفة: المتفرّج عضوٌ في
  /// الغرفة وليس لاعباً، ولو خلطتُهما لأُسكتت مؤثرات الخلفية عن متفرّج لا يلعب.
  /// والدور `pending` يعني «منتظر لم يُوزَّع عليه دور» فهو ليس لاعباً بعد.
  bool isPlayer(String userId) {
    final role = _latest.role;
    if (role == null || role == 'pending' || role == 'spectator') return false;
    // الدور سلطوي: الخادم لا يمنح `guardian`/`runner` إلا لمن أدرجهما المالك.
    // لكن اللقطة تصل لكل عميل بدوره هو، فإن كان للمستخدم دور فقد تأكّد.
    if (userId == currentUserId) return true;
    return false;
  }

  /// البوت الوحيد الحاضر، بصيغة العقد (`botParticipant` مفرد).
  ///
  /// والعقد يفرده لأن الغرفة تعرض «من في الغرفة» بوتاً واحداً لكل لعبة في
  /// مسار الإضافة/الطرد/الحظر. والحزمة تدعم أكثر من بوت، فالتصدير هنا
  /// **الأول غير المحظور**، والقائمة الكاملة تبقى في `bots`.
  Map<String, dynamic>? get botParticipant {
    for (final bot in _bots) {
      final id = bot['id'];
      if (id is String && !_bannedBotIds.contains(id)) return bot;
    }
    return null;
  }

  final _bannedBotIds = <String>{};
  final _bannedBots = <Map<String, dynamic>>[];

  /// قائمة البوتات المحظورة في الغرفة.
  List<Map<String, dynamic>> get bannedBots =>
      List<Map<String, dynamic>>.unmodifiable(_bannedBots);

  Set<String> get bannedBotIds => Set<String>.unmodifiable(_bannedBotIds);

  /// يمنع بوتاً من الظهور في «من في الغرفة» بعد حظره.
  void noteBannedBot(String botId) => _bannedBotIds.add(botId);

  /// يرفع الحظر عن بوت فيعود للظهور.
  void noteUnbannedBot(String botId) {
    _bannedBotIds.remove(botId);
    _bannedBots.removeWhere((b) => b['id'] == botId);
  }

  bool get isLocalMode => _localMode;
  bool get isConnected => _localMode || _channel != null;
  bool get _isLiveMatch => _latest.started && _latest.winnerId == null;

  /// يضمن اتصال الغرفة إما بالمحرك المحلي الأوفلاين وإما بالخادم مع مزامنة الأعضاء.
  Future<void> ensureConnected({bool spectator = false}) async {
    if (_closed) return;
    if (isConnected) {
      await syncRoom(room, spectator: spectator);
      return;
    }
    await connect(spectator: spectator);
  }

  /// يفتح الاتصال فعلاً، أو يدخل الوضع المحلي الأوفلاين متى كانت الغرفة فردية.
  Future<void> connect({bool spectator = false, bool identify = true}) async {
    if (_closed) return;
    _lastSpectator = spectator;
    if (isConnected) {
      await syncRoom(room, spectator: spectator);
      return;
    }
    if (isSoloEligibleRoom(room)) {
      _enterLocalMode(room);
      return;
    }
    final pending = _connecting;
    if (pending != null && !pending.isCompleted) return pending.future;
    final completer = Completer<void>();
    _connecting = completer;
    unawaited(completer.future.catchError((Object _) {}));
    try {
      await _openConnection(spectator: spectator, identify: identify);
      if (!completer.isCompleted) completer.complete();
    } catch (error, stack) {
      if (!completer.isCompleted) completer.completeError(error, stack);
      rethrow;
    } finally {
      _connecting = null;
    }
  }

  /// يزامن وضع الاتصال (أوفلاين محلي ↔ أونلاين) عند تغيّر أعضاء الغرفة.
  Future<void> syncRoom(Room nextRoom, {bool? spectator}) async {
    if (_closed || nextRoom.id != room.id) return;
    room = nextRoom;
    if (spectator != null) {
      _lastSpectator = spectator;
    }
    final soloEligible = isSoloEligibleRoom(nextRoom);
    if (_localMode) {
      _localEngine?.updateRoom(nextRoom);
      if (soloEligible) {
        _pendingOfflineDropTimer?.cancel();
        _pendingOfflineDropTimer = null;
        return;
      }
      await _performOnlineHandoff();
      return;
    }
    if (soloEligible &&
        !_handoffInProgress &&
        _channel != null &&
        !_isLiveMatch) {
      await _dropToLocalMode();
    }
  }

  void _enterLocalMode(Room targetRoom) {
    _teardownLocalEngine();
    _localMode = true;
    _handoffInProgress = false;
    _pendingOfflineDropTimer?.cancel();
    _pendingOfflineDropTimer = null;
    _disconnected = false;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _pendingMessages.clear();
    _localEngine = DarkIslandLocalEngine(
      room: targetRoom,
      currentUserId: currentUserId,
      onSnapshot: _applySnapshotPayload,
      onEvent: (name, data, _) => _applyEventPayload(name, data),
      onError: _emitErrorValues,
    );
    _localEngine!.emitCurrentSnapshot();
  }

  void _teardownLocalEngine() {
    _pendingOfflineDropTimer?.cancel();
    _pendingOfflineDropTimer = null;
    _handoffInProgress = false;
    _localEngine?.dispose();
    _localEngine = null;
    _localMode = false;
  }

  Future<void> _closeSocketOnly() async {
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    final sub = _subscription;
    _subscription = null;
    final channel = _channel;
    _channel = null;
    await sub?.cancel();
    try {
      await channel?.sink.close();
    } catch (_) {}
  }

  Future<void> _dropToLocalMode() async {
    if (_closed || _localMode || _isLiveMatch) return;
    await _closeSocketOnly();
    if (_closed) return;
    if (isSoloEligibleRoom(room)) {
      _enterLocalMode(room);
    }
  }

  Future<void> _performOnlineHandoff() async {
    final engine = _localEngine;
    if (!_localMode || engine == null || _handoffInProgress) return;
    final payload = engine.exportForHandoff();
    final hasBotsOrBanned =
        (payload['botParticipants'] as List).isNotEmpty ||
        (payload['bannedBots'] as List).isNotEmpty;
    final hasStateToAdopt = payload['started'] == true || hasBotsOrBanned;

    engine.suspendForHandoff();
    _handoffInProgress = true;
    _localMode = false;
    _pendingMessages.removeWhere((m) => m['type'] == 'adopt_local_match');
    if (hasStateToAdopt) {
      _pendingMessages.add(<String, dynamic>{
        'type': 'adopt_local_match',
        'payload': payload,
      });
    }
    try {
      await connect(spectator: _lastSpectator);
    } catch (_) {
      _restoreLocalAfterHandoffFailure();
    }
  }

  void _restoreLocalAfterHandoffFailure() {
    if (!_handoffInProgress || _closed) return;
    _pendingMessages.removeWhere((m) => m['type'] == 'adopt_local_match');
    _handoffInProgress = false;
    final engine = _localEngine;
    if (engine != null) {
      _localMode = true;
      engine.resumeFromHandoff();
    }
  }

  /// جسم الاتصال: بناء العنوان، والمصادقة، وفتح المقبس، وبثّ `join`.
  Future<void> _openConnection({
    required bool spectator,
    required bool identify,
  }) async {
    final uri = ImportedGameWorkerEndpoint.webSocketUri(
      routePrefix: '/v1/dark-island',
      roomId: room.id,
    );
    final token = await FirebaseAuth.instance.currentUser?.getIdToken(true);
    if (_closed) return;
    if (token == null || token.isEmpty) {
      _fatalAuthFailure = true;
      throw StateError('dark_island_auth_required');
    }
    _fatalAuthFailure = false;
    await _subscription?.cancel();
    _subscription = null;
    final channel = IOWebSocketChannel.connect(
      uri,
      headers: {'Authorization': 'Bearer $token'},
      pingInterval: const Duration(seconds: 25),
      connectTimeout: const Duration(seconds: 10),
    );
    if (_closed) {
      try {
        await channel.sink.close();
      } catch (_) {}
      return;
    }
    _channel = channel;
    try {
      await channel.ready.timeout(const Duration(seconds: 8));
      if (_closed) {
        _channel = null;
        try {
          await channel.sink.close();
        } catch (_) {}
        return;
      }
    } catch (error) {
      // **كل فشل، لا المهلة وحدها.** كان `on TimeoutException` وحده، فأي فشل
      // آخر (رفض المصافحة · رمز غير مقبول · خادم غير قابل للوصول) يُترك فيه
      // `_channel` مضبوطاً على **مقبس ميت**. وأثر ذلك ليس إغفال تنظيف بل
      // **كذبة في `isConnected`**: كل `connect` لاحق يعود فوراً لأن الظاهر
      // «متصل»، و`_send` يكتب في بالوعة مغلقة. أي أن اللوحة تُعلن «تعذر
      // الاتصال» بينما العميل يظنّ نفسه متصلاً — **طريق مسدود دائم بلا خطأ
      // ظاهر**، وهو نفس صنف ع٦ (انقطاع لا يُصلَح ولا يُعلَن).
      //
      // ولا يُقاس هذا هنا باختبار: `_openConnection` يرمي
      // `dark_island_auth_required` قبل بناء المقبس في بيئة الاختبار (لا
      // Firebase)، فالوصول إلى هذا المسار يحتاج خادماً حقيقياً. فالإصلاح
      // **بمنطق لا بقياس**، ويُحرس شكله في
      // `reconnection_contract_test.dart`.
      _channel = null;
      final text = error.toString();
      if (text.contains('401') || text.contains('403')) {
        _fatalAuthFailure = true;
      }
      try {
        await channel.sink.close();
      } catch (_) {
        // المقبس ميت أصلاً؛ الإغلاق هنا تنظيف لا إصلاح.
      }
      throw error is TimeoutException
          ? StateError('dark_island_connection_timeout')
          : error;
    }
    // **يُصفَّر التراجع عند كل اتصال ناجح.** ولو بقي العدّاد مرتفعاً بعد
    // انقطاع طويل لصار أول انقطاع لاحق ينتظر ثماني ثوانٍ بلا سبب — أي أن
    // الانقطاع الثاني يدفع ثمن الأول.
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _reconnectAttempt = 0;
    _disconnected = false;
    _connection.add(true);
    _subscription = channel.stream.listen(
      _handleMessage,
      onError: (Object error, StackTrace stack) {
        _handleDisconnect();
        _errors.add(const DarkIslandError('connection_error', 'connection_error'));
      },
      onDone: _handleDisconnect,
      cancelOnError: false,
    );
    if (identify) {
      // The room decides active roles at the owner's start action. A connected
      // member is only identified here; no guardian/runner role is granted.
      _send('join', <String, dynamic>{
        'userId': currentUserId,
        'role': spectator ? 'spectator' : 'pending',
      });
    }
    _flushPendingMessages();
  }

  /// ما يقع عند فقد المقبس — **موضع واحد لمسارَي `onError` و`onDone`**.
  ///
  /// كان الجسم مكرّراً حرفياً في المسارين (`_channel = null;
  /// _connection.add(false);`)، فأي إصلاح يُضاف في أحدهما يُنسى في الآخر —
  /// والانقطاع واحد وإن تعدّدت أبوابه.
  ///
  /// **ولا يُبلَّغ عن الفقد من هنا بصوت ولا بنصّ:** الإبلاغ مسؤولية اللوحة عبر
  /// `connectionChanges`، لأن العميل قد يكون بلا مستمع أصلاً. ولو أضفنا خطأً
  /// هنا أيضاً لسمع اللاعب **صوتين** للانقطاع الواحد (خطأ الاتصال + إعلان
  /// الفقد)، وهو ما تفاداه `onError` عمداً بإبقاء `connection_error` بلا صوت.
  void _handleDisconnect() {
    if (_closed) return;
    _channel = null;
    // **والطابور يُفرَّغ هنا لا في الاتصال التالي.** غرضه أن يستوعب ما يُرسَل
    // قبل أول اتصال (`add_bot` بعد بناء اللوحة مثلاً) — وهي نافذة قصيرة. أما
    // إبقاؤه خلال انقطاع فيعني أن كل إيماءة وقعت في الانقطاع تُنفَّذ **دفعةً
    // واحدة** عند العودة: حركات قديمة تُنفَّذ متتالية على عالم تغيّر، فيقفز
    // اللاعب في الخريطة قفزة لا يفسّرها شيء وقع. وفقدانها أهون بكثير: اللاعب
    // رأى إعلان الفقد فعلم أن إيماءته لم تُحسب.
    _pendingMessages.clear();
    if (_handoffInProgress) {
      _restoreLocalAfterHandoffFailure();
      return;
    }
    if (_disconnected) return; // مساران لنفس الانقطاع ⇒ إعلان واحد
    _disconnected = true;
    _connection.add(false);
    _scheduleReconnect();
  }

  /// يُجدول محاولة إعادة اتصال بتراجع أسّي: ١ · ٢ · ٤ · ٨ ثم يثبت عند ٨.
  ///
  /// **ولماذا الإعادة ضرورة لا تحسين:** الغرفة تحرس الاتصال
  /// بـ`_importedGameConnectionRoomId`، واللوحة بـ`_connecting` في `initState`،
  /// فـ`connect` تُنادى **مرة واحدة لكل غرفة**. فانقطاع في منتصف مباراة كان
  /// يعني: لا عودة أبداً، وكل إيماءة بعده تُبتلع بصمت — لا خطأ ولا سجّل ولا
  /// صوت. أي أن الانقطاع كان **نهاية صامتة** للمباراة عند لاعب لا يدري.
  ///
  /// **والحدّ الأعلى على المهلة لا على عدد المحاولات**، لأن الغرفة أطول عمراً
  /// من المباراة: اللاعب قد يبقى فيها ساعة، فالتوقّف عن المحاولة بعد دقيقة
  /// يتركه خارجها إلى الأبد. والمهلة الثابتة عند ثماني ثوانٍ تُبقي المحاولة
  /// حيّة بلا أن تُرهق الشبكة.
  ///
  /// **والحارس واحد:** `_reconnectTimer` غير الفارغ يعني محاولة قائمة، فلا
  /// تُجدَّل ثانية. ولا يُعاد استعمال حارس `_connecting` هنا لأن دلالته
  /// «اتصال قيد الفتح» لا «إعادة قيد الانتظار» — وخلط الدلالتين هو نفسه عطل
  /// الجمود الذاتي الذي يحرسه `connection_test.dart`.
  void _scheduleReconnect() {
    if (_closed || _reconnectTimer != null) return;
    final delay = _fatalAuthFailure
        ? const Duration(seconds: 24)
        : darkIslandReconnectDelay(_reconnectAttempt);
    _reconnectAttempt += 1;
    _reconnectTimer = Timer(delay, () async {
      // يُفرَّغ **قبل** المحاولة، وإلا رأى مسار الفشل أدناه الحارس قائماً
      // فلم يُجدول شيئاً ⇒ محاولة واحدة ثم صمت أبدي.
      _reconnectTimer = null;
      if (_closed || isConnected) return;
      try {
        await connect(spectator: _lastSpectator);
      } catch (_) {
        // فشل المحاولة متوقّع ما دام الانقطاع قائماً، و**لا يمرّ على
        // `onError`** (تلك خاصّة بمقبس مفتوح انقطع، لا بفتح فاشل) — فلو لم
        // نُجدول هنا لتوقّفت الإعادة عند أول فشل بلا أثر يُذكر.
        _scheduleReconnect();
      }
    });
  }

  void addBot({required String languageCode, required String difficulty}) {
    if (_localMode && _localEngine != null) {
      _localEngine!.addBot(languageCode: languageCode, difficulty: difficulty);
      return;
    }
    _send('add_bot', <String, dynamic>{
      'roomId': room.id,
      'languageCode': languageCode,
      'difficulty': difficulty,
    });
  }

  void kickBot(String botId) {
    if (_localMode && _localEngine != null) {
      _localEngine!.kickBot(botId);
      return;
    }
    _send('kick_bot', <String, dynamic>{'botId': botId});
  }

  void banBot(String botId) {
    if (_localMode && _localEngine != null) {
      _localEngine!.banBot(botId);
      return;
    }
    _send('ban_bot', <String, dynamic>{'botId': botId});
  }

  void unbanBot(String botId) {
    if (_localMode && _localEngine != null) {
      _localEngine!.unbanBot(botId);
      return;
    }
    _send('unban_bot', <String, dynamic>{'botId': botId});
  }

  void replacePlayer({
    required String outgoingPlayerId,
    required String incomingPlayerId,
    required String incomingPlayerName,
  }) {
    _send('replace_player', <String, dynamic>{
      'outgoingPlayerId': outgoingPlayerId,
      'incomingPlayerId': incomingPlayerId,
      'incomingPlayerName': incomingPlayerName,
    });
  }

  /// إزالة عضو من المباراة — خطّاف الغرفة `handleMemberRemoved`.
  ///
  /// كان الخطّاف في `room_actions.dart` جسمه فارغاً `{}`، والخادم بلا معالج
  /// `remove_player` أصلاً. فالمطرود يبقى في `game.players` ويُحسب في
  /// `participants` عند البدء ⇒ فشل `invalid_start_setup` بلا سبب ظاهر للمالك.
  void removePlayer(String playerId, {bool voluntaryLeave = false}) {
    _send('remove_player', <String, dynamic>{
      'playerId': playerId,
      if (voluntaryLeave) 'voluntaryLeave': true,
    });
  }

  /// وضع المتفرج — يُرسَل للخادم لأنه صاحب قائمة اللاعبين.
  void setSpectator({
    required String playerId,
    required bool isSpectator,
  }) {
    _send('set_spectator', <String, dynamic>{
      'playerId': playerId,
      'isSpectator': isSpectator,
    });
  }

  /// نقل الملكية داخل كائن اللعبة.
  void transferOwnership({required String newOwnerId}) {
    _send('transfer_ownership', <String, dynamic>{'newOwnerId': newOwnerId});
  }

  void startMatch({
    required String guardianId,
    required List<String> runnerIds,
    required List<String> spectatorIds,
  }) {
    if (_localMode && _localEngine != null) {
      _localEngine!.startMatch(
        guardianId: guardianId,
        runnerIds: runnerIds,
        spectatorIds: spectatorIds,
      );
      return;
    }
    _send('start', <String, dynamic>{
      'ownerId': currentUserId,
      'guardianId': guardianId,
      'runnerIds': runnerIds,
      'spectatorIds': spectatorIds,
    });
  }

  /// **أوامر المالك الثلاثة — بأسماء حجر ورقة مقص نفسها.**
  ///
  /// والغرفة المشتركة تعرض الأزرار من عقد واحد لكل الألعاب، فالأسماء ليست
  /// تفصيلاً داخلياً بل هي ما يجعل الزرّ يعمل. ولم يُضَف هنا أي تفاؤل محلي
  /// (خلافاً لحجر ورقة مقص): الحالة في هذه اللعبة **مشتقّة من اللقطة
  /// السلطوية** (`gameStatus` تقرأ `_latest`)، والخادم يبثّ اللقطة مع كل
  /// أمر، فالتفاؤل المحلي كان سيجعل الشاشة تسبق الخادم ثم ترتدّ إليه — وهو
  /// أسوأ من لحظة انتظار صادقة.
  void stopGame() {
    if (_localMode && _localEngine != null) {
      _localEngine!.stopGame();
      return;
    }
    _send('stop_game', <String, dynamic>{});
    if (!isConnected && !_closed) unawaited(ensureConnected(spectator: _lastSpectator));
  }

  void pauseGame() {
    if (_localMode && _localEngine != null) {
      _localEngine!.pauseGame();
      return;
    }
    _send('pause_game', <String, dynamic>{});
    if (!isConnected && !_closed) unawaited(ensureConnected(spectator: _lastSpectator));
  }

  void resumeGame() {
    if (_localMode && _localEngine != null) {
      _localEngine!.resumeGame();
      return;
    }
    _send('resume_game', <String, dynamic>{});
    if (!isConnected && !_closed) unawaited(ensureConnected(spectator: _lastSpectator));
  }

  void moveForward({int distance = 1}) {
    if (_localMode && _localEngine != null) {
      _localEngine!.move('forward', distance);
      return;
    }
    _sendMove('forward', distance);
  }

  void moveBackward({int distance = 1}) {
    if (_localMode && _localEngine != null) {
      _localEngine!.move('backward', distance);
      return;
    }
    _sendMove('backward', distance);
  }

  void turnForward() {
    if (_localMode && _localEngine != null) {
      _localEngine!.turn('forward');
      return;
    }
    _send('turn', const <String, dynamic>{'direction': 'forward'});
  }

  void turnBackward() {
    if (_localMode && _localEngine != null) {
      _localEngine!.turn('backward');
      return;
    }
    _send('turn', const <String, dynamic>{'direction': 'backward'});
  }

  void moveToNextRegion() {
    if (_localMode && _localEngine != null) {
      _localEngine!.move('next_region', 1);
      return;
    }
    _sendMove('next_region', 1);
  }

  void claimEncounter() {
    if (_localMode && _localEngine != null) {
      _localEngine!.claimEncounter();
      return;
    }
    _send('claim_encounter', <String, dynamic>{});
  }

  void claimAirdrop() {
    if (_localMode && _localEngine != null) {
      _localEngine!.claimAirdrop();
      return;
    }
    _send('claim_airdrop', <String, dynamic>{});
  }

  void useAttack() {
    if (_localMode && _localEngine != null) {
      _localEngine!.useCard('attack');
      return;
    }
    _send('use_card', <String, dynamic>{
      'card': 'attack',
      'targetUserId': null,
    });
  }

  void useRescue(String targetUserId) {
    if (_localMode && _localEngine != null) {
      _localEngine!.useCard('rescue', targetUserId: targetUserId);
      return;
    }
    _send('use_card', <String, dynamic>{
      'card': 'rescue',
      'targetUserId': targetUserId,
    });
  }

  void useSpeed() {
    if (_localMode && _localEngine != null) {
      _localEngine!.useCard('speed');
      return;
    }
    _send('use_card', <String, dynamic>{
      'card': 'speed',
      'targetUserId': null,
    });
  }

  void useInvisibility() {
    if (_localMode && _localEngine != null) {
      _localEngine!.useCard('invisibility');
      return;
    }
    _send('use_card', <String, dynamic>{
      'card': 'invisibility',
      'targetUserId': null,
    });
  }

  void queryGuardian() {
    if (_localMode && _localEngine != null) {
      _localEngine!.queryGuardian();
      return;
    }
    _send('query_guardian', <String, dynamic>{});
  }

  void queryRunners() {
    if (_localMode && _localEngine != null) {
      _localEngine!.queryRunners();
      return;
    }
    _send('query_runners', <String, dynamic>{});
  }

  void queryEffectTime(String effect) {
    if (_localMode && _localEngine != null) {
      _localEngine!.queryEffectTime(effect);
      return;
    }
    _send('query_effect_time', <String, dynamic>{'effect': effect});
  }

  void jumpFromPlane() {
    if (_localMode && _localEngine != null) {
      _localEngine!.jumpFromPlane();
      return;
    }
    _send('jump_from_plane', const <String, dynamic>{});
  }

  void _sendMove(String direction, int distance) {
    _send('move', <String, dynamic>{
      'direction': direction,
      'distance': distance,
    });
  }

  void _flushPendingMessages() {
    final channel = _channel;
    if (channel == null || _closed || _pendingMessages.isEmpty) return;
    for (final message in _pendingMessages) {
      _requestSequence += 1;
      channel.sink.add(jsonEncode(<String, dynamic>{
        'type': message['type'],
        'requestId': 'dark-island-$_requestSequence',
        'payload': message['payload'],
      }));
    }
    _pendingMessages.clear();
  }

  void _send(String type, Map<String, dynamic> payload) {
    final channel = _channel;
    if (channel == null || _closed) {
      if (!_closed) {
        _pendingMessages.add({'type': type, 'payload': payload});
      }
      return;
    }
    _requestSequence += 1;
    channel.sink.add(jsonEncode(<String, dynamic>{
      'type': type,
      'requestId': 'dark-island-$_requestSequence',
      'payload': payload,
    }));
  }

  void _applySnapshotPayload(Map<String, dynamic> payload) {
    if (_closed) return;
    final snapshot = DarkIslandSnapshot.fromJson(payload);
    _hasReceivedSnapshot = true;
    _latest = snapshot;
    if (!snapshot.started &&
        (snapshot.role == 'spectator' || snapshot.role == 'pending')) {
      _lastSpectator = snapshot.role == 'spectator';
    }
    _bots
      ..clear()
      ..addAll(snapshot.bots);
    _bannedBots
      ..clear()
      ..addAll(snapshot.bannedBots);
    _bannedBotIds
      ..clear()
      ..addAll(
        snapshot.bannedBots
            .map((b) => b['id'])
            .whereType<String>(),
      );
    _snapshots.add(snapshot);
  }

  void _applyEventPayload(String eventName, Map<String, dynamic> eventData) {
    if (_closed) return;
    final bot = eventData['bot'];
    if (bot is Map) {
      final normalized = Map<String, dynamic>.from(bot);
      final botId = normalized['id'];
      if (eventName == 'botAdded' || eventName == 'playerReplaced') {
        _bots.removeWhere((entry) => entry['id'] == botId);
        _bots.add(normalized);
        if (botId is String) {
          _bannedBotIds.remove(botId);
          _bannedBots.removeWhere((b) => b['id'] == botId);
        }
        _latest = _latest.copyWith(bots: List.unmodifiable(_bots));
        _snapshots.add(_latest);
      } else if (eventName == 'botRemoved' || eventName == 'botRoomBanned') {
        _bots.removeWhere((entry) => entry['id'] == botId);
        if (eventName == 'botRoomBanned' && botId is String) {
          _bannedBotIds.add(botId);
          _bannedBots.removeWhere((b) => b['id'] == botId);
          _bannedBots.add(normalized);
        }
        _latest = _latest.copyWith(bots: List.unmodifiable(_bots));
        _snapshots.add(_latest);
      } else if (eventName == 'botRoomUnbanned') {
        if (botId is String) {
          _bannedBotIds.remove(botId);
          _bannedBots.removeWhere((b) => b['id'] == botId);
        }
        _latest = _latest.copyWith(bots: List.unmodifiable(_bots));
        _snapshots.add(_latest);
      }
    }
    _events.add(DarkIslandEvent(eventName, eventData));

    if (!_localMode &&
        isSoloEligibleRoom(room) &&
        (eventName == 'match_won' || eventName == 'game_stopped')) {
      _pendingOfflineDropTimer?.cancel();
      final delay = eventName == 'match_won'
          ? const Duration(milliseconds: 1500)
          : const Duration(milliseconds: 200);
      _pendingOfflineDropTimer = Timer(delay, () {
        if (!_closed &&
            !_localMode &&
            isSoloEligibleRoom(room) &&
            !_isLiveMatch) {
          unawaited(_dropToLocalMode());
        }
      });
    }
  }

  void _emitErrorValues(
    String code,
    String messageKey,
    Map<String, dynamic>? data,
  ) {
    if (_closed) return;
    _errors.add(DarkIslandError(code, messageKey, data ?? const {}));
  }

  void _handleMessage(dynamic raw) {
    try {
      final decoded = jsonDecode(raw as String) as Map<String, dynamic>;
      final type = decoded['type'] as String?;
      final payload = Map<String, dynamic>.from(decoded['payload'] as Map? ?? const {});
      switch (type) {
        case 'snapshot':
          if (_handoffInProgress) {
            _handoffInProgress = false;
            _teardownLocalEngine();
          }
          _applySnapshotPayload(payload);
          return;
        case 'event':
          final eventName = payload['name'] as String? ?? 'unknown_event';
          final eventData = Map<String, dynamic>.from(
            payload['data'] as Map? ?? const {},
          );
          if (_handoffInProgress && eventName == 'adopted_local_match') {
            _handoffInProgress = false;
            _teardownLocalEngine();
          }
          _applyEventPayload(eventName, eventData);
          return;
        case 'error':
          final errorData = payload['data'];
          _emitErrorValues(
            payload['code'] as String? ?? 'unknown_error',
            payload['messageKey'] as String? ?? 'unknown_error',
            errorData is Map ? Map<String, dynamic>.from(errorData) : const {},
          );
          return;
        default:
          _errors.add(const DarkIslandError('unknown_message', 'unknown_message'));
          return;
      }
    } catch (_) {
      _errors.add(const DarkIslandError('invalid_server_message', 'invalid_server_message'));
    }
  }

  Future<void> dispose() async {
    _closed = true;
    // **المؤقّت يُلغى أولاً.** و`_closed` وحده لا يكفي: المؤقّت يُقرأ في لحظة
    // انطلاقه لا في لحظة إنشائه، فبين الإغلاق والانطلاق نافذة قد يبدأ فيها
    // اتصال على عميل مُغلق. وإلغاؤه هنا يقطع الشكّ، ويمنع مؤقّتاً معلّقاً من
    // إبقاء العميل حيّاً بعد خروجه من الغرفة.
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _teardownLocalEngine();
    final sub = _subscription;
    _subscription = null;
    final channel = _channel;
    _channel = null;
    _pendingMessages.clear();
    await sub?.cancel();
    try {
      await channel?.sink.close();
    } catch (_) {}
    await _snapshots.close();
    await _events.close();
    await _errors.close();
    await _connection.close();
  }
}
