// عقد **تبديل أزرار إجراءات الغرفة** للعبة جديدة — بالقياس لا بالوصف.
//
// السؤال الذي يجيب عنه هذا الملف، بنصّه: عند بدء المباراة في لعبة مستوردة
// جديدة، هل يتغيّر زرّ «بدء اللعبة» إلى «إيقاف اللعبة»، وهل يظهر معه زرّ
// «إيقاف اللعبة مؤقتاً»؟
//
// **ولماذا اختبار جديد؟** لأن أزرار المباراة الجارية كانت تُبنى في موضعين
// منفصلين: موضع يعرف حجر ورقة مقص وحده، وموضع آخر يعرف كرة الهدف و٩٩
// وحدهما. فكل لعبة جديدة تحصل على «ورقة ناقصة» — تبدأ ولا يمكن إيقافها.
// والآن كل القرارات في `ImportedGameIntegration` كدوالّ خالصة، وهذا الملف
// يثبّت جدول الحقيقة كاملاً كي لا يعود الانحراف.
import 'package:flutter_test/flutter_test.dart';
import 'package:gameplanet/src/features/games/imported/imported_game_integration.dart';

void main() {
  group('عقد تبديل أزرار المباراة — لعبة مستوردة جديدة', () {
    // الحالات الأربع التي يعرفها التسجيل، مقيسةً من `activeStatuses`.
    test('الحالتان الجاريتان هما in_progress وpaused فقط', () {
      expect(ImportedGameIntegration.isMatchActive('in_progress'), isTrue);
      expect(ImportedGameIntegration.isMatchActive('paused'), isTrue);
      expect(ImportedGameIntegration.isMatchActive('waiting'), isFalse);
      expect(ImportedGameIntegration.isMatchActive('finished'), isFalse);
      // الحالة المجهولة أو الغائبة تُعدّ **غير جارية**: الأصل ألّا نُسكت مؤثرات
      // الخلفية ولا نعرض «إيقاف اللعبة» بلا سبب مؤكَّد.
      expect(ImportedGameIntegration.isMatchActive(null), isFalse);
      expect(ImportedGameIntegration.isMatchActive('غريب'), isFalse);
    });

    test('`paused` تُعدّ جارية — وإلا عادت مؤثرات الخلفية في كل استراحة', () {
      expect(ImportedGameIntegration.isPaused('paused'), isTrue);
      expect(ImportedGameIntegration.isPaused('in_progress'), isFalse);
      expect(ImportedGameIntegration.isMatchActive('paused'), isTrue);
    });

    // **لبّ السؤال: التبديل عند بدء المباراة.** اللعبة هنا **جديدة** ولا
    // نعرف لها اسماً: كل ما نعرفه أن تسجيلها يوصّل `showStartGame` و`stopGame`
    // و`pauseGame` و`resumeGame` — وهو ما يفعله المستورد لأي لعبة قِبل
    // المباراة (waiting) ⇒ ثلاثة أزرار، وواحد منها فقط «بدء».
    test('قبل البدء (waiting): «بدء» ظاهر · «إيقاف» و«إيقاف مؤقت» غائبان', () {
      const hasStart = true;
      const hasStop = true;
      const hasPause = true;
      const hasResume = true;
      const isOwner = true;
      final active = ImportedGameIntegration.isMatchActive('waiting');

      expect(
        ImportedGameIntegration.shouldOfferStartGame(
          hasStartGame: hasStart,
          isOwner: isOwner,
          isMatchActive: active,
        ),
        isTrue,
        reason: '«بدء اللعبة» يجب أن يظهر قبل المباراة للمالك',
      );
      expect(
        ImportedGameIntegration.shouldOfferLiveControls(
          hasStopGame: hasStop,
          isOwner: isOwner,
          isMatchActive: active,
        ),
        isFalse,
        reason: '«إيقاف اللعبة» لا معنى له قبل البدء',
      );
      expect(
        ImportedGameIntegration.shouldOfferPauseControl(
          hasPauseGame: hasPause,
          hasResumeGame: hasResume,
          isOwner: isOwner,
          isMatchActive: active,
        ),
        isFalse,
        reason: '«إيقاف مؤقت» لا معنى له قبل البدء',
      );
    });

    // بعد البدء ⇒ **التبديل**: «بدء» يختفي، ويظهر «إيقاف» **و«إيقاف مؤقت» معاً**.
    test('بعد البدء (in_progress): «بدء» يختفي · «إيقاف» و«إيقاف مؤقت» يظهران', () {
      final active = ImportedGameIntegration.isMatchActive('in_progress');

      expect(
        ImportedGameIntegration.shouldOfferStartGame(
          hasStartGame: true,
          isOwner: true,
          isMatchActive: active,
        ),
        isFalse,
        reason: 'زرّ «بدء اللعبة» **يجب أن يختفي** — هذا هو التبديل المطلوب',
      );
      expect(
        ImportedGameIntegration.shouldOfferLiveControls(
          hasStopGame: true,
          isOwner: true,
          isMatchActive: active,
        ),
        isTrue,
        reason: '«إيقاف اللعبة» يظهر بعد البدء',
      );
      expect(
        ImportedGameIntegration.shouldOfferPauseControl(
          hasPauseGame: true,
          hasResumeGame: true,
          isOwner: true,
          isMatchActive: active,
        ),
        isTrue,
        reason: '«إيقاف اللعبة مؤقتاً» يظهر **مع** «إيقاف اللعبة»',
      );
    });

    // الحالة الثالثة: مباراة **موقوفة مؤقتاً** ⇒ «إيقاف مؤقت» ينقلب «تشغيل».
    test('الموقوفة مؤقتاً (paused): «إيقاف» باقٍ · «إيقاف مؤقت» ينقلب «تشغيل»', () {
      final active = ImportedGameIntegration.isMatchActive('paused');

      expect(ImportedGameIntegration.isPaused('paused'), isTrue);
      expect(
        ImportedGameIntegration.shouldOfferLiveControls(
          hasStopGame: true,
          isOwner: true,
          isMatchActive: active,
        ),
        isTrue,
        reason: 'يجب أن يبقى طريق الإنهاء متاحاً والمباراة موقوفة',
      );
      expect(
        ImportedGameIntegration.shouldOfferPauseControl(
          hasPauseGame: true,
          hasResumeGame: true,
          isOwner: true,
          isMatchActive: active,
        ),
        isTrue,
        reason: 'زرّ الاستئناف هو نفس الزرّ مقلوباً — والمخرج من الإيقاف',
      );
    });

    // **والأهم: غير المالك لا يرى شيئاً من هذا** — نفس سلوك كرة الهدف.
    test('غير المالك لا يرى «بدء» ولا «إيقاف» ولا «إيقاف مؤقت»', () {
      for (final status in ['waiting', 'in_progress', 'paused', 'finished']) {
        final active = ImportedGameIntegration.isMatchActive(status);
        expect(
          ImportedGameIntegration.shouldOfferStartGame(
            hasStartGame: true,
            isOwner: false,
            isMatchActive: active,
          ),
          isFalse,
          reason: 'غير المالك لا يبدأ ($status)',
        );
        expect(
          ImportedGameIntegration.shouldOfferLiveControls(
            hasStopGame: true,
            isOwner: false,
            isMatchActive: active,
          ),
          isFalse,
          reason: 'غير المالك لا يوقف ($status)',
        );
        expect(
          ImportedGameIntegration.shouldOfferPauseControl(
            hasPauseGame: true,
            hasResumeGame: true,
            isOwner: false,
            isMatchActive: active,
          ),
          isFalse,
          reason: 'غير المالك لا يوقف مؤقتاً ($status)',
        );
      }
    });

    // **وإنّما التبديل لا يحدث إن كانت اللعبة لا توصّل الأزرار.** وهذا تفصيل
    // مهم: لعبة جديدة **مكتملة** يوصّل لها المستورد الثلاثة كلها، فتعمل.
    // أما لعبة لا `stopGame` لها فلا يُعرض لها «إيقاف» **أبداً** — وهذا صواب
    // لا عطل: زرٌّ لا يُنفَّذ أسوأ من زرٍّ غائب.
    test('لعبة بلا stopGame لا يُعرض لها «إيقاف» حتى في مباراة جارية', () {
      expect(
        ImportedGameIntegration.shouldOfferLiveControls(
          hasStopGame: false,
          isOwner: true,
          isMatchActive: true,
        ),
        isFalse,
        reason: 'زرٌّ لا يُنفَّذ أسوأ من زرٍّ غائب',
      );
    });

    // «إيقافٌ بلا استئناف يُجمّد المباراة بلا مخرج» — فالشرط يحتاج الاثنين.
    test('إيقاف مؤقت بلا استئناف لا يُعرض له الزرّ', () {
      expect(
        ImportedGameIntegration.shouldOfferPauseControl(
          hasPauseGame: true,
          hasResumeGame: false,
          isOwner: true,
          isMatchActive: true,
        ),
        isFalse,
        reason: 'إيقافٌ بلا استئناف يُجمّد المباراة بلا مخرج',
      );
      expect(
        ImportedGameIntegration.shouldOfferPauseControl(
          hasPauseGame: false,
          hasResumeGame: true,
          isOwner: true,
          isMatchActive: true,
        ),
        isFalse,
        reason: 'واستئنافٌ بلا إيقاف لا معنى له',
      );
    });

    // **والبوت:** لا يُضاف في مباراة جارية، ولا وبوتٌ حاضر، ولا لغير المالك.
    test('«إضافة بوت» لا تُعرض أثناء المباراة ولا وبوت حاضر', () {
      expect(
        ImportedGameIntegration.shouldOfferAddBot(
          supportsBots: true,
          hasAddBot: true,
          isOwner: true,
          isMatchActive: false,
          presentBots: 0,
          maxBots: 3,
        ),
        isTrue,
        reason: 'قبل المباراة وبلا بوت ⇒ يُعرض',
      );
      expect(
        ImportedGameIntegration.shouldOfferAddBot(
          supportsBots: true,
          hasAddBot: true,
          isOwner: true,
          isMatchActive: true,
          presentBots: 0,
          maxBots: 3,
        ),
        isFalse,
        reason: 'أثناء المباراة لا يُضاف بوت',
      );
      expect(
        ImportedGameIntegration.shouldOfferAddBot(
          supportsBots: true,
          hasAddBot: true,
          isOwner: true,
          isMatchActive: false,
          presentBots: 1,
          maxBots: 1,
        ),
        isFalse,
        reason: 'والبوت الحاضر يمنع تكراره',
      );
      expect(
        ImportedGameIntegration.shouldOfferAddBot(
          supportsBots: false,
          hasAddBot: true,
          isOwner: true,
          isMatchActive: false,
          presentBots: 0,
          maxBots: 3,
        ),
        isFalse,
        reason: 'لعبة لا تدعم البوتات لا يُعرض لها الزرّ',
      );
    });
  });
}
