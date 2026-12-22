// ignore_for_file: invalid_use_of_protected_member
part of '../room_detail_screen.dart';

extension _RoomDetailPresence on _RoomDetailScreenState {
  /// يضمن اتصال أي لعبة مستوردة بخادمها، ويشترك في أحداثها مرة واحدة لكل غرفة.
  ///
  /// **لماذا لا تعرف هذه الدالة اسم اللعبة؟** لأنها كانت تعرفه: كانت
  /// `_ensureRpsConnection` تنادي عميل حجر ورقة مقص مباشرةً، فكل لعبة جديدة
  /// يضيفها المستورد لا يُفتح لها WebSocket أبداً — الغرفة تُنشأ وتُبنى وتظهر
  /// كاملة، واللعبة لا تتكلّم. وهذا أسوأ أنواع العطل: لا خطأ ولا سجلّ.
  ///
  /// **وتقسيم المسؤولية مقصود:** نصوص الإعلان وأصواتها تبقى داخل وحدة اللعبة
  /// (`announcementFor`) لأنها نصوصها ورسائل أخطائها؛ وهذه الدالة تتولّى دورة
  /// الحياة وحدها — الاشتراك مرة واحدة، وإلغاء السابق، وحراسة `mounted`،
  /// وإعادة البناء، ومزامنة مؤثرات الخلفية.
  String _importedRoomSyncSignature(Room room) {
    final humans = room.members
        .where((m) => !m.isBot)
        .map((m) => '${m.userId}:${m.isListener}')
        .toList()
      ..sort();
    return '${room.id}:${room.ownerId}:${humans.join(',')}';
  }

