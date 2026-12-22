import 'dart:convert';
import 'dart:io';

/// فحص جاهزية شامل قبل النشر.
/// الاستخدام: dart run tool/check_release_readiness.dart
///
/// يفحص ما يمكن فحصه ثابتاً دون بناء، ويفشل بترتيب واضح.
void main() {
  final checks = <_Check>[];

  checks.add(_checkVersionConsistency());
  checks.add(_checkApplicationId());
  checks.add(_checkFirebasePackageMatch());
  checks.add(_checkSigningSecrets());
  checks.add(_checkNotificationChannels());
  checks.add(_checkLocalizationCompleteness());
  checks.add(_checkWorkerSecrets());

  var blocking = 0;
  var warnings = 0;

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

  stdout.writeln('');
  stdout.writeln(
    'الملخص: $blocking مانع، $warnings تحذير، '
    '${checks.length - blocking - warnings} سليم.',
  );

  if (blocking > 0) {
    stdout.writeln(
      '\nلا تبنِ Release أو ترفع إلى Play قبل إصلاح الموانع أعلاه.',
    );
  } else if (warnings > 0) {
    stdout.writeln('\nلا موانع. راجع التحذيرات قبل النشر.');
  } else {
    stdout.writeln('\nكل الفحوص سليمة.');
  }

  exit(blocking > 0 ? 1 : 0);
}

_Check _checkVersionConsistency() {
  final pubspec = File('pubspec.yaml').readAsStringSync();
  final pub = RegExp(
    r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+)',
    multiLine: true,
  ).firstMatch(pubspec)?.group(1);
  final client = File(
    'lib/src/core/network/app_status_client.dart',
  ).readAsStringSync();
  final code = RegExp(
    r"gamePlanetPublishedVersion\s*=\s*'([^']+)'",
  ).firstMatch(client)?.group(1);
  final wrangler = File('agora_token_worker/wrangler.toml').readAsStringSync();
  final latest = RegExp(
    r'GAMEPLAN_LATEST_VERSION\s*=\s*"([^"]+)"',
  ).firstMatch(wrangler)?.group(1);

  if (pub == null) {
    return const _Check(
      'تطابق رقم الإصدار',
      _Level.blocker,
      'لا يوجد رقم version في pubspec.yaml.',
    );
  }
  if (code != pub || latest != pub) {
    return _Check(
      'تطابق رقم الإصدار',
      _Level.blocker,
      'pubspec=$pub · الكود=$code · Worker=$latest. '
          'شغّل: dart run tool/check_version_consistency.dart',
    );
  }
  return _Check('تطابق رقم الإصدار', _Level.ok, 'الكل على $pub.');
}

_Check _checkApplicationId() {
  final gradle = File('android/app/build.gradle.kts').readAsStringSync();
  final id = RegExp(
    r'applicationId\s*=\s*"([^"]+)"',
  ).firstMatch(gradle)?.group(1);
  if (id == null) {
    return const _Check(
      'معرّف التطبيق',
      _Level.blocker,
      'لا يوجد applicationId في build.gradle.kts.',
    );
  }
  if (id == 'com.example.gameplanet' || id.startsWith('com.example.')) {
    return _Check(
      'معرّف التطبيق',
      _Level.blocker,
      'المعرّف $id افتراضي ولن يُقبل في Play. '
          'راجع دليل_تغيير_applicationId.txt',
    );
  }
  return _Check('معرّف التطبيق', _Level.ok, id);
}

