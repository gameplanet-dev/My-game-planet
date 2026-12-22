// يتحقّق أن رقم الإصدار موحَّد في المواضع الأربعة:
//   pubspec.yaml · app_status_client.dart · wrangler.toml (LATEST) · app_status.js
// وأن أرضية الإصدار الأدنى (MIN_SUPPORTED) لا تتجاوز المنشور.
// الاستعمال: dart run tool/check_version_consistency.dart  (من جذر المشروع)
// (كان CI يستدعيه ولم يكن الملف موجوداً في الحزمة؛ أُضيف في v9.)
import 'dart:io';

String? _first(String source, RegExp pattern) => pattern.firstMatch(source)?.group(1);

List<int> _parts(String v) => v.split('.').map(int.parse).toList();

int _compare(String a, String b) {
  final x = _parts(a), y = _parts(b);
  for (var i = 0; i < 3; i++) {
    if (x[i] != y[i]) return x[i].compareTo(y[i]);
  }
  return 0;
}

void main() {
  final pubspec = File('pubspec.yaml').readAsStringSync();
  final client = File('lib/src/core/network/app_status_client.dart').readAsStringSync();
  final wrangler = File('agora_token_worker/wrangler.toml').readAsStringSync();
  final status = File('agora_token_worker/src/app_status.js').readAsStringSync();

  final found = <String, String?>{
    'pubspec.yaml version': _first(pubspec, RegExp(r'^version:\s*([0-9]+\.[0-9]+\.[0-9]+)\+[0-9]+', multiLine: true)),
    'app_status_client.dart gamePlanetPublishedVersion':
        _first(client, RegExp(r"gamePlanetPublishedVersion\s*=\s*'([0-9]+\.[0-9]+\.[0-9]+)'")),
    'wrangler.toml GAMEPLAN_LATEST_VERSION':
        _first(wrangler, RegExp(r'^GAMEPLAN_LATEST_VERSION\s*=\s*"([0-9]+\.[0-9]+\.[0-9]+)"', multiLine: true)),
    'app_status.js DEFAULT_VERSION':
        _first(status, RegExp(r"DEFAULT_VERSION\s*=\s*'([0-9]+\.[0-9]+\.[0-9]+)'")),
  };
  final floor = _first(wrangler, RegExp(r'^GAMEPLAN_MIN_SUPPORTED_VERSION\s*=\s*"([0-9]+\.[0-9]+\.[0-9]+)"', multiLine: true));

  var failed = false;
  found.forEach((name, value) {
    stdout.writeln('${value ?? "MISSING"}  $name');
    if (value == null) failed = true;
  });
  stdout.writeln('${floor ?? "MISSING"}  wrangler.toml GAMEPLAN_MIN_SUPPORTED_VERSION (floor)');
  if (failed || floor == null) {
    stderr.writeln('FAIL: موضع إصدار مفقود.');
    exit(1);
  }
  final versions = found.values.toSet();
  if (versions.length != 1) {
    stderr.writeln('FAIL: الإصدار غير موحَّد: $versions');
    exit(1);
  }
  if (_compare(floor, versions.first!) > 0) {
    stderr.writeln('FAIL: الأرضية $floor أعلى من المنشور ${versions.first} (يُقفل الجميع).');
    exit(1);
  }
  stdout.writeln('OK: الإصدار ${versions.first} موحَّد في المواضع الأربعة، والأرضية $floor ≤ المنشور.');
}
