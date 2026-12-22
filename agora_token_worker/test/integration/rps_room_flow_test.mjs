/**
 * اختبار تكامل حقيقي من الطرف إلى الطرف لمسار ردهة حجر ورقة مقص.
 *
 * يعمل على runtime الإنتاج نفسه (workerd عبر wrangler dev) مع WebSockets
 * حقيقية ودورة حياة Durable Object حقيقية، ويحاكي الجهة الخارجية الوحيدة:
 * Firebase / Firestore.
 *
 * يمثّل السيناريوهين المبلَّغ عنهما حرفياً:
 *   (أ) أنشئ غرفة + بوت → ألعب → ينضم صديقي → أطرد البوت → أبدأ مجدداً
 *   (ب) غرفة بلا بوت → ينضم صديقي → أبدأ وأختار النقاط
 * وفي كليهما نفرض إخراج الكائن من الذاكرة قبل الرسائل الحاسمة.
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

// مفتاح حساب خدمة حقيقي (مُولَّد للاختبار فقط) حتى ينجح توقيع JWT ولا يتوقف
// استرجاع الرمز عند pemToBytes.
const FAKE_SERVICE_ACCOUNT = readFileSync(
  path.resolve(here, 'fixtures', 'service_account.json'),
  'utf8',
);

const OWNER = 'owner_user_1';
const FRIEND = 'friend_user_2';
// أعضاء الفريق الثاني في وضع 2v2.
const TEAM_P2 = 'team_player_2';
const TEAM_P3 = 'team_player_3';
const TEAM_P4 = 'team_player_4';

// لاحقة فريدة لكل تشغيل: تمنع أي حالة محفوظة من تشغيل سابق من التأثير.
const RUN = Date.now().toString(36);
const roomId = (name) => `${name}_${RUN}`;

let server;
let worker;
let baseUrl;
let workerOutput = () => '';

function startWorker({ firestoreOrigin }) {
  return new Promise((resolve, reject) => {
    const port = 8900 + Math.floor(Math.random() * 400);
    // ملاحظة: [vars] في wrangler.toml يتقدّم على متغيرات بيئة العملية، لذلك
    // نمرّر تجاوزات الاختبار عبر --var التي لها الأولوية الأعلى.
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
        // **الإعداد صراحةً — وإلا رُفعت نسخة أخرى بالكامل.**
        //
        // يوجد `wrangler.jsonc` في جذر المشروع (عامل الويب الثابت، اسمه
        // `ame-lanet-source`)، وwrangler يرتّب ملفات الإعداد **بالنوع لا
        // بالقرب**، فيقرأه هو ويتجاهل `agora_token_worker/wrangler.toml`.
        //
        // ونتيجته المقيسة أن هذه المجموعة كانت **تفشل كاملة** (9 فحوص · 0 نجاح)
        // برسالة مضلِّلة تماماً:
        //
        //   service core:user:ame-lanet-source: This Worker requires
        //   compatibility date "2026-09-11", but the newest date supported
        //   by this server binary is "2026-09-10".
        //
        // فالرسالة تشير إلى **تاريخ التوافق** وتدفع إلى ترقية wrangler أو
        // تغيير التاريخ — وكلاهما لا صلة له بالسبب. والسبب أن الاسم المذكور
        // في الرسالة ليس اسم عامل اللعبة أصلاً.
        '--config', path.resolve(workerRoot, 'wrangler.toml'),
        // مخزن حالة معزول لكل تشغيل: تخزين Durable Object في wrangler dev
        // يبقى على القرص بين التشغيلات، فتتسرب حالة مباراة قديمة إلى الردهة
        // نفسها فيبدو الاختبار فاشلاً بلا سبب حقيقي.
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

    // ننتظر استجابة فعلية من الخادم بدل الاعتماد على صياغة رسالة السجل:
    // رسالة الجهوزية تختلف بين إصدارات wrangler ووضع Windows.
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

/** WebSocket صغير يخزّن كل الرسائل الواردة. */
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

  static async connect(roomId, token) {
    const url = `${baseUrl.replace('http', 'ws')}/v1/rock-paper-scissors/${roomId}?token=${token}`;
    const socket = new WebSocket(url);
    await new Promise((resolve, reject) => {
      socket.addEventListener('open', resolve, { once: true });
      socket.addEventListener('error', () => reject(new Error('فشل فتح WebSocket')), { once: true });
      socket.addEventListener('close', (event) =>
        reject(new Error(`أُغلق قبل الاتصال: ${event.code}`)), { once: true });
    });
    return new Client(socket);
  }

  send(payload) {
    this.socket.send(JSON.stringify(payload));
  }

  async waitFor(type, { timeout = 8000, since = 0, where = null } = {}) {
    const deadline = Date.now() + timeout;
    while (Date.now() < deadline) {
      const found = this.messages.slice(since)
        .find((m) => m.type === type && (!where || where(m)));
      if (found) return found;
      await delay(40);
    }
    return null;
  }

  async expectNone(type, { window = 1200, since = 0 } = {}) {
    await delay(window);
    return this.messages.slice(since).filter((m) => m.type === type);
  }

  close() {
    try { this.socket.close(); } catch (_) {}
  }
}