_Check _checkFirebasePackageMatch() {
  final gradle = File('android/app/build.gradle.kts').readAsStringSync();
  final id = RegExp(
    r'applicationId\s*=\s*"([^"]+)"',
  ).firstMatch(gradle)?.group(1);
  final gs = File('android/app/google-services.json');
  if (!gs.existsSync()) {
    return const _Check(
      'تطابق Firebase',
      _Level.blocker,
      'google-services.json غير موجود.',
    );
  }
  try {
    final json = jsonDecode(gs.readAsStringSync()) as Map<String, dynamic>;
    final clients = (json['client'] as List<dynamic>? ?? const []);
    final packages = clients
        .map(
          (c) => (c as Map<String, dynamic>)['client_info']
              as Map<String, dynamic>?,
        )
        .whereType<Map<String, dynamic>>()
        .map((info) => info['android_client_info'] as Map<String, dynamic>?)
        .whereType<Map<String, dynamic>>()
        .map((a) => a['package_name'] as String?)
        .whereType<String>()
        .toSet();
    if (!packages.contains(id)) {
      return _Check(
        'تطابق Firebase',
        _Level.blocker,
        'applicationId=$id غير موجود في google-services.json '
            '(الموجود: ${packages.join(", ")}). '
            'أضف التطبيق في Firebase Console ونزّل الملف الجديد.',
      );
    }
    return _Check('تطابق Firebase', _Level.ok, '$id مسجّل في Firebase.');
  } catch (error) {
    return _Check(
      'تطابق Firebase',
      _Level.warning,
      'تعذر تحليل google-services.json: $error',
    );
  }
}

_Check _checkSigningSecrets() {
  final props = File('release-signing-secrets/key.properties');
  final jks = File('release-signing-secrets/gameplanet-release.jks');
  if (!props.existsSync() || !jks.existsSync()) {
    return const _Check(
      'أسرار التوقيع',
      _Level.warning,
      'key.properties أو الملف jks غير موجود. '
          'بناء Debug يعمل، لكن Release/AAB لن يُوقّع بشكل صحيح.',
    );
  }
  final gitignore = File('.gitignore').readAsStringSync();
  if (!gitignore.contains('release-signing-secrets')) {
    return const _Check(
      'أسرار التوقيع',
      _Level.blocker,
      'release-signing-secrets/ غير مستثنى في .gitignore — '
          'خطر تسريب مفتاح التوقيع.',
    );
  }
  return const _Check(
    'أسرار التوقيع',
    _Level.ok,
    'الملفات موجودة ومستثناة في .gitignore.',
  );
}

_Check _checkNotificationChannels() {
  final locales = ['values', 'values-ar', 'values-fr', 'values-es'];
  const required = [
    'gameplanet_messages_channel_name',
    'gameplanet_messages_channel_description',
    'gameplanet_maintenance_channel_name',
    'gameplanet_maintenance_channel_description',
  ];
  final missing = <String>[];
  for (final locale in locales) {
    final file = File('android/app/src/main/res/$locale/strings.xml');
    if (!file.existsSync()) {
      missing.add('$locale (ملف مفقود)');
      continue;
    }
    final content = file.readAsStringSync();
    for (final key in required) {
      if (!content.contains('name="$key"')) {
        missing.add('$locale/$key');
      }
    }
  }
  if (missing.isEmpty) {
    return const _Check(
      'نصوص قنوات الإشعارات',
      _Level.ok,
      'مكتملة في 4 لغات.',
    );
  }
  return _Check(
    'نصوص قنوات الإشعارات',
    _Level.warning,
    'ناقصة: ${missing.join(", ")}. '
        'المستخدمون في هذه اللغات سيرون نصاً إنجليزياً أو عاماً.',
  );
}

