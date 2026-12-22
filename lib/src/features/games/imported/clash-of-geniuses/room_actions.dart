// ignore_for_file: deprecated_member_use

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:gameplanet/src/core/accessibility/accessibility.dart';
import 'package:gameplanet/src/core/audio/audio_feedback_service.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/features/games/imported/imported_game_integration.dart';
import 'package:gameplanet/src/shared/models/room.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'categories.dart';
import 'cog_error_messages.dart';
import 'game_live_client.dart';

GameLiveClient _client(Room room) => GameLiveClient.getForRoom(room);

IconData roomIcon() => Icons.psychology_outlined;

Future<void> ensureConnection({required Room room}) =>
    _client(room).ensureConnected();

Stream<Map<String, dynamic>> events({required Room room}) =>
    _client(room).events;

String liveStatus({required Room room}) => _client(room).gameStatus;

bool isPlayingMatch({required Room room, required String userId}) =>
    _client(room).isPlayer(userId);

Set<String> activePlayerIds({required Room room}) => _client(room).playerIds;

void disposeForRoom({required String roomId}) =>
    GameLiveClient.disposeForRoom(roomId);

ImportedGameAnnouncement? announcementFor({
  required BuildContext context,
  required Map<String, dynamic> event,
}) {
  final strings = AppStrings.of(context);
  final type = (event['type'] ?? event['name']) as String?;

  if (type == 'game_started') {
    return ImportedGameAnnouncement(
      text: strings.text('بدأت اللعبة'),
      sound: AppSound.gameStarted,
    );
  }
  if (type == 'game_paused') {
    return ImportedGameAnnouncement(
      text: strings.text('تم إيقاف اللعبة مؤقتاً.'),
    );
  }
  if (type == 'game_resumed') {
    return ImportedGameAnnouncement(text: strings.text('تم استئناف اللعبة.'));
  }
  if (type == 'game_stopped') {
    return ImportedGameAnnouncement(text: strings.text('تم إيقاف اللعبة.'));
  }
  if (type == 'bot_added' || type == 'botAdded') {
    final diff = event['difficulty'] as String? ?? 'normal';
    return ImportedGameAnnouncement(
      text: diff == 'hard'
          ? strings.text('تمت إضافة بوت صعب.')
          : strings.text('تمت إضافة بوت عادي.'),
      sound: AppSound.roomMemberJoined,
    );
  }
  if (type == 'bot_removed' || type == 'botRemoved' || type == 'bot_kicked') {
    return ImportedGameAnnouncement(
      text: strings.text('تم طرد البوت.'),
      sound: AppSound.roomMemberKicked,
    );
  }
  if (type == 'bot_room_banned' ||
      type == 'botRoomBanned' ||
      type == 'bot_banned') {
    return ImportedGameAnnouncement(
      text: strings.text('تم حظر البوت من هذه الغرفة.'),
      sound: AppSound.roomMemberBanned,
    );
  }
  if (type == 'bot_room_unbanned' || type == 'botRoomUnbanned') {
    return ImportedGameAnnouncement(
      text: strings.text('تم فك حظر البوت من هذه الغرفة.'),
    );
  }
  if (type == 'player_replaced' || type == 'playerReplaced') {
    final oldName = event['outgoingPlayerName'] as String? ?? '';
    final newName = event['incomingPlayerName'] as String? ?? '';
    return ImportedGameAnnouncement(
      text: strings.text('تم استبدال اللاعب {oldName} باللاعب {newName}.', {
        'oldName': oldName,
        'newName': newName,
      }),
    );
  }
  if (type == 'error') {
    final code = event['message'] as String? ?? '';
    // التعيين في `cog_error_messages.dart` وحده — كان مكرّرًا هنا وفي
    // `game_panel.dart` بنصوص مختلفة، فيسمع اللاعب نصًّا أو آخر حسب المسار.
    return ImportedGameAnnouncement(text: cogErrorText(strings, code));
  }
  return null;
}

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

