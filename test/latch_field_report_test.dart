import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../tool/falsify_latch_check.dart' as falsify;
import '../tool/latch_field_check.dart' as latch;

/// عقد **تقرير القفل أحادي الاتجاه** — السبب الثاني لعطل «لا يعمل إلا بإعادة
/// تشغيل التطبيق».
///
/// ## القصة التي يحرسها هذا الملف (عطل مقيس في الأداة نفسها)
///
/// أول نسخة من `tool/latch_field_check.dart` قالت **«٠ حقل بلا أي إرجاع»**.
/// ورقم كهذا يمرّ بسلام: لا شيء يسقط، ولا شكوى. وكان **كذباً**.
///
/// السبب: كان يتجاهل التعريف بمقارنة `a.start == match.start`، ونمط الإسناد
/// يبدأ عند **اسم الحقل** لا عند كلمة `bool`، فالموضعان لا يتساويان ⇒ بقي
/// التعريف نفسه (`bool _x = false;`) إسناداً قيمته `false` ⇒ **كل حقل مُعرَّف
/// بـ`false` صار «له إرجاع» تلقائياً** ⇒ صار الفحص أعمى عن العطل الذي جاء
/// يبحث عنه بالضبط.
///
/// **والدليل كان في المستودع**: `AgoraVoiceService._isDisposing` يُضبط `true`
/// في `dispose()` ولا يُرجَع إطلاقاً — وهو **المثال الحرفي** في مهارة
/// `app-session-stuck-state-triage` — ومع ذلك قال التقرير صفراً.
///
/// **والدرس:** «صفر نتيجة» ليست نتيجة حتى تُثبت أن الأداة **ترى**. وكل حارس
/// يُلازمه إبطال.
void main() {
  group('إبطال تقرير القفل — مُصدَّر من الأداة', () {
    for (final c in falsify.latchFalsificationCases()) {
      test(c.mustBeFlagged ? 'يُرصد: ${c.name}' : 'يمرّ: ${c.name}', () {
        final found = latch.findOneWayLatches(c.source);
        if (c.mustBeFlagged) {
          expect(
            found,
            isNotEmpty,
            reason:
                'تقرير لا يرى هذا القفل **أعمى**: يفشل في كشف عطل «لا يعمل إلا '
                'بإعادة التشغيل». والمصدر المزروع: '
                '${c.source.replaceAll('\n', ' ⏎ ')}',
          );
        } else {
          expect(
            found,
            isEmpty,
            reason:
                'تقرير يرصد هذا **كاذب**: الحقل يُرجَع أو لا يُضبط أصلاً، فاتّهامه '
                'يُشغل من يقرأ بلا سبب.',
          );
        }
      });
    }
  });

  group('المستودع الحقيقي — الأداة ليست عمياء', () {
    test('المسح على `lib/` يُنتج مرشّحين فعلاً', () {
      final root = Directory('lib');
      expect(root.existsSync(), isTrue, reason: 'الاختبار يُشغَّل من جذر المشروع');

      var total = 0;
      var pure = 0;
      for (final file in root
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart'))) {
        for (final c in latch.findOneWayLatches(file.readAsStringSync())) {
          total++;
          if (c.isPureOneWay) pure++;
        }
      }

      expect(
        pure,
        greaterThan(0),
        reason:
            '**قائمة فارغة هي بالضبط عَرَض عطل العمى الذي وقع.** فإن ظننت أن '
            'الرقم يجب أن يكون صفراً، فشغّل أولاً '
            '`dart tool/falsify_latch_check.dart` — إن كان أخضر فالمستودع نظيف '
            'حقاً، وإن كان أحمر فالأداة أعمى لا المستودع نظيف.',
      );
      // ولا نُثبّت عدداً: العدد يتغيّر بإصلاحات سليمة، وتثبيته يمنعها.
      expect(total, greaterThanOrEqualTo(pure));
    });
  });

  group('القفل النهائي سليم **بشرط** أن الكائن يُنزع من ذاكرته', () {
    // هذه هي القاعدة التي تجعل الحالات المرصودة سليمة، وهي **قابلة للفحص**:
    // قفل نهائي (`_closed` / `_manualDisconnect`) يُضبط في `dispose()` ولا
    // يُرجَع. وهو سليم **فقط لأن** الكائن يُنزع من ذاكرته قبل الإغلاق، فيأخذ
    // الاستعمال التالي كائناً جديداً. فإن نُزع `_instances.remove` يوماً (أو
    // قُدّم الإغلاق عليه) **بقيت الحالة في الذاكرة** وصار القفل عطلاً دائماً:
    // لا اتصال ولا إعادة اتصال حتى إعادة تشغيل التطبيق.
    for (final path in const [
      'lib/src/features/games/imported/rock-paper-scissors/game_live_client.dart',
      'lib/src/features/games/imported/dark-island/game_live_client.dart',
    ]) {
      test('${path.split('/').last} — يُنزع من الذاكرة قبل الإغلاق', () {
        final source = File(path).readAsStringSync();
        final start = source.indexOf('disposeForRoom');
        expect(start, greaterThan(-1), reason: 'الملف يجب أن يُعرّف disposeForRoom');

        final body = source.substring(start, (start + 400).clamp(0, source.length));
        final removeAt = body.indexOf('_instances.remove');
        final disposeAt = body.indexOf('dispose(');

        expect(
          removeAt,
          greaterThan(-1),
          reason:
              'بلا نزع من الذاكرة يبقى الكائن المُغلق (وقفله النهائي) في '
              '`_instances`، فيأخذه الاستعمال التالي **وهو مُغلق** ⇒ لا اتصال '
              'ولا إعادة اتصال حتى يُعاد تشغيل التطبيق.',
        );
        expect(
          disposeAt,
          greaterThan(removeAt),
          reason:
              '**الترتيب هو الشرط**: النزع أولاً ثم الإغلاق. ولو أُغلق قبل '
              'النزع، لَما وقع استعمال جديد في النافذة بينهما على كائن مُغلق.',
        );
      });
    }
  });
}
