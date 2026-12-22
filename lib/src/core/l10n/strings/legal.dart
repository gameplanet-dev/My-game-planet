/// معجم **الشروط وسياسة الخصوصية** — باللغات الأربع في ملف واحد.
///
/// **ولماذا ملف منفصل:** الصفحة القانونية تُقرأ جملةً واحدة ويُراجعها غير
/// المبرمج (المالك، أو مراجع قانوني)، فوجود العربية وإنجليزيتها وفرنسيتها
/// وإسبانيتّها متجاورة يجعل الفرق بين النسخ ظاهراً بالعين. وتوزيعها على
/// ثلاثة ملفات يجعل كل تصحيح قانوني أربع خطوات متباعدة يُسقط إحداها النسيان
/// — وقد وقع هذا فعلاً: نصوص الصفحة كانت مترجمة لكن **الملحق (Data Safety)
/// المطلوب من المتاجر كان غائباً من الأربع**.
///
/// **والمفاتيح العربية هي المصدر** (كما في بقية المعاجم): `AppStrings.text`
/// تبحث بالمفتاح العربي وتُعيد القيمة. والعربية **بلا معجم** — مفتاحها هو نصّها.
///
/// **وكل مفتاح وقيمته على سطر واحد** — وليس هذا تنسيقاً: `find_split_keys.py`
/// يعدّ المفتاح الممتدّ على سطرين «مقتطعاً»، والانهيار الصامت يقع حين يُشطَر
/// المفتاح فلا يجده المعجم فيسقط للعربية في واجهة أجنبية.
///
/// **ولا معاملات في القوالب العربية:** `AppStrings.text` تستبدل `{key}` في
/// **تمريرة واحدة**، والعربية لا معجم لها فقيمتها لا تمرّ على الاستبدال.
/// فكل ما هنا جمل تامة بلا وسوم.
library;

/// العناصر المشتركة بين اللغات الثلاث — تُستعمل للمراجعة والاختبار.
const legalArKeys = {
  'الشروط وسياسة الخصوصية',
  'آخر تحديث: 16 سبتمبر 2026',
  'قبل إنشاء الحساب، يرجى قراءة هذه الشروط وسياسة الخصوصية. باستخدامك التطبيق أو إنشاء حساب، فإنك تقرّ بأنك قرأت هذه الوثيقة ووافقت عليها، وأنك بلغت السن القانونية المطلوبة في بلدك.',
  'الغرض من الخدمة',
  'جدول المحتويات',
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
  'GamePlanet تطبيق تواصل اجتماعي صوتي موجّه ليكون قابلاً للاستخدام مع قارئات الشاشة. الغرض منه تمكين المستخدمين من إنشاء غرف صوتية والانضمام إليها، والتحاور كتابةً وصوتاً، وبناء صداقات، والاستمتاع بألعاب جماعية صوتية.',
  'يُشترط لاستخدام التطبيق أن تكون قد بلغت السن القانونية في بلد إقامتك، وألا تقلّ عن ثلاثة عشر عاماً في جميع الأحوال. إن كنت دون الثامنة عشرة، فيجب أن يقرّ وليّ أمرك بهذه الشروط. إذا اكتشفنا حساباً لا يستوفي هذه الشروط فسنوقفه ونحذف بياناته.',
  'أنت مسؤول عن سرية بيانات حسابك وعن كل نشاط يجري من خلاله. لا تشارك بيانات الدخول مع أحد. أخطرنا فوراً إن علمت بأي استخدام غير مصرّح به لحسابك. لا نطلب كلمة مرور حساب Google الخاصة بك في أي وقت، ولا نطّلع عليها.',
  'نجمع الحدّ الأدنى من البيانات، وهي: معرّف المستخدم وبريد الحساب واسم العرض والمعرّف العام والصورة الشخصية عند تقديمها، وبيانات الغرف والرسائل والصداقات التي تنشئها داخل التطبيق، وبيانات التذاكر عند مراسلة الدعم، وبصمة تقنية للجهاز تُستعمل للحظر ومنع التحايل، وبيانات تشخيصية عن الأعطال.',
  'نعالج البيانات للأغراض التالية: تشغيل حسابك وتسجيل دخولك، وعرض ملفك الشخصي للآخرين، وإتاحة الغرف والرسائل والمكالمات الصوتية، وحماية المستخدمين من الإساءة ومن تحايل المحظورين، والردّ على طلبات الدعم، والامتثال للالتزامات القانونية، وتحسين موثوقية الخدمة. لا نستخدم بياناتك للإعلانات الموجّهة.',
  'لا نبيع بياناتك الشخصية ولا نتاجر بها بأي شكل. نشاركها فقط مع مزوّدي الخدمة التقنية الذين نحتاجهم لتشغيل التطبيق، وهم خدمات Firebase من Google للتخزين والمصادقة والإشعارات، وخدمة Agora لنقل الصوت، وخدمة Resend لإرسال بريد الدعم والردود، ومزوّد الاستضافة. كما قد نفصح عن البيانات إذا ألزمنا القانون بذلك أو لحماية حقوقنا وسلامة المستخدمين.',
  'يطلب التطبيق الأذونات التالية ولا يستعملها إلا لغرضها: الميكروفون، ويُستعمل حصراً أثناء المحادثات الصوتية وداخل الغرف، ولا يسجّل صوتك في الخلفية عند عدم استخدامك الغرفة؛ والإشعارات، لإبلاغك بالرسائل وطلبات الصداقة والدعوات وردود الدعم؛ وتشغيل الخدمة في المقدمة، لإبقاء المكالمة الصوتية مستمرة عند انتقالك بين الشاشات؛ والاتصال بالإنترنت. يمكنك رفض أي إذن أو سحبه من إعدادات نظامك، وسيتوقف ما يرتبط به من ميزات.',
  'نحفظ بياناتك ما دام حسابك قائماً. وعند تأكيد حذف الحساب يبدأ الحذف من الأنظمة النشطة، وقد يستغرق إكماله بعض الوقت، ولا نعد بحذف فوري لكل سجلّ. لا نُنشئ نسخاً احتياطية خاصة بنا لبيانات حسابك، وقد تحتفظ مزوّدات الخدمة (مثل Firebase وCloudflare) بنسخ تشغيلية لديها وفق سياساتها. وقد نحتفظ بسجلّات الحظر ومنع التحايل لمدة أطول لمنع إعادة إنشاء حسابات مسيئة، وبالحدّ الذي يسمح به القانون.',
  'لك الحق في الوصول إلى بياناتك وتصحيحها، وفي طلب نسخة منها، وفي حذف حسابك وبياناتك، وفي الاعتراض على معالجة معينة أو تقييدها. تمارس حقّ الحذف مباشرةً من داخل التطبيق عبر: الملف الشخصي ثم حذف الحساب؛ ويطلب التطبيق تأكيداً صريحاً ويسجّل خروجك فور اكتمال الحذف. وتمارس بقية الحقوق بمراسلة الدعم.',
  'التطبيق غير موجّه للأطفال دون الثالثة عشرة. لا نجمع بياناتهم عن قصد، وإذا وصلنا علم بأن طفلاً دون هذا السن أنشأ حساباً فسنحذفه ونتّخذ ما يلزم. وإن كنت وليّ أمر وتعتقد أن طفلك أنشأ حساباً، فتواصل معنا وسنعالج الطلب فوراً.',
  'يُحظر في التطبيق: التهديد والتحرّش وخطاب الكراهية والتنمّر، وانتحال شخصية الآخرين، والاحتيال والنصب، ونشر محتوى جنسي أو عنيف، والتحريض على إيذاء النفس، ونشر بيانات الآخرين الخاصة دون إذنهم، وانتهاك حقوق الملكية، وتعطيل الخدمة أو محاولة اختراقها، وتجاوز قرارات الحظر. مخالفة هذه القواعد تؤدي إلى تحذير أو كتم أو حظر مؤقت أو حظر نهائي، حسب جسامة المخالفة وتكرارها.',
  'المحتوى الذي تنشره يبقى ملكك، وتمنحنا ترخيصاً محدوداً لتخزينه وعرضه وتوزيعه بالقدر اللازم لتشغيل الخدمة فقط. ويمكنك الإبلاغ عن أي محتوى مخالف من داخل التطبيق عبر الملف الشخصي ثم الإبلاغ، مع إرفاق الأدلة من محادثاتك. ونراجع البلاغات ونتّخذ الإجراء المناسب، وقد نحذف المحتوى المخالف ونوقف صاحبه.',
  'التطبيق واسمه وشعاره وتصميمه وبرمجياته مملوكة لنا أو مرخّصة لنا، ولا يجوز نسخها أو تعديلها أو إعادة نشرها أو استغلالها تجارياً دون إذن كتابي مسبق.',
  'نقدّم الخدمة كما هي ودون ضمانات. لا نضمن أن يعمل التطبيق دون انقطاع أو أخطاء، ولا نتحمّل مسؤولية أي محتوى ينشره المستخدمون. ولا نتحمّل في أي حال مسؤولية أضرار غير مباشرة أو تبعية أو عرضية أو خسارة بيانات أو أرباح نتيجة لاستخدامك التطبيق. ولمسؤوليتنا حدود لا تتجاوز ما تسمح به القوانين المطبّقة.',
  'قد نحدّث هذه الشروط أو سياسة الخصوصية عند إضافة ميزات جديدة أو لأسباب قانونية أو أمنية. سننشر النسخة المحدّثة داخل التطبيق مع تاريخ التحديث، وننبهك إلى التغييرات الجوهرية عند الدخول. استمرارك في استخدام التطبيق بعد التحديث يعني موافقتك عليه.',
  'تخضع هذه الشروط لقوانين بلد تسجيل الخدمة. وإن دخلت في نزاع معنا فنسعى أولاً إلى حلّه ودّياً عبر الدعم. وإذا اعتبرت حكماً من هذه الشروط باطلاً فلا يؤثر ذلك على بقية الشروط. ويُشترط أن يكون عمرك قد بلغ السن القانونية للموافقة لتقديم أي مطالبة.',
  'لأي استفسار عن الشروط أو الخصوصية أو الحساب، أو لممارسة حقوقك، تواصل معنا من داخل التطبيق عبر «المساعدة والدعم»، أو من بيانات الدعم المنشورة على صفحة التطبيق في المتجر، وسنردّ في أقرب وقت ممكن.',
  'آخر تحديث',
  'الفصل',
};

