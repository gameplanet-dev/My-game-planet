/// معجم **نصوص مباراة حجر ورقة مقص** الحيّة — باللغات الأربع.
///
/// **ولماذا ملف منفصل عن `english.dart`:** هذه النصوص تُبنى في لحظة الحدث
/// (`_status` و`_announcementText`) لا في `build`، وقارئها **لاعب أعمى** يسمعها
/// صوتاً بلا سياق بصري. فمراجعتها تحتاج أن ترى العربية والثلاث متجاورة، لا أن
/// تبحث عنها في معجم عام بلغ ١٢٦٠ مفتاحاً.
///
/// ## القاعدة التي بُني عليها هذا المعجم
///
/// **كل نصّ يقرؤه المستخدم يمرّ بـ`AppStrings.text`** — والقالب يحمل وسوم
/// `{...}` تُستبدل بعد الحلّ. وهذا **يعمل في العربية أيضاً**: `text()` يطبّق
/// `replaceAllMapped` على `value` بعد حسمه، وعند العربية `value` = القالب نفسه
/// لأن `_catalog` لا يحمل مفتاح `'ar'`. (مُثبَت بالتجربة في
/// `tool/rps_strings_check.dart`.)
///
/// **ولماذا الوسوم لا الربط النصّي `'$a $b'`:** الربط يثبّت **ترتيب** الكلمات
/// كما في العربية. والفرنسية والإسبانية تُقدّم وتؤخّر («Manche {round} : …»)،
/// فترتيب مكتوب في Dart لا يمكن للمعجم أن يصلحه. الوسم يعطي المعجم حرية الترتيب.
///
/// **وحدّ هذا المعجم:** يغطي **نصوص المباراة الحيّة** وحدها. نصوص ما قبل البدء
/// (`بدء المباراة`، `كيفية اللعب`، `اختر عدد نقاط الفوز`) موجودة في
/// `englishRockPaperScissors` داخل المعجم العام، ولا تُكرَّر هنا.
library;

