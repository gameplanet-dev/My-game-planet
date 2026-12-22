import {
  commitFirestoreWrites,
  firestoreDocumentName,
  queryFirestoreDocuments,
} from './firestore_admin.js';

/// أقصر مهلة في المنظومة: تُعلن «فقد الاتصال» للأصدقاء بعد 20 ثانية.
///
/// **مرتبطة بنبضة العميل ارتباطاً حاكماً:** النبضة كل 10 ثوانٍ (ضعف المهلة)،
/// فأي مهلة أقصر من ضعف الفاصل تُنتج تذبذباً دائماً — يُعلَن الانقطاع لكل
/// مستخدم سليم في كل دورة ثم يُعلَن استعادته بعد نبضتين. لا تُقصّر المهلة
/// وحدها بلا إنقاص فاصل النبضة.
export const APPLICATION_PRESENCE_TIMEOUT_MS = 65 * 1000;

/// كل كم يُحدَّث `users/{userId}.presenceUpdatedAt` أثناء الجلسات الطويلة.
///
/// دليل المتصلين (`/v1/users/online`) يسقط أي حساب مرّ على `presenceUpdatedAt`
/// لديه أكثر من `ONLINE_PRESENCE_MAX_AGE_MS` (10 دقائق). والنبضة وحدها لا تكتب
/// إذا بقيت الحالة والغرفة نفسها، فكان اللاعب المتصل في غرفة لأكثر من 10 دقائق
/// يختفي من «الأصدقاء المتصلون» حتى مع استمرار نبضاته كل 10 ثوانٍ. تحديث وثيقة
/// الحساب وحدها (بلا كتابة `friendships`) كل 4 دقائق أو عند `action === 'connected'`
/// يُبقي الدليل حيّاً ويصلح أي تباعد بعد الانقطاع والعودة بكلفة شبه معدومة.
export const ACCOUNT_PRESENCE_REFRESH_MS = 4 * 60 * 1000;

/// أقصى عدد عمليات كتابة في نداء `:commit` واحد.
///
/// سقف Firestore ٥٠٠ عملية؛ والهامش ٥٠ يترك مجالاً لأي كتابة تُضاف لاحقاً
/// بلا أن يصير النداء مرفوضاً كاملاً.
export const PRESENCE_WRITE_BATCH_SIZE = 450;

/// Durable Object واحد لكل حساب. لا يثق في ساعة العميل ولا يترك «متصل»
/// بعد الإغلاق القسري: إذا لم تصل نبضة خلال 20 ثانية يحسم الخادم الخروج.
export class ApplicationPresenceObject {
  constructor(state, env) {
    this.state = state;
    this.env = env;
  }

