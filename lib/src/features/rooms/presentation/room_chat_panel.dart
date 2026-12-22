import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/audio/audio_feedback_service.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../shared/models/app_user.dart';
import '../application/room_chat_controller.dart';
import '../data/firestore_rooms_repository.dart';

class RoomChatPanel extends ConsumerStatefulWidget {
  const RoomChatPanel({
    super.key,
    required this.roomId,
    required this.user,
    required this.onClose,
  });

  final String roomId;
  final AppUser user;
  final VoidCallback onClose;

  @override
  ConsumerState<RoomChatPanel> createState() => _RoomChatPanelState();
}

class _RoomChatPanelState extends ConsumerState<RoomChatPanel> {
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final room = ref.read(roomDetailsProvider(widget.roomId)).asData?.value;
    final membership = room?.members
        .where((member) => member.userId == widget.user.id)
        .firstOrNull;
    final isOwner = room?.isOwner(widget.user.id) ?? false;
    if (((membership?.isTextBlocked ?? false) || (room?.blockAllText ?? false)) && !isOwner) {
      await ref.read(audioFeedbackProvider).play(AppSound.moderationChanged);
      if (!mounted) {
        return;
      }
      Accessibility.announce(
        context,
        AppStrings.of(context).text(
          'لا يمكنك إرسال رسالة لأن مالك الغرفة عطّل الدردشة الكتابية عنك.',
        ),
      );
      return;
    }
    final body = _messageController.text;
    if (body.trim().isEmpty) {
      Accessibility.announce(
        context,
        AppStrings.of(context).text('اكتب رسالة قبل الإرسال.'),
      );
      return;
    }
    try {
      await ref
          .read(roomChatControllerProvider.notifier)
          .send(
            roomId: widget.roomId,
            senderId: widget.user.id,
            senderDisplayName: widget.user.displayName,
            body: body,
          );
    } on StateError catch (error) {
      if (mounted) {
        await ref.read(audioFeedbackProvider).play(AppSound.moderationChanged);
        if (!mounted) {
          return;
        }
        Accessibility.announce(
          context,
          AppStrings.of(context).errorText(error.message),
        );
      }
      return;
    } on FirebaseException catch (_) {
      // **`permission-denied` ليست `StateError`.** الفحص أعلاه يقرأ الحالة
      // المحلية، والقواعد تقرأ الحالة على الخادم؛ فقد يقع الكتم بين البناء
      // والإرسال. وكانت النتيجة استثناءً غير معالج: لا نغمة، ولا إعلان،
      // والنصّ يبقى في الحقل فيظنّ المرء أنه أُرسل.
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
      return;
    } catch (_) {
      // شبكة أو مهلة — لا نصمت: الصمت هنا يُقرأ «أُرسلت».
      if (mounted) {
        Accessibility.announce(
          context,
          AppStrings.of(
            context,
          ).text('تعذر إرسال الرسالة. تحقق من الاتصال ثم حاول مرة أخرى.'),
        );
      }
      return;
    }
    if (!mounted) {
      return;
    }
    _messageController.clear();
    await ref.read(audioFeedbackProvider).play(AppSound.messageSent);
    if (mounted) {
      Accessibility.announce(
        context,
        AppStrings.of(context).text('تم إرسال الرسالة بنجاح.'),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final messages = ref.watch(roomMessagesProvider(widget.roomId));
    final room = ref.watch(roomDetailsProvider(widget.roomId)).asData?.value;
    final membership = room?.members
        .where((member) => member.userId == widget.user.id)
        .firstOrNull;
    final isOwner = room?.isOwner(widget.user.id) ?? false;
    final isTextBlocked =
        ((membership?.isTextBlocked ?? false) || (room?.blockAllText ?? false)) &&
            !isOwner;
    final messageList = messages.asData?.value ?? const [];
    return ListView(
      key: const ValueKey('room-messages'),
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Expanded(
              child: Semantics(
                header: true,
                child: Text(
                  AppStrings.of(context).text('الرسائل'),
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: widget.onClose,
              icon: const Icon(Icons.close_outlined),
              label: Text(AppStrings.of(context).text('إغلاق')),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (messages.isLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (messages.hasError)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Text(AppStrings.of(context).text('تعذر تحميل الرسائل.')),
          )
        else if (messageList.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Text(AppStrings.of(context).text('لا توجد رسائل.')),
          )
        else
          for (final message in messageList)
            Semantics(
              label: AppStrings.of(context).text('رسالة من {name}: {message}', {
                'name': message.senderDisplayName,
                'message': message.body,
              }),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text('${message.senderDisplayName}: ${message.body}'),
              ),
            ),
        const Divider(height: 32),
        if (isTextBlocked)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              AppStrings.of(context).text(
                'لا يمكنك إرسال رسالة لأن مالك الغرفة عطّل الدردشة الكتابية عنك.',
              ),
            ),
          ),
        TextField(
          controller: _messageController,
          enabled: !isTextBlocked,
          maxLength: 300,
          textInputAction: TextInputAction.send,
          onSubmitted: (_) => _send(),
          decoration: InputDecoration(
            labelText: AppStrings.of(context).text('اكتب رسالة'),
          ),
        ),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          onPressed: _send,
          icon: const Icon(Icons.send_outlined),
          label: Text(AppStrings.of(context).text('إرسال')),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: widget.onClose,
          child: Text(AppStrings.of(context).text('العودة إلى الغرفة')),
        ),
      ],
    );
  }
}
