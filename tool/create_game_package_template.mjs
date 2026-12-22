/**
 * Creates a local, editable GamePlanet game-package starter.
 * This tool creates files only; it never touches the GamePlanet registries
 * and never executes, imports, tests, or deploys package code.
 */
import { mkdir, writeFile, access } from 'node:fs/promises';
import { constants as fsConstants } from 'node:fs';
import path from 'node:path';
import process from 'node:process';
import { createInterface } from 'node:readline/promises';

function usage(exitCode = 0) {
  console.log(`
إنشاء قالب حزمة لعبة GamePlanet

الاستخدام:
  node tool/create_game_package_template.mjs --id <game-id> --room-type <roomType> --directory <مجلد_الحزم> [خيارات]

خيارات إضافية:
  --bots              تفعيل ميزة البوتات في البيان (افتراضياً: معطلة)
  --spectators        تفعيل ميزة المتفرجين في البيان (افتراضياً: معطلة)
  --teams             تفعيل ميزة الفرق في البيان (افتراضياً: معطلة)
  --min-players <num> الحد الأدنى لعدد اللاعبين (افتراضياً: 2)
  --max-players <num> الحد الأقصى لعدد اللاعبين (افتراضياً: 2)

مثال:
  node tool/create_game_package_template.mjs --id domino --room-type domino --directory C:\\GamePlanetPackages --spectators --bots

ينشئ هذا الأمر مجلداً جديداً فقط خارج مصدر GamePlanet. لا يعدل السجلات،
ولا ينفذ الكود، ولا ينشر Worker أو Firebase أو Play.
`);
  process.exit(exitCode);
}

function readArguments(argv) {
  const result = {
    id: null,
    roomType: null,
    directory: null,
    bots: false,
    botsExplicit: false,
    spectators: false,
    teams: false,
    minPlayers: 2,
    maxPlayers: 2,
  };
  for (let index = 0; index < argv.length; index += 1) {
    const argument = argv[index];
    if (argument === '--help' || argument === '-h') usage();
    if (argument === '--id') result.id = argv[++index] ?? null;
    else if (argument === '--room-type') result.roomType = argv[++index] ?? null;
    else if (argument === '--directory') result.directory = argv[++index] ?? null;
    else if (argument === '--bots') {
      result.bots = true;
      result.botsExplicit = true;
    } else if (argument === '--no-bots') {
      result.bots = false;
      result.botsExplicit = true;
    } else if (argument === '--spectators') result.spectators = true;
    else if (argument === '--no-spectators') result.spectators = false;
    else if (argument === '--teams') result.teams = true;
    else if (argument === '--min-players') result.minPlayers = Number(argv[++index] ?? 2);
    else if (argument === '--max-players') result.maxPlayers = Number(argv[++index] ?? 2);
    else throw new Error(`خيار غير معروف: ${argument}`);
  }
  if (!result.id || !result.roomType || !result.directory) {
    throw new Error('اكتب --id و--room-type و--directory كاملة.');
  }
  if (!/^[a-z][a-z0-9-]{1,30}$/.test(result.id)) {
    throw new Error('id غير صالح. استعمل حروفاً إنجليزية صغيرة وأرقاماً وشرطة فقط.');
  }
  if (!/^[a-z][A-Za-z0-9]{1,30}$/.test(result.roomType)) {
    throw new Error('roomType غير صالح. استعمل lowerCamelCase من دون مسافات أو شرطات.');
  }
  return result;
}

function pascalCase(id) {
  return id
    .split('-')
    .filter(Boolean)
    .map((part) => `${part[0].toUpperCase()}${part.slice(1)}`)
    .join('');
}

function bindingName(id) {
  return `${id.replaceAll('-', '_').toUpperCase()}_MATCH`;
}

async function fileExists(filePath) {
  try {
    await access(filePath, fsConstants.F_OK);
    return true;
  } catch (_) {
    return false;
  }
}

async function writeNew(filePath, content) {
  await mkdir(path.dirname(filePath), { recursive: true });
  await writeFile(filePath, content, { encoding: 'utf8', flag: 'wx' });
}

function manifest({
  id,
  roomType,
  binding,
  className,
  bots = false,
  spectators = false,
  teams = false,
  minPlayers = 2,
  maxPlayers = 2,
}) {
  return `${JSON.stringify({
    schemaVersion: 1,
    id,
    roomType,
    rulesFile: 'RULES.ar.md',
    titles: { ar: `لعبة ${id}`, en: id, fr: id, es: id },
    descriptions: {
      ar: 'اكتب وصف اللعبة بالعربية.',
      en: 'Write the game description in English.',
      fr: 'Écrivez la description du jeu en français.',
      es: 'Escriba la descripción del juego en español.',
    },
    players: { minimum: minPlayers, maximum: maxPlayers },
    features: { bots, spectators, teams, playerReplacement: true },
    flutter: {
      panel: 'flutter/game_panel.dart',
      client: 'flutter/game_live_client.dart',
      roomActions: 'flutter/room_actions.dart',
      // **`strings` واجب لا اختياري.** كان القالب لا يذكره إطلاقاً، والمستورد
      // يفرضه، والمثال المرجعي يصرّح به ⇒ **كل حزمة مولَّدة كانت تُرفض عند
      // الاستيراد** برسالة عن ملف لم يذكره القالب قطّ. فحقلٌ إلزامي يُترك
      // فارغاً في قالب هو عطل لا اختيار.
      strings: 'flutter/strings.json',
    },
    worker: {
      routePrefix: `/v1/${id}`,
      binding,
      className,
      match: 'worker/match.js',
      route: 'worker/route.js',
    },
    assets: { audioDirectory: 'assets/audio', required: ['replace_with_real_sound.wav'] },
    tests: {
      flutter: ['tests/game_panel_test.dart'],
      worker: ['tests/game_rules_test.mjs'],
    },
    qualityGate: {
            protocolFile: 'game-protocol.json',
      traceabilityFile: 'RULES_TRACEABILITY.md',
      requiresSemantics: true,

      requiredLocales: ['ar', 'en', 'fr', 'es'],
      requiredManualChecks: [
        'two_accounts',
        'talkback',
        'legal_and_illegal_moves',
        'connection_loss_and_restore',
      ],
    },
  }, null, 2)}\n`;
}

/**
 * ملف ترجمات اللعبة — **مفتاحه النصّ العربي كما تعرضه الواجهة**.
 *
 * **ولماذا يُصدره القالب؟** لأن المستورد يفرض `flutter.strings` **واجباً لا
 * اختيارياً**، وملفاً **فارغاً يرفضه** («لا ترجمة واحدة»). فحزمة تُنشأ بالقالب
 * ثم **لا تُستورد** = عطل صامت في المولّد نفسه، لا في اللعبة.
 *
 * والمفاتيح هنا هي **نصوص اللوحة المولَّدة بالحرف**، فما دامت اللوحة تُعرض
 * فالنصوص مغطّاة. وما يستبدله الكاتب من نصوص يتبعه في هذا الملف — والمستورد
 * يسمّي كل نصّ ناقص بسطر ورسالة.
 */
function stringsJson() {
  return `${JSON.stringify({
    'استبدل هذه الحالة بدورة اللعبة الفعلية.': {
      en: 'Replace this status with the real game cycle.',
      fr: 'Remplacez cet état par le déroulement réel de la partie.',
      es: 'Sustituya este estado por el ciclo real de la partida.',
    },
    'بدأت اللعبة': {
      en: 'The game has started',
      fr: 'La partie a commencé',
      es: 'El juego ha comenzado',
    },
    'تم إيقاف اللعبة مؤقتاً': {
      en: 'The game is paused',
      fr: 'La partie est en pause',
      es: 'La partida está pausada',
    },
    'تم استئناف اللعبة': {
      en: 'The game has resumed',
      fr: 'La partie a repris',
      es: 'La partida se ha reanudado',
    },
    'تم إيقاف اللعبة': {
      en: 'The game has stopped',
      fr: 'La partie est arrêtée',
      es: 'La partida se ha detenido',
    },
    'منطقة لعبة {id}': {
      en: 'Game area: {id}',
      fr: 'Zone de jeu : {id}',
      es: 'Zona de juego: {id}',
    },
    'حالة اللعبة: {status}': {
      en: 'Game status: {status}',
      fr: 'État de la partie : {status}',
      es: 'Estado de la partida: {status}',
    },
    'إجراء قالبي': {
      en: 'Placeholder action',
      fr: 'Action fictive',
      es: 'Acción provisional',
    },
    'بدء اللعبة': {
      en: 'Start Game',
      fr: 'Démarrer le jeu',
      es: 'Iniciar juego',
    },
    'بدء المباراة الآن': {
      en: 'Start Match Now',
      fr: 'Lancer le match maintenant',
      es: 'Iniciar partida ahora',
    },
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
    'كيفية اللعب': {
      en: 'How to Play',
      fr: 'Comment jouer',
      es: 'Cómo jugar',
    },
    'استبدل هذه التعليمات بقواعد اللعبة التفصيلية.': {
      en: 'Replace these instructions with detailed game rules.',
      fr: 'Remplacez ces instructions par les règles détaillées du jeu.',
      es: 'Sustituya estas instrucciones por las reglas detalladas del juego.',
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
    'فقط مالك الغرفة أو مدير المباريات يمكنه بدء المباراة.': {
      en: 'Only the room owner or game manager can start the match.',
      fr: 'Seul le propriétaire du salon ou le gestionnaire peut lancer la partie.',
      es: 'Solo el anfitrión o el gestor de partidas puede iniciar el juego.',
    },
    'ليس لديك صلاحية لتنفيذ هذا الإجراء.': {
      en: 'You do not have permission to perform this action.',
      fr: 'Vous n\'avez pas la permission d\'effectuer cette action.',
      es: 'No tienes permiso para realizar esta acción.',
    },
    'لا يمكن للمتفرجين اللعب.': {
      en: 'Spectators cannot play.',
      fr: 'Les spectateurs ne peuvent pas jouer.',
      es: 'Los espectadores no pueden jugar.',
    },
    'تم استبدال اللاعب {oldName} باللاعب {newName}.': {
      en: 'Player {oldName} was replaced by {newName}.',
      fr: 'Le joueur {oldName} a été remplacé par {newName}.',
      es: 'El jugador {oldName} fue reemplazado por {newName}.',
    },
  }, null, 2)}\n`;
}

