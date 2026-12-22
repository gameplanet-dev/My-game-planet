import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

import {
  BOTS_PER_LOCALE,
  chooseRandomBot,
  handleSharedBotMessage,
  HARD_BOTS_PER_LOCALE,
  NORMAL_BOTS_PER_LOCALE,
  UNIVERSAL_BOT_CATALOG,
} from '../src/game_bots.js';
import { injectUniversalBotsSupport } from '../../tool/game_import/universal_bots_injector.mjs';
import {
  botsImplementationProblems,
  validateImplementationQuality,
} from '../../tool/game_import/quality_gate.mjs';

const here = dirname(fileURLToPath(import.meta.url));
const workerSrc = join(here, '..', 'src');

// ١ — ٢٠ بوتاً عاماً لكل لغة من اللغات الأربع، بلا أي أسماء خاصة بلعبة واحدة.
const forbiddenGameTerms = [
  'الكرة',
  'الجرس',
  'المرمى',
  'الهدف',
  'الرميات',
  'الصد',
  'المالية',
  'الأسهم',
  'الميزانية',
  'التداول',
  'الجزيرة',
  'الغابة',
  'Ball',
  'Goal',
  'Bell',
  'Thrower',
  'Ballon',
  'Cloches',
  'But',
  'Balón',
  'Campanas',
  'Gol',
  'Finance',
  'Financier',
  'Financiero',
  'Forest',
  'Island',
  'Forêt',
  'Bosque',
];

for (const locale of ['ar', 'fr', 'en', 'es']) {
  const names = UNIVERSAL_BOT_CATALOG[locale];
  assert.equal(names.length, 20, `${locale} يجب أن يحمل ٢٠ بوتاً`);
  assert.equal(new Set(names).size, 20, `لا تكرار في أسماء ${locale}`);
  for (const name of names) {
    for (const term of forbiddenGameTerms) {
      assert.equal(
        name.includes(term),
        false,
        `الاسم «${name}» في ${locale} ما يزال مرتبطاً بلعبة معينة (${term})`,
      );
    }
  }
}

// ٢ — ١٠ بوتات عادي + ١٠ بوتات صعب لكل لغة (٨٠ بوتاً بالإجمال، بلا تداخل بين المستويين).
assert.equal(BOTS_PER_LOCALE, 20);
assert.equal(NORMAL_BOTS_PER_LOCALE, 10);
assert.equal(HARD_BOTS_PER_LOCALE, 10);

for (const locale of ['ar', 'fr', 'en', 'es']) {
  const normalIds = [];
  for (let i = 0; i < 10; i += 1) {
    const bot = chooseRandomBot(locale, normalIds, 'normal');
    assert.ok(bot, `تعذّر اختيار البوت العادي #${i + 1} للغة ${locale}`);
    assert.match(bot.displayName, /@bot$/);
    assert.equal(bot.difficulty, 'standard');
    assert.equal(normalIds.includes(bot.id), false);
    normalIds.push(bot.id);
  }
  assert.equal(chooseRandomBot(locale, normalIds, 'normal'), null);

  const hardIds = [];
  for (let i = 0; i < 10; i += 1) {
    const bot = chooseRandomBot(locale, hardIds, 'hard');
    assert.ok(bot, `تعذّر اختيار البوت الصعب #${i + 1} للغة ${locale}`);
    assert.match(bot.displayName, /@bot$/);
    assert.equal(bot.difficulty, 'champion');
    assert.equal(hardIds.includes(bot.id), false);
    hardIds.push(bot.id);
  }
  assert.equal(chooseRandomBot(locale, hardIds, 'hard'), null);

  // العشرة العادية لا تتقاطع مع العشرة الصعبة.
  const overlap = normalIds.filter((id) => hardIds.includes(id));
  assert.deepEqual(overlap, []);
}

// ٣ — جميع الألعاب الخمس تستعمل المصدر الموحّد game_bots.js بلا قوائم مكررة.
for (const relPath of [
  'goalball_match.js',
  'ninety_nine_match.js',
  'imported_games/rock-paper-scissors/match.js',
  'imported_games/dark-island/match.js',
  'imported_games/clash-of-geniuses/match.js',
]) {
  const source = readFileSync(join(workerSrc, relPath), 'utf8');
  assert.match(
    source,
    /game_bots\.js/,
    `${relPath} لا يستورد قائمة البوتات الموحّدة game_bots.js`,
  );
}

const darkIslandSource = readFileSync(
  join(workerSrc, 'imported_games/dark-island/match.js'),
  'utf8',
);
assert.equal(darkIslandSource.includes('DARK_ISLAND_BOT_NAMES'), false);

const cogSource = readFileSync(
  join(workerSrc, 'imported_games/clash-of-geniuses/match.js'),
  'utf8',
);
assert.equal(cogSource.includes('botCatalog'), false);

