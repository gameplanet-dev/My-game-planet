// عقد حدود التذكرة ودمج وصف البلاغ — **مُثبَّت على القياس لا على النية.**
//
// **القصة التي وُلد منها هذا الملف:** كانت حدود عنوان التذكرة ووصفها مكتوبة
// بيد في ستة مواضع وتتناقض:
//
//   | الموضع                  | العنوان | الوصف        |
//   |-------------------------|---------|--------------|
//   | `SupportTicket` (نموذج) | 1..80   | 20..1500     |
//   | مستودع Firestore        | 1..80   | **5..2000**  |
//   | مستودع الذاكرة          | 1..**15** | **100..300** |
//   | شاشة الإنشاء            | **10**..1500 | **10**..1500 |
//   | `firestore.rules`       | 0..100  | **5..2000**  |
//   | الخادم (Worker)         | 1..80   | 20..1500     |
//
// والأثر لم يكن شكلياً: وصف من ١٠ أحرف يمرّ من الشاشة، ويُحفظ في Firestore
// (القاعدة تقبل ٥)، ثم **يرفضه الخادم** (يطلب ٢٠) فلا يُرسل بريد — فتبقى
// تذكرة لا يعلم بها أحد ويظنّ صاحبها أنه أرسل. واختبارات الوضع بلا Firebase
// كانت تنجح بحدود ١٠٠..٣٠٠ التي لا وجود لها في الإنتاج إطلاقاً.
//
// **والدرس المنهجي:** الرقم المكرَّر نصّاً ينحرف. فلا يكفي أن نصحّحه اليوم؛
// يلزم اختبار يقرأ الملفات الثلاثة (Dart + Rules + Worker) ويقارنها، فيحمرّ
// حين يعبث أحدها وحده. وهذا ما يفعله هذا الملف.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:gameplanet/src/core/support/report_evidence_logic.dart';
import 'package:gameplanet/src/shared/models/support_ticket.dart';

/// يقرأ ملفاً من جذر المشروع (اختبارات `flutter test` تعمل من الجذر).
String _readProjectFile(String relativePath) {
  final file = File(relativePath);
  expect(
    file.existsSync(),
    isTrue,
    reason: 'الملف $relativePath غير موجود — تغيّر هيكل المشروع',
  );
  return file.readAsStringSync();
}

/// يستخرج أول مجموعة رقمية تطابق [pattern]، ويُفشل الاختبار إن لم يجد.
int _firstInt(String source, String pattern, String label) {
  final match = RegExp(pattern).firstMatch(source);
  expect(match, isNotNull, reason: 'لم يُعثر على $label — تغيّر نصّ المصدر');
  return int.parse(match!.group(1)!);
}

