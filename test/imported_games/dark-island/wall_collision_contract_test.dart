import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/features/games/imported/dark-island/panel_rules.dart';

/// **عقد صوت الاصطدام بالجدار — مَن ارتطم؟**
///
/// **العطل كما قِيس:** كان الجدار يُطلق `island_stone_impact.wav` **لكل من
/// اصطدم** — للهارب والحارسة معاً. وعلى القرص **صوتان مخصّصان لا يُشغَّلان
/// قطّ**: `wall_collision_runner.wav` و`wall_collision_guardian.wav`. فمعلومة
/// **مَن** اصطدم تُطلَق بلا تمييز، واللاعب الكفيف لا يسمع فرقاً بين ارتطامه هو
/// وارتطام من يطارده — وهي معلومة تُبنى عليها قرارات: أهو محصور أم أنا؟
///
/// **ولماذا هذا لا يمسّ الصعوبة؟** لأن الاصطدام **معلوم للإنسان أصلاً** (هو
/// الذي حاول التقدّم فمُنع)، فالتمييز لا يكشف شيئاً جديداً ولا يغيّر توازن
/// اللعبة — بخلاف دقّات مسافة الحارسة التي تكشف **حضور الخصم**، وبقيت معلَّقةً
/// عن قصد (انظر `knownOrphanAudioAssets` في حارس الأصول اليتيمة).
void main() {
  group('اختيار صوت الاصطدام بالجدار', () {
    test('الدوران لهما صوتان مختلفان', () {
      final runner = darkIslandWallCollisionAsset('runner');
      final guardian = darkIslandWallCollisionAsset('guardian');
      expect(
        runner,
        isNot(equals(guardian)),
        reason: 'صوت واحد للدورين يُلغي المعلومة التي وُجد الأصلان لها',
      );
      expect(runner, 'wall_collision_runner.wav');
      expect(guardian, 'wall_collision_guardian.wav');
    });

    test('الدور المجهول يحمل صوت الهارب لا الصمت ولا الحارسة', () {
      // **الافتراضي هو الأكثر احتمالاً لا الأقلّ.** من يُطار يحتاج أن يعرف أن
      // حدوده أُغلقت أكثر مما يحتاجه من يطارد. فدور مجهول لا يجوز أن يُسقط
      // الصوت إلى صمت، ولا أن ينتحل صوت الحارسة.
      for (final role in <String?>[null, '', 'spectator', 'unknown']) {
        expect(
          darkIslandWallCollisionAsset(role),
          'wall_collision_runner.wav',
          reason: 'دور «$role» يجب أن يحمل صوت الهارب',
        );
      }
    });

    test('الاسم لا يُبنى من الدور مباشرةً بلا قائمة', () {
      // حارس على الصيغة: لو صار الاسم يُبنى `role.wav` لَما طابق أي دور آخر
      // القائمة، ولاكتشف الحارس أن الدور المعروف لا يُنتج أصلاً معروفاً.
      final produced = {
        darkIslandWallCollisionAsset('runner'),
        darkIslandWallCollisionAsset('guardian'),
      };
      expect(
        produced,
        hasLength(2),
        reason: 'الأصلان المُنتَجان يجب أن يكونا متميّزين',
      );
      for (final asset in produced) {
        expect(
          asset.startsWith('wall_collision_'),
          isTrue,
          reason: '$asset ليس من عائلة أصوات الجدار',
        );
        expect(asset.endsWith('.wav'), isTrue);
      }
    });
  });
}
