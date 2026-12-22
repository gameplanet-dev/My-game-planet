/**
 * حقن نظام البوتات الـ ٨٠ الموحّد تلقائياً عند استيراد أي لعبة جديدة
 * (١٠ بوتات عادي + ١٠ بوتات صعب × ٤ لغات: ar, fr, en, es).
 *
 * يجعل مؤلف اللعبة معفياً من كتابة قوائم بوتات أو أسلاك الغرفة المشتركة
 * يدوياً؛ يكفي اختيار تفعيل البوتات عند الاستيراد ليُوصَل العميل وإجراءات
 * الغرفة وWorker وملف الترجمات بالمصدر الموحّد `game_bots.js`.
 */
import { dartFunctionBody } from './room_integration.mjs';

function hasDartFunction(source, name) {
  return dartFunctionBody(source, name) !== null;
}

export const SHARED_BOT_STRINGS = {
  'إضافة بوت': {
    en: 'Add Bot',
    fr: 'Ajouter un bot',
    es: 'Añadir bot',
  },
  'عادي': {
    en: 'Normal',
    fr: 'Normal',
    es: 'Normal',
  },
  'صعب': {
    en: 'Hard',
    fr: 'Difficile',
    es: 'Difícil',
  },
  'انضم بوت إلى الغرفة.': {
    en: 'A bot joined the room.',
    fr: 'Un bot a rejoint le salon.',
    es: 'Un bot se unió a la sala.',
  },
  'تم طرد البوت من الغرفة.': {
    en: 'The bot was removed from the room.',
    fr: 'Le bot a été expulsé du salon.',
    es: 'El bot fue expulsado de la sala.',
  },
  'تم حظر البوت من هذه الغرفة.': {
    en: 'The bot was banned from this room.',
    fr: 'Le bot a été banni de ce salon.',
    es: 'El bot ha sido bloqueado en esta sala.',
  },
  'تم فك حظر البوت من هذه الغرفة.': {
    en: 'The bot was unbanned from this room.',
    fr: 'Le bot a été débanni de ce salon.',
    es: 'El bot fue desbloqueado en esta sala.',
  },
  'لا توجد بوتات متاحة لهذه الغرفة.': {
    en: 'No bots are available for this room.',
    fr: 'Aucun bot disponible pour ce salon.',
    es: 'No hay bots disponibles para esta sala.',
  },
};

function findMatchingBrace(source, openIndex) {
  let depth = 0;
  for (let i = openIndex; i < source.length; i += 1) {
    const ch = source[i];
    if (ch === '{') depth += 1;
    else if (ch === '}') {
      depth -= 1;
      if (depth === 0) return i;
    }
  }
  return -1;
}

function injectSharedStrings(stringsPayload) {
  const next = structuredClone(stringsPayload ?? {});
  let addedCount = 0;
  for (const [key, translations] of Object.entries(SHARED_BOT_STRINGS)) {
    if (!next[key] || typeof next[key] !== 'object') {
      next[key] = { ...translations };
      addedCount += 1;
      continue;
    }
    for (const lang of ['en', 'fr', 'es']) {
      if (typeof next[key][lang] !== 'string' || !next[key][lang].trim()) {
        next[key][lang] = translations[lang];
        addedCount += 1;
      }
    }
  }
  return { payload: next, changed: addedCount > 0 };
}

