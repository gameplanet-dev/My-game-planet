enum NinetyNineMatchStatus { waitingForPlayers, running, paused, finished, stopped }

class NinetyNineCard {
  const NinetyNineCard({
    required this.id,
    required this.rank,
    required this.suit,
    required this.name,
  });

  /// معرف داخلي لبطاقة اليد الخاصة فقط؛ لا يظهر في نطق البطاقة أو واجهتها.
  final String id;
  final String rank;
  final String suit;
  final String name;

  factory NinetyNineCard.fromData(Map<String, dynamic> data) {
    String s(dynamic v, String fallback) {
      if (v is String && v.trim().isNotEmpty) return v.trim();
      return fallback;
    }

    return NinetyNineCard(
      id: s(data['id'], ''),
      rank: s(data['rank'], ''),
      suit: s(data['suit'], ''),
      name: s(data['name'], ''),
    );
  }

  Map<String, dynamic> toData() => {'id': id, 'rank': rank, 'suit': suit, 'name': name};

  bool get needsChoice => rank == 'A' || rank == '10';
  List<int> get choices => switch (rank) {
        'A' => const [1, 11],
        '10' => const [10, -10],
        _ => const [],
      };
}

class NinetyNineBotParticipant {
  const NinetyNineBotParticipant({
    required this.id,
    required this.displayName,
    required this.locale,
    required this.difficulty,
  });

  final String id;
  final String displayName;
  final String locale;
  final String difficulty;

  /// للتوافق: hard يعني صعب، champion يعني بطل.
  bool get isHard => difficulty == 'hard';
  bool get isChampion => difficulty == 'champion';

  factory NinetyNineBotParticipant.fromData(Map<String, dynamic> data) {
    String s(dynamic v, String fallback) {
      if (v is String && v.trim().isNotEmpty) return v.trim();
      return fallback;
    }

    final rawDiff = s(data['difficulty'], 'standard');
    const allowed = {'standard', 'hard', 'champion'};
    final safeDiff = allowed.contains(rawDiff) ? rawDiff : 'standard';
    return NinetyNineBotParticipant(
      id: s(data['id'], ''),
      displayName: s(data['displayName'], 'بوت@bot'),
      locale: s(data['locale'], 'ar'),
      difficulty: safeDiff,
    );
  }

  Map<String, dynamic> toData() => {
        'id': id,
        'displayName': displayName,
        'locale': locale,
        'difficulty': difficulty,
      };
}

class NinetyNineParticipant {
  const NinetyNineParticipant({
    required this.id,
    required this.name,
    required this.teamId,
    required this.isBot,
  });

  final String id;
  final String name;
  final String teamId;
  final bool isBot;

  factory NinetyNineParticipant.fromData(Map<String, dynamic> data) {
    String s(dynamic v, String fallback) {
      if (v is String && v.trim().isNotEmpty) return v.trim();
      return fallback;
    }

    return NinetyNineParticipant(
      id: s(data['id'], ''),
      name: s(data['name'], ''),
      teamId: s(data['teamId'], ''),
      isBot: data['isBot'] == true,
    );
  }

  Map<String, dynamic> toData() => {'id': id, 'name': name, 'teamId': teamId, 'isBot': isBot};
}

class NinetyNineTeam {
  const NinetyNineTeam({
    required this.id,
    required this.name,
    required this.memberIds,
    required this.points,
    required this.eliminated,
  });

  final String id;
  final String name;
  final List<String> memberIds;
  final int points;
  final bool eliminated;

  factory NinetyNineTeam.fromData(Map<String, dynamic> data) {
    String s(dynamic v, String fallback) {
      if (v is String && v.trim().isNotEmpty) return v.trim();
      return fallback;
    }

    return NinetyNineTeam(
      id: s(data['id'], ''),
      name: s(data['name'], ''),
      memberIds: (data['memberIds'] as List? ?? const [])
          .whereType<String>()
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(growable: false),
      points: (data['points'] as num?)?.toInt() ?? 0,
      eliminated: data['eliminated'] == true,
    );
  }

  Map<String, dynamic> toData() => {
        'id': id,
        'name': name,
        'memberIds': memberIds,
        'points': points,
        'eliminated': eliminated,
      };
}

/// لقطة عامة للعبة مع اليد الخاصة بالحساب المتصل فقط. لا يحمل النموذج أوراق
/// خصم أو زميل، حتى لا تصبح المعلومة الخاصة جزءاً من واجهة العميل.
class NinetyNineMatch {
  const NinetyNineMatch({
    required this.roomId,
    required this.status,
    required this.teamMode,
    required this.startingPoints,
    required this.total,
    required this.round,
    required this.direction,
    required this.currentPlayerId,
    required this.currentPlayerName,
    required this.participants,
    required this.teams,
    required this.yourHand,
    required this.handCount,
    this.lastPlayedCard,
    this.winnerTeamId,
    this.botParticipants = const [],
    this.bannedBots = const [],
  });

  final String roomId;
  final NinetyNineMatchStatus status;
  final String teamMode;
  final int startingPoints;
  final int total;
  final int round;
  final int direction;
  final String currentPlayerId;
  final String currentPlayerName;
  final List<NinetyNineParticipant> participants;
  final List<NinetyNineTeam> teams;
  final List<NinetyNineCard> yourHand;
  final int handCount;
  final NinetyNineCard? lastPlayedCard;
  final String? winnerTeamId;
  final List<NinetyNineBotParticipant> botParticipants;
  final List<NinetyNineBotParticipant> bannedBots;

