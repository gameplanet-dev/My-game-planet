/// منطق سجل الغرفة — **خالص** بلا I/O وبلا Flutter، لِيُختبر بـ`dart run`.
///
/// **ما هذا السجل:** مجرى أحداث **يُضاف ولا يُعدَّل ولا يُحذف**، يسجّل ما جرى
/// في غرفة واحدة: من انضم، ومن غادر، ومن طُرد، ومن حُظر، ومن كُتم، ومن مُنع
/// من الكتابة، ومن فقد اتصاله واستعاده، ومن صار مالكاً، ومن غيّر خصوصية
/// الغرفة. يقرؤه كل عضو حاضر، لأن الاسم والمستوى والوقت ليست أسراراً داخل
/// غرفة يعرف بعضها بعضاً أصلاً.
///
/// **ولماذا في ملف منفصل عن الواجهة:** القرارات الخَطِرة هنا ليست الرسم بل
/// **التصنيف والترتيب والسقف والصياغة** — وكلها عرضة لعطل صامت: تبويب يُفرِغ
/// نفسه، أو حدث يُصنَّف في تبويبين فيتكرّر، أو وقت يُعرض بمنطقة زمنية خاطئة
/// فيصير «قبل ٣ ساعات» لحدثٍ وقع هذه اللحظة. ولا يمكن إثبات أي من هذا داخل
/// شاشة تحتاج `BuildContext`. فالقرار هنا، والرسم في `room_detail_dialogs.dart`.
///
/// **وهذا الملف بلا لغة عمداً:** لا يُرجع جملاً عربية بل **مفاتيح وقِيَماً**
/// تمرّ إلى قوالب الترجمة، فتُنطَق الجملة بلغة جهاز المستمع لا بلغة الكاتب.
library;

import '../../shared/models/room_log_event.dart';

/// **نُصدّر الأنواع والتبويبات من هنا أيضاً** لأن مستهلك هذا الملف هو المنطق
/// والاختبار معاً، وكلاهما يحتاج الأنواع. فتصديرها يمنع استيرادين متوازيين
/// يشيخان بالتباعد: من يضيف نوعاً جديداً يقرأ هذا الملف كاملاً بحرسه وتبويباته.
export '../../shared/models/room_log_event_type.dart';
export '../../shared/models/room_log_event.dart' show RoomLogEvent;

/// كل أنواع الأحداث وما ينتمي كل منها إليه من تبويب — **انتماء حصري**.
///
/// **الحصرية شرط لا تحسين:** لو ظهر انضمام في تبويبَي «الانضمام والمغادرة»
/// و«الطرد والحظر» لَعُدّ الحدث مرتين وضاعف السطور على المستمع بلا معلومة
/// جديدة. والاختبار يُثبِت أن كل نوع يظهر في تبويب واحد بالضبط.
///
/// **ولا يوجد نوعان لوضع المتفرج** (`spectatorEnabled`/`Disabled`) وهما
/// موجودان في `RoomModerationEventType`: المستخدم عدّد التبويبات صراحةً ولم
/// يذكر المتفرج فيها. ونوع بلا تبويب يُخيِّر بين كذبين — إخفاؤه فيكذب السجل
/// بغيابه، أو حشره في تبويب لا يخصّه فيضيع فيه. ووضعه **لا يفقد خبره**: يُعلَن
/// صوتياً عند وقوعه كما هو اليوم، ويُرى في قائمة الأعضاء («متفرج») طوال بقائه.
const Map<RoomLogTab, Set<RoomLogEventType>> roomLogTabTypes = {
  RoomLogTab.joinAndLeave: {
    RoomLogEventType.memberJoined,
    RoomLogEventType.memberLeft,
  },
  RoomLogTab.kickAndBan: {
    RoomLogEventType.memberKicked,
    RoomLogEventType.memberBanned,
    RoomLogEventType.memberUnbanned,
  },
  RoomLogTab.voiceMute: {
    RoomLogEventType.memberVoiceMuted,
    RoomLogEventType.memberVoiceUnmuted,
  },
  RoomLogTab.textBlock: {
    RoomLogEventType.memberTextBlocked,
    RoomLogEventType.memberTextUnblocked,
  },
  RoomLogTab.connection: {
    RoomLogEventType.memberConnectionLost,
    RoomLogEventType.memberConnectionRestored,
  },
  RoomLogTab.privacy: {
    RoomLogEventType.privacyMadePublic,
    RoomLogEventType.privacyMadePrivate,
    RoomLogEventType.privacyMadePassword,
  },
  RoomLogTab.ownership: {RoomLogEventType.ownershipTransferred},
};