function protocol() {
  return `${JSON.stringify({
    schemaVersion: 1,
    clientToServer: [
      'join',
      'start_game',
      'stop_game',
      'pause_game',
      'resume_game',
      'add_bot',
      'remove_bot',
      'ban_bot',
      'unban_bot',
      'move',
      'replace_player',
      'remove_player',
      'set_spectator',
      'transfer_ownership',
    ],
    serverToClient: [
      'snapshot',
      'event',
      'game_started',
      'game_stopped',
      'game_paused',
      'game_resumed',
      'bot_added',
      'bot_removed',
      'bot_room_banned',
      'bot_room_unbanned',
      'player_replaced',
      'player_removed',
      'ownership_transferred',
      'error',
    ],
    requiredScenarios: [
      'member_can_join',
      'non_member_is_rejected',
      'owner_can_start_game',
      'game_manager_can_start_game',
      'non_owner_start_is_rejected',
      'out_of_turn_move_is_rejected',
      'legal_move_changes_state',
      'round_can_finish',
      'owner_can_replace_player',
      'replacement_inherits_authoritative_state',
      'replacement_rejects_spectator_or_active_member',
      'replacement_rejects_unsafe_transition',
    ],
  }, null, 2)}\n`;
}

function panel(id) {
  return `import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gameplanet/src/core/accessibility/game_announcer.dart';
import 'package:gameplanet/src/core/audio/audio_feedback_service.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/shared/models/room.dart';

import 'game_live_client.dart';

/// لوحة اللعبة فقط، وتُدرج داخل تفاصيل غرفة GamePlanet الحالية.
/// إطار الغرفة، الاسم، الخصوصية، الأعضاء، الدعوات، الدردشة والميكروفون
/// موجودة أصلاً في GamePlanet ولا يجوز إعادة بنائها هنا.
/// يجب استبدال القالب بدورة اللعبة الفعلية: انتظار، إعداد/بدء إن وجدت،
/// لعب، نهاية، وإعادة اتصال وفق RULES.ar.md وgame-protocol.json.
///
/// **واللوحة لا تملك العميل ولا تُغلقه:** تأخذه من \`GameLiveClient.getForRoom\`
/// وتتركه حيّاً عند الخروج — شاشة الغرفة هي التي تُغلقه عبر
/// \`disposeForRoom\`. لو أغلقتْه هنا لانقطع الاتصال الذي تعتمد عليه الغرفة
/// نفسها، ولو أنشأت عميلاً ثانياً لصار للغرفة اتصالان وحالتان متناقضتان.
class GamePanel extends ConsumerStatefulWidget {
  const GamePanel({
    required this.room,
    required this.currentUserId,
    super.key,
  });

  final Room room;
  final String currentUserId;

  @override
  ConsumerState<GamePanel> createState() => _GamePanelState();
}

class _GamePanelState extends ConsumerState<GamePanel> {
  late final GameLiveClient _client;
  late final StreamSubscription<Map<String, dynamic>> _eventSubscription;
  late final AudioFeedbackService _audioFeedback;
  late final GameAnnouncer _announcer;
  // **حالة لا نصّ:** يُخزَّن **المفتاح العربي** ويُترجم في موضع العرض. وتخزين
  // النصّ المترجم يجمّده على لغة لحظة الحدث، فلا يتبدّل بتبدّل اللغة.
  String _statusKey = 'استبدل هذه الحالة بدورة اللعبة الفعلية.';

  @override
  void initState() {
    super.initState();
    _audioFeedback = ref.read(audioFeedbackProvider);
    _announcer = ref.read(gameAnnouncerProvider);
    _client = GameLiveClient.getForRoom(widget.room);
    _eventSubscription = _client.events.listen((event) {
      if (!mounted) return;
      final type = event['type'] as String?;
      final payload = event['payload'];
      final eventName = (type == 'game_started' ||
              type == 'game_stopped' ||
              type == 'game_paused' ||
              type == 'game_resumed')
          ? type
          : payload is Map
          ? payload['name'] as String?
          : null;
      if (eventName == 'game_started') {
        unawaited(ref.read(audioFeedbackProvider).play(AppSound.gameStarted));
        setState(() => _statusKey = 'بدأت اللعبة');
      }
      if (eventName == 'game_paused') {
        setState(() => _statusKey = 'تم إيقاف اللعبة مؤقتاً');
      }
      if (eventName == 'game_resumed') {
        setState(() => _statusKey = 'تم استئناف اللعبة');
      }
      if (eventName == 'game_stopped') {
        setState(() => _statusKey = 'تم إيقاف اللعبة');
      }
      // **نهاية المباراة: نافذة النظام وصوتها (ع١٦).**
      // والاسم \`match_won\` هو العُرف الذي يفرضه هذا القالب على الألعاب
      // المستوردة: حدث سلطوي واحد يحمل \`winnerId\`. ولو سمّته لعبة أخرى
      // اسماً آخر لبقيت النافذة لا تظهر أبداً بلا أن يشتكي أحد.
      if (eventName == 'match_won' && payload is Map) {
        final raw = payload['data'];
        final data = raw is Map
            ? Map<String, dynamic>.from(raw)
            : <String, dynamic>{};
        unawaited(
          _showMatchResult(won: data['winnerId'] == widget.currentUserId),
        );
      }
      if (eventName == 'error') {
        final msg = (payload is Map ? payload['message'] : null) as String? ?? '';
        if (msg.isNotEmpty) {
          _announce(msg);
        }
      }
    });
    // **و\`ensureConnected\` لا \`connect\`.** والعميل واحد لكل غرفة
    // (\`GameLiveClient.getForRoom\` بمفتاح \`room.id\`)، والغرفة تنادي الاتصال
    // أيضاً من \`_ensureImportedGameConnection\`. فالنداء يجب أن يمرّ عبر
    // المفرد الغامض لا الحارس المكشوف — وإلا تعدّد مساران للاتصال ونشأ مقبسان
    // لنفس الغرفة بلا خطأ. ويرفض \`clientShapeProblems\` أي لوحة تنادي
    // \`connect()\` مباشرةً.
    unawaited(_client.ensureConnected());
  }

  /// ينطق [text] بأسرع قناة متاحة.
  ///
  /// **ولماذا لا \`Accessibility.announce\`؟** لأنها تعتمد \`SemanticsService\`
  /// ولا تنطق شيئاً ما لم يكن قارئ الشاشة مفعّلاً. وألعاب المنصة تطلب من اللاعب
  /// إطفاء قارئ الشاشة لأجل أسرع استجابة — فيصبح كل إعلان أثناء اللعب الفعلي
  /// صامتاً تماماً. و\`GameAnnouncer\` يغلق الفجوة: يستعمل قارئ الشاشة إن كان
  /// مفعّلاً، وإلا نطق مباشرة بمحرّك النظام بلغة اللاعب.
  void _announce(String text) {
    unawaited(ref.read(gameAnnouncerProvider).announce(text));
  }

  /// هل اللاعب **مشارك** لا متفرّج؟
  ///
  /// **والمتفرّج لا نافذة نتيجة له ولا صوت خسارة:** إسماعه «حظ موفق في المرة
  /// القادمة» على مباراة لم يلعبها معلومةٌ كاذبة، وصوتُ خسارةٍ بلا خسارة —
  /// وهو أسوأ من الصمت. ونصّ \`_statusKey\` وحده يكفي المتفرّج.
  bool get _isParticipant {
    for (final member in widget.room.members) {
      if (member.userId == widget.currentUserId) {
        return member.isListener != true;
      }
    }
    return false;
  }

  /// **نافذة نتيجة المباراة وصوتها — وحدة واحدة لا تُفكَّك (ع١٦).**
  ///
  /// **ولماذا هذه الوحدة في القالب؟** لأن اللاعب الكفيف يتعلّم **صوتاً واحداً**
  /// فيعرف به أن المباراة انتهت، ويعرف من **عنوان النافذة** هل فاز أم خسر.
  /// فلو اخترعت لعبةٌ صوتاً أو عنواناً خاصّين بها لصار على اللاعب أن يتعلّم كل
  /// لعبة من جديد — وهو عكس غرض تطبيق موجَّه لقارئ الشاشة.
  ///
  /// **والأصوات والعنوانان من نظام اللعبة المشترك** (\`AppSound.gameWin\` ·
  /// \`AppSound.gameLoss\` · \`مبروك الفوز\` · \`حظ موفق في المرة القادمة\`)، وهي
  /// نفسها المستعملة في حجر ورقة مقص وكرة الهدف و٩٩. والمترجمات الأربع تحوي
  /// العنوانين، فلا يُكتبان هنا بالحرف في لعبة جديدة.
  ///
  /// **و\`won\` يُحكم عليه من معرّف الفائز الخادمي مقابل \`currentUserId\`** — لا
  /// من دور اللاعب ولا من نصّ رسالة: المسند السلطوي وحده ما يمنع أن يسمع
  /// الفائز صوت الخسارة.
  ///
  /// و\`detail\` سطرُ تفاصيل اختياري (نتيجة، اسم فريق) يُعلن نصّاً تحت العنوان.
  /// **ولا تُضِف له صوتاً ثانياً:** صوت النتيجة واحد لكل الألعاب.
  Future<void> _showMatchResult({required bool won, String? detail}) async {
    if (!mounted) return;
    final strings = AppStrings.of(context);
    final title = strings.text(won ? 'مبروك الفوز' : 'حظ موفق في المرة القادمة');
    // المتفرّج يسمع صوت النهاية **بلا حكم**: لا فوز له ولا خسارة.
    final sound = _isParticipant
        ? (won ? AppSound.gameWin : AppSound.gameLoss)
        : AppSound.gameStopped;
    unawaited(ref.read(audioFeedbackProvider).play(sound));
    _announce(title);
    // **ولا تُخزَّن النتيجة في الحالة:** تخزين النصّ المترجم يجمّده على لغة
    // لحظة الحدث، وتخزين المفتاح يجعله نصّاً معروضاً بلا ترجمة حتى يُوسم
    // بـ\`// i18n-key:\`. والنافذة وحدها تكفي — وهي التي يقرؤها اللاعب.
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: detail == null ? null : Text(detail),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(strings.text('إغلاق')),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
  @override
  void dispose() {
    // إيقاف الصوت والإعلان فور مغادرة الغرفة وإغلاق الاشتراك وحده؛ العميل ملك شاشة الغرفة.
    _eventSubscription.cancel();
    unawaited(_audioFeedback.stopImportedGameLoop());
    unawaited(_audioFeedback.stopImportedGameEffects());
    unawaited(_announcer.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final status = strings.text(_statusKey);
    return Semantics(
      container: true,
      label: strings.text('منطقة لعبة {id}', {'id': '${id}'}),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            // **والمعامل يُكتب {status} لا $_status:** النصّ المعروض يمرّ
            // بـ\`strings.text\` ومعامله صريح، فيبقى **المفتاح واحداً لكل
            // اللغات** بدل أن يتولّد مفتاح جديد لكل قيمة.
            label: strings.text('حالة اللعبة: {status}', {'status': status}),
            child: Text(status),
          ),
          const SizedBox(height: 12),
          // **ولا تُلفّ زرّاً حقيقياً في Semantics للوسم.**
          // الزرّ الحقيقي **حدُّ دلالات** بذاته، و container: false (الافتراضي)
          // **لا يدمج** الوسم فيه ⇒ **عقدتان لعمل واحد**: يقف قارئ الشاشة
          // مرّتين — مرّة على وسمٍ بلا فعل، ومرّة على الزرّ. ونصّ الزرّ **هو**
          // وسمه، فلا غلاف أصلاً. وإن احتجتَ وسمك الخاص (لأنّ عنصرك ليس زرّاً
          // حقيقياً) فالشكل الصحيح المقيس:
          //   Semantics(container: true, button: true, label:, hint:, onTap:)
          //   + ExcludeSemantics حول الطفل ⇒ **عقدة واحدة** تحمل الوسم والفعل.
          FilledButton(
            onPressed: _isParticipant ? () => _client.sendMove({'type': 'move'}) : null,
            child: Text(strings.text('إجراء قالبي')),
          ),
        ],
      ),
    );
  }
}
`;
}

