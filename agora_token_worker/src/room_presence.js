import { kickVoiceSession } from './voice_policy.js';
import {
  commitFirestoreWrites,
  withRoomTransaction,
  deleteFirestoreDocument,
  firestoreDocumentName,
  listFirestoreDocuments,
  readFirestoreDocument,
} from './firestore_admin.js';
import { resolveImportedGameBinding } from './imported_games/imported_games_registry.js';

/// **مصدر الحقيقة الوحيد لهذه الأرقام.** الأدوات والاختبارات تستوردها ولا
/// تُعيد كتابة قيمها، فتبقى الأرقام متطابقة مع السلوك.
///
/// **ولماذا ٧٠ ثانية لا ٤٠:** النبضة كل ٢٠ ثانية، فمهلة الأربعين كانت **نبضتين
/// فقط** — أي أنّ هامش التسامح **نبضة واحدة**. وأثرُ ذلك مقيس: إغلاق الشاشة
/// ثلاثين ثانية، أو تعثّر شبكة عابر، كان يُعلن «فقد الاتصال» أمام كل من في
/// الغرفة ثم يُعلن «الاستعادة» بعد ثوانٍ. فصار الهامش **ثلاث نبضات ونصف**.
///
/// **والرقم يخصّ حضور الغرفة وحده.** لا يُنسخ إلى ملفات اللعبة: الرقم `16000`
/// في `goalball_match.js` و`ninety_nine_match.js` **رقمٌ آخر بمعنى آخر** —
/// تدوير ترتيب اللاعبين عند عودة من انقطع — وتغييره يُفسد قواعد اللعب لا
/// الاتصال. تشابه الأرقام لا يعني وحدة المعنى.
export const LOST_AFTER_MS = 95 * 1000; // متصل -> فقد الاتصال بالغرفة
export const RESTORE_GRACE_MS = 60 * 1000; // فقد الاتصال -> الطرد (95 + 60 = 155 ثانية)

/// نبضة العميل الحقيقية: 30 ثانية في `room_detail_presence.dart` و
/// `active_room_controller.dart`. تُكتب هنا **لتُقاس عليها العلاقات** لا
/// لتُستعمل في الحساب: هي مرجع الفحوص التي تمنع عودة الهامش الضيّق.
export const CLIENT_HEARTBEAT_MS = 30 * 1000;

/// عتبة «الانقطاع الطويل»: بعدها يُعاد ضبط `joinedAt` عند العودة، فيُعرَّف
/// العائد بأنه انضمّ حديثاً لا أنه كان حاضراً طوال الوقت.
///
/// يجب أن تزيد على [CLIENT_HEARTBEAT_MS] وتقلّ عن [LOST_AFTER_MS] لتمييز
/// الغياب الطويل عن التعثّر العابر.
export const LONG_DISCONNECT_MS = 70 * 1000;

/// نافذة احتساب العضو «نشطاً» في `/status`.
///
/// **مشتقّة من المهلتين لا رقمٌ مكتوب بجانبهما:** كانت `90000` ثابتة، فلمّا
/// تغيّرت `LOST_AFTER_MS` بقي الرقم وحده يشير إلى ماضٍ. والعضو يُحتسب ما دام
/// في الغرفة فعلاً — أي حتى انقضاء مهلة الاستعادة.
export const ACTIVE_WINDOW_MS = LOST_AFTER_MS + RESTORE_GRACE_MS;

/// ربط نوع الغرفة (`rooms/{id}.type`) باسم الـbinding في `wrangler.toml`.
///
/// **ولا يُستنتج الاسم من النوع:** النوع في Firestore `ninetyNine` والـbinding
/// في العامل `NINETY_NINE_MATCH` — اصطلاحان مختلفان. والربط الصريح يجعل خطأ
/// التسمية يظهر في مراجعة واحدة لا في إنتاج صامت.
export const GAME_ROOM_BINDINGS = {
  goalball: 'GOALBALL_MATCH',
  ninetyNine: 'NINETY_NINE_MATCH',
  rockPaperScissors: 'ROCK_PAPER_SCISSORS_MATCH',
  darkIsland: 'DARK_ISLAND_MATCH',
  clashOfGeniuses: 'CLASH_OF_GENIUSES_MATCH',
};

/// كل كم تُلمس `rooms/{roomId}.updatedAt` ما دامت النبضات تصل.
///
/// **ولماذا يلزم لمسٌ أصلاً:** `watchRooms()` في العميل يُخفي أي غرفة لم
/// تُحدَّث منذ ست ساعات. والنبضات تُحدّث **وثيقة العضو** لا وثيقة الغرفة، فغرفة
/// فيها حضور متواصل ست ساعات بلا دخول أو خروج جديد كانت تختفي من القائمة
/// وهي حيّة — أي أن العقوبة على النشاط الطويل. واللمس كل نصف ساعة يُبقيها
/// ظاهرة بكتابة واحدة لكل غرفة كل ثلاثين دقيقة.
export const ROOM_TOUCH_INTERVAL_MS = 30 * 60 * 1000;

