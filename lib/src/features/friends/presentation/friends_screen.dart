import 'package:material_ui/material_ui.dart';

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/audio/audio_feedback_service.dart';
import '../../../core/l10n/app_strings.dart';

import '../../../core/router/app_router.dart';
import '../../../shared/models/app_user.dart';
import '../../../shared/models/friendship.dart';
import '../../../shared/models/room.dart';
import '../../../shared/widgets/password_room_join_dialog.dart';

import '../../../shared/widgets/gameplanet_scaffold.dart';
import '../../../shared/widgets/gameplanet_ui.dart';
import '../../../core/theme/gameplanet_semantics.dart';
import '../../../core/theme/gameplanet_tokens.dart';
import '../../auth/application/session_controller.dart';
import '../../auth/data/user_profile_repository.dart';
import '../../rooms/application/room_switch.dart';
import '../../rooms/application/rooms_controller.dart';
import '../../rooms/data/firestore_rooms_repository.dart';
import '../../rooms/presentation/knock_wait_dialog.dart';
import '../../social/data/social_repository.dart';
import '../../../core/accessibility/modal_accessibility.dart';

class FriendsScreen extends ConsumerWidget {
  const FriendsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(authControllerProvider).user;
    if (currentUser == null) {
      return GamePlanetScaffold(
        title: AppStrings.of(context).text('الأصدقاء'),
        showBackButton: true,
        body: Center(
          child: Text(
            AppStrings.of(context)
                .text('يجب تسجيل الدخول لفتح قائمة الأصدقاء.'),
          ),
        ),
      );
    }
    final relations = ref.watch(friendshipsProvider(currentUser.id));
    return DefaultTabController(
      length: 4,
      child: GamePlanetScaffold(
        title: AppStrings.of(context).text('الأصدقاء'),
        showBackButton: true,
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () => context.push(AppRoutes.findUsers),
                  icon: const Icon(Icons.person_add_alt_1_outlined),
                  label: Text(AppStrings.of(context).text('إضافة صديق')),
                ),
              ),
            ),
            TabBar(
              isScrollable: true,
              tabs: [
                Tab(text: AppStrings.of(context).text('قائمتي')),
                Tab(text: AppStrings.of(context).text('الطلبات المستلمة')),
                Tab(text: AppStrings.of(context).text('الطلبات المرسلة')),
                Tab(text: AppStrings.of(context).text('المحظورون')),
              ],
            ),
            Expanded(
              child: relations.when(
                loading: () => Semantics(
                  liveRegion: true,
                  label: AppStrings.of(context)
                      .text('جارٍ تحميل قائمة الأصدقاء.'),
                  child: const Center(child: CircularProgressIndicator()),
                ),
                error: (_, _) => Semantics(
                  liveRegion: true,
                  child: Center(
                    child: Text(
                      AppStrings.of(context)
                          .text('تعذر مزامنة قائمة الأصدقاء.'),
                    ),
                  ),
                ),
                data: (items) => TabBarView(
                  children: [
                    _FriendList(
                      relations:
                          (items
                              .where(
                                (item) =>
                                    item.status == FriendshipStatus.accepted,
                              )
                              .toList()
                            ..sort(
                              (first, second) =>
                                  first.user.presence == Presence.online
                                  ? -1
                                  : second.user.presence == Presence.online
                                  ? 1
                                  : first.user.displayName.compareTo(
                                      second.user.displayName,
                                    ),
                            )),
                      emptyText: AppStrings.of(context)
                          .text('لا يوجد أصدقاء مضافون حتى الآن.'),
                      showMessageAction: true,
                      currentUser: currentUser,
                    ),
                    _ReceivedRequests(
                      currentUserId: currentUser.id,
                      relations: items
                          .where(
                            (item) => item.status == FriendshipStatus.received,
                          )
                          .toList(),
                    ),
                    _FriendList(
                      relations: items
                          .where((item) => item.status == FriendshipStatus.sent)
                          .toList(),
                      emptyText: AppStrings.of(context)
                          .text('لا توجد طلبات صداقة مرسلة.'),
                    ),
                    _BlockedList(
                      currentUserId: currentUser.id,
                      relations: items
                          .where(
                            (item) => item.status == FriendshipStatus.blocked,
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FriendList extends ConsumerWidget {
  const _FriendList({
    required this.relations,
    required this.emptyText,
    this.showMessageAction = false,
    this.currentUser,
  });

  final List<Friendship> relations;
  final String emptyText;
  final bool showMessageAction;
  final AppUser? currentUser;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (relations.isEmpty) {
      return _EmptyFriendsState(message: emptyText);
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: relations.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, index) {
        final relation = relations[index];
        final isOnline = relation.user.presence == Presence.online;
        final theme = Theme.of(context);
        final gp = context.gp;
        return Semantics(
          button: true,
          label: showMessageAction
              ? AppStrings.of(context).text(
                  '{name}. {presence}. عرض الملف أو إرسال رسالة.',
                  {
                    'name': relation.user.displayName,
                    'presence': _presenceLabel(context, relation.user.presence),
                  },
                )
              : AppStrings.of(context).text('{name}. عرض الملف الشخصي.', {
                  'name': relation.user.displayName,
                }),
          onLongPress: showMessageAction
              ? () => _followFriend(context, ref, relation.user)
              : null,
          child: GpCard(
            padding: EdgeInsets.zero,
            child: InkWell(
              borderRadius: GpRadius.rLg,
              onTap: () =>
                  context.push(AppRoutes.userProfile(relation.user.id)),
              onLongPress: showMessageAction
                  ? () => _followFriend(context, ref, relation.user)
                  : null,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: GpSpace.md,
                  vertical: GpSpace.sm,
                ),
                child: Row(
                  children: [
                    ExcludeSemantics(
                      child: Stack(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: isOnline
                                    ? context.gp.accentGradient
                                    : [
                                        theme.colorScheme.surfaceContainerHighest,
                                        theme.colorScheme.surfaceContainerHigh,
                                      ],
                              ),
                            ),
                            child: Text(
                              _initial(relation.user.displayName),
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: isOnline
                                    ? theme.colorScheme.onPrimary
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          PositionedDirectional(
                            bottom: 0,
                            end: 0,
                            child: Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isOnline
                                    ? gp.online
                                    : (relation.user.presence == Presence.away
                                        ? gp.away
                                        : gp.offline),
                                border: Border.all(
                                  color: theme.colorScheme.surface,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: GpSpace.md),
                    Expanded(
                      child: ExcludeSemantics(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              relation.user.displayName,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Flexible(
                                  child: Text(
                                    '@${relation.user.handle}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                GpStatusPill(
                                  compact: true,
                                  label: _presenceLabel(
                                    context,
                                    relation.user.presence,
                                  ),
                                  icon: isOnline
                                      ? Icons.circle
                                      : (relation.user.presence == Presence.away
                                          ? Icons.access_time
                                          : Icons.circle_outlined),
                                  color: isOnline
                                      ? gp.online
                                      : (relation.user.presence == Presence.away
                                          ? gp.away
                                          : theme.colorScheme.outline),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (showMessageAction) ...[
                      IconButton(
                        tooltip: AppStrings.of(context).text(
                          'إرسال رسالة إلى {name}',
                          {'name': relation.user.displayName},
                        ),
                        icon: const Icon(Icons.chat_outlined),
                        onPressed: () => context.push(
                          AppRoutes.directChat(relation.user.id),
                        ),
                      ),
                    ] else
                      ExcludeSemantics(
                        child: Icon(
                          Directionality.of(context) == TextDirection.rtl
                              ? Icons.chevron_left
                              : Icons.chevron_right,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// **يدخل الغرفة بعد أن يترك ما قبلها.**
  ///
  /// كل مسارات الدخول في هذه الشاشة — كلمة المرور، ودقّ الباب، والعام — تمرّ
  /// من هنا. فلو أُضيف مسار رابع غداً لم يبقَ له أن ينسى الخروج من الغرفة
  /// السابقة: الخروج جزء من «الدخول» لا خطوة تُنسى بجانبه.
  ///
  /// **والخروج يقع بعد نجاح الانضمام لا قبله:** الطلب قد يُرفض أو ينتظر
  /// موافقة المالك، وإخراج المستخدم من غرفته قبل أن يُفتح له الباب يتركه
  /// بلا غرفة في أثناء الانتظار.
  Future<void> _enterRoom(
    BuildContext context,
    WidgetRef ref,
    String roomId,
  ) async {
    await leaveActiveRoomBeforeJoining(ref: ref, targetRoomId: roomId);
    if (!context.mounted) return;
    await context.push(AppRoutes.roomDetail(roomId));
  }

  Future<void> _followFriend(
    BuildContext context,
    WidgetRef ref,
    AppUser friend,
  ) async {
    final user = currentUser;
    if (user == null) {
      return;
    }
    if (friend.presence != Presence.online) {
      Accessibility.announce(
        context,
        AppStrings.of(context).text('لا يمكن تتبع الصديق لأنه غير متصل.'),
      );
      return;
    }
    var roomId = '';
    final knownRoom = ref
        .read(roomsControllerProvider)
        .where((candidate) => candidate.isMember(friend.id))
        .firstOrNull;
    if (knownRoom != null) {
      roomId = knownRoom.id;
    } else {
      // نقرأ الغرفة النشطة عبر المستودع لا عبر Firestore مباشرة: الواجهة
      // لا تعرف شيئاً عن التخزين، فيبقى هذا المسار قابلاً للاختبار بلا شبكة.
      try {
        final activeRoomId = await ref
            .read(userProfileRepositoryProvider)
            .findActiveRoomId(friend.id)
            .timeout(const Duration(seconds: 3));
        if (activeRoomId != null && activeRoomId.trim().isNotEmpty) {
          roomId = activeRoomId.trim();
        }
      } catch (_) {}
    }

    if (roomId.isEmpty) {
      if (!context.mounted) return;
      Accessibility.announce(
        context,
        AppStrings.of(context).text('الصديق متصل لكنه ليس في غرفة حالياً.'),
      );
      return;
    }

    String? roomName;
    String ownerName = friend.displayName;
    RoomPrivacy privacy = RoomPrivacy.public;
    RoomAccessMode accessMode = RoomAccessMode.knock;
    bool requiresKnock = false;

    if (knownRoom != null) {
      roomName = knownRoom.name;
      ownerName = knownRoom.ownerDisplayName;
      privacy = knownRoom.privacy;
      accessMode = knownRoom.accessMode;
      requiresKnock = knownRoom.requiresKnock;
    } else {
      try {
        final room = await ref
            .read(roomsRepositoryProvider)
            .getRoom(roomId)
            .timeout(const Duration(seconds: 3));
        if (room != null) {
          roomName = room.name;
          ownerName = room.ownerDisplayName;
          privacy = room.privacy;
          accessMode = room.accessMode;
          requiresKnock = room.requiresKnock;
        } else {
          if (context.mounted) {
            Accessibility.announce(
              context,
              AppStrings.of(context).text('لم تعد هذه الغرفة متاحة.'),
            );
          }
          return;
        }
      } catch (_) {}
    }

    if (!context.mounted) return;

    // 1. غرفة خاصة بكلمة مرور: إظهار نافذة كلمة المرور فورياً
    if (privacy == RoomPrivacy.private && accessMode == RoomAccessMode.password) {
      await _joinFriendPasswordRoom(context, ref, roomId, ownerName, roomName);
      return;
    }

    // 2. غرفة خاصة بالاستئذان (دق الباب): إرسال طلب دق الباب مباشرة
    if (privacy == RoomPrivacy.private && (accessMode == RoomAccessMode.knock || requiresKnock)) {
      try {
        final knockResult = await ref
            .read(roomsControllerProvider.notifier)
            .requestToJoin(roomId: roomId, user: user);
        if (!context.mounted) return;
        if (knockResult == RoomJoinResult.alreadyMember) {
          unawaited(
            ref.read(audioFeedbackProvider).playRoomEntrySequence(
                  isPrivateOrKnock: true,
                ),
          );
          Accessibility.announce(
            context,
            AppStrings.of(context).text(
              'تم فتح الباب. دخلت الغرفة {room}.',
              {'room': roomName ?? friend.displayName},
            ),
          );
          await _enterRoom(context, ref, roomId);
          return;
        }
        if (knockResult == RoomJoinResult.knockSubmitted) {
          unawaited(ref.read(audioFeedbackProvider).play(AppSound.doorKnock));
          // النافذة تحمل الانتظار كلّه: المؤقّت، ومتابعة القبول، والإعلان عن
          // كل نهاية. ولا نُعلن هنا لأن النافذة تُعلن بنفسها عند ظهورها.
          //
          // **ولا ندفع المستخدم إلى شاشة الغرفة الآن.** كان ذلك يضع غير العضو
          // في واجهة لا حقّ له فيها ثم تفقد شاشة الانضمام موضعها من تحت. الآن
          // يبقى هنا، ويُدفع إلى الغرفة بعد أن يُفتح الباب فعلاً.
          final outcome = await showKnockWaitDialog(
            context,
            roomId: roomId,
            roomName: roomName ?? friend.displayName,
            ownerDisplayName: ownerName,
          );
          if (!context.mounted) return;
          if (outcome == KnockWaitOutcome.entered) {
            unawaited(
              ref.read(audioFeedbackProvider).playRoomEntrySequence(
                    isPrivateOrKnock: true,
                  ),
            );
            await _enterRoom(context, ref, roomId);
          }
          return;
        }
        _handleJoinFailureResult(context, knockResult, ownerName);
      } on StateError catch (error) {
        if (context.mounted) {
          Accessibility.announce(
            context,
            AppStrings.of(context).errorText(error.message),
          );
        }
      }
      return;
    }

    // 3. غرفة عامة: الانضمام مباشرة مع تشغيل صوت الانضمام
    try {
      final result = await ref
          .read(roomsControllerProvider.notifier)
          .join(roomId: roomId, user: user);
      if (!context.mounted) {
        return;
      }
      switch (result) {
        case RoomJoinResult.joined:
        case RoomJoinResult.alreadyMember:
          unawaited(
            ref.read(audioFeedbackProvider).playRoomEntrySequence(
                  isPrivateOrKnock: false,
                ),
          );
          Accessibility.announce(
            context,
            AppStrings.of(context).text(
              'انضممت إلى الغرفة {room}.',
              {'room': roomName ?? friend.displayName},
            ),
          );
          await _enterRoom(context, ref, roomId);
          return;
        case RoomJoinResult.knockRequired:
          final knockResult = await ref
              .read(roomsControllerProvider.notifier)
              .requestToJoin(roomId: roomId, user: user);
          if (!context.mounted) return;
          if (knockResult == RoomJoinResult.knockSubmitted) {
            unawaited(ref.read(audioFeedbackProvider).play(AppSound.doorKnock));
            // المسار الثاني: غرفة بدت عامة فتبيّن أنها تُستأذَن. النافذة
            // واحدة والسلوك واحد — لا نسخة ثانية من المنطق نفسها.
            final outcome = await showKnockWaitDialog(
              context,
              roomId: roomId,
              roomName: roomName ?? friend.displayName,
              ownerDisplayName: ownerName,
            );
            if (!context.mounted) return;
            if (outcome == KnockWaitOutcome.entered) {
              unawaited(
                ref.read(audioFeedbackProvider).playRoomEntrySequence(
                      isPrivateOrKnock: true,
                    ),
              );
              await _enterRoom(context, ref, roomId);
            }
            return;
          }
          if (knockResult == RoomJoinResult.alreadyMember) {
            await _enterRoom(context, ref, roomId);
            return;
          }
          _handleJoinFailureResult(context, knockResult, ownerName);
          return;
        case RoomJoinResult.passwordRequired:
          await _joinFriendPasswordRoom(context, ref, roomId, ownerName, roomName);
          return;
        default:
          _handleJoinFailureResult(context, result, ownerName);
          return;
      }
    } on StateError catch (error) {
      if (context.mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).errorText(error.message),
        );
      }
    }
  }

  Future<void> _joinFriendPasswordRoom(
    BuildContext context,
    WidgetRef ref,
    String roomId,
    String ownerDisplayName,
    String? roomName,
  ) async {
    final joined = await showGamePlanetDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PasswordRoomJoinDialog(
        roomId: roomId,
        ownerDisplayName: ownerDisplayName,
      ),
    );
    if (joined != true || !context.mounted) return;
    unawaited(
      ref.read(audioFeedbackProvider).playRoomEntrySequence(
            isPrivateOrKnock: true,
          ),
    );
    Accessibility.announce(
      context,
      AppStrings.of(context).text(
        'تم فتح الباب. دخلت الغرفة {room}.',
        {'room': roomName ?? ownerDisplayName},
      ),
    );
    await _enterRoom(context, ref, roomId);
  }

  void _handleJoinFailureResult(
    BuildContext context,
    RoomJoinResult result,
    String ownerName,
  ) {
    final strings = AppStrings.of(context);
    final message = switch (result) {
      RoomJoinResult.ownerFriendsOnly => strings.text(
          'لا يمكنك الانضمام إلى هذه الغرفة بسبب إعدادات خصوصية المالك. الغرفة متاحة للأصدقاء فقط.',
        ),
      RoomJoinResult.blockedByOwner => strings.text(
          'أنت محظور شخصيًا من طرف {name}.',
          {'name': ownerName},
        ),
      RoomJoinResult.banned => strings.text('أنت محظور من هذه الغرفة.'),
      RoomJoinResult.notFound => strings.text('لم تعد هذه الغرفة متاحة.'),
      RoomJoinResult.roomFull =>
        strings.text('الغرفة ممتلئة (الحد الأقصى 10 أعضاء).'),
      _ => strings.text('تعذر الانضمام إلى الغرفة. حاول مرة أخرى.'),
    };
    Accessibility.announce(context, message);
  }
}

class _ReceivedRequests extends ConsumerWidget {
  const _ReceivedRequests({
    required this.currentUserId,
    required this.relations,
  });

  final String currentUserId;
  final List<Friendship> relations;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (relations.isEmpty) {
      return _EmptyFriendsState(
        message: AppStrings.of(context).text('لا توجد طلبات صداقة مستلمة.'),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: relations.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, index) {
        final relation = relations[index];
        final theme = Theme.of(context);
        return GpCard(
          padding: EdgeInsets.zero,
          child: InkWell(
            borderRadius: GpRadius.rLg,
            onTap: () => context.push(AppRoutes.userProfile(relation.user.id)),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: GpSpace.md,
                vertical: GpSpace.sm,
              ),
              child: Row(
                children: [
                  ExcludeSemantics(
                    child: Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: theme.colorScheme.primaryContainer,
                      ),
                      child: Text(
                        _initial(relation.user.displayName),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: GpSpace.md),
                  Expanded(
                    child: ExcludeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            relation.user.displayName,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '@${relation.user.handle}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Wrap(
                    spacing: 4,
                    children: [
                      IconButton(
                        tooltip: AppStrings.of(context).text('قبول طلب الصداقة'),
                        icon: Icon(
                          Icons.check_circle_outline,
                          color: theme.colorScheme.primary,
                        ),
                        onPressed: () => _accept(context, ref, relation),
                      ),
                      IconButton(
                        tooltip: AppStrings.of(context).text('رفض طلب الصداقة'),
                        icon: Icon(
                          Icons.cancel_outlined,
                          color: theme.colorScheme.error,
                        ),
                        onPressed: () => _reject(context, ref, relation),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _accept(
    BuildContext context,
    WidgetRef ref,
    Friendship relation,
  ) async {
    final confirm = await showGamePlanetDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          AppStrings.of(context).text(
            'هل تريد قبول طلب الصداقة من {name}؟',
            {'name': relation.user.displayName},
          ),
        ),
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
    if (confirm != true) return;
    try {
      await ref
          .read(socialRepositoryProvider)
          .acceptFriendRequest(
            requestId: relation.requestId,
            recipientId: currentUserId,
          );
      if (context.mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(
            context,
          ).text('تم قبول {name} صديقاً.', {'name': relation.user.displayName}),
        );
      }
    } on StateError catch (error) {
      if (context.mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).errorText(error.message),
        );
      }
    }
  }

  Future<void> _reject(
    BuildContext context,
    WidgetRef ref,
    Friendship relation,
  ) async {
    final confirm = await showGamePlanetDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          AppStrings.of(context).text(
            'هل تريد رفض طلب الصداقة من {name}؟',
            {'name': relation.user.displayName},
          ),
        ),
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
    if (confirm != true) return;
    try {
      await ref
          .read(socialRepositoryProvider)
          .rejectFriendRequest(
            requestId: relation.requestId,
            recipientId: currentUserId,
          );
      if (context.mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).text('تم رفض طلب الصداقة.'),
        );
      }
    } on StateError catch (error) {
      if (context.mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).errorText(error.message),
        );
      }
    }
  }
}

class _BlockedList extends ConsumerWidget {
  const _BlockedList({required this.currentUserId, required this.relations});

  final String currentUserId;
  final List<Friendship> relations;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (relations.isEmpty) {
      return _EmptyFriendsState(
        message: AppStrings.of(context).text('لا توجد حسابات محظورة.'),
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: relations.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (_, index) {
        final relation = relations[index];
        final theme = Theme.of(context);
        return GpCard(
          padding: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: GpSpace.md,
              vertical: GpSpace.sm,
            ),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colorScheme.surfaceContainerHighest,
                    ),
                    child: Text(
                      _initial(relation.user.displayName),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: GpSpace.md),
                Expanded(
                  child: ExcludeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          relation.user.displayName,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '@${relation.user.handle}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
                OutlinedButton(
                  onPressed: () async {
                    await ref
                        .read(socialRepositoryProvider)
                        .unblockUser(
                          requestId: relation.requestId,
                          blockerId: currentUserId,
                        );
                    if (context.mounted) {
                      Accessibility.announce(
                        context,
                        AppStrings.of(context).text('تم فك الحظر.'),
                      );
                    }
                  },
                  child: Text(AppStrings.of(context).text('فك الحظر')),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EmptyFriendsState extends StatelessWidget {
  const _EmptyFriendsState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: GpEmptyState(icon: Icons.group_outlined, title: message),
  );
}

String _presenceLabel(BuildContext context, Presence presence) =>
    switch (presence) {
      Presence.online => AppStrings.of(context).text('متصل الآن'),
      Presence.away => AppStrings.of(context).text('غير متاح حالياً'),
      Presence.offline => AppStrings.of(context).text('غير متصل'),
    };

String _initial(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return 'G';
  return trimmed.characters.first.toUpperCase();
}