function roomActions(id) {
  return `import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gameplanet/src/core/audio/audio_feedback_service.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/features/games/imported/imported_game_integration.dart';
import 'package:gameplanet/src/shared/models/room.dart';

import 'game_live_client.dart';

/// خطّافات \${id} التي تقرؤها **الغرفة المشتركة**.
///
/// هذه الوحدة هي الجسر الوحيد بين اللعبة والغرفة. والغرفة لا تعرف اسم \${id}
/// ولا تستورده؛ تسأل هذه الدوال. فلا تُنشئ هنا غرفةً أو خصوصيةً أو دعوات أو
/// قائمة أعضاء بديلة — كل ذلك ملك الغرفة المشتركة وموروث تلقائياً.
///
/// **ثلاث قواعد تحمي من أعطال صامتة:**
/// 1. لا تقرأ حالة من مكان آخر غير \`GameLiveClient\` (الخادم السلطوي).
/// 2. لا تُسمِّ حالة المباراة الجارية باسم غير \`in_progress\`/\`paused\`.
/// 3. الدوال المعلَّمة «إلزامي» لا تُترك بـ\`UnimplementedError\`: يرفض
///    المستورد الحزمة قبل الكتابة، برسالة تسمّي الناقص.

GameLiveClient _client(Room room) => GameLiveClient.getForRoom(room);

/// أيقونة الغرفة في قائمة الإنشاء والانضمام. **استبدلها بأيقونة لعبتك.**
///
/// **ثابت Icons. إلزامي:** Flutter يقصّ خطّ الأيقونات في بناء الإصدار،
/// وقيمة غير ثابتة تُفشل البناء برسالة «cannot tree shake icons fonts».
/// لا تُبنِ IconData من متغيّر ولا من نصّ.
IconData roomIcon() => Icons.extension_outlined;

/// ── خطّافات إلزامية ────────────────────────────────────────────────────

/// يضمن اتصال اللعبة بخادمها. تُنادى مرة واحدة لكل غرفة. **إلزامي.**
Future<void> ensureConnection({required Room room}) async {
  final userId = FirebaseAuth.instance.currentUser?.uid;
  final member = room.members
      .where((item) => item.userId == userId)
      .firstOrNull;
  await _client(room).ensureConnected(spectator: member?.isListener == true);
}

/// دفق أحداث اللعبة الخام. **إلزامي.**
Stream<Map<String, dynamic>> events({required Room room}) =>
    _client(room).events;

/// حالة اللعبة الحالية كما يراها خادمها. **إلزامي.**
String liveStatus({required Room room}) => _client(room).gameStatus;

/// هل هذا المستخدم لاعب في المباراة الجارية الآن؟ **إلزامي.**
///
/// يُبنى على اللقطة السلطوية لا على قائمة أعضاء الغرفة: المتفرّج عضوٌ في
/// الغرفة وليس لاعباً، والخلط بينهما يجعل الغرفة تُخفي مؤثرات الخلفية عن
/// متفرّج لا يلعب.
bool isPlayingMatch({required Room room, required String userId}) =>
    _client(room).isPlayer(userId);

/// اللاعبون النشطون في المباراة — يُشتق من اللقطة السلطوية. **إلزامي.**
Set<String> activePlayerIds({required Room room}) => _client(room).playerIds;

/// يُغلق عميل اللعبة عند مغادرة الشاشة. **إلزامي.**
///
/// يأخذ \`roomId\` لا \`Room\`: تُنادى من \`dispose()\` حيث لا نموذج غرفة.
void disposeForRoom({required String roomId}) =>
    GameLiveClient.disposeForRoom(roomId);

/// نصّ الإعلان وصوته لحدثٍ ما. **إلزامي.**
///
/// أعد \`null\` للأحداث التي لا تُعلَن. النصّ **مترجم** ويُبنى بسياق الواجهة،
/// والعزف تتولّاه الشاشة — فتقول الوحدة *ماذا* وتقول الشاشة *كيف*.
ImportedGameAnnouncement? announcementFor({
  required BuildContext context,
  required Map<String, dynamic> event,
}) {
  final strings = AppStrings.of(context);
  final type = (event['type'] ?? event['name']) as String?;
  if (type == 'bot_added') {
    return ImportedGameAnnouncement(
      sound: AppSound.roomMemberJoined,
      text: strings.text('انضم بوت إلى الغرفة.'),
    );
  }
  if (type == 'bot_removed') {
    return ImportedGameAnnouncement(
      sound: AppSound.roomMemberKicked,
      text: strings.text('تم طرد البوت من الغرفة.'),
    );
  }
  if (type == 'bot_room_banned' || type == 'bot_banned') {
    return ImportedGameAnnouncement(
      sound: AppSound.roomMemberBanned,
      text: strings.text('تم حظر البوت من هذه الغرفة.'),
    );
  }
  if (type == 'bot_room_unbanned') {
    return ImportedGameAnnouncement(
      text: strings.text('تم فك حظر البوت من هذه الغرفة.'),
    );
  }
  if (type == 'player_replaced' || type == 'playerReplaced') {
    final oldName = event['outgoingPlayerName'] as String? ?? '';
    final newName = event['incomingPlayerName'] as String? ?? '';
    return ImportedGameAnnouncement(
      sound: AppSound.roomMemberJoined,
      text: strings.text('تم استبدال اللاعب {oldName} باللاعب {newName}.', {
        'oldName': oldName,
        'newName': newName,
      }),
    );
  }
  if (type == 'game_started') {
    return ImportedGameAnnouncement(
      sound: AppSound.gameStarted,
      text: strings.text('بدأت اللعبة'),
    );
  }
  if (type == 'error') {
    final message = event['message'] as String? ?? '';
    return switch (message) {
      'only_owner_can_start' => ImportedGameAnnouncement(
        text: strings.text('فقط مالك الغرفة أو مدير المباريات يمكنه بدء المباراة.'),
      ),
      'forbidden' => ImportedGameAnnouncement(
        text: strings.text('ليس لديك صلاحية لتنفيذ هذا الإجراء.'),
      ),
      'spectators_cannot_choose' => ImportedGameAnnouncement(
        text: strings.text('لا يمكن للمتفرجين اللعب.'),
      ),
      _ => message.isNotEmpty ? ImportedGameAnnouncement(text: message) : null,
    };
  }
  return null;
}

/// استبدال لاعب بآخر داخل المباراة الجارية. **إلزامي.**
Future<void> replacePlayer({
  required Room room,
  required String outgoingPlayerId,
  required String incomingPlayerId,
  required String incomingPlayerName,
}) async {
  _client(room).replacePlayer(
    outgoingPlayerId: outgoingPlayerId,
    incomingPlayerId: incomingPlayerId,
    incomingPlayerName: incomingPlayerName,
  );
}

/// اعرض كيفية لعب \${id} وقواعدها. **إلزامي.**
Future<void> showGameHowToPlay({
  required BuildContext context,
  required Room room,
  required String currentUserId,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isDismissible: false,
    builder: (dialogContext) {
      final strings = AppStrings.of(dialogContext);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.text('كيفية اللعب'),
                style: Theme.of(dialogContext).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                strings.text('استبدل هذه التعليمات بقواعد اللعبة التفصيلية.'),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// اعرض إعدادات بدء \${id} وأرسل قرار البدء إلى Worker السلطوي. **إلزامي.**
Future<void> showGameStartGame({
  required BuildContext context,
  required Room room,
  required String currentUserId,
}) async {
  if (!room.hasGameManagementPermission(currentUserId)) return;
  final client = GameLiveClient.getForRoom(room);
  await showModalBottomSheet<void>(
    context: context,
    isDismissible: false,
    isScrollControlled: true,
    builder: (dialogContext) {
      final strings = AppStrings.of(dialogContext);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.text('بدء اللعبة'),
                style: Theme.of(dialogContext).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  client.startGame();
                },
                child: Text(strings.text('بدء المباراة الآن')),
              ),
            ],
          ),
        ),
      );
    },
  );
}

/// ── خطّافات البوتات — إلزامية إن كانت features.bots تساوي true ──────────

/// اعرض إضافة بوت. إلزامي عند تفعيل البوتات.
Future<void> showGameAddBot({
  required BuildContext context,
  required Room room,
  required String currentUserId,
}) async {
  // **للمالك وحده، لا لمدير المباريات.** والخادم يفرض الشرط نفسه
  // (\`owner_only\`)، فإظهار الزر لمدير كان يُنتج نافذة تُفتح ثم يُرفض أمرها.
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
}

/// البوتات الحاضرة الآن — **إلزامي عند تفعيل البوتات**.
List<Map<String, dynamic>> botParticipants({required Room room}) =>
    _client(room).bots;

/// ── خطّافات اختيارية — احذف ما لا تدعمه اللعبة ───────────────────────────

/// أوقف المباراة. احذفها إن كانت اللعبة لا تعرف الإيقاف.
void stopGame({required Room room}) => _client(room).stopGame();

/// أوقف مؤقتاً. تُوصَّل مع \`resumeGame\` معاً: إيقافٌ بلا استئناف يُجمّد
/// المباراة بلا مخرج، فلا تعرض الشاشة الزرّ أصلاً إن غاب أحدهما.
void pauseGame({required Room room}) => _client(room).pauseGame();

void resumeGame({required Room room}) => _client(room).resumeGame();

/// جسر إدارة الغرفة الموحد (قائمة المحظورين، الطرد، الحظر، المتفرجون، نقل الملكية).
List<Map<String, dynamic>> bannedBots({required Room room}) =>
    _client(room).bannedBots;

void banBot({required Room room, required String botId}) =>
    _client(room).banBot(botId);

void unbanBot({required Room room, required String botId}) =>
    _client(room).unbanBot(botId);

void kickBot({required Room room, required String botId}) =>
    _client(room).kickBot(botId);

void handleMemberRemoved({required Room room, required String memberId}) =>
    _client(room).handleMemberRemoved(memberId);

void handleVoluntaryLeave({required Room room, required String memberId}) =>
    _client(room).handleVoluntaryLeave(memberId);

void setMemberSpectator({
  required Room room,
  required String memberId,
  required bool isSpectator,
}) =>
    _client(room).setMemberSpectator(memberId, isSpectator);

void transferOwnership({required Room room, required String newOwnerId}) =>
    _client(room).transferOwnership(newOwnerId);

/// تغليف عناصر التحكم في الغرفة بطبقة مخصصة (مثل إيماءات المكفوفين).
/// احذفها إن كانت لعبتك لا تحتاج طبقة إيماءات خاصة.
Widget wrapControls({
  required BuildContext context,
  required Room room,
  required String currentUserId,
  required Widget child,
}) => child;
`;
}

