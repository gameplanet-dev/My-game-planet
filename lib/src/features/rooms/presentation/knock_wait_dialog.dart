import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../shared/models/room_join_request.dart';
import '../../auth/application/session_controller.dart';
import '../application/knock_wait_controller.dart';
import '../data/firestore_rooms_repository.dart';
import '../../../core/accessibility/modal_accessibility.dart';

/// نتيجة انتظار دقّ الباب — لأن الانتظار ثلاث نهايات لا نهاية واحدة.
enum KnockWaitOutcome {
  /// فتح المالك الباب ودخل الطالب الغرفة فعلاً.
  entered,

  /// رفض المالك الطلب. انتهى الانتظار بجواب صريح.
  rejected,

  /// مضت الدقيقتان بلا ردّ. الطلب سقط بالتقادم لا بالرفض.
  expired,

  /// أغلق الطالب النافذة بنفسه قبل أي ردّ.
  cancelled,
}

/// نافذة انتظار دقّ الباب.
///
/// **ولماذا نافذة لا شاشة:** الطالب لم يُقبل بعد فهو ليس عضواً، ودخوله شاشة
/// الغرفة كان يعني أن يُدفع إلى واجهة لا حقّ له فيها ثم تُهمل نافذة الانضمام
/// من تحته. النافذة تُبقي شاشة الانضمام حيّة تحتها، فما إن يُفتح الباب حتى
/// يُغلق `pop` وتُكمل شاشة الانضمام مسارها الطبيعي إلى الغرفة.
///
/// **وهي `ConsumerStatefulWidget` لا `ConsumerWidget`:** المتابعة تحتاج
/// اشتراكاً يبقى ما بقيت النافذة، ومؤقّتاً يعيش ما دامت — وهذا ما تعجز عنه
/// الشاشات التي لا حالة لها.
///
/// **والمصدر واحد لا اثنان:** الاشتراك يقرأ `roomJoinRequestProvider`،
/// والمؤقّت يقرأ `knockWaitControllerProvider`. كلاهما مبنيّ على
/// `knockValidityDuration` نفسه، فلا يمكن أن ينفصلا فينتهي أحدهما قبل الآخر.
Future<KnockWaitOutcome> showKnockWaitDialog(
  BuildContext context, {
  required String roomId,
  required String roomName,
  required String ownerDisplayName,
}) async {
  final outcome = await showGamePlanetDialog<KnockWaitOutcome>(
    context: context,
    // لا يُغلق بالنقر خارجها: إغلاقها سهواً يعني أن يُفتح الباب ولا أحد يسمع.
    barrierDismissible: false,
    builder: (_) => KnockWaitDialog(
      roomId: roomId,
      roomName: roomName,
      ownerDisplayName: ownerDisplayName,
    ),
  );
  return outcome ?? KnockWaitOutcome.cancelled;
}

class KnockWaitDialog extends ConsumerStatefulWidget {
  const KnockWaitDialog({
    required this.roomId,
    required this.roomName,
    required this.ownerDisplayName,
    super.key,
  });

  final String roomId;
  final String roomName;
  final String ownerDisplayName;

  @override
  ConsumerState<KnockWaitDialog> createState() => _KnockWaitDialogState();
}

class _KnockWaitDialogState extends ConsumerState<KnockWaitDialog> {
  /// يمنع إغلاق النافذة مرتين: الاشتراك قد يسلّم الحالة نفسها مرّتين
  /// (إعادة اتصال، أو إعادة بناء)، والمؤقّت قد ينتهي في اللحظة نفسها.
  bool _finished = false;

