import {
  commitFirestoreWrites,
  firestoreDocumentName,
  listFirestoreDocuments,
  readFirestoreDocument,
} from './firestore_admin.js';
import {
  computePreviewOverrideForUser,
  isDeletedForUser,
  planConversationCleanup,
  newestSurvivors,
  survivorSummary,
} from './conversation_cleanup.js';
import { blockExpiresAt, resolveBlockDuration } from './block_duration.js';

const CONVERSATION_ACTIONS = new Set([
  'deleteConversation',
  'deleteVoiceMessages',
  'deleteTextMessages',
  'deleteMessagesForBoth',
  'deleteMessagesForMe',
]);

/// يغيّر العلاقة أولاً ثم يحذف المحادثة، حتى لا يستطيع إرسال جديد أن يسبق
/// الحذف. يعتمد uid الموثق من Firebase ولا يقبل هوية الحاظر من جسم الطلب.
export async function moderateSocialConnection(request, env, firebaseUser) {
  let payload;
  try {
    payload = await request.json();
  } catch (_) {
    return { status: 400, body: { error: 'invalid_request' } };
  }
  const action = typeof payload.action === 'string' ? payload.action : '';
  const otherUserId = typeof payload.otherUserId === 'string'
    ? payload.otherUserId.trim()
    : '';
  if (!['block', 'removeFriend', ...CONVERSATION_ACTIONS].includes(action) ||
      !isDocumentId(otherUserId) || otherUserId === firebaseUser.uid) {
    return { status: 400, body: { error: 'invalid_social_action' } };
  }

  let targetMessageIds = null;
  if (action === 'deleteMessagesForBoth' || action === 'deleteMessagesForMe') {
    targetMessageIds = parseMessageIds(payload.messageIds);
    if (!targetMessageIds) {
      return { status: 400, body: { error: 'invalid_message_ids' } };
    }
  }

  // المدّة تُحلّ **قبل** أي كتابة: طلب بمدة مجهولة يُرَدّ الآن، فلا تبقى
  // علاقة محظورة بوثيقة ناقصة عند فشل لاحق.
  const resolvedDuration = resolveBlockDuration(payload.duration);
  if ((action === 'block') && !resolvedDuration.ok) {
    return { status: 400, body: { error: resolvedDuration.error } };
  }

  const conversationId = socialConversationId(firebaseUser.uid, otherUserId);
  if (CONVERSATION_ACTIONS.has(action)) {
    const conversation = await readFirestoreDocument(
      env,
      `conversations/${conversationId}`,
    );
    if (!conversation.configured) {
      return { status: 503, body: { error: 'firestore_admin_not_configured' } };
    }
    if (conversation.ok) {
      const values = conversation.data.fields?.participants?.arrayValue?.values || [];
      const participants = values
        .map((value) => value.stringValue)
        .filter((value) => typeof value === 'string');
      if (participants.length !== 2 ||
          !participants.includes(firebaseUser.uid) ||
          !participants.includes(otherUserId)) {
        return { status: 403, body: { error: 'conversation_forbidden' } };
      }
    }
    if (action === 'deleteMessagesForBoth' || action === 'deleteMessagesForMe') {
      if (!conversation.ok) return { status: 204, body: null };
      const outcome = action === 'deleteMessagesForBoth'
        ? await deleteSelectedMessagesForBoth(
          env,
          conversation,
          conversationId,
          firebaseUser.uid,
          otherUserId,
          targetMessageIds,
        )
        : await deleteSelectedMessagesForMe(
          env,
          conversation,
          conversationId,
          firebaseUser.uid,
          otherUserId,
          targetMessageIds,
        );
      if (!outcome.configured) {
        return { status: 503, body: { error: 'firestore_admin_not_configured' } };
      }
      if (outcome.forbidden) {
        return { status: 403, body: { error: 'message_not_owned' } };
      }
      if (!outcome.ok) {
        return { status: 502, body: { error: 'conversation_delete_failed' } };
      }
      return { status: 204, body: null };
    }
    const filterType = action === 'deleteVoiceMessages'
      ? 'voice'
      : action === 'deleteTextMessages'
      ? 'text'
      : null;
    const deleted = await deleteConversation(env, conversationId, filterType);
    if (!deleted.configured) {
      return { status: 503, body: { error: 'firestore_admin_not_configured' } };
    }
    if (!deleted.ok) {
      return { status: 502, body: { error: 'conversation_delete_failed' } };
    }
    return { status: 204, body: null };
  }
  const friendshipPath = `friendships/${conversationId}`;
  const friendship = await readFirestoreDocument(env, friendshipPath);
  if (!friendship.configured) {
    return { status: 503, body: { error: 'firestore_admin_not_configured' } };
  }
  let fields = friendship.data?.fields || {};
  const participants = fields.participants?.arrayValue?.values
    ?.map((value) => value.stringValue)
    .filter((value) => typeof value === 'string') || [];
  if (friendship.ok && (participants.length !== 2 ||
      !participants.includes(firebaseUser.uid) ||
      !participants.includes(otherUserId))) {
    return { status: 403, body: { error: 'friendship_forbidden' } };
  }
  if (action === 'removeFriend' &&
      (!friendship.ok || fields.status?.stringValue !== 'accepted')) {
    return { status: 409, body: { error: 'friendship_not_active' } };
  }

  const now = new Date().toISOString();
  // لحظة الانتهاء تُحسب على **ساعة الخادم** لا على مرسل الطلب. والدائم ينتج
  // `null` فلا يُكتب حقل انتهاء أصلاً — وهو ما يجعله دائماً في كل قارئ.
  const blockExpiry = action === 'block'
    ? blockExpiresAt(resolvedDuration.duration, new Date(now))
    : null;
  const blockFields = action === 'block'
    ? {
      blockDuration: stringValue(resolvedDuration.duration),
      ...(blockExpiry ? { blockExpiresAt: timestampValue(blockExpiry.toISOString()) } : {}),
    }
    : {};
  const relationshipWrites = [];
  if (action === 'block' && !friendship.ok) {
    const [blockerProfile, blockedProfile] = await Promise.all([
      readFirestoreDocument(env, `users/${firebaseUser.uid}`),
      readFirestoreDocument(env, `users/${otherUserId}`),
    ]);
    if (!blockerProfile.configured || !blockedProfile.configured) {
      return { status: 503, body: { error: 'firestore_admin_not_configured' } };
    }
    if (!blockerProfile.ok || !blockedProfile.ok) {
      return { status: 404, body: { error: 'user_not_found' } };
    }
    fields = {
      participants: {
        arrayValue: {
          values: [stringValue(firebaseUser.uid), stringValue(otherUserId)],
        },
      },
      requestedBy: stringValue(firebaseUser.uid),
      requestedTo: stringValue(otherUserId),
      profiles: mapValue({
        [firebaseUser.uid]: mapValue(publicProfileFields(blockerProfile.data.fields)),
        [otherUserId]: mapValue(publicProfileFields(blockedProfile.data.fields)),
      }),
      createdAt: timestampValue(now),
      status: stringValue('blocked'),
      blockedBy: stringValue(firebaseUser.uid),
      ...blockFields,
      updatedAt: timestampValue(now),
    };
    relationshipWrites.push({
      update: {
        name: firestoreDocumentName(env, friendshipPath),
        fields,
      },
      currentDocument: { exists: false },
    });
  } else {
    relationshipWrites.push({
      update: {
        name: firestoreDocumentName(env, friendshipPath),
        fields: {
          status: stringValue(action === 'block' ? 'blocked' : 'rejected'),
          ...(action === 'block' ? { blockedBy: stringValue(firebaseUser.uid) } : {
            blockedBy: nullValue(),
          }),
          ...blockFields,
          updatedAt: timestampValue(now),
        },
      },
      updateMask: {
        // الحقول المذكورة هنا وحدها تُلمَس. وحقل الانتهاء يُضاف إلى القناع
        // صراحةً، فحقن مفتاح في `fields` بلا ذكر في القناع **لا يُكتب** —
        // وهذا ما كان يجعل حظراً بمدّة يبدو دائماً بلا سبب ظاهر.
        fieldPaths: action === 'block'
          ? ['status', 'blockedBy', 'blockDuration', 'blockExpiresAt', 'updatedAt']
          : ['status', 'blockedBy', 'updatedAt'],
      },
    });
  }
  relationshipWrites.push(
    {
      delete: firestoreDocumentName(
        env,
        `users/${firebaseUser.uid}/friends/${otherUserId}`,
      ),
    },
    {
      delete: firestoreDocumentName(
        env,
        `users/${otherUserId}/friends/${firebaseUser.uid}`,
      ),
    },
  );
  if (action === 'block') {
    relationshipWrites.push({
      update: {
        name: firestoreDocumentName(
          env,
          `users/${firebaseUser.uid}/blockedUsers/${otherUserId}`,
        ),
        fields: {
          blockedUserId: stringValue(otherUserId),
          blockedAt: timestampValue(now),
          ...blockFields,
        },
      },
      currentDocument: { exists: false },
    });
  }
  const deleted = await deleteConversation(env, conversationId);
  if (!deleted.configured) {
    return { status: 503, body: { error: 'firestore_admin_not_configured' } };
  }
  if (!deleted.ok) {
    return { status: 502, body: { error: 'conversation_delete_failed' } };
  }
  const relationshipCommit = await commitFirestoreWrites(env, relationshipWrites);
  if (!relationshipCommit.configured) {
    return { status: 503, body: { error: 'firestore_admin_not_configured' } };
  }
  if (!relationshipCommit.ok) {
    return { status: 502, body: { error: 'social_action_failed' } };
  }
  return { status: 204, body: null };
}

