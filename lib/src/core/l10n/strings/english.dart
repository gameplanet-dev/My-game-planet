// قواميس الترجمة للغة english.
// بيانات خالصة: المفتاح نص عربي، والقيمة ترجمته.
// استُخرجت من app_strings.dart لتقليل حجم الملف الرئيسي.
// لتعديل نص: عدّل هنا. المفتاح يجب أن يطابق النص العربي المستعمل في الواجهة حرفياً.

const english = {
  'قواعد صراع العباقرة:\n\n1. تتسع المباراة من 2 إلى 4 لاعبين (بما في ذلك البوتات).\n2. يطرح الخادم أسئلة في المجال المختار مع ثلاثة خيارات.\n3. عند ظهور كل سؤال تُمنح 5 ثوانٍ إضافية لقراءة السؤال أولاً، وبعدها يظهر ويبدأ مؤقت الإجابة الفعلي المختار (15 أو 20 ثانية)، ويمكن الإجابة في أي وقت قبل انتهاء الوقت.\n4. تتناسب أرواح البقاء مع عدد الأسئلة: 10 جولات (4 أرواح) · 15 جولة (5 أرواح) · 20 جولة (6 أرواح) · 25 جولة (7 أرواح) · 30 جولة (8 أرواح).\n5. الإجابة الصحيحة لا تُنقص الرصيد، والإجابة الخاطئة أو عدم الإجابة يُنقص روحاً واحدة. ومن يصل رصيده إلى صفر يُقصى من المباراة.\n6. فرصة العودة: خلال الجولات المحددة فقط، إذا أجاب لاعب ناقص الأرواح 4 إجابات صحيحة متتالية يستعيد روحاً واحدة (بحد أقصى رصيد البداية). والمُقصى لا يعود.\n7. لا تعادل أبداً: إذا انتهت الجولات المحددة مع تساوٍ في الصدارة تبدأ «جولات الحسم» بأسئلة متواصلة حتى يبقى فائز واحد فقط، وفيها تتوقف ميزة استعادة الأرواح.\n8. وضع الفرق (2 ضد 2 بالتناوب): عند وجود 4 متسابقين (أو مع بوتات) يتناوب عضوا كل فريق في مواجهات ثنائية بأرواح مشتركة وسلسلة عودة جماعية، وتُخفى الأسئلة والخيارات كليًا عن الزميلين المنتظرَين حتى يأتي دورهما. المتفرج لا يرى ولا يسمع أسئلة المباراة أو خياراتها أو نتائجها، وتبقى له المحادثة العادية فقط.':
      'Clash of Geniuses rules:\n\n1. Play a match with 2 to 4 contestants, including bots.\n2. Each question has three options.\n3. When each question appears, you get 5 extra seconds to read it first; after that, the real selected answer timer (15 or 20 seconds) appears and begins counting down, and answers are accepted at any time until it ends.\n4. Starting lives scale with question count: 10 rounds (4 lives), 15 rounds (5 lives), 20 rounds (6 lives), 25 rounds (7 lives), 30 rounds (8 lives).\n5. A correct answer costs nothing; a wrong or missed answer costs one life. Reaching zero eliminates the contestant.\n6. Comeback chance: during the configured rounds only, a surviving contestant below starting lives who gets 4 consecutive correct answers regains 1 life (up to starting lives). Eliminated players cannot return.\n7. No ties ever: if the configured rounds end tied at the top, continuous Decider Rounds begin until only one winner remains, with comeback healing disabled.\n8. Teams mode (2v2 alternating): with 4 contestants (or with bots), teammates alternate in 1v1 duels sharing team lives and a team comeback streak, while questions and options stay completely hidden from waiting teammates until their turn. Spectators cannot see or hear match questions, options or results; only normal conversation remains available.',
  'فترة قراءة السؤال؛ يبدأ المؤقت الفعلي ({seconds} ثانية) بعد {reading} ثوانٍ.':
      'Question reading time; the {seconds}-second timer starts in {reading} seconds.',
  '{count} جولات ({lives} أرواح)': '{count} rounds ({lives} lives)',
  'جولة الحسم {number}': 'Decider Round {number}',
  'رائع! استعدت روحاً (+1) بعد 4 إجابات صحيحة متتالية. رصيدك الآن {score}.':
      'Awesome! You regained a life (+1) after 4 correct answers in a row. Your score is now {score}.',
  'استعاد {name} روحاً (+1) بعد 4 إجابات صحيحة متتالية!':
      '{name} regained a life (+1) after 4 correct answers in a row!',
  'انتهت الجولات المحددة بتعادل في الصدارة! تبدأ الآن جولات الحسم بلا تعادل، وتُعطّل استعادة الأرواح حتى يُحسم الفائز.':
      'The configured rounds ended tied at the top! Decider rounds now begin with no ties allowed and comeback healing disabled until a sole winner stands.',
  'تعادل في اللحظة الحاسمة! تبقى لكل منكما روح واحدة لجولة حسم جديدة.':
      'Clutch tie! Both remain with one life for another decider round.',
  'جولات الحسم — دون عودة أرواح حتى حسم الفائز':
      'Decider rounds — comeback disabled until a winner is crowned',
  'الأرواح: {lives} / {max}': 'Lives: {lives} / {max}',
  'سلسلة العودة: {streak} / 4': 'Comeback streak: {streak} / 4',
  'انتهت المباراة دون فائز: نفدت نقاط بقاء الجميع.':
      'The match ended without a winner: everyone ran out of survival points.',
  'اللعبة تدعم من 2 إلى 4 لاعبين. يرجى إضافة بوت أو انتظار انضمام لاعب آخر.':
      'This game supports 2 to 4 players. Please add a bot or wait for another player to join.',
  'اللعبة تدعم من 2 إلى 4 لاعبين فقط. يرجى من اللاعبين الزائدين تفعيل وضع المتفرج.':
      'This game only supports 2 to 4 players. Excess players must enable spectator mode.',
  'وضع الفرق 2 ضد 2 يحتاج إلى 4 متسابقين (لاعبين أو بوتات).':
      'Teams 2v2 mode requires 4 contestants (players or bots).',
  'تشكيل الفريق غير صالح؛ اختر زميلاً واحداً من بين المتسابقين الأربعة.':
      'Invalid team setup; pick one teammate from the four contestants.',
  'ليس دورك في هذه المواجهة؛ انتظر دورك.':
      'It is not your turn in this duel; wait for your turn.',
  'يرجى اختيار زميلك في الفريق أولاً.': 'Please choose your teammate first.',
  'نظام اللعب': 'Game mode',
  'فردي (كل لاعب لنفسه)': 'Solo (free-for-all)',
  'فرق 2 ضد 2 بالتناوب': 'Teams 2v2 (alternating)',
  'مواجهات ثنائية متناوبة مع إخفاء الأسئلة عن المنتظرين':
      'Alternating 1v1 duels with questions hidden from waiting teammates',
  'يتطلب 4 متسابقين (لاعبين أو بوتات)': 'Requires 4 contestants (players or bots)',
  'الزميل في الفريق': 'Teammate',
  'الخصم': 'Opponent',
  'دورك الآن! أنت ضد {opponent}': 'Your turn now! You vs {opponent}',
  'جولة الحسم {number}! دورك الآن ضد {opponent}':
      'Decider Round {number}! Your turn now vs {opponent}',
  'المواجهة الآن: {first} ضد {second}. انتظر دورك.':
      'Current duel: {first} vs {second}. Wait for your turn.',
  '{first} ضد {second}': '{first} vs {second}',
  'انتظر دورك': 'Wait for your turn',
  'دور مواجهة أخرى — انتظر دورك': 'Another duel in progress — wait for your turn',
  'السؤال مخفي عنك في هذه الجولة؛ انتظر دورك.':
      'The question is hidden from you this round; wait for your turn.',
  'رائع! استعاد فريقك روحاً (+1) بعد 4 إجابات صحيحة متتالية. رصيد فريقك الآن {score}.':
      'Awesome! Your team regained a life (+1) after 4 correct answers in a row. Your team score is now {score}.',
  'استعاد فريق {name} روحاً (+1) بعد 4 إجابات صحيحة متتالية!':
      '{name} regained a life (+1) after 4 correct answers in a row!',
  'أرواح الفرق: {scores}': 'Team lives: {scores}',
  'أرواح فريقك: {lives} / {max}': 'Your team lives: {lives} / {max}',
  'فريق الخصم: {lives} / {max}': 'Opponent team lives: {lives} / {max}',
  'انتهت المباراة! الفريق الفائز هو {winner} برصيد {score} نقطة.':
      'Match ended! The winning team is {winner} with {score} points.',

  '{name}: {count} رسالة غير مقروءة. {message}':
      '{name}: {count} unread messages. {message}',
  'أصبحت الغرفة خاصة.': 'The room is now private.',
  'أصبحت الغرفة عامة.': 'The room is now public.',
  'أصبحت الغرفة خاصة بالاستئذان.': 'The room now requires approval to enter.',
  'أصبحت الغرفة خاصة بكلمة مرور.': 'The room is now private with a password.',
  'تعذر تغيير خصوصية الغرفة. حاول مرة أخرى.':
      'Unable to change room privacy. Please try again.',
  'قام مالك الغرفة بإجراء إشراف على الغرفة.':
      'The room owner applied a moderation action to the room.',
  'تعذر تحميل الرسائل الخاصة. حاول مرة أخرى.':
      'Unable to load private messages. Please try again.',
  'رسائل غرفة {room}': 'Messages in {room}',
  'غرفة دردشة': 'Chat room',
  'غرفة كرة الهدف {room}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Goalball room {room}. Members: {count}. Long press to view room members.',
  'الدولة مطلوبة للمتابعة.': 'Country is required to continue.',
  'تاريخ الانضمام إلى GamePlanet': 'Joined GamePlanet',
  'غير متاح': 'Unavailable',
  'لا توجد رسائل للغرفة النشطة لعرضها حالياً.':
      'There are no messages for the active room to show right now.',
  'لا يمكنك الانضمام إلى هذه الغرفة لأن مالكها قام بحظرك.':
      'You cannot join this room because its owner has blocked you.',
  'هذا ملفك الشخصي. لا يمكن فتحه من قائمة أعضاء الغرفة.':
      'This is your profile. It cannot be opened from the room member list.',
  'لا يمكنك التفاعل مع هذا المستخدم لأنه قام بحظرك.':
      'You cannot interact with this user because they have blocked you.',
  'تعذر تحميل الملف الشخصي.': 'Unable to load the profile.',
  'تعذر فتح الميكروفون.': 'Unable to open the microphone.',
  'حظر': 'Block',
  'تعذر إكمال العملية. حاول مرة أخرى.':
      'Unable to complete the action. Please try again.',
  'البريد الإلكتروني أو كلمة المرور غير صحيحين.':
      'The email address or password is incorrect.',
  'هذا البريد الإلكتروني مستخدم بالفعل.':
      'This email address is already in use.',
  'كلمة المرور ضعيفة. استخدم 8 أحرف أو أكثر.':
      'The password is weak. Use 8 characters or more.',
  'تعذر الاتصال بالإنترنت. حاول مرة أخرى.':
      'Unable to connect to the internet. Please try again.',
  'طريقة تسجيل الدخول غير مفعلة في Firebase.':
      'This sign-in method is not enabled in Firebase.',
  'لا يوجد حساب مرتبط بهذا البريد الإلكتروني.':
      'No account is associated with this email address.',
  'لم يُضبط رابط خادم الصوت بعد.':
      'The voice server URL has not been configured yet.',
  'يجب تسجيل الدخول قبل فتح المحادثة الصوتية.':
      'You must sign in before opening voice chat.',
  'تعذر التحقق من جلسة المستخدم الصوتية.':
      'Unable to verify the voice session.',
  'استجاب خادم الصوت ببيانات غير صالحة.':
      'The voice server returned invalid data.',
  'انتهت جلسة تسجيل الدخول. سجّل الدخول مجدداً.':
      'Your sign-in session has expired. Please sign in again.',
  'يجب الانضمام إلى الغرفة أولاً قبل فتح المحادثة الصوتية.':
      'Join the room before opening voice chat.',
  'خادم الصوت لم يكتمل إعداده بعد.':
      'The voice server setup is not complete yet.',
  'تعذر التحقق من الغرفة المطلوبة.': 'Unable to verify the requested room.',
  'تعذر الحصول على إذن الصوت لهذه الغرفة.':
      'Unable to obtain voice permission for this room.',
  'تعذر الاتصال بخدمة الصوت الحي.':
      'Unable to connect to the live voice service.',
  'انتهى إذن الصوت وتعذر تجديده.':
      'Voice permission expired and could not be renewed.',
  'لا يمكنك إرسال طلب صداقة إلى حسابك.':
      'You cannot send a friend request to your own account.',
  'هذا اللاعب موجود بالفعل في قائمة أصدقائك.':
      'This player is already in your friends list.',
  'لا يمكن إرسال طلب صداقة إلى هذا اللاعب.':
      'A friend request cannot be sent to this player.',
  'تم إرسال طلب صداقة سابقاً.': 'A friend request has already been sent.',
  'تعذر قبول طلب الصداقة هذا.': 'Unable to accept this friend request.',
  'تعذر رفض طلب الصداقة هذا.': 'Unable to reject this friend request.',
  'لا يمكن المراسلة قبل قبول الصداقة.':
      'Messaging is unavailable until the friendship is accepted.',
  'صديقك غير متصل حالياً.': 'Your friend is currently offline.',
  'تعذر العثور على العضو المطلوب.': 'Unable to find the requested member.',
  'لا يمكنك إرسال رسالة لأنك لم تعد عضواً في الغرفة.':
      'You cannot send a message because you are no longer a room member.',
  'خدمة التذاكر لم تُضبط بعد على الخادم. تواصل مع الإدارة.': 'The ticket service is not configured on the server yet. Contact the administration.',
  'بيانات التذكرة غير صالحة. راجع الحقول ثم حاول.':
      'Ticket data is invalid. Review the fields and try again.',
  'لا يوجد بريد إلكتروني صالح في حسابك لإرسال التذكرة.':
      'No valid email address is available in your account to send the ticket.',
  'مفتاح خدمة البريد غير صالح أو منتهي. تواصل مع الإدارة لتحديثه.': 'The mail-service key is invalid or expired. Contact the administration to update it.',
  'وصلت خدمة البريد إلى الحد المتاح حالياً. حاول لاحقاً.':
      'The mail service has reached its current limit. Try again later.',
  'تعذر إرسال التذكرة إلى الدعم حالياً. حاول لاحقاً.':
      'Unable to send the support ticket right now. Try again later.',
  'تعذر الاتصال بخدمة الدعم. تحقق من الإنترنت ثم حاول مجدداً.': 'Unable to connect to support. Check the internet connection and try again.',
  'محاولات متكررة سريعة. انتظر ثوانٍ معدودة ثم حاول مجدداً.':
      'Too many quick attempts. Wait a few seconds and try again.',
  'نطاق البريد المضبوط على الخادم غير موثّق لدى مزوّد الخدمة. تواصل مع الإدارة.': 'The sender domain configured on the server is not verified with the mail provider. Contact the administration.',
  'وضع البريد التجريبي يسمح بالإرسال إلى بريد حساب Resend فقط. راجع بريد الإدارة المسجل في الخادم.': 'The test-mail mode only allows sending to the Resend account email. Review the administration email configured on the server.',
  'بريد الإدارة المسجّل على الخادم غير صالح. تواصل مع الإدارة.': 'The administration email configured on the server is not valid. Contact the administration.',
  'الموضوع: {topic}': 'Topic: {topic}',
  'عدد الأعضاء: {count}': 'Members: {count}',
  'أعضاء الغرفة': 'Room members',
  'أعضاء غرفة {room}': 'Members of {room}',
  'اضغط مطولاً لعرض أعضاء الغرفة.': 'Long press to view room members.',
  'لا يوجد أعضاء لعرضهم.': 'There are no members to display.',
  'غرفة {room}. الموضوع: {topic}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Room {room}. Topic: {topic}. Members: {count}. Long press to view room members.',
  'تم طرد {name} من الغرفة.': '{name} was removed from the room.',
  'تم حظر {name} من الغرفة.': '{name} was banned from the room.',
  'تم تعيين {name} مالكاً للغرفة.': '{name} was made the room owner.',
  'تم تفعيل وضع المتفرج لـ {name}.': 'Spectator mode was enabled for {name}.',
  'ألغى مالك الغرفة وضع المتفرج لـ {name}.':
      'The room owner disabled spectator mode for {name}.',
  '{names} أرسل رسالة خاصة إليك.': '{names} sent you a private message.',
  '{name} أرسل طلب صداقة إليك.': '{name} sent you a friend request.',
  'الألعاب': 'Games',
  'متاحة': 'Available',
  'قريباً': 'Coming soon',
  'هذه الواجهة ضمن مسار البناء الحالي. ستُستبدل بالوظيفة الكاملة في المرحلة التالية.': 'This screen is part of the current build path. It will be replaced with the complete feature in the next phase.',
  'العودة إلى الصفحة الرئيسية': 'Return to home',
  'البريد الإلكتروني': 'Email address',
  'كلمة المرور': 'Password',
  'هل نسيت كلمة المرور؟': 'Forgot your password?',
  'تسجيل الدخول': 'Sign in',
  'إنشاء الحساب': 'Create account',
  'إنشاء حساب جديد': 'Create a new account',
  'لديك حساب؟ سجّل الدخول': 'Already have an account? Sign in',
  'تسجيل الدخول عبر Google': 'Sign in with Google',
  'عرض الشروط والخصوصية': 'View terms and privacy',
  'استعادة كلمة المرور': 'Reset password',
  'اكتب البريد المسجل في GamePlanet':
      'Enter the email registered with GamePlanet',
  'إلغاء': 'Cancel',
  'إرسال الرابط': 'Send link',
  'جارٍ الإرسال…': 'Sending…',
  'جارٍ المتابعة…': 'Continuing…',
  'أدخل بريداً إلكترونياً صالحاً.': 'Enter a valid email address.',
  'استخدم 8 أحرف على الأقل.': 'Use at least 8 characters.',
  'تابع إلى إكمال الملف الشخصي.': 'Continue to complete your profile.',
  'تم تسجيل الدخول بنجاح.': 'Signed in successfully.',
  'تعذر إكمال تسجيل الدخول. حاول مرة أخرى.':
      'Could not complete sign-in. Try again.',
  'أرسلنا رابط استعادة كلمة المرور إلى بريدك الإلكتروني. افحص البريد الوارد والبريد غير الهام.': 'We sent a password-reset link to your email. Check your inbox and spam folder.',
  'تعذر إرسال رابط الاستعادة. تحقق من الإنترنت ثم حاول مجدداً.': 'Could not send the reset link. Check your internet connection and try again.',
  'تأكيد البريد الإلكتروني': 'Email verification',
  'أرسلنا رابط التحقق إلى {email}. يرجى فتح البريد والضغط على الرابط لتأكيد حسابك والانتقال للخطوة التالية.': 'We sent a verification link to {email}. Please open your email and click the link to verify your account and proceed.',
  'إعادة إرسال الرابط': 'Resend link',
  'يمكنك إعادة الإرسال بعد {time}': 'You can resend in {time}',
  'تم التأكيد ومتابعة': 'Verified, continue',
  'لم يتم تأكيد البريد الإلكتروني بعد. يرجى الضغط على الرابط في رسالتك أولاً.':
      'Email is not verified yet. Please click the link in your email first.',
  'تم تأكيد بريدك الإلكتروني بنجاح!':
      'Your email has been verified successfully!',
  'تمت إعادة إرسال رابط التحقق بنجاح.':
      'Verification link resent successfully.',
  'تغيير البريد أو إلغاء': 'Change email or cancel',
  'يمكنك إعادة الإرسال الآن': 'You can resend now',
  'تعذر إرسال رابط التحقق. تحقق من الإنترنت وحاول مجدداً.': 'Could not send verification link. Check your internet connection and try again.',
  'تعذر التحقق من حالة البريد. تحقق من الإنترنت وحاول مجدداً.': 'Could not check email status. Check your internet connection and try again.',
  'تسجيل Firebase يعمل على Android بعد تثبيت التطبيق، وليس في نسخة سطح المكتب التجريبية.': 'Firebase sign-in works on Android after installing the app, not in the desktop preview.',
  'إعداد Firebase غير متاح حالياً. {message}':
      'Firebase setup is currently unavailable. {message}',
  'رجوع': 'Back',
  'إعادة المحاولة': 'Try again',
  'نعم': 'Yes',
  'لا': 'No',
  'موافق': 'OK',
  'حفظ': 'Save',
  'حذف': 'Delete',
  'إغلاق': 'Close',
  'فتح القائمة': 'Open menu',
  'إغلاق القائمة': 'Close menu',
  'متصل الآن': 'Online now',
  'جار التحقق من الاتصال': 'Checking connection',
  'غير متصل': 'Offline',
  'الأصدقاء المتصلون': 'Online friends',
  'إنشاء غرفة': 'Create a room',
  'الانضمام إلى غرفة': 'Join a room',
  'الغرف المحفوظة': 'Saved rooms',
  'الرسائل': 'Messages',
  'اضغط للفتح': 'Tap to open',
  'تأكيد': 'Confirm',
  'اختر تاريخ الميلاد': 'Choose date of birth',
  'تم اختيار تاريخ الميلاد.': 'Date of birth selected.',
  'يرجى إكمال جميع الحقول المطلوبة.': 'Complete all required fields.',
  'اكتمل ملفك الشخصي بنجاح.': 'Your profile is complete.',
  'تعذر حفظ الملف الشخصي. تحقق من اتصالك ثم حاول مرة أخرى.':
      'Could not save your profile. Check your connection and try again.',
  'أكمل ملفك الشخصي': 'Complete your profile',
  'هذه المعلومات تساعد اللاعبين على التعرف إليك داخل الغرف.':
      'This information helps players recognize you in rooms.',
  'الاسم الظاهر في الغرف': 'Display name in rooms',
  'بين حرفين و15 حرفاً.': 'Between 2 and 15 characters.',
  'اسم المستخدم أو المعرّف': 'Username or handle',
  'أحرف إنجليزية أو أرقام أو شرطة سفلية فقط.':
      'English letters, numbers, or underscores only.',
  'الجنس': 'Gender',
  'ذكر': 'Male',
  'أنثى': 'Female',
  'أفضل عدم الإجابة': 'Prefer not to say',
  'اختر الجنس للمتابعة.': 'Choose a gender to continue.',
  'اختيار تاريخ الميلاد': 'Select date of birth',
  'تغيير تاريخ الميلاد': 'Change date of birth',
  'تم اختيار تاريخ الميلاد': 'Date of birth selected',
  'تاريخ الميلاد مطلوب للمتابعة.': 'Date of birth is required to continue.',
  'النبذة الشخصية (اختياري)': 'Bio (optional)',
  'الدولة (اختياري)': 'Country (optional)',
  'تظهر في ملفك العام للاعبين الآخرين.':
      'Shown to other players on your public profile.',
  'جارٍ الحفظ…': 'Saving…',
  'هيا إلى GamePlanet': 'Enter GamePlanet',
  'يجب أن يكون الاسم بين حرفين و15 حرفاً.':
      'The name must be between 2 and 15 characters.',
  'استخدم من 3 إلى 15 حرفاً إنجليزياً أو رقماً أو شرطة سفلية.':
      'Use 3 to 15 English letters, numbers, or underscores.',
  'لا يوجد اتصال بالإنترنت. شغّل الإنترنت ثم أعد المحاولة.':
      'No internet connection. Turn on the internet and try again.',
  'فشل الدخول. يرجى المحاولة مجدداً بعد التأكد من اتصال الإنترنت.':
      'Sign-in failed. Check your internet connection and try again.',
  'مرحباً بكم في GamePlanet. جاري الدخول إلى اللعبة، يرجى الانتظار.':
      'Welcome to GamePlanet. Entering the game, please wait.',
  'مرحباً بكم في GamePlanet': 'Welcome to GamePlanet',
  'جاري الدخول إلى اللعبة، يرجى الانتظار.': 'Entering the game, please wait.',
  'مغادرة GamePlanet': 'Leave GamePlanet',
  'هل تريد مغادرة GamePlanet؟': 'Do you want to leave GamePlanet?',
  'زمن الاستجابة: {latency} مللي ثانية': 'Latency: {latency} ms',
  'زمن الاستجابة: جار القياس': 'Latency: measuring',
  'زمن الاستجابة: غير متصل': 'Latency: offline',
  'الصفحة الرئيسية': 'Home',
  'الملف الشخصي': 'Profile',
  'الأصدقاء': 'Friends',
  'الإعدادات': 'Settings',
  'التبويب الحالي': 'Current tab',
  'اختر تبويباً': 'Choose a tab',
  'المحدَّد حالياً': 'currently selected',
  'التبويب: {tab}.': 'Tab: {tab}.',
  'وضع المتفرج للألعاب': 'Game spectator mode',
  'فعّله مالك الغرفة لك. ستخرج من دائرة اللعبة فقط، والصوت يعمل كالمعتاد.': 'The room owner enabled it for you. You will only leave the game rotation; voice works normally.',
  'يستخدم لأهلية الألعاب المستقبلية فقط، ولا يؤثر في الميكروفون أو الاستماع.': 'Used only for future-game eligibility. It does not affect the microphone or listening.',
  'لا يمكنك إلغاء وضع المتفرج لأن مالك الغرفة فعّله لك.': 'You cannot disable spectator mode because the room owner enabled it for you.',
  'المساعدة والدعم': 'Help and support',
  'سياسة الخصوصية والشروط': 'Privacy policy and terms',
  'تسجيل الخروج': 'Sign out',
  'انضممت إلى الغرفة {room}.': 'You joined {room}.',
  'تم فتح الباب. دخلت الغرفة {room}.': 'The door opened. You entered {room}.',
  'أنت محظور من هذه الغرفة.': 'You are banned from this room.',
  'لم تعد هذه الغرفة متاحة.': 'This room is no longer available.',
  'تعذر الانضمام إلى الغرفة. تحقق من اتصالك أو انشر قواعد الغرف الجديدة ثم حاول مرة أخرى.': 'Could not join the room. Check your connection or publish the new room rules, then try again.',
  'غرفة خاصة': 'Private room',
  'خيارات الخصوصية': 'Privacy options',
  'هل تريد دق باب الغرفة {room}؟': 'Do you want to knock on {room}?',
  'دق الباب': 'Knock',
  'تم دق الباب. يرجى انتظار المالك ريثما يفتح لك الباب.':
      'You knocked. Please wait for the owner to open the door.',
  'تعذر إرسال طلب الدخول. حاول مرة أخرى.':
      'Could not send the join request. Try again.',
  'رفض مالك الغرفة طلب الدخول.': 'The room owner declined the join request.',
  'غرف الدردشة': 'Chat rooms',
  'غرف الدردشة: {count}': 'Chat rooms: {count}',
  'لا توجد غرف محفوظة.': 'There are no saved rooms.',
  'لا توجد غرف دردشة.': 'There are no chat rooms.',
  'لا يوجد أعضاء حالياً': 'No members yet',
  'مع {members}': 'With {members}',
  'غرفة {room}. جار الانضمام إلى الغرفة.': 'Room {room}. Joining the room.',
  'غرفة {room}. يجري دق الباب، يرجى الانتظار.':
      'Room {room}. Knocking, please wait.',
  'غرفة {room}. يرجى انتظار المالك ريثما يفتح لك الباب.':
      'Room {room}. Please wait for the owner to open the door.',
  'غرفة {room}. {count} أعضاء. {members}':
      'Room {room}. {count} members. {members}',
  'غرفة {room}': 'Room {room}',
  'جار الانضمام إلى الغرفة.': 'Joining the room.',
  'يجري دق الباب، يرجى الانتظار.': 'Knocking, please wait.',
  'يرجى انتظار المالك ريثما يفتح لك الباب.':
      'Please wait for the owner to open the door.',
  '{count} أعضاء · {members}': '{count} members · {members}',
  'اختيار نوع الغرفة.': 'Choose a room type.',
  'اسم الغرفة.': 'Room name.',
  'اسم الغرفة من حرف إلى 20 حرفاً.':
      'The room name must be 1 to 20 characters.',
  'اختر موضوع الغرفة.': 'Choose a room topic.',
  'اختر موضوعاً للغرفة أو اكتب موضوعاً خاصاً.':
      'Choose a room topic or write a custom one.',
  'تم إنشاء طاولة الدردشة.': 'Chat table created.',
  'اسم الغرفة': 'Room name',
  'موضوع الغرفة': 'Room topic',
  'اكتب اسم الغرفة أو استخدم اسمك.': 'Enter a room name or use your own name.',
  'طاولة دردشة': 'Chat table',
  'استخدام اسمي': 'Use my name',
  'متابعة': 'Continue',
  'عام': 'General',
  'سياسة': 'Politics',
  'إسلام': 'Islam',
  'علوم': 'Science',
  'لغات': 'Languages',
  'اجتماعي': 'Social',
  'نفسي': 'Well-being',
  'موضوع خاص': 'Custom topic',
  'خاص': 'Custom',
  'اكتب موضوعك': 'Write your topic',
  'هيا إلى الغرفة': 'Enter the room',
  'إعدادات الدردشة الصوتية': 'Voice chat settings',
  'إعدادات الدردشة الكتابية': 'Text chat settings',
  'هذه الإعدادات متاحة لمالك الغرفة فقط.':
      'These settings are available only to the room owner.',
  'تم إلغاء كتم جميع الأعضاء.': 'All members have been unmuted.',
  'تم كتم جميع الأعضاء. المالك وحده يستطيع التحدث.':
      'All members have been muted. Only the owner can speak.',
  'تم السماح لجميع الأعضاء بالكتابة.': 'All members can write now.',
  'تم تعطيل الدردشة الكتابية لجميع الأعضاء. المالك وحده يستطيع الكتابة.':
      'Text chat was disabled for all members. Only the owner can write.',
  'إلغاء كتم الكل': 'Unmute all',
  'كتم الكل': 'Mute all',
  'السماح للكل بالكتابة': 'Allow everyone to write',
  'منع الكل من الكتابة': 'Block everyone from writing',
  'لا يوجد أعضاء آخرون لإدارتهم.': 'There are no other members to manage.',
  'تم كتم {name}.': '{name} has been muted.',
  'تم إلغاء كتم {name}.': '{name} has been unmuted.',
  'تم منع {name} من الكتابة.': '{name} has been blocked from writing.',
  'تم السماح لـ {name} بالكتابة.': '{name} can write now.',
  'إلغاء كتم {name}': 'Unmute {name}',
  'كتم {name}': 'Mute {name}',
  'السماح لـ {name} بالكتابة': 'Allow {name} to write',
  'منع {name} من الكتابة': 'Block {name} from writing',
  'غرفة الدردشة': 'Chat room',
  'هذه الغرفة لم تعد متاحة.': 'This room is no longer available.',
  'إجراءات الغرفة': 'Room actions',
  'كيفية لعب اللعبة': 'How to play the game',
  'بدء اللعبة': 'Start game',
  'إضافة بوت': 'Add bot',
  'من في الغرفة': 'Who is in the room',
  'جعل الغرفة خاصة': 'Make room private',
  'جعل الغرفة عامة': 'Make room public',
  'تغيير موضوع الغرفة': 'Change room topic',
  'مغادرة الغرفة': 'Leave room',
  'قائمة المحظورين': 'Blocked members',
  'عدد المحظورين: {count}': 'Blocked members: {count}',
  'لا يوجد أعضاء محظورون.': 'There are no blocked members.',
  'فك الحظر': 'Unblock',
  'هل تريد فك الحظر عن {name}؟': 'Do you want to unblock {name}?',
  'هناك أحد يدق': 'Someone is knocking',
  'فتح الباب': 'Open door',
  'هل تريد فتح الباب لـ {name}؟': 'Do you want to open the door for {name}?',
  'تجاهل': 'Ignore',
  'تعيين مالك الغرفة': 'Assign room owner',
  'هل تريد تعيين {name} مالكاً للغرفة؟':
      'Do you want to make {name} the room owner?',
  'تعيينه مالكاً': 'Make owner',
  'إسكات': 'Mute',
  'سماع': 'Unmute',
  'تم إسكات {name}. لن تسمع صوته.':
      'Muted {name}. You will no longer hear them.',
  'تم رفع الإسكات عن {name}.': 'Unmuted {name}.',
  'لا يمكنك إسكات نفسك.': 'You cannot mute yourself.',
  'لا يمكن إسكات البوتات.': 'Bots cannot be muted.',
  'تعذر إسكات هذا العضو. حاول مرة أخرى.':
      'Could not mute this member. Please try again.',
  'طرد من الغرفة': 'Remove from room',
  'هل تريد طرد {name} من الغرفة؟':
      'Do you want to remove {name} from the room?',
  'طرده من الغرفة': 'Remove from room',
  'حظر من الغرفة': 'Ban from room',
  'سيُطرد {name} ولن يستطيع الانضمام مجدداً. هل تريد المتابعة؟': '{name} will be removed and will not be able to join again. Do you want to continue?',
  'حظره من الغرفة': 'Ban from room',
  'إلغاء وضع المتفرج': 'Disable spectator mode',
  'تفعيل وضع المتفرج': 'Enable spectator mode',
  'عرض الملف الشخصي': 'View profile',
  'مالك الغرفة': 'Room owner',
  'عضو': 'Member',
  'داخل الدردشة الصوتية': 'In voice chat',
  'داخل الدردشة الصوتية · يتحدث': 'In voice chat · Speaking',
  'داخل الدردشة الصوتية · صامت': 'In voice chat · Silent',
  'داخل الدردشة الصوتية · الميكروفون مغلق': 'In voice chat · Microphone muted',
  'داخل الدردشة الصوتية · الميكروفون مكتوم من المالك':
      'In voice chat · Muted by owner',
  'فقد الاتصال بالدردشة الصوتية': 'Lost voice-chat connection',
  'خارج الدردشة الصوتية': 'Outside voice chat',
  'وضع المتفرج': 'Spectator mode',
  'وضع المتفرج المفرود': 'Forced spectator mode',
  'لا يمكن تفعيل وضع المتفرج لأنك خارج غرفة.':
      'You cannot enable spectator mode because you are outside a room.',
  'لا يمكن تفعيل وضع المتفرج أثناء المباراة.':
      'You cannot enable spectator mode during a match.',
  'الميكروفون مكتوم من المالك': 'Microphone muted by owner',
  'الدردشة الكتابية معطلة': 'Text chat disabled',
  'انضممت إلى الدردشة الصوتية للاستماع فقط. لا يمكنك فتح الميكروفون لأن مالك الغرفة كتمك.': 'You joined voice chat to listen only. You cannot open your microphone because the room owner muted you.',
  'انضممت إلى الدردشة الصوتية وتم فتح الميكروفون تلقائياً.':
      'You joined voice chat and your microphone opened automatically.',
  'انضممت إلى الدردشة الصوتية. الميككروفون مغلق، اضغط فتح الميكروفون عندما تكون مستعداً.': 'You joined voice chat. The microphone is off; tap Open microphone when you are ready.',
  'لا يمكنك فتح الميكروفون الآن لأن مالك الغرفة كتمك.':
      'You cannot open the microphone because the room owner muted you.',
  'تم فتح الميكروفون.': 'Microphone opened.',
  'تم إغلاق الميكروفون.': 'Microphone closed.',
  'تعذر تغيير حالة الميكروفون. الاتصال الصوتي غير مستقر.':
      'Could not change the microphone. The voice connection is unstable.',
  'تعذر تغيير حالة الميكروفون. حاول مجدداً.':
      'Could not change the microphone. Please try again.',
  'أنت غير منضم إلى الدردشة الصوتية.': 'You are not in voice chat.',
  'خرجت من الدردشة الصوتية.': 'You left voice chat.',
  'انضم {names} إلى الغرفة.': '{names} joined the room.',
  'فتح مالك الغرفة الباب. دخل {names} إلى الغرفة.':
      'The room owner opened the door. {names} entered the room.',
  'غادر {names} الغرفة.': '{names} left the room.',
  '{name} استعاد الاتصال بالدردشة الصوتية.':
      '{name} restored the voice-chat connection.',
  '{name} انضم إلى الدردشة الصوتية.': '{name} joined voice chat.',
  '{name} فقد الاتصال بالدردشة الصوتية.':
      '{name} lost the voice-chat connection.',
  '{name} خرج من الدردشة الصوتية.': '{name} left voice chat.',
  'قام مالك الغرفة بكتم ميكروفونك.': 'The room owner muted your microphone.',
  'ألغى مالك الغرفة كتم ميكروفونك. اضغط فتح الميكروفون عندما تكون مستعداً.': 'The room owner unmuted your microphone. Tap Open microphone when you are ready.',
  'استعاد التطبيق الاتصال بخادم GamePlanet.':
      'GamePlanet restored its server connection.',
  'فقد التطبيق الاتصال بخادم GamePlanet.':
      'GamePlanet lost its server connection.',
  'تمت إزالتك من الغرفة بواسطة المالك.': 'The owner removed you from the room.',
  'أغلق مالك الغرفة هذه الغرفة.': 'The room owner closed this room.',
  'هناك شخص يدق. افتح زر هناك أحد يدق لمراجعة الطلب.': 'Someone is knocking. Open the Someone is knocking button to review the request.',
  '{name} يدق الباب.': '{name} is knocking at the door.',
  'هناك {count} أشخاص يدقون الباب.': '{count} people are knocking at the door.',
  'اضغط زر هناك أحد يدق لمراجعة الطلب.':
      'Press the Someone is knocking button to review the request.',
  'غادر الداقّ الباب.': 'The person at the door has left.',
  'هناك أحد يدق: {count}. اضغط لفتح الباب.':
      'Someone is knocking: {count}. Press to open the door.',
  'فتح الباب من صلاحيات مالك الغرفة وحده.':
      'Only the room owner can open the door.',
  '{name} يدق الباب. فتح الباب من صلاحيات مالك الغرفة وحده.':
      '{name} is knocking at the door. Only the room owner can open it.',
  'أرسلت رسالة: {message}': 'You sent a message: {message}',
  'رسالة من {name}: {message}': 'Message from {name}: {message}',
  'بصفتك مالك الغرفة، ستُحذف الغرفة نهائياً. هل تريد المتابعة؟': 'As the room owner, the room will be deleted permanently. Do you want to continue?',
  'هل تريد مغادرة الغرفة؟': 'Do you want to leave the room?',
  'أنت لست عضواً في هذه الغرفة.': 'You are not a member of this room.',
  'انضمام إلى الدردشة الصوتية': 'Join voice chat',
  'الميكروفون مكتم بواسطة مالك الغرفة': 'Microphone muted by room owner',
  'إغلاق الميكروفون': 'Close microphone',
  'فتح الميكروفون': 'Open microphone',
  'اضغط للانضمام إلى الدردشة الصوتية.': 'Tap to join voice chat.',
  'لا يمكن فتح الميكروفون حتى يلغي مالك الغرفة الكتم. اضغط مطولاً للخروج من الدردشة الصوتية.': 'You cannot open the microphone until the owner unmutes you. Long press to leave voice chat.',
  'اضغط لتغيير حالة الميكروفون. اضغط مطولاً للخروج من الدردشة الصوتية.':
      'Tap to change microphone state. Long press to leave voice chat.',
  'غير منضم للصوت': 'Not in voice chat',
  'تم الكتم بواسطة المالك': 'Muted by owner',
  'الميكروفون مفتوح الآن': 'Microphone is open',
  'الميكروفون مغلق': 'Microphone is off',
  'هناك أحد يدق: {count}': 'Someone is knocking: {count}',
  'يجب تسجيل الدخول لفتح قائمة الأصدقاء.': 'Sign in to open your friends list.',
  'الطلبات المستلمة': 'Received requests',
  'الطلبات المرسلة': 'Sent requests',
  'المحظورون': 'Blocked',
  'تعذر مزامنة قائمة الأصدقاء.': 'Could not sync your friends list.',
  'لا يوجد أصدقاء مضافون حتى الآن.': 'You have no added friends yet.',
  'لا توجد طلبات صداقة مرسلة.': 'There are no sent friend requests.',
  'لا توجد طلبات صداقة مستلمة.': 'There are no received friend requests.',
  'لا توجد حسابات محظورة.': 'There are no blocked accounts.',
  '{name}. {presence}. عرض الملف أو إرسال رسالة.':
      '{name}. {presence}. View profile or send a message.',
  '{name}. عرض الملف الشخصي.': '{name}. View profile.',
  'إرسال رسالة إلى {name}': 'Send a message to {name}',
  'قبول طلب الصداقة': 'Accept friend request',
  'رفض طلب الصداقة': 'Decline friend request',
  'تم قبول {name} صديقاً.': '{name} is now your friend.',
  'تم رفض طلب الصداقة.': 'Friend request declined.',
  'تم فك الحظر.': 'User unblocked.',
  'غير متاح حالياً': 'Unavailable now',
  'يجب تسجيل الدخول لفتح الرسائل.': 'Sign in to open messages.',
  'رسائل الغرف': 'Room messages',
  'الرسائل الخاصة': 'Private messages',
  'يجب تسجيل الدخول لعرض رسائل الغرف.': 'Sign in to view room messages.',
  'لا توجد رسائل غرف لعرضها حالياً.':
      'There are no room messages to show right now.',
  'جار تحميل رسائل الغرفة.': 'Loading room messages.',
  'لا توجد رسائل في هذه الغرفة حتى الآن.':
      'There are no messages in this room yet.',
  '{name}: {message}': '{name}: {message}',
  'رسائل غرفة {room}. {preview}': 'Messages for {room}. {preview}',
  '{count} رسالة غير مقروءة. {message}': '{count} unread messages. {message}',
  '{count} رسالة غير مقروءة · {message}': '{count} unread messages · {message}',
  'لا توجد رسائل خاصة لعرضها حالياً.':
      'There are no private messages to show right now.',
  'لا توجد رسائل خاصة حتى الآن.': 'There are no private messages yet.',
  'مستويات الصوت': 'Sound levels',
  'الدردشة الصوتية': 'Voice chat',
  'الحساب': 'Account',
  'لغة التطبيق': 'App language',
  'يتغير التطبيق وقارئ الشاشة إلى اللغة المختارة.':
      'The app and screen reader change to the selected language.',
  'مظهر التطبيق': 'App appearance',
  'اختر الوضع الذي يناسبك. يُحفظ اختيارك تلقائياً.': 'Choose the appearance that suits you. Your choice is saved automatically.',
  'تم تفعيل الوضع الداكن.': 'Dark mode enabled.',
  'تم تفعيل الوضع الفاتح.': 'Light mode enabled.',
  'الوضع الداكن السينمائي': 'Cinematic dark mode',
  'الوضع الفاتح الواضح': 'Clear light mode',
  'السماح بالعمل في الخلفية': 'Allow background activity',
  'يسمح باستمرار المحادثة الصوتية النشطة عند الانتقال إلى تطبيق آخر. لا يعمل هذا الخيار من دون دخولك فعلياً إلى محادثة صوتية.': 'Allows an active voice chat to continue when you switch to another app. This option has no effect unless you actually join a voice chat.',
  'تم السماح للتطبيق بالعمل في الخلفية.': 'The app may run in the background.',
  'لم يمنح النظام إذن العمل في الخلفية.':
      'The system did not grant background permission.',
  'اختر لغة التطبيق': 'Choose app language',
  'تم تغيير لغة التطبيق إلى {language}.': 'App language changed to {language}.',
  'مستوى صوت الألعاب': 'Game volume',
  'مستوى صوت المحادثات': 'Chat volume',
  '{label}: {value} بالمئة': '{label}: {value} percent',
  '{value} بالمئة': '{value} percent',
  'تفعيل الميكروفون تلقائياً': 'Enable microphone automatically',
  'عند دخول غرفة صوتية. يمكنك إيقافه في أي وقت.':
      'When joining a voice room. You can turn it off at any time.',
  'تنبيه عند مغادرة الغرفة': 'Warn before leaving a room',
  'يطلب منك التطبيق التأكيد قبل مغادرة الغرفة.':
      'The app asks you to confirm before leaving a room.',
  'حذف الحساب': 'Delete account',
  'الحذف النهائي لا يمكن التراجع عنه. لن يُنفّذ في نسخة الواجهة قبل ربط الخدمة الآمنة بالخادم.': 'Permanent deletion cannot be undone. It is not available until the secure service is connected to the server.',
  'سيُتاح الحذف النهائي بعد ربط الخادم والتحقق من الهوية.': 'Permanent deletion will be available after server integration and identity verification.',
  'فهمت': 'I understand',
  'حذف حسابك نهائياً': 'Permanently delete your account',
  'تم تسجيل الخروج.': 'Signed out.',
  'إنشاء تذكرة دعم': 'Create support ticket',
  'مرحباً بكم في دعم التذاكر': 'Welcome to ticket support',
  'نوع التذكرة': 'Ticket type',
  'اختر نوع التذكرة.': 'Choose a ticket type.',
  'عنوان التذكرة': 'Ticket subject',
  'العنوان من حرف إلى 15 حرفاً.':
      'The subject must contain 1 to 15 characters.',
  'وصف تفصيلي للتذكرة': 'Detailed ticket description',
  'بين 100 و300 حرف.': 'Between 100 and 300 characters.',
  'الوصف يجب أن يكون بين 100 و300 حرف.':
      'The description must contain 100 to 300 characters.',
  'جار إرسال التذكرة': 'Sending ticket',
  'إرسال التذكرة': 'Send ticket',
  'يرجى إكمال نوع التذكرة وجميع الحقول المطلوبة.':
      'Complete the ticket type and all required fields.',
  'تم إرسال تذكرتك بنجاح.': 'Your ticket was sent successfully.',
  'اقتراح': 'Suggestion',
  'مشكلة في التطبيق': 'App problem',
  'الإبلاغ عن مستخدم': 'Report a user',
  'إبلاغ عن {name}': 'Report about {name}',
  'إرفاق دليل': 'Attach evidence',
  'دليل البلاغ': 'Report evidence',
  'منك': 'From you',
  'منه': 'From them',
  'محددة': 'selected',
  'غير مختارة': 'not selected',
  // تلميحا صفّ الاختيار. **وكانا ناقصين من اللغات الثلاث** فلا يسمع
  // مستخدم الإنجليزية والفرنسية والإسبانية إلا العربي — وهذا أسوأ من غياب
  // الميزة: يسمع كلاماً لا يفهمه في وسط تشغيل لا يعرف كيف يوقفه.
  // أمسكهما `audit_missing_keys.py`، وهما **التلميحان لا النصّان المرئيان**:
  // ما يقرؤه قارئ الشاشة هو الذي يجب أن يُترجَم، لا ما يُرى.
  'اضغط مرتين للتحديد، واضغط مطوّلاً للتشغيل.':
      'Double-tap to select, press and hold to play.',
  'اضغط مرتين للتحديد أو لإلغائه.': 'Double-tap to select or deselect.',
  'اخترت {count} رسالة.': 'You selected {count} message(s).',
  'لم تختر أي رسالة بعد.': 'You have not selected any message yet.',
  'عدد الرسائل المختارة كثير. أرفق ما يكفي لإظهار ما جرى.':
      'Too many messages selected. Attach only what shows what happened.',
  'الدليل المختار طويل. أرفق رسائل أقل.':
      'The selected evidence is too long. Attach fewer messages.',
  'لا توجد رسائل بينكما لإرفاقها.':
      'There are no messages between you to attach.',
  'تعذر تحميل الرسائل. حاول مرة أخرى.':
      'Could not load the messages. Please try again.',
  'رسالة بلا نصّ': 'Message without text',
  'جارٍ التحميل': 'Loading',
  'يجب تسجيل الدخول للمتابعة.': 'You must sign in to continue.',
  'لا يمكنك الإبلاغ عن نفسك.': 'You cannot report yourself.',
  'أضف وصفاً لما جرى قبل الإبلاغ.':
      'Add a description of what happened before reporting.',
  'لا توجد رسالة صوتية واحدة بين المختارات.':
      'There is not a single voice message among the selection.',
  'تم حفظ تذكرتك، لكن {count} مقطعاً صوتياً تعذر إرفاقه. باقي الدليل مرفق.': 'Your ticket was saved, but {count} voice clip(s) could not be attached. The rest of the evidence is attached.',
  'تشغيل الدليل الصوتي': 'Play the voice evidence',
  'تعذر تشغيل الدليل الصوتي.': 'Could not play the voice evidence.',
  'مقطع صوتي · {seconds} ثانية': 'Voice clip · {seconds} second(s)',
  'الدليل الصوتي المرفق ({count})': 'Attached voice evidence ({count})',
  'اضغط تشغيل لتسمع المقطع الذي أرفقه المُبلِّغ.':
      'Press play to hear the clip the reporter attached.',
  'مقطع {number} من الأدلة': 'Evidence clip {number}',
  'سيُرفق معها {count} رسالة مجاورة للسياق، وستُوسَم [سياق].': '{count} neighbouring message(s) will be attached for context and marked [context].',
  'مشاكل الحسابات': 'Account problems',
  'لا يمكنك إرسال رسالة لأن مالك الغرفة عطّل الدردشة الكتابية عنك.': 'You cannot send a message because the room owner disabled text chat for you.',
  'لا يمكن أن تتجاوز الرسالة الخاصة 300 حرفاً.':
      'A private message cannot exceed 300 characters.',
  'لا يمكن أن تتجاوز رسالة الغرفة 300 حرفاً.':
      'A room message cannot exceed 300 characters.',
  'تم إرسال الرسالة بنجاح.': 'Message sent successfully.',
  'تعذر تحميل الرسائل.': 'Could not load messages.',
  'لا توجد رسائل.': 'There are no messages.',
  'العودة إلى الغرفة': 'Return to room',
  'لا توجد جلسة مستخدم.': 'There is no user session.',
  'الاسم': 'Name',
  'اسم المستخدم': 'Username',
  'لا توجد نبذة بعد.': 'There is no bio yet.',
  'تعديل الملف الشخصي': 'Edit profile',
  'تعديل تاريخ الميلاد': 'Edit date of birth',
  'تم حفظ تعديلات الملف الشخصي.': 'Profile changes saved.',
  'تعذر حفظ تعديلات الملف الشخصي. حاول مرة أخرى.':
      'Could not save profile changes. Try again.',
  'الاسم الظاهر': 'Display name',
  'غير قابل للتعديل': 'Cannot be edited',
  'لا يمكن تعديله بعد إنشاء الحساب.':
      'It cannot be changed after account creation.',
  'تاريخ الميلاد: {date}': 'Date of birth: {date}',
  'النبذة الشخصية': 'Personal bio',
  'حفظ التعديلات': 'Save changes',
  'الدعم والتذاكر': 'Support and tickets',
  'تذاكري السابقة': 'My previous tickets',
  'لا توجد تذاكر دعم سابقة.': 'There are no previous support tickets.',
  'قيد المراجعة': 'Under review',
  'تمت المعالجة': 'Resolved',
  'تاريخ السريان: 18 أغسطس 2026. تشرح هذه الصفحة كيفية استخدام GamePlanet لبياناتك وقواعد استعمال الخدمة. باستخدام التطبيق أو إنشاء حساب، توافق على هذه السياسة والشروط ضمن الحدود التي تسمح بها القوانين المطبقة في بلدك.': 'Effective date: August 18, 2026. This page explains how GamePlanet uses your data and the rules for using the service. By using the app or creating an account, you agree to this policy and these terms to the extent permitted by the laws that apply in your country.',
  'GamePlanet منصة اجتماعية صوتية موجهة لتجربة قابلة للاستخدام مع قارئات الشاشة. تتيح إنشاء غرف دردشة والانضمام إليها، وإدارة الملف الشخصي، وإرسال الرسائل النصية، وطلب الدعم. قد تضاف ألعاب أو محادثة صوتية حية في إصدارات لاحقة بعد تفعيلها فعلياً داخل التطبيق.': 'GamePlanet is a social voice platform designed for an experience usable with screen readers. It lets you create and join chat rooms, manage your profile, send text messages, and request support. Games or live voice chat may be added in later releases after they are actually enabled in the app.',
  'نعالج بيانات الحساب اللازمة لتشغيله، مثل معرّف المستخدم واسم العرض واسم المستخدم وصورة الملف الشخصي عند تقديمها. كما نعالج بيانات الغرف، مثل اسم الغرفة وموضوعها وأعضائها وطلبات الانضمام والرسائل النصية. إذا استخدمت الدعم، تعالج بيانات التذكرة التي ترسلها. لا يطلب التطبيق كلمات مرور حساب Google ولا يراها.': 'We process the account data needed to operate it, such as user ID, display name, username, and profile photo when provided. We also process room data, such as room name, topic, members, join requests, and text messages. If you use support, we process the ticket data you send. The app does not request or view your Google account password.',
  'يستخدم التطبيق خدمات Firebase للمصادقة وقاعدة البيانات. قد تحتفظ هذه الخدمات بجلسة مسجلة ونسخة محلية مؤقتة من البيانات لتسهيل فتح التطبيق عند ضعف الاتصال، ثم تزامن التغييرات عند عودة الإنترنت. لا يعني التخزين المحلي أن البيانات غير حقيقية؛ بل يعني أن أحدث التغييرات قد لا تظهر على الأجهزة الأخرى إلى أن تنجح المزامنة.': 'The app uses Firebase services for authentication and the database. These services may retain a signed-in session and a temporary local copy of data to help open the app with a weak connection, then synchronize changes when the internet returns. Local storage does not mean the data is not real; it means that the latest changes may not appear on other devices until synchronization succeeds.',
  'يطلب التطبيق إذن الميكروفون عند الحاجة إلى خصائص صوتية، وإذن الإشعارات لإبلاغك بالأحداث المسموح بها. خيار العمل في الخلفية يطلب من Android استثناء تحسين البطارية تمهيداً لاستمرار المكالمة الصوتية الحية عند الانتقال بين الشاشات. لا ينقل الإصدار الحالي صوتاً حياً إلى مستخدمين آخرين قبل تفعيل خدمة الصوت الفعلية. يمكنك رفض أي إذن أو إلغاؤه من إعدادات Android، وقد تتوقف الميزة المرتبطة به عن العمل.': 'The app requests microphone permission when voice features need it, and notification permission to notify you about permitted events. The background activity option asks Android for a battery-optimization exception in preparation for keeping a live voice call active when moving between screens. The current version does not transmit live voice to other users before the actual voice service is enabled. You can refuse or revoke any permission in Android settings, and its related feature may stop working.',
  'نستخدم البيانات لتسجيل الدخول، وعرض الملف الشخصي، وتشغيل الغرف وطلبات فتح الباب والرسائل، وحماية الحسابات، والاستجابة لتذاكر الدعم، وتحسين موثوقية الخدمة. لا نبيع البيانات الشخصية. لا نستخدم محتوى الرسائل أو الصوت للإعلانات الموجهة في هذا الإصدار.': 'We use data to sign in, display profiles, operate rooms, door-opening requests and messages, protect accounts, respond to support tickets, and improve service reliability. We do not sell personal data. We do not use message or voice content for targeted advertising in this version.',
  'أنت مسؤول عن المحتوى الذي تنشره وعن احترام الآخرين. يحظر التهديد والمضايقة والتحرش وخطاب الكراهية وانتحال الشخصية والاحتيال ونشر معلومات شخصية عن الآخرين دون إذنهم، وكذلك تعطيل الغرف أو تجاوز قرارات الحظر. يستطيع مالك الغرفة إدارة المشاركين داخل غرفته، بما في ذلك القبول والطرد والحظر والإدارة الكتابية والصوتية وفق الخصائص المتاحة.': 'You are responsible for the content you publish and for respecting others. Threats, bullying, harassment, hate speech, impersonation, fraud, publishing other people’s personal information without their permission, disrupting rooms, and bypassing blocking decisions are prohibited. The room owner can manage participants in their room, including accepting, removing, blocking, and text and voice moderation according to available features.',
  'استخدم اسم عرض لا يكشف معلومات حساسة، ولا تشارك كلمات المرور أو بيانات البطاقة أو العنوان أو الموقع الدقيق في الغرف. استخدم «المساعدة والدعم» للإبلاغ عن مشكلة أو طلب مساعدة. لا تعتمد ميزة الحظر وحدها كبديل عن الإبلاغ للجهات المختصة عند وجود خطر فوري أو تهديد جدي.': 'Use a display name that does not reveal sensitive information, and do not share passwords, card details, your address, or an exact location in rooms. Use Help and Support to report a problem or ask for help. Do not rely on blocking alone instead of reporting to the appropriate authorities when there is immediate danger or a serious threat.',
  'تحتفظ الخدمة بالبيانات ما دامت ضرورية لتشغيل الحساب والغرف والدعم أو للامتثال للالتزامات المشروعة. قد تبقى نسخ احتياطية لمدة محدودة بعد الحذف. حذف الحساب النهائي يحتاج آلية خادم آمنة والتحقق من الهوية؛ لا يعتبر إلغاء تثبيت التطبيق حذفاً للحساب أو للبيانات المخزنة في الخدمة.': 'The service retains data as long as necessary to operate the account, rooms, and support, or to comply with legitimate obligations. Backup copies may remain for a limited period after deletion. Final account deletion requires a secure server mechanism and identity verification; uninstalling the app does not delete the account or data stored by the service.',
  'لا تستخدم الخدمة إذا كنت دون السن القانوني لاستخدام خدمات الإنترنت في بلدك أو إذا كان يلزمك إذن ولي الأمر ولم تحصل عليه. عند إضافة متطلبات عمر أو موافقة خاصة بالبلد، يلتزم المستخدم بها قبل إنشاء الحساب.': 'Do not use the service if you are below the legal age to use internet services in your country or if you need parental permission and have not obtained it. When country-specific age or consent requirements are added, the user must comply with them before creating an account.',
  'قد نحدّث هذه السياسة أو الشروط أو خصائص الخدمة عند إضافة وظائف جديدة أو لأسباب أمنية أو قانونية. سنعرض تاريخ السريان المحدث داخل التطبيق. تعمل الخدمة حسب توفر الإنترنت وخدمات الطرف الثالث، ولا نضمن استمرار كل ميزة أو عدم انقطاعها في جميع الأوقات.': 'We may update this policy, these terms, or service features when new functions are added or for security or legal reasons. We will display the updated effective date in the app. The service depends on the availability of the internet and third-party services, and we do not guarantee that every feature will continue or remain uninterrupted at all times.',
  'للاستفسار عن الحساب أو الخصوصية أو طلب الوصول أو التصحيح أو الحذف، استخدم «المساعدة والدعم» داخل التطبيق. قبل النشر العام على أي متجر، يجب على الجهة المالكة إضافة اسمها القانوني وبريد دعم عام وسياسة خصوصية منشورة على رابط ويب عام في بيانات المتجر؛ لا ينبغي اختراع عنوان أو بريد لا تملكه الجهة المالكة.': 'For questions about your account or privacy, or to request access, correction, or deletion, use Help and Support in the app. Before public publication in any store, the owner must add its legal name, a public support email, and a privacy policy published at a public web link in the store listing; an address or email not owned by the owner must not be invented.',
  'يجب تسجيل الدخول لعرض الملف الشخصي.': 'Sign in to view the profile.',
  'ملفك الشخصي': 'Your profile',
  'فتح ملفي الشخصي': 'Open my profile',
  'ملف {name}': '{name}’s profile',
  'الحالة': 'Status',
  'تاريخ الميلاد': 'Date of birth',
  'الدولة': 'Country',
  'لم يحدد الدولة': 'No country specified',
  'النبذة': 'Bio',
  'لا توجد نبذة شخصية.': 'No personal bio.',
  'تعذر قراءة حالة الصداقة.': 'Could not read friendship status.',
  'إرسال رسالة خاصة': 'Send a private message',
  'لا يمكنك مراسلة مستخدم محظور.': 'You cannot message a blocked user.',
  'تتطلب الرسائل الخاصة قبول طلب الصداقة أولاً.':
      'Private messages require an accepted friend request first.',
  'تم إرسال طلب الصداقة': 'Friend request sent',
  'لديك طلب صداقة منه': 'You have a friend request from this user',
  'إرسال طلب صداقة': 'Send friend request',
  'حظر المستخدم': 'Block user',
  'هل تريد حظر {name}؟': 'Do you want to block {name}?',
  'تم إرسال طلب الصداقة إلى {name}.': 'Friend request sent to {name}.',
  'تم حظر {name}.': '{name} has been blocked.',
  'تم فك الحظر عن {name}.': '{name} has been unblocked.',
  'يفضل عدم الإجابة': 'Prefer not to say',
  'العربية': 'Arabic',
  'اكتب رسالة قبل الإرسال.': 'Write a message before sending.',
  'يجب تسجيل الدخول للمراسلة.': 'Sign in to send messages.',
  'تعذر تحميل ملف الصديق.': 'Could not load your friend’s profile.',
  'هذا الملف لم يعد متاحاً.': 'This profile is no longer available.',
  'رسائل {name}': 'Messages with {name}',
  '{name} متصل الآن.': '{name} is online now.',
  '{name} غير متصل حالياً. لا يمكن إرسال رسالة الآن.':
      '{name} is offline now. You cannot send a message now.',
  'تعذر تحميل المحادثة.': 'Could not load the conversation.',
  'لا توجد رسائل. اكتب أول رسالة عند اتصال صديقك.':
      'There are no messages. Write the first one when your friend is online.',
  'اكتب رسالة': 'Write a message',
  'إرسال': 'Send',
  'رسالة خاصة من {name}: {message}': 'Private message from {name}: {message}',
  'أنت': 'You',
  'الجولة': 'Round ',
  'الجولات المتبقية': 'Rounds remaining ',
  'قائمتي': 'My list',
  'جارٍ تعيين {name} مالكاً للغرفة.': 'Assigning {name} as room owner...',
  'مقابل': 'versus',
  'لاعب': 'A player',
  'حركة تلقائية': 'automatic move',
  'فاز {name} بالجولة. النتيجة {score}.':
      '{name} won the round. The score is {score}.',
  'فاز {name} بالمباراة. النتيجة {score}.':
      '{name} won the match. The score is {score}.',
  'تعادل في الجولة. النتيجة {score}.':
      'The round was a draw. The score is {score}.',
  'انتهى وقت {name}، والنقطة ذهبت إلى خصمه.':
      '{name}\'s time ran out, and the point went to the opponent.',
  'انتهت المباراة بفوز {name}.': 'The match ended with {name} winning.',
  '{first}{firstScore}، {second}{secondScore}. الجولة{round}، الجولات المتبقية{remaining}.': '{first} {firstScore}, {second} {secondScore}. Round {round}, {remaining} rounds remaining.',
  'الجولة {round}: متبقي {seconds} ثوانٍ.':
      'Round {round}: {seconds} seconds remaining.',
  'الجولة {round}: اللاعبان يختاران. (متبقي {seconds} ث)':
      'Round {round}: both players are choosing. ({seconds} seconds remaining)',
  'الجولة السابقة: {details}، وانتهت بالتعادل.':
      'Previous round: {details}, and it ended in a draw.',
  'الجولة السابقة: {details}، وفاز {name} بالجولة.':
      'Previous round: {details}, and {name} won the round.',
  // GAME_IMPORT:STRINGS:dark-island:en
  '{runner} في المنطقة {region}، {distance} متر':
      '{runner} in the {region} region, {distance} meters',
  '، ': ', ',
  'أصيبت الحارسة، الضرر المتبقي {strikes}':
      'The Guardian is hit, {strikes} strikes remaining',
  'الهارب {runner} يهاجم الحارسة، الضرر {damage}':
      'The runner {runner} is attacking the Guardian, damage {damage}',
  'أطلقت هجومك على {target}، الضرر {damage}':
      'You launched your attack on {target}, damage {damage}',
  'انطلقت هجمتك، صحة {target} المتبقية {remaining}':
      'Your attack is launched, {target}\'s remaining health is {remaining}',
  '{attacker} يهاجمك الآن، الضرر المتوقّع {damage}':
      '{attacker} is attacking you now, expected damage {damage}',
  '{guardian} هاجمك، صحتك المتبقية {remaining}':
      '{guardian} attacked you, your remaining health is {remaining}',
  '{guardian} هاجم {runner}، صحته المتبقية {remaining}':
      '{guardian} attacked {runner}, their remaining health is {remaining}',
  'تلقت الضربة، صحتك المتبقية {remaining}':
      'You took the hit, your remaining health is {remaining}',
  'الهارب {runner} تلقّى الضربة، صحته المتبقية {remaining}':
      'The runner {runner} took the hit, their remaining health is {remaining}',
  'أنت بعيد عن صندوق الإمداد': 'You are too far from the supply crate',
  'أنت حارس الجزيرة، بانتظار هبوط الهاربين على الجزيرة...': 'You are the Island Guardian, waiting for runners to drop onto the island...',
  'أنت متفرج ولا تشارك في اللعب':
      'You are a spectator and do not take part in play',
  'أين الحارسة؟': 'Where is the Guardian?',
  'أين الرفاق؟': 'Where are my fellow runners?',
  'أين الهاربون؟': 'Where are the runners?',
  'إضافة البوت متاحة لمالك الغرفة فقط.': 'Only the room owner can add a bot.',
  'إضافة بوت إلى جزيرة الظلام': 'Add a bot to Dark Island',
  'اختر حارس جزيرة الظلام': 'Choose the Dark Island Guardian',
  'اختر مستوى البوت. سيختار الخادم اسمًا من قائمة اللغة الحالية لهاتفك.': 'Choose the bot difficulty. The server will pick a name from your phone\'s current language list.',
  'اختيارات بدء اللعبة غير صالحة؛ راجع اللاعبين والمتفرجين':
      'Invalid start selections; check the players and spectators',
  'استولى الحارس على صندوق الإمداد وحصل على {reward}!':
      'The Guardian captured the supply crate and obtained {reward}!',
  'اضغط مرتين للتنفيذ': 'Double tap to act',
  'اضغط مطولاً لفك القفل': 'Hold down to unlock',
  'اكتمل الإنزال الجوي، بدأت المطاردة!':
      'Air drop complete, the chase has begun!',
  'الاتصال غير مستقر': 'The connection is unstable',
  'البطاقات': 'Cards',
  'البوتات المضافة: {bots}': 'Bots added: {bots}',
  'التحكم بالإيماءات. الوضع الحالي: {mode}. اسحب بإصبع أو بإصبعين إلى الأعلى أو الأسفل للحركة أو البطاقة، إلى اليسار للمنطقة أو السرعة، وإلى اليمين لتبديل الوضع.': 'Gesture controls. Current mode: {mode}. Swipe with one or two fingers up or down for movement or cards, left for region or speed, and right to toggle mode.',
  'التحكم بالإيماءات. الوضع الحالي: {mode}. اسحب بإصبعين إلى الأعلى أو الأسفل للحركة أو البطاقة، إلى اليسار للمنطقة أو السرعة، وإلى اليمين لتبديل الوضع.': 'Gesture controls. Current mode: {mode}. Swipe up or down with two fingers to move or use a card, left to change region or use speed, and right to switch mode.',
  // **قالب التلميح الحيّ (ع١٦).** صيغتان أعلاه كانتا تُكتبان كاملتين في المعجم
  // بـ«إصبع» و«إصبعين»، فيتكرّر نصّ التلميح في مكانين ويفترقان عند أوّل تعديل.
  // وهذا المفتاح **يُبنى بـ`{hints}`** وحدها: الرأس ثابت، والتفصيل يأتي من
  // القاعدة عبر `darkIslandGestureHintKey`. و**غيابه عن المعجم كان يُسقط
  // الإعلان إلى العربية** في اللغات الثلاث بلا أن يشتكي حارس.
  'التحكم بالإيماءات. الوضع الحالي: {mode}. {hints}':
      'Gesture controls. Current mode: {mode}. {hints}',
  // **وجملة الإيماءة الواحدة** — تُبنى لكل اتجاه على حدة ثم تُوصل بـ`·`.
  // وهذا المفتاح هو ما يجعل التلميح مُترجَماً: بدونه كان النصّ يُركَّب بالعربية
  // في الكود (`'اسحب $direction $action'`) فيبقى عربياً في اللغات الثلاث.
  'اسحب {direction} {action}': 'Swipe {direction} {action}',
  // **وزرّ الشرح بالطلب (ع١٧).** كان شرح الإيماءات يُلقى تلقائياً عند بدء
  // المباراة (وهو `liveRegion`)، فيسمعه اللاعب قبل أن يفعل شيئاً. وصار
  // يُقرأ **بالاستكشاف** ويُعلَن **بالطلب** من هذا الزرّ.
  'كيف ألعب؟ اسمع التحكم بالإيماءات وحالة اللعب':
      'How do I play? Hear the gesture controls and the game state',
  // **والاتجاهات والأفعال مفاتيح قائمة بذاتها لا كلمات مبثوثة (ع١٦).** كانت
  // الاثنتا عشرة كلمةً تُركَّب داخل جملة عربية في الكود، فلا تصلح مفتاحاً لأن
  // معجم اللغات **لا يحمل كلمةً منفردة** بل يحمل ما طُلب منه. ووجودها هنا
  // هو ما يجعل التلميح مُترجَماً كاملاً لا رأسَه وحده.
  'للأعلى': 'up',
  'للأسفل': 'down',
  'لليسار': 'left',
  'لليمين': 'right',
  'للتقدّم': 'to move forward',
  'للتقهقر': 'to move back',
  'للمنطقة التالية': 'for the next region',
  'للإخفاء': 'to hide',
  'لإنقاذ هارب مشتَبك': 'to rescue an engaged runner',
  'للهجوم': 'to attack',
  'للسرعة': 'for speed',
  'لتبديل الوضع': 'to toggle mode',
  'التحكم: إيماءات بإصبع أو إصبعين — الوضع الحالي: {mode}':
      'Controls: one or two-finger gestures — Current mode: {mode}',
  'التحكم: إيماءات بإصبعين فقط — الوضع الحالي: {mode}':
      'Controls: two-finger gestures only — current mode: {mode}',
  'الجنوبية': 'south',
  'الحارسة في المنطقة {region}، {distance} متر':
      'The Guardian is in the {region} region, {distance} meters away',
  'تحذير: الحارس يقترب، {distance} أمتار':
      'Warning: the Guardian is closing in, {distance} meters',
  'الحارس يبتعد، {distance} أمتار':
      'The Guardian is moving away, {distance} meters',
  'الحارس يبتعد': 'The Guardian is moving away',
  'الحارسة مختفية': 'The Guardian is hidden',
  'الحارسة: {strikes} ضربات متبقية': 'Guardian: {strikes} strikes remaining',
  'الحركة والبطاقات الأساسية تتم بإيماءات بإصبعين فقط: أعلى وأسفل للحركة أو البطاقة، يسار لتغيير المنطقة أو تفعيل السرعة، ويمين للتبديل بين الدفاع والهجوم. الميكروفون للدردشة الصوتية ولا يغيّر قواعد المطاردة.': 'Movement and core cards are handled with two-finger gestures only: up and down to move or play a card, left to change region or trigger speed, and right to switch between defense and attack. The microphone is for voice chat and does not change the chase rules.',
  'الدفاع': 'Defense',
  'الشرقية': 'east',
  'الشمالية': 'north',
  'الضربة {strike}، الضربة التالية بعد ثانيتين':
      'Strike {strike}, the next strike in two seconds',
  'الغربية': 'west',
  'اللعبة غير جاهزة، يجب وجود حارس وهارب حي':
      'The game is not ready, a Guardian and a living runner are required',
  'المتبقي {minutes} دقيقة و{seconds} ثانية':
      '{minutes} minutes and {seconds} seconds remaining',
  'المتفرج لا يمكنه فتح الإمداد': 'Spectators cannot open supply crates',
  'المرحلة {phase} — الوضع: {mode}': 'Stage {phase} — mode: {mode}',
  'المرحلة الحالية {phase}، الوضع الحالي {mode}':
      'Current stage {phase}, current mode {mode}',
  'المنطقة {region}': '{region} region',
  'المنطقة {region}، {distance} متر': '{region} region, {distance} meters',
  'الهارب {runner} مات بتأخره في الطائرة':
      'Runner {runner} died from being late on the plane',
  'الهجوم': 'Attack',
  'الهجوم: {attack} — الإنقاذ: {rescue} — السرعة: {speed}':
      'Attack: {attack} — Rescue: {rescue} — Speed: {speed}',
  'الوسطى': 'central',
  'انتظر بدء المباراة واختيار الحارس':
      'Wait for the match to start and the Guardian to be chosen',
  'انتظر بدء المباراة واختيار الحارس من مالك الغرفة':
      'Wait for the room owner to start the match and choose the Guardian',
  'انتهت المباراة': 'The match is over',
  'انتهت المباراة، تم إعلان الفائز':
      'The match is over, a winner has been declared',
  'انتهت زيادة سرعة {player}': '{player}\'s speed boost has ended',
  'انتهت زيادة سرعتك، عادت حركتك عادية':
      'Your speed boost has ended, your movement is back to normal',
  'انتهت صلاحية صندوق الإمداد واختفى': 'The supply crate expired and vanished',
  'انتهى اختفاء {player}': '{player} is no longer invisible',
  'انتهى اختفاؤك، عدت مرئياً':
      'Your invisibility has ended, you are visible again',
  'بانتظار بدء المباراة واختيار الحارس من مالك الغرفة':
      'Waiting for the room owner to start the match and choose the Guardian',
  'بدء اللعبة متاح لمالك الغرفة فقط': 'Only the room owner can start the game',
  'بدء اللعبة متاح لمالك الغرفة فقط.':
      'Only the room owner can start the game.',
  'بدأ الاشتباك، وضع الدفاع معطل': 'Engagement started, defense is disabled',
  'بدأت اللعبة ولا يمكن إضافة لاعب جديد':
      'The game has started, no new player can join',
  'بدأت المرحلة {phase}': 'Stage {phase} has begun',
  'بطاقة اختفاء نادرة': 'a rare invisibility card',
  'بطاقة سرعة مضاعفة': 'a double speed card',
  'بطاقة هجوم إضافية': 'an extra attack card',
  'بوت صعب': 'Hard bot',
  'بوت عادي': 'Normal bot',
  'تحتاج جزيرة الظلام إلى حارس وهارب واحد على الأقل. أضف لاعبًا أو بوتًا قبل البدء.': 'Dark Island needs a Guardian and at least one runner. Add a player or a bot before starting.',
  'تظهر معلومات الموقع والوقت عبر أزرار الاستعلام المتاحة لقارئ الشاشة بعد بدء المباراة.': 'Position and timing information appears through the query buttons available to the screen reader after the match starts.',
  'تعذر التحقق من هوية الاتصال': 'Could not verify the connection identity',
  'تعذر تنفيذ العملية': 'Could not perform the action',
  'تم إقصاء الهارب': 'The runner is eliminated',
  'تم إقصاء الهارب {runner}': 'Runner {runner} has been eliminated',
  'تم إقصاؤك من المباراة، لقد خسرت':
      'You have been eliminated from the match, you lost',
  'تم إقصاؤك ولا يمكنك تنفيذ هذا الفعل':
      'You have been eliminated and cannot perform this action',
  'لم يُحدَّد لاعب صالح لهذا الطلب؛ أعد المحاولة':
      'No valid player was specified for this request; try again',
  'تم اختيار الحارس وبدأت جزيرة الظلام.':
      'The Guardian has been chosen and Dark Island has begun.',
  'تم الإنقاذ، انتقلت إلى المنطقة الآمنة': 'Rescued, moved to the safe region',
  'تم الهبوط بنجاح! بانتظار اكتمال هبوط باقي الهاربين...':
      'Landed successfully! Waiting for remaining runners to drop...',
  'تم تثبيت دورك ولا يمكن تغييره الآن':
      'Your role is locked and cannot be changed now',
  'تم تفعيل الاختفاء، المدة دقيقة واحدة':
      'Invisibility activated, it lasts one minute',
  'تم تفعيل زيادة السرعة، المدة دقيقتان':
      'Speed boost activated, it lasts two minutes',
  'تم تفعيل وضع الدفاع': 'Defense mode activated',
  'تم تفعيل وضع الهجوم': 'Attack mode activated',
  'تم حجز المواجهة': 'The encounter is claimed',
  'تمت إعادة بطاقة الهجوم، الحارسة خارج المدى أو الاتجاه':
      'Attack card returned, the Guardian is out of range or facing',
  'جارٍ إضافة بوت صعب.': 'Adding a hard bot.',
  'جارٍ إضافة بوت عادي.': 'Adding a normal bot.',
  'جارٍ الاتصال': 'Connecting',
  'جارٍ فك الأقفال...': 'Unlocking latches...',
  'جزيرة الظلام': 'Dark Island',
  'جزيرة الظلام، المرحلة {phase}': 'Dark Island, stage {phase}',
  'حاجز أمامك': 'A wall blocks your path',
  'حقيبة إسعاف وشفاء': 'a first aid and healing kit',
  'خطأ في الاتصال': 'Connection error',
  'خطأ: {error}': 'Error: {error}',
  'سبقك لاعب آخر واستولى على محتوى الإمداد':
      'Another player got there first and took the supplies',
  'سطح اللعب بالإيماءات. اسحب بإصبع أو بإصبعين للتنفيذ.':
      'Gesture play surface. Swipe with one or two fingers to execute.',
  'سطح اللعب بالإيماءات. اسحب بإصبعين فقط للتنفيذ.':
      'Gesture play surface. Swipe with two fingers only to act.',
  'سقطت الطائرة وتم إقصاء الهارب المتأخر':
      'The plane crashed and the late runner was eliminated',
  'صندوق إمداد جوي يسقط بالمظلة في المنطقة {region}!':
      'A supply airdrop is parachuting into the {region} region!',
  'صندوق الإمداد أمامك! اضغط مطولاً لفك القفل':
      'Supply crate in front of you! Hold down to unlock',
  'صندوق الإمداد على بعد {distance} متراً':
      'Supply crate is {distance} meters away',
  'ضرباتك المتبقية: {strikes}': 'Your remaining strikes: {strikes}',
  'عتاد إضافي': 'extra gear',
  'غير معروفة': 'unknown',
  'فتح الهارب {runner} صندوق الإمداد وحصل على {reward}!':
      'Runner {runner} opened the supply crate and obtained {reward}!',
  'فشل الاتصال': 'Connection failed',
  'كم يتبقى من الاختفاء؟': 'How much invisibility time is left?',
  'كم يتبقى من زيادة السرعة؟': 'How much speed boost time is left?',
  'كيفية لعب جزيرة الظلام': 'How to play Dark Island',
  'لا توجد بطاقة متاحة': 'No card available',
  'لا يمكن إضافة بوت والمباراة جارية.':
      'Cannot add a bot while the match is in progress.',
  'لا يمكن التحرك أثناء مرحلة الهبوط من الطائرة':
      'Cannot move during the plane drop phase',
  'لا يمكن طرد البوت والمباراة جارية.':
      'Cannot kick a bot while the match is in progress.',
  'لا يمكنك إنقاذ نفسك': 'You cannot rescue yourself',
  'لا يمكنك مهاجمة الحارسة الآن، إنها في اشتباك مع هارب':
      'You cannot attack the Guardian now, she is engaged with a runner',
  'لا يمكنك مهاجمة هارب آخر، يمكنك مهاجمة الحارسة فقط':
      'You cannot attack another runner, you can only attack the Guardian',
  'لا يوجد صندوق إمداد متاح حالياً': 'No supply crate is currently available',
  'لا يوجد هارب مشتَبك يحتاج إلى الإنقاذ': 'No engaged runner needs rescue',
  'بطاقة الإنقاذ تُنقذ هارباً آخر، ولا يوجد معك هارب آخر. بطاقة الاختفاء تظهر في المرحلة الرابعة': 'The rescue card saves another runner, and you have no other runner with you. The invisibility card appears in stage four',
  'لا يوجد هاربون': 'No runners',
  'لاعب نشط': 'active player',
  'لم تبدأ اللعبة بعد؛ انتظر اختيار الحارس من مالك الغرفة': 'The game has not started yet; wait for the room owner to choose the Guardian',
  'لم تنزل من الطائرة في الوقت المحدد! لقد سقطت الطائرة وخسرت المباراة.': 'You did not jump from the plane in time! The plane crashed and you lost the match.',
  'لم يكتمل اتصال جزيرة الظلام. افتح لوحة اللعبة ثم حاول مرة أخرى.': 'The Dark Island connection did not complete. Open the game panel and try again.',
  // **والجملة العامّة لا تُشتقّ من الخاصّة (ع١٦).** «جزيرة الظلام» في النصّ اسم
  // لعبة، وجملة حجر‑ورق‑مقص لا تسمّي لعبتها لأنها تُقال من أيّ لعبة تستدعي
  // الاتصال. فلا تصلح إحداهما بديلاً عن الأخرى، ولو تشابهتا في الشكل.
  'لم يكتمل اتصال اللعبة. افتح لوحة اللعبة ثم حاول مرة أخرى.': 'The game connection did not complete. Open the game panel and try again.',
  'متصل': 'Connected',
  'مرحلة الإنزال الجوي: الهاربون يهبطون من الطائرة...':
      'Air drop phase: runners dropping from the airplane...',
  'نزل الهارب {runner} إلى الجزيرة': 'Runner {runner} landed on the island',
  'انقطع اتصال {player}': '{player} lost connection',
  'عاد {player} إلى المباراة': '{player} is back in the match',
  // ── أزرار التحكم البديلة (وضع الأزرار) ──────────────────────────────────
  'التبديل إلى أزرار التحكم': 'Switch to control buttons',
  'التبديل إلى الإيماءات': 'Switch to gestures',
  'تم التبديل إلى أزرار التحكم': 'Switched to control buttons',
  'تم التبديل إلى الإيماءات': 'Switched to gestures',
  'تقدّم': 'Forward',
  'تقهقر': 'Backward',
  'المنطقة التالية': 'Next region',
  'هجوم': 'Attack',
  'سرعة': 'Speed',
  'إخفاء': 'Hide',
  'إنقاذ': 'Rescue',
  'تبديل الوضع': 'Switch mode',
  'نزول من الطائرة': 'Jump from plane',
  'نوع التأثير غير صالح': 'Invalid effect type',
  'هبطت في المنطقة {region}، {distance} متر':
      'Landed in the {region} region, {distance} meters',
  'هذا البوت غير محظور.': 'This bot is not banned.',
  'هذا البوت غير موجود في الغرفة.': 'This bot is not in the room.',
  'هذا الحساب متصل بالفعل': 'This account is already connected',
  'هُزمت حارسة الظلام': 'The Dark Guardian is defeated',
  'هناك مباراة جارية الآن؛ انتظر انتهاءها قبل بدء مباراة جديدة.': 'A match is already in progress; wait for it to end before starting a new one.',
  'وضع اختبار': 'Test mode',
  'وضع الدفاع معطل أثناء الاشتباك':
      'Defense mode is disabled during engagement',
  'وضع المتفرج — لا توجد أوامر لعب': 'Spectator mode — no play commands',
  'يجب تسجيل الدخول للاتصال باللعبة': 'You must sign in to connect to the game',
  'ينضم اللاعبون إلى الغرفة أولاً، ثم يختار مالك الغرفة حارسًا واحدًا عند الضغط على بدء اللعبة. يتحول باقي الأعضاء النشطين إلى هاربين، ويبقى المتفرجون خارج اللعب.': 'Players join the room first, then the room owner chooses one Guardian when pressing start. The remaining active members become runners, and spectators stay out of play.',
  'ينضم اللاعبون إلى الغرفة أولاً، ثم يختار مالك الغرفة حارسًا واحدًا عند الضغط على بدء اللعبة. يتحول باقي الأعضاء النشطين إلى هاربين، ويبقى المتفرجون خارج اللعب.\n\nالحركة والبطاقات الأساسية تتم بإيماءات بإصبعين فقط: أعلى وأسفل للحركة أو البطاقة، يسار لتغيير المنطقة أو تفعيل السرعة، ويمين للتبديل بين الدفاع والهجوم. الميكروفون للدردشة الصوتية ولا يغيّر قواعد المطاردة.\n\nتظهر معلومات الموقع والوقت عبر أزرار الاستعلام المتاحة لقارئ الشاشة بعد بدء المباراة.': 'Players first join the room, then the room owner chooses one Guardian when clicking Start Game. Remaining active members become runners, while spectators stay outside play.\n\nMovement and basic cards are controlled with two-finger gestures: up and down for movement or cards, left to change region or activate sprint, and right to toggle defense and attack. The microphone is for voice chat and does not alter chase rules.\n\nLocation and time info appear via query buttons available to screen readers after the match begins.',
  'ينضم اللاعبون إلى الغرفة أولاً، ثم يختار مالك الغرفة حارسًا واحدًا عند الضغط على بدء اللعبة. يتحول باقي الأعضاء النشطين إلى هاربين، ويبقى المتفرجون خارج اللعب.\\n\\nالحركة والبطاقات الأساسية تتم بإيماءات بإصبعين فقط: أعلى وأسفل للحركة أو البطاقة، يسار لتغيير المنطقة أو تفعيل السرعة، ويمين للتبديل بين الدفاع والهجوم. الميكروفون للدردشة الصوتية ولا يغيّر قواعد المطاردة.\\n\\nتظهر معلومات الموقع والوقت عبر أزرار الاستعلام المتاحة لقارئ الشاشة بعد بدء المباراة.': 'Players first join the room, then the room owner chooses one Guardian when clicking Start Game. Remaining active members become runners, while spectators stay outside play.\n\nMovement and basic cards are controlled with two-finger gestures: up and down for movement or cards, left to change region or activate sprint, and right to toggle defense and attack. The microphone is for voice chat and does not alter chase rules.\n\nLocation and time info appear via query buttons available to screen readers after the match begins.',
  'هبطت في المنطقة {region}، {distance} متر. لديك لحظتان محميتان': 'Landed in the {region} region, {distance} meters. You have two protected moments',
  'المباراة موقوفة مؤقتاً؛ انتظر استئناف مالك الغرفة':
      'The match is paused; wait for the room owner to resume it',
  // GAME_IMPORT:STRINGS:dark-island:en:END
  // GAME_IMPORT:STRINGS:clash-of-geniuses:en
  'صراع العباقرة': 'Clash of Geniuses',
  'إيقاف مؤقت': 'Pause',
  'استئناف': 'Resume',
  'تم استئناف اللعبة.': 'The game has resumed.',
  'الوقت المتبقي: {seconds} ثانية': 'Time remaining: {seconds} seconds',
  'السؤال:': 'Question:',
  'النتائج الحالية:': 'Current scores:',
  'تعادل في النتيجة النهائية!': 'Final result is a tie!',
  'قواعد صراع العباقرة:\n\n1. تتسع المباراة من 2 إلى 4 لاعبين (بما في ذلك البوتات).\n2. يطرح الخادم أسئلة في المجال المختار مع ثلاثة خيارات.\n3. لكل سؤال مهلة 15 أو 20 ثانية للإجابة.\n4. كل لاعب يبدأ برصيد من نقاط البقاء يساوي عدد الأسئلة.\n5. الإجابة الصحيحة لا تُنقص الرصيد، والإجابة الخاطئة تُنقص نقطة واحدة.\n6. من يصل رصيده إلى صفر يُقصى من المباراة.\n7. بعد انتهاء الجولات يفوز من بقي برصيد أعلى من نقاط البقاء.': 'Rules of Clash of Geniuses:\n\n1. A match holds 2 to 4 players (including bots).\n2. The server asks questions in the chosen domain with three options.\n3. Each question allows 15 or 20 seconds to answer.\n4. Every player starts with survival points equal to the number of questions.\n5. A correct answer costs nothing; a wrong answer costs one survival point.\n6. A player whose balance reaches zero is eliminated from the match.\n7. After all rounds, the player left with the highest survival points wins.',
  'إعدادات بدء صراع العباقرة': 'Clash of Geniuses Start Settings',
  'متفرج': 'Spectator',
  'ظهر السؤال الأول': 'Question 1 appeared',
  'بدأت الجولة {number}': 'Round {number} started',
  'أسرع!': 'Hurry up!',
  '{name} أجاب بشكل صحيح': '{name} answered correctly',
  '{name} أجاب بشكل خاطئ': '{name} answered incorrectly',
  'الحد الأقصى للمتسابقين هو 4 لاعبين. يرجى من أحد اللاعبين تفعيل وضع المتفرج.': 'Maximum number of contestants is 4 players. Please ask a player to switch to spectator mode.',
  'تم إقصاء {name} من المباراة!': '{name} has been eliminated from the match!',
  'نقاط البقاء: {scores}': 'Survival points: {scores}',
  'إجابتك صحيحة!': 'Your answer is correct!',
  'إجابتك خاطئة!': 'Your answer is wrong!',
  'أنت في وضع المتفرج': 'You are in spectator mode',
  'تم إقصاؤك من هذه المباراة': 'You have been eliminated from this match',
  // ── إضافات إصلاح مشاكل اللعبة (٢٠٢٦-١٠-٠٦) ────────────────────────────
  // نصوص أخطاء الخادم التي كانت تسقط إلى صيغتها الإنجليزية الخام على شاشة
  // اللاعب («تعذر تنفيذ الإجراء: illegal_answer_rejected»)، ونصوص قناة
  // الاتصال الجديدة. التعيين كله في `cog_error_messages.dart`.
  'إضافة البوت متاحة لمالك الغرفة أو مدير المباريات فقط.':
      'Adding a bot is available to the room owner or the match manager only.',
  'استبدال اللاعبين متاح لمالك الغرفة فقط.':
      'Replacing players is available only to the room owner.',
  'لا يمكن إضافة البوتات أو حذفها أثناء المباراة الجارية. أوقف المباراة أولاً.': 'Bots cannot be added or removed while a match is running. Stop the match first.',
  'أنت لست لاعباً في هذه المباراة.': 'You are not a player in this match.',
  'انتهت هذه الجولة، ولم تعد الإجابة مقبولة.':
      'This round has ended and answers are no longer accepted.',
  'لم تُسجَّل إجابتك: إما أنك أجبت في هذه الجولة، أو أن وقتها انتهى.': 'Your answer was not recorded: either you already answered this round, or its time is over.',
  'طلب الاستبدال ناقص البيانات.': 'The replacement request is missing data.',
  'اللاعب المطلوب استبداله لم يعد في المباراة.':
      'The player to be replaced is no longer in the match.',
  'لا يمكن استبدال متفرج أو لاعب موجود بالفعل.':
      'A spectator or an existing player cannot be replaced.',
  'لا يمكن الاستبدال الآن: انتظر انتهاء هذه الجولة.':
      'Replacement is not possible now: wait for this round to end.',
  'فقد الاتصال بالخادم، وجارٍ محاولة العودة…':
      'Lost connection to the server; trying to reconnect…',
  'تم استعادة الاتصال.': 'Connection restored.',
  'رسالة غير معروفة من اللعبة.': 'Unknown message from the game.',
  'رسالة مشوّهة من اللعبة.': 'Malformed message from the game.',
  'هذه الغرفة لا تسمح لك بالدخول.': 'This room does not allow you to enter.',
  'انتهت جلسة الدخول، يرجى تسجيل الدخول من جديد.':
      'Your session has expired; please sign in again.',
  'اللعبة غير مهيّأة على الخادم حاليًا.':
      'The game is not configured on the server right now.',
  'معرّف الغرفة غير صالح.': 'Invalid room identifier.',
  'تعذّر الاتصال بالخادم.': 'Could not connect to the server.',
  'غادر {name} المباراة.': '{name} left the match.',
  'إعادة قراءة السؤال:': 'Rereading question:',
  'اكتمل عدد المتسابقين في الغرفة (الحد الأقصى 4).':
      'Room is at maximum capacity (max 4 players).',
  'الجولة {current} من {total}': 'Round {current} of {total}',
  'المالية الشخصية والاستثمار': 'Personal Finance & Investing',
  'انتهت المباراة! الفائز هو {winner} برصيد {score} نقطة.':
      'Match ended! Winner is {winner} with {score} points.',
  'بدأت اللعبة': 'Game started',
  'تحتاج اللعبة إلى لاعبين اثنين على الأقل. يرجى إضافة بوت أو انتظار انضمام لاعب آخر.': 'The game requires at least two players. Please add a bot or wait for another player to join.',
  'تم': 'Done',
  'تم اختيار: {option}': 'Selected: {option}',
  'تم استبدال اللاعب {oldName} باللاعب {newName}.':
      'Player {oldName} was replaced by {newName}.',
  'تم طرد البوت.': 'Bot kicked.',
  'فشل الاتصال بخادم اللعبة. حاول مرة أخرى.':
      'Failed to connect to game server. Please try again.',
  // GAME_IMPORT:STRINGS:clash-of-geniuses:en:END
  // GAME_IMPORT:STRINGS:domino:en
  'طاولة الدومينو': 'Domino table',
  'بانتظار بدء المباراة': 'Waiting for the match to start',
  'اللاعبون والنقاط': 'Players and scores',
  'حد الخسارة: {target}': 'Loss limit: {target}',
  'لا قطع في يدك': 'You have no tiles',
  'القطعة {tile}': 'Tile {tile}',
  'انقر للعبها على الطاولة': 'Double tap to play it on the table',
  'اسحب بإصبعين للأعلى لسماع الدور، وبإصبعين لليسار لقراءة الطاولة، وبإصبعين للأسفل للسحب، وبإصبعين لليمين لتمرير الدور.': 'Swipe up with two fingers to hear whose turn it is, left with two fingers to read the table, down with two fingers to draw, and right with two fingers to pass.',
  'الطاولة: اليسار {left}، اليمين {right}. المخزون {boneyard}': 'Table: left {left}, right {right}. Boneyard {boneyard}',
  'انقر لقراءة الطاولة': 'Tap to read the table',
  'اليسار': 'Left',
  'اليمين': 'Right',
  'المخزون {boneyard}': 'Boneyard {boneyard}',
  'معلومات الجولة': 'Round info',
  'القطع اللي خرجو، {count}': 'Tiles played, {count}',
  'انقر للتفاصيل': 'Tap for details',
  'القطع اللي خرجو': 'Tiles played',
  'الجولة {round}، خرجت {played} قطعة، {boneyard}': 'Round {round}, {played} tiles played, {boneyard}',
  'الرقم {n}، خرج {x} من 7': 'Number {n}, {x} of 7 played',
  'الطاولة: اليسار {left}، اليمين {right}. في يدك {count} قطعة. المخزون {boneyard}. آخر قطعة تم لعبها قبلك: {last}': 'Table: left {left}, right {right}. You hold {count} tiles. Boneyard {boneyard}. Last tile played before you: {last}',
  'ما زالت ما خرجت حتى قطعة': 'No tiles played yet',
  'اللاعبون': 'Players',
  '{name}، نقاط الخسارة {score}، بيده {count} قطعة': '{name}, penalty points {score}, holding {count} tiles',
  'نقاط الخسارة {score}': 'Penalty points {score}',
  'المخزون': 'Boneyard',
  'المخزون فيه {count} قطعة': 'Boneyard: {count} tiles',
  'المخزون خاوي': 'The boneyard is empty',
  'كل القطع بالترتيب': 'All tiles in order',
  'البداية كانت {tile}': 'The round started with {tile}',
  '{n}. {tile}': '{n}. {tile}',
  '{n}. {tile}، على {side}': '{n}. {tile}, on the {side}',
  'خرجت قطعة جديدة': 'A new tile came out',
  'تمرير الدور': 'Pass',
  'انقر لتمرير الدور حين لا قطعة تُلعب ولا سحب': 'Tap to pass when no tile fits and no draw is available',
  'اسحب بإصبعين للأعلى لسماع الدور، وبإصبعين لليسار أو لليمين لقراءة الطاولة، وبإصبع واحد أو إصبعين للأسفل للسحب. والتمرير زر تحت الطاولة.': 'Swipe up with two fingers to hear the turn, swipe left or right with two fingers to read the table, and swipe down with one or two fingers to draw. Passing is the button under the table.',
  'النتيجة: {scores}': 'Score: {scores}',
  'فاصل القوائم': ', ',
  'تم إيقاف اللعبة مؤقتاً': 'The game is paused',
  'تم استئناف اللعبة': 'The game has resumed',
  'تم إيقاف اللعبة': 'The game has stopped',
  '{name} لعب {tile}': '{name} played {tile}',
  '{name} سحب قطعة': '{name} drew a tile',
  '{name} مرّر الدور': '{name} passed',
  'دورك': 'Your turn',
  'دور {name}': '{name}’s turn',
  'انتهت الجولة بلا نقاط': 'The round ended with no score',
  'الجولة مقفلة. {name} خرج بأقل النقاط ولا نقاط لهذه الجولة': 'The round is blocked. {name} had the lowest count and scores nothing this round',
  'الجولة مقفلة. {name} خرج بأقل النقاط. {penalties}': 'The round is blocked. {name} had the lowest count. {penalties}',
  'أنهى {name} الجولة. {penalties}': '{name} finished the round. {penalties}',
  'لم تبدأ المباراة بعد': 'The match has not started yet',
  'الطاولة فارغة': 'The table is empty',
  'الطاولة: اليسار {left}، اليمين {right}. في يدك {count} قطعة. المخزون {boneyard}': 'Table: left {left}, right {right}. You hold {count} tiles. Boneyard {boneyard}',
  'ليس دورك الآن. دور {name}': 'It is not your turn. {name} is playing',
  'لديك قطعة تُلعب: {tiles}': 'You have a playable tile: {tiles}',
  'سحبت القطعة {tile}': 'You drew tile {tile}',
  'مرّرت الدور': 'You passed',
  'القطعة {tile} لا تُلعب على الطاولة': 'Tile {tile} cannot be played on the table',
  'اختيار الجهة': 'Choose the side',
  'اللعب على {side}: {tile}': 'Play on {side}: {tile}',
  'ليس لديك صلاحية لتنفيذ هذا الإجراء.': 'You do not have permission to perform this action.',
  'هذا الإجراء لمالك الغرفة وحده.': 'Only the room owner can do this.',
  'يلزم لاعبان على الأقل لبدء المباراة.': 'At least two players are needed to start.',
  'الحد الأقصى ثلاثة لاعبين في الدومينو.': 'Dominoes allows three players at most.',
  'عدد النقاط يجب أن يكون بين ٥ و١٠٠٠.': 'The target score must be between 5 and 1000.',
  'الوضع الثلاثي يحتاج ثلاثة لاعبين.': 'Three-player mode needs three players.',
  'لا مباراة جارية.': 'No match is running.',
  'لا مباراة موقوفة مؤقتاً.': 'No match is paused.',
  'ليس دورك الآن.': 'It is not your turn.',
  'لا يمكن للمتفرجين اللعب.': 'Spectators cannot play.',
  'هذه القطعة ليست في يدك.': 'That tile is not in your hand.',
  'لا تُلعب هذه القطعة على الطاولة.': 'That tile cannot be played on the table.',
  'اختر الجهة: اليسار أم اليمين.': 'Choose the side: left or right.',
  'هذه القطعة لا تُلعب على هذه الجهة.': 'That tile cannot be played on that side.',
  'السحب غير مسموح في هذه المباراة.': 'Drawing is not allowed in this match.',
  'المخزون فارغ.': 'The boneyard is empty.',
  'لديك قطعة تُلعب، العبها أولاً.': 'You have a playable tile; play it first.',
  'اسحب قطعة أولاً.': 'Draw a tile first.',
  'أمر غير معروف.': 'Unknown command.',
  'لا اتصال بالخادم.': 'No connection to the server.',
  'الاستبدال غير صالح.': 'Invalid replacement.',
  'اللاعب المستبدَل ليس في المباراة.': 'The replaced player is not in the match.',
  'اللاعب الجديد يلعب بالفعل.': 'The incoming player is already playing.',
  'حدث خطأ غير متوقع.': 'An unexpected error occurred.',
  'كيفية لعب الدومينو': 'How to play dominoes',
  'الهدف: تجنّب بلوغ حدّ الخسارة. تُضاف النقاط على اللاعب، ومن يبلغ الحدّ أو يتجاوزه يخسر المباراة. الافتراضي ١٠٠ والخياران السريعان ٥٠ و١٠٠، وأقل قيمة ٥ وأعلى قيمة ١٠٠٠.': 'Goal: avoid reaching the loss limit. Points are added to a player, and whoever reaches or passes the limit loses the match. Default 100, quick options 50 and 100; minimum 5 and maximum 1000.',
  'التوزيع: ٧ قطع لكل لاعب في غرفة الاثنين، و٩ قطع لكل لاعب في الوضع الثلاثي.': 'Deal: seven tiles each with two players, and nine tiles each in three-player mode.',
  'البداية: في غرفة الاثنين تبدأ الطاولة فارغة والمخزون ١٤ قطعة، ويبدأ بأي قطعة لاعب عشوائي في الجولة الأولى ثم فائز الجولة السابقة. وفي الوضع الثلاثي يختار المالك ٠-٠ أو دوبل عشوائي من ٠-٠ إلى ٦-٦.': 'Start: with two players the table starts empty and the boneyard has 14 tiles; a random player opens with any tile in the first round, then the previous round\'s winner opens. In three-player mode the owner chooses 0-0 or a random double from 0-0 to 6-6.',
  'دورك: العب قطعة يطابق أحد رقمَيها أحد طرفَي الطاولة. وإن طابق الطرفين تسألك اللعبة عن الجهة.': 'Your turn: play a tile whose number matches one of the two ends of the table. If both ends match, the game asks you for the side.',
  'قواعد التوزيع: عند تفعيلها تسحب قطعة من المخزون إن لم توجد لديك قطعة تُلعب. وعند تعطيلها تمرّر الدور مباشرة.': 'Draw rules: when enabled you draw from the boneyard if you have no playable tile; when disabled you pass immediately.',
  'الجولة المقفلة: إذا لم يستطع أحد اللعب وانتهى المخزون تُقفل الجولة. فإن كان احتساب الجولة المقفلة مفعّلاً لا يُضاف شيء على صاحب أقل مجموع نقاط في يده، ويُضاف على الباقين مجموع قطعهم. وإن كان معطّلاً تنتهي الجولة بلا نقاط.': 'Blocked round: if nobody can play and the boneyard is empty the round closes. With blocked-round scoring on, nothing is added to the player with the lowest hand total and the others get the total of their own tiles added; with it off the round ends with no points.',
  'النقاط: من يفرغ يده أولاً لا يُضاف عليه شيء، ويُضاف على كل خصم مجموع نقاط قطع يده.': 'Scoring: whoever empties their hand first gets nothing added, and each opponent gets the pip total of their remaining tiles added.',
  'الإيماءات: سحب بإصبعين للأعلى يخبرك بالدور، وبإصبعين لليسار يقرأ أرقام الطاولة، وبإصبعين للأسفل يسحب قطعة، وبإصبعين لليمين يمرّر الدور.': 'Gestures: swipe up with two fingers to hear whose turn it is, left with two fingers to read the table, down with two fingers to draw a tile, and right with two fingers to pass.',
  'الاختيار: انقر على قطعة في يدك لتلعبها. وإن قبلتها الطاولة من طرفيها ظهرت نافذة اختيار الجهة.': 'Choosing: tap a tile in your hand to play it. If both ends accept it, a side-choice dialog appears.',
  'اختيار حد الخسارة: {score}': 'Loss limit: {score}',
  'تفعيل قواعد التوزيع': 'Enable draw rules',
  'السحب من المخزون حين لا توجد قطعة تُلعب': 'Draw from the boneyard when you have no playable tile',
  'احتساب نقاط الجولة المقفلة': 'Score blocked rounds',
  'عند التفعيل: صاحب أقل نقاط في يده لا يُضاف عليه شيء ويُضاف على الباقين مجموع قطعهم. عند الإيقاف: تنتهي الجولة بلا نقاط.': 'On: the lowest hand gets nothing added and the others get their own tile total added. Off: the round ends with no points.',
  'خيار الوضع الثلاثي': 'Three-player mode',
  '٩ قطع لكل لاعب، وطريقة بداية تختارها عند البدء': 'Nine tiles each, with a start method you choose when starting',
  'يلزم ثلاثة لاعبين — بمن فيهم البوتات — لتفعيل هذا الخيار': 'Three players — bots included — are required for this option',
  'بدء المباراة الآن': 'Start the match now',
  'اختيار طريقة اللعب': 'Choose the play method',
  'البداية ٠-٠ على الطاولة': 'Start with 0-0 on the table',
  'بداية عشوائية بدوبل': 'Random double start',
  'اختيار حد الخسارة': 'Choose the loss limit',
  'اكتب حد الخسارة': 'Enter the loss limit',
  'عدد النقاط يجب أن يكون بين {min} و{max}': 'The target score must be between {min} and {max}',
  'انضم بوت إلى الغرفة.': 'A bot joined the room.',
  'الفائز: {name}': 'Winner: {name}',
  'أُضيف على {name} {points} نقطة': '{points} points added to {name}',
  'الخاسر: {name}': 'Loser: {name}',
  'وصل {name} إلى حد الخسارة {limit} وخسر المباراة': '{name} reached the loss limit of {limit} and lost the match',
  'لا يمكنك السحب، مرّر الدور': 'You can’t draw. Pass your turn',
  'تعادل عند الحد، تُلعب جولة إضافية': 'Tie at the limit, an extra round will be played',
  'تعادل في أقل النقاط، تُلعب جولة إضافية': 'Tie for the lowest score, an extra round will be played',
  'الطاولة خالية. {name} يبدأ بأي قطعة': 'The table is empty. {name} opens with any tile',
  'حد الخسارة ٥٠ نقطة': 'Limit: 50 points',
  'حد الخسارة ١٠٠ نقطة': 'Limit: 100 points',
  'نتيجة الجولة {round}: {result}': 'Round {round} result: {result}',
  // GAME_IMPORT:STRINGS:domino:en:END
};

