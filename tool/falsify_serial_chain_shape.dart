// سكربت تحقّق يُشغَّل من سطر الأوامر: الطبع على stdout هو مُخرَجه المقصود،
// فقاعدة `avoid_print` موجَّهة لشيفرة الإنتاج لا لأداة مخرجاتها هي الطبع.
// ignore_for_file: avoid_print
// إبطال حارس الشكل: **يُثبت أن الحارس يرى العطل ولا يكذب على السليم**.
//
// الحارس الأخضر لا يعني شيئاً حتى نُثبت أمرين:
//   (١) **يرى العطل**: كل شكل مسموم يُزرع فيُلتقط. وإن لم يُلتقط فالحارس أعمى.
//   (٢) **لا يكذب**: كل شكل سليم يبقى أخضر. وإن سقط فالحارس يمنع إعادة
//       الهيكلة السليمة لا العطل — فيُطوّق المستودع ولا يحميه.
//
// **و(٢) ليست تجميلاً:** أخطر ما يصيب حارساً أن يمنع تعديلاً سليماً، فيُعطَّل.
// ولذلك في هذه المجموعة **ضوابط إيجابية** صريحة: الصيغة المُصلَحة نفسها
// (`_saveQueue.run(...)`)، وسلسلة على متغيّر محلي (لا حقل)، وشكل مسموم **داخل
// تعليق** وشكل مسموم **داخل نصّ** — وكلها يجب أن تبقى خضراء.
//
// التشغيل: `dart tool/falsify_serial_chain_shape.dart`
// الخروج بغير صفر عند أي انحراف.
import 'dart:io';

import 'serial_chain_shape_check.dart';

/// حالة اختبار واحدة على الماسح.
class ShapeCase {
  const ShapeCase(this.name, this.source, {required this.mustBeCaught});

  final String name;
  final String source;

  /// `true` = شكل مسموم يجب التقاطه. `false` = ضابط سليم يجب ألّا يُلتقط.
  final bool mustBeCaught;
}

/// مجموعة الحالات — مُصدَّرة ليستعملها اختبار العقد في `test/` بلا تكرار.
List<ShapeCase> shapeFalsificationCases() => const [
  // ── (١) أشكال مسمومة: يجب أن تُلتقط كلها ──────────────────────────────
  ShapeCase(
    'الصيغة الأصلية في `_saveQueue` (سطر واحد)',
    '_saveQueue = _saveQueue.catchError((_) {}).then((_) => operation());',
    mustBeCaught: true,
  ),
  ShapeCase(
    'الصيغة الأصلية في `_recoveryWrite` (مقسّمة على أسطر)',
    '_recoveryWrite = _recoveryWrite\n'
        '    .catchError((_) {})\n'
        '    .then(\n'
        '      (_) => RoomRecoveryMemory().save(roomId: roomId),\n'
        '    );',
    mustBeCaught: true,
  ),
  ShapeCase(
    'أصغر شكل ممكن',
    '_x = _x.then((_) => go());',
    mustBeCaught: true,
  ),
  ShapeCase(
    'اسم بلا كلمة «queue» — إثبات أن الحارس يقيس الشكل لا الاسم',
    '_recoveryWrite = _recoveryWrite.catchError((_) {}).then((_) async { });',
    mustBeCaught: true,
  ),
  ShapeCase(
    'الطرف الأيمن يحوي `;` داخل قوس (اختبار عمق الأقواس)',
    '_a = _a.catchError((_) { log(); }).then((_) => go());',
    mustBeCaught: true,
  ),
  ShapeCase(
    'اسم فيه «queue» — إثبات أن الحارس يرى الاسم القديم أيضاً',
    '_ninetyNineQueue = _ninetyNineQueue.catchError((_) {}).then((_) => go());',
    mustBeCaught: true,
  ),

  // ── (٢) ضوابط سليمة: يجب أن تبقى خضراء ────────────────────────────────
  ShapeCase(
    'ذيل الطابور نفسه: يُسند من متغيّر محلي لا من الحقل',
    '_tail = previous.then((_) async { });',
    mustBeCaught: false,
  ),
  ShapeCase(
    'سلسلة على تعبير بعد `;` — ليست إسناداً من الحقل',
    'final x = 1;\n'
        'x.foo().then((_) { });',
    mustBeCaught: false,
  ),
  ShapeCase(
    '`.then` على نداء داخل نداء (كما في `gameplanet_app`)',
    'unawaited(SharedPreferences.getInstance().then((prefs) { }));',
    mustBeCaught: false,
  ),
  ShapeCase(
    '**الصيغة المُصلَحة نفسها** — الضابط الإيجابي الأهم',
    'unawaited(_saveQueue.run(() => _savePreferences(value)));',
    mustBeCaught: false,
  ),
  ShapeCase(
    'إعلان الطابور المُصلَح',
    'final SerialOperationQueue _recoveryWrite = SerialOperationQueue(\n'
        '  operationTimeout: const Duration(seconds: 10),\n'
        ');',
    mustBeCaught: false,
  ),
  ShapeCase(
    'انتظار الطابور المُصلَح في التنظيف',
    'await _recoveryWrite.pending;',
    mustBeCaught: false,
  ),
  ShapeCase(
    'الشكل المسموم **داخل تعليق** — الشرح ليس دليلاً',
    '// كان _saveQueue = _saveQueue.catchError((_) {}).then((_) => op());',
    mustBeCaught: false,
  ),
  ShapeCase(
    'الشكل المسموم **داخل نصّ** — النصّ لا يُشغّل شيئاً',
    "const doc = '_recoveryWrite = _recoveryWrite.then((_) => go());';",
    mustBeCaught: false,
  ),
  ShapeCase(
    'تعليق كتلة يحوي الشكل المسموم',
    '/* _q = _q.then((_) => go()); */\n'
        'final a = 1;',
    mustBeCaught: false,
  ),
];

void main() {
  final cases = shapeFalsificationCases();
  final failures = <String>[];
  var caught = 0;
  var clean = 0;

  for (final c in cases) {
    final found = findSelfChainingThen(c.source);
    final didCatch = found.isNotEmpty;
    final ok = didCatch == c.mustBeCaught;
    if (ok) {
      c.mustBeCaught ? caught++ : clean++;
    } else {
      failures.add(
        '${c.mustBeCaught ? 'أعمى' : 'كاذب'} — ${c.name}\n'
        '      المصدر: ${c.source.replaceAll('\n', ' ⏎ ')}\n'
        '      ${c.mustBeCaught ? 'لم يُلتقط أي شكل مسموم' : 'التقط: ${found.map((v) => v.field).toList()}'}',
      );
    }
    print(
      '${ok ? '✓' : '✗'} ${c.mustBeCaught ? '[يجب أن يُلتقط]' : '[يجب أن يمرّ ]'} ${c.name}',
    );
  }

  print('');
  print('النتيجة: التُقط $caught شكل مسموم، ومرّ $clean ضابط سليم.');
  if (failures.isEmpty) {
    print('الحارس يرى العطل ولا يكذب على السليم. ✓');
    exit(0);
  }
  stderr.writeln('');
  stderr.writeln('الحارس مشوّه في ${failures.length} حالة:');
  for (final f in failures) {
    stderr.writeln('  ✗ $f');
  }
  exit(1);
}
