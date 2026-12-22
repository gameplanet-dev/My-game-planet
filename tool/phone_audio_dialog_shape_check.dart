// سكربت تحقّق يُشغَّل من سطر الأوامر: الطبع على stdout هو مُخرَجه المقصود،
// فقاعدة `avoid_print` موجَّهة لشيفرة الإنتاج لا لأداة مخرجاتها هي الطبع.
// ignore_for_file: avoid_print
// حارس حوار مشاركة صوت الهاتف — **يقيس الشكل، ويُبطَل قبل أن يُصدَّق**.
//
// العطل الذي وُلد هذا الحارس من أجله لم يكن انهياراً. كان **صمتاً**، ثلاث مرات:
//
//   ١) `Text(': %')` كان يُعرض ويُنطق «نقطتان بالمئة» — والقيمة **لا تُعرض أبداً**.
//      ولا شيء يشتكي: لا استثناء ولا اختبار.
//   ٢) والمفتاح `'مستوى صوت الهاتف'` كان **مترجماً في اللغات الثلاث ولا يُستعمل
//      في أي موضع**. أي أن النيّة كانت مكتوبة والتنفيذ غائب — والمفتاح المترجم
//      هو الدليل الوحيد على أن أحداً قصد أن يعرض القيمة.
//   ٣) و`togglePhoneAudioSharing` كانت `void` تُبتلع أخطاءها، فيقول الحوار
//      «تم تفعيل مشاركة الصوت» حتى حين يُرفض إذن تسجيل الشاشة. فيظنّ المستخدم
//      أن العطل في أذنه لا في التطبيق — وهو أسوأ ما يُقال لقارئ شاشة.
//
// **ولماذا حارس نصّي لا اختبار واجهة؟** لأن الحوار يُبنى داخل شجرة الغرفة بحالة
// صوت حقيقية، واختبار واجهة له يحتاج محرّك وسائط. والحارس النصّي يكفي هنا لأن
// العطل كله **شكل مصدر**: نصّ ثابت، وغياب سطر، وترتيب سطرين، ومفتاح مفقود من
// معجم. وكلها تُقاس بالنصّ بدقّة — ويُثبت الإبطال أدناه أنها تُلتقط فعلاً.
//
// **والدرس المنقول من حارس الطابور:** أول كتابة لهذا الحارس ستسقط على التعليق
// الذي **يشرح** العطل (`// كان هنا Text(': %')`) — أي أن الفحص يعدّ الشرح دليلاً.
// ولذلك `stripComments` ليس ترفاً، والحالة `الشكل المسموم داخل تعليق` ضابط
// صريح على ذلك.
//
// ── قيد مُعترَف به، مقيس ولم يُصلَح بعد ─────────────────────────────────
// `AgoraVoiceService.updatePhoneAudioVolume` جسمها **فارغ**:
//     `Future<void> updatePhoneAudioVolume(int volume) async { if (_engine == null) return; try { /* Not supported directly on this screen capture config in this plugin version */ } catch (e) {} }`
// أي أن المنزلق يُعرض ويُنطق ويُحرَّك — **ولا يغيّر شيئاً**. وهذا نفس صنف العطل
// (وعدٌ بلا تنفيذ) لكن علاجه **قرار منتج** لا تصحيح خطأ: إمّا إخفاء المنزلق،
// أو ربطه بمستوى وسائط الجهاز (يحتاج إضافة)، أو تركه. ولذلك لا يفرض هذا الحارس
// رأياً فيه — بل يُوثّقه. (انظر «الملاحظات المفتوحة» في تقرير التحقّق.)
//
// التشغيل: `dart tool/phone_audio_dialog_shape_check.dart`
// الخروج بغير صفر عند أي انحراف.
import 'dart:io';

/// مخالفة واحدة في حوار مشاركة الصوت.
class PhoneAudioViolation {
  const PhoneAudioViolation(this.code, this.message);

  /// مُعرّف ثابت يُستعمل في الاختبار والطباعة.
  final String code;

  /// وصف عربي يشرح **لماذا** هذا عطل لا مجرد «سطر ناقص».
  final String message;

  @override
  String toString() => '[$code] $message';
}

