// سكربت تحقّق يُشغَّل من سطر الأوامر: الطبع على stdout هو مُخرَجه المقصود،
// فقاعدة `avoid_print` موجَّهة لشيفرة الإنتاج لا لأداة مخرجاتها هي الطبع.
// ignore_for_file: avoid_print
// تقرير **حقول القفل أحادي الاتجاه** (one-way latch) — السبب الثاني لعطل
// «لا يعمل إلا بإعادة تشغيل التطبيق».
//
// ## العطل الذي يبحث عنه
//
// ```dart
// bool _isDisposing = false;
// Future<void> dispose() async { _isDisposing = true; await resetEngine(); }  // ← لا يُرجَع أبداً
// Future<void> _initializeIfNeeded(...) async {
//   if (_isDisposing) return;   // ← يخرج صامتاً، فيبقى المحرّك null للأبد
// }
// ```
//
// فيصير كل `join` لاحق يفشل بـ`StateError`، و`catch (_)` العام يحوّله إلى
// «فشل الاتصال» ⇒ **لا يُفتح الميكروفون لبقية الجلسة**، ولا شفاء إلا بإعادة
// التشغيل (إن كان الكائن يعيش بطول الجلسة).
//
// ## لماذا **تقرير** لا حارس؟
//
// لأن الحقل أحادي الاتجاه **قد يكون سليماً تماماً** — كائن يُستهلك مرّة ويُعاد
// إنشاؤه (`_isDisposed` في خدمة تُنشأ من جديد). فالحكم يحتاج معرفة **عمر**
// الكائن، وهي معلومة لا تُقرأ من نصّ الحقل. فالتقرير يعرض المرشّحين ويُسمّي
// صنفهم وملفّهم، والحكم على من يقرأ.
//
// **وكل مرشّح يجب أن يُقرأ سؤالاً واحداً:** «هل هذا الكائن يُعاد إنشاؤه قبل
// الاستعمال التالي؟» إن كان الجواب لا — فهو عطل.
//
// التشغيل: `dart run tool/latch_field_check.dart`
//           `dart run tool/latch_field_check.dart --baseline=مسار` (اختياري)
//
// الخروج بغير صفر عند **إشارة جديدة** وحدها — لا عند إشارة معروفة.
//
// **ولماذا تغيّر هذا — عطل تصنيف مقيس:** كان يخرج بغير صفر عند **أي** إشارة،
// فأُدرج في `tool/dart_checks_baseline.txt` كـ«معروف كسره (رمز الخروج 1)».
// **وذلك وسمٌ خاطئ:** الأداة لم تكن مكسورة، بل كانت تقول «وجدت ستّ إشارات».
// والنتيجة أن الستّ صارت غير مقروءة — ومنها `GameAnnouncer._ttsUnavailable`
// وهو **عطل حقيقي**: أي استثناء عابر في تهيئة النطق يُسكِت كل إعلانات التطبيق
// لبقية الجلسة بلا مسار شفاء (تفصيله في خط الأساس). **فالحارس كان يصيح،
// والوسم يقول «معروف ومقبول».**
//
// **ودرس يُقيَّد:** «معروف الكسر» ليست تصنيفاً محايداً — إنها أمرٌ ضمنيّ بأن
// لا أحد يقرأ هذا المخرَج بعد اليوم. فلا تُمنح لعطل مُفترَض، بل لعطل **مقيس**
// مع سبب مكتوب، ولا تُمنح لسلوك مقصود أصلاً.
import 'dart:io';

import 'serial_chain_shape_check.dart' show stripCommentsAndStrings;

/// حقل منطقي يُضبط `true` ولا يُرجَع إلى `false` في ملفّه.
class LatchCandidate {
  LatchCandidate({
    required this.file,
    required this.className,
    required this.field,
    required this.initialValue,
    required this.trueCount,
    required this.otherAssignments,
  });

  final String file;
  final String className;
  final String field;
  final String initialValue;
  final int trueCount;
  final List<String> otherAssignments;

  bool get isPureOneWay => otherAssignments.isEmpty;
}

/// اسم الصنف أو الامتداد الحاوي لموضع [offset] — للتقرير فقط.
String _enclosingClass(String source, int offset) {
  final head = source.substring(0, offset);
  final matches = RegExp(
    r'^(?:abstract\s+)?(?:class|mixin|extension)\s+([A-Za-z0-9_]+)',
    multiLine: true,
  ).allMatches(head);
  return matches.isEmpty ? '(غير معروف)' : matches.last.group(1)!;
}

