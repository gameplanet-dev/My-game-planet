// تطبيع النص العربي للمطابقة — منطق **خالص** قابل للاختبار.
//
// **الشكوى التي وُلد منها هذا الملف (حرفياً):**
//   «أضغط على إضافة صديق، أكتب اسمه في المنصة، أضغط بحث، يقول لي لا يوجد
//    مستخدم بهذا الاسم وأنا متأكد أنه يوجد.»
//
// **السبب، مُقاساً على البيانات الحقيقية (٢٩ مستخدماً في الإنتاج):**
// المطابقة كانت `toLowerCase().includes()` — وهي لا تعرف أن الأشكال التالية
// **نفس الحرف** في الكتابة العربية:
//
//   «إسلام»  ✗ لا يجد   «اسلام الجندي»   (إ ← ا)
//   «أحمد»   ✗ لا يجد   «احمد محمد درغام» (أ ← ا)
//   «يحيي»   ✗ لا يجد   «يحيى الجزائري»   (ي ← ى)
//   «وليد»   ✓ يجد      «وليد»            (بلا اختلاف شكل)
//
// فالمستخدم يكتب الاسم صحيحاً بلغة عربية سليمة، ولا يجد صاحبه — والفرق كله
// همزة أو ألف مقصورة. **هذا ليس خطأ مستخدم، بل خطأ مطابقة.**
//
// الملف لا يستورد شيئاً، فيُختبر بـ`node` مباشرة كما نفعل مع `goalball_tempo.js`.

/// المحارف التي تُحذف كلياً (لا تحمل معنى في المطابقة).
/// التشكيل U+064B–U+0652 (فتحة…سكون) · الألف الخنجرية U+0670 · التطويل U+0640.
const STRIPPED = /[\u064B-\u0652\u0670\u0640]/g;

/// توحيد الألف: آ إ أ ٱ ← ا
const ALEF_FORMS = /[\u0622\u0623\u0625\u0671]/g;
/// توحيد الياء: ى ئ ی ← ي
const YAA_FORMS = /[\u0649\u0626\u06CC]/g;
/// توحيد الواو: ؤ ← و
const WAW_FORMS = /\u0624/g;
/// توحيد التاء المربوطة: ة ← ه  (تُكتب هاءً في كثير من الأسماء)
const TAA_MARBUTA = /\u0629/g;
/// الكاف الفارسية ← الكاف العربية
const KAF_FORMS = /\u06A9/g;
/// الهاء الهندية/الأردية ← الهاء العربية
const HEH_FORMS = /[\u06BE\u06C1]/g;
/// الأرقام العربية-الهندية ٠-٩ والفارسية ۰-۹ ← 0-9
const ARABIC_INDIC_DIGITS = /[\u0660-\u0669]/g;
const EXTENDED_ARABIC_DIGITS = /[\u06F0-\u06F9]/g;

/// يوحّد النص العربي إلى صورة قياسية واحدة، ثم يصغّره ويضغط المسافات.
///
/// **لماذا هذا الترتيب؟** الحذف قبل التوحيد: لو وحّدنا الألف أولاً لبقي التشكيل
/// على الحرف الموحَّد («أَحْمَد» ← «اَحْمَد») ثم نحذفه — والنتيجة نفسها، لكن
/// الحذف أولاً أقل عملاً وأوضح نيّة.
export function normalizeArabic(value) {
  if (value === null || value === undefined) return '';
  return String(value)
    .replace(STRIPPED, '')
    .replace(ALEF_FORMS, '\u0627')
    .replace(YAA_FORMS, '\u064A')
    .replace(WAW_FORMS, '\u0648')
    .replace(TAA_MARBUTA, '\u0647')
    .replace(KAF_FORMS, '\u0643')
    .replace(HEH_FORMS, '\u0647')
    .replace(ARABIC_INDIC_DIGITS, (digit) =>
      String(digit.charCodeAt(0) - 0x0660),
    )
    .replace(EXTENDED_ARABIC_DIGITS, (digit) =>
      String(digit.charCodeAt(0) - 0x06F0),
    )
    // المسافات: تُضغط وتُقصّ حتى لا يختلف «محمد  علي» عن «محمد علي».
    .replace(/\s+/g, ' ')
    .trim()
    .toLowerCase();
}

/// مطابقة مستخدم بنص بحث: اسم العرض أو المعرّف، بعد تطبيع الطرفين.
///
/// نص فارغ يطابق الجميع (سلوك القائمة غير المفلترة) — وهو ما تتوقّعه
/// `listOnlineDirectory` حين تُنادى بلا `q`.
export function matchesUserQuery(user, query) {
  const needle = normalizeArabic(query);
  if (!needle) return true;
  return (
    normalizeArabic(user ? user.handle : '').includes(needle) ||
    normalizeArabic(user ? user.displayName : '').includes(needle)
  );
}
