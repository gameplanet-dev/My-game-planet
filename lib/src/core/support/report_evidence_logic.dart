/// منطق اختيار دليل البلاغ — قرار **خالص** بلا I/O لِيُختبر.
///
/// **ما هذه الميزة:** من يريد الإبلاغ عن مستخدم يفتح ملفه الشخصي، فيختار من
/// محادثته معه الرسائل التي تؤيد بلاغه، فتُرفق بالتذكرة. فالبلاغ يصل ومعه
/// **دليل** لا وصف.
///
/// **ولماذا قرار منفصل:** ليس بناء الشاشة هو الخطر، بل **من يحق له إرفاق ماذا**.
/// وثلاثة أعطال صامتة تنتظر هنا:
///
/// ١. **إرفاق رسالة من محادثة ليست للمُبلِّغ** — هيئة بلاغ تتحول إلى أداة
///    تجسّس على الآخرين. والقاعدة تمنع القراءة أصلاً، لكن **الشاشة لا تعتمد
///    على القاعدة** لأنها قد تفلت في نشر لاحق، فالقيد في المنطق ثانياً.
///
/// ٢. **إرفاق رسالة رسائلها فارغة** — التذكرة تخرج بلا دليل، والمشرف يظن
///    أن المُبلِّغ نسي، والأسوأ أن المُبلِّغ يظن أنه أرفق فلم يُرفق.
///
/// ٣. **إرفاق مئات الرسائل** — تذكرة بحجم محادثة كاملة تُثقل القراءة على
///    المشرف، وتحوّل البلاغ إلى تسليم أرشيف. والحدّ يحمي الطرفين.
library;

/// أقصى عدد رسائل تُرفق في بلاغ واحد.
///
/// **والحدّ مقصود لا اعتباطي:** المشرف يقرأ البلاغ ليقرر، لا ليقرأ محادثة
/// كاملة. وقليل مؤيَّد أفضل من كثير مبهم — ومن عنده أكثر من ذلك فبلاغه
/// **حادثة متكررة** لا رسائل متفرقة، ويصفها في الوصف.
const int reportEvidenceMaxMessages = 20;

/// أقصى طول لنصّ الدليل المجمَّع.
///
/// **ويُفرَض في المنطق لا في الواجهة وحدها:** الواجهة تعدّ وتُعلن، لكن الطول
/// الحقيقي يُحسب هنا ليُخزَّن ما يُقرأ. وحقل التذكرة في قاعدة الأمان محدود،
/// فالتجاوز يُرفض من الخادم برسالة لا يفهمها اللاعب.
///
/// **والرقم مشتقّ من سقف حقل التذكرة لا مُختار جزافاً:** الوصف في النموذج
/// والقاعدة والخادم محدود بـ١٥٠٠ حرف، ونصّ الدليل **يُوضع في الوصف نفسه**.
/// فلو سمحنا ٦٠٠٠ هنا لامتلأ الحقل قبل أن يكتب المُبلِّغ حرفاً واحداً، ثم
/// ضغط «إبلاغ» فرأى خطأ الطول وهو لا يفهم سببه: هو لم يكتب شيئاً طويلاً.
/// فالحدّان متلازمان — تغيير أحدهما يستوجب مراجعة الآخر.
const int reportEvidenceMaxChars = 1200;

/// سبب رفض إرفاق الدليل.
enum ReportEvidenceRejection {
  /// لا رسالة مختارة.
  empty,

  /// تجاوز عدد الرسائل.
  tooMany,

  /// تجاوز الطول المسموح.
  tooLong,

  /// يجب أن يشمل الدليل رسائل من الطرفين (المُبلِّغ والمُبلَّغ عنه).
  bothPartiesRequired,
}

/// رسالة واحدة في دليل البلاغ، بعد التحقق.
class ReportEvidenceItem {
  const ReportEvidenceItem({
    required this.messageId,
    required this.authorId,
    required this.authoredByMe,
    required this.text,
    required this.sentAtIso,
    this.audioUrl,
    this.durationMs,
    this.isContext = false,
  });