/// يحذف رسائل المحادثة، ويحذف وثيقتها إذا لم يبقَ فيها رسالة.
///
/// **لماذا حذف الوثيقة جزء من الحذف لا زيادة عليه؟** ظهور الطرف في «الرسائل
/// الخاصة» مصدره استعلام `participants arrayContains(uid)` على وثيقة
/// `conversations/{id}` لا على الرسائل. فوثيقة تبقى بلا رسالة = اسم يبقى في
/// القائمة أبداً برغم حذف كل شيء — وهو العطل المُبلَّغ عنه: «أحذف الكل، أخرج،
/// أعود فأجده هناك».
///
/// **والحذف مشروط بعدّ، لا مطلق:** حذف وثيقة فيها رسالة يُيتّم الرسالة، لأن
/// قاعدة قراءة الرسائل تشترط وجود وثيقة المحادثة (`firestore.rules:604`).
/// والقرار في `planConversationCleanup` — مُختبر هناك بمعزل عن الشبكة.
async function deleteConversation(env, conversationId, filterType = null) {
  const conversationPath = `conversations/${conversationId}`;
  const conversation = await readFirestoreDocument(env, conversationPath);
  if (!conversation.configured) return { configured: false, ok: false };
  if (!conversation.ok) return { configured: true, ok: true };

  // المسار الكامل يقفل المحادثة **قبل** أي حذف: القاعدة (firestore.rules:594)
  // ترفض كل تحديث عميل على محادثة `closed`، فتسقط معاملة الإرسال كاملةً ولا
  // تبقى رسالة بلا وثيقة. والقفل نفسه يُستعمل في المسار المفلتر أدناه عند
  // التحقق من أن الحذف سيُفرّغ المحادثة.
  if (!filterType) {
    const closed = await closeConversation(env, conversationPath);
    if (!closed.configured) return { configured: false, ok: false };
    if (!closed.ok) return { configured: true, ok: false };
  }

  let pageToken = '';
  let survivors = [];
  // **معرّفات المقاطع الصوتية التي حُذفت وثائقها** — تُحذف من المخزن بعد
  // نجاح حذف الوثائق لا قبله. انظر [_deleteVoiceBlobs] لسبب الفصل.
  const voiceBlobIds = [];
  do {
    const messages = await listFirestoreDocuments(
      env,
      `${conversationPath}/messages`,
      pageToken,
    );
    if (!messages.configured) return { configured: false, ok: false };
    if (!messages.ok) return { configured: true, ok: false };
    const filteredDocs = messages.documents.filter((doc) => {
      if (!filterType) return true;
      return filterType === 'voice'
        ? isVoiceMessageDocument(doc)
        : !isVoiceMessageDocument(doc);
    });
    for (const document of filteredDocs) {
      if (!isVoiceMessageDocument(document)) continue;
      const messageId = document.name.split('/').pop();
      if (messageId) voiceBlobIds.push(messageId);
    }
    // الباقي معروف في هذه التمريرة نفسها: كل وثيقة أُدرجت إمّا حُذفت وإمّا
    // بقيت. فنحتفظ بأحدث اثنتين منه لتصحيح المعاينة أدناه — بلا استعلام زائد،
    // وبذاكرة ثابتة (ملخّصان لا آلاف).
    const deletedNames = new Set(filteredDocs.map((document) => document.name));
    survivors = newestSurvivors([
      ...survivors,
      ...messages.documents
        .filter((document) => !deletedNames.has(document.name))
        .map(survivorSummary)
        .filter(Boolean),
    ]);
    const writes = filteredDocs.map((document) => ({
      delete: document.name,
    }));
    const committed = await commitWritesInChunks(env, writes);
    if (!committed.configured) return { configured: false, ok: false };
    if (!committed.ok) return { configured: true, ok: false };
    pageToken = messages.nextPageToken || '';
  } while (pageToken);

  // **المقاطع نفسها تُحذف هنا، بعد أن نجح حذف وثائقها كلها.** والترتيب مقصود:
  // لو حذفنا المقطع أولاً ثم فشل حذف الوثيقة، بقيت رسالة صوتية معطوبة في
  // المحادثة — عطل ظاهر للمستخدم بدل بقاء ملف لا يعرفه أحد.
  await deleteVoiceBlobs(env, voiceBlobIds);

  // العدّ **بعد** الحذف لا قبله: لو فحصنا قبله لأمكن أن تصل رسالة بين الفحص
  // والحذف فتُحذف وثيقة فيها رسالة. الفحص بعده يرى ما وصل في تلك النافذة.
  let remainingMessages = 0;
  if (filterType) {
    const remaining = await countConversationMessages(env, conversationPath);
    if (!remaining.configured) return { configured: false, ok: false };
    if (!remaining.ok) return { configured: true, ok: false };
    remainingMessages = remaining.count;
  }

  const plan = planConversationCleanup({ filterType, remainingMessages });
  if (!plan.deleteDocument) {
    // الوثيقة تبقى ⇒ يجب أن تُصحَّح معاينتها. حذف الرسائل لا يُحدّث
    // `lastMessage`/`recentMessages` (يكتبهما `sendDirectMessage` وحده)،
    // فبدون هذا تبقى القائمة تعرض رسائل محذوفة كآخر ما قيل — وهو عطل من صنف
    // «الميزة التي تبدو مكتملة»: الحذف نجح، والقائمة تكذب.
    const refreshed = await refreshConversationPreview(
      env,
      conversationPath,
      survivors,
    );
    if (!refreshed.configured) return { configured: false, ok: false };
    if (!refreshed.ok) return { configured: true, ok: false };
    return { configured: true, ok: true };
  }

  return finalizeEmptyConversationDelete(env, conversationPath, plan);
}