_Check _checkLocalizationCompleteness() {
  final mainFile = File('lib/src/core/l10n/app_strings.dart');
  if (!mainFile.existsSync()) {
    return const _Check(
      'معجم الترجمة',
      _Level.blocker,
      'app_strings.dart غير موجود.',
    );
  }

  // بنية معجم الترجمة بعد التقسيم:
  //   lib/src/core/l10n/app_strings.dart          → الفئة والوسائل فقط
  //   lib/src/core/l10n/strings/<language>.dart   → 12 خريطة لكل لغة
  // نقرأ ملف اللغة إن وُجد، وإلا نرجع لملف واحد قديم (توافق خلفي).
  String sourceFor(String language) {
    final split = File('lib/src/core/l10n/strings/$language.dart');
    if (split.existsSync()) return split.readAsStringSync();
    return mainFile.readAsStringSync();
  }

  // مجموعات الترجمة تُعرّف بصيغتين: داخل class (static const Map<...>)
  // أو top-level (const name = { ... }). بعد التقسيم كلها عامة بلا شرطة سفلية،
  // لكن نبقى ندعم الصيغة الخاصة للتوافق الخلفي.
  Map<String, Set<String>> collect(String language) {
    final source = sourceFor(language);
    final names = <String>{};
    final patterns = [
      RegExp(
        r'static const Map<String, ?String> (_?' +
            language +
            r'[A-Za-z0-9]*)',
      ),
      RegExp(r'^const (_?' + language + r'[A-Za-z0-9]*) =', multiLine: true),
    ];
    for (final pattern in patterns) {
      for (final match in pattern.allMatches(source)) {
        names.add(match.group(1)!);
      }
    }
    return {for (final name in names) name: _mapKeys(source, name)};
  }

  final en = collect('english');
  final fr = collect('french');
  final es = collect('spanish');

  if (en.isEmpty) {
    return const _Check(
      'معجم الترجمة',
      _Level.blocker,
      'لم يُعثر على أي مجموعة ترجمة — تحقق من بنية app_strings.dart.',
    );
  }

  // نقارن اللاحقة (suffix) بعد إزالة اسم اللغة وشرطة التسمية إن وُجدت،
  // لأن الأسماء تختلف بطبيعتها بين اللغات (englishV1 مقابل frenchV1).
  Set<String> suffixes(Map<String, Set<String>> maps, String language) => maps
      .keys
      .map((name) => name.replaceFirst(RegExp('^_?$language'), ''))
      .toSet();

  final enSuffixes = suffixes(en, 'english');
  final frSuffixes = suffixes(fr, 'french');
  final esSuffixes = suffixes(es, 'spanish');

  final onlyInEn = enSuffixes
      .difference(frSuffixes)
      .union(enSuffixes.difference(esSuffixes));
  final onlyInFr = frSuffixes
      .difference(enSuffixes)
      .union(frSuffixes.difference(esSuffixes));
  final onlyInEs = esSuffixes
      .difference(enSuffixes)
      .union(esSuffixes.difference(frSuffixes));
  if (onlyInEn.isNotEmpty || onlyInFr.isNotEmpty || onlyInEs.isNotEmpty) {
    return _Check(
      'معجم الترجمة',
      _Level.warning,
      'مجموعات غير متماثلة (المقصود اللاحقة مثل V5 أو Admin). '
          'فقط في en: ${onlyInEn.join(", ")} | '
          'فقط في fr: ${onlyInFr.join(", ")} | '
          'فقط في es: ${onlyInEs.join(", ")}',
    );
  }

  // المقارنة الحقيقية: هل كل لغة تغطي نفس مجموعة المفاتيح العربية؟
  final allEn = en.values.expand((keys) => keys).toSet();
  final allFr = fr.values.expand((keys) => keys).toSet();
  final allEs = es.values.expand((keys) => keys).toSet();

  final missingFr = allEn.difference(allFr);
  final missingEs = allEn.difference(allEs);
  final extraFr = allFr.difference(allEn);
  final extraEs = allEs.difference(allEn);

  if (missingFr.isNotEmpty || missingEs.isNotEmpty) {
    String preview(Set<String> keys) => keys
        .take(3)
        .map((k) => '«${k.length > 40 ? '${k.substring(0, 40)}…' : k}»')
        .join(' · ');
    return _Check(
      'معجم الترجمة',
      _Level.warning,
      'مفاتيح ينقصها ترجمة — ستُعرض بالعربية للمستخدم الأجنبي. '
          'fr ناقص ${missingFr.length}${missingFr.isEmpty ? '' : ': ${preview(missingFr)}'}'
          ' | es ناقص ${missingEs.length}${missingEs.isEmpty ? '' : ': ${preview(missingEs)}'}',
    );
  }

  if (extraFr.isNotEmpty || extraEs.isNotEmpty) {
    // مفاتيح زائدة مقبولة: تُدرج عمداً للتوافق الخلفي عندما يختلف المفرد
    // العربي بين الاستدعاء والترجمة (مثل مسافة قبل «!» في الفرنسية).
    const acceptedAliases = <String>{
      'تم تعيين المستخدم كمدير بنجاح !',
      'تم تعيين المستخدم كمدير بنجاح',
    };
    final unexpectedFr = extraFr.difference(acceptedAliases);
    final unexpectedEs = extraEs.difference(acceptedAliases);
    if (unexpectedFr.isEmpty && unexpectedEs.isEmpty) {
      return _Check(
        'معجم الترجمة',
        _Level.ok,
        '${enSuffixes.length} مجموعة لكل لغة · ${allEn.length} مفتاح — '
            'مكتملة (مع ${extraFr.length + extraEs.length} مرادف توافق خلفي).',
      );
    }
    return _Check(
      'معجم الترجمة',
      _Level.warning,
      'مفاتيح زائدة لا مقابل لها بالعربية: '
          'fr +${unexpectedFr.length} | es +${unexpectedEs.length}. '
          'قد تكون بقايا قديمة من تحديث سابق.',
    );
  }

  return _Check(
    'معجم الترجمة',
    _Level.ok,
    '${enSuffixes.length} مجموعة لكل لغة · ${allEn.length} مفتاح — مكتملة في 4 لغات.',
  );
}

