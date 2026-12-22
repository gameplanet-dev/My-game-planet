// ignore_for_file: invalid_use_of_protected_member, deprecated_member_use
part of '../room_detail_screen.dart';

extension _RoomDetailGoalball on _RoomDetailScreenState {
  // **مدّتا مؤثّري الحسم — مقيسة من الملف لا من اسمه ولا من ذاكرة.**
  //
  // الغرض: متى يصير تشغيل المؤثّر التالي مسموحاً. فلو كانت المدّة المكتوبة
  // **أطول** من الملف الحقيقي، حُجب المؤثّر التالي بعد أن انتهى صوت الحسم
  // فعلاً ⇒ **فجوة صمت** بينهما. وهي بعينها ما نفاه اللاعب: «لا أريد أي فجوات
  // بين نهاية الكرة والهدف أو نهاية الكرة والصد».
  //
  // والقياس (‎`assets/audio/games/goalball/Goalball-Durations.txt`‎، ويُعاد بـ):
  //   cd assets/audio/games/goalball
  //   ffprobe -v error -show_entries format=duration -of csv=p=0 goalball_block_stereo.wav
  //   ffprobe -v error -show_entries format=duration -of csv=p=0 goalball_goal_stereo.wav
  //
  // | المؤثّر | المقيس | ما كان مكتوباً | الفجوة المُصطنعة |
  // |---|---|---|---|
  // | صدّ | ‎330.104ms‎ | ‎384‎ | ‎53.9ms‎ |
  // | هدف | ‎818.688ms‎ | ‎888‎ | ‎69.3ms‎ |
  //
  // **والأرقام أدناه مقرَّبة لأعلى** (‎331‎ و‎819‎) كي لا يبدأ المؤثّر التالي
  // قبل أن ينتهي ذيل الحسم بأجزاء المللي ثانية — والفجوة الباقية دون ‎1ms‎ وهي
  // غير مسموعة. والتقريب لأعلى يحمي من التراكب، وهو أسوأ من فجوة بمقدار جزء
  // من المللي ثانية.
  static const _goalballGoalSoundMs = 819;
  static const _goalballBlockSoundMs = 331;
  // أطول مؤثر حسم ممكن. كان التأجيل محدوداً بمدة صوت الصد (384ms) فقط، فكانت
  // أي رمية تُطلب خلال مؤثر الهدف (888ms) تُسقَط بصمت بلا صوت ولا خطأ.
  static const _goalballMaxThrowDeferralMs = _goalballGoalSoundMs + 80;

