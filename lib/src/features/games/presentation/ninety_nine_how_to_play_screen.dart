import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';

class NinetyNineHowToPlayScreen extends StatelessWidget {
  const NinetyNineHowToPlayScreen({super.key, required this.roomId});

  final String roomId;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return GamePlanetScaffold(
      title: s.text('كيفية لعب 99'),
      showBackButton: true,
      onBack: () {
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('${AppRoutes.rooms}/$roomId');
        }
      },
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Semantics(
            header: true,
            child: Text(
              s.text('كيفية لعب 99'),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 18),
          _HowToSection(
            title: s.text('فكرة اللعبة'),
            body: s.text(
              '99 لعبة بطاقات استراتيجية صوتية تعتمد على الحساب السريع والضغط على الخصوم. في دورك تلعب بطاقة لتغيير المجموع المشترك بين اللاعبين؛ والهدف هو إصابة 33 أو 66 أو 99 بدقة لمعاقبة الآخرين دون تجاوز 99.',
            ),
          ),
          _HowToSection(
            title: s.text('قبل بدء الجولة والفرق 2 ضد 2'),
            body: s.text(
              'يبدأ مالك الغرفة الجولة عند وجود لاعبين نشطين من 2 إلى 8 لاعبين، ويحدد نقاط البداية من 1 إلى 30 بالتساوي. عند وجود 4 لاعبين نشطين فقط يمكنه اختيار اللعب الفردي أو وضع الفرق 2 ضد 2 باختيار زميله؛ حيث يشترك الفريق في النقاط والخسارة ولا يتتالى دوران لنفس الفريق، وعند لعب Jack يتخطى المنافس التالي مباشرة إلى زميله.',
            ),
          ),
          _HowToSection(
            title: s.text('اليد والدور ومهلة اللعب'),
            body: s.text(
              'تحمل يد كل لاعب 3 بطاقات خاصة لا يراها غيره، وعند لعب أي بطاقة تصله بطاقة بديلة فوراً من الحزمة المكونة من 48 بطاقة (من دون Queen)، ويُعاد خلط الأوراق تلقائياً عند نفاد الحزمة. لدى اللاعب مهلة 22 ثانية للعب في دوره قبل تدخل الانتهاء التلقائي، بينما يرى ويسمع الجميع آخر بطاقة لُعبت والمجموع والدور.',
            ),
          ),
          _HowToSection(
            title: s.text('البطاقات العادية والخاصة'),
            body: s.text(
              'البطاقات 3 إلى 8 تضيف قيمتها مباشرة، وبطاقة 9 تحفظ المجموع دون تغيير، وبطاقة King تضيف 10. أما البطاقات الخاصة: Ace يضيف 1 أو 11 حسب اختيارك؛ بطاقة 10 تضيف 10 أو تطرح 10 بشرط ألا ينزل المجموع تحت الصفر؛ بطاقة 2 تضاعف المجموع عادة، لكنها تنصفه إذا كان المجموع زوجياً وأكبر من 49؛ بطاقة 4 تضيف 4 وتعكس اتجاه اللعب؛ وJack يضيف 10 ويتخطى اللاعب التالي.',
            ),
          ),
          _HowToSection(
            title: s.text('33 و66 و99 والعقوبات والفوز'),
            body: s.text(
              'بلوغ 33 أو 66 بدقة يخصم نقطة واحدة من جميع الخصوم ويستمر اللعب، وبلوغ 99 بدقة يخصم نقطتين من جميع الخصوم وتنتهي الجولة. بالمقابل، تجاوز 33 أو 66 يخصم نقطة واحدة من المتجاوز، وتجاوز 99 يخصم نقطتين (أو 3 نقاط إذا كان التجاوز ببطاقة 2) ثم تنتهي الجولة. كل من يصل رصيده إلى صفر يُقصى، وآخر لاعب أو فريق متبقٍ هو الفائز.',
            ),
          ),
          _HowToSection(
            title: s.text('البوتات والمتفرجون وإدارة الغرفة'),
            body: s.text(
              'يستطيع المالك قبل البدء إضافة بوت عادي أو صعب، واستبدال لاعب منقطع، أو إيقاف الجولة مؤقتاً واستئنافها مع حفظ المجموع والأدوار. المتفرجون يستمعون ويشاهدون الجو العام دون أن تدخل نقاطهم أو أوراقهم في اللعب.',
            ),
          ),
          _HowToSection(
            title: s.text('الاختصارات والإيماءات'),
            body: s.text(
              'لعب البطاقات: في دورك اضغط على أي بطاقة من بطاقاتك الثلاث لتنفيذها فوراً؛ وعند اختيار Ace أو 10 تظهر نافذة لاختيار +1/+11 أو +10/-10 (مع إخفاء -10 تلقائياً إذا كان المجموع أقل من 10).\n'
              'الإيماءات السريعة (بإصبع واحد عند إيقاف قارئ الشاشة، أو بإصبعين عند تشغيل TalkBack / VoiceOver) لقراءة الحالة دون تغيير البطاقة أو الدور:\n'
              'السحب للأعلى: يعلن اسم اللاعب الذي عليه الدور الآن.\n'
              'السحب لليمين: يعلن المجموع المشترك الحالي.\n'
              'السحب لليسار: يعلن نقاط جميع اللاعبين أو الفريقين.\n'
              'للوحة المفاتيح الخارجية: استعمل الأرقام 1 و2 و3 للعب البطاقة الأولى أو الثانية أو الثالثة في يدك (وللاختيار داخل نافذة Ace أو 10)، وسهم الأعلى لمعرفة الدور، وسهم اليمين للمجموع الحالي، وسهم اليسار لنقاط الجميع.',
            ),
          ),
        ],
      ),
    );
  }
}

class _HowToSection extends StatelessWidget {
  const _HowToSection({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
        ),
        const SizedBox(height: 8),
        Text(body, style: Theme.of(context).textTheme.bodyLarge),
      ],
    ),
  );
}