/// يستخرج مجموعة مفاتيح خريطة ترجمة داخل ملف app_strings.
/// يتعامل مع القيم متعددة الأسطر والحروف المُهرَّبة، ولا يعدّ `:` داخل النصوص.
/// مهم: لا نحسب علامات `:` لأن القيم نفسها تحتوي `:` (مثل "الوقت: {time}")
/// مما يضخّم العدد ويهمّل المقارنة.
Set<String> _mapKeys(String source, String mapName) {
  final definition = RegExp(
    '(?:static const Map<String, ?String>|^const)\\s+'
    '${RegExp.escape(mapName)}'
    r'\s*=\s*\{',
    multiLine: true,
  ).firstMatch(source);
  if (definition == null) return {};

  final chars = source.substring(source.indexOf('{', definition.start));
  final keys = <String>{};
  var depth = 0;
  var index = 0;

  while (index < chars.length) {
    final char = chars[index];
    if (char == '{') {
      depth++;
      index++;
      continue;
    }
    if (char == '}') {
      depth--;
      index++;
      if (depth == 0) break;
      continue;
    }
    if (char == "'" && depth == 1) {
      // قراءة نص حرفي مع دعم الاقتباس المُهرَّب \'
      final buffer = StringBuffer();
      var cursor = index + 1;
      while (cursor < chars.length) {
        if (chars[cursor] == r'\') {
          if (cursor + 1 < chars.length) {
            buffer.write(chars[cursor + 1]);
          }
          cursor += 2;
          continue;
        }
        if (chars[cursor] == "'") break;
        buffer.write(chars[cursor]);
        cursor++;
      }
      // المفتاح هو النص الحرفي الذي يتبعه `:` مباشرة.
      var lookahead = cursor + 1;
      while (lookahead < chars.length &&
          ' \t\r\n'.contains(chars[lookahead])) {
        lookahead++;
      }
      if (lookahead < chars.length && chars[lookahead] == ':') {
        keys.add(buffer.toString());
      }
      index = cursor + 1;
      continue;
    }
    index++;
  }
  return keys;
}

_Check _checkWorkerSecrets() {
  final wrangler = File('agora_token_worker/wrangler.toml').readAsStringSync();
  final varsSection = RegExp(
    r'\[vars\]([\s\S]*?)(?=\n\[|\Z)',
  ).firstMatch(wrangler)?.group(1);
  if (varsSection == null) {
    return const _Check(
      'إعدادات Worker',
      _Level.ok,
      'لا يوجد قسم vars.',
    );
  }
  final risky = <String>[];
  for (final key in ['AGORA_APP_CERTIFICATE', 'AGORA_APP_ID']) {
    final match = RegExp('$key\\s*=\\s*"([^"]*)"').firstMatch(varsSection);
    if (match != null && (match.group(1) ?? '').isNotEmpty) {
      risky.add(key);
    }
  }
  if (risky.isNotEmpty) {
    return _Check(
      'إعدادات Worker',
      _Level.blocker,
      '${risky.join(", ")} مكتوبة كـ vars وستُنشر علناً. '
          'انقلها إلى: wrangler secret put',
    );
  }
  return const _Check(
    'إعدادات Worker',
    _Level.ok,
    'لا أسرار مكشوفة في vars.',
  );
}

enum _Level { ok, warning, blocker }

class _Check {
  const _Check(this.title, this.level, this.detail);
  final String title;
  final _Level level;
  final String? detail;
}
