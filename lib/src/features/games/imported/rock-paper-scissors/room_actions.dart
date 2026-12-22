// ignore_for_file: deprecated_member_use
import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:gameplanet/src/core/accessibility/accessibility.dart';
import 'package:gameplanet/src/core/audio/audio_feedback_service.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/shared/models/room.dart';

import '../imported_game_integration.dart';
import 'game_live_client.dart';

/// أيقونة الغرفة في قائمة الإنشاء والانضمام.
///
/// **ثابت `Icons.` إلزامي:** Flutter يقصّ خطّ الأيقونات في بناء الإصدار،
/// وقيمة غير ثابتة تُفشل البناء برسالة «cannot tree shake icons fonts».
/// لا تُبنِ `IconData` من متغيّر ولا من نصّ.
IconData roomIcon() => Icons.front_hand_outlined;

// ── خطّافات التكامل مع الغرفة المشتركة ────────────────────────────────────
//
// الشاشة المشتركة لا تعرف حجر ورقة مقص. تسأل هذا الملف عن: كيف أتصل؟ ما
// حالة المباراة؟ من لاعب فيها؟ ما أقول عند حدث؟ كيف أوقف؟ وكل جواب هنا،
// فلا يحتاج أي ملف في `features/rooms` إلى معرفة اسم اللعبة.

/// يضمن اتصال اللعبة بخادمها. تُنادى مرة واحدة لكل غرفة.
Future<void> ensureConnection({required Room room}) =>
    GameLiveClient.getForRoom(room).ensureConnected();

/// يُغلق عميل اللعبة عند مغادرة الغرفة، فينقطع الاتصال ولا يبقى مستمع معلَّق.
void disposeForRoom({required String roomId}) =>
    GameLiveClient.disposeForRoom(roomId);

/// دفق أحداث اللعبة الخام — الشاشة تشترك فيه مرة واحدة لكل غرفة.
Stream<Map<String, dynamic>> events({required Room room}) =>
    GameLiveClient.getForRoom(room).events;

/// حالة المباراة الحالية كما يراها عميل اللعبة.
String liveStatus({required Room room}) =>
    GameLiveClient.getForRoom(room).gameStatus;

/// هل هذا المستخدم لاعب في المباراة الجارية الآن؟
///
/// يُشتق من **حالة العميل** لا من قائمة الأعضاء: المالك قد يكون متفرجاً،
/// واللاعب قد يكون بوتاً. ووضع المتفرج مصدره snapshot السلطوي وحده.
bool isPlayingMatch({required Room room, required String userId}) {
  final client = GameLiveClient.getForRoom(room);
  return ImportedGameIntegration.isMatchActive(client.gameStatus) &&
      client.isPlayer(userId);
}

/// إنهاء المباراة الجارية بالكامل.
void stopGame({required Room room}) =>
    GameLiveClient.getForRoom(room).stopGame();

/// إيقاف المباراة مؤقتاً مع الحفاظ على النتيجة.
void pauseGame({required Room room}) =>
    GameLiveClient.getForRoom(room).pauseGame();

/// استئناف المباراة من نفس النتيجة.
void resumeGame({required Room room}) =>
    GameLiveClient.getForRoom(room).resumeGame();

/// البوتات الحاضرة في اللعبة الآن (غير المحظورة).
///
/// **لا نبني هنا نصّاً للعرض:** `displayName` يأتي من الخادم بلغة الطالب
/// (الخادم يختار الاسم من كتالوج اللغات نفسه)، فلا يظهر بوت عربي للاعب
/// الإنجليزي.
List<Map<String, dynamic>> botParticipants({required Room room}) =>
    GameLiveClient.getForRoom(room).botParticipants;

