// سكربت تحقّق يُشغَّل من سطر الأوامر: الطبع على stdout هو مُخرَجه المقصود،
// فقاعدة `avoid_print` موجَّهة لشيفرة الإنتاج لا لأداة مخرجاتها هي الطبع.
// ignore_for_file: avoid_print
// شكل عقد **أصوات كرة الهدف**: المدقّات الحقيقية، ومرآتها في الكود، وترتيب التشغيل.
//
// ── العطلان اللذان وُلد هذا الملف من أجلهما ─────────────────────────────────
//
// (١) **مدد بائتة في الكود.** كان `_goalballBlockSoundMs = 384` و
//     `_goalballGoalSoundMs = 888` مكتوبين يدويًّا، والمقيس من الملف نفسه
//     **330.104** و**818.688**. وكتابة المدة أطول من الملف تُنتج **فجوة صمت**
//     بعد انتهاء صوت الحسم — وهي شكوى اللاعب بنصّها: «لا أريد أي فجوات بين
//     نهاية الكرة والهدف أو نهاية الكرة والصد».
//     وقد صُحّح الرقمان إلى 331 و819 (مقرَّبين لأعلى). **ولم يكن لهما حارس.**
//
// (٢) **ترتيب التشغيل في `playGoalballResolution`.** كان الانتظار يقع **أولاً**
//     ثم يُجهَّز المشغّل بعده، والتجهيز فيه `resolveLocalPath` و`setFilePath`
//     — وكلاهما **نداء منصّة**. فيبدأ صوت الحسم متأخراً بمقدار ذلك الزمن بعد
//     نهاية صوت الكرة ⇒ فجوة مسموعة. والإصلاح: التجهيز أثناء ما تبقّى من صوت
//     الكرة (وقت ميّت أصلاً)، ثم `play()` وحده في اللحظة. **ولم يكن له حارس.**
//
// ── ولماذا لا يعتمد هذا الحارس على `ffprobe`؟ ──────────────────────────────
// لأن المدد تُقاس من **رأس ملف WAV** حسابيًّا: الطول = حجم `data` ÷ `byteRate`.
// وقد قوبلت هذه الطريقة بـ`ffprobe` على **١٨ ملفاً** فجاء الفرق **صفراً في
// كلها** (٠٫٠٠٠ مللي ثانية). فالحارس يقيس الحقيقة بلا أداة خارجية — ويعمل في
// `flutter test` على أي جهاز.
//
// التشغيل: `dart tool/goalball_audio_contract_shape.dart`
// الخروج بغير صفر عند أي انحراف.
import 'dart:io';
import 'dart:typed_data';

// ── قياس مدة ملف WAV من رأسه ─────────────────────────────────────────────

/// مدة ملف WAV بالمللي ثانية، من رأس RIFF مباشرةً. `null` إن لم يكن WAV سليماً.
double? wavDurationMs(Uint8List bytes) {
  if (bytes.length < 44) return null;
  if (String.fromCharCodes(bytes.sublist(0, 4)) != 'RIFF') return null;
  if (String.fromCharCodes(bytes.sublist(8, 12)) != 'WAVE') return null;

  int u32(int at) =>
      bytes[at] | (bytes[at + 1] << 8) | (bytes[at + 2] << 16) | (bytes[at + 3] << 24);

  var off = 12;
  int? byteRate;
  int? dataSize;
  while (off + 8 <= bytes.length) {
    final id = String.fromCharCodes(bytes.sublist(off, off + 4));
    final size = u32(off + 4);
    if (id == 'fmt ') {
      byteRate = u32(off + 16);
    } else if (id == 'data') {
      dataSize = size;
      break;
    }
    // كل مقطع يُحاذى إلى عدد زوجي من البايتات.
    off += 8 + size + (size & 1);
  }
  if (byteRate == null || byteRate == 0 || dataSize == null) return null;
  return dataSize / byteRate * 1000.0;
}

// ── قراءة ملف المدد الموثَّق ──────────────────────────────────────────────

/// سطر المدّة: `goalball_block_stereo.wav = 330,104 ms`
/// **والفاصلة هنا فاصلة عشرية لا فاصلة آلاف** — والملف يصرّح بذلك.
final _durationLine = RegExp(
  r'^\s*([\w.\-]+\.(?:wav|mp3))\s*=\s*(\d+)(?:[,.](\d+))?\s*ms\s*$',
  multiLine: true,
);

