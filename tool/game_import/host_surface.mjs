/**
 * **ما هي «الواجهة المضيفة»؟** — حكم واحد يستعمله كل حارس، لا نسخة في كل ملف.
 *
 * الواجهة المضيفة هي كل ملف في `lib/` **لا يحقّ له أن يعرف اسم أي لعبة
 * مستوردة**. وإضافة لعبة جديدة يجب ألا تلمس أيّاً منها. فحين يتفرّع ملف مضيف
 * على نوع لعبة — بنوع الـenum أو باسمه نصًّا أو بتبديل له حالة احتياطية —
 * فمعناه أن اللعبة الجديدة ستسلك مساراً آخر، أو تسقط في الاحتياطي فتُوصف
 * بغير اسمها.
 *
 * **ولماذا وحدة مشتركة لا تعريفان؟** لأن هذا بالضبط ما ولّد العطل الحقيقي:
 * `online_users_screen.dart` كان شاشة **ثالثة** تعرض «أين صديقي»، ولم يكن
 * اسمها في أي قائمة يدوية، فلم يفحصها حارس ولم يقرأ لها أحد. التعريفان
 * ينحرفان — يُشدَّد أحدهما ويُنسى الآخر — فالفحص يمرّ من الملف الذي لم يُذكر.
 * فيُصدَّر الحكم من هنا ويستورده فحص الجاهزية وحرّاس الإبطال معاً.
 */

/**
 * أسطح التسجيل: الملفات التي **يكتب فيها المستورد** نفسه.
 *
 * هذه وحدها يحقّ لها أن تسمّي لعبة: `room.dart` يحمل قيمة الـenum، و
 * `game_definition.dart` يحمل مدخل المعجم بمعرّفه ونوعه، والسجلّ يعرّف اللعبة.
 * وكل ما عداها واجهة مضيفة لا يجوز أن تعرف اسم أي لعبة.
 */
export const registrationSurface = new Set([
  'lib/src/shared/models/room.dart',
  'lib/src/shared/models/game_definition.dart',
  'lib/src/features/games/imported/imported_games_registry.dart',
]);

/** مسار نسبي من جذر المشروع، بفواصل `/` — هل هو ملف واجهة مضيفة؟ */
export function isHostFile(relPath) {
  if (typeof relPath !== 'string' || relPath.length === 0) return false;
  if (!relPath.startsWith('lib/')) return false;
  if (relPath.startsWith('lib/src/features/games/')) return false;
  if (registrationSurface.has(relPath)) return false;
  return true;
}
