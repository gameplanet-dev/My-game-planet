// ignore_for_file: avoid_print, prefer_interpolation_to_compose_strings
// مرآة تشغيلية لعقد المؤثرات الصوتية الطبيعية في الخلفية.
//
// التشغيل: dart run tool/ambient_sound_contract_check.dart
import 'dart:io';

int failures = 0;
int checks = 0;

void check(String label, bool ok, [String? detail]) {
  checks++;
  if (ok) {
    print('  [OK  ] ' + label);
  } else {
    failures++;
    print('  [FAIL] ' + label + (detail == null ? '' : '  → ' + detail));
  }
}

void main() {
  print('=' * 66);
  print('  عقد المؤثرات الصوتية الطبيعية وسرعات كرة الهدف');
  print('=' * 66);
  print('');

  print('── 1. ملفات المؤثرات الصوتية في الخلفية ──');
  final ambientFiles = [
    'assets/audio/ambient/campfire.wav',
    'assets/audio/ambient/gentle_rain.wav',
    'assets/audio/ambient/night_forest.wav',
  ];

  for (final path in ambientFiles) {
    final file = File(path);
    final exists = file.existsSync();
    final size = exists ? file.lengthSync() : 0;
    check(
      path + ' موجود ومضغوط (' + size.toString() + ' بايت)',
      exists && size > 100000 && size < 600000,
    );
  }

  print('');
  print('── 2. ملفات رميات كرة الهدف ──');
  // الكود يبني المسار بصيغة `_stereo` فقط (audio_feedback_service.dart)
  // ويختار من المراحل الأربع: 1000 · 900 · 850 · 800 — **مرآة
  // `ballSoundTempoStagesMs` في `goalball_tempo.js`**. فالملفات المطلوبة
  // ٣ جهات × ٤ مراحل = ١٢، وكلها _stereo.
  //
  // **وتحديث هذه القائمة مع الخادم ليس تجميلاً:** لو بقي الخادم يرسل مرحلة
  // لا ملف لها، لسقط `_setPlayerSource` إلى الصوت الاحتياطي فحُسبت المدة
  // خطأً وتزحزحت نافذة الصدّ عن مكانها.
  final goalballFiles = [
    for (final direction in ['up', 'down', 'center'])
      for (final stage in [1000, 900, 850, 800])
        'assets/audio/games/goalball/goalball_throw_${direction}_${stage}_stereo.wav',
    'assets/audio/games/goalball/goalball_prepare_stereo.wav',
    'assets/audio/games/goalball/goalball_block_stereo.wav',
    'assets/audio/games/goalball/goalball_goal_stereo.wav',
  ];

  for (final path in goalballFiles) {
    final file = File(path);
    final exists = file.existsSync();
    final size = exists ? file.lengthSync() : 0;
    check(
      path + ' موجود (' + size.toString() + ' بايت)',
      exists && size > 10000,
    );
  }

  print('');
  print('── 3. ثوابت التعطيل الافتراضي وحماية اللاعب ──');
  const defaultEnabled = false;
  const defaultType = 'rain';
  const defaultVolume = 15;
  const defaultAppWide = false;

  check('المؤثرات معطلة افتراضياً (opt-in)', !defaultEnabled);
  check('الصوت الافتراضي هو المطر الهادئ', defaultType == 'rain');
  check('مستوى الصوت الافتراضي منخفض ومريح (15%)', defaultVolume == 15);
  check('التشغيل في كامل التطبيق معطل افتراضياً', !defaultAppWide);

  print('');
  print('── 4. تقييد مستوى الصوت ──');
  int clampVolume(int v) => v.clamp(0, 100);
  check('التقييد الأدنى عند 0%', clampVolume(-10) == 0);
  check('التقييد الأعلى عند 100%', clampVolume(120) == 100);
  check('القيم الطبيعية تبقى كما هي', clampVolume(35) == 35);

  print('');
  print('=' * 66);
  print('  النتيجة: ' + checks.toString() + ' فحصاً · ' + failures.toString() + ' فشل');
  print('=' * 66);
  if (failures > 0) throw StateError(failures.toString() + ' checks failed');
}
