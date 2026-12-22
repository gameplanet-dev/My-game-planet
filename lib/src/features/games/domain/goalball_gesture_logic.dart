// منطق إيماءات كرة الهدف — **خالص، بلا Flutter**.
//
// **لماذا ملف منفصل؟** كان القرار (العتبات وحسم الاتجاه) مكتوباً داخل ودجة
// `GoalballGestureLayer` ومُعاد كتابته يدوياً في `tool/goalball_logic_check.dart`.
// ونسختان مكتوبتان يدوياً تتباعدان حتماً: تُعدَّل الودجة وتبقى المرآة تحرس
// عقداً ميتاً فتبدو التغطية قائمة وهي وهم. الآن المنطق هنا مرة واحدة:
// الودجة تستدعيه، والمرآة **تستورده** — فلا يمكن أن تتباعدا.
//
// لهذا لا يُستورد هنا `dart:ui` ولا `package:flutter`: `tool/…check.dart` يُشغَّل
// بـ`dart run` بلا محرك Flutter، فلو دخل `Offset` هنا لما استطاع استيراده.
// الإزاحة تصل كعددين (`dx`, `dy`) وهذا كل ما يحتاجه القرار.
import 'dart:math' as math;

// ───────────────────────────────────────────────────────────────────────────
// العتبات: معايرة بالبكسل، ومسافة فيزيائية واحدة على كل الشاشات
// ───────────────────────────────────────────────────────────────────────────
//
// **البكسل المنطقي في Flutter معرَّف بأنه ‎1/160‎ بوصة** — أي ‎0.15875‎ مم — على
// كل الأجهزة مهما اختلفت كثافتها. فالعتبة المكتوبة بالبكسل المنطقي **مسافة
// فيزيائية ثابتة**: ‎18‎ بكسل منطقي = ‎2.86‎ مم على هاتف كثافته ‎1.0‎ وعلى آخر
// كثافته ‎3.5‎ معاً. (البكسل الفيزيائي وحده هو ما يتبدّل: ‎18‎ و‎63‎ على الجهازين.)
//
// ولهذا لا تحتاج العتبة إلى تعديل لكل جهاز: `PointerMoveEvent.localPosition`
// يصل بالبكسل المنطقي أصلاً، فيُقاس بنفس المسافة على الشاشات الحديثة والقديمة.
// الأرقام أدناه مثبَّتة بالمليمتر في التعليقات ليُدقَّق معناها لا رقمها.
const double goalballLogicalPxPerMillimetre = 160 / 25.4; // ≈ 6.2992

/// عتبة **التحضير**: بكسل واحد ‎(≈ 0.16 مم)‎.
///
/// التحضير بلا أثر على النتيجة ويمكن تكراره، فأي تأخير فيه يُشعر اللاعب الكفيف
/// بأن اللعبة لا تستجيب.
const double goalballPrepCommit = 1.0;

/// عتبة **الإلتزام للصدّ** (وأي إيماءة لها توقّع معروف): ‎9‎ بكسل منطقي
/// ‎(≈ 1.43 مم)‎، وتُطبَّق أثناء الحركة وعند رفع الإصبع معاً.
///
/// قصّرنا المسافة المطلوبة للصدّ والرمي والتحضير بطلب اللاعب حتى تكفي حركة
/// إصبع سريعة ودقيقة نحو الجهة المستهدفة دون سحب طويل.
const double goalballActionCommit = 9.0;

/// عتبة **الإلتزام للرمية (أعلى/أسفل/وسط)**: 9 بكسل منطقي (حوالي 1.43 مم).
///
/// تقصر عن ‎12px‎ لتسريع الرمي مع إبقائها فوق ارتدادات ‎6-8px‎ العرضية قبل التحضير وبعده.
const double goalballThrowCommit = 9.0;

/// التحضير يُحسم بعد استقرار سريع جداً (4 بكسل، حوالي 0.63 مم) دون القراءة من
/// أول ارتعاش لمسة (‎1-2px‎)، ثم يُرمى مباشرة في اللمسة نفسها عند بلوغ ‎9px‎.
const double goalballPrepareSettle = 4.0;

/// v10: نسبة غلبة المحور لحسم رمية أعلى/أسفل أو وسط بعد التحضير (من نقطة
/// الذروة). أقل من نسبة الصدّ الأفقية القديمة (3.0) لأن القياس من الذروة لا من
/// بداية اللمسة، فلا قوس جانبي يلوّثه.
const double goalballThrowAxisRatio = 1.25;

/// v10: الرمية الأفقية في لمسة جديدة (بعد تحضير سابق) تحتاج غلبة أعلى لأن قوس
/// الإصبع يبدأ جانبياً حين يريد اللاعب الأعلى أو الأسفل.
const double goalballThrowHorizontalFreeRatio = 3.0;

/// v10: هامش تقديم فتح سلطة التوقّع في العميل (مللي ثانية). العميل يبدأ ساعته
/// عند وصول حدث الرمية والخادم عند إرسالها، فتتأخر نافذة التوقّع عن نافذة
/// الخادم بزمن الشبكة. هذا لا يغيّر نافذة الصدّ الخادمية ولا سرعة الكرة، بل
/// يؤثر فقط في قراءة اتجاه الإصبع.
const double goalballExpectationLeadMs = 200.0;

/// الحد الأدنى لمكوّن الإزاحة على محور **الاتجاه المتوقّع** كي يُمنح اللاعب
/// افتراض حسن النية ‎(≈ 1.43 مم)‎.
///
/// **أقل من عتبة الإلتزام بمرتين عن قصد:** لو ساوتها لما نفع التوقّع شيئاً،
/// لأن الإيماءة القُطرية التي يبلغ مكوّنها المتوقّع ‎18‎ بكسل يبلغ طولها الكلي
/// أكثر من ذلك فتلتزم أصلاً. فقيمتها أن تلتقط **المكوّن الحقيقي** في إيماءة
/// قُطرية طولها الكلي بلغ العتبة من المحور الآخر — وهي الحالة التي يقلب فيها
/// قوس الإصبع الاتجاه على لاعب كفيف.
const double goalballExpectedFloor = 4.5;