async function finalizeEmptyConversationDelete(env, conversationPath, plan) {
  if (plan.closeBeforeDelete) {
    const closed = await closeConversation(env, conversationPath);
    if (!closed.configured) return { configured: false, ok: false };
    if (!closed.ok) return { configured: true, ok: false };
  }
  if (plan.recheckAfterClose) {
    // بعد القفل لا تدخل رسالة جديدة (القاعدة ترفض معاملة الإرسال كاملةً)،
    // فإعادة العدّ حاسمة: إن ظهرت رسالة فهي سبقت القفل — وعندها نتخلى عن
    // الحذف ونفتح المحادثة، بدل أن تُيتَّم تلك الرسالة.
    const recheck = await countConversationMessages(env, conversationPath);
    if (!recheck.configured) return { configured: false, ok: false };
    if (!recheck.ok) return { configured: true, ok: false };
    if (recheck.count > 0) {
      const reopened = await reopenConversation(env, conversationPath);
      if (!reopened.configured) return { configured: false, ok: false };
      // **ولا تُصحَّح المعاينة هنا عن قصد.** الرسالة التي سبقت القفل كتبت
      // معاينتها للتوّ (`sendDirectMessage`)، وهي **أحدث** من أي شيء نستطيع
      // حسابه من ملخّصات مرّت **قبل** وصولها. فالتصحيح هنا يستبدل صحيحاً
      // بأقدم منه. والثمن أن معاينة هذه الحالة النادرة قد تُبقي سطراً محذوفاً
      // حتى أول إرسال تالٍ — وهو أرخص من إسقاط أحدث رسالة من المعاينة.
      return { configured: true, ok: reopened.ok };
    }
  }

  const conversationDelete = await commitFirestoreWrites(env, [{
    delete: firestoreDocumentName(env, conversationPath),
  }]);
  if (!conversationDelete.configured) return { configured: false, ok: false };
  if (!conversationDelete.ok) return { configured: true, ok: false };
  return { configured: true, ok: true };
}