/// نصّ الإعلان وصوته لأي حدث يرسله خادم اللعبة.
///
/// **لماذا هنا لا في الشاشة؟** لأن هذه نصوص اللعبة ورسائل أخطائها؛ لو بقيت
/// في `features/rooms` لاحتاجت الشاشة المشتركة أن تعرف اسم كل لعبة ورسائلها.
/// الشاشة تسأل هذه الدالة *ماذا أقول*، وتتولّى هي *كيف* (العزف والإعلان
/// وحالة `mounted`) لأنها تملك دورة الحياة.
///
/// وترتيب الفحوص مقصود: `bot_removed` قبل `bot_room_banned` لا يهم لأن
/// المفاتيح منفصلة، لكن `error` آخراً لأن رسالته هي التمييز الوحيد.
ImportedGameAnnouncement? announcementFor({
  required BuildContext context,
  required Map<String, dynamic> event,
}) {
  final strings = AppStrings.of(context);
  final type = event['type'] as String?;

  if (type == 'bot_added') {
    final bot = event['bot'];
    final name = bot is Map ? (bot['displayName'] ?? bot['name'] ?? '') : '';
    return ImportedGameAnnouncement(
      sound: AppSound.roomMemberJoined,
      text: name.toString().isNotEmpty
          ? strings.text('تمت إضافة البوت {name} إلى الغرفة.', {'name': name})
          : strings.text('تمت إضافة بوت إلى الغرفة.'),
    );
  }
  if (type == 'bot_removed' || type == 'bot_kicked') {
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
    final outgoing = event['outgoingPlayerName'] as String? ?? '';
    final incoming = event['incomingPlayerName'] as String? ?? '';
    return ImportedGameAnnouncement(
      sound: AppSound.roomMemberJoined,
      text: strings.text('تم استبدال اللاعب {outgoing} بالعضو {incoming}.', {
        'outgoing': outgoing,
        'incoming': incoming,
      }),
    );
  }
  if (type != 'error') {
    return null;
  }
  final message = event['message'] as String? ?? '';
  // **كل رمز يرسله الخادم على أوامر الغرفة له نصّ.** كانت هنا خمسة رموز
  // فقط، و`match_full` منها **ميت**: الخادم لا يرسله أبداً. وكانت أحد عشر
  // حالة تُبلَع بلا كلمة — ومنها أوامر البوتات: يضغط المالك «طرد البوت» أو
  // «حظر البوت» فلا يحدث شيء ولا يُسمع سبب.
  return switch (message) {
    'only_owner_can_add_bot' => ImportedGameAnnouncement(
      text: strings.text('فقط مالك الغرفة يمكنه إضافة بوت.'),
    ),
    'bot_is_banned' => ImportedGameAnnouncement(
      text: strings.text('هذا البوت محظور من الغرفة.'),
    ),
    'only_owner_can_start' => ImportedGameAnnouncement(
      text: strings.text('فقط مالك الغرفة يمكنه بدء المباراة.'),
    ),
    'cannot_start_with_less_than_two_players' => ImportedGameAnnouncement(
      text: strings.text('في انتظار اللاعب الثاني أو إضافة بوت لبدء اللعبة.'),
    ),
    'cannot_start_without_four_players' => ImportedGameAnnouncement(
      text: strings.text('وضع الفرق 2 ضد 2 يحتاج أربعة مشاركين.'),
    ),
    'invalid_team_setup' => ImportedGameAnnouncement(
      text: strings.text('تشكيل الفريق غير صالح؛ راجع اللاعبين والمتفرجين.'),
    ),
    'match_already_finished' => ImportedGameAnnouncement(
      text: strings.text('انتهت المباراة بالفعل.'),
    ),
    'cannot_add_bot_during_match' => ImportedGameAnnouncement(
      text: strings.text('لا يمكن إضافة بوت والمباراة جارية.'),
    ),
    'no_bot_present' => ImportedGameAnnouncement(
      text: strings.text('لا يوجد بوت في الغرفة.'),
    ),
    'only_owner_can_remove_bot' => ImportedGameAnnouncement(
      text: strings.text('فقط مالك الغرفة يمكنه طرد البوت.'),
    ),
    'only_owner_can_ban_bot' => ImportedGameAnnouncement(
      text: strings.text('فقط مالك الغرفة يمكنه حظر البوت.'),
    ),
    'only_owner_can_unban_bot' => ImportedGameAnnouncement(
      text: strings.text('فقط مالك الغرفة يمكنه فك حظر البوت.'),
    ),
    'only_owner_can_replace' => ImportedGameAnnouncement(
      text: strings.text('فقط مالك الغرفة يمكنه استبدال لاعب.'),
    ),
    'outgoing_player_not_in_match' => ImportedGameAnnouncement(
      text: strings.text('اللاعب المراد استبداله ليس في المباراة.'),
    ),
    'incoming_player_already_active' => ImportedGameAnnouncement(
      text: strings.text('اللاعب البديل مشارك بالفعل في المباراة.'),
    ),
    _ => null,
  };
}

