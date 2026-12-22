// سكربت تحقّق يُشغَّل من سطر الأوامر: الطبع على stdout هو مُخرَجه المقصود،
// فقاعدة `avoid_print` موجَّهة لشيفرة الإنتاج لا لأداة مخرجاتها هي الطبع.
// ignore_for_file: avoid_print
// حارس **الشكل** لا الاسم: يمنع «السلسلة المتسلسلة المسمومة» في `lib/` كلها.
//
// ## العطل الذي يحرسه — بثلاث كلمات
//
// ```dart
// _tail = _tail.catchError((_) {}).then((_) => operation());
// ```
//
// حقل **يُسند من نفسه** ويُسلسل بـ`.then(`. والسلسلة لا تبدأ خطوةً حتى تنتهي
// التي قبلها، فإن لم تنتهِ سابقتها أبداً (نداء أصلي متعطّل لا يعود) توقّف كل
// ما بعده **إلى نهاية جلسة التطبيق**. التفصيل في
// `lib/src/core/async/serial_operation_queue.dart`.
//
// ## ولماذا حارسُ شكلٍ لا بحثٌ عن اسم؟ — لأن البحث عن الاسم **أخطأ فعلاً**
//
// بحثتُ أولاً عن `_queue` و`Queue =` فوجدتُ موضعاً واحداً (`_saveQueue`) وظننت
// المسح انتهى. ثم بحثتُ عن **العلاقة** (حقل يُسند من نفسه ثم `.then(`) فوجدتُ
// **ثلاثة** مواضع أخرى: `_recoveryWrite` (وهو أخطرها) و`_ninetyNineQueue`
// و`_saveQueue`. **فلا كلمة «queue» في `_recoveryWrite` ولا في `_ninetyNineQueue`
// ... بل في `_ninetyNineQueue` نعم، وفي `_recoveryWrite` لا.**
//
// والدرس: الحارس الذي يقيس **اسماً** يمرّ عن كل موضع اختار له المبرمج اسماً
// آخر. وهذا الحارس يقيس **العلاقة** — وهي التي تُنتج العطل — فيصطاد الموضع
// الرابع الذي لم يُكتب بعد.
//
// ## وحدوده المعلنة (لا تُخفى)
//
// 1. **يقيس الشكل لا السلوك.** من أراد سلسلة متسلسلة سليمة فليستعمل
//    `SerialOperationQueue` (حيث المهلة داخل الكائن لا في انتباه المراجع).
// 2. **`lib/` فقط، عمداً.** في `test/voice_channel_queue_contract_test.dart`
//    يوجد `_LegacyQueue` **يبني الشكل المسموم عن قصد** ليكون العطل مقيساً لا
//    موصوفاً. فمسحُ `test/` كان سيحرّم الدليل نفسه.
// 3. **النافذة محدودة بـ٨٠٠ حرف** من موضع `.then(` إلى بداية الجملة، ويتوقف
//    المسح عند `;` خارج الأقواس أو عند قوس يُغلق التعبير. فإن كُتبت السلسلة
//    على شكل تُقطعه هذه الحدود فالفحص يفوته (سلبية كاذبة محتملة) — وهي أهون من
//    إيجابية كاذبة تُغلق الطريق على إعادة الهيكلة السليمة.
//
// التشغيل: `dart run tool/serial_chain_shape_check.dart`
// الخروج بغير صفر عند وجود مخالفة.
import 'dart:io';

/// نافذة البحث الخلفي (بالأحرف) قبل `.then(`.
const int _backwardWindow = 800;

/// استبدال التعليقات والنصوص بفراغات **مع حفظ المواضع** (وإلا اختلّت أرقام
/// الأسطر). والسبب: **الشرح يعدّ دليلاً** عند الماسح الساذج — ووثيقة الطابور
/// نفسها تحوي نصّ الشكل المسموم في تعليق، وكذلك تعليق `settings_controller`.
/// فالفحص الذي لا ينزع التعليقات يُبلّغ عن نفسه.
String stripCommentsAndStrings(String source) {
  final out = StringBuffer();
  var i = 0;
  final n = source.length;

  void blank(int start, int end) {
    for (var k = start; k < end; k++) {
      out.write(source[k] == '\n' ? '\n' : ' ');
    }
  }

  while (i < n) {
    final ch = source[i];

    // تعليق سطر
    if (ch == '/' && i + 1 < n && source[i + 1] == '/') {
      final end = source.indexOf('\n', i);
      final stop = end == -1 ? n : end;
      blank(i, stop);
      i = stop;
      continue;
    }

    // تعليق كتلة
    if (ch == '/' && i + 1 < n && source[i + 1] == '*') {
      final end = source.indexOf('*/', i + 2);
      final stop = end == -1 ? n : end + 2;
      blank(i, stop);
      i = stop;
      continue;
    }

    // نصّ خام r'…' أو r"…"
    var isRaw = false;
    var quoteStart = i;
    if ((ch == 'r' || ch == 'R') && i + 1 < n) {
      final next = source[i + 1];
      if (next == "'" || next == '"') {
        isRaw = true;
        quoteStart = i + 1;
      }
    }

    final q = source[quoteStart];
    if (q == "'" || q == '"') {
      final triple = quoteStart + 2 < n &&
          source[quoteStart + 1] == q &&
          source[quoteStart + 2] == q;
      final delim = triple ? q * 3 : q;
      var j = quoteStart + delim.length;
      while (j < n) {
        if (!isRaw && source[j] == r'\') {
          j += 2;
          continue;
        }
        if (source.startsWith(delim, j)) {
          j += delim.length;
          break;
        }
        j++;
      }
      if (j > n) j = n;
      blank(i, j);
      i = j;
      continue;
    }

    out.write(ch);
    i++;
  }
  return out.toString();
}