const englishV1 = {
  'إلغاء الطلب': 'Cancel request',
  'إزالة صديق': 'Remove friend',
  'تم إلغاء طلب الصداقة.': 'Friend request cancelled.',
  'تمت إزالة {name} من قائمة الأصدقاء.':
      '{name} was removed from your friends list.',
  'المستخدم غير متصل حالياً.': 'The user is currently offline.',
  'لا يمكن مراسلة هذا المستخدم لأن رسائله الخاصة متاحة للأصدقاء فقط.': 'You cannot message this user because private messages are available to friends only.',
  'لا يمكنك الانضمام إلى هذه الغرفة بسبب إعدادات خصوصية المالك. الغرفة متاحة للأصدقاء فقط.': 'You cannot join this room because of the owner’s privacy settings. The room is available to friends only.',
  'الخصوصية': 'Privacy',
  'يجب تسجيل الدخول لتعديل الخصوصية.': 'Sign in to edit privacy settings.',
  'من يستطيع مراسلتي': 'Who can message me',
  'اختر من يمكنه بدء رسالة خاصة معك.':
      'Choose who can start a private message with you.',
  'من يستطيع الانضمام إلى غرفي': 'Who can join my rooms',
  'يسري الاختيار على كل غرفك الحالية والجديدة.':
      'This choice applies to all your current and future rooms.',
  'أي شخص': 'Everyone',
  'الأصدقاء فقط': 'Friends only',
  'تم حفظ إعدادات الخصوصية.': 'Privacy settings saved.',
  'تعذر حفظ إعدادات الخصوصية. حاول مرة أخرى.':
      'Unable to save privacy settings. Please try again.',
  'دعوة أصدقاء': 'Invite friends',
  'تعذر تحميل الأصدقاء المتصلين. حاول مرة أخرى.':
      'Unable to load online friends. Please try again.',
  'لا يوجد أصدقاء متصلون لدعوتهم حالياً.':
      'There are no online friends to invite right now.',
  'اختر صديقاً متصلاً لإرسال دعوة صالحة لمدة ثلاث دقائق.':
      'Choose an online friend to send an invitation valid for three minutes.',
  'تمت دعوة {name} إلى الغرفة.': '{name} was invited to the room.',
  'لا يمكنك دعوة نفسك إلى الغرفة.': 'You cannot invite yourself to the room.',
  'لا يمكنك إرسال دعوة من غرفة لم تعد عضواً فيها.':
      'You cannot send an invitation from a room you no longer belong to.',
  'يمكن دعوة الأصدقاء فقط.': 'Only friends can be invited.',
  'لا يمكن دعوة صديق غير متصل.': 'An offline friend cannot be invited.',
  'الدعوات': 'Invitations',
  'اكتب رسالة للغرفة': 'Write a room message',
  'اكتب رسالتك هنا': 'Write your message here',
  'تعذر تحميل رسائل الغرفة.': 'Unable to load room messages.',
  'يجب تسجيل الدخول لفتح الدعوات.': 'Sign in to open invitations.',
  'تعذر تحميل الدعوات. حاول مرة أخرى.':
      'Unable to load invitations. Please try again.',
  'لا توجد دعوات مستلمة حالياً.':
      'There are no received invitations right now.',
  'دعوة من {name} إلى غرفة {room}. الحالة: {status}.':
      'Invitation from {name} to room {room}. Status: {status}.',
  'غرفة {room}': 'Room {room}',
  'من {name} · {status}': 'From {name} · {status}',
  'في الانتظار': 'Pending',
  'تم القبول': 'Accepted',
  'تم الرفض': 'Rejected',
  'انتهت الصلاحية': 'Expired',
  'رفض': 'Reject',
  'لم تعد الغرفة المدعو إليها متاحة.':
      'The invited room is no longer available.',
  'تم انتهاء صلاحية الدعوة.': 'The invitation has expired.',
  'تم قبول الدعوة والانضمام إلى الغرفة.':
      'Invitation accepted and room joined.',
  'الغرفة خاصة. تم دق الباب، يرجى انتظار المالك ريثما يفتح لك الباب.': 'The room is private. The door has been knocked; please wait for the owner to let you in.',
  'الأصدقاء المتصلون': 'Online friends',
  'الأصدقاء المتصلون: {count}': 'Online friends: {count}',
  'يجب تسجيل الدخول لعرض الأصدقاء المتصلين.': 'Sign in to view online friends.',
  'تعذر تحميل الأصدقاء المتصلين.': 'Unable to load online friends.',
  'لا يوجد أصدقاء متصلون حالياً.': 'There are no online friends right now.',
  '{name}. متصل الآن. اضغط لعرض الخيارات، أو اضغط مطولاً للتتبع.':
      '{name}. Online now. Tap for options, or long press to follow.',
  'تتبع': 'Follow',
  'لا يمكن تتبع الصديق لأنه غير متصل.':
      'You cannot follow this friend because they are offline.',
  'الصديق متصل لكنه ليس في غرفة حالياً.':
      'Your friend is online but is not currently in a room.',
  'غرفة الصديق خاصة. تم دق الباب، يرجى انتظار المالك ريثما يفتح لك الباب.': 'Your friend’s room is private. The door has been knocked; please wait for the owner to let you in.',
};