function liveClient(id) {
  return `import 'dart:async';
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:gameplanet/src/features/games/imported/imported_game_worker_endpoint.dart';
import 'package:gameplanet/src/shared/models/room.dart';
import 'package:web_socket_channel/io.dart';

/// عميل \${id} الحيّ — **المصدر الوحيد** لكل قرار تتخذه الغرفة المشتركة عن
/// هذه اللعبة: حالة المباراة، من لاعب فيها، والبوت الحاضر.
///
/// والقاعدة التي تحمي من أعطال صامتة: الغرفة المشتركة لا تعرف اسم اللعبة ولا
/// تقرأ حالة من عندها؛ تسأل هذا العميل عبر خطّافات \`room_actions.dart\`.
///
/// **إعادة الاتصال:** عند انقطاع القناة (خطأ أو إغلاق) يُجدول العميل محاولة
/// جديدة بتراجع أسّي حتى [GameLiveClient.reconnectMaxDelay]، ويُبثّ حدثان
/// محليان: \`connection_lost\` عند الانقطاع و\`connection_restored\` عند نجاح
/// العودة — فيُعلَن للاعب ما يجري بدل أن يموت الاتصال بصمت. وبعد كل عودة
/// ناجحة يُعاد إرسال \`join\` فيأتي معه \`snapshot\` جديد من الخادم.
class GameLiveClient {
  GameLiveClient({required this.room});

  /// أطول مهلة بين محاولتَي إعادة اتصال. التراجع الأسّي يبلغه ويثبت عنده.
  ///
  /// **عضو ساكن لا دالة حرّة:** الدوال الحرّة في هذا الملف تُستورد بلا بادئة
  /// داخل لوحة اللعبة، فاسم حرّ عام قد يتصادم مع لعبة أخرى. والعضو الساكن
  /// يُنسب إلى صفّه فلا يتصادم، ويبقى قابلًا للقياس المباشر في الاختبار
  /// (\`GameLiveClient.reconnectDelay(3)\`) بلا انتظار حقيقي.
  static const Duration reconnectMaxDelay = Duration(seconds: 8);

  /// مهلة المحاولة رقم \`attempt\` (تبدأ من صفر) في التراجع الأسّي: ١ · ٢ · ٤ · ٨
  /// ثم تثبت عند [reconnectMaxDelay].
  ///
  /// **حساب خالص لا مؤقّتاً حقيقيًا** — لتُقاس باختبار مباشر بلا انتظار. وهي
  /// نفس صيغة اللعبة الشقيقة «جزيرة الظلام»، فلا يفترق سلوك اللعبتين عند
  /// انقطاع الشبكة.
  static Duration reconnectDelay(int attempt) {
    final exponential = Duration(seconds: 1 << attempt.clamp(0, 8));
    return exponential > reconnectMaxDelay ? reconnectMaxDelay : exponential;
  }


  final Room room;
  IOWebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  Completer<void>? _connecting;
  final _events = StreamController<Map<String, dynamic>>.broadcast();
  Stream<Map<String, dynamic>> get events => _events.stream;

  /// مؤقّت محاولة إعادة الاتصال القادمة.
  Timer? _reconnectTimer;

  /// رقم المحاولة الحالية؛ يُصفَّر عند كل نجاح حتى يعود التراجع من الصفر.
  int _reconnectAttempt = 0;

  /// هل نجح اتصال سابق؟ يفرّق بين أول اتصال وعودةٍ بعده، فلا يُعلَن
  /// «استعادة الاتصال» لمن لم يتصل أصلًا.
  bool _connectedOnce = false;

  /// هل القناة مقطوعة الآن فعلًا؟ يمنع تكرار \`connection_lost\` لو أطلق
  /// \`onError\` و\`onDone\` كلاهما لنفس الانقطاع.
  bool _linkDown = false;

  /// هل أُغلق العميل نهائيًا؟ يمنع إعادة الاتصال وجدولة المحاولات بعده.
  bool _closed = false;

  /// هل أُغلق الاتصال **من الخادم بحسم** (طرد أو منع)؟
  ///
  /// **والفرق عن \`_closed\` جوهري:** \`_closed\` قرار المستخدم (غادر الشاشة)،
  /// وهذا قرار الخادم (لا تعُد). وكان العميل يعيد الاتصال بعد كل إغلاق بلا
  /// سؤال، فأي طرد يُلغي نفسه: يُغلق الخادم المقبس فيفتحه العميل بعد ثانية،
  /// ويعود المطرود إلى مقعده. والخادم يُعلن الحسم برمز 4001
  /// (\`removed_from_room\`) أو 1008 (سياسة) — وهما الرمزان الوحيدان اللذان
  /// يعنيان «لا تُعِد المحاولة»، بخلاف 1000 و1001 و1006 التي تعني انقطاعاً.
  bool _permanentlyClosed = false;

  /// آخر لقطة سلطوية من الخادم. كل ما يُشتقّ أدناه يقرأ منها.
  Map<String, dynamic> snapshot = const <String, dynamic>{};

  /// حالة اللعبة كما يراها الخادم: \`waiting\` · \`in_progress\` · \`paused\` ·
  /// \`finished\`. الغرفة المشتركة تعرف الحالتين \`in_progress\` و\`paused\`
  /// وحدها (انظر \`ImportedGameIntegration.activeStatuses\`) — فلا تُسمِّ
  /// حالة جارية باسم آخر وإلا بقيت مؤثرات الخلفية تعمل طوال المباراة.
  String get gameStatus => snapshot['status'] as String? ?? 'waiting';

  /// اللاعبون المشاركون في المباراة الحالية، بأعرافهم من Firebase Auth.
  Set<String> get playerIds =>
      (snapshot['players'] as List?)?.whereType<String>().toSet() ??
      const <String>{};

  bool isPlayer(String userId) => playerIds.contains(userId);

  List<Map<String, dynamic>> _bots = const [];
  List<Map<String, dynamic>> get bots => _bots;

  /// أول بوت حاضر، إن وُجد — بصيغة موحّدة \`{id, displayName, name}\`.
  Map<String, dynamic>? get botParticipant {
    if (_bots.isNotEmpty) return _bots.first;
    final bot = snapshot['bot'];
    return bot is Map ? Map<String, dynamic>.from(bot) : null;
  }

  List<Map<String, dynamic>> _bannedBots = const [];
  List<Map<String, dynamic>> get bannedBots => _bannedBots;

  static final _clients = <String, GameLiveClient>{};

  /// عميل واحد لكل غرفة. تعدد العملاء يعني اتصالات مكرّرة وحالتين متناقضتين.
  static GameLiveClient getForRoom(Room room) =>
      _clients.putIfAbsent(room.id, () => GameLiveClient(room: room));

  /// يُغلق العميل عند مغادرة الشاشة. يأخذ \`roomId\` لأن \`dispose()\` لا
  /// يملك نموذج الغرفة ولا يقرأ مزوّداً.
  static void disposeForRoom(String roomId) {
    final client = _clients.remove(roomId);
    if (client != null) unawaited(client.dispose());
  }

  static const protocolClientMessages = <String>[
    'join',
    'start_game',
    'stop_game',
    'pause_game',
    'resume_game',
    'add_bot',
    'remove_bot',
    'ban_bot',
    'unban_bot',
    'move',
    'replace_player',
    'remove_player',
    'set_spectator',
    'transfer_ownership',
  ];

  bool get isConnected => _channel != null && _channel?.closeCode == null;

  bool isSpectator(String userId) => !isPlayer(userId);

  void setMemberSpectator(String memberId, bool isSpectator) {
    _send({
      'type': 'set_spectator',
      'payload': {'playerId': memberId, 'isSpectator': isSpectator},
    });
  }

  /// يفتح الاتصال إن لم يكن مفتوحاً. **مأمونة النداء المتكرر.**
  Future<void> ensureConnected({bool spectator = false}) async {
    if (isConnected) return;
    await connect(spectator: spectator);
  }

  /// الحارس الوحيد ضد فتح مقبسين للغرفة نفسها.
  Future<void> connect({bool spectator = false}) async {
    if (isConnected) return;
    // **فتحٌ صريح يُلغي حكم الطرد السابق.** من يعود إلى الشاشة بعد طرده يعود
    // متفرجاً، ولا يُمنع من مشاهدة المباراة إلى الأبد. أما إعادة الاتصال
    // التلقائية فلا تصل إلى هنا أصلاً لأن \`_scheduleReconnect\` محجوب.
    _permanentlyClosed = false;
    final pending = _connecting;
    if (pending != null && !pending.isCompleted) return pending.future;
    final completer = Completer<void>();
    _connecting = completer;
    unawaited(completer.future.catchError((Object _) {}));
    try {
      var token = await FirebaseAuth.instance.currentUser?.getIdToken(false);
      if (token == null || token.isEmpty) {
        token = await FirebaseAuth.instance.currentUser?.getIdToken(true);
      }
      final baseUri = ImportedGameWorkerEndpoint.webSocketUri(
        routePrefix: '/v1/${id}',
        roomId: room.id,
      );
      final queryParams = <String, String>{
        // **الرمز لا يُرسل في الرابط — في الترويسة وحدها.**
        //
        // الرابط يُسجَّل في سجلات الوسيط وخادم الويب وسجلّات الأخطاء، والرمز
        // هناك اعتماد قابل لإعادة الاستعمال. والترويسة أدناه تحمله، وهي
        // الطريقة الوحيدة التي يقرأها الخادم.
        if (spectator) 'spectator': 'true',
      };
      final uri = queryParams.isNotEmpty
          ? baseUri.replace(queryParameters: queryParams)
          : baseUri;
      final headers = <String, dynamic>{
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer \$token',
      };
      final channel = IOWebSocketChannel.connect(
        uri,
        headers: headers.isNotEmpty ? headers : null,
        pingInterval: const Duration(seconds: 25),
        connectTimeout: const Duration(seconds: 10),
      );
      await channel.ready.timeout(const Duration(seconds: 8));
      _channel = channel;
      _subscription = channel.stream.listen((raw) {
        try {
          final decoded = jsonDecode(raw as String);
          if (decoded is! Map<String, dynamic>) return;
          if (decoded['type'] == 'snapshot' && decoded['state'] is Map) {
            snapshot = Map<String, dynamic>.from(decoded['state'] as Map);
            final rawBots = snapshot['bots'];
            if (rawBots is List) {
              _bots = rawBots
                  .whereType<Map>()
                  .map((m) => Map<String, dynamic>.from(m))
                  .toList();
            } else {
              final singleBot = snapshot['bot'];
              _bots = singleBot is Map
                  ? <Map<String, dynamic>>[Map<String, dynamic>.from(singleBot)]
                  : const [];
            }
            final rawBanned = snapshot['bannedBots'];
            if (rawBanned is List) {
              _bannedBots = rawBanned
                  .whereType<Map>()
                  .map((m) => Map<String, dynamic>.from(m))
                  .toList();
            }
          } else if (decoded['type'] == 'bot_added' && decoded['bot'] is Map) {
            final added = Map<String, dynamic>.from(decoded['bot'] as Map);
            final id = added['id'] as String?;
            if (id == null || !_bots.any((b) => b['id'] == id)) {
              _bots = <Map<String, dynamic>>[..._bots, added];
            }
          } else if (decoded['type'] == 'bot_removed') {
            final botId = decoded['botId'] as String?;
            _bots = botId == null
                ? (_bots.length <= 1 ? const [] : _bots.sublist(0, _bots.length - 1))
                : _bots.where((b) => b['id'] != botId).toList();
          } else if (decoded['type'] == 'bot_room_banned') {
            final botId = decoded['botId'] as String?;
            if (botId != null) {
              _bots = _bots.where((b) => b['id'] != botId).toList();
              final entry = decoded['bot'] is Map
                  ? Map<String, dynamic>.from(decoded['bot'] as Map)
                  : <String, dynamic>{'id': botId, 'name': botId, 'isBot': true};
              if (!_bannedBots.any((b) => b['id'] == botId)) {
                _bannedBots = <Map<String, dynamic>>[..._bannedBots, entry];
              }
            }
          } else if (decoded['type'] == 'bot_room_unbanned') {
            final botId = decoded['botId'] as String?;
            if (botId != null) {
              _bannedBots = _bannedBots.where((b) => b['id'] != botId).toList();
            }
          }
          _events.add(decoded);
        } catch (e) {
          debugPrint('Error decoding message: \$e');
        }
      }, onError: (err) {
        debugPrint('Stream error: \$err');
        _handleLinkDown();
      }, onDone: () {
        // **رمز الإغلاق يُقرأ من القناة نفسها قبل أن تُفرَّغ.** \`_channel\`
        // يُصفَّر في \`_handleLinkDown\`، فقراءته بعده تعطي \`null\` دائماً.
        final closeCode = channel.closeCode;
        debugPrint('Stream closed (\$closeCode)');
        // 4001 = طُردت من الغرفة، 1008 = رُفضت سياسته. وكلاهما حكم نهائي:
        // إعادة الاتصال بعده تُلغي الحكم.
        if (closeCode == 4001 || closeCode == 1008) {
          _permanentlyClosed = true;
          _reconnectTimer?.cancel();
          _reconnectTimer = null;
        }
        _handleLinkDown();
      });
      _send({'type': 'join'});

      // اتصال ناجح: يُصفَّر التراجع، ويُعلَن «استعادة الاتصال» لمن كان متصلًا
      // قبل ذلك فقط. أول اتصال في الجلسة ليس «استعادة».
      _reconnectTimer?.cancel();
      _reconnectTimer = null;
      _reconnectAttempt = 0;
      final wasReconnect = _connectedOnce && _linkDown;
      _connectedOnce = true;
      _linkDown = false;
      if (wasReconnect && !_closed) {
        _events.add({'type': 'connection_restored'});
      }

      if (!completer.isCompleted) completer.complete();
    } catch (error, stack) {
      debugPrint('connect error: \$error');
      _channel = null;
      if (!completer.isCompleted) completer.completeError(error, stack);
      rethrow;
    } finally {
      _connecting = null;
    }
  }

  /// انقطعت القناة (خطأ أو إغلاق): يُعلَن للاعب ويُجدول اتصال جديد.
  ///
  /// \`_linkDown\` هو الحارس ضد التكرار: \`onError\` و\`onDone\` قد يطلقان معًا
  /// لنفس الانقطاع، وفي بثّ الحدثين معًا يسمع اللاعب «فقد الاتصال» مرتين.
  void _handleLinkDown() {
    _channel = null;
    if (_closed || _linkDown) return;
    _linkDown = true;
    _events.add({'type': 'connection_lost'});
    // **ولا إعادة اتصال بعد حكم الطرد.** اللاعب يسمع أنه خرج، ولا يسمع
    // بعدها «استعدت الاتصال» لأنه عاد إلى مقعد أُخرج منه.
    if (_permanentlyClosed) return;
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_closed || _permanentlyClosed) return;
    _reconnectTimer?.cancel();
    final delay = GameLiveClient.reconnectDelay(_reconnectAttempt);
    _reconnectAttempt += 1;
    debugPrint('Reconnecting in \${delay.inSeconds}s (attempt \$_reconnectAttempt)');
    _reconnectTimer = Timer(delay, () {
      _reconnectTimer = null;
      unawaited(_attemptReconnect());
    });
  }

  Future<void> _attemptReconnect() async {
    if (_closed) return;
    try {
      await connect();
    } catch (error) {
      debugPrint('Reconnect attempt failed: \$error');
      _scheduleReconnect();
    }
  }

  void _send(Map<String, dynamic> data) {
    if (_channel != null && _channel?.closeCode == null) {
      _channel!.sink.add(jsonEncode(data));
    } else if (!_closed) {
      // **لا يُسقَط الطلب بصمت.** كان هذا الفرع غائبًا، فيضغط اللاعب على خيار
      // إجابة ولا يحدث شيء ولا يسمع سببًا. الآن يُبثّ خطأ مفهوم، وتُجدول إعادة
      // اتصال إن لم تكن مجدولة.
      debugPrint('Cannot send: channel not connected');
      _events.add({'type': 'error', 'message': 'not_connected'});
      _handleLinkDown();
    }
  }

  void sendMove(Map<String, Object?> move) {
    _send(move);
  }

  void startGame({Map<String, dynamic>? settings}) {
    _send({
      'type': 'start_game',
      if (settings != null) 'payload': settings,
    });
  }

  void stopGame() {
    _send({'type': 'stop_game'});
  }

  void pauseGame() {
    _send({'type': 'pause_game'});
  }

  void resumeGame() {
    _send({'type': 'resume_game'});
  }

  void addBot({required String difficulty, String languageCode = 'ar'}) {
    _send({
      'type': 'add_bot',
      'payload': {'difficulty': difficulty, 'languageCode': languageCode},
    });
  }

  void removeBot() {
    _send({'type': 'remove_bot'});
  }

  void banBot(String botId) {
    _send({
      'type': 'ban_bot',
      'payload': {'botId': botId},
    });
  }

  void unbanBot(String botId) {
    _send({
      'type': 'unban_bot',
      'payload': {'botId': botId},
    });
  }

  void kickBot(String botId) {
    _send({
      'type': 'remove_bot',
      'payload': {'botId': botId},
    });
  }

  void handleMemberRemoved(String memberId, {bool voluntaryLeave = false}) {
    _send({
      'type': 'remove_player',
      'payload': {
        'playerId': memberId,
        if (voluntaryLeave) 'voluntaryLeave': true,
      },
    });
  }

  void handleVoluntaryLeave(String memberId) =>
      handleMemberRemoved(memberId, voluntaryLeave: true);

  void transferOwnership(String newOwnerId) {
    _send({
      'type': 'transfer_ownership',
      'payload': {'newOwnerId': newOwnerId},
    });
  }

  void replacePlayer({
    required String outgoingPlayerId,
    required String incomingPlayerId,
    required String incomingPlayerName,
  }) {
    _send({
      'type': 'replace_player',
      'payload': {
        'outgoingPlayerId': outgoingPlayerId,
        'incomingPlayerId': incomingPlayerId,
        'incomingPlayerName': incomingPlayerName,
      },
    });
  }

  /// بثّ حدث محلي على القناة نفسها التي يستمع إليها \`GamePanel\`.
  ///
  /// **للاختبار وحده.** اختبارات اللوحة لا تستطيع فتح مقبس WebSocket حقيقي،
  /// و\`_events\` خاصّ؛ فبلا هذه النافذة لا يمكن قياس معالجة أحداث الخادم
  /// (\`player_removed\` · \`connection_lost\` · \`connection_restored\`) إلا
  /// ببدء خادم فعلي. وهي لا تُستدعى من أي مسار إنتاجي.
  @visibleForTesting
  void emitEventForTest(Map<String, dynamic> event) => _events.add(event);

  Future<void> dispose() async {
    // **الإغلاق قبل كل شيء:** يمنع أي جدولة إعادة اتصال من داخل \`onDone\`
    // الذي سيُطلق عند إغلاق القناة أدناه، فلا يُعيد العميل فتح قناة لغرفة
    // غادرها اللاعب.
    _closed = true;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    try {
      await _subscription?.cancel();
    } catch (_) {}
    try {
      await _channel?.sink.close();
    } catch (_) {}
    _channel = null;
    await _events.close();
  }
}
`;
}