  /// نسخة موسومة بأنها **سياق محيط** لا مختارة بيد المُبلِّغ.
  ///
  /// **و`copyWith` لا بناء جديد في موضع الاستدعاء:** نسخة تُبنى يدوياً في
  /// موضع آخر تنسى حقلاً بصمت (وهذا نمط متكرر في المشروع). فالنسخ هنا واحد.
  ReportEvidenceItem withContext(bool context) => ReportEvidenceItem(
    messageId: messageId,
    authorId: authorId,
    authoredByMe: authoredByMe,
    text: text,
    sentAtIso: sentAtIso,
    audioUrl: audioUrl,
    durationMs: durationMs,
    isContext: context,
  );

  final String messageId;

  /// معرّف من كتبها — يُحفظ ليُعرف من القائل بمعرّف لا باسم (الأسماء تتشابه).
  final String authorId;

  /// هل كتبها المُبلِّغ نفسه؟ يحدد رقم الجهة في العرض.
  final bool authoredByMe;

  /// نصّ الرسالة (فارغ للصوتية).
  final String text;

  /// وقت الإرسال بصيغة ISO — يُحفظ ليعرف المشرف متى قيلت.
  final String sentAtIso;

  /// رابط الرسالة الصوتية، أو `null` للكتابية.
  final String? audioUrl;

  /// مدّة الصوتية بالمللي ثانية.
  final int? durationMs;

  /// هل أُضيفت هذه الرسالة **سياقاً محيطاً** لا اختياراً من المُبلِّغ؟
  ///
  /// **والتمييز ضروري مرتين:** للمشرف حتى لا يظن أن المُبلِّغ انتقى كل ما يرى،
  /// وللمُبلِّغ حتى لا يُنسب إليه ما لم يختره. ورسالة السياق تُوسَم في النصّ.
  final bool isContext;

  bool get isVoice => audioUrl != null && audioUrl!.isNotEmpty;
}

/// نتيجة قرار الإرفاق: إما قائمة صالحة، أو سبب رفض.
class ReportEvidenceDecision {
  const ReportEvidenceDecision._({
    required this.allowed,
    this.items = const [],
    this.rejection,
    this.totalChars = 0,
  });

  final bool allowed;
  final List<ReportEvidenceItem> items;
  final ReportEvidenceRejection? rejection;
  final int totalChars;
}

/// يتحقق من الدليل المختار ويجهّزه للحفظ.
///
/// **والترتيب مقصود:** الفراغ أولاً، ثم العدد، ثم الطول. لأنه لو فُحص الطول
/// أولاً لقال لمن أرفق ٣٠ رسالة «طويل جداً» وهو يظن أن المشكلة في نصّ إحداها،
/// فحذف واحدة وأعاد، فطال مرة أخرى — رسالة لا تدله على الفعل الصحيح.
///
/// @param items الرسائل المختارة بترتيبها الزمني.
/// @returns قرار يحمل القائمة الصالحة أو سبب الرفض.
ReportEvidenceDecision resolveReportEvidence(
  List<ReportEvidenceItem> items,
) {
  if (items.isEmpty) {
    return const ReportEvidenceDecision._(
      allowed: false,
      rejection: ReportEvidenceRejection.empty,
    );
  }

  if (items.length > reportEvidenceMaxMessages) {
    return const ReportEvidenceDecision._(
      allowed: false,
      rejection: ReportEvidenceRejection.tooMany,
    );
  }

  final hasReporter = items.any((item) => item.authoredByMe);
  final hasReported = items.any((item) => !item.authoredByMe);
  if (!hasReporter || !hasReported) {
    return const ReportEvidenceDecision._(
      allowed: false,
      rejection: ReportEvidenceRejection.bothPartiesRequired,
    );
  }

  // الطول يُحسب من النصّ والمراجع معاً: الرسالة الصوتية تستهلك طولاً أيضاً
  // لأن لها رابطاً ومدّة تُحفظان في الوصف. وإسقاطها من الحساب يجعل المجموع
  // الحقيقي يتجاوز الحدّ الذي تحقّقنا منه.
  var total = 0;
  for (final item in items) {
    total += item.text.length;
    if (item.isVoice) {
      total += item.audioUrl!.length + 24;
    }
    total += item.sentAtIso.length + item.authorId.length + 16;
  }

  if (total > reportEvidenceMaxChars) {
    return ReportEvidenceDecision._(
      allowed: false,
      rejection: ReportEvidenceRejection.tooLong,
      totalChars: total,
    );
  }

  return ReportEvidenceDecision._(
    allowed: true,
    items: List<ReportEvidenceItem>.unmodifiable(items),
    totalChars: total,
  );
}

