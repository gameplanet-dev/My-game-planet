import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/core/network/app_status_client.dart';

/// عقد **نسخة التطبيق الواحدة** — الثلاثية التي إن تباعدت **قفلت كل المستخدمين**.
///
/// **الخطر المقيس:** الخادم يقارن نسخة التطبيق بـ`minimumSupportedVersion`
/// ويُقفل كل من كان **أدنى** منها:
///
/// ```js
/// const updateRequired = compareVersions(normalizedAppVersion, minimumSupportedVersion) < 0;
/// ```
///
/// فالنسخة تعيش في **ثلاثة مواضع**، وتباعدها **لا يرمي استثناءً** ولا يفشل
/// اختبارًا — بل **يمنع الناس من الدخول إلى تطبيق سليم**:
///
/// | الموضع | الدور | إن تباعد |
/// |---|---|---|
/// | `pubspec.yaml` (`version:`) | النسخة التي تُبنى فعلًا | التطبيق المبنيّ يخالف المتوقّع |
/// | `gamePlanetPublishedVersion` | ما **يرسله التطبيق** للخادم | الخادم يرى نسخة غير الحقيقية |
/// | `wrangler.toml` + القيمة الفعّالة | الحدّ الأدنى المقبول | **قفل جماعي** |
///
/// **وهذا الحارس وُلد من حادثة حقيقية:** المرّة الأولى التي فُعِّل فيها القفل
/// عند `1.0.4`، لم يكن هناك **أي اختبار** يمنع أن يكون `pubspec` على `1.0.4`
/// بينما ثابت الكود على شيء آخر. الفحص هنا يمنع تكرارها.
void main() {
  // المصدر الحقيقي — يُقرأ من الملف لا يُفترض.
  late String pubspecVersion;

  setUpAll(() {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match = RegExp(
      r'^version:\s*(\S+)\s*$',
      multiLine: true,
    ).firstMatch(pubspec);
    expect(match, isNotNull, reason: 'لم أجد سطر version في pubspec.yaml');
    pubspecVersion = match!.group(1)!;
  });

  group('الثوابت الثلاثة موجودة وقابلة للقراءة', () {
    test('pubspec.yaml يحمل إصدارًا صالحًا (شكل x.y.z أو x.y.z+n)', () {
      expect(
        RegExp(r'^\d+\.\d+\.\d+(\+\d+)?$').hasMatch(pubspecVersion),
        isTrue,
        reason: 'الإصدار المقروء: $pubspecVersion',
      );
    });

    test('ثابت نسخة التطبيق في الكود بصيغة x.y.z خالصة بلا رقم بناء', () {
      expect(
        RegExp(r'^\d+\.\d+\.\d+$').hasMatch(gamePlanetPublishedVersion),
        isTrue,
        reason: 'القيمة: $gamePlanetPublishedVersion — والبناء +n لا يُرسل للخادم',
      );
    });

    test('دالة الإصدار تُرجع الثابت نفسه حين لا يُمرَّر APP_VERSION', () {
      // بلا --dart-define يكون الاحتياطي هو الثابت المنشور.
      expect(
        gamePlanetAppVersion(),
        gamePlanetPublishedVersion,
        reason: 'لو تباعدا لرأى الخادم نسخة تختلف عن المبنيّة',
      );
    });
  });

  group('الأساس الذي منع القفل الجماعي: رقم البناء +n لا يُرسل للخادم', () {
    test('pubspec قد يحمل +n بينما الثابت نظيف', () {
      final pubspecNumeric = pubspecVersion.split('+').first;
      expect(
        pubspecNumeric,
        gamePlanetPublishedVersion,
        reason:
            'جزء النسخة في pubspec ($pubspecNumeric) يجب أن يطابق '
            'ما يرسله التطبيق ($gamePlanetPublishedVersion) — '
            'والفرق مسموح في +n وحده',
      );
    });

    test('الخادم يقارن ثلاثة أرقام فقط، فـ+n لا يؤثر — مثبَّتًا', () {
      // هذه هي الحالة الحقيقية: التطبيق يرسل 1.0.4 والبناء +6.
      final comparison = normalizeForComparison(gamePlanetPublishedVersion);
      expect(comparison.split('.').length, 3);
      expect(
        comparison.contains('+'),
        isFalse,
        reason: 'لو وصل +n إلى المقارنة لصار «1.0.4+6» لا يساوي «1.0.4»',
      );
    });
  });

  group('تطابق الملفات عبر المشروع — العقد الذي إن انكسر قفل الناس', () {
    test('wrangler.toml: أحدث نسخة تساوي المنشورة، والحدّ الأدنى لا يتجاوزها', () {
      final toml = File('agora_token_worker/wrangler.toml').readAsStringSync();
      String? valueOf(String key) {
        final m = RegExp(
          '^$key\\s*=\\s*"([^"]+)"\\s*\$',
          multiLine: true,
        ).firstMatch(toml);
        return m?.group(1);
      }

      final minSupported = valueOf('GAMEPLAN_MIN_SUPPORTED_VERSION');
      final latest = valueOf('GAMEPLAN_LATEST_VERSION');

      expect(minSupported, isNotNull, reason: 'GAMEPLAN_MIN_SUPPORTED_VERSION مفقود');
      expect(latest, isNotNull, reason: 'GAMEPLAN_LATEST_VERSION مفقود');

      // **أحدث نسخة = النسخة المنشورة بالضبط.** لا معنى لـ«أحدث» أقدم من المنشور.
      expect(
        latest,
        gamePlanetPublishedVersion,
        reason: 'أحدث نسخة في الملف يجب أن تساوي النسخة المنشورة',
      );

      // **والحدّ الأدنى أرضية لا هدف: يساوي أو يقلّ، ولا يتجاوز أبداً.**
      //
      // **كان هذا الحارس يشترط التساوي، وهو خطأ في الحارس نفسه لا في الملف.**
      // والأثر المقيس لو بقي: كل رفع نسخة يُلزم برفع الأرضية معه، فتُقفل كل
      // نسخة لم تحدّث بعد — وهو **عكس الغرض من الإصدار**. والاتجاه الصحيح
      // (مقيس من `app_status.js`): `compareVersions(app, min) < 0` هو القفل،
      // فالأرضية تساوي النسخة أو تقلّ عنها، ولا تتجاوزها بحال.
      expect(
        compareForTest(minSupported!, gamePlanetPublishedVersion) <= 0,
        isTrue,
        reason:
            'الحدّ الأدنى ($minSupported) تجاوز النسخة المنشورة '
            '($gamePlanetPublishedVersion) — هذا يُقفل كل من لم يحدّث بعد',
      );
    });

    test('app_status.js: الاحتياطي DEFAULT_VERSION يساوي النسخة المنشورة', () {
      // **الموضع الرابع، وكان غائباً عن هذا الحارس:** قيمة `DEFAULT_VERSION`
      // تُستعمل حين يغيب `GAMEPLAN_LATEST_VERSION` من البيئة. وكانت `1.0.4`
      // بينما المنشور `1.0.5` — أي أن الخادم يعرض على تطبيق محدَّث تحديثاً
      // إلى نسخة أقدم، فلا يزول التنبيه أبداً. والفشل صامت تماماً: لا استثناء
      // ولا سجل، فقط شاشة تحديث دائمة.
      final source = File('agora_token_worker/src/app_status.js')
          .readAsStringSync()
          .replaceAll('\r\n', '\n');
      final match = RegExp(
        r"const DEFAULT_VERSION = '([^']+)';",
      ).firstMatch(source);
      expect(match, isNotNull, reason: 'لم أجد DEFAULT_VERSION في app_status.js');
      expect(
        match!.group(1),
        gamePlanetPublishedVersion,
        reason:
            'احتياطي الخادم (${match.group(1)}) خالف النسخة المنشورة '
            '($gamePlanetPublishedVersion) — تنبيه تحديث لا ينتهي',
      );
    });

    test('تعليق الكود يوجّه لتعديل المواضع الثلاثة معًا (درس موثَّق لا شفهي)', () {
      final source = File(
        'lib/src/core/network/app_status_client.dart',
      ).readAsStringSync();
      // التعليق الذي يذكر الواجب عند رفع النسخة.
      expect(
        source.contains('pubspec.yaml') && source.contains('wrangler.toml'),
        isTrue,
        reason: 'الكود يجب أن يذكّر صراحةً بالمواضع التي تُعدَّل معًا',
      );
    });
  });

  group('التفنيد المقيس: تباعد الثلاثية يُنتج القفل الجماعي فعلًا', () {
    test('النسخة المساوية تعمل، والأدنى تُقفل — التمييز الذي يهمّ', () {
      // محاكاة حساب الخادم نفسه: compareVersions(app, min) < 0
      bool locked(String app, String min) =>
          compareForTest(app, min) < 0;

      expect(locked('1.0.4', '1.0.4'), isFalse, reason: 'المساوي يعمل');
      expect(locked('1.0.3', '1.0.4'), isTrue, reason: 'الأدنى يُقفل');
      expect(locked('1.0.5', '1.0.4'), isFalse, reason: 'الأعلى يعمل');
    });

    test('لو تباعد الثابت عن pubspec بأقلّ فرق لانقلب القفل', () {
      // **المثال بمعطياته الصريحة لا بالثابت الحيّ.**
      //
      // كان هذا الفحص يعتمد ضمنًا على أن الثابت الحيّ (`1.0.4` آنذاك) **أدنى**
      // من الأرضية المفترضة (`1.0.5`). فلمّا رُفعت النسخة إلى `1.0.5` تساوى
      // الطرفان فسقط الفحص — **لا لأن العطل زال، بل لأن المثال بلى**. وهذا
      // عطلٌ في الفحص نفسه: فحصٌ يفترض حالة الإصدار الحالية ينقلب عند أول
      // إصدار. فصار المثال يكتب طرفيه بنفسه، فيبقى صادقًا عند كل نسخة.
      const appReports = '1.0.4';
      const serverFloor = '1.0.5';
      expect(
        compareForTest(appReports, serverFloor) < 0,
        isTrue,
        reason:
            'وهذا هو العطل: تطبيق يُعرّف نفسه بـ$appReports '
            'مع أرضية $serverFloor فيُقفل على نفسه',
      );
    });

    test('انتظام المقارنة: 1.0.10 أعلى من 1.0.9 رقميًّا لا نصًّا', () {
      expect(compareForTest('1.0.10', '1.0.9') > 0, isTrue);
      expect(compareForTest('1.1.0', '1.0.99') > 0, isTrue);
    });
  });
}

/// محاكاة نظيفة لمقارنة الخادم `compareVersions` (على شكل x.y.z).
int compareForTest(String left, String right) {
  final a = normalizeForComparison(left).split('.').map(int.parse).toList();
  final b = normalizeForComparison(right).split('.').map(int.parse).toList();
  for (var i = 0; i < 3; i++) {
    if (a[i] != b[i]) return a[i] - b[i];
  }
  return 0;
}

/// يطابق `normalizeVersion` في الخادم: أول ثلاثة أرقام، والبناء +n مقطوع.
String normalizeForComparison(String value) {
  final m = RegExp(r'^(\d+)\.(\d+)\.(\d+)').firstMatch(value.trim());
  if (m == null) return '0.0.0';
  return '${int.parse(m.group(1)!)}.'
      '${int.parse(m.group(2)!)}.'
      '${int.parse(m.group(3)!)}';
}
