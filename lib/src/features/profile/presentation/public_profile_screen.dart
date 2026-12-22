import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/audio/audio_feedback_service.dart';
import '../../../core/calls/private_call_controller.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../core/support/report_evidence_logic.dart';
import '../../../shared/models/app_user.dart';
import '../../../shared/models/friendship.dart';
import '../../../shared/models/support_ticket.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';
import '../../auth/application/session_controller.dart';
import '../../auth/data/user_profile_repository.dart';
import '../../social/data/social_repository.dart';
import '../../support/presentation/create_ticket_screen.dart';
import '../../support/presentation/report_evidence_screen.dart';
import 'block_duration_dialog.dart';
import '../../../core/accessibility/modal_accessibility.dart';

class PublicProfileScreen extends ConsumerWidget {
  const PublicProfileScreen({super.key, required this.userId, this.returnTo});

  final String userId;
  final String? returnTo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentUser = ref.watch(authControllerProvider).user;
    final profile = ref.watch(userProfileByIdProvider(userId));
    if (currentUser == null) {
      return GamePlanetScaffold(
        title: AppStrings.of(context).text('الملف الشخصي'),
        showBackButton: true,
        body: Center(
          child: Text(
            AppStrings.of(context).text('يجب تسجيل الدخول لعرض الملف الشخصي.'),
          ),
        ),
      );
    }
    if (currentUser.id == userId) {
      return GamePlanetScaffold(
        title: AppStrings.of(context).text('ملفك الشخصي'),
        showBackButton: true,
        body: Center(
          child: ElevatedButton(
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.go(AppRoutes.profile);
              }
            },
            child: Text(AppStrings.of(context).text('فتح ملفي الشخصي')),
          ),
        ),
      );
    }
    final friendship = ref.watch(
      friendshipProvider((userId: currentUser.id, otherUserId: userId)),
    );
    final blockRelation = ref.watch(
      blockRelationProvider((userId: currentUser.id, otherUserId: userId)),
    );
    if (friendship.isLoading || blockRelation.isLoading) {
      return GamePlanetScaffold(
        title: AppStrings.of(context).text('الملف الشخصي'),
        showBackButton: true,
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final relation = friendship.asData?.value;
    final blockState = blockRelation.asData?.value;
    final isBlockedByOther =
        relation?.status == FriendshipStatus.blockedByOther ||
        (blockState?.blockedByOther ?? false);
    final isBlockedByMe =
        relation?.status == FriendshipStatus.blocked ||
        (blockState?.blockedByMe ?? false);
    // **الإخفاء لمن حُظر وحده.** حين يكون الحاظر هو المستخدم الحالي تكون الحالة
    // `blocked` لا `blockedByOther`، وإخفاء الصفحة عنده كان يجعل زر «فك الحظر»
    // في `_ProfileActions` شيفرةً ميتة: الصفحة تُغلق قبل أن تُبنى الأزرار، فلا
    // يبقى سبيل لفكّ الحظر من التطبيق أبداً. والحجب هنا للطرف المحظور وحده،
    // وهو من لا يجوز أن يرى الملف.
    if (isBlockedByOther) {
      return GamePlanetScaffold(
        title: AppStrings.of(context).text('الملف الشخصي'),
        showBackButton: true,
        body: Center(
          child: Semantics(
            liveRegion: true,
            child: Text(
              AppStrings.of(context).text('هذا الملف لم يعد متاحاً.'),
            ),
          ),
        ),
      );
    }
    return profile.when(
      loading: () => GamePlanetScaffold(
        title: AppStrings.of(context).text('الملف الشخصي'),
        showBackButton: true,
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (_, _) => GamePlanetScaffold(
        title: AppStrings.of(context).text('الملف الشخصي'),
        showBackButton: true,
        body: Center(
          child: Text(AppStrings.of(context).text('تعذر تحميل الملف الشخصي.')),
        ),
      ),
      data: (user) {
        if (user == null) {
          return GamePlanetScaffold(
            title: AppStrings.of(context).text('الملف الشخصي'),
            showBackButton: true,
            body: Center(
              child: Text(
                AppStrings.of(context).text('هذا الملف لم يعد متاحاً.'),
              ),
            ),
          );
        }
        return GamePlanetScaffold(
          title: AppStrings.of(context)
              .text('ملف {name}', {'name': user.displayName}),
          showBackButton: true,
          onBack: () {
            if (context.canPop()) {
              context.pop();
            } else if (returnTo != null && returnTo!.isNotEmpty) {
              context.go(returnTo!);
            } else {
              context.go(AppRoutes.home);
            }
          },
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Semantics(
                header: true,
                child: Text(
                  user.displayName,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 8),
              Text('@${user.handle}'),
              const SizedBox(height: 18),
              _ProfileFact(
                label: AppStrings.of(context).text('الحالة'),
                value: _presenceLabel(context, user.presence),
              ),
              _ProfileFact(
                label: AppStrings.of(context).text('الجنس'),
                value: _genderLabel(context, user.gender),
              ),
              // `تاريخ الميلاد` أُزيل من العرض العام: لا يظهر لأي شخص في المنصة.
              _ProfileFact(
                label: AppStrings.of(context).text('الدولة'),
                value: user.country,
              ),
              _ProfileFact(
                label: AppStrings.of(context)
                    .text('تاريخ الانضمام إلى GamePlanet'),
                value: user.joinedAt == null
                    ? AppStrings.of(context).text('غير متاح')
                    : '${user.joinedAt!.year}/${user.joinedAt!.month}/${user.joinedAt!.day}',
              ),
              _ProfileFact(
                label: AppStrings.of(context).text('النبذة'),
                value: user.bio.isEmpty
                    ? AppStrings.of(context).text('لا توجد نبذة شخصية.')
                    : user.bio,
              ),
              const SizedBox(height: 20),
              _ProfileActions(
                currentUser: currentUser,
                profileUser: user,
                relation: relation,
                isBlockedByMe: isBlockedByMe,
                isBlockedByOther: isBlockedByOther,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProfileActions extends ConsumerWidget {
  const _ProfileActions({
    required this.currentUser,
    required this.profileUser,
    required this.relation,
    required this.isBlockedByMe,
    required this.isBlockedByOther,
  });

  final AppUser currentUser;
  final AppUser profileUser;
  final Friendship? relation;
  final bool isBlockedByMe;
  final bool isBlockedByOther;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAccepted = relation?.status == FriendshipStatus.accepted;
    final isBlocked = isBlockedByMe || relation?.status == FriendshipStatus.blocked;
    final blockedOther =
        isBlockedByOther || relation?.status == FriendshipStatus.blockedByOther;
    final isAnyBlocked = isBlocked || blockedOther;
    final canMessage =
        !isAnyBlocked &&
        (isAccepted || profileUser.messagePrivacy == PlayerPrivacy.everyone);
    final canCall = profileUser.allowsCallFrom(
      isFriend: isAccepted,
      isBlocked: isAnyBlocked,
    );
    if (blockedOther) {
      return Text(
        AppStrings.of(context)
            .text('لا يمكنك التفاعل مع هذا المستخدم لأنه قام بحظرك.'),
      );
    }
    final callButton = canCall
        ? ElevatedButton.icon(
            onPressed: () => unawaited(
              ref
                  .read(privateCallControllerProvider.notifier)
                  .startOutgoingCall(
                    targetUser: profileUser,
                    isFriend: isAccepted,
                    isBlocked: isAnyBlocked,
                  ),
            ),
            icon: const Icon(Icons.call_outlined),
            label: Text(AppStrings.of(context).text('طلب مكالمة صوتية')),
          )
        : null;
    final messageButton = !isAnyBlocked
        ? ElevatedButton.icon(
            onPressed: canMessage
                ? () => context.push(AppRoutes.directChat(profileUser.id))
                : () => Accessibility.announce(
                    context,
                    profileUser.messagePrivacy == PlayerPrivacy.friendsOnly
                        ? AppStrings.of(context).text(
                            'لا يمكن مراسلة هذا المستخدم لأن رسائله الخاصة متاحة للأصدقاء فقط.',
                          )
                        : AppStrings.of(
                            context,
                          ).text('تتطلب الرسائل الخاصة قبول طلب الصداقة أولاً.'),
                  ),
            icon: const Icon(Icons.chat_outlined),
            label: Text(AppStrings.of(context).text('إرسال رسالة خاصة')),
          )
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (callButton != null && messageButton != null) ...[
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth >= 380) {
                return Row(
                  children: [
                    Expanded(child: callButton),
                    const SizedBox(width: 10),
                    Expanded(child: messageButton),
                  ],
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  callButton,
                  const SizedBox(height: 10),
                  messageButton,
                ],
              );
            },
          ),
          const SizedBox(height: 10),
        ] else if (messageButton != null) ...[
          messageButton,
          const SizedBox(height: 10),
        ],
        if (relation?.status == FriendshipStatus.sent)
          OutlinedButton.icon(
            onPressed: () => _cancelFriendRequest(context, ref),
            icon: const Icon(Icons.person_remove_outlined),
            label: Text(AppStrings.of(context).text('إلغاء الطلب')),
          )
        else if (relation?.status == FriendshipStatus.received)
          ElevatedButton.icon(
            onPressed: () => context.push(AppRoutes.friends),
            icon: const Icon(Icons.group_outlined),
            label: Text(AppStrings.of(context).text('لديك طلب صداقة منه')),
          )
        else if (isAccepted)
          OutlinedButton.icon(
            onPressed: () => _removeFriend(context, ref),
            icon: const Icon(Icons.person_remove_outlined),
            label: Text(AppStrings.of(context).text('إزالة صديق')),
          )
        else if (!isBlocked)
          ElevatedButton.icon(
            onPressed: () => _sendFriendRequest(context, ref),
            icon: const Icon(Icons.person_add_alt_1_outlined),
            label: Text(AppStrings.of(context).text('إرسال طلب صداقة')),
          ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: isBlocked
              ? () => _unblock(context, ref)
              : () => _block(context, ref),
          icon: Icon(
            isBlocked ? Icons.lock_open_outlined : Icons.block_outlined,
          ),
          label: Text(
            isBlocked
                ? AppStrings.of(context).text('فك الحظر')
                : AppStrings.of(context).text('حظر المستخدم'),
          ),
        ),
        const SizedBox(height: 10),
        // ── الإبلاغ: أمام الحظر كما ينبغي ────────────────────────────────
        //
        // **وموقعها هنا مقصود.** كان الإبلاغ نوعاً من التذاكر في شاشة الدعم،
        // فيبلغ المستخدم من مكان ويصف الحادثة بكلمات. وهنا هو أمام من يريد
        // الإبلاغ عنه، ومعه محادثته، فيرفق **الدليل** بدل أن يصفه.
        //
        // **وتظل ظاهرة بعد الحظر عمداً:** من حظر أحداً ثم أراد الإبلاغ عما
        // دفعه إلى الحظر لا يستطيع رفع الحظر غالباً، وكتم زر الإبلاغ هنا
        // يقطع السبيل الوحيد. والبلاغ لا يُعلن للطرف الآخر، فالظهور آمن.
        OutlinedButton.icon(
          onPressed: () => _startReport(context, ref),
          icon: const Icon(Icons.flag_outlined),
          label: Text(AppStrings.of(context).text('الإبلاغ عن مستخدم')),
        ),
      ],
    );
  }

  /// يبدأ بلاغاً عن هذا المستخدم: يختار الدليل أولاً، ثم يُفتح نموذج التذكرة.
  ///
  /// **والترتيب مقصود: الدليل قبل النموذج.** لو فتحنا النموذج أولاً لكتب
  /// المُبلِّغ وصفه ثم نسيه، أو لفقد الحماس عند أول طلب كتابة ولأُغلق. وفتح
  /// المحادثة أولاً يجعل الدليل **الخطوة الأولى** — وهي أسهل من الكتابة
  /// لمن يستعمل قارئ الشاشة: يسمع الرسالة ويختارها بلا كتابة حرف.
  Future<void> _startReport(BuildContext context, WidgetRef ref) async {
    final strings = AppStrings.of(context);
    final currentUser = ref.read(authControllerProvider).user;
    if (currentUser == null) {
      Accessibility.announce(context, strings.text('يجب تسجيل الدخول للمتابعة.'));
      return;
    }

    final evidence = await showGamePlanetDialog<List<ReportEvidenceItem>>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog.fullscreen(child: ReportEvidenceScreen(peer: profileUser)),
    );
    // أُغلق بلا اختيار: لا نفعّل شيئاً ولا نعلن فشلاً — الإلغاء حق.
    if (evidence == null || evidence.isEmpty) return;
    if (!context.mounted) return;

    final hasReporter = evidence.any((e) => e.authoredByMe && !e.isContext);
    final hasReported = evidence.any((e) => !e.authoredByMe && !e.isContext);
    if (!hasReporter || !hasReported) {
      Accessibility.announce(
        context,
        strings.text('يرجى تحقيق شروط الإبلاغ: رسائل من الطرفين.'),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.text('يرجى تحقيق شروط الإبلاغ: رسائل من الطرفين.'),
          ),
        ),
      );
      return;
    }

    // الدليل يُلخَّص ليُدرج في وصف التذكرة، لأن قاعدة الأمان تفرض حقول التذكرة
    // صراحةً فلا يصلح حقل مرفق مستقل بلا تعديل فيها. والنصّ المرتّب يقرأه
    // المشرف في شاشة التذكرة نفسها.
    //
    // **وما يصل هنا موسَّع بالسياق أصلاً:** شاشة الاختيار تُعيد المختار مع
    // رسائل مجاورة موسومة `isContext`. ولا نوسّع هنا مرة ثانية — توسيع على
    // موسَّع يضيف سياقاً لسياق حتى تصير المحادثة كلها.
    final evidenceText = buildReportEvidenceText(evidence);
    // **المقاطع الصوتية المرفوعة هي المختارة وحدها:** مقطع السياق لم يختره
    // المُبلِّغ، ورفعه ينقل صوتاً لم يقصده إلى مخزن الأدلة. والسياق يُفهم نصّاً.
    final voiceClips = evidence
        .where((e) => e.isVoice && !e.isContext)
        .toList(growable: false);
    final hasVoice = voiceClips.isNotEmpty;

    await context.push(
      AppRoutes.createTicket,
      extra: CreateTicketPrefill(
        type: SupportTicketType.accountProblem,
        subject: strings.text('إبلاغ عن {name}', {
          'name': profileUser.displayName,
        }),
        description: evidenceText,
        attachedVoiceMessages: voiceClips,
        reportedUserId: profileUser.id,
        reportedUserName: profileUser.displayName,
        hasVoiceEvidence: hasVoice,
      ),
    );
  }

  Future<void> _cancelFriendRequest(BuildContext context, WidgetRef ref) async {
    final requestId = relation?.requestId;
    if (requestId == null) {
      return;
    }
    final confirm = await showGamePlanetDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(AppStrings.of(context).text('هل تريد إلغاء طلب الصداقة؟')),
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
          .cancelFriendRequest(
            requestId: requestId,
            requesterId: currentUser.id,
          );
      if (context.mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).text('تم إلغاء طلب الصداقة.'),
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

  Future<void> _removeFriend(BuildContext context, WidgetRef ref) async {
    final requestId = relation?.requestId;
    if (requestId == null) {
      return;
    }
    final confirm = await showGamePlanetDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          AppStrings.of(context).text(
            'هل تريد إزالة {name} من قائمة الأصدقاء؟',
            {'name': profileUser.displayName},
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
          .removeFriend(
            requestId: requestId,
            userId: currentUser.id,
            otherUserId: profileUser.id,
          );
      if (context.mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).text('تمت إزالة {name} من قائمة الأصدقاء.', {
            'name': profileUser.displayName,
          }),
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

  Future<void> _sendFriendRequest(BuildContext context, WidgetRef ref) async {
    unawaited(HapticFeedback.lightImpact());
    // الصوت والإعلان **بعد** `await` لا قبله: `friendRequestSent` صوت نجاح،
    // وإعلانه قبل الإرسال ثم فشله = «تم إرسال الطلب» ثم «تعذّر» لقارئ الشاشة.
    try {
      await ref
          .read(socialRepositoryProvider)
          .sendFriendRequest(requester: currentUser, recipient: profileUser);
      if (context.mounted) {
        unawaited(ref.read(audioFeedbackProvider).play(AppSound.friendRequestSent));
        Accessibility.announce(
          context,
          AppStrings.of(context).text('تم إرسال طلب الصداقة إلى {name}.', {
            'name': profileUser.displayName,
          }),
        );
      }
    } on StateError catch (error) {
      if (context.mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).errorText(error.message),
        );
      }
    } catch (_) {
      if (context.mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).text('تعذر إرسال طلب الصداقة. يرجى المحاولة لاحقاً.'),
        );
      }
    }
  }

  Future<void> _block(BuildContext context, WidgetRef ref) async {
    // النافذة تعيد **المدّة** لا «نعم»: من اختار ثم رجع يعود بـnull، ومن
    // أكّد يعود بالمدّة التي اختارها بعينها. والتمييز بين الحالتين هو ما
    // يجعل الإلغاء لا يحظر.
    final duration = await showBlockDurationDialog(
      context,
      blockedDisplayName: profileUser.displayName,
    );
    if (duration == null) return;
    try {
      await ref
          .read(socialRepositoryProvider)
          .blockUser(
            blocker: currentUser,
            blocked: profileUser,
            duration: duration,
          );
      if (context.mounted) {
        Accessibility.announce(
          context,
          blockSuccessMessage(
            AppStrings.of(context),
            name: profileUser.displayName,
            duration: duration,
          ),
        );
      }
    } on StateError catch (error) {
      if (context.mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).errorText(error.message),
        );
      }
    } catch (_) {
      if (context.mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(context).text('تعذر تنفيذ الحظر. حاول مرة أخرى.'),
        );
      }
    }
  }

  Future<void> _unblock(BuildContext context, WidgetRef ref) async {
    final requestId = relation?.requestId;
    if (requestId == null) {
      return;
    }
    final confirm = await showGamePlanetDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          AppStrings.of(context).text(
            'هل تريد فك الحظر عن {name}؟',
            {'name': profileUser.displayName},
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
    await ref
        .read(socialRepositoryProvider)
        .unblockUser(requestId: requestId, blockerId: currentUser.id);
    if (context.mounted) {
      Accessibility.announce(
        context,
        AppStrings.of(context)
            .text('تم فك الحظر عن {name}.', {'name': profileUser.displayName}),
      );
    }
  }
}

class _ProfileFact extends StatelessWidget {
  const _ProfileFact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Text('$label: $value'),
    ),
  );
}

String _presenceLabel(BuildContext context, Presence presence) =>
    switch (presence) {
      Presence.online => AppStrings.of(context).text('متصل الآن'),
      Presence.away => AppStrings.of(context).text('غير متاح حالياً'),
      Presence.offline => AppStrings.of(context).text('غير متصل'),
    };

String _genderLabel(BuildContext context, Gender gender) => switch (gender) {
  Gender.male => AppStrings.of(context).text('ذكر'),
  Gender.female => AppStrings.of(context).text('أنثى'),
  Gender.preferNotToSay => AppStrings.of(context).text('يفضل عدم الإجابة'),
};
