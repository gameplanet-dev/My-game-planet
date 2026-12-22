part of 'firestore_rooms_repository.dart';

class FirestoreRoomsRepository implements RoomsRepository {
  FirestoreRoomsRepository(this._firestore, this._notificationTrigger);

  final FirebaseFirestore _firestore;
  final NotificationTriggerClient _notificationTrigger;
  final RoomPresenceClient _presenceClient = RoomPresenceClient();

  CollectionReference<Map<String, dynamic>> get _rooms =>
      _firestore.collection('rooms');

  @override
  Stream<List<Room>> watchRooms() {
    // Fix N+1 reads: for the rooms list we don't fetch members subcollection
    // per document. Use denormalized owner fields to build a minimal members stub.
    //
    // فلترة الحماية من «الغرفة الشبح»: لا نثق بالعدّاد وحده. غرفة بلا مالك
    // مُعرّف، أو لم تُحدَّث منذ مدة طويلة جدًا، لا تظهر في القائمة. هذا حزام
    // أمان بجانب المتصفّح الدوري على الخادم: حتى لو بقيت وثيقة عالقة، لا يراها
    // الناس كغرفة قابلة للانضمام.
    const abandonedRoomCutoff = Duration(hours: 6);
    return _rooms
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .map((snapshot) {
          // **الوقت يُحسب عند كل لقطة، لا عند بناء التدفّق.**
          //
          // كان `nowUtc` يُحسب مرّة واحدة خارج `.map`، فيبقى ثابتاً طول عمر
          // الاشتراك. وغرفة تبقى مفتوحة ساعات في التطبيق تُقاس بساعة بدء
          // الاشتراك، فتصير «قديمة» قبل أوانها — وتختفي من القائمة عند أول
          // تحديث بعد ست ساعات من فتح التطبيق، لا بعد ست ساعات من آخر نشاط.
          final nowUtc = DateTime.now().toUtc();
          return snapshot.docs
              .where((document) {
                final data = document.data();
                final memberCount = data['memberCount'] as int? ?? 1;
                if (memberCount <= 0) return false;
                final ownerId = data['ownerId'] as String? ?? '';
                if (ownerId.isEmpty) return false;
                // غرفة لم تُحدَّث منذ ساعات ولا تُنشَأ في مثل هذه الحالة:
                // نعتبرها مهجورة ونخفيها حتى ينظّفها الخادم.
                final updatedAt = (data['updatedAt'] as Timestamp?)?.toDate();
                final createdAt = (data['createdAt'] as Timestamp?)?.toDate();
                final reference = (updatedAt ?? createdAt)?.toUtc();
                if (reference != null &&
                    nowUtc.difference(reference) > abandonedRoomCutoff) {
                  return false;
                }
                return true;
              })
              .map(
                (document) => _roomFromData(
                  id: document.id,
                  data: document.data(),
                  members: [
                    RoomMember(
                      userId: document.data()['ownerId'] as String? ?? '',
                      displayName:
                          document.data()['ownerDisplayName'] as String? ??
                          'مالك الغرفة',
                      handle: '',
                      role: RoomMemberRole.owner,
                      joinedAt: DateTime.fromMillisecondsSinceEpoch(
                        0,
                        isUtc: true,
                      ),
                    ),
                  ],
                ),
              )
              .toList(growable: false);
        });
  }

  @override
  Stream<Room?> watchRoom(String roomId) {
    final roomReference = _rooms.doc(roomId);
    late final StreamController<Room?> controller;
    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
    roomSubscription;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? memberSubscription;
    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
    selfMemberSubscription;
    StreamSubscription<DocumentSnapshot<Map<String, dynamic>>>?
    moderationSubscription;
    DocumentSnapshot<Map<String, dynamic>>? latestRoom;
    DocumentSnapshot<Map<String, dynamic>>? latestModeration;
    var latestMembers = const <RoomMember>[];
    RoomMember? selfMember;
    var membersLoaded = false;

    void emitLatest() {
      final snapshot = latestRoom;
      final data = snapshot?.data();
      if (snapshot == null || !snapshot.exists || data == null) {
        controller.add(null);
        return;
      }
      // **دمج وثيقة حالة الإشراف:** في v7 يعيش `lastModerationEvent` و
      // `forcedSpectatorIds` في `state/moderation` (يقرؤها الأعضاء فقط).
      // إن وُجدت الوثيقة تتقدّم قيمها؛ وإن غابت (غرفة قديمة أو زائر لا
      // يملك قراءتها) تبقى قيم وثيقة الغرفة — أي أن الغرف القديمة تعمل
      // كما هي حتى أول كتابة إشرافية فيها.
      final merged = Map<String, dynamic>.from(data);
      final moderation = latestModeration;
      if (moderation != null && moderation.exists) {
        final moderationData = moderation.data();
        if (moderationData != null) {
          if (moderationData.containsKey('lastModerationEvent')) {
            merged['lastModerationEvent'] =
                moderationData['lastModerationEvent'];
          } else {
            merged.remove('lastModerationEvent');
          }
          merged['forcedSpectatorIds'] =
              moderationData['forcedSpectatorIds'] ?? const <String>[];
        }
      }
      final combinedMembers = List<RoomMember>.from(latestMembers);
      if (selfMember != null &&
          !combinedMembers.any((m) => m.userId == selfMember!.userId)) {
        combinedMembers.add(selfMember!);
      }
      controller.add(
        _roomFromData(
          id: snapshot.id,
          data: merged,
          // قبل وصول أول لقطة للأعضاء نستخدم مالك الغرفة الظاهر للزائر أو العضو نفسه.
          // بعد وصول لقطة فارغة يجب إبقاء القائمة فارغة؛ وإلا سيظهر المالك
          // كعضو وهمي بعد مغادرته أو حذف عضويته.
          members: !membersLoaded && combinedMembers.isEmpty
              ? [
                  RoomMember(
                    userId: data['ownerId'] as String? ?? '',
                    displayName:
                        data['ownerDisplayName'] as String? ?? 'مالك الغرفة',
                    handle: '',
                    role: RoomMemberRole.owner,
                    joinedAt: DateTime.fromMillisecondsSinceEpoch(
                      0,
                      isUtc: true,
                    ),
                  ),
                ]
              : combinedMembers,
        ),
      );
    }

    void subscribeMembers() {
      memberSubscription?.cancel();
      memberSubscription = roomReference
          .collection('members')
          .orderBy('joinedAt')
          .snapshots()
          .listen(
            (snapshot) {
              membersLoaded = true;
              latestMembers = snapshot.docs.map(_memberFromDocument).toList();
              emitLatest();
            },
            // لا يستطيع زائر غرفة خاصة سرد الأعضاء قبل أن يصبح عضواً.
            // تبقى بيانات المالك العامة متاحة في وثيقة الغرفة نفسها.
            onError: (_) => emitLatest(),
          );
    }

    controller = StreamController<Room?>(
      onListen: () {
        roomSubscription = roomReference.snapshots().listen((snapshot) {
          latestRoom = snapshot;
          emitLatest();
        }, onError: controller.addError);

        // وثيقة حالة الإشراف: يقرؤها الأعضاء فقط، فالزائر يتلقّى رفضاً —
        // يُبتلع هنا ويبقى على قيم وثيقة الغرفة كما ينبغي لغير العضو.
        moderationSubscription = _moderationStateReference(roomId)
            .snapshots()
            .listen((moderationSnapshot) {
              latestModeration = moderationSnapshot;
              emitLatest();
            }, onError: (_) {});

        final currentUserId = FirebaseAuth.instance.currentUser?.uid;
        if (currentUserId != null && currentUserId.isNotEmpty) {
          selfMemberSubscription = roomReference
              .collection('members')
              .doc(currentUserId)
              .snapshots()
              .listen((docSnapshot) {
                if (docSnapshot.exists && docSnapshot.data() != null) {
                  final wasNull = selfMember == null;
                  selfMember = _memberFromDocument(docSnapshot);
                  if (wasNull) {
                    // المستخدم أصبح عضواً! نعيد فوراً الاشتراك في قائمة الأعضاء كاملة
                    subscribeMembers();
                  }
                  emitLatest();
                } else {
                  if (selfMember != null) {
                    selfMember = null;
                    emitLatest();
                  }
                }
              }, onError: (_) {});
        }

        subscribeMembers();
      },
      onPause: () {
        roomSubscription?.pause();
        memberSubscription?.pause();
        selfMemberSubscription?.pause();
        moderationSubscription?.pause();
      },
      onResume: () {
        roomSubscription?.resume();
        memberSubscription?.resume();
        selfMemberSubscription?.resume();
        moderationSubscription?.resume();
      },
      onCancel: () async {
        await roomSubscription?.cancel();
        await memberSubscription?.cancel();
        await selfMemberSubscription?.cancel();
        await moderationSubscription?.cancel();
      },
    );
    return controller.stream;
  }

  /// قراءة واحدة لغرفة، بلا اشتراك حيّ.
  ///
  /// تقرأ وثيقة الغرفة ومجموعتها الفرعية `members` مرة واحدة، ثم تُغلق. تُبنى
  /// النتيجة بنفس `_roomFromData` التي يستعملها `watchRoom`، فالحقول — الخصوصية
  /// ونوع الوصول ودقّ الباب وإحصاء الأعضاء — تُفسَّر بقاعدة واحدة لا نسختين
  /// قد تختلفان لاحقاً.
  ///
  /// ولذلك لا تُستعمل `watchRoom(...).first` بدلاً منها: تلك تفتح ثلاثة
  /// اشتراكات ثم تُلغيها فوراً، فتُحمّل قراءات لا يحتاجها أحد وتُمرّر خطأ
  /// الصلاحية بلا تعافٍ. هذه قراءة واحدة صريحة.
  @override
  Future<Room?> getRoom(String roomId) async {
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await _rooms
        .doc(roomId)
        .get();
    final Map<String, dynamic>? data = snapshot.data();
    if (!snapshot.exists || data == null) return null;

    // ── قراءة الأعضاء قد تُرفض، وهذا ليس خطأً ────────────────────────────
    //
    // قواعد Firestore تمنع غير العضو من قراءة `members` في الغرفة الخاصة.
    // وكانت هذه القراءة بلا حماية، فيرمي `getRoom` استثناء
    // `permission-denied` عند تتبّع صديق إلى غرفة خاصة — فيسقط المستدعي إلى
    // الفرع الافتراضي (غرفة عامة) ويتجاوز نافذة كلمة المرور وطلب الاستئذان.
    // أي أن **الحماية نفسها كانت تُنتج تجاوزاً**: الرفض يصير «لا حماية».
    //
    // والمخرج ليس إخفاء الخطأ: القواعد تمنع الأعضاء لأنهم غير معنيّين. فنُكمل
    // بمالك الغرفة وحده من حقول الوثيقة — نفس ما تفعله `watchRoom` قبل وصول
    // أول لقطة للأعضاء — فتبقى الخصوصية مقروءة ويُفتح المسار الصحيح
    // (كلمة المرور أو دقّ الباب).
    List<RoomMember> members;
    try {
      final memberSnapshot = await _rooms
          .doc(roomId)
          .collection('members')
          .get();
      members = memberSnapshot.docs.map(_memberFromDocument).toList();
    } on FirebaseException catch (error) {
      if (error.code != 'permission-denied') rethrow;
      members = [
        RoomMember(
          userId: data['ownerId'] as String? ?? '',
          displayName: data['ownerDisplayName'] as String? ?? 'مالك الغرفة',
          handle: '',
          role: RoomMemberRole.owner,
          joinedAt: DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
        ),
      ];
    }

    // دمج وثيقة حالة الإشراف إن وُجدت وكانت مقروءة (الأعضاء فقط) — نفس
    // قاعدة الدمج في `watchRoom` حتى لا تختلف القراءة الواحدة عن الاشتراك.
    final merged = Map<String, dynamic>.from(data);
    try {
      final moderation = await _moderationStateReference(roomId).get();
      if (moderation.exists) {
        final moderationData = moderation.data();
        if (moderationData != null) {
          if (moderationData.containsKey('lastModerationEvent')) {
            merged['lastModerationEvent'] =
                moderationData['lastModerationEvent'];
          } else {
            merged.remove('lastModerationEvent');
          }
          merged['forcedSpectatorIds'] =
              moderationData['forcedSpectatorIds'] ?? const <String>[];
        }
      }
    } on FirebaseException catch (error) {
      if (error.code != 'permission-denied') rethrow;
    }

    return _roomFromData(id: roomId, data: merged, members: members);
  }

