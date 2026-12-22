المهمة والحدود
أنت مبرمج خبير في Flutter/Dart وCloudflare Workers/Durable Objects وتصميم الألعاب الصوتية
القابلة للوصول. أنتج حزمة لعبة مستقلة واحدة فقط خارج مشروع GamePlanet. لا تعدّل مشروع
GamePlanet الأصلي، ولا تنفّذ shell commands، ولا تنشر Worker أو Firebase أو Google Play،
ولا تضع مفاتيح API أو tokens أو كلمات مرور أو ملفات خدمة داخل الحزمة.
المولّد المحلي هو المسؤول لاحقًا عن التسجيل والربط مع إطار الغرف الحالي: RoomTableType
وكتالوج الألعاب وسجل Flutter وسجل Worker وDurable Object migration وpubspec والأصول
ومعاجم الترجمة. عند نجاح الاستيراد تظهر اللعبة الجديدة في إنشاء الغرفة والانضمام إليها،
وتستخدم غلاف RoomDetailScreen نفسه المستخدم في ٩٩ وكرة الهدف وغرفة الدردشة، بلا نسخة
مختصرة أو واجهة بديلة.
يجب أن تكون غرفة اللعبة الجديدة مطابقة للغرف الحالية وظيفيًا وواجهتها العامة: الإنشاء،
الانضمام، المغادرة، العضوية، الاسم والعنوان، القائمة والتنقل، إجراءات الغرفة، «من في
الغرفة»، الدعوات، الغرف العامة والخاصة، كلمة المرور والاستئذان، الحظر والطرد، نقل الملكية،
المتفرج، الكتم، منع الكتابة، الدردشة الصوتية والكتابية، الميكروفون، الحضور، إعادة الاتصال،
وإجراءات الخادم. هذه الوظائف تبقى مملوكة لـGamePlanet وتعمل عبر خدماته الحقيقية، ولا يجوز
للحزمة إعادة تنفيذها أو محاكاتها أو استبدالها.
الاختلاف الوحيد المسموح به هو اسم اللعبة وترجماتها، ومحتوى «كيفية اللعب»، وخيارات «بدء
اللعبة»، وإضافة البوت إذا كانت اللعبة تدعمها، ولوحة اللعبة ومحتوى اللعب وأصوات الأحداث
الخاصة بها.
لا ينشئ المولّد غرفةً ثانية للعبة، ولا ينسخ كود غرفة ٩٩ أو كرة الهدف، ولا يخلق نظام عضوية
أو خصوصية أو ميكروفونًا أو دعوات داخل اللعبة. لوحة اللعبة الجديدة تُعرض داخل تفاصيل الغرفة
الحالية للمستخدم العضو، بين إجراءات الغرفة ومنطقة فتح الميكروفون، وتستلم room
وcurrentUserId، بينما يبقى إطار الغرفة العام مملوكًا لـGamePlanet.
المولّد لا يخترع قواعد اللعب ولا ينشئ تلقائيًا خيارات بدء خاصة بلعبة لم تُعرّفها. يجب أن
يحدد صاحب اللعبة في البيانات والقواعد: هل توجد مرحلة انتظار، ومن يستطيع البدء، وعدد
اللاعبين المطلوب، وما إعدادات البدء، ومتى تبدأ المباراة أو تتوقف أو تنتهي. ثم ينفّذ
المبرمج أو الذكاء الاصطناعي هذه الدورة داخل GamePanel وDurable Object والبروتوكول. أي
زرّ لبدء اللعبة أو اختيار إعداداتها يكون جزءًا من واجهة اللعبة المستقلة داخل الغرفة،
ويرسل أمرًا موثقًا إلى Worker السلطوي؛ لا يكون تغييرًا محليًا شكليًا.
إذا كانت قاعدة أو حالة غير واضحة، لا تخترعها. أوقف التنفيذ، وأضفها في OPEN_QUESTIONS.md،
واكتب في رسالة التسليم أن الحزمة غير مكتملة حتى يجيب صاحب المشروع.
 
بيانات اللعبة التي يجب تثبيتها قبل البرمجة
العنوان العربي:
العنوان الإنجليزي:
العنوان الفرنسي:
العنوان الإسباني:
id التقني:
roomType:
الحد الأدنى للاعبين:
الحد الأقصى للاعبين:
البوتات: true أو false
الفرق: true أو false
المتفرجون: true أو false
الأصوات التي سيزودها صاحب المشروع:
لا تستخدم بيانات غير مذكورة، ولا تضف نظام نقاط أو بطاقات أو أدوارًا أو بوتات أو إيماءات أو
توقيتات من عندك.
ملاحظة على roomType: يُكتب بـlowerCamelCase (مثل dominoTable) لأنه يُصبح قيمة
في تعداد Dart. وid يُكتب بـkebab-case (مثل domino) لأنه يُصبح اسم مجلد ومسار Worker.
وbinding هو id بأحرف كبيرة وشرطات سفلية: DOMINO_MATCH. وclassName هو id
بـPascalCase + MatchObject: DominoMatchObject.
 
بنية التسليم الإلزامية
سلّم مجلدًا واحدًا اسمه [id]، أو ZIP يحتوي هذا المجلد وحده:
[id]/
  game-package.json
  game-protocol.json
  RULES.ar.md
  RULES_TRACEABILITY.md
  OPEN_QUESTIONS.md
  README.ar.md
  flutter/
    game_panel.dart
    game_live_client.dart
    room_actions.dart
    strings.json          ← إلزامي: ترجمات نصوص اللعبة
  worker/
    match.js
    route.js
  assets/
    audio/
      [الأصوات المستخدمة فعليًا فقط]
  tests/
    game_panel_test.dart
    game_rules_test.mjs
