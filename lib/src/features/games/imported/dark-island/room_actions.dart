import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'package:gameplanet/src/core/accessibility/accessibility.dart';
import 'package:gameplanet/src/core/audio/audio_feedback_service.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';
import 'package:gameplanet/src/features/games/imported/imported_game_integration.dart';
import 'package:gameplanet/src/shared/models/room.dart';

import 'game_live_client.dart';

/// خطّافات جزيرة الظلام التي تقرؤها **الغرفة المشتركة**.
///
/// هذه الوحدة هي الجسر الوحيد بين اللعبة والغرفة. والغرفة لا تعرف اسم
/// `dark-island` ولا تستورده؛ تسأل هذه الدوال. فلا تُنشئ هنا غرفةً أو
/// خصوصيةً أو دعوات أو قائمة أعضاء بديلة — كل ذلك ملك الغرفة المشتركة
/// وموروث تلقائياً.
///
/// **قاعدتان تحميان من عطل صامت:**
/// 1. لا تُنشئ عميلاً هنا ولا تُغلقه: `GameLiveClient.getForRoom` تعطيه،
///    و`disposeForRoom` وحدها تغلقه.
/// 2. حالات المباراة الجارية لا تُسمّى إلا `in_progress`/`paused` — وأي اسم
///    آخر يجعل الغرفة تعرض «لا لعبة» في منتصف المطاردة.

/// أيقونة الغرفة في قائمة الإنشاء والانضمام.
///
/// **ثابت `Icons.` إلزامي:** Flutter يقصّ خطّ الأيقونات في بناء الإصدار،
/// وقيمة غير ثابتة تُفشل البناء برسالة «cannot tree shake icons fonts».
IconData roomIcon() => Icons.dark_mode_outlined;

// ── خطّافات دورة حياة المباراة ────────────────────────────────────────────

/// يضمن اتصال اللعبة بخادمها. تُنادى مرة واحدة لكل غرفة. **إلزامي.**
///
/// ويشتق صفة المتفرّج من نموذج الغرفة المشترك لا من اللعبة: العضو الذي
/// `isListener` لا يُدرَج في اللعب، والخادم لا يمنح دوراً لغيره.
Future<void> ensureConnection({required Room room}) async {
  final userId = _currentUserId(room);
  final member = room.members
      .where((item) => item.userId == userId)
      .firstOrNull;
  try {
    await GameLiveClient.getForRoom(
      room,
      currentUserId: userId,
    ).ensureConnected(spectator: member?.isListener == true);
  } catch (_) {
    // الغرفة تنادي هذا الخطّاف بـ`unawaited`، فرمي الخطأ هنا يصير خطأً غير
    // مُعالَج لا يراه أحد. والفشل نفسه يُعلَن حيث يملك المستخدم سياقاً: حالة
    // «فشل الاتصال» في اللوحة، ونصوص الأخطاء في `announcementFor`، وإجراءات
    // المالك أدناه. فالابتلاع هنا نقلٌ لموضع الإعلان لا إخفاء.
  }
}

/// يُغلق عميل اللعبة عند مغادرة الغرفة، فينقطع الاتصال ولا يبقى مستمع معلَّق.
void disposeForRoom({required String roomId}) =>
    GameLiveClient.disposeForRoom(roomId);

/// دفق أحداث وأخطاء وتحديثات حالة اللعبة — الشاشة تشترك فيه مرة واحدة لكل غرفة. **إلزامي.**
Stream<Map<String, dynamic>> events({required Room room}) {
  final client = GameLiveClient.getForRoom(
    room,
    currentUserId: _currentUserId(room),
  );
  StreamSubscription<DarkIslandEvent>? eventSub;
  StreamSubscription<DarkIslandError>? errorSub;
  StreamSubscription<DarkIslandSnapshot>? snapshotSub;
  late final StreamController<Map<String, dynamic>> controller;
  var lastStatus = client.gameStatus;
  var lastBotCount = client.bots.length;
  var lastBannedCount = client.bannedBots.length;

  controller = StreamController<Map<String, dynamic>>.broadcast(
    onListen: () {
      eventSub = client.events.listen((event) {
        if (!controller.isClosed) {
          controller.add(<String, dynamic>{
            'type': event.name,
            'name': event.name,
            ...event.data,
          });
        }
      });
      errorSub = client.errors.listen((error) {
        if (!controller.isClosed && error.messageKey != 'connection_error') {
          controller.add(<String, dynamic>{
            'type': 'error',
            'code': error.code,
            'messageKey': error.messageKey,
            'data': error.data,
          });
        }
      });
      snapshotSub = client.snapshots.listen((snapshot) {
        if (controller.isClosed) return;
        final statusNow = client.gameStatus;
        final botsNow = snapshot.bots.length;
        final bannedNow = snapshot.bannedBots.length;
        if (statusNow != lastStatus ||
            botsNow != lastBotCount ||
            bannedNow != lastBannedCount) {
          lastStatus = statusNow;
          lastBotCount = botsNow;
          lastBannedCount = bannedNow;
          controller.add(const <String, dynamic>{
            'type': 'snapshot',
            'name': 'snapshot',
          });
        }
      });
    },
    onCancel: () {
      eventSub?.cancel();
      errorSub?.cancel();
      snapshotSub?.cancel();
    },
  );
  return controller.stream;
}

