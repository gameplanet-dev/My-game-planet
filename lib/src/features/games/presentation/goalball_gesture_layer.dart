import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';

import '../domain/goalball_gesture_logic.dart';

/// طبقة إيماءات لحظية للعبة كرة الهدف.
///
/// **v10:** القرار كله انتقل إلى `GoalballGestureMachine` (منطق خالص) في
/// `goalball_gesture_logic.dart`: التحضير بعد استقرار 6px ويُعاد في اللمسة نفسها،
/// والرمية تُقاس من ذروة التحضير بعتبة 12px، والصدّ يُرسل فور بلوغ 18px مع التوقّع
/// الحيّ. هذا الملف يمرّر نقاط اللمس فقط.
///
/// **مبدأ التصميم المتقدّم: عتبتان لا واحدة — «بابان» لا باب.**
///
/// كانت العتبة الواحدة (1px) تُنتج عطلاً بنيوياً لم يظهر في الاختبارات لأنها
/// كانت تُدخل الإيماءة كإزاحة واحدة:
///
/// > «أنا اللاعب الثاني، أحضّر لليمين وأرمي لليسار. فعندما أحضّر لليمين **فقط**
/// > وأرفع إصبعي أقل من 1 ملم إلى الأعلى، تُحسب كأنني رميتُها للوسط.»
///
/// ثم بقي عطل ثانٍ من الجذر نفسه: **الأفقي كان يُنتج إجراءً عند 1px** (يُمرَّر
/// «ليفصل المستهلك»)، والرأسي لا يُنتج إجراءً إلا عند 18px. وهذا الاختلاف في
/// العتبتين بين المحورين كان يقلب الإيماءات الرأسية المقصودة:
///
/// > «عندما أحاول صدّ كرة موجّهة إلى الأسفل بأنزل إصبعي للأسفل لا تُصدّ الكرة.»
/// > «أنا اللاعب الثاني وأنتقل لليسار ثم أرفع إصبعي قليلاً نحو اتجاه معيّن
/// > (الأعلى أو الأسفل أو اليمين) فتُسجَّل الإيماءة لاتجاه خاطئ.»
///
/// لأن إصبع اللاعب لا يبدأ حركته في خط مستقيم: الانحراف الجانبي في أول بكسلين
/// من سحب رأسي (قوس طبيعي) كان يُرسل صدّاً أفقياً **فوراً** ويُقفل الإيماءة،
/// فلا يصل الاتجاه الرأسي المقصود أبداً. والانحراف إلى الجهة المعاكسة كان
/// يُرسل الاتجاه الخاطئ مباشرة.
///
/// **الحل (كله في `goalball_gesture_logic.dart`، وهذا الملف لا يحكم بنفسه):**
///  - التحضير يبقى في 1px (بلا أثر على النتيجة، فالاستجابة فورية).
///  - **لا إجراء على أي محور قبل عتبة الإلتزام (18px)** — أثناء الحركة وعند
///    رفع الإصبع معاً. الانحراف دون العتبة لا يُرسل ولا يُقفل.
///  - الإزاحة تُقاس **من نقطة البداية** (تراكمية)، فالقوس الطبيعي لا يبلغ العتبة.
///  - **التوقّع يحسم الالتباس:** حين يكون للخادم اتجاه متوقّع واحد (صدّ رمية
///    جارية) يُقرأ قصد اللاعب على محور التوقّع، فلا تُقلب الإيماءة القُطرية.
///  - **والمخالفة للتوقّع لا تُحسم في منتصف الإيماءة:** تُترك مفتوحة (بلا إرسال
///    وبلا قفل) حتى يستقيم القوس أو يُرفع الإصبع. وهذا هو الجزء الثاني من العطل
///    نفسه: الانحراف الجانبي **دون** العتبة صار لا يُسقط شيئاً، لكنه **فوق**
///    العتبة كان لا يزال يقلب المحور — لأن محصّلة أول ‎18‎ بكسل من قوس الإصبع
///    جانبية حتى على سحب رأسي مقصود، والحسم عندها يُرسل صدّاً خاطئاً **ويقفل
///    الإيماءة** فيُسقِط النزول الذي كان قادماً. (تفصيل القياس في
///    `goalball_gesture_logic.dart`، والحالات محروسة في `tool/goalball_logic_check.dart`.)
///  - **وسلطة التوقّع مقيَّدة بالنافذة الزمنية** ([expectationLive]): لا تُمنح
///    إلا في آخر ٤٥٪ من الرمية، حيث يقبل الخادم الصدّ. قبلها يُمنح المحور الغالب
///    الحكم، فلا يُقلب تحضير أفقي صريح إلى رمي `up`.
class GoalballGestureLayer extends StatefulWidget {
  const GoalballGestureLayer({
    super.key,
    required this.active,
    required this.onGesture,
    this.onHorizontalTouch,
    this.expectedDirection,
    this.expectationLive,
    required this.child,
  });

