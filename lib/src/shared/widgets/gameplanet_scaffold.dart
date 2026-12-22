import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/app_user.dart';

import '../../core/accessibility/accessibility.dart';
import '../../core/audio/audio_feedback_service.dart';
import '../../core/firebase/firebase_runtime.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/legal/external_legal_links.dart';
import '../../core/network/server_latency_monitor.dart';
import '../../core/router/app_router.dart';
import '../../core/router/last_route_memory.dart';
import '../../core/theme/gameplanet_semantics.dart';
import '../../core/theme/gameplanet_depth.dart';
import '../../core/theme/gameplanet_tokens.dart';
import '../../features/auth/application/session_controller.dart';
import '../../features/games/imported/imported_games_registry.dart';
import '../../features/rooms/application/active_room_controller.dart';
import '../../features/rooms/application/rooms_controller.dart';
import '../../features/rooms/application/voice_room_controller.dart';
import '../../features/rooms/data/firestore_rooms_repository.dart';
import '../models/room.dart';
import 'gameplanet_ui.dart';
import '../../core/accessibility/modal_accessibility.dart';

class GamePlanetScaffold extends ConsumerWidget {
  const GamePlanetScaffold({
    super.key,
    required this.title,
    required this.body,
    this.showBackButton = false,
    this.actions = const [],
    this.onBack,
    this.confirmExit = false,
    this.scaffoldKey,
    this.activeRoomId,
    this.activeUserIsPlayingMatch = false,
  });

  final String title;
  final Widget body;
  final bool showBackButton;
  final List<Widget> actions;
  final VoidCallback? onBack;
  final bool confirmExit;
  final GlobalKey<ScaffoldState>? scaffoldKey;
  final String? activeRoomId;
  final bool activeUserIsPlayingMatch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // يبدأ القياس فور ظهور أول واجهة من التطبيق، حتى لو لم تفتح القائمة بعد.
    ref.watch(serverLatencyProvider);
    final firebaseRuntime = ref.watch(firebaseRuntimeProvider);
    final currentUser = ref.watch(authControllerProvider).user;
    final backendUnavailable = currentUser != null && !firebaseRuntime.isReady;
    final scaffold = Scaffold(
      key: scaffoldKey,
      appBar: AppBar(
        automaticallyImplyLeading: !showBackButton,
        leading: showBackButton
            ? IconButton(
                tooltip: AppStrings.of(context).text('رجوع'),
                icon: Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? Icons.arrow_forward
                      : Icons.arrow_back,
                ),
                onPressed: () => _goBackSafely(context),
              )
            : null,
        title: Semantics(namesRoute: true, header: true, child: Text(title)),
        actions: actions,
      ),
      drawer: _MainDrawer(
        activeRoomId: activeRoomId ?? ref.watch(activeRoomIdProvider),
        activeUserIsPlayingMatch: activeUserIsPlayingMatch,
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: context.gp.heroGradient,
          ),
        ),
        child: Stack(
          children: [
            // وهج زخرفي علوي يمنح الشاشة إحساس «المسرح» بدل السطح المسطّح.
            // لا يحمل أي دلالة: لا نص، ولا دور، ولا ترتيب في قارئ الشاشة.
            PositionedDirectional(
              top: -120,
              start: -60,
              child: ExcludeSemantics(
                child: IgnorePointer(
                  child: Container(
                    width: 260,
                    height: 260,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          context.gp.glowPrimary.withValues(
                            alpha: context.gpIsDark ? 0.10 : 0.07,
                          ),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Column(
              children: [
                if (backendUnavailable)
                  Semantics(
                    liveRegion: true,
                    label: AppStrings.of(context).text(
                      firebaseRuntime.status == FirebaseRuntimeStatus.unsupported
                          ? 'الخدمات السحابية غير متاحة في هذه المنصة. البيانات المعروضة محلية وقد لا تحفظ.'
                          : 'تعذر الاتصال بالخدمات السحابية. البيانات المعروضة قد لا تكون متزامنة.',
                    ),
                    child: ExcludeSemantics(
                      child: Container(
                        width: double.infinity,
                        margin: const EdgeInsets.fromLTRB(
                          GpSpace.sm,
                          GpSpace.xs,
                          GpSpace.sm,
                          0,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: GpSpace.md,
                          vertical: GpSpace.sm,
                        ),
                        decoration: BoxDecoration(
                          color: context.gp.warningSurface,
                          borderRadius: GpRadius.rMd,
                          border: Border.all(
                            color: context.gp.warning.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.cloud_off_outlined,
                              size: 20,
                              color: context.gp.warning,
                            ),
                            const SizedBox(width: GpSpace.xs),
                            Expanded(
                              child: Text(
                                AppStrings.of(context).text(
                                  firebaseRuntime.status ==
                                          FirebaseRuntimeStatus.unsupported
                                      ? 'وضع محلي: الخدمات السحابية غير متاحة على هذه المنصة.'
                                      : 'الخدمات السحابية غير متاحة الآن؛ قد لا تتزامن التغييرات.',
                                ),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(color: context.gp.warning),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                Expanded(child: SafeArea(child: body)),
              ],
            ),
          ],
        ),
      ),
    );
    if (confirmExit) {
      return PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            // زر الرجوع يغلق القائمة الجانبية أولاً ولا يعامل ذلك كطلب خروج.
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
              return;
            }
            unawaited(_confirmExit(context, ref));
          }
        },
        child: scaffold,
      );
    }
    // بعض الصفحات قد تفتح مباشرة من استعادة الجلسة أو رابط داخلي، ولا تملك
    // عندها مساراً سابقاً. الرجوع المادي يجب أن يبقي المستخدم داخل التطبيق.
    if (showBackButton && onBack == null && !context.canPop()) {
      return PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) {
            _goBackSafely(context);
          }
        },
        child: scaffold,
      );
    }
    return scaffold;
  }

  void _goBackSafely(BuildContext context) {
    if (onBack != null) {
      onBack!();
      return;
    }
    if (context.canPop()) {
      context.pop();
      return;
    }
    context.go(AppRoutes.home);
  }

  Future<void> _confirmExit(BuildContext context, WidgetRef ref) async {
    final shouldExit = await showGamePlanetDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppStrings.of(context).text('هل تريد مغادرة GamePlanet؟')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(AppStrings.of(context).text('إلغاء')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(AppStrings.of(context).text('نعم')),
          ),
        ],
      ),
    );
    if (shouldExit == true) {
      await ref.read(voiceRoomControllerProvider.notifier).disconnect();
      await LastRouteMemory().clear();
      await SystemNavigator.pop();
    }
  }
}

