import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gameplanet/src/core/accessibility/game_announcer.dart';
import 'package:gameplanet/src/core/audio/audio_feedback_service.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/shared/models/room.dart';

import 'cog_error_messages.dart';
import 'game_live_client.dart';
export 'game_live_client.dart';

class GamePanel extends ConsumerStatefulWidget {
  const GamePanel({
    required this.room,
    required this.currentUserId,
    this.enableConnection = true,
    super.key,
  });

  final Room room;
  final String currentUserId;
  final bool enableConnection;

  @override
  ConsumerState<GamePanel> createState() => _GamePanelState();
}

class _GamePanelState extends ConsumerState<GamePanel> {
  static const _audioPrefix = 'assets/audio/games/clash-of-geniuses';

  late final AudioFeedbackService _audio;
  late final GameAnnouncer _announcer;
  late final GameLiveClient _client;
  StreamSubscription<Map<String, dynamic>>? _subscription;

  String _status = 'waiting';
  int _currentRound = 0;
  int _totalRounds = 10;
  int _configuredRounds = 10;
  int _startingLives = 4;
  bool _isDeciderRound = false;
  bool _showLivesMeta = false;
  String _teamMode = 'individual';
  List<Map<String, dynamic>> _teams = const [];
  List<Map<String, dynamic>> _activeDuelists = const [];
  String? _myTeamId;
  bool _isTurnActive = true;
  int _lastAnnouncedStandbyRound = 0;
  int _readingSecondsLeft = 0;
  DateTime? _readingDeadline;
  Timer? _readingTimer;
  int _remainingSeconds = 0;
  bool _hurryUpPlayed = false;
  Timer? _countdownTimer;
  Timer? _lifeGainedTimer;

  String? _questionId;
  String _questionPrompt = '';
  List<String> _options = const [];
  int? _selectedAnswerIndex;
  int? _revealedCorrectIndex;

  bool _isAnswerSubmitted = false;
  Map<String, int> _scores = const {};
  Map<String, int> _streaks = const {};
  final Set<String> _eliminatedPlayerIds = {};

  /// معرّف آخر سؤال أُعلن للاعب؛ يمنع إعادة قراءة السؤال نفسه عند كل لقطة
  /// (وخصوصًا لقطة ما بعد استعادة الاتصال) فيسمع اللاعب السؤال مرارًا.
  String? _announcedQuestionId;

  /// هل نُفّذت قراءة اللقطة المحفوظة الأولى؟ حارس ضد تكرارها في كل استدعاء
  /// لـ`didChangeDependencies`.
  bool _restoredInitialSnapshot = false;

  /// هل يقول الخادم إنّ هذا المستخدم ليس من لاعبي المباراة؟
  ///
  /// **ولماذا نحتاجه مع فحص قائمة الأعضاء؟** لأن الخادم هو من يملك قائمة
  /// اللاعبين فعلًا (`players`)، وقائمة أعضاء الغرفة قد تتأخّر أو تُعاد قراءتها
  /// بلا تحديث. وإذا اختلف الحكمان فالأسوأ أن يظنّ المتفرج نفسه لاعبًا فيحاول
  /// الإجابة ويرى أزرارًا لا تعمل. فالحكمان يُجمعان بـ«أو».
  bool _snapshotIsSpectator = false;

  bool get _isCurrentSpectator {
    if (_snapshotIsSpectator) return true;
    for (final member in widget.room.members) {
      if (member.userId == widget.currentUserId) {
        return member.isListener;
      }
    }
    return false;
  }

  @override
  void initState() {
    super.initState();
    _audio = ref.read(audioFeedbackProvider);
    _announcer = ref.read(gameAnnouncerProvider);
    _client = GameLiveClient.getForRoom(widget.room);
    _client.gestureHandler = _handleGesture;
    _status = _client.gameStatus;
    _listenToEvents();
    // **ولا قراءة للسياق هنا.** كان السطر التالي يُنفَّذ داخل `initState`:
    //   if (_client.snapshot.isNotEmpty) _handleSnapshot({'state': …});
    // و`_handleSnapshot` تستدعي `AppStrings.of(context)` التي تُنفّذ داخليًا
    // `Localizations.localeOf(context)` — وهي ممنوعة قبل انتهاء `initState`
    // وترفع خطأً في نسخ التطوير. النقل إلى `didChangeDependencies` هو النمط
    // الصحيح نفسه المستعمل في «حجر ورقة مقص».
    if (widget.enableConnection) {
      unawaited(_client.ensureConnected());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _client.setLanguageCode(Localizations.localeOf(context).languageCode);
    if (_restoredInitialSnapshot) return;
    _restoredInitialSnapshot = true;
    if (_client.snapshot.isNotEmpty) {
      _handleSnapshot({'state': _client.snapshot});
    }
  }

  @override
  void didUpdateWidget(covariant GamePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_isCurrentSpectator) _clearSpectatorContent();
  }

  void _cancelAllRoundTimers() {
    _readingTimer?.cancel();
    _readingTimer = null;
    _readingDeadline = null;
    _countdownTimer?.cancel();
    _countdownTimer = null;
    _lifeGainedTimer?.cancel();
    _lifeGainedTimer = null;
    _roundDeadline = null;
  }

  void _clearSpectatorContent() {
    _cancelAllRoundTimers();
    unawaited(_audio.stopImportedGameLoop());
    unawaited(_audio.stopImportedGameEffects());
    unawaited(_announcer.stop());
    setState(() {
      _status = 'waiting';
      _currentRound = 0;
      _readingSecondsLeft = 0;
      _remainingSeconds = 0;
      _questionId = null;
      _questionPrompt = '';
      _options = const [];
      _selectedAnswerIndex = null;
      _revealedCorrectIndex = null;
      _isAnswerSubmitted = false;
      _announcedQuestionId = null;
      _scores = const {};
      _eliminatedPlayerIds.clear();
    });
  }

  /// ينطق [text] بأسرع قناة متاحة.
  ///
  /// **ولماذا لا `Accessibility.announce`؟** لأنها تعتمد `SemanticsService`
  /// ولا تنطق شيئًا ما لم يكن قارئ الشاشة مفعّلًا. وهذه اللعبة تطلب من اللاعب
  /// إطفاء قارئ الشاشة لأجل أسرع استجابة — فيصبح كل إعلان أثناء اللعب الفعلي
  /// صامتًا تمامًا. `GameAnnouncer` يغلق الفجوة: يستعمل قارئ الشاشة إن كان
  /// مفعّلًا، وإلا نطق مباشرة بمحرّك النظام بلغة اللاعب.
  void _announce(
    String text, {
    AnnouncePriority priority = AnnouncePriority.normal,
  }) {
    if (_isCurrentSpectator) return;
    unawaited(
      _announcer.announce(text, priority: priority),
    );
  }

  @override
  void dispose() {
    if (_client.gestureHandler == _handleGesture) {
      _client.gestureHandler = null;
    }
    _cancelAllRoundTimers();
    _subscription?.cancel();
    unawaited(_audio.stopImportedGameLoop());
    unawaited(_audio.stopImportedGameEffects());
    unawaited(_announcer.stop());
    super.dispose();
  }

  void _listenToEvents() {
    _subscription = _client.events.listen((event) {
      if (!mounted) return;
      final type = event['type'] as String?;
      // المتفرّج يتجاهل أحداث المباراة كلها إلا لقطة الغرفة وإشارات الأجواء
      // الخالية من المحتوى (`spectator_ambience`) التي يُرسلها الخادم خصيصًا.
      if (type != 'snapshot' &&
          type != 'spectator_ambience' &&
          _isCurrentSpectator) {
        return;
      }
      switch (type) {
        case 'snapshot':
          _handleSnapshot(event);
          break;
        case 'spectator_ambience':
          _handleSpectatorAmbience(event);
          break;
        case 'game_started':
          _handleGameStarted(event);
          break;
        case 'new_round':
          _handleNewRound(event);
          break;
        case 'round_result':
          _handleRoundResult(event);
          break;
        case 'player_eliminated':
          _handlePlayerEliminated(event);
          break;
        case 'player_removed':
          _handlePlayerRemoved(event);
          break;
        case 'answer_submitted':
          _handleAnswerSubmitted(event);
          break;
        case 'game_paused':
          _handleGamePaused();
          break;
        case 'game_resumed':
          _handleGameResumed();
          break;
        case 'game_stopped':
          _handleGameStopped();
          break;
        case 'match_won':
          _handleMatchWon(event);
          break;
        case 'connection_lost':
          _handleConnectionLost();
          break;
        case 'connection_restored':
          _handleConnectionRestored();
          break;
        case 'error':
          _handleError(event);
          break;
      }
    });
  }