  final bool active;
  final ValueChanged<String> onGesture;

  /// يعيد true عندما تُستهلك السحبة الأفقية للتحضير، كي لا تُرسل كرمية أو صد.
  final bool Function(String side)? onHorizontalTouch;

  /// الاتجاه المتوقّع الآن من حالة اللعبة (صدّ رمية جارية)، أو null.
  ///
  /// يُقرأ **لحظة التقييم** لا لحظة البناء، لأن الرمية قد تُعلَن بين بناء
  /// الودجة وأول حركة إصبع. ويُستخدم **لحلّ التباس المحور فقط** — لا لفرض
  /// اتجاه: مكوّن سالب أو ضئيل على محور التوقّع يمرّ كما هو ليحكم الخادم.
  final String? Function()? expectedDirection;

  /// هل يُمنح التوقّع سلطته الآن (نافذة الصدّ مفتوحة)، أم أن الرمية في نصفها
  /// الأول؟ يُقرأ **لحظة التقييم** كذلك، لأن النافذة تُفتح بمرور الزمن لا بحدث.
  ///
  /// غيابه (`null`) يعني **النافذة مفتوحة دائماً** — نفس السلوك السابق حرفياً،
  /// فلا ينكسر مستدعٍ لم يُحدَّث بعد.
  final bool Function()? expectationLive;

  final Widget child;

  @override
  State<GoalballGestureLayer> createState() => _GoalballGestureLayerState();
}

class _GoalballGestureLayerState extends State<GoalballGestureLayer> {
  int? _activePointer;
  late final GoalballGestureMachine _machine = GoalballGestureMachine(
    expected: () => widget.expectedDirection?.call(),
    expectationLive: () => widget.expectationLive?.call() ?? true,
    onPrepare: (side) => widget.onHorizontalTouch?.call(side) ?? false,
    onAction: (gesture) => widget.onGesture(gesture),
  );

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.translucent,
    onPointerDown: widget.active ? _beginPointer : null,
    onPointerMove: widget.active ? _movePointer : null,
    onPointerUp: widget.active ? _finishPointer : null,
    onPointerCancel: widget.active ? _cancelPointer : null,
    child: widget.child,
  );

  /// يفحص إن كانت النقطة تقع على زر تفاعلي (الميكروفون، زر الخروج…): لمسة تبدأ
  /// على زر تحضّر فقط ولا ترمي ولا تصد. الفحص بالموقع لا بالمسافة.
  bool _isOnButton(Offset globalPosition) {
    final result = HitTestResult();
    WidgetsBinding.instance.hitTestInView(
      result,
      globalPosition,
      View.of(context).viewId,
    );
    for (final entry in result.path) {
      final target = entry.target;
      if (target is RenderSemanticsAnnotations && target.properties.button == true) {
        return true;
      }
    }
    return false;
  }

  void _beginPointer(PointerDownEvent event) {
    if (_activePointer != null) return;
    _activePointer = event.pointer;
    _machine.down(
      event.localPosition.dx,
      event.localPosition.dy,
      startedOnButton: _isOnButton(event.position),
    );
  }

  void _movePointer(PointerMoveEvent event) {
    if (event.pointer != _activePointer) return;
    _machine.move(
      event.localPosition.dx,
      event.localPosition.dy,
      event.timeStamp.inMilliseconds,
    );
  }

  void _finishPointer(PointerUpEvent event) {
    if (event.pointer != _activePointer) return;
    _machine.up(
      event.localPosition.dx,
      event.localPosition.dy,
      event.timeStamp.inMilliseconds,
    );
    _activePointer = null;
  }

  void _cancelPointer(PointerCancelEvent event) {
    if (event.pointer != _activePointer) return;
    _machine.reset();
    _activePointer = null;
  }
}