/// قائمة اللاعبين النشطين في مباراة حجر ورقة مقص.
Set<String> activePlayerIds({required Room room}) {
  final client = GameLiveClient.getForRoom(room);
  if (client.players.isNotEmpty) {
    return client.players
        .where((p) => p['isBot'] != true && p['id'] != null)
        .map((p) => p['id'].toString())
        .toSet();
  }
  return room.members
      .where((m) => m.role != RoomMemberRole.listener)
      .map((m) => m.userId)
      .take(2)
      .toSet();
}

/// استبدال لاعب نشط بآخر متواجد في الغرفة عبر الخادم السلطوي.
Future<void> replacePlayer({
  required Room room,
  required String outgoingPlayerId,
  required String incomingPlayerId,
  required String incomingPlayerName,
}) async {
  final client = GameLiveClient.getForRoom(room);
  await client.ensureConnected();
  client.replacePlayer(
    outgoingPlayerId: outgoingPlayerId,
    incomingPlayerId: incomingPlayerId,
    incomingPlayerName: incomingPlayerName,
  );
}

/// قائمة البوتات المحظورة في اللعبة.
List<Map<String, dynamic>> bannedBots({required Room room}) =>
    GameLiveClient.getForRoom(room).bannedBots;

/// حظر بوت من الغرفة عبر الخادم السلطوي.
void banBot({required Room room, required String botId}) =>
    GameLiveClient.getForRoom(room).banBot(botId);

/// إلغاء حظر بوت من الغرفة عبر الخادم السلطوي.
void unbanBot({required Room room, required String botId}) =>
    GameLiveClient.getForRoom(room).unbanBot(botId);

/// طرد بوت محدد من الغرفة.
void kickBot({required Room room, required String botId}) =>
    GameLiveClient.getForRoom(room).removeBot(botId: botId);

/// معالجة إزالة أو خروج أو حظر لاعب في الغرفة وإبلاغ الخادم السلطوي.
void handleMemberRemoved({required Room room, required String memberId}) =>
    GameLiveClient.getForRoom(room).handleMemberRemoved(memberId);

/// معالجة خروج اللاعب الطوعي من الغرفة وإبلاغ الخادم لإحلال بوت مكانه أثناء المباراة.
void handleVoluntaryLeave({required Room room, required String memberId}) =>
    GameLiveClient.getForRoom(room).handleMemberRemoved(
      memberId,
      voluntaryLeave: true,
    );

/// تعيين وضع المتفرج للاعب أو إلغاؤه في الخادم السلطوي.
void setMemberSpectator({
  required Room room,
  required String memberId,
  required bool isSpectator,
}) =>
    GameLiveClient.getForRoom(room).setMemberSpectator(memberId, isSpectator);

/// نقل ملكية الغرفة للمالك الجديد في الجلسة السلطوية المباشرة.
void transferOwnership({required Room room, required String newOwnerId}) =>
    GameLiveClient.getForRoom(room).transferOwnership(newOwnerId);