/// Durable Object لكل غرفة: يحفظ آخر نبضة للعضو ويحسم فقد الاتصال والطرد
/// بعده على الخادم تلقائياً، فلا يبقى عضو شبح بعد إغلاق التطبيق قسراً.
export class RoomPresenceObject {
  constructor(state, env) {
    this.state = state;
    this.env = env;
  }

  async fetch(request) {
    const url = new URL(request.url);
    if (url.pathname === '/status') {
      const members = (await this.state.storage.get('members')) || {};
      const now = Date.now();
      let activeCount = 0;
      for (const p of Object.values(members)) {
        // **والنافذة مشتقّة من المهلتين** (`ACTIVE_WINDOW_MS`) لا رقم مكتوب
        // بجانبهما: كانت `90000` ثابتة، فلمّا رُفعت مهلة الفقدان إلى ٧٠ ثانية
        // صارت أقصر من المهلة — أي أن عضواً **قبل** إعلان فقده كان يُعدّ غائباً.
        // والمعنى المقصود: العضو حاضر ما دامت له مهلة استعادة لم تنقضِ.
        if (p && p.status === 'connected' && (now - p.lastSeenAt < ACTIVE_WINDOW_MS)) {
          activeCount++;
        }
      }
      return json({ ok: true, activeCount, members });
    }
    let input;
    try {
      input = await request.json();
    } catch (_) {
      return json({ error: 'invalid_request' }, 400);
    }
    const roomId = typeof input.roomId === 'string' ? input.roomId : '';
    const userId = typeof input.userId === 'string' ? input.userId : '';
    const action = typeof input.action === 'string' ? input.action : '';
    if (!isDocumentId(roomId) || !isDocumentId(userId)) {
      return json({ error: 'invalid_room' }, 400);
    }
    await this.state.storage.put('roomId', roomId);
    if (action === 'leave') {
      await this.removeTrackedUser(userId);
      // خط دفاع ثانٍ: إن لم يصل إشعار removePlayer إلى خادم اللعبة (انقطع
      // سوكت اللعبة قبل إرساله)، نبليغ كائن اللعبة هنا أيضًا.
      try {
        const roomDoc = await readFirestoreDocument(this.env, `rooms/${roomId}`);
        if (roomDoc.ok) {
          await this.notifyGameServerMemberRemoved(roomId, roomDoc.data?.fields, userId, {
            reason: 'voluntary_leave',
          });
        }
      } catch (_) {}
      return json({ status: 'left' });
    }
    if (!['connected', 'heartbeat', 'disconnected'].includes(action)) {
      return json({ error: 'invalid_action' }, 400);
    }
    const membership = await readFirestoreDocument(
      this.env,
      `rooms/${roomId}/members/${userId}`,
    );
    if (!membership.configured) return json({ error: 'firestore_unavailable' }, 503);
    if (!membership.ok) {
      await this.removeTrackedUser(userId);
      return json({ error: 'room_membership_required' }, 403);
    }
    const members = (await this.state.storage.get('members')) || {};
    const previous = members[userId];
    const now = Date.now();
    const restoreVoice = input.restoreVoice === true || previous?.restoreVoice === true;
    if (action === 'disconnected') {
      members[userId] = {
        status: 'connectionLost',
        lastSeenAt: now,
        restoreVoice,
      };
      await this.state.storage.put('members', members);
      await this.publishMemberStatus(roomId, userId, 'connectionLost');
      await this.scheduleNextAlarm(members);
      return json({ status: 'connectionLost' });
    }
    const restored = previous?.status === 'connectionLost';
    // **العتبة مسمّاة وليست رقماً في مكانه** (`LONG_DISCONNECT_MS`): كان
    // الرقم `16000` مكتوباً هنا مباشرةً وهو **أقصر من النبضة (20000)**، فنبضة
    // واحدة ضائعة كانت تُقرأ «انقطاعاً طويلاً» فيُعاد ضبط `joinedAt`.
    const wasLongDisconnect =
      restored &&
      previous?.lastSeenAt &&
      (now - previous.lastSeenAt >= LONG_DISCONNECT_MS);

    members[userId] = {
      status: 'connected',
      lastSeenAt: now,
      restoreVoice,
    };
    await this.state.storage.put('members', members);
    if (previous?.status !== 'connected' || wasLongDisconnect) {
      await this.publishMemberStatus(roomId, userId, 'connected', Boolean(wasLongDisconnect));
    }
    // **عودة الاتصال تُسجَّل هنا، لا على جهاز العائد.**
    //
    // كان العميل هو من يكتب `memberConnectionRestored` بعد مهلة إضافية، وبمجرد
    // أن تصل أول نبضة يعود دوره إلى `connected` ويُلغى مؤقّته — فلا يُكتب شيء
    // أبداً. وهنا نعرف الانتقال لأن `previous` ما زال بين أيدينا.
    if (restored) {
      await this.appendConnectionLogEvent(roomId, userId, 'memberConnectionRestored');
    }
    await this.touchRoomIfStale(roomId);
    await this.scheduleNextAlarm(members);
    return json({
      status: 'connected',
      restored,
      restoreVoice: restored && restoreVoice,
      wasLongDisconnect: Boolean(wasLongDisconnect),
    });
  }

