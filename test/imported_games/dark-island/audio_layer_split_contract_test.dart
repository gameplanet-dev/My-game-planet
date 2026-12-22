import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

String _readSrcWithParts(String path) {
  final main = File(path).readAsStringSync();
  final dir = path.substring(0, path.lastIndexOf('/') + 1);
  final buf = StringBuffer(main);
  for (final m in RegExp("^part '([^']+)';", multiLine: true).allMatches(main)) {
    buf
      ..writeln()
      ..write(File(dir + m.group(1)!).readAsStringSync());
  }
  return buf.toString();
}

/// عقد **مشغل واحد لكل ملف صوتي** في جزيرة الظلام (ع١٥).
///
/// ---
/// **ما يحرسه هذا الملف، ولماذا تغيّر اسمه من معناه:**
///
/// كان اسم الملف يشير إلى «فصل الطبقات» (ع١٤) — وهو **إصلاح جزئي أُبطل**.
/// والطبقات الثلاث (`combat` · `alert` · `ui`) منعت القطع **بين** الطبقات
/// وأبقتْه **داخلها**. والخادم يبثّ الأحداث **دفعات** في اللحظة نفسها — مقيس:
/// `guardian_defeated` + `finalist_qualified` + `final_start`، وكلها في طبقة
/// واحدة ⇒ يُسمع الأخير وحده. بل إن حدثاً واحداً كان يطلب **صوتين معاً**
/// (`runner_attack_hit` ثم `guardian_damaged`) فلم يُسمع أولهما قطّ منذ كُتب.
/// وهذا هو ما شكا منه اللاعب حرفياً: **«معظم أصوات الجزيرة لا تشغّل»**.
///
/// **والعلاج: المفتاح هو الملف، لا الطبقة.** مشغل لكل مسار صوتي، يُنشأ عند
/// **أول** استعمال ويُعاد بعده. فصوتان مختلفان لا يتقاسمان مشغلاً أبداً — ولا
/// يقطع أحدهما الآخر ولو وصلا في اللحظة نفسها.
///
/// **والطبقة لم تُمحَ:** بقيت لتقول **هل** يُعزل الصوت أصلاً. فمن يمرّر طبقة
/// (جزيرة الظلام) يأخذ مشغلاً لكل ملف، ومن لا يمرّرها (بقية الألعاب المستوردة:
/// حجر ورقة مقص) يسقط إلى المشغل القديم **فلا يتغيّر سلوكه حرفياً**.
///
/// ---
/// **ولماذا يُفحص المصدر ولا يُشغَّل الصوت؟** تشغيل صوت فعلاً يقتضي
/// `AudioPlayer` حقيقياً ومقبساً يُغذّي اللوحة، وكلاهما غير متاح في
/// `flutter test` (هذا المشروع: `flutter test` المباشر يفشل أصلاً).
///
/// **فالفحص بنيويّ لكنه ليس نصّياً ساذجاً:** كل فحص دالةٌ نقيّة على النصّ،
/// **ويُثبت أنه يرى العطل** بتطبيقه على نسخة معطوبة مزروعة (المجموعة ٥) —
/// وإلا كان حارساً يشهد للعطل بالسلامة.
// ---------------------------------------------------------------------------
// أدوات الفحص — نقيّة على النصّ، فتُطبَّق على المصدر الحقيقي وعلى المزروع معاً.
// ---------------------------------------------------------------------------

/// يُزيل التعليقات السطرية (`//` · `///`) والكتلية (`/* */`).
///
/// **ويُبقي عدد الأسطر كما هو:** فرقم السطر هو ما يُبلَّغ عنه في الفشل، ولو
/// تقلّص العدد لصار كل تقرير كاذباً.
///
/// **والحاجة إليه مقيسة:** سبب التغيير مذكور في تعليق يشرحه (`_importedGameEffectPlayer`
/// داخل نصّ التعليق في المواضع الخمسة)، فالبحث الساذج يعدّ **الشرح دليلاً**
/// ويصادق على بنية معطوبة.
String code(String source) {
  final out = <String>[];
  var inBlock = false;
  for (final line in source.split('\n')) {
    var text = line;
    if (inBlock) {
      final end = text.indexOf('*/');
      if (end < 0) {
        out.add('');
        continue;
      }
      text = text.substring(end + 2);
      inBlock = false;
    }
    if (text.trimLeft().startsWith('//')) {
      out.add('');
      continue;
    }
    final open = text.indexOf('/*');
    if (open >= 0 && text.indexOf('*/', open) < 0) {
      inBlock = true;
      text = text.substring(0, open);
    }
    out.add(text);
  }
  return out.join('\n');
}