/// المفاتيح العربية (المصدر) — للمراجعة والفحص.
const rpsMatchArKeys = {
  // ── دورة حياة المباراة ──
  'في انتظار بدء المباراة...',
  'بدأت مباراة الفرق 2 ضد 2!',
  'بدأت المباراة! اختر حركتك خلال 10 ثوانٍ',
  'بدأت مباراة الفرق 2 ضد 2، الهدف {score} نقاط',
  'بدأت المباراة، الهدف {score} نقاط',
  'تم إيقاف اللعبة مؤقتاً',
  'تم إيقاف اللعبة مؤقتاً من قبل المالك',
  'تم استئناف اللعبة! اختر حركتك',
  'تم استئناف اللعبة',
  'مبروك! فزت بالمباراة!',
  'انتهت المباراة! حظ أوفر في المرة القادمة',
  'مبروك، أنت فائز بالمباراة!',
  'انتهت المباراة بفوز المنافس',
  'جولة ذهبية! أول فريق يحرز نقطة يفوز',
  'جولة ذهبية! أول فريق يحرز نقطة يفوز بالمباراة فوراً',
  'جولة ذهبية متعادلة — تُعاد الجولة',
  'جولة ذهبية متعادلة، تُعاد جولة ذهبية أخرى',
  'انتهى وقت الجميع — الجولة تُعاد',
  'انتهى وقت الجميع، الجولة تُعاد',
  'لاعب بديل',
  'تم استبدال لاعب، انضم {name}',
  'انقطع اتصال {name}. ننتظر عودته {seconds} ثانية.',
  'عاد {name} إلى المباراة. تستأنف الجولة.',
  'انتهت المباراة لأن {name} لم يعد.',
  'أُوقفت المباراة لأن {name} غادر الغرفة.',
  'أُوقفت المباراة لأن {name} أصبح متفرجاً.',
  'أُوقفت المباراة لأن البوت أُزيل.',
  'أُوقفت المباراة لأن أحداً لم يلعب ثلاث جولات متتالية.',
  'أوقف المالك المباراة.',
  'ننتظر عودة لاعب منقطع، لا يمكنك الاختيار الآن.',
  'قائمة اللاعبين غير صالحة.',
  'لا يمكن نقل الملكية إلى هذا العضو.',
  'هذا اللاعب ليس في الغرفة.',
  // ── نتيجة الجولة ──
  'تعادل في الجولة! إعادة الجولة فوراً...',
  'تعادل! لا نقاط لأي طرف، إعادة الجولة',
  'أحسنت! فزت بهذه الجولة (+1 نقطة)',
  'فزت بالجولة! نتيجتك الآن {score} من {target}',
  'فاز المنافس بهذه الجولة (+1 نقطة)',
  'خسرت الجولة! نتيجة المنافس {score} من {target}',
  // ── الحالة في شريط الإعلان ──
  'البوت',
  'البوت ({name}) في الغرفة! اضغط بدء اللعبة',
  'اللاعب ({name}) جاهز! اضغط بدء اللعبة',
  'في انتظار انضمام لاعب آخر أو إضافة بوت...',
  'اللعبة متوقفة مؤقتاً',
  'انتهت المباراة بفوزك!',
  '(المنافس اختار)',
  'الجولة {round}: اخترت ({choice}). في انتظار المنافس... (متبقي {seconds} ث)',
  'الجولة {round}: اختر حركتك! (متبقي {seconds} ث)',
  'انتهت المباراة: {score}',
  'اللعبة متوقفة مؤقتاً — {score}',
  'اخترت {choice}',
  'اختر حركتك',
  'الجولة {round}: {mine} ضد {theirs}. النتيجة {score} (متبقي {seconds} ث)',
  'النتيجة: {score}',
  // ── الإعلانات الصوتية للمكفوفين ──
  'الجولة {round}، الجولات المتبقية {remaining}.',
  '{score}. الجولة {round}، الجولات المتبقية {remaining}.',
  '{me} {myScore}، {opponent} {opScore}. الجولة {round}، الجولات المتبقية {remaining}.',
  '{base} {score}. {streakLabel} {streak}، {syncLabel} {sync}.',
  'الجولة {round}: متبقي {seconds} ثوانٍ. لقد اخترت {choice}, في انتظار المنافس.',
  'الجولة {round}: متبقي {seconds} ثوانٍ. لم تختر بعد، المس حجر أو ورقة أو مقص.',
  'لم تكتمل أي جولة سابقة بعد.',
  'الجولة السابقة: {details}.',
  '{first} {firstChoice}، {second} {secondChoice}',
  'الجولة السابقة: لعبت {mine} ولعب المنافس {theirs}، وانتهت بالتعادل.',
  'الجولة السابقة: لعبت {mine} ولعب المنافس {theirs}، وفزت بالجولة!',
  'الجولة السابقة: لعبت {mine} ولعب المنافس {theirs}، وفاز المنافس بالجولة.',
  // ── اسم احتياطي يُعرض في قائمة المحظورين ──
  'بوت محظور',
};

