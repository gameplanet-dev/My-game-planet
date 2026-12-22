import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/firebase/firebase_runtime.dart';
import '../../../core/notifications/gameplanet_notification_service.dart';
import '../../../shared/models/support_ticket.dart';
import 'report_evidence_client.dart';

final supportTicketRepositoryProvider = Provider<SupportTicketRepository>((ref) {
  return ref.watch(firebaseRuntimeProvider).isReady
      ? FirestoreSupportTicketRepository(
          FirebaseFirestore.instance,
          NotificationTriggerClient(),
          // **الحذف يحتاج طريقاً إلى مخزن الأدلة:** التذكرة تحمل معرّفات مقاطع
          // رُفعت إلى مخزن مستقل، وحذف الوثيقة وحدها يتركها بلا سند. فالحذف
          // هنا يُنظّفها — انظر `deleteTicket`.
          //
          // **ومن المزوّد لا من `new`:** كان يُنشأ عميل ثانٍ هنا بلا مالك
          // يُغلقه، فصار في التطبيق عميلان: أحدهما مُدار والآخر يتسرّب —
          // والثاني هو المستعمل فعلاً عند حذف تذكرة. والمزوّد الواحد يعني
          // عميلاً واحداً وإغلاقاً واحداً.
          evidenceDeleter: ref.watch(reportEvidenceClientProvider),
        )
      : InMemorySupportTicketRepository();
});

final userSupportTicketsProvider = StreamProvider.autoDispose
    .family<List<SupportTicket>, String>(
      (ref, ownerId) => ref
          .watch(supportTicketRepositoryProvider)
          .watchUserTickets(ownerId),
    );

final supportTicketProvider = StreamProvider.autoDispose
    .family<SupportTicket?, ({String ticketId, String ownerId})>(
      (ref, key) => ref
          .watch(supportTicketRepositoryProvider)
          .watchTicket(ticketId: key.ticketId, ownerId: key.ownerId),
    );

final allSupportTicketsProvider =
    StreamProvider.autoDispose<List<SupportTicket>>((ref) {
  return ref.watch(supportTicketRepositoryProvider).watchAllTickets();
});

abstract interface class SupportTicketRepository {
  Stream<List<SupportTicket>> watchAllTickets();
  Future<void> updateTicketStatusAndReply(String ticketId, SupportTicketStatus status, String adminReply);
  Stream<List<SupportTicket>> watchUserTickets(String ownerId);
  Stream<SupportTicket?> watchTicket({
    required String ticketId,
    required String ownerId,
  });
  Future<void> create(SupportTicket ticket);

  /// يحذف التذكرة **ومقاطع دليلها** معاً.
  ///
  /// **ولماذا `int` لا `void`:** التنظيف قد يفشل جزئياً (شبكة، أو مقطع حُذف
  /// من مكان آخر). والابتلاع الصامت يعني أن المستخدم يظنّ بلاغه انتهى بينما
  /// مقطع من محادثة خاصة ما زال على الخادم — وهذا بالضبط ما لا يجوز أن يبقى
  /// مجهولاً في ميزة تحذف بيانات. فالقيمة المُعادة عدد المقاطع التي **تعذّر**
  /// تنظيفها، وصفرها هو النجاح الكامل.
  Future<int> deleteTicket(String ticketId);
}

class FirestoreSupportTicketRepository implements SupportTicketRepository {
  FirestoreSupportTicketRepository(
    this._firestore,
    this._notificationTrigger, {
    this.evidenceDeleter,
  });

  final FirebaseFirestore _firestore;

  /// يُنبّه صاحب التذكرة عند ردّ الإدارة. والاسم يبدأ بـ`_` لأنه تفصيل داخلي،
  /// لكنه يُمرَّر من الخارج (حقن التبعية) ليُستبدل في الاختبار.
  final NotificationTriggerClient _notificationTrigger;

  /// مخزن الأدلة — `null` يعني «لا مخزن مضبوط»، فيُتجاوز التنظيف بلا فشل.
  ///
  /// **عام لا خاص (`_`) لسبب لغوي:** `prefer_initializing_formals` يطلب
  /// `this._evidenceDeleter`، وهو غير جائز: الوسائط المسمّاة لا تبدأ بشرطة
  /// سفلية في Dart. فإمّا حقل عام بهذا الاسم، أو تعليق يتجاهل القاعدة.
  /// والعام هنا غير ضار: الكائن نفسه هو التفصيل، وحقله المُحقَن جزء من عقده.
  final ReportEvidenceDeleter? evidenceDeleter;