/// نافذة توضيح كيفية اللعب والقواعد وإيماءات المكفوفين.
Future<void> showGameHowToPlay({
  required BuildContext context,
  required Room room,
  required String currentUserId,
}) async {
  final strings = AppStrings.of(context);
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return AlertDialog(
        title: Text(strings.text('كيفية لعب حجر ورقة مقص')),
        content: SingleChildScrollView(
          child: Text(
            strings.text(
              'فكرة اللعبة والبدء:\n'
              'مواجهة حماسية بنظام 1 ضد 1 (أو ضد بوت عادي أو صعب) أو 2 ضد 2 تلقائياً عند وجود 4 مشاركين نشطين. يختار المالك نقاط الفوز المطلوبة قبل البدء (1 للموت المفاجئ، 3، 5 قياسي، أو 10 للتحدي الماراثوني)، ويستطيع الأعضاء الإضافيون متابعة الصوت والتعليقات كمتفرجين.\n\n'
              'قواعد الجولة والمؤقت والانقطاع:\n'
              'مدة كل جولة 10 ثوانٍ فقط لاختيار حركتك: الحجر يهزم المقص، والمقص يهزم الورقة، والورقة تهزم الحجر.\n'
              'التعادل لا يمنح نقاطاً وتُعاد الجولة فوراً. وإن لم تختر قبل انتهاء 10 ثوانٍ، يختار الخادم لك حركة عشوائية تلقائياً.\n'
              'إذا تجاهل الجميع 3 جولات متتالية تتوقف المباراة تلقائياً، وعند انقطاع لاعب ينتظره الخادم 25 ثانية مع تجميد المؤقت، كما يمكن للمالك الإيقاف المؤقت أو الاستبدال في أي وقت.\n\n'
              'وضع الفرق 2 ضد 2 والحرب النفسية:\n'
              'يلعب أربعة مشاركين في فريقين بمبارزتين متوازيتين في كل جولة: الفوز بمبارزتك يمنح نقطة لفريقك، والتعادل لا يمنح شيئاً، وانتهاء الوقت يُخسر صاحبه مبارزته فقط دون الإضرار بزميله.\n'
              'إذا اختار الزميلان نفس الحركة يُعلن «تزامن!»، وإذا بلغ الفريقان هدف الفوز معاً تبدأ جولة ذهبية يحسمها أول فريق يحرز نقطة.\n'
              'الغرفة الصوتية مفتوحة أثناء اللعب: الخداع وقراءة خصمك صوتياً جزء مشروع من اللعب حتى لحظة الكشف.\n\n'
              'الاختصارات والإيماءات:\n'
              'اختيار الحركة: اضغط زر حجر أو ورقة أو مقص خلال مهلة 10 ثوانٍ.\n'
              'إيماءات قراءة الحالة (تعمل بإصبع واحد عند إيقاف قارئ الشاشة، وبإصبعين عند تشغيل TalkBack / VoiceOver):\n'
              '• السحب لليمين أو للأعلى: سماع نتيجة المباراة الحالية بالأرقام وهدف الفوز.\n'
              '• السحب لليسار: سماع رقم الجولة الحالية والجولات المتبقية.\n'
              '• السحب للأسفل: أثناء الاختيار يسمع الوقت المتبقي واختيارك، وبعد حسم الجولة يسمع تفاصيل الجولة السابقة ومن فاز بها.\n'
              '• للوحة المفاتيح الخارجية: اضغط 1 أو R للحجر، و2 أو P للورقة، و3 أو S للمقص؛ واستعمل السهم الأيمن أو الأعلى للنتيجة، والسهم الأيسر للجولة، والسهم الأسفل لحالة الجولة أو نتيجتها السابقة.',
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(strings.text('حسناً، فهمت')),
          ),
        ],
      );
    },
  );
}