const englishGoalball = {
  'طاولة كرة الهدف': 'Goalball table',
  'طاولة كرة الهدف {room}': 'Goalball table {room}',
  'طاولة كرة الهدف {room}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Goalball table {room}. Members: {count}. Long press to view room members.',
  'كرة الهدف': 'Goalball',
  'لعبة صوتية بين لاعبين تعتمد على الاتجاهات وسرعة الاستجابة.':
      'A two-player audio game based on directions and reaction speed.',
  'تم إنشاء طاولة كرة الهدف.': 'Goalball table created.',
  'النتيجة الحالية': 'Current score',
  '{playerOne} {scoreOne}، {playerTwo} {scoreTwo}، النتيجة النهائية {targetScore}.': '{playerOne} {scoreOne}, {playerTwo} {scoreTwo}, target score {targetScore}.',
  'لا توجد مباراة نشطة حالياً.': 'There is no active match right now.',
  'كيفية لعب كرة الهدف': 'How to play Goalball',
  'بدء اللعبة': 'Start game',
  'إيقاف اللعبة': 'Stop game',
  'بدأت اللعبة.': 'The game has started.',
  'تم إيقاف اللعبة.': 'The game has stopped.',
  'يرجى من اللاعب الذي لن يلعب تفعيل وضع المتفرج قبل بدء المباراة.': 'Please ask the player who will not play to enable spectator mode before starting the match.',
  'لا يملك هذا المستخدم صلاحية بدء مباراة كرة الهدف.':
      'This user is not allowed to start a Goalball match.',
  'لا يملك هذا المستخدم صلاحية إيقاف المباراة.':
      'This user is not allowed to stop the match.',
  'فكرة اللعبة': 'Game concept',
  'كرة الهدف لعبة رياضية صوتية بين لاعبين. الهدف هو تسجيل خمسة أهداف قبل الخصم عبر رمي الكرة في اتجاه لا ينجح المدافع في صده.': 'Goalball is an audio sports game for two players. The goal is to score five goals before your opponent by throwing the ball in a direction the defender cannot block.',
  'قبل البدء': 'Before starting',
  'يبدأ المالك المباراة عندما يوجد لاعبان نشطان فقط. كل عضو زائد يفعّل وضع المتفرج أو يفعله له المالك. لا يؤثر وضع المتفرج في الدردشة الصوتية.': 'The owner starts the match when exactly two active players are present. Any extra member enables spectator mode, or the owner enables it for them. Spectator mode does not affect voice chat.',
  'التحكم على Android وiPhone': 'Android and iPhone controls',
  'لأسرع استجابة، أوقف TalkBack أو VoiceOver بنفسك قبل اللعب. تستخدم اللعبة سحبات إصبع واحد: اللاعب الأول يحضّر بالسحب إلى اليسار ويرمي أفقياً إلى اليمين. اللاعب الثاني يحضّر بالسحب إلى اليمين ويرمي أفقياً إلى اليسار. السحب إلى أعلى أو أسفل يرمي في الاتجاه نفسه.': 'For the fastest response, turn off TalkBack or VoiceOver yourself before playing. The game uses one-finger swipes: player one prepares by swiping left and throws horizontally right. Player two prepares by swiping right and throws horizontally left. Swiping up or down throws in that same direction.',
  'الدفاع والصد': 'Defending and blocking',
  'يستمع المدافع إلى صوت اتجاه الكرة ثم يسحب في اتجاه الصد الصحيح داخل المهلة. رمية الأول إلى اليمين يصدها الثاني بالسحب إلى اليسار، ورمية الثاني إلى اليسار يصدها الأول بالسحب إلى اليمين. رمية الأعلى تصد إلى أعلى ورمية الأسفل تصد إلى أسفل.': 'The defender listens to the ball direction sound, then swipes in the correct blocking direction within the time window. Player one’s right throw is blocked by player two swiping left, and player two’s left throw is blocked by player one swiping right. An upward throw is blocked upward and a downward throw is blocked downward.',
  'كرة الهدف لعبة صوتية أولاً: لا يتكلم أي صوت أثناء اللعب، ومؤثرات اتجاه الكرة هي واجهتك الوحيدة. من يحتاج إعلاناً كلامياً للرسائل الحرجة (فقد الاتصال، والصد في اتجاه غير صحيح، والنتيجة، وخمس ثوانٍ قبل الرمي التلقائي) يفعّله اختيارياً من إعدادات التطبيق، مع العلم أنه قد يعلو على مؤثرات الكرة.': 'Goalball is an audio-first game: no voice speaks during play, and the ball direction sounds are your only interface. If you need spoken announcements of critical messages (connection loss, a block in the wrong direction, the score, and five seconds before the automatic throw), you can enable them optionally from the app settings, knowing they may overpower the ball sounds.',
  'النتيجة وفقد الاتصال': 'Score and connection loss',
  'يمكن لكل الموجودين فتح إجراءات الغرفة وقراءة النتيجة في أي وقت. تثبت الجهات والنتيجة طوال المباراة. إذا فقد لاعب الاتصال والكرة مع خصمه، يستطيع الخصم متابعة الرمية. وإذا كانت الكرة مع المنقطع، تبقى محفوظة باسمه خمساً وأربعين ثانية حتى يعود ويكمل من المكان نفسه، فإن لم يعد تُرمى الكرة تلقائياً بعدها.': 'Everyone can open room actions and read the score at any time. Sides and scores remain fixed throughout the match. If a player loses connection while their opponent holds the ball, the opponent can continue the throw. If the disconnected player holds the ball, it remains assigned to them for forty-five seconds until they return and continue from the same point; if they do not return, the ball is thrown automatically afterwards.',
  'نهاية المباراة': 'End of the match',
  'تنتهي المباراة فور وصول لاعب إلى خمسة أهداف. الفائز يسمع التصفيق ويرى مبروك الفوز. الخاسر وبقية الموجودين يسمعون صوت الخسارة، ويرى الخاسر حظ موفق في المرة القادمة.': 'The match ends immediately when a player reaches five goals. The winner hears applause and sees Congratulations, you won. The loser and everyone else hear the loss sound, and the loser sees Good luck next time.',
  'مبروك الفوز': 'Congratulations, you won',
  'حظ موفق في المرة القادمة': 'Good luck next time',
  'تعذر الاتصال بخادم كرة الهدف. تحقق من الإنترنت ثم حاول مرة أخرى.': 'Unable to connect to the Goalball server. Check your internet connection and try again.',
  'لم يكتمل الاتصال الحي لكرة الهدف بعد. حاول بعد لحظات.':
      'The live Goalball connection is not ready yet. Try again in a moment.',
  'كلمة المرور لحساب البريد فقط': 'Password for email accounts only',
  'اتركه فارغاً إذا كنت تستخدم Google؛ سيظهر تأكيد Google.':
      'Leave this blank if you use Google; Google confirmation will appear.',
  'الحذف النهائي لا يمكن التراجع عنه. سيُطلب منك تأكيد هويتك ثم تُحذف بياناتك وحسابك نهائياً.': 'Final deletion cannot be undone. You will be asked to confirm your identity, then your data and account will be permanently deleted.',
  'تم حذف الحساب وتسجيل الخروج بنجاح.':
      'Your account was deleted and you were signed out successfully.',
  'غرف كرة الهدف': 'Goalball rooms',
  'لا توجد غرف كرة هدف حالياً.': 'There are no Goalball rooms right now.',
  'حالة لاعبي كرة الهدف': 'Goalball player status',
  'حالة كرة الهدف. {players} {match}': 'Goalball status. {players} {match}',
  'اللاعبون: {players}': 'Players: {players}',
  'لا يوجد لاعبون نشطون حالياً.': 'There are no active players right now.',
  'لم تبدأ اللعبة بعد.': 'The game has not started yet.',
  'اللعبة جارية: {playerOne} {scoreOne}، {playerTwo} {scoreTwo}.':
      'Game in progress: {playerOne} {scoreOne}, {playerTwo} {scoreTwo}.',
  'انتهت اللعبة: {playerOne} {scoreOne}، {playerTwo} {scoreTwo}.':
      'Game ended: {playerOne} {scoreOne}, {playerTwo} {scoreTwo}.',
  'اللعبة مستعدة لبدء مباراة جديدة.': 'The game is ready for a new match.',
  'إجراءات طاولة كرة الهدف': 'Goalball table actions',
  'جعل الطاولة خاصة': 'Make table private',
  'جعل الطاولة عامة': 'Make table public',
  'أصبحت الطاولة خاصة.': 'The table is now private.',
  'أصبحت الطاولة عامة.': 'The table is now public.',
  'إضافة بوت': 'Add bot',
  'اختر مستوى البوت': 'Choose bot difficulty',
  'اختر عادي لبوت عشوائي أو صعب للبوت البطل.':
      'Choose Normal for a random bot or Hard for the champion bot.',
  'عادي': 'Normal',
  'صعب': 'Hard',
  'بوت، خصم آلي': 'Bot, AI opponent',
  'طرد البوت': 'Remove bot',
  'حظر البوت من هذه الغرفة': 'Ban bot from this table',
  'تمت إضافة البوت {name} إلى الغرفة.': 'The bot {name} joined the room.',
  'تم طرد البوت {name} من الغرفة.': 'The bot {name} was removed from the room.',
  'تم حظر البوت {name} من هذه الغرفة.':
      'The bot {name} was banned from this table.',
  'عند وجود بوت، يجب أن يبقى لاعب بشري واحد نشط فقط قبل بدء المباراة.': 'When a bot is present, exactly one human player must remain active before the match starts.',
  'لا يمكن إضافة بوت أثناء المباراة.':
      'A bot cannot be added while the match is running.',
  'يوجد بوت بالفعل في هذه الغرفة.': 'A bot is already present in this table.',
  'لا توجد بوتات متاحة لهذه الغرفة.': 'No bots are available for this table.',
  'تم فك حظر البوت {name} من هذه الغرفة.':
      'The bot {name} was unbanned from this table.',
  'استلم البوت الجهة الأولى بعد انقطاع اتصال اللاعب.':
      'The bot took the first side after the player connection was lost.',
};