  CollectionReference<Map<String, dynamic>> get _tickets =>
      _firestore.collection('supportTickets');

  @override
  Stream<List<SupportTicket>> watchAllTickets() {
    // **`orderBy` في الاستعلام لا في الذاكرة.** كان الاستعلام يجلب كل التذاكر
    // ثم يرتّبها العميل. وهذا يعمل ويصير عطلاً: مع نموّ عدد التذاكر تُقرأ
    // كلها في كل تغيير، ويُعاد الترتيب في كل جهاز مسؤول. والترتيب على الخادم
    // مع حدّ أعلى يجعل الكلفة ثابتة.
    //
    // **والحدّ ٢٠٠:** ما يهمّ المسؤول هو الأحدث (شكوى اليوم)، والأقدم منها
    // يُبحث عنه لا يُتصفَّح. والترتيب هنا مطابق للترتيب المحلي أدناه، فلا
    // يتغيّر شكل القائمة.
    return _tickets
        .orderBy('createdAt', descending: true)
        .limit(_allTicketsLimit)
        .snapshots()
        .map((snapshot) {
      final tickets = snapshot.docs.map(_fromDocument).toList();
      tickets.sort((first, second) => second.createdAt.compareTo(first.createdAt));
      return tickets;
    });
  }

  /// سقف التذاكر المعروضة في مركز الإدارة.
  static const int _allTicketsLimit = 200;

  @override
  Future<void> updateTicketStatusAndReply(String ticketId, SupportTicketStatus status, String adminReply) async {
    await _tickets.doc(ticketId).update({
      'status': status.name,
      'adminReply': adminReply,
      'updatedAt': FieldValue.serverTimestamp(),
    });
    // ── الإشعار **بعد** نجاح الكتابة، وبنوع غير حاجب ──────────────────────
    //
    // **الترتيب مقصود:** لو أُشعِر قبل الحفظ لاستطاع اللاعب أن يفتح التذكرة
    // فلا يجد الرد (سباق بين الإشعار والكتابة). فالحفظ أولاً، ثم الإشعار.
    //
    // **و`unawaited` مقصودة أيضاً:** الرد **محفوظ بالفعل** في هذه النقطة.
    // ولو انتظرنا الإشعار ثم فشل (شبكة، خدمة إشعارات معطّلة) لَرجع استثناء
    // إلى الشاشة فتقول «تعذر حفظ التغييرات» — **وهي كاذبة**، الرد محفوظ.
    // إفشال عملية نجحت أسوأ من إسقاط إشعار؛ ولذلك لا ننتظر ولا نُمرّر الخطأ.
    //
    // **ولا نُشعِر بردّ فارغ:** قد يُحفظ الحقل فارغاً عند تغيير الحالة وحدها،
    // وإشعار اللاعب بأن «الإدارة ردّت» بلا رد كذبة تُفقد الثقة في كل إشعار
    // تالٍ. والخادم يرفض الفارغ أيضاً (تأكيد مزدوج مقصود: العميل يقلّل
    // النداءات، والخادم يحمي من عميل مُعدَّل).
    if (adminReply.trim().isNotEmpty) {
      unawaited(
        _notificationTrigger
            .trigger(
              type: 'ticketReply',
              parentId: ticketId,
              documentId: ticketId,
            )
            .catchError((_) {}),
      );
    }
  }

  @override
  Stream<List<SupportTicket>> watchUserTickets(String ownerId) {
    return _tickets.where('ownerId', isEqualTo: ownerId).snapshots().map((snapshot) {
      final tickets = snapshot.docs.map(_fromDocument).toList(growable: false);
      tickets.sort((first, second) => second.createdAt.compareTo(first.createdAt));
      return tickets;
    });
  }

