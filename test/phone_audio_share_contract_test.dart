import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/l10n/app_strings.dart';

import '../tool/phone_audio_dialog_shape_check.dart' as guard;
import '../tool/phone_audio_service_shape_check.dart' as service_guard;

/// عقد **ميزة مشاركة صوت الهاتف** — الميزة الوحيدة في المشروع التي كانت
/// تُخالف قاعدة الوصولية، ولا شيء يشتكي.
///
/// **كيف وُجدت؟** لا بتشغيل التطبيق، بل بالبحث عن **الدليل**: مفتاح مترجم
/// (`'مستوى صوت الهاتف'`) **لا يُستعمل في أي موضع**. أي أن أحداً قصد أن يعرض
/// القيمة ولم يفعل. ثم ظهر العطل الثاني: `Text(': %')` — نصّ بلا معنى يُنطق
/// «نقطتان بالمئة» — والثالث: `togglePhoneAudioSharing` كانت `void` تُبتلع
/// أخطاءها فيقول الحوار «تم» ولو رُفض الإذن.
///
/// **ولماذا المعجم يُقرأ من `AppStrings.catalog` لا من الملف؟** لأن مفاتيح
/// الحوار موزّعة على قواميس متخصّصة وعامة (`'إلغاء'` في `english.dart` مثلاً)،
/// ولأن `app_strings.dart` نفسه يُحذّر أن قراءة المفاتيح من المصدر تُنتج
/// إنذارات كاذبة عند مفتاح مبنيّ من نصّين متجاورين على سطرين. فالمعجم الحقيقي
/// **المُنشَر** هو المرجع، وهو مكشوف للاختبارات عن قصد.
void main() {
  final catalog = AppStrings.catalog;

  const dialogPath =
      'lib/src/features/rooms/presentation/room_detail/phone_audio_share_dialog.dart';
  const servicePath = 'lib/src/core/voice/agora_voice_service.dart';
  const controllerPath =
      'lib/src/features/rooms/application/voice_room_controller.dart';

  group('الحارس يقيس الشكل لا النيّة — إبطال مُصدَّر', () {
    // المجموعة مُصدَّرة من `tool/phone_audio_dialog_shape_check.dart` حتى لا تتفرّع
    // نسختان تتباعدان. وكل حالة تُشغَّل هنا كاختبار مستقل.
    for (final c in guard.phoneAudioFalsificationCases(catalog: catalog)) {
      test(c.mustBeCaught ? 'يُلتقط: ${c.name}' : 'يمرّ: ${c.name}', () {
        final found = guard.auditPhoneAudioDialog(
          c.source,
          catalog: c.catalogOverride ?? catalog,
        );
        if (c.mustBeCaught) {
          expect(
            found,
            isNotEmpty,
            reason:
                'حارس لا يرى هذا العطل **أعمى**: يفشل في منع عودة الصمت. '
                'والمصدر المزروع: ${c.source.replaceAll('\n', ' ⏎ ')}',
          );
        } else {
          expect(
            found,
            isEmpty,
            reason:
                'حارس يرفض هذا الشكل **كاذب**: يمنع التوثيق أو إعادة الهيكلة '
                'السليمة فيُطوّق المستودع ولا يحميه. '
                'والتقط: ${found.map((v) => v.code).toList()}',
          );
        }
      });
    }
  });

  group('الحوار الحقيقي — الفحص الحيّ', () {
    test('لا مخالفة واحدة في حوار مشاركة صوت الهاتف', () {
      final source = File(dialogPath).readAsStringSync();
      final violations = guard.auditPhoneAudioDialog(source, catalog: catalog);
      expect(
        violations,
        isEmpty,
        reason:
            'كل مخالفة هنا عطل **صامت**: لا استثناء ولا انهيار، فقط قارئ شاشة '
            'يسمع «نقطتان بالمئة» أو «تم تفعيل مشاركة الصوت» ولا صوت:\n'
            '${violations.join('\n')}',
      );
    });

    test('مستوى الصوت يُعرض ويُنطق بمفتاح يحمل `{value}`', () {
      final source = File(dialogPath).readAsStringSync();
      final keys = guard.usedTranslationKeys(guard.stripComments(source));
      expect(
        keys,
        contains('مستوى صوت الهاتف: {value}%'),
        reason:
            'المفتاح المترجم بلا قيمة يُعرض عنواناً لا معنى له، والمفتاح الذي '
            'لا يُستعمل أبداً هو الدليل الذي كشف العطل أصلاً.',
      );
      expect(
        keys.any((k) => k.contains('{value}')),
        isTrue,
        reason: 'بدون `{value}` لا تصل القيمة إلى النصّ',
      );
    });

    test('الشرح لا يُعدّ دليلاً: التعليق يذكر `Text(\': %\')` ولا يُحتسب', () {
      final source = File(dialogPath).readAsStringSync();
      // **هذا الاختبار هو سبب وجود `stripComments`.** الحوار يشرح العطل
      // القديم بذكر `Text(': %')` في تعليق — فلو قرأ الحارس الملف خاماً
      // لعدّ **الشرح** دليلاً وسقط على ملف سليم (وهو ما وقع فعلاً في حارس
      // الطابور مرّة).
      expect(
        source.contains("Text(': %')"),
        isTrue,
        reason: 'إن غاب هذا التعليق فالدرس ضاع معه — حدّث الاختبار لا الحارس',
      );
      expect(
        guard.auditPhoneAudioDialog(source, catalog: catalog),
        isEmpty,
        reason: 'التعليق الذي يشرح العطل ليس عطلاً',
      );
    });
  });

  group('العقد عبر الملفات — الخدمة والمتحكّم', () {
    /// **الفحص يخصّ دالة بعينها لا الملف كله.** أول كتابة قرأت الملف خاماً
    /// فسقطت على **عشرة** `catch (_) {}` قديمة في الخدمة نفسها — فكان الحارس
    /// سيمنع أي تعديل سليم في الملف. والجسم المستخرج منزوع التعليقات، فلذلك
    /// يظهر `catch` يبتلع فعلاً (بلا `return`) ولا يظهر `catch` يشرح نفسه.
    String body(String path, String name) {
      final source = guard.stripComments(File(path).readAsStringSync());
      final found = guard.functionBody(source, name);
      expect(found, isNotNull, reason: 'لم يُعثر على `$name` في $path');
      return found!;
    }

    test('الخدمة تُرجع `bool` وتُعلن الفشل بدل أن تبتلعه', () {
      final service = File(servicePath).readAsStringSync();
      expect(
        RegExp(r'Future<bool>\s+togglePhoneAudioSharing\s*\(').hasMatch(service),
        isTrue,
        reason:
            'لو بقيت `Future<void>` لما استطاع الحوار أن يعرف أن البدء فشل، '
            'فلزمه أن يكذب أو أن يبقى صامتاً — وكذب.',
      );

      final toggle = body(servicePath, 'togglePhoneAudioSharing');
      // **والفحص لا يتعلّق بشكل السطر.** كان يشترط النصّ الحرفي
      // `if (_engine == null) return false;` — وهو نمط هشّ: أي إعادة تسمية
      // للمتغيّر المحلي (`final engine = _engine;`) تُسقط الحارس على كود
      // سليم، فيمنع التعديل بدل أن يحميه. والمقصود واحد: **فحصُ محرّك غير
      // قائم موجود، ونتيجته فشل صريح.**
      expect(
        RegExp(r'if\s*\(\s*\w*engine\w*\s*==\s*null\s*\)').hasMatch(toggle),
        isTrue,
        reason: 'محرّك غير قائم = فشل صريح، لا نجاح صامت',
      );
      expect(
        toggle.contains('return false;'),
        isTrue,
        reason: 'مسارات الفشل (محرّك غير قائم، أو استثناء) تُرجع فشلاً',
      );
      expect(
        toggle.contains('return true;'),
        isTrue,
        reason: 'النجاح يُعلن صراحةً أيضاً — لا سقوط من نهاية الدالة',
      );
      expect(
        RegExp(r'catch\s*\([^)]*\)\s*\{\s*\}').hasMatch(toggle),
        isFalse,
        reason:
            '`catch` فارغ **داخل هذه الدالة** يبتلع الفشل — وهو نفس العطل في '
            'ثوب آخر: يرى المستخدم «تم» ولا يسمع شيئاً.',
      );
    });

    test('المتحكّم يمرّر النتيجة ولا يبتلعها عند حدوده', () {
      final controller = File(controllerPath).readAsStringSync();
      expect(
        RegExp(r'Future<bool>\s+togglePhoneAudioSharing\s*\(')
            .hasMatch(controller),
        isTrue,
        reason: 'الحوار ينادي المتحكّم لا الخدمة، فالتوقيع يجب أن ينتقل كاملاً',
      );

      final forward = body(controllerPath, 'togglePhoneAudioSharing');
      expect(
        forward.contains('started = await _voiceService.togglePhoneAudioSharing'),
        isTrue,
        reason: 'النتيجة تُلتقط داخل الطابور ثم تُعاد — لا تُهمَل',
      );
      expect(
        forward.contains('return started;'),
        isTrue,
        reason:
            'بدون هذا السطر يُبتلع الفشل عند حدود المتحكّم، فيعود الكذب إلى '
            'الحوار من الباب الخلفي.',
      );
    });
  });

  /// **وهذه المجموعة وُلدت من درس محرج:** حارس الحوار كان أخضر تماماً — كل
  /// عقوده الستّة سليمة — **والميزة لا تعمل**. العطل كله كان في طبقة لم يقسها
  /// أحد: البيان، والخدمة الأمامية، ونشر صوت الالتقاط، وفراغ دالة المستوى.
  /// فالدرس: «الحارس أخضر» تعني «ما يقيسه الحارس سليم» ولا تعني «الميزة تعمل».
  group('الطبقة الأصلية — البيان والخدمة والنشر', () {
    for (final c in service_guard.phoneAudioServiceFalsificationCases()) {
      test(c.mustBeCaught ? 'يُلتقط: ${c.name}' : 'يمرّ: ${c.name}', () {
        final found = service_guard.auditPhoneAudioService(c.sources);
        if (c.mustBeCaught) {
          expect(
            found,
            isNotEmpty,
            reason:
                'حارس لا يرى هذا العطل **أعمى**. والعطل الموصوف هنا يُسكت '
                'الميزة كلها بلا أي خطأ ظاهر.',
          );
        } else {
          expect(
            found,
            isEmpty,
            reason:
                'حارس يرفض هذا الشكل **كاذب**: يمنع إعادة الهيكلة السليمة '
                'فيُطوّق المستودع ولا يحميه. والتقط: '
                '${found.map((v) => v.code).toList()}',
          );
        }
      });
    }

    test('الطبقة الحقيقية في المستودع بلا مخالفة', () {
      final found = service_guard.auditPhoneAudioService(
        service_guard.PhoneAudioSources.fromRepo(),
      );
      expect(
        found,
        isEmpty,
        reason:
            'كل مخالفة هنا **صمت بلا رسالة**: التطبيق يسقط عند الموافقة على '
            'الالتقاط، أو يُلتقط الصوت ولا يصل إلى الغرفة.\n'
            '${found.join('\n')}',
      );
    });
  });
}
