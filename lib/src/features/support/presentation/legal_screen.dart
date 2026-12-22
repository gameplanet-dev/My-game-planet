import 'package:flutter/material.dart';

import '../../../core/accessibility/accessibility.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/gameplanet_semantics.dart';
import '../../../shared/widgets/gameplanet_scaffold.dart';

/// **الشروط وسياسة الخصوصية — باللغات الأربع.**
///
/// **ولماذا أُعيد بناؤها:** النسخة السابقة كانت اثني عشر مقطعاً بلا ترقيم ولا
/// فهرس، ولا تسمّي مزوّدي الخدمة، ولا تذكر الأذونات باسمها، **ولا تصف الحذف
/// الفعلي للحساب** مع أنّه منفَّذ في التطبيق والخادم. وهذا ما تطلبه المتاجر:
/// Google Play يشترط إفصاحاً صريحاً عن البيانات المُجمَّعة وكيفية حذفها داخل
/// التطبيق وعبر رابط ويب، وApple يشترط أن تكون السياسة **قابلة للوصول داخل
/// التطبيق** لا رابطاً خارجياً فقط.
///
/// **والبنية الآن:** ترويسة بتاريخ التحديث، ثم الفهرس، ثم سبعة عشر فصلاً
/// مرقّماً بعناوين. والفهرس **أزرار تنقل** لا قائمة زخرفية: من يستعمل قارئ
/// الشاشة لا يمرّ على فصل لا يريده، وهذا هو مبرّر وجوده.
///
/// **والأقسام في `legalSectionIds` مرتّبة**، وكل فصل يعرف مرجعه في الفهرس
/// (`GlobalKey`) فينتقل إليه الزرّ بـ`Scrollable.ensureVisible`. ولو أضفت
/// فصلاً فزده في القائمة وفي الفهرس معاً — القائمة هي مصدر الترقيم.
///
/// **والتصنيف (المشرف/الخصوصية) لا يُخفي نصّاً:** كل ما في الشاشة يُنطق
/// بلغة الجهاز، والمفاتيح في `strings/legal.dart` باللغات الأربع.
class LegalScreen extends StatefulWidget {
  const LegalScreen({super.key});

  @override
  State<LegalScreen> createState() => _LegalScreenState();
}

/// مفاتيح الفصول بالعربية — المصدر الذي يُبنى منه الفهرس والمحتوى معاً.
///
/// **ولا تُكرّر هذا الترتيب في مكان آخر:** الفهرس والمحتوى يستعملان القائمة
/// نفسها، فالفصل بلا محتوى أو محتوى بلا فصل لا يحدث. وترقيم الفهرس (`1.`)
/// جزء من المفتاح نفسه لا تُركّبه الشاشة، لأن ترتيب الأرقام يختلف بين
/// اللغات في التنسيق ولا يصحّ أن يُفترض.
const List<String> _sectionKeys = [
  '1. من نحن',
  '2. الأهلية والسن',
  '3. الحساب والأمان',
  '4. البيانات التي نجمعها',
  '5. لماذا نعالج البيانات',
  '6. المشاركة مع الغير',
  '7. الأذونات',
  '8. الاحتفاظ والحذف',
  '9. حقوقك',
  '10. الأطفال',
  '11. قواعد السلوك',
  '12. المحتوى والإشراف',
  '13. الملكية الفكرية',
  '14. حدود المسؤولية',
  '15. التغييرات',
  '16. القانون والمخالفات',
  '17. التواصل',
];