  @override
  void initState() {
    super.initState();
    // المؤقّت من المصدر المشترك لا من عدّاد محلي: لو حُسب هنا لانفصل عن
    // الصلاحية الحقيقية للطلب في Firestore (`RoomJoinRequest.isExpired`).
    //
    // **والإعلان قبل الإغلاق:** `onExpired` يُنادى من `Timer` — أي خارج دورة
    // البناء — فنستطيع أن نُعلن ثم نُغلق بترتيب مضمون، بخلاف فرع القبول.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref
          .read(knockWaitControllerProvider.notifier)
          .start(
            roomId: widget.roomId,
            onExpired: () {
              if (_finished) return;
              _announce(
                AppStrings.of(context)
                    .text('انتهت مدة الانتظار دون رد من المالك.'),
              );
              // **والسحب هنا أيضاً لا في شاشة المالك.** المهلة تنتهي والطلب
              // لا يزال `pending` في الخادم؛ ولو لم نسحبه لظل المالك يرى
              // «هناك أحد يدق» على بابٍ خالٍ حتى ينتبه بنفسه. والسحب هنا هو
              // الفرق بين «سقط الطلب» و«اختفى الطلب».
              _withdrawRequest();
              _finish(KnockWaitOutcome.expired);
            },
          );
    });
  }

  /// يسحب الطلب في الخادم — **بلا انتظار ولا إفشال للنافذة.**
  ///
  /// الإخفاق محتمل ومقبول: شبكة ساقطة، أو صلاحية سُحبت، أو المالك ردّ في
  /// اللحظة نفسها (فلا يكون الطلب `pending` بعد). وفي كل هذه الحالات المهلتان
  /// تسدّان الباب على أي حال؛ ولا يجوز أن يُبقي فشلُ تنظيفٍ النافذةَ مفتوحة.
  void _withdrawRequest() {
    final userId = ref.read(activeUserIdProvider);
    if (userId == null || userId.isEmpty) return;
    unawaited(
      ref
          .read(roomsRepositoryProvider)
          .withdrawJoinRequest(roomId: widget.roomId, userId: userId)
          .catchError((Object _) {
            // لا شيء يُعالج: المهلة تسدّ الباب، والحدث يُسقط الزر عند المالك
            // إن وصل السحب. راجع التوثيق في [RoomsRepository.withdrawJoinRequest].
          }),
    );
  }

  void _finish(KnockWaitOutcome outcome) {
    if (_finished || !mounted) return;
    _finished = true;
    ref.read(knockWaitControllerProvider.notifier).cancel();
    Navigator.of(context).pop(outcome);
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    final userId = ref.watch(activeUserIdProvider);
    final request = userId == null
        ? null
        : ref
              .watch(
                roomJoinRequestProvider((
                  roomId: widget.roomId,
                  userId: userId,
                )),
              )
              .asData
              ?.value;
    final status = request?.status ?? RoomJoinRequestStatus.pending;

    // **القبول والرفض يُدفعان إلى خارج دورة البناء.**
    //
    // `addPostFrameCallback` ليس اختياراً أسلوبياً هنا: استدعاء `pop` أثناء
    // البناء يُرمى، و`_finish` تستدعي `pop`. والحارس `_finished` يمنع إغلاقاً
    // مزدوجاً حين تصل الحالة نفسها مرّتين (إعادة اتصال، أو إعادة بناء).
    //
    // ولماذا الإعلان **قبل** `pop` لا بعده: إغلاق النافذة يُلغي شجرة الودجات،
    // فالإعلان اللاحق كان سيقع على سياق ميت.
    final settled = switch (status) {
      RoomJoinRequestStatus.accepted => KnockWaitOutcome.entered,
      RoomJoinRequestStatus.rejected => KnockWaitOutcome.rejected,
      // **المسحوب يعود `cancelled` في نافذة الانتظار.** لا يمكن أن يحدث من
      // هذه النافذة نفسها (هي التي تكتب السحب)، لكنه يحدث من نافذة أخرى
      // لنفس الغرفة، أو من جهاز ثانٍ لنفس الحساب. وحينها الإغلاق المحلي هو
      // الصواب: الانتظار انتهى، والنافذة لم يبقَ لها موضوع.
      RoomJoinRequestStatus.cancelled => KnockWaitOutcome.cancelled,
      RoomJoinRequestStatus.pending => null,
    };
    if (!_finished && settled != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _announce(strings.text(switch (settled) {
          KnockWaitOutcome.entered => 'تم فتح الباب. دخلت الغرفة.',
          KnockWaitOutcome.rejected => 'رفض مالك الغرفة طلب الدخول.',
          _ => '',
        }));
        _finish(settled);
      });
    }

    return AlertDialog(
      title: Text(strings.text('انتظار فتح الباب')),
      content: Semantics(
        liveRegion: true,
        container: true,
        label: strings.text(
          'يرجى البقاء في هذه النافذة ريثما يفتح لك الباب. يمكنك الإلغاء في أي وقت.',
        ),
        child: ExcludeSemantics(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.text(
                  'يرجى البقاء في هذه النافذة ريثما يفتح لك الباب.\n'
                  'تغلق النافذة تلقائياً عند فتح الباب أو رفض الطلب أو انتهاء دقيقتين.',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const ExcludeSemantics(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      strings.text('بانتظار رد {name}…', {
                        'name': widget.ownerDisplayName,
                      }),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _finished
              ? null
              : () {
                  // **الإلغاء يُسحب في الخادم فعلاً، لا محلياً.**
                  //
                  // كان هنا تعليق يقول إن الإلغاء لا يُلغي الطلب في الخادم
                  // «لأن المالك قد يراه الآن، والمهلتان تسدّان الباب». وهو
                  // صحيح في الأمان لا في صحّة العرض: المهلتان تُسقطان الطلب
                  // بعد دقيقتين، فيظل المالك طوالهما يرى «هناك أحد يدق» على
                  // بابٍ خالٍ، ويضغط ليفتح فلا يجد أحداً. والخبر الذي يصل
                  // المالك («مضى الداقّ») أصدق من صمتٍ يُخفي التراجع.
                  //
                  // **ولا يُنتظر الردّ قبل الإغلاق:** الانتظار يجعل الزر
                  // يبدو معطّلاً على شبكة بطيئة، وإخفاق السحب لا يضرّ (المهلتان
                  // تسدّان الباب على أي حال). فيُطلق ويُغلق فوراً.
                  _withdrawRequest();
                  _announce(strings.text('أُلغيت متابعة انتظار فتح الباب.'));
                  _finish(KnockWaitOutcome.cancelled);
                },
          child: Text(strings.text('إلغاء')),
        ),
      ],
    );
  }

  void _announce(String message) {
    if (message.isEmpty || !mounted) return;
    Accessibility.announce(context, message);
  }
}

/// معرّف المستخدم الحالي كـProvider — يُقرأ من الجلسة المُصادَقة.
///
/// صغير عمداً، وموضعه هنا لأن أول من احتاجه هو نافذة الانتظار. حين يظهر
/// مستهلك ثانٍ له يُنقل إلى طبقة المصادقة.
final activeUserIdProvider = Provider<String?>((ref) {
  final session = ref.watch(authControllerProvider);
  return session.user?.id;
});

