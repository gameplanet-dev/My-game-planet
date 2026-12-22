#!/usr/bin/env node
// ─────────────────────────────────────────────────────────────────────────────
// إبطال حارس «مشغل واحد لكل صوت» في جزيرة الظلام (ع١٥).
//
// **لماذا هذا الملف؟** لأن حارساً لم يُثبت أنه يرى العطل **شهادةٌ للعطل
// بالسلامة**. وهذا صنف عطل تكرّر في هذا المشروع أكثر من مرة: فحصٌ مرجعُه غائب
// يمرّ بلا قياس، وفحصٌ يقرأ **أول** مطابقة بدل **أقرب** مطابقة يُصادق على بنية
// معطوبة. فالحارس الجديد (`audio_layer_split_contract_test.dart`) يفحص المصدر
// نصّاً — والنصّ يُطاع لكل ما يقال عنه، فلابدّ من زرع العطل في **الملف الحقيقي**
// ورؤية الحارس يفشل، ثم الإرجاع والتحقّق **بالفارق عن الأصل** لا بالطمأنينة.
//
// **ولا يُزرع عطلٌ في نسخة:** يُعدَّل الملف الحقيقي، ثم يُستعاد من نسخة احتياطية
// في `finally` (فلو انهار السكربت في المنتصف لا يبقى المستودع معطوباً).
//
// **وكل زرعة تُطالب بفشل اختبارٍ بعينه**، لا بمجرد «فشل شيء»: وإلا لكانت زرعةٌ
// تُحطّم الملف كلياً «ناجحة» في الإبطال بلا أن تُثبت شيئاً.
//
// الاستعمال:
//     node tool/falsify_audio_per_sound_players.mjs
// ─────────────────────────────────────────────────────────────────────────────

import { execFileSync } from 'node:child_process';
import { createHash } from 'node:crypto';
import { copyFileSync, readFileSync, writeFileSync, unlinkSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const REPO = resolve(fileURLToPath(new URL('..', import.meta.url)));
const SERVICE = 'lib/src/core/audio/audio_feedback_service.dart';
const GUARD =
  'test/imported_games/dark-island/audio_layer_split_contract_test.dart';

const md5 = (text) => createHash('md5').update(text, 'utf8').digest('hex');

// ---------------------------------------------------------------------------
// الزروع: كل واحدة عطلٌ حقيقي يمكن أن يعود، ولكلٍّ اختبارٌ يجب أن يفشل.
// ---------------------------------------------------------------------------
const plants = [
  {
    name: 'المفتاح يعود طبقةً لا ملفاً (القطع داخل الطبقة من بابه)',
    expect: 'المشغل يُختار بمفتاح الملف',
    find: '_importedGameEffectPlayers[assetPath]',
    replace: '_importedGameEffectPlayers[layer.name]',
    occurrences: 2,
  },
  {
    name: 'القائمة تُخزَّن مرة واحدة (فتفوّت مشغلات تُنشأ أثناء اللعب)',
    expect: 'القائمة تُبنى في كل نداء',
    find: [
      '  List<AudioPlayer> get _importedGameEffectPlayerList => [',
      '    _importedGameEffectPlayer,',
      '    ..._importedGameEffectPlayers.values,',
      '  ];',
    ].join('\n'),
    replace: [
      '  final List<AudioPlayer> _importedGameEffectPlayerList = [',
      '    _importedGameEffectPlayer,',
      '  ];',
    ].join('\n'),
    occurrences: 1,
  },
  {
    name: 'موضع واحد ينسى المشغلات (صوت عالق بعد الخروج)',
    expect: 'كل موضع من الخمسة يشمل المشغلات',
    find: '      for (final player in _importedGameEffectPlayerList) player.dispose(),\n',
    replace: '',
    occurrences: 1,
  },
  {
    name: 'تعود بنية الطبقات المُبطَلة (ثلاثة مشغلات)',
    expect: 'لا مشغل باسم طبقة',
    find: '  final Map<String, AudioPlayer> _importedGameEffectPlayers =',
    replace:
      '  final AudioPlayer _darkIslandCombatPlayer = AudioPlayer();\n' +
      '  final Map<String, AudioPlayer> _importedGameEffectPlayers =',
    occurrences: 1,
  },
  {
    name: 'يسقط من لا يمرّر طبقة إلى قائمة الملفات (فتتغيّر بقية الألعاب)',
    expect: 'غياب الطبقة يُبقي السلوك القديم',
    find: 'if (layer == null) return _importedGameEffectPlayer;',
    replace: 'if (layer == null) return _importedGameEffectPlayerList.first;',
    occurrences: 1,
  },
  {
    name: 'إعادة تشغيل الملف نفسه لا تبدأ من أوله',
    expect: 'إعادة تشغيل الملف نفسه',
    find:
      '      await player.stop();\n' +
      '      await player.setLoopMode(LoopMode.off);',
    replace: '      await player.setLoopMode(LoopMode.off);',
    occurrences: 1,
  },
];

// ---------------------------------------------------------------------------

const servicePath = join(REPO, SERVICE);
const original = readFileSync(servicePath, 'utf8');
const originalMd5 = md5(original);
const backupPath = join(tmpdir(), `audio_feedback_service.${originalMd5}.bak`);
copyFileSync(servicePath, backupPath);

// **الملف بنهايات أسطر CRLF** (مقيس)، والزروع متعدّدة الأسطر مكتوبة بـ`\n` —
// فبحثٌ ساذج عنها يُعيد **صفر مطابقة** ويُوقف الإبطال بذريعة «الزرعة لا تصف
// الملف»، وهي في الحقيقة تصفه. فالمطابقة على صورة LF، والكتابة بصورة القرص.
const EOL = original.includes('\r\n') ? '\r\n' : '\n';
const toLf = (text) => text.split('\r\n').join('\n');
const toDisk = (text) => (EOL === '\r\n' ? text.split('\n').join('\r\n') : text);
const sourceLf = toLf(original);
const md5Lf = md5(sourceLf);

/** يُشغّل الحارس ويُعيد مخرجات الطرفية كاملةً (نجح أو فشل). */
function runGuard() {
  try {
    const out = execFileSync(
      'bash',
      ['tool/run_flutter_tests_local.sh', GUARD],
      { cwd: REPO, encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] },
    );
    return { ok: true, output: out };
  } catch (error) {
    return {
      ok: false,
      output: `${error.stdout ?? ''}${error.stderr ?? ''}`,
    };
  }
}