const englishRpsMatch = {
  'في انتظار بدء المباراة...': 'Waiting for the match to start...',
  'بدأت مباراة الفرق 2 ضد 2!': 'The 2v2 team match has started!',
  'بدأت المباراة! اختر حركتك خلال 10 ثوانٍ':
      'The match has started! Choose your move within 10 seconds',
  'بدأت مباراة الفرق 2 ضد 2، الهدف {score} نقاط':
      'The 2v2 team match has started, target {score} points',
  'بدأت المباراة، الهدف {score} نقاط':
      'The match has started, target {score} points',
  'تم إيقاف اللعبة مؤقتاً': 'The game is paused',
  'تم إيقاف اللعبة مؤقتاً من قبل المالك': 'The owner paused the game',
  'تم استئناف اللعبة! اختر حركتك': 'The game has resumed! Choose your move',
  'تم استئناف اللعبة': 'The game has resumed',
  'مبروك! فزت بالمباراة!': 'Congratulations! You won the match!',
  'انتهت المباراة! حظ أوفر في المرة القادمة':
      'The match is over! Better luck next time',
  'مبروك، أنت فائز بالمباراة!':
      'Congratulations, you are the winner of the match!',
  'انتهت المباراة بفوز المنافس':
      'The match ended with the opponent winning',
  'جولة ذهبية! أول فريق يحرز نقطة يفوز':
      'Golden round! The first team to score wins',
  'جولة ذهبية! أول فريق يحرز نقطة يفوز بالمباراة فوراً':
      'Golden round! The first team to score wins the match immediately',
  'جولة ذهبية متعادلة — تُعاد الجولة':
      'Golden round drawn — the round is replayed',
  'جولة ذهبية متعادلة، تُعاد جولة ذهبية أخرى':
      'Golden round drawn, another golden round is played',
  'انتهى وقت الجميع — الجولة تُعاد':
      'Everyone\'s time ran out — the round is replayed',
  'انتهى وقت الجميع، الجولة تُعاد':
      'Everyone\'s time ran out, the round is replayed',
  'لاعب بديل': 'Substitute player',
  'تم استبدال لاعب، انضم {name}': 'A player was replaced, {name} joined',
  'تعادل في الجولة! إعادة الجولة فوراً...':
      'Round drawn! Replaying the round now...',
  'تعادل! لا نقاط لأي طرف، إعادة الجولة':
      'A draw! No points for either side, replaying the round',
  'أحسنت! فزت بهذه الجولة (+1 نقطة)':
      'Well done! You won this round (+1 point)',
  'فزت بالجولة! نتيجتك الآن {score} من {target}':
      'You won the round! Your score is now {score} of {target}',
  'فاز المنافس بهذه الجولة (+1 نقطة)':
      'The opponent won this round (+1 point)',
  'خسرت الجولة! نتيجة المنافس {score} من {target}':
      'You lost the round! The opponent\'s score is {score} of {target}',
  'البوت': 'Bot',
  'البوت ({name}) في الغرفة! اضغط بدء اللعبة':
      'The bot ({name}) is in the room! Press Start Game',
  'اللاعب ({name}) جاهز! اضغط بدء اللعبة':
      'The player ({name}) is ready! Press Start Game',
  'في انتظار انضمام لاعب آخر أو إضافة بوت...':
      'Waiting for another player to join or for a bot to be added...',
  'اللعبة متوقفة مؤقتاً': 'The game is paused',
  'انتهت المباراة بفوزك!': 'The match ended with your victory!',
  '(المنافس اختار)': '(opponent has chosen)',
  'الجولة {round}: اخترت ({choice}). في انتظار المنافس... (متبقي {seconds} ث)':
      'Round {round}: you chose ({choice}). Waiting for the opponent... ({seconds}s left)',
  'الجولة {round}: اختر حركتك! (متبقي {seconds} ث)':
      'Round {round}: choose your move! ({seconds}s left)',
  'انتهت المباراة: {score}': 'The match is over: {score}',
  'اللعبة متوقفة مؤقتاً — {score}': 'The game is paused — {score}',
  'اخترت {choice}': 'You chose {choice}',
  'اختر حركتك': 'Choose your move',
  'الجولة {round}: {mine} ضد {theirs}. النتيجة {score} (متبقي {seconds} ث)':
      'Round {round}: {mine} vs {theirs}. Score {score} ({seconds}s left)',
  'النتيجة: {score}': 'Score: {score}',
  'الجولة {round}، الجولات المتبقية {remaining}.':
      'Round {round}, remaining rounds {remaining}.',
  '{score}. الجولة {round}، الجولات المتبقية {remaining}.':
      '{score}. Round {round}, remaining rounds {remaining}.',
  '{me} {myScore}، {opponent} {opScore}. الجولة {round}، الجولات المتبقية {remaining}.':
      '{me} {myScore}, {opponent} {opScore}. Round {round}, remaining rounds {remaining}.',
  '{base} {score}. {streakLabel} {streak}، {syncLabel} {sync}.':
      '{base} {score}. {streakLabel} {streak}, {syncLabel} {sync}.',
  'الجولة {round}: متبقي {seconds} ثوانٍ. لقد اخترت {choice}, في انتظار المنافس.':
      'Round {round}: {seconds} seconds left. You chose {choice}, waiting for the opponent.',
  'الجولة {round}: متبقي {seconds} ثوانٍ. لم تختر بعد، المس حجر أو ورقة أو مقص.':
      'Round {round}: {seconds} seconds left. You have not chosen yet, tap Rock, Paper or Scissors.',
  'لم تكتمل أي جولة سابقة بعد.':
      'No previous round has been completed yet.',
  'الجولة السابقة: {details}.': 'Previous round: {details}.',
  '{first} {firstChoice}، {second} {secondChoice}':
      '{first} {firstChoice}, {second} {secondChoice}',
  'الجولة السابقة: لعبت {mine} ولعب المنافس {theirs}، وانتهت بالتعادل.':
      'Previous round: you played {mine} and the opponent played {theirs}, and it ended in a draw.',
  'الجولة السابقة: لعبت {mine} ولعب المنافس {theirs}، وفزت بالجولة!':
      'Previous round: you played {mine} and the opponent played {theirs}, and you won the round!',
  'الجولة السابقة: لعبت {mine} ولعب المنافس {theirs}، وفاز المنافس بالجولة.':
      'Previous round: you played {mine} and the opponent played {theirs}, and the opponent won the round.',
  'بوت محظور': 'Banned bot',
  'انقطع اتصال {name}. ننتظر عودته {seconds} ثانية.':
      'Connection lost for {name}. Waiting {seconds} seconds for them to return.',
  'عاد {name} إلى المباراة. تستأنف الجولة.':
      '{name} is back in the match. The round resumes.',
  'انتهت المباراة لأن {name} لم يعد.':
      'The match ended because {name} did not return.',
  'أُوقفت المباراة لأن {name} غادر الغرفة.':
      'The match was stopped because {name} left the room.',
  'أُوقفت المباراة لأن {name} أصبح متفرجاً.':
      'The match was stopped because {name} became a spectator.',
  'أُوقفت المباراة لأن البوت أُزيل.':
      'The match was stopped because the bot was removed.',
  'أُوقفت المباراة لأن أحداً لم يلعب ثلاث جولات متتالية.':
      'The match was stopped because nobody played for three rounds in a row.',
  'أوقف المالك المباراة.':
      'The owner stopped the match.',
  'ننتظر عودة لاعب منقطع، لا يمكنك الاختيار الآن.':
      'Waiting for a disconnected player to return. You cannot choose now.',
  'قائمة اللاعبين غير صالحة.':
      'The player list is not valid.',
  'لا يمكن نقل الملكية إلى هذا العضو.':
      'Ownership cannot be transferred to this member.',
  'هذا اللاعب ليس في الغرفة.':
      'This player is not in the room.',
};