Future<void> showGameHowToPlay({
  required BuildContext context,
  required Room room,
  required String currentUserId,
}) async {
  final strings = AppStrings.of(context);
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => AlertDialog(
      title: Text(strings.text('كيفية لعب اللعبة')),
      content: SingleChildScrollView(
        child: Text(
          // **النصّ يطابق الكود الآن.** كان يقول «اختر إجابتك بسرعة للحصول على
          // نقطة» — وهي قاعدة غير موجودة في اللعبة إطلاقًا: الإجابة الصحيحة لا
          // تضيف شيئًا، والخطأ يخصم نقطة، والصفر يُقصي. فكان اللاعب الكفيف
          // يسمع «إجابتك صحيحة!» ولا يتغيّر رصيده فيظنّ اللعبة معطوبة. والنصّ
          // الجديد يشرح نظام «نقاط البقاء» والإقصاء كما يعملان فعلًا.
          strings.text(
            'قواعد صراع العباقرة:\n\n'
            '1. اللاعبون والمجالات: تتسع المباراة من 2 إلى 4 متسابقين (بما في ذلك البوتات)، ويختار المالك المجال قبل البدء: المالية الشخصية والاستثمار، أو تحدي اللغات (بالعربية أو الإنجليزية أو الفرنسية أو الإسبانية)، أو علم النفس والعلوم السلوكية (شامل أو أحد مساراته الثمانية)، أو الذكاء الاصطناعي والحاسوب.\n'
            '2. مهلة القراءة والإجابة: عند ظهور كل سؤال تُمنح 5 ثوانٍ أولاً لقراءة السؤال فقط قبل فتح الخيارات، ثم يبدأ مؤقت الإجابة المختار (15 أو 20 ثانية)، وتُقرأ الأسئلة والنتائج تلقائياً عبر الصوت الداخلي أو قارئ الشاشة.\n'
            '3. تتناسب أرواح البقاء مع عدد الأسئلة: 10 جولات (4 أرواح) · 15 جولة (5 أرواح) · 20 جولة (6 أرواح) · 25 جولة (7 أرواح) · 30 جولة (8 أرواح).\n'
            '4. الاحتساب والإقصاء: الإجابة الصحيحة تحافظ على أرواحك دون زيادة أو نقصان، بينما الإجابة الخاطئة أو انتهاء الوقت تخصم روحاً واحدة، ومن يصل رصيده إلى صفر يُقصى نهائياً.\n'
            '5. سلسلة العودة: خلال الجولات المحددة فقط، إذا أجاب لاعب أو فريق ناقص الأرواح 4 إجابات صحيحة متتالية يستعيد روحاً واحدة بحد أقصى رصيد البداية، والمُقصى لا يعود.\n'
            '6. جولات الحسم (لا تعادل): إذا انتهت الجولات مع تساوٍ في الصدارة تبدأ جولات حسم متواصلة حتى يبقى فائز واحد فقط، وفيها تتوقف ميزة استعادة الأرواح.\n'
            '7. وضع الفرق 2 ضد 2 والخصوصية: عند وجود 4 متسابقين يتناوب عضوا كل فريق في مواجهات ثنائية متقاطعة بأرواح مشتركة وسلسلة عودة جماعية، وتُخفى الأسئلة والخيارات كلياً عن الزميلين المنتظرَين حتى يأتي دورهما، كما لا يرى المتفرج ولا يسمع أي سؤال أو نتيجة وتبقى له المحادثة الصوتية فقط.\n\n'
            'الاختصارات والإيماءات:\n'
            '• الإجابة على السؤال: اضغط أحد الخيارات الثلاثة فور انتهاء ثواني القراءة الخمس.\n'
            '• إيماءات التحكم الصوتية (تعمل بإصبع واحد عند إيقاف قارئ الشاشة، وبإصبعين عند تشغيل TalkBack / VoiceOver):\n'
            '• السحب لليسار: إعادة قراءة نص السؤال والخيارات الثلاثة صوتياً بالكامل.\n'
            '• السحب للأسفل: معرفة الوقت المتبقي للقراءة أو للإجابة.\n'
            '• السحب للأعلى: معرفة أرواح البقاء لجميع اللاعبين أو الفريقين وحالة سلسلة العودة.\n'
            '• السحب لليمين: معرفة رقم الجولة الحالية أو حالة جولة الحسم.\n'
            '• للوحة المفاتيح الخارجية: اضغط 1 أو 2 أو 3 لاختيار الإجابة بعد ثواني القراءة، والسهم الأيسر لإعادة قراءة السؤال والخيارات، والأسفل للوقت المتبقي، والأعلى للأرواح وسلسلة العودة، والأيمن لرقم الجولة.',
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(strings.text('إغلاق')),
        ),
      ],
    ),
  );
}