/// نافذة بدء المباراة واختيار عدد نقاط الفوز المطلوبة.
///
/// مع أربعة مشاركين فعليين (غير متفرجين) يتحول الوضع تلقائياً إلى 2 ضد 2:
/// يختار المالك زميله والاثنان المتبقيان يشكلان الفريق الثاني. مع اثنين يبقى
/// الوضع الفردي 1 ضد 1 كما هو دون أي تغيير في البروتوكول.
Future<void> showGameStartGame({
  required BuildContext context,
  required Room room,
  required String currentUserId,
}) async {
  final strings = AppStrings.of(context);
  if (!room.hasGameManagementPermission(currentUserId)) {
    final message = strings.text('بدء اللعبة متاح لمالك الغرفة أو مدير المباريات فقط.');
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      Accessibility.announce(context, message);
    }
    return;
  }
  final client = GameLiveClient.getForRoom(room);
  if (!await _connectOrAnnounce(
    context: context,
    client: client,
    strings: strings,
  )) {
    return;
  }
  if (!context.mounted) return;

  final humanMembers = room.members.where((m) => !m.isListener).toList();
  final sortedHumans = List<RoomMember>.from(humanMembers)
    ..sort((a, b) {
      if (a.userId == room.ownerId || a.userId == currentUserId) return -1;
      if (b.userId == room.ownerId || b.userId == currentUserId) return 1;
      return 0;
    });

  // جمع البوتات من client.players (يُحدَّث عند كل bot_added) أو من botParticipant
  // كاحتياط لحالة عدم وصول snapshot بعد. في وضع الفريق 2v2 يمكن وجود 3 بوتات.
  final botsFromPlayers = client.players.where((p) => p['isBot'] == true).toList();
  final lobbyBots = botsFromPlayers.isNotEmpty
      ? botsFromPlayers
      : (client.botParticipant != null ? [client.botParticipant!] : <Map<String, dynamic>>[]);
  final participantCount = sortedHumans.length + lobbyBots.length;

  if (participantCount < 2) {
    final message = strings.text('في انتظار اللاعب الثاني أو إضافة بوت لبدء اللعبة.');
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      Accessibility.announce(context, message);
    }
    return;
  }

  if (participantCount == 3) {
    final message = strings.text(
      'أضف بوتاً ليصبح العدد أربعة فيلعب الجميع 2 ضد 2، أو حوّل لاعباً إلى متفرج لتبقى المباراة 1 ضد 1.',
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      Accessibility.announce(context, message);
    }
    return;
  }

  if (participantCount > 4) {
    final message = strings.text(
      'عدد اللاعبين الفعالين أكبر من أربعة: حوّل الزائد إلى متفرج قبل بدء المباراة.',
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      Accessibility.announce(context, message);
    }
    return;
  }

  final targetScore = await _promptRpsTargetScore(context, strings);
  if (targetScore == null || !context.mounted) return;

  if (participantCount == 4) {
    await _startTeamMatch(
      context: context,
      room: room,
      currentUserId: currentUserId,
      targetScore: targetScore,
      sortedHumans: sortedHumans,
      lobbyBots: lobbyBots,
    );
    return;
  }

  // participantCount == 2: الوضع الفردي 1 ضد 1 (السلوك الحالي).
  await _startIndividualMatch(
    context: context,
    room: room,
    currentUserId: currentUserId,
    targetScore: targetScore,
    sortedHumans: sortedHumans,
    lobbyBots: lobbyBots,
  );
}

Future<int?> _promptRpsTargetScore(BuildContext context, AppStrings strings) async {
  int selectedScore = 5;
  final confirmed = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(strings.text('بدء مباراة حجر ورقة مقص')),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(strings.text('اختر عدد نقاط الفوز في المباراة:')),
                const SizedBox(height: 12),
                RadioListTile<int>(
                  value: 1,
                  groupValue: selectedScore,
                  title: Text(strings.text('1 نقطة (الموت المفاجئ)')),
                  onChanged: (val) => setDialogState(() => selectedScore = val ?? 1),
                ),
                RadioListTile<int>(
                  value: 3,
                  groupValue: selectedScore,
                  title: Text(strings.text('3 نقاط')),
                  onChanged: (val) => setDialogState(() => selectedScore = val ?? 3),
                ),
                RadioListTile<int>(
                  value: 5,
                  groupValue: selectedScore,
                  title: Text(strings.text('5 نقاط (الوضع التنافسي القياسي)')),
                  onChanged: (val) => setDialogState(() => selectedScore = val ?? 5),
                ),
                RadioListTile<int>(
                  value: 10,
                  groupValue: selectedScore,
                  title: Text(strings.text('10 نقاط (التحدي الماراثوني)')),
                  onChanged: (val) => setDialogState(() => selectedScore = val ?? 10),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(strings.text('إلغاء')),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(strings.text('بدء المباراة')),
              ),
            ],
          );
        },
      );
    },
  );
  return confirmed == true ? selectedScore : null;
}

