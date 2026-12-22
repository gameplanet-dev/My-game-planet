/// اختبار منطق سجل الغرفة — **يُشغَّل بلا Flutter** (`dart run`) لأن الملف
/// المُختبَر خالص بلا I/O وبلا `dart:ui`.
///
/// **ولماذا لا `flutter test`:** محجوب في هذا المشروع بتشخيص موثّق (متغيّر بيئة
/// ناقص ثم `WebSocketException`)، والعمل البديل `tool/run_flutter_script.sh`
/// لا يلزم هنا لأن لا شيء في هذا المنطق يحتاج محرّك الواجهة.
///
/// **وما يُثبِته هذا الملف:** الانتماء الحصري للتبويبات (لا حدث يُعدّ مرتين)،
/// وأن السقف يقتطع من الطرف الصحيح حسب زرّ الترتيب، وأن الترتيب بالرقم
/// التسلسلي لا بساعة الجهاز، وأن الانحراف المستقبلي لا يُنتج «بعد كذا»، وأن
/// الأسماء تُحلّ لحظة العرض فلا يُجمَّد اسم قديم، وأن كل تبويب مُعلن يملك نوعاً
/// واحداً على الأقل (تبويب بلا نوع = زرّ لا يفتح شيئاً أبداً).
library;

import 'dart:io';

import 'package:gameplanet/src/core/rooms/room_log_logic.dart';

int _passed = 0;
int _failed = 0;

void _check(String name, bool condition, [String? detail]) {
  if (condition) {
    _passed++;
    return;
  }
  _failed++;
  stdout.writeln('  ✗ $name${detail == null ? '' : ' — $detail'}');
}

void _section(String title) => stdout.writeln('\n── $title');

RoomLogEvent _event({
  required int seq,
  required RoomLogEventType type,
  String actorId = 'u1',
  String actorName = 'سعد',
  String targetId = '',
  String targetName = '',
  int secondsAgo = 0,
  Map<String, String> details = const {},
}) => RoomLogEvent(
  seq: seq,
  type: type,
  actorId: actorId,
  actorName: actorName,
  targetId: targetId,
  targetName: targetName,
  occurredAt: DateTime.utc(2026, 9, 14, 12, 0, 0).subtract(Duration(seconds: secondsAgo)),
  details: details,
);