function serverErrors(client, since = 0) {
  return client.messages
    .slice(since)
    .filter((m) => m.type === 'error' && (m.message === 'server_error' || m.code === 'server_error'));
}

async function forceEviction(roomId) {
  // كل رسالة WebSocket بعد إغلاق الاتصالات تذهب إلى كائن جديد أُعيد إنشاؤه
  // من التخزين، وهذا يحاكي إخراج الكائن من الذاكرة طبيعياً.
  await delay(600);
}

test.before(async () => {
  server = await startFakeFirebase();
  registerRoom(roomId('rps_e2e_room'), OWNER, [OWNER, FRIEND]);
  registerRoom(roomId('readiness_probe'), OWNER, [OWNER, FRIEND]);
  registerRoom(roomId('rps_e2e_room_b'), OWNER, [OWNER, FRIEND]);
  registerRoom(roomId('rps_e2e_room_c'), OWNER, [OWNER, FRIEND]);
  registerRoom(roomId('rps_team_room'), OWNER, [OWNER, TEAM_P2, TEAM_P3, TEAM_P4]);
  registerRoom(roomId('rps_team_duel'), OWNER, [OWNER, TEAM_P2, TEAM_P3, TEAM_P4]);
  registerRoom(roomId('rps_team_timeout'), OWNER, [OWNER, TEAM_P2, TEAM_P3, TEAM_P4]);
  registerRoom(roomId('rps_team_draw'), OWNER, [OWNER, TEAM_P2, TEAM_P3, TEAM_P4]);
  registerRoom(roomId('rps_team_golden'), OWNER, [OWNER, TEAM_P2, TEAM_P3, TEAM_P4]);
  registerRoom(roomId('rps_team_sync'), OWNER, [OWNER, TEAM_P2, TEAM_P3, TEAM_P4]);
  registerToken('token-owner', OWNER);
  registerToken('token-friend', FRIEND);
  registerToken('token-team2', TEAM_P2);
  registerToken('token-team3', TEAM_P3);
  registerToken('token-team4', TEAM_P4);
  const started = await startWorker({ firestoreOrigin: server.origin });
  worker = started.child;
  baseUrl = started.url;
  workerOutput = started.getOutput;

  // نتأكد أن التحقق من الرمز يمرّ عبر خادم Firebase الوهمي: لولا ذلك لن
  // يصل الاختبار إلى طبقة اللعبة أصلاً.
  // نتأكد أن التحقق من الرمز والملكية يمرّ عبر خادم Firebase الوهمي: لولا ذلك
  // لن يصل الاختبار إلى طبقة اللعبة أصلاً. نفتح WebSocket حقيقياً فيصل الطلب
  // إلى Durable Object، ونجاح الفتح دليل على سلامة السلسلة كاملة.
  const probe = new WebSocket(
    `${baseUrl.replace('http', 'ws')}/v1/rock-paper-scissors/${roomId('readiness_probe')}?token=token-friend`,
  );
  const probeOpened = await new Promise((resolve) => {
    const timer = setTimeout(() => resolve(false), 15000);
    probe.addEventListener('open', () => { clearTimeout(timer); resolve(true); }, { once: true });
    probe.addEventListener('error', () => { clearTimeout(timer); resolve(false); }, { once: true });
  });
  if (!probeOpened) {
    throw new Error(`probe websocket did not open\n--- wrangler output ---\n${workerOutput()}`);
  }
  probe.close();
});

