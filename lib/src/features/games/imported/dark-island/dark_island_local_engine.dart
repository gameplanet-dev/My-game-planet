import 'dart:async';
import 'dart:math';

import 'package:gameplanet/src/shared/models/room.dart';

const List<String> _darkIslandRegions = [
  'north',
  'south',
  'east',
  'west',
  'center',
];

const int _maxDistance = 50;
const int _planeDropDurationMs = 10000;
const int _postLandingGraceMs = 2000;
const int _engagementStrikeIntervalMs = 2000;
const int _attackCooldownMs = 2000;
const int _speedDurationMs = 120000;
const int _invisibilityDurationMs = 60000;
const int _airdropDelayMs = 30000;
const int _airdropLifetimeMs = 60000;
const int _normalBotIntervalMinMs = 1900;
const int _normalBotIntervalMaxMs = 3500;
const int _hardBotIntervalMinMs = 750;
const int _hardBotIntervalMaxMs = 1300;
const int _maxBotsPerRoom = 3;

const Map<String, List<String>> _universalBotCatalog = {
  'ar': [
    'صانع الانتصار', 'المنافس الصامت', 'حارس التفوّق', 'برق التحدّي', 'العقل المدبّر',
    'صقر الميدان', 'عاصفة الحسم', 'فارس الجولات', 'وميض الليل', 'سيّد الإيقاع',
    'صدى المجد', 'شرارة الفوز', 'درع التكتيك', 'الذكي الهادئ', 'نجم الساحة',
    'النبض السريع', 'رعد التنافس', 'القائد الهادئ', 'قمة التحدي', 'أسطورة اللعب',
  ],
  'fr': [
    'Artisan du Succès', 'Rival Silencieux', 'Maître Stratège', 'Éclair du Défi', 'Esprit Tactique',
    'Faucon de l’Arène', 'Tempête Décisive', 'Chevalier des Manches', 'Lueur Nocturne', 'Maître du Rythme',
    'Écho de Gloire', 'Étincelle Gagnante', 'Bouclier Tactique', 'Génie Calme', 'Étoile de l’Arène',
    'Pouls Rapide', 'Tonnerre du Défi', 'Chef Serein', 'Sommet du Jeu', 'Légende du Jeu',
  ],
  'en': [
    'Victory Crafter', 'Silent Rival', 'Master Strategist', 'Challenge Spark', 'Bright Tactician',
    'Arena Falcon', 'Storm Decider', 'Round Knight', 'Night Gleam', 'Tempo Master',
    'Glory Echo', 'Winning Flash', 'Tactic Shield', 'Calm Genius', 'Arena Star',
    'Swift Pulse', 'Rival Thunder', 'Calm Captain', 'Peak Challenger', 'Play Legend',
  ],
  'es': [
    'Artífice del Triunfo', 'Rival Silencioso', 'Maestro Estratega', 'Rayo del Reto', 'Mente Táctica',
    'Halcón de la Arena', 'Tormenta Decisiva', 'Caballero de Rondas', 'Destello Nocturno', 'Maestro del Ritmo',
    'Eco de Gloria', 'Chispa Ganadora', 'Escudo Táctico', 'Genio Sereno', 'Estrella de la Arena',
    'Pulso Veloz', 'Trueno del Reto', 'Capitán Sereno', 'Cima del Desafío', 'Leyenda del Juego',
  ],
};

class _SpawnPoint {
  const _SpawnPoint({
    required this.region,
    required this.distance,
    required this.direction,
  });

  final String region;
  final int distance;
  final String direction;
}

const _guardianSpawn = _SpawnPoint(
  region: 'center',
  distance: 25,
  direction: 'forward',
);

const List<_SpawnPoint> _runnerSpawns = [
  _SpawnPoint(region: 'north', distance: 0, direction: 'forward'),
  _SpawnPoint(region: 'south', distance: 10, direction: 'forward'),
  _SpawnPoint(region: 'east', distance: 20, direction: 'forward'),
  _SpawnPoint(region: 'west', distance: 30, direction: 'forward'),
];

class _LocalCards {
  _LocalCards({
    required this.attack,
    required this.attackDamage,
    required this.rescue,
    required this.speed,
    required this.invisibility,
  });

  int attack;
  int attackDamage;
  int rescue;
  int speed;
  int invisibility;
  int? speedUntilMs;
  int? invisibilityUntilMs;

  Map<String, dynamic> toSnapshotJson() => {
    'attack': attack,
    'attackDamage': attackDamage,
    'rescue': rescue,
    'speed': speed,
    'invisibility': invisibility,
    'speedUntil': speedUntilMs,
    'invisibilityUntil': invisibilityUntilMs,
  };
}

class _LocalPlayer {
  _LocalPlayer({
    required this.userId,
    required this.role,
    this.displayName,
    this.isBot = false,
    this.botLocale = 'ar',
    this.botDifficulty = 'normal',
    this.region,
    this.distance,
    this.direction,
    this.health,
    this.cards,
  });

  final String userId;
  String role;
  final String? displayName;
  final bool isBot;
  final String botLocale;
  final String botDifficulty;
  String? region;
  int? distance;
  String? direction;
  int? proximityBand;
  bool proximityRetreatAnnounced = false;
  int? health;
  _LocalCards? cards;
  int? lastAttackAtMs;
  int? immuneUntilMs;
}

class _LocalPlaneDrop {
  _LocalPlaneDrop({
    required this.active,
    required this.endsAtMs,
    required this.jumpedRunnerIds,
    required this.runnerOrder,
  });

  bool active;
  int endsAtMs;
  final List<String> jumpedRunnerIds;
  final List<String> runnerOrder;
}

class _LocalAirdrop {
  _LocalAirdrop({
    required this.id,
    required this.region,
    required this.distance,
    required this.reward,
    required this.spawnedAtMs,
    required this.endsAtMs,
  });

  final String id;
  final String region;
  final int distance;
  final String reward;
  final int spawnedAtMs;
  int endsAtMs;
  bool claimed = false;
  String? claimedBy;
}

class _LocalAttackLock {
  _LocalAttackLock.attack({
    required this.userId,
    required this.untilMs,
  }) : kind = 'attack',
       engagedRunnerId = null,
       strike = 0,
       nextStrikeAtMs = null;

  _LocalAttackLock.engagement({
    required this.engagedRunnerId,
    required this.strike,
    required this.nextStrikeAtMs,
  }) : kind = 'engagement',
       userId = null,
       untilMs = null;

  final String kind;
  final String? userId;
  int? untilMs;
  final String? engagedRunnerId;
  int strike;
  int? nextStrikeAtMs;
}

class _EventRecord {
  const _EventRecord(this.name, this.data);

  final String name;
  final Map<String, dynamic> data;
}

/// محرك **جزيرة الظلام** المحلي للعب الفردي مع البوتات دون اتصال بالخادم.
///
/// يطابق قواعد `match.js` في الخادم (المراحل ١-٥، الإنزال الجوي، سلم الاقتراب،
/// الاشتباك بفاصل ثانيتين، الإمداد الجوي، التخفي والسرعة، والبوتات في اللغات الأربع).
/// وعند انضمام لاعب أو متفرج حقيقي للغرفة يصدّر الحالة كاملة عبر [exportForHandoff]
/// لتتبنّاها الخادم فورًا بلا انقطاع.
class DarkIslandLocalEngine {
  DarkIslandLocalEngine({
    required this.room,
    required this.currentUserId,
    required this.onSnapshot,
    required this.onEvent,
    required this.onError,
    Random? random,
    int Function()? nowMs,
  }) : _random = random ?? Random(),
       _clock = nowMs ?? (() => DateTime.now().millisecondsSinceEpoch) {
    _ensureHumanPlayerRegistered();
  }

  Room room;
  final String currentUserId;
  final void Function(Map<String, dynamic> snapshotJson) onSnapshot;
  final void Function(String name, Map<String, dynamic> data, int sequence) onEvent;
  final void Function(String code, String messageKey, Map<String, dynamic>? data) onError;
  final Random _random;
  final int Function() _clock;
  int phase = 1;
  bool started = false;
  bool paused = false;
  int? pausedAtMs;
  String? winnerId;
  String? finalistId;
  String? guardianId;
  final Map<String, _LocalPlayer> _players = {};
  final List<Map<String, dynamic>> _botParticipants = [];
  final List<Map<String, dynamic>> _bannedBots = [];
  int? _botActionAtMs;
  _LocalAttackLock? _attackLock;
  String? _encounterClaimUserId;
  _LocalPlaneDrop? _planeDrop;
  _LocalAirdrop? _airdrop;
  int? _airdropSpawnAtMs;
  int _sequence = 0;
  bool _suspended = false;
  bool _disposed = false;
  Timer? _alarmTimer;

  bool get isLive => started && winnerId == null;

  int _now() => _clock();

  bool _isCallerManager() {
    if (room.ownerId == currentUserId) return true;
    final nonBots = room.members.where((m) => !m.isBot).toList(growable: false);
    return nonBots.length <= 1 && nonBots.every((m) => m.userId == currentUserId);
  }

  String? _displayNameForRoomMember(String userId) {
    for (final m in room.members) {
      if (m.userId == userId && m.displayName.isNotEmpty) return m.displayName;
    }
    return null;
  }

  void _ensureHumanPlayerRegistered() {
    if (_players.containsKey(currentUserId)) return;
    _players[currentUserId] = _LocalPlayer(
      userId: currentUserId,
      role: 'pending',
      displayName: _displayNameForRoomMember(currentUserId),
      region: 'north',
      distance: 0,
      direction: 'forward',
    );
  }

  void updateRoom(Room nextRoom) {
    if (_disposed) return;
    room = nextRoom;
    _ensureHumanPlayerRegistered();
  }

  void emitCurrentSnapshot() {
    if (_disposed || _suspended) return;
    onSnapshot(buildSnapshotJson());
  }

  void addBot({String? languageCode, String difficulty = 'normal'}) {
    if (_disposed) return;
    if (!_isCallerManager()) {
      _emitError('owner_required');
      return;
    }
    if (isLive) {
      _emitError('game_already_started');
      return;
    }
    if (_botParticipants.length >= _maxBotsPerRoom) {
      _emitError('bot_limit_reached');
      return;
    }
    final bot = _chooseRandomBot(
      languageCode: languageCode ?? 'ar',
      difficulty: difficulty,
    );
    if (bot == null) {
      _emitError('no_bots_available');
      return;
    }
    _botParticipants.add(bot);
    _emitAndBroadcast([_EventRecord('botAdded', {'bot': bot})]);
  }