  void _handleConnectionLost() {
    _cancelAllRoundTimers();
    unawaited(ref.read(audioFeedbackProvider).stopImportedGameLoop());
    setState(() {
      _status = 'waiting';
      _readingSecondsLeft = 0;
      // **وفكّ القفل المتفائل على الإجابة.** القفل يُوضع عند اللمس قبل أن
      // يعرف أحد هل وصلت الإجابة إلى الخادم. فإن انقطعت القناة فقد لا تكون
      // وصلت، ويبقى `_isAnswerSubmitted` صحيحًا فتُقفل الخيارات إلى آخر
      // الجولة: يسمع اللاعب «فقد الاتصال…» ثم «تم استعادة الاتصال.» ثم يجد
      // كل الخيارات معطَّلة بلا سبب مفهوم ولا وسيلة للإجابة.
      //
      // **والفكّ آمن لأن اللقطة تحكم.** بعد إعادة `join` تأتي لقطة من الخادم
      // تحمل `myAnswer`؛ فإن كانت الإجابة قد سُجّلت فعلًا أُعيد القفل فورًا
      // (انظر `_handleSnapshot`)، وإن لم تُسجَّل بقيت الخيارات مفتوحة فيستطيع
      // اللاعب الإجابة. فلا يُفتح باب إجابة مزدوجة بحال.
      _selectedAnswerIndex = null;
      _isAnswerSubmitted = false;
      // **وإعادة إعلان السؤال بعد العودة.** اللوحة تختفي كلها أثناء الانقطاع
      // (`_status != 'in_progress'`)، فيفقد اللاعب الأعمى موضعه في الجولة:
      // لا يسمع السؤال ولا يعرف كم مضى. وتصفير هذا المعرّف يجعل أول لقطة بعد
      // إعادة الاتصال تُعلن السؤال الحالي **مرة واحدة** — ثم يُعاد ضبطه فلا
      // يتكرّر الإعلان مع كل لقطة تالية.
      _announcedQuestionId = null;
    });
    unawaited(ref.read(audioFeedbackProvider).play(AppSound.connectionLost));
    _announce(
      AppStrings.of(context).text('فقد الاتصال بالخادم، وجارٍ محاولة العودة…'),
      priority: AnnouncePriority.critical,
    );
  }

  void _handleConnectionRestored() {
    // اللقطة القادمة من الخادم بعد إعادة `join` هي التي تُعيد بناء الشاشة
    // (السؤال، الاختيار المسجّل، الأرصدة). فلا نبني شيئًا هنا.
    unawaited(
      ref.read(audioFeedbackProvider).play(AppSound.connectionRestored),
    );
    _announce(
      AppStrings.of(context).text('تم استعادة الاتصال.'),
      priority: AnnouncePriority.critical,
    );
  }

  void _handleSnapshot(Map<String, dynamic> event) {
    final state = event['state'] as Map<String, dynamic>? ?? {};
    _snapshotIsSpectator = state['isSpectator'] == true;
    if (_isCurrentSpectator) {
      _clearSpectatorContent();
      // اللقطة الخالية من المحتوى قد تحمل مرحلة المباراة وتوقيتها فقط
      // (`ambience`)، فيُستأنف الصوت المحيط بلا إعادة أي سؤال أو نتيجة.
      final ambience = state['ambience'] as Map<String, dynamic>?;
      if (ambience != null) {
        final phase = ambience['phase'] as String? ?? '';
        final remaining = (ambience['remainingSeconds'] as num?)?.toInt() ?? 0;
        if (phase == 'round_started' || phase == 'resumed') {
          unawaited(
            _audio.startImportedGameLoop(
              '$_audioPrefix/bg_music.ogg',
              relativeVolume: 0.15,
            ),
          );
          if (remaining > 0) {
            _remainingSeconds = remaining;
            _startCountdown();
          }
        }
      }
      return;
    }
    final status = state['status'] as String? ?? 'waiting';
    final currentRound = state['currentRound'] as int? ?? 0;
    final totalRounds = state['totalRounds'] as int? ?? 10;
    final configuredRounds = state['configuredRounds'] as int? ?? totalRounds;
    final hasLivesMeta =
        state.containsKey('startingLives') || state['isDeciderRound'] == true;
    final startingLives = state['startingLives'] as int? ?? 4;
    final teamMode = state['teamMode'] as String? ?? 'individual';
    final rawTeams = state['teams'] as List?;
    final teams = rawTeams == null
        ? const <Map<String, dynamic>>[]
        : rawTeams
              .whereType<Map>()
              .map((t) => Map<String, dynamic>.from(t))
              .toList();
    final rawDuelists = state['activeDuelists'] as List?;
    final activeDuelists = rawDuelists == null
        ? const <Map<String, dynamic>>[]
        : rawDuelists
              .whereType<Map>()
              .map((d) => Map<String, dynamic>.from(d))
              .toList();
    final myTeamId =
        state['myTeamId'] as String? ??
        _findMyTeamIdIn(teams, widget.currentUserId);
    final isTurnActive = teamMode != 'teams'
        ? true
        : (state['isTurnActive'] as bool? ?? true);
    final isDeciderRound =
        state['isDeciderRound'] == true ||
        (configuredRounds > 0 && currentRound > configuredRounds);
    final readingSeconds = state['readingSeconds'] as int? ?? 0;
    final remainingSeconds = state['remainingSeconds'] as int? ?? 0;
    final rawScores = state['scores'] as Map<String, dynamic>? ?? {};
    final rawStreaks = state['streaks'] as Map<String, dynamic>? ?? {};
    final question = state['question'] as Map<String, dynamic>?;
    final paused = state['paused'] == true;
    final serverSpectator = state['isSpectator'] == true;
    final myAnswer = state['myAnswer'];

    final scores = <String, int>{
      for (final entry in rawScores.entries)
        entry.key: (entry.value as num).toInt(),
    };
    final streaks = <String, int>{
      for (final entry in rawStreaks.entries)
        entry.key: (entry.value as num).toInt(),
    };

    final prompt = question?['prompt'] as String? ?? '';
    final rawOptions = question?['options'] as List? ?? [];
    final options = rawOptions.map((o) => o.toString()).toList();
    final qId = question?['id'] as String?;

    // **الإجابة المسجّلة تُستعاد من اللقطة.** كان العميل يقرأ من الحالة كل شيء
    // إلا `myAnswer`، فمن ينقطع اتصاله في منتصف جولة ثم يعود يجد أزرار
    // الإجابة مفتوحة، يضغط ثانية فيرفض الخادم إجابته برسالة غامضة. الآن يعود
    // فيرى ما سجّله بالفعل.
    final restoredAnswer = myAnswer is num ? myAnswer.toInt() : null;
    final roundChanged = qId != _questionId || currentRound != _currentRound;
    final revealed = state['roundState'] == 'revealed';
    _cancelAllRoundTimers();

    setState(() {
      _status = paused ? 'paused' : status;
      _currentRound = currentRound;
      _totalRounds = totalRounds;
      _configuredRounds = configuredRounds;
      _startingLives = startingLives;
      _isDeciderRound = isDeciderRound;
      _showLivesMeta = hasLivesMeta || teamMode == 'teams';
      _teamMode = teamMode;
      _teams = teams;
      _activeDuelists = activeDuelists;
      _myTeamId = myTeamId;
      _isTurnActive = isTurnActive;
      _readingSecondsLeft = isTurnActive && !revealed ? readingSeconds : 0;
      _remainingSeconds = isTurnActive ? remainingSeconds : 0;
      _scores = scores;
      _streaks = streaks;
      _snapshotIsSpectator = serverSpectator;
      // الرصيد صفر في نظام «نقاط البقاء» يعني إقصاءً. واللقطة لا تحمل علم
      // الإقصاء لكل لاعب، فاستنتاجه من الرصيد هو ما يُعيد بناء الحالة بعد
      // إعادة الاتصال — وإلا عاد المُقصى يظنّ نفسه حيًّا فيحاول الإجابة.
      _eliminatedPlayerIds
        ..clear()
        ..addAll(scores.entries.where((e) => e.value <= 0).map((e) => e.key));
      _questionPrompt = prompt;
      _options = options;
      _questionId = qId;
      if (roundChanged) _hurryUpPlayed = false;
      _selectedAnswerIndex = restoredAnswer;
      _isAnswerSubmitted = restoredAnswer != null;
      _revealedCorrectIndex = revealed
          ? (question?['correctAnswerIndex'] as num?)?.toInt()
          : null;
    });

    if (status != 'in_progress' || paused) {
      unawaited(_audio.stopImportedGameLoop());
      return;
    }

    unawaited(
      ref
          .read(audioFeedbackProvider)
          .startImportedGameLoop(
            '$_audioPrefix/bg_music.ogg',
            relativeVolume: 0.15,
          ),
    );
    if (teamMode == 'teams' && !isTurnActive) {
      if (currentRound > 0 && currentRound != _lastAnnouncedStandbyRound) {
        _lastAnnouncedStandbyRound = currentRound;
        _announceDuelStandby(activeDuelists, AppStrings.of(context));
      }
      return;
    }
    if (!revealed) {
      _startPhaseTimers();
    }
    // **ولا يُعاد إعلان السؤال نفسه.** اللقطة تصل عند الانضمام وعند كل عودة
    // اتصال وعند تغيير البوتات؛ وفي إعلان السؤال كل مرة يسمعه اللاعب من أوله
    // ويظنّ أن الجولة أُعيدت من الصفر.
    if (prompt.isNotEmpty && qId != null && qId != _announcedQuestionId) {
      _announcedQuestionId = qId;
      final strings = AppStrings.of(context);
      final roundLabel = isDeciderRound
          ? strings.text('جولة الحسم {number}', {'number': currentRound})
          : currentRound <= 1
          ? strings.text('ظهر السؤال الأول')
          : strings.text('بدأت الجولة {number}', {'number': currentRound});
      final optionsText = options
          .asMap()
          .entries
          .map((e) => '${e.key + 1}: ${e.value}')
          .join(', ');
      _announce('$roundLabel. $prompt. $optionsText');
    }
  }

