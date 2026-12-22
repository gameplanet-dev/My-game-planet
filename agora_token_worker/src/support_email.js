// إرسال تذاكر الدعم بالبريد عبر Resend — منطق **خالص** قابل للاختبار.
//
// لا يستورد شيئاً من `index.js` ولا يعرف شيئاً عن Firestore أو الطلبات،
// فيمكن تشغيل اختباره بـ`node` مباشرة كما نفعل مع `goalball_tempo.js`.
//
// **الدرس الذي وُلد منه هذا الملف:** كان الكود السابق يُسقط جسم ردّ Resend
// كاملاً (`catch (_)`) ويُعيد رمزاً واحداً عاماً، فصارت كل الأعطال — نطاق غير
// موثّق، مفتاح منتهٍ، حدّ استهلاك — تبدو عطلاً واحداً غامضاً لا يُشخَّص.

/// تنظيف أسرار البريد من الفراغات وعلامات الاقتباس الزائدة عند اللصق.
export function normalizeEmailSecret(value) {
  if (typeof value !== 'string') return '';
  return value.trim().replace(/^["']+|["']+$/g, '').trim();
}

/// عنوان الإرسال التجريبي من Resend. يصلح فقط إلى بريد صاحب الحساب.
export const sandboxFromAddress = 'GamePlanet <onboarding@resend.dev>';

/// عنوان الإرسال المضبوط في أسرار العامل، وإلا العنوان التجريبي.
export function resolveSupportFromAddress(env) {
  const configured = env ? normalizeEmailSecret(env.SUPPORT_FROM_EMAIL) : '';
  return configured || sandboxFromAddress;
}

/// تحويل عطل Resend إلى رمز يفهمه العميل.
///
/// الرسالة الإنجليزية الخام **لا** تُعاد للمستخدم: التطبيق موجّه لقارئ
/// الشاشة، ورسالة إنجليزية تقنية أمام مستخدم عربي أعمى أسوأ من لا شيء.
/// التفصيل يبقى في سجلات العامل، والرمز يُترجم إلى جملة عربية واضحة.
export function classifyResendFailure(status, raw) {
  const message = String(raw || '').toLowerCase();
  // الأخصّ أولاً: وضع Resend التجريبي يرفض المستلمين الآخرين بخطأ 403 أيضاً.
  if (status === 403 && message.includes('only send testing emails to your own')) {
    return 'resend_test_recipient_required';
  }
  if (
    message.includes('not verified') ||
    message.includes('invalid `from`') ||
    message.includes("invalid 'from'") ||
    message.includes('from address')
  ) {
    return 'resend_domain_not_verified';
  }
  if (status === 401 || message.includes('api key') || (status === 403 && message.includes('restricted'))) {
    return 'resend_api_key_invalid';
  }
  if (status === 429 || message.includes('rate limit')) {
    return 'resend_quota_exceeded';
  }
  if (status === 422 && message.includes('invalid')) {
    return 'invalid_recipient';
  }
  return 'email_delivery_failed';
}

/// هل نعيد المحاولة بعنوان Resend التجريبي؟
///
/// **فقط** إذا رفض Resend نطاق عنوان الإرسال، وفقط إذا لم يكن العنوان
/// المضبوط هو العنوان التجريبي أصلاً — وإلا لكانت «إعادة المحاولة» تكراراً
/// حرفياً للطلب نفسه. المستلم في هذا المشروع هو بريد صاحب الحساب، لذلك
/// العنوان التجريبي ينجح حيث يفشل نطاق غير موثّق.
export function shouldRetryWithSandbox(result, configuredFrom) {
  if (!result || result.ok) return false;
  if (configuredFrom === sandboxFromAddress) return false;
  return classifyResendFailure(result.status, result.raw) === 'resend_domain_not_verified';
}

/// يرسل التذكرة ويعيد `{ ok, code, status, usedFallback }`.
///
/// `send(from)` يُمرَّر كاعتماد خارجي: `fetch` في الإنتاج، دالة وهمية في
/// الاختبار. هذا ما يجعل كل مسار عطل قابلاً للاختبار بلا شبكة ولا مفاتيح.
export async function deliverSupportTicketEmail({
  send,
  configuredFrom,
  ticketId = '',
  log = null,
}) {
  const logger = log || { warn() {}, error() {} };
  let result;
  let usedFallback = false;
  try {
    result = await send(configuredFrom);
    if (shouldRetryWithSandbox(result, configuredFrom)) {
      logger.warn(
        `[support] نطاق عنوان الإرسال غير موثّق في Resend — إعادة المحاولة بعنوان تجريبي (التذكرة ${ticketId})`,
      );
      usedFallback = true;
      result = await send(sandboxFromAddress);
    }
  } catch (error) {
    logger.error(`[support] تعذّر الوصول إلى Resend (التذكرة ${ticketId}):`, error);
    return { ok: false, code: 'email_delivery_failed', status: 0, usedFallback: false };
  }
  if (result && result.ok) {
    return { ok: true, code: '', status: result.status, usedFallback };
  }
  const status = result ? result.status : 0;
  const code = classifyResendFailure(status, result ? result.raw : '');
  logger.error(
    `[support] رفض Resend التذكرة ${ticketId}: status=${status} code=${code} body=${String(result ? result.raw : '').slice(0, 500)}`,
  );
  return { ok: false, code, status, usedFallback };
}