  void kickBot(String botId) {
    if (_disposed) return;
    if (!_isCallerManager()) {
      _emitError('owner_required');
      return;
    }
    if (isLive) {
      _emitError('game_already_started');
      return;
    }
    final cleanId = botId.trim();
    if (cleanId.isEmpty) {
      _emitError('bot_not_found');
      return;
    }
    final idx = _botParticipants.indexWhere((b) => b['id'] == cleanId);
    if (idx < 0) {
      _emitError('bot_not_found');
      return;
    }
    _botParticipants.removeAt(idx);
    _players.remove(cleanId);
    _emitAndBroadcast([
      _EventRecord('botRemoved', {
        'botId': cleanId,
        'bot': {'id': cleanId},
      }),
    ]);
  }

  void banBot(String botId) {
    if (_disposed) return;
    if (!_isCallerManager()) {
      _emitError('owner_required');
      return;
    }
    if (isLive) {
      _emitError('game_already_started');
      return;
    }
    final cleanId = botId.trim();
    if (cleanId.isEmpty) {
      _emitError('bot_not_found');
      return;
    }
    final idx = _botParticipants.indexWhere((b) => b['id'] == cleanId);
    if (idx < 0) {
      _emitError('bot_not_found');
      return;
    }
    final bot = _botParticipants.removeAt(idx);
    _players.remove(cleanId);
    if (!_bannedBots.any((b) => b['id'] == cleanId)) {
      _bannedBots.add(Map<String, dynamic>.from(bot));
    }
    _emitAndBroadcast([_EventRecord('botRoomBanned', {'bot': bot})]);
  }

  void unbanBot(String botId) {
    if (_disposed) return;
    if (!_isCallerManager()) {
      _emitError('owner_required');
      return;
    }
    final cleanId = botId.trim();
    final idx = _bannedBots.indexWhere((b) => b['id'] == cleanId);
    if (idx < 0) {
      _emitError('bot_not_found');
      return;
    }
    final bot = _bannedBots.removeAt(idx);
    _emitAndBroadcast([_EventRecord('botRoomUnbanned', {'bot': bot})]);
  }

  void startMatch({
    required String guardianId,
    required List<String> runnerIds,
    List<String> spectatorIds = const [],
  }) {
    if (_disposed) return;
    if (!_isCallerManager()) {
      _emitError('owner_required');
      return;
    }
    if (isLive) {
      _emitError('match_in_progress');
      return;
    }

    _preparePlayersForNewMatch(spectatorIds.toSet());

    final seatedBotsById = <String, Map<String, dynamic>>{
      for (final bot in _botParticipants) bot['id'] as String: bot,
    };
    final validParticipantIds = <String>{currentUserId, ...seatedBotsById.keys};

    final cleanRunners = runnerIds.toSet().where((id) => id != guardianId).toList();
    final cleanSpectators = spectatorIds
        .toSet()
        .where((id) => id != guardianId && !cleanRunners.contains(id))
        .toList();

    final valid =
        validParticipantIds.contains(guardianId) &&
        cleanRunners.isNotEmpty &&
        cleanRunners.every(validParticipantIds.contains) &&
        cleanSpectators.every((id) => id == currentUserId);
    if (!valid) {
      _emitError('invalid_start_setup');
      return;
    }

    final currentNow = _now();
    phase = 1;
    started = true;
    paused = false;
    pausedAtMs = null;
    winnerId = null;
    finalistId = null;
    this.guardianId = guardianId;
    _attackLock = null;
    _encounterClaimUserId = null;
    _airdrop = null;
    _airdropSpawnAtMs = null;
    _planeDrop = _LocalPlaneDrop(
      active: true,
      endsAtMs: currentNow + _planeDropDurationMs,
      jumpedRunnerIds: [],
      runnerOrder: List<String>.from(cleanRunners),
    );

    final runnerCount = cleanRunners.length;
    for (final uid in [guardianId, ...cleanRunners]) {
      final isGuardian = uid == guardianId;
      final botMeta = seatedBotsById[uid];
      final existing = _players[uid];
      _players[uid] = _LocalPlayer(
        userId: uid,
        role: isGuardian ? 'guardian' : 'runner',
        displayName: botMeta != null
            ? botMeta['displayName'] as String?
            : (existing?.displayName ?? _displayNameForRoomMember(uid)),
        isBot: botMeta != null,
        botLocale: botMeta?['locale'] as String? ?? 'ar',
        botDifficulty: botMeta?['difficulty'] as String? ?? 'normal',
        region: isGuardian ? _guardianSpawn.region : null,
        distance: isGuardian ? _guardianSpawn.distance : null,
        direction: isGuardian ? _guardianSpawn.direction : null,
        health: isGuardian
            ? _phaseGuardianHealth(1, runnerCount)
            : _phaseRunnerHealth(1),
        cards: _makeCards(1, runnerCount, isGuardian ? 'guardian' : 'runner'),
      );
    }

    for (final uid in cleanSpectators) {
      _players[uid] = _LocalPlayer(
        userId: uid,
        role: 'spectator',
        displayName: _displayNameForRoomMember(uid),
      );
    }

    _computeNextBotActionAt(reset: true);
    _emitAndBroadcast([
      _EventRecord('started', {
        'guardianId': guardianId,
        'runnerIds': cleanRunners,
        'spectatorIds': cleanSpectators,
        'bots': _botParticipants.map((b) => Map<String, dynamic>.from(b)).toList(),
        'planeDrop': {'active': true, 'endsAt': _planeDrop!.endsAtMs},
      }),
    ]);
    _scheduleNextAlarm();
  }

  void jumpFromPlane() {
    if (_disposed) return;
    final player = _players[currentUserId];
    if (player == null) {
      _emitError('not_joined');
      return;
    }
    if (!started) {
      _emitError('game_not_started');
      return;
    }
    if (paused) {
      _emitError('match_paused');
      return;
    }
    if (!(_planeDrop?.active ?? false)) {
      _emitError('plane_drop_inactive');
      return;
    }
    if (player.role != 'runner') {
      _emitError('not_allowed');
      return;
    }
    if (_planeDrop!.jumpedRunnerIds.contains(player.userId)) {
      _emitError('already_jumped');
      return;
    }

    _landRunner(player);
    _emitAndBroadcast([
      _EventRecord('runner_jumped', {
        'userId': player.userId,
        'region': player.region,
        'distance': player.distance,
      }),
    ]);

    final activeRunners = _activeRunners();
    if (_planeDrop!.jumpedRunnerIds.length >= activeRunners.length) {
      _finishPlaneDrop();
    } else {
      _scheduleNextAlarm();
    }
  }

  void move(String direction, int distance) {
    if (_disposed) return;
    final player = _validateActiveActionPlayer(blockPlaneDrop: true, blockEngagedDefense: true, spectatorCode: 'spectator_cannot_move');
    if (player == null) return;
    if (direction != 'forward' && direction != 'backward' && direction != 'next_region') {
      _emitError('invalid_move');
      return;
    }

    if (direction == 'next_region') {
      final currentIdx = _darkIslandRegions.indexOf(player.region ?? 'north');
      final nextRegion = _darkIslandRegions[(currentIdx + 1) % _darkIslandRegions.length];
      player.region = nextRegion;
      final events = <_EventRecord>[
        _EventRecord('region_changed', {
          'userId': player.userId,
          'role': player.role,
          'region': nextRegion,
          'surface': _surfaceForRegion(nextRegion),
          'distance': player.distance,
        }),
        ..._proximityNoticesAfterMove(player),
      ];
      _emitAndBroadcast(events);
      return;
    }

    final currentDist = player.distance ?? 0;
    if ((currentDist <= 0 && direction == 'backward') ||
        (currentDist >= _maxDistance && direction == 'forward')) {
      _emitError('wall_collision');
      return;
    }

    final speedOn = _isSpeedActive(player);
    final maxStep = speedOn ? 2 : 1;
    final requested = distance <= 0 ? 1 : min(maxStep, distance);
    final delta = direction == 'forward' ? requested : -requested;
    final nextDist = (currentDist + delta).clamp(0, _maxDistance);
    player.direction = direction;
    player.distance = nextDist;

    final stepProfile = player.role == 'guardian' ? _guardianStepProfile(player) : null;
    final events = <_EventRecord>[
      _EventRecord('moved', {
        'userId': player.userId,
        'role': player.role,
        'region': player.region,
        'surface': _surfaceForRegion(player.region),
        'distance': player.distance,
        'direction': player.direction,
        'stepProfile': ?stepProfile,
      }),
      ..._proximityNoticesAfterMove(player),
    ];
    _emitAndBroadcast(events);
  }

  void turn(String direction) {
    if (_disposed) return;
    final player = _validateActiveActionPlayer(blockPlaneDrop: true, blockEngagedDefense: true, spectatorCode: 'spectator_cannot_move');
    if (player == null) return;
    if (direction != 'forward' && direction != 'backward') {
      _emitError('invalid_turn');
      return;
    }
    player.direction = direction;
    _emitAndBroadcast([
      _EventRecord('turned', {
        'userId': player.userId,
        'role': player.role,
        'direction': player.direction,
      }),
    ]);
  }

  void useCard(String card, {String? targetUserId}) {
    if (_disposed) return;
    final player = _validateActiveActionPlayer(
      blockPlaneDrop: true,
      blockEngagedDefense: false,
      spectatorCode: 'spectator_cannot_use_cards',
    );
    if (player == null) return;

    if (player.role == 'runner' && _isEngaged(player.userId) && card != 'attack') {
      _emitError('engagement_disables_defense');
      return;
    }

    final cards = player.cards;
    if (cards == null) {
      _emitError('out_of_cards');
      return;
    }

    switch (card) {
      case 'attack':
        _useAttack(player, targetUserId: targetUserId);
      case 'speed':
        if (cards.speed <= 0) {
          _emitError('out_of_cards');
          return;
        }
        cards.speed -= 1;
        cards.speedUntilMs = _now() + _speedDurationMs;
        _emitAndBroadcast([
          _EventRecord('speed_activated', {
            'userId': player.userId,
            'role': player.role,
            'durationMs': _speedDurationMs,
          }),
        ]);
        _scheduleNextAlarm();
      case 'invisibility':
        if (cards.invisibility <= 0) {
          _emitError('out_of_cards');
          return;
        }
        cards.invisibility -= 1;
        cards.invisibilityUntilMs = _now() + _invisibilityDurationMs;
        _emitAndBroadcast([
          _EventRecord('invisibility_activated', {
            'userId': player.userId,
            'role': player.role,
            'durationMs': _invisibilityDurationMs,
          }),
        ]);
        _scheduleNextAlarm();
      case 'rescue':
        _useRescue(player, targetUserId: targetUserId);
      default:
        _emitError('invalid_card');
    }
  }

