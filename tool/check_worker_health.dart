import 'dart:async';
import 'dart:convert';
import 'dart:io';

/// فحص صحة Worker المنشور فعلياً — يكشف الأعطال التي لا يراها التحليل المحلي.
///
/// الاستخدام:
///   dart run tool/check_worker_health.dart
///   dart run tool/check_worker_health.dart --base https://your-worker.workers.dev
///
/// يتصل بالخادم الحقيقي ويتحقق من المسارات الأساسية. لا يحتاج حساباً،
/// لأن الهدف هو التمييز بين:
///   - مسار غير موجود أو غير مُهيَّأ (مشكلة نشر حقيقية)
///   - مسار يعمل ويطلب مصادقة (سلوك صحيح)
void main(List<String> args) async {
  var base =
      'https://gameplanet-agora-token.oussamma6767.workers.dev';
  for (var index = 0; index < args.length; index++) {
    if (args[index] == '--base' && index + 1 < args.length) {
      base = args[index + 1];
    }
  }
  // النسخة التي نُحاكي بها تطبيقاً قديماً في فحص /v1/app/status.
  // كانت مثبَّتة عند '1.0.3' — أي أنه بعد رفع الإصدار صار الفحص يحاكي
  // نسخة أقدم ممّا يُنشر، فيمرّ بينما الخادم قد يقول للتطبيق الحقيقي
  // «حدّث». نقرؤها من pubspec كي تبقى صحيحة بعد كل رفع إصدار.
  final simulatedVersion = _publishedVersion();
  base = base.replaceAll(RegExp(r'/+$'), '');

  stdout.writeln('فحص صحة Worker: $base');
  stdout.writeln('');

  final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
  var failed = 0;

  for (final probe in _buildProbes(simulatedVersion)) {
    final result = await _run(client, base, probe);
    final icon = switch (result.verdict) {
      _Verdict.pass => 'OK  ',
      _Verdict.fail => 'FAIL',
      _Verdict.warn => 'WARN',
    };
    stdout.writeln('[$icon] ${probe.name}');
    stdout.writeln(
      '        ${result.method} ${probe.path} → ${result.status}'
      '${result.bodyPreview.isEmpty ? '' : ' · ${result.bodyPreview}'}',
    );
    if (result.verdict != _Verdict.pass) {
      stdout.writeln('        ${result.error ?? probe.explanation}');
    }
    if (result.verdict == _Verdict.fail) failed++;
  }

  client.close(force: true);

  stdout.writeln('');
  if (failed == 0) {
    stdout.writeln('النتيجة: كل المسارات الحرجة سليمة.');
  } else {
    stdout.writeln('النتيجة: $failed فحص فاشل — راجع الأعطال أعلاه.');
    stdout.writeln(
      '\nتذكير: إن كان الفشل 503 مع كلمة not_configured، فالسبب غالباً '
      'binding ناقص في wrangler.toml أو لم يُنشر Worker بعد.',
    );
  }
  exit(failed == 0 ? 0 : 1);
}

Future<_ProbeResult> _run(
  HttpClient client,
  String base,
  _Probe probe,
) async {
  try {
    final uri = Uri.parse('$base${probe.path}');
    final request = await client.openUrl(probe.method, uri);
    for (final entry in probe.headers.entries) {
      request.headers.set(entry.key, entry.value);
    }
    request.headers.set('Accept', 'application/json');
    if (probe.body != null) {
      request.headers.contentType = ContentType.json;
      request.write(probe.body);
    }
    final response = await request.close().timeout(
      const Duration(seconds: 25),
    );
    final raw = await response
        .transform(utf8.decoder)
        .join()
        .timeout(const Duration(seconds: 15));
    final preview = raw.length > 120 ? '${raw.substring(0, 120)}…' : raw;

    final verdict = probe.expect(response.statusCode, raw);
    return _ProbeResult(
      method: probe.method,
      status: response.statusCode,
      bodyPreview: preview,
      verdict: verdict,
    );
  } on SocketException catch (error) {
    return _ProbeResult(
      method: probe.method,
      status: 'شبكة',
      bodyPreview: 'تعذر الاتصال بالخادم',
      verdict: _Verdict.fail,
      error: error.message,
    );
  } on TimeoutException {
    return _ProbeResult(
      method: probe.method,
      status: 'مهلة',
      bodyPreview: 'انتهت المهلة',
      verdict: _Verdict.warn,
    );
  } on HttpException catch (error) {
    return _ProbeResult(
      method: probe.method,
      status: 'خطأ',
      bodyPreview: error.message,
      verdict: _Verdict.fail,
    );
  }
}