/// جسم الدالة من توقيعها إلى **قوسها المُغلق المطابق**، أو `null` إن غاب.
///
/// **وهذا هو الفرق بين حارس وحارس مزيّف.** القراءة الفضفاضة
/// (`source.substring(source.indexOf(sig))` حتى نهاية الملف) تُمرّر أي مطابقة
/// **لاحقة** في الملف، فتُصادق على دالة لا تذكر ما نبحث عنه إطلاقاً. ولهذا
/// ضابطٌ سلبيّ صريح في المجموعة ٠.
///
/// وتُغطّى الأعضاء التعبيرية (`Type get x => [ ... ];`) بالقوس النقطي `;`
/// حين لا يسبقه قوس معقوص.
String? tryBlock(String source, String signature) {
  final start = source.indexOf(signature);
  if (start < 0) return null;

  // **نهاية التوقيع عند قوسه المعقوص المطابق — لا عند أول قوس معقوص.**
  // والتوقيع نفسه قد يحمل قوساً معقوصاً:
  // `playImportedGameEffect(String assetPath, {…})` فيه `{` للوسائط المُسمّاة.
  // وقراءة «أول `{` بعد التوقيع» تُغلق الجسم عند **نهاية الوسائط** فتُعيد
  // توقيعاً بلا جسم — وهذا أسوأ من الفشل، لأنه يجعل كل فحص على الجسم **بلا
  // مدى** (وقع فعلاً في هذا الملف: صار `await player.stop()` «غير موجود»).
  var cursor = start + signature.length;
  final openParen = source.indexOf('(', start);
  if (openParen >= 0 && openParen <= start + signature.length) {
    var parens = 0;
    for (var i = openParen; i < source.length; i++) {
      final c = source[i];
      if (c == '(') {
        parens++;
      } else if (c == ')') {
        parens--;
        if (parens == 0) {
          cursor = i + 1;
          break;
        }
      }
    }
  }

  final brace = source.indexOf('{', cursor);
  final semi = source.indexOf(';', cursor);
  if (brace < 0 || (semi >= 0 && semi < brace)) {
    if (semi < 0) return null;
    return source.substring(start, semi + 1);
  }
  var depth = 0;
  for (var i = brace; i < source.length; i++) {
    final c = source[i];
    if (c == '{') {
      depth++;
    } else if (c == '}') {
      depth--;
      if (depth == 0) return source.substring(start, i + 1);
    }
  }
  return null;
}

/// الاسم **المفرد** بحدّ كلمة.
///
/// **وبدونه يعدّ السطر الواحد مرّتين:** `_importedGameEffectPlayer` بادئةٌ
/// لـ`_importedGameEffectPlayerList`، فبحثٌ بلا حدّ كلمة يجد الاسم داخل اسم
/// القائمة ويظنّ الموضع يعدّ المشغل القديم صراحةً.
final RegExp _legacyPlayer = RegExp(r'_importedGameEffectPlayer(?![A-Za-z0-9_])');

/// اسم القائمة الموحَّدة بحدّ كلمة.
final RegExp _listName = RegExp(r'_importedGameEffectPlayerList(?![A-Za-z0-9_])');

/// أسماء المشغلات المُبطَلة (مشغل لكل طبقة).
final RegExp _layerPlayerNames = RegExp(
  r'_darkIsland(?:Combat|Alert|Ui)Player(?![A-Za-z0-9_])',
);

/// **١) خريطة «مشغل لكل ملف» موجودة ومفتاحها نصّ.**
bool hasPerAssetMap(String source) => RegExp(
  r'Map<\s*String\s*,\s*AudioPlayer\s*>\s+_importedGameEffectPlayers\s*=',
).hasMatch(source);