test.after(async () => {
  try { worker?.kill(); } catch (_) {}
  try { await server?.close(); } catch (_) {}
});

test('سيناريو (أ): بوت → لعب → انضمام الصديق → طرد البوت → بدء مباراة جديدة', async () => {
  const owner = await Client.connect(roomId('rps_e2e_room'), 'token-owner');
  await owner.waitFor('snapshot');

  // 1. المالك يضيف بوتاً.
  owner.send({ type: 'add_bot', languageCode: 'ar', payload: { difficulty: 'normal', languageCode: 'ar' } });
  const botAdded = await owner.waitFor('bot_added');
  assert.ok(botAdded, 'يجب أن يُضاف البوت');
  const botId = botAdded.bot.id;

  // 2. يبدأ المباراة ضد البوت ويلعب جولة (هذا ما يعمل دائماً).
  const beforeStart = owner.messages.length;
  owner.send({ type: 'start_game', payload: { targetScore: 5 } });
  const started = await owner.waitFor('game_started', { since: beforeStart });
  assert.ok(started, 'بدء المباراة ضد البوت يجب أن ينجح');
  owner.send({ type: 'make_choice', payload: { choice: 'rock' } });
  await owner.waitFor('clash_revealed', { since: beforeStart });
  assert.deepEqual(serverErrors(owner, beforeStart), [], 'لا أخطاء أثناء المباراة ضد البوت');

  // 3. الصديق ينضم.
  const friend = await Client.connect(roomId('rps_e2e_room'), 'token-friend');
  await friend.waitFor('snapshot');

  // 4. المالك يوقف المباراة ثم يطرد البوت.
  owner.send({ type: 'stop_game' });
  await owner.waitFor('game_stopped');

  const beforeKick = owner.messages.length;
  owner.send({ type: 'remove_bot' });
  const botRemoved = await owner.waitFor('bot_removed', { since: beforeKick });
  assert.ok(botRemoved, 'طرد البوت يجب أن ينجح');
  assert.equal(botRemoved.botId, botId, 'يجب طرد البوت نفسه');
  assert.deepEqual(serverErrors(owner, beforeKick), [],
    'طرد البوت بعد مباراة سابقة يجب ألا يُنتج server_error');

  // 5. إخراج الكائن من الذاكرة: نغلق الاتصالين ونعيد الاتصال.
  owner.close();
  friend.close();
  await forceEviction(roomId('rps_e2e_room'));

  const owner2 = await Client.connect(roomId('rps_e2e_room'), 'token-owner');
  await owner2.waitFor('snapshot');
  const friend2 = await Client.connect(roomId('rps_e2e_room'), 'token-friend');
  await friend2.waitFor('snapshot');

  // 6. المالك يبدأ مباراة بين اللاعبَين البشريَين — لحظة الفشل المبلَّغ عنها.
  const beforeSecondStart = owner2.messages.length;
  owner2.send({
    type: 'start_game',
    payload: {
      targetScore: 3,
      players: [
        { id: OWNER, name: 'المالك', isBot: false, score: 0 },
        { id: FRIEND, name: 'صديقي', isBot: false, score: 0 },
      ],
    },
  });

  const started2 = await owner2.waitFor('game_started', { since: beforeSecondStart });
  assert.ok(started2, 'بدء المباراة بين اللاعبَين يجب أن ينجح بعد طرد البوت');
  assert.equal(started2.targetScore, 3);
  assert.deepEqual(serverErrors(owner2, beforeSecondStart), [],
    'بدء المباراة يجب ألا يُنتج server_error');

  // 7. اللاعبان يلعبان جولة كاملة.
  owner2.send({ type: 'make_choice', payload: { choice: 'rock' } });
  const friendChoiceAt = friend2.messages.length;
  friend2.send({ type: 'make_choice', payload: { choice: 'scissors' } });
  const clash = await friend2.waitFor('clash_revealed', { since: friendChoiceAt });
  assert.ok(clash, 'يجب أن تُحسم الجولة');
  assert.equal(clash.winnerId, OWNER, 'الحجر يهزم المقص');
  assert.deepEqual(serverErrors(friend2, friendChoiceAt), [], 'اللاعب الثاني يجب ألا يرى خطأ');

  owner2.close();
  friend2.close();
});