  void claimEncounter() {
    if (_disposed) return;
    final player = _players[currentUserId];
    if (player == null || player.role != 'runner') {
      _emitError('not_allowed');
      return;
    }
    if (player.health != null && player.health! <= 0) {
      _emitError('player_eliminated');
      return;
    }
    if (winnerId != null) {
      _emitError('match_finished');
      return;
    }
    if (paused) {
      _emitError('match_paused');
      return;
    }
    if (phase != 4) {
      _emitError('encounter_not_available');
      return;
    }
    final guardian = _players[guardianId];
    if (guardian == null ||
        player.region != guardian.region ||
        ((player.distance ?? 0) - (guardian.distance ?? 0)).abs() > 6 ||
        !_facing(player, guardian)) {
      _emitError('encounter_conditions_failed');
      return;
    }
    if (_encounterClaimUserId != null && _encounterClaimUserId != player.userId) {
      _emitError('encounter_claimed');
      return;
    }
    _encounterClaimUserId = player.userId;
    _emitAndBroadcast([
      _EventRecord('encounter_claimed', {'userId': player.userId}),
    ]);
  }

  void claimAirdrop() {
    if (_disposed) return;
    final player = _validateActiveActionPlayer(
      blockPlaneDrop: false,
      blockEngagedDefense: true,
      spectatorCode: 'spectator_cannot_claim',
    );
    if (player == null) return;
    final currentAirdrop = _airdrop;
    if (currentAirdrop == null || _now() > currentAirdrop.endsAtMs) {
      _emitError('no_active_airdrop');
      return;
    }
    if (currentAirdrop.claimed) {
      _emitError('airdrop_already_claimed');
      return;
    }
    if (player.region != currentAirdrop.region ||
        ((player.distance ?? 0) - currentAirdrop.distance).abs() > 1) {
      _emitError('airdrop_out_of_range');
      return;
    }
    _applyAirdropClaim(player, currentAirdrop);
    _scheduleDeficitAirdropIfNeeded();
    _scheduleNextAlarm();
  }

  void pauseGame() {
    if (_disposed) return;
    if (!_isCallerManager()) {
      _emitError('owner_required');
      return;
    }
    if (!isLive || paused) return;
    paused = true;
    pausedAtMs = _now();
    _alarmTimer?.cancel();
    _alarmTimer = null;
    _emitAndBroadcast([_EventRecord('game_paused', {})]);
  }

  void resumeGame() {
    if (_disposed) return;
    if (!_isCallerManager()) {
      _emitError('owner_required');
      return;
    }
    if (!isLive || !paused) return;
    final pausedDeltaMs = max(0, _now() - (pausedAtMs ?? _now()));
    _shiftDeadlines(pausedDeltaMs);
    paused = false;
    pausedAtMs = null;
    _computeNextBotActionAt(reset: true);
    _emitAndBroadcast([_EventRecord('game_resumed', {})]);
    _scheduleNextAlarm();
  }

  void stopGame() {
    if (_disposed) return;
    if (!_isCallerManager()) {
      _emitError('owner_required');
      return;
    }
    if (!isLive) return;
    _alarmTimer?.cancel();
    _alarmTimer = null;
    _preparePlayersForNewMatch({});
    started = false;
    winnerId = null;
    guardianId = null;
    finalistId = null;
    phase = 1;
    paused = false;
    pausedAtMs = null;
    _planeDrop = null;
    _airdrop = null;
    _airdropSpawnAtMs = null;
    _botActionAtMs = null;
    _attackLock = null;
    _encounterClaimUserId = null;
    _emitAndBroadcast([_EventRecord('game_stopped', {})]);
  }

  void queryGuardian() {
    if (_disposed) return;
    final player = _players[currentUserId];
    if (player == null || player.role == 'spectator') {
      _emitError('not_allowed');
      return;
    }
    if (player.health != null && player.health! <= 0) {
      _emitError('player_eliminated');
      return;
    }
    if (!started || guardianId == null) {
      _emitError('game_not_ready');
      return;
    }
    final guardian = _players[guardianId];
    if (guardian == null) {
      _emitError('game_not_ready');
      return;
    }
    final hidden = _isInvisible(guardian);
    _sequence += 1;
    onEvent(
      'guardian_query_result',
      hidden
          ? {'hidden': true}
          : {
              'hidden': false,
              'region': guardian.region,
              'distance': guardian.distance,
            },
      _sequence,
    );
  }

  void queryRunners() {
    if (_disposed) return;
    final player = _players[currentUserId];
    if (player == null || (player.role != 'guardian' && player.role != 'runner')) {
      _emitError('not_allowed');
      return;
    }
    if (player.health != null && player.health! <= 0) {
      _emitError('player_eliminated');
      return;
    }
    final runners = _players.values
        .where(
          (p) =>
              p.role == 'runner' &&
              (p.health ?? 0) > 0 &&
              p.region != null &&
              !_isInvisible(p),
        )
        .map(
          (p) => {
            'userId': p.userId,
            'region': p.region,
            'distance': p.distance,
            'health': p.health,
          },
        )
        .toList();
    _sequence += 1;
    onEvent('runners_query_result', {'runners': runners}, _sequence);
  }

  void queryEffectTime(String effect) {
    if (_disposed) return;
    final player = _players[currentUserId];
    if (player == null || player.role == 'spectator' || !started) {
      _emitError('not_allowed');
      return;
    }
    if (player.health != null && player.health! <= 0) {
      _emitError('player_eliminated');
      return;
    }
    if (effect != 'speed' && effect != 'invisibility') {
      _emitError('invalid_effect');
      return;
    }
    final untilMs = effect == 'speed'
        ? player.cards?.speedUntilMs
        : player.cards?.invisibilityUntilMs;
    final refNow = paused && pausedAtMs != null ? pausedAtMs! : _now();
    final remainingMs = untilMs != null && untilMs > refNow ? untilMs - refNow : 0;
    _sequence += 1;
    onEvent(
      'effect_time_result',
      {'effect': effect, 'remainingMs': remainingMs},
      _sequence,
    );
  }

  /// يعطّل المؤقتات مؤقتاً قبل نقل المباراة للخادم.
  void suspendForHandoff() {
    _suspended = true;
    _alarmTimer?.cancel();
    _alarmTimer = null;
  }

  /// يستأنف المؤقتات إذا تعذر الانتقال للخادم (فشل اتصال مثلاً).
  void resumeFromHandoff() {
    if (_disposed) return;
    _suspended = false;
    emitCurrentSnapshot();
    if (isLive && !paused) {
      _scheduleNextAlarm();
    }
  }

  /// يصدّر كامل حالة الغرفة/المباراة بصيغة `adopt_local_match` للخادم.
  Map<String, dynamic> exportForHandoff() {
    final refNow = paused && pausedAtMs != null ? pausedAtMs! : _now();
    int remMs(int? deadlineMs, int maxMs) {
      if (deadlineMs == null || deadlineMs <= refNow) return 0;
      return min(maxMs, deadlineMs - refNow);
    }

    final exportedPlayers = <Map<String, dynamic>>[];
    for (final p in _players.values) {
      final attackRemaining = p.lastAttackAtMs != null
          ? max(0, _attackCooldownMs - (refNow - p.lastAttackAtMs!))
          : 0;
      exportedPlayers.add({
        'userId': p.userId,
        'role': p.role,
        if (p.displayName != null) 'displayName': p.displayName,
        'isBot': p.isBot,
        if (p.isBot) 'botLocale': p.botLocale,
        if (p.isBot) 'botDifficulty': p.botDifficulty,
        'region': p.region,
        'distance': p.distance,
        'direction': p.direction,
        'proximityBand': p.proximityBand,
        'proximityRetreatAnnounced': p.proximityRetreatAnnounced,
        'health': p.health,
        if (p.cards != null)
          'cards': {
            'attack': p.cards!.attack,
            'attackDamage': p.cards!.attackDamage,
            'rescue': p.cards!.rescue,
            'speed': p.cards!.speed,
            'invisibility': p.cards!.invisibility,
          },
        'speedRemainingMs': remMs(p.cards?.speedUntilMs, _speedDurationMs),
        'invisibilityRemainingMs': remMs(p.cards?.invisibilityUntilMs, _invisibilityDurationMs),
        'immuneRemainingMs': remMs(p.immuneUntilMs, _postLandingGraceMs),
        'lastAttackRemainingMs': min(_attackCooldownMs, attackRemaining),
      });
    }

    Map<String, dynamic>? lockJson;
    if (_attackLock != null) {
      if (_attackLock!.kind == 'attack') {
        final rem = remMs(_attackLock!.untilMs, _attackCooldownMs);
        if (rem > 0) {
          lockJson = {
            'kind': 'attack',
            'userId': _attackLock!.userId ?? '',
            'remainingMs': rem,
          };
        }
      } else if (_attackLock!.kind == 'engagement' &&
          _attackLock!.engagedRunnerId != null) {
        lockJson = {
          'kind': 'engagement',
          'engagedRunnerId': _attackLock!.engagedRunnerId,
          'strike': _attackLock!.strike,
          'nextStrikeRemainingMs': remMs(
            _attackLock!.nextStrikeAtMs,
            _engagementStrikeIntervalMs,
          ),
        };
      }
    }

    return {
      'started': isLive,
      'phase': phase,
      'paused': paused,
      'guardianId': guardianId,
      'finalistId': finalistId,
      'botParticipants':
          _botParticipants.map((b) => Map<String, dynamic>.from(b)).toList(),
      'bannedBots':
          _bannedBots.map((b) => Map<String, dynamic>.from(b)).toList(),
      'players': exportedPlayers,
      if (_planeDrop != null)
        'planeDrop': {
          'active': _planeDrop!.active,
          'remainingMs': _planeDrop!.active
              ? remMs(_planeDrop!.endsAtMs, _planeDropDurationMs)
              : 0,
          'jumpedRunnerIds': List<String>.from(_planeDrop!.jumpedRunnerIds),
          'runnerOrder': List<String>.from(_planeDrop!.runnerOrder),
        },
      'attackLock': ?lockJson,
      if (_encounterClaimUserId != null)
        'encounterClaim': {'userId': _encounterClaimUserId},
      if (_airdrop != null)
        'airdrop': {
          'id': _airdrop!.id,
          'region': _airdrop!.region,
          'distance': _airdrop!.distance,
          'reward': _airdrop!.reward,
          'remainingMs': _airdrop!.claimed
              ? 0
              : remMs(_airdrop!.endsAtMs, _airdropLifetimeMs),
          'claimed': _airdrop!.claimed,
          'claimedBy': _airdrop!.claimedBy,
        },
      'airdropSpawnRemainingMs': remMs(_airdropSpawnAtMs, _airdropDelayMs),
    };
  }

