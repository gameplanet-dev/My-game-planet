// Design reminder: Imported game modules are registered only by the package
// importer. Each module owns gameplay; GamePlanet owns rooms, access, voice,
// invitations, presence, and accessibility.
//
// **هذا الملف هو العقد الوحيد بين الغرفة المشتركة وأي لعبة.** كل ما تحتاجه
// الشاشة المشتركة لتشغيل لعبة لا تعرفها موجود هنا كخطّاف (hook). والقاعدة:
// إن كانت الشاشة تسأل عن شيء لا يجيب عنه هذا العقد، فذلك عطل لا نقص تصميم —
// لأنه يعني أن الشاشة تعرف اسم لعبة بعينها.
import 'package:material_ui/material_ui.dart';

import '../../../shared/models/room.dart';
import 'imported_game_integration.dart';

import 'rock-paper-scissors/game_panel.dart' as rock_paper_scissors_module;
import 'rock-paper-scissors/room_actions.dart' as rock_paper_scissors_module_actions;
import 'dark-island/game_panel.dart' as dark_island_module;
import 'dark-island/room_actions.dart' as dark_island_module_actions;
import 'clash-of-geniuses/game_panel.dart' as clash_of_geniuses_module;
import 'clash-of-geniuses/room_actions.dart' as clash_of_geniuses_module_actions;
import 'domino/game_panel.dart' as domino_module;
import 'domino/room_actions.dart' as domino_module_actions;
import 'domino/round_info.dart' as domino_round_info;
// GAME_IMPORT:IMPORTS

typedef ImportedGameRoomAction = Future<void> Function({
  required BuildContext context,
  required Room room,
  required String currentUserId,
});

typedef ImportedGameReplacePlayer = Future<void> Function({
  required Room room,
  required String outgoingPlayerId,
  required String incomingPlayerId,
  required String incomingPlayerName,
});

/// اللاعبون النشطون في المباراة — يُشتق من snapshot اللعبة السلطوي.
typedef ImportedGameActivePlayerIds = Set<String> Function({
  required Room room,
});

/// بوتات محظورة من الغرفة (تُدار عبر خادم اللعبة السلطوي).
typedef ImportedGameBannedBots = List<Map<String, dynamic>> Function({
  required Room room,
});

typedef ImportedGameBotAction = void Function({
  required Room room,
  required String botId,
});

typedef ImportedGameMemberAction = void Function({
  required Room room,
  required String memberId,
});

typedef ImportedGameSetSpectator = void Function({
  required Room room,
  required String memberId,
  required bool isSpectator,
});

typedef ImportedGameTransferOwnership = void Function({
  required Room room,
  required String newOwnerId,
});

/// أيقونة الغرفة التي تظهر في قائمة الإنشاء والانضمام.
///
/// **دالة لا قيمة**، وسبب ذلك تقني لا أسلوبي: Flutter يقصّ خطّ الأيقونات في
/// بناء الإصدار، و`IconData` غير الثابت يُفشل البناء برسالة
/// «cannot tree shake icons fonts». والقيمة العائدة هنا ثابت `Icons.x` داخل
/// وحدة اللعبة، فيبقى القصّ سليماً.
typedef ImportedGameIcon = IconData Function();

/// مدخل معلومات الجولة في قائمة إجراءات الغرفة — خطّاف اختياري.
///
/// **لماذا خطّاف لا زرّ في الشاشة المشتركة؟** لأن «معلومات الجولة» مفهوم
/// تملكه اللعبة وحدها: الدومينو يعرض القطع الخارجة والمخزون والنقاط،
/// ولعبة أخرى قد لا يكون لها جولة أصلًا. الشاشة المشتركة تعرض ما يعيده
/// الخطّاف في أول القائمة إن وُجد، ولا تعرض شيئًا إن غاب — فلا تعرف اسم
/// أي لعبة ولا تفترض أن لكل لعبة جولة.
typedef ImportedGameRoundInfoEntry = Widget Function({
  required Room room,
  required String currentUserId,
});

class ImportedGameRegistration {
  const ImportedGameRegistration({
    required this.id,
    required this.roomType,
    required this.titles,
    required this.descriptions,
    required this.minimumPlayers,
    required this.maximumPlayers,
    required this.supportsBots,
    required this.supportsSpectators,
    required this.supportsTeams,
    required this.panelBuilder,
    this.showHowToPlay,
    this.showStartGame,
    this.showAddBot,
    this.activePlayerIds,
    this.replacePlayer,
    this.bannedBots,
    this.banBot,
    this.unbanBot,
    this.kickBot,
    this.handleMemberRemoved,
    this.handleVoluntaryLeave,
    this.setMemberSpectator,
    this.transferOwnership,
    this.connect,
    this.events,
    this.announcementFor,
    this.isPlayingMatch,
    this.liveStatus,
    this.stopGame,
    this.pauseGame,
    this.resumeGame,
    this.botParticipants,
    this.dispose,
    this.roomIcon,
    this.wrapControls,
    this.roundInfoEntry,
  });

