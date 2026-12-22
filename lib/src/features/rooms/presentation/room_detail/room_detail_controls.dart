part of '../room_detail_screen.dart';

class _RoomControls extends StatelessWidget {
  const _RoomControls({
    required this.room,
    required this.isMember,
    required this.waitingForDoorOpen,
    required this.voiceConnected,
    required this.microphoneOpen,
    required this.mutedByRoomOwner,
    required this.onMicrophoneTap,
    required this.onMicrophoneLongPress,
    required this.pendingRequestCount,
    required this.onJoinRequestsTap,
    this.isAcceptingInvitation = false,
    this.isInvitationsLoading = false,
    this.localAudioLevel = 0,
    this.gameChildren = const [],
    this.postStartFocusNode,
    this.pendingInvitation,
    this.onAcceptInvitation,
    this.onRejectInvitation,
  });

  final Room room;
  final bool isMember;
  final bool waitingForDoorOpen;
  final bool voiceConnected;
  final bool microphoneOpen;
  final bool mutedByRoomOwner;
  final VoidCallback onMicrophoneTap;
  final VoidCallback onMicrophoneLongPress;
  final int pendingRequestCount;
  final VoidCallback? onJoinRequestsTap;
  final bool isAcceptingInvitation;
  final bool isInvitationsLoading;

  /// شدّة صوت المستخدم الحالي (‎0.0–1.0‎) — تُغذّي حلقة الميكروفون الحيّة.
  final double localAudioLevel;

  final List<Widget> gameChildren;
  final FocusNode? postStartFocusNode;
  /// دعوة معلّقة لهذا المستخدم في هذه الغرفة (يظهر زر القبول عند وجودها).
  final RoomInvitation? pendingInvitation;
  final VoidCallback? onAcceptInvitation;
  final VoidCallback? onRejectInvitation;

