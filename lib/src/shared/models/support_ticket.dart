import 'package:cloud_firestore/cloud_firestore.dart';

enum SupportTicketType { suggestion, appProblem, accountProblem }

enum SupportTicketStatus { underReview, resolved }

class SupportTicket {
  const SupportTicket({
    required this.id,
    required this.ownerId,
    required this.type,
    required this.subject,
    required this.description,
    required this.email,
    required this.status,
    this.adminReply,
    required this.createdAt,
    required this.updatedAt,
    this.evidenceIds = const <String>[],
    this.reportedUserId,
  });

  final String id;
  final String ownerId;
  final SupportTicketType type;
  final String subject;
  final String description;
  final String email;
  final SupportTicketStatus status;
  final String? adminReply;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// معرّفات مقاطع الدليل المحفوظة في مخزن الأدلة.
  ///
  /// **ولماذا المعرّفات لا الروابط:** الرابط يُبنى من المعرّف، لكن المعرّف هو
  /// الأصل. ولو حفظنا الرابط وحده ثم غيّرنا نطاق الخادم يوماً لبقي في القاعدة
  /// رابط ميت لا يُصلَح. أما المعرّف فيُعاد بناء رابطه في أي وقت.
  final List<String> evidenceIds;

  /// معرّف المستخدم المُبلَّغ عنه — يُحفظ ليُعرف من البلاغ عنه بمعرّف لا باسم.
  final String? reportedUserId;

  /// ── حدود التذكرة: **مصدر واحد للحقيقة** ─────────────────────────────
  ///
  /// **المشكلة التي أُغلقت هنا:** كانت الحدود مكتوبة بيد في خمسة مواضع
  /// وتتناقض: نموذج التذكرة 1..80 و20..1500، ومستودع Firestore 1..80
  /// و**5..2000**، ومستودع الذاكرة **1..15** و**100..300**، وشاشة الإنشاء
  /// **10**..1500، و`firestore.rules` 0..100 و**5..2000**، والخادم 1..80
  /// و**20..1500**.
  ///
  /// **والتناقض لم يكن شكلياً:** وصف من ١٠ أحرف كان يمرّ من الشاشة ويُحفظ في
  /// Firestore (القاعدة تقبل ٥)، ثم يرفضه الخادم (يطلب ٢٠) — فتُحفظ تذكرة
  /// بلا بريد، ويظن المستخدم أنه أرسل. ووصف من ١٨٠٠ حرف كان يمرّ من الشاشة
  /// ويُحفظ، ثم يرفضه الخادم أيضاً. واختبارات الوضع بلا Firebase كانت تنجح
  /// بحدود ١٠٠..٣٠٠ التي لا وجود لها في الإنتاج أصلاً.
  ///
  /// **فالقاعدة الآن:** هذه الثوابت هي المرجع، وكل موضع آخر يستوردها ولا
  /// يكتب رقماً بيده. والخادم والقواعد يطابقانها (وإن كانا يكرّران الرقم
  /// نصّاً لأن Firestore Rules وJavaScript لا تستوردان Dart — لكن الرقم واحد
  /// ومُثبَّت باختبار).
  static const int subjectMin = 1;
  static const int subjectMax = 80;
  static const int descriptionMin = 20;
  static const int descriptionMax = 1500;

  /// حدود أضيق لمسار **البلاغ** عن مستخدم (يُفتح من الملف الشخصي بدليل).
  ///
  /// **وليست تناقضاً مع الحدود أعلاه بل تضييقاً مقصوداً:** البلاغ يُقرأ في
  /// سياق إشرافي ويُتّخذ فيه إجراء على حساب، فطُلب أن يكون مركّزاً. وهي
  /// **داخل** حدود التذكرة دائماً، وإلا صار البلاغ مستحيلاً: يمرّ من الشاشة
  /// ويرفضه الخادم. والعلاقة مثبَّتة في `reportLimitsFitWithinTicketLimits`
  /// وفي اختبار صريح.
  static const int reportSubjectMin = 10;
  static const int reportSubjectMax = 30;
  static const int reportDescriptionMin = 50;
  static const int reportDescriptionMax = 300;

  /// هل حدود البلاغ محتواة في حدود التذكرة؟ لو صارت `false` يوماً فمعناه أن
  /// أحد الرقمين عُدِّل وحده — وهذا بالضبط العطل الذي أُغلق هنا.
  static bool get reportLimitsFitWithinTicketLimits =>
      reportSubjectMin >= subjectMin &&
      reportSubjectMax <= subjectMax &&
      reportDescriptionMin >= descriptionMin &&
      reportDescriptionMax <= descriptionMax;