  /// يُشغَّل يدوياً في الاختبارات لتنفيذ الدورة الزمنية المستحقة.
  void runDueAlarmForTest() {
    if (_disposed || _suspended) return;
    _onAlarm();
  }

  Map<String, dynamic> buildSnapshotJson() {
    final human = _players[currentUserId];
    final currentNow = paused && pausedAtMs != null ? pausedAtMs! : _now();
    final guardian = guardianId != null ? _players[guardianId] : null;
    final runnerCount = _activeRunners().length;

    int immuneMsLeft = 0;
    if (human?.immuneUntilMs != null && human!.immuneUntilMs! > currentNow) {
      immuneMsLeft = human.immuneUntilMs! - currentNow;
    }

    int attackCooldownMs = 0;
    if (human?.lastAttackAtMs != null) {
      attackCooldownMs = max(
        0,
        _attackCooldownMs - (currentNow - human!.lastAttackAtMs!),
      );
    }

    return {
      'phase': phase,
      'started': started,
      'paused': paused,
      'guardianId': guardianId,
      'role': human?.role,
      'region': human?.region,
      'distance': human?.distance,
      'direction': human?.direction,
      'mode': 'defense',
      'guardianHealth':
          guardian?.health ?? _phaseGuardianHealth(phase, max(1, runnerCount)),
      'runnerHealth': human?.role == 'runner' ? human?.health : null,
      'runnerCount': runnerCount,
      'cards': human?.cards?.toSnapshotJson(),
      'attackCooldownMs': attackCooldownMs,
      'encounterClaim': _encounterClaimUserId != null
          ? {'userId': _encounterClaimUserId}
          : null,
      'immuneMsLeft': immuneMsLeft,
      'effects': {
        'speed':
            human?.cards?.speedUntilMs != null &&
            human!.cards!.speedUntilMs! > currentNow,
        'invisibility':
            human?.cards?.invisibilityUntilMs != null &&
            human!.cards!.invisibilityUntilMs! > currentNow,
      },
      'engagement': _attackLock?.engagedRunnerId != null
          ? {
              'runnerId': _attackLock!.engagedRunnerId,
              'strike': _attackLock!.strike,
              'nextStrikeAt': _attackLock!.nextStrikeAtMs,
            }
          : null,
      'winnerId': winnerId,
      'bots': _botParticipants.map((b) => Map<String, dynamic>.from(b)).toList(),
      'bannedBots':
          _bannedBots.map((b) => Map<String, dynamic>.from(b)).toList(),
      'planeDrop': _planeDrop != null
          ? {
              'active': _planeDrop!.active,
              'endsAt': _planeDrop!.endsAtMs,
              'jumped': _planeDrop!.jumpedRunnerIds.contains(currentUserId),
            }
          : null,
      'airdrop': _airdrop != null
          ? {
              'active':
                  !_airdrop!.claimed && _airdrop!.endsAtMs > currentNow,
              'region': _airdrop!.region,
              'distance': _airdrop!.distance,
              'reward': _airdrop!.reward,
              'claimed': _airdrop!.claimed,
            }
          : null,
    };
  }

  void dispose() {
    _disposed = true;
    _alarmTimer?.cancel();
    _alarmTimer = null;
  }

  // ── Internal Rules & Combat ─────────────────────────────────────────────────

  _LocalPlayer? _validateActiveActionPlayer({
    required bool blockPlaneDrop,
    required bool blockEngagedDefense,
    required String spectatorCode,
  }) {
    final player = _players[currentUserId];
    if (player == null) {
      _emitError('not_joined');
      return null;
    }
    if (player.health != null && player.health! <= 0) {
      _emitError('player_eliminated');
      return null;
    }
    if (player.role == 'spectator') {
      _emitError(spectatorCode);
      return null;
    }
    if (player.role == 'pending' || !started) {
      _emitError('game_not_started');
      return null;
    }
    if (winnerId != null) {
      _emitError('match_finished');
      return null;
    }
    if (paused) {
      _emitError('match_paused');
      return null;
    }
    if (blockPlaneDrop &&
        player.role == 'runner' &&
        (_planeDrop?.active ?? false)) {
      _emitError('plane_drop_in_progress');
      return null;
    }
    if (blockEngagedDefense &&
        player.role == 'runner' &&
        _isEngaged(player.userId)) {
      _emitError('engagement_disables_defense');
      return null;
    }
    return player;
  }

  void _useAttack(_LocalPlayer player, {String? targetUserId}) {
    final cards = player.cards!;
    if (cards.attack <= 0) {
      _emitError('out_of_cards');
      return;
    }

    if (player.role == 'runner') {
      if (targetUserId != null &&
          targetUserId.isNotEmpty &&
          targetUserId != guardianId) {
        _emitError('friendly_fire_disabled');
        return;
      }
      final guardian = guardianId != null ? _players[guardianId] : null;
      if (guardian == null) {
        _emitError('game_not_ready');
        return;
      }

      if (_isEngaged(player.userId)) {
        // الهجمة المضادة أثناء الاشتباك: تصيب الحارسة وتدفعها ٥ أمتار وتفك الاشتباك.
        cards.attack -= 1;
        final damage = max(1, cards.attackDamage);
        guardian.health = max(0, (guardian.health ?? 0) - damage);
        _attackLock = null;
        final knockbackDir =
            (player.distance ?? 0) > (guardian.distance ?? 0) ? -5 : 5;
        guardian.distance = ((guardian.distance ?? 0) + knockbackDir).clamp(
          0,
          _maxDistance,
        );
        player.immuneUntilMs = null;

        _emitAndBroadcast([
          _EventRecord('runner_attack_launched', {
            'attackerId': player.userId,
            'region': player.region,
            'distance': player.distance,
            'damage': damage,
          }),
          _EventRecord('guardian_damaged', {
            'attackerId': player.userId,
            'damage': damage,
            'remaining': guardian.health,
          }),
          _EventRecord('engagement_ended', {
            'runnerId': player.userId,
            'reason': 'counterattack',
            'knockback': 5,
          }),
        ]);
        if ((guardian.health ?? 0) <= 0) {
          _guardianDefeated(player.userId);
        } else {
          _scheduleNextAlarm();
        }
        return;
      }

      if (_attackLock?.kind == 'engagement' &&
          _attackLock?.engagedRunnerId != player.userId) {
        _emitError('guardian_engaged');
        return;
      }

      final cooldownLeft = _attackCooldownRemaining(player);
      if (cooldownLeft > 0) {
        _emitError('one_attack_locked', data: {'retryAfterMs': cooldownLeft});
        return;
      }

      if (player.region != guardian.region) {
        _emitError('attack_wrong_region');
        return;
      }
      if (!_facing(player, guardian)) {
        _emitError('attack_wrong_direction');
        return;
      }
      final gap = ((player.distance ?? 0) - (guardian.distance ?? 0)).abs();
      if (gap > 10) {
        _emitError('attack_out_of_range');
        return;
      }

      if (phase == 4 && _encounterClaimUserId != player.userId) {
        if (_encounterClaimUserId != null) {
          _emitError('encounter_claimed');
          return;
        }
        if (gap <= 6) {
          _encounterClaimUserId = player.userId;
        } else {
          _emitError('encounter_conditions_failed');
          return;
        }
      }

      cards.attack -= 1;
      final damage = max(1, cards.attackDamage);
      guardian.health = max(0, (guardian.health ?? 0) - damage);
      final currentNow = _now();
      player.lastAttackAtMs = currentNow;
      _attackLock = _LocalAttackLock.attack(
        userId: player.userId,
        untilMs: currentNow + _attackCooldownMs,
      );

      _emitAndBroadcast([
        _EventRecord('runner_attack_launched', {
          'attackerId': player.userId,
          'region': player.region,
          'distance': player.distance,
          'damage': damage,
        }),
        _EventRecord('guardian_damaged', {
          'attackerId': player.userId,
          'damage': damage,
          'remaining': guardian.health,
        }),
      ]);
      if ((guardian.health ?? 0) <= 0) {
        _guardianDefeated(player.userId);
      } else {
        _scheduleNextAlarm();
      }
      return;
    }

    // Guardian attacking a runner
    if (_attackLock?.kind == 'engagement') {
      _emitError('one_attack_locked');
      return;
    }
    final cooldownLeft = _attackCooldownRemaining(player);
    if (cooldownLeft > 0) {
      _emitError('one_attack_locked', data: {'retryAfterMs': cooldownLeft});
      return;
    }

    final candidates = _activeRunners()
        .where(
          (r) =>
              !_isImmune(r) &&
              !_isInvisible(r) &&
              r.region != null,
        )
        .toList();
    _LocalPlayer? target;
    if (targetUserId != null && targetUserId.isNotEmpty) {
      target = candidates.where((r) => r.userId == targetUserId).firstOrNull;
      if (target == null) {
        _emitError('no_attack_target');
        return;
      }
    } else {
      final sameReg = candidates
          .where((r) => r.region == player.region)
          .toList()
        ..sort(
          (a, b) =>
              ((a.distance ?? 0) - (player.distance ?? 0)).abs().compareTo(
                    ((b.distance ?? 0) - (player.distance ?? 0)).abs(),
                  ),
        );
      target = sameReg.firstOrNull;
      if (target == null) {
        _emitError(candidates.isEmpty ? 'no_attack_target' : 'attack_wrong_region');
        return;
      }
    }

    if (player.region != target.region) {
      _emitError('attack_wrong_region');
      return;
    }
    if (!_facing(player, target)) {
      _emitError('attack_wrong_direction');
      return;
    }
    final gap = ((player.distance ?? 0) - (target.distance ?? 0)).abs();
    if (gap > 10) {
      _emitError('attack_out_of_range');
      return;
    }

    _executeGuardianAttack(player, target, gap);
  }

