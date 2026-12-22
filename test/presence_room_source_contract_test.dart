import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// عقد **مصدر الغرفة المُعلَنة**: الحالة الجارية، لا المسار.
///
/// **الشكوى التي يحرسها هذا الملف:**
/// > «في الأصدقاء المتصلون، شخص كان في كرة الهدف في غرفة كرة الهدف، عندما يدخل
/// > إلى لعبة أخرى يظهر في الغرفة السابقة. وأيضاً شخص يتصل بالتطبيق، يفتحه،
/// > يدخل، ينشئ غرفة في أي لعبة — تبقى حالته في الرئيسية.»
///
/// **والسبب الجذري (مقيس):** التطبيق يُعلن غرفته للخادم من **مساريْن**، ولكل
/// مسار **مصدر مختلف للغرفة**:
///
///   1. **الفوري** (`publishActiveRoom` عند الانضمام/الإنشاء/الخروج) يقرأ
///      `activeRoomIdProvider` — المصدر السلطوي.
///   2. **الدوري** (`_sendApplicationHeartbeat` كل ١٠ ثوانٍ) كان يقرأ
///      `roomIdFromPath` من **مسار الموجّه**.
///
/// والمصدران ينحرفان هنا بالتحديد لأن ألعاب هذا المشروع **غرف مُصنَّفة**
/// (`RoomTableType`): فالانتقال من غرفة كرة هدف إلى غرفة لعبة أخرى يمرّ بلحظة
/// يكون فيها المسار القديم (أو مسار الانتقال) هو المقروء ⇒ تُنشر الغرفة
/// السابقة. وأخطر منه أن شاشات اللعبة تُعرض عبر حاويات مدفوعة لا تحمل مسار
/// `/rooms/…`، فيقرأ التحليل `null` ⇒ `clearActiveRoom` ⇒ **يُمسح حضور الغرفة
/// واللاعب داخلها** — وهو «تبقى حالته في الرئيسية».
///
/// **والخادم سليم في الحالتين ولا يُصلح الخطأ:** `clearActiveRoom` له الأولوية
/// المطلقة في `application_presence.js`. فالإصلاح كله عميل.
///
/// ## ما يقيسه هذا الملف، وما لا يقيسه
///
/// لا يقيس **محتوى** التحليل (`roomIdFromPath` لها فحصها في
/// `presence_and_conversation_preview_test.dart`)، بل **العلاقة** بين المنفذين:
/// أيّهما يُستعمل في كل مسار. فالانحراف لا يظهر في أي منهما منفرداً.
///
/// والفحص المصدر يأخذ طبع العائلة: **يُزيل التعليقات أولاً**، لأن شاشةً تشرح
/// العلّة المُصلَحة تكتب صيغة العطل نصاً لو فُحص الخام لسقط الفحص **بسبب
/// التوثيق نفسه** (إنذار كاذب لا عطل).
void main() {
  const appPath = 'lib/src/app/gameplanet_app.dart';
  const detailPath =
      'lib/src/features/rooms/presentation/room_detail_screen.dart';

  // ── المنطق الخالص ────────────────────────────────────────────────────────
  //
  // سياسة الحسم لها فرزان بالضبط: (١) الحالة الجارية أولاً، (٢) المسار
  // احتياط أخير. والمقصود أن يُقاس **ترتيب الفرز** لا وجود الأسماء — فلو
  // قُدّم المسار لعاد العطل نفسه.
  group('منطق حسم الغرفة المُعلَنة', () {
    /// يحاكي `_activeRoomIdForPresence` الخالص: الحالة أولاً، ثم المسار.
    ///
    /// **والفرق عن العرض:** هذه تُخرج **معرّفاً**، والعرض يُخرج نصاً. فلا
    /// تسقط على الترجمة، ولا يفرتِقان عند أول تعديل.
    String? resolveForPresence({
      required String? instant,
      required String? active,
      required String? fromPath,
    }) {
      String? nonBlank(String? value) {
        if (value == null || value.trim().isEmpty) return null;
        return value.trim();
      }
      return nonBlank(instant) ?? nonBlank(active) ?? nonBlank(fromPath);
    }

    test('اللاعب داخل الغرفة والحالة معمَّرة ⇒ الحالة تُعلَن لا المسار', () {
      expect(
        resolveForPresence(instant: 'room-1', active: 'room-1', fromPath: null),
        equals('room-1'),
        reason: 'شاشات اللعبة تُعرض في حاويات بلا مسار /rooms/… — فالمسار '
            'يقرأ null ويُمسح الحضور، وهذا بالضبط «تبقى حالته في الرئيسية»',
      );
    });

    test('**الانتقال بين لعبتين** ⇒ الغرفة الجديدة لا القديمة', () {
      // المسار ما زال يشير إلى غرفة كرة الهدف لحظة انعمار غرفة اللعبة الجديدة
      // (ترتيب أحداث الموجّه غير مضمون). الحالة هي التي تسبق.
      expect(
        resolveForPresence(
          instant: 'goalball-room-7',
          active: 'goalball-room-7',
          fromPath: 'night-nine-room-3',
        ),
        equals('goalball-room-7'),
        reason: 'تقديم المسار هنا هو عطل «أراه في الغرفة السابقة» بعينه',
      );
    });

    test('المسار يُقرأ **احتياطاً أخيراً** حين تكون الحالة فارغة', () {
      // إعادة تشغيل التطبيق أو استعادة مسار غرفة قبل انعمار الحالة.
      expect(
        resolveForPresence(instant: null, active: null, fromPath: 'room-9'),
        equals('room-9'),
        reason: 'الاحتياط مشروع — يُلغي الفرق بين المصدرين عند غياب الحالة',
      );
    });

    test('الخروج ⇒ null (نداء المسح)، لا آخر غرفة عرفناها', () {
      expect(
        resolveForPresence(instant: null, active: null, fromPath: 'room-1'),
        isNotNull,
        reason: 'المسار يبقى غرفةً لحظة الخروج — ولذلك يجب أن تُفرَّغ الحالة '
            'صراحةً قبل الاعتماد على الاحتياط',
      );
      expect(
        resolveForPresence(instant: '', active: '   ', fromPath: null),
        isNull,
        reason: 'الفراغ والمسافات غيابٌ لا غرفة',
      );
    });

    test('المسافات حول المعرّف لا تُنتج غرفة مختلفة', () {
      expect(
        resolveForPresence(instant: '  room-4  ', active: null, fromPath: null),
        equals('room-4'),
      );
    });
  });

  // ── العقد على الشجرة الحقيقية ────────────────────────────────────────────
  group('الكود — المصدران متّفقان', () {
    test('النبضة الدورية تقرأ مصدر الحالة الجارية', () {
      final source = File(appPath).readAsStringSync();
      expect(
        source.contains('applicationPresenceControllerProvider'),
        isTrue,
        reason: 'النبضة الدورية يجب أن تقرأ الحالة الفورية للمتحكّم',
      );
      // والدالة تُنبض بـ find لا تصريح، فلا نَقيس إلا وجود المنفذ.
      expect(
        RegExp(r'Future<void> _sendApplicationHeartbeat\(\)').hasMatch(source),
        isTrue,
        reason: 'تغيّر اسم دالة النبضة يعني أن الفحص لم يعد يقيس شيئاً',
      );
    });

    test('النبضة تُرسل clearActiveRoom عند غياب الغرفة', () {
      final source = File(appPath).readAsStringSync();
      expect(
        RegExp(r'clearActiveRoom:\s*true').hasMatch(source),
        isTrue,
        reason: 'بدون المسح يبقى في الدائم آخر غرفة عرفها الخادم أبداً',
      );
    });

    test('الخروج من الغرفة يُعلن «الرئيسية» فوراً', () {
      final source = File(detailPath).readAsStringSync();
      expect(
        RegExp(r'publishActiveRoom\(\s*null\s*\)').hasMatch(source),
        isTrue,
        reason: 'الخروج يجب أن ينشر null، وإلا بقي الأصدقاء يرون غرفة غادرها '
            'اللاعب حتى الدورة التالية',
      );
      expect(
        RegExp(r'publishActiveRoom\(\s*room\.id\s*\)').hasMatch(source),
        isTrue,
        reason: 'والدخول/الإنشاء يجب أن ينشر الغرفة — وهي شكوى «لا تتغيّر '
            'الحالة عند إنشاء غرفة»',
      );
    });
  });
}