class _ClashStartSelection {
  const _ClashStartSelection({
    required this.category,
    required this.language,
    required this.rounds,
    required this.timer,
    this.teamMode = 'individual',
    this.teammateId,
  });

  final String category;
  final String language;
  final int rounds;
  final int timer;
  final String teamMode;
  final String? teammateId;
}

const Map<String, String> _clashLanguages = {
  'ar': 'العربية',
  'en': 'الإنجليزية',
  'fr': 'الفرنسية',
  'es': 'الإسبانية',
};

String _clashCategoryDisplay(
  BuildContext context,
  String catId,
  String langCode,
) {
  final strings = AppStrings.of(context);
  if (catId == 'languages') {
    final langName = _clashLanguages[langCode] ?? 'العربية';
    return strings.text('تحدي اللغات ({lang})', {
      'lang': strings.text(langName),
    });
  }
  final matched = findClashCategoryById(catId);
  if (matched != null) {
    return strings.text(matched.arabicName);
  }
  return strings.text('المالية الشخصية والاستثمار');
}

/// عدد أرواح البقاء الابتدائية المقابل لعدد الجولات المختار:
/// 10→4 · 15→5 · 20→6 · 25→7 · 30→8.
int clashStartingLivesForRounds(int rounds) {
  if (rounds <= 10) return 4;
  if (rounds <= 15) return 5;
  if (rounds <= 20) return 6;
  if (rounds <= 25) return 7;
  return 8;
}

/// يتحقّق من صلاحية عدد المتسابقين غير المتفرجين لبدء مباراة «صراع العباقرة»
/// (من 2 إلى 4 متسابقين، بما في ذلك البوتات).
String? validateClashStartContestants({
  required Room room,
  required List<Map<String, dynamic>> bots,
}) {
  final activeMembers = room.members
      .where((m) => !m.isListener)
      .toList(growable: false);
  final totalContestants = activeMembers.length + bots.length;
  if (totalContestants < 2) {
    return 'اللعبة تدعم من 2 إلى 4 لاعبين. يرجى إضافة بوت أو انتظار انضمام لاعب آخر.';
  }
  if (totalContestants > 4) {
    return 'اللعبة تدعم من 2 إلى 4 لاعبين فقط. يرجى من اللاعبين الزائدين تفعيل وضع المتفرج.';
  }
  return null;
}

