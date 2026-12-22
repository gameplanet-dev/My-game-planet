/// نموذج حدث سجل الغرفة — **مصدر واحد للحقيقة**.
///
/// القرارات الخالصة (التصنيف والترتيب والسقف والوقت النسبي) في
/// `lib/src/core/rooms/room_log_logic.dart` لأنها لا تحتاج Flutter وتُختبَر
/// بـ`dart run`. وهنا **الشكل فقط**: كيف يُقرأ من Firestore ويُكتب إليه.
///
/// **ولماذا لا يُخزَّن الاسم المعروض وحده:** الأسماء تتغير. لو جمّدنا الاسم
/// لظهر العضو الذي غيّر اسمه باسمه القديم في كل السجل — خطأ يبدو صحيحاً فلا
/// يُلاحَظ. فنُخزّن المعرّف **مرجعاً** والاسم **احتياطاً** (لمن غادر فحُذفت
/// وثيقته)، والعرض يُحلّ من قائمة الأعضاء الحالية أولاً.
library;

import 'room_log_event_type.dart';

export 'room_log_event_type.dart';

class RoomLogEvent {
  const RoomLogEvent({
    required this.seq,
    required this.type,
    required this.actorId,
    required this.occurredAt,
    this.actorName = '',
    this.targetId = '',
    this.targetName = '',
    this.details = const {},
  });

  /// رقم تسلسلي **هو المرجع في الترتيب لا الوقت**.
  ///
  /// ساعات الأجهزة تنحرف: جهاز متأخر دقيقتين يجعل حدثاً لاحقاً يسبق سابقه،
  /// فيقرأ المستخدم «طُرد سعد» ثم «انضم سعد» فيظن أن الطرد لم يقع. والرقم
  /// التسلسلي لا ينحرف لأن مصدره وثيقة الغرفة نفسها.
  final int seq;

  final RoomLogEventType type;

  /// معرّف من **فعل** الفعل (المالك في الطرد، والمغادر في المغادرة).
  final String actorId;

  /// وقت الوقوع بتوقيت UTC، ويُعرض بتوقيت جهاز القارئ.
  final DateTime occurredAt;

  /// اسم الفاعل **وقت الحدث** — احتياطي لمن غادر وحُذفت وثيقته.
  final String actorName;

  /// معرّف من وقع عليه الفعل، وفارغ إن لم يكن هناك هدف.
  final String targetId;

  /// اسم الهدف **وقت الحدث** — احتياطي كسابقه.
  final String targetName;

  /// تفاصيل حرّة قيمها نصوص دائماً.
  final Map<String, String> details;

  /// **الاسم يُحلّ لحظة الرسم لا يُجمَّد.** الأولوية: الاسم الحالي من
  /// [names]، ثم المخزَّن في الحدث. والاسم الفارغ في [names] لا يطمس
  /// المخزَّن: العضو قد يبدو بلا اسم لحظة تحديث وثيقته.
  ///
  /// **والاحتياطي لا يتوقف عند حقل الفاعل.** بعض الأحداث تُكتب بمعرّف الفاعل
  /// وحده واسمه في `targetName` أو في `details['name']` (المغادرة، ونداء
  /// الاتصال من الخادم). والرجوع بالفراغ هنا لا يُقرأ فراغاً في الشاشة:
  /// يُقرأ «أحدهم» — أي أن الاسم كان مكتوباً في الحدث وأُهدر.
  String nameFor(String userId, Map<String, String> names) {
    if (userId.isEmpty) return '';
    final resolved = names[userId]?.trim() ?? '';
    if (resolved.isNotEmpty) return resolved;
    final stored = _storedNameFor(userId);
    if (stored.isNotEmpty) return stored;
    return details['name']?.trim() ?? '';
  }

  /// الاسم المخزَّن وقت الحدث — بلا شبكة ولا خريطة أسماء.
  String _storedNameFor(String userId) {
    if (userId == actorId) {
      final actorStored = actorName.trim();
      if (actorStored.isNotEmpty) return actorStored;
      // الهدف الفارغ هو الإشارة: الحدث لا يعرف إلا طرفاً واحداً، فاسمه
      // المحفوظ في `targetName` هو اسم الفاعل نفسه.
      if (targetId.isEmpty) return targetName.trim();
      return '';
    }
    if (userId == targetId) return targetName.trim();
    return '';
  }

  /// مفتاح السبب (مثل `connectionLost`) أو نص فارغ.
  ///
  /// **يُترجَم في الشاشة لا هنا:** هذا النموذج بلا لغة. الشاشة تمرّره إلى قالب
  /// الترجمة فتُنطَق الجملة بلغة **المستمع** لا بلغة الكاتب.
  String get reasonKey => details['reason']?.trim() ?? '';

  Map<String, dynamic> toData() => {
    'seq': seq,
    'type': type.name,
    'actorId': actorId,
    'actorName': actorName,
    'targetId': targetId,
    'targetName': targetName,
    'occurredAt': occurredAt.toUtc().toIso8601String(),
    'details': details,
  };

  factory RoomLogEvent.fromData(Map<String, dynamic> data) {
    String text(dynamic value, [String fallback = '']) =>
        value is String && value.trim().isNotEmpty ? value.trim() : fallback;

    final type = roomLogEventTypeFromName(text(data['type']));

    final rawDetails = data['details'];
    final details = <String, String>{};
    if (rawDetails is Map) {
      for (final entry in rawDetails.entries) {
        details['${entry.key}'] = '${entry.value}';
      }
    }

    return RoomLogEvent(
      seq: (data['seq'] as num?)?.toInt() ?? 0,
      type: type,
      actorId: text(data['actorId']),
      actorName: text(data['actorName']),
      targetId: text(data['targetId']),
      targetName: text(data['targetName']),
      occurredAt: () {
        final raw = data['occurredAt'];
        if (raw is DateTime) return raw.toUtc();
        if (raw != null && raw.runtimeType.toString().contains('Timestamp')) {
          try {
            return (raw as dynamic).toDate().toUtc() as DateTime;
          } catch (_) {}
        }
        return DateTime.tryParse(text(raw))?.toUtc() ??
            DateTime.fromMillisecondsSinceEpoch(0, isUtc: true);
      }(),
      details: details,
    );
  }

  RoomLogEvent copyWith({int? seq, Map<String, String>? details}) =>
      RoomLogEvent(
        seq: seq ?? this.seq,
        type: type,
        actorId: actorId,
        occurredAt: occurredAt,
        actorName: actorName,
        targetId: targetId,
        targetName: targetName,
        details: details ?? this.details,
      );
}