function injectIntoGameLiveClient(clientText) {
  const missingCore =
    !/botParticipant\b/.test(clientText) ||
    !/bannedBots\b/.test(clientText) ||
    !/void\s+addBot\s*\(/.test(clientText) ||
    !/void\s+banBot\s*\(/.test(clientText) ||
    !/void\s+unbanBot\s*\(/.test(clientText) ||
    !/void\s+kickBot\s*\(/.test(clientText);
  if (!missingCore) {
    return { text: clientText, changed: false };
  }

  const classMatch = clientText.match(/class\s+GameLiveClient\b[^{]*\{/);
  if (!classMatch) {
    return { text: clientText, changed: false };
  }
  const classClose = findMatchingBrace(
    clientText,
    classMatch.index + classMatch[0].length - 1,
  );
  if (classClose < 0) {
    return { text: clientText, changed: false };
  }

  const partsToInject = [];
  if (!/\b_sharedBots\b/.test(clientText)) {
    partsToInject.push(`  List<Map<String, dynamic>> _sharedBots = const [];`);
  }
  if (!/\bList<Map<String,\s*dynamic>>\s+get\s+bots\b/.test(clientText)) {
    partsToInject.push(`  List<Map<String, dynamic>> get bots => _sharedBots;`);
  }
  if (!/\bbotParticipant\b/.test(clientText)) {
    partsToInject.push(`  Map<String, dynamic>? get botParticipant {
    if (_sharedBots.isNotEmpty) return _sharedBots.first;
    final bot = snapshot['bot'];
    return bot is Map ? Map<String, dynamic>.from(bot) : null;
  }`);
  }
  if (!/\bbannedBots\b/.test(clientText)) {
    partsToInject.push(`  List<Map<String, dynamic>> _sharedBannedBots = const [];
  List<Map<String, dynamic>> get bannedBots => _sharedBannedBots;`);
  }
  if (!/void\s+addBot\s*\(/.test(clientText)) {
    partsToInject.push(`  void addBot({required String difficulty, String languageCode = 'ar'}) {
    _send({
      'type': 'add_bot',
      'payload': {'difficulty': difficulty, 'languageCode': languageCode},
    });
  }`);
  }
  if (!/void\s+removeBot\s*\(/.test(clientText)) {
    partsToInject.push(`  void removeBot() => _send({'type': 'remove_bot'});`);
  }
  if (!/void\s+banBot\s*\(/.test(clientText)) {
    partsToInject.push(`  void banBot(String botId) {
    _send({'type': 'ban_bot', 'payload': {'botId': botId}});
  }`);
  }
  if (!/void\s+unbanBot\s*\(/.test(clientText)) {
    partsToInject.push(`  void unbanBot(String botId) {
    _send({'type': 'unban_bot', 'payload': {'botId': botId}});
  }`);
  }
  if (!/void\s+kickBot\s*\(/.test(clientText)) {
    partsToInject.push(`  void kickBot(String botId) {
    _send({'type': 'remove_bot', 'payload': {'botId': botId}});
  }`);
  }
  if (!/\b_syncSharedBots\s*\(/.test(clientText)) {
    partsToInject.push(`  void _syncSharedBots(Map<String, dynamic> decoded) {
    final type = decoded['type'];
    if (type == 'snapshot' && decoded['state'] is Map) {
      final state = decoded['state'] as Map;
      final rawBots = state['bots'];
      if (rawBots is List) {
        _sharedBots = rawBots.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList();
      } else if (state['bot'] is Map) {
        _sharedBots = <Map<String, dynamic>>[Map<String, dynamic>.from(state['bot'] as Map)];
      }
      final rawBanned = state['bannedBots'];
      if (rawBanned is List) {
        _sharedBannedBots = rawBanned.whereType<Map>().map((m) => Map<String, dynamic>.from(m)).toList();
      }
    } else if (type == 'bot_added' && decoded['bot'] is Map) {
      final added = Map<String, dynamic>.from(decoded['bot'] as Map);
      final id = added['id'] as String?;
      if (id == null || !_sharedBots.any((b) => b['id'] == id)) {
        _sharedBots = <Map<String, dynamic>>[..._sharedBots, added];
      }
    } else if (type == 'bot_removed') {
      final botId = decoded['botId'] as String?;
      _sharedBots = botId == null
          ? (_sharedBots.length <= 1 ? const [] : _sharedBots.sublist(0, _sharedBots.length - 1))
          : _sharedBots.where((b) => b['id'] != botId).toList();
    } else if (type == 'bot_room_banned') {
      final botId = decoded['botId'] as String?;
      if (botId != null) {
        _sharedBots = _sharedBots.where((b) => b['id'] != botId).toList();
        final entry = decoded['bot'] is Map
            ? Map<String, dynamic>.from(decoded['bot'] as Map)
            : <String, dynamic>{'id': botId, 'name': botId, 'isBot': true};
        if (!_sharedBannedBots.any((b) => b['id'] == botId)) {
          _sharedBannedBots = <Map<String, dynamic>>[..._sharedBannedBots, entry];
        }
      }
    } else if (type == 'bot_room_unbanned') {
      final botId = decoded['botId'] as String?;
      if (botId != null) {
        _sharedBannedBots = _sharedBannedBots.where((b) => b['id'] != botId).toList();
      }
    }
  }`);
  }

  let next =
    clientText.slice(0, classClose) +
    '\n' +
    partsToInject.join('\n\n') +
    '\n' +
    clientText.slice(classClose);

  // ربط مزامنة البوتات بمستمع الرسائل إن وُجد decoded ولم تُربط بعد
  if (!next.includes('_syncSharedBots(decoded)')) {
    const decodedHook = next.match(/if\s*\(\s*decoded\s+is!\s*Map<String,\s*dynamic>\s*\)\s*return\s*;/);
    if (decodedHook) {
      const insertAt = decodedHook.index + decodedHook[0].length;
      next = `${next.slice(0, insertAt)}\n          _syncSharedBots(decoded);${next.slice(insertAt)}`;
    }
  }

  return { text: next, changed: true };
}

function injectIntoRoomActions(roomActionsText) {
  const blocks = [];
  if (!hasDartFunction(roomActionsText, 'showGameAddBot')) {
    blocks.push(`Future<void> showGameAddBot({
  required BuildContext context,
  required Room room,
  required String currentUserId,
}) async {
  if (!room.isOwner(currentUserId)) return;
  final client = GameLiveClient.getForRoom(room);
  await showModalBottomSheet<void>(
    context: context,
    isDismissible: false,
    builder: (dialogContext) {
      final strings = AppStrings.of(dialogContext);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.text('إضافة بوت'),
                style: Theme.of(dialogContext).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ListTile(
                title: Text(strings.text('عادي')),
                onTap: () {
                  final lang = Localizations.localeOf(dialogContext).languageCode;
                  Navigator.of(dialogContext).pop();
                  client.addBot(difficulty: 'normal', languageCode: lang);
                },
              ),
              ListTile(
                title: Text(strings.text('صعب')),
                onTap: () {
                  final lang = Localizations.localeOf(dialogContext).languageCode;
                  Navigator.of(dialogContext).pop();
                  client.addBot(difficulty: 'hard', languageCode: lang);
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}`);
  }

  if (!hasDartFunction(roomActionsText, 'botParticipants')) {
    blocks.push(`List<Map<String, dynamic>> botParticipants({required Room room}) {
  final client = GameLiveClient.getForRoom(room);
  return client.bots.isNotEmpty
      ? client.bots
      : (client.botParticipant == null
          ? const <Map<String, dynamic>>[]
          : <Map<String, dynamic>>[client.botParticipant!]);
}`);
  }
  if (!hasDartFunction(roomActionsText, 'bannedBots')) {
    blocks.push(`List<Map<String, dynamic>> bannedBots({required Room room}) =>
    GameLiveClient.getForRoom(room).bannedBots;`);
  }
  if (!hasDartFunction(roomActionsText, 'banBot')) {
    blocks.push(`void banBot({required Room room, required String botId}) =>
    GameLiveClient.getForRoom(room).banBot(botId);`);
  }
  if (!hasDartFunction(roomActionsText, 'unbanBot')) {
    blocks.push(`void unbanBot({required Room room, required String botId}) =>
    GameLiveClient.getForRoom(room).unbanBot(botId);`);
  }
  if (!hasDartFunction(roomActionsText, 'kickBot')) {
    blocks.push(`void kickBot({required Room room, required String botId}) =>
    GameLiveClient.getForRoom(room).kickBot(botId);`);
  }

  if (blocks.length === 0) {
    return { text: roomActionsText, changed: false };
  }

  let next = roomActionsText;
  if (!next.includes("package:gameplanet/src/core/l10n/app_strings.dart")) {
    const firstImport = next.match(/^import\s+[^;]+;\n/m);
    if (firstImport) {
      const at = firstImport.index + firstImport[0].length;
      next =
        next.slice(0, at) +
        "import 'package:gameplanet/src/core/l10n/app_strings.dart';\n" +
        next.slice(at);
    } else {
      next = "import 'package:gameplanet/src/core/l10n/app_strings.dart';\n" + next;
    }
  }

  return {
    text: `${next.trimEnd()}\n\n// ── البوتات الـ ٨٠ الموحّدة (حقن تلقائي من المولّد) ───────────────────\n${blocks.join('\n\n')}\n`,
    changed: true,
  };
}

function injectIntoWorkerMatch(matchText) {
  if (/game_bots\.js/.test(matchText)) {
    return { text: matchText, changed: false };
  }

  let next = `import { handleSharedBotMessage, publicBot } from '../../game_bots.js';\n${matchText}`;

  const adminMatch = next.match(/(static\s+adminCommands\s*=\s*new\s+Set\(\s*\[)([\s\S]*?)(\]\s*\))/);
  if (adminMatch) {
    const missingAdmin = ['add_bot', 'remove_bot', 'ban_bot', 'unban_bot']
      .filter((cmd) => !adminMatch[2].includes(`'${cmd}'`));
    if (missingAdmin.length > 0) {
      const additions = missingAdmin.map((cmd) => `\n    '${cmd}',`).join('');
      next =
        next.slice(0, adminMatch.index + adminMatch[1].length) +
        adminMatch[2] +
        additions +
        next.slice(adminMatch.index + adminMatch[1].length + adminMatch[2].length);
    }
  }

  const staticAnchor = next.match(/export\s+class\s+[A-Za-z0-9_]+\s*\{/);
  if (staticAnchor) {
    const at = staticAnchor.index + staticAnchor[0].length;
    next =
      next.slice(0, at) +
      `\n  static sharedBotProtocol = ['add_bot', 'remove_bot', 'ban_bot', 'unban_bot', 'bot_added', 'bot_removed', 'bot_room_banned', 'bot_room_unbanned'];\n` +
      next.slice(at);
  }

  // حقن الموزّع المشترك إمّا في handleMessage أو في مستمع WebSocket مباشرة
  const handleMsgMatch = next.match(/async\s+handleMessage\s*\(\s*([A-Za-z_$][\w$]*)\s*,\s*([A-Za-z_$][\w$]*)\s*\)\s*\{/);
  if (handleMsgMatch) {
    const [full, sessionVar, messageVar] = handleMsgMatch;
    const at = handleMsgMatch.index + full.length;
    const hook = `\n    if (handleSharedBotMessage({\n      target: this,\n      socket: ${sessionVar}?.socket ?? ${sessionVar},\n      isOwner: Boolean(${sessionVar}?.isOwner),\n      message: ${messageVar},\n      send: (sock, data) => typeof this.send === 'function' ? this.send(sock, data) : sock?.send?.(JSON.stringify(data)),\n      broadcast: (data) => typeof this.broadcast === 'function' ? this.broadcast(data) : (${sessionVar}?.socket ?? ${sessionVar})?.send?.(JSON.stringify(data)),\n    })) {\n      return;\n    }\n`;
    next = next.slice(0, at) + hook + next.slice(at);
    return { text: next, changed: true };
  }

  // بديل لأسلوب المستمع المباشر (مثال: JSON.parse(event.data))
  const parseMatch = next.match(/(?:const|let)\s+([A-Za-z_$][\w$]*)\s*=\s*JSON\.parse\s*\([^)]+\)\s*;/);
  if (parseMatch) {
    const varName = parseMatch[1];
    // نبحث عن نهاية try { ... } إن كانت INSIDE try
    const afterParse = next.slice(parseMatch.index + parseMatch[0].length);
    const catchMatch = afterParse.match(/\n\s*\}\s*catch\s*\([^)]*\)\s*\{[\s\S]*?\}\s*/);
    const insertAt = catchMatch
      ? parseMatch.index + parseMatch[0].length + catchMatch.index + catchMatch[0].length
      : parseMatch.index + parseMatch[0].length;
    const hook = `\n      if (handleSharedBotMessage({\n        target: this,\n        socket: typeof server !== 'undefined' ? server : null,\n        isOwner: typeof isOwner !== 'undefined' ? Boolean(isOwner) : true,\n        message: ${varName},\n        send: (sock, data) => { try { sock?.send?.(JSON.stringify(data)); } catch (_) {} },\n        broadcast: (data) => {\n          if (typeof this.broadcast === 'function') this.broadcast(data);\n          else { try { (typeof server !== 'undefined' ? server : null)?.send?.(JSON.stringify(data)); } catch (_) {} }\n        },\n      })) {\n        return;\n      }\n`;
    next = next.slice(0, insertAt) + hook + next.slice(insertAt);
    return { text: next, changed: true };
  }

  return { text: next, changed: true };
}

function mergeProtocolAndTraceability({ protocol, traceabilityText, includeBots }) {
  if (!includeBots) {
    return { protocol, traceabilityText, changed: false };
  }
  const nextProtocol = structuredClone(protocol);
  const clientMessages = new Set(nextProtocol.clientToServer ?? []);
  const serverMessages = new Set(nextProtocol.serverToClient ?? []);
  let changed = false;

  for (const msg of ['add_bot', 'remove_bot', 'ban_bot', 'unban_bot']) {
    if (!clientMessages.has(msg)) {
      clientMessages.add(msg);
      changed = true;
    }
  }
  for (const msg of ['bot_added', 'bot_removed', 'bot_room_banned', 'bot_room_unbanned']) {
    if (!serverMessages.has(msg)) {
      serverMessages.add(msg);
      changed = true;
    }
  }
  nextProtocol.clientToServer = [...clientMessages];
  nextProtocol.serverToClient = [...serverMessages];

  let nextTraceability = traceabilityText;
  for (const msg of [...nextProtocol.clientToServer, ...nextProtocol.serverToClient]) {
    if (!nextTraceability.includes(msg)) {
      nextTraceability += `\n| R-BOT | البوتات الـ ٨٠ الموحّدة (${msg}) | game_bots.js / match.js | ${msg} | universal_bots_contract_test |\n`;
      changed = true;
    }
  }
  return { protocol: nextProtocol, traceabilityText: nextTraceability, changed };
}

export function injectUniversalBotsSupport({
  specification,
  clientText,
  roomActionsText,
  stringsPayload,
  matchText,
  protocol,
  traceabilityText,
}) {
  const botsEnabled = specification?.features?.bots === true;
  if (!botsEnabled) {
    return {
      clientText,
      roomActionsText,
      stringsPayload,
      matchText,
      protocol,
      traceabilityText,
      injected: [],
    };
  }

  const injected = [];
  const stringsResult = injectSharedStrings(stringsPayload);
  if (stringsResult.changed) injected.push('strings.json');

  const clientResult = injectIntoGameLiveClient(clientText);
  if (clientResult.changed) injected.push('game_live_client.dart');

  const actionsResult = injectIntoRoomActions(roomActionsText);
  if (actionsResult.changed) injected.push('room_actions.dart');

  const matchResult = injectIntoWorkerMatch(matchText);
  if (matchResult.changed) injected.push('worker/match.js');

  const protoResult = mergeProtocolAndTraceability({
    protocol,
    traceabilityText,
    includeBots: true,
  });
  if (protoResult.changed) injected.push('protocol/traceability');

  return {
    clientText: clientResult.text,
    roomActionsText: actionsResult.text,
    stringsPayload: stringsResult.payload,
    matchText: matchResult.text,
    protocol: protoResult.protocol,
    traceabilityText: protoResult.traceabilityText,
    injected,
  };
}