/// حالة إبطال: مصدر حوار + معجم، وهل يجب أن تُلتقط المخالفة.
class PhoneAudioCase {
  const PhoneAudioCase(
    this.name,
    this.source, {
    required this.mustBeCaught,
    this.catalogOverride,
  });

  final String name;
  final String source;

  /// `true` = عطل يجب التقاطه. `false` = ضابط سليم يجب ألّا يُلتقط.
  final bool mustBeCaught;

  /// معجم بديل — للحالات التي يُختبر فيها مفتاح مفقود من لغة واحدة.
  final Map<String, Map<String, String>>? catalogOverride;
}

// ── أدوات قراءة المصدر ────────────────────────────────────────────────────

/// ينزع التعليقات ويُبقي النصوص — **والنصوص تبقى عن قصد** لأن المفاتيح
/// المُترجمة تعيش داخلها، ولأن `Text(': %')` نفسه نصّ يجب أن يُرى.
///
/// ويُبقي أسطر التعليق المحذوفة كأسطر فارغة حتى تبقى أرقام الأسطر مفهومة
/// عند قراءة المخالفة.
String stripComments(String source) {
  final out = StringBuffer();
  var i = 0;
  var quote = '';
  while (i < source.length) {
    final c = source[i];
    if (quote.isNotEmpty) {
      out.write(c);
      if (c == r'\' && i + 1 < source.length) {
        out.write(source[i + 1]);
        i += 2;
        continue;
      }
      if (c == quote) quote = '';
      i++;
      continue;
    }
    if (c == "'" || c == '"') {
      quote = c;
      out.write(c);
      i++;
      continue;
    }
    if (c == '/' && i + 1 < source.length && source[i + 1] == '/') {
      while (i < source.length && source[i] != '\n') {
        i++;
      }
      continue;
    }
    if (c == '/' && i + 1 < source.length && source[i + 1] == '*') {
      i += 2;
      while (i + 1 < source.length &&
          !(source[i] == '*' && source[i + 1] == '/')) {
        if (source[i] == '\n') out.write('\n');
        i++;
      }
      i += 2;
      continue;
    }
    out.write(c);
    i++;
  }
  return out.toString();
}

String _unescape(String raw) {
  final out = StringBuffer();
  var i = 0;
  while (i < raw.length) {
    if (raw[i] == r'\' && i + 1 < raw.length) {
      out.write(raw[i + 1]);
      i += 2;
      continue;
    }
    out.write(raw[i]);
    i++;
  }
  return out.toString();
}

final _keyCall = RegExp(r"""strings\s*\.\s*text\(\s*'((?:[^'\\]|\\.)*)'""");

/// مفاتيح الترجمة المُستعملة في المصدر — بالترتيب وبلا تكرار.
List<String> usedTranslationKeys(String code) => _keyCall
    .allMatches(code)
    .map((m) => _unescape(m.group(1)!))
    .toList();

/// كل كتل وسائط نداء باسم `call` (مثلاً كل `Text(`) — بمطابقة الأقواس،
/// وتُتخطّى محتويات النصوص حتى لا يختلّ العدّ عند قوس داخل نصّ.
List<String> callArgumentBlocks(String code, String call) {
  final blocks = <String>[];
  final needle = '$call(';
  var searchFrom = 0;
  while (true) {
    final start = code.indexOf(needle, searchFrom);
    if (start < 0) break;
    var depth = 0;
    var quote = '';
    var closed = false;
    for (var i = start + call.length; i < code.length; i++) {
      final c = code[i];
      if (quote.isNotEmpty) {
        if (c == r'\') {
          i++;
          continue;
        }
        if (c == quote) quote = '';
        continue;
      }
      if (c == "'" || c == '"') {
        quote = c;
        continue;
      }
      if (c == '(') {
        depth++;
        continue;
      }
      if (c == ')') {
        depth--;
        if (depth == 0) {
          blocks.add(code.substring(start + call.length + 1, i));
          searchFrom = i + 1;
          closed = true;
          break;
        }
      }
    }
    if (!closed) break;
  }
  return blocks;
}