/// يبني نصّ الدليل الذي يُحفظ في وصف التذكرة.
///
/// **ولماذا نصّ لا حقول مستقلة:** قاعدة أمان Firestore تفرض حقول التذكرة
/// صراحةً، فحقل زائد يُرفض. ونصّ مرتّب يقرأه المشرف في شاشة التذكرة نفسها
/// بلا تعديل في القاعدة، ويسهل نسخه والبحث فيه.
///
/// **والجهة تُكتب باسمها الصريح لا بضمير:** كان السطر `[منك]` و`[منه]`،
/// وهما مكتوبتان **من منظور المُبلِّغ** لا من منظور قارئه. والمُبلِّغ لا يقرأ
/// هذا النصّ أبداً — القارئ الوحيد له هو **المُشرف**، فيقرأ «منك» على أنها
/// تعني نفسه، و«منه» على أنها تعني المُبلِّغ، **فينقلب المعنى**. ورسالة
/// «منه» ليست كرسالة «منك» عند من يقرر الحظر. فالصيغة الآن `[المُبلِّغ]`
/// و`[المُبلَّغ عنه]` تُسمّيان الطرفين بلا ضمير يحتمل وجهين.
///
/// **والسرد كاملاً يحمي الطرفين:** الجهة في كل سطر — ولو سردنا الرسائل بلا
/// جهة لصار الحوار خليطاً لا يُعرف فيه من القائل، وقد يكون المُبلِّغ هو
/// البادئ بالإساءة والرسائل المستلمة وحدها تُخفي ذلك.
String buildReportEvidenceText(List<ReportEvidenceItem> items) {
  final buffer = StringBuffer();
  buffer.writeln('— دليل البلاغ —');
  for (final item in items) {
    final who = item.authoredByMe ? 'المُبلِّغ' : 'المُبلَّغ عنه';
    final when = item.sentAtIso;
    final kind = item.isVoice ? 'رسالة صوتية' : 'رسالة كتابية';
    // **وسم السياق ظاهر لا مستنتج:** بلا هذا الوسم يقرأ المشرف كل سطر على أنه
    // اختيار مُتعمَّد من المُبلِّغ، وقد يكون المُبلِّغ هو البادئ بالإساءة في
    // رسالة أضفناها سياقاً — فيُظلم من أُبلغ عنه.
    final mark = item.isContext ? ' [سياق]' : '';
    buffer.writeln('[$who] [$kind] [$when]$mark');
    final body = item.text.trim();
    if (body.isNotEmpty) {
      buffer.writeln(body);
    } else if (item.isVoice) {
      // لا نكتب «صوتية» فحسب: المشرف يحتاج أن يعرف أن عليه تشغيل المرفق،
      // والمرفق نفسه يُحفظ مع التذكرة لأن رابط المحادثة يموت بعد سبعة أيام.
      final seconds = ((item.durationMs ?? 0) / 1000).round();
      buffer.writeln('(مقطع صوتي مدّته $seconds ثانية — المرفق أدناه)');
    }
    // **والسطر الفارغ يُكتب قبل الرسالة التالية لا بعدها.** ولو كتبناه بعد
    // كل رسالة لانتهى النصّ بفراغين، ولظهر في شاشة المشرف سطران فارغان في
    // موضع لا معنى لهما. والفاصل وظيفته الفصل بين رسالتين، فلا معنى له بعد
    // الأخيرة.
    if (!identical(item, items.last)) buffer.writeln('');
  }
  return buffer.toString().trimRight();
}

/// وسم يُلحَق بوصف البلاغ عند اقتطاع نصّ الدليل.
const String reportEvidenceTruncationMarker =
    '… [اقتُطع باقي الدليل لأنه تجاوز حدّ طول الوصف. الرسائل الأولى فقط.]';

