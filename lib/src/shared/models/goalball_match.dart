enum GoalballMatchStatus {
  waitingForPlayers,
  ready,
  running,
  paused,
  finished,
  stopped,
}

enum GoalballDirection { center, up, down }

enum GoalballGameMode { normal, freeGoals }

class GoalballBotParticipant {
  const GoalballBotParticipant({
    required this.id,
    required this.displayName,
    required this.locale,
    required this.difficulty,
  });

  final String id;
  final String displayName;
  final String locale;
  final String difficulty;

  bool get isChampion => difficulty == 'champion';

  /// isHard للتوافق مع ninety_nine لكنه يعني champion في goalball
  bool get isHard => isChampion;

  factory GoalballBotParticipant.fromData(Map<String, dynamic> data) {
    final rawId = data['id'];
    final id = rawId is String && rawId.trim().isNotEmpty ? rawId.trim() : 'bot';
    final rawName = data['displayName'];
    String name = 'بوت@bot';
    if (rawName is String && rawName.trim().isNotEmpty) {
      name = rawName.trim().length > 100 ? rawName.trim().substring(0, 100) : rawName.trim();
    }
    final rawLocale = data['locale'];
    final locale = rawLocale is String && rawLocale.trim().isNotEmpty ? rawLocale.trim() : 'ar';
    final rawDiff = data['difficulty'];
    final diff = rawDiff is String && rawDiff.trim().isNotEmpty ? rawDiff.trim() : 'standard';
    // توحيد القيم المتوقعة
    const allowed = {'standard', 'hard', 'champion'};
    final safeDiff = allowed.contains(diff) ? diff : 'standard';
    return GoalballBotParticipant(id: id, displayName: name, locale: locale, difficulty: safeDiff);
  }

  Map<String, dynamic> toData() => {
        'id': id,
        'displayName': displayName,
        'locale': locale,
        'difficulty': difficulty,
      };
}

/// حالة مباراة كرة الهدف. تثبت هوية اللاعبين والجهات عند البدء، ولا يعاد
/// ترتيبها عند فقد الاتصال حتى تنتهي المباراة أو يوقفها مالك الطاولة.
class GoalballMatch {
  const GoalballMatch({
    required this.roomId,
    required this.status,
    required this.playerOneId,
    required this.playerOneName,
    required this.playerTwoId,
    required this.playerTwoName,
    required this.ballHolderId,
    required this.playerOneScore,
    required this.playerTwoScore,
    required this.targetScore,
    this.gameMode = GoalballGameMode.normal,
    this.durationMinutes = 0,
    this.endsAt = 0,
    this.endedByTime = false,
    this.isDraw = false,
    this.round = 1,
    this.noGoalRounds = 0,
    this.blockStreak = 0,
    this.maxBlockStreak = 0,
    required this.createdAt,
    required this.ballSoundIntervalMs,
    this.inputReadyAt = 0,
    this.direction,
    this.winnerId,
    this.botParticipant,
    this.bannedBots = const [],
    this.teamAIds = const [],
    this.teamBIds = const [],
    this.teamANames = const [],
    this.teamBNames = const [],
    this.orientation = 'standard',
    this.remainingMatchTimeMs = 0,
  });

  final String roomId;
  final GoalballMatchStatus status;
  final String playerOneId;
  final String playerOneName;
  final String playerTwoId;
  final String playerTwoName;
  final String ballHolderId;
  final int playerOneScore;
  final int playerTwoScore;
  final int targetScore;
  final GoalballGameMode gameMode;
  final int durationMinutes;
  final int endsAt;
  final bool endedByTime;
  final bool isDraw;
  final int round;
  final int noGoalRounds;
  final int blockStreak;
  final int maxBlockStreak;
  final DateTime createdAt;
  final double ballSoundIntervalMs;
  final int inputReadyAt;
  final GoalballDirection? direction;
  final String? winnerId;
  final GoalballBotParticipant? botParticipant;
  final List<GoalballBotParticipant> bannedBots;
  final List<String> teamAIds;
  final List<String> teamBIds;
  final List<String> teamANames;
  final List<String> teamBNames;
  final String orientation;
  final int remainingMatchTimeMs;

  bool isPlayerOne(String userId) => playerOneId == userId || teamAIds.contains(userId);
  bool isPlayerTwo(String userId) => playerTwoId == userId || teamBIds.contains(userId);

  bool get isRunning => status == GoalballMatchStatus.running;
  bool get isPaused => status == GoalballMatchStatus.paused;
  bool get isLive => isRunning || isPaused;
  bool get isFinished => status == GoalballMatchStatus.finished;
  bool isPlayer(String userId) =>
      userId == playerOneId ||
      userId == playerTwoId ||
      teamAIds.contains(userId) ||
      teamBIds.contains(userId);
  bool get isTeamMode => teamAIds.isNotEmpty && teamBIds.isNotEmpty;
  bool get playerOneWon => winnerId != null && isPlayerOne(winnerId!);
  bool get playerTwoWon => winnerId != null && isPlayerTwo(winnerId!);
  bool isWinner(String userId) =>
      winnerId != null &&
      ((isPlayerOne(winnerId!) && isPlayerOne(userId)) ||
          (isPlayerTwo(winnerId!) && isPlayerTwo(userId)));
  bool get isFreeGoals => gameMode == GoalballGameMode.freeGoals;