function match(className) {
  return `import { refreshGamePermissions } from '../../game_permissions.js';
import { handleSharedBotMessage, pickReplacementBot, publicBot } from '../../game_bots.js';

export class ${className} {
  static protocolServerMessages = [
    'snapshot',
    'event',
    'game_started',
    'game_stopped',
    'game_paused',
    'game_resumed',
    'bot_added',
    'bot_removed',
    'player_replaced',
    'player_removed',
    'ownership_transferred',
    'error',
  ];

  /// الأوامر التي تُعيد قراءة الصلاحية من المصدر قبل تنفيذها.
  ///
  /// **ولا تُضاف إليها الأوامر العادية عمداً:** كل أمر هنا يكلّف قراءة
  /// Firestore (محمية بخمس ثوانٍ). وحركة اللاعب ليست أمراً إدارياً.
  static adminCommands = new Set([
    'start_game',
    'new_round',
    'pause_game',
    'resume_game',
    'end_game',
    'add_bot',
    'remove_bot',
    'ban_bot',
    'unban_bot',
    'remove_player',
    'replace_player',
    'set_spectator',
    'transfer_ownership',
  ]);

  constructor(state, env) {
    this.state = state;
    this.env = env;
    this.sessions = new Set();
    this.players = [];
    this.bots = [];
    this.bannedBots = [];
    this.status = 'waiting';
  }

  publicStateSnapshot(extra = {}) {
    const state = {
      status: this.status,
      players: this.players.map((p) => p.id),
      bots: this.bots.map(publicBot),
      bot: this.bots[0] ? publicBot(this.bots[0]) : null,
      bannedBots: this.bannedBots.map(publicBot),
      ...extra,
    };
    return { type: 'snapshot', state, ...state };
  }

  async fetch(request) {
    // **إشعار داخلي من \`RoomPresenceObject\` وحده — ويُفحص قبل \`Upgrade\`.**
    //
    // العضو الذي انقضت مهلة سماحه **لا يملك جهازاً يرسل \`remove_player\`**: لا
    // هو (التطبيق مغلق) ولا مدير حيّ بالضرورة. فبلا هذا الفرع يبقى مقعده
    // مشغولاً في مباراة جارية، وتُحتسب له الأدوار والمهل، ويظهر للاعبين
    // «غائب» إلى الأبد.
    //
    // **والترويسة لا تصل من عميل:** \`route.js\` يُعيد بناء الترويسات الممرَّرة
    // إلى الكائن، والطلب غير المرفوع بـ\`Upgrade\` لا يبلغ الكائن من خارج العامل.
    if (
      request.headers.get('x-gameplanet-internal') === 'room-presence' &&
      new URL(request.url).pathname === '/member-removed'
    ) {
      const removedUid = request.headers.get('x-gameplanet-user-id') || '';
      if (!removedUid) {
        return new Response(JSON.stringify({ error: 'missing_user' }), {
          status: 400,
          headers: { 'Content-Type': 'application/json' },
        });
      }
      const reason = request.headers.get('x-gameplanet-removal-reason') || '';
      this.removeMemberCompletely(removedUid, {
        voluntaryLeave: reason === 'voluntary_leave',
      });
      return new Response(JSON.stringify({ ok: true }), {
        status: 200,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    if (request.headers.get('Upgrade')?.toLowerCase() !== 'websocket') {
      return new Response(JSON.stringify({ error: 'websocket_required' }), {
        status: 426,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    const uid = request.headers.get('x-gameplanet-user-id') ||
      request.headers.get('X-GamePlanet-User-Id') || '';
    if (!uid) {
      return new Response(JSON.stringify({ error: 'unauthenticated' }), {
        status: 401,
        headers: { 'Content-Type': 'application/json' },
      });
    }

    const isOwner = (request.headers.get('x-gameplanet-is-owner') ||
      request.headers.get('X-GamePlanet-Is-Owner')) === 'true';
    const canManageGame = isOwner || (request.headers.get('x-gameplanet-can-manage-game') ||
      request.headers.get('X-GamePlanet-Can-Manage-Game')) === 'true';
    const roomId = request.headers.get('x-gameplanet-room-id') ||
      request.headers.get('X-GamePlanet-Room-Id') || '';

    const url = new URL(request.url);
    const isSpectator = url.searchParams.get('spectator') === 'true';

    const pair = new WebSocketPair();
    const [client, server] = Object.values(pair);

    if (this.state && typeof this.state.acceptWebSocket === 'function') {
      this.state.acceptWebSocket(server);
    } else {
      server.accept();
    }

    const session = {
      socket: server,
      uid,
      isOwner,
      canManageGame,
      roomId,
      isSpectator,
    };
    if (typeof server.serializeAttachment === 'function') {
      server.serializeAttachment(session);
    }
    this.sessions.add(session);

    server.addEventListener('message', async (event) => {
      try {
        const message = JSON.parse(event.data);
        await this.handleMessage(session, message);
      } catch (_) {
        this.send(server, { type: 'error', message: 'invalid_json' });
      }
    });

    server.addEventListener('close', () => {
      this.sessions.delete(session);
    });

    this.send(server, this.publicStateSnapshot({
      players: [uid],
    }));

    return new Response(null, { status: 101, webSocket: client });
  }

  send(socket, data) {
    try {
      socket.send(JSON.stringify(data));
    } catch (_) {}
  }

  broadcast(data) {
    for (const session of this.sessions) {
      this.send(session.socket, data);
    }
  }

  /// يُخرج عضواً نهائياً: يُغلق مقبسه برمز 4001 ويُزيله من الجلسات النشطة،
  /// وإذا غادر طوعياً وسط مباراة نشطة وبقي لاعبون بشريون آخرون يُحِلّ بوتاً بديلاً في مقعده.
  removeMemberCompletely(uid, { voluntaryLeave = false } = {}) {
    for (const session of [...this.sessions]) {
      if (session.uid !== uid) continue;
      this.sessions.delete(session);
      try {
        session.socket.close(4001, 'removed_from_room');
      } catch (_) {}
    }
    this.replaceOrRemoveActivePlayer(uid, { voluntaryLeave });
  }

  replaceOrRemoveActivePlayer(uid, { voluntaryLeave = false } = {}) {
    const outgoingIndex = this.players.findIndex((p) => p.id === uid && !p.isBot);
    const remainingHumans = [...this.sessions].filter(
      (s) => s.uid !== uid && !s.isSpectator,
    );
    if (
      voluntaryLeave &&
      outgoingIndex >= 0 &&
      this.status === 'in_progress' &&
      remainingHumans.length >= 1
    ) {
      const existingIds = [
        ...this.players.map((p) => p.id),
        ...this.bots.map((b) => b.id),
      ];
      const replacement = pickReplacementBot({
        languageCode: 'ar',
        bannedIds: this.bannedBots.map((b) => b.id),
        existingIds,
        preferredDifficulty: 'normal',
      });
      if (replacement) {
        const addedBot = {
          id: replacement.id,
          displayName: replacement.displayName || replacement.name || replacement.id,
          difficulty: replacement.botDifficulty || 'normal',
          isBot: true,
        };
        if (!this.bots.some((b) => b.id === addedBot.id)) {
          this.bots.push(addedBot);
        }
        this.players = this.players.map((player, index) =>
          index === outgoingIndex
            ? {
                id: addedBot.id,
                name: addedBot.displayName,
                isBot: true,
                isSpectator: false,
              }
            : player,
        );
        this.broadcast({ type: 'bot_added', bot: publicBot(addedBot) });
        this.broadcast({
          type: 'player_replaced',
          outgoingPlayerId: uid,
          outgoingPlayerName: uid,
          incomingPlayerId: addedBot.id,
          incomingPlayerName: addedBot.displayName,
        });
        this.broadcast(this.publicStateSnapshot());
        this.scheduleBotTurn();
        return;
      }
    }

    this.players = this.players.filter((p) => p.id !== uid);
    if (remainingHumans.length === 0 && this.status === 'in_progress') {
      this.status = 'waiting';
    }
    this.broadcast({ type: 'player_removed', playerId: uid });
    this.broadcast(this.publicStateSnapshot());
  }

  async handleMessage(session, message) {
    const { socket, uid } = session;
    // **الصلاحية تُقرأ من المصدر قبل كل أمر إداري — لا مرة واحدة عند الفتح.**
    //
    // كان \`isOwner\` و\`canManageGame\` يُقرآن من ترويسات لحظة الاتصال ويُحفظان
    // إلى الأبد. وأثره عطلان متقابلان: منح «إدارة المباريات» لعضو لا يسري
    // عليه حتى يعيد فتح التطبيق، **وسحبها لا يسري أبداً** — فيبقى المالك
    // القديم يُدير المباراة بعد نقل الملكية. والسحب أخطر لأنه يُنتج سماحاً،
    // والسماح الخاطئ لا يشتكي منه أحد.
    //
    // والقراءة محمية بذاكرة خمس ثوانٍ داخل \`game_permissions.js\`، فلا تصير
    // قراءة Firestore لكل ضغطة زر.
    if (${className}.adminCommands.has(message.type)) {
      const refreshed = await refreshGamePermissions(this.env, {
        uid,
        roomId: session.roomId,
        fallbackIsOwner: session.isOwner,
        fallbackCanManageGame: session.canManageGame,
      });
      // فشل القراءة ليس رفضاً: يبقى الحكم المخزَّن كما كان.
      if (refreshed) {
        session.isOwner = refreshed.isOwner === true;
        session.canManageGame = refreshed.canManageGame === true;
        if (typeof session.socket?.serializeAttachment === 'function') {
          try {
            session.socket.serializeAttachment(session);
          } catch (_) {}
        }
      }
    }
    // التفكيك **بعد** التحديث: \`isOwner\` مطلوب في \`transfer_ownership\`،
    // وكان غائباً عن هذا التفكيك فيرفع \`ReferenceError\` عند أول نقل ملكية.
    const { isOwner, canManageGame } = session;
    switch (message.type) {
      case 'join':
        this.send(socket, this.publicStateSnapshot());
        break;

      case 'start_game':
        // \`canManageGame\` يشمل المالك ومدير المباريات معاً (يُحسبان من المصدر
        // في \`game_permissions.js\`)، فشرط التشغيل هو إدارتهما لا الملكية.
        if (!canManageGame) {
          this.send(socket, { type: 'error', message: 'forbidden' });
          return;
        }
        this.status = 'in_progress';
        this.players = [
          ...[...this.sessions]
            .filter((s) => !s.isSpectator)
            .map((s) => ({ id: s.uid, isBot: false })),
          ...this.bots.map((bot) => ({
            id: bot.id,
            name: bot.displayName,
            isBot: true,
            botDifficulty: bot.difficulty,
          })),
        ];
        this.broadcast({ type: 'game_started' });
        this.broadcast(this.publicStateSnapshot());
        this.scheduleBotTurnIfNeeded();
        break;

      case 'stop_game':
        if (!canManageGame) {
          this.send(socket, { type: 'error', message: 'forbidden' });
          return;
        }
        this.broadcast({ type: 'game_stopped' });
        break;

      case 'pause_game':
        if (!canManageGame) {
          this.send(socket, { type: 'error', message: 'forbidden' });
          return;
        }
        this.broadcast({ type: 'game_paused' });
        break;

      case 'resume_game':
        if (!canManageGame) {
          this.send(socket, { type: 'error', message: 'forbidden' });
          return;
        }
        this.broadcast({ type: 'game_resumed' });
        break;

      // ── أوامر التشكيل: **للمالك وحده** ──────────────────────────────────
      //
      // البوتات والاستبدال والإزالة ليست «تشغيل مباراة» بل تغيير من يلعب.
      // وكان مدير المباريات يستطيع إدخال بوتات وحظرها وطرد لاعبين — أي أن
      // تفويضاً محدوداً صار ملكية كاملة على التشكيل. والقصر على المالك هو ما
      // يجعل التفويض تفويضاً.
      case 'add_bot':
        if (!isOwner) {
          this.send(socket, { type: 'error', message: 'owner_only' });
          return;
        }
        handleSharedBotMessage({
          target: this,
          socket,
          isOwner,
          message,
          send: (sock, data) => this.send(sock, data),
          broadcast: (data) => this.broadcast(data),
          buildSnapshot: () => this.publicStateSnapshot(),
        });
        break;

      case 'remove_bot':
        if (!isOwner) {
          this.send(socket, { type: 'error', message: 'owner_only' });
          return;
        }
        handleSharedBotMessage({
          target: this,
          socket,
          isOwner,
          message,
          send: (sock, data) => this.send(sock, data),
          broadcast: (data) => this.broadcast(data),
          buildSnapshot: () => this.publicStateSnapshot(),
        });
        break;

      case 'ban_bot': {
        if (!isOwner) {
          this.send(socket, { type: 'error', message: 'owner_only' });
          return;
        }
        handleSharedBotMessage({
          target: this,
          socket,
          isOwner,
          message: { ...message, expectedEvent: 'bot_room_banned' },
          send: (sock, data) => this.send(sock, data),
          broadcast: (data) => this.broadcast(data),
          buildSnapshot: () => this.publicStateSnapshot(),
        });
        break;
      }

      case 'unban_bot': {
        if (!isOwner) {
          this.send(socket, { type: 'error', message: 'owner_only' });
          return;
        }
        handleSharedBotMessage({
          target: this,
          socket,
          isOwner,
          message: { ...message, expectedEvent: 'bot_room_unbanned' },
          send: (sock, data) => this.send(sock, data),
          broadcast: (data) => this.broadcast(data),
          buildSnapshot: () => this.publicStateSnapshot(),
        });
        break;
      }

      case 'remove_player': {
        const targetId = message.playerId || message.payload?.playerId || '';
        const selfRemoval = uid === targetId;
        if (!isOwner && !selfRemoval) {
          this.send(socket, { type: 'error', message: 'owner_only' });
          return;
        }
        const voluntaryLeave =
          selfRemoval &&
          (message.voluntaryLeave === true ||
            message.payload?.voluntaryLeave === true);
        if (voluntaryLeave) {
          this.removeMemberCompletely(targetId, { voluntaryLeave: true });
          break;
        }
        if (selfRemoval) {
          // **من أزال نفسه دون مغادرة الغرفة يبقى متفرجاً.** وإذا كان وسط مباراة وبقي آخرون يُعالج مقعده.
          for (const s of this.sessions) {
            if (s.uid === targetId) s.isSpectator = true;
          }
          this.replaceOrRemoveActivePlayer(targetId, { voluntaryLeave: false });
          break;
        }
        // **والطرد من المالك يُغلق المقبس برمز 4001.** بدونه يعيد العميل
        // الاتصال بعد ثانية ويعود المطرود إلى مقعده — أي أن الطرد لا يقع.
        this.removeMemberCompletely(targetId);
        break;
      }

      case 'transfer_ownership': {
        if (!isOwner) {
          this.send(socket, { type: 'error', message: 'forbidden' });
          return;
        }
        const newOwnerId = message.newOwnerId || message.payload?.newOwnerId || '';
        for (const s of this.sessions) {
          s.isOwner = s.uid === newOwnerId;
          if (s.isOwner) s.canManageGame = true;
        }
        this.broadcast({ type: 'ownership_transferred', ownerId: newOwnerId });
        break;
      }

      case 'replace_player':
        if (!isOwner) {
          this.send(socket, { type: 'error', message: 'owner_only' });
          return;
        }
        this.broadcast({
          type: 'player_replaced',
          outgoingPlayerId: message.outgoingPlayerId || message.payload?.outgoingPlayerId || '',
          incomingPlayerId: message.incomingPlayerId || message.payload?.incomingPlayerId || '',
        });
        break;

      case 'set_spectator': {
        const targetId = message.playerId || message.payload?.playerId || uid;
        const targetIsSpectator = message.isSpectator === true || message.payload?.isSpectator === true;
        // **نفسه أو المالك.** مدير المباريات لا يغيّر أدوار الآخرين: هذا
        // تشكيل لا تشغيل.
        if (!isOwner && uid !== targetId) {
          this.send(socket, { type: 'error', message: 'owner_only' });
          return;
        }
        for (const s of this.sessions) {
          if (s.uid === targetId) {
            s.isSpectator = targetIsSpectator;
          }
        }
        this.broadcast({
          type: 'event',
          name: 'player_role_changed',
          playerId: targetId,
          isSpectator: targetIsSpectator,
        });
        break;
      }

      case 'move':
        if (session.isSpectator) {
          this.send(socket, { type: 'error', message: 'spectators_cannot_choose' });
          return;
        }
        this.broadcast({ type: 'event', name: 'move_accepted', move: message.move, playerId: uid });
        this.scheduleBotTurnIfNeeded();
        break;

      default:
        this.send(socket, { type: 'error', message: 'unknown_message' });
        break;
    }
  }

  /// يُشرك البوتات المضافة في المباراة الفعلية وفق مستواها (\`standard\` / \`champion\`).
  scheduleBotTurnIfNeeded() {
    if (this.status !== 'in_progress') return;
    for (const bot of this.bots) {
      if (!this.players.some((p) => p.id === bot.id && p.isBot)) continue;
      // نقطة توسعة لمنطق الذكاء الاصطناعي الخاص بكل لعبة وفق \`bot.difficulty\`.
      this.broadcast({
        type: 'event',
        name: 'bot_turn_ready',
        playerId: bot.id,
        difficulty: bot.difficulty,
      });
    }
  }
}
`;
}

