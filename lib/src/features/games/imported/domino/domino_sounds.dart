/// أصوات الدومينو المعتمدة من صاحب المشروع (2026-12-22): صوت واحد لكل حدث،
/// بلا بدائل. المصادر والتراخيص في
/// `docs/imported_games/domino/domino-sounds-licenses.md`.
///
/// **والمنطق النقي هنا لا في اللوحة وحدها:** قواعد الجمهور والتوقيت قرارات
/// منتج دقيقة (من يسمع الفوز؟ من يسمع الخسارة؟ المتفرج؟) فتُحسم بدالة
/// قابلة للاختبار، لا بشرط مدفون داخل معالج حدث.
library;

/// بداية كل جولة: خلط القطع على الطاولة.
const String dominoRoundShuffleSound =
    'assets/games/domino/sounds/domino_round_shuffle.wav';

/// وضع قطعة على الطاولة — لوضعك ووضع غيرك، والمتفرج يسمعه.
const String dominoPlaceSound = 'assets/games/domino/sounds/domino_place.wav';

/// السحب من الكومة/البحث فيها — لسحبك وسحب غيرك، والمتفرج يسمعه.
const String dominoDrawSound = 'assets/games/domino/sounds/domino_draw.wav';

/// لا قطعة مناسبة عند دورك: طرقتان، مرة واحدة لكل نقلة، بعد طرقة الدور.
const String dominoNoPlayableSound =
    'assets/games/domino/sounds/domino_no_playable.wav';

/// الدور دورك: طرقة واحدة تُسمع لك فقط.
const String dominoTurnSound = 'assets/games/domino/sounds/domino_turn.wav';

/// فائز الجولة: يسمعه الفائز وحده عند انتهاء الجولة.
const String dominoRoundWinSound =
    'assets/games/domino/sounds/domino_round_win.wav';

/// خاسر الجولة: يسمعه الخاسر في اللحظة نفسها التي يسمع فيها الفائز صوته.
const String dominoRoundLoseSound =
    'assets/games/domino/sounds/domino_round_lose.wav';

/// انسداد الجولة وإقفالها: كنس القطع، قبل صوت الفوز/الخسارة.
const String dominoRoundBlockedSound =
    'assets/games/domino/sounds/domino_round_blocked.wav';

/// كل أصول أصوات الدومينو — لحارس وجودها في الحزمة.
const List<String> dominoSoundAssets = <String>[
  dominoRoundShuffleSound,
  dominoPlaceSound,
  dominoDrawSound,
  dominoNoPlayableSound,
  dominoTurnSound,
  dominoRoundWinSound,
  dominoRoundLoseSound,
  dominoRoundBlockedSound,
];

/// مدة صوت كنس الانسداد، ليُسمع كاملًا قبل صوت الفوز/الخسارة.
const Duration dominoBlockedSoundDuration = Duration(milliseconds: 2450);

/// مدة طرقة الدور، لتأتي الطرقتان بعدها لا فوقها.
const Duration dominoTurnKnockDuration = Duration(milliseconds: 650);

/// صوت نتيجة الجولة لهذا المستخدم، أو `null` إن لم يكن له صوت.
///
/// **قاعدة صاحب المشروع حرفيًا:** الفائز وحده يسمع صوت الفوز، والخاسر
/// المشارك يسمع صوت الخسارة في اللحظة نفسها (بث `round_finished` واحد
/// يصل الجميع متزامنًا)، والمتفرجون لا يسمعون فوزًا ولا خسارة — لكنهم
/// يسمعون أصوات الدومينو الأخرى كلها. ولا صوت عند تعادل/بلا فائز.
String? dominoRoundResultSound({
  required Object? winnerId,
  required String currentUserId,
  required bool isParticipant,
}) {
  if (!isParticipant) return null;
  if (winnerId is! String || winnerId.isEmpty) return null;
  return winnerId == currentUserId ? dominoRoundWinSound : dominoRoundLoseSound;
}

/// مدة صوت نتيجة الجولة، لتأخير صوت نهاية المباراة المعتمد حتى ينتهي.
Duration dominoRoundResultDuration(String? asset) => switch (asset) {
  dominoRoundWinSound => const Duration(milliseconds: 2150),
  dominoRoundLoseSound => const Duration(milliseconds: 3020),
  _ => Duration.zero,
};