Future<void> _startIndividualMatch({
  required BuildContext context,
  required Room room,
  required String currentUserId,
  required int targetScore,
  required List<RoomMember> sortedHumans,
  required List<Map<String, dynamic>> lobbyBots,
}) async {
  final strings = AppStrings.of(context);
  final client = GameLiveClient.getForRoom(room);
  final effectiveBot = sortedHumans.length < 2 ? lobbyBots.firstOrNull : null;

  try {
    await client.ensureConnected();
    final playersPayload = <Map<String, dynamic>>[
      if (sortedHumans.isNotEmpty)
        {
          'id': sortedHumans[0].userId,
          'name': sortedHumans[0].displayName,
          'isBot': false,
          'score': 0,
        },
      if (sortedHumans.length >= 2)
        {
          'id': sortedHumans[1].userId,
          'name': sortedHumans[1].displayName,
          'isBot': false,
          'score': 0,
        }
      else if (effectiveBot != null)
        {
          'id': (effectiveBot['id'] ?? 'bot_champion').toString(),
          'name': (effectiveBot['name'] ??
                  effectiveBot['displayName'] ??
                  strings.text('البوت'))
              .toString(),
          'isBot': true,
          'botDifficulty': (effectiveBot['botDifficulty'] ?? 'normal').toString(),
          'score': 0,
        },
    ];
    await client.startGame(targetScore: targetScore, players: playersPayload);
  } catch (_) {
    if (context.mounted) {
      final errorMsg = strings.text('تعذر بدء اللعبة، يرجى المحاولة مرة أخرى.');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMsg)));
      Accessibility.announce(context, errorMsg);
    }
  }
}

Future<void> _startTeamMatch({
  required BuildContext context,
  required Room room,
  required String currentUserId,
  required int targetScore,
  required List<RoomMember> sortedHumans,
  required List<Map<String, dynamic>> lobbyBots,
}) async {
  final strings = AppStrings.of(context);
  final client = GameLiveClient.getForRoom(room);

  final owner = sortedHumans.where((m) => m.userId == currentUserId).firstOrNull ??
      sortedHumans.first;

  // المشاركون الأربعة مجتمعين (بشر + بوتات) بصيغة موحّدة للاختيار والدفع.
  final participants = <Map<String, dynamic>>[
    for (final h in sortedHumans)
      {'id': h.userId, 'name': h.displayName, 'isBot': false, 'botDifficulty': 'normal'},
    for (final b in lobbyBots)
      {
        'id': (b['id'] ?? 'bot_champion').toString(),
        'name':
            (b['name'] ?? b['displayName'] ?? strings.text('البوت')).toString(),
        'isBot': true,
        'botDifficulty': (b['botDifficulty'] ?? 'normal').toString(),
      },
  ];

  final candidates = participants.where((p) => p['id'] != owner.userId).toList();
  final teammateId = await _promptRpsTeammate(context, strings, candidates);
  if (teammateId == null || !context.mounted) return;

  final teammate = candidates.firstWhere((c) => c['id'] == teammateId);
  final opponents = candidates.where((c) => c['id'] != teammateId).toList();

  final playersPayload = <Map<String, dynamic>>[
    {'id': owner.userId, 'name': owner.displayName, 'isBot': false, 'score': 0},
    {
      'id': teammate['id'],
      'name': teammate['name'],
      'isBot': teammate['isBot'],
      'botDifficulty': teammate['botDifficulty'],
      'score': 0,
    },
    for (final o in opponents)
      {
        'id': o['id'],
        'name': o['name'],
        'isBot': o['isBot'],
        'botDifficulty': o['botDifficulty'],
        'score': 0,
      },
  ];

  try {
    await client.ensureConnected();
    await client.startGame(
      targetScore: targetScore,
      players: playersPayload,
      teamMode: 'teams',
      teammateId: teammateId,
    );
  } catch (_) {
    if (context.mounted) {
      final errorMsg = strings.text('تعذر بدء اللعبة، يرجى المحاولة مرة أخرى.');
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMsg)));
      Accessibility.announce(context, errorMsg);
    }
  }
}