  async fetch(request) {
    let input;
    try {
      input = await request.json();
    } catch (_) {
      return json({ error: 'invalid_request' }, 400);
    }
    const userId = typeof input.userId === 'string' ? input.userId : '';
    const action = typeof input.action === 'string' ? input.action : '';
    const suppliedRoomId = typeof input.activeRoomId === 'string'
      ? input.activeRoomId
      : null;
    if (!isDocumentId(userId) || (suppliedRoomId && !isDocumentId(suppliedRoomId))) {
      return json({ error: 'invalid_user' }, 400);
    }
    if (!['connected', 'heartbeat', 'disconnected'].includes(action)) {
      return json({ error: 'invalid_action' }, 400);
    }

    const previousStatus = await this.state.storage.get('status');
    if (action === 'disconnected') {
      const lastPublishedStatus = await this.state.storage.get('publishedStatus');
      const lastPublishedRoomId = await this.state.storage.get('publishedRoomId');
      await this.state.storage.put({
        status: 'offline',
        lastSeenAt: Date.now(),
        activeRoomId: '',
        publishedStatus: 'offline',
        publishedRoomId: '',
        lastAccountPublishedAt: 0,
      });
      await this.state.storage.deleteAlarm();
      // انشر أيضاً إن كانت الغرفة قد تغيّرت قبل الخروج مباشرة (لاعب خرج من
      // لعبة وأغلق التطبيق): بدون هذا الشرط يبقى أصدقاؤه يرونه في الغرفة.
      const roomChanged = (typeof lastPublishedRoomId === 'string' ? lastPublishedRoomId : '') !== '';
      if (lastPublishedStatus !== 'offline' || roomChanged) {
        await this.publishPresence(userId, 'offline', '');
      }
      return json({ status: 'offline', changed: lastPublishedStatus !== 'offline' });
    }

    const now = Date.now();
    const storedUserId = await this.state.storage.get('userId');
    const storedRoomId = await this.state.storage.get('activeRoomId');
    const activeRoomId = input.clearActiveRoom === true
      ? ''
      : suppliedRoomId ?? (typeof storedRoomId === 'string' ? storedRoomId : '');
    // آخر ما نُشر فعلاً إلى Firestore. المقارنة به لا بحالة الكائن في الذاكرة
    // هي جوهر الإصلاح: كانت `changed = previousStatus !== 'online'` تُخفي
    // **كل** تغيّر في الغرفة، فيبقى الأصدقاء يرون «في حجر ورقة مقص» واللاعب
    // انتقل إلى غرفة أخرى أو عاد للرئيسية. الغرفة جزء من الحضور لا زينة له.
    const lastPublishedStatus = await this.state.storage.get('publishedStatus');
    const lastPublishedRoomId = await this.state.storage.get('publishedRoomId');
    const lastAccountPublishedAt = await this.state.storage.get('lastAccountPublishedAt');
    const roomChanged = activeRoomId !== (typeof lastPublishedRoomId === 'string' ? lastPublishedRoomId : '');
    const statusChanged = previousStatus !== 'online';

    const stateUnchanged =
      action === 'heartbeat' &&
      !statusChanged &&
      storedUserId === userId &&
      storedRoomId === activeRoomId;
    if (stateUnchanged) {
      await this.state.storage.put({ lastSeenAt: now });
    } else {
      await this.state.storage.put({
        status: 'online',
        userId,
        lastSeenAt: now,
        activeRoomId,
      });
    }
    await this.state.storage.setAlarm(now + APPLICATION_PRESENCE_TIMEOUT_MS);

    // `publishPresence` يحدّث **نسخ الأصدقاء** (`profiles.<uid>`) ويُكلّف قراءة
    // مجموعة `friendships` كاملة + كتابة. لذلك لا يُنادى عند كل نبضة (كل 10
    // ثوانٍ للاعب واحد = آلاف الكتابات)، بل عند تغيّر فعلي فقط: حالة أو غرفة.
    if (statusChanged || roomChanged || lastPublishedStatus !== 'online') {
      await this.publishPresence(userId, 'online', activeRoomId);
      await this.state.storage.put({
        publishedStatus: 'online',
        publishedRoomId: activeRoomId,
        lastAccountPublishedAt: now,
      });
    } else if (
      action === 'connected' ||
      typeof lastAccountPublishedAt !== 'number' ||
      now - lastAccountPublishedAt >= ACCOUNT_PRESENCE_REFRESH_MS
    ) {
      // تحديث وثيقة الحساب وحدها (0 كتابات `friendships`) يُجدّد `presenceUpdatedAt`
      // للدليل (`/v1/users/online`) عند إعادة الاتصال أو بعد مرور 4 دقائق.
      await this.publishAccountPresence(userId, 'online', activeRoomId);
      await this.state.storage.put({ lastAccountPublishedAt: now });
    }
    return json({ status: 'online', changed: statusChanged });
  }

  async alarm() {
    const status = await this.state.storage.get('status');
    const lastSeenAt = await this.state.storage.get('lastSeenAt');
    const userId = await this.state.storage.get('userId');
    if (status !== 'online' || typeof lastSeenAt !== 'number' || !isDocumentId(userId)) {
      await this.state.storage.deleteAlarm();
      return;
    }
    const remaining = lastSeenAt + APPLICATION_PRESENCE_TIMEOUT_MS - Date.now();
    if (remaining > 0) {
      await this.state.storage.setAlarm(Date.now() + remaining);
      return;
    }
    await this.state.storage.put({
      status: 'offline',
      activeRoomId: '',
      publishedStatus: 'offline',
      publishedRoomId: '',
      lastAccountPublishedAt: 0,
    });
    await this.publishPresence(userId, 'offline', '');
  }