const frenchRpsMatch = {
  'في انتظار بدء المباراة...': 'En attente du début du match...',
  'بدأت مباراة الفرق 2 ضد 2!':
      'Le match par équipes 2 contre 2 a commencé !',
  'بدأت المباراة! اختر حركتك خلال 10 ثوانٍ':
      'Le match a commencé ! Choisissez votre coup en 10 secondes',
  'بدأت مباراة الفرق 2 ضد 2، الهدف {score} نقاط':
      'Le match par équipes 2 contre 2 a commencé, objectif {score} points',
  'بدأت المباراة، الهدف {score} نقاط':
      'Le match a commencé, objectif {score} points',
  'تم إيقاف اللعبة مؤقتاً': 'Le jeu est en pause',
  'تم إيقاف اللعبة مؤقتاً من قبل المالك':
      'Le propriétaire a mis le jeu en pause',
  'تم استئناف اللعبة! اختر حركتك':
      'Le jeu a repris ! Choisissez votre coup',
  'تم استئناف اللعبة': 'Le jeu a repris',
  'مبروك! فزت بالمباراة!': 'Félicitations ! Vous avez gagné le match !',
  'انتهت المباراة! حظ أوفر في المرة القادمة':
      'Le match est terminé ! Plus de chance la prochaine fois',
  'مبروك، أنت فائز بالمباراة!':
      'Félicitations, vous remportez le match !',
  'انتهت المباراة بفوز المنافس':
      'Le match s\'est terminé par la victoire de l\'adversaire',
  'جولة ذهبية! أول فريق يحرز نقطة يفوز':
      'Manche en or ! La première équipe à marquer gagne',
  'جولة ذهبية! أول فريق يحرز نقطة يفوز بالمباراة فوراً':
      'Manche en or ! La première équipe à marquer remporte immédiatement le match',
  'جولة ذهبية متعادلة — تُعاد الجولة':
      'Manche en or nulle — la manche est rejouée',
  'جولة ذهبية متعادلة، تُعاد جولة ذهبية أخرى':
      'Manche en or nulle, une nouvelle manche en or est jouée',
  'انتهى وقت الجميع — الجولة تُعاد':
      'Le temps de tout le monde est écoulé — la manche est rejouée',
  'انتهى وقت الجميع، الجولة تُعاد':
      'Le temps de tout le monde est écoulé, la manche est rejouée',
  'لاعب بديل': 'Joueur remplaçant',
  'تم استبدال لاعب، انضم {name}':
      'Un joueur a été remplacé, {name} a rejoint la partie',
  'تعادل في الجولة! إعادة الجولة فوراً...':
      'Manche nulle ! La manche est rejouée immédiatement...',
  'تعادل! لا نقاط لأي طرف، إعادة الجولة':
      'Égalité ! Aucun point pour personne, la manche est rejouée',
  'أحسنت! فزت بهذه الجولة (+1 نقطة)':
      'Bravo ! Vous avez gagné cette manche (+1 point)',
  'فزت بالجولة! نتيجتك الآن {score} من {target}':
      'Vous avez gagné la manche ! Votre score est maintenant de {score} sur {target}',
  'فاز المنافس بهذه الجولة (+1 نقطة)':
      'L\'adversaire a gagné cette manche (+1 point)',
  'خسرت الجولة! نتيجة المنافس {score} من {target}':
      'Vous avez perdu la manche ! Le score de l\'adversaire est de {score} sur {target}',
  'البوت': 'Bot',
  'البوت ({name}) في الغرفة! اضغط بدء اللعبة':
      'Le bot ({name}) est dans la salle ! Appuyez sur Démarrer la partie',
  'اللاعب ({name}) جاهز! اضغط بدء اللعبة':
      'Le joueur ({name}) est prêt ! Appuyez sur Démarrer la partie',
  'في انتظار انضمام لاعب آخر أو إضافة بوت...':
      'En attente d\'un autre joueur ou de l\'ajout d\'un bot...',
  'اللعبة متوقفة مؤقتاً': 'Le jeu est en pause',
  'انتهت المباراة بفوزك!':
      'Le match s\'est terminé par votre victoire !',
  '(المنافس اختار)': '(l\'adversaire a choisi)',
  'الجولة {round}: اخترت ({choice}). في انتظار المنافس... (متبقي {seconds} ث)':
      'Manche {round} : vous avez choisi ({choice}). En attente de l\'adversaire... ({seconds} s restantes)',
  'الجولة {round}: اختر حركتك! (متبقي {seconds} ث)':
      'Manche {round} : choisissez votre coup ! ({seconds} s restantes)',
  'انتهت المباراة: {score}': 'Le match est terminé : {score}',
  'اللعبة متوقفة مؤقتاً — {score}': 'Le jeu est en pause — {score}',
  'اخترت {choice}': 'Vous avez choisi {choice}',
  'اختر حركتك': 'Choisissez votre coup',
  'الجولة {round}: {mine} ضد {theirs}. النتيجة {score} (متبقي {seconds} ث)':
      'Manche {round} : {mine} contre {theirs}. Score {score} ({seconds} s restantes)',
  'النتيجة: {score}': 'Score : {score}',
  'الجولة {round}، الجولات المتبقية {remaining}.':
      'Manche {round}, manches restantes {remaining}.',
  '{score}. الجولة {round}، الجولات المتبقية {remaining}.':
      '{score}. Manche {round}, manches restantes {remaining}.',
  '{me} {myScore}، {opponent} {opScore}. الجولة {round}، الجولات المتبقية {remaining}.':
      '{me} {myScore}, {opponent} {opScore}. Manche {round}, manches restantes {remaining}.',
  '{base} {score}. {streakLabel} {streak}، {syncLabel} {sync}.':
      '{base} {score}. {streakLabel} {streak}, {syncLabel} {sync}.',
  'الجولة {round}: متبقي {seconds} ثوانٍ. لقد اخترت {choice}, في انتظار المنافس.':
      'Manche {round} : {seconds} secondes restantes. Vous avez choisi {choice}, en attente de l\'adversaire.',
  'الجولة {round}: متبقي {seconds} ثوانٍ. لم تختر بعد، المس حجر أو ورقة أو مقص.':
      'Manche {round} : {seconds} secondes restantes. Vous n\'avez pas encore choisi, touchez Pierre, Feuille ou Ciseaux.',
  'لم تكتمل أي جولة سابقة بعد.':
      'Aucune manche précédente n\'est encore terminée.',
  'الجولة السابقة: {details}.': 'Manche précédente : {details}.',
  '{first} {firstChoice}، {second} {secondChoice}':
      '{first} {firstChoice}, {second} {secondChoice}',
  'الجولة السابقة: لعبت {mine} ولعب المنافس {theirs}، وانتهت بالتعادل.':
      'Manche précédente : vous avez joué {mine} et l\'adversaire a joué {theirs}, et elle s\'est terminée par une égalité.',
  'الجولة السابقة: لعبت {mine} ولعب المنافس {theirs}، وفزت بالجولة!':
      'Manche précédente : vous avez joué {mine} et l\'adversaire a joué {theirs}, et vous avez gagné la manche !',
  'الجولة السابقة: لعبت {mine} ولعب المنافس {theirs}، وفاز المنافس بالجولة.':
      'Manche précédente : vous avez joué {mine} et l\'adversaire a joué {theirs}, et l\'adversaire a gagné la manche.',
  'بوت محظور': 'Bot banni',
  'انقطع اتصال {name}. ننتظر عودته {seconds} ثانية.':
      'Connexion perdue pour {name}. Attente de son retour pendant {seconds} secondes.',
  'عاد {name} إلى المباراة. تستأنف الجولة.':
      '{name} est de retour dans la partie. La manche reprend.',
  'انتهت المباراة لأن {name} لم يعد.':
      'La partie est terminée car {name} n\'est pas revenu.',
  'أُوقفت المباراة لأن {name} غادر الغرفة.':
      'La partie a été arrêtée car {name} a quitté la salle.',
  'أُوقفت المباراة لأن {name} أصبح متفرجاً.':
      'La partie a été arrêtée car {name} est devenu spectateur.',
  'أُوقفت المباراة لأن البوت أُزيل.':
      'La partie a été arrêtée car le bot a été retiré.',
  'أُوقفت المباراة لأن أحداً لم يلعب ثلاث جولات متتالية.':
      'La partie a été arrêtée car personne n\'a joué pendant trois manches de suite.',
  'أوقف المالك المباراة.':
      'Le propriétaire a arrêté la partie.',
  'ننتظر عودة لاعب منقطع، لا يمكنك الاختيار الآن.':
      'En attente du retour d\'un joueur déconnecté. Vous ne pouvez pas choisir maintenant.',
  'قائمة اللاعبين غير صالحة.':
      'La liste des joueurs n\'est pas valide.',
  'لا يمكن نقل الملكية إلى هذا العضو.':
      'La propriété ne peut pas être transférée à ce membre.',
  'هذا اللاعب ليس في الغرفة.':
      'Ce joueur n\'est pas dans la salle.',
};