Future<String?> _promptRpsTeammate(
  BuildContext context,
  AppStrings strings,
  List<Map<String, dynamic>> candidates,
) async {
  String? selectedId;
  final confirmed = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(strings.text('اختر زميلك في الفريق')),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(strings.text('اختر زميلك من اللاعبين الثلاثة الآخرين:')),
                const SizedBox(height: 12),
                for (final candidate in candidates)
                  RadioListTile<String>(
                    value: (candidate['id'] ?? '').toString(),
                    groupValue: selectedId,
                    title: Text(
                      (candidate['name'] ?? strings.text('لاعب')).toString() +
                          (candidate['isBot'] == true
                              ? ' (${strings.text('بوت')})'
                              : ''),
                    ),
                    onChanged: (val) => setDialogState(() => selectedId = val),
                  ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(strings.text('إلغاء')),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(strings.text('تشكيل الفريق')),
              ),
            ],
          );
        },
      );
    },
  );
  return confirmed == true ? selectedId : null;
}

/// نافذة إضافة بوت واختيار مستوى الصعوبة (عادي أو صعب).
Future<void> showGameAddBot({
  required BuildContext context,
  required Room room,
  required String currentUserId,
}) async {
  final strings = AppStrings.of(context);
  final client = GameLiveClient.getForRoom(room);
  if (!await _connectOrAnnounce(
    context: context,
    client: client,
    strings: strings,
  )) {
    return;
  }

  if (!context.mounted) return;

  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return AlertDialog(
        title: Text(strings.text('اختيار البوت')),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              client.addBot(
                difficulty: 'normal',
                languageCode: Localizations.localeOf(context).languageCode,
              );
            },
            child: Text(strings.text('عادي')),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              client.addBot(
                difficulty: 'hard',
                languageCode: Localizations.localeOf(context).languageCode,
              );
            },
            child: Text(strings.text('صعب')),
          ),
        ],
      );
    },
  );
}

/// يفتح اتصال اللعبة، أو يُعلن سبب فشله ويعيد `false`.
///
/// **ولماذا لا يُترك الخطأ يرمي؟** لأن الغرفة تنادي `showAddBot` و
/// `showStartGame` بـ`await` داخل معالج لمس، فرمي استثناء يُغلق المسار بلا
/// كلمة: يرى المالك «إضافة بوت» لا تفعل شيئاً و«بدء اللعبة» لا يفتح أصلاً.
/// وهذا هو **بالضبط** صنف العطل الذي سبّبه جمود `ensureConnected` في لعبة
/// أخرى — فلا نُبقيه ممكناً هنا ولو تغيّر سببه: كل فشل اتصال يجب أن يُسمَع.
Future<bool> _connectOrAnnounce({
  required BuildContext context,
  required GameLiveClient client,
  required AppStrings strings,
}) async {
  try {
    await client.ensureConnected();
    return true;
  } catch (_) {
    if (context.mounted) {
      Accessibility.announce(
        context,
        strings.text(
          'لم يكتمل اتصال اللعبة. افتح لوحة اللعبة ثم حاول مرة أخرى.',
        ),
      );
    }
    return false;
  }
}

/// تغليف عناصر التحكم في الغرفة.
Widget wrapControls({
  required BuildContext context,
  required Room room,
  required String currentUserId,
  required Widget child,
}) => child;