/// حالة المباراة كما يراها عميل اللعبة. **إلزامي.**
///
/// والقيمة مشتقّة في العميل (`waiting` · `in_progress` · `paused` · `finished`)
/// من اللقطة السلطوية، لأن خادم جزيرة الظلام يبثّ `started` منطقياً لا نصّ حالة.
///
/// **و`paused` ليست تفصيلاً داخلياً:** الغرفة تقرأ هذه القيمة لتقرّر ظهور
/// «إنهاء المباراة» و«إيقاف مؤقت» (`activeStatuses` تحمل `in_progress` و
/// `paused`)، ولتقلب زرّ الإيقاف إلى استئناف (`isPaused`). فإن أُسقطت من هنا
/// عادت المباراة الموقوفة **غير جارية**: تختفي الأزرار وتبقى المباراة بلا مخرج.
String liveStatus({required Room room}) =>
    GameLiveClient.getForRoom(
      room,
      currentUserId: _currentUserId(room),
    ).gameStatus;

/// هل هذا المستخدم لاعب في المباراة الجارية الآن؟ **إلزامي.**
///
/// يُشتق من **حالة العميل** لا من قائمة الأعضاء: المالك قد يكون متفرجاً،
/// واللاعب قد يكون بوتاً. ووضع المتفرج مصدره اللقطة السلطوية وحدها.
bool isPlayingMatch({required Room room, required String userId}) {
  final client = GameLiveClient.getForRoom(room, currentUserId: userId);
  return ImportedGameIntegration.isMatchActive(client.gameStatus) &&
      client.isPlayer(userId);
}

/// اللاعبون النشطون في المباراة. **إلزامي.**
///
/// ويُقرأ من اللقطة السلطوية إن كانت المباراة جارية، ومن أعضاء الغرفة قبل
/// البدء (حيث لم يُوزَّع دور بعد). و`isListener` مُستبعَد في الحالين.
Set<String> activePlayerIds({required Room room}) {
  final client = GameLiveClient.getForRoom(
    room,
    currentUserId: _currentUserId(room),
  );
  if (ImportedGameIntegration.isMatchActive(client.gameStatus)) {
    final botIds = client.bots
        .map((bot) => bot['id'])
        .whereType<String>()
        .toSet();
    // الأدوار محفوظة في اللقطة، لكن اللقطة تصل بدور **صاحب الاتصال** وحده،
    // فلا تُبنى قائمة الغير من هنا. أعضاء الغرفة غير المتفرجين هم المصدر.
    return room.members
        .where(
          (member) =>
              !member.isListener && !botIds.contains(member.userId),
        )
        .map((member) => member.userId)
        .toSet();
  }
  return room.members
      .where((member) => !member.isListener)
      .map((member) => member.userId)
      .toSet();
}

/// البوتات الحاضرة في اللعبة الآن (غير المحظورة).
///
/// **لا نبني هنا نصّاً للعرض:** `displayName` يأتي من الخادم بلغة الطالب
/// (الخادم يختار الاسم من كتالوج اللغات نفسه)، فلا يظهر بوت عربي للاعب
/// الإنجليزي. **إلزامي عند تفعيل البوتات.**
List<Map<String, dynamic>> botParticipants({required Room room}) {
  final client = GameLiveClient.getForRoom(
    room,
    currentUserId: _currentUserId(room),
  );
  return client.bots
      .where((bot) => !client.bannedBotIds.contains(bot['id']))
      .toList();
}

/// استبدال لاعب نشط بآخر متواجد في الغرفة عبر الخادم السلطوي. **إلزامي.**
Future<void> replacePlayer({
  required Room room,
  required String outgoingPlayerId,
  required String incomingPlayerId,
  required String incomingPlayerName,
}) async {
  final client = GameLiveClient.getForRoom(
    room,
    currentUserId: _currentUserId(room),
  );
  try {
    await client.ensureConnected();
  } catch (_) {
    // لا سياق واجهة هنا (تُنادى من الغرفة المشتركة)، فلا نصّ لإعلانه.
    // والمحاولة تفشل بصمت مقصود بدل رمي استثناء في معالج لمس.
    return;
  }
  client.replacePlayer(
    outgoingPlayerId: outgoingPlayerId,
    incomingPlayerId: incomingPlayerId,
    incomingPlayerName: incomingPlayerName,
  );
}