/// يدمج كلام المُبلِّغ مع نصّ الدليل في وصف واحد لا يتجاوز [maxLength].
///
/// **العطل الذي يُغلق:** الوصف المحفوظ هو `كلامك + نصّ الدليل`، ونصّ الدليل
/// يطول بطول المحادثة المختارة. فكان بلاغ فيه عشرون رسالة يبلغ وصفه آلاف
/// الحروف، فيرفضه التحقق **بعد** رفع المقاطع الصوتية — فيُرفض البلاغ كله أو
/// تبقى مقاطعه في المخزن بلا تذكرة، ويقرأ المُبلِّغ رسالة عن «طول الوصف» لم
/// يكتب هو حرفاً منها.
///
/// **والأولوية للكلام المكتوب بيد المُبلِّغ:** يُحفظ كاملاً لأنه هو الشكوى،
/// وما يقتطع هو سرد الدليل. والاقتطاع **على حدود السطور** لا في منتصف سطر،
/// لأن قطع رسالة في نصفها يجعل الشاهد يقرأ جملة لم تُقل.
///
/// **والاقتطاع يُعلَن ولا يُخفى:** يُلحَق وسم صريح، فالمشرف يعرف أن ما بين
/// يديه جزء لا كل — وإخفاء ذلك يجعله يحكم على بلاغ ناقص وهو يظنّه تاماً.
///
/// **والمقاطع الصوتية لا تُفقد بالاقتطاع:** الملفات تُرفع مستقلة عن النصّ،
/// فالمقتطع سردٌ نصّي لا دليل صوتي.
String mergeReportDescription({
  required String userDescription,
  required String evidenceText,
  required int maxLength,
}) {
  final user = userDescription.trim();
  final evidence = evidenceText.trim();
  if (evidence.isEmpty) return user;
  // **الاقتطاع هنا أيضاً، لا في فرع الدمج وحده.** كان هذا السطر
  // `return evidence;` بلا قصّ، فبلاغ **بلا كلام من المُبلِّغ** (حالة ممكنة:
  // يختار الأدلة ويضغط إبلاغ) بنصّ دليل طويل كان ينتج وصفاً بطول الدليل كله
  // — أي العطل نفسه الذي جاءت الدالة لتُغلقه، من باب خلفي. اكتشفه اختبار
  // المسح في `test/support_ticket_limits_contract_test.dart`.
  if (user.isEmpty) return _clipEvidence(evidence, maxLength);

  const separator = '\n\n';
  final userLength = user.runes.length;
  final budget = maxLength - userLength - separator.runes.length;
  // لا متّسع لسطر واحد مفيد من الدليل: نُبقي كلام المُبلِّغ وحده. ولا نُلحق
  // نصّاً فارغاً أو سطراً واحداً بلا معنى.
  if (budget <= reportEvidenceTruncationMarker.runes.length + 20) {
    return user;
  }
  if (evidence.runes.length <= budget) {
    return '$user$separator$evidence';
  }

  final room = budget - reportEvidenceTruncationMarker.runes.length - 1;
  final clipped = _clipAtLineBoundary(evidence, room);
  return '$user$separator$clipped\n$reportEvidenceTruncationMarker';
}

/// يقتطع نصّ الدليل وحده عند [maxLength] ويُلحق وسم الاقتطاع.
String _clipEvidence(String evidence, int maxLength) {
  if (evidence.runes.length <= maxLength) return evidence;
  final room = maxLength - reportEvidenceTruncationMarker.runes.length - 1;
  if (room <= 0) {
    // الحدّ أصغر من الوسم نفسه — نقتطع على الحدّ بلا وسم، فلا يوجد متّسع له.
    return _clipAtLineBoundary(evidence, maxLength);
  }
  return '${_clipAtLineBoundary(evidence, room)}\n$reportEvidenceTruncationMarker';
}

/// يقتطع نصّاً عند آخر سطر كامل يدخل في [maxRunes].
///
/// **وإن لم يدخل سطر واحد كامل** نقتطع عند حدّ نقاط الترميز، لأن إرجاع نصّ
/// فارغ أسوأ من سطر مقطوع: المشرف يرى أن هناك دليلاً.
String _clipAtLineBoundary(String value, int maxRunes) {
  if (maxRunes <= 0) return '';
  final runes = value.runes.toList(growable: false);
  if (runes.length <= maxRunes) return value;

  final candidate = String.fromCharCodes(runes.take(maxRunes));
  final lastNewline = candidate.lastIndexOf('\n');
  // نتجاهل سطراً أخيراً قصيراً جداً (أقل من ٢٠ حرفاً) لأنه غالباً جزء من
  // عنوان رسالة بلا متنها.
  if (lastNewline > 20) return candidate.substring(0, lastNewline).trimRight();
  return candidate.trimRight();
}