  async alarm() {
    const members = (await this.state.storage.get('members')) || {};
    const now = Date.now();
    let changed = false;
    for (const [userId, presence] of Object.entries(members)) {
      if (!presence || typeof presence.lastSeenAt !== 'number') {
        delete members[userId];
        changed = true;
        continue;
      }
      const roomId = await this.state.storage.get('roomId');
      if (!roomId) continue;

      // 1. فقد الاتصال بالغرفة: متصل بلا نبضة منذ `LOST_AFTER_MS` (٧٠ ثانية).
      if (presence.status === 'connected' && now - presence.lastSeenAt >= LOST_AFTER_MS) {
        presence.status = 'connectionLost';
        presence.lastSeenAt = now;
        changed = true;
        await this.publishMemberStatus(roomId, userId, 'connectionLost');
        // **وهنا يُسجَّل الفقدان:** هذا الكائن وحده يعرف أن المهلة انقضت فعلاً.
        // العميل كان يسجّله بعد ٧٠ ثانية أخرى فوق مهلة الخادم، فكانت عودة
        // الاتصال تسبقه دائماً وتُلغي المؤقّت — فتبويبة «الاتصال» فارغة أبداً.
        await this.appendConnectionLogEvent(roomId, userId, 'memberConnectionLost');
      }
      // 2. الطرد: `RESTORE_GRACE_MS` إضافية بعد فقد الاتصال (١٢٠ ثانية من آخر نبضة).
      //    لا مسار ثالث: الطرد بسبب «عدم فتح المايك» أُزيل بنظامه كاملاً.
      else if (
        presence.status === 'connectionLost' &&
        now - presence.lastSeenAt >= RESTORE_GRACE_MS
      ) {
        try {
          const removed = await this.removeMemberAfterGrace(roomId, userId);
          if (removed) {
            delete members[userId];
          } else {
            presence.retryAt = now + 10000;
          }
        } catch (_) {
          presence.retryAt = now + 10000;
        }
        changed = true;
      }
    }
    if (changed) await this.state.storage.put('members', members);
    await this.scheduleNextAlarm(members);
  }

  async removeTrackedUser(userId) {
    const members = (await this.state.storage.get('members')) || {};
    if (!Object.hasOwn(members, userId)) return;
    delete members[userId];
    await this.state.storage.put('members', members);
    await this.scheduleNextAlarm(members);
  }

  /// يكتب حدث اتصال واحداً في `rooms/${roomId}/roomLog` ويقدّم `roomLogSeq`.
  ///
  /// **ولماذا على الخادم:** الحالة الحقيقية (مهلة الفقدان انقضت / عادت
  /// النبضة) لا يعرفها إلا هذا الكائن. وكتابتها من الجهاز كانت مستحيلة عملاً:
  /// المؤقّت يُلغى بمجرد عودة النبضة، فلا يبقى من يكتب.
  ///
  /// **والحدث لا يُكتب لعضو غادر فعلاً:** وثيقته محذوفة، فالحدث سيشير إلى
  /// معرّف لا وجود له ويظهر في السجل كسطر بلا اسم.
  async appendConnectionLogEvent(roomId, userId, type) {
    const member = await readFirestoreDocument(
      this.env,
      `rooms/${roomId}/members/${userId}`,
    );
    if (!member.ok) return;
    const room = await readFirestoreDocument(this.env, `rooms/${roomId}`);
    if (!room.ok) return;
    const displayName =
      member.data?.fields?.displayName?.stringValue || 'مستخدم';
    const seq = Number(room.data?.fields?.roomLogSeq?.integerValue ?? 0) + 1;
    await commitFirestoreWrites(this.env, [
      {
        update: {
          name: firestoreDocumentName(
            this.env,
            `rooms/${roomId}/roomLog/${crypto.randomUUID()}`,
          ),
          fields: {
            seq: integerValue(seq),
            type: stringValue(type),
            // الفاعل هو العضو نفسه: فقد الاتصال ليس عقوبة، والعودة ليست فعلاً
            // من المالك. ونسبته إليه تجعل السطر مفهوماً بلا شرح.
            actorId: stringValue(userId),
            actorName: stringValue(displayName),
            // **والهدف هو العضو نفسه أيضاً، لا فراغاً.**
            // الشاشة تقرأ أحداث الاتصال من `target` (لأنها كانت تُكتب من
            // العميل بفاعل وهدف)، فبقي `targetId` فارغاً هنا ⇒ تُنطَق كل
            // أحداث الاتصال «فقد أحدهم الاتصال بالغرفة» ولو كان الاسم مكتوباً
            // في الحقل المجاور. والاسم موجود، وإهداره هو الخطأ.
            targetId: stringValue(userId),
            targetName: stringValue(displayName),
            occurredAt: timestampValue(new Date().toISOString()),
            details: mapValue({}),
          },
        },
        // إنشاء لا تعديل: الاسم عشوائي فلا تصادم، والشرط يُبقي القواعد قادرة
        // على التمييز بين `create` و`update`.
        currentDocument: { exists: false },
      },
      {
        update: {
          name: firestoreDocumentName(this.env, `rooms/${roomId}`),
          fields: { roomLogSeq: integerValue(seq) },
        },
        updateMask: { fieldPaths: ['roomLogSeq'] },
      },
    ]);
  }

