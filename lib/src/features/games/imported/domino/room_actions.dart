import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:gameplanet/src/core/audio/audio_feedback_service.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/features/games/imported/imported_game_integration.dart';
import 'package:gameplanet/src/shared/models/room.dart';

import 'game_live_client.dart';

/// خطّافات الدومينو التي تقرؤها **الغرفة المشتركة**.
///
/// هذه الوحدة هي الجسر الوحيد بين اللعبة والغرفة. والغرفة لا تعرف اسم
/// `domino` ولا تستورده؛ تسأل هذه الدوال. فلا تُنشئ هنا غرفةً أو خصوصيةً أو
/// دعوات أو قائمة أعضاء بديلة — كل ذلك ملك الغرفة المشتركة وموروث تلقائياً.
///
/// **ثلاث قواعد تحمي من أعطال صامتة:**
/// 1. لا تقرأ حالة من مكان آخر غير `GameLiveClient` (الخادم السلطوي).
/// 2. لا تُسمِّ حالة المباراة الجارية باسم غير `in_progress`/`paused`.
/// 3. الدوال المعلَّمة «إلزامي» لا تُترك بـ`UnimplementedError`.

GameLiveClient _client(Room room) => GameLiveClient.getForRoom(room);

/// ── إعدادات البدء ──────────────────────────────────────────────────────────

/// أقل عدد نقاط يمكن اختياره — مطابق لـ`TARGET_SCORE_MIN` في الخادم.
const int dominoMinTargetScore = 5;

/// أعلى عدد نقاط يمكن اختياره — مطابق لـ`TARGET_SCORE_MAX` في الخادم.
///
/// **والسقف في الطرفين معاً لا في الواجهة وحدها:** حقلٌ يسمح بألفٍ وألفٍ وألف
/// وواحد ثم يرفض الخادم يعني أن اللاعب يختار ثم يُقال له «لا». والقيمة
/// المرفوضة تُرفض هنا قبل الإرسال، ويُقال السبب في الحقل نفسه.
const int dominoMaxTargetScore = 1000;

/// القيمة الافتراضية لعدد النقاط كما طلبها صاحب المشروع.
const int dominoDefaultTargetScore = 100;

/// خيارات بدء مباراة دومينو، بصيغة يقرأها الخادم.
///
/// **ولا تُرسل الخيارات من حالة الواجهة مباشرة:** كل خيار يُبنى هنا، فيبقى
/// شكل الحمولة في موضع واحد، ولا ينحرف حقلٌ في شاشةٍ عن حقلٍ في الخادم.
class DominoStartOptions {
  const DominoStartOptions({
    this.targetScore = dominoDefaultTargetScore,
    this.drawRules = false,
    this.blockScoring = true,
    this.threePlayerMode = false,
    this.startMethod = 'zero',
  });

  /// الهدف الإجمالي للمباراة.
  final int targetScore;

  /// «تفعيل قواعد التوزيع»: السحب من المخزون حين لا توجد قطعة تُلعب.
  final bool drawRules;

  /// احتساب نقاط الجولة المقفلة لصاحب أقل مجموع نقاط.
  final bool blockScoring;

  /// «خيار الوضع الثلاثي»: ٩ قطع لكل لاعب، ولا يظهر إلا بثلاثة لاعبين.
  final bool threePlayerMode;

  /// `zero` = ٠-٠ على الطاولة، `random` = دوبل عشوائي ١-١..٦-٦.
  final String startMethod;

  DominoStartOptions copyWith({
    int? targetScore,
    bool? drawRules,
    bool? blockScoring,
    bool? threePlayerMode,
    String? startMethod,
  }) => DominoStartOptions(
    targetScore: targetScore ?? this.targetScore,
    drawRules: drawRules ?? this.drawRules,
    blockScoring: blockScoring ?? this.blockScoring,
    threePlayerMode: threePlayerMode ?? this.threePlayerMode,
    startMethod: startMethod ?? this.startMethod,
  );

  Map<String, dynamic> toPayload() => <String, dynamic>{
    'targetScore': targetScore,
    'drawRules': drawRules,
    'blockScoring': blockScoring,
    'threePlayerMode': threePlayerMode,
    'startMethod': startMethod,
  };
}

/// هل عدد النقاط داخل المدى المسموح؟ يُقاس قبل الإرسال لا بعده.
bool isValidTargetScore(int value) =>
    value >= dominoMinTargetScore && value <= dominoMaxTargetScore;