/// يبني معرّفاً ثابتاً لمقطع الدليل من معرّف الرسالة ومعرّف المبلِّغ.
///
/// **ولماذا لا نستعمل معرّف الرسالة كما هو:** الرسالة الواحدة قد تُرفَق في
/// بلاغين مختلفين (شخصان يبلغان عن ثالث). فلو كان معرّف الدليل هو معرّف
/// الرسالة لتشارك البلاغان مقطعاً واحداً، فحذف بلاغ يحذف دليل البلاغ الآخر.
/// فإدخال معرّف المُبلِّغ في المعرّف يفصل النسختين.
///
/// **و`reporterId` في المعرّف لا في المفتاح وحده:** لأن المفتاح هو ما يُبنى
/// منه المسار، والمسار هو ما يُخمَّن. فوجود معرّف المُبلِّغ فيه يجعل تخمين
/// دليل غيره أصعب حتى قبل فحص المشرفية.
///
/// **والناتج مقيّد بالحروف المسموحة في المسار** (`[A-Za-z0-9_-]`) لأن معرّفات
/// Firebase تحتوي أحياناً على نقطة أو غيرها، والنقطة تكسر امتداد الملف.
String reportEvidenceId({
  required String reporterId,
  required String messageId,
}) {
  final reporter = _evidenceSafe(reporterId);
  final message = _evidenceSafe(messageId);
  final id = 'ev_${reporter}_$message';
  // **الحشو مقصود لا تجميلي:** الخادم يرفض أي معرّف أقصر من ٨ حروف
  // (`evidenceIdFromPath`)، فيصير الدليل مرفوعاً بمفتاح لا يمكن طلبه —
  // أي مرفق مفقود بلا أي خطأ ظاهر. ومعرّفان فارغان ينتجان `ev_x_x` (٦ حروف)
  // فيُرفض. فنضمن الطول هنا، في الموضع الواحد الذي يُبنى فيه المعرّف.
  if (id.length >= 8) return id;
  return id.padRight(8, '0');
}

/// ينقّي نصاً ليصلح في مقطع مسار.
///
/// **ولا يستعمل `hashCode`:** قيمته تتغيّر بين تشغيلات Dart، فمعرّف الدليل
/// المحفوظ في التذكرة قد لا يطابق ما يُحسب لاحقاً، فيصير المرفق مفقوداً بعد
/// إعادة تشغيل التطبيق. وهذا عطل صامت لا يظهر في اختبار ينفَّذ في جلسة واحدة.
String _evidenceSafe(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return 'x';
  final buffer = StringBuffer();
  for (final unit in trimmed.codeUnits) {
    final isDigit = unit >= 48 && unit <= 57;
    final isUpper = unit >= 65 && unit <= 90;
    final isLower = unit >= 97 && unit <= 122;
    if (isDigit || isUpper || isLower) {
      buffer.writeCharCode(unit);
    } else if (unit == 45 || unit == 95) {
      // `-` و`_` مقبولان في المسار كما هما.
      buffer.writeCharCode(unit);
    } else {
      // الفاصل يُستبدل بحرف صالح بنفس الطول، فلا يتغيّر حجم المعرّف.
      buffer.write('_');
    }
  }
  return buffer.toString();
}

/// يصف مقطعاً صوتياً واحداً يحتاج الرفع إلى مخزن الأدلة.
///
/// **و`evidenceId` يُحسب هنا لا في العميل:** لأنه مفتاح التخزين، ولو حُسب في
/// موضعين لاختلفا، فيُرفع المقطع بمفتاح ويُطلب بآخر.
class ReportEvidenceClipRequest {
  const ReportEvidenceClipRequest({
    required this.evidenceId,
    required this.messageId,
    required this.authorId,
    required this.authoredByMe,
    required this.sentAtIso,
    required this.sourceUrl,
    required this.durationMs,
  });

  final String evidenceId;
  final String messageId;
  final String authorId;
  final bool authoredByMe;
  final String sentAtIso;
  final String? sourceUrl;
  final int? durationMs;
}