const englishV2 = {
  'غرف كرة الهدف: {count}': 'Goalball rooms: {count}',
  'إنشاء غرفة دردشة': 'Create chat room',
  'إنشاء غرفة كرة الهدف': 'Create goalball room',
  'تم حفظ تذكرتك بنجاح.': 'Your ticket was saved successfully.',
  'انتهت جلسة تسجيل الدخول. سجّل الدخول ثم حاول مجدداً.':
      'Your sign-in session ended. Sign in and try again.',
  'تعذر حفظ التذكرة حالياً. تحقق من اتصالك ثم حاول مجدداً.': 'Unable to save the ticket right now. Check your connection and try again.',
  'تعذر تحميل تذاكر الدعم. حاول مجدداً.':
      'Unable to load support tickets. Please try again.',
  'تفاصيل التذكرة': 'Ticket details',
  'تعذر تحميل تفاصيل التذكرة. حاول مجدداً.':
      'Unable to load ticket details. Please try again.',
  'التذكرة غير متاحة أو لا تملك صلاحية عرضها.':
      'This ticket is unavailable or you are not allowed to view it.',
  'الحالة': 'Status',
  'تاريخ الإنشاء': 'Created on',
  'آخر تحديث': 'Last updated',
  'وصف التذكرة': 'Ticket description',
  'تعذر الاتصال بخدمة الغرف حالياً. تحقق من اتصال الإنترنت ثم حاول مجدداً.': 'Unable to connect to the room service right now. Check your Internet connection and try again.',
  'بصفتك مالك الغرفة، ستنتقل الملكية تلقائياً إلى عضو متبقٍ. هل تريد المتابعة؟': 'As the room owner, ownership will automatically transfer to a remaining member. Do you want to continue?',
  'انتقلت ملكية الغرفة إليك.': 'Room ownership was transferred to you.',
  'انتقلت ملكية الغرفة إلى {name}.':
      'Room ownership was transferred to {name}.',
  'إشعارات الهاتف': 'Phone notifications',
  'يسمح بإظهار الرسائل الخاصة ودعوات الغرف في شريط إشعارات الهاتف حتى عند استخدام تطبيق آخر.': 'Allows private messages and room invitations to appear in the phone notification bar even while using another app.',
  'تم تفعيل إشعارات الهاتف.': 'Phone notifications were enabled.',
  'تم إيقاف إشعارات الهاتف.': 'Phone notifications were turned off.',
  'لم يمنح النظام إذن الإشعارات.':
      'The system did not grant notification permission.',
  '{name} غير متصل حالياً. يمكنك إرسال الرسالة وسيصله إشعار الهاتف إن كان مفعّلاً.': '{name} is currently offline. You can send the message and they will receive a phone notification if it is enabled.',
  'غرفة بكلمة مرور': 'Password-protected room',
  'اكتب رمز الغرفة': 'Enter the room code',
  'دخول': 'Enter',
  'الرمز غير صحيح. أعد المحاولة أو اطلب الرمز من مالك الغرفة.':
      'The code is incorrect. Try again or ask the room owner for the code.',
  'الرمز غير صحيح. أعد المحاولة أو اطلب الرمز من مالك الغرفة. تبقت {count} محاولات.': 'The code is incorrect. Try again or ask the room owner for the code. {count} attempts remain.',
  'بلغت الحد الأقصى: ثلاث محاولات خلال ثماني دقائق. انتظر ثم اطلب رمزاً صحيحاً من مالك الغرفة.': 'You have reached the limit: three attempts in eight minutes. Wait, then ask the room owner for the correct code.',
  'تعذر التحقق من رمز الغرفة حالياً. تحقق من اتصال الإنترنت ثم حاول مجدداً.': 'Unable to verify the room code right now. Check your internet connection and try again.',
  'غرفة الصديق محمية بكلمة مرور. افتحها من قائمة الغرف وأدخل الرمز الذي شاركه المالك.': 'Your friend’s room is password-protected. Open it from the room list and enter the code shared by its owner.',
  'الدعوة تخص غرفة محمية بكلمة مرور. افتحها من قائمة الغرف وأدخل الرمز الذي شاركه المالك.': 'This invitation is for a password-protected room. Open it from the room list and enter the code shared by its owner.',
  'خصوصية الغرفة': 'Room privacy',
  'غرفة عامة': 'Public room',
  'استئذان': 'Ask to enter',
  'كلمة مرور': 'Password',
  'اكتب كلمة مرور الغرفة': 'Enter a room password',
  'اكتب كلمة مرور من أربعة أحرف على الأقل.':
      'Enter a password of at least four characters.',
  'إنشاء الغرفة': 'Create room',
  'تعذر إنشاء الغرفة الخاصة بكلمة مرور.':
      'Unable to create the password-protected room.',
  'استجاب خادم الغرف ببيانات غير صالحة.':
      'The room server returned invalid data.',
  'اختر دخول الغرفة الخاصة': 'Choose private room access',
  'حفظ': 'Save',
  'غرفة {room} خاصة بكلمة مرور. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Room {room} is password-protected. Members: {count}. Long press to view room members.',
  'غرفة {room} خاصة بالاستئذان. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Room {room} is private by request. Members: {count}. Long press to view room members.',
  'اختر نمط المباراة': 'Choose match mode',
  'خمس أهداف': 'Five goals',
  'أهداف حرة': 'Free goals',
  'اختر مدة الأهداف الحرة': 'Choose free-goals duration',
  '{minutes} دقائق': '{minutes} minutes',
  'تعادل، أحسنت': 'Draw — well played',
  '{playerOne} {scoreOne}، {playerTwo} {scoreTwo}، الدقائق المتبقية {minutes}.': '{playerOne} {scoreOne}, {playerTwo} {scoreTwo}, minutes remaining {minutes}.',
  '{playerOne} {scoreOne}، {playerTwo} {scoreTwo}.':
      '{playerOne} {scoreOne}, {playerTwo} {scoreTwo}.',
  'لا يوجد أصدقاء لدعوتهم حالياً.': 'There are no friends to invite right now.',
  'اختر صديقاً لإرسال دعوة صالحة لمدة ثلاث دقائق.':
      'Choose a friend to send an invitation valid for three minutes.',
  'ستصل الدعوة إلى الرسائل وإشعار الهاتف إن كان مفعّلاً.': 'The invitation will appear in messages and as a phone notification if enabled.',
  'لا توجد رسائل. اكتب أول رسالة الآن.':
      'There are no messages. Write the first one now.',
};

