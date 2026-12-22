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
import '../../../core/theme/gameplanet_semantics.dart';
import '../../../core/theme/gameplanet_tokens.dart';
import '../../../shared/widgets/password_room_join_dialog.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';
import '../../../shared/widgets/gameplanet_ui.dart';

import '../../auth/application/session_controller.dart';
import '../../auth/data/user_profile_repository.dart';
import '../../rooms/application/room_switch.dart';
import '../../rooms/application/rooms_controller.dart';
import '../../rooms/data/firestore_rooms_repository.dart';
import '../../rooms/presentation/knock_wait_dialog.dart';
import '../../social/data/social_repository.dart';
import '../../users/data/user_directory_client.dart';
import '../../users/presentation/friend_room_status.dart';
import '../../../core/accessibility/modal_accessibility.dart';

class OnlineFriendsScreen extends ConsumerWidget {
  const OnlineFriendsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    if (user == null) {
      return GamePlanetScaffold(
        title: AppStrings.of(context).text('الأصدقاء المتصلون'),
        showBackButton: true,
        body: Center(
          child: Text(
            AppStrings.of(context)
                .text('يجب تسجيل الدخول لعرض الأصدقاء المتصلين.'),
          ),
        ),
      );
    }
    final friends = ref.watch(friendshipsProvider(user.id));
    final directory = ref.watch(onlineDirectoryProvider);
    return friends.when(
      loading: () => GamePlanetScaffold(
        title: AppStrings.of(context).text('الأصدقاء المتصلون'),
        showBackButton: true,
        body: Semantics(
          liveRegion: true,
          label: AppStrings.of(context).text('جارٍ تحميل الأصدقاء المتصلين.'),
          child: const Center(child: CircularProgressIndicator()),
        ),
      ),
      error: (_, _) => GamePlanetScaffold(
        title: AppStrings.of(context).text('الأصدقاء المتصلون'),
        showBackButton: true,
        body: Center(
          child: Text(
            AppStrings.of(context).text('تعذر تحميل الأصدقاء المتصلين.'),
          ),
        ),
      ),
      data: (relations) {
        final acceptedFriendIds = relations
            .where((relation) => relation.status == FriendshipStatus.accepted)
            .map((relation) => relation.user.id)
            .toSet();
        if (directory.isLoading) {
          return GamePlanetScaffold(
            title: AppStrings.of(context).text('الأصدقاء المتصلون'),
            showBackButton: true,
            body: Semantics(
              liveRegion: true,
              label: AppStrings.of(context)
                  .text('جارٍ تحميل الأصدقاء المتصلين.'),
              child: const Center(child: CircularProgressIndicator()),
            ),
          );
        }
        if (directory.hasError) {
          return GamePlanetScaffold(
            title: AppStrings.of(context).text('الأصدقاء المتصلون'),
            showBackButton: true,
            body: Center(
              child: Text(
                AppStrings.of(context).text('تعذر تحميل الأصدقاء المتصلين.'),
              ),
            ),
          );
        }
        final seenFriendIds = <String>{};
        final onlineFriends =
            (directory.asData?.value ?? const <DirectoryUser>[])
                .where(
                  (friend) =>
                      acceptedFriendIds.contains(friend.id) &&
                      friend.presence == 'online' &&
                      seenFriendIds.add(friend.id),
                )
                .toList(growable: false);
        return GamePlanetScaffold(
          title: AppStrings.of(
            context,
          ).text('الأصدقاء المتصلون: {count}', {'count': onlineFriends.length}),
          showBackButton: true,
          body: onlineFriends.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      AppStrings.of(context)
                          .text('لا يوجد أصدقاء متصلون حالياً.'),
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: onlineFriends.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, index) {
                    final friend = onlineFriends[index];
                    final statusText = _friendStatus(context, friend);
                    final isInRoom = friend.friendRoomId.isNotEmpty ||
                        friend.room != null;
                    final theme = Theme.of(context);
                    final gp = context.gp;

                    return Semantics(
                      container: true,
                      button: true,
                      excludeSemantics: true,
                      label: isInRoom
                          ? AppStrings.of(context).text(
                              '{status}. اضغط للتتبع، أو اضغط مطولاً لفتح الملف الشخصي.',
                              {'status': statusText},
                            )
                          : AppStrings.of(context).text(
                              '{status}. اضغط لفتح الملف الشخصي.',
                              {'status': statusText},
                            ),
                      onTap: () {
                        if (isInRoom) {
                          _followFriend(context, ref, friend, user);
                        } else {
                          context.push(AppRoutes.userProfile(friend.id));
                        }
                      },
                      onLongPress: () =>
                          context.push(AppRoutes.userProfile(friend.id)),
                      child: ExcludeSemantics(
                        child: GpCard(
                          padding: EdgeInsets.zero,
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: GpRadius.rLg,
                              onTap: () {
                                if (isInRoom) {
                                  _followFriend(context, ref, friend, user);
                                } else {
                                  context.push(AppRoutes.userProfile(friend.id));
                                }
                              },
                              onLongPress: () =>
                                  context.push(AppRoutes.userProfile(friend.id)),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: GpSpace.md,
                                  vertical: GpSpace.sm,
                                ),
                                child: Row(
                                  children: [
                                    Stack(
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
                                              colors: isInRoom
                                                  ? [
                                                      theme.colorScheme.primary,
                                                      theme.colorScheme.secondary,
                                                    ]
                                                  : context.gp.accentGradient,
                                            ),
                                          ),
                                          child: Text(
                                            _initial(friend.displayName),
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                              color: theme.colorScheme.onPrimary,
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
                                              color: isInRoom
                                                  ? theme.colorScheme.primary
                                                  : gp.online,
                                              border: Border.all(
                                                color: theme.colorScheme.surface,
                                                width: 2,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(width: GpSpace.md),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            friend.displayName,
                                            style: theme.textTheme.titleSmall
                                                ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 2),
                                          GpStatusPill(
                                            compact: true,
                                            label: statusText,
                                            icon: isInRoom
                                                ? Icons.sports_esports_outlined
                                                : Icons.circle,
                                            color: isInRoom
                                                ? theme.colorScheme.primary
                                                : gp.online,
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (isInRoom) ...[
                                      FilledButton.tonal(
                                        onPressed: () => _followFriend(
                                          context,
                                          ref,
                                          friend,
                                          user,
                                        ),
                                        style: FilledButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          minimumSize: const Size(0, 32),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.arrow_forward,
                                              size: 14,
                                            ),
                                            const SizedBox(width: 4),
                                            Text(
                                              AppStrings.of(context).text('تتبع'),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                    ],
                                    IconButton(
                                      tooltip: AppStrings.of(context).text(
                                        'الملف الشخصي لـ {name}',
                                        {'name': friend.displayName},
                                      ),
                                      icon: const Icon(
                                        Icons.account_circle_outlined,
                                      ),
                                      onPressed: () => context.push(
                                        AppRoutes.userProfile(friend.id),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        );
      },
    );
  }

  /// **يدخل الغرفة بعد أن يترك ما قبلها.**
  ///
  /// كل مسارات الدخول في هذه الشاشة — كلمة المرور، ودقّ الباب، والعام — تمرّ
  /// من هنا، فلا يبقى مسار ينسى الخروج من الغرفة السابقة.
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
    DirectoryUser friend,
    AppUser user,
  ) async {
    if (friend.presence != 'online') {
      Accessibility.announce(
        context,
        AppStrings.of(context).text('لا يمكن تتبع الصديق لأنه غير متصل.'),
      );
      return;
    }
    var roomId = friend.friendRoomId.trim();

    // آلية احتياطية للتحقق من غرفة الصديق في حال تأخر الخادم أو وجوده في غرفة عامة
    if (roomId.isEmpty) {
      final knownRoom = ref
          .read(roomsControllerProvider)
          .where((r) =>
              r.ownerId == friend.id ||
              r.members.any((m) => m.userId == friend.id))
          .firstOrNull;
      if (knownRoom != null) {
        roomId = knownRoom.id;
      }
    }
    if (roomId.isEmpty) {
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
      if (context.mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).text(
            '{name} متصل في الرئيسية وليس في غرفة حالياً.',
            {'name': friend.displayName},
          ),
        );
      }
      return;
    }

    // استخراج بيانات الغرفة بسرعة فائقة عبر الغرف المعلومة أو قراءة مستند الغرفة مباشرة دون فتح استماع طويل
    String? roomName;
    String ownerName = friend.displayName;
    RoomPrivacy privacy = RoomPrivacy.public;
    RoomAccessMode accessMode = RoomAccessMode.knock;
    bool requiresKnock = false;

    final knownRoom = ref
        .read(roomsControllerProvider)
        .where((candidate) => candidate.id == roomId)
        .firstOrNull;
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

    // 1. غرفة خاصة بكلمة مرور: إظهار نافذة كلمة المرور فورياً بدون أي تأخير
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
          // نافذة الانتظار تحمل الانتظار كلّه: القبول والرفض والمهلة.
          // ولا دفع لشاشة الغرفة قبل فتح الباب فعلاً — راجع
          // `knock_wait_dialog.dart` لسبب إبقاء شاشة الانضمام تحتها.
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
      if (!context.mounted) return;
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
            // المسار الثاني: غرفة بدت عامة فتبيّن أنها تُستأذَن.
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

  String _friendStatus(BuildContext context, DirectoryUser friend) {
    // المنطق انتقل إلى `friendRoomStatus` ليكون **مصدراً واحداً** بين هذه
    // الشاشة وورقة دعوة الأصدقاء؛ نسختان كانتا تعني أن إصلاح إحداهما يترك
    // الأخرى قديمة — وهو ما حدث.
    return friendRoomStatus(
      strings: AppStrings.of(context),
      languageCode: Localizations.localeOf(context).languageCode,
      displayName: friend.displayName,
      room: friend.room,
    );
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

  static String _initial(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'G';
    return trimmed.characters.first.toUpperCase();
  }
}