  /// الدقائق المتبقية محسوبة بدقة مع ceil لضمان عدم إظهار 0 قبل انتهاء الدقيقة.
  /// عند الإيقاف المؤقت تُقرأ من remainingMatchTimeMs الثابت بدلاً من endsAt المتناقص.
  int remainingMinutes(DateTime now) {
    if (!isFreeGoals) return 0;
    if (isPaused && remainingMatchTimeMs > 0) {
      return (remainingMatchTimeMs / Duration.millisecondsPerMinute).ceil();
    }
    if (endsAt <= 0) return 0;
    final diff = endsAt - now.millisecondsSinceEpoch;
    if (diff <= 0) return 0;
    // ceil division
    return (diff / Duration.millisecondsPerMinute).ceil();
  }

  String scoreAnnouncement({DateTime? now}) => isFreeGoals
      ? '$playerOneName $playerOneScore، $playerTwoName $playerTwoScore، الدقائق المتبقية ${remainingMinutes(now ?? DateTime.now())}.'
      : '$playerOneName $playerOneScore، $playerTwoName $playerTwoScore، النتيجة النهائية $targetScore.';

  GoalballMatch copyWith({
    String? ballHolderId,
    int? round,
    double? ballSoundIntervalMs,
    Object? direction = _unset,
  }) => GoalballMatch(
    roomId: roomId,
    status: status,
    playerOneId: playerOneId,
    playerOneName: playerOneName,
    playerTwoId: playerTwoId,
    playerTwoName: playerTwoName,
    ballHolderId: ballHolderId ?? this.ballHolderId,
    playerOneScore: playerOneScore,
    playerTwoScore: playerTwoScore,
    targetScore: targetScore,
    gameMode: gameMode,
    durationMinutes: durationMinutes,
    endsAt: endsAt,
    endedByTime: endedByTime,
    isDraw: isDraw,
    round: round ?? this.round,
    noGoalRounds: noGoalRounds,
    blockStreak: blockStreak,
    maxBlockStreak: maxBlockStreak,
    createdAt: createdAt,
    ballSoundIntervalMs: ballSoundIntervalMs ?? this.ballSoundIntervalMs,
    inputReadyAt: inputReadyAt,
    direction: identical(direction, _unset)
        ? this.direction
        : direction as GoalballDirection?,
    winnerId: winnerId,
    botParticipant: botParticipant,
    bannedBots: bannedBots,
    teamAIds: teamAIds,
    teamBIds: teamBIds,
    teamANames: teamANames,
    teamBNames: teamBNames,
    orientation: orientation,
    remainingMatchTimeMs: remainingMatchTimeMs,
  );

  static const Object _unset = Object();

  Map<String, Object?> toData() => {
        'status': status.name,
        'playerOneId': playerOneId,
        'playerOneName': playerOneName,
        'playerTwoId': playerTwoId,
        'playerTwoName': playerTwoName,
        'ballHolderId': ballHolderId,
        'playerOneScore': playerOneScore,
        'playerTwoScore': playerTwoScore,
        'targetScore': targetScore,
        'gameMode': gameMode.name,
        'durationMinutes': durationMinutes,
        'endsAt': endsAt,
        'endedByTime': endedByTime,
        'isDraw': isDraw,
        'round': round,
        'noGoalRounds': noGoalRounds,
        'blockStreak': blockStreak,
        'maxBlockStreak': maxBlockStreak,
        'ballSoundIntervalMs': ballSoundIntervalMs,
        'inputReadyAt': inputReadyAt,
        'direction': direction?.name,
        'winnerId': winnerId,
        'botParticipant': botParticipant?.toData(),
        'bannedBots': bannedBots.map((b) => b.toData()).toList(growable: false),
        'teamAIds': teamAIds,
        'teamBIds': teamBIds,
        'orientation': orientation,
        'remainingMatchTimeMs': remainingMatchTimeMs,
      };

