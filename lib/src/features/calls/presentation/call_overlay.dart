import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/accessibility/modal_accessibility.dart';
import '../../../core/calls/private_call_controller.dart';
import '../../../core/calls/private_call_models.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/router/app_router.dart';

/// طبقة المكالمات الصوتية الخاصة فوق كل مسارات التطبيق:
/// 1. شاشة المكالمة الكاملة (جاري الطلب / جاري الاتصال / التوقيت + التصغير + المايك + السماعة + الإنهاء)
/// 2. شريط التصغير العلوي عند تصغير المكالمة
/// 3. بطاقة المكالمة الواردة النظيفة بثلاثة أزرار فقط (قبول / رفض / رفض مع إرسال رسالة)
class PrivateCallGlobalOverlay extends ConsumerStatefulWidget {
  const PrivateCallGlobalOverlay({super.key});

  @override
  ConsumerState<PrivateCallGlobalOverlay> createState() =>
      _PrivateCallGlobalOverlayState();
}

class _PrivateCallGlobalOverlayState
    extends ConsumerState<PrivateCallGlobalOverlay> {
  bool _replySheetOpen = false;

  Future<void> _openRejectReplyPicker() async {
    if (_replySheetOpen || !mounted) return;
    final modalContext =
        rootNavigatorKey.currentContext ??
        (Navigator.maybeOf(context) != null ? context : null);
    if (modalContext == null) return;
    _replySheetOpen = true;
    final customController = TextEditingController();
    final s = AppStrings.of(modalContext);
    final peerName =
        ref.read(privateCallControllerProvider).peerDisplayName ?? 'مستخدم';
    try {
      final selectedMessage = await showGamePlanetModalBottomSheet<String>(
        context: modalContext,
        isDismissible: false,
        showDragHandle: false,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (sheetContext) {
          final sheetStrings = AppStrings.of(sheetContext);
          return Padding(
            padding: EdgeInsets.only(
              left: 20,
              right: 20,
              top: 18,
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    sheetStrings.text('رفض مع إرسال رسالة إلى {name}', {
                      'name': peerName,
                    }),
                    style: Theme.of(sheetContext).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  for (final key in kDefaultCallQuickReplies) ...[
                    OutlinedButton(
                      onPressed: () {
                        Navigator.of(sheetContext).pop(sheetStrings.text(key));
                      },
                      child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(sheetStrings.text(key)),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  const SizedBox(height: 4),
                  TextField(
                    controller: customController,
                    maxLength: 300,
                    textInputAction: TextInputAction.send,
                    decoration: InputDecoration(
                      labelText: sheetStrings.text('أو اكتب رسالة أخرى'),
                      border: const OutlineInputBorder(),
                    ),
                    onSubmitted: (value) {
                      if (value.trim().isNotEmpty) {
                        Navigator.of(sheetContext).pop(value.trim());
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(sheetContext).pop(),
                          child: Text(s.text('إلغاء')),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            final text = customController.text.trim();
                            if (text.isNotEmpty) {
                              Navigator.of(sheetContext).pop(text);
                            }
                          },
                          child: Text(sheetStrings.text('إرسال ورفض')),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      );

      if (!mounted) return;
      if (selectedMessage != null && selectedMessage.trim().isNotEmpty) {
        await ref
            .read(privateCallControllerProvider.notifier)
            .rejectWithMessage(messageBody: selectedMessage);
      }
    } finally {
      customController.dispose();
      _replySheetOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final callState = ref.watch(privateCallControllerProvider);
    if (!callState.isBusy) return const SizedBox.shrink();

    if (callState.isReplySheetRequested) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref
            .read(privateCallControllerProvider.notifier)
            .clearReplySheetRequest();
        unawaited(_openRejectReplyPicker());
      });
    }

    if (callState.phase == PrivateCallPhase.incomingRinging) {
      return _IncomingCallTopOverlay(
        peerName: callState.peerDisplayName ?? 'مستخدم',
        onAccept: () =>
            ref.read(privateCallControllerProvider.notifier).acceptIncomingCall(),
        onReject: () =>
            ref.read(privateCallControllerProvider.notifier).rejectIncomingCall(),
        onRejectWithMessage: _openRejectReplyPicker,
      );
    }

    if (callState.isMinimized) {
      return _MinimizedCallBanner(
        callState: callState,
        onExpand: () =>
            ref.read(privateCallControllerProvider.notifier).expandCall(),
        onEnd: () => ref.read(privateCallControllerProvider.notifier).endCall(),
      );
    }

    return _FullCallOverlayScreen(
      callState: callState,
      onMinimize: () =>
          ref.read(privateCallControllerProvider.notifier).minimizeCall(),
      onToggleMute: () =>
          ref.read(privateCallControllerProvider.notifier).toggleMicrophone(),
      onToggleSpeaker: () =>
          ref.read(privateCallControllerProvider.notifier).toggleSpeakerphone(),
      onEnd: () => ref.read(privateCallControllerProvider.notifier).endCall(),
    );
  }
}

class _IncomingCallTopOverlay extends StatelessWidget {
  const _IncomingCallTopOverlay({
    required this.peerName,
    required this.onAccept,
    required this.onReject,
    required this.onRejectWithMessage,
  });

  final String peerName;
  final VoidCallback onAccept;
  final VoidCallback onReject;
  final VoidCallback onRejectWithMessage;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.topCenter,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
          child: Material(
            elevation: 8,
            color: colorScheme.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: colorScheme.primary, width: 1.5),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    liveRegion: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.text('{name} يتصل بك', {'name': peerName}),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          s.text('مكالمة صوتية خاصة واردة'),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final acceptButton = FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: onAccept,
                        icon: const Icon(Icons.call),
                        label: Text(s.text('قبول')),
                      );
                      final rejectButton = FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFC62828),
                          foregroundColor: Colors.white,
                        ),
                        onPressed: onReject,
                        icon: const Icon(Icons.call_end),
                        label: Text(s.text('رفض')),
                      );
                      final replyButton = OutlinedButton.icon(
                        onPressed: onRejectWithMessage,
                        icon: const Icon(Icons.message_outlined),
                        label: Text(s.text('رفض مع إرسال رسالة')),
                      );
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (constraints.maxWidth >= 300)
                            Row(
                              children: [
                                Expanded(child: acceptButton),
                                const SizedBox(width: 8),
                                Expanded(child: rejectButton),
                              ],
                            )
                          else ...[
                            acceptButton,
                            const SizedBox(height: 8),
                            rejectButton,
                          ],
                          const SizedBox(height: 8),
                          replyButton,
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MinimizedCallBanner extends StatelessWidget {
  const _MinimizedCallBanner({
    required this.callState,
    required this.onExpand,
    required this.onEnd,
  });

  final PrivateCallState callState;
  final VoidCallback onExpand;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final peer = callState.peerDisplayName ?? 'مستخدم';
    final statusLabel = switch (callState.phase) {
      PrivateCallPhase.outgoingRinging => s.text('جاري طلب المكالمة...'),
      PrivateCallPhase.connecting => s.text('جاري الاتصال...'),
      PrivateCallPhase.connected => callState.formattedDuration,
      _ => '',
    };
    return Align(
      alignment: Alignment.topCenter,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Material(
            elevation: 6,
            color: const Color(0xFF1B5E20),
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: onExpand,
              borderRadius: BorderRadius.circular(14),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                child: Row(
                  children: [
                    const Icon(Icons.call, color: Colors.white, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Semantics(
                        button: true,
                        label: s.text('فتح شاشة المكالمة مع {name}', {
                          'name': peer,
                        }),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              peer,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              statusLabel,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: onExpand,
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.white,
                      ),
                      child: Text(s.text('فتح المكالمة')),
                    ),
                    IconButton(
                      onPressed: onEnd,
                      color: Colors.white,
                      tooltip: s.text('إنهاء المكالمة'),
                      icon: const Icon(Icons.call_end),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FullCallOverlayScreen extends StatelessWidget {
  const _FullCallOverlayScreen({
    required this.callState,
    required this.onMinimize,
    required this.onToggleMute,
    required this.onToggleSpeaker,
    required this.onEnd,
  });

  final PrivateCallState callState;
  final VoidCallback onMinimize;
  final VoidCallback onToggleMute;
  final VoidCallback onToggleSpeaker;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final colorScheme = Theme.of(context).colorScheme;
    final peer = callState.peerDisplayName ?? 'مستخدم';
    final firstLetter = peer.trim().isNotEmpty
        ? peer.trim().substring(0, 1).toUpperCase()
        : '?';

    final statusWidget = switch (callState.phase) {
      PrivateCallPhase.outgoingRinging => Text(
        s.text('جاري طلب المكالمة...'),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      PrivateCallPhase.connecting => Text(
        s.text('جاري الاتصال...'),
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      PrivateCallPhase.connected => Semantics(
        label: s.text('مدة المكالمة {duration}', {
          'duration': callState.formattedDuration,
        }),
        child: Text(
          callState.formattedDuration,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      _ => const SizedBox.shrink(),
    };

    return SizedBox.expand(
      child: Material(
        color: colorScheme.surface,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton.icon(
                    onPressed: onMinimize,
                    icon: const Icon(Icons.keyboard_arrow_down),
                    label: Text(s.text('تصغير المكالمة')),
                  ),
                ),
                const Spacer(),
                Center(
                  child: CircleAvatar(
                    radius: 46,
                    backgroundColor: colorScheme.primary.withValues(alpha: 0.2),
                    child: Text(
                      firstLetter,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  peer,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 10),
                Semantics(
                  liveRegion: callState.phase != PrivateCallPhase.connected,
                  child: statusWidget,
                ),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: onToggleMute,
                  icon: Icon(
                    callState.isMicrophoneMuted
                        ? Icons.mic_off
                        : Icons.mic_none_outlined,
                  ),
                  label: Text(
                    callState.isMicrophoneMuted
                        ? s.text('فتح الميكروفون')
                        : s.text('إغلاق الميكروفون'),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: onToggleSpeaker,
                  icon: Icon(
                    callState.isSpeakerphoneOn
                        ? Icons.volume_up
                        : Icons.hearing,
                  ),
                  label: Text(
                    callState.isSpeakerphoneOn
                        ? s.text('إلغاء مكبر الصوت')
                        : s.text('تفعيل مكبر الصوت'),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFC62828),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: onEnd,
                  icon: const Icon(Icons.call_end),
                  label: Text(s.text('إنهاء المكالمة')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