  void _handleGameStarted(Map<String, dynamic> event) {
    unawaited(ref.read(audioFeedbackProvider).play(AppSound.gameStarted));
    unawaited(
      ref
          .read(audioFeedbackProvider)
          .startImportedGameLoop(
            '$_audioPrefix/bg_music.ogg',
            relativeVolume: 0.15,
          ),
    );
    final configuredRounds =
        event['configuredRounds'] as int? ?? event['totalRounds'] as int? ?? 10;
    final startingLives = event['startingLives'] as int? ?? 4;
    final teamMode = event['teamMode'] as String? ?? 'individual';
    final rawTeams = event['teams'] as List?;
    final teams = rawTeams == null
        ? const <Map<String, dynamic>>[]
        : rawTeams
              .whereType<Map>()
              .map((t) => Map<String, dynamic>.from(t))
              .toList();
    setState(() {
      _status = 'in_progress';
      _currentRound = 0;
      _totalRounds = configuredRounds;
      _configuredRounds = configuredRounds;
      _startingLives = startingLives;
      _isDeciderRound = false;
      _teamMode = teamMode;
      _teams = teams;
      _activeDuelists = const [];
      _myTeamId = _findMyTeamIdIn(teams, widget.currentUserId);
      _isTurnActive = true;
      _lastAnnouncedStandbyRound = 0;
      _showLivesMeta = event.containsKey('startingLives') || teamMode == 'teams';
      _scores = const {};
      _streaks = const {};
      _eliminatedPlayerIds.clear();
      _selectedAnswerIndex = null;
      _revealedCorrectIndex = null;
      _isAnswerSubmitted = false;
      _questionId = null;
      _questionPrompt = '';
      _options = const [];
      _announcedQuestionId = null;
    });
    _announce(AppStrings.of(context).text('بدأت اللعبة'));
  }

  void _handleNewRound(Map<String, dynamic> event) {
    _cancelAllRoundTimers();
    final question = event['question'] as Map<String, dynamic>?;
    final roundNumber = event['roundNumber'] as int? ?? (_currentRound + 1);
    final totalRounds = event['totalRounds'] as int? ?? _totalRounds;
    final configuredRounds =
        event['configuredRounds'] as int? ?? _configuredRounds;
    final startingLives = event['startingLives'] as int? ?? _startingLives;
    final teamMode = event['teamMode'] as String? ?? _teamMode;
    final rawTeams = event['teams'] as List?;
    final teams = rawTeams == null
        ? _teams
        : rawTeams
              .whereType<Map>()
              .map((t) => Map<String, dynamic>.from(t))
              .toList();
    final rawDuelists = event['activeDuelists'] as List?;
    final activeDuelists = rawDuelists == null
        ? const <Map<String, dynamic>>[]
        : rawDuelists
              .whereType<Map>()
              .map((d) => Map<String, dynamic>.from(d))
              .toList();
    final isTurnActive = teamMode != 'teams'
        ? true
        : (event['isTurnActive'] as bool? ?? question != null);
    final isDeciderRound =
        event['isDeciderRound'] == true || roundNumber > configuredRounds;
    final readingSeconds = isTurnActive
        ? (event['readingSeconds'] as int? ?? 0)
        : 0;
    final durationSeconds = event['durationSeconds'] as int? ?? 15;
    final rawStreaks = event['streaks'] as Map<String, dynamic>? ?? {};
    final streaks = <String, int>{
      for (final entry in rawStreaks.entries)
        entry.key: (entry.value as num).toInt(),
    };

    final qId = isTurnActive ? (question?['id'] as String? ?? '') : null;
    final prompt = isTurnActive ? (question?['prompt'] as String? ?? '') : '';
    final rawOptions = isTurnActive ? (question?['options'] as List? ?? []) : [];
    final options = rawOptions.map((o) => o.toString()).toList();

    setState(() {
      _status = 'in_progress';
      _currentRound = roundNumber;
      _totalRounds = totalRounds;
      _configuredRounds = configuredRounds;
      _startingLives = startingLives;
      _isDeciderRound = isDeciderRound;
      _teamMode = teamMode;
      _teams = teams;
      _activeDuelists = activeDuelists;
      _myTeamId =
          event['myTeamId'] as String? ??
          _findMyTeamIdIn(teams, widget.currentUserId) ??
          _myTeamId;
      _isTurnActive = isTurnActive;
      if (event.containsKey('startingLives') ||
          event['isDeciderRound'] == true ||
          teamMode == 'teams') {
        _showLivesMeta = true;
      }
      if (streaks.isNotEmpty) _streaks = streaks;
      _readingSecondsLeft = readingSeconds;
      _remainingSeconds = isTurnActive ? durationSeconds : 0;
      _hurryUpPlayed = false;
      _questionId = qId;
      _questionPrompt = prompt;
      _options = options;
      _selectedAnswerIndex = null;
      _revealedCorrectIndex = null;
      _isAnswerSubmitted = false;
      _announcedQuestionId = qId;
    });

    final strings = AppStrings.of(context);
    if (teamMode == 'teams' && !isTurnActive) {
      // في وضع الفرق يُخفى السؤال والخيارات وتكتكة الوقت عن الزميل المنتظر.
      _lastAnnouncedStandbyRound = roundNumber;
      _announceDuelStandby(activeDuelists, strings);
      return;
    }

    unawaited(
      ref
          .read(audioFeedbackProvider)
          .playImportedGameEffect(
            '$_audioPrefix/round_start.wav',
            relativeVolume: 0.9,
          ),
    );

    String roundLabel;
    if (teamMode == 'teams') {
      final opponentName = _opponentDuelistName(activeDuelists, strings);
      roundLabel = isDeciderRound
          ? strings.text('جولة الحسم {number}! دورك الآن ضد {opponent}', {
              'number': roundNumber,
              'opponent': opponentName,
            })
          : strings.text('دورك الآن! أنت ضد {opponent}', {
              'opponent': opponentName,
            });
    } else {
      roundLabel = isDeciderRound
          ? strings.text('جولة الحسم {number}', {'number': roundNumber})
          : roundNumber == 1
          ? strings.text('ظهر السؤال الأول')
          : strings.text('بدأت الجولة {number}', {'number': roundNumber});
    }

    final optionsText = options
        .asMap()
        .entries
        .map((e) => '${e.key + 1}: ${e.value}')
        .join(', ');
    _announce(
      '$roundLabel. $prompt. $optionsText',
      priority: AnnouncePriority.critical,
    );

    _startPhaseTimers();
  }

  /// المتفرّج يسمع أجواء المباراة الحية فقط: أصوات مراحل وتكتكة العدّ،
  /// بلا سؤال ولا خيارات ولا إجابات ولا نتائج ولا نقاط ولا فائز ولا نطق.
  /// الخادم يرسل `spectator_ambience` خاليًا من كل محتوى، والشاشة تبقى
  /// فارغة كأن اللعبة لم تبدأ — يتغيّر الصوت وحده.
  void _handleSpectatorAmbience(Map<String, dynamic> event) {
    if (!_isCurrentSpectator) return;
    final phase = event['phase'] as String? ?? '';
    final remaining = (event['remainingSeconds'] as num?)?.toInt() ?? 0;
    switch (phase) {
      case 'game_started':
        unawaited(
          _audio.startImportedGameLoop(
            '$_audioPrefix/bg_music.ogg',
            relativeVolume: 0.15,
          ),
        );
      case 'round_started':
        unawaited(
          _audio.startImportedGameLoop(
            '$_audioPrefix/bg_music.ogg',
            relativeVolume: 0.15,
          ),
        );
        unawaited(
          _audio.playImportedGameEffect(
            '$_audioPrefix/round_start.wav',
            relativeVolume: 0.9,
          ),
        );
        if (remaining > 0) {
          _remainingSeconds = remaining;
          _startCountdown();
        }
      case 'round_ended':
        _countdownTimer?.cancel();
        _roundDeadline = null;
        unawaited(
          _audio.playImportedGameEffect(
            '$_audioPrefix/round_end.wav',
            relativeVolume: 0.85,
          ),
        );
      case 'paused':
        _countdownTimer?.cancel();
        _roundDeadline = null;
        unawaited(_audio.stopImportedGameLoop());
        unawaited(
          _audio.playImportedGameEffect('$_audioPrefix/cog_pause.wav'),
        );
      case 'resumed':
        unawaited(
          _audio.startImportedGameLoop(
            '$_audioPrefix/bg_music.ogg',
            relativeVolume: 0.15,
          ),
        );
        unawaited(
          _audio.playImportedGameEffect('$_audioPrefix/cog_resume.wav'),
        );
        if (remaining > 0) {
          _remainingSeconds = remaining;
          _startCountdown();
        }
      case 'match_finished':
      case 'stopped':
        _countdownTimer?.cancel();
        _roundDeadline = null;
        unawaited(_audio.stopImportedGameLoop());
    }
  }