  /// يلمس `rooms/{roomId}.updatedAt` كل `ROOM_TOUCH_INTERVAL_MS` على الأكثر.
  ///
  /// **والختم محفوظ في الكائن الدائم** لا في الذاكرة: الكائن يُهجَّر بين
  /// الطلبات، فلو كان في الذاكرة لضاعت القيمة وكُتبت الوثيقة مع كل نبضة.
  async touchRoomIfStale(roomId) {
    const now = Date.now();
    const lastTouchAt = (await this.state.storage.get('roomTouchedAt')) || 0;
    if (now - lastTouchAt < ROOM_TOUCH_INTERVAL_MS) return;
    await this.state.storage.put('roomTouchedAt', now);
    await commitFirestoreWrites(this.env, [
      {
        update: {
          name: firestoreDocumentName(this.env, `rooms/${roomId}`),
          fields: { updatedAt: timestampValue(new Date(now).toISOString()) },
        },
        updateMask: { fieldPaths: ['updatedAt'] },
      },
    ]);
  }

  async scheduleNextAlarm(members) {
    const values = Object.values(members);
    if (!values.length) return this.state.storage.deleteAlarm();
    const alarms = [];
    for (const p of values) {
      if (!p || typeof p.lastSeenAt !== 'number') continue;
      if (p.status === 'connectionLost') {
        alarms.push(p.retryAt || (p.lastSeenAt + RESTORE_GRACE_MS));
      } else {
        alarms.push(p.lastSeenAt + LOST_AFTER_MS);
      }
    }
    if (!alarms.length) return this.state.storage.deleteAlarm();
    return this.state.storage.setAlarm(Math.min(...alarms));
  }

  async publishMemberStatus(roomId, userId, status, updateJoinedAt = false) {
    const fields = { roomConnectionStatus: stringValue(status) };
    const fieldPaths = ['roomConnectionStatus'];
    if (updateJoinedAt) {
      fields.joinedAt = timestampValue(new Date().toISOString());
      fieldPaths.push('joinedAt');
    }
    await commitFirestoreWrites(this.env, [{
      update: {
        name: firestoreDocumentName(this.env, `rooms/${roomId}/members/${userId}`),
        fields,
      },
      updateMask: { fieldPaths },
    }]);
  }

  async removeMemberAfterGrace(roomId, userId) {
    const result = await withRoomTransaction(this.env, scoped =>
      this.removeMemberAfterGraceTransaction(roomId, userId, scoped));
    if (result === 'empty_room_deleted') {
      // Parent deletion was authorized against a transactional member query.
      // Descendant cleanup is paged and idempotent, outside the 500-write cap.
      await this.deleteRoomData(roomId);
      return true;
    }
    return result === true;
  }