/** أسماء الاختبارات الفاشلة كما يسردها المُشغّل تحت «Failing tests:». */
function failingTests(output) {
  const marker = output.lastIndexOf('Failing tests:');
  if (marker < 0) return [];
  return output
    .slice(marker)
    .split('\n')
    .slice(1)
    .map((line) => line.trim())
    .filter((line) => line.includes(GUARD));
}

let failures = 0;

// (٠) الضابط الموجب: الأصل يجب أن يمرّ — وإلا فالإبطال بلا معنى.
console.log('─'.repeat(78));
console.log('ضابط موجب: الحارس على الملف الأصلي');
console.log('─'.repeat(78));
const baseline = runGuard();
if (!baseline.ok) {
  console.log('✗ الأصل نفسه لا يمرّ — أوقف الإبطال.');
  console.log(baseline.output.slice(-2000));
  process.exitCode = 1;
} else {
  const passed = /\+(\d+)(?:\s|:)/.exec(baseline.output.split('\n').filter((l) => l.includes('All tests passed')).join(''));
  console.log(`✓ الأصل يمرّ (${passed ? passed[1] : '؟'} اختباراً).\n`);

  for (const plant of plants) {
    const count = sourceLf.split(plant.find).length - 1;
    if (count !== plant.occurrences) {
      console.log(`✗ زرعة «${plant.name}»: وُجد ${count} موضعاً والمنتظر ${plant.occurrences}`);
      console.log('  ⇒ الزرعة لا تصف الملف الحقيقي — أوقف.');
      failures += 1;
      continue;
    }

    const mutated = sourceLf.split(plant.find).join(plant.replace);
    if (md5(mutated) === md5Lf) {
      console.log(`✗ زرعة «${plant.name}»: لم تغيّر شيئاً.`);
      failures += 1;
      continue;
    }

    writeFileSync(servicePath, toDisk(mutated), 'utf8');
    let result;
    try {
      result = runGuard();
    } finally {
      writeFileSync(servicePath, original, 'utf8');
    }

    const afterRestore = md5(readFileSync(servicePath, 'utf8'));
    if (afterRestore !== originalMd5) {
      console.log(`✗ الإرجاع فشل بعد «${plant.name}» — أُوقف فوراً.`);
      process.exitCode = 1;
      break;
    }

    if (result.ok) {
      console.log(`✗ «${plant.name}»: الحارس مرّ على عطل مزروع!`);
      failures += 1;
      continue;
    }

    const caught = failingTests(result.output).some((line) =>
      line.includes(plant.expect),
    );
    if (caught) {
      console.log(`✓ «${plant.name}» ⇒ فشل «${plant.expect}»`);
    } else {
      console.log(`✗ «${plant.name}»: فشل شيء ما لكن ليس «${plant.expect}»`);
      console.log(
        failingTests(result.output)
          .map((line) => `    · ${line.split('.dart: ').pop()}`)
          .join('\n'),
      );
      failures += 1;
    }
  }

  // الإرجاع النهائي والتحقّق بالبصمة.
  console.log('\n' + '─'.repeat(78));
  writeFileSync(servicePath, original, 'utf8');
  const finalMd5 = md5(readFileSync(servicePath, 'utf8'));
  console.log(`بصمة الأصل:  ${originalMd5}`);
  console.log(`بصمة الآن:   ${finalMd5}`);
  if (finalMd5 !== originalMd5) {
    console.log('✗ الملف لم يُستعد كما كان!');
    failures += 1;
  } else {
    console.log('✓ الملف مستعاد كما كان (بالبصمة لا بالطمأنينة).');
  }
  console.log(`نسخة احتياطية: ${backupPath}`);
  console.log('─'.repeat(78));
  console.log(
    failures === 0
      ? `كل الزروع (${plants.length}) أُمسك بها — الحارس يرى الأعطال ولا يكذب.`
      : `${failures} إخفاقاً في الإبطال.`,
  );
}

if (failures === 0) {
  try {
    unlinkSync(backupPath);
  } catch {
    // لا يهمّ إن بقي الملف المؤقّت.
  }
}
process.exitCode = failures === 0 ? 0 : 1;
