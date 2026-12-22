/**
 * اختبار تكامل لمسار `POST /v1/notifications/trigger` بنوع `ticketReply`
 * **من نقطة النهاية الحقيقية** — لا من الدالة الخالصة وحدها.
 *
 * **العطل الذي يحرسه هذا الملف:** كانت `notificationEventFromFirestore`
 * تشير إلى `firebaseUser` — متغيّر لا يوجد في نطاقها — فأي طلب `ticketReply`
 * رمى `ReferenceError` وسقط بـ500. والدالة الخالصة
 * `resolveTicketReplyNotification` واختباراتها الخمس والثلاثون كانت تمرّ
 * طوال الوقت، لأن الطريق إليها كان مقطوعاً: عطل لا يكشفه إلا تشغيل
 * نقطة النهاية نفسها. ولهذا يُشغَّل هنا الخادم الحقيقي (workerd عبر
 * `wrangler dev`) مع Firebase/FCM وهميين، ويُفحص الرد الفعلي لكل حالة.
 */
import test from 'node:test';
import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { readFileSync } from 'node:fs';
import path from 'node:path';
import process from 'node:process';
import { fileURLToPath } from 'node:url';

import {
  startFakeFirebase,
  registerTicket,
  registerToken,
  registerUser,
} from './fake_firebase.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const workerRoot = path.resolve(here, '..', '..');
const WRANGLER = path.resolve(workerRoot, 'node_modules', 'wrangler', 'bin', 'wrangler.js');

// مفتاح حساب خدمة مولَّد للاختبار فقط (نفس مِثال بقية اختبارات التكامل).
const FAKE_SERVICE_ACCOUNT = readFileSync(
  path.resolve(here, 'fixtures', 'service_account.json'),
  'utf8',
);

// الإشراف بحقل `role` في وثيقة المستخدم وحده بعد حذف مسار البريد
// التمهيدي في المرحلة الأمنية الأولى؛ البريد هنا عادي لا يمنح شيئاً.
const ADMIN_EMAIL = 'admin@example.com';
const TICKET_OWNER = 'ticket_owner_1';

const str = (value) => ({ stringValue: value });
const stamp = (value) => ({ timestampValue: value });

let server;
let worker;
let baseUrl;

function startWorker({ firestoreOrigin }) {
  return new Promise((resolve, reject) => {
    const port = 9900 + Math.floor(Math.random() * 400);
    const persistDir = path.resolve(workerRoot, '.wrangler', 'test-state', `ticket_${Date.now().toString(36)}`);
    const overrides = {
      FIREBASE_WEB_API_KEY: 'fake-web-api-key',
      FIREBASE_PROJECT_ID: 'fake-project',
      FIREBASE_IDENTITY_BASE_URL: firestoreOrigin,
      FIREBASE_FIRESTORE_BASE_URL: firestoreOrigin,
      FIREBASE_OAUTH_BASE_URL: firestoreOrigin,
      GAMEPLAN_MAINTENANCE_MODE: 'false',
      FIREBASE_ADMIN_SERVICE_ACCOUNT_JSON: FAKE_SERVICE_ACCOUNT,
    };
    const varArgs = Object.entries(overrides).flatMap(([key, value]) => ['--var', `${key}:${value}`]);

    const child = spawn(
      process.execPath,
      [
        WRANGLER,
        'dev',
        '--port', String(port),
        // منفذ مفتش مميز لكل ملف تكامل: الافتراضي 9229 يتصادم عند التوازي.
        '--inspector-port', String(port + 2000),
        '--ip', '127.0.0.1',
        '--local',
        // **الإعداد صراحةً** (نفس سبب اختبار جزيرة الظلام): يوجد
        // `wrangler.jsonc` في جذر المشروع لعامل آخر، وتركه بلا تحديد يجعل
        // wrangler يقرأه هو ويتجاهل إعداد هذا العامل.
        '--config', path.resolve(workerRoot, 'wrangler.toml'),
        '--persist-to', persistDir,
        ...varArgs,
      ],
      {
        cwd: workerRoot,
        env: {
          ...process.env,
          NO_PROXY: 'localhost,127.0.0.1',
          no_proxy: 'localhost,127.0.0.1',
          http_proxy: '',
          https_proxy: '',
          HTTP_PROXY: '',
          HTTPS_PROXY: '',
        },
        stdio: ['ignore', 'pipe', 'pipe'],
      },
    );

    const url = `http://127.0.0.1:${port}`;
    let output = '';
    let settled = false;
    let attempts = 0;

    child.stdout.on('data', (chunk) => { output += chunk.toString(); process.stderr.write(chunk); });
    child.stderr.on('data', (chunk) => { output += chunk.toString(); process.stderr.write(chunk); });
    child.on('error', reject);
    child.on('exit', (code) => {
      if (!settled) reject(new Error(`wrangler dev خرج بالرمز ${code}\n${output}`));
    });

    const poll = async () => {
      attempts += 1;
      try {
        const response = await fetch(`${url}/health`, { signal: AbortSignal.timeout(3000) });
        if (response.ok && !settled) {
          settled = true;
          resolve({ child, url });
          return;
        }
      } catch (_) {}
      if (attempts > 80) {
        if (!settled) reject(new Error(`الخادم لم يجهز\n${output}`));
        return;
      }
      setTimeout(poll, 500);
    };
    setTimeout(poll, 1500);
  });
}