  @override
  Stream<SupportTicket?> watchTicket({
    required String ticketId,
    required String ownerId,
  }) {
    return _tickets.doc(ticketId).snapshots().map((snapshot) {
      if (!snapshot.exists) {
        return null;
      }
      final ticket = _fromDocument(snapshot);
      return ticket.ownerId == ownerId ? ticket : null;
    });
  }

  @override
  Future<void> create(SupportTicket ticket) async {
    final subject = ticket.subject.trim();
    final description = ticket.description.trim();
    // **الحدود من النموذج لا من هنا.** كان هنا 5..2000، والخادم يطلب 20..1500:
    // فوصف من ١٠ أحرف كان يُحفظ ثم يرفضه الخادم فتبقى تذكرة بلا بريد.
    SupportTicket.validateOrThrow(subject: subject, description: description);
    var email = ticket.email.trim().toLowerCase();
    if (email.isEmpty || !email.contains('@')) {
      final authEmail = FirebaseAuth.instance.currentUser?.email?.trim().toLowerCase() ?? '';
      if (authEmail.isNotEmpty && authEmail.contains('@')) {
        email = authEmail;
      } else {
        throw StateError('البريد الإلكتروني غير صالح أو غير مرتبط بالحساب.');
      }
    }
    return _tickets.doc(ticket.id).set({
      'ownerId': ticket.ownerId,
      'type': ticket.type.name,
      'subject': subject,
      'description': description,
      'email': email,
      'status': ticket.status.name,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      // **الأدلة تُحفظ مع التذكرة في الكتابة نفسها:** لو كتبنا التذكرة ثم
      // أضفنا الأدلة في تحديث ثانٍ لَبقي بينهما فراغ يمكن أن تفشل فيه الثانية
      // فيصل بلاغ بوصف بلا دليل، والمشرف يظن الدليل ضاع. كتابة واحدة إما
      // تنجح كلها أو تفشل كلها.
      //
      // ولا نكتب الحقلين إن كانا فارغين: تذكرة اقتراح لا دليل لها ولا مُبلَّغ
      // عنه، وحقل فارغ زائد يُوسّع شكل الوثيقة بلا داع.
      if (ticket.evidenceIds.isNotEmpty) 'evidenceIds': ticket.evidenceIds,
      if (ticket.reportedUserId != null)
        'reportedUserId': ticket.reportedUserId,
    });
  }

  @override
  Future<int> deleteTicket(String ticketId) async {
    // **القراءة قبل الحذف، والترتيب مقصود:** معرّفات الأدلة تعيش في وثيقة
    // التذكرة. فلو حذفنا الوثيقة أولاً لما بقي ما يدلّ على مقاطعها، ولبقيت في
    // المخزن أبداً بلا سند يشير إليها — وهي الحالة التي أُغلقت هنا.
    var evidenceIds = const <String>[];
    try {
      final snapshot = await _tickets.doc(ticketId).get();
      if (snapshot.exists) {
        evidenceIds = _fromDocument(snapshot).evidenceIds;
      }
    } catch (_) {
      // تعذّرت القراءة (شبكة) — نمضي في حذف الوثيقة، فطلب المستخدم حذف
      // بياناته لا يجوز أن يتوقف على قراءة تعريفية. والأدلة تبقى بلا حذف
      // وتُحتسب فشلاً، فلا نكذب بقول «نُظِّف كل شيء».
    }
    await _tickets.doc(ticketId).delete();
    return _deleteEvidence(evidenceIds);
  }

  /// يحذف المقاطع واحداً واحداً ويُعيد عدد ما تعذّر.
  ///
  /// **ولا يُفشل الحذف عند فشل مقطع:** المستخدم طلب حذف تذكرته، وفشل تنظيف
  /// نسخة صوتية سبب لإبلاغه لا لمنعه. والمحصّلة تُعاد ليُعلنها المستدعي.
  Future<int> _deleteEvidence(List<String> ids) async {
    final deleter = evidenceDeleter;
    if (deleter == null || ids.isEmpty) return 0;
    var failed = 0;
    for (final id in ids) {
      try {
        final ok = await deleter.deleteEvidence(id);
        if (!ok) failed++;
      } catch (_) {
        failed++;
      }
    }
    return failed;
  }

  SupportTicket _fromDocument(DocumentSnapshot<Map<String, dynamic>> document) {
    return SupportTicket.fromData(
      id: document.id,
      data: document.data() ?? const <String, dynamic>{},
    );
  }
}