/// المدد الموثَّقة في `Goalball-Durations.txt` — اسم الملف ⟶ المدة بالمللي ثانية.
Map<String, double> parseDurationsDoc(String text) {
  final out = <String, double>{};
  for (final m in _durationLine.allMatches(text)) {
    final whole = int.parse(m.group(2)!);
    final fracRaw = m.group(3) ?? '';
    final frac = fracRaw.isEmpty ? 0.0 : int.parse(fracRaw) / 1000.0;
    out[m.group(1)!] = whole + frac;
  }
  return out;
}

// ── قراءة ثوابت الكود ────────────────────────────────────────────────────

/// `static const _goalballBlockSoundMs = 331;` ⟶ 331
int? dartIntConst(String source, String name) {
  final m = RegExp(
    'const\\s+$name\\s*=\\s*(\\d+)\\s*;',
  ).firstMatch(source);
  return m == null ? null : int.parse(m.group(1)!);
}

/// `const stages = [1000, 900, 850, 800];` ⟶ `[1000, 900, 850, 800]`
List<int>? dartIntListConst(String source, String name) {
  final m = RegExp(
    'const\\s+$name\\s*=\\s*\\[([^\\]]*)\\]',
  ).firstMatch(source);
  if (m == null) return null;
  return m
      .group(1)!
      .split(',')
      .map((p) => p.trim())
      .where((p) => p.isNotEmpty)
      .map(int.parse)
      .toList();
}

/// جسم دالة بمطابقة الأقواس — **لا ذيل الملف**.
///
/// (نفس الدرس الذي كشفه `functionBody` في `tool/phone_audio_dialog_shape.dart`:
/// حارس يقرأ إلى نهاية الملف يكذب على ملف سليم.)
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

// ── عقد ترتيب التشغيل ────────────────────────────────────────────────────

/// مخالفة واحدة.
class AudioContractViolation {
  const AudioContractViolation(this.code, this.message);
  final String code;
  final String message;
  @override
  String toString() => '[$code] $message';
}

/// **الترتيب المحروس في `playGoalballResolution`** — أربع علاقات، لا واحدة:
///
///   ١. اللحظة المطلوبة تُقرأ **قبل** التجهيز (وإلا حُسب التجهيز من اللحظة).
///   ٢. التجهيز (`_setPlayerSource`) **قبل** الانتظار (وهذا هو الإصلاح نفسه).
///   ٣. الانتظار **قبل** `play()`.
///   ٤. حساب المتبقّي **بعد** التجهيز (وإلا خُصم زمن التجهيز من اللحظة).
///
/// وأي عكس في واحدة منها يُعيد **فجوة الصمت** التي شكا منها اللاعب.
List<AudioContractViolation> auditResolutionOrdering(String source) {
  final v = <AudioContractViolation>[];
  final body = functionBody(source, 'playGoalballResolution');
  if (body == null) {
    return [
      const AudioContractViolation(
        'ordering_not_read',
        'لم يُعثر على جسم `playGoalballResolution` — الحارس أعمى.',
      ),
    ];
  }

  final startAt = body.indexOf('goalballResolutionStartAt()');
  // **ولا يُسمّى هذا `source`** — فهو اسم الوسيط، وتعريفٌ ثانٍ بالاسم نفسه
  // خطأ ترجمة لا ظلّ.
  final prep = body.indexOf('_setPlayerSource(');
  final wait = body.indexOf('Future<void>.delayed(');
  final remaining = body.indexOf('final remaining');
  final play = body.lastIndexOf('.play()');

  void require(int at, String what) {
    if (at < 0) {
      v.add(AudioContractViolation(
        'ordering_not_read',
        'لم يُقرأ «$what» في `playGoalballResolution` — الحارس أعمى.',
      ));
    }
  }

  require(startAt, 'goalballResolutionStartAt()');
  require(prep, '_setPlayerSource(');
  require(wait, 'Future<void>.delayed(');
  require(remaining, 'final remaining');
  require(play, '.play()');
  if (v.isNotEmpty) return v;

  void order(int a, int b, String first, String second) {
    if (a > b) {
      v.add(AudioContractViolation(
        'ordering_reversed',
        '«$second» يقع **قبل** «$first»: يُعاد بذلك تأخير صوت الحسم بعد نهاية '
        'صوت الكرة ⇒ فجوة صمت مسموعة.',
      ));
    }
  }

  order(startAt, prep, 'قراءة اللحظة المطلوبة', 'التجهيز');
  order(prep, wait, 'التجهيز', 'الانتظار');
  order(wait, play, 'الانتظار', 'play()');
  order(prep, remaining, 'التجهيز', 'حساب المتبقّي');
  return v;
}

