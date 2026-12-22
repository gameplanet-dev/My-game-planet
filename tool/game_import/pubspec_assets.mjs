/**
 * تسجيل أصول صوت الألعاب في `pubspec.yaml`.
 *
 * ## العطل الذي يمنعه هذا الملف
 *
 * Flutter **لا يُدرج المجلدات الفرعية** عند تسجيل مجلد أصول. الدليل من مصدر
 * `flutter_tools` نفسه (`lib/src/asset.dart`):
 *
 * ```dart
 * final Iterable<FileSystemEntity> entities =
 *     _fileSystem.directory(directoryPath).listSync();   // بلا recursive
 * final Iterable<File> files = entities.whereType<File>(); // والمجلدات تُسقَط
 * ```
 *
 * فسطر `- assets/audio/games/` يُدرج **الملفات المباشرة فيه فقط** — ولا شيء
 * منها أصوات لعبة، بل `.gitkeep`. ولذلك كان في `pubspec.yaml` سطر صريح لكل
 * لعبة (`assets/audio/games/rock-paper-scissors/` · `goalball/` ·
 * `ninety_nine/`).
 *
 * والمستورد كان ينسخ أصوات اللعبة إلى `assets/audio/games/<id>/` ثم يسجّل
 * **الأب وحده**. النتيجة: الملفات موجودة على القرص، والمعاينة في الـmanifest
 * تذكرها، وكل طبقة تعمل — **والناقص حلقة الحَزم**، فلا شيء يشكو حتى تُشغّل
 * اللعبة صوتها في الإصدار فيفشل تحميل الأصل.
 *
 * فالدرس: «المجلد مسجَّل» ليست عبارة واحدة. سجّل **المجلد الذي فيه الملفات**.
 */

const importedAudioAssetDirectory = 'assets/audio/games/';

/** مجلد أصوات لعبة بعينها — وهو الذي يجب تسجيله فعلًا. */
export function gameAudioAssetDirectory(id) {
  return `${importedAudioAssetDirectory}${id}/`;
}

function normalizedLines(pubspecText) {
  return pubspecText.replaceAll('\r\n', '\n').split('\n');
}

/**
 * يُدرج سطر `- <entryPath>` داخل `flutter.assets` إن لم يكن موجودًا.
 *
 * ويدعم الأشكال الثلاثة التي قد يكتبها إنسان: قائمة أسطر، وقائمة inline
 * (`assets: [a, b]`)، وسطر واحد بقيمة واحدة. والـCRLF يُحفظ كما كان.
 */
function ensureAssetEntry(pubspecText, entryPath) {
  const hadCrLf = pubspecText.includes('\r\n');
  const lines = normalizedLines(pubspecText);
  const entryLine = `    - ${entryPath}`;
  const isEntry = (line) => line.trim() === `- ${entryPath}`;

  const matches = lines.filter(isEntry).length;
  if (matches > 1) {
    throw new Error(`pubspec.yaml يحتوي تسجيلًا مكررًا لمجلد ${entryPath}.`);
  }
  if (matches === 1) return pubspecText;

  const finish = (result) =>
    hadCrLf ? result.replaceAll('\n', '\r\n') : result;

  const flutterIndex = lines.findIndex((line) => line.trim() === 'flutter:');
  if (flutterIndex < 0) {
    throw new Error('تعذر تسجيل أصول الألعاب: قسم flutter غير موجود في pubspec.yaml.');
  }
  const assetsIndex = lines.findIndex(
    (line, index) => index > flutterIndex && line.trim().startsWith('assets:'),
  );
  if (assetsIndex < 0) {
    throw new Error('تعذر تسجيل أصول الألعاب: قسم flutter.assets غير موجود في pubspec.yaml.');
  }

  const assetsLine = lines[assetsIndex];
  // الشكل inline: `assets: [a, b]`
  if (assetsLine.includes('[') && assetsLine.includes(']')) {
    if (assetsLine.includes(entryPath)) return pubspecText;
    lines[assetsIndex] = /\[\s*\]/.test(assetsLine)
      ? assetsLine.replace(/\[\s*\]/, `[${entryPath}]`)
      : assetsLine.replace(']', `, ${entryPath}]`);
    return finish(lines.join('\n'));
  }
  // `assets: - assets/...` على سطر واحد (نادر)
  if (assetsLine.trim() !== 'assets:' && assetsLine.includes('-')) {
    if (assetsLine.includes(entryPath)) return pubspecText;
    lines.splice(assetsIndex + 1, 0, entryLine);
    return finish(lines.join('\n'));
  }

  // **بعد آخر سطر أصل مباشرةً، لا بعد الفراغ الذي يليه.**
  // والمسح هنا يقبل الفراغات داخل الكتلة (قد يفصل إنسان بين مجموعتين) لكنه
  // يُدرج عند آخر سطر `- `، وإلا انفصل السطر الجديد عن قائمته وبدا لكتلة
  // التعليقات التالية. وYAML يقبله، لكنه هشّ: أي تعليق أو مفتاح يُضاف في
  // الفراغ يقطع القائمة.
  let lastAssetIndex = assetsIndex;
  for (let i = assetsIndex + 1; i < lines.length; i += 1) {
    const line = lines[i];
    if (line.startsWith('    - ')) {
      lastAssetIndex = i;
      continue;
    }
    if (line.startsWith('    #') || line.trim() === '') continue;
    break;
  }
  lines.splice(lastAssetIndex + 1, 0, entryLine);
  return finish(lines.join('\n'));
}

/** هل سُجّل مجلد أصوات هذه اللعبة **بعينه**؟ */
export function hasImportedGameAudioAssetDirectory(pubspecText, id) {
  if (!id) return false;
  return normalizedLines(pubspecText).some(
    (line) => line.trim() === `- ${gameAudioAssetDirectory(id)}`,
  );
}

/**
 * يضمن تسجيل مجلد الألعاب العام **ومجلد اللعبة نفسها**.
 *
 * والثاني هو المهم: الأول يُدرج `.gitkeep` وحده، والثاني هو الذي يحزم أصوات
 * اللعبة فعلًا. وتمرير `id` ليس اختياريًا في المسار الحقيقي — تمريره فارغًا
 * يعيد العطل الصامت الذي وُجد هذا الملف لمنعه.
 */
export function ensureImportedGameAudioAssetDirectory(pubspecText, id) {
  if (!id) {
    throw new Error(
      'تسجيل أصوات اللعبة يحتاج معرّفها: `- assets/audio/games/` وحده لا ' +
        'يُدرج مجلدات فرعية، فتبقى أصوات اللعبة خارج الحزمة.',
    );
  }
  const withParent = ensureAssetEntry(pubspecText, importedAudioAssetDirectory);
  return ensureAssetEntry(withParent, gameAudioAssetDirectory(id));
}

export { importedAudioAssetDirectory };