  void _ensureGoalballConnection(Room room) {
    final client = ref.read(goalballLiveClientProvider);
    if (_goalballConnectionRoomId == room.id) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(client.syncRoom(room));
      });
      return;
    }
    _goalballConnectionRoomId = room.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_connectGoalball(room));
    });
  }

  /// ينطق رسالة اللعب عبر قناة مستقلة عن قارئ الشاشة.
  ///
  /// `Accessibility.announce` وحدها لا تنطق شيئاً عندما يكون قارئ الشاشة مُطفأً،
  /// وهو الحال المطلوب أثناء اللعب لأجل زمن الاستجابة. لذلك تمر كل رسائل كرة
  /// الهدف من هنا بدل استدعاء قناة قارئ الشاشة مباشرة.
  void _announceGoalball(String message, {bool critical = false}) {
    final text = message.trim();
    if (text.isEmpty) return;
    unawaited(
      ref
          .read(gameAnnouncerProvider)
          .announce(
            text,
            priority: critical
                ? AnnouncePriority.critical
                : AnnouncePriority.normal,
          ),
    );
  }

  Future<void> _connectGoalball(Room room) async {
    final client = ref.read(goalballLiveClientProvider);
    // الاشتراك قبل الاتصال: كان فشل المحاولة الأولى يُبتلع بلا اشتراك ولا إعادة
    // محاولة، فيبقى اللاعب في غرفة تبدو سليمة تماماً وهي بلا لعبة إلى الأبد.
    await _goalballEventsSubscription?.cancel();
    _goalballEventsSubscription = client.events.listen(_handleGoalballEvent);
    try {
      await client.connect(room: room);
    } on GoalballLiveException catch (error) {
      // تظل واجهة الغرفة والدردشة متاحة، لكن اللاعب يجب أن يعرف أن اللعبة غير
      // متصلة بدل أن ينتظر ردّ فعل لا يأتي أبداً.
      if (mounted) {
        _announceGoalball(
          AppStrings.of(context).errorText(error.message),
          critical: true,
        );
      }
    }
  }

  /// يُصفّر كل حالة الإيماء المحلية. يُنادى عند بدء مباراة جديدة أو إيقافها.
  ///
  /// **لماذا دالة مستقلة؟** العطل الأصلي: المباراة الثانية كانت تعلق في الصد
  /// والتحضير. السبب أن `resumed` (وحدها) لم تكن تُصفّر شيئاً، فبقيت قيم
  /// `_goalballEffectThrowReadyAt` من المباراة الأولى في المستقبل — وكل رمي
  /// يُسقَط بصمت، و`_preparedGoalballRoundKey` القديم يمنع التحضير، فيبدو
  /// اللاعب وكأن اللعبة تجمّدت بينما المؤقّتات القديمة ما زالت تحكم.
  /// جمعها في دالة واحدة يضمن أن **كل** مسار بدء/إيقاف يُصفّر **الكل** —
  /// فقدان حقل واحد منها يكفي لإعادة العطل.
  void _resetGoalballGestureState() {
    _preparedGoalballRoundKey = null;
    _activeGoalballThrowKey = null;
    _playedGoalballAudioEventKeys.clear();
    _goalballEffectPrepareReadyAt = 0;
    _goalballEffectThrowReadyAt = 0;
    _goalballThrowAnnouncedAt = 0;
    _goalballThrowIntervalMs = 0;
  }

  /// هل يُمنح التوقّع سلطته الآن؟ — **مرآة الخادم في الزمن لا في الاتجاه.**
  ///
  /// الخادم لا يقبل الصدّ إلا في آخر ‎40%‎ من صوت الكرة (`defenseWindowRatio`
  /// في `goalball_tempo.js`). وقبل ذلك لا يُرسل اللاعب صدّاً أصلاً: إما يحضّر
  /// (سحب أفقي بطبيعته) أو يرمي (والكرة بيده فلا توقّع عليه). فمنح التوقّع
  /// سلطة على ما قبل النافذة كان **بلا مقابل، وضارّ**: يقلب التحضير الأفقي إلى
  /// رمي `up`.
  ///
  /// **ولا حاجة إلى تصفير هذا الفحص يدوياً:** الرمية الجديدة تكتب لحظة جديدة
  /// ([_goalballThrowAnnouncedAt]) فيعود الفحص إلى «قبل النافذة» من نفسه، وحسم
  /// الجولة يُصفّر المدة فيصير [goalballExpectationIsLive] صادقاً.
  bool _goalballExpectationLive() => goalballExpectationIsLive(
    elapsedMs:
        (DateTime.now().millisecondsSinceEpoch - _goalballThrowAnnouncedAt)
            .toDouble() +
        // v10: العميل يبدأ ساعته عند وصول الحدث فيتأخر عن الخادم بزمن الشبكة؛
        // الهامش يمنع قراءة اتجاه الإصبع بلا توقّع في أول النافذة الفعلية.
        goalballExpectationLeadMs,
    intervalMs: _goalballThrowIntervalMs,
  );

  Future<void> _handleGoalballEvent(GoalballLiveEvent event) async {
    final match = ref.read(goalballLiveClientProvider).current;
    if (match != null && mounted) {
      setState(() => _liveGoalballMatch = match);
    }
    // يُلتقط النص قبل أول await: استخدام context بعد await يُبطل صلاحيته
    // ويسبب تحذير use_build_context_synchronously، واللغة لا تتغير داخل المعالج.
    final s = AppStrings.of(context);
    final currentUserId = ref.read(authControllerProvider).user?.id;
    switch (event.type) {
      case 'started':
        _resetGoalballGestureState();
        _syncGameActive(true);
        await ref.read(audioFeedbackProvider).play(AppSound.gameStarted);
        _announceGoalball(s.text('بدأت اللعبة.'));
        break;
      case 'matchAdopted':
        _syncGameActive(match?.isLive == true);
        if (match != null &&
            match.isLive &&
            currentUserId != null &&
            !match.isPlayer(currentUserId)) {
          _announceGoalball(_goalballScoreText(match));
        }
        break;
      case 'stopped':
        _resetGoalballGestureState();
        _syncGameActive(false);
        await ref.read(audioFeedbackProvider).play(AppSound.gameStopped);
        _announceGoalball(s.text('تم إيقاف اللعبة.'));
        break;
      case 'paused':
        _resetGoalballGestureState();
        await ref.read(audioFeedbackProvider).play(AppSound.gameStopped);
        _announceGoalball(
          s.text('تم إيقاف اللعبة مؤقتاً.'),
        );
        break;
      case 'resumed':
        // **تصفير إلزامي.** كان الاستئناف يكتفي بالصوت، فبقيت أقفال
        // المباراة السابقة وعتبات الجاهزية الزمنية تحكم المباراة الجديدة.
        _resetGoalballGestureState();
        await ref.read(audioFeedbackProvider).play(AppSound.gameStarted);
        _announceGoalball(
          s.text('تم استئناف تشغيل اللعبة.'),
        );
        break;
      case 'shotClockWarning':
        // الخادم يرمي تلقائياً بعد 22 ثانية؛ كان اللاعب يُفاجأ برمية لم يقم بها.
        final holderId =
            event.data['holderId'] as String? ?? match?.ballHolderId ?? '';
        if (holderId == currentUserId) {
          _announceGoalball(
            s.text('خمس ثوانٍ لرمي الكرة.'),
            critical: true,
          );
        }
        break;
      case 'prepared':
        final holderId =
            event.data['holderId'] as String? ?? match?.ballHolderId ?? '';
        final round = _goalballRoundFromEvent(event, match);
        final audioKey = 'prepared:$round:$holderId';
        if (holderId != currentUserId && _claimGoalballAudioEvent(audioKey)) {
          unawaited(ref.read(audioFeedbackProvider).playGoalballPrepare());
        }
        break;
      case 'thrown':
        final direction = event.data['direction'];
        // الاحتياطي = `initialBallSoundIntervalMs` الخادمي (1000). كان 1500
        // وهو أبطأ من أي مرحلة اليوم، فحقل ناقص كان يمدّد الرمية ويؤخّر نافذة
        // التوقّع معها — أي عطلاً في الاتساق لا مجرد رقم بائت.
        final intervalMs =
            (event.data['ballSoundIntervalMs'] as num?)?.toDouble() ?? 1000;
        final sound = direction == GoalballDirection.up.name
            ? AppSound.goalballThrowUp
            : direction == GoalballDirection.down.name
            ? AppSound.goalballThrowDown
            : AppSound.goalballThrowCenter;
        final attackerId = event.data['attackerId'] as String? ?? '';
        // v10: المدافع يردّ فوراً ليقيس الخادم زمن الشبكة (قبل أي await).
        if (attackerId.isNotEmpty && attackerId != currentUserId) {
          ref.read(goalballLiveClientProvider).ackThrown();
        }
        final round = _goalballRoundFromEvent(event, match);
        final audioKey = 'thrown:$round:$attackerId:${direction ?? ''}';
        if (attackerId != currentUserId && _claimGoalballAudioEvent(audioKey)) {
          // **لحظة بدء عمريْ الرمية ونافذة التوقّع معاً.**
          //
          // تُكتب **قبل** تشغيل الصوت: `playGoalballThrow` دالة غير متزامنة
          // وتُنتظر، فقد يمرّ زمن قبل أن يسمع اللاعب أول نبضة، فتأخير الكتابة
          // بعده كان يقصّر النافذة عن حقّها. واللحظة هنا هي **بداية صوت الكرة
          // على الجهاز** — وهو ما يهمّ، لأن الخادم يقيس من لحظة إرساله وفرق
          // زمن الشبكة يجب ألا يُخصم من نافذة اللاعب.
          _goalballThrowAnnouncedAt = DateTime.now().millisecondsSinceEpoch;
          _goalballThrowIntervalMs = intervalMs;
          await ref
              .read(audioFeedbackProvider)
              .playGoalballThrow(fallbackSound: sound, intervalMs: intervalMs);
        }
        break;
      case 'blocked':
        _preparedGoalballRoundKey = null;
        _activeGoalballThrowKey = null;
        if (!_claimGoalballAudioEvent(
          _goalballResolutionAudioKey(event, match, 'blocked'),
        )) {
          break;
        }
        final audio = ref.read(audioFeedbackProvider);
        final resolutionStartAt = audio.goalballResolutionStartAt();
        _goalballEffectPrepareReadyAt = 0;
        _goalballEffectThrowReadyAt = resolutionStartAt + _goalballBlockSoundMs;
        unawaited(audio.playGoalballResolution(AppSound.goalballBlock));
        break;
      case 'goal':
        _preparedGoalballRoundKey = null;
        _activeGoalballThrowKey = null;
        if (!_claimGoalballAudioEvent(
          _goalballResolutionAudioKey(event, match, 'goal'),
        )) {
          break;
        }
        final audio = ref.read(audioFeedbackProvider);
        final resolutionStartAt = audio.goalballResolutionStartAt();
        _goalballEffectPrepareReadyAt = resolutionStartAt;
        _goalballEffectThrowReadyAt = resolutionStartAt + _goalballGoalSoundMs;
        unawaited(audio.playGoalballResolution(AppSound.goalballGoal));
        // النتيجة كانت لا تُعلَن إطلاقاً في نمط الخمسة أهداف (liveRegion مفعّل
        // للأهداف الحرة فقط)، فيُنهي اللاعب مباراة كاملة دون أن يعرف نتيجتها.
        // ننطقها بعد انتهاء صوت الهدف مباشرة حتى لا تتراكب مع المؤثرات.
        final scoredMatch = match;
        if (scoredMatch != null) {
          final delay =
              _goalballEffectThrowReadyAt -
              DateTime.now().millisecondsSinceEpoch;
          Timer(
            Duration(
              milliseconds: delay.clamp(0, _goalballMaxThrowDeferralMs),
            ),
            () {
              if (!mounted) return;
              final live =
                  ref.read(goalballLiveClientProvider).current ?? scoredMatch;
              _announceGoalball(_goalballScoreText(live), critical: true);
            },
          );
        }
        break;
      case 'teamDuelSwitched':
        _preparedGoalballRoundKey = null;
        _activeGoalballThrowKey = null;
        final pOne = event.data['playerOneName'] as String? ?? '';
        final pTwo = event.data['playerTwoName'] as String? ?? '';
        // أجّل نغمة تبديل الدور حتى لا تقطع صوت الصد أو الهدف الجاري.
        final switchDelay = _goalballEffectThrowReadyAt >
                DateTime.now().millisecondsSinceEpoch
            ? _goalballEffectThrowReadyAt -
                DateTime.now().millisecondsSinceEpoch
            : 0;
        Timer(Duration(milliseconds: switchDelay.clamp(0, _goalballMaxThrowDeferralMs)), () {
          if (!mounted) return;
          if (pOne.isNotEmpty && pTwo.isNotEmpty) {
            _announceGoalball(
              s.text('تبديل الدور: الآن {playerOne} ضد {playerTwo}.', {
                'playerOne': pOne,
                'playerTwo': pTwo,
              }),
              critical: true,
            );
          }
          final holderIdDelayed =
              (event.data['newHolderId'] ?? event.data['holderId']) as String?;
          if (currentUserId != null && holderIdDelayed != null) {
            final audio = ref.read(audioFeedbackProvider);
            if (holderIdDelayed == currentUserId) {
              unawaited(audio.play(AppSound.goalballTurnToThrow));
            } else {
              final pOneId = event.data['playerOneId'] as String?;
              final pTwoId = event.data['playerTwoId'] as String?;
              if (currentUserId == pOneId || currentUserId == pTwoId) {
                unawaited(audio.play(AppSound.goalballTurnToBlock));
              }
            }
          }
        });
        break;
      case 'finished':
        _preparedGoalballRoundKey = null;
        _activeGoalballThrowKey = null;
        _syncGameActive(false);
        final currentMatch = match ??
            (event.data['match'] is Map
                ? GoalballMatch.fromData(
                    roomId: widget.roomId,
                    data: Map<String, dynamic>.from(event.data['match'] as Map),
                    createdAt: DateTime.now().toUtc(),
                  )
                : null);
        if (currentUserId == null) return;
        final isDraw =
            event.data['isDraw'] == true || (currentMatch?.isDraw ?? false);
        final winnerId =
            event.data['winnerId'] as String? ?? currentMatch?.winnerId;

        final audio = ref.read(audioFeedbackProvider);
        if (isDraw) {
          await audio.play(AppSound.gameStopped);
          _announceGoalball(
            s.text('انتهت المباراة بالتعادل.'),
            critical: true,
          );
        } else {
          final isMyTeamWin =
              currentMatch != null && currentMatch.isWinner(currentUserId);
          final won =
              isMyTeamWin || (winnerId != null && winnerId == currentUserId);
          await audio.play(won ? AppSound.gameWin : AppSound.gameLoss);
          // مؤثر هتاف الجمهور لإعطاء أجواء ملعب حماسية عند انتهاء المباراة بفوز.
          unawaited(audio.play(AppSound.goalballCrowd));
          if (currentMatch != null && currentMatch.isPlayer(currentUserId)) {
            _announceGoalball(
              s.text(
                won ? 'مبروك الفوز' : 'حظ موفق في المرة القادمة',
              ),
              critical: true,
            );
          } else {
            if (currentMatch != null && currentMatch.isTeamMode) {
              final winningTeamName = currentMatch.playerOneWon
                  ? currentMatch.teamANames.join(' و ')
                  : currentMatch.teamBNames.join(' و ');
              if (winningTeamName.isNotEmpty) {
                _announceGoalball(
                  s.text('انتهت المباراة بفوز فريق {name}.', {
                    'name': winningTeamName,
                  }),
                  critical: true,
                );
              }
            } else {
              final winnerName = winnerId == currentMatch?.playerOneId
                  ? currentMatch?.playerOneName
                  : winnerId == currentMatch?.playerTwoId
                      ? currentMatch?.playerTwoName
                      : '';
              if (winnerName != null && winnerName.isNotEmpty) {
                _announceGoalball(
                  s.text('انتهت المباراة بفوز {name}.', {
                    'name': winnerName,
                  }),
                  critical: true,
                );
              }
            }
          }
        }

        if (currentMatch != null &&
            currentMatch.isPlayer(currentUserId) &&
            mounted) {
          await _showGoalballResult(currentMatch, currentUserId);
        }
        break;
      case 'playerReplaced':
        _announceGoalball(
          s.text(
            'تم استبدال اللاعب {outgoing} بالعضو {incoming}.',
            {
              // **الاسم من الخادم، والمعرّف احتياطاً فقط:** كانت الجملة
              // تقرأ `outgoingPlayerId` — فيسمع المستخدم معرّف Firebase خاماً
              // (‎`Xk29f…`‎) بدل «سعد». والاسم يُرسَل الآن في الحدث نفسه.
              'outgoing':
                  event.data['outgoingPlayerName'] as String? ??
                  event.data['outgoingPlayerId'] as String? ??
                  '',
              'incoming':
                  event.data['incomingPlayerName'] as String? ??
                  event.data['incomingPlayerId'] as String? ??
                  '',
            },
          ),
        );
        break;
      case 'botAdded':
        await ref.read(audioFeedbackProvider).play(AppSound.roomMemberJoined);
        _announceGoalball(
          s.text('تمت إضافة البوت {name} إلى الغرفة.', {
            'name': _botNameFromEvent(event),
          }),
        );
        break;
      case 'botKicked':
        await ref.read(audioFeedbackProvider).play(AppSound.roomMemberKicked);
        _announceGoalball(
          s.text('تم طرد البوت {name} من الغرفة.', {
            'name': _botNameFromEvent(event),
          }),
        );
        break;
      case 'botRoomBanned':
        await ref.read(audioFeedbackProvider).play(AppSound.roomMemberBanned);
        _announceGoalball(
          s.text('تم حظر البوت {name} من هذه الغرفة.', {
            'name': _botNameFromEvent(event),
          }),
        );
        break;
      case 'botRoomUnbanned':
        _announceGoalball(
          s.text('تم فك حظر البوت {name} من هذه الغرفة.', {
            'name': _botNameFromEvent(event),
          }),
        );
        break;
      case 'botTookFirstSide':
        _announceGoalball(
          s.text('استلم البوت الجهة الأولى بعد انقطاع اتصال اللاعب.'),
        );
        break;
      case 'snapshot':
        // اللقطة تصل عند **كل** اتصال (أولاً وعند إعادة الاتصال) — انظر
        // `this.send(server, { type: 'snapshot', … })` في `goalball_match.js`.
        //
        // كانت مُهمَلة تماماً: لا فرع لها ولا `default:`، فتمرّ بلا أثر. وهذا
        // يُنتج **نفس عطل «المباراة الثانية تعلق»** بمسار آخر: لاعب ينقطع
        // اتصاله لحظة ثم يعود فيجد اللقطة تحمل مباراة جديدة (جولة 1 وحامل كرة
        // جديد) بينما أقفاله المحلية من المباراة السابقة ما زالت قائمة، فيُسقَط
        // تحضيره ورميه بصمت بلا أي رسالة.
        //
        // **التصفير هنا مشروط بالوضع الخادمي لا بالحدث:** نُصفّر فقط إذا لم
        // تكن هناك رمية في الهواء، لأن اللقطة قد تصل *أثناء* رمية جارية (إعادة
        // اتصال المدافع) فتصفير `_preparedGoalballRoundKey` حينها مقبول، لكن
        // تصفير حالة الرمية النشطة يُفسد مؤقت المؤثر الصوتي الجاري.
        final snapshotMatch = match;
        if (snapshotMatch == null || snapshotMatch.direction == null) {
          _resetGoalballGestureState();
        }
        break;
      case 'defend_rejected':
        break;
      case 'missed_defense':
        _announceGoalball(
          s.text('صد في اتجاه غير صحيح.'),
          critical: true,
        );
        break;
      // **النغمة من طبقة المنصّة وحدها.** تشغيلها هنا يجعل **نغمتين لانقطاع
      // واحد** (نغمة المنصّة + نغمة اللعبة) — وهو ما أُزيل. والنطق يبقى: هو
      // الذي يميّز «خادم اللعبة» عن «الغرفة».
      //
      // **والتعليق فوق `case` لا تحته — عن قصد.** يزرع
      // `tool/falsify_connection_contract.py` النغمة **بين سطر الحالة وسطر
      // النطق** ليتأكّد أن الحارس يصرخ. فأي سطر يدخل بينهما يُعطّل الزرع،
      // ويصير الحارس **بلا أسنان** بلا أن يدري أحد — وقد وقع ذلك فعلاً في
      // أول كتابة لهذا التعديل، وكشفه تشغيل المكذِّب لا القراءة.
      case 'connectionRestored':
        _announceGoalball(
          s.text('عاد الاتصال بخادم اللعبة.'),
          critical: true,
        );
        break;
      case 'connectionError':
        _announceGoalball(
          s.text('تعذر الاتصال بخادم اللعبة، جارٍ المحاولة...'),
          critical: true,
        );
        break;
      case 'connectionFailed':
        _announceGoalball(
          s.text(
            'فشل الاتصال بخادم اللعبة. أعد المحاولة من إجراءات الغرفة.',
          ),
          critical: true,
        );
        break;
      case 'error':
        _activeGoalballThrowKey = null;
        _announceGoalball(
          s.errorText(_goalballErrorMessage(event.data['code'] as String?)),
          critical: true,
        );
        break;
      default:
        // أحداث معلوماتية لا تحتاج إجراءً في واجهة اللعب: `presence` تخصّ لوحة
        // المشاركين، و`invalidServerMessage`/`unknown` أخطاء بروتوكول لا يستطيع
        // اللاعب فعل شيء حيالها. وجود الفرع **مقصود** كي لا يبدو أي حدث جديد
        // (يُضيفه الخادم لاحقاً) كأنه مُعالَج بينما هو مُهمَل — وهو بالضبط
        // العطل الذي كلّفنا `snapshot`.
        break;
    }
  }

  int _goalballRoundFromEvent(GoalballLiveEvent event, GoalballMatch? match) {
    final rawMatch = event.data['match'];
    if (rawMatch is Map) {
      final round = rawMatch['round'];
      if (round is num) return round.toInt();
    }
    return match?.round ?? 0;
  }

  String _goalballResolutionAudioKey(
    GoalballLiveEvent event,
    GoalballMatch? match,
    String type,
  ) {
    final actorId =
        event.data['by'] as String? ??
        event.data['scorerId'] as String? ??
        event.data['attackerId'] as String? ??
        '';
    return '$type:${_goalballRoundFromEvent(event, match)}:$actorId';
  }

  bool _claimGoalballAudioEvent(String key) {
    if (key.endsWith(':')) return false;
    if (!_playedGoalballAudioEventKeys.add(key)) return false;
    if (_playedGoalballAudioEventKeys.length > 512) {
      _playedGoalballAudioEventKeys.remove(_playedGoalballAudioEventKeys.first);
    }
    return true;
  }

  String _botNameFromEvent(GoalballLiveEvent event) {
    final rawBot = event.data['bot'];
    if (rawBot is Map) {
      return rawBot['displayName'] as String? ?? 'بوت@bot';
    }
    return 'بوت@bot';
  }

  /// الاتجاه المتوقّع على المدافع الآن — **مرآة** `expectedDefenseGesture()`
  /// في `agora_token_worker/src/goalball_match.js`.
  ///
  /// **لماذا نكرّره في العميل؟** لا لنحكم على الصدّ — الخادم وحده يفعل — بل
  /// لأن الخادم يقارن الإيماءة بالاتجاه المتوقّع، فلو قرأ العميل **محور**
  /// الإيماءة خطأً على إيماءة صحيحة رُفض الصدّ بسبب انحراف إصبع لا بسبب خطأ
  /// لاعب. التوقّع يُمرَّر إلى طبقة الإيماءات **لحلّ التباس المحور فقط**،
  /// والقيمة المُرسَلة تبقى الإيماءة نفسها بلا تحويل.
  ///
  /// **تفصيل يجب أن يبقى مطابقاً للخادم:** جهة رمية الوسط تُشتق من **المهاجم**
  /// لا من المدافع (`attackerId === playerOne ? 'left' : 'right'`). وحامل الكرة
  /// أثناء الرمية الجارية هو المهاجم نفسه — الخادم لا ينقل الكرة إلى المدافع
  /// إلا عند حسم الجولة (`resolveBlock`/`scoreGoal`). فاشتقاقها من
  /// `ballHolderId` مطابق لاشتقاقها من `attackerId` بلا حاجة إلى حقل جديد.
  /// الجهة المشتركة في نمط «اللعب في نفس الجهة»: `'right'` أو `'left'`، أو
  /// `null` في النمط القياسي. النمط القياسي يشتقّ الجهة من هوية المهاجم؛ ونمط
  /// الجهة الواحدة يثبّتها للاعبَين معاً — وهو ما يحمله `orientation` من الخادم.
  String? _goalballSharedSide(GoalballMatch match) {
    if (match.orientation == 'sameRight') return 'right';
    if (match.orientation == 'sameLeft') return 'left';
    return null;
  }

  /// عكس الجهة — إيماءة الرمية الوسطى والصدّ المتوقّع كلتاهما عكس جهة التحضير.
  String _goalballOppositeSide(String side) => side == 'right' ? 'left' : 'right';

  /// إيماءة الرمية الوسطى: عكس جهة التحضير. في النمط القياسي تُشتقّ من هوية
  /// الرامي، وفي نمط الجهة الواحدة من الجهة المشتركة.
  String _goalballCenterThrowGesture(GoalballMatch match, String userId) {
    final sharedSide = _goalballSharedSide(match);
    if (sharedSide != null) return _goalballOppositeSide(sharedSide);
    final isTeamA = match.isTeamMode
        ? match.teamAIds.contains(userId)
        : userId == match.playerOneId;
    return isTeamA ? 'right' : 'left';
  }

  String? _expectedGoalballDefenseDirection(String userId) {
    final match = ref.read(goalballLiveClientProvider).current;
    if (match == null || !match.isRunning) return null;
    final direction = match.direction;
    // لا رمية في الهواء ⇒ لا اتجاه متوقّع، والمحور الغالب وحده يحكم.
    if (direction == null) return null;
    // الكرة بيد اللاعب ⇒ هو المهاجم لا المدافع ⇒ لا توقّع عليه.
    if (match.ballHolderId == userId) return null;
    switch (direction) {
      case GoalballDirection.up:
        return 'up';
      case GoalballDirection.down:
        return 'down';
      case GoalballDirection.center:
        // في نمط الجهة الواحدة يحكم `orientation` لا هوية المهاجم. والخادم
        // (`expectedDefenseGesture`) يطلب **عكس** الجهة المشتركة، فيجب أن
        // تطابق التلميحة ما يقبله الخادم — وإلا صار كل صدّ `missed_defense`.
        final sharedSide = _goalballSharedSide(match);
        if (sharedSide != null) return _goalballOppositeSide(sharedSide);
        final holderIsTeamA = match.isTeamMode
            ? match.teamAIds.contains(match.ballHolderId)
            : match.ballHolderId == match.playerOneId;
        return holderIsTeamA ? 'left' : 'right';
    }
  }

  String _goalballErrorMessage(String? code) => switch (code) {
    // أخطاء البروتوكول العامة. كان غيابها يُسقط الرسالة إلى النص العام
    // «تعذر إكمال العملية» بلا أي دلالة — وهذا بالضبط ما جعل صدّاً متأخراً
    // يبدو كأن الخادم «منع الصدّ».
    'server_error' => 'تعذر تنفيذ الطلب على الخادم. أعد المحاولة بعد لحظات.',
    'not_allowed' => 'لا يمكنك تنفيذ هذا الإجراء الآن.',
    'invalid_direction' => 'اتجاه الرمية غير معروف.',
    'not_your_turn' => 'ليس دورك.',
    'invalid_message' => 'تعذر قراءة الطلب المرسل إلى خادم اللعبة.',
    'unknown_command' => 'طلب غير معروف لخادم اللعبة.',
    'replacement_not_safe_now' =>
      'لا يمكن الاستبدال أثناء تنفيذ حركة أو مؤثر حالي.',
    'replacement_not_connected' => 'يجب أن يكون العضو البديل متصلًا حاليًا.',
    'replacement_not_eligible' ||
    'player_not_in_match' => 'العضو البديل غير مؤهل أو أصبح متفرجًا.',
    'match_not_running' => 'لا توجد مباراة قابلة للاستبدال.',
    // كان غائباً، فسقط الرمز إلى «تعذر إكمال العملية» بلا دلالة. ولم يكن
    // يُلمس لأن «أهداف حرة» لم تكن قابلة للاختيار أصلاً — فصار الآن مساراً
    // حيّاً يبلغه من كتب مدّة خارج 1..30.
    'invalid_free_goal_duration' =>
      'مدة الأهداف الحرة من 1 إلى 30 دقيقة.',
    'one_human_and_bot_required' =>
      'عند وجود بوت، يجب أن يبقى لاعب بشري واحد نشط فقط قبل بدء المباراة.',
    'cannot_add_bot_during_match' => 'لا يمكن إضافة بوت أثناء المباراة.',
    'bot_already_present' => 'يوجد بوت بالفعل في هذه الغرفة.',
    'no_available_bot' => 'لا توجد بوتات متاحة لهذه الغرفة.',
    _ => 'تعذر إكمال العملية. حاول مرة أخرى.',
  };

  void _handleGoalballGesture(
    GoalballMatch? match,
    String userId,
    String gesture,
  ) {
    if (match == null || !match.isRunning) return;
    final client = ref.read(goalballLiveClientProvider);
    final now = DateTime.now().millisecondsSinceEpoch;
    // الرمية في الهواء: المهاجم لا يفعل شيئاً، والمدافع وحده هو من يصد.
    if (match.direction != null) {
      final isDefender = match.ballHolderId == match.playerOneId
          ? userId == match.playerTwoId
          : userId == match.playerOneId;
      if (isDefender) _sendGoalballDefense(client, gesture);
      return;
    }
    if (match.ballHolderId == userId) {
      final preparationKey = '${match.round}-$userId';
      if (_activeGoalballThrowKey == preparationKey) return;
      if (now < _goalballEffectThrowReadyAt) {
        final remaining = _goalballEffectThrowReadyAt - now;
        // التأجيل يغطي أطول مؤثر حسم (الهدف 888ms) بدل مدة الصد وحدها. كان كل
        // ما يزيد عن 385ms يُسقَط بصمت: يرمي اللاعب فلا يحدث شيء ولا يسمع أي
        // تفسير، ويظن أن اللعبة تعطّلت.
        if (remaining > 0 && remaining <= _goalballMaxThrowDeferralMs) {
          Timer(Duration(milliseconds: remaining), () {
            if (!mounted) return;
            _handleGoalballGesture(
              ref.read(goalballLiveClientProvider).current ?? match,
              userId,
              gesture,
            );
          });
        }
        return;
      }
      // التحضير إلزامي: لا يمكن الرمي ما لم يكن اللاعب قد قام بالتحضير أولاً في هذه الجولة
      if (_preparedGoalballRoundKey != preparationKey) {
        return;
      }
      final liveMatch = ref.read(goalballLiveClientProvider).current ?? match;
      GoalballDirection? direction;
      AppSound sound = AppSound.goalballThrowCenter;
      String audioDirection = '';
      if (gesture == 'up') {
        direction = GoalballDirection.up;
        sound = AppSound.goalballThrowUp;
        audioDirection = 'up';
      } else if (gesture == 'down') {
        direction = GoalballDirection.down;
        sound = AppSound.goalballThrowDown;
        audioDirection = 'down';
      } else if (gesture ==
          _goalballCenterThrowGesture(liveMatch, userId)) {
        direction = GoalballDirection.center;
        sound = AppSound.goalballThrowCenter;
        audioDirection = 'center';
      }
      if (direction == null) return;
      _activeGoalballThrowKey = preparationKey;
      // الإرسال أولاً ثم الصوت. كان الصوت يُشغَّل قبل الإرسال، فإذا فشلت الكتابة
      // في المقبس سمع اللاعب رمية كاملة لم يصل الخادم منها شيء، وبقيت الجولة
      // متجمّدة بلا أي تفسير مسموع.
      try {
        client.throwBall(direction);
      } on GoalballLiveException catch (error) {
        _activeGoalballThrowKey = null;
        _announceGoalball(
          AppStrings.of(context).errorText(error.message),
          critical: true,
        );
        return;
      }
      _claimGoalballAudioEvent(
        'thrown:${liveMatch.round}:$userId:$audioDirection',
      );
      _playLocalGoalballThrow(liveMatch, sound);
      Timer(const Duration(milliseconds: 750), () {
        if (!mounted) return;
        if (_activeGoalballThrowKey != preparationKey) return;
        final live = ref.read(goalballLiveClientProvider).current;
        if (live?.direction == null) _activeGoalballThrowKey = null;
      });
      return;
    }
  }

  /// الصد لا يستحق تعطيل اللعب إذا فشلت كتابة المقبس، لكن اللاعب يجب أن يعرف
  /// أن صدّه لم يُرسل بدل أن يظن أن الخادم رفضه.
  void _sendGoalballDefense(GoalballLiveClient client, String gesture) {
    try {
      client.defend(gesture);
    } on GoalballLiveException catch (error) {
      _announceGoalball(
        AppStrings.of(context).errorText(error.message),
        critical: true,
      );
    }
  }

  bool _handleGoalballPrepareTouch(
    GoalballMatch? match,
    String userId,
    String swipeDirection,
  ) {
    final liveMatch = ref.read(goalballLiveClientProvider).current ?? match;
    if (liveMatch == null || !liveMatch.isRunning || liveMatch.direction != null) {
      return false;
    }
    if (liveMatch.ballHolderId != userId) return false;
    if (DateTime.now().millisecondsSinceEpoch < _goalballEffectPrepareReadyAt) {
      return false;
    }
    final preparationKey = '${liveMatch.round}-$userId';
    if (_preparedGoalballRoundKey == preparationKey) return false;
    // في نمط الجهة الواحدة تُثبَّت جهة التحضير للاعبَين معاً. وكان الموضع
    // يشتقّها من الهوية دائماً، فيرفض إيماءة اللاعب الثاني محلياً قبل أن
    // تُرسَل — أي أن الميزة كانت معطوبة من طرف العميل أيضاً، لا من
    // الخادم وحده.
    final sharedSide = _goalballSharedSide(liveMatch);
    final isTeamA = liveMatch.isTeamMode
        ? liveMatch.teamAIds.contains(userId)
        : userId == liveMatch.playerOneId;
    final requiredDirection =
        sharedSide ?? (isTeamA ? 'left' : 'right');
    if (swipeDirection != requiredDirection) return false;

    _preparedGoalballRoundKey = preparationKey;
    // إن جاء التحضير والرمي في تتابع سريع، اضبط throwReadyAt محلياً ليتطابق
    // مع الخادم (الذي يضبطه على Date.now() + 330) حتى لا يبدأ المدافع سماع
    // صوت الكرة قبل أن يبدأ الخادم throwDeadline.
    _goalballEffectThrowReadyAt = math.max(
      _goalballEffectThrowReadyAt,
      DateTime.now().millisecondsSinceEpoch + 330,
    );
    if (_claimGoalballAudioEvent('prepared:${liveMatch.round}:$userId')) {
      unawaited(ref.read(audioFeedbackProvider).playGoalballPrepare());
    }
    try {
      ref.read(goalballLiveClientProvider).prepare();
    } on GoalballLiveException catch (error) {
      // التحضير لم يصل الخادم؛ نُبقي القفل المحلي كي لا يتكرر الصوت، لكن نُعلم
      // اللاعب بدل أن يفشل التحضير بصمت.
      _announceGoalball(
        AppStrings.of(context).errorText(error.message),
        critical: true,
      );
    }
    return true;
  }

  /// تعامل لوحة المفاتيح الخارجية في كرة الهدف بالاتساق ذاته مع اللمس:
  /// التحضير بسهم جهتك عند حمل الكرة، ثم الرمي بالأعلى/الأسفل/الجهة المعاكسة،
  /// والصد الفوري بأي من الأسهم الأربعة أثناء طيران الكرة.
  void _handleGoalballArrowKey(
    GoalballMatch? match,
    String userId,
    String direction,
  ) {
    if (match == null || !match.isRunning || !match.isPlayer(userId)) return;
    if ((direction == 'left' || direction == 'right') &&
        _handleGoalballPrepareTouch(match, userId, direction)) {
      return;
    }
    _handleGoalballGesture(match, userId, direction);
  }

  void _playLocalGoalballThrow(GoalballMatch match, AppSound sound) {
    final liveInterval =
        ref.read(goalballLiveClientProvider).current?.ballSoundIntervalMs;
    unawaited(
      ref
          .read(audioFeedbackProvider)
          .playGoalballThrow(
            fallbackSound: sound,
            intervalMs: liveInterval ?? match.ballSoundIntervalMs,
          ),
    );
  }

  Future<void> _showGoalballResult(
    GoalballMatch match,
    String currentUserId,
  ) async {
    final won = match.isWinner(currentUserId) || match.winnerId == currentUserId;
    await showGamePlanetDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          AppStrings.of(context).text(
            match.isDraw
                ? 'تعادل، أحسنت'
                : won
                ? 'مبروك الفوز'
                : 'حظ موفق في المرة القادمة',
          ),
        ),
        content: Text(_goalballResultScoreText(match)),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(AppStrings.of(context).text('إغلاق')),
          ),
        ],
      ),
    );
  }

  String _goalballScoreText(GoalballMatch match) {
    final playerOneDisplay = match.isTeamMode && match.teamANames.isNotEmpty
        ? match.teamANames.join(' و ')
        : match.playerOneName;
    final playerTwoDisplay = match.isTeamMode && match.teamBNames.isNotEmpty
        ? match.teamBNames.join(' و ')
        : match.playerTwoName;
    final values = {
      'playerOne': playerOneDisplay,
      'scoreOne': match.playerOneScore,
      'playerTwo': playerTwoDisplay,
      'scoreTwo': match.playerTwoScore,
    };
    if (match.isFreeGoals) {
      return AppStrings.of(context).text(
        '{playerOne} {scoreOne}، {playerTwo} {scoreTwo}، الدقائق المتبقية {minutes}.',
        {...values, 'minutes': match.remainingMinutes(DateTime.now())},
      );
    }
    return AppStrings.of(context).text(
      '{playerOne} {scoreOne}، {playerTwo} {scoreTwo}، النتيجة النهائية {targetScore}.',
      {...values, 'targetScore': match.targetScore},
    );
  }

  String _goalballResultScoreText(GoalballMatch match) {
    String base;
    if (match.isFreeGoals) {
      final playerOneDisplay = match.isTeamMode && match.teamANames.isNotEmpty
          ? match.teamANames.join(' و ')
          : match.playerOneName;
      final playerTwoDisplay = match.isTeamMode && match.teamBNames.isNotEmpty
          ? match.teamBNames.join(' و ')
          : match.playerTwoName;
      base = AppStrings.of(context)
          .text('{playerOne} {scoreOne}، {playerTwo} {scoreTwo}.', {
        'playerOne': playerOneDisplay,
        'scoreOne': match.playerOneScore,
        'playerTwo': playerTwoDisplay,
        'scoreTwo': match.playerTwoScore,
      });
    } else {
      base = _goalballScoreText(match);
    }
    // أضف إحصائية الجولات وأطول سلسلة صدّات إن وُجدت.
    if (match.maxBlockStreak > 0) {
      base += ' ';
      base += AppStrings.of(context).text(
        'عدد الجولات {rounds}، أطول سلسلة صدّات {streak}.',
        {
          'rounds': match.round,
          'streak': match.maxBlockStreak,
        },
      );
    }
    return base;
  }

  Future<void> _startGoalball(BuildContext context, Room room) async {
    final selection = await _chooseGoalballStart(context, room);
    if (selection == null || !mounted || !context.mounted) return;
    await ref
        .read(goalballLiveClientProvider)
        .start(
          room: room,
          languageCode: Localizations.localeOf(context).languageCode,
          gameMode: selection.mode,
          durationMinutes: selection.durationMinutes,
          orientation: selection.orientation ?? 'standard',
          teamMateId: selection.teamMateId,
          targetScore: selection.targetScore ?? 5,
        );
  }

  /// اسم الزميل المختار — من قائمة **البشر المؤهّلين** وحدها.
  ///
  /// كان السطر في شاشة البدء يستعمل
  /// `otherMembers.firstWhere(..., orElse: () => room.members.first)`، فإذا
  /// غادر الزميل المحفوظ الغرفة عُرض **أول عضوية في الغرفة** — وقد تكون اللاعب
  /// نفسه أو متفرّجاً — فيقرأ الكفيف **اسماً خطأً** بثقة تامة، ثم يُرسل معرّف
  /// لا وجود له فيُهمله الخادم فتبدأ مباراة عادية بصمت.
  ///
  /// ولا `orElse` هنا: الغياب يعني «لم يتم الاختيار» — لا «أول عضو».
  String _goalballTeamMateLabel(
    List<RoomMember> candidates,
    String? id,
    String fallback,
  ) {
    if (id == null) return fallback;
    for (final member in candidates) {
      if (member.userId == id) return member.displayName;
    }
    return fallback;
  }

  int? _parseArabicOrWesternInt(String raw) {
    if (raw.trim().isEmpty) return null;
    const arabicIndic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    const persian = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
    var s = raw.trim();
    for (int i = 0; i < 10; i++) {
      s = s.replaceAll(arabicIndic[i], '$i');
      s = s.replaceAll(persian[i], '$i');
    }
    return int.tryParse(s);
  }

  Future<_GoalballStartSelection?> _chooseGoalballStart(BuildContext context, Room room) async {
    final prefs = await SharedPreferences.getInstance();
    bool isSameSide = prefs.getBool('goalball_same_side') ?? false;
    // **قيمة مخزَّنة غير معروفة تُصحَّح.** بلا هذا يبقى الراديو بلا تحديد
    // ويُرسل النصّ الغريب إلى الخادم كما هو، فيسقط للقاعدة القياسية **بصمت**.
    String selectedSide =
        prefs.getString('goalball_same_side_direction') ?? 'sameRight';
    if (selectedSide != 'sameRight' && selectedSide != 'sameLeft') {
      selectedSide = 'sameRight';
    }
    // **النمط يُقرأ ويُحفظ — وهذا كان العطل الأكبر.** كان `selectedMode`
    // يُعرَّف `normal` ولا يُسند إليه شيء أبداً في الملف كله، فكان `freeGoals`
    // **غير قابل للوصول**: تُجمع الدقائق ثم تُرمى، ويختم الخادم مباراة عادية.
    // والعنوان الفرعي يقرأ `selectedMode == normal` فيصدق دائماً — فلا يشكو
    // العطل من نفسه، ولا يراه حارس. وهذا نظير «نجاح كاذب» بعينه.
    GoalballGameMode selectedMode =
        prefs.getString('goalball_game_mode') == 'freeGoals'
            ? GoalballGameMode.freeGoals
            : GoalballGameMode.normal;
    final storedMinutes = prefs.getInt('goalball_free_goals_minutes');
    int freeGoalsMinutes =
        (storedMinutes != null && storedMinutes > 0)
            ? storedMinutes.clamp(1, 30)
            : 3;
    final minutesController = TextEditingController(text: '$freeGoalsMinutes');
    // سقف الأهداف في النمط العادي: الخيارات السريعة ٣ · ٥ · ٧ · ١٠.
    // الافتراضي ٥ متوافق مع ثابت الخادم `targetScore`.
    final storedTargetScore = prefs.getInt('goalball_target_score');
    int selectedTargetScore = (storedTargetScore != null && storedTargetScore >= 1 && storedTargetScore <= 20)
        ? storedTargetScore
        : 5;
    bool isTeamMode = prefs.getBool('goalball_team_mode') ?? false;
    String? selectedTeamMateId = prefs.getString('goalball_team_mate_id');

    final userId = ref.read(authControllerProvider).user?.id;
    final otherMembers = room.members
        .where((m) => !m.isBot && !m.isListener && m.userId != userId && m.roomConnectionStatus == RoomConnectionStatus.connected)
        .toList();
    // **الزميل المحفوظ إن غادر الغرفة يُلغى.** بلا هذا يعرض السطر اسم
    // `room.members.first` — وقد يكون اللاعب نفسه أو متفرّجاً — فيكون **اسماً
    // خطأً**؛ ثم يُرسل معرّفه القديم فيُهمله الخادم فتبدأ مباراة عادية بصمت.
    if (selectedTeamMateId != null &&
        !otherMembers.any((m) => m.userId == selectedTeamMateId)) {
      selectedTeamMateId = null;
    }
    // **البشر وحدهم — لا كل الأعضاء.** القاعدة التي يحرسها الخادم
    // (`players.length === 4`) تعدّ البشر، والبوت عضو في `room.members`.
    // فعدّ الأعضاء كان يجيز «وضع الفرق» في غرف لا يمكن أن تعمل:
    // لاعبان + بوتان ⇒ الخادم لا يفعّله فتبدأ مباراة عادية **بلا أي رسالة**،
    // وثلاثة + بوت ⇒ يُفعَّل ثم يرفضه العميل فيتأخّر الإخبار.
    // و`otherMembers` أعلاه يستثني البوتات وهذا لم يكن — فتباعد المُحمَّلان
    // على المجموعة نفسها.
    final humanPlayers = room.members
        .where((m) =>
            !m.isListener &&
            !m.isBot &&
            m.roomConnectionStatus == RoomConnectionStatus.connected)
        .length;

    int pageIndex = 0;

    _GoalballStartSelection? selection;
    if (!context.mounted) return null;
    try {
      selection = await Navigator.of(context).push<_GoalballStartSelection>(
        MaterialPageRoute(
          fullscreenDialog: true,
          builder: (dialogContext) => StatefulBuilder(
            builder: (context, setState) {
              Widget body;

              if (pageIndex == 1) {
                bool commitMinutes({bool showValidationError = true}) {
                  final parsed = _parseArabicOrWesternInt(minutesController.text);
                  if (selectedMode == GoalballGameMode.freeGoals &&
                      parsed != null &&
                      parsed > 30) {
                    if (showValidationError) {
                      final errorMsg =
                          AppStrings.of(context).text('الحد الأقصى هو ثلاثين دقيقة');
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(errorMsg)),
                      );
                      _announceGoalball(errorMsg, critical: true);
                    }
                    return false;
                  }
                  if (parsed != null && parsed > 0) {
                    freeGoalsMinutes = parsed.clamp(1, 30);
                  }
                  minutesController.text = '$freeGoalsMinutes';
                  return true;
                }

                body = Scaffold(
                  appBar: AppBar(
                    title: Text(AppStrings.of(context).text('نمط المباراة')),
                    leading: IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: AppStrings.of(context).text('إغلاق'),
                      onPressed: () => setState(() {
                        if (!commitMinutes(showValidationError: false)) {
                          minutesController.text = '$freeGoalsMinutes';
                        }
                        pageIndex = 0;
                      }),
                    ),
                  ),
                  body: ListView(
                    children: [
                      ListTile(
                        title: Text(AppStrings.of(context).text('خمس أهداف')),
                        trailing: selectedMode == GoalballGameMode.normal
                            ? const Icon(Icons.check)
                            : null,
                        onTap: () => setState(() {
                          selectedMode = GoalballGameMode.normal;
                          pageIndex = 0;
                        }),
                      ),
                      ListTile(
                        title: Text(
                          AppStrings.of(context).text(
                            'أهداف حرة ({minutes} دقائق)',
                            {'minutes': freeGoalsMinutes},
                          ),
                        ),
                        trailing: selectedMode == GoalballGameMode.freeGoals
                            ? const Icon(Icons.check)
                            : null,
                        onTap: () => setState(() {
                          selectedMode = GoalballGameMode.freeGoals;
                          minutesController.text = '$freeGoalsMinutes';
                        }),
                      ),
                      if (selectedMode == GoalballGameMode.freeGoals) ...[
                        const Divider(),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: TextField(
                            controller: minutesController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: AppStrings.of(context).text('عدد الدقائق'),
                              helperText: AppStrings.of(context).text(
                                'مدة الأهداف الحرة من 1 إلى 30 دقيقة.',
                              ),
                              border: const OutlineInputBorder(),
                            ),
                            onChanged: (value) {
                              final parsed = _parseArabicOrWesternInt(value);
                              if (parsed != null && parsed > 0 && parsed <= 30) {
                                freeGoalsMinutes = parsed;
                              }
                            },
                            onSubmitted: (value) {
                              if (!commitMinutes()) return;
                              setState(() {
                                pageIndex = 0;
                              });
                            },
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: FilledButton(
                          onPressed: () {
                            if (!commitMinutes()) return;
                            setState(() {
                              pageIndex = 0;
                            });
                          },
                          child: Text(AppStrings.of(context).text('موافق')),
                        ),
                      ),
                    ],
                  ),
                );
              } else if (pageIndex == 3) {
                body = Scaffold(
                  appBar: AppBar(
                    title: Text(AppStrings.of(context).text('اختر زميلك في الفريق')),
                    leading: IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: AppStrings.of(context).text('إغلاق'),
                      onPressed: () => setState(() => pageIndex = 0),
                    ),
                  ),
                  body: ListView(
                    children: [
                      ListTile(
                        title: Text(AppStrings.of(context).text('لم يتم الاختيار')),
                        onTap: () => setState(() {
                          selectedTeamMateId = null;
                          pageIndex = 0;
                        }),
                      ),
                      for (final member in otherMembers)
                        ListTile(
                          title: Text(member.displayName),
                          trailing: selectedTeamMateId == member.userId ? const Icon(Icons.check) : null,
                          onTap: () => setState(() {
                            selectedTeamMateId = member.userId;
                            pageIndex = 0;
                          }),
                        ),
                    ],
                  ),
                );
              } else {
                body = Scaffold(
                  appBar: AppBar(
                    title: Text(AppStrings.of(context).text('إعدادات المباراة')),
                    leading: IconButton(
                      icon: const Icon(Icons.close),
                      tooltip: AppStrings.of(context).text('إغلاق'),
                      onPressed: () => Navigator.of(dialogContext).pop(),
                    ),
                  ),
                  bottomNavigationBar: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: FilledButton(
                      onPressed: () {
                        // **شرطان لا شرط.** كان يفحص العدد وحده، فيمرّ «وضع الفرق»
                        // بلا زميل مختار: لا يُرسل `teamMateId` فيهمله الخادم
                        // وتبدأ **مباراة عادية بلا أي رسالة**. والعدّ صار للبشر
                        // لا لكل الأعضاء.
                        if (isTeamMode &&
                            (humanPlayers < 4 || selectedTeamMateId == null)) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                AppStrings.of(context).text(
                                  'وضع الفرق يحتاج أربعة لاعبين نشطين وتحديد زميلك.',
                                ),
                              ),
                            ),
                          );
                          return;
                        }
                        prefs.setBool('goalball_same_side', isSameSide);
                        prefs.setString('goalball_same_side_direction', selectedSide);
                        prefs.setString('goalball_game_mode', selectedMode.name);
                        prefs.setInt(
                          'goalball_free_goals_minutes',
                          freeGoalsMinutes,
                        );
                        prefs.setBool('goalball_team_mode', isTeamMode);
                        prefs.setInt('goalball_target_score', selectedTargetScore);
                        // **يُكتب دائماً، لا عند وجود قيمة فقط.** وإلا بقي المعرّف
                        // القديم في التخزين بعد اختيار «لم يتم الاختيار»، فعُرض
                        // اسمه في المرة القادمة وأُرسل معرّف لا وجود له.
                        if (selectedTeamMateId == null) {
                          prefs.remove('goalball_team_mate_id');
                        } else {
                          prefs.setString('goalball_team_mate_id', selectedTeamMateId!);
                        }
                        Navigator.of(dialogContext).pop(
                          _GoalballStartSelection(
                            selectedMode,
                            selectedMode == GoalballGameMode.freeGoals
                                ? freeGoalsMinutes.clamp(1, 30)
                                : null,
                            isSameSide ? selectedSide : 'standard',
                            isTeamMode ? selectedTeamMateId : null,
                            selectedMode == GoalballGameMode.normal
                                ? selectedTargetScore
                                : null,
                          ),
                        );
                      },
                      child: Text(AppStrings.of(context).text('بدء المباراة')),
                    ),
                  ),
                  body: ListView(
                    children: [
                      ListTile(
                        title: Text(AppStrings.of(context).text('نمط المباراة')),
                        subtitle: Text(
                          selectedMode == GoalballGameMode.normal 
                            ? AppStrings.of(context).text(
                                'أول من يصل إلى {n} أهداف',
                                {'n': selectedTargetScore},
                              )
                            : AppStrings.of(context).text('أهداف حرة ({minutes} دقائق)', {'minutes': freeGoalsMinutes})
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => setState(() => pageIndex = 1),
                      ),
                      if (selectedMode == GoalballGameMode.normal) ...[
                        const Divider(),
                        ListTile(
                          title: Text(AppStrings.of(context).text('سقف الأهداف')),
                          subtitle: Text(
                            AppStrings.of(context).text(
                              'أول من يصل إلى {n} أهداف',
                              {'n': selectedTargetScore},
                            ),
                          ),
                        ),
                        Wrap(
                          spacing: 8,
                          children: [3, 5, 7, 10].map((score) {
                            return ChoiceChip(
                              label: Text('$score'),
                              selected: selectedTargetScore == score,
                              onSelected: (selected) {
                                if (selected) {
                                  setState(() => selectedTargetScore = score);
                                }
                              },
            );
                          }).toList(),
                        ),
                      ],
                      const Divider(),
                    CheckboxListTile(
                      title: Text(AppStrings.of(context).text('اللعب في نفس الجهة')),
                      value: isSameSide,
                      onChanged: (val) {
                        setState(() => isSameSide = val ?? false);
                      },
                    ),
                    if (isSameSide) ...[
                      RadioListTile<String>(
                        title: Text(AppStrings.of(context).text('نفس الجهة (اليمنى)')),
                        value: 'sameRight',
                        groupValue: selectedSide,
                        onChanged: (val) => setState(() => selectedSide = val!),
                      ),
                      RadioListTile<String>(
                        title: Text(AppStrings.of(context).text('نفس الجهة (اليسرى)')),
                        value: 'sameLeft',
                        groupValue: selectedSide,
                        onChanged: (val) => setState(() => selectedSide = val!),
                      ),
                    ],
                    const Divider(),
                    CheckboxListTile(
                      title: Text(AppStrings.of(context).text('وضع الفرق (2 ضد 2)')),
                      value: isTeamMode,
                      onChanged: (val) {
                        if (val == true && humanPlayers < 4) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                AppStrings.of(context).text(
                                  'وضع الفرق يحتاج أربعة لاعبين نشطين وتحديد زميلك.',
                                ),
                              ),
                            ),
                          );
                          return;
                        }
                        setState(() => isTeamMode = val ?? false);
                      },
                    ),
                    if (isTeamMode)
                      ListTile(
                        title: Text(AppStrings.of(context).text('زميل الفريق')),
                        // **بلا `orElse: () => room.members.first`.** كان يعرض
                        // أول عضوية في الغرفة — وقد تكون اللاعب نفسه أو
                        // متفرّجاً — فيقرأ الكفيف **اسماً خطأً** بثقة تامة.
                        // والبحث الآن في `otherMembers` (البشر المؤهّلون) وحدها،
                        // وقد نُقّيت قبل بناء الصفحة من زميل غادر الغرفة.
                        subtitle: Text(
                          _goalballTeamMateLabel(
                            otherMembers,
                            selectedTeamMateId,
                            AppStrings.of(context).text('لم يتم الاختيار'),
                          ),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () => setState(() => pageIndex = 3),
                      ),
                  ],
                ),
              );
            }
            return body;
          },
        ),
      ),
    );
    } finally {
      minutesController.dispose();
    }
    return selection;
  }



  Future<void> _showGoalballActions(
    BuildContext context,
    Room room, {
    required String userId,
    required bool isOwner,
    required List<BannedRoomMember> bannedMembers,
    required GoalballMatch? goalballMatch,
    // **كانت تُسقَط هنا:** `_showActions` تملك قائمة الطلبات وتنادي هذه
    // الورقة بلا تمريرها، فلا يظهر «هناك أحد يدق» في غرفة كرة الهدف أبداً.
    List<RoomJoinRequest> pendingRequests = const [],
  }) async {
    final controller = ref.read(roomsControllerProvider.notifier);
    final canManageGame = room.hasGameManagementPermission(userId);
    try {
      await showGamePlanetModalBottomSheet<void>(
        context: context,
        isDismissible: false,
        enableDrag: false,
        showDragHandle: false,
        builder: (sheetContext) {
          _activeActionsSheetContext = sheetContext;
          return SafeArea(
            child: ListView(
              shrinkWrap: true,
              children: [
                ListTile(
                  title: Text(AppStrings.of(context).text('إجراءات الغرفة')),
                  trailing: IconButton(
                    tooltip: AppStrings.of(context).text('إغلاق'),
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    icon: const Icon(Icons.close_outlined),
                  ),
                ),
            ListTile(
              leading: const Icon(Icons.group_outlined),
              title: Text(AppStrings.of(context).text('من في الغرفة')),
              onTap: () {
                Navigator.of(sheetContext).pop();
                _showParticipants(
                  context,
                  room,
                  userId: userId,
                  isOwner: isOwner,
                  bannedMembers: bannedMembers,
                );
              },
            ),
            // «هناك أحد يدق» — بنفس الكتلة المستعملة في الورقة العامة.
            ..._joinRequestTiles(
              context,
              sheetContext,
              room,
              userId,
              isOwner,
              pendingRequests,
            ),
            // التعليمات تَعِد بأن النتيجة تُقرأ من إجراءات الغرفة، لكن الورقة لم
            // تكن تعرضها أصلاً. النتيجة الآن هنا صراحةً ويُمكن نطقها بلمسة.
            Builder(
              builder: (_) {
                final live =
                    ref.read(goalballLiveClientProvider).current ??
                    goalballMatch;
                if (live == null || !live.isLive) {
                  return const SizedBox.shrink();
                }
                final scoreText = _goalballScoreText(live);
                return ListTile(
                  leading: const Icon(Icons.scoreboard_outlined),
                  title: Text(AppStrings.of(context).text('النتيجة')),
                  subtitle: Text(scoreText),
                  onTap: () => _announceGoalball(scoreText, critical: true),
                );
              },
            ),
            if (!ref.read(goalballLiveClientProvider).isConnected)
              ListTile(
                leading: const Icon(Icons.refresh_outlined),
                title: Text(
                  AppStrings.of(context).text('إعادة الاتصال بخادم اللعبة'),
                ),
                onTap: () {
                  ref.read(goalballLiveClientProvider).retryConnection();
                  _announceGoalball(
                    AppStrings.of(
                      context,
                    ).text('جارٍ إعادة الاتصال بخادم اللعبة.'),
                    critical: true,
                  );
                },
              ),
            if (canManageGame && goalballMatch?.isLive == true) ...[
              ListTile(
                leading: const Icon(Icons.stop_circle_outlined),
                title: Text(AppStrings.of(context).text('إيقاف اللعبة')),
                subtitle: Text(AppStrings.of(context).text('إنهاء المباراة الحالية بالكامل')),
                onTap: () async {
                  try {
                    ref.read(goalballLiveClientProvider).stop();
                    _announceGoalball(
                      AppStrings.of(context).text('تم إيقاف اللعبة.'),
                      critical: true,
                    );
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop();
                    }
                  } on GoalballLiveException catch (error) {
                    _announceGoalball(
                      AppStrings.of(context).errorText(error.message),
                      critical: true,
                    );
                  }
                },
              ),
              ListTile(
                leading: Icon(
                  goalballMatch?.isPaused == true
                      ? Icons.play_circle_outline
                      : Icons.pause_circle_outline,
                ),
                title: Text(
                  AppStrings.of(context).text(
                    goalballMatch?.isPaused == true
                        ? 'تشغيل اللعبة'
                        : 'إيقاف اللعبة مؤقتاً',
                  ),
                ),
                subtitle: Text(
                  AppStrings.of(context).text(
                    goalballMatch?.isPaused == true
                        ? 'استئناف المباراة من نفس النتيجة'
                        : 'إيقاف مؤقت للحديث مع الحفاظ على النتيجة',
                  ),
                ),
                onTap: () async {
                  try {
                    if (goalballMatch?.isPaused == true) {
                      ref.read(goalballLiveClientProvider).resume();
                      _announceGoalball(
                        AppStrings.of(context).text('تم استئناف تشغيل اللعبة.'),
                        critical: true,
                      );
                    } else {
                      ref.read(goalballLiveClientProvider).pause();
                      _announceGoalball(
                        AppStrings.of(context).text(
                          'تم إيقاف اللعبة مؤقتاً. يمكنكم التحدث مع بقاء النتيجة.',
                        ),
                        critical: true,
                      );
                    }
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop();
                    }
                  } on GoalballLiveException catch (error) {
                    _announceGoalball(
                      AppStrings.of(context).errorText(error.message),
                      critical: true,
                    );
                  }
                },
              ),
            ] else if (canManageGame)
              ListTile(
                leading: const Icon(Icons.play_circle_outline),
                title: Text(AppStrings.of(context).text('بدء اللعبة')),
                onTap: () async {
                  // يُلتقط النص قبل أول await لتفادي use_build_context_synchronously.
                  final s = AppStrings.of(context);
                  try {
                    await _startGoalball(context, room);
                    if (sheetContext.mounted) {
                      Navigator.of(sheetContext).pop();
                    }
                  } on StateError catch (error) {
                    _announceGoalball(s.errorText(error.message), critical: true);
                  } on GoalballLiveException catch (error) {
                    _announceGoalball(s.errorText(error.message), critical: true);
                  }
                },
              ),
            ListTile(
              leading: const Icon(Icons.help_outline),
              title: Text(AppStrings.of(context).text('كيفية لعب كرة الهدف')),
              onTap: () {
                Navigator.of(sheetContext).pop();
                context.push(AppRoutes.goalballHowToPlay(room.id));
              },
            ),
            if (isOwner && goalballMatch?.botParticipant == null && goalballMatch?.isLive != true)
              ListTile(
                leading: const Icon(Icons.smart_toy_outlined),
                title: Text(AppStrings.of(context).text('إضافة بوت')),
                onTap: () => _showBotDifficultyDialog(
                  context: context,
                  sheetContext: sheetContext,
                  room: room,
                ),
              ),
            if (isOwner)
              ListTile(
                leading: const Icon(Icons.lock_outline),
                title: Text(
                  room.privacy == RoomPrivacy.public
                      ? AppStrings.of(context).text('جعل الغرفة خاصة')
                      : AppStrings.of(context).text('جعل الغرفة عامة'),
                ),
                onTap: () async {
                  if (sheetContext.mounted) {
                    Navigator.of(sheetContext).pop();
                  }
                  await _changeRoomPrivacy(context, controller, room);
                },
              ),
            ..._buildPhoneAudioSharingTiles(
              context,
              sheetContext,
              room,
              userId,
              isOwner,
            ),
            if (isOwner)
              ListTile(
                leading: const Icon(Icons.person_add_alt_1_outlined),
                title: Text(AppStrings.of(context).text('دعوة أصدقاء')),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _showInviteFriends(context, room);
                },
              ),
            _buildMoveToAnotherGameTile(
              context,
              sheetContext: sheetContext,
              room: room,
            ),
            ListTile(
              leading: const Icon(Icons.logout_outlined),
              title: Text(AppStrings.of(context).text('مغادرة الغرفة')),
              onTap: () async {
                Navigator.of(sheetContext).pop();
                await _requestLeave(
                  room: room,
                  userId: userId,
                  isOwner: isOwner,
                );
              },
            ),
          ],
        ),
      );
    },
      );
    } finally {
      _activeActionsSheetContext = null;
    }
  }


  void _addGoalballBot({
    required BuildContext dialogContext,
    required BuildContext sheetContext,
    required Room room,
    required String difficulty,
  }) {
    // **الإغلاق قبل الإرسال — انظر `_runBotAction`.**
    // كان `addBot` يُنادى أولاً فيرمي إن لم تكتمل القناة، فيبقى هذا الحوار
    // (زرّان: «عادي» و«صعب») مفتوحاً على لاعب كفيف بلا إعلان ولا مخرج.
    final languageCode = Localizations.localeOf(context).languageCode;
    _runBotAction(
      closeFirst: [dialogContext, sheetContext],
      action: () => ref
          .read(goalballLiveClientProvider)
          .addBot(
            room: room,
            languageCode: languageCode,
            difficulty: difficulty,
          ),
    );
  }

}

