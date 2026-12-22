import 'room.dart';

enum GameAvailability { available, comingSoon }

enum GameRoomAction {
  members,
  howToPlay,
  startOrStop,
  addBot,
  inviteFriends,
  privacy,
  leave,
}

class GameDefinition {
  const GameDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.availability,
    this.roomType,
    this.minimumPlayers = 1,
    this.maximumPlayers = 8,
    this.ownerActions = const [GameRoomAction.members, GameRoomAction.leave],
    this.memberActions = const [GameRoomAction.members, GameRoomAction.leave],
    this.titleTranslations = const {},
    this.descriptionTranslations = const {},
  });

  final String id;
  final String title;
  final String description;
  final GameAvailability availability;
  final RoomTableType? roomType;
  final int minimumPlayers;
  final int maximumPlayers;
  final List<GameRoomAction> ownerActions;
  final List<GameRoomAction> memberActions;
  final Map<String, String> titleTranslations;
  final Map<String, String> descriptionTranslations;

  String titleFor(String languageCode) =>
      titleTranslations[languageCode] ?? titleTranslations['ar'] ?? title;

  String descriptionFor(String languageCode) =>
      descriptionTranslations[languageCode] ??
      descriptionTranslations['ar'] ??
      description;

  factory GameDefinition.fromData(Map<String, dynamic> data) {
    final rawId = data['id'];
    final id = rawId is String && rawId.trim().isNotEmpty ? rawId.trim() : 'unknown';
    final rawTitle = data['title'];
    final title = rawTitle is String && rawTitle.trim().isNotEmpty ? rawTitle.trim() : id;
    final rawDesc = data['description'];
    final desc = rawDesc is String ? rawDesc.trim() : '';
    final availRaw = data['availability'] as String?;
    final avail = GameAvailability.values.firstWhere(
      (e) => e.name == availRaw,
      orElse: () => GameAvailability.comingSoon,
    );
    final rt = roomTableTypeFromName(data['roomType'] as String?);
    return GameDefinition(
      id: id,
      title: title,
      description: desc,
      availability: avail,
      roomType: rt,
      minimumPlayers: (data['minimumPlayers'] as num?)?.toInt() ?? 1,
      maximumPlayers: (data['maximumPlayers'] as num?)?.toInt() ?? 8,
    );
  }

  Map<String, dynamic> toData() => {
        'id': id,
        'title': title,
        'description': description,
        'availability': availability.name,
        if (roomType != null) 'roomType': roomType!.name,
        'minimumPlayers': minimumPlayers,
        'maximumPlayers': maximumPlayers,
      };
}

/// نقطة الإضافة الواحدة لأي لعبة مستقبلية: تعريفها هنا، ثم وحدة لعبها فقط.
/// تبقى الغرف والخصوصية والدعوات والإتاحة في البنية المشتركة.
/// لا يستورد هذا الملف أي سجل ألعاب خارجي؛ يبقى const وقابلاً للاختبار بدون Firestore.
abstract final class GameRegistry {
  static GameDefinition? byId(String id) {
    if (id.trim().isEmpty) return null;
    for (final game in gameCatalog) {
      if (game.id == id) return game;
    }
    return null;
  }

  static GameDefinition? byRoomType(RoomTableType type) {
    for (final game in gameCatalog) {
      if (game.roomType == type) return game;
    }
    return null;
  }

  static String roomQueryValue(GameDefinition game) => game.roomType?.name ?? '';
}

