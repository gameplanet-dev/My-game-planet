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

  Future<void> _showParticipants(
    BuildContext context,
    Room room, {
    required String userId,
    required bool isOwner,
    required List<BannedRoomMember> bannedMembers,
  }) {
    final liveMatch = room.type == RoomTableType.goalball
        ? ref.read(goalballLiveClientProvider).current
        : null;
    final ninetyNineMatch = room.type == RoomTableType.ninetyNine
        ? ref.read(ninetyNineLiveClientProvider).current
        : null;
    final activeGamePlayerIds = <String>{
      if (liveMatch?.isLive == true) ...{
        liveMatch!.playerOneId,
        liveMatch.playerTwoId,
        ...liveMatch.teamAIds,
        ...liveMatch.teamBIds,
      },
      if (ninetyNineMatch?.isLive == true)
        ...ninetyNineMatch!.participants
            .where((participant) => !participant.isBot)
            .map((participant) => participant.id),
      ...?ImportedGamesRegistry.byRoomType(room.type)?.activePlayerIds
          ?.call(room: room),
    }..removeWhere((id) => id.isEmpty);
    final importedGameForBots = ImportedGamesRegistry.byRoomType(room.type);
    return showGamePlanetModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      showDragHandle: false,
      builder: (sheetContext) => SafeArea(
        child: Consumer(
          builder: (consumerContext, ref, _) {
            final voiceState = ref.watch(voiceRoomControllerProvider);
            final currentRoom =
                ref.watch(roomDetailsProvider(room.id)).asData?.value ?? room;
            final effectiveIsOwner = currentRoom.isOwner(userId);
            final currentBannedBots = <_RoomBotEntry>[
              for (final b in liveMatch?.bannedBots ?? const [])
                _RoomBotEntry.fromGoalball(b),
              for (final b in ninetyNineMatch?.bannedBots ?? const [])
                _RoomBotEntry.fromNinetyNine(b),
              if (importedGameForBots?.bannedBots != null)
                for (final b in importedGameForBots!.bannedBots!(
                  room: currentRoom,
                ))
                  _RoomBotEntry.fromImportedGame(b),
            ];
            return ListView(
              shrinkWrap: true,
              children: [
                ListTile(
                  title: Text(AppStrings.of(context).text('من في الغرفة')),
                  trailing: IconButton(
                    tooltip: AppStrings.of(context).text('إغلاق'),
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    icon: const Icon(Icons.close_outlined),
                  ),
                ),
                // **أول مدخل بعد العنوان وقبل قائمة الأعضاء** كما طلبه
                // المستخدم. وموضعه هنا مقصود: من يفتح «من في الغرفة» ليعرف
                // ما جرى في غيابه يجده قبل أن يمشي على قائمة أسماء طويلة.
                //
                // **ويفتح بـ`push` لا باستبدال:** فتبقى هذه النافذة خلفه
                // ويرجع إليها زرّ الرجوع في الشاشة، بدل أن يعود إلى تفاصيل
                // الغرفة ويبدأ من جديد.
                ListTile(
                  leading: const Icon(Icons.history_outlined),
                  title: Text(AppStrings.of(context).text('سجل الغرفة')),
                  subtitle: Text(
                    AppStrings.of(context).text('من انضم وغادر وما جرى'),
                  ),
                  trailing: Icon(
                    Directionality.of(context) == TextDirection.rtl
                        ? Icons.chevron_left
                        : Icons.chevron_right,
                  ),
                  onTap: () {
                    // **لا `pop` قبل الدفع** خلافاً لبقية المداخل: النافذة
                    // تبقى في المكدّس كي يرجع إليها زرّ الرجوع.
                    context.push(AppRoutes.roomLog(currentRoom.id));
                  },
                ),
                if (effectiveIsOwner)
                  ListTile(
                    leading: const Icon(Icons.block_outlined),
                    title: Text(AppStrings.of(context).text('قائمة المحظورين')),
                    subtitle: Text(
                      AppStrings.of(context).text('عدد المحظورين: {count}', {
                        'count':
                            bannedMembers.length + currentBannedBots.length,
                      }),
                    ),
                    trailing: Icon(
                      Directionality.of(context) == TextDirection.rtl
                          ? Icons.chevron_left
                          : Icons.chevron_right,
                    ),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _showBannedMembers(
                        context,
                        currentRoom,
                        bannedMembers,
                        bannedBots: currentBannedBots,
                      );
                    },
                  ),
                if (effectiveIsOwner)
                  ListTile(
                    leading: const Icon(Icons.mic_none_outlined),
                    title: Text(
                      AppStrings.of(context).text('إعدادات الدردشة الصوتية'),
                    ),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      context.push(AppRoutes.voiceChatSettings(currentRoom.id));
                    },
                  ),
                if (effectiveIsOwner)
                  ListTile(
                    leading: const Icon(Icons.chat_outlined),
                    title: Text(
                      AppStrings.of(context).text('إعدادات الدردشة الكتابية'),
                    ),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      context.push(AppRoutes.textChatSettings(currentRoom.id));
                    },
                  ),
                for (final bot in [
                  if (liveMatch?.botParticipant != null)
                    _RoomBotEntry.fromGoalball(liveMatch!.botParticipant!),
                  for (final b in ninetyNineMatch?.botParticipants ?? const [])
                    _RoomBotEntry.fromNinetyNine(b),
                  // **بوتات أي لعبة مستوردة من تسجيلها.** كان الشرط هنا
                  // مثبّتاً على حجر ورقة مقص وحده ويقرأ عميلها بالاسم، فبوت
                  // اللعبة الجديدة لا يظهر في «من في الغرفة» أبداً — ولا
                  // يُطرد ولا يُحظر، لأن القائمة التي تُدار منها هي هذه.
                  for (final b
                      in importedGameForBots?.presentBots(room: currentRoom) ??
                          const <Map<String, dynamic>>[])
                    _RoomBotEntry.fromImportedGame(b),
                ])
                  ListTile(
                    leading: const Icon(Icons.smart_toy_outlined),
                    title: Text(bot.displayName),
                    subtitle: Text(AppStrings.of(context).text('بوت، خصم آلي')),
                    trailing: effectiveIsOwner
                        ? Icon(
                            Directionality.of(context) == TextDirection.rtl
                                ? Icons.chevron_left
                                : Icons.chevron_right,
                          )
                        : null,
                    onTap: effectiveIsOwner
                        ? () {
                            Navigator.of(sheetContext).pop();
                            _showRoomBotActions(
                              context,
                              bot,
                              room: currentRoom,
                            );
                          }
                        : null,
                  ),
                for (final member in currentRoom.members)
                  _buildParticipantTile(
                    context,
                    sheetContext,
                    room: currentRoom,
                    member: member,
                    userId: userId,
                    isOwner: effectiveIsOwner,
                    activeGamePlayerIds: activeGamePlayerIds,
                    voiceState: voiceState,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildParticipantTile(
    BuildContext context,
    BuildContext sheetContext, {
    required Room room,
    required RoomMember member,
    required String userId,
    required bool isOwner,
    required Set<String> activeGamePlayerIds,
    required VoiceRoomState voiceState,
  }) {
    final isVoiceConnected =
        member.voiceConnectionStatus == RoomVoiceConnectionStatus.connected;
    final isLocalUser = member.userId == userId;
    final isOwnerMuted =
        !room.isOwner(member.userId) &&
        (room.muteAllMembers || member.isVoiceMutedByOwner);
    final isSelfMuted = isLocalUser
        ? voiceState.isMicrophoneMuted
        : voiceState.mutedUids.contains(agoraUidForUserId(member.userId));
    final isSpeaking =
        isVoiceConnected &&
        voiceState.status == VoiceConnectionStatus.connected &&
        !isOwnerMuted &&
        !isSelfMuted &&
        (isLocalUser
            ? voiceState.isLocalSpeaking
            : voiceState.speakingUids.contains(
                agoraUidForUserId(member.userId),
              ));

    // شدّة صوت هذا العضو تحديداً. الحدّ الأدنى مطلوب: لو وصلت الحالة
    // الثنائية «يتحدث» قبل أول قراءة شدّة (أو غاب المستخدم من الخريطة
    // للحظة) تبقى الحلقة ظاهرة بدل أن تختفي رغم أن العضو يتحدث فعلاً.
    final rawLevel = isLocalUser
        ? voiceState.localAudioLevel
        : voiceState.speakingLevels[agoraUidForUserId(member.userId)] ?? 0;
    final speakingLevel = isSpeaking ? (rawLevel <= 0 ? 0.35 : rawLevel) : 0.0;

    final Widget leadingIcon;
    if (isOwnerMuted) {
      leadingIcon = Icon(Icons.mic_off, color: context.gp.muted);
    } else if (isVoiceConnected && isSelfMuted) {
      leadingIcon = Icon(Icons.mic_off, color: context.gp.offline);
    } else if (isSpeaking) {
      leadingIcon = Icon(Icons.mic, color: context.gp.online);
    } else if (isVoiceConnected) {
      leadingIcon = Icon(Icons.mic_none_outlined, color: context.gp.offline);
    } else {
      leadingIcon = const Icon(Icons.person_outline);
    }

    return ListTile(
      leading: GpSpeakingRing(
        level: speakingLevel,
        enabled: isSpeaking,
        color: context.gp.online,
        padding: 4,
        // الإخفاء الدلالي صريح هنا كما كان قبل الحلقة: أيقونة الحالة
        // زخرفة، والمعنى يحمله نص الحالة في `subtitle`.
        child: ExcludeSemantics(child: leadingIcon),
      ),
      title: Text(member.displayName),
      subtitle: Text(
        _memberRoomStatus(
          member,
          room: room,
          voiceState: voiceState,
          currentUserId: userId,
        ),
      ),
      trailing: Icon(
        Directionality.of(context) == TextDirection.rtl
            ? Icons.chevron_left
            : Icons.chevron_right,
      ),
      onTap: () {
        Navigator.of(sheetContext).pop();
        _showParticipantProfile(
          context,
          room: room,
          member: member,
          currentUserId: userId,
          isOwner: isOwner,
          activeGamePlayerIds: activeGamePlayerIds,
        );
      },
    );
  }

  String _memberRoomStatus(
    RoomMember member, {
    Room? room,
    VoiceRoomState? voiceState,
    String? currentUserId,
  }) {
    final effectiveRoom =
        room ?? ref.read(roomDetailsProvider(widget.roomId)).asData?.value;
    final VoiceRoomState effectiveVoice =
        voiceState ?? ref.read(voiceRoomControllerProvider);
    final user = ref.read(authControllerProvider).user;
    final currentUid = currentUserId ?? user?.id;
    final isVoiceConnected =
        member.voiceConnectionStatus == RoomVoiceConnectionStatus.connected;
    final isLocalUser = currentUid != null && member.userId == currentUid;
    final isOwnerMuted =
        effectiveRoom != null &&
        !effectiveRoom.isOwner(member.userId) &&
        (effectiveRoom.muteAllMembers || member.isVoiceMutedByOwner);
    final isSelfMuted = isLocalUser
        ? effectiveVoice.isMicrophoneMuted
        : effectiveVoice.mutedUids.contains(agoraUidForUserId(member.userId));
    final isSpeaking =
        isVoiceConnected &&
        effectiveVoice.status == VoiceConnectionStatus.connected &&
        !isOwnerMuted &&
        !isSelfMuted &&
        (isLocalUser
            ? effectiveVoice.isLocalSpeaking
            : effectiveVoice.speakingUids.contains(
                agoraUidForUserId(member.userId),
              ));

    final String voiceStatusText;
    if (member.voiceConnectionStatus == RoomVoiceConnectionStatus.connected) {
      if (isOwnerMuted) {
        voiceStatusText = AppStrings.of(context)
            .text('داخل الدردشة الصوتية · الميكروفون مكتوم من المالك');
      } else if (effectiveVoice.status == VoiceConnectionStatus.connected) {
        if (isSelfMuted) {
          voiceStatusText = AppStrings.of(context)
              .text('داخل الدردشة الصوتية · الميكروفون مغلق');
        } else if (isSpeaking) {
          voiceStatusText = AppStrings.of(context)
              .text('داخل الدردشة الصوتية · يتحدث');
        } else {
          voiceStatusText = AppStrings.of(context)
              .text('داخل الدردشة الصوتية · صامت');
        }
      } else {
        voiceStatusText = AppStrings.of(context).text('داخل الدردشة الصوتية');
      }
    } else if (member.voiceConnectionStatus ==
        RoomVoiceConnectionStatus.connectionLost) {
      voiceStatusText = AppStrings.of(context)
          .text('فقد الاتصال بالدردشة الصوتية');
    } else {
      voiceStatusText = AppStrings.of(context).text('خارج الدردشة الصوتية');
    }

    final status = <String>[
      if (effectiveRoom?.isOwner(member.userId) ??
          member.role == RoomMemberRole.owner)
        AppStrings.of(context).text('مالك الغرفة')
      else if (effectiveRoom != null &&
          effectiveRoom.isGameManager(member.userId))
        AppStrings.of(context).text('مدير المباريات')
      else
        AppStrings.of(context).text('عضو'),
      if (member.roomConnectionStatus == RoomConnectionStatus.connectionLost)
        AppStrings.of(context).text('فاقد الاتصال بالغرفة')
      else
        AppStrings.of(context).text('متصل بالغرفة'),
      voiceStatusText,
      if (member.isGameListenerForcedByOwner ||
          member.role == RoomMemberRole.listener)
        AppStrings.of(context).text('وضع المتفرج المفرود')
      else if (member.isGameListener)
        AppStrings.of(context).text('وضع المتفرج'),
      if (isOwnerMuted &&
          member.voiceConnectionStatus != RoomVoiceConnectionStatus.connected)
        AppStrings.of(context).text('الميكروفون مكتوم من المالك'),
      if (effectiveRoom != null &&
          !effectiveRoom.isOwner(member.userId) &&
          (member.isTextBlocked || effectiveRoom.blockAllText))
        AppStrings.of(context).text('الدردشة الكتابية معطلة'),
    ];
    return status.join(' · ');
  }

  /// **ينفّذ أمر بوت: يُغلق أولاً، ثم يُرسل، ثم يُنطق الفشل إن وقع (ع١٧).**
  ///
  /// ── العطل الذي يُغلق هذه الدالة ──────────────────────────────────────────
  ///
  /// الأزرار الأربعة (`addBot` · `kickBot` · `banBot` · `unbanBot`) كانت
  /// تُنادى بلا حماية، ودوالّ العميل **ترمي استثناءً متزامناً**
  /// (`GoalballLiveException` / `NinetyNineLiveException`) حين لا تكون القناة
  /// مفتوحة بعد — وهذا يقع فعلاً: المستخدم يفتح الغرفة ويضغط «إضافة بوت» قبل
  /// اكتمال الاتصال الحي.
  ///
  /// والرمي كان يقع **قبل `Navigator.pop`**، فتبقى نافذة اختيار الصعوبة أو
  /// القائمة السفلية مفتوحة. والأثر على لاعب كفيف محدَّد: يضغط «عادي» فلا
  /// يحدث شيء، ولا يسمع سبباً، ويبقى في نافذة لا زرّ إغلاق لها في مسار
  /// `_showBotDifficultyDialog` (أزرارها اثنان، كلاهما يعيد نفس الفشل). فهو
  /// محبوس في نافذة بلا مخرج وبلا تفسير.
  ///
  /// **والمشكلة ليست في الاستثناء بل في ترتيب السطرين:** الإغلاق كان مشروطاً
  /// بنجاح الإرسال، وهو عكس الصحيح — النافذة أداة اختيار انتهت مهمّتها،
  /// ونتيجة الإرسال خبرٌ يُقال بعدها.
  ///
  /// **والقاعدة الآن:** يُغلق ما يجب إغلاقه أولاً، ثم يُنادى العميل، ثم يُعلَن
  /// الخطأ بجملة تقول ما يفعله اللاعب — ونصوص الاستثناءات في هذا المشروع
  /// عربية موجّهة للاعب أصلاً، فتُنطق كما هي بدل أن تُترجم إلى «حدث خطأ».
  void _runBotAction({
    required void Function() action,
    required List<BuildContext> closeFirst,
  }) {
    for (final target in closeFirst) {
      if (target.mounted) {
        Navigator.of(target).pop();
      }
    }
    try {
      action();
    } on GoalballLiveException catch (error) {
      Accessibility.announceGlobal(error.message);
    } on NinetyNineLiveException catch (error) {
      Accessibility.announceGlobal(error.message);
    } catch (_) {
      // بوت لعبة مستوردة أو فشل غير مصنَّف: جملة واحدة تقول ما يفعله اللاعب.
      // ولا يُذكر اسم الاستثناء: هو تفصيل تقني لا يملك اللاعب به فعلاً.
      if (mounted) {
        Accessibility.announceGlobal(
          AppStrings.of(context)
              .text('تعذر تنفيذ أمر البوت الآن. أعد المحاولة بعد لحظة.'),
        );
      }
    }
  }

  Future<void> _showRoomBotActions(
    BuildContext context,
    _RoomBotEntry bot, {
    Room? room,
  }) {
    return showGamePlanetModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      showDragHandle: false,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              leading: const Icon(Icons.smart_toy_outlined),
              title: Text(bot.displayName),
              subtitle: Text(AppStrings.of(context).text('بوت، خصم آلي')),
              trailing: IconButton(
                tooltip: AppStrings.of(context).text('إغلاق'),
                onPressed: () => Navigator.of(sheetContext).pop(),
                icon: const Icon(Icons.close_outlined),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.person_remove_outlined),
              title: Text(AppStrings.of(context).text('طرد البوت')),
              onTap: () {
                _runBotAction(
                  closeFirst: [sheetContext],
                  action: () {
                    final imported = room != null
                        ? ImportedGamesRegistry.byRoomType(room.type)
                        : null;
                    if (imported?.kickBot != null) {
                      imported!.kickBot!(room: room!, botId: bot.id);
                    } else if (bot.isNinetyNine) {
                      ref.read(ninetyNineLiveClientProvider).kickBot(bot.id);
                    } else {
                      ref.read(goalballLiveClientProvider).kickBot();
                    }
                  },
                );
                if (mounted) setState(() {});
              },
            ),
            ListTile(
              leading: const Icon(Icons.block_outlined),
              title: Text(
                AppStrings.of(context).text('حظر البوت من هذه الغرفة'),
              ),
              onTap: () {
                _runBotAction(
                  closeFirst: [sheetContext],
                  action: () {
                    final imported = room != null
                        ? ImportedGamesRegistry.byRoomType(room.type)
                        : null;
                    if (imported?.banBot != null) {
                      imported!.banBot!(room: room!, botId: bot.id);
                    } else if (bot.isNinetyNine) {
                      ref.read(ninetyNineLiveClientProvider).banBot(bot.id);
                    } else {
                      ref.read(goalballLiveClientProvider).banBot();
                    }
                  },
                );
                if (mounted) setState(() {});
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showBotDifficultyDialog({
    required BuildContext context,
    required BuildContext sheetContext,
    required Room room,
  }) {
    return showGamePlanetDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppStrings.of(context).text('اختيار البوت')),
        actions: [
          FilledButton(
            onPressed: () => _addGoalballBot(
              dialogContext: dialogContext,
              sheetContext: sheetContext,
              room: room,
              difficulty: 'normal',
            ),
            child: Text(AppStrings.of(context).text('عادي')),
          ),
          FilledButton(
            onPressed: () => _addGoalballBot(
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
  }

  Future<void> _showBannedMembers(
    BuildContext context,
    Room room,
    List<BannedRoomMember> bannedMembers, {
    required List<_RoomBotEntry> bannedBots,
  }) {
    final controller = ref.read(roomsControllerProvider.notifier);
    return showGamePlanetModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      showDragHandle: false,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(AppStrings.of(context).text('قائمة المحظورين')),
              trailing: IconButton(
                tooltip: AppStrings.of(context).text('إغلاق'),
                onPressed: () => Navigator.of(sheetContext).pop(),
                icon: const Icon(Icons.close_outlined),
              ),
            ),
            if (bannedMembers.isEmpty && bannedBots.isEmpty)
              ListTile(
                title: Text(
                  AppStrings.of(context).text('لا يوجد أعضاء محظورون.'),
                ),
              ),
            for (final member in bannedMembers)
              ListTile(
                leading: const Icon(Icons.person_off_outlined),
                title: Text(member.displayName),
                subtitle: Text('@${member.handle}'),
                trailing: const Icon(Icons.lock_open_outlined),
                onTap: () async {
                  final approved = await _confirmOwnerAction(
                    context,
                    AppStrings.of(context).text('فك الحظر'),
                    AppStrings.of(context).text('هل تريد فك الحظر عن {name}؟', {
                      'name': member.displayName,
                    }),
                  );
                  if (approved != true) {
                    return;
                  }
                  await controller.unbanMember(
                    roomId: room.id,
                    memberId: member.userId,
                  );
                  if (sheetContext.mounted) {
                    Navigator.of(sheetContext).pop();
                  }
                },
              ),
            for (final bot in bannedBots)
              ListTile(
                leading: const Icon(Icons.smart_toy_outlined),
                // اسم البوت يمرّ بالمعجم: أحد مصادره الاسم الاحتياطي
                // `'بوت محظور'` الذي يكتبه `game_live_client.banBot` بلا
                // `BuildContext` — فيُترجم هنا حيث السياق متاح. والاسم الحقيقي
                // لا يطابق أي مفتاح فيُعاد كما هو.
                title: Text(AppStrings.of(context).text(bot.displayName)),
                subtitle: Text(AppStrings.of(context).text('بوت، خصم آلي')),
                trailing: const Icon(Icons.lock_open_outlined),
                onTap: () {
                  _runBotAction(
                    closeFirst: [sheetContext],
                    action: () {
                      final imported = ImportedGamesRegistry.byRoomType(
                        room.type,
                      );
                      if (imported?.unbanBot != null) {
                        imported!.unbanBot!(room: room, botId: bot.id);
                      } else if (bot.isNinetyNine) {
                        ref.read(ninetyNineLiveClientProvider).unbanBot(bot.id);
                      } else {
                        ref.read(goalballLiveClientProvider).unbanBot(bot.id);
                      }
                    },
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showJoinRequests(
    BuildContext context,
    Room room,
    List<RoomJoinRequest> requests, {
    bool canOpen = false,
  }) {
    final controller = ref.read(roomsControllerProvider.notifier);
    return showGamePlanetModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      showDragHandle: false,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(AppStrings.of(context).text('هناك أحد يدق')),
              subtitle: canOpen
                  ? null
                  : Text(
                      AppStrings.of(context)
                          .text('فتح الباب من صلاحيات مالك الغرفة وحده.'),
                    ),
              trailing: IconButton(
                tooltip: AppStrings.of(context).text('إغلاق'),
                onPressed: () => Navigator.of(sheetContext).pop(),
                icon: const Icon(Icons.close_outlined),
              ),
            ),
            for (final request in requests)
              ListTile(
                leading: const Icon(Icons.doorbell_outlined),
                title: Text(request.displayName),
                subtitle: Text('@${request.handle}'),
                // لغير المالك: عنصر سرديّ لا زرّ — يُقرأ الاسم بصوت عالٍ
                // ويُغلق الورقة، بلا أي مسار لفتح الباب.
                enabled: canOpen,
                onTap: !canOpen
                    ? () {
                        Accessibility.announce(
                          context,
                          AppStrings.of(context).text(
                            '{name} يدق الباب. فتح الباب من صلاحيات مالك الغرفة وحده.',
                            {'name': request.displayName},
                          ),
                        );
                      }
                    : () async {
                        final shouldOpen = await showGamePlanetDialog<bool>(
                          context: context,
                          barrierDismissible: false,
                          builder: (dialogContext) => AlertDialog(
                            title: Text(
                              AppStrings.of(context).text(
                                'هل تريد فتح الباب لـ {name}؟',
                                {'name': request.displayName},
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(dialogContext).pop(false),
                                child: Text(
                                  AppStrings.of(context).text('إلغاء'),
                                ),
                              ),
                              FilledButton(
                                onPressed: () =>
                                    Navigator.of(dialogContext).pop(true),
                                child: Text(AppStrings.of(context).text('نعم')),
                              ),
                            ],
                          ),
                        );
                        if (shouldOpen == true) {
                          try {
                            await controller.approveJoinRequest(
                              roomId: room.id,
                              userId: request.userId,
                            );
                            await ref
                                .read(audioFeedbackProvider)
                                .play(AppSound.doorOpen);
                            if (context.mounted) {
                              Accessibility.announce(
                                context,
                                AppStrings.of(context).text('تم فتح الباب.'),
                              );
                            }
                          } on StateError catch (error) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    AppStrings.of(context)
                                        .errorText(error.message),
                                  ),
                                ),
                              );
                            }
                          } catch (_) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    AppStrings.of(context)
                                        .text('تعذر فتح الباب. حاول مرة أخرى.'),
                                  ),
                                ),
                              );
                            }
                          }
                        } else if (shouldOpen == false) {
                          try {
                            await controller.rejectJoinRequest(
                              roomId: room.id,
                              userId: request.userId,
                            );
                          } catch (_) {}
                        }
                        if (sheetContext.mounted) {
                          Navigator.of(sheetContext).pop();
                        }
                      },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showParticipantProfile(
    BuildContext context, {
    required Room room,
    required RoomMember member,
    required String currentUserId,
    required bool isOwner,
    required Set<String> activeGamePlayerIds,
  }) {
    if (member.userId == currentUserId) {
      Accessibility.announce(
        context,
        AppStrings.of(context)
            .text('هذا ملفك الشخصي. لا يمكن فتحه من قائمة أعضاء الغرفة.'),
      );
      return Future.value();
    }
    final canManage =
        isOwner &&
        member.userId != currentUserId &&
        !room.isOwner(member.userId);
    final canManageSpectator =
        (isOwner || room.isGameManager(currentUserId)) &&
        member.userId != currentUserId &&
        !room.isOwner(member.userId);
    final canReplace = canManage && activeGamePlayerIds.contains(member.userId);
    final controller = ref.read(roomsControllerProvider.notifier);
    return showGamePlanetDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(member.displayName),
        content: Text('@${member.handle}'),
        actions: [
          // ── إسكات شخصي: متاح **لكل عضو** لا للمالك وحده ─────────────────
          //
          // **وهو خارج شرط `canManage` عمداً.** ذاك شرط إدارة الغرفة (تعيين
          // مالكاً، طرد، حظر، متفرج) فلا يجوز أن يكون عضواً عادياً فيه. أما
          // هذا فحقّ شخصي: سماعك لصوت أحد أمر يخصّك وحدك، ولا يحتاج إذن أحد
          // ولا علاقة له بإدارة الغرفة. ووضعه هنا قبل أزرار الإدارة يجعل
          // العضو العادي يجد أول ما يحتاجه أولاً.
          //
          // **ولا يُعلن لأحد:** لا كتابة في Firestore ولا إشارة في الغرفة.
          // ولو خرج الخبر لعلم المكتم أنه مكتم فصار نزاعاً على أمر يخصّ سماع
          // شخص واحد لصوت شخص واحد.
          //
          // **و`Consumer` لا قراءة واحدة:** النافذة تبقى مفتوحة والحالة تتغير
          // تحتها (اتصال يُعاد فيُبنى المحرك من جديد، أو يُرفع الإسكات من موضع
          // آخر). فلو قرأنا مرة واحدة لبقي النص على حالته الأولى: يضغط المستخدم
          // فيُسكت، ويبقى الزر مكتوباً «إسكات»، فيضغط ثانياً فيرفع بلا أن يدري.
          Consumer(
            builder: (context, ref, _) {
              final muted = ref
                  .watch(voiceRoomControllerProvider)
                  .personalMutedUserIds
                  .contains(member.userId.trim());
              return TextButton(
                onPressed: () async {
                  final strings = AppStrings.of(context);
                  Navigator.of(dialogContext).pop();
                  final failure = await ref
                      .read(voiceRoomControllerProvider.notifier)
                      .togglePersonalMute(
                        targetUserId: member.userId,
                        targetIsBot: member.isBot,
                      );
                  if (!context.mounted) return;

                  // **الفشل يُقال صراحة.** السكوت يوهم المستخدم أن الكتم وقع،
                  // فيسمع صوتاً قال إنه كتمه ويظن أن الزر لا يعمل أو أن صوته
                  // تسرّب — وكلاهما أسوأ من رسالة فشل صريحة.
                  if (failure != null) {
                    final message = switch (failure) {
                      'self' => strings.text('لا يمكنك إسكات نفسك.'),
                      'bot' => strings.text('لا يمكن إسكات البوتات.'),
                      _ => strings.text('تعذر إسكات هذا العضو. حاول مرة أخرى.'),
                    };
                    Accessibility.announce(context, message);
                    return;
                  }

                  // **نفس صوت المالك.** إسكات عضو ورفع الإسكات عنه إجراء واحد
                  // كان يملك المالك وحده، وصوته `moderationChanged` في
                  // `room_moderation_screen.dart`. وقد صار العضو العادي يملك
                  // الإجراء نفسه على نفسه (إسكات شخصي)، فيُشغّل الصوت نفسه:
                  // إجراء واحد ⇒ صوت واحد، وأيّ اختلاف يوهم بوقوع شيء آخر.
                  // والتمييز بين الإسكات ورفعه ينطقه الإعلان بعده — بعد انتهاء
                  // النغمة كي لا يقطعها قارئ الشاشة.
                  await ref
                      .read(audioFeedbackProvider)
                      .play(AppSound.moderationChanged);
                  if (!context.mounted) return;
                  Accessibility.announce(
                    context,
                    muted
                        ? strings.text('تم رفع الإسكات عن {name}.', {
                            'name': member.displayName,
                          })
                        : strings.text('تم إسكات {name}. لن تسمع صوته.', {
                            'name': member.displayName,
                          }),
                  );
                },
                child: Text(
                  muted
                      ? AppStrings.of(context).text('سماع')
                      : AppStrings.of(context).text('إسكات'),
                ),
              );
            },
          ),
          if (canReplace)
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!context.mounted) return;
                  _showReplacePlayerDialog(
                    context,
                    room: room,
                    outgoingMember: member,
                    activeGamePlayerIds: activeGamePlayerIds,
                  );
                });
              },
              child: Text(AppStrings.of(context).text('استبدال')),
            ),
          if (canManage)
            TextButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                // إعلان فوري: العملية قد تستغرق لحظات، واللاعب الكفيف يحتاج
                // أن يعرف أن الطلب قيد التنفيذ لا أن يظن أن الضغط لم يُستجب.
                Accessibility.announce(
                  context,
                  AppStrings.of(context).text(
                    'جارٍ تعيين {name} مالكاً للغرفة.',
                    {'name': member.displayName},
                  ),
                );
                ImportedGamesRegistry.byRoomType(room.type)?.transferOwnership
                    ?.call(room: room, newOwnerId: member.userId);
                try {
                  await controller.transferOwnership(
                    roomId: room.id,
                    newOwnerId: member.userId,
                  );
                } on StateError catch (error) {
                  if (context.mounted) {
                    Accessibility.announce(
                      context,
                      AppStrings.of(context).errorText(error.message),
                    );
                  }
                }
              },
              child: Text(AppStrings.of(context).text('تعيينه مالكاً')),
            ),
          if (canManage)
            TextButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                ImportedGamesRegistry.byRoomType(room.type)?.handleMemberRemoved
                    ?.call(room: room, memberId: member.userId);
                _notifyGameServerMemberRemoved(room, member.userId);
                await controller.kickMember(
                  roomId: room.id,
                  memberId: member.userId,
                );
              },
              child: Text(AppStrings.of(context).text('طرده من الغرفة')),
            ),
          if (canManage)
            TextButton(
              onPressed: () async {
                Navigator.of(dialogContext).pop();
                ImportedGamesRegistry.byRoomType(room.type)?.handleMemberRemoved
                    ?.call(room: room, memberId: member.userId);
                _notifyGameServerMemberRemoved(room, member.userId);
                await controller.banMember(
                  roomId: room.id,
                  memberId: member.userId,
                );
              },
              child: Text(AppStrings.of(context).text('حظره من الغرفة')),
            ),
          if (canManageSpectator)
            TextButton(
              onPressed: () async {
                final registration = ImportedGamesRegistry.byRoomType(room.type);
                final liveStatusValue = registration?.liveStatus?.call(
                  room: room,
                );
                if (room.type == RoomTableType.darkIsland &&
                    ImportedGameIntegration.isMatchActive(liveStatusValue)) {
                  if (dialogContext.mounted) {
                    Navigator.of(dialogContext).pop();
                  }
                  if (context.mounted) {
                    Accessibility.announce(
                      context,
                      AppStrings.of(context).text(
                        'لا يمكن تغيير وضع المتفرج أثناء المباراة الجارية.',
                      ),
                    );
                  }
                  return;
                }
                final newListener = !member.isListener;
                // إن كان العضو يشارك في مباراة كرة هدف جارية وتحوّل إلى
                // متفرّج، أخرجه من المباراة أولاً وإلا بقي في مقعد اللعب
                // على الخادم بينما صار متفرّجاً في Firestore.
                if (newListener &&
                    room.type == RoomTableType.goalball &&
                    activeGamePlayerIds.contains(member.userId)) {
                  _notifyGameServerMemberRemoved(room, member.userId);
                }
                registration?.setMemberSpectator?.call(
                  room: room,
                  memberId: member.userId,
                  isSpectator: newListener,
                );
                await controller.setMemberListener(
                  roomId: room.id,
                  memberId: member.userId,
                  enabled: newListener,
                );
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
              },
              child: Text(
                member.isListener
                    ? AppStrings.of(context).text('إلغاء وضع المتفرج')
                    : AppStrings.of(context).text('تفعيل وضع المتفرج'),
              ),
            ),
          if (canManage)
            Consumer(
              builder: (context, ref, _) {
                final currentRoom =
                    ref.watch(roomDetailsProvider(room.id)).asData?.value ??
                    room;
                final isCurrentSharer =
                    currentRoom.phoneAudioSharerId == member.userId;
                return TextButton(
                  onPressed: () async {
                    Navigator.of(dialogContext).pop();
                    if (isCurrentSharer) {
                      await controller.revokePhoneAudioSharing(roomId: room.id);
                      if (!context.mounted) return;
                      Accessibility.announce(
                        context,
                        AppStrings.of(context).text(
                          'تمت إزالة صلاحية مشاركة صوت الهاتف من {name}',
                          {'name': member.displayName},
                        ),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppStrings.of(context).text(
                              'تمت إزالة صلاحية مشاركة صوت الهاتف من {name}',
                              {'name': member.displayName},
                            ),
                          ),
                        ),
                      );
                    } else {
                      await controller.grantPhoneAudioSharing(
                        roomId: room.id,
                        userId: member.userId,
                      );
                      if (!context.mounted) return;
                      Accessibility.announce(
                        context,
                        AppStrings.of(context).text(
                          'تم السماح لـ {name} بمشاركة صوت الهاتف',
                          {'name': member.displayName},
                        ),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppStrings.of(context).text(
                              'تم السماح لـ {name} بمشاركة صوت الهاتف',
                              {'name': member.displayName},
                            ),
                          ),
                        ),
                      );
                    }
                  },
                  child: Text(
                    isCurrentSharer
                        ? AppStrings.of(context)
                              .text('إلغاء السماح بمشاركة صوت الهاتف')
                        : AppStrings.of(context)
                              .text('السماح بمشاركة صوت الهاتف'),
                  ),
                );
              },
            ),
          if (canManage &&
              !member.isBot &&
              room.type != RoomTableType.voiceTable)
            Consumer(
              builder: (context, ref, _) {
                final currentRoom =
                    ref.watch(roomDetailsProvider(room.id)).asData?.value ??
                    room;
                final isCurrentManager = currentRoom.isGameManager(
                  member.userId,
                );
                return TextButton(
                  onPressed: () async {
                    Navigator.of(dialogContext).pop();
                    if (isCurrentManager) {
                      await controller.revokeGameManagement(
                        roomId: room.id,
                        userId: member.userId,
                        userDisplayName: member.displayName,
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppStrings.of(context).text(
                              'تم سحب صلاحية إدارة المباريات من {name}',
                              {'name': member.displayName},
                            ),
                          ),
                        ),
                      );
                    } else {
                      await controller.grantGameManagement(
                        roomId: room.id,
                        userId: member.userId,
                        userDisplayName: member.displayName,
                      );
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppStrings.of(context).text(
                              'تم منح صلاحية إدارة المباريات لـ {name}',
                              {'name': member.displayName},
                            ),
                          ),
                        ),
                      );
                    }
                  },
                  child: Text(
                    isCurrentManager
                        ? AppStrings.of(context)
                              .text('سحب صلاحية إدارة المباريات')
                        : AppStrings.of(context)
                              .text('منح صلاحية إدارة المباريات'),
                  ),
                );
              },
            ),
          TextButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              context.push(
                AppRoutes.userProfile(
                  member.userId,
                  returnTo: '/rooms/${room.id}',
                ),
              );
            },
            child: Text(AppStrings.of(context).text('عرض الملف الشخصي')),
          ),
        ],
      ),
    );
  }

  Future<void> _showReplacePlayerDialog(
    BuildContext context, {
    required Room room,
    required RoomMember outgoingMember,
    required Set<String> activeGamePlayerIds,
  }) async {
    final candidates = room.members
        .where(
          (member) =>
              member.userId != outgoingMember.userId &&
              !member.isBot &&
              !member.isListener &&
              member.roomConnectionStatus == RoomConnectionStatus.connected &&
              !activeGamePlayerIds.contains(member.userId),
        )
        .toList(growable: false);
    if (candidates.isEmpty) {
      Accessibility.announce(
        context,
        AppStrings.of(context).text('لا يوجد عضو مؤهل للاستبدال.'),
      );
      return;
    }
    await showGamePlanetDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppStrings.of(context).text('استبدال اللاعب')),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            shrinkWrap: true,
            children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(AppStrings.of(context).text('اختر العضو البديل')),
              ),
              for (final candidate in candidates)
                ListTile(
                  leading: const Icon(Icons.person_add_alt_1_outlined),
                  title: Text(candidate.displayName),
                  subtitle: Text(_memberRoomStatus(candidate)),
                  onTap: () async {
                    try {
                      await _replaceMatchPlayer(
                        room: room,
                        outgoingPlayerId: outgoingMember.userId,
                        incomingPlayerId: candidate.userId,
                        incomingPlayerName: candidate.displayName,
                      );
                      if (dialogContext.mounted) {
                        Navigator.of(dialogContext).pop();
                      }
                    } catch (_) {
                      if (!context.mounted) return;
                      Accessibility.announce(
                        context,
                        AppStrings.of(context)
                            .text('لا يمكن تنفيذ الاستبدال الآن.'),
                      );
                    }
                  },
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(AppStrings.of(context).text('إغلاق')),
          ),
        ],
      ),
    );
  }

  Future<void> _replaceMatchPlayer({
    required Room room,
    required String outgoingPlayerId,
    required String incomingPlayerId,
    required String incomingPlayerName,
  }) async {
    switch (room.type) {
      case RoomTableType.goalball:
        ref
            .read(goalballLiveClientProvider)
            .replacePlayer(
              outgoingPlayerId: outgoingPlayerId,
              incomingPlayerId: incomingPlayerId,
              incomingPlayerName: incomingPlayerName,
            );
        return;
      case RoomTableType.ninetyNine:
        ref
            .read(ninetyNineLiveClientProvider)
            .replacePlayer(
              outgoingPlayerId: outgoingPlayerId,
              incomingPlayerId: incomingPlayerId,
              incomingPlayerName: incomingPlayerName,
            );
        return;
      default:
        final replacement = ImportedGamesRegistry.byRoomType(room.type)
            ?.replacePlayer;
        if (replacement == null) {
          throw StateError('game_replacement_not_supported');
        }
        await replacement(
          room: room,
          outgoingPlayerId: outgoingPlayerId,
          incomingPlayerId: incomingPlayerId,
          incomingPlayerName: incomingPlayerName,
        );
    }
  }

  Future<void> _editTopic(
    BuildContext context,
    RoomsController controller,
    Room room,
  ) async {
    final topicController = TextEditingController(text: room.topic);
    await showGamePlanetDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppStrings.of(context).text('تغيير موضوع الغرفة')),
        content: TextField(
          controller: topicController,
          maxLength: 30,
          decoration: InputDecoration(
            labelText: AppStrings.of(context).text('موضوع الغرفة'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(AppStrings.of(context).text('إلغاء')),
          ),
          ElevatedButton(
            onPressed: () async {
              await controller.updateTopic(
                roomId: room.id,
                topic: topicController.text,
              );
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
            },
            child: Text(AppStrings.of(context).text('حفظ')),
          ),
        ],
      ),
    );
    topicController.dispose();
  }

  Future<bool?> _confirmLeave(
    BuildContext context, {
    bool deletesRoom = false,
    bool transfersOwnership = false,
  }) {
    final titleText = deletesRoom
        ? AppStrings.of(
            context,
          ).text('بصفتك مالك الغرفة، ستُحذف الغرفة نهائياً. هل تريد المتابعة؟')
        : transfersOwnership
        ? AppStrings.of(context).text(
            'بصفتك مالك الغرفة، ستنتقل الملكية تلقائياً إلى عضو متبقٍ. هل تريد المتابعة؟',
          )
        : AppStrings.of(context).text('هل تريد مغادرة الغرفة؟');

    return showGamePlanetDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(titleText),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(AppStrings.of(context).text('إلغاء')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(AppStrings.of(context).text('نعم')),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPhoneAudioSharingTiles(
    BuildContext context,
    BuildContext sheetContext,
    Room room,
    String userId,
    bool isOwner,
  ) {
    final strings = AppStrings.of(context);
    final voiceController = ref.read(voiceRoomControllerProvider.notifier);
    final isPhoneSharing = voiceController.isPhoneAudioSharing;
    final hasPermission = room.hasPhoneAudioPermission(userId);
    final isOwnerBlocked = isOwner && room.isOwnerPhoneAudioBlocked;

    // غير المالك الذي لم تُمنح له الصلاحية لا يظهر له أي خيار لمشاركة الهاتف نهائياً.
    if (!hasPermission) {
      return const <Widget>[];
    }

    return [
      ListTile(
        leading: ExcludeSemantics(
          child: Icon(
            isPhoneSharing ? Icons.tune : Icons.mobile_screen_share_outlined,
          ),
        ),
        title: Text(
          isPhoneSharing
              // **والصياغة تغيّرت مع السلوك:** لم يبق هذا العنصر يُوقف
              // المشاركة، بل يفتح حوارها. واسم «إيقاف مشاركة صوت الهاتف»
              // على زرٍّ يفتح إعدادات لكذبٌ في التسمية — ومن يستعمل قارئ
              // الشاشة يبني توقّعه على الاسم وحده.
              ? strings.text('إعدادات مشاركة صوت الهاتف')
              : strings.text('مشاركة صوت الهاتف'),
        ),
        onTap: () async {
          Navigator.of(sheetContext).pop();
          // ── **الحوار يُفتح دائماً، والمشاركة قائمة أو لا** ────────────
          //
          // كان `if (isPhoneSharing)` يُوقف المشاركة فوراً بلا حوار. وأثره
          // أن مستوى صوت الهاتف — وهو ما يسمعه الآخرون — لا يمكن تعديله بعد
          // البدء إطلاقاً: الحوار كان يُغلق نفسه عند البدء (أُصلح)، وهذا
          // العنصر كان يوقف بدل أن يفتح. فالميزة كانت بلا أي تحكّم حيّ.
          //
          // والآن الحوار هو المدخل الوحيد: فيه الشريط، وفيه «إيقاف المشاركة».
          // فيصير الإيقاف فعلاً صريحاً داخل نافذة تُقرأ، لا أثراً جانبياً
          // لضغطة على عنصر اسمه يوحي بغير ذلك.
          if (isOwnerBlocked && !isPhoneSharing) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  strings.text(
                    'لا يمكنك مشاركة صوت الهاتف لأن الصلاحية ممنوحة لشخص آخر. يمكنك إزالة الصلاحية أولاً.',
                  ),
                ),
              ),
            );
            return;
          }
          showGamePlanetDialog<void>(
            context: context,
            useRootNavigator: true,
            barrierDismissible: false,
            builder: (context) => const PhoneAudioShareDialog(),
          );
        },
      ),
    ];
  }
}