  async removeMemberAfterGraceTransaction(roomId, userId, env) {
    const room = await readFirestoreDocument(env, `rooms/${roomId}`);
    if (!room.configured) return false;
    if (!room.ok) return true;
    const members = await listFirestoreDocuments(env, `rooms/${roomId}/members`);
    while (members.ok && members.nextPageToken) {
      const page = await listFirestoreDocuments(env, `rooms/${roomId}/members`, members.nextPageToken);
      if (!page.ok) return false;
      members.documents.push(...page.documents);
      members.nextPageToken = page.nextPageToken;
    }
    if (!members.ok) return false;
    if (!(members.documents || []).some(entry => entry.name.endsWith(`/${userId}`))) return true;
    const moderationStates = await listFirestoreDocuments(
      env,
      `rooms/${roomId}/moderationStates`,
    );
    if (!moderationStates.ok) return false;
    while (moderationStates.nextPageToken) {
      const page = await listFirestoreDocuments(env, `rooms/${roomId}/moderationStates`, moderationStates.nextPageToken);
      if (!page.ok) return false;
      moderationStates.documents.push(...page.documents);
      moderationStates.nextPageToken = page.nextPageToken;
    }
    const moderationDocuments = moderationStates.ok && Array.isArray(moderationStates.documents)
      ? moderationStates.documents
      : [];
    const orderedMembers = [...members.documents].sort(compareMemberDocuments);
    const remaining = orderedMembers.filter(
      (entry) => !entry.name.endsWith(`/${userId}`),
    );
    const remainingHuman = remaining.filter((entry) => !isBotMember(entry));
    const roomFields = room.data.fields || {};
    const ownerId = roomFields.ownerId?.stringValue || '';
    const now = new Date().toISOString();
    const memberDocument = firestoreDocumentName(env, `rooms/${roomId}/members/${userId}`);
    if (!remainingHuman.length) {
      return this.deleteEmptyRoomTransaction(roomId, env);
    }
    // الاسم يُقرأ **قبل** حذف وثيقة العضو: بعد الحذف لا يبقى ما ننطق منه،
    // فيسمع الحاضرون «تم طرد مستخدم» بدل اسم من كان بينهم.
    const removedDisplayName =
      orderedMembers.find((entry) => entry.name.endsWith(`/${userId}`))
        ?.fields?.displayName?.stringValue || 'مستخدم';
    // **وثيقة حالة الإشراف (`state/moderation`) تحمل الإعلان وقائمة
    // المتفرجين في v7** — وثيقة الغرفة يقرؤها كل مستخدم سجّل دخوله، وهذه
    // يقرؤها الأعضاء فقط. تُركَّب حقولها هنا وتُكتب مع الدفعة نفسها أدناه،
    // فإن نجحت نجحت معاً وإن فشلت فشلت معاً.
    const stateFields = {
      updatedAt: timestampValue(now),
      // سبب الطرد يُبَثّ لكل من في الغرفة **بلغته**: وثيقة العضو تُحذف الآن،
      // ولو اكتفينا باختفائه من القائمة لسُمع «غادر الغرفة» بلا سبب — وهو فرق
      // جوهري لمن كان ينتظر عودته. الحدث هو القناة الوحيدة التي يعلن منها
      // العميل (يقارن `lastModerationEvent.id`)، فبلا كتابته هنا يبقى الطرد صامتاً.
      lastModerationEvent: moderationEventValue(
        'memberRemovedConnectionLost',
        userId,
        removedDisplayName,
      ),
    };
    const fields = {
      memberCount: integerValue(Math.max(0, integerFrom(roomFields.memberCount) - 1)),
      updatedAt: timestampValue(now),
    };
    // **وحقول الإشراف المسندة إليه تُمسح معه.**
    // `gameManagerId` و`phoneAudioSharerId` و`phoneAudioRequest` كلها **مراجع
    // إلى معرّف عضو**. وبقاؤها بعد رحيله تترك الغرفة في حالة كاذبة: «مدير
    // مباريات» لا وجود له، و«مشاركة صوت جارية» بلا مشارك — فيُرفض كل طلب
    // مشاركة جديد من الأعضاء الآخرين (`anotherSharerActive`)، ولا يستطيع
    // أحد إدارة المباراة لأن المدير المسجَّل غائب.
    if (roomFields.gameManagerId?.stringValue === userId) {
      fields.gameManagerId = { nullValue: null };
    }
    if (roomFields.phoneAudioSharerId?.stringValue === userId) {
      fields.phoneAudioSharerId = { nullValue: null };
    }
    if (roomFields.phoneAudioRequest?.mapValue?.fields?.userId?.stringValue === userId) {
      fields.phoneAudioRequest = { nullValue: null };
    }

    // **وسجل الغرفة يُكتب من هنا — لا من عميل.**
    // هذا المسار يعمل حين **لا يوجد أي جهاز**: العضو انقطع ثم انقضت مهلة
    // الاستعادة. فبلا كتابة الحدث هنا يختفي من قائمة الأعضاء بلا أثر في
    // السجل، ولا يُعرف أن الملكية انتقلت تلقائياً. والسجل الذي يناقض الواقع
    // أسوأ من غياب السجل، لأنه يجعل كل سطر فيه موضع شكّ.
    let logSeq = Number(roomFields.roomLogSeq?.integerValue ?? 0);
    const roomLogEvents = [];
    const pushRoomLogEvent = (type, actorId, actorName, targetId, targetName, details = {}) => {
      logSeq += 1;
      roomLogEvents.push({
        seq: integerValue(logSeq),
        type: stringValue(type),
        actorId: stringValue(actorId),
        actorName: stringValue(actorName),
        targetId: stringValue(targetId),
        targetName: stringValue(targetName),
        occurredAt: timestampValue(now),
        details: mapValue(Object.fromEntries(
          Object.entries(details).map(([key, value]) => [key, stringValue(String(value))]),
        )),
      });
    };
    const writes = [
      { delete: memberDocument },

    ];
    if (ownerId === userId) {
      for (const state of moderationDocuments) {
        writes.push({ delete: state.name });
      }
      const ownerDoc = orderedMembers.find((entry) => entry.name.endsWith(`/${userId}`));
      const ownerJoinedAt = Date.parse(ownerDoc?.fields?.joinedAt?.timestampValue || '') || 0;

      // العضو الذي دخل أولاً بعد المالك: أصغر تاريخ انضمام يلي المالك
      const afterOwner = remainingHuman.filter((entry) => {
        const t = Date.parse(entry.fields?.joinedAt?.timestampValue || '');
        return Number.isFinite(t) && t >= ownerJoinedAt;
      });
      const successor = afterOwner.length > 0 ? afterOwner[0] : remainingHuman[0];
      const successorId = successor.name.split('/').pop();
      const successorName = successor.fields?.displayName?.stringValue || 'مستخدم';
      fields.ownerId = stringValue(successorId);
      fields.ownerDisplayName = stringValue(successorName);
      // **ونقل الملكية حدثٌ يُسجَّل، لا حقلٌ يُكتب بصمت.**
      // كان السجل يقول «غادر فلان» فقط، فيظن القارئ أن الغرفة بلا مالك أو
      // أن مالكها ما زال هو — وهو عكس الواقع.
      pushRoomLogEvent(
        'ownershipTransferred',
        userId,
        removedDisplayName,
        successorId,
        successorName,
      );
      // **وقيود المالك المغادر تسقط معه.** الأعضاء هنا يُصفَّر لهم
      // `isGameListener` أدناه، لكن حقول الغرفة نفسها كانت تبقى كما هي:
      // «كتم الجميع» و«حجب نصّ الجميع» وقائمة المتفرجين المفروضين تظل سارية
      // على غرفة مالكها غادر. ونتيجة ذلك أن مالكاً جديداً يدخل غرفة مكتومة
      // بلا سبب ظاهر، وأن أعضاء جدداً يُضافون إلى قائمة فرضها مالك لم يعد
      // موجوداً. والعميل يُصفّرها في `transferOwnership`، وهذا المسار
      // (نقل تلقائي عند هجر المالك) كان يخالفه بلا سبب.
      fields.muteAllMembers = booleanValue(false);
      fields.blockAllText = booleanValue(false);
      // **قائمة المتفرجين تُصفَّر على وثيقة الحالة** لا على وثيقة الغرفة.
      stateFields.forcedSpectatorIds = { arrayValue: { values: [] } };
      const oldRoomName = roomFields.name?.stringValue || '';
      const oldOwnerName = roomFields.ownerDisplayName?.stringValue || '';
      const isPrivate = roomFields.privacy?.stringValue === 'private';
      const shouldUpdateName = isPrivate ||
        !oldRoomName ||
        oldRoomName === oldOwnerName ||
        oldRoomName === `غرفة ${oldOwnerName}`;
      if (shouldUpdateName) {
        fields.name = stringValue(
          oldRoomName.startsWith('غرفة ') || isPrivate
            ? `غرفة ${successorName}`
            : successorName
        );
      }
      // الملكية تنتقل في اللحظة نفسها: نُبقي **سبب** الطرد في الحدث ونُضيف
      // الخلف في `details`، فلا نطمس السبب ولا نخسر إعلان انتقال الملكية.
      // (حدثان لا يمكن أن يُبَثّا معاً: `lastModerationEvent` موضع واحد.)
      stateFields.lastModerationEvent = moderationEventValue(
        'memberRemovedConnectionLost',
        userId,
        removedDisplayName,
        { successorId, successorName },
      );
      for (const member of remaining) {
        const memberId = member.name.split('/').pop();
        const role = member.fields?.role?.stringValue;
        const memberFields = {
          isVoiceMutedByOwner: booleanValue(false),
          isTextBlocked: booleanValue(false),
          isGameListener: booleanValue(false),
          isGameListenerForcedByOwner: booleanValue(false),
          ...(memberId === successorId
            ? { role: stringValue('owner') }
            : role === 'listener'
              ? { role: stringValue('member') }
              : {}),
        };
        writes.push({
          update: {
            name: firestoreDocumentName(env, `rooms/${roomId}/members/${memberId}`),
            fields: memberFields,
          },
          updateMask: { fieldPaths: Object.keys(memberFields) },
        });
      }
    }
    // **وحدث المغادرة يُكتب بعد الفرع حتى يبقى الترتيب صحيحاً:** الملكية
    // تنتقل ثم يُسجَّل خروج المالك. والحدثان في الكتابة نفسها، ورقماهما
    // متتاليان من `roomLogSeq` المقروء قبل الزيادة.
    pushRoomLogEvent(
      'memberLeft',
      userId,
      removedDisplayName,
      '',
      '',
      { reason: 'connectionLost' },
    );
    for (const event of roomLogEvents) {
      writes.push({
        update: {
          name: firestoreDocumentName(
            env,
            `rooms/${roomId}/roomLog/${crypto.randomUUID()}`,
          ),
          fields: event,
        },
        // إنشاء لا تعديل: الاسم عشوائي فلا تصادم.
        currentDocument: { exists: false },
      });
    }
    fields.roomLogSeq = integerValue(logSeq);
    writes.push({
      update: { name: firestoreDocumentName(env, `rooms/${roomId}`), fields },
      updateMask: { fieldPaths: Object.keys(fields) },
    });
    // **إعلان الطرد وقائمة المتفرجين على وثيقة الحالة** — `update` مع
    // `updateMask` يُنشئ الوثيقة إن لم تكن (غرفة سبقت v7)، فلا شرط وجود.
    writes.push({
      update: {
        name: firestoreDocumentName(env, `rooms/${roomId}/state/moderation`),
        fields: stateFields,
      },
      updateMask: { fieldPaths: Object.keys(stateFields) },
    });
    const committed = await commitFirestoreWrites(env, writes);
    if (!committed.configured || !committed.ok) return false;
    // **ثم يُبلَّغ كائن اللعبة — بعد نجاح الكتابة.**
    // لو أُبلغ قبله وفشلت الكتابة لخرج اللاعب من التشكيل وبقي في الغرفة.
    await this.notifyGameServerMemberRemoved(roomId, roomFields, userId);
    await kickVoiceSession(this.env, roomId, userId);
    return true;
  }