/// سقف الأحداث **لكل تبويب**.
///
/// **ولماذا لكل تبويب لا للمجموع:** تبويب «الانضمام والمغادرة» هو الأكثر حركةً
/// بفارق كبير — غرفة فيها دورات دخول وخروج كثيرة ستملأ سقفاً مشتركاً وحده،
/// فيبقى تبويب «الطرد والحظر» فارغاً ولو وقع فيه ما يستحق. السقف لكل تبويب
/// يضمن أن التبويب الهادئ يحتفظ بأحداثه النادرة.
const int roomLogMaxEventsPerTab = 100;

/// عدد الأحداث التي يقرؤها تنظيف السجل في **قراءة واحدة**.
///
/// سبعة تبويبات × سقفها ١٠٠ = ٧٠٠، فالقراءة الواحدة تغطي كل تبويب ممتلئ.
/// وهذا هو سبب وجوده: الاستعلام لا يستطيع أن يسأل Firestore «أعطني الفائض
/// عن مئة لكل نوع» بلا فهرس مركّب، فيقرأ سقف المجموع كله ثم يقتطع في الذاكرة.
const int roomLogPruneScanLimit = 700;

/// يُصفّي أحداث تبويب ويحدّها بأحدث [roomLogMaxEventsPerTab] حدث.
///
/// الترتيب الداخلي **تصاعدي بالرقم التسلسلي دائماً**، و[order] يحدّد أيّ
/// الطرفين يبقى عند تجاوز السقف: مع `newestFirst` تُبَقى الأحدث، ومع
/// `oldestFirst` تُبَقى الأقدم — وإلا صار زرّ اسمه «ترتيب» يغيّر **ما يظهر**
/// لا **كيف يظهر**، وهو سلوك لا يتوقّعه المستخدم منه.
///
/// **والقرار يُتخذ قبل القلب لا بعده:** لو قلبنا للعرض ثم اقتطعنا، لاقتطعنا
/// من «أول القائمة» وهي الأحدث بعد القلب — أي لعكسنا نتيجة الزرّ.
List<RoomLogEvent> roomLogEventsForTab({
  required List<RoomLogEvent> events,
  required RoomLogTab tab,
  RoomLogOrder order = RoomLogOrder.newestFirst,
}) {
  final wanted = roomLogTabTypes[tab] ?? const <RoomLogEventType>{};
  if (wanted.isEmpty) return const <RoomLogEvent>[];

  final chronological = events
      .where((event) => wanted.contains(event.type))
      .toList(growable: true)
    ..sort(_compareBySequence);

  final List<RoomLogEvent> kept;
  if (chronological.length <= roomLogMaxEventsPerTab) {
    kept = chronological;
  } else if (order == RoomLogOrder.newestFirst) {
    kept = chronological.sublist(chronological.length - roomLogMaxEventsPerTab);
  } else {
    kept = chronological.sublist(0, roomLogMaxEventsPerTab);
  }

  return order == RoomLogOrder.newestFirst
      ? kept.reversed.toList(growable: false)
      : List<RoomLogEvent>.unmodifiable(kept);
}

/// ترتيب بالرقم التسلسلي، **وبالوقت ثم بالنوع عند التعادل** لأن المقارنة يجب
/// أن تكون كلّية: فرز غير كلّي قد يُنتج ترتيباً مختلفاً في كل بناء على الجهاز
/// نفسه، فيرى المستخدم ترتيباً متغيّراً بلا سبب.
int _compareBySequence(RoomLogEvent left, RoomLogEvent right) {
  final bySequence = left.seq.compareTo(right.seq);
  if (bySequence != 0) return bySequence;
  final byTime = left.occurredAt.compareTo(right.occurredAt);
  if (byTime != 0) return byTime;
  return left.type.index.compareTo(right.type.index);
}