class _MainDrawer extends ConsumerWidget {
  const _MainDrawer({this.activeRoomId, this.activeUserIsPlayingMatch = false});

  final String? activeRoomId;
  final bool activeUserIsPlayingMatch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(authControllerProvider).user;
    final isCurrentUserAdmin = (currentUser?.isAdmin ?? false) ||
        AppUser.isSystemAdmin(email: currentUser?.email) ||
        AppUser.isSystemAdmin(
          email: FirebaseAuth.instance.currentUser?.email,
          emailVerified: FirebaseAuth.instance.currentUser?.emailVerified,
        );
    final activeRoom = activeRoomId == null
        ? null
        : ref.watch(roomDetailsProvider(activeRoomId!)).asData?.value;
    final activeMembership = activeRoom != null && currentUser != null
        ? activeRoom.members
              .where((member) => member.userId == currentUser.id)
              .firstOrNull
        : null;
    final listenerForcedByOwner =
        activeMembership?.isGameListenerForcedByOwner == true ||
        activeMembership?.role == RoomMemberRole.listener;
    final listenerEnabled = activeMembership?.isListener ?? false;
    final latency = ref.watch(serverLatencyProvider);
    final s = AppStrings.of(context);
    final latencyLabel = latency.isOnline && latency.latencyMs != null
        ? s.text('زمن الاستجابة: {latency} مللي ثانية', {
            'latency': latency.latencyMs,
          })
        : latency.isChecking
        ? s.text('زمن الاستجابة: جار القياس')
        : s.text('زمن الاستجابة: غير متصل');
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: GpSpace.xs),
          children: [
            GpHeroHeader(
              accent: Theme.of(context).colorScheme.primary,
              leading: ExcludeSemantics(
                child: Container(
                  width: 52,
                  height: 52,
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
                      opacity: 0.34,
                    ),
                  ),
                  child: Icon(
                    Icons.sports_esports_outlined,
                    color: Theme.of(context).colorScheme.onPrimary,
                    size: 26,
                  ),
                ),
              ),
              title: 'GamePlanet',
              subtitle: currentUser?.displayName,
            ),
            const SizedBox(height: GpSpace.xs),
            ListTile(
              leading: const Icon(Icons.close_outlined),
              title: Text(s.text('إغلاق القائمة')),
              onTap: () => Navigator.of(context).pop(),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                GpSpace.lg,
                GpSpace.xs,
                GpSpace.lg,
                0,
              ),
              child: Semantics(
                header: true,
                child: Text(
                  s.text('الصفحة الرئيسية'),
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ),
            ),
            _DrawerDestination(
              label: s.text('الملف الشخصي'),
              icon: Icons.person_outline,
              route: AppRoutes.profile,
            ),
            _DrawerDestination(
              label: s.text('الأصدقاء'),
              icon: Icons.group_outlined,
              route: AppRoutes.friends,
            ),
            _DrawerDestination(
              label: s.text('المستخدمون المتصلون'),
              icon: Icons.people_outline,
              route: AppRoutes.onlineUsers,
            ),
            if (isCurrentUserAdmin)
              _DrawerDestination(
                label: s.text('مركز الإدارة'),
                icon: Icons.admin_panel_settings_outlined,
                route: AppRoutes.adminUsers,
              ),
            _DrawerDestination(
              label: s.text('الرسائل'),
              icon: Icons.markunread_outlined,
              route: activeRoomId == null
                  ? AppRoutes.messages
                  : AppRoutes.messagesForRoom(activeRoomId!),
            ),
            _DrawerDestination(
              label: s.text('الإعدادات'),
              icon: Icons.settings_outlined,
              route: AppRoutes.settings,
            ),
            SwitchListTile(
              secondary: ExcludeSemantics(
                child: Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: context.gp.spectator.withValues(
                      alpha: context.gpIsDark ? 0.16 : 0.10,
                    ),
                    borderRadius: GpRadius.rSm,
                  ),
                  child: Icon(
                    Icons.hearing_outlined,
                    size: 21,
                    color: context.gp.spectator,
                  ),
                ),
              ),
              title: Text(s.text('وضع المتفرج')),
              value: listenerEnabled,
              onChanged: (enabled) async {
                if (activeRoomId == null && enabled) {
                  Accessibility.announce(
                    context,
                    s.text('لا يمكن تفعيل وضع المتفرج لأنك خارج غرفة.'),
                  );
                  return;
                }
                if (enabled && activeUserIsPlayingMatch) {
                  Accessibility.announce(
                    context,
                    s.text('لا يمكن تفعيل وضع المتفرج أثناء المباراة.'),
                  );
                  return;
                }
                if (listenerForcedByOwner && !enabled) {
                  Accessibility.announce(
                    context,
                    s.text(
                      'لا يمكنك إلغاء وضع المتفرج لأن مالك الغرفة فعّله لك.',
                    ),
                  );
                  return;
                }
                if (activeRoomId != null && currentUser != null) {
                  try {
                    await ref
                        .read(roomsControllerProvider.notifier)
                        .setSelfGameListener(
                          roomId: activeRoomId!,
                          userId: currentUser.id,
                          enabled: enabled,
                        );
                  } on StateError catch (error) {
                    if (context.mounted) {
                      Accessibility.announce(
                        context,
                        s.errorText(error.message),
                      );
                    }
                    return;
                  }
                  // **الخادم اللعبي يحتاج إبلاغاً مستقلاً.**
                  //
                  // `setSelfGameListener` يكتب في Firestore فقط، وكائن
                  // المباراة يعرف المتفرّج من رسالة `set_spectator` لا من
                  // الوثيقة. فكان تفعيل «وضع المتفرج» من هذه القائمة يترك
                  // اللعبة تعتبر اللاعب **حاضراً**، فتُدخله في التشكيل وتنتظر
                  // دوره — بينما الواجهة تقول إنه متفرّج. أما الطريق الآخر
                  // (شاشة الغرفة) فيُبلغ اللعبة صراحةً، فافترق المسلكان.
                  //
                  // **ويُبلَّغ الخادم بعد نجاح الكتابة لا قبلها:** لو سبق
                  // الإبلاغ ثم رُفضت الكتابة، صار الخادم على حال والوثيقة على
                  // حال، وهو أسوأ من تأخّر الإبلاغ لحظة.
                  if (activeRoom != null) {
                    ImportedGamesRegistry.byRoomType(activeRoom.type)
                        ?.setMemberSpectator
                        ?.call(
                          room: activeRoom,
                          memberId: currentUser.id,
                          isSpectator: enabled,
                        );
                  }
                }
                if (enabled) {
                  unawaited(
                    ref
                        .read(audioFeedbackProvider)
                        .play(AppSound.spectatorModeEnabled),
                  );
                }
              },
            ),
            ListTile(
              leading: Icon(
                latency.isOnline
                    ? Icons.network_check_outlined
                    : Icons.network_locked_outlined,
                color: latency.isOnline
                    ? context.gp.online
                    : context.gp.offline,
              ),
              title: Text(
                latencyLabel,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: latency.isOnline ? context.gp.online : context.gp.mutedText,
                ),
              ),
              // الشارة زخرفية هنا: النص نفسه مذكور في `title`، فاستثناؤها
              // يمنع قارئ الشاشة من تكرار حالة الاتصال مرتين.
              trailing: ExcludeSemantics(
                child: GpStatusPill(
                  compact: true,
                  label: latency.isOnline
                      ? s.text('متصل الآن')
                      : latency.isChecking
                      ? s.text('جار التحقق من الاتصال')
                      : s.text('غير متصل'),
                  icon: latency.isOnline
                      ? Icons.check_circle_outline
                      : Icons.error_outline,
                  color: latency.isOnline ? context.gp.online : context.gp.offline,
                ),
              ),
            ),
            const Divider(),
            _DrawerDestination(
              label: s.text('المساعدة والدعم'),
              icon: Icons.support_agent_outlined,
              route: AppRoutes.support,
            ),
            _DrawerDestination(
              label: s.text('سياسة الخصوصية'),
              icon: Icons.privacy_tip_outlined,
              trailing: const Icon(Icons.open_in_new),
              onTap: (hostContext) =>
                  unawaited(openPrivacyPolicyInBrowser(hostContext)),
            ),
            _DrawerDestination(
              label: s.text('الشروط'),
              icon: Icons.description_outlined,
              trailing: const Icon(Icons.open_in_new),
              onTap: (hostContext) =>
                  unawaited(openTermsInBrowser(hostContext)),
            ),
            const SizedBox(height: GpSpace.xs),
            ListTile(
              leading: Icon(Icons.logout_outlined, color: context.gp.muted),
              title: Text(
                s.text('تسجيل الخروج'),
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: context.gp.muted,
                ),
              ),
              onTap: () async {
                final confirm = await showGamePlanetDialog<bool>(
                  context: context,
                  barrierDismissible: false,
                  builder: (dialogContext) => AlertDialog(
                    title: Text(s.text('هل تريد تسجيل الخروج؟')),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(false),
                        child: Text(s.text('إلغاء')),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.of(dialogContext).pop(true),
                        child: Text(s.text('نعم')),
                      ),
                    ],
                  ),
                );
                if (confirm != true || !context.mounted) return;

                final router = GoRouter.of(context);
                Navigator.of(context).pop();
                // لا تبق جلسة Agora أو آخر غرفة محفوظة بعد تسجيل الخروج.
                await ref
                    .read(voiceRoomControllerProvider.notifier)
                    .disconnect();
                ref.read(activeRoomIdProvider.notifier).clearActiveRoom();
                try {
                  await ref.read(authControllerProvider.notifier).signOut();
                } catch (_) {
                  // signOut يضع الجلسة في حالة غير مسجلة في finally حتى عند
                  // تعذر تحديث الحضور، لذا نستكمل تنظيف التنقل بشكل آمن.
                } finally {
                  await LastRouteMemory().clear();
                  router.go(AppRoutes.auth);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerDestination extends StatelessWidget {
  const _DrawerDestination({
    required this.label,
    required this.icon,
    this.route,
    this.onTap,
    this.trailing,
  }) : assert(route != null || onTap != null);

  final String label;
  final IconData icon;
  final String? route;
  final void Function(BuildContext hostContext)? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tint = Theme.of(context).colorScheme.primary;
    return ListTile(
      leading: ExcludeSemantics(
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tint.withValues(alpha: context.gpIsDark ? 0.16 : 0.10),
            borderRadius: GpRadius.rSm,
          ),
          child: Icon(icon, size: 21, color: tint),
        ),
      ),
      title: Text(label),
      trailing: trailing,
      onTap: () {
        final router = GoRouter.of(context);
        final navigator = Navigator.of(context);
        final hostContext = navigator.context;
        navigator.pop();
        if (onTap != null) {
          onTap!(hostContext);
          return;
        }
        // push يحافظ على الصفحة التي كانت خلف القائمة؛ لذلك يعود المستخدم
        // إليها عند الضغط على رجوع بدلاً من إغلاق التطبيق.
        router.push(route!);
      },
    );
  }
}
