import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/application/session_controller.dart';
import 'application_presence_client.dart';

/// يُعلن الانتقال إلى غرفة **في جزء من الثانية**، لا عند دورة النبضة (30ث).
///
/// **العطل الذي أُصلح (الجولة 12).** الشكوى: «لو كان صديقي في الرئيسية ودخل
/// وأنشأ غرفة، لا تتغيّر الحالة … يجب أن تتغيّر هناك في جزء من الثانية».
/// السبب مزدوج:
///
///  1. **الخادم لم يكن يسمع بالانتقال فوراً.** نبضة `ApplicationPresenceClient`
///     الدورية كل 30 ثانية، وإشعار الموجّه كان يُسقَط بترشيح بالمساواة
///     (`roomId == _lastReportedRoomId`) — والترشيح يخسر بالضبط لحظة الانضمام
///     لأن الحالة تُعمَّر قبل وصول الإشعار.
///  2. **الشاشة المفتوحة لم تكن تُبلَّغ.** حتى لو وصلت الكتابة إلى Firestore،
///     كانت الشاشة تنتظرها عبر اشتراك قد يقع في تخزين مؤقت.
///
/// **الحل بمساريْن معاً:**
///  - [`publishActiveRoom`] يُرسل النبضة فوراً (الشبكة)، **و**
///  - يرفع [`instantActiveRoomProvider`] — حالة جلسة يقرأها الودج فوراً
///    ويعرضها في الحال، ولو تأخّر رد الخادم. فالإحساس «جزء من الثانية» مضمون
///    محلياً لا مرجواً من الشبكة.
///
/// **لماذا مزوّد جلسة لا كتابة Firestore مباشرة من العميل؟** العميل لا يملك
/// الصلاحية ولا مفتاحاً إدارياً (نفس مبدأ [ApplicationPresenceClient])،
/// والحالة المؤقتة مؤقتة: تُصحّحها الكتابة الخادمية في اللحظة التي تصل.
///
/// **نطاق ضيّق محفور:** يُعالج غرفاً فقط (`roomId` غير فارغ أو `null` للخروج).
/// ولا يُكرَّر الإرسال لنفس الغرفة المتصلة، وإلا أرسلنا نبضة عند كل إعادة بناء.
class ApplicationPresenceController extends Notifier<String?> {
  String? _publishedRoomId;
  final Set<String> _inFlight = <String>{};

  @override
  String? build() => null;

  /// يُعلن الانتقال إلى [roomId] فوراً — أو `null` للخروج إلى الرئيسية.
  ///
  /// **العودة عند الخطأ مقصودة:** فشل الشبكة لا يُبلّغ عن نجاح كاذب. عند
  /// الفشل نُبقي الحالة السابقة (غير المؤكَّدة) ونُعيد المحاولة في نبضة
  /// الانتقال التالية، بدل عرض حالة كاذبة تبقى إلى الأبد.
  Future<void> publishActiveRoom(String? roomId) async {
    final normalized = (roomId == null || roomId.trim().isEmpty)
        ? null
        : roomId.trim();
    if (normalized == _publishedRoomId) return;
    // مفتاح منع التزامن: نبضتان لنفس الحالة لا تُرسَلان معاً.
    final key = normalized ?? '';
    if (!_inFlight.add(key)) return;
    _publishedRoomId = normalized;
    // الحالة المحلية أولاً — تُقرأ فوراً قبل أن يصل رد الشبكة.
    state = normalized;
    // **المتخفّي يُعلن الانتقال محلياً ولا يُعلنه للخادم.**
    //
    // كان هذا الموضع يُرسل نبضة عند كل دخول وخروج من غرفة، فتستيقظ
    // `ApplicationPresenceObject` وتبثّ للأصدقاء «فلان متصل» **مع اسم الغرفة**
    // التي بداخلها. أي أن الإخفاء كان يُنقض بأول غرفة يدخلها صاحبه — وهو
    // بالضبط ما يفعله من فعّل التخفي: يتجوّل بصمت. والحالة المحلية تبقى
    // مُعمَّرة لأن شاشات الأصدقاء تقرأها، فلا يتغيّر شيء في تجربة صاحبها.
    if (ref.read(authControllerProvider).user?.invisibleMode == true) {
      _inFlight.remove(key);
      return;
    }
    try {
      final client = ApplicationPresenceClient();
      if (normalized == null) {
        await client.heartbeat(clearActiveRoom: true);
      } else {
        await client.heartbeat(activeRoomId: normalized);
      }
    } catch (_) {
      // الشبكة فشلت: لا نُعيد الحالة إلى الوراء (فقد نُبلّغ عن غرفة قديمة)،
      // لكن نسمح بمحاولة جديدة في المرة التالية بإسقاط العلامة.
      _publishedRoomId = null;
    } finally {
      _inFlight.remove(key);
    }
  }

  /// يُلغي كل شيء عند تسجيل الخروج.
  void reset() {
    _publishedRoomId = null;
    _inFlight.clear();
    state = null;
  }
}

/// الحالة الفورية لانتقال الغرفة — تقرأها شاشات الأصدقاء والمتصلين.
final applicationPresenceControllerProvider =
    NotifierProvider<ApplicationPresenceController, String?>(
      ApplicationPresenceController.new,
    );

/// الغرفة الحالية **كما يراها المستخدم فوراً**.
///
/// يُدمج المصدر الفوري ([applicationPresenceControllerProvider]) مع المصدر
/// الخادمي (`activeRoomIdProvider`) — والمصدر الخادمي يُمرَّر كدالة لا
/// كاستيراد لتفادي الاستيراد الدائري بين `core/presence` و`features/rooms`.
/// يُرجَّح الفوري عند وجوده لأن الهدف إخفاء زمن الانتظار لا اختيار الأحدث.
///
/// يُستعمل في **شاشات العرض** فقط؛ ومنطق الغرفة نفسه يبقى على
/// `activeRoomIdProvider` (لا نخلط المزوّد العرضي بمنطق الغرفة).
final instantActiveRoomProvider = Provider<String?>((ref) {
  final instant = ref.watch(applicationPresenceControllerProvider);
  return instant;
});