/// **٢) المشغل يُختار بمفتاح الملف — لا بالطبقة.**
///
/// وهذا هو قلب العقد: لو صار المفتاح `layer` لَعاد القطع داخل الطبقة الواحدة
/// (وهو العطل نفسه الذي أُغلق)، ولبقي كل نصّ الفحص الآخر أخضر.
bool keysPlayerByAsset(String source) {
  final body = tryBlock(source, 'Future<AudioPlayer> _importedGamePlayerFor(');
  if (body == null) return false;
  final keyedByAsset = RegExp(
    r'_importedGameEffectPlayers\s*\[\s*assetPath\s*\]',
  ).hasMatch(body);
  final keyedByLayer = RegExp(
    r'_importedGameEffectPlayers\s*\[\s*layer',
  ).hasMatch(body);
  return keyedByAsset && !keyedByLayer;
}

/// **٣) الموضع يمرّ على القائمة الموحَّدة ولا يُعدّ المشغل القديم صراحةً.**
///
/// والشرطان معاً مقصودان: ذكرُ القائمة وحده لا يكفي — لو أُضيف سطر صريح
/// للمشغل القديم بجانبها لَخُفِض الصوت مرّتين (`setVolume` مرّتين) فلا يُسمع.
bool enumeratesEverywhere(String source, String signature) {
  final body = tryBlock(source, signature);
  if (body == null) return false;
  return _listName.hasMatch(body) && !_legacyPlayer.hasMatch(body);
}

/// **٤) القائمة تُبنى في كل نداء، لا مرة واحدة.**
///
/// **وهذا أدقّ ما في العقد وأسهل ما يُكسَر:** مشغلات الأصوات تُنشأ **أثناء
/// اللعب**، فقائمةٌ مخزَّنة لحظة الإنشاء تبقى **ناقصة أبداً** — فلا يُوقف
/// مؤثرٌ ولا يُخفض ولا يُحرَّر. ولهذا هي `get` تُبنى في كل قراءة.
bool listIsBuiltPerCall(String source) {
  final body = tryBlock(
    source,
    'List<AudioPlayer> get _importedGameEffectPlayerList',
  );
  if (body == null) return false;
  return RegExp(r'\.\.\.\s*_importedGameEffectPlayers\s*\.\s*values').hasMatch(body);
}

/// **٥) بنية «مشغل لكل طبقة» غائبة.**
bool declaresLayerPlayers(String source) => _layerPlayerNames.hasMatch(source);

/// **٦) من لا يمرّر طبقة يسقط إلى المشغل القديم** — فبقية الألعاب لا تتغيّر.
bool keepsNullFallback(String source) {
  final body = tryBlock(source, 'Future<AudioPlayer> _importedGamePlayerFor(');
  if (body == null) return false;
  return RegExp(
    r'if\s*\(\s*layer\s*==\s*null\s*\)\s*return\s+_importedGameEffectPlayer\s*;',
  ).hasMatch(body);
}

/// أسماء الأصوات المكتوبة **حرفياً** في الكود.
///
/// **والشرط أن يسبق الاسمَ قوسٌ أو شرطة مائلة**، فلا يُلتقط ما ينتجه التركيب:
/// `'runner_step_${surface}_one.wav'` يسبق فيه `_one` قوسٌ معقوص `}`، ولو قُبل
/// لظهر **«ملف مفقود» كاذب** اسمه `_one.wav` — وهذا مقيس فعلاً على المصدر
/// الحقيقي، فالتقييد ليس احتياطاً نظرياً.
Set<String> literalAssets(String source) => RegExp(
  r"""['"/]([a-zA-Z0-9_]+\.(?:wav|mp3))""",
).allMatches(source).map((m) => m.group(1)!).toSet();

// ---------------------------------------------------------------------------
// الفحص
// ---------------------------------------------------------------------------

