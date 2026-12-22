import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../shared/models/support_ticket.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';
import '../../auth/application/session_controller.dart';
import '../data/support_ticket_repository.dart';
import '../../../core/accessibility/modal_accessibility.dart';

class SupportTicketDetailScreen extends ConsumerWidget {
  const SupportTicketDetailScreen({super.key, required this.ticketId});

  final String ticketId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final ticket = user == null
        ? const AsyncValue<SupportTicket?>.data(null)
        : ref.watch(supportTicketProvider((ticketId: ticketId, ownerId: user.id)));
    return GamePlanetScaffold(
      title: AppStrings.of(context).text('تفاصيل التذكرة'),
      showBackButton: true,
      actions: [
        IconButton(
          icon: const Icon(Icons.delete_outline),
          tooltip: AppStrings.of(context).text('حذف التذكرة'),
          onPressed: () => _confirmDeleteTicket(context, ref, ticketId),
        ),
      ],
      body: ticket.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: Text(
            AppStrings.of(context).text('تعذر تحميل تفاصيل التذكرة. حاول مجدداً.'),
          ),
        ),
        data: (value) {
          if (value == null) {
            return Center(
              child: Text(
                AppStrings.of(context).text('التذكرة غير متاحة أو لا تملك صلاحية عرضها.'),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Semantics(
                header: true,
                child: Text(value.subject, style: Theme.of(context).textTheme.headlineSmall),
              ),
              const SizedBox(height: 18),
              _TicketFact(
                label: AppStrings.of(context).text('الحالة'),
                value: _statusLabel(context, value.status),
              ),
              _TicketFact(
                label: AppStrings.of(context).text('تاريخ الإنشاء'),
                value: _formatDate(value.createdAt),
              ),
              _TicketFact(
                label: AppStrings.of(context).text('آخر تحديث'),
                value: _formatDate(value.updatedAt),
              ),
              const SizedBox(height: 16),
              Text(
                AppStrings.of(context).text('وصف التذكرة'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              SelectableText(value.description),
              if (value.adminReply != null &&
                  value.adminReply!.trim().isNotEmpty) ...[
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .primaryContainer
                        .withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.5),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.admin_panel_settings_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            AppStrings.of(context).text('رد الإدارة'),
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SelectableText(
                        value.adminReply!.trim(),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 32),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                  side: BorderSide(color: Theme.of(context).colorScheme.error),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.delete_forever_outlined),
                label: Text(AppStrings.of(context).text('حذف هذه التذكرة')),
                onPressed: () => _confirmDeleteTicket(context, ref, ticketId),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmDeleteTicket(
    BuildContext context,
    WidgetRef ref,
    String ticketId,
  ) async {
    final confirmed = await showGamePlanetDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          AppStrings.of(context).text('هل أنت متأكد من رغبتك في حذف هذه التذكرة؟'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(AppStrings.of(context).text('إلغاء')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(AppStrings.of(context).text('نعم')),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      try {
        final failedEvidence = await ref
            .read(supportTicketRepositoryProvider)
            .deleteTicket(ticketId);
        if (context.mounted) {
          // **النجاح الجزئي يُقال صريحاً** — انظر التعليق المطابق في
          // `support_screen.dart`: التذكرة تُحذف، ومقاطع دليلها في مخزن آخر
          // قد يتعذر تنظيفه، وإخفاء ذلك يجعل المستخدم يظن أن الصوت اختفى.
          final message = failedEvidence == 0
              ? AppStrings.of(context).text('تم حذف التذكرة بنجاح')
              : AppStrings.of(context).text(
                  'تم حذف التذكرة، لكن تعذر حذف {count} مقطع دليل صوتي من الخادم. أبلغ الإدارة.',
                  {'count': '$failedEvidence'},
                );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message)),
          );
          Navigator.of(context).pop();
        }
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppStrings.of(context).text('تعذر حذف التذكرة. حاول مرة أخرى.'),
              ),
            ),
          );
        }
      }
    }
  }

  String _formatDate(DateTime date) {
    final local = date.toLocal();
    return '${local.year.toString().padLeft(4, '0')}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}';
  }
}

class _TicketFact extends StatelessWidget {
  const _TicketFact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$label: $value',
      child: ExcludeSemantics(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text('$label: $value'),
        ),
      ),
    );
  }
}

String _statusLabel(BuildContext context, SupportTicketStatus status) => switch (status) {
  SupportTicketStatus.underReview => AppStrings.of(context).text('قيد المراجعة'),
  SupportTicketStatus.resolved => AppStrings.of(context).text('تمت المعالجة'),
};