/// كتلة وسائط أول نداء باسم `call`، أو `null` إن لم يوجد.
String? firstCallArguments(String code, String call) {
  final blocks = callArgumentBlocks(code, call);
  return blocks.isEmpty ? null : blocks.first;
}

/// جسم الدالة المسمّاة — بمطابقة قوسَي الوسائط ثم مطابقة الأقواس المعقوفة.
///
/// **ولماذا نحتاجها؟** أول كتابة لفحص «لا `catch` فارغ» قرأت **الملف كله**،
/// فسقطت على **عشرة** `catch (_) {}` قديمة لا علاقة لها بمشاركة الصوت — أي
/// أن الحارس كان **كاذباً** ويمنع التعديل السليم. والفحص الصحيح يخصّ **دالة
/// بعينها**: `togglePhoneAudioSharing` وحدها.
String? functionBody(String code, String name) {
  final start = code.indexOf('$name(');
  if (start < 0) return null;

  var quote = '';
  var depth = 0;
  var i = start + name.length;
  for (; i < code.length; i++) {
    final c = code[i];
    if (quote.isNotEmpty) {
      if (c == r'\') {
        i++;
        continue;
      }
      if (c == quote) quote = '';
      continue;
    }
    if (c == "'" || c == '"') {
      quote = c;
      continue;
    }
    if (c == '(') {
      depth++;
      continue;
    }
    if (c == ')') {
      depth--;
      if (depth == 0) {
        i++;
        break;
      }
    }
  }

  final open = code.indexOf('{', i);
  if (open < 0) return null;

  var brace = 0;
  quote = '';
  for (var j = open; j < code.length; j++) {
    final c = code[j];
    if (quote.isNotEmpty) {
      if (c == r'\') {
        j++;
        continue;
      }
      if (c == quote) quote = '';
      continue;
    }
    if (c == "'" || c == '"') {
      quote = c;
      continue;
    }
    if (c == '{') {
      brace++;
      continue;
    }
    if (c == '}') {
      brace--;
      if (brace == 0) return code.substring(open, j + 1);
    }
  }
  return null;
}

// ── الفحص نفسه ───────────────────────────────────────────────────────────

