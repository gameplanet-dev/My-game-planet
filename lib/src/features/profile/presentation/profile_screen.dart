import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/gameplanet_semantics.dart';
import '../../../core/theme/gameplanet_depth.dart';
import '../../../core/theme/gameplanet_tokens.dart';
import '../../../shared/models/app_user.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';
import '../../../shared/widgets/gameplanet_ui.dart';
import '../../auth/application/session_controller.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final s = AppStrings.of(context);
    if (user == null) {
      return Scaffold(
        body: GpEmptyState(
          icon: Icons.person_off_outlined,
          title: s.text('لا توجد جلسة مستخدم.'),
        ),
      );
    }
    return GamePlanetScaffold(
      title: s.text('الملف الشخصي'),
      showBackButton: true,
      body: ListView(
        padding: GpSpace.screen,
        children: [
          GpHeroHeader(
            leading: ExcludeSemantics(
              child: Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: context.gp.accentGradient,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: GpDepth.accent(
                    context,
                    context.gp.glowPrimary,
                    blur: 22,
                    opacity: 0.32,
                  ),
                ),
                child: Text(
                  _initial(user.displayName),
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ),
            ),
            title: user.displayName,
            subtitle: '@${user.handle}',
          ),
          const SizedBox(height: GpSpace.md),
          _InfoCard(
            icon: Icons.badge_outlined,
            label: s.text('الاسم'),
            value: user.displayName,
          ),
          _InfoCard(
            icon: Icons.alternate_email_outlined,
            label: s.text('اسم المستخدم'),
            value: '@${user.handle}',
          ),
          _InfoCard(
            icon: Icons.wc_outlined,
            label: s.text('الجنس'),
            value: _genderLabel(context, user.gender),
          ),
          // `تاريخ الميلاد` أُزيل من العرض: لا يظهر لأي شخص في المنصة.
          _InfoCard(
            icon: Icons.public_outlined,
            label: s.text('الدولة'),
            value: user.country,
          ),
          _InfoCard(
            icon: Icons.event_available_outlined,
            label: s.text('تاريخ الانضمام إلى GamePlanet'),
            value: user.joinedAt == null
                ? s.text('غير متاح')
                : _dateLabel(user.joinedAt!),
          ),
          _InfoCard(
            icon: Icons.notes_outlined,
            label: s.text('النبذة'),
            value: user.bio.isEmpty ? s.text('لا توجد نبذة بعد.') : user.bio,
          ),
          const SizedBox(height: GpSpace.md),
          FilledButton.icon(
            onPressed: () => context.push(AppRoutes.profileEdit),
            icon: const Icon(Icons.edit_outlined),
            label: Text(s.text('تعديل الملف الشخصي')),
          ),
          const SizedBox(height: GpSpace.xl),
        ],
      ),
    );
  }
}

String _initial(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return 'G';
  return trimmed.characters.first.toUpperCase();
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tint = Theme.of(context).colorScheme.primary;
    return GpCard(
      padding: EdgeInsets.zero,
      margin: const EdgeInsets.symmetric(vertical: GpSpace.xxs),
      child: ListTile(
        leading: ExcludeSemantics(
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: context.gpIsDark ? 0.16 : 0.10),
              borderRadius: GpRadius.rSm,
            ),
            child: Icon(icon, size: 20, color: tint),
          ),
        ),
        title: Text(label),
        subtitle: Text(value),
      ),
    );
  }
}

String _genderLabel(BuildContext context, Gender gender) => switch (gender) {
  Gender.male => AppStrings.of(context).text('ذكر'),
  Gender.female => AppStrings.of(context).text('أنثى'),
  Gender.preferNotToSay => AppStrings.of(context).text('أفضل عدم الإجابة'),
};

String _dateLabel(DateTime date) => '${date.year}/${date.month}/${date.day}';
