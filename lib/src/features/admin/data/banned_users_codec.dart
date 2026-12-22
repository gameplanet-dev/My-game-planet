import 'dart:convert';

/// سجلّ محظور واحد: **المعرّف حقيقة، والاسم لافتة مخبَّأة**.
///
/// المحظور **غير متصل** (حسابه معطَّل في Auth) فلا يظهر في دليل المتصلين، فلو
/// خزّنّا المعرّفات وحدها لما أمكن عرض اسم. ولذلك يُخزَّن الاسم معه ويُعرض.
///
/// **وهذا الملف بلا أي استيراد Flutter عمداً:** فيبقى منطق الترميز قابلاً
/// للتشغيل والاختبار بـ`dart run` وحدها، بلا محرّك واجهة ولا Firebase.
class BannedUserRecord {
  const BannedUserRecord({required this.id, required this.displayName});

  final String id;
  final String displayName;

  Map<String, dynamic> toJson() => {'id': id, 'name': displayName};

  /// يُعيد `null` للمدخل غير الصالح بدل أن يرمي: مدخل تالف واحد لا يجوز أن
  /// يُسقط السجلّ كله.
  static BannedUserRecord? fromJson(Object? value) {
    if (value is! Map) {
      return null;
    }
    final rawId = value['id'];
    if (rawId is! String) {
      return null;
    }
    final id = rawId.trim();
    if (id.isEmpty) {
      return null;
    }
    final rawName = value['name'];
    final label = rawName is String ? rawName.trim() : '';
    return BannedUserRecord(
      id: id,
      displayName: label.isEmpty ? id : label,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BannedUserRecord && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'BannedUserRecord($id, $displayName)';
}

/// يقرأ السجلّ من نصّ JSON ومن معرّفات الإصدار السابق، ويُعيد قائمة نظيفة.
///
/// **ولا يُسقط مدخلٌ تالف السجلّ كله:** الأثر الأسوأ ليس تجاهل سطر، بل أن يفقد
/// مسؤولٌ قائمته كلها بسبب حرف واحد في نصّ مخزَّن. فكل مدخل يُفحص وحده.
///
/// والترتيب: مدخلات الإصدار الجديد أولاً، ثم معرّفات الإصدار السابق التي لم
/// تُذكر (ترقية بلا فقدان)، والتكرار يُسقط بالمعرّف.
List<BannedUserRecord> decodeBannedRecords({
  String? recordsJson,
  List<String>? legacyIds,
}) {
  final records = <BannedUserRecord>[];
  final seen = <String>{};

  if (recordsJson != null && recordsJson.trim().isNotEmpty) {
    try {
      final decoded = jsonDecode(recordsJson);
      if (decoded is List) {
        for (final entry in decoded) {
          final record = BannedUserRecord.fromJson(entry);
          if (record != null && seen.add(record.id)) {
            records.add(record);
          }
        }
      }
    } catch (_) {
      // نصّ تالف أو ليس JSON: نُكمل بالمعرّفات القديمة إن وُجدت.
    }
  }

  for (final raw in legacyIds ?? const <String>[]) {
    final id = raw.trim();
    if (id.isNotEmpty && seen.add(id)) {
      records.add(BannedUserRecord(id: id, displayName: id));
    }
  }

  return records;
}

String encodeBannedRecords(List<BannedUserRecord> records) =>
    jsonEncode(records.map((record) => record.toJson()).toList());
