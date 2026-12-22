/// مهلة عبور الرسالة الصوتية على الخادم (٧ أيام).
///
/// **الفكرة:** الخادم صندوق بريد مؤقت لا مخزن دائم. النسخة الباقية هي نسخة
/// الجهاز (`VoiceStorageService` في مجلد التطبيق الداخلي)، فيُمسح من الخادم
/// بعد أسبوع ويبقى ما نزّله الطرفان.
///
/// **الحدّ المعروف لهذا التصميم:** من لم يفتح التطبيق خلال الأسبوع (سفر، مرض)
/// يفقد الرسالة قبل أن يسمعها. عُرْف المتلقي بالمهلة مسؤولية العميل، لا هذا
/// الملف؛ ولذلك يجب أن تُعلَن المدة على واجهة الرسالة.
const TTL_MS = 7 * 24 * 60 * 60 * 1000;

// v12: حدود الرفع. المقطع يُخزَّن قيمة واحدة (base64)، وحدّ قيمة SQLite في
// الكائن المتين ٢ ميغابايت، فما فوق ذلك كان يفشل بخطأ ٥٠٠ غير معالَج. الحدّ
// هنا يعيد ٤١٣ واضحاً ويمنع ملء الذاكرة بطلب ضخم. ١٫٥ مليون حرف ≈ ١٫١ ميغابايت صوت.
const MAX_AUDIO_BASE64_CHARS = 1_500_000;
const ID_PATTERN = /^[A-Za-z0-9_-]{1,128}$/;
const ALLOWED_MIME = new Set([
  'audio/m4a', 'audio/mp4', 'audio/x-m4a', 'audio/aac', 'audio/mpeg',
  'audio/mp3', 'audio/ogg', 'audio/webm', 'audio/wav', 'audio/x-wav',
]);
// صفحة المسح: بدل `list()` الذي يحمّل كل المقاطع الصوتية (base64) في الذاكرة
// دفعة واحدة عند كل رفع وكل منبّه.
const SWEEP_PAGE = 25;

export class VoiceMessagesObject {
  constructor(state, env) {
    this.state = state;
    this.env = env;
  }

  // يمسح المنتهي صفحةً صفحة، ويعيد أبكر وقت انتهاء لما بقي (أو Infinity).
  async sweepExpired() {
    const cutoff = Date.now() - TTL_MS;
    let earliestRemaining = Infinity;
    let startAfter;
    for (;;) {
      const options = { prefix: 'voice_', limit: SWEEP_PAGE };
      if (startAfter) options.startAfter = startAfter;
      const page = await this.state.storage.list(options);
      if (page.size === 0) break;
      for (const [key, value] of page) {
        startAfter = key;
        if (value && value.createdAt) {
          if (value.createdAt < cutoff) {
            await this.state.storage.delete(key);
          } else {
            earliestRemaining = Math.min(earliestRemaining, value.createdAt + TTL_MS);
          }
        }
      }
      if (page.size < SWEEP_PAGE) break;
    }
    return earliestRemaining;
  }

  async alarm() {
    const earliestRemaining = await this.sweepExpired();
    if (earliestRemaining < Infinity) {
      await this.state.storage.setAlarm(earliestRemaining);
    }
  }