/// عدد المشاركين المحتملين: البشر غير المستمعين + البوتات الحاضرة.
///
/// **والبوتات تُحسب:** طلب صاحب المشروع أن يظهر «خيار الوضع الثلاثي» عندما
/// يكون في الغرفة ثلاثة أشخاص **بمن فيهم البوتات**؛ وغرفة بلاعبَين وبوت
/// ثلاثةٌ في اللعب، فالخيار يجب أن يظهر لها.
int dominoParticipantCount({required Room room}) {
  final humans = room.members
      .where((member) => !member.isBot && !member.isListener)
      .length;
  final bots = _client(room).bots.length;
  return humans + bots;
}

/// أيقونة الغرفة في قائمة الإنشاء والانضمام.
///
/// **ثابت Icons. إلزامي:** Flutter يقصّ خطّ الأيقونات في بناء الإصدار،
/// وقيمة غير ثابتة تُفشل البناء برسالة «cannot tree shake icons fonts».
IconData roomIcon() => Icons.view_module_outlined;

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
void disposeForRoom({required String roomId}) =>
    GameLiveClient.disposeForRoom(roomId);

/// نصّ الإعلان وصوته لحدثٍ ما. **إلزامي.**
///
/// **وهذه الوحدة لا تُعلن أحداث اللعب.** اللوحة وحدها تنطقها عبر
/// `GameAnnouncer` — وهو ينطق بقارئ الشاشة **وبدونه**، بينما القناة هنا
/// (`Accessibility.announce`) لا تنطق إلا بقارئ شاشة. فلو أعلن الاثنان لسمع
/// مستخدم قارئ الشاشة كل حدث مرتين: مرة من الغرفة ومرة من اللوحة. وتبقى هنا
/// أحداث العضوية التي لا تعرفها اللوحة (بوت انضم أو طُرد أو حُظر).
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

/// ── كيفية اللعب ────────────────────────────────────────────────────────────

