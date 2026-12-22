// ignore_for_file: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/rooms/room_log_logic.dart';
import '../../../core/theme/gameplanet_tokens.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';
import '../data/firestore_rooms_repository.dart';
import '../../../core/accessibility/modal_accessibility.dart';

/// سجل الغرفة — شاشة تُفتح بـ`push` من نافذة «من في الغرفة».
///
/// **ثمّتان بصريتان بُنيتا على قيدين حقيقيين:**
///
/// ١. **التبويبات في نافذة داخلية لا في شريط أعلى.** سبعة تبويبات في شريط
///    علوي على هاتف تعني عرضاً منزلقاً لا يعرف مستخدم قارئ الشاشة أين انتهى
///    ولا كم تبقّى؛ ونافذة الاختيارات تُعطي كل تبويب سطراً كاملاً يُنطَق
///    باسمه وعدده، ويُعرف عددها من عنوان النافذة نفسها.
///
/// ٢. **الرجوع يعود إلى «من في الغرفة»** لأن الشاشة مفتوحة فوقها بـ`push`،
///    لا مستبدلة لها. وهذا ما يجعل «رجعت من السجل فعدت إلى الأعضاء» صحيحاً
///    بلا أي منطق إضافي: هو سلوك المكدّس نفسه.
class RoomLogScreen extends ConsumerStatefulWidget {
  const RoomLogScreen({super.key, required this.roomId});

  final String roomId;

  @override
  ConsumerState<RoomLogScreen> createState() => _RoomLogScreenState();
}

class _RoomLogScreenState extends ConsumerState<RoomLogScreen> {
  // **التبويب الافتراضي هو الانضمام والمغادرة** كما حدّده المستخدم. وهو
  // اختيار صحيح لا اعتباطي: هو التبويب الذي يحمل الجواب على أول سؤال يسأله
  // من عاد إلى غرفة بعد غياب — «من دخل ومن خرج في غيابي».
  RoomLogTab _tab = RoomLogTab.joinAndLeave;
  RoomLogOrder _order = RoomLogOrder.newestFirst;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final roomState = ref.watch(roomDetailsProvider(widget.roomId));
    final room = roomState.asData?.value;
    final logState = ref.watch(roomLogProvider(widget.roomId));

    // **الأسماء الحالية تُبنى من قائمة الأعضاء الحالية**، وهي مراقَبة أصلاً في
    // هذه الشاشة، فلا قراءة إضافية على الشبكة. وهذا ما يجعل العضو الذي غيّر
    // اسمه يظهر باسمه الجديد في كل السجل، بلا تحديث أي وثيقة.
    final names = room == null
        ? const <String, String>{}
        : roomLogNamesFromMembers(
            room.members.map(
              (member) => (userId: member.userId, displayName: member.displayName),
            ),
          );