/// هل يوجد حدث في هذا التبويب؟ يُستعمل لكتابة «لا أحداث» بدل نافذة فارغة.
bool roomLogTabHasEvents({
  required List<RoomLogEvent> events,
  required RoomLogTab tab,
}) {
  final wanted = roomLogTabTypes[tab] ?? const <RoomLogEventType>{};
  return events.any((event) => wanted.contains(event.type));
}

/// عدد أحداث كل تبويب، لعرضه بجانب اسمه.
///
/// **ولماذا ننطق العدد:** مستخدم قارئ الشاشة لا يرى أن تبويباً فارغ. فبلا عدد
/// يفتحه ليعرف — ويفتح تبويباً فارغاً سبع مرات في نافذة واحدة. والعدد صفر خبرٌ
/// بذاته: «لا حظر في هذه الغرفة».
Map<RoomLogTab, int> roomLogTabCounts(List<RoomLogEvent> events) {
  final counts = <RoomLogTab, int>{for (final tab in RoomLogTab.values) tab: 0};
  for (final event in events) {
    final tab = roomLogTabForType(event.type);
    if (tab == null) continue;
    counts[tab] = (counts[tab] ?? 0) + 1;
  }
  return counts;
}

/// التبويب الوحيد الذي ينتمي إليه نوع حدث، أو `null` إن لم ينتمِ لأي تبويب.
///
/// **`null` ليست حالة نظرية:** حدث جديد يُضاف للخادم قبل أن يُضاف تبويبه لا
/// يظهر في أي تبويب. والاختبار يحرس ألا يحدث ذلك في هذا الإصدار.
RoomLogTab? roomLogTabForType(RoomLogEventType type) {
  for (final entry in roomLogTabTypes.entries) {
    if (entry.value.contains(type)) return entry.key;
  }
  return null;
}

/// مفتاح الوقت النسبي بلغة **جهاز القارئ**، لا بلغة الخادم.
///
/// يُرجع **مفتاحاً** لا جملة: الترجمة تتولّى الصياغة (`'قبل {count} دقيقة'`).
/// والتقريب متعمَّد — «قبل ٩٠ دقيقة» أصدق رقمياً وأسوأ سمعياً من «قبل ساعتين»،
/// وقارئ الشاشة يمشي على السطر كلمةً كلمة فلا وقت للتفاصيل.
String roomLogRelativeTimeKey({
  required DateTime occurredAt,
  required DateTime now,
}) {
  final difference = now.toUtc().difference(occurredAt.toUtc());

  // **حدث في المستقبل يُقرأ «الآن» لا «بعد كذا»:** انحراف ساعة الجهاز دقيقةً
  // للأمام يجعل حدثاً وقع هذه اللحظة يبدو مستقبلياً، و«بعد دقيقة» خبر كاذب عن
  // حدث مضى. فنسقط إلى «الآن» وهو صادق في الحدّين.
  if (difference.isNegative) return 'now';

  final seconds = difference.inSeconds;
  if (seconds < 60) return 'now';

  final minutes = difference.inMinutes;
  if (minutes < 60) return 'minutes';

  final hours = difference.inHours;
  if (hours < 24) return 'hours';

  final days = difference.inDays;
  if (days < 30) return 'days';

  // **الحدّ على الأيام لا على حاصل القسمة.** `(364 / 30).floor()` يساوي ١٢،
  // فلو فحصنا `months < 12` لسقط ٣٦٤ يوماً إلى «سنوات» قبل أن تكمل السنة —
  // أي أن حدثاً عمره أحد عشر شهراً يُقرأ «قبل سنة». والفحص على الأيام صريح.
  if (days < 365) return 'months';

  return 'years';
}

