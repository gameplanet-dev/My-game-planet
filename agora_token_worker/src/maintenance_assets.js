// معالجات حالة التطبيق وبيان الأصول والصيانة.
// استُخرجت من index.js ضمن تقسيم الملفات الكبيرة (بلا تغيير سلوك).

import { response } from './http_helpers.js';
import {
  listFirestoreDocuments,
  patchFirestoreDocument,
  writeFirestoreDocument,
} from './firestore_admin.js';
import { appStatusFor } from './app_status.js';
import { deliverMaintenanceBroadcast } from './fcm_notifications.js';

export async function handleAppStatus(request, env, url) {
  const dynamicConfig = await readMaintenanceConfig(env);
  return response(
    appStatusFor(env, url.searchParams.get('appVersion'), dynamicConfig),
  );
}

export async function handleAssetsManifest(env) {
  return response(await readAssetsManifest(env));
}

export async function handleAssetsControl(request, env) {
  const authorization = request.headers.get('Authorization') || '';
  const suppliedToken = authorization.startsWith('Bearer ')
    ? authorization.slice(7)
    : request.headers.get('X-GamePlanet-Admin-Token') || '';
  if (!env.MAINTENANCE_ADMIN_TOKEN || suppliedToken !== env.MAINTENANCE_ADMIN_TOKEN) {
    return response({ error: 'unauthorized' }, 401);
  }
  if (!env.MAINTENANCE_CONTROL) {
    return response({ error: 'maintenance_control_not_configured' }, 503);
  }
  let input;
  try {
    input = await request.json();
  } catch (_) {
    return response({ error: 'invalid_request' }, 400);
  }
  const manifest = normalizeAssetsManifest(input);
  if (!manifest) return response({ error: 'invalid_assets_manifest' }, 400);
  const id = env.MAINTENANCE_CONTROL.idFromName('global');
  const result = await env.MAINTENANCE_CONTROL.get(id).fetch(
    new Request('https://maintenance.internal/assets', {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(manifest),
    }),
  );
  if (!result.ok) return response({ error: 'assets_manifest_update_failed' }, 502);
  return response({ status: 'updated', manifest });
}

function normalizeAssetsManifest(input) {
  if (!input || typeof input !== 'object') return null;
  const version = typeof input.version === 'string' ? input.version.trim() : '';
  const files = Array.isArray(input.files) ? input.files : null;
  if (!version || !files || files.length > 200) return null;
  const normalized = [];
  for (const file of files) {
    if (!file || typeof file !== 'object') return null;
    const path = typeof file.path === 'string' ? file.path.trim() : '';
    const url = typeof file.url === 'string' ? file.url.trim() : '';
    const sha256 = typeof file.sha256 === 'string' ? file.sha256.trim().toLowerCase() : '';
    const size = Number.isInteger(file.size) ? file.size : 0;
    if (!path.startsWith('assets/') || path.includes('..') ||
        !/^https:\/\//i.test(url) || !/^[a-f0-9]{64}$/.test(sha256) ||
        size < 1 || size > 50 * 1024 * 1024) {
      return null;
    }
    normalized.push({ path, url, sha256, size });
  }
  return { version, files: normalized };
}

async function readAssetsManifest(env) {
  if (!env.MAINTENANCE_CONTROL) return { version: 'assets-1', files: [] };
  try {
    const id = env.MAINTENANCE_CONTROL.idFromName('global');
    const result = await env.MAINTENANCE_CONTROL.get(id).fetch(
      new Request('https://maintenance.internal/assets'),
    );
    if (!result.ok) return { version: 'assets-1', files: [] };
    const data = await result.json();
    return normalizeAssetsManifest(data) || { version: 'assets-1', files: [] };
  } catch (_) {
    return { version: 'assets-1', files: [] };
  }
}