/// المعجم الإنجليزي — النسخة المعتمدة للنشر الدولي.
const englishLegal = {
  'الشروط وسياسة الخصوصية': 'Terms of Service and Privacy Policy',
  'آخر تحديث: 16 سبتمبر 2026': 'Last updated: September 16, 2026',
  'قبل إنشاء الحساب، يرجى قراءة هذه الشروط وسياسة الخصوصية. باستخدامك التطبيق أو إنشاء حساب، فإنك تقرّ بأنك قرأت هذه الوثيقة ووافقت عليها، وأنك بلغت السن القانونية المطلوبة في بلدك.':
      'Before creating an account, please read these Terms of Service and this Privacy Policy. By using the app or creating an account, you confirm that you have read and agreed to this document and that you meet the legal age required in your country.',
  'جدول المحتويات': 'Table of contents',
  'الغرض من الخدمة': 'Purpose of the service',
  '1. من نحن': '1. About us',
  '2. الأهلية والسن': '2. Eligibility and age',
  '3. الحساب والأمان': '3. Account and security',
  '4. البيانات التي نجمعها': '4. Data we collect',
  '5. لماذا نعالج البيانات': '5. Why we process data',
  '6. المشاركة مع الغير': '6. Sharing with third parties',
  '7. الأذونات': '7. Permissions',
  '8. الاحتفاظ والحذف': '8. Retention and deletion',
  '9. حقوقك': '9. Your rights',
  '10. الأطفال': '10. Children',
  '11. قواعد السلوك': '11. Code of conduct',
  '12. المحتوى والإشراف': '12. Content and moderation',
  '13. الملكية الفكرية': '13. Intellectual property',
  '14. حدود المسؤولية': '14. Limitation of liability',
  '15. التغييرات': '15. Changes',
  '16. القانون والمخالفات': '16. Governing law and disputes',
  '17. التواصل': '17. Contact',
  'GamePlanet تطبيق تواصل اجتماعي صوتي موجّه ليكون قابلاً للاستخدام مع قارئات الشاشة. الغرض منه تمكين المستخدمين من إنشاء غرف صوتية والانضمام إليها، والتحاور كتابةً وصوتاً، وبناء صداقات، والاستمتاع بألعاب جماعية صوتية.':
      'GamePlanet is a voice social application designed to be fully usable with screen readers. It lets users create and join voice rooms, talk by text and voice, build friendships, and enjoy group voice games.',
  'يُشترط لاستخدام التطبيق أن تكون قد بلغت السن القانونية في بلد إقامتك، وألا تقلّ عن ثلاثة عشر عاماً في جميع الأحوال. إن كنت دون الثامنة عشرة، فيجب أن يقرّ وليّ أمرك بهذه الشروط. إذا اكتشفنا حساباً لا يستوفي هذه الشروط فسنوقفه ونحذف بياناته.':
      'To use the app, you must have reached the legal age in your country of residence and be at least thirteen years old in all cases. If you are under eighteen, your parent or guardian must accept these Terms. If we discover an account that does not meet these requirements, we will suspend it and delete its data.',
  'أنت مسؤول عن سرية بيانات حسابك وعن كل نشاط يجري من خلاله. لا تشارك بيانات الدخول مع أحد. أخطرنا فوراً إن علمت بأي استخدام غير مصرّح به لحسابك. لا نطلب كلمة مرور حساب Google الخاصة بك في أي وقت، ولا نطّلع عليها.':
      'You are responsible for keeping your account credentials confidential and for all activity that takes place through your account. Do not share your login details with anyone. Notify us immediately if you learn of any unauthorised use of your account. We never ask for your Google account password and never have access to it.',
  'نجمع الحدّ الأدنى من البيانات، وهي: معرّف المستخدم وبريد الحساب واسم العرض والمعرّف العام والصورة الشخصية عند تقديمها، وبيانات الغرف والرسائل والصداقات التي تنشئها داخل التطبيق، وبيانات التذاكر عند مراسلة الدعم، وبصمة تقنية للجهاز تُستعمل للحظر ومنع التحايل، وبيانات تشخيصية عن الأعطال.':
      'We collect the minimum data necessary: your user identifier, account email, display name, public handle and profile photo when provided; room, message and friendship data you create in the app; ticket data when you contact support; a technical device fingerprint used for banning and abuse prevention; and diagnostic data about failures.',
  'نعالج البيانات للأغراض التالية: تشغيل حسابك وتسجيل دخولك، وعرض ملفك الشخصي للآخرين، وإتاحة الغرف والرسائل والمكالمات الصوتية، وحماية المستخدمين من الإساءة ومن تحايل المحظورين، والردّ على طلبات الدعم، والامتثال للالتزامات القانونية، وتحسين موثوقية الخدمة. لا نستخدم بياناتك للإعلانات الموجّهة.':
      'We process data for the following purposes: operating your account and signing you in; displaying your profile to others; providing rooms, messages and voice calls; protecting users from abuse and from banned users evading restrictions; responding to support requests; complying with legal obligations; and improving service reliability. We do not use your data for targeted advertising.',
  'لا نبيع بياناتك الشخصية ولا نتاجر بها بأي شكل. نشاركها فقط مع مزوّدي الخدمة التقنية الذين نحتاجهم لتشغيل التطبيق، وهم خدمات Firebase من Google للتخزين والمصادقة والإشعارات، وخدمة Agora لنقل الصوت، وخدمة Resend لإرسال بريد الدعم والردود، ومزوّد الاستضافة. كما قد نفصح عن البيانات إذا ألزمنا القانون بذلك أو لحماية حقوقنا وسلامة المستخدمين.':
      'We do not sell your personal data or trade it in any form. We share it only with the technical service providers we need to operate the app: Google Firebase services for storage, authentication and notifications; Agora for voice transmission; Resend for sending support email and replies; and our hosting provider. We may also disclose data if required by law or to protect our rights and the safety of users.',
  'يطلب التطبيق الأذونات التالية ولا يستعملها إلا لغرضها: الميكروفون، ويُستعمل حصراً أثناء المحادثات الصوتية وداخل الغرف، ولا يسجّل صوتك في الخلفية عند عدم استخدامك الغرفة؛ والإشعارات، لإبلاغك بالرسائل وطلبات الصداقة والدعوات وردود الدعم؛ وتشغيل الخدمة في المقدمة، لإبقاء المكالمة الصوتية مستمرة عند انتقالك بين الشاشات؛ والاتصال بالإنترنت. يمكنك رفض أي إذن أو سحبه من إعدادات نظامك، وسيتوقف ما يرتبط به من ميزات.':
      'The app requests the following permissions and uses each only for its stated purpose: microphone, used strictly during voice conversations and inside rooms, and it does not record your voice in the background when you are not using a room; notifications, to inform you about messages, friend requests, invitations and support replies; running the service in the foreground, to keep a voice call active while you move between screens; and internet access. You may refuse or revoke any permission in your system settings, and the related features will stop working.',
  'نحفظ بياناتك ما دام حسابك قائماً. وعند تأكيد حذف الحساب يبدأ الحذف من الأنظمة النشطة، وقد يستغرق إكماله بعض الوقت، ولا نعد بحذف فوري لكل سجلّ. لا نُنشئ نسخاً احتياطية خاصة بنا لبيانات حسابك، وقد تحتفظ مزوّدات الخدمة (مثل Firebase وCloudflare) بنسخ تشغيلية لديها وفق سياساتها. وقد نحتفظ بسجلّات الحظر ومنع التحايل لمدة أطول لمنع إعادة إنشاء حسابات مسيئة، وبالحدّ الذي يسمح به القانون.':
      'We retain your data for as long as your account exists. When you confirm account deletion, removal from our active systems starts and may take some time to finish; we do not promise that every record disappears instantly. We do not run separate backups of your account data of our own, although our service providers (such as Firebase and Cloudflare) may keep operational copies under their own policies. We may keep ban and abuse-prevention records for longer to prevent the recreation of abusive accounts, within the limits permitted by law.',
  'لك الحق في الوصول إلى بياناتك وتصحيحها، وفي طلب نسخة منها، وفي حذف حسابك وبياناتك، وفي الاعتراض على معالجة معينة أو تقييدها. تمارس حقّ الحذف مباشرةً من داخل التطبيق عبر: الملف الشخصي ثم حذف الحساب؛ ويطلب التطبيق تأكيداً صريحاً ويسجّل خروجك فور اكتمال الحذف. وتمارس بقية الحقوق بمراسلة الدعم.':
      'You have the right to access and correct your data, to request a copy of it, to delete your account and data, and to object to or restrict certain processing. You can exercise deletion directly in the app via Profile, then Delete account; the app requires explicit confirmation and signs you out as soon as deletion completes. You exercise the remaining rights by contacting support.',
  'التطبيق غير موجّه للأطفال دون الثالثة عشرة. لا نجمع بياناتهم عن قصد، وإذا وصلنا علم بأن طفلاً دون هذا السن أنشأ حساباً فسنحذفه ونتّخذ ما يلزم. وإن كنت وليّ أمر وتعتقد أن طفلك أنشأ حساباً، فتواصل معنا وسنعالج الطلب فوراً.':
      'The app is not directed to children under thirteen. We do not knowingly collect their data, and if we learn that a child under this age has created an account we will delete it and take the necessary measures. If you are a parent or guardian and believe your child has created an account, contact us and we will act on the request immediately.',
  'يُحظر في التطبيق: التهديد والتحرّش وخطاب الكراهية والتنمّر، وانتحال شخصية الآخرين، والاحتيال والنصب، ونشر محتوى جنسي أو عنيف، والتحريض على إيذاء النفس، ونشر بيانات الآخرين الخاصة دون إذنهم، وانتهاك حقوق الملكية، وتعطيل الخدمة أو محاولة اختراقها، وتجاوز قرارات الحظر. مخالفة هذه القواعد تؤدي إلى تحذير أو كتم أو حظر مؤقت أو حظر نهائي، حسب جسامة المخالفة وتكرارها.':
      'The following are prohibited in the app: threats, harassment, hate speech and bullying; impersonating others; fraud and deception; posting sexual or violent content; encouraging self-harm; publishing other people’s private data without their permission; infringing intellectual property rights; disrupting the service or attempting to breach it; and evading ban decisions. Violating these rules leads to a warning, mute, temporary ban or permanent ban, depending on the severity and repetition of the violation.',
  'المحتوى الذي تنشره يبقى ملكك، وتمنحنا ترخيصاً محدوداً لتخزينه وعرضه وتوزيعه بالقدر اللازم لتشغيل الخدمة فقط. ويمكنك الإبلاغ عن أي محتوى مخالف من داخل التطبيق عبر الملف الشخصي ثم الإبلاغ، مع إرفاق الأدلة من محادثاتك. ونراجع البلاغات ونتّخذ الإجراء المناسب، وقد نحذف المحتوى المخالف ونوقف صاحبه.':
      'Content you post remains yours, and you grant us a limited licence to store, display and distribute it only to the extent needed to operate the service. You can report any violating content from inside the app via Profile, then Report, attaching evidence from your conversations. We review reports and take appropriate action, and we may remove violating content and suspend its owner.',
  'التطبيق واسمه وشعاره وتصميمه وبرمجياته مملوكة لنا أو مرخّصة لنا، ولا يجوز نسخها أو تعديلها أو إعادة نشرها أو استغلالها تجارياً دون إذن كتابي مسبق.':
      'The app, its name, logo, design and software are owned by us or licensed to us, and may not be copied, modified, republished or exploited commercially without prior written permission.',
  'نقدّم الخدمة كما هي ودون ضمانات. لا نضمن أن يعمل التطبيق دون انقطاع أو أخطاء، ولا نتحمّل مسؤولية أي محتوى ينشره المستخدمون. ولا نتحمّل في أي حال مسؤولية أضرار غير مباشرة أو تبعية أو عرضية أو خسارة بيانات أو أرباح نتيجة لاستخدامك التطبيق. ولمسؤوليتنا حدود لا تتجاوز ما تسمح به القوانين المطبّقة.':
      'We provide the service as is and without warranties. We do not guarantee that the app will operate without interruption or errors, and we are not responsible for any content posted by users. We are not liable in any case for indirect, consequential or incidental damages, or for loss of data or profits resulting from your use of the app. Our liability is limited to the maximum extent permitted by applicable law.',
  'قد نحدّث هذه الشروط أو سياسة الخصوصية عند إضافة ميزات جديدة أو لأسباب قانونية أو أمنية. سننشر النسخة المحدّثة داخل التطبيق مع تاريخ التحديث، وننبهك إلى التغييرات الجوهرية عند الدخول. استمرارك في استخدام التطبيق بعد التحديث يعني موافقتك عليه.':
      'We may update these Terms or this Privacy Policy when new features are added or for legal or security reasons. We will publish the updated version in the app with the update date, and we will notify you of material changes when you sign in. Your continued use of the app after the update means you accept it.',
  'تخضع هذه الشروط لقوانين بلد تسجيل الخدمة. وإن دخلت في نزاع معنا فنسعى أولاً إلى حلّه ودّياً عبر الدعم. وإذا اعتبرت حكماً من هذه الشروط باطلاً فلا يؤثر ذلك على بقية الشروط. ويُشترط أن يكون عمرك قد بلغ السن القانونية للموافقة لتقديم أي مطالبة.':
      'These Terms are governed by the laws of the country where the service is registered. If you enter into a dispute with us, we will first seek an amicable resolution through support. If any provision of these Terms is held invalid, that does not affect the remaining provisions. You must have reached the legal age of consent to bring any claim.',
  'لأي استفسار عن الشروط أو الخصوصية أو الحساب، أو لممارسة حقوقك، تواصل معنا من داخل التطبيق عبر «المساعدة والدعم»، أو من بيانات الدعم المنشورة على صفحة التطبيق في المتجر، وسنردّ في أقرب وقت ممكن.':
      'For any question about these Terms, privacy or your account, or to exercise your rights, contact us from inside the app via Help and Support, or through the support details published on the app’s store page, and we will reply as soon as possible.',
  'آخر تحديث': 'Last updated',
  'الفصل': 'Section',
};