/// نصّ الإعلان وصوته لأي حدث يرسله خادم اللعبة. **إلزامي.**
///
/// **لماذا هنا لا في الشاشة؟** لأن هذه رسائل اللعبة؛ لو بقيت في
/// `features/rooms` لاحتاجت الشاشة المشتركة أن تعرف اسم كل لعبة ورسائلها.
/// الشاشة تسأل هذه الدالة *ماذا أقول*، وتتولّى هي *كيف* (العزف والإعلان
/// وحالة `mounted`) لأنها تملك دورة الحياة.
ImportedGameAnnouncement? announcementFor({
  required BuildContext context,
  required Map<String, dynamic> event,
}) {
  final strings = AppStrings.of(context);
  // الأحداث القادمة من الغرفة المشتركة تحمل `type`، ومن اللعبة تحمل `name`.
  // وكلاهما مقبول لأن الغرفة تنقل النوع كما هو.
  final type = (event['type'] ?? event['name']) as String?;

  if (type == 'botAdded' || type == 'bot_added') {
    final bot = event['bot'];
    final name = bot is Map ? (bot['displayName'] ?? bot['name'] ?? '') : '';
    return ImportedGameAnnouncement(
      sound: AppSound.roomMemberJoined,
      text: name.toString().isNotEmpty
          ? strings.text('تمت إضافة البوت {name} إلى الغرفة.', {'name': name})
          : strings.text('تمت إضافة بوت إلى الغرفة.'),
    );
  }
  if (type == 'botRemoved' || type == 'bot_removed' || type == 'bot_kicked') {
    return ImportedGameAnnouncement(
      sound: AppSound.roomMemberKicked,
      text: strings.text('تم طرد البوت من الغرفة.'),
    );
  }
  if (type == 'botRoomBanned' || type == 'bot_room_banned') {
    return ImportedGameAnnouncement(
      sound: AppSound.roomMemberBanned,
      text: strings.text('تم حظر البوت من هذه الغرفة.'),
    );
  }
  if (type == 'botRoomUnbanned' || type == 'bot_room_unbanned') {
    return ImportedGameAnnouncement(
      text: strings.text('تم فك حظر البوت من هذه الغرفة.'),
    );
  }
  if (type == 'playerReplaced' || type == 'player_replaced') {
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
  if (type != 'error') return null;

  final message = (event['messageKey'] ?? event['message'] ?? '') as String? ?? '';
  return switch (message) {
    // `room_full` هو ما يرسله الخادم فعلاً عند `join`؛ و`match_full` كان مفتاحاً
    // ميتاً لا يُنادَى — يُظنّ أن الحالة مغطّاة فلا يُبحث عن الرمز الحقيقي.
    'room_full' => ImportedGameAnnouncement(
      text: strings.text('الغرفة مكتملة بالفعل.'),
    ),
    'invalid_join' => ImportedGameAnnouncement(
      text: strings.text('تعذر الانضمام إلى المباراة؛ أعد المحاولة.'),
    ),
    'match_finished' => ImportedGameAnnouncement(
      text: strings.text('انتهت المباراة.'),
    ),
    // رموز البوتات: بلا هذه النصوص كان المالك يضغط «إضافة بوت» فلا يُضاف شيء
    // ولا يُسمع سبب — وهو بالضبط ما أُبلغ عنه («البوتات لا تُضاف»).
    'maximum_players_reached' => ImportedGameAnnouncement(
      text: strings.text(
        'لا يمكن إضافة بوت: العدد الأقصى للاعبين في هذه اللعبة وصل.',
      ),
    ),
    'no_available_bot' => ImportedGameAnnouncement(
      text: strings.text(
        'لا يوجد بوت متاح بهذه اللغة وهذا المستوى. جرّب مستوى آخر.',
      ),
    ),
    'replacement_not_eligible' => ImportedGameAnnouncement(
      text: strings.text(
        'لا يمكن الاستبدال الآن؛ البديل يجب أن يكون متفرجاً متصلاً في الغرفة.',
      ),
    ),
    'owner_required' => ImportedGameAnnouncement(
      text: strings.text('بدء اللعبة متاح لمالك الغرفة فقط'),
    ),
    'invalid_player' => ImportedGameAnnouncement(
      text: strings.text('اللاعب المختار غير صالح لهذه العملية.'),
    ),
    'effect_already_active' => ImportedGameAnnouncement(
      text: strings.text('هذا التأثير ما يزال نشطاً الآن.'),
    ),
    'not_joined' => ImportedGameAnnouncement(
      text: strings.text('لم يكتمل اتصال جزيرة الظلام. افتح لوحة اللعبة ثم حاول مرة أخرى.'),
    ),
    'game_already_started' => ImportedGameAnnouncement(
      text: strings.text('بدأت اللعبة ولا يمكن إضافة لاعب جديد'),
    ),
    // رمز مستقل عن `game_already_started` لأن الحالتين مختلفتان: هذا يعني
    // **مباراة جارية الآن** فيُرفض بدء ثانية، وذاك يعني **مباراة بدأت** فيُرفض
    // انضمام لاعب. ونصّهما لا يصلح أحدهما للآخر.
    'match_in_progress' => ImportedGameAnnouncement(
      text: strings.text('هناك مباراة جارية الآن؛ انتظر انتهاءها قبل بدء مباراة جديدة.'),
    ),
    'cannot_add_bot_during_match' => ImportedGameAnnouncement(
      text: strings.text('لا يمكن إضافة بوت والمباراة جارية.'),
    ),
    'cannot_remove_bot_during_match' => ImportedGameAnnouncement(
      text: strings.text('لا يمكن طرد البوت والمباراة جارية.'),
    ),
    'bot_not_found' => ImportedGameAnnouncement(
      text: strings.text('هذا البوت غير موجود في الغرفة.'),
    ),
    'bot_not_banned' => ImportedGameAnnouncement(
      text: strings.text('هذا البوت غير محظور.'),
    ),
    'invalid_start_setup' => ImportedGameAnnouncement(
      text: strings.text('اختيارات بدء اللعبة غير صالحة؛ راجع اللاعبين والمتفرجين'),
    ),
    'dark_island_auth_required' => ImportedGameAnnouncement(
      text: strings.text('يجب تسجيل الدخول للاتصال باللعبة'),
    ),
    'identity_mismatch' => ImportedGameAnnouncement(
      text: strings.text('تعذر التحقق من هوية الاتصال'),
    ),
    'duplicate_join' => ImportedGameAnnouncement(
      text: strings.text('هذا الحساب متصل بالفعل'),
    ),
    'role_locked' => ImportedGameAnnouncement(
      text: strings.text('تم تثبيت دورك ولا يمكن تغييره الآن'),
    ),
    // **والغرفة تستقبله أيضاً:** القبض على `handleMessage` يلفّ أوامر الغرفة
    // نفسها (`add_bot` · `start`)، فرمي استثناء في «إضافة بوت» يصل إلى هنا
    // لا إلى اللوحة. وكان يُرسل نصّاً خاماً مكان مفتاحه فلا يجد هذا الـ`switch`
    // ما يطابقه، فيبقى المالك يضغط «إضافة بوت» بلا كلمة — وهو العطل نفسه الذي
    // وُضعت نصوص البوتات أعلاه لأجله.
    'internal_error' => ImportedGameAnnouncement(
      text: strings.text('تعذر تنفيذ الطلب بسبب خطأ داخلي؛ أعد المحاولة'),
    ),
    _ => null,
  };
}

/// شرح كيفية لعب جزيرة الظلام.
///
/// **وهو نصّ منطوق لا مقروء:** يقرؤه قارئ الشاشة حرفاً بحرف، فكل رمز فيه
/// يُنطق باسمه. وكان فيه `●` قبل كل عنوان و`→` قبل كل نتيجة، فيُنطق
/// «نقطة سوداء» خمس عشرة مرّة و«سهم» أربع مرّات — **ضجيج يقطع الشرح ولا
/// يحمل معلومة**. فاستُبدلت العناوين بأسطر تنتهي بنقطتين، والنتائج بكلمات
/// منطوقة. **والقاعدة: ما لا يُنطق لا يُكتب في نصّ يُسمع.**
///
/// **ويُترجم كمفتاح واحد كامل** (`AppStrings.text` تطابق النصّ حرفياً)، فكل
/// تعديل هنا **يُلزم** تعديل القواميس الثلاثة وإلا سقط العرض إلى العربية
/// بصمت. ويحرس ذلك `test/imported_games/dark-island/how_to_play_contract_test.dart`.
// i18n-key: شرح كيفية لعب جزيرة الظلام
const _howToPlayText =
    'جزيرة الظلام، كيفية اللعب\n\n'
    'الأدوار:\n'
    'الحارسة: لاعب واحد يختاره مالك الغرفة أو مدير المباريات أو يكون بوتاً، ومهمته مطاردة الهاربين وإقصاؤهم، وتزداد قوته مع كل مرحلة.\n'
    'الهاربون: بقية اللاعبين أو البوتات، ومهمتهم البقاء على قيد الحياة وإكمال المراحل الخمس. إذا أُقصي أحدهم يتحول إلى متفرج دون مقاطعة.\n'
    'المتفرجون: يتابعون الأجواء العامة والدردشة الصوتية للغرفة دون كشف مواقع اللاعبين أو التدخل في اللعب.\n\n'
    'كيف تبدأ المباراة:\n'
    'بعد انضمام الأعضاء أو إضافة بوت، يحدد المالك أو مدير المباريات الحارس ويبدأ المباراة.\n'
    'يبدأ الهاربون بإنزال جوي من الطائرة لمدة عشر ثوانٍ، ويجب القفز قبل انتهائها عبر السحب للأسفل أو النقر مرتين أو اختصار لوحة المفاتيح قبل التحطم.\n'
    'يحصل الهارب فور هبوطه على حماية مؤقتة قصيرة تمنع إقصاءه لحظة ملامسة الأرض.\n\n'
    'الإيماءات:\n'
    'اللعب يتم بالكامل عبر سطح إيماءات واحد دون أزرار متناثرة؛ فعند إيقاف قارئ الشاشة يتولى الصوت الداخلي نطق كل خطوة وحدث، وعند تشغيل TalkBack أو VoiceOver تجتمع كل الأوامر الصالحة في قائمة الإجراءات المخصصة على السطح.\n'
    'تبدأ في وضع الدفاع، والسحب بإصبع واحد لليمين يبدّل دائماً بين وضع الدفاع ووضع الهجوم ويعلن تلميح الأفعال الحالية.\n'
    'في وضع الدفاع: السحب بإصبع واحد للأعلى يتقدّم بك خطوة (أو خطوتين مع السرعة)، وللأسفل يتراجع بك خطوة، ولليسار ينقلك إلى المنطقة المجاورة.\n'
    'في وضع الهجوم: السحب بإصبع واحد للأسفل ينفّذ الهجوم، ولليسار يفعّل السرعة، والأعلى يفعل الإنقاذ للهاربين في المراحل 1 إلى 3 عند وجود رفاق أو الاختفاء في المراحل 4 و5 وللحارسة في جميع المراحل.\n\n'
    'المناطق والمسافات:\n'
    'الجزيرة خمس مناطق متصلة دائرياً هي الشمالية والجنوبية والشرقية والغربية والوسطى، ولكل منطقة أجواء صوتية مميزة تساعدك على تمييز موقعك.\n'
    'في كل منطقة مسار من 0 إلى 50، وتُحفظ مسافتك كما هي عند الانتقال إلى المنطقة التالية، وتقترب نبرة الخطوات ومنارة الإمداد صوتياً كلما قلّ الفارق.\n\n'
    'القتال:\n'
    'لا ينجح الهجوم إلا في المنطقة نفسها مع مواجهة الخصم على مسافة 10 أمتار أو أقل، بمهلة ثانيتين وهجوم متزامن واحد على الحارسة.\n'
    'يبدأ الاشتباك بمهارة الحارسة فقط عند تسديد ضربة قريبة على مسافة 3 أمتار أو أقل في نفس الاتجاه، ويشمل ذلك إصابة المختفين عن قرب مع بقاء المختفين محميين من الاستعلام والضرب البعيد.\n'
    'أثناء الاشتباك لا يستطيع الهارب التحرك أو التبديل للدفاع، لكن هجمة مضادة واحدة منه تصيب الحارسة وتدفعها 5 أمتار للخلف وتفك الاشتباك فوراً.\n'
    'في المرحلة الرابعة يمكن للهارب على مسافة 6 أمتار أو أقل حجز المواجهة لنفسه وحده حتى يبتعد أو يُهزَم أو يتدخل غيره.\n\n'
    'البطاقات والقدرات:\n'
    'الهجوم: عدد ضربات يتصاعد مع كل مرحلة، وإذا هاجمت وأنت مختفٍ ينكشف اختفاؤك فوراً.\n'
    'السرعة: تضاعف خطوتك إلى خطوتين لكل سحبة لمدة دقيقتين مرة واحدة في كل مرحلة.\n'
    'الاختفاء: يخفيك عن الخصم والرادار لمدة دقيقة، ويُمنح للحارسة دائماً وللهاربين في المرحلتين الرابعة والخامسة فقط.\n'
    'الإنقاذ والإمداد: بطاقة الإنقاذ تنقل هارباً مشتبكاً في منطقتك إلى المنطقة الوسطى الآمنة في المراحل 1 إلى 3، وتهبط صناديق إمداد في المرحلتين الثانية والثالثة تمنح هجوماً أو سرعة أو اختفاءً أو شفاءً.\n\n'
    'أزرار الاستعلام أثناء المباراة:\n'
    'استعلام الحارس والهاربين: السحب بإصبعين للأعلى يخبر الهارب بموقع الحارسة (ما لم تكن مختفية) ويخبر الحارسة بمواقع الهاربين الأحياء.\n'
    'استعلام الرفاق: السحب بإصبعين للأسفل يخبر الهارب بمواقع رفاقه إن وُجدوا أو يقرأ وقت التأثير للحارسة.\n'
    'عكس الاتجاه: السحب بإصبعين لليسار يلتفت بك في مكانك دون تغيير المسافة.\n'
    'الوقت المتبقي وحجز المواجهة: السحب بإصبعين لليمين يحجز المواجهة للهارب في المرحلة الرابعة، أو يقرأ الوقت المتبقي لتأثير السرعة أو الاختفاء.\n\n'
    'نظام المراحل:\n'
    'عند هزيمة الحارسة تنتقل المباراة إلى المرحلة التالية بحارسة أقوى وبطاقات هجوم أكبر حتى المواجهة الحاسمة في المرحلة الخامسة.\n'
    'يفوز الهاربون بإتمام المراحل الخمس، وتفوز الحارسة عند إقصاء جميع الهاربين، مع حفظ مهلة لإعادة الاتصال إذا انقطع مؤقتاً.\n\n'
    'إيقاف المباراة:\n'
    'يستطيع مالك الغرفة أو مدير المباريات إيقاف المباراة مؤقتاً ثم استئنافها مع تجميد كل المؤقتات والمهل، أو إنهاء المباراة نهائياً في أي وقت.\n\n'
    'الاختصارات والإيماءات:\n'
    'في الطائرة، اسحب للأسفل بإصبع واحد أو انقر مرتين أو اضغط الحرف J أو S على لوحة المفاتيح للنزول، أو انقر مرتين على بطاقة القفز مع TalkBack.\n'
    'السحب بإصبع واحد، أعلى يتقدّم أو يستعمل الإنقاذ والاختفاء، أسفل يتراجع أو يهاجم، يسار ينتقل للمنطقة التالية أو يفعّل السرعة، يمين يبدّل بين الدفاع والهجوم.\n'
    'السحب بإصبعين، أعلى لرادار الحارس أو الهاربين، أسفل لرادار الرفاق أو التأثير، يسار لعكس الاتجاه في المكان، يمين لحجز المواجهة بالمرحلة الرابعة أو قراءة وقت التأثير المتبقي.\n'
    'النقر مرتين يقرأ ملخص حالتك المباشر، والضغط المطول لثانية ونصف على مسافة متر أو أقل يفتح صندوق الإمداد، بينما الضغط المطول في أي مكان آخر ينطق دليل الإيماءات السريع.\n'
    'مع قارئ الشاشة، افتح قائمة الإجراءات المخصصة على سطح اللعب لتنفيذ كل الأوامر من عقدة واحدة؛ وبالمقابل للوحة المفاتيح الخارجية: استعمل W وS وA وD للأفعال، وT للالتفاف، وQ وE وC للاستعلام والحجز، وI للحالة، وF للإمداد، وH للدليل الصوتي، وJ للنزول من الطائرة.';


Future<void> showGameHowToPlay({
  required BuildContext context,
  required Room room,
  required String currentUserId,
}) async {
  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) => AlertDialog(
      title: Text(AppStrings.of(dialogContext).text('كيفية لعب جزيرة الظلام')),
      content: SingleChildScrollView(
        child: Text(
          AppStrings.of(dialogContext).text(_howToPlayText),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(AppStrings.of(dialogContext).text('إغلاق')),
        ),
      ],
    ),
  );
}