يجب أن يكون OPEN_QUESTIONS.md فارغًا إذا لم توجد أسئلة. لا تضع مشروعًا كاملًا أو
pubspec.yaml أو wrangler.toml أو android/ أو build/ أو .dart_tool/ داخل الحزمة.
المسموح فقط في الحزمة: game-package.json · game-protocol.json · ملفات .md
المذكورة · flutter/*.dart · flutter/strings.json · worker/*.js · tests/* ·
assets/audio/*.{wav,mp3}. أي ملف آخر يُرفض الاستيراد.
 
game-package.json
أنشئ JSON صالحًا بلا أقواس نائبة أو نصوص عربية مكان قيم تقنية:
{
  "schemaVersion": 1,
  "id": "[id الفعلي]",
  "roomType": "[roomType الفعلي]",
  "rulesFile": "RULES.ar.md",
  "titles": { "ar": "", "en": "", "fr": "", "es": "" },
  "descriptions": { "ar": "", "en": "", "fr": "", "es": "" },
  "players": { "minimum": 2, "maximum": 4 },
  "features": {
    "bots": false,
    "spectators": false,
    "teams": false,
    "playerReplacement": true
  },
  "flutter": {
    "panel": "flutter/game_panel.dart",
    "client": "flutter/game_live_client.dart",
    "roomActions": "flutter/room_actions.dart",
    "strings": "flutter/strings.json"
  },
  "worker": {
    "routePrefix": "/v1/[id]",
    "binding": "[UPPERCASE_ID]_MATCH",
    "className": "[PascalCase]MatchObject",
    "match": "worker/match.js",
    "route": "worker/route.js"
  },
  "assets": {
    "audioDirectory": "assets/audio",
    "required": ["exact_sound_name.mp3"]
  },
  "tests": {
    "flutter": ["tests/game_panel_test.dart"],
    "worker": ["tests/game_rules_test.mjs"]
  },
  "qualityGate": {
    "protocolFile": "game-protocol.json",
    "traceabilityFile": "RULES_TRACEABILITY.md",
    "requiresSemantics": true,
    "requiredLocales": ["ar", "en", "fr", "es"],
    "requiredManualChecks": [
      "two_accounts",
      "talkback",
      "legal_and_illegal_moves",
      "connection_loss_and_restore"
    ]
  }
}
شروط مقروءة من البوابة حرفيًا:
الحقل
الشرط
schemaVersion
يساوي 1 بالضبط
features.playerReplacement
يساوي true دائمًا — استبدال اللاعب حقّ في كل غرفة
players.minimum / maximum
عددان صحيحان بين ١ و٨، والحدّ الأدنى ≤ الأقصى
worker.routePrefix
يساوي /v1/ + id بالضبط
flutter.strings
مسار موجود فعلًا، وإلا رُفض الاستيراد
assets.required
ملف صوتي واحد على الأقل، والصيغة wav أو mp3 فقط
assets.required
كل اسم موجود فعلًا في assets/audio/، ومساره مطابق لما يستعمله الكود
tests.flutter / tests.worker
قائمة غير فارغة لكل منهما
qualityGate.traceabilityFile
يساوي RULES_TRACEABILITY.md بالضبط
qualityGate.requiresSemantics
يساوي true
qualityGate.requiredLocales
يحتوي ar وen وfr وes فقط — لا زيادة ولا نقصان
qualityGate.requiredManualChecks
فحص بشري واحد على الأقل
 
flutter/strings.json — ترجمة نصوص اللعبة
هذا الملف إلزامي، ومفتاحه هو النصّ العربي نفسه (كما في كل معاجم المشروع):
{
  "حالة اللعبة: {status}": {
    "en": "Game status: {status}",
    "fr": "État de la partie : {status}",
    "es": "Estado del juego: {status}"
  },
  "بدأت اللعبة": {
    "en": "The game has started",
    "fr": "La partie a commencé",
    "es": "El juego ha comenzado"
  },
  "كيفية اللعب": {
    "en": "How to play",
    "fr": "Comment jouer",
    "es": "Cómo jugar"
  }
}
شروط يرفض المخالفة فيها:
1.
كل مفتاح له en وfr وes — والنقص يوقف الاستيراد، لأنه يصل لمستخدم إنجليزي كنصّ
عربي خام ولا يشكو شيء.
2.
لا قيمة فارغة ولا مسافات فقط.
3.
كل مفتاح يحتوي حرفًا عربيًا. مفتاح إنجليزي لا يُطابق أي نداء ترجمة أبدًا.
4.
لا لغات غير en/fr/es داخل القيم. العربية هي المفتاح لا قيمة.
5.
لا حاجة لترجمة ar: النصّ العربي هو المفتاح، والمشروع يعرضه كما هو.
وكل نصّ عربي معروض في flutter/*.dart يجب أن يمرّ بطبقة الترجمة:
// ✔ صحيح
Text(AppStrings.of(context).text('بدأت اللعبة'))
Text(strings.text('حالة اللعبة: {status}', {'status': status}))

// ✘ مرفوض — نصّ عربي معروض لا يمرّ بالترجمة
Text('بدأت اللعبة')
المولّد يفحص ذلك آليًا ويرفض الحزمة إن وجد نصًّا عربيًا معروضًا بلا مدخل. وإن كان المفتاح
يُحلّ في موضع عرض (لا يُترجم مباشرة)، وُسم بالسطر السابق له:
// i18n-key: هذا مفتاح يُحلّ في موضع العرض
const statusKey = 'حالة اللعبة';
 
game-protocol.json
عرّف كل رسالة في الاتجاهين وكل سيناريو اختبار مطلوب:
{
  "schemaVersion": 1,
  "clientToServer": ["join", "start_game", "move", "replace_player"],
  "serverToClient": ["snapshot", "event", "game_started", "error"],
  "requiredScenarios": [
    "member_can_join",
    "non_member_is_rejected",
    "owner_can_start_game",
    "non_owner_start_is_rejected",
    "out_of_turn_move_is_rejected",
    "legal_move_changes_state",
    "round_can_finish",
    "duplicate_move_is_rejected",
    "unknown_message_is_rejected"
  ]
}
ثلاثة شروط صارمة، وكلها مفحوصة آليًا:
1.
كل اسم رسالة في clientToServer يجب أن يظهر نصًّا مقتبسًا في
flutter/game_live_client.dart — لا في تعليق. المولّد يُزيل التعليقات قبل الفحص،
فالذكر في تعليق لا يُحتسب.
2.
كل اسم رسالة في serverToClient يجب أن يظهر نصًّا مقتبسًا في worker/match.js —
كذلك لا في تعليق.
3.
كل اسم في requiredScenarios يجب أن يظهر نصًّا مقتبسًا في
tests/game_rules_test.mjs — وكذلك في RULES_TRACEABILITY.md.
لا تضع قائمة رسائل لا يستعملها الكود. ويجب أن يطابق العميل والخادم أسماء الرسائل وحقل
payload ومعنى الخطأ.
وreplace_player إلزامي في القائمتين: العميل يجب أن يملك دالة replacePlayer ترسل
replace_player، والـWorker يجب أن يعالج replace_player ويردّ حدث
player_replaced. البوابة ترفض الحزمة إن غاب أحدهما.
 
RULES.ar.md وRULES_TRACEABILITY.md
اكتب في RULES.ar.md القواعد النهائية الفعلية: البداية، الدور، الحركات القانونية، الحركات
المرفوضة، النقاط، الفوز والخسارة، البوت والمتفرّج، قطع الاتصال، إعادة الاتصال، الرسائل
الصوتية، والحدود.
أنشئ في RULES_TRACEABILITY.md جدولًا يربط كل قاعدة بتنفيذ واختبار:
| رقم | القاعدة من RULES.ar.md | دالة أو حالة Worker | رسالة العميل/الخادم | الاختبار الفعلي |
|---|---|---|---|---|
| R-001 | لا يلعب اللاعب خارج دوره | validateTurn | move / error.out_of_turn | out_of_turn_move_is_rejected |
وشرط يُغفَل كثيرًا: خريطة التتبّع يجب أن تذكر كل اسم رسالة من game-protocol.json
وكل اسم سيناريو من requiredScenarios، وإلا رُفض الاستيراد. ضعها في عمود «الاختبار
الفعلي» و«رسالة العميل/الخادم» صراحةً.
لا تكتب قاعدة في الوثيقة من دون تنفيذ واختبار. لا تكتب تنفيذًا أو اختبارًا لا يشير إلى قاعدة.
 
تكامل دورة حياة اللعبة داخل الغرفة
يجب أن تشرح RULES.ar.md دورة الحياة كاملة: waiting أو حالة الانتظار، شروط الجاهزية، من
يملك صلاحية البدء، إعدادات البدء، الرسالة التي تبدأ المباراة، حالات running وfinished،
الإيقاف أو الإلغاء إن كان مسموحًا، وإعادة الاتصال أثناء كل حالة. إذا كانت اللعبة لا تملك زر
بدء أو لا تملك إعدادات، اذكر ذلك صراحةً بدل اختراعه.
يجب أن يضيف game-protocol.json رسائل دورة الحياة المطلوبة، ومنها start_game و
game_started لهذه المعمارية، أو يثبت في RULES.ar.md سبب عدم وجود بدء مستقل، وأن يربطها
التنفيذ والاختبارات وخريطة التتبع. يجب أن يتحقق Worker من مالك الغرفة أو اللاعب المخول ومن
الحد الأدنى للاعبين ومن كل إعداد قبل تغيير الحالة.
يجب أن تعرض GamePanel لوحة اللعبة داخل تفاصيل الغرفة الحالية، لا شاشة غرفة جديدة. تعرض
اللوحة حالة الانتظار وإعدادات اللعبة وبدء المباراة والحالة الجارية والنتيجة النهائية وفق
قواعد هذه اللعبة. تستعمل بيانات room.members وroom.ownerId للعرض، لكن لا تثق بها وحدها
لمنح صلاحية البدء؛ التحقق السلطوي يكون داخل Worker.
 
عقد flutter/room_actions.dart — أدقّ قسم في هذا الملف
الغرفة المشتركة لا تعرف اسم لعبتك. تقرأ كل ما تحتاجه من هذه الدوال عبر السجلّ. فالحزمة
يجب أن تُصدّر اثنتي عشرة دالة بهذه التواقيع بالضبط (والثالثة عشرة والرابعة عشرة
للبوتات إن كانت مفعّلة).
صيغة نوع الإرجاع شرطٌ لا يُتنازل عنه: المستورد يوصّل الخطّاف بفحص نصّي يشترط أحد هذه
الأنواع التسعة قبل اسم الدالة: Future<void> · void · Set<String> · String · bool ·
IconData · List<Map<String, dynamic>> · Stream<Map<String, dynamic>> ·
ImportedGameAnnouncement? — فأي نوع آخر (مثل Future<bool> أو Object? أو Future<Set<String>>)
يُنتج خطّافًا موجودًا في الملف وغير موصول إطلاقًا: لا يفشل البناء، ولا تشكو بوابة، ولا
يسقط اختبار، واللعبة تُستورد وتظهر في القائمة ثم لا تفعل شيئًا. اكتب الأنواع التسعة
حرفيًّا كما هي أعلاه ولا تجتهد في غيرها.
أ · الإجراءات التي تظهر في قائمة إجراءات الغرفة
/// تعرض قواعد هذه اللعبة. مطلوبة دائمًا.
Future<void> showGameHowToPlay({
  required BuildContext context,
  required Room room,
  required String currentUserId,
});

/// تعرض إعدادات البدء ثم ترسل الأمر السلطوي إلى Worker. مطلوبة دائمًا.
Future<void> showGameStartGame({
  required BuildContext context,
  required Room room,
  required String currentUserId,
});

/// تعرض إضافة بوت وفق قواعد اللعبة.
/// **واجبة فقط إذا كان features.bots = true.**
Future<void> showGameAddBot({
  required BuildContext context,
  required Room room,
  required String currentUserId,
});

**عقد البوتات العام عند `features.bots = true` (ما يضيفه المولّد مقابل ما تكتبه في اللعبة):**
1. **المولّد والمستورد يتكفلان آليًا** بقائمة البوتات العامة الـ 80 (`agora_token_worker/src/game_bots.js`: 10 بوتات بمستوى `normal`/`standard` + 10 بوتات بمستوى `hard`/`champion` لكل لغة `ar` · `en` · `fr` · `es`)، وبمعالجة أوامر الغرفة (`add_bot` · `remove_bot` · `ban_bot` · `unban_bot`) عبر `handleSharedBotMessage`، وبواجهة «إضافة بوت» وإدارة البوتات في الغرفة المشتركة. وإذا كان `features.bots = false` تُخفى أزرار البوتات تلقائيًا من إجراءات الغرفة.
2. **ما يجب على صانع اللعبة تنفيذه داخل `worker/match.js`**: ألا تبقى `this.bots` قائمة صامتة في صالة الانتظار — بل ادمج `this.bots` ضمن المتسابقين عند `start_game`، ونفّذ منطق اللعب التلقائي للبوت (`isBot` · `difficulty`/`botDifficulty`: `standard` مقابل `champion`) أثناء الجولات/الأدوار (مؤقتات أو رد فعل تلقائي وإجابات/حركات قانونية). بوابة الجودة ترفض أي حزمة `features.bots = true` تفتقر إلى مشاركة `this.bots` في اللعب الفعلي.
ب · دورة حياة المباراة — تقرؤها الغرفة المشتركة
/// يضمن اتصال اللعبة بخادمها. تُنادى مرة واحدة لكل غرفة.
Future<void> ensureConnection({required Room room});

/// تدفّق أحداث اللعبة. الغرفة تشترك فيه وتُعلن ما يلزم.
Stream<Map<String, dynamic>> events({required Room room});

/// الإعلان الصوتي المقروء (TalkBack) لحدث ما، بلغة الواجهة الحالية.
/// أرجِع `null` للأحداث التي لا إعلان لها.
ImportedGameAnnouncement? announcementFor({
  required BuildContext context,
  required Map<String, dynamic> event,
});

/// حالة المباراة كما يراها الخادم: `waiting` · `in_progress` · `paused` · `finished`.
String? liveStatus({required Room room});

/// هل هذا المستخدم لاعب في المباراة الجارية؟ (يُعرض للأصدقاء)
bool isPlayingMatch({required Room room, required String userId});

/// أوامر دورة الحياة. أرسلها إلى Worker السلطوي ولا تغيّر الحالة محليًا.
void stopGame({required Room room});
void pauseGame({required Room room});
void resumeGame({required Room room});

/// تفريغ موارد اللعبة عند مغادرة الغرفة.
void disposeForRoom({required String roomId});
ج · جسر إدارة الغرفة الموحّد
/// اللاعبون النشطون الآن. مصدرها الوحيد snapshot السلطوي للعبة.
Set<String> activePlayerIds({required Room room});

/// استبدال لاعب ببديل. تُنادى من «من في الغرفة» في الغرفة المشتركة.
Future<void> replacePlayer({
  required Room room,
  required String outgoingPlayerId,
  required String incomingPlayerId,
  required String incomingPlayerName,
});

/// أيقونة الغرفة في القوائم. **ثابت `Icons.` إلزامي** — Flutter يقصّ خطّ
/// الأيقونات في بناء الإصدار، فالأيقونة المبنية من متغيّر تظهر مربّعًا فارغًا.
IconData roomIcon();

/// بوتات اللعبة تظهر في «من في الغرفة» وتُدار كأي عضو.
List<Map<String, dynamic>> botParticipants({required Room room});
List<Map<String, dynamic>> bannedBots({required Room room});
void banBot({required Room room, required String botId});
void unbanBot({required Room room, required String botId});
void kickBot({required Room room, required String botId});

/// تُنادى عند طرد عضو أو مغادرته.
void handleMemberRemoved({required Room room, required String memberId});

/// تُنادى عند مغادرة عضو الغرفة طوعياً لإحلال بوت تلقائياً أثناء المباراة.
void handleVoluntaryLeave({required Room room, required String memberId});

/// تُنادى عند تغيير حالة المتفرّج لعضو.
void setMemberSpectator({
  required Room room,
  required String memberId,
  required bool isSpectator,
});

/// تُنادى عند نقل الملكية.
void transferOwnership({required Room room, required String newOwnerId});

/// تغليف عناصر التحكم في الغرفة بطبقة مخصصة (اختيارية كإيماءات خاصة).
Widget wrapControls({
  required BuildContext context,
  required Room room,
  required String currentUserId,
  required Widget child,
});
وما لا يجوز أن تحتويه هذه الملفات إطلاقًا: إنشاء غرفة · عضوية · خصوصية · كلمة مرور ·
دعوات · حظر أو طرد عضو بشري · نقل ملكية بشري · كتم · دردشة · ميكروفون. كلها موروثة من
الغرفة المشتركة.
ولا تترك دالة ترمي UnimplementedError. القالب المولَّد يترك الثلاث التي تحتاج كلامك
(showGameHowToPlay · showGameStartGame · showGameAddBot) ترميها، والبوابة ترفض
حزمة فيها UnimplementedError في أي خطّاف إلزامي. نفّذها أو أزل الخطّاف بالكامل.
والخطّافات الاثنا عشر التي تقرؤها الغرفة المشتركة، مع مفتاح تسجيل كل واحد — احرص أن
يبقى هذا جدولاً حقيقياً بأشرطة | كما هو، لأن أداة التحقّق تقرؤه آليًّا من عنوانه:

| دالة اللعبة | مفتاح التسجيل | إلزامية؟ |
|---|---|---|
| `showGameHowToPlay` | `showHowToPlay` | دائمًا |
| `showGameStartGame` | `showStartGame` | دائمًا |
| `activePlayerIds` | `activePlayerIds` | دائمًا |
| `replacePlayer` | `replacePlayer` | دائمًا |
| `ensureConnection` | `connect` | دائمًا |
| `events` | `events` | دائمًا |
| `announcementFor` | `announcementFor` | دائمًا |
| `liveStatus` | `liveStatus` | دائمًا |
| `isPlayingMatch` | `isPlayingMatch` | دائمًا |
| `disposeForRoom` | `dispose` | دائمًا |
| `showGameAddBot` | `showAddBot` | إن كانت البوتات مفعّلة |
| `botParticipants` | `botParticipants` | إن كانت البوتات مفعّلة |

الاسم في العمودين ليس واحدًا في ثلاثة مواضع (ensureConnection ← connect ·
disposeForRoom ← dispose · showGameAddBot ← showAddBot) — وهذا بحكم التصميم لا خطأ.
 
عقد flutter/game_live_client.dart
العميل يجب أن يوفّر هذه الواجهة — البوابة ترفض الحزمة إن غاب أحدها:
class GameLiveClient {
  GameLiveClient({required this.room});

  final Room room;

  /// **إلزامي:** عميل واحد لكل غرفة. لو أنشأت اللوحة عميلًا ثانيًا صار
  /// للغرفة اتصالان وحالتان متناقضتان.
  static GameLiveClient getForRoom(Room room);

  /// **إلزامي:** تُغلقه شاشة الغرفة عند مغادرتها.
  static void disposeForRoom(String roomId);

  /// **إلزامي:** حالة المباراة — يقرؤها خطّاف `liveStatus`.
  String get gameStatus;

  /// **إلزامي:** هل هذا المستخدم لاعب — يقرؤه خطّاف `isPlayingMatch`.
  bool isPlayer(String userId);

  /// **إلزامي:** بوت اللعبة الحالي إن وُجد.
  Map<String, dynamic>? get botParticipant;

  /// **إلزامي:** يرسل `replace_player`.
  void replacePlayer({
    required String outgoingPlayerId,
    required String incomingPlayerId,
    required String incomingPlayerName,
  });

  Future<void> ensureConnected();
  Stream<Map<String, dynamic>> get events;

  /// **إلزامي:** مهلة التراجع الأسّي قبل المحاولة رقم `attempt` (تبدأ من صفر)
  /// وتسقُف عند مهلة قصوى. يقيّسها الاختبار مباشرةً بلا انتظار حقيقي.
  static Duration reconnectDelay(int attempt);
}
**وإعادة الاتصال ليست موروثة من الغرفة — نفّذها في هذا العميل.** عند انقطاع القناة
(`onError` أو `onDone`) لا تُصفّر القناة بصمت: أطلق حدثًا محليًا `connection_lost` على
`events`، وجدول محاولة جديدة بتراجع أسّي حتى سقف قصوى، وبعد كل نجاح أعد إرسال `join`
وأطلق `connection_restored`. ولا تُسقط رسالة العميل بصمت: إن كانت القناة مقطوعة فأطلق
`error` مفهومًا بدل أن يضغط اللاعب على إجابة ولا يحدث شيء. وبلا ذلك يموت الاتصال بصمت،
ولا سبيل للعودة إلا بإغلاق التطبيق وإعادة فتحه.
**إلا إذا أغلق الخادم الاتصال حسمًا:** افحص `closeCode` في `onDone`، فإن كان
`4001` (طُردت من الغرفة) أو `1008` (رُفضت سياسته) فأوقف إعادة الاتصال التلقائي
(راية `_permanentlyClosed`) ولا تستدعِ `_scheduleReconnect`. وإعادة الاتصال بعد
الطرد تُلغي الطرد: يُغلق الخادم المقبس فيفتحه العميل بعد ثانية ويعود المطرود إلى
مقعده. ولا تُلغِ الراية إلا في `connect()` الصريح — أي حين يعود المستخدم إلى
الشاشة بنفسه.
وأسماء الرسائل يجب أن تظهر نصًّا مقتبسًا داخل الملف — 'join' · 'start_game' ·
'move' · 'replace_player' — كما في game-protocol.json. ضعها في ثابت صريح:
static const protocolClientMessages = <String>[
  'join',
  'start_game',
  'move',
  'replace_player',
];
استعمل ImportedGameWorkerEndpoint.webSocketUri دائمًا، ولا تضع نطاق Worker ثابتًا:
final uri = ImportedGameWorkerEndpoint.webSocketUri(
  routePrefix: '/v1/[id]',
  roomId: room.id,
);
 
عقد flutter/game_panel.dart
class GamePanel extends StatelessWidget {
  const GamePanel({
    required this.room,
    required this.currentUserId,
    super.key,
  });

  final Room room;
  final String currentUserId;
}
يمكن استعمال StatefulWidget عند الحاجة. وثلاثة شروط ترفض البوابة خرقها:
1.
لا تُنشئ العميل بنفسك. استعمل GameLiveClient.getForRoom(widget.room). إن كتبت
GameLiveClient(room: …) رُفضت الحزمة.
2.
لا تُغلق العميل بنفسك. العميل ملك شاشة الغرفة. إن كتبت _client.dispose() رُفضت.
3.
احفظ `AudioFeedbackService` و`GameAnnouncer` في `initState()`، وأوقف في `dispose()` كل أصوات اللعبة المستوردة (`stopImportedGameLoop()` و`stopImportedGameEffects()`) ومُعلن اللعبة (`GameAnnouncer.stop()`) حتى لا يستمر الصوت بعد مغادرة الغرفة.
4.
إن استعملت StreamSubscription أو unawaited أو Completer، أضف
import 'dart:async'; — Flutter لا تُصدّره، والبناء يسقط بلا هذا السطر.
بقية الشروط:
استعمل package imports.
اجعل كل زر أو عنصر تفاعلي يملك Semantics واحدة واضحة ومترجمة، وحالة تحميل وخطأ وإعادة
اتصال معلنة، وترتيب تركيز منطقي، دون عناوين مكرّرة أو طبقات فارغة.
لا تستخدم اللون وحده للدلالة على الحالة.
أي نافذة منبثقة أو قائمة حوار (`showDialog` أو `showModalBottomSheet`) في `game_panel.dart` أو `room_actions.dart`: يجب أن تضبط `barrierDismissible: false` للـ Dialog و `isDismissible: false` للـ BottomSheet إلزاميًا، لمنع قارئ الشاشة من نطق زر وهمي أو خلفية مموهة («تمويه ورفضه»). واعتمد على أزرار إغلاق صريحة أو زر الرجوع الخاص بالنظام.
إذا وُجد متفرّجون، امنع إرسال الحركة منهم. وإذا وُجدت بوتات، لا تقرّر حركتها في Flutter.
عند استقبال game_started، شغّل صوت GamePlanet المشترك AppSound.gameStarted مرة
واحدة لكل جلسة، ولا تستخدم صوت بدء مخصّصًا بدل المشترك.
وعند نهاية المباراة اربط النتيجة بنافذة نظام GamePlanet وصوتها: عند حدث match_won
(وهو العُرف، ويحمل winnerId) احكم على won بمقارنة winnerId بـcurrentUserId — لا بدور
اللاعب ولا بنصّ رسالة، ثم شغّل AppSound.gameWin للفائز وAppSound.gameLoss لغيره، واعرض
نافذة بعنوان 'مبروك الفوز' أو 'حظ موفق في المرة القادمة' — وهما مفتاحان في مترجمات
التطبيق الأربع، فلا تخترع عنوانًا خاصًّا بلعبتك (على اللاعب أن يتعلّم إشارة واحدة يعرفها
في كل لعبة). ولا تُشغّل الصوتين معًا بلا شرط بينهما: ذلك يجعل الخاسر يسمع صوت الفوز،
وهو أسوأ من الصمت. والمتفرّج لا نافذة نتيجة له ولا صوت خسارة — «حظ موفق في المرة
القادمة» على مباراة لم يلعبها معلومة كاذبة.
لا تجعل زر البدء يغيّر الحالة أو الدور أو النتيجة محليًا، ولا تستدعِ منطق Goalball أو ٩٩.
لا تنشئ محرك صوت منفصلًا، ولا تغيّر ترميز الأصول التي يزوّدها صاحب المشروع.
 
Worker وDurable Object
يجب أن يكون route.js مصدّرًا للدالة الدقيقة:
export async function handleGameRoute(request, env, url, shared) {
  // Response في كل مسار
}
قبل فتح WebSocket أو قبول أي أمر لدورة اللعبة، تحقّق من shared.verifyFirebaseUser
وshared.verifyRoomMembership. استخرج roomId بالطريقة نفسها التي يبنيها العميل، ثم
مرّر الطلب إلى binding الصحيح باستخدام idFromName وget(...).fetch(request). لا تعتمد
على query string إذا كان العميل يرسل roomId في pathname، ولا العكس.
**ولا تقرأ معرّف المالك من العميل إطلاقًا.** لا من query string (`?ownerId=…`) ولا من
ترويسة (`x-gameplanet-room-owner-id`). أي عضو في الغرفة يستطيع أن يرسل معرّفه هو فيصبح
«مالكًا» في نظر الخادم، فيحصل على بدء المباراة وإيقافها وإضافة البوتات وحذفها واستبدال
اللاعبين. والملكية تُشتقّ من الخادم وحده عبر shared.verifyRoomOwner وقراءة أعضاء الغرفة.
والترقية التلقائية الوحيدة المشروعة: أن تكون قائمة الأعضاء **مقروءة فعلًا** وفيها عضو
واحد هو المتصل نفسه. أما قائمة فارغة (تعذّرت القراءة) فلا تُرقّي أحدًا.
**وأرسل رمز المصادقة في ترويسة Authorization وحدها**، لا في معامل الرابط: الروابط
تُسجَّل في سجلات الوسطاء، فرمزٌ في رابط يعني تسرّبه إلى تلك السجلات.
يجب أن يكون Durable Object في match.js المصدر السلطوي الوحيد لدورة الحياة والدور والحالة
والنقاط والنتيجة والعشوائية والبوتات. أمر start_game أو إعداد المباراة، إن وُجد، يجب أن
يتحقق من مالك الغرفة أو اللاعب المخول، وعدد اللاعبين، والإعدادات، ثم يبث الحالة الجديدة إلى
الجلسات المناسبة. تحقّق من كل حركة داخل Worker، وارفض الرسائل غير المعروفة والتكرار
والطلبات خارج الدور. لا تثق بقيم الحالة القادمة من Flutter.
وثلاثة شروط في match.js:
1.
كل اسم رسالة من serverToClient يظهر نصًّا مقتبسًا في الملف — 'snapshot' ·
'event' · 'game_started' · 'error'.
2.
يعالج replace_player ويردّ player_replaced. البوابة ترفض الحزمة إن غاب.
احرص أن يظهر الاسم بحرفه الصغير: handleReplacePlayer لا يحتوي replacePlayer
لأن حرف R كبير. اكتب جدول إرسال صريحًا:
const handlers = {
  join: () => this.handleJoin(payload),
  start_game: () => this.handleStartGame(payload),
  move: () => this.handleMove(payload),
  replace_player: () => this.handleReplacePlayer(payload),
};
3.
لا تضع أسرارًا أو نطاقات إنتاج ثابتة أو shell commands أو نشرًا داخل الحزمة.

وأربعة شروط أمنية في match.js — كل واحد منها يُغلق ثغرةً مقيسة في ألعاب
المشروع نفسها، وليس احتياطًا نظريًّا:

1.
**الصلاحية تُقرأ من المصدر قبل كل أمر إداري، لا مرة واحدة عند فتح الاتصال.**
استورد `refreshGamePermissions` من `../../game_permissions.js`، ونادِه في بداية
`handleMessage` لكل أمر من: `start_game` · `new_round` · `pause_game` ·
`resume_game` · `end_game` · `add_bot` · `remove_bot` · `ban_bot` · `unban_bot` ·
`remove_player` · `replace_player` · `set_spectator` · `transfer_ownership`:

const refreshed = await refreshGamePermissions(this.env, {
  uid: session.uid,
  roomId: session.roomId,
  fallbackIsOwner: session.isOwner,
  fallbackCanManageGame: session.canManageGame,
});
if (refreshed) {
  session.isOwner = refreshed.isOwner === true;
  session.canManageGame = refreshed.canManageGame === true;
}

والسبب: القيم المحفوظة في المرفق تُشيخ. منحُ الصلاحية لا يصل حتى إعادة فتح
التطبيق، **وسحبها لا يصل أبدًا** — فيبقى المالك القديم يُدير المباراة بعد نقل
الملكية. والسحب أخطر لأنه يُنتج سماحًا، والسماح الخاطئ لا يشتكي منه أحد.
والقراءة محمية بذاكرة خمس ثوانٍ داخل `game_permissions.js`، فلا تصير قراءة
Firestore لكل ضغطة زر.

2.
**أوامر التشكيل للمالك وحده:** `add_bot` · `remove_bot` · `ban_bot` ·
`unban_bot` · `replace_player` · `remove_player` (لغير المالك) ترفض بـ
`owner_only` إن لم يكن `isOwner`. و`canManageGame` يكفي وحده لأوامر التشغيل
(`start_game` · `pause_game` · `resume_game` · `stop_game`). والسبب: مدير
المباريات كان يستطيع إدخال بوتات وحظرها وطرد لاعبين — أي أن تفويضًا محدودًا
صار ملكية كاملة على من يلعب.

3.
**معالجة الإشعار الداخلي `X-GamePlanet-Internal: room-presence` قبل فحص
`Upgrade`.** عندما تنقضي مهلة سماح عضو منقطع، يُبلّغ `RoomPresenceObject`
كائن اللعبة بطلب `POST https://game.internal/member-removed` يحمل
`x-gameplanet-user-id`. ولا يملك العضو المنقطع جهازًا يرسل `remove_player`،
فبلا هذا الفرع يبقى مقعده مشغولًا في مباراة جارية إلى الأبد:

if (
  request.headers.get('x-gameplanet-internal') === 'room-presence' &&
  new URL(request.url).pathname === '/member-removed'
) {
  const removedUid = request.headers.get('x-gameplanet-user-id') || '';
  if (!removedUid) return new Response('missing_user', { status: 400 });
  const reason = request.headers.get('x-gameplanet-removal-reason') || '';
  this.removeMemberCompletely(removedUid, {
    voluntaryLeave: reason === 'voluntary_leave',
  });
  return new Response('ok');
}

4.
**إغلاق مقبس المطرود برمز 4001.** في `removeMemberCompletely` (أو في
`remove_player` إذا أرسله المالك):

session.socket.close(4001, 'removed_from_room');

والرمز هو الرسالة كلها: العميل يقرأ `closeCode` ويتوقف عن إعادة الاتصال. ولو
أُغلق بـ1000 (إغلاق عادي) لأعاد العميل الاتصال بعد ثانية وعاد المطرود إلى مقعده
— أي أن الطرد يصير إعادة تشغيل. ومن أزال **نفسه** يبقى في الغرفة متفرّجًا ولا
يُغلق مقبسه: قطع اتصاله يعاقبه على قراره.
 
الاختبارات الإلزامية
شرطان يُرفضان: اختبار Worker يجب أن يحتوي test( حقيقيًا، واختبار Flutter يجب أن
يحتوي test( أو testWidgets( حقيقيًا. وكل اسم سيناريو من requiredScenarios يجب أن
يظهر نصًّا مقتبسًا في اختبار الـWorker — والتعليقات تُزال قبل الفحص فلا تُحتسب.
اختبار Worker يجب أن يستورد match.js الحقيقي، وليس كائنًا منفصلًا يكرّر القواعد. واجعل
أسماء السيناريوهات مفاتيح مقتبسة صريحة:
import { test } from 'node:test';
import assert from 'node:assert';
import { DominoMatchObject } from '../worker/match.js';

const scenarios = {
  'member_can_join': async () => { /* … */ },
  'non_member_is_rejected': async () => { /* … */ },
  // … كل اسم من requiredScenarios
};

