// ignore_for_file: invalid_use_of_protected_member
part of '../room_detail_screen.dart';

extension _RoomDetailNinetyNine on _RoomDetailScreenState {
  void _ensureNinetyNineConnection(Room room) {
    if (_ninetyNineConnectionRoomId == room.id) return;
    _ninetyNineConnectionRoomId = room.id;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_connectNinetyNine(room));
    });
  }


  Future<void> _connectNinetyNine(Room room) async {
    final client = ref.read(ninetyNineLiveClientProvider);
    try {
      await client.connect(room: room);
      await _ninetyNineEventsSubscription?.cancel();
      _ninetyNineEventsSubscription = client.events.listen(
        _handleNinetyNineEvent,
      );
    } on NinetyNineLiveException {
      // تظل الغرفة والدردشة الصوتية متاحتين قبل نشر Worker الجديد.
    }
  }

  Future<void> _handleNinetyNineEvent(NinetyNineLiveEvent event) async {
    final match = ref.read(ninetyNineLiveClientProvider).current;
    if (match != null && mounted) setState(() => _liveNinetyNineMatch = match);
    final currentUserId = ref.read(authControllerProvider).user?.id;
    final audio = ref.read(audioFeedbackProvider);
    switch (event.type) {
      case 'started':
        _syncGameActive(true);
        await audio.play(AppSound.gameStarted);
        break;
      case 'stopped':
        _syncGameActive(false);
        await audio.play(AppSound.gameStopped);
        break;
      case 'cardPlayed':
        final player = event.data['playerName'] as String? ?? '';
        final card = event.data['cardName'] as String? ?? '';
        final total = event.data['total'] as num? ?? 0;
        final outcome = event.data['outcome'] as String? ?? '';
        final isJack = event.data['isJack'] == true;
        final outcomeSound = switch (outcome) {
          'reachedThreshold' => AppSound.ninetyNineReach33Or66,
          'reached99' => AppSound.ninetyNineReach99,
          'exceeded33' || 'exceeded66' => AppSound.ninetyNinePenalty33,
          'exceeded99' => AppSound.ninetyNinePenalty66Or99,

          _ => null,
        };
        unawaited(
          audio.playNinetyNineSequence([
            AppSound.ninetyNineCardPlay,
            if (isJack) AppSound.ninetyNineJack,
            if (outcomeSound case final AppSound sound) sound,
          ]),
        );
        if (mounted) {
          Accessibility.announce(
            context,
            AppStrings.of(context).text(
              '{player} لعب {card}، المجموع الحالي {total}.',
              {'player': player, 'card': card, 'total': total},
            ),
          );
        }
        break;
      case 'deckShuffled':
        unawaited(audio.playNinetyNineSequence([AppSound.ninetyNineShuffle]));
        break;
      case 'reachedThreshold':
        break;
      case 'reached99':
        break;
      case 'penalty':
        break;
      case 'eliminated':
        final eliminatedIds =
            (event.data['eliminatedPlayerIds'] as List? ?? const [])
                .whereType<String>();
        // **الخسارة صوت شخصي، لا حدث عام.** كان هذا الفرع يُشغّل
        // `gameLoss` لكل من في الغرفة: من أُقصي، ومنافسه الذي فاز عليه،
        // والمشاهد الذي لا شأن له. فكان الفائز يسمع خسارة خصمه ثم فوزه هو.
        // والقاعدة الآن: **من كان معرّفه في `eliminatedPlayerIds` وحده**
        // يسمع صوت الخسارة.
        //
        // **ولا يُعاد صوت الجزاء هنا:** حدث `cardPlayed` يحمل `outcome`
        // (`exceeded33/66/99`) فيُشغِّل جزاءه قبل هذا الحدث مباشرةً، فإعادته
        // تُسمع النغمة مرّتين متتاليتين.
        if (currentUserId != null &&
            eliminatedIds.contains(currentUserId)) {
          await audio.play(AppSound.gameLoss);
          if (mounted) {
            Accessibility.announce(
              context,
              AppStrings.of(context).text('حظ موفق في المرة القادمة'),
            );
          }
        }
        break;
      case 'turnChanged':
        if (event.data['playerId'] == currentUserId) {
          unawaited(audio.playNinetyNineSequence([AppSound.ninetyNineMyTurn]));
          if (mounted) {
            Accessibility.announce(
              context,
              AppStrings.of(context).text('دورك.'),
            );
          }
        }
        break;
      case 'finished':
        _syncGameActive(false);
        final winnerTeamId = event.data['winnerTeamId'] as String?;
        final userTeam = currentUserId == null
            ? null
            : match?.teamFor(currentUserId);
        // **الخسارة لا تُشغَّل هنا — بقصد.** في ٩٩ لا تنتهي المباراة إلا
        // بإقصاء كل الفرق غير الفائزة، فكل خاسر مرّ بـ`eliminated` وسمع
        // `gameLoss` هناك. وإعادته هنا تُسمعها مرّتين. وفي الوضع الفردي
        // متعدّد اللاعبين يُقصى اللاعب والمباراة مستمرّة، فلا يصحّ تأخير
        // الصوت إلى النهاية. فمكان الخسارة هو الإقصاء، ومكان الفوز هو هنا.
        if (winnerTeamId != null && userTeam?.id == winnerTeamId) {
          await audio.play(AppSound.gameWin);
          if (mounted) {
            Accessibility.announce(
              context,
              AppStrings.of(context).text('مبروك الفوز'),
            );
          }
        }
        break;
      case 'playerReplaced':
        if (mounted) {
          Accessibility.announce(
            context,
            AppStrings.of(context)
                .text('تم استبدال اللاعب {outgoing} بالعضو {incoming}.', {
                  // **الاسم من الخادم، والمعرّف احتياطاً:** كانت الجملة تقرأ
                  // `outgoingPlayerId` فيُسمع معرّف Firebase خاماً بدل الاسم.
                  'outgoing':
                      event.data['outgoingPlayerName'] as String? ??
                      event.data['outgoingPlayerId'] as String? ??
                      '',
                  'incoming':
                      event.data['incomingPlayerName'] as String? ??
                      event.data['incomingPlayerId'] as String? ??
                      '',
                }),
          );
        }
        break;
      case 'botAdded':
        await audio.play(AppSound.roomMemberJoined);
        break;
      case 'botKicked':
        await audio.play(AppSound.roomMemberKicked);
        break;
      case 'botRoomBanned':
        await audio.play(AppSound.roomMemberBanned);
        break;
      case 'paused':
        await audio.play(AppSound.gameStopped);
        if (mounted) {
          Accessibility.announce(
            context,
            AppStrings.of(context).text('تم إيقاف اللعبة مؤقتاً.'),
          );
        }
        break;
      case 'resumed':
        await audio.play(AppSound.gameStarted);
        if (mounted) {
          Accessibility.announce(
            context,
            AppStrings.of(context).text('تم استئناف تشغيل اللعبة.'),
          );
        }
        break;
      case 'connectionRestored':
        // النغمة من طبقة المنصّة وحدها — انظر `room_detail_goalball.dart`.
        break;
      case 'error':
        if (mounted) {
          Accessibility.announce(
            context,
            AppStrings.of(
              context,
            ).errorText(_ninetyNineErrorMessage(event.data['code'] as String?)),
          );
        }
        break;
    }
  }

  void _handleNinetyNineGesture(NinetyNineMatch? match, String gesture) {
    if (match == null || !match.isRunning || !mounted) return;
    final strings = AppStrings.of(context);
    final text = switch (gesture) {
      'up' => strings.text('دور {name}.', {'name': match.currentPlayerName}),
      'right' => strings.text('المجموع الحالي {total}.', {
        'total': match.total,
      }),
      'left' => match.scoreAnnouncement(
        finalScoreLabel: strings.text('النتيجة النهائية'),
      ),
      _ => '',
    };
    if (text.isNotEmpty) Accessibility.announce(context, text);
  }

  void _playNinetyNineCardAtIndex(
    NinetyNineMatch? match,
    String userId,
    int index,
  ) {
    if (match == null || !match.isRunning || !match.isCurrentPlayer(userId)) {
      return;
    }
    if (index < 0 || index >= match.yourHand.length) return;
    unawaited(_playNinetyNineCard(match, match.yourHand[index]));
  }

  Future<void> _playNinetyNineCard(
    NinetyNineMatch? match,
    NinetyNineCard card,
  ) async {
    final userId = ref.read(authControllerProvider).user?.id;
    if (match == null || userId == null || !match.isCurrentPlayer(userId)) {
      return;
    }
    int? choice;
    if (card.needsChoice) {
      choice = await _chooseNinetyNineCardChoice(card, match.total);
      if (choice == null || !mounted) {
        return;
      }
    }
    try {
      ref.read(ninetyNineLiveClientProvider).playCard(card, choice: choice);
    } on NinetyNineLiveException catch (error) {
      if (mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).errorText(error.message),
        );
      }
    }
  }

  Future<int?> _chooseNinetyNineCardChoice(NinetyNineCard card, int total) {
    final validChoices = card.choices
        .where((c) => total + c >= 0)
        .toList(growable: false);
    return showGamePlanetDialog<int>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => CallbackShortcuts(
        bindings: <ShortcutActivator, VoidCallback>{
          if (validChoices.isNotEmpty) ...{
            const SingleActivator(LogicalKeyboardKey.digit1): () =>
                Navigator.of(dialogContext).pop(validChoices[0]),
            const SingleActivator(LogicalKeyboardKey.numpad1): () =>
                Navigator.of(dialogContext).pop(validChoices[0]),
          },
          if (validChoices.length > 1) ...{
            const SingleActivator(LogicalKeyboardKey.digit2): () =>
                Navigator.of(dialogContext).pop(validChoices[1]),
            const SingleActivator(LogicalKeyboardKey.numpad2): () =>
                Navigator.of(dialogContext).pop(validChoices[1]),
          },
          const SingleActivator(LogicalKeyboardKey.escape): () =>
              Navigator.of(dialogContext).pop(),
        },
        child: Focus(
          autofocus: true,
          child: AlertDialog(
            title: Text(AppStrings.of(context).text('اختر كيفية اللعب')),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final choice in validChoices)
                  ListTile(
                    title: Text(choice > 0 ? '+$choice' : '$choice'),
                    onTap: () => Navigator.of(dialogContext).pop(choice),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(AppStrings.of(context).text('إغلاق')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _ninetyNineErrorMessage(String? code) => switch (code) {
    'replacement_not_safe_now' =>
      'لا يمكن الاستبدال أثناء تنفيذ حركة أو مؤثر حالي.',
    'replacement_not_connected' => 'يجب أن يكون العضو البديل متصلًا حاليًا.',
    'replacement_not_eligible' ||
    'player_not_in_match' => 'العضو البديل غير مؤهل أو أصبح متفرجًا.',
    'match_not_running' => 'لا توجد مباراة قابلة للاستبدال.',
    'player_count_required' =>
      'يتطلب بدء لعبة 99 من لاعبين إلى ثمانية لاعبين نشطين.',
    'invalid_team_setup' => 'وضع الفرق يحتاج أربعة لاعبين نشطين وتحديد زميلك.',
    'invalid_starting_points' => 'اختر نقاط بداية من 1 إلى 30.',
    'card_choice_required' => 'اختر قيمة البطاقة أولاً.',
    'card_not_available' => 'هذه البطاقة لم تعد في يدك.',
    'cannot_add_bot_during_match' => 'لا يمكن إضافة بوت أثناء المباراة.',
    'no_available_bot' => 'لا يوجد بوت متاح بهذه المواصفات.',
    _ => 'تعذر إكمال العملية. حاول مرة أخرى.',
  };


  Future<void> _startNinetyNine(
    BuildContext context,
    Room room,
    NinetyNineMatch? match,
  ) async {
    final currentUser = ref.read(authControllerProvider).user;
    if (currentUser == null) return;
    final humanPlayers = room.members
        .where((member) => !member.isListener)
        .toList();
    final bots = match?.botParticipants ?? const <NinetyNineBotParticipant>[];
    final participantCount = humanPlayers.length + bots.length;
    if (participantCount < 2 || participantCount > 8) {
      Accessibility.announce(
        context,
        AppStrings.of(context)
            .text('يتطلب بدء لعبة 99 من لاعبين إلى ثمانية لاعبين نشطين.'),
      );
      return;
    }
    final startingPoints = await _chooseNinetyNineStartingPoints(context);
    if (startingPoints == null || !mounted || !context.mounted) return;
    var teams = false;
    String? teammateId;
    if (participantCount == 4) {
      final teamChoice = await showGamePlanetDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: Text(AppStrings.of(context).text('اختر نمط اللعب')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(AppStrings.of(context).text('فردي')),
                onTap: () => Navigator.of(dialogContext).pop(false),
              ),
              ListTile(
                title: Text(AppStrings.of(context).text('فرق 2 ضد 2')),
                onTap: () => Navigator.of(dialogContext).pop(true),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(AppStrings.of(context).text('إغلاق')),
            ),
          ],
        ),
      );
      if (teamChoice == null || !mounted || !context.mounted) return;
      teams = teamChoice;
      if (teams) {
        final candidates = [
          for (final member in humanPlayers)
            if (member.userId != currentUser.id)
              (id: member.userId, name: member.displayName),
          for (final bot in bots) (id: bot.id, name: bot.displayName),
        ];
        teammateId = await showGamePlanetDialog<String>(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) => AlertDialog(
            title: Text(AppStrings.of(context).text('اختر زميلك')),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final candidate in candidates)
                  ListTile(
                    title: Text(candidate.name),
                    onTap: () => Navigator.of(dialogContext).pop(candidate.id),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(AppStrings.of(context).text('إغلاق')),
              ),
            ],
          ),
        );
        if (teammateId == null || !mounted || !context.mounted) return;
      }
    }
    try {
      await ref
          .read(ninetyNineLiveClientProvider)
          .start(
            room: room,
            startingPoints: startingPoints,
            teams: teams,
            teammateId: teammateId,
          );
      _focusNinetyNineRoomControls();
    } on NinetyNineLiveException catch (error) {
      if (mounted && context.mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).errorText(error.message),
        );
      }
    }
  }

  void _focusNinetyNineRoomControls() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _ninetyNinePostStartFocusNode.requestFocus();
    });
  }

  Future<int?> _chooseNinetyNineStartingPoints(BuildContext context) async {
    final controller = TextEditingController(text: '10');
    final selection = await showGamePlanetDialog<int>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppStrings.of(context).text('نقاط البداية')),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) {
            final value = int.tryParse(controller.text.trim());
            if (value != null && value >= 1 && value <= 30) {
              Navigator.of(dialogContext).pop(value);
            }
          },
          decoration: InputDecoration(
            labelText: AppStrings.of(context).text('من 1 إلى 30'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(AppStrings.of(context).text('إغلاق')),
          ),
          FilledButton(
            onPressed: () {
              final value = int.tryParse(controller.text.trim());
              if (value != null && value >= 1 && value <= 30) {
                Navigator.of(dialogContext).pop(value);
              } else {
                Accessibility.announce(
                  dialogContext,
                  AppStrings.of(context).text('اختر نقاط بداية من 1 إلى 30.'),
                );
              }
            },
            child: Text(AppStrings.of(context).text('متابعة')),
          ),
        ],
      ),
    );
    controller.dispose();
    return selection;
  }


  Future<void> _showNinetyNineActions(
    BuildContext context,
    Room room, {
    required String userId,
    required bool isOwner,
    required List<BannedRoomMember> bannedMembers,
    required NinetyNineMatch? match,
    // **كانت تُسقَط هنا أيضاً:** قائمة الطلبات تُبنى في الشاشة وتُمرَّر إلى
    // `_showActions`، وهذه الورقة لم تكن تستقبلها — فيغيب «هناك أحد يدق» من
    // غرفة «99» وحدها بلا سبب يراه المستخدم.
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
            if (canManageGame && match?.isLive == true) ...[
              ListTile(
                leading: const Icon(Icons.stop_circle_outlined),
                title: Text(AppStrings.of(context).text('إيقاف اللعبة')),
                subtitle: Text(AppStrings.of(context).text('إنهاء المباراة الحالية بالكامل')),
                onTap: () async {
                  try {
                    ref.read(ninetyNineLiveClientProvider).stop();
                    if (context.mounted) {
                      Accessibility.announce(
                        context,
                        AppStrings.of(context).text('تم إيقاف اللعبة.'),
                      );
                    }
                    if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                  } on NinetyNineLiveException catch (error) {
                    if (context.mounted) {
                      Accessibility.announce(
                        context,
                        AppStrings.of(context).errorText(error.message),
                      );
                    }
                  }
                },
              ),
              ListTile(
                leading: Icon(
                  match?.isPaused == true
                      ? Icons.play_circle_outline
                      : Icons.pause_circle_outline,
                ),
                title: Text(
                  AppStrings.of(context).text(
                    match?.isPaused == true
                        ? 'تشغيل اللعبة'
                        : 'إيقاف اللعبة مؤقتاً',
                  ),
                ),
                subtitle: Text(
                  AppStrings.of(context).text(
                    match?.isPaused == true
                        ? 'استئناف المباراة من نفس النتيجة'
                        : 'إيقاف مؤقت للحديث مع الحفاظ على النتيجة',
                  ),
                ),
                onTap: () async {
                  try {
                    if (match?.isPaused == true) {
                      ref.read(ninetyNineLiveClientProvider).resume();
                      if (context.mounted) {
                        Accessibility.announce(
                          context,
                          AppStrings.of(context).text('تم استئناف تشغيل اللعبة.'),
                        );
                      }
                    } else {
                      ref.read(ninetyNineLiveClientProvider).pause();
                      if (context.mounted) {
                        Accessibility.announce(
                          context,
                          AppStrings.of(context).text('تم إيقاف اللعبة مؤقتاً. يمكنكم التحدث مع بقاء النتيجة.'),
                        );
                      }
                    }
                    if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                  } on NinetyNineLiveException catch (error) {
                    if (context.mounted) {
                      Accessibility.announce(
                        context,
                        AppStrings.of(context).errorText(error.message),
                      );
                    }
                  }
                },
              ),
            ] else if (canManageGame)
              ListTile(
                leading: const Icon(Icons.play_circle_outline),
                title: Text(AppStrings.of(context).text('بدء اللعبة')),
                onTap: () async {
                  try {
                    await _startNinetyNine(context, room, match);
                    if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                  } on NinetyNineLiveException catch (error) {
                    if (context.mounted) {
                      Accessibility.announce(
                        context,
                        AppStrings.of(context).errorText(error.message),
                      );
                    }
                  }
                },
              ),
            ListTile(
              leading: const Icon(Icons.help_outline),
              title: Text(AppStrings.of(context).text('كيفية لعب 99')),
              onTap: () {
                Navigator.of(sheetContext).pop();
                context.push(AppRoutes.ninetyNineHowToPlay(room.id));
              },
            ),
            if (isOwner && match?.isLive != true)
              ListTile(
                leading: const Icon(Icons.smart_toy_outlined),
                title: Text(AppStrings.of(context).text('إضافة بوت')),
                onTap: () => _showNinetyNineBotDifficultyDialog(
                  context: context,
                  sheetContext: sheetContext,
                  room: room,
                  match: match,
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
                  if (sheetContext.mounted) Navigator.of(sheetContext).pop();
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

  Future<void> _showNinetyNineBotDifficultyDialog({
    required BuildContext context,
    required BuildContext sheetContext,
    required Room room,
    required NinetyNineMatch? match,
  }) => showGamePlanetDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => AlertDialog(
      title: Text(AppStrings.of(context).text('اختيار البوت')),
      actions: [
        FilledButton(
          onPressed: () => _addNinetyNineBot(
            dialogContext: dialogContext,
            sheetContext: sheetContext,
            room: room,
            difficulty: 'normal',
          ),
          child: Text(AppStrings.of(context).text('عادي')),
        ),
        FilledButton(
          onPressed: () => _addNinetyNineBot(
            dialogContext: dialogContext,
            sheetContext: sheetContext,
            room: room,
            difficulty: 'hard',
          ),
          child: Text(AppStrings.of(context).text('صعب')),
        ),
      ],
    ),
  );

  void _addNinetyNineBot({
    required BuildContext dialogContext,
    required BuildContext sheetContext,
    required Room room,
    required String difficulty,
  }) {
    // **الإغلاق قبل الإرسال — انظر `_runBotAction` في `room_detail_dialogs`.**
    final languageCode = Localizations.localeOf(context).languageCode;
    _runBotAction(
      closeFirst: [dialogContext, sheetContext],
      action: () => ref
          .read(ninetyNineLiveClientProvider)
          .addBot(
            room: room,
            languageCode: languageCode,
            difficulty: difficulty,
          ),
    );
  }

}

class _NinetyNineStatusPanel extends StatelessWidget {
  const _NinetyNineStatusPanel({required this.match});

  final NinetyNineMatch? match;

  @override
  Widget build(BuildContext context) {
    final current = match;
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isHighContrast = GpDepth.isHighContrast(context);
    final gp = context.gp;

    if (current == null || !current.isLive) {
      final waiting = strings.text('لعبة 99 جاهزة. انتظر بدء الجولة.');
      return Semantics(
        label: waiting,
        liveRegion: true,
        child: ExcludeSemantics(
          child: Container(
            margin: const EdgeInsets.fromLTRB(16, 10, 16, 6),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isHighContrast
                  ? Colors.black
                  : (isDark ? const Color(0xFF101A2D) : Colors.white),
              borderRadius: GpRadius.rLg,
              border: Border.all(
                color: isHighContrast
                    ? Colors.white
                    : (isDark
                        ? gp.online.withValues(alpha: 0.25)
                        : theme.colorScheme.outlineVariant.withValues(alpha: 0.5)),
                width: isHighContrast ? 2.0 : 1.2,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.style_outlined, color: gp.online, size: 20),
                const SizedBox(width: 8),
                Text(
                  waiting,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final rawScore = current.scoreAnnouncement(
      finalScoreLabel: strings.text('النتيجة النهائية'),
    );
    final score = current.isPaused
        ? '${strings.text("(المباراة متوقفة مؤقتاً)")} $rawScore'
        : rawScore;

    final totalColor = current.total >= 85
        ? theme.colorScheme.error
        : (current.total >= 60 ? gp.warning : gp.online);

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
                    label: current.isPaused
                        ? strings.text('(المباراة متوقفة مؤقتاً)')
                        : strings.text('مباشر'),
                    icon: current.isPaused
                        ? Icons.pause_circle_outline
                        : Icons.fiber_manual_record,
                    color: current.isPaused ? gp.warning : gp.online,
                  ),
                  Text(
                    strings.text('الجولة {round}', {'round': current.round}),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: isDark ? Colors.white70 : Colors.black54,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Icon(
                    current.direction == 1
                        ? Icons.rotate_right
                        : Icons.rotate_left,
                    size: 20,
                    color: theme.colorScheme.primary,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 8,
                    ),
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
                            : totalColor.withValues(alpha: 0.4),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.style, color: totalColor, size: 26),
                        const SizedBox(width: 10),
                        Text(
                          '${current.total}',
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            fontFamily: GamePlanetTypography.primaryFontFamily,
                            color: totalColor,
                          ),
                        ),
                        Text(
                          ' / 99',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            fontFamily: GamePlanetTypography.primaryFontFamily,
                            color: isDark ? Colors.white60 : Colors.black45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (current.lastPlayedCard != null)
                    GpStatusPill(
                      compact: true,
                      label: strings.text('آخر ورقة: {card}', {
                        'card': current.lastPlayedCard!.name,
                      }),
                      icon: Icons.history,
                      color: theme.colorScheme.secondary,
                    )
                  else
                    const SizedBox.shrink(),
                  GpStatusPill(
                    compact: true,
                    label: strings.text('دور {name}.', {
                      'name': current.currentPlayerName,
                    }),
                    icon: Icons.person_outline,
                    color: theme.colorScheme.primary,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NinetyNineCardsPanel extends StatelessWidget {
  const _NinetyNineCardsPanel({
    required this.match,
    required this.currentUserId,
    required this.onCardPressed,
  });

  final NinetyNineMatch? match;
  final String currentUserId;
  final ValueChanged<NinetyNineCard> onCardPressed;

  @override
  Widget build(BuildContext context) {
    final current = match;
    if (current == null || !current.isRunning || current.yourHand.isEmpty) {
      return const SizedBox.shrink();
    }
    final canPlay = current.isCurrentPlayer(currentUserId);
    final strings = AppStrings.of(context);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isHighContrast = GpDepth.isHighContrast(context);
    final gp = context.gp;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (canPlay)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.touch_app, color: gp.online, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    strings.text('دورك.'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: gp.online,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var index = 0; index < current.yourHand.length; index++) ...[
                  Semantics(
                    button: canPlay,
                    enabled: canPlay,
                    label: current.yourHand[index].name,
                    hint: canPlay
                        ? strings.text('اضغط للعب البطاقة.')
                        : strings.text('انتظر دورك للعب البطاقة.'),
                    child: ExcludeSemantics(
                      child: _PlayingCardWidget(
                        card: current.yourHand[index],
                        canPlay: canPlay,
                        isDark: isDark,
                        isHighContrast: isHighContrast,
                        onPressed: canPlay
                            ? () {
                                HapticFeedback.selectionClick();
                                onCardPressed(current.yourHand[index]);
                              }
                            : null,
                      ),
                    ),
                  ),
                  if (index < current.yourHand.length - 1)
                    const SizedBox(width: 12),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}

class _PlayingCardWidget extends StatelessWidget {
  const _PlayingCardWidget({
    required this.card,
    required this.canPlay,
    required this.isDark,
    required this.isHighContrast,
    required this.onPressed,
  });

  final NinetyNineCard card;
  final bool canPlay;
  final bool isDark;
  final bool isHighContrast;
  final VoidCallback? onPressed;

  static String _suitSymbol(String suit, String name) {
    final s = (suit.isNotEmpty ? suit : name).toLowerCase();
    if (s.contains('heart') || s.contains('قلب') || s.contains('هارت')) return '♥';
    if (s.contains('diamond') || s.contains('دينار') || s.contains('دايموند')) return '♦';
    if (s.contains('spade') || s.contains('بستون') || s.contains('سبيد')) return '♠';
    if (s.contains('club') || s.contains('سبات') || s.contains('كلف') || s.contains('شيريا')) return '♣';
    return '♠';
  }

  static bool _isRedSuit(String suit, String name) {
    final s = (suit.isNotEmpty ? suit : name).toLowerCase();
    return s.contains('heart') ||
        s.contains('قلب') ||
        s.contains('هارت') ||
        s.contains('diamond') ||
        s.contains('دينار') ||
        s.contains('دايموند');
  }

  static String _displayRank(String rank, String name) {
    if (rank.trim().isNotEmpty) return rank.trim();
    final parts = name.trim().split(' ');
    if (parts.isNotEmpty) return parts.first;
    return '?';
  }

  static String? _choiceBadge(NinetyNineCard card) {
    final r = card.rank.trim().toUpperCase();
    if (r == 'A' || card.name.contains('آص') || card.name.startsWith('A')) return '1 / 11';
    if (r == '10' || card.name.contains('10')) return '±10';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final suit = _suitSymbol(card.suit, card.name);
    final isRed = _isRedSuit(card.suit, card.name);
    final rank = _displayRank(card.rank, card.name);
    final choice = _choiceBadge(card);

    final suitColor = isRed
        ? (isDark ? const Color(0xFFFF5252) : const Color(0xFFC62828))
        : (isDark ? const Color(0xFFECEFF1) : const Color(0xFF1E293B));

    final cardBg = isHighContrast
        ? Colors.black
        : (isDark ? const Color(0xFF182235) : Colors.white);

    final borderColor = isHighContrast
        ? Colors.white
        : (canPlay
            ? theme.colorScheme.primary
            : (isDark ? const Color(0xFF2A3B59) : const Color(0xFFD0D7DE)));

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: GpRadius.rMd,
        child: AnimatedContainer(
          duration: GpMotion.duration(context, GpMotion.fast),
          width: 96,
          height: 136,
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: GpRadius.rMd,
            border: Border.all(
              color: borderColor,
              width: canPlay ? 2.0 : 1.2,
            ),
            boxShadow: canPlay && !isHighContrast
                ? [
                    BoxShadow(
                      color: theme.colorScheme.primary.withValues(alpha: 0.28),
                      blurRadius: 14,
                      spreadRadius: 1,
                    ),
                  ]
                : (!isHighContrast
                    ? [
                        BoxShadow(
                          color: Colors.black.withValues(
                            alpha: isDark ? 0.25 : 0.08,
                          ),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : const []),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    rank,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      fontFamily: GamePlanetTypography.primaryFontFamily,
                      color: suitColor,
                    ),
                  ),
                  const SizedBox(width: 3),
                  Text(
                    suit,
                    style: TextStyle(fontSize: 14, color: suitColor),
                  ),
                ],
              ),
              Center(
                child: Text(
                  suit,
                  style: TextStyle(fontSize: 32, color: suitColor),
                ),
              ),
              if (choice != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    choice,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                  ),
                )
              else
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      suit,
                      style: TextStyle(fontSize: 12, color: suitColor),
                    ),
                    const SizedBox(width: 2),
                    Text(
                      rank,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        fontFamily: GamePlanetTypography.primaryFontFamily,
                        color: suitColor,
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}