/// موضع `.then(` التي بدايتها حقل يُسند من نفسه.
class ChainViolation {
  ChainViolation(this.offset, this.field, this.statement);

  final int offset;
  final String field;
  final String statement;

  int lineIn(String source) {
    var line = 1;
    for (var i = 0; i < offset && i < source.length; i++) {
      if (source[i] == '\n') line++;
    }
    return line;
  }
}

/// هل الحرف حرفاً يمكن أن يسبق `=` في عملية مركّبة (`==`, `!=`, `<=`, `+=`…)؟
bool _isOperatorCharBeforeEquals(String c) =>
    const {'=', '!', '<', '>', '+', '-', '*', '/', '%', '&', '|', '^', '?'}
        .contains(c);

/// يبدأ الجملة الحاوية لـ`.then(` عند [thenIndex] بالرجوع للخلف.
///
/// ويتوقف عند: `;` **خارج الأقواس**، أو قوس يُغلق التعبير، أو `{`/`}` **خارج
/// الأقواس** (حدّ جسم دالة/كتلة) — وإلا امتدّت النافذة إلى الجملة السابقة فصار
/// نصّ المخالفة غير مقروء (وهو مقيس: ظهر `} } void _enqueueSave…` في أول نسخة).
/// والأقواس تُحمي `{}` التي **داخل** الطرف الأيمن مثل `catchError((_) {})`.
int _statementStart(String src, int thenIndex) {
  var depth = 0;
  var i = thenIndex - 1;
  final limit = thenIndex - _backwardWindow;
  for (; i >= 0 && i > limit; i--) {
    final ch = src[i];
    if (ch == ')') {
      depth++;
    } else if (ch == '(') {
      if (depth == 0) break;
      depth--;
    } else if (depth == 0 && (ch == ';' || ch == '{' || ch == '}')) {
      break;
    }
  }
  return i + 1;
}

/// يجد كل `.then(` حيث **الحقل المُسنَد يُذكر في الطرف الأيمن نفسه**.
///
/// هذا هو توقيع العطل: `_x = … _x … .then(`. ولا يهمّ اسم الحقل إطلاقاً.
List<ChainViolation> findSelfChainingThen(String source) {
  final clean = stripCommentsAndStrings(source);
  final violations = <ChainViolation>[];

  for (final match in RegExp(r'\.then\(').allMatches(clean)) {
    final thenIndex = match.start;
    final start = _statementStart(clean, thenIndex);
    final statement = clean.substring(start, thenIndex);

    // أول `=` حقيقي (لا `==` ولا `=>` ولا `+=`) في الجملة.
    int? eq;
    for (var i = 0; i < statement.length; i++) {
      if (statement[i] != '=') continue;
      if (i + 1 < statement.length && statement[i + 1] == '=') continue;
      if (i > 0 && _isOperatorCharBeforeEquals(statement[i - 1])) continue;
      eq = i;
      break;
    }
    if (eq == null) continue;

    // الاسم قبل `=`
    var end = eq - 1;
    while (end >= 0 && statement[end].trim().isEmpty) {
      end--;
    }
    var begin = end;
    while (begin >= 0 &&
        RegExp(r'[A-Za-z0-9_$]').hasMatch(statement[begin])) {
      begin--;
    }
    begin++;
    if (end < begin) continue;
    final field = statement.substring(begin, end + 1);
    if (field.isEmpty || RegExp(r'^[0-9]').hasMatch(field)) continue;

    // وهل يُذكر الاسم في الطرف الأيمن قبل `.then(`؟
    final rhs = statement.substring(eq + 1);
    final mentioned = RegExp(
      '(?<![A-Za-z0-9_\$])${RegExp.escape(field)}(?![A-Za-z0-9_\$])',
    ).hasMatch(rhs);
    if (!mentioned) continue;

    violations.add(
      ChainViolation(
        start + eq,
        field,
        clean.substring(start, thenIndex + 6).replaceAll(RegExp(r'\s+'), ' '),
      ),
    );
  }
  return violations;
}

void main(List<String> args) {
  final root = Directory(args.isEmpty ? 'lib' : args.first);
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

  final violations = <String>[];
  for (final file in files) {
    final source = file.readAsStringSync();
    for (final v in findSelfChainingThen(source)) {
      violations.add(
        '${file.path}:${v.lineIn(source)}  ← الحقل `${v.field}`\n'
        '      ${v.statement}',
      );
    }
  }

  print('مُسحت ${files.length} ملفاً في ${root.path}/');
  if (violations.isEmpty) {
    print('لا سلسلة متسلسلة مسمومة. ✓');
    exit(0);
  }
  stderr.writeln('سلسلة متسلسلة مسمومة — حقل يُسند من نفسه ثم `.then(`:');
  for (final v in violations) {
    stderr.writeln('  $v');
  }
  stderr.writeln(
    'العلاج: استعمل `SerialOperationQueue` من '
    'lib/src/core/async/serial_operation_queue.dart',
  );
  exit(1);
}