async function commitWritesInChunks(env, writes) {
  for (let start = 0; start < writes.length; start += 400) {
    const commit = await commitFirestoreWrites(
      env,
      writes.slice(start, start + 400),
    );
    if (!commit.configured) return { configured: false, ok: false };
    if (!commit.ok) return { configured: true, ok: false };
  }
  return { configured: true, ok: true };
}

async function listAllMessages(env, conversationPath) {
  let pageToken = '';
  const documents = [];
  do {
    const page = await listFirestoreDocuments(
      env,
      `${conversationPath}/messages`,
      pageToken,
    );
    if (!page.configured) return { configured: false, ok: false, documents: [] };
    if (!page.ok) return { configured: true, ok: false, documents: [] };
    documents.push(...page.documents);
    pageToken = page.nextPageToken || '';
  } while (pageToken);
  return { configured: true, ok: true, documents };
}

function parseMessageIds(raw) {
  if (!Array.isArray(raw) || raw.length === 0 || raw.length > 200) {
    return null;
  }
  const seen = new Set();
  for (const item of raw) {
    if (typeof item !== 'string') return null;
    const trimmed = item.trim();
    if (!isDocumentId(trimmed)) return null;
    seen.add(trimmed);
  }
  return seen.size > 0 ? Array.from(seen) : null;
}

