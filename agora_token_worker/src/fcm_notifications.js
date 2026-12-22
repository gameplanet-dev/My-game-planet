import {
  deleteFirestoreDocument,
  listFirestoreDocuments,
  readFirestoreDocument,
  serviceAccountAccessToken,
} from './firestore_admin.js';

const copy = {
  arabic: {
    directMessage: ['رسالة خاصة جديدة', 'لديك رسالة خاصة جديدة في GamePlanet.'],
    roomInvitation: ['دعوة غرفة جديدة', 'لديك دعوة جديدة إلى غرفة في GamePlanet.'],
    roomMessage: ['رسالة جديدة في الغرفة', 'لديك رسالة جديدة في غرفة GamePlanet.'],
    friendRequest: ['طلب صداقة جديد', 'لديك طلب صداقة جديد في GamePlanet.'],
    ticketReply: ['ردّ من الإدارة', 'ردّت الإدارة على تذكرتك في GamePlanet.'],
    roomMoveOffer: ['انتقال إلى لعبة أخرى', 'يدعوك لاعب للانتقال إلى لعبة أخرى في GamePlanet.'],
  },
  english: {
    directMessage: ['New private message', 'You have a new private message in GamePlanet.'],
    roomInvitation: ['New room invitation', 'You have a new invitation to a GamePlanet room.'],
    roomMessage: ['New room message', 'You have a new message in a GamePlanet room.'],
    friendRequest: ['New friend request', 'You have a new friend request in GamePlanet.'],
    ticketReply: ['Reply from support', 'Support replied to your ticket in GamePlanet.'],
    roomMoveOffer: ['Moving to another game', 'A player invites you to move to another game in GamePlanet.'],
  },
  french: {
    directMessage: ['Nouveau message privé', 'Vous avez un nouveau message privé dans GamePlanet.'],
    roomInvitation: ['Nouvelle invitation à une salle', 'Vous avez une nouvelle invitation à une salle GamePlanet.'],
    roomMessage: ['Nouveau message de salle', 'Vous avez un nouveau message dans une salle GamePlanet.'],
    friendRequest: ['Nouvelle demande d\'ami', 'Vous avez une nouvelle demande d\'ami dans GamePlanet.'],
    ticketReply: ['Réponse du support', 'Le support a répondu à votre ticket dans GamePlanet.'],
    roomMoveOffer: ['Passage à un autre jeu', 'Un joueur vous invite à passer à un autre jeu dans GamePlanet.'],
  },
  spanish: {
    directMessage: ['Mensaje privado nuevo', 'Tienes un mensaje privado nuevo en GamePlanet.'],
    roomInvitation: ['Nueva invitación a sala', 'Tienes una nueva invitación a una sala de GamePlanet.'],
    roomMessage: ['Mensaje nuevo en sala', 'Tienes un mensaje nuevo en una sala de GamePlanet.'],
    friendRequest: ['Nueva solicitud de amistad', 'Tienes una nueva solicitud de amistad en GamePlanet.'],
    ticketReply: ['Respuesta del soporte', 'El soporte ha respondido a tu incidencia en GamePlanet.'],
    roomMoveOffer: ['Cambio a otro juego', 'Un jugador te invita a pasar a otro juego en GamePlanet.'],
  },
};