    return GamePlanetScaffold(
      title: strings.text('سجل الغرفة'),
      showBackButton: true,
      body: roomState.isLoading || logState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              // الإعلان على كامل القائمة مرة واحدة بدل سطر لكل حدث: السجل قد
              // يحمل مئة سطر، ونطقها كلها عند فتح الشاشة يُغرق المستمع ويؤخّر
              // وصوله إلى زرّ الفلتر. والقارئ يستكشف السطور واحداً واحداً.
              children: [
                _buildHeader(context, room?.name ?? ''),
                _buildControls(context, logState.asData?.value ?? const []),
                ..._buildEntries(context, logState.asData?.value ?? const [], names),
              ],
            ),
    );
  }

  Widget _buildHeader(BuildContext context, String roomName) {
    final strings = AppStrings.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        GpSpace.lg,
        GpSpace.md,
        GpSpace.lg,
        GpSpace.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              strings.text('سجل الغرفة'),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: GpSpace.xs),
          Text(
            roomName.isEmpty
                ? strings.text('سجل الغرفة')
                : strings.text(roomName),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  /// زرّان: **التبويبات** (ويفتح نافذة داخلية) و**الترتيب** (يفتح نافذة أخرى).
  ///
  /// وزرّ الترتيب **خارج نافذة التبويبات** عمداً كما طلبه المستخدم: لو دخل
  /// معها لاحتاج المستخدم فتح نافذة التبويبات لقلب الترتيب — أي نقرتين
  /// وتسلسل قوائم لأبسط عملية في الشاشة.
  Widget _buildControls(BuildContext context, List<RoomLogEvent> events) {
    final strings = AppStrings.of(context);
    final counts = roomLogTabCounts(events);
    final tabCount = counts[_tab] ?? 0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: GpSpace.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton.icon(
            onPressed: () => _showTabChooser(context, counts),
            icon: const Icon(Icons.filter_alt_outlined),
            // **العدد في الزرّ لا في النافذة فقط:** من يعرف أن التبويب
            // فارغ لا يفتح النافذة أصلاً. والعدد يُنطَق مع الاسم.
            label: Text(
              strings.text('{tab} ({count})', {
                'tab': _tabLabel(strings, _tab),
                'count': tabCount,
              }),
            ),
          ),
          const SizedBox(height: GpSpace.sm),
          OutlinedButton.icon(
            onPressed: () => _showOrderChooser(context),
            icon: const Icon(Icons.swap_vert_outlined),
            label: Text(
              _order == RoomLogOrder.newestFirst
                  ? strings.text('الأحدث أولاً')
                  : strings.text('الأقدم أولاً'),
            ),
          ),
          const SizedBox(height: GpSpace.md),
        ],
      ),
    );
  }

  /// **نافذة التبويبات الداخلية.** كل تبويب سطر كامل باسمه وعدده، والأول
  /// محدَّد بعلامة كي يعرف المستخدم أيّها مفتوح بلا أن يجرّب.
  Future<void> _showTabChooser(
    BuildContext context,
    Map<RoomLogTab, int> counts,
  ) async {
    final strings = AppStrings.of(context);
    await showGamePlanetModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      enableDrag: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(strings.text('اختر نوع السجل')),
              trailing: IconButton(
                tooltip: strings.text('إغلاق'),
                onPressed: () => Navigator.of(sheetContext).pop(),
                icon: const Icon(Icons.close_outlined),
              ),
            ),
            for (final tab in RoomLogTab.values)
              ListTile(
                leading: Icon(
                  _tab == tab
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                ),
                title: Text(_tabLabel(strings, tab)),
                subtitle: Text(
                  // **صفر خبر لا فراغ:** «لا أحداث» أصدق من سطر بلا عدد،
                  // وقارئ الشاشة يحتاج أن يعرف أنه سيفتح على لا شيء.
                  (counts[tab] ?? 0) == 0
                      ? strings.text('لا أحداث')
                      : strings.text('{count} حدث', {
                          'count': counts[tab] ?? 0,
                        }),
                ),
                selected: _tab == tab,
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  if (_tab != tab) {
                    setState(() => _tab = tab);
                    Accessibility.announce(
                      context,
                      strings.text('السجل: {tab}', {
                        'tab': _tabLabel(strings, tab),
                      }),
                    );
                  }
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showOrderChooser(BuildContext context) async {
    final strings = AppStrings.of(context);
    await showGamePlanetModalBottomSheet<void>(
      context: context,
      isDismissible: false,
      enableDrag: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            ListTile(
              title: Text(strings.text('ترتيب السجل')),
              trailing: IconButton(
                tooltip: strings.text('إغلاق'),
                onPressed: () => Navigator.of(sheetContext).pop(),
                icon: const Icon(Icons.close_outlined),
              ),
            ),
            ListTile(
              leading: Icon(
                _order == RoomLogOrder.newestFirst
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
              ),
              title: Text(strings.text('الأحدث أولاً')),
              selected: _order == RoomLogOrder.newestFirst,
              onTap: () {
                Navigator.of(sheetContext).pop();
                setState(() => _order = RoomLogOrder.newestFirst);
                Accessibility.announce(
                  context,
                  strings.text('الترتيب: الأحدث أولاً.'),
                );
              },
            ),
            ListTile(
              leading: Icon(
                _order == RoomLogOrder.oldestFirst
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
              ),
              title: Text(strings.text('الأقدم أولاً')),
              selected: _order == RoomLogOrder.oldestFirst,
              onTap: () {
                Navigator.of(sheetContext).pop();
                setState(() => _order = RoomLogOrder.oldestFirst);
                Accessibility.announce(
                  context,
                  strings.text('الترتيب: الأقدم أولاً.'),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildEntries(
    BuildContext context,
    List<RoomLogEvent> events,
    Map<String, String> names,
  ) {
    final strings = AppStrings.of(context);
    final visible = roomLogEventsForTab(
      events: events,
      tab: _tab,
      order: _order,
    );
    if (visible.isEmpty) {
      return [
        Padding(
          padding: const EdgeInsets.all(GpSpace.xl),
          child: Text(
            strings.text('لا أحداث في هذا القسم بعد.'),
            textAlign: TextAlign.center,
          ),
        ),
      ];
    }
    final now = DateTime.now();
    return [
      for (final event in visible)
        _RoomLogEntryTile(event: event, names: names, now: now),
    ];
  }
}

/// سطر حدث واحد. **مكوّن منفصل** لأن بناء الجملة طويلة وفروعه سبعة، وخلطه
/// بقائمة الشاشة كان سيجعل كل تعديل على صياغة حدث يمرّ في دالة تحتوي سبعة عشر.
class _RoomLogEntryTile extends StatelessWidget {
  const _RoomLogEntryTile({
    required this.event,
    required this.names,
    required this.now,
  });

  final RoomLogEvent event;
  final Map<String, String> names;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final actor = event.nameFor(event.actorId, names);
    final target = event.nameFor(event.targetId, names);
    final time = _relativeTime(context, strings);
    final sentence = _sentence(strings, actor: actor, target: target);
    return ListTile(
      // **الجملة والوقت في وسم واحد.** لولا ذلك نطق قارئ الشاشة «طُرد محمد»
      // ثم «قبل ٣ دقائق» كسطرين منفصلين فيبدو الوقت عنواناً لحدث آخر.
      title: Semantics(
        label: '$sentence، $time',
        child: ExcludeSemantics(child: Text(sentence)),
      ),
      subtitle: ExcludeSemantics(child: Text(time)),
      leading: Icon(_iconFor(event.type)),
    );
  }

  /// الوقت النسبي بلغة الجهاز — **والصيغة تُختار بتمييز العدد**.
  ///
  /// **ثلاثة مفاتيح لكل وحدة، لا اشتقاق في Dart.** العربية تقول «دقيقة
  /// واحدة» و«دقيقتان» و«٥ دقائق»، والفرنسية «une minute» و«deux minutes»
  /// و«5 minutes»، والإسبانية «una hora» (بجنسها) لا «un hora». ولا قاعدة
  /// واحدة تُشتقّ منها الثلاث، فكلٌّ مفتاحٌ كامل في المعجم.
  ///
  /// **وما يُركَّب هنا هو الجمع وحده، ولأنه لا بديل:** العربية **بلا معجم**
  /// في `AppStrings` (المفتاح العربي يُعاد كما هو)، فمفتاحٌ فيه وسم عدد
  /// لا يُستبدل ويظهر `{count}` حرفياً. والتركيب آمن لغةً لأن **ترتيب العدد
  /// قبل الوحدة موحّد في الأربع** — والصيغة تأتي من المعجم.
  ///
  /// **ولا يُبنى `'$value $unit'` بالوحدة المفردة:** ذلك أنتج «5 minute»
  /// و«5 heure» و«5 día» — عطل لا يراه من يقرأ العربية، لأن العربية لا
  /// تُصرّف الوحدة بعد العدد والثلاث الأخرى تُصرّفها.
  String _relativeTime(BuildContext context, AppStrings strings) {
    final key = roomLogRelativeTimeKey(occurredAt: event.occurredAt, now: now);
    if (key == 'now') return strings.text('الآن');
    final value = roomLogRelativeTimeValue(
      occurredAt: event.occurredAt,
      now: now,
    );
    final form = roomLogCountForm(value);
    final count = switch (form) {
      RoomLogCountForm.one => strings.text(_unitKey(key, form)),
      RoomLogCountForm.two => strings.text(_unitKey(key, form)),
      RoomLogCountForm.many => '$value ${strings.text(_unitKey(key, form))}',
    };
    return strings.text('قبل {count}', {'count': count});
  }

  /// مفتاح صيغة العدد للوحدة. **ثلاثة مفاتيح لكل وحدة لا اشتقاق:** العربية
  /// تقول «دقيقة واحدة» و«دقيقتان» و«٥ دقائق»، والفرنسية «une minute» و«deux
  /// minutes» و«5 minutes» — ولا قاعدة واحدة تُشتقّ منها الثلاث.
  ///
  /// **وصيغة «الواحدة» مفتاحٌ يحمل كلمة «واحدة» نفسها** (`'دقيقة واحدة'`)
  /// لا مفتاح الوحدة المجرّدة (`'دقيقة'`). وهذا فرق جوهري: المفتاح المجرّد
  /// يُترجم «minute»، فإدخاله في قالب «قبل {count}» يُنتج للإنجليزية
  /// «minute ago» — بلا «one». أما «دقيقة واحدة» فتُترجم «one minute»
  /// جملةً كاملة. والمفاتيح المجرّدة تبقى لأنها **أسماء الوحدات** تُستعمل
  /// في مواضع أخرى (المثنّى مثلها مفتاح كامل: «ساعتان» لا «ساعة»+لاحقة،
  /// لأن العربية تُصرّف المثنّى بالحالة).
  String _unitKey(String timeKey, RoomLogCountForm form) {
    const units = {
      'minutes': ('دقيقة واحدة', 'دقيقتان', 'دقائق'),
      'hours': ('ساعة واحدة', 'ساعتان', 'ساعات'),
      'days': ('يوم واحد', 'يومان', 'أيام'),
      'months': ('شهر واحد', 'شهران', 'أشهر'),
    };
    final trio = units[timeKey] ?? ('سنة واحدة', 'سنتان', 'سنوات');
    return switch (form) {
      RoomLogCountForm.one => trio.$1,
      RoomLogCountForm.two => trio.$2,
      RoomLogCountForm.many => trio.$3,
    };
  }

  /// جملة الحدث بلغة **المستمع** لا بلغة الفاعل.
  String _sentence(
    AppStrings strings, {
    required String actor,
    required String target,
  }) {
    final fallback = strings.text('أحدهم');
    final self = actor.isEmpty ? fallback : actor;
    final victim = target.isEmpty ? fallback : target;
    // **«انضم» يخصّ المنضمّ لا مَن كتب الحدث.**
    // في مسارات قبول الاستئذان وفتح الباب وكلمة المرور يُكتب المالك في
    // `actorId` والمنضمّ في `targetId`. وقراءة `self` كانت تُنطق اسم المالك
    // في كل انضمام — وهو خطأ يبدو صحيحاً فلا يُلاحَظ.
    final joined = target.isNotEmpty
        ? target
        : (actor.isNotEmpty
              ? actor
              : ((event.details['name'] ?? '').trim().isNotEmpty
                    ? (event.details['name'] ?? '').trim()
                    : fallback));
    // **وأحداث الاتصال تُكتب بلا `targetId` في بعض المسارات** (منها نداء
    // `RoomPresenceObject`)، فالاحتياطي هو صاحب الحدث لا «أحدهم».
    final presence = target.isNotEmpty ? target : self;
    return switch (event.type) {
      RoomLogEventType.memberJoined => strings.text('انضم {name} إلى الغرفة.', {'name': joined}),
      RoomLogEventType.memberLeft => strings.text('غادر {name} الغرفة.', {'name': self}),
      RoomLogEventType.memberKicked => strings.text('طُرد {name} من الغرفة.', {'name': victim}),
      RoomLogEventType.memberBanned => strings.text('حُظر {name} من الغرفة.', {'name': victim}),
      RoomLogEventType.memberUnbanned => strings.text('رُفع الحظر عن {name}.', {'name': victim}),
      RoomLogEventType.memberVoiceMuted => strings.text('كُتم صوت {name}.', {'name': victim}),
      RoomLogEventType.memberVoiceUnmuted => strings.text('أُلغي كتم صوت {name}.', {'name': victim}),
      RoomLogEventType.memberTextBlocked => strings.text('مُنع {name} من الكتابة.', {'name': victim}),
      RoomLogEventType.memberTextUnblocked => strings.text('سُمح لـ{name} بالكتابة.', {'name': victim}),
      RoomLogEventType.memberConnectionLost => strings.text('فقد {name} الاتصال بالغرفة.', {'name': presence}),
      RoomLogEventType.memberConnectionRestored => strings.text('استعاد {name} الاتصال بالغرفة.', {'name': presence}),
      RoomLogEventType.ownershipTransferred => strings.text('انتقلت ملكية الغرفة إلى {name}.', {'name': victim}),
      RoomLogEventType.privacyMadePublic => strings.text('أصبحت الغرفة عامة.'),
      RoomLogEventType.privacyMadePrivate => strings.text('أصبحت الغرفة خاصة بالاستئذان.'),
      RoomLogEventType.privacyMadePassword => strings.text('أصبحت الغرفة خاصة بكلمة مرور.'),
    };
  }

  IconData _iconFor(RoomLogEventType type) => switch (type) {
    RoomLogEventType.memberJoined => Icons.login_outlined,
    RoomLogEventType.memberLeft => Icons.logout_outlined,
    RoomLogEventType.memberKicked => Icons.person_remove_outlined,
    RoomLogEventType.memberBanned => Icons.block_outlined,
    RoomLogEventType.memberUnbanned => Icons.lock_open_outlined,
    RoomLogEventType.memberVoiceMuted => Icons.mic_off_outlined,
    RoomLogEventType.memberVoiceUnmuted => Icons.mic_none_outlined,
    RoomLogEventType.memberTextBlocked => Icons.chat_bubble_outline,
    RoomLogEventType.memberTextUnblocked => Icons.chat_outlined,
    RoomLogEventType.memberConnectionLost => Icons.wifi_off_outlined,
    RoomLogEventType.memberConnectionRestored => Icons.wifi_outlined,
    RoomLogEventType.ownershipTransferred => Icons.workspace_premium_outlined,
    RoomLogEventType.privacyMadePublic => Icons.public_outlined,
    RoomLogEventType.privacyMadePrivate => Icons.lock_outline,
    RoomLogEventType.privacyMadePassword => Icons.password_outlined,
  };
}

/// اسم التبويب بلغة الجهاز — **دالة حرّة** لأن الشاشة ونافذة التبويبات
/// تحتاجانها، وتكرارها في موضعين يعني أن أحدهما سيشيخ عند أول تعديل.
String _tabLabel(AppStrings strings, RoomLogTab tab) => switch (tab) {
  RoomLogTab.joinAndLeave => strings.text('الانضمام والمغادرة'),
  RoomLogTab.kickAndBan => strings.text('الطرد والحظر'),
  RoomLogTab.voiceMute => strings.text('الكتم وإلغاء الكتم'),
  RoomLogTab.textBlock => strings.text('الكتابة'),
  RoomLogTab.connection => strings.text('فقدان الاتصال واستعادته'),
  RoomLogTab.privacy => strings.text('الخصوصية'),
  RoomLogTab.ownership => strings.text('الملكية'),
};
