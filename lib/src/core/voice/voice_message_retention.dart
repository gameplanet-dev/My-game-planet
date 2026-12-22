/// حساب عمر الرسالة الصوتية المتبقّي على الخادم — منطق **خالص** بلا I/O
/// ليُختبَر بلا `flutter test` (انظر `tool/voice_retention_check.dart`).
///
/// **السياق:** الخادم يحذف الرسالة الصوتية بعد ٧ أيام (`TTL_MS` في
/// `agora_token_worker/src/voice_messages.js`) والنسخة الباقية هي نسخة الجهاز.
/// لكن المتلقي **لا يعرف** أن أمامه مهلة، فيؤجّل السماع وهو يظن أن الرسالة
/// باقية — ثم يجد «غير متوفرة» بلا سبب مفهوم. هذا الملف يوفّر المعلومة التي
/// تنقص الواجهة كي تقولها له قبل أن يفوت الأوان.
///
/// **قاعدة الفصل:** المنطق هنا لا يعرف الواجهة ولا الشبكة ولا الوقت الحقيقي —
/// يستقبل `now` صراحةً. تمرير الوقت بدل قراءته هو ما يجعله قابلاً للاختبار
/// عند الحدود (الدقيقة الأخيرة، لحظة الانتهاء بالضبط).
library;

/// مهلة بقاء الرسالة الصوتية على الخادم — **يجب أن تطابق** `TTL_MS` في
/// `agora_token_worker/src/voice_messages.js`. تغيير أحدهما وحده يجعل الواجهة
/// تكذب على المستخدم: إما تعد بوقت أطول فيفقد رسالته، أو تعد بأقصر فيستعجل
/// بلا سبب. وهذه القيمة مكان واحد يُقارَن به الخادم.
const Duration voiceMessageServerTtl = Duration(days: 7);

/// أقلّ من هذه المدة يُعدّ «قارب على الانتهاء» فيُذكر العدد بالساعات لا بالأيام.
///
/// **السبب:** «بقي يوم واحد» ليست معلومة كافية لمن يريد أن يسمع اليوم؛ أما
/// «بقيت ٥ ساعات» فتُحرّكه. والعتبة هنا **يوم واحد** لأنها أصغر وحدة يظهر بها
/// الالتباس: قبلها يذكر الرقم بالأيام بلا لبس.
const Duration voiceMessageUrgentThreshold = Duration(hours: 24);

/// حالة بقاء الرسالة على الخادم.
enum VoiceRetentionState {
  /// ما زالت على الخادم ولها أكثر من يوم.
  available,

  /// على الخادم لكن بقي لها أقل من يوم — تُستعجل القراءة.
  expiringSoon,

  /// انتهت المدة؛ لا تُتوقّع على الخادم. وقد تكون على الجهاز إن كان قد نزّلها.
  expired,
}

/// نتيجة الحساب: الحالة + الأيام أو الساعات المتبقية (أيّهما أنسب).
class VoiceRetention {
  const VoiceRetention({required this.state, required this.remaining});

  final VoiceRetentionState state;

  /// المدة المتبقية. سالبة أو صفر عند `expired` — نُبقيها كما هي ليعرف
  /// المستدعي **كم** فات الموعد، لا أن يصله صفر يمحو الفرق.
  final Duration remaining;

  /// هل يمكن أن يسمعها من الجهاز؟
  ///
  /// **دائماً `true` — وهذا مقصود، لا سهو.** موعد الخادم يحكم **نسخة الخادم
  /// وحدها**؛ أما النسخة المحلية فتُنزَّل مرة واحدة وتبقى بلا حدّ زمني حتى
  /// يُمسح التطبيق. فرسالة انتهت على الخادم قد تكون محفوظة على الجهاز لأن
  /// صاحبها سمعها في وقتها. **والجزم بالضياع إذن خطأ محتمل**، والواجهة يجب أن
  /// تقول «قد تكون غير متوفرة» لا «ضاعت».
  ///
  /// **وهذا هو الفرق بين نظامين لا نظام واحد:** انتهاء الخادم ≠ ضياع الملف.
  /// من يخلط بينهما يبني ميزة تُفزع المستخدم بلا سبب.
  bool get mayExistLocally => true;

  /// عدد الأيام المتبقية (بلا كسور) — يُستخدم عند `available`.
  int get remainingDays => remaining.inDays;

  /// عدد الساعات المتبقية (بلا كسور) — يُستخدم عند `expiringSoon`.
  ///
  /// ولا نستعمل `inHours` عند الحالة الأولى لأن «٦ أيام» أبلغ من «١٤٤ ساعة».
  int get remainingHours => remaining.inHours;
}

/// يحسب حالة البقاء من لحظة الإرسال والوقت الحالي.
///
/// `sentAt` و`now` كلاهما UTC في الاستدعاء الحقيقي، لكن الدالة لا تفرض ذلك:
/// المهم أن يكونا من نفس المرجع الزمني، والقارئ مسؤول عن هذا.
///
/// **الحالات الحدّية مضبوطة صراحةً:**
/// - `remaining == ٠` بالضبط ⇒ `expired` (لا `expiringSoon`): الموعد انتهى،
///   فلا يُقال للمستخدم «بقي صفر ساعات» وهو يظن أن هناك متسعاً.
/// - `remaining == ٢٤ ساعة` بالضبط ⇒ `available`: العتبة «أقلّ من يوم»،
///   والمساواة ليست أقلّ.
VoiceRetention computeVoiceRetention({
  required DateTime sentAt,
  required DateTime now,
  Duration ttl = voiceMessageServerTtl,
}) {
  final remaining = sentAt.add(ttl).difference(now);

  if (remaining <= Duration.zero) {
    return VoiceRetention(
      state: VoiceRetentionState.expired,
      remaining: remaining,
    );
  }
  if (remaining < voiceMessageUrgentThreshold) {
    return VoiceRetention(
      state: VoiceRetentionState.expiringSoon,
      remaining: remaining,
    );
  }
  return VoiceRetention(
    state: VoiceRetentionState.available,
    remaining: remaining,
  );
}