Future<void> showGameStartGame({
  required BuildContext context,
  required Room room,
  required String currentUserId,
}) async {
  final strings = AppStrings.of(context);
  if (!room.hasGameManagementPermission(currentUserId)) {
    Accessibility.announce(
      context,
      strings.text('بدء اللعبة متاح لمالك الغرفة أو مدير المباريات فقط.'),
    );
    return;
  }
  final client = _client(room);
  try {
    await client.ensureConnected();
    await client.waitForSnapshot();
  } catch (_) {
    if (context.mounted) {
      Accessibility.announce(
        context,
        strings.text('فشل الاتصال بخادم اللعبة. حاول مرة أخرى.'),
      );
    }
    return;
  }
  if (!context.mounted) return;

  final contestantError = validateClashStartContestants(
    room: room,
    bots: client.botParticipants,
  );
  if (contestantError != null) {
    Accessibility.announce(context, strings.text(contestantError));
    return;
  }

  final activeMembers = room.members
      .where((m) => !m.isListener)
      .toList(growable: false);
  final bots = client.botParticipants;
  final contestantCandidates = <Map<String, dynamic>>[
    for (final m in activeMembers)
      if (m.userId != currentUserId)
        {'id': m.userId, 'name': m.displayName, 'isBot': false},
    for (final b in bots)
      if ((b['id'] ?? '').toString().isNotEmpty &&
          (b['id'] ?? '').toString() != currentUserId)
        {
          'id': (b['id'] ?? '').toString(),
          'name': (b['displayName'] ?? b['name'] ?? strings.text('البوت'))
              .toString(),
          'isBot': true,
        },
  ];
  final hasFourForTeams =
      activeMembers.length + bots.length == 4 &&
      contestantCandidates.length == 3;

  final prefs = await SharedPreferences.getInstance();
  var selectedCategory = prefs.getString('cog_category') ?? 'finance';
  if (findClashCategoryById(selectedCategory) == null) {
    selectedCategory = 'finance';
  }
  var selectedLanguage = prefs.getString('cog_language') ?? 'ar';
  if (!_clashLanguages.containsKey(selectedLanguage)) {
    selectedLanguage = 'ar';
  }
  var selectedRounds = prefs.getInt('cog_rounds') ?? 10;
  if (![10, 15, 20, 25, 30].contains(selectedRounds)) {
    selectedRounds = 10;
  }
  var selectedTimer = prefs.getInt('cog_timer') ?? 15;
  if (![15, 20].contains(selectedTimer)) {
    selectedTimer = 15;
  }
  var selectedTeamMode =
      (prefs.getString('cog_team_mode') == 'teams' && hasFourForTeams)
      ? 'teams'
      : 'individual';
  final savedTeammateId = prefs.getString('cog_teammate_id');
  String? selectedTeammateId =
      contestantCandidates.any((c) => c['id'] == savedTeammateId)
      ? savedTeammateId
      : null;

  int pageIndex = 0;

  if (!context.mounted) return;
  final selection = await Navigator.of(context).push<_ClashStartSelection>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setState) {
          Widget body;

          if (pageIndex == 1) {
            // Dynamic category selection built from activeQuizCategories
            body = Scaffold(
              appBar: AppBar(title: Text(strings.text('اختر مجال الأسئلة'))),
              body: ListView.separated(
                itemCount: activeQuizCategories.length,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (_, index) {
                  final cat = activeQuizCategories[index];
                  if (cat.id == 'languages') {
                    return ListTile(
                      title: Text(strings.text('تحدي اللغات')),
                      subtitle: Text(
                        strings.text('اللغة المختارة حالياً: {lang}', {
                          'lang': strings.text(
                            _clashLanguages[selectedLanguage] ?? 'العربية',
                          ),
                        }),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (selectedCategory == 'languages')
                            const Icon(Icons.check),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward_ios, size: 16),
                        ],
                      ),
                      onTap: () => setState(() {
                        selectedCategory = 'languages';
                        pageIndex = 2;
                      }),
                    );
                  }
                  if (cat.id == 'psychology') {
                    final activeSection = psychologyBehaviorSections.firstWhere(
                      (s) => s.id == selectedCategory,
                      orElse: () => psychologyBehaviorSections.first,
                    );
                    return ListTile(
                      title: Text(strings.text(cat.arabicName)),
                      subtitle: Text(strings.text(activeSection.arabicName)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isPsychologyCategoryId(selectedCategory))
                            const Icon(Icons.check),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_forward_ios, size: 16),
                        ],
                      ),
                      onTap: () => setState(() {
                        if (!isPsychologyCategoryId(selectedCategory)) {
                          selectedCategory = 'psychology';
                        }
                        pageIndex = 7;
                      }),
                    );
                  }
                  final label = strings.text(cat.arabicName);
                  return ListTile(
                    title: Text(label),
                    trailing: selectedCategory == cat.id
                        ? const Icon(Icons.check)
                        : null,
                    onTap: () {
                      Accessibility.announce(
                        context,
                        strings.text('تم اختيار: {option}', {'option': label}),
                      );
                      setState(() {
                        selectedCategory = cat.id;
                        pageIndex = 0;
                      });
                    },
                  );
                },
              ),
            );
          } else if (pageIndex == 2) {
            // Languages sub-selection
            body = Scaffold(
              appBar: AppBar(title: Text(strings.text('اختر لغة التحدي'))),
              bottomNavigationBar: Padding(
                padding: const EdgeInsets.all(16.0),
                child: FilledButton(
                  onPressed: () async {
                    if (selectedTeamMode == 'teams' &&
                        (selectedTeammateId == null ||
                            !contestantCandidates.any(
                              (c) => c['id'] == selectedTeammateId,
                            ))) {
                      Accessibility.announce(
                        context,
                        strings.text('يرجى اختيار زميلك في الفريق أولاً.'),
                      );
                      setState(() => pageIndex = 6);
                      return;
                    }
                    selectedCategory = 'languages';
                    await prefs.setString('cog_category', selectedCategory);
                    await prefs.setString('cog_language', selectedLanguage);
                    await prefs.setInt('cog_rounds', selectedRounds);
                    await prefs.setInt('cog_timer', selectedTimer);
                    await prefs.setString('cog_team_mode', selectedTeamMode);
                    if (selectedTeammateId != null) {
                      await prefs.setString(
                        'cog_teammate_id',
                        selectedTeammateId!,
                      );
                    }
                    if (!dialogContext.mounted) return;
                    Navigator.of(dialogContext).pop(
                      _ClashStartSelection(
                        category: selectedCategory,
                        language: selectedLanguage,
                        rounds: selectedRounds,
                        timer: selectedTimer,
                        teamMode: selectedTeamMode,
                        teammateId: selectedTeammateId,
                      ),
                    );
                  },
                  child: Text(
                    strings.text('بدء المباراة ({lang})', {
                      'lang': strings.text(
                        _clashLanguages[selectedLanguage] ?? 'العربية',
                      ),
                    }),
                  ),
                ),
              ),
              body: ListView(
                children: [
                  for (final entry in _clashLanguages.entries) ...[
                    ListTile(
                      title: Text(strings.text(entry.value)),
                      trailing:
                          (selectedCategory == 'languages' &&
                              selectedLanguage == entry.key)
                          ? const Icon(Icons.check)
                          : null,
                      onTap: () {
                        final langName =
                            _clashLanguages[entry.key] ?? entry.value;
                        Accessibility.announce(
                          context,
                          strings.text('تم اختيار: {lang}', {
                            'lang': strings.text(langName),
                          }),
                        );
                        setState(() {
                          selectedCategory = 'languages';
                          selectedLanguage = entry.key;
                          pageIndex = 0;
                        });
                      },
                    ),
                    const Divider(),
                  ],
                ],
              ),
            );
          } else if (pageIndex == 7) {
            // Behavioral psychology section selection
            body = Scaffold(
              appBar: AppBar(
                title: Text(strings.text('اختر قسم علم النفس السلوكي')),
              ),
              body: ListView.separated(
                itemCount: psychologyBehaviorSections.length,
                separatorBuilder: (_, _) => const Divider(),
                itemBuilder: (_, index) {
                  final section = psychologyBehaviorSections[index];
                  final label = strings.text(section.arabicName);
                  return ListTile(
                    title: Text(label),
                    trailing: selectedCategory == section.id
                        ? const Icon(Icons.check)
                        : null,
                    onTap: () {
                      Accessibility.announce(
                        context,
                        strings.text('تم اختيار: {option}', {'option': label}),
                      );
                      setState(() {
                        selectedCategory = section.id;
                        pageIndex = 0;
                      });
                    },
                  );
                },
              ),
            );
          } else if (pageIndex == 3) {
            // Rounds selection
            body = Scaffold(
              appBar: AppBar(title: Text(strings.text('اختر عدد الجولات'))),
              body: ListView(
                children: [
                  for (final count in const [10, 15, 20, 25, 30]) ...[
                    ListTile(
                      title: Text(
                        strings.text('{count} جولات ({lives} أرواح)', {
                          'count': count,
                          'lives': clashStartingLivesForRounds(count),
                        }),
                      ),
                      trailing: selectedRounds == count
                          ? const Icon(Icons.check)
                          : null,
                      onTap: () => setState(() {
                        selectedRounds = count;
                        pageIndex = 0;
                      }),
                    ),
                    const Divider(),
                  ],
                ],
              ),
            );
          } else if (pageIndex == 4) {
            // Timer selection
            body = Scaffold(
              appBar: AppBar(title: Text(strings.text('اختر مهلة السؤال'))),
              body: ListView(
                children: [
                  for (final sec in const [15, 20]) ...[
                    ListTile(
                      title: Text(strings.text('{sec} ثانية', {'sec': sec})),
                      trailing: selectedTimer == sec
                          ? const Icon(Icons.check)
                          : null,
                      onTap: () => setState(() {
                        selectedTimer = sec;
                        pageIndex = 0;
                      }),
                    ),
                    const Divider(),
                  ],
                ],
              ),
            );
          } else if (pageIndex == 5) {
            // Game mode selection: individual vs teams 2v2
            body = Scaffold(
              appBar: AppBar(title: Text(strings.text('نظام اللعب'))),
              body: ListView(
                children: [
                  ListTile(
                    title: Text(strings.text('فردي (كل لاعب لنفسه)')),
                    trailing: selectedTeamMode == 'individual'
                        ? const Icon(Icons.check)
                        : null,
                    onTap: () => setState(() {
                      selectedTeamMode = 'individual';
                      pageIndex = 0;
                    }),
                  ),
                  const Divider(),
                  ListTile(
                    title: Text(strings.text('فرق 2 ضد 2 بالتناوب')),
                    subtitle: Text(
                      hasFourForTeams
                          ? strings.text(
                              'مواجهات ثنائية متناوبة مع إخفاء الأسئلة عن المنتظرين',
                            )
                          : strings.text(
                              'يتطلب 4 متسابقين (لاعبين أو بوتات)',
                            ),
                    ),
                    trailing: selectedTeamMode == 'teams'
                        ? const Icon(Icons.check)
                        : null,
                    onTap: () {
                      if (!hasFourForTeams) {
                        Accessibility.announce(
                          context,
                          strings.text(
                            'وضع الفرق 2 ضد 2 يحتاج إلى 4 متسابقين (لاعبين أو بوتات).',
                          ),
                        );
                        return;
                      }
                      setState(() {
                        selectedTeamMode = 'teams';
                        pageIndex = selectedTeammateId == null ? 6 : 0;
                      });
                    },
                  ),
                ],
              ),
            );
          } else if (pageIndex == 6) {
            // Teammate selection for 2v2 teams mode
            body = Scaffold(
              appBar: AppBar(title: Text(strings.text('اختر زميلك في الفريق'))),
              body: ListView(
                children: [
                  for (final candidate in contestantCandidates) ...[
                    ListTile(
                      title: Text(
                        candidate['isBot'] == true
                            ? '${candidate['name']} (${strings.text('بوت')})'
                            : candidate['name'].toString(),
                      ),
                      trailing: selectedTeammateId == candidate['id']
                          ? const Icon(Icons.check)
                          : null,
                      onTap: () => setState(() {
                        selectedTeammateId = candidate['id'].toString();
                        pageIndex = 0;
                      }),
                    ),
                    const Divider(),
                  ],
                ],
              ),
            );
          } else {
            // Main Settings screen (pageIndex == 0)
            final selectedMateName = contestantCandidates
                .where((c) => c['id'] == selectedTeammateId)
                .map((c) => c['name'].toString())
                .firstOrNull;
            body = Scaffold(
              appBar: AppBar(
                title: Text(strings.text('إعدادات بدء صراع العباقرة')),
              ),
              bottomNavigationBar: Padding(
                padding: const EdgeInsets.all(16.0),
                child: FilledButton(
                  onPressed: () async {
                    if (selectedTeamMode == 'teams' &&
                        (selectedTeammateId == null ||
                            !contestantCandidates.any(
                              (c) => c['id'] == selectedTeammateId,
                            ))) {
                      Accessibility.announce(
                        context,
                        strings.text('يرجى اختيار زميلك في الفريق أولاً.'),
                      );
                      setState(() => pageIndex = 6);
                      return;
                    }
                    await prefs.setString('cog_category', selectedCategory);
                    await prefs.setString('cog_language', selectedLanguage);
                    await prefs.setInt('cog_rounds', selectedRounds);
                    await prefs.setInt('cog_timer', selectedTimer);
                    await prefs.setString('cog_team_mode', selectedTeamMode);
                    if (selectedTeammateId != null) {
                      await prefs.setString(
                        'cog_teammate_id',
                        selectedTeammateId!,
                      );
                    }
                    if (!dialogContext.mounted) return;
                    Navigator.of(dialogContext).pop(
                      _ClashStartSelection(
                        category: selectedCategory,
                        language: selectedLanguage,
                        rounds: selectedRounds,
                        timer: selectedTimer,
                        teamMode: selectedTeamMode,
                        teammateId: selectedTeammateId,
                      ),
                    );
                  },
                  child: Text(strings.text('بدء المباراة')),
                ),
              ),
              body: ListView(
                children: [
                  ListTile(
                    title: Text(strings.text('نظام اللعب')),
                    subtitle: Text(
                      selectedTeamMode == 'teams'
                          ? strings.text('فرق 2 ضد 2 بالتناوب')
                          : strings.text('فردي (كل لاعب لنفسه)'),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => setState(() => pageIndex = 5),
                  ),
                  if (selectedTeamMode == 'teams') ...[
                    const Divider(),
                    ListTile(
                      title: Text(strings.text('الزميل في الفريق')),
                      subtitle: Text(
                        selectedMateName ?? strings.text('اختر زميلك في الفريق'),
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () => setState(() => pageIndex = 6),
                    ),
                  ],
                  const Divider(),
                  ListTile(
                    title: Text(strings.text('مجال الأسئلة')),
                    subtitle: Text(
                      _clashCategoryDisplay(
                        ctx,
                        selectedCategory,
                        selectedLanguage,
                      ),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => setState(() => pageIndex = 1),
                  ),
                  const Divider(),
                  ListTile(
                    title: Text(strings.text('عدد الجولات ونقاط البقاء')),
                    subtitle: Text(
                      strings.text('{count} جولات ({lives} أرواح)', {
                        'count': selectedRounds,
                        'lives': clashStartingLivesForRounds(selectedRounds),
                      }),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => setState(() => pageIndex = 3),
                  ),
                  const Divider(),
                  ListTile(
                    title: Text(strings.text('مهلة السؤال')),
                    subtitle: Text(
                      strings.text('{sec} ثانية', {'sec': selectedTimer}),
                    ),
                    trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                    onTap: () => setState(() => pageIndex = 4),
                  ),
                ],
              ),
            );
          }

          return PopScope(
            canPop: pageIndex == 0,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop && pageIndex > 0) {
                setState(
                  () => pageIndex = ((pageIndex == 2 || pageIndex == 7) ? 1 : 0),
                );
              }
            },
            child: body,
          );
        },
      ),
    ),
  );

  if (selection == null || !context.mounted) return;

  client.setLanguageCode(Localizations.localeOf(context).languageCode);
  client.startGame(
    category: selection.category,
    // **لغة الأسئلة تُفرض في «تحدي اللغات» وحدها.**
    //
    // كانت تُرسل دائمًا من مفتاح عام واحد (`cog_language`). فمن اختار الفرنسية
    // لتحدي اللغات ثم رجع واختار «المالية» بقيت `targetLanguage = 'fr'` —
    // وشاشة إعدادات المالية لا تحمل أي سطر لتغييرها. والخادم يعرض بها الأسئلة
    // على الجميع (`getEffectiveQuestionLanguage`)، فيجد كل لاعب أسئلة مالية
    // بالفرنسية ولو كان جهازه عربيًّا.
    //
    // وإرسال `'ar'` يجعل الخادم يعطي **كل لاعب أسئلته بلغة جهازه**، وهو
    // السلوك الصحيح للمالية: اللغة ليست جزءًا من التحدي هناك.
    targetLanguage: selection.category == 'languages'
        ? selection.language
        : 'ar',
    questionCount: selection.rounds,
    roundDurationSeconds: selection.timer,
    teamMode: selection.teamMode,
    teammateId: selection.teammateId,
  );
}

