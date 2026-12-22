// سكربت تحقّق يُشغَّل من سطر الأوامر: الطبع على stdout هو مُخرَجه المقصود،
// فقاعدة `avoid_print` موجَّهة لشيفرة الإنتاج لا لأداة مخرجاتها هي الطبع.
// ignore_for_file: avoid_print
// حارس: يكشف النصّ العربي الذي أُفسد بتمريره عبر **CP1256**.
//
// ## لماذا هذا الملف بعد أن كان `mojibake_scan.dart`؟
//
// لأن ذاك كان **أعمى عن هذا العطل بعينه**: بحث عن بصمة CP1252 (`Ø`/`Ù`/`â€`)،
// وهنا الوسيط **CP1256** (العربية على ويندوز) فتظهر بصمته **حروفاً عربية تبدو
// صحيحة** — `ط§ظ„` هي «ال»، و`طھظ…` هي «تم». فقال المسح الأول «٣ مواضع»
// والحقيقة **٢٧٢٧**. **والحارس الأعمى أخطر من غياب الحارس: يشهد للعطل بالسلامة.**
//
// ## كيف يميّز المشوَّه من السليم؟
//
// بالعكس لا بالمظهر: كل محرف في المقطع يُردّ إلى بايته في CP1256، ثم تُفكّ
// البايتات كـUTF-8. فإن نجح الفكّ فالمقطع **كان UTF-8 عربياً سليماً** شوّهه
// مرورٌ عبر CP1256. والنصّ العربي السليم **يفشل** في هذا العكس (بايته ليس
// تسلسل UTF-8 صالحاً)، فالإشارة نظيفة بلا قائمة استثناءات.
//
// ## القاعدة التي وُلدت من هذا العطل
//
// **الحارس يُشتقّ من العطل المقيس، لا من تخمين شكله.** ولهذا يُلزم هذا الملف
// إبطالاً (`tool/falsify_cp1256_mojibake.dart`) يثبت أنه **يرى** العطل،
// وأنه **لا يكذب** على نصّ سليم.
library;

import 'dart:convert';
import 'dart:io';

/// جدول CP1256: بايت ⇒ محرف.
///
/// **مُشتقّ آلياً من مرمّز Python** (`tool/generate_cp1256_table.py`)، لا
/// مكتوباً بيد — لأن جدولاً بيد بشر يُخطئ في محرف واحد فيصير الحارس **أعمى
/// جزئياً**، وهي أسوأ حالاته لأنه يبقى يقول «سليم».
const Map<int, int> cp1256ToUnicode = <int, int>{
    0x80: 0x20AC,
  0x81: 0x067E,
  0x82: 0x201A,
  0x83: 0x0192,
  0x84: 0x201E,
  0x85: 0x2026,
  0x86: 0x2020,
  0x87: 0x2021,
  0x88: 0x02C6,
  0x89: 0x2030,
  0x8A: 0x0679,
  0x8B: 0x2039,
  0x8C: 0x0152,
  0x8D: 0x0686,
  0x8E: 0x0698,
  0x8F: 0x0688,
  0x90: 0x06AF,
  0x91: 0x2018,
  0x92: 0x2019,
  0x93: 0x201C,
  0x94: 0x201D,
  0x95: 0x2022,
  0x96: 0x2013,
  0x97: 0x2014,
  0x98: 0x06A9,
  0x99: 0x2122,
  0x9A: 0x0691,
  0x9B: 0x203A,
  0x9C: 0x0153,
  0x9D: 0x200C,
  0x9E: 0x200D,
  0x9F: 0x06BA,
  0xA0: 0x00A0,
  0xA1: 0x060C,
  0xA2: 0x00A2,
  0xA3: 0x00A3,
  0xA4: 0x00A4,
  0xA5: 0x00A5,
  0xA6: 0x00A6,
  0xA7: 0x00A7,
  0xA8: 0x00A8,
  0xA9: 0x00A9,
  0xAA: 0x06BE,
  0xAB: 0x00AB,
  0xAC: 0x00AC,
  0xAD: 0x00AD,
  0xAE: 0x00AE,
  0xAF: 0x00AF,
  0xB0: 0x00B0,
  0xB1: 0x00B1,
  0xB2: 0x00B2,
  0xB3: 0x00B3,
  0xB4: 0x00B4,
  0xB5: 0x00B5,
  0xB6: 0x00B6,
  0xB7: 0x00B7,
  0xB8: 0x00B8,
  0xB9: 0x00B9,
  0xBA: 0x061B,
  0xBB: 0x00BB,
  0xBC: 0x00BC,
  0xBD: 0x00BD,
  0xBE: 0x00BE,
  0xBF: 0x061F,
  0xC0: 0x06C1,
  0xC1: 0x0621,
  0xC2: 0x0622,
  0xC3: 0x0623,
  0xC4: 0x0624,
  0xC5: 0x0625,
  0xC6: 0x0626,
  0xC7: 0x0627,
  0xC8: 0x0628,
  0xC9: 0x0629,
  0xCA: 0x062A,
  0xCB: 0x062B,
  0xCC: 0x062C,
  0xCD: 0x062D,
  0xCE: 0x062E,
  0xCF: 0x062F,
  0xD0: 0x0630,
  0xD1: 0x0631,
  0xD2: 0x0632,
  0xD3: 0x0633,
  0xD4: 0x0634,
  0xD5: 0x0635,
  0xD6: 0x0636,
  0xD7: 0x00D7,
  0xD8: 0x0637,
  0xD9: 0x0638,
  0xDA: 0x0639,
  0xDB: 0x063A,
  0xDC: 0x0640,
  0xDD: 0x0641,
  0xDE: 0x0642,
  0xDF: 0x0643,
  0xE0: 0x00E0,
  0xE1: 0x0644,
  0xE2: 0x00E2,
  0xE3: 0x0645,
  0xE4: 0x0646,
  0xE5: 0x0647,
  0xE6: 0x0648,
  0xE7: 0x00E7,
  0xE8: 0x00E8,
  0xE9: 0x00E9,
  0xEA: 0x00EA,
  0xEB: 0x00EB,
  0xEC: 0x0649,
  0xED: 0x064A,
  0xEE: 0x00EE,
  0xEF: 0x00EF,
  0xF0: 0x064B,
  0xF1: 0x064C,
  0xF2: 0x064D,
  0xF3: 0x064E,
  0xF4: 0x00F4,
  0xF5: 0x064F,
  0xF6: 0x0650,
  0xF7: 0x00F7,
  0xF8: 0x0651,
  0xF9: 0x00F9,
  0xFA: 0x0652,
  0xFB: 0x00FB,
  0xFC: 0x00FC,
  0xFD: 0x200E,
  0xFE: 0x200F,
  0xFF: 0x06D2,
};

