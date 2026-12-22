#!/usr/bin/env node
// ─────────────────────────────────────────────────────────────────────────────
// إبطال فحص «نافذة نتيجة المباراة وصوتها» (ع١٦).
//
// **لماذا؟** لأن فحصاً لم يُثبت أنه يرى العطل **يشهد للعطل بالسلامة** — وهو
// صنفٌ تكرّر في هذا المشروع: فحصُ **وجود** `Semantics(` و`label:` كان يمرّ على
// الشكل المعطوب، فصار لازماً فحصُ **الشكل**. وهذا الملف يطبّق الدرس نفسه على
// نتيجة المباراة: لا يكفي وجودُ `AppSound.gameWin` — بل **الاقتران بشرط**،
// وإلا سمع الخاسرُ صوتَ الفوز.
//
// **وثلاثة أضلاع تُقاس معاً:**
//   (١) مُخرَج المولّد الحقيقي (لا نصّ القالب — فالنصّ قد يُعاد صياغته).
//   (٢) أعطال مزروعة، كلٌّ منها يجب أن يُمسَك برسالته بعينها.
//   (٣) ضابط سالب: لوحة فارغة يجب أن تُنتج مشاكل (وإلا فالفحص بلا مدى).
//
// الاستعمال:
//     node tool/falsify_match_result_binding.mjs
// ─────────────────────────────────────────────────────────────────────────────

import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

import { matchResultProblems } from './game_import/quality_gate.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const repoRoot = path.resolve(here, '..');

let failures = 0;
function check(label, run) {
  try {
    run();
    console.log(`✓ ${label}`);
  } catch (error) {
    console.log(`✗ ${label}`);
    console.log(`    ${error.message}`);
    failures += 1;
  }
}

/** لوحة سليمة أدنى — تُعدّل في كل زرعة لتُعزل عطلاً واحداً بعينه. */
const healthyPanel = `
class _GamePanelState extends ConsumerState<GamePanel> {
  bool get _isParticipant => true;

  Future<void> _showMatchResult({required bool won, String? detail}) async {
    if (!mounted) return;
    final strings = AppStrings.of(context);
    final title = strings.text(won ? 'مبروك الفوز' : 'حظ موفق في المرة القادمة');
    final sound = _isParticipant
        ? (won ? AppSound.gameWin : AppSound.gameLoss)
        : AppSound.gameStopped;
    unawaited(ref.read(audioFeedbackProvider).play(sound));
    Accessibility.announce(context, title);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: detail == null ? null : Text(detail),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(strings.text('إغلاق')),
          ),
        ],
      ),
    );
  }

  void _onEvent(Map<String, dynamic> payload) {
    final data = payload['data'] as Map;
    unawaited(
      _showMatchResult(won: data['winnerId'] == widget.currentUserId),
    );
  }
}
`;

// ── (٠) ضابط موجب وضابط سالب على الفحص نفسه ──────────────────────────────
console.log('٠) الفحص نفسه:');

check('لوحة سليمة ⇒ صفر مشاكل', () => {
  const problems = matchResultProblems(healthyPanel);
  if (problems.length) throw new Error(problems.join(' | '));
});

check('لوحة فارغة ⇒ مشاكل (وإلا فالفحص بلا مدى)', () => {
  const problems = matchResultProblems('');
  if (problems.length === 0) throw new Error('فحص فارغ مرّ على لوحة فارغة');
});

// **وضابط انحدار على خطأ وقعتُ فيه وقِستُه — لا على عطل تخيّلته.**
// كان الفحص يبحث عن عنوان النتيجة في **النصّ الخام**، فيجده في **شرح الملف**
// الذي يسمّي المفتاح **قبل أول دالة**، فيقفز الموضع فوق كل تعريف ويُرجع
// `null` ⇒ **إنذار كاذب على مثال مرجعيّ سليم** («يعرض عنوان النتيجة خارج أي
// دالة» على دالة موجودة تماماً). والدرس أنّ **الشرح يعدّ دليلاً** إن لم
// يُشطب — وهو نفس صنف العطل الذي بُني هذا الملف لملاحقته.
// والضابط يثبّت أنّ شرحاً يسمّي العنوان قبل الدالة **لا يُنتج مشكلة**.
check('شرح يسمّي عنوان النتيجة قبل أول دالة ⇒ لا إنذار كاذب', () => {
  const withDocComment =
    "/// **وعنوانا نتيجة المباراة استثناءٌ مقصود:** `'مبروك الفوز'` و\n" +
    "/// `'حظ موفق في المرة القادمة'` مفتاحان في مترجمات التطبيق.\n" +
    healthyPanel;
  const problems = matchResultProblems(withDocComment);
  if (problems.length) {
    throw new Error(`إنذار كاذب على لوحة سليمة: ${problems.join(' | ')}`);
  }
});

// ── (١) الزروع: كل عطل يُمسَك برسالته بعينه ──────────────────────────────
console.log('\n١) الزروع:');