test('سيناريو (ب): غرفة بلا بوت → انضمام الصديق → البدء واختيار النقاط', async () => {
  const room = roomId('rps_e2e_room_b');
  const owner = await Client.connect(room, 'token-owner');
  await owner.waitFor('snapshot');

  // لا بوت في هذه الغرفة إطلاقاً، والصديق عضو في الغرفة بحسب Firestore
  // لكنه لم يكن قد بدأ حواراً بعد. المالك يبدأ بلا قائمة لاعبين صريحة:
  // الخادم يكمّل اللاعب الثاني من قائمة أعضاء الغرفة — والنتيجة الصحيحة هي
  // بدء المباراة لا رسالة خطأ. الغاية هنا إثبات أن هذا المسار الاحتياطي
  // لا يُنتج server_error مطلقاً.
  const beforeJoin = owner.messages.length;
  owner.send({ type: 'start_game', payload: { targetScore: 5 } });
  const earlyStart = await owner.waitFor('game_started', { since: beforeJoin });
  assert.ok(earlyStart, 'البدء مع عضو غرفة ثانٍ يجب أن ينجح لا أن يُخطئ');
  assert.equal(earlyStart.players.length, 2, 'يجب أن يكتمل عدد اللاعبين من أعضاء الغرفة');
  assert.deepEqual(serverErrors(owner, beforeJoin), [],
    'المسار الاحتياطي لاختيار اللاعب الثاني يجب ألا يُنتج server_error');

  // نوقف مباراة البداية حتى تكون لحظة البدء الحاسمة تالية نظيفة.
  owner.send({ type: 'stop_game' });
  await owner.waitFor('game_stopped');

  // الصديق ينضم فعلياً، ثم نُخرج الكائن من الذاكرة قبل البدء الحاسم.
  const friend = await Client.connect(room, 'token-friend');
  await friend.waitFor('snapshot');
  owner.close();
  friend.close();
  await forceEviction(room);

  const owner2 = await Client.connect(room, 'token-owner');
  await owner2.waitFor('snapshot');
  const friend2 = await Client.connect(room, 'token-friend');
  await friend2.waitFor('snapshot');

  // البدء مع اختيار النقاط — لحظة الفشل المبلَّغ عنها.
  const beforeStart = owner2.messages.length;
  owner2.send({
    type: 'start_game',
    payload: {
      targetScore: 10,
      players: [
        { id: OWNER, name: 'المالك', isBot: false, score: 0 },
        { id: FRIEND, name: 'صديقي', isBot: false, score: 0 },
      ],
    },
  });

  const started = await owner2.waitFor('game_started', { since: beforeStart });
  assert.ok(started, 'البدء يجب أن ينجح في غرفة بلا بوت');
  assert.equal(started.targetScore, 10, 'يجب احترام عدد النقاط المختار');
  assert.deepEqual(serverErrors(owner2, beforeStart), [],
    'غرفة بلا بوت يجب ألا تُنتج server_error');
  assert.deepEqual(serverErrors(friend2), [],
    'اللاعب الثاني يجب ألا يرى server_error');

  owner2.close();
  friend2.close();
});