/// يفحص مصدر الحوار ويُعيد المخالفات (فارغة = سليم).
///
/// والمعجم يُمرَّر ولا يُقرأ من القرص: حتى يبقى الفحص **قابلاً للإبطال** —
/// نستطيع أن نُمرّر معجماً ناقصاً ونتأكّد أن الحارس يراه.
List<PhoneAudioViolation> auditPhoneAudioDialog(
  String dialogSource, {
  required Map<String, Map<String, String>> catalog,
}) {
  final code = stripComments(dialogSource);
  final violations = <PhoneAudioViolation>[];

  void add(String id, String message) =>
      violations.add(PhoneAudioViolation(id, message));

  // ── (١) القيمة تُعرض بمفتاح يحمل `{value}` ─────────────────────────────
  for (final args in callArgumentBlocks(code, 'Text')) {
    if (args.trim() == "': %'") {
      add(
        'volume_not_displayed',
        "`Text(': %')` ما زال موجوداً: يُعرض ويُنطق «نقطتان بالمئة»، "
        'والقيمة لا تُعرض أبداً.',
      );
    }
  }
  final keys = usedTranslationKeys(code);
  if (!keys.any((k) => k.contains('{value}'))) {
    add(
      'volume_not_displayed',
      'لا نصّ بمفتاح يحمل `{value}`: مستوى الصوت لا يُعرض ولا يُنطق، '
      'والمستخدم لا يعرف على أي قيمة هو.',
    );
  }

  // ── (٢) الشريط يُنطق ──────────────────────────────────────────────────
  final slider = firstCallArguments(code, 'Slider');
  if (slider == null) {
    add('slider_not_announced', 'لا شريط `Slider` في الحوار.');
  } else {
    if (!slider.contains('semanticFormatterCallback')) {
      add(
        'slider_not_announced',
        'الشريط بلا `semanticFormatterCallback`: قارئ الشاشة ينطق رقماً '
        'مجرّداً («٤٠») بلا وحدة ولا معنى.',
      );
    }
    if (!RegExp(r'\blabel\s*:').hasMatch(slider)) {
      add(
        'slider_not_announced',
        'الشريط بلا `label`: لا فقاعة قيمة، والمستخدم المبصر لا يرى المستوى.',
      );
    }
  }

  // ── (٣) كل مفتاح مُستعمل مترجم في كل لغة ───────────────────────────────
  // **وهذا هو الحارس الذي كان سيمنع كارثة الترميز**: مفتاح مشوّه بحرف واحد
  // يخرج من المعجم، فيُعرض النصّ العربي الخام لكل مستخدم أجنبي — بلا أي خطأ.
  for (final key in keys.toSet()) {
    for (final lang in catalog.keys) {
      final value = catalog[lang]?[key];
      if (value == null || value.trim().isEmpty) {
        add(
          'key_missing_translation',
          'المفتاح «$key» يُستعمل في الحوار ولا ترجمة له في «$lang» — '
          'فيسقط إلى العربية عند مستخدم هذه اللغة.',
        );
      }
    }
  }

  // ── (٤) حالة المشاركة مُتتبَّعة ────────────────────────────────────────
  if (!RegExp(r'bool\s+_isSharing\s*=').hasMatch(code)) {
    add(
      'sharing_state_not_tracked',
      'لا حقل `bool _isSharing`: الزرّ لا يعرف إن كانت المشاركة قائمة، '
      'فلا يستطيع أن يقول «إيقاف» بدل «بدء».',
    );
  } else if (!code.contains('_isSharing = true;') ||
      !code.contains('_isSharing = false;')) {
    add(
      'sharing_state_not_tracked',
      '`_isSharing` لا يُسند في الفرعين: نصّ الزرّ يكذب على المستخدم.',
    );
  }

  // ── (٥) نتيجة **كل** نداء تُفحص **قبل** إعلان النجاح ────────────────────
  //
  // **ولماذا كل نداء لا النداء الأول؟** لأن فحص الإيقاف أهمّ من فحص البدء:
  // من أوقف المشاركة ينتظر أن يعود صوت هاتفه خاصاً، ولو أُعلن «تم إيقاف
  // مشاركة الصوت» ولم يقع، بقي صوته في الغرفة وهو يظنّ أنه حجبه — وهذا كشف
  // لا مجرد عطل. وأول كتابة فحصت **أول** نداء وحده، فكان نداء الإيقاف يُفلت
  // من الحارس تماماً.
  final sites = RegExp(
    r'(\w+)\s*=\s*await\s+[\w.]*togglePhoneAudioSharing\s*\(([^)]*)',
  ).allMatches(code).toList();
  if (sites.isEmpty) {
    add(
      'outcome_not_checked',
      'نتيجة `togglePhoneAudioSharing` لا تُلتقط في متغيّر — فتُفترض لا تُفحص.',
    );
  }
  for (final site in sites) {
    final variable = site.group(1)!;
    final guard = 'if (!$variable)';
    final guardIndex = code.indexOf(guard, site.end);
    if (guardIndex < 0) {
      add(
        'outcome_not_checked',
        'لا فحص `$guard`: الحوار يُعلن النجاح ولو رُفض إذن تسجيل الشاشة أو '
        'فشل الإيقاف — وهو أبلغ أشكال الكذب على قارئ الشاشة.',
      );
      continue;
    }
    final failureBlock = _bracedBlockAfter(code, guardIndex);
    if (failureBlock == null || !failureBlock.contains('return;')) {
      add(
        'no_retry_path',
        'فرع الفشل لـ`$variable` لا يُرجع: يُكمل إلى رسالة النجاح وإغلاق '
        'الحوار، فيخسر المستخدم فرصة إعادة المحاولة — والحوار يجب أن يبقى '
        'مفتوحاً.',
      );
    }
    // رسالة نجاح **البدء** وحدها تُقارن بموضع فحص البدء؛ ورسالة الإيقاف
    // تُقاس بالقاعدة نفسها أعلاه (فرع الفشل يُرجع).
    if (site.group(2)!.trimLeft().startsWith('true')) {
      final successIndex = code.indexOf("'تم تفعيل مشاركة الصوت'");
      if (successIndex >= 0 && successIndex < guardIndex) {
        add('success_before_check', 'رسالة النجاح تُعرض **قبل** فحص النتيجة.');
      }
    }
  }

  // ── (٦) تغيير المستوى لا يُرسل بلا مشاركة قائمة ────────────────────────
  final volumeCall = code.indexOf('updatePhoneAudioVolume');
  if (volumeCall >= 0) {
    final gate = code.lastIndexOf('if (_isSharing)', volumeCall);
    if (gate < 0 || volumeCall - gate > 200) {
      add(
        'volume_update_ungated',
        '`updatePhoneAudioVolume` يُنادى بلا حارس `if (_isSharing)`: نداء على '
        'محرّك وسائط غير قائم.',
      );
    }
  }

  // **ونداء الإيقاف يُشترط أن تُلتقط نتيجته أصلاً — لا أن تُفحص فقط.**
  //
  // وهذا فرق دقيق أفلت من أول كتابة: الحارس كان يسأل «كيف تُفحص النتيجة
  // الملتقطة؟» ولا يسأل قطّ «هل التُقطت؟». فنداء إيقاف حرّ بلا متغيّر يمرّ من
  // كل الفحوص — وهو أخطر موضع: صوت الهاتف يبقى في الغرفة ويُعلن أنه أُوقف.
  final stopCaptured = RegExp(
    r'\w+\s*=\s*await\s+[\w.]*togglePhoneAudioSharing\s*\(\s*false',
  ).hasMatch(code);
  if (!stopCaptured) {
    add(
      'stop_outcome_ignored',
      'نداء إيقاف المشاركة (`togglePhoneAudioSharing(false)`) لا تُلتقط نتيجته '
      'في متغيّر: فشل الإيقاف يُبتلع، ويُعلن «تم إيقاف مشاركة الصوت» وصوت '
      'الهاتف لا يزال في الغرفة — وهذا كشف لا مجرد عطل.',
    );
  }

  return violations;
}

