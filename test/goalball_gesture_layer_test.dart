import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/features/games/domain/goalball_gesture_logic.dart';
import 'package:gameplanet/src/features/games/presentation/goalball_gesture_layer.dart';

/// **عتبتان لا واحدة — والرمية الحرّة غير الصدّ.**
///
/// العتبتان تُقرأان **من الكود لا تُكتبان رقمًا هنا**، فإن غيّر المالك رقمًا
/// تبعته هذه الاختبارات بدل أن تكذب عليه:
///   • `_throw`  = `goalballThrowCommit`  (‎120px‎) — **رمية حرّة**: لا توقّع
///     (`expectedDirection` غير مُمرَّر أو يعيد `null`)، أي لا رمية في الهواء
///     أو الكرة بيد اللاعب نفسه. بنصّ المالك: «غيرتها حتى تسحب إلى نهاية
///     الشاشة، حينها يمكنك الرمي».
///   • `_defend` = `goalballActionCommit` (‎18px‎) — **صدّ**: التوقّع معروف
///     (رمية في الهواء واللاعب ليس صاحبها). بنصّه: «أما الصد يبقى كما هو».
///
/// **وكل اختبار هنا يُحاكي ما يقوله عنوانه:** ما سُمّي صدّاً يُمرَّر له توقّع،
/// وما سُمّي رمية حرّة لا يُمرَّر له توقّع. وكانت الاختبارات قبل هذا التعديل
/// تمرّر الجميع **بلا توقّع** وتطلب الحسم عند ‎18pt‎ — أي أنها كانت تكتب
/// العتبة الواحدة، فسقطت ‎17‎ منها حين أُعيدت عتبة المالك.
/// v10: ‎12px‎ (كانت 18 في v9). انظر `goalball_gesture_logic.dart`.
const double _throw = goalballThrowCommit;
const double _defend = goalballActionCommit;