/// **النسبة التي يُعتبر عندها أحد المحورين غالباً بوضوح.**
///
/// استعمالها في [goalballAxisIsDecided]: الإيماءة التي سينتج عنها **إجراء
/// رأسي** تُحسم أثناء الحركة حين يبلغ محورها الرأسي ‎1.5×‎ الأفقي — وإلا فهي
/// **ملتبسة** فيُنتظر. **وللإجراء الأفقي نسبة أخرى أعلى** عن قصد
/// ([goalballHorizontalDominanceRatio])، والسبب مقيس في تعليق ذلك الثابت.
///
/// **ولماذا ‎1.5×‎ لا ‎1.0×‎؟** لأن ‎1.0×‎ تعني «أكبر ولو قليلاً»، وأكبر ولو
/// قليلاً ليس دليلاً على قصد: اهتزاز الإصبع ينتج فروقاً صغيرة. و‎1.5×‎ عتبة
/// أثبتت عملياً في هذا الملف أنها لا تُسقط إيماءات صحيحة.
///
/// **وهي منفصلة عن حدّ التوقّع عن قصد.** حدّ التوقّع (`across <= along`) رقم
/// آخر ومعناه آخر: «هل محور التوقّع أقوى من المحور الآخر؟». فلا تُخلط النسبتان.
const double goalballAxisDominanceRatio = 1.5;

/// **النسبة المطلوبة لحسم إجراء أفقي أثناء الحركة — أعلى من الرأسي عن قصد.**
///
/// **لماذا محوران بعتبتين؟** لأن العطل المقيس **غير متماثل**: إصبع اللاعب يبدأ
/// حركته **جانبياً** حين يريد الرأسي — وهو نصّ شكوى اللاعب حرفياً («يدي ذهب
/// إلى الوسط وصعد للأعلى فتُرمى للوسط»). فالمحور الأفقي هو المحور الذي **يفسده
/// بدء القوس**، والقراءة الأفقية في أول الإيماءة ليست دليلاً على قصد أفقي.
/// أما القراءة الرأسية في أول القوس فلم يُشكَ منها، فهي إشارة أنظف.
///
/// **والقياس** (`tool/goalball_arc_ratio_check.dart`، محصّلة عند لحظة العبور
/// ‎18px‎ — وهي اللحظة التي كان الحكم القديم يقفل فيها الإيماءة):
///
/// | المسار | المحصّلة عند العبور | النسبة | القصد الحقيقي |
/// |---|---|---|---|
/// | قوس ‎60°→0°‎ | ‎(-14.0, -12.6)‎ | ‎1.11‎ | `up` |
/// | قوس ‎70°→0°‎ | ‎(-15.6, -10.5)‎ | ‎1.48‎ | `up` |
/// | قوس ‎80°→0°‎ | ‎(-16.8, -8.2)‎ | **‎2.05‎** | `up` |
/// | قوس ‎85°→0°‎ | ‎(-17.3, -7.0)‎ | **‎2.48‎** | `up` |
/// | سحبة وسط صريحة | ‎(-25.0, -6.0)‎ | ‎4.17‎ | `left` |
/// | سحبة وسط صريحة | ‎(-25.0, -8.0)‎ | ‎3.13‎ | `left` |
///
/// **فالجدول يقطع الحل:** عتبة **واحدة** لا تفصل الأقواس (حتى ‎2.48‎) عن
/// السحبات الصريحة (من ‎3.13‎) — فمن جعلها ‎1.5‎ أبقى الأقواس الحادّة تُرسل
/// وسطاً (وهو العطل نفسه)، ومن جعلها ‎3.0‎ أخّر السحبة الصريحة بلا سبب.
/// والحلّ أن تُقرأ العتبة **بحسب المحور الذي سينتج الإجراء**:
/// الأفقي ‎3.0‎ (فوق ‎2.48‎ بهامش)، والرأسي ‎1.5‎.
///
/// **ولا يُبطئ هذا الإيماءات الصريحة:** سحبة وسط مستقيمة (‎-25, -6‎) نسبتها
/// ‎4.17‎ فوق ‎3.0‎ فتُرسل أثناء الحركة كما كانت. المتأثّر وحده السحب الأفقي
/// **الملتبس** (انحرافه الرأسي يبلغ ثلث الأفقي) — وهو بالضبط بدء قوس.
const double goalballHorizontalDominanceRatio = 3.0;

