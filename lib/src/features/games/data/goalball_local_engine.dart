import 'dart:async';
import 'dart:math' as math;

import '../../../shared/models/goalball_match.dart';
import '../domain/goalball_gesture_logic.dart';
import 'goalball_live_client.dart';

/// محرّك كرة الهدف المحلّي للعب الفردي ضد البوت بلا اتصال بالخادم.
///
/// يطابق قواعد وإيقاع [goalball_match.js] و[goalball_tempo.js] و[game_bots.js]
/// كي يشعر اللاعب بنفس التحدّي والنافذة (آخر 40% من صوت الكرة) والتسارع،
/// مع صفر استهلاك لطلبات وتخزين Cloudflare Durable Objects أثناء اللعب وحده.
class GoalballLocalEngine {
  GoalballLocalEngine({
    required this.roomId,
    required this.onEmit,
    math.Random? random,
  }) : _random = random ?? math.Random();

  static const int initialBallSoundIntervalMs = 1000;
  static const int minimumBallSoundIntervalMs = 800;
  static const int noGoalThrowsPerTempoStep = 3;
  static const List<int> tempoStagesMs = <int>[1000, 900, 850, 800];
  static const int goalResolutionSoundMs = 819;
  static const int blockResolutionSoundMs = 331;
  static const int prepareDurationMs = 330;
  static const int prepareThrowToleranceMs = 100;
  static const int shotClockMs = 22000;
  static const int shotClockWarningMs = 5000;
  static const int defaultTargetScore = 5;