/// يرسل محتوى الرسالة الذي كتبه المستخدم نفسه، مع عدم إرسال كلمات المرور
/// أو البيانات الإدارية، ويستخدم قناة Android ذات صوت النظام.
export async function deliverMaintenanceBroadcast(env, event = {}) {
  const accessToken = await serviceAccountAccessToken(env);
  if (!accessToken) return { ok: false, reason: 'not_configured' };
  const title = event.title || (event.type === 'maintenance_notice' ? 'تنبيه صيانة — GamePlanet' : 'صيانة GamePlanet');
  const body = event.body || (event.type === 'maintenance_notice'
    ? 'تنبيه صيانة من إدارة التطبيق.'
    : 'سيتم تحديث الخادم. يرجى الخروج من التطبيق الآن.');
  const notificationType = event.type || 'maintenance';
  const response = await fetch(
    `https://fcm.googleapis.com/v1/projects/${env.FIREBASE_PROJECT_ID}/messages:send`,
    {
      method: 'POST',
      headers: {
        Authorization: `Bearer ${accessToken}`,
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: JSON.stringify({
        message: {
          topic: 'gameplanet_maintenance',
          notification: {
            title,
            body,
          },
          data: {
            type: notificationType,
            action: notificationType === 'maintenance_notice' ? 'notice' : 'restart_required',
            title,
            message: body,
          },
          android: {
            priority: 'HIGH',
            notification: {
              channel_id: 'gameplanet_maintenance',
              sound: 'maintenance_started',
              default_sound: false,
              notification_priority: 'PRIORITY_MAX',
            },
          },
        },
      }),
    },
  );
  return { ok: response.ok, reason: response.ok ? 'broadcast_sent' : 'broadcast_failed' };
}

export async function deliverFcmNotification(env, event) {
  const recipientIds = Array.isArray(event.recipientIds)
    ? [...new Set(event.recipientIds.filter((id) => typeof id === 'string' && id))]
    : typeof event.recipientId === 'string' && event.recipientId
    ? [event.recipientId]
    : [];
  if (recipientIds.length === 0) return { ok: true, reason: 'no_recipient' };

  const accessToken = await serviceAccountAccessToken(env);
  if (!accessToken) return { ok: false, reason: 'not_configured' };

  const results = await Promise.allSettled(
    recipientIds.map((recipientId) =>
      deliverToRecipient(env, accessToken, recipientId, event),
    ),
  );

  let retryableFailure = false;
  let unconfigured = false;
  for (const outcome of results) {
    if (outcome.status === 'rejected') {
      retryableFailure = true;
    } else {
      if (!outcome.value.configured) unconfigured = true;
      if (outcome.value.retryable) retryableFailure = true;
    }
  }

  if (unconfigured) return { ok: false, reason: 'not_configured' };
  return retryableFailure
    ? { ok: false, reason: 'delivery_failed' }
    : { ok: true, reason: 'delivered_or_disabled' };
}

async function deliverToRecipient(env, accessToken, recipientId, event) {
  const devices = await listFirestoreDocuments(
    env,
    `users/${recipientId}/privateDevices`,
  );
  if (!devices.configured) return { configured: false, ok: false };
  if (!devices.ok) return { configured: true, ok: false, retryable: true };

  // v12 (خيار «إظهار نص الرسالة في الإشعارات»): **مطفأ افتراضياً.**
  // لا يظهر نص الرسالة في الإشعار المرئي (شاشة القفل) إلا إن كان
  // `users/{id}.showMessageTextInNotifications === true` بعينه؛ وأي قراءة
  // فاشلة أو حقل غائب تعني «مطفأ» — الخصوصية تُشترط لا تُفترض.
  // **حمولة `data` لا تتغيّر:** التطبيق المفتوح يقرأ `messageBody` منها ليُعلنه
  // صوتياً لقارئ الشاشة، وهي لا تظهر على شاشة القفل.
  let showMessageText = false;
  try {
    const profile = await readFirestoreDocument(env, `users/${recipientId}`);
    showMessageText = profile?.ok === true &&
      profile.data?.fields?.showMessageTextInNotifications?.booleanValue === true;
  } catch (_) {
    showMessageText = false;
  }

  let retryableFailure = false;
  const sendTasks = devices.documents.map(async (document) => {
    const token = document.fields?.token?.stringValue;
    const language = document.fields?.language?.stringValue;
    if (typeof token !== 'string' || token.length === 0) return;
    const selectedCopy = copy[language] ?? copy.arabic;
    const [title, genericBody] = selectedCopy[event.type] ?? selectedCopy.directMessage;
    const sender = typeof event.data?.senderDisplayName === 'string'
      ? event.data.senderDisplayName.trim()
      : '';
    const messageBody = typeof event.data?.messageBody === 'string'
      ? event.data.messageBody.trim()
      : '';
    const roomName = typeof event.data?.roomName === 'string'
      ? event.data.roomName.trim()
      : '';
    let body = genericBody;
    if (event.type === 'friendRequest') {
      if (sender) {
        if (language === 'english') body = `${sender} sent you a friend request.`;
        else if (language === 'french') body = `${sender} vous a envoyé une demande d'ami.`;
        else if (language === 'spanish') body = `${sender} te ha enviado una solicitud de amistad.`;
        else body = `${sender} أرسل لك طلب صداقة.`;
      }
    } else if (event.type === 'ticketReply') {
      // نذكر **موضوع التذكرة** لا نص الرد: الإشعار يظهر على شاشة القفل بلا
      // قفل، ونص رد قد يحمل تفاصيل لا تصلح للعرض العلني. والموضوع مكتوب
      // بيد صاحب التذكرة نفسه فهو آمن، ويكفي ليعرف عن أيّ بلاغ الرَّد.
      const ticketSubject = typeof event.data?.ticketSubject === 'string'
        ? event.data.ticketSubject.trim()
        : '';
      if (ticketSubject) {
        if (language === 'english') body = `Support replied to your ticket: ${ticketSubject}`;
        else if (language === 'french') body = `Le support a répondu à votre ticket : ${ticketSubject}`;
        else if (language === 'spanish') body = `El soporte respondió a tu incidencia: ${ticketSubject}`;
        else body = `ردّت الإدارة على تذكرتك: ${ticketSubject}`;
      }
    } else if (event.type === 'roomMoveOffer') {
      // **الاسم واللعبة لا الصيغة العامة:** «يدعوك لاعب» لا تقول من ولا إلى
      // أين، فيضغط المستخدم ليعرف — والإشعار مهمته أن يُغني عن الفتح لا أن
      // يفرضه. والاسمان مكتوبان بيد أصحابهما (اسم المبادر واسم الغرفة).
      const initiator = typeof event.data?.initiatorName === 'string'
        ? event.data.initiatorName.trim()
        : '';
      const targetName = typeof event.data?.targetRoomName === 'string'
        ? event.data.targetRoomName.trim()
        : '';
      if (initiator && targetName) {
        if (language === 'english') body = `${initiator} is moving to ${targetName}. Move with them?`;
        else if (language === 'french') body = `${initiator} passe à ${targetName}. Le suivre ?`;
        else if (language === 'spanish') body = `${initiator} pasa a ${targetName}. ¿Ir con él?`;
        else body = `${initiator} ينتقل إلى ${targetName}. هل تنتقل معه؟`;
      }
    } else if (messageBody && showMessageText) {
      body = event.type === 'roomMessage'
        ? `${roomName ? `${roomName}: ` : ''}${sender ? `${sender}: ` : ''}${messageBody}`
        : `${sender ? `${sender}: ` : ''}${messageBody}`;
    }

    const messagePayload = event.dataOnly === true
      ? {
          token,
          data: sanitizeDataPayload({
            ...event.data,
            recipientLanguage: typeof language === 'string' && language ? language : 'arabic',
          }),
          android: {
            priority: 'HIGH',
          },
        }
      : {
          token,
          notification: {
            title,
            body,
          },
          data: sanitizeDataPayload(event.data),
          android: {
            priority: 'HIGH',
            notification: {
              channel_id: 'gameplanet_messages',
              sound: 'default',
              default_sound: true,
              notification_priority: 'PRIORITY_HIGH',
            },
          },
        };

    const sendResponse = await fetch(
      `https://fcm.googleapis.com/v1/projects/${env.FIREBASE_PROJECT_ID}/messages:send`,
      {
        method: 'POST',
        headers: {
          Authorization: `Bearer ${accessToken}`,
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: JSON.stringify({
          message: messagePayload,
        }),
      },
    );
    if (sendResponse.ok) {
      console.log('fcm_delivery_success', JSON.stringify({
        recipientId,
        tokenPrefix: token.substring(0, 10),
        type: event.type,
      }));
      return;
    }
    const failure = await sendResponse.json().catch(() => ({}));
    const reason = JSON.stringify(failure).toUpperCase();
    console.warn('fcm_delivery_error', JSON.stringify({
      recipientId,
      tokenPrefix: token.substring(0, 10),
      type: event.type,
      reason,
    }));
    const documentPath = firestoreDocumentPath(document.name);
    if (
      reason.includes('UNREGISTERED') ||
      reason.includes('NOT_FOUND') ||
      reason.includes('REGISTRATION-TOKEN-NOT-REGISTERED')
    ) {
      if (documentPath) await deleteFirestoreDocument(env, documentPath);
      return;
    }
    retryableFailure = true;
  });

  await Promise.allSettled(sendTasks);
  return { configured: true, ok: !retryableFailure, retryable: retryableFailure };
}

function firestoreDocumentPath(name) {
  const marker = '/documents/';
  const index = typeof name === 'string' ? name.indexOf(marker) : -1;
  return index >= 0 ? name.slice(index + marker.length) : null;
}

function sanitizeDataPayload(data) {
  if (!data || typeof data !== 'object') return {};
  const clean = {};
  for (const [key, value] of Object.entries(data)) {
    if (value !== undefined && value !== null) {
      clean[String(key)] = String(value);
    }
  }
  return clean;
}