/// هل غلب أحد المحورين الآخر **بوضوح** (‎1.5×‎)، فصار قصد اللاعب مقروءاً؟
///
/// **العطل المقيس الذي جاءت هذه الدالة لإصلاحه.** شكوى اللاعب:
///
/// > «أنا أحضر من اليمين وأريد أن أرمي للأعلى، ولكن يدي جاء بين الوسط
/// > والأعلى … فتُسدَّد إلى الوسط وأنا لا أريد ذلك.»
///
/// **والقياس** (مسارات قوسية، انظر `tool/goalball_arc_ratio_check.dart`):
/// إيماءة قوسها يبدأ بميل ‎60°‎ عن الرأسي ثم يستقيم — أي ينزلق نحو الوسط ثم
/// يرتفع — ومحصّلتها النهائية **رأسية صراحةً**:
///
/// | المسار | المحصّلة عند العبور (‎18px‎) | ما كان يُرسل | الصواب |
/// |---|---|---|---|
/// | قوس ‎45°→0°‎ | ‎(-11.1, -15.3)‎ | `left` ✗ | `up` |
/// | قوس ‎60°→0°‎ | ‎(-14.0, -12.6)‎ | `left` ✗ | `up` |
/// | قوس ‎70°→0°‎ | ‎(-15.6, -10.5)‎ | `left` ✗ | `up` |
///
/// **والسبب:** عند العبور يكون المكوّنان متقاربين (‎14‎ مقابل ‎12.6‎) — أي
/// **ملتبسين** — فيقرأ المحور الغالب `left`، ثم **يُقفل الإيماءة** فلا يُقيَّم
/// الارتفاع الذي جاء بعده أبداً. فالقيمة `left` ليست خطأ قراءة فقط، بل خطأ
/// **توقيت**: الحكم صدر قبل أن يظهر قصد اللاعب.
///
/// **والعلاج:** لا إجراء في منتصف إيماءة ملتبسة. تُترك الإيماءة مفتوحة حتى
/// **يغلب أحد المحورين بوضوح** (وهو ما يحدث بعد بكسلت قليلة من استقامة القوس)
/// أو حتى **رفع الإصبع** — وعندها تُقرأ المحصّلة النهائية كاملةً.
///
/// **ولا يُبطئ هذا الإيماءات الواضحة:** سحبة وسط أفقية صريحة (`40,-2`) تبقى
/// `محسومة` من أول لحظة فتُرسل أثناء الحركة كما كانت. المتأثّر وحده هو القوس
/// الملتبس — وهو بالضبط ما كان يُخطئ.
bool goalballAxisIsDecided(
  double dx,
  double dy, {
  double ratio = goalballAxisDominanceRatio,
}) {
  final horizontal = dx.abs();
  final vertical = dy.abs();
  final high = math.max(horizontal, vertical);
  final low = math.min(horizontal, vertical);
  // إيماءة صفرية لا محور فيها ⇒ لا حسم.
  if (high <= 0) return false;
  return high > low * ratio;
}

/// **النافذة الزمنية التي يُمنح فيها التوقّع حقّه — آخر ٤٠٪ من الرمية.**
///
/// **العطل المقيس الذي جاءت هذه النافذة لإصلاحه.** كان التوقّع يُمنح سلطة
/// كاملة على **طول الإيماءة كلها**، لا في نافذة الصد. والقياس (مسح زوايا
/// بإزاحة ٤٠pt، والقيمة المتوقّعة `up` لأن الخصم رمى للأعلى):
///
/// ```
/// زاوية | المحور الغالب | التوقّع=up (سلطة دائمة)
/// 40°   | up            | up     ← لا انقلاب (التوقّع يوافق الغالب)
/// 45°   | left          | up     ← انقلب!
/// 50°   | left          | up     ← انقلب!
/// 60°   | left          | left   ← لا انقلاب (الغالب يتجاوز النسبة)
/// ```
///
/// **والانقلاب يبدأ عند ‎45°‎ لا عند ‎40°‎.** كنت أُدرج ‎40°‎ خطأً في جدول
/// الانقلاب: عندها ‎dx=-25.7‎ و‎dy=-30.6‎ فالمحور الغالب `up` أصلاً، والتوقّع
/// يوافقه ولا يغيّر شيئاً. والحدّ الحقيقي هو تعادل المكوّنين (‎45°‎): يحكمها
/// المحور الغالب فيقرأها `left`، ويقلبها التوقّع إلى `up`.
///
/// وأثره على اللاعب بلاغان مقيسان:
///  - يريد الرمي للوسط (يسار) فيُرسل `up` بدل `left`.
///  - يريد الرمي للأعلى فتُقرأ `up` **فتطابق توقّع الخادم** فتُرسل **صدّاً**،
///    ثم يرفضها `_handleGoalballGesture` (الكرة ليست بيده) **بصمت تام**.
///
/// **ولماذا النافذة الزمنية لا ضبط الأرقام؟** لأن سلطة التوقّع مشروعة في
/// **لحظة الصدّ وحدها**: الخادم لا يقبل الصدّ إلا في آخر ‎40%‎ من صوت الكرة
/// (`defenseWindowRatio`). وقبل ذلك لا يُرسل اللاعب صدّاً أبداً — بل قد يرمي
/// (إن كانت الكرة بيده، والتوقّع `null` أصلاً) أو **يحضّر**، والتحضير سحب
/// أفقي بطبيعته: منحُ التوقّع سلطة عليه كان يقلبه.
/// فالتوقّع الآن سلطته **مقيَّدة بالنافذة**، وخارجها المحور الغالب وحده يحكم.
///
/// **والقيمة مُطابقة لـ`defenseWindowRatio` في الخادم** (`goalball_tempo.js`)
/// وهي نفسها المستعملة في `_expectedGoalballDefenseDirection`: ‎0.40‎ تعني
/// أن التوقّع يبدأ عند ‎60%‎ من عمر الرمية، أي مع **فتح نافذة الصدّ نفسها** في آخر 40%.
/// فالعميل والخادم يفصلان في اللحظة ذاتها — لا توقّع بلا نافذة، ولا نافذة بلا توقّع.
const double goalballExpectedWindowRatio = 0.40;

/// هل يُمنح التوقّع سلطته الآن، أم أن الرمية ما زالت قبل فتح النافذة؟
///
/// [elapsedMs] عمر الرمية الجارية، و[intervalMs] مدتها الكاملة، و[ratio]
/// نسبة الفتح (‎0.40‎ افتراضاً، مطابقة للخادم).
///
/// **والرمية المجهولة المدة تمنح التوقّع سلطته** ([intervalMs] غير صالح):
/// غياب المدة عطلٌ في البيانات لا دليل على أن النافذة لم تُفتح، ورفض التوقّع
/// عندها يُسقط صدّاً صحيحاً بسبب حقل ناقص.
bool goalballExpectationIsLive({
  required double elapsedMs,
  required double intervalMs,
  double ratio = goalballExpectedWindowRatio,
}) {
  if (!intervalMs.isFinite || intervalMs <= 0) return true;
  if (!elapsedMs.isFinite || elapsedMs < 0) return elapsedMs >= 0;
  final opensAt = intervalMs * (1 - ratio);
  return elapsedMs >= opensAt;
}

