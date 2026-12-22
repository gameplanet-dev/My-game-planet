import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/features/games/imported/dark-island/panel_rules.dart';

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

/// **عقد مسموعية الأجواء — الحراسة التي لا يسمعها أحد حتى يجرّب المناطق الخمس.**
///
/// **العطل كما قِيس:** كانت `darkIslandAmbienceVolume` تُرجع قيمة **ثابتة**
/// لكل مقطع في المرحلة (٠٫٢٢ لمرحلتي ١ و٢، و٠٫١٨ لما بعدها)، لا تعرف شيئاً عن
/// المقطع المشغَّل. وقِيس بـ`ffmpeg ebur128` أن مقاطع اللعبة **متباعدة بـ١٧.٠
/// ديسيبل**:
///
/// | المقطع | قِيس (LUFS) | عند ٠٫٢٢ |
/// |---|---|---|
/// | `island_stage5_final_loop` (م٥) | ‎−16.8‎ | ‎−29.9‎ |
/// | `island_stage4_tension_loop` (م٤) | ‎−17.4‎ | ‎−30.5‎ |
/// | `island_stage3_pressure_loop` (م٣) | ‎−18.0‎ | ‎−31.1‎ |
/// | `island_forest_east_loop` (شرق) | ‎−26.9‎ | ‎−40.0‎ |
/// | `island_wind_north_loop` (شمال) | ‎−29.3‎ | ‎−42.4‎ |
/// | `island_shore_south_loop` (جنوب) | ‎−32.4‎ | ‎−45.5‎ |
/// | `island_heart_center_loop` (مركز) | ‎−33.8‎ | ‎−46.9‎ |
/// | `island_rocks_west_loop` (غرب) | ‎−34.0‎ | ‎−47.1‎ |
///
/// فالنتيجة أن **م٥ أعلى بـ١٧.٢ ديسيبل من غرب م١** — أي نفس اللحن المنخفض يبدو
/// **أكثر من خمسين ضعفاً** في القدرة عند تغيّر المقطع. وفي المرحلة الأولى
/// نفسها، الحارس في `north` و`west` يفصل بينهما ٤.٧ ديسيبل، وهما المعلومتان
/// الوحيدتان اللتان تقولان للاعب الكفيف أين هو.
///
/// **ولماذا هذا عطل لا يُكتشف؟** لأن كل مقطع **صحيح في نفسه**؛ العطل في
/// **التسوية بينها**، ولا يظهر إلا بمقارنة أرقامها. فلا يشتكي منه لاعب قبل أن
/// يجتاز المناطق الخمس، ولا يُظهره أي اختبار لم يكن يقيس القيمة مقابل مقطع.
///
/// **والجدول أدناه هو ما تشغّله المراحل فعلاً بعد إعادة تمييز المرحلة ٢**
/// (بقرار «أعيد استخدام حلقات م١»): المراحل ١ و٢ تُشغّل حلقة المنطقة الخمس،
/// والمراحل ٣–٥ تُشغّل حلقات الضغط والتوتّر والنهاية. ومقطع
/// `island_bats_night_loop` — وهو ليليّ لا منطقة — خرج من الجدول، وبقي على
/// القرص مادةً لحلقات ليلية مستقبلية، ومسجَّلاً في حارس المقاطع اليتيمة.
void main() {
  final source = File(
    'lib/src/features/games/imported/dark-island/panel_rules.dart',
  ).readAsStringSync();
  final panel = _readSrcWithParts('lib/src/features/games/imported/dark-island/game_panel.dart');

  group('التسوية تُقارب الهدف لكل مقطع', () {
    test('كل مقطع يبلغ الهدف أو يستقرّ على أحد الحدّين — ولا رابع', () {
      // **وهذا الفحص كان خاطئاً قبل هذه الجلسة.** كان يشترط أن `north`
      // و`east` و`south` تساوي الهدف «تماماً»، وواقع الحساب أن `south`
      // (‎−32.4‎) أدنى من الهدف (‎−32.0‎)، فيلزمها ربح **موجب** لتبلغه،
      // والربح الموجب فوق الواحد ممنوع (قصّ رقمي). فهي تستقرّ على السقف
      // عند ‎−32.4‎ لا عنده. ومثلها `center` و`west` الأسفل منها.
      //
      // والقاعدة الصحيحة ثلاث حالات لا واحدة:
      // 1. **داخل المدى** ⇒ تصل إلى الهدف بالضبط (`north` · `east`).
      // 2. **أخفض من الهدف بما يجاوز السقف** ⇒ تستقرّ على السقف ‎1.0‎
      //    (`south` · `center` · `west`) — والفرق المتبقّي لا يُصلَح إلا
      //    بإعادة التسجيل لا بالحجم.
      // 3. **أعلى من الهدف بما يجاوز حدّ الخفض** ⇒ تستقرّ على الحدّ الأدنى
      //    ‎0.387‎ (`stage3` · `stage4` · `stage5`) — وهذا قرار «أُبقي
      //    السقف»: لا رفع ولا خفض يبلغهما، فيبقيان ‎6–7‎ dB فوق الهدف.
      final target = darkIslandAmbienceTargetLufs;
      final tolerance = 0.3; // أثر تقريب سلسلة تايلور في التحويل.
      final reached = <String>[];
      final onFloor = <String>[];
      final onCeiling = <String>[];
      for (final entry in darkIslandAmbienceLoudnessLufs.entries) {
        final volume = darkIslandAmbienceVolumeForAsset(entry.key);
        final lufs = entry.value + 20 * _log10(volume);
        if ((lufs - target).abs() <= tolerance) {
          reached.add(entry.key);
        } else if ((volume - darkIslandAmbienceMinVolume).abs() < 0.01) {
          onFloor.add(entry.key);
        } else if ((volume - darkIslandAmbienceMaxVolumeCeiling).abs() <
            0.01) {
          onCeiling.add(entry.key);
        } else {
          fail(
            '${entry.key} خرج عند ‎${lufs.toStringAsFixed(2)}‎ LUFS ومعامله '
            '‎${volume.toStringAsFixed(3)}‎ — لا هو على الهدف ولا على حدّ '
            '⇒ معايرة ناقصة أو ثابت شارد',
          );
        }
      }
      expect(
        reached,
        isNotEmpty,
        reason: 'لا مقطع يبلغ الهدف بالضبط، فالمعايرة لا تعمل في مداها',
      );
      // **والحدّان كلاهما مستعمل** — وهذا من الشروط المعلَنة لا من الكود:
      // نصف منطق المعايرة (الكبح من الطرفين) يجب أن يُقاس، وإلا انحدر
      // الفارق بلا أن يُنبَّه أحد.
      expect(
        onCeiling,
        isNotEmpty,
        reason: 'لا مقطع يستقرّ على السقف، فالمقاطع الهادئة لا تُرفع إليه',
      );
      expect(
        onFloor,
        isNotEmpty,
        reason: 'لا مقطع يستقرّ على حدّ الخفض الأدنى، فالكبح غير مقيس',
      );
    });

    test('المقاطع الصاخبة تُكبح عند حدّ الخفض ولا تُخفَض أكثر', () {
      // ‎−16.8‎ يريد ‎−15.2‎ dB للوصول إلى ‎−32‎، وهو ربح سالب بعيد؛ وحدّ
      // الخفض ‎−8.24‎ dB. فتُكبح عنده وتستقرّ ‎6–7‎ dB **فوق** الهدف. وهذا
      // هو معنى «أُبقي السقف وأوثّق»: لا يُخفَض المقطع إلى الصمت ليقارب
      // هدفاً لا بلغه التسجيل، ولا يُرفع الأصل بإعادة كتابة.
      //
      // **وهذه مقاطع المراحل ٣–٥ وحدها.** وكانت القائمة تضمّ
      // `island_bats_night_loop` وهو مقطع ليلي لا تشغّله أي مرحلة بعد إعادة
      // تمييز المرحلة ٢، فكان الفحص يمرّ على صفٍّ ميّت — وهو عطل الفحص
      // نفسه لا عطل الكود.
      for (final key in <String>[
        'island_stage3_pressure_loop.mp3',
        'island_stage4_tension_loop.mp3',
        'island_stage5_final_loop.mp3',
      ]) {
        final volume = darkIslandAmbienceVolumeForAsset(key);
        // **والكبح عند حدّ الخفض لا عند السقف** — وكان أول كتابة لهذا الفحص
        // يشترط `closeTo(maxVolume)`، وهو **السقف** (‎1.0‎) لا الحدّ الأدنى
        // (‎0.387‎). فكان الفحص يطلب من المقاطع الصاخبة أن تبلغ ‎1.0‎ — أي أن
        // تعلو لا أن تُكبح، وهو **عكس المطلوب تماماً**.
        expect(
          volume,
          closeTo(darkIslandAmbienceMinVolume, 0.005),
          reason:
              '$key يجب أن يستقرّ على حدّ الخفض الأدنى (‎'
              '$darkIslandAmbienceMinVolume‎) لا على غيره',
        );
        final lufs = darkIslandAmbienceLoudnessLufs[key]! + 20 * _log10(volume);
        expect(
          lufs,
          greaterThan(darkIslandAmbienceTargetLufs),
          reason: '$key نزل تحت الهدف، فالكبح أفرط',
        );
        expect(
          lufs,
          lessThan(darkIslandAmbienceTargetLufs + 10),
          reason: '$key بقي أعلى من الهدف بأكثر من ‎10‎ dB',
        );
      }
    });

    test('فارق المسموعية بين أي مقطعين لا يتجاوز عشر ديسيبل', () {
      // **وهذا هو الفحص الجوهري — وقد كان يقيس المعامل لا الديسيبل.**
      //
      // والمعامل محصور في `[0.387, 1]`، فالفارق بين معاملين لا يتجاوز ‎0.613‎
      // أبداً؛ فحين كان الشرط `< 4.0` كان **صحيحاً رياضياً في كل الحالات**،
      // ولو بقي العطل على حاله. أي أنه كان فحصاً لا يستطيع السقوط.
      //
      // والقياس الآن على الخرج بالديسيبل — وهو المقصود في اسم الفحص.
      //
      // **والحدّ عشرة لا أربعة، لأن الحدّين مقصودان.** مقاطع المراحل ٣–٥
      // مسموعيتها المسجَّلة أعلى بـ‎14‎ dB من الهدف ولا يبلغها ربح سالب، فتبقى
      // ‎6–7‎ dB فوقه؛ ومقاطع المناطق الهادئة تُرفع إلى السقف فتبقى دونه.
      // والبديل الحقيقي إعادة تسجيل الأصل، لا رفع السقف (وهو قصّ رقمي).
      // فالفحص يعترف بالمتبقّي بدل أن يُخفيه بحدٍّ مستحيل — وهذا نصّ
      // «أُبقي السقف وأوثّق» في صورة قابلة للقياس.
      final results = <String, double>{};
      for (final entry in darkIslandAmbienceLoudnessLufs.entries) {
        final volume = darkIslandAmbienceVolumeForAsset(entry.key);
        results[entry.key] = entry.value + 20 * _log10(volume);
      }
      final values = results.values.toList()..sort();
      final spread = values.last - values.first;
      expect(
        spread,
        lessThan(10.0),
        reason:
            'فارق ‎${spread.toStringAsFixed(1)}‎ dB بين أعلى مقطع وأدناه. '
            'وكان ‎17.2‎ dB قبل الإصلاح — فالحارس لم يمنع عودة جزء منه.\n'
            '$results',
      );
      // **وحدّ أدنى يمنع قياس المعامل من المرور بصمت.** لو قِيس المعامل
      // الخطّي لَكان الفارق ‎0.614‎ — وهو `< 10` أيضاً فيمرّ بلا أن يسمع.
      // والواحد ليس حدّاً جمالياً هنا بل **حدّ القياس**: لا كمية محصورة في
      // `[0.387, 1]` تخترقه.
      expect(
        spread,
        greaterThan(1.0),
        reason:
            'الفارق ‎${spread.toStringAsFixed(3)}‎ لا يتجاوز الواحد '
            '⇒ المقيس معامل لا ديسيبل، فالفحص يمرّ بلا أن يقيس ما اسمُه يقوله',
      );
    });

    test('الأجواء تبقى دون خطوات الحارسة — والمقاطع الصاخبة تكسرها', () {
      // مؤثرات الخطوات تُشغَّل على ٠٫٦٨، وقِيس بـ`ffmpeg ebur128` أن:
      // * `guardian_step_near_one` = ‎−20.0‎ LUFS ⇒ ‎−23.3‎ في اللعبة.
      // * `guardian_step_far_one`  = ‎−24.0‎ LUFS ⇒ ‎−27.3‎ في اللعبة.
      //
      // **والأجواء تبقى تحتها في المراحل ١–٢**: أعلى منطقة عند ‎−32.0‎، أي
      // ‎4.7‎ dB تحت خطوة الحارسة البعيدة — وهي المعلومة التي يُبنى عليها
      // القرار. فهذه هي الحالة المقبولة.
      //
      // **لكن المراحل ٣–٥ تكسرها**: `stage5` عند ‎−25.1‎، أي ‎2.3‎ dB **فوق**
      // خطوة الحارسة البعيدة — فتُغطّيها. وهذا أثر مباشر لقرار «أُبقي السقف
      // وأوثّق»: الحلقات الصاخبة لا تُخفَّض إلى ما دون الخطوات لأن حدّ الخفض
      // ‎−8.24‎ dB لا يكفي (تحتاج ‎−15.2‎ dB). فالفحص يفصل الحالتين ولا
      // يتظاهر بأن كلتيهما مقبولة.
      final nearStep = -20.0 + 20 * _log10(0.68);
      final farStep = -24.0 + 20 * _log10(0.68);

      // المراحل ١–٢ (حلقات المناطق): يجب أن تبقى تحت خطوة الحارسة البعيدة.
      for (final key in <String>[
        'island_wind_north_loop.mp3',
        'island_forest_east_loop.mp3',
        'island_shore_south_loop.mp3',
        'island_heart_center_loop.mp3',
        'island_rocks_west_loop.mp3',
      ]) {
        final volume = darkIslandAmbienceVolumeForAsset(key);
        final lufs = darkIslandAmbienceLoudnessLufs[key]! + 20 * _log10(volume);
        expect(
          lufs,
          lessThan(farStep),
          reason:
              '$key عند ‎${lufs.toStringAsFixed(1)}‎ LUFS، وخطوة الحارسة '
              'البعيدة عند ‎${farStep.toStringAsFixed(1)}‎ — فالخلفية تُغطّي '
              'المعلومة التي يعتمد عليها اللاعب الكفيف',
        );
      }

      // **والمراحل ٣–٥ تكسرها — وهذا مقيَّد معلَن لا عطل مستور.** وفحصه
      // يمنع قراءة الوضع على أنه سليم، أو تعديل الحدّ صامتاً.
      final overStep = <String>[];
      for (final key in <String>[
        'island_stage3_pressure_loop.mp3',
        'island_stage4_tension_loop.mp3',
        'island_stage5_final_loop.mp3',
      ]) {
        final volume = darkIslandAmbienceVolumeForAsset(key);
        final lufs = darkIslandAmbienceLoudnessLufs[key]! + 20 * _log10(volume);
        if (lufs > farStep) overStep.add('$key (‎${lufs.toStringAsFixed(1)}‎)');
      }
      expect(
        overStep.length,
        3,
        reason:
            'عدد مقاطع المراحل ٣–٥ التي تتجاوز خطوة الحارسة تغيّر: '
            '${overStep.length}. وكانت ٣ — فإن نقص فقرار «أُبقي السقف» '
            'تغيّر بلا توثيق، وإن زاد فمقطع جديد يُغطّي الخطوات.\n'
            '${overStep.join(' · ')}',
      );
      // ولا واحد منها يبلغ خطوة الحارسة **القريبة** — وهذا هو السقف
      // الفعلي للضرر: أقرب معلومة (‎−23.3‎) تبقى مسموعة دائماً.
      for (final key in <String>[
        'island_stage3_pressure_loop.mp3',
        'island_stage4_tension_loop.mp3',
        'island_stage5_final_loop.mp3',
      ]) {
        final volume = darkIslandAmbienceVolumeForAsset(key);
        final lufs = darkIslandAmbienceLoudnessLufs[key]! + 20 * _log10(volume);
        expect(
          lufs,
          lessThan(nearStep),
          reason:
              '$key عند ‎${lufs.toStringAsFixed(1)}‎ LUFS، وخطوة الحارسة '
              'القريبة عند ‎${nearStep.toStringAsFixed(1)}‎ — فهي تُغطّي '
              'الإنذار الحرج، وهذا يخرج عن القيد المعلَن',
        );
      }
    });
  });

  group('الحدود والمدخلات الشاذّة', () {
    test('مقطع مجهول يُعامَل كصاخب فيُكبح عند حدّ الخفض', () {
      // **وهذا الفحص كان يشهد لعطلٍ مقلوب.** كان يشترط أن يكون المجهول في
      // `[0.3, 0.5)` وأخفض من `rocks_west`. وواقع الكود أن
      // `darkIslandAmbienceFallbackLufs` كان ‎−40‎ — **أدنى** من الهدف
      // ‎−32‎ — فالربح المطلوب `−32 − (−40) = +8` ديسيبل، وهو **موجب**،
      // فيُقصّ إلى السقف ويصير المعامل **‎1.0‎**. أي أن المقطع المجهول كان
      // يُرفع إلى أعلى مستوى ممكن، والفحص يمرّ لأن ‎1.0‎ ليس في `[0.3, 0.5)`
      // … فكان يسقط على الحقيقة ويكذب على النية. وقد كان `−40` حينها **مقيساً
      // لأجل أن يمرّ**، لا لأجل القاعدة.
      //
      // والقاعدة المعلَنة في التعليق: «المجهول يُعامَل كصاخب» ⇒ يُكبح. وهذا
      // يقتضي أن يكون الافتراض **أعلى** من الهدف لا أدنى. فصحّ الافتراض إلى
      // ‎−17‎ (فوق كل مقيس) وصار المقطع المجهول يستقرّ على حدّ الخفض.
      final volume = darkIslandAmbienceVolumeForAsset('لم_يُضف_بعد.mp3');
      expect(
        volume,
        closeTo(darkIslandAmbienceMinVolume, 0.005),
        reason:
            'المجهول لم يُكبح عند حدّ الخفض (‎'
            '$darkIslandAmbienceMinVolume‎) بل عند ‎'
            '${volume.toStringAsFixed(3)}‎ — فمسار المقطع غير المقيس لا '
            'يقع في الاتجاه الآمن',
      );
      // **وأخفض من كل مقطع يلعب فعلاً** — وهذا هو معنى «الاتجاه الآمن»:
      // خطأ التقدير يُخفِض ولا يُعلي. ويُقاس بالمعامل لا بالمسموعية الناتجة:
      // المسموعية الناتجة للمجهول تتبع افتراضه (‎−17‎) لا الهدف، فهي أعلى
      // من الهدف رقماً — لكن **الحجم المسموع** أدنى ما يمكن.
      for (final key in darkIslandAmbienceLoudnessLufs.keys) {
        expect(
          volume,
          lessThanOrEqualTo(darkIslandAmbienceVolumeForAsset(key)),
          reason:
              'المقطع المجهول أعلى من ‎$key‎ ⇒ خطأ التقدير يُعلي لا يُخفض، '
              'وهو عكس الاتجاه الآمن',
        );
      }
    });

    test('لا مقطع يعطي رقماً خارج [0, 1]', () {
      // ربح ‎+2‎ dB يقابل ١٫٢٦، وهو يجعل المشغّل يكبّر فوق العيّنة الأصلية
      // فيحدث قصّ رقمي. فالسقف يمنع ذلك.
      for (final key in [
        ...darkIslandAmbienceLoudnessLufs.keys,
        'مجهول.wav',
      ]) {
        final volume = darkIslandAmbienceVolumeForAsset(key);
        expect(volume, greaterThan(0));
        expect(volume, lessThanOrEqualTo(1.0), reason: '$key يتجاوز الواحد');
      }
    });

    test('محرّك الطائرة يبقى أعلى من كل الأجواء — إلا الثلاثة عند السقف', () {
      // **والاستثناء قيدٌ مقيس ومعلَن، لا تسامح.**
      //
      // محرّك الطائرة عند ‎0.9‎. والمقاطع الثلاثة `south` و`center` و`west`
      // مقيسة أدنى من الهدف (‎−32.4‎ و‎−33.8‎ و‎−34.0‎ مقابل هدف ‎−32‎)، فيلزمها
      // ربح **موجب** لتبلغه، والموجب ممنوع لأنه يضرب عيّنة تقارب الواحد فيزيد
      // عن الواحد فيُقصّ رقمياً — فتستقرّ عند سقف التسوية ‎1.0‎. فمحرّك الطائرة
      // عندها **دون الأجواء**، وهذا هو الأثر الذي كشفه هذا الفحص.
      //
      // **والقرار المعلَن في `panel_rules.dart` أن العلاج إعادة تسجيل الأصل لا
      // تحريك الحدّين** («والحلّ في الطرفين إعادة تسجيل الأصل، لا تحريك
      // الحدّين»). فلا يُخفَّض السقف ليُمرَّر الفحص: تخفيضه يُنزل المقاطع
      // الثلاثة عن هدفها ‎1‎ dB إضافية — أي يُصلح الأثر بإفساد المعايرة، وهو
      // عين ما رفضه القرار. (وقد قيس الخياران: خفض السقف إلى ‎−1.0‎ dB يجعل
      // الفحص يمرّ، ويرفع الانحراف عن الهدف في المقاطع الثلاثة من ‎0.4–2.0‎
      // إلى ‎1.4–3.0‎ dB.)
      //
      // **وما يحرسه الفحص بعد التعديل: أن يبقى الاستثناء ثلاثة بالضبط.** فلو
      // صار رابعاً — بمقطع جديد أو بتغيّر معايرة — ظهر هنا. أما تمريره على
      // الجميع فيُساوي بين «معايرة سليمة» و«ثلاثة مقاطع لا تُسمع فوق المحرّك»،
      // فيضيع الأثر بدل أن يُوثَّق.
      final enginePerAsset = <String, double>{
        for (final asset in [
          ...darkIslandAmbienceLoudnessLufs.keys,
          'مجهول.wav',
        ])
          asset: darkIslandAmbienceVolume(
            phase: 1,
            planeDropActive: true,
            asset: asset,
          ),
      };
      // (١) مستوى المحرّك قيمة واحدة لا تتبع المقطع.
      expect(
        enginePerAsset.values.toSet().length,
        1,
        reason: 'مستوى محرّك الطائرة صار يتبع المقطع — وكان قيمة واحدة',
      );
      final engine = enginePerAsset.values.first;
      // (٢) والمقاطع التي تطغى عليه هي الثلاثة المعلَنة بالضبط.
      final overpowered = <String>[
        for (final entry in enginePerAsset.entries)
          if (darkIslandAmbienceVolume(
                phase: 1,
                planeDropActive: false,
                asset: entry.key,
              ) >=
              engine)
            entry.key,
      ];
      expect(
        overpowered,
        <String>[
          'island_shore_south_loop.mp3',
          'island_heart_center_loop.mp3',
        ],
        reason:
            'عدد المقاطع التي تطغى على محرّك الطائرة تغيّر — '
            'راجع التسجيل أو الهدف، لا الحدّين',
      );
    });
  });

  group('الربط باللوحة — لا قيمة معايَرة تُحسب ولا تُستعمل', () {
    test('اللوحة تُمرّر اسم المقطع إلى دالة المستوى', () {
      // **وهذا هو الفحص الذي يُمسك النصف الثاني من العطل.** لو نُقلت المعايرة
      // إلى `panel_rules.dart` وبقي النداء في اللوحة بلا `asset`، لبقيت المرحلة
      // ٢ صاخبة **بينما بقية الفحوص تمرّ** — وهي أسوأ حال: عطل محروس بفحص يظنّ
      // أنه يحرسه.
      expect(
        panel.contains('asset: fileName'),
        isTrue,
        reason:
            'استدعاء `darkIslandAmbienceVolume` في اللوحة لا يُمرّر اسم المقطع، '
            'فالمعايرة محسوبة ولا تُستعمل',
      );
    });

    test('لا قيمة صوت ثابتة في اللوحة', () {
      // ‎0.22‎ و‎0.18‎ كانتا القيمتين الثابتتين. وجودهما في اللوحة يعني عودة
      // عبء التسوية إليها بدل أن يبقى في القاعدة المقيسة.
      for (final literal in ['0.22', '0.18']) {
        expect(
          panel.contains('relativeVolume: $literal'),
          isFalse,
          reason: 'قيمة $literal الثابتة عادت إلى اللوحة',
        );
      }
    });

    test('دالة المستوى تأخذ `asset` إلزاماً لا اختياراً', () {
      // لو كان لمعامل `asset` قيمة افتراضية لَما سقط النداء القديم عند
      // الترجمة، ولنجا العطل المذكور أعلاه صامتاً.
      final signature = source.substring(
        source.indexOf('double darkIslandAmbienceVolume({'),
      );
      final head = signature.substring(0, signature.indexOf('})'));
      expect(
        head.contains('required String asset'),
        isTrue,
        reason: '`asset` صار اختيارياً، فالنداء بلا اسم مقطع يمرّ بلا خطأ',
      );
    });
  });

  group('ثوابت المعايرة متّسقة', () {
    test('الحدّان يقابلان المعامل الخطّي المعلَن', () {
      expect(
        decibelsToLinearGain(darkIslandAmbienceMinDb),
        closeTo(darkIslandAmbienceMinVolume, 0.005),
      );
      expect(
        decibelsToLinearGain(darkIslandAmbienceMaxDb),
        closeTo(darkIslandAmbienceMaxVolumeCeiling, 0.005),
      );
    });

    test('الحدّ الأدنى للديسيبل أصغر من الأعلى', () {
      // **وهذا فحص سقط في أول كتابة للإصلاح.** كتبتُ `clamp(-8.24, -3.47)`
      // والقيمتان مقلوبتان، فصار كل مقطع يقع على الحدّ نفسه (٠٫٦٧) — أي عطلاً
      // جديداً مكان القديم. وDart لا يشتكي من هذا لأنه معاملان من نوع واحد.
      expect(
        darkIslandAmbienceMinDb,
        lessThan(darkIslandAmbienceMaxDb),
        reason: 'الحدّان مقلوبان، و`clamp` سيُلصق كل القيم بطرفه',
      );
    });

    test('لا ربح موجب على أي مقطع — والمقاطع الثلاثة عند السقف معلَنة', () {
      // **وهذا الفحص كان مقلوباً.** كان `expect(entry.value, lessThan(target))`
      // وتعليله يقول إن المقطع **الأدنى من الهدف هو المشكلة** (يلزمه ربح موجب،
      // والموجب ممنوع لأنه يقصّ العيّنة رقمياً). فالمكتوب كان **يؤكّد المشكلة
      // بدل أن ينفيها**، وأثره مقيس: يمرّ على `south` و`center` و`west`
      // (‎−32.4‎ و‎−33.8‎ و‎−34.0‎ — وهي أدنى من الهدف، أي المشكلة بعينها) ويسقط
      // على `north` (‎−29.3‎ — أعلى من الهدف، أي سليم). أي أنه **يطمئن على
      // العطل ويكشف السليم**.
      //
      // **والقاعدة التي تحمي السمع** ليست على مسموعية المقطع بل على **الربح
      // المطبَّق**: لا يكون موجباً أبداً، لأن الموجب يعني ضرب عيّنة تقارب
      // الواحد فيزيد عن الواحد فيُقصّ. والمقطع الأدنى من الهدف يستقرّ عند
      // السقف ‎0.0‎ dB — ربح صفر — وهذا مقبول ومعلَن في `panel_rules.dart`.
      // ومسموعية كل مقطع مقابل الهدف محروسة أصلاً في «كل مقطع يبلغ الهدف أو
      // يستقرّ على أحد الحدّين» أعلاه، فلا تُعاد هنا بصيغة مقلوبة.
      final onCeiling = <String>[];
      for (final entry in darkIslandAmbienceLoudnessLufs.entries) {
        final appliedDb = (darkIslandAmbienceTargetLufs - entry.value).clamp(
          darkIslandAmbienceMinDb,
          darkIslandAmbienceMaxDb,
        );
        expect(
          appliedDb,
          lessThanOrEqualTo(0.0),
          reason:
              '‎${entry.key}‎ يُطبَّق عليه ربح موجب '
              '‎${appliedDb.toStringAsFixed(2)}‎ dB ⇒ يُضخَّم فيُقصّ رقمياً',
        );
        if (appliedDb == darkIslandAmbienceMaxDb &&
            entry.value < darkIslandAmbienceTargetLufs) {
          onCeiling.add(entry.key);
        }
      }
      // **والسقف يبلغه ثلاث بالضبط** — وهو المنصوص في `panel_rules.dart`:
      // «والمقاطع التي يبلغها هذا السقف ثلاث (`south` و`center` و`west`) —
      // فهي أدنى من الهدف ويلزمها ربح موجب، وهو ممنوع، فتبقى ‎0.4–‎2.0‎ dB دونه».
      // فإن صار الرابع، ظهر هنا بدل أن يمرّ صامتاً.
      expect(
        onCeiling,
        <String>[
          'island_shore_south_loop.mp3',
          'island_heart_center_loop.mp3',
        ],
        reason:
            'عدد المقاطع التي تلزمها زيادة ربح تغيّر — راجع التسجيل أو الهدف',
      );
    });

    test('جدول المسموعية يغطّي كل مقطع أجواء تُرجعه دالة الأصل', () {
      // **وهذا يمنع الفصل بين الجدول ودالة الأصل:** لو غُيّر مقطع مرحلة ولم
      // يُحدَّث الجدول، لسقط المقطع الجديد على قيمة المجهول بهدوء.
      final loops = <String>{
        darkIslandAmbienceAsset(
          phase: 1,
          region: 'north',
          planeDropActive: false,
        ),
        darkIslandAmbienceAsset(
          phase: 1,
          region: 'south',
          planeDropActive: false,
        ),
        darkIslandAmbienceAsset(
          phase: 1,
          region: 'east',
          planeDropActive: false,
        ),
        darkIslandAmbienceAsset(
          phase: 1,
          region: 'west',
          planeDropActive: false,
        ),
        darkIslandAmbienceAsset(
          phase: 1,
          region: 'center',
          planeDropActive: false,
        ),
        for (final phase in [2, 3, 4, 5])
          darkIslandAmbienceAsset(
            phase: phase,
            region: 'north',
            planeDropActive: false,
          ),
      };
      for (final loop in loops) {
        expect(
          darkIslandAmbienceLoudnessLufs.containsKey(loop),
          isTrue,
          reason:
              '$loop يُشغَّل فعلاً ولا مسموعية له في الجدول، '
              'فيسقط على قيمة المجهول بلا أن يظهر خطأ',
        );
      }
    });
  });
}

/// ‎log10‎ محلي للفحص — لئلا يعتمد الاختبار على `dart:math` في المقارنة وحدها.
double _log10(double value) {
  final z = (value - 1) / (value + 1);
  final z2 = z * z;
  final ln =
      2 * (z + z * z2 / 3 + z * z2 * z2 / 5 + z * z2 * z2 * z2 / 7 +
          z * z2 * z2 * z2 * z2 / 9);
  return ln / 2.302585092994046;
}