  static const Map<String, List<String>> _botCatalog = <String, List<String>>{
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

  final String roomId;
  final void Function(GoalballLiveEvent event, GoalballMatch match) onEmit;
  final math.Random _random;

  bool _disposed = false;
  GoalballMatchStatus _status = GoalballMatchStatus.waitingForPlayers;
  String _playerOneId = '';
  String _playerOneName = 'اللاعب الأول';
  String _playerTwoId = '';
  String _playerTwoName = 'اللاعب الثاني';
  String _ballHolderId = '';
  int _playerOneScore = 0;
  int _playerTwoScore = 0;
  int _targetScore = defaultTargetScore;
  GoalballGameMode _gameMode = GoalballGameMode.normal;
  int _durationMinutes = 0;
  int _endsAt = 0;
  int _remainingMatchTimeMs = 0;
  bool _endedByTime = false;
  bool _isDraw = false;
  int _round = 0;
  int _noGoalRounds = 0;
  int _blockStreak = 0;
  int _maxBlockStreak = 0;
  int _ballSoundIntervalMs = initialBallSoundIntervalMs;
  String _orientation = 'standard';
  GoalballDirection? _direction;
  String _attackerId = '';
  String _defenderId = '';
  String _pendingDefenderId = '';
  int _defenseOpensAt = 0;
  int _throwDeadline = 0;
  int _inputReadyAt = 0;
  int _throwReadyAt = 0;
  int _startedAt = 0;
  String? _winnerId;
  GoalballBotParticipant? _botParticipant;
  final List<GoalballBotParticipant> _bannedBots = <GoalballBotParticipant>[];
  final DateTime _createdAt = DateTime.now().toUtc();

  Timer? _goalTimer;
  Timer? _matchTimer;
  Timer? _botDefenseTimer;
  Timer? _botPrepareTimer;
  Timer? _botThrowTimer;
  Timer? _shotClockTimer;
  Timer? _shotClockWarningTimer;

  bool get isLive =>
      _status == GoalballMatchStatus.running ||
      _status == GoalballMatchStatus.paused;
  bool get isThrowInFlight => _direction != null;

  /// يجمّد مؤقّتات المحرّك المحلّي مؤقتاً ويصدر لقطة الحالة الكاملة لترحيلها
  /// فوراً إلى الخادم عند دخول لاعب أو متفرّج دون فقدان التقدّم أو النتيجة أو البوت.
  Map<String, Object?>? suspendForHandoff() {
    if (_disposed || isThrowInFlight) {
      return null;
    }
    if (!isLive) {
      if (_botParticipant == null && _bannedBots.isEmpty) {
        return null;
      }
      _cancelAllTimers();
      return <String, Object?>{
        'roomId': roomId,
        'status': 'waitingForPlayers',
        if (_botParticipant != null) 'botParticipant': _botParticipant!.toData(),
        'bannedBots': _bannedBots.map((b) => b.toData()).toList(),
      };
    }
    if (_botParticipant == null) {
      return null;
    }
    _cancelAllTimers();
    final now = _now;
    final remainingMs = _status == GoalballMatchStatus.paused
        ? _remainingMatchTimeMs
        : (_isTimedMode ? math.max(1000, _endsAt - now) : 0);
    return <String, Object?>{
      'roomId': roomId,
      'status': _status.name,
      'playerOne': <String, Object?>{
        'id': _playerOneId,
        'name': _playerOneName,
      },
      'botParticipant': _botParticipant!.toData(),
      'bannedBots': _bannedBots.map((b) => b.toData()).toList(),
      'ballHolderId': _ballHolderId,
      'playerOneScore': _playerOneScore,
      'playerTwoScore': _playerTwoScore,
      'targetScore': _targetScore,
      'gameMode': _gameMode.name,
      'durationMinutes': _durationMinutes,
      'remainingMatchTimeMs': remainingMs,
      'orientation': _orientation,
      'round': _round < 1 ? 1 : _round,
      'noGoalRounds': _noGoalRounds,
      'blockStreak': _blockStreak,
      'maxBlockStreak': _maxBlockStreak,
      'ballSoundIntervalMs': _ballSoundIntervalMs,
      'remainingThrowReadyMs': math.max(0, _throwReadyAt - now),
      'remainingInputReadyMs': math.max(0, _inputReadyAt - now),
    };
  }

  /// يعيد تشغيل مؤقّتات المحرّك المحلّي إذا تعذّر الاتصال بالخادم أثناء الترحيل.
  void resumeFromHandoff() {
    if (_disposed || _status != GoalballMatchStatus.running) return;
    _scheduleMatchEnd();
    _scheduleNextHolderTurn();
  }

  GoalballMatch get currentMatch => GoalballMatch(
    roomId: roomId,
    status: _status,
    playerOneId: _playerOneId,
    playerOneName: _playerOneName,
    playerTwoId: _playerTwoId,
    playerTwoName: _playerTwoName,
    ballHolderId: _ballHolderId,
    playerOneScore: _playerOneScore,
    playerTwoScore: _playerTwoScore,
    targetScore: _targetScore,
    gameMode: _gameMode,
    durationMinutes: _durationMinutes,
    endsAt: _endsAt,
    endedByTime: _endedByTime,
    isDraw: _isDraw,
    round: _round < 1 ? 1 : _round,
    noGoalRounds: _noGoalRounds,
    blockStreak: _blockStreak,
    maxBlockStreak: _maxBlockStreak,
    createdAt: _createdAt,
    ballSoundIntervalMs: _ballSoundIntervalMs.toDouble(),
    inputReadyAt: _inputReadyAt,
    direction: _direction,
    winnerId: _winnerId,
    botParticipant: _botParticipant,
    bannedBots: List<GoalballBotParticipant>.unmodifiable(_bannedBots),
    orientation: _orientation,
    remainingMatchTimeMs: _remainingMatchTimeMs,
  );

  void emitSnapshot() {
    if (_disposed) return;
    _emit('snapshot', <String, dynamic>{});
  }

  void addBot({
    required String languageCode,
    required String difficulty,
  }) {
    if (_disposed) return;
    if (_status == GoalballMatchStatus.running) {
      _emitError('cannot_add_bot_during_match');
      return;
    }
    if (_botParticipant != null) {
      _emitError('bot_already_present');
      return;
    }
    final picked = _chooseRandomBot(languageCode, difficulty);
    if (picked == null) {
      _emitError('no_available_bot');
      return;
    }
    _botParticipant = picked;
    _emit('botAdded', <String, dynamic>{'bot': picked.toData()});
  }

  void kickBot() => _removeBot('botKicked', ban: false);

  void banBot() => _removeBot('botRoomBanned', ban: true);

  void unbanBot(String botId) {
    if (_disposed) return;
    final cleanId = botId.trim();
    if (cleanId.isEmpty) {
      _emitError('invalid_bot');
      return;
    }
    final index = _bannedBots.indexWhere((b) => b.id == cleanId);
    if (index < 0) {
      _emitError('bot_not_banned');
      return;
    }
    final unbanned = _bannedBots.removeAt(index);
    _emit('botRoomUnbanned', <String, dynamic>{'bot': unbanned.toData()});
  }

  void start({
    required String playerId,
    required String playerName,
    GoalballGameMode gameMode = GoalballGameMode.normal,
    int? durationMinutes,
    String orientation = 'standard',
    int targetScore = defaultTargetScore,
  }) {
    if (_disposed) return;
    if (_status == GoalballMatchStatus.running) {
      _emitError('game_already_running');
      return;
    }
    final bot = _botParticipant;
    if (bot == null || playerId.trim().isEmpty) {
      _emitError('two_players_required');
      return;
    }
    final safeDuration = gameMode == GoalballGameMode.freeGoals
        ? ((durationMinutes != null && durationMinutes > 0)
              ? durationMinutes
              : 3)
        : 0;
    if (gameMode == GoalballGameMode.freeGoals &&
        (safeDuration <= 0 || safeDuration > 30)) {
      _emitError('invalid_free_goal_duration');
      return;
    }

    _cancelAllTimers();
    final now = _now;
    _status = GoalballMatchStatus.running;
    _playerOneId = playerId.trim();
    _playerOneName = playerName.trim().isEmpty ? 'اللاعب الأول' : playerName.trim();
    _playerTwoId = bot.id;
    _playerTwoName = bot.displayName;
    _ballHolderId = _playerOneId;
    _playerOneScore = 0;
    _playerTwoScore = 0;
    _gameMode = gameMode;
    _targetScore = gameMode == GoalballGameMode.normal
        ? targetScore.clamp(1, 20)
        : defaultTargetScore;
    _durationMinutes = safeDuration;
    _endsAt = gameMode == GoalballGameMode.freeGoals
        ? now + safeDuration * Duration.millisecondsPerMinute
        : 0;
    _remainingMatchTimeMs = 0;
    _endedByTime = false;
    _isDraw = false;
    _round = 1;
    _noGoalRounds = 0;
    _blockStreak = 0;
    _maxBlockStreak = 0;
    _ballSoundIntervalMs = initialBallSoundIntervalMs;
    _orientation = orientation.isEmpty ? 'standard' : orientation;
    _direction = null;
    _attackerId = '';
    _defenderId = '';
    _pendingDefenderId = '';
    _defenseOpensAt = 0;
    _throwDeadline = 0;
    _inputReadyAt = 0;
    _throwReadyAt = 0;
    _winnerId = null;
    _startedAt = now;

    _scheduleMatchEnd();
    _emit('started', <String, dynamic>{});
    _scheduleNextHolderTurn();
  }

  void pause() {
    if (_disposed || _status != GoalballMatchStatus.running) return;
    _cancelAllTimers();
    final now = _now;
    if (_isTimedMode && _endsAt > now) {
      _remainingMatchTimeMs = math.max(0, _endsAt - now);
    }
    if (_direction != null) {
      _direction = null;
      _defenseOpensAt = 0;
      _throwDeadline = 0;
      _pendingDefenderId = '';
      if (_attackerId.isNotEmpty) {
        _ballHolderId = _attackerId;
      }
      _attackerId = '';
      _defenderId = '';
    }
    _status = GoalballMatchStatus.paused;
    _emit('paused', <String, dynamic>{});
  }

  void resume() {
    if (_disposed || _status != GoalballMatchStatus.paused) return;
    final now = _now;
    _status = GoalballMatchStatus.running;
    if (_isTimedMode && _remainingMatchTimeMs > 0) {
      _endsAt = now + _remainingMatchTimeMs;
      _remainingMatchTimeMs = 0;
      _scheduleMatchEnd();
    }
    _throwReadyAt = now + 1000;
    _inputReadyAt = now + 1000;
    _emit('resumed', <String, dynamic>{});
    _scheduleNextHolderTurn();
  }

  void stop() {
    if (_disposed) return;
    _cancelAllTimers();
    _status = GoalballMatchStatus.stopped;
    _direction = null;
    _attackerId = '';
    _defenderId = '';
    _pendingDefenderId = '';
    _defenseOpensAt = 0;
    _throwDeadline = 0;
    _inputReadyAt = 0;
    _throwReadyAt = 0;
    _emit('stopped', <String, dynamic>{});
  }

  void checkTimedFinish() {
    if (_disposed) return;
    if (_isTimedMode &&
        _status == GoalballMatchStatus.running &&
        _now >= _endsAt) {
      _finishTimedMatch();
    }
  }

  void prepare(String uid) {
    if (_disposed || _status != GoalballMatchStatus.running) return;
    if (_ballHolderId != uid) {
      _emitError('not_allowed');
      return;
    }
    if (_direction != null || _now < _inputReadyAt) return;
    final minThrowReadyAt =
        _now + prepareDurationMs - prepareThrowToleranceMs;
    if (_throwReadyAt < minThrowReadyAt) {
      _throwReadyAt = minThrowReadyAt;
    }
    _emit('prepared', <String, dynamic>{'holderId': uid});
  }

  void throwBall(String uid, GoalballDirection direction) {
    if (_disposed || _status != GoalballMatchStatus.running) return;
    if (_ballHolderId != uid) {
      _emitError('not_allowed');
      return;
    }
    _throwFor(uid, direction);
  }

  void defend(String uid, String gesture) {
    if (_disposed || _direction == null) return;
    if (_status != GoalballMatchStatus.running || uid != _defenderId) {
      _emitError('not_allowed');
      return;
    }
    final now = _now;
    if (now < _defenseOpensAt || (_throwDeadline > 0 && now > _throwDeadline)) {
      _emitRaw('defend_rejected', <String, dynamic>{
        'reason': now < _defenseOpensAt ? 'early' : 'late',
      });
      return;
    }
    final expected = _expectedDefenseGesture();
    if (gesture != expected) {
      _emitRaw('missed_defense', <String, dynamic>{'expected': expected});
      return;
    }
    _pendingDefenderId = uid;
  }

  void dispose() {
    _disposed = true;
    _cancelAllTimers();
  }

  // ── محرّك اللعب الداخلي ──────────────────────────────────────────────────

  bool get _isTimedMode =>
      _gameMode == GoalballGameMode.freeGoals && _endsAt > 0;

  int get _now => DateTime.now().millisecondsSinceEpoch;

  bool _isBotId(String uid) => _botParticipant?.id == uid;

  String _otherPlayer(String uid) {
    if (uid == _playerOneId) return _playerTwoId;
    if (uid == _playerTwoId) return _playerOneId;
    return '';
  }

  String _expectedDefenseGesture() {
    if (_direction == GoalballDirection.up) return 'up';
    if (_direction == GoalballDirection.down) return 'down';
    if (_orientation == 'sameRight') return 'left';
    if (_orientation == 'sameLeft') return 'right';
    return _attackerId == _playerOneId ? 'left' : 'right';
  }

  int _ballSoundIntervalFor(int noGoalRounds) {
    final stageIndex = math.min(
      noGoalRounds ~/ noGoalThrowsPerTempoStep,
      tempoStagesMs.length - 1,
    );
    return tempoStagesMs[stageIndex];
  }

  void _removeBot(String eventType, {required bool ban}) {
    if (_disposed) return;
    final bot = _botParticipant;
    if (bot == null) return;
    _cancelAllTimers();
    if (ban && !_bannedBots.any((entry) => entry.id == bot.id)) {
      _bannedBots.add(bot);
    }
    final botWasActive = _isBotId(_playerOneId) || _isBotId(_playerTwoId);
    if (_status == GoalballMatchStatus.running && botWasActive) {
      _status = GoalballMatchStatus.stopped;
      _direction = null;
      _attackerId = '';
      _defenderId = '';
      _pendingDefenderId = '';
      _defenseOpensAt = 0;
      _throwDeadline = 0;
    }
    _botParticipant = null;
    _emit(eventType, <String, dynamic>{'bot': bot.toData()});
  }

  void _throwFor(String attackerId, GoalballDirection direction) {
    if (_disposed || _status != GoalballMatchStatus.running) return;
    if (_direction != null || _now < _throwReadyAt) return;
    if (_isTimedMode && _now >= _endsAt) {
      _finishTimedMatch();
      return;
    }
    final defenderId = _otherPlayer(attackerId);
    if (defenderId.isEmpty) return;

    _cancelGoalTimer();
    _cancelBotDefense();
    _cancelShotClock();

    _direction = direction;
    _ballSoundIntervalMs = _ballSoundIntervalFor(_noGoalRounds);
    _attackerId = attackerId;
    _defenderId = defenderId;
    _pendingDefenderId = '';
    final thrownAt = _now;
    _defenseOpensAt =
        thrownAt +
        (_ballSoundIntervalMs * (1 - goalballExpectedWindowRatio)).round();
    _throwDeadline = thrownAt + _ballSoundIntervalMs;

    _emit('thrown', <String, dynamic>{
      'direction': direction.name,
      'attackerId': attackerId,
      'defenderId': defenderId,
      'defenseWindow': _ballSoundIntervalMs,
      'defenseOpensAt': _defenseOpensAt,
      'ballSoundIntervalMs': _ballSoundIntervalMs,
    });

    final serverTimeoutMs = math.max(150, _ballSoundIntervalMs + 1);
    _goalTimer = Timer(Duration(milliseconds: serverTimeoutMs), () {
      _resolveThrowAtDeadline(attackerId);
    });
    if (_isBotId(defenderId)) {
      _scheduleBotDefense();
    }
  }

  void _resolveThrowAtDeadline(String attackerId) {
    if (_disposed ||
        _status != GoalballMatchStatus.running ||
        _attackerId != attackerId) {
      return;
    }
    if (_pendingDefenderId.isNotEmpty && _pendingDefenderId == _defenderId) {
      _resolveBlock(_pendingDefenderId);
      return;
    }
    _scoreGoal(attackerId);
  }

  void _resolveBlock(String defenderId) {
    if (_disposed ||
        _status != GoalballMatchStatus.running ||
        defenderId != _defenderId) {
      return;
    }
    _cancelGoalTimer();
    _cancelBotDefense();
    final now = _now;
    _ballHolderId = defenderId;
    _direction = null;
    _attackerId = '';
    _defenderId = '';
    _defenseOpensAt = 0;
    _throwDeadline = 0;
    _pendingDefenderId = '';
    _inputReadyAt = now;
    _throwReadyAt = now + blockResolutionSoundMs;
    _round += 1;
    _blockStreak += 1;
    _maxBlockStreak = math.max(_maxBlockStreak, _blockStreak);
    _noGoalRounds += 1;
    _ballSoundIntervalMs = _ballSoundIntervalFor(_noGoalRounds);

    _emit('blocked', <String, dynamic>{'by': defenderId});
    if (_isTimedMode && _now >= _endsAt) {
      _finishTimedMatch();
      return;
    }
    _scheduleNextHolderTurn();
  }

  void _scoreGoal(String attackerId) {
    if (_disposed ||
        _status != GoalballMatchStatus.running ||
        _attackerId != attackerId) {
      return;
    }
    _cancelGoalTimer();
    _cancelBotDefense();
    if (attackerId == _playerOneId) {
      _playerOneScore += 1;
    } else {
      _playerTwoScore += 1;
    }
    final attackerScore = attackerId == _playerOneId
        ? _playerOneScore
        : _playerTwoScore;
    if (_gameMode == GoalballGameMode.normal && attackerScore >= _targetScore) {
      _cancelAllTimers();
      _status = GoalballMatchStatus.finished;
      _direction = null;
      _attackerId = '';
      _defenderId = '';
      _pendingDefenderId = '';
      _defenseOpensAt = 0;
      _throwDeadline = 0;
      _inputReadyAt = 0;
      _throwReadyAt = 0;
      _winnerId = attackerId;
      _emit('finished', <String, dynamic>{'winnerId': attackerId});
      return;
    }

    final now = _now;
    _ballHolderId = _otherPlayer(attackerId);
    _direction = null;
    _attackerId = '';
    _defenderId = '';
    _defenseOpensAt = 0;
    _throwDeadline = 0;
    _pendingDefenderId = '';
    _inputReadyAt = now;
    _throwReadyAt = now + goalResolutionSoundMs;
    _round += 1;
    _blockStreak = 0;
    _noGoalRounds = 0;
    _ballSoundIntervalMs = initialBallSoundIntervalMs;

    _emit('goal', <String, dynamic>{'scorerId': attackerId});
    if (_isTimedMode && _now >= _endsAt) {
      _finishTimedMatch();
      return;
    }
    _scheduleNextHolderTurn();
  }

  void _finishTimedMatch() {
    if (_disposed || !_isTimedMode || _status != GoalballMatchStatus.running) {
      return;
    }
    final now = _now;
    if (_direction != null && _throwDeadline > now) {
      _matchTimer?.cancel();
      _matchTimer = Timer(
        Duration(milliseconds: _throwDeadline - now + 1),
        _finishTimedMatch,
      );
      return;
    }
    _cancelAllTimers();
    _status = GoalballMatchStatus.finished;
    _direction = null;
    _attackerId = '';
    _defenderId = '';
    _pendingDefenderId = '';
    _defenseOpensAt = 0;
    _throwDeadline = 0;
    _inputReadyAt = 0;
    _throwReadyAt = 0;
    _endedByTime = true;
    if (_playerOneScore == _playerTwoScore) {
      _winnerId = null;
      _isDraw = true;
    } else {
      _winnerId = _playerOneScore > _playerTwoScore
          ? _playerOneId
          : _playerTwoId;
      _isDraw = false;
    }
    _emit('finished', <String, dynamic>{
      'winnerId': _winnerId,
      'isDraw': _isDraw,
    });
  }

  // ── ذكاء البوت وساعة الرمية ──────────────────────────────────────────────

  void _scheduleNextHolderTurn() {
    if (_disposed || _status != GoalballMatchStatus.running) return;
    if (_isBotId(_ballHolderId)) {
      _scheduleBotTurn();
    } else {
      _scheduleShotClock(_ballHolderId);
    }
  }

  void _scheduleBotDefense() {
    _cancelBotDefense();
    final bot = _botParticipant;
    if (bot == null || !_shouldBotBlock(bot, _ballSoundIntervalMs)) return;
    final defenderId = _defenderId;
    final thrownAt = _throwDeadline - _ballSoundIntervalMs;
    final elapsedMs = math.max(0, _now - thrownAt);
    final delay = math.max(
      0,
      _botReactionMs(bot, _ballSoundIntervalMs) - elapsedMs,
    );
    _botDefenseTimer = Timer(Duration(milliseconds: delay), () {
      if (_disposed ||
          _status != GoalballMatchStatus.running ||
          _defenderId != defenderId ||
          _now > _throwDeadline) {
        return;
      }
      _pendingDefenderId = defenderId;
    });
  }

  void _scheduleBotTurn() {
    _cancelBotTurn();
    final bot = _botParticipant;
    if (bot == null || !_isBotId(_ballHolderId)) return;
    final now = _now;
    final startWait = _round == 1 && _startedAt > 0
        ? math.max(0, _startedAt + 800 - now)
        : 0;
    final throwReadyRemaining = math.max(0, _throwReadyAt - now);
    final inputReadyRemaining = math.max(0, _inputReadyAt - now);
    final canOverlapPrepare =
        startWait == 0 &&
        inputReadyRemaining == 0 &&
        throwReadyRemaining > 0 &&
        throwReadyRemaining <= blockResolutionSoundMs;
    final overlapMs = bot.isChampion ? 220 : 120;
    final effectiveThrowReadyWait = canOverlapPrepare
        ? math.max(0, throwReadyRemaining - overlapMs)
        : throwReadyRemaining;
    final readyDelay = math.max(
      0,
      math.max(startWait, math.max(effectiveThrowReadyWait, inputReadyRemaining)),
    );

    _botPrepareTimer = Timer(Duration(milliseconds: readyDelay), () {
      if (_disposed ||
          _status != GoalballMatchStatus.running ||
          !_isBotId(_ballHolderId)) {
        return;
      }
      final fireAt = _now;
      if (fireAt < _inputReadyAt ||
          (startWait > 0 && fireAt < _startedAt + 800) ||
          (!canOverlapPrepare && fireAt < _throwReadyAt)) {
        _scheduleBotTurn();
        return;
      }
      _emit('prepared', <String, dynamic>{'holderId': bot.id});
      final throwDelay = math.max(
        _botThrowDelayMs(bot),
        _throwReadyAt - _now,
      );
      _botThrowTimer = Timer(Duration(milliseconds: throwDelay), () {
        if (_disposed ||
            _status != GoalballMatchStatus.running ||
            !_isBotId(_ballHolderId)) {
          return;
        }
        final directions = GoalballDirection.values;
        _throwFor(bot.id, directions[_random.nextInt(directions.length)]);
      });
    });
  }

  void _scheduleShotClock(String playerId) {
    if (playerId.isEmpty || _isBotId(playerId)) return;
    _cancelShotClock();
    final remainingThrowWait = math.max(0, _throwReadyAt - _now);
    final delay = remainingThrowWait + shotClockMs;
    final warnAt = delay - shotClockWarningMs;
    if (warnAt > 0) {
      _shotClockWarningTimer = Timer(Duration(milliseconds: warnAt), () {
        if (_disposed ||
            _status != GoalballMatchStatus.running ||
            _ballHolderId != playerId ||
            _direction != null) {
          return;
        }
        _emit('shotClockWarning', <String, dynamic>{
          'holderId': playerId,
          'remainingMs': shotClockWarningMs,
        });
      });
    }
    _shotClockTimer = Timer(Duration(milliseconds: delay), () {
      if (_disposed ||
          _status != GoalballMatchStatus.running ||
          _ballHolderId != playerId ||
          _direction != null) {
        return;
      }
      final directions = GoalballDirection.values;
      _throwFor(playerId, directions[_random.nextInt(directions.length)]);
    });
  }

  void _scheduleMatchEnd() {
    _matchTimer?.cancel();
    _matchTimer = null;
    if (!_isTimedMode || _status != GoalballMatchStatus.running) return;
    final delay = math.max(0, _endsAt - _now);
    _matchTimer = Timer(Duration(milliseconds: delay), _finishTimedMatch);
  }

  bool _shouldBotBlock(GoalballBotParticipant bot, int intervalMs) {
    final champion = bot.isChampion;
    final base = champion ? 0.96 : 0.83;
    final isFast = intervalMs <= minimumBallSoundIntervalMs;
    final penalty = isFast ? (champion ? 0.015 : 0.045) : 0;
    return _random.nextDouble() < math.max(0.2, base - penalty);
  }

  int _botReactionMs(GoalballBotParticipant bot, int intervalMs) {
    final duration = math.max(minimumBallSoundIntervalMs, intervalMs);
    final windowStartsAt =
        (duration * (1 - goalballExpectedWindowRatio)).round();
    final windowMs = duration - windowStartsAt;
    final lowerRatio = bot.isChampion ? 0.025 : 0.09;
    final spreadRatio = bot.isChampion ? 0.18 : 0.34;
    final proposed =
        windowStartsAt +
        (windowMs * (lowerRatio + _random.nextDouble() * spreadRatio)).round();
    return math.min(proposed, duration - 35);
  }

  int _botThrowDelayMs(GoalballBotParticipant bot) {
    final base = bot.isChampion ? 0 : 40;
    final spread = bot.isChampion ? 35 : 60;
    return prepareDurationMs + base + _random.nextInt(spread + 1);
  }

  GoalballBotParticipant? _chooseRandomBot(
    String locale,
    String difficulty,
  ) {
    final normalized = locale.trim().toLowerCase();
    final lang = _botCatalog.containsKey(normalized)
        ? normalized
        : (normalized.length >= 2 &&
                  _botCatalog.containsKey(normalized.substring(0, 2)))
              ? normalized.substring(0, 2)
              : 'ar';
    final hardRequested = difficulty == 'hard' || difficulty == 'champion';
    final requestedDiff = hardRequested ? 'champion' : 'standard';
    final names = _botCatalog[lang]!;
    final blockedIds = _bannedBots.map((b) => b.id).toSet();
    final blockedNames = _bannedBots.map((b) => b.displayName).toSet();

    final candidates = <GoalballBotParticipant>[];
    for (var i = 0; i < names.length; i++) {
      final botDiff = i >= 10 ? 'champion' : 'standard';
      if (botDiff != requestedDiff) continue;
      final id = 'bot_${lang}_${i + 1}';
      final displayName = '${names[i]}@bot';
      if (blockedIds.contains(id) ||
          blockedNames.contains(displayName) ||
          blockedNames.contains(names[i])) {
        continue;
      }
      candidates.add(
        GoalballBotParticipant(
          id: id,
          displayName: displayName,
          locale: lang,
          difficulty: botDiff,
        ),
      );
    }
    if (candidates.isEmpty) return null;
    return candidates[_random.nextInt(candidates.length)];
  }

  void _cancelGoalTimer() {
    _goalTimer?.cancel();
    _goalTimer = null;
  }

  void _cancelBotDefense() {
    _botDefenseTimer?.cancel();
    _botDefenseTimer = null;
  }

  void _cancelBotTurn() {
    _botPrepareTimer?.cancel();
    _botPrepareTimer = null;
    _botThrowTimer?.cancel();
    _botThrowTimer = null;
  }

  void _cancelShotClock() {
    _shotClockTimer?.cancel();
    _shotClockTimer = null;
    _shotClockWarningTimer?.cancel();
    _shotClockWarningTimer = null;
  }

  void _cancelAllTimers() {
    _cancelGoalTimer();
    _cancelBotDefense();
    _cancelBotTurn();
    _cancelShotClock();
    _matchTimer?.cancel();
    _matchTimer = null;
  }

  void _emit(String type, Map<String, dynamic> data) {
    final match = currentMatch;
    onEmit(
      GoalballLiveEvent(
        type: type,
        data: <String, dynamic>{...data, 'match': match.toData()},
      ),
      match,
    );
  }

  void _emitRaw(String type, Map<String, dynamic> data) {
    onEmit(GoalballLiveEvent(type: type, data: data), currentMatch);
  }

  void _emitError(String code) {
    _emitRaw('error', <String, dynamic>{'code': code});
  }
}