  async deleteEmptyRoomTransaction(roomId, env) {
    const result = await commitFirestoreWrites(env, [
      { delete: firestoreDocumentName(env, `rooms/${roomId}`) },
    ]);
    return result.ok ? 'empty_room_deleted' : false;
  }

  /// يبلّغ كائن اللعبة الدائم بأن عضواً خرج من الغرفة بلا جهاز يرسل.
  ///
  /// **ولماذا لا يكفي فحص العضوية عند الأمر التالي:** المطرود لا يرسل أمراً
  /// أبداً — لا هو ولا مدير حيّ بالضرورة. فتبقى المباراة جارية بمقعد فارغ
  /// ينتظر لاعباً لن يعود، وتُحتسب له الأدوار والمهل.
  ///
  /// **والمدخل الداخلي محميّ بطبيعته:** مسارات العميل العامة تُعيد بناء
  /// الترويسات في `connect*` ولا تُمرِّر `X-GamePlanet-Internal`، والطلب غير
  /// المرفوع بـ`Upgrade` لا يصل إلى الكائن أصلاً من خارج العامل.
  ///
  /// **ولا تقتصر الخريطة على الألعاب الخمس الأساسية:** بعدها يأتي
  /// `resolveImportedGameBinding`، وهو يقرأ خريطة يولّدها المستورد نفسه عند
  /// كل استيراد. فبدونه كانت كل لعبة مستوردة جديدة تُخرج عضواً من الغرفة
  /// **ويبقى مقعده مشغولاً في مباراة جارية** — العطل نفسه الذي أُصلح للألعاب
  /// الأساسية، يعود صامتاً مع أول لعبة يضيفها المطور.
  async notifyGameServerMemberRemoved(
    roomId,
    roomFields,
    userId,
    { reason = 'eviction' } = {},
  ) {
    const type = roomFields?.type?.stringValue || '';
    const staticBinding = GAME_ROOM_BINDINGS[type];
    const namespace = staticBinding
      ? this.env?.[staticBinding]
      : resolveImportedGameBinding(this.env, type);
    if (!namespace || typeof namespace.idFromName !== 'function') return;
    try {
      const headers = {
        'X-GamePlanet-Internal': 'room-presence',
        'X-GamePlanet-User-Id': userId,
      };
      if (reason === 'voluntary_leave') {
        headers['X-GamePlanet-Removal-Reason'] = 'voluntary_leave';
      }
      await namespace.get(namespace.idFromName(roomId)).fetch(
        new Request('https://game.internal/member-removed', {
          method: 'POST',
          headers,
        }),
      );
    } catch (_) {
      // فشل الإبلاغ لا يُفشل الطرد: العضو خرج من الغرفة فعلاً، والكائن
      // سيرفض أوامره عند أول محاولة لأن العضوية تُفحص من المصدر.
    }
  }