/// حذف رسائل مختارة من عند الطرفين: يتحقق أولاً من ملكية المرسل لكل رسالة
/// مستهدفة قبل أي حذف، ثم يحذف الوثائق والمقاطع الصوتية ويصحّح المعاينة
/// أو يحذف وثيقة المحادثة إن فرغت.
async function deleteSelectedMessagesForBoth(
  env,
  conversation,
  conversationId,
  uid,
  otherUserId,
  messageIds,
) {
  const conversationPath = `conversations/${conversationId}`;
  const listed = await listAllMessages(env, conversationPath);
  if (!listed.configured) return { configured: false, ok: false };
  if (!listed.ok) return { configured: true, ok: false };

  const targetSet = new Set(messageIds);
  const targetDocs = [];
  const remainingDocs = [];
  for (const doc of listed.documents) {
    const id = doc.name.split('/').pop();
    if (targetSet.has(id)) {
      targetDocs.push(doc);
    } else {
      remainingDocs.push(doc);
    }
  }
  if (targetDocs.some((doc) => doc.fields?.senderId?.stringValue !== uid)) {
    return { configured: true, ok: false, forbidden: true };
  }
  if (targetDocs.length === 0) {
    return { configured: true, ok: true };
  }

  const voiceBlobIds = [];
  let deletedUnreadForOther = 0;
  for (const doc of targetDocs) {
    if (!doc.fields?.readAt?.timestampValue && !isDeletedForUser(doc, otherUserId)) {
      deletedUnreadForOther += 1;
    }
    if (isVoiceMessageDocument(doc)) {
      const id = doc.name.split('/').pop();
      if (id) voiceBlobIds.push(id);
    }
  }

  const writes = targetDocs.map((doc) => ({ delete: doc.name }));
  const committed = await commitWritesInChunks(env, writes);
  if (!committed.configured) return { configured: false, ok: false };
  if (!committed.ok) return { configured: true, ok: false };

  await deleteVoiceBlobs(env, voiceBlobIds);

  const remaining = await countConversationMessages(env, conversationPath);
  if (!remaining.configured) return { configured: false, ok: false };
  if (!remaining.ok) return { configured: true, ok: false };

  const plan = planConversationCleanup({
    filterType: 'selected',
    remainingMessages: remaining.count,
  });
  if (plan.deleteDocument) {
    return finalizeEmptyConversationDelete(env, conversationPath, plan);
  }

  const refreshed = await refreshSelectedConversationState(env, {
    conversation,
    conversationPath,
    remainingDocs,
    participants: [uid, otherUserId],
    updateSharedPreview: true,
    unreadDeltas: { [otherUserId]: deletedUnreadForOther },
  });
  if (!refreshed.configured) return { configured: false, ok: false };
  if (!refreshed.ok) return { configured: true, ok: false };
  return { configured: true, ok: true };
}