/// القيمة الرقمية التي تُدسّ في قالب الوقت.
///
/// **مفصولة عن المفتاح عمداً:** القالب يحتاج الرقم، والمفتاح يحتاج المفرد أو
/// الجمع. ولو أُرجعا في نصّ واحد لاحتاج كل مُترجِم أن يفكّ الرقم من الجملة —
/// وهو أول ما ينكسر في العربية (تمييز العدد ثلاث صيغ لا صيغة واحدة برقم).
///
/// **والحدود مطابقة لـ[roomLogRelativeTimeKey] حرفياً:** دالتان بمفتاح واحد
/// لا يجوز أن تختلفا عند الحدّ، وإلا عرض السطر «قبل سنة» والرقم المُدسّ ١٢.
int roomLogRelativeTimeValue({
  required DateTime occurredAt,
  required DateTime now,
}) {
  final difference = now.toUtc().difference(occurredAt.toUtc());
  if (difference.isNegative) return 0;
  final seconds = difference.inSeconds;
  if (seconds < 60) return 0;
  final minutes = difference.inMinutes;
  if (minutes < 60) return minutes;
  final hours = difference.inHours;
  if (hours < 24) return hours;
  final days = difference.inDays;
  if (days < 30) return days;
  if (days < 365) return (days / 30).floor();
  return (days / 365).floor();
}

/// مفتاح صيغة العدد: مفرد، مثنّى، جمع قليل، جمع كثير.
///
/// **العربية تُصرّف العدد على ثلاث حالات، والفرنسية على اثنتين، والإنجليزية
/// على اثنتين.** ولأن الملف بلا لغة نُخرج **تصنيفاً** وتختار كل معجم صيغته:
/// العربية تستعمل الأربع، والإنجليزية تكرّر مفتاح الجمع القليل عند «many».
/// صيغة العدد المطلوبة. **أربع صيغ في العربية لا ثلاث** — والمِفتاح هو
/// القيمة، لأن القالب يختارها.
///
/// **ولماذا `few` مفصولة عن `many` وهي تتشاركان مفتاح الجمع في المعجم؟**
/// لأن العربية تفصل بينهما في النطق: «٣ دقائق» (جمع قِلّة) و«١١ دقيقة»
/// (تمييز مفرد منصوب). فإن أردنا لاحقاً تصحيح العربية وحده، وجدنا الموضع
/// مُعلَّماً لا مطموساً في `many` عامّة. والثلاث الأخرى تُسقط الفرق لأنها
/// لا تعرفه.
String roomLogPluralKey(int value) {
  if (value == 1) return 'one';
  if (value == 2) return 'two';
  if (value >= 3 && value <= 10) return 'few';
  return 'many';
}

/// صيغة العدد كما تُستعمل في المعجم — **ثلاث لا أربع**.
///
/// `few` و`many` تصلان إلى مفتاح الجمع نفسه، لأن المعاجم الأربعة لا تملك
/// صيغة خامسة: العربية تُصرّف «٣ دقائق» و«١١ دقيقة» بالتقدير نفسه في العرض
/// («٥ دقائق» يجوز)، والإنجليزية والفرنسية والإسبانية تقول «5 minutes»
/// في الحالين. **فالجمع مفتاح واحد يخدم الموضعين**، والتفريق محفوظ في
/// `roomLogPluralKey` ليُستعمل عند الحاجة بلا إعادة تصنيف.
enum RoomLogCountForm { one, two, many }

/// تُترجم صيغة `roomLogPluralKey` إلى مفتاح المعجم.
RoomLogCountForm roomLogCountForm(int value) => switch (roomLogPluralKey(value)) {
  'one' => RoomLogCountForm.one,
  'two' => RoomLogCountForm.two,
  _ => RoomLogCountForm.many,
};

/// الأسماء التي يعرفها السجل: معرّف ← اسم، تُبنى من قائمة الأعضاء الحالية.
///
/// **تُمرَّر من الخارج لا تُقرأ هنا:** هذا الملف بلا I/O. والشاشة تبنيها من
/// الغرفة التي تراقبها أصلاً، فلا قراءة إضافية على الشبكة.
Map<String, String> roomLogNamesFromMembers(
  Iterable<({String userId, String displayName})> members,
) {
  final names = <String, String>{};
  for (final member in members) {
    final id = member.userId.trim();
    final name = member.displayName.trim();
    if (id.isNotEmpty && name.isNotEmpty) names[id] = name;
  }
  return names;
}