void main() {
  const servicePath = 'lib/src/core/audio/audio_feedback_service.dart';
  const panelPath =
      'lib/src/features/games/imported/dark-island/game_panel.dart';
  const audioDir = 'assets/audio/games/dark-island';

  /// المواضع التي يجب أن تمرّ على القائمة الموحَّدة — **خمسة**.
  ///
  /// ولو كُتب كل موضع بأسماء مشغلات صريحة لنُسي أحدها عند إضافة مشغل — وهو
  /// نفس صنف العطل (ع٣): **حالة تُكتب ولا يُجدَّل لها من ينفّذها**. وهذا الإغفال
  /// بعينه هو ما جعل الخفض غير شامل فيبقى الصوت كاملاً تحت إعلان قارئ الشاشة.
  const sites = <String, String>{
    'ضبط سمات Android': 'Future<void> _configureGameAudioPlayers() async',
    'إيقاف المؤثرات عند الخروج': 'Future<void> stopImportedGameEffects() async',
    'الخفض والرفع حول الإعلان': 'Future<void> _applyImportedGameVolumes() async',
    'شريط صوت اللعبة': 'Future<void> updateGameVolume(int percentage) async',
    'التحرير عند إغلاق الخدمة': 'Future<void> dispose() async',
  };

  late String service;
  late String panel;

  setUpAll(() {
    service = code(File(servicePath).readAsStringSync());
    panel = code(_readSrcWithParts(panelPath));
  });

  // =========================================================================
  group('٠) أدوات الفحص تُقاس قبل أن تفحص', () {
    test('كل توقيع مفحوص موجود — فخطأ التوقيع يُبلَّغ عنه ولا يُخفى', () {
      // لو غاب التوقيع لَعاد كل فحص `false` وبدا العقد مكسوراً، والحقيقة أن
      // **الاختبار** هو المخطئ. وهذا فرقٌ مقيس: وقعتُ فيه فعلاً في هذا المشروع
      // حين ظننتُ السطر ٦ وكان ٧.
      for (final signature in <String>[
        'Map<String, AudioPlayer> _importedGameEffectPlayers',
        'List<AudioPlayer> get _importedGameEffectPlayerList',
        'Future<AudioPlayer> _importedGamePlayerFor(',
        'Future<void> playImportedGameEffect(',
        ...sites.values,
      ]) {
        expect(
          service.contains(signature),
          isTrue,
          reason: 'التوقيع غير موجود في الخدمة: $signature',
        );
      }
    });

    test('مُستخرِج الجسم يُغلق عند قوسه المطابق — لا عند نهاية الملف', () {
      final stop = tryBlock(service, sites['إيقاف المؤثرات عند الخروج']!)!;
      expect(stop, contains('_importedGameEffectPlayerList'));
      expect(
        stop,
        isNot(contains('updateGameVolume')),
        reason: 'الاستخراج يمتدّ بعد الدالة — فيُصادق على عطل حقيقي',
      );
      expect(
        // **توقيعاً واحداً لا اثنين:** الجسم يبدأ بتوقيعه هو، فـ«لا يحتوي
        // `Future<void>`» كان شرطاً باطلاً يفشل على كود سليم (وقع فعلاً).
        // والضبط الصحيح: **عدد** التوقيعات داخل الجسم = ١.
        RegExp('Future<void>').allMatches(stop).length,
        1,
        reason: 'الاستخراج يضمّ توقيع دالة تالية — فهو فضفاض',
      );
    });

    test('الاسم المفرد لا يُطابق اسم القائمة', () {
      expect(_legacyPlayer.hasMatch('_importedGameEffectPlayerList'), isFalse);
      expect(_legacyPlayer.hasMatch('_importedGameEffectPlayers'), isFalse);
      expect(_legacyPlayer.hasMatch('_importedGameEffectPlayer,'), isTrue);
      expect(_legacyPlayer.hasMatch('_importedGameEffectPlayer;'), isTrue);
    });

    test('تنقية التعليقات تُبقي عدد الأسطر وتُزيل نصّها', () {
      const sample = 'a\n// c\n/* d\ne */\nf';
      expect(code(sample).split('\n').length, sample.split('\n').length);
      expect(code(sample), isNot(contains('c')));
      expect(code(sample), isNot(contains('d')));
      expect(code(sample), contains('a'));
      expect(code(sample), contains('f'));
    });
  });

  // =========================================================================
  group('١) المشغل مفتاحه الملف لا الطبقة', () {
    test('خريطة «مشغل لكل ملف» معرَّفة', () {
      expect(
        hasPerAssetMap(service),
        isTrue,
        reason: 'لا خريطة مشغلات مفتاحها مسار الصوت — فصوتان يتقاسمان مشغلاً',
      );
    });

    test('المشغل يُختار بمفتاح الملف', () {
      expect(
        keysPlayerByAsset(service),
        isTrue,
        reason: 'المفتاح ليس مسار الملف ⇒ عودة القطع داخل الطبقة الواحدة',
      );
    });

    test('ولا مسار في الملف يختار مشغلاً بالطبقة', () {
      expect(
        RegExp(r'_importedGameEffectPlayers\s*\[\s*layer').hasMatch(service),
        isFalse,
        reason: 'مشغل مفتاحه الطبقة — وهو العطل المُبطَل نفسه',
      );
    });

    test('المشغل يُنشأ عند أول طلب ثم يُعاد استعماله', () {
      final body = tryBlock(
        service,
        'Future<AudioPlayer> _importedGamePlayerFor(',
      )!;
      expect(
        body,
        contains('_importedGameEffectPlayers[assetPath] = player'),
        reason: 'المشغل لا يُخزَّن — فيُنشأ لكل نداء (إعادة فكّ ترميز بلا داعٍ)',
      );
    });

    test('سمات Android تُضبط عند الإنشاء', () {
      // `_configureGameAudioPlayers` تُنادى من الباني حيث لا وجود لمشغلات
      // الأصوات بعد (فهي تُنشأ أثناء اللعب). فإغفال الضبط هنا يعني مشغلاً
      // يُسمع بسمات نظام مختلفة عن أخوته — عطل صوتي لا يظهر في أي فحص آخر.
      final body = tryBlock(
        service,
        'Future<AudioPlayer> _importedGamePlayerFor(',
      )!;
      expect(
        body,
        contains('setAndroidAudioAttributes'),
        reason: 'مشغل صوت يُنشأ بسمات نظام افتراضية',
      );
    });

    test('إعادة تشغيل الملف نفسه تبدأ من أوله', () {
      // `stop()` باقية عن قصد: نقرتان على **الصوت نفسه** يجب أن تعيدا من
      // البداية، لا أن تتراكما نسخة فوق نسخة.
      final body = tryBlock(service, 'Future<void> playImportedGameEffect(')!;
      expect(
        body,
        contains('await player.stop()'),
        reason: 'إعادة تشغيل الملف نفسه لا تبدأ من أوله',
      );
    });

    test('لا إخلاء ولا حذف لمشغل — فالإخلاء يُعيد القطع', () {
      expect(
        RegExp(r'_importedGameEffectPlayers\s*\.\s*(?:remove|clear)\s*\(')
            .hasMatch(service),
        isFalse,
        reason: 'إخلاء المشغلات يعيد العطل من بابه',
      );
    });
  });

  // =========================================================================
  group('٢) بنية الطبقات المُبطَلة لم تبقَ', () {
    test('لا مشغل باسم طبقة', () {
      expect(
        declaresLayerPlayers(service),
        isFalse,
        reason: 'مشغل طبقة باقٍ ⇒ صوتان في الطبقة نفسها يتقاسمانه ويقطعان بعضهما',
      );
    });

    test('ولا قائمة طبقات موحَّدة', () {
      expect(
        RegExp(r'_darkIslandLayerPlayers(?![A-Za-z0-9_])').hasMatch(service),
        isFalse,
        reason: 'قائمة الطبقات باقية — والعقد الجديد لا يحتاجها',
      );
    });
  });

  // =========================================================================
  group('٣) المواضع الخمسة تمرّ على القائمة الموحَّدة', () {
    test('كل موضع من الخمسة يشمل المشغلات ولا يعدّ القديم صراحةً', () {
      for (final entry in sites.entries) {
        expect(
          enumeratesEverywhere(service, entry.value),
          isTrue,
          reason: 'الموضع «${entry.key}» لا يشمل كل المشغلات',
        );
      }
    });

    test('القائمة تُبنى في كل نداء لا مرة واحدة', () {
      expect(
        listIsBuiltPerCall(service),
        isTrue,
        reason: 'قائمة مخزَّنة تُبنى قبل إنشاء مشغلات الأصوات فتبقى ناقصة أبداً',
      );
    });

    test('صوت اختيار الحركة داخل سيطرة شريط صوت اللعبة', () {
      // عطل مستقلّ اكتُشف هنا: كان `_importedGameChoicePlayer` غائباً من
      // `updateGameVolume`، فصوته لا يتأثّر بالشريط مهما حرّكه اللاعب.
      final body = tryBlock(
        service,
        'Future<void> updateGameVolume(int percentage) async',
      )!;
      expect(
        body,
        contains('_importedGameChoicePlayer'),
        reason: 'صوت الاختيار خارج سيطرة شريط صوت اللعبة',
      );
    });

    test('غياب الطبقة يُبقي السلوك القديم للألعاب الأخرى', () {
      // الألعاب المستوردة الأخرى تنادي بلا طبقة. ولو غُيّر مسارها لتأثّرت
      // لعبة سليمة بإصلاح لعبة أخرى.
      expect(
        keepsNullFallback(service),
        isTrue,
        reason: 'لا سقوط إلى المشغل القديم ⇒ تتغيّر الألعاب الأخرى بلا قصد',
      );
    });
  });

  // =========================================================================
  group('٤) إبطال: كل فحص يُثبت أنه يرى العطل', () {
    test('البنية القديمة (ثلاثة مشغلات بالطبقة) يفشل عليها الفحص', () {
      const oldArchitecture = '''
final AudioPlayer _darkIslandCombatPlayer = AudioPlayer();
final AudioPlayer _darkIslandAlertPlayer = AudioPlayer();
final AudioPlayer _darkIslandUiPlayer = AudioPlayer();
final List<AudioPlayer> _darkIslandLayerPlayers = [];
Future<AudioPlayer> _importedGamePlayerFor(
  String assetPath,
  ImportedGameAudioLayer? layer,
) async {
  if (layer == null) return _importedGameEffectPlayer;
  return _darkIslandLayerPlayers[layer.index];
}
''';
      expect(declaresLayerPlayers(oldArchitecture), isTrue);
      expect(hasPerAssetMap(oldArchitecture), isFalse);
      expect(keysPlayerByAsset(oldArchitecture), isFalse);
    });

    test('خريطة مفتاحها الطبقة يفشل عليها فحص المفتاح', () {
      // أخطر صورة للعطل: **يبدو** أن هناك مشغلاً لكل صوت (خريطة!) لكن المفتاح
      // طبقةٌ ⇒ ثلاثة مفاتيح لسبعين صوتاً ⇒ القطع كما كان بالضبط.
      const layerKeyedMap = '''
final Map<String, AudioPlayer> _importedGameEffectPlayers = {};
Future<AudioPlayer> _importedGamePlayerFor(
  String assetPath,
  ImportedGameAudioLayer? layer,
) async {
  if (layer == null) return _importedGameEffectPlayer;
  final existing = _importedGameEffectPlayers[layer.name];
  if (existing != null) return existing;
  final player = AudioPlayer();
  _importedGameEffectPlayers[layer.name] = player;
  return player;
}
''';
      expect(hasPerAssetMap(layerKeyedMap), isTrue);
      expect(keysPlayerByAsset(layerKeyedMap), isFalse);
    });

    test('قائمة مخزَّنة تُبنى مرة واحدة يفشل عليها فحص «تُبنى في كل نداء»', () {
      const cachedList = '''
final List<AudioPlayer> _importedGameEffectPlayerList = [
  _importedGameEffectPlayer,
];
''';
      expect(listIsBuiltPerCall(cachedList), isFalse);
    });

    test('موضع يعدّ المشغل القديم وحده يفشل عليه فحص الشمول', () {
      const singleSite = '''
Future<void> dispose() async {
  await _importedGameEffectPlayer.dispose();
}
''';
      expect(
        enumeratesEverywhere(singleSite, 'Future<void> dispose() async'),
        isFalse,
      );
    });

    test('القائمة خارج الدالة لا تُنجيها — وهذا هو الضابط السلبيّ للاستخراج', () {
      // هذا هو الفرق بين حارس وحارس مزيّف: قراءةٌ من التوقيع حتى **نهاية
      // الملف** تجد القائمة في الدالة التالية فتُصادق على دالة لا تذكرها.
      const listOnlyLater = '''
Future<void> dispose() async {
  await _importedGameEffectPlayer.dispose();
}
Future<void> later() async {
  for (final player in _importedGameEffectPlayerList) player.stop();
}
''';
      expect(
        enumeratesEverywhere(listOnlyLater, 'Future<void> dispose() async'),
        isFalse,
        reason: 'الفحص يقبل مطابقة خارج الدالة — فهو يشهد للعطل بالسلامة',
      );
    });

    test('وسمات Android الغائبة يفشل عليها فحصها', () {
      const noAttributes = '''
Future<AudioPlayer> _importedGamePlayerFor(
  String assetPath,
  ImportedGameAudioLayer? layer,
) async {
  if (layer == null) return _importedGameEffectPlayer;
  final existing = _importedGameEffectPlayers[assetPath];
  if (existing != null) return existing;
  final player = AudioPlayer();
  _importedGameEffectPlayers[assetPath] = player;
  return player;
}
''';
      expect(keysPlayerByAsset(noAttributes), isTrue);
      expect(
        tryBlock(noAttributes, 'Future<AudioPlayer> _importedGamePlayerFor('),
        isNot(contains('setAndroidAudioAttributes')),
      );
    });
  });

  // =========================================================================
  group('٥) الواقع: الأصوات وأسماؤها', () {
    Set<String> diskAssets() => Directory(audioDir)
        .listSync()
        .whereType<File>()
        .map((f) => f.uri.pathSegments.last)
        .where((n) => n.endsWith('.wav') || n.endsWith('.mp3'))
        .toSet();

    test('كل اسم صوت حرفيّ في اللوحة موجود على القرص', () {
      // اسم مخطئ = **صمت بلا رسالة**: يبدو للاعب «صوتاً لا يعمل» ولا يشتكي
      // أحد، لأن `playImportedGameEffect` تُبتلع أخطاءها (مؤثر اختياري).
      final missing = literalAssets(panel).difference(diskAssets()).toList()
        ..sort();
      expect(
        missing,
        isEmpty,
        reason: 'أسماء بلا ملف على القرص ⇒ صمت لا يُبلَّغ عنه: $missing',
      );
    });

    test('الأسماء المبنية بالتركيب موجودة أيضاً (خطوة الجري والخلفية)', () {
      // **ولا يُعمَّم المسح على ما بعد `}`:** `'runner_step_${surface}_one.wav'`
      // يُنتج الرمز `_one.wav` وليس اسماً لملف — ولو مُسح لظهر «ملف مفقود»
      // كاذب. فالتركيب يُفحص موضعاً موضعاً بقراءة **جدوله** لا قائمةٍ منسوخة.
      final disk = diskAssets();
      expect(
        panel,
        contains('island_ocean_night_background.mp3'),
        reason: 'خلفية الجزيرة لم تعد مطلوبة',
      );
      expect(
        disk,
        contains('island_ocean_night_background.mp3'),
        reason: 'خلفية الجزيرة مطلوبة ولا ملف لها',
      );

      final surfaceBody = tryBlock(
        panel,
        'String _surfaceForRegion(String? region)',
      )!;
      final surfaces = RegExp(r"return '([a-z]+)'")
          .allMatches(surfaceBody)
          .map((m) => m.group(1)!)
          .toSet();
      expect(
        surfaces,
        isNotEmpty,
        reason: 'لم تُقرأ أي قيمة سطح من `_surfaceForRegion` — فحص بلا مدى',
      );
      for (final surface in surfaces) {
        expect(
          disk,
          contains('runner_step_${surface}_one.wav'),
          reason: 'السطح «$surface» بلا ملف صوت',
        );
      }
    });

    test('عدد الأصوات يتجاوز ما تحمله ثلاثة مشغلات بمراتب', () {
      // **المقيس عند كتابة الحارس:** ٤١ اسماً حرفياً في اللوحة، و٤٤ مع أسطح
      // الجري، و**٧٠** ملفاً على القرص. والحدّ الأدنى (٢٠) يحرس **المبدأ** لا
      // الرقم: أي أن العطل لا يمكن أن يُغلق بثلاثة مشغلات ولا بعشرة.
      expect(
        literalAssets(panel).length,
        greaterThanOrEqualTo(20),
        reason: 'عدد الأصوات الحرفية أقلّ من أن يُبرّر مشغلاً لكل ملف',
      );
      expect(
        diskAssets().length,
        greaterThanOrEqualTo(20),
        reason: 'عدد ملفات الصوت على القرص أقلّ من المتوقّع',
      );
    });
  });
}