/// مسافة الإلتزام بالمليمترات — للتدقيق والاختبار، لا للاستخدام في القرار.
const double goalballActionCommitMillimetres =
    goalballActionCommit / goalballLogicalPxPerMillimetre;

/// الاتجاهات الأفقية (تحضير/رمية وسط). مصدر واحد يمنع تكرار القائمة.
const Set<String> goalballHorizontalDirections = {'left', 'right'};

bool isGoalballHorizontalDirection(String direction) =>
    goalballHorizontalDirections.contains(direction);

/// مكوّن الإزاحة **على** محور الاتجاه (موقّع: سالب يعني عكس الاتجاه).
double goalballAlongAxis(double dx, double dy, String direction) {
  switch (direction) {
    case 'left':
      return -dx;
    case 'right':
      return dx;
    case 'up':
      return -dy;
    case 'down':
      return dy;
  }
  return 0;
}

/// مكوّن الإزاحة **العمودي** على محور الاتجاه (مطلق دائماً).
double goalballAcrossAxis(double dx, double dy, String direction) {
  return isGoalballHorizontalDirection(direction) ? dy.abs() : dx.abs();
}

/// يحسم اتجاه الإيماءة من **الإزاحة المتراكمة** من نقطة البداية.
///
/// **الترتيب: التوقّع أولاً، ثم المحور الغالب.**
///
/// **لماذا التوقّع أولاً؟** لأن «المحور الغالب» وحده قرعة عند ‎45°‎. إصبع
/// اللاعب يتحرك في قوس لا في خط مستقيم: من يريد الصد لأسفل يبدأ حركته بانحراف
/// جانبي، ومن يريد رمي الوسط ينزلق إصبعه قليلاً إلى الأعلى عند الرفع. فحين
/// يكون للخادم **اتجاه متوقّع واحد** (صدّ رمية جارية) صار من حقّ اللاعب أن
/// يُقرأ قصده لا هندسة إصبعه: يكفي أن يظهر على المحور المتوقّع مكوّن لا يقل عن
/// [goalballExpectedFloor] حتى يُحسم له — **بشرط أن يكون محور التوقّع هو الأقوى
/// أو مساوياً** (`across <= along`).
///
/// **وحدّ «الأقوى» هذا هو التعديل الذي جاء من شكوى اللاعب.** كان الحدّ
/// ‎`across <= along × 1.5`‎، أي أن التوقّع يغلب محوراً آخر **أقوى منه بنفسه**
/// ما لم يبلغ ‎1.5×‎. وأثره المقيس: مدافع رمى الخصمُ كرةً **وسط** (التوقّع
/// `left`) وأراد هو الصدّ **للأعلى**، فمحصّلته النهائية `(-24.7, -34.3)` —
/// رأسية غالباً (‎34.3‎ مقابل ‎24.7‎) — ومع ذلك تُقرأ `left` لأن ‎34.3 ≤ 37.05‎.
/// أي أن **المحور الأقوى يُلغى لصالح التوقّع**، وهو عكس ما ينبغي.
///
/// **والقاعدة الآن:** التوقّع **يحسم التعادل ولا يغلب محوراً أقوى منه.** وهو
/// عين ما كان التوقّع جاء لأجله أصلاً: في شكوى اللاعب الأولى كان الانزلاق
/// الجانبي هو الأقوى والإيماءة الرأسية انحرافاً صغيراً — فالتوقّع يفوز بحق
/// (‎`across` صغير ‎≤ along‎ كبير). وفي شكوى اليوم انعكس الأمر، فيفوز المحور
/// الأقوى بحق. **قاعدة واحدة تخدم الحالتين** بدل رقم يخدم إحداهما.
///
/// **والتوقّع لا يُفرض أبداً:** مكوّن سالب (إيماءة في الاتجاه المعاكس) أو أقل
/// من العتبة يمرّ إلى المحور الغالب، فيُحسب صدّاً خاطئاً — والتحدّي باقٍ.
///
/// **[expectationLive] يقصر سلطة التوقّع على نافذة الصدّ.**
///
/// هذا الوسيط هو إصلاح العطل المقيس: كانت السلطة ممنوحة على **كل** الإيماءة،
/// فانقلبت الإيماءات الجانبية الصريحة. القياس (إزاحة ‎40pt‎، والتوقّع `up`):
///
/// ```
/// زاوية | بدون توقّع | التوقّع=up (سلطة دائمة) | التوقّع=up (خارج النافذة)
/// 40°   | up         | up   ← لا انقلاب        | up    ← لا تغيير
/// 45°   | left       | up   ← انقلبت          | left  ← سليمة
/// 50°   | left       | up   ← انقلبت          | left  ← سليمة
/// 60°   | left       | left ← لا انقلاب        | left  ← لا تغيير
/// ```
///
/// **والسلطة المقيَّدة لا تُلغي التوقّع.** داخل النافذة (آخر ‎45%‎ من الرمية،
/// حيث يقبل الخادم الصدّ) يعمل كما كان بالضبط — لأنها اللحظة التي جاء لأجلها.
/// خارجها يعود الميزان الطبيعي، فتصل الإيماءة كما قصَدها اللاعب.
///
/// **والافتراضي `true` لا `false` عن قصد:** كل مستدعٍ لا يعرف مدة الرمية (أو
/// لا يمرّرها) يحصل على السلوك السابق حرفياً — فلا ينكسر شيء لم يُحدَّث بعد.
String resolveGoalballDirection(
  double dx,
  double dy, {
  String? expected,
  bool expectationLive = true,
}) {
  final hasExpectation = expected != null && expected.isNotEmpty;
  if (hasExpectation && expectationLive) {
    final along = goalballAlongAxis(dx, dy, expected);
    if (along >= goalballExpectedFloor) {
      final across = goalballAcrossAxis(dx, dy, expected);
      // التوقّع يحسم التعادل — ولا يغلب محوراً أقوى منه.
      if (across <= along) return expected;
    }
  }
  if (dy.abs() > dx.abs()) return dy > 0 ? 'down' : 'up';
  return dx >= 0 ? 'right' : 'left';
}