/// المعجم الفرنسي.
const frenchLegal = {
  'الشروط وسياسة الخصوصية': 'Conditions d’utilisation et politique de confidentialité',
  'آخر تحديث: 16 سبتمبر 2026': 'Dernière mise à jour : 16 septembre 2026',
  'قبل إنشاء الحساب، يرجى قراءة هذه الشروط وسياسة الخصوصية. باستخدامك التطبيق أو إنشاء حساب، فإنك تقرّ بأنك قرأت هذه الوثيقة ووافقت عليها، وأنك بلغت السن القانونية المطلوبة في بلدك.':
      'Avant de créer un compte, veuillez lire ces conditions d’utilisation et cette politique de confidentialité. En utilisant l’application ou en créant un compte, vous confirmez avoir lu et accepté ce document et avoir atteint l’âge légal requis dans votre pays.',
  'جدول المحتويات': 'Table des matières',
  'الغرض من الخدمة': 'Objet du service',
  '1. من نحن': '1. Qui nous sommes',
  '2. الأهلية والسن': '2. Éligibilité et âge',
  '3. الحساب والأمان': '3. Compte et sécurité',
  '4. البيانات التي نجمعها': '4. Données que nous collectons',
  '5. لماذا نعالج البيانات': '5. Pourquoi nous traitons les données',
  '6. المشاركة مع الغير': '6. Partage avec des tiers',
  '7. الأذونات': '7. Autorisations',
  '8. الاحتفاظ والحذف': '8. Conservation et suppression',
  '9. حقوقك': '9. Vos droits',
  '10. الأطفال': '10. Enfants',
  '11. قواعد السلوك': '11. Règles de conduite',
  '12. المحتوى والإشراف': '12. Contenu et modération',
  '13. الملكية الفكرية': '13. Propriété intellectuelle',
  '14. حدود المسؤولية': '14. Limitation de responsabilité',
  '15. التغييرات': '15. Modifications',
  '16. القانون والمخالفات': '16. Droit applicable et litiges',
  '17. التواصل': '17. Contact',
  'GamePlanet تطبيق تواصل اجتماعي صوتي موجّه ليكون قابلاً للاستخدام مع قارئات الشاشة. الغرض منه تمكين المستخدمين من إنشاء غرف صوتية والانضمام إليها، والتحاور كتابةً وصوتاً، وبناء صداقات، والاستمتاع بألعاب جماعية صوتية.':
      'GamePlanet est une application sociale vocale conçue pour être pleinement utilisable avec les lecteurs d’écran. Elle permet aux utilisateurs de créer et rejoindre des salons vocaux, de discuter par texte et par voix, de nouer des amitiés et de profiter de jeux vocaux en groupe.',
  'يُشترط لاستخدام التطبيق أن تكون قد بلغت السن القانونية في بلد إقامتك، وألا تقلّ عن ثلاثة عشر عاماً في جميع الأحوال. إن كنت دون الثامنة عشرة، فيجب أن يقرّ وليّ أمرك بهذه الشروط. إذا اكتشفنا حساباً لا يستوفي هذه الشروط فسنوقفه ونحذف بياناته.':
      'Pour utiliser l’application, vous devez avoir atteint l’âge légal dans votre pays de résidence et avoir au moins treize ans dans tous les cas. Si vous avez moins de dix-huit ans, votre parent ou tuteur doit accepter ces conditions. Si nous découvrons un compte qui ne remplit pas ces conditions, nous le suspendrons et supprimerons ses données.',
  'أنت مسؤول عن سرية بيانات حسابك وعن كل نشاط يجري من خلاله. لا تشارك بيانات الدخول مع أحد. أخطرنا فوراً إن علمت بأي استخدام غير مصرّح به لحسابك. لا نطلب كلمة مرور حساب Google الخاصة بك في أي وقت، ولا نطّلع عليها.':
      'Vous êtes responsable de la confidentialité des identifiants de votre compte et de toute activité effectuée depuis celui-ci. Ne partagez vos identifiants avec personne. Prévenez-nous immédiatement si vous constatez une utilisation non autorisée de votre compte. Nous ne demandons jamais le mot de passe de votre compte Google et n’y avons jamais accès.',
  'نجمع الحدّ الأدنى من البيانات، وهي: معرّف المستخدم وبريد الحساب واسم العرض والمعرّف العام والصورة الشخصية عند تقديمها، وبيانات الغرف والرسائل والصداقات التي تنشئها داخل التطبيق، وبيانات التذاكر عند مراسلة الدعم، وبصمة تقنية للجهاز تُستعمل للحظر ومنع التحايل، وبيانات تشخيصية عن الأعطال.':
      'Nous collectons le minimum de données nécessaire : votre identifiant utilisateur, l’adresse e-mail du compte, le nom d’affichage, l’identifiant public et la photo de profil lorsque vous les fournissez ; les données des salons, messages et amitiés que vous créez dans l’application ; les données des tickets lorsque vous contactez l’assistance ; une empreinte technique de l’appareil utilisée pour le bannissement et la prévention des abus ; et des données de diagnostic sur les pannes.',
  'نعالج البيانات للأغراض التالية: تشغيل حسابك وتسجيل دخولك، وعرض ملفك الشخصي للآخرين، وإتاحة الغرف والرسائل والمكالمات الصوتية، وحماية المستخدمين من الإساءة ومن تحايل المحظورين، والردّ على طلبات الدعم، والامتثال للالتزامات القانونية، وتحسين موثوقية الخدمة. لا نستخدم بياناتك للإعلانات الموجّهة.':
      'Nous traitons les données aux fins suivantes : exploiter votre compte et vous connecter ; afficher votre profil aux autres ; fournir les salons, les messages et les appels vocaux ; protéger les utilisateurs contre les abus et contre les personnes bannies qui contournent les restrictions ; répondre aux demandes d’assistance ; respecter les obligations légales ; et améliorer la fiabilité du service. Nous n’utilisons pas vos données pour la publicité ciblée.',
  'لا نبيع بياناتك الشخصية ولا نتاجر بها بأي شكل. نشاركها فقط مع مزوّدي الخدمة التقنية الذين نحتاجهم لتشغيل التطبيق، وهم خدمات Firebase من Google للتخزين والمصادقة والإشعارات، وخدمة Agora لنقل الصوت، وخدمة Resend لإرسال بريد الدعم والردود، ومزوّد الاستضافة. كما قد نفصح عن البيانات إذا ألزمنا القانون بذلك أو لحماية حقوقنا وسلامة المستخدمين.':
      'Nous ne vendons ni ne commercialisons vos données personnelles sous quelque forme que ce soit. Nous les partageons uniquement avec les prestataires techniques nécessaires au fonctionnement de l’application : les services Firebase de Google pour le stockage, l’authentification et les notifications ; Agora pour la transmission vocale ; Resend pour l’envoi des e-mails d’assistance et des réponses ; et notre hébergeur. Nous pouvons également divulguer des données si la loi l’exige ou pour protéger nos droits et la sécurité des utilisateurs.',
  'يطلب التطبيق الأذونات التالية ولا يستعملها إلا لغرضها: الميكروفون، ويُستعمل حصراً أثناء المحادثات الصوتية وداخل الغرف، ولا يسجّل صوتك في الخلفية عند عدم استخدامك الغرفة؛ والإشعارات، لإبلاغك بالرسائل وطلبات الصداقة والدعوات وردود الدعم؛ وتشغيل الخدمة في المقدمة، لإبقاء المكالمة الصوتية مستمرة عند انتقالك بين الشاشات؛ والاتصال بالإنترنت. يمكنك رفض أي إذن أو سحبه من إعدادات نظامك، وسيتوقف ما يرتبط به من ميزات.':
      'L’application demande les autorisations suivantes et n’utilise chacune que dans son but déclaré : le microphone, utilisé strictement pendant les conversations vocales et dans les salons, sans enregistrer votre voix en arrière-plan lorsque vous n’utilisez pas de salon ; les notifications, pour vous informer des messages, demandes d’ami, invitations et réponses de l’assistance ; l’exécution du service au premier plan, pour maintenir un appel vocal actif lorsque vous changez d’écran ; et l’accès à Internet. Vous pouvez refuser ou révoquer toute autorisation dans les réglages de votre système, et les fonctionnalités associées cesseront de fonctionner.',
  'نحفظ بياناتك ما دام حسابك قائماً. وعند تأكيد حذف الحساب يبدأ الحذف من الأنظمة النشطة، وقد يستغرق إكماله بعض الوقت، ولا نعد بحذف فوري لكل سجلّ. لا نُنشئ نسخاً احتياطية خاصة بنا لبيانات حسابك، وقد تحتفظ مزوّدات الخدمة (مثل Firebase وCloudflare) بنسخ تشغيلية لديها وفق سياساتها. وقد نحتفظ بسجلّات الحظر ومنع التحايل لمدة أطول لمنع إعادة إنشاء حسابات مسيئة، وبالحدّ الذي يسمح به القانون.':
      'Nous conservons vos données tant que votre compte existe. Lorsque vous confirmez la suppression de votre compte, le retrait de nos systèmes actifs commence et peut prendre un certain temps ; nous ne promettons pas que chaque enregistrement disparaisse instantanément. Nous ne réalisons pas de sauvegardes distinctes des données de votre compte, mais nos prestataires (comme Firebase et Cloudflare) peuvent conserver des copies opérationnelles selon leurs propres politiques. Nous pouvons conserver les registres de bannissement et de prévention des abus plus longtemps afin d’empêcher la recréation de comptes abusifs, dans les limites permises par la loi.',
  'لك الحق في الوصول إلى بياناتك وتصحيحها، وفي طلب نسخة منها، وفي حذف حسابك وبياناتك، وفي الاعتراض على معالجة معينة أو تقييدها. تمارس حقّ الحذف مباشرةً من داخل التطبيق عبر: الملف الشخصي ثم حذف الحساب؛ ويطلب التطبيق تأكيداً صريحاً ويسجّل خروجك فور اكتمال الحذف. وتمارس بقية الحقوق بمراسلة الدعم.':
      'Vous avez le droit d’accéder à vos données et de les corriger, d’en demander une copie, de supprimer votre compte et vos données, et de vous opposer à certains traitements ou de les limiter. Vous exercez la suppression directement dans l’application via Profil, puis Supprimer le compte ; l’application exige une confirmation explicite et vous déconnecte dès que la suppression est terminée. Vous exercez les autres droits en contactant l’assistance.',
  'التطبيق غير موجّه للأطفال دون الثالثة عشرة. لا نجمع بياناتهم عن قصد، وإذا وصلنا علم بأن طفلاً دون هذا السن أنشأ حساباً فسنحذفه ونتّخذ ما يلزم. وإن كنت وليّ أمر وتعتقد أن طفلك أنشأ حساباً، فتواصل معنا وسنعالج الطلب فوراً.':
      'L’application ne s’adresse pas aux enfants de moins de treize ans. Nous ne collectons pas sciemment leurs données, et si nous apprenons qu’un enfant de moins de cet âge a créé un compte, nous le supprimerons et prendrons les mesures nécessaires. Si vous êtes parent ou tuteur et pensez que votre enfant a créé un compte, contactez-nous et nous traiterons la demande immédiatement.',
  'يُحظر في التطبيق: التهديد والتحرّش وخطاب الكراهية والتنمّر، وانتحال شخصية الآخرين، والاحتيال والنصب، ونشر محتوى جنسي أو عنيف، والتحريض على إيذاء النفس، ونشر بيانات الآخرين الخاصة دون إذنهم، وانتهاك حقوق الملكية، وتعطيل الخدمة أو محاولة اختراقها، وتجاوز قرارات الحظر. مخالفة هذه القواعد تؤدي إلى تحذير أو كتم أو حظر مؤقت أو حظر نهائي، حسب جسامة المخالفة وتكرارها.':
      'Sont interdits dans l’application : les menaces, le harcèlement, les discours haineux et l’intimidation ; l’usurpation d’identité ; la fraude et l’escroquerie ; la publication de contenu sexuel ou violent ; l’incitation à l’automutilation ; la publication de données privées d’autrui sans autorisation ; la violation des droits de propriété intellectuelle ; la perturbation du service ou la tentative d’intrusion ; et le contournement des décisions de bannissement. Enfreindre ces règles entraîne un avertissement, une exclusion temporaire de la parole, un bannissement temporaire ou définitif, selon la gravité et la répétition de la violation.',
  'المحتوى الذي تنشره يبقى ملكك، وتمنحنا ترخيصاً محدوداً لتخزينه وعرضه وتوزيعه بالقدر اللازم لتشغيل الخدمة فقط. ويمكنك الإبلاغ عن أي محتوى مخالف من داخل التطبيق عبر الملف الشخصي ثم الإبلاغ، مع إرفاق الأدلة من محادثاتك. ونراجع البلاغات ونتّخذ الإجراء المناسب، وقد نحذف المحتوى المخالف ونوقف صاحبه.':
      'Le contenu que vous publiez reste le vôtre, et vous nous accordez une licence limitée pour le stocker, l’afficher et le distribuer uniquement dans la mesure nécessaire au fonctionnement du service. Vous pouvez signaler tout contenu fautif depuis l’application via Profil, puis Signaler, en joignant des preuves issues de vos conversations. Nous examinons les signalements et prenons les mesures appropriées ; nous pouvons supprimer le contenu fautif et suspendre son auteur.',
  'التطبيق واسمه وشعاره وتصميمه وبرمجياته مملوكة لنا أو مرخّصة لنا، ولا يجوز نسخها أو تعديلها أو إعادة نشرها أو استغلالها تجارياً دون إذن كتابي مسبق.':
      'L’application, son nom, son logo, son design et ses logiciels nous appartiennent ou nous sont concédés sous licence, et ne peuvent être copiés, modifiés, republiés ou exploités commercialement sans autorisation écrite préalable.',
  'نقدّم الخدمة كما هي ودون ضمانات. لا نضمن أن يعمل التطبيق دون انقطاع أو أخطاء، ولا نتحمّل مسؤولية أي محتوى ينشره المستخدمون. ولا نتحمّل في أي حال مسؤولية أضرار غير مباشرة أو تبعية أو عرضية أو خسارة بيانات أو أرباح نتيجة لاستخدامك التطبيق. ولمسؤوليتنا حدود لا تتجاوز ما تسمح به القوانين المطبّقة.':
      'Nous fournissons le service en l’état et sans garantie. Nous ne garantissons pas que l’application fonctionnera sans interruption ni erreur, et nous ne sommes pas responsables du contenu publié par les utilisateurs. Nous ne saurions en aucun cas être tenus responsables des dommages indirects, consécutifs ou accessoires, ni de la perte de données ou de bénéfices résultant de votre utilisation de l’application. Notre responsabilité est limitée dans la mesure maximale permise par la loi applicable.',
  'قد نحدّث هذه الشروط أو سياسة الخصوصية عند إضافة ميزات جديدة أو لأسباب قانونية أو أمنية. سننشر النسخة المحدّثة داخل التطبيق مع تاريخ التحديث، وننبهك إلى التغييرات الجوهرية عند الدخول. استمرارك في استخدام التطبيق بعد التحديث يعني موافقتك عليه.':
      'Nous pouvons mettre à jour ces conditions ou cette politique de confidentialité lors de l’ajout de nouvelles fonctionnalités ou pour des raisons légales ou de sécurité. Nous publierons la version mise à jour dans l’application avec la date de mise à jour, et vous signalerons les changements importants lors de votre connexion. Votre utilisation continue de l’application après la mise à jour vaut acceptation.',
  'تخضع هذه الشروط لقوانين بلد تسجيل الخدمة. وإن دخلت في نزاع معنا فنسعى أولاً إلى حلّه ودّياً عبر الدعم. وإذا اعتبرت حكماً من هذه الشروط باطلاً فلا يؤثر ذلك على بقية الشروط. ويُشترط أن يكون عمرك قد بلغ السن القانونية للموافقة لتقديم أي مطالبة.':
      'Ces conditions sont régies par les lois du pays où le service est enregistré. En cas de litige avec nous, nous chercherons d’abord une résolution amiable via l’assistance. Si une disposition de ces conditions est jugée invalide, cela n’affecte pas les autres dispositions. Vous devez avoir atteint l’âge légal du consentement pour introduire une réclamation.',
  'لأي استفسار عن الشروط أو الخصوصية أو الحساب، أو لممارسة حقوقك، تواصل معنا من داخل التطبيق عبر «المساعدة والدعم»، أو من بيانات الدعم المنشورة على صفحة التطبيق في المتجر، وسنردّ في أقرب وقت ممكن.':
      'Pour toute question sur ces conditions, la confidentialité ou votre compte, ou pour exercer vos droits, contactez-nous depuis l’application via Aide et assistance, ou via les coordonnées d’assistance publiées sur la page de l’application dans le magasin, et nous répondrons dans les plus brefs délais.',
  'آخر تحديث': 'Dernière mise à jour',
  'الفصل': 'Article',
};