/// نصّ كل فصل — بنفس ترتيب [_sectionKeys] وبالعدد نفسه.
const List<String> _sectionBodies = [
  'GamePlanet تطبيق تواصل اجتماعي صوتي موجّه ليكون قابلاً للاستخدام مع قارئات الشاشة. الغرض منه تمكين المستخدمين من إنشاء غرف صوتية والانضمام إليها، والتحاور كتابةً وصوتاً، وبناء صداقات، والاستمتاع بألعاب جماعية صوتية.',
  'يُشترط لاستخدام التطبيق أن تكون قد بلغت السن القانونية في بلد إقامتك، وألا تقلّ عن ثلاثة عشر عاماً في جميع الأحوال. إن كنت دون الثامنة عشرة، فيجب أن يقرّ وليّ أمرك بهذه الشروط. إذا اكتشفنا حساباً لا يستوفي هذه الشروط فسنوقفه ونحذف بياناته.',
  'أنت مسؤول عن سرية بيانات حسابك وعن كل نشاط يجري من خلاله. لا تشارك بيانات الدخول مع أحد. أخطرنا فوراً إن علمت بأي استخدام غير مصرّح به لحسابك. لا نطلب كلمة مرور حساب Google الخاصة بك في أي وقت، ولا نطّلع عليها.',
  'نجمع الحدّ الأدنى من البيانات، وهي: معرّف المستخدم وبريد الحساب واسم العرض والمعرّف العام والصورة الشخصية عند تقديمها، وبيانات الغرف والرسائل والصداقات التي تنشئها داخل التطبيق، وبيانات التذاكر عند مراسلة الدعم، وبصمة تقنية للجهاز تُستعمل للحظر ومنع التحايل، وبيانات تشخيصية عن الأعطال.',
  'نعالج البيانات للأغراض التالية: تشغيل حسابك وتسجيل دخولك، وعرض ملفك الشخصي للآخرين، وإتاحة الغرف والرسائل والمكالمات الصوتية، وحماية المستخدمين من الإساءة ومن تحايل المحظورين، والردّ على طلبات الدعم، والامتثال للالتزامات القانونية، وتحسين موثوقية الخدمة. لا نستخدم بياناتك للإعلانات الموجّهة.',
  'لا نبيع بياناتك الشخصية ولا نتاجر بها بأي شكل. نشاركها فقط مع مزوّدي الخدمة التقنية الذين نحتاجهم لتشغيل التطبيق، وهم خدمات Firebase من Google للتخزين والمصادقة والإشعارات، وخدمة Agora لنقل الصوت، وخدمة Resend لإرسال بريد الدعم والردود، ومزوّد الاستضافة. كما قد نفصح عن البيانات إذا ألزمنا القانون بذلك أو لحماية حقوقنا وسلامة المستخدمين.',
  'يطلب التطبيق الأذونات التالية ولا يستعملها إلا لغرضها: الميكروفون، ويُستعمل حصراً أثناء المحادثات الصوتية وداخل الغرف، ولا يسجّل صوتك في الخلفية عند عدم استخدامك الغرفة؛ والإشعارات، لإبلاغك بالرسائل وطلبات الصداقة والدعوات وردود الدعم؛ وتشغيل الخدمة في المقدمة، لإبقاء المكالمة الصوتية مستمرة عند انتقالك بين الشاشات؛ والاتصال بالإنترنت. يمكنك رفض أي إذن أو سحبه من إعدادات نظامك، وسيتوقف ما يرتبط به من ميزات.',
  'نحفظ بياناتك ما دام حسابك قائماً. وعند حذف الحساب نحذف بياناتك الشخصية ورسائلك وملفك من الأنظمة النشطة، وقد تبقى نسخ احتياطية مشفّرة لمدة لا تتجاوز تسعين يوماً ثم تُحذف تلقائياً. وقد نحتفظ بسجلّات الحظر ومنع التحايل لمدة أطول لمنع إعادة إنشاء حسابات مسيئة، وبالحدّ الذي يسمح به القانون.',
  'لك الحق في الوصول إلى بياناتك وتصحيحها، وفي طلب نسخة منها، وفي حذف حسابك وبياناتك، وفي الاعتراض على معالجة معينة أو تقييدها. تمارس حقّ الحذف مباشرةً من داخل التطبيق عبر: الملف الشخصي ثم حذف الحساب؛ ويطلب التطبيق تأكيداً صريحاً ويسجّل خروجك فور اكتمال الحذف. وتمارس بقية الحقوق بمراسلة الدعم.',
  'التطبيق غير موجّه للأطفال دون الثالثة عشرة. لا نجمع بياناتهم عن قصد، وإذا وصلنا علم بأن طفلاً دون هذا السن أنشأ حساباً فسنحذفه ونتّخذ ما يلزم. وإن كنت وليّ أمر وتعتقد أن طفلك أنشأ حساباً، فتواصل معنا وسنعالج الطلب فوراً.',
  'يُحظر في التطبيق: التهديد والتحرّش وخطاب الكراهية والتنمّر، وانتحال شخصية الآخرين، والاحتيال والنصب، ونشر محتوى جنسي أو عنيف، والتحريض على إيذاء النفس، ونشر بيانات الآخرين الخاصة دون إذنهم، وانتهاك حقوق الملكية، وتعطيل الخدمة أو محاولة اختراقها، وتجاوز قرارات الحظر. مخالفة هذه القواعد تؤدي إلى تحذير أو كتم أو حظر مؤقت أو حظر نهائي، حسب جسامة المخالفة وتكرارها.',
  'المحتوى الذي تنشره يبقى ملكك، وتمنحنا ترخيصاً محدوداً لتخزينه وعرضه وتوزيعه بالقدر اللازم لتشغيل الخدمة فقط. ويمكنك الإبلاغ عن أي محتوى مخالف من داخل التطبيق عبر الملف الشخصي ثم الإبلاغ، مع إرفاق الأدلة من محادثاتك. ونراجع البلاغات ونتّخذ الإجراء المناسب، وقد نحذف المحتوى المخالف ونوقف صاحبه.',
  'التطبيق واسمه وشعاره وتصميمه وبرمجياته مملوكة لنا أو مرخّصة لنا، ولا يجوز نسخها أو تعديلها أو إعادة نشرها أو استغلالها تجارياً دون إذن كتابي مسبق.',
  'نقدّم الخدمة كما هي ودون ضمانات. لا نضمن أن يعمل التطبيق دون انقطاع أو أخطاء، ولا نتحمّل مسؤولية أي محتوى ينشره المستخدمون. ولا نتحمّل في أي حال مسؤولية أضرار غير مباشرة أو تبعية أو عرضية أو خسارة بيانات أو أرباح نتيجة لاستخدامك التطبيق. ولمسؤوليتنا حدود لا تتجاوز ما تسمح به القوانين المطبّقة.',
  'قد نحدّث هذه الشروط أو سياسة الخصوصية عند إضافة ميزات جديدة أو لأسباب قانونية أو أمنية. سننشر النسخة المحدّثة داخل التطبيق مع تاريخ التحديث، وننبهك إلى التغييرات الجوهرية عند الدخول. استمرارك في استخدام التطبيق بعد التحديث يعني موافقتك عليه.',
  'تخضع هذه الشروط لقوانين بلد تسجيل الخدمة. وإن دخلت في نزاع معنا فنسعى أولاً إلى حلّه ودّياً عبر الدعم. وإذا اعتبرت حكماً من هذه الشروط باطلاً فلا يؤثر ذلك على بقية الشروط. ويُشترط أن يكون عمرك قد بلغ السن القانونية للموافقة لتقديم أي مطالبة.',
  'لأي استفسار عن الشروط أو الخصوصية أو الحساب، أو لممارسة حقوقك، تواصل معنا من داخل التطبيق عبر «المساعدة والدعم»، أو من بيانات الدعم المنشورة على صفحة التطبيق في المتجر، وسنردّ في أقرب وقت ممكن.',
];