  final String id;
  final RoomTableType roomType;
  final Map<String, String> titles;
  final Map<String, String> descriptions;
  final int minimumPlayers;
  final int maximumPlayers;
  final bool supportsBots;
  final bool supportsSpectators;
  final bool supportsTeams;
  final Widget Function({required Room room, required String currentUserId})
  panelBuilder;
  final Widget Function({
    required BuildContext context,
    required Room room,
    required String currentUserId,
    required Widget child,
  })?
  wrapControls;
  final ImportedGameRoomAction? showHowToPlay;
  final ImportedGameRoomAction? showStartGame;
  final ImportedGameRoomAction? showAddBot;
  final ImportedGameActivePlayerIds? activePlayerIds;
  final ImportedGameReplacePlayer? replacePlayer;
  final ImportedGameBannedBots? bannedBots;
  final ImportedGameBotAction? banBot;
  final ImportedGameBotAction? unbanBot;
  final ImportedGameBotAction? kickBot;
  final ImportedGameMemberAction? handleMemberRemoved;
  final ImportedGameMemberAction? handleVoluntaryLeave;
  final ImportedGameSetSpectator? setMemberSpectator;
  final ImportedGameTransferOwnership? transferOwnership;

  /// ── خطّافات دورة حياة اللعبة ──────────────────────────────────────────
  /// افتقادها لا يكسر البناء، بل يُنتج غرفة «تبدو سليمة ولا تعمل»: لا اتصال،
  /// ولا حالة مباراة، ولا أزرار إيقاف. ولذلك يحرسها
  /// `tool/check_game_import_readiness.mjs` قبل الاستيراد لا بعده.
  final ImportedGameConnect? connect;
  final ImportedGameEvents? events;
  final ImportedGameAnnouncementFor? announcementFor;
  final ImportedGameIsPlaying? isPlayingMatch;
  final ImportedGameLiveStatus? liveStatus;
  final ImportedGameLiveCommand? stopGame;
  final ImportedGameLiveCommand? pauseGame;
  final ImportedGameLiveCommand? resumeGame;
  final ImportedGameBots? botParticipants;
  final ImportedGameDispose? dispose;

  /// أيقونة اللعبة في القوائم. اختيارية، ولغيابها أيقونة عامة.
  final ImportedGameIcon? roomIcon;

  /// مدخل معلومات الجولة أول قائمة إجراءات الغرفة. اختياري؛ غيابه يعني
  /// أن اللعبة لا تعرض معلومات جولة، فلا يظهر عنصر فارغ في القائمة.
  final ImportedGameRoundInfoEntry? roundInfoEntry;

  String titleFor(String languageCode) =>
      titles[languageCode] ?? titles['ar'] ?? id;

  String descriptionFor(String languageCode) =>
      descriptions[languageCode] ?? descriptions['ar'] ?? '';

  /// هل مباراة هذه اللعبة جارية الآن؟ القرار في وحدة خالصة محروسة.
  bool isMatchActive(Room room) =>
      ImportedGameIntegration.isMatchActive(liveStatus?.call(room: room));

  /// مباراة قائمة موقوفة مؤقتاً — يقلب زرّ الإيقاف المؤقت إلى استئناف.
  bool isPaused(Room room) =>
      ImportedGameIntegration.isPaused(liveStatus?.call(room: room));

  /// هل هذا المستخدم لاعب في المباراة الجارية؟
  ///
  /// الشرطان معاً: مباراة جارية **و** المستخدم لاعب فيها. لعبة بلا
  /// `isPlayingMatch` لا تدّعي أن أحداً يلعب — الأصل ألا نُخفي مؤثرات
  /// الخلفية ولا نُعلن «مشغول في مباراة» بلا دليل.
  bool isUserPlaying({required Room room, required String userId}) =>
      isMatchActive(room) &&
      (isPlayingMatch?.call(room: room, userId: userId) ?? false);

  /// البوتات الحاضرة الآن، بصيغة موحّدة للعرض.
  List<Map<String, dynamic>> presentBots({required Room room}) =>
      botParticipants?.call(room: room) ?? const <Map<String, dynamic>>[];
}