Future<void> showGameAddBot({
  required BuildContext context,
  required Room room,
  required String currentUserId,
}) async {
  final strings = AppStrings.of(context);
  // **المالك وحده — مطابقةً للخادم.**
  // كان الشرط `hasGameManagementPermission` بينما `handleAddBot` في
  // `clash-of-geniuses/match.js` يشترط `isCallerRoomOwner`. فمدير المباريات
  // يرى الزرّ ويضغطه فيُرفض بـ`owner_only` بلا سبب ظاهر. والقاعدة نفسها في
  // «كرة الهدف» و«٩٩»: من يُدخل بوتاً يغيّر تشكيل الغرفة لا يشغّل مباراة.
  if (!room.isOwner(currentUserId)) {
    Accessibility.announce(
      context,
      strings.text('إضافة البوت متاحة لمالك الغرفة فقط.'),
    );
    return;
  }
  final client = _client(room);
  try {
    await client.ensureConnected();
  } catch (_) {
    if (context.mounted) {
      Accessibility.announce(
        context,
        strings.text('فشل الاتصال بخادم اللعبة. حاول مرة أخرى.'),
      );
    }
    return;
  }
  if (!context.mounted) return;

  final totalActive =
      room.members.where((m) => !m.isListener).length +
      client.botParticipants.length;
  if (totalActive >= 4) {
    Accessibility.announce(
      context,
      strings.text('اكتمل عدد المتسابقين في الغرفة (الحد الأقصى 4).'),
    );
    return;
  }

  final difficulty = await showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => AlertDialog(
      title: Text(strings.text('اختيار البوت')),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(strings.text('عادي')),
            onTap: () => Navigator.of(dialogContext).pop('normal'),
          ),
          ListTile(
            title: Text(strings.text('صعب')),
            onTap: () => Navigator.of(dialogContext).pop('hard'),
          ),
        ],
      ),
    ),
  );

  if (difficulty == null || !context.mounted) return;
  final langCode = Localizations.localeOf(context).languageCode;
  client.addBot(difficulty: difficulty, languageCode: langCode);
}