Future<void> showGameStartGame({
  required BuildContext context,
  required Room room,
  required String currentUserId,
}) async {
  // النصوص تُترجم هنا مرة واحدة: `context` متاح، والاستدعاءات في هذا الملف
  // كلها في موضع عرض (حوار أو إعلان) لا في طبقة خدمة.
  final strings = AppStrings.of(context);
  if (!room.hasGameManagementPermission(currentUserId)) {
    Accessibility.announce(
      context,
      strings.text('بدء اللعبة متاح لمالك الغرفة أو مدير المباريات فقط.'),
    );
    return;
  }
  final client = GameLiveClient.getForRoom(room, currentUserId: currentUserId);
  if (!await _connectOrAnnounce(
    context: context,
    client: client,
    strings: strings,
  )) {
    return;
  }
  if (!client.hasSnapshot) {
    try {
      await client.snapshots.first.timeout(const Duration(seconds: 2));
    } catch (_) {}
  }
  if (!context.mounted) return;
  final currentRoom = client.room;
  final activeMembers = currentRoom.members
      .where((member) => !member.isListener)
      .toList(growable: false);
  final botChoices = client.bots
      .where((bot) => bot['id'] is String && bot['displayName'] is String)
      .toList(growable: false);
  final totalParticipants = activeMembers.length + botChoices.length;
  if (totalParticipants < 2) {
    Accessibility.announce(
      context,
      strings.text(
        'تحتاج جزيرة الظلام إلى حارس وهارب واحد على الأقل. أضف لاعبًا أو بوتًا قبل البدء.',
      ),
    );
    return;
  }
  if (totalParticipants > 4) {
    Accessibility.announce(
      context,
      strings.text(
        'الحد الأقصى للاعبين في جزيرة الظلام 4 لاعبين. حوّل لاعبين إضافيين إلى متفرجين أو اطرد بوتاً أولاً.',
      ),
    );
    return;
  }
  final guardianId = await showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      final dialogStrings = AppStrings.of(dialogContext);
      return AlertDialog(
        title: Text(dialogStrings.text('اختر حارس جزيرة الظلام')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final member in activeMembers)
                ListTile(
                  title: Text(member.displayName),
                  subtitle: Text(
                    member.userId == currentRoom.ownerId
                        ? dialogStrings.text('مالك الغرفة')
                        : (currentRoom.isGameManager(member.userId)
                              ? dialogStrings.text('مدير المباريات')
                              : dialogStrings.text('لاعب نشط')),
                  ),
                  onTap: () => Navigator.of(dialogContext).pop(member.userId),
                ),
              for (final bot in botChoices)
                ListTile(
                  title: Text(bot['displayName'] as String),
                  subtitle: Text(
                    bot['difficulty'] == 'hard'
                        ? dialogStrings.text('بوت صعب')
                        : dialogStrings.text('بوت عادي'),
                  ),
                  onTap: () =>
                      Navigator.of(dialogContext).pop(bot['id'] as String),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(dialogStrings.text('إلغاء')),
          ),
        ],
      );
    },
  );
  if (guardianId == null || !context.mounted) return;
  client.startMatch(
    guardianId: guardianId,
    runnerIds: [
      ...activeMembers
          .where((member) => member.userId != guardianId)
          .map((member) => member.userId),
      ...botChoices
          .where((bot) => bot['id'] != guardianId)
          .map((bot) => bot['id'] as String),
    ],
    spectatorIds: currentRoom.members
        .where((member) => member.isListener)
        .map((member) => member.userId)
        .toList(growable: false),
  );
  Accessibility.announce(
    context,
    strings.text('جارٍ إرسال أمر بدء المباراة.'),
  );
}