/// اعرض كيفية لعب الدومينو وقواعده. **إلزامي.**
Future<void> showGameHowToPlay({
  required BuildContext context,
  required Room room,
  required String currentUserId,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isDismissible: false,
    isScrollControlled: true,
    builder: (dialogContext) {
      final strings = AppStrings.of(dialogContext);
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  strings.text('كيفية لعب الدومينو'),
                  style: Theme.of(dialogContext).textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                for (final line in _howToPlayLines) ...[
                  Text(strings.text(line), textAlign: TextAlign.start),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(strings.text('إغلاق')),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

/// أسطر القواعد — مفاتيح معجم لا نصوصاً جاهزة، فتُترجم في موضع العرض.
const List<String> _howToPlayLines = <String>[
  'الهدف: الوصول أولاً إلى عدد النقاط المتفق عليه. الافتراضي ١٠٠، وأقل قيمة ٥ وأعلى قيمة ١٠٠٠.',
  'التوزيع: ٧ قطع لكل لاعب في غرفة الاثنين، و٩ قطع لكل لاعب في الوضع الثلاثي.',
  'البداية: ٠-٠ على الطاولة في غرفة الاثنين. وفي الوضع الثلاثي يختار المالك ٠-٠ أو دوبل عشوائي من ١-١ إلى ٦-٦.',
  'دورك: العب قطعة يطابق أحد رقمَيها أحد طرفَي الطاولة. وإن طابق الطرفين تسألك اللعبة عن الجهة.',
  'قواعد التوزيع: عند تفعيلها تسحب قطعة من المخزون إن لم توجد لديك قطعة تُلعب. وعند تعطيلها تمرّر الدور مباشرة.',
  'الجولة المقفلة: إذا لم يستطع أحد اللعب وانتهى المخزون تُقفل الجولة. فإن كان احتساب الجولة المقفلة مفعّلاً حصل صاحب أقل مجموع نقاط في يده على نقاط الجولة.',
  'النقاط: من يفرغ يده أولاً يفوز بالجولة ويحصل على مجموع نقاط قطع خصومه.',
  'الإيماءات: سحب بإصبعين للأعلى يخبرك بالدور، وبإصبعين لليسار يقرأ أرقام الطاولة، وبإصبعين للأسفل يسحب قطعة أو يمرّر الدور.',
  'الاختيار: انقر على قطعة في يدك لتلعبها. وإن قبلتها الطاولة من طرفيها ظهرت نافذة اختيار الجهة.',
];

/// ── بدء المباراة ───────────────────────────────────────────────────────────

/// اعرض إعدادات بدء الدومينو وأرسل قرار البدء إلى Worker السلطوي. **إلزامي.**
///
/// **الترتيب كما طلبه صاحب المشروع:**
/// 1. «اختيار عدد النقاط» — افتراضي ١٠٠، ونافذة صغيرة بحقل ونصّ «اكتب عدد
///    النقاط» وزرّي إلغاء وموافق.
/// 2. مفتاح «تفعيل قواعد التوزيع».
/// 3. مفتاح احتساب نقاط الجولة المقفلة.
/// 4. «خيار الوضع الثلاثي» — ولا يظهر مفعّلاً إلا بثلاثة لاعبين.
/// 5. وعند البدء بالوضع الثلاثي: «اختيار طريقة اللعب» (٠-٠ أو عشوائي).
Future<void> showGameStartGame({
  required BuildContext context,
  required Room room,
  required String currentUserId,
}) async {
  if (!room.hasGameManagementPermission(currentUserId)) return;
  final client = _client(room);
  final canUseThreePlayer = dominoParticipantCount(room: room) == 3;
  final options = await showModalBottomSheet<DominoStartOptions>(
    context: context,
    isDismissible: false,
    isScrollControlled: true,
    builder: (sheetContext) => _DominoStartSheet(
      canUseThreePlayer: canUseThreePlayer,
    ),
  );
  if (options == null) return;
  // **الشاشة قد تُغلق أثناء انتظار الورقة**، فاستعمال `context` بعدها بلا
  // فحص يعني نافذة تُفتح على شجرة أُزيلت — أو استثناء في سجلّ الإصدار.
  if (!context.mounted) return;

  var startMethod = options.startMethod;
  if (options.threePlayerMode) {
    final chosen = await _askStartMethod(context);
    if (chosen == null) return;
    startMethod = chosen;
  }
  client.startGame(
    settings: options.copyWith(startMethod: startMethod).toPayload(),
  );
}

/// نافذة «اختيار طريقة اللعب» في الوضع الثلاثي.
///
/// **ولا تُختار عن اللاعب:** الخادم يرفض `threePlayerMode` بلا طريقة بداية
/// مفهومة، والاختيار قراره — ٠-٠ تُعطي مخزوناً للسحب، والدوبل يبدأ الطاولة
/// برقم غير الصفر.
Future<String?> _askStartMethod(BuildContext context) {
  return showDialog<String>(
    context: context,
    // قارئ الشاشة ينطق «تمويه ورفضه» على حاجز قابل للرفض؛ والخروج بزرّ إلغاء.
    barrierDismissible: false,
    builder: (dialogContext) {
      final strings = AppStrings.of(dialogContext);
      return AlertDialog(
        title: Text(strings.text('اختيار طريقة اللعب')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop('zero'),
              child: Text(strings.text('البداية ٠-٠ على الطاولة')),
            ),
            const SizedBox(height: 8),
            FilledButton.tonal(
              onPressed: () => Navigator.of(dialogContext).pop('random'),
              child: Text(strings.text('بداية عشوائية بدوبل')),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(strings.text('إلغاء')),
          ),
        ],
      );
    },
  );
}

/// نافذة «اختيار عدد النقاط».
///
/// **والرفض في الحقل نفسه:** قيمة خارج ٥..١٠٠٠ تُرفض هنا ولا تُرسل، فيقرأ
/// اللاعب السبب عنده بدل أن ينتظر رفضاً من الخادم. والمدى مأخوذ من الثابتين
/// نفسيهما اللذين يفحصهما الخادم.
Future<int?> _askTargetScore(BuildContext context, int current) async {
  final strings = AppStrings.of(context);
  final controller = TextEditingController(text: '$current');
  String? errorText;
  final result = await showDialog<int>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => StatefulBuilder(
      builder: (builderContext, setLocalState) {
        void submit() {
          final parsed = int.tryParse(controller.text.trim());
          if (parsed == null || !isValidTargetScore(parsed)) {
            setLocalState(() {
              errorText = strings.text(
                'عدد النقاط يجب أن يكون بين {min} و{max}',
                {
                  'min': '$dominoMinTargetScore',
                  'max': '$dominoMaxTargetScore',
                },
              );
            });
            return;
          }
          Navigator.of(dialogContext).pop(parsed);
        }

        return AlertDialog(
          title: Text(strings.text('اختيار حد الخسارة')),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => submit(),
            decoration: InputDecoration(
              labelText: strings.text('اكتب حد الخسارة'),
              errorText: errorText,
            ),
          ),
          actions: [
            // خياران سريعان (٥٠ و١٠٠) مع إبقاء الحقل الحرّ بين ٥ و١٠٠٠.
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(50),
              child: Text(strings.text('حد الخسارة ٥٠ نقطة')),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(100),
              child: Text(strings.text('حد الخسارة ١٠٠ نقطة')),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(strings.text('إلغاء')),
            ),
            FilledButton(
              onPressed: submit,
              child: Text(strings.text('موافق')),
            ),
          ],
        );
      },
    ),
  );
  controller.dispose();
  return result;
}

