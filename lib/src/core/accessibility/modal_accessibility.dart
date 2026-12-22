import 'package:material_ui/material_ui.dart';

/// بدائل نوافذ وقوائم خالية من عقدة قارئ الشاشة الخلفية («تمويه» / «رفض»).
///
/// يضيف Flutter افتراضياً عقدة دلالية قابلة للتركيز على طبقة الخلفية المعتمة
/// (`ModalBarrier`) في أندرويد بنص «تمويه» (`scrimLabel`) أو «رفض»
/// (`modalBarrierDismissLabel`). وبجعل [`semanticsDismissible`] دائماً `false`
/// تبقى الطبقة الخلفية مخفية كلياً عن TalkBack في أندرويد 11–16 مع الإبقاء على
/// [`BlockSemantics`] لمنع قراءة ما خلف النافذة وعلى أزرار الإغلاق/الرجوع الصريحة.
class _CleanDialogRoute<T> extends DialogRoute<T> {
  _CleanDialogRoute({
    required super.context,
    required super.builder,
    super.themes,
    super.barrierColor,
    super.barrierDismissible,
    super.useSafeArea,
    super.settings,
    super.requestFocus,
    super.anchorPoint,
    super.traversalEdgeBehavior,
    super.fullscreenDialog,
    super.animationStyle,
  }) : super(barrierLabel: null);

  @override
  bool get semanticsDismissible => false;
}

class _CleanModalBottomSheetRoute<T> extends ModalBottomSheetRoute<T> {
  _CleanModalBottomSheetRoute({
    required super.builder,
    required super.isScrollControlled,
    super.capturedThemes,
    super.backgroundColor,
    super.elevation,
    super.shape,
    super.clipBehavior,
    super.constraints,
    super.modalBarrierColor,
    super.isDismissible = true,
    super.enableDrag = true,
    super.showDragHandle = false,
    super.scrollControlDisabledMaxHeightRatio,
    super.settings,
    super.requestFocus,
    super.transitionAnimationController,
    super.anchorPoint,
    super.useSafeArea = false,
    super.sheetAnimationStyle,
  }) : super(barrierLabel: null, barrierOnTapHint: null);

  @override
  bool get semanticsDismissible => false;
}

/// يعرض مربع حوار دون عقدة خلفية «رفض» في TalkBack على أندرويد 11–16.
Future<T?> showGamePlanetDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  Color? barrierColor,
  bool useSafeArea = true,
  bool useRootNavigator = true,
  RouteSettings? routeSettings,
  Offset? anchorPoint,
  TraversalEdgeBehavior? traversalEdgeBehavior,
  bool fullscreenDialog = false,
  bool? requestFocus,
  AnimationStyle? animationStyle,
}) {
  assert(debugCheckHasMaterialLocalizations(context));
  final CapturedThemes themes = InheritedTheme.capture(
    from: context,
    to: Navigator.of(context, rootNavigator: useRootNavigator).context,
  );
  return Navigator.of(context, rootNavigator: useRootNavigator).push<T>(
    _CleanDialogRoute<T>(
      context: context,
      builder: builder,
      themes: themes,
      barrierColor:
          barrierColor ??
          Theme.of(context).dialogTheme.barrierColor ??
          Colors.black54,
      barrierDismissible: barrierDismissible,
      useSafeArea: useSafeArea,
      settings: routeSettings,
      requestFocus: requestFocus,
      anchorPoint: anchorPoint,
      traversalEdgeBehavior: traversalEdgeBehavior,
      fullscreenDialog: fullscreenDialog,
      animationStyle: animationStyle,
    ),
  );
}

/// يعرض قائمة سفلية دون عقدة خلفية «تمويه» أو مقبض «رفض» في TalkBack.
Future<T?> showGamePlanetModalBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  Color? backgroundColor,
  double? elevation,
  ShapeBorder? shape,
  Clip? clipBehavior,
  BoxConstraints? constraints,
  Color? barrierColor,
  bool isScrollControlled = false,
  bool useRootNavigator = false,
  bool isDismissible = true,
  bool enableDrag = true,
  bool? showDragHandle = false,
  bool useSafeArea = false,
  RouteSettings? routeSettings,
  AnimationController? transitionAnimationController,
  Offset? anchorPoint,
  AnimationStyle? sheetAnimationStyle,
  bool? requestFocus,
}) {
  assert(debugCheckHasMediaQuery(context));
  assert(debugCheckHasMaterialLocalizations(context));
  final NavigatorState navigator = Navigator.of(
    context,
    rootNavigator: useRootNavigator,
  );
  return navigator.push<T>(
    _CleanModalBottomSheetRoute<T>(
      builder: builder,
      capturedThemes: InheritedTheme.capture(
        from: context,
        to: navigator.context,
      ),
      isScrollControlled: isScrollControlled,
      backgroundColor: backgroundColor,
      elevation: elevation,
      shape: shape,
      clipBehavior: clipBehavior,
      constraints: constraints,
      isDismissible: isDismissible,
      modalBarrierColor:
          barrierColor ?? Theme.of(context).bottomSheetTheme.modalBarrierColor,
      enableDrag: enableDrag,
      showDragHandle: showDragHandle ?? false,
      settings: routeSettings,
      transitionAnimationController: transitionAnimationController,
      anchorPoint: anchorPoint,
      useSafeArea: useSafeArea,
      sheetAnimationStyle: sheetAnimationStyle,
      requestFocus: requestFocus,
    ),
  );
}