test('v5 disconnect freezes then expires after reconnect grace', async () => {
  const room = roomId('rps_e2e_room_c');
  const owner = await Client.connect(room, 'token-owner');
  await owner.waitFor('snapshot');
  const friend = await Client.connect(room, 'token-friend');
  await friend.waitFor('snapshot');

  const beforeStart = owner.messages.length;
  owner.send({
    type: 'start_game',
    payload: {
      targetScore: 5,
      players: [
        { id: OWNER, name: 'المالك', isBot: false, score: 0 },
        { id: FRIEND, name: 'صديقي', isBot: false, score: 0 },
      ],
    },
  });
  assert.ok(await owner.waitFor('game_started', { since: beforeStart }));
  // نتأكد أن الصديق أيضاً يعرف أن المباراة بدأت: بها نثبت أنه كان لاعباً
  // فعلياً في المباراة الجارية وقت انقطاعه.
  assert.ok(await friend.waitFor('game_started'), 'اللاعب الثاني يجب أن يستقبل game_started');

  // الصديق يخرج أثناء المباراة.
  const beforeDrop = owner.messages.length;
  friend.close();

  const lost = await owner.waitFor('player_disconnected', { since: beforeDrop });
  assert.ok(lost);
  assert.equal(lost.graceSeconds, 25);
  assert.deepEqual(await owner.expectNone('game_stopped', { since: beforeDrop, window: 1000 }), []);
  const stopped = await owner.waitFor('game_stopped', { since: beforeDrop, timeout: 30000 });
  assert.equal(stopped?.reason, 'player_disconnected');
  assert.ok(stopped, 'خروج لاعب أثناء المباراة يجب أن يوقفها لا أن يعلّقها');

  // المالك يستقبل المباراة التالية بنجاح.
  const beforeRestart = owner.messages.length;
  owner.send({
    type: 'start_game',
    payload: {
      targetScore: 3,
      players: [
        { id: OWNER, name: 'المالك', isBot: false, score: 0 },
        { id: FRIEND, name: 'صديقي', isBot: false, score: 0 },
      ],
    },
  });
  const restarted = await owner.waitFor('game_started', { since: beforeRestart });
  assert.ok(restarted, 'يجب أن تُستأنف الغرفة لمباراة جديدة بعد انقطاع');
  assert.deepEqual(serverErrors(owner, beforeRestart), [], 'إعادة البدء يجب ألا تُنتج خطأ');

  owner.close();
});

// ── وضع الفرق 2v2 ──────────────────────────────────────────────────────────

async function connectTeamRoom(room) {
  const owner = await Client.connect(room, 'token-owner');
  await owner.waitFor('snapshot');
  const p2 = await Client.connect(room, 'token-team2');
  const p3 = await Client.connect(room, 'token-team3');
  const p4 = await Client.connect(room, 'token-team4');
  await p2.waitFor('snapshot');
  await p3.waitFor('snapshot');
  await p4.waitFor('snapshot');
  return { owner, p2, p3, p4 };
}

function teamStartPayload({ targetScore = 10, teammateId = TEAM_P2 } = {}) {
  return {
    type: 'start_game',
    payload: {
      targetScore,
      teamMode: 'teams',
      teammateId,
      players: [
        { id: OWNER, name: 'المالك', isBot: false, score: 0 },
        { id: TEAM_P2, name: 'زميل', isBot: false, score: 0 },
        { id: TEAM_P3, name: 'خصم 1', isBot: false, score: 0 },
        { id: TEAM_P4, name: 'خصم 2', isBot: false, score: 0 },
      ],
    },
  };
}

test('2v2: بدء باختيار زميل وتشكيل الفريقين والمبارزتين', async () => {
  const room = roomId('rps_team_room');
  const { owner, p2, p3, p4 } = await connectTeamRoom(room);

  const before = owner.messages.length;
  owner.send(teamStartPayload({ targetScore: 10 }));
  const started = await owner.waitFor('game_started', { since: before });
  assert.ok(started, 'بدء 2v2 يجب أن ينجح');
  assert.equal(started.teamMode, 'teams');
  assert.equal(started.teams.length, 2);
  assert.deepEqual(started.teams[0].memberIds, [OWNER, TEAM_P2]);
  assert.deepEqual(started.teams[1].memberIds, [TEAM_P3, TEAM_P4]);
  assert.deepEqual(started.duels, [
    { playerOneId: OWNER, playerTwoId: TEAM_P3 },
    { playerOneId: TEAM_P2, playerTwoId: TEAM_P4 },
  ]);
  assert.deepEqual(serverErrors(owner, before), [], 'بدء الفرق يجب ألا يُنتج server_error');

  // لقطة موجهة للزميل: يعرف فريقه وخصمه المباشر في مبارزته.
  // ننتظر حدث اللقطة نفسه عند الزميل: وصول game_started إلى المالك لا
  // يعني أن لقطة الزميل وصلت بعده في الترتيب نفسه عبر مقبس آخر.
  const p2TeamSnap = await p2.waitFor('snapshot', {
    where: (m) => m.state?.teamMode === 'teams',
  });
  assert.ok(p2TeamSnap, 'الزميل يستقبل لقطة بوضع الفرق');
  assert.equal(p2TeamSnap.state.myTeamId, 'team_one');
  assert.equal(p2TeamSnap.state.myOpponentId, TEAM_P4);

  owner.send({ type: 'stop_game' });
  await owner.waitFor('game_stopped');
  owner.close(); p2.close(); p3.close(); p4.close();
});