const englishV3 = {
  'فاقد الاتصال بالغرفة': 'Disconnected from the room',
  '{name} فقد الاتصال بالغرفة.': '{name} lost connection to the room.',
  '{name} استعاد الاتصال بالغرفة.': '{name} restored connection to the room.',
  'استعدت الاتصال بالغرفة.': 'You restored connection to the room.',
  // **وصيغة «أنا» من الفقد (ع١٧).** كان الملفّ يحمل «استعدت الاتصال» بلا
  // مقابلها في الفقد — فالمنصّة كانت تُعلن انقطاع **الآخرين** فقط، وصاحب
  // الحاجة (من انقطع عنه) لا يسمع كلمة. والنصّ بلا اسم يعني صاحبه.
  'فقدت الاتصال بالغرفة، تجري محاولة إعادة الاتصال.':
      'You lost connection to the room, attempting to reconnect.',
  'هذا العضو في الغرفة بالفعل.': 'This member is already in the room.',
  'المالك: {owner}.': 'Owner: {owner}.',
  'كلمة مرور الغرفة من 1 إلى 16 حرفاً أو رقماً.':
      'The room password must be 1 to 16 letters or numbers.',
  'جارٍ التحقق من رمز الغرفة.': 'Verifying the room code.',
  'جارٍ فتح الغرفة. انتظر لحظة.': 'Opening the room. Please wait a moment.',
  'لعبة 99 جاهزة. انتظر بدء الجولة.':
      '99 is ready. Wait for the round to begin.',
  'تم إنشاء غرفة 99.': '99 room created.',
  'غرف 99': '99 rooms',
  'لا توجد غرف 99 حالياً.': 'There are no 99 rooms right now.',
  'غرف 99: {count}': '99 rooms: {count}',
  'غرفة 99 {room}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.':
      '99 room {room}. Members: {count}. Long press to view room members.',
  'غرفة 99 {room}': '99 room {room}',
  'اضغط للعب البطاقة.': 'Tap to play this card.',
  'انتظر دورك للعب البطاقة.': 'Wait for your turn to play a card.',
  '{player} لعب {card}، المجموع الحالي {total}.':
      '{player} played {card}. Current total: {total}.',
  'حظ موفق في المرة القادمة': 'Better luck next time.',
  'دورك.': 'Your turn.',
  'دور {name}.': '{name}’s turn.',
  'المجموع الحالي {total}.': 'Current total: {total}.',
  'اختر كيفية اللعب': 'Choose how to play it',
  'يتطلب بدء لعبة 99 من لاعبين إلى ثمانية لاعبين نشطين.':
      'Starting 99 requires two to eight active players.',
  'وضع الفرق يحتاج أربعة لاعبين نشطين وتحديد زميلك.':
      'Team mode requires four active players and a selected teammate.',
  'اختر نقاط بداية من 1 إلى 30.': 'Choose starting points from 1 to 30.',
  'اختر نمط اللعب': 'Choose play mode',
  'فردي': 'Individual',
  'فرق 2 ضد 2': 'Teams: 2 vs 2',
  'اختر زميلك': 'Choose your teammate',
  'نقاط البداية': 'Starting points',
  'من 1 إلى 30': 'From 1 to 30',
  'كيفية لعب 99': 'How to play 99',
  'اختر بطاقة من بطاقاتك الثلاث عند دورك. الهدف هو بلوغ 33 أو 66 أو 99 بدقة من دون تجاوز 99. اسحب للأعلى لمعرفة الدور، ولليمين لمعرفة المجموع، ولليسار لمعرفة النتائج.': 'Choose one of your three cards on your turn. Reach 33, 66, or 99 exactly without going over 99. Swipe up for the turn, right for the total, and left for the scores.',
  '{name} دخل إلى GamePlanet.': '{name} entered GamePlanet.',
  '{name} خرج من GamePlanet.': '{name} left GamePlanet.',
  'المستخدمون المتصلون': 'Online users',
  'البحث عن مستخدم': 'Search for a user',
  'اكتب الاسم الظاهر أو المعرّف': 'Enter the display name or handle',
  'بحث': 'Search',
  'المستخدمون المتصلون: {count}': 'Online users: {count}',
  'لا يوجد مستخدمون متصلون مطابقون حالياً.':
      'No matching online users right now.',
  'تعذر تحميل المستخدمين المتصلين. حاول مرة أخرى.':
      'Unable to load online users. Please try again.',
  'جارٍ تحميل المستخدمين المتصلين.': 'Loading online users.',
  'في غرفة خاصة.': 'In a private room.',
  'متصل الآن.': 'Online now.',
  'في الرئيسية.': 'On the home screen.',
  'في دردشة صوتية.': 'In voice chat.',
  'تم فتح الباب. دخلت غرفة الصديق.':
      'The door opened. You entered your friend’s room.',
  '{name}. {status}. اضغط لفتح الملف الشخصي، أو اضغط مطولاً للتتبع.':
      '{name}. {status}. Tap to open the profile, or long press to follow.',
  'متصل الآن. {room}': 'Online now. {room}',
  'في غرفة كرة الهدف.': 'In a Goalball room.',
  'في غرفة 99.': 'In a 99 room.',
  'في غرفة دردشة.': 'In a chat room.',
  'إضافة صديق': 'Add a friend',
  'اكتب معرّف المستخدم أو اسمه الظاهر ثم اضغط بحث.':
      'Enter the user handle or display name, then select Search.',
  'اكتب حرفين على الأقل للبحث عن مستخدم.':
      'Enter at least two characters to search for a user.',
  'لا يوجد مستخدم مطابق للاسم أو المعرّف الذي أدخلته.':
      'No user matches the name or handle you entered.',
  'اختر مستخدماً من النتائج لفتح ملفه الشخصي.':
      'Choose a user from the results to open their profile.',
  'تعذر البحث عن المستخدم حالياً. حاول مرة أخرى.':
      'Unable to search for a user right now. Please try again.',
  'فتح الملف الشخصي': 'Open profile',
  '99 لعبة بطاقات صوتية. تختار بطاقة في دورك لتغيير المجموع المشترك. الهدف هو بلوغ 33 و66 و99 بدقة، وعدم تجاوز 99.': '99 is an audio card game. On your turn, choose a card to change the shared total. Reach 33, 66, and 99 exactly, without going over 99.',
  'يبدأ مالك الغرفة الجولة عند وجود لاعبين نشطين من اثنين إلى ثمانية. يحدد نقاط البداية من 1 إلى 30 وتطبق بالتساوي. عند وجود أربعة لاعبين يستطيع اختيار فردي أو فرق 2 ضد 2، وفي غير ذلك يكون اللعب فردياً.': 'The room owner starts a round with two to eight active players. They set starting points from 1 to 30 for everyone. With four players, the owner can choose individual play or two teams of two; every other player count uses individual play.',
  'لكل لاعب ثلاث بطاقات خاصة به. بعد لعب بطاقة تصل بطاقة بديلة فوراً ليبقى في يده ثلاث بطاقات. إذا انتهت الحزمة يعاد خلط البطاقات تلقائياً. لا يرى اللاعب إلا بطاقاته، بينما يرى الجميع البطاقة التي لعبت والمجموع والدور.': 'Each player has three private cards. A replacement arrives immediately after a card is played, keeping three cards in hand. When the deck ends, cards are reshuffled automatically. A player sees only their cards; everyone sees the played card, total, and turn.',
  'بطاقات 3 إلى 8 تضيف قيمتها إلى المجموع. بطاقة 9 لا تغيّر المجموع. بطاقة King تضيف 10. لا توجد Queen في الحزمة؛ الحزمة 48 بطاقة فقط.': 'Cards 3 through 8 add their value to the total. Card 9 leaves the total unchanged. King adds 10. There are no Queens in the deck; it contains 48 cards only.',
  'Ace يضيف 1 أو 11 حسب اختيارك. بطاقة 10 تضيف 10 أو تطرح 10 حسب اختيارك. بطاقة 2 تضاعف المجموع عادة، لكنها تنصفه إذا كان زوجياً وأكبر من 49. بطاقة 4 تضيف 4 وتعكس اتجاه الدور. Jack يضيف 10 ويتخطى اللاعب التالي.': 'Ace adds 1 or 11, as you choose. Card 10 adds or subtracts 10, as you choose. Card 2 usually doubles the total, but halves it when the total is even and greater than 49. Card 4 adds 4 and reverses turn direction. Jack adds 10 and skips the next player.',
  'الوصول الدقيق إلى 33 أو 66 يجعل الآخرين يخسرون نقطة واحدة. الوصول الدقيق إلى 99 يجعل الآخرين يخسرون نقطتين وتنتهي الجولة. تجاوز 33 أو 66 يخصم نقطة من اللاعب الذي تجاوز. تجاوز 99 يخصم نقطتين، أو ثلاث نقاط إذا كان التجاوز ببطاقة 2، ثم تنتهي الجولة.': 'Reaching exactly 33 or 66 makes every other player lose one point. Reaching exactly 99 makes every other player lose two points and ends the round. Going past 33 or 66 costs the player who passed it one point. Going past 99 costs two points, or three with card 2, and ends the round.',
  'توجد الفرق عند أربعة لاعبين فقط. يختار المالك زميله، ويشترك كل فريق في النقاط والخسارة. لا يأتي دوران متتاليان للفريق نفسه. عندما يلعب أحد أعضاء الفريق Jack، يتخطى المنافس التالي ويأتي الدور مباشرة إلى زميله.': 'Teams are available with exactly four players. The owner chooses a teammate, and each team shares points and losses. The same team never takes consecutive turns. When a team member plays Jack, the next opponent is skipped and play goes directly to their teammate.',
  'تبدأ النقاط بالقيمة التي اختارها المالك. كل خسارة تنقص النقاط وفق القاعدة. عندما تصل نقاط لاعب أو فريق إلى صفر يخرج من المباراة. آخر لاعب أو فريق بقيت لديه نقاط هو الفائز.': 'Points begin at the value selected by the owner. Each loss reduces points by the applicable rule. A player or team leaves the match when their points reach zero. The last player or team with points wins.',
  'مع قارئ الشاشة اسحب بإصبعين إلى الأعلى لمعرفة الدور، وإلى اليمين لمعرفة المجموع، وإلى اليسار لمعرفة نتائج الجميع. من دون قارئ الشاشة استعمل السحبات نفسها بإصبع واحد. تعمل الإيماءات فوراً ولا تغيّر البطاقة أو الدور.': 'With a screen reader, swipe up with two fingers for the turn, right for the total, and left for every score. Without a screen reader, use the same swipes with one finger. These gestures work immediately and do not change a card or turn.',
  'يمكن للمالك إضافة بوت عادي أو صعب قبل الجولة. لا يضاف البوت نفسه مرتين إلى الغرفة. المتفرجون يشاهدون ويسمعون التطورات ولا تدخل نقاطهم أو بطاقاتهم في اللعب.': 'Before the round, the owner can add a normal or hard bot. The same bot cannot be added twice to one room. Spectators watch and hear the action, but their points and cards never enter play.',
  'قبل بدء الجولة': 'Before the round',
  'اليد والدور': 'Hand and turns',
  'البطاقات العادية': 'Regular cards',
  'البطاقات ذات الاختيار أو الأثر': 'Cards with choices or effects',
  '33 و66 و99 والعقوبات': '33, 66, 99, and penalties',
  'الفِرق 2 ضد 2': 'Two-versus-two teams',
  'النقاط والفوز': 'Points and winning',
  'الإيماءات والمعلومات': 'Gestures and information',
  'البوتات والمتفرجون': 'Bots and spectators',
  'طاولة الدردشة': 'Chat table',
  'الدومينو': 'Dominoes',
  'الشطرنج': 'Chess',
  'لودو': 'Ludo',
};

const englishV4 = {
  'تم إنشاء غرفة {name}.': '{name} room created.',
  'الدردشة': 'chat',
  'اللعبة': 'game',
  'لا توجد غرف {name} حالياً.': 'There are no {name} rooms at the moment.',
  'غرف {name}: {count}': '{name} rooms: {count}',
  'غرفة {game} {room}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.':
      '{game} room {room}. Members: {count}. Long press to view room members.',
  'غرفة {game} {room}': '{game} room {room}',
  'إرسال رسالة': 'Send a message',
  'اكتب رسالة': 'Write a message',
  'الحد الأقصى: 300 حرفاً.': 'Maximum: 300 characters.',
  'إلغاء إرسال': 'Cancel sending',
  'الرسائل السابقة': 'Previous messages',
  'الرسائل السابقة ({count})': 'Previous messages ({count})',
  'عدد الرسائل: {count}': 'Message count: {count}',
  'ترتيب الرسائل': 'Message order',
  'الأحدث أولاً': 'Newest first',
  'الأقدم أولاً': 'Oldest first',
  'لا توجد رسائل سابقة.': 'There are no previous messages.',
  'حذف الرسائل': 'Delete messages',
  'هل تريد حذف جميع الرسائل الخاصة مع {name}؟':
      'Delete all private messages with {name}?',
  'حذف كل الرسائل': 'Delete all messages',
  'تم حذف جميع الرسائل الخاصة.': 'All private messages were deleted.',
  'تعذر تحميل الرسائل السابقة.': 'Unable to load previous messages.',
  'يجب تسجيل الدخول للمراسلة.': 'You must sign in to send messages.',
  'أنت محظور شخصيًا من طرف {name}.': 'You are personally blocked by {name}.',
  'جارٍ البحث عن المستخدمين.': 'Searching for users.',
  'اكتب حرفين على الأقل للبحث عن مستخدم.':
      'Enter at least two characters to search for a user.',
  'جارٍ تحميل رسائل الغرفة.': 'Loading room messages.',
  'جارٍ تحميل الغرفة.': 'Loading room.',
  'لا يمكنك إرسال رسالة لأن مالك الغرفة عطّل الدردشة الكتابية عنك.': 'You cannot send a message because the room owner disabled text chat for you.',
  'جارٍ تحميل قائمة الأصدقاء.': 'Loading the friends list.',
  'جارٍ تحميل الأصدقاء المتصلين.': 'Loading online friends.',
  'جارٍ التحقق من الاتصال.': 'Checking the connection.',
  'جارٍ حذف الحساب.': 'Deleting the account.',
  'تفضل. تم فتح الباب. دخلت الغرفة {room}.':
      'Welcome. The door is open. You entered {room}.',
  'كلمة المرور خاطئة. أعد المحاولة.': 'Incorrect password. Try again.',
  'كلمة المرور خاطئة. لديك {count} محاولات متبقية خلال ثماني دقائق.': 'Incorrect password. You have {count} attempts remaining within eight minutes.',
  'تم تفعيل إشعارات الهاتف وتسجيل هذا الجهاز.':
      'Phone notifications are enabled and this device is registered.',
  'تم إيقاف إشعارات الهاتف.': 'Phone notifications are disabled.',
  'إذن إشعارات Android غير مفعّل. فعّل الإشعارات من إعدادات النظام ثم أعد المحاولة.': 'Android notification permission is not enabled. Enable notifications in system settings and try again.',
  'تعذر الحصول على رمز إشعارات هذا الجهاز. تحقق من إعداد Firebase ثم أعد المحاولة.': 'Could not obtain this device notification token. Check Firebase configuration and try again.',
  'انتهت جلسة الدخول. سجّل الدخول مجدداً ثم فعّل الإشعارات.':
      'Your sign-in session expired. Sign in again, then enable notifications.',
  'تم تفعيل إذن Android، لكن تعذر تسجيل الجهاز بالخادم. تحقق من نشر Worker وإعدادات Firebase ثم أعد المحاولة.': 'Android permission is enabled, but the device could not be registered with the server. Check the Worker deployment and Firebase configuration, then try again.',

  'الخادم تحت الصيانة. يرجى الخروج من التطبيق والمحاولة بعد اكتمال التحديث.': 'GamePlanet is under maintenance. Please leave the app and try again after the update is complete.',
  'يوجد تحديث جديد. حدّث التطبيق إلى آخر إصدار لاستخدام GamePlanet.': 'A new update is available. Update to the latest version to use GamePlanet.',
  'سيعود GamePlanet بعد اكتمال الصيانة.':
      'GamePlanet will return after maintenance is complete.',
  'فتح صفحة التحديث': 'Open update page',
  'جارٍ التحقق من حالة الخادم.': 'Checking server status.',
  'تعذر الاتصال بالخادم حاليًا. يرجى المحاولة مرة أخرى.':
      'The server is currently unavailable. Please try again.',
  'GamePlanet تحت الصيانة': 'GamePlanet under maintenance',
  'تحديث التطبيق مطلوب': 'App update required',
  'سيتم إعادة تشغيل خادم GamePlanet. يرجى الخروج من التطبيق الآن.':
      'The GamePlanet server will restart. Please leave the app now.',
  'يوجد تحديث إجباري. حدّث التطبيق إلى آخر إصدار لاستخدام GamePlanet.': 'A mandatory update is available. Update to the latest version to use GamePlanet.',
  'جارٍ تحميل ملف الصديق.': 'Loading the friend profile.',
  'جارٍ تحميل الرسائل السابقة.': 'Loading previous messages.',
  'تحديث داخلي متاح': 'Internal update available',
  'توجد أصوات أو ملفات جديدة. اضغط تحديث الآن لتنزيلها، ثم أغلق التطبيق وأعد فتحه لتطبيق التغييرات. الإصدار: {version}.': 'New sounds or files are available. Tap Update now to download them, then close and reopen the app to apply the changes. Version: {version}.',
  'لاحقًا': 'Later',
  'تحديث الآن': 'Update now',
  'اكتمل التحديث الداخلي': 'Internal update complete',
  'تم تنزيل التحديث الداخلي بنجاح. أغلق التطبيق وأعد فتحه لتطبيق الأصوات والملفات الجديدة.': 'The internal update was downloaded successfully. Close and reopen the app to apply the new sounds and files.',
  'إغلاق التطبيق': 'Close app',
  'تعذر تنزيل التحديث الداخلي. ستبقى النسخة الحالية فعالة.': 'The internal update could not be downloaded. The current version will remain active.',
  'رفض دعوة الغرفة': 'Decline room invitation',
  'استبدال': 'Replace',
  'استبدال اللاعب': 'Replace player',
  'اختر العضو البديل': 'Choose a replacement member',
  'لا يوجد عضو مؤهل للاستبدال.':
      'No eligible member is available for replacement.',
  'تم إرسال طلب استبدال اللاعب إلى الخادم.':
      'The player replacement request was sent to the server.',
  'لا توجد مباراة قابلة للاستبدال.':
      'There is no match available for replacement.',
  'لا يمكن تنفيذ الاستبدال الآن.': 'Replacement cannot be performed now.',
  'تم استبدال اللاعب {outgoing} بالعضو {incoming}.':
      '{outgoing} was replaced by {incoming}.',
  'لا يمكن الاستبدال أثناء تنفيذ حركة أو مؤثر حالي.':
      'Replacement is unavailable while a move or effect is in progress.',
  'العضو البديل غير مؤهل أو أصبح متفرجًا.':
      'The replacement member is not eligible or has become a spectator.',
  'يجب أن يكون العضو البديل متصلًا حاليًا.':
      'The replacement member must be connected now.',
  'تعذر حفظ الغرفة في قاعدة البيانات. حاول مرة أخرى.':
      'The room could not be saved to the database. Please try again.',
  'تعذر الاتصال بقاعدة البيانات. تحقق من إعداد Firebase ثم أعد المحاولة.': 'The database is unavailable. Check the Firebase configuration and try again.',
  'قاعدة البيانات غير متاحة': 'Database unavailable',
};

const englishAdmin = {
  'مركز المستخدمين': 'Users Center',
  'البحث عن حسابات المستخدمين وإدارة الحظر.':
      'Search for user accounts and manage bans.',
  'تم حظر المستخدم بنجاح': 'User banned successfully',
  'حدث خطأ في تحميل المستخدمين.': 'Error loading users.',
  'لا يوجد مستخدمون حالياً.': 'No users found.',
  'حظر الحساب': 'Ban',
  'قائمة المستخدمين المحظورين': 'Banned Users List',
  'تم فك الحظر بنجاح': 'User unbanned successfully',
  'حُظر الحساب فقط — لا بصمة مسجَّلة لهذا الجهاز بعد، فيمكنه الدخول بحساب جديد من الجهاز نفسه.': 'Account banned only — no device fingerprint is recorded yet, so they can sign in again with a new account from the same device.',
  'أُلغي حظر الحساب، لكن تعذّر رفع الحظر عن الجهاز — قد يبقى محجوباً عند فتح التطبيق.': 'Account restored, but the device ban could not be lifted — the device may stay blocked when the app opens.',
  'لا يوجد مستخدمون محظورون حالياً.': 'No banned users right now.',
  'إلغاء حظر المستخدم': 'Unban user',
  'لوحة الإدارة': 'Admin Dashboard',
  'مركز الصيانة والتحديثات': 'Maintenance & Updates Center',
  'التحكم في وضع الصيانة وإجبار اللاعبين على التحديث.':
      'Control maintenance mode and force player updates.',
  'تم حفظ إعدادات الصيانة والتحديثات بنجاح':
      'Maintenance and updates configuration saved successfully',
  'وضع الصيانة (طرد الجميع ومنع الدخول)':
      'Maintenance Mode (Kick everyone and prevent entry)',
  'تفعيل هذا الخيار سيمنع الجميع من دخول التطبيق فوراً':
      'Enabling this will prevent everyone from entering the app immediately',
  'رسالة الصيانة التي ستظهر للاعبين': 'Maintenance message to show to players',
  'إعدادات التحديث الإجباري': 'Forced Update Settings',
  'أقل إصدار مسموح به (مثال: 1.0.0)': 'Minimum Supported Version (e.g., 1.0.0)',
  'أي شخص لديه إصدار أقل من هذا سيُجبر على التحديث ولن يدخل.':
      'Anyone with a version lower than this will be forced to update.',
  'أحدث إصدار (مثال: 1.0.1)': 'Latest Version (e.g., 1.0.1)',
  'رابط التحديث (المتجر أو الموقع)': 'Update URL (Store or Website)',
  'رسالة التحديث الإجباري': 'Forced update message',
  'حفظ وتطبيق التغييرات فوراً': 'Save and Apply Changes Immediately',
  'ترقية لمدير': 'Make Admin',
  'تم تعيين المستخدم كمدير بنجاح!': 'User successfully made an admin!',
  'حذف التذكرة': 'Delete Ticket',
  'هل أنت متأكد من رغبتك في حذف هذه التذكرة؟':
      'Are you sure you want to delete this ticket?',
  'تم حذف التذكرة بنجاح': 'Ticket deleted successfully',
  'تعذر حذف التذكرة. حاول مرة أخرى.':
      'Could not delete ticket. Please try again.',
};

const englishV5 = {
  'مركز الإدارة': 'Administration Center',
  'مركز التذاكر': 'Tickets Center',
  'مركز الصيانة': 'Maintenance Center',
  'تأكيد فك الحظر': 'Confirm Unban',
  'تأكيد حظر المستخدم': 'Confirm User Ban',
  'هل تريد بالتأكيد فك الحظر عن {name}؟':
      'Are you sure you want to unban {name}?',
  'هل تريد حظر {name} ومنعه من تسجيل الدخول؟':
      'Do you want to ban {name} and prevent them from logging in?',
  'فشلت العملية': 'Operation failed',
  'إلغاء صفة المدير': 'Revoke Admin Status',
  'تأكيد تعيين كمدير': 'Confirm Admin Appointment',
  'هل تريد بالتأكيد إلغاء صلاحيات الإدارة عن {name}؟':
      'Are you sure you want to revoke admin privileges from {name}?',
  'هل تريد بالتأكيد تعيين {name} كمدير للمنصة؟ سيمتلك صلاحيات الإدارة الكاملة في التطبيق.': 'Are you sure you want to appoint {name} as platform admin? They will have full administrative privileges in the app.',
  'إلغاء الإدارة': 'Revoke Admin',
  'تعيين كمدير': 'Appoint as Admin',
  'تم إلغاء صلاحيات الإدارة بنجاح': 'Admin privileges revoked successfully',
  'تم تعيين المستخدم كمدير بنجاح': 'User appointed as admin successfully',
  'غير متوفر': 'Not available',
  'غير محددة': 'Not specified',
  'النبذة التعريفية': 'Bio',
  'لا توجد نبذة': 'No bio available',
  'تاريخ التسجيل': 'Registration Date',
  'الرتبة': 'Role',
  'مشرف نظام': 'System Admin',
  'مستخدم عادي': 'Regular User',
  'ابحث بالاسم، المعرّف (@handle)، أو البريد...':
      'Search by name, handle (@handle), or email...',
  'تعذر تحميل المستخدمين': 'Unable to load users',
  'إجمالي المستخدمين': 'Total Users',
  'نتائج البحث': 'Search Results',
  'لا يوجد مستخدمون مسجلون حالياً.': 'No registered users currently.',
  'لا توجد نتائج مطابقة لبحثك.': 'No results matched your search.',
  'مشرف': 'Admin',
  'محظور': 'Banned',
  'الكل': 'All',
  'ابحث في عنوان التذكرة أو بريد المستخدم...':
      'Search ticket subject or user email...',
  'تعذر تحميل التذاكر': 'Unable to load tickets',
  'لا توجد تذاكر تطابق الفلتر المحدد.': 'No tickets match the selected filter.',
  'لا توجد أي تذاكر دعم حتى الآن.': 'No support tickets yet.',
  'تم الرد': 'Replied',
  'لوحة الإدارة - Super Admin': 'Admin Dashboard - Super Admin',
  'إدارة استفسارات المستخدمين ومشاكلهم والرد عليها.':
      'Manage and respond to user inquiries and problems.',
  'تفعيل هذا الخيار سيمنع جميع اللاعبين من دخول التطبيق فوراً': 'Enabling this option will immediately prevent all players from entering the app',
  'النظام يخضع للصيانة الدورية، سنعود قريباً...':
      'The system is undergoing scheduled maintenance, we will be back soon...',
  'إعدادات التحديث الإجباري والتوافق': 'Forced Update & Compatibility Settings',
  'أقل إصدار مسموح به (مثال: 1.10.17)':
      'Minimum allowed version (e.g., 1.10.17)',
  'أي إصدار أقل من هذا سيُجبر على التحديث ولن يدخل التطبيق.': 'Any version below this will be forced to update and will not access the app.',
  'أحدث إصدار (مثال: 1.10.18)': 'Latest version (e.g., 1.10.18)',
  'رابط التحديث (المتجر أو الموقع الرسمي)':
      'Update link (Store or official website)',
  'رسالة التحديث التي تظهر للمستخدمين': 'Update message displayed to users',
  'جار الحفظ والتطبيق...': 'Saving and applying...',
  'حدث خطأ في تحميل التذاكر.': 'An error occurred while loading tickets.',
  'لا توجد تذاكر حالياً.': 'No tickets currently.',
  'تم الحل': 'Resolved',
  'الموضوع': 'Subject',
  'الوصف': 'Description',
  'رد الإدارة': 'Admin Reply',
  'إرسال الرد وإغلاق التذكرة': 'Send Reply & Close Ticket',
  'تم حفظ الرد وتحديث حالة التذكرة بنجاح':
      'Reply saved and ticket status updated successfully',
  'تعذر حفظ التغييرات': 'Unable to save changes',
  'إدارة التذكرة': 'Manage Ticket',
  'وصف التذكرة المرسل من المستخدم:': 'Ticket description submitted by user:',
  'رد الإدارة:': 'Admin reply:',
  'اكتب رد الإدارة الذي سيظهر للمستخدم هنا...':
      'Write the admin response that will appear to the user here...',
  'تحديث حالة التذكرة:': 'Update ticket status:',
  'جار الحفظ...': 'Saving...',
  'حفظ الرد وتحديث الحالة': 'Save Reply & Update Status',
  'جهازك محظور': 'Your device is banned',
  'تم حظر هذا الجهاز من استخدام التطبيق لانتهاك الشروط. لا يمكنك الدخول للتطبيق.': 'This device has been banned from using the app for violating terms. You cannot enter the app.',
  'خروج من التطبيق': 'Exit App',
  'افتح غرفة من القائمة لعرض رسائلها هنا.':
      'Open a room from the list to view its messages here.',
  'تعذر تحميل الغرفة النشطة. تحقق من الاتصال ثم حاول مرة أخرى.':
      'Unable to load active room. Check connection then try again.',
  'اضغط لقبول الدعوة أو استخدم زر الرفض.':
      'Tap to accept the invitation or use the reject button.',
  'اكتب رمز الغرفة أولاً.': 'Enter the room passcode first.',
  'بلغت الحد الأقصى: ثلاث محاولات خلال ثماني دقائق. انتظر ثم حاول لاحقاً.': 'Maximum limit reached: 3 attempts within 8 minutes. Please wait and try again later.',
  'الغرفة مزدحمة بمحاولات كثيرة الآن. انتظر دقيقتين ثم أعد المحاولة.': 'This room has too many attempts right now. Wait two minutes, then try again.',
  'الغرفة متاحة للأصدقاء فقط وفق إعدادات خصوصية المالك.': 'The room is only available to friends according to the owner\'s privacy settings.',
  'تعذر التحقق من رمز الغرفة حالياً. تحقق من الإنترنت ثم حاول مجدداً.': 'Unable to verify room passcode right now. Check your internet connection and try again.',
  'تعذر التحقق من رمز الغرفة. حاول مرة أخرى.':
      'Unable to verify room passcode. Please try again.',
  'المحاولات المتبقية: {count}': 'Remaining attempts: {count}',
  'جارٍ التحقق': 'Verifying...',
  'تم إيقاف اللعبة مؤقتاً.': 'The game has been paused.',
  'تم استئناف تشغيل اللعبة.': 'The game has been resumed.',
  'النتيجة النهائية': 'Final Score',
  'جارٍ الاتصال بالدردشة الصوتية. انتظر لحظة.':
      'Connecting to voice chat. Please wait a moment.',
  'صد في اتجاه غير صحيح.': 'Blocked in the wrong direction.',
  'تعذر الاتصال بخادم اللعبة، جارٍ المحاولة...':
      'Unable to connect to the game server, retrying...',
  'إنهاء المباراة الحالية بالكامل': 'End the current match completely',
  'تم إيقاف اللعبة مؤقتاً. يمكنكم التحدث مع بقاء النتيجة.':
      'The game is paused. You can speak while scores remain saved.',
  'تعذر تحميل بيانات الغرفة. حاول مرة أخرى.':
      'Unable to load room data. Please try again.',
  'متصل بالغرفة': 'Connected to room',
  'تم فتح الباب.': 'The door has been opened.',
  'تعذر فتح الباب. حاول مرة أخرى.':
      'Unable to open the door. Please try again.',
  '(المباراة متوقفة مؤقتاً)': '(Match paused)',
  'تم إلغاء طلب الإشعارات السابق.':
      'The previous notification request was cancelled.',
  'تم حفظ التذكرة، لكن تعذر إرسالها بالبريد. حاول لاحقًا.':
      'Ticket saved, but could not be sent via email. Try again later.',
  'بين حرف و80 حرفاً.': 'Between 1 and 80 characters.',
  'العنوان من حرف إلى 80 حرفاً.':
      'Subject must be between 1 and 80 characters.',
  'بين 10 و1500 حرف.': 'Between 10 and 1500 characters.',
  'الوصف يجب أن يكون بين 10 و1500 حرف.':
      'Description must be between 10 and 1500 characters.',
  'حذف هذه التذكرة': 'Delete this ticket',
  'إبلاغ عن مستخدم': 'Report User',
  'مشكلة في الحساب': 'Account Problem',
  'انتهت الجلسة': 'Session expired',
  'فشلت العملية، الرجاء المحاولة لاحقاً':
      'Operation failed, please try again later',
  'تم رفض الدعوة.': 'Invitation rejected.',
  'أنت موجود بالفعل في هذه الغرفة.': 'You are already in this room.',
  'الغرفة عامة ويمكنك الانضمام إليها مباشرة.':
      'The room is public and you can join directly.',
  'هذه الغرفة تحتاج إلى دق الباب.': 'This room requires knocking on the door.',
  'هذه الغرفة تحتاج إلى رمز.': 'This room requires a passcode.',
  'غرفة كرة الهدف {room}': 'Goalball room {room}',
  'اختر قيمة البطاقة أولاً.': 'Choose card value first.',
  'هذه البطاقة لم تعد في يدك.': 'This card is no longer in your hand.',
  'لا يوجد بوت متاح بهذه المواصفات.':
      'No bot available with these specifications.',
  'تشغيل اللعبة': 'Resume Game',
  'إيقاف اللعبة مؤقتاً': 'Pause Game',
  'استئناف المباراة من نفس النتيجة': 'Resume match from current score',
  'إيقاف مؤقت للحديث مع الحفاظ على النتيجة':
      'Pause to talk while preserving the score',
  'الخدمات السحابية غير متاحة في هذه المنصة. البيانات المعروضة محلية وقد لا تحفظ.': 'Cloud services are not available on this platform. Displayed data is local and may not be saved.',
  'تعذر الاتصال بالخدمات السحابية. البيانات المعروضة قد لا تكون متزامنة.': 'Unable to connect to cloud services. Displayed data may not be synchronized.',
  'وضع محلي: الخدمات السحابية غير متاحة على هذه المنصة.':
      'Local mode: Cloud services are not available on this platform.',
  'الخدمات السحابية غير متاحة الآن؛ قد لا تتزامن التغييرات.':
      'Cloud services are currently unavailable; changes may not sync.',
  'لا يوجد مستخدم مطابق للاسم أو المعرّف الذي أدخلته.':
      'No user matched the name or handle you entered.',
  'اختر مستخدماً من النتائج لفتح ملفه الشخصي.':
      'Select a user from the results to open their profile.',
  'اكتب حرفين على الأقل للبحث عن مستخدم.':
      'Enter at least 2 characters to search for a user.',
  'جارٍ فتح ملف {name} الشخصي.': 'Opening {name}’s profile.',
  'تعذر البحث عن المستخدم حالياً. حاول مرة أخرى.':
      'Unable to search for user right now. Please try again.',
  'مالك الغرفة': 'Room owner',
  'اقتراح': 'Suggestion',
  'مشكلة في التطبيق': 'App Problem',
  'GamePlanet تحت الصيانة': 'GamePlanet Under Maintenance',
  'تحديث التطبيق مطلوب': 'App Update Required',
  'قاعدة البيانات غير متاحة': 'Database Unavailable',
  'مرحباً بكم في GamePlanet': 'Welcome to GamePlanet',
  'تم انتهاء صلاحية الدعوة.': 'The invitation has expired.',
  'عام': 'General',
  'سياسة': 'Politics',
  'إسلام': 'Islam',
  'علوم': 'Science',
  'لغات': 'Languages',
  'اجتماعي': 'Social',
  'نفسي': 'Psychology',
  'اختيار نوع الغرفة.': 'Choose room type.',
  'اسم الغرفة.': 'Room name.',
  'خاص': 'Private',
  'موضوع خاص': 'Custom topic',
  'اكتب موضوعك': 'Enter your topic',
  'هيا إلى الغرفة': 'Go to Room',
  'غرفة 99 {room}': '99 room {room}',
  'غرفة {game} {room}': '{game} room {room}',
  'غرفة {room}': 'Room {room}',
  'لا يمكن الاستبدال أثناء تنفيذ حركة أو مؤثر حالي.':
      'Substitution cannot be made during an active move or effect.',
  'يجب أن يكون العضو البديل متصلًا حاليًا.':
      'The substitute member must be currently online.',
  'العضو البديل غير مؤهل أو أصبح متفرجًا.':
      'The substitute member is not eligible or became a spectator.',
  'لا توجد مباراة قابلة للاستبدال.': 'No match available for substitution.',
  'يتطلب بدء لعبة 99 من لاعبين إلى ثمانية لاعبين نشطين.':
      'Starting a 99 game requires 2 to 8 active players.',
  'وضع الفرق يحتاج أربعة لاعبين نشطين وتحديد زميلك.':
      'Team mode requires 4 active players and selecting your partner.',
  'اختر نقاط بداية من 1 إلى 30.': 'Choose starting points between 1 and 30.',
  'لا يمكن إضافة بوت أثناء المباراة.': 'Cannot add a bot during the match.',
  'عند وجود بوت، يجب أن يبقى لاعب بشري واحد نشط فقط قبل بدء المباراة.': 'When a bot is present, only one active human player must remain before starting the match.',
  'يوجد بوت بالفعل في هذه الغرفة.': 'A bot is already present in this room.',
  'لا توجد بوتات متاحة لهذه الغرفة.': 'No bots available for this room.',
  'تعادل، أحسنت': 'Draw, well played',
  'مبروك الفوز': 'Congratulations on winning',
  'حظ موفق في المرة القادمة': 'Good luck next time',
  'لا يمكنك إلغاء وضع المتفرج لأن مالك الغرفة فعّله لك.': 'You cannot disable spectator mode because the room owner enabled it for you.',
  'هذه الواجهة ضمن مسار البناء الحالي. ستُستبدل بالوظيفة الكاملة في المرحلة التالية.': 'This interface is under construction. It will be replaced by the full feature in the next phase.',
};

