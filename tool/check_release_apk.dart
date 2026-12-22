import 'dart:convert';
import 'dart:io';

/// فحص **الناتج المبنيّ** (الـAPK) لا المصدر.
///
/// الاستخدام:
///   dart run tool/check_release_apk.dart [مسار الـAPK]
/// والافتراضي: `build/app/outputs/flutter-apk/app-release.apk`.
///
/// **لماذا أداة ثانية بعد `check_release_readiness.dart`؟**
/// لأنّ تلك تفحص **النيّة** (الإصدار في `pubspec`، المعرّف في Gradle، الأسرار
/// موجودة) و**لا تفحص الناتج إطلاقاً** — صفر إشارة إلى `apk` أو `unzip` في
/// ملفّها. والفرق ليس شكلياً: الشجرة قد تقول `com.oussama.gameplanet` والـAPK
/// قد يحمل غيره (بناء قديم، تغيير لم يُبنَ، `applicationIdSuffix`)، وقد يكون
/// موقّعاً **بمفتاح debug** بلا أن يشتكي أحد (لأنّ Gradle يُسقط إعداد التوقيع
/// صامتاً إن غاب `key.properties`).
///
/// **والقاعدة:** الـAPK هو الشاهد الوحيد. اقرأ الملفّ لا ما تظنّه عنه.
///
/// وهذا الفحص يُشغَّل **بعد** `flutter build apk --release`، ولا يبنى من تلقاء
/// نفسه: بناء الـrelease لا يختبر شيئاً، فوجوده وحده ليس دليلاً.
void main(List<String> args) {
  final apkPath = args.isNotEmpty
      ? args.first
      : 'build/app/outputs/flutter-apk/app-release.apk';

  final checks = <_Check>[];

  final apk = File(apkPath);
  if (!apk.existsSync()) {
    stdout.writeln('FAIL لا يوجد APK في: $apkPath');
    stdout.writeln('        ابنِ أولاً: flutter build apk --release');
    exit(1);
  }

  final sizeBytes = apk.lengthSync();
  checks.add(_checkSize(sizeBytes));
  checks.addAll(_checkAbi(apkPath));
  checks.add(_checkNotDebuggable(apkPath));
  checks.add(_checkIdentity(apkPath));
  checks.add(_checkSignature(apkPath));
  checks.add(_checkAot(apkPath));

  var blocking = 0;
  var warnings = 0;

  stdout.writeln('  فحص ناتج البناء — $apkPath');
  stdout.writeln('─' * 66);
  for (final check in checks) {
    final icon = switch (check.level) {
      _Level.ok => 'OK  ',
      _Level.warning => 'WARN',
      _Level.blocker => 'FAIL',
    };
    stdout.writeln('[$icon] ${check.title}');
    if (check.detail != null) {
      stdout.writeln('        ${check.detail}');
    }
    if (check.level == _Level.blocker) blocking++;
    if (check.level == _Level.warning) warnings++;
  }

  stdout.writeln('─' * 66);
  stdout.writeln(
    'الملخص: $blocking مانع، $warnings تحذير، '
    '${checks.length - blocking - warnings} سليم.',
  );

  if (blocking > 0) {
    stdout.writeln('\nلا توزّع هذا الـAPK قبل إصلاح الموانع أعلاه.');
  } else if (warnings > 0) {
    stdout.writeln('\nلا موانع. راجع التحذيرات قبل التوزيع.');
  } else {
    stdout.writeln('\nالناتج سليم للتوزيع.');
  }

  exit(blocking > 0 ? 1 : 0);
}