// ── الإبطال ──────────────────────────────────────────────────────────────

/// حالة إبطال على عقد الترتيب: مصدر مزروع، وهل يجب أن يُلتقط.
class AudioOrderingCase {
  const AudioOrderingCase(this.name, this.source, {required this.mustBeCaught});
  final String name;
  final String source;
  final bool mustBeCaught;
}

const _goodOrdering = '''
  Future<void> playGoalballResolution(AppSound sound) async {
    if (_isDisposed) return;
    final startAt = goalballResolutionStartAt();
    try {
      await _gameAudioConfiguration;
      await _goalballResolutionPlayer.setVolume(_gameVolume / 100);
      await _setPlayerSource(_goalballResolutionPlayer, _assetFor(sound));
      final remaining = startAt - DateTime.now().millisecondsSinceEpoch;
      if (remaining > 0) {
        await Future<void>.delayed(Duration(milliseconds: remaining));
      }
      if (_isDisposed) return;
      unawaited(_goalballResolutionPlayer.play());
    } catch (_) {
      await play(sound);
    }
  }
''';

/// حالات الإبطال — مُصدَّرة ليستعملها الاختبار بلا نسخة ثانية تتباعد.
List<AudioOrderingCase> orderingFalsificationCases() {
  // الفجوة الأصلية: الانتظار أولاً ثم التجهيز بعده.
  final waitFirst = _goodOrdering
      .replaceFirst(
        '      final remaining = startAt - DateTime.now().millisecondsSinceEpoch;\n'
            '      if (remaining > 0) {\n'
            '        await Future<void>.delayed(Duration(milliseconds: remaining));\n'
            '      }\n',
        '',
      )
      .replaceFirst(
        '    final startAt = goalballResolutionStartAt();\n',
        '    final startAt = goalballResolutionStartAt();\n'
            '    final remaining = startAt - DateTime.now().millisecondsSinceEpoch;\n'
            '    if (remaining > 0) {\n'
            '      await Future<void>.delayed(Duration(milliseconds: remaining));\n'
            '    }\n',
      );

  // اللحظة تُقرأ بعد التجهيز: يُخصم زمن التجهيز من اللحظة المطلوبة.
  final startAtLate = _goodOrdering
      .replaceFirst('    final startAt = goalballResolutionStartAt();\n', '')
      .replaceFirst(
        '      await _setPlayerSource(_goalballResolutionPlayer, _assetFor(sound));\n',
        '      await _setPlayerSource(_goalballResolutionPlayer, _assetFor(sound));\n'
            '      final startAt = goalballResolutionStartAt();\n',
      );

  // المتبقّي يُحسب قبل التجهيز: نفس العطل من باب آخر.
  final remainingEarly = _goodOrdering
      .replaceFirst(
        '      final remaining = startAt - DateTime.now().millisecondsSinceEpoch;\n',
        '',
      )
      .replaceFirst(
        '    final startAt = goalballResolutionStartAt();\n',
        '    final startAt = goalballResolutionStartAt();\n'
            '    final remaining = startAt - DateTime.now().millisecondsSinceEpoch;\n',
      );

  return [
    AudioOrderingCase(
      '**الشكل المُصلَح نفسه** — الضابط الإيجابي الأهم',
      _goodOrdering,
      mustBeCaught: false,
    ),
    AudioOrderingCase(
      'الفجوة الأصلية: الانتظار قبل التجهيز',
      waitFirst,
      mustBeCaught: true,
    ),
    AudioOrderingCase(
      'اللحظة تُقرأ بعد التجهيز (يُخصم زمن التجهيز من اللحظة)',
      startAtLate,
      mustBeCaught: true,
    ),
    AudioOrderingCase(
      'المتبقّي يُحسب قبل التجهيز',
      remainingEarly,
      mustBeCaught: true,
    ),
  ];
}

// ── التشغيل ──────────────────────────────────────────────────────────────

const _root = 'assets/audio/games/goalball';
const _docPath = '$_root/Goalball-Durations.txt';
const _screenPath =
    'lib/src/features/rooms/presentation/room_detail/room_detail_goalball.dart';
const _audioPath = 'lib/src/core/audio/audio_feedback_service.dart';

