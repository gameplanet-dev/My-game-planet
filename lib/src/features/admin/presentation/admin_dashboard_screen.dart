import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';
import 'admin_tickets_screen.dart';
import 'admin_users_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return GamePlanetScaffold(
      title: s.text('لوحة الإدارة'),
      showBackButton: true,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Semantics(
            header: true,
            child: Text(
              s.text('لوحة الإدارة - Super Admin'),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 20),
          _AdminCard(
            title: s.text('مركز التذاكر'),
            subtitle: s.text('إدارة استفسارات المستخدمين ومشاكلهم والرد عليها.'),
            icon: Icons.confirmation_number_outlined,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AdminTicketsScreen()),
            ),
          ),
          const SizedBox(height: 16),
          _AdminCard(
            title: s.text('مركز المستخدمين'),
            subtitle: s.text('البحث عن حسابات المستخدمين وإدارة الحظر.'),
            icon: Icons.manage_accounts_outlined,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AdminUsersScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminCard extends StatelessWidget {
  const _AdminCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Icon(icon, size: 36, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
        ),
      ),
    );
  }
}