/// حجم معقول. العتبة **حدّ أعلى** لا زخرفة: تضخّم صامت مقيس في هذا المشروع
/// (APK كان ١٧٧ ميغا لحمله ثلاث معماريات) لا يشتكي منه أي فحص آخر.
_Check _checkSize(int bytes) {
  final mb = bytes / (1024 * 1024);
  final text = '${mb.toStringAsFixed(1)} ميغا';
  // ١٥٠ ميغا سقفٌ سخيّ: المقيس الآن ١٣٥ (منها ~٦٢ مكتبات Agora). وتجاوزه
  // يعني عودة معمارية ثانية أو أصل ضخم — لا خطأ برمجة.
  if (mb > 150) {
    return _Check(
      'حجم الـAPK',
      _Level.warning,
      '$text — تحقّق من المعماريات والأصول (كان ١٣٥ ميغا)',
    );
  }
  if (mb < 20) {
    // صغير جداً ⇒ غالباً الأصول أو المعمارية الأصلية سقطت.
    return _Check(
      'حجم الـAPK',
      _Level.warning,
      '$text — صغير بشكل مريب لمشروع فيه Agora وأصول صوتية',
    );
  }
  return _Check('حجم الـAPK', _Level.ok, text);
}

/// **المعمارية: `arm64-v8a` وحدها.** هذا فحص عطلٍ وقع فعلاً — الـAPK كان
/// يحمل `armeabi-v7a` و`x86_64` ولا يعمل منهما شيء على أي جهاز مستهدف،
/// فبلغ ١٧٧ ميغا. والـ`jniLibs.excludes` في `build.gradle.kts` هو العلاج،
/// و**لا اختبار يقيسه في أي موضع آخر**.
List<_Check> _checkAbi(String apkPath) {
  final listing = _unzipList(apkPath);
  if (listing == null) {
    return [
      const _Check(
        'المعماريات',
        _Level.warning,
        'تعذّر قراءة الـAPK (unzip غير متاح؟)',
      ),
    ];
  }
  final archs = <String>{};
  for (final line in listing) {
    final match = RegExp(r'lib/([^/]+)/').firstMatch(line);
    if (match != null) archs.add(match.group(1)!);
  }

  if (archs.isEmpty) {
    return const [
      _Check('المعماريات', _Level.blocker, 'لا مكتبات أصلية — الخروج بمحرك Flutter؟'),
    ];
  }
  if (archs.length > 1) {
    return [
      _Check(
        'المعماريات',
        _Level.blocker,
        '${archs.join(" · ")} — يجب arm64-v8a وحدها. '
            'أعِد `jniLibs.excludes` في build.gradle.kts.',
      ),
    ];
  }
  if (!archs.contains('arm64-v8a')) {
    return [
      _Check('المعماريات', _Level.blocker, '${archs.join(" · ")} — لا arm64-v8a'),
    ];
  }
  return [
    _Check('المعماريات', _Level.ok, archs.join(' · ')),
  ];
}

/// **هل قابل للتنقيح؟** نسخة release قابلة للتنقيح تُوزَّع على المستخدمين
/// بلا أن يشتكي شيء، وهي تتيح ربط مُنقّح وقراءة الذاكرة. الفحص يقرأ
/// `debuggable` من البيان **داخل الـAPK** لا من الملفّ المصدر.
_Check _checkNotDebuggable(String apkPath) {
  final out = _run('aapt2', ['dump', 'xmltree', '--file', 'AndroidManifest.xml', apkPath]);
  if (out == null) {
    return const _Check(
      'غير قابل للتنقيح',
      _Level.warning,
      'تعذّر تشغيل aapt2 — لم يُفحص',
    );
  }
  if (out.contains('0xffffffff               # android:debuggable')) {
    return const _Check(
      'غير قابل للتنقيح',
      _Level.blocker,
      'android:debuggable مُفعَّل في نسخة release',
    );
  }
  return const _Check('غير قابل للتنقيح', _Level.ok, 'uploadDebuggable غائب');
}

