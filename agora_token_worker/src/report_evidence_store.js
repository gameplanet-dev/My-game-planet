/// مخزن أدلة البلاغ — **مقصود أن يكون كائناً مستقلاً عن `voice_messages.js`**.
///
/// **ولماذا لا نعيد استعمال مخزن الرسائل الصوتية:** ذاك صندوق بريد مؤقت يمسح
/// كل ما فيه بعد ٧ أيام (`TTL_MS`). والدليل ليس بريداً عابراً بل **مُستند في
/// شكوى**: لو دخل معه لمات الدليل في أسبوع، فتبقى تذكرة البلاغ قائمة والإدارة
/// تفتحها فلا تجد ما تسمعه — أسوأ من عدم الإرفاق أصلاً، لأن المُبلِّغ ظنّ أنه
/// أرفق.
///
/// **وثانياً — وهو الأخطر:** `GET` في مخزن الرسائل **بلا مصادقة** ورؤوسه
/// `Access-Control-Allow-Origin: *`، فمن عرف المعرّف سمع المقطع. ودليل البلاغ
/// **مادة خلاف بين طرفين**، لا يجوز أن يكون بهذا الانكشاف. فهنا: القراءة
/// **للمشرف وحده**، والرفع لصاحب الحساب وحده.
///
/// **والثالثة، وهي التي جعلتني أفضل كائناً منفصلاً:** بادئة المفاتيح هنا
/// `evidence_` لا `voice_`. ولو تقاسما التخزين لكان `alarm()` في مخزن الرسائل
/// يمسح ببادئة `voice_` وحدها، فنجا الدليل — لكن `storage.list()` تمرّ على كل
/// المفاتيح، وكان نموّ أدلة البلاغ يُبطئ دورة التنظيف. الفصل يبقي كل مهمة في
/// نطاقها.
///
/// **ما يُحفظ:** المقطع نفسه + جهة الرسالة + وقتها + صاحب البلاغ. فالجهة
/// والوقت يُظهران للمشرف أن المقطع من المحادثة المعنية فعلاً، لا ملف رفعه
/// المُبلِّغ من خارجها.
export class ReportEvidenceStore {
  constructor(state, env) {
    this.state = state;
    this.env = env;
  }