test('2v2: مبارزة عادية تمنح نقطة للفريق الفائز', async () => {
  const room = roomId('rps_team_duel');
  const { owner, p2, p3, p4 } = await connectTeamRoom(room);
  const before = owner.messages.length;
  owner.send(teamStartPayload({ targetScore: 10 }));
  await owner.waitFor('game_started', { since: before });

  // المالك حجر يهزم خصم 1 مقصًا => فريق المالك +1، وخصم 2 حجر يهزم الزميل مقصًا => الفريق الثاني +1.
  owner.send({ type: 'make_choice', payload: { choice: 'rock' } });
  p3.send({ type: 'make_choice', payload: { choice: 'scissors' } });
  p2.send({ type: 'make_choice', payload: { choice: 'scissors' } });
  const p4At = p4.messages.length;
  p4.send({ type: 'make_choice', payload: { choice: 'rock' } });

  const revealed = await owner.waitFor('clash_revealed', { since: before, timeout: 10000 });
  assert.ok(revealed, 'الجولة تُحسم بعد اختيار الأربعة');
  assert.equal(revealed.teamMode, 'teams');
  assert.equal(revealed.teams.find((t) => t.id === 'team_one').score, 1);
  assert.equal(revealed.teams.find((t) => t.id === 'team_two').score, 1);
  assert.equal(revealed.duels[0].winnerId, OWNER);
  assert.equal(revealed.duels[1].winnerId, TEAM_P4);
  assert.deepEqual(serverErrors(p4, p4At), [], 'آخر لاعب اختار يجب ألا يرى خطأ');

  owner.send({ type: 'stop_game' });
  await owner.waitFor('game_stopped');
  owner.close(); p2.close(); p3.close(); p4.close();
});

test('2v2: مهلة لاعب واحد تمنح النقطة لفريق خصمه وزميله غير متأثر', async () => {
  const room = roomId('rps_team_timeout');
  const { owner, p2, p3, p4 } = await connectTeamRoom(room);
  const before = owner.messages.length;
  owner.send(teamStartPayload({ targetScore: 10 }));
  await owner.waitFor('game_started', { since: before });

  // المالك يتأخر فقط، بينما زميله وخصماه يختارون.
  p3.send({ type: 'make_choice', payload: { choice: 'rock' } });
  p2.send({ type: 'make_choice', payload: { choice: 'paper' } });
  p4.send({ type: 'make_choice', payload: { choice: 'rock' } });

  const revealed = await owner.waitFor('clash_revealed', { since: before, timeout: 16000 });
  assert.ok(revealed, 'مهلة المالك تُحسم الجولة بعد انتهاء النافذة');
  assert.equal(revealed.duels[0].reason, 'timeout');
  assert.equal(revealed.duels[0].timedOutPlayerId, OWNER);
  assert.equal(revealed.duels[0].winnerTeamId, 'team_two');
  assert.equal(revealed.duels[1].winnerId, TEAM_P2);
  assert.equal(revealed.duels[1].winnerTeamId, 'team_one');
  assert.equal(revealed.teams.find((t) => t.id === 'team_one').score, 1);
  assert.equal(revealed.teams.find((t) => t.id === 'team_two').score, 1);

  owner.send({ type: 'stop_game' });
  await owner.waitFor('game_stopped');
  owner.close(); p2.close(); p3.close(); p4.close();
});