class _LegalScreenState extends State<LegalScreen> {
  /// مرجع كل فصل — يُبنى من [_sectionKeys] فيتساوى العددان دائماً.
  late final List<GlobalKey> _sectionKeys2 =
      List<GlobalKey>.generate(_sectionKeys.length, (_) => GlobalKey());

  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// ينقل إلى فصل بعينه.
  ///
  /// **و`ensureVisible` لا `animateTo` بحساب الإزاحة:** الإزاحة تُقاس بالنقاط
  /// وتختلف باختلاف حجم الخط وإعدادات النظام (وهي متغيّرة لكثير من مستخدمي
  /// هذا التطبيق لأنهم يكبّرون الخط)، فيقع الحساب اليدوي خارج الهدف. أما
  /// `ensureVisible` فيسأل الشجرة عن الموضع الحقيقي.
  ///
  /// **وبعد الانتقال يُعلَن عنوان الفصل:** من يستعمل قارئ الشاشة يحتاج أن
  /// يعرف أين وصل، وإلا انتقل المحتوى بصمت. والإعلان بلا تركيز حتى لا تخرج
  /// حلقة التركيز من الفهرس الذي كان يتصفّحه.
  void _goToSection(BuildContext context, int index) {
    final key = _sectionKeys2[index];
    final context2 = key.currentContext;
    if (context2 == null) return;
    Scrollable.ensureVisible(
      context2,
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
    final strings = AppStrings.of(context);
    Accessibility.announce(
      context,
      '${strings.text('الفصل')}: ${strings.text(_sectionKeys[index])}',
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return GamePlanetScaffold(
      title: strings.text('الشروط وسياسة الخصوصية'),
      showBackButton: true,
      body: SelectionArea(
        child: ListView(
          controller: _scrollController,
          padding: const EdgeInsets.all(20),
          children: [
            _LegalIntro(strings: strings),
            const SizedBox(height: 20),
            _LegalToc(strings: strings, onSelect: (i) => _goToSection(context, i)),
            const SizedBox(height: 8),
            for (var i = 0; i < _sectionKeys.length; i++)
              _LegalSection(
                key: _sectionKeys2[i],
                title: strings.text(_sectionKeys[i]),
                body: strings.text(_sectionBodies[i]),
              ),
          ],
        ),
      ),
    );
  }
}

/// الترويسة: العنوان وتاريخ التحديث والإقرار.
class _LegalIntro extends StatelessWidget {
  const _LegalIntro({required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // **التاريخ أوّل ما يُقرأ بعد العنوان:** من يراجع الشروط يبحث عن
        // حداثتها قبل أي شيء، ودفنه في نهاية الصفحة يجعل المستخدم يمرّ على
        // سبعة عشر فصلاً ليعرفه.
        Row(
          children: [
            Icon(
              Icons.verified_outlined,
              size: 18,
              color: context.gp.success,
            ),
            const SizedBox(width: 6),
            Text(
              strings.text('آخر تحديث: 16 سبتمبر 2026'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: context.gp.success,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            strings.text(
              'قبل إنشاء الحساب، يرجى قراءة هذه الشروط وسياسة الخصوصية. باستخدامك التطبيق أو إنشاء حساب، فإنك تقرّ بأنك قرأت هذه الوثيقة ووافقت عليها، وأنك بلغت السن القانونية المطلوبة في بلدك.',
            ),
            style: theme.textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}

/// الفهرس: أزرار تنقل إلى كل فصل.
class _LegalToc extends StatelessWidget {
  const _LegalToc({required this.strings, required this.onSelect});

  final AppStrings strings;
  final void Function(int index) onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: theme.colorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.list_alt_outlined, size: 18),
                const SizedBox(width: 6),
                Semantics(
                  header: true,
                  child: Text(
                    strings.text('جدول المحتويات'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            for (var i = 0; i < _sectionKeys.length; i++)
              // **زرّ لا نصّ:** العنوان القابل للضغط وحده ينقل إلى فصله.
              // وحشوة رأسية سخيّة لأن الهدف يجب أن يكون كبيراً — وهذا تطبيق
              // يُستعمل باللمس من مستخدمين لا يرون الشاشة.
              InkWell(
                onTap: () => onSelect(i),
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                  child: Row(
                    children: [
                      Icon(
                        Icons.arrow_left,
                        size: 16,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          strings.text(_sectionKeys[i]),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// فصل واحد: عنوانه مرجعٌ في الفهرس، ونصّه.
class _LegalSection extends StatelessWidget {
  const _LegalSection({super.key, required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // **`header: true` تجعل التنقّل بعنوان الفصل ممكناً** بقارئ الشاشة
            // (السحب بالإصبع بين العناوين) — وهي الطريقة التي يتصفّح بها
            // مستخدمو هذا التطبيق مستنداً طويلاً بدل قراءته كلمةً كلمة.
            Semantics(
              header: true,
              child: Text(
                title,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(body, style: theme.textTheme.bodyMedium?.copyWith(height: 1.7)),
          ],
        ),
      ),
    );
  }
}