  async fetch(request) {
    const url = new URL(request.url);

    if (request.method === 'OPTIONS') {
      return new Response(null, {
        status: 204,
        headers: {
          'Access-Control-Allow-Origin': '*',
          'Access-Control-Allow-Methods': 'GET, POST, DELETE, OPTIONS',
          'Access-Control-Allow-Headers': 'Content-Type, Authorization',
        },
      });
    }

    if (request.method === 'GET') {
      const parts = url.pathname.split('/').filter(Boolean);
      const filename = parts[parts.length - 1];
      const id = filename.replace(/\.(m4a|aac|mp3|ogg)$/i, '');
      const data = await this.state.storage.get('voice_' + id);
      if (!data) {
        return new Response('Voice message not found', {
          status: 404,
          headers: { 'Access-Control-Allow-Origin': '*' },
        });
      }

      let binaryString;
      try {
        binaryString = atob(data.audioBase64);
      } catch (_) {
        return new Response('Voice message corrupted', {
          status: 422,
          headers: { 'Access-Control-Allow-Origin': '*' },
        });
      }
      const bytes = new Uint8Array(binaryString.length);
      for (let i = 0; i < binaryString.length; i++) {
        bytes[i] = binaryString.charCodeAt(i);
      }

      return new Response(bytes, {
        status: 200,
        headers: {
          'Content-Type': ALLOWED_MIME.has(data.mimeType) ? data.mimeType : 'audio/m4a',
          'X-Content-Type-Options': 'nosniff',
          'Content-Length': bytes.byteLength.toString(),
          // **`private` لا `public`:** المقطع محادثة خاصة بين طرفين، و`public`
          // تسمح للوسطاء المشتركة (Shared Proxies/CDNs) بتخزينه وتقديمه لغير
          // صاحبه. و`private` تُبقي التخزين على جهاز المستلم وحده، مع بقاء
          // `max-age` و`immutable` كما كانا (المعرّف عشوائي والمحتوى ثابت).
          'Cache-Control': 'private, max-age=86400, immutable',
          'Access-Control-Allow-Origin': '*',
        },
      });
    }

    if (request.method === 'POST') {
      let payload;
      try {
        payload = await request.json();
      } catch (_) {
        return json({ error: 'invalid_json' }, 400);
      }

      const { id, senderId, recipientId, audioBase64, mimeType, durationMs } = payload;
      if (!id || !audioBase64) {
        return json({ error: 'missing_fields' }, 400);
      }
      if (typeof id !== 'string' || !ID_PATTERN.test(id) || typeof audioBase64 !== 'string') {
        return json({ error: 'invalid_fields' }, 400);
      }
      if (audioBase64.length > MAX_AUDIO_BASE64_CHARS) {
        return json({ error: 'payload_too_large' }, 413);
      }
      // v12: لا يُكتب فوق مقطع غيره. المعرّف يأتي من العميل، فبلا هذا الفحص
      // يستطيع حساب يعرف معرّف مقطع موجود أن يستبدل صوته بصوت آخر.
      const existing = await this.state.storage.get('voice_' + id);
      if (existing && existing.senderId && existing.senderId !== (senderId || '')) {
        return json({ error: 'id_taken' }, 409);
      }

      await this.state.storage.put('voice_' + id, {
        senderId: senderId || '',
        recipientId: recipientId || '',
        audioBase64,
        mimeType: ALLOWED_MIME.has(mimeType) ? mimeType : 'audio/m4a',
        durationMs: durationMs || 0,
        createdAt: Date.now(),
      });

      // Schedule DO alarm for cleanup if not already scheduled
      const currentAlarm = await this.state.storage.getAlarm();
      if (!currentAlarm) {
        await this.state.storage.setAlarm(Date.now() + TTL_MS);
      }

      // تنظيف استباقي بنفس مهلة `TTL_MS` (٧ أيام) — شبكة أمان ثانية إلى جانب
      // `alarm()`. كان التعليق هنا يقول «24 hours» وهو **مخالف للرقم الفعلي**،
      // والكود كان صحيحاً والتعليق كاذباً؛ وهذا أسوأ من غياب التعليق لأن من
      // يقرأ يبني على الرقم الخاطئ ثم يستغرب السلوك.
      await this.sweepExpired();

      return json({
        ok: true,
        id,
        durationMs: durationMs || 0,
      });
    }

    if (request.method === 'DELETE') {
      const parts = url.pathname.split('/').filter(Boolean);
      const filename = parts[parts.length - 1] || '';
      const id = filename.replace(/\.(m4a|aac|mp3|ogg)$/i, '');
      // **الحذف للمرسل وحده — إن جاء طالب.**
      //
      // المسار العام (`DELETE /v1/voice-messages/:id`) يمرّر هوية صاحب الرمز
      // في ترويسة `X-Requester-Id`، فنرفض إن لم يكن هو من رفع المقطع. أما
      // النداءات الداخلية (حذف الحساب، تنظيف المحادثات) فلا تحمل ترويسة —
      // ولا تصل إلى هنا من الخارج أصلاً لأن الكائن لا يُوجَّه إليه إلا عبر
      // Worker، وهو لا يمرّر ترويسة فارغة.
      const requesterId = request.headers.get('X-Requester-Id') || '';
      if (requesterId) {
        const stored = await this.state.storage.get('voice_' + id);
        if (stored && stored.senderId && stored.senderId !== requesterId) {
          return json({ error: 'forbidden' }, 403);
        }
      }
      await this.state.storage.delete('voice_' + id);
      return json({ ok: true });
    }

    return json({ error: 'not_found' }, 404);
  }
}

function json(body, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      'Content-Type': 'application/json; charset=utf-8',
      'Access-Control-Allow-Origin': '*',
    },
  });
}