List<Map<String, dynamic>> botParticipants({required Room room}) =>
    _client(room).botParticipants;

List<Map<String, dynamic>> bannedBots({required Room room}) =>
    _client(room).bannedBots;

void banBot({required Room room, required String botId}) =>
    _client(room).banBot(botId);

void unbanBot({required Room room, required String botId}) =>
    _client(room).unbanBot(botId);

void kickBot({required Room room, required String botId}) =>
    _client(room).removeBot(botId: botId);

/// إزالة عضو غادر الغرفة أو طُرد منها من قائمة لاعبي المباراة.
///
/// **يُنادى من الغرفة المشتركة قبل تنفيذ الطرد** (`room_detail_dialogs.dart`:
/// زرّا «طرده من الغرفة» و«حظره من الغرفة»)، فيصل الإبلاغ إلى خادم المباراة
/// والعضو ما زال في القائمة — وهذا هو المقصود بالضبط.
///
/// **ولماذا كان هذا الخطّاف غائبًا وكان ذلك عطلاً ظاهرًا؟** لأن «حجر ورقة
/// مقص» و«جزيرة الظلام» يُسجّلانه وهذا لا. وبلا الخطّاف يبقى المطرود في
/// `state.players` حتى يُغلق عميله مقبسه، وبما أنه لن يجيب فإن شرط «أجاب
/// جميع الأحياء» لا يتحقق، فتنتهي كل جولة بمهلتها الكاملة (١٥ أو ٢٠ ثانية)
/// بدل أن تُحسم بإجابة الحاضرين. وفي لعبة تقوم على الحماس والسرعة يكون هذا
/// أسوأ ما يصيبها.
///
/// وإغلاق المقبس وحده لا يكفي بديلًا: من غادر يُغلق مقبسه فورًا، أما المطرود
/// فمقبسه يبقى حتى يقرّر عميله أن يغلق — وقد يتأخّر.
void handleMemberRemoved({required Room room, required String memberId}) =>
    _client(room).removePlayer(memberId);