// ── الإبطال ──────────────────────────────────────────────────────────────

/// كتلة `{ … }` الأولى بعد `index` — بمطابقة الأقواس، أو `null`.
///
/// **ولا حاجة لمعالجة النصوص هنا:** الفحص يجري على مصدر **منزوع التعليقات**
/// أصلاً، والأقواس المعقوفة لا تظهر داخل نصوص هذا الحوار.
String? _bracedBlockAfter(String code, int index) {
  final open = code.indexOf('{', index);
  if (open < 0) return null;
  var depth = 0;
  for (var i = open; i < code.length; i++) {
    if (code[i] == '{') {
      depth++;
    } else if (code[i] == '}') {
      depth--;
      if (depth == 0) return code.substring(open, i + 1);
    }
  }
  return null;
}

/// الحوار السليم **الأصغر** الذي يمرّ: يحمل العقود الستّة كلها في صورتها
/// الصحيحة. وكل حالة مسمومة أدناه تُبنى منه بتعديل واحد — فيكون الفرق بين
/// «يُلتقط» و«يمرّ» **سطراً واحداً** لا ملفّين مختلفين.
const _baseline = r'''
class _D extends ConsumerState<PhoneAudioShareDialog> {
  double _volume = 100.0;
  bool _isSharing = false;

  Widget build(BuildContext context) {
    return Slider(
      value: _volume,
      min: 0,
      max: 100,
      label: '${_volume.round()}%',
      semanticFormatterCallback: (val) => '${val.round()}%',
      onChanged: (val) {
        if (_isSharing) {
          voiceController.updatePhoneAudioVolume(val.toInt());
        }
      },
    );
  }

  Future<void> _confirm() async {
    Text(strings.text('مستوى صوت الهاتف: {value}%', {'value': _volume.round()}));
    final started = await voiceController.togglePhoneAudioSharing(true, volume: _volume.toInt());
    if (!started) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.text('تعذّر بدء مشاركة الصوت.'))),
      );
      return;
    }
    setState(() {
      _isSharing = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(strings.text('تم تفعيل مشاركة الصوت'))),
    );
  }

  Future<void> _stop() async {
    final stopped = await voiceController.togglePhoneAudioSharing(false);
    if (!stopped) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.text('تعذّر إيقاف مشاركة الصوت.'))),
      );
      return;
    }
    setState(() {
      _isSharing = false;
    });
  }
}
''';