  @override
  Widget build(BuildContext context) {
    if (!isMember) {
      if (isAcceptingInvitation) {
        return Center(
          child: Semantics(
            liveRegion: true,
            label: AppStrings.of(context).text('جارٍ الانضمام إلى الغرفة... انتظر لحظة.'),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  AppStrings.of(context).text('جارٍ الانضمام إلى الغرفة... انتظر لحظة.'),
                ),
              ],
            ),
          ),
        );
      }
      if (isInvitationsLoading) {
        return Center(
          child: Semantics(
            liveRegion: true,
            label: AppStrings.of(context).text('جارٍ التحقق من بيانات الغرفة...'),
            child: const CircularProgressIndicator(),
          ),
        );
      }
      final invitation = pendingInvitation;
      if (invitation != null) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppStrings.of(context).text(
                    'وصلتك دعوة للانضمام إلى هذه الغرفة.',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Semantics(
                  button: true,
                  label: AppStrings.of(context).text('قبول الدعوة'),
                  child: FilledButton(
                    autofocus: true,
                    onPressed: onAcceptInvitation,
                    child: Text(AppStrings.of(context).text('قبول الدعوة')),
                  ),
                ),
                const SizedBox(height: 8),
                Semantics(
                  button: true,
                  label: AppStrings.of(context).text('رفض الدعوة'),
                  child: TextButton(
                    onPressed: onRejectInvitation,
                    child: Text(AppStrings.of(context).text('رفض')),
                  ),
                ),
              ],
            ),
          ),
        );
      }
      return Center(
        child: Text(
          waitingForDoorOpen
              ? AppStrings.of(
                  context,
                ).text('تم دق الباب. يرجى انتظار المالك ريثما يفتح لك الباب.')
              : AppStrings.of(context).text('أنت لست عضواً في هذه الغرفة.'),
        ),
      );
    }
    final microphoneLabel = !voiceConnected
        ? AppStrings.of(context).text('انضمام إلى الدردشة الصوتية')
        : mutedByRoomOwner
        ? AppStrings.of(context).text('الميكروفون مكتم بواسطة مالك الغرفة')
        : microphoneOpen
        ? AppStrings.of(context).text('إغلاق الميكروفون')
        : AppStrings.of(context).text('فتح الميكروفون');
    final microphoneHint = !voiceConnected
        ? AppStrings.of(context).text('اضغط للانضمام إلى الدردشة الصوتية.')
        : mutedByRoomOwner
        ? AppStrings.of(context).text(
            'لا يمكن فتح الميكروفون حتى يلغي مالك الغرفة الكتم. اضغط مطولاً للخروج من الدردشة الصوتية.',
          )
        : AppStrings.of(context).text(
            'اضغط لتغيير حالة الميكروفون. اضغط مطولاً للخروج من الدردشة الصوتية.',
          );
    // لون الخلفية ولون النص معاً.
    //
    // في الوضع الداكن اللون الأساسي فاتح (ذهبي ‎#F6C65D‎)، فلو كتبنا نصاً
    // أبيض عليه لسقط التباين إلى ‎1.60:1‎ — أي زر ميكروفون لا يُقرأ. لذلك
    // نأخذ لون النص من `onX` المرافق لكل خلفية في نظام الألوان.
    final scheme = Theme.of(context).colorScheme;
    final gp = context.gp;
    final (microphoneColor, microphoneForeground) = !voiceConnected
        ? (scheme.primary, scheme.onPrimary)
        : mutedByRoomOwner
        ? (scheme.error, scheme.onError)
        : microphoneOpen
        ? (gp.online, gp.onSuccess)
        : (scheme.secondary, scheme.onSecondary);
    final microphoneIcon = !voiceConnected
        ? Icons.headset_mic_outlined
        : mutedByRoomOwner
        ? Icons.mic_off_outlined
        : microphoneOpen
        ? Icons.mic_rounded
        : Icons.mic_off_rounded;
    final statusLabel = !voiceConnected
        ? AppStrings.of(context).text('غير منضم للصوت')
        : mutedByRoomOwner
        ? AppStrings.of(context).text('تم الكتم بواسطة المالك')
        : microphoneOpen
        ? AppStrings.of(context).text('الميكروفون مفتوح الآن')
        : AppStrings.of(context).text('الميكروفون مغلق');
    return ListView(
      key: const ValueKey('room-controls'),
      padding: const EdgeInsets.all(20),
      children: [
        ...gameChildren,
        Semantics(
          button: true,
          label: microphoneLabel,
          hint: microphoneHint,
          onTap: onMicrophoneTap,
          onLongPress: onMicrophoneLongPress,
          child: ExcludeSemantics(
            child: AnimatedContainer(
              // المدة تمر عبر GpMotion فتصل إلى صفر عند تفعيل «تقليل الحركة».
              duration: GpMotion.duration(context, GpMotion.base),
              curve: GpMotion.curve(context),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: AlignmentDirectional.topStart,
                  end: AlignmentDirectional.bottomEnd,
                  colors: [
                    microphoneColor,
                    Color.lerp(microphoneColor, Colors.black, 0.18)!,
                  ],
                ),
                borderRadius: GpRadius.rXl,
                boxShadow: GpDepth.accent(context, microphoneColor, blur: 26, opacity: 0.36),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  focusNode: postStartFocusNode,
                  onTap: onMicrophoneTap,
                  onLongPress: onMicrophoneLongPress,
                  borderRadius: GpRadius.rXl,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: GpSpace.lg,
                      vertical: GpSpace.md,
                    ),
                    child: Row(
                      children: [
                        // حلقة تتنفّس مع صوت المستخدم نفسه: يرى أنه مسموع
                        // فعلاً لا أنه فتح ميكروفوناً فقط. هذا أهم سؤال
                        // يشغل بال من يتحدث في منصة صوتية، والحالة الثنائية
                        // «مفتوح/مغلق» لا تجيب عنه.
                        GpSpeakingRing(
                          level: localAudioLevel,
                          enabled:
                              voiceConnected &&
                              microphoneOpen &&
                              !mutedByRoomOwner,
                          color: microphoneForeground,
                          child: Container(
                            width: 58,
                            height: 58,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: microphoneForeground.withValues(
                                alpha: 0.18,
                              ),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: microphoneForeground.withValues(
                                  alpha: 0.28,
                                ),
                              ),
                            ),
                            child: Icon(
                              microphoneIcon,
                              color: microphoneForeground,
                              size: 30,
                            ),
                          ),
                        ),
                        const SizedBox(width: GpSpace.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                microphoneLabel,
                                style: TextStyle(
                                  color: microphoneForeground,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 18,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                statusLabel,
                                style: TextStyle(
                                  color: microphoneForeground.withValues(
                                    alpha: 0.86,
                                  ),
                                  fontSize: 14,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.touch_app_outlined,
                          color: microphoneForeground.withValues(alpha: 0.9),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        if (pendingRequestCount > 0)
          OutlinedButton.icon(
            // زرّ واحد لكن وظيفتان بحسب الدور: المالك يفتح الباب، وغيره
            // يرى أن على الباب داقّين ويسمّيهم دون أن يستطيع الفتح.
            // الدقّ يُعلن صوتياً للجميع في [ActiveRoomController]، فالزرّ
            // هنا للوصول السريع لا لحمل المعلومة وحدها.
            onPressed: onJoinRequestsTap,
            icon: const Icon(Icons.doorbell_outlined),
            label: Text(
              onJoinRequestsTap == null
                  ? AppStrings.of(context).text(
                      'هناك أحد يدق: {count}',
                      {'count': pendingRequestCount},
                    )
                  : AppStrings.of(context).text(
                      'هناك أحد يدق: {count}. اضغط لفتح الباب.',
                      {'count': pendingRequestCount},
                    ),
            ),
          ),
        if (pendingRequestCount > 0) const SizedBox(height: 12),
      ],
    );
  }
}