class _PrivateRoomAccessChoice {
  const _PrivateRoomAccessChoice(this.accessMode, this.password);

  final RoomAccessMode accessMode;
  final String password;
}

class _RoomBotEntry {
  const _RoomBotEntry({
    required this.id,
    required this.displayName,
    required this.isNinetyNine,
  });

  final String id;
  final String displayName;

  /// هل مصدر هذا البوت اللعبة المدمجة ٩٩؟ يُستعمل **احتياطاً وحيداً** حين لا
  /// يجد التسجيل خطّافاً لإدارة البوت. أي لعبة مستوردة تُحسم من تسجيلها قبل
  /// أن يُقرأ هذا العلم، فلا يلزمها علم أصلاً.
  final bool isNinetyNine;

  factory _RoomBotEntry.fromGoalball(GoalballBotParticipant bot) =>
      _RoomBotEntry(
        id: bot.id,
        displayName: bot.displayName,
        isNinetyNine: false,
      );

  factory _RoomBotEntry.fromNinetyNine(NinetyNineBotParticipant bot) =>
      _RoomBotEntry(
        id: bot.id,
        displayName: bot.displayName,
        isNinetyNine: true,
      );

  /// بوت لعبة مستوردة بصيغتها الموحّدة `{id, name|displayName}`.
  ///
  /// **لماذا `name` أولاً؟** لأن الخادم السلطوي هو من يسمّي البوت من كتالوج
  /// اللغات، و`displayName` اسم عرض قد يبنيه العميل. والاسم الاحتياطي مفتاح
  /// معجم لا واجهة: يُترجم في موضع العرض حيث السياق متاح.
  factory _RoomBotEntry.fromImportedGame(Map<String, dynamic> bot) =>
      _RoomBotEntry(
        id: bot['id'] as String? ?? 'game_bot',
        displayName:
            bot['name'] as String? ?? bot['displayName'] as String? ?? 'البوت',
        isNinetyNine: false,
      );
}