const _volumeLine =
    "strings.text('مستوى صوت الهاتف: {value}%', {'value': _volume.round()})";
const _semanticsLine = "      semanticFormatterCallback: (val) => '\${val.round()}%',\n";
const _labelLine = "      label: '\${_volume.round()}%',\n";
const _successBlock = '    ScaffoldMessenger.of(context).showSnackBar(\n'
    "      SnackBar(content: Text(strings.text('تم تفعيل مشاركة الصوت'))),\n"
    '    );\n';
const _guardBlock = '    if (!started) {\n'
    '      ScaffoldMessenger.of(context).showSnackBar(\n'
    "        SnackBar(content: Text(strings.text('تعذّر بدء مشاركة الصوت.'))),\n"
    '      );\n'
    '      return;\n'
    '    }\n';
const _stopBlock = '    final stopped = await voiceController.togglePhoneAudioSharing(false);\n'
    '    if (!stopped) {\n'
    '      ScaffoldMessenger.of(context).showSnackBar(\n'
    "        SnackBar(content: Text(strings.text('تعذّر إيقاف مشاركة الصوت.'))),\n"
    '      );\n'
    '      return;\n'
    '    }\n';

/// الحالات — مُصدَّرة ليستعملها اختبار العقد في `test/` بلا تكرار.
///
/// والمعجم يُمرَّر لأن حالة «الترجمة الناقصة» تحتاج معجماً **مُشوَّهاً عن قصد**.
List<PhoneAudioCase> phoneAudioFalsificationCases({
  required Map<String, Map<String, String>> catalog,
}) {
  final partial = <String, Map<String, String>>{
    for (final e in catalog.entries) e.key: Map<String, String>.from(e.value),
  };
  partial['fr']!.remove('مستوى صوت الهاتف: {value}%');

  return [
    // ── (١) أعطال يجب التقاطها ───────────────────────────────────────────
    PhoneAudioCase(
      'القيمة لا تُعرض: `Text(\': %\')` بدل المفتاح',
      _baseline.replaceFirst(_volumeLine, "': %'"),
      mustBeCaught: true,
    ),
    PhoneAudioCase(
      'المفتاح بلا `{value}`: يُعرض العنوان بلا قيمة',
      _baseline.replaceFirst(
        _volumeLine,
        "strings.text('مستوى صوت الهاتف')",
      ),
      mustBeCaught: true,
    ),
    PhoneAudioCase(
      'الشريط بلا `semanticFormatterCallback`',
      _baseline.replaceFirst(_semanticsLine, ''),
      mustBeCaught: true,
    ),
    PhoneAudioCase(
      'الشريط بلا `label`',
      _baseline.replaceFirst(_labelLine, ''),
      mustBeCaught: true,
    ),
    PhoneAudioCase(
      'النتيجة لا تُفحص: لا `if (!started)`',
      _baseline.replaceFirst(_guardBlock, ''),
      mustBeCaught: true,
    ),
    PhoneAudioCase(
      'النجاح يُعلن قبل فحص النتيجة',
      _baseline
          .replaceFirst(_successBlock, '')
          .replaceFirst(_guardBlock, '$_successBlock$_guardBlock'),
      mustBeCaught: true,
    ),
    PhoneAudioCase(
      'فرع الفشل لا يُرجع: يُكمل إلى النجاح ويُغلق الحوار',
      _baseline.replaceFirst('      return;\n    }\n', '    }\n'),
      mustBeCaught: true,
    ),
    PhoneAudioCase(
      'حالة المشاركة لا تُتتبَّع',
      _baseline.replaceFirst('bool _isSharing = false;', ''),
      mustBeCaught: true,
    ),
    PhoneAudioCase(
      'تغيير المستوى بلا حارس `if (_isSharing)`',
      _baseline.replaceFirst(
        '        if (_isSharing) {\n'
            '          voiceController.updatePhoneAudioVolume(val.toInt());\n'
            '        }\n',
        '        voiceController.updatePhoneAudioVolume(val.toInt());\n',
      ),
      mustBeCaught: true,
    ),
    PhoneAudioCase(
      'مفتاح بلا ترجمة فرنسية — يسقط إلى العربية بلا خطأ',
      _baseline,
      mustBeCaught: true,
      catalogOverride: partial,
    ),
    PhoneAudioCase(
      'نتيجة **الإيقاف** لا تُفحص — يبقى صوت الهاتف في الغرفة',
      _baseline.replaceFirst(
        _stopBlock,
        '    await voiceController.togglePhoneAudioSharing(false);\n',
      ),
      mustBeCaught: true,
    ),
    PhoneAudioCase(
      'فرع فشل **الإيقاف** لا يُرجع — يُعلن الإيقاف ولم يقع',
      _baseline.replaceFirst(
        _stopBlock,
        _stopBlock.replaceFirst('      return;\n', ''),
      ),
      mustBeCaught: true,
    ),

    // ── (٢) ضوابط سليمة يجب أن تبقى خضراء ────────────────────────────────
    PhoneAudioCase(
      '**الحوار السليم نفسه** — الضابط الإيجابي الأهم',
      _baseline,
      mustBeCaught: false,
    ),
    PhoneAudioCase(
      'الشكل المسموم **داخل تعليق سطري** — الشرح ليس دليلاً',
      "// كان هنا Text(': %') والقيمة لا تُعرض\n$_baseline",
      mustBeCaught: false,
    ),
    PhoneAudioCase(
      'الشكل المسموم **داخل تعليق كتلة**',
      "/* Text(': %') — الشكل القديم */\n$_baseline",
      mustBeCaught: false,
    ),
    PhoneAudioCase(
      'نصّ شارة لا علاقة له بالعطل',
      "const badge = '100%';\n$_baseline",
      mustBeCaught: false,
    ),
  ];
}

