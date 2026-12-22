// تجريد الترويسات الداخلية عند حدود الـWorker العامة.
//
// كائنات اللعبة (Durable Objects) تثق بترويسات `x-gameplanet-*` لأن
// الموجّه وحده يكتبها بعد التحقق من الهوية والعضوية — ومنها
// `x-gameplanet-internal: room-presence` التي تأمر بإزالة لاعب. هذه الثقة
// سليمة فقط إن لم يستطع عميل أن يرسل الترويسة نفسها من الخارج فتمرّ كما
// هي. وكان بعض الموجّهات ينسخ ترويسات العميل ثم يحذف قائمة هوية لا تشمل
// `internal`، والدومينو بلا قائمة أصلاً؛ فكانت الحماية ترتيبَ شروط وصدفةَ
// مسار لا تجريداً. الآن تُجرَّد كلها مرة واحدة عند المدخل العام، قبل أي
// توجيه، فتُحمى أي لعبة مستوردة مستقبلية تلقائياً.
//
// الاستثناءان ترويسات عميل شرعية:
// - `x-gameplanet-admin-token`: تحمل سر الصيانة ويقارنه الخادم بنفسه.
// - `x-gameplanet-language`: تفضيل لغة يقيّده الموجّه بقائمة معروفة.

const CLIENT_ALLOWED_GAMEPLANET_HEADERS = new Set([
  'x-gameplanet-admin-token',
  'x-gameplanet-language',
]);

export function isInternalHeader(name) {
  const lower = name.toLowerCase();
  if (lower.startsWith('x-requester-')) return true;
  if (!lower.startsWith('x-gameplanet-')) return false;
  return !CLIENT_ALLOWED_GAMEPLANET_HEADERS.has(lower);
}

/// يعيد طلباً جديداً بلا أي ترويسة داخلية قادمة من العميل. الجسم والطريقة
/// والمسار كما هي؛ الترويسات الموثوقة يكتبها الموجّه لاحقاً بنفسه.
export function stripInternalHeaders(request) {
  const headers = new Headers();
  for (const [name, value] of request.headers) {
    if (!isInternalHeader(name)) headers.set(name, value);
  }
  return new Request(request, { headers });
}