/// المعجم الإسباني.
const spanishLegal = {
  'الشروط وسياسة الخصوصية': 'Términos de servicio y política de privacidad',
  'آخر تحديث: 16 سبتمبر 2026': 'Última actualización: 16 de septiembre de 2026',
  'قبل إنشاء الحساب، يرجى قراءة هذه الشروط وسياسة الخصوصية. باستخدامك التطبيق أو إنشاء حساب، فإنك تقرّ بأنك قرأت هذه الوثيقة ووافقت عليها، وأنك بلغت السن القانونية المطلوبة في بلدك.':
      'Antes de crear una cuenta, lee estos términos de servicio y esta política de privacidad. Al usar la aplicación o crear una cuenta, confirmas que has leído y aceptado este documento y que cumples la edad legal exigida en tu país.',
  'جدول المحتويات': 'Índice',
  'الغرض من الخدمة': 'Finalidad del servicio',
  '1. من نحن': '1. Quiénes somos',
  '2. الأهلية والسن': '2. Elegibilidad y edad',
  '3. الحساب والأمان': '3. Cuenta y seguridad',
  '4. البيانات التي نجمعها': '4. Datos que recopilamos',
  '5. لماذا نعالج البيانات': '5. Por qué tratamos los datos',
  '6. المشاركة مع الغير': '6. Cesión a terceros',
  '7. الأذونات': '7. Permisos',
  '8. الاحتفاظ والحذف': '8. Conservación y eliminación',
  '9. حقوقك': '9. Tus derechos',
  '10. الأطفال': '10. Menores',
  '11. قواعد السلوك': '11. Normas de conducta',
  '12. المحتوى والإشراف': '12. Contenido y moderación',
  '13. الملكية الفكرية': '13. Propiedad intelectual',
  '14. حدود المسؤولية': '14. Limitación de responsabilidad',
  '15. التغييرات': '15. Cambios',
  '16. القانون والمخالفات': '16. Ley aplicable y conflictos',
  '17. التواصل': '17. Contacto',
  'GamePlanet تطبيق تواصل اجتماعي صوتي موجّه ليكون قابلاً للاستخدام مع قارئات الشاشة. الغرض منه تمكين المستخدمين من إنشاء غرف صوتية والانضمام إليها، والتحاور كتابةً وصوتاً، وبناء صداقات، والاستمتاع بألعاب جماعية صوتية.':
      'GamePlanet es una aplicación social de voz diseñada para ser plenamente usable con lectores de pantalla. Permite a los usuarios crear y unirse a salas de voz, conversar por texto y voz, hacer amigos y disfrutar de juegos de voz en grupo.',
  'يُشترط لاستخدام التطبيق أن تكون قد بلغت السن القانونية في بلد إقامتك، وألا تقلّ عن ثلاثة عشر عاماً في جميع الأحوال. إن كنت دون الثامنة عشرة، فيجب أن يقرّ وليّ أمرك بهذه الشروط. إذا اكتشفنا حساباً لا يستوفي هذه الشروط فسنوقفه ونحذف بياناته.':
      'Para usar la aplicación debes haber alcanzado la edad legal en tu país de residencia y tener al menos trece años en todos los casos. Si eres menor de dieciocho, tu padre, madre o tutor debe aceptar estos términos. Si descubrimos una cuenta que no cumple estos requisitos, la suspenderemos y eliminaremos sus datos.',
  'أنت مسؤول عن سرية بيانات حسابك وعن كل نشاط يجري من خلاله. لا تشارك بيانات الدخول مع أحد. أخطرنا فوراً إن علمت بأي استخدام غير مصرّح به لحسابك. لا نطلب كلمة مرور حساب Google الخاصة بك في أي وقت، ولا نطّلع عليها.':
      'Eres responsable de la confidencialidad de las credenciales de tu cuenta y de toda la actividad que se realice a través de ella. No compartas tus datos de acceso con nadie. Avísanos de inmediato si tienes conocimiento de cualquier uso no autorizado de tu cuenta. Nunca solicitamos la contraseña de tu cuenta de Google ni tenemos acceso a ella.',
  'نجمع الحدّ الأدنى من البيانات، وهي: معرّف المستخدم وبريد الحساب واسم العرض والمعرّف العام والصورة الشخصية عند تقديمها، وبيانات الغرف والرسائل والصداقات التي تنشئها داخل التطبيق، وبيانات التذاكر عند مراسلة الدعم، وبصمة تقنية للجهاز تُستعمل للحظر ومنع التحايل، وبيانات تشخيصية عن الأعطال.':
      'Recopilamos los datos mínimos necesarios: tu identificador de usuario, el correo de la cuenta, el nombre visible, el identificador público y la foto de perfil cuando los facilitas; los datos de salas, mensajes y amistades que creas en la aplicación; los datos de los tickets cuando contactas con soporte; una huella técnica del dispositivo utilizada para el bloqueo y la prevención de abusos; y datos de diagnóstico sobre fallos.',
  'نعالج البيانات للأغراض التالية: تشغيل حسابك وتسجيل دخولك، وعرض ملفك الشخصي للآخرين، وإتاحة الغرف والرسائل والمكالمات الصوتية، وحماية المستخدمين من الإساءة ومن تحايل المحظورين، والردّ على طلبات الدعم، والامتثال للالتزامات القانونية، وتحسين موثوقية الخدمة. لا نستخدم بياناتك للإعلانات الموجّهة.':
      'Tratamos los datos con las siguientes finalidades: gestionar tu cuenta e iniciar tu sesión; mostrar tu perfil a los demás; ofrecer salas, mensajes y llamadas de voz; proteger a los usuarios frente al abuso y frente a las personas bloqueadas que eluden las restricciones; responder a las solicitudes de soporte; cumplir obligaciones legales; y mejorar la fiabilidad del servicio. No utilizamos tus datos para publicidad dirigida.',
  'لا نبيع بياناتك الشخصية ولا نتاجر بها بأي شكل. نشاركها فقط مع مزوّدي الخدمة التقنية الذين نحتاجهم لتشغيل التطبيق، وهم خدمات Firebase من Google للتخزين والمصادقة والإشعارات، وخدمة Agora لنقل الصوت، وخدمة Resend لإرسال بريد الدعم والردود، ومزوّد الاستضافة. كما قد نفصح عن البيانات إذا ألزمنا القانون بذلك أو لحماية حقوقنا وسلامة المستخدمين.':
      'No vendemos ni comercializamos tus datos personales de ninguna forma. Solo los compartimos con los proveedores técnicos necesarios para operar la aplicación: los servicios Firebase de Google para almacenamiento, autenticación y notificaciones; Agora para la transmisión de voz; Resend para el envío del correo de soporte y las respuestas; y nuestro proveedor de alojamiento. También podemos revelar datos si la ley nos obliga a ello o para proteger nuestros derechos y la seguridad de los usuarios.',
  'يطلب التطبيق الأذونات التالية ولا يستعملها إلا لغرضها: الميكروفون، ويُستعمل حصراً أثناء المحادثات الصوتية وداخل الغرف، ولا يسجّل صوتك في الخلفية عند عدم استخدامك الغرفة؛ والإشعارات، لإبلاغك بالرسائل وطلبات الصداقة والدعوات وردود الدعم؛ وتشغيل الخدمة في المقدمة، لإبقاء المكالمة الصوتية مستمرة عند انتقالك بين الشاشات؛ والاتصال بالإنترنت. يمكنك رفض أي إذن أو سحبه من إعدادات نظامك، وسيتوقف ما يرتبط به من ميزات.':
      'La aplicación solicita los siguientes permisos y solo los usa para su finalidad declarada: el micrófono, utilizado estrictamente durante las conversaciones de voz y dentro de las salas, sin grabar tu voz en segundo plano cuando no usas una sala; las notificaciones, para informarte de mensajes, solicitudes de amistad, invitaciones y respuestas de soporte; la ejecución del servicio en primer plano, para mantener activa una llamada de voz al cambiar de pantalla; y el acceso a Internet. Puedes rechazar o revocar cualquier permiso en los ajustes del sistema, y las funciones asociadas dejarán de funcionar.',
  'نحفظ بياناتك ما دام حسابك قائماً. وعند تأكيد حذف الحساب يبدأ الحذف من الأنظمة النشطة، وقد يستغرق إكماله بعض الوقت، ولا نعد بحذف فوري لكل سجلّ. لا نُنشئ نسخاً احتياطية خاصة بنا لبيانات حسابك، وقد تحتفظ مزوّدات الخدمة (مثل Firebase وCloudflare) بنسخ تشغيلية لديها وفق سياساتها. وقد نحتفظ بسجلّات الحظر ومنع التحايل لمدة أطول لمنع إعادة إنشاء حسابات مسيئة، وبالحدّ الذي يسمح به القانون.':
      'Conservamos tus datos mientras tu cuenta exista. Cuando confirmas la eliminación de tu cuenta, comienza el borrado de nuestros sistemas activos y puede tardar un tiempo en completarse; no prometemos que cada registro desaparezca al instante. No hacemos copias de seguridad propias de los datos de tu cuenta, aunque nuestros proveedores (como Firebase y Cloudflare) pueden conservar copias operativas según sus propias políticas. Podemos conservar los registros de bloqueo y prevención de abusos durante más tiempo para impedir la recreación de cuentas abusivas, dentro de los límites que permite la ley.',
  'لك الحق في الوصول إلى بياناتك وتصحيحها، وفي طلب نسخة منها، وفي حذف حسابك وبياناتك، وفي الاعتراض على معالجة معينة أو تقييدها. تمارس حقّ الحذف مباشرةً من داخل التطبيق عبر: الملف الشخصي ثم حذف الحساب؛ ويطلب التطبيق تأكيداً صريحاً ويسجّل خروجك فور اكتمال الحذف. وتمارس بقية الحقوق بمراسلة الدعم.':
      'Tienes derecho a acceder a tus datos y corregirlos, a solicitar una copia de ellos, a eliminar tu cuenta y tus datos, y a oponerte a determinados tratamientos o restringirlos. Ejercerás la eliminación directamente desde la aplicación a través de Perfil y luego Eliminar cuenta; la aplicación exige una confirmación explícita y cierra tu sesión en cuanto finaliza la eliminación. Los demás derechos se ejercen contactando con soporte.',
  'التطبيق غير موجّه للأطفال دون الثالثة عشرة. لا نجمع بياناتهم عن قصد، وإذا وصلنا علم بأن طفلاً دون هذا السن أنشأ حساباً فسنحذفه ونتّخذ ما يلزم. وإن كنت وليّ أمر وتعتقد أن طفلك أنشأ حساباً، فتواصل معنا وسنعالج الطلب فوراً.':
      'La aplicación no está dirigida a menores de trece años. No recopilamos sus datos a sabiendas, y si tenemos conocimiento de que un menor de esa edad ha creado una cuenta, la eliminaremos y tomaremos las medidas necesarias. Si eres padre, madre o tutor y crees que tu hijo ha creado una cuenta, contacta con nosotros y atenderemos la solicitud de inmediato.',
  'يُحظر في التطبيق: التهديد والتحرّش وخطاب الكراهية والتنمّر، وانتحال شخصية الآخرين، والاحتيال والنصب، ونشر محتوى جنسي أو عنيف، والتحريض على إيذاء النفس، ونشر بيانات الآخرين الخاصة دون إذنهم، وانتهاك حقوق الملكية، وتعطيل الخدمة أو محاولة اختراقها، وتجاوز قرارات الحظر. مخالفة هذه القواعد تؤدي إلى تحذير أو كتم أو حظر مؤقت أو حظر نهائي، حسب جسامة المخالفة وتكرارها.':
      'Está prohibido en la aplicación: las amenazas, el acoso, el discurso de odio y la intimidación; la suplantación de identidad; el fraude y la estafa; publicar contenido sexual o violento; incitar a la autolesión; publicar datos privados de otras personas sin su permiso; infringir derechos de propiedad intelectual; interrumpir el servicio o intentar vulnerarlo; y eludir las decisiones de bloqueo. Infringir estas normas conlleva un aviso, silenciamiento, bloqueo temporal o bloqueo permanente, según la gravedad y la reincidencia.',
  'المحتوى الذي تنشره يبقى ملكك، وتمنحنا ترخيصاً محدوداً لتخزينه وعرضه وتوزيعه بالقدر اللازم لتشغيل الخدمة فقط. ويمكنك الإبلاغ عن أي محتوى مخالف من داخل التطبيق عبر الملف الشخصي ثم الإبلاغ، مع إرفاق الأدلة من محادثاتك. ونراجع البلاغات ونتّخذ الإجراء المناسب، وقد نحذف المحتوى المخالف ونوقف صاحبه.':
      'El contenido que publicas sigue siendo tuyo, y nos concedes una licencia limitada para almacenarlo, mostrarlo y distribuirlo únicamente en la medida necesaria para operar el servicio. Puedes denunciar cualquier contenido infractor desde la aplicación a través de Perfil y luego Denunciar, adjuntando pruebas de tus conversaciones. Revisamos las denuncias y tomamos las medidas oportunas, y podemos eliminar el contenido infractor y suspender a su autor.',
  'التطبيق واسمه وشعاره وتصميمه وبرمجياته مملوكة لنا أو مرخّصة لنا، ولا يجوز نسخها أو تعديلها أو إعادة نشرها أو استغلالها تجارياً دون إذن كتابي مسبق.':
      'La aplicación, su nombre, su logotipo, su diseño y su software son de nuestra propiedad o están bajo nuestra licencia, y no pueden copiarse, modificarse, republicarse ni explotarse comercialmente sin autorización previa por escrito.',
  'نقدّم الخدمة كما هي ودون ضمانات. لا نضمن أن يعمل التطبيق دون انقطاع أو أخطاء، ولا نتحمّل مسؤولية أي محتوى ينشره المستخدمون. ولا نتحمّل في أي حال مسؤولية أضرار غير مباشرة أو تبعية أو عرضية أو خسارة بيانات أو أرباح نتيجة لاستخدامك التطبيق. ولمسؤوليتنا حدود لا تتجاوز ما تسمح به القوانين المطبّقة.':
      'Prestamos el servicio tal cual y sin garantías. No garantizamos que la aplicación funcione sin interrupciones ni errores, y no somos responsables del contenido que publiquen los usuarios. En ningún caso seremos responsables de daños indirectos, consecuentes o incidentales, ni de la pérdida de datos o beneficios derivada de tu uso de la aplicación. Nuestra responsabilidad se limita en la máxima medida que permita la ley aplicable.',
  'قد نحدّث هذه الشروط أو سياسة الخصوصية عند إضافة ميزات جديدة أو لأسباب قانونية أو أمنية. سننشر النسخة المحدّثة داخل التطبيق مع تاريخ التحديث، وننبهك إلى التغييرات الجوهرية عند الدخول. استمرارك في استخدام التطبيق بعد التحديث يعني موافقتك عليه.':
      'Podemos actualizar estos términos o esta política de privacidad cuando se añadan nuevas funciones o por motivos legales o de seguridad. Publicaremos la versión actualizada en la aplicación con la fecha de actualización, y te avisaremos de los cambios sustanciales al iniciar sesión. Si sigues usando la aplicación después de la actualización, se entenderá que la aceptas.',
  'تخضع هذه الشروط لقوانين بلد تسجيل الخدمة. وإن دخلت في نزاع معنا فنسعى أولاً إلى حلّه ودّياً عبر الدعم. وإذا اعتبرت حكماً من هذه الشروط باطلاً فلا يؤثر ذلك على بقية الشروط. ويُشترط أن يكون عمرك قد بلغ السن القانونية للموافقة لتقديم أي مطالبة.':
      'Estos términos se rigen por las leyes del país donde está registrado el servicio. Si surge un conflicto con nosotros, buscaremos primero una solución amistosa a través de soporte. Si alguna disposición de estos términos se considera inválida, ello no afectará al resto de las disposiciones. Debes haber alcanzado la edad legal de consentimiento para presentar cualquier reclamación.',
  'لأي استفسار عن الشروط أو الخصوصية أو الحساب، أو لممارسة حقوقك، تواصل معنا من داخل التطبيق عبر «المساعدة والدعم»، أو من بيانات الدعم المنشورة على صفحة التطبيق في المتجر، وسنردّ في أقرب وقت ممكن.':
      'Para cualquier consulta sobre estos términos, la privacidad o tu cuenta, o para ejercer tus derechos, contacta con nosotros desde la aplicación a través de Ayuda y soporte, o mediante los datos de soporte publicados en la página de la aplicación en la tienda, y responderemos lo antes posible.',
  'آخر تحديث': 'Última actualización',
  'الفصل': 'Sección',
};
