/// قرار «هل نُعلن حدثاً اجتماعياً؟» — **دوال خالصة قابلة للاختبار**.
///
/// ## لماذا ملف مستقلّ؟
///
/// الأعطال التي أُصلحت هنا (`gameplanet_app.dart`) كانت **صامتة بلا حارس**:
/// صفر اختبار يغطّي أي إعلان. والسبب أن المنطق مسجون داخل `State` يحتاج تطبيقاً
/// كاملاً وFirebase وشبكة حتى يُختبر — فيبقى بلا حماية، ويعود العطل عند أي
/// تعديل. وهذه هي نفس الحكمة التي أخرجت `friendRoomStatus` إلى ملفه:
/// **منطق القرار يُفصَل عن الواجهة ليكون قابلاً للقياس.**
///
/// ## المرض المشترك: `autoDispose` + استطلاع
///
/// كل المزوّدات هنا (`onlineDirectoryProvider` · `directConversationsProvider` ·
/// `receivedRoomInvitationsProvider`) مُعلَنة `StreamProvider.autoDispose`.
/// فمغادرة الشاشة **تُعدم** المزوّد، والعودة **تُنشئه من جديد**. والمصدر
/// **استطلاع** لا بثّ حيّ، فأول لقطة بعد الإنشاء الجديد قد تكون **فارغة أو
/// جزئية**.
///
/// وكان ذلك يُقارَن بالحالة المحفوظة الممتلئة، فيُحتسب كل عنصر **جديداً الآن**:
/// نغمة + إعلان — **وهو لم يحدث، بل اللاعب أعاد فتح الشاشة**. ويتكرّر كل مرة.
///
/// **والأثر على لاعب كفيف ليس إزعاجاً بل معلومة كاذبة:** يسمع حدثاً لم يقع،
/// فيتعوّد على تجاهل الإعلانات فتفوته الصادقة.
library;

/// حكم واحد على لحظة استقبال: هل تُعلَن العناصر الجديدة؟
///
/// **اسم عامّ مقصود:** التعليل نفسه ينطبق على المسارات الأربعة، ولا فرق بينها
/// في القرار. وتسميته باسم الحضور وحده كانت ستوحي بأن غيره محصّن، وهو ليس كذلك.
enum SocialAnnouncementDecision {
  /// لا أساس متصل بعد (أول لقطة · أو انقطاع) ⇒ **أعاد التهيئة بصمت**.
  resetSilently,

  /// اللاعب واقف في شاشة تُعرض فيها الحالة ⇒ **لا إعلان** (الحالة تُسمع عند
  /// التنقّل، والإعلان فوقها تكرار يقاطع القراءة).
  suppressedInPresenceList,

  /// أساس متصل واللاعب في مكان آخر ⇒ **يُعلَن** ما وصل كما كان.
  announce,
}

/// يقرّر ماذا نفعل بلحظة استقبال واحدة من أي مزوّد اجتماعي.
///
/// المعاملات تصف **الحالة** لا التوقيت، فيسهل بناء كل سيناريو في اختبار:
///
/// * [hasPreviousBaseline] — هل سبق أن استقبلنا لقطة **معتبرة** في هذه السلسلة؟
///   (`false` عند أول لقطة، وعند أي انقطاع أعاد التهيئة.)
/// * [previousHasData] — هل حملت اللقطة السابقة بيانات فعلاً (لا خطأ/تحميل)؟
/// * [nextHasData] — هل حملت اللقطة الجارية بيانات فعلاً؟
/// * [viewingPresenceList] — هل اللاعب في شاشة تُعرض فيها الحالة الآن؟
SocialAnnouncementDecision decideSocialAnnouncement({
  required bool hasPreviousBaseline,
  required bool previousHasData,
  required bool nextHasData,
  required bool viewingPresenceList,
}) {
  // **الأساس أولاً:** بلا لقطة سابقة معتبرة ولاحقة معتبرة لا تُقارَن مجموعتان،
  // فأي «فرق» سيكون وهمياً. وهذا يشمل اللقطة الفارغة (خطأ شبكة عابر يُرجع
  // قائمة فارغة فيبدو كل عنصر «جديداً»).
  if (!hasPreviousBaseline || !previousHasData || !nextHasData) {
    return SocialAnnouncementDecision.resetSilently;
  }
  if (viewingPresenceList) {
    return SocialAnnouncementDecision.suppressedInPresenceList;
  }
  return SocialAnnouncementDecision.announce;
}

/// هل «الفرق» المكتشَف صعودٌ حقيقي لا عودة من إعدام المزوّد؟
///
/// **متى نحتاج هذه الدالة الثانية؟** حين لا يُحفظ الأساس عندنا (`known == null`
/// مطلقاً)، كما في مستمع الرسائل: يقارن **مجموع غير المقروء** بالسابق مباشرةً.
/// وحينها لا يكفي أن تكون اللقطة السابقة «بيانات» — لأن لقطة **ما قبل الإعدام**
/// هي بيانات أيضاً، والزيادة بينها وبين لقطة **ما بعد الإعادة** تشبه صعوداً
/// حقيقياً وهي ليست كذلك.
///
/// فالمطلب هنا أضيق: **الرقم نفسه يجب أن يصعد** ([previous] < [next]). فإن كان
/// الرقم هابطاً أو ثابتاً فليس هذا حدثاً جديداً. وهذا يحمي من:
///
/// * إعادة التهيئة (الرقم يهبط ⇒ لا إعلان) — ثم يليه الصعود الحقيقي فيُعلَن.
/// * لقطة أولى بلا سابق (يُمنعها [hasPreviousBaseline] من الأصل).
bool isGenuineUnreadRise({
  required bool hasPreviousBaseline,
  required bool previousHasData,
  required bool nextHasData,
  required int previous,
  required int next,
}) {
  if (!hasPreviousBaseline || !previousHasData || !nextHasData) return false;
  return next > previous;
}

/// مسارات الشاشات التي تُعرض فيها حالة الأصدقاء/المستخدمين.
///
/// **لماذا لا تُقرأ من `AppRoutes` مباشرةً؟** ليبقى هذا الملف بلا اعتماد على
/// الموجّه — فيُختبر بلا تطبيق. والقيم مقيَّدة من `app_router.dart`، ويحرس
/// التطابق اختبارٌ يقرأ الملفين معاً.
const presenceListRoutes = <String>[
  '/friends/online',
  '/users/online',
];

/// هل المسار الحالي (`path`) شاشة تُعرض فيها الحالة؟
///
/// يقبل المسار نفسه وأي مسار **أعمق** منه (`/users/online/xxx`) لأن الشاشة
/// قد تُفتح على عنصر فرعي.
bool isPresenceListPath(String? path) {
  if (path == null || path.isEmpty) return false;
  for (final route in presenceListRoutes) {
    if (path == route || path.startsWith('$route/')) return true;
  }
  return false;
}