void main() {
  // معجم مصغّر يحمل **كل مفاتيح الضابط** في اللغات الثلاث — حتى تكون حالة
  // «مفتاح بلا ترجمة» هي **الفرق الوحيد** بين المعجم السليم والمُشوَّه.
  Map<String, String> lang(String volume, String fail, String ok, String failStop) => {
    'مستوى صوت الهاتف: {value}%': volume,
    'تعذّر بدء مشاركة الصوت.': fail,
    'تم تفعيل مشاركة الصوت': ok,
    'تعذّر إيقاف مشاركة الصوت.': failStop,
  };
  final catalog = <String, Map<String, String>>{
    'en': lang(
      'Phone Audio Volume: {value}%',
      'Could not start audio sharing.',
      'Audio sharing enabled',
      'Could not stop audio sharing.',
    ),
    'fr': lang(
      'Volume audio du téléphone : {value}%',
      'Impossible de démarrer le partage audio.',
      'Partage audio activé',
      'Impossible d\'arrêter le partage audio.',
    ),
    'es': lang(
      'Volumen de audio del teléfono: {value}%',
      'No se pudo iniciar el uso compartido de audio.',
      'Compartir audio activado',
      'No se pudo detener el uso compartido de audio.',
    ),
  };

  final cases = phoneAudioFalsificationCases(catalog: catalog);
  final failures = <String>[];
  var caught = 0;
  var clean = 0;

  for (final c in cases) {
    final found = auditPhoneAudioDialog(
      c.source,
      catalog: c.catalogOverride ?? catalog,
    );
    final ok = found.isNotEmpty == c.mustBeCaught;
    if (ok) {
      c.mustBeCaught ? caught++ : clean++;
    } else {
      failures.add(
        '${c.mustBeCaught ? 'أعمى' : 'كاذب'} — ${c.name}\n'
        '      ${c.mustBeCaught ? 'لم يُلتقط أي عطل' : 'التقط: ${found.map((v) => v.code).toList()}'}',
      );
    }
    print(
      '${ok ? '✓' : '✗'} ${c.mustBeCaught ? '[يجب أن يُلتقط]' : '[يجب أن يمرّ ]'} ${c.name}',
    );
  }

  print('');
  print('النتيجة: التُقط $caught عطلاً، ومرّ $clean ضابطاً سليماً.');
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