/// نتيجة تقييم إيماءة واحدة.
class GoalballGestureDecision {
  const GoalballGestureDecision({this.prepare, this.action, this.handled = false});

  /// الاتجاه الذي عُرض على التحضير في هذا التقييم (null إن لم يُعرض).
  final String? prepare;

  /// الإجراء المُلتزم: رمي أو صد (null إن لم يبلغ الإلتزام أو بدأ من زر).
  final String? action;

  /// انتهت الإيماءة: لا مزيد من التقييم في هذه اللمسة.
  final bool handled;
}

/// هل تخالف الإيماءةُ **التوقّعَ الحيّ**؟
///
/// التوقّع الغائب لا يُخالَف أبداً (رمية حرة، أو الكرة بيد اللاعب).
bool contradictsGoalballExpectation(String? expected, String direction) =>
    expected != null && expected.isNotEmpty && direction != expected;

/// يقرّر ما تفعله الإيماءة: تحضير، أو إجراء، أو انتظار مزيد من الإزاحة.
///
/// **الترتيب: رأسيّ أولاً (إجراء عند الإلتزام)، ثم أفقيّ (تحضير ← وسط).**
/// السبب أن اللاعب يريد **تحضيراً ورمياً في الإيماءة نفسها**: «أحب أن أحضّر
/// بسرعة ثم أرمي بنفس الإيماءة». فالسحبة الأفقية الواحدة تُحضّر فوراً عند 1px
/// ثم — إن استمرّت لمسافة الإلتزام — ترمي وسطاً.
///
/// **والأفقي لا يُنتج إجراءً قبل الإلتزام.** كان يُنتجه، وهذا كان عطلاً
/// بنيوياً: أي انحراف جانبي بمقدار **بكسل واحد** في بداية سحب رأسي (وهو قوس
/// الإصبع الطبيعي) كان يُرسل صدّاً أفقياً **فوراً ويُقفل الإيماءة**، فلا يصل
/// الرأسي المقصود أبداً. ومنه شكوى اللاعب: «أنزل إصبعي لأسفل لصدّ كرة موجّهة
/// للأسفل فلا تُصدّ» — كان الانحراف الأفقي الأول يستهلك الإيماءة قبل أن تنزل.
/// الآن الانحراف الأفقي دون عتبة الإلتزام **لا يرسل شيئاً ولا يُقفل شيئاً**،
/// فتستمر الإيماءة حتى يظهر قصد اللاعب.
///
/// **ولا تُحسم إيماءة مخالفة للتوقّع في منتصف الإيماءة** ([isRelease] كاذباً):
/// تُترك الإيماءة مفتوحة (بلا إرسال وبلا قفل) حتى **رفع الإصبع**. التفصيل في
/// تعليق `deferContradiction` أدناه — وهو إصلاح العطل الذي بقي من الإصلاح
/// أعلاه: الانحراف الجانبي كان يُسقَط تحت العتبة، لكنه **فوق** العتبة كان لا
/// يزال يقلب المحور لأن المحصّلة عند العبور تقرأ بداية القوس لا قصده.
GoalballGestureDecision evaluateGoalballGesture(
  double dx,
  double dy, {
  required bool startedOnButton,
  required bool Function(String direction) onPrepare,
  String? expected,
  bool preparedHorizontal = false,
  bool isRelease = false,
  bool expectationLive = true,
  double? customCommitThreshold,
}) {
  final distance = math.sqrt(dx * dx + dy * dy);
  if (distance < goalballPrepCommit) return const GoalballGestureDecision();

  final direction = resolveGoalballDirection(
    dx,
    dy,
    expected: expected,
    expectationLive: expectationLive,
  );
  // **العتبة صارت مسمّاة بعد أن كانت رقمين متفرّقين.** كانت الصدود (down/left/right)
  // بعتبة 20.0 مكتوبة رقمًا صريحًا، والرمية (up) بـ`goalballActionCommit` (18.0).
  // فصدٌّ لأسفل 18pt مع انحراف أفقي 6pt مسافته الكلية 18.97 — فوق عتبة الرمية ودون
  // عتبة الصدّ — فلا يُصدّ. فوُحّدت الأرقام على العتبة المسمّاة نفسها.
  //
  // **ثم عاد التفريق — بقرار المالك لا سهواً.** بنصّه: «أنا فعلتها عمداً لأن
  // تحدث أخطاء في بعض الأحيان: الشخص يريد أن يرمي للأسفل ويرمي للوسط، أو يريد
  // أن يرمي للأعلى وترمى له للوسط. لذلك غيرتها حتى تسحب إلى نهاية الشاشة،
  // حينها يمكنك الرمي. أما الصد يبقى كما هو.»
  //
  // فالعقد الآن **عتبتان** (`goalballThrowCommit` · `goalballActionCommit`)،
  // وهذا ينقض ما كان مكتوباً هنا من «عتبة واحدة لكل الاتجاهات» — وقد صُحّح.
  //
  // **ولا يُنزع هذا التفريق ظنًّا أنه تبسيط.** نزعُه إلى عتبة واحدة (‎18px‎)
  // يُسقط 17 اختباراً و19 فحصاً في `tool/goalball_logic_check.dart` **لأنها
  // كُتبت على العتبة الواحدة**، لا لأن العتبتين خطأ. وقد حُدِّثت لتصف العتبتين.
  final bool isThrowing = expected == null || expected.isEmpty;
  final double commitThreshold = customCommitThreshold ??
      (isThrowing ? goalballThrowCommit : goalballActionCommit);
  final committed = distance >= commitThreshold;

  // **بوابة الحسم: لا إجراء في منتصف إيماءة ملتبسة.**
  //
  // بوابة **مستقلّة عن التوقّع**، وهذه هي إضافتها: كانت المخالفة للتوقّع وحدها
  // هي ما يُؤجَّل (`deferContradiction`)، فبقي مكشوفاً صنفان:
  //  ١. **الرمية الحرة** (لا توقّع أصلاً) — لا مؤجِّل فيها إطلاقاً، فقوسها
  //     الجانبي يُرسل وسطاً ويُقفل الإيماءة قبل أن يرتفع الإصبع.
  //  ٢. **الإيماءة المطابقة للتوقّع** — لا مخالفة فيها فتُرسل فوراً، وهي
  //     القوس نفسه حين يتفق طرفه الجانبي مع التوقّع (شكوى اللاعب: يريد
  //     الأعلى والتوقّع `left` فينزلق نحو الوسط فيُحسب `left`).
  //
  // والعلاج واحد للصنفين: **لا تُحسم الإيماءة إلا إذا غلب أحد محوريها الآخر
  // بوضوح** ([goalballAxisIsDecided]). فإن كانت ملتبسة، تبقى مفتوحة — بلا
  // إرسال وبلا قفل — حتى تستقيم (وهو ما يحدث بعد بكسلت قليلة عادةً) أو يُرفع
  // الإصبع فتُقرأ المحصّلة النهائية كاملةً.
  //
  // **والإفراج يفتح البوابة دائماً** ([isRelease]): عند الرفع تكون الإيماءة
  // قد اكتملت، فالمحصّلة النهائية هي قصد اللاعب ولو بقيت ملتبسة — والتوقّع
  // وحده يحسم التباسها كما كان.
  //
  // **ولا أثر على الإيماءات الواضحة:** السحبة الصريحة (رأسية أو أفقية) تبقى
  // محسومة من أول لحظة، فتُرسل أثناء الحركة كما كانت بلا أي تأخير.
  //
  // **والعتبة بحسب المحور الذي سينتج الإجراء:** الإجراء الأفقي يطلب نسبة أعلى
  // ([goalballHorizontalDominanceRatio]، ‎3.0‎) لأن المحور الأفقي هو ما يفسده
  // بدء القوس — والقياس في تعليق ذلك الثابت. فالقراءة الأفقية عند العبور تُقرأ
  // `left`/`right` على قوس قصدُه `up` في أربعة مسارات مقيسة (‎1.11‎ حتى ‎2.48‎)،
  // بينما سحبة الوسط الصريحة لا تنزل عن ‎3.13‎. فالعتبتان تفصلان الصنفين،
  // والعتبة الواحدة لا تفصل.
  final axisRatio = isGoalballHorizontalDirection(direction)
      ? goalballHorizontalDominanceRatio
      : goalballAxisDominanceRatio;
  final mustWaitForClearAxis =
      !isRelease && !goalballAxisIsDecided(dx, dy, ratio: axisRatio);

  // **المخالفة للتوقّع لا تُحسم في منتصف الإيماءة.**
  //
  // إصبع اللاعب يتحرك في قوس لا في خط مستقيم: من يصدّ كرة موجّهة للأسفل يبدأ
  // حركته بانحراف جانبي ثم يستقيم. والمحصّلة (الموضع الحالي ناقص نقطة البداية)
  // في أول ‎18‎ بكسل من القوس **جانبية** حتى لو كان القصد رأسياً صراحةً.
  //
  // قياس فعلي (‎tool/goalball_arc_ratio_check.dart‎، ثم صار حالة دائمة في
  // ‎tool/goalball_logic_check.dart‎) على قوس طوله ‎40‎pt:
  //
  // | الميل الابتدائي | المحصّلة عند العبور | المحصّلة عند الرفع |
  // |---|---|---|
  // | ‎60°‎ | ‎(13.6, 12.9)‎ ← down | ‎(19.5, 32.8)‎ ← down |
  // | ‎75°‎ | ‎(15.9, 9.9)‎ ← **right** | ‎(23.1, 29.1)‎ ← down |
  // | ‎85°‎ | ‎(17.0, 7.6)‎ ← **right** | ‎(25.1, 26.4)‎ ← down |
  //
  // فالحسم الفوري عند العبور يقرأ **بداية** القوس لا قصده، ثم **يقفل الإيماءة**
  // ([GoalballGestureDecision.handled]) فلا يُقيَّم النزول الذي جاء بعده أبداً:
  // يُرسل صدّ أفقي خاطئ، فيهتزّ الهاتف ولا تُصدّ الكرة — وهو نصّ شكوى اللاعب
  // («في بعض الأحيان لا تصد … يسمع إهتزاز ولا تصد في الأسفل»)، و«أحياناً»
  // لأن وقوعها يعتمد على ميل القوس وطوله: مسار ‎70°‎ ينجو عند طول ‎40‎pt
  // ويسقط عند ‎60‎pt.
  //
  // والقاعدة: ما دام للخادم اتجاه متوقّع، فالإيماءة المخالفة له **لا تُرسل في
  // منتصف الإيماءة** — تبقى مفتوحة، فيُرسَل الاتجاه الصحيح **فور أن تصير
  // المحصّلة مطابقة** (لا انتظار حتى الرفع في الحالة الغالبة)، وإن رُفع الإصبع
  // ولم تطابق فهي جانبية صراحةً وتُمرَّر ليحكم الخادم — فالتحدّي باقٍ.
  //
  // **ولا أثر لهذا على الرمي:** التوقّع `null` حين يحمل اللاعب الكرة، فالحسم
  // فوري كما كان. **ولا على الصدّ الأفقي الصحيح** (رمية وسط): إيماءته تطابق
  // التوقّع فتُحسم فوراً. ولا على لمسة الزر: تُفحص بعد هذا الحارس كما كانت.
  final deferContradiction =
      contradictsGoalballExpectation(expected, direction) && !isRelease;

  // (1) الرأسي: إجراء عند الإلتزام فقط، ولا تحضير فيه أبداً.
  //     فالرفع العرضي البسيط (‎<18px‎) لا يرمي.
  if (!isGoalballHorizontalDirection(direction)) {
    if (!committed) return const GoalballGestureDecision();
    // مخالفة للتوقّع: لا إرسال ولا قفل — الإيماءة تكمل وقد تستقيم.
    if (deferContradiction) return const GoalballGestureDecision();
    // محور ملتبس: الإيماءة تكمل، فلعلّ الأفقية التي ظهرت في أول القوس تزول.
    if (mustWaitForClearAxis) return const GoalballGestureDecision();
    // اللمسة على زر لا ترمي ولا تصد (اهتزاز الإصبع على الميكروفون).
    if (startedOnButton) return const GoalballGestureDecision(handled: true);
    return GoalballGestureDecision(action: direction, handled: true);
  }

  // (2) الأفقي: التحضير يُعرض أولاً، **مرة واحدة** في الإيماءة الواحدة.
  //     الاستهلاك في المستهلك يعتمد على حالته هو، ونحن لا نعرفها.
  String? offered;
  if (!preparedHorizontal) {
    offered = direction;
    final consumed = onPrepare(direction);
    if (consumed && !committed) {
      return GoalballGestureDecision(prepare: offered);
    }
  }

  // (3) **لا إجراء أفقي قبل الإلتزام.** دون ذلك لا شيء: لا إرسال ولا قفل،
  //     فالإيماءة تكمل وقد يظهر قصدها الرأسي في الحدث التالي.
  if (!committed) return GoalballGestureDecision(prepare: offered);

  // (4) مخالفة للتوقّع: لا إرسال في منتصف الإيماءة، ولا قفل — فقد يستقيم
  //     القوس فيُرسَل الاتجاه الصحيح في الحدث التالي.
  if (deferContradiction) return GoalballGestureDecision(prepare: offered);

  // (5) **محور ملتبس: لا إرسال ولا قفل.** وهذه هي الحالة التي كانت تُرسل وسطاً
  //     على لاعب أراد الأعلى: القوس يبدأ منزلقاً نحو الوسط فيبلغ الإلتزام قبل
  //     أن يرتفع الإصبع، فيُقرأ `left`/`right` ويُقفل. الآن تبقى الإيماءة مفتوحة
  //     حتى يستقيم القوس رأسياً (فيُقرأ `up`/`down`) أو يُرفع الإصبع.
  //     **والتحضير لا يُمسّ:** عُرض في (2) قبل هذه البوابة، فالاستجابة فورية.
  if (mustWaitForClearAxis) return GoalballGestureDecision(prepare: offered);

  if (startedOnButton) return GoalballGestureDecision(prepare: offered, handled: true);
  return GoalballGestureDecision(prepare: offered, action: direction, handled: true);
}


