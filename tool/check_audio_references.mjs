// كل مرجع صوت كامل في المشروع يُحلّ إلى ملف موجود — فحص شامل لا لعبة بعينها.
//
// **العطل الذي وُلد منه (وأُصلح):** `AppSound.memberMuted` و`AppSound.memberUnmuted`
// في `audio_feedback_service.dart` كانا يشيران إلى `assets/audio/rooms/member_muted.mp3`
// و`member_unmuted.mp3`، ولا وجود لهما بأي امتداد — لا في الشجرة ولا في `web/`
// ولا في `android/app/src/main/res/raw/` ولا في أي التزام منذ أول التزام في
// المستودع (`git rev-list --all --objects | grep member_mut` لا يُخرج شيئاً).
// وأُصلح بأن صار إسكات العضو ورفع الإسكات عنه يُشغّلان `moderationChanged` —
// الصوت نفسه الذي يُشغّله المالك في `room_moderation_screen.dart` لنفس الإجراء.
//
// **والفشل كان صامتاً تماماً:** `_playImportedGameEffect` يلتقط الاستثناء في
// `catch (_) {}`، فلا يسمع المستخدم شيئاً ولا يظهر خطأ في البناء ولا في
// `flutter analyze` ولا في الاختبارات. وهذا سبب بقاء الحارس: **الفشل الصامت
// لا يُكتشف بالسمع إلا بعد الشحن**، فلا يكفي أن يُصلح العطل — يجب أن يُمنع
// تكراره في أي صوت قادم.
//
// **ولماذا أداة مستقلة لا فحصاً داخل تقرير الجاهزية؟** لأن هذا العطل **ليس عطلاً في
// لعبة**: أصوات الغرف والمجتمع والصوت والصيانة والألعاب كلها تُطلب من ملف خدمة
// واحد. فحصُ لعبة واحدة لا يراه، وتقرير الجاهزية يُبنى لكل لعبة على حدة.
// وهذا الفحص يمرّ على `lib/` كاملاً مقابل `assets/` كاملاً.
//
// ويُفحص **المرجع الكامل** (`assets/...`) لأنه هو ما تُبنى به المسارات المشتركة.
// والأسماء المجرّدة تُحلّ داخل مجلد لعبتها، فيتولّاها فحص الجاهزية لكل لعبة على حدة.
//
// التشغيل: `node tool/check_audio_references.mjs`
import { readdirSync, readFileSync } from 'node:fs';
import path from 'node:path';
import process from 'node:process';
import { fileURLToPath } from 'node:url';
import { missingAudioAssetProblems } from './game_import/audio_reference.mjs';

const projectRoot = path.resolve(
  path.dirname(fileURLToPath(import.meta.url)),
  '..',
);

/** ملفات Dart بلا تعليقات — فشرحٌ يذكر ملفاً محذوفاً ليس مرجعاً. */
export const stripDartComments = (text) =>
  text.replace(/\/\*[\s\S]*?\*\//g, '').replace(/\/\/[^\n]*/g, '');

export const dartFilesUnder = (directory) => {
  const found = [];
  for (const entry of readdirSync(directory, { withFileTypes: true })) {
    const full = path.join(directory, entry.name);
    if (entry.isDirectory()) found.push(...dartFilesUnder(full));
    else if (entry.isFile() && entry.name.endsWith('.dart')) found.push(full);
  }
  return found;
};

/** شيفرة `lib/` كلها، بلا تعليقات، بمسارات نسبية من جذر المشروع. */
export const projectDartSources = (root = projectRoot) =>
  dartFilesUnder(path.join(root, 'lib')).map((file) => ({
    path: path.relative(root, file).split(path.sep).join('/'),
    text: stripDartComments(readFileSync(file, 'utf8')),
  }));

/**
 * المراجع الكاملة التي لا تُحلّ إلى ملف — دالة تُعاد لتُستعمل في فحص الجاهزية
 * وفي حرّاس الإبطال، فلا تُنسخ المنطق في ثلاثة مواضع تفترق بعدها.
 */
export const projectMissingAudioReferences = (root = projectRoot) =>
  missingAudioAssetProblems({
    sources: projectDartSources(root),
    projectRoot: root,
    resolveBareNames: false,
  });

// لا يُنفَّذ إلا عند تشغيل الملف مباشرةً، فلا يُشغَّل الاستيراد فحصاً على مستورِده.
if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const sources = projectDartSources();
  const problems = projectMissingAudioReferences();

  if (problems.length === 0) {
    console.log(
      `✔ كل مرجع صوت كامل في lib/ يُحلّ إلى ملف (${sources.length} ملف Dart).`,
    );
  } else {
    console.log(`✘ ${problems.length} مرجعاً صوتياً بلا ملف:`);
    for (const problem of problems) console.log(`  - ${problem}`);
    process.exitCode = 1;
  }
}
