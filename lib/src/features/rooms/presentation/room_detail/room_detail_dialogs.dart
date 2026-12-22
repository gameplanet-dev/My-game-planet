// ignore_for_file: invalid_use_of_protected_member, deprecated_member_use
part of '../room_detail_screen.dart';

extension _RoomDetailDialogs on _RoomDetailScreenState {
  /// قبول دعوة معلّقة مباشرة من شاشة الغرفة.
  ///
  /// ضروري لأن الضغط على إشعار الدعوة يوجّه إلى شاشة الغرفة لا إلى صندوق
  /// الرسائل، فبدون هذا المسار يبقى اللاعب (وخصوصاً الكفيف) أمام رسالة
  /// «لست عضواً» بلا أي زر قبول.
  Future<void> _acceptPendingInvitation(
    BuildContext context,
    Room room,
    RoomInvitation invitation,
  ) async {
    final user = ref.read(authControllerProvider).user;
    if (user == null) return;
    if (invitation.hasExpired) {
      Accessibility.announce(
        context,
        AppStrings.of(context).text('تم انتهاء صلاحية الدعوة.'),
      );
      return;
    }
    setState(() => _isAcceptingInvitation = true);
    Accessibility.announce(
      context,
      AppStrings.of(context).text('جارٍ الانضمام إلى الغرفة... انتظر لحظة.'),
    );
    try {
      // **الغرفة النشطة تُترك قبل قبول الدعوة.**
      // الدعوة تصل من إشعار، وقد يفتحها المستخدم وهو في غرفة أخرى. والقبول
      // يُنشئ العضوية على الخادم، فبلا هذا السطر يصير عضواً في الاثنتين.
      await leaveActiveRoomBeforeJoining(ref: ref, targetRoomId: room.id);
      if (!context.mounted) return;
      final response = await ref
          .read(roomInvitationRepositoryProvider)
          .acceptInvitation(invitationId: invitation.id, recipientId: user.id);
      if (!context.mounted) return;
      if (response == InvitationStatus.expired) {
        if (mounted) setState(() => _isAcceptingInvitation = false);
        Accessibility.announce(
          context,
          AppStrings.of(context).text('تم انتهاء صلاحية الدعوة.'),
        );
        return;
      }
      ref.invalidate(roomDetailsProvider(room.id));
      try {
        await ref
            .read(roomsRepositoryProvider)
            .watchRoom(room.id)
            .firstWhere((r) => r != null && r.isMember(user.id))
            .timeout(const Duration(seconds: 4));
      } catch (_) {}

      if (!context.mounted) return;
      ref.read(activeRoomIdProvider.notifier).clearVoluntaryLeave(room.id);
      final isPrivateOrKnock =
          room.privacy != RoomPrivacy.public || room.requiresKnock;
      unawaited(
        ref
            .read(audioFeedbackProvider)
            .playRoomEntrySequence(isPrivateOrKnock: isPrivateOrKnock),
      );
      Accessibility.announce(
        context,
        isPrivateOrKnock
            ? AppStrings.of(context).text('تم فتح الباب ودخول الغرفة.')
            : AppStrings.of(context)
                  .text('تم قبول الدعوة والانضمام إلى الغرفة.'),
      );
    } on StateError catch (error) {
      if (context.mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).errorText(error.message),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isAcceptingInvitation = false);
      }
    }
  }

  Future<void> _rejectPendingInvitation(
    BuildContext context,
    RoomInvitation invitation,
  ) async {
    final user = ref.read(authControllerProvider).user;
    if (user == null) return;
    final confirm = await showGamePlanetDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppStrings.of(context).text('هل تريد رفض دعوة الغرفة؟')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(AppStrings.of(context).text('إلغاء')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(AppStrings.of(context).text('رفض')),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await ref
          .read(roomInvitationRepositoryProvider)
          .rejectInvitation(invitationId: invitation.id, recipientId: user.id);
      if (context.mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).text('تم رفض دعوة الغرفة.'),
        );
      }
    } on StateError catch (error) {
      if (context.mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).errorText(error.message),
        );
      }
    }
  }

  Future<void> _changeRoomPrivacy(
    BuildContext context,
    RoomsController controller,
    Room room,
  ) async {
    if (room.privacy == RoomPrivacy.private) {
      // غرفة محمية بكلمة مرور: يلزم مسار Worker لأن قواعد Firestore تمنع
      // تغيير accessMode من العميل (password → knock)، وإلا يظهر خطأ صلاحيات.
      try {
        if (room.accessMode == RoomAccessMode.password) {
          await controller.unlockPasswordRoom(roomId: room.id);
        } else {
          await controller.updatePrivacy(
            roomId: room.id,
            privacy: RoomPrivacy.public,
          );
        }
      } catch (error) {
        if (mounted && context.mounted) {
          final msg = error is StateError
              ? AppStrings.of(context).errorText(error.message)
              : AppStrings.of(context)
                    .text('تعذر تغيير خصوصية الغرفة. حاول مرة أخرى.');
          Accessibility.announce(context, msg);
        }
        return;
      }
      if (!mounted || !context.mounted) return;
      await ref.read(audioFeedbackProvider).play(AppSound.roomMadePublic);
      if (mounted && context.mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).text('أصبحت الغرفة عامة.'),
        );
      }
      return;
    }
    final choice = await _showPrivateAccessDialog(context);
    if (choice == null || !mounted || !context.mounted) return;
    try {
      if (choice.accessMode == RoomAccessMode.password) {
        await controller.setRoomPassword(
          roomId: room.id,
          password: choice.password,
        );
      } else {
        await controller.updatePrivacy(
          roomId: room.id,
          privacy: RoomPrivacy.private,
        );
      }
      if (!mounted || !context.mounted) return;
      await ref.read(audioFeedbackProvider).play(AppSound.roomMadePrivate);
      if (mounted && context.mounted) {
        final msg = choice.accessMode == RoomAccessMode.password
            ? AppStrings.of(context).text('أصبحت الغرفة خاصة بكلمة مرور.')
            : AppStrings.of(context).text('أصبحت الغرفة خاصة بالاستئذان.');
        Accessibility.announce(context, msg);
      }
    } catch (error) {
      if (mounted && context.mounted) {
        final msg = error is StateError
            ? AppStrings.of(context).errorText(error.message)
            : AppStrings.of(context)
                  .text('تعذر تغيير خصوصية الغرفة. حاول مرة أخرى.');
        Accessibility.announce(context, msg);
      }
    }
  }

  Future<_PrivateRoomAccessChoice?> _showPrivateAccessDialog(
    BuildContext context,
  ) async {
    final passwordController = TextEditingController();
    var accessMode = RoomAccessMode.knock;
    final choice = await showGamePlanetDialog<_PrivateRoomAccessChoice>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (_, setDialogState) => AlertDialog(
          title: Text(AppStrings.of(context).text('اختر دخول الغرفة الخاصة')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RadioListTile<RoomAccessMode>(
                value: RoomAccessMode.knock,
                groupValue: accessMode,
                onChanged: (value) => setDialogState(
                  () => accessMode = value ?? RoomAccessMode.knock,
                ),
                title: Text(AppStrings.of(context).text('استئذان')),
              ),
              RadioListTile<RoomAccessMode>(
                value: RoomAccessMode.password,
                groupValue: accessMode,
                onChanged: (value) => setDialogState(
                  () => accessMode = value ?? RoomAccessMode.knock,
                ),
                title: Text(AppStrings.of(context).text('كلمة مرور')),
              ),
              if (accessMode == RoomAccessMode.password)
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  autofocus: true,
                  maxLength: 16,
                  decoration: InputDecoration(
                    labelText: AppStrings.of(context)
                        .text('اكتب كلمة مرور الغرفة'),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(AppStrings.of(context).text('إلغاء')),
            ),
            ElevatedButton(
              onPressed: () {
                final password = passwordController.text.trim();
                // `length` (وحدات UTF-16) لا `runes.length`: مطابقة مقياس
                // الخادم (`asTrimmedString(password, 1, 16)`) وإلا قُبل رمز
                // يرفضه الخادم. القاعدة نفسها في `password_room_join_dialog.dart`.
                if (accessMode == RoomAccessMode.password &&
                    (password.isEmpty || password.length > 16)) {
                  Accessibility.announce(
                    dialogContext,
                    AppStrings.of(context)
                        .text('كلمة مرور الغرفة من 1 إلى 16 حرفاً أو رقماً.'),
                  );
                  return;
                }
                Navigator.of(dialogContext)
                    .pop(_PrivateRoomAccessChoice(accessMode, password));
              },
              child: Text(AppStrings.of(context).text('حفظ')),
            ),
          ],
        ),
      ),
    );
    passwordController.dispose();
    return choice;
  }

  /// عناصر «هناك أحد يدق» في ورقة إجراءات الغرفة — **نسخة واحدة لثلاث أوراق**.
  ///
  /// كانت هذه الكتلة في الورقة العامة وحدها. و`_showActions` تمرّر
  /// `pendingRequests` إليها، لكنها كانت تنادي `_showGoalballActions` و
  /// `_showNinetyNineActions` **بلا تمريرها** — فورقة «كرة الهدف» و«99» لا
  /// تعرضان الطارق أبداً. والمالك يرى إشعاراً في الشاشة ولا يجد له أثراً في
  /// إجراءات الغرفة، فيظنّ أن الطلب اختفى أو أن الإشعار كاذب.
  ///
  /// **ولماذا دالة لا نسخ:** العطل نفسه هو أن الكتلة كانت في موضع واحد
  /// وثلاثة مواضع تحتاجها. ونسخها ثلاثاً يعني أن أول تعديل في صياغة أو
  /// صلاحية سيُطبَّق على ورقة ويُنسى في أختيها — وهو ما وقع هنا بالضبط.
  /// يُبلّغ خادم المباراة الحيّ بأن عضوية عضو انتهت.
  ///
  /// **ولماذا لا يكفي `ImportedGamesRegistry.byRoomType`:** ذلك التسجيل يخصّ
  /// الألعاب المستوردة الثلاث (حجر ورقة مقص، صراع العباقرة، جزيرة الظلام)،
  /// وهي تعمل في ذاكرة الـWorker نفسه. أما «كرة الهدف» و«99» فلكلٍّ منهما
  /// كائن دائم مستقل واتصال WebSocket قائم — ولا يعلم أحدهما بحذف وثيقة
  /// العضوية من Firestore. فيبقى المطرود في `participants`/`playerOne`
  /// ويُعاد الدور إليه ولا يلعب، فتتوقف المباراة عند دوره بلا سبب ظاهر.
  ///
  /// **والنداء بلا `await` وقبل الطرد:** الإبلاغ ليس شرطاً لنجاح الطرد،
  /// وتأخيره إلى ما بعد الحذف يجعله يُرسَل من عضو لم يبقَ له اتصال. والدالة
  /// نفسها لا ترمي ولا تُجدول إعادة اتصال — انظر `notifyMemberRemoved`.
  void _notifyGameServerMemberRemoved(
    Room room,
    String memberId, {
    bool voluntaryLeave = false,
  }) {
    if (room.type == RoomTableType.goalball) {
      ref.read(goalballLiveClientProvider).notifyMemberRemoved(
        memberId,
        voluntaryLeave: voluntaryLeave,
      );
    } else if (room.type == RoomTableType.ninetyNine) {
      ref.read(ninetyNineLiveClientProvider).notifyMemberRemoved(
        memberId,
        voluntaryLeave: voluntaryLeave,
      );
    }
  }

  List<Widget> _joinRequestTiles(
    BuildContext context,
    BuildContext sheetContext,
    Room room,
    String userId,
    bool isOwner,
    List<RoomJoinRequest> pendingRequests,
  ) {
    if (pendingRequests.isEmpty) return const <Widget>[];
    final strings = AppStrings.of(context);
    return [
      // المالك: قائمة الطلبات مع صلاحية الفتح.
      if (isOwner && pendingRequests.isNotEmpty)
        ListTile(
          leading: const Icon(Icons.doorbell_outlined),
          title: Text(strings.text('هناك أحد يدق')),
          subtitle: Text(
            strings.text('طلبات الانضمام المعلقة ({count})', {
              'count': pendingRequests.length,
            }),
          ),
          onTap: () {
            Navigator.of(sheetContext).pop();
            // `canOpen` يُمرَّر بـ`isOwner` لا بـ`true` محفورة: هذان
            // الفرعان محصوران أصلاً بـ`isOwner` و`!isOwner` أعلاه،
            // فتمرير الصلاحية نفسها يجعل الشرط **قابلاً للفحص** بدل
            // تكرار الحقيقة في موضعين يفترقان يوماً بصمت.
            // `_showJoinRequests` تعود إلى `false` افتراضياً، فلو
            // وصل الطارق من مسار غير المالك لَرأى صفّاً سرديّاً لا زرّ
            // فتح — لا زرّاً مفتوحاً بلا صلاحية.
            _showJoinRequests(context, room, pendingRequests, canOpen: isOwner);
          },
        ),
      // غير المالك: يعرف من على الباب لكنه لا يستطيع فتحه.
      if (!isOwner && pendingRequests.isNotEmpty)
        ListTile(
          leading: const Icon(Icons.doorbell_outlined),
          title: Text(
            strings.text('هناك أحد يدق: {count}', {
              'count': pendingRequests.length,
            }),
          ),
          subtitle: Text(
            strings.text('فتح الباب من صلاحيات مالك الغرفة وحده.'),
          ),
          onTap: () {
            Navigator.of(sheetContext).pop();
            // `canOpen: isOwner` وليس `true` محفورة: هذا الفرع محصور
            // بـ`!isOwner` فلا يفتح شيئاً، لكن تمرير `false` صراحةً
            // يجعل النيّة مكتوبة لا مُستنتَجة من موضع النداء.
            _showJoinRequests(context, room, pendingRequests, canOpen: isOwner);
          },
        ),
    ];
  }

  Future<void> _showActions(
    BuildContext context,
    Room room,
    String userId,
    bool isOwner,
    List<BannedRoomMember> bannedMembers,
    GoalballMatch? goalballMatch,
    NinetyNineMatch? ninetyNineMatch, {
    List<RoomJoinRequest> pendingRequests = const [],
  }) async {
    if (room.type == RoomTableType.goalball) {
      await _showGoalballActions(
        context,
        room,
        userId: userId,
        isOwner: isOwner,
        bannedMembers: bannedMembers,
        goalballMatch: goalballMatch,
        pendingRequests: pendingRequests,
      );
      return;
    }
    if (room.type == RoomTableType.ninetyNine) {
      await _showNinetyNineActions(
        context,
        room,
        userId: userId,
        isOwner: isOwner,
        bannedMembers: bannedMembers,
        match: ninetyNineMatch,
        pendingRequests: pendingRequests,
      );
      return;
    }
    // لا فرع خاص لحجر ورقة مقص هنا بعد اليوم: تمرّ بالمسار العام أدناه مثل
    // أي لعبة مستوردة. وحذف الفرع مقصود — كان مسارين لنفس الغرض، وكل إصلاح
    // في أحدهما كان يترك الآخر خلفه بلا أن يشكو أحد.

    final controller = ref.read(roomsControllerProvider.notifier);
    final importedGame = ImportedGamesRegistry.byRoomType(room.type);
    // **ورقة إجراءات واحدة لكل لعبة مستوردة.**
    //
    // كانت هنا ورقة موازية لحجر ورقة مقص (`_showRockPaperScissorsActions`) فيها
    // من الإجراءات ما في هذه ومنها ما ليس فيها: كانت تعرض «هناك أحد يدق» وأزرار
    // الإيقاف، ولم تكن هذه تعرضها. فأي لعبة جديدة تحصل على ورقة ناقصة، والورقة
    // الكاملة محجوزة للعبة واحدة بعينها. والمساران انحراف مؤجَّل: كل إصلاح في
    // أحدهما يترك الآخر خلفه بلا أن يشكو أحد.
    //
    // والآن كل ما يميّز لعبة عن أخرى يُقرأ من تسجيلها: هل تدعم البوتات، هل
    // تعرف البدء، هل تعرف الإيقاف، هل مباراتها جارية. والقرارات نفسها في
    // `ImportedGameIntegration` — دوال خالصة تُحرس بالاختبار لا بالعين.
    final strings = AppStrings.of(context);
    final isMatchActive = importedGame?.isMatchActive(room) ?? false;
    final isPaused = importedGame?.isPaused(room) ?? false;
    final presentBots = importedGame?.presentBots(room: room).length ?? 0;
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
                  title: Text(strings.text('إجراءات الغرفة')),
                  trailing: IconButton(
                    tooltip: strings.text('إغلاق'),
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    icon: const Icon(Icons.close_outlined),
                  ),
                ),
                // **أول عنصر بعد العنوان (قرار المالك):** معلومات الجولة قبل
                // بقية الإجراءات، وللاعبين كلهم لا للمالك وحده.
                if (importedGame?.roundInfoEntry != null)
                  importedGame!.roundInfoEntry!(
                    room: room,
                    currentUserId: userId,
                  ),
            ListTile(
              leading: const Icon(Icons.group_outlined),
              title: Text(strings.text('من في الغرفة')),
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
            ..._joinRequestTiles(
              context,
              sheetContext,
              room,
              userId,
              isOwner,
              pendingRequests,
            ),
            if (ImportedGameIntegration.shouldOfferStartGame(
              hasStartGame: importedGame?.showStartGame != null,
              canManage: canManageGame,
              isMatchActive: isMatchActive,
            ))
              ListTile(
                leading: const Icon(Icons.play_circle_outline),
                title: Text(strings.text('بدء اللعبة')),
                onTap: () async {
                  Navigator.of(sheetContext).pop();
                  await importedGame!.showStartGame!(
                    context: context,
                    room: room,
                    currentUserId: userId,
                  );
                },
              ),
            if (ImportedGameIntegration.shouldOfferLiveControls(
              hasStopGame: importedGame?.stopGame != null,
              canManage: canManageGame,
              isMatchActive: isMatchActive,
            ))
              ListTile(
                leading: const Icon(Icons.stop_circle_outlined),
                title: Text(strings.text('إيقاف اللعبة')),
                subtitle: Text(strings.text('إنهاء المباراة الحالية بالكامل')),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  importedGame!.stopGame!(room: room);
                  Accessibility.announce(
                    context,
                    strings.text('تم إيقاف اللعبة.'),
                  );
                },
              ),
            if (ImportedGameIntegration.shouldOfferPauseControl(
              hasPauseGame: importedGame?.pauseGame != null,
              hasResumeGame: importedGame?.resumeGame != null,
              canManage: canManageGame,
              isMatchActive: isMatchActive,
            ))
              ListTile(
                leading: Icon(
                  isPaused
                      ? Icons.play_circle_outline
                      : Icons.pause_circle_outline,
                ),
                title: Text(
                  strings.text(
                    isPaused ? 'تشغيل اللعبة' : 'إيقاف اللعبة مؤقتاً',
                  ),
                ),
                subtitle: Text(
                  strings.text(
                    isPaused
                        ? 'استئناف المباراة من نفس النتيجة'
                        : 'إيقاف مؤقت للحديث مع الحفاظ على النتيجة',
                  ),
                ),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  if (isPaused) {
                    importedGame!.resumeGame!(room: room);
                    Accessibility.announce(
                      context,
                      strings.text('تم استئناف تشغيل اللعبة.'),
                    );
                  } else {
                    importedGame!.pauseGame!(room: room);
                    Accessibility.announce(
                      context,
                      strings.text(
                        'تم إيقاف اللعبة مؤقتاً. يمكنكم التحدث مع بقاء النتيجة.',
                      ),
                    );
                  }
                },
              ),
            if (importedGame?.showHowToPlay != null)
              ListTile(
                leading: const Icon(Icons.help_outline),
                title: Text(strings.text('كيفية لعب اللعبة')),
                onTap: () async {
                  Navigator.of(sheetContext).pop();
                  await importedGame!.showHowToPlay!(
                    context: context,
                    room: room,
                    currentUserId: userId,
                  );
                },
              ),
            if (ImportedGameIntegration.shouldOfferAddBot(
              supportsBots: importedGame?.supportsBots ?? false,
              hasAddBot: importedGame?.showAddBot != null,
              isOwner: isOwner,
              isMatchActive: isMatchActive,
              presentBots: presentBots,
              maxBots: ((importedGame?.maximumPlayers ?? 2) - 1).clamp(1, 3),
            ))
              ListTile(
                leading: const Icon(Icons.smart_toy_outlined),
                title: Text(strings.text('إضافة بوت')),
                onTap: () async {
                  Navigator.of(sheetContext).pop();
                  await importedGame!.showAddBot!(
                    context: context,
                    room: room,
                    currentUserId: userId,
                  );
                },
              ),

            if (isOwner)
              ListTile(
                leading: const Icon(Icons.lock_outline),
                title: Text(
                  room.privacy == RoomPrivacy.public
                      ? strings.text('جعل الغرفة خاصة')
                      : strings.text('جعل الغرفة عامة'),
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
            if (isOwner) ...[
              ListTile(
                leading: const Icon(Icons.person_add_alt_1_outlined),
                title: Text(strings.text('دعوة أصدقاء')),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  _showInviteFriends(context, room);
                },
              ),
              if (room.type == RoomTableType.voiceTable)
                ListTile(
                  leading: const Icon(Icons.topic_outlined),
                  title: Text(strings.text('تغيير موضوع الغرفة')),
                  onTap: () async {
                    Navigator.of(sheetContext).pop();
                    await _editTopic(context, controller, room);
                  },
                ),
            ],
            _buildMoveToAnotherGameTile(
              context,
              sheetContext: sheetContext,
              room: room,
            ),
            ListTile(
              leading: const Icon(Icons.logout_outlined),
              title: Text(strings.text('مغادرة الغرفة')),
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

  Widget _buildMoveToAnotherGameTile(
    BuildContext context, {
    required BuildContext sheetContext,
    required Room room,
  }) {
    final strings = AppStrings.of(context);
    return ListTile(
      leading: const Icon(Icons.swap_horiz_rounded),
      title: Text(strings.text('الانتقال إلى لعبة أخرى')),
      onTap: () async {
        Navigator.of(sheetContext).pop();
        await _openMoveToAnotherGameFlow(context, room: room);
      },
    );
  }

  IconData _roomIconForGameChoice(RoomTableType type) =>
      ImportedGamesRegistry.roomIconFor(type);

  Future<void> _openMoveToAnotherGameFlow(
    BuildContext context, {
    required Room room,
  }) async {
    final user = ref.read(authControllerProvider).user;
    if (user == null || _isExecutingRoomMove || _isLeavingRoom) return;
    final choices = gameCatalog
        .where(
          (game) =>
              game.availability == GameAvailability.available &&
              game.roomType != null &&
              game.roomType != room.type,
        )
        .toList(growable: false);
    final selectedGame = await showGamePlanetModalBottomSheet<GameDefinition>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      showDragHandle: false,
      isScrollControlled: true,
      builder: (pickerContext) {
        final pickerStrings = AppStrings.of(pickerContext);
        final lang = Localizations.localeOf(pickerContext).languageCode;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ListTile(
                  title: Semantics(
                    header: true,
                    child: Text(
                      pickerStrings.text('اختيار اللعبة المراد الانتقال إليها'),
                      style: Theme.of(pickerContext).textTheme.titleMedium,
                    ),
                  ),
                  trailing: IconButton(
                    tooltip: pickerStrings.text('إغلاق'),
                    onPressed: () => Navigator.of(pickerContext).pop(),
                    icon: const Icon(Icons.close_outlined),
                  ),
                ),
                if (choices.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      pickerStrings.text('لا توجد ألعاب أخرى متاحة حالياً.'),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: choices.length,
                      itemBuilder: (itemContext, index) {
                        final game = choices[index];
                        final gameType = game.roomType!;
                        return ListTile(
                          leading: Icon(_roomIconForGameChoice(gameType)),
                          title: Text(game.titleFor(lang)),
                          onTap: () => Navigator.of(pickerContext).pop(game),
                        );
                      },
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(pickerContext).pop(),
                    child: Text(pickerStrings.text('إلغاء')),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (selectedGame == null || !mounted || !context.mounted) return;
    final targetType = selectedGame.roomType;
    if (targetType == null) return;
    final lang = Localizations.localeOf(context).languageCode;
    final targetTitle = selectedGame.titleFor(lang);
    final confirmed = await showGamePlanetDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final dialogStrings = AppStrings.of(dialogContext);
        return AlertDialog(
          title: Text(dialogStrings.text('الانتقال إلى لعبة أخرى')),
          content: Text(
            dialogStrings.text('هل تريد الانتقال إلى {game}؟', {
              'game': targetTitle,
            }),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(dialogStrings.text('لا')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(dialogStrings.text('نعم')),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted || !context.mounted) return;
    await _executeInitiatorRoomMove(
      context,
      sourceRoom: room,
      user: user,
      targetType: targetType,
      targetTitle: targetTitle,
    );
  }

  Future<void> _executeInitiatorRoomMove(
    BuildContext context, {
    required Room sourceRoom,
    required AppUser user,
    required RoomTableType targetType,
    required String targetTitle,
  }) async {
    if (_isExecutingRoomMove || _isLeavingRoom) return;
    _isExecutingRoomMove = true;
    final strings = AppStrings.of(context);
    final roomsController = ref.read(roomsControllerProvider.notifier);
    final safeName = targetTitle.trim().isEmpty
        ? 'غرفة الدردشة'
        : (targetTitle.trim().length > 60
              ? targetTitle.trim().substring(0, 60)
              : targetTitle.trim());
    final safeTopic = sourceRoom.topic.trim().isEmpty
        ? 'عام'
        : (sourceRoom.topic.trim().length > 30
              ? sourceRoom.topic.trim().substring(0, 30)
              : sourceRoom.topic.trim());
    final targetPrivacy = sourceRoom.privacy == RoomPrivacy.private
        ? RoomPrivacy.private
        : RoomPrivacy.public;
    final requiresKnock = targetPrivacy == RoomPrivacy.private;

    try {
      final createdRoom = await roomsController.create(
        owner: user,
        name: safeName,
        topic: safeTopic,
        privacy: targetPrivacy,
        requiresKnock: requiresKnock,
        accessMode: RoomAccessMode.knock,
        type: targetType,
        moveSourceRoomId: sourceRoom.id,
      );
      final now = DateTime.now().toUtc();
      final offerId = '${now.microsecondsSinceEpoch}-${user.id}';
      _handledMoveOfferIds.add(offerId);
      final otherHumansExist = sourceRoom.members.any(
        (m) => !m.isBot && m.userId != user.id,
      );
      if (otherHumansExist) {
        await roomsController.publishMoveOffer(
          sourceRoomId: sourceRoom.id,
          offer: RoomMoveOffer(
            id: offerId,
            initiatorId: user.id,
            initiatorName: user.displayName,
            targetRoomId: createdRoom.id,
            targetRoomName: safeName,
            targetRoomType: targetType,
            createdAt: now,
            expiresAt: now.add(const Duration(minutes: 3)),
          ),
        );
      }
      if (!mounted || !context.mounted) return;
      Accessibility.announce(
        context,
        strings.text('جارٍ الانتقال إلى {game}...', {'game': targetTitle}),
      );
      await _leaveSourceRoomAndNavigateToTarget(
        sourceRoom: sourceRoom,
        userId: user.id,
        targetRoomId: createdRoom.id,
      );
    } catch (_) {
      _isExecutingRoomMove = false;
      if (!mounted || !context.mounted) return;
      final errorMessage = strings.text('تعذر إتمام الانتقال إلى الغرفة الجديدة.');
      Accessibility.announce(context, errorMessage);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        SnackBar(content: Text(errorMessage)),
      );
    }
  }

  void _scheduleIncomingMoveOfferCheck({
    required Room room,
    required AppUser user,
    required List<RoomMoveOffer> offers,
  }) {
    if (_isMovePromptOpen || _isExecutingRoomMove || _isLeavingRoom) return;
    if (offers.isEmpty) return;
    final now = DateTime.now().toUtc();
    final membership = room.members
        .where((member) => member.userId == user.id)
        .firstOrNull;
    final joinedCutoff = (membership?.joinedAt ?? now).subtract(
      const Duration(seconds: 5),
    );
    final pending = offers.where((offer) {
      if (offer.initiatorId == user.id) return false;
      if (_handledMoveOfferIds.contains(offer.id)) return false;
      if (!offer.isActiveAt(now)) return false;
      return !offer.createdAt.isBefore(joinedCutoff);
    }).firstOrNull;
    if (pending == null) return;
    _handledMoveOfferIds.add(pending.id);
    _isMovePromptOpen = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || _isLeavingRoom || _isExecutingRoomMove) {
        _isMovePromptOpen = false;
        return;
      }
      unawaited(
        _showIncomingMoveOfferPrompt(
          sourceRoom: room,
          user: user,
          offer: pending,
        ),
      );
    });
  }

  Future<void> _showIncomingMoveOfferPrompt({
    required Room sourceRoom,
    required AppUser user,
    required RoomMoveOffer offer,
  }) async {
    try {
      final openSheet = _activeActionsSheetContext;
      if (openSheet != null && openSheet.mounted) {
        Navigator.of(openSheet).pop();
        _activeActionsSheetContext = null;
      }
      if (!mounted || !context.mounted || _isLeavingRoom || _isExecutingRoomMove) {
        return;
      }
      final lang = Localizations.localeOf(context).languageCode;
      final localizedGameTitle =
          GameRegistry.byRoomType(offer.targetRoomType)?.titleFor(lang) ??
          offer.targetRoomName;
      final accepted = await showGamePlanetDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          final dialogStrings = AppStrings.of(dialogContext);
          return AlertDialog(
            title: Text(dialogStrings.text('طلب انتقال جماعي')),
            content: Text(
              dialogStrings.text('هل تريد الانتقال مع {name} إلى {game}؟', {
                'name': offer.initiatorName,
                'game': localizedGameTitle,
              }),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(dialogStrings.text('لا')),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(dialogStrings.text('نعم')),
              ),
            ],
          );
        },
      );
      if (accepted != true || !mounted || !context.mounted) return;
      if (_isExecutingRoomMove || _isLeavingRoom) return;
      _isExecutingRoomMove = true;
      final roomsController = ref.read(roomsControllerProvider.notifier);
      final joinResult = await roomsController.joinViaMoveOffer(
        sourceRoomId: sourceRoom.id,
        targetRoomId: offer.targetRoomId,
        user: user,
      );
      if (joinResult != RoomJoinResult.joined &&
          joinResult != RoomJoinResult.alreadyMember) {
        _isExecutingRoomMove = false;
        if (!mounted || !context.mounted) return;
        final errorMessage = AppStrings.of(
          context,
        ).text('تعذر إتمام الانتقال إلى الغرفة الجديدة.');
        Accessibility.announce(context, errorMessage);
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(content: Text(errorMessage)),
        );
        return;
      }
      if (!mounted || !context.mounted) return;
      Accessibility.announce(
        context,
        AppStrings.of(context).text('جارٍ الانتقال إلى {game}...', {
          'game': localizedGameTitle,
        }),
      );
      await _leaveSourceRoomAndNavigateToTarget(
        sourceRoom: sourceRoom,
        userId: user.id,
        targetRoomId: offer.targetRoomId,
      );
    } finally {
      _isMovePromptOpen = false;
    }
  }

  Future<void> _showInviteFriends(BuildContext context, Room room) async {
    final currentUser = ref.read(authControllerProvider).user;
    if (currentUser == null) {
      return;
    }
    await showGamePlanetModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      showDragHandle: false,
      builder: (sheetContext) => SafeArea(
        child: Consumer(
          builder: (_, ref, _) {
            final friendships = ref.watch(friendshipsProvider(currentUser.id));
            final directory = ref.watch(onlineDirectoryProvider);
            return friendships.when(
              loading: () => const SizedBox(
                height: 160,
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  AppStrings.of(sheetContext)
                      .text('تعذر تحميل الأصدقاء المتصلين. حاول مرة أخرى.'),
                ),
              ),
              data: (relations) {
                final friends = relations
                    .where(
                      (relation) =>
                          relation.status == FriendshipStatus.accepted,
                    )
                    .toList(growable: false);
                if (friends.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      AppStrings.of(sheetContext)
                          .text('لا يوجد أصدقاء لدعوتهم حالياً.'),
                    ),
                  );
                }
                final dirUsers =
                    directory.asData?.value ?? const <DirectoryUser>[];
                final dirMap = {for (final u in dirUsers) u.id: u};

                final sortedFriends = friends.toList()
                  ..sort((a, b) {
                    final aDir = dirMap[a.user.id];
                    final bDir = dirMap[b.user.id];
                    final aOnline =
                        (aDir != null && aDir.presence == 'online') ||
                        a.user.presence == Presence.online;
                    final bOnline =
                        (bDir != null && bDir.presence == 'online') ||
                        b.user.presence == Presence.online;
                    if (aOnline && !bOnline) return -1;
                    if (!aOnline && bOnline) return 1;
                    return a.user.displayName.compareTo(b.user.displayName);
                  });

                final strings = AppStrings.of(sheetContext);
                final locale = Localizations.localeOf(sheetContext)
                    .languageCode;

                String friendPresenceLabel(
                  Friendship relation,
                  DirectoryUser? dir,
                ) {
                  if (dir != null && dir.presence == 'online') {
                    // **لا تُعِد كتابة المنطق هنا.** كان مكتوباً في هذا الموضع
                    // وفي شاشة الأصدقاء المتصلين معاً، فأُصلح أحدهما وبقي الآخر
                    // على السلوك القديم («غرفة خاصة» بلا نوع). المصدر الآن
                    // `friendRoomStatus` وحده.
                    if (dir.room != null) {
                      return friendRoomStatus(
                        strings: strings,
                        languageCode: locale,
                        displayName: dir.displayName,
                        room: dir.room,
                      );
                    }
                    return strings.text('متصل الآن');
                  }
                  return switch (relation.user.presence) {
                    Presence.online => strings.text('متصل الآن'),
                    Presence.away => strings.text('غير متاح حالياً'),
                    Presence.offline => strings.text('غير متصل'),
                  };
                }

                final items = <Widget>[
                  ListTile(
                    title: Text(strings.text('دعوة أصدقاء')),
                    trailing: IconButton(
                      tooltip: strings.text('إغلاق'),
                      onPressed: () => Navigator.of(sheetContext).pop(),
                      icon: const Icon(Icons.close_outlined),
                    ),
                    subtitle: Text(
                      strings.text(
                        'اختر صديقاً لإرسال دعوة صالحة لمدة ثلاث دقائق.',
                      ),
                    ),
                  ),
                  for (final relation in sortedFriends) ...[
                    () {
                      final dir = dirMap[relation.user.id];
                      final status = friendPresenceLabel(relation, dir);
                      final isOnline =
                          (dir != null && dir.presence == 'online') ||
                          relation.user.presence == Presence.online;
                      final isInRoom =
                          dir?.room != null ||
                          dir?.friendRoomId.isNotEmpty == true;
                      return ListTile(
                        leading: Icon(
                          isInRoom
                              ? Icons.sports_esports_outlined
                              : isOnline
                              ? Icons.person
                              : Icons.person_outline,
                        ),
                        title: Text(relation.user.displayName),
                        subtitle: Text(status),
                        trailing: const Icon(Icons.send_outlined),
                        onTap: () => _sendRoomInvitation(
                          context: context,
                          sheetContext: sheetContext,
                          room: room,
                          recipient: relation.user,
                        ),
                      );
                    }(),
                  ],
                ];
                return ListView.builder(
                  shrinkWrap: true,
                  itemCount: items.length,
                  itemBuilder: (context, index) => items[index],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> _sendRoomInvitation({
    required BuildContext context,
    required BuildContext sheetContext,
    required Room room,
    required AppUser recipient,
  }) async {
    final sender = ref.read(authControllerProvider).user;
    if (sender == null) {
      return;
    }
    // إغلاق قائمة الأصدقاء فوراً — وهو **ليس ادّعاء نجاح** بل إنهاء تفاعل.
    // أمّا الصوت والإعلان فبعد `await` لا قبله: `inviteSent` صوت نجاح، وإعلان
    // «تمت الدعوة» قبل الإرسال ثم فشله = إفادة كاذبة يتبعها تناقض لقارئ الشاشة.
    unawaited(HapticFeedback.lightImpact());
    if (sheetContext.mounted) {
      Navigator.of(sheetContext).pop();
    }
    try {
      await ref
          .read(roomInvitationRepositoryProvider)
          .sendInvitation(
            sender: sender,
            recipient: recipient,
            roomId: room.id,
            roomName: room.name,
          );
      if (context.mounted) {
        unawaited(ref.read(audioFeedbackProvider).play(AppSound.inviteSent));
        Accessibility.announce(
          context,
          AppStrings.of(context).text('تمت دعوة {name} إلى الغرفة.', {
            'name': recipient.displayName,
          }),
        );
      }
    } on StateError catch (error) {
      if (context.mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).errorText(error.message),
        );
      }
    } on FirebaseException catch (error) {
      if (context.mounted) {
        final strings = AppStrings.of(context);
        final message = error.code == 'permission-denied'
            ? strings.text(
                'تعذر إرسال الدعوة بسبب رفض الصلاحية أو اختلاف وقت الجهاز.',
              )
            : strings.text('تعذر إرسال الدعوة. حاول مرة أخرى.');
        Accessibility.announce(context, message);
      }
    }
  }

}

class _PrivateRoomAccessChoice {
  const _PrivateRoomAccessChoice(this.accessMode, this.password);

  final RoomAccessMode accessMode;
  final String password;
}