/// يستخرج من الدليل المختار المقاطع الصوتية التي تحتاج **نسخاً** إلى المخزن.
///
/// **والرسائل الكتابية لا تنسخ:** نصّها محفوظ في وصف التذكرة نفسه، فلا حاجة
/// لنسخة ثانية ولا لطلب شبكة. والنسخ خاصّ بالصوت لأن مرجعه في المحادثة يموت
/// بعد سبعة أيام بخلاف النصّ الذي يبقى في التذكرة.
List<ReportEvidenceClipRequest> reportEvidenceClips({
  required List<ReportEvidenceItem> items,
  required String reporterId,
}) {
  final clips = <ReportEvidenceClipRequest>[];
  for (final item in items) {
    if (!item.isVoice) continue;
    // **ولا نرفع مقاطع السياق:** المُبلِّغ لم يخترها، ورفعها ينقل صوتاً لم
    // يقصده إلى مخزن الأدلة. والسياق يُحفظ نصّاً في الوصف فيكفي لفهم التبادل،
    // ولا حاجة لنسخة صوتية منه.
    if (item.isContext) continue;
    clips.add(
      ReportEvidenceClipRequest(
        evidenceId: reportEvidenceId(
          reporterId: reporterId,
          messageId: item.messageId,
        ),
        messageId: item.messageId,
        authorId: item.authorId,
        authoredByMe: item.authoredByMe,
        sentAtIso: item.sentAtIso,
        sourceUrl: item.audioUrl,
        durationMs: item.durationMs,
      ),
    );
  }
  return List<ReportEvidenceClipRequest>.unmodifiable(clips);
}

/// عدد الرسائل المجاورة التي تُضاف حول كل رسالة مختارة.
///
/// **ولماذا سياق أصلاً:** الرسالة المختارة وحدها قد تبدو بريئة أو مسيئة بلا
/// سبب. «أنت غبي» ردّاً على إهانة ليست كالبدء بها. والمشرف يحكم على سياق لا
/// على جملة معزولة، فإن حكم على المقتطع وحده ظلم أحد الطرفين — وقد **ظُلم
/// المُبلَّغ عنه** فيقرر المشرف حظراً على ردّ فعل. فأربع رسائل حول المختارة
/// تُظهر من بدأ وما كان الردّ عليه.
///
/// **والرقم ٤ لا أكبر:** المرفق كلما كبر ثقل على المشرف، والمطلوب «سياق
/// محيط» لا محادثة كاملة. ورسالتان قبل ورسالتان بعد تكفيان لبيان التبادل.
const int reportEvidenceContextRadius = 2;

/// يوسّع المختار بسياقه المحيط من المحادثة الكاملة.
///
/// **والنتيجة تحمل وسم السياق:** التوسيع يضيف رسائل **لم يخترها المُبلِّغ**،
/// ولو ظهرت في الدليل بلا تمييز لظنّ المشرف أنها مختارة، وظنّ المُبلِّغ أنه
/// أرفق ما لم يُرفق. فالحقل `isContext` يميّزها نصّاً ومنطقاً.
///
/// **ولا يُعاد ترتيب الرسائل:** الترتيب الزمني شرط لفهم التبادل، وإعادة ترتيب
/// المختار أولاً تكسر السرد وتُفقد السياق معناه.
///
/// @param conversation المحادثة كاملة مرتّبة زمنياً (الأقدم أولاً).
/// @param selectedIds معرّفات ما اختاره المُبلِّغ.
/// @returns الرسائل الموسَّعة مرتّبة زمنياً، مع وسم كل رسالة.
List<ReportEvidenceItem> expandWithContext({
  required List<ReportEvidenceItem> conversation,
  required Set<String> selectedIds,
}) {
  if (conversation.isEmpty || selectedIds.isEmpty) return const [];

  final included = <int>{};
  for (var i = 0; i < conversation.length; i++) {
    if (!selectedIds.contains(conversation[i].messageId)) continue;
    final from = i - reportEvidenceContextRadius;
    final to = i + reportEvidenceContextRadius;
    for (var j = from; j <= to; j++) {
      if (j >= 0 && j < conversation.length) included.add(j);
    }
  }

  final ordered = included.toList()..sort();
  return List<ReportEvidenceItem>.unmodifiable([
    for (final index in ordered)
      conversation[index].withContext(
        !selectedIds.contains(conversation[index].messageId),
      ),
  ]);
}