const englishDialogs = {
  'هل تريد تسجيل الخروج؟': 'Do you want to log out?',
  'هل تريد إلغاء طلب الصداقة؟': 'Do you want to cancel the friend request?',
  'هل تريد إزالة {name} من قائمة الأصدقاء؟':
      'Do you want to remove {name} from your friends list?',
  'هل تريد إرسال طلب صداقة إلى {name}؟':
      'Do you want to send a friend request to {name}?',
  'هل تريد فك الحظر عن {name}؟': 'Do you want to unblock {name}?',
  'هل تريد قبول طلب الصداقة من {name}؟':
      'Do you want to accept the friend request from {name}?',
  'هل تريد رفض طلب الصداقة من {name}؟':
      'Do you want to decline the friend request from {name}?',
  'هل تريد رفض دعوة الغرفة؟': 'Do you want to decline the room invitation?',
  'هل تريد طرد {name} من الغرفة؟': 'Do you want to kick {name} from the room?',
  'هل تريد حظر {name} من الغرفة؟': 'Do you want to ban {name} from the room?',
  'هل تريد تعيين {name} مالكاً للغرفة؟':
      'Do you want to transfer room ownership to {name}?',
  'هل تريد تعيين {name} كمدير للمنصة؟':
      'Do you want to assign {name} as a platform admin?',
  'اضغط للقبول.': 'Tap to accept.',
  'هل تريد حذف حسابك نهائياً؟':
      'Do you want to permanently delete your account?',
  'هل تريد دق باب الغرفة {room}؟':
      'Do you want to knock on the door of {room}?',
  'هل تريد فتح الباب لـ {name}؟': 'Do you want to open the door for {name}?',
  'هل أنت متأكد من رغبتك في حذف هذه التذكرة؟':
      'Are you sure you want to delete this ticket?',
  'هل تريد إلغاء صلاحية هذا الجهاز من الدخول كمدير؟':
      'Do you want to revoke admin access for this device?',
};

const englishVoiceMessages = {
  'الرسائل القديمة': 'Old messages',
  'الرسائل القديمة ({count})': 'Old messages ({count})',
  'الرسائل الكتابية': 'Text messages',
  'الرسائل الصوتية': 'Voice messages',
  'عدد الرسائل الكتابية: {count}': 'Number of text messages: {count}',
  'عدد الرسائل الصوتية: {count}': 'Number of voice messages: {count}',
  'لا توجد رسائل كتابية.': 'No text messages.',
  'لا توجد رسائل صوتية.': 'No voice messages.',
  'تسجيل رسالة صوتية، اضغط مطولاً للتسجيل ثم أفلت للإرسال':
      'Record voice message, press and hold to record, release to send',
  'تم إلغاء التسجيل لأن المدة قصيرة جداً.':
      'Recording cancelled because it was too short.',
  'رسالة صوتية من {name}، المدة: {duration}، {status}، اضغط للاستماع': 'Voice message from {name}, duration: {duration}, {status}, tap to listen',
  'غير مشغلة': 'Unplayed',
  'تم الاستماع': 'Listened',
  'جارٍ تشغيل الرسالة الصوتية...': 'Playing voice message...',
  'إيقاف مؤقت للرسالة الصوتية': 'Pause voice message',
  'تشغيل الرسالة الصوتية': 'Play voice message',
  'حذف كل الرسائل الكتابية': 'Delete all text messages',
  'حذف كل الرسائل الصوتية': 'Delete all voice messages',
  'هل تريد حذف جميع الرسائل الكتابية مع {name}؟':
      'Do you want to delete all text messages with {name}?',
  'هل تريد حذف جميع الرسائل الصوتية مع {name}؟':
      'Do you want to delete all voice messages with {name}?',
  'تم حذف جميع الرسائل الكتابية.': 'All text messages have been deleted.',
  'تم حذف جميع الرسائل الصوتية.': 'All voice messages have been deleted.',
  'رسالة صوتية': 'Voice message',
  '🎤 رسالة صوتية': '🎤 Voice message',
  'آخر رسالة صوتية': 'Latest voice message',
  'استمع إلى آخر رسالة صوتية': 'Listen to the latest voice message',
  'تم الإرسال': 'Sent',
  'تم التسليم': 'Delivered',
  'تمت القراءة': 'Read',
  'تم الاستماع إليها': 'Listened',
  'رسالة صوتية مرسلة، المدة: {duration}، الحالة: {status}':
      'Sent voice message, duration: {duration}, status: {status}',
  'الحالة: {status}': 'Status: {status}',
  'الرسالة الصوتية غير متوفرة (تم مسحها من هذا الجهاز).':
      'Voice message unavailable (removed from this device).',
  'انتهت مدة هذه الرسالة الصوتية ولم تعد متوفرة.':
      'This voice message has expired and is no longer available.',
  'متاحة {days} أيام': 'Available for {days} days',
  'متاحة {hours} ساعات': 'Available for {hours} hours',
  'ستنتهي قريباً — متاحة {hours} ساعات':
      'Expiring soon — available for {hours} hours',
  'تم الاستماع إلى رسالتك الصوتية من قِبل {name}':
      'Your voice message was listened to by {name}',
  'حذف الرسالة من عند الطرفين': 'Delete for everyone',
  'حذف الرسالة من عندي': 'Delete for me',
  'تنزيل الرسالة إلى الهاتف': 'Download to phone',
  'نسخ الرسالة إلى الحافظة': 'Copy to clipboard',
  'تحديد الكل': 'Select all',
  'إلغاء التحديد': 'Clear selection',
  'المحدد: {count}': 'Selected: {count}',
  'الرسالة محددة': 'Message selected',
  'الرسالة غير محددة': 'Message not selected',
  'تم إلغاء التحديد.': 'Selection cleared.',
  'تم تحديد الرسالة. المحدد: {count}':
      'Message selected. Selected: {count}',
  'تم إلغاء تحديد الرسالة. المحدد: {count}':
      'Message deselected. Selected: {count}',
  'هل تريد حذف هذه الرسالة من عند الطرفين؟':
      'Do you want to delete this message for everyone?',
  'هل تريد حذف {count} رسائل محددة من عند الطرفين؟':
      'Do you want to delete {count} selected messages for everyone?',
  'هل تريد حذف هذه الرسالة من عندك فقط؟':
      'Do you want to delete this message for yourself only?',
  'هل تريد حذف {count} رسائل محددة من عندك فقط؟':
      'Do you want to delete {count} selected messages for yourself only?',
  'تم حذف المحدد من عند الطرفين.':
      'Selected messages deleted for everyone.',
  'تم حذف المحدد من عندك.': 'Selected messages deleted for you.',
  'تم تنزيل الرسالة الصوتية إلى الهاتف.':
      'Voice message downloaded to phone.',
  'تم تنزيل {count} رسائل صوتية إلى الهاتف.':
      '{count} voice messages downloaded to phone.',
  'تم تنزيل {saved} رسائل وتعذر تنزيل {failed}.':
      'Downloaded {saved} messages; failed to download {failed}.',
  'تعذر تنزيل الرسالة الصوتية. قد تكون منتهية الصلاحية أو تعذر الاتصال.':
      'Could not download the voice message. It may have expired or the connection failed.',
  'تم نسخ الرسالة إلى الحافظة.': 'Message copied to clipboard.',
  'تم نسخ {count} رسائل إلى الحافظة.':
      '{count} messages copied to clipboard.',
  'لا يمكنك حذف رسالة الطرف الآخر من عند الطرفين.':
      'You cannot delete the other person\'s message for everyone.',
  'تعذر تحديد الرسائل المطلوب حذفها.':
      'Could not identify the messages to delete.',
};

const englishRockPaperScissors = {
  'حجر': 'Rock',
  'ورقة': 'Paper',
  'مقص': 'Scissors',
  '(تم اختيارك)': '(Your choice)',
  'حجر ورقة مقص': 'Rock Paper Scissors',
  'بدء اللعب': 'Start Game',
  'إيقاف اللعب مؤقتاً': 'Pause Game',
  'استئناف اللعب': 'Resume Game',
  'تم إيقاف اللعب مؤقتاً.': 'Game paused.',
  'تم استئناف اللعب.': 'Game resumed.',
  'كيفية اللعب': 'How to Play',
  // شرح كيفية لعب جزيرة الظلام — نصّ كامل يُترجم **كمفتاح واحد**،
  // فالمطابقة في `AppStrings.text` حرفية على النصّ العربي كله.
  // ويحرس وجوده هنا `test/imported_games/dark-island/how_to_play_contract_test.dart`.
  'جزيرة الظلام، كيفية اللعب\n\nالأدوار:\nالحارسة: لاعب واحد يختاره مالك الغرفة أو مدير المباريات أو يكون بوتاً، ومهمته مطاردة الهاربين وإقصاؤهم، وتزداد قوته مع كل مرحلة.\nالهاربون: بقية اللاعبين أو البوتات، ومهمتهم البقاء على قيد الحياة وإكمال المراحل الخمس. إذا أُقصي أحدهم يتحول إلى متفرج دون مقاطعة.\nالمتفرجون: يتابعون الأجواء العامة والدردشة الصوتية للغرفة دون كشف مواقع اللاعبين أو التدخل في اللعب.\n\nكيف تبدأ المباراة:\nبعد انضمام الأعضاء أو إضافة بوت، يحدد المالك أو مدير المباريات الحارس ويبدأ المباراة.\nيبدأ الهاربون بإنزال جوي من الطائرة لمدة عشر ثوانٍ، ويجب القفز قبل انتهائها عبر السحب للأسفل أو النقر مرتين أو اختصار لوحة المفاتيح قبل التحطم.\nيحصل الهارب فور هبوطه على حماية مؤقتة قصيرة تمنع إقصاءه لحظة ملامسة الأرض.\n\nالإيماءات:\nاللعب يتم بالكامل عبر سطح إيماءات واحد دون أزرار متناثرة؛ فعند إيقاف قارئ الشاشة يتولى الصوت الداخلي نطق كل خطوة وحدث، وعند تشغيل TalkBack أو VoiceOver تجتمع كل الأوامر الصالحة في قائمة الإجراءات المخصصة على السطح.\nتبدأ في وضع الدفاع، والسحب بإصبع واحد لليمين يبدّل دائماً بين وضع الدفاع ووضع الهجوم ويعلن تلميح الأفعال الحالية.\nفي وضع الدفاع: السحب بإصبع واحد للأعلى يتقدّم بك خطوة (أو خطوتين مع السرعة)، وللأسفل يتراجع بك خطوة، ولليسار ينقلك إلى المنطقة المجاورة.\nفي وضع الهجوم: السحب بإصبع واحد للأسفل ينفّذ الهجوم، ولليسار يفعّل السرعة، والأعلى يفعل الإنقاذ للهاربين في المراحل 1 إلى 3 عند وجود رفاق أو الاختفاء في المراحل 4 و5 وللحارسة في جميع المراحل.\n\nالمناطق والمسافات:\nالجزيرة خمس مناطق متصلة دائرياً هي الشمالية والجنوبية والشرقية والغربية والوسطى، ولكل منطقة أجواء صوتية مميزة تساعدك على تمييز موقعك.\nفي كل منطقة مسار من 0 إلى 50، وتُحفظ مسافتك كما هي عند الانتقال إلى المنطقة التالية، وتقترب نبرة الخطوات ومنارة الإمداد صوتياً كلما قلّ الفارق.\n\nالقتال:\nلا ينجح الهجوم إلا في المنطقة نفسها مع مواجهة الخصم على مسافة 10 أمتار أو أقل، بمهلة ثانيتين وهجوم متزامن واحد على الحارسة.\nيبدأ الاشتباك بمهارة الحارسة فقط عند تسديد ضربة قريبة على مسافة 3 أمتار أو أقل في نفس الاتجاه، ويشمل ذلك إصابة المختفين عن قرب مع بقاء المختفين محميين من الاستعلام والضرب البعيد.\nأثناء الاشتباك لا يستطيع الهارب التحرك أو التبديل للدفاع، لكن هجمة مضادة واحدة منه تصيب الحارسة وتدفعها 5 أمتار للخلف وتفك الاشتباك فوراً.\nفي المرحلة الرابعة يمكن للهارب على مسافة 6 أمتار أو أقل حجز المواجهة لنفسه وحده حتى يبتعد أو يُهزَم أو يتدخل غيره.\n\nالبطاقات والقدرات:\nالهجوم: عدد ضربات يتصاعد مع كل مرحلة، وإذا هاجمت وأنت مختفٍ ينكشف اختفاؤك فوراً.\nالسرعة: تضاعف خطوتك إلى خطوتين لكل سحبة لمدة دقيقتين مرة واحدة في كل مرحلة.\nالاختفاء: يخفيك عن الخصم والرادار لمدة دقيقة، ويُمنح للحارسة دائماً وللهاربين في المرحلتين الرابعة والخامسة فقط.\nالإنقاذ والإمداد: بطاقة الإنقاذ تنقل هارباً مشتبكاً في منطقتك إلى المنطقة الوسطى الآمنة في المراحل 1 إلى 3، وتهبط صناديق إمداد في المرحلتين الثانية والثالثة تمنح هجوماً أو سرعة أو اختفاءً أو شفاءً.\n\nأزرار الاستعلام أثناء المباراة:\nاستعلام الحارس والهاربين: السحب بإصبعين للأعلى يخبر الهارب بموقع الحارسة (ما لم تكن مختفية) ويخبر الحارسة بمواقع الهاربين الأحياء.\nاستعلام الرفاق: السحب بإصبعين للأسفل يخبر الهارب بمواقع رفاقه إن وُجدوا أو يقرأ وقت التأثير للحارسة.\nعكس الاتجاه: السحب بإصبعين لليسار يلتفت بك في مكانك دون تغيير المسافة.\nالوقت المتبقي وحجز المواجهة: السحب بإصبعين لليمين يحجز المواجهة للهارب في المرحلة الرابعة، أو يقرأ الوقت المتبقي لتأثير السرعة أو الاختفاء.\n\nنظام المراحل:\nعند هزيمة الحارسة تنتقل المباراة إلى المرحلة التالية بحارسة أقوى وبطاقات هجوم أكبر حتى المواجهة الحاسمة في المرحلة الخامسة.\nيفوز الهاربون بإتمام المراحل الخمس، وتفوز الحارسة عند إقصاء جميع الهاربين، مع حفظ مهلة لإعادة الاتصال إذا انقطع مؤقتاً.\n\nإيقاف المباراة:\nيستطيع مالك الغرفة أو مدير المباريات إيقاف المباراة مؤقتاً ثم استئنافها مع تجميد كل المؤقتات والمهل، أو إنهاء المباراة نهائياً في أي وقت.\n\nالاختصارات والإيماءات:\nفي الطائرة، اسحب للأسفل بإصبع واحد أو انقر مرتين أو اضغط الحرف J أو S على لوحة المفاتيح للنزول، أو انقر مرتين على بطاقة القفز مع TalkBack.\nالسحب بإصبع واحد، أعلى يتقدّم أو يستعمل الإنقاذ والاختفاء، أسفل يتراجع أو يهاجم، يسار ينتقل للمنطقة التالية أو يفعّل السرعة، يمين يبدّل بين الدفاع والهجوم.\nالسحب بإصبعين، أعلى لرادار الحارس أو الهاربين، أسفل لرادار الرفاق أو التأثير، يسار لعكس الاتجاه في المكان، يمين لحجز المواجهة بالمرحلة الرابعة أو قراءة وقت التأثير المتبقي.\nالنقر مرتين يقرأ ملخص حالتك المباشر، والضغط المطول لثانية ونصف على مسافة متر أو أقل يفتح صندوق الإمداد، بينما الضغط المطول في أي مكان آخر ينطق دليل الإيماءات السريع.\nمع قارئ الشاشة، افتح قائمة الإجراءات المخصصة على سطح اللعب لتنفيذ كل الأوامر من عقدة واحدة؛ وبالمقابل للوحة المفاتيح الخارجية: استعمل W وS وA وD للأفعال، وT للالتفاف، وQ وE وC للاستعلام والحجز، وI للحالة، وF للإمداد، وH للدليل الصوتي، وJ للنزول من الطائرة.':
      'Dark Island, how to play\n\nRoles:\nGuardian: one player chosen by the room owner or match manager (or a bot), tasked with tracking and eliminating runners, growing stronger each phase.\nRunners: all remaining players or bots, tasked with surviving through all five phases. An eliminated runner becomes a spectator without disruption.\nSpectators: listen to live ambience and room voice chat without seeing hidden positions or interfering in play.\n\nHow the match starts:\nOnce members join or a bot is added, the room owner or match manager selects the guardian and starts the match.\nRunners begin with a 10-second plane airdrop and must jump before time expires via swipe down, double-tap, keyboard shortcut, or TalkBack tap.\nImmediately upon landing, runners receive brief spawn protection preventing instant elimination.\n\nGestures:\nPlay takes place on one unified zero-button gesture surface. With the screen reader off, built-in speech speaks every action and event, while TalkBack or VoiceOver exposes every valid action inside the surface Custom Actions menu.\nYou start in defence mode, and a one-finger swipe right always toggles between defence and attack while announcing current hints.\nIn defence mode, a one-finger swipe up steps forward (two steps with speed), down steps back, and left rotates to the adjacent region.\nIn attack mode, a one-finger swipe down attacks, left activates speed, and up uses rescue for runners with allies in phases 1 to 3 or invisibility in phases 4 and 5 and for the guardian in all phases.\n\nRegions and distances:\nThe island consists of five circularly connected zones (North, South, East, West, and Center), each with distinct ambient soundscapes to help orient you.\nEach zone has a 0 to 50 meter track, preserving your exact distance when shifting zones, while footsteps and crate beacons intensify audibly as gaps close.\n\nCombat:\nAttacks succeed only in the same region while facing the target within 10 meters or less, with a 2-second cooldown and one concurrent runner attack.\nClose engagement triggers from the guardian\'s skill only upon landing a melee hit at 3 meters or less in the same direction, including point-blank hits on hidden runners while stealth still blocks radar queries and ranged attacks.\nWhile engaged, the runner cannot walk or switch to defence, yet landing one counterattack strikes the guardian, knocks her back 5 meters, and breaks free immediately.\nIn phase 4, a runner within 6 meters or less can claim the encounter solo until stepping out, falling, or being interrupted.\n\nCards and abilities:\nAttack: strike charges that scale up with each phase; attacking while invisible reveals your stealth immediately.\nSpeed: doubles movement to two steps per swipe for two minutes, usable once per phase.\nInvisibility: conceals you from radar and ranged sight for one minute, available to the guardian always and to runners in phases 4 and 5.\nRescue and airdrops: rescue warps an engaged ally in your zone safely to the center in phases 1 to 3, and supply crates drop in phases 2 and 3 granting attack, speed, invisibility, or health.\n\nQuery buttons during the match:\nGuardian and runner radar: two-finger swipe up tells a runner where the guardian is (unless hidden) and tells the guardian where living runners are.\nAllies radar: two-finger swipe down locates fellow runners when present, or checks active effect time for the guardian.\nTurn around: two-finger swipe left turns you in place without shifting distance.\nRemaining effect and encounter claim: two-finger swipe right claims the phase 4 encounter for runners or announces active speed or invisibility time left.\n\nPhase system:\nDefeating the guardian advances to the next phase with stronger guardian health and cards up to the final showdown in phase 5.\nRunners win by clearing all five phases and the guardian wins by eliminating every runner, with reconnect grace if disconnected temporarily.\n\nStopping the match:\nThe room owner or match manager can pause the match and resume it with all timers and cooldowns frozen, or end the match permanently anytime.\n\nShortcuts and gestures:\nDuring the plane drop, swipe down with one finger, double-tap, press J or S on a keyboard, or double-tap the Jump card with TalkBack to deploy.\nOne-finger swipes move forward or trigger rescue/invisibility on up, step back or attack on down, switch region or activate speed on left, and toggle defence/attack on right.\nTwo-finger swipes query guardian/runners on up, query allies or effect timer on down, turn in place on left, and claim phase 4 encounter or query remaining effect timer on right.\nDouble-tap reads your live status summary, and long-pressing for 1.5 seconds within 1 meter unlocks a supply crate while long-pressing anywhere else speaks this quick gesture guide.\nWith a screen reader enabled, open Custom Actions on the play surface to trigger any command from one node. For External Keyboard, use W S A D to act, T to turn, Q E C for two-finger actions, I for status, F for crate unlock, H for audio help, and J to jump from the plane.',
  'إضافة بوت': 'Add Bot',
  'اختر مستوى البوت': 'Choose Bot Level',
  'عادي': 'Normal',
  'صعب': 'Hard',
  'تمت إضافة بوت عادي.': 'Normal bot added.',
  'تمت إضافة بوت صعب.': 'Hard bot added.',
  'بدء مباراة حجر ورقة مقص': 'Start Rock Paper Scissors Match',
  'اختر عدد نقاط الفوز في المباراة:': 'Choose winning score for the match:',
  '1 نقطة (الموت المفاجئ)': '1 point (Sudden Death)',
  '3 نقاط': '3 points',
  '5 نقاط (الوضع التنافسي القياسي)': '5 points (Standard Competitive)',
  '10 نقاط (التحدي الماراثوني)': '10 points (Marathon Challenge)',
  'بدء المباراة': 'Start Match',
  'كيفية لعب حجر ورقة مقص': 'How to Play Rock Paper Scissors',
  '• مواجهة 1 ضد 1 حماسية وسريعة.\n• مدة كل دور 10 ثوانٍ فقط لاختيار حركتك.\n• الحجر يهزم المقص، والمقص يهزم الورقة، والورقة تهزم الحجر.\n• التعادل لا يمنح نقاطاً وتُعاد الجولة فوراً.\n• إذا لم تختر خلال 10 ثوانٍ، يختار الخادم لك حركة عشوائية تلقائياً.\n\nإيماءات الإصبعين للمكفوفين:\n• سحب بإصبعين لليمين: سماع النتيجة الحالية وهدف الفوز.\n• سحب بإصبعين لليسار: سماع حالة الجولة والوقت المتبقي.\n• سحب بإصبعين لأعلى: سماع تفاصيل الجولة السابقة ومن فاز بها.\n\nنظام المتفرجين:\n• الأعضاء الإضافيون يستمعون للأصوات والتعليقات والصدام مباشرة.': '• Exciting, fast-paced 1v1 match.\n• 10 seconds per turn to choose your move.\n• Rock beats Scissors, Scissors beats Paper, Paper beats Rock.\n• Draws award no points and replay the round immediately.\n• If you do not choose in 10s, the server picks randomly for you.\n\nTwo-Finger Gestures for the Blind:\n• Swipe 2 fingers right: Hear current score and target.\n• Swipe 2 fingers left: Hear round status and time remaining.\n• Swipe 2 fingers up: Hear previous round details and winner.\n\nSpectator Mode:\n• Additional members hear audio clash and commentary in real-time.',
  'حسناً، فهمت': 'Got it',
  'الوقت المتبقي:': 'Time remaining:',
  'النتيجة:': 'Score:',
  'النتيجة النهائية:': 'Final Score:',
  'تم إنهاء المباراة': 'Match ended',
  'وضع المتفرج: تستمع للمباراة مباشرة':
      'Spectator mode: Listening to live match',
  'تعذر تشغيل الرسالة الصوتية.': 'Unable to play voice message.',
  'يجب وجود لاعبين أو إضافة بوت أولاً لبدء اللعبة.':
      'Two players or a bot are required to start the game.',
  'في انتظار اللاعب الثاني أو إضافة بوت لبدء اللعبة.':
      'Waiting for the second player or add a bot to start the game.',
  'يرجى من اللاعب الذي لن يلعب تفعيل وضع المتفرج أو قيام المالك بتحويله حتى يتبقى لاعبان فقط لبدء اللعبة.': 'Please have players who will not play enable spectator mode or have the owner convert them so only two players remain to start the game.',
  'انتهت المباراة بالتعادل.': 'The match ended in a draw.',
  'انتهت المباراة بفوز {name}.': 'The match ended with a victory for {name}.',
  'أضف بوتاً ليصبح العدد أربعة فيلعب الجميع 2 ضد 2، أو حوّل لاعباً إلى متفرج لتبقى المباراة 1 ضد 1.': 'Add a bot to reach four players and play 2v2, or set a player as spectator to keep a 1v1 match.',
  'عدد اللاعبين الفعالين أكبر من أربعة: حوّل الزائد إلى متفرج قبل بدء المباراة.': 'There are more than four active players: set the extras to spectator before starting.',
  'اختر زميلك في الفريق': 'Choose your teammate',
  'اختر زميلك من اللاعبين الثلاثة الآخرين:':
      'Choose your teammate from the three other players:',
  'بوت': 'Bot',
  'تشكيل الفريق': 'Form team',
  'الجولة {round} — مبارزتك ضد {opponent}.':
      'Round {round} — your duel is against {opponent}.',
  'فريقك': 'Your team',
  'فريق': 'Team',
  'فريق الخصم': 'Opponent team',
  'انتهى وقتك، النقطة لخصمك.': 'Time is up, the point goes to your opponent.',
  'فزت بمبارزتك، نقطة لفريقك.': 'You won your duel, a point for your team.',
  'تعادل، لا نقاط.': 'Draw, no points.',
  'خسرت مبارزتك.': 'You lost your duel.',
  'تزامن!': 'Sync!',
  'سلسلة انتصارات!': 'Winning streak!',
  'فاز {team} بالمباراة. النتيجة {score}.':
      'Team {team} won the match. Score {score}.',
  'مبروك! فاز فريقك بالمباراة.': 'Congratulations! Your team won the match.',
  'انتهت المباراة بفوز الفريق المنافس.':
      'The match ended with the opposing team winning.',
  'أطول سلسلة': 'Longest streak',
  'مرات التزامن': 'syncs',
  'الجولة {round}: الفريقان يختاران. النتيجة {score}. (متبقي {seconds} ث)':
      'Round {round}: both teams choose. Score {score}. ({seconds}s left)',
  '• مواجهة 1 ضد 1 حماسية وسريعة.\n• مدة كل دور 10 ثوانٍ فقط لاختيار حركتك.\n• الحجر يهزم المقص، والمقص يهزم الورقة، والورقة تهزم الحجر.\n• التعادل لا يمنح نقاطاً وتُعاد الجولة فوراً.\n• إذا لم تختر خلال 10 ثوانٍ، يختار الخادم لك حركة عشوائية تلقائياً.\n\nإيماءات الإصبعين للمكفوفين:\n• سحب بإصبعين لليمين: سماع النتيجة الحالية وهدف الفوز.\n• سحب بإصبعين لليسار: سماع حالة الجولة والوقت المتبقي.\n• سحب بإصبعين لأعلى: سماع تفاصيل الجولة السابقة ومن فاز بها.\n\nنظام المتفرجين:\n• الأعضاء الإضافيون يستمعون للأصوات والتعليقات والصدام مباشرة.\n\nوضع الفرق 2 ضد 2:\n• يلعب أربعة مشاركين في فريقين، وفي كل جولة مبارزتان متوازيتان.\n• فوزك بمبارزتك يمنح نقطة لفريقك لا لنفسك، والتعادل لا يمنح شيئاً.\n• من انتهى وقته خسر مبارزته هو فقط، وزميله غير متأثر.\n• إذا وصل الفريقان إلى الهدف معاً تبدأ جولة ذهبية: أول فريق يحرز نقطة يفوز.\n• إذا اختار زميلاك الحركة نفسها يظهر إعلان «تزامن!».\n\nالحرب النفسية:\n• الغرفة الصوتية مفتوحة: تكتيكاتكم مسموعة للجميع — والكذب تكتيك مشروع حتى لحظة الكشف.': '• Exciting, fast-paced 1v1 match.\n• 10 seconds per turn to choose your move.\n• Rock beats Scissors, Scissors beats Paper, Paper beats Rock.\n• Draws award no points and replay the round immediately.\n• If you do not choose in 10s, the server picks randomly for you.\n\nTwo-Finger Gestures for the Blind:\n• Swipe 2 fingers right: Hear current score and target.\n• Swipe 2 fingers left: Hear round status and time remaining.\n• Swipe 2 fingers up: Hear previous round details and winner.\n\nSpectator Mode:\n• Additional members hear audio clash and commentary in real-time.\n\n2v2 Team Mode:\n• Four participants play in two teams, with two parallel duels each round.\n• Winning your duel gives a point to your team, not to you; a draw gives nothing.\n• If your time runs out you lose your duel only, and your teammate is unaffected.\n• If both teams reach the target together, a golden round starts: the first team to score wins.\n• If both teammates pick the same move, a "Sync!" announcement appears.\n\nPsychological Warfare:\n• The voice room is open: your tactics are heard by everyone — and lying is a legitimate tactic until the reveal.',
};