/// حذف رسائل مختارة «من عندي فقط»: يعلّم `deletedFor.<uid> = true`، وإذا
/// حذفها الطرفان معاً تُحذف الوثيقة ومقطعها الصوتي نهائياً.
async function deleteSelectedMessagesForMe(
  env,
  conversation,
  conversationId,
  uid,
  otherUserId,
  messageIds,
) {
  const conversationPath = `conversations/${conversationId}`;
  const listed = await listAllMessages(env, conversationPath);
  if (!listed.configured) return { configured: false, ok: false };
  if (!listed.ok) return { configured: true, ok: false };

  const targetSet = new Set(messageIds);
  const writes = [];
  const voiceBlobIds = [];
  const remainingDocs = [];
  let physicallyDeletedCount = 0;
  let deletedUnreadForMe = 0;
  let touchedAny = false;

  for (const doc of listed.documents) {
    const id = doc.name.split('/').pop();
    if (!targetSet.has(id)) {
      remainingDocs.push(doc);
      continue;
    }
    touchedAny = true;
    const existingDeletedFor = doc.fields?.deletedFor?.mapValue?.fields || {};
    const wasDeletedForMe = existingDeletedFor[uid]?.booleanValue === true;
    if (
      !wasDeletedForMe &&
      doc.fields?.senderId?.stringValue !== uid &&
      !doc.fields?.readAt?.timestampValue
    ) {
      deletedUnreadForMe += 1;
    }
    const mergedDeletedFor = {
      ...existingDeletedFor,
      [uid]: booleanValue(true),
    };
    const deletedByBoth = [uid, otherUserId].every(
      (participant) => mergedDeletedFor[participant]?.booleanValue === true,
    );
    if (deletedByBoth) {
      writes.push({ delete: doc.name });
      physicallyDeletedCount += 1;
      if (isVoiceMessageDocument(doc) && id) {
        voiceBlobIds.push(id);
      }
    } else {
      const updatedFields = {
        ...(doc.fields || {}),
        deletedFor: mapValue(mergedDeletedFor),
      };
      writes.push({
        update: {
          name: doc.name,
          fields: { deletedFor: mapValue(mergedDeletedFor) },
        },
        updateMask: { fieldPaths: ['deletedFor'] },
      });
      remainingDocs.push({ ...doc, fields: updatedFields });
    }
  }

  if (!touchedAny) {
    return { configured: true, ok: true };
  }

  const committed = await commitWritesInChunks(env, writes);
  if (!committed.configured) return { configured: false, ok: false };
  if (!committed.ok) return { configured: true, ok: false };

  await deleteVoiceBlobs(env, voiceBlobIds);

  if (remainingDocs.length === 0) {
    const remaining = await countConversationMessages(env, conversationPath);
    if (!remaining.configured) return { configured: false, ok: false };
    if (!remaining.ok) return { configured: true, ok: false };
    const plan = planConversationCleanup({
      filterType: 'selected',
      remainingMessages: remaining.count,
    });
    if (plan.deleteDocument) {
      return finalizeEmptyConversationDelete(env, conversationPath, plan);
    }
  }

  const refreshed = await refreshSelectedConversationState(env, {
    conversation,
    conversationPath,
    remainingDocs,
    participants: [uid, otherUserId],
    updateSharedPreview: physicallyDeletedCount > 0,
    unreadDeltas: { [uid]: deletedUnreadForMe },
    forceAsOfUid: uid,
  });
  if (!refreshed.configured) return { configured: false, ok: false };
  if (!refreshed.ok) return { configured: true, ok: false };
  return { configured: true, ok: true };
}

function previewEntryValue(entry) {
  return mapValue({
    body: stringValue(entry.body),
    senderId: stringValue(entry.senderId),
    ...(entry.sentAt ? { sentAt: timestampValue(entry.sentAt) } : {}),
  });
}