Future<void> showGameAddBot({
  required BuildContext context,
  required Room room,
  required String currentUserId,
}) async {
  final strings = AppStrings.of(context);
  if (!room.isOwner(currentUserId)) {
    Accessibility.announce(
      context,
      strings.text('إضافة البوت متاحة لمالك الغرفة فقط.'),
    );
    return;
  }
  final difficulty = await showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      final dialogStrings = AppStrings.of(dialogContext);
      return AlertDialog(
        title: Text(dialogStrings.text('اختيار البوت')),
        content: Text(
          dialogStrings.text(
            'اختر مستوى البوت. سيختار الخادم اسمًا من قائمة اللغة الحالية لهاتفك.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(dialogStrings.text('إلغاء')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop('normal'),
            child: Text(dialogStrings.text('عادي')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop('hard'),
            child: Text(dialogStrings.text('صعب')),
          ),
        ],
      );
    },
  );
  if (difficulty == null || !context.mounted) return;
  final client = GameLiveClient.getForRoom(room, currentUserId: currentUserId);
  if (!await _connectOrAnnounce(
    context: context,
    client: client,
    strings: strings,
  )) {
    return;
  }
  if (!context.mounted) return;
  client.addBot(
    languageCode: Localizations.localeOf(context).languageCode,
    difficulty: difficulty,
  );
  Accessibility.announce(
    context,
    difficulty == 'hard'
        ? strings.text('جارٍ إضافة بوت صعب.')
        : strings.text('جارٍ إضافة بوت عادي.'),
  );
}

