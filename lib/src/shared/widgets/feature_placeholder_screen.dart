import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/accessibility/accessibility.dart';
import '../../core/l10n/app_strings.dart';
import 'gameplanet_scaffold.dart';

class FeaturePlaceholderScreen extends StatelessWidget {
  const FeaturePlaceholderScreen({super.key, required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return GamePlanetScaffold(
      title: title,
      showBackButton: true,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Semantics(
            liveRegion: true,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.construction_outlined, size: 48),
                const SizedBox(height: 16),
                ScreenHeading(text: title),
                const SizedBox(height: 12),
                Text(
                  AppStrings.of(context).text(
                    'هذه الواجهة ضمن مسار البناء الحالي. ستُستبدل بالوظيفة الكاملة في المرحلة التالية.',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: () => context.go('/home'),
                  icon: const Icon(Icons.home_outlined),
                  label: Text(
                    AppStrings.of(context).text('العودة إلى الصفحة الرئيسية'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