/// **الهوية من الـAPK لا من `pubspec`.** الشجرة قد تكون أُسِئ بناؤها أو
/// بُنيت قبل تغيير، والـAPK يحمل الحقيقة.
_Check _checkIdentity(String apkPath) {
  final out = _run('aapt2', ['dump', 'badging', apkPath]);
  if (out == null) {
    return const _Check('الهوية', _Level.warning, 'تعذّر تشغيل aapt2');
  }
  final pkg = RegExp(r"package: name='([^']+)'").firstMatch(out)?.group(1);
  final verCode = RegExp(r"versionCode='([^']+)'").firstMatch(out)?.group(1);
  final verName = RegExp(r"versionName='([^']+)'").firstMatch(out)?.group(1);

  if (pkg == null) {
    return const _Check('الهوية', _Level.blocker, 'لا معرّف في البيان');
  }

  final pubspec = File('pubspec.yaml').readAsStringSync();
  final expected = RegExp(
    r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+)',
    multiLine: true,
  ).firstMatch(pubspec)?.group(1);

  final detail = '$pkg · $verName+$verCode';
  if (expected != null && verName != expected) {
    return _Check(
      'الهوية',
      _Level.blocker,
      '$detail — و`pubspec` يقول $expected. أعِد البناء.',
    );
  }
  if (pkg != 'com.oussama.gameplanet') {
    return _Check('الهوية', _Level.blocker, '$detail — معرّف غير متوقّع');
  }
  return _Check('الهوية', _Level.ok, detail);
}

/// **هل وُقّع بمفتاح إصدار أم بمفتاح debug؟**
///
/// هذا أخطر فحص في الملفّ، لأنّ العطل **صامت تماماً**: إن غاب
/// `key.properties` يتخطّى Gradle كتلة التوقيع (`if (…exists())`) ويُكمل
/// بمفتاح debug بلا تحذير. والنتيجة: نسخة تُثبَّت، وتعمل، وتبدو سليمة —
/// **ولا يمكن رفعها إلى Play**، وإن رُفعت مرّة بمفتاح آخر فلا يمكن تحديثها.
_Check _checkSignature(String apkPath) {
  final out = _run('apksigner', ['verify', '--print-certs', '-v', apkPath]);
  if (out == null) {
    return const _Check(
      'التوقيع',
      _Level.warning,
      'تعذّر تشغيل apksigner — لم يُفحص',
    );
  }

  final dn = RegExp(r'certificate DN: (.+)').firstMatch(out)?.group(1)?.trim();
  final v2 = out.contains('Verified using v2 scheme (APK Signature Scheme v2): true');

  if (dn == null) {
    return const _Check('التوقيع', _Level.blocker, 'لا شهادة — الـAPK غير موقّع');
  }
  // مفتاح debug يحمل CN=Android Debug و O=Android — اسم صريح يسهل رصده.
  final isDebug = dn.contains('Android Debug') || dn.contains('CN=Android');
  if (isDebug) {
    return _Check(
      'التوقيع',
      _Level.blocker,
      'مفتاح **debug** لا إصدار: $dn — لا يُرفع إلى Play',
    );
  }
  if (!out.contains('Verified using v2 scheme') || !v2) {
    return _Check(
      'التوقيع',
      _Level.warning,
      '$dn · مخطّط v2 غير مُفعَّل (لازم لأندرويد ٧+)',
    );
  }
  final sha = RegExp(
    r'certificate SHA-1 digest: ([0-9a-f]+)',
  ).firstMatch(out)?.group(1);
  return _Check(
    'التوقيع',
    _Level.ok,
    'مفتاح إصدار · v2 مُفعَّل · SHA-1 ${sha?.substring(0, 12) ?? "?"}…',
  );
}

/// **هل الكود مُترجَم آليّاً (AOT) أم JIT؟** نسخة release يجب أن تحمل
/// `libapp.so` بصيغة ELF مشتركة، ولا تحمل أي snapshot من نوع JIT
/// (`kernel_blob` / `*_snapshot`). وجود الأخير يعني نسخة debug مُتنكّرة
/// بلافتة release — وهي أبطأ كثيراً وتكشف الشيفرة.
_Check _checkAot(String apkPath) {
  final listing = _unzipList(apkPath);
  if (listing == null) {
    return const _Check('ترجمة AOT', _Level.warning, 'تعذّر قراءة الـAPK');
  }
  final jitMarkers = listing
      .where((l) => l.contains('kernel_blob') || l.contains('_snapshot'))
      .toList();
  if (jitMarkers.isNotEmpty) {
    return _Check(
      'ترجمة AOT',
      _Level.blocker,
      'آثار JIT: ${jitMarkers.take(3).join(" · ")} — نسخة debug مُتنكّرة',
    );
  }
  if (!listing.any((l) => l.endsWith('libapp.so'))) {
    return const _Check(
      'ترجمة AOT',
      _Level.blocker,
      'لا libapp.so — الكود غير مُترجَم آليّاً',
    );
  }
  return const _Check('ترجمة AOT', _Level.ok, 'libapp.so فقط · لا آثار JIT');
}