/// يفتح اتصال اللعبة، أو يُعلن سبب فشله ويعيد `false`. **إلزامي قبل أي أمر.**
///
/// **ولماذا لا نترك الخطأ يرمي؟** لأن الغرفة تنادي `showAddBot` و`showStartGame`
/// بـ`await` داخل معالج لمس، فرمي استثناء يُغلق الحوار بلا كلمة: يرى المالك
/// «إضافة بوت» لا تفعل شيئاً و«بدء اللعبة» لا تفتح أصلاً. وهذا هو **بالضبط**
/// العطل الذي سبّبه جمود `ensureConnected` — فلا نُبقيه ممكناً ولو تغيّر سببه:
/// كل فشل اتصال يجب أن يُسمَع، لا أن يُبلَع.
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
          'لم يكتمل اتصال جزيرة الظلام. افتح لوحة اللعبة ثم حاول مرة أخرى.',
        ),
      );
    }
    return false;
  }
}

/// معرّف المستخدم الحالي: **هوية المصادقة، لا مالك الغرفة.**
///
/// كان يعيد `room.ownerId`، وهو صحيح للمالك وحده **بالمصادفة**: كل عضو آخر
/// كان عميله يُنشأ بهوية المالك، فيبثّ `join { userId: ownerId }` بينما الخادم
/// يعرف هويته الحقيقية من الرمز وحده، فيردّ `identity_mismatch` — ولا ينضمّ
/// إلى المباراة إلا المالك. ونتيجته على حسابين (وهو فحص إلزامي في الحزمة):
/// اللاعب الثاني لا لقطة له ولا بوت، ثم يفشل `start` بـ`invalid_start_setup`
/// لأن الخادم يطالب بأن تشمل قائمة البدء **كل** من يعرفه — وهو لا يعرفه لأنه
/// لم ينضمّ أصلاً.
///
/// والرجوع إلى `room.ownerId` يبقى للاختبارات التي لا تهيّئ Firebase فقط.
String _currentUserId(Room room) {
  String? authenticated;
  try {
    authenticated = FirebaseAuth.instance.currentUser?.uid;
  } catch (_) {
    authenticated = null;
  }
  if (authenticated != null && authenticated.isNotEmpty) return authenticated;
  return room.ownerId;
}