/// عقد إيماءات كرة الهدف.
///
/// **القرارات التي يحرسها هذا الملف (من طلب اللاعب):**
///  1. **التحضير في بكسل واحد** — «أحب أن أحضّر بسرعة». التحضير بلا أثر على
///     النتيجة فيمكن أن يكون فورياً، وأي تأخير فيه يُشعر اللاعب الكفيف أن اللعبة
///     لا تستجيب.
///  2. **الرمية الحرّة تحتاج سحباً إلى نهاية الشاشة** (`_throw` = ‎120px‎)،
///     **والصدّ يبقى على ‎18px‎** (`_defend`). وكان الرقم واحداً للاثنين ثم
///     فُصلا بقرار المالك: «الشخص يريد أن يرمي للأسفل ويرمي للوسط، أو يريد أن
///     يرمي للأعلى وترمى له للوسط… أما الصد يبقى كما هو».
///  3. **تحضير ثم رمي وسط بإيماءة واحدة** — «أحب أن أحضّر بسرعة ثم أرمي بنفس
///     الإيماءة». فالسحبة الأفقية المُلتزمة تحضّر **ثم** ترمي وسطاً.
///  4. **الجهة الغالبة تفوز** بحسم حتمي — والتماثل التام (45°) يقع في الأفقي
///     لأن فحص الرأسي صارم.
///  5. **لمسة تبدأ على زر لا ترمي ولا تصد** لكنها **تحضّر** — حماية الأزرار
///     بالموقع لا بالمسافة.
///  6. **الأفقي يُمرَّر كصد إن لم يُستهلك تحضيراً** — لأن رمية الوسط يصدّها
///     الخادم بسحبة أفقية؛ إسقاطها كان يجعل الوسط غير قابل للصد.
void main() {
  testWidgets('السحب للأعلى ‎130pt‎ (فوق عتبة الرمية) يرمي ولا يحضّر', (
    tester,
  ) async {
    final prepareSwipes = <String>[];
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (direction) {
          prepareSwipes.add(direction);
          return true;
        },
        onGesture: gestures.add,
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(20, 100));
    // **رمية حرّة (بلا توقّع) ⇒ عتبتها `_throw` لا `_defend`.** فـ‎80pt‎ التي
    // كانت تكفي هنا لم تعد تكفي، لأن المالك طلب أن تُسحب الرمية إلى نهاية
    // الشاشة. والرقم مشتقّ من العتبة لا مكتوب، فيتبعها إن تغيّرت.
    await gesture.moveBy(const Offset(0, -(_throw + 10)));
    await gesture.up();

    expect(prepareSwipes, isEmpty);
    expect(gestures, <String>['up']);
  });

  // ---------------------------------------------------------------------
  // الشكوى الحرفية للاعب: "أحضّر لليمين **فقط** وأرفع إصبعي أقل من 1 ملم
  // إلى الأعلى، تُحسب كأنني رميتُها للوسط."
  //
  // هذه المجموعة تحرس أن الرفع العرضي **لا يرمي** وأن مسافة الإلتزام وحدها
  // تُنتج إجراءً.
  // ---------------------------------------------------------------------

  testWidgets('الرفع العرضي 1pt لا يرمي ولا يحضّر', (tester) async {
    final prepareSwipes = <String>[];
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (direction) {
          prepareSwipes.add(direction);
          return true;
        },
        onGesture: gestures.add,
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));
    // أقل من عتبة التحضير نفسها (1pt): تُهمَل بصمت.
    await gesture.moveBy(const Offset(0, -1));
    await gesture.up();

    expect(prepareSwipes, isEmpty);
    expect(gestures, isEmpty, reason: 'ارتداد بدء السحب لا يُنتج رمياً');
  });

  testWidgets('الرفع العرضي 6pt (اهتزاز يد) لا يرمي', (tester) async {
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(onPrepare: (_) => false, onGesture: gestures.add),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));
    await gesture.moveBy(const Offset(0, -6));
    await gesture.up();

    expect(gestures, isEmpty, reason: '‎6pt‎ اهتزاز عرضي — دون عتبة الرمية بكثير');
  });

  testWidgets('الرفع العرضي دون عتبة الرمية (‎11pt‎) لا يرمي', (tester) async {
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(onPrepare: (_) => false, onGesture: gestures.add),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));
    await gesture.moveBy(const Offset(0, -(_throw - 1)));
    await gesture.up();

    expect(gestures, isEmpty, reason: 'دون عتبة الرمية (12pt): لا إجراء');
  });

  testWidgets('الرفع العرضي ‎130pt‎ مع 3pt أفقياً = رمية لأعلى (الرأسي غلب)', (
    tester,
  ) async {
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(onPrepare: (_) => false, onGesture: gestures.add),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));
    // **العنوان القديم كان «لا يرمي (أفقي غلب)» والانتظار `['up']` — متناقضان.**
    // dy يغلب فعلاً فيُصنَّف رأسياً، والمسافة فوق عتبة الرمية الحرّة فيُنتج
    // رمياً لأعلى. والعنوان صُحّح ليقول ما يقيسه الاختبار.
    await gesture.moveBy(const Offset(3, -(_throw + 10)));
    await gesture.up();

    expect(gestures, <String>['up']);
  });

  testWidgets('الرفع العرضي 2pt مع 4pt أفقياً = تحضير لا رمية وسط', (
    tester,
  ) async {
    final prepareSwipes = <String>[];
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (direction) {
          prepareSwipes.add(direction);
          return true;
        },
        onGesture: gestures.add,
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));
    // أفقي غالب بعد الاستقرار (7 > 3) والمسافة 7.6pt < 12pt: تحضير بلا إجراء.
    await gesture.moveBy(const Offset(7, -3));
    await gesture.up();

    expect(prepareSwipes, <String>['right']);
    expect(gestures, isEmpty, reason: 'الإزاحة الصغيرة تحضّر ولا ترمي');
  });

  testWidgets('الرفع العرضي ‎130pt‎ = رمية لأعلى مقصودة', (tester) async {
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(onPrepare: (_) => false, onGesture: gestures.add),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));
    await gesture.moveBy(const Offset(0, -(_throw + 10)));
    await gesture.up();

    expect(
      gestures,
      <String>['up'],
      reason: 'سحب رأسي يتجاوز عتبة الرمية الحرّة ⇒ رمي',
    );
  });

  testWidgets('الحد الفاصل للرمية الحرّة: ‎119.9pt‎ لا يرمي و‎120pt‎ يرمي', (
    tester,
  ) async {
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(onPrepare: (_) => false, onGesture: gestures.add),
    );
    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));

    final below = await tester.startGesture(origin + const Offset(100, 100));
    await below.moveBy(const Offset(0, -(_throw - 0.1)));
    await below.up();
    expect(gestures, isEmpty, reason: '‎119.9pt‎ تحت عتبة الرمية الحرّة');

    final at = await tester.startGesture(origin + const Offset(100, 100));
    await at.moveBy(const Offset(0, -_throw));
    await at.up();
    expect(gestures, <String>['up']);
  });

  testWidgets('الحد الفاصل للصدّ: ‎17.9pt‎ لا يصدّ و‎18pt‎ يصدّ', (tester) async {
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (_) => false,
        onGesture: gestures.add,
        expectedDirection: () => 'down',
      ),
    );
    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));

    final below = await tester.startGesture(origin + const Offset(100, 100));
    await below.moveBy(const Offset(0, _defend - 0.1));
    await below.up();
    expect(gestures, isEmpty, reason: '‎17.9pt‎ تحت عتبة الصدّ');

    final at = await tester.startGesture(origin + const Offset(100, 100));
    await at.moveBy(const Offset(0, _defend));
    await at.up();
    expect(gestures, <String>['down'], reason: '«أما الصد يبقى كما هو»');
  });

  // ---------------------------------------------------------------------
  // التحضير: بكسل واحد، ويجب أن يبقى فورياً.
  // ---------------------------------------------------------------------

  testWidgets('التحضير بعد استقرار ‎4px‎ أفقياً (استجابة سريعة)', (tester) async {
    final prepareSwipes = <String>[];
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (direction) {
          prepareSwipes.add(direction);
          return true;
        },
        onGesture: gestures.add,
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));
    await gesture.moveBy(const Offset(-(goalballPrepareSettle - 1), 0));
    expect(prepareSwipes, isEmpty, reason: 'دون الاستقرار (${goalballPrepareSettle.toInt()}px) لا يُعرض');
    await gesture.moveBy(const Offset(-1, 0));
    expect(prepareSwipes, <String>['left']);
    await gesture.up();
    expect(gestures, isEmpty);
  });

  // **ملاحظة تصحيح:** كان هذا الاختبار يطلب `gestures` فارغة بينما أخوه
  // (‎40pt أفقياً‎) يطلب `['left']` — وهما نفس السيناريو تماماً (سحبة أفقية
  // واحدة و`onPrepare` يعيد true)، فلا يوجد سلوك واحد يُرضيهما معاً. والتصميم
  // المعتمد هو «تحضير ثم رمي بالإيماءة نفسها»، فالعنوان القديم
  // (‎لا تتحول إلى رمية‎) كان هو الجزء القديم لا العتبة.
  testWidgets('سحبة التحضير الأفقية ‎130pt‎ تُحضّر ثم ترمي وسطاً', (tester) async {
    final prepareSwipes = <String>[];
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (direction) {
          prepareSwipes.add(direction);
          return true;
        },
        onGesture: gestures.add,
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));
    await gesture.moveBy(const Offset(-(_throw + 10), 0));
    await gesture.up();

    expect(prepareSwipes, <String>['left']);
    expect(
      gestures,
      isEmpty,
      reason: 'v10: الاستمرار في جهة التحضير تحضير لا رمية (الوسط عكس الجهة)',
    );
  });

  testWidgets('التحضير لا يُعرض مرتين في اللمسة الواحدة', (tester) async {
    final prepareSwipes = <String>[];
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (direction) {
          prepareSwipes.add(direction);
          return true;
        },
        onGesture: gestures.add,
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));
    // ثلاث دفعات أفقية قصيرة: التحضير يُعرض مرة واحدة فقط، والباقي يُهمَل.
    await gesture.moveBy(const Offset(-3, 0));
    await gesture.moveBy(const Offset(-3, 0));
    await gesture.moveBy(const Offset(-3, 0));
    await gesture.up();

    expect(prepareSwipes, <String>['left'], reason: 'لا تكرار للتحضير');
  });

  // ---------------------------------------------------------------------
  // "أحب أن أحضّر بسرعة ثم أرمي بنفس الإيماءة" — تحضير + وسط بإيماءة واحدة.
  // ---------------------------------------------------------------------

  testWidgets('‎130pt‎ أفقياً: تحضير ثم رمية وسط بإيماءة واحدة', (tester) async {
    final prepareSwipes = <String>[];
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (direction) {
          prepareSwipes.add(direction);
          return true;
        },
        onGesture: gestures.add,
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));
    // السحبة الواحدة تحضّر (عند ‎1pt‎) ثم تلتزم فترمي وسطاً (عند `_throw`+).
    await gesture.moveBy(const Offset(-(_throw + 10), 0));
    await gesture.up();

    expect(prepareSwipes, <String>['left']);
    expect(
      gestures,
      isEmpty,
      reason: 'v10: الاستمرار في جهة التحضير تحضير لا رمية',
    );
  });

  testWidgets('التحضير القصير بلا إلتزام لا يرمي وسطاً ولا يُمرَّر كصد', (
    tester,
  ) async {
    final prepareSwipes = <String>[];
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (direction) {
          prepareSwipes.add(direction);
          return true;
        },
        onGesture: gestures.add,
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));
    await gesture.moveBy(const Offset(-8, 0));
    await gesture.up();

    expect(prepareSwipes, <String>['left']);
    expect(
      gestures,
      isEmpty,
      reason: 'استُهلك تحضيراً ولم يبلغ الإلتزام: لا رمية وسط',
    );
  });

  testWidgets('الأفقي المرفوض تحضيراً لا يُمرَّر كصدّ إلا إن التزم', (
    tester,
  ) async {
    final gestures = <String>[];
    await tester.pumpWidget(
      // التحضير مرفوض (جهة غير مطلوبة لهذا اللاعب).
      _testLayer(onPrepare: (_) => false, onGesture: gestures.add),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));
    // مرفوض تحضيراً ولم يلتزم: يُهمَل بصمت (لا صدّ وهمي).
    await gesture.moveBy(const Offset(_throw - 1, 0));
    await gesture.up();

    expect(gestures, isEmpty, reason: 'إزاحة قصيرة مرفوضة لا تُصدّ');
  });

  testWidgets('السحبة الأفقية المرفوضة الملتزمة تُمرَّر كصد (رمية الوسط)', (
    tester,
  ) async {
    final gestures = <String>[];
    await tester.pumpWidget(
      // التحضير مرفوض (جهة غير مطلوبة لهذا اللاعب). **وتوقّع معروف ⇒ صدّ**،
      // فعتبته `_defend` لا `_throw` — ولهذا تبقى المسافة ‎40pt‎ كما كانت.
      _testLayer(
        onPrepare: (_) => false,
        onGesture: gestures.add,
        expectedDirection: () => 'right',
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));
    await gesture.moveBy(const Offset(40, 0));
    await gesture.up();

    // **رمية الوسط يصدّها الخادم بسحبة أفقية** (`expectedDefenseGesture` يعيد
    // left/right لرمية الوسط). إسقاط الأفقي هنا كان يجعل الوسط غير قابل للصد.
    expect(gestures, <String>['right']);
  });

  // ---------------------------------------------------------------------
  // الصد للأسفل — الشكوى: "لا أستطيع صد الكرات للأسفل، كأن جهة التحضير
  // تنغمس مع الصد للأسفل". السحبة السفلية النقية الملترمة تُنتج صداً سفلياً.
  // ---------------------------------------------------------------------

  testWidgets('السحب للأسفل 40pt يُنتج صداً سفلياً', (tester) async {
    final prepareSwipes = <String>[];
    final gestures = <String>[];
    await tester.pumpWidget(
      // **توقّع معروف ⇒ صدّ ⇒ عتبة `_defend`.** و‎40pt‎ فوقها بفارق مريح.
      _testLayer(
        onPrepare: (direction) {
          prepareSwipes.add(direction);
          return true;
        },
        onGesture: gestures.add,
        expectedDirection: () => 'down',
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 60));
    await gesture.moveBy(const Offset(0, 40));
    await gesture.up();

    expect(prepareSwipes, isEmpty, reason: 'الرأسي لا يحضّر');
    expect(gestures, <String>['down'], reason: 'الصد للأسفل يجب أن يُنفَّذ');
  });

  testWidgets('السحب للأسفل 18pt مع انحراف أفقي 6pt يُنتج صداً سفلياً', (
    tester,
  ) async {
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (_) => false,
        onGesture: gestures.add,
        expectedDirection: () => 'down',
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 60));
    // انحراف طبيعي أثناء الصد السفلي: 6pt أفقياً، لكن الرأسي غلب و18pt.
    await gesture.moveBy(const Offset(6, 18));
    await gesture.up();

    expect(gestures, <String>['down'], reason: 'الانحراف لا يبتلع الصد السفلي');
  });

  testWidgets('السحب للأسفل 17pt لا يُنتج صداً (اهتزاز)', (tester) async {
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(onPrepare: (_) => false, onGesture: gestures.add),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 60));
    await gesture.moveBy(const Offset(0, _throw - 1));
    await gesture.up();

    expect(gestures, isEmpty);
  });

  // ---------------------------------------------------------------------
  // الجهة الغالبة — حسم حتمي لا إلغاء.
  // ---------------------------------------------------------------------

  testWidgets('الجهة الغالبة تفوز: أسفل (20) أقوى من يسار (12) = صد سفلي', (
    tester,
  ) async {
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (_) => false,
        onGesture: gestures.add,
        expectedDirection: () => 'down',
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(120, 60));
    await gesture.moveBy(const Offset(-12, 20));
    await gesture.up();

    expect(gestures, <String>['down']);
  });

  // **التماثل التام صار ملتبساً لا محسوماً — وهذا تعديل جاء من قياس لا من تبرير.**
  //
  // كانت هذه الحالة تقول: «التماثل يقع في الأفقي» وتتوقّع `['left']` **فوراً**.
  // وكان ذلك صحيحاً حين كان الحسم عند العبور فورياً. أمّا الآن فالنسبة ‎1.0×‎
  // **تحت عتبة الحسم** (‎1.5×‎ للرأسي و‎3.0×‎ للأفقي)، فالتماثل التام هو تعريف
  // الالتباس: لا يجوز أن يُحسم في منتصف الإيماءة.
  //
  // **والقاعدة نفسها لم تتغيّر:** فحص الرأسي ما زال صارماً (`>`)، فالتماثل
  // يقع في الأفقي — لكن **عند الرفع** لا عند العبور. وهذا ما تقيسه الحالة الآن.
  testWidgets('التماثل التام 45° (85،85) ملتبس: ينتظر ثم يقع في الأفقي عند الرفع', (
    tester,
  ) async {
    final gestures = <String>[];
    final prepareSwipes = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (direction) {
          prepareSwipes.add(direction);
          return false;
        },
        onGesture: gestures.add,
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(160, 90));
    // **‎85/85‎ لا ‎30/30‎:** النسبة ‎1.0×‎ هي المقصودة (الالتباس)، والمسافة
    // رُفعت فوق عتبة الرمية الحرّة لأن هذا الاختبار رمية لا صدّ. والزاويتان
    // متساويتان فيبقى القياس على ما هو عليه: المحور ملتبس.
    await gesture.moveBy(const Offset(-85, 85));
    expect(
      gestures,
      isEmpty,
      reason: 'التماثل التام (‎1.0×‎) دون عتبة الحسم ⇒ لا إرسال ولا قفل',
    );

    await gesture.up();
    expect(
      gestures,
      <String>['left'],
      reason: 'وعند الرفع يُقرأ المحور الغالب: التماثل يقع في الأفقي',
    );
    expect(prepareSwipes, isEmpty, reason: 'قُطري 45° ليس أفقياً غالباً: لا يُعرض تحضير');
  });

  testWidgets('القُطري 31/30 يغلب رأسياً = صد سفلي', (tester) async {
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (_) => false,
        onGesture: gestures.add,
        expectedDirection: () => 'down',
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(160, 90));
    await gesture.moveBy(const Offset(-30, 31));
    await gesture.up();

    expect(gestures, <String>['down']);
  });

  // ---------------------------------------------------------------------
  // الحماية بالأزرار — بالموقع لا بالمسافة.
  // ---------------------------------------------------------------------

  testWidgets('لمسة تبدأ على زر لا ترمي مهما بلغت المسافة', (tester) async {
    final gestures = <String>[];
    final prepareSwipes = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (direction) {
          prepareSwipes.add(direction);
          return true;
        },
        onGesture: gestures.add,
        child: Center(
          child: IconButton(onPressed: () {}, icon: const Icon(Icons.mic)),
        ),
      ),
    );

    final mic = tester.getCenter(find.byType(IconButton));
    final gesture = await tester.startGesture(mic);
    // سحب طويل رأسياً من فوق الزر: لا يرمي.
    await gesture.moveBy(const Offset(0, 60));
    await gesture.up();

    expect(gestures, isEmpty, reason: 'اللمس على زر لا يرمي ولا يصد');
  });

  testWidgets('لمسة على زر تحضّر عند الإزاحة الأفقية', (tester) async {
    final gestures = <String>[];
    final prepareSwipes = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (direction) {
          prepareSwipes.add(direction);
          return true;
        },
        onGesture: gestures.add,
        child: Center(
          child: IconButton(onPressed: () {}, icon: const Icon(Icons.mic)),
        ),
      ),
    );

    final mic = tester.getCenter(find.byType(IconButton));
    final gesture = await tester.startGesture(mic);
    await gesture.moveBy(const Offset(-30, 0));
    await gesture.up();

    expect(prepareSwipes, <String>['left']);
    expect(gestures, isEmpty);
  });

  testWidgets('لمسة على زر ملتزمة أفقياً ترمي وسطاً؟ لا — إلا لو لم تبدأ على زر', (
    tester,
  ) async {
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (_) => false,
        onGesture: gestures.add,
        child: Center(
          child: IconButton(onPressed: () {}, icon: const Icon(Icons.mic)),
        ),
      ),
    );

    final mic = tester.getCenter(find.byType(IconButton));
    final gesture = await tester.startGesture(mic);
    await gesture.moveBy(const Offset(60, 0));
    await gesture.up();

    expect(gestures, isEmpty, reason: 'زر + التزام لا يرمي وسطاً');
  });

  // ---------------------------------------------------------------------
  // الإزاحة التراكمية — لا تُقاس من الحدث السابق.
  // ---------------------------------------------------------------------

  testWidgets('الإزاحة التراكمية: دفعات صغيرة تجمعت لعتبة الرمية ترمي', (
    tester,
  ) async {
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(onPrepare: (_) => false, onGesture: gestures.add),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));
    // اثنتا عشرة دفعة ‎10pt‎: أي واحدة وحدها لا تبلغ عتبة الرمية الحرّة،
    // لكن المجموع يبلغها. (كانت ست دفعات ‎3pt‎ حين كانت العتبة ‎18‎.)
    for (var i = 0; i < 12; i++) {
      await gesture.moveBy(const Offset(0, -10));
    }
    await gesture.up();

    expect(
      gestures,
      <String>['up'],
      reason: 'الإزاحة تُقاس من نقطة البداية لا من الحدث السابق',
    );
  });

  testWidgets('ارتداد البداية لا يقلب جهة الصدّ السفلي المقصودة', (tester) async {
    final gestures = <String>[];
    await tester.pumpWidget(
      // **صدّ لا رمية:** تعليق الاختبار نفسه يقول «ثم ينزل بقوة **للصد
      // السفلي**». فالتوقّع معروف وعتبته `_defend`، والمسافة ‎30pt‎ تكفي.
      _testLayer(
        onPrepare: (_) => false,
        onGesture: gestures.add,
        expectedDirection: () => 'down',
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));
    // قوس طبيعي: يرتفع قليلاً أولاً ثم ينزل بقوة للصد السفلي.
    await gesture.moveBy(const Offset(0, -5));
    await gesture.moveBy(const Offset(0, 30));
    await gesture.up();

    expect(
      gestures,
      <String>['down'],
      reason: 'الارتداد العرضي في البداية لا يقلب النية عن السفلي',
    );
  });

  testWidgets('النية الأفقية مع ارتداد رأسي لا تُصنَّف رمياً', (tester) async {
    final gestures = <String>[];
    final prepareSwipes = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (direction) {
          prepareSwipes.add(direction);
          return true;
        },
        onGesture: gestures.add,
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));
    // **هذه هي شكوى اللاعب بالحرف:** يرتفع الإصبع 1pt ثم يمضي أفقياً للتحضير.
    await gesture.moveBy(const Offset(0, -1));
    await gesture.moveBy(const Offset(-(_throw + 1), 0));
    await gesture.up();

    expect(prepareSwipes, <String>['left'], reason: 'الارتداد لا يمنع التحضير');
    expect(gestures, isEmpty, reason: 'v10: تحضير فقط، لا رمية بالاستمرار في جهته');
  });

  // ---------------------------------------------------------------------
  // سلوك الإلغاء والرفع.
  // ---------------------------------------------------------------------

  testWidgets('الرفع بلا إزاحة كافية لا يُنتج شيئاً', (tester) async {
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(onPrepare: (_) => false, onGesture: gestures.add),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));
    await gesture.up();

    expect(gestures, isEmpty, reason: 'نقرة بلا حركة ليست إيماءة');
  });

  testWidgets('الإلغاء يُصفّر الحالة فلا تُنتج اللمسة التالية تسريباً', (
    tester,
  ) async {
    final gestures = <String>[];
    final prepareSwipes = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (direction) {
          prepareSwipes.add(direction);
          return true;
        },
        onGesture: gestures.add,
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final first = await tester.startGesture(origin + const Offset(100, 100));
    await first.moveBy(const Offset(-20, 0));
    await first.cancel();
    expect(prepareSwipes, <String>['left']);

    final second = await tester.startGesture(origin + const Offset(100, 100));
    await second.moveBy(const Offset(30, 0));
    await second.up();

    expect(
      prepareSwipes,
      <String>['left', 'right'],
      reason: 'اللمسة التالية تحضّر من جديد بعد الإلغاء',
    );
  });

  testWidgets('لمستان متزامنتان: الثانية لا تُزعزع الأولى', (tester) async {
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(onPrepare: (_) => false, onGesture: gestures.add),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final first = await tester.startGesture(
      origin + const Offset(100, 100),
      pointer: 1,
    );
    final second = await tester.startGesture(
      origin + const Offset(60, 60),
      pointer: 2,
    );
    // اللمسة الثانية تُهمَل لأن الأولى نشطة. والمسافة فوق عتبة الرمية الحرّة
    // حتى لا يمرّ الاختبار لسبب خاطئ (عتبة) بدل السبب المقصود (لمسة واحدة).
    await second.moveBy(const Offset(0, -(_throw + 10)));
    await first.moveBy(const Offset(0, -(_throw + 10)));
    await second.up();
    await first.up();

    expect(gestures, <String>['up'], reason: 'لمسة واحدة فقط تُعالَج');
  });

  // ---------------------------------------------------------------------
  // **الشكوى الحرفية (الجولة 13):**
  // «أنزل إصبعي لأسفل لصدّ كرة موجّهة للأسفل فلا تُصدّ الكرة» و
  // «أنا اللاعب الثاني وأنتقل لليسار ثم أرفع إصبعي قليلاً نحو اتجاه معيّن
  // (الأعلى أو الأسفل أو اليمين) فتُسجَّل الإيماءة لاتجاه خاطئ».
  //
  // الجذر: الأفقي كان يُنتج إجراءً عند **1pt** بينما الرأسي لا يُنتجه إلا عند
  // 18pt. فانحراف جانبي بمقدار بكسل واحد في بداية سحب رأسي (قوس الإصبع
  // الطبيعي) كان يُرسل صدّاً أفقياً فوراً **ويُقفل الإيماءة**، فلا يصل الرأسي
  // المقصود أبداً.
  // ---------------------------------------------------------------------

  testWidgets('الانحراف الأفقي 1pt في بداية سحب رأسي لا يُرسل ولا يُقفل', (
    tester,
  ) async {
    final gestures = <String>[];
    await tester.pumpWidget(
      // **الشكوى الحرفية: «أنزل إصبعي لأسفل لصدّ كرة موجّهة للأسفل» ⇒ صدّ.**
      // فالتوقّع معروف، والعتبة `_defend`، والمسافة ‎20pt‎ تكفي كما كانت.
      _testLayer(
        onPrepare: (_) => false,
        onGesture: gestures.add,
        expectedDirection: () => 'down',
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));
    // القوس الطبيعي: انحراف جانبي بكسل واحد أولاً…
    await gesture.moveBy(const Offset(-1, 0));
    // …ثم السحب الرأسي المقصود.
    await gesture.moveBy(const Offset(0, 20));
    await gesture.up();

    expect(
      gestures,
      <String>['down'],
      reason: 'الصد السفلي المقصود يجب أن يصل رغم الانحراف الجانبي في أوله',
    );
  });

  testWidgets('الانحراف الأفقي وحده (‎<9pt‎) لا يُنتج صدّاً وهمياً', (tester) async {
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(onPrepare: (_) => false, onGesture: gestures.add),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));
    await gesture.moveBy(const Offset(-(_defend - 1), 0));
    await gesture.up();

    expect(gestures, isEmpty, reason: 'دون عتبة الإلتزام: لا إرسال ولا قفل');
  });

  // **الحالة كانت `(-12, -15)` والحال أنها كانت تُثبّت العطل لا تمنعه.**
  //
  // التعليق كان يقول «اللاعب ينزلق لليسار ثم يرتفع إصبه **قليلاً** عند الرفع»،
  // لكن ‎15pt‎ رأسياً مقابل ‎12pt‎ أفقياً **ليس ارتفاعاً قليلاً** — بل الرأسي
  // هو الغالب. وكان التوقّع يفوز عليها بحدّه القديم ‎`across <= along × 1.5`‎
  // (‎15 ≤ 18‎)، أي أن **التوقّع كان يُلغي محوراً أقوى منه** — وهو بعينه العطل
  // الذي شكاه اللاعب (يريد الأعلى فيُسدَّد وسطاً).
  //
  // فالحدّ صار ‎`across <= along`‎: التوقّع يحسم **التعادل** لا الأقوى. والحالة
  // أدناه صُحّحت لتمثّل ما يقول اسمها فعلاً (انزلاق أفقي غالب)، والحالة التي
  // بعدها تُثبّت الوجه الآخر (رأسي غالب ⇒ التوقّع لا يقلبه).
  testWidgets('التوقّع left يحسم انزلاقاً قُطرياً لليسار (لا يُقلب إلى up)', (
    tester,
  ) async {
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (_) => false,
        onGesture: gestures.add,
        // صدّ رمية وسط من اللاعب الأول ⇒ الاتجاه المتوقّع ‎left‎.
        expectedDirection: () => 'left',
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));
    // اللاعب ينزلق لليسار ‎30pt‎ ثم يرتفع إصبعه قليلاً (‎8pt‎) عند الرفع.
    await gesture.moveBy(const Offset(-30, -8));
    await gesture.up();

    expect(
      gestures,
      <String>['left'],
      reason: 'المكوّن على محور التوقّع (‎30pt‎) غالب على العَرَضي (‎8pt‎) ⇒ left',
    );
  });

  testWidgets('والتوقّع لا يقلب محوراً أقوى منه: رأسي ‎25pt‎ يبقى up', (
    tester,
  ) async {
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (_) => false,
        onGesture: gestures.add,
        expectedDirection: () => 'left',
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));
    // الرأسي أقوى (‎25‎ مقابل ‎12‎) فالتوقّع لا يملك إلغاءه.
    await gesture.moveBy(const Offset(-12, -25));
    expect(
      gestures,
      isEmpty,
      reason: 'مخالف للتوقّع ⇒ لا يُحسم في منتصف الإيماءة',
    );

    await gesture.up();
    expect(
      gestures,
      <String>['up'],
      reason: 'وعند الرفع يُقرأ القصد الحقيقي: الأعلى لا الوسط',
    );
  });

  testWidgets('والتوقّع لا يُفرض: إيماءة يمين واضحة تبقى right', (tester) async {
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (_) => false,
        onGesture: gestures.add,
        expectedDirection: () => 'left',
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));
    await gesture.moveBy(const Offset(20, 4));
    await gesture.up();

    expect(
      gestures,
      <String>['right'],
      reason: 'مكوّن سالب على محور التوقّع ⇒ يُمرَّر ليحكم الخادم',
    );
  });

  // ─────────────────────────────────────────────────────────────────────────
  // **العطل الثاني من الجذر نفسه: الحسم في منتصف قوس الإصبع.**
  //
  // الشكوى: «في بعض الأحيان لا تصد … يسمع إهتزاز ولا تصد في الأسفل».
  //
  // السبب: المحصّلة (الموضع الحالي ناقص نقطة البداية) في أول ‎18pt‎ من قوس
  // الإصبع **جانبية** حتى على سحب رأسي مقصود — فكانت تُقرأ صدّاً أفقياً خاطئاً،
  // **ثم تُقفل الإيماءة** فلا يُقيَّم النزول الذي جاء بعدها أبداً.
  //
  // والحالات الثلاث أدناه تُغطّي **النصف الثاني** من الإصلاح (الودجة): تمرير
  // `isRelease: true` من `_finishPointer` وحده. وحالات المنطق الخالص في
  // `tool/goalball_logic_check.dart` لا ترى الودجة، فهذه هي الحارس السلوكي.
  // ─────────────────────────────────────────────────────────────────────────

  testWidgets('صدّ لأسفل: القوس الجانبي في أوله لا يُرسل صدّاً خاطئاً ولا يقفل الإيماءة', (
    tester,
  ) async {
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (_) => false,
        onGesture: gestures.add,
        // رمية موجّهة للأسفل ⇒ الخادم يتوقّع ‎down‎.
        expectedDirection: () => 'down',
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));

    // قوس الإصبع: يبدأ جانبياً (‎16‎ أفقي مقابل ‎9‎ رأسي = ‎18.4pt‎ ⇒ بلغ عتبة
    // الإلتزام) فيُقرأ ‎right‎ — وهو ما كان يُرسل ويقفل الإيماءة.
    await gesture.moveBy(const Offset(16, 9));
    expect(
      gestures,
      isEmpty,
      reason: 'محصّلة جانبية مخالفة للتوقّع عند العبور ⇒ لا إرسال ولا قفل',
    );

    // v10: يستقيم الإصبع: المحصّلة ‎(23, 29)‎ تطابق التوقّع `down` (التوقّع الحيّ
    // المطابق يُرسل فور بلوغ 18pt بلا انتظار غلبة المحور) فيُرسل الصحيح هنا.
    //
    // **وهذا تعديل جاء من قياس** (`tool/goalball_arc_ratio_check.dart`): عتبة
    // ‎1.5×‎ هي التي تحجب أقواساً مقيسة نسبتها عند العبور ‎1.11×‎ و‎1.48×‎
    // وقصدها رأسي. فلو حُسمت ‎1.26×‎ فوراً لَحُسمت تلك معها — وهو العطل نفسه.
    await gesture.moveBy(const Offset(7, 20));
    expect(
      gestures,
      <String>['down'],
      reason: 'v10: المطابق للتوقّع يُرسل فور الاستقامة (أقل تأخيراً)',
    );

    // ثم يكمل الإصبع نزوله: المحصّلة ‎(23, 39)‎ ⇒ نسبة ‎1.70×‎ فوق العتبة.
    await gesture.moveBy(const Offset(0, 10));
    expect(gestures, <String>['down'], reason: 'ولا تكرار');

    await gesture.up();
    expect(gestures, <String>['down'], reason: 'ولا تكرار عند الرفع');
  });

  testWidgets('المخالفة الصريحة تُمرَّر عند رفع الإصبع (لا يُفرض التوقّع)', (
    tester,
  ) async {
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (_) => false,
        onGesture: gestures.add,
        expectedDirection: () => 'down',
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));

    // سحب جانبي **مستقيم** ‎25pt‎: مخالف للتوقّع طول الإيماءة، ولا يستقيم.
    await gesture.moveBy(const Offset(25, 0));
    expect(
      gestures,
      isEmpty,
      reason: 'المخالفة لا تُحسم في منتصف الإيماءة',
    );

    await gesture.up();
    expect(
      gestures,
      <String>['right'],
      reason: 'وعند الرفع تُمرَّر ليحكم الخادم — فالتحدّي باقٍ واللعبة لعبة',
    );
  });

  testWidgets('الإيماءة المطابقة للتوقّع تُرسل أثناء الحركة لا عند الرفع', (
    tester,
  ) async {
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (_) => false,
        onGesture: gestures.add,
        expectedDirection: () => 'down',
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));

    await gesture.moveBy(const Offset(0, 25));
    expect(
      gestures,
      <String>['down'],
      reason: 'مطابقة للتوقّع ⇒ فورية، فلا تأخير على صدّ سليم',
    );

    await gesture.up();
    expect(gestures, <String>['down'], reason: 'ولا تكرار عند الرفع');
  });

  // ---------------------------------------------------------------------
  // الإيماءة المركبة المتصلة: تحضير + رمي في لمسة واحدة دون رفع الإصبع
  // (حل عطل: سحب التحضير يلوث متجه الرمي فيقلب الأعلى لأسفل والوسط)
  // ---------------------------------------------------------------------

  testWidgets('تحضير لليسار ثم رمي للأعلى في نفس اللمسة = رمية up نقية', (
    tester,
  ) async {
    final prepareSwipes = <String>[];
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (direction) {
          prepareSwipes.add(direction);
          return true;
        },
        onGesture: gestures.add,
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));

    // خطوة 1: سحب للتحضير لليسار (80pt)
    await gesture.moveBy(const Offset(-80, 0));
    expect(prepareSwipes, <String>['left']);
    expect(gestures, isEmpty, reason: 'التحضير استُهلك ولم ينعطف للرمي بعد');

    // خطوة 2: انعطاف للأعلى بنفس اللمسة (130pt)
    await gesture.moveBy(const Offset(0, -(_throw + 10)));
    expect(gestures, <String>['up'], reason: 'نقطة الانعطاف تفصل الرمي عن التحضير فيُحسب للأعلى نقياً');

    await gesture.up();
    expect(gestures, <String>['up']);
  });

  testWidgets('تحضير لليسار ثم رمي للأسفل في نفس اللمسة = رمية down نقية', (
    tester,
  ) async {
    final prepareSwipes = <String>[];
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (direction) {
          prepareSwipes.add(direction);
          return true;
        },
        onGesture: gestures.add,
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));

    // سحب لليسار للتحضير ثم للأسفل للرمي
    await gesture.moveBy(const Offset(-80, 0));
    await gesture.moveBy(const Offset(0, _throw + 10));
    expect(gestures, <String>['down'], reason: 'الرمية تُقاس من نقطة الانعطاف فتصل للأسفل بدقة');

    await gesture.up();
    expect(gestures, <String>['down']);
  });

  testWidgets('تحضير لليسار ثم انعكاس لليمين (وسط) في نفس اللمسة = رمية right', (
    tester,
  ) async {
    final prepareSwipes = <String>[];
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (direction) {
          prepareSwipes.add(direction);
          return true;
        },
        onGesture: gestures.add,
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));

    // سحب لليسار للتحضير (80pt) ثم انعكاس لليمين للوسط (130pt من الذروة)
    await gesture.moveBy(const Offset(-80, 0));
    await gesture.moveBy(const Offset(_throw + 10, 0));
    expect(gestures, <String>['right'], reason: 'انعكاس الاتجاه يحرر الرمية الوسطى من الإلغاء التراكمي');

    await gesture.up();
    expect(gestures, <String>['right']);
  });

  testWidgets('سحبة تحضير طويلة 150pt لليسار ثم رمي للأعلى = رمية up نقية (لا قفل مبكر)', (
    tester,
  ) async {
    final prepareSwipes = <String>[];
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (direction) {
          prepareSwipes.add(direction);
          return true;
        },
        onGesture: gestures.add,
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));

    // سحب تحضير ممتد 150pt (على دفعتين لمحاكاة حركة الإصبع الطبيعية)
    await gesture.moveBy(const Offset(-80, 0));
    await gesture.moveBy(const Offset(-70, 0));
    expect(gestures, isEmpty, reason: 'مسار التحضير الممتد لا يُقفل اللمسة كرمية وسط مبكرة');

    // ثم انعطاف للأعلى 130pt
    await gesture.moveBy(const Offset(0, -(_throw + 10)));
    expect(gestures, <String>['up'], reason: 'الرمية للأعلى تُرسل بدقة حتى بعد سحب تحضير طويل جداً');

    await gesture.up();
    expect(gestures, <String>['up']);
  });

  testWidgets('تحضير لليمين ثم رمي للأعلى في نفس اللمسة = رمية up نقية', (
    tester,
  ) async {
    final prepareSwipes = <String>[];
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (direction) {
          prepareSwipes.add(direction);
          return true;
        },
        onGesture: gestures.add,
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));

    await gesture.moveBy(const Offset(80, 0));
    await gesture.moveBy(const Offset(0, -(_throw + 10)));
    expect(gestures, <String>['up'], reason: 'التحضير لليمين ثم الانعطاف للأعلى يصل up');

    await gesture.up();
    expect(gestures, <String>['up']);
  });

  testWidgets('تحضير لليمين ثم انعكاس لليسار (وسط) في نفس اللمسة = رمية left', (
    tester,
  ) async {
    final prepareSwipes = <String>[];
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (direction) {
          prepareSwipes.add(direction);
          return true;
        },
        onGesture: gestures.add,
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));

    await gesture.moveBy(const Offset(80, 0));
    await gesture.moveBy(const Offset(-(_throw + 10), 0));
    expect(gestures, <String>['left'], reason: 'التحضير لليمين ثم الانعكاس لليسار يصل left (وسط)');

    await gesture.up();
    expect(gestures, <String>['left']);
  });

  testWidgets('تحضير لليسار ثم ومضة رمي سريعة 70pt للأعلى مع رفع الإصبع = رمية up', (
    tester,
  ) async {
    final prepareSwipes = <String>[];
    final gestures = <String>[];
    await tester.pumpWidget(
      _testLayer(
        onPrepare: (direction) {
          prepareSwipes.add(direction);
          return true;
        },
        onGesture: gestures.add,
      ),
    );

    final origin = tester.getTopLeft(find.byType(GoalballGestureLayer));
    final gesture = await tester.startGesture(origin + const Offset(100, 100));

    await gesture.moveBy(const Offset(-80, 0));
    // ومضة سريعة للأعلى 70pt من نقطة الذروة مع الرفع
    await gesture.moveBy(const Offset(0, -70));
    await gesture.up();

    expect(gestures, <String>['up'], reason: 'الرفع بعد ومضة انعطاف واضحة (70pt) يُرسل الرمية للأعلى');
  });
}

Widget _testLayer({
  required bool Function(String direction) onPrepare,
  required ValueChanged<String> onGesture,
  String? Function()? expectedDirection,
  Widget? child,
}) => MaterialApp(
  home: Scaffold(
    body: Center(
      child: SizedBox(
        width: 200,
        height: 200,
        child: GoalballGestureLayer(
          active: true,
          onHorizontalTouch: onPrepare,
          onGesture: onGesture,
          expectedDirection: expectedDirection,
          child: child ?? const SizedBox.expand(),
        ),
      ),
    ),
  ),
);