  void _executeGuardianAttack(_LocalPlayer guardian, _LocalPlayer target, int gap) {
    final cards = guardian.cards!;
    cards.attack -= 1;
    final damage = phase == 5 ? max(1, cards.attackDamage) : 1;
    target.health = max(0, (target.health ?? 0) - damage);
    final currentNow = _now();
    guardian.lastAttackAtMs = currentNow;

    final events = <_EventRecord>[
      _EventRecord('guardian_attack_launched', {
        'guardianId': guardian.userId,
        'runnerId': target.userId,
        'region': target.region,
        'distance': target.distance,
        'damage': damage,
      }),
      _EventRecord('runner_struck_by_guardian', {
        'guardianId': guardian.userId,
        'runnerId': target.userId,
        'remainingHealth': target.health,
      }),
    ];
    _emitAndBroadcast(events);

    if ((target.health ?? 0) <= 0) {
      _runnerDefeated(target.userId);
      return;
    }
    if (gap <= 3) {
      _startEngagement(target.userId);
    } else {
      _scheduleNextAlarm();
    }
  }

  void _useRescue(_LocalPlayer rescuer, {String? targetUserId}) {
    if (rescuer.role != 'runner') {
      _emitError('not_allowed');
      return;
    }
    if (phase > 3) {
      _emitError('rescue_unavailable');
      return;
    }
    final engagedId = _attackLock?.kind == 'engagement'
        ? _attackLock!.engagedRunnerId
        : null;
    final targetId = targetUserId ?? engagedId;
    if (targetId == null || engagedId == null || targetId != engagedId) {
      _emitError('no_rescue_target');
      return;
    }
    if (targetId == rescuer.userId) {
      _emitError('self_rescue_rejected');
      return;
    }
    final target = _players[targetId];
    if (target == null || (target.health ?? 0) <= 0) {
      _emitError('no_rescue_target');
      return;
    }
    if (rescuer.region != target.region ||
        ((rescuer.distance ?? 0) - (target.distance ?? 0)).abs() > 1) {
      _emitError('rescue_out_of_range');
      return;
    }
    rescuer.cards!.rescue -= 1;
    _attackLock = null;
    target.region = 'center';
    target.distance = 25;
    target.health = min(_phaseRunnerHealth(phase), (target.health ?? 0) + 1);
    _clearProximityForRunner(target);
    _emitAndBroadcast([
      _EventRecord('engagement_ended', {
        'runnerId': target.userId,
        'reason': 'rescued',
      }),
      _EventRecord('runner_rescued', {
        'targetUserId': target.userId,
        'rescuerId': rescuer.userId,
      }),
    ]);
    _scheduleNextAlarm();
  }

  void _startEngagement(String runnerId) {
    final currentNow = _now();
    _attackLock = _LocalAttackLock.engagement(
      engagedRunnerId: runnerId,
      strike: 0,
      nextStrikeAtMs: currentNow + _engagementStrikeIntervalMs,
    );
    _emitAndBroadcast([
      _EventRecord('engagement_started', {'runnerId': runnerId}),
    ]);
    _scheduleNextAlarm();
  }

  void _applyStrikeIfDue() {
    if (!isLive) return;
    final lock = _attackLock;
    if (lock == null ||
        lock.kind != 'engagement' ||
        lock.engagedRunnerId == null ||
        _now() < (lock.nextStrikeAtMs ?? 0)) {
      return;
    }
    final runner = _players[lock.engagedRunnerId];
    final guardian = guardianId != null ? _players[guardianId] : null;
    if (runner == null ||
        (runner.health ?? 0) <= 0 ||
        guardian == null ||
        (guardian.health ?? 0) <= 0) {
      _attackLock = null;
      return;
    }

    lock.strike += 1;
    runner.health = max(0, (runner.health ?? 0) - 1);
    _emitAndBroadcast([
      _EventRecord('runner_struck', {
        'runnerId': runner.userId,
        'strike': lock.strike,
        'remainingHealth': runner.health,
      }),
    ]);

    if ((runner.health ?? 0) <= 0) {
      _attackLock = null;
      _emitAndBroadcast([
        _EventRecord('engagement_ended', {
          'runnerId': runner.userId,
          'reason': 'eliminated',
        }),
      ]);
      _runnerDefeated(runner.userId);
      return;
    }
    lock.nextStrikeAtMs = _now() + _engagementStrikeIntervalMs;
  }

  void _guardianDefeated(String attackerId) {
    final defeatedPhase = phase;
    if (defeatedPhase == 5) {
      _clearMatchTimers();
      winnerId = attackerId;
      _alarmTimer?.cancel();
      _alarmTimer = null;
      _emitAndBroadcast([
        _EventRecord('guardian_defeated', {
          'attackerId': attackerId,
          'phase': defeatedPhase,
        }),
        _EventRecord('match_won', {
          'winnerId': attackerId,
          'winnerRole': 'runner',
          'reason': 'final_guardian_defeated',
        }),
      ]);
      return;
    }

    if (defeatedPhase == 4) {
      finalistId = attackerId;
      phase = 5;
      _attackLock = null;
      _encounterClaimUserId = null;
      _airdrop = null;
      _airdropSpawnAtMs = null;

      for (final p in _players.values) {
        if (p.role == 'runner' && p.userId != attackerId) {
          _markRunnerEliminated(p);
        }
      }
      final finalist = _players[attackerId];
      if (finalist != null) {
        finalist.role = 'runner';
        finalist.health = _phaseRunnerHealth(5);
        finalist.cards = _makeCards(5, 1, 'runner');
        finalist.region = _runnerSpawns[0].region;
        finalist.distance = _runnerSpawns[0].distance;
        finalist.direction = _runnerSpawns[0].direction;
        _clearProximityForRunner(finalist);
      }
      final guardian = _players[guardianId];
      if (guardian != null) {
        guardian.health = _phaseGuardianHealth(5, 1);
        guardian.cards = _makeCards(5, 1, 'guardian');
        guardian.region = _guardianSpawn.region;
        guardian.distance = _guardianSpawn.distance;
        guardian.direction = _guardianSpawn.direction;
      }

      _computeNextBotActionAt(reset: true);
      _emitAndBroadcast([
        _EventRecord('guardian_defeated', {
          'attackerId': attackerId,
          'phase': defeatedPhase,
        }),
        _EventRecord('finalist_qualified', {'finalistId': attackerId}),
        _EventRecord('phase_started', {
          'phase': 5,
          'guardianHealth': guardian?.health ?? _phaseGuardianHealth(5, 1),
          'attackerId': attackerId,
        }),
        _EventRecord('final_start', {'finalistId': attackerId}),
      ]);
      _scheduleNextAlarm();
      return;
    }

    // Phases 1 -> 2, 2 -> 3, 3 -> 4
    phase = defeatedPhase + 1;
    _attackLock = null;
    _encounterClaimUserId = null;
    _airdrop = null;
    _airdropSpawnAtMs = null;

    final aliveRunners = _activeRunners();
    final count = max(1, aliveRunners.length);
    final guardian = _players[guardianId];
    if (guardian != null) {
      guardian.health = _phaseGuardianHealth(phase, count);
      guardian.cards = _makeCards(phase, count, 'guardian');
      guardian.region = _guardianSpawn.region;
      guardian.distance = _guardianSpawn.distance;
      guardian.direction = _guardianSpawn.direction;
    }
    for (var i = 0; i < aliveRunners.length; i++) {
      final runner = aliveRunners[i];
      final spawn = _runnerSpawns[i % _runnerSpawns.length];
      runner.health = _phaseRunnerHealth(phase);
      runner.cards = _makeCards(phase, count, 'runner');
      runner.region = spawn.region;
      runner.distance = spawn.distance;
      runner.direction = spawn.direction;
      _clearProximityForRunner(runner);
    }

    if (phase == 2 || phase == 3) {
      _airdropSpawnAtMs = _now() + _airdropDelayMs;
    }
    _computeNextBotActionAt(reset: true);
    _emitAndBroadcast([
      _EventRecord('guardian_defeated', {
        'attackerId': attackerId,
        'phase': defeatedPhase,
      }),
      _EventRecord('phase_started', {
        'phase': phase,
        'guardianHealth': guardian?.health ?? _phaseGuardianHealth(phase, count),
        'attackerId': attackerId,
      }),
    ]);
    _scheduleNextAlarm();
  }

  void _runnerDefeated(String userId) {
    final runner = _players[userId];
    if (runner != null) {
      _markRunnerEliminated(runner);
    }
    if (_encounterClaimUserId == userId) {
      _encounterClaimUserId = null;
    }
    _emitAndBroadcast([
      _EventRecord('runner_defeated', {'runnerId': userId}),
    ]);
    if (_activeRunners().isEmpty) {
      _clearMatchTimers();
      winnerId = guardianId;
      _alarmTimer?.cancel();
      _alarmTimer = null;
      _emitAndBroadcast([
        _EventRecord('match_won', {
          'winnerId': guardianId,
          'winnerRole': 'guardian',
          'reason': 'all_runners_defeated',
        }),
      ]);
      return;
    }
    _scheduleDeficitAirdropIfNeeded();
    _scheduleNextAlarm();
  }

  void _markRunnerEliminated(_LocalPlayer player) {
    player.health = 0;
    player.cards = null;
    player.role = 'spectator';
    player.region = null;
    player.distance = null;
    player.direction = null;
    player.immuneUntilMs = null;
    _clearProximityForRunner(player);
  }

  void _landRunner(_LocalPlayer runner) {
    final idx = _planeDrop?.runnerOrder.indexOf(runner.userId) ?? -1;
    final spawnIdx = idx >= 0 ? idx : (_planeDrop?.jumpedRunnerIds.length ?? 0);
    final spawn = _runnerSpawns[spawnIdx % _runnerSpawns.length];
    runner.region = spawn.region;
    runner.distance = spawn.distance;
    runner.direction = spawn.direction;
    runner.immuneUntilMs = _now() + _postLandingGraceMs;
    if (_planeDrop != null && !_planeDrop!.jumpedRunnerIds.contains(runner.userId)) {
      _planeDrop!.jumpedRunnerIds.add(runner.userId);
    }
  }

  void _finishPlaneDrop() {
    if (_planeDrop == null || !_planeDrop!.active) return;
    _planeDrop!.active = false;
    if (_activeRunners().isEmpty) {
      _clearMatchTimers();
      winnerId = guardianId;
      _alarmTimer?.cancel();
      _alarmTimer = null;
      _emitAndBroadcast([
        _EventRecord('match_won', {
          'winnerId': guardianId,
          'winnerRole': 'guardian',
          'reason': 'all_runners_defeated',
        }),
      ]);
      return;
    }
    _computeNextBotActionAt(reset: true);
    _emitAndBroadcast([
      _EventRecord('plane_drop_ended', {'active': false}),
    ]);
    _scheduleNextAlarm();
  }

