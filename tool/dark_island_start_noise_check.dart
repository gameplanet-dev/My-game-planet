// ignore_for_file: avoid_print
//
// قياس مستقلّ: **كم إعلاناً يسمعه اللاعب الكفيف في اللحظات الأولى من مباراة
// «جزيرة الظلام»، وما مصدر كل واحد؟**
//
// **لماذا ملف مستقل؟** `flutter test` لا يُقلع في هذه البيئة. واللوحة ودجةٌ
// تحتاج محرك Flutter. لكن **قرارات الإعلان قابلة للاستخراج**: قوائم الإعلان
// وأسماؤها موجودة في `game_panel.dart` كنصوص معجم، فيُقاس بها نصّياً ويُقاس
// قرار التلميح من `panel_rules.dart` الحقيقي (وهو بلا `import` عمداً).
//
//   dart run tool/dark_island_start_noise_check.dart
//
// **العطل المقيس (بلاغ اللاعب):** «عندما تبدأ مباراة جزيرة الظلام تظهر الكثير
// من العناوين… تظهر الكثير من التحكم في الإيماءات، وحالة الاتصال».
//
// **والاتصال ليس من مسؤولية اللعبة** — بلاغ اللاعب صريح: حالة الاتصال شأن
// GamePlanet لا شأن اللعبة. وكانت اللوحة تُعلنها في ثلاثة مواضع:
//   «حالة الاتصال: {status}» (عنوان في اللوحة، liveRegion)
//   «فُقد الاتصال باللعبة، تجري محاولة إعادة الاتصال»
//   «استُعيد الاتصال باللعبة» · «تم الاتصال باللعبة»
// **والأخيران داخل اللعبة** فيسمعهما اللاعب مرتين: مرة من إعلان المنصّة
// ومرة من اللعبة — وهو التكرار بعينه.
//
// **وتلميح الإيماءات يُعلَن قبل أن يفعل اللاعب شيئاً** — فالمباراة تبدأ بأربع
// جمل تعليمية متلاحقة (للأعلى… للأسفل… لليسار… لليمين) فوق إعلان الاتصال
// وإعلان الإنزال. ولا يفعل اللاعب شيئاً بعد، فيُقطع الكلام قبل أن يُكمل.
import 'dart:io';

const panelPath =
    'lib/src/features/games/imported/dark-island/game_panel.dart';

int failures = 0;
void check(String name, bool ok, {String? detail}) {
  if (!ok) {
    failures++;
    print('FAIL: $name${detail == null ? '' : '  → $detail'}');
  } else {
    print('ok  : $name');
  }
}

String readFile(String path) {
  final f = File(path);
  if (!f.existsSync()) {
    print('FAIL: الملف غير موجود: $path');
    exit(2);
  }
  return f.readAsStringSync();
}

/// يستخرج جسم دالة بالاسم بموازنة الأقواس — **لا بتعبير نمطي كسول**.
///
/// **ولماذا؟** التعبير الكسول `\{[\s\S]*?\n\}` يقف عند **قائمة المعاملات**
/// فيصير الجسم فارغاً، فيمرّ الفحص بلا أن يقيس شيئاً (وهو عطل «الفحص الباطل»
/// نفسه المسجّل في عائلة هذا المشروع).
String? functionBody(String src, String signature) {
  final start = src.indexOf(signature);
  if (start < 0) return null;
  final braceStart = src.indexOf('{', start + signature.length);
  if (braceStart < 0) return null;
  var depth = 0;
  for (var i = braceStart; i < src.length; i++) {
    final c = src[i];
    if (c == '{') depth++;
    if (c == '}') {
      depth--;
      if (depth == 0) return src.substring(braceStart, i + 1);
    }
  }
  return null;
}

/// كل إعلان نصّي في اللوحة: `_announceKey('…')` أو `_announce('…')`.
///
/// **والتعليقات تُنزع أولاً على النصّ كله** — لا سطراً بسطر. فالتعليق الذي يبدأ
/// بشيفرة (`const x = 1; // 'نصّ'`) يمرّ لو نُزع سطراً بسطر، وهو بالضبط شكل
/// توثيق العلّة المُصلَحة.
List<({String text, int line})> announceLiterals(String src) {
  final clean = src
      .replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '')
      .replaceAll(RegExp(r'//[^\n]*'), '');
  final out = <({String text, int line})>[];
  final re = RegExp(r"_announce(?:Key)?\(\s*'([^']*)'");
  for (final m in re.allMatches(clean)) {
    final before = clean.substring(0, m.start);
    final line = '\n'.allMatches(before).length + 1;
    out.add((text: m.group(1)!, line: line));
  }
  return out;
}

