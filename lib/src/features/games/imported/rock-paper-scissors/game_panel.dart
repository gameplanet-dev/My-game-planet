import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gameplanet/src/core/accessibility/accessibility.dart';
import 'package:gameplanet/src/core/audio/audio_feedback_service.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/core/theme/gameplanet_semantics.dart';
import 'package:gameplanet/src/core/theme/gameplanet_tokens.dart';
import 'package:gameplanet/src/features/games/presentation/rps_gesture_layer.dart';
import 'package:gameplanet/src/shared/models/room.dart';

import 'game_live_client.dart';

/// لوحة لعبة حجر ورقة مقص للمكفوفين داخل تفاصيل الغرفة المشتركة.
class GamePanel extends ConsumerStatefulWidget {
  const GamePanel({
    required this.room,
    required this.currentUserId,
    this.client,
    this.autoConnect = true,
    super.key,
  });

  final Room room;
  final String currentUserId;
  final GameLiveClient? client;
  final bool autoConnect;

  @override
  ConsumerState<GamePanel> createState() => _GamePanelState();
}

class _GamePanelState extends ConsumerState<GamePanel> {
  late final GameLiveClient _client;
  StreamSubscription<Map<String, dynamic>>? _subscription;

  /// نصّ الحالة المعروض. يبدأ فارغاً ويُملأ في `didChangeDependencies`:
  /// `AppStrings.of` يقرأ وراثة `Localizations`، وهي غير متاحة في
  /// `initState` — والوصول إليها هناك يرمي ادّعاءً في وضع التصحيح.
  String _status = '';
  String _gameStatus = 'waiting'; // waiting, in_progress, paused, finished
  String _roundState = 'idle'; // idle, choosing, clashing
  int _targetScore = 5;
  int _currentRound = 0;
  int _remainingSeconds = 10;
  String? _myChoice;
  bool _hasOpponentChosen = false;
  bool _isSpectator = false;
  /// آخر مرحلة أجواء طُبّقت للمتفرج، ومؤقت التكتكة المحلي.
  String? _spectatorPhase;
  Timer? _spectatorTicker;
  List<String> _disconnectedIds = const <String>[];
  String? _winnerId;
  String _announcementText = '';
  Map<String, int> _scores = {};
  List<Map<String, dynamic>> _players = [];
  Map<String, dynamic>? _lastRoundOutcome;

  // ── وضع الفرق 2v2 ────────────────────────────────────────────────────────
  String _teamMode = 'individual';
  List<Map<String, dynamic>> _teams = [];
  List<Map<String, dynamic>> _duels = [];
  String? _myTeamId;
  String? _myOpponentName;
  int _announcedRound = 0;

  bool get _isTeamMode => _teamMode == 'teams';

  static const String _audioPrefix = 'assets/audio/games/rock-paper-scissors';

  late final AudioFeedbackService _audio;

  @override
  void initState() {
    super.initState();
    _audio = ref.read(audioFeedbackProvider);
    _client = widget.client ?? GameLiveClient.getForRoom(widget.room);
    _subscription = _client.events.listen(_handleServerEvent);
    if (widget.autoConnect) {
      unawaited(_client.connect());
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_status.isEmpty) {
      _status = AppStrings.of(context).text('في انتظار بدء المباراة...');
    }
  }

  @override
  void dispose() {
    _spectatorTicker?.cancel();
    _stopTensionLoop();
    unawaited(_audio.stopImportedGameEffects());
    _subscription?.cancel();
    super.dispose();
  }

  void _startTensionLoop() {
    unawaited(_audio.startImportedGameLoop(
      '$_audioPrefix/rps_turn_tension.mp3',
      relativeVolume: 0.21,
    ));
  }

  void _stopTensionLoop() {
    unawaited(_audio.stopImportedGameLoop());
  }

  void _applyBotDepartureState(
    Map<String, dynamic> event, {
    required String finishedMessage,
  }) {
    final rawId =
        event['botId'] ??
        (event['bot'] is Map ? (event['bot'] as Map)['id'] : null);
    setState(() {
      _players = GameLiveClient.removeBotFromPlayers(
        _players,
        rawId?.toString(),
      );
      if (_gameStatus == 'finished') {
        _gameStatus = 'waiting';
        _winnerId = null;
        _currentRound = 0;
        _myChoice = null;
        _hasOpponentChosen = false;
        _lastRoundOutcome = null;
        _scores = {
          for (final p in _players) (p['id'] ?? '').toString(): 0,
        };
        _status = finishedMessage;
        _announcementText = finishedMessage;
      } else {
        _updateStatusText();
      }
    });
  }