final Map<int, int> _unicodeToCp1256 = <int, int>{
  for (final MapEntry<int, int> entry in cp1256ToUnicode.entries)
    entry.value: entry.key,
};

/// مقطع مشوَّه وُجد في نصّ.
class MojibakeHit {
  MojibakeHit(this.offset, this.garbled, this.recovered);

  /// موضع أول المقطع داخل النصّ المفحوص.
  final int offset;

  /// المقطع كما هو في الملف (مشوَّهاً).
  final String garbled;

  /// ما كان عليه قبل التشويه.
  final String recovered;

  @override
  String toString() => '@$offset  «$garbled» ← «$recovered»';
}

final RegExp _nonAscii = RegExp(r'[^\x00-\x7F]+');

final RegExp _arabic = RegExp(r'[\u0600-\u06FF]');

/// بصمة تشويه الترقيم: `â€` هي `—` و`•` و`…` بعد المرور عبر CP1252.
final RegExp _punctuationSignature = RegExp('\u00E2\u20AC');

/// يعكس التشويه لمقطع واحد، أو `null` إن لم يكن مشوَّهاً.
///
/// `null` تعني «ليس مشوَّهاً» — **ولا تعني «فشل الفحص»**؛ والنصّ العربي
/// السليم يعود `null` هنا، وهذا هو الفرق الذي يقوم عليه الحارس.
///
/// **ولا يُشترط هنا أن تكون النتيجة عربية** — لأن الإصلاح يحتاج عكس الترقيم
/// أيضاً (`â€”` ← `—`). أما شرط «الدليل» فيُطبَّق في [findCp1256Mojibake].
String? reverseCp1256(String run) {
  if (run.isEmpty) return null;
  final bytes = <int>[];
  for (final int unit in run.codeUnits) {
    final int? byte = _unicodeToCp1256[unit];
    if (byte == null) return null;
    bytes.add(byte);
  }
  try {
    final String decoded = utf8.decode(bytes);
    if (decoded == run || decoded.trim().isEmpty) return null;
    return decoded;
  } on FormatException {
    return null;
  }
}

/// هل هذا المقطع **دليل** على تشويه، لا مجرّد مصادفة؟
///
/// **ولماذا الشرط لزم:** العكس وحده يُنتج **إنذارات كاذبة** — «ة،» و«ع،»
/// (حرف عربي ثم فاصلة عربية، وهو نصّ سليم شائع) بايتاهما `C9 A1` و`DA A1`،
/// وهما UTF-8 صالح للمحرفين `ɡ` و`ڡ`. فبلا شرط الدليل صاح الحارس **١٤٥ مرة
/// في شجرة سليمة**. **والحارس الذي يصيح دائماً يُعطَّل، فيموت الحرس.**
///
/// **والدليل ليس الطول** — قِسناه فسقط: المقطع القصير `طŒ` عطل **حقيقي**
/// (`،`)، و`ع،` القصير سليم. فالطول لا يفصل.
///
/// **والفاصل الحقيقي:** كل تشويه لهذا التطبيق يترك محرفاً **لا يظهر في نصّ
/// عربي عادي** (`Œ` و`ˆ` و`›` و`ں`)، لأن بايتات UTF-8 العربية الثانية تقع في
/// المدى `0x80–0xBF` الذي يحمل في CP1256 رموزاً لا حروفاً. أما النصّ السليم
/// فيبقى داخل كتلة العربية وترقيمها.
///
/// **والحدّ معروف ومكتوب:** مقطع مشوَّه كلّه من محارف عربية عادية يفوت
/// (مثل `ط،` وهي `ء` مشوَّهة — لا تُفرَّق عن «ط ثم فاصلة»).
bool _isEvidence(String garbled, String recovered) {
  if (_arabic.hasMatch(recovered)) {
    return garbled.codeUnits.any((int unit) => !_isArabicProseChar(unit));
  }
  return _punctuationSignature.hasMatch(garbled);
}

