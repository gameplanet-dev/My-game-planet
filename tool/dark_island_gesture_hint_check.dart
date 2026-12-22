// ignore_for_file: avoid_print
//
// أداة تحقق مستقلة من تلميح الإيماءات في «جزيرة الظلام».
//
// **لماذا ملف مستقل؟** `flutter test` لا يُقلع في بيئة البناء الحالية (يفشل
// `flutter_tester` بـ`WebSocketException`، ويطبع `%PROGRAMFILES(X86)%
// environment variable not found`). واختبار الودجة يحتاج محرك Flutter كاملاً.
// لكن قرار التلميح **منطق خالص بلا ودجة** في `panel_rules.dart`، فيُشغَّل
// بـ`dart run` مباشرة:
//
//   dart run tool/dark_island_gesture_hint_check.dart
//
// **وهذا الملف يستورد القاعدة الحقيقية** من `panel_rules.dart` — لا ينسخها.
// و`panel_rules.dart` بلا `import` واحد عمداً، فاستيراده هنا لا يجرّ
// `package:flutter` (وهو ما يجعله يعمل بلا محرك).
//
// **العطل المقيس:** كانت اللوحة تُعلن الإيماءات الأربعة بصيغة واحدة ثابتة:
//
//   «اسحب للأعلى للإنقاذ · للأسفل للهجوم · لليسار للسرعة · لليمين لتغيير الوضع»
//
// وهي **تكذب في ثلاث حالات من أربع**:
//   - وضع الدفاع: الأعلى يُقدّم لا يُنقذ، والأسفل يُقهقر لا يهجم، واليسار ينقل
//     المنطقة لا يُسرّع.
//   - وضع الهجوم للهارب في المرحلتين ٤ و٥: الأعلى **يُخفي** لا يُنقذ.
//   - وضع الهجوم للحارس: الأعلى يُخفي (وهذا يوافق النصّ صدفةً)، لكن الدفاع
//     والهجوم يتغيّران مع الوضع.
//
// والهارب الكفيف لا يرى زرّاً ولا حالة، ولا يملك إلا ما يُقال له — فالتلميح
// الخاطئ أسوأ من غيابه: ينفّذ فعلاً لم يرده وهو يظنّ أنه نُصح به.
import 'dart:io';

import 'package:gameplanet/src/features/games/imported/dark-island/panel_rules.dart';

int failures = 0;
void check(String name, bool ok, {String? detail}) {
  if (!ok) {
    failures++;
    print('FAIL: $name${detail == null ? '' : '  → $detail'}');
  } else {
    print('ok  : $name');
  }
}

/// يجمع مفاتيح الإيماءات الأربعة لحالة، كما تفعل اللوحة.
///
/// **و`runnerCount` باقٍ هنا عمداً وإن لم يعد يغيّر شيئاً.** كان يفرّق بين
/// «إنقاذ» و«اختفاء» للهارب الوحيد في المراحل ١–٣، وقد **أُبطل ذلك** لأن
/// `RULES.ar.md` §3 و§7 يعلّقان البطاقة على **المرحلة وحدها** ولا يستثنيان
/// هارباً وحيداً. والمعامل يُمرَّر الآن لأن الفحص يقيس **ثبات** النتيجة عليه:
/// لو عاد أحدهم فجعل التلميح يتبع عدد الهاربين لسقط الفحص في ٣-ب فوراً.
Map<String, String?> hintsFor({
  required String mode,
  required String? role,
  required int phase,
  int runnerCount = 2,
}) => {
  for (final gesture in darkIslandGestureHintOrder)
    gesture: darkIslandGestureHintKey(
      gesture: gesture,
      mode: mode,
      role: role,
      phase: phase,
      runnerCount: runnerCount,
    ),
};

