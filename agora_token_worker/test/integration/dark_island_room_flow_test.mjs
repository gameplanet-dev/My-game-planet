/**
 * اختبار تكامل حقيقي من الطرف إلى الطرف لمسار ردهة جزيرة الظلام.
 *
 * يعمل على runtime الإنتاج نفسه (workerd عبر wrangler dev) مع WebSockets
 * حقيقية ودورة حياة Durable Object حقيقية، ويحاكي الجهة الخارجية الوحيدة:
 * Firebase / Firestore.
 *
 * **ويمثّل العطل المُبلَّغ عنه حرفياً: «البوتات لا تُضاف واللعبة لا تبدأ».**
 * فلو عاد الجمود الذاتي في `ensureConnected`، أو عادت الهوية مأخوذةً من
 * `room.ownerId`، سقط الفحص الثاني هنا (حسابان) لا الأول.
 *
 * ملاحظة: هذا الفحص يختبر **الخادم**، ودور العميل يبقى لاختبارات Dart في
 * `test/imported_games/dark-island/`.
 */
import test from 'node:test';
import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { setTimeout as delay } from 'node:timers/promises';
import { readFileSync } from 'node:fs';
import path from 'node:path';
import process from 'node:process';
import { fileURLToPath } from 'node:url';

import { startFakeFirebase, registerRoom, registerToken } from './fake_firebase.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const workerRoot = path.resolve(here, '..', '..');
const WRANGLER = path.resolve(workerRoot, 'node_modules', 'wrangler', 'bin', 'wrangler.js');

// مفتاح حساب خدمة حقيقي (مُولَّد للاختبار فقط) حتى ينجح توقيع JWT.
const FAKE_SERVICE_ACCOUNT = readFileSync(
  path.resolve(here, 'fixtures', 'service_account.json'),
  'utf8',
);

const OWNER = 'dark_owner_1';
const FRIEND = 'dark_friend_2';

// لاحقة فريدة لكل تشغيل: تمنع أي حالة محفوظة من تشغيل سابق من التأثير.
const RUN = Date.now().toString(36);
const roomId = (name) => `${name}_${RUN}`;

let server;
let worker;
let baseUrl;