/// مسارات أدوات أندرويد تحت `build-tools/<version>/` لا `platform-tools/`.
String? _androidTool(String name) {
  final sdk = Platform.environment['ANDROID_HOME'] ??
      Platform.environment['ANDROID_SDK_ROOT'] ??
      '${Platform.environment['LOCALAPPDATA']}\\Android\\Sdk';
  final ext = Platform.isWindows ? '.exe' : '';
  final bat = Platform.isWindows && name == 'apksigner' ? '.bat' : ext;
  final dir = Directory('$sdk/build-tools');
  if (!dir.existsSync()) return null;
  final versions = dir.listSync().whereType<Directory>().toList()
    ..sort((a, b) => b.path.compareTo(a.path));
  for (final v in versions) {
    final candidate = File('${v.path}${Platform.pathSeparator}$name$bat');
    if (candidate.existsSync()) return candidate.path;
  }
  return null;
}

Map<String, String> _buildEnvironment() {
  final env = Map<String, String>.from(Platform.environment);
  const jbrPath = r'C:\Program Files\Android\Android Studio\jbr';
  final currentJavaHome = env['JAVA_HOME'];
  if ((currentJavaHome == null || !Directory(currentJavaHome).existsSync()) &&
      Directory(jbrPath).existsSync()) {
    env['JAVA_HOME'] = jbrPath;
    final binPath = '$jbrPath\\bin';
    env['PATH'] = '$binPath;${env['PATH'] ?? ''}';
  }
  return env;
}

/// يُشغّل أداة ويعيد الخرج، أو `null` إن تعذّر تشغيلها.
///
/// ملاحظة مهمّة: `apksigner` على ويندوز ملفّ **دفعة (`.bat`)**، فتمريره مساراً
/// بنمط POSIX (`/tmp/x.apk`) **لا يُنتج خطأً ولا خرجاً** فيبدو الفحص ناجحاً
/// كذباً. ولذلك نُمرّر المسار كما هو من الشِلّ ونكتشف `null` صراحةً.
String? _run(String tool, List<String> args) {
  final path = _androidTool(tool) ?? tool;
  try {
    final result = Process.runSync(path, args, environment: _buildEnvironment());
    if (result.exitCode != 0 && (result.stdout as String).trim().isEmpty) {
      return null;
    }
    return '${result.stdout}${result.stderr}';
  } on ProcessException {
    return null;
  }
}

/// يعيد أسطر `unzip -l`، أو null عند تعذّره.
List<String>? _unzipList(String apkPath) {
  String? out;
  // الجافا تُوفّر قراءة ZIP بلا أدوات خارجية، وهي أضمن من `unzip` الغائب
  // على كثير من أنظمة ويندوز. نجرب `unzip` ثم نسقط إلى قراءة Dart.
  out = _run('unzip', ['-l', apkPath]);
  if (out != null && out.contains('lib/')) {
    return const LineSplitter().convert(out);
  }
  return _listZipByDart(apkPath);
}

/// بديل محمول: `jar tf` ثم قراءة الملفّ مباشرة عبر `dart:io` + ترويسة ZIP.
/// الأبسط والأوثق: `jar tf` من JDK المرفق مع Android Studio.
List<String>? _listZipByDart(String apkPath) {
  const jbrJar = r'C:\Program Files\Android\Android Studio\jbr\bin\jar.exe';
  final candidates = [
    if (File(jbrJar).existsSync()) jbrJar,
    'jar',
  ];
  final env = _buildEnvironment();
  for (final jar in candidates) {
    try {
      final result = Process.runSync(jar, ['tf', apkPath], environment: env);
      if (result.exitCode == 0) {
        return const LineSplitter().convert(result.stdout as String);
      }
    } on ProcessException {
      continue;
    }
  }
  return null;
}

class _Check {
  const _Check(this.title, this.level, this.detail);
  final String title;
  final _Level level;
  final String? detail;
}

enum _Level { ok, warning, blocker }
