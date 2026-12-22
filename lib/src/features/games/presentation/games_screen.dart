import 'package:material_ui/material_ui.dart';

import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/gameplanet_semantics.dart';
import '../../../core/theme/gameplanet_tokens.dart';
import '../../../shared/models/game_definition.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';
import '../../../shared/widgets/gameplanet_ui.dart';

class GamesScreen extends StatelessWidget {
  const GamesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return GamePlanetScaffold(
      title: s.text('الألعاب'),
      showBackButton: true,
      body: GamesList(
        onOpen: (game) {
          final type = GameRegistry.roomQueryValue(game);
          final location = type.isEmpty
              ? AppRoutes.rooms
              : Uri(
                  path: AppRoutes.rooms,
                  queryParameters: {'type': type},
                ).toString();
          context.push(location);
        },
      ),
    );
  }
}

/// قائمة الألعاب **بلا سقالة ولا توجيه** — تُبنى في الاختبارات مباشرة.
///
/// **لماذا فُصلت عن [GamesScreen]؟** لأن الشاشة تُغلَّف بـ[GamePlanetScaffold]
/// الذي يراقب Firebase والمصادقة وزمن الخادم، فبناء الشاشة كاملة في اختبار
/// widget يستدعي تهيئة خدمات لا علاقة لها بالألعاب — فيصير الاختبار هشّاً
/// ويُقاس فيه ما ليس موضع العقد. والفصل يجعل العقد المقيس واحداً صريحاً:
/// **لعبة غير متاحة لا تُنتج نداء فتح إطلاقاً**.
///
/// ولا يُغيّر الفصل أي سلوك: الشاشة تمرّر `onOpen` الذي يدفع المسار نفسه.
class GamesList extends StatelessWidget {
  const GamesList({super.key, required this.onOpen, this.games});

  /// يُنادى عند النقر على لعبة **متاحة** فقط.
  final void Function(GameDefinition game) onOpen;

  /// الفهرس المستعمل؛ افتراضه [gameCatalog]، ويُمرَّر في الاختبارات.
  final List<GameDefinition>? games;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final catalog = games ?? gameCatalog;
    return ListView.separated(
      padding: GpSpace.screen,
      itemCount: catalog.length,
      separatorBuilder: (_, _) => const SizedBox(height: GpSpace.sm),
      itemBuilder: (_, index) {
        final game = catalog[index];
        final isAvailable = game.availability == GameAvailability.available;
        final title = game.titleFor(
          Localizations.localeOf(context).languageCode,
        );
        final statusLabel = isAvailable ? s.text('متاحة') : s.text('قريباً');

        return GameCard(
          title: title,
          statusLabel: statusLabel,
          isAvailable: isAvailable,
          // **هذا هو العقد:** لا مسار فتح لغير المتاحة — لا غرفة ولا شاشة
          // فارغة ولا زرّ يبدو فعّالاً ولا يستجيب.
          onPressed: isAvailable ? () => onOpen(game) : null,
        );
      },
    );
  }
}

/// بطاقة لعبة واحدة.
///
/// تُعلن عن نفسها كعنصر واحد: الاسم والحالة في `label`، ثم يُستثنى المحتوى
/// البصري فلا يُقرأ الاسم مرتين ولا تُقرأ الأيقونة.
class GameCard extends StatelessWidget {
  const GameCard({
    super.key,
    required this.title,
    required this.statusLabel,
    required this.isAvailable,
    required this.onPressed,
  });

  final String title;
  final String statusLabel;
  final bool isAvailable;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final gp = context.gp;
    final theme = Theme.of(context);
    final tint = isAvailable
        ? theme.colorScheme.primary
        : gp.offline;
    final interactive = isAvailable && onPressed != null;

    final visual = GpCard(
      padding: EdgeInsets.zero,
      glowColor: interactive ? tint : null,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: interactive ? onPressed : null,
          borderRadius: GpRadius.rLg,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: GpSpace.md,
              vertical: GpSpace.md,
            ),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        tint.withValues(alpha: isAvailable ? 0.28 : 0.12),
                        tint.withValues(alpha: isAvailable ? 0.10 : 0.04),
                      ],
                    ),
                    borderRadius: GpRadius.rMd,
                    border: Border.all(
                      color: tint.withValues(alpha: isAvailable ? 0.36 : 0.18),
                    ),
                  ),
                  child: Icon(
                    isAvailable
                        ? Icons.headset_mic_outlined
                        : Icons.lock_outline,
                    size: 27,
                    color: tint,
                  ),
                ),
                const SizedBox(width: GpSpace.md),
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.titleLarge?.copyWith(
                      color: interactive
                          ? theme.colorScheme.onSurface
                          : gp.mutedText,
                    ),
                  ),
                ),
                const SizedBox(width: GpSpace.xs),
                GpStatusPill(
                  compact: true,
                  label: statusLabel,
                  icon: isAvailable
                      ? Icons.play_circle_outline
                      : Icons.schedule_outlined,
                  color: isAvailable ? gp.success : gp.offline,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    return Semantics(
      button: interactive,
      enabled: interactive,
      label: '$title، $statusLabel',
      onTap: interactive ? onPressed : null,
      child: ExcludeSemantics(child: visual),
    );
  }
}