const gameCatalog = <GameDefinition>[
  GameDefinition(
    id: 'voice-table',
    title: 'غرفة الدردشة',
    description: 'غرف صوتية واجتماعية. متاحة في هذا الإصدار.',
    availability: GameAvailability.available,
    roomType: RoomTableType.voiceTable,
    titleTranslations: {
      'ar': 'غرفة الدردشة',
      'en': 'Chat Room',
      'fr': 'Salon de discussion',
      'es': 'Sala de chat',
    },
    descriptionTranslations: {
      'ar': 'غرف صوتية واجتماعية. متاحة في هذا الإصدار.',
      'en': 'Voice and social rooms. Available in this version.',
      'fr': 'Salons vocaux et sociaux. Disponible dans cette version.',
      'es': 'Salas de voz y sociales. Disponible en esta versión.',
    },
    ownerActions: [
      GameRoomAction.members,
      GameRoomAction.privacy,
      GameRoomAction.inviteFriends,
      GameRoomAction.leave,
    ],
    memberActions: [GameRoomAction.members, GameRoomAction.leave],
  ),
  // **بطاقة «الدومينو — قريباً» أُزيلت من هنا.**
  //
  // كانت عنصراً احتياطياً في الفهرس (`comingSoon` بلا `roomType`) لأن اللعبة
  // لم تكن موجودة. وهي الآن حزمة مستوردة فعلية مسجّلة في
  // `imported_games_registry.dart`، فإبقاء العنصر يعني بطاقتين للعبة واحدة:
  // واحدة تعمل وأخرى تقول «قريباً» ولا تفتح شيئاً — وأسوأهما أن المراجع
  // يظنّ اللعبة غير متاحة. والعنصر الحقيقي يُضاف بعد الاستيراد بنوع الغرفة
  // الخاص به، كما في جزيرة الظلام.
  //
  // **ولا يُكتب معرّف اللعبة في هذا الشرح:** مولّد الاستيراد يفحص هذه الملفات
  // بحثاً نصّياً عن المعرّف ليرفض التكرار، والشرح يُحسب تطابقاً — فذكرُه هنا
  // يمنع الاستيراد برسالة «id مستخدم بالفعل» وهو غير مستخدم.
  GameDefinition(
    id: 'goalball',
    title: 'كرة الهدف',
    description: 'تجربة صوتية مبنية على الاتجاهات والاستجابة.',
    availability: GameAvailability.available,
    roomType: RoomTableType.goalball,
    minimumPlayers: 2,
    maximumPlayers: 2,
    titleTranslations: {
      'ar': 'كرة الهدف',
      'en': 'Goalball',
      'fr': 'Goalball',
      'es': 'Goalball',
    },
    descriptionTranslations: {
      'ar': 'تجربة صوتية مبنية على الاتجاهات والاستجابة.',
      'en': 'An audio experience built on directions and quick response.',
      'fr': 'Une expérience audio basée sur les directions et la réactivité.',
      'es': 'Una experiencia de audio basada en direcciones y respuesta rápida.',
    },
    ownerActions: [
      GameRoomAction.members,
      GameRoomAction.startOrStop,
      GameRoomAction.howToPlay,
      GameRoomAction.addBot,
      GameRoomAction.privacy,
      GameRoomAction.inviteFriends,
      GameRoomAction.leave,
    ],
    memberActions: [
      GameRoomAction.members,
      GameRoomAction.howToPlay,
      GameRoomAction.leave,
    ],
  ),
  GameDefinition(
    id: 'chess',
    title: 'الشطرنج',
    description: 'واجهة شطرنج صوتية بأوامر واضحة وقابلة للوصول.',
    availability: GameAvailability.comingSoon,
    titleTranslations: {
      'ar': 'الشطرنج',
      'en': 'Chess',
      'fr': 'Échecs',
      'es': 'Ajedrez',
    },
    descriptionTranslations: {
      'ar': 'واجهة شطرنج صوتية بأوامر واضحة وقابلة للوصول.',
      'en': 'An accessible voice chess interface with clear commands.',
      'fr': 'Une interface d’échecs audio accessible avec des commandes claires.',
      'es': 'Una interfaz de ajedrez por voz accesible con comandos claros.',
    },
  ),
  GameDefinition(
    id: 'ninety-nine',
    title: '99',
    description: 'لعبة ورق صوتية اجتماعية.',
    availability: GameAvailability.available,
    roomType: RoomTableType.ninetyNine,
    minimumPlayers: 2,
    maximumPlayers: 8,
    titleTranslations: {
      'ar': '99',
      'en': '99',
      'fr': '99',
      'es': '99',
    },
    descriptionTranslations: {
      'ar': 'لعبة ورق صوتية اجتماعية.',
      'en': 'A social audio card game.',
      'fr': 'Un jeu de cartes audio social.',
      'es': 'Un juego de cartas de audio social.',
    },
    ownerActions: [
      GameRoomAction.members,
      GameRoomAction.startOrStop,
      GameRoomAction.howToPlay,
      GameRoomAction.addBot,
      GameRoomAction.privacy,
      GameRoomAction.inviteFriends,
      GameRoomAction.leave,
    ],
    memberActions: [
      GameRoomAction.members,
      GameRoomAction.howToPlay,
      GameRoomAction.leave,
    ],
  ),
  GameDefinition(
    id: 'rock-paper-scissors',
    title: 'حجر ورقة مقص',
    description: 'لعبة حجر ورقة مقص للمكفوفين بمؤثرات صوتية ومنافسة 1 ضد 1 مع البوتات.',
    availability: GameAvailability.available,
    roomType: RoomTableType.rockPaperScissors,
    minimumPlayers: 2,
    maximumPlayers: 2,
    titleTranslations: {
      'ar': 'حجر ورقة مقص',
      'en': 'Rock Paper Scissors',
      'fr': 'Pierre Papier Ciseaux',
      'es': 'Piedra Papel Tijera',
    },
    descriptionTranslations: {
      'ar': 'لعبة حجر ورقة مقص للمكفوفين بمؤثرات صوتية ومنافسة 1 ضد 1 مع البوتات.',
      'en': 'Accessible Rock Paper Scissors with immersive audio and 1v1 challenges.',
      'fr': 'Pierre-Papier-Ciseaux accessible avec audio immersif et défis 1v1.',
      'es': 'Piedra, Papel o Tijera accesible con audio inmersivo y desafíos 1v1.',
    },
    ownerActions: [
      GameRoomAction.members,
      GameRoomAction.startOrStop,
      GameRoomAction.howToPlay,
      GameRoomAction.addBot,
      GameRoomAction.privacy,
      GameRoomAction.inviteFriends,
      GameRoomAction.leave,
    ],
    memberActions: [
      GameRoomAction.members,
      GameRoomAction.howToPlay,
      GameRoomAction.leave,
    ],
  ),
  GameDefinition(
    id: 'dark-island',
    title: 'جزيرة الظلام',
    description: 'مطاردة صوتية من خمس مراحل بين حارسة الظلام والهاربين.',
    availability: GameAvailability.available,
    roomType: RoomTableType.darkIsland,
    minimumPlayers: 1,
    maximumPlayers: 4,
    titleTranslations: <String, String>{
        'ar': 'جزيرة الظلام',
        'en': 'Dark Island',
        'fr': 'Île des ténèbres',
        'es': 'Isla Oscura',
      },
    descriptionTranslations: <String, String>{
        'ar': 'مطاردة صوتية من خمس مراحل بين حارسة الظلام والهاربين.',
        'en': 'A five-stage audio chase between the Dark Guardian and the runners.',
        'fr': 'Une poursuite audio en cinq étapes entre la Gardienne des ténèbres et les fugitifs.',
        'es': 'Una persecución sonora de cinco fases entre la Guardiana Oscura y los fugitivos.',
      },
    ownerActions: [
      GameRoomAction.members,
      GameRoomAction.startOrStop,
      GameRoomAction.howToPlay,
      GameRoomAction.addBot,
      GameRoomAction.privacy,
      GameRoomAction.inviteFriends,
      GameRoomAction.leave,
    ],
    memberActions: [
      GameRoomAction.members,
      GameRoomAction.howToPlay,
      GameRoomAction.leave,
    ],
  ),
  GameDefinition(
    id: 'clash-of-geniuses',
    title: 'صراع العباقرة',
    description: 'لعبة أسئلة صوتية تنافسية لـ 2 إلى 4 لاعبين (فردي أو فرق 2 ضد 2) مع دعم البوتات وأرواح متدرجة وجولات حسم.',
    availability: GameAvailability.available,
    roomType: RoomTableType.clashOfGeniuses,
    minimumPlayers: 2,
    maximumPlayers: 4,
    titleTranslations: <String, String>{
        'ar': 'صراع العباقرة',
        'en': 'Clash of Geniuses',
        'fr': 'Choc des Génies',
        'es': 'Duelo de Genios',
      },
    descriptionTranslations: <String, String>{
        'ar': 'لعبة أسئلة صوتية تنافسية لـ 2 إلى 4 لاعبين (فردي أو فرق 2 ضد 2) مع دعم البوتات وأرواح متدرجة وجولات حسم.',
        'en': 'A competitive trivia audio game for 2 to 4 players (solo or 2v2 teams) with bots, scaled lives, and decider rounds.',
        'fr': 'Un jeu-questionnaire audio compétitif pour 2 à 4 joueurs (solo ou équipes 2v2) avec bots, vies évolutives et manches décisives.',
        'es': 'Un juego de preguntas y respuestas de audio competitivo para 2 a 4 jugadores (individual o equipos 2v2) con bots, vidas escaladas y rondas decisivas.',
      },
    ownerActions: [
      GameRoomAction.members,
      GameRoomAction.startOrStop,
      GameRoomAction.howToPlay,
      GameRoomAction.addBot,
      GameRoomAction.privacy,
      GameRoomAction.inviteFriends,
      GameRoomAction.leave,
    ],
    memberActions: [
      GameRoomAction.members,
      GameRoomAction.howToPlay,
      GameRoomAction.leave,
    ],
  ),
  GameDefinition(
    id: 'domino',
    title: 'الدومينو',
    description: 'دومينو صوتي قابل للوصول: ٧ قطع لكل لاعب في غرفة الاثنين و٩ في الوضع الثلاثي، هدف نقاط يختاره المالك حتى ١٠٠٠، قواعد توزيع اختيارية، وإيماءات بإصبعين لسماع الدور وقراءة الطاولة والسحب أو التمرير.',
    availability: GameAvailability.available,
    roomType: RoomTableType.domino,
    minimumPlayers: 2,
    maximumPlayers: 3,
    titleTranslations: <String, String>{
        'ar': 'الدومينو',
        'en': 'Dominoes',
        'fr': 'Dominos',
        'es': 'Dominó',
      },
    descriptionTranslations: <String, String>{
        'ar': 'دومينو صوتي قابل للوصول: ٧ قطع لكل لاعب في غرفة الاثنين و٩ في الوضع الثلاثي، هدف نقاط يختاره المالك حتى ١٠٠٠، قواعد توزيع اختيارية، وإيماءات بإصبعين لسماع الدور وقراءة الطاولة والسحب أو التمرير.',
        'en': 'Accessible audio dominoes: seven tiles each with two players and nine in three-player mode, an owner-chosen target score up to 1000, optional draw rules, and two-finger gestures to hear the turn, read the table, and draw or pass.',
        'fr': 'Dominos audio accessibles : sept pièces chacun à deux joueurs et neuf en mode à trois, un score cible choisi par le propriétaire jusqu’à 1000, règles de pioche optionnelles, et gestes à deux doigts pour entendre le tour, lire la table et piocher ou passer.',
        'es': 'Dominó de audio accesible: siete fichas por jugador con dos jugadores y nueve en el modo de tres, una puntuación objetivo elegida por el anfitrión hasta 1000, reglas de robo opcionales y gestos con dos dedos para oír el turno, leer la mesa y robar o pasar.',
      },
    ownerActions: [
      GameRoomAction.members,
      GameRoomAction.startOrStop,
      GameRoomAction.howToPlay,
      GameRoomAction.addBot,
      GameRoomAction.privacy,
      GameRoomAction.inviteFriends,
      GameRoomAction.leave,
    ],
    memberActions: [
      GameRoomAction.members,
      GameRoomAction.howToPlay,
      GameRoomAction.leave,
    ],
  ),
  // GAME_IMPORT:CATALOG
  GameDefinition(
    id: 'ludo',
    title: 'لودو',
    description: 'لعبة نرد اجتماعية بصياغة صوتية.',
    availability: GameAvailability.comingSoon,
    titleTranslations: {
      'ar': 'لودو',
      'en': 'Ludo',
      'fr': 'Petits Chevaux',
      'es': 'Ludo',
    },
    descriptionTranslations: {
      'ar': 'لعبة نرد اجتماعية بصياغة صوتية.',
      'en': 'A social dice game with audio feedback.',
      'fr': 'Un jeu de dés social avec retour audio.',
      'es': 'Un juego de dados social con respuesta de audio.',
    },
  ),
];