  /// نافذة الثواني الأخيرة: عندها تبدأ التكتكة ويُطلَق نداء الاستعجال.
  static const _finalSecondsWindow = 5;

  /// الموعد النهائي للجولة على ساعة الجهاز.
  ///
  /// **ولماذا موعد لا عدّاد؟** كان كل نبضة تُنقص ثانية من عدّاد محلي، فإذا خرج
  /// التطبيق من المقدمة (وهو أمر شائع جدًّا على الهاتف) توقف المؤقّت وتوقّف
  /// العدّ معه بينما يستمر الخادم — وعاد اللاعب يرى وقتًا مخالفًا للواقع.
  /// والخادم لا يبثّ عدّاده كل ثانية (يُحدَّث في اللقطة وحدها). فصار الموعد
  /// يُضبط مرة واحدة، وكل نبضة **تقيس** ما تبقّى منه على ساعة الجهاز، فأي
  /// انقطاع في المؤقّت لا يُفسد القيمة.
  DateTime? _roundDeadline;

  void _startPhaseTimers() {
    if (_readingSecondsLeft > 0) {
      _startReadingCountdown();
    } else if (_remainingSeconds > 0) {
      _startCountdown();
    }
  }

  /// فترة قراءة السؤال الأولية (5 ثوانٍ): يبقى فيها المؤقت الحقيقي مخفياً
  /// وصامتاً حتى يقرأ اللاعب السؤال، وبعد انقضائها يظهر المؤقت ويبدأ العدّ.
  void _startReadingCountdown() {
    _readingTimer?.cancel();
    _countdownTimer?.cancel();
    _roundDeadline = null;
    final initialReading = _readingSecondsLeft;
    if (initialReading <= 0) {
      if (_remainingSeconds > 0) {
        _startCountdown();
      }
      return;
    }
    _readingDeadline = DateTime.now().add(Duration(seconds: initialReading));
    _readingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final deadline = _readingDeadline;
      if (deadline == null) {
        timer.cancel();
        return;
      }
      final wallLeft =
          (deadline.difference(DateTime.now()).inMilliseconds / 1000).ceil();
      final tickLeft = initialReading - timer.tick;
      final secondsLeft = math.min(wallLeft, tickLeft);
      if (secondsLeft > 0) {
        if (secondsLeft != _readingSecondsLeft) {
          setState(() {
            _readingSecondsLeft = secondsLeft;
          });
        }
      } else {
        timer.cancel();
        _readingTimer = null;
        _readingDeadline = null;
        setState(() {
          _readingSecondsLeft = 0;
        });
        if (_status == 'in_progress' &&
            _revealedCorrectIndex == null &&
            _remainingSeconds > 0 &&
            (!_isTeamMode || _isTurnActive)) {
          _startCountdown();
        }
      }
    });
  }

  void _startCountdown() {
    _readingTimer?.cancel();
    _readingTimer = null;
    _readingDeadline = null;
    _countdownTimer?.cancel();
    final initialSeconds = _remainingSeconds;
    _roundDeadline = DateTime.now().add(Duration(seconds: initialSeconds));

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final deadline = _roundDeadline;
      if (deadline == null) {
        timer.cancel();
        return;
      }
      final wallLeft =
          (deadline.difference(DateTime.now()).inMilliseconds / 1000).ceil();
      final tickLeft = initialSeconds - timer.tick;
      final secondsLeft = math.min(wallLeft, tickLeft);

      if (secondsLeft > 0) {
        if (secondsLeft != _remainingSeconds) {
          setState(() {
            _remainingSeconds = secondsLeft;
          });
        }

        // تكتكة المؤقت (بعد انتهاء فترة قراءة السؤال): هادئة في البداية ثم
        // حماسية ومشدودة في آخر 5 ثوانٍ لعدم التشويش على قارئ الشاشة.
        final isFinalWindow = secondsLeft <= _finalSecondsWindow;
        unawaited(
          ref
              .read(audioFeedbackProvider)
              .playImportedGameEffect(
                isFinalWindow
                    ? '$_audioPrefix/timer_tick.wav'
                    : '$_audioPrefix/timer_tick_soft.wav',
                relativeVolume: isFinalWindow ? 0.55 : 0.30,
                layer: ImportedGameAudioLayer.alert,
              ),
        );

        // نداء الاستعجال عند دخول النافذة، مرة واحدة في الجولة.
        if (secondsLeft <= _finalSecondsWindow && !_hurryUpPlayed) {
          _hurryUpPlayed = true;
          // **نداء الاستعجال بالنطق لا بملف صوتي.** ملفات
          // `hurry_up_ar/en/fr/es.wav` الأربعة متطابقة بايت ببايت (بصمة MD5
          // واحدة: b743f3a3660f9393aa11d5f062aaf9c6)، فغير العربي يسمع نداءً
          // عربيًّا. وقناة النطق تنطق «أسرع!» بلغة اللاعب فعلًا.
          _announce(
            AppStrings.of(context).text('أسرع!'),
            priority: AnnouncePriority.critical,
          );
        }
      } else {
        timer.cancel();
        setState(() {
          _remainingSeconds = 0;
        });
      }
    });
  }

  void _handleRoundResult(Map<String, dynamic> event) {
    _cancelAllRoundTimers();
    _readingSecondsLeft = 0;
    final correctIndex = event['correctAnswerIndex'] as int? ?? 0;
    final rawScores = event['scores'] as Map<String, dynamic>? ?? {};
    final rawStreaks = event['streaks'] as Map<String, dynamic>? ?? {};
    final startingLives = event['startingLives'] as int? ?? _startingLives;
    final isDeciderRound = event['isDeciderRound'] == true;
    final deciderStarted = event['deciderStarted'] == true;
    final deciderClashSurvived = event['deciderClashSurvived'] == true;
    final rawComebacks = event['comebacks'] as List? ?? const [];
    final teamMode = event['teamMode'] as String? ?? _teamMode;
    final rawTeams = event['teams'] as List?;
    final teams = rawTeams == null
        ? _teams
        : rawTeams
              .whereType<Map>()
              .map((t) => Map<String, dynamic>.from(t))
              .toList();
    final scores = <String, int>{
      for (final entry in rawScores.entries)
        entry.key: (entry.value as num).toInt(),
    };
    final streaks = <String, int>{
      for (final entry in rawStreaks.entries)
        entry.key: (entry.value as num).toInt(),
    };

    setState(() {
      if (_isTurnActive) {
        _revealedCorrectIndex = correctIndex;
      }
      _teamMode = teamMode;
      _teams = teams;
      _scores = scores;
      _streaks = streaks;
      _startingLives = startingLives;
      _isDeciderRound = isDeciderRound;
      if (event.containsKey('startingLives') ||
          isDeciderRound ||
          rawComebacks.isNotEmpty ||
          deciderStarted ||
          teamMode == 'teams') {
        _showLivesMeta = true;
      }
    });

    unawaited(
      ref
          .read(audioFeedbackProvider)
          .playImportedGameEffect(
            '$_audioPrefix/round_end.wav',
            relativeVolume: 0.85,
          ),
    );

    final strings = AppStrings.of(context);
    final playerResults = event['playerResults'] as Map<String, dynamic>? ?? {};
    final correctNames = <String>[];
    final wrongNames = <String>[];
    for (final entry in playerResults.entries) {
      final pData = entry.value as Map<String, dynamic>? ?? {};
      // **المُقصى لا يُصنَّف «أجاب خطأً».** الخادم يُدرجه في النتائج بـ
      // `isCorrect: false` و`isEliminated: true`، وكان العميل يقرأ الأول وحده
      // فيسمع الجميع «فلان أجاب بشكل خاطئ» عن لاعب لم يجب في هذه الجولة أصلًا.
      // وإقصاؤه أُعلن سابقًا في حدث `player_eliminated`، فلا يُعاد هنا.
      if (pData['isEliminated'] == true) continue;
      final name = pData['name'] as String? ?? _resolvePlayerName(entry.key);
      final isCor = pData['isCorrect'] == true;
      if (isCor) {
        correctNames.add(name);
      } else {
        wrongNames.add(name);
      }
    }

    final resultsSummary = <String>[];
    if (correctNames.isNotEmpty) {
      resultsSummary.add(
        strings.text('{name} أجاب بشكل صحيح', {
          'name': correctNames.join(', '),
        }),
      );
    }
    if (wrongNames.isNotEmpty) {
      resultsSummary.add(
        strings.text('{name} أجاب بشكل خاطئ', {'name': wrongNames.join(', ')}),
      );
    }

    final resultQuestionId = _questionId;
    final resultRound = _currentRound;
    final resultAnswer = _selectedAnswerIndex;
    final isCorrect = resultAnswer == correctIndex;
    Future<void>.delayed(const Duration(milliseconds: 600), () {
      if (!mounted ||
          _isCurrentSpectator ||
          _questionId != resultQuestionId ||
          _currentRound != resultRound ||
          _status != 'in_progress') {
        return;
      }
      if (resultAnswer != null) {
        if (isCorrect) {
          unawaited(
            ref
                .read(audioFeedbackProvider)
                .playImportedGameEffect(
                  '$_audioPrefix/answer_correct.wav',
                  relativeVolume: 0.9,
                ),
          );
        } else {
          unawaited(
            ref
                .read(audioFeedbackProvider)
                .playImportedGameEffect(
                  '$_audioPrefix/answer_wrong.wav',
                  relativeVolume: 0.8,
                ),
          );
        }
      }

      final announceParts = <String>[];
      if (resultAnswer != null) {
        announceParts.add(
          isCorrect
              ? strings.text('إجابتك صحيحة!')
              : strings.text('إجابتك خاطئة!'),
        );
      }
      if (resultsSummary.isNotEmpty) {
        announceParts.add(resultsSummary.join('. '));
      }
      var earnedOwnLife = false;
      for (final item in rawComebacks.whereType<Map>()) {
        final pid = item['playerId'] as String? ?? '';
        final comebackTeamId = item['teamId'] as String?;
        final newScore = (item['newScore'] as num?)?.toInt() ?? 0;
        if (teamMode == 'teams' && comebackTeamId != null) {
          final teamName =
              item['teamName'] as String? ?? _resolveTeamName(comebackTeamId);
          final isMyTeamComeback = comebackTeamId == _myTeamId;
          if (isMyTeamComeback) earnedOwnLife = true;
          announceParts.add(
            isMyTeamComeback
                ? strings.text(
                    'رائع! استعاد فريقك روحاً (+1) بعد 4 إجابات صحيحة متتالية. رصيد فريقك الآن {score}.',
                    {'score': newScore},
                  )
                : strings.text(
                    'استعاد فريق {name} روحاً (+1) بعد 4 إجابات صحيحة متتالية!',
                    {'name': teamName},
                  ),
          );
        } else if (pid == widget.currentUserId) {
          earnedOwnLife = true;
          announceParts.add(
            strings.text(
              'رائع! استعدت روحاً (+1) بعد 4 إجابات صحيحة متتالية. رصيدك الآن {score}.',
              {'score': newScore},
            ),
          );
        } else {
          final pname = item['playerName'] as String? ?? _resolvePlayerName(pid);
          announceParts.add(
            strings.text(
              'استعاد {name} روحاً (+1) بعد 4 إجابات صحيحة متتالية!',
              {'name': pname},
            ),
          );
        }
      }
      if (earnedOwnLife) {
        _lifeGainedTimer?.cancel();
        _lifeGainedTimer = Timer(const Duration(milliseconds: 450), () {
          if (!mounted ||
              _isCurrentSpectator ||
              _questionId != resultQuestionId ||
              _currentRound != resultRound ||
              _status != 'in_progress') {
            return;
          }
          unawaited(
            _audio.playImportedGameEffect(
              '$_audioPrefix/life_gained.wav',
              relativeVolume: 0.9,
              layer: ImportedGameAudioLayer.alert,
            ),
          );
        });
      }
      if (teamMode == 'teams' && teams.length == 2) {
        final summary = teams
            .map((t) => '${t['name']}: ${t['score'] ?? 0}')
            .join(', ');
        announceParts.add(
          strings.text('أرواح الفرق: {scores}', {'scores': summary}),
        );
      }
      if (deciderClashSurvived) {
        announceParts.add(
          strings.text(
            'تعادل في اللحظة الحاسمة! تبقى لكل منكما روح واحدة لجولة حسم جديدة.',
          ),
        );
      }
      if (deciderStarted) {
        announceParts.add(
          strings.text(
            'انتهت الجولات المحددة بتعادل في الصدارة! تبدأ الآن جولات الحسم بلا تعادل، وتُعطّل استعادة الأرواح حتى يُحسم الفائز.',
          ),
        );
      }
      if (announceParts.isNotEmpty) {
        _announce(announceParts.join('. '));
      }
    });
  }

  void _handlePlayerEliminated(Map<String, dynamic> event) {
    final playerId = event['playerId'] as String? ?? '';
    final playerName =
        event['playerName'] as String? ?? _resolvePlayerName(playerId);

    setState(() {
      _eliminatedPlayerIds.add(playerId);
    });

    unawaited(
      ref
          .read(audioFeedbackProvider)
          .playImportedGameEffect(
            '$_audioPrefix/player_eliminated.wav',
            relativeVolume: 1.0,
          ),
    );

    final strings = AppStrings.of(context);
    // للمُقصى نفسه نصٌّ يخاطبه، وللبقية نصٌّ يسمّيه. والمفتاحان موجودان في
    // المعجم أصلًا، وكان الثاني وحده مستعملًا.
    _announce(
      playerId == widget.currentUserId
          ? strings.text('تم إقصاؤك من هذه المباراة')
          : strings.text('تم إقصاء {name} من المباراة!', {'name': playerName}),
      priority: AnnouncePriority.critical,
    );
  }

  /// عضو غادر الغرفة أو طُرد منها.
  ///
  /// **ولا يُبنى شيء من هذا الحدث.** اللقطة التي تليه مباشرةً تُعيد بناء قائمة
  /// اللاعبين والأرصدة كاملةً (وفي `_handleSnapshot` يُعاد اشتقاق المُقصَين من
  /// الأرصدة). فالمقصود هنا الإعلان وحده: اللاعب الأعمى لا يرى اسمًا يختفي من
  /// الشاشة، وبلا إعلان يبقى ينتظر دورًا لشخص غادر المباراة منذ زمن.
  void _handlePlayerRemoved(Map<String, dynamic> event) {
    final playerId = event['playerId'] as String? ?? '';
    final strings = AppStrings.of(context);
    if (playerId == widget.currentUserId) {
      // إزالة اللاعب نفسه: النصّ يخاطبه بصيغة المخاطَب لا بصيغة الغائب
      // («غادر أنت المباراة» صيغة ركيكة). والطرد من الغرفة نفسه يُعلنه
      // مسار الغرفة، فلا نُكرّر الإعلان هنا.
      _announce(
        strings.text('أنت لست لاعباً في هذه المباراة.'),
        priority: AnnouncePriority.critical,
      );
      return;
    }
    final playerName =
        event['playerName'] as String? ?? _resolvePlayerName(playerId);
    _announce(strings.text('غادر {name} المباراة.', {'name': playerName}));
  }

  /// الخادم يُقرّ باستلام الإجابة ويسجّلها.
  ///
  /// **ولماذا يُقرأ هذا الحدث؟** لأن قفل الخيارات عند اللمس **متفائل**: يُوضع
  /// قبل أن يُعرف هل وصلت الإجابة. فإذا انقطعت القناة فُكّ القفل
  /// (`_handleConnectionLost`) لأن الإجابة قد لا تكون وصلت. وهذا الحدث هو
  /// الحكم: إن وصل للمُرسِل نفسه فالإجابة سُجّلت، فيُعاد القفل.
  ///
  /// وإجابة لاعب آخر لا تُعلَن هنا: `round_result` في نهاية الجولة هي التي
  /// تسمّي من أجاب صحيحًا ومن أخطأ، والإعلان عند كل إجابة يُغرق قارئ الشاشة.
  void _handleAnswerSubmitted(Map<String, dynamic> event) {
    if (event['playerId'] != widget.currentUserId) return;
    if (_isAnswerSubmitted) return;
    setState(() {
      _isAnswerSubmitted = true;
    });
  }

  void _handleGamePaused() {
    if (_readingDeadline != null) {
      final readingLeft =
          (_readingDeadline!.difference(DateTime.now()).inMilliseconds / 1000)
              .ceil();
      _readingSecondsLeft = readingLeft > 0 ? readingLeft : 0;
    }
    if (_roundDeadline != null && _readingSecondsLeft <= 0) {
      final answerLeft =
          (_roundDeadline!.difference(DateTime.now()).inMilliseconds / 1000)
              .ceil();
      _remainingSeconds = answerLeft > 0 ? answerLeft : 0;
    }
    _cancelAllRoundTimers();
    unawaited(ref.read(audioFeedbackProvider).stopImportedGameLoop());
    setState(() {
      _status = 'paused';
    });
    unawaited(
      ref
          .read(audioFeedbackProvider)
          .playImportedGameEffect('$_audioPrefix/cog_pause.wav'),
    );
    _announce(
      AppStrings.of(context).text('تم إيقاف اللعبة مؤقتاً.'),
      priority: AnnouncePriority.critical,
    );
  }

  void _handleGameResumed() {
    setState(() {
      _status = 'in_progress';
    });
    unawaited(
      ref
          .read(audioFeedbackProvider)
          .startImportedGameLoop(
            '$_audioPrefix/bg_music.ogg',
            relativeVolume: 0.15,
          ),
    );
    unawaited(
      ref
          .read(audioFeedbackProvider)
          .playImportedGameEffect('$_audioPrefix/cog_resume.wav'),
    );
    if (!_isTeamMode || _isTurnActive) {
      _startPhaseTimers();
    }
    _announce(
      AppStrings.of(context).text('تم استئناف اللعبة.'),
      priority: AnnouncePriority.critical,
    );
  }

  void _handleGameStopped() {
    _cancelAllRoundTimers();
    unawaited(ref.read(audioFeedbackProvider).stopImportedGameLoop());
    setState(() {
      _status = 'waiting';
      _currentRound = 0;
      _readingSecondsLeft = 0;
      _remainingSeconds = 0;
      _configuredRounds = 10;
      _startingLives = 4;
      _isDeciderRound = false;
      _showLivesMeta = false;
      _teamMode = 'individual';
      _teams = const [];
      _activeDuelists = const [];
      _myTeamId = null;
      _isTurnActive = true;
      _lastAnnouncedStandbyRound = 0;
      _eliminatedPlayerIds.clear();
      _questionId = null;
      _questionPrompt = '';
      _options = const [];
      _selectedAnswerIndex = null;
      _revealedCorrectIndex = null;
      _isAnswerSubmitted = false;
      _announcedQuestionId = null;
      // **وأرصدة المباراة السابقة تُصفَّر.** كانت تبقى في الذاكرة بعد الإيقاف،
      // فيُعلن السحب الأعلى «نقاط البقاء» عن مباراة انتهت.
      _scores = const {};
      _streaks = const {};
    });
    _announce(
      AppStrings.of(context).text('تم إيقاف اللعبة.'),
      priority: AnnouncePriority.critical,
    );
  }

  void _handleMatchWon(Map<String, dynamic> event) {
    _cancelAllRoundTimers();
    unawaited(ref.read(audioFeedbackProvider).stopImportedGameLoop());
    setState(() {
      _status = 'finished';
      _readingSecondsLeft = 0;
    });
    final winnerId = event['winnerId'] as String?;
    final winnerName = event['winnerName'] as String? ?? '';
    final maxScore = event['maxScore'] as int? ?? 0;
    final isTeamMatch = event['teamMode'] == 'teams' || _isTeamMode;
    final winnerTeamId = event['winnerTeamId'] as String? ?? winnerId;
    final winnerTeamName =
        event['winnerTeamName'] as String? ?? winnerName;

    final strings = AppStrings.of(context);

    // **التعادل ليس خسارة.** كان الحكم `winnerId == currentUserId`، وفي
    // التعادل يُرسل الخادم `winnerId = null` فيصير `false` لكل اللاعبين بلا
    // استثناء — فيُعرض للجميع «حظ موفق في المرة القادمة» مع صوت الخسارة،
    // بينما نصّ الشاشة نفسه يقول «تعادل». فصارت الحالات ثلاثًا صريحة.
    final allEliminated = event['allEliminated'] == true;
    final isTie = !allEliminated && (winnerId == null || winnerId.isEmpty);
    final noWinnerText = strings.text(
      'انتهت المباراة دون فائز: نفدت نقاط بقاء الجميع.',
    );
    final effectiveMyTeamId =
        _myTeamId ?? _findMyTeamIdIn(_teams, widget.currentUserId);
    final isMe = !isTie &&
        (isTeamMatch
            ? (effectiveMyTeamId != null && winnerTeamId == effectiveMyTeamId)
            : winnerId == widget.currentUserId);

    unawaited(
      _showMatchResult(
        title: isTie
            ? strings.text('تعادل في النتيجة النهائية!')
            : strings.text(isMe ? 'مبروك الفوز' : 'حظ موفق في المرة القادمة'),
        detail: allEliminated
            ? noWinnerText
            : isTie
            ? null
            : isTeamMatch
            ? strings.text(
                'انتهت المباراة! الفريق الفائز هو {winner} برصيد {score} نقطة.',
                {'winner': winnerTeamName, 'score': maxScore},
              )
            : strings.text(
                'انتهت المباراة! الفائز هو {winner} برصيد {score} نقطة.',
                {'winner': winnerName, 'score': maxScore},
              ),
        won: isMe,
        tied: isTie,
      ),
    );
  }

  Future<void> _showMatchResult({
    required String title,
    required bool won,
    required bool tied,
    String? detail,
  }) async {
    if (!mounted) return;
    final strings = AppStrings.of(context);
    // **صوت النهاية يتبع النتيجة لا «هل فزت».** التعادل كان يُسمع بصوت
    // الخسارة لأنه لا يوجد إلا فوز أو خسارة في الشروط الثنائية.
    unawaited(
      ref
          .read(audioFeedbackProvider)
          .play(
            tied
                ? AppSound.gameStopped
                : (won ? AppSound.gameWin : AppSound.gameLoss),
          ),
    );
    // الإعلان بالنطق ضروري لمن أطفأ قارئ الشاشة: الشاشة وحدها لا تُقرأ له.
    _announce(
      detail == null ? title : '$title $detail',
      priority: AnnouncePriority.critical,
    );
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: detail == null ? null : Text(detail),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(strings.text('تم')),
          ),
        ],
      ),
    );
  }

  void _handleError(Map<String, dynamic> event) {
    final code = event['message'] as String? ?? '';
    // التعيين في `cog_error_messages.dart` وحده — كان مكرّرًا هنا وفي
    // `room_actions.dart`، فأي إضافة تحتاج نسخًا في موضعين.
    final text = cogErrorText(AppStrings.of(context), code);
    _announce(text, priority: AnnouncePriority.critical);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
    }
  }

  void _selectOption(int index) {
    if (_status != 'in_progress' ||
        _isAnswerSubmitted ||
        _revealedCorrectIndex != null) {
      return;
    }
    if (_remainingSeconds <= 0 || _questionId == null) return;
    if (_isCurrentSpectator ||
        _eliminatedPlayerIds.contains(widget.currentUserId)) {
      return;
    }

    setState(() {
      _selectedAnswerIndex = index;
      _isAnswerSubmitted = true;
    });

    unawaited(
      ref
          .read(audioFeedbackProvider)
          .playImportedGameEffect(
            '$_audioPrefix/answer_select.wav',
            relativeVolume: 0.8,
          ),
    );

    _client.submitAnswer(questionId: _questionId!, answerIndex: index);

    final selectedText = (index >= 0 && index < _options.length)
        ? _options[index]
        : '';
    _announce(
      AppStrings.of(context)
          .text('تم اختيار: {option}', {'option': selectedText}),
    );
  }

  void _handleGesture(String gesture) {
    if (_isCurrentSpectator) return;
    final strings = AppStrings.of(context);
    if (gesture == 'down') {
      if (_isTeamMode && !_isTurnActive) {
        _announce(
          strings.text('السؤال مخفي عنك في هذه الجولة؛ انتظر دورك.'),
          priority: AnnouncePriority.critical,
        );
        return;
      }
      if (_readingSecondsLeft > 0) {
        _announce(
          strings.text(
            'فترة قراءة السؤال؛ يبدأ المؤقت الفعلي ({seconds} ثانية) بعد {reading} ثوانٍ.',
            {'seconds': _remainingSeconds, 'reading': _readingSecondsLeft},
          ),
          priority: AnnouncePriority.critical,
        );
        return;
      }
      _announce(
        strings.text('الوقت المتبقي: {seconds} ثانية', {
          'seconds': _remainingSeconds,
        }),
        priority: AnnouncePriority.critical,
      );
    } else if (gesture == 'up') {
      if (_isTeamMode && _teams.length == 2) {
        final teamSummary = _teams
            .map((t) => '${t['name']}: ${t['score'] ?? 0}')
            .join(', ');
        final myTeam = _myTeam;
        final myLives = (myTeam?['score'] as num?)?.toInt() ?? 0;
        final myStreak = (myTeam?['streak'] as num?)?.toInt() ?? 0;
        final baseAnnouncement = strings.text('أرواح الفرق: {scores}', {
          'scores': teamSummary,
        });
        final streakHint =
            (!_isDeciderRound && myLives > 0 && myLives < _startingLives)
            ? '. ${strings.text('سلسلة العودة: {streak} / 4', {'streak': myStreak})}'
            : '';
        _announce(
          '$baseAnnouncement$streakHint',
          priority: AnnouncePriority.critical,
        );
        return;
      }
      if (_scores.isEmpty) {
        _announce(strings.text('النتائج الحالية:'));
        return;
      }
      final scoreTexts = _scores.entries
          .map((e) {
            return '${_resolvePlayerName(e.key)}: ${e.value}';
          })
          .join(', ');
      final myLives = _scores[widget.currentUserId] ?? 0;
      final myStreak = _streaks[widget.currentUserId] ?? 0;
      final baseAnnouncement = strings.text('نقاط البقاء: {scores}', {
        'scores': scoreTexts,
      });
      final streakHint = (!_isDeciderRound && myLives > 0 && myLives < _startingLives)
          ? '. ${strings.text('سلسلة العودة: {streak} / 4', {'streak': myStreak})}'
          : '';
      _announce(
        '$baseAnnouncement$streakHint',
        priority: AnnouncePriority.critical,
      );
    } else if (gesture == 'right') {
      _announce(
        _isDeciderRound
            ? strings.text('جولة الحسم {number}', {'number': _currentRound})
            : strings.text('الجولة {current} من {total}', {
                'current': _currentRound,
                'total': _configuredRounds,
              }),
        priority: AnnouncePriority.critical,
      );
    } else if (gesture == 'left') {
      if (_isTeamMode && !_isTurnActive) {
        _announce(
          strings.text('السؤال مخفي عنك في هذه الجولة؛ انتظر دورك.'),
          priority: AnnouncePriority.critical,
        );
        return;
      }
      final optionsText = _options
          .asMap()
          .entries
          .map((e) => '${e.key + 1}: ${e.value}')
          .join(', ');
      _announce(
        '${strings.text('إعادة قراءة السؤال:')} $_questionPrompt. $optionsText',
        priority: AnnouncePriority.critical,
      );
    }
  }

  bool get _isTeamMode => _teamMode == 'teams' && _teams.length == 2;

  Map<String, dynamic>? get _myTeam {
    if (!_isTeamMode) return null;
    for (final t in _teams) {
      if (_myTeamId != null && t['id'] == _myTeamId) return t;
      final members = t['memberIds'] as List? ?? const [];
      if (members.contains(widget.currentUserId)) return t;
    }
    return null;
  }

  Map<String, dynamic>? get _opponentTeam {
    if (!_isTeamMode) return null;
    final myId = _myTeam?['id'];
    for (final t in _teams) {
      if (t['id'] != myId) return t;
    }
    return null;
  }

  String? _findMyTeamIdIn(List<Map<String, dynamic>> teams, String uid) {
    for (final t in teams) {
      final members = t['memberIds'] as List? ?? const [];
      if (members.contains(uid)) return t['id'] as String?;
    }
    return null;
  }

  String _resolveTeamName(String teamId) {
    for (final t in _teams) {
      if (t['id'] == teamId) return (t['name'] as String?) ?? teamId;
    }
    return teamId;
  }

  String _opponentDuelistName(
    List<Map<String, dynamic>> duelists,
    AppStrings strings,
  ) {
    for (final d in duelists) {
      if (d['id'] != widget.currentUserId) {
        return (d['name'] as String?) ?? strings.text('الخصم');
      }
    }
    return strings.text('الخصم');
  }

  void _announceDuelStandby(
    List<Map<String, dynamic>> duelists,
    AppStrings strings,
  ) {
    if (duelists.length >= 2) {
      _announce(
        strings.text('المواجهة الآن: {first} ضد {second}. انتظر دورك.', {
          'first': duelists[0]['name'] ?? '',
          'second': duelists[1]['name'] ?? '',
        }),
        priority: AnnouncePriority.critical,
      );
    } else {
      _announce(
        strings.text('السؤال مخفي عنك في هذه الجولة؛ انتظر دورك.'),
        priority: AnnouncePriority.critical,
      );
    }
  }

  Widget _wrapWithCogShortcuts({required Widget child}) {
    final canAnswerByShortcut =
        _status == 'in_progress' &&
        !_isCurrentSpectator &&
        _isTurnActive &&
        _readingSecondsLeft <= 0 &&
        _remainingSeconds > 0 &&
        !_isAnswerSubmitted &&
        _revealedCorrectIndex == null;
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            _handleGesture('left'),
        const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
            _handleGesture('down'),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
            _handleGesture('up'),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            _handleGesture('right'),
        if (canAnswerByShortcut) ...{
          const SingleActivator(LogicalKeyboardKey.digit1): () =>
              _selectOption(0),
          const SingleActivator(LogicalKeyboardKey.numpad1): () =>
              _selectOption(0),
          if (_options.length > 1) ...{
            const SingleActivator(LogicalKeyboardKey.digit2): () =>
                _selectOption(1),
            const SingleActivator(LogicalKeyboardKey.numpad2): () =>
                _selectOption(1),
          },
          if (_options.length > 2) ...{
            const SingleActivator(LogicalKeyboardKey.digit3): () =>
                _selectOption(2),
            const SingleActivator(LogicalKeyboardKey.numpad3): () =>
                _selectOption(2),
          },
        },
      },
      child: Focus(
        key: ValueKey('cog_kbd_${_status}_$_questionId'),
        autofocus: true,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isCurrentSpectator || _status != 'in_progress') {
      return const SizedBox.shrink();
    }

    final strings = AppStrings.of(context);
    final theme = Theme.of(context);

    if (_questionPrompt.isEmpty) {
      if (_isTeamMode && !_isTurnActive) {
        final myTeam = _myTeam;
        final oppTeam = _opponentTeam;
        final myLives = (myTeam?['score'] as num?)?.toInt() ?? 0;
        final oppLives = (oppTeam?['score'] as num?)?.toInt() ?? 0;
        final myStreak = (myTeam?['streak'] as num?)?.toInt() ?? 0;
        final duelText = _activeDuelists.length >= 2
            ? strings.text('{first} ضد {second}', {
                'first': _activeDuelists[0]['name'] ?? '',
                'second': _activeDuelists[1]['name'] ?? '',
              })
            : strings.text('انتظر دورك');
        return _wrapWithCogShortcuts(
          child: CogGestureLayer(
          active: true,
          onGesture: _handleGesture,
          child: Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    strings.text('دور مواجهة أخرى — انتظر دورك'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    duelText,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text(
                          _isDeciderRound
                              ? strings.text('جولة الحسم {number}', {
                                  'number': _currentRound,
                                })
                              : strings.text('الجولة {current} من {total}', {
                                  'current': _currentRound,
                                  'total': _configuredRounds,
                                }),
                        ),
                      ),
                      Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text(
                          strings.text('أرواح فريقك: {lives} / {max}', {
                            'lives': myLives,
                            'max': _startingLives,
                          }),
                        ),
                      ),
                      if (oppTeam != null)
                        Chip(
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            strings.text('فريق الخصم: {lives} / {max}', {
                              'lives': oppLives,
                              'max': _startingLives,
                            }),
                          ),
                        ),
                      if (!_isDeciderRound &&
                          myLives > 0 &&
                          myLives < _startingLives)
                        Chip(
                          visualDensity: VisualDensity.compact,
                          label: Text(
                            strings.text('سلسلة العودة: {streak} / 4', {
                              'streak': myStreak,
                            }),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        );
      }
      return Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.5),
                ),
                const SizedBox(height: 12),
                Text(
                  strings.text('جاري تجهيز السؤال الأول...'),
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ),
      );
    }

    return _wrapWithCogShortcuts(
      child: CogGestureLayer(
      active: _questionPrompt.isNotEmpty,
      onGesture: _handleGesture,
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                label: '${strings.text('السؤال:')} $_questionPrompt',
                excludeSemantics: true,
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.text('السؤال:'),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        _questionPrompt,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              for (var i = 0; i < _options.length; i++) ...[
                _buildOptionButton(index: i, optionText: _options[i]),
                const SizedBox(height: 8),
              ],
              if (_showLivesMeta) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Chip(
                      visualDensity: VisualDensity.compact,
                      label: Text(
                        _isDeciderRound
                            ? strings.text('جولة الحسم {number}', {
                                'number': _currentRound,
                              })
                            : strings.text('الجولة {current} من {total}', {
                                'current': _currentRound,
                                'total': _configuredRounds,
                              }),
                      ),
                    ),
                    if (_readingSecondsLeft <= 0)
                      Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text(
                          strings.text('{sec} ثانية', {'sec': _remainingSeconds}),
                        ),
                      ),
                    if (!_isTeamMode && _scores.containsKey(widget.currentUserId))
                      Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text(
                          strings.text('الأرواح: {lives} / {max}', {
                            'lives': _scores[widget.currentUserId] ?? 0,
                            'max': _startingLives,
                          }),
                        ),
                      ),
                    if (_isTeamMode && _myTeam != null)
                      Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text(
                          strings.text('أرواح فريقك: {lives} / {max}', {
                            'lives': (_myTeam!['score'] as num?)?.toInt() ?? 0,
                            'max': _startingLives,
                          }),
                        ),
                      ),
                    if (_isTeamMode && _opponentTeam != null)
                      Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text(
                          strings.text('فريق الخصم: {lives} / {max}', {
                            'lives':
                                (_opponentTeam!['score'] as num?)?.toInt() ?? 0,
                            'max': _startingLives,
                          }),
                        ),
                      ),
                    if (!_isDeciderRound &&
                        (_isTeamMode
                            ? (((_myTeam?['score'] as num?)?.toInt() ??
                                      _startingLives) >
                                  0 &&
                              ((_myTeam?['score'] as num?)?.toInt() ??
                                      _startingLives) <
                                  _startingLives)
                            : ((_scores[widget.currentUserId] ?? _startingLives) >
                                  0 &&
                              (_scores[widget.currentUserId] ?? _startingLives) <
                                  _startingLives)))
                      Chip(
                        visualDensity: VisualDensity.compact,
                        label: Text(
                          strings.text('سلسلة العودة: {streak} / 4', {
                            'streak': _isTeamMode
                                ? ((_myTeam?['streak'] as num?)?.toInt() ?? 0)
                                : (_streaks[widget.currentUserId] ?? 0),
                          }),
                        ),
                      ),
                  ],
                ),
                if (_isDeciderRound) ...[
                  const SizedBox(height: 6),
                  Text(
                    strings.text(
                      'جولات الحسم — دون عودة أرواح حتى حسم الفائز',
                    ),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.error,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    ),
    );
  }

  Widget _buildOptionButton({required int index, required String optionText}) {
    final theme = Theme.of(context);
    final isSelected = _selectedAnswerIndex == index;
    final isRevealed = _revealedCorrectIndex != null;
    final isSelectedCorrect =
        isRevealed && isSelected && _revealedCorrectIndex == index;
    final isWrongSelected =
        isRevealed && isSelected && _revealedCorrectIndex != index;

    Color? backgroundColor;
    Color? foregroundColor;

    if (isRevealed && isSelected) {
      if (isSelectedCorrect) {
        backgroundColor = Colors.green.shade700;
        foregroundColor = Colors.white;
      } else if (isWrongSelected) {
        backgroundColor = Colors.red.shade700;
        foregroundColor = Colors.white;
      }
    } else if (isSelected) {
      backgroundColor = theme.colorScheme.primary;
      foregroundColor = theme.colorScheme.onPrimary;
    }

    final buttonLabel = '${index + 1}: $optionText';
    final stateLabel = isSelected
        ? AppStrings.of(context).text('تم اختياره')
        : '';
    final fullSemanticLabel = stateLabel.isNotEmpty
        ? '$buttonLabel، $stateLabel'
        : buttonLabel;

    final isDisabled =
        _isAnswerSubmitted ||
        isRevealed ||
        _remainingSeconds <= 0 ||
        _isCurrentSpectator ||
        _eliminatedPlayerIds.contains(widget.currentUserId);

    return Semantics(
      button: true,
      enabled: !isDisabled,
      selected: isSelected,
      label: fullSemanticLabel,
      // **و`onTap` على الوسم نفسه لا على الزرّ الداخلي.** فالوسم يستثني دلالات
      // الطفل (`excludeSemantics: true`)، ففعل النقر في `FilledButton` الداخلي
      // يُسقَط مع دلالاته ⇒ عقدة تُقرأ «زرّ» ولا تُضغط، ولا سبيل لقارئ الشاشة
      // أن يختار خيارًا. وهو العطل نفسه الذي ترفضه بوابة الجودة في
      // `buttonSemanticsProblems`، والشكل الصحيح موثَّق في قالب المولّد.
      onTap: isDisabled ? null : () => _selectOption(index),
      excludeSemantics: true,
      child: FilledButton.tonal(
        style: FilledButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          alignment: Alignment.centerLeft,
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: isSelected && !isRevealed
                ? BorderSide(color: theme.colorScheme.primary, width: 2)
                : BorderSide.none,
          ),
        ),
        onPressed: isDisabled ? null : () => _selectOption(index),
        child: Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: isSelected
                  ? (foregroundColor ?? Colors.white).withValues(alpha: 0.2)
                  : theme.colorScheme.surfaceContainerHighest,
              child: Text(
                '${index + 1}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: foregroundColor ?? theme.colorScheme.onSurface,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(optionText, style: const TextStyle(fontSize: 15)),
            ),
            if (isSelectedCorrect)
              const Icon(Icons.check_circle, color: Colors.white, size: 20)
            else if (isWrongSelected)
              const Icon(Icons.cancel, color: Colors.white, size: 20),
          ],
        ),
      ),
    );
  }

  String _resolvePlayerName(String userId) {
    if (userId == widget.currentUserId) {
      // **«أنت» لا «لاعب نشط».** كان اللاعب يسمع نفسه في قائمة النقاط باسم
      // «لاعب نشط» — وهو وصف لا يُعرّفه ولا يميّزه عن غيره.
      return AppStrings.of(context).text('أنت');
    }
    for (final member in widget.room.members) {
      if (member.userId == userId) return member.displayName;
    }
    for (final bot in _client.botParticipants) {
      if (bot['id'] == userId) return bot['displayName'] as String? ?? 'Bot';
    }
    return userId;
  }
}