abstract final class ImportedGamesRegistry {
  static final registrations = <ImportedGameRegistration>[
    ImportedGameRegistration(
      id: 'rock-paper-scissors',
      roomType: RoomTableType.rockPaperScissors,
      titles: const <String, String>{
        'ar': 'حجر ورقة مقص',
        'en': 'Rock Paper Scissors',
        'fr': 'Pierre Papier Ciseaux',
        'es': 'Piedra Papel Tijera',
      },
      descriptions: const <String, String>{
        'ar': 'لعبة حجر ورقة مقص للمكفوفين بمؤثرات صوتية حماسية، بمباريات 1 ضد 1 ووضع فرق 2 ضد 2 مع دعم البوتات واشتراط 10 ثوان للدور.',
        'en': 'Accessible Rock Paper Scissors with immersive 3D audio, 1v1 and 2v2 team matches, bots, and 10s turns.',
        'fr': 'Pierre-Papier-Ciseaux accessible avec audio 3D immersif, matchs 1v1 et équipes 2v2, bots et tours de 10 secondes.',
        'es': 'Piedra, Papel o Tijera accesible con audio 3D inmersivo, partidas 1v1 y por equipos 2v2, bots y turnos de 10 segundos.',
      },
      minimumPlayers: 2,
      maximumPlayers: 4,
      supportsBots: true,
      supportsSpectators: true,
      supportsTeams: true,
      activePlayerIds: ({required room}) =>
          rock_paper_scissors_module_actions.activePlayerIds(room: room),
      replacePlayer: ({required room, required outgoingPlayerId, required incomingPlayerId, required incomingPlayerName}) =>
          rock_paper_scissors_module_actions.replacePlayer(
            room: room,
            outgoingPlayerId: outgoingPlayerId,
            incomingPlayerId: incomingPlayerId,
            incomingPlayerName: incomingPlayerName,
          ),
      panelBuilder: ({required room, required currentUserId}) =>
          rock_paper_scissors_module.GamePanel(
            room: room,
            currentUserId: currentUserId,
          ),
      showHowToPlay: ({required context, required room, required currentUserId}) =>
          rock_paper_scissors_module_actions.showGameHowToPlay(
            context: context,
            room: room,
            currentUserId: currentUserId,
          ),
      showStartGame: ({required context, required room, required currentUserId}) =>
          rock_paper_scissors_module_actions.showGameStartGame(
            context: context,
            room: room,
            currentUserId: currentUserId,
          ),
      showAddBot: ({required context, required room, required currentUserId}) =>
          rock_paper_scissors_module_actions.showGameAddBot(
            context: context,
            room: room,
            currentUserId: currentUserId,
          ),
      bannedBots: ({required room}) =>
          rock_paper_scissors_module_actions.bannedBots(room: room),
      banBot: ({required room, required botId}) =>
          rock_paper_scissors_module_actions.banBot(room: room, botId: botId),
      unbanBot: ({required room, required botId}) =>
          rock_paper_scissors_module_actions.unbanBot(room: room, botId: botId),
      kickBot: ({required room, required botId}) =>
          rock_paper_scissors_module_actions.kickBot(room: room, botId: botId),
      handleMemberRemoved: ({required room, required memberId}) =>
          rock_paper_scissors_module_actions.handleMemberRemoved(
            room: room,
            memberId: memberId,
          ),
      handleVoluntaryLeave: ({required room, required memberId}) =>
          rock_paper_scissors_module_actions.handleVoluntaryLeave(
            room: room,
            memberId: memberId,
          ),
      setMemberSpectator: ({required room, required memberId, required isSpectator}) =>
          rock_paper_scissors_module_actions.setMemberSpectator(
            room: room,
            memberId: memberId,
            isSpectator: isSpectator,
          ),
      transferOwnership: ({required room, required newOwnerId}) =>
          rock_paper_scissors_module_actions.transferOwnership(
            room: room,
            newOwnerId: newOwnerId,
          ),
      // ── خطّافات دورة حياة المباراة ──
      // غيابها كان يجعل غرفة حجر ورقة مقص تعمل بنصف عقد: لا اتصال لأي لعبة
      // أخرى، ولا حالة مباراة، ولا أزرار إيقاف. انظر §"خطّافات التكامل" في
      // `tool/game_import/INTEGRATION_DESIGN.md`.
      connect: ({required room}) =>
          rock_paper_scissors_module_actions.ensureConnection(room: room),
      events: ({required room}) =>
          rock_paper_scissors_module_actions.events(room: room),
      announcementFor: ({required context, required event}) =>
          rock_paper_scissors_module_actions.announcementFor(
            context: context,
            event: event,
          ),
      isPlayingMatch: ({required room, required userId}) =>
          rock_paper_scissors_module_actions.isPlayingMatch(
            room: room,
            userId: userId,
          ),
      liveStatus: ({required room}) =>
          rock_paper_scissors_module_actions.liveStatus(room: room),
      stopGame: ({required room}) =>
          rock_paper_scissors_module_actions.stopGame(room: room),
      pauseGame: ({required room}) =>
          rock_paper_scissors_module_actions.pauseGame(room: room),
      resumeGame: ({required room}) =>
          rock_paper_scissors_module_actions.resumeGame(room: room),
      botParticipants: ({required room}) =>
          rock_paper_scissors_module_actions.botParticipants(room: room),
      dispose: ({required roomId}) =>
          rock_paper_scissors_module_actions.disposeForRoom(roomId: roomId),
      roomIcon: () => rock_paper_scissors_module_actions.roomIcon(),
      wrapControls: ({required context, required room, required currentUserId, required child}) =>
          rock_paper_scissors_module_actions.wrapControls(
            context: context,
            room: room,
            currentUserId: currentUserId,
            child: child,
          ),
    ),
    ImportedGameRegistration(
      id: 'dark-island',
      roomType: RoomTableType.darkIsland,
      titles: const <String, String>{
        'ar': 'جزيرة الظلام',
        'en': 'Dark Island',
        'fr': 'Île des ténèbres',
        'es': 'Isla Oscura',
      },
      descriptions: const <String, String>{
        'ar': 'مطاردة صوتية من خمس مراحل بين حارسة الظلام والهاربين.',
        'en': 'A five-stage audio chase between the Dark Guardian and the runners.',
        'fr': 'Une poursuite audio en cinq étapes entre la Gardienne des ténèbres et les fugitifs.',
        'es': 'Una persecución sonora de cinco fases entre la Guardiana Oscura y los fugitivos.',
      },
      minimumPlayers: 1,
      maximumPlayers: 4,
      supportsBots: true,
      supportsSpectators: true,
      supportsTeams: false,
      activePlayerIds: ({required room}) =>
          dark_island_module_actions.activePlayerIds(room: room),
      replacePlayer: ({required room, required outgoingPlayerId, required incomingPlayerId, required incomingPlayerName}) =>
          dark_island_module_actions.replacePlayer(
            room: room,
            outgoingPlayerId: outgoingPlayerId,
            incomingPlayerId: incomingPlayerId,
            incomingPlayerName: incomingPlayerName,
          ),
      panelBuilder: ({required room, required currentUserId}) =>
          dark_island_module.GamePanel(
            room: room,
            currentUserId: currentUserId,
          ),
      showHowToPlay: ({required context, required room, required currentUserId}) =>
          dark_island_module_actions.showGameHowToPlay(
            context: context,
            room: room,
            currentUserId: currentUserId,
          ),
      showStartGame: ({required context, required room, required currentUserId}) =>
          dark_island_module_actions.showGameStartGame(
            context: context,
            room: room,
            currentUserId: currentUserId,
          ),
      showAddBot: ({required context, required room, required currentUserId}) =>
          dark_island_module_actions.showGameAddBot(
            context: context,
            room: room,
            currentUserId: currentUserId,
          ),
      bannedBots: ({required room}) =>
          dark_island_module_actions.bannedBots(room: room),
      banBot: ({required room, required botId}) =>
          dark_island_module_actions.banBot(room: room, botId: botId),
      unbanBot: ({required room, required botId}) =>
          dark_island_module_actions.unbanBot(room: room, botId: botId),
      kickBot: ({required room, required botId}) =>
          dark_island_module_actions.kickBot(room: room, botId: botId),
      handleMemberRemoved: ({required room, required memberId}) =>
          dark_island_module_actions.handleMemberRemoved(room: room, memberId: memberId),
      handleVoluntaryLeave: ({required room, required memberId}) =>
          dark_island_module_actions.handleVoluntaryLeave(room: room, memberId: memberId),
      setMemberSpectator: ({required room, required memberId, required isSpectator}) =>
          dark_island_module_actions.setMemberSpectator(
            room: room,
            memberId: memberId,
            isSpectator: isSpectator,
          ),
      transferOwnership: ({required room, required newOwnerId}) =>
          dark_island_module_actions.transferOwnership(room: room, newOwnerId: newOwnerId),
      // أوامر المالك على المباراة الجارية — صارت معرّفة لأن الخادم صار يعرفها
      // (`stop_game` · `pause_game` · `resume_game`)، وبالأسماء نفسها في حجر
      // ورقة مقص. وتسجيلها هنا هو ما يجعل الغرفة **تعرض الأزرار** وتُعلن
      // النجاح؛ فغيابها كان يجعل الأزرار لا تُعرض أصلاً. راجع room_actions.dart.
      stopGame: ({required room}) =>
          dark_island_module_actions.stopGame(room: room),
      pauseGame: ({required room}) =>
          dark_island_module_actions.pauseGame(room: room),
      resumeGame: ({required room}) =>
          dark_island_module_actions.resumeGame(room: room),
      botParticipants: ({required room}) =>
          dark_island_module_actions.botParticipants(room: room),
      roomIcon: () => dark_island_module_actions.roomIcon(),
      // خطّافات دورة حياة المباراة — تُقرأ منها الغرفة المشتركة، فلا تعرف أي
      // ملف في features/rooms اسم هذه اللعبة. وجودها إلزامي ويفحصه المستورد
      // قبل الكتابة؛ وغيابها لا يكسر البناء بل يُنتج غرفة تبدو سليمة ولا تعمل.
      connect: ({required room}) =>
          dark_island_module_actions.ensureConnection(room: room),
      events: ({required room}) =>
          dark_island_module_actions.events(room: room),
      announcementFor: ({required context, required event}) =>
          dark_island_module_actions.announcementFor(
            context: context,
            event: event,
          ),
      isPlayingMatch: ({required room, required userId}) =>
          dark_island_module_actions.isPlayingMatch(room: room, userId: userId),
      liveStatus: ({required room}) =>
          dark_island_module_actions.liveStatus(room: room),
      dispose: ({required roomId}) =>
          dark_island_module_actions.disposeForRoom(roomId: roomId),
    ),
    ImportedGameRegistration(
      id: 'clash-of-geniuses',
      roomType: RoomTableType.clashOfGeniuses,
      titles: const <String, String>{
        'ar': 'صراع العباقرة',
        'en': 'Clash of Geniuses',
        'fr': 'Choc des Génies',
        'es': 'Duelo de Genios',
      },
      descriptions: const <String, String>{
        'ar': 'لعبة أسئلة صوتية تنافسية لـ 2 إلى 4 لاعبين (فردي أو فرق 2 ضد 2) مع دعم البوتات وأرواح متدرجة وجولات حسم.',
        'en': 'A competitive trivia audio game for 2 to 4 players (solo or 2v2 teams) with bots, scaled lives, and decider rounds.',
        'fr': 'Un jeu-questionnaire audio compétitif pour 2 à 4 joueurs (solo ou équipes 2v2) avec bots, vies évolutives et manches décisives.',
        'es': 'Un juego de preguntas y respuestas de audio competitivo para 2 a 4 jugadores (individual o equipos 2v2) con bots, vidas escaladas y rondas decisivas.',
      },
      // **متسابقان لا واحد — تطابقًا مع فحص العميل الفعلي.**
      // كان الرقم 1 هنا بينما `showGameStartGame` ترفض البدء بأقل من متسابقين
      // («تحتاج اللعبة إلى لاعبين اثنين على الأقل. يرجى إضافة بوت أو انتظار
      // انضمام لاعب آخر.»). أي أن إعلان الحدّ الأدنى كان يخالف السلوك الذي
      // يراه اللاعب. والبوت يُحتسب متسابقًا، فللاعب المنفرد أن يبدأ بإضافة بوت.
      // (وحقل `minimumPlayers` لا يُستهلك في أي موضع بعد؛ فالتعديل تصحيح
      // إعلان لا تغيير سلوك.)
      minimumPlayers: 2,
      maximumPlayers: 4,
      supportsBots: true,
      supportsSpectators: true,
      supportsTeams: true,
      activePlayerIds: ({required room}) =>
          clash_of_geniuses_module_actions.activePlayerIds(room: room),
      replacePlayer: ({required room, required outgoingPlayerId, required incomingPlayerId, required incomingPlayerName}) =>
          clash_of_geniuses_module_actions.replacePlayer(
            room: room,
            outgoingPlayerId: outgoingPlayerId,
            incomingPlayerId: incomingPlayerId,
            incomingPlayerName: incomingPlayerName,
          ),
      panelBuilder: ({required room, required currentUserId}) =>
          clash_of_geniuses_module.GamePanel(
            room: room,
            currentUserId: currentUserId,
          ),
      showHowToPlay: ({required context, required room, required currentUserId}) =>
          clash_of_geniuses_module_actions.showGameHowToPlay(
            context: context,
            room: room,
            currentUserId: currentUserId,
          ),
      showStartGame: ({required context, required room, required currentUserId}) =>
          clash_of_geniuses_module_actions.showGameStartGame(
            context: context,
            room: room,
            currentUserId: currentUserId,
          ),
      showAddBot: ({required context, required room, required currentUserId}) =>
          clash_of_geniuses_module_actions.showGameAddBot(
            context: context,
            room: room,
            currentUserId: currentUserId,
          ),
      bannedBots: ({required room}) =>
          clash_of_geniuses_module_actions.bannedBots(room: room),
      banBot: ({required room, required botId}) =>
          clash_of_geniuses_module_actions.banBot(room: room, botId: botId),
      unbanBot: ({required room, required botId}) =>
          clash_of_geniuses_module_actions.unbanBot(room: room, botId: botId),
      kickBot: ({required room, required botId}) =>
          clash_of_geniuses_module_actions.kickBot(room: room, botId: botId),
      stopGame: ({required room}) =>
          clash_of_geniuses_module_actions.stopGame(room: room),
      pauseGame: ({required room}) =>
          clash_of_geniuses_module_actions.pauseGame(room: room),
      resumeGame: ({required room}) =>
          clash_of_geniuses_module_actions.resumeGame(room: room),
      botParticipants: ({required room}) =>
          clash_of_geniuses_module_actions.botParticipants(room: room),
      // **كان هذا الخطّاف غائبًا — وهو خطّاف «حجر ورقة مقص» و«جزيرة الظلام».**
      // والغرفة المشتركة تناديه بـ`?.` فغيابه لا يُظهر أي خطأ؛ يبقى العضو
      // المطرود في قائمة لاعبي المباراة حتى يُغلق عميله مقبسه، وبما أنه لن
      // يجيب فلا تُحسم جولة أبدًا بإجابة الحاضرين — تنتهي كلها بمهلة الوقت
      // الكاملة. والآن يُبلَّغ الخادم قبل تنفيذ الطرد.
      handleMemberRemoved: ({required room, required memberId}) =>
          clash_of_geniuses_module_actions.handleMemberRemoved(
            room: room,
            memberId: memberId,
          ),
      handleVoluntaryLeave: ({required room, required memberId}) =>
          clash_of_geniuses_module_actions.handleVoluntaryLeave(
            room: room,
            memberId: memberId,
          ),
      // **والخطّافان الغائبان: المتفرج ونقل الملكية.**
      // `ImportedGamesRegistry` تُنادي هذين بـ`?.` في الغرفة المشتركة، فغيابهما
      // لا يُظهر خطأً ولا يمنع بناءً — يُنتج فقط زرّاً لا يفعل شيئاً. و«حجر
      // ورقة مقص» و«جزيرة الظلام» يُسجّلانهما، وهذه اللعبة كانت الوحيدة التي
      // لا، فمن يُفعّل وضع المتفرج فيها يبقى لاعباً في المباراة.
      setMemberSpectator: ({
        required room,
        required memberId,
        required isSpectator,
      }) => clash_of_geniuses_module_actions.setMemberSpectator(
        room: room,
        memberId: memberId,
        isSpectator: isSpectator,
      ),
      transferOwnership: ({required room, required newOwnerId}) =>
          clash_of_geniuses_module_actions.transferOwnership(
            room: room,
            newOwnerId: newOwnerId,
          ),
      roomIcon: () => clash_of_geniuses_module_actions.roomIcon(),
      // خطّافات دورة حياة المباراة — تُقرأ منها الغرفة المشتركة، فلا تعرف أي
      // ملف في features/rooms اسم هذه اللعبة. وجودها إلزامي ويفحصه المستورد
      // قبل الكتابة؛ وغيابها لا يكسر البناء بل يُنتج غرفة تبدو سليمة ولا تعمل.
      connect: ({required room}) =>
          clash_of_geniuses_module_actions.ensureConnection(room: room),
      events: ({required room}) =>
          clash_of_geniuses_module_actions.events(room: room),
      announcementFor: ({required context, required event}) =>
          clash_of_geniuses_module_actions.announcementFor(
            context: context,
            event: event,
          ),
      isPlayingMatch: ({required room, required userId}) =>
          clash_of_geniuses_module_actions.isPlayingMatch(room: room, userId: userId),
      liveStatus: ({required room}) =>
          clash_of_geniuses_module_actions.liveStatus(room: room),
      dispose: ({required roomId}) =>
          clash_of_geniuses_module_actions.disposeForRoom(roomId: roomId),
      wrapControls: ({
        required context,
        required room,
        required currentUserId,
        required child,
      }) {
        // **لا غلاف هنا — والسبب مقصود.**
        //
        // كانت هذه الدالة تُغلّف عناصر تحكّم الغرفة كاملة بـ`CogGestureLayer`،
        // وهي `Listener` شفّاف (`HitTestBehavior.translucent`) يستمع لكل لمسة
        // على المساحة كلها ويُطلق إيماءة عند أي حركة تبلغ ١٨ بكسل. فكان تنقّل
        // اللاعب الكفيف بالسحب داخل قائمة الأعضاء أو قائمة البوتات أو التمرير
        // عمومًا يُطلق إيماءات اللعبة بلا قصد، فيسمع «الوقت المتبقي: …» أو
        // «نقاط البقاء: …» مقحمةً فوق نطق قارئ الشاشة — وهي أسوأ ما يعطّل
        // التنقّل. و«حجر ورقة مقص» لا تُغلّف شيئًا، و«كرة الهدف» و«٩٩» لهما
        // طبقتهما الخاصة مع ضبط صريح لتضارب الإيماءات.
        //
        // وطبقة الإيماءات انتقلت إلى داخل `GamePanel` نفسه، فتُغلّف بطاقة
        // اللعبة وحدها — حيث معنى الإيماءة — ويبقى بقية الغرفة لقارئ الشاشة.
        return child;
      },
    ),
    ImportedGameRegistration(
      id: 'domino',
      roomType: RoomTableType.domino,
      titles: <String, String>{
        'ar': 'الدومينو',
        'en': 'Dominoes',
        'fr': 'Dominos',
        'es': 'Dominó',
      },
      descriptions: <String, String>{
        'ar': 'دومينو صوتي قابل للوصول: ٧ قطع لكل لاعب في غرفة الاثنين و٩ في الوضع الثلاثي، هدف نقاط يختاره المالك حتى ١٠٠٠، قواعد توزيع اختيارية، وإيماءات بإصبعين لسماع الدور وقراءة الطاولة والسحب أو التمرير.',
        'en': 'Accessible audio dominoes: seven tiles each with two players and nine in three-player mode, an owner-chosen target score up to 1000, optional draw rules, and two-finger gestures to hear the turn, read the table, and draw or pass.',
        'fr': 'Dominos audio accessibles : sept pièces chacun à deux joueurs et neuf en mode à trois, un score cible choisi par le propriétaire jusqu’à 1000, règles de pioche optionnelles, et gestes à deux doigts pour entendre le tour, lire la table et piocher ou passer.',
        'es': 'Dominó de audio accesible: siete fichas por jugador con dos jugadores y nueve en el modo de tres, una puntuación objetivo elegida por el anfitrión hasta 1000, reglas de robo opcionales y gestos con dos dedos para oír el turno, leer la mesa y robar o pasar.',
      },
      minimumPlayers: 2,
      maximumPlayers: 3,
      supportsBots: true,
      supportsSpectators: true,
      supportsTeams: false,
      activePlayerIds: ({required room}) =>
          domino_module_actions.activePlayerIds(room: room),
      replacePlayer: ({required room, required outgoingPlayerId, required incomingPlayerId, required incomingPlayerName}) =>
          domino_module_actions.replacePlayer(
            room: room,
            outgoingPlayerId: outgoingPlayerId,
            incomingPlayerId: incomingPlayerId,
            incomingPlayerName: incomingPlayerName,
          ),
      panelBuilder: ({required room, required currentUserId}) =>
          domino_module.GamePanel(
            room: room,
            currentUserId: currentUserId,
          ),
      // معلومات الجولة خطّاف اختياري تملكه اللعبة؛ الدومينو وحده يقدّمه
      // حاليًا، وبقية الألعاب تتركه غائبًا فلا يظهر لها عنصر في القائمة.
      roundInfoEntry: ({required room, required currentUserId}) =>
          domino_round_info.roundInfoEntry(
            room: room,
            currentUserId: currentUserId,
          ),
      showHowToPlay: ({required context, required room, required currentUserId}) =>
          domino_module_actions.showGameHowToPlay(
            context: context,
            room: room,
            currentUserId: currentUserId,
          ),
      showStartGame: ({required context, required room, required currentUserId}) =>
          domino_module_actions.showGameStartGame(
            context: context,
            room: room,
            currentUserId: currentUserId,
          ),
      showAddBot: ({required context, required room, required currentUserId}) =>
          domino_module_actions.showGameAddBot(
            context: context,
            room: room,
            currentUserId: currentUserId,
          ),
      bannedBots: ({required room}) =>
          domino_module_actions.bannedBots(room: room),
      banBot: ({required room, required botId}) =>
          domino_module_actions.banBot(room: room, botId: botId),
      unbanBot: ({required room, required botId}) =>
          domino_module_actions.unbanBot(room: room, botId: botId),
      kickBot: ({required room, required botId}) =>
          domino_module_actions.kickBot(room: room, botId: botId),
      handleMemberRemoved: ({required room, required memberId}) =>
          domino_module_actions.handleMemberRemoved(room: room, memberId: memberId),
      handleVoluntaryLeave: ({required room, required memberId}) =>
          domino_module_actions.handleVoluntaryLeave(room: room, memberId: memberId),
      setMemberSpectator: ({required room, required memberId, required isSpectator}) =>
          domino_module_actions.setMemberSpectator(
            room: room,
            memberId: memberId,
            isSpectator: isSpectator,
          ),
      transferOwnership: ({required room, required newOwnerId}) =>
          domino_module_actions.transferOwnership(room: room, newOwnerId: newOwnerId),
      stopGame: ({required room}) =>
          domino_module_actions.stopGame(room: room),
      pauseGame: ({required room}) =>
          domino_module_actions.pauseGame(room: room),
      resumeGame: ({required room}) =>
          domino_module_actions.resumeGame(room: room),
      botParticipants: ({required room}) =>
          domino_module_actions.botParticipants(room: room),
      roomIcon: () => domino_module_actions.roomIcon(),
      wrapControls: ({required context, required room, required currentUserId, required child}) =>
          domino_module_actions.wrapControls(
            context: context,
            room: room,
            currentUserId: currentUserId,
            child: child,
          ),
      // خطّافات دورة حياة المباراة — تُقرأ منها الغرفة المشتركة، فلا تعرف أي
      // ملف في features/rooms اسم هذه اللعبة. وجودها إلزامي ويفحصه المستورد
      // قبل الكتابة؛ وغيابها لا يكسر البناء بل يُنتج غرفة تبدو سليمة ولا تعمل.
      connect: ({required room}) =>
          domino_module_actions.ensureConnection(room: room),
      events: ({required room}) =>
          domino_module_actions.events(room: room),
      announcementFor: ({required context, required event}) =>
          domino_module_actions.announcementFor(
            context: context,
            event: event,
          ),
      isPlayingMatch: ({required room, required userId}) =>
          domino_module_actions.isPlayingMatch(room: room, userId: userId),
      liveStatus: ({required room}) =>
          domino_module_actions.liveStatus(room: room),
      dispose: ({required roomId}) =>
          domino_module_actions.disposeForRoom(roomId: roomId),
    ),
// GAME_IMPORT:REGISTRATIONS
  ];