void main() {
  print('فحص تلميح الإيماءات — جزيرة الظلام');

  // ١ — **وضع الدفاع لا يذكر هجوماً ولا إنقاذاً ولا سرعة.** وهذه هي الحال التي
  //      كان النصّ الثابت يكذب فيها على الجميع.
  {
    final hints = hintsFor(mode: 'defense', role: 'runner', phase: 1);
    check(
      'وضع الدفاع: الأعلى للتقدّم لا للإنقاذ',
      hints['up'] == 'defense:move_forward',
      detail: 'وجدنا ${hints['up']}',
    );
    check(
      'وضع الدفاع: الأسفل للتقهقر لا للهجوم',
      hints['down'] == 'defense:move_backward',
      detail: 'وجدنا ${hints['down']}',
    );
    check(
      'وضع الدفاع: اليسار للمنطقة لا للسرعة',
      hints['left'] == 'defense:next_region',
      detail: 'وجدنا ${hints['left']}',
    );
    check(
      'وضع الدفاع: لا مفتاح هجوم أو إنقاذ أو سرعة في أي إيماءة',
      !hints.values.any(
        (key) =>
            key != null &&
            (key.endsWith(':attack') ||
                key.endsWith(':rescue') ||
                key.endsWith(':speed')),
      ),
      detail: '$hints',
    );
  }

  // ٢ — **هارب في المرحلة الخامسة: الأعلى يُخفي لا يُنقذ.** وهذا هو أخصّ كذب
  //      في النصّ القديم، وأخطرها لأن الفعل نفسه مختلف في الخادم.
  {
    final hints = hintsFor(mode: 'attack', role: 'runner', phase: 5);
    check(
      'هارب م٥: الأعلى للإخفاء لا للإنقاذ',
      hints['up'] == 'attack:invisibility',
      detail: 'وجدنا ${hints['up']} — والنصّ القديم يقول «للإنقاذ»',
    );
  }

  // ٣ — **والتلميح يتبدّل عند حدّ المرحلة ٤ بالضبط.** فلو كان الشرط `> 4`
  //      بدل `>= 4` لامتد الإنقاذ مرحلةً ليست له.
  {
    final atThree = hintsFor(mode: 'attack', role: 'runner', phase: 3);
    final atFour = hintsFor(mode: 'attack', role: 'runner', phase: 4);
    check(
      'هارب م٣: الأعلى لإنقاذ هارب مشتَبك',
      atThree['up'] == 'attack:rescue',
      detail: 'وجدنا ${atThree['up']}',
    );
    check(
      'هارب م٤: الأعلى للإخفاء (الحدّ يعمل)',
      atFour['up'] == 'attack:invisibility',
      detail: 'وجدنا ${atFour['up']}',
    );
    check(
      'الحدّ عند ٤ لا ٥: المفتاحان مختلفان فعلاً',
      atThree['up'] != atFour['up'],
    );
  }

  // ٣-ب — **البطاقة تتبع المرحلة وحدها، لا عدد الهاربين.**
  //
  //        وكان هنا شرطٌ معاكس تماماً: «هارب وحيد في م٣ يُلمَّح له بالإخفاء»،
  //        وحجّته أن الهارب الوحيد لا يملك من يُنقذه. والحجّة **معقولة لكنها
  //        مخالفة للنصّ**: `RULES.ar.md` §3 يقول «يستخدم بطاقة الإنقاذ فورًا في
  //        المراحل الأولى والثانية والثالثة، ويستخدم بطاقة الاختفاء فورًا للهارب
  //        في المرحلتين الرابعة والخامسة»، و§7 يقول «يملك الهارب بطاقة اختفاء
  //        واحدة في المرحلة الرابعة … ولا يملكها في المراحل الأولى والثانية
  //        والثالثة». ولا يستثني النصّ هارباً وحيداً في موضع واحد.
  //
  //        **والأثر العملي للشرط القديم:** اللاعب الوحيد يسمع «للإخفاء»، فيسحب،
  //        فيردّ الخادم `card_not_available` — لأن `useInvisibility` يشترط
  //        `phase >= 4` وحده. أي **تلميح يعد بفعل مرفوض دائماً**، وهو نفس
  //        العطل الذي بُني هذا الفحص لأجله. والقاعدة الآن: التلميح يتبع
  //        الخادم حرفياً، وإذا لم يجد الإنقاذ هدفاً فالنصّ يشرح ذلك (انظر
  //        `game_panel.dart`) — لا يُكذب التلميح.
  {
    final alone = hintsFor(
      mode: 'attack',
      role: 'runner',
      phase: 3,
      runnerCount: 1,
    );
    final withTeam = hintsFor(
      mode: 'attack',
      role: 'runner',
      phase: 3,
      runnerCount: 3,
    );
    check(
      'هارب وحيد م٣: الأعلى للإنقاذ (النصّ لا يستثنيه)',
      alone['up'] == 'attack:rescue',
      detail: 'وجدنا ${alone['up']}',
    );
    check(
      'هارب مع رفاق م٣: الأعلى للإنقاذ',
      withTeam['up'] == 'attack:rescue',
      detail: 'وجدنا ${withTeam['up']}',
    );
    check(
      'عدد الهاربين لا يغيّر المفتاح (البطاقة للمرحلة وحدها)',
      alone['up'] == withTeam['up'],
      detail: 'وحيد=${alone['up']} · جماعة=${withTeam['up']}',
    );
    // **والمقابل في المرحلة ٤:** الوحيد والجماعة كلاهما «اختفاء» — فالثبات
    // يُقاس على طرفَي الحدّ، لا على طرف واحد.
    final aloneAtFour = hintsFor(
      mode: 'attack',
      role: 'runner',
      phase: 4,
      runnerCount: 1,
    );
    final teamAtFour = hintsFor(
      mode: 'attack',
      role: 'runner',
      phase: 4,
      runnerCount: 3,
    );
    check(
      'هارب وحيد م٤: الأعلى للاختفاء',
      aloneAtFour['up'] == 'attack:invisibility',
      detail: 'وجدنا ${aloneAtFour['up']}',
    );
    check(
      'عدد الهاربين لا يغيّر المفتاح في م٤ إما',
      aloneAtFour['up'] == teamAtFour['up'],
      detail: 'وحيد=${aloneAtFour['up']} · جماعة=${teamAtFour['up']}',
    );
  }

  // ٤ — **الحارس يبقى على الإخفاء في المراحل كلها.** فلو شمل الشرط الحارس
  //      لَصار يُوعَد بإنقاذ لا يملكه.
  {
    for (final phase in [1, 2, 3, 4, 5]) {
      final hints = hintsFor(mode: 'attack', role: 'guardian', phase: phase);
      check(
        'حارس م$phase: الأعلى للإخفاء دائماً',
        hints['up'] == 'attack:invisibility',
        detail: 'وجدنا ${hints['up']}',
      );
    }
  }

  // ٥ — **اليمين يبدّل الوضع في كل الحالات.** وهذا الشرط الوحيد الذي لم يتغيّر
  //      بتغيّر الدور أو الوضع أو المرحلة.
  {
    for (final mode in ['attack', 'defense']) {
      for (final role in ['runner', 'guardian']) {
        for (final phase in [1, 3, 5]) {
          final hints = hintsFor(mode: mode, role: role, phase: phase);
          if (hints['right'] != 'right:toggle_mode') {
            check('اليمين يبدّل الوضع دائماً', false, detail: '$mode/$role/$phase');
          }
        }
      }
    }
    check('اليمين يبدّل الوضع دائماً (١٢ حالة)', true);
  }

  // ٦ — **ولا تلميح بلا دور.** اللقطة تصل قبل اختيار الدور، وتلميحٌ افتراضي
  //      هنا يعِد بفعل لا يُنفَّذ — وهو العطل نفسه بصورة أصغر.
  {
    for (final role in [null, 'spectator']) {
      final hints = hintsFor(mode: 'attack', role: role, phase: 1);
      check(
        'دور «${role ?? 'غير محدد'}»: لا تلميح إطلاقاً',
        hints.values.every((key) => key == null),
        detail: '$hints',
      );
    }
  }

  // ٧ — **كل مفتاح يُنتجه المنطق له نصّ في اللوحة.** وهذا يمنع مفتاحاً يعود
  //      فيسقط على الفرع الافتراضي «لتبديل الوضع» صامتاً — وهو أسوأ من غياب
  //      التلميح لأنه يقول فعلاً خاطئاً بثقة.
  {
    final producedKeys = <String>{};
    for (final mode in ['attack', 'defense']) {
      for (final role in ['runner', 'guardian']) {
        for (final phase in [1, 2, 3, 4, 5]) {
          producedKeys.addAll(
            hintsFor(mode: mode, role: role, phase: phase)
                .values
                .whereType<String>(),
          );
        }
      }
    }
    const expectedKeys = {
      'right:toggle_mode',
      'defense:move_forward',
      'defense:move_backward',
      'defense:next_region',
      'attack:invisibility',
      'attack:rescue',
      'attack:attack',
      'attack:speed',
    };
    final missing = expectedKeys.difference(producedKeys);
    final extra = producedKeys.difference(expectedKeys);
    check(
      'المفاتيح المُنتَجة تطابق المعلَنة (٨ مفاتيح)',
      missing.isEmpty && extra.isEmpty,
      detail: 'ناقص: $missing · زائد: $extra',
    );
    check(
      'عدد المفاتيح المُنتَجة ٨',
      producedKeys.length == 8,
      detail: 'وجدنا ${producedKeys.length}: $producedKeys',
    );
  }

  // ٨ — **الترتيب ثابت ويحمل الأربعة.** وإلا سقط تلميح من الإعلان بصمت.
  {
    check(
      'ترتيب التلميح أربعة اتجاهات',
      darkIslandGestureHintOrder.length == 4,
      detail: '$darkIslandGestureHintOrder',
    );
    check(
      'الترتيب يحمل الأعلى والأسفل واليسار واليمين',
      darkIslandGestureHintOrder.toSet().containsAll(
        {'up', 'down', 'left', 'right'},
      ),
    );
  }

  // ٩ — **اللوحة تسأل المنطق ولا تكتب نسخة منه.** فليسقط العقد إن عاد النصّ
  //      الثابت إلى الودجة.
  {
    final panel = _panelSource();
    check(
      'اللوحة تستدعي `darkIslandGestureHintKey`',
      panel.contains('darkIslandGestureHintKey('),
      detail: 'التلميح مكتوب في الودجة لا في القاعدة',
    );
    check(
      'النصّ الثابت القديم أُزيل من الودجة',
      !panel.contains('اسحب بإصبع أو بإصبعين إلى الأعلى أو الأسفل للحركة أو البطاقة'),
      detail: 'النصّ الذي يُعلن الأفعال الأربعة بصيغة واحدة عاد',
    );
    check(
      'اللوحة تُعلن التلميح عند تبديل الوضع',
      panel.contains('_announceGestureHint()'),
      detail: 'لا إعلان تلميح عند تبديل الوضع ⇒ اللاعب لا يعرف الفعل الجديد',
    );
    check(
      'التلميح من مصدر واحد لا نسختين',
      // **وكان الشرط يقيس وجود بانيَين** (`_gestureHintList()` **و**
      // `_gestureHintSummary()`) — وذاك كان صحيحاً حين كان للشرح صندوقان في
      // اللوحة (نصٌّ يُقرأ بالتنقّل، وإعلانٌ بالطلب). وقد أُزيل الصندوق بقرار
      // المالك، فصار الباني الثاني **ميتاً وحُذف**. والشرط الآن يقيس ما يعنيه
      // «مصدر واحد» فعلاً: بانيةٌ واحدة، **ولا بانية ثانية تُعاد**.
      panel.contains('_gestureHintList(') &&
          !panel.contains('_gestureHintSummary('),
      detail: 'التلميح يُبنى في أكثر من موضع ⇒ تفترق النسخ عند أول تعديل',
    );
  }

  if (failures > 0) {
    print('\n$failures فحصاً سقط من تلميح الإيماءات.');
    throw StateError('$failures فحصاً سقط');
  }
  print('\nكل فحوص تلميح الإيماءات مرّت.');
}

String _panelSource() {
  final file = File(
    'lib/src/features/games/imported/dark-island/game_panel.dart',
  );
  return file.readAsStringSync();
}
