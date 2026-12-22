import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/audio/audio_feedback_service.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/gameplanet_semantics.dart';
import '../../../core/theme/gameplanet_tokens.dart';
import '../../../shared/models/app_user.dart';
import '../../../shared/models/direct_message.dart';
import '../../../shared/widgets/gameplanet_ui.dart';
import '../../../shared/models/room_invitation.dart';
import '../../../shared/models/room.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';
import '../../auth/application/session_controller.dart';
import '../../rooms/application/rooms_controller.dart';
import '../../rooms/application/room_chat_controller.dart';
import '../../rooms/application/room_switch.dart';
import '../../rooms/data/firestore_rooms_repository.dart';
import '../../rooms/data/room_invitation_repository.dart';
import '../../social/data/social_repository.dart';
import '../../../core/accessibility/modal_accessibility.dart';

class MessagesInboxScreen extends ConsumerWidget {
  const MessagesInboxScreen({super.key, this.activeRoomId});

  final String? activeRoomId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    if (user == null) {
      return GamePlanetScaffold(
        title: AppStrings.of(context).text('الرسائل'),
        showBackButton: true,
        body: Center(
          child: Text(
            AppStrings.of(context).text('يجب تسجيل الدخول لفتح الرسائل.'),
          ),
        ),
      );
    }
    return DefaultTabController(
      length: 3,
      initialIndex: activeRoomId == null ? 1 : 0,
      child: GamePlanetScaffold(
        title: AppStrings.of(context).text('الرسائل'),
        showBackButton: true,
        body: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: TabBar(
                tabs: [
                  Tab(
                    icon: const Icon(Icons.forum_outlined),
                    text: AppStrings.of(context).text('رسائل الغرف'),
                  ),
                  Tab(
                    icon: const Icon(Icons.markunread_outlined),
                    text: AppStrings.of(context).text('الرسائل الخاصة'),
                  ),
                  Tab(
                    icon: const Icon(Icons.mail_outline),
                    text: AppStrings.of(context).text('الدعوات'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _RoomMessagesTab(activeRoomId: activeRoomId),
                  const _PrivateMessagesTab(),
                  const _InvitationsTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RoomMessagesTab extends ConsumerWidget {
  const _RoomMessagesTab({this.activeRoomId});

  final String? activeRoomId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    if (user == null) {
      return Center(
        child: Text(
          AppStrings.of(context).text('يجب تسجيل الدخول لعرض رسائل الغرف.'),
        ),
      );
    }
    if (activeRoomId == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            AppStrings.of(context)
                .text('افتح غرفة من القائمة لعرض رسائلها هنا.'),
          ),
        ),
      );
    }
    final localRoom = ref
        .watch(roomsControllerProvider)
        .where(
          (candidate) =>
              candidate.id == activeRoomId && candidate.isMember(user.id),
        )
        .firstOrNull;
    if (localRoom != null) {
      return _RoomConversationPanel(room: localRoom);
    }
    final remoteRoom = ref.watch(roomDetailsProvider(activeRoomId!));
    return remoteRoom.when(
      loading: () => Semantics(
        liveRegion: true,
        label: AppStrings.of(context).text('جارٍ تحميل الغرفة.'),
        child: const Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            AppStrings.of(context).text(
              'تعذر تحميل الغرفة النشطة. تحقق من الاتصال ثم حاول مرة أخرى.',
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
      data: (room) {
        if (room == null || !room.isMember(user.id)) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                AppStrings.of(context)
                    .text('لا توجد رسائل للغرفة النشطة لعرضها حالياً.'),
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return _RoomConversationPanel(room: room);
      },
    );
  }
}

class _RoomConversationPanel extends ConsumerStatefulWidget {
  const _RoomConversationPanel({required this.room});

  final Room room;

  @override
  ConsumerState<_RoomConversationPanel> createState() =>
      _RoomConversationPanelState();
}

class _RoomConversationPanelState
    extends ConsumerState<_RoomConversationPanel> {
  final _composerController = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _composerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final room = widget.room;
    final user = ref.watch(authControllerProvider).user;
    final messages = ref.watch(roomMessagesProvider(room.id));
    final membership = user == null
        ? null
        : room.members.where((member) => member.userId == user.id).firstOrNull;
    // **`blockAllText` كان ساقطاً هنا وحده.** لوحة الدردشة داخل الغرفة
    // (`room_chat_panel`) تفحصه، وتبويب «رسائل الغرف» في صندوق الرسائل لا
    // يفحصه — فحين يُغلق المالك الكتابة على الجميع يبقى الحقل مفتوحاً لمن
    // يكتب من هنا. والنتيجة أسوأ من حقل مفتوح: الضغط على «إرسال» يرمي
    // `permission-denied` من القواعد، فلا رسالة ولا سبب مفهوم.
    final writingBlocked =
        ((membership?.isTextBlocked ?? false) || room.blockAllText) &&
        !room.isOwner(user?.id ?? '');
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
          child: Semantics(
            header: true,
            child: Text(
              AppStrings.of(context)
                  .text('رسائل غرفة {room}', {'room': room.name}),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        Expanded(
          child: messages.when(
            loading: () => Semantics(
              liveRegion: true,
              label: AppStrings.of(context).text('جارٍ تحميل رسائل الغرفة.'),
              child: const Center(child: CircularProgressIndicator()),
            ),
            error: (_, _) => Semantics(
              liveRegion: true,
              child: Center(
                child: Text(
                  AppStrings.of(context).text('تعذر تحميل رسائل الغرفة.'),
                ),
              ),
            ),
            data: (items) => items.isEmpty
                ? Semantics(
                    liveRegion: true,
                    child: GpEmptyState(
                      icon: Icons.forum_outlined,
                      title: AppStrings.of(context)
                          .text('لا توجد رسائل في هذه الغرفة حتى الآن.'),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (_, index) {
                      final message = items[index];
                      final isOwnMessage = message.senderId == user?.id;
                      return Semantics(
                        label: AppStrings.of(context)
                            .text('{name}: {message}', {
                              'name': isOwnMessage
                                  ? AppStrings.of(context).text('أنت')
                                  : message.senderDisplayName,
                              'message': message.body,
                            }),
                        child: Card(
                          child: ListTile(
                            leading: Icon(
                              isOwnMessage
                                  ? Icons.account_circle_outlined
                                  : Icons.person_outline,
                            ),
                            title: Text(
                              isOwnMessage
                                  ? AppStrings.of(context).text('أنت')
                                  : message.senderDisplayName,
                            ),
                            subtitle: Text(message.body),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
        if (writingBlocked)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Semantics(
              liveRegion: true,
              child: Text(
                AppStrings.of(context).text(
                  'لا يمكنك إرسال رسالة لأن مالك الغرفة عطّل الدردشة الكتابية عنك.',
                ),
              ),
            ),
          ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _composerController,
                    enabled: !_isSending && !writingBlocked,
                    // **الحدّ من القواعد لا من الذوق:** `firestore.rules`
                    // ترفض أي رسالة تتجاوز ٣٠٠ حرف، ولوحة الغرفة تُعلن الحدّ
                    // للمستخدم قبل أن يكتبه. وغيابه هنا يعني أن يكتب المرء
                    // رسالة طويلة ثم تُرفض كاملة بلا سبب ظاهر.
                    maxLength: 300,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(room, user, writingBlocked),
                    decoration: InputDecoration(
                      labelText: AppStrings.of(context)
                          .text('اكتب رسالة للغرفة'),
                      hintText: AppStrings.of(context).text('اكتب رسالتك هنا'),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: AppStrings.of(context).text('إرسال'),
                  onPressed: _isSending || writingBlocked
                      ? null
                      : () => _send(room, user, writingBlocked),
                  icon: _isSending
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.send_outlined),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _send(Room room, AppUser? user, bool writingBlocked) async {
    if (user == null || _isSending) {
      return;
    }
    if (writingBlocked) {
      Accessibility.announce(
        context,
        AppStrings.of(context).text(
          'لا يمكنك إرسال رسالة لأن مالك الغرفة عطّل الدردشة الكتابية عنك.',
        ),
      );
      return;
    }
    if (_composerController.text.trim().isEmpty) {
      Accessibility.announce(
        context,
        AppStrings.of(context).text('اكتب رسالة قبل الإرسال.'),
      );
      return;
    }
    setState(() => _isSending = true);
    try {
      await ref
          .read(roomChatControllerProvider.notifier)
          .send(
            roomId: room.id,
            senderId: user.id,
            senderDisplayName: user.displayName,
            body: _composerController.text,
          );
      _composerController.clear();
      await ref.read(audioFeedbackProvider).play(AppSound.messageSent);
      if (mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).text('تم إرسال الرسالة بنجاح.'),
        );
      }
    } on StateError catch (error) {
      if (mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).errorText(error.message),
        );
      }
    } on FirebaseException catch (_) {
      // **القواعد ترفض الكتابة قبل الشاشة، فلا بدّ من سماعها.**
      //
      // كان الالتقاط على `StateError` وحده. و`permission-denied` من Firestore
      // ليست `StateError`، فتخرج استثناءً غير معالج: لا إعلان صوتي للكفيف،
      // ولا سبب مفهوم لأحد. والكتم قد يقع **بين** بناء الشاشة وضغط الإرسال
      // (المالك يغلق الدردشة في هذه اللحظة)، فلا يكفي فحص الحالة قبل الإرسال.
      if (mounted) {
        await ref.read(audioFeedbackProvider).play(AppSound.moderationChanged);
        if (!mounted) {
          return;
        }
        Accessibility.announce(
          context,
          AppStrings.of(
            context,
          ).text('تعذر إرسال الرسالة، قد تكون الكتابة مقيدة في هذه الغرفة.'),
        );
      }
    } catch (_) {
      // شبكة أو مهلة — الرسالة لم تُحفظ، ولا يجوز أن يظن المرء أنها أُرسلت.
      if (mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(
            context,
          ).text('تعذر إرسال الرسالة. تحقق من الاتصال ثم حاول مرة أخرى.'),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSending = false);
      }
    }
  }
}

class _InvitationsTab extends ConsumerWidget {
  const _InvitationsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    if (user == null) {
      return Center(
        child: Text(
          AppStrings.of(context).text('يجب تسجيل الدخول لفتح الدعوات.'),
        ),
      );
    }
    final invitations = ref.watch(receivedRoomInvitationsProvider(user.id));
    return invitations.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(
        child: Text(
          AppStrings.of(context).text('تعذر تحميل الدعوات. حاول مرة أخرى.'),
        ),
      ),
      data: (items) => items.isEmpty
          ? GpEmptyState(
              icon: Icons.mail_outline,
              title: AppStrings.of(context).text('لا توجد دعوات مستلمة حالياً.'),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, index) {
                final invitation = items[index];
                final status = invitation.effectiveStatus;
                final isPending = status == InvitationStatus.pending;
                final label = AppStrings.of(context)
                    .text('دعوة من {name} إلى غرفة {room}. الحالة: {status}.', {
                      'name': invitation.senderDisplayName,
                      'room': invitation.roomName,
                      'status': _invitationStatusLabel(context, status),
                    });
                return Semantics(
                  container: true,
                  button: isPending,
                  label: isPending
                      ? '$label ${AppStrings.of(context).text("اضغط للقبول.")}'
                      : label,
                  child: Card(
                    child: ListTile(
                      leading: Icon(
                        isPending ? Icons.mail_outline : Icons.history_outlined,
                      ),
                      title: Text(
                        AppStrings.of(context)
                            .text('غرفة {room}', {'room': invitation.roomName}),
                      ),
                      subtitle: Text(
                        AppStrings.of(context).text('من {name} · {status}', {
                          'name': invitation.senderDisplayName,
                          'status': _invitationStatusLabel(context, status),
                        }),
                      ),
                      trailing: isPending
                          ? IconButton(
                              tooltip: AppStrings.of(context)
                                  .text('رفض دعوة الغرفة'),

                              onPressed: () =>
                                  _reject(context, ref, invitation, user.id),
                              icon: const Icon(Icons.close_outlined),
                            )
                          : null,
                      onTap: isPending
                          ? () => _accept(context, ref, invitation, user)
                          : status == InvitationStatus.expired
                          ? () =>
                                _markExpired(context, ref, invitation, user.id)
                          : null,
                    ),
                  ),
                );
              },
            ),
    );
  }

  Future<void> _accept(
    BuildContext context,
    WidgetRef ref,
    RoomInvitation invitation,
    AppUser user,
  ) async {
    if (invitation.hasExpired) {
      await _markExpired(context, ref, invitation, user.id);
      return;
    }
    Accessibility.announce(
      context,
      AppStrings.of(context).text('جارٍ الانضمام إلى الغرفة... انتظر لحظة.'),
    );
    try {
      final response = await ref
          .read(roomInvitationRepositoryProvider)
          .acceptInvitation(invitationId: invitation.id, recipientId: user.id);
      if (!context.mounted) return;
      if (response == InvitationStatus.expired) {
        Accessibility.announce(
          context,
          AppStrings.of(context).text('تم انتهاء صلاحية الدعوة.'),
        );
        return;
      }
      ref.invalidate(roomDetailsProvider(invitation.roomId));

      bool isPrivateOrKnock = false;
      try {
        final room = await ref
            .read(roomsRepositoryProvider)
            .getRoom(invitation.roomId)
            .timeout(const Duration(seconds: 3));
        if (room != null) {
          isPrivateOrKnock =
              room.privacy == RoomPrivacy.private || room.requiresKnock;
        }
      } catch (_) {}

      try {
        await ref
            .read(roomsRepositoryProvider)
            .watchRoom(invitation.roomId)
            .firstWhere((r) => r != null && r.isMember(user.id))
            .timeout(const Duration(seconds: 4));
      } catch (_) {}

      if (!context.mounted) return;
      unawaited(
        ref
            .read(audioFeedbackProvider)
            .playRoomEntrySequence(isPrivateOrKnock: isPrivateOrKnock),
      );
      if (!context.mounted) return;
      Accessibility.announce(
        context,
        isPrivateOrKnock
            ? AppStrings.of(context).text('تم فتح الباب ودخول الغرفة.')
            : AppStrings.of(context).text('تم قبول الدعوة والانضمام إلى الغرفة.'),
      );
      // **قبول الدعوة انتقالٌ من غرفة إلى غرفة، لا دخولٌ من العدم.**
      //
      // كان المسار يستدعي `acceptInvitation` ثم يدفع إلى شاشة الغرفة مباشرة.
      // فمن كان في غرفة ودعاه صديق صار عضواً في الاثنتين، وبقي صوتُه في قناة
      // الأولى، وبقي نبض حضوره عليها — فلا يظهر «خارج الغرفة» لأحد.
      await leaveActiveRoomBeforeJoining(
        ref: ref,
        targetRoomId: invitation.roomId,
      );
      if (!context.mounted) return;
      await context.push('${AppRoutes.rooms}/${invitation.roomId}');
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
    RoomInvitation invitation,
    String userId,
  ) async {
    final confirm = await showGamePlanetDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppStrings.of(context).text('هل تريد رفض دعوة الغرفة؟')),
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
    final status = await ref
        .read(roomInvitationRepositoryProvider)
        .rejectInvitation(invitationId: invitation.id, recipientId: userId);
    if (context.mounted) {
      Accessibility.announce(
        context,
        AppStrings.of(context).text(
          status == InvitationStatus.expired
              ? 'تم انتهاء صلاحية الدعوة.'
              : 'تم رفض الدعوة.',
        ),
      );
    }
  }

  Future<void> _markExpired(
    BuildContext context,
    WidgetRef ref,
    RoomInvitation invitation,
    String userId,
  ) async {
    await ref
        .read(roomInvitationRepositoryProvider)
        .rejectInvitation(invitationId: invitation.id, recipientId: userId);
    if (context.mounted) {
      Accessibility.announce(
        context,
        AppStrings.of(context).text('تم انتهاء صلاحية الدعوة.'),
      );
    }
  }

  String _invitationStatusLabel(
    BuildContext context,
    InvitationStatus status,
  ) => switch (status) {
    InvitationStatus.pending => AppStrings.of(context).text('في الانتظار'),
    InvitationStatus.accepted => AppStrings.of(context).text('تم القبول'),
    InvitationStatus.rejected => AppStrings.of(context).text('تم الرفض'),
    InvitationStatus.expired => AppStrings.of(context).text('انتهت الصلاحية'),
  };
}

class _PrivateMessagesTab extends ConsumerWidget {
  const _PrivateMessagesTab();

  static String _initial(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return '?';
    return trimmed.characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    if (user == null) {
      return Center(
        child: Text(
          AppStrings.of(context).text('يجب تسجيل الدخول لفتح الرسائل.'),
        ),
      );
    }
    final conversations = ref.watch(directConversationsProvider(user.id));
    return conversations.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(
        child: Semantics(
          liveRegion: true,
          child: Text(
            AppStrings.of(context)
                .text('تعذر تحميل الرسائل الخاصة. حاول مرة أخرى.'),
          ),
        ),
      ),
      data: (rawItems) {
        // Defensive deduplication by peer.id
        final deduped = <String, DirectConversation>{};
        for (final item in rawItems) {
          final existing = deduped[item.peer.id];
          if (existing == null) {
            deduped[item.peer.id] = item;
          } else {
            final latest =
                item.updatedAt.isAfter(existing.updatedAt) ? item : existing;
            deduped[item.peer.id] = latest.copyWith(
              unreadCount: existing.unreadCount + item.unreadCount,
            );
          }
        }
        final items = deduped.values.toList()
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

        if (items.isEmpty) {
          return GpEmptyState(
            icon: Icons.chat_bubble_outline,
            title: AppStrings.of(context).text('لا توجد رسائل خاصة حتى الآن.'),
          );
        }

        final theme = Theme.of(context);
        final gp = context.gp;
        final strings = AppStrings.of(context);

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (_, index) {
            final conversation = items[index];
            final unread = conversation.unreadCount;
            final isOnline = conversation.peer.presence == Presence.online;
            // أحدث رسالتين مع جهة كل واحدة. المحادثات القديمة (قبل حفظ
            // `recentMessages`) تسقط بأمان إلى سطر واحد من `lastMessage`.
            final previews = conversation.previewLines
                .take(kConversationPreviewLimit)
                .toList(growable: false);
            final previewTexts = <String>[
              for (final preview in previews)
                strings.text(preview.body),
            ];
            // كل سطر يُعلَن بجهته: «منك» أو «من {الاسم}». الجهة تُشتق لحظة
            // العرض من senderId ولا تُخزَّن، لأن المخزَّن يكون صحيحاً لطرف
            // واحد وخاطئاً للآخر.
            final spokenLines = <String>[
              for (var i = 0; i < previews.length; i++)
                strings.text(
                  previews[i].isMine(user.id)
                      ? 'منك: {message}'
                      : 'من {name}: {message}',
                  {
                    'message': previewTexts[i],
                    'name': conversation.peer.displayName,
                  },
                ),
            ];
            final semanticText = unread > 0
                ? strings.text(
                    '{name}: {count} رسالة غير مقروءة. {first} {second}',
                    {
                      'name': conversation.peer.displayName,
                      'count': unread,
                      'first': spokenLines.isNotEmpty ? spokenLines[0] : '',
                      'second': spokenLines.length > 1 ? spokenLines[1] : '',
                    },
                  ).trim()
                : strings
                    .text('{name}: {message}', {
                      'name': conversation.peer.displayName,
                      'message': spokenLines.join(' '),
                    })
                    .trim();

            return Semantics(
              button: true,
              label: semanticText,
              child: GpCard(
                padding: EdgeInsets.zero,
                highlighted: unread > 0,
                child: InkWell(
                  borderRadius: GpRadius.rLg,
                  onTap: () => context.push(
                    AppRoutes.directChat(conversation.peer.id),
                  ),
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
                                width: 46,
                                height: 46,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                    colors: isOnline
                                        ? context.gp.accentGradient
                                        : [
                                            theme.colorScheme
                                                .surfaceContainerHighest,
                                            theme.colorScheme
                                                .surfaceContainerHigh,
                                          ],
                                  ),
                                ),
                                child: Text(
                                  _initial(conversation.peer.displayName),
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
                                  width: 13,
                                  height: 13,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isOnline
                                        ? gp.online
                                        : (conversation.peer.presence ==
                                                Presence.away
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                conversation.peer.displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: unread > 0
                                      ? FontWeight.bold
                                      : FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 3),
                              // أول سطر (الأحدث) أبرز قليلاً من الثاني.
                              Text(
                                previewTexts.isNotEmpty ? previewTexts[0] : '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: unread > 0
                                      ? theme.colorScheme.onSurface
                                      : gp.mutedText,
                                  fontWeight: unread > 0
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                              if (previewTexts.length > 1) ...[
                                const SizedBox(height: 1),
                                Text(
                                  previewTexts[1],
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: gp.mutedText,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (unread > 0) ...[
                          const SizedBox(width: GpSpace.xs),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '$unread',
                              style: TextStyle(
                                color: theme.colorScheme.onPrimary,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(width: GpSpace.xs),
                        Icon(
                          Directionality.of(context) == TextDirection.rtl
                              ? Icons.chevron_left_rounded
                              : Icons.chevron_right_rounded,
                          color: gp.mutedText,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