// ── أوامر المالك على المباراة الجارية ─────────────────────────────────────

/// **`stopGame` · `pauseGame` · `resumeGame` — صارت معرّفة هنا.**
///
/// كانت هذه الثلاثة **محذوفة عن قصد** لأن خادم جزيرة الظلام لم يكن يعرفها:
/// الغرفة تعرض الأزرار **بمجرد وجود الخطّاف** (`shouldOfferLiveControls` يفحص
/// `hasStopGame`، و`shouldOfferPauseControl` يفحص `hasPauseGame &&
/// hasResumeGame`) ثم **تُعلن النجاح** بعد ندائه. فحزمة تُسجّل `pauseGame() {}`
/// فارغة تُنتج زرّاً يعمل بالكامل ولا يوقف شيئاً، مع تأكيد صوتي كاذب.
///
/// **والسبب زال:** موزّع الخادم صار يعرف `stop_game` · `pause_game` ·
/// `resume_game` بالأسماء نفسها في حجر ورقة مقص، **ويُزحزح كل موعد زمني**
/// بمقدار ما دام الإيقاف عند الاستئناف (`DarkIslandMatchObject.shiftDeadlines`).
/// فالخطّافات هنا **نقلٌ لأمر يُنفّذه الخادم** لا ادّعاء قدرة.
///
/// **ولا حالة محلية تُحفظ هنا:** الحالة في هذه اللعبة مشتقّة من اللقطة
/// السلطوية (`GameLiveClient.gameStatus` تقرأ `_latest`)، والخادم يبثّ اللقطة
/// مع كل أمر — فلا تفاؤل محلي يسبق الخادم ثم يرتدّ إليه.
void stopGame({required Room room}) =>
    GameLiveClient.getForRoom(room, currentUserId: _currentUserId(room))
        .stopGame();