const englishLocalizationUpdates = {
  'غرفة الدردشة': 'Chat Room',
  'طاولة الدردشة': 'Chat Room',
  'كرة الهدف': 'Goalball',
  '99': '99',
  'حجر ورقة مقص': 'Rock Paper Scissors',
  'الدومينو': 'Dominoes',
  'الشطرنج': 'Chess',
  'لودو': 'Ludo',
  'تم إنشاء غرفة الدردشة.': 'Chat room created.',
  'تم إنشاء غرفة كرة الهدف.': 'Goalball room created.',
  'تم إنشاء غرفة 99.': '99 room created.',
  'تم إنشاء غرفة حجر ورقة مقص.': 'Rock Paper Scissors room created.',
  // قالب عام لأي لعبة مستوردة: اسم اللعبة يأتي من كتالوج الألعاب مترجَماً.
  'تم إنشاء غرفة {game}.': '{game} room created.',
  'إنشاء غرفة دردشة': 'Create chat room',
  'إنشاء غرفة كرة الهدف': 'Create goalball room',
  'متصل الآن': 'Online now',
  'غير متصل': 'Offline',
  'غير متاح حالياً': 'Away',
  'متصل في الرئيسية': 'Online in the lobby',
  'متصل في غرفة خاصة': 'Online in a private room',
  'متصل في غرفة عامة': 'Online in a public room',
  'متصل في {game}': 'Online in {game}',
  'متصل في كرة الهدف': 'Online in Goalball',
  'متصل في 99': 'Online in 99',
  'متصل في حجر ورقة مقص': 'Online in Rock Paper Scissors',
  'متصل في غرفة الدردشة': 'Online in Chat Room',
  '{name} متصل في غرفة خاصة': '{name} is online in a private room',
  '{name} متصل في {game}': '{name} is online in {game}',
  // الغرفة الخاصة تُذكر بنوعها وطريقة دخولها لا باسمها: الاسم لا يُرسل أصلاً.
  '{name} متصل في غرفة {game} خاصة بالاستئذان':
      '{name} is online in a private {game} room, by request to join',
  '{name} متصل في غرفة {game} خاصة بكلمة مرور':
      '{name} is online in a private {game} room, password protected',
  '{name} متصل في غرفة {game} خاصة':
      '{name} is online in a private {game} room',
  '{name} متصل في غرفة {game} عامة': '{name} is online in a public {game} room',
  '{name} متصل في كرة الهدف': '{name} is online in Goalball',
  '{name} متصل في 99': '{name} is online in 99',
  '{name} متصل في حجر ورقة مقص': '{name} is online in Rock Paper Scissors',
  '{name} متصل في غرفة عامة': '{name} is online in a public room',
  '{name} متصل في الرئيسية': '{name} is online in the lobby',
  'دعوة أصدقاء': 'Invite Friends',
  'اختر صديقاً لإرسال دعوة صالحة لمدة ثلاث دقائق.':
      'Choose a friend to send an invitation valid for three minutes.',
  'ستصل الدعوة إلى الرسائل وإشعار الهاتف إن كان مفعّلاً.': 'The invitation will be delivered via messages and push notification if enabled.',
  'لا يوجد أصدقاء لدعوتهم حالياً.': 'No friends available to invite right now.',
  'تعذر تحميل الأصدقاء المتصلين. حاول مرة أخرى.':
      'Unable to load online friends. Please try again.',
  'تمت دعوة {name} إلى الغرفة.': '{name} was invited to the room.',
  'اختر صديقاً متصلاً لإرسال دعوة صالحة لمدة ثلاث دقائق.':
      'Choose an online friend to send an invitation valid for three minutes.',
  'لا يمكن دعوة صديق غير متصل.': 'An offline friend cannot be invited.',
  'جعل الغرفة خاصة': 'Make room private',
  'جعل الغرفة عامة': 'Make room public',
  'تغيير موضوع الغرفة': 'Change room topic',
  'مغادرة الغرفة': 'Leave room',
  'من في الغرفة': 'Who is in the room',
  'كيفية اللعب': 'How to Play',
  'إضافة بوت': 'Add bot',
  'بدء اللعب': 'Start Game',
  'إيقاف اللعب مؤقتاً': 'Pause Game',
  'استئناف اللعب': 'Resume Game',
  'إجراءات الغرفة': 'Room actions',
};

// نصوص أُضيفت بعد تدقيق التغطية (انظر tool/missing_keys.json).
const englishCoverageFixes = {
  'جارٍ الانضمام إلى الغرفة... انتظر لحظة.': 'Joining the room... please wait.',
  'تعذر الانضمام إلى الغرفة. حاول مرة أخرى.':
      'Unable to join the room. Please try again.',
  'تم فتح الباب ودخول الغرفة.': 'The door was opened and you entered the room.',
  'جارٍ التحقق من بيانات الغرفة...': 'Checking room details...',
  'جارٍ التحقق…': 'Verifying...',
  '{name} متصل في الرئيسية وليس في غرفة حالياً.':
      '{name} is online on the home screen and not in a room right now.',
  '{status}. اضغط لفتح الملف الشخصي.': '{status}. Tap to open the profile.',
  '{status}. اضغط للتتبع، أو اضغط مطولاً لفتح الملف الشخصي.':
      '{status}. Tap to follow, or long press to open the profile.',
  'أدخل كلمة المرور': 'Enter the password',
  'أنت في وضع المتفرج.': 'You are in spectator mode.',
  'أُلغي تسجيل الدخول عبر Google.': 'Google sign-in was cancelled.',
  'إرسال التنبيه الآن': 'Send the notice now',
  'إرسال تنبيه الصيانة لجميع اللاعبين':
      'Send a maintenance notice to all players',
  'إرسال تنبيه الصيانة لجميع اللاعبين الآن (بدون إغلاق التطبيق)': 'Send the maintenance notice to all players now (without closing the app)',
  'إنشاء غرفة {name}': 'Create room {name}',
  'الغرفة مكتملة بالفعل.': 'The room is already full.',
  // ── رسائل أوامر الغرفة في جزيرة الظلام ──
  'تعذر الانضمام إلى المباراة؛ أعد المحاولة.':
      'Could not join the match. Please try again.',
  'انتهت المباراة.': 'The match has ended.',
  'لا يمكن إضافة بوت: العدد الأقصى للاعبين في هذه اللعبة وصل.':
      'Cannot add a bot: this game has reached its maximum number of players.',
  'لا يوجد بوت متاح بهذه اللغة وهذا المستوى. جرّب مستوى آخر.':
      'No bot is available for this language and level. Try another level.',
  'لا يمكن الاستبدال الآن؛ البديل يجب أن يكون متفرجاً متصلاً في الغرفة.': 'Cannot substitute right now; the replacement must be a connected spectator in the room.',
  // ── رسائل أوامر الغرفة في حجر ورقة مقص ──
  'وضع الفرق 2 ضد 2 يحتاج أربعة مشاركين.':
      'Team mode 2v2 needs four participants.',
  'تشكيل الفريق غير صالح؛ راجع اللاعبين والمتفرجين.':
      'Invalid team setup; review the players and spectators.',
  'انتهت المباراة بالفعل.': 'The match has already ended.',
  'لا يوجد بوت في الغرفة.': 'There is no bot in the room.',
  'فقط مالك الغرفة يمكنه طرد البوت.': 'Only the room owner can remove the bot.',
  'فقط مالك الغرفة يمكنه حظر البوت.': 'Only the room owner can block the bot.',
  'فقط مالك الغرفة يمكنه فك حظر البوت.':
      'Only the room owner can unblock the bot.',
  'فقط مالك الغرفة يمكنه استبدال لاعب.':
      'Only the room owner can substitute a player.',
  'اللاعب المراد استبداله ليس في المباراة.':
      'The player to be substituted is not in the match.',
  'اللاعب البديل مشارك بالفعل في المباراة.':
      'The substitute player is already in the match.',
  'اللعبة ليست نشطة حالياً.': 'The game is not active right now.',
  'الملف الشخصي لـ {name}': 'Profile of {name}',
  'المنافس': 'Opponent',
  'انتهى وقتك! لم تختر في الوقت المحدد، والنقطة ذهبت إلى المنافس.': 'Your time ran out! You did not choose in time, and the point went to your opponent.',
  'انتهى وقت المنافس! النقطة لك.':
      'Your opponent\'s time ran out! The point is yours.',
  'انتهت مهلة دق الباب (دقيقتان) دون رد من المالك.':
      'The knock timed out (two minutes) with no response from the owner.',
  'تأكيد تفعيل وضع الصيانة': 'Confirm enabling maintenance mode',
  'تحذير: تفعيل وضع الصيانة سيقوم فوراً بطرد جميع اللاعبين من التطبيق والغرف والمحادثات الصوتية ونقلهم لشاشة الصيانة، ولن يستطيع الدخول سوى المشرف. هل تريد الاستمرار؟': 'Warning: enabling maintenance mode will immediately remove all players from the app, the rooms and the voice chats, and move them to the maintenance screen. Only the administrator will be able to sign in. Do you want to continue?',
  'تعذر إرسال الرسالة. يرجى المحاولة لاحقاً.':
      'Could not send the message. Please try again later.',
  'تعذر إرسال طلب الصداقة. يرجى المحاولة لاحقاً.':
      'Could not send the friend request. Please try again later.',
  'تعذر بدء اللعبة، يرجى المحاولة مرة أخرى.':
      'Could not start the game. Please try again.',
  'تلميح: أرسل التنبيه لتحذير اللاعبين قبل تفعيل الصيانة بدقائق حتى ينهوا ألعابهم.': 'Tip: send the notice to warn players a few minutes before enabling maintenance so they can finish their games.',
  'تم إرسال تنبيه الصيانة لجميع اللاعبين بنجاح 📢':
      'The maintenance notice was sent to all players successfully 📢',
  'تم التحقق من بصمة جهاز المدير بنجاح. جاري الدخول لمركز الإدارة.':
      'Admin device fingerprint verified. Entering the admin centre.',
  'تم التحقق من حساب المشرف بنجاح. جاري الدخول لمركز الإدارة.':
      'Administrator account verified. Entering the admin centre.',
  'تم حظر البوت من هذه الغرفة.': 'The bot was blocked from this room.',
  'تم حظرك من الغرفة.': 'You were blocked from the room.',
  'تم حفظ الإعدادات وحذف تنبيه الصيانة بنجاح':
      'Settings saved and the maintenance notice deleted successfully',
  'تم طرد البوت من الغرفة.': 'The bot was removed from the room.',
  'تم طردك من الغرفة.': 'You were removed from the room.',
  'تم فك حظر البوت من هذه الغرفة.': 'The bot was unblocked from this room.',
  'تمت إضافة بوت إلى الغرفة.': 'A bot was added to the room.',
  'جارٍ تسجيل رسالة صوتية...': 'Recording a voice message…',
  'جارِ إرسال التنبيه...': 'Sending the notice…',
  'خرجت من الغرفة {room}.': 'You left the room {room}.',
  'لقد غادرت الغرفة.': 'You left the room.',
  'دخول المشرف إلى مركز الإدارة': 'Administrator sign-in to the admin centre',
  'دخول مركز الإدارة ببصمة الجهاز':
      'Enter admin centre with device fingerprint',
  'طلب الانضمام (الاستئذان)': 'Join request (ask to enter)',
  'طلبات الانضمام المعلقة ({count})': 'Pending join requests ({count})',
  'غرفة خاصة. تم دق الباب، يرجى انتظار المالك ريثما يفتح لك الباب.':
      'Private room. You knocked; please wait for the owner to let you in.',
  'فقط المالك يمكنه طرد البوت.': 'Only the owner can remove the bot.',
  'فقط مالك الغرفة يمكنه إضافة بوت.': 'Only the room owner can add a bot.',
  'وصلتك دعوة للانضمام إلى هذه الغرفة.':
      'You received an invitation to join this room.',
  'قبول الدعوة': 'Accept invitation',
  'رفض الدعوة': 'Decline invitation',
  'تم رفض دعوة الغرفة.': 'The room invitation was declined.',
  'خمس ثوانٍ لرمي الكرة.': 'Five seconds to throw the ball.',
  'عاد الاتصال بخادم اللعبة.': 'The connection to the game server is back.',
  'فشل الاتصال بخادم اللعبة. أعد المحاولة من إجراءات الغرفة.':
      'Connection to the game server failed. Try again from the room actions.',
  'النتيجة': 'Score',
  'إعادة الاتصال بخادم اللعبة': 'Reconnect to the game server',
  'جارٍ إعادة الاتصال بخادم اللعبة.': 'Reconnecting to the game server.',
  'نطق رسائل اللعب': 'Speak game messages',
  'اختياري ومُعطَّل افتراضياً. عند تفعيله ينطق الهاتف الرسائل الحرجة (فقد الاتصال، صد في اتجاه خاطئ، النتيجة) حتى مع إيقاف قارئ الشاشة. تنبيه: قد يعلو صوت النطق على مؤثرات اتجاه الكرة أثناء اللعب.': 'Optional and off by default. When enabled, the phone speaks critical messages (connection loss, a block in the wrong direction, the score) even with the screen reader turned off. Note: the speech may overpower the ball direction sounds during play.',
  'تم تفعيل نطق رسائل اللعب.': 'Game message speech was enabled.',
  'تم إيقاف نطق رسائل اللعب.': 'Game message speech was turned off.',
  'تعذر تنفيذ الطلب على الخادم. أعد المحاولة بعد لحظات.':
      'The server could not complete the request. Try again in a moment.',
  'فقط مالك الغرفة يمكنه بدء المباراة.':
      'Only the room owner can start the match.',
  'مسح': 'Clear',
  'نعم، طرد الجميع وتفعيل الصيانة':
      'Yes, remove everyone and enable maintenance',
  'هذا البوت محظور من الغرفة.': 'This bot is blocked from the room.',
  'هذا الجهاز غير مصرح له بالدخول إلى مركز الإدارة.':
      'This device is not authorised to access the admin centre.',
  'هذا الحساب غير مصرح له بالدخول إلى مركز الإدارة.':
      'This account is not authorised to access the admin centre.',
  'هل تريد إرسال هذا التنبيه الآن لجميع المستخدمين (إشعار خارجي بالهاتف، وتنبيه فوري داخل التطبيق، ورسالة في الغرف) دون تفعيل وضع الصيانة؟\n\nنص التنبيه:\n"{message}"': 'Send this notice now to all users (a phone push notification, an in-app alert, and a message in the rooms) without enabling maintenance mode?\n\nNotice text:\n"{message}"',
  'يرجى كتابة رسالة الصيانة أولاً لإرسالها للاعبين.':
      'Please write the maintenance message before sending it to players.',
  '• مواجهة 1 ضد 1 حماسية وسريعة.\\n': '• A fast, exciting 1-on-1 showdown.\\n',
  'الهدف: {target}': 'Target: {target}',
  'يرمي الآن': 'Throwing',
  'يدافع': 'Defending',
  'الجولة {round}': 'Round {round}',
  'آخر ورقة: {card}': 'Last card: {card}',
  'مباشر': 'Live',
  'بالاستئذان': 'Knock',
  'قيد اللعب': 'In play',
  'قيد الانتظار': 'Waiting',
  'عامة': 'Public',
  'خاصة بكلمة مرور': 'Password protected',
  'خاصة بالاستئذان': 'Knock to enter',
  'غرفة {room} {privacy} {state}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Room {room} {privacy} {state}. Member count: {count}. Long press to view room members.',
  'غرفة كرة الهدف {room} {privacy} {state}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Goalball room {room} {privacy} {state}. Member count: {count}. Long press to view room members.',
  'غرفة 99 {room} {privacy} {state}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': '99 room {room} {privacy} {state}. Member count: {count}. Long press to view room members.',
  'غرفة {game} {room} {privacy} {state}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': '{game} room {room} {privacy} {state}. Member count: {count}. Long press to view room members.',
  'غرفة {room} {privacy} {state}. الموضوع: {topic}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Room {room} {privacy} {state}. Topic: {topic}. Member count: {count}. Long press to view room members.',
  'أعضاء غرفة {room}، العدد: {count}.': 'Members of {room}, count: {count}.',
  'لا يوجد أعضاء في هذه الغرفة حالياً.':
      'There are currently no members in this room.',
  'جارٍ تحميل أعضاء الغرفة...': 'Loading room members…',
  'عرض أعضاء الغرفة': 'View room members',
  '{name}، {role}': '{name}, {role}',
  'المالك': 'Owner',
  'مضيف': 'Host',
  'مستمع': 'Listener',
  // معاينة الرسائل الخاصة: سطران مع جهة كل رسالة.
  'منك: {message}': 'You: {message}',
  'من {name}: {message}': 'From {name}: {message}',
  '{name}: {count} رسالة غير مقروءة. {first} {second}':
      '{name}: {count} unread messages. {first} {second}',
};

// الطرد لفقد الاتصال (90 ثانية بلا نبضة): السبب جزء من الخبر لا الاختفاء وحده.
// «غادر فلان الغرفة» كذب — هو لم يغادر، بل فُقد اتصاله، والفرق جوهري لمن ينتظره.
const englishConnectionLossRemoval = {
  'تم طرد {name} من الغرفة بسبب فقدان الاتصال.':
      '{name} was removed from the room because their connection was lost.',
  'تم طردك من الغرفة بسبب فقدان الاتصال.':
      'You were removed from the room because your connection was lost.',
  'تم طرد {name} من الغرفة بسبب فقدان الاتصال، وانتقلت ملكية الغرفة إلى {successor}.': '{name} was removed from the room because their connection was lost, and room ownership passed to {successor}.',
  'تم طردك من الغرفة بسبب فقدان الاتصال، وانتقلت ملكية الغرفة إليك.': 'You were removed from the room because your connection was lost, and room ownership passed to you.',
};

// نافذة انتظار دقّ الباب: الانتظار ثلاث نهايات — يُفتح الباب، أو يُرفض الطلب،
// أو تمضي دقيقتان. ولكل نهاية نصّها، لأن «انتهى الانتظار» وحدها لا تخبر
// اللاعب بشيء يستطيع أن يبنيه عليه.
const englishKnockWait = {
  'انتظار فتح الباب': 'Waiting for the door to open',
  'يرجى البقاء في هذه النافذة ريثما يفتح لك الباب.\n'
          'تغلق النافذة تلقائياً عند فتح الباب أو رفض الطلب أو انتهاء دقيقتين.':
      'Please stay in this window until the door is opened for you.\n'
      'It closes automatically when the door opens, the request is declined, or two minutes pass.',
  'يرجى البقاء في هذه النافذة ريثما يفتح لك الباب. يمكنك الإلغاء في أي وقت.': 'Please stay in this window until the door is opened for you. You can cancel at any time.',
  'بانتظار رد {name}…': 'Waiting for {name} to respond…',
  'تم فتح الباب. دخلت الغرفة.': 'The door is open. You have entered the room.',
  'رفض مالك الغرفة طلب الدخول.': 'The room owner declined your entry request.',
  'انتهت مدة الانتظار دون رد من المالك.':
      'The waiting time ended with no response from the owner.',
  'أُلغيت متابعة انتظار فتح الباب.': 'Stopped waiting for the door to open.',
  'يرجى تحقيق شروط الإبلاغ: رسائل من الطرفين.':
      'Please meet the reporting requirements: messages from both parties.',
  'يرجى استكمال الحقول المطلوبة.': 'Please complete the required fields.',
  'العنوان يجب أن يكون بين 10 و30 حرفاً.':
      'The title must be between 10 and 30 characters.',
  'الوصف يجب أن يكون بين 50 و300 حرفاً.':
      'The description must be between 50 and 300 characters.',
  'إبلاغ': 'Report',
  'بين 10 و30 حرفاً.': 'Between 10 and 30 characters.',
  'بين 50 و300 حرفاً.': 'Between 50 and 300 characters.',
  'تقديم بلاغ': 'Submit report',
  'جارٍ إرسال الإبلاغ...': 'Sending report...',
  'عنوان البلاغ': 'Report title',
  'وصف البلاغ': 'Report description',
};

