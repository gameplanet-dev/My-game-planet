import 'package:material_ui/material_ui.dart';

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/audio/audio_feedback_service.dart';
import '../../../core/audio/startup_audio_controller.dart';
import '../../../core/permissions/app_permissions_service.dart';
import '../../../core/network/server_latency_monitor.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/notifications/gameplanet_notification_service.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/gameplanet_semantics.dart';
import '../../../core/theme/gameplanet_depth.dart';
import '../../../core/theme/gameplanet_tokens.dart';
import '../../settings/application/settings_controller.dart';
import '../../../shared/models/friendship.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';
import '../../../shared/widgets/gameplanet_ui.dart';
import '../../auth/application/session_controller.dart';
import '../../social/data/social_repository.dart';
import '../../users/data/user_directory_client.dart';

class HomeShellScreen extends ConsumerStatefulWidget {
  const HomeShellScreen({super.key});

  @override
  ConsumerState<HomeShellScreen> createState() => _HomeShellScreenState();
}

class _HomeShellScreenState extends ConsumerState<HomeShellScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_playRestoredSessionWelcome());
      unawaited(_requestStartupPermissions());
    });
  }

  Future<void> _requestStartupPermissions() async {
    final firstStartup = await ref
        .read(appPermissionsServiceProvider)
        .requestStartupPermissions();
    final user = ref.read(authControllerProvider).user;
    if (user == null) return;
    final settings = ref.read(settingsControllerProvider);
    final notifications = ref.read(gamePlanetNotificationServiceProvider);
    if (!settings.allowPushNotifications && !firstStartup) return;
    final result = settings.allowPushNotifications
        ? await notifications.restoreIfEnabled(
            userId: user.id,
            language: settings.language,
            enabled: true,
          )
        : await notifications.requestAndRegister(
            userId: user.id,
            language: settings.language,
          );
    if (result == NotificationRegistrationResult.cancelled) return;
    final shouldRemainEnabled =
        result == NotificationRegistrationResult.enabled ||
        result == NotificationRegistrationResult.serverUnavailable;
    if (!mounted || shouldRemainEnabled == settings.allowPushNotifications) {
      return;
    }
    ref
        .read(settingsControllerProvider.notifier)
        .update(settings.copyWith(allowPushNotifications: shouldRemainEnabled));
  }

  Future<void> _playRestoredSessionWelcome() async {
    final shouldPlay = ref
        .read(startupWelcomeAudioProvider.notifier)
        .takeQueuedWelcome();
    if (!shouldPlay) {
      return;
    }
    final audio = ref.read(audioFeedbackProvider);
    if (!mounted) {
      return;
    }
    await audio.stopIntroLoop();
    await audio.play(AppSound.loginSuccess);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).user;
    final friendships = user == null
        ? null
        : ref.watch(friendshipsProvider(user.id)).asData?.value;
    final directory = user == null ? null : ref.watch(onlineDirectoryProvider);
    final acceptedFriendIds =
        friendships
            ?.where((relation) => relation.status == FriendshipStatus.accepted)
            .map((relation) => relation.user.id)
            .toSet() ??
        const <String>{};
    final hasLiveDirectory =
        directory != null && !directory.hasError && directory.asData != null;
    final onlineFriendsCount = (directory?.asData?.value ?? const [])
        .where((friend) => friend.presence == 'online' && acceptedFriendIds.contains(friend.id))
        .map((friend) => friend.id)
        .toSet()
        .length;
    final server = ref.watch(serverLatencyProvider);
    final s = AppStrings.of(context);
    final isOnline = server.isOnline;
    final status = isOnline
        ? s.text('متصل الآن')
        : server.isChecking
        ? s.text('جار التحقق من الاتصال')
        : s.text('غير متصل');
    final displayName = user?.displayName ?? 'GamePlanet';
    final accent = isOnline ? context.gp.online : context.gp.offline;

    return GamePlanetScaffold(
      title: 'GamePlanet',
      confirmExit: true,
      body: ListView(
        padding: GpSpace.screen,
        children: [
          GpHeroHeader(
            accent: accent,
            leading: ExcludeSemantics(
              child: Container(
                width: 56,
                height: 56,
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
                    blur: 20,
                    opacity: 0.32,
                  ),
                ),
                child: Text(
                  _initial(displayName),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: Theme.of(context).colorScheme.onPrimary,
                  ),
                ),
              ),
            ),
            title: displayName,
            subtitle: status,
            // الحالة مذكورة في `subtitle`، فالشارة زخرفية هنا ولا تُنطق مرتين.
            trailing: ExcludeSemantics(
              child: GpStatusPill(
                compact: true,
                label: status,
                icon: isOnline
                    ? Icons.check_circle_outline
                    : Icons.error_outline,
                color: accent,
              ),
            ),
          ),
          GpActionTile(
            icon: Icons.group_outlined,
            title: hasLiveDirectory
                ? s.text('الأصدقاء المتصلون: {count}', {
                    'count': onlineFriendsCount,
                  })
                : s.text('الأصدقاء المتصلون'),
            onPressed: () => context.push(AppRoutes.onlineFriends),
          ),
          GpActionTile(
            icon: Icons.add_circle_outline,
            title: s.text('إنشاء غرفة'),
            onPressed: () => context.push(AppRoutes.createRoom),
          ),
          const SizedBox(height: GpSpace.sm),
          GpActionTile(
            icon: Icons.meeting_room_outlined,
            title: s.text('الانضمام إلى غرفة'),
            accent: Theme.of(context).colorScheme.secondary,
            onPressed: () => context.push(AppRoutes.rooms),
          ),
          GpActionTile(
            icon: Icons.forum_outlined,
            title: s.text('الرسائل'),
            accent: context.gp.spectator,
            onPressed: () => context.push(AppRoutes.messages),
          ),
          const SizedBox(height: GpSpace.xl),
        ],
      ),
    );
  }

  static String _initial(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'G';
    return trimmed.characters.first.toUpperCase();
  }
}
