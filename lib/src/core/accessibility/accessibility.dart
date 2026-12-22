import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';

import '../router/app_router.dart';

abstract final class Accessibility {
  static void announce(BuildContext context, String message) {
    final view = View.maybeOf(context);
    if (view == null) return;
    final direction = Directionality.maybeOf(context) ?? TextDirection.ltr;
    SemanticsService.sendAnnouncement(
      view,
      message,
      direction,
    );
  }

  static void announceGlobal(
    String message, {
    BuildContext? context,
    TextDirection? direction,
  }) {
    final targetContext = context ?? rootNavigatorKey.currentContext;
    if (targetContext != null && targetContext.mounted) {
      announce(targetContext, message);
      return;
    }
    try {
      final view = WidgetsBinding.instance.platformDispatcher.views.firstOrNull;
      if (view != null) {
        SemanticsService.sendAnnouncement(
          view,
          message,
          direction ?? TextDirection.rtl,
        );
      }
    } catch (_) {}
  }
}

class ScreenHeading extends StatelessWidget {
  const ScreenHeading({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.headlineMedium),
    );
  }
}