// جزيرة الظلام: المرحلة الأولى (الإنزال الجوي) ونصوص رموز أخطائها.
//
// **ولماذا مجموعة واحدة للاثنين؟** لأن كليهما يُنتج نصّاً يُسمعه اللاعب في
// اللوحة نفسها، ولأن كلّاً منهما كان ينقص: التعليمات كانت تحمل «١٠ ثوانٍ»
// مكتوبةً بينما المدة يملكها الخادم، وخمسة عشر رمز خطأ كانت تنهار إلى «تعذر
// تنفيذ العملية».
const englishDarkIsland = {
  'لقد وصلت إلى الجزيرة، يرجى النزول من الطائرة خلال {seconds} ثوانٍ': 'You have reached the island. Please jump from the plane within {seconds} seconds.',
  'متبقٍ {seconds} ثانية للنزول من الطائرة':
      '{seconds} seconds left to jump from the plane.',
  'اضغط مرتين للنزول من الطائرة الآن': 'Double tap to jump from the plane now',
  'سبق أن نزلت من الطائرة؛ انتظر بقية الهاربين':
      'You have already jumped from the plane; wait for the other runners.',
  'انتهت مهلة النزول من الطائرة': 'The time to jump from the plane has ended',
  'بطاقة غير معروفة': 'Unknown card',
  'حركة غير صالحة': 'Invalid move',
  'مسافة الحركة غير صالحة': 'Invalid movement distance',
  'هذا الفعل غير متاح لك الآن': 'This action is not available to you now',
  'تم تجاهل الطلب المكرر': 'The repeated request was ignored',
  'المواجهة محجوزة لهارب آخر': 'The encounter is reserved by another runner',
  'شروط حجز المواجهة غير مكتملة': 'The encounter requirements are not met',
  'لا يمكن حجز المواجهة الآن': 'The encounter cannot be reserved now',
  'الحارسة غير متاحة الآن': 'The guardian is not available now',
  'لا يوجد هدف للهجوم': 'There is no attack target',
  'رسالة غير صالحة من التطبيق': 'Invalid message from the app',
  'رسالة غير معروفة من التطبيق': 'Unknown message from the app',
  'تعذر تنفيذ الطلب بسبب خطأ داخلي؛ أعد المحاولة': 'The request could not be completed due to an internal error; please try again',
  'المشكلة لا يمكن إكمال الطلب لحدوث خطأ داخلي حاول مرة أخرى': 'The request could not be completed due to an internal error; please try again',
  // **رفض الهجوم: أربعة أسباب، أربع جمل (ع١٧).** الخادم يرفض الهجوم بأربعة
  // رموز مختلفة، وقد كانت اللوحة تجمعها في جملة واحدة («تمت إعادة بطاقة
  // الهجوم...»)، فيقرأ اللاعب العربي جملةً واحدة لأربع حالات متباينة. والرموز
  // الأربعة تصل الآن إلى أربع جمل تفصح عن السبب والعلاج معاً، ولا تُترجَم هنا
  // فقط بل تُنشَر في `english` أيضاً لأن اللوحة تبحث في المعجم الموحّد.
  'الحارسة في منطقة أخرى — انتقل إلى منطقتها أولًا ثم اهجم': 'The Guardian is in another region — move to her region first, then attack',
  'التفت نحوها — تحرّك خطوة في اتجاهها ثم اهجم':
      'Turn toward her — take one step in her direction, then attack',
  'الحارسة بعيدة عنك — اقترب حتى عشرة أمتار ثم اهجم': 'The Guardian is far from you — close in to within ten meters, then attack',
  'انتظر ثانيتين ثم اهجم مجددًا': 'Wait two seconds, then attack again',
  // **ومهلة الهجوم تُنطق بزمنها المتبقي لا برقم ثابت.** «انتظر ثانيتين» وهو بعد
  // لم يمضِ عليه شيء، أو وقد مضى ثانية كاملة — فرق يقرّر هل يسحب الآن أو ينتظر.
  // والرقم يأتي من الخادم (`retryAfterMs`)، فصيغُ الثواني ثلاث: ثانية · ثانيتان ·
  // أكثر. والرابعة «اهجم الآن» تقال حين يبلغ العدّاد صفرًا.
  'انتظر ثانية ثم اهجم': 'Wait one second, then attack',
  'اهجم الآن': 'Attack now',
  'انتظر {seconds} ثوانٍ ثم اهجم': 'Wait {seconds} seconds, then attack',
  // **والاشتباك يُقال بمعلوماته كاملة (ع١٨).** الجملة القديمة كانت تعلن تعطّل
  // الدفاع وحده، فلا يعرف اللاعب أن الحركة تعطّلت أيضاً، ولا ما الفعل الوحيد
  // الذي ما زال يعمل. والجملة الجديدة تقول الثلاثة: القيد، والإيقاع، والمخرج.
  'اشتباك! لا تستطيع الحركة. ضربة كل ثانيتين — اسحب للأسفل للهجوم': 'Engagement! You cannot move. One strike every two seconds — swipe down to attack',
  'وضع التخفي': 'Invisible mode',
  'تظهر للجميع كأنك غير متصل، وتتجول في الغرف بصمت.':
      'You appear offline to everyone and can roam rooms silently.',
  'إمكانية الوصول': 'Accessibility',
  'نطق أحداث اللعبة': 'Speak game events',
  'سيتم نطق الإشعارات المهمة. هذا الخيار مفيد للمكفوفين وضعاف البصر (مثل إعلان بدء اللعبة، أو انتهاء الجولة) من دون النظر للشاشة. ملاحظة: لن تعمل في حال كان هاتفك في وضع الصامت.': 'Important notifications will be spoken. This option is useful for the blind and visually impaired (such as game start announcements or round ends) without looking at the screen. Note: it will not work if your phone is in silent mode.',
  'تم تشغيل نطق أحداث اللعبة.': 'Game events speech enabled.',
  'تم إيقاف نطق أحداث اللعبة.': 'Game events speech disabled.',
  'نطق اسم المتحدث عند تبديل المايك': 'Speak speaker name when toggling mic',
  'سيتم نطق اسم اللاعب. هذا الخيار مفيد في حال كنت لا تنظر إلى الشاشة لمعرفة من بدأ يتحدث ومن أنهى حديثه. لو قمت أنت بالضغط فلن يتم النطق لأنك من قام بالعملية وليس غيرك.': 'The player\'s name will be spoken. This option is useful if you are not looking at the screen to know who started and finished speaking. If you press it yourself, it will not be spoken because you performed the action.',
  'تم تشغيل نطق أسماء المتحدثين.': 'Speaker names speech enabled.',
  'تم إيقاف نطق أسماء المتحدثين.': 'Speaker names speech disabled.',
  'المواجهة': 'Duel',
  'تعادل': 'Draw',
  'تم الاختيار': 'Choice made',
  'خسارة': 'Loss',
  'ضربات': 'Strikes',
  'فوز!': 'Win!',
  'يفكّر...': 'Thinking...',
  // كتلة مفاتيح كرة الهدف/الإعدادات نُقلت إلى `strings/goalball_start_settings.dart`
  // (٢٠٢٦-٠٩-٢٦): كانت هنا في خريطة تُبثّ **متأخّرة**، فتفوز على الخريطة المالكة
  // وتختطف قيمتها — ووقع ذلك فعلًا مع `'اختر زميلك في الفريق'`.
  'تحدي اللغات وقواعدها': 'Language & Grammar Challenge',
  '{count} جولات': '{count} rounds',
  '{sec} ثانية': '{sec} seconds',
  'اختر عدد الجولات': 'Choose number of rounds',
  'اختر لغة التحدي': 'Choose challenge language',
  'اختر مجال الأسئلة': 'Choose questions category',
  'اختر مهلة السؤال': 'Choose question timer',
  'اللعبة جارية بالفعل.': 'The game is already running.',
  'اللغة المختارة حالياً: {lang}': 'Currently selected language: {lang}',
  'بدء المباراة متاح لمالك الغرفة فقط.':
      'Starting the match is available only to the room owner.',
  'تحتاج اللعبة إلى لاعبين اثنين على الأقل لبدء المباراة.':
      'The game requires at least two players to start.',
  'تحدي اللغات': 'Languages Challenge',
  'تحدي اللغات ({lang})': 'Languages Challenge ({lang})',
  'تعذر تنفيذ الإجراء: {msg}': 'Could not perform action: {msg}',
  'تم اختياره': 'Selected',
  'تم الوصول للحد الأقصى للاعبين (4 لاعبين).':
      'Maximum number of players reached (4 players).',
  'جاري تجهيز السؤال الأول...': 'Preparing the first question...',
  'عدد الجولات ونقاط البقاء': 'Number of rounds and survival points',
  'مجال الأسئلة': 'Questions category',
  'مهلة السؤال': 'Question time limit',
  'اختيار البوت': 'Choose bot',
  'منح صلاحية إدارة المباريات': 'Grant match management permission',
  'سحب صلاحية إدارة المباريات': 'Revoke match management permission',
  'مدير المباريات': 'Match Manager',
  'تم منح صلاحية إدارة المباريات لـ {name}':
      'Match management permission granted to {name}',
  'تم سحب صلاحية إدارة المباريات من {name}':
      'Match management permission revoked from {name}',
  'تم منح {name} صلاحية إدارة المباريات.':
      '{name} has been granted match management permission.',
  'تم منحك صلاحية إدارة المباريات.':
      'You have been granted match management permission.',
  'تم سحب صلاحية إدارة المباريات من {name}.':
      'Match management permission has been revoked from {name}.',
  'تم سحب صلاحية إدارة المباريات منك.':
      'Match management permission has been revoked from you.',
  'بدء اللعبة متاح لمالك الغرفة أو مدير المباريات فقط.':
      'Starting the game is only available to the room owner or match manager.',
  'بدء المباراة ({lang})': 'Start match ({lang})',
  'تم اختيار: {lang}': 'Selected: {lang}',
  'الإنجليزية': 'English',
  'الفرنسية': 'French',
  'الإسبانية': 'Spanish',
  // ── ترجمات كانت ناقصة (تظهر بالعربية للغات الأجنبية) ──
  'تعذر إرسال الرسالة، قد تكون الكتابة مقيدة في هذه الغرفة.':
      'Could not send the message. Writing may be restricted in this room.',
  'تعذر إرسال الرسالة. تحقق من الاتصال ثم حاول مرة أخرى.':
      'Could not send the message. Check your connection and try again.',
  'تم حذف التذكرة، لكن تعذر حذف {count} مقطع دليل صوتي من الخادم. أبلغ الإدارة.': 'The ticket was deleted, but {count} voice evidence clip(s) could not be deleted from the server. Please contact administration.',
  'لا يمكنك حظر حسابك.': 'You cannot block your own account.',
  'لا يمكن حظر حساب مشرف. أزل صفة الإدارة عنه أولاً إن لزم.': 'An admin account cannot be blocked. Remove their admin role first if needed.',
  'أحدث {count} مستخدم (القائمة مقتطعة)':
      'Latest {count} users (list truncated)',
  'دليل صوتي ({count})': 'Voice evidence ({count})',
  'حذف التذكرة نهائياً؟': 'Permanently delete the ticket?',
  'ستُحذف التذكرة من قاعدة البيانات. لا يمكن التراجع.':
      'The ticket will be deleted from the database. This cannot be undone.',
  'ستُحذف التذكرة ومقاطع دليلها الصوتي ({count}) من الخادم. لا يمكن التراجع.': 'The ticket and its {count} voice evidence clip(s) will be deleted from the server. This cannot be undone.',
  'نعم، احذف': 'Yes, delete',
  'تم حذف التذكرة ودليلها.': 'The ticket and its evidence were deleted.',
  'تم حذف التذكرة، لكن تعذر حذف {count} مقطع دليل من الخادم. أعد المحاولة أو أبلغ المطوّر.': 'The ticket was deleted, but {count} evidence clip(s) could not be deleted from the server. Try again or contact the developer.',
  'تعذر حذف التذكرة': 'Could not delete the ticket',
  'حذف التذكرة ودليلها': 'Delete ticket and evidence',
  'انتهت جلستك. سجّل الدخول ثم حاول مرة أخرى.':
      'Your session has expired. Please sign in and try again.',
  'تعذر تنفيذ أمر البوت الآن. أعد المحاولة بعد لحظة.':
      'Could not execute the bot command now. Please try again in a moment.',
  'إعدادات مشاركة صوت الهاتف': 'Phone audio sharing settings',
  'عدد الجولات {rounds}، أطول سلسلة صدّات {streak}.':
      'Rounds: {rounds}, longest block streak: {streak}.',
  'أول من يصل إلى {n} أهداف': 'First to reach {n} goals',
  'سقف الأهداف': 'Goal limit',
  'بين {min} و{max} حرفاً.': 'Between {min} and {max} characters.',
  'العنوان يجب أن يكون بين {min} و{max} حرفاً.':
      'The title must be between {min} and {max} characters.',
  'الوصف يجب أن يكون بين {min} و{max} حرفاً.':
      'The description must be between {min} and {max} characters.',
  'مسح البحث': 'Clear search',
  'الغرفة ممتلئة (الحد الأقصى 10 أعضاء).':
      'The room is full (maximum 10 members).',
  'محاولات كثيرة جداً. يرجى الانتظار قليلاً ثم المحاولة مرة أخرى.':
      'Too many attempts. Please wait a moment and try again.',
  'كلمة المرور غير صحيحة.': 'Incorrect password.',
  'يلزم تأكيد هويتك من جديد قبل إتمام هذا الإجراء.':
      'Please verify your identity again before completing this action.',
  'انتهت صلاحية طلب الاستئذان.': 'The join request has expired.',
  'الشروط': 'Terms',
  'تعذر فتح الشروط. حاول مرة أخرى.': 'Unable to open the terms. Please try again.',
  'تعذر إرسال الدعوة بسبب رفض الصلاحية أو اختلاف وقت الجهاز.':
      'Could not send the invitation due to denied permission or device clock difference.',
  'تعذر إرسال الدعوة. حاول مرة أخرى.':
      'Could not send the invitation. Please try again.',
  'قام مالك الغرفة بمنعك من الكتابة في الدردشة.':
      'The room owner blocked you from writing in the chat.',
  'سمح مالك الغرفة لك بالكتابة في الدردشة.':
      'The room owner allowed you to write in the chat.',
  'تأهلت إلى المرحلة الخامسة النهائية!':
      'You qualified for the final fifth phase!',
  'تأهل {player} إلى المرحلة الخامسة النهائية':
      '{player} qualified for the final fifth phase',
  'تحرّر حجز المواجهة': 'The encounter claim has been released',
  'الهجوم متاح الآن': 'Attack is now available',
  'الهدف بعيد عنك — اقترب حتى عشرة أمتار ثم اهجم':
      'The target is too far away — move within 10 meters, then attack',
  'التفت نحو الهدف — تحرّك خطوة في اتجاهه ثم اهجم':
      'Turn toward the target — move one step toward them, then attack',
  'حجز المواجهة': 'Claim encounter',
  'علم النفس والعلوم السلوكية': 'Psychology & Behavioral Science',
  'لا يمكنك فتح الميكروفون لوحدك في الغرفة.':
      'You cannot open your microphone while alone in the room.',
  'أصبحت وحدك في الغرفة، تم إيقاف القناة الصوتية.':
      'You are alone in the room; the voice channel has been turned off.',
  'اختر قسم علم النفس السلوكي': 'Choose Psychology Section',
  'الذكاء الاصطناعي والحاسوب': 'Artificial Intelligence & Computing',
  'شامل — كل أقسام علم النفس': 'All Sections — Complete Psychology',
  'علم النفس السلوكي': 'Behavioral Psychology',
  'الشخصية والفروق الفردية': 'Personality & Individual Differences',
  'العادات وتغيير السلوك': 'Habits & Behavior Change',
  'التأثير والإقناع': 'Influence & Persuasion',
  'علم النفس المظلم والتلاعب': 'Dark Psychology & Manipulation',
  'التحيزات المعرفية واتخاذ القرار': 'Cognitive Biases & Decision-Making',
  'المشاعر والدافعية': 'Emotions & Motivation',
  'علم النفس الاجتماعي': 'Social Psychology',
  'اللاعب المختار غير صالح لهذه العملية.':
      'The selected player is not eligible for this action.',
  'هذا التأثير ما يزال نشطاً الآن.':
      'This effect is still active right now.',
  'الحد الأقصى للاعبين في جزيرة الظلام 4 لاعبين. حوّل لاعبين إضافيين إلى متفرجين أو اطرد بوتاً أولاً.':
      'Dark Island allows up to 4 active players. Move extra players to spectator mode or kick a bot first.',
  'جارٍ إرسال أمر بدء المباراة.': 'Sending the match start request.',
  'لا يمكن تغيير وضع المتفرج أثناء المباراة الجارية.':
      'Cannot change spectator mode while a match is running.',
  'انتظر ثانيتين ثم اهجم': 'Wait two seconds, then attack',
  'عكس الاتجاه': 'Turn around',
  'تواجه الأمام الآن': 'You are now facing forward',
  'تواجه الخلف الآن': 'You are now facing backward',
  'انتهى الاشتباك': 'The engagement has ended',
  'بدأ الاشتباك مع {runner}، اسحب للأسفل للهجوم':
      'Engagement started with {runner}, swipe down to attack',
  'اشتبك الحارس مع {runner}!': 'The Guardian has engaged {runner}!',
  'الهارب {runner} تلقّى الضربة {strike}': 'Runner {runner} took strike {strike}',
  'أنقذت {runner} ونقلته إلى المنطقة الآمنة':
      'You rescued {runner} and moved them to the safe zone',
  'تم إنقاذ الهارب {runner} إلى المنطقة الآمنة':
      'Runner {runner} was rescued to the safe zone',
  'اختفى {player} لمدة دقيقة': '{player} activated invisibility for 1 minute',
  'فعّل {player} زيادة السرعة لمدة دقيقتين':
      '{player} activated speed boost for 2 minutes',
  'اكتمل الحد الأقصى للاعبين في هذه المباراة':
      'The maximum number of players for this match has been reached',
  'لا يوجد بوت متاح للاستبدال الآن':
      'No eligible bot is available for replacement right now',
  'لا يمكن تنفيذ الاستبدال لهذا اللاعب الآن':
      'This player is not eligible for replacement right now',
  'المباراة قيد التشغيل بالفعل': 'The match is already in progress',
  'لا يمكن إضافة بوت أثناء المباراة الجارية':
      'Cannot add a bot while the match is in progress',
  'لا يمكن إزالة بوت أثناء المباراة الجارية':
      'Cannot remove a bot while the match is in progress',
  'لم يتم العثور على البوت المطلوب': 'The requested bot was not found',
  'هذا البوت غير محظور في هذه الغرفة': 'This bot is not banned in this room',
  'الغرفة ممتلئة ولا يمكن إضافة المزيد':
      'The room is full and cannot accept more members',
  'تعذر الانضمام إلى المباراة ببيانات غير صالحة':
      'Could not join the match with invalid data',
  'هذا التأثير مفعل لديك بالفعل': 'This effect is already active for you',
  'يجب الانضمام إلى الغرفة أولاً': 'You must join the room first',
  'رسالة غير صالحة من الخادم': 'Invalid message received from server',
  'اضغط مرتين لإلغاء فتح الصندوق':
      'Double-tap to cancel unlocking the supply crate',
  'الأمام': 'Forward',
  'الخلف': 'Backward',
  'الموقع: المنطقة {region}، {distance} متر، الاتجاه: {direction}':
      'Location: {region} region, {distance} m, facing: {direction}',
  'تهدئة الهجوم: {seconds} ثانية': 'Attack cooldown: {seconds}s',
  'أنت الهارب الوحيد في هذه المرحلة':
      'You are the only runner in this phase',
  'لا يوجد تأثير مفعّل حالياً': 'No active effect right now',
  'فك قفل صندوق الإمداد': 'Unlock supply crate',
  'تأثير السرعة مفعّل': 'Speed effect is active',
  'تأثير الاختفاء مفعّل': 'Invisibility effect is active',
  'سطح اللعب الكامل بالإيماءات': 'Full-gesture play surface',
  'اسحب بإصبع للعب، وبإصبعين للاستعلام وعكس الاتجاه، وانقر مرتين أو اضغط مطولاً للتنفيذ.':
      'Swipe one finger to play, two fingers for queries and turning, or double-tap and long-press to act.',
  'اضغط مطولاً لفتح صندوق الإمداد': 'Long-press to open the supply crate',
  'جارٍ فك القفل... {percent}%': 'Unlocking... {percent}%',
  'إصبع واحد: الحركة والبطاقات والوضع':
      '1 finger: Move, cards, and toggle mode',
  'إصبعان: رادار · رفاق · عكس اتجاه · حجز/تأثير':
      '2 fingers: Radar · Allies · Turn · Encounter/Effect',
  'نقر مرتين: قراءة الحالة · ضغط مطول: فتح الإمداد':
      'Double-tap: Read status · Long-press: Open crate',
  'اسحب للأسفل أو انقر مرتين للنزول من الطائرة':
      'Swipe down or double-tap to jump from the plane',
  'اشتباك! لا تستطيع الحركة. هجمتك المضادة تردّ الحارس 5 أمتار — اسحب للأسفل للهجوم':
      'Engaged! You cannot move. Your counterattack pushes the guardian back 5 meters — swipe down to attack',
  'أمسكت بـ {runner} في الاشتباك! اسحب للأسفل للهجوم':
      'You locked {runner} in engagement! Swipe down to attack',
  'نجحت الهجمة المضادة! اندفع الحارس 5 أمتار للخلف وانفك الاشتباك':
      'Counterattack landed! The guardian was knocked back 5 meters and the engagement broke',
  'أصابك الهارب! تراجعت 5 أمتار للخلف وانفك الاشتباك':
      'The runner hit you! You were pushed back 5 meters and the engagement ended',
  'فكّ {runner} الاشتباك بهجمة مضادة!':
      '{runner} broke free with a counterattack!',
  'دليل الإيماءات السريع': 'Quick gesture guide',
  'إصبع واحد: أعلى وأسفل ويسار حسب الوضع، ويمين لتبديل الدفاع والهجوم. إصبعان: أعلى للرادار، أسفل للرفاق أو التأثير، يسار لعكس الاتجاه، يمين لحجز المواجهة أو وقت التأثير. نقر مرتين لقراءة الحالة، وضغط مطول لفتح صندوق الإمداد عند الاقتراب.':
      'One finger: up, down, and left act by mode, right switches defence and attack. Two fingers: up for radar, down for allies or effect timer, left turns in place, right claims the encounter or checks active effect time. Double-tap reads live status, and long-press opens a nearby supply crate.',
  'نقر مرتين: قراءة الحالة · ضغط مطول: الإمداد أو الدليل':
      'Double-tap: Read status · Long-press: Crate or Guide',
  'كرة الهدف لعبة رياضية صوتية سريعة، تُلعب 1 ضد 1 أو 2 ضد 2 (ويمكن اللعب ضد بوت). الهدف هو تسجيل عدد الأهداف المطلوب قبل الخصم أو تحقيق أعلى نتيجة في نمط الأهداف الحرة عبر رمي الكرة في اتجاه يعجز المدافع عن صده بالصوت.':
      'Goalball is a fast audio sports duel played 1v1 or 2v2 (or solo vs a bot). Score the target number of goals before your opponent, or finish ahead on the clock in Free Goals mode, by throwing past the defender\'s audio block.',
  'قبل البدء والأدوار والفرق': 'Before starting, roles, and teams',
  'يبدأ المالك المباراة في الفردي عند وجود لاعبين نشطين فقط (أو لاعب وبوت عادي أو صعب)، وفي وضع الفرق 2 ضد 2 عند وجود أربعة لاعبين نشطين مع اختيار الزميل. كل عضو زائد يفعّل وضع المتفرج أو يحوّله المالك دون التأثير في الدردشة الصوتية، كما يستطيع المالك استبدال لاعب منقطع بمتفرج مؤهل.':
      'The owner starts 1v1 with exactly two active players (or one player plus a Normal or Hard bot), or 2v2 team mode with four active players after picking a teammate. Extra members enable spectator mode without affecting voice chat, and the owner can replace a disconnected player with an eligible spectator.',
  'أنماط المباراة واللعب في نفس الجهة': 'Match modes and same-side play',
  'يمكن للمالك اختيار سقف أهداف (3 أو 5 أو 7 أو 10 أهداف) أو نمط الأهداف الحرة المؤقت من 1 إلى 30 دقيقة. في النمط القياسي يلعب الطرف الأول من اليسار والطرف الثاني من اليمين، أما عند تفعيل «اللعب في نفس الجهة» (اليمنى أو اليسرى) فيتشارك الطرفان نفس جهة التحضير ويرميان كرة الوسط نحو الاتجاه المعاكس لها.':
      'Choose a goal cap (3, 5, 7, or 10 goals) or timed Free Goals (1 to 30 minutes). In standard mode, Side 1 plays from the left and Side 2 from the right; with Same-Side mode enabled (Right or Left), both sides share that prepare side and throw center toward the opposite side.',
  'التحضير والرمي والدفاع ومهلة اللعب': 'Preparing, throwing, blocking, and shot clock',
  'التحضير إلزامي قبل كل رمية ولا تُقبل الرمية بدونه. بعد إطلاق الكرة إلى الأعلى أو الأسفل أو الوسط، يسمع المدافع اتجاه الكرة صوتياً ويجب أن يسحب للصدّ نحو الاتجاه المطابق خلال نافذة الدفاع الأخيرة. لدى حامل الكرة مهلة 22 ثانية للرمي مع تحذير مسموع قبل نهايتها بـ 5 ثوانٍ، وإن انتهت تُرمى الكرة تلقائياً.':
      'Preparation before every throw is mandatory and throws without preparing are ignored. After throwing Up, Down, or Center, the defender hears the ball\'s direction cue and must swipe in the matching block direction during the final defense window. The ball holder has 22 seconds to throw with a spoken/audible warning 5 seconds before an automatic throw.',
  'الصوت والنطق وفقد الاتصال والنهاية': 'Audio, speech alerts, disconnects, and ending',
  'اللعبة مصممة بالصوتيات المجسمة أولاً دون كلام مزدحم أثناء الرالي؛ ومن أراد نطق التنبيهات الحرجة (الصد الخاطئ، تحذير 5 ثوانٍ، النتيجة، وفقد الاتصال) يفعّله من إعدادات التطبيق. عند انقطاع حامل الكرة تُحفظ الكرة باسمه 45 ثانية قبل الرمي التلقائي، ويمكن للجميع قراءة النتيجة أو الإيقاف المؤقت من إجراءات الغرفة. تنتهي المباراة عند بلوغ سقف الأهداف أو انتهاء الوقت في الأهداف الحرة مع إعلان الفوز والخسارة.':
      'Goalball is stereo-first without voice chatter during rallies; optional critical voice alerts (wrong block, 5-second warning, score, and disconnect) can be toggled in App Settings. If the ball holder disconnects, the ball stays held for 45 seconds before auto-throw; anyone can check the score or pause from Room Actions. The match ends upon reaching the goal target or when Free Goals time expires.',
  'الاختصارات والإيماءات': 'Shortcuts and gestures',
  'لأسرع استجابة لحظية، أوقف TalkBack أو VoiceOver قبل بدء اللعب لأن اللعبة تعتمد على سحبات إصبع واحد المباشرة بدقة مليمترية تمنع التباس قوس الإصبع.\nالنمط القياسي (تحضير ثم رمي): الطرف الأول (اليسار) يسحب لليسار للتحضير ثم يرمي لليمين (الوسط) أو للأعلى أو للأسفل. الطرف الثاني (اليمين) يسحب لليمين للتحضير ثم يرمي لليسار (الوسط) أو للأعلى أو للأسفل.\nنمط نفس الجهة: يسحب اللاعبان نحو الجهة المختارة (اليسرى أو اليمنى) للتحضير، ثم نحو الجهة المعاكسة لرمي الوسط أو للأعلى أو للأسفل.\nالصدّ الدفاعي: اسحب للأعلى لصدّ كرة الأعلى، وللأسفل لصدّ كرة الأسفل، ولجهتك الدفاعية المعاكسة لرمي الوسط (يمين الأول يصدّه الثاني يساراً، ويسار الثاني يصدّه الأول يميناً، وفي نفس الجهة يُصدّ بالاتجاه المعاكس للجهة المشتركة).\nلا توجد إيماءات إصبعين على الهاتف في كرة الهدف؛ لقراءة النتيجة أو إيقاف المباراة افتح قائمة إجراءات الغرفة.\nللوحة المفاتيح الخارجية: السهم الأسفل يرمي للأسفل أو يصد للأسفل، والسهم الأعلى يرمي للأعلى أو يصد للأعلى؛ أما السهم الأيمن والأيسر فيتبعان جهتك للتحضير أولاً عند حمل الكرة (اليسار للأول واليمين للثاني، أو الجهة المختارة في نفس الجهة) ثم السهم المعاكس لرمي الوسط، وأثناء طيران الكرة يصدّان في الاتجاه نفسه مباشرة.':
      'For lowest touch latency, turn TalkBack or VoiceOver off before playing because Goalball relies on instant one-finger swipes calibrated against thumb-arc drift.\nStandard mode (prepare then throw): Side 1 (Left) swipes left to prepare, then throws right (Center), up, or down. Side 2 (Right) swipes right to prepare, then throws left (Center), up, or down.\nSame-side mode: both players prepare toward the selected side (Left or Right), then throw Center toward the opposite edge or throw up/down.\nDefensive block: swipe up to block high throws, down for low throws, and toward your opposite defense edge for Center throws (Player 1\'s right throw is blocked left by Player 2, Player 2\'s left is blocked right, and same-side center is blocked opposite the shared side).\nTwo-finger gestures are not used on phone touch in Goalball; open Room Actions to read the score or pause.\nFor External Keyboard: Down Arrow throws or blocks down, and Up Arrow throws or blocks up; Left and Right Arrows follow your side to prepare first when holding the ball (Left for Side 1, Right for Side 2, or your chosen side in Same-Side mode) then press the opposite arrow to throw Center, while during flight any arrow blocks directly in that direction.',
  '99 لعبة بطاقات استراتيجية صوتية تعتمد على الحساب السريع والضغط على الخصوم. في دورك تلعب بطاقة لتغيير المجموع المشترك بين اللاعبين؛ والهدف هو إصابة 33 أو 66 أو 99 بدقة لمعاقبة الآخرين دون تجاوز 99.':
      '99 is a strategic audio card game built on fast arithmetic and pressure. On your turn, play a card to change the shared running total, aiming to land cleanly on 33, 66, or 99 to punish rivals without busting over 99.',
  'قبل بدء الجولة والفرق 2 ضد 2': 'Before starting and 2v2 teams',
  'يبدأ مالك الغرفة الجولة عند وجود لاعبين نشطين من 2 إلى 8 لاعبين، ويحدد نقاط البداية من 1 إلى 30 بالتساوي. عند وجود 4 لاعبين نشطين فقط يمكنه اختيار اللعب الفردي أو وضع الفرق 2 ضد 2 باختيار زميله؛ حيث يشترك الفريق في النقاط والخسارة ولا يتتالى دوران لنفس الفريق، وعند لعب Jack يتخطى المنافس التالي مباشرة إلى زميله.':
      'The owner starts a round with 2 to 8 active players and sets equal starting points from 1 to 30. With exactly 4 active players, the owner can enable 2v2 teams: teammates share points and penalties, the same team never takes consecutive turns, and playing a Jack skips the next rival directly to your teammate.',
  'اليد والدور ومهلة اللعب': 'Hand, turns, and turn clock',
  'تحمل يد كل لاعب 3 بطاقات خاصة لا يراها غيره، وعند لعب أي بطاقة تصله بطاقة بديلة فوراً من الحزمة المكونة من 48 بطاقة (من دون Queen)، ويُعاد خلط الأوراق تلقائياً عند نفاد الحزمة. لدى اللاعب مهلة 22 ثانية للعب في دوره قبل تدخل الانتهاء التلقائي، بينما يرى ويسمع الجميع آخر بطاقة لُعبت والمجموع والدور.':
      'Each player holds 3 private cards replenished immediately from a 48-card deck (no Queens) that reshuffles automatically when empty. You have 22 seconds per turn before the timeout triggers, while everyone sees and hears the played card, shared total, and active turn.',
  'البطاقات العادية والخاصة': 'Standard and special cards',
  'البطاقات 3 إلى 8 تضيف قيمتها مباشرة، وبطاقة 9 تحفظ المجموع دون تغيير، وبطاقة King تضيف 10. أما البطاقات الخاصة: Ace يضيف 1 أو 11 حسب اختيارك؛ بطاقة 10 تضيف 10 أو تطرح 10 بشرط ألا ينزل المجموع تحت الصفر؛ بطاقة 2 تضاعف المجموع عادة، لكنها تنصفه إذا كان المجموع زوجياً وأكبر من 49؛ بطاقة 4 تضيف 4 وتعكس اتجاه اللعب؛ وJack يضيف 10 ويتخطى اللاعب التالي.':
      'Cards 3 to 8 add face value, 9 keeps the total unchanged (+0), and King adds 10. Special cards: Ace adds +1 or +11 (your choice); 10 adds +10 or subtracts -10 without letting the total drop below 0; 2 doubles the total normally, or halves it if even and over 49; 4 adds +4 and reverses turn direction; Jack adds +10 and skips the next player.',
  '33 و66 و99 والعقوبات والفوز': '33, 66, 99 penalties and winning',
  'بلوغ 33 أو 66 بدقة يخصم نقطة واحدة من جميع الخصوم ويستمر اللعب، وبلوغ 99 بدقة يخصم نقطتين من جميع الخصوم وتنتهي الجولة. بالمقابل، تجاوز 33 أو 66 يخصم نقطة واحدة من المتجاوز، وتجاوز 99 يخصم نقطتين (أو 3 نقاط إذا كان التجاوز ببطاقة 2) ثم تنتهي الجولة. كل من يصل رصيده إلى صفر يُقصى، وآخر لاعب أو فريق متبقٍ هو الفائز.':
      'Landing on 33 or 66 deducts 1 point from all opponents and continues; landing on 99 deducts 2 points from all opponents and ends the round. Passing over 33 or 66 costs you 1 point, while busting over 99 costs 2 points (or 3 points if busted with a 2) and ends the round. Reaching zero eliminates you; the last player or team standing wins.',
  'البوتات والمتفرجون وإدارة الغرفة': 'Bots, spectators, and room management',
  'يستطيع المالك قبل البدء إضافة بوت عادي أو صعب، واستبدال لاعب منقطع، أو إيقاف الجولة مؤقتاً واستئنافها مع حفظ المجموع والأدوار. المتفرجون يستمعون ويشاهدون الجو العام دون أن تدخل نقاطهم أو أوراقهم في اللعب.':
      'Before starting, the owner can add a Normal or Hard bot, replace disconnected players, or pause and resume while preserving the running total and turns. Spectators listen and observe safely without points or cards.',
  'لعب البطاقات: في دورك اضغط على أي بطاقة من بطاقاتك الثلاث لتنفيذها فوراً؛ وعند اختيار Ace أو 10 تظهر نافذة لاختيار +1/+11 أو +10/-10 (مع إخفاء -10 تلقائياً إذا كان المجموع أقل من 10).\nالإيماءات السريعة (بإصبع واحد عند إيقاف قارئ الشاشة، أو بإصبعين عند تشغيل TalkBack / VoiceOver) لقراءة الحالة دون تغيير البطاقة أو الدور:\nالسحب للأعلى: يعلن اسم اللاعب الذي عليه الدور الآن.\nالسحب لليمين: يعلن المجموع المشترك الحالي.\nالسحب لليسار: يعلن نقاط جميع اللاعبين أو الفريقين.\nللوحة المفاتيح الخارجية: استعمل الأرقام 1 و2 و3 للعب البطاقة الأولى أو الثانية أو الثالثة في يدك (وللاختيار داخل نافذة Ace أو 10)، وسهم الأعلى لمعرفة الدور، وسهم اليمين للمجموع الحالي، وسهم اليسار لنقاط الجميع.':
      'Playing cards: on your turn tap any of your 3 cards; choosing Ace or 10 opens a prompt for +1/+11 or +10/-10 (-10 is hidden whenever the total is under 10).\nQuick info gestures (1 finger when screen reader is off, or 2 fingers with TalkBack / VoiceOver enabled) read info without spending your turn:\nSwipe up: announces whose turn it currently is.\nSwipe right: announces the current shared total.\nSwipe left: announces all players\' or teams\' points.\nFor External Keyboard: press 1, 2, or 3 to play the first, second, or third card in your hand (and to pick inside Ace or 10 dialogs), Up Arrow for current turn, Right Arrow for current total, and Left Arrow for all scores.',
  'فكرة اللعبة والبدء:\nمواجهة حماسية بنظام 1 ضد 1 (أو ضد بوت عادي أو صعب) أو 2 ضد 2 تلقائياً عند وجود 4 مشاركين نشطين. يختار المالك نقاط الفوز المطلوبة قبل البدء (1 للموت المفاجئ، 3، 5 قياسي، أو 10 للتحدي الماراثوني)، ويستطيع الأعضاء الإضافيون متابعة الصوت والتعليقات كمتفرجين.\n\nقواعد الجولة والمؤقت والانقطاع:\nمدة كل جولة 10 ثوانٍ فقط لاختيار حركتك: الحجر يهزم المقص، والمقص يهزم الورقة، والورقة تهزم الحجر.\nالتعادل لا يمنح نقاطاً وتُعاد الجولة فوراً. وإن لم تختر قبل انتهاء 10 ثوانٍ، يختار الخادم لك حركة عشوائية تلقائياً.\nإذا تجاهل الجميع 3 جولات متتالية تتوقف المباراة تلقائياً، وعند انقطاع لاعب ينتظره الخادم 25 ثانية مع تجميد المؤقت، كما يمكن للمالك الإيقاف المؤقت أو الاستبدال في أي وقت.\n\nوضع الفرق 2 ضد 2 والحرب النفسية:\nيلعب أربعة مشاركين في فريقين بمبارزتين متوازيتين في كل جولة: الفوز بمبارزتك يمنح نقطة لفريقك، والتعادل لا يمنح شيئاً، وانتهاء الوقت يُخسر صاحبه مبارزته فقط دون الإضرار بزميله.\nإذا اختار الزميلان نفس الحركة يُعلن «تزامن!»، وإذا بلغ الفريقان هدف الفوز معاً تبدأ جولة ذهبية يحسمها أول فريق يحرز نقطة.\nالغرفة الصوتية مفتوحة أثناء اللعب: الخداع وقراءة خصمك صوتياً جزء مشروع من اللعب حتى لحظة الكشف.\n\nالاختصارات والإيماءات:\nاختيار الحركة: اضغط زر حجر أو ورقة أو مقص خلال مهلة 10 ثوانٍ.\nإيماءات قراءة الحالة (تعمل بإصبع واحد عند إيقاف قارئ الشاشة، وبإصبعين عند تشغيل TalkBack / VoiceOver):\n• السحب لليمين أو للأعلى: سماع نتيجة المباراة الحالية بالأرقام وهدف الفوز.\n• السحب لليسار: سماع رقم الجولة الحالية والجولات المتبقية.\n• السحب للأسفل: أثناء الاختيار يسمع الوقت المتبقي واختيارك، وبعد حسم الجولة يسمع تفاصيل الجولة السابقة ومن فاز بها.\n• للوحة المفاتيح الخارجية: اضغط 1 أو R للحجر، و2 أو P للورقة، و3 أو S للمقص؛ واستعمل السهم الأيمن أو الأعلى للنتيجة، والسهم الأيسر للجولة، والسهم الأسفل لحالة الجولة أو نتيجتها السابقة.':
      'Game idea and starting:\nFast 1v1 duels (or against a Normal/Hard bot), or automatic 2v2 teams with 4 active contestants. Before starting, the owner chooses the target score (1 Sudden Death, 3, 5 Standard, or 10 Marathon), while extra members observe safely as spectators.\n\nRound rules, timer, and disconnects:\nEach round lasts just 10 seconds: Rock beats Scissors, Scissors beats Paper, Paper beats Rock.\nDraws award no points and replay cleanly. If you do not pick in 10 seconds, the server selects randomly for you.\nThree consecutive ignored rounds stop the match, disconnects freeze the clock for a 25-second grace window, and the owner can pause, resume, or replace anytime.\n\n2v2 teams and mind games:\nFour contestants split into two teams fighting two parallel duels each round: winning your duel scores 1 point for your team, draws award none, and timing out loses only your own duel without penalizing your teammate.\nPicking the same move as your teammate announces "Sync!", and reaching the target score together triggers a Golden Round decided by the first team point.\nThe room voice chat stays live: bluffing and mind games are fair play until reveal.\n\nShortcuts and gestures:\nSelecting a move: tap Rock, Paper, or Scissors within the 10-second timer.\nStatus gestures (work with 1 finger when screen reader is off, or 2 fingers with TalkBack / VoiceOver enabled):\n• Swipe right or up: hear current match score and win target.\n• Swipe left: hear current round and remaining rounds.\n• Swipe down: during choosing, hears time left and your pick; after resolution, hears the previous round outcome and winner.\n• For External Keyboard: press 1 or R for Rock, 2 or P for Paper, and 3 or S for Scissors; use Right or Up Arrow for score, Left Arrow for round number, and Down Arrow for round status or last outcome.',
  'قواعد صراع العباقرة:\n\n1. اللاعبون والمجالات: تتسع المباراة من 2 إلى 4 متسابقين (بما في ذلك البوتات)، ويختار المالك المجال قبل البدء: المالية الشخصية والاستثمار، أو تحدي اللغات (بالعربية أو الإنجليزية أو الفرنسية أو الإسبانية)، أو علم النفس والعلوم السلوكية (شامل أو أحد مساراته الثمانية)، أو الذكاء الاصطناعي والحاسوب.\n2. مهلة القراءة والإجابة: عند ظهور كل سؤال تُمنح 5 ثوانٍ أولاً لقراءة السؤال فقط قبل فتح الخيارات، ثم يبدأ مؤقت الإجابة المختار (15 أو 20 ثانية)، وتُقرأ الأسئلة والنتائج تلقائياً عبر الصوت الداخلي أو قارئ الشاشة.\n3. تتناسب أرواح البقاء مع عدد الأسئلة: 10 جولات (4 أرواح) · 15 جولة (5 أرواح) · 20 جولة (6 أرواح) · 25 جولة (7 أرواح) · 30 جولة (8 أرواح).\n4. الاحتساب والإقصاء: الإجابة الصحيحة تحافظ على أرواحك دون زيادة أو نقصان، بينما الإجابة الخاطئة أو انتهاء الوقت تخصم روحاً واحدة، ومن يصل رصيده إلى صفر يُقصى نهائياً.\n5. سلسلة العودة: خلال الجولات المحددة فقط، إذا أجاب لاعب أو فريق ناقص الأرواح 4 إجابات صحيحة متتالية يستعيد روحاً واحدة بحد أقصى رصيد البداية، والمُقصى لا يعود.\n6. جولات الحسم (لا تعادل): إذا انتهت الجولات مع تساوٍ في الصدارة تبدأ جولات حسم متواصلة حتى يبقى فائز واحد فقط، وفيها تتوقف ميزة استعادة الأرواح.\n7. وضع الفرق 2 ضد 2 والخصوصية: عند وجود 4 متسابقين يتناوب عضوا كل فريق في مواجهات ثنائية متقاطعة بأرواح مشتركة وسلسلة عودة جماعية، وتُخفى الأسئلة والخيارات كلياً عن الزميلين المنتظرَين حتى يأتي دورهما، كما لا يرى المتفرج ولا يسمع أي سؤال أو نتيجة وتبقى له المحادثة الصوتية فقط.\n\nالاختصارات والإيماءات:\n• الإجابة على السؤال: اضغط أحد الخيارات الثلاثة فور انتهاء ثواني القراءة الخمس.\n• إيماءات التحكم الصوتية (تعمل بإصبع واحد عند إيقاف قارئ الشاشة، وبإصبعين عند تشغيل TalkBack / VoiceOver):\n• السحب لليسار: إعادة قراءة نص السؤال والخيارات الثلاثة صوتياً بالكامل.\n• السحب للأسفل: معرفة الوقت المتبقي للقراءة أو للإجابة.\n• السحب للأعلى: معرفة أرواح البقاء لجميع اللاعبين أو الفريقين وحالة سلسلة العودة.\n• السحب لليمين: معرفة رقم الجولة الحالية أو حالة جولة الحسم.\n• للوحة المفاتيح الخارجية: اضغط 1 أو 2 أو 3 لاختيار الإجابة بعد ثواني القراءة، والسهم الأيسر لإعادة قراءة السؤال والخيارات، والأسفل للوقت المتبقي، والأعلى للأرواح وسلسلة العودة، والأيمن لرقم الجولة.':
      'Rules of Clash of Geniuses:\n\n1. Players and domains: Matches support 2 to 4 contestants (including bots). Before starting, the owner chooses Personal Finance & Investment, Language Challenge (Arabic, English, French, or Spanish), Applied Psychology (comprehensive or any of 8 specialized tracks), or AI & Computing.\n2. Reading delay and timer: Every question gives 5 seconds to read the prompt first before unlocking the 3 options, then runs the selected answer timer (15 or 20 seconds), spoken automatically via built-in voice or screen reader.\n3. Survival lives: 10 rounds (4 lives) · 15 rounds (5 lives) · 20 rounds (6 lives) · 25 rounds (7 lives) · 30 rounds (8 lives).\n4. Scoring and elimination: A correct answer keeps your lives unchanged, while a wrong answer or timeout deducts 1 life; hitting zero eliminates you permanently.\n5. Comeback streak: During scheduled rounds only, answering 4 consecutive questions correctly restores +1 life (up to starting cap) if below full lives; eliminated players cannot return.\n6. Decider rounds (no ties): If leaders tie after all rounds, continuous decider questions run until one winner remains, with life recovery disabled.\n7. 2v2 teams and privacy: With 4 contestants, teammates alternate cross-duels sharing lives and comeback streaks while questions stay completely hidden from waiting teammates and spectators only hear normal room chat.\n\nShortcuts and gestures:\n• Answering: tap any of the 3 choices after the 5-second reading preview ends.\n• Audio control gestures (work with 1 finger when screen reader is off, or 2 fingers with TalkBack / VoiceOver enabled):\n• Swipe left: re-read the entire current question and all three choices aloud.\n• Swipe down: announce remaining reading or answer time.\n• Swipe up: announce all survival or team lives and your active Comeback Streak.\n• Swipe right: announce the current round number or Decider Round status.\n• For External Keyboard: press 1, 2, or 3 to select an answer after the reading delay, Left Arrow to re-read the question and choices, Down Arrow for remaining time, Up Arrow for survival lives and streak, and Right Arrow for round number.',
};