const plants = [
  {
    label: 'لا صوتَي نظام إطلاقاً',
    expect: 'لا يربط نتيجة المباراة بصوتَي النظام',
    mutate: (text) =>
      text
        .replace('AppSound.gameWin : AppSound.gameLoss', 'AppSound.gameStarted : AppSound.gameStarted')
        .replace(/: AppSound\.gameStopped/g, ': AppSound.gameStarted'),
  },
  {
    label: 'صوت الفوز وحده (الخاسر يسمع الفوز)',
    expect: 'لا يربط نتيجة المباراة بصوتَي النظام',
    mutate: (text) => text.replace('won ? AppSound.gameWin : AppSound.gameLoss', 'AppSound.gameWin'),
  },
  {
    label: 'الصوتان متتاليان بلا شرط بينهما',
    expect: 'بلا شرط بينهما',
    mutate: (text) =>
      text.replace(
        'won ? AppSound.gameWin : AppSound.gameLoss',
        'AppSound.gameWin, AppSound.gameLoss',
      ),
  },
  {
    label: 'بلا عنوان نظام (نصّ مخترع)',
    expect: 'لا يعرض عنوان النظام',
    mutate: (text) =>
      text.replace("won ? 'مبروك الفوز' : 'حظ موفق في المرة القادمة'", "'انتهت المباراة'"),
  },
  {
    label: 'الحكم ثابت لا من هوية اللاعب',
    expect: 'لا يشتقّ الفوز/الخسارة',
    mutate: (text) => text.replace("data['winnerId'] == widget.currentUserId", 'true'),
  },
  {
    label: 'دالة النتيجة كود ميت (لا تُنادى)',
    expect: 'لا تُنادى',
    mutate: (text) =>
      text.replace(
        "unawaited(\n      _showMatchResult(won: data['winnerId'] == widget.currentUserId),\n    );",
        'setState(() {});',
      ),
  },
  {
    // **وإلا ففرع «خارج أي دالة» كود ميت في الفحص نفسه** — وفحصٌ بفرع لا
    // يُقاس عليه قطّ **يشهد للعطل بالسلامة**. والزرعة تُزيل **تعريف** الدالة
    // وتبقي نداءها، فيصير نداء صوت الفوز بلا تعريف يسبقه.
    label: 'صوت النتيجة بلا تعريف دالة يسبقه',
    expect: 'خارج دالة معلَنة',
    mutate: (text) =>
      text.replace(
        '  Future<void> _showMatchResult({required bool won, String? detail}) async {\n',
        '',
      ),
  },
];

for (const plant of plants) {
  check(`«${plant.label}» ⇒ يُمسَك`, () => {
    const mutated = plant.mutate(healthyPanel);
    if (mutated === healthyPanel) {
      throw new Error('الزرعة لم تغيّر شيئاً — لا تصف اللوحة');
    }
    const problems = matchResultProblems(mutated);
    if (!problems.some((p) => p.includes(plant.expect))) {
      throw new Error(`لم تُمسَك: ${problems.join(' | ') || 'صفر مشاكل'}`);
    }
  });
}

// ── (٢) مُخرَج المولّد الحقيقي، واللوحة الحقيقية ─────────────────────────
console.log('\n٢) الواقع:');

// **والقالب المولَّد يُكتب في مجلد مؤقّت خارج المستودع، لا في `tool/`.**
// والسبب مقيس: كتابتُه في المستودع كانت تُلزم الملف بحذف شجرة كاملة في
// `finally`، وحارس الحذف الجماعي في هذه البيئة يرفض الحذف بعد تجاوز حدّ
// الحذف في الجولة ⇒ **الإبطال يسقط في تنظيفه لا في فحصه**، ويترك شجرة
// مولَّدة تُوسّخ `git status`. والمجلد المؤقّت يحلّ الأمرين: لا شيء يُوسّخ
// المستودع أصلاً، والتنظيف **أفضل جهد** لا يُسقط الفحص إن مُنع.
const probeBase = process.env.TEMP ?? process.env.TMPDIR ?? '/tmp';
const probeRoot = fs.mkdtempSync(path.join(probeBase, 'gp-match-result-probe-'));
const probeId = 'matchresultprobe';
try {
  execFileSync(
    process.execPath,
    [
      path.join(here, 'create_game_package_template.mjs'),
      '--id', probeId,
      '--room-type', probeId,
      '--directory', probeRoot,
    ],
    { cwd: repoRoot, stdio: 'pipe' },
  );
  const generated = fs.readFileSync(
    path.join(probeRoot, probeId, 'flutter', 'game_panel.dart'),
    'utf8',
  );
  check('لوحة المولّد تربط نتيجة المباراة بنافذة النظام وصوتها', () => {
    const problems = matchResultProblems(generated);
    if (problems.length) throw new Error(problems.join(' | '));
  });
  check('الفحص يرى مخرَج المولّد فعلاً (اللوحة المولَّدة غير فارغة)', () => {
    if (!generated.includes('class GamePanel')) throw new Error('لم تُقرأ لوحة مولَّدة');
    if (!generated.includes('_showMatchResult')) throw new Error('اللوحة المولَّدة بلا دالة نتيجة');
  });
} finally {
  try {
    fs.rmSync(probeRoot, { recursive: true, force: true });
  } catch {
    console.log(`   (تنبيه: تعذّر حذف المجلد المؤقّت ${probeRoot} — لا يمسّ نتيجة الفحص)`);
  }
}