class _GoalballStatusPanel extends StatefulWidget {
  const _GoalballStatusPanel({
    required this.match,
    this.onCheckTimedFinish,
  });

  final GoalballMatch? match;
  final VoidCallback? onCheckTimedFinish;

  @override
  State<_GoalballStatusPanel> createState() => _GoalballStatusPanelState();
}

class _GoalballStatusPanelState extends State<_GoalballStatusPanel> {
  Timer? _ticker;
  int _timedFinishRequestedFor = 0;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    final match = widget.match;
    // غرفة بلا مباراة جارية لا تحتاج إعادة بناء كل ثانية.
    if (match == null || !match.isLive) return;
    if (match.isRunning && match.isFreeGoals && match.endsAt > 0) {
      final endsAt = match.endsAt;
      if (DateTime.now().millisecondsSinceEpoch >= endsAt &&
          _timedFinishRequestedFor != endsAt) {
        // طلب واحد لكل موعد نهاية، داخل حماية: فشل كتابة المقبس كان يتحول إلى
        // استثناء غير ملتقط في كل دورة من المؤقّت.
        _timedFinishRequestedFor = endsAt;
        try {
          widget.onCheckTimedFinish?.call();
        } catch (_) {
          _timedFinishRequestedFor = 0;
        }
      }
    }
    setState(() {});
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final match = widget.match;
    if (match == null || !match.isLive) {
      return const SizedBox.shrink();
    }
    final p1Display = match.isTeamMode && match.teamANames.isNotEmpty
        ? match.teamANames.join(' و ')
        : match.playerOneName;
    final p2Display = match.isTeamMode && match.teamBNames.isNotEmpty
        ? match.teamBNames.join(' و ')
        : match.playerTwoName;
    final rawScore = match.isFreeGoals
        ? strings.text(
            '{playerOne} {scoreOne}، {playerTwo} {scoreTwo}، الدقائق المتبقية {minutes}.',
            {
              'playerOne': p1Display,
              'scoreOne': match.playerOneScore,
              'playerTwo': p2Display,
              'scoreTwo': match.playerTwoScore,
              'minutes': match.remainingMinutes(DateTime.now()),
            },
          )
        : strings.text(
            '{playerOne} {scoreOne}، {playerTwo} {scoreTwo}، النتيجة النهائية {targetScore}.',
            {
              'playerOne': p1Display,
              'scoreOne': match.playerOneScore,
              'playerTwo': p2Display,
              'scoreTwo': match.playerTwoScore,
              'targetScore': match.targetScore,
            },
          );
    final score = match.isPaused
        ? '${strings.text("(المباراة متوقفة مؤقتاً)")} $rawScore'
        : rawScore;

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final gp = context.gp;
    final p1HoldsBall = match.ballHolderId == match.playerOneId ||
        (match.isTeamMode && match.teamAIds.contains(match.ballHolderId));
    final p2HoldsBall = match.ballHolderId == match.playerTwoId ||
        (match.isTeamMode && match.teamBIds.contains(match.ballHolderId));
    final isHighContrast = GpDepth.isHighContrast(context);

