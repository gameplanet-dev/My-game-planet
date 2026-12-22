// اختبار ربط الألعاب المستوردة بإشعار طرد المنقطعين.
//
// **العطل الذي يمنعه:** مهلة السماح تُنتهي على الخادم بلا جهاز يرسل. فيُحذف
// العضو من الغرفة، ويبقى مقعده **مشغولاً في مباراة جارية**: تُحتسب له الأدوار
// والمهل، ويظهر للاعبين «غائب» إلى الأبد. والخريطة الثابتة في `room_presence.js`
// تعرف الألعاب الخمس الأساسية وحدها، فكل لعبة مستوردة كانت خارج النظام.
//
// **والحكم على النداء الفعلي لا على وجود الدالة:** نُسجّل الطلب الواصل إلى
// كائن اللعبة المزيّف، فدالةٌ موجودة لا تُنادى لا تُصلح شيئاً.

import assert from 'node:assert/strict';
import test from 'node:test';

import {
  GAME_ROOM_BINDINGS,
  RoomPresenceObject,
} from '../src/room_presence.js';
import {
  IMPORTED_GAME_BINDINGS,
  resolveImportedGameBinding,
} from '../src/imported_games/imported_games_registry.js';

/// مساحة أسماء مزيّفة تُسجّل كل طلب يصل إليها.
function fakeNamespace(record) {
  return {
    idFromName: (name) => `id:${name}`,
    get: (id) => ({
      fetch: async (request) => {
        record.push({
          id,
          url: request.url,
          internal: request.headers.get('x-gameplanet-internal'),
          uid: request.headers.get('x-gameplanet-user-id'),
        });
        return new Response('ok');
      },
    }),
  };
}

function fakeState() {
  const store = new Map();
  return {
    storage: {
      get: async (key) => store.get(key),
      put: async (key, value) => {
        store.set(key, value);
      },
    },
  };
}

test('كل لعبة مستوردة تُحلّ إلى مساحة أسمائها من env', () => {
  const record = [];
  const env = {};
  for (const [roomType, binding] of Object.entries(IMPORTED_GAME_BINDINGS)) {
    env[binding] = fakeNamespace(record);
    assert.equal(
      resolveImportedGameBinding(env, roomType),
      env[binding],
      `نوع الغرفة ${roomType} يجب أن يُحلّ إلى ${binding}`,
    );
  }
  assert.ok(record.length === 0, 'الحلّ نفسه لا يرسل طلباً');
});

test('نوع غرفة غير معروف يُعيد null ولا يخمّن', () => {
  const env = { DARK_ISLAND_MATCH: fakeNamespace([]) };
  assert.equal(resolveImportedGameBinding(env, 'notAnImportedGame'), null);
  assert.equal(resolveImportedGameBinding(env, ''), null);
  assert.equal(resolveImportedGameBinding(env, null), null);
  assert.equal(resolveImportedGameBinding(null, 'darkIsland'), null);
});

test('binding معلن في الخريطة وغائب عن env يُعيد null', () => {
  assert.equal(resolveImportedGameBinding({}, 'darkIsland'), null);
});

test('قيمة ليست Durable Object namespace تُرفض', () => {
  const env = { DARK_ISLAND_MATCH: { notANamespace: true } };
  assert.equal(resolveImportedGameBinding(env, 'darkIsland'), null);
});

test('الخريطتان لا تتناقضان في الألعاب المستوردة', () => {
  // التكرار مقصود (الخريطة الثابتة تخدم الألعاب الأساسية)، لكن **التناقض**
  // عطل: نوعان يقودان إلى كائنين مختلفين لنفس الغرفة.
  for (const [roomType, binding] of Object.entries(IMPORTED_GAME_BINDINGS)) {
    const staticBinding = GAME_ROOM_BINDINGS[roomType];
    if (staticBinding === undefined) continue;
    assert.equal(
      staticBinding,
      binding,
      `نوع الغرفة ${roomType} مربوط بـ${staticBinding} في room_presence و${binding} في السجل`,
    );
  }
});

test('انقضاء المهلة يُبلّغ كائن اللعبة المستوردة بالعضو المطرود', async () => {
  const record = [];
  const env = { DARK_ISLAND_MATCH: fakeNamespace(record) };
  const object = new RoomPresenceObject(fakeState(), env);
  await object.notifyGameServerMemberRemoved(
    'room-42',
    { type: { stringValue: 'darkIsland' } },
    'user-7',
  );
  assert.equal(record.length, 1, 'يجب أن يصل طلب واحد إلى كائن اللعبة');
  assert.equal(record[0].internal, 'room-presence');
  assert.equal(record[0].uid, 'user-7');
  assert.equal(record[0].id, 'id:room-42', 'الطلب يذهب إلى كائن الغرفة نفسها');
  assert.match(record[0].url, /\/member-removed$/);
});

test('لعبة مستوردة بلا binding في env لا تُسقط الطرد', async () => {
  const object = new RoomPresenceObject(fakeState(), {});
  await object.notifyGameServerMemberRemoved(
    'room-42',
    { type: { stringValue: 'darkIsland' } },
    'user-7',
  );
});

test('اللعبة المستوردة تصل حتى لو غابت عن الخريطة الثابتة', async () => {
  // **هذا هو الاختبار الذي يُثبت الاحتياط لا وجوده.** الألعاب الثلاث
  // المستوردة اليوم مذكورة في الخريطة الثابتة أيضاً، فاختبارٌ يمرّ بها لا
  // يمسّ `resolveImportedGameBinding` إطلاقاً. فنُزيل القيد الثابت مؤقتاً —
  // وهو الحالة التي ستكون عليها **أول لعبة يضيفها المطور** — ونتحقّق أن
  // الإشعار يصل مع ذلك.
  const record = [];
  const env = { DARK_ISLAND_MATCH: fakeNamespace(record) };
  const saved = GAME_ROOM_BINDINGS.darkIsland;
  delete GAME_ROOM_BINDINGS.darkIsland;
  try {
    await new RoomPresenceObject(fakeState(), env).notifyGameServerMemberRemoved(
      'room-9',
      { type: { stringValue: 'darkIsland' } },
      'user-3',
    );
  } finally {
    GAME_ROOM_BINDINGS.darkIsland = saved;
  }
  assert.equal(
    record.length,
    1,
    'سجل الألعاب المستوردة يجب أن يُغني عن الخريطة الثابتة',
  );
  assert.equal(record[0].uid, 'user-3');
});

test('غرفة بلا نوع معروف لا ترسل طلباً إلى أي كائن', async () => {
  const record = [];
  const object = new RoomPresenceObject(fakeState(), {
    DARK_ISLAND_MATCH: fakeNamespace(record),
  });
  await object.notifyGameServerMemberRemoved(
    'room-42',
    { type: { stringValue: '' } },
    'user-7',
  );
  await object.notifyGameServerMemberRemoved('room-42', {}, 'user-7');
  assert.equal(record.length, 0);
});
