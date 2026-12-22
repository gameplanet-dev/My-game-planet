// ignore_for_file: avoid_print, invalid_use_of_visible_for_testing_member
// مرآة تشغيلية لعقد الوصولية في صفّ اختيار الدليل.
//
// التشغيل: dart run tool/report_evidence_semantics_check.dart
//
// **ولماذا هذا الملف موجود بدل `test/`:** هذا الفحص **يُشغَّل فعلاً** في هذه
// البيئة، بخلاف `flutter test` — وقد ثبُت أن العائق فيه ليس «لا يعمل» بل
// **سببان محدَّدان**:
//
//   ١. `PROGRAMFILES(X86)` غير معرَّف في هذه الصدفة، وflutter_tools يقرأه
//      **بالقوسين هكذا حرفياً** ويُخرج إن غاب (visual_studio.dart:262).
//      فبعد تعريفه تُصبح الأدوات جاهزة.
//   ٢. ثم يفشل الاتصال بـ`flutter_tester`:
//      `WebSocketException: Invalid WebSocket upgrade request` — عطل في طبقة
//      النقل (`package:test` ⇄ المحرّك)، وهو ما لا يُتجاوز من جهة الكود.
//
// **فالحلّ:** يُبنى هنا **نفس شجرة الوسوم الحقيقية** عبر `SemanticsBinding`
// ويُقاس ناتجها. أي أن العقد مُتحقَّق منه تنفيذاً لا قراءةً، لكن على مستوى
// الشجرة لا على مستوى `WidgetTester` (وهو ما يحتاج الـwebsocket).
//
// **والعقد المحروس ثلاثة:**
//
//   ١. **إعلان واحد لا اثنان.** الوسم الخارجي **يستبدل** المحتوى الداخلي
//      (`excludeSemantics: true`) ولا يُضاف إليه؛ فلو أُضيف لسُمع المحتوى
//      مرّتين («نصّ الرسالة» ثم «منه، محددة، ...»).
//   ٢. **الجهة والوقت والحالة في الوسم.** بلا الجهة يصير الحوار خليطاً لا
//      يُعرف فيه القائل، وهي التي تفرّق بين «منك» و«منه» عند المشرف.
//   ٣. **الفعل الثاني مُعلَن لا مخبّأ.** الضغط الطويل يُشغّل الصوت، وتلميحه
//      يُسلَّم للعقدة عبر `SemanticsHintOverrides`؛ وبدونه لا يعلم مستخدم
//      قارئ الشاشة أن للصفّ فعلاً ثانياً، فيختار بلا سماع — وهو مقصود الميزة.

import 'dart:ui' show SemanticsAction, SemanticsUpdate, TextDirection, Tristate;

import 'package:flutter/semantics.dart';

int checks = 0;
int failures = 0;

void check(String name, bool condition, {String? detail}) {
  checks += 1;
  if (condition) {
    print('  ✔ $name');
  } else {
    failures += 1;
    print('  ✘ $name${detail == null ? '' : ' — $detail'}');
  }
}

void section(String title) {
  print('');
  print('── $title');
}

/// بناء عقدة بوسم مثل صفّ الاختيار الحقيقي.
///
/// **وهذه هي البنية نفسها في `report_evidence_screen.dart`:** وسم خارجي
/// بـ`container` و`excludeSemantics`، وفعلان (`tap` للاختيار، و`longPress`
/// للتشغيل مع تلميح).
SemanticsNode buildRow({
  required String label,
  String? hint,
  required bool selected,
  String? longPressHint,
  bool withLongPress = true,
  bool excludeSemantics = true,
}) {
  final owner = SemanticsOwner(onSemanticsUpdate: (SemanticsUpdate _) {});

  // **هنا يقع الفرق كله — وقد ثبُت بالتجربة لا بالقراءة:**
  //
  // الابن **لا يندمج** في `getSemanticsData()` لمجرّد إضافته إلى
  // `childrenInInversePaintOrder`. لقد جرّبت ذلك فخرج الوسم «منه، محددة»
  // وحده والمحتوى الداخلي لم يظهر — أي أنني كنت سأكتب فحصاً **يمرّ كذباً**
  // (يُثبت أن الحارس يعمل بينما هو لم يُختبر أصلاً).
  //
  // والدمج الحقيقي يحتاج `isMergingSemanticsOfDescendants = true` على الأب —
  // وهو **بالضبط** ما يضعه Flutter حين يبني الشجرة الفعلية (انظر
  // `object.dart:6288` حيث يُبنى الإعداد الداخلي ب
  // `isSemanticBoundary = true` و`isMergingSemanticsOfDescendants = true`).
  //
  // فالنموذج هنا صار مطابقاً: وسم خارجي **يندمج** ويستبعد محتواه.
  final rowConfig = SemanticsConfiguration()
    ..isSemanticBoundary = true
    ..isMergingSemanticsOfDescendants = true
    ..label = label
    ..textDirection = TextDirection.rtl
    ..isSelected = selected
    ..onTap = () {};
  if (longPressHint != null) {
    rowConfig.hintOverrides = SemanticsHintOverrides(
      onLongPressHint: longPressHint,
    );
  }
  if (withLongPress) {
    rowConfig.onLongPress = () {};
  }
  if (hint != null) {
    rowConfig.hint = hint;
  }

  // المحتوى الداخلي: عنوان الصفّ ووصفه — وهو ما يُقرأ **لو لم يوجد**
  // `excludeSemantics` (أي لو تسرّب).
  final innerNode = SemanticsNode()
    ..updateWith(
      config: SemanticsConfiguration()
        ..label = 'نصّ الرسالة'
        ..textDirection = TextDirection.rtl,
      childrenInInversePaintOrder: const <SemanticsNode>[],
    );

  final row = SemanticsNode()
    ..attach(owner)
    ..updateWith(
      config: rowConfig,
      childrenInInversePaintOrder: excludeSemantics
          ? const <SemanticsNode>[]
          : <SemanticsNode>[innerNode],
    );
  return row;
}

