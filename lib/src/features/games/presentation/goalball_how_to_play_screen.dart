import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/router/app_router.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';

/// تعليمات كرة الهدف متاحة لكل أعضاء الطاولة، ولا تعتمد على قارئ الشاشة أثناء
/// اللعب؛ يستطيع اللاعب فتحها قبل المباراة أو بين الجولات ثم العودة للغرفة.
class GoalballHowToPlayScreen extends StatelessWidget {
  const GoalballHowToPlayScreen({super.key, required this.roomId});

  final String roomId;

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return GamePlanetScaffold(
      title: strings.text('كيفية لعب كرة الهدف'),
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
              strings.text('كيفية لعب كرة الهدف'),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 18),
          _Section(
            title: strings.text('فكرة اللعبة'),
            body: strings.text(
              'كرة الهدف لعبة رياضية صوتية سريعة، تُلعب 1 ضد 1 أو 2 ضد 2 (ويمكن اللعب ضد بوت). الهدف هو تسجيل عدد الأهداف المطلوب قبل الخصم أو تحقيق أعلى نتيجة في نمط الأهداف الحرة عبر رمي الكرة في اتجاه يعجز المدافع عن صده بالصوت.',
            ),
          ),
          _Section(
            title: strings.text('قبل البدء والأدوار والفرق'),
            body: strings.text(
              'يبدأ المالك المباراة في الفردي عند وجود لاعبين نشطين فقط (أو لاعب وبوت عادي أو صعب)، وفي وضع الفرق 2 ضد 2 عند وجود أربعة لاعبين نشطين مع اختيار الزميل. كل عضو زائد يفعّل وضع المتفرج أو يحوّله المالك دون التأثير في الدردشة الصوتية، كما يستطيع المالك استبدال لاعب منقطع بمتفرج مؤهل.',
            ),
          ),
          _Section(
            title: strings.text('أنماط المباراة واللعب في نفس الجهة'),
            body: strings.text(
              'يمكن للمالك اختيار سقف أهداف (3 أو 5 أو 7 أو 10 أهداف) أو نمط الأهداف الحرة المؤقت من 1 إلى 30 دقيقة. في النمط القياسي يلعب الطرف الأول من اليسار والطرف الثاني من اليمين، أما عند تفعيل «اللعب في نفس الجهة» (اليمنى أو اليسرى) فيتشارك الطرفان نفس جهة التحضير ويرميان كرة الوسط نحو الاتجاه المعاكس لها.',
            ),
          ),
          _Section(
            title: strings.text('التحضير والرمي والدفاع ومهلة اللعب'),
            body: strings.text(
              'التحضير إلزامي قبل كل رمية ولا تُقبل الرمية بدونه. بعد إطلاق الكرة إلى الأعلى أو الأسفل أو الوسط، يسمع المدافع اتجاه الكرة صوتياً ويجب أن يسحب للصدّ نحو الاتجاه المطابق خلال نافذة الدفاع الأخيرة. لدى حامل الكرة مهلة 22 ثانية للرمي مع تحذير مسموع قبل نهايتها بـ 5 ثوانٍ، وإن انتهت تُرمى الكرة تلقائياً.',
            ),
          ),
          _Section(
            title: strings.text('الصوت والنطق وفقد الاتصال والنهاية'),
            body: strings.text(
              'اللعبة مصممة بالصوتيات المجسمة أولاً دون كلام مزدحم أثناء الرالي؛ ومن أراد نطق التنبيهات الحرجة (الصد الخاطئ، تحذير 5 ثوانٍ، النتيجة، وفقد الاتصال) يفعّله من إعدادات التطبيق. عند انقطاع حامل الكرة تُحفظ الكرة باسمه 45 ثانية قبل الرمي التلقائي، ويمكن للجميع قراءة النتيجة أو الإيقاف المؤقت من إجراءات الغرفة. تنتهي المباراة عند بلوغ سقف الأهداف أو انتهاء الوقت في الأهداف الحرة مع إعلان الفوز والخسارة.',
            ),
          ),
          _Section(
            title: strings.text('الاختصارات والإيماءات'),
            body: strings.text(
              'لأسرع استجابة لحظية، أوقف TalkBack أو VoiceOver قبل بدء اللعب لأن اللعبة تعتمد على سحبات إصبع واحد المباشرة بدقة مليمترية تمنع التباس قوس الإصبع.\n'
              'النمط القياسي (تحضير ثم رمي): الطرف الأول (اليسار) يسحب لليسار للتحضير ثم يرمي لليمين (الوسط) أو للأعلى أو للأسفل. الطرف الثاني (اليمين) يسحب لليمين للتحضير ثم يرمي لليسار (الوسط) أو للأعلى أو للأسفل.\n'
              'نمط نفس الجهة: يسحب اللاعبان نحو الجهة المختارة (اليسرى أو اليمنى) للتحضير، ثم نحو الجهة المعاكسة لرمي الوسط أو للأعلى أو للأسفل.\n'
              'الصدّ الدفاعي: اسحب للأعلى لصدّ كرة الأعلى، وللأسفل لصدّ كرة الأسفل، ولجهتك الدفاعية المعاكسة لرمي الوسط (يمين الأول يصدّه الثاني يساراً، ويسار الثاني يصدّه الأول يميناً، وفي نفس الجهة يُصدّ بالاتجاه المعاكس للجهة المشتركة).\n'
              'لا توجد إيماءات إصبعين على الهاتف في كرة الهدف؛ لقراءة النتيجة أو إيقاف المباراة افتح قائمة إجراءات الغرفة.\n'
              'للوحة المفاتيح الخارجية: السهم الأسفل يرمي للأسفل أو يصد للأسفل، والسهم الأعلى يرمي للأعلى أو يصد للأعلى؛ أما السهم الأيمن والأيسر فيتبعان جهتك للتحضير أولاً عند حمل الكرة (اليسار للأول واليمين للثاني، أو الجهة المختارة في نفس الجهة) ثم السهم المعاكس لرمي الوسط، وأثناء طيران الكرة يصدّان في الاتجاه نفسه مباشرة.',
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.body});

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