void main() {
  final failures = <String>[];

  void check(String name, bool ok, [String detail = '']) {
    print('${ok ? '✓' : '✗'} $name${ok || detail.isEmpty ? '' : '\n      $detail'}');
    if (!ok) failures.add('$name${detail.isEmpty ? '' : ' — $detail'}');
  }

  // ── ١) المدد الموثَّقة = المدد المقيسة من الملفات ──────────────────────
  final doc = parseDurationsDoc(File(_docPath).readAsStringSync());
  check('قُرئ ملف المدد', doc.isNotEmpty, 'عدد الأسطر: ${doc.length}');

  final measured = <String, double>{};
  for (final entry in Directory(_root).listSync().whereType<File>()) {
    final name = entry.uri.pathSegments.last;
    if (!name.endsWith('.wav')) continue;
    final ms = wavDurationMs(entry.readAsBytesSync());
    if (ms != null) measured[name] = ms;
  }

  for (final entry in doc.entries) {
    if (!entry.key.endsWith('.wav')) continue; // نسخ mp3 موثَّقة ولا يستعملها العميل
    final actual = measured[entry.key];
    check(
      'الموثَّق يطابق المقيس: ${entry.key}',
      actual != null && (actual - entry.value).abs() < 0.05,
      actual == null ? 'الملف غير موجود أو ليس WAV سليماً' : 'الموثَّق ${entry.value} والمقيس $actual',
    );
  }

  // ── ٢) مرآة الكود للثابتين — **وهذا ما كان بلا حارس** ────────────────
  final screen = File(_screenPath).readAsStringSync();
  for (final pair in [
    ('_goalballBlockSoundMs', 'goalball_block_stereo.wav'),
    ('_goalballGoalSoundMs', 'goalball_goal_stereo.wav'),
  ]) {
    final inCode = dartIntConst(screen, pair.$1);
    final real = measured[pair.$2];
    check('قُرئ `${pair.$1}` من الكود', inCode != null);
    check('قيس `${pair.$2}` من الملف', real != null);
    if (inCode == null || real == null) continue;
    // العقد المُعلَن في الملف: **مقرَّب لأعلى** إلى مللي ثانية صحيحة.
    final expected = real.ceil();
    check(
      '`${pair.$1}` = $expected (سقف المقيس $real)',
      inCode == expected,
      inCode < expected
          ? 'أقصر من الملف ⇒ يُقطع الصوت قبل أن يُغلق'
          : 'أطول من الملف ⇒ فجوة صمت بعد انتهائه',
    );
  }

  // ── ٣) سلّم المراحل في الطرفين ────────────────────────────────────────
  final clientStages = dartIntListConst(
    File(_audioPath).readAsStringSync(),
    'stages',
  );
  check('قُرئ سلّم العميل', clientStages != null);
  check(
    'سلّم العميل [1000, 900, 850, 800]',
    clientStages?.join(',') == '1000,900,850,800',
    'المقروء: $clientStages',
  );
  // وكل ملف في السلّم موجود على القرص، ومدّته تساوي اسمه تماماً.
  for (final stage in clientStages ?? const <int>[]) {
    for (final direction in ['up', 'down', 'center']) {
      final name = 'goalball_throw_${direction}_${stage}_stereo.wav';
      final ms = measured[name];
      check(
        'مدّة $name تساوي اسمها',
        ms != null && (ms - stage).abs() < 0.05,
        ms == null ? 'الملف غير موجود' : 'المقيس $ms',
      );
    }
  }

  // ── ٤) ترتيب التشغيل ─────────────────────────────────────────────────
  final ordering = auditResolutionOrdering(File(_audioPath).readAsStringSync());
  check(
    'ترتيب `playGoalballResolution`: تجهيز ← انتظار ← play',
    ordering.isEmpty,
    ordering.join('\n      '),
  );

  // ── ٥) وإبطال عقد الترتيب: الحارس يرى العطل ولا يكذب على السليم ──────
  for (final c in orderingFalsificationCases()) {
    final found = auditResolutionOrdering(c.source);
    check(
      c.mustBeCaught ? '[يجب أن يُلتقط] ${c.name}' : '[يجب أن يمرّ ] ${c.name}',
      found.isNotEmpty == c.mustBeCaught,
      c.mustBeCaught ? 'لم يُلتقط شيء' : 'التقط: ${found.map((e) => e.code).toList()}',
    );
  }

  print('');
  if (failures.isEmpty) {
    print('عقد أصوات كرة الهدف سليم، والحارس يرى العطل ولا يكذب على السليم. ✓');
    exit(0);
  }
  stderr.writeln('');
  stderr.writeln('انحرافات في ${failures.length} موضعاً:');
  for (final f in failures) {
    stderr.writeln('  ✗ $f');
  }
  exit(1);
}