void main() {
  group('حدود التذكرة — مصدر واحد للحقيقة', () {
    test('حدود البلاغ محتواة في حدود التذكرة (وإلا صار البلاغ مستحيلاً)', () {
      // لو صار هذا خطأً فمعناه أن أحد الرقمين عُدِّل وحده: بلاغ يمرّ من
      // الشاشة ثم يرفضه الخادم — وهو بالضبط نمط العطل الذي أُغلق.
      expect(SupportTicket.reportLimitsFitWithinTicketLimits, isTrue);
      expect(SupportTicket.reportSubjectMin, greaterThanOrEqualTo(SupportTicket.subjectMin));
      expect(SupportTicket.reportSubjectMax, lessThanOrEqualTo(SupportTicket.subjectMax));
      expect(
        SupportTicket.reportDescriptionMin,
        greaterThanOrEqualTo(SupportTicket.descriptionMin),
      );
      expect(
        SupportTicket.reportDescriptionMax,
        lessThanOrEqualTo(SupportTicket.descriptionMax),
      );
    });

    test('القاعدة في `firestore.rules` تطابق النموذج (مع هامش وحدات العدّ)', () {
      final rules = _readProjectFile('firestore.rules');

      // **الحدّ الأدنى بالرقم نفسه لا مضروباً:** لو ضربناه لَرُفض نصّ صالح
      // قصير (٢٠ حرفاً عربياً = ٦٠ بايتاً > ٦٠ لو ضاعفنا). فالحدّ الأدنى في
      // أي وحدة عدّ يجب أن يبقى رقم النموذج.
      expect(
        _firstInt(
          rules,
          r'request\.resource\.data\.subject\.size\(\) >= (\d+)',
          'الحدّ الأدنى للعنوان في القواعد',
        ),
        SupportTicket.subjectMin,
      );
      expect(
        _firstInt(
          rules,
          r'request\.resource\.data\.description\.size\(\) >= (\d+)',
          'الحدّ الأدنى للوصف في القواعد',
        ),
        SupportTicket.descriptionMin,
      );

      // **والسقف مضروب في ٤ عن قصد:** الرمز التعبيري قد يُحسب حرفاً واحداً أو
      // وحدتَي UTF-16 أو ٤ بايتات حسب المحرّك. والقاعدة هنا **مانع إغراق**
      // لا مطابقة دقيقة، فلا يجوز أن تُفشل نصّاً صالحاً بسبب غموض العدّ.
      // (قياس فعلي: `tool/verify_firestore_rules.py` أثبت أن `.size()` في
      // قواعد Firestore تعدّ الحروف، وأن ٢١٠٠ حرف عربي تمرّ من سقف ٦٠٠٠.)
      expect(
        _firstInt(
          rules,
          r'request\.resource\.data\.subject\.size\(\) <= (\d+)',
          'سقف العنوان في القواعد',
        ),
        SupportTicket.subjectMax * 4,
      );
      expect(
        _firstInt(
          rules,
          r'request\.resource\.data\.description\.size\(\) <= (\d+)',
          'سقف الوصف في القواعد',
        ),
        SupportTicket.descriptionMax * 4,
      );
    });

    test('الخادم يطابق النموذج (بهامش وحدتَي UTF-16)', () {
      final worker =
          '${_readProjectFile('agora_token_worker/src/index.js')}\n'
          '${_readProjectFile('agora_token_worker/src/http_helpers.js')}\n'
          '${_readProjectFile('agora_token_worker/src/maintenance_assets.js')}';

      // `String.length` في JavaScript تعدّ **وحدات UTF-16**، والرمز خارج
      // المستوى الأساسي يشغل وحدتين. فالسقف ٢× ليعلو أقصى ما ينتج عن ١٥٠٠
      // نقطة ترميز. والحدّ الأدنى بالرقم نفسه: أي نصّ من ٢٠ نقطة له ٢٠ وحدة
      // على الأقل، فلا يُرفض صالح.
      expect(
        _firstInt(worker, r'subject\.length > (\d+)', 'سقف العنوان في الخادم'),
        SupportTicket.subjectMax * 2,
      );
      expect(
        _firstInt(worker, r'description\.length < (\d+)', 'الحدّ الأدنى للوصف في الخادم'),
        SupportTicket.descriptionMin,
      );
      expect(
        _firstInt(worker, r'description\.length > (\d+)', 'سقف الوصف في الخادم'),
        SupportTicket.descriptionMax * 2,
      );
    });

    test('النموذج يقيس نقاط الترميز: ٢٠ رمزاً تعبيرياً تصلح وصفاً', () {
      // `length` في Dart تعدّ وحدات UTF-16، ف٢٠ رمزاً تعبيرياً = ٤٠ وحدة.
      // ولو قاس النموذج بـ`length` لرفض وصفاً يراه المستخدم ٢٠ حرفاً.
      expect('😀' * 20, hasLength(40));
      expect(() {
        SupportTicket.validateOrThrow(
          subject: 'عنوان صالح',
          description: '😀' * 20,
        );
      }, returnsNormally);
      expect(() {
        SupportTicket.validateOrThrow(
          subject: 'عنوان صالح',
          description: '😀' * 19,
        );
      }, throwsStateError);
    });

    test('الاقتطاع عند القراءة لا يقطع رمزاً تعبيرياً فينتج نصفه', () {
      // `substring(0, 1500)` يعدّ وحدات UTF-16، فقد يقع في منتصف رمز فيبقى
      // نصفه في القاعدة ويظهر مربّعاً فارغاً في الشاشة. والاقتطاع الآن على
      // نقاط الترميز.
      final long = '😀' * 2000; // ٢٠٠٠ نقطة = ٤٠٠٠ وحدة
      final ticket = SupportTicket.fromData(
        id: 't1',
        data: {
          'ownerId': 'u1',
          'type': 'appProblem',
          'subject': 'عنوان',
          'description': long,
          'email': 'a@b.c',
          'status': 'underReview',
        },
      );
      expect(ticket.description.runes.length, SupportTicket.descriptionMax);
      // لا نصف رمز: كل وحدة باقية جزء من زوج كامل.
      expect(ticket.description.runes.every((r) => r == 0x1F600), isTrue);
    });

    test('النموذج يرفض ما يرفضه الخادم — الحدّان معاً', () {
      String desc(int n) => 'س' * n;
      expect(
        () => SupportTicket.validateOrThrow(subject: 'ع', description: desc(19)),
        throwsStateError,
      );
      expect(
        () => SupportTicket.validateOrThrow(subject: 'ع', description: desc(20)),
        returnsNormally,
      );
      expect(
        () => SupportTicket.validateOrThrow(subject: 'ع', description: desc(1500)),
        returnsNormally,
      );
      expect(
        () => SupportTicket.validateOrThrow(subject: 'ع', description: desc(1501)),
        throwsStateError,
      );
      expect(
        () => SupportTicket.validateOrThrow(subject: 'ع' * 80, description: desc(20)),
        returnsNormally,
      );
      expect(
        () => SupportTicket.validateOrThrow(subject: 'ع' * 81, description: desc(20)),
        throwsStateError,
      );
    });
  });

  group('دمج وصف البلاغ مع نصّ الدليل', () {
    const marker = reportEvidenceTruncationMarker;

    test('بلا دليل: يبقى كلام المُبلِّغ وحده', () {
      expect(
        mergeReportDescription(
          userDescription: 'كلامي',
          evidenceText: '   ',
          maxLength: 100,
        ),
        'كلامي',
      );
    });

    test('بلا كلام المُبلِّغ: يبقى الدليل وحده', () {
      expect(
        mergeReportDescription(
          userDescription: '',
          evidenceText: 'دليل',
          maxLength: 100,
        ),
        'دليل',
      );
    });

    test('كلاهما قصير: يُدمجان بفاصل سطرين', () {
      expect(
        mergeReportDescription(
          userDescription: 'كلامي',
          evidenceText: 'دليل',
          maxLength: 100,
        ),
        'كلامي\n\nدليل',
      );
    });

    test('الدليل طويل: يُقتطع على حدود السطور ويُوسم صراحةً', () {
      final user = 'ش' * 50;
      final evidence = List<String>.generate(20, (i) => 'سطر رقم $i').join('\n');
      final merged = mergeReportDescription(
        userDescription: user,
        evidenceText: evidence,
        maxLength: 200,
      );
      expect(merged, startsWith(user));
      expect(merged, contains(marker));
      expect(merged.runes.length, lessThanOrEqualTo(200));
      // **الاقتطاع على حدود السطور:** كل سطر باقٍ من الدليل موجود كما هو في
      // الأصل — لا سطر مقطوع في منتصفه يوهم المشرف بجملة لم تُقل.
      final body = merged
          .substring(user.length)
          .replaceAll(marker, '')
          .trim();
      for (final line in body.split('\n')) {
        final clean = line.trim();
        if (clean.isEmpty) continue;
        expect(evidence.contains(clean), isTrue, reason: 'سطر مقطوع: $clean');
      }
    });

    test('كلام المُبلِّغ يملأ الحدّ: يُحفظ كاملاً ويُسقط الدليل', () {
      // **الأولوية للشكوى لا للسرد.** كلام المُبلِّغ هو سبب البلاغ، فلو
      // اقتطعناه لصار البلاغ بلا شكوى وبقي فيه نصّ محادثة فقط.
      final user = 'ش' * 95;
      final merged = mergeReportDescription(
        userDescription: user,
        evidenceText: 'س' * 500,
        maxLength: 100,
      );
      expect(merged, user);
    });

    test('لا يُنتج نصّاً أطول من الحدّ في أي حالة', () {
      // مسح سريع على أطوال مختلفة: العقد الوحيد الذي يهمّ هو أن الناتج
      // يُقبل من النموذج والخادم. وأي انزلاق هنا يعني بلاغاً مرفوضاً بعد
      // رفع المقاطع الصوتية.
      for (final userLen in <int>[0, 1, 20, 100, 400, 700]) {
        for (final evidenceLen in <int>[0, 10, 300, 1500, 4000]) {
          final merged = mergeReportDescription(
            userDescription: 'ش' * userLen,
            evidenceText: 'س' * evidenceLen,
            maxLength: SupportTicket.descriptionMax,
          );
          expect(
            merged.runes.length,
            lessThanOrEqualTo(SupportTicket.descriptionMax),
            reason: 'userLen=$userLen evidenceLen=$evidenceLen',
          );
        }
      }
    });
  });
}