  async fetch(request) {
    const url = new URL(request.url);

    if (request.method === 'OPTIONS') {
      return new Response(null, {
        status: 204,
        headers: corsHeaders(),
      });
    }

    if (request.method === 'GET') {
      // **الحارس الحقيقي في `index.js`** حيث تُفحَص الهوية ودور المشرف قبل
      // الوصول إلى هنا؛ فالكائن لا يرى الرمز أصلاً. لكن نبقى متحفظين: لا نرجع
      // شيئاً إن لم تكن البادئة واضحة، حتى لا يتحوّل الكائن إلى قارئ عام لو
      // أُضيف مسار أمامي جديد سهواً.
      const id = evidenceIdFromPath(url.pathname);
      if (!id) {
        return json({ error: 'not_found' }, 404);
      }
      const data = await this.state.storage.get('evidence_' + id);
      if (!data) {
        return new Response('Evidence not found', {
          status: 404,
          headers: corsHeaders(),
        });
      }

      const binaryString = atob(data.audioBase64);
      const bytes = new Uint8Array(binaryString.length);
      for (let i = 0; i < binaryString.length; i++) {
        bytes[i] = binaryString.charCodeAt(i);
      }

      return new Response(bytes, {
        status: 200,
        headers: {
          'Content-Type': data.mimeType || 'audio/m4a',
          'Content-Length': bytes.byteLength.toString(),
          // **لا تخزين مؤقت عام:** هذه مادة خلاف بين طرفين، فلا تُحفظ في
          // وسائط وسيطة مشتركة. `private` تمنع أي كاش مشترك.
          'Cache-Control': 'private, no-store',
          ...corsHeaders(),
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

      const { id, audioBase64 } = payload;
      if (!id || !audioBase64) {
        return json({ error: 'missing_fields' }, 400);
      }

      // **سقف الحجم:** الدليل مقطع واحد من محادثة، لا تسجيل ساعات. ورفض
      // الملف الضخم هنا يمنع حجب المخزن بحجّة «دليل».
      const maxBase64Length = 8 * 1024 * 1024; // ~6 ميغابايت فعلية
      if (typeof audioBase64 !== 'string' || audioBase64.length > maxBase64Length) {
        return json({ error: 'evidence_too_large' }, 413);
      }

      // **ولا كتابة فوقية على دليل قائم.** المعرّف يختاره العميل، فبلا هذا
      // الشرط يستطيع رافع أن يكتب فوق دليل غيره بنفس المعرّف — فيُستبدل
      // المقطع الذي يسمعه المشرف، والتذكرة تشير إلى الدليل نفسه. والدليل
      // مادة خلاف، وتغييره بعد الرفع يُبطل قيمته كدليل أصلاً.
      // والاستثناء الوحيد: صاحب الدليل نفسه يعيد رفع المقطع ذاته (إعادة
      // محاولة بعد انقطاع) — وهذا لا يغيّر هوية الرافع.
      const existing = await this.state.storage.get('evidence_' + id);
      if (existing) {
        const sameReporter = Boolean(existing.reporterId) &&
          existing.reporterId === (payload.reporterId || '');
        if (!sameReporter) {
          return json({ error: 'evidence_exists' }, 409);
        }
      }

      await this.state.storage.put('evidence_' + id, {
        ticketId: payload.ticketId || '',
        reporterId: payload.reporterId || '',
        messageId: payload.messageId || '',
        authorId: payload.authorId || '',
        authoredByMe: payload.authoredByMe === true,
        sentAt: payload.sentAt || '',
        audioBase64,
        mimeType: payload.mimeType || 'audio/m4a',
        durationMs: payload.durationMs || 0,
        // **`createdAt` للعرض لا للمسح:** لا `alarm()` هنا إطلاقاً. الدليل
        // يبقى ما بقيت التذكرة، والتخلص منه مسؤولية حذف التذكرة نفسها.
        createdAt: Date.now(),
      });

      return json({ ok: true, id });
    }

    if (request.method === 'DELETE') {
      const id = evidenceIdFromPath(url.pathname);
      if (!id) {
        return json({ error: 'not_found' }, 404);
      }
      const existing = await this.state.storage.get('evidence_' + id);
      // الحذف المتكرّر ليس خطأ: التذكرة قد تُحذف مرتين (مرة من صاحبها ومرة
      // من المشرف)، والثانية تجد لا شيء. وإرجاع 404 هنا يجعل الحذف الثاني
      // يبدو فشلاً فيُعلن للمستخدم «تعذّر الحذف» وهو حُذف فعلاً.
      if (!existing) return json({ ok: true });
      // **ومن يحذف:** المشرف، أو صاحب البلاغ نفسه. والهوية تُمرَّر من
      // `index.js` بعد التحقق من الرمز — فالكائن لا يرى الرمز ولا يثق
      // بجسم الطلب. وغياب الهوية يعني «لا أحد» لا «الجميع».
      const requesterId = request.headers.get('X-Requester-Id') || '';
      const requesterIsAdmin = request.headers.get('X-Requester-Admin') === 'true';
      if (!requesterIsAdmin && existing.reporterId && existing.reporterId !== requesterId) {
        return json({ error: 'forbidden' }, 403);
      }
      await this.state.storage.delete('evidence_' + id);
      return json({ ok: true });
    }

    return json({ error: 'not_found' }, 404);
  }
}

/// يستخرج معرّف الدليل من المسار، ولا يقبل إلا ما يطابق صيغة المعرّف المتوقعة.
///
/// **ولماذا صيغة صريحة لا مجرد أخذ آخر مقطع:** المسار يأتي من الشبكة. ولو
/// أخذنا أي نصّ لصار `DELETE /.../..` ونحوه مدخلاً لتخمين مفاتيح. فالتقييد
/// بـ`[A-Za-z0-9_-]` يمنع ذلك في أبسط صورة.
///
/// **والفحص على اسم المسار نفسه شرطٌ لا زيادة:** مسار بلا معرّف
/// (`/v1/report-evidence/`) يترك مقطعاً أخيراً هو **`report-evidence`** وهو
/// يطابق الصيغة (١٤ حرفاً بحروف صحيحة)، فيُقرأ المفتاح `evidence_report-evidence`
/// ويكتبه حذفٌ عابر. فالحرمان هنا يمنع أن يصير اسم المسار نفسه مفتاحاً.
export function evidenceIdFromPath(pathname) {
  const parts = pathname.split('/').filter(Boolean);
  const filename = parts[parts.length - 1] || '';
  const id = filename.replace(/\.(m4a|aac|mp3|ogg)$/i, '');
  // **الفحص بعد إزالة الامتداد لا قبله:** `report-evidence.m4a` يصير بعد
  // الإزالة `report-evidence`، وهو يطابق الصيغة. فلو فحصنا الاسم الخام وحده
  // لمرّ `report-evidence.m4a` إلى المفتاح.
  if (id === 'report-evidence') return null;
  if (!/^[A-Za-z0-9_-]{8,120}$/.test(id)) return null;
  return id;
}

function corsHeaders() {
  return {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, DELETE, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization, X-Device-Fingerprint',
  };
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