  factory GoalballMatch.fromData({
    required String roomId,
    required Map<String, dynamic> data,
    required DateTime createdAt,
  }) {
    String s(dynamic v, String fallback) {
      if (v is String && v.trim().isNotEmpty) return v.trim();
      return fallback;
    }

    int parseInt(dynamic v, int fallback) {
      if (v is int) return v;
      if (v is num) return v.toInt();
      if (v is String) return int.tryParse(v) ?? fallback;
      return fallback;
    }

    double parseDouble(dynamic v, double fallback) {
      if (v is double) return v;
      if (v is num) return v.toDouble();
      if (v is String) return double.tryParse(v) ?? fallback;
      return fallback;
    }

    final safeRoomId = roomId.trim().isNotEmpty ? roomId.trim() : s(data['roomId'], '');
    final statusRaw = data['status'] as String?;
    final status = GoalballMatchStatus.values.firstWhere(
      (s) => s.name == statusRaw,
      orElse: () => GoalballMatchStatus.waitingForPlayers,
    );

    final p1Id = s(data['playerOneId'], '');
    final orientation = s(data['orientation'], 'standard');
    final p1Name = s(data['playerOneName'], 'اللاعب الأول');
    final p2Id = s(data['playerTwoId'], '');
    final p2Name = s(data['playerTwoName'], 'اللاعب الثاني');
    final ballHolder = s(data['ballHolderId'], p1Id.isNotEmpty ? p1Id : p2Id);

    List<String> parseStringList(dynamic raw) {
      if (raw is List) {
        return raw.map((e) => e?.toString().trim() ?? '').where((str) => str.isNotEmpty).toList(growable: false);
      }
      return const [];
    }

    final teamAIds = parseStringList(data['teamAIds']);
    final teamBIds = parseStringList(data['teamBIds']);
    final teamANames = parseStringList(data['teamANames']);
    final teamBNames = parseStringList(data['teamBNames']);

    // targetScore حد معقول 1..20 والافتراضي 5 متوافق مع الخادم
    int tScore = parseInt(data['targetScore'], 5);
    if (tScore < 1) tScore = 1;
    if (tScore > 20) tScore = 20;

    final modeRaw = data['gameMode'] as String?;
    final mode = GoalballGameMode.values.firstWhere(
      (m) => m.name == modeRaw,
      orElse: () => GoalballGameMode.normal,
    );

    final dMinutes = parseInt(data['durationMinutes'], 0).clamp(0, 30);
    final ends = parseInt(data['endsAt'], 0);
    final endedByTime = data['endedByTime'] == true;
    final isDraw = data['isDraw'] == true;
    final round = parseInt(data['round'], 1).clamp(1, 1000000);
    final noGoalRounds = parseInt(data['noGoalRounds'], 0).clamp(0, 1000000);
    // الافتراضي = `initialBallSoundIntervalMs` في `goalball_tempo.js`.
    // كان 1500، وهو اليوم أبطأ من أي مرحلة، فالغائب كان يمدّد الرمية.
    final interval = parseDouble(data['ballSoundIntervalMs'], 1000).clamp(200, 5000);

    GoalballDirection? dir;
    final dirRaw = data['direction'] as String?;
    if (dirRaw != null) {
      for (final d in GoalballDirection.values) {
        if (d.name == dirRaw) dir = d;
      }
    }

    GoalballBotParticipant? bot;
    if (data['botParticipant'] is Map) {
      try {
        bot = GoalballBotParticipant.fromData(Map<String, dynamic>.from(data['botParticipant'] as Map));
      } catch (_) {
        bot = null;
      }
    }

    List<GoalballBotParticipant> banned = [];
    if (data['bannedBots'] is List) {
      banned = (data['bannedBots'] as List)
          .whereType<Map>()
          .map((m) {
            try {
              return GoalballBotParticipant.fromData(Map<String, dynamic>.from(m));
            } catch (_) {
              return null;
            }
          })
          .whereType<GoalballBotParticipant>()
          .toList(growable: false);
    }

    return GoalballMatch(
      roomId: safeRoomId,
      status: status,
      playerOneId: p1Id,
      playerOneName: p1Name,
      playerTwoId: p2Id,
      playerTwoName: p2Name,
      ballHolderId: ballHolder,
      playerOneScore: parseInt(data['playerOneScore'], 0).clamp(0, 10000),
      playerTwoScore: parseInt(data['playerTwoScore'], 0).clamp(0, 10000),
      targetScore: tScore,
      gameMode: mode,
      durationMinutes: dMinutes,
      endsAt: ends,
      endedByTime: endedByTime,
      isDraw: isDraw,
      round: round,
      noGoalRounds: noGoalRounds,
      blockStreak: parseInt(data['blockStreak'], 0).clamp(0, 1000000),
      maxBlockStreak: parseInt(data['maxBlockStreak'], 0).clamp(0, 1000000),
      createdAt: createdAt,
      ballSoundIntervalMs: interval.toDouble(),
      inputReadyAt: parseInt(data['inputReadyAt'], 0),
      direction: dir,
      winnerId: data['winnerId'] is String && (data['winnerId'] as String).trim().isNotEmpty ? (data['winnerId'] as String).trim() : null,
      botParticipant: bot,
      bannedBots: banned,
      teamAIds: teamAIds,
      teamBIds: teamBIds,
      teamANames: teamANames,
      teamBNames: teamBNames,
      orientation: orientation,
      remainingMatchTimeMs: parseInt(data['remainingMatchTimeMs'], 0),
    );
  }
}