  void _spawnAirdrop() {
    if (!isLive) return;
    final region = _darkIslandRegions[_random.nextInt(_darkIslandRegions.length)];
    final distance = 15 + (_random.nextInt(5) * 5);
    final rewards = phase >= 4
        ? const ['attack', 'speed', 'invisibility', 'health']
        : const ['attack', 'speed', 'health'];
    final reward = _teamHasAttackDeficit()
        ? 'attack'
        : rewards[_random.nextInt(rewards.length)];
    final currentNow = _now();
    final id = 'airdrop_$currentNow';
    _airdrop = _LocalAirdrop(
      id: id,
      region: region,
      distance: distance,
      reward: reward,
      spawnedAtMs: currentNow,
      endsAtMs: currentNow + _airdropLifetimeMs,
    );
    _emitAndBroadcast([
      _EventRecord('airdrop_spawned', {
        'id': id,
        'region': region,
        'distance': distance,
        'reward': reward,
      }),
    ]);
    _scheduleNextAlarm();
  }

  void _applyAirdropClaim(_LocalPlayer claimer, _LocalAirdrop currentAirdrop) {
    currentAirdrop.claimed = true;
    currentAirdrop.claimedBy = claimer.userId;
    final reward = currentAirdrop.reward;
    claimer.cards ??= _makeCards(phase, 1, claimer.role);
    if (claimer.role == 'runner') {
      if (reward == 'attack') {
        claimer.cards!.attack += 1;
      } else if (reward == 'speed') {
        claimer.cards!.speed += 1;
      } else if (reward == 'invisibility') {
        claimer.cards!.invisibility += 1;
      } else if (reward == 'health') {
        final maxHp = _phaseRunnerHealth(phase);
        claimer.health = min(maxHp, (claimer.health ?? 1) + 1);
      }
    } else if (claimer.role == 'guardian') {
      if (reward == 'attack' || reward == 'health') {
        claimer.cards!.attack += 1;
      } else if (reward == 'speed') {
        claimer.cards!.speed += 1;
      } else if (reward == 'invisibility') {
        claimer.cards!.invisibility += 1;
      }
    }
    _emitAndBroadcast([
      _EventRecord('airdrop_claimed', {
        'userId': claimer.userId,
        'role': claimer.role,
        'reward': reward,
        'region': currentAirdrop.region,
        'distance': currentAirdrop.distance,
      }),
    ]);
  }

  bool _teamHasAttackDeficit() {
    final guardian = guardianId != null ? _players[guardianId] : null;
    if (guardian == null || (guardian.health ?? 0) <= 0) return false;
    var totalRunnerDamage = 0;
    for (final runner in _activeRunners()) {
      final count = runner.cards?.attack ?? 0;
      final dmg = runner.cards?.attackDamage ?? 1;
      totalRunnerDamage += count * dmg;
    }
    return totalRunnerDamage < (guardian.health ?? 0);
  }

  void _scheduleDeficitAirdropIfNeeded() {
    if (!isLive || phase > 4) return;
    if (_airdrop != null && !_airdrop!.claimed && _airdrop!.endsAtMs > _now()) {
      return;
    }
    if (_airdropSpawnAtMs != null && _airdropSpawnAtMs! > _now()) return;
    if (_teamHasAttackDeficit()) {
      _airdropSpawnAtMs = _now() + _airdropDelayMs;
    }
  }

  // ── Alarm / Bot AI ──────────────────────────────────────────────────────────

  void _scheduleNextAlarm() {
    _alarmTimer?.cancel();
    _alarmTimer = null;
    if (_disposed || _suspended || !isLive || paused) return;

    final currentNow = _now();
    final deadlines = <int>[];
    if (_planeDrop?.active == true) {
      deadlines.add(_planeDrop!.endsAtMs);
    }
    if (_attackLock?.kind == 'attack' && _attackLock!.untilMs != null) {
      deadlines.add(_attackLock!.untilMs!);
    }
    if (_attackLock?.kind == 'engagement' &&
        _attackLock!.nextStrikeAtMs != null) {
      deadlines.add(_attackLock!.nextStrikeAtMs!);
    }
    if (_airdropSpawnAtMs != null) {
      deadlines.add(_airdropSpawnAtMs!);
    }
    if (_airdrop != null && !_airdrop!.claimed) {
      deadlines.add(_airdrop!.endsAtMs);
    }
    for (final p in _players.values) {
      if (p.cards?.speedUntilMs != null) {
        deadlines.add(p.cards!.speedUntilMs!);
      }
      if (p.cards?.invisibilityUntilMs != null) {
        deadlines.add(p.cards!.invisibilityUntilMs!);
      }
    }
    if (_botActionAtMs != null) {
      deadlines.add(_botActionAtMs!);
    }
    if (deadlines.isEmpty) return;

    final nextAt = deadlines.reduce(min);
    final delayMs = max(25, nextAt - currentNow);
    _alarmTimer = Timer(Duration(milliseconds: delayMs), _onAlarm);
  }

  void _onAlarm() {
    if (_disposed || _suspended || !isLive || paused) return;
    final currentNow = _now();

    if (_planeDrop?.active == true && currentNow >= _planeDrop!.endsAtMs) {
      final unjumped = _activeRunners()
          .where((p) => !_planeDrop!.jumpedRunnerIds.contains(p.userId))
          .toList();
      for (final p in unjumped) {
        _markRunnerEliminated(p);
        _emitAndBroadcast([
          _EventRecord('runner_defeated', {
            'runnerId': p.userId,
            'strike': 3,
            'remainingHealth': 0,
            'reason': 'plane_crash',
          }),
        ]);
      }
      _finishPlaneDrop();
    }
    if (!isLive) return;

    if (_attackLock?.kind == 'attack' &&
        _attackLock!.untilMs != null &&
        currentNow >= _attackLock!.untilMs!) {
      _attackLock = null;
      _emitAndBroadcast([_EventRecord('attack_available', {})]);
    } else if (_attackLock?.kind == 'engagement') {
      _applyStrikeIfDue();
    }
    if (!isLive) return;

    if (_airdropSpawnAtMs != null && currentNow >= _airdropSpawnAtMs!) {
      _airdropSpawnAtMs = null;
      _spawnAirdrop();
    }
    if (_airdrop != null &&
        !_airdrop!.claimed &&
        currentNow >= _airdrop!.endsAtMs) {
      _airdrop = null;
      _emitAndBroadcast([_EventRecord('airdrop_expired', {})]);
      _scheduleDeficitAirdropIfNeeded();
    }

    for (final p in _players.values) {
      if (p.cards?.speedUntilMs != null &&
          currentNow >= p.cards!.speedUntilMs!) {
        p.cards!.speedUntilMs = null;
        _emitAndBroadcast([
          _EventRecord('speed_expired', {
            'userId': p.userId,
            'role': p.role,
          }),
        ]);
      }
      if (p.cards?.invisibilityUntilMs != null &&
          currentNow >= p.cards!.invisibilityUntilMs!) {
        p.cards!.invisibilityUntilMs = null;
        _emitAndBroadcast([
          _EventRecord('invisibility_expired', {
            'userId': p.userId,
            'role': p.role,
          }),
        ]);
      }
    }

    _runDueBotAction();
    if (!isLive) return;
    _computeNextBotActionAt(reset: true);
    _scheduleNextAlarm();
  }

  void _runDueBotAction() {
    if (_botActionAtMs == null || _now() < _botActionAtMs!) return;
    _botActionAtMs = null;
    final activeBots = _players.values
        .where((p) => p.isBot && (p.health ?? 0) > 0 && p.role != 'spectator')
        .toList();
    if (activeBots.isEmpty) return;

    final planeDropActive = _planeDrop?.active ?? false;
    final dueBots = planeDropActive
        ? activeBots
              .where(
                (b) =>
                    b.role == 'runner' &&
                    !_planeDrop!.jumpedRunnerIds.contains(b.userId),
              )
              .toList()
        : activeBots;
    if (dueBots.isEmpty) return;

    final bot = dueBots[_random.nextInt(dueBots.length)];
    if (bot.role == 'guardian') {
      _runBotGuardian(bot);
    } else if (bot.role == 'runner') {
      _runBotRunner(bot);
    }
  }

  void _runBotGuardian(_LocalPlayer bot) {
    if (_planeDrop?.active == true) return;
    if (_attackLock?.kind == 'engagement') return;

    final visibleRunners = _activeRunners()
        .where((r) => !_isInvisible(r) && r.region != null)
        .toList();
    if (visibleRunners.isEmpty) {
      // دورية عمياء عند اختفاء كل الهاربين، مع فحص تصادم لاحتمال الاصطدام الجسدي.
      _patrolBot(bot);
      _checkBotGuardianPhysicalCollision(bot);
      return;
    }

    final sameRegion = visibleRunners
        .where((r) => r.region == bot.region)
        .toList()
      ..sort(
        (a, b) =>
            ((a.distance ?? 0) - (bot.distance ?? 0)).abs().compareTo(
                  ((b.distance ?? 0) - (bot.distance ?? 0)).abs(),
                ),
      );
    final target = sameRegion.firstOrNull ??
        visibleRunners[_random.nextInt(visibleRunners.length)];

    if (_airdrop != null &&
        !_airdrop!.claimed &&
        bot.region == _airdrop!.region &&
        ((bot.distance ?? 0) - _airdrop!.distance).abs() <= 2) {
      if (((bot.distance ?? 0) - _airdrop!.distance).abs() <= 1) {
        _applyAirdropClaim(bot, _airdrop!);
        _scheduleDeficitAirdropIfNeeded();
        return;
      }
      _moveBot(
        bot,
        _airdrop!.distance > (bot.distance ?? 0) ? 'forward' : 'backward',
        1,
      );
      return;
    }

    if (bot.region != target.region) {
      _moveBot(bot, 'next_region', 1);
      return;
    }

    final gap = ((target.distance ?? 0) - (bot.distance ?? 0)).abs();
    final desiredDir =
        (target.distance ?? 0) >= (bot.distance ?? 0) ? 'forward' : 'backward';
    bot.direction = desiredDir;

    if (gap <= 10 &&
        !_isImmune(target) &&
        (bot.cards?.attack ?? 0) > 0 &&
        _attackCooldownRemaining(bot) == 0) {
      _executeGuardianAttack(bot, target, gap);
      return;
    }

    if (gap > 2) {
      if (bot.botDifficulty == 'hard' &&
          gap >= 15 &&
          (bot.cards?.speed ?? 0) > 0 &&
          !_isSpeedActive(bot) &&
          _random.nextDouble() < 0.35) {
        bot.cards!.speed -= 1;
        bot.cards!.speedUntilMs = _now() + _speedDurationMs;
        _emitAndBroadcast([
          _EventRecord('speed_activated', {
            'userId': bot.userId,
            'role': bot.role,
            'durationMs': _speedDurationMs,
          }),
        ]);
        return;
      }
      _moveBot(bot, desiredDir, _isSpeedActive(bot) ? 2 : 1);
      _checkBotGuardianPhysicalCollision(bot);
    }
  }