class CogGestureLayer extends StatefulWidget {
  const CogGestureLayer({
    required this.active,
    required this.onGesture,
    required this.child,
    super.key,
  });

  final bool active;
  final ValueChanged<String> onGesture;
  final Widget child;

  @override
  State<CogGestureLayer> createState() => _CogGestureLayerState();
}

class _CogGestureLayerState extends State<CogGestureLayer> {
  static const _minimumSingleFingerDistance = 18.0;
  static const _minimumTwoFingerDistance = 12.0;
  final _starts = <int, Offset>{};
  final _ends = <int, Offset>{};
  final _releasedPointers = <int>{};
  var _maximumPointerCount = 0;

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: widget.active ? _onDown : null,
    onPointerMove: widget.active ? _onMove : null,
    onPointerUp: widget.active ? _onUp : null,
    onPointerCancel: widget.active ? _onCancel : null,
    child: widget.child,
  );

  void _onDown(PointerDownEvent event) {
    if (_releasedPointers.isNotEmpty) _clear();
    _starts[event.pointer] = event.localPosition;
    _ends[event.pointer] = event.localPosition;
    _maximumPointerCount = _starts.length > _maximumPointerCount
        ? _starts.length
        : _maximumPointerCount;
  }

  void _onMove(PointerMoveEvent event) {
    if (_starts.containsKey(event.pointer)) {
      _ends[event.pointer] = event.localPosition;
    }
  }

  void _onUp(PointerUpEvent event) {
    if (!_starts.containsKey(event.pointer)) return;
    _ends[event.pointer] = event.localPosition;
    _releasedPointers.add(event.pointer);
    if (_releasedPointers.length < _starts.length) return;
    final starts = Map<int, Offset>.from(_starts);
    final ends = Map<int, Offset>.from(_ends);
    final pointerCount = _maximumPointerCount;
    _clear();
    if (pointerCount < 1 || pointerCount > 2 || starts.isEmpty) {
      return;
    }
    final deltas = starts.keys
        .map(
          (pointer) => (ends[pointer] ?? starts[pointer]!) - starts[pointer]!,
        )
        .toList(growable: false);
    final minimumDistance = pointerCount == 2
        ? _minimumTwoFingerDistance
        : _minimumSingleFingerDistance;
    final moved = deltas
        .where((delta) => delta.distance >= minimumDistance)
        .toList(growable: false);
    if (moved.isEmpty) return;

    final horizontal = moved
        .where((delta) => delta.dx.abs() > delta.dy.abs() * 1.05)
        .toList(growable: false);
    final vertical = moved
        .where((delta) => delta.dy.abs() >= delta.dx.abs() * 0.95)
        .toList(growable: false);
    final strongest = moved.reduce(
      (current, candidate) =>
          candidate.distance > current.distance ? candidate : current,
    );
    String gesture;
    if (horizontal.isNotEmpty) {
      final dx = horizontal.fold<double>(0, (sum, delta) => sum + delta.dx);
      gesture = (dx == 0 ? strongest.dx : dx) > 0 ? 'right' : 'left';
    } else if (vertical.isNotEmpty) {
      final dy = vertical.fold<double>(0, (sum, delta) => sum + delta.dy);
      gesture = (dy == 0 ? strongest.dy : dy) < 0 ? 'up' : 'down';
    } else {
      gesture = strongest.dy < 0 ? 'up' : 'down';
    }
    widget.onGesture(gesture);
  }

  void _onCancel(PointerCancelEvent event) => _clear();

  void _clear() {
    _starts.clear();
    _ends.clear();
    _releasedPointers.clear();
    _maximumPointerCount = 0;
  }
}