class InMemorySupportTicketRepository implements SupportTicketRepository {
  InMemorySupportTicketRepository({this.evidenceDeleter});

  final _tickets = <SupportTicket>[];
  final _changes = StreamController<void>.broadcast();

  /// مخزن الأدلة — يُحقَن في الاختبار للتأكد من تنظيف المقاطع عند الحذف.
  final ReportEvidenceDeleter? evidenceDeleter;

  @override
  Future<void> create(SupportTicket ticket) async {
    final subject = ticket.subject.trim();
    final description = ticket.description.trim();
    // **كان هنا 15 و100..300 — أرقام لا وجود لها في الإنتاج إطلاقاً.**
    // فكان كل اختبار يجري في هذا الوضع يختبر قواعد غير حقيقية: يقبل ما يرفضه
    // الخادم ويرفض ما يقبله. والآن الحدود هي حدود النموذج نفسها.
    SupportTicket.validateOrThrow(subject: subject, description: description);
    final sanitized = SupportTicket(
      id: ticket.id,
      ownerId: ticket.ownerId,
      type: ticket.type,
      subject: subject,
      description: description,
      email: ticket.email.trim().toLowerCase(),
      status: ticket.status,
      createdAt: ticket.createdAt,
      updatedAt: ticket.updatedAt,
      // **يجب نقلهما هنا:** هذا الموضع يعيد بناء التذكرة كلها، فحقل لم
      // يُذكر يسقط بصمت. وقد كان ذلك يخفي الأدلة في الوضع بلا Firebase
      // فيبدو الاختبار ناجحاً والميزة معطّلة.
      evidenceIds: ticket.evidenceIds,
      reportedUserId: ticket.reportedUserId,
    );
    _tickets.removeWhere((current) => current.id == ticket.id);
    _tickets.add(sanitized);
    _changes.add(null);
  }

  @override
  Stream<SupportTicket?> watchTicket({
    required String ticketId,
    required String ownerId,
  }) async* {
    SupportTicket? current() {
      for (final ticket in _tickets) {
        if (ticket.id == ticketId && ticket.ownerId == ownerId) {
          return ticket;
        }
      }
      return null;
    }

    yield current();
    yield* _changes.stream.map((_) => current());
  }

  @override
  Stream<List<SupportTicket>> watchAllTickets() async* {
    List<SupportTicket> current() {
      final tickets = List<SupportTicket>.from(_tickets);
      tickets.sort((first, second) => second.createdAt.compareTo(first.createdAt));
      return List.unmodifiable(tickets);
    }

    yield current();
    yield* _changes.stream.map((_) => current());
  }

  @override
  Future<void> updateTicketStatusAndReply(String ticketId, SupportTicketStatus status, String adminReply) async {
    final index = _tickets.indexWhere((ticket) => ticket.id == ticketId);
    if (index >= 0) {
      final ticket = _tickets[index];
      _tickets[index] = ticket.copyWith(
        status: status,
        adminReply: adminReply,
        
      );
      _changes.add(null);
    }
  }
  
  @override
  Future<int> deleteTicket(String ticketId) async {
    final index = _tickets.indexWhere((ticket) => ticket.id == ticketId);
    final evidenceIds =
        index >= 0 ? _tickets[index].evidenceIds : const <String>[];
    _tickets.removeWhere((ticket) => ticket.id == ticketId);
    _changes.add(null);
    final deleter = evidenceDeleter;
    if (deleter == null || evidenceIds.isEmpty) return 0;
    var failed = 0;
    for (final id in evidenceIds) {
      try {
        if (!await deleter.deleteEvidence(id)) failed++;
      } catch (_) {
        failed++;
      }
    }
    return failed;
  }

  @override
  Stream<List<SupportTicket>> watchUserTickets(String ownerId) async* {
    List<SupportTicket> current() {
      final tickets = _tickets.where((ticket) => ticket.ownerId == ownerId).toList();
      tickets.sort((first, second) => second.createdAt.compareTo(first.createdAt));
      return List.unmodifiable(tickets);
    }

    yield current();
    yield* _changes.stream.map((_) => current());
  }
}