function route({ id, binding }) {
  return `export async function handleGameRoute(request, env, url, shared) {
  if (request.method !== 'GET') {
    return shared.response({ error: 'method_not_allowed' }, 405);
  }
  const firebaseUser = await shared.verifyFirebaseUser(request, env);
  if (!firebaseUser) return shared.response({ error: 'unauthenticated' }, 401);

  const roomId = url.pathname.substring('/v1/${id}/'.length);
  if (!/^[A-Za-z0-9_-]{1,64}$/.test(roomId)) {
    return shared.response({ error: 'invalid_room' }, 400);
  }
  const membership = await shared.verifyRoomMembership(request, roomId, firebaseUser.uid);
  if (membership && membership.configured && !membership.isMember) {
    return shared.response({ error: 'room_membership_required' }, 403);
  }
  if (!env.${binding}) {
    return shared.response({ error: 'game_not_configured' }, 503);
  }

  let isOwner = await shared.verifyRoomOwner(request, roomId, firebaseUser.uid);
  const roomMembers = await shared.readRoomMemberEligibility(roomId);
  const membersList = roomMembers && roomMembers.ok && Array.isArray(roomMembers.members)
      ? roomMembers.members
      : [];
  const ownerMember = membersList.find((m) => m.role === 'owner');
  // **لا يُقرأ معرّف المالك من العميل إطلاقًا.**
  // ولا يُقبل معرّف مالك من query string ولا من ترويسة: أي عضو في الغرفة يستطيع
  // أن يرسل معرّفه هو فيصبح «مالكًا» بكل الصلاحيات (بدء المباراة وإيقافها
  // وإضافة البوتات وحذفها واستبدال اللاعبين). والملكية تُشتقّ من الخادم وحده
  // عبر verifyRoomOwner وقراءة أعضاء الغرفة.
  const ownerId = isOwner
      ? firebaseUser.uid
      : (ownerMember ? (ownerMember.uid || ownerMember.userId || ownerMember.id) : '');
  if (!isOwner) {
    const callerMember = membersList.find((m) => (m.uid || m.userId || m.id) === firebaseUser.uid);
    if (callerMember && callerMember.role === 'owner') {
      isOwner = true;
    } else if (membersList.length === 1) {
      // القائمة مقروءة وفيها عضو واحد فقط وهو المتصل نفسه: الحالة المشروعة
      // الوحيدة للترقية التلقائية. أما القائمة **الفارغة** (تعذّرت القراءة) فلا
      // تُرقّي أحدًا؛ وكان الشرط «<= 1» يمنح الملكية لأي متصل عند فشل القراءة.
      const onlyMember = membersList[0];
      const onlyMemberId = onlyMember.uid || onlyMember.userId || onlyMember.id;
      if (onlyMemberId === firebaseUser.uid) isOwner = true;
    }
  }
  let canManageGame = isOwner;
  if (!canManageGame && typeof shared.verifyRoomGameManager === 'function') {
    canManageGame = await shared.verifyRoomGameManager(request, roomId, firebaseUser.uid);
  }
  const membersJson = JSON.stringify(membersList);

  if (request.headers.get('Upgrade') !== 'websocket') {
    return new Response('WebSocket upgrade required', { status: 426 });
  }

  const durableId = env.${binding}.idFromName(roomId);
  const forwardedHeaders = new Headers(request.headers);
  forwardedHeaders.set('Upgrade', 'websocket');
  forwardedHeaders.set('X-GamePlanet-User-Id', firebaseUser.uid);
  forwardedHeaders.set('x-gameplanet-user-id', firebaseUser.uid);
  forwardedHeaders.set('x-gameplanet-authenticated-uid', firebaseUser.uid);
  forwardedHeaders.set('X-GamePlanet-Is-Owner', String(isOwner === true));
  forwardedHeaders.set('x-gameplanet-is-owner', String(isOwner === true));
  forwardedHeaders.set('X-GamePlanet-Can-Manage-Game', String(canManageGame === true));
  forwardedHeaders.set('x-gameplanet-can-manage-game', String(canManageGame === true));
  forwardedHeaders.set('X-GamePlanet-Room-Id', roomId);
  forwardedHeaders.set('x-gameplanet-room-id', roomId);
  forwardedHeaders.set('X-GamePlanet-Room-Owner-Id', ownerId);
  forwardedHeaders.set('x-gameplanet-room-owner-id', ownerId);
  forwardedHeaders.set('X-GamePlanet-Room-Members', membersJson);
  forwardedHeaders.set('x-gameplanet-room-members', membersJson);

  const forwardedRequest = new Request(request, { headers: forwardedHeaders });
  return env.${binding}.get(durableId).fetch(forwardedRequest);
}
`;
}