async function syncMaintenanceConfigToFirestore(env, config) {
  const isMessageEmpty = !config.maintenanceMessage || !config.maintenanceMessage.trim();
  const fields = {
    maintenance: { booleanValue: config.maintenance === true },
    maintenanceMessage: { stringValue: config.maintenanceMessage || '' },
    minimumSupportedVersion: { stringValue: config.minimumSupportedVersion || '' },
    latestVersion: { stringValue: config.latestVersion || '' },
    updateUrl: { stringValue: config.updateUrl || '' },
    updateMessage: { stringValue: config.updateMessage || '' },
    updatedAt: { timestampValue: new Date().toISOString() },
  };
  const updateMask = [
    'maintenance',
    'maintenanceMessage',
    'minimumSupportedVersion',
    'latestVersion',
    'updateUrl',
    'updateMessage',
    'updatedAt',
  ];
  if (isMessageEmpty) {
    updateMask.push('broadcastAlert');
  }
  return patchFirestoreDocument(
    env,
    'system/maintenance',
    fields,
    updateMask,
  );
}

async function broadcastMaintenanceNotice(env, { title, message }) {
  const alertId = Date.now().toString();
  const broadcastTitle = title || 'تنبيه صيانة — GamePlanet';
  const broadcastBody = message;

  // 1. Deliver FCM broadcast to topic gameplanet_maintenance
  const sent = await deliverMaintenanceBroadcast(env, {
    title: broadcastTitle,
    body: broadcastBody,
    type: 'maintenance_notice',
  });

  // 2. Patch Firestore system/maintenance with broadcastAlert
  await patchFirestoreDocument(
    env,
    'system/maintenance',
    {
      broadcastAlert: {
        mapValue: {
          fields: {
            id: { stringValue: alertId },
            title: { stringValue: broadcastTitle },
            message: { stringValue: broadcastBody },
            createdAt: { timestampValue: new Date().toISOString() },
          },
        },
      },
      maintenanceMessage: { stringValue: broadcastBody },
      updatedAt: { timestampValue: new Date().toISOString() },
    },
    ['broadcastAlert', 'maintenanceMessage', 'updatedAt'],
  );

  // 3. Post system notice into active rooms in Firestore
  try {
    const roomsRes = await listFirestoreDocuments(env, 'rooms');
    if (roomsRes.ok && Array.isArray(roomsRes.documents)) {
      for (const roomDoc of roomsRes.documents) {
        const roomDocPath = roomDoc.name.split('/documents/')[1];
        if (roomDocPath) {
          const msgId = `msg_${Date.now()}_system`;
          await writeFirestoreDocument(env, `${roomDocPath}/messages/${msgId}`, {
            senderId: { stringValue: 'system_admin' },
            senderDisplayName: { stringValue: 'إدارة GamePlanet' },
            body: { stringValue: `📢 تنبيه صيانة: ${broadcastBody}` },
            createdAt: { timestampValue: new Date().toISOString() },
          });
        }
      }
    }
  } catch (roomErr) {
    console.error('Failed to post broadcast to active rooms:', roomErr);
  }

  return { alertId, sentReason: sent.reason };
}