  async publishPresence(userId, presence, activeRoomId) {
    await this.publishAccountPresence(userId, presence, activeRoomId);
    // ── قراءة علاقات **هذا المستخدم** وحده، لا مجموعة الصداقات كلها ──────
    //
    // **العطل الذي يُغلق (الأخطر في هذه الوحدة):** كان السطر هنا
    // `listFirestoreDocuments(this.env, 'friendships')` — أي `GET` على مجموعة
    // الصداقات العامة بلا ترشيح وبلا `pageToken`. وFirestore يعيد ٣٠٠ وثيقة
    // في الصفحة. فبعد أن يتجاوز **إجمالي** صداقات التطبيق ٣٠٠ وثيقة (وهو
    // عدد يبلغه بضعة عشرات من المستخدمين)، صارت صداقات كل من يقع بعد الوثيقة
    // ٣٠٠ لا تُقرأ أبداً: لا حضور يُحدَّث، ولا غرفة، **ولا خطأ ولا سجلّ**.
    // أي أن المزامنة تتوقف بصمت لمجموعة عشوائية من المستخدمين، والصدفة وحدها
    // تحدّد من يُصاب.
    //
    // والقراءة كانت إسرافاً أيضاً: ٣٠٠ وثيقة في **كل** اتصال وانقطاع، ولو
    // كان صاحبها بلا صديق واحد.
    //
    // و`:runQuery` مع `ARRAY_CONTAINS` يعيد وثائق هذا المستخدم وحدها، كلها
    // بلا سقف صفحات — فالتغطية كاملة والكلفة بحجم علاقاته لا بحجم التطبيق.
    const relationships = await queryFirestoreDocuments(this.env, {
      from: [{ collectionId: 'friendships' }],
      where: {
        fieldFilter: {
          field: { fieldPath: 'participants' },
          op: 'ARRAY_CONTAINS',
          value: { stringValue: userId },
        },
      },
    });
    if (!relationships.configured || !relationships.ok) return;
    const writes = relationships.documents
      .filter((document) => isAcceptedRelationship(document, userId))
      .map((document) => ({
        update: {
          name: document.name,
          fields: {
            profiles: mapValue({
              [userId]: mapValue({
                presence: stringValue(presence),
                presenceUpdatedAt: timestampValue(new Date().toISOString()),
                // الغرفة تُنشر مع الحضور: شاشة الأصدقاء تقرأ هذه النسخة، ولو
                // غابت الغرفة لبقيت تعرض «في الرئيسية» أو غرفة قديمة.
                activeRoomId: stringValue(activeRoomId),
              }),
            }),
          },
        },
        updateMask: {
          fieldPaths: [
            `profiles.${userId}.presence`,
            `profiles.${userId}.presenceUpdatedAt`,
            `profiles.${userId}.activeRoomId`,
          ],
        },
      }));
    // **الدفعات ليست تجميلاً:** `:commit` يرفض أكثر من ٥٠٠ عملية في النداء
    // الواحد (والحدّ العملي ٥٠٠ مع هامش للأمانة)، ومستخدم له ٦٠٠ صديق كان
    // يُفشل النداء كله فلا يُحدَّث أي صديق. والحدّ ٤٥٠ يترك مجالاً لعملية
    // إضافية ولا يقترب من السقف.
    for (let start = 0; start < writes.length; start += PRESENCE_WRITE_BATCH_SIZE) {
      await commitFirestoreWrites(
        this.env,
        writes.slice(start, start + PRESENCE_WRITE_BATCH_SIZE),
      );
    }
  }

  async publishAccountPresence(userId, presence, activeRoomId) {
    await commitFirestoreWrites(this.env, [{
      update: {
        name: firestoreDocumentName(this.env, `users/${userId}`),
        fields: {
          presence: stringValue(presence),
          presenceUpdatedAt: timestampValue(new Date().toISOString()),
          activeRoomId: stringValue(activeRoomId),
        },
      },
      updateMask: {
        fieldPaths: ['presence', 'presenceUpdatedAt', 'activeRoomId'],
      },
    }]);
  }
}

function isAcceptedRelationship(document, userId) {
  const fields = document.fields || {};
  const participants = fields.participants?.arrayValue?.values || [];
  return fields.status?.stringValue === 'accepted' && participants.some(
    (entry) => entry?.stringValue === userId,
  );
}

function isDocumentId(value) {
  return /^[A-Za-z0-9_-]{1,128}$/.test(value);
}

function stringValue(value) { return { stringValue: String(value) }; }
function timestampValue(value) { return { timestampValue: value }; }
function mapValue(fields) { return { mapValue: { fields } }; }

function json(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json; charset=utf-8' },
  });
}