  async deleteRoomData(roomId) {
    await deleteRoomDataFromFirestore(this.env, roomId);
  }
}

export async function deleteRoomDataFromFirestore(env, roomId) {
  const collections = [
    'members',
    'messages',
    'joinRequests',
    'bannedMembers',
    'moderationStates',
    // **وثيقة حالة الإشراف في v7** — بلا هذا السطر تبقى أحداث الغرفة
    // (من طُرد ومن فُرض عليه التفرّج) مقروءة بعد حذف الغرفة.
    'state',
    'goalballMatch',
    'moveOffers',
    // **`roomLog` كان سيبقى في السحابة إلى الأبد.** هذه الدالة هي المسار الذي
    // يُشغَّل حين يُطرد آخر عضو لفقد الاتصال أو يُنظّف المتصفّح الدوري غرفة
    // مهجورة — أي أن الغرفة تُحذف من **الخادم** لا من العميل، ومسار العميل
    // (`deleteRoom` في `firestore_rooms_repository`) لا يعمل هنا أصلاً.
    // فبلا هذا السطر تبقى أسماء المطرودين والمحظورين ووقائعهم مقروءة بعد
    // موت الغرفة، ومعرّفها وحده يكفي للوصول إليها.
    'roomLog',
  ];
  for (const collection of collections) {
    let pageToken = '';
    do {
      const page = await listFirestoreDocuments(
        env,
        `rooms/${roomId}/${collection}`,
        pageToken,
      );
      if (!page.ok || !page.documents || page.documents.length === 0) break;
      const writes = page.documents.map((document) => ({
        delete: document.name,
      }));
      for (let start = 0; start < writes.length; start += 400) {
        await commitFirestoreWrites(
          env,
          writes.slice(start, start + 400),
        );
      }
      pageToken = page.nextPageToken || '';
    } while (pageToken);
  }
  await commitFirestoreWrites(env, [{
    delete: firestoreDocumentName(env, `rooms/${roomId}`),
  }]);
  return await deleteFirestoreDocument(env, `rooms/${roomId}`);
}