  @override
  Stream<List<ChatMessage>> watchMessages(String roomId) {
    return _rooms
        .doc(roomId)
        .collection('messages')
        .orderBy('createdAt', descending: true)
        .limit(100)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(
                (document) =>
                    _messageFromDocument(roomId: roomId, document: document),
              )
              .toList()
              .reversed
              .toList(),
        );
  }

  @override
  Stream<List<RoomJoinRequest>> watchJoinRequests(String roomId) {
    late StreamController<List<RoomJoinRequest>> controller;
    StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? subscription;
    Timer? timer;
    var requests = <RoomJoinRequest>[];
    void publish() {
      if (!controller.isClosed) {
        controller.add(requests.where((r) => r.isActionable).toList());
      }
    }

    controller = StreamController<List<RoomJoinRequest>>(
      onListen: () {
        subscription = _rooms
            .doc(roomId)
            .collection('joinRequests')
            .orderBy('requestedAt')
            .snapshots()
            .listen(
              (snapshot) {
                requests = snapshot.docs
                    .map((doc) => _joinRequestFromDocument(roomId, doc))
                    .toList();
                publish();
              },
              onError: (Object error, StackTrace stack) =>
                  controller.addError(error, stack),
            );
        timer = Timer.periodic(const Duration(seconds: 1), (_) => publish());
      },
      onCancel: () async {
        timer?.cancel();
        await subscription?.cancel();
      },
    );
    return controller.stream;
  }

  @override
  Stream<RoomJoinRequest?> watchJoinRequest({
    required String roomId,
    required String userId,
  }) {
    return _rooms
        .doc(roomId)
        .collection('joinRequests')
        .doc(userId)
        .snapshots()
        .map(
          (snapshot) => snapshot.exists
              ? _joinRequestFromDocument(roomId, snapshot)
              : null,
        );
  }

  @override
  Stream<List<BannedRoomMember>> watchBannedMembers(String roomId) {
    return _rooms
        .doc(roomId)
        .collection('bannedMembers')
        .orderBy('bannedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map(_bannedMemberFromDocument)
              .toList(growable: false),
        );
  }

  /// **سقف القراءة ٧٠٠ حدث** — وهو سبعة أضعاف سقف التبويب الواحد (١٠٠ × ٧).
  ///
  /// ولماذا سبعة أضعافه بالضبط: لو قرأنا سقف تبويب واحد فقط، لأفرغ تبويبٌ
  /// صاخبٌ حصة القراءة كلها فبقي تبويب آخر فارغاً رغم أن له مئة حدث محفوظة.
  /// ولو قرأنا بلا حدّ لسحبنا آلاف الوثائق إلى هاتف مستخدم يملأ بطاريةً
  /// وبيانات. والسبعة تُبقي كل تبويب قادراً على بلوغ سقفه.
  static const int _roomLogReadLimit = 700;

  @override
  Stream<List<RoomLogEvent>> watchRoomLog(String roomId) {
    return _rooms
        .doc(roomId)
        .collection('roomLog')
        // الترتيب بالرقم التسلسلي لا بالوقت: ساعات الأجهزة تنحرف، والترتيب
        // الزمني كان سيُقدّم حدثاً متأخراً على سابقه فيبدو السجل ناقضاً لنفسه.
        .orderBy('seq', descending: true)
        .limit(_roomLogReadLimit)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((document) => RoomLogEvent.fromData(document.data()))
              .toList(growable: false),
        );
  }

  /// **الرقم التسلسلي يُشتقّ من وثيقة الغرفة، لا يُقرأ من مجموعة السجل.**
  ///
  /// ولماذا: لو قرأناه بقراءة أعلى رقم في المجموعة، لتساوى رقم حدثين
  /// متزامنين (كلاهما قرأ ٤٠ قبل أن يكتب أحدهما ٤١) فتعادل الترتيب واختلّ
  /// التسلسل الزمني. والزيادة الذرّية على حقل واحد في وثيقة الغرفة تحسم
  /// السباق: Firestore يعيد المحاولة عند التعارض فتحصل كل دفعة على مدى فريد.
  ///
  /// **والحقل `roomLogSeq` ولا يقترب من `lastModerationEvent`:** ذاك يقرؤه
  /// كل عضو ويُعلَن صوتياً، وكتابته هنا كانت ستبثّ إعلاناً كاذباً (القيمة
  /// تتغيّر فيظن العميل أن حدثاً جديداً وقع). فالحقلان منفصلان عمداً.
  @override
  Future<void> appendRoomLogEvents({
    required String roomId,
    required List<RoomLogEvent> events,
  }) async {
    if (events.isEmpty) return;
    final roomReference = _rooms.doc(roomId);
    final logCollection = roomReference.collection('roomLog');
    await _firestore.runTransaction((transaction) async {
      final roomSnapshot = await transaction.get(roomReference);
      if (!roomSnapshot.exists) {
        // الغرفة حُذفت (خرج آخر إنسان) فلا سجل لها. لا نرمي: الحذف المتزامن
        // أمر طبيعي، وإفشال الإجراء الإشرافي بسببه كان سيُظهر خطأً للمالك
        // على إجراء نجح فعلاً في كل ما يهمّه.
        return;
      }
      final startingSeq =
          (roomSnapshot.data()?['roomLogSeq'] as num?)?.toInt() ?? 0;
      // **الكتابة من الأقدم للأحدث** كي يوافق رقم التسلسل ترتيب الوقوع حتى
      // لو أرسل الاستدعاء قائمة مقلوبة.
      final ordered = [...events]
        ..sort((a, b) => a.occurredAt.compareTo(b.occurredAt));
      for (var index = 0; index < ordered.length; index++) {
        transaction.set(
          logCollection.doc(),
          ordered[index].copyWith(seq: startingSeq + index + 1).toData(),
        );
      }
      transaction.update(roomReference, {
        'roomLogSeq': startingSeq + ordered.length,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
    // **التنظيف بعد الكتابة وبلا انتظار.** إجراء المالك يجب ألا يبطؤه حذفُ
    // أحداث قديمة لا علاقة لها بما فعله؛ ولو فشل التنظيف فأسوأ ما يحدث أن
    // يبقى السجل فوق السقف قليلاً حتى الكتابة التالية.
    unawaited(_pruneRoomLog(roomId).catchError((_) {}));
  }

  /// يقتطع الأقدم بعد تجاوز السقف، **لكل تبويب على حدة**.
  ///
  /// **لماذا التنظيف هنا لا في الخادم:** لا خادم يرى أحداث العميل. والتنظيف
  /// يُشغَّل بعد كتابة ناجحة فقط، وبلا انتظار، فلا يُبطئ إجراء المالك.
  ///
  /// **والاقتطاع لكل تبويب لا للمجموع** كما اختاره المستخدم: سقف مشترك كان
  /// سيُفرغ التبويب الهادئ لأن تبويب الانضمام والمغادرة أسرع حركةً بفارق كبير.
  ///
  /// **واستعلام واحد بلا `whereIn` على النوع — وهذا إصلاح لا تبسيط.**
  /// كان هنا `.where('type', whereIn: typeNames).orderBy('seq', ...)`، وهو
  /// يحتاج فهرساً مركّباً على `(type, seq)` **غير موجود في `firestore.indexes`
  /// ولا في المشروع أصلاً**. فكان الاستعلام يفشل دائماً بـ`failed-precondition`،
  /// والخطأ يُبتلع في `catchError` عند الاستدعاء، فلا يُلاحَظ شيء ويبقى السجل
  /// ينمو بلا حدّ. والتصفية حسب التبويب تجري في الذاكرة الآن: قراءة واحدة
  /// مرتبة بـ`seq` تنازلياً، ثم كل تبويب يقتطع ما زاد عن سقفه.
  Future<void> _pruneRoomLog(String roomId) async {
    // **الحذف حقّ المالك وحده، والقواعد تمنعه لغيره صراحةً.** فمحاولة عضو
    // عادي كانت تُنتج `permission-denied` على كل كتابة سجل بلا سبب.
    final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';
    if (currentUserId.isEmpty) return;
    final roomSnapshot = await _rooms.doc(roomId).get();
    if (!roomSnapshot.exists) return;
    if ((roomSnapshot.data()?['ownerId'] as String? ?? '') != currentUserId) {
      return;
    }

    final logCollection = _rooms.doc(roomId).collection('roomLog');
    final snapshot = await logCollection
        .orderBy('seq', descending: true)
        .limit(roomLogPruneScanLimit)
        .get();
    if (snapshot.docs.isEmpty) return;

    for (final tab in roomLogTabTypes.keys) {
      final typeNames = roomLogTabTypes[tab]!.map((type) => type.name).toSet();
      final matching = snapshot.docs
          .where(
            (document) =>
                typeNames.contains(document.data()['type'] as String? ?? ''),
          )
          .toList();
      if (matching.length <= roomLogMaxEventsPerTab) continue;
      // الاستعلام تنازلي بـ`seq`، فالفائض هو **ذيل** القائمة (الأقدم).
      final excess = matching.skip(roomLogMaxEventsPerTab).toList();
      // الدفعات محدودة بأربعمئة كتابة كما في كل حذف آخر في هذا الملف.
      for (var start = 0; start < excess.length; start += 400) {
        final batch = _firestore.batch();
        for (final document in excess.skip(start).take(400)) {
          batch.delete(document.reference);
        }
        await batch.commit();
      }
    }
  }

  /// وثيقة حالة الإشراف (`rooms/{id}/state/moderation`): تحمل
  /// `lastModerationEvent` و`forcedSpectatorIds` — يقرؤها الأعضاء فقط، خلافاً
  /// لوثيقة الغرفة المكشوفة لكل مستخدم سجّل دخوله. تُنشأ مع الغرفة، وتُنشأ
  /// أيضاً عند أول كتابة إشرافية في غرفة قديمة (set+merge).
  DocumentReference<Map<String, dynamic>> _moderationStateReference(
    String roomId,
  ) => _rooms.doc(roomId).collection('state').doc('moderation');

  @override
  Future<Room> create(Room room) async {
    final roomReference = _rooms.doc(room.id);
    final owner = room.members.first;
    final batch = _firestore.batch();
    batch.set(roomReference, {
      'name': room.name,
      'type': room.type.name,
      'ownerId': room.ownerId,
      'ownerDisplayName': room.ownerDisplayName,
      'topic': room.topic,
      'privacy': room.privacy.name,
      'requiresKnock': room.requiresKnock,
      'accessMode': room.accessMode.name,
      'memberCount': 1,
      'muteAllMembers': false,
      'blockAllText': false,
      if (room.moveSourceRoomId != null && room.moveSourceRoomId!.isNotEmpty)
        'moveSourceRoomId': room.moveSourceRoomId,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    batch.set(
      roomReference.collection('members').doc(owner.userId),
      _memberData(owner),
    );
    batch.set(_moderationStateReference(room.id), {
      'forcedSpectatorIds': <String>[],
      'updatedAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
    return room;
  }

  @override
  Future<RoomJoinResult> join({required String roomId, required AppUser user}) =>
      _joinInTransaction(roomId: roomId, user: user);

  @override
  Future<RoomJoinResult> joinViaMoveOffer({
    required String sourceRoomId,
    required String targetRoomId,
    required AppUser user,
  }) => _joinInTransaction(
    roomId: targetRoomId,
    user: user,
    moveSourceRoomId: sourceRoomId,
  );

  Future<RoomJoinResult> _joinInTransaction({
    required String roomId,
    required AppUser user,
    String? moveSourceRoomId,
  }) {
    final roomReference = _rooms.doc(roomId);
    final memberReference = roomReference.collection('members').doc(user.id);
    final bannedReference = roomReference
        .collection('bannedMembers')
        .doc(user.id);
    return _firestore.runTransaction((transaction) async {
      final roomSnapshot = await transaction.get(roomReference);
      if (!roomSnapshot.exists) {
        return RoomJoinResult.notFound;
      }
      final bannedSnapshot = await transaction.get(bannedReference);
      if (bannedSnapshot.exists) {
        return RoomJoinResult.banned;
      }
      final roomData = roomSnapshot.data()!;
      final memberSnapshot = await transaction.get(memberReference);
      if (memberSnapshot.exists) {
        return RoomJoinResult.alreadyMember;
      }
      final ownerId = roomData['ownerId'] as String? ?? '';
      final privacy = _privacyFrom(roomData['privacy'] as String?);
      final isAuthorizedMoveJoin =
          moveSourceRoomId != null &&
          moveSourceRoomId.isNotEmpty &&
          (roomData['moveSourceRoomId'] as String?)?.trim() == moveSourceRoomId;
      final moderationStateSnapshot = await transaction.get(
        roomReference.collection('moderationStates').doc(user.id),
      );
      final rawModerationState = moderationStateSnapshot.data();
      final moderationState = rawModerationState?['ownerId'] == ownerId
          ? rawModerationState
          : null;
      // **قائمة المتفرجين المفروضين من وثيقة الحالة في v7** — مع سقوط على
      // حقل الغرفة القديم للغرف التي سبقت الترحيل.
      final moderationDocSnapshot = await transaction.get(
        _moderationStateReference(roomId),
      );
      final forcedSpectatorSource = moderationDocSnapshot.exists
          ? moderationDocSnapshot.data()!
          : roomData;
      final voiceMuted =
          (roomData['muteAllMembers'] as bool? ?? false) ||
          (moderationState?['isVoiceMutedByOwner'] as bool? ?? false);
      final textBlocked =
          (roomData['blockAllText'] as bool? ?? false) ||
          (moderationState?['isTextBlocked'] as bool? ?? false);
      final globalBlockReference = _firestore
          .collection('users')
          .doc(ownerId)
          .collection('blockedUsers')
          .doc(user.id);
      final globalBlockSnapshot = await transaction.get(globalBlockReference);
      if (_isBlockActive(globalBlockSnapshot)) {
        return RoomJoinResult.blockedByOwner;
      }
      // الحظر متبادل: إن كان المستخدم نفسه حاظراً للمالك، لا يُسمح له بدخول
      // غرفته. هذا يطابق دلالات blockedBy في طبقة التواصل الاجتماعي ويقفل
      // الثغرة التي تسمح لمن حظر المالك بالانضمام إلى غرفته.
      final reverseBlockSnapshot = await transaction.get(
        _firestore
            .collection('users')
            .doc(user.id)
            .collection('blockedUsers')
            .doc(ownerId),
      );
      if (_isBlockActive(reverseBlockSnapshot)) {
        return RoomJoinResult.blockedByOwner;
      }
      final ownerProfile = await transaction.get(
        _firestore.collection('users').doc(ownerId),
      );
      final joinPrivacy =
          ownerProfile.data()?['roomJoinPrivacy'] as String? ??
          PlayerPrivacy.everyone.name;
      if (!isAuthorizedMoveJoin &&
          user.id != ownerId &&
          joinPrivacy == PlayerPrivacy.friendsOnly.name) {
        final friendship = await transaction.get(
          _firestore
              .collection('users')
              .doc(ownerId)
              .collection('friends')
              .doc(user.id),
        );
        if (!friendship.exists) {
          return RoomJoinResult.ownerFriendsOnly;
        }
      }
      final memberCount = (roomData['memberCount'] as num?)?.toInt() ?? 0;
      if (memberCount >= maxRoomMembers) {
        return RoomJoinResult.roomFull;
      }
      if (!isAuthorizedMoveJoin && privacy == RoomPrivacy.private) {
        return _accessModeFrom(roomData['accessMode'] as String?) ==
                RoomAccessMode.password
            ? RoomJoinResult.passwordRequired
            : RoomJoinResult.knockRequired;
      }
      final forcedSpectator = _isForcedSpectator(
        forcedSpectatorSource,
        user.id,
      );
      transaction.set(
        memberReference,
        _memberData(
          RoomMember(
            userId: user.id,
            displayName: user.displayName,
            handle: user.handle,
            role: RoomMemberRole.member,
            joinedAt: DateTime.now().toUtc(),
            isVoiceMutedByOwner: voiceMuted,
            isTextBlocked: textBlocked,
            isGameListener: forcedSpectator,
            isGameListenerForcedByOwner: forcedSpectator,
          ),
        ),
      );
      transaction.update(roomReference, {
        'memberCount': FieldValue.increment(1),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      // **حدث الانضمام يُكتب بعد إنشاء العضوية في نفس المعاملة.** والفاعل هو
      // المنضمّ نفسه — لا المالك — لأن الانضمام فعلٌ اختاره لا عقوبة وقعت عليه.
      _appendLogInTransaction(
        transaction: transaction,
        roomSnapshot: roomSnapshot,
        roomReference: roomReference,
        type: RoomLogEventType.memberJoined,
        actorId: user.id,
        targetId: '',
        // اسم المنضمّ مأخوذ من الحساب نفسه لأن وثيقة العضو كُتبت للتوّ ولا
        // تُقرأ في المعاملة نفسها.
        actorName: user.displayName,
        targetName: '',
        details: {'name': user.displayName},
      );
      return RoomJoinResult.joined;
    });
  }

  @override
  Stream<List<RoomMoveOffer>> watchMoveOffers(String roomId) {
    return _rooms
        .doc(roomId)
        .collection('moveOffers')
        .orderBy('createdAt', descending: true)
        .limit(10)
        .snapshots()
        .transform(
          StreamTransformer.fromHandlers(
            handleData: (snapshot, sink) {
              sink.add(
                snapshot.docs
                    .map(
                      (doc) => RoomMoveOffer.fromData(
                        id: doc.id,
                        data: doc.data(),
                      ),
                    )
                    .toList(growable: false),
              );
            },
            handleError: (error, stackTrace, sink) {
              if (error is FirebaseException &&
                  error.code == 'permission-denied') {
                sink.add(const <RoomMoveOffer>[]);
                return;
              }
              sink.addError(error, stackTrace);
            },
          ),
        );
  }

  @override
  Future<void> publishMoveOffer({
    required String sourceRoomId,
    required RoomMoveOffer offer,
  }) {
    final safeInitiatorName = offer.initiatorName.trim().length > 100
        ? offer.initiatorName.trim().substring(0, 100)
        : (offer.initiatorName.trim().isEmpty
              ? 'مستخدم'
              : offer.initiatorName.trim());
    final safeTargetName = offer.targetRoomName.trim().length > 60
        ? offer.targetRoomName.trim().substring(0, 60)
        : (offer.targetRoomName.trim().isEmpty
              ? 'غرفة الدردشة'
              : offer.targetRoomName.trim());
    return _rooms
        .doc(sourceRoomId)
        .collection('moveOffers')
        .doc(offer.id)
        .set({
          'id': offer.id,
          'initiatorId': offer.initiatorId,
          'initiatorName': safeInitiatorName,
          'targetRoomId': offer.targetRoomId,
          'targetRoomName': safeTargetName,
          'targetRoomType': offer.targetRoomType.name,
          'createdAt': FieldValue.serverTimestamp(),
          'expiresAt': Timestamp.fromDate(offer.expiresAt.toUtc()),
        });
  }

  @override
  Future<RoomJoinResult> requestToJoin({
    required String roomId,
    required AppUser user,
  }) {
    final roomReference = _rooms.doc(roomId);
    final requestReference = roomReference
        .collection('joinRequests')
        .doc(user.id);
    final memberReference = roomReference.collection('members').doc(user.id);
    final bannedReference = roomReference
        .collection('bannedMembers')
        .doc(user.id);
    return _firestore.runTransaction((transaction) async {
      final roomSnapshot = await transaction.get(roomReference);
      if (!roomSnapshot.exists) {
        return RoomJoinResult.notFound;
      }
      final roomData = roomSnapshot.data()!;
      final ownerId = roomData['ownerId'] as String? ?? '';
      if (ownerId.isEmpty) {
        return RoomJoinResult.notFound;
      }
      final memberSnapshot = await transaction.get(memberReference);
      if (memberSnapshot.exists) {
        return RoomJoinResult.alreadyMember;
      }
      final bannedSnapshot = await transaction.get(bannedReference);
      if (bannedSnapshot.exists) {
        return RoomJoinResult.banned;
      }
      final globalBlockSnapshot = await transaction.get(
        _firestore
            .collection('users')
            .doc(ownerId)
            .collection('blockedUsers')
            .doc(user.id),
      );
      if (_isBlockActive(globalBlockSnapshot)) {
        return RoomJoinResult.blockedByOwner;
      }
      // الحظر متبادل: من حظر المالك لا يحق له دق بابه.
      final reverseBlockSnapshot = await transaction.get(
        _firestore
            .collection('users')
            .doc(user.id)
            .collection('blockedUsers')
            .doc(ownerId),
      );
      if (_isBlockActive(reverseBlockSnapshot)) {
        return RoomJoinResult.blockedByOwner;
      }
      final ownerProfile = await transaction.get(
        _firestore.collection('users').doc(ownerId),
      );
      if (ownerProfile.data()?['roomJoinPrivacy'] ==
              PlayerPrivacy.friendsOnly.name &&
          user.id != ownerId) {
        final friendship = await transaction.get(
          _firestore
              .collection('users')
              .doc(ownerId)
              .collection('friends')
              .doc(user.id),
        );
        if (!friendship.exists) {
          return RoomJoinResult.ownerFriendsOnly;
        }
      }
      final memberCount = (roomData['memberCount'] as num?)?.toInt() ?? 0;
      if (memberCount >= maxRoomMembers) {
        return RoomJoinResult.roomFull;
      }
      if (_privacyFrom(roomData['privacy'] as String?) != RoomPrivacy.private) {
        final moderationStateSnapshot = await transaction.get(
          roomReference.collection('moderationStates').doc(user.id),
        );
        final rawModerationState = moderationStateSnapshot.data();
        final moderationState = rawModerationState?['ownerId'] == ownerId
            ? rawModerationState
            : null;
        final voiceMuted =
            (roomData['muteAllMembers'] as bool? ?? false) ||
            (moderationState?['isVoiceMutedByOwner'] as bool? ?? false);
        final textBlocked =
            (roomData['blockAllText'] as bool? ?? false) ||
            (moderationState?['isTextBlocked'] as bool? ?? false);
        // **قائمة المتفرجين المفروضين تُقرأ من وثيقة حالة الإشراف في v7،**
        // مع سقوط إلى حقل الغرفة القديم حتى تُهاجَر الغرف القائمة قبل v7.
        final moderationDocSnapshot = await transaction.get(
          _moderationStateReference(roomId),
        );
        final forcedSpectator = _isForcedSpectator(
          moderationDocSnapshot.exists
              ? moderationDocSnapshot.data()!
              : roomData,
          user.id,
        );
        transaction.set(
          memberReference,
          _memberData(
            RoomMember(
              userId: user.id,
              displayName: user.displayName,
              handle: user.handle,
              role: RoomMemberRole.member,
              joinedAt: DateTime.now().toUtc(),
              isVoiceMutedByOwner: voiceMuted,
              isTextBlocked: textBlocked,
              isGameListener: forcedSpectator,
              isGameListenerForcedByOwner: forcedSpectator,
            ),
          ),
        );
        transaction.update(roomReference, {
          'memberCount': FieldValue.increment(1),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        // **وهذا هو المسار الذي كان يُسقط الحدث:** الانضمام إلى غرفة عامة
        // مباشرةً — وهو أكثر طرق الدخول شيوعاً — كان يزيد العدّاد ويكتب
        // العضوية ولا يقول للسجل شيئاً. فيبدو السجل كأن أحداً لم يدخل قط،
        // بينما تبويبة «الأعضاء» تظهرهم. والحدث يُكتب في المعاملة نفسها،
        // فلا تبقى عضوية بلا أثر أو أثر بلا عضوية.
        _appendLogInTransaction(
          transaction: transaction,
          roomSnapshot: roomSnapshot,
          roomReference: roomReference,
          type: RoomLogEventType.memberJoined,
          actorId: user.id,
          targetId: '',
          actorName: user.displayName,
          targetName: '',
          details: {'name': user.displayName},
        );
        return RoomJoinResult.joined;
      }
      transaction.set(requestReference, {
        'requesterName': user.displayName,
        'requesterHandle': user.handle,
        'requestedAt': FieldValue.serverTimestamp(),
        'status': 'pending',
      }, SetOptions(merge: true));
      // حدث دقّ على **وثيقة حالة الإشراف** يحمل **اسم** الداقّ: كل الحاضرين
      // يقرؤونها عبر دمج `watchRoom`، بخلاف مجموعة الطلبات التي يقرؤها
      // المالك وحده. الإعلان يُركَّب بلغة السامع في [ActiveRoomController].
      // وفي v7 لم يعد يُكتب على وثيقة الغرفة المكشوفة لكل مستخدم سجّل دخوله.
      final knockEventId =
          'knock-${user.id}-${DateTime.now().toUtc().microsecondsSinceEpoch}';
      transaction.set(_moderationStateReference(roomId), {
        'lastModerationEvent': RoomModerationEvent(
          id: knockEventId,
          type: RoomModerationEventType.joinRequestKnocked,
          memberId: user.id,
          memberDisplayName: user.displayName,
          details: {'name': user.displayName},
        ).toData(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return RoomJoinResult.knockSubmitted;
    });
  }

  Future<bool> _tryOpenDoorViaWorker({
    required String roomId,
    required String userId,
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return false;
      var token = await user.getIdToken(false);
      if (token == null || token.isEmpty) {
        token = await user.getIdToken(true);
      }
      if (token == null || token.isEmpty) return false;
      final response = await http
          .post(
            Uri.parse(
              'https://gameplanet-agora-token.oussamma6767.workers.dev/v1/rooms/open-door',
            ),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'roomId': roomId, 'userId': userId}),
          )
          .timeout(const Duration(seconds: 8));
      if (response.statusCode == 409) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> &&
            decoded['error'] == 'room_full') {
          throw StateError('الغرفة ممتلئة (الحد الأقصى 10 أعضاء).');
        }
      }
      return response.statusCode >= 200 && response.statusCode < 300;
    } on StateError {
      rethrow;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> approveJoinRequest({
    required String roomId,
    required String userId,
  }) async {
    final openedViaWorker = await _tryOpenDoorViaWorker(
      roomId: roomId,
      userId: userId,
    );
    if (openedViaWorker) {
      return;
    }
    final roomReference = _rooms.doc(roomId);
    final requestReference = roomReference
        .collection('joinRequests')
        .doc(userId);
    final memberReference = roomReference.collection('members').doc(userId);
    await _firestore.runTransaction((transaction) async {
      final roomSnapshot = await transaction.get(roomReference);
      final requestSnapshot = await transaction.get(requestReference);
      final memberSnapshot = await transaction.get(memberReference);
      if (!roomSnapshot.exists) {
        return;
      }
      if (!requestSnapshot.exists ||
          requestSnapshot.data()?['status'] !=
              RoomJoinRequestStatus.pending.name) {
        return;
      }
      final roomDataForAccess = roomSnapshot.data()!;
      final requestedAt = (requestSnapshot.data()?['requestedAt'] as Timestamp?)
          ?.toDate();
      if (roomDataForAccess['privacy'] != 'private' ||
          roomDataForAccess['accessMode'] == 'password' ||
          requestedAt == null ||
          DateTime.now().toUtc().difference(requestedAt).inSeconds >= 120) {
        throw StateError('انتهت صلاحية طلب الاستئذان.');
      }
      final bannedSnapshot = await transaction.get(
        roomReference.collection('bannedMembers').doc(userId),
      );
      if (bannedSnapshot.exists) {
        transaction.update(requestReference, {
          'status': RoomJoinRequestStatus.rejected.name,
          'respondedAt': FieldValue.serverTimestamp(),
        });
        return;
      }
      final globalBlockSnapshot = await transaction.get(
        _firestore
            .collection('users')
            .doc(roomSnapshot.data()?['ownerId'] as String? ?? '')
            .collection('blockedUsers')
            .doc(userId),
      );
      if (_isBlockActive(globalBlockSnapshot)) {
        transaction.update(requestReference, {
          'status': RoomJoinRequestStatus.rejected.name,
          'respondedAt': FieldValue.serverTimestamp(),
        });
        return;
      }
      // الحظر متبادل: لا يُقبل طلب من عضو قام هو نفسه بحظر المالك.
      final reverseBlockSnapshot = await transaction.get(
        _firestore
            .collection('users')
            .doc(userId)
            .collection('blockedUsers')
            .doc(roomSnapshot.data()?['ownerId'] as String? ?? ''),
      );
      if (_isBlockActive(reverseBlockSnapshot)) {
        transaction.update(requestReference, {
          'status': RoomJoinRequestStatus.rejected.name,
          'respondedAt': FieldValue.serverTimestamp(),
        });
        return;
      }
      if (!memberSnapshot.exists) {
        final memberCount =
            (roomDataForAccess['memberCount'] as num?)?.toInt() ?? 0;
        if (memberCount >= maxRoomMembers) {
          throw StateError('الغرفة ممتلئة (الحد الأقصى 10 أعضاء).');
        }
        final data = requestSnapshot.data()!;
        final rawName = (data['requesterName'] as String?)?.trim();
        final displayName = (rawName != null && rawName.isNotEmpty)
            ? rawName
            : 'مستخدم';
        final moderationStateSnapshot = await transaction.get(
          roomReference.collection('moderationStates').doc(userId),
        );
        final rawModerationState = moderationStateSnapshot.data();
        final moderationState =
            rawModerationState?['ownerId'] == roomSnapshot.data()?['ownerId']
            ? rawModerationState
            : null;
        final roomData = roomSnapshot.data()!;
        // **قائمة المتفرجين المفروضين من وثيقة الحالة في v7** — مع سقوط
        // على حقل الغرفة القديم للغرف التي سبقت الترحيل.
        final moderationDocSnapshot = await transaction.get(
          _moderationStateReference(roomId),
        );
        final forcedSpectator = _isForcedSpectator(
          moderationDocSnapshot.exists
              ? moderationDocSnapshot.data()!
              : roomData,
          userId,
        );
        transaction.set(
          memberReference,
          _memberData(
            RoomMember(
              userId: userId,
              displayName: displayName,
              handle: data['requesterHandle'] as String? ?? '',
              role: RoomMemberRole.member,
              joinedAt: DateTime.now().toUtc(),
              isVoiceMutedByOwner:
                  (roomData['muteAllMembers'] as bool? ?? false) ||
                  (moderationState?['isVoiceMutedByOwner'] as bool? ?? false),
              isTextBlocked:
                  (roomData['blockAllText'] as bool? ?? false) ||
                  (moderationState?['isTextBlocked'] as bool? ?? false),
              isGameListener: forcedSpectator,
              isGameListenerForcedByOwner: forcedSpectator,
            ),
          ),
        );
        transaction.update(roomReference, {
          'memberCount': FieldValue.increment(1),
          'updatedAt': FieldValue.serverTimestamp(),
        });
        // **الفاعل هنا هو المالك لا المنضمّ:** هذا المسار هو «قبول الطلب»،
        // والفعل اختاره المالك. والحدث كان غائباً تماماً من هذا الفرع، فسجل
        // الغرفة كان يُظهر الدقّ ولا يُظهر فتح الباب — فيبدو الطلب معلّقاً
        // أبداً لمن يقرأ السجل، مع أن العضو داخل الغرفة فعلاً.
        _appendLogInTransaction(
          transaction: transaction,
          roomSnapshot: roomSnapshot,
          roomReference: roomReference,
          type: RoomLogEventType.memberJoined,
          actorId: roomSnapshot.data()?['ownerId'] as String? ?? '',
          targetId: userId,
          targetName: displayName,
          details: {'name': displayName, 'approved': 'true'},
        );
      }
      transaction.update(requestReference, {
        'status': RoomJoinRequestStatus.accepted.name,
        'respondedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  @override
  Future<void> rejectJoinRequest({
    required String roomId,
    required String userId,
  }) => _firestore.runTransaction((transaction) async {
    final reference = _rooms.doc(roomId).collection('joinRequests').doc(userId);
    final snapshot = await transaction.get(reference);
    if (!snapshot.exists ||
        snapshot.data()?['status'] != RoomJoinRequestStatus.pending.name) {
      return;
    }
    transaction.update(reference, {
      'status': RoomJoinRequestStatus.rejected.name,
      'respondedAt': FieldValue.serverTimestamp(),
    });
  });

  @override
  Future<void> withdrawJoinRequest({
    required String roomId,
    required String userId,
  }) async {
    final roomReference = _rooms.doc(roomId);
    final reference = roomReference.collection('joinRequests').doc(userId);

    await _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      // **الشرط `pending` لا الاختفاء.** إن كان الطلب مقبولاً فقد دخل صاحبه
      // الغرفة فعلاً، وسحبه بعد ذلك يُنتج تناقضاً: وثيقة تقول «منسحب» وعضوية
      // قائمة. وإن كان مرفوضاً فالحكم صدر ولا معنى لنقضه. فالسحب حقّ في
      // الفترة الوحيدة التي لا حكم فيها: الانتظار.
      if (!snapshot.exists ||
          snapshot.data()?['status'] != RoomJoinRequestStatus.pending.name) {
        return;
      }

      transaction.update(reference, {
        'status': RoomJoinRequestStatus.cancelled.name,
        'respondedAt': FieldValue.serverTimestamp(),
      });

      // **والحدث يُكتب في المعاملة نفسها.** لو كُتب بعدها لاحتمل الفشل الجزئي:
      // يُسحب الطلب ويبقى الزر في شاشة المالك حتى تنتهي المهلة — وهو العطل
      // نفسه الذي جاء هذا الإصلاح ليمنعه.
      //
      // و`JoinRequestWithdrawn` لا `Rejected`: الصياغة عند السامع تفرّق بين
      // «رُفض» و«مضى»، وهذا فرق يهمّ المالك.
      // وفي v7 يُكتب على وثيقة حالة الإشراف لا وثيقة الغرفة المكشوفة.
      final withdrawEventId =
          'withdraw-$userId-${DateTime.now().toUtc().microsecondsSinceEpoch}';
      transaction.set(_moderationStateReference(roomId), {
        'lastModerationEvent': RoomModerationEvent(
          id: withdrawEventId,
          type: RoomModerationEventType.joinRequestWithdrawn,
          memberId: userId,
          memberDisplayName: '',
          details: {'name': ''},
        ).toData(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }

  @override
  Future<void> leave({required String roomId, required String userId}) async {
    final roomReference = _rooms.doc(roomId);
    final roomDoc = await roomReference.get();
    if (!roomDoc.exists) return;
    final ownerId = roomDoc.data()?['ownerId'] as String? ?? '';

    final membersSnapshot = await roomReference.collection('members').get();
    final otherHumans =
        membersSnapshot.docs
            .where((doc) => doc.id != userId && doc.data()['isBot'] != true)
            .toList()
          ..sort((a, b) {
            final aJoined =
                (a.data()['joinedAt'] as Timestamp?)?.toDate() ??
                DateTime.fromMillisecondsSinceEpoch(0);
            final bJoined =
                (b.data()['joinedAt'] as Timestamp?)?.toDate() ??
                DateTime.fromMillisecondsSinceEpoch(0);
            return aJoined.compareTo(bJoined);
          });

    if (otherHumans.isEmpty) {
      await deleteRoom(roomId: roomId);
      return;
    }

    if (ownerId == userId) {
      final successorId = otherHumans.first.id;
      await transferOwnership(roomId: roomId, newOwnerId: successorId);
    }

    final memberReference = roomReference.collection('members').doc(userId);
    int remainingCount = 0;
    await _firestore.runTransaction((transaction) async {
      final roomSnapshot = await transaction.get(roomReference);
      final memberSnapshot = await transaction.get(memberReference);
      if (!roomSnapshot.exists || !memberSnapshot.exists) {
        return;
      }
      final currentCount = roomSnapshot.data()?['memberCount'] as int? ?? 0;
      remainingCount = currentCount - 1;
      // **وحقول الإشراف المسندة للمغادر تُمسح معه.**
      // `gameManagerId` و`phoneAudioSharerId` و`phoneAudioRequest` مراجع إلى
      // معرّف عضو. وبقاؤها بعد مغادرته تترك الغرفة في حالة كاذبة: مدير
      // مباريات غائب لا يستطيع أحد إدارتها بدله، ومشاركة صوت «جارية» بلا
      // مشارك تمنع كل طلب جديد (`anotherSharerActive`).
      final roomData = roomSnapshot.data() ?? const <String, dynamic>{};
      final clearedFields = <String, dynamic>{
        if (roomData['gameManagerId'] == userId)
          'gameManagerId': FieldValue.delete(),
        if (roomData['phoneAudioSharerId'] == userId)
          'phoneAudioSharerId': FieldValue.delete(),
        if ((roomData['phoneAudioRequest'] as Map?)?['userId'] == userId)
          'phoneAudioRequest': FieldValue.delete(),
      };
      transaction.delete(memberReference);
      if (currentCount <= 1) {
        transaction.update(roomReference, {
          'memberCount': 0,
          'updatedAt': FieldValue.serverTimestamp(),
          ...clearedFields,
        });
      } else {
        transaction.update(roomReference, {
          'memberCount': FieldValue.increment(-1),
          'updatedAt': FieldValue.serverTimestamp(),
          ...clearedFields,
        });
      }
      // **حدث المغادرة يُكتب في المعاملة نفسها التي تحذف العضوية.** ولو كُتب
      // بعدها لاحتمل الفشلُ الجزئي: تختفي وثيقة العضو بلا أثر في السجل، فيبدو
      // أن لا أحد غادر — وهو أسوأ من غياب الخبر، لأنه يجعل من يتصفّح السجل
      // يشكّ في كل سطر فيه.
      //
      // والفاعل هو المغادر نفسه: هو من اختار، ولا عقوبة هنا. والاسم من وثيقة
      // العضو المقروءة أعلاه (ما زالت موجودة عند القراءة).
      _appendLogInTransaction(
        transaction: transaction,
        roomSnapshot: roomSnapshot,
        roomReference: roomReference,
        type: RoomLogEventType.memberLeft,
        actorId: userId,
        targetId: '',
        // **الاسم يُقرأ من وثيقة العضو قبل حذفها في هذه المعاملة نفسها.**
        // بدونه يُكتب الفاعل بلا اسم (لأنه ليس المالك)، ثم تُحذف الوثيقة
        // فلا يبقى مصدر للاسم: السجل يقول «غادر أحدهم الغرفة» دائماً،
        // وحدث انضمامه السابق يتحول إلى «انضم أحدهم» فور مغادرته.
        actorName: memberSnapshot.data()?['displayName'] as String? ?? '',
        targetName: memberSnapshot.data()?['displayName'] as String? ?? '',
      );
    });

    if (remainingCount <= 0) {
      final remainingCheck = await roomReference
          .collection('members')
          .limit(1)
          .get();
      if (remainingCheck.docs.isEmpty) {
        try {
          await deleteRoom(roomId: roomId);
        } catch (_) {}
      }
    }
  }

  @override
  Future<void> leaveIfNotDeleted({
    required String roomId,
    required String userId,
  }) async {
    // 1. نحاول الخروج بالمسار المحلي حتى تُنظَّف العضوية والعدّاد.
    try {
      await leave(roomId: roomId, userId: userId);
    } catch (_) {
      // لا نُوقف المسار: قد يكون فشل الخروج سبب بقاء الغرفة.
    }
    // 2. نتحقق: هل بقيت وثيقة الغرفة موجودة؟
    try {
      final snapshot = await _rooms.doc(roomId).get();
      if (!snapshot.exists) return;
    } catch (_) {
      // تعذّر التحقق (شبكة/صلاحيات). نتابع إلى تنظيف الخادم كإجراء احتياطي.
    }
    // 3. نطلب من الخادم تنظيف الغرفة المهجورة نهائيًا.
    try {
      await _presenceClient.cleanupAbandonedRoom(roomId: roomId);
    } catch (_) {
      // فشل التنظيف: المتصفّح الدوري على الخادم سيُزيل الغرفة الفارغة لاحقًا.
    }
  }

  @override
  Future<void> deleteRoom({required String roomId}) async {
    final roomReference = _rooms.doc(roomId);
    // يجب إبقاء عضوية المالك حتى تنتهي قراءات وحذف رسائل الغرفة
    // وطلبات الانضمام والحالة؛ قواعد هذه المجموعات تعتمد على isRoomMember.
    // تُحذف العضوية أخيرًا، ثم تُحذف الغرفة في الدفعة النهائية.
    const subcollections = [
      'messages',
      'joinRequests',
      'bannedMembers',
      'moderationStates',
      'goalballMatch',
      // **سجل الغرفة يُحذف معها.** وهذا ليس تنظيفاً اختيارياً: السجل يحمل من
      // طُرد ومن حُظر وأسماءهم، فبقاؤه بعد حذف الغرفة يعني أن آثار عقوبات
      // غرفة ميتة تبقى مقروءة بلا سياق — ومعرّف الغرفة وحدها يكفي لقراءتها.
      'roomLog',
      // **وثيقة حالة الإشراف في v7** (`state/moderation`): تحمل من طُرد ومن
      // فُرض عليه التفرّج — تُحذف مع الغرفة كسجلّها.
      'state',
      'moveOffers',
      'members',
    ];
    var failedSubcollections = 0;
    for (final collectionName in subcollections) {
      try {
        await _deleteCollectionInPages(
          roomReference.collection(collectionName),
        );
      } catch (error) {
        // لا نبتلع الفشل بصمت: نُسجّله ونعده، وسنقرر لاحقًا إن كان يعني
        // بقاء بقايا في المجموعة الفرعية أم لا.
        failedSubcollections += 1;
        assert(() {
          // ignore: avoid_print
          print(
            '[deleteRoom] فشل حذف المجموعة الفرعية $collectionName '
            'للغرفة $roomId: $error',
          );
          return true;
        }());
      }
    }

    // نحذف وثيقة الغرفة، ثم نتحقق فعليًا أنها اختفت. الحذف قد «ينجح» ظاهريًا
    // بينما تبقى الوثيقة موجودة، فتصبح غرفة شبح تظهر للناس ولا تُحذف. لذلك
    // نتحقق من النتيجة الحقيقية ونعيد المحاولة، وإن فشل كل شيء نُبلّغ بخطأ.
    Object? lastError;
    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        await roomReference.delete();
      } catch (error) {
        lastError = error;
      }
      try {
        final verification = await roomReference.get();
        if (!verification.exists) {
          return;
        }
      } catch (error) {
        lastError = error;
      }
      // ننتظر قليلًا قبل إعادة المحاولة حتى لا نتنافس مع كتابة جارية.
      await Future<void>.delayed(Duration(milliseconds: 250 * (attempt + 1)));
    }

    // وصلنا هنا: الوثيقة ما زالت موجودة بعد ثلاث محاولات. هذا خطأ حقيقي
    // يجب أن يعرفه المستدعي بدل أن نُوهِمه بالنجاح.
    throw StateError(
      'تعذر حذف الغرفة $roomId نهائيًا'
      '${failedSubcollections > 0 ? ' (فشلت $failedSubcollections مجموعات فرعية)' : ''}'
      '${lastError != null ? ': $lastError' : '.'}',
    );
  }

  Future<void> _deleteCollectionInPages(
    CollectionReference<Map<String, dynamic>> collection,
  ) async {
    while (true) {
      final snapshot = await collection.limit(400).get();
      if (snapshot.docs.isEmpty) return;
      final batch = _firestore.batch();
      for (final document in snapshot.docs) {
        batch.delete(document.reference);
      }
      await batch.commit();
      if (snapshot.docs.length < 400) return;
    }
  }

  @override
  Future<void> transferOwnership({
    required String roomId,
    required String newOwnerId,
  }) async {
    final roomReference = _rooms.doc(roomId);
    final newOwnerReference = roomReference
        .collection('members')
        .doc(newOwnerId);
    await _firestore.runTransaction((transaction) async {
      final roomSnapshot = await transaction.get(roomReference);
      final newOwnerSnapshot = await transaction.get(newOwnerReference);
      if (!roomSnapshot.exists ||
          !newOwnerSnapshot.exists ||
          newOwnerSnapshot.data()?['isBot'] == true) {
        throw StateError('لا يمكن نقل ملكية الغرفة إلى بوت.');
      }
      final oldOwnerId = roomSnapshot.data()!['ownerId'] as String;
      final oldOwnerDisplayName =
          roomSnapshot.data()?['ownerDisplayName'] as String? ?? '';
      final currentRoomName = roomSnapshot.data()?['name'] as String? ?? '';
      final newOwnerDisplayName =
          newOwnerSnapshot.data()?['displayName'] as String? ?? 'مستخدم';
      final isPrivate =
          roomSnapshot.data()?['privacy'] == 'private' ||
          roomSnapshot.data()?['isPrivate'] == true;
      final shouldUpdateName =
          isPrivate ||
          currentRoomName.isEmpty ||
          currentRoomName == oldOwnerDisplayName ||
          currentRoomName == 'غرفة $oldOwnerDisplayName';
      final newRoomName = currentRoomName.startsWith('غرفة ') || isPrivate
          ? 'غرفة $newOwnerDisplayName'
          : newOwnerDisplayName;
      // نقرأ الأعضاء خارج المعاملة (Firestore لا يسمح transaction.get لمجموعة)
      final membersSnapshot = await roomReference.collection('members').get();
      final moderationStatesSnapshot = await roomReference
          .collection('moderationStates')
          .get();
      if (membersSnapshot.docs.length + moderationStatesSnapshot.docs.length >
          490) {
        throw StateError('تجاوز عدد العمليات الحد المسموح به في المعاملة.');
      }
      // نحذف حالات الإشراف مباشرة. لا حاجة لـ`transaction.get` قبل الكتابة:
      // Firestore لا يطلبه، وكل نداء إضافي هنا يساوي رحلة شبكة كاملة تُبطئ
      // «تعيينه مالكاً» بلا داعٍ (كانت O(n) قراءات متسلسلة داخل المعاملة).
      for (final moderationState in moderationStatesSnapshot.docs) {
        transaction.delete(moderationState.reference);
      }
      for (final member in membersSnapshot.docs) {
        transaction.update(member.reference, {
          if (member.id == oldOwnerId) 'role': RoomMemberRole.member.name,
          if (member.id == newOwnerId) 'role': RoomMemberRole.owner.name,
          'isVoiceMutedByOwner': false,
          'isTextBlocked': false,
          'isGameListener': false,
          'isGameListenerForcedByOwner': false,
        });
      }
      transaction.update(roomReference, {
        if (shouldUpdateName) 'name': newRoomName,
        'ownerId': newOwnerId,
        'ownerDisplayName': newOwnerDisplayName,
        'muteAllMembers': false,
        'blockAllText': false,
        // **وحقول الإشراف القديمة تُصفَّر مع المالك القديم.**
        // مدير المباريات ومشارك صوت الهاتف اختارهما المالك السابق، وطلبهما
        // قيدٌ فرضه هو. وبقاؤها بعد انتقال الملكية يجعل المالك الجديد يجد
        // الغرفة مشغولة بمدير لم يعيّنه ومشارك صوت لم يأذن له — ويُرفض كل
        // طلب مشاركة جديد بـ`anotherSharerActive` بلا سبب ظاهر.
        'gameManagerId': FieldValue.delete(),
        'phoneAudioSharerId': FieldValue.delete(),
        'phoneAudioRequest': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      // مالك جديد يعني قرارات إشراف جديدة: نُفرغ قائمة المتفرجين المفروضين
      // حتى لا تبقى قيود المالك السابق سارية على الأعضاء — **على وثيقة حالة
      // الإشراف** في v7، ومعها إعلان النقل الذي يسمعه الحاضرون.
      transaction.set(_moderationStateReference(roomId), {
        'forcedSpectatorIds': <String>[],
        'lastModerationEvent': _newModerationEvent(
          type: RoomModerationEventType.ownershipTransferred,
          memberId: newOwnerId,
          memberDisplayName: newOwnerDisplayName,
        ).toData(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      // **الفاعل هو المالك القديم لا الجديد.** الملكية انتقلت لأنه غادر أو
      // سلّمها، والحدث يخصّ فعلَ الانتقال؛ ونسبته إلى المالك الجديد كانت
      // ستقول «سلّم فلان الملكية لنفسه» — وهو ما لم يحدث.
      _appendLogInTransaction(
        transaction: transaction,
        roomSnapshot: roomSnapshot,
        roomReference: roomReference,
        type: RoomLogEventType.ownershipTransferred,
        actorId: oldOwnerId,
        targetId: newOwnerId,
        targetName: newOwnerDisplayName,
      );
    });
  }

  @override
  Future<void> kickMember({
    required String roomId,
    required String memberId,
  }) async {
    final roomReference = _rooms.doc(roomId);
    final memberReference = roomReference.collection('members').doc(memberId);
    await _firestore.runTransaction((transaction) async {
      final roomSnapshot = await transaction.get(roomReference);
      final memberSnapshot = await transaction.get(memberReference);
      if (!memberSnapshot.exists) {
        return;
      }
      final memberData = memberSnapshot.data()!;
      final memberDisplayName =
          memberData['displayName'] as String? ?? 'مستخدم';
      transaction.delete(memberReference);
      // **حالة الإشراف تبقى بعد الطرد عامدًا (إصلاح v7).** كانت تُحذف هنا،
      // فمن كتمه المالك ثم طرده يعود بعد دقيقة بصوتٍ حر — أي أن الطرد كان
      // يرفع العقوبة لا يحفظها. والوثيقة محكومة بمالكها (`ownerId` = المالك
      // الحالي)، فلا تسري إن تبدّل المالك، ولا تؤثر في غير العودة للغرفة.
      transaction.update(roomReference, {
        'memberCount': FieldValue.increment(-1),
        // **وحقول الإشراف المسندة للمطرود تُمسح معه.**
        // المطرود لا يعود، فبقاء معرّفه مديراً للمباراة أو مشاركاً لصوت
        // الهاتف يُقفل الغرفة على غائب: لا يستطيع أحد إدارة المباراة، وكل
        // طلب مشاركة صوت يُرفض بـ`anotherSharerActive`.
        if (roomSnapshot.data()?['gameManagerId'] == memberId)
          'gameManagerId': FieldValue.delete(),
        if (roomSnapshot.data()?['phoneAudioSharerId'] == memberId)
          'phoneAudioSharerId': FieldValue.delete(),
        if ((roomSnapshot.data()?['phoneAudioRequest'] as Map?)?['userId'] ==
            memberId)
          'phoneAudioRequest': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      // الإعلان على وثيقة حالة الإشراف في v7 — يقرؤها الأعضاء فقط.
      transaction.set(_moderationStateReference(roomId), {
        'lastModerationEvent': _newModerationEvent(
          type: RoomModerationEventType.memberKicked,
          memberId: memberId,
          memberDisplayName: memberDisplayName,
        ).toData(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      if (roomSnapshot.exists) {
        _appendLogInTransaction(
          transaction: transaction,
          roomSnapshot: roomSnapshot,
          roomReference: roomReference,
          type: RoomLogEventType.memberKicked,
          actorId: roomSnapshot.data()?['ownerId'] as String? ?? '',
          targetId: memberId,
          targetName: memberDisplayName,
        );
      }
    });
    unawaited(_enforceVoicePolicy(roomId, memberId));
  }

  /// **يُسجّل الحدث داخل نفس المعاملة الإشرافية** — وهذا جوهر التصميم.
  ///
  /// **لو سجّلناه بعد المعاملة** لظهر عطلان: (١) الفشل الجزئي — يُطرد العضو
  /// ولا يُسجَّل الحدث، فيصير السجل شاهداً ناقصاً ويُشكَّك في كل سطر منه؛
  /// (٢) السباق — قارئ يفتح السجل بين الكتابتين يرى الطرد بلا أثر. والمعاملة
  /// الواحدة تجعل الأثر **تابعاً** للفعل لا وعداً به.
  ///
  /// **والرقم التسلسلي يُقرأ من وثيقة الغرفة (`roomLogSeq`)** لا من مجموعة
  /// السجل: قراءة أعلى رقم في المجموعة تُنتج تعادلاً بين حدثين متزامنين
  /// (كلاهما قرأ ٤٠ قبل أن يكتب أحدهما ٤١) فيختلّ الترتيب. والزيادة الذرّية
  /// على وثيقة الغرفة تحسم السباق لأن Firestore يعيد المحاولة عند التعارض.
  ///
  /// **و`roomLogSeq` لا يقترب من `lastModerationEvent`:** ذاك يقرؤه كل عضو
  /// ويُعلَن صوتياً، فتغييره هنا كان سيبثّ إعلاناً كاذباً. الحقلان منفصلان.
  void _appendLogInTransaction({
    required Transaction transaction,
    required DocumentSnapshot<Map<String, dynamic>> roomSnapshot,
    required DocumentReference<Map<String, dynamic>> roomReference,
    required RoomLogEventType type,
    required String actorId,
    required String targetId,
    String actorName = '',
    String targetName = '',
    Map<String, String> details = const {},
  }) {
    final data = roomSnapshot.data() ?? const <String, dynamic>{};
    final seq = ((data['roomLogSeq'] as num?)?.toInt() ?? 0) + 1;
    final event = RoomLogEvent(
      seq: seq,
      type: type,
      actorId: actorId,
      // **الاسم المحمول من المستدعي يتقدّم على البحث في وثيقة الغرفة.**
      // `_displayNameOf` لا تعرف إلا المالك؛ فكل انضمام أو مغادرة لعضو عادي
      // كان يُكتب باسم فاعل فارغ. وبعد حذف وثيقة العضو في المعاملة نفسها
      // يصير الاسم غير قابل للاسترجاع أبداً، فيظهر «غادر أحدهم الغرفة»
      // و«انضم أحدهم إلى الغرفة» — ولا يُصلَح بعدها.
      actorName: actorName.isNotEmpty
          ? actorName
          : _displayNameOf(data, actorId),
      targetId: targetId,
      // الاسم المحمول من المستدعي (وثيقة العضو) — **احتياطي فقط**: العرض يحلّ
      // الاسم من قائمة الأعضاء الحالية أولاً، فلا يظهر اسم قديم لعضو غيّره.
      targetName: targetName,
      occurredAt: DateTime.now().toUtc(),
      details: details,
    );
    transaction.set(roomReference.collection('roomLog').doc(), event.toData());
    transaction.update(roomReference, {'roomLogSeq': seq});
  }

  /// اسم العضو من وثيقة الغرفة — **لا من وثيقة العضو**.
  ///
  /// ولماذا: المعاملة قد تكون حذفت وثيقة العضو بالفعل (الطرد يحذفها ثم يسجّل)،
  /// ولا يجوز في Firestore قراءة وثيقة بعد حذفها في المعاملة نفسها. فنأخذ من
  /// وثيقة الغرفة ما تحمله: `ownerDisplayName` للمالك.
  String _displayNameOf(Map<String, dynamic> roomData, String userId) {
    if (userId.isEmpty) return '';
    if (roomData['ownerId'] == userId) {
      return roomData['ownerDisplayName'] as String? ?? '';
    }
    return '';
  }

  @override
  Future<void> banMember({
    required String roomId,
    required String memberId,
  }) async {
    final roomReference = _rooms.doc(roomId);
    final memberReference = roomReference.collection('members').doc(memberId);
    await _firestore.runTransaction((transaction) async {
      // **قراءة وثيقة الغرفة أولاً** لأن رقم التسلسل يأتي منها. وهذا يزيد
      // القراءة الواحدة التي كانت موجودة (العضو) فتصير اثنتين — وهي كلفة
      // مقبولة ثمن أن يكون الحدث داخل الفعل لا وعداً منفصلاً عنه.
      final roomSnapshot = await transaction.get(roomReference);
      final memberSnapshot = await transaction.get(memberReference);
      if (!memberSnapshot.exists) {
        return;
      }
      final memberData = memberSnapshot.data()!;
      final memberDisplayName =
          memberData['displayName'] as String? ?? 'مستخدم';
      transaction.set(roomReference.collection('bannedMembers').doc(memberId), {
        'displayName': memberDisplayName,
        'handle': memberData['handle'] as String? ?? '',
        'bannedAt': FieldValue.serverTimestamp(),
      });
      transaction.delete(memberReference);
      // **حالة الإشراف تبقى بعد الحظر كما بعد الطرد (إصلاح v7):** إن رُفع
      // الحظر يوماً يعود العضو على قيوده التي فرضها المالك، لا حرّاً.
      transaction.update(roomReference, {
        'memberCount': FieldValue.increment(-1),
        // **وحقول الإشراف المسندة للمحظور تُمسح معه** — وهو لن يعود أصلاً،
        // فبقاؤها يُقفل الغرفة على معرّف ممنوع من دخولها.
        if (roomSnapshot.data()?['gameManagerId'] == memberId)
          'gameManagerId': FieldValue.delete(),
        if (roomSnapshot.data()?['phoneAudioSharerId'] == memberId)
          'phoneAudioSharerId': FieldValue.delete(),
        if ((roomSnapshot.data()?['phoneAudioRequest'] as Map?)?['userId'] ==
            memberId)
          'phoneAudioRequest': FieldValue.delete(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      // الإعلان على وثيقة حالة الإشراف في v7 — يقرؤها الأعضاء فقط.
      transaction.set(_moderationStateReference(roomId), {
        'lastModerationEvent': _newModerationEvent(
          type: RoomModerationEventType.memberBanned,
          memberId: memberId,
          memberDisplayName: memberDisplayName,
        ).toData(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      if (roomSnapshot.exists) {
        _appendLogInTransaction(
          transaction: transaction,
          roomSnapshot: roomSnapshot,
          roomReference: roomReference,
          type: RoomLogEventType.memberBanned,
          actorId: roomSnapshot.data()?['ownerId'] as String? ?? '',
          targetId: memberId,
          targetName: memberDisplayName,
        );
      }
    });
    unawaited(_enforceVoicePolicy(roomId, memberId));
  }

  @override
  Future<void> unbanMember({
    required String roomId,
    required String memberId,
  }) async {
    final roomReference = _rooms.doc(roomId);
    final banReference = roomReference
        .collection('bannedMembers')
        .doc(memberId);
    await _firestore.runTransaction((transaction) async {
      final roomSnapshot = await transaction.get(roomReference);
      final banSnapshot = await transaction.get(banReference);
      transaction.delete(banReference);
      if (!roomSnapshot.exists) return;
      // **رفع الحظر يُسجَّل ولو كان الحظر قديماً.** من يفتح السجل ليعرف
      // «هل ما زال محظوراً؟» يحتاج أن يرى الحظر **ورفعه**؛ فسطر «حُظر محمد»
      // بلا سطر «رُفع الحظر عنه» يجعله يظن أنه محظور الآن.
      _appendLogInTransaction(
        transaction: transaction,
        roomSnapshot: roomSnapshot,
        roomReference: roomReference,
        type: RoomLogEventType.memberUnbanned,
        actorId: roomSnapshot.data()?['ownerId'] as String? ?? '',
        targetId: memberId,
        // الاسم من وثيقة الحظر، لأن وثيقة العضو حُذفت لحظة الحظر.
        targetName: banSnapshot.data()?['displayName'] as String? ?? '',
      );
    });
  }

  @override
  Future<void> setMemberListener({
    required String roomId,
    required String memberId,
    required bool enabled,
  }) async {
    final roomReference = _rooms.doc(roomId);
    final memberReference = roomReference.collection('members').doc(memberId);
    await _firestore.runTransaction((transaction) async {
      final memberSnapshot = await transaction.get(memberReference);
      if (!memberSnapshot.exists) {
        return;
      }
      final currentRole = memberSnapshot.data()?['role'] as String?;
      transaction.update(memberReference, {
        'isGameListener': enabled,
        'isGameListenerForcedByOwner': enabled,
        if (!enabled && currentRole == RoomMemberRole.listener.name)
          'role': RoomMemberRole.member.name,
      });
      // نحفظ قرار المالك على وثيقة حالة الإشراف (في v7)، لأن وثيقة العضو
      // تُحذف عند مغادرة الغرفة — وبدون ذلك يزول «المتفرج» بمجرد الخروج
      // والعودة. ووثيقة الحالة يقرؤها الأعضاء فقط، خلافاً لوثيقة الغرفة.
      transaction.set(_moderationStateReference(roomId), {
        'forcedSpectatorIds': enabled
            ? FieldValue.arrayUnion([memberId])
            : FieldValue.arrayRemove([memberId]),
        'lastModerationEvent': _newModerationEvent(
          type: enabled
              ? RoomModerationEventType.spectatorEnabled
              : RoomModerationEventType.spectatorDisabled,
          memberId: memberId,
          memberDisplayName:
              memberSnapshot.data()?['displayName'] as String? ?? 'مستخدم',
        ).toData(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    });
  }

  @override
  Future<void> setSelfGameListener({
    required String roomId,
    required String userId,
    required bool enabled,
  }) async {
    final memberReference = _rooms
        .doc(roomId)
        .collection('members')
        .doc(userId);
    await _firestore.runTransaction((transaction) async {
      final memberSnapshot = await transaction.get(memberReference);
      if (!memberSnapshot.exists) {
        throw StateError('أنت لست عضواً في هذه الغرفة.');
      }
      final data = memberSnapshot.data() ?? const <String, dynamic>{};
      final forced =
          data['isGameListenerForcedByOwner'] as bool? ??
          data['role'] == RoomMemberRole.listener.name;
      if (forced && !enabled) {
        throw StateError(
          'لا يمكنك إلغاء وضع المتفرج لأن مالك الغرفة فعّله لك.',
        );
      }
      transaction.update(memberReference, {'isGameListener': enabled});
    });
  }

  @override
  Future<void> setMemberVoiceMuted({
    required String roomId,
    required String memberId,
    required bool muted,
  }) => _setMemberModerationFlag(
    roomId: roomId,
    memberId: memberId,
    field: 'isVoiceMutedByOwner',
    enabled: muted,
    roomPolicyField: 'muteAllMembers',
  );

  @override
  Future<void> setAllMembersVoiceMuted({
    required String roomId,
    required List<String> memberIds,
    required bool muted,
  }) => _setAllMembersModerationFlag(
    roomId: roomId,
    memberIds: memberIds,
    field: 'isVoiceMutedByOwner',
    enabled: muted,
    roomPolicyField: 'muteAllMembers',
  );

  @override
  Future<void> setAllMembersTextBlocked({
    required String roomId,
    required List<String> memberIds,
    required bool blocked,
  }) => _setAllMembersModerationFlag(
    roomId: roomId,
    memberIds: memberIds,
    field: 'isTextBlocked',
    enabled: blocked,
    roomPolicyField: 'blockAllText',
  );

  @override
  Future<void> setMemberTextBlocked({
    required String roomId,
    required String memberId,
    required bool blocked,
  }) => _setMemberModerationFlag(
    roomId: roomId,
    memberId: memberId,
    field: 'isTextBlocked',
    enabled: blocked,
    roomPolicyField: 'blockAllText',
  );

  @override
  Future<void> setMemberVoiceConnectionStatus({
    required String roomId,
    required String memberId,
    required RoomVoiceConnectionStatus status,
  }) => _updateMemberFields(
    roomId: roomId,
    memberId: memberId,
    fields: {'voiceConnectionStatus': status.name},
  );

  Future<void> _setMemberModerationFlag({
    required String roomId,
    required String memberId,
    required String field,
    required bool enabled,
    required String roomPolicyField,
  }) async {
    final roomReference = _rooms.doc(roomId);
    final memberReference = roomReference.collection('members').doc(memberId);
    final stateReference = roomReference
        .collection('moderationStates')
        .doc(memberId);
    await _firestore.runTransaction((transaction) async {
      // 1. ALL READS FIRST
      final roomSnapshot = await transaction.get(roomReference);
      final memberSnapshot = await transaction.get(memberReference);
      final stateSnapshot = await transaction.get(stateReference);
      if (!roomSnapshot.exists || !memberSnapshot.exists) {
        throw StateError('تعذر العثور على العضو في هذه الغرفة.');
      }
      final ownerId = roomSnapshot.data()?['ownerId'] as String? ?? '';
      if (memberId == ownerId) {
        throw StateError('لا يمكن تطبيق هذا الإجراء على مالك الغرفة.');
      }

      // 2. ALL WRITES SECOND
      transaction.update(memberReference, {field: enabled});
      if (!enabled) {
        final policyActive =
            roomSnapshot.data()?[roomPolicyField] as bool? ?? false;
        if (policyActive) {
          transaction.update(roomReference, {
            roomPolicyField: false,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      }
      final stateData = stateSnapshot.data() ?? const <String, dynamic>{};
      final voiceMuted = field == 'isVoiceMutedByOwner'
          ? enabled
          : (stateData['isVoiceMutedByOwner'] as bool? ?? false);
      final textBlocked = field == 'isTextBlocked'
          ? enabled
          : (stateData['isTextBlocked'] as bool? ?? false);
      transaction.set(stateReference, {
        'ownerId': ownerId,
        'isVoiceMutedByOwner': voiceMuted,
        'isTextBlocked': textBlocked,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      // **الحدث يُسجَّل هنا لا في المستدعي.** هذه الدالة تخدم الكتم والكتابة
      // معاً (والجميعَ أيضاً)، فلو سجّل كل مستدعٍ حدثه لتكرّر المنطق في ثلاثة
      // مواضع أو نُسي في أحدها. والاسم مأخوذ من وثيقة العضو — وهي موجودة هنا
      // ولم تُحذف في هذه المعاملة.
      _appendLogInTransaction(
        transaction: transaction,
        roomSnapshot: roomSnapshot,
        roomReference: roomReference,
        type: field == 'isVoiceMutedByOwner'
            ? (enabled
                  ? RoomLogEventType.memberVoiceMuted
                  : RoomLogEventType.memberVoiceUnmuted)
            : (enabled
                  ? RoomLogEventType.memberTextBlocked
                  : RoomLogEventType.memberTextUnblocked),
        actorId: ownerId,
        targetId: memberId,
        targetName: memberSnapshot.data()?['displayName'] as String? ?? '',
      );
    });
    if (field == 'isVoiceMutedByOwner' && enabled) {
      unawaited(_enforceVoicePolicy(roomId, memberId));
    }
  }

  Future<void> _setAllMembersModerationFlag({
    required String roomId,
    required List<String> memberIds,
    required String field,
    required bool enabled,
    required String roomPolicyField,
  }) async {
    final roomReference = _rooms.doc(roomId);
    final uniqueMemberIds = memberIds.toSet().toList();
    // Validate room exists once.
    final initialSnapshot = await roomReference.get();
    if (!initialSnapshot.exists) {
      throw StateError('هذه الغرفة لم تعد متاحة.');
    }
    final ownerId = initialSnapshot.data()?['ownerId'] as String? ?? '';
    uniqueMemberIds.remove(ownerId);
    // Chunk to avoid 500-ops transaction limit.
    const chunkSize = 50;
    // First, update room policy atomically.
    await _firestore.runTransaction((transaction) async {
      final roomSnapshot = await transaction.get(roomReference);
      if (!roomSnapshot.exists) {
        throw StateError('هذه الغرفة لم تعد متاحة.');
      }
      transaction.update(roomReference, {
        roomPolicyField: enabled,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
    for (var start = 0; start < uniqueMemberIds.length; start += chunkSize) {
      final end = (start + chunkSize).clamp(0, uniqueMemberIds.length);
      final chunk = uniqueMemberIds.sublist(start, end);
      await _firestore.runTransaction((transaction) async {
        final roomSnapshot = await transaction.get(roomReference);
        if (!roomSnapshot.exists) return;
        final currentOwnerId = roomSnapshot.data()?['ownerId'] as String? ?? '';

        // 1. ALL READS FIRST:
        final memberSnapshots =
            <String, DocumentSnapshot<Map<String, dynamic>>>{};
        final stateSnapshots =
            <String, DocumentSnapshot<Map<String, dynamic>>>{};
        for (final memberId in chunk) {
          if (memberId == currentOwnerId) continue;
          final memberRef = roomReference.collection('members').doc(memberId);
          final stateRef = roomReference
              .collection('moderationStates')
              .doc(memberId);
          memberSnapshots[memberId] = await transaction.get(memberRef);
          stateSnapshots[memberId] = await transaction.get(stateRef);
        }

        // 2. ALL WRITES SECOND:
        for (final memberId in chunk) {
          if (memberId == currentOwnerId) continue;
          final memberSnap = memberSnapshots[memberId];
          if (memberSnap == null || !memberSnap.exists) continue;
          final memberRef = roomReference.collection('members').doc(memberId);
          final stateRef = roomReference
              .collection('moderationStates')
              .doc(memberId);

          transaction.update(memberRef, {field: enabled});
          final stateData =
              stateSnapshots[memberId]?.data() ?? const <String, dynamic>{};
          final voiceMuted = field == 'isVoiceMutedByOwner'
              ? enabled
              : (stateData['isVoiceMutedByOwner'] as bool? ?? false);
          final textBlocked = field == 'isTextBlocked'
              ? enabled
              : (stateData['isTextBlocked'] as bool? ?? false);
          transaction.set(stateRef, {
            'ownerId': currentOwnerId,
            'isVoiceMutedByOwner': voiceMuted,
            'isTextBlocked': textBlocked,
            'updatedAt': FieldValue.serverTimestamp(),
          });
        }
      });
    }
    if (field == 'isVoiceMutedByOwner' && enabled) {
      for (final memberId in uniqueMemberIds) {
        unawaited(_enforceVoicePolicy(roomId, memberId));
      }
    }
  }

  Future<void> _enforceVoicePolicy(String roomId, String userId) async {
    try {
      final token = await FirebaseAuth.instance.currentUser?.getIdToken();
      if (token == null) return;
      await http
          .post(
            Uri.parse(
              'https://gameplanet-agora-token.oussamma6767.workers.dev/v1/rooms/voice/enforce',
            ),
            headers: {
              'Authorization': 'Bearer $token',
              'Content-Type': 'application/json',
            },
            body: jsonEncode({'roomId': roomId, 'userId': userId}),
          )
          .timeout(const Duration(seconds: 25));
    } catch (_) {
      // Existing credentials still expire in at most two minutes.
    }
  }

  Future<void> _updateMemberFields({
    required String roomId,
    required String memberId,
    required Map<String, dynamic> fields,
  }) async {
    await _rooms.doc(roomId).collection('members').doc(memberId).update(fields);
  }

  @override
  Future<void> updatePrivacy({
    required String roomId,
    required RoomPrivacy privacy,
  }) async {
    // نُسجّل تغيير الخصوصية كحدث إشراف حتى يسمعه **كل من في الغرفة** بلغته،
    // لا أن يكتشفه الأعضاء صدفةً عند محاولة الانضمام لاحقاً.
    final now = DateTime.now().toUtc().microsecondsSinceEpoch;
    final roomReference = _rooms.doc(roomId);
    await _firestore.runTransaction((transaction) async {
      final roomSnapshot = await transaction.get(roomReference);
      if (!roomSnapshot.exists) return;
      transaction.update(roomReference, {
        'privacy': privacy.name,
        'requiresKnock': privacy == RoomPrivacy.private,
        'accessMode': RoomAccessMode.knock.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      // الإعلان على وثيقة حالة الإشراف في v7 — يقرؤها الأعضاء فقط.
      transaction.set(_moderationStateReference(roomId), {
        'lastModerationEvent': RoomModerationEvent(
          id: '$now-privacy-${privacy.name}',
          type: privacy == RoomPrivacy.private
              ? RoomModerationEventType.privacyMadePrivate
              : RoomModerationEventType.privacyMadePublic,
          memberId: '',
          memberDisplayName: '',
        ).toData(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      _appendLogInTransaction(
        transaction: transaction,
        roomSnapshot: roomSnapshot,
        roomReference: roomReference,
        type: privacy == RoomPrivacy.private
            ? RoomLogEventType.privacyMadePrivate
            : RoomLogEventType.privacyMadePublic,
        actorId: roomSnapshot.data()?['ownerId'] as String? ?? '',
        targetId: '',
      );
    });
  }

  @override
  Future<void> updateGameActive({
    required String roomId,
    required bool isGameActive,
  }) {
    return _rooms.doc(roomId).update({
      'isGameActive': isGameActive,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> requestPhoneAudioSharing({
    required String roomId,
    required AppUser user,
  }) {
    return _rooms.doc(roomId).update({
      'phoneAudioRequest': {
        'userId': user.id,
        'displayName': user.displayName.trim().isEmpty
            ? 'مستخدم'
            : user.displayName.trim(),
        'requestedAt': FieldValue.serverTimestamp(),
      },
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> grantPhoneAudioSharing({
    required String roomId,
    required String userId,
  }) {
    return _rooms.doc(roomId).update({
      'phoneAudioSharerId': userId,
      'phoneAudioRequest': FieldValue.delete(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> acceptPhoneAudioSharingRequest({
    required String roomId,
    required String userId,
  }) {
    return _rooms.doc(roomId).update({
      'phoneAudioSharerId': userId,
      'phoneAudioRequest': FieldValue.delete(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> rejectPhoneAudioSharingRequest({required String roomId}) {
    return _rooms.doc(roomId).update({
      'phoneAudioRequest': FieldValue.delete(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> revokePhoneAudioSharing({required String roomId}) {
    return _rooms.doc(roomId).update({
      'phoneAudioSharerId': FieldValue.delete(),
      'phoneAudioRequest': FieldValue.delete(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> grantGameManagement({
    required String roomId,
    required String userId,
    String userDisplayName = '',
  }) {
    // دفعة واحدة: تعيين المدير على وثيقة الغرفة وإعلانه على وثيقة الحالة —
    // فلا ينجح التعيين ويضيع إعلانه.
    final batch = _firestore.batch();
    batch.update(_rooms.doc(roomId), {
      'gameManagerId': userId,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    if (userDisplayName.isNotEmpty) {
      batch.set(_moderationStateReference(roomId), {
        'lastModerationEvent': _newModerationEvent(
          type: RoomModerationEventType.gameManagerGranted,
          memberId: userId,
          memberDisplayName: userDisplayName,
        ).toData(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    return batch.commit();
  }

  @override
  Future<void> revokeGameManagement({
    required String roomId,
    String userId = '',
    String userDisplayName = '',
  }) {
    final batch = _firestore.batch();
    batch.update(_rooms.doc(roomId), {
      'gameManagerId': FieldValue.delete(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
    if (userDisplayName.isNotEmpty) {
      batch.set(_moderationStateReference(roomId), {
        'lastModerationEvent': _newModerationEvent(
          type: RoomModerationEventType.gameManagerRevoked,
          memberId: userId.isNotEmpty ? userId : roomId,
          memberDisplayName: userDisplayName,
        ).toData(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    return batch.commit();
  }

  @override
  Future<void> updateTopic({required String roomId, required String topic}) {
    final normalized = topic.trim();
    if (normalized.isEmpty) {
      throw StateError('موضوع الغرفة لا يمكن أن يكون فارغاً.');
    }
    if (normalized.runes.length > 30) {
      throw StateError('موضوع الغرفة يجب ألا يتجاوز 30 حرفاً.');
    }
    return _rooms.doc(roomId).update({
      'topic': normalized,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> sendMessage({
    required String roomId,
    required String senderId,
    required String senderDisplayName,
    required String body,
  }) async {
    final normalized = body.trim();
    if (normalized.isEmpty) {
      throw StateError('نص الرسالة لا يمكن أن يكون فارغاً.');
    }
    if (normalized.runes.length > 300) {
      throw StateError('لا يمكن أن تتجاوز رسالة الغرفة 300 حرفاً.');
    }
    final messageReference = _rooms.doc(roomId).collection('messages').doc();
    await _firestore.runTransaction((transaction) async {
      final roomSnapshot = await transaction.get(_rooms.doc(roomId));
      final membershipRef = _rooms
          .doc(roomId)
          .collection('members')
          .doc(senderId);
      final membership = await transaction.get(membershipRef);
      if (!membership.exists) {
        throw StateError('لا يمكنك إرسال رسالة لأنك لم تعد عضواً في الغرفة.');
      }
      final roomData = roomSnapshot.data();
      final isOwner = roomData?['ownerId'] == senderId;
      if (!isOwner && membership.data()?['isTextBlocked'] == true) {
        throw StateError(
          'لا يمكنك إرسال رسالة لأن مالك الغرفة عطّل الدردشة الكتابية عنك.',
        );
      }
      // **الاسم من وثيقة العضوية لا من المستدعي** — القواعد في v7 تفرض
      // أن يساوي `senderDisplayName` اسم العضو المسجّل، فلا تنتحل رسالة
      // اسماً غير اسم صاحبها حتى لو كتبها عميل معدَّل.
      transaction.set(messageReference, {
        'senderId': senderId,
        'senderDisplayName':
            membership.data()?['displayName'] as String? ?? senderDisplayName,
        'body': normalized,
        'createdAt': FieldValue.serverTimestamp(),
      });
    });
    unawaited(
      _notificationTrigger.trigger(
        type: 'roomMessage',
        parentId: roomId,
        documentId: messageReference.id,
      ),
    );
  }

  Room _roomFromData({
    required String id,
    required Map<String, dynamic> data,
    required List<RoomMember> members,
  }) {
    final rawModerationEvent = data['lastModerationEvent'];
    final moderationEventData = rawModerationEvent is Map
        ? rawModerationEvent
        : null;
    // ── الحقول الثلاثة التي كانت تُسقَط هنا ──────────────────────────────
    //
    // `Room.fromData` في `room.dart` يقرؤها، و`_roomFromData` كانت تبني
    // الكائن يدوياً وتنسى ثلاثة منها. والنتيجة لم تكن خطأً ظاهراً بل
    // **ميزات تعمل في الاختبار ولا تعمل في الإنتاج**: `gameManagerId` يبقى
    // `null` فلا يملك مدير المباريات أي صلاحية، و`phoneAudioSharerId` يبقى
    // `null` فلا يظهر خيار مشاركة صوت الهاتف لمن صُرِّح له.
    //
    // والقائمة اليدوية هي أصل العلّة: كل حقل جديد يُضاف إلى `Room` يبقى
    // ناقصاً هنا بصمت. ولذلك يُبنى الكائن كاملاً من `Room.fromData` أدناه،
    // وتبقى هذه المتغيّرات الثلاثة للمقارنة الصريحة في اختبار العقد.
    final phoneAudioSharerId = data['phoneAudioSharerId'] as String?;
    final gameManagerId = data['gameManagerId'] as String?;
    final rawPhoneRequest = data['phoneAudioRequest'];
    final phoneAudioRequest = rawPhoneRequest is Map
        ? Map<String, dynamic>.from(rawPhoneRequest)
        : null;
    return Room(
      id: id,
      name: data['name'] as String? ?? 'غرفة الدردشة',
      ownerId: data['ownerId'] as String? ?? '',
      ownerDisplayName: data['ownerDisplayName'] as String? ?? '',
      topic: data['topic'] as String? ?? 'عام',
      privacy: _privacyFrom(data['privacy'] as String?),
      requiresKnock: data['requiresKnock'] as bool? ?? false,
      accessMode: _accessModeFrom(data['accessMode'] as String?),
      muteAllMembers: data['muteAllMembers'] as bool? ?? false,
      blockAllText: data['blockAllText'] as bool? ?? false,
      members: members,
      memberCount: data['memberCount'] as int?,
      // **`fromData` لا البناء اليدوي:** البناء اليدوي كان يمرّر الأربعة
      // المعروفة ويترك `details`، فيضيع `successorName` و`successorId` عند
      // طرد المالك لفقدان الاتصال — فلا يُنطق اسم المالك الجديد في
      // `_connectionLossRemovalAnnouncement`، ويسمع الحاضرون «تم نقل الملكية»
      // بلا اسم. و`fromData` تقرأ `details` وتحوّل قيمها إلى نصوص.
      lastModerationEvent: moderationEventData == null
          ? null
          : RoomModerationEvent.fromData(
              Map<String, dynamic>.from(moderationEventData),
            ),
      createdAt:
          (data['createdAt'] as Timestamp?)?.toDate() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      type: _typeFrom(data['type'] as String?),
      isGameActive:
          data['isGameActive'] == true ||
          data['isPlaying'] == true ||
          data['isMatchActive'] == true ||
          data['matchInProgress'] == true,
      phoneAudioSharerId: phoneAudioSharerId,
      phoneAudioRequest: phoneAudioRequest,
      gameManagerId: gameManagerId,
      moveSourceRoomId: (data['moveSourceRoomId'] as String?)?.trim(),
    );
  }

  RoomAccessMode _accessModeFrom(String? value) =>
      RoomAccessMode.values.firstWhere(
        (mode) => mode.name == value,
        orElse: () => RoomAccessMode.knock,
      );

  RoomMember _memberFromDocument(
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data() ?? const <String, dynamic>{};
    return RoomMember(
      userId: document.id,
      displayName: data['displayName'] as String? ?? '',
      handle: data['handle'] as String? ?? '',
      role: RoomMemberRole.values.firstWhere(
        (role) => role.name == data['role'],
        orElse: () => RoomMemberRole.member,
      ),
      isBot: data['isBot'] as bool? ?? false,
      isVoiceMutedByOwner: data['isVoiceMutedByOwner'] as bool? ?? false,
      isTextBlocked: data['isTextBlocked'] as bool? ?? false,
      isGameListener:
          data['isGameListener'] as bool? ??
          data['role'] == RoomMemberRole.listener.name,
      isGameListenerForcedByOwner:
          data['isGameListenerForcedByOwner'] as bool? ??
          data['role'] == RoomMemberRole.listener.name,
      voiceConnectionStatus: RoomVoiceConnectionStatus.values.firstWhere(
        (status) => status.name == data['voiceConnectionStatus'],
        orElse: () => RoomVoiceConnectionStatus.disconnected,
      ),
      roomConnectionStatus: RoomConnectionStatus.values.firstWhere(
        (status) => status.name == data['roomConnectionStatus'],
        orElse: () => RoomConnectionStatus.connected,
      ),
      joinedAt:
          (data['joinedAt'] as Timestamp?)?.toDate() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }

  ChatMessage _messageFromDocument({
    required String roomId,
    required QueryDocumentSnapshot<Map<String, dynamic>> document,
  }) {
    final data = document.data();
    return ChatMessage(
      id: document.id,
      roomId: roomId,
      senderId: data['senderId'] as String? ?? '',
      senderDisplayName: data['senderDisplayName'] as String? ?? '',
      body: data['body'] as String? ?? '',
      sentAt:
          (data['createdAt'] as Timestamp?)?.toDate() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }

  RoomJoinRequest _joinRequestFromDocument(
    String roomId,
    DocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data() ?? const <String, dynamic>{};
    return RoomJoinRequest(
      roomId: roomId,
      userId: document.id,
      displayName: data['requesterName'] as String? ?? 'مستخدم',
      handle: data['requesterHandle'] as String? ?? '',
      requestedAt: (data['requestedAt'] as Timestamp?)?.toDate(),
      respondedAt: (data['respondedAt'] as Timestamp?)?.toDate(),
      status: RoomJoinRequestStatus.values.firstWhere(
        (status) => status.name == data['status'],
        orElse: () => RoomJoinRequestStatus.pending,
      ),
    );
  }

  BannedRoomMember _bannedMemberFromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> document,
  ) {
    final data = document.data();
    return BannedRoomMember(
      userId: document.id,
      displayName: data['displayName'] as String? ?? 'مستخدم',
      handle: data['handle'] as String? ?? '',
      bannedAt:
          (data['bannedAt'] as Timestamp?)?.toDate() ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    );
  }

  Map<String, dynamic> _memberData(RoomMember member) => {
    'userId': member.userId,
    'displayName': member.displayName,
    'handle': member.handle,
    'role': member.role.name,
    'isBot': member.isBot,
    'isVoiceMutedByOwner': member.isVoiceMutedByOwner,
    'isTextBlocked': member.isTextBlocked,
    'isGameListener': member.isGameListener,
    'isGameListenerForcedByOwner': member.isGameListenerForcedByOwner,
    'voiceConnectionStatus': member.voiceConnectionStatus.name,
    'roomConnectionStatus': member.roomConnectionStatus.name,
    'joinedAt': FieldValue.serverTimestamp(),
  };

  /// هل فرض المالك على هذا العضو وضع المتفرج؟
  ///
  /// القرار محفوظ على وثيقة الغرفة (`forcedSpectatorIds`) لا على وثيقة العضو،
  /// لأن وثيقة العضو تُحذف عند مغادرة الغرفة. لذلك يبقى «المتفرج» ساريًا حتى
  /// لو خرج العضو وعاد، ولا يُلغى إلا إذا أوقفه المالك أو تغيّر المالك.
  bool _isForcedSpectator(Map<String, dynamic> roomData, String userId) {
    final raw = roomData['forcedSpectatorIds'];
    if (raw is! List) return false;
    return raw.any((value) => value == userId);
  }

  RoomModerationEvent _newModerationEvent({
    required RoomModerationEventType type,
    required String memberId,
    required String memberDisplayName,
  }) {
    final timestamp = DateTime.now().toUtc().microsecondsSinceEpoch;
    return RoomModerationEvent(
      id: '$timestamp-${type.name}-$memberId',
      type: type,
      memberId: memberId,
      memberDisplayName: memberDisplayName,
    );
  }

  RoomPrivacy _privacyFrom(String? value) => RoomPrivacy.values.firstWhere(
    (privacy) => privacy.name == value,
    orElse: () => RoomPrivacy.public,
  );

  RoomTableType _typeFrom(String? value) => RoomTableType.values.firstWhere(
    (type) => type.name == value,
    orElse: () => RoomTableType.voiceTable,
  );
}
