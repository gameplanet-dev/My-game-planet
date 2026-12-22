// عقد المرحلة الأولى — جهة الخادم: موقع الهبوط، ورمز النقر المزدوج.
//
// **العطلان المقيسان:**
//
// ١) **موقع الهبوط كان يُعيَّن بترتيب القفز لا بترتيب قائمة المالك.**
//    `jumpedRunnerIds.length % 4` تعني أن **من يقفز أولاً يأخذ الشمال عند المتر
//    صفر**. وهذا سباق لا تذكره `RULES.ar.md` §2، وهي تقول «الهارب الأول ...
//    الشمالية عند المتر 0» و«الثاني ... الجنوبية عند المتر 10» — أي ترتيب
//    **الأفراد** لا ترتيب أفعالهم. والأثر العملي أن موقع كل هارب صار معلوماً
//    قبل المباراة لا محسوباً بعدها، وهو ما يحتاجه لاعب كفيف يخطّط بالسمع.
//
// ٢) **`already_jumped` بلا نصّ في اللوحة.** نقرتان على زرّ النزول — وهو
//    متوقّع من لاعب لا يرى أن نقرته الأولى نجحت — كانتا تُنتجان «تعذر تنفيذ
//    العملية» في أحرج عشر ثوانٍ في اللعبة. والنصّ نفسه يُحرَس في اختبار
//    Flutter (`phase1_accessibility_contract_test.dart`)، وهذا الملف يُثبت أن
//    **الرمز يُرسل فعلاً** — وإلا لنصٍّ لا يُبلَغ قطّ.

import assert from 'node:assert/strict';
const { DarkIslandMatchObject } = await import(
  new URL('../../../src/imported_games/dark-island/match.js', import.meta.url),
).catch(() => import('../worker/match.js'));

globalThis.WebSocket = { OPEN: 1 };

class MemoryStorage {
  constructor() { this.values = new Map(); this.alarm = null; }
  async get(key) { return this.values.get(key); }
  async put(key, value) { this.values.set(key, structuredClone(value)); }
  async setAlarm(value) { this.alarm = value; }
}

class FakeState {
  constructor() { this.storage = new MemoryStorage(); }
  async blockConcurrencyWhile(fn) { return fn(); }
}

class FakeSocket {
  constructor() { this.readyState = 1; this.sent = []; }
  send(value) { this.sent.push(JSON.parse(value)); }
  addEventListener() {}
}

function makeMatch() {
  const state = new FakeState();
  const match = new DarkIslandMatchObject(state, {});
  return { match, state };
}

function register(match, authenticatedUid = null) {
  const socket = new FakeSocket();
  match.clients.set(socket, { userId: null, authenticatedUid, isOwner: false });
  return socket;
}

async function send(match, socket, type, payload, requestId) {
  const connection = match.clients.get(socket);
  if (type === 'join' && connection && connection.authenticatedUid == null) {
    connection.authenticatedUid = payload.userId;
  }
  await match.handleMessage(socket, JSON.stringify({ type, payload, requestId }));
}

async function errorsFor(socket) {
  return socket.sent.filter((m) => m.type === 'error').map((m) => m.payload.code);
}

/// ثلاثة هاربين بأسماء تُقرأ: `z` و`m` و`a`. وترتيب القائمة عمداً **ليس**
/// ترتيب القفز ولا ترتيب الحروف، فلو عاد التعيين إلى العدّ لظهر الفرق.
async function threeRunners(jumpOrder) {
  const { match } = makeMatch();
  const owner = register(match, 'owner');
  const sockets = new Map();
  for (const id of ['z', 'm', 'a']) sockets.set(id, register(match, id));
  match.clients.get(owner).isOwner = true;

  await send(match, owner, 'join', { userId: 'owner', role: 'pending' }, 'j-o');
  for (const id of ['z', 'm', 'a']) {
    await send(match, sockets.get(id), 'join', { userId: id, role: 'pending' }, `j-${id}`);
  }
  await send(match, owner, 'start', {
    ownerId: 'owner',
    guardianId: 'owner',
    // الترتيب المعلن: z ثم m ثم a — وهو ما يُتوقَّع أن يُعيَّن المواقع به.
    runnerIds: ['z', 'm', 'a'],
    spectatorIds: [],
  }, 'start');

  for (const id of jumpOrder) {
    await send(match, sockets.get(id), 'jump_from_plane', {}, `jump-${id}`);
  }
  return { match, sockets };
}

function spawnOf(match, id) {
  const player = match.game.players[id];
  return `${player.region}:${player.distance}`;
}

