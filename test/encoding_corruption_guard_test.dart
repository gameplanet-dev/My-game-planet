// عقد حارس تشويه الترميز (CP1256) — وحالات الإبطال المُصدَّرة.
//
// **لماذا اختبار لا أداة فقط؟** لأن الأداة تُشغَّل يدوياً فتُنسى، والاختبار
// يعمل في `flutter test` مع كل تغيير. **والعطل الذي وُلد منه هذا الملف**
// (٢٧٢٧ نصّاً عربياً أُفسد في ٥ ملفات) مرّ من كل الفحوص لأن **لا فحص كان
// يرى بصمته**: بصمة CP1252 (`Ø`/`Ù`) غائبة، وبصمة CP1256 تبدو **عربية سليمة**.
//
// **وثلاثة شروط في هذا العقد:**
// 1. الحارس **يرى** العطل (حالات الإبطال الموجبة).
// 2. الحارس **لا يكذب** على نصّ سليم (حالات الإبطال السالبة، وأهمها «ة،»).
// 3. الحارس **يمسح فعلاً** — فقائمة ملفات فارغة ليست سلامة، بل عمى.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../tool/cp1256_mojibake_check.dart';
import '../tool/falsify_cp1256_mojibake.dart';

void main() {
  group('إبطال حارس التشويه', () {
    for (final FalsificationCase testCase in cp1256FalsificationCases()) {
      test(testCase.description, () {
        final List<MojibakeHit> hits = findCp1256Mojibake(testCase.source);
        if (testCase.shouldFlag) {
          expect(
            hits,
            isNotEmpty,
            reason: 'الحارس أعمى عن عطل يجب رصده: ${testCase.source}',
          );
          if (testCase.expectRecovered != null) {
            // نُطبّق **كل** المواضع لا الأول وحده: سطر واحد قد يحمل تشويهين
            // (`طھظ†ط¨ظٹظ‡ ... â€”`)، وتبديل الأول وحده يترك الثاني فيفشل
            // التوقّع بسبب في الاختبار لا في الحارس.
            var restored = testCase.source;
            for (final MojibakeHit hit in hits.reversed) {
              restored = restored.replaceRange(
                hit.offset,
                hit.offset + hit.garbled.length,
                hit.recovered,
              );
            }
            expect(
              restored,
              testCase.expectRecovered,
              reason: 'الاسترجاع لم يُنتج النصّ الأصلي كاملاً',
            );
          }
        } else {
          expect(
            hits,
            isEmpty,
            reason: 'إنذار كاذب على نصّ سليم — والحارس الذي يصيح دائماً '
                'يُعطَّل فيموت الحرس: ${testCase.source}',
          );
        }
      });
    }
  });

  group('الحارس يمسح الشجرة الحقيقية', () {
    test('لا تشويه في lib/ — والعطل الأصلي كان ٢٧٢٧ موضعاً', () {
      final List<String> files = dartFilesUnder('lib');
      // **دليل أن الأداة ترى:** قائمة فارغة تعني أن المسار خاطئ، لا أن
      // الشجرة سليمة. ولا تُقبل «صفر نتيجة» بلا هذا الشرط.
      expect(
        files.length,
        greaterThan(100),
        reason: 'لم يُمسح إلا ${files.length} ملفاً — المسار خاطئ لا الشجرة سليمة',
      );

      final List<String> reports = <String>[
        for (final String path in files) ...scanFile(path),
      ];
      expect(
        reports,
        isEmpty,
        reason: 'نصّ عربي مشوَّه (UTF-8 مرّ عبر CP1256) — يُفسد النطق لقارئ '
            'الشاشة ويُسقط الترجمة إلى العربية في اللغات الثلاث:\n'
            '${reports.take(20).join('\n')}',
      );
    });

    test('الأداة ترى عطلاً مزروعاً في ملف على القرص', () {
      // نمسح **ملف حالات الإبطال نفسه**: يحتوي أعطالاً حقيقية مكتوبة فيه،
      // فإن لم يرها الحارس فعماه في الشجرة أعمق مما نظن.
      final List<String> reports = scanFile('tool/falsify_cp1256_mojibake.dart');
      expect(
        reports.length,
        greaterThanOrEqualTo(6),
        reason: 'الحارس لم يرَ الأعطال المكتوبة في ملف الإبطال نفسه',
      );
    });

    test('الملفات الخمسة التي أُصلحت ما زالت تحمل عربيتها الصحيحة', () {
      // عقد على **المضمون** لا على الغياب: نتأكّد أن النصّ المُصلَح موجود.
      const Map<String, List<String>> expectations = <String, List<String>>{
        'lib/src/features/admin/presentation/admin_maintenance_view.dart':
            <String>[
          // **المسار تغيّر مع الاسم لا مع المضمون:** الملف كان اسمه
          // `admin_maintenance_screen.dart` وهو لا يحوي شاشة (`Scaffold`) بل
          // محتوى تبويب يُعرض داخل `AdminCenterScreen`. فاسم «screen» على ملف
          // بلا شاشة يضلّل من يبحث عن شاشة الصيانة فلا يجدها. أُعيد الاسم إلى
          // `_view`، والمضمون لم يُمسّ — فالعقد هنا يبقى على النصّ الحيّ نفسه.
          'إعدادات التحديث الإجباري والتوافق',
          'تنبيه صيانة — GamePlanet',
        ],
        'lib/src/features/admin/presentation/admin_center_screen.dart':
            <String>['مركز المستخدمين', 'تم حظر المستخدم بنجاح'],
      };
      expectations.forEach((String path, List<String> needles) {
        final String source = File(path).readAsStringSync();
        for (final String needle in needles) {
          expect(
            source.contains(needle),
            isTrue,
            reason: 'النصّ «$needle» غائب من $path — الإصلاح ضاع',
          );
        }
      });
    });
  });
}
