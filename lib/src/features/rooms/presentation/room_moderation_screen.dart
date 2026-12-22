import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/audio/audio_feedback_service.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../shared/models/room.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';
import '../../auth/application/session_controller.dart';
import '../application/rooms_controller.dart';
import '../data/firestore_rooms_repository.dart';

enum RoomModerationMode { voice, text }

class RoomModerationScreen extends ConsumerWidget {
  const RoomModerationScreen({
    super.key,
    required this.roomId,
    required this.mode,
  });

  final String roomId;
  final RoomModerationMode mode;

  String _title(BuildContext context) => mode == RoomModerationMode.voice
      ? AppStrings.of(context).text('إعدادات الدردشة الصوتية')
      : AppStrings.of(context).text('إعدادات الدردشة الكتابية');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authControllerProvider).user;
    final roomState = ref.watch(roomDetailsProvider(roomId));
    final room = roomState.asData?.value;
    if (roomState.isLoading) {
      return GamePlanetScaffold(
        title: _title(context),
        showBackButton: true,
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (room == null || user == null || !room.isOwner(user.id)) {
      return GamePlanetScaffold(
        title: _title(context),
        showBackButton: true,
        body: Center(
          child: Text(
            AppStrings.of(context)
                .text('هذه الإعدادات متاحة لمالك الغرفة فقط.'),
          ),
        ),
      );
    }

    // ── البوتات ليست أهدافاً للكتم ولا للحجب ────────────────────────────
    //
    // كانت القائمة تستثني المالك وحده، فتظهر للبوتات أزرار «كتم الصوت» و
    // «منع الكتابة» — وهي أزرار لا تفعل شيئاً ذا معنى: البوت يتكلم عبر خادم
    // اللعبة لا عبر القناة، ولا يكتب في الدردشة. والمالك يضغطها فيرى تبديلاً
    // يوهمه بأنه قيّد أحداً، والواقع أنه كتم محرّكاً لا ميكروفون.
    final targets = room.members
        .where((member) => member.userId != user.id && !member.isBot)
        .toList();
    final allEnabled = mode == RoomModerationMode.voice
        ? (room.muteAllMembers ||
            (targets.isNotEmpty &&
                targets.every((member) => member.isVoiceMutedByOwner)))
        : (room.blockAllText ||
            (targets.isNotEmpty &&
                targets.every((member) => member.isTextBlocked)));
    final controller = ref.read(roomsControllerProvider.notifier);
    final s = AppStrings.of(context);

    return GamePlanetScaffold(
      title: _title(context),
      showBackButton: true,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FilledButton.icon(
            // ── الزر لا يُعطَّل والسياسة العامة مفعّلة ──────────────────
            //
            // كان الشرط `targets.isEmpty ? null : ...`. والنتيجة عطل لا مهرب
            // منه: المالك يكتم الجميع، فيغادر الأعضاء (أو يطردهم)، فتصير
            // القائمة فارغة ويُعطَّل الزر — **وهو الزر الوحيد الذي يرفع الكتم
            // العام**. فتبقى الغرفة مكتومة بالكامل حتى يدخل عضو جديد، وأي
            // داخل جديد يُكتم تلقائياً لأنه انضم إلى غرفة `muteAllMembers`.
            //
            // والقاعدة الصحيحة: يُعطَّل الزرّ إن لم يكن هناك من يُطبَّق عليه
            // الفعل **ولا سياسة عامة قائمة**. أما سياسة قائمة فهي فعلٌ يقع
            // على الغرفة نفسها (`muteAllMembers`)، وتغييرها لا يحتاج أعضاء.
            onPressed: targets.isEmpty && !allEnabled
                ? null
                : () async {
                    try {
                      if (mode == RoomModerationMode.voice) {
                        await controller.setAllMembersVoiceMuted(
                          roomId: room.id,
                          memberIds: [
                            for (final member in targets) member.userId,
                          ],
                          muted: !allEnabled,
                        );
                      } else {
                        await controller.setAllMembersTextBlocked(
                          roomId: room.id,
                          memberIds: [
                            for (final member in targets) member.userId,
                          ],
                          blocked: !allEnabled,
                        );
                      }
                      await ref
                          .read(audioFeedbackProvider)
                          .play(AppSound.moderationChanged);
                      if (context.mounted) {
                        Accessibility.announce(
                          context,
                          mode == RoomModerationMode.voice
                              ? (allEnabled
                                    ? s.text('تم إلغاء كتم جميع الأعضاء.')
                                    : s.text(
                                        'تم كتم جميع الأعضاء. المالك وحده يستطيع التحدث.',
                                      ))
                              : (allEnabled
                                    ? s.text(
                                        'تم السماح لجميع الأعضاء بالكتابة.',
                                      )
                                    : s.text(
                                        'تم تعطيل الدردشة الكتابية لجميع الأعضاء. المالك وحده يستطيع الكتابة.',
                                      )),
                        );
                      }
                    } on FirebaseException catch (error) {
                      if (context.mounted) {
                        Accessibility.announce(
                          context,
                          s.errorText(
                            error.message ??
                                'تعذر إكمال العملية. حاول مرة أخرى.',
                          ),
                        );
                      }
                    } on StateError catch (error) {
                      if (context.mounted) {
                        Accessibility.announce(
                          context,
                          s.errorText(error.message),
                        );
                      }
                    }
                  },
            icon: Icon(
              allEnabled ? Icons.volume_up_outlined : Icons.volume_off_outlined,
            ),
            label: Text(
              mode == RoomModerationMode.voice
                  ? (allEnabled ? s.text('إلغاء كتم الكل') : s.text('كتم الكل'))
                  : (allEnabled
                        ? s.text('السماح للكل بالكتابة')
                        : s.text('منع الكل من الكتابة')),
            ),
          ),
          const SizedBox(height: 20),
          if (targets.isEmpty)
            Text(s.text('لا يوجد أعضاء آخرون لإدارتهم.'))
          else
            for (final member in targets)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: OutlinedButton(
                  onPressed: () async {
                    try {
                      final enabling = !_isEnabled(room, member);
                      await _update(
                        controller: controller,
                        roomId: room.id,
                        member: member,
                        enabled: enabling,
                      );
                      await ref
                          .read(audioFeedbackProvider)
                          .play(AppSound.moderationChanged);
                      if (context.mounted) {
                        final message = mode == RoomModerationMode.voice
                            ? (enabling
                                  ? s.text('تم كتم {name}.', {
                                      'name': member.displayName,
                                    })
                                  : s.text('تم إلغاء كتم {name}.', {
                                      'name': member.displayName,
                                    }))
                            : (enabling
                                  ? s.text('تم منع {name} من الكتابة.', {
                                      'name': member.displayName,
                                    })
                                  : s.text('تم السماح لـ {name} بالكتابة.', {
                                      'name': member.displayName,
                                    }));
                        Accessibility.announce(context, message);
                      }
                    } on FirebaseException catch (error) {
                      if (context.mounted) {
                        Accessibility.announce(
                          context,
                          s.errorText(
                            error.message ??
                                'تعذر إكمال العملية. حاول مرة أخرى.',
                          ),
                        );
                      }
                    } on StateError catch (error) {
                      if (context.mounted) {
                        Accessibility.announce(
                          context,
                          s.errorText(error.message),
                        );
                      }
                    }
                  },
                  child: Text(_actionLabel(context, room, member)),
                ),
              ),
        ],
      ),
    );
  }

  bool _isEnabled(Room room, RoomMember member) => mode == RoomModerationMode.voice
      ? (room.muteAllMembers || member.isVoiceMutedByOwner)
      : (room.blockAllText || member.isTextBlocked);

  String _actionLabel(BuildContext context, Room room, RoomMember member) {
    final isEnabled = _isEnabled(room, member);
    final s = AppStrings.of(context);
    if (mode == RoomModerationMode.voice) {
      return isEnabled
          ? s.text('إلغاء كتم {name}', {'name': member.displayName})
          : s.text('كتم {name}', {'name': member.displayName});
    }
    return isEnabled
        ? s.text('السماح لـ {name} بالكتابة', {'name': member.displayName})
        : s.text('منع {name} من الكتابة', {'name': member.displayName});
  }

  Future<void> _update({
    required RoomsController controller,
    required String roomId,
    required RoomMember member,
    required bool enabled,
  }) {
    return mode == RoomModerationMode.voice
        ? controller.setMemberVoiceMuted(
            roomId: roomId,
            memberId: member.userId,
            muted: enabled,
          )
        : controller.setMemberTextBlocked(
            roomId: roomId,
            memberId: member.userId,
            blocked: enabled,
          );
  }
}