void handleVoluntaryLeave({required Room room, required String memberId}) =>
    _client(room).removePlayer(memberId, voluntaryLeave: true);

/// **وضع المتفرج** — يُبلَّغ الخادم لأن القائمة عنده هي مصدر الحقيقة.
///
/// كانت اللعبة بلا هذا الخطّاف، و`ImportedGamesRegistry` لا تُسجّله لها:
/// فتبديل الوضع يقع في الواجهة وحدها، ويبقى العضو لاعباً في `state.players`
/// (أو غائباً عنها وهو يريد اللعب) حتى نهاية المباراة.
void setMemberSpectator({
  required Room room,
  required String memberId,
  required bool isSpectator,
}) => _client(room).setSpectator(playerId: memberId, isSpectator: isSpectator);

/// **نقل الملكية** — الملكية في كائن اللعبة تُقرأ من `state.ownerId` أولاً.
///
/// فبلا هذا الإبلاغ يبقى المالك القديم يُمرّر أوامر الإدارة بعد أن نقل
/// ملكية الغرفة فعلاً.
void transferOwnership({required Room room, required String newOwnerId}) =>
    _client(room).transferOwnership(newOwnerId: newOwnerId);

void stopGame({required Room room}) => _client(room).stopGame();

void pauseGame({required Room room}) => _client(room).pauseGame();

void resumeGame({required Room room}) => _client(room).resumeGame();