/// يجد كل حقل منطقي يُضبط `true` بلا أي إرجاع إلى `false`.
List<LatchCandidate> findOneWayLatches(String source) {
  final clean = stripCommentsAndStrings(source);
  final candidates = <LatchCandidate>[];

  // التعريف: `bool _x = false;` أو `bool _x = true;`
  final declaration = RegExp(
    r'\bbool\s+(_[A-Za-z0-9_]*)\s*=\s*(true|false)\s*;',
  );

  for (final match in declaration.allMatches(clean)) {
    final field = match.group(1)!;
    final initial = match.group(2)!;

    // كل الإسنادات اللاحقة للحقل.
    final assignment = RegExp(
      '(?<![A-Za-z0-9_\$])${RegExp.escape(field)}\\s*=\\s*([^;]+);',
    );

    var trueCount = 0;
    final others = <String>[];
    for (final a in assignment.allMatches(clean)) {
      // **تجاهل التعريف نفسه — وهذا كان عطلاً مقيساً.**
      //
      // أول كتابة قارنت `a.start == match.start` فقط، فلم تُطابق: نمط الإسناد
      // يبدأ عند **اسم الحقل** (داخل التعريف) لا عند كلمة `bool`. فبقي التعريف
      // نفسه إسناداً مُحتسَباً قيمته `false` ⇒ **كل حقل مُعرَّف بـ`false`
      // يُعدّ «له إرجاع» تلقائياً** ⇒ صار الفحص أعمى عن العطل الذي جاء يبحث عنه
      // بالضبط (حقل يبدأ `false`، يُضبط `true`، ولا يُرجَع). والدليل: التقرير
      // قال «٠ بلا أي إرجاع» **و`_isDisposing` موجود في الكود**.
      // **فالشرط يقيس التداخل مع مدى التعريف كله، لا تساوي موضع البداية.**
      if (a.start >= match.start && a.start < match.end) continue;

      final value = a.group(1)!.trim();
      // `setState(() => _x = false);` يُلتقط `false)` — نُنزع الأقواس الزائدة
      // وإلا صُنّف «إسناداً محتسباً» فسقط من العدّ.
      final normalized = value.replaceAll(RegExp(r'[)\s]+$'), '');
      if (normalized == 'true') {
        trueCount++;
      } else if (normalized == 'false') {
        others.add('false');
      } else {
        // إسناد محسوب (`_x = a || b;`) — لا نحكم عليه، لكن نذكره.
        others.add(value.length > 40 ? '${value.substring(0, 40)}…' : value);
      }
    }

    if (trueCount == 0) continue;
    if (others.any((v) => v == 'false')) continue;

    candidates.add(
      LatchCandidate(
        file: '',
        className: _enclosingClass(clean, match.start),
        field: field,
        initialValue: initial,
        trueCount: trueCount,
        otherAssignments: others.toSet().toList(),
      ),
    );
  }
  return candidates;
}

/// مسار خط أساس الإشارات المقبولة — يُقرأ ويُقارَن به.
const String _defaultBaselinePath = 'tool/latch_signals_baseline.txt';

/// معرّف الإشارة النصّي: `المسار :: الصنف.الحقل`.
///
/// **ونهايات المسار تُوحَّد إلى `/`:** الأداة تطبع مسار ويندوز بـ`\`، وخط الأساس
/// يُكتب بـ`/` ليُقرأ على أي نظام — ولو قُورن الحرفان حرفياً لصارت كل إشارة
/// «جديدة» على ويندوز و«زالت» على غيره.
String _signalKey(LatchCandidate candidate, String path) =>
    '${path.replaceAll('\\', '/')} :: ${candidate.className}.${candidate.field}';

/// صفّ في خط الأساس: حالة المراجعة، والسبب أو السؤال.
class _BaselineEntry {
  _BaselineEntry(this.status, this.note);

  /// `reviewed` (رُوجعت فليست عطلاً) أو `pending` (تنتظر مراجعة).
  final String status;
  final String note;
}

Map<String, _BaselineEntry> _readBaseline(String path) {
  final file = File(path);
  if (!file.existsSync()) return const {};
  final entries = <String, _BaselineEntry>{};
  for (final raw in file.readAsLinesSync()) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('#')) continue;
    final parts = line.split('::').map((p) => p.trim()).toList();
    if (parts.length < 3) continue;
    entries['${parts[0]} :: ${parts[1]}'] = _BaselineEntry(
      parts[2],
      parts.length > 3 ? parts.sublist(3).join(' :: ') : '',
    );
  }
  return entries;
}

