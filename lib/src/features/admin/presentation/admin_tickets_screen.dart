import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../shared/models/support_ticket.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';
import '../../support/data/support_ticket_repository.dart';

final adminTicketsProvider = StreamProvider.autoDispose<List<SupportTicket>>((ref) {
  return ref.watch(supportTicketRepositoryProvider).watchAllTickets();
});

class AdminTicketsScreen extends ConsumerWidget {
  const AdminTicketsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = AppStrings.of(context);
    final ticketsAsync = ref.watch(adminTicketsProvider);

    return GamePlanetScaffold(
      title: s.text('مركز التذاكر'),
      showBackButton: true,
      body: ticketsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Center(child: Text(s.text('حدث خطأ في تحميل التذاكر.'))),
        data: (tickets) {
          if (tickets.isEmpty) {
            return Center(child: Text(s.text('لا توجد تذاكر حالياً.')));
          }
          return ListView.builder(
            itemCount: tickets.length,
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final ticket = tickets[index];
              return Card(
                child: ListTile(
                  title: Text(ticket.subject),
                  subtitle: Text(ticket.status == SupportTicketStatus.resolved ? s.text('تم الحل') : s.text('قيد المراجعة')),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AdminTicketDetailScreen(ticket: ticket),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class AdminTicketDetailScreen extends ConsumerStatefulWidget {
  const AdminTicketDetailScreen({super.key, required this.ticket});
  final SupportTicket ticket;

  @override
  ConsumerState<AdminTicketDetailScreen> createState() => _AdminTicketDetailScreenState();
}

class _AdminTicketDetailScreenState extends ConsumerState<AdminTicketDetailScreen> {
  final _replyController = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _replyController.text = widget.ticket.adminReply ?? '';
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _submitReply(BuildContext context) async {
    setState(() => _isSaving = true);
    try {
      await ref.read(supportTicketRepositoryProvider).updateTicketStatusAndReply(
            widget.ticket.id,
            SupportTicketStatus.resolved,
            _replyController.text.trim(),
          );
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return GamePlanetScaffold(
      title: s.text('تفاصيل التذكرة'),
      showBackButton: true,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('${s.text("الموضوع")}: ${widget.ticket.subject}', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text('${s.text("الوصف")}: ${widget.ticket.description}'),
          const SizedBox(height: 20),
          TextField(
            controller: _replyController,
            maxLines: 5,
            decoration: InputDecoration(
              labelText: s.text('رد الإدارة'),
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _isSaving ? null : () => _submitReply(context),
            child: _isSaving ? const CircularProgressIndicator() : Text(s.text('إرسال الرد وإغلاق التذكرة')),
          ),
        ],
      ),
    );
  }
}