  bool get isRunning => status == NinetyNineMatchStatus.running;
  bool get isPaused => status == NinetyNineMatchStatus.paused;
  bool get isLive => isRunning || isPaused;
  bool get isFinished => status == NinetyNineMatchStatus.finished;
  bool get isTeamMatch => teamMode == 'teams';
  NinetyNineTeam? get winnerTeam {
    for (final team in teams) {
      if (team.id == winnerTeamId) return team;
    }
    return null;
  }

  bool isCurrentPlayer(String userId) => currentPlayerId == userId;
  NinetyNineTeam? teamFor(String userId) {
    for (final team in teams) {
      if (team.memberIds.contains(userId)) return team;
    }
    return null;
  }

  String scoreAnnouncement({required String finalScoreLabel}) =>
      '${teams.map((team) => '${team.name} ${team.points}').join(', ')}، '
      '$finalScoreLabel $startingPoints.';

  Map<String, dynamic> toData() => {
        'status': status.name,
        'teamMode': teamMode,
        'startingPoints': startingPoints,
        'total': total,
        'round': round,
        'direction': direction,
        'currentPlayerId': currentPlayerId,
        'currentPlayerName': currentPlayerName,
        'participants': participants.map((p) => p.toData()).toList(),
        'teams': teams.map((t) => t.toData()).toList(),
        'yourHand': yourHand.map((c) => c.toData()).toList(),
        'handCount': handCount,
        if (lastPlayedCard != null) 'lastPlayedCard': lastPlayedCard!.toData(),
        if (winnerTeamId != null) 'winnerTeamId': winnerTeamId,
        'botParticipants': botParticipants.map((b) => b.toData()).toList(),
        'bannedBots': bannedBots.map((b) => b.toData()).toList(),
      };

  factory NinetyNineMatch.fromData({
    required String roomId,
    required Map<String, dynamic> data,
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

    final statusRaw = data['status'] as String?;
    final status = NinetyNineMatchStatus.values.firstWhere(
      (s) => s.name == statusRaw,
      orElse: () => NinetyNineMatchStatus.waitingForPlayers,
    );

    // teamMode افتراضي individual مع تحقق
    final rawTeamMode = data['teamMode'] as String?;
    final teamMode = (rawTeamMode == 'teams' || rawTeamMode == 'individual') ? rawTeamMode! : 'individual';

    // startingPoints 1..20 الافتراضي 10
    int sp = parseInt(data['startingPoints'], 10);
    if (sp < 1) sp = 10;
    if (sp > 50) sp = 50;

    final total = parseInt(data['total'], 0);
    final round = parseInt(data['round'], 0).clamp(0, 1000);
    final direction = parseInt(data['direction'], 1);
    final safeDir = direction == -1 ? -1 : 1;

    return NinetyNineMatch(
      roomId: roomId.trim().isNotEmpty ? roomId.trim() : s(data['roomId'], ''),
      status: status,
      teamMode: teamMode,
      startingPoints: sp,
      total: total,
      round: round,
      direction: safeDir,
      currentPlayerId: s(data['currentPlayerId'], ''),
      currentPlayerName: s(data['currentPlayerName'], ''),
      participants: (data['participants'] as List? ?? const [])
          .whereType<Map>()
          .map((item) => NinetyNineParticipant.fromData(Map<String, dynamic>.from(item)))
          .where((p) => p.id.isNotEmpty)
          .toList(growable: false),
      teams: (data['teams'] as List? ?? const [])
          .whereType<Map>()
          .map((item) => NinetyNineTeam.fromData(Map<String, dynamic>.from(item)))
          .where((t) => t.id.isNotEmpty)
          .toList(growable: false),
      yourHand: (data['yourHand'] as List? ?? const [])
          .whereType<Map>()
          .map((item) => NinetyNineCard.fromData(Map<String, dynamic>.from(item)))
          .where((c) => c.id.isNotEmpty || c.name.isNotEmpty)
          .toList(growable: false),
      handCount: parseInt(data['handCount'], 0).clamp(0, 52),
      lastPlayedCard: data['lastPlayedCard'] is Map
          ? NinetyNineCard.fromData(Map<String, dynamic>.from(data['lastPlayedCard'] as Map))
          : null,
      winnerTeamId: data['winnerTeamId'] is String && (data['winnerTeamId'] as String).trim().isNotEmpty
          ? (data['winnerTeamId'] as String).trim()
          : null,
      botParticipants: (data['botParticipants'] as List? ?? const [])
          .whereType<Map>()
          .map((item) => NinetyNineBotParticipant.fromData(Map<String, dynamic>.from(item)))
          .where((b) => b.id.isNotEmpty)
          .toList(growable: false),
      bannedBots: (data['bannedBots'] as List? ?? const [])
          .whereType<Map>()
          .map((item) => NinetyNineBotParticipant.fromData(Map<String, dynamic>.from(item)))
          .where((b) => b.id.isNotEmpty)
          .toList(growable: false),
    );
  }
}