// ───────────────────────────────────────────────────────────────────────────
// v10: آلة حالات إيماءة واحدة (لمسة واحدة) — خالصة بلا Flutter، قابلة للاختبار
// ───────────────────────────────────────────────────────────────────────────

/// قراءة اتجاه رمية **بعد تحضير** من متجه الإزاحة عن نقطة الذروة.
///
/// الوسط = **عكس** جهة التحضير فقط. أي إزاحة أفقية في اتجاه التحضير نفسه
/// تُحتسب صفراً: هي استمرار للتحضير لا رمية.
/// ترجع `null` إن لم يُحسم بعد. [release] يحسم بالمحور الأكبر (إن بلغ العتبة).
String? goalballThrowAfterPrepare(
  double dx,
  double dy,
  String prepareSide, {
  required bool release,
  double commit = goalballThrowCommit,
  double ratio = goalballThrowAxisRatio,
}) {
  final reversal = prepareSide == 'left' ? dx : -dx;
  final h = reversal > 0 ? reversal : 0.0;
  final v = dy.abs();
  final centre = prepareSide == 'left' ? 'right' : 'left';
  final vertical = dy < 0 ? 'up' : 'down';
  if (v >= commit && v >= h * ratio) return vertical;
  if (h >= commit && h >= v * ratio) return centre;
  if (release) {
    if (v >= commit && v >= h) return vertical;
    if (h >= commit) return centre;
  }
  return null;
}