const spanishRpsMatch = {
  'في انتظار بدء المباراة...': 'Esperando el inicio de la partida...',
  'بدأت مباراة الفرق 2 ضد 2!':
      '¡Ha comenzado la partida por equipos 2 contra 2!',
  'بدأت المباراة! اختر حركتك خلال 10 ثوانٍ':
      '¡Ha comenzado la partida! Elige tu jugada en 10 segundos',
  'بدأت مباراة الفرق 2 ضد 2، الهدف {score} نقاط':
      'Ha comenzado la partida por equipos 2 contra 2, objetivo {score} puntos',
  'بدأت المباراة، الهدف {score} نقاط':
      'Ha comenzado la partida, objetivo {score} puntos',
  'تم إيقاف اللعبة مؤقتاً': 'El juego está en pausa',
  'تم إيقاف اللعبة مؤقتاً من قبل المالك':
      'El propietario ha puesto el juego en pausa',
  'تم استئناف اللعبة! اختر حركتك':
      '¡El juego se ha reanudado! Elige tu jugada',
  'تم استئناف اللعبة': 'El juego se ha reanudado',
  'مبروك! فزت بالمباراة!': '¡Enhorabuena! ¡Has ganado la partida!',
  'انتهت المباراة! حظ أوفر في المرة القادمة':
      '¡La partida ha terminado! Más suerte la próxima vez',
  'مبروك، أنت فائز بالمباراة!':
      '¡Enhorabuena, eres el ganador de la partida!',
  'انتهت المباراة بفوز المنافس':
      'La partida terminó con la victoria del rival',
  'جولة ذهبية! أول فريق يحرز نقطة يفوز':
      '¡Ronda dorada! El primer equipo que marque gana',
  'جولة ذهبية! أول فريق يحرز نقطة يفوز بالمباراة فوراً':
      '¡Ronda dorada! El primer equipo que marque gana la partida al instante',
  'جولة ذهبية متعادلة — تُعاد الجولة':
      'Ronda dorada empatada — se repite la ronda',
  'جولة ذهبية متعادلة، تُعاد جولة ذهبية أخرى':
      'Ronda dorada empatada, se juega otra ronda dorada',
  'انتهى وقت الجميع — الجولة تُعاد':
      'Se acabó el tiempo de todos — se repite la ronda',
  'انتهى وقت الجميع، الجولة تُعاد':
      'Se acabó el tiempo de todos, se repite la ronda',
  'لاعب بديل': 'Jugador suplente',
  'تم استبدال لاعب، انضم {name}':
      'Se ha sustituido a un jugador, se ha unido {name}',
  'تعادل في الجولة! إعادة الجولة فوراً...':
      '¡Ronda empatada! Se repite la ronda ahora...',
  'تعادل! لا نقاط لأي طرف، إعادة الجولة':
      '¡Empate! Sin puntos para nadie, se repite la ronda',
  'أحسنت! فزت بهذه الجولة (+1 نقطة)':
      '¡Bien hecho! Has ganado esta ronda (+1 punto)',
  'فزت بالجولة! نتيجتك الآن {score} من {target}':
      '¡Has ganado la ronda! Tu marcador ahora es {score} de {target}',
  'فاز المنافس بهذه الجولة (+1 نقطة)':
      'El rival ha ganado esta ronda (+1 punto)',
  'خسرت الجولة! نتيجة المنافس {score} من {target}':
      '¡Has perdido la ronda! El marcador del rival es {score} de {target}',
  'البوت': 'Bot',
  'البوت ({name}) في الغرفة! اضغط بدء اللعبة':
      'El bot ({name}) está en la sala. Pulsa Comenzar partida',
  'اللاعب ({name}) جاهز! اضغط بدء اللعبة':
      'El jugador ({name}) está listo. Pulsa Comenzar partida',
  'في انتظار انضمام لاعب آخر أو إضافة بوت...':
      'Esperando a que se una otro jugador o se agregue un bot...',
  'اللعبة متوقفة مؤقتاً': 'El juego está en pausa',
  'انتهت المباراة بفوزك!': '¡La partida terminó con tu victoria!',
  '(المنافس اختار)': '(el rival ha elegido)',
  'الجولة {round}: اخترت ({choice}). في انتظار المنافس... (متبقي {seconds} ث)':
      'Ronda {round}: has elegido ({choice}). Esperando al rival... ({seconds} s restantes)',
  'الجولة {round}: اختر حركتك! (متبقي {seconds} ث)':
      'Ronda {round}: ¡elige tu jugada! ({seconds} s restantes)',
  'انتهت المباراة: {score}': 'La partida ha terminado: {score}',
  'اللعبة متوقفة مؤقتاً — {score}': 'El juego está en pausa — {score}',
  'اخترت {choice}': 'Has elegido {choice}',
  'اختر حركتك': 'Elige tu jugada',
  'الجولة {round}: {mine} ضد {theirs}. النتيجة {score} (متبقي {seconds} ث)':
      'Ronda {round}: {mine} contra {theirs}. Marcador {score} ({seconds} s restantes)',
  'النتيجة: {score}': 'Marcador: {score}',
  'الجولة {round}، الجولات المتبقية {remaining}.':
      'Ronda {round}, rondas restantes {remaining}.',
  '{score}. الجولة {round}، الجولات المتبقية {remaining}.':
      '{score}. Ronda {round}, rondas restantes {remaining}.',
  '{me} {myScore}، {opponent} {opScore}. الجولة {round}، الجولات المتبقية {remaining}.':
      '{me} {myScore}, {opponent} {opScore}. Ronda {round}, rondas restantes {remaining}.',
  '{base} {score}. {streakLabel} {streak}، {syncLabel} {sync}.':
      '{base} {score}. {streakLabel} {streak}, {syncLabel} {sync}.',
  'الجولة {round}: متبقي {seconds} ثوانٍ. لقد اخترت {choice}, في انتظار المنافس.':
      'Ronda {round}: quedan {seconds} segundos. Has elegido {choice}, esperando al rival.',
  'الجولة {round}: متبقي {seconds} ثوانٍ. لم تختر بعد، المس حجر أو ورقة أو مقص.':
      'Ronda {round}: quedan {seconds} segundos. Aún no has elegido, toca Piedra, Papel o Tijera.',
  'لم تكتمل أي جولة سابقة بعد.':
      'Aún no se ha completado ninguna ronda anterior.',
  'الجولة السابقة: {details}.': 'Ronda anterior: {details}.',
  '{first} {firstChoice}، {second} {secondChoice}':
      '{first} {firstChoice}, {second} {secondChoice}',
  'الجولة السابقة: لعبت {mine} ولعب المنافس {theirs}، وانتهت بالتعادل.':
      'Ronda anterior: jugaste {mine} y el rival jugó {theirs}, y terminó en empate.',
  'الجولة السابقة: لعبت {mine} ولعب المنافس {theirs}، وفزت بالجولة!':
      'Ronda anterior: jugaste {mine} y el rival jugó {theirs}, ¡y ganaste la ronda!',
  'الجولة السابقة: لعبت {mine} ولعب المنافس {theirs}، وفاز المنافس بالجولة.':
      'Ronda anterior: jugaste {mine} y el rival jugó {theirs}, y el rival ganó la ronda.',
  'بوت محظور': 'Bot expulsado',
  'انقطع اتصال {name}. ننتظر عودته {seconds} ثانية.':
      'Se perdió la conexión de {name}. Esperamos {seconds} segundos a que vuelva.',
  'عاد {name} إلى المباراة. تستأنف الجولة.':
      '{name} volvió a la partida. La ronda continúa.',
  'انتهت المباراة لأن {name} لم يعد.':
      'La partida terminó porque {name} no volvió.',
  'أُوقفت المباراة لأن {name} غادر الغرفة.':
      'La partida se detuvo porque {name} salió de la sala.',
  'أُوقفت المباراة لأن {name} أصبح متفرجاً.':
      'La partida se detuvo porque {name} pasó a ser espectador.',
  'أُوقفت المباراة لأن البوت أُزيل.':
      'La partida se detuvo porque se quitó el bot.',
  'أُوقفت المباراة لأن أحداً لم يلعب ثلاث جولات متتالية.':
      'La partida se detuvo porque nadie jugó durante tres rondas seguidas.',
  'أوقف المالك المباراة.':
      'El propietario detuvo la partida.',
  'ننتظر عودة لاعب منقطع، لا يمكنك الاختيار الآن.':
      'Esperando a que vuelva un jugador desconectado. No puedes elegir ahora.',
  'قائمة اللاعبين غير صالحة.':
      'La lista de jugadores no es válida.',
  'لا يمكن نقل الملكية إلى هذا العضو.':
      'No se puede transferir la propiedad a este miembro.',
  'هذا اللاعب ليس في الغرفة.':
      'Este jugador no está en la sala.',
};