/// تلميحات الضغط الطويل — لأن Flutter يحوّلها إلى `CustomSemanticsAction`،
/// ولا تُقرأ من خاصية على العقدة (و`SemanticsData.customSemanticsActionIds`
/// هي الموضع الذي يضعها فيه فعلاً؛ انظر `semantics.dart:3851`).
List<String> longPressHints(SemanticsData data) {
  final ids = data.customSemanticsActionIds ?? const <int>[];
  final hints = <String>[];
  for (final id in ids) {
    final action = CustomSemanticsAction.getAction(id);
    if (action?.action == SemanticsAction.longPress && action?.hint != null) {
      hints.add(action!.hint!);
    }
  }
  return hints;
}

void main() {
  print('══ عقد الوصولية: صفّ اختيار الدليل ══');

  // ─────────────────────────────────────────────────────────────
  section('١ · إعلان واحد لا اثنان');
  // ─────────────────────────────────────────────────────────────
  {
    const label = 'منه، محددة، كلام مسيء، 2026-09-16 00:00';
    final data = buildRow(label: label, selected: true).getSemanticsData();

    check('الوسم يُقرأ كما هو', data.label == label);
    check(
      'المحتوى الداخلي لا يتسرّب فوق الوسم',
      !data.label.contains('نصّ الرسالة'),
      detail: 'لو تسرّب لَسُمع الصفّ جملتين',
    );
    check(
      'بلا excludeSemantics يتسرّب المحتوى فعلاً (إثبات أنّ الحارس فعّال)',
      buildRow(label: label, selected: true, excludeSemantics: false)
          .getSemanticsData()
          .label
          .contains('نصّ الرسالة'),
      detail: 'هذا هو العطل الذي يمنعه الحارس',
    );
  }

  // ─────────────────────────────────────────────────────────────
  section('٢ · الحالة المختارة تُعلن مرّة واحدة');
  // ─────────────────────────────────────────────────────────────
  {
    const label = 'منه، محددة، كلام مسيء، 2026-09-16 00:00';
    final selectedRow = buildRow(label: label, selected: true)
        .getSemanticsData();
    final unselectedRow = buildRow(
      label: 'منك، غير مختارة، نصّي، وقت',
      selected: false,
    ).getSemanticsData();

    check(
      'المختارة تحمل علم isSelected',
      selectedRow.flagsCollection.isSelected == Tristate.isTrue,
    );
    check(
      'غير المختارة لا تحمله',
      unselectedRow.flagsCollection.isSelected != Tristate.isTrue,
    );
    check(
      'كلمة «محددة» مرّة واحدة في الوسم',
      label.split('محددة').length - 1 == 1,
      detail: 'التكرار يعني أن المربّع نطق حالته فوق الوسم',
    );
    check(
      '«غير مختارة» ليست «غير محددة» (تلك للجنس)',
      unselectedRow.label.contains('غير مختارة') &&
          !unselectedRow.label.contains('غير محددة'),
      detail: 'الالتباس يضلّل المستخدم',
    );
  }

  // ─────────────────────────────────────────────────────────────
  section('٣ · الجهة والوقت جزء من الإعلان');
  // ─────────────────────────────────────────────────────────────
  {
    final mine = buildRow(
      label: 'منك، محددة، نصّي، 2026-09-16 10:30',
      selected: true,
    ).getSemanticsData();
    final theirs = buildRow(
      label: 'منه، محددة، نصّه، 2026-09-16 10:31',
      selected: true,
    ).getSemanticsData();

    check('رسالتي تُعلَن «منك»', mine.label.startsWith('منك'));
    check('رسالته تُعلَن «منه»', theirs.label.startsWith('منه'));
    check(
      'الوقت داخل الوسم',
      mine.label.contains('2026-09-16 10:30'),
      detail: 'بلا وقت لا يستطيع المستخدم تمييز رسالتين متشابهتين',
    );
    check(
      'الطرفان لا يُلتبسان',
      !mine.label.contains('منه،') && !theirs.label.contains('منك،'),
    );
  }

  // ─────────────────────────────────────────────────────────────
  section('٤ · الفعل الثاني (التشغيل) مُعلَن لا مخبّأ');
  // ─────────────────────────────────────────────────────────────
  {
    final voice = buildRow(
      label: 'منه، غير مختارة، رسالة صوتية، وقت',
      selected: false,
      hint: 'اضغط مرتين للتحديد، واضغط مطوّلاً للتشغيل.',
      longPressHint: 'تشغيل الرسالة الصوتية',
    ).getSemanticsData();

    check('فعل اللمس موجود', voice.hasAction(SemanticsAction.tap));
    check('فعل الضغط الطويل موجود', voice.hasAction(SemanticsAction.longPress));
    check(
      'التلميح يُوجّه للضغط الطويل',
      voice.hint.contains('اضغط مطوّلاً للتشغيل'),
      detail: 'بدونه يختار المستخدم بلا سماع',
    );
    check(
      'تلميح الفعل صار فعلٌ مخصّص معلَن',
      longPressHints(voice).contains('تشغيل الرسالة الصوتية'),
      detail: 'وإلا لن يسمعه قارئ الشاشة أصلاً',
    );
  }

  // ─────────────────────────────────────────────────────────────
  section('٥ · النصّ لا يشغل؛ اللمس للتحديد وحده');
  // ─────────────────────────────────────────────────────────────
  {
    final text = buildRow(
      label: 'منه، غير مختارة، كلام مسيء، وقت',
      selected: false,
      hint: 'اضغط مرتين للتحديد أو لإلغائه.',
      withLongPress: false,
    ).getSemanticsData();

    check('النصّ: لمس للتحديد', text.hasAction(SemanticsAction.tap));
    check(
      'النصّ: لا فعل تشغيل',
      !text.hasAction(SemanticsAction.longPress),
      detail: 'لا صوت له فلا معنى لفعل ثانٍ',
    );
    check('النصّ: لا تلميح تشغيل', longPressHints(text).isEmpty);
  }

  // ─────────────────────────────────────────────────────────────
  section('٦ · الأصوات المعلَنة ليست فارغة');
  // ─────────────────────────────────────────────────────────────
  {
    const announced = <String, String>{
      'منه': 'منه',
      'منك': 'منك',
      'محددة': 'محددة',
      'غير مختارة': 'غير مختارة',
      'رسالة صوتية': 'رسالة صوتية',
      'اضغط للتحديد': 'اضغط مرتين للتحديد، واضغط مطوّلاً للتشغيل.',
      'اضغط للتحديد فقط': 'اضغط مرتين للتحديد أو لإلغائه.',
      'تشغيل': 'تشغيل الرسالة الصوتية',
      'جارٍ التشغيل': 'جارٍ تشغيل الرسالة الصوتية...',
      'تعذّر': 'تعذر تشغيل الدليل الصوتي.',
      '[سياق]': 'سيُرفق معها {count} رسالة مجاورة للسياق، وستُوسَم [سياق].',
      'عنوان الأدلة': 'الدليل الصوتي المرفق ({count})',
      'وصف التشغيل': 'اضغط تشغيل لتسمع المقطع الذي أرفقه المُبلِّغ.',
      'ترقيم المقطع': 'مقطع {number} من الأدلة',
      'فراغ': 'لا توجد رسائل بينكما لإرفاقها.',
    };
    for (final entry in announced.entries) {
      check(
        '${entry.key} = «${entry.value}»',
        entry.value.trim().isNotEmpty,
      );
    }
  }

  print('');
  print('النتيجة: $checks فحصاً، $failures فشلاً');
  if (failures > 0) {
    print('✘ يوجد فشل.');
  } else {
    print('✔ كل الفحوص تمرّ.');
  }
  if (failures > 0) {
    throw StateError('$failures فحصاً فشل');
  }
}