/// ترتيب الفحوص: من الأعمق إلى الأكثر تعقيداً.
/// (يُبنى داخل `_runAll` لأن بعض المسارات تعتمد على نسخة التطبيق.)
List<_Probe> _buildProbes(String simulatedVersion) => <_Probe>[
  _Probe(
    name: 'صحة الخادم /health',
    path: '/health',
    method: 'GET',
    explanation: 'المسار الأساسي لا يستجيب. Worker غير منشور أو انهار.',
    expect: (status, body) =>
        status == 200 ? _Verdict.pass : _Verdict.fail,
  ),
  _Probe(
    name: 'حالة التطبيق /v1/app/status',
    path: '/v1/app/status?appVersion=$simulatedVersion',
    method: 'GET',
    explanation:
        'شاشة البداية تعتمد عليه. إن فشل، لا يستطيع التطبيق معرفة '
        'وضع الصيانة أو التحديث.',
    expect: (status, body) {
      if (status != 200) return _Verdict.fail;
      try {
        final data = jsonDecode(body) as Map<String, dynamic>;
        final reported = data['latestVersion'];
        if (reported is! String) return _Verdict.warn;
        // قارن مع pubspec.yaml محلياً للتأكد من عدم وجود انحراف.
        final pubspec = File('pubspec.yaml').readAsStringSync();
        final local = RegExp(
          r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+)',
          multiLine: true,
        ).firstMatch(pubspec)?.group(1);
        if (local != null && reported != local) {
          return _Verdict.fail;
        }
      } on FormatException {
        return _Verdict.fail;
      }
      return _Verdict.pass;
    },
  ),
  _Probe(
    name: 'التحقق من Firebase (Agora token)',
    path: '/v1/agora/token',
    method: 'POST',
    body: '{}',
    explanation:
        'توقّع 401. إن رأيت 503 فمفتاح Firebase معطوب — '
        'هذا يُعطّل الميكروفون وكل الألعاب الحية.',
    expect: (status, body) {
      if (status == 401) return _Verdict.pass;
      if (status == 503 || body.contains('not_configured')) {
        return _Verdict.fail;
      }
      return _Verdict.warn;
    },
  ),
  _Probe(
    name: 'دليل المستخدمين /v1/users/online',
    path: '/v1/users/online',
    method: 'GET',
    explanation:
        'توقّع 401. إن رأيت 503 فقواعد Firestore الإدارية معطوبة.',
    expect: (status, body) {
      if (status == 401) return _Verdict.pass;
      if (status == 503) return _Verdict.fail;
      return _Verdict.warn;
    },
  ),
  _Probe(
    name: 'قناة Goalball (WebSocket)',
    path: '/v1/goalball/health-check-room',
    method: 'GET',
    headers: const {
      'Upgrade': 'websocket',
      'Connection': 'Upgrade',
      'Sec-WebSocket-Version': '13',
      'Sec-WebSocket-Key': 'dGhlIHNhbXBsZSBub25jZQ==',
    },
    explanation:
        'توقّع 401 (المسار يعمل ويطلب مصادقة). '
        'إن رأيت 503 not_configured فالـ Durable Object binding ناقص.',
    expect: (status, body) {
      if (status == 401) return _Verdict.pass;
      if (status == 503) return _Verdict.fail;
      return _Verdict.warn;
    },
  ),
  _Probe(
    name: 'قناة 99 (WebSocket)',
    path: '/v1/ninety-nine/health-check-room',
    method: 'GET',
    headers: const {
      'Upgrade': 'websocket',
      'Connection': 'Upgrade',
      'Sec-WebSocket-Version': '13',
      'Sec-WebSocket-Key': 'dGhlIHNhbXBsZSBub25jZQ==',
    },
    explanation:
        'توقّع 401. إن رأيت 503 not_configured فالـ Durable Object ناقص.',
    expect: (status, body) {
      if (status == 401) return _Verdict.pass;
      if (status == 503) return _Verdict.fail;
      return _Verdict.warn;
    },
  ),
  _Probe(
    name: 'حماية كلمة المرور',
    path: '/v1/rooms/password/join',
    method: 'POST',
    body: '{}',
    explanation: 'توقّع 401. إن رأيت 503 فـ Durable Object ناقص.',
    expect: (status, body) {
      if (status == 401) return _Verdict.pass;
      if (status == 503) return _Verdict.fail;
      return _Verdict.warn;
    },
  ),
  _Probe(
    name: 'الحضور العام',
    path: '/v1/app/presence',
    method: 'POST',
    body: '{}',
    explanation: 'توقّع 401. إن رأيت 503 فـ Durable Object ناقص.',
    expect: (status, body) {
      if (status == 401) return _Verdict.pass;
      if (status == 503) return _Verdict.fail;
      return _Verdict.warn;
    },
  ),
];

/// نسخة التطبيق المنشورة، مقروءةً من `pubspec.yaml`.
///
/// **لماذا نقرأها ولا نكتبها ثابتة؟** لأن ثابتاً واحداً (`1.0.3`) صار كذباً
/// بعد رفع الإصدار: الفحص كان يحاكي نسخة **أقدم** ممّا يُنشر فعلاً، فيمرّ
/// بينما الخادم قد يقول للتطبيق الحقيقي «يوجد تحديث». الفحص كان يقيس تلقاء
/// نفسه. والقراءة من المصدر الوحيد للحقيقة تُنهي هذا الصنف من البلى.
///
/// وإن تعذّرت القراءة **نفشل ولا نخمّن**: نسخة مُخترَعة تُنتج بلاغاً كاذباً.
String _publishedVersion() {
  final pubspec = File('pubspec.yaml');
  if (!pubspec.existsSync()) {
    stderr.writeln(
      'تعذّر قراءة pubspec.yaml — شغّل الفحص من جذر المستودع.',
    );
    exit(2);
  }
  final match = RegExp(
    r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+)',
    multiLine: true,
  ).firstMatch(pubspec.readAsStringSync());
  final version = match?.group(1);
  if (version == null) {
    stderr.writeln('pubspec.yaml لا يحوي سطر version صالحاً.');
    exit(2);
  }
  return version;
}

enum _Verdict { pass, warn, fail }

class _Probe {
  const _Probe({
    required this.name,
    required this.path,
    required this.method,
    this.headers = const {},
    this.body,
    this.explanation = '',
    required this.expect,
  });

  final String name;
  final String path;
  final String method;
  final Map<String, String> headers;
  final String? body;
  final String explanation;
  final _Verdict Function(int status, String body) expect;
}

class _ProbeResult {
  const _ProbeResult({
    required this.method,
    required this.status,
    required this.bodyPreview,
    required this.verdict,
    this.error,
  });

  final String method;
  final Object status;
  final String bodyPreview;
  final _Verdict verdict;
  final String? error;
}