/// محرف يظهر في نصّ عربي عادي: حروف وحركات وترقيم عربي وأرقام، أو ASCII،
/// أو ترقيم مطبعي يستعمله التطبيق فعلاً.
bool _isArabicProseChar(int unit) {
  if (unit < 0x80) return true;
  if (unit >= 0x0600 && unit <= 0x0605) return true;
  if (unit >= 0x060B && unit <= 0x060D) return true;
  if (unit >= 0x0610 && unit <= 0x061F) return true;
  if (unit >= 0x0621 && unit <= 0x063A) return true;
  if (unit >= 0x0640 && unit <= 0x0655) return true;
  if (unit >= 0x0660 && unit <= 0x066D) return true;
  if (unit == 0x0670 || unit == 0x0671) return true;
  if (unit == 0x06D4) return true;
  if (unit == 0x061C || unit == 0xFEFF) return true;
  if (unit >= 0x200C && unit <= 0x200F) return true;
  const Set<int> typographic = <int>{
    0x00A0, 0x00AB, 0x00BB, 0x00B7,
    0x2013, 0x2014, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2026,
  };
  return typographic.contains(unit);
}

/// كل المواضع المشوَّهة في [source].
///
/// **ويُحكم على المقطع كاملاً، ولا يُقطَّع.** وقد جرّبتُ التقطيع أولاً
/// («علّ المقطع مختلط») فأنتج **١٤٥ إنذاراً كاذباً في شجرة سليمة**: نصّ عربي
/// سليم طويل يفشل عكسه كاملاً، لكن شقّه «ع،» (عين ثم فاصلة) بايتاه `DA A1`
/// وهما UTF-8 صالح للمحرف `ڡ` **العربي** — فيُبلَّغ عن نصّ سليم. والقياس:
/// المقطع كاملاً يعطي **٢٧٢٧** في الشجرة المشوَّهة و**صفراً** في السليمة.
/// فالتقطيع زاد الضجيج ولم يزد صيداً ⇒ **حُذف**، والحدّ معروف ومكتوب:
/// مقطع يجاور فيه السليمُ المشوَّهَ بلا فاصل ASCII قد يفوت.
List<MojibakeHit> findCp1256Mojibake(String source) {
  final hits = <MojibakeHit>[];
  for (final RegExpMatch match in _nonAscii.allMatches(source)) {
    final String run = match.group(0)!;
    final String? whole = reverseCp1256(run);
    if (whole != null && _isEvidence(run, whole)) {
      hits.add(MojibakeHit(match.start, run, whole));
    }
  }
  return hits;
}

/// يفحص ملفاً ويُرجع أسطره المصابة.
List<String> scanFile(String path) {
  final File file = File(path);
  if (!file.existsSync()) return const <String>[];
  final List<String> lines = file.readAsStringSync().split('\n');
  final reports = <String>[];
  for (int index = 0; index < lines.length; index++) {
    final List<MojibakeHit> hits = findCp1256Mojibake(lines[index]);
    for (final MojibakeHit hit in hits) {
      reports.add('$path:${index + 1}  ${hit.garbled} ← ${hit.recovered}');
    }
  }
  return reports;
}

/// كل ملفات `.dart` تحت [root].
List<String> dartFilesUnder(String root) {
  final Directory directory = Directory(root);
  if (!directory.existsSync()) return const <String>[];
  return directory
      .listSync(recursive: true)
      .whereType<File>()
      .map((File file) => file.path)
      .where((String path) => path.endsWith('.dart'))
      .toList()
    ..sort();
}

void main(List<String> arguments) {
  final List<String> roots = arguments.isEmpty ? <String>['lib'] : arguments;
  final List<String> files = <String>[
    for (final String root in roots) ...dartFilesUnder(root),
  ];

  var total = 0;
  for (final String path in files) {
    final List<String> reports = scanFile(path);
    total += reports.length;
    for (final String report in reports) {
      print(report);
    }
  }
  print('---');
  print('ممسوح: ${files.length} ملفاً · مشوَّه: $total');
  if (total > 0) {
    exitCode = 1;
  }
}
