import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// عقد مهلة الهجوم في جزيرة الظلام.
///
/// **ما يحرسه هذا الملف: أن يكون رفض الهجوم مسموعاً، ومُعلَناً بزمنه المتبقي.**
///
/// **العطل المقيس** (نُسخ نصّاً من تشغيل الخادم الفعلي):
///
/// ```
/// هجوم داخل الاشتباك فورًا:
///   الأخطاء الجديدة = ["one_attack_locked"]
///   الأحداث الجديدة = []
///   ★ هل وصل أي حدث يُشغّل صوتًا؟ = لا — صمت تام
/// ```
///
/// والتسلسل الواقعي الذي ينتجه: تهجم بنجاح، فيبدأ الاشتباك تلقائياً عند ٣ أمتار،
/// فتسحب للأسفل مباشرة — فيقع الرفض **قبل أي بثّ**، فلا يسمع اللاعب لا صوت
/// إطلاق ولا صوت رفض. ثم يسمع جملة ثابتة «انتظر ثانيتين» وهو لا يعرف كم مضى.
/// والأثر على لاعب كفيف أنه يظنّ الاشتباك عطّل هجومه فيكفّ عن المحاولة — والمهلة
/// هي مخرجه الوحيد في المراحل ١-٣ (بطاقة الهجوم وحدها تعمل أثناء الاشتباك).
///
/// **ولماذا فحص مصدري وليس سلوكياً؟** لأن رفع اللوحة في `flutter test` يستدعي
/// `AudioPlayer` حقيقياً. فما يُقاس هنا **وجود العقد في الطرفين** — الخادم يُرسل
/// المدة، والعميل ينطقها بصيغتها — وهو نفس المبدأ المتّبع في
/// `attack_announcement_contract_test.dart`. والحراسة السلوكية في
/// `agora_token_worker/test/imported_games/dark-island/game_rules_test.mjs`
/// (`testAttackLockReportsRemainingTime` · `testEngagementStrikeCadenceIsSixSeconds`).
String code(String source) => source
    .split('\n')
    .where((line) {
      final trimmed = line.trimLeft();
      return !trimmed.startsWith('//');
    })
    .join('\n');

const matchPath =
    'agora_token_worker/src/imported_games/dark-island/match.js';
const panelPath =
    'lib/src/features/games/imported/dark-island/game_panel.dart';
const clientPath =
    'lib/src/features/games/imported/dark-island/game_live_client.dart';