function startWorker({ firestoreOrigin }) {
  return new Promise((resolve, reject) => {
    const port = 9400 + Math.floor(Math.random() * 400);
    const persistDir = path.resolve(workerRoot, '.wrangler', 'test-state', RUN);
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
        // **الإعداد صراحةً.** يوجد `wrangler.jsonc` في جذر المشروع (عامل الويب
        // الثابت، اسمه `ame-lanet-source`)، وwrangler يرتّب ملفات الإعداد
        // **بالنوع لا بالقرب**، فيقرأه هو ويتجاهل إعداد العامل — وترفع رسالة
        // الخطأ اسم عامل آخر وتاريخ توافق آخر، فتُوجَّه المطاردة إلى غير موضعها.
        '--config', path.resolve(workerRoot, 'wrangler.toml'),
        // مخزن حالة معزول لكل تشغيل: تخزين Durable Object يبقى على القرص بين
        // التشغيلات، فتتسرب حالة مباراة قديمة إلى الردهة نفسها.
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

    child.stdout.on('data', (chunk) => { output += chunk.toString(); });
    child.stderr.on('data', (chunk) => { output += chunk.toString(); });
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
          resolve({ child, url, getOutput: () => output });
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

/** عميل WebSocket صغير يخزّن كل الرسائل الواردة بصيغة جزيرة الظلام. */
class Client {
  constructor(socket) {
    this.socket = socket;
    this.messages = [];
    socket.addEventListener('message', (event) => {
      try {
        this.messages.push(JSON.parse(event.data));
      } catch (_) {}
    });
  }

  static async connect(id, token) {
    const url = `${baseUrl.replace('http', 'ws')}/v1/dark-island/${id}?token=${token}`;
    const socket = new WebSocket(url);
    await new Promise((resolve, reject) => {
      socket.addEventListener('open', resolve, { once: true });
      socket.addEventListener('error', () => reject(new Error('فشل فتح WebSocket')), { once: true });
      socket.addEventListener('close', (event) =>
        reject(new Error(`أُغلق قبل الاتصال: ${event.code}`)), { once: true });
    });
    return new Client(socket);
  }

  send(type, payload = {}) {
    this.socket.send(JSON.stringify({ type, payload }));
  }

  payloads(type, since = 0) {
    return this.messages
      .slice(since)
      .filter((message) => message.type === type)
      .map((message) => message.payload ?? {});
  }

  async waitForSnapshot(predicate = () => true, { timeout = 8000, since = 0 } = {}) {
    const deadline = Date.now() + timeout;
    while (Date.now() < deadline) {
      const found = this.payloads('snapshot', since).find(predicate);
      if (found) return found;
      await delay(40);
    }
    return null;
  }

  async waitForEvent(name, { timeout = 8000, since = 0 } = {}) {
    const deadline = Date.now() + timeout;
    while (Date.now() < deadline) {
      const found = this.payloads('event', since).find((payload) => payload.name === name);
      if (found) return found;
      await delay(40);
    }
    return null;
  }

  errors(since = 0) {
    return this.payloads('error', since);
  }

  close() {
    try { this.socket.close(); } catch (_) {}
  }
}

test.before(async () => {
  server = await startFakeFirebase();
  registerRoom(roomId('dark_bot_room'), OWNER, [OWNER]);
  registerRoom(roomId('dark_two_accounts'), OWNER, [OWNER, FRIEND]);
  registerRoom(roomId('dark_full_room'), OWNER, [OWNER]);
  registerToken('token-owner', OWNER);
  registerToken('token-friend', FRIEND);
  const started = await startWorker({ firestoreOrigin: server.origin });
  worker = started.child;
  baseUrl = started.url;
});

test.after(async () => {
  try { worker?.kill(); } catch (_) {}
  try { await server?.close(); } catch (_) {}
});

test('المالك يضيف بوتاً ويبدأ المباراة — العطل المُبلَّغ عنه', async () => {
  const room = roomId('dark_bot_room');
  const client = await Client.connect(room, 'token-owner');

  client.send('join', { userId: OWNER, role: 'pending' });
  const joined = await client.waitForSnapshot((snapshot) => snapshot.role != null);
  assert.ok(joined, 'لم تصل لقطة بعد الانضمام');
  assert.equal(joined.started, false, 'المباراة بدأت بلا أمر');

  const mark = client.messages.length;
  client.send('add_bot', { difficulty: 'normal', languageCode: 'ar' });

  const added = await client.waitForEvent('botAdded');
  assert.ok(added, 'لم يصل حدث botAdded — البوت لم يُضف');
  const bot = added.data?.bot;
  assert.ok(bot?.id, 'حدث botAdded بلا معرّف بوت');
  assert.ok(bot.displayName, 'البوت بلا اسم عرض من الخادم');

  const withBot = await client.waitForSnapshot(
    (snapshot) => Array.isArray(snapshot.bots) && snapshot.bots.length === 1,
    { since: mark },
  );
  assert.ok(withBot, 'اللقطة لا تعرض البوت المضاف');

  client.send('start', {
    ownerId: OWNER,
    guardianId: OWNER,
    runnerIds: [bot.id],
    spectatorIds: [],
  });

  const started = await client.waitForSnapshot((snapshot) => snapshot.started === true, {
    since: mark,
  });
  assert.ok(started, 'المباراة لم تبدأ — start لم يُقبل');
  assert.equal(started.role, 'guardian', 'المالك لم يُمنح دور الحارسة');
  assert.equal(started.phase, 1, 'المرحلة الابتدائية ليست الأولى');
  assert.ok(
    started.cards && Object.keys(started.cards).length > 0,
    'الحارسة بدأت بلا بطاقات',
  );
  assert.deepEqual(client.errors(mark), [], 'أخطاء خادم أثناء المسار');

  client.close();
});

test('حساب ثانٍ ينضمّ بهويته ويشارك هارباً — فحص الهوية', async () => {
  const room = roomId('dark_two_accounts');
  const owner = await Client.connect(room, 'token-owner');
  owner.send('join', { userId: OWNER, role: 'pending' });
  assert.ok(
    await owner.waitForSnapshot((snapshot) => snapshot.role != null),
    'المالك لم ينضمّ',
  );

  // لو كان العميل يُنشئ الاتصال بهوية المالك، لردّ الخادم `identity_mismatch`
  // هنا ولما انضمّ اللاعب الثاني أصلاً.
  const friend = await Client.connect(room, 'token-friend');
  friend.send('join', { userId: FRIEND, role: 'pending' });
  const friendSnapshot = await friend.waitForSnapshot((snapshot) => snapshot.role != null);
  assert.ok(friendSnapshot, 'اللاعب الثاني لم ينضمّ');
  assert.deepEqual(friend.errors(), [], 'اللاعب الثاني رُفض (هوية أو عضوية)');

  const ownerMark = owner.messages.length;
  owner.send('start', {
    ownerId: OWNER,
    guardianId: OWNER,
    runnerIds: [FRIEND],
    spectatorIds: [],
  });

  const ownerStarted = await owner.waitForSnapshot(
    (snapshot) => snapshot.started === true,
    { since: ownerMark },
  );
  assert.ok(ownerStarted, 'المباراة لم تبدأ بحسابين');
  assert.equal(ownerStarted.role, 'guardian', 'المالك ليس الحارسة');

  const friendStarted = await friend.waitForSnapshot((snapshot) => snapshot.started === true);
  assert.ok(friendStarted, 'اللاعب الثاني لم يستلم لقطة البداية');
  assert.equal(friendStarted.role, 'runner', 'اللاعب الثاني ليس هارباً');
  assert.deepEqual(owner.errors(ownerMark), [], 'أخطاء خادم عند البدء بحسابين');

  owner.close();
  friend.close();
});

test('إضافة بوت والمباراة جارية تُرفض برمز معلن', async () => {
  const room = roomId('dark_full_room');
  const client = await Client.connect(room, 'token-owner');
  client.send('join', { userId: OWNER, role: 'pending' });
  assert.ok(await client.waitForSnapshot((snapshot) => snapshot.role != null));

  const mark = client.messages.length;
  client.send('add_bot', { difficulty: 'hard', languageCode: 'ar' });
  const added = await client.waitForEvent('botAdded');
  assert.ok(added, 'البوت لم يُضف قبل البدء');

  client.send('start', {
    ownerId: OWNER,
    guardianId: OWNER,
    runnerIds: [added.data.bot.id],
    spectatorIds: [],
  });
  assert.ok(
    await client.waitForSnapshot((snapshot) => snapshot.started === true, { since: mark }),
    'المباراة لم تبدأ',
  );

  const during = client.messages.length;
  client.send('add_bot', { difficulty: 'normal', languageCode: 'ar' });
  await delay(900);
  const errors = client.errors(during);
  assert.ok(
    errors.some((payload) => payload.messageKey === 'cannot_add_bot_during_match'),
    `لم يُرفض الإضافة أثناء المباراة بالرمز المتوقع، وردّ: ${JSON.stringify(errors)}`,
  );

  client.close();
});