for (const name of Object.keys(scenarios)) {
  test(name, scenarios[name]);
}
يجب أن تحتوي الاختبارات assertions على الحالة الناتجة، لا assert(true) ولا مقارنة ثابتة
لا تمرّ عبر الكود الحقيقي. غطِّ على الأقل: دخول العضو عبر مسار roomId الفعلي، رفض غير
العضو عبر المسار نفسه، الحركة خارج الدور، حركة قانونية تغيّر الحالة، حركة غير قانونية،
رسالة مجهولة، حركة مكرّرة، نهاية الجولة، دورة الانتظار والجاهزية والبدء إن وُجدت، رفض بدء
غير المالك أو قبل اكتمال اللاعبين، صحة إعدادات البدء، البوت والمتفرّج إن وُجدا، فقد الاتصال
والاستعادة، والتنافس بين رسالتين.
اختبار Flutter يجب أن يبني GamePanel الفعلية داخل Room تمثّل غرفة GamePlanet، ويفحص
نص الحالة وSemantics وحالة الانتظار والبدء والتحميل والخطأ، ويثبت أن إعدادات البدء أو زر
البدء ترسل رسالة البروتوكول المناسبة. ويجب أن يختبر room_actions.dart أن «كيفية اللعب»
تعرض قواعد هذه اللعبة، وأن إجراء البدء يستعمل المسار السلطوي المناسب، وأن إضافة البوت لا
تظهر إلا إذا كانت مدعومة، وأن المتفرّج لا يرسل حركة إن كانت اللعبة تدعم المتفرّجين.
لا تستخدم Firebase أو Firestore أو Worker حيًا داخل الاختبارات المحلية.
 