async function test_spawn_follows_owner_list_not_jump_order() {
  // القفز بترتيب **معاكس** للقائمة: a ثم m ثم z.
  const { match } = await threeRunners(['a', 'm', 'z']);

  assert.equal(spawnOf(match, 'z'), 'north:0', 'z أول القائمة ⇒ الشمالية عند المتر 0');
  assert.equal(spawnOf(match, 'm'), 'south:10', 'm ثاني القائمة ⇒ الجنوبية عند المتر 10');
  assert.equal(spawnOf(match, 'a'), 'east:20', 'a ثالث القائمة ⇒ الشرقية عند المتر 20');

  // والتعيين لا يتغيّر بتغيّر ترتيب القفز — وهذا هو جوهر الإصلاح.
  const reversed = await threeRunners(['z', 'm', 'a']);
  for (const id of ['z', 'm', 'a']) {
    assert.equal(
      spawnOf(reversed.match, id),
      spawnOf(match, id),
      `موقع ${id} تغيّر بتغيّر ترتيب القفز`,
    );
  }
}

async function test_all_runners_get_distinct_spawns() {
  const { match } = await threeRunners(['m', 'a', 'z']);
  const spawns = ['z', 'm', 'a'].map((id) => spawnOf(match, id));
  assert.equal(new Set(spawns).size, spawns.length, 'هاربان في موقع واحد');
}

async function test_jump_position_is_announced_to_the_jumper() {
  const { match, sockets } = await threeRunners(['a']);
  const event = sockets.get('a').sent
    .filter((m) => m.type === 'event' && m.payload.name === 'runner_jumped')
    .at(-1);
  assert.ok(event, 'لا حدث هبوط للهارب');
  // والموقع في الحدث هو نفسه في الحالة — وإلا أُعلن موقع غير الذي وقع.
  assert.equal(event.payload.data.region, match.game.players.a.region);
  assert.equal(event.payload.data.distance, match.game.players.a.distance);
}

async function test_second_jump_returns_already_jumped() {
  const { match, sockets } = await threeRunners(['a']);
  await send(match, sockets.get('a'), 'jump_from_plane', {}, 'jump-a-again');
  const codes = await errorsFor(sockets.get('a'));
  assert.ok(
    codes.includes('already_jumped'),
    `النقرة الثانية يجب أن تُرجع already_jumped، والواقع: ${JSON.stringify(codes)}`,
  );
}

async function test_jump_after_timeout_returns_plane_drop_inactive() {
  const { match, sockets } = await threeRunners(['a']);
  match.game.planeDrop.endsAt = Date.now() - 100;
  await match._alarm();
  await send(match, sockets.get('z'), 'jump_from_plane', {}, 'jump-z-late');
  const codes = await errorsFor(sockets.get('z'));
  assert.ok(
    codes.includes('plane_drop_inactive'),
    `القفز بعد انتهاء المهلة يجب أن يُرجع plane_drop_inactive، والواقع: ${JSON.stringify(codes)}`,
  );
}

async function test_timeout_eliminates_the_unjumped_by_plane_crash() {
  // حارسٌ على السلوك القائم: الإصلاح لا يمسّه، وذكره هنا يمنع أن يُكسر بصمت
  // أثناء تعديل مسار التعيين.
  const { match, sockets } = await threeRunners(['a']);
  match.game.planeDrop.endsAt = Date.now() - 100;
  await match._alarm();
  for (const id of ['z', 'm']) {
    assert.equal(match.game.players[id].health, 0, `${id} لم يُقصَ`);
    assert.equal(match.game.players[id].role, 'spectator');
  }
  assert.equal(match.game.players.a.health, 3, 'من قفز يجب أن يبقى حياً');
  const crash = sockets.get('a').sent
    .filter((m) => m.type === 'event' && m.payload.name === 'runner_defeated')
    .map((m) => m.payload.data.reason);
  assert.deepEqual(crash, ['plane_crash', 'plane_crash']);
}

async function test_plane_drop_timeout_is_scheduled_without_bots() {
  // ع٣: بدء بلا بوتات كان يترك مهلة الإنزال بلا من ينفّذها.
  const { match } = await threeRunners(['a']);
  assert.ok(
    Number.isFinite(match.state.storage.alarm),
    'مهلة الإنزال بلا جدولة ⇒ المباراة تتجمّد بلا رسالة',
  );
}

/// مقبسٌ وهمي **يُسجّل مُلتقِطاته**، فتُقاس حلقة المقبس لا `handleMessage` وحدها.
function fakeSocketPair() {
  const listeners = {};
  const server = {
    readyState: 1,
    sent: [],
    accept() {},
    send(value) { this.sent.push(JSON.parse(value)); },
    addEventListener(name, handler) { (listeners[name] ||= []).push(handler); },
  };
  return { pair: [{}, server], listeners, server };
}

/// طلبٌ بالحدّ الأدنى الذي يقرأه `fetch`: ترويساتٌ بـ`get` وحدها.
///
/// ولا `new Request`: ترويسة `Upgrade` محرّمة على طلبات fetch فتُسقَط بصمت،
/// فيردّ الخادم ٤٢٦ ويصير الفحص أخضر على مسار لم يُنفَّذ.
function fakeRequest(headers) {
  return { headers: { get: (name) => headers[name] ?? null } };
}

/// **`Response` الحقيقي لا يقبل رمز ١٠١، وهذا ما كان يُسقط هذا الملف.**
///
/// الترقية إلى WebSocket تردّ `new Response(null, { status: 101, webSocket })`
/// — وهو صحيح تماماً تحت `workerd` في الإنتاج. لكن حلقة `Response` في undici
/// (وهي المُستعملة هنا تحت Node) ترفض أي رمز خارج ٢٠٠–٥٩٩ وترمي:
///
/// ```text
/// RangeError: init["status"] must be in the range of 200 to 599, inclusive.
/// ```
///
/// فيسقط `fetch` **قبل** أن تُسجَّل حلقة الرسائل، ويبقى الفحص أعمى: مسار
/// `internal_error` — وهو الحارس الذي يمنع تسريب بنية الخادم — بلا أي حراسة
/// فعلية رغم وجود ملف اختبار باسمه. ورمز ١٠١ **لا يُغيَّر في `match.js`** لأن
/// تغييره لإرضاء الاختبار يكسر الترقية في الإنتاج؛ فالاستبدال هنا في الاختبار
/// وحده، ويحاكي ما يفعله `workerd`: يبتلع `webSocket` ويردّ ١٠١ بلا فحص.
///
/// **والمحاكاة تُمرَّر إلى `fetch` نفسه** (لا تُستبدل دالة `fetch`)، فيبقى
/// المفحوص هو مسار الإنتاج كاملاً: فحص `Upgrade`، وفحص الهوية، وتسجيل الملتقِط،
/// وسلسلة `handleMessage`.
function withWorkerdResponse(run) {
  const NativeResponse = globalThis.Response;
  const fake = function Response(body, init) {
    if (init?.webSocket) return { status: 101, webSocket: init.webSocket };
    return new NativeResponse(body, init);
  };
  fake.json = NativeResponse.json?.bind(NativeResponse);
  globalThis.Response = fake;
  return Promise.resolve()
    .then(run)
    .finally(() => {
      globalThis.Response = NativeResponse;
    });
}

async function test_internal_error_keeps_a_stable_key() {
  // **كان يُرسل `error.message` مكان المفتاح** — وهو النداء الوحيد في الملف
  // الذي يفعل ذلك. وأثره ثلاثة: نصّ إنجليزي خام لا يُترجم فيقع اللاعب على
  // «تعذر تنفيذ العملية»؛ واسم داخلي لا يعني له شيئاً؛ وتسريب بنية الخادم.
  const { match } = makeMatch();
  const { pair, listeners, server } = fakeSocketPair();
  const previousPair = globalThis.WebSocketPair;
  const previousError = console.error;
  globalThis.WebSocketPair = function WebSocketPair() { return pair; };
  console.error = () => {}; // التفصيل يُكتب في السجلّ عمداً؛ لا نُلوّث خرج الفحص.
  try {
    await withWorkerdResponse(() => match.fetch(
      fakeRequest({
        Upgrade: 'websocket',
        'x-gameplanet-authenticated-uid': 'u1',
      }),
    ));
    assert.ok(listeners.message?.length, 'لم تُسجَّل حلقة رسائل — الفحص أعمى');
    // **نُرمي من معالج حقيقي**، وهو ما يقع عند أي عطل في أي معالج.
    match.move = () => {
      throw new Error("Cannot read properties of undefined (reading 'phase')");
    };
    listeners.message[0]({ data: JSON.stringify({ type: 'move', payload: {} }) });
    // المُلتقِط يعيد وعداً لا يُنتظر، فالخطأ يصل في دورة لاحقة.
    await new Promise((resolve) => setTimeout(resolve, 0));
  } finally {
    globalThis.WebSocketPair = previousPair;
    console.error = previousError;
  }

  const error = server.sent.filter((m) => m.type === 'error').at(-1);
  assert.ok(error, 'لم تُرسل رسالة خطأ داخلية عند رمي معالج');
  assert.equal(error.payload.code, 'internal_error');
  assert.equal(
    error.payload.messageKey,
    'internal_error',
    'المفتاح غير مستقرّ ⇒ لا نصّ له في القواميس فيقرأ اللاعب «تعذر تنفيذ العملية»',
  );
  assert.ok(
    !JSON.stringify(server.sent).includes('reading'),
    'نصّ جافاسكربت خام تسرّب إلى العميل',
  );
}

await test_spawn_follows_owner_list_not_jump_order();
await test_all_runners_get_distinct_spawns();
await test_jump_position_is_announced_to_the_jumper();
await test_second_jump_returns_already_jumped();
await test_jump_after_timeout_returns_plane_drop_inactive();
await test_timeout_eliminates_the_unjumped_by_plane_crash();
await test_plane_drop_timeout_is_scheduled_without_bots();
await test_internal_error_keeps_a_stable_key();