function flutterTest() {
  return `import 'package:flutter_test/flutter_test.dart';

void main() {
  test('استبدل هذا الاختبار بحالة GamePanel حقيقية قابلة للوصول', () {
    expect(true, isTrue);
  });
}
`;
}

function workerTest(className) {
  return `import assert from 'node:assert/strict';
import { ${className} } from '../worker/match.js';

// أكمل اختبارات قواعد حقيقية تستعمل Durable Object اللعبة نفسه.
function createGame() {
  const state = { storage: { get: async () => null, put: async () => {} } };
  return new ${className}(state, {});
}

test('member_can_join', async () => {
  const game = createGame();
  assert.ok(game, 'يجب إنشاء Durable Object الحقيقي');
});

test('non_member_is_rejected', () => {
  assert.fail('أكمل اختبار رفض غير العضو باستدعاء المسار الحقيقي');
});

test('owner_can_start_game', () => {
  assert.fail('أكمل اختبار بدء اللعبة للمالك');
});

test('game_manager_can_start_game', () => {
  assert.fail('أكمل اختبار بدء اللعبة لمدير المباريات');
});

test('non_owner_start_is_rejected', () => {
  assert.fail('أكمل اختبار رفض بدء اللعبة لغير المصرح له');
});

test('out_of_turn_move_is_rejected', () => {
  assert.fail('أكمل اختبار الحركة خارج الدور على منطق اللعبة الحقيقي');
});

test('legal_move_changes_state', () => {
  assert.fail('أكمل اختبار تغير الحالة بعد حركة قانونية');
});

test('round_can_finish', () => {
  assert.fail('أكمل اختبار نهاية الجولة');
});

test('owner_can_replace_player', () => {
  assert.fail('أكمل اختبار استبدال اللاعب للمالك');
});

test('replacement_inherits_authoritative_state', () => {
  assert.fail('أكمل اختبار وراثة الحالة السلطوية عند الاستبدال');
});

test('replacement_rejects_spectator_or_active_member', () => {
  assert.fail('أكمل اختبار رفض الاستبدال للمتفرج أو العضو النشط');
});

test('replacement_rejects_unsafe_transition', () => {
  assert.fail('أكمل اختبار رفض الانتقال غير الآمن عند الاستبدال');
});
`;
}

