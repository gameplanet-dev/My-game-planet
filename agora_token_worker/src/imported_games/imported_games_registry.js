// Imported game routes are generated from reviewed game packages only.
// The registry must return null when no imported game owns the request.
import { handleGameRoute as rockPaperScissorsRoute } from './rock-paper-scissors/route.js';
import { handleGameRoute as darkIslandRoute } from './dark-island/route.js';
import { handleGameRoute as clashOfGeniusesRoute } from './clash-of-geniuses/route.js';
import { handleGameRoute as dominoRoute } from './domino/route.js';
// GAME_IMPORT:IMPORTS

export async function dispatchImportedGameRequest(
  request,
  env,
  url,
  shared,
) {
    if (url.pathname.startsWith('/v1/rock-paper-scissors/')) {
    return rockPaperScissorsRoute(request, env, url, shared);
  }
  if (url.pathname.startsWith('/v1/dark-island/')) {
    return darkIslandRoute(request, env, url, shared);
  }
  if (url.pathname.startsWith('/v1/clash-of-geniuses/')) {
    return clashOfGeniusesRoute(request, env, url, shared);
  }
  if (url.pathname.startsWith('/v1/domino/')) {
    return dominoRoute(request, env, url, shared);
  }
// GAME_IMPORT:ROUTES
  return null;
}

export { RockPaperScissorsMatchObject } from './rock-paper-scissors/match.js';
export { DarkIslandMatchObject } from './dark-island/match.js';
export { ClashOfGeniusesMatchObject } from './clash-of-geniuses/match.js';
export { DominoMatchObject } from './domino/match.js';
// GAME_IMPORT:EXPORTS

/// ربط **نوع الغرفة** باسم الـbinding — السطر الوحيد الذي يعرف الاثنين معاً.
///
/// **ولماذا يلزم هنا لا في `room_presence.js`:** مهلة السماح تُنتهي على الخادم
/// بلا جهاز يرسل، فيُبلَّغ كائن اللعبة بأن عضواً خرج. والخريطة الثابتة في
/// `room_presence.js` تعرف الألعاب الخمس الأساسية وحدها، فأي لعبة مستوردة
/// جديدة كانت تُخرج من التشكيل **بصمت**: المقعد يبقى مشغولاً في مباراة جارية
/// ولا أحد يرسل `remove_player`. وربطٌ في ملفه المولَّد يجعل كل استيراد
/// يُسجّل نفسه تلقائياً، فلا يُنسى.
///
/// **والسطر موسوم بالمعرّف** (`// GAME_IMPORT:<id>`) لأن الإزالة تحذف الأسطر
/// الموسومة وحدها، فيعود الملف بعد الإزالة مطابقاً بايتاً لما كان قبل الاستيراد.
export const IMPORTED_GAME_BINDINGS = {
  rockPaperScissors: 'ROCK_PAPER_SCISSORS_MATCH', // GAME_IMPORT:rock-paper-scissors
  darkIsland: 'DARK_ISLAND_MATCH', // GAME_IMPORT:dark-island
  clashOfGeniuses: 'CLASH_OF_GENIUSES_MATCH', // GAME_IMPORT:clash-of-geniuses
  domino: 'DOMINO_MATCH', // GAME_IMPORT:domino
  // GAME_IMPORT:BINDINGS
};

/// يُعيد **مساحة الأسماء** (Durable Object namespace) لصاحب هذا النوع، أو `null`.
///
/// **والرجوع إلى `null` هو السلوك الآمن:** نداء على كائن لعبة غير موجود لا
/// يمكن «تقريبه» — تخمين اسم من نوع الغرفة كان سيصيب لعبة أخرى في يوم من
/// الأيام. فما لا يُعرف لا يُنادى، والمقعد يبقى مشغولاً كما كان قبل الإصلاح،
/// بدل أن يُشغل مباراة أخرى.
export function resolveImportedGameBinding(env, roomType) {
  if (!env || typeof roomType !== 'string' || roomType === '') return null;
  const bindingName = IMPORTED_GAME_BINDINGS[roomType];
  if (typeof bindingName !== 'string' || bindingName === '') return null;
  const namespace = env[bindingName];
  if (!namespace || typeof namespace.idFromName !== 'function') return null;
  return namespace;
}