  void _checkBotGuardianPhysicalCollision(_LocalPlayer guardianBot) {
    if (!isLive || _attackLock != null) return;
    for (final runner in _activeRunners()) {
      if (_isImmune(runner) || runner.region != guardianBot.region) continue;
      if (((runner.distance ?? 0) - (guardianBot.distance ?? 0)).abs() <= 3) {
        _startEngagement(runner.userId);
        return;
      }
    }
  }

  void _runBotRunner(_LocalPlayer bot) {
    if (_planeDrop?.active == true) {
      if (!_planeDrop!.jumpedRunnerIds.contains(bot.userId)) {
        _landRunner(bot);
        _emitAndBroadcast([
          _EventRecord('runner_jumped', {
            'userId': bot.userId,
            'region': bot.region,
            'distance': bot.distance,
          }),
        ]);
        if (_planeDrop!.jumpedRunnerIds.length >= _activeRunners().length) {
          _finishPlaneDrop();
        }
      }
      return;
    }

    if (_isEngaged(bot.userId)) {
      if ((bot.cards?.attack ?? 0) > 0) {
        final guardian = guardianId != null ? _players[guardianId] : null;
        if (guardian != null) {
          bot.cards!.attack -= 1;
          final damage = max(1, bot.cards!.attackDamage);
          guardian.health = max(0, (guardian.health ?? 0) - damage);
          _attackLock = null;
          final knockbackDir =
              (bot.distance ?? 0) > (guardian.distance ?? 0) ? -5 : 5;
          guardian.distance = ((guardian.distance ?? 0) + knockbackDir).clamp(
            0,
            _maxDistance,
          );
          _emitAndBroadcast([
            _EventRecord('runner_attack_launched', {
              'attackerId': bot.userId,
              'region': bot.region,
              'distance': bot.distance,
              'damage': damage,
            }),
            _EventRecord('guardian_damaged', {
              'attackerId': bot.userId,
              'damage': damage,
              'remaining': guardian.health,
            }),
            _EventRecord('engagement_ended', {
              'runnerId': bot.userId,
              'reason': 'counterattack',
              'knockback': 5,
            }),
          ]);
          if ((guardian.health ?? 0) <= 0) {
            _guardianDefeated(bot.userId);
          }
        }
      }
      return;
    }

    if (_airdrop != null && !_airdrop!.claimed && bot.region == _airdrop!.region) {
      final dropGap = ((bot.distance ?? 0) - _airdrop!.distance).abs();
      if (dropGap <= 1) {
        _applyAirdropClaim(bot, _airdrop!);
        _scheduleDeficitAirdropIfNeeded();
        return;
      }
      if (dropGap <= 10) {
        _moveBot(
          bot,
          _airdrop!.distance > (bot.distance ?? 0) ? 'forward' : 'backward',
          _isSpeedActive(bot) ? 2 : 1,
        );
        return;
      }
    }

    final guardian = guardianId != null ? _players[guardianId] : null;
    if (guardian == null) {
      _patrolBot(bot);
      return;
    }

    final guardianVisible = !_isInvisible(guardian);
    if (guardianVisible &&
        bot.region == guardian.region &&
        (bot.cards?.attack ?? 0) > 0 &&
        _attackCooldownRemaining(bot) == 0 &&
        _attackLock?.kind != 'engagement') {
      final gap = ((bot.distance ?? 0) - (guardian.distance ?? 0)).abs();
      if (gap <= 10 &&
          (phase != 4 || gap <= 6 || _encounterClaimUserId == bot.userId)) {
        if (phase == 4 && _encounterClaimUserId == null) {
          _encounterClaimUserId = bot.userId;
        }
        bot.direction =
            (guardian.distance ?? 0) >= (bot.distance ?? 0)
                ? 'forward'
                : 'backward';
        bot.cards!.attack -= 1;
        final damage = max(1, bot.cards!.attackDamage);
        guardian.health = max(0, (guardian.health ?? 0) - damage);
        final currentNow = _now();
        bot.lastAttackAtMs = currentNow;
        _attackLock = _LocalAttackLock.attack(
          userId: bot.userId,
          untilMs: currentNow + _attackCooldownMs,
        );
        _emitAndBroadcast([
          _EventRecord('runner_attack_launched', {
            'attackerId': bot.userId,
            'region': bot.region,
            'distance': bot.distance,
            'damage': damage,
          }),
          _EventRecord('guardian_damaged', {
            'attackerId': bot.userId,
            'damage': damage,
            'remaining': guardian.health,
          }),
        ]);
        if ((guardian.health ?? 0) <= 0) {
          _guardianDefeated(bot.userId);
        }
        return;
      }
      if (gap <= 10) {
        _moveBot(
          bot,
          (bot.distance ?? 0) >= (guardian.distance ?? 0)
              ? 'forward'
              : 'backward',
          _isSpeedActive(bot) ? 2 : 1,
        );
        return;
      }
    }

    if (bot.botDifficulty == 'hard' &&
        (bot.cards?.invisibility ?? 0) > 0 &&
        !_isInvisible(bot) &&
        guardianVisible &&
        bot.region == guardian.region &&
        ((bot.distance ?? 0) - (guardian.distance ?? 0)).abs() <= 12 &&
        _random.nextDouble() < 0.35) {
      bot.cards!.invisibility -= 1;
      bot.cards!.invisibilityUntilMs = _now() + _invisibilityDurationMs;
      _emitAndBroadcast([
        _EventRecord('invisibility_activated', {
          'userId': bot.userId,
          'role': bot.role,
          'durationMs': _invisibilityDurationMs,
        }),
      ]);
      return;
    }

    _patrolBot(bot);
  }

  void _patrolBot(_LocalPlayer bot) {
    if (_random.nextDouble() < 0.2) {
      _moveBot(bot, 'next_region', 1);
      return;
    }
    final dist = bot.distance ?? 25;
    final dir = dist <= 2
        ? 'forward'
        : (dist >= _maxDistance - 2
              ? 'backward'
              : (_random.nextBool() ? 'forward' : 'backward'));
    _moveBot(bot, dir, _isSpeedActive(bot) ? 2 : 1);
  }

  void _moveBot(_LocalPlayer bot, String direction, int step) {
    if (direction == 'next_region') {
      final idx = _darkIslandRegions.indexOf(bot.region ?? 'north');
      bot.region = _darkIslandRegions[(idx + 1) % _darkIslandRegions.length];
      _emitAndBroadcast([
        _EventRecord('region_changed', {
          'userId': bot.userId,
          'role': bot.role,
          'region': bot.region,
          'surface': _surfaceForRegion(bot.region),
          'distance': bot.distance,
        }),
        ..._proximityNoticesAfterMove(bot),
      ]);
      return;
    }
    final currentDist = bot.distance ?? 0;
    final delta = direction == 'forward' ? step : -step;
    final nextDist = (currentDist + delta).clamp(0, _maxDistance);
    if (nextDist == currentDist) return;
    bot.direction = direction;
    bot.distance = nextDist;
    final stepProfile =
        bot.role == 'guardian' ? _guardianStepProfile(bot) : null;
    _emitAndBroadcast([
      _EventRecord('moved', {
        'userId': bot.userId,
        'role': bot.role,
        'region': bot.region,
        'surface': _surfaceForRegion(bot.region),
        'distance': bot.distance,
        'direction': bot.direction,
        'stepProfile': ?stepProfile,
      }),
      ..._proximityNoticesAfterMove(bot),
    ]);
  }

  void _computeNextBotActionAt({bool reset = false}) {
    if (!isLive || paused) {
      _botActionAtMs = null;
      return;
    }
    final activeBots = _players.values
        .where((p) => p.isBot && (p.health ?? 0) > 0 && p.role != 'spectator')
        .toList();
    if (activeBots.isEmpty) {
      _botActionAtMs = null;
      return;
    }
    if (_planeDrop?.active == true) {
      final pendingRunnerBots = activeBots.any(
        (b) =>
            b.role == 'runner' &&
            !_planeDrop!.jumpedRunnerIds.contains(b.userId),
      );
      if (!pendingRunnerBots) {
        _botActionAtMs = null;
        return;
      }
    }
    if (!reset && _botActionAtMs != null && _botActionAtMs! > _now()) {
      return;
    }
    final hasHardBot = activeBots.any((b) => b.botDifficulty == 'hard');
    final minDelay = hasHardBot ? _hardBotIntervalMinMs : _normalBotIntervalMinMs;
    final maxDelay = hasHardBot ? _hardBotIntervalMaxMs : _normalBotIntervalMaxMs;
    final delay = minDelay + _random.nextInt(max(1, maxDelay - minDelay + 1));
    _botActionAtMs = _now() + delay;
  }

  // ── Proximity & Spatial Audio Projection ────────────────────────────────────

  List<_EventRecord> _proximityNoticesAfterMove(_LocalPlayer actor) {
    if (actor.role == 'runner') {
      final guardian = guardianId != null ? _players[guardianId] : null;
      final notice = _evaluateProximityForRunner(actor, guardian);
      return notice == null ? const [] : [notice];
    }
    if (actor.role == 'guardian') {
      final list = <_EventRecord>[];
      for (final runner in _activeRunners()) {
        final notice = _evaluateProximityForRunner(runner, actor);
        if (notice != null) list.add(notice);
      }
      return list;
    }
    return const [];
  }

  _EventRecord? _evaluateProximityForRunner(
    _LocalPlayer runner,
    _LocalPlayer? guardian,
  ) {
    if (guardian == null ||
        runner.role != 'runner' ||
        (runner.health ?? 0) <= 0 ||
        (_planeDrop?.active ?? false) ||
        runner.region == null ||
        guardian.region == null) {
      _clearProximityForRunner(runner);
      return null;
    }
    if (runner.region != guardian.region) {
      _clearProximityForRunner(runner);
      return null;
    }

    final gap = ((runner.distance ?? 0) - (guardian.distance ?? 0)).abs();
    final int? nextBand = gap <= 5
        ? 5
        : (gap <= 8 ? 8 : (gap <= 10 ? 10 : null));
    final engaged = _isEngaged(runner.userId);
    final prevBand = runner.proximityBand;

    if (prevBand == null) {
      if (nextBand == null) return null;
      runner.proximityBand = nextBand;
      runner.proximityRetreatAnnounced = false;
      if (engaged) return null;
      return _EventRecord('guardian_proximity', {
        'userId': runner.userId,
        'kind': 'approach',
        'band': nextBand,
        'distance': gap,
      });
    }

    if (nextBand != null) {
      if (nextBand == prevBand) return null;
      final kind = nextBand < prevBand ? 'approach' : 'retreat';
      runner.proximityBand = nextBand;
      runner.proximityRetreatAnnounced = false;
      if (engaged) return null;
      return _EventRecord('guardian_proximity', {
        'userId': runner.userId,
        'kind': kind,
        'band': nextBand,
        'distance': gap,
      });
    }

    runner.proximityBand = null;
    if (runner.proximityRetreatAnnounced || engaged) return null;
    runner.proximityRetreatAnnounced = true;
    return _EventRecord('guardian_proximity', {
      'userId': runner.userId,
      'kind': 'retreat',
      'band': null,
      'distance': gap,
    });
  }

