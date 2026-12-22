/// نافذة اختيار مدّة الحظر — اختيار واحد لا أكثر.
///
/// **لماذا `showDialog<BlockDuration>` لا `showDialog<bool>`:** التأكيد القديم
/// كان يسأل «هل تريد الحظر؟» بنعم/لا، والمدّة كانت دائماً. فصار الحظر الدائم
/// هو النتيجة الوحيدة الممكنة، ولا سبيل لاختيار أسبوع. النافذة الجديدة تختار
/// المدّة، والقيمة المرجَعة **هي** المدّة — ولا وجود لمسار «نعم» مزدوج.
///
/// **والاختيار الواحد مفروض بنيوياً لا بالتحقق:** البدائل معروضة
/// `RadioListTile`، وهي بطبيعتها تُبرز واحداً. فلا يمكن للاعب أن يختار
/// أسبوعاً وشهراً معاً ولو أراد — وشرط المستخدم «لا يمكن تحديد إثنان» محقَّق
/// بالبنية لا بفحص لاحق يرفض.
library;

import 'package:material_ui/material_ui.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../shared/models/block_duration.dart';
import '../../../core/accessibility/modal_accessibility.dart';

/// يفتح نافذة اختيار المدّة، ويعيد المدّة المختارة أو `null` عند التراجع.
///
/// **و`null` تعني «لم يختر» لا «دائم»:** الخلط بينهما هو الخطأ الذي يجعل
/// اللاعب يحظر دائماً وهو يظنّ أنه أغلق النافذة. ولهذا الرجوع يخرج بـ`null`
/// ولا يخرج بـ`permanent`.
Future<BlockDuration?> showBlockDurationDialog(
  BuildContext context, {
  required String blockedDisplayName,
}) {
  return showGamePlanetDialog<BlockDuration>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) =>
        _BlockDurationDialog(blockedDisplayName: blockedDisplayName),
  );
}

/// عنوان المدّة كما يُقرأ في الواجهة والإعلان.
///
/// **والدائم يُسمّى «حظر دائم» لا «شهراً طويلاً»:** لأن الدائم غياب مدّة،
/// لا مدّة كبيرة. وهذا الفرق هو ما يمنع ظهور «٣٠٥٠٠ يوم» في الإعلان.
String blockDurationLabel(AppStrings strings, BlockDuration duration) =>
    switch (duration) {
      BlockDuration.day => strings.text('يوم واحد'),
      BlockDuration.week => strings.text('أسبوع واحد'),
      BlockDuration.month => strings.text('شهر واحد'),
      BlockDuration.permanent => strings.text('بلا مدّة — يبقى حتى تفكّه بنفسك'),
    };

/// جملة التأكيد بعد نجاح الحظر — مفردة لكل حالة.
///
/// **ولماذا جملتان لا جملة واحدة بقيمة:** العربية تُصرّف «لمدة {مدّة}» مع
/// المعدود، و«دائماً» ليست معدوداً. فجملة واحدة تُنتج «تم حظر فلان لمدة
/// حظر دائم» وهي ركيكة.
String blockSuccessMessage(
  AppStrings strings, {
  required String name,
  required BlockDuration duration,
}) {
  if (duration.isPermanent) {
    return strings.text('تم حظر {name} حظراً دائماً.', {'name': name});
  }
  return strings.text('تم حظر {name} لمدة {duration}.', {
    'name': name,
    'duration': blockDurationLabel(strings, duration),
  });
}

class _BlockDurationDialog extends StatefulWidget {
  const _BlockDurationDialog({required this.blockedDisplayName});

  final String blockedDisplayName;

  @override
  State<_BlockDurationDialog> createState() => _BlockDurationDialogState();
}

class _BlockDurationDialogState extends State<_BlockDurationDialog> {
  /// المدّة المحدَّدة حالياً. تبدأ `null` فلا شيء محدَّد عند الفتح.
  ///
  /// **ولا نبدأ بأسبوع «المعقول»:** البدء بتحديد مسبق يجعل الضغط على «حظر»
  /// بلا اختيار ينتج حظراً لم يطلبه اللاعب. والبدء بـ`null` يجعل «حظر»
  /// معطَّلاً حتى يختار — فالاختيار صريح لا ضمني.
  BlockDuration? _selected;

  /// استقبال الاختيار من `RadioGroup`.
  ///
  /// **و`null` تُهمَل ولا يُعلَن عنها:** الـ`RadioGroup` يمرّر قيمة فارغة عند
  /// إلغاء التحديد، ولا مقابل لهذا في الواجهة. فالمرور بلا حارس كان يُعلن
  /// «المدة المختارة: …» على لا شيء.
  ///
  /// **والإعلان ضروري:** اختيار اللاعب لا يُسمع، والمدّة المحدَّدة سابقاً صارت
  /// غير محدَّدة. وبلاه لا يعرف مستخدم قارئ الشاشة أيّ مدّة صارت مختارة فعلاً.
  void _onChanged(BlockDuration? value) {
    if (value == null) return;
    setState(() => _selected = value);
    final strings = AppStrings.of(context);
    Accessibility.announce(
      context,
      strings.text('المدة المختارة: {duration}', {
        'duration': _optionTitle(strings, value),
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final selected = _selected;
    return AlertDialog(
      title: Semantics(
        header: true,
        child: Text(strings.text('اختر مدة الحظر')),
      ),
      content: SingleChildScrollView(
        child: RadioGroup<BlockDuration>(
          groupValue: selected,
          onChanged: _onChanged,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final duration in BlockDuration.values)
                RadioListTile<BlockDuration>(
                  value: duration,
                  title: Semantics(
                    // الوصف يجمع العنوان والفرق في جملة واحدة، وإلا قرأ قارئ
                    // الشاشة «شهر» و«يُلغى الحظر تلقائياً…» منفصلين بلا رابط.
                    label: _optionSemantics(strings, duration),
                    excludeSemantics: true,
                    child: Text(_optionTitle(strings, duration)),
                  ),
                  subtitle: duration.isPermanent
                      ? null
                      : Text(
                          strings.text('يُلغى الحظر تلقائياً بعد انتهاء المدة.'),
                        ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.text('رجوع')),
        ),
        FilledButton(
          // معطَّل حتى يختار: الزر الذي ينفّذ بلا اختيار ينفّذ الدائم صامتاً.
          onPressed: selected == null
              ? null
              : () => Navigator.of(context).pop(selected),
          child: Text(strings.text('حظر')),
        ),
      ],
    );
  }

  /// عنوان البديل القصير كما يظهر في القائمة.
  String _optionTitle(AppStrings strings, BlockDuration duration) =>
      switch (duration) {
        BlockDuration.day => strings.text('يوم'),
        BlockDuration.week => strings.text('أسبوع'),
        BlockDuration.month => strings.text('شهر'),
        BlockDuration.permanent => strings.text('حظر دائم'),
      };

  /// وصف يُقرأ في قارئ الشاشة: العنوان + ما يعنيه فعلاً.
  String _optionSemantics(AppStrings strings, BlockDuration duration) {
    final title = _optionTitle(strings, duration);
    if (duration.isPermanent) {
      return '$title. ${strings.text('بلا مدّة — يبقى حتى تفكّه بنفسك')}';
    }
    return '$title. ${strings.text('يُلغى الحظر تلقائياً بعد انتهاء المدة.')}';
  }
}