void pauseGame({required Room room}) =>
    GameLiveClient.getForRoom(room, currentUserId: _currentUserId(room))
        .pauseGame();

void resumeGame({required Room room}) =>
    GameLiveClient.getForRoom(room, currentUserId: _currentUserId(room))
        .resumeGame();

/// قائمة البوتات المحظورة في الغرفة.
List<Map<String, dynamic>> bannedBots({required Room room}) {
  final client = GameLiveClient.getForRoom(
    room,
    currentUserId: _currentUserId(room),
  );
  return client.bannedBots;
}

/// حظر بوت من الغرفة.
void banBot({required Room room, required String botId}) {
  final client = GameLiveClient.getForRoom(
    room,
    currentUserId: _currentUserId(room),
  );
  client.banBot(botId);
}

/// فك حظر بوت من الغرفة.
void unbanBot({required Room room, required String botId}) {
  final client = GameLiveClient.getForRoom(
    room,
    currentUserId: _currentUserId(room),
  );
  client.unbanBot(botId);
}

/// طرد بوت من الغرفة.
void kickBot({required Room room, required String botId}) {
  final client = GameLiveClient.getForRoom(
    room,
    currentUserId: _currentUserId(room),
  );
  client.kickBot(botId);
}

/// تُنادى عند طرد عضو أو مغادرته.
///
/// **كانت فارغة `{}` — وهذا هو العطل.** الغرفة المشتركة تناديها بـ`?.` فلا
/// خطأ يظهر، ويبقى المطرود في `game.players` فيُحسب في `participants` عند
/// البدء، فيفشل البدء بـ`invalid_start_setup` ويُظنّ السبب في إعداد المالك.
void handleMemberRemoved({required Room room, required String memberId}) {
  GameLiveClient.getForRoom(room, currentUserId: _currentUserId(room))
      .removePlayer(memberId);
}

void handleVoluntaryLeave({required Room room, required String memberId}) {
  GameLiveClient.getForRoom(room, currentUserId: _currentUserId(room))
      .removePlayer(memberId, voluntaryLeave: true);
}

/// تُنادى عند تغيير حالة المتفرّج لعضو.
///
/// **وكانت فارغة أيضاً:** فمن يُفعّل وضع المتفرج بعد دخوله يبقى في
/// `players` كلاعب، ومن يدخل متفرجاً ثم يلغي الوضع لا يُضاف أصلاً فيستحيل
/// اختياره في `startMatch`.
void setMemberSpectator({
  required Room room,
  required String memberId,
  required bool isSpectator,
}) {
  GameLiveClient.getForRoom(room, currentUserId: _currentUserId(room))
      .setSpectator(playerId: memberId, isSpectator: isSpectator);
}

/// تُنادى عند نقل الملكية.
void transferOwnership({required Room room, required String newOwnerId}) {
  GameLiveClient.getForRoom(room, currentUserId: _currentUserId(room))
      .transferOwnership(newOwnerId: newOwnerId);
}