  static ImportedGameRegistration? byRoomType(RoomTableType roomType) {
    for (final registration in registrations) {
      if (registration.roomType == roomType) return registration;
    }
    return null;
  }

  static Widget? buildPanel({
    required Room room,
    required String currentUserId,
  }) {
    final registration = byRoomType(room.type);
    return registration?.panelBuilder(room: room, currentUserId: currentUserId);
  }

  static Widget wrapControls({
    required BuildContext context,
    required Room room,
    required String currentUserId,
    required Widget child,
  }) {
    final registration = byRoomType(room.type);
    if (registration?.wrapControls != null) {
      return registration!.wrapControls!(
        context: context,
        room: room,
        currentUserId: currentUserId,
        child: child,
      );
    }
    return child;
  }

  /// أيقونة نوع الطاولة في القوائم.
  ///
  /// تُسأل اللعبة المستوردة أولاً، فإن لم تُعلن أيقونة سقطنا إلى مطابقة
  /// الألعاب **المدمجة** (الدردشة · كرة الهدف · ٩٩) ثم إلى أيقونة عامة.
  ///
  /// **ولماذا هنا لا في الشاشات؟** لأنها كانت مكرّرة في شاشتين، وكلتاهما
  /// تذكر `rockPaperScissors` — لعبة مستوردة — صراحةً. فكانت إضافة لعبة جديدة
  /// تعني تعديل ملفين في الغرفة المشتركة، وأخذ أيقونة عامة لا سبيل لصاحبها
  /// إلى تغييرها. والآن تُعلن اللعبة أيقونتها في تسجيلها ولا تُمَس الشاشات.
  static IconData roomIconFor(RoomTableType type) {
    final declared = byRoomType(type)?.roomIcon?.call();
    if (declared != null) return declared;
    return switch (type) {
      RoomTableType.voiceTable => Icons.record_voice_over_outlined,
      RoomTableType.goalball => Icons.sports_handball_outlined,
      RoomTableType.ninetyNine => Icons.style_outlined,
      _ => Icons.extension_outlined,
    };
  }
}
