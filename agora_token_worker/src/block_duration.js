/// مدد الحظر — نسخة الخادم.
///
/// **ولماذا نسخة ثانية لا استيراد من الواجهة:** الخادم لا يرى كود Dart.
/// والنسختان تُحفظان متطابقتين بالفحص (`tool/check_block_duration_parity.py`)
/// لا بالثقة — فأي انحراف بين «أسبوع» في التطبيق و«أسبوع» في الخادم يعني
/// حظراً بمدة غير التي اختارها اللاعب.
///
/// **وهذا الملف هو الجهة الموثوقة لحساب `expiresAt`:** ساعة الجهاز قد تكون
/// مغلوطة أو مُلاعَبة، فحظر «أسبوع» بساعة متأخرة سنة يصير حظراً دائماً بلا أن
/// يلاحظ أحد. فالعميل يرسل **اسم المدّة**، والخادم يحسب الموعد على ساعته.
///
/// **والدائم = غياب الحقل لا قيمة كبيرة:** كتابة `expiresAt` بعام ٩٩٩٩ تُخفي
/// «الدائم» في رقم يبدو مدّة، وتُفسد أي فحص يقرأ الحقل. والغياب صريح.

/// عدد الأيام لكل مدّة. و`permanent` بلا عدد — وهذه هي الحقيقة لا استثناء.
export const BLOCK_DURATION_DAYS = Object.freeze({
  day: 1,
  week: 7,
  month: 30,
  permanent: null,
});

/// الحدّ الأعلى الذي يقبله الخادم: ٣٠ يوماً.
///
/// **والحدّ يحمي من قيمة مُلفَّقة لا من خطأ:** الطلب يأتي من عميل يمكن
/// التلاعب به، فمدة «٣٦٥٠ يوماً» تُرَدّ. والقائمة المغلقة أدناه تردّها أصلاً،
/// فتبقى هذه الحماية خطاً ثانياً يشرح نفسه.
export const MAX_BLOCK_DAYS = 30;

/// هل النصّ مدّة معروفة؟
export function isKnownBlockDuration(raw) {
  return typeof raw === 'string' &&
    Object.prototype.hasOwnProperty.call(BLOCK_DURATION_DAYS, raw);
}

/// المدّة الفعّالة من جسم الطلب.
///
/// **وغياب الحقل يعني «دائم»** — وهذا مقصود: كل عميل قديم (أو نسخة لم تُحدَّث)
/// لا يرسل مدّة، وسلوكه التاريخي كان حظراً دائماً. فتفسير الغياب على أنه دائم
/// يُبقي السلوك القديم كما هو، وتفسيره على أنه «يوم» يقلب حظراً دائماً إلى
/// حظر ينتهي غداً بلا علم صاحبه.
///
/// **وقيمة مجهولة تُرفَض ولا تُفسَّر كدائم:** الفرق أن الغياب متوقَّع ومُقصود،
/// أما قيمة غريبة فدليل عميل مُخالِف أو تلاعب — والصمت عليها يُخفي العطل.
export function resolveBlockDuration(raw) {
  if (raw === undefined || raw === null || raw === '') {
    return { ok: true, duration: 'permanent' };
  }
  if (!isKnownBlockDuration(raw)) {
    return { ok: false, error: 'invalid_block_duration' };
  }
  return { ok: true, duration: raw };
}

/// لحظة انتهاء الحظر انطلاقاً من [from]، أو `null` للدائم.
///
/// **والحساب بالملّي ثانية لا بجمع الأيام على كائن التاريخ:** `setDate` تتعامل
/// مع التوقيت المحلي وتتأثر بالتوقيت الصيفي فتنتج ٢٣ أو ٢٥ ساعة في يوم
/// التبديل. والضرب في `86400000` على أساس UTC ثابت لا يتأثر.
export function blockExpiresAt(duration, from) {
  const days = BLOCK_DURATION_DAYS[duration];
  if (days === null || days === undefined) return null;
  return new Date(from.getTime() + days * 24 * 60 * 60 * 1000);
}

/// هل انتهى حظرٌ لحظته [expiresAt] عند [now]؟
///
/// **وغياب `expiresAt` يعني «لم ينتهِ»** — وهو جوهر الترحيل: كل وثيقة حظر
/// كُتبت قبل هذه الميزة بلا حقل انتهاء تبقى سارية كما كانت بالضبط.
export function isBlockExpired(expiresAt, now) {
  if (!expiresAt) return false;
  const boundary = expiresAt instanceof Date ? expiresAt : new Date(expiresAt);
  const at = boundary.getTime();
  if (Number.isNaN(at)) return false;
  return now.getTime() >= at;
}