  void _clearProximityForRunner(_LocalPlayer runner) {
    runner.proximityBand = null;
    runner.proximityRetreatAnnounced = false;
  }

  String _guardianStepProfile(_LocalPlayer guardian) {
    if (_isSpeedActive(guardian)) return 'run';
    if (guardian.region == null || guardian.distance == null) return 'far';
    final nearAny = _activeRunners().any(
      (r) =>
          r.region == guardian.region &&
          r.distance != null &&
          ((r.distance! - guardian.distance!).abs() <= 10),
    );
    return nearAny ? 'near' : 'far';
  }

  Map<String, dynamic>? _eventDataForHuman(String name, Map<String, dynamic> data) {
    final human = _players[currentUserId];
    if (name == 'guardian_proximity') {
      return data['userId'] == currentUserId ? data : null;
    }
    if (name == 'turned') {
      if (data['userId'] == currentUserId) return data;
      return {
        'userId': data['userId'],
        'role': data['role'],
        'direction': data['direction'],
      };
    }
    if (name != 'moved' && name != 'region_changed') return data;
    if (data['userId'] == currentUserId) return data;

    final sameRegion =
        human != null &&
        human.region != null &&
        human.region == data['region'];
    var stepProfile = data['stepProfile'] as String?;
    var acousticGain = 0.68;
    var acousticPan = 0.0;
    if (name == 'moved' &&
        human?.distance != null &&
        data['distance'] is num) {
      if (!sameRegion) {
        acousticGain = 0.16;
        if (data['role'] == 'guardian' && stepProfile != 'run') {
          stepProfile = 'far';
        }
      } else {
        final signed = (data['distance'] as num).toInt() - human.distance!;
        final absGap = signed.abs();
        acousticPan = double.parse(
          (signed / 20).clamp(-0.85, 0.85).toStringAsFixed(2),
        );
        acousticGain = double.parse(
          (0.72 - (absGap / 50) * 0.44).clamp(0.24, 0.72).toStringAsFixed(2),
        );
        if (data['role'] == 'guardian' && stepProfile != 'run') {
          stepProfile = absGap <= 10 ? 'near' : 'far';
        }
      }
    }
    return {
      'userId': data['userId'],
      'role': data['role'],
      'surface': data['surface'],
      'direction': data['direction'],
      'sameRegion': sameRegion,
      'acousticGain': acousticGain,
      'acousticPan': acousticPan,
      'stepProfile': ?stepProfile,
    };
  }

  void _emitAndBroadcast(List<_EventRecord> events) {
    if (_disposed || _suspended) return;
    for (final e in events) {
      _sequence += 1;
      final projected = _eventDataForHuman(e.name, e.data);
      if (projected != null) {
        onEvent(e.name, projected, _sequence);
      }
    }
    onSnapshot(buildSnapshotJson());
  }

  void _emitError(String code, {Map<String, dynamic>? data}) {
    if (_disposed || _suspended) return;
    onError(code, code, data);
  }

  // ── Helpers & Phase Scaling ─────────────────────────────────────────────────

  List<_LocalPlayer> _activeRunners() => _players.values
      .where((p) => p.role == 'runner' && (p.health ?? 0) > 0)
      .toList();

  bool _isImmune(_LocalPlayer player) =>
      player.immuneUntilMs != null && _now() < player.immuneUntilMs!;

  bool _isSpeedActive(_LocalPlayer player) =>
      player.cards?.speedUntilMs != null && _now() < player.cards!.speedUntilMs!;

  bool _isInvisible(_LocalPlayer player) =>
      player.cards?.invisibilityUntilMs != null &&
      _now() < player.cards!.invisibilityUntilMs!;

  bool _isEngaged(String userId) =>
      _attackLock?.kind == 'engagement' &&
      _attackLock?.engagedRunnerId == userId;

  int _attackCooldownRemaining(_LocalPlayer player) {
    if (player.lastAttackAtMs == null) return 0;
    return max(0, _attackCooldownMs - (_now() - player.lastAttackAtMs!));
  }

  bool _facing(_LocalPlayer actor, _LocalPlayer target) {
    final ad = actor.distance ?? 0;
    final td = target.distance ?? 0;
    if (ad == td) return true;
    return td > ad ? actor.direction == 'forward' : actor.direction == 'backward';
  }

  String _surfaceForRegion(String? region) {
    switch (region) {
      case 'south':
        return 'wet';
      case 'east':
      case 'north':
        return 'grass';
      case 'west':
      case 'center':
      default:
        return 'stone';
    }
  }

  void _preparePlayersForNewMatch(Set<String> preservedSpectators) {
    final human = _players[currentUserId];
    _players.clear();
    _players[currentUserId] = _LocalPlayer(
      userId: currentUserId,
      role: preservedSpectators.contains(currentUserId)
          ? 'spectator'
          : 'pending',
      displayName: human?.displayName ?? _displayNameForRoomMember(currentUserId),
      region: preservedSpectators.contains(currentUserId) ? null : 'north',
      distance: preservedSpectators.contains(currentUserId) ? null : 0,
      direction: preservedSpectators.contains(currentUserId) ? null : 'forward',
    );
  }

  void _clearMatchTimers() {
    _botActionAtMs = null;
    _attackLock = null;
    _encounterClaimUserId = null;
    _planeDrop = null;
    _airdrop = null;
    _airdropSpawnAtMs = null;
  }

  void _shiftDeadlines(int deltaMs) {
    if (deltaMs <= 0) return;
    int? shift(int? ts) => ts == null ? null : ts + deltaMs;
    if (_planeDrop?.active == true) {
      _planeDrop!.endsAtMs += deltaMs;
    }
    if (_attackLock?.kind == 'attack' && _attackLock!.untilMs != null) {
      _attackLock!.untilMs = _attackLock!.untilMs! + deltaMs;
    }
    if (_attackLock?.kind == 'engagement' &&
        _attackLock!.nextStrikeAtMs != null) {
      _attackLock!.nextStrikeAtMs = _attackLock!.nextStrikeAtMs! + deltaMs;
    }
    _airdropSpawnAtMs = shift(_airdropSpawnAtMs);
    if (_airdrop != null && !_airdrop!.claimed) {
      _airdrop!.endsAtMs += deltaMs;
    }
    _botActionAtMs = shift(_botActionAtMs);
    for (final p in _players.values) {
      p.immuneUntilMs = shift(p.immuneUntilMs);
      p.lastAttackAtMs = shift(p.lastAttackAtMs);
      if (p.cards != null) {
        p.cards!.speedUntilMs = shift(p.cards!.speedUntilMs);
        p.cards!.invisibilityUntilMs = shift(p.cards!.invisibilityUntilMs);
      }
    }
  }

  Map<String, dynamic>? _chooseRandomBot({
    required String languageCode,
    required String difficulty,
  }) {
    final normalized = languageCode.trim().toLowerCase();
    final lang = _universalBotCatalog.containsKey(
      normalized.length >= 2 ? normalized.substring(0, 2) : normalized,
    )
        ? normalized.substring(0, 2)
        : 'ar';
    final names = _universalBotCatalog[lang]!;
    final blockedIds = <String>{
      ..._bannedBots.map((b) => b['id'] as String),
      ..._botParticipants.map((b) => b['id'] as String),
    };
    final requestedHard = difficulty == 'hard' || difficulty == 'champion';
    final startIdx = requestedHard ? 10 : 0;
    final endIdx = requestedHard ? 20 : 10;
    final candidates = <Map<String, dynamic>>[];
    for (var i = startIdx; i < endIdx && i < names.length; i++) {
      final id = 'bot_${lang}_${i + 1}';
      if (blockedIds.contains(id)) continue;
      candidates.add({
        'id': id,
        'displayName': '${names[i]}@bot',
        'locale': lang,
        'difficulty': requestedHard ? 'hard' : 'normal',
        'isBot': true,
      });
    }
    if (candidates.isEmpty) return null;
    return candidates[_random.nextInt(candidates.length)];
  }

  int _phaseRunnerHealth(int p) {
    switch (p) {
      case 1:
        return 3;
      case 2:
        return 4;
      case 3:
        return 5;
      case 4:
        return 6;
      case 5:
      default:
        return 8;
    }
  }

  int _phaseGuardianHealth(int p, int runnerCount) {
    final count = max(1, runnerCount);
    switch (p) {
      case 1:
        return count == 1 ? 5 : 3 * count;
      case 2:
        return count == 1 ? 8 : 4 * count;
      case 3:
        return 5 * max(2, count);
      case 4:
      case 5:
      default:
        return 12;
    }
  }

  _LocalCards _makeCards(int p, int runnerCount, String role) {
    final count = max(1, runnerCount);
    if (role == 'guardian') {
      final attack = switch (p) {
        1 => 3 * count,
        2 => 4 * count,
        3 => count == 1 ? 6 : 5 * count,
        4 => 6 * count,
        _ => 6,
      };
      return _LocalCards(
        attack: attack,
        attackDamage: p >= 5 ? 2 : 1,
        rescue: 0,
        speed: 1,
        invisibility: 1,
      );
    }

    final attack = switch (p) {
      1 => count == 1 ? 5 : 3,
      2 => 4,
      3 => 5,
      _ => 6,
    };
    final attackDamage = (p == 2 || p == 3) ? (count == 1 ? 2 : 1) : (p >= 4 ? 2 : 1);
    final rescue = (p <= 3 && count >= 2) ? 2 : 0;
    final invisibility = p >= 4 ? 1 : 0;
    return _LocalCards(
      attack: attack,
      attackDamage: attackDamage,
      rescue: rescue,
      speed: 1,
      invisibility: invisibility,
    );
  }
}