async function promptBotsChoiceIfInteractive(values) {
  if (values.botsExplicit || !process.stdin.isTTY) return values.bots;
  const rl = createInterface({ input: process.stdin, output: process.stdout });
  try {
    console.log('\nهل تدعم هذه اللعبة البوتات؟ (يُربط معها البوتات الـ ٨٠ الموحّدة: ١٠ عادي + ١٠ صعب لكل لغة)');
    console.log('  1) نعم، تفعيل البوتات في القالب');
    console.log('  2) لا، بدون بوتات');
    const answer = (await rl.question('اختر [1/2] (الافتراضي 2): ')).trim().toLowerCase();
    return answer === '1' || answer === 'نعم' || answer === 'y' || answer === 'yes';
  } finally {
    rl.close();
  }
}

async function main() {
  const values = readArguments(process.argv.slice(2));
  values.bots = await promptBotsChoiceIfInteractive(values);
  const root = path.resolve(process.cwd(), values.directory, values.id);
  if (await fileExists(root)) {
    throw new Error(`المجلد موجود بالفعل لحماية ملفاتك: ${root}`);
  }
  const className = `${pascalCase(values.id)}MatchObject`;
  const binding = bindingName(values.id);
  const files = new Map([
    ['game-package.json', manifest({ ...values, binding, className })],
    ['game-protocol.json', protocol()],
        ['RULES.ar.md', '# قواعد اللعبة\n\nاكتب القواعد النهائية هنا قبل البرمجة.\n'],
    ['RULES_TRACEABILITY.md', `# خريطة تتبع قواعد اللعبة — RULES.ar.md

| المعرّف | القاعدة | تنفيذ Worker | رسالة البروتوكول | الاختبار |
|---|---|---|---|---|
| R-001 | العضو يستطيع الانضمام | route.js / match.js | join | member_can_join |
| R-002 | غير العضو يُرفض | route.js | error | non_member_is_rejected |
| R-003 | المالك يستطيع بدء اللعبة | match.js | start_game | owner_can_start_game |
| R-004 | مدير المباريات يستطيع بدء اللعبة | match.js | start_game | game_manager_can_start_game |
| R-005 | غير المصرح له يُرفض عند بدء اللعبة | match.js | error | non_owner_start_is_rejected |
| R-006 | إيقاف اللعبة واستئنافها | match.js | stop_game / pause_game / resume_game | game_started / game_stopped / game_paused / game_resumed |
| R-007 | إضافة البوت وإزالته | match.js | add_bot / remove_bot | bot_added / bot_removed |
| R-008 | حظر البوت وفك حظره | match.js | ban_bot / unban_bot | bot_room_banned / bot_room_unbanned |
| R-009 | تبديل حالة المتفرج | match.js | set_spectator | event |
| R-010 | إزالة لاعب عند المغادرة أو الطرد | match.js | remove_player | player_removed |
| R-011 | نقل ملكية الغرفة حياً | match.js | transfer_ownership | ownership_transferred |
| R-012 | حركة خارج الدور تُرفض | match.js | move / error | out_of_turn_move_is_rejected |
| R-013 | حركة قانونية تغيّر الحالة | match.js | move / event | legal_move_changes_state |
| R-014 | الجولة يمكن أن تنتهي وتُرسل لقطة | match.js | snapshot | round_can_finish |
| R-015 | المالك يستطيع استبدال لاعب | match.js | replace_player | owner_can_replace_player |
| R-016 | الاستبدال يرث الحالة السلطوية | match.js | player_replaced | replacement_inherits_authoritative_state |
| R-017 | الاستبدال يرفض المتفرج أو العضو النشط | match.js | error | replacement_rejects_spectator_or_active_member |
| R-018 | الاستبدال يرفض الانتقال غير الآمن | match.js | error | replacement_rejects_unsafe_transition |
`],
    ['OPEN_QUESTIONS.md', ''],
    ['README.ar.md', '# حزمة لعبة جديدة\n\nأكمل القالب ثم شغّل dry-run من مصدر GamePlanet. لا تترك حركة تجريبية أو اختباراً شكلياً.\n'],

    ['flutter/game_panel.dart', panel(values.id)],
    ['flutter/game_live_client.dart', liveClient(values.id)],
    ['flutter/room_actions.dart', roomActions(values.id)],
    // **وملف الترجمات يُصدره القالب، لا الكاتب.** المستورد يفرضه «واجباً»،
    // وتركُه للكاتب يعني حزمة تُرفض برسالة عن ملف لم يذكره القالب قطّ.
    ['flutter/strings.json', stringsJson()],
    ['worker/match.js', match(className)],
    ['worker/route.js', route({ id: values.id, binding })],
    ['tests/game_panel_test.dart', flutterTest()],
        ['tests/game_rules_test.mjs', workerTest(className)],

        ['assets/audio/ضع_الأصوات_الحقيقية_هنا.txt', 'ضع ملفات WAV أو MP3 الأصلية هنا، ثم حدّث assets.required في game-package.json.\n'],

  ]);
  for (const [relative, content] of files) {
    await writeNew(path.join(root, relative), content);
  }
  console.log(`\nتم إنشاء قالب حزمة جديد: ${root}`);
  console.log('الخطوة التالية: أكمل القواعد والكود والأصوات، ثم نفّذ dry-run من مصدر GamePlanet.');
}

main().catch((error) => {
  console.error(`\nأوقف إنشاء القالب: ${error.message}`);
  process.exitCode = 1;
});