    final remainingSecs = !match.isFreeGoals
        ? 0
        : (match.isPaused && match.remainingMatchTimeMs > 0)
            ? (match.remainingMatchTimeMs ~/ 1000).clamp(0, 86400)
            : (match.endsAt > 0
                ? ((match.endsAt - DateTime.now().millisecondsSinceEpoch) ~/ 1000).clamp(0, 86400)
                : 0);
    final timerFormatted = remainingSecs >= 3600
        ? '${(remainingSecs ~/ 3600).toString().padLeft(2, '0')}:${((remainingSecs % 3600) ~/ 60).toString().padLeft(2, '0')}:${(remainingSecs % 60).toString().padLeft(2, '0')}'
        : '${(remainingSecs ~/ 60).toString().padLeft(2, '0')}:${(remainingSecs % 60).toString().padLeft(2, '0')}';

    return Semantics(
      label: score,
      liveRegion: true,
      child: ExcludeSemantics(
        child: Container(
          margin: const EdgeInsets.fromLTRB(16, 10, 16, 6),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isHighContrast
                ? Colors.black
                : (isDark ? const Color(0xFF101A2D) : Colors.white),
            gradient: isHighContrast
                ? null
                : LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: isDark
                        ? [const Color(0xFF131F37), const Color(0xFF0C1424)]
                        : [Colors.white, const Color(0xFFF4F7FB)],
                  ),
            borderRadius: GpRadius.rLg,
            border: Border.all(
              color: isHighContrast
                  ? Colors.white
                  : (isDark
                      ? gp.online.withValues(alpha: 0.35)
                      : theme.colorScheme.outlineVariant.withValues(alpha: 0.6)),
              width: isHighContrast ? 2.0 : 1.2,
            ),
            boxShadow: isHighContrast
                ? const []
                : (isDark
                    ? GpDepth.accent(context, gp.online, blur: 20, opacity: 0.16)
                    : GpShadow.soft(gp.shadow)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GpStatusPill(
                    compact: true,
                    label: match.isPaused
                        ? strings.text('(المباراة متوقفة مؤقتاً)')
                        : strings.text('مباشر'),
                    icon: match.isPaused
                        ? Icons.pause_circle_outline
                        : Icons.fiber_manual_record,
                    color: match.isPaused ? gp.warning : gp.online,
                  ),
                  Text(
                    strings.text('الجولة {round}', {'round': match.round}),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: isDark ? Colors.white70 : Colors.black54,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  GpStatusPill(
                    compact: true,
                    label: match.isFreeGoals
                        ? timerFormatted
                        : strings.text('الهدف: {target}', {
                            'target': match.targetScore,
                          }),
                    icon: match.isFreeGoals
                        ? Icons.timer_outlined
                        : Icons.emoji_events_outlined,
                    color: match.isFreeGoals ? gp.info : theme.colorScheme.primary,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _GoalballScorePlayer(
                      name: p1Display,
                      holdsBall: p1HoldsBall,
                      strings: strings,
                      isDark: isDark,
                      gp: gp,
                      alignEnd: false,
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: isHighContrast
                          ? Colors.black
                          : (isDark
                              ? const Color(0xFF070B14)
                              : const Color(0xFFE8EEF5)),
                      borderRadius: GpRadius.rMd,
                      border: Border.all(
                        color: isHighContrast
                            ? Colors.white
                            : (isDark
                                ? Colors.white.withValues(alpha: 0.1)
                                : Colors.black.withValues(alpha: 0.06)),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${match.playerOneScore}',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                            fontFamily: GamePlanetTypography.primaryFontFamily,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            ':',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                        Text(
                          '${match.playerTwoScore}',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w900,
                            fontFamily: GamePlanetTypography.primaryFontFamily,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: _GoalballScorePlayer(
                      name: p2Display,
                      holdsBall: p2HoldsBall,
                      strings: strings,
                      isDark: isDark,
                      gp: gp,
                      alignEnd: true,
                    ),
                  ),
                ],
              ),
              if (match.isRunning) ...[
                const SizedBox(height: 12),
                _GoalballPitchVisual(
                  match: match,
                  isDark: isDark,
                  gp: gp,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _GoalballScorePlayer extends StatelessWidget {
  const _GoalballScorePlayer({
    required this.name,
    required this.holdsBall,
    required this.strings,
    required this.isDark,
    required this.gp,
    required this.alignEnd,
  });

  final String name;
  final bool holdsBall;
  final AppStrings strings;
  final bool isDark;
  final GamePlanetSemantics gp;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final initial =
        name.trim().isEmpty ? 'P' : name.trim().characters.first.toUpperCase();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment:
          alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: alignEnd
                  ? [theme.colorScheme.secondary, theme.colorScheme.tertiary]
                  : [theme.colorScheme.primary, theme.colorScheme.secondary],
            ),
          ),
          child: Text(
            initial,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onPrimary,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              holdsBall ? Icons.sports_soccer : Icons.shield_outlined,
              size: 13,
              color: holdsBall ? gp.online : theme.colorScheme.outline,
            ),
            const SizedBox(width: 3),
            Text(
              holdsBall ? strings.text('يرمي الآن') : strings.text('يدافع'),
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: holdsBall ? gp.online : theme.colorScheme.outline,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GoalballPitchVisual extends StatefulWidget {
  const _GoalballPitchVisual({
    required this.match,
    required this.isDark,
    required this.gp,
  });

  final GoalballMatch match;
  final bool isDark;
  final GamePlanetSemantics gp;

  @override
  State<_GoalballPitchVisual> createState() => _GoalballPitchVisualState();
}

class _GoalballPitchVisualState extends State<_GoalballPitchVisual>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final match = widget.match;
    final isDark = widget.isDark;
    final gp = widget.gp;
    final theme = Theme.of(context);
    final p1HoldsBall = match.ballHolderId == match.playerOneId ||
        (match.isTeamMode && match.teamAIds.contains(match.ballHolderId));
    final isThrowing = match.direction != null;

    final laneY = switch (match.direction) {
      GoalballDirection.up => 0.22,
      GoalballDirection.center => 0.50,
      GoalballDirection.down => 0.78,
      null => 0.50,
    };

    return ExcludeSemantics(
      child: Container(
        height: 115,
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: GpRadius.rMd,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [const Color(0xFF091120), const Color(0xFF050912)]
                : [const Color(0xFFEDF2F9), const Color(0xFFE2EAF5)],
          ),
          border: Border.all(
            color: gp.online.withValues(alpha: isDark ? 0.30 : 0.40),
            width: 1.2,
          ),
          boxShadow: isDark
              ? [
                  BoxShadow(
                    color: gp.online.withValues(alpha: 0.08),
                    blurRadius: 16,
                    spreadRadius: 1,
                  ),
                ]
              : const [],
        ),
        child: ClipRRect(
          borderRadius: GpRadius.rMd,
          child: Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _GoalballCourtPainter(
                    isDark: isDark,
                    lineColor: isDark
                        ? const Color(0xFF1E3150).withValues(alpha: 0.7)
                        : const Color(0xFFB5C7DF).withValues(alpha: 0.8),
                    goalColorA: theme.colorScheme.primary.withValues(alpha: 0.7),
                    goalColorB: theme.colorScheme.secondary.withValues(alpha: 0.7),
                  ),
                ),
              ),
              AnimatedPositioned(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOutCubic,
                left: p1HoldsBall ? null : 14,
                right: p1HoldsBall ? 14 : null,
                top: 26,
                bottom: 26,
                child: Container(
                  width: 6,
                  decoration: BoxDecoration(
                    color: gp.online.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(3),
                    boxShadow: [
                      BoxShadow(
                        color: gp.online.withValues(alpha: 0.6),
                        blurRadius: 8,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedBuilder(
                animation: _pulseController,
                builder: (context, _) {
                  final pulse = _pulseController.value;
                  double ballXFraction;
                  if (isThrowing) {
                    ballXFraction = p1HoldsBall ? 0.70 : 0.30;
                  } else {
                    ballXFraction = p1HoldsBall ? 0.16 : 0.84;
                  }

                  return Align(
                    alignment: Alignment(
                      (ballXFraction * 2) - 1.0,
                      (laneY * 2) - 1.0,
                    ),
                    child: Container(
                      width: 22 + (isThrowing ? 2 : pulse * 4),
                      height: 22 + (isThrowing ? 2 : pulse * 4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFF6C65D),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFF6C65D).withValues(
                              alpha: isThrowing ? 0.8 : (0.35 + pulse * 0.45),
                            ),
                            blurRadius: isThrowing ? 18 : (10 + pulse * 8),
                            spreadRadius: isThrowing ? 3 : (1 + pulse * 2),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.sports_soccer,
                          size: 14,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  );
                },
              ),
              Positioned(
                bottom: 4,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isThrowing ? Icons.trending_flat : Icons.gps_fixed,
                          size: 11,
                          color: isThrowing ? const Color(0xFFF6C65D) : gp.online,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isThrowing
                              ? (match.direction == GoalballDirection.up
                                  ? 'رمية نحو الأعلى ↑'
                                  : match.direction == GoalballDirection.down
                                      ? 'رمية نحو الأسفل ↓'
                                      : 'رمية نحو الوسط →')
                              : (p1HoldsBall ? 'تحضير الفريق الأول' : 'تحضير الفريق الثاني'),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GoalballCourtPainter extends CustomPainter {
  const _GoalballCourtPainter({
    required this.isDark,
    required this.lineColor,
    required this.goalColorA,
    required this.goalColorB,
  });

  final bool isDark;
  final Color lineColor;
  final Color goalColorA;
  final Color goalColorB;

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    canvas.drawLine(
      Offset(size.width / 2, 8),
      Offset(size.width / 2, size.height - 8),
      linePaint,
    );

    canvas.drawCircle(
      Offset(size.width / 2, size.height / 2),
      16,
      linePaint,
    );

    final lanePaint = Paint()
      ..color = lineColor.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    _drawDashedLine(
      canvas,
      Offset(24, size.height * 0.33),
      Offset(size.width - 24, size.height * 0.33),
      lanePaint,
    );

    _drawDashedLine(
      canvas,
      Offset(24, size.height * 0.67),
      Offset(size.width - 24, size.height * 0.67),
      lanePaint,
    );

    final goalAreaPaintA = Paint()
      ..color = goalColorA.withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(4, 16, 10, size.height - 32),
        const Radius.circular(4),
      ),
      goalAreaPaintA,
    );

    final goalAreaPaintB = Paint()
      ..color = goalColorB.withValues(alpha: 0.25)
      ..style = PaintingStyle.fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(size.width - 14, 16, 10, size.height - 32),
        const Radius.circular(4),
      ),
      goalAreaPaintB,
    );
  }

  void _drawDashedLine(Canvas canvas, Offset start, Offset end, Paint paint) {
    const dashWidth = 5.0;
    const dashSpace = 4.0;
    double currentX = start.dx;
    while (currentX < end.dx) {
      canvas.drawLine(
        Offset(currentX, start.dy),
        Offset((currentX + dashWidth).clamp(start.dx, end.dx), start.dy),
        paint,
      );
      currentX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant _GoalballCourtPainter oldDelegate) =>
      oldDelegate.isDark != isDark ||
      oldDelegate.lineColor != lineColor ||
      oldDelegate.goalColorA != goalColorA ||
      oldDelegate.goalColorB != goalColorB;
}

class _GoalballStartSelection {
  const _GoalballStartSelection(this.mode, this.durationMinutes, [this.orientation, this.teamMateId, this.targetScore]);
  final GoalballGameMode mode;
  final int? durationMinutes;
  final String? orientation;
  final String? teamMateId;
  final int? targetScore;
}