/// آلة حالات لمسة كرة الهدف. تُغذّى بالنقاط وتستدعي [onPrepare] و[onAction].
///
/// **قرارات v10 (من شكاوى اللاعب، مقيسة في test/goalball_gesture_machine_test.dart):**
///  ١. التحضير يُعرض بعد استقرار [goalballPrepareSettle] وأفقياً بغلبة ‎1.2×‎،
///     و**يُعاد عرضه في اللمسة نفسها** إن رُفض (جهة خاطئة أو مؤثّر جارٍ) حين
///     تتغيّر الجهة أو بعد ‎60 ms‎. لا يُحرَق التحضير بأول اهتزازة.
///  ٢. بعد التحضير تُقاس الرمية من **الذروة**، وتتبّع الذروة لا يبتلع الارتفاع:
///     لا تتحرّك الذروة إلا بحركة أفقية غالبة في جهة التحضير.
///  ٣. الاستمرار في جهة التحضير لا يُعدّ رمية ولا يُفسد الرأسي.
///  ٤. الصدّ: التوقّع الحيّ يُرسل فور بلوغ عتبة ‎18‎ دون انتظار غلبة المحور.
class GoalballGestureMachine {
  GoalballGestureMachine({
    required this.expected,
    required this.expectationLive,
    required this.onPrepare,
    required this.onAction,
  });

