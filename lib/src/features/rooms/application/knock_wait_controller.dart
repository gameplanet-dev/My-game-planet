import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// مدّة صلاحية دقّ الباب — **مطابقة لـ`RoomJoinRequest.isExpired`** (120 ثانية).
///
/// **ولماذا ثابت مشترك لا رقم مكتوب في كل شاشة:** الرقم كان مكتوباً في
/// `rooms_screen` وحده (`Duration(minutes: 2)`) وغائباً تماماً عن شاشتَي
/// الأصدقاء. فمَن كتب شاشة الغرف تذكّر، ومَن كتب شاشات الأصدقاء لم يتذكّر —
/// والنتيجة أن لاعباً يدقّ الباب من الأصدقاء لا يُعلَم بانتهاء مهلته أبداً،
/// ولو ردّ المالك على طلب منتهٍ لرجع `approveJoinRequest` **صامتاً** بلا أن
/// يعلم أحد. مصدر واحد يمنع تكرار ذلك.
const Duration knockValidityDuration = Duration(minutes: 2);

/// يُدير مهلة دقّ الباب: يبدأ العدّ عند الدقّ ويُلغيه عند الدخول أو المغادرة.
///
/// **ولماذا في الطبقة الوسطى لا داخل الشاشة:** شاشات الأصدقاء
/// `ConsumerWidget` بلا حالة، ولا موضع فيها لـ`Timer`. ولو حُمل المؤقّت في
/// `State` لضاع عند إعادة البناء، وللزم تكرار المنطق في كل شاشة.
///
/// **والقيمة `null` تعني «لا انتظار»، وأي معرّف غرفة يعني «منتظر عليها».**
/// (`StateProvider` أُزيل في Riverpod 3.x — و`Notifier` يغطي الحاجة نفسها
/// مع إدارة المؤقّت في `build`/`onDispose` وهي ما نحتاجه أصلاً.)
final knockWaitControllerProvider =
    NotifierProvider<KnockWaitController, String?>(KnockWaitController.new);

class KnockWaitController extends Notifier<String?> {
  Timer? _timer;

  @override
  String? build() {
    ref.onDispose(() {
      _timer?.cancel();
      _timer = null;
    });
    return null;
  }

  /// يبدأ انتظاراً لغرفة بعد نجاح دقّ الباب.
  ///
  /// [onExpired] يُستدعى عند انتهاء المهلة بلا ردّ — وتُرك تركيبه للمستدعي
  /// لأن إعلان الانتهاء يحتاج `BuildContext` (لقارئ الشاشة) وهو ما لا يملكه
  /// مزوّد. فإن غاب السياق (خروج اللاعب من الشاشة) تبقى المهلة مُلغاة
  /// بصمت، وهذا صحيح: لا معنى لإعلان صوتي على شاشة لا يسمعها أحد.
  void start({required String roomId, VoidCallback? onExpired}) {
    _timer?.cancel();
    state = roomId;
    _timer = Timer(knockValidityDuration, () {
      _timer = null;
      if (state != roomId) return;
      state = null;
      onExpired?.call();
    });
  }

  /// يُلغي الانتظار: عند الدخول فعلاً، أو عند المغادرة، أو عند فشل الدقّ.
  void cancel() {
    _timer?.cancel();
    _timer = null;
    if (state != null) state = null;
  }

  /// يُلغي الانتظار **لغرفة بعينها** فقط — فلا يُلغي انتظار غرفة أخرى بالخطأ.
  void cancelFor(String roomId) {
    if (state != roomId) return;
    cancel();
  }

  bool isWaitingFor(String roomId) => state == roomId;
}