  void _handleServerEvent(Map<String, dynamic> event) {
    if (!mounted) return;
    final type = event['type'] as String?;

    // **المتفرج يسمع الأجواء فقط.** الخادم لا يرسل له محتوى المباراة، وهذا
    // حارس ثانٍ في العميل: كل حدث غير اللقطة وإشارة الأجواء والأخطاء يُتجاهل،
    // فلا نطق ولا أصوات نتائج ولا إعلانات، والشاشة تبقى فارغة.
    if (_isSpectator &&
        type != 'snapshot' &&
        type != 'spectator_ambience') {
      return;
    }

    switch (type) {
      case 'spectator_ambience': {
        _applySpectatorAmbience(
          event['phase'] as String? ?? '',
          (event['remainingSeconds'] as num?)?.toInt() ?? 0,
        );
        break;
      }

      case 'player_disconnected': {
        final id = event['playerId'] as String? ?? '';
        final name = (event['playerName'] as String?)?.trim().isNotEmpty == true
            ? event['playerName'] as String
            : _playerNameById(id);
        final seconds = (event['graceSeconds'] as num?)?.toInt() ?? 25;
        _stopTensionLoop();
        setState(() {
          _disconnectedIds = [..._disconnectedIds, id];
          _status = AppStrings.of(context).text(
            'انقطع اتصال {name}. ننتظر عودته {seconds} ثانية.',
            {'name': name, 'seconds': '$seconds'},
          );
          _announcementText = _status;
        });
        Accessibility.announce(context, _announcementText);
        break;
      }

      case 'player_reconnected': {
        final id = event['playerId'] as String? ?? '';
        final name = (event['playerName'] as String?)?.trim().isNotEmpty == true
            ? event['playerName'] as String
            : _playerNameById(id);
        setState(() {
          _disconnectedIds = _disconnectedIds.where((e) => e != id).toList();
          if (_disconnectedIds.isEmpty && _roundState == 'choosing' &&
              event['paused'] != true && event['stillWaiting'] != true) {
            _startTensionLoop();
          }
          _status = AppStrings.of(context).text(
            'عاد {name} إلى المباراة. تستأنف الجولة.',
            {'name': name},
          );
          _announcementText = _status;
        });
        Accessibility.announce(context, _announcementText);
        break;
      }

      case 'snapshot': {
        final state = event['state'] as Map<String, dynamic>?;
        if (state != null) {
          final rawDisconnected = state['disconnectedPlayerIds'] as List<dynamic>?;
          _disconnectedIds = rawDisconnected == null
              ? const <String>[]
              : rawDisconnected.map((e) => e.toString()).toList();
          final ambience = state['ambience'] as Map<String, dynamic>?;
          if (ambience != null && (state['isSpectator'] as bool? ?? false)) {
            // إعادة الاتصال وسط مباراة: يستأنف الصوت المحيط بلا إعلان.
            final phase = ambience['phase'] as String? ?? '';
            if (phase != _spectatorPhase || phase == 'round_started') {
              _applySpectatorAmbience(
                phase,
                (ambience['remainingSeconds'] as num?)?.toInt() ?? 0,
                quiet: true,
              );
            }
          } else if (state['isSpectator'] as bool? ?? false) {
            if (_spectatorPhase != null) {
              _applySpectatorAmbience('stopped', 0, quiet: true);
            }
          }
          setState(() {
            _gameStatus = state['paused'] == true
                ? 'paused'
                : state['status'] as String? ?? 'waiting';
            _targetScore = state['targetScore'] as int? ?? 5;
            _currentRound = state['currentRound'] as int? ?? 0;
            _roundState = state['roundState'] as String? ?? 'idle';
            _remainingSeconds = state['remainingSeconds'] as int? ?? 10;
            _isSpectator = state['isSpectator'] as bool? ?? false;
            _myChoice = state['myChoice'] as String?;
            _hasOpponentChosen = state['hasOpponentChosen'] as bool? ?? false;
            _winnerId = state['winnerId'] as String?;
            _lastRoundOutcome = state['lastRoundOutcome'] as Map<String, dynamic>?;

            // ── وضع الفرق ──
            _teamMode = state['teamMode'] as String? ?? 'individual';
            final rawTeams = state['teams'] as List<dynamic>?;
            _teams = rawTeams != null
                ? rawTeams.map((t) => Map<String, dynamic>.from(t as Map)).toList()
                : [];
            final rawDuels = state['duels'] as List<dynamic>?;
            _duels = rawDuels != null
                ? rawDuels.map((d) => Map<String, dynamic>.from(d as Map)).toList()
                : [];
            _myTeamId = state['myTeamId'] as String?;
            _myOpponentName = state['myOpponentName'] as String?;

            final rawPlayers = state['players'] as List<dynamic>?;
            if (rawPlayers != null) {
              _players = rawPlayers.map((p) => Map<String, dynamic>.from(p as Map)).toList();
              _scores = {
                for (final p in _players)
                  (p['id'] ?? '').toString(): (p['score'] as num?)?.toInt() ?? 0,
              };
            }
            _updateStatusText();
          });
        }
        break;
      }

      case 'bot_added': {
        final bot = event['bot'] as Map<String, dynamic>?;
        if (bot != null) {
          setState(() {
            _players = [
              ..._players.where((p) => p['id'] != bot['id']),
              bot,
            ];
            _updateStatusText();
          });
        }
        break;
      }

      case 'bot_removed': {
        _applyBotDepartureState(
          event,
          finishedMessage: AppStrings.of(context).text('تم طرد البوت من الغرفة.'),
        );
        break;
      }

      case 'bot_room_banned': {
        _applyBotDepartureState(
          event,
          finishedMessage: AppStrings.of(context).text('تم حظر البوت من هذه الغرفة.'),
        );
        break;
      }

      case 'game_started': {
        if (_isResultDialogShowing && mounted && Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
        unawaited(ref.read(audioFeedbackProvider).play(AppSound.gameStarted));
        _startTensionLoop();
        final rawTarget = event['targetScore'] as int?;
        if (rawTarget != null) {
          _targetScore = rawTarget;
        }
        final rawPlayers = event['players'] as List<dynamic>?;
        if (rawPlayers != null) {
          _players = rawPlayers.map((p) => Map<String, dynamic>.from(p as Map)).toList();
        }
        final rawTeams = event['teams'] as List<dynamic>?;
        if (rawTeams != null) {
          _teams = rawTeams.map((t) => Map<String, dynamic>.from(t as Map)).toList();
        }
        final rawDuels = event['duels'] as List<dynamic>?;
        if (rawDuels != null) {
          _duels = rawDuels.map((d) => Map<String, dynamic>.from(d as Map)).toList();
        }
        _teamMode = event['teamMode'] as String? ?? 'individual';
        setState(() {
          _gameStatus = 'in_progress';
          _currentRound = 1;
          _roundState = 'choosing';
          _remainingSeconds = 10;
          _myChoice = null;
          _hasOpponentChosen = false;
          _winnerId = null;
          _announcedRound = 0;
          _lastRoundOutcome = null;
          _scores = {
            for (final p in _players) (p['id'] ?? '').toString(): 0,
          };
          _status = AppStrings.of(context).text(
            _isTeamMode
                ? 'بدأت مباراة الفرق 2 ضد 2!'
                : 'بدأت المباراة! اختر حركتك خلال 10 ثوانٍ',
          );
          _announcementText = AppStrings.of(context).text(
            _isTeamMode
                ? 'بدأت مباراة الفرق 2 ضد 2، الهدف {score} نقاط'
                : 'بدأت المباراة، الهدف {score} نقاط',
            {'score': '$_targetScore'},
          );
        });
        Accessibility.announce(context, _announcementText);
        break;
      }

      case 'turn_timer': {
        final rem = event['remainingSeconds'] as int? ?? 0;
        final round = event['round'] as int? ?? _currentRound;
        if (_gameStatus == 'in_progress' && _roundState == 'choosing') {
          _startTensionLoop();
        }
        setState(() {
          _remainingSeconds = rem;
          _currentRound = round;
          _roundState = 'choosing';
          _updateStatusText();
        });
        if (rem <= 3 && rem > 0) {
          unawaited(ref.read(audioFeedbackProvider).playImportedGameEffect(
            '$_audioPrefix/rps_timer_tick.mp3',
            relativeVolume: 0.42,
          ));
        }
        // بداية جولة فريق: إعلان خصمك المباشر مرة واحدة لكل جولة.
        if (_isTeamMode && round != _announcedRound && !_isSpectator) {
          _announcedRound = round;
          final opp = _myOpponentName ?? AppStrings.of(context).text('المنافس');
          final msg = AppStrings.of(context).text(
            'الجولة {round} — مبارزتك ضد {opponent}.',
            {'round': '$round', 'opponent': opp},
          );
          Accessibility.announce(context, msg);
        }
        break;
      }

      case 'choice_made': {
        final playerId = event['playerId'] as String?;
        if (playerId == widget.currentUserId) {
          setState(() {
            _updateStatusText();
          });
        } else {
          setState(() {
            _hasOpponentChosen = true;
            _updateStatusText();
          });
        }
        break;
      }

      case 'clash_revealed': {
        _handleClashRevealed(event);
        break;
      }

      case 'game_paused': {
        _stopTensionLoop();
        unawaited(ref.read(audioFeedbackProvider).stopImportedGameEffects());
        unawaited(ref.read(audioFeedbackProvider).play(AppSound.gameStopped));
        setState(() {
          _gameStatus = 'paused';
          _status = AppStrings.of(context).text('تم إيقاف اللعبة مؤقتاً');
          _announcementText = AppStrings.of(context)
              .text('تم إيقاف اللعبة مؤقتاً من قبل المالك');
        });
        Accessibility.announce(context, _announcementText);
        break;
      }

      case 'game_resumed': {
        unawaited(ref.read(audioFeedbackProvider).play(AppSound.gameStarted));
        if (_roundState == 'choosing') {
          _startTensionLoop();
        }
        setState(() {
          _gameStatus = 'in_progress';
          _status = AppStrings.of(context).text('تم استئناف اللعبة! اختر حركتك');
          _announcementText = AppStrings.of(context).text('تم استئناف اللعبة');
        });
        Accessibility.announce(context, _announcementText);
        break;
      }

      case 'match_finished': {
        _stopTensionLoop();
        if (_isTeamMode || event['teamMode'] == 'teams') {
          unawaited(_handleTeamMatchFinished(event));
          break;
        }
        final winId = event['winnerId'] as String?;
        final isMe = winId == widget.currentUserId;
        if (_isSpectator) {
          // المتفرج ليس طرفاً: «انتهت المباراة بفوز المنافس» كذب عليه دائماً،
          // لأنه يسمعه حتى لو فاز اللاعب الذي يشجّعه. نُعلن الاسم والنتيجة.
          final winnerName = _playerNameById(winId);
          final message = AppStrings.of(context).text(
            'فاز {name} بالمباراة. النتيجة {score}.',
            {'name': winnerName, 'score': _sidesScoreLine()},
          );
          setState(() {
            _gameStatus = 'finished';
            _winnerId = winId;
            _status = message;
            _announcementText = message;
          });
          Accessibility.announce(context, message);
          unawaited(_playSpectatorResult(winId));
        } else {
          setState(() {
            _gameStatus = 'finished';
            _winnerId = winId;
            _status = AppStrings.of(context).text(
              isMe ? 'مبروك! فزت بالمباراة!' : 'انتهت المباراة! حظ أوفر في المرة القادمة',
            );
            _announcementText = AppStrings.of(context).text(
              isMe ? 'مبروك، أنت فائز بالمباراة!' : 'انتهت المباراة بفوز المنافس',
            );
          });
          unawaited(_showRpsResult(winId));
        }
        break;
      }

      case 'golden_round': {
        setState(() {
          _status = AppStrings.of(context).text('جولة ذهبية! أول فريق يحرز نقطة يفوز');
          _announcementText = AppStrings.of(context)
              .text('جولة ذهبية! أول فريق يحرز نقطة يفوز بالمباراة فوراً');
        });
        Accessibility.announce(context, _announcementText);
        break;
      }

      case 'golden_round_replay': {
        setState(() {
          _status = AppStrings.of(context).text('جولة ذهبية متعادلة — تُعاد الجولة');
          _announcementText = AppStrings.of(context)
              .text('جولة ذهبية متعادلة، تُعاد جولة ذهبية أخرى');
        });
        Accessibility.announce(context, _announcementText);
        break;
      }

      case 'round_replayed': {
        setState(() {
          _roundState = 'choosing';
          _status = AppStrings.of(context).text('انتهى وقت الجميع — الجولة تُعاد');
          _announcementText =
              AppStrings.of(context).text('انتهى وقت الجميع، الجولة تُعاد');
        });
        Accessibility.announce(context, _announcementText);
        break;
      }

      case 'game_stopped': {
        _stopTensionLoop();
        unawaited(ref.read(audioFeedbackProvider).stopImportedGameEffects());
        final stopId = event['playerId'] as String? ?? '';
        final stopName = _playerNameById(stopId);
        final stopStrings = AppStrings.of(context);
        final stopMessage = switch (event['reason'] as String?) {
          'player_disconnected' => stopStrings.text(
              'انتهت المباراة لأن {name} لم يعد.', {'name': stopName}),
          'player_removed' => stopStrings.text(
              'أُوقفت المباراة لأن {name} غادر الغرفة.', {'name': stopName}),
          'player_became_spectator' => stopStrings.text(
              'أُوقفت المباراة لأن {name} أصبح متفرجاً.', {'name': stopName}),
          'bot_removed' => stopStrings.text('أُوقفت المباراة لأن البوت أُزيل.'),
          'inactivity' => stopStrings.text(
              'أُوقفت المباراة لأن أحداً لم يلعب ثلاث جولات متتالية.'),
          'owner_stopped' => stopStrings.text('أوقف المالك المباراة.'),
          _ => stopStrings.text('تم إنهاء المباراة'),
        };
        _disconnectedIds = const <String>[];
        if (_gameStatus != 'finished') {
          setState(() {
            _gameStatus = 'finished';
            _status = stopMessage;
            _announcementText = stopMessage;
          });
          Accessibility.announce(context, stopMessage);
        }
        break;
      }

      case 'player_replaced': {
        final incName =
            event['incomingPlayerName'] as String? ??
            AppStrings.of(context).text('لاعب بديل');
        setState(() {
          _announcementText = AppStrings.of(context).text(
            'تم استبدال لاعب، انضم {name}',
            {'name': incName},
          );
        });
        break;
      }

      case 'error': {
        final err = event['message'] as String? ?? '';
        final arabicMsg = switch (err) {
          'only_owner_can_start' => AppStrings.of(context).text('فقط مالك الغرفة يمكنه بدء المباراة.'),
          'cannot_start_with_less_than_two_players' => AppStrings.of(context).text('في انتظار اللاعب الثاني أو إضافة بوت لبدء اللعبة.'),
          'game_not_active' => AppStrings.of(context).text('اللعبة ليست نشطة حالياً.'),
          'not_a_player' => AppStrings.of(context).text('أنت في وضع المتفرج.'),
          'only_owner_can_remove_bot' => AppStrings.of(context).text('فقط المالك يمكنه طرد البوت.'),
          'server_error' => AppStrings.of(context).text('تعذر تنفيذ الطلب على الخادم. أعد المحاولة بعد لحظات.'),
          'waiting_for_reconnect' => AppStrings.of(context).text('ننتظر عودة لاعب منقطع، لا يمكنك الاختيار الآن.'),
          'invalid_players' => AppStrings.of(context).text('قائمة اللاعبين غير صالحة.'),
          'invalid_new_owner' => AppStrings.of(context).text('لا يمكن نقل الملكية إلى هذا العضو.'),
          'incoming_player_not_in_room' => AppStrings.of(context).text('هذا اللاعب ليس في الغرفة.'),
          _ => err,
        };
        if (err == 'server_error') {
          // طلب لقطة جديدة: بعد خطأ غير متوقع قد تكون حالتنا المحلية متأخرة
          // عن الخادم، وطلب join يضمن عودة الواجهة إلى الحالة السلطوية.
          _client.join();
        }
        Accessibility.announce(context, arabicMsg);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(arabicMsg)),
          );
        }
        break;
      }
    }
  }

  /// المتفرج يسمع أجواء المباراة فقط: موسيقى التوتر وأصوات المراحل وتكتكة
  /// الثواني الأخيرة. بلا نطق ولا حركات ولا نتائج ولا نقاط، والشاشة فارغة.
  /// الخادم يرسل `spectator_ambience` خالياً من أي محتوى (مرحلة وتوقيت فقط).
  void _applySpectatorAmbience(String phase, int remaining, {bool quiet = false}) {
    _spectatorPhase = phase;
    _spectatorTicker?.cancel();
    _spectatorTicker = null;
    final audio = ref.read(audioFeedbackProvider);
    void startTicker() {
      if (remaining <= 0) return;
      final deadline = DateTime.now().add(Duration(seconds: remaining));
      _spectatorTicker = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }
        final left =
            (deadline.difference(DateTime.now()).inMilliseconds / 1000).ceil();
        if (left <= 0) {
          timer.cancel();
        } else if (left <= 3) {
          unawaited(audio.playImportedGameEffect(
            '$_audioPrefix/rps_timer_tick.mp3',
            relativeVolume: 0.42,
          ));
        }
      });
    }

    switch (phase) {
      case 'game_started':
        if (!quiet) unawaited(audio.play(AppSound.gameStarted));
      case 'round_started':
        _startTensionLoop();
        startTicker();
      case 'round_ended':
        _stopTensionLoop();
        if (!quiet) {
          unawaited(audio.playImportedGameEffect('$_audioPrefix/rps_timer_tick.mp3'));
        }
      case 'paused':
        _stopTensionLoop();
        if (!quiet) unawaited(audio.play(AppSound.gameStopped));
      case 'resumed':
        if (!quiet) unawaited(audio.play(AppSound.gameStarted));
        if (remaining > 0) _startTensionLoop();
        startTicker();
      case 'match_finished':
      case 'stopped':
        _stopTensionLoop();
        unawaited(audio.stopImportedGameEffects());
    }
  }

  void _handleClashRevealed(Map<String, dynamic> event) {
    _stopTensionLoop();
    if (_isTeamMode || event['teamMode'] == 'teams') {
      _handleTeamClashRevealed(event);
      return;
    }
    final clashType = event['clashType'] as String? ?? '';
    final roundWinnerId = event['winnerId'] as String?;
    final rawScores = event['scores'] as Map<String, dynamic>?;
    final isTimeout = event['reason'] == 'timeout';
    final timedOutPlayerId = event['timedOutPlayerId'] as String?;

    if (rawScores != null) {
      _scores = {
        for (final entry in rawScores.entries)
          entry.key: entry.value as int? ?? 0,
      };
    }

    setState(() {
      _roundState = 'clashing';
      _lastRoundOutcome = event;
    });

    // انتهاء وقت لاعب: لا نُنطق حركة لم تُلعب أصلاً؛ نُعلن بوضوح أن وقته انتهى
    // وأن النقطة ذهبت للخصم، ثم نكمل تسلسل نتيجة الجولة المعتاد.
    if (isTimeout) {
      final iTimedOut = timedOutPlayerId == widget.currentUserId;
      final String message;
      if (_isSpectator) {
        // الغائبون لهم صيغة الأسماء وحدها: «انتهى وقت {اسم}».
        final timedOutName = _playerNameById(timedOutPlayerId);
        message = AppStrings.of(context).text(
          'انتهى وقت {name}، والنقطة ذهبت إلى خصمه.',
          {'name': timedOutName},
        );
      } else {
        message = iTimedOut
            ? AppStrings.of(context)
                .text('انتهى وقتك! لم تختر في الوقت المحدد، والنقطة ذهبت إلى المنافس.')
            : AppStrings.of(context)
                .text('انتهى وقت المنافس! النقطة لك.');
      }
      setState(() => _announcementText = message);
      Accessibility.announce(context, message);
      _clashSequenceFuture = _playClashSequence(clashType, roundWinnerId);
      unawaited(_clashSequenceFuture!);
      return;
    }

    // نحتفظ بالتسلسل في حقل ليتمكن `match_finished` من انتظاره: عند حسم
    // النقطة الأخيرة تصل الرسالتان معاً، وبدون هذا الانتظار تظهر نافذة
    // الفوز/الخسارة قبل أن يُسمع اللاعب نتيجة البطاقات.
    _clashSequenceFuture = _playClashSequence(clashType, roundWinnerId);
    unawaited(_clashSequenceFuture!);
  }

  /// نتيجة جولة فريق: إعلان شخصي (مبارزتك) + إعلان الفريق + التزامن والسلسلة.
  void _handleTeamClashRevealed(Map<String, dynamic> event) {
    final rawTeams = event['teams'] as List<dynamic>?;
    final rawDuels = event['duels'] as List<dynamic>?;
    final syncTeams = (event['syncTeams'] as List<dynamic>? ?? const [])
        .map((e) => e.toString())
        .toList();
    final streaks = event['streaks'] as Map<String, dynamic>? ?? const {};

    setState(() {
      _roundState = 'clashing';
      _lastRoundOutcome = event;
      if (rawTeams != null) {
        _teams = rawTeams.map((t) => Map<String, dynamic>.from(t as Map)).toList();
      }
      if (rawDuels != null) {
        _duels = rawDuels.map((d) => Map<String, dynamic>.from(d as Map)).toList();
      }
    });

    final myDuel = _duels.where((d) =>
        d['playerOneId'] == widget.currentUserId ||
        d['playerTwoId'] == widget.currentUserId).firstOrNull;

    String personalMsg = '';
    String sound = '';
    if (!_isSpectator && myDuel != null) {
      if (myDuel['timedOutPlayerId'] == widget.currentUserId) {
        personalMsg = AppStrings.of(context).text('انتهى وقتك، النقطة لخصمك.');
        sound = '$_audioPrefix/rps_round_loss.mp3';
      } else if (myDuel['winnerId'] == widget.currentUserId) {
        personalMsg = AppStrings.of(context).text('فزت بمبارزتك، نقطة لفريقك.');
        sound = '$_audioPrefix/rps_round_win.mp3';
      } else if (myDuel['winnerId'] == null) {
        personalMsg = AppStrings.of(context).text('تعادل، لا نقاط.');
        sound = '$_audioPrefix/rps_draw.mp3';
      } else {
        personalMsg = AppStrings.of(context).text('خسرت مبارزتك.');
        sound = '$_audioPrefix/rps_round_loss.mp3';
      }
    }

    final teamLine = _teamScoreLine();
    final myTeamSynced = syncTeams.contains(_myTeamId);
    final myStreak = streaks[_myTeamId] is num
        ? (streaks[_myTeamId] as num).toInt()
        : 0;

    final parts = <String>[
      if (personalMsg.isNotEmpty) personalMsg,
      teamLine,
      if (myTeamSynced) AppStrings.of(context).text('تزامن!'),
      if (myStreak >= 3) AppStrings.of(context).text('سلسلة انتصارات!'),
    ];
    final message = parts.join(' ');

    setState(() {
      _status = teamLine;
      _announcementText = message;
    });

    _clashSequenceFuture = _playTeamClashSequence(sound, message);
    unawaited(_clashSequenceFuture!);
  }

  /// **تسلسل نتيجة جولة الفريق — بالعدّ التنازلي نفسه الذي في المبارزة.**
  ///
  /// **العطل المقيس:** وضع الفريق كان يقفز إلى صوت النتيجة مباشرةً، بلا
  /// «حجر… ورقة… مقص» قبل الكشف. فالمتفرج يسمع «فزت بمبارزتك» قبل أن يسمع
  /// الحركتين اللتين أنتجت الفوز — والعدّ التنازلي موجود في `_playClashSequence`
  /// ويعمل في المبارزة. أي أن **اللعبة الواحدة كانت تُسمَع بصوتين مختلفين**
  /// بحسب وضع الطاولة، والفرق ليس تفضيلاً بل نقص مسار.
  ///
  /// **والعدّ التنازلي هنا لا في الشاشة:** لأن الصوت والانتظار والإعلان تسلسل
  /// واحد، ولو وُزّع على موضعين لأمكن أن يُعلن النتيجة قبل انتهاء العدّ.
  Future<void> _playTeamClashSequence(String sound, String message) async {
    final audio = ref.read(audioFeedbackProvider);
    final languageCode =
        Localizations.maybeLocaleOf(context)?.languageCode ?? 'ar';
    final countdownAsset = switch (languageCode) {
      'en' => '$_audioPrefix/rps_countdown_en.mp3',
      'fr' => '$_audioPrefix/rps_countdown_fr.mp3',
      'es' => '$_audioPrefix/rps_countdown_es.mp3',
      _ => '$_audioPrefix/rps_countdown_ar.mp3',
    };
    await audio.playImportedGameEffect(countdownAsset);
    await Future<void>.delayed(const Duration(milliseconds: 2600));
    if (!mounted) return;
    if (sound.isNotEmpty) {
      await audio.playImportedGameEffect(sound);
    }
    if (!mounted) return;
    Accessibility.announce(context, message);
  }

  /// نهاية مباراة فريق: إعلان الفريق الفائز وملخص قصير.
  ///
  /// **و`async` لأنها تنتظر تسلسل كشف البطاقات.** الخادم يرسل `clash_revealed`
  /// و`match_finished` في التبويب نفسه عند حسم النقطة الأخيرة. فبلا انتظار
  /// يُعلَن «فاز فريقك» **قبل** أن يسمع اللاعب عدّ الحركات وصوت المواجهة —
  /// والنتيجة تُسمع بلا سببها. وهو العطل نفسه الذي أُصلح في المبارزة عبر
  /// `_clashSequenceFuture`، ولم يُصلَح هنا لأن هذا المسار لا يمرّ بها.
  Future<void> _handleTeamMatchFinished(Map<String, dynamic> event) async {
    final winnerTeamId = event['winnerTeamId'] as String?;
    final rawTeams = event['teams'] as List<dynamic>?;
    final summary = event['summary'] as Map<String, dynamic>?;
    if (rawTeams != null) {
      _teams = rawTeams.map((t) => Map<String, dynamic>.from(t as Map)).toList();
    }

    final won = winnerTeamId == _myTeamId;
    final String message;
    if (_isSpectator) {
      final winnerName = _teamName(winnerTeamId) ?? AppStrings.of(context).text('فريق');
      message = AppStrings.of(context).text('فاز {team} بالمباراة. النتيجة {score}.', {
        'team': winnerName,
        'score': _teamScoreLine(),
      });
    } else {
      final longestStreak = (summary?['longestStreak'] as num?)?.toInt() ?? 0;
      final syncCount = (summary?['syncCount'] as num?)?.toInt() ?? 0;
      final base = won
          ? AppStrings.of(context).text('مبروك! فاز فريقك بالمباراة.')
          : AppStrings.of(context).text('انتهت المباراة بفوز الفريق المنافس.');
      message = AppStrings.of(context).text(
        '{base} {score}. {streakLabel} {streak}، {syncLabel} {sync}.',
        {
          'base': base,
          'score': _teamScoreLine(),
          'streakLabel': AppStrings.of(context).text('أطول سلسلة'),
          'streak': '$longestStreak',
          'syncLabel': AppStrings.of(context).text('مرات التزامن'),
          'sync': '$syncCount',
        },
      );
    }

    // **الانتظار قبل الإعلان لا بعده.** لو أُعلنت النتيجة ثم انتُظر الصوت
    // لكان الصوت تعليقاً على إعلان سابق، وهو عكس ترتيب السماع المطلوب.
    final pendingSequence = _clashSequenceFuture;
    if (pendingSequence != null) {
      try {
        await pendingSequence;
      } catch (_) {}
      if (!mounted) return;
    }

    setState(() {
      _gameStatus = 'finished';
      _status = message;
      _announcementText = message;
    });
    Accessibility.announce(context, message);
    unawaited(ref.read(audioFeedbackProvider).play(won ? AppSound.gameWin : AppSound.gameLoss));
  }

  Future<void> _playClashSequence(String clashType, String? roundWinnerId) async {
    final audio = ref.read(audioFeedbackProvider);

    // تشغيل الصوت البشري (حجر، ورقة، مقص) بحسب لغة هاتف اللاعب
    final languageCode = Localizations.maybeLocaleOf(context)?.languageCode ?? 'ar';
    final countdownAsset = switch (languageCode) {
      'en' => '$_audioPrefix/rps_countdown_en.mp3',
      'fr' => '$_audioPrefix/rps_countdown_fr.mp3',
      'es' => '$_audioPrefix/rps_countdown_es.mp3',
      _ => '$_audioPrefix/rps_countdown_ar.mp3',
    };

    await audio.playImportedGameEffect(countdownAsset);
    await Future<void>.delayed(const Duration(milliseconds: 2600));

    if (!mounted) return;

    // جولة انتهى وقتها: لا حركات أُلعبت، فلا صوت مواجهة؛ ننتقل مباشرة
    // إلى صوت نتيجة الجولة (فوز/خسارة).
    if (clashType != 'timeout') {
      String clashSound = '$_audioPrefix/rps_draw.mp3';
      if (clashType == 'rock_scissors') {
        clashSound = '$_audioPrefix/rps_clash_rock_scissors.mp3';
      } else if (clashType == 'scissors_paper') {
        clashSound = '$_audioPrefix/rps_clash_scissors_paper.mp3';
      } else if (clashType == 'paper_rock') {
        clashSound = '$_audioPrefix/rps_clash_paper_rock.mp3';
      }
      await audio.playImportedGameEffect(clashSound);
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      if (!mounted) return;
    }

    if (roundWinnerId == null) {
      if (_isSpectator) {
        // تعادل بصيغة الغائب: المتفرج لا شأن له بنقاطه ولا بنقاط خصمه.
        final tied = AppStrings.of(context).text(
          'تعادل في الجولة. النتيجة {score}.',
          {'score': _sidesScoreLine()},
        );
        setState(() {
          _status = tied;
          _announcementText = tied;
        });
        Accessibility.announce(context, tied);
      } else {
        setState(() {
          _status = AppStrings.of(context).text('تعادل في الجولة! إعادة الجولة فوراً...');
          _announcementText = AppStrings.of(context)
              .text('تعادل! لا نقاط لأي طرف، إعادة الجولة');
        });
      }
    } else if (_isSpectator) {
      // المتفرج ليس طرفاً في المباراة، فلا يصلح معه ضمير المخاطب: لا «فزت»
      // ولا «فاز المنافس» (لا منافس له أصلاً). نُعلن بالاسم ونتيجة الطرفين.
      final winnerName = _playerNameById(roundWinnerId);
      final announcement = AppStrings.of(context).text(
        'فاز {name} بالجولة. النتيجة {score}.',
        {'name': winnerName, 'score': _sidesScoreLine()},
      );
      await audio.playImportedGameEffect('$_audioPrefix/rps_round_win.mp3');
      if (!mounted) return;
      setState(() {
        _status = announcement;
        _announcementText = announcement;
      });
      Accessibility.announce(context, announcement);
    } else if (roundWinnerId == widget.currentUserId) {
      await audio.playImportedGameEffect('$_audioPrefix/rps_round_win.mp3');
      setState(() {
        _status = AppStrings.of(context).text('أحسنت! فزت بهذه الجولة (+1 نقطة)');
        _announcementText = AppStrings.of(context).text(
          'فزت بالجولة! نتيجتك الآن {score} من {target}',
          {'score': '${_getMyScore()}', 'target': '$_targetScore'},
        );
      });
    } else {
      await audio.playImportedGameEffect('$_audioPrefix/rps_round_loss.mp3');
      setState(() {
        _status = AppStrings.of(context).text('فاز المنافس بهذه الجولة (+1 نقطة)');
        _announcementText = AppStrings.of(context).text(
          'خسرت الجولة! نتيجة المنافس {score} من {target}',
          {'score': '${_getOpponentScore()}', 'target': '$_targetScore'},
        );
      });
    }
  }

  void _updateStatusText() {
    if (_disconnectedIds.isNotEmpty) {
      _status = AppStrings.of(context).text('ننتظر عودة لاعب منقطع، لا يمكنك الاختيار الآن.');
      return;
    }
    if (_isTeamMode) {
      _updateTeamStatusText();
      return;
    }
    if (_gameStatus == 'waiting') {
      final bot = _players.where((p) => p['isBot'] == true).firstOrNull;
      final humanOpponent = _players
          .where((p) => p['id'] != widget.currentUserId && p['isBot'] != true)
          .firstOrNull;
      if (bot != null) {
        final botName =
            bot['name'] as String? ?? AppStrings.of(context).text('البوت');
        _status = AppStrings.of(context).text(
          'البوت ({name}) في الغرفة! اضغط بدء اللعبة',
          {'name': botName},
        );
      } else if (humanOpponent != null) {
        final opName = humanOpponent['name'] as String? ??
            AppStrings.of(context).text('المنافس');
        _status = AppStrings.of(context).text(
          'اللاعب ({name}) جاهز! اضغط بدء اللعبة',
          {'name': opName},
        );
      } else {
        _status = AppStrings.of(context)
            .text('في انتظار انضمام لاعب آخر أو إضافة بوت...');
      }
    } else if (_gameStatus == 'paused') {
      _status = AppStrings.of(context).text('اللعبة متوقفة مؤقتاً');
    } else if (_gameStatus == 'finished') {
      if (_isSpectator) {
        _status = AppStrings.of(context).text(
          'انتهت المباراة بفوز {name}.',
          {'name': _playerNameById(_winnerId)},
        );
      } else {
        final isMe = _winnerId == widget.currentUserId;
        _status = AppStrings.of(context).text(
          isMe ? 'انتهت المباراة بفوزك!' : 'انتهت المباراة بفوز المنافس',
        );
      }
    } else if (_roundState == 'choosing') {
      if (_isSpectator) {
        _status = AppStrings.of(context).text(
          'الجولة {round}: اللاعبان يختاران. (متبقي {seconds} ث)',
          {'round': '$_currentRound', 'seconds': '$_remainingSeconds'},
        );
      } else {
        // «المنافس اختار» علامة تُلحَق بآخر النصّ، ولذلك مسافة قبلها هنا
        // لا داخل المفتاح: مفتاح يبدأ بمسافة يسهل فقدها عند التحرير.
        final opponentStatus = _hasOpponentChosen
            ? ' ${AppStrings.of(context).text('(المنافس اختار)')}'
            : '';
        if (_myChoice != null) {
          _status = AppStrings.of(context).text(
            'الجولة {round}: اخترت ({choice}). في انتظار المنافس... (متبقي {seconds} ث)',
            {
              'round': '$_currentRound',
              'choice': _choiceName(_myChoice!),
              'seconds': '$_remainingSeconds',
            },
          );
        } else {
          _status = AppStrings.of(context).text(
                'الجولة {round}: اختر حركتك! (متبقي {seconds} ث)',
                {'round': '$_currentRound', 'seconds': '$_remainingSeconds'},
              ) +
              opponentStatus;
        }
      }
    }
  }

  /// نص الحالة في وضع الفرق: النتيجة دائماً بصيغة الفريق لا الفردية.
  void _updateTeamStatusText() {
    final line = _teamScoreLine();
    if (_gameStatus == 'finished') {
      _status = AppStrings.of(context).text(
        'انتهت المباراة: {score}',
        {'score': line},
      );
    } else if (_gameStatus == 'paused') {
      _status = AppStrings.of(context).text(
        'اللعبة متوقفة مؤقتاً — {score}',
        {'score': line},
      );
    } else if (_roundState == 'choosing') {
      if (_isSpectator) {
        _status = AppStrings.of(context).text(
          'الجولة {round}: الفريقان يختاران. النتيجة {score}. (متبقي {seconds} ث)',
          {'round': '$_currentRound', 'score': line, 'seconds': '$_remainingSeconds'},
        );
      } else {
        final opp = _myOpponentName ?? AppStrings.of(context).text('المنافس');
        final myPart = _myChoice != null
            ? AppStrings.of(context).text(
                'اخترت {choice}',
                {'choice': _choiceName(_myChoice!)},
              )
            : AppStrings.of(context).text('اختر حركتك');
        _status = AppStrings.of(context).text(
          'الجولة {round}: {mine} ضد {theirs}. النتيجة {score} (متبقي {seconds} ث)',
          {
            'round': '$_currentRound',
            'mine': myPart,
            'theirs': opp,
            'score': line,
            'seconds': '$_remainingSeconds',
          },
        );
      }
    } else {
      _status = AppStrings.of(context).text('النتيجة: {score}', {'score': line});
    }
  }

  /// اسم الحركة بلغة القارئ. كان اسمه `_choiceArabicName` حين كانت النصوص
  /// عربية وحدها — والاسم الذي يكذب على قارئه عطل لا أسلوب.
  String _choiceName(String choice) {
    switch (choice) {
      case 'rock':
        return AppStrings.of(context).text('حجر');
      case 'paper':
        return AppStrings.of(context).text('ورقة');
      case 'scissors':
        return AppStrings.of(context).text('مقص');
      default:
        return choice;
    }
  }

  int _getMyScore() => _scores[widget.currentUserId] ?? 0;

  int _getOpponentScore() {
    for (final entry in _scores.entries) {
      if (entry.key != widget.currentUserId) return entry.value;
    }
    return 0;
  }

  // ── وضع الفرق ────────────────────────────────────────────────────────────
  Map<String, dynamic>? _myTeam() {
    if (!_isTeamMode) return null;
    for (final team in _teams) {
      final memberIds = (team['memberIds'] as List<dynamic>?) ?? const [];
      if (memberIds.contains(widget.currentUserId)) return team;
    }
    return null;
  }

  Map<String, dynamic>? _opponentTeam() {
    if (!_isTeamMode) return null;
    final mine = _myTeam();
    for (final team in _teams) {
      if (team['id'] != mine?['id']) return team;
    }
    return null;
  }

  int _myTeamScore() => _myTeam()?['score'] as int? ?? 0;

  int _opponentTeamScore() => _opponentTeam()?['score'] as int? ?? 0;

  /// نتيجة الجولة دائماً بصيغة الفريق: «فريقك 2 — فريق الخصم 1».
  String _teamScoreLine() {
    final mine = _myTeamScore();
    final theirs = _opponentTeamScore();
    return '${AppStrings.of(context).text('فريقك')} $mine — '
        '${AppStrings.of(context).text('فريق الخصم')} $theirs';
  }

  String? _teamName(String? teamId) {
    for (final team in _teams) {
      if (team['id'] == teamId) return (team['name'] as String?) ?? '';
    }
    return null;
  }

  void _onChoose(String choice) {
    if (_gameStatus != 'in_progress' || _roundState != 'choosing' || _isSpectator || _disconnectedIds.isNotEmpty) {
      return;
    }
    if (_myChoice != null) return;

    HapticFeedback.mediumImpact();
    setState(() {
      _myChoice = choice;
      _announcementText = '';
      _updateStatusText();
    });

    // صوت التأكيد على اختيار الحركة (حجر، ورقة، مقص) يعمل محلياً فقط على جهاز اللاعب الذي اختار
    // ولا يُبث نهائياً للاعبين الآخرين أو المتفرجين لضمان سرية الحركة قبل لحظة الحسم
    final soundMap = {
      'rock': '$_audioPrefix/rps_choice_rock.mp3',
      'paper': '$_audioPrefix/rps_choice_paper.mp3',
      'scissors': '$_audioPrefix/rps_choice_scissors.mp3',
    };
    final sound = soundMap[choice];
    if (sound != null) {
      unawaited(ref.read(audioFeedbackProvider).playImportedGameChoice(sound));
    }

    _client.makeChoice(choice);
  }

  /// اسم المنافس كما يظهر للاعب، مع بديل واضح إن لم يتوفر.
  String _opponentName() {
    final opponent = _players
        .where((p) => p['id'] != widget.currentUserId)
        .firstOrNull;
    final name = opponent?['name'] as String? ??
        opponent?['displayName'] as String?;
    if (name == null || name.trim().isEmpty) {
      return AppStrings.of(context).text('المنافس');
    }
    return name;
  }

  /// اسم لاعب بمعرّفه — يُستعمل في صيغة الغائب عند المتفرج.
  String _playerNameById(String? id) {
    if (id == null) return AppStrings.of(context).text('لاعب');
    if (id == widget.currentUserId) {
      return AppStrings.of(context).text('أنت');
    }
    final player = _players.where((p) => (p['id'] ?? '').toString() == id).firstOrNull;
    if (player == null) return AppStrings.of(context).text('لاعب');
    final name = player['name'] as String? ?? player['displayName'] as String?;
    if (name == null || name.trim().isEmpty) {
      return AppStrings.of(context).text('لاعب');
    }
    return name;
  }

  /// طرفا المباراة بترتيب ثابت (لا بترتيب الانضمام المتغيّر).
  ///
  /// المتفرج ليس طرفاً، فترتيب `_players` عنده قد يختلف؛ لذلك نُثبّت الترتيب
  /// أبجدياً بالمعرّف حتى لا يتغيّر موقع الاسمين بين إعلانين متتاليين.
  List<Map<String, dynamic>> _matchSides() {
    final sides = _players
        .where((p) => (p['id'] ?? '').toString() != widget.currentUserId)
        .toList();
    sides.sort((a, b) => (a['id'] ?? '').toString().compareTo((b['id'] ?? '').toString()));
    return sides;
  }

  /// نتيجة المباراة بصيغة الغائب: «٢ مقابل ١».
  String _sidesScoreLine() {
    final sides = _matchSides();
    if (sides.length < 2) {
      return '${_getMyScore()}';
    }
    final a = _scores[(sides[0]['id'] ?? '').toString()] ?? 0;
    final b = _scores[(sides[1]['id'] ?? '').toString()] ?? 0;
    return '$a ${AppStrings.of(context).text('مقابل')} $b';
  }

  /// المتبقّي من الجولات حتى الحسم (بحسب الهدف ونقاط المتصدّر).
  int _remainingRounds() {
    if (_isTeamMode) {
      final leading = _myTeamScore() > _opponentTeamScore()
          ? _myTeamScore()
          : _opponentTeamScore();
      final remaining = _targetScore - leading;
      return remaining > 0 ? remaining : 0;
    }
    if (_isSpectator) {
      // المتفرج ليس طرفاً: نقاطه صفر دائماً، والمتصدّر هو أعلى نقاط الطرفين.
      final sides = _matchSides();
      var leading = 0;
      for (final side in sides) {
        final score = _scores[(side['id'] ?? '').toString()] ?? 0;
        if (score > leading) leading = score;
      }
      final remaining = _targetScore - leading;
      return remaining > 0 ? remaining : 0;
    }
    final leading = _getMyScore() > _getOpponentScore()
        ? _getMyScore()
        : _getOpponentScore();
    final remaining = _targetScore - leading;
    return remaining > 0 ? remaining : 0;
  }

  void _announceRoundStatus() {
    HapticFeedback.selectionClick();
    final String statusMsg;
    if (_isSpectator) {
      // المتفرج لا يختار، فلا معنى لـ«لم تختر بعد» ولا لتفاصيل اختياره.
      statusMsg = AppStrings.of(context).text(
        'الجولة {round}: متبقي {seconds} ثوانٍ.',
        {'round': '$_currentRound', 'seconds': '$_remainingSeconds'},
      );
    } else {
      statusMsg = _myChoice != null
          ? AppStrings.of(context).text(
              'الجولة {round}: متبقي {seconds} ثوانٍ. لقد اخترت {choice}, في انتظار المنافس.',
              {
                'round': '$_currentRound',
                'seconds': '$_remainingSeconds',
                'choice': _choiceName(_myChoice!),
              },
            )
          : AppStrings.of(context).text(
              'الجولة {round}: متبقي {seconds} ثوانٍ. لم تختر بعد، المس حجر أو ورقة أو مقص.',
              {'round': '$_currentRound', 'seconds': '$_remainingSeconds'},
            );
    }
    setState(() => _announcementText = statusMsg);
    Accessibility.announce(context, statusMsg);
  }

  /// إعلان رقمي لنتيجة المباراة والجولات — كما طُلب: «أنت واحد، أمين ثلاثة».
  ///
  /// يُنطق بالأرقام الصريحة، ويعقبه تحديد الجولة الحالية والمتبقية حتى يعرف
  /// اللاعب موقعه في المباراة فوراً من السحب نفسه.
  void _announceMatchResult() {
    HapticFeedback.selectionClick();
    final remaining = _remainingRounds();
    final String msg;
    if (_isTeamMode) {
      msg = AppStrings.of(context).text(
        '{score}. الجولة {round}، الجولات المتبقية {remaining}.',
        {
          'score': _teamScoreLine(),
          'round': '$_currentRound',
          'remaining': '$remaining',
        },
      );
    } else if (_isSpectator) {
      // صيغة الغائب بالأسماء: لا «أنت» ولا «المنافس» — المتفرج ليس طرفاً.
      final sides = _matchSides();
      final firstName = _playerNameById((sides.isEmpty ? null : sides[0]['id'])?.toString());
      final secondName = _playerNameById(
        (sides.length < 2 ? null : sides[1]['id'])?.toString(),
      );
      msg = AppStrings.of(context).text(
        '{first}{firstScore}، {second}{secondScore}. الجولة{round}، '
        'الجولات المتبقية{remaining}.',
        {
          'first': firstName,
          'firstScore': '${_scores[(sides.isEmpty ? '' : sides[0]['id']).toString()] ?? 0}',
          'second': secondName,
          'secondScore': '${_scores[(sides.length < 2 ? '' : sides[1]['id']).toString()] ?? 0}',
          'round': '$_currentRound',
          'remaining': '$remaining',
        },
      );
    } else {
      final myScore = _getMyScore();
      final opScore = _getOpponentScore();
      msg = AppStrings.of(context).text(
        '{me} {myScore}، {opponent} {opScore}. الجولة {round}، الجولات المتبقية {remaining}.',
        {
          'me': AppStrings.of(context).text('أنت'),
          'myScore': '$myScore',
          'opponent': _opponentName(),
          'opScore': '$opScore',
          'round': '$_currentRound',
          'remaining': '$remaining',
        },
      );
    }
    setState(() => _announcementText = msg);
    Accessibility.announce(context, msg);
  }

  /// إعلان الجولة الحالية والمتبقية وحدها (سحب لليسار).
  void _announceRounds() {
    HapticFeedback.selectionClick();
    final msg = AppStrings.of(context).text(
      'الجولة {round}، الجولات المتبقية {remaining}.',
      {'round': '$_currentRound', 'remaining': '${_remainingRounds()}'},
    );
    setState(() => _announcementText = msg);
    Accessibility.announce(context, msg);
  }

  /// إعلان نتيجة الجولة السابقة تفصيلاً (من حرك مَن ومَن فاز).
  ///
  /// يُستخدم من زر الإعلان الصريح في الواجهة، لا من طبقة الإيماءات.
  void _announceLastOutcome() {
    HapticFeedback.selectionClick();
    String msg;
    if (_lastRoundOutcome == null) {
      msg = AppStrings.of(context).text('لم تكتمل أي جولة سابقة بعد.');
    } else if (_isTeamMode) {
      // في وضع الفرق لا حركات فردية: نلخّص نتيجة الجولة السابقة بصيغة الفريق.
      msg = AppStrings.of(context).text(
        'الجولة السابقة: {details}.',
        {'details': _teamScoreLine()},
      );
    } else if (_isSpectator) {
      // صيغة الغائب: نسمّي الطرفين وحركة كل واحد منهما، بلا ضمير مخاطب.
      final winnerId = _lastRoundOutcome!['winnerId'] as String?;
      final choices = _lastRoundOutcome!['choices'] as Map<String, dynamic>? ?? {};
      final sides = _matchSides();
      if (sides.length < 2) {
        msg = AppStrings.of(context).text('لم تكتمل أي جولة سابقة بعد.');
      } else {
        final firstId = (sides[0]['id'] ?? '').toString();
        final secondId = (sides[1]['id'] ?? '').toString();
        final firstName = _playerNameById(firstId);
        final secondName = _playerNameById(secondId);
        final firstChoice = choices[firstId] != null
            ? _choiceName(choices[firstId] as String)
            : AppStrings.of(context).text('حركة تلقائية');
        final secondChoice = choices[secondId] != null
            ? _choiceName(choices[secondId] as String)
            : AppStrings.of(context).text('حركة تلقائية');
        // الفاصلة العربية «،» تُترجم إلى «,» في المعجم: المفتاح يحمل الترتيب
        // والفاصل معاً، فلا يُبنى النصّ بربط نصّي يثبّت العربية على الجميع.
        final details = AppStrings.of(context).text(
          '{first} {firstChoice}، {second} {secondChoice}',
          {
            'first': firstName,
            'firstChoice': firstChoice,
            'second': secondName,
            'secondChoice': secondChoice,
          },
        );
        if (winnerId == null) {
          msg = AppStrings.of(context).text(
            'الجولة السابقة: {details}، وانتهت بالتعادل.',
            {'details': details},
          );
        } else {
          msg = AppStrings.of(context).text(
            'الجولة السابقة: {details}، وفاز {name} بالجولة.',
            {'details': details, 'name': _playerNameById(winnerId)},
          );
        }
      }
    } else {
      final winnerId = _lastRoundOutcome!['winnerId'] as String?;
      final choices = _lastRoundOutcome!['choices'] as Map<String, dynamic>? ?? {};
      final myC = choices[widget.currentUserId] as String?;
      String opC = '';
      for (final e in choices.entries) {
        if (e.key != widget.currentUserId) opC = e.value as String? ?? '';
      }

      final myCName = myC != null
          ? _choiceName(myC)
          : AppStrings.of(context).text('حركة تلقائية');
      final opCName = opC.isNotEmpty
          ? _choiceName(opC)
          : AppStrings.of(context).text('حركة تلقائية');

      // القوالب الثلاثة داخل النداء نفسه لا في متغيّر: حارس
      // `rps_strings_audit.py` يعدّ النصّ العربي المارّ بـ`.text` — ومتغيّر
      // يحمل القالب يجعله نصًّا «خارج الترجمة» في نظر الحارس.
      msg = AppStrings.of(context).text(
        winnerId == null
            ? 'الجولة السابقة: لعبت {mine} ولعب المنافس {theirs}، وانتهت بالتعادل.'
            : winnerId == widget.currentUserId
                ? 'الجولة السابقة: لعبت {mine} ولعب المنافس {theirs}، وفزت بالجولة!'
                : 'الجولة السابقة: لعبت {mine} ولعب المنافس {theirs}، وفاز المنافس بالجولة.',
        {'mine': myCName, 'theirs': opCName},
      );
    }
    setState(() => _announcementText = msg);
    Accessibility.announce(context, msg);
  }

  bool _isResultDialogShowing = false;

  /// تسلسل كشف البطاقات الجاري (نطق الحركات ثم صوت المواجهة ثم نتيجة الجولة).
  ///
  /// نحتفظ به لأن الخادم — عند حسم النقطة الأخيرة — يرسل `clash_revealed`
  /// و`match_finished` في التبويب نفسه، فتظهر نافذة الفوز/الخسارة فوراً بينما
  /// الصوت لم يُسمع بعد. ننتظر هذا التسلسل قبل إظهار النافذة حتى يسمع اللاعب
  /// نتيجة البطاقات أولاً ثم تظهر النافذة.
  Future<void>? _clashSequenceFuture;

  /// المتفرج لا يرى نافذة، لكنه ينتظر نتيجة البطاقات المسموعة قبل صوت الختام.
  ///
  /// لا نُشغّل له صوت فوز/خسارة: هو ليس طرفاً، فصوت «خسارة» عنده بلا معنى
  /// (يُشغَّل له دائماً لأن معرّفه لا يساوي معرّف الفائز). نكتفي بصوت ختام محايد.
  Future<void> _playSpectatorResult(String? winnerId) async {
    final pendingSequence = _clashSequenceFuture;
    if (pendingSequence != null) {
      try {
        await pendingSequence;
      } catch (_) {}
    }
    if (!mounted) return;
    await ref.read(audioFeedbackProvider).play(AppSound.gameStarted);
  }

  Future<void> _showRpsResult(String? winnerId) async {
    // حماية صريحة: المتفرج ليس طرفاً، فنافذة «فزت/خسرت» بلا معنى له — وهو
    // يسمع إعلاناً بالاسم بدلاً منها من `match_finished`.
    if (!mounted || _isSpectator || _isResultDialogShowing) return;

    // نمنح تسلسل كشف البطاقات فرصته الكاملة أولاً: يسمع اللاعب الحركتين
    // وصوت المواجهة ونتيجة الجولة، وبعدها فقط تظهر نافذة الفوز/الخسارة.
    final pendingSequence = _clashSequenceFuture;
    if (pendingSequence != null) {
      try {
        await pendingSequence;
      } catch (_) {}
      if (!mounted || _isResultDialogShowing) return;
    }

    _isResultDialogShowing = true;
    final strings = AppStrings.of(context);
    final won = winnerId == widget.currentUserId;

    if (won) {
      unawaited(ref.read(audioFeedbackProvider).play(AppSound.gameWin));
    } else {
      unawaited(ref.read(audioFeedbackProvider).play(AppSound.gameLoss));
    }

    final title = strings.text(won ? 'مبروك الفوز' : 'حظ موفق في المرة القادمة');
    Accessibility.announce(context, title);

    final myMember = widget.room.members.where((m) => m.userId == widget.currentUserId).firstOrNull;
    final myName = myMember?.displayName ?? strings.text('أنت');
    final otherPlayer = _players.where((p) => p['id'] != widget.currentUserId).firstOrNull;
    final otherName = otherPlayer?['name'] as String? ??
        otherPlayer?['displayName'] as String? ??
        strings.text('المنافس');
    final myScore = _getMyScore();
    final otherScore = _getOpponentScore();

    final contentText = strings.text(
      '{playerOne} {scoreOne}، {playerTwo} {scoreTwo}.',
      {
        'playerOne': myName,
        'scoreOne': myScore,
        'playerTwo': otherName,
        'scoreTwo': otherScore,
      },
    );

    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: Text(title),
          content: Text(contentText),
          actions: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(strings.text('إغلاق')),
            ),
          ],
        ),
      );
    } finally {
      _isResultDialogShowing = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final isPlaying = _gameStatus == 'in_progress' || _gameStatus == 'paused';
    final isFinished = _gameStatus == 'finished';

    // إذا لم تبدأ المباراة بعد، لا يُعرض أي شيء في واجهة الغرفة
    if (_isSpectator || (!isPlaying && !isFinished)) {
      return const SizedBox.shrink();
    }

    final canChoose = _gameStatus == 'in_progress' &&
        _roundState == 'choosing' &&
        _myChoice == null &&
        _disconnectedIds.isEmpty &&
        !_isSpectator;

    return CallbackShortcuts(
      bindings: isPlaying && !_isSpectator
          ? <ShortcutActivator, VoidCallback>{
              const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
                  _announceMatchResult(),
              const SingleActivator(LogicalKeyboardKey.arrowUp): () =>
                  _announceMatchResult(),
              const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
                  _announceRounds(),
              const SingleActivator(LogicalKeyboardKey.arrowDown): () {
                if (_roundState == 'choosing') {
                  _announceRoundStatus();
                } else {
                  _announceLastOutcome();
                }
              },
              if (canChoose) ...{
                const SingleActivator(LogicalKeyboardKey.digit1): () =>
                    _onChoose('rock'),
                const SingleActivator(LogicalKeyboardKey.numpad1): () =>
                    _onChoose('rock'),
                const SingleActivator(LogicalKeyboardKey.keyR): () =>
                    _onChoose('rock'),
                const SingleActivator(LogicalKeyboardKey.digit2): () =>
                    _onChoose('paper'),
                const SingleActivator(LogicalKeyboardKey.numpad2): () =>
                    _onChoose('paper'),
                const SingleActivator(LogicalKeyboardKey.keyP): () =>
                    _onChoose('paper'),
                const SingleActivator(LogicalKeyboardKey.digit3): () =>
                    _onChoose('scissors'),
                const SingleActivator(LogicalKeyboardKey.numpad3): () =>
                    _onChoose('scissors'),
                const SingleActivator(LogicalKeyboardKey.keyS): () =>
                    _onChoose('scissors'),
              },
            }
          : const <ShortcutActivator, VoidCallback>{},
      child: Focus(
        key: ValueKey('rps_kbd_$isPlaying'),
        autofocus: isPlaying && !_isSpectator,
        child: Semantics(
          container: true,
          label: strings.text('حجر ورقة مقص'),
          // نفس نظام الإيماءات المتّبع في لعبة 99: إصبع واحد عندما يكون قارئ
          // الشاشة مغلقاً، وإصبعان عندما يكون مفتوحاً — لأن قارئ الشاشة يلتقط
          // السحب بإصبع واحد للتنقل فلا يصل إلى اللعبة.
          child: RpsGestureLayer(
            active: isPlaying,
            onGesture: (gesture) {
              switch (gesture) {
                // يمين: النتيجة بالأرقام كما اختارها المستخدم.
                case 'right':
                  _announceMatchResult();
                  break;
                // يسار: الجولة الحالية والجولات المتبقية.
                case 'left':
                  _announceRounds();
                  break;
                // أعلى: نتيجة المباراة الرقمية (أنت واحد، المنافس ثلاثة).
                case 'up':
                  _announceMatchResult();
                  break;
                // أسفل: تفاصيل الجولة الجارية (الوقت المتبقي واختيارك)، وإن كانت
                // الجولة محسومة بالفعل فنُعلن نتيجة الجولة السابقة بدلاً من ذلك.
                case 'down':
                  if (_roundState == 'choosing') {
                    _announceRoundStatus();
                  } else {
                    _announceLastOutcome();
                  }
                  break;
              }
            },
            child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // منطقة الإعلانات الحية / حالة الجولة والنتيجة
              Semantics(
                container: true,
                label: _announcementText.isNotEmpty ? _announcementText : _status,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _status,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      if (_gameStatus == 'in_progress') ...[
                        const SizedBox(height: 6),
                        Text(
                          _isTeamMode
                              ? '${strings.text('الوقت المتبقي:')} $_remainingSeconds | ${strings.text('النتيجة:')} ${_teamScoreLine()}'
                              : '${strings.text('الوقت المتبقي:')} $_remainingSeconds | ${strings.text('النتيجة:')} ${_getMyScore()} / $_targetScore',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                        ),
                        const SizedBox(height: 6),
                        // مؤشّر رقمي: الجولة الحالية والجولات المتبقية. الرقم
                        // وحده غامض، لذا نُرفق تسمية صغيرة تحت كل رقم مع إعلان
                        // دلالي واحد يجمعهما لقارئ الشاشة.
                        Semantics(
                          // القالب نفسه الذي يُنطقه `_announceRounds`: الرقم
                          // المقروء والرقم المُعلَن يجب أن يقولاه باللفظ نفسه.
                          label: strings.text(
                            'الجولة {round}، الجولات المتبقية {remaining}.',
                            {
                              'round': '$_currentRound',
                              'remaining': '${_remainingRounds()}',
                            },
                          ),
                          child: ExcludeSemantics(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '$_currentRound',
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineSmall
                                          ?.copyWith(fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      strings.text('الجولة'),
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                                const SizedBox(width: 16),
                                Container(
                                  width: 1,
                                  height: 32,
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.outlineVariant,
                                ),
                                const SizedBox(width: 16),
                                Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '${_remainingRounds()}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.onSurfaceVariant,
                                          ),
                                    ),
                                    Text(
                                      strings.text('الجولات المتبقية'),
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ] else if (_gameStatus == 'finished') ...[
                        const SizedBox(height: 6),
                        Text(
                          _isTeamMode
                              ? '${strings.text('النتيجة النهائية:')} ${_teamScoreLine()}'
                              : '${strings.text('النتيجة النهائية:')} ${_getMyScore()} / $_targetScore',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              // راية وضع المتفرج إذا كان متفرجاً وأثناء المباراة
              if (_isSpectator && isPlaying) ...[
                const SizedBox(height: 12),
                Semantics(
                  label: strings.text('وضع المتفرج: تستمع للمباراة مباشرة'),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: context.gp.infoSurface,
                      borderRadius: BorderRadius.circular(GpRadius.xs),
                      border: Border.all(
                        color: context.gp.spectator.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.visibility, color: context.gp.spectator),
                        const SizedBox(width: 8),
                        Text(
                          strings.text('وضع المتفرج: تستمع للمباراة مباشرة'),
                          style: TextStyle(
                            color: context.gp.info,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              // ساحة المواجهة البصرية
              if (isPlaying) ...[
                const SizedBox(height: 12),
                _RpsVisualArena(
                  myChoice: _myChoice,
                  hasOpponentChosen: _hasOpponentChosen,
                  roundState: _roundState,
                  lastOutcome: _lastRoundOutcome,
                  currentUserId: widget.currentUserId,
                  opponentName: _opponentName(),
                  strings: strings,
                ),
              ],

              // أزرار الاختيار الثلاثة (تظهر فقط عندما تكون المباراة جارية)
              if (isPlaying) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _ChoiceButton(
                        label: strings.text('حجر'),
                        icon: Icons.sports_baseball_rounded,
                        isSelected: _myChoice == 'rock',
                        isEnabled: canChoose,
                        onPressed: () => _onChoose('rock'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ChoiceButton(
                        label: strings.text('ورقة'),
                        icon: Icons.pan_tool_rounded,
                        isSelected: _myChoice == 'paper',
                        isEnabled: canChoose,
                        onPressed: () => _onChoose('paper'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _ChoiceButton(
                        label: strings.text('مقص'),
                        icon: Icons.content_cut_rounded,
                        isSelected: _myChoice == 'scissors',
                        isEnabled: canChoose,
                        onPressed: () => _onChoose('scissors'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    ),
    ),
    );
  }
}

class _ChoiceButton extends StatelessWidget {
  const _ChoiceButton({
    required this.label,
    required this.isSelected,
    required this.isEnabled,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final bool isSelected;
  final bool isEnabled;
  final VoidCallback onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: isEnabled ? onPressed : null,
      child: SizedBox(
        height: 78,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 8),
            backgroundColor: isSelected
                ? theme.colorScheme.primaryContainer
                : theme.colorScheme.surface,
            side: BorderSide(
              color: isSelected
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outlineVariant,
              width: isSelected ? 2.5 : 1,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: isSelected ? 4 : 1,
          ),
          onPressed: isEnabled ? onPressed : null,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  size: 24,
                  color: isSelected
                      ? theme.colorScheme.onPrimaryContainer
                      : (isEnabled
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outline),
                ),
                const SizedBox(height: 4),
              ],
              Text(
                label,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: isSelected
                      ? theme.colorScheme.onPrimaryContainer
                      : theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RpsVisualArena extends StatelessWidget {
  const _RpsVisualArena({
    required this.myChoice,
    required this.hasOpponentChosen,
    required this.roundState,
    required this.lastOutcome,
    required this.currentUserId,
    required this.opponentName,
    required this.strings,
  });

  final String? myChoice;
  final bool hasOpponentChosen;
  final String roundState;
  final Map<String, dynamic>? lastOutcome;
  final String currentUserId;
  final String opponentName;
  final AppStrings strings;

  IconData _iconForChoice(String? choice) => switch (choice) {
    'rock' => Icons.sports_baseball_rounded,
    'paper' => Icons.pan_tool_rounded,
    'scissors' => Icons.content_cut_rounded,
    _ => Icons.help_outline_rounded,
  };

  String _nameForChoice(String? choice) => switch (choice) {
    'rock' => strings.text('حجر'),
    'paper' => strings.text('ورقة'),
    'scissors' => strings.text('مقص'),
    _ => '?',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final gp = context.gp;

    final choices = lastOutcome?['choices'] as Map<String, dynamic>? ?? {};
    String? opponentRevealedChoice;
    for (final entry in choices.entries) {
      if (entry.key != currentUserId) {
        opponentRevealedChoice = entry.value as String?;
        break;
      }
    }
    final myRevealedChoice = choices[currentUserId] as String? ?? myChoice;
    final isClashing = roundState == 'clashing' || lastOutcome != null;
    final roundWinnerId = lastOutcome?['winnerId'] as String?;
    final isDraw = isClashing && roundWinnerId == null && choices.isNotEmpty;
    final didIWin = isClashing && roundWinnerId == currentUserId;
    final didOpponentWin = isClashing && roundWinnerId != null && roundWinnerId != currentUserId;

    return ExcludeSemantics(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [const Color(0xFF131D31), const Color(0xFF090F1B)]
                : [const Color(0xFFFFFFFF), const Color(0xFFF1F5FB)],
          ),
          border: Border.all(
            color: isClashing
                ? (didIWin
                    ? gp.online
                    : (didOpponentWin ? theme.colorScheme.error : gp.warning))
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
            width: isClashing ? 2.0 : 1.2,
          ),
          boxShadow: isClashing
              ? [
                  BoxShadow(
                    color: (didIWin
                            ? gp.online
                            : (didOpponentWin ? theme.colorScheme.error : gp.warning))
                        .withValues(alpha: 0.18),
                    blurRadius: 16,
                    spreadRadius: 2,
                  ),
                ]
              : const [],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: _RpsPlayerStation(
                    title: strings.text('أنت'),
                    choice: isClashing ? myRevealedChoice : myChoice,
                    hasChosen: myChoice != null || myRevealedChoice != null,
                    isWinner: didIWin,
                    isLoser: didOpponentWin,
                    isDark: isDark,
                    gp: gp,
                    icon: _iconForChoice(isClashing ? myRevealedChoice : myChoice),
                    choiceName: _nameForChoice(isClashing ? myRevealedChoice : myChoice),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Column(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isClashing
                              ? (isDraw
                                  ? gp.warning
                                  : (didIWin ? gp.online : theme.colorScheme.error))
                              : theme.colorScheme.primaryContainer,
                        ),
                        child: Center(
                          child: isClashing
                              ? Icon(
                                  Icons.flash_on_rounded,
                                  size: 20,
                                  color: isDark ? Colors.black : Colors.white,
                                )
                              : Text(
                                  'VS',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13,
                                    color: theme.colorScheme.onPrimaryContainer,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isClashing
                            ? (isDraw
                                ? strings.text('تعادل')
                                : (didIWin ? strings.text('فوز!') : strings.text('خسارة')))
                            : strings.text('المواجهة'),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isClashing
                              ? (isDraw
                                  ? gp.warning
                                  : (didIWin ? gp.online : theme.colorScheme.error))
                              : theme.colorScheme.outline,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _RpsPlayerStation(
                    title: opponentName.isEmpty ? strings.text('المنافس') : opponentName,
                    choice: isClashing ? opponentRevealedChoice : null,
                    hasChosen: hasOpponentChosen || opponentRevealedChoice != null,
                    isWinner: didOpponentWin,
                    isLoser: didIWin,
                    isDark: isDark,
                    gp: gp,
                    isOpponent: true,
                    icon: _iconForChoice(isClashing ? opponentRevealedChoice : null),
                    choiceName: isClashing
                        ? _nameForChoice(opponentRevealedChoice)
                        : (hasOpponentChosen ? strings.text('تم الاختيار') : strings.text('يفكّر...')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RpsPlayerStation extends StatelessWidget {
  const _RpsPlayerStation({
    required this.title,
    required this.choice,
    required this.hasChosen,
    required this.isWinner,
    required this.isLoser,
    required this.isDark,
    required this.gp,
    required this.icon,
    required this.choiceName,
    this.isOpponent = false,
  });

  final String title;
  final String? choice;
  final bool hasChosen;
  final bool isWinner;
  final bool isLoser;
  final bool isDark;
  final GamePlanetSemantics gp;
  final IconData icon;
  final String choiceName;
  final bool isOpponent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = isWinner
        ? gp.online.withValues(alpha: 0.15)
        : (isLoser
            ? theme.colorScheme.error.withValues(alpha: 0.12)
            : (hasChosen
                ? theme.colorScheme.primaryContainer.withValues(alpha: 0.4)
                : (isDark ? const Color(0xFF16233B) : const Color(0xFFE8EEF6))));

    final borderColor = isWinner
        ? gp.online
        : (isLoser
            ? theme.colorScheme.error.withValues(alpha: 0.6)
            : (hasChosen
                ? theme.colorScheme.primary.withValues(alpha: 0.5)
                : theme.colorScheme.outlineVariant));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: isWinner
                ? gp.online
                : (isDark ? Colors.white70 : Colors.black87),
          ),
        ),
        const SizedBox(height: 6),
        AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          height: 68,
          width: double.infinity,
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: borderColor, width: isWinner ? 2.0 : 1.2),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isOpponent && choice == null
                    ? (hasChosen ? Icons.lock_outline_rounded : Icons.hourglass_top_rounded)
                    : (choice != null ? icon : Icons.touch_app_outlined),
                size: 24,
                color: isWinner
                    ? gp.online
                    : (hasChosen ? theme.colorScheme.primary : theme.colorScheme.outline),
              ),
              const SizedBox(height: 3),
              Text(
                choiceName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isWinner
                      ? gp.online
                      : (hasChosen
                          ? (isDark ? Colors.white : Colors.black87)
                          : theme.colorScheme.outline),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