function isBotMember(document) {
  return document.fields?.isBot?.booleanValue === true;
}

function integerFrom(value) {
  return Number(value?.integerValue || value?.doubleValue || 0) || 0;
}

function compareMemberDocuments(left, right) {
  const leftJoinedAt = Date.parse(
    left.fields?.joinedAt?.timestampValue || '',
  );
  const rightJoinedAt = Date.parse(
    right.fields?.joinedAt?.timestampValue || '',
  );
  const leftTime = Number.isFinite(leftJoinedAt) ? leftJoinedAt : Number.MAX_SAFE_INTEGER;
  const rightTime = Number.isFinite(rightJoinedAt) ? rightJoinedAt : Number.MAX_SAFE_INTEGER;
  return leftTime - rightTime || left.name.localeCompare(right.name);
}

function booleanValue(value) { return { booleanValue: Boolean(value) }; }

function isDocumentId(value) {
  return /^[A-Za-z0-9_-]{1,128}$/.test(value);
}

function stringValue(value) { return { stringValue: String(value) }; }
function integerValue(value) { return { integerValue: String(Math.trunc(value)) }; }
function timestampValue(value) { return { timestampValue: value }; }
function mapValue(fields) { return { mapValue: { fields } }; }

/// حدث إشراف واحد يُبَثّ لكل الحاضرين. المعرّف **`randomUUID` لا ختم زمني**:
/// ختم الزمن بدقّة المللي ثانية أنتج معرّفاً مكرّراً لتغييرين في المللي ثانية
/// نفسها، فبقي الإعلان الثاني صامتاً (العميل يقارن المعرّف لا المحتوى).
function moderationEventValue(type, memberId, memberDisplayName, details = null) {
  return mapValue({
    id: stringValue(crypto.randomUUID()),
    type: stringValue(type),
    memberId: stringValue(memberId),
    memberDisplayName: stringValue(memberDisplayName),
    ...(details
      ? {
          details: mapValue(
            Object.fromEntries(
              Object.entries(details).map(([key, value]) => [key, stringValue(value)]),
            ),
          ),
        }
      : {}),
  });
}

function json(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json; charset=utf-8' },
  });
}