void main(List<String> args) {
  final flags = args.where((a) => a.startsWith('--')).toList();
  final positional = args.where((a) => !a.startsWith('--')).toList();
  final baselineFlag = flags.firstWhere(
    (f) => f.startsWith('--baseline='),
    orElse: () => '',
  );
  final baselinePath = baselineFlag.isEmpty
      ? _defaultBaselinePath
      : baselineFlag.substring('--baseline='.length);

  // **وخط أساس مفقود لا يمرّ صامتاً — وهذا عطل مقيس في هذه الأداة نفسها.**
  //
  // حين لا يُوجد الملف تُقرأ خريطته فارغة، **فتصير كل إشارة «جديدة»**. والنتيجة
  // أن مساراً مكتوباً خطأً (أو مساراً بصيغة لا يفهمها Dart على ويندوز مثل
  // `/tmp/...`) يُنتج «١١ إشارة جديدة» بلا أي إشارة إلى أن السبب هو الملف
  // المفقود — فيُقرأ التقرير كعطل في الكود لا كخطأ في المسار.
  //
  // **وقد وقع هذا فعلاً:** مسبار كُتب للتحقّق من هذه الأداة استعمل `/tmp/...`،
  // فطُبع «١١ جديدة» وأُخذت النتيجة على أنها صحيحة — وهي كانت **فاسدة**.
  // فالمسبار الذي لا يُتحقّق من مقدماته يقيس نفسه.
  final baselineFile = File(baselinePath);
  if (!baselineFile.existsSync()) {
    if (baselineFlag.isNotEmpty) {
      stderr.writeln(
        '✘ خط الأساس غير موجود: $baselinePath\n'
        '  (مُمرَّر صراحةً بـ--baseline ⇒ لا نتجاهله صامتاً: كل إشارة ستصير «جديدة»)',
      );
      exit(2);
    }
    stderr.writeln(
      '⚠️  لا يوجد خط أساس في $baselinePath — ستُعدّ كل إشارة جديدة.',
    );
  }

  final root = Directory(positional.isEmpty ? 'lib' : positional.first);
  if (!root.existsSync()) {
    stderr.writeln('لا يوجد المجلد: ${root.path}');
    exit(2);
  }

  final files = root
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));

  final baseline = _readBaseline(baselinePath);
  final seen = <String>{};
  var total = 0;
  var pure = 0;
  var fresh = 0;
  var pending = 0;

  for (final file in files) {
    final source = file.readAsStringSync();
    final found = findOneWayLatches(source);
    if (found.isEmpty) continue;

    print('');
    print('── ${file.path}');
    for (final c in found) {
      total++;
      if (c.isPureOneWay) pure++;
      final key = _signalKey(c, file.path);
      seen.add(key);
      final entry = baseline[key];
      if (entry == null) {
        fresh++;
      } else if (entry.status != 'reviewed') {
        pending++;
      }
      final mark = entry == null
          ? '✘ جديد   '
          : (entry.status == 'reviewed' ? '✓ مُراجَع ' : '⚠️ مُعلَّق ');
      print('  $mark${c.className}.${c.field}  (يبدأ ${c.initialValue})');
      print(
        '     يُضبط true في ${c.trueCount} موضعاً · '
        '${c.isPureOneWay ? 'ولا إرجاع إطلاقاً' : 'إسنادات أخرى: ${c.otherAssignments.join(' | ')}'}',
      );
      if (entry != null && entry.note.isNotEmpty) {
        print('     ${entry.note}');
      }
    }
  }

  final gone = baseline.keys.where((k) => !seen.contains(k)).toList()..sort();

  print('');
  print('── الخلاصة ──');
  print('مُسحت ${files.length} ملفاً · $total إشارة قفل أحادي الاتجاه'
      ' (منها $pure بلا أي إرجاع).');
  print('مُراجَعة وليست عطلاً : ${total - fresh - pending}');
  print('مُعلَّقة تنتظر قراراً  : $pending');
  print('جديدة لم تُراجَع     : $fresh');
  print('');
  print('⚠️  هذه **إشارات لا أحكام**. كل مرشّح يُقرأ بسؤال واحد:');
  print('    «هل هذا الكائن يُعاد إنشاؤه قبل الاستعمال التالي؟»');
  print('    إن كان يعيش بطول الجلسة (مزوّد بلا autoDispose، أو خدمة) ⇒ فهو عطل.');
  print('');
  print('**والمُشغّل يفشل عند إشارة جديدة وحدها** — لا عند إشارة معروفة، لأن');
  print('مُشغّلاً أحمر يوم إنشائه يُتجاهَل فيصير زينة. فالإشارة التي تُراجَع');
  print('وتُقبل تُكتب في $baselinePath، وتلك التي تُصلَح تُزال منه.');

  if (gone.isNotEmpty) {
    print('');
    print('⚠️  ${gone.length} سطراً في خط الأساس لم تُقابله إشارة — أزلها:');
    for (final key in gone) {
      print('   - $key');
    }
  }

  if (fresh > 0) {
    print('');
    print('✘ فشل: $fresh إشارة جديدة لم تُراجَع. راجعها، ثم:');
    print('   • إن كانت عطلاً ⇒ أصلحها في الكود.');
    print('   • وإن كانت سليمة ⇒ أضف سطرها إلى $baselinePath بحالة reviewed وسبب.');
    exit(1);
  }

  exit(0);
}