  final String? Function() expected;
  final bool Function() expectationLive;
  final bool Function(String side) onPrepare;
  final void Function(String gesture) onAction;

  double _sx = 0, _sy = 0;
  bool _active = false;
  bool _startedOnButton = false;
  bool handled = false;
  bool prepareConsumed = false;
  String? _prepSide;
  double _ax = 0, _ay = 0;
  String? _lastOfferSide;
  int _lastOfferAtMs = -100000;
  String? _lastSent;

  bool get isActive => _active;
  String? get prepareSide => _prepSide;

  void down(double x, double y, {bool startedOnButton = false}) {
    _sx = x;
    _sy = y;
    _active = true;
    _startedOnButton = startedOnButton;
    handled = false;
    prepareConsumed = false;
    _prepSide = null;
    _ax = x;
    _ay = y;
    _lastOfferSide = null;
    _lastOfferAtMs = -100000;
    _lastSent = null;
  }

  void reset() {
    _active = false;
    handled = false;
    prepareConsumed = false;
    _prepSide = null;
    _lastSent = null;
  }

  void move(double x, double y, int tMs) {
    if (!_active || handled) return;
    _eval(x, y, tMs, release: false);
  }

  void up(double x, double y, int tMs) {
    if (_active && !handled) _eval(x, y, tMs, release: true);
    reset();
  }

  void _send(String gesture) {
    _lastSent = gesture;
    onAction(gesture);
  }

  void _eval(double x, double y, int tMs, {required bool release}) {
    final exp = expected();
    if (exp != null && exp.isNotEmpty) {
      _evalDefend(x - _sx, y - _sy, exp, release);
      return;
    }
    if (prepareConsumed) {
      _evalAfterPrepare(x, y, release);
      return;
    }
    _evalBeforePrepare(x, y, tMs, release);
  }

  // ── صدّ ────────────────────────────────────────────────────────────────
  void _evalDefend(double dx, double dy, String exp, bool release) {
    final live = expectationLive();
    final decision = evaluateGoalballGesture(
      dx,
      dy,
      startedOnButton: _startedOnButton,
      expected: exp,
      expectationLive: live,
      preparedHorizontal: true,
      isRelease: release,
      customCommitThreshold: goalballActionCommit,
      onPrepare: (_) => false,
    );
    var action = decision.action;
    var done = decision.handled;
    // v10: التوقّع الحيّ المطابق يُرسل فوراً عند العتبة بلا انتظار غلبة المحور.
    if (action == null &&
        !_startedOnButton &&
        live &&
        math.sqrt(dx * dx + dy * dy) >= goalballActionCommit &&
        resolveGoalballDirection(dx, dy, expected: exp, expectationLive: true) ==
            exp) {
      action = exp;
      done = true;
    }
    if (action != null && action != _lastSent) _send(action);
    // الاتجاه الخاطئ المُرسل لا يقفل اللمسة: إن استقام الإصبع إلى المتوقَّع
    // أُرسل الصحيح (الخادم يردّ missed_defense ولا يعاقب).
    if (done && (action == exp || action == null || release)) handled = true;
  }

  // ── رمية قبل أي تحضير في هذه اللمسة ───────────────────────────────────
  void _evalBeforePrepare(double x, double y, int tMs, bool release) {
    final dx = x - _sx, dy = y - _sy;
    final ax = dx.abs(), ay = dy.abs();
    final horizontal = ax >= goalballPrepareSettle && ax >= ay * 1.2;
    if (horizontal) {
      final side = dx < 0 ? 'left' : 'right';
      if (_lastOfferSide != side || tMs - _lastOfferAtMs >= 60) {
        _lastOfferSide = side;
        _lastOfferAtMs = tMs;
        if (onPrepare(side)) {
          prepareConsumed = true;
          _prepSide = side;
          _ax = x;
          _ay = y;
          return;
        }
      }
    }
    // لا تحضير مقبول: إجراء بحسب المحور الغالب (رمية لمسة لاحقة).
    final dist = math.sqrt(dx * dx + dy * dy);
    if (dist < goalballThrowCommit) return;
    String? g;
    if (ay >= ax * goalballAxisDominanceRatio) {
      g = dy < 0 ? 'up' : 'down';
    } else if (ax >= ay * goalballThrowHorizontalFreeRatio) {
      g = dx < 0 ? 'left' : 'right';
    } else if (release) {
      g = ay > ax ? (dy < 0 ? 'up' : 'down') : (dx < 0 ? 'left' : 'right');
    }
    if (g == null) return;
    handled = true;
    if (_startedOnButton) return;
    _send(g);
  }

  // ── رمية بعد تحضير مستهلك في هذه اللمسة ────────────────────────────────
  void _evalAfterPrepare(double x, double y, bool release) {
    final side = _prepSide!;
    final progress = side == 'left' ? (_ax - x) : (x - _ax);
    final dyFromApex = (y - _ay).abs();
    // الذروة تتبع الحركة الأفقية الغالبة في جهة التحضير فقط.
    if (progress > 0 && dyFromApex < progress * 0.75) {
      _ax = x;
      _ay = y;
    }
    final g = goalballThrowAfterPrepare(
      x - _ax,
      y - _ay,
      side,
      release: release,
    );
    if (g == null) return;
    handled = true;
    if (_startedOnButton) return;
    _send(g);
  }
}