async function refreshSelectedConversationState(
  env,
  {
    conversation,
    conversationPath,
    remainingDocs,
    participants,
    updateSharedPreview,
    unreadDeltas = {},
    forceAsOfUid = null,
  },
) {
  const existingFields = conversation?.data?.fields || {};
  const sharedEntries = existingFields.recentMessages?.arrayValue?.values || [];
  const existingSharedHeadSentAt =
    sharedEntries[0]?.mapValue?.fields?.sentAt?.timestampValue || null;
  const survivors = newestSurvivors(
    remainingDocs.map(survivorSummary).filter(Boolean),
  );
  const sharedHeadSentAt = updateSharedPreview
    ? (survivors[0]?.sentAt || '1970-01-01T00:00:00.000Z')
    : (existingSharedHeadSentAt || survivors[0]?.sentAt || '1970-01-01T00:00:00.000Z');
  const existingOverrides = existingFields.previewOverridesFor?.mapValue?.fields || {};
  const nextOverrides = {};

  for (const participant of participants) {
    const existingEntry = existingOverrides[participant]?.mapValue?.fields;
    const existingAsOf = existingEntry?.asOf?.timestampValue || null;
    const baseAsOf =
      participant === forceAsOfUid
        ? sharedHeadSentAt
        : existingAsOf || sharedHeadSentAt;
    const override = computePreviewOverrideForUser(remainingDocs, participant, {
      asOf: baseAsOf,
    });
    if (!override) continue;
    const effectiveAsOf =
      updateSharedPreview || (override.hiddenAll && participant !== forceAsOfUid)
        ? sharedHeadSentAt
        : override.asOf;
    nextOverrides[participant] = mapValue({
      asOf: timestampValue(effectiveAsOf),
      hiddenAll: booleanValue(override.hiddenAll),
      lastMessage: stringValue(override.lastMessage),
      recentMessages: {
        arrayValue: {
          values: override.recentMessages.map(previewEntryValue),
        },
      },
    });
  }

  const existingUnread = existingFields.unreadFor?.mapValue?.fields || {};
  const nextUnread = {};
  for (const participant of participants) {
    const rawCurrent = Number(existingUnread[participant]?.integerValue || 0);
    const current = Number.isFinite(rawCurrent) ? rawCurrent : 0;
    const delta = unreadDeltas[participant] || 0;
    nextUnread[participant] = integerValue(Math.max(0, current - delta));
  }

  const updateFields = {
    previewOverridesFor: mapValue(nextOverrides),
    unreadFor: mapValue(nextUnread),
  };
  const fieldPaths = ['previewOverridesFor', 'unreadFor'];

  if (updateSharedPreview) {
    updateFields.lastMessage = stringValue(
      survivors.length > 0 ? survivors[0].body : '',
    );
    updateFields.recentMessages = {
      arrayValue: { values: survivors.map(previewEntryValue) },
    };
    fieldPaths.push('lastMessage', 'recentMessages');
  }

  return commitFirestoreWrites(env, [{
    update: {
      name: firestoreDocumentName(env, conversationPath),
      fields: updateFields,
    },
    updateMask: { fieldPaths },
  }]);
}

/// `closed: true` تُخرج المحادثة من قراءة وكتابة العميل كلتيهما (rules:582/594)
/// وتُبقيها مقروءة للـAdmin SDK — وهو ما يجعلها حارساً لا حجباً.
async function closeConversation(env, conversationPath) {
  return commitFirestoreWrites(env, [{
    update: {
      name: firestoreDocumentName(env, conversationPath),
      fields: { closed: booleanValue(true) },
    },
    updateMask: { fieldPaths: ['closed'] },
  }]);
}

/// يُعيد الفتح بعد إغلاق لم يُتبعه حذف (رسالة سبقت القفل). تركه مغلقاً يُجمّد
/// المحادثة على الطرفين إلى الأبد — أسوأ من العطل الذي جاء القفل يمنعه.
async function reopenConversation(env, conversationPath) {
  return commitFirestoreWrites(env, [{
    update: {
      name: firestoreDocumentName(env, conversationPath),
      fields: { closed: booleanValue(false) },
    },
    updateMask: { fieldPaths: ['closed'] },
  }]);
}

/// عدّ ما بقي في المحادثة. صفحة واحدة تكفي للحكم على «هل بقي شيء»: صفحة فارغة
/// = لا شيء. وقراءة ٣٠٠ وثيقة أرخص من المرور على كل الصفحات لعدّ دقيق لا نحتاجه.
async function countConversationMessages(env, conversationPath) {
  const page = await listFirestoreDocuments(env, `${conversationPath}/messages`, '');
  if (!page.configured) return { configured: false, ok: false, count: 0 };
  if (!page.ok) return { configured: true, ok: false, count: 0 };
  return { configured: true, ok: true, count: page.documents.length };
}

/// يُصحّح `lastMessage` و`recentMessages` على الوثيقة الباقية بعد حذف رسائل.
///
/// ولا يُلمس غيرهما: القناع يُبقي `participants` و`unreadFor` و`closed` كما هي.
/// و`sentAt` يُكتب **طابعاً زمنياً** لا نصّاً، لأن قارئ العميل
/// (`ConversationPreview.listFrom`) يقبل `Timestamp` أو `DateTime` ويسقط غيرهما
/// إلى `null` — فيضيع الوقت بلا أن يظهر خطأ.
///
/// **وحدّ معروف ومقصود:** الملخّصات مأخوذة من تمريرة الحذف، فرسالة تصل **بين**
/// التمريرة والكتابة لا تدخل الحساب، وتصير المعاينة سطراً أقدم من الواقع حتى
/// أول إرسال تالٍ. والبديل (قراءة إضافية لكل محادثة عند كل حذف) ثمنه قراءة
/// دائمة لعطل نادر يُصلح نفسه بنفسه.
async function refreshConversationPreview(env, conversationPath, survivors) {
  const entries = survivors.map((entry) => mapValue({
    body: stringValue(entry.body),
    senderId: stringValue(entry.senderId),
    ...(entry.sentAt ? { sentAt: timestampValue(entry.sentAt) } : {}),
  }));
  return commitFirestoreWrites(env, [{
    update: {
      name: firestoreDocumentName(env, conversationPath),
      fields: {
        lastMessage: stringValue(survivors.length > 0 ? survivors[0].body : ''),
        recentMessages: { arrayValue: { values: entries } },
      },
    },
    updateMask: { fieldPaths: ['lastMessage', 'recentMessages'] },
  }]);
}

