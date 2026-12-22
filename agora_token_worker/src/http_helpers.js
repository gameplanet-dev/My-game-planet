// أدوات HTTP مشتركة: سياسة CORS وباني الاستجابة الموحّد.
// استُخرجت من index.js ضمن تقسيم الملفات الكبيرة (بلا تغيير سلوك).

export function corsOriginFor(request, env) {
  const origin = request.headers.get('Origin') || '';
  const configured = (env.ALLOWED_ORIGINS || '').split(',').map(s => s.trim()).filter(Boolean);
  const allowed = configured.length ? configured : ['https://game-planet-20e91.web.app', 'https://game-planet-20e91.firebaseapp.com'];
  if (origin && allowed.includes(origin)) return origin;
  // تطبيقات الجوال لا ترسل Origin؛ لا نكشف * بل نعيد أول أصل مسموح
  if (!origin) return allowed[0];
  return allowed[0];
}


export function response(body, status = 200, requestForCors = null, envForCors = null) {
  const headers = {
    'Content-Type': 'application/json; charset=utf-8',
    'Access-Control-Allow-Headers': 'Authorization, Content-Type, X-Device-Fingerprint',
    'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
    'Vary': 'Origin',
  };
  if (requestForCors && envForCors) {
    headers['Access-Control-Allow-Origin'] = corsOriginFor(requestForCors, envForCors);
  } else {
    headers['Access-Control-Allow-Origin'] = 'https://game-planet-20e91.web.app';
  }
  return new Response(body == null ? null : JSON.stringify(body), { status, headers });
}