// ٤ — معالج البوتات المشترك يدعم الإضافة والطرد والحظر وفك الحظر على البوتات الـ ٨٠.
{
  const target = { bots: [], bannedBots: [] };
  const sent = [];
  const broadcasted = [];
  const fakeSock = {};
  const send = (sock, data) => sent.push({ sock, data });
  const broadcast = (data) => broadcasted.push(data);

  // غير المالك يُرفض
  assert.equal(
    handleSharedBotMessage({
      target,
      socket: fakeSock,
      isOwner: false,
      message: { type: 'add_bot', payload: { difficulty: 'normal', languageCode: 'fr' } },
      send,
      broadcast,
    }),
    true,
  );
  assert.equal(sent.at(-1).data.message, 'owner_only');

  // إضافة ١٠ عادي + ١٠ صعب بالفرنسية عبر المعالج المشترك
  for (let i = 0; i < 10; i += 1) {
    handleSharedBotMessage({
      target,
      socket: fakeSock,
      isOwner: true,
      message: { type: 'add_bot', payload: { difficulty: 'normal', languageCode: 'fr' } },
      send,
      broadcast,
    });
    handleSharedBotMessage({
      target,
      socket: fakeSock,
      isOwner: true,
      message: { type: 'add_bot', payload: { difficulty: 'hard', languageCode: 'fr' } },
      send,
      broadcast,
    });
  }
  assert.equal(target.bots.length, 20);
  const firstBotId = target.bots[0].id;
  handleSharedBotMessage({
    target,
    socket: fakeSock,
    isOwner: true,
    message: { type: 'ban_bot', payload: { botId: firstBotId } },
    send,
    broadcast,
  });
  assert.equal(target.bots.length, 19);
  assert.equal(target.bannedBots[0].id, firstBotId);
  handleSharedBotMessage({
    target,
    socket: fakeSock,
    isOwner: true,
    message: { type: 'unban_bot', payload: { botId: firstBotId } },
    send,
    broadcast,
  });
  assert.equal(target.bannedBots.length, 0);
}

// ٥ — حاقن المولّد يضيف البوتات الـ ٨٠ تلقائياً لأي حزمة لا تحتوي كود بوتات.
{
  const minimalClient = `
class GameLiveClient {
  Future<void> _send(Map<String, dynamic> data) async {}
  void _onMsg(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) return;
  }
}
`;
  const minimalActions = `
import 'package:flutter/material.dart';
Future<void> ensureConnection({required Room room}) async {}
Future<void> showGameStartGame({required BuildContext context, required Room room, required String currentUserId}) async {}
`;
  const minimalMatch = `
export class MinimalMatchObject {
  static adminCommands = new Set(['start_game']);
  async handleMessage(session, message) {
    switch (message.type) {
      case 'join': break;
      default: break;
    }
  }
}
`;
  const res = injectUniversalBotsSupport({
    specification: { features: { bots: true } },
    clientText: minimalClient,
    roomActionsText: minimalActions,
    stringsPayload: { 'لعبة': { en: 'Game', fr: 'Jeu', es: 'Juego' } },
    matchText: minimalMatch,
    protocol: { clientToServer: ['join'], serverToClient: ['snapshot'] },
    traceabilityText: '# R-001',
  });
  assert.equal(res.injected.length, 5);
  assert.match(res.clientText, /void addBot\(/);
  assert.match(res.clientText, /_syncSharedBots\(decoded\);/);
  assert.match(res.roomActionsText, /Future<void> showGameAddBot\(/);
  assert.match(res.roomActionsText, /List<Map<String, dynamic>> botParticipants\(/);
  assert.match(res.matchText, /game_bots\.js/);
  assert.match(res.matchText, /handleSharedBotMessage/);
  assert.ok(res.protocol.clientToServer.includes('add_bot'));
  assert.ok(res.protocol.serverToClient.includes('bot_room_banned'));
  assert.ok(res.stringsPayload['إضافة بوت']?.en === 'Add Bot');

  // ٦ — بوابة الجودة ترفض حزمة features.bots=true إذا اكتفت بإدارة اللوبي دون إشراك البوت في اللعب الفعلي.
  const inertProblems = botsImplementationProblems({
    botsEnabled: true,
    matchText: res.matchText,
  });
  assert.equal(inertProblems.length, 1);

  assert.throws(
    () =>
      validateImplementationQuality({
        panelText: 'class GamePanel {} Semantics(container: true, label: "btn", child: ElevatedButton())',
        clientText: `
          class GameLiveClient {
            static GameLiveClient getForRoom(room) => this;
            static void disposeForRoom(id) {}
            Future<void> ensureConnected() async {}
            Stream<Map<String, dynamic>> get events => Stream.empty();
            replacePlayer() {}
            reconnectDelay() {}
            addBot() {}
          }
          const Authorization = 'Bearer';
        `,
        roomActionsText: `
          showGameHowToPlay() {}
          showGameStartGame() {}
          showGameAddBot() {}
          botParticipants() => [];
          activePlayerIds() => {};
          replacePlayer() {}
          ensureConnection() {}
          events() => Stream.empty();
          announcementFor() => null;
          liveStatus() => 'waiting';
          isPlayingMatch() => false;
          disposeForRoom() {}
        `,
        matchText: `${res.matchText}\n// just lobby`,
        routeText: 'verifyFirebaseUser(); verifyRoomMembership(); export async function handleGameRoute() {}',
        flutterTestText: 'test("ok", () { expect(1, 1); });',
        workerTestText: `
          import { MinimalMatchObject } from '../worker/match.js';
          test('start', () { assert.ok(MinimalMatchObject); });
        `,
        protocol: {
          clientToServer: ['join'],
          serverToClient: ['snapshot'],
          requiredScenarios: ['start'],
        },
        binding: 'MINIMAL_MATCH',
        workerClassName: 'MinimalMatchObject',
        botsEnabled: true,
      }),
    /this\.bots/,
  );

  // وعندما تُدمَج this.bots في بدء المباراة وحركة البوتات تمرّ البوابة بنجاح.
  const activeMatchText = `
    ${res.matchText}
    function startGameplay() {
      const active = [...this.bots.map((b) => ({ id: b.id, isBot: true }))];
      return active;
    }
  `;
  assert.deepEqual(
    botsImplementationProblems({ botsEnabled: true, matchText: activeMatchText }),
    [],
  );
}

console.log('universal bots contract checks passed');