/// هل هذه الوثيقة رسالة صوتية؟
///
/// **شرطان لا واحد:** النوع `type: 'voice'` هو الصريح، لكن `audioUrl` موجود
/// يدلّ على مقطع مرفوع حتى لو غاب النوع (رسائل قديمة كُتبت قبل إضافة الحقل).
/// والاعتماد على `type` وحده يترك مقاطع قديمة في المخزن أبداً.
function isVoiceMessageDocument(document) {
  return document.fields?.type?.stringValue === 'voice' ||
    (typeof document.fields?.audioUrl?.stringValue === 'string' &&
      document.fields.audioUrl.stringValue.length > 0);
}

/// يحذف مقاطع الرسائل الصوتية من الكائن الدائم `VOICE_MESSAGES`.
///
/// ── العطل الذي يُغلق: حذف المحادثة كان يترك الصوت سبعة أيام ─────────────
///
/// `deleteConversation` تحذف وثائق الرسائل من Firestore، **ولا تمسّ المقطع
/// الصوتي** في `VOICE_MESSAGES`. و`GET /v1/voice-messages/:id` **بلا
/// مصادقة** (المعرّف عشوائي، وهو ما يعتمد عليه)، فمن حفظ الرابط يستطيع
/// سماع محادثة حُذفت — لا سبع سنوات بل سبعة أيام، وهي مدة كافية.
///
/// **والحذف بلا مصادقة هنا مقصود:** الكائن الداخلي لا يُنادى إلا من الخادم
/// نفسه (`index.js` يوجّه إليه بعد التحقق)، والطلب هنا يأتي من داخل الـWorker
/// لا من شبكة. والمصادقة على طبقة داخلية بلا هوية مستخدم لا تحمي شيئاً.
///
/// **ولا يُفشل حذف المحادثة:** `Promise.allSettled` لا `all`. الوثائق حُذفت
/// بالفعل، وإرجاع فشل الآن يُعلن للمستخدم «تعذّر الحذف» وهو حُذف — والملف
/// التائه ينتهي وحده بانتهاء المهلة.
async function deleteVoiceBlobs(env, messageIds) {
  if (!env.VOICE_MESSAGES || messageIds.length === 0) return;
  const durableId = env.VOICE_MESSAGES.idFromName('global_voice_storage');
  const stub = env.VOICE_MESSAGES.get(durableId);
  await Promise.allSettled(
    messageIds.map((messageId) =>
      stub.fetch(
        new Request(
          `https://voice-messages.internal/voice-messages/${messageId}`,
          { method: 'DELETE' },
        ),
      ),
    ),
  );
}

function socialConversationId(firstUserId, secondUserId) {
  return [firstUserId, secondUserId].sort().join('__');
}

function isDocumentId(value) {
  return /^[A-Za-z0-9_-]{1,128}$/.test(value);
}

function publicProfileFields(fields = {}) {
  return {
    displayName: fields.displayName || stringValue('مستخدم'),
    handle: fields.handle || stringValue(''),
    gender: fields.gender || stringValue('preferNotToSay'),
    // v9: `birthDate` لا يُنسخ إلى وثيقة الصداقة (بيانات خاصة، ولا يعرضها أحد).
    bio: fields.bio || stringValue(''),
    country: fields.country || stringValue(''),
    presence: fields.presence || stringValue('offline'),
    messagePrivacy: fields.messagePrivacy || stringValue('everyone'),
    roomJoinPrivacy: fields.roomJoinPrivacy || stringValue('everyone'),
  };
}

function mapValue(fields) { return { mapValue: { fields } }; }
function stringValue(value) { return { stringValue: value }; }
function timestampValue(value) { return { timestampValue: value }; }
function booleanValue(value) { return { booleanValue: value }; }
function integerValue(value) {
  return { integerValue: String(Math.max(0, Math.trunc(value))) };
}
function nullValue() { return { nullValue: 'NULL_VALUE' }; }