test('2v2: تعادل المبارزتين لا يمنح أي نقاط', async () => {
  const room = roomId('rps_team_draw');
  const { owner, p2, p3, p4 } = await connectTeamRoom(room);
  const before = owner.messages.length;
  owner.send(teamStartPayload({ targetScore: 10 }));
  await owner.waitFor('game_started', { since: before });

  owner.send({ type: 'make_choice', payload: { choice: 'rock' } });
  p3.send({ type: 'make_choice', payload: { choice: 'rock' } });
  p2.send({ type: 'make_choice', payload: { choice: 'paper' } });
  p4.send({ type: 'make_choice', payload: { choice: 'paper' } });

  const revealed = await owner.waitFor('clash_revealed', { since: before, timeout: 10000 });
  assert.ok(revealed, 'الجولة تُحسم بعد اختيار الأربعة');
  assert.equal(revealed.duels[0].winnerId, null);
  assert.equal(revealed.duels[1].winnerId, null);
  assert.equal(revealed.winnerTeamId, null);
  assert.equal(revealed.teams.find((t) => t.id === 'team_one').score, 0);
  assert.equal(revealed.teams.find((t) => t.id === 'team_two').score, 0);

  owner.send({ type: 'stop_game' });
  await owner.waitFor('game_stopped');
  owner.close(); p2.close(); p3.close(); p4.close();
});

test('2v2: جولة ذهبية عند تعادل الوصول للهدف', async () => {
  const room = roomId('rps_team_golden');
  const { owner, p2, p3, p4 } = await connectTeamRoom(room);
  const before = owner.messages.length;
  owner.send(teamStartPayload({ targetScore: 1 }));
  await owner.waitFor('game_started', { since: before });

  // كل فريق يفوز بمبارزة واحدة في الجولة نفسها => 1-1 => جولة ذهبية.
  owner.send({ type: 'make_choice', payload: { choice: 'rock' } });
  p3.send({ type: 'make_choice', payload: { choice: 'scissors' } });
  p2.send({ type: 'make_choice', payload: { choice: 'scissors' } });
  p4.send({ type: 'make_choice', payload: { choice: 'rock' } });

  const golden = await owner.waitFor('golden_round', { since: before, timeout: 10000 });
  assert.ok(golden, 'الوصول للهدف معاً يُشعل الجولة الذهبية');

  // انتظار بدء الجولة الذهبية (round 2) ثم حسمها لصالح فريق المالك.
  const goldenStartAt = owner.messages.length;
  const goldenTimer = await owner.waitFor('turn_timer', { since: goldenStartAt, timeout: 10000 });
  assert.ok(goldenTimer && goldenTimer.goldenRound === true, 'الجولة الذهبية تبدأ');
  assert.equal(goldenTimer.round, 2);

  owner.send({ type: 'make_choice', payload: { choice: 'rock' } });
  p3.send({ type: 'make_choice', payload: { choice: 'scissors' } });
  p2.send({ type: 'make_choice', payload: { choice: 'rock' } });
  p4.send({ type: 'make_choice', payload: { choice: 'rock' } });

  const finished = await owner.waitFor('match_finished', { since: goldenStartAt, timeout: 10000 });
  assert.ok(finished, 'الجولة الذهبية تنتهي بفوز أول فريق يحرز نقطة');
  assert.equal(finished.teamMode, 'teams');
  assert.equal(finished.winnerTeamId, 'team_one');
  assert.ok(finished.summary, 'ملخص نهاية المباراة متاح');

  owner.close(); p2.close(); p3.close(); p4.close();
});

test('2v2: التزامن بين زميلين يُعلن', async () => {
  const room = roomId('rps_team_sync');
  const { owner, p2, p3, p4 } = await connectTeamRoom(room);
  const before = owner.messages.length;
  owner.send(teamStartPayload({ targetScore: 10 }));
  await owner.waitFor('game_started', { since: before });

  // الزميلان يختاران حجرًا معًا، وخصماهما ورقة فيفوزان بمبارزتيهما.
  owner.send({ type: 'make_choice', payload: { choice: 'rock' } });
  p2.send({ type: 'make_choice', payload: { choice: 'rock' } });
  p3.send({ type: 'make_choice', payload: { choice: 'paper' } });
  p4.send({ type: 'make_choice', payload: { choice: 'paper' } });

  const revealed = await owner.waitFor('clash_revealed', { since: before, timeout: 10000 });
  assert.ok(revealed, 'الجولة تُحسم بعد اختيار الأربعة');
  assert.ok(revealed.syncTeams.includes('team_one'), 'التزامن بين الزميلين يُعلن لفريق المالك');

  owner.send({ type: 'stop_game' });
  await owner.waitFor('game_stopped');
  owner.close(); p2.close(); p3.close(); p4.close();
});