void main() {
  stdout.writeln('اختبار منطق سجل الغرفة');
  stdout.writeln('=' * 56);

  // ── ١. الانتماء الحصري للتبويبات ────────────────────────────────────────
  _section('١. الانتماء الحصري');
  {
    // كل نوع مُعلن يجب أن ينتمي إلى تبويب واحد بالضبط. القراءة هنا من
    // `roomLogTabTypes` نفسه لا من نسخة مكرّرة، لأن نسخةً مكرّرة تُختبَر
    // بدل الأصل: تُثبِت أن النسخة سليمة والأصل معطوب.
    for (final type in RoomLogEventType.values) {
      final owners = roomLogTabTypes.entries
          .where((entry) => entry.value.contains(type))
          .map((entry) => entry.key)
          .toList();
      _check(
        '${type.name} ينتمي إلى تبويب واحد',
        owners.length == 1,
        'وجد ${owners.length}: ${owners.map((t) => t.name).join(", ")}',
      );
    }

    // الاتجاه الآخر: كل تبويب معلن يجب أن يملك نوعاً واحداً على الأقل، وإلا
    // فهو زرٌّ في نافذة الاختيارات لا يفتح إلا «لا أحداث» في كل مرة.
    for (final tab in RoomLogTab.values) {
      final types = roomLogTabTypes[tab];
      _check(
        'التبويب ${tab.name} يملك نوعاً على الأقل',
        types != null && types.isNotEmpty,
        'الخريطة لا تحمل هذا التبويب',
      );
    }

    // ولا نوع معلن يبقى بلا تبويب: هذا هو ما يجعل حدثاً جديداً يُخفي نفسه من
    // كل التبويبات فيبدو السجل ناقضاً لنفسه أمام المستخدم.
    final mapped = roomLogTabTypes.values.expand((types) => types).toSet();
    final unmapped = RoomLogEventType.values
        .where((type) => !mapped.contains(type))
        .toList();
    _check(
      'لا نوع أحداث بلا تبويب',
      unmapped.isEmpty,
      'أنواع يتيمة: ${unmapped.map((t) => t.name).join(", ")}',
    );
  }

  // ── ٢. التصفية ─────────────────────────────────────────────────────────
  _section('٢. التصفية');
  {
    final events = [
      _event(seq: 1, type: RoomLogEventType.memberJoined, actorName: 'سعد'),
      _event(seq: 2, type: RoomLogEventType.memberKicked, targetName: 'محمد'),
      _event(seq: 3, type: RoomLogEventType.memberLeft, actorName: 'محمد'),
      _event(seq: 4, type: RoomLogEventType.memberBanned, targetName: 'خالد'),
      _event(seq: 5, type: RoomLogEventType.privacyMadePublic),
    ];

    final join = roomLogEventsForTab(
      events: events,
      tab: RoomLogTab.joinAndLeave,
    );
    _check('تبويب الانضمام والمغادرة يأخذ حدثين', join.length == 2);
    _check('حدث الانضمام في تبويبه', join.any((e) => e.type == RoomLogEventType.memberJoined));
    _check('حدث المغادرة في تبويبه', join.any((e) => e.type == RoomLogEventType.memberLeft));
    _check(
      'الحدث لا يتسرّب إلى تبويب غريب',
      !join.any((e) => e.type == RoomLogEventType.memberKicked),
    );

    final kick = roomLogEventsForTab(events: events, tab: RoomLogTab.kickAndBan);
    _check('تبويب الطرد والحظر يأخذ حدثين', kick.length == 2);

    final privacy = roomLogEventsForTab(events: events, tab: RoomLogTab.privacy);
    _check('تبويب الخصوصية يأخذ حدثاً واحداً', privacy.length == 1);

    final empty = roomLogEventsForTab(events: events, tab: RoomLogTab.ownership);
    _check('تبويب بلا أحداث يُرجع قائمة فارغة', empty.isEmpty);

    // المجموع عبر التبويبات = عدد الأحداث، لا أكثر: هذا هو القياس المباشر
    // لغياب التكرار. لو انتمى حدث لتبويبين لصار المجموع أكبر من الأصل.
    var total = 0;
    for (final tab in RoomLogTab.values) {
      total += roomLogEventsForTab(events: events, tab: tab).length;
    }
    _check('مجموع التبويبات = عدد الأحداث', total == events.length, 'المجموع $total مقابل ${events.length}');
  }

  // ── ٣. الترتيب ─────────────────────────────────────────────────────────
  _section('٣. الترتيب');
  {
    final events = [
      _event(seq: 3, type: RoomLogEventType.memberJoined, actorName: 'ثالث', secondsAgo: 10),
      _event(seq: 1, type: RoomLogEventType.memberJoined, actorName: 'أول', secondsAgo: 900),
      _event(seq: 2, type: RoomLogEventType.memberJoined, actorName: 'ثاني', secondsAgo: 500),
    ];

    // **الترتيب بالرقم التسلسلي لا بالوقت.** الأوقات هنا مقلوبة عمداً عن
    // التسلسل (٣ هو الأحدث وقتاً وأعلى رقماً) فلا يمكن للفرز الزمني أن يُنتج
    // النتيجة الصحيحة بالمصادفة. والجهاز المنحرف ساعته يُنتج هذه الحالة
    // بالضبط، فالاختبار يحاكيها مباشرة.
    final newest = roomLogEventsForTab(
      events: events,
      tab: RoomLogTab.joinAndLeave,
      order: RoomLogOrder.newestFirst,
    );
    _check('الأحدث أولاً: التسلسل ٣ أولاً', newest.first.seq == 3, 'وجد ${newest.first.seq}');
    _check('الأحدث أولاً: التسلسل ١ أخيراً', newest.last.seq == 1, 'وجد ${newest.last.seq}');

    final oldest = roomLogEventsForTab(
      events: events,
      tab: RoomLogTab.joinAndLeave,
      order: RoomLogOrder.oldestFirst,
    );
    _check('الأقدم أولاً: التسلسل ١ أولاً', oldest.first.seq == 1, 'وجد ${oldest.first.seq}');
    _check('الأقدم أولاً: التسلسل ٣ أخيراً', oldest.last.seq == 3, 'وجد ${oldest.last.seq}');

    // والوجهان قائمتان على المصدر نفسه: زرّ الترتيب لا يُغيّر المحتوى.
    _check('الوجهان بنفس العدد', newest.length == oldest.length);
    _check(
      'الوجهان بنفس المجموعة',
      newest.map((e) => e.seq).toSet().containsAll(oldest.map((e) => e.seq)),
    );
  }

  // ── ٤. السقف ───────────────────────────────────────────────────────────
  _section('٤. السقف لكل تبويب');
  {
    // ١٥٠ حدث انضمام + ٥ طرد: السقف لكل تبويب يعني أن الطرد الخمسة **يبقون
    // كلهم** ولو غرق تبويب الانضمام. وهذا هو سبب اختياره: سقف مشترك كان
    // سيُفرغ الطرد تماماً.
    final events = <RoomLogEvent>[
      for (var i = 1; i <= 150; i++)
        _event(seq: i, type: RoomLogEventType.memberJoined, actorName: 'عضو $i'),
      for (var i = 151; i <= 155; i++)
        _event(seq: i, type: RoomLogEventType.memberKicked, targetName: 'مطرود $i'),
    ];

    final join = roomLogEventsForTab(events: events, tab: RoomLogTab.joinAndLeave);
    _check('تبويب الانضمام مقتطع إلى السقف', join.length == roomLogMaxEventsPerTab, 'وجد ${join.length}');

    final kick = roomLogEventsForTab(events: events, tab: RoomLogTab.kickAndBan);
    _check('تبويب الطرد لم يقتطع (خمسة تحت السقف)', kick.length == 5, 'وجد ${kick.length}');

    // مع «الأحدث أولاً» يُبقي الاقتطاع الأحدث: آخر ١٠٠ تسلسل (٥١..١٥٠).
    final newestFirst = roomLogEventsForTab(
      events: events,
      tab: RoomLogTab.joinAndLeave,
      order: RoomLogOrder.newestFirst,
    );
    _check('الأحدث أولاً يُبقي الأحدث', newestFirst.first.seq == 150, 'وجد ${newestFirst.first.seq}');
    _check('الأحدث أولاً يقتطع الأقدم', newestFirst.last.seq == 51, 'وجد ${newestFirst.last.seq}');
    _check(
      'الأحدث أولاً لا يحتفظ بالتسلسل ١',
      !newestFirst.any((e) => e.seq == 1),
    );

    // مع «الأقدم أولاً» يُبقي الاقتطاع الأقدم: أول ١٠٠ تسلسل (١..١٠٠). وهذا
    // هو السلوك الذي يجعل الزرّ يغيّر **ما يظهر** لا **كيف يظهر** — والاختبار
    // يُثبِته صراحةً كي لا يبدو لاحقاً عطلاً يُصلَح.
    final oldestFirst = roomLogEventsForTab(
      events: events,
      tab: RoomLogTab.joinAndLeave,
      order: RoomLogOrder.oldestFirst,
    );
    _check('الأقدم أولاً يُبقي الأقدم', oldestFirst.first.seq == 1, 'وجد ${oldestFirst.first.seq}');
    _check('الأقدم أولاً يقتطع الأحدث', oldestFirst.last.seq == 100, 'وجد ${oldestFirst.last.seq}');
    _check(
      'الأقدم أولاً لا يحتفظ بالتسلسل ١٥٠',
      !oldestFirst.any((e) => e.seq == 150),
    );

    // عند عدم التجاوز لا يُقتطع شيء بالطرفين. **والمقارنة على المجموعة لا على
    // التسلسل:** الترتيب يجب أن يختلف بين الوجهين، فمقارنة التسلسل نصاً كانت
    // ستُثبِت أن زرّ الترتيب لا يعمل. الصحيح أن نسأل: هل بقي كل حدث في كلا
    // الوجهين؟
    final small = [
      _event(seq: 1, type: RoomLogEventType.memberJoined),
      _event(seq: 2, type: RoomLogEventType.memberLeft),
    ];
    final smallNewest = roomLogEventsForTab(
      events: small,
      tab: RoomLogTab.joinAndLeave,
      order: RoomLogOrder.newestFirst,
    );
    final smallOldest = roomLogEventsForTab(
      events: small,
      tab: RoomLogTab.joinAndLeave,
      order: RoomLogOrder.oldestFirst,
    );
    _check('بلا تجاوز: الوجهان بنفس المجموعة', smallNewest.map((e) => e.seq).toSet().containsAll(smallOldest.map((e) => e.seq)));
    _check('بلا تجاوز: لا اقتطاع', smallNewest.length == 2 && smallOldest.length == 2);
    _check(
      'بلا تجاوز: الوجهان بمجموعتين متساويتين',
      smallNewest.map((e) => e.seq).toSet().difference(smallOldest.map((e) => e.seq).toSet()).isEmpty,
    );
    // وزرّ الترتيب يعمل فعلاً: الوجهان مختلفان في التسلسل (لا مجرّد متطابقين).
    _check(
      'زرّ الترتيب يقلب التسلسل',
      smallNewest.map((e) => e.seq).join(',') != smallOldest.map((e) => e.seq).join(','),
      '${smallNewest.map((e) => e.seq).join(",")} مقابل ${smallOldest.map((e) => e.seq).join(",")}',
    );
  }

  // ── ٥. العدّاد ─────────────────────────────────────────────────────────
  _section('٥. عدّاد التبويبات');
  {
    final events = [
      _event(seq: 1, type: RoomLogEventType.memberJoined),
      _event(seq: 2, type: RoomLogEventType.memberLeft),
      _event(seq: 3, type: RoomLogEventType.memberKicked),
      _event(seq: 4, type: RoomLogEventType.privacyMadePublic),
      _event(seq: 5, type: RoomLogEventType.privacyMadePrivate),
      _event(seq: 6, type: RoomLogEventType.privacyMadePassword),
    ];
    final counts = roomLogTabCounts(events);

    _check('عدّاد الانضمام والمغادرة = ٢', counts[RoomLogTab.joinAndLeave] == 2, 'وجد ${counts[RoomLogTab.joinAndLeave]}');
    _check('عدّاد الطرد والحظر = ١', counts[RoomLogTab.kickAndBan] == 1, 'وجد ${counts[RoomLogTab.kickAndBan]}');
    _check('عدّاد الخصوصية = ٣', counts[RoomLogTab.privacy] == 3, 'وجد ${counts[RoomLogTab.privacy]}');
    _check('تبويب فارغ عدّاده صفر لا غائب', counts[RoomLogTab.ownership] == 0);
    _check('كل تبويب له عدّاد', counts.length == RoomLogTab.values.length);

    // مجموع العدّادات = مجموع الأحداث: نفس قياس عدم التكرار من زاوية أخرى.
    final sum = counts.values.fold<int>(0, (a, b) => a + b);
    _check('مجموع العدّادات = عدد الأحداث', sum == events.length, 'المجموع $sum مقابل ${events.length}');

    _check(
      'وجود حدث في تبويب صحيح',
      roomLogTabTabHasEventsHelper(events, RoomLogTab.privacy),
    );
    _check(
      'غياب حدث في تبويب فارغ',
      !roomLogTabTabHasEventsHelper(events, RoomLogTab.ownership),
    );
  }

  // ── ٦. الوقت النسبي ─────────────────────────────────────────────────────
  _section('٦. الوقت النسبي');
  {
    final now = DateTime.utc(2026, 9, 14, 12, 0, 0);
    String key(int secondsAgo) => roomLogRelativeTimeKey(
      occurredAt: now.subtract(Duration(seconds: secondsAgo)),
      now: now,
    );
    int value(int secondsAgo) => roomLogRelativeTimeValue(
      occurredAt: now.subtract(Duration(seconds: secondsAgo)),
      now: now,
    );

    _check('صفر ثانية ← الآن', key(0) == 'now', key(0));
    _check('٥٩ ثانية ← الآن', key(59) == 'now', key(59));
    _check('٦٠ ثانية ← دقائق', key(60) == 'minutes', key(60));
    _check('٣٥٩٩ ثانية ← دقائق', key(3599) == 'minutes', key(3599));
    _check('٣٦٠٠ ثانية ← ساعات', key(3600) == 'hours', key(3600));
    _check('٨٦٣٩٩ ثانية ← ساعات', key(86399) == 'hours', key(86399));
    _check('٨٦٤٠٠ ثانية ← أيام', key(86400) == 'days', key(86400));
    _check('٢٩ يوماً ← أيام', key(29 * 86400) == 'days', key(29 * 86400));
    _check('٣٠ يوماً ← أشهر', key(30 * 86400) == 'months', key(30 * 86400));
    // **٣٦٤ يوماً شهرٌ لا سنة.** هذا هو موضع العطل الذي كشفه الاختبار:
    // `(364 / 30).floor()` يساوي ١٢، فكان الفرع `months < 12` يسقط إلى
    // «سنوات» قبل أن تكمل السنة. والحدّ الآن على الأيام صريحاً.
    _check('٣٦٤ يوماً ← أشهر لا سنوات', key(364 * 86400) == 'months', key(364 * 86400));
    _check('٣٠٠ يوماً ← أشهر', key(300 * 86400) == 'months', key(300 * 86400));
    _check('٣٦٥ يوماً ← سنوات', key(365 * 86400) == 'years', key(365 * 86400));

    _check('القيمة عند ٩٠ ثانية = دقيقة واحدة', value(90) == 1, 'وجد ${value(90)}');
    _check('القيمة عند ساعتين = ٢', value(7200) == 2, 'وجد ${value(7200)}');
    _check('القيمة عند دقيقتين = ٢', value(120) == 2, 'وجد ${value(120)}');
    _check('القيمة عند ٥ دقائق = ٥', value(300) == 5, 'وجد ${value(300)}');
    _check('القيمة للأشهر = عددها', value(90 * 86400) == 3, 'وجد ${value(90 * 86400)}');

    // **انحراف الساعة المستقبلي.** حدث «بعد دقيقة» بحسب ساعة الجهاز: هذا ما
    // ينتجه جهاز ساعته متقدّمة. لا يجوز أن يصير «بعد كذا» ولا أن يسقط الحدث.
    final future = roomLogRelativeTimeKey(
      occurredAt: now.add(const Duration(seconds: 90)),
      now: now,
    );
    _check('حدث مستقبلي ← الآن لا «بعد كذا»', future == 'now', future);
    _check(
      'قيمة الحدث المستقبلي صفر',
      roomLogRelativeTimeValue(occurredAt: now.add(const Duration(hours: 3)), now: now) == 0,
    );

    // المنطقة الزمنية: `now` محلي و`occurredAt` UTC ⇒ الفرق يجب أن يكون
    // صحيحاً. هذا هو العطل الصامت الذي يجعل حدثاً وقع هذه اللحظة يبدو
    // «قبل ٣ ساعات» في بلد فرق توقيته ٣ ساعات.
    final localNow = now.toLocal();
    final utcEvent = now.toUtc().subtract(const Duration(seconds: 30));
    _check(
      'خلط UTC ومحلي لا يشوّه الفرق',
      roomLogRelativeTimeKey(occurredAt: utcEvent, now: localNow) == 'now',
      roomLogRelativeTimeKey(occurredAt: utcEvent, now: localNow),
    );
    _check(
      'خلط UTC ومحلي: ٣ ساعات تبقى ٣ ساعات',
      roomLogRelativeTimeValue(
            occurredAt: now.toUtc().subtract(const Duration(hours: 3)),
            now: localNow,
          ) ==
          3,
    );
  }

  // ── ٧. صيغة العدد ───────────────────────────────────────────────────────
  _section('٧. صيغة العدد');
  {
    _check('١ ← مفرد', roomLogPluralKey(1) == 'one', roomLogPluralKey(1));
    _check('٢ ← مثنّى', roomLogPluralKey(2) == 'two', roomLogPluralKey(2));
    _check('٣ ← جمع قليل', roomLogPluralKey(3) == 'few', roomLogPluralKey(3));
    _check('١٠ ← جمع قليل', roomLogPluralKey(10) == 'few', roomLogPluralKey(10));
    _check('١١ ← جمع كثير', roomLogPluralKey(11) == 'many', roomLogPluralKey(11));
    _check('١٠٠ ← جمع كثير', roomLogPluralKey(100) == 'many', roomLogPluralKey(100));
    _check('٠ ← جمع كثير', roomLogPluralKey(0) == 'many', roomLogPluralKey(0));

    // **وصيغة المعجم ثلاث لا أربع.** `few` و`many` تصلان إلى الجمع نفسه،
    // لأن المعاجم لا تملك صيغة خامسة. والتفريق محفوظ في `roomLogPluralKey`
    // ليُستعمل عند الحاجة. فلو انكسر الجسر هنا ظهر في الواجهة **مفتاح
    // خام** بدل الجملة (لأن `roomLogCountForm` لا تُرجع قيمة معروفة).
    _check(
      'مفرد ← صيغة المعجم',
      roomLogCountForm(1) == RoomLogCountForm.one,
      roomLogCountForm(1).name,
    );
    _check(
      'مثنّى ← صيغة المعجم',
      roomLogCountForm(2) == RoomLogCountForm.two,
      roomLogCountForm(2).name,
    );
    _check(
      '٣ (جمع قليل) ← جمع المعجم',
      roomLogCountForm(3) == RoomLogCountForm.many,
      roomLogCountForm(3).name,
    );
    _check(
      '١١ (جمع كثير) ← جمع المعجم',
      roomLogCountForm(11) == RoomLogCountForm.many,
      roomLogCountForm(11).name,
    );
    // وكل قيمة ممكنة تُنتج صيغة معروفة — وإلا ظهر مفتاح خام على الشاشة.
    for (final value in [0, 1, 2, 3, 10, 11, 100, 365]) {
      final form = roomLogCountForm(value);
      _check(
        'قيمة $value لها صيغة معجم',
        form == RoomLogCountForm.one ||
            form == RoomLogCountForm.two ||
            form == RoomLogCountForm.many,
        form.name,
      );
    }
  }

  // ── ٨. حلّ الأسماء ─────────────────────────────────────────────────────
  _section('٨. حلّ الأسماء');
  {
    // عضو غيّر اسمه: السجل يحمل الاسم القديم، والقائمة الحالية تحمل الجديد.
    // **يجب أن يظهر الجديد** — وإلا بدا الاسم القديم صحيحاً وهو خطأ.
    final renamed = _event(
      seq: 1,
      type: RoomLogEventType.memberJoined,
      actorId: 'u7',
      actorName: 'الاسم القديم',
    );
    final names = {'u7': 'الاسم الجديد'};
    _check('الاسم الحالي يفوز على المخزَّن', renamed.nameFor('u7', names) == 'الاسم الجديد', renamed.nameFor('u7', names));

    // عضو غادر فحُذفت وثيقته: لا اسم حالي، فنرجع إلى المخزَّن — وهذا هو
    // سبب بقاء `actorName`/`targetName` في النموذج رغم عدم استعمالهما عادةً.
    _check('السقوط إلى المخزَّن عند غياب الحالي', renamed.nameFor('u7', const {}) == 'الاسم القديم', renamed.nameFor('u7', const {}));

    // اسم فارغ في القائمة الحالية لا يجوز أن يُطمس به المخزَّن: العضو قد
    // يبدو بلا اسم لحظة تحديث الوثيقة، و«» أسوأ من اسم قديم.
    _check('الاسم الفارغ لا يطمس المخزَّن', renamed.nameFor('u7', const {'u7': '   '}) == 'الاسم القديم');

    // معرّف مجهول تماماً لا يُنتج اسماً وهمياً.
    _check('معرّف مجهول ← نص فارغ', renamed.nameFor('u99', const {}) == '');
    _check('معرّف فارغ ← نص فارغ', renamed.nameFor('', names) == '');

    // الهدف له حلّه الخاص.
    final kicked = _event(
      seq: 2,
      type: RoomLogEventType.memberKicked,
      actorId: 'owner1',
      actorName: 'المالك',
      targetId: 'u9',
      targetName: 'المطرود القديم',
    );
    _check('اسم الهدف يُحلّ من الحالي', kicked.nameFor('u9', const {'u9': 'المطرود الجديد'}) == 'المطرود الجديد');
    _check('اسم الهدف يسقط للمخزَّن', kicked.nameFor('u9', const {}) == 'المطرود القديم');
    _check('اسم الفاعل واسم الهدف لا يختلطان', kicked.nameFor('owner1', const {}) == 'المالك');

    final names2 = roomLogNamesFromMembers([
      (userId: 'a', displayName: 'أحمد'),
      (userId: 'b', displayName: '  بدر  '),
      (userId: '', displayName: 'بلا معرّف'),
      (userId: 'c', displayName: '   '),
    ]);
    _check('البناء من الأعضاء يتجاهل الفارغ', names2.length == 2, 'وجد ${names2.length}');
    _check('البناء يقصّ الفراغات', names2['b'] == 'بدر', names2['b']);
  }

  // ── ٩. فكّ الترميز ─────────────────────────────────────────────────────
  _section('٩. فكّ الترميز');
  {
    final data = {
      'seq': 42,
      'type': 'memberKicked',
      'actorId': 'owner1',
      'actorName': 'المالك',
      'targetId': 'u9',
      'targetName': 'محمد',
      'occurredAt': '2026-09-14T12:00:00.000Z',
      'details': {'reason': 'spam'},
    };
    final event = RoomLogEvent.fromData(data);
    _check('التسلسل يُقرأ', event.seq == 42, '${event.seq}');
    _check('النوع يُقرأ', event.type == RoomLogEventType.memberKicked);
    _check('الوقت يُقرأ UTC', event.occurredAt.isUtc);
    _check('الوقت صحيح', event.occurredAt.year == 2026 && event.occurredAt.month == 9);
    _check('التفاصيل تُقرأ', event.reasonKey == 'spam', event.reasonKey);

    // ذهاب وإياب كامل: ما يُكتب يُقرأ بنفس المعنى.
    final roundTrip = RoomLogEvent.fromData(event.toData());
    _check('ذهاب وإياب: التسلسل', roundTrip.seq == event.seq);
    _check('ذهاب وإياب: النوع', roundTrip.type == event.type);
    _check('ذهاب وإياب: الفاعل', roundTrip.actorId == event.actorId);
    _check('ذهاب وإياب: الهدف', roundTrip.targetId == event.targetId);
    _check('ذهاب وإياب: الوقت', roundTrip.occurredAt == event.occurredAt);
    _check('ذهاب وإياب: السبب', roundTrip.reasonKey == event.reasonKey);

    // حقول ناقصة لا تُسقط الفكّ: وثيقة قديمة أو جزئية يجب ألا تُفشل السجل
    // كله، ولا أن تُنتج وقتاً صحيحاً زائفاً.
    final sparse = RoomLogEvent.fromData(const {'type': 'memberJoined'});
    _check('حدث ناقص يُفكّ بلا انفجار', sparse.type == RoomLogEventType.memberJoined);
    _check('حدث ناقص: التسلسل صفر', sparse.seq == 0);
    _check('حدث ناقص: الوقت حقبة', sparse.occurredAt.millisecondsSinceEpoch == 0);
    _check('حدث ناقص: لا تفاصيل', sparse.details.isEmpty);

    // نوع مجهول لا يُسقَط: يُصنَّف أعمّ تبويب ويبقى مرئياً.
    final unknown = RoomLogEvent.fromData(const {'type': 'somethingNewFromAFutureDb', 'seq': 5});
    _check(
      'النوع المجهول لا يُسقَط',
      roomLogTabForType(unknown.type) != null,
    );
    _check('النوع المجهول يبقى ظاهراً', unknown.type == RoomLogEventType.memberJoined);
  }

  // ── ١٠. الثبات مع التعادل ──────────────────────────────────────────────
  _section('١٠. الثبات');
  {
    // تسلسل متعادل: الفرز يجب أن يبقى كلّياً وإلا اختلف الترتيب بين بناءين
    // على الجهاز نفسه، فيرى المستخدم ترتيباً مختلفاً في كل مرة يفتح السجل.
    final tied = [
      _event(seq: 5, type: RoomLogEventType.memberJoined, actorName: 'ب', secondsAgo: 100),
      _event(seq: 5, type: RoomLogEventType.memberLeft, actorName: 'أ', secondsAgo: 100),
      _event(seq: 5, type: RoomLogEventType.memberJoined, actorName: 'ج', secondsAgo: 100),
    ];
    final first = roomLogEventsForTab(events: tied, tab: RoomLogTab.joinAndLeave, order: RoomLogOrder.oldestFirst)
        .map((e) => e.type.name)
        .join(',');
    final second = roomLogEventsForTab(events: tied.reversed.toList(), tab: RoomLogTab.joinAndLeave, order: RoomLogOrder.oldestFirst)
        .map((e) => e.type.name)
        .join(',');
    _check('الترتيب مستقرّ مع التعادل التام', first == second, '$first مقابل $second');
  }

  stdout.writeln('\n${'=' * 56}');
  if (_failed == 0) {
    stdout.writeln('النتيجة: $_passed نجح، صفر فشل.');
  } else {
    stdout.writeln('النتيجة: $_passed نجح، $_failed فشل.');
  }
  stdout.writeln('=' * 56);

  if (_failed > 0) exitCode = 1;
}

bool roomLogTabTabHasEventsHelper(List<RoomLogEvent> events, RoomLogTab tab) =>
    roomLogTabHasEvents(events: events, tab: tab);