/// ورقة إعدادات البدء. حالة محلية لأنها اختيارات لم تُرسل بعد.
class _DominoStartSheet extends StatefulWidget {
  const _DominoStartSheet({required this.canUseThreePlayer});

  /// هل يبلغ عدد المشاركين ثلاثة؟ «خيار الوضع الثلاثي» لا يُفعَّل بدونه.
  final bool canUseThreePlayer;

  @override
  State<_DominoStartSheet> createState() => _DominoStartSheetState();
}

class _DominoStartSheetState extends State<_DominoStartSheet> {
  DominoStartOptions _options = const DominoStartOptions();

  Future<void> _pickTargetScore() async {
    final chosen = await _askTargetScore(context, _options.targetScore);
    if (chosen == null || !mounted) return;
    setState(() => _options = _options.copyWith(targetScore: chosen));
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                strings.text('بدء اللعبة'),
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              // (١) اختيار عدد النقاط — أول ما يقابله المالك.
              FilledButton.tonal(
                onPressed: _pickTargetScore,
                child: Text(
                  strings.text('اختيار حد الخسارة: {score}', {
                    'score': '${_options.targetScore}',
                  }),
                ),
              ),
              const SizedBox(height: 8),
              // (٢) قواعد التوزيع.
              SwitchListTile(
                value: _options.drawRules,
                onChanged: (value) =>
                    setState(() => _options = _options.copyWith(drawRules: value)),
                title: Text(strings.text('تفعيل قواعد التوزيع')),
                subtitle: Text(
                  strings.text(
                    'السحب من المخزون حين لا توجد قطعة تُلعب',
                  ),
                ),
              ),
              // (٣) احتساب الجولة المقفلة.
              SwitchListTile(
                value: _options.blockScoring,
                onChanged: (value) => setState(
                  () => _options = _options.copyWith(blockScoring: value),
                ),
                title: Text(strings.text('احتساب نقاط الجولة المقفلة')),
                subtitle: Text(
                  strings.text(
                    'عند التفعيل: صاحب أقل نقاط في يده لا يُضاف عليه شيء ويُضاف على الباقين مجموع قطعهم. عند الإيقاف: تنتهي الجولة بلا نقاط.',
                  ),
                ),
              ),
              // (٤) الوضع الثلاثي — لا يُفعَّل إلا بثلاثة مشاركين.
              SwitchListTile(
                value: _options.threePlayerMode,
                onChanged: widget.canUseThreePlayer
                    ? (value) => setState(
                        () => _options = _options.copyWith(threePlayerMode: value),
                      )
                    : null,
                title: Text(strings.text('خيار الوضع الثلاثي')),
                subtitle: Text(
                  widget.canUseThreePlayer
                      ? strings.text('٩ قطع لكل لاعب، وطريقة بداية تختارها عند البدء')
                      : strings.text(
                          'يلزم ثلاثة لاعبين — بمن فيهم البوتات — لتفعيل هذا الخيار',
                        ),
                ),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(_options),
                child: Text(strings.text('بدء المباراة الآن')),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(strings.text('إلغاء')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ── خطّافات البوتات ──────────────────────────────────────────────────────

/// اعرض إضافة بوت. إلزامي عند تفعيل البوتات.
Future<void> showGameAddBot({
  required BuildContext context,
  required Room room,
  required String currentUserId,
}) async {
  // **للمالك وحده، لا لمدير المباريات.** والخادم يفرض الشرط نفسه
  // (`owner_only`)، فإظهار الزر لمدير كان يُنتج نافذة تُفتح ثم يُرفض أمرها.
  if (!room.isOwner(currentUserId)) return;
  final client = _client(room);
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

/// ── خطّافات اختيارية ────────────────────────────────────────────────────

/// أوقف المباراة نهائياً وأعِد الغرفة إلى الانتظار.
void stopGame({required Room room}) => _client(room).stopGame();

/// أوقف مؤقتاً. تُوصَّل مع `resumeGame` معاً: إيقافٌ بلا استئناف يُجمّد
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

/// تغليف عناصر التحكم في الغرفة بطبقة مخصصة.
///
/// **هوية هنا:** إيماءات الدومينو تعيش في لوحته لأنها تعرف القطع والطاولة،
/// وتغليفُ الغرفة لا يملك هذه المعرفة. فإعادة الطفل كما هو هو التصريح بأن
/// اللعبة لا تطلب طبقة خارجية — لا نسيان.
Widget wrapControls({
  required BuildContext context,
  required Room room,
  required String currentUserId,
  required Widget child,
}) => child;
