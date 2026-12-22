import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/models/support_ticket.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';
import '../../auth/application/session_controller.dart';
import '../data/support_ticket_repository.dart';
import '../../../core/accessibility/modal_accessibility.dart';

class SupportScreen extends ConsumerWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final tickets = user == null
        ? const AsyncValue<List<SupportTicket>>.data([])
        : ref.watch(userSupportTicketsProvider(user.id));
    final ticketItems = tickets.maybeWhen(
      data: (items) => items,
      orElse: () => const <SupportTicket>[],
    );
    return GamePlanetScaffold(
      title: AppStrings.of(context).text('الدعم والتذاكر'),
      showBackButton: true,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ElevatedButton.icon(
            onPressed: () => context.push(AppRoutes.createTicket),
            icon: const Icon(Icons.add_comment_outlined),
            label: Text(AppStrings.of(context).text('إنشاء تذكرة دعم')),
          ),
          const SizedBox(height: 24),
          Semantics(
            header: true,
            child: Text(
              AppStrings.of(context).text('تذاكري السابقة'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          const SizedBox(height: 10),
          if (tickets.isLoading)
            const Center(child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ))
          else if (tickets.hasError)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  AppStrings.of(context).text('تعذر تحميل تذاكر الدعم. حاول مجدداً.'),
                ),
              ),
            )
          else if (ticketItems.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  AppStrings.of(context).text('لا توجد تذاكر دعم سابقة.'),
                ),
              ),
            )
          else
            for (final ticket in ticketItems)
              Card(
                child: ListTile(
                  title: Text(ticket.subject),
                  subtitle: Text(_ticketStatusLabel(context, ticket.status)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.delete_outline, size: 22),
                        tooltip: AppStrings.of(context).text('حذف التذكرة'),
                        onPressed: () => _confirmDeleteTicket(context, ref, ticket.id),
                      ),
                      Icon(
                        Directionality.of(context) == TextDirection.rtl
                            ? Icons.chevron_left
                            : Icons.chevron_right,
                      ),
                    ],
                  ),
                  onTap: () => context.push(
                    AppRoutes.supportTicketDetails(ticket.id),
                  ),
                ),
              ),
        ],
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
          // **النجاح الجزئي يُقال صريحاً.** التذكرة حُذفت فعلاً، لكن مقاطع
          // دليلها تعيش في مخزن آخر وقد يتعذر تنظيفها. وقول «تم الحذف» وحدها
          // يجعل المستخدم يظنّ أن صوت المحادثة الخاصة اختفى معها وهو باقٍ.
          final message = failedEvidence == 0
              ? AppStrings.of(context).text('تم حذف التذكرة بنجاح')
              : AppStrings.of(context).text(
                  'تم حذف التذكرة، لكن تعذر حذف {count} مقطع دليل صوتي من الخادم. أبلغ الإدارة.',
                  {'count': '$failedEvidence'},
                );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(message)),
          );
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
}

String _ticketStatusLabel(BuildContext context, SupportTicketStatus status) =>
    switch (status) {
      SupportTicketStatus.underReview => AppStrings.of(
        context,
      ).text('قيد المراجعة'),
      SupportTicketStatus.resolved => AppStrings.of(
        context,
      ).text('تمت المعالجة'),
    };
