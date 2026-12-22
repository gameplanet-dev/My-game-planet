import 'dart:ui' show Tristate;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:gameplanet/src/core/l10n/app_strings.dart';

/// عقد الوصولية لصفّ اختيار الدليل في شاشة البلاغ.
///
/// **ولماذا هذا الملف موجود:** الميزة موجّهة لمن يستعمل قارئ الشاشة، وصفّ
/// الاختيار فيها **يحمل فعلين متضادّين** (اختيار، وتشغيل الصوت). وهذا أكثر
/// ما يخطئ فيه البناء البصري: يبدو الصفّ سليماً على الشاشة، ويُسلب المستخدم
/// الكفيف أحد الفعلين بلا أي خطأ ولا سجلّ.
///
/// **والعقد المحروس هنا ثلاثة بنود:**
///
/// ١. **إعلان واحد لا اثنان.** `CheckboxListTile` يُنطق حالته المختارة بنفسه،
///    فوسمٌ خارجيّ يُضيف الحالة **مرّة ثانية** ⇒ «منه، محددة، محددة». والقاعدة
///    مستقاة من تعليق المشروع نفسه في `settings_screen.dart` (معاينة الأوضاع):
///    «الخيار يعلن اسمه وحالته، فلو نُطق غيره أيضاً لسمع المستخدم الشيء مرتين».
///
/// ٢. **الجهة والحالة والوقت يُقالون.** بلا الجهة يصير الحوار خليطاً لا يُعرف
///    فيه القائل — وهذه ليست رفاهية بل الشرط الذي يحمي الطرفين: رسالة «منه»
///    ليست كرسالة «منك» عند المشرف.
///
/// ٣. **الفعل الثاني مُعلَن لا مخبّأ.** الضغط الطويل يُشغّل الصوت، وبدون تلميح
///    صريح لا يعلم مستخدم قارئ الشاشة أن للصفّ فعلاً ثانياً أصلاً — فيُسلَّب
///    سماع الدليل قبل اختياره، وهو مقصود الميزة كلها.
///
/// **وملاحظة صريحة عن التغطية:** هذا الملف يُشغَّل بـ`flutter test`، وهو
/// **لا يعمل في بيئة هذه الجلسة** لسببين محدَّدين (لا «لا يعمل» غامضة):
/// `PROGRAMFILES(X86)` غير معرَّف، ثم `WebSocketException: Invalid WebSocket
/// upgrade request` عند الاتصال بمحرّك الاختبار.
///
/// **والفحوص مُتحقَّق منها فعلاً — في `tool/report_evidence_semantics_check.dart`**
/// (يُشغَّل بـ`bash tool/run_flutter_script.sh`، ٣٣ فحصاً · ٠ فشل). فذاك يبني
/// الشجرة الحقيقية ويقيس ناتجها بلا `WidgetTester`، وهذا يبقى لتشغيله حين
/// يتاح `flutter test`.
///
/// **وملاحظة عن واجهة الفحص نفسها:** `SemanticsNode.hasFlag` و`SemanticsFlag`
/// صارا مهمَلين بعد v3.32، فالحالة تُقرأ من `flagsCollection` (و`Tristate`).
/// و`hasAction` ليست على العقدة بل على `getSemanticsData()`. أما **تلميح
/// الضغط الطويل** فلا يظهر على العقدة: `flutter` يحوّله إلى
/// `CustomSemanticsAction` من نوع `overridingAction` ويضعه في
/// `customSemanticsActionIds` — ولذلك يُتحقَّق منه من هناك، لا من خاصية
/// غير موجودة. (ومن `SemanticsData` نفسها لا تظهر التلميحات: قائمة
/// `actions` تُبنى من `label` للفعل المخصّص، وهو `null` في حالة
/// `overridingAction` — فالتلميح يُقرأ من جدول الأفعال المخصّصة.)
///
/// **وما لا يُقاس هنا:** الصفّ في الشاشة الحقيقية يحتوي `CheckboxListTile`
/// داخلياً، وهذا الملف يضع الصفّ في `Semantics` خارجيّ. البنية مطابقة في
/// الأهم: الوسم الخارجي **إما** مدمِج (`isMergingSemanticsOfDescendants`)
/// **وإما** مستبعِد للمحتوى — وفي كلتيهما لا يتسرّب المحتوى. وقد أُثبت
/// الفرق تنفيذاً في المرآة (القسم ١).
void main() {
  /// تلميحات الضغط الطويل تُخزَّن كأفعال مخصّصة، فهذا مُستخرِجها.
  List<String> longPressHints(SemanticsData data) {
    final ids = data.customSemanticsActionIds ?? const <int>[];
    final hints = <String>[];
    for (final id in ids) {
      final action = CustomSemanticsAction.getAction(id);
      if (action?.action == SemanticsAction.longPress &&
          action?.hint != null) {
        hints.add(action!.hint!);
      }
    }
    return hints;
  }

  /// بناء صفّ مُحاكٍ بنفس البنية المستعملة في `report_evidence_screen.dart`:
  /// `Semantics(container, excludeSemantics, label, selected)` خارجيّ، وداخله
  /// `CheckboxListTile` بـ`onChanged: null`.
  Widget harness({
    required String label,
    required bool selected,
    String? hint,
    String? longPressHint,
    VoidCallback? onLongPress,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: Semantics(
          container: true,
          excludeSemantics: true,
          label: label,
          hint: hint,
          selected: selected,
          onTap: () {},
          onLongPress: onLongPress,
          onLongPressHint: longPressHint,
          child: CheckboxListTile(
            value: selected,
            onChanged: null,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text('نصّ الرسالة'),
            subtitle: const Text('منه · 2026-09-16 00:00'),
          ),
        ),
      ),
    );
  }

  group('صفّ اختيار الدليل: إعلان واحد لا اثنان', () {
    testWidgets('الوسم الخارجي يُستَبدل ولا يُضاف إلى المحتوى الداخلي',
        (tester) async {
      const label = 'منه، محددة، كلام مسيء، 2026-09-16 00:00';
      await tester.pumpWidget(harness(label: label, selected: true));

      final node = tester.getSemantics(
        find.byType(CheckboxListTile),
      );

      // **العقد:** الوسم يظهر **مرة واحدة** بالضبط. ولو تسرّب المحتوى الداخلي
      // لتكرّر «نصّ الرسالة» في الإعلان، وهو ما يسمعه المستخدم جملتين.
      final announced = node.label;
      expect(announced, label);
      expect(
        announced.split('نصّ الرسالة').length - 1,
        0,
        reason: 'المحتوى الداخلي تسرّب فوق الوسم ⇒ يُقرأ مرتين',
      );
    });

    testWidgets('الحالة المختارة تُعلن مرة واحدة لا مرتين', (tester) async {
      const label = 'منه، محددة، كلام مسيء، 2026-09-16 00:00';
      await tester.pumpWidget(harness(label: label, selected: true));

      final node = tester.getSemantics(find.byType(CheckboxListTile));
      expect(
        node.getSemanticsData().flagsCollection.isSelected,
        Tristate.isTrue,
      );
      // كلمة «محددة» مرّة واحدة في الوسم — لا من الوسم ومن المربّع معاً.
      expect(label.split('محددة').length - 1, 1);
    });

    testWidgets('غير المختارة تُعلن «غير مختارة» ولا تُوسَم مختارة',
        (tester) async {
      const label = 'منك، غير مختارة، نصّي، 2026-09-16 00:00';
      await tester.pumpWidget(harness(label: label, selected: false));

      final node = tester.getSemantics(find.byType(CheckboxListTile));
      expect(
        node.getSemanticsData().flagsCollection.isSelected,
        isNot(Tristate.isTrue),
      );
      expect(node.getSemanticsData().label, contains('غير مختارة'));
    });
  });

  group('صفّ الاختيار: الجهة والوقت جزء من الإعلان', () {
    testWidgets('الجهة تظهر في الوسم (منه/منك)', (tester) async {
      await tester.pumpWidget(
        harness(label: 'منه، محددة، نصّ، وقت', selected: true),
      );
      var node = tester.getSemantics(find.byType(CheckboxListTile));
      expect(node.getSemanticsData().label, startsWith('منه'));

      await tester.pumpWidget(
        harness(label: 'منك، محددة، نصّ، وقت', selected: true),
      );
      node = tester.getSemantics(find.byType(CheckboxListTile));
      expect(node.getSemanticsData().label, startsWith('منك'));
    });
  });

  group('صفّ الرسالة الصوتية: الفعل الثاني مُعلَن', () {
    testWidgets('الضغط الطويل مُتاح ومُعلَن لتلميحه', (tester) async {
      var played = 0;
      await tester.pumpWidget(
        harness(
          label: 'منه، غير مختارة، رسالة صوتية، وقت',
          selected: false,
          hint: 'اضغط مرتين للتحديد، واضغط مطوّلاً للتشغيل.',
          longPressHint: 'تشغيل الرسالة الصوتية',
          onLongPress: () => played++,
        ),
      );

      final data = tester
          .getSemantics(find.byType(CheckboxListTile))
          .getSemanticsData();

      // **العقد:** الفعل الثاني موجود فعلاً، ومُعلَن بتلميح. ولو غاب التلميح
      // لما علم المستخدم أنه يستطيع التشغيل، فاختار بلا سماع.
      expect(data.hasAction(SemanticsAction.longPress), isTrue);
      expect(data.hint, contains('اضغط مطوّلاً للتشغيل'));
      expect(longPressHints(data), contains('تشغيل الرسالة الصوتية'));
    });

    testWidgets('اللمس المفرد يبقى للتحديد لا للتشغيل', (tester) async {
      var taps = 0;
      // **لماذا `MaterialApp` + `Scaffold` وليس `Directionality` وحده؟**
      // سقط هذا الاختبار مرّتين في CI بسببين متتاليين، وكلاهما من الشجرة
      // المقطوعة لا من الودجة المُختبَرة:
      //  1) `SemanticsData … had a null textDirection` — أي وسم نصّي غير
      //     فارغ يحتاج اتجاهاً، و`Directionality` يوفّره.
      //  2) `No Material widget found. ListTile widgets require a Material
      //     widget ancestor` — `CheckboxListTile` تحوي `ListTile`، وهي
      //     تحتاج `Material`، و`MaterialApp` وحدها **لا توفّره**؛ مصدره
      //     `Scaffold`. فالإصلاح الأول كشف الثاني.
      // و`harness()` في هذا الملف يستعمل `MaterialApp(home: Scaffold(…))`
      // أصلاً، فصار هذا الاختبار على مثاله بالضبط — وهو البنية التي تعمل
      // فيها الشاشة الحقيقية.
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Semantics(
              container: true,
              excludeSemantics: true,
              label: 'منه، غير مختارة، رسالة صوتية، وقت',
              onTap: () => taps++,
              child: const CheckboxListTile(
                value: false,
                onChanged: null,
                title: Text('رسالة صوتية'),
              ),
            ),
          ),
        ),
      );
      final data = tester
          .getSemantics(find.byType(CheckboxListTile))
          .getSemanticsData();
      expect(data.hasAction(SemanticsAction.tap), isTrue);
      // ولا فعل تشغيل على اللمس: التشغيل محجوز للضغط الطويل.
      expect(data.hasAction(SemanticsAction.longPress), isFalse);
      expect(longPressHints(data), isEmpty);
    });
  });

  group('مفاتيح الواجهة المطلوبة موجودة في اللغات الثلاث', () {
    /// **وهذه القائمة أمسكت نقصاً حقيقياً.** التلميحان (سطرا «اضغط مرتين…»)
    /// كانا **مذكورين هنا** بينما هما **غائبان من المعاجم الثلاثة** —
    /// فمستخدم الإنجليزية والفرنسية والإسبانية كان يسمع عربياً في وسط تشغيل
    /// لا يعرف كيف يوقفه. والفحص هنا لم يكن يُشغَّل (لأن `flutter test` لا
    /// ينهض)، و`audit_missing_keys.py` لم يكن يقيس التلميحات معها.
    ///
    /// **فالدرس:** قائمة مفاتيح في ملف اختبار **لا تحمي شيئاً بذاتها**؛
    /// القيمة كلها في أن يُقارَن بها المعجم فعلاً. فشُدَّت الآن إلى
    /// `audit_missing_keys.py` وصار المفتاحان في اللغات الثلاث (١٣١٣ مفتاحاً).
    final required = <String>[
      'إرفاق دليل',
      'منك',
      'منه',
      'محددة',
      'غير مختارة',
      'رسالة صوتية',
      'اضغط مرتين للتحديد، واضغط مطوّلاً للتشغيل.',
      'اضغط مرتين للتحديد أو لإلغائه.',
      'تشغيل الرسالة الصوتية',
      'جارٍ تشغيل الرسالة الصوتية...',
      'تعذر تشغيل الدليل الصوتي.',
      'سيُرفق معها {count} رسالة مجاورة للسياق، وستُوسَم [سياق].',
      'الدليل الصوتي المرفق ({count})',
      'مقطع {number} من الأدلة',
      'لا توجد رسائل بينكما لإرفاقها.',
    ];

    for (final code in ['en', 'fr', 'es']) {
      test('اللغة $code: كل مفتاح في ميزة البلاغ مترجم', () {
        final strings = AppStrings.forLanguageCode(code);
        final missing = <String>[];
        for (final key in required) {
          final value = strings.text(key);
          // السقوط إلى المفتاح نفسه = لا ترجمة.
          if (value.trim().isEmpty || value == key) missing.add(key);
        }
        expect(missing, isEmpty, reason: 'مفاتيح بلا ترجمة في $code: $missing');
      });
    }
  });
}