/** الطلب نفسه الذي يرسله العميل بعد حفظ ردّ الإدارة (`support_ticket_repository`). */
async function triggerTicketReply(token, ticketId) {
  return fetch(`${baseUrl}/v1/notifications/trigger`, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${token}`,
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      type: 'ticketReply',
      parentId: ticketId,
      documentId: ticketId,
    }),
  });
}

test.before(async () => {
  server = await startFakeFirebase();
  registerToken('token-admin', 'admin_1', ADMIN_EMAIL);
  registerUser('admin_1', { role: str('admin') });
  registerToken('token-user', 'user_plain_1');
  // حساب بلا دور — لا يمنح إشرافاً مهما كان بريده.
  registerToken('token-admin-unverified', 'admin_unverified_1', ADMIN_EMAIL, false);
  // تذكرة ردّت عليها الإدارة فعلاً — الحالة الشرعية الوحيدة المُشعِرة.
  registerTicket('ticket_replied', {
    ownerId: str(TICKET_OWNER),
    subject: str('مشكلة في تسجيل الدخول'),
    status: str('resolved'),
    adminReply: str('راجعنا المشكلة وحُلّت، جرّب الآن.'),
    updatedAt: stamp('2026-11-24T00:30:00.000Z'),
  });
  // تذكرة بلا ردّ: تغيير حالة وحده لا يُشعِر (العميل نفسه لا يستدعي حينها).
  registerTicket('ticket_pending', {
    ownerId: str(TICKET_OWNER),
    subject: str('اقتراح لعبة'),
    status: str('underReview'),
    updatedAt: stamp('2026-11-24T00:31:00.000Z'),
  });
  const started = await startWorker({ firestoreOrigin: server.origin });
  worker = started.child;
  baseUrl = started.url;
});

test.after(async () => {
  try { worker?.kill(); } catch (_) {}
  try { await server?.close(); } catch (_) {}
});

test('المشرف يُطلق إشعار ردّ التذكرة فيصل إلى التسليم — 204', async () => {
  const response = await triggerTicketReply('token-admin', 'ticket_replied');
  assert.equal(
    response.status,
    204,
    `متوقع 204 (قُبل وأُرسل للتسليم) لا ${response.status}: ${await response.text()}`,
  );
});

test('غير المشرف يُرفض — 403 لا 500', async () => {
  const response = await triggerTicketReply('token-user', 'ticket_replied');
  assert.equal(
    response.status,
    403,
    `متوقع 403 (notification_not_allowed) لا ${response.status}`,
  );
  const body = await response.json();
  assert.equal(body.error, 'notification_not_allowed');
});

test('معرّف تذكرة غير موجود يُرفض — 403', async () => {
  const response = await triggerTicketReply('token-admin', 'ticket_missing');
  assert.equal(response.status, 403);
});

test('تذكرة بلا ردّ فعلي لا تُشعِر — 403', async () => {
  const response = await triggerTicketReply('token-admin', 'ticket_pending');
  assert.equal(response.status, 403);
});

test('بلا رمز هوية يُرفض — 401', async () => {
  const response = await fetch(`${baseUrl}/v1/notifications/trigger`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      type: 'ticketReply',
      parentId: 'ticket_replied',
      documentId: 'ticket_replied',
    }),
  });
  assert.equal(response.status, 401);
});

test('v9: بريد المشرف الأساسي غير الموثَّق لا يمنح إشرافاً — 403', async () => {
  const response = await triggerTicketReply('token-admin-unverified', 'ticket_replied');
  assert.equal(
    response.status,
    403,
    `متوقع 403: بريد مالك غير موثَّق يجب ألا يصير مشرفاً، لا ${response.status}: ${await response.text()}`,
  );
});