export async function handleMaintenanceControl(request, env, verifyFirebaseUser) {
  let isAuthorized = false;
  const authorization = request.headers.get('Authorization') || '';
  const suppliedToken = authorization.startsWith('Bearer ')
    ? authorization.slice(7)
    : request.headers.get('X-GamePlanet-Admin-Token') || '';
  
  if (env.MAINTENANCE_ADMIN_TOKEN && suppliedToken === env.MAINTENANCE_ADMIN_TOKEN) {
    isAuthorized = true;
  } else {
    const firebaseUser = await verifyFirebaseUser(request, env);
    // حدّ المعدل كان يمرّ من هنا أيضاً: `firebaseUser.isAdmin` تكون `undefined`
    // فيبقى `isAuthorized` خطأً ويُرفض الطلب بـ401 — لكن الرفض «هوية غير صالحة»
    // لا «تجاوز حد» فيضيع سبب المنع. والفحص الصريح يعيد 429 الصحيحة.
    if (firebaseUser?.rateLimited) {
      return response({ error: 'rate_limited' }, 429);
    }
    if (firebaseUser && firebaseUser.uid && firebaseUser.isAdmin) {
      isAuthorized = true;
    }
  }

  if (!isAuthorized) {
    return response({ error: 'unauthorized' }, 401);
  }

  if (!env.MAINTENANCE_CONTROL) {
    return response({ error: 'maintenance_control_not_configured' }, 503);
  }

  if (request.method === 'GET') {
    const currentConfig = await readMaintenanceConfig(env);
    return response({ status: 'success', config: currentConfig });
  }

  let input;
  try {
    input = await request.json();
  } catch (_) {
    return response({ error: 'invalid_request' }, 400);
  }

  // Handle dedicated broadcast notice action
  if (input.action === 'broadcast_notice') {
    const message = (typeof input.noticeMessage === 'string' && input.noticeMessage.trim())
      ? input.noticeMessage.trim()
      : (typeof input.maintenanceMessage === 'string' ? input.maintenanceMessage.trim() : '');
    if (!message) {
      return response({ error: 'message_required' }, 400);
    }
    const title = (typeof input.noticeTitle === 'string' && input.noticeTitle.trim())
      ? input.noticeTitle.trim()
      : 'تنبيه صيانة — GamePlanet';
    const res = await broadcastMaintenanceNotice(env, { title, message });
    return response({ status: 'broadcast_sent', alertId: res.alertId, notification: res.sentReason });
  }

  const previousConfig = await readMaintenanceConfig(env);
  const config = {
    maintenance: input.maintenance === true,
    minimumSupportedVersion: typeof input.minimumSupportedVersion === 'string'
      ? input.minimumSupportedVersion.trim()
      : '',
    latestVersion: typeof input.latestVersion === 'string'
      ? input.latestVersion.trim()
      : '',
    updateUrl: typeof input.updateUrl === 'string' ? input.updateUrl.trim() : '',
    maintenanceMessage: typeof input.maintenanceMessage === 'string'
      ? input.maintenanceMessage.trim()
      : '',
    updateMessage: typeof input.updateMessage === 'string'
      ? input.updateMessage.trim()
      : '',
  };
  const id = env.MAINTENANCE_CONTROL.idFromName('global');
  if (!config.maintenanceMessage) {
    try {
      await env.MAINTENANCE_CONTROL.get(id).fetch(
        new Request('https://maintenance.internal/alert', { method: 'DELETE' }),
      );
    } catch (_) {}
  }
  const result = await env.MAINTENANCE_CONTROL.get(id).fetch(
    new Request('https://maintenance.internal/config', {
      method: 'PUT',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(config),
    }),
  );
  if (!result.ok) return response({ error: 'maintenance_control_failed' }, 502);

  // Sync state to Firestore in real-time
  await syncMaintenanceConfigToFirestore(env, config);

  let notification = 'not_needed';
  if (config.maintenance && previousConfig.maintenance !== true) {
    const sent = await deliverMaintenanceBroadcast(env, {
      title: 'صيانة GamePlanet',
      body: config.maintenanceMessage || undefined,
      type: 'maintenance',
    });
    notification = sent.reason;
  } else if (!config.maintenance && (input.broadcastNotice === true || (config.maintenanceMessage && config.maintenanceMessage !== previousConfig.maintenanceMessage && input.broadcastNotice !== false))) {
    if (config.maintenanceMessage) {
      const res = await broadcastMaintenanceNotice(env, {
        title: input.noticeTitle || 'تنبيه صيانة — GamePlanet',
        message: config.maintenanceMessage,
      });
      notification = res.sentReason;
    }
  }
  return response({ status: 'updated', config, notification });
}

async function readMaintenanceConfig(env) {
  if (!env.MAINTENANCE_CONTROL) return {};
  try {
    const id = env.MAINTENANCE_CONTROL.idFromName('global');
    const result = await env.MAINTENANCE_CONTROL.get(id).fetch(
      new Request('https://maintenance.internal/config'),
    );
    if (!result.ok) return {};
    const data = await result.json();
    return data && typeof data === 'object' ? data : {};
  } catch (_) {
    return {};
  }
}