  /// يقطع نصاً عند عدد **نقاط ترميز** لا عند عدد وحدات UTF-16.
  ///
  /// **والفرق ليس نظرياً:** `substring(0, 1500)` يعدّ وحدات UTF-16، والرمز
  /// التعبيري (emoji) يشغل وحدتين. فالقصّ عند ١٥٠٠ قد يقع في منتصف رمز
  /// فينتج نصف رمز مشوّه في القاعدة، ويظهر مربّعاً فارغاً في الشاشة.
  static String _clipRunes(String value, int max) {
    final runes = value.runes;
    if (runes.length <= max) return value;
    return String.fromCharCodes(runes.take(max));
  }

  static void validateOrThrow({required String subject, required String description}) {
    final s = subject.trim();
    final subjectLength = s.runes.length;
    if (subjectLength < subjectMin || subjectLength > subjectMax) {
      throw StateError('عنوان التذكرة يجب أن يكون بين $subjectMin و $subjectMax حرفاً.');
    }
    final d = description.trim();
    final descriptionLength = d.runes.length;
    if (descriptionLength < descriptionMin || descriptionLength > descriptionMax) {
      throw StateError(
        'وصف التذكرة يجب أن يكون بين $descriptionMin و $descriptionMax حرفاً.',
      );
    }
  }

  factory SupportTicket.fromData({
    required String id,
    required Map<String, dynamic> data,
  }) {
    String s(dynamic v, String fallback) => v is String && v.trim().isNotEmpty ? v.trim() : fallback;

    DateTime parseDate(dynamic v) {
      if (v is Timestamp) return v.toDate().toUtc();
      if (v is DateTime) return v.toUtc();
      if (v is String) return DateTime.tryParse(v)?.toUtc() ?? DateTime.now().toUtc();
      return DateTime.now().toUtc();
    }

    final rawSubject = data['subject'];
    String subject = s(rawSubject, '');
    subject = _clipRunes(subject, subjectMax);

    final rawDesc = data['description'];
    String desc = rawDesc is String ? rawDesc.trim() : '';
    desc = _clipRunes(desc, descriptionMax);

    final rawType = data['type'] as String?;
    final type = SupportTicketType.values.firstWhere(
      (e) => e.name == rawType,
      orElse: () => SupportTicketType.appProblem,
    );
    final rawStatus = data['status'] as String?;
    final status = SupportTicketStatus.values.firstWhere((e) => e.name == rawStatus, orElse: () => SupportTicketStatus.underReview);

    // **التنقية ضرورية لا تجميلية:** القاعدة تسمح بمصفوفة نصوص، لكن قد تحمل
    // عنصراً فارغاً أو مكرّراً، ومفتاح فارغ في المخزن يُنتج رابطاً لا يعمل.
    final rawEvidence = data['evidenceIds'];
    final evidenceIds = <String>[];
    if (rawEvidence is List) {
      for (final entry in rawEvidence) {
        if (entry is! String) continue;
        final value = entry.trim();
        if (value.isEmpty || evidenceIds.contains(value)) continue;
        evidenceIds.add(value);
      }
    }

    final rawReported = data['reportedUserId'];
    final reportedUserId =
        rawReported is String && rawReported.trim().isNotEmpty
            ? rawReported.trim()
            : null;

    return SupportTicket(
      id: id.trim().isNotEmpty ? id.trim() : s(data['id'], ''),
      ownerId: s(data['ownerId'], ''),
      type: type,
      subject: subject,
      description: desc,
      email: s(data['email'], '').toLowerCase(),
      status: status,
      adminReply: data['adminReply'] as String?,
      createdAt: parseDate(data['createdAt']),
      updatedAt: parseDate(data['updatedAt'] ?? data['createdAt']),
      evidenceIds: List<String>.unmodifiable(evidenceIds),
      reportedUserId: reportedUserId,
    );
  }

  Map<String, dynamic> toData() {
    validateOrThrow(subject: subject, description: description);
    return {
      'ownerId': ownerId,
      'type': type.name,
      'subject': _clipRunes(subject.trim(), subjectMax),
      'description': _clipRunes(description.trim(), descriptionMax),
      'email': email.trim().toLowerCase(),
      'status': status.name,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  SupportTicket copyWith({
    SupportTicketType? type,
    String? subject,
    String? description,
    SupportTicketStatus? status,
    String? adminReply,
  }) =>
      SupportTicket(
        id: id,
        ownerId: ownerId,
        type: type ?? this.type,
        subject: subject ?? this.subject,
        description: description ?? this.description,
        email: email,
        status: status ?? this.status,
        adminReply: adminReply ?? this.adminReply,
        createdAt: createdAt,
        updatedAt: DateTime.now().toUtc(),
        evidenceIds: evidenceIds,
        reportedUserId: reportedUserId,
      );
}