  void _ensureImportedGameConnection(Room room) {
    final registration = ImportedGamesRegistry.byRoomType(room.type);
    final events = registration?.events;
    if (registration == null || events == null) return;
    final syncSig = _importedRoomSyncSignature(room);
    if (_importedGameConnectionRoomId == room.id) {
      if (syncSig != _importedGameSyncSignature) {
        _importedGameSyncSignature = syncSig;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          unawaited(
            registration.connect?.call(room: room) ?? Future<void>.value(),
          );
        });
      }
      return;
    }
    _importedGameConnectionRoomId = room.id;
    _importedGameSyncSignature = syncSig;
    // يُحفظ المرجع كي يُغلق `dispose()` العميل الصحيح بلا قراءة مزوّد ولا
    // معرفة اسم لعبة.
    _connectedImportedGame = registration;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(registration.connect?.call(room: room) ?? Future<void>.value());
      _importedGameEventsSubscription?.cancel();
      _importedGameEventsSubscription = events(room: room).listen((event) async {
        if (!mounted) return;
        setState(() {});
        // مؤثرات الخلفية تتوقّف عند بدء المباراة كما في كرة الهدف و٩٩. القرار
        // يُشتق من **حالة اللعبة** لا من اسم الحدث: البروتوكول يرسل
        // `game_started` و`game_stopped` و`match_finished` ولا يرسل
        // `match_started` أبداً — وكان الفحص القديم يبحث عن الثاني فلا يطابق
        // شيئاً، وتبقى المؤثرات تعمل طوال المباراة. وكل حدث يُحدّث الحالة قبل
        // أن يصل إلى هنا، فيغطّي `snapshot` أيضاً: فتح الغرفة على مباراة
        // جارية، أو إعادة الاتصال بعد انقطاع، يستدعي نفس الدالة بنفس النتيجة.
        _syncGameActive(registration.isMatchActive(room));
        final announcement = registration.announcementFor?.call(
          context: context,
          event: event,
        );
        if (announcement == null) return;
        final sound = announcement.sound;
        if (sound != null) {
          // يُعزف المؤثر قبل نطق قارئ الشاشة حتى لا يبتلع TalkBack أو يغطّي
          // نغمة الطرد والحظر والانضمام المميزة (كما في كرة الهدف).
          await ref
              .read(audioFeedbackProvider)
              .play(sound)
              .timeout(const Duration(seconds: 4), onTimeout: () {});
          if (!mounted || !context.mounted) return;
        }
        Accessibility.announce(context, announcement.text);
      });
    });
  }


  RoomMember? _pickOwnershipSuccessor(Room room, String leavingUserId) {
    final humanMembers = room.members
        .where((member) => !member.isBot)
        .toList(growable: false);
    final otherHumans = humanMembers
        .where((m) => m.userId != leavingUserId)
        .toList();
    final ownerMember = humanMembers
        .where((m) => m.userId == leavingUserId)
        .firstOrNull;
    if (!room.isOwner(leavingUserId) ||
        humanMembers.length <= 1 ||
        ownerMember == null ||
        otherHumans.isEmpty) {
      return null;
    }
    final afterOwner =
        otherHumans
            .where((m) => !m.joinedAt.isBefore(ownerMember.joinedAt))
            .toList()
          ..sort((a, b) => a.joinedAt.compareTo(b.joinedAt));
    if (afterOwner.isNotEmpty) {
      return afterOwner.first;
    }
    otherHumans.sort((a, b) => a.joinedAt.compareTo(b.joinedAt));
    return otherHumans.first;
  }

  Future<void> _requestLeave({
    required Room room,
    required String userId,
    required bool isOwner,
  }) async {
    final settings = ref.read(settingsControllerProvider);
    final roomsController = ref.read(roomsControllerProvider.notifier);
    final voiceController = ref.read(voiceRoomControllerProvider.notifier);
    final audioFeedback = ref.read(audioFeedbackProvider);
    final otherHumans = room.members
        .where((member) => !member.isBot && member.userId != userId)
        .toList(growable: false);
    final successor = isOwner ? _pickOwnershipSuccessor(room, userId) : null;
    final shouldLeave = settings.showLeaveWarning
        ? await _confirmLeave(
            context,
            deletesRoom: (isOwner && successor == null) || otherHumans.isEmpty,
            transfersOwnership: isOwner && successor != null,
          )
        : true;
    if (shouldLeave != true || !mounted || !context.mounted) {
      return;
    }

    // خروج تفاؤلي فوري: إغلاق الشاشة وعزف الصوت في أقل من 10ms دون انتظار الشبكة
    _isLeavingRoom = true;
    _roomPresenceTimer?.cancel();
    _roomPresenceRoomId = null;
    // **الغرفة النشطة تُمسح وتُوسَم كمغادَرة طوعياً قبل حذف وثيقة العضوية — لا بعده.**
    // `ActiveRoomController` يراقب `room.members`، و`deleteRoom()` يحذف
    // مجموعة `members` قبل حذف وثيقة الغرفة نفسها؛ فلو أُعيد ضبط الغرفة
    // النشطة من نداء إطاري عابر نطق المتحكّم خطأً «تم طردك من الغرفة» للمالك
    // نفسه. الوسم + المسح المسبق يقطعان هذا الاستنتاج من أصله.
    final activeRoomNotifier = ref.read(activeRoomIdProvider.notifier);
    activeRoomNotifier.markVoluntaryLeave(room.id);
    activeRoomNotifier.clearIf(room.id);

    // **ويُبلَّغ خادم اللعبة قبل أن تُحذف العضوية.**
    // الخروج الطوعي يعني مقعداً فارغاً في مباراة جارية: في «كرة الهدف» و«٩٩»
    // يبقى اللاعب في التشكيل وتُحتسب له الأدوار، وفي الألعاب المستوردة يبقى
    // في `players` فتنتظر الجولة إجابته. والإبلاغ قبل `leave` مقصود: بعد حذف
    // وثيقة العضوية يرفض الكائن الرسالة (`room_membership_required`).
    _notifyGameServerMemberRemoved(room, userId, voluntaryLeave: true);
    final importedGame = ImportedGamesRegistry.byRoomType(room.type);
    final voluntaryHook = importedGame?.handleVoluntaryLeave;
    if (voluntaryHook != null) {
      voluntaryHook(room: room, memberId: userId);
    } else {
      importedGame?.handleMemberRemoved?.call(room: room, memberId: userId);
    }

    unawaited(audioFeedback.stopAllRoomGameAudio());
    unawaited(ref.read(gameAnnouncerProvider).stop());
    unawaited(audioFeedback.play(AppSound.roomMemberLeft));
    Accessibility.announce(
      context,
      AppStrings.of(context).text('لقد غادرت الغرفة.'),
    );
    _returnAfterLeavingRoom();

    // نفصل الصوت فوراً باسم هذه الغرفة فقط، وقبل حذف العضوية في الخلفية،
    // كي لا ينتظر انتهاء كتابات Firestore فيقطع صوت غرفة جديدة دخلها اللاعب للتوّ.
    final voiceDisconnect = voiceController.disconnect(
      expectedRoomId: room.id,
    );

    // إتمام تنظيف الذاكرة وقاعدة البيانات في الخلفية
    unawaited(() async {
      await _recoveryWrite.pending;
      await RoomRecoveryMemory().clear();
      // **ولا يُترك بلا مُعالج خطأ:** النداء «أطلق وانسَ»، فإن رمى بعد
      // استنفاد محاولاته صار خطأً غير مُلتقَط في منطقة التنفيذ — يظهر في
      // Crashlytics كعطل بلا مستخدم متأثر.
      //
      // و`ignore()` لا `catchError((_) {})`: مُعالج `catchError` على
      // `Future<void>` يُفحَص وقت التنفيذ على أن قيمته من نوع `void`، فيرمي
      // `ArgumentError` بدل أن يُسكِت الخطأ — أي أن «الإصلاح» يصير عطلاً.
      RoomPresenceClient().leave(roomId: room.id).ignore();
      // **المتخفّي لا يُبلّغ الخادم بخروجه — لأنه لم يُبلّغه بدخوله.**
      // ونداء `clearActiveRoom` هنا يوقظ `ApplicationPresenceObject` ويكتب
      // للمستخدم حالة «في الرئيسية الآن» أمام أصدقائه، فيصير الإخفاء إعلاناً
      // بوجود. والفحص بعد `await` لأن حالة التخفي قد تتغيّر أثناء الانتظار.
      if (ref.read(authControllerProvider).user?.invisibleMode != true) {
        unawaited(ApplicationPresenceClient().heartbeat(clearActiveRoom: true));
      }

      try {
        if ((isOwner && successor == null) || otherHumans.isEmpty) {
          await roomsController.deleteRoom(roomId: room.id);
        } else {
          if (isOwner && successor != null) {
            await roomsController.transferOwnership(
              roomId: room.id,
              newOwnerId: successor.userId,
            );
          }
          await roomsController.leave(roomId: room.id, userId: userId);
        }
      } catch (_) {
        // فشل حذف الغرفة فعليًا (بقيت الوثيقة موجودة). لا نستدعي leave() هنا
        // لأنها قد تُصفّر العدّاد وتُبقي وثيقة الغرفة، فتُخلق غرفة شبح.
        // الحل الآمن: نطلب من الخادم تنظيف الغرفة المهجورة، وهو مصمم
        // للتعامل مع الغرف الفارغة.
        await roomsController.leaveIfNotDeleted(roomId: room.id, userId: userId);
      } finally {
        await voiceDisconnect;
      }
    }());
  }

  void _returnAfterLeavingRoom() {
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go(AppRoutes.rooms);
  }

  /// يغادر الغرفة الحالية ضمن إجراء «الانتقال إلى لعبة أخرى» وينتقل للغرفة الجديدة،
  /// مع نقل الملكية تلقائياً لعضو متبقٍ أو حذف الغرفة الفارغة وإحلال البوت عند الحاجة.
  Future<void> _leaveSourceRoomAndNavigateToTarget({
    required Room sourceRoom,
    required String userId,
    required String targetRoomId,
  }) async {
    final roomsController = ref.read(roomsControllerProvider.notifier);
    final voiceController = ref.read(voiceRoomControllerProvider.notifier);
    final audioFeedback = ref.read(audioFeedbackProvider);
    final gameAnnouncer = ref.read(gameAnnouncerProvider);

    _isLeavingRoom = true;
    _roomPresenceTimer?.cancel();
    _roomPresenceRoomId = null;

    final activeRoomNotifier = ref.read(activeRoomIdProvider.notifier);
    activeRoomNotifier.markVoluntaryLeave(sourceRoom.id);
    activeRoomNotifier.clearIf(sourceRoom.id);

    _notifyGameServerMemberRemoved(sourceRoom, userId, voluntaryLeave: true);
    final importedGame = ImportedGamesRegistry.byRoomType(sourceRoom.type);
    final voluntaryHook = importedGame?.handleVoluntaryLeave;
    if (voluntaryHook != null) {
      voluntaryHook(room: sourceRoom, memberId: userId);
    } else {
      importedGame?.handleMemberRemoved?.call(room: sourceRoom, memberId: userId);
    }
    disposeGameConnectionsForRoom(
      ref,
      roomId: sourceRoom.id,
      roomType: sourceRoom.type,
    );
    unawaited(audioFeedback.stopAllRoomGameAudio());
    unawaited(gameAnnouncer.stop());

    await _recoveryWrite.pending;
    await RoomRecoveryMemory().clear();
    // `ignore()` هنا لأن مُعالج `catchError` على `Future<void>` يرمي
    // `ArgumentError` وقت التنفيذ بدل أن يُسكِت الخطأ (انظر الشرح أعلاه).
    RoomPresenceClient().leave(roomId: sourceRoom.id).ignore();
    try {
      await voiceController.disconnect(expectedRoomId: sourceRoom.id);
    } catch (_) {}

    try {
      final latestRoom =
          await ref.read(roomsRepositoryProvider).getRoom(sourceRoom.id) ??
          sourceRoom;
      final otherHumans = latestRoom.members
          .where((member) => !member.isBot && member.userId != userId)
          .toList(growable: false);
      final isCurrentOwner = latestRoom.isOwner(userId);
      final successor = isCurrentOwner
          ? _pickOwnershipSuccessor(latestRoom, userId)
          : null;
      if ((isCurrentOwner && successor == null) || otherHumans.isEmpty) {
        await roomsController.deleteRoom(roomId: latestRoom.id);
      } else {
        if (isCurrentOwner && successor != null) {
          await roomsController.transferOwnership(
            roomId: latestRoom.id,
            newOwnerId: successor.userId,
          );
        }
        await roomsController.leave(roomId: latestRoom.id, userId: userId);
      }
    } catch (_) {
      await roomsController.leaveIfNotDeleted(
        roomId: sourceRoom.id,
        userId: userId,
      );
    }

    if (!mounted || !context.mounted) return;
    context.pushReplacement('${AppRoutes.rooms}/$targetRoomId');
  }


  void _synchronizeRoomPresence({
    required String roomId,
    required bool isMember,
    required bool voiceWasActive,
    required bool mutedByRoomOwner,
  }) {
    if (_isLeavingRoom) return;
    if (!isMember) {
      _roomPresenceTimer?.cancel();
      _roomPresenceTimer = null;
      _roomPresenceRoomId = null;
      _lastRecoverySaveKey = null;
      _queueRecoveryClear();

      // نفس القاعدة: لا إعلان خروج لمن لم يُعلن دخولاً (انظر `_requestLeave`).
      if (ref.read(authControllerProvider).user?.invisibleMode != true) {
        unawaited(ApplicationPresenceClient().heartbeat(clearActiveRoom: true));
      }

      return;
    }
    _roomPresenceVoiceWasActive = voiceWasActive;
    _queueRoomRecoverySave(roomId: roomId, voiceWasActive: voiceWasActive);

    if (_roomPresenceRoomId == roomId) return;

    _roomPresenceRoomId = roomId;
    unawaited(
      _publishRoomPresenceConnected(
        roomId: roomId,
        mutedByRoomOwner: mutedByRoomOwner,
      ),
    );
    _startRoomPresenceTimer();
  }

  /// **فاصل هذا المؤقّت مرتبط بمهلة الخادم ارتباطاً حاكماً — لكنه لا يُرسل
  /// نبضة الشبكة.**
  ///
  /// مهلة فقد الاتصال بالغرفة ٧٠ ثانية (في `room_presence.js`)، والفاصل ٢٠
  /// ثانية = **٣٫٥ نبضة تسامح**. وكان الفاصل ٣٠ ثانية مع مهلة ٤٠ = هامش نبضة
  /// واحدة، فكان عضو سليم يُوسَم «فاقد الاتصال» عند كل تعثّر شبكة عابر — وهو
  /// العطل الذي رُفعت المهلة من أجله.
  ///
  /// ── **وما يفعله هذا المؤقّت الآن (ع١٨)** ────────────────────────────────
  ///
  /// **شيء واحد: يجدّد ذاكرة الاستعادة المحلية.** ولا يُرسل نبضة حضور الغرفة
  /// ولا نبضة حضور الحساب.
  ///
  /// كان يُرسل الاثنتين، ومعه `ActiveRoomController` يرسلهما أيضاً — أي أربعة
  /// طلبات كل ٢٠ ثانية لمستخدم واحد في غرفة واحدة، بنفس المعرّف ونفس الوقت.
  /// والأثر ليس الحمل وحده: **إيقاف أحد المؤقّتين كان بلا معنى** لأن الآخر
  /// يستمرّ، فصار «الإخفاء يوقف النبضة» مكتوباً في موضع ومُبطَلاً في آخر.
  ///
  /// والمُرسِل الوحيد الآن `ActiveRoomController._startPresenceHeartbeat`، لأنه
  /// يعيش ما دام `activeRoomId` مضبوطاً — أي أطول من هذه الشاشة، وهي الحالة
  /// التي يجب أن تستمرّ فيها النبضة (المستخدم في الغرفة وليس على شاشتها).
  ///
  /// **ولماذا يبقى المؤقّت هنا أصلاً؟** لأن ذاكرة الاستعادة تُهمَل بعد ١٠
  /// دقائق (`RoomRecoveryMemory._maxAge`)، فتحديثها دورياً هو ما يجعل «افتح
  /// التطبيق فتعود إلى غرفتك» يعمل في جلسة تدوم ساعات. وهو عمل محلي بحت
  /// (كتابة `SharedPreferences`) لا يخرج إلى الشبكة، فلا يُخالف قاعدة
  /// «مُرسِل واحد».
  void _startRoomPresenceTimer() {
    _roomPresenceTimer?.cancel();
    _roomPresenceTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      final activeRoomId = _roomPresenceRoomId;
      if (activeRoomId == null) return;
      // **النَّبض لا يُرسَل لغرفة لم تعد النشطة.**
      //
      // كان الشرط `_roomPresenceRoomId != null` وحده، وهو حقل داخل هذه
      // الشاشة. فإذا انتقل المستخدم إلى غرفة أخرى من شاشة الأصدقاء أو
      // الواردات وبقيت هذه الشاشة حيّة في المكدّس، استمرّ مؤقّتها ينبض على
      // **الغرفة القديمة**: الخادم يراها حيّة فلا يكتب فقد الاتصال، والذاكرة
      // تُحدَّث بمعرّفها، فيعود التطبيق إليها عند الإقلاع. أي أن الانتقال
      // يُنتج عضويتين ظاهرتين و«استعادة» إلى الغرفة الخطأ.
      if (ref.read(activeRoomIdProvider) != activeRoomId) return;
      _queueRoomRecoveryTouch(
        roomId: activeRoomId,
        restoreVoice: _roomPresenceVoiceWasActive,
      );
    });
  }

  /// **يوقف المؤقّت المحلي عند ذهاب التطبيق للخلفية — إيقافاً مقصوداً لا عطلاً.**
  ///
  /// حين لا يُسمح بالعمل في الخلفية يُجمَّد التطبيق أو يُقتل، فلا معنى لمؤقّت
  /// مجمّد: إمّا ألا تُطلَق الكتابة أصلاً، أو أن تُطلَق متأخّرة فتقلب الترتيب.
  ///
  /// **وهو لا يوقف نبضة الشبكة.** تلك يوقفها `ActiveRoomController` نفسه
  /// بالشرط نفسه (`_shouldSendRoomHeartbeatNow`). وكان هذا الموضع هو **الموضع
  /// الوحيد** الذي يقرأ الإعداد، فكان إيقافه يبدو كافياً بينما مؤقّت المتحكّم
  /// — الذي يعيش بعد إغلاق هذه الشاشة — يستمرّ في النبض بلا نهاية. والنبضة
  /// الواحدة الآن في المتحكّم، وهذا المؤقّت يجدّد ذاكرة الاستعادة المحلية فقط.
  ///
  /// **ولا يُرسل خبر الانقطاع هنا، وهذا هو الإصلاح.** كان يُرسل، فكان إخفاء
  /// الشاشة ثلاثين ثانية يُعلن أمام **كل من في الغرفة** «فلان فقد الاتصال»،
  /// ثم يُعلن لصاحبه «استعدت الاتصال» عند عودته وقد لم يسمع فقداناً قط. فأثر
  /// واحد من حدث واحد: فقدان بلا معنى للآخرين، واستعادة بلا معنى له. والإخفاء
  /// **خروج مقصود** لا انقطاع، فلا يُعلن انقطاعاً — والمهلة كلها فرصة للعودة.
  ///
  /// **وهذه الدالتان كانتا مكتوبتين وصفاً لا كوداً.** كان هذا الشرح كلّه
  /// مُعلَّقاً فوق `_queueRoomRecoverySave` — الدالة الخطأ — ولا وجود لدالّة
  /// إيقاف ولا لدالّة إعادة. فبقيت النيّة موثَّقة والتنفيذ غائباً، وهو نفس صنف
  /// العطل الذي أُصلح في `tool/*.js`: نجاحٌ يُعلن وتعديلٌ لم يقع.
  void _pauseRoomPresenceHeartbeat() {
    _roomPresenceTimer?.cancel();
    _roomPresenceTimer = null;
  }

  /// يعيد المؤقّت المحلي عند العودة، **ويسأل الخادم عن حالته الحقيقية**.
  ///
  /// والسؤال هو الذي يحسم الإعلان: إن كان الخادم قد أعلن الفقدان (طالت الغيبة
  /// عن المهلة كاملة) عاد `restored: true` فتُشغَّل نغمة الاستعادة — وقد سُمع
  /// الفقدان فعلًا. وإن عدنا داخل المهلة عاد `restored: false` فلا نغمة، وهذا
  /// هو **الصمت الصحيح**: لم يحدث شيء يستحق الإعلان.
  ///
  /// **و`connected` هنا ليس نبضة دورية بل سؤال حالة:** يردّ بـ`restored`،
  /// ويُعيد فتح الصوت عند الحاجة. ولذلك بقي هنا ولم ينتقل إلى المتحكّم: أثره
  /// إعلانٌ للمستخدم (نغمة + كلام) لا مجرّد تحديث وقت.
  void _resumeRoomPresenceHeartbeat() {
    final roomId = _roomPresenceRoomId;
    if (roomId == null) return;
    _startRoomPresenceTimer();
    unawaited(
      _publishRoomPresenceConnected(
        roomId: roomId,
        // **الحالة الحقيقية لا `false` ثابتة.**
        // كان هنا `false` مكتوبة، فكل عودة من الخلفية تُعيد فتح الميكروفون
        // لعضو كتمه المالك — بصوت يسمعه الجميع ولا يريد صاحبه أن يُسمَع.
        // والكتم إجراء إشرافي، فإبطاله بمرور التطبيق إلى الخلفية عطل أمني لا
        // مجرّد خطأ عرض.
        mutedByRoomOwner: _mutedByRoomOwnerNow(),
      ),
    );
  }

  /// هل كتمني المالك **الآن**؟ — يُقرأ من حالة الغرفة الحالية.
  ///
  /// ولا يُستعمل `firstOrNull` هنا: هو امتداد من `package:collection` لا
  /// تستورده هذه المكتبة، والاعتماد عليه ضمنياً يجعل الملف يُبنى أو لا يُبنى
  /// بحسب استيراد غير مرئي في ملف آخر.
  bool _mutedByRoomOwnerNow() {
    final room = ref.read(roomDetailsProvider(widget.roomId)).asData?.value;
    final user = ref.read(authControllerProvider).user;
    if (room == null || user == null) return false;
    if (room.isOwner(user.id)) return false;
    for (final member in room.members) {
      if (member.userId != user.id) continue;
      return room.muteAllMembers || member.isVoiceMutedByOwner;
    }
    // عضو غير موجود في القائمة: لا يُفتح الميكروفون احتياطاً. الصمت أسلم من
    // صوت لا يعرف صاحبه من سمعه.
    return room.muteAllMembers;
  }

  void _queueRoomRecoverySave({
    required String roomId,
    required bool voiceWasActive,
  }) {
    final saveKey = '$roomId:$voiceWasActive';
    if (_lastRecoverySaveKey == saveKey) return;
    _lastRecoverySaveKey = saveKey;
    unawaited(
      _recoveryWrite
          .run(() async {
            final memory = RoomRecoveryMemory();
            final previous = await memory.loadFresh();
            await memory.save(
              roomId: roomId,
              restoreVoice:
                  voiceWasActive ||
                  (previous?.roomId == roomId &&
                      previous?.restoreVoice == true),
            );
          })
          // ذاكرة استعادة تفاؤلية: فشلها لا يُبلَّغ للاعب (وهو عرف الموضع —
          // سطر التنظيف يبتلع الخطأ أيضاً). والمهم أن الخطأ لا يوقف الطابور.
          .catchError((_) {}),
    );
  }

  void _queueRecoveryClear() {
    unawaited(
      _recoveryWrite.run(() => RoomRecoveryMemory().clear()).catchError((_) {}),
    );
  }

  void _queueRoomRecoveryTouch({
    required String roomId,
    required bool restoreVoice,
  }) {
    unawaited(
      _recoveryWrite
          .run(
            () => RoomRecoveryMemory().save(
              roomId: roomId,
              restoreVoice: restoreVoice,
            ),
          )
          .catchError((_) {}),
    );
  }

  Future<void> _publishRoomPresenceConnected({
    required String roomId,
    required bool mutedByRoomOwner,
  }) async {
    try {
      final result = await RoomPresenceClient().connected(
        roomId: roomId,
        restoreVoice: _roomPresenceVoiceWasActive,
      );
      final user = ref.read(authControllerProvider).user;
      if (user?.invisibleMode != true) {
        unawaited(ApplicationPresenceClient().heartbeat(activeRoomId: roomId));
      }
      if (!result.restored || !mounted) return;
      await _waitStartupRecoveryAudioIfPending();
      if (!mounted || _isLeavingRoom) return;
      await ref.read(audioFeedbackProvider).play(AppSound.connectionRestored);
      if (mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).text('استعدت الاتصال بالغرفة.'),
        );
      }
      final room = ref.read(roomDetailsProvider(roomId)).asData?.value;
      if (result.restoreVoice &&
          canUseRoomVoiceChannel(room, userId: user?.id) &&
          ref.read(voiceRoomControllerProvider).status !=
              VoiceConnectionStatus.connected) {
        await ref
            .read(voiceRoomControllerProvider.notifier)
            .connect(roomId, mutedByRoomOwner: mutedByRoomOwner);
      }
    } catch (_) {
      // تبقى العضوية قائمة وتعيد النبضة التالية المحاولة بلا رسالة تقنية.
    }
  }


  void _trackRoomServerConnection(bool isOnline) {
    if (_isLeavingRoom) return;
    final previous = _knownServerOnline;
    _knownServerOnline = isOnline;
    if (previous == null || previous == isOnline) {
      return;
    }

    _serverConnectionDebounceTimer?.cancel();

    if (!isOnline) {
      // ننتظر 2.5 ثانية للتأكد من استمرار الانقطاع قبل تحديث Firestore وإزعاج باقي أعضاء الغرفة
      _serverConnectionDebounceTimer = Timer(
        const Duration(milliseconds: 2500),
        () {
          if (!mounted || _isLeavingRoom) return;
          if (_knownServerOnline == false) {
            _publishRoomServerConnectionStatus(false);
          }
        },
      );
    } else {
      if (_lastPublishedServerOnlineToFirestore == false) {
        // إذا كنا قد نشرنا للأعضاء مسبقاً أننا فقدنا الاتصال، نعلن فوراً استعادة الاتصال
        _publishRoomServerConnectionStatus(true);
      }
    }
  }

  void _publishRoomServerConnectionStatus(bool isOnline) {
    _lastPublishedServerOnlineToFirestore = isOnline;
    // حالة اتصال الصوت الحي في الغرفة يديرها محرك Agora حصرياً عبر _synchronizeVoiceConnectionStatus
    // ولا نسمح لفحص البينغ لخادم HTTP بالتدخل أو وسم العضو كفاقد للاتصال طالما صوته متصل ويعمل.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      AppLifecycleState? lifecycle;
      try {
        lifecycle = WidgetsBinding.instance.lifecycleState;
      } catch (_) {}
      if (lifecycle == AppLifecycleState.paused ||
          lifecycle == AppLifecycleState.inactive ||
          lifecycle == AppLifecycleState.detached) {
        return;
      }
      Accessibility.announce(
        context,
        isOnline
            ? AppStrings.of(context)
                  .text('استعاد التطبيق الاتصال بخادم GamePlanet.')
            : AppStrings.of(context)
                  .text('فقد التطبيق الاتصال بخادم GamePlanet.'),
      );
    });
  }

  void _synchronizeCurrentMembership({
    required String roomId,
    required bool isMember,
    required RoomModerationEvent? lastModerationEvent,
  }) {
    if (_isLeavingRoom ||
        ref.read(activeRoomIdProvider.notifier).isVoluntaryLeave(roomId)) {
      return;
    }
    if (!isMember) {
      if (_wasCurrentUserMember && _removalHandledForRoomId != roomId) {
        _removalHandledForRoomId = roomId;
        unawaited(_leaveAfterOwnerRemoval(lastModerationEvent));
      }
      return;
    }
    _wasCurrentUserMember = true;
    _removalHandledForRoomId = null;
  }

  Future<void> _leaveAfterOwnerRemoval(
    RoomModerationEvent? lastModerationEvent,
  ) async {
    // **المسح أولاً، ولو كان الطرد هو السبب.**
    // هنا المستخدم أُخرج فعلاً (طرد أو حظر أو فقد اتصال)، فمسح الغرفة النشطة
    // لا يُخفي شيئاً — بل يمنع `ActiveRoomController` من إعادة قراءة الحذف
    // بعد أن عالجناه، فيكرّر الإعلان مرتين.
    ref.read(activeRoomIdProvider.notifier).clearIf(widget.roomId);
    unawaited(ref.read(audioFeedbackProvider).stopAllRoomGameAudio());
    unawaited(ref.read(gameAnnouncerProvider).stop());
    await ref.read(voiceRoomControllerProvider.notifier).disconnect();
    if (!mounted) {
      return;
    }
    final wasAnnouncedAsModeration =
        lastModerationEvent?.memberId ==
            ref.read(authControllerProvider).user?.id &&
        (lastModerationEvent?.type == RoomModerationEventType.memberKicked ||
            lastModerationEvent?.type == RoomModerationEventType.memberBanned ||
            // الطرد لفقد الاتصال يُعلَن من مسار حدث الإشراف بالنصّ نفسه
            // («تم طردك من الغرفة بسبب فقدان الاتصال»)، فإعلانه هنا ثانيةً
            // يكرّر الجملة مرتين في أذن المستخدم.
            lastModerationEvent?.type ==
                RoomModerationEventType.memberRemovedConnectionLost);
    if (!wasAnnouncedAsModeration) {
      Accessibility.announce(
        context,
        AppStrings.of(context).text('تم طردك من الغرفة بسبب فقدان الاتصال.'),
      );
    }
    _returnAfterLeavingRoom();
  }


  void _handleDeletedRoom() {
    if (_isLeavingRoom ||
        ref.read(activeRoomIdProvider.notifier).isVoluntaryLeave(widget.roomId) ||
        _removalHandledForRoomId == widget.roomId) {
      return;
    }
    _removalHandledForRoomId = widget.roomId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_leaveAfterDeletedRoom());
    });
  }

  Future<void> _leaveAfterDeletedRoom() async {
    ref.read(activeRoomIdProvider.notifier).clearIf(widget.roomId);
    unawaited(ref.read(audioFeedbackProvider).stopAllRoomGameAudio());
    unawaited(ref.read(gameAnnouncerProvider).stop());
    await ref.read(voiceRoomControllerProvider.notifier).disconnect();
    if (!mounted) {
      return;
    }
    Accessibility.announce(
      context,
      AppStrings.of(context).text('أغلق مالك الغرفة هذه الغرفة.'),
    );
    _returnAfterLeavingRoom();
  }

  void _trackIncomingRoomMessages(
    List<ChatMessage> messages,
    String currentUserId,
  ) {
    final currentIds = messages.map((message) => message.id).toSet();
    final previousIds = _knownRoomMessageIds;
    _knownRoomMessageIds = currentIds;
    final newMessages = previousIds == null
        ? const <ChatMessage>[]
        : messages
              .where((message) => !previousIds.contains(message.id))
              .toList(growable: false);
    if (newMessages.isNotEmpty) {
      final announcements = newMessages
          .map(
            (message) => message.senderId == currentUserId
                ? AppStrings.of(context)
                      .text('أرسلت رسالة: {message}', {'message': message.body})
                : AppStrings.of(context).text('رسالة من {name}: {message}', {
                    'name': message.senderDisplayName,
                    'message': message.body,
                  }),
          )
          .join('، ');
      unawaited(() async {
        await ref.read(audioFeedbackProvider).play(AppSound.messageReceived);
        if (!mounted) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            Accessibility.announce(context, announcements);
          }
        });
      }());
    }
  }

  Future<bool?> _confirmOwnerAction(
    BuildContext context,
    String title,
    String message,
  ) {
    return showGamePlanetDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(message),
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

}