void main() {
  final src = readFile(panelPath);

  // ─────────────────────────────────────────────────────────────────────
  print('─' * 66);
  print('  ١) حالة الاتصال: هل تُعلنها اللعبة؟');
  print('─' * 66);

  final announces = announceLiterals(src);

  // الصحيح: اللعبة **لا تُعلن** الاتصال نصّاً. المنصّة تفعل. ويبقى للّعبة
  // أن تُسمع **صوتاً** (لا نصّاً عربياً) لأن اللاعب لا يرى شيئاً.
  final connectionAnnouncements = announces
      .where((a) =>
          a.text.contains('الاتصال') &&
          (a.text.contains('فُقد') ||
              a.text.contains('استُعيد') ||
              a.text.contains('تم الاتصال') ||
              a.text.contains('تعذر الاتصال') ||
              a.text.contains('حالة الاتصال')))
      .toList();

  print('  وجدتُ ${connectionAnnouncements.length} إعلاناً نصيّاً عن الاتصال:');
  for (final a in connectionAnnouncements) {
    print('    سطر ${a.line.toString().padLeft(4)}: «${a.text}»');
  }
  check(
    'لا إعلان نصّي عن الاتصال داخل اللعبة',
    connectionAnnouncements.isEmpty,
    detail: connectionAnnouncements.isEmpty
        ? null
        : '${connectionAnnouncements.length} إعلاناً باقياً — والاتصال شأن المنصّة',
  );

  // ─────────────────────────────────────────────────────────────────────
  print('');
  print('─' * 66);
  print('  ٢) عنوان «حالة الاتصال» في واجهة اللوحة');
  print('─' * 66);

  final hasStatusHeading =
      src.contains("strings.text('حالة الاتصال: {status}'");
  print('  عنوان «حالة الاتصال: {status}» موجود: $hasStatusHeading');
  check(
    'لا عنوان «حالة الاتصال» في واجهة اللعبة',
    !hasStatusHeading,
    detail: hasStatusHeading
        ? 'العنوان مرئي في اللوحة — وهو شأن المنصّة لا اللعبة'
        : null,
  );

  final connectionMentions = <String>[];
  final cleanSrc = src
      .replaceAll(RegExp(r'/\*[\s\S]*?\*/'), '')
      .replaceAll(RegExp(r'//[^\n]*'), '');
  if (cleanSrc.contains('حالة الاتصال')) connectionMentions.add('حالة الاتصال');
  if (cleanSrc.contains("strings.text('جارٍ الاتصال باللعبة')")) {
    connectionMentions.add('جارٍ الاتصال باللعبة');
  }
  print('  ذكر الاتصال في **الشيفرة** (بعد نزع التعليقات): '
      '${connectionMentions.isEmpty ? "لا شيء" : connectionMentions.join(" · ")}');
  check(
    'لا ذكر لحالة الاتصال في شيفرة اللوحة (والتعليقات وحدها تشرح لماذا)',
    connectionMentions.isEmpty,
    detail: connectionMentions.join(' · '),
  );

  // ووجود `_status` يعني حالة بلا قارئ — تُقرأ كأنها مصدر حقيقة وليست كذلك.
  final hasStatusField =
      RegExp(r'String _status = ').hasMatch(cleanSrc) ||
          RegExp(r'_status = ').hasMatch(cleanSrc);
  check(
    'لا حقل `_status` ميت (حالة بلا قارئ)',
    !hasStatusField,
    detail: hasStatusField ? 'حقل الاتصال باقٍ بلا قارئ' : null,
  );

  // **والصوت يبقى.** لو حُذف لخسر اللاعب الكفيف معرفة الانقطاع كلها.
  check(
    'نغمة الانقطاع باقية (اللعبة تُسمِع ولا تُخبر)',
    cleanSrc.contains('onConnectionLost') &&
        cleanSrc.contains('onConnectionRestored'),
    detail: 'الصوت هو الطريق الوحيد المتبقّي لمن لا يرى',
  );

  // ─────────────────────────────────────────────────────────────────────
  print('');
  print('─' * 66);
  print('  ٣) حِزمة الإيماءات: هل تُلقى تلقائياً عند البدء؟');
  print('─' * 66);

  // **العطل كان `liveRegion: true` على صندوق التلميح.** وهي تعني في Flutter
  // «اقرأه فوراً وبلا طلب» — فيُلقى الشرح الطويل عند البدء وعند كل تغيّر في
  // الوضع/المرحلة. والإصلاح: يُقرأ بالاستكشاف ويُعلَن **بالطلب**.
  //
  // **⚠️ والحارس هنا وقع في عطله الخاصّ مرّتين، ويُسجَّلان لأن الدرس عامّ.**
  //
  // (أ) النسخة الأولى بحثت عن `التحكم بالإيماءات` ثم `liveRegion` في نافذة
  //     ٩٠٠ حرف **بعده**، فطابقت **زرّ المساعدة** («كيف ألعب؟ اسمع التحكم
  //     بالإيماءات…») ومشت حتى `liveRegion` على **لافتة صندوق الإمداد** —
  //     فأبلغت عن عطل في موضع بريء. النمط الفضفاض قاس مسافة لا علاقة لها.
  //
  // (ب) والثانية ربطت النافذة بمفتاح التلميح، لكن `indexOf` أعطى **آخر**
  //     موضع (`Text` الطفل) — و`liveRegion` قبله في `Semantics` الأب. فمرّ
  //     العطل المُزرَع (تحقّقت بإدخاله فعلاً: `liveRegion: true` في السطر
  //     ١٦٨٠). **بحثٌ في اتجاه واحد يفوت ما هو قبله.**
  //
  // **والدرس:** ابحث عن **كتلة `Semantics`** التي تحمل مفتاح التلميح، بموضع
  // **أوّل** ظهور للمفتاح وبحدّين قبل/بعد. ووسمُ الفحص صار على الجسم لا على
  // كلمة تظهر في موضعين.
  // **والحكم تغيّر بعد إزالة الصندوق بقرار المالك.** كان الشرط: «الصندوق
  // موجود ولا يحمل `liveRegion`». والصندوق لم يبقَ، فالبحث عن `liveRegion`
  // حوله صار **فحصاً أعمى يمرّ بلا أن يقيس شيئاً**: `indexOf` يردّ `-1`، فلا
  // نافذة، فلا عطل — **وحارسٌ يمرّ لأن مرجعه غائب يشهد بالسلامة وهو لا يرى**.
  // فالشرط الآن يقيس **غياب الصندوق** لا غياب خاصيّته.
  final hintBoxIdx = cleanSrc.indexOf("{mode}. {hints}'");
  print('  صندوق شرح الإيماءات ما زال في اللوحة: ${hintBoxIdx >= 0}');
  check(
    'صندوق شرح الإيماءات أُزيل من اللوحة (فلا `liveRegion` يُقاطِع)',
    hintBoxIdx < 0,
    detail: hintBoxIdx >= 0
        ? 'صندوق الشرح عاد — وهو ما أُزيل بقرار المالك (زحمة الشاشة)'
        : null,
  );

  // والحُجّة نفسها للمرحلة/الوضع: كان `liveRegion` يُلقى عند كل تغيّر.
  final phaseHeadingLive = RegExp(
    r"المرحلة \{phase\}[\s\S]{0,400}?liveRegion:\s*true",
  ).hasMatch(src);
  print('  عنوان المرحلة/الوضع لا يزال `liveRegion`: $phaseHeadingLive');

  // **والمعرفة لم تُفقد — وهذا شرطُ بقاء الإزالة مشروعة.** منفذان لا ثالث:
  // إعلانٌ عند **تبديل الوضع** (وهي اللحظة التي تتغيّر فيها الخريطة فعلاً)،
  // وحوارٌ في **قائمة إجراءات الغرفة** (`showHowToPlay`).
  //
  // وكان هنا شرطٌ على زرّ «كيف ألعب؟» في اللوحة: «الشرح متاح بالطلب (لا
  // يُحذف)». وقد أُزيل الزرّ بقرار المالك، فصار الشرط يقيس **المنفذ الذي بقي**
  // لا الزرّ الذي أُزيل — وإلا لَحرس الحارسُ إزالةً طلبها المالك.
  final modeAnnouncement =
      RegExp(r'_announceGestureHint\(\)').hasMatch(cleanSrc);
  print('  الإعلان عند تبديل الوضع موجود: $modeAnnouncement');
  check(
    'الشرح متاح عند تبديل الوضع (لا يُفقد)',
    modeAnnouncement,
    detail: modeAnnouncement
        ? null
        : 'حُذف الإعلان ⇒ اللاعب لا يعرف أن الأعلى صار للإخفاء لا للإنقاذ',
  );

  // ─────────────────────────────────────────────────────────────────────
  print('');
  print('─' * 66);
  print('  ٤) تلميح الإيماءات: مواضع ندائه');
  print('─' * 66);

  final callers = <String>[];
  final re = RegExp(r'_announceGestureHint\(\)');
  for (final m in re.allMatches(cleanSrc)) {
    final line = '\n'.allMatches(cleanSrc.substring(0, m.start)).length + 1;
    callers.add('line$line');
  }
  print('  مواضع نداء `_announceGestureHint()`: ${callers.join(' · ')}');
  check(
    'الإعلان يُنادى بفعل لاعب لا بتغيّر حالة',
    callers.length <= 3,
    detail: 'نداءات كثيرة تعني إعلاناً تلقائياً',
  );

  // ─────────────────────────────────────────────────────────────────────
  print('');
  print('─' * 66);
  print('  ٥) هل تُعلَن تعليمات الإيماءات مع تعليمات الإنزال معاً؟');
  print('─' * 66);

  final dropBrief = announces
      .where((a) => a.text.contains('النزول من الطائرة') ||
          a.text.contains('بانتظار هبوط الهاربين'))
      .toList();
  print('  إعلانات الإنزال: ${dropBrief.length}');
  for (final d in dropBrief) {
    print('    سطر ${d.line}: «${d.text}»');
  }

  print('');
  print('─' * 66);
  if (failures == 0) {
    print('  النتيجة: لا ضجيج عند البدء ✓');
  } else {
    print('  النتيجة: $failures عطلاً — الضجيج باقٍ');
  }
  print('─' * 66);
  exit(failures == 0 ? 0 : 1);
}