void main() {
  group('الخادم: رفض المهلة يحمل المدة المتبقية', () {
    test('one_attack_locked يُرسل مع retryAfterMs لا مجرّداً', () {
      final source = code(File(matchPath).readAsStringSync());
      expect(
        source.contains('attackCooldownRemaining'),
        isTrue,
        reason: 'يجب أن تُحسب المدة المتبقية من القفلين معاً',
      );
      expect(
        source.contains('retryAfterMs: attackLockLeft'),
        isTrue,
        reason: 'قفل lastAttackAt يجب أن يُعلن مدته',
      );
      expect(
        source.contains('retryAfterMs: lockLeft'),
        isTrue,
        reason: 'قفل attackLock.kind === "attack" يجب أن يُعلن مدته أيضا',
      );
    });

    test('sendError يحمل data ولا يُسقطها', () {
      final source = code(File(matchPath).readAsStringSync());
      expect(
        source.contains('sendError(socket, code, messageKey, data = null)'),
        isTrue,
        reason: 'الحِمل الاختياري يجب أن يصل إلى المقبس',
      );
      expect(
        source.contains('payload: { code, messageKey, data }'),
        isTrue,
        reason: 'الحِمل يجب أن يكون في payload المحمول',
      );
    });

    test('المدة المتبقية هي الأقصى بين القفلين لا أحدهما', () {
      final source = code(File(matchPath).readAsStringSync());
      // **وهذا جوهر الإصلاح.** القفلان (٢٠٠٠ مللي لكليهما) متوازيان، فإعلان
      // أحدهما منفرداً يترك اللاعب معلّقاً: يقال له «بقي ٤٠٠ مللي»، فيسحب فيقع
      // على القفل الآخر. فالخادم يأخذ الأقصى — والفحص على **عدّ مرّات الأخذ**
      // لا على وجود الاسم: مرّتان، واحدة لكل قفل.
      final occurrences = 'remaining = Math.max(remaining,'.allMatches(source).length;
      expect(
        occurrences,
        2,
        reason: 'يجب أخذ الأقصى مرّتين: قفل اللاعب وقفل المباراة',
      );
    });
  });

  group('الخادم: الضربة الأولى بعد مهلة كاملة', () {
    test('startEngagement لا يضرب في لحظة الإعلان', () {
      final source = code(File(matchPath).readAsStringSync());
      // **القياس قبل الإصلاح:** هارب صحيحه ٣ كان يموت في ٤٠٠٠ مللي بدل ٦٠٠٠،
      // لأن `nextStrikeAt: now()` جعل شرط `now() < lock.nextStrikeAt` كاذباً في
      // `applyStrikeIfDue`، فوقعت ضربة داخل `startEngagement` نفسه.
      expect(
        source.contains('nextStrikeAt: firstStrikeAt'),
        isTrue,
        reason: 'موعد الضربة الأولى يجب أن يكون بعد الإعلان لا عنده',
      );
      expect(
        source.contains('now() + ENGAGEMENT_STRIKE_INTERVAL_MS'),
        isTrue,
        reason: 'المهلة كاملة قبل أول ضربة',
      );
      // **والنداء الفوري للضربة يجب ألا يعود.** هذا هو الفرق بين «بعد ثانيتين»
      // و«الآن»: وجود `applyStrikeIfDue()` داخل `startEngagement` يعني ضربة
      // إضافية تسلب ثلث النافذة.
      final startBody = source.substring(
        source.indexOf('async startEngagement(runnerId)'),
        source.indexOf('async applyStrikeIfDue()'),
      );
      expect(
        startBody.contains('this.applyStrikeIfDue()'),
        isFalse,
        reason: 'لا يجوز نداء الضربة فوراً داخل startEngagement',
      );
    });

    test('الفاصل في ثابت واحد لا رقم مكرّر', () {
      final source = code(File(matchPath).readAsStringSync());
      expect(
        source.contains('ENGAGEMENT_STRIKE_INTERVAL_MS'),
        isTrue,
        reason: 'رقم القاعدة (§6: ضربة كل ثانيتين) يجب أن يكون في ثابت',
      );
      // ولا `now() + 2000` حرفي في مسار الاشتباك.
      expect(
        source.contains('nextStrikeAt = now() + 2000'),
        isFalse,
        reason: 'لا يجوز إبقاء الرقم مكرّراً بجانب الثابت',
      );
    });
  });

  group('العميل: المهلة تُنطق بزمنها لا بجملة صمّاء', () {
    test('الخطأ يحمل data ويُقرأ منه retryAfterMs', () {
      final source = code(File(clientPath).readAsStringSync());
      // **والفحص هنا على الميكانيزم لا على وجود الكلمة.** كان `contains('retryAfterMs')`
      // يكفي سابقاً فيمرّ ولو حُذف القارئ، لأن الاسم يبقى في التعليقات وفي
      // تعريف المُحلِّل. فيُشترط الآن: القارئ نفسه، وقراءته من الحِمل الوارد.
      expect(
        source.contains('int? get retryAfterMs'),
        isTrue,
        reason: 'المُحلِّل `retryAfterMs` يجب أن يُعرَّف على الفئة',
      );
      expect(
        source.contains("payload['data']"),
        isTrue,
        reason: 'الحِمل يجب أن يُقرأ من الرسالة الواردة',
      );
      expect(
        source.contains('Map<String, dynamic>.from(errorData)'),
        isTrue,
        reason: 'الحِمل الخام يجب أن يُحوَّل إلى خريطة لا أن يُمرَّر كائناً',
      );
    });

    test('الفئة الرابعة تُنطق برقم لا بجملة ثابتة', () {
      final source = code(File(panelPath).readAsStringSync());
      expect(
        source.contains('(String, Map<String, Object?>) _attackLockText('),
        isTrue,
        reason: 'يجب وجود مُنطق للمهلة يعيد مفتاحاً وقِيَماً',
      );
      // **والصيغة الرابعة تحمل الرقم** — «انتظر ٣ ثوانٍ». ولا تُبنى بجملة ثابتة.
      expect(
        source.contains("('انتظر {seconds} ثوانٍ ثم اهجم', {'seconds': seconds})"),
        isTrue,
        reason: 'الصيغة العامة يجب أن تحمل عدد الثواني في قيمها',
      );
    });

    test('والتقريب إلى أعلى لا إلى أسفل', () {
      final source = code(File(panelPath).readAsStringSync());
      // **وهذا مقصود:** التقريب لأسفل يقول «اهجم الآن» ولم يبقَ إلا ٣٠٠ مللي،
      // فيسحب اللاعب ويُرفض ثانيةً — فيتعلّم ألا يثق بالرسالة.
      expect(
        source.contains('(retryAfterMs / 1000).ceil()'),
        isTrue,
        reason: 'التقريب إلى أعلى يمنع وعداً كاذباً بالهجوم الآن',
      );
      // ولا `floor()` في هذا المسار.
      final lockBody = source.substring(source.indexOf('_attackLockText('));
      expect(
        lockBody.substring(0, 400).contains('floor()'),
        isFalse,
        reason: 'التقريب إلى أسفل ممنوع هنا',
      );
    });

    test('والصوت يقع قبل النطق في مسار الأخطاء', () {
      final source = code(File(panelPath).readAsStringSync());
      // **والقياس على تسلسل المسار نفسه** لا على وجود الاسمين في الملف: الصوت
      // يجب أن يُنادى قبل الإعلان داخل اشتراك `errors.listen`.
      final listenerStart = source.indexOf('_errorSubscription = _client.errors.listen');
      expect(listenerStart, greaterThan(0), reason: 'اشتراك الأخطاء يجب أن يبقى');
      final listenerBody = source.substring(listenerStart, listenerStart + 2200);
      final audioIndex = listenerBody.indexOf('_audioController.onError(');
      final announceIndex = listenerBody.indexOf('_attackLockText(error.retryAfterMs)');
      expect(audioIndex, greaterThan(0), reason: 'الصوت يُنادى داخل مسار الخطأ');
      expect(announceIndex, greaterThan(0), reason: 'المهلة تُنطق داخل مسار الخطأ');
      expect(
        audioIndex,
        lessThan(announceIndex),
        reason: 'الصوت أولاً ثم الكلام — ومسار الاشتباك لا استثناء فيه',
      );
    });
  });
}