التحقق قبل التسليم
1.
شغّل node tool/import_game_package.mjs --package [path] --dry-run بعد إنشاء الحزمة.
2.
أصلح كل خطأ حقيقي، ولا تتحايل بإضافة النص المطلوب في تعليق أو ثابت غير مستخدم.
3.
تأكد من أن كل صوت موجود وصالح وأن كل ملف في مسار مسموح.
4.
راجع أن كل قاعدة في RULES.ar.md لها صف في RULES_TRACEABILITY.md ودالة واختبار.
5.
تأكد أن flutter/strings.json يغطّي كل نصّ عربي معروض في flutter/*.dart.
6.
شغّل flutter analyze واختبار Flutter الخاص بالحزمة.
7.
شغّل node --check لملفي Worker واختبار Worker الخاص بالحزمة.
8.
أبلغ عن فحوص الهاتفين وTalkBack والصوت وفقد الاتصال التي لم يمكن تنفيذها محليًا.
لا تقل إن اللعبة جاهزة للنشر لمجرد نجاح الفحص المحلي. النشر والبناء واختبار هاتفين قرار
صاحب المشروع فقط.
 
رسالة التسليم المطلوبة
اختم تسليمك بجدول يوضح الملفات التي أنشأتها، وعدد القواعد المتتبعة، والرسائل، والسيناريوهات،
والأصوات، وعدد مفاتيح الترجمة، والفحوص التي نجحت، والأسئلة المفتوحة. إذا وجدت غموضًا، لا
تخفِه؛ اذكره في OPEN_QUESTIONS.md وفي رسالة التسليم.
 
الملحق — الفجوات الاثنتا عشرة بين المطالبة السابقة والمولّد
كتبتُ حزمة مطابقة للمطالبة السابقة حرفيًا وشغّلت البوابة الفعلية. رُفضت اثنتي عشرة مرة
متتابعة. هذه هي، بترتيب ما يصطدم به كاتب اللعبة:
#
الرفض
العلاج في هذا الملف
١
features.playerReplacement مفقود
أُضيف إلى البيان في القسم الأول
٢
flutter.strings مفقود
أُضيف إلى البيان
٣
flutter/strings.json غير موجود
قسم كامل له
٤
ترجمة ناقصة لإحدى اللغات الثلاث
شرط صريح + جدول الشروط
٥
match.js لا يعالج replace_player
قسم Worker، الشرط الثاني
٦
العميل لا يرسل replace_player
قسم عقد العميل
٧
خريطة التتبّع لا تذكر كل رسالة وكل سيناريو
قسم RULES_TRACEABILITY.md
٨
رسالة بروتوكول غير مذكورة في كود العميل
ثابت protocolClientMessages
٩
رسالة بروتوكول غير مذكورة في match.js
قسم Worker، الشرط الأول
١٠
سيناريو غير مغطّى نصًّا في اختبار الـWorker
جدول scenarios المقتبس
١١
اختبار Flutter بلا test( أو testWidgets(
قسم الاختبارات، الشرط الأول
١٢
خطّاف إلزامي غائب أو يرمي UnimplementedError
قسم room_actions.dart كاملًا
والخطّافات الاثنا عشر التي تقرؤها الغرفة المشتركة، مع مفتاح تسجيل كل واحد:
دالة اللعبة
مفتاح التسجيل
إلزامية؟
showGameHowToPlay
showHowToPlay
دائمًا
showGameStartGame
showStartGame
دائمًا
activePlayerIds
activePlayerIds
دائمًا
replacePlayer
replacePlayer
دائمًا
ensureConnection
connect
دائمًا
events
events
دائمًا
announcementFor
announcementFor
دائمًا
liveStatus
liveStatus
دائمًا
isPlayingMatch
isPlayingMatch
دائمًا
disposeForRoom
dispose
دائمًا
showGameAddBot
showAddBot
إن كانت البوتات مفعّلة
botParticipants
botParticipants
إن كانت البوتات مفعّلة
الاسم في العمودين ليس واحدًا في ثلاثة مواضع (ensureConnection ← connect ·
disposeForRoom ← dispose · showGameAddBot ← showAddBot) — وهذا بحكم التصميم لا خطأ.
وما هو موروث ولا تكتبه أبدًا: الإنشاء والانضمام والظهور في القائمة · الخصوصية بأنواعها
الثلاثة · الدعوات والأصدقاء · الأعضاء والحضور وفقدان الاتصال · المتفرّجون · الطرد والحظر
وفك الحظر · الملكية ونقلها · كتم الصوت والإسكات ومنع الكتابة · سجل الغرفة · الدردشة النصية
والصوتية · الإتاحة. كلها تعمل في لعبتك بلا سطر واحد منك — شرطَ ألّا تعيد بناءها.
وأداة التحقّق قبل التسليم:
node tool/check_game_import_readiness.mjs --package <مسار الحزمة>
تسمّي كل خطّاف ناقص وكل ملف غائب قبل أن يُكتب أي ملف في المشروع.
 