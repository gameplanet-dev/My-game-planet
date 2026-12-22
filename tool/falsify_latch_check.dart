// سكربت تحقّق يُشغَّل من سطر الأوامر: الطبع على stdout هو مُخرَجه المقصود،
// فقاعدة `avoid_print` موجَّهة لشيفرة الإنتاج لا لأداة مخرجاتها هي الطبع.
// ignore_for_file: avoid_print
// إبطال تقرير القفل أحادي الاتجاه: **يُثبت أنه يرى العطل ولا يكذب على السليم**.
//
// ## لماذا هذا الملف موجود — عطل مقيس في الأداة نفسها
//
// أول نسخة من `latch_field_check.dart` قالت **«٠ حقل بلا أي إرجاع»**، وهذا
// رقم مطمئن تماماً. وكان كذباً.
//
// السبب: كان يتجاهل التعريف بمقارنة `a.start == match.start`، ونمط الإسناد
// يبدأ عند **اسم الحقل** لا عند كلمة `bool`، فالموضعان لا يتساويان ⇒ **بقي
// التعريف نفسه (`bool _x = false;`) إسناداً قيمته `false`** ⇒ كل حقل مُعرَّف
// بـ`false` صار «له إرجاع» تلقائياً ⇒ **صارت الأداة عمياء عن العطل الذي جاءت
// تبحث عنه بالضبط.**
//
// والدليل كان في المستودع: `AgoraVoiceService._isDisposing` يُضبط `true` في
// `dispose()` **ولا يُرجَع إطلاقاً** — وهو المثال الحرفي في مهارة
// `app-session-stuck-state-triage` — ومع ذلك قال التقرير صفراً.
//
// **فالحالة الأولى أدناه هي عطل الأداة نفسه**، ولا يجوز أن تُحذف: هي التي
// تمنع رجوع العمى.
//
// التشغيل: `dart tool/falsify_latch_check.dart`
// الخروج بغير صفر عند أي انحراف.
import 'dart:io';

import 'latch_field_check.dart';

/// حالة اختبار واحدة على الماسح.
class LatchCase {
  const LatchCase(this.name, this.source, {required this.mustBeFlagged});

  final String name;
  final String source;

  /// `true` = قفل أحادي الاتجاه يجب رصده. `false` = سليم يجب أن يمرّ.
  final bool mustBeFlagged;
}

/// مجموعة الحالات — مُصدَّرة ليستعملها اختبار العقد في `test/` بلا تكرار.
List<LatchCase> latchFalsificationCases() => const [
  // ── (١) عطل الأداة نفسه: يجب أن يُرصد ────────────────────────────────
  LatchCase(
    '**عمى التعريف** — يبدأ `false`، يُضبط `true`، ولا إرجاع (هذا هو العطل الأصلي)',
    'class A {\n'
        '  bool _isDisposing = false;\n'
        '  Future<void> dispose() async { _isDisposing = true; }\n'
        '}',
    mustBeFlagged: true,
  ),
  LatchCase(
    'القفل الحقيقي في المستودع: `_isDisposing` بصيغته الفعلية',
    'class AgoraVoiceService {\n'
        '  bool _isDisposing = false;\n'
        '  Future<void> dispose() async {\n'
        '    _isDisposing = true;\n'
        '    await _engine?.leaveChannel();\n'
        '  }\n'
        '  Future<void> _initializeIfNeeded() async {\n'
        '    if (_isDisposing) return;\n'
        '  }\n'
        '}',
    mustBeFlagged: true,
  ),
  LatchCase(
    'يُضبط `true` في موضعين بلا إرجاع',
    'class A {\n'
        '  bool _ttsUnavailable = false;\n'
        '  void a() { _ttsUnavailable = true; }\n'
        '  void b() { _ttsUnavailable = true; }\n'
        '}',
    mustBeFlagged: true,
  ),
  LatchCase(
    'يبدأ `true` ويُضبط `true` بلا إرجاع',
    'class A {\n'
        '  bool _isLoading = true;\n'
        '  void a() { _isLoading = true; }\n'
        '}',
    mustBeFlagged: true,
  ),
  LatchCase(
    '`setState(() => _x = true);` — الإسناد داخل غلق',
    'class S {\n'
        '  bool _busy = false;\n'
        '  void a() { setState(() => _busy = true); }\n'
        '}',
    mustBeFlagged: true,
  ),

  // ── (٢) ضوابط سليمة: يجب أن تمرّ ──────────────────────────────────────
  LatchCase(
    '**له إرجاع صريح** — لا يُرصد (الضابط الإيجابي الأهم)',
    'class A {\n'
        '  bool _draining = false;\n'
        '  Future<void> run() async {\n'
        '    if (_draining) return;\n'
        '    _draining = true;\n'
        '    try { await _work(); } finally { _draining = false; }\n'
        '  }\n'
        '}',
    mustBeFlagged: false,
  ),
  LatchCase(
    '`setState(() { _loading = false; })` — الإرجاع داخل غلق يُلتقط',
    'class S {\n'
        '  bool _loading = false;\n'
        '  void a() { setState(() { _loading = true; }); }\n'
        '  void b() { setState(() { _loading = false; }); }\n'
        '}',
    mustBeFlagged: false,
  ),
  LatchCase(
    '`setState(() => _loading = false);` — القوس الزائد لا يُفسد العدّ',
    'class S {\n'
        '  bool _loading = false;\n'
        '  void a() { setState(() => _loading = true); }\n'
        '  void b() { setState(() => _loading = false); }\n'
        '}',
    mustBeFlagged: false,
  ),
  LatchCase(
    'يُقرأ فقط ولا يُضبط `true` أبداً — ليس قفلاً',
    'class A {\n'
        '  bool _flag = false;\n'
        '  void a() { if (_flag) return; }\n'
        '}',
    mustBeFlagged: false,
  ),
  LatchCase(
    'إسناد محسوب لا حرفي — يُذكر في التقرير ولا يُحكم عليه',
    'class A {\n'
        '  bool _x = false;\n'
        '  void a(bool v) { _x = v; }\n'
        '}',
    mustBeFlagged: false,
  ),
  LatchCase(
    'القفل داخل **تعليق** — الشرح ليس دليلاً',
    'class A {\n'
        '  bool _y = false;\n'
        '  // كان bool _z = false; ثم _z = true; بلا إرجاع\n'
        '}',
    mustBeFlagged: false,
  ),
  LatchCase(
    'القفل داخل **نصّ** — النصّ لا يُشغّل شيئاً',
    "const doc = 'bool _z = false; _z = true;';",
    mustBeFlagged: false,
  ),
  LatchCase(
    'حقل غير منطقي — خارج نطاق الماسح',
    'class A {\n'
        '  int _count = 0;\n'
        '  void a() { _count = 1; }\n'
        '}',
    mustBeFlagged: false,
  ),
];

void main() {
  final cases = latchFalsificationCases();
  final failures = <String>[];
  var flagged = 0;
  var clean = 0;

  for (final c in cases) {
    final found = findOneWayLatches(c.source);
    final didFlag = found.isNotEmpty;
    final ok = didFlag == c.mustBeFlagged;
    if (ok) {
      c.mustBeFlagged ? flagged++ : clean++;
    } else {
      failures.add(
        '${c.mustBeFlagged ? 'أعمى' : 'كاذب'} — ${c.name}\n'
        '      المصدر: ${c.source.replaceAll('\n', ' ⏎ ')}\n'
        '      ${c.mustBeFlagged ? 'لم يُرصد أي قفل' : 'رصد: ${found.map((f) => f.field).toList()}'}',
      );
    }
    print(
      '${ok ? '✓' : '✗'} ${c.mustBeFlagged ? '[يجب أن يُرصد]' : '[يجب أن يمرّ ]'} ${c.name}',
    );
  }

  print('');
  print('النتيجة: رُصد $flagged قفلاً أحادياً، ومرّ $clean ضابطاً سليماً.');
  if (failures.isEmpty) {
    print('التقرير يرى القفل ولا يكذب على السليم. ✓');
    exit(0);
  }
  stderr.writeln('');
  stderr.writeln('التقرير مشوّه في ${failures.length} حالة:');
  for (final f in failures) {
    stderr.writeln('  ✗ $f');
  }
  exit(1);
}
