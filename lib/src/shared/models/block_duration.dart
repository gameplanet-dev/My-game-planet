/// مدد الحظر المتاحة، ومنطق حساب لحظة الانتهاء.
///
/// **لماذا ملف مستقل بلا استيراد Flutter:** ليُختبر بـ`dart run` مباشرة كما
/// يُختبر `banned_users_codec.dart` — فمنطق الانتهاء أخطر ما في الميزة،
/// وخطأ حسابي فيه يُبقي الحظر سارياً بعد وقته أو يُلغيه قبل وقته.
library;

/// المدّة المختارة عند الحظر. `permanent` تعني **لا انتهاء** — وهي الحالة
/// الافتراضية التاريخية في المشروع، فمن لم يمرّ على النافذة الجديدة (أو نسخة
/// تطبيق قديمة) يبقى حظره دائماً كما كان.
enum BlockDuration {
  day(days: 1),
  week(days: 7),
  month(days: 30),
  permanent(days: null);

  const BlockDuration({required this.days});

  /// عدد الأيام، أو `null` للحظر الدائم.
  final int? days;

  bool get isPermanent => days == null;

  /// مهلة الانتهاء انطلاقاً من [from]، أو `null` إن كان دائماً.
  ///
  /// **والحساب بالأيام لا بالثواني المضروبة يدوياً:** الشهر هنا ٣٠ يوماً
  /// بالضبط، لا «شهر تقويمي». والفرق مقصود: «شهر تقويمي» يختلف طوله بين
  /// ٢٨ و٣١ يوماً، فيصير الحظر أطول في يوليو منه في فبراير بلا سبب يفهمه
  /// اللاعب. والثلاثون حدّ ثابت يشرح نفسه.
  Duration? deadlineFrom() {
    final d = days;
    if (d == null) return null;
    return Duration(days: d);
  }

  /// لحظة الانتهاء، أو `null` للدائم.
  DateTime? expiresAtFrom(DateTime from) {
    final span = deadlineFrom();
    if (span == null) return null;
    return from.add(span);
  }

  /// المفتاح المخزَّن في Firestore — والاسم الإنجليزي هو المخزَّن، لا العربي.
  String get storageKey => name;

  static BlockDuration? fromStorage(Object? raw) {
    if (raw is! String) return null;
    final t = raw.trim();
    if (t.isEmpty) return null;
    for (final v in BlockDuration.values) {
      if (v.name == t) return v;
    }
    return null;
  }
}

/// حدّ أقصى يقبل به الخادم والقواعد: ٣٠ يوماً. والدائم يُرسَل غياب الحقل
/// لا قيمة أكبر، لأن «دائم» ليس مدّة طويلة بل **عدم وجود** مدّة.
const int kMaxBlockDays = 30;

/// يُتحقق من مدّة قادمة من الشبكة قبل الثقة بها.
///
/// **والرفض هنا ليس تشدّداً:** القيمة تُقرأ من وثيقة كتبها خادم، لكن الوثيقة
/// قد تكون قديمة أو مكتوبة من نسخة تطبيق أقدم. فمدّة خارج المجموعة تُعامَل
/// كدائم — وهو السلوك الآمن (حظر باقٍ) لا السلوك المتسامح.
BlockDuration blockDurationFromWire(Object? raw) =>
    BlockDuration.fromStorage(raw) ?? BlockDuration.permanent;

/// هل انتهى الحظر عند [now]؟
///
/// **وغياب `expiresAt` يعني «لم ينتهِ»**، وهذا هو جوهر الترحيل: كل وثيقة حظر
/// كُتبت قبل هذه الميزة بلا حقل انتهاء تبقى سارية كما كانت بالضبط.
bool isBlockExpired({required DateTime? expiresAt, required DateTime now}) {
  if (expiresAt == null) return false;
  return !now.toUtc().isBefore(expiresAt.toUtc());
}

/// يقرأ لحظة الانتهاء من قيمة قادمة من مستند.
///
/// **ولا يُستورد هنا `Timestamp`:** ذكرُ نوع Firestore في هذا الملف يجرّ
/// `cloud_firestore` الذي يجرّ Flutter، فيفقد الملف قدرته على الاختبار
/// بـ`dart run` — وهي الغاية التي وُجد من أجلها. فيُستقبل من يملك تحويل
/// `Timestamp` → `DateTime` **دالةً**، ولا يُعرف نوعه هنا.
///
/// ولماذا `DateTime` أيضاً في القائمة: للاختبار، ولأي مسار يكتب النوع الآخر.
/// والقيمة غير المعروفة تُعاد `null` — أي «لا لحظة انتهاء».
DateTime? blockExpiresAtFrom(Object? raw, {DateTime? Function(Object?)? toDate}) {
  if (raw is DateTime) return raw;
  if (raw == null || toDate == null) return null;
  try {
    return toDate(raw);
  } catch (_) {
    // **الفشل هنا يعني «لا ينتهي» لا انهيار:** وثيقة تالفة تُبقي الحظر سارياً
    // إلى أن تحذفها المِكنسة، وهذا أسلم من فكّ حظر لم يُطلب فكّه.
    return null;
  }
}

/// هل انتهى حظر قيمته الخام [raw] عند [now]؟
bool isRawBlockExpired(
  Object? raw, {
  required DateTime now,
  DateTime? Function(Object?)? toDate,
}) =>
    isBlockExpired(expiresAt: blockExpiresAtFrom(raw, toDate: toDate), now: now);