check('لوحة جزيرة الظلام الحقيقية تربط نتيجة المباراة كذلك', () => {
  const panel = fs.readFileSync(
    path.join(
      repoRoot,
      'lib/src/features/games/imported/dark-island/game_panel.dart',
    ),
    'utf8',
  );
  const problems = matchResultProblems(panel);
  if (problems.length) throw new Error(problems.join(' | '));
});

// ── (٣) إبطال حارس Dart نفسه — الزرع في اللوحة الحقيقية ─────────────────
// **ولماذا هذا القسم؟** لأن `tool/falsify_*.mjs` تُشغَّل **يدوياً**، ولا يوجد في
// المستودع سير CI يشغّلها (لا `.github/workflows`). فالحارس الذي يعمل فعلاً في
// كل تشغيل هو اختبار Dart في `test/`. وإذا لم يُبطَل هو أيضاً بقي الحرسان:
// واحدٌ يُقاس فعلاً وواحدٌ يُظنّ أنه يُقاس — وهو أسوأ من حارس واحد صادق.
console.log('\n٣) إبطال حارس Dart (زرع في اللوحة الحقيقية):');

const panelPath = path.join(
  repoRoot,
  'lib/src/features/games/imported/dark-island/game_panel.dart',
);
const guardTest =
  'test/imported_games/dark-island/match_lifecycle_contract_test.dart';
const panelOriginal = fs.readFileSync(panelPath, 'utf8');
const panelEol = panelOriginal.includes('\r\n') ? '\r\n' : '\n';
const panelLf = panelOriginal.split('\r\n').join('\n');

function runDartGuard() {
  try {
    const out = execFileSync('bash', ['tool/run_flutter_tests_local.sh', guardTest], {
      cwd: repoRoot,
      encoding: 'utf8',
      stdio: ['ignore', 'pipe', 'pipe'],
    });
    return { ok: true, output: out };
  } catch (error) {
    return { ok: false, output: `${error.stdout ?? ''}${error.stderr ?? ''}` };
  }
}

const dartPlants = [
  {
    label: 'نداء دالة النتيجة أُزيل (كود ميت)',
    expect: 'الدالة تُنادى',
    find: [
      "    if (event.name == 'match_won') {",
      '      unawaited(',
      '        _showMatchResult(',
      "          won: event.data['winnerId'] == widget.currentUserId,",
      '        ),',
      '      );',
      '    }',
    ].join('\n'),
    replace: '    // أُزيل النداء عمداً للإبطال.',
  },
  {
    label: 'الصوت بلا شرط (الخاسر يسمع صوت الفوز)',
    expect: 'الصوتان مقترنان بشرط واحد',
    find: 'won ? AppSound.gameWin : AppSound.gameLoss,',
    replace: 'AppSound.gameWin,',
  },
];

const baselineDart = runDartGuard();
if (!baselineDart.ok) {
  console.log('✗ حارس Dart لا يمرّ على الأصل — أوقف الإبطال.');
  failures += 1;
} else {
  for (const plant of dartPlants) {
    const count = panelLf.split(plant.find).length - 1;
    if (count !== 1) {
      console.log(`✗ «${plant.label}»: وُجد ${count} موضعاً والمنتظر ١`);
      console.log('  ⇒ الزرعة لا تصف اللوحة الحقيقية — أوقف.');
      failures += 1;
      continue;
    }
    const mutated = panelLf.split(plant.find).join(plant.replace);
    fs.writeFileSync(
      panelPath,
      panelEol === '\r\n' ? mutated.split('\n').join('\r\n') : mutated,
      'utf8',
    );
    let result;
    try {
      result = runDartGuard();
    } finally {
      fs.writeFileSync(panelPath, panelOriginal, 'utf8');
    }
    if (fs.readFileSync(panelPath, 'utf8') !== panelOriginal) {
      console.log(`✗ الإرجاع فشل بعد «${plant.label}» — أُوقف فوراً.`);
      failures += 1;
      break;
    }
    if (result.ok) {
      console.log(`✗ «${plant.label}»: حارس Dart مرّ على عطل مزروع!`);
      failures += 1;
      continue;
    }
    const caught = result.output
      .slice(result.output.lastIndexOf('Failing tests:'))
      .includes(plant.expect);
    if (caught) {
      console.log(`✓ «${plant.label}» ⇒ فشل «${plant.expect}»`);
    } else {
      console.log(`✗ «${plant.label}»: فشل شيء ما لكن ليس «${plant.expect}»`);
      failures += 1;
    }
  }
  console.log('  (اللوحة مستعادة كما كانت: تحقّق بالمطابقة الحرفية)');
}

console.log('');
if (failures > 0) {
  console.log(`فشل ${failures} فحصاً.`);
  process.exit(1);
}
console.log('كل الفحوص نجحت.');
