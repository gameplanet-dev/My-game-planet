// قواميس الترجمة للغة french.
// بيانات خالصة: المفتاح نص عربي، والقيمة ترجمته.
// استُخرجت من app_strings.dart لتقليل حجم الملف الرئيسي.
// لتعديل نص: عدّل هنا. المفتاح يجب أن يطابق النص العربي المستعمل في الواجهة حرفياً.

const french = {
  'قواعد صراع العباقرة:\n\n1. تتسع المباراة من 2 إلى 4 لاعبين (بما في ذلك البوتات).\n2. يطرح الخادم أسئلة في المجال المختار مع ثلاثة خيارات.\n3. عند ظهور كل سؤال تُمنح 5 ثوانٍ إضافية لقراءة السؤال أولاً، وبعدها يظهر ويبدأ مؤقت الإجابة الفعلي المختار (15 أو 20 ثانية)، ويمكن الإجابة في أي وقت قبل انتهاء الوقت.\n4. تتناسب أرواح البقاء مع عدد الأسئلة: 10 جولات (4 أرواح) · 15 جولة (5 أرواح) · 20 جولة (6 أرواح) · 25 جولة (7 أرواح) · 30 جولة (8 أرواح).\n5. الإجابة الصحيحة لا تُنقص الرصيد، والإجابة الخاطئة أو عدم الإجابة يُنقص روحاً واحدة. ومن يصل رصيده إلى صفر يُقصى من المباراة.\n6. فرصة العودة: خلال الجولات المحددة فقط، إذا أجاب لاعب ناقص الأرواح 4 إجابات صحيحة متتالية يستعيد روحاً واحدة (بحد أقصى رصيد البداية). والمُقصى لا يعود.\n7. لا تعادل أبداً: إذا انتهت الجولات المحددة مع تساوٍ في الصدارة تبدأ «جولات الحسم» بأسئلة متواصلة حتى يبقى فائز واحد فقط، وفيها تتوقف ميزة استعادة الأرواح.\n8. وضع الفرق (2 ضد 2 بالتناوب): عند وجود 4 متسابقين (أو مع بوتات) يتناوب عضوا كل فريق في مواجهات ثنائية بأرواح مشتركة وسلسلة عودة جماعية، وتُخفى الأسئلة والخيارات كليًا عن الزميلين المنتظرَين حتى يأتي دورهما. المتفرج لا يرى ولا يسمع أسئلة المباراة أو خياراتها أو نتائجها، وتبقى له المحادثة العادية فقط.':
      'Règles du Choc des Génies :\n\n1. La partie accueille de 2 à 4 joueurs (bots compris).\n2. Chaque question comporte trois options.\n3. À l\'apparition de chaque question, 5 secondes supplémentaires sont accordées pour la lire d\'abord ; ensuite, le vrai minuteur de réponse choisi (15 ou 20 secondes) apparaît et démarre, et vous pouvez répondre à tout moment avant la fin du temps imparti.\n4. Les vies de départ s’adaptent au nombre de questions : 10 manches (4 vies), 15 manches (5 vies), 20 manches (6 vies), 25 manches (7 vies), 30 manches (8 vies).\n5. Une bonne réponse ne coûte rien ; une erreur ou absence de réponse coûte une vie. À zéro vie, le joueur est éliminé.\n6. Seconde chance : durant les manches prévues uniquement, un survivant sous son maximum qui enchaîne 4 bonnes réponses récupère 1 vie (jusqu’au maximum de départ). Un joueur éliminé ne revient pas.\n7. Aucune égalité possible : si les manches prévues se terminent à égalité en tête, des manches décisives continues démarrent jusqu’à un seul vainqueur, sans récupération de vies.\n8. Mode équipes (2c2 en alternance) : avec 4 participants (ou des bots), chaque coéquipier alterne en duel 1c1 avec des vies d’équipe partagées et une série collective, tandis que les questions et options restent cachées aux coéquipiers en attente jusqu’à leur tour. Les spectateurs ne voient et n’entendent ni les questions, ni les choix, ni les résultats. Seule la conversation normale reste disponible.',
  'فترة قراءة السؤال؛ يبدأ المؤقت الفعلي ({seconds} ثانية) بعد {reading} ثوانٍ.':
      'Temps de lecture de la question ; le minuteur de {seconds} secondes démarre dans {reading} secondes.',
  '{count} جولات ({lives} أرواح)': '{count} manches ({lives} vies)',
  'جولة الحسم {number}': 'Manche décisive {number}',
  'رائع! استعدت روحاً (+1) بعد 4 إجابات صحيحة متتالية. رصيدك الآن {score}.':
      'Bravo ! Vous avez récupéré une vie (+1) après 4 bonnes réponses d\'affilée. Votre score est maintenant {score}.',
  'استعاد {name} روحاً (+1) بعد 4 إجابات صحيحة متتالية!':
      '{name} a récupéré une vie (+1) après 4 bonnes réponses d\'affilée !',
  'انتهت الجولات المحددة بتعادل في الصدارة! تبدأ الآن جولات الحسم بلا تعادل، وتُعطّل استعادة الأرواح حتى يُحسم الفائز.':
      'Les manches prévues se terminent à égalité en tête ! Place aux manches décisives sans égalité et sans récupération de vies jusqu\'au vainqueur final.',
  'تعادل في اللحظة الحاسمة! تبقى لكل منكما روح واحدة لجولة حسم جديدة.':
      'Égalité décisive ! Tous conservent une vie pour une nouvelle manche décisive.',
  'جولات الحسم — دون عودة أرواح حتى حسم الفائز':
      'Manches décisives — récupération de vies désactivée jusqu\'au vainqueur',
  'الأرواح: {lives} / {max}': 'Vies : {lives} / {max}',
  'سلسلة العودة: {streak} / 4': 'Série retour : {streak} / 4',
  'انتهت المباراة دون فائز: نفدت نقاط بقاء الجميع.': 'La partie se termine sans vainqueur : tous les points de survie sont épuisés.',
  'اللعبة تدعم من 2 إلى 4 لاعبين. يرجى إضافة بوت أو انتظار انضمام لاعب آخر.':
      'Ce jeu prend en charge de 2 à 4 joueurs. Veuillez ajouter un bot ou attendre qu\'un autre joueur rejoigne.',
  'اللعبة تدعم من 2 إلى 4 لاعبين فقط. يرجى من اللاعبين الزائدين تفعيل وضع المتفرج.':
      'Ce jeu ne prend en charge que de 2 à 4 joueurs. Les joueurs en trop doivent activer le mode spectateur.',
  'وضع الفرق 2 ضد 2 يحتاج إلى 4 متسابقين (لاعبين أو بوتات).':
      'Le mode équipes 2c2 nécessite 4 participants (joueurs ou bots).',
  'تشكيل الفريق غير صالح؛ اختر زميلاً واحداً من بين المتسابقين الأربعة.':
      'Composition d\'équipe invalide ; choisissez un coéquipier parmi les quatre participants.',
  'ليس دورك في هذه المواجهة؛ انتظر دورك.':
      'Ce n\'est pas votre tour dans ce duel ; attendez votre tour.',
  'يرجى اختيار زميلك في الفريق أولاً.': 'Veuillez d\'abord choisir votre coéquipier.',
  'نظام اللعب': 'Mode de jeu',
  'فردي (كل لاعب لنفسه)': 'Solo (chacun pour soi)',
  'فرق 2 ضد 2 بالتناوب': 'Équipes 2c2 (en alternance)',
  'مواجهات ثنائية متناوبة مع إخفاء الأسئلة عن المنتظرين':
      'Duels 1c1 en alternance avec questions masquées aux joueurs en attente',
  'يتطلب 4 متسابقين (لاعبين أو بوتات)': 'Nécessite 4 participants (joueurs ou bots)',
  'الزميل في الفريق': 'Coéquipier',
  'الخصم': 'Adversaire',
  'دورك الآن! أنت ضد {opponent}': 'À vous de jouer ! Vous contre {opponent}',
  'جولة الحسم {number}! دورك الآن ضد {opponent}':
      'Manche décisive {number} ! À vous contre {opponent}',
  'المواجهة الآن: {first} ضد {second}. انتظر دورك.':
      'Duel en cours : {first} contre {second}. Attendez votre tour.',
  '{first} ضد {second}': '{first} contre {second}',
  'انتظر دورك': 'Attendez votre tour',
  'دور مواجهة أخرى — انتظر دورك': 'Autre duel en cours — attendez votre tour',
  'السؤال مخفي عنك في هذه الجولة؛ انتظر دورك.':
      'La question vous est masquée pour cette manche ; attendez votre tour.',
  'رائع! استعاد فريقك روحاً (+1) بعد 4 إجابات صحيحة متتالية. رصيد فريقك الآن {score}.':
      'Bravo ! Votre équipe a récupéré une vie (+1) après 4 bonnes réponses d\'affilée. Le score de votre équipe est maintenant {score}.',
  'استعاد فريق {name} روحاً (+1) بعد 4 إجابات صحيحة متتالية!':
      'L\'équipe {name} a récupéré une vie (+1) après 4 bonnes réponses d\'affilée !',
  'أرواح الفرق: {scores}': 'Vies des équipes : {scores}',
  'أرواح فريقك: {lives} / {max}': 'Vies de votre équipe : {lives} / {max}',
  'فريق الخصم: {lives} / {max}': 'Équipe adverse : {lives} / {max}',
  'انتهت المباراة! الفريق الفائز هو {winner} برصيد {score} نقطة.':
      'Partie terminée ! L\'équipe gagnante est {winner} avec {score} points.',

  '{name}: {count} رسالة غير مقروءة. {message}':
      '{name} : {count} messages non lus. {message}',
  'أصبحت الغرفة خاصة.': 'La salle est désormais privée.',
  'أصبحت الغرفة عامة.': 'La salle est désormais publique.',
  'أصبحت الغرفة خاصة بالاستئذان.':
      'La salle nécessite désormais une autorisation pour entrer.',
  'أصبحت الغرفة خاصة بكلمة مرور.':
      'La salle est désormais privée avec un mot de passe.',
  'تعذر تغيير خصوصية الغرفة. حاول مرة أخرى.':
      'Impossible de modifier la confidentialité du salon. Veuillez réessayer.',
  'قام مالك الغرفة بإجراء إشراف على الغرفة.':
      'Le propriétaire de la salle a appliqué une action de modération.',
  'تعذر تحميل الرسائل الخاصة. حاول مرة أخرى.':
      'Impossible de charger les messages privés. Réessayez.',
  'رسائل غرفة {room}': 'Messages de {room}',
  'غرفة دردشة': 'Salon de discussion',
  'غرفة كرة الهدف {room}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Salle de goalball {room}. Membres : {count}. Appuyez longuement pour afficher les membres.',
  'الدولة مطلوبة للمتابعة.': 'Le pays est requis pour continuer.',
  'تاريخ الانضمام إلى GamePlanet': 'Inscrit sur GamePlanet',
  'غير متاح': 'Indisponible',
  'لا توجد رسائل للغرفة النشطة لعرضها حالياً.':
      'Il n’y a actuellement aucun message à afficher pour la salle active.',
  'لا يمكنك الانضمام إلى هذه الغرفة لأن مالكها قام بحظرك.': 'Vous ne pouvez pas rejoindre cette salle car son propriétaire vous a bloqué.',
  'هذا ملفك الشخصي. لا يمكن فتحه من قائمة أعضاء الغرفة.': 'C’est votre profil. Il ne peut pas être ouvert depuis la liste des membres de la salle.',
  'لا يمكنك التفاعل مع هذا المستخدم لأنه قام بحظرك.':
      'Vous ne pouvez pas interagir avec cet utilisateur car il vous a bloqué.',
  'تعذر تحميل الملف الشخصي.': 'Impossible de charger le profil.',
  'تعذر فتح الميكروفون.': 'Impossible d’ouvrir le microphone.',
  'حظر': 'Bloquer',
  'تعذر إكمال العملية. حاول مرة أخرى.':
      'Impossible d’effectuer l’action. Veuillez réessayer.',
  'البريد الإلكتروني أو كلمة المرور غير صحيحين.':
      'L’adresse e-mail ou le mot de passe est incorrect.',
  'هذا البريد الإلكتروني مستخدم بالفعل.':
      'Cette adresse e-mail est déjà utilisée.',
  'كلمة المرور ضعيفة. استخدم 8 أحرف أو أكثر.':
      'Le mot de passe est faible. Utilisez au moins 8 caractères.',
  'تعذر الاتصال بالإنترنت. حاول مرة أخرى.':
      'Impossible de se connecter à Internet. Veuillez réessayer.',
  'طريقة تسجيل الدخول غير مفعلة في Firebase.':
      'Cette méthode de connexion n’est pas activée dans Firebase.',
  'لا يوجد حساب مرتبط بهذا البريد الإلكتروني.':
      'Aucun compte n’est associé à cette adresse e-mail.',
  'لم يُضبط رابط خادم الصوت بعد.':
      'L’URL du serveur vocal n’est pas encore configurée.',
  'يجب تسجيل الدخول قبل فتح المحادثة الصوتية.':
      'Vous devez vous connecter avant d’ouvrir le chat vocal.',
  'تعذر التحقق من جلسة المستخدم الصوتية.':
      'Impossible de vérifier la session vocale.',
  'استجاب خادم الصوت ببيانات غير صالحة.':
      'Le serveur vocal a renvoyé des données invalides.',
  'انتهت جلسة تسجيل الدخول. سجّل الدخول مجدداً.':
      'Votre session a expiré. Veuillez vous reconnecter.',
  'يجب الانضمام إلى الغرفة أولاً قبل فتح المحادثة الصوتية.':
      'Rejoignez la salle avant d’ouvrir le chat vocal.',
  'خادم الصوت لم يكتمل إعداده بعد.':
      'La configuration du serveur vocal n’est pas terminée.',
  'تعذر التحقق من الغرفة المطلوبة.':
      'Impossible de vérifier la salle demandée.',
  'تعذر الحصول على إذن الصوت لهذه الغرفة.':
      'Impossible d’obtenir l’autorisation vocale pour cette salle.',
  'تعذر الاتصال بخدمة الصوت الحي.':
      'Impossible de se connecter au service vocal en direct.',
  'انتهى إذن الصوت وتعذر تجديده.':
      'L’autorisation vocale a expiré et n’a pas pu être renouvelée.',
  'لا يمكنك إرسال طلب صداقة إلى حسابك.':
      'Vous ne pouvez pas envoyer une demande d’ami à votre propre compte.',
  'هذا اللاعب موجود بالفعل في قائمة أصدقائك.':
      'Ce joueur est déjà dans votre liste d’amis.',
  'لا يمكن إرسال طلب صداقة إلى هذا اللاعب.':
      'Une demande d’ami ne peut pas être envoyée à ce joueur.',
  'تم إرسال طلب صداقة سابقاً.': 'Une demande d’ami a déjà été envoyée.',
  'تعذر قبول طلب الصداقة هذا.': 'Impossible d’accepter cette demande d’ami.',
  'تعذر رفض طلب الصداقة هذا.': 'Impossible de refuser cette demande d’ami.',
  'لا يمكن المراسلة قبل قبول الصداقة.':
      'La messagerie est indisponible avant l’acceptation de l’amitié.',
  'صديقك غير متصل حالياً.': 'Votre ami est actuellement hors ligne.',
  'تعذر العثور على العضو المطلوب.': 'Impossible de trouver le membre demandé.',
  'لا يمكنك إرسال رسالة لأنك لم تعد عضواً في الغرفة.': 'Vous ne pouvez pas envoyer de message car vous n’êtes plus membre de la salle.',
  'خدمة التذاكر لم تُضبط بعد على الخادم. تواصل مع الإدارة.': 'Le service de tickets n’est pas encore configuré sur le serveur. Contactez l’administration.',
  'بيانات التذكرة غير صالحة. راجع الحقول ثم حاول.':
      'Les données du ticket sont invalides. Vérifiez les champs et réessayez.',
  'لا يوجد بريد إلكتروني صالح في حسابك لإرسال التذكرة.':
      'Aucune adresse e-mail valide n’est disponible pour envoyer le ticket.',
  'مفتاح خدمة البريد غير صالح أو منتهي. تواصل مع الإدارة لتحديثه.': 'La clé du service de messagerie est invalide ou expirée. Contactez l’administration.',
  'وصلت خدمة البريد إلى الحد المتاح حالياً. حاول لاحقاً.': 'Le service de messagerie a atteint sa limite actuelle. Réessayez plus tard.',
  'تعذر إرسال التذكرة إلى الدعم حالياً. حاول لاحقاً.': 'Impossible d’envoyer le ticket au support pour le moment. Réessayez plus tard.',
  'تعذر الاتصال بخدمة الدعم. تحقق من الإنترنت ثم حاول مجدداً.':
      'Impossible de contacter le support. Vérifiez Internet puis réessayez.',
  'محاولات متكررة سريعة. انتظر ثوانٍ معدودة ثم حاول مجدداً.': 'Trop de tentatives rapprochées. Attendez quelques secondes puis réessayez.',
  'نطاق البريد المضبوط على الخادم غير موثّق لدى مزوّد الخدمة. تواصل مع الإدارة.': 'Le domaine d’envoi configuré sur le serveur n’est pas vérifié auprès du fournisseur de messagerie. Contactez l’administration.',
  'وضع البريد التجريبي يسمح بالإرسال إلى بريد حساب Resend فقط. راجع بريد الإدارة المسجل في الخادم.': 'Le mode e-mail de test n’autorise l’envoi qu’à l’adresse du compte Resend. Vérifiez l’adresse d’administration configurée sur le serveur.',
  'بريد الإدارة المسجّل على الخادم غير صالح. تواصل مع الإدارة.': 'L’adresse d’administration configurée sur le serveur n’est pas valide. Contactez l’administration.',
  'الموضوع: {topic}': 'Sujet : {topic}',
  'عدد الأعضاء: {count}': 'Membres : {count}',
  'أعضاء الغرفة': 'Membres de la salle',
  'أعضاء غرفة {room}': 'Membres de {room}',
  'اضغط مطولاً لعرض أعضاء الغرفة.':
      'Maintenez appuyé pour afficher les membres de la salle.',
  'لا يوجد أعضاء لعرضهم.': 'Il n’y a aucun membre à afficher.',
  'غرفة {room}. الموضوع: {topic}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Salle {room}. Sujet : {topic}. Membres : {count}. Maintenez appuyé pour afficher les membres de la salle.',
  'تم طرد {name} من الغرفة.': '{name} a été expulsé de la salle.',
  'تم حظر {name} من الغرفة.': '{name} a été banni de la salle.',
  'تم تعيين {name} مالكاً للغرفة.':
      '{name} est désormais propriétaire de la salle.',
  'تم تفعيل وضع المتفرج لـ {name}.':
      'Le mode spectateur a été activé pour {name}.',
  'ألغى مالك الغرفة وضع المتفرج لـ {name}.':
      'Le propriétaire de la salle a désactivé le mode spectateur pour {name}.',
  '{names} أرسل رسالة خاصة إليك.': '{names} vous a envoyé un message privé.',
  '{name} أرسل طلب صداقة إليك.': '{name} vous a envoyé une demande d’ami.',
  'الألعاب': 'Jeux',
  'متاحة': 'Disponible',
  'قريباً': 'Bientôt disponible',
  'هذه الواجهة ضمن مسار البناء الحالي. ستُستبدل بالوظيفة الكاملة في المرحلة التالية.': 'Cet écran fait partie du parcours de développement actuel. Il sera remplacé par la fonctionnalité complète lors de la prochaine phase.',
  'العودة إلى الصفحة الرئيسية': 'Retour à l’accueil',
  'البريد الإلكتروني': 'Adresse e-mail',
  'كلمة المرور': 'Mot de passe',
  'هل نسيت كلمة المرور؟': 'Mot de passe oublié ?',
  'تسجيل الدخول': 'Se connecter',
  'إنشاء الحساب': 'Créer un compte',
  'إنشاء حساب جديد': 'Créer un nouveau compte',
  'لديك حساب؟ سجّل الدخول': 'Vous avez déjà un compte ? Connectez-vous',
  'تسجيل الدخول عبر Google': 'Se connecter avec Google',
  'عرض الشروط والخصوصية': 'Voir les conditions et la confidentialité',
  'استعادة كلمة المرور': 'Réinitialiser le mot de passe',
  'اكتب البريد المسجل في GamePlanet':
      'Saisissez l’e-mail enregistré sur GamePlanet',
  'إلغاء': 'Annuler',
  'إرسال الرابط': 'Envoyer le lien',
  'جارٍ الإرسال…': 'Envoi…',
  'جارٍ المتابعة…': 'Connexion…',
  'أدخل بريداً إلكترونياً صالحاً.': 'Saisissez une adresse e-mail valide.',
  'استخدم 8 أحرف على الأقل.': 'Utilisez au moins 8 caractères.',
  'تابع إلى إكمال الملف الشخصي.': 'Continuez pour compléter votre profil.',
  'تم تسجيل الدخول بنجاح.': 'Connexion réussie.',
  'تعذر إكمال تسجيل الدخول. حاول مرة أخرى.':
      'Impossible de terminer la connexion. Réessayez.',
  'أرسلنا رابط استعادة كلمة المرور إلى بريدك الإلكتروني. افحص البريد الوارد والبريد غير الهام.': 'Nous avons envoyé un lien de réinitialisation à votre e-mail. Vérifiez votre boîte de réception et les indésirables.',
  'تعذر إرسال رابط الاستعادة. تحقق من الإنترنت ثم حاول مجدداً.': 'Impossible d’envoyer le lien. Vérifiez votre connexion Internet, puis réessayez.',
  'تأكيد البريد الإلكتروني': 'Vérification de l\'e-mail',
  'أرسلنا رابط التحقق إلى {email}. يرجى فتح البريد والضغط على الرابط لتأكيد حسابك والانتقال للخطوة التالية.': 'Nous avons envoyé un lien de vérification à {email}. Veuillez ouvrir votre e-mail et cliquer sur le lien pour vérifier votre compte et continuer.',
  'إعادة إرسال الرابط': 'Renvoyer le lien',
  'يمكنك إعادة الإرسال بعد {time}': 'Vous pouvez renvoyer dans {time}',
  'تم التأكيد ومتابعة': 'Vérifié, continuer',
  'لم يتم تأكيد البريد الإلكتروني بعد. يرجى الضغط على الرابط في رسالتك أولاً.': 'L\'e-mail n\'est pas encore vérifié. Veuillez d\'abord cliquer sur le lien dans votre e-mail.',
  'تم تأكيد بريدك الإلكتروني بنجاح!':
      'Votre e-mail a été vérifié avec succès !',
  'تمت إعادة إرسال رابط التحقق بنجاح.':
      'Lien de vérification renvoyé avec succès.',
  'تغيير البريد أو إلغاء': 'Changer d\'e-mail ou annuler',
  'يمكنك إعادة الإرسال الآن': 'Vous pouvez renvoyer maintenant',
  'تعذر إرسال رابط التحقق. تحقق من الإنترنت وحاول مجدداً.': 'Impossible d\'envoyer le lien de vérification. Vérifiez votre connexion Internet et réessayez.',
  'تعذر التحقق من حالة البريد. تحقق من الإنترنت وحاول مجدداً.': 'Impossible de vérifier le statut de l\'e-mail. Vérifiez votre connexion Internet et réessayez.',
  'تسجيل Firebase يعمل على Android بعد تثبيت التطبيق، وليس في نسخة سطح المكتب التجريبية.': 'La connexion Firebase fonctionne sur Android après l’installation de l’application, pas dans l’aperçu de bureau.',
  'إعداد Firebase غير متاح حالياً. {message}':
      'La configuration Firebase est actuellement indisponible. {message}',
  'رجوع': 'Retour',
  'إعادة المحاولة': 'Réessayer',
  'نعم': 'Oui',
  'لا': 'Non',
  'موافق': 'OK',
  'حفظ': 'Enregistrer',
  'حذف': 'Supprimer',
  'إغلاق': 'Fermer',
  'فتح القائمة': 'Ouvrir le menu',
  'إغلاق القائمة': 'Fermer le menu',
  'متصل الآن': 'En ligne',
  'جار التحقق من الاتصال': 'Vérification de la connexion',
  'غير متصل': 'Hors ligne',
  'الأصدقاء المتصلون': 'Amis en ligne',
  'إنشاء غرفة': 'Créer une salle',
  'الانضمام إلى غرفة': 'Rejoindre une salle',
  'الغرف المحفوظة': 'Salles enregistrées',
  'الرسائل': 'Messages',
  'اضغط للفتح': 'Appuyez pour ouvrir',
  'تأكيد': 'Confirmer',
  'اختر تاريخ الميلاد': 'Choisissez la date de naissance',
  'تم اختيار تاريخ الميلاد.': 'Date de naissance sélectionnée.',
  'يرجى إكمال جميع الحقول المطلوبة.': 'Complétez tous les champs obligatoires.',
  'اكتمل ملفك الشخصي بنجاح.': 'Votre profil est terminé.',
  'تعذر حفظ الملف الشخصي. تحقق من اتصالك ثم حاول مرة أخرى.': 'Impossible d’enregistrer votre profil. Vérifiez votre connexion et réessayez.',
  'أكمل ملفك الشخصي': 'Complétez votre profil',
  'هذه المعلومات تساعد اللاعبين على التعرف إليك داخل الغرف.':
      'Ces informations aident les joueurs à vous reconnaître dans les salles.',
  'الاسم الظاهر في الغرف': 'Nom affiché dans les salles',
  'بين حرفين و15 حرفاً.': 'Entre 2 et 15 caractères.',
  'اسم المستخدم أو المعرّف': 'Nom d’utilisateur ou identifiant',
  'أحرف إنجليزية أو أرقام أو شرطة سفلية فقط.':
      'Lettres anglaises, chiffres ou tirets bas uniquement.',
  'الجنس': 'Genre',
  'ذكر': 'Homme',
  'أنثى': 'Femme',
  'أفضل عدم الإجابة': 'Je préfère ne pas répondre',
  'اختر الجنس للمتابعة.': 'Choisissez un genre pour continuer.',
  'اختيار تاريخ الميلاد': 'Sélectionner la date de naissance',
  'تغيير تاريخ الميلاد': 'Modifier la date de naissance',
  'تم اختيار تاريخ الميلاد': 'Date de naissance sélectionnée',
  'تاريخ الميلاد مطلوب للمتابعة.':
      'La date de naissance est requise pour continuer.',
  'النبذة الشخصية (اختياري)': 'Biographie (facultatif)',
  'الدولة (اختياري)': 'Pays (facultatif)',
  'تظهر في ملفك العام للاعبين الآخرين.':
      'Visible par les autres joueurs sur votre profil public.',
  'جارٍ الحفظ…': 'Enregistrement…',
  'هيا إلى GamePlanet': 'Entrer dans GamePlanet',
  'يجب أن يكون الاسم بين حرفين و15 حرفاً.':
      'Le nom doit compter entre 2 et 15 caractères.',
  'استخدم من 3 إلى 15 حرفاً إنجليزياً أو رقماً أو شرطة سفلية.':
      'Utilisez de 3 à 15 lettres anglaises, chiffres ou tirets bas.',
  'لا يوجد اتصال بالإنترنت. شغّل الإنترنت ثم أعد المحاولة.':
      'Aucune connexion Internet. Activez Internet puis réessayez.',
  'فشل الدخول. يرجى المحاولة مجدداً بعد التأكد من اتصال الإنترنت.': 'La connexion a échoué. Vérifiez votre connexion Internet puis réessayez.',
  'مرحباً بكم في GamePlanet. جاري الدخول إلى اللعبة، يرجى الانتظار.':
      'Bienvenue dans GamePlanet. Entrée dans le jeu, veuillez patienter.',
  'مرحباً بكم في GamePlanet': 'Bienvenue dans GamePlanet',
  'جاري الدخول إلى اللعبة، يرجى الانتظار.':
      'Entrée dans le jeu, veuillez patienter.',
  'مغادرة GamePlanet': 'Quitter GamePlanet',
  'هل تريد مغادرة GamePlanet؟': 'Voulez-vous quitter GamePlanet ?',
  'زمن الاستجابة: {latency} مللي ثانية': 'Latence : {latency} ms',
  'زمن الاستجابة: جار القياس': 'Latence : mesure en cours',
  'زمن الاستجابة: غير متصل': 'Latence : hors ligne',
  'الصفحة الرئيسية': 'Accueil',
  'الملف الشخصي': 'Profil',
  'الأصدقاء': 'Amis',
  'الإعدادات': 'Paramètres',
  'التبويب الحالي': 'Onglet actuel',
  'اختر تبويباً': 'Choisir un onglet',
  'المحدَّد حالياً': 'sélectionné actuellement',
  'التبويب: {tab}.': 'Onglet : {tab}.',
  'وضع المتفرج للألعاب': 'Mode spectateur de jeu',
  'فعّله مالك الغرفة لك. ستخرج من دائرة اللعبة فقط، والصوت يعمل كالمعتاد.': 'Le propriétaire de la salle l’a activé pour vous. Vous sortez seulement de la rotation de jeu ; la voix fonctionne normalement.',
  'يستخدم لأهلية الألعاب المستقبلية فقط، ولا يؤثر في الميكروفون أو الاستماع.': 'Utilisé seulement pour l’éligibilité aux futurs jeux. Il n’affecte ni le microphone ni l’écoute.',
  'لا يمكنك إلغاء وضع المتفرج لأن مالك الغرفة فعّله لك.': 'Vous ne pouvez pas désactiver le mode spectateur, car le propriétaire de la salle l’a activé pour vous.',
  'المساعدة والدعم': 'Aide et assistance',
  'سياسة الخصوصية والشروط': 'Politique de confidentialité et conditions',
  'تسجيل الخروج': 'Se déconnecter',
  'انضممت إلى الغرفة {room}.': 'Vous avez rejoint {room}.',
  'تم فتح الباب. دخلت الغرفة {room}.':
      'La porte est ouverte. Vous êtes entré dans {room}.',
  'أنت محظور من هذه الغرفة.': 'Vous êtes banni de cette salle.',
  'لم تعد هذه الغرفة متاحة.': 'Cette salle n’est plus disponible.',
  'تعذر الانضمام إلى الغرفة. تحقق من اتصالك أو انشر قواعد الغرف الجديدة ثم حاول مرة أخرى.': 'Impossible de rejoindre la salle. Vérifiez votre connexion ou publiez les nouvelles règles, puis réessayez.',
  'غرفة خاصة': 'Salle privée',
  'خيارات الخصوصية': 'Options de confidentialité',
  'هل تريد دق باب الغرفة {room}؟': 'Voulez-vous frapper à la porte de {room} ?',
  'دق الباب': 'Frapper',
  'تم دق الباب. يرجى انتظار المالك ريثما يفتح لك الباب.':
      'Vous avez frappé. Attendez que le propriétaire ouvre la porte.',
  'تعذر إرسال طلب الدخول. حاول مرة أخرى.':
      'Impossible d’envoyer la demande d’entrée. Réessayez.',
  'رفض مالك الغرفة طلب الدخول.':
      'Le propriétaire de la salle a refusé la demande d’entrée.',
  'غرف الدردشة': 'Salles de discussion',
  'غرف الدردشة: {count}': 'Salles de discussion : {count}',
  'لا توجد غرف محفوظة.': 'Il n’y a pas de salles enregistrées.',
  'لا توجد غرف دردشة.': 'Il n’y a pas de salles de discussion.',
  'لا يوجد أعضاء حالياً': 'Aucun membre pour le moment',
  'مع {members}': 'Avec {members}',
  'غرفة {room}. جار الانضمام إلى الغرفة.':
      'Salle {room}. Connexion à la salle.',
  'غرفة {room}. يجري دق الباب، يرجى الانتظار.':
      'Salle {room}. Vous frappez, veuillez patienter.',
  'غرفة {room}. يرجى انتظار المالك ريثما يفتح لك الباب.':
      'Salle {room}. Attendez que le propriétaire ouvre la porte.',
  'غرفة {room}. {count} أعضاء. {members}':
      'Salle {room}. {count} membres. {members}',
  'غرفة {room}': 'Salle {room}',
  'جار الانضمام إلى الغرفة.': 'Connexion à la salle.',
  'يجري دق الباب، يرجى الانتظار.': 'Vous frappez, veuillez patienter.',
  'يرجى انتظار المالك ريثما يفتح لك الباب.':
      'Attendez que le propriétaire ouvre la porte.',
  '{count} أعضاء · {members}': '{count} membres · {members}',
  'اختيار نوع الغرفة.': 'Choisissez un type de salle.',
  'اسم الغرفة.': 'Nom de la salle.',
  'اسم الغرفة من حرف إلى 20 حرفاً.':
      'Le nom de la salle doit compter de 1 à 20 caractères.',
  'اختر موضوع الغرفة.': 'Choisissez le sujet de la salle.',
  'اختر موضوعاً للغرفة أو اكتب موضوعاً خاصاً.':
      'Choisissez un sujet ou écrivez-en un personnalisé.',
  'تم إنشاء طاولة الدردشة.': 'Table de discussion créée.',
  'اسم الغرفة': 'Nom de la salle',
  'موضوع الغرفة': 'Sujet de la salle',
  'اكتب اسم الغرفة أو استخدم اسمك.':
      'Saisissez un nom de salle ou utilisez votre nom.',
  'طاولة دردشة': 'Table de discussion',
  'استخدام اسمي': 'Utiliser mon nom',
  'متابعة': 'Continuer',
  'عام': 'Général',
  'سياسة': 'Politique',
  'إسلام': 'Islam',
  'علوم': 'Sciences',
  'لغات': 'Langues',
  'اجتماعي': 'Social',
  'نفسي': 'Bien-être',
  'موضوع خاص': 'Sujet personnalisé',
  'خاص': 'Personnalisé',
  'اكتب موضوعك': 'Écrivez votre sujet',
  'هيا إلى الغرفة': 'Entrer dans la salle',
  'إعدادات الدردشة الصوتية': 'Paramètres du chat vocal',
  'إعدادات الدردشة الكتابية': 'Paramètres du chat texte',
  'هذه الإعدادات متاحة لمالك الغرفة فقط.':
      'Ces paramètres sont réservés au propriétaire de la salle.',
  'تم إلغاء كتم جميع الأعضاء.': 'Tous les membres ont été réactivés.',
  'تم كتم جميع الأعضاء. المالك وحده يستطيع التحدث.': 'Tous les membres ont été mis en sourdine. Seul le propriétaire peut parler.',
  'تم السماح لجميع الأعضاء بالكتابة.':
      'Tous les membres peuvent maintenant écrire.',
  'تم تعطيل الدردشة الكتابية لجميع الأعضاء. المالك وحده يستطيع الكتابة.': 'Le chat texte a été désactivé pour tous les membres. Seul le propriétaire peut écrire.',
  'إلغاء كتم الكل': 'Réactiver tout le monde',
  'كتم الكل': 'Mettre tout le monde en sourdine',
  'السماح للكل بالكتابة': 'Autoriser tout le monde à écrire',
  'منع الكل من الكتابة': 'Empêcher tout le monde d’écrire',
  'لا يوجد أعضاء آخرون لإدارتهم.': 'Aucun autre membre à gérer.',
  'تم كتم {name}.': '{name} a été mis en sourdine.',
  'تم إلغاء كتم {name}.': 'Le son de {name} a été réactivé.',
  'تم منع {name} من الكتابة.': '{name} ne peut plus écrire.',
  'تم السماح لـ {name} بالكتابة.': '{name} peut maintenant écrire.',
  'إلغاء كتم {name}': 'Réactiver {name}',
  'كتم {name}': 'Mettre {name} en sourdine',
  'السماح لـ {name} بالكتابة': 'Autoriser {name} à écrire',
  'منع {name} من الكتابة': 'Empêcher {name} d’écrire',
  'غرفة الدردشة': 'Salle de discussion',
  'هذه الغرفة لم تعد متاحة.': 'Cette salle n’est plus disponible.',
  'إجراءات الغرفة': 'Actions de la salle',
  'كيفية لعب اللعبة': 'Comment jouer',
  'بدء اللعبة': 'Démarrer la partie',
  'إضافة بوت': 'Ajouter un bot',
  'من في الغرفة': 'Qui est dans la salle',
  'جعل الغرفة خاصة': 'Rendre la salle privée',
  'جعل الغرفة عامة': 'Rendre la salle publique',
  'تغيير موضوع الغرفة': 'Modifier le sujet de la salle',
  'مغادرة الغرفة': 'Quitter la salle',
  'قائمة المحظورين': 'Membres bloqués',
  'عدد المحظورين: {count}': 'Membres bloqués : {count}',
  'لا يوجد أعضاء محظورون.': 'Il n’y a aucun membre bloqué.',
  'فك الحظر': 'Débloquer',
  'هل تريد فك الحظر عن {name}؟': 'Voulez-vous débloquer {name} ?',
  'هناك أحد يدق': 'Quelqu’un frappe',
  'فتح الباب': 'Ouvrir la porte',
  'هل تريد فتح الباب لـ {name}؟': 'Voulez-vous ouvrir la porte à {name} ?',
  'تجاهل': 'Ignorer',
  'تعيين مالك الغرفة': 'Désigner le propriétaire',
  'هل تريد تعيين {name} مالكاً للغرفة؟':
      'Voulez-vous faire de {name} le propriétaire de la salle ?',
  'تعيينه مالكاً': 'Désigner propriétaire',
  'إسكات': 'Couper le son',
  'سماع': 'Rétablir le son',
  'تم إسكات {name}. لن تسمع صوته.':
      'Son de {name} coupé. Vous ne l\'entendrez plus.',
  'تم رفع الإسكات عن {name}.': 'Son de {name} rétabli.',
  'لا يمكنك إسكات نفسك.': 'Vous ne pouvez pas couper votre propre son.',
  'لا يمكن إسكات البوتات.': 'Les bots ne peuvent pas être coupés.',
  'تعذر إسكات هذا العضو. حاول مرة أخرى.':
      'Impossible de couper le son de ce membre. Veuillez réessayer.',
  'طرد من الغرفة': 'Exclure de la salle',
  'هل تريد طرد {name} من الغرفة؟': 'Voulez-vous exclure {name} de la salle ?',
  'طرده من الغرفة': 'Exclure de la salle',
  'حظر من الغرفة': 'Bannir de la salle',
  'سيُطرد {name} ولن يستطيع الانضمام مجدداً. هل تريد المتابعة؟': '{name} sera exclu et ne pourra plus rejoindre la salle. Voulez-vous continuer ?',
  'حظره من الغرفة': 'Bannir de la salle',
  'إلغاء وضع المتفرج': 'Désactiver le mode spectateur',
  'تفعيل وضع المتفرج': 'Activer le mode spectateur',
  'عرض الملف الشخصي': 'Voir le profil',
  'مالك الغرفة': 'Propriétaire de la salle',
  'عضو': 'Membre',
  'داخل الدردشة الصوتية': 'Dans le chat vocal',
  'داخل الدردشة الصوتية · يتحدث': 'Dans le chat vocal · Parle',
  'داخل الدردشة الصوتية · صامت': 'Dans le chat vocal · Silencieux',
  'داخل الدردشة الصوتية · الميكروفون مغلق':
      'Dans le chat vocal · Microphone coupé',
  'داخل الدردشة الصوتية · الميكروفون مكتوم من المالك':
      'Dans le chat vocal · Coupé par le propriétaire',
  'فقد الاتصال بالدردشة الصوتية': 'Connexion au chat vocal perdue',
  'خارج الدردشة الصوتية': 'Hors du chat vocal',
  'وضع المتفرج': 'Mode spectateur',
  'وضع المتفرج المفرود': 'Mode spectateur imposé',
  'لا يمكن تفعيل وضع المتفرج لأنك خارج غرفة.': 'Vous ne pouvez pas activer le mode spectateur car vous êtes hors d’une salle.',
  'لا يمكن تفعيل وضع المتفرج أثناء المباراة.':
      'Vous ne pouvez pas activer le mode spectateur pendant une partie.',
  'الميكروفون مكتوم من المالك': 'Microphone coupé par le propriétaire',
  'الدردشة الكتابية معطلة': 'Chat texte désactivé',
  'انضممت إلى الدردشة الصوتية للاستماع فقط. لا يمكنك فتح الميكروفون لأن مالك الغرفة كتمك.': 'Vous avez rejoint le chat vocal en écoute seule. Vous ne pouvez pas ouvrir le microphone car le propriétaire vous a mis en sourdine.',
  'انضممت إلى الدردشة الصوتية وتم فتح الميكروفون تلقائياً.': 'Vous avez rejoint le chat vocal et le microphone s’est ouvert automatiquement.',
  'انضممت إلى الدردشة الصوتية. الميككروفون مغلق، اضغط فتح الميكروفون عندما تكون مستعداً.': 'Vous avez rejoint le chat vocal. Le microphone est fermé ; appuyez sur Ouvrir le microphone lorsque vous êtes prêt.',
  'لا يمكنك فتح الميكروفون الآن لأن مالك الغرفة كتمك.': 'Vous ne pouvez pas ouvrir le microphone car le propriétaire vous a mis en sourdine.',
  'تم فتح الميكروفون.': 'Microphone ouvert.',
  'تم إغلاق الميكروفون.': 'Microphone fermé.',
  'تعذر تغيير حالة الميكروفون. الاتصال الصوتي غير مستقر.':
      'Impossible de modifier le microphone. La connexion vocale est instable.',
  'تعذر تغيير حالة الميكروفون. حاول مجدداً.':
      'Impossible de modifier le microphone. Veuillez réessayer.',
  'أنت غير منضم إلى الدردشة الصوتية.': 'Vous n’êtes pas dans le chat vocal.',
  'خرجت من الدردشة الصوتية.': 'Vous avez quitté le chat vocal.',
  'انضم {names} إلى الغرفة.': '{names} a rejoint la salle.',
  'فتح مالك الغرفة الباب. دخل {names} إلى الغرفة.':
      'Le propriétaire a ouvert la porte. {names} est entré dans la salle.',
  'غادر {names} الغرفة.': '{names} a quitté la salle.',
  '{name} استعاد الاتصال بالدردشة الصوتية.':
      '{name} a rétabli la connexion au chat vocal.',
  '{name} انضم إلى الدردشة الصوتية.': '{name} a rejoint le chat vocal.',
  '{name} فقد الاتصال بالدردشة الصوتية.':
      '{name} a perdu la connexion au chat vocal.',
  '{name} خرج من الدردشة الصوتية.': '{name} a quitté le chat vocal.',
  'قام مالك الغرفة بكتم ميكروفونك.':
      'Le propriétaire de la salle a coupé votre microphone.',
  'ألغى مالك الغرفة كتم ميكروفونك. اضغط فتح الميكروفون عندما تكون مستعداً.': 'Le propriétaire de la salle a réactivé votre microphone. Appuyez sur Ouvrir le microphone lorsque vous êtes prêt.',
  'استعاد التطبيق الاتصال بخادم GamePlanet.':
      'GamePlanet a rétabli la connexion au serveur.',
  'فقد التطبيق الاتصال بخادم GamePlanet.':
      'GamePlanet a perdu la connexion au serveur.',
  'تمت إزالتك من الغرفة بواسطة المالك.':
      'Le propriétaire vous a retiré de la salle.',
  'أغلق مالك الغرفة هذه الغرفة.': 'Le propriétaire a fermé cette salle.',
  'هناك شخص يدق. افتح زر هناك أحد يدق لمراجعة الطلب.': 'Quelqu’un frappe. Ouvrez le bouton Quelqu’un frappe pour consulter la demande.',
  '{name} يدق الباب.': '{name} frappe à la porte.',
  'هناك {count} أشخاص يدقون الباب.': '{count} personnes frappent à la porte.',
  'اضغط زر هناك أحد يدق لمراجعة الطلب.':
      'Appuyez sur le bouton Quelqu’un frappe pour consulter la demande.',
  'غادر الداقّ الباب.': 'La personne à la porte est partie.',
  'هناك أحد يدق: {count}. اضغط لفتح الباب.':
      'Quelqu’un frappe : {count}. Appuyez pour ouvrir la porte.',
  'فتح الباب من صلاحيات مالك الغرفة وحده.':
      'Seul le propriétaire de la salle peut ouvrir la porte.',
  '{name} يدق الباب. فتح الباب من صلاحيات مالك الغرفة وحده.': '{name} frappe à la porte. Seul le propriétaire de la salle peut l’ouvrir.',
  'أرسلت رسالة: {message}': 'Vous avez envoyé un message : {message}',
  'رسالة من {name}: {message}': 'Message de {name} : {message}',
  'بصفتك مالك الغرفة، ستُحذف الغرفة نهائياً. هل تريد المتابعة؟': 'En tant que propriétaire, la salle sera supprimée définitivement. Voulez-vous continuer ?',
  'هل تريد مغادرة الغرفة؟': 'Voulez-vous quitter la salle ?',
  'أنت لست عضواً في هذه الغرفة.': 'Vous n’êtes pas membre de cette salle.',
  'انضمام إلى الدردشة الصوتية': 'Rejoindre le chat vocal',
  'الميكروفون مكتم بواسطة مالك الغرفة': 'Microphone coupé par le propriétaire',
  'إغلاق الميكروفون': 'Fermer le microphone',
  'فتح الميكروفون': 'Ouvrir le microphone',
  'اضغط للانضمام إلى الدردشة الصوتية.': 'Appuyez pour rejoindre le chat vocal.',
  'لا يمكن فتح الميكروفون حتى يلغي مالك الغرفة الكتم. اضغط مطولاً للخروج من الدردشة الصوتية.': 'Vous ne pouvez pas ouvrir le microphone avant que le propriétaire ne le réactive. Appuyez longuement pour quitter le chat vocal.',
  'اضغط لتغيير حالة الميكروفون. اضغط مطولاً للخروج من الدردشة الصوتية.': 'Appuyez pour modifier l’état du microphone. Appuyez longuement pour quitter le chat vocal.',
  'غير منضم للصوت': 'Non connecté au chat vocal',
  'تم الكتم بواسطة المالك': 'Mis en sourdine par le propriétaire',
  'الميكروفون مفتوح الآن': 'Microphone ouvert',
  'الميكروفون مغلق': 'Microphone fermé',
  'هناك أحد يدق: {count}': 'Quelqu’un frappe : {count}',
  'يجب تسجيل الدخول لفتح قائمة الأصدقاء.':
      'Connectez-vous pour ouvrir votre liste d’amis.',
  'الطلبات المستلمة': 'Demandes reçues',
  'الطلبات المرسلة': 'Demandes envoyées',
  'المحظورون': 'Bloqués',
  'تعذر مزامنة قائمة الأصدقاء.':
      'Impossible de synchroniser votre liste d’amis.',
  'لا يوجد أصدقاء مضافون حتى الآن.': 'Vous n’avez pas encore d’amis ajoutés.',
  'لا توجد طلبات صداقة مرسلة.': 'Il n’y a aucune demande d’amis envoyée.',
  'لا توجد طلبات صداقة مستلمة.': 'Il n’y a aucune demande d’amis reçue.',
  'لا توجد حسابات محظورة.': 'Il n’y a aucun compte bloqué.',
  '{name}. {presence}. عرض الملف أو إرسال رسالة.':
      '{name}. {presence}. Voir le profil ou envoyer un message.',
  '{name}. عرض الملف الشخصي.': '{name}. Voir le profil.',
  'إرسال رسالة إلى {name}': 'Envoyer un message à {name}',
  'قبول طلب الصداقة': 'Accepter la demande d’ami',
  'رفض طلب الصداقة': 'Refuser la demande d’ami',
  'تم قبول {name} صديقاً.': '{name} est maintenant votre ami.',
  'تم رفض طلب الصداقة.': 'Demande d’ami refusée.',
  'تم فك الحظر.': 'Utilisateur débloqué.',
  'غير متاح حالياً': 'Indisponible actuellement',
  'يجب تسجيل الدخول لفتح الرسائل.': 'Connectez-vous pour ouvrir les messages.',
  'رسائل الغرف': 'Messages des salles',
  'الرسائل الخاصة': 'Messages privés',
  'يجب تسجيل الدخول لعرض رسائل الغرف.':
      'Connectez-vous pour voir les messages des salles.',
  'لا توجد رسائل غرف لعرضها حالياً.':
      'Il n’y a pas de messages de salles à afficher actuellement.',
  'جار تحميل رسائل الغرفة.': 'Chargement des messages de la salle.',
  'لا توجد رسائل في هذه الغرفة حتى الآن.':
      'Il n’y a pas encore de messages dans cette salle.',
  '{name}: {message}': '{name} : {message}',
  'رسائل غرفة {room}. {preview}': 'Messages de {room}. {preview}',
  '{count} رسالة غير مقروءة. {message}': '{count} messages non lus. {message}',
  '{count} رسالة غير مقروءة · {message}':
      '{count} messages non lus · {message}',
  'لا توجد رسائل خاصة لعرضها حالياً.':
      'Il n’y a pas de messages privés à afficher actuellement.',
  'لا توجد رسائل خاصة حتى الآن.': 'Il n’y a pas encore de messages privés.',
  'مستويات الصوت': 'Niveaux sonores',
  'الدردشة الصوتية': 'Chat vocal',
  'الحساب': 'Compte',
  'لغة التطبيق': 'Langue de l’application',
  'يتغير التطبيق وقارئ الشاشة إلى اللغة المختارة.':
      'L’application et le lecteur d’écran passent à la langue choisie.',
  'مظهر التطبيق': 'Apparence de l’application',
  'اختر الوضع الذي يناسبك. يُحفظ اختيارك تلقائياً.': 'Choisissez l’apparence qui vous convient. Votre choix est enregistré automatiquement.',
  'تم تفعيل الوضع الداكن.': 'Mode sombre activé.',
  'تم تفعيل الوضع الفاتح.': 'Mode clair activé.',
  'الوضع الداكن السينمائي': 'Mode sombre cinématographique',
  'الوضع الفاتح الواضح': 'Mode clair',
  'السماح بالعمل في الخلفية': 'Autoriser l’activité en arrière-plan',
  'يسمح باستمرار المحادثة الصوتية النشطة عند الانتقال إلى تطبيق آخر. لا يعمل هذا الخيار من دون دخولك فعلياً إلى محادثة صوتية.': 'Permet à une conversation vocale active de continuer lorsque vous passez à une autre application. Cette option est sans effet sans entrée effective dans une conversation vocale.',
  'تم السماح للتطبيق بالعمل في الخلفية.':
      'L’application peut fonctionner en arrière-plan.',
  'لم يمنح النظام إذن العمل في الخلفية.':
      'Le système n’a pas accordé l’autorisation d’arrière-plan.',
  'اختر لغة التطبيق': 'Choisissez la langue de l’application',
  'تم تغيير لغة التطبيق إلى {language}.':
      'Langue de l’application modifiée : {language}.',
  'مستوى صوت الألعاب': 'Volume des jeux',
  'مستوى صوت المحادثات': 'Volume des conversations',
  '{label}: {value} بالمئة': '{label} : {value} pour cent',
  '{value} بالمئة': '{value} pour cent',
  'تفعيل الميكروفون تلقائياً': 'Activer le microphone automatiquement',
  'عند دخول غرفة صوتية. يمكنك إيقافه في أي وقت.': 'Lors de l’entrée dans une salle vocale. Vous pouvez le désactiver à tout moment.',
  'تنبيه عند مغادرة الغرفة': 'Avertir avant de quitter une salle',
  'يطلب منك التطبيق التأكيد قبل مغادرة الغرفة.':
      'L’application demande une confirmation avant de quitter une salle.',
  'حذف الحساب': 'Supprimer le compte',
  'الحذف النهائي لا يمكن التراجع عنه. لن يُنفّذ في نسخة الواجهة قبل ربط الخدمة الآمنة بالخادم.': 'La suppression définitive est irréversible. Elle n’est pas disponible avant la connexion du service sécurisé au serveur.',
  'سيُتاح الحذف النهائي بعد ربط الخادم والتحقق من الهوية.': 'La suppression définitive sera disponible après l’intégration au serveur et la vérification d’identité.',
  'فهمت': 'J’ai compris',
  'حذف حسابك نهائياً': 'Supprimer définitivement votre compte',
  'تم تسجيل الخروج.': 'Déconnexion réussie.',
  'إنشاء تذكرة دعم': 'Créer un ticket d’assistance',
  'مرحباً بكم في دعم التذاكر': 'Bienvenue au support par tickets',
  'نوع التذكرة': 'Type de ticket',
  'اختر نوع التذكرة.': 'Choisissez un type de ticket.',
  'عنوان التذكرة': 'Objet du ticket',
  'العنوان من حرف إلى 15 حرفاً.': 'L’objet doit contenir de 1 à 15 caractères.',
  'وصف تفصيلي للتذكرة': 'Description détaillée du ticket',
  'بين 100 و300 حرف.': 'Entre 100 et 300 caractères.',
  'الوصف يجب أن يكون بين 100 و300 حرف.':
      'La description doit contenir entre 100 et 300 caractères.',
  'جار إرسال التذكرة': 'Envoi du ticket',
  'إرسال التذكرة': 'Envoyer le ticket',
  'يرجى إكمال نوع التذكرة وجميع الحقول المطلوبة.':
      'Complétez le type de ticket et tous les champs requis.',
  'تم إرسال تذكرتك بنجاح.': 'Votre ticket a été envoyé avec succès.',
  'اقتراح': 'Suggestion',
  'مشكلة في التطبيق': 'Problème dans l’application',
  'الإبلاغ عن مستخدم': 'Signaler un utilisateur',
  'إبلاغ عن {name}': 'Signalement de {name}',
  'إرفاق دليل': 'Joindre une preuve',
  'دليل البلاغ': 'Preuve du signalement',
  'منك': 'De votre part',
  'منه': 'De sa part',
  'محددة': 'sélectionné',
  'غير مختارة': 'non sélectionné',
  'اضغط مرتين للتحديد، واضغط مطوّلاً للتشغيل.':
      'Double-cliquez pour sélectionner, appuyez longuement pour écouter.',
  'اضغط مرتين للتحديد أو لإلغائه.':
      'Double-cliquez pour sélectionner ou désélectionner.',
  'اخترت {count} رسالة.': 'Vous avez sélectionné {count} message(s).',
  'لم تختر أي رسالة بعد.': 'Vous n’avez encore sélectionné aucun message.',
  'عدد الرسائل المختارة كثير. أرفق ما يكفي لإظهار ما جرى.':
      'Trop de messages sélectionnés. Ne joignez que ce qui montre les faits.',
  'الدليل المختار طويل. أرفق رسائل أقل.':
      'La preuve sélectionnée est trop longue. Joignez moins de messages.',
  'لا توجد رسائل بينكما لإرفاقها.':
      'Il n’y a aucun message entre vous à joindre.',
  'تعذر تحميل الرسائل. حاول مرة أخرى.':
      'Impossible de charger les messages. Veuillez réessayer.',
  'رسالة بلا نصّ': 'Message sans texte',
  'جارٍ التحميل': 'Chargement',
  'يجب تسجيل الدخول للمتابعة.': 'Vous devez vous connecter pour continuer.',
  'لا يمكنك الإبلاغ عن نفسك.': 'Vous ne pouvez pas vous signaler vous-même.',
  'أضف وصفاً لما جرى قبل الإبلاغ.':
      'Ajoutez une description des faits avant de signaler.',
  'لا توجد رسالة صوتية واحدة بين المختارات.':
      'Aucun message vocal parmi la sélection.',
  'تم حفظ تذكرتك، لكن {count} مقطعاً صوتياً تعذر إرفاقه. باقي الدليل مرفق.': 'Votre ticket a été enregistré, mais {count} extrait(s) vocal(aux) n’ont pas pu être joints. Le reste de la preuve est joint.',
  'تشغيل الدليل الصوتي': 'Lire la preuve vocale',
  'تعذر تشغيل الدليل الصوتي.': 'Impossible de lire la preuve vocale.',
  'مقطع صوتي · {seconds} ثانية': 'Extrait vocal · {seconds} seconde(s)',
  'الدليل الصوتي المرفق ({count})': 'Preuve vocale jointe ({count})',
  'اضغط تشغيل لتسمع المقطع الذي أرفقه المُبلِّغ.':
      'Appuyez sur lecture pour écouter l’extrait joint par le signalant.',
  'مقطع {number} من الأدلة': 'Extrait de preuve {number}',
  'سيُرفق معها {count} رسالة مجاورة للسياق، وستُوسَم [سياق].': '{count} message(s) voisin(s) seront joints pour le contexte et marqués [contexte].',
  'مشاكل الحسابات': 'Problèmes de compte',
  'لا يمكنك إرسال رسالة لأن مالك الغرفة عطّل الدردشة الكتابية عنك.': 'Vous ne pouvez pas envoyer de message, car le propriétaire de la salle a désactivé le chat texte pour vous.',
  'لا يمكن أن تتجاوز الرسالة الخاصة 300 حرفاً.':
      'Un message privé ne peut pas dépasser 300 caractères.',
  'لا يمكن أن تتجاوز رسالة الغرفة 300 حرفاً.':
      'Un message de salle ne peut pas dépasser 300 caractères.',
  'تم إرسال الرسالة بنجاح.': 'Message envoyé avec succès.',
  'تعذر تحميل الرسائل.': 'Impossible de charger les messages.',
  'لا توجد رسائل.': 'Il n’y a pas de messages.',
  'العودة إلى الغرفة': 'Retour à la salle',
  'لا توجد جلسة مستخدم.': 'Il n’y a pas de session utilisateur.',
  'الاسم': 'Nom',
  'اسم المستخدم': 'Nom d’utilisateur',
  'لا توجد نبذة بعد.': 'Il n’y a pas encore de biographie.',
  'تعديل الملف الشخصي': 'Modifier le profil',
  'تعديل تاريخ الميلاد': 'Modifier la date de naissance',
  'تم حفظ تعديلات الملف الشخصي.': 'Modifications du profil enregistrées.',
  'تعذر حفظ تعديلات الملف الشخصي. حاول مرة أخرى.':
      'Impossible d’enregistrer les modifications du profil. Réessayez.',
  'الاسم الظاهر': 'Nom d’affichage',
  'غير قابل للتعديل': 'Non modifiable',
  'لا يمكن تعديله بعد إنشاء الحساب.':
      'Il ne peut pas être modifié après la création du compte.',
  'تاريخ الميلاد: {date}': 'Date de naissance : {date}',
  'النبذة الشخصية': 'Biographie personnelle',
  'حفظ التعديلات': 'Enregistrer les modifications',
  'الدعم والتذاكر': 'Support et tickets',
  'تذاكري السابقة': 'Mes tickets précédents',
  'لا توجد تذاكر دعم سابقة.': 'Il n’y a aucun ticket d’assistance précédent.',
  'قيد المراجعة': 'En cours d’examen',
  'تمت المعالجة': 'Résolu',
  'تاريخ السريان: 18 أغسطس 2026. تشرح هذه الصفحة كيفية استخدام GamePlanet لبياناتك وقواعد استعمال الخدمة. باستخدام التطبيق أو إنشاء حساب، توافق على هذه السياسة والشروط ضمن الحدود التي تسمح بها القوانين المطبقة في بلدك.': 'Date d’entrée en vigueur : 18 août 2026. Cette page explique comment GamePlanet utilise vos données et les règles d’utilisation du service. En utilisant l’application ou en créant un compte, vous acceptez cette politique et ces conditions dans les limites autorisées par les lois applicables dans votre pays.',
  'GamePlanet منصة اجتماعية صوتية موجهة لتجربة قابلة للاستخدام مع قارئات الشاشة. تتيح إنشاء غرف دردشة والانضمام إليها، وإدارة الملف الشخصي، وإرسال الرسائل النصية، وطلب الدعم. قد تضاف ألعاب أو محادثة صوتية حية في إصدارات لاحقة بعد تفعيلها فعلياً داخل التطبيق.': 'GamePlanet est une plateforme sociale vocale conçue pour une expérience utilisable avec les lecteurs d’écran. Elle permet de créer et rejoindre des salles de discussion, gérer votre profil, envoyer des messages texte et demander de l’assistance. Des jeux ou un chat vocal en direct pourront être ajoutés dans de futures versions après leur activation effective dans l’application.',
  'نعالج بيانات الحساب اللازمة لتشغيله، مثل معرّف المستخدم واسم العرض واسم المستخدم وصورة الملف الشخصي عند تقديمها. كما نعالج بيانات الغرف، مثل اسم الغرفة وموضوعها وأعضائها وطلبات الانضمام والرسائل النصية. إذا استخدمت الدعم، تعالج بيانات التذكرة التي ترسلها. لا يطلب التطبيق كلمات مرور حساب Google ولا يراها.': 'Nous traitons les données de compte nécessaires à son fonctionnement, telles que l’identifiant utilisateur, le nom d’affichage, le nom d’utilisateur et la photo de profil lorsqu’elle est fournie. Nous traitons aussi les données des salles, notamment leur nom, sujet, membres, demandes d’accès et messages texte. Si vous utilisez l’assistance, nous traitons les données du ticket envoyé. L’application ne demande ni ne voit le mot de passe de votre compte Google.',
  'يستخدم التطبيق خدمات Firebase للمصادقة وقاعدة البيانات. قد تحتفظ هذه الخدمات بجلسة مسجلة ونسخة محلية مؤقتة من البيانات لتسهيل فتح التطبيق عند ضعف الاتصال، ثم تزامن التغييرات عند عودة الإنترنت. لا يعني التخزين المحلي أن البيانات غير حقيقية؛ بل يعني أن أحدث التغييرات قد لا تظهر على الأجهزة الأخرى إلى أن تنجح المزامنة.': 'L’application utilise les services Firebase pour l’authentification et la base de données. Ces services peuvent conserver une session connectée et une copie locale temporaire des données afin de faciliter l’ouverture de l’application en cas de connexion faible, puis synchroniser les changements au retour d’Internet. Le stockage local ne signifie pas que les données ne sont pas réelles ; il signifie que les derniers changements peuvent ne pas apparaître sur les autres appareils avant la réussite de la synchronisation.',
  'يطلب التطبيق إذن الميكروفون عند الحاجة إلى خصائص صوتية، وإذن الإشعارات لإبلاغك بالأحداث المسموح بها. خيار العمل في الخلفية يطلب من Android استثناء تحسين البطارية تمهيداً لاستمرار المكالمة الصوتية الحية عند الانتقال بين الشاشات. لا ينقل الإصدار الحالي صوتاً حياً إلى مستخدمين آخرين قبل تفعيل خدمة الصوت الفعلية. يمكنك رفض أي إذن أو إلغاؤه من إعدادات Android، وقد تتوقف الميزة المرتبطة به عن العمل.': 'L’application demande l’autorisation du microphone lorsque les fonctions vocales en ont besoin, ainsi que l’autorisation des notifications pour vous informer des événements autorisés. L’option d’activité en arrière-plan demande à Android une exception à l’optimisation de la batterie afin de préparer le maintien d’un appel vocal en direct lors du passage entre les écrans. La version actuelle ne transmet pas de voix en direct à d’autres utilisateurs avant l’activation du véritable service vocal. Vous pouvez refuser ou retirer toute autorisation dans les réglages Android ; la fonction associée peut alors cesser de fonctionner.',
  'نستخدم البيانات لتسجيل الدخول، وعرض الملف الشخصي، وتشغيل الغرف وطلبات فتح الباب والرسائل، وحماية الحسابات، والاستجابة لتذاكر الدعم، وتحسين موثوقية الخدمة. لا نبيع البيانات الشخصية. لا نستخدم محتوى الرسائل أو الصوت للإعلانات الموجهة في هذا الإصدار.': 'Nous utilisons les données pour la connexion, l’affichage des profils, le fonctionnement des salles, des demandes d’ouverture de porte et des messages, la protection des comptes, la réponse aux tickets d’assistance et l’amélioration de la fiabilité du service. Nous ne vendons pas les données personnelles. Nous n’utilisons pas le contenu des messages ou de la voix à des fins de publicité ciblée dans cette version.',
  'أنت مسؤول عن المحتوى الذي تنشره وعن احترام الآخرين. يحظر التهديد والمضايقة والتحرش وخطاب الكراهية وانتحال الشخصية والاحتيال ونشر معلومات شخصية عن الآخرين دون إذنهم، وكذلك تعطيل الغرف أو تجاوز قرارات الحظر. يستطيع مالك الغرفة إدارة المشاركين داخل غرفته، بما في ذلك القبول والطرد والحظر والإدارة الكتابية والصوتية وفق الخصائص المتاحة.': 'Vous êtes responsable du contenu que vous publiez et du respect d’autrui. Les menaces, l’intimidation, le harcèlement, les discours de haine, l’usurpation d’identité, la fraude, la publication d’informations personnelles d’autrui sans autorisation, la perturbation des salles et le contournement des décisions de blocage sont interdits. Le propriétaire de la salle peut gérer les participants, y compris les accepter, les retirer, les bloquer et modérer les échanges textuels et vocaux selon les fonctions disponibles.',
  'استخدم اسم عرض لا يكشف معلومات حساسة، ولا تشارك كلمات المرور أو بيانات البطاقة أو العنوان أو الموقع الدقيق في الغرف. استخدم «المساعدة والدعم» للإبلاغ عن مشكلة أو طلب مساعدة. لا تعتمد ميزة الحظر وحدها كبديل عن الإبلاغ للجهات المختصة عند وجود خطر فوري أو تهديد جدي.': 'Utilisez un nom d’affichage qui ne révèle pas d’informations sensibles et ne partagez pas de mots de passe, de données de carte, votre adresse ou votre emplacement exact dans les salles. Utilisez Aide et assistance pour signaler un problème ou demander de l’aide. Ne vous fiez pas uniquement au blocage au lieu de signaler aux autorités compétentes lorsqu’il existe un danger immédiat ou une menace grave.',
  'تحتفظ الخدمة بالبيانات ما دامت ضرورية لتشغيل الحساب والغرف والدعم أو للامتثال للالتزامات المشروعة. قد تبقى نسخ احتياطية لمدة محدودة بعد الحذف. حذف الحساب النهائي يحتاج آلية خادم آمنة والتحقق من الهوية؛ لا يعتبر إلغاء تثبيت التطبيق حذفاً للحساب أو للبيانات المخزنة في الخدمة.': 'Le service conserve les données aussi longtemps que nécessaire au fonctionnement du compte, des salles et de l’assistance, ou au respect d’obligations légitimes. Des copies de sauvegarde peuvent rester pendant une durée limitée après suppression. La suppression définitive du compte exige un mécanisme serveur sécurisé et une vérification d’identité ; désinstaller l’application ne supprime ni le compte ni les données stockées par le service.',
  'لا تستخدم الخدمة إذا كنت دون السن القانوني لاستخدام خدمات الإنترنت في بلدك أو إذا كان يلزمك إذن ولي الأمر ولم تحصل عليه. عند إضافة متطلبات عمر أو موافقة خاصة بالبلد، يلتزم المستخدم بها قبل إنشاء الحساب.': 'N’utilisez pas le service si vous êtes en dessous de l’âge légal pour utiliser des services Internet dans votre pays ou si vous avez besoin d’une autorisation parentale sans l’avoir obtenue. Lorsque des exigences d’âge ou de consentement propres au pays sont ajoutées, l’utilisateur doit les respecter avant de créer un compte.',
  'قد نحدّث هذه السياسة أو الشروط أو خصائص الخدمة عند إضافة وظائف جديدة أو لأسباب أمنية أو قانونية. سنعرض تاريخ السريان المحدث داخل التطبيق. تعمل الخدمة حسب توفر الإنترنت وخدمات الطرف الثالث، ولا نضمن استمرار كل ميزة أو عدم انقطاعها في جميع الأوقات.': 'Nous pouvons mettre à jour cette politique, ces conditions ou les fonctions du service lors de l’ajout de nouvelles fonctions ou pour des raisons de sécurité ou juridiques. Nous afficherons la date d’entrée en vigueur actualisée dans l’application. Le service dépend de la disponibilité d’Internet et de services tiers, et nous ne garantissons pas la continuité ou l’absence d’interruption de chaque fonction à tout moment.',
  'للاستفسار عن الحساب أو الخصوصية أو طلب الوصول أو التصحيح أو الحذف، استخدم «المساعدة والدعم» داخل التطبيق. قبل النشر العام على أي متجر، يجب على الجهة المالكة إضافة اسمها القانوني وبريد دعم عام وسياسة خصوصية منشورة على رابط ويب عام في بيانات المتجر؛ لا ينبغي اختراع عنوان أو بريد لا تملكه الجهة المالكة.': 'Pour toute question concernant le compte ou la confidentialité, ou pour demander l’accès, la rectification ou l’effacement, utilisez Aide et assistance dans l’application. Avant toute publication publique dans une boutique, le propriétaire doit ajouter son nom légal, une adresse e-mail publique d’assistance et une politique de confidentialité publiée à une adresse web publique dans la fiche de la boutique ; il ne faut pas inventer une adresse ou un e-mail que le propriétaire ne possède pas.',
  'يجب تسجيل الدخول لعرض الملف الشخصي.': 'Connectez-vous pour voir le profil.',
  'ملفك الشخصي': 'Votre profil',
  'فتح ملفي الشخصي': 'Ouvrir mon profil',
  'ملف {name}': 'Profil de {name}',
  'الحالة': 'Statut',
  'تاريخ الميلاد': 'Date de naissance',
  'الدولة': 'Pays',
  'لم يحدد الدولة': 'Aucun pays indiqué',
  'النبذة': 'Biographie',
  'لا توجد نبذة شخصية.': 'Aucune biographie personnelle.',
  'تعذر قراءة حالة الصداقة.': 'Impossible de lire le statut d’amitié.',
  'إرسال رسالة خاصة': 'Envoyer un message privé',
  'لا يمكنك مراسلة مستخدم محظور.':
      'Vous ne pouvez pas écrire à un utilisateur bloqué.',
  'تتطلب الرسائل الخاصة قبول طلب الصداقة أولاً.':
      'Les messages privés exigent d’abord une demande d’ami acceptée.',
  'تم إرسال طلب الصداقة': 'Demande d’ami envoyée',
  'لديك طلب صداقة منه': 'Vous avez une demande d’ami de cet utilisateur',
  'إرسال طلب صداقة': 'Envoyer une demande d’ami',
  'حظر المستخدم': 'Bloquer l’utilisateur',
  'هل تريد حظر {name}؟': 'Voulez-vous bloquer {name} ?',
  'تم إرسال طلب الصداقة إلى {name}.': 'Demande d’ami envoyée à {name}.',
  'تم حظر {name}.': '{name} a été bloqué.',
  'تم فك الحظر عن {name}.': '{name} a été débloqué.',
  'يفضل عدم الإجابة': 'Préfère ne pas répondre',
  'العربية': 'Arabe',
  'اكتب رسالة قبل الإرسال.': 'Écrivez un message avant de l’envoyer.',
  'يجب تسجيل الدخول للمراسلة.': 'Connectez-vous pour envoyer des messages.',
  'تعذر تحميل ملف الصديق.': 'Impossible de charger le profil de votre ami.',
  'هذا الملف لم يعد متاحاً.': 'Ce profil n’est plus disponible.',
  'رسائل {name}': 'Messages avec {name}',
  '{name} متصل الآن.': '{name} est en ligne.',
  '{name} غير متصل حالياً. لا يمكن إرسال رسالة الآن.': '{name} est hors ligne. Vous ne pouvez pas envoyer de message maintenant.',
  'تعذر تحميل المحادثة.': 'Impossible de charger la conversation.',
  'لا توجد رسائل. اكتب أول رسالة عند اتصال صديقك.': 'Il n’y a pas de messages. Écrivez le premier lorsque votre ami est en ligne.',
  'اكتب رسالة': 'Écrivez un message',
  'إرسال': 'Envoyer',
  'رسالة خاصة من {name}: {message}': 'Message privé de {name} : {message}',
  'أنت': 'Vous',
  'الجولة': 'Manche ',
  'الجولات المتبقية': 'Manches restantes ',
  'قائمتي': 'Ma liste',
  'جارٍ تعيين {name} مالكاً للغرفة.': 'Attribution de la salle à {name}...',
  'مقابل': 'contre',
  'لاعب': 'Un joueur',
  'حركة تلقائية': 'coup automatique',
  'فاز {name} بالجولة. النتيجة {score}.':
      '{name} a gagné la manche. Le score est {score}.',
  'فاز {name} بالمباراة. النتيجة {score}.':
      '{name} a gagné le match. Le score est {score}.',
  'تعادل في الجولة. النتيجة {score}.':
      'La manche s’est terminée par une égalité. Le score est {score}.',
  'انتهى وقت {name}، والنقطة ذهبت إلى خصمه.':
      'Le temps de {name} est écoulé, et le point est allé à son adversaire.',
  'انتهت المباراة بفوز {name}.':
      'Le match s’est terminé par la victoire de {name}.',
  '{first}{firstScore}، {second}{secondScore}. الجولة{round}، الجولات المتبقية{remaining}.': '{first} {firstScore}, {second} {secondScore}. Manche {round}, {remaining} manches restantes.',
  'الجولة {round}: متبقي {seconds} ثوانٍ.':
      'Manche {round} : {seconds} secondes restantes.',
  'الجولة {round}: اللاعبان يختاران. (متبقي {seconds} ث)': 'Manche {round} : les deux joueurs choisissent. ({seconds} secondes restantes)',
  'الجولة السابقة: {details}، وانتهت بالتعادل.':
      'Manche précédente : {details}, et elle s’est terminée par une égalité.',
  'الجولة السابقة: {details}، وفاز {name} بالجولة.':
      'Manche précédente : {details}, et {name} a gagné la manche.',
  // GAME_IMPORT:STRINGS:dark-island:fr
  '{runner} في المنطقة {region}، {distance} متر':
      '{runner} dans la région {region}, {distance} mètres',
  '، ': ', ',
  'أصيبت الحارسة، الضرر المتبقي {strikes}':
      'La Gardienne est touchée, {strikes} coups restants',
  'الهارب {runner} يهاجم الحارسة، الضرر {damage}':
      'Le fuyard {runner} attaque la Gardienne, dégâts {damage}',
  'أطلقت هجومك على {target}، الضرر {damage}':
      'Vous avez lancé votre attaque sur {target}, dégâts {damage}',
  'انطلقت هجمتك، صحة {target} المتبقية {remaining}':
      'Votre attaque est lancée, la santé restante de {target} est {remaining}',
  '{attacker} يهاجمك الآن، الضرر المتوقّع {damage}':
      '{attacker} vous attaque maintenant, dégâts prévus {damage}',
  '{guardian} هاجمك، صحتك المتبقية {remaining}':
      '{guardian} vous a attaqué, votre santé restante est {remaining}',
  '{guardian} هاجم {runner}، صحته المتبقية {remaining}':
      '{guardian} a attaqué {runner}, sa santé restante est {remaining}',
  'تلقت الضربة، صحتك المتبقية {remaining}':
      'Vous avez pris le coup, votre santé restante est {remaining}',
  'الهارب {runner} تلقّى الضربة، صحته المتبقية {remaining}':
      'Le fuyard {runner} a pris le coup, sa santé restante est {remaining}',
  'أنت بعيد عن صندوق الإمداد':
      'Vous êtes trop loin de la caisse de ravitaillement',
  'أنت حارس الجزيرة، بانتظار هبوط الهاربين على الجزيرة...': 'Vous êtes le Gardien de l\'Île, en attente du largage des fugitifs sur l\'île...',
  'أنت متفرج ولا تشارك في اللعب':
      'Vous êtes spectateur et ne participez pas au jeu',
  'أين الحارسة؟': 'Où est la Gardienne ?',
  'أين الرفاق؟': 'Où sont mes camarades ?',
  'أين الهاربون؟': 'Où sont les fugitifs ?',
  'إضافة البوت متاحة لمالك الغرفة فقط.':
      'Seul le propriétaire de la salle peut ajouter un bot.',
  'إضافة بوت إلى جزيرة الظلام': 'Ajouter un bot à Île des ténèbres',
  'اختر حارس جزيرة الظلام': 'Choisissez la Gardienne d\'Île des ténèbres',
  'اختر مستوى البوت. سيختار الخادم اسمًا من قائمة اللغة الحالية لهاتفك.': 'Choisissez la difficulté du bot. Le serveur choisira un nom dans la liste de la langue actuelle de votre téléphone.',
  'اختيارات بدء اللعبة غير صالحة؛ راجع اللاعبين والمتفرجين': 'Sélections de départ non valides ; vérifiez les joueurs et les spectateurs',
  'استولى الحارس على صندوق الإمداد وحصل على {reward}!': 'La Gardienne a capturé la caisse de ravitaillement et a obtenu {reward} !',
  'اضغط مرتين للتنفيذ': 'Appuyez deux fois pour agir',
  'اضغط مطولاً لفك القفل': 'Maintenez enfoncé pour déverrouiller',
  'اكتمل الإنزال الجوي، بدأت المطاردة!':
      'Largage aérien terminé, la traque a commencé !',
  'الاتصال غير مستقر': 'La connexion est instable',
  'البطاقات': 'Cartes',
  'البوتات المضافة: {bots}': 'Bots ajoutés : {bots}',
  'التحكم بالإيماءات. الوضع الحالي: {mode}. اسحب بإصبع أو بإصبعين إلى الأعلى أو الأسفل للحركة أو البطاقة، إلى اليسار للمنطقة أو السرعة، وإلى اليمين لتبديل الوضع.': 'Commandes gestuelles. Mode actuel : {mode}. Glissez avec un ou deux doigts vers le haut ou le bas pour bouger ou utiliser des cartes, vers la gauche pour la région ou la vitesse, et vers la droite pour changer de mode.',
  'التحكم بالإيماءات. الوضع الحالي: {mode}. اسحب بإصبعين إلى الأعلى أو الأسفل للحركة أو البطاقة، إلى اليسار للمنطقة أو السرعة، وإلى اليمين لتبديل الوضع.': 'Commandes gestuelles. Mode actuel : {mode}. Balayez vers le haut ou le bas avec deux doigts pour bouger ou jouer une carte, vers la gauche pour changer de région ou activer la vitesse, et vers la droite pour changer de mode.',
  // **قالب التلميح الحيّ (ع١٦).** صيغتان أعلاه كانتا تُكتبان كاملتين في المعجم
  // بـ«إصبع» و«إصبعين»، فيتكرّر نصّ التلميح في مكانين ويفترقان عند أوّل تعديل.
  // وهذا المفتاح **يُبنى بـ`{hints}`** وحدها: الرأس ثابت، والتفصيل يأتي من
  // القاعدة عبر `darkIslandGestureHintKey`. و**غيابه عن المعجم كان يُسقط
  // الإعلان إلى العربية** في اللغات الثلاث بلا أن يشتكي حارس.
  'التحكم بالإيماءات. الوضع الحالي: {mode}. {hints}':
      'Commandes gestuelles. Mode actuel : {mode}. {hints}',
  // **وجملة الإيماءة الواحدة** — تُبنى لكل اتجاه على حدة ثم تُوصل بـ`·`.
  // وهذا المفتاح هو ما يجعل التلميح مُترجَماً: بدونه كان النصّ يُركَّب بالعربية
  // في الكود (`'اسحب $direction $action'`) فيبقى عربياً في اللغات الثلاث.
  'اسحب {direction} {action}': 'Balayez {direction} {action}',
  // **وزرّ الشرح بالطلب (ع١٧).** كان شرح الإيماءات يُلقى تلقائياً عند بدء
  // المباراة (وهو `liveRegion`)، فيسمعه اللاعب قبل أن يفعل شيئاً. وصار
  // يُقرأ **بالاستكشاف** ويُعلَن **بالطلب** من هذا الزرّ.
  'كيف ألعب؟ اسمع التحكم بالإيماءات وحالة اللعب':
      'Comment jouer ? Écouter les commandes gestuelles et l\'état du jeu',
  // **والاتجاهات والأفعال مفاتيح قائمة بذاتها لا كلمات مبثوثة (ع١٦).** كانت
  // الاثنتا عشرة كلمةً تُركَّب داخل جملة عربية في الكود، فلا تصلح مفتاحاً لأن
  // معجم اللغات **لا يحمل كلمةً منفردة** بل يحمل ما طُلب منه. ووجودها هنا
  // هو ما يجعل التلميح مُترجَماً كاملاً لا رأسَه وحده.
  'للأعلى': 'vers le haut',
  'للأسفل': 'vers le bas',
  'لليسار': 'vers la gauche',
  'لليمين': 'vers la droite',
  'للتقدّم': 'pour avancer',
  'للتقهقر': 'pour reculer',
  'للمنطقة التالية': 'pour la région suivante',
  'للإخفاء': 'pour se cacher',
  'لإنقاذ هارب مشتَبك': 'pour secourir un fugitif engagé',
  'للهجوم': 'pour attaquer',
  'للسرعة': 'pour la vitesse',
  'لتبديل الوضع': 'pour changer de mode',
  'التحكم: إيماءات بإصبع أو إصبعين — الوضع الحالي: {mode}':
      'Commandes : gestes à un ou deux doigts — Mode actuel : {mode}',
  'التحكم: إيماءات بإصبعين فقط — الوضع الحالي: {mode}':
      'Commandes : gestes à deux doigts uniquement — mode actuel : {mode}',
  'الجنوبية': 'sud',
  'الحارسة في المنطقة {region}، {distance} متر':
      'La Gardienne est dans la région {region}, à {distance} mètres',
  'تحذير: الحارس يقترب، {distance} أمتار':
      'Attention : la Gardienne se rapproche, {distance} mètres',
  'الحارس يبتعد، {distance} أمتار':
      'La Gardienne s\'éloigne, {distance} mètres',
  'الحارس يبتعد': 'La Gardienne s\'éloigne',
  'الحارسة مختفية': 'La Gardienne est invisible',
  'الحارسة: {strikes} ضربات متبقية': 'Gardienne : {strikes} coups restants',
  'الحركة والبطاقات الأساسية تتم بإيماءات بإصبعين فقط: أعلى وأسفل للحركة أو البطاقة، يسار لتغيير المنطقة أو تفعيل السرعة، ويمين للتبديل بين الدفاع والهجوم. الميكروفون للدردشة الصوتية ولا يغيّر قواعد المطاردة.': 'Les déplacements et les cartes principales se font uniquement par gestes à deux doigts : haut et bas pour bouger ou jouer une carte, gauche pour changer de région ou activer la vitesse, et droite pour basculer entre défense et attaque. Le microphone sert au chat vocal et ne modifie pas les règles de la poursuite.',
  'الدفاع': 'Défense',
  'الشرقية': 'est',
  'الشمالية': 'nord',
  'الضربة {strike}، الضربة التالية بعد ثانيتين':
      'Coup {strike}, le prochain coup dans deux secondes',
  'الغربية': 'ouest',
  'اللعبة غير جاهزة، يجب وجود حارس وهارب حي':
      'Le jeu n\'est pas prêt : une Gardienne et un fugitif vivant sont requis',
  'المتبقي {minutes} دقيقة و{seconds} ثانية':
      '{minutes} minutes et {seconds} secondes restantes',
  'المتفرج لا يمكنه فتح الإمداد':
      'Les spectateurs ne peuvent pas ouvrir les caisses de ravitaillement',
  'المرحلة {phase} — الوضع: {mode}': 'Étape {phase} — mode : {mode}',
  'المرحلة الحالية {phase}، الوضع الحالي {mode}':
      'Étape actuelle {phase}, mode actuel {mode}',
  'المنطقة {region}': 'région {region}',
  'المنطقة {region}، {distance} متر': 'région {region}, {distance} mètres',
  'الهارب {runner} مات بتأخره في الطائرة':
      'Le fuyard {runner} est mort pour avoir tardé dans l\'avion',
  'الهجوم': 'Attaque',
  'الهجوم: {attack} — الإنقاذ: {rescue} — السرعة: {speed}':
      'Attaque : {attack} — Secours : {rescue} — Vitesse : {speed}',
  'الوسطى': 'centrale',
  'انتظر بدء المباراة واختيار الحارس':
      'Attendez le début de la partie et le choix de la Gardienne',
  'انتظر بدء المباراة واختيار الحارس من مالك الغرفة': 'Attendez que le propriétaire démarre la partie et choisisse la Gardienne',
  'انتهت المباراة': 'La partie est terminée',
  'انتهت المباراة، تم إعلان الفائز':
      'La partie est terminée, un vainqueur a été déclaré',
  'انتهت زيادة سرعة {player}': 'Le boost de vitesse de {player} est terminé',
  'انتهت زيادة سرعتك، عادت حركتك عادية':
      'Votre boost de vitesse est terminé, votre déplacement redevient normal',
  'انتهت صلاحية صندوق الإمداد واختفى':
      'La caisse de ravitaillement a expiré et a disparu',
  'انتهى اختفاء {player}': '{player} n\'est plus invisible',
  'انتهى اختفاؤك، عدت مرئياً':
      'Votre invisibilité est terminée, vous êtes de nouveau visible',
  'بانتظار بدء المباراة واختيار الحارس من مالك الغرفة': 'En attente du propriétaire pour démarrer la partie et choisir la Gardienne',
  'بدء اللعبة متاح لمالك الغرفة فقط':
      'Seul le propriétaire de la salle peut démarrer la partie',
  'بدء اللعبة متاح لمالك الغرفة فقط.':
      'Seul le propriétaire de la salle peut démarrer la partie.',
  'بدأ الاشتباك، وضع الدفاع معطل':
      'Corps à corps engagé, la défense est désactivée',
  'بدأت اللعبة ولا يمكن إضافة لاعب جديد':
      'La partie a commencé, aucun nouveau joueur ne peut rejoindre',
  'بدأت المرحلة {phase}': 'L\'étape {phase} a commencé',
  'بطاقة اختفاء نادرة': 'une carte d\'invisibilité rare',
  'بطاقة سرعة مضاعفة': 'une carte de vitesse double',
  'بطاقة هجوم إضافية': 'une carte d\'attaque supplémentaire',
  'بوت صعب': 'Bot difficile',
  'بوت عادي': 'Bot normal',
  'تحتاج جزيرة الظلام إلى حارس وهارب واحد على الأقل. أضف لاعبًا أو بوتًا قبل البدء.': 'Île des ténèbres nécessite une Gardienne et au moins un fugitif. Ajoutez un joueur ou un bot avant de commencer.',
  'تظهر معلومات الموقع والوقت عبر أزرار الاستعلام المتاحة لقارئ الشاشة بعد بدء المباراة.': 'Les informations de position et de temps apparaissent via les boutons de requête accessibles au lecteur d\'écran après le début de la partie.',
  'تعذر التحقق من هوية الاتصال':
      'Impossible de vérifier l\'identité de la connexion',
  'تعذر تنفيذ العملية': 'Impossible d\'effectuer l\'action',
  'تم إقصاء الهارب': 'Le fugitif est éliminé',
  'تم إقصاء الهارب {runner}': 'Le fuyard {runner} a été éliminé',
  'تم إقصاؤك من المباراة، لقد خسرت':
      'Vous avez été éliminé de la partie, vous avez perdu',
  'تم إقصاؤك ولا يمكنك تنفيذ هذا الفعل':
      'Vous avez été éliminé et ne pouvez pas effectuer cette action',
  'لم يُحدَّد لاعب صالح لهذا الطلب؛ أعد المحاولة':
      'Aucun joueur valide n\'a été indiqué pour cette demande ; réessayez',
  'تم اختيار الحارس وبدأت جزيرة الظلام.':
      'La Gardienne a été choisie et Île des ténèbres a commencé.',
  'تم الإنقاذ، انتقلت إلى المنطقة الآمنة':
      'Secouru, déplacé vers la région sûre',
  'تم الهبوط بنجاح! بانتظار اكتمال هبوط باقي الهاربين...': 'Atterrissage réussi ! En attente de l\'atterrissage des autres fugitifs...',
  'تم تثبيت دورك ولا يمكن تغييره الآن':
      'Votre rôle est verrouillé et ne peut plus être modifié',
  'تم تفعيل الاختفاء، المدة دقيقة واحدة':
      'Invisibilité activée, elle dure une minute',
  'تم تفعيل زيادة السرعة، المدة دقيقتان':
      'Accélération activée, elle dure deux minutes',
  'تم تفعيل وضع الدفاع': 'Mode défense activé',
  'تم تفعيل وضع الهجوم': 'Mode attaque activé',
  'تم حجز المواجهة': 'Le duel est réservé',
  'تمت إعادة بطاقة الهجوم، الحارسة خارج المدى أو الاتجاه': 'Carte d\'attaque rendue, la Gardienne est hors de portée ou d\'orientation',
  'جارٍ إضافة بوت صعب.': 'Ajout d\'un bot difficile.',
  'جارٍ إضافة بوت عادي.': 'Ajout d\'un bot normal.',
  'جارٍ الاتصال': 'Connexion en cours',
  'جارٍ فك الأقفال...': 'Déverrouillage des verrous...',
  'جزيرة الظلام': 'Île des ténèbres',
  'جزيرة الظلام، المرحلة {phase}': 'Île des ténèbres, étape {phase}',
  'حاجز أمامك': 'Un mur vous bloque le passage',
  'حقيبة إسعاف وشفاء': 'un kit de premiers secours et de guérison',
  'خطأ في الاتصال': 'Erreur de connexion',
  'خطأ: {error}': 'Erreur : {error}',
  'سبقك لاعب آخر واستولى على محتوى الإمداد':
      'Un autre joueur est arrivé en premier et a pris les fournitures',
  'سطح اللعب بالإيماءات. اسحب بإصبع أو بإصبعين للتنفيذ.':
      'Surface de jeu gestuelle. Glissez avec un ou deux doigts pour exécuter.',
  'سطح اللعب بالإيماءات. اسحب بإصبعين فقط للتنفيذ.': 'Surface de jeu gestuelle. Balayez avec deux doigts uniquement pour agir.',
  'سقطت الطائرة وتم إقصاء الهارب المتأخر':
      'L\'avion s\'est écrasé et le fugitif retardataire a été éliminé',
  'صندوق إمداد جوي يسقط بالمظلة في المنطقة {region}!':
      'Un ravitaillement aérien est parachuté dans la région {region} !',
  'صندوق الإمداد أمامك! اضغط مطولاً لفك القفل': 'Caisse de ravitaillement devant vous ! Maintenez enfoncé pour déverrouiller',
  'صندوق الإمداد على بعد {distance} متراً':
      'La caisse de ravitaillement est à {distance} mètres',
  'ضرباتك المتبقية: {strikes}': 'Vos coups restants : {strikes}',
  'عتاد إضافي': 'équipement supplémentaire',
  'غير معروفة': 'inconnue',
  'فتح الهارب {runner} صندوق الإمداد وحصل على {reward}!': 'Le fugitif {runner} a ouvert la caisse de ravitaillement et a obtenu {reward} !',
  'فشل الاتصال': 'Échec de la connexion',
  'كم يتبقى من الاختفاء؟': 'Combien de temps d\'invisibilité reste-t-il ?',
  'كم يتبقى من زيادة السرعة؟': 'Combien de temps d\'accélération reste-t-il ?',
  'كيفية لعب جزيرة الظلام': 'Comment jouer à Île des ténèbres',
  'لا توجد بطاقة متاحة': 'Aucune carte disponible',
  'لا يمكن إضافة بوت والمباراة جارية.':
      'Impossible d\'ajouter un bot pendant que la partie est en cours.',
  'لا يمكن التحرك أثناء مرحلة الهبوط من الطائرة':
      'Impossible de se déplacer pendant la phase de largage aérien',
  'لا يمكن طرد البوت والمباراة جارية.':
      'Impossible d\'expulser un bot pendant que la partie est en cours.',
  'لا يمكنك إنقاذ نفسك': 'Vous ne pouvez pas vous secourir vous-même',
  'لا يمكنك مهاجمة الحارسة الآن، إنها في اشتباك مع هارب': 'Vous ne pouvez pas attaquer la Gardienne maintenant, elle est engagée avec un fugitif',
  'لا يمكنك مهاجمة هارب آخر، يمكنك مهاجمة الحارسة فقط':
      'Vous ne pouvez pas attaquer un autre fugitif, seulement la Gardienne',
  'لا يوجد صندوق إمداد متاح حالياً':
      'Aucune caisse de ravitaillement n\'est disponible actuellement',
  'لا يوجد هارب مشتَبك يحتاج إلى الإنقاذ':
      'Aucun fugitif engagé n\'a besoin d\'être secouru',
  'بطاقة الإنقاذ تُنقذ هارباً آخر، ولا يوجد معك هارب آخر. بطاقة الاختفاء تظهر في المرحلة الرابعة': 'La carte de sauvetage sauve un autre fugitif, et vous n\'en avez aucun autre avec vous. La carte d\'invisibilité apparaît à la quatrième étape',
  'لا يوجد هاربون': 'Aucun fugitif',
  'لاعب نشط': 'joueur actif',
  'لم تبدأ اللعبة بعد؛ انتظر اختيار الحارس من مالك الغرفة': 'Le jeu n\'a pas encore commencé ; attendez que le propriétaire choisisse la Gardienne',
  'لم تنزل من الطائرة في الوقت المحدد! لقد سقطت الطائرة وخسرت المباراة.': 'Vous n\'avez pas sauté de l\'avion à temps ! L\'avion s\'est écrasé et vous avez perdu la partie.',
  'لم يكتمل اتصال جزيرة الظلام. افتح لوحة اللعبة ثم حاول مرة أخرى.': 'La connexion à Île des ténèbres n\'a pas abouti. Ouvrez le panneau du jeu et réessayez.',
  // **والجملة العامّة لا تُشتقّ من الخاصّة (ع١٦).** «جزيرة الظلام» في النصّ اسم
  // لعبة، وجملة حجر‑ورق‑مقص لا تسمّي لعبتها لأنها تُقال من أيّ لعبة تستدعي
  // الاتصال. فلا تصلح إحداهما بديلاً عن الأخرى، ولو تشابهتا في الشكل.
  'لم يكتمل اتصال اللعبة. افتح لوحة اللعبة ثم حاول مرة أخرى.': 'La connexion au jeu n\'a pas abouti. Ouvrez le panneau du jeu et réessayez.',
  'متصل': 'Connecté',
  'مرحلة الإنزال الجوي: الهاربون يهبطون من الطائرة...':
      'Phase de largage aérien : les fugitifs sautent de l avion...',
  'نزل الهارب {runner} إلى الجزيرة': 'Le fuyard {runner} a atterri sur l\'île',
  'انقطع اتصال {player}': 'Connexion perdue pour {player}',
  'عاد {player} إلى المباراة': '{player} est de retour dans la partie',
  // ── أزرار التحكم البديلة (وضع الأزرار) ──────────────────────────────────
  'التبديل إلى أزرار التحكم': 'Passer aux boutons de commande',
  'التبديل إلى الإيماءات': 'Passer aux gestes',
  'تم التبديل إلى أزرار التحكم': 'Passé aux boutons de commande',
  'تم التبديل إلى الإيماءات': 'Passé aux gestes',
  'تقدّم': 'Avancer',
  'تقهقر': 'Reculer',
  'المنطقة التالية': 'Région suivante',
  'هجوم': 'Attaquer',
  'سرعة': 'Vitesse',
  'إخفاء': 'Se cacher',
  'إنقاذ': 'Secourir',
  'تبديل الوضع': 'Changer de mode',
  'نزول من الطائرة': 'Sauter de l\'avion',
  'نوع التأثير غير صالح': 'Type d\'effet non valide',
  'هبطت في المنطقة {region}، {distance} متر':
      'Atterri dans la région {region}, {distance} mètres',
  'هذا البوت غير محظور.': 'Ce bot n\'est pas banni.',
  'هذا البوت غير موجود في الغرفة.': 'Ce bot n\'est pas dans la salle.',
  'هذا الحساب متصل بالفعل': 'Ce compte est déjà connecté',
  'هُزمت حارسة الظلام': 'La Gardienne des ténèbres est vaincue',
  'هناك مباراة جارية الآن؛ انتظر انتهاءها قبل بدء مباراة جديدة.': 'Une partie est déjà en cours ; attendez qu\'elle se termine avant d\'en démarrer une nouvelle.',
  'وضع اختبار': 'Mode test',
  'وضع الدفاع معطل أثناء الاشتباك':
      'Le mode défense est désactivé pendant le corps à corps',
  'وضع المتفرج — لا توجد أوامر لعب': 'Mode spectateur — aucune commande de jeu',
  'يجب تسجيل الدخول للاتصال باللعبة':
      'Vous devez vous connecter pour rejoindre la partie',
  'ينضم اللاعبون إلى الغرفة أولاً، ثم يختار مالك الغرفة حارسًا واحدًا عند الضغط على بدء اللعبة. يتحول باقي الأعضاء النشطين إلى هاربين، ويبقى المتفرجون خارج اللعب.': 'Les joueurs rejoignent d\'abord la salle, puis le propriétaire choisit une Gardienne en appuyant sur démarrer. Les autres membres actifs deviennent des fugitifs, et les spectateurs restent en dehors du jeu.',
  'ينضم اللاعبون إلى الغرفة أولاً، ثم يختار مالك الغرفة حارسًا واحدًا عند الضغط على بدء اللعبة. يتحول باقي الأعضاء النشطين إلى هاربين، ويبقى المتفرجون خارج اللعب.\n\nالحركة والبطاقات الأساسية تتم بإيماءات بإصبعين فقط: أعلى وأسفل للحركة أو البطاقة، يسار لتغيير المنطقة أو تفعيل السرعة، ويمين للتبديل بين الدفاع والهجوم. الميكروفون للدردشة الصوتية ولا يغيّر قواعد المطاردة.\n\nتظهر معلومات الموقع والوقت عبر أزرار الاستعلام المتاحة لقارئ الشاشة بعد بدء المباراة.': 'Les joueurs rejoignent d’abord le salon, puis le propriétaire du salon choisit un Gardien en cliquant sur Démarrer le jeu. Les autres membres actifs deviennent des fugitifs, tandis que les spectateurs restent en dehors du jeu.\n\nLe déplacement et les cartes de base se font avec des gestes à deux doigts : haut et bas pour le mouvement ou les cartes, gauche pour changer de région ou activer le sprint, et droite pour basculer entre défense et attaque. Le microphone sert au chat vocal et ne modifie pas les règles de la traque.\n\nLes informations d’emplacement et de temps apparaissent via des boutons de consultation accessibles aux lecteurs d’écran après le début du match.',
  'ينضم اللاعبون إلى الغرفة أولاً، ثم يختار مالك الغرفة حارسًا واحدًا عند الضغط على بدء اللعبة. يتحول باقي الأعضاء النشطين إلى هاربين، ويبقى المتفرجون خارج اللعب.\\n\\nالحركة والبطاقات الأساسية تتم بإيماءات بإصبعين فقط: أعلى وأسفل للحركة أو البطاقة، يسار لتغيير المنطقة أو تفعيل السرعة، ويمين للتبديل بين الدفاع والهجوم. الميكروفون للدردشة الصوتية ولا يغيّر قواعد المطاردة.\\n\\nتظهر معلومات الموقع والوقت عبر أزرار الاستعلام المتاحة لقارئ الشاشة بعد بدء المباراة.': 'Les joueurs rejoignent d’abord le salon, puis le propriétaire du salon choisit un Gardien en cliquant sur Démarrer le jeu. Les autres membres actifs deviennent des fugitifs, tandis que les spectateurs restent en dehors du jeu.\n\nLe déplacement et les cartes de base se font avec des gestes à deux doigts : haut et bas pour le mouvement ou les cartes, gauche pour changer de région ou activer le sprint, et droite pour basculer entre défense et attaque. Le microphone sert au chat vocal et ne modifie pas les règles de la traque.\n\nLes informations d’emplacement et de temps apparaissent via des boutons de consultation accessibles aux lecteurs d’écran après le début du match.',
  'هبطت في المنطقة {region}، {distance} متر. لديك لحظتان محميتان': 'Atterri dans la région {region}, {distance} mètres. Tu disposes de deux instants protégés',
  'المباراة موقوفة مؤقتاً؛ انتظر استئناف مالك الغرفة': 'La partie est en pause ; attendez que le propriétaire de la salle la reprenne',
  // GAME_IMPORT:STRINGS:dark-island:fr:END
  // GAME_IMPORT:STRINGS:clash-of-geniuses:fr
  'صراع العباقرة': 'Choc des Génies',
  'إيقاف مؤقت': 'Pause',
  'استئناف': 'Reprendre',
  'تم استئناف اللعبة.': 'La partie a repris.',
  'الوقت المتبقي: {seconds} ثانية': 'Temps restant : {seconds} secondes',
  'السؤال:': 'Question :',
  'النتائج الحالية:': 'Scores actuels :',
  'تعادل في النتيجة النهائية!': 'Égalité au score final !',
  'قواعد صراع العباقرة:\n\n1. تتسع المباراة من 2 إلى 4 لاعبين (بما في ذلك البوتات).\n2. يطرح الخادم أسئلة في المجال المختار مع ثلاثة خيارات.\n3. لكل سؤال مهلة 15 أو 20 ثانية للإجابة.\n4. كل لاعب يبدأ برصيد من نقاط البقاء يساوي عدد الأسئلة.\n5. الإجابة الصحيحة لا تُنقص الرصيد، والإجابة الخاطئة تُنقص نقطة واحدة.\n6. من يصل رصيده إلى صفر يُقصى من المباراة.\n7. بعد انتهاء الجولات يفوز من بقي برصيد أعلى من نقاط البقاء.': 'Règles du Choc des Génies :\n\n1. Une partie accueille de 2 à 4 joueurs (bots compris).\n2. Le serveur pose des questions dans le domaine choisi avec trois options.\n3. Chaque question laisse 15 ou 20 secondes pour répondre.\n4. Chaque joueur commence avec des points de survie égaux au nombre de questions.\n5. Une bonne réponse ne coûte rien ; une mauvaise réponse coûte un point de survie.\n6. Le joueur dont le solde atteint zéro est éliminé de la partie.\n7. Après toutes les manches, le joueur restant avec le plus de points de survie gagne.',
  'إعدادات بدء صراع العباقرة': 'Paramètres de départ du Choc des Génies',
  'متفرج': 'Spectateur',
  'ظهر السؤال الأول': 'La première question est apparue',
  'بدأت الجولة {number}': 'La manche {number} a commencé',
  'أسرع!': 'Plus vite !',
  '{name} أجاب بشكل صحيح': '{name} a répondu correctement',
  '{name} أجاب بشكل خاطئ': '{name} a mal répondu',
  'الحد الأقصى للمتسابقين هو 4 لاعبين. يرجى من أحد اللاعبين تفعيل وضع المتفرج.': 'Le nombre maximum de concurrents est de 4 joueurs. Veuillez demander à un joueur de passer en mode spectateur.',
  'تم إقصاء {name} من المباراة!': '{name} a été éliminé de la partie !',
  'نقاط البقاء: {scores}': 'Points de survie : {scores}',
  'إجابتك صحيحة!': 'Votre réponse est correcte !',
  'إجابتك خاطئة!': 'Votre réponse est fausse !',
  'أنت في وضع المتفرج': 'Vous êtes en mode spectateur',
  'تم إقصاؤك من هذه المباراة': 'Vous avez été éliminé de cette partie',
  // ── إضافات إصلاح مشاكل اللعبة (٢٠٢٦-١٠-٠٦) ────────────────────────────
  'إضافة البوت متاحة لمالك الغرفة أو مدير المباريات فقط.': 'L\'ajout d\'un bot est réservé au propriétaire de la salle ou au gestionnaire des parties.',
  'استبدال اللاعبين متاح لمالك الغرفة فقط.':
      'Le remplacement des joueurs est réservé au propriétaire de la salle.',
  'لا يمكن إضافة البوتات أو حذفها أثناء المباراة الجارية. أوقف المباراة أولاً.': 'Impossible d\'ajouter ou de retirer des bots pendant une partie. Arrêtez d\'abord la partie.',
  'أنت لست لاعباً في هذه المباراة.':
      'Vous n\'êtes pas un joueur dans cette partie.',
  'انتهت هذه الجولة، ولم تعد الإجابة مقبولة.':
      'Cette manche est terminée et les réponses ne sont plus acceptées.',
  'لم تُسجَّل إجابتك: إما أنك أجبت في هذه الجولة، أو أن وقتها انتهى.': 'Votre réponse n\'a pas été enregistrée : soit vous avez déjà répondu à cette manche, soit le temps est écoulé.',
  'طلب الاستبدال ناقص البيانات.': 'La demande de remplacement est incomplète.',
  'اللاعب المطلوب استبداله لم يعد في المباراة.':
      'Le joueur à remplacer ne fait plus partie de la partie.',
  'لا يمكن استبدال متفرج أو لاعب موجود بالفعل.':
      'Un spectateur ou un joueur déjà présent ne peut pas être remplacé.',
  'لا يمكن الاستبدال الآن: انتظر انتهاء هذه الجولة.': 'Le remplacement est impossible pour l\'instant : attendez la fin de cette manche.',
  'فقد الاتصال بالخادم، وجارٍ محاولة العودة…':
      'Connexion au serveur perdue ; tentative de reconnexion…',
  'تم استعادة الاتصال.': 'Connexion rétablie.',
  'رسالة غير معروفة من اللعبة.': 'Message inconnu du jeu.',
  'رسالة مشوّهة من اللعبة.': 'Message malformé du jeu.',
  'هذه الغرفة لا تسمح لك بالدخول.':
      'Cette salle ne vous autorise pas à entrer.',
  'انتهت جلسة الدخول، يرجى تسجيل الدخول من جديد.':
      'Votre session a expiré ; veuillez vous reconnecter.',
  'اللعبة غير مهيّأة على الخادم حاليًا.':
      'Le jeu n\'est pas configuré sur le serveur pour le moment.',
  'معرّف الغرفة غير صالح.': 'Identifiant de salle invalide.',
  'تعذّر الاتصال بالخادم.': 'Impossible de se connecter au serveur.',
  'غادر {name} المباراة.': '{name} a quitté la partie.',
  'إعادة قراءة السؤال:': 'Relecture de la question :',
  'اكتمل عدد المتسابقين في الغرفة (الحد الأقصى 4).':
      'Capacité maximale atteinte (4 joueurs max).',
  'الجولة {current} من {total}': 'Manche {current} sur {total}',
  'المالية الشخصية والاستثمار': 'Finances personnelles et investissement',
  'انتهت المباراة! الفائز هو {winner} برصيد {score} نقطة.':
      'Partie terminée ! Le gagnant est {winner} avec {score} points.',
  'بدأت اللعبة': 'La partie a commencé',
  'تحتاج اللعبة إلى لاعبين اثنين على الأقل. يرجى إضافة بوت أو انتظار انضمام لاعب آخر.': 'Le jeu nécessite au moins deux joueurs. Veuillez ajouter un bot ou attendre qu\'un autre joueur rejoigne.',
  'تم': 'Terminé',
  'تم اختيار: {option}': 'Sélectionné : {option}',
  'تم استبدال اللاعب {oldName} باللاعب {newName}.':
      'Le joueur {oldName} a été remplacé par {newName}.',
  'تم طرد البوت.': 'Bot expulsé.',
  'فشل الاتصال بخادم اللعبة. حاول مرة أخرى.':
      'Échec de connexion au serveur de jeu. Veuillez réessayer.',
  // GAME_IMPORT:STRINGS:clash-of-geniuses:fr:END
  // GAME_IMPORT:STRINGS:domino:fr
  'طاولة الدومينو': 'Table de dominos',
  'بانتظار بدء المباراة': 'En attente du début de la partie',
  'اللاعبون والنقاط': 'Joueurs et scores',
  'حد الخسارة: {target}': 'Limite de défaite : {target}',
  'لا قطع في يدك': 'Vous n’avez aucune pièce',
  'القطعة {tile}': 'Pièce {tile}',
  'انقر للعبها على الطاولة': 'Touchez pour la jouer sur la table',
  'اسحب بإصبعين للأعلى لسماع الدور، وبإصبعين لليسار لقراءة الطاولة، وبإصبعين للأسفل للسحب، وبإصبعين لليمين لتمرير الدور.': 'Balayez vers le haut avec deux doigts pour entendre à qui le tour, vers la gauche pour lire la table, vers le bas pour piocher, et vers la droite pour passer votre tour.',
  'الطاولة: اليسار {left}، اليمين {right}. المخزون {boneyard}': 'Table : gauche {left}, droite {right}. Pioche {boneyard}',
  'انقر لقراءة الطاولة': 'Touchez pour lire la table',
  'اليسار': 'Gauche',
  'اليمين': 'Droite',
  'المخزون {boneyard}': 'Pioche {boneyard}',
  'معلومات الجولة': 'Infos de la manche',
  'القطع اللي خرجو، {count}': 'Pièces sorties, {count}',
  'انقر للتفاصيل': 'Touchez pour les détails',
  'القطع اللي خرجو': 'Pièces sorties',
  'الجولة {round}، خرجت {played} قطعة، {boneyard}': 'Manche {round}, {played} pièces sorties, {boneyard}',
  'الرقم {n}، خرج {x} من 7': 'Numéro {n}, {x} sur 7 sorties',
  'الطاولة: اليسار {left}، اليمين {right}. في يدك {count} قطعة. المخزون {boneyard}. آخر قطعة تم لعبها قبلك: {last}': 'Table : gauche {left}, droite {right}. Vous avez {count} pièces. Pioche {boneyard}. Dernière pièce jouée avant vous : {last}',
  'ما زالت ما خرجت حتى قطعة': 'Aucune pièce sortie pour l’instant',
  'اللاعبون': 'Joueurs',
  '{name}، نقاط الخسارة {score}، بيده {count} قطعة': '{name}, points de pénalité {score}, {count} pièces en main',
  'نقاط الخسارة {score}': 'Points de pénalité {score}',
  'المخزون': 'Pioche',
  'المخزون فيه {count} قطعة': 'Pioche : {count} pièces',
  'المخزون خاوي': 'La pioche est vide',
  'كل القطع بالترتيب': 'Toutes les pièces dans l’ordre',
  'البداية كانت {tile}': 'La manche a commencé par {tile}',
  '{n}. {tile}': '{n}. {tile}',
  '{n}. {tile}، على {side}': '{n}. {tile}, à {side}',
  'خرجت قطعة جديدة': 'Une nouvelle pièce est sortie',
  'تمرير الدور': 'Passer',
  'انقر لتمرير الدور حين لا قطعة تُلعب ولا سحب': 'Touchez pour passer quand aucune pièce ne convient et qu’aucune pioche n’est possible',
  'اسحب بإصبعين للأعلى لسماع الدور، وبإصبعين لليسار أو لليمين لقراءة الطاولة، وبإصبع واحد أو إصبعين للأسفل للسحب. والتمرير زر تحت الطاولة.': 'Balayez vers le haut avec deux doigts pour entendre le tour, vers la gauche ou la droite avec deux doigts pour lire la table, et vers le bas avec un ou deux doigts pour piocher. Passer se fait avec le bouton sous la table.',
  'النتيجة: {scores}': 'Score : {scores}',
  'فاصل القوائم': ', ',
  'تم إيقاف اللعبة مؤقتاً': 'La partie est en pause',
  'تم استئناف اللعبة': 'La partie a repris',
  'تم إيقاف اللعبة': 'La partie est arrêtée',
  '{name} لعب {tile}': '{name} a joué {tile}',
  '{name} سحب قطعة': '{name} a pioché une pièce',
  '{name} مرّر الدور': '{name} a passé',
  'دورك': 'À vous de jouer',
  'دور {name}': 'Au tour de {name}',
  'انتهت الجولة بلا نقاط': 'La manche s’est terminée sans point',
  'الجولة مقفلة. {name} خرج بأقل النقاط ولا نقاط لهذه الجولة': 'La manche est bloquée. {name} avait le plus petit total et ne marque aucun point cette manche',
  'الجولة مقفلة. {name} خرج بأقل النقاط. {penalties}': 'La manche est bloquée. {name} avait le plus petit total. {penalties}',
  'أنهى {name} الجولة. {penalties}': '{name} a terminé la manche. {penalties}',
  'لم تبدأ المباراة بعد': 'La partie n’a pas encore commencé',
  'الطاولة فارغة': 'La table est vide',
  'الطاولة: اليسار {left}، اليمين {right}. في يدك {count} قطعة. المخزون {boneyard}': 'Table : gauche {left}, droite {right}. Vous avez {count} pièces. Pioche {boneyard}',
  'ليس دورك الآن. دور {name}': 'Ce n’est pas votre tour. Au tour de {name}',
  'لديك قطعة تُلعب: {tiles}': 'Vous avez une pièce jouable : {tiles}',
  'سحبت القطعة {tile}': 'Vous avez pioché la pièce {tile}',
  'مرّرت الدور': 'Vous avez passé',
  'القطعة {tile} لا تُلعب على الطاولة': 'La pièce {tile} n’est pas jouable sur la table',
  'اختيار الجهة': 'Choisir le côté',
  'اللعب على {side}: {tile}': 'Jouer sur {side} : {tile}',
  'ليس لديك صلاحية لتنفيذ هذا الإجراء.': 'Vous n’avez pas la permission d’effectuer cette action.',
  'هذا الإجراء لمالك الغرفة وحده.': 'Seul le propriétaire du salon peut faire cela.',
  'يلزم لاعبان على الأقل لبدء المباراة.': 'Deux joueurs au moins sont nécessaires pour commencer.',
  'الحد الأقصى ثلاثة لاعبين في الدومينو.': 'Les dominos acceptent trois joueurs au maximum.',
  'عدد النقاط يجب أن يكون بين ٥ و١٠٠٠.': 'Le score cible doit être compris entre 5 et 1000.',
  'الوضع الثلاثي يحتاج ثلاثة لاعبين.': 'Le mode à trois joueurs nécessite trois joueurs.',
  'لا مباراة جارية.': 'Aucune partie en cours.',
  'لا مباراة موقوفة مؤقتاً.': 'Aucune partie en pause.',
  'ليس دورك الآن.': 'Ce n’est pas votre tour.',
  'لا يمكن للمتفرجين اللعب.': 'Les spectateurs ne peuvent pas jouer.',
  'هذه القطعة ليست في يدك.': 'Cette pièce n’est pas dans votre main.',
  'لا تُلعب هذه القطعة على الطاولة.': 'Cette pièce n’est pas jouable sur la table.',
  'اختر الجهة: اليسار أم اليمين.': 'Choisissez le côté : gauche ou droite.',
  'هذه القطعة لا تُلعب على هذه الجهة.': 'Cette pièce n’est pas jouable de ce côté.',
  'السحب غير مسموح في هذه المباراة.': 'La pioche n’est pas autorisée dans cette partie.',
  'المخزون فارغ.': 'La pioche est vide.',
  'لديك قطعة تُلعب، العبها أولاً.': 'Vous avez une pièce jouable ; jouez-la d’abord.',
  'اسحب قطعة أولاً.': 'Piochez d’abord une pièce.',
  'أمر غير معروف.': 'Commande inconnue.',
  'لا اتصال بالخادم.': 'Pas de connexion au serveur.',
  'الاستبدال غير صالح.': 'Remplacement non valide.',
  'اللاعب المستبدَل ليس في المباراة.': 'Le joueur remplacé n’est pas dans la partie.',
  'اللاعب الجديد يلعب بالفعل.': 'Le nouveau joueur joue déjà.',
  'حدث خطأ غير متوقع.': 'Une erreur inattendue s’est produite.',
  'كيفية لعب الدومينو': 'Comment jouer aux dominos',
  'الهدف: تجنّب بلوغ حدّ الخسارة. تُضاف النقاط على اللاعب، ومن يبلغ الحدّ أو يتجاوزه يخسر المباراة. الافتراضي ١٠٠ والخياران السريعان ٥٠ و١٠٠، وأقل قيمة ٥ وأعلى قيمة ١٠٠٠.': 'But : éviter d’atteindre la limite de défaite. Les points s’ajoutent au joueur, et celui qui atteint ou dépasse la limite perd la partie. Par défaut 100, choix rapides 50 et 100 ; minimum 5 et maximum 1000.',
  'التوزيع: ٧ قطع لكل لاعب في غرفة الاثنين، و٩ قطع لكل لاعب في الوضع الثلاثي.': 'Distribution : sept pièces chacun à deux joueurs, et neuf pièces chacun en mode à trois.',
  'البداية: في غرفة الاثنين تبدأ الطاولة فارغة والمخزون ١٤ قطعة، ويبدأ بأي قطعة لاعب عشوائي في الجولة الأولى ثم فائز الجولة السابقة. وفي الوضع الثلاثي يختار المالك ٠-٠ أو دوبل عشوائي من ٠-٠ إلى ٦-٦.': 'Début : à deux joueurs la table est vide au départ et la pioche compte 14 pièces ; un joueur tiré au hasard ouvre avec n’importe quelle pièce à la première manche, puis le gagnant de la manche précédente. En mode à trois, le propriétaire choisit 0-0 ou un double aléatoire de 0-0 à 6-6.',
  'دورك: العب قطعة يطابق أحد رقمَيها أحد طرفَي الطاولة. وإن طابق الطرفين تسألك اللعبة عن الجهة.': 'Votre tour : jouez une pièce dont un numéro correspond à l’une des deux extrémités de la table. Si les deux correspondent, le jeu vous demande le côté.',
  'قواعد التوزيع: عند تفعيلها تسحب قطعة من المخزون إن لم توجد لديك قطعة تُلعب. وعند تعطيلها تمرّر الدور مباشرة.': 'Règles de pioche : activées, vous piochez si aucune pièce n’est jouable ; désactivées, vous passez directement.',
  'الجولة المقفلة: إذا لم يستطع أحد اللعب وانتهى المخزون تُقفل الجولة. فإن كان احتساب الجولة المقفلة مفعّلاً لا يُضاف شيء على صاحب أقل مجموع نقاط في يده، ويُضاف على الباقين مجموع قطعهم. وإن كان معطّلاً تنتهي الجولة بلا نقاط.': 'Manche bloquée : si personne ne peut jouer et que la pioche est vide, la manche se ferme. Avec le calcul activé, rien n’est ajouté au joueur au plus petit total et les autres se voient ajouter le total de leurs pièces ; désactivé, la manche se termine sans points.',
  'النقاط: من يفرغ يده أولاً لا يُضاف عليه شيء، ويُضاف على كل خصم مجموع نقاط قطع يده.': 'Points : celui qui vide sa main le premier ne se voit rien ajouter, et chaque adversaire se voit ajouter le total de ses pièces restantes.',
  'الإيماءات: سحب بإصبعين للأعلى يخبرك بالدور، وبإصبعين لليسار يقرأ أرقام الطاولة، وبإصبعين للأسفل يسحب قطعة، وبإصبعين لليمين يمرّر الدور.': 'Gestes : balayez vers le haut avec deux doigts pour entendre à qui le tour, vers la gauche pour lire la table, vers le bas pour piocher, et vers la droite pour passer.',
  'الاختيار: انقر على قطعة في يدك لتلعبها. وإن قبلتها الطاولة من طرفيها ظهرت نافذة اختيار الجهة.': 'Choix : touchez une pièce de votre main pour la jouer. Si les deux extrémités l’acceptent, une fenêtre de choix du côté apparaît.',
  'اختيار حد الخسارة: {score}': 'Limite de défaite : {score}',
  'تفعيل قواعد التوزيع': 'Activer les règles de pioche',
  'السحب من المخزون حين لا توجد قطعة تُلعب': 'Piocher quand aucune pièce n’est jouable',
  'احتساب نقاط الجولة المقفلة': 'Compter les manches bloquées',
  'عند التفعيل: صاحب أقل نقاط في يده لا يُضاف عليه شيء ويُضاف على الباقين مجموع قطعهم. عند الإيقاف: تنتهي الجولة بلا نقاط.': 'Activé : rien n’est ajouté au plus petit total et les autres se voient ajouter le total de leurs pièces. Désactivé : la manche se termine sans points.',
  'خيار الوضع الثلاثي': 'Mode à trois joueurs',
  '٩ قطع لكل لاعب، وطريقة بداية تختارها عند البدء': 'Neuf pièces chacun, avec un mode de début choisi au lancement',
  'يلزم ثلاثة لاعبين — بمن فيهم البوتات — لتفعيل هذا الخيار': 'Trois joueurs — bots compris — sont nécessaires pour cette option',
  'بدء المباراة الآن': 'Lancer la partie maintenant',
  'اختيار طريقة اللعب': 'Choisir la méthode de jeu',
  'البداية ٠-٠ على الطاولة': 'Commencer avec 0-0 sur la table',
  'بداية عشوائية بدوبل': 'Début aléatoire avec un double',
  'اختيار حد الخسارة': 'Choisir la limite de défaite',
  'اكتب حد الخسارة': 'Saisissez la limite de défaite',
  'عدد النقاط يجب أن يكون بين {min} و{max}': 'Le score cible doit être compris entre {min} et {max}',
  'انضم بوت إلى الغرفة.': 'Un bot a rejoint le salon.',
  'الفائز: {name}': 'Vainqueur : {name}',
  'أُضيف على {name} {points} نقطة': '{points} points ajoutés à {name}',
  'الخاسر: {name}': 'Perdant : {name}',
  'وصل {name} إلى حد الخسارة {limit} وخسر المباراة': '{name} a atteint la limite de défaite de {limit} et perd la partie',
  'لا يمكنك السحب، مرّر الدور': 'Vous ne pouvez pas piocher. Passez votre tour',
  'تعادل عند الحد، تُلعب جولة إضافية': 'Égalité à la limite, une manche supplémentaire sera jouée',
  'تعادل في أقل النقاط، تُلعب جولة إضافية': 'Égalité pour le plus petit score, une manche supplémentaire sera jouée',
  'الطاولة خالية. {name} يبدأ بأي قطعة': 'La table est vide. {name} ouvre avec n’importe quelle pièce',
  'حد الخسارة ٥٠ نقطة': 'Limite : 50 points',
  'حد الخسارة ١٠٠ نقطة': 'Limite : 100 points',
  'نتيجة الجولة {round}: {result}': 'Résultat de la manche {round} : {result}',
  // GAME_IMPORT:STRINGS:domino:fr:END
};

const frenchV1 = {
  'إلغاء الطلب': 'Annuler la demande',
  'إزالة صديق': 'Retirer l’ami',
  'تم إلغاء طلب الصداقة.': 'Demande d’amitié annulée.',
  'تمت إزالة {name} من قائمة الأصدقاء.':
      '{name} a été retiré de votre liste d’amis.',
  'المستخدم غير متصل حالياً.': 'Cet utilisateur est actuellement hors ligne.',
  'لا يمكن مراسلة هذا المستخدم لأن رسائله الخاصة متاحة للأصدقاء فقط.': 'Vous ne pouvez pas écrire à cet utilisateur car les messages privés sont réservés aux amis.',
  'لا يمكنك الانضمام إلى هذه الغرفة بسبب إعدادات خصوصية المالك. الغرفة متاحة للأصدقاء فقط.': 'Vous ne pouvez pas rejoindre cette salle en raison des réglages de confidentialité du propriétaire. Elle est réservée aux amis.',
  'الخصوصية': 'Confidentialité',
  'يجب تسجيل الدخول لتعديل الخصوصية.':
      'Connectez-vous pour modifier les réglages de confidentialité.',
  'من يستطيع مراسلتي': 'Qui peut m’écrire',
  'اختر من يمكنه بدء رسالة خاصة معك.':
      'Choisissez qui peut commencer un message privé avec vous.',
  'من يستطيع الانضمام إلى غرفي': 'Qui peut rejoindre mes salles',
  'يسري الاختيار على كل غرفك الحالية والجديدة.':
      'Ce choix s’applique à toutes vos salles actuelles et futures.',
  'أي شخص': 'Tout le monde',
  'الأصدقاء فقط': 'Amis seulement',
  'تم حفظ إعدادات الخصوصية.': 'Réglages de confidentialité enregistrés.',
  'تعذر حفظ إعدادات الخصوصية. حاول مرة أخرى.': 'Impossible d’enregistrer les réglages de confidentialité. Veuillez réessayer.',
  'دعوة أصدقاء': 'Inviter des amis',
  'تعذر تحميل الأصدقاء المتصلين. حاول مرة أخرى.':
      'Impossible de charger les amis en ligne. Veuillez réessayer.',
  'لا يوجد أصدقاء متصلون لدعوتهم حالياً.':
      'Aucun ami en ligne ne peut être invité pour le moment.',
  'اختر صديقاً متصلاً لإرسال دعوة صالحة لمدة ثلاث دقائق.': 'Choisissez un ami en ligne pour lui envoyer une invitation valide pendant trois minutes.',
  'تمت دعوة {name} إلى الغرفة.': '{name} a été invité dans la salle.',
  'لا يمكنك دعوة نفسك إلى الغرفة.':
      'Vous ne pouvez pas vous inviter vous-même dans la salle.',
  'لا يمكنك إرسال دعوة من غرفة لم تعد عضواً فيها.': 'Vous ne pouvez pas envoyer une invitation depuis une salle dont vous ne faites plus partie.',
  'يمكن دعوة الأصدقاء فقط.': 'Seuls les amis peuvent être invités.',
  'لا يمكن دعوة صديق غير متصل.': 'Un ami hors ligne ne peut pas être invité.',
  'الدعوات': 'Invitations',
  'اكتب رسالة للغرفة': 'Écrire un message dans la salle',
  'اكتب رسالتك هنا': 'Écrivez votre message ici',
  'تعذر تحميل رسائل الغرفة.': 'Impossible de charger les messages de la salle.',
  'يجب تسجيل الدخول لفتح الدعوات.':
      'Connectez-vous pour ouvrir les invitations.',
  'تعذر تحميل الدعوات. حاول مرة أخرى.':
      'Impossible de charger les invitations. Veuillez réessayer.',
  'لا توجد دعوات مستلمة حالياً.': 'Aucune invitation reçue pour le moment.',
  'دعوة من {name} إلى غرفة {room}. الحالة: {status}.':
      'Invitation de {name} à la salle {room}. État : {status}.',
  'غرفة {room}': 'Salle {room}',
  'من {name} · {status}': 'De {name} · {status}',
  'في الانتظار': 'En attente',
  'تم القبول': 'Acceptée',
  'تم الرفض': 'Refusée',
  'انتهت الصلاحية': 'Expirée',
  'رفض': 'Refuser',
  'لم تعد الغرفة المدعو إليها متاحة.':
      'La salle invitée n’est plus disponible.',
  'تم انتهاء صلاحية الدعوة.': 'L’invitation a expiré.',
  'تم قبول الدعوة والانضمام إلى الغرفة.':
      'Invitation acceptée et salle rejointe.',
  'الغرفة خاصة. تم دق الباب، يرجى انتظار المالك ريثما يفتح لك الباب.': 'La salle est privée. La porte a été frappée ; attendez que le propriétaire vous ouvre.',
  'الأصدقاء المتصلون': 'Amis en ligne',
  'الأصدقاء المتصلون: {count}': 'Amis en ligne : {count}',
  'يجب تسجيل الدخول لعرض الأصدقاء المتصلين.':
      'Connectez-vous pour voir les amis en ligne.',
  'تعذر تحميل الأصدقاء المتصلين.': 'Impossible de charger les amis en ligne.',
  'لا يوجد أصدقاء متصلون حالياً.': 'Aucun ami n’est actuellement en ligne.',
  '{name}. متصل الآن. اضغط لعرض الخيارات، أو اضغط مطولاً للتتبع.': '{name}. En ligne maintenant. Touchez pour les options ou maintenez appuyé pour suivre.',
  'تتبع': 'Suivre',
  'لا يمكن تتبع الصديق لأنه غير متصل.':
      'Vous ne pouvez pas suivre cet ami car il est hors ligne.',
  'الصديق متصل لكنه ليس في غرفة حالياً.':
      'Votre ami est en ligne mais n’est actuellement dans aucune salle.',
  'غرفة الصديق خاصة. تم دق الباب، يرجى انتظار المالك ريثما يفتح لك الباب.': 'La salle de votre ami est privée. La porte a été frappée ; attendez que le propriétaire vous ouvre.',
};

const frenchGoalball = {
  'طاولة كرة الهدف': 'Table de goalball',
  'طاولة كرة الهدف {room}': 'Table de goalball {room}',
  'طاولة كرة الهدف {room}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Table de goalball {room}. Nombre de membres : {count}. Maintenez appuyé pour afficher les membres.',
  'كرة الهدف': 'Goalball',
  'لعبة صوتية بين لاعبين تعتمد على الاتجاهات وسرعة الاستجابة.': 'Un jeu audio à deux joueurs fondé sur les directions et la vitesse de réaction.',
  'تم إنشاء طاولة كرة الهدف.': 'Table de goalball créée.',
  'النتيجة الحالية': 'Score actuel',
  '{playerOne} {scoreOne}، {playerTwo} {scoreTwo}، النتيجة النهائية {targetScore}.': '{playerOne} {scoreOne}, {playerTwo} {scoreTwo}, score final {targetScore}.',
  'لا توجد مباراة نشطة حالياً.': 'Aucun match n’est actif actuellement.',
  'كيفية لعب كرة الهدف': 'Comment jouer au goalball',
  'بدء اللعبة': 'Démarrer la partie',
  'إيقاف اللعبة': 'Arrêter la partie',
  'بدأت اللعبة.': 'La partie a commencé.',
  'تم إيقاف اللعبة.': 'La partie a été arrêtée.',
  'يرجى من اللاعب الذي لن يلعب تفعيل وضع المتفرج قبل بدء المباراة.': 'Demandez au joueur qui ne jouera pas d’activer le mode spectateur avant de commencer le match.',
  'لا يملك هذا المستخدم صلاحية بدء مباراة كرة الهدف.':
      'Cet utilisateur n’est pas autorisé à démarrer un match de goalball.',
  'لا يملك هذا المستخدم صلاحية إيقاف المباراة.':
      'Cet utilisateur n’est pas autorisé à arrêter le match.',
  'فكرة اللعبة': 'Principe du jeu',
  'كرة الهدف لعبة رياضية صوتية بين لاعبين. الهدف هو تسجيل خمسة أهداف قبل الخصم عبر رمي الكرة في اتجاه لا ينجح المدافع في صده.': 'Le goalball est un jeu sportif audio pour deux joueurs. Le but est de marquer cinq buts avant son adversaire en lançant le ballon dans une direction que le défenseur ne bloque pas.',
  'قبل البدء': 'Avant de commencer',
  'يبدأ المالك المباراة عندما يوجد لاعبان نشطان فقط. كل عضو زائد يفعّل وضع المتفرج أو يفعله له المالك. لا يؤثر وضع المتفرج في الدردشة الصوتية.': 'Le propriétaire démarre le match lorsqu’il y a exactement deux joueurs actifs. Tout membre supplémentaire active le mode spectateur, ou le propriétaire l’active pour lui. Le mode spectateur n’affecte pas le chat vocal.',
  'التحكم على Android وiPhone': 'Commandes Android et iPhone',
  'لأسرع استجابة، أوقف TalkBack أو VoiceOver بنفسك قبل اللعب. تستخدم اللعبة سحبات إصبع واحد: اللاعب الأول يحضّر بالسحب إلى اليسار ويرمي أفقياً إلى اليمين. اللاعب الثاني يحضّر بالسحب إلى اليمين ويرمي أفقياً إلى اليسار. السحب إلى أعلى أو أسفل يرمي في الاتجاه نفسه.': 'Pour la réponse la plus rapide, désactivez vous-même TalkBack ou VoiceOver avant de jouer. Le jeu utilise des balayages à un doigt : le premier joueur prépare à gauche et lance horizontalement à droite. Le second prépare à droite et lance horizontalement à gauche. Un balayage vers le haut ou le bas lance dans cette même direction.',
  'الدفاع والصد': 'Défense et blocage',
  'يستمع المدافع إلى صوت اتجاه الكرة ثم يسحب في اتجاه الصد الصحيح داخل المهلة. رمية الأول إلى اليمين يصدها الثاني بالسحب إلى اليسار، ورمية الثاني إلى اليسار يصدها الأول بالسحب إلى اليمين. رمية الأعلى تصد إلى أعلى ورمية الأسفل تصد إلى أسفل.': 'Le défenseur écoute le son de direction du ballon puis balaie dans la bonne direction de blocage avant la fin du délai. Le lancer vers la droite du premier est bloqué par le second vers la gauche, et le lancer vers la gauche du second est bloqué par le premier vers la droite. Un lancer vers le haut se bloque vers le haut et un lancer vers le bas se bloque vers le bas.',
  'كرة الهدف لعبة صوتية أولاً: لا يتكلم أي صوت أثناء اللعب، ومؤثرات اتجاه الكرة هي واجهتك الوحيدة. من يحتاج إعلاناً كلامياً للرسائل الحرجة (فقد الاتصال، والصد في اتجاه غير صحيح، والنتيجة، وخمس ثوانٍ قبل الرمي التلقائي) يفعّله اختيارياً من إعدادات التطبيق، مع العلم أنه قد يعلو على مؤثرات الكرة.': 'Goalball est avant tout un jeu audio : aucune voix ne parle pendant le jeu, et les sons de direction du ballon sont votre seule interface. Si vous avez besoin d\'annonces vocales des messages critiques (perte de connexion, arrêt dans la mauvaise direction, score, et cinq secondes avant le lancer automatique), vous pouvez les activer en option depuis les réglages de l\'application, en sachant qu\'elles peuvent couvrir les sons du ballon.',
  'النتيجة وفقد الاتصال': 'Score et perte de connexion',
  'يمكن لكل الموجودين فتح إجراءات الغرفة وقراءة النتيجة في أي وقت. تثبت الجهات والنتيجة طوال المباراة. إذا فقد لاعب الاتصال والكرة مع خصمه، يستطيع الخصم متابعة الرمية. وإذا كانت الكرة مع المنقطع، تبقى محفوظة باسمه خمساً وأربعين ثانية حتى يعود ويكمل من المكان نفسه، فإن لم يعد تُرمى الكرة تلقائياً بعدها.': 'Toute personne présente peut ouvrir les actions de la salle et lire le score à tout moment. Les côtés et le score restent fixes pendant le match. Si un joueur perd la connexion alors que son adversaire a le ballon, celui-ci peut poursuivre son lancer. Si le joueur déconnecté a le ballon, il reste enregistré à son nom pendant quarante-cinq secondes jusqu’à son retour pour reprendre au même point ; s’il ne revient pas, le ballon est lancé automatiquement ensuite.',
  'نهاية المباراة': 'Fin du match',
  'تنتهي المباراة فور وصول لاعب إلى خمسة أهداف. الفائز يسمع التصفيق ويرى مبروك الفوز. الخاسر وبقية الموجودين يسمعون صوت الخسارة، ويرى الخاسر حظ موفق في المرة القادمة.': 'Le match se termine dès qu’un joueur atteint cinq buts. Le gagnant entend des applaudissements et voit Félicitations, vous avez gagné. Le perdant et les autres entendent le son de défaite, et le perdant voit Bonne chance la prochaine fois.',
  'مبروك الفوز': 'Félicitations, vous avez gagné',
  'حظ موفق في المرة القادمة': 'Bonne chance la prochaine fois',
  'تعذر الاتصال بخادم كرة الهدف. تحقق من الإنترنت ثم حاول مرة أخرى.': 'Impossible de se connecter au serveur de goalball. Vérifiez votre connexion Internet puis réessayez.',
  'لم يكتمل الاتصال الحي لكرة الهدف بعد. حاول بعد لحظات.': 'La connexion live au goalball n’est pas encore prête. Réessayez dans un instant.',
  'كلمة المرور لحساب البريد فقط':
      'Mot de passe pour les comptes e-mail uniquement',
  'اتركه فارغاً إذا كنت تستخدم Google؛ سيظهر تأكيد Google.': 'Laissez ce champ vide si vous utilisez Google ; la confirmation Google apparaîtra.',
  'الحذف النهائي لا يمكن التراجع عنه. سيُطلب منك تأكيد هويتك ثم تُحذف بياناتك وحسابك نهائياً.': 'La suppression définitive est irréversible. Il vous sera demandé de confirmer votre identité, puis vos données et votre compte seront supprimés définitivement.',
  'تم حذف الحساب وتسجيل الخروج بنجاح.':
      'Votre compte a été supprimé et vous avez été déconnecté.',
  'غرف كرة الهدف': 'Salles de goalball',
  'لا توجد غرف كرة هدف حالياً.': 'Aucune salle de goalball pour le moment.',
  'حالة لاعبي كرة الهدف': 'État des joueurs de goalball',
  'حالة كرة الهدف. {players} {match}': 'État du goalball. {players} {match}',
  'اللاعبون: {players}': 'Joueurs : {players}',
  'لا يوجد لاعبون نشطون حالياً.': 'Aucun joueur actif pour le moment.',
  'لم تبدأ اللعبة بعد.': 'La partie n’a pas encore commencé.',
  'اللعبة جارية: {playerOne} {scoreOne}، {playerTwo} {scoreTwo}.':
      'Partie en cours : {playerOne} {scoreOne}, {playerTwo} {scoreTwo}.',
  'انتهت اللعبة: {playerOne} {scoreOne}، {playerTwo} {scoreTwo}.':
      'Partie terminée : {playerOne} {scoreOne}, {playerTwo} {scoreTwo}.',
  'اللعبة مستعدة لبدء مباراة جديدة.':
      'La partie est prête pour un nouveau match.',
  'إجراءات طاولة كرة الهدف': 'Actions de la table de goalball',
  'جعل الطاولة خاصة': 'Rendre la table privée',
  'جعل الطاولة عامة': 'Rendre la table publique',
  'أصبحت الطاولة خاصة.': 'La table est maintenant privée.',
  'أصبحت الطاولة عامة.': 'La table est maintenant publique.',
  'إضافة بوت': 'Ajouter un bot',
  'اختر مستوى البوت': 'Choisir le niveau du bot',
  'اختر عادي لبوت عشوائي أو صعب للبوت البطل.': 'Choisissez Normal pour un bot aléatoire ou Difficile pour le bot champion.',
  'عادي': 'Normal',
  'صعب': 'Difficile',
  'بوت، خصم آلي': 'Bot, adversaire IA',
  'طرد البوت': 'Expulser le bot',
  'حظر البوت من هذه الغرفة': 'Bannir le bot de cette table',
  'تمت إضافة البوت {name} إلى الغرفة.': 'Le bot {name} a rejoint la salle.',
  'تم طرد البوت {name} من الغرفة.': 'Le bot {name} a été expulsé de la salle.',
  'تم حظر البوت {name} من هذه الغرفة.':
      'Le bot {name} a été banni de cette table.',
  'عند وجود بوت، يجب أن يبقى لاعب بشري واحد نشط فقط قبل بدء المباراة.': 'Lorsqu’un bot est présent, un seul joueur humain doit rester actif avant le début du match.',
  'لا يمكن إضافة بوت أثناء المباراة.':
      'Impossible d’ajouter un bot pendant le match.',
  'يوجد بوت بالفعل في هذه الغرفة.': 'Un bot est déjà présent dans cette table.',
  'لا توجد بوتات متاحة لهذه الغرفة.':
      'Aucun bot n’est disponible pour cette table.',
  'تم فك حظر البوت {name} من هذه الغرفة.':
      'Le bot {name} a été débanni de cette table.',
  'استلم البوت الجهة الأولى بعد انقطاع اتصال اللاعب.':
      'Le bot a pris le premier côté après la perte de connexion du joueur.',
};

const frenchV2 = {
  'غرف كرة الهدف: {count}': 'Salles de goalball : {count}',
  'إنشاء غرفة دردشة': 'Créer une salle de discussion',
  'إنشاء غرفة كرة الهدف': 'Créer une salle de goalball',
  'تم حفظ تذكرتك بنجاح.': 'Votre ticket a été enregistré avec succès.',
  'انتهت جلسة تسجيل الدخول. سجّل الدخول ثم حاول مجدداً.':
      'Votre session a expiré. Connectez-vous puis réessayez.',
  'تعذر حفظ التذكرة حالياً. تحقق من اتصالك ثم حاول مجدداً.': 'Impossible d’enregistrer le ticket pour le moment. Vérifiez votre connexion puis réessayez.',
  'تعذر تحميل تذاكر الدعم. حاول مجدداً.':
      'Impossible de charger les tickets d’assistance. Réessayez.',
  'تفاصيل التذكرة': 'Détails du ticket',
  'تعذر تحميل تفاصيل التذكرة. حاول مجدداً.':
      'Impossible de charger les détails du ticket. Réessayez.',
  'التذكرة غير متاحة أو لا تملك صلاحية عرضها.':
      'Ce ticket est indisponible ou vous n’êtes pas autorisé à le consulter.',
  'الحالة': 'Statut',
  'تاريخ الإنشاء': 'Date de création',
  'آخر تحديث': 'Dernière mise à jour',
  'وصف التذكرة': 'Description du ticket',
  'تعذر الاتصال بخدمة الغرف حالياً. تحقق من اتصال الإنترنت ثم حاول مجدداً.': 'Impossible de se connecter au service des salles pour le moment. Vérifiez votre connexion Internet puis réessayez.',
  'بصفتك مالك الغرفة، ستنتقل الملكية تلقائياً إلى عضو متبقٍ. هل تريد المتابعة؟': 'En tant que propriétaire, la propriété sera automatiquement transférée à un membre restant. Voulez-vous continuer ?',
  'انتقلت ملكية الغرفة إليك.':
      'La propriété de la salle vous a été transférée.',
  'انتقلت ملكية الغرفة إلى {name}.':
      'La propriété de la salle a été transférée à {name}.',
  'إشعارات الهاتف': 'Notifications du téléphone',
  'يسمح بإظهار الرسائل الخاصة ودعوات الغرف في شريط إشعارات الهاتف حتى عند استخدام تطبيق آخر.': 'Permet d’afficher les messages privés et les invitations de salle dans la barre de notifications, même lors de l’utilisation d’une autre application.',
  'تم تفعيل إشعارات الهاتف.': 'Les notifications du téléphone sont activées.',
  'تم إيقاف إشعارات الهاتف.':
      'Les notifications du téléphone sont désactivées.',
  'لم يمنح النظام إذن الإشعارات.':
      'Le système n’a pas accordé l’autorisation de notifications.',
  '{name} غير متصل حالياً. يمكنك إرسال الرسالة وسيصله إشعار الهاتف إن كان مفعّلاً.': '{name} est actuellement hors ligne. Vous pouvez envoyer le message et la personne recevra une notification sur son téléphone si elle est activée.',
  'غرفة بكلمة مرور': 'Salle protégée par mot de passe',
  'اكتب رمز الغرفة': 'Saisissez le code de la salle',
  'دخول': 'Entrer',
  'الرمز غير صحيح. أعد المحاولة أو اطلب الرمز من مالك الغرفة.': 'Le code est incorrect. Réessayez ou demandez le code au propriétaire de la salle.',
  'الرمز غير صحيح. أعد المحاولة أو اطلب الرمز من مالك الغرفة. تبقت {count} محاولات.': 'Le code est incorrect. Réessayez ou demandez le code au propriétaire de la salle. Il reste {count} tentatives.',
  'بلغت الحد الأقصى: ثلاث محاولات خلال ثماني دقائق. انتظر ثم اطلب رمزاً صحيحاً من مالك الغرفة.': 'Vous avez atteint la limite : trois tentatives en huit minutes. Attendez, puis demandez le bon code au propriétaire de la salle.',
  'تعذر التحقق من رمز الغرفة حالياً. تحقق من اتصال الإنترنت ثم حاول مجدداً.': 'Impossible de vérifier le code de la salle pour le moment. Vérifiez votre connexion Internet puis réessayez.',
  'غرفة الصديق محمية بكلمة مرور. افتحها من قائمة الغرف وأدخل الرمز الذي شاركه المالك.': 'La salle de votre ami est protégée par mot de passe. Ouvrez-la dans la liste des salles et saisissez le code partagé par son propriétaire.',
  'الدعوة تخص غرفة محمية بكلمة مرور. افتحها من قائمة الغرف وأدخل الرمز الذي شاركه المالك.': 'Cette invitation concerne une salle protégée par mot de passe. Ouvrez-la dans la liste des salles et saisissez le code partagé par son propriétaire.',
  'خصوصية الغرفة': 'Confidentialité de la salle',
  'غرفة عامة': 'Salle publique',
  'استئذان': 'Demander à entrer',
  'كلمة مرور': 'Mot de passe',
  'اكتب كلمة مرور الغرفة': 'Saisissez un mot de passe pour la salle',
  'اكتب كلمة مرور من أربعة أحرف على الأقل.':
      'Saisissez un mot de passe d’au moins quatre caractères.',
  'إنشاء الغرفة': 'Créer la salle',
  'تعذر إنشاء الغرفة الخاصة بكلمة مرور.':
      'Impossible de créer la salle protégée par mot de passe.',
  'استجاب خادم الغرف ببيانات غير صالحة.':
      'Le serveur de salles a renvoyé des données non valides.',
  'اختر دخول الغرفة الخاصة': 'Choisissez l’accès à la salle privée',
  'حفظ': 'Enregistrer',
  'غرفة {room} خاصة بكلمة مرور. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'La salle {room} est protégée par mot de passe. Membres : {count}. Appuyez longuement pour afficher les membres.',
  'غرفة {room} خاصة بالاستئذان. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'La salle {room} est privée sur demande. Membres : {count}. Appuyez longuement pour afficher les membres.',
  'اختر نمط المباراة': 'Choisissez le mode de match',
  'خمس أهداف': 'Cinq buts',
  'أهداف حرة': 'Buts libres',
  'اختر مدة الأهداف الحرة': 'Choisissez la durée des buts libres',
  '{minutes} دقائق': '{minutes} minutes',
  'تعادل، أحسنت': 'Égalité — bien joué',
  '{playerOne} {scoreOne}، {playerTwo} {scoreTwo}، الدقائق المتبقية {minutes}.': '{playerOne} {scoreOne}, {playerTwo} {scoreTwo}, minutes restantes {minutes}.',
  '{playerOne} {scoreOne}، {playerTwo} {scoreTwo}.':
      '{playerOne} {scoreOne}, {playerTwo} {scoreTwo}.',
  'لا يوجد أصدقاء لدعوتهم حالياً.':
      'Il n’y a aucun ami à inviter pour le moment.',
  'اختر صديقاً لإرسال دعوة صالحة لمدة ثلاث دقائق.':
      'Choisissez un ami pour envoyer une invitation valable trois minutes.',
  'ستصل الدعوة إلى الرسائل وإشعار الهاتف إن كان مفعّلاً.': 'L’invitation apparaîtra dans les messages et comme notification téléphonique si elle est activée.',
  'لا توجد رسائل. اكتب أول رسالة الآن.':
      'Il n’y a aucun message. Écrivez le premier maintenant.',
};

const frenchV3 = {
  'فاقد الاتصال بالغرفة': 'Déconnecté de la salle',
  '{name} فقد الاتصال بالغرفة.': '{name} a perdu la connexion à la salle.',
  '{name} استعاد الاتصال بالغرفة.': '{name} a rétabli la connexion à la salle.',
  'استعدت الاتصال بالغرفة.': 'Vous avez rétabli la connexion à la salle.',
  // **وصيغة «أنا» من الفقد (ع١٧).** كان الملفّ يحمل «استعدت الاتصال» بلا
  // مقابلها في الفقد — فالمنصّة كانت تُعلن انقطاع **الآخرين** فقط، وصاحب
  // الحاجة (من انقطع عنه) لا يسمع كلمة. والنصّ بلا اسم يعني صاحبه.
  'فقدت الاتصال بالغرفة، تجري محاولة إعادة الاتصال.':
      'Vous avez perdu la connexion à la salle, tentative de reconnexion.',
  'هذا العضو في الغرفة بالفعل.': 'Ce membre est déjà dans la salle.',
  'المالك: {owner}.': 'Propriétaire : {owner}.',
  'كلمة مرور الغرفة من 1 إلى 16 حرفاً أو رقماً.': 'Le mot de passe de la salle doit comporter de 1 à 16 lettres ou chiffres.',
  'جارٍ التحقق من رمز الغرفة.': 'Vérification du code de la salle.',
  'جارٍ فتح الغرفة. انتظر لحظة.':
      'Ouverture de la salle. Veuillez patienter un instant.',
  'لعبة 99 جاهزة. انتظر بدء الجولة.':
      '99 est prêt. Attendez le début de la manche.',
  'تم إنشاء غرفة 99.': 'Salle de 99 créée.',
  'غرف 99': 'Salles de 99',
  'لا توجد غرف 99 حالياً.': 'Il n’y a aucune salle de 99 actuellement.',
  'غرف 99: {count}': 'Salles de 99 : {count}',
  'غرفة 99 {room}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Salle de 99 {room}. Membres : {count}. Appuyez longuement pour afficher les membres.',
  'غرفة 99 {room}': 'Salle de 99 {room}',
  'اضغط للعب البطاقة.': 'Appuyez pour jouer cette carte.',
  'انتظر دورك للعب البطاقة.': 'Attendez votre tour pour jouer une carte.',
  '{player} لعب {card}، المجموع الحالي {total}.':
      '{player} a joué {card}. Total actuel : {total}.',
  'حظ موفق في المرة القادمة': 'Bonne chance la prochaine fois.',
  'دورك.': 'À votre tour.',
  'دور {name}.': 'C’est au tour de {name}.',
  'المجموع الحالي {total}.': 'Total actuel : {total}.',
  'اختر كيفية اللعب': 'Choisissez comment la jouer',
  'يتطلب بدء لعبة 99 من لاعبين إلى ثمانية لاعبين نشطين.':
      'Le démarrage de 99 exige de deux à huit joueurs actifs.',
  'وضع الفرق يحتاج أربعة لاعبين نشطين وتحديد زميلك.':
      'Le mode équipes exige quatre joueurs actifs et un équipier choisi.',
  'اختر نقاط بداية من 1 إلى 30.': 'Choisissez des points de départ de 1 à 30.',
  'اختر نمط اللعب': 'Choisissez le mode de jeu',
  'فردي': 'Individuel',
  'فرق 2 ضد 2': 'Équipes : 2 contre 2',
  'اختر زميلك': 'Choisissez votre équipier',
  'نقاط البداية': 'Points de départ',
  'من 1 إلى 30': 'De 1 à 30',
  'كيفية لعب 99': 'Comment jouer à 99',
  'اختر بطاقة من بطاقاتك الثلاث عند دورك. الهدف هو بلوغ 33 أو 66 أو 99 بدقة من دون تجاوز 99. اسحب للأعلى لمعرفة الدور، ولليمين لمعرفة المجموع، ولليسار لمعرفة النتائج.': 'Choisissez une de vos trois cartes à votre tour. Atteignez exactement 33, 66 ou 99 sans dépasser 99. Balayez vers le haut pour le tour, à droite pour le total et à gauche pour les scores.',
  '{name} دخل إلى GamePlanet.': '{name} a rejoint GamePlanet.',
  '{name} خرج من GamePlanet.': '{name} a quitté GamePlanet.',
  'المستخدمون المتصلون': 'Utilisateurs en ligne',
  'البحث عن مستخدم': 'Rechercher un utilisateur',
  'اكتب الاسم الظاهر أو المعرّف': 'Saisissez le nom affiché ou l’identifiant',
  'بحث': 'Rechercher',
  'المستخدمون المتصلون: {count}': 'Utilisateurs en ligne : {count}',
  'لا يوجد مستخدمون متصلون مطابقون حالياً.':
      'Aucun utilisateur en ligne correspondant actuellement.',
  'تعذر تحميل المستخدمين المتصلين. حاول مرة أخرى.':
      'Impossible de charger les utilisateurs en ligne. Réessayez.',
  'جارٍ تحميل المستخدمين المتصلين.': 'Chargement des utilisateurs en ligne.',
  'في غرفة خاصة.': 'Dans une salle privée.',
  'متصل الآن.': 'En ligne maintenant.',
  'في الرئيسية.': 'Sur l’écran d’accueil.',
  'في دردشة صوتية.': 'Dans un chat vocal.',
  'تم فتح الباب. دخلت غرفة الصديق.':
      'La porte est ouverte. Vous êtes entré dans la salle de votre ami.',
  '{name}. {status}. اضغط لفتح الملف الشخصي، أو اضغط مطولاً للتتبع.': '{name}. {status}. Touchez pour ouvrir le profil, ou maintenez appuyé pour suivre.',
  'متصل الآن. {room}': 'En ligne maintenant. {room}',
  'في غرفة كرة الهدف.': 'Dans une salle de Goalball.',
  'في غرفة 99.': 'Dans une salle de 99.',
  'في غرفة دردشة.': 'Dans une salle de discussion.',
  'إضافة صديق': 'Ajouter un ami',
  'اكتب معرّف المستخدم أو اسمه الظاهر ثم اضغط بحث.':
      'Saisissez l’identifiant ou le nom affiché, puis choisissez Rechercher.',
  'اكتب حرفين على الأقل للبحث عن مستخدم.':
      'Saisissez au moins deux caractères pour rechercher un utilisateur.',
  'لا يوجد مستخدم مطابق للاسم أو المعرّف الذي أدخلته.':
      'Aucun utilisateur ne correspond au nom ou à l’identifiant saisi.',
  'اختر مستخدماً من النتائج لفتح ملفه الشخصي.':
      'Choisissez un utilisateur dans les résultats pour ouvrir son profil.',
  'تعذر البحث عن المستخدم حالياً. حاول مرة أخرى.':
      'Impossible de rechercher un utilisateur actuellement. Réessayez.',
  'فتح الملف الشخصي': 'Ouvrir le profil',
  '99 لعبة بطاقات صوتية. تختار بطاقة في دورك لتغيير المجموع المشترك. الهدف هو بلوغ 33 و66 و99 بدقة، وعدم تجاوز 99.': '99 est un jeu de cartes audio. À votre tour, choisissez une carte pour modifier le total commun. Atteignez exactement 33, 66 et 99 sans dépasser 99.',
  'يبدأ مالك الغرفة الجولة عند وجود لاعبين نشطين من اثنين إلى ثمانية. يحدد نقاط البداية من 1 إلى 30 وتطبق بالتساوي. عند وجود أربعة لاعبين يستطيع اختيار فردي أو فرق 2 ضد 2، وفي غير ذلك يكون اللعب فردياً.': 'Le propriétaire lance une manche avec deux à huit joueurs actifs. Il choisit les points de départ de 1 à 30 pour tous. À quatre joueurs, il peut choisir le jeu individuel ou deux équipes de deux ; dans les autres cas, le jeu est individuel.',
  'لكل لاعب ثلاث بطاقات خاصة به. بعد لعب بطاقة تصل بطاقة بديلة فوراً ليبقى في يده ثلاث بطاقات. إذا انتهت الحزمة يعاد خلط البطاقات تلقائياً. لا يرى اللاعب إلا بطاقاته، بينما يرى الجميع البطاقة التي لعبت والمجموع والدور.': 'Chaque joueur possède trois cartes privées. Une carte de remplacement arrive immédiatement après une carte jouée pour conserver trois cartes en main. Lorsque le paquet est fini, les cartes sont remélangées automatiquement. Un joueur ne voit que ses cartes ; tous voient la carte jouée, le total et le tour.',
  'بطاقات 3 إلى 8 تضيف قيمتها إلى المجموع. بطاقة 9 لا تغيّر المجموع. بطاقة King تضيف 10. لا توجد Queen في الحزمة؛ الحزمة 48 بطاقة فقط.': 'Les cartes 3 à 8 ajoutent leur valeur au total. La carte 9 ne change pas le total. King ajoute 10. Il n’y a aucune Queen dans le paquet : il contient seulement 48 cartes.',
  'Ace يضيف 1 أو 11 حسب اختيارك. بطاقة 10 تضيف 10 أو تطرح 10 حسب اختيارك. بطاقة 2 تضاعف المجموع عادة، لكنها تنصفه إذا كان زوجياً وأكبر من 49. بطاقة 4 تضيف 4 وتعكس اتجاه الدور. Jack يضيف 10 ويتخطى اللاعب التالي.': 'Ace ajoute 1 ou 11 selon votre choix. La carte 10 ajoute ou retire 10 selon votre choix. La carte 2 double normalement le total, mais le divise par deux s’il est pair et supérieur à 49. La carte 4 ajoute 4 et inverse le sens des tours. Jack ajoute 10 et passe le joueur suivant.',
  'الوصول الدقيق إلى 33 أو 66 يجعل الآخرين يخسرون نقطة واحدة. الوصول الدقيق إلى 99 يجعل الآخرين يخسرون نقطتين وتنتهي الجولة. تجاوز 33 أو 66 يخصم نقطة من اللاعب الذي تجاوز. تجاوز 99 يخصم نقطتين، أو ثلاث نقاط إذا كان التجاوز ببطاقة 2، ثم تنتهي الجولة.': 'Atteindre exactement 33 ou 66 fait perdre un point à tous les autres joueurs. Atteindre exactement 99 leur fait perdre deux points et termine la manche. Dépasser 33 ou 66 coûte un point au joueur concerné. Dépasser 99 coûte deux points, ou trois avec la carte 2, et termine la manche.',
  'توجد الفرق عند أربعة لاعبين فقط. يختار المالك زميله، ويشترك كل فريق في النقاط والخسارة. لا يأتي دوران متتاليان للفريق نفسه. عندما يلعب أحد أعضاء الفريق Jack، يتخطى المنافس التالي ويأتي الدور مباشرة إلى زميله.': 'Les équipes sont disponibles uniquement à quatre joueurs. Le propriétaire choisit son équipier et chaque équipe partage les points et les pertes. Une même équipe ne joue jamais deux tours consécutifs. Lorsqu’un membre joue Jack, l’adversaire suivant est passé et le tour revient directement à son équipier.',
  'تبدأ النقاط بالقيمة التي اختارها المالك. كل خسارة تنقص النقاط وفق القاعدة. عندما تصل نقاط لاعب أو فريق إلى صفر يخرج من المباراة. آخر لاعب أو فريق بقيت لديه نقاط هو الفائز.': 'Les points commencent à la valeur choisie par le propriétaire. Chaque perte diminue les points selon la règle. Un joueur ou une équipe quitte le match lorsque ses points atteignent zéro. Le dernier joueur ou la dernière équipe avec des points gagne.',
  'مع قارئ الشاشة اسحب بإصبعين إلى الأعلى لمعرفة الدور، وإلى اليمين لمعرفة المجموع، وإلى اليسار لمعرفة نتائج الجميع. من دون قارئ الشاشة استعمل السحبات نفسها بإصبع واحد. تعمل الإيماءات فوراً ولا تغيّر البطاقة أو الدور.': 'Avec un lecteur d’écran, balayez vers le haut avec deux doigts pour le tour, à droite pour le total et à gauche pour tous les scores. Sans lecteur d’écran, utilisez les mêmes gestes avec un doigt. Ces gestes sont immédiats et ne changent ni carte ni tour.',
  'يمكن للمالك إضافة بوت عادي أو صعب قبل الجولة. لا يضاف البوت نفسه مرتين إلى الغرفة. المتفرجون يشاهدون ويسمعون التطورات ولا تدخل نقاطهم أو بطاقاتهم في اللعب.': 'Avant la manche, le propriétaire peut ajouter un bot normal ou difficile. Le même bot ne peut pas être ajouté deux fois à une salle. Les spectateurs regardent et entendent la partie, mais leurs points et leurs cartes ne participent jamais.',
  'قبل بدء الجولة': 'Avant la manche',
  'اليد والدور': 'Main et tours',
  'البطاقات العادية': 'Cartes ordinaires',
  'البطاقات ذات الاختيار أو الأثر': 'Cartes à choix ou effet',
  '33 و66 و99 والعقوبات': '33, 66, 99 et pénalités',
  'الفِرق 2 ضد 2': 'Équipes 2 contre 2',
  'النقاط والفوز': 'Points et victoire',
  'الإيماءات والمعلومات': 'Gestes et informations',
  'البوتات والمتفرجون': 'Bots et spectateurs',
  'طاولة الدردشة': 'Table de discussion',
  'الدومينو': 'Dominos',
  'الشطرنج': 'Échecs',
  'لودو': 'Ludo',
};

const frenchV4 = {
  'تم إنشاء غرفة {name}.': 'Salle {name} créée.',
  'الدردشة': 'discussion',
  'اللعبة': 'jeu',
  'لا توجد غرف {name} حالياً.': 'Il n’y a actuellement aucune salle de {name}.',
  'غرف {name}: {count}': 'Salles de {name} : {count}',
  'غرفة {game} {room}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Salle {game} {room}. Membres : {count}. Appuyez longuement pour afficher les membres.',
  'غرفة {game} {room}': 'Salle {game} {room}',
  'إرسال رسالة': 'Envoyer un message',
  'اكتب رسالة': 'Écrire un message',
  'الحد الأقصى: 300 حرفاً.': 'Maximum : 300 caractères.',
  'إلغاء إرسال': 'Annuler l’envoi',
  'الرسائل السابقة': 'Messages précédents',
  'الرسائل السابقة ({count})': 'Messages précédents ({count})',
  'عدد الرسائل: {count}': 'Nombre de messages : {count}',
  'ترتيب الرسائل': 'Ordre des messages',
  'الأحدث أولاً': 'Les plus récents en premier',
  'الأقدم أولاً': 'Les plus anciens en premier',
  'لا توجد رسائل سابقة.': 'Aucun message précédent.',
  'حذف الرسائل': 'Supprimer les messages',
  'هل تريد حذف جميع الرسائل الخاصة مع {name}؟':
      'Supprimer tous les messages privés avec {name} ?',
  'حذف كل الرسائل': 'Supprimer tous les messages',
  'تم حذف جميع الرسائل الخاصة.': 'Tous les messages privés ont été supprimés.',
  'تعذر تحميل الرسائل السابقة.':
      'Impossible de charger les messages précédents.',
  'يجب تسجيل الدخول للمراسلة.': 'Connectez-vous pour envoyer des messages.',
  'أنت محظور شخصيًا من طرف {name}.':
      'Vous êtes bloqué personnellement par {name}.',
  'جارٍ البحث عن المستخدمين.': 'Recherche d’utilisateurs.',
  'اكتب حرفين على الأقل للبحث عن مستخدم.':
      'Saisissez au moins deux caractères pour rechercher un utilisateur.',
  'جارٍ تحميل رسائل الغرفة.': 'Chargement des messages de la salle.',
  'جارٍ تحميل الغرفة.': 'Chargement de la salle.',
  'لا يمكنك إرسال رسالة لأن مالك الغرفة عطّل الدردشة الكتابية عنك.': 'Vous ne pouvez pas envoyer de message, car le propriétaire de la salle a désactivé le chat écrit pour vous.',
  'جارٍ تحميل قائمة الأصدقاء.': 'Chargement de la liste d’amis.',
  'جارٍ تحميل الأصدقاء المتصلين.': 'Chargement des amis en ligne.',
  'جارٍ التحقق من الاتصال.': 'Vérification de la connexion.',
  'جارٍ حذف الحساب.': 'Suppression du compte.',
  'تفضل. تم فتح الباب. دخلت الغرفة {room}.':
      'Bienvenue. La porte est ouverte. Vous êtes entré dans {room}.',
  'كلمة المرور خاطئة. أعد المحاولة.': 'Mot de passe incorrect. Réessayez.',
  'كلمة المرور خاطئة. لديك {count} محاولات متبقية خلال ثماني دقائق.': 'Mot de passe incorrect. Il vous reste {count} tentatives pendant huit minutes.',
  'تم تفعيل إشعارات الهاتف وتسجيل هذا الجهاز.': 'Les notifications du téléphone sont activées et cet appareil est enregistré.',
  'تم إيقاف إشعارات الهاتف.':
      'Les notifications du téléphone sont désactivées.',
  'إذن إشعارات Android غير مفعّل. فعّل الإشعارات من إعدادات النظام ثم أعد المحاولة.': 'L’autorisation des notifications Android n’est pas activée. Activez les notifications dans les réglages du système, puis réessayez.',
  'تعذر الحصول على رمز إشعارات هذا الجهاز. تحقق من إعداد Firebase ثم أعد المحاولة.': 'Impossible d’obtenir le jeton de notification de cet appareil. Vérifiez la configuration Firebase, puis réessayez.',
  'انتهت جلسة الدخول. سجّل الدخول مجدداً ثم فعّل الإشعارات.': 'Votre session a expiré. Connectez-vous à nouveau, puis activez les notifications.',
  'تم تفعيل إذن Android، لكن تعذر تسجيل الجهاز بالخادم. تحقق من نشر Worker وإعدادات Firebase ثم أعد المحاولة.': 'L’autorisation Android est activée, mais l’appareil n’a pas pu être enregistré auprès du serveur. Vérifiez le déploiement du Worker et la configuration Firebase, puis réessayez.',

  'الخادم تحت الصيانة. يرجى الخروج من التطبيق والمحاولة بعد اكتمال التحديث.': 'GamePlanet est en maintenance. Veuillez quitter l’application et réessayer après la fin de la mise à jour.',
  'يوجد تحديث جديد. حدّث التطبيق إلى آخر إصدار لاستخدام GamePlanet.': 'Une nouvelle mise à jour est disponible. Mettez à jour vers la dernière version pour utiliser GamePlanet.',
  'سيعود GamePlanet بعد اكتمال الصيانة.':
      'GamePlanet sera de nouveau disponible après la maintenance.',
  'فتح صفحة التحديث': 'Ouvrir la page de mise à jour',
  'جارٍ التحقق من حالة الخادم.': 'Vérification de l’état du serveur.',
  'تعذر الاتصال بالخادم حاليًا. يرجى المحاولة مرة أخرى.':
      'Le serveur est actuellement indisponible. Réessayez plus tard.',
  'GamePlanet تحت الصيانة': 'GamePlanet est en maintenance',
  'تحديث التطبيق مطلوب': 'Mise à jour de l’application requise',
  'سيتم إعادة تشغيل خادم GamePlanet. يرجى الخروج من التطبيق الآن.': 'Le serveur GamePlanet va redémarrer. Veuillez quitter l’application maintenant.',
  'يوجد تحديث إجباري. حدّث التطبيق إلى آخر إصدار لاستخدام GamePlanet.': 'Une mise à jour obligatoire est disponible. Mettez à jour vers la dernière version pour utiliser GamePlanet.',
  'جارٍ تحميل ملف الصديق.': 'Chargement du profil de l’ami.',
  'جارٍ تحميل الرسائل السابقة.': 'Chargement des messages précédents.',
  'تحديث داخلي متاح': 'Mise à jour interne disponible',
  'توجد أصوات أو ملفات جديدة. اضغط تحديث الآن لتنزيلها، ثم أغلق التطبيق وأعد فتحه لتطبيق التغييرات. الإصدار: {version}.': 'De nouveaux sons ou fichiers sont disponibles. Appuyez sur Mettre à jour pour les télécharger, puis fermez et rouvrez l’application pour appliquer les changements. Version : {version}.',
  'لاحقًا': 'Plus tard',
  'تحديث الآن': 'Mettre à jour',
  'اكتمل التحديث الداخلي': 'Mise à jour interne terminée',
  'تم تنزيل التحديث الداخلي بنجاح. أغلق التطبيق وأعد فتحه لتطبيق الأصوات والملفات الجديدة.': 'La mise à jour interne a été téléchargée. Fermez et rouvrez l’application pour appliquer les nouveaux sons et fichiers.',
  'إغلاق التطبيق': 'Fermer l’application',
  'تعذر تنزيل التحديث الداخلي. ستبقى النسخة الحالية فعالة.': 'La mise à jour interne n’a pas pu être téléchargée. La version actuelle reste active.',
  'رفض دعوة الغرفة': 'Refuser l’invitation à la salle',
  'استبدال': 'Remplacer',
  'استبدال اللاعب': 'Remplacer le joueur',
  'اختر العضو البديل': 'Choisir le membre remplaçant',
  'لا يوجد عضو مؤهل للاستبدال.':
      'Aucun membre admissible n’est disponible pour le remplacement.',
  'تم إرسال طلب استبدال اللاعب إلى الخادم.':
      'La demande de remplacement a été envoyée au serveur.',
  'لا توجد مباراة قابلة للاستبدال.': 'Aucune partie ne peut être remplacée.',
  'لا يمكن تنفيذ الاستبدال الآن.':
      'Le remplacement ne peut pas être effectué maintenant.',
  'تم استبدال اللاعب {outgoing} بالعضو {incoming}.':
      '{outgoing} a été remplacé par {incoming}.',
  'لا يمكن الاستبدال أثناء تنفيذ حركة أو مؤثر حالي.': 'Le remplacement est indisponible pendant une action ou un effet en cours.',
  'العضو البديل غير مؤهل أو أصبح متفرجًا.':
      'Le membre remplaçant n’est pas admissible ou est devenu spectateur.',
  'يجب أن يكون العضو البديل متصلًا حاليًا.':
      'Le membre remplaçant doit être connecté.',
  'تعذر حفظ الغرفة في قاعدة البيانات. حاول مرة أخرى.':
      'Impossible d’enregistrer la salle dans la base de données. Réessayez.',
  'تعذر الاتصال بقاعدة البيانات. تحقق من إعداد Firebase ثم أعد المحاولة.': 'Base de données indisponible. Vérifiez la configuration Firebase et réessayez.',
  'قاعدة البيانات غير متاحة': 'Base de données indisponible',
};

const frenchAdmin = {
  'مركز المستخدمين': 'Centre des utilisateurs',
  'البحث عن حسابات المستخدمين وإدارة الحظر.':
      'Rechercher des comptes utilisateurs et gérer les bannissements.',
  'تم حظر المستخدم بنجاح': 'Utilisateur banni avec succès',
  'حدث خطأ في تحميل المستخدمين.': 'Erreur de chargement des utilisateurs.',
  'لا يوجد مستخدمون حالياً.': 'Aucun utilisateur trouvé.',
  'حظر الحساب': 'Bannir',
  'قائمة المستخدمين المحظورين': 'Liste des utilisateurs bannis',
  'تم فك الحظر بنجاح': 'Bannissement levé avec succès',
  'حُظر الحساب فقط — لا بصمة مسجَّلة لهذا الجهاز بعد، فيمكنه الدخول بحساب جديد من الجهاز نفسه.': 'Compte banni uniquement — aucune empreinte d’appareil n’est encore enregistrée, il peut donc se reconnecter avec un nouveau compte depuis le même appareil.',
  'أُلغي حظر الحساب، لكن تعذّر رفع الحظر عن الجهاز — قد يبقى محجوباً عند فتح التطبيق.': 'Compte rétabli, mais le bannissement de l’appareil n’a pas pu être levé — l’appareil peut rester bloqué à l’ouverture de l’application.',
  'لا يوجد مستخدمون محظورون حالياً.': 'Aucun utilisateur banni pour le moment.',
  'إلغاء حظر المستخدم': 'Débannir l’utilisateur',
  'لوحة الإدارة': 'Tableau de bord administrateur',
  'مركز الصيانة والتحديثات': 'Centre de maintenance et de mise à jour',
  'التحكم في وضع الصيانة وإجبار اللاعبين على التحديث.': 'Contrôler le mode de maintenance et forcer les mises à jour des joueurs.',
  'تم حفظ إعدادات الصيانة والتحديثات بنجاح': 'Configuration de la maintenance et des mises à jour enregistrée avec succès',
  'وضع الصيانة (طرد الجميع ومنع الدخول)':
      'Mode de maintenance (Expulser tout le monde et empêcher l\'entrée)',
  'تفعيل هذا الخيار سيمنع الجميع من دخول التطبيق فوراً': 'L\'activation de cette option empêchera tout le monde d\'entrer immédiatement',
  'رسالة الصيانة التي ستظهر للاعبين':
      'Message de maintenance à afficher aux joueurs',
  'إعدادات التحديث الإجباري': 'Paramètres de mise à jour obligatoire',
  'أقل إصدار مسموح به (مثال: 1.0.0)':
      'Version minimale prise en charge (par ex. 1.0.0)',
  'أي شخص لديه إصدار أقل من هذا سيُجبر على التحديث ولن يدخل.': 'Toute personne possédant une version inférieure à celle-ci sera contrainte de mettre à jour.',
  'أحدث إصدار (مثال: 1.0.1)': 'Dernière version (par ex. 1.0.1)',
  'رابط التحديث (المتجر أو الموقع)':
      'URL de mise à jour (Boutique ou Site Web)',
  'رسالة التحديث الإجباري': 'Message de mise à jour obligatoire',
  'حفظ وتطبيق التغييرات فوراً':
      'Enregistrer et appliquer les modifications immédiatement',
  'ترقية لمدير': 'Promouvoir administrateur',
  // مفتاح الاستدعاء في الكود بلا مسافة قبل علامة التعجب، لذا يُسجَّل هنا بنفس
  // الصيغة. النسخة ذات المسافة (وفق قواعد الطباعة الفرنسية) تُبقى للتوافق الخلفي.
  'تم تعيين المستخدم كمدير بنجاح!':
      'Utilisateur promu administrateur avec succès !',
  'حذف التذكرة': 'Supprimer le ticket',
  'هل أنت متأكد من رغبتك في حذف هذه التذكرة؟':
      'Êtes-vous sûr de vouloir supprimer ce ticket ?',
  'تم حذف التذكرة بنجاح': 'Ticket supprimé avec succès',
  'تعذر حذف التذكرة. حاول مرة أخرى.':
      'Impossible de supprimer le ticket. Veuillez réessayer.',
};

const frenchV5 = {
  'مركز الإدارة': 'Centre d\'administration',
  'مركز التذاكر': 'Centre des tickets',
  'مركز الصيانة': 'Centre de maintenance',
  'تأكيد فك الحظر': 'Confirmer le débannissement',
  'تأكيد حظر المستخدم': 'Confirmer le bannissement de l\'utilisateur',
  'هل تريد بالتأكيد فك الحظر عن {name}؟':
      'Êtes-vous sûr de vouloir débannir {name} ?',
  'هل تريد حظر {name} ومنعه من تسجيل الدخول؟':
      'Voulez-vous bannir {name} et l\'empêcher de se connecter ?',
  'فشلت العملية': 'L\'opération a échoué',
  'إلغاء صفة المدير': 'Révoquer le statut d\'administrateur',
  'تأكيد تعيين كمدير': 'Confirmer la nomination comme administrateur',
  'هل تريد بالتأكيد إلغاء صلاحيات الإدارة عن {name}؟': 'Êtes-vous sûr de vouloir révoquer les privilèges d\'administrateur de {name} ?',
  'هل تريد بالتأكيد تعيين {name} كمدير للمنصة؟ سيمتلك صلاحيات الإدارة الكاملة في التطبيق.': 'Êtes-vous sûr de vouloir nommer {name} comme administrateur de la plateforme ? Il aura tous les privilèges d\'administration dans l\'application.',
  'إلغاء الإدارة': 'Révoquer admin',
  'تعيين كمدير': 'Nommer administrateur',
  'تم إلغاء صلاحيات الإدارة بنجاح':
      'Privilèges d\'administrateur révoqués avec succès',
  'تم تعيين المستخدم كمدير بنجاح':
      'Utilisateur nommé administrateur avec succès',
  'غير متوفر': 'Indisponible',
  'غير محددة': 'Non spécifié',
  'النبذة التعريفية': 'Biographie',
  'لا توجد نبذة': 'Aucune biographie',
  'تاريخ التسجيل': 'Date d\'inscription',
  'الرتبة': 'Rôle',
  'مشرف نظام': 'Administrateur système',
  'مستخدم عادي': 'Utilisateur standard',
  'ابحث بالاسم، المعرّف (@handle)، أو البريد...':
      'Rechercher par nom, identifiant (@handle) ou e-mail...',
  'تعذر تحميل المستخدمين': 'Impossible de charger les utilisateurs',
  'إجمالي المستخدمين': 'Total des utilisateurs',
  'نتائج البحث': 'Résultats de recherche',
  'لا يوجد مستخدمون مسجلون حالياً.':
      'Aucun utilisateur enregistré pour le moment.',
  'لا توجد نتائج مطابقة لبحثك.':
      'Aucun résultat ne correspond à votre recherche.',
  'مشرف': 'Admin',
  'محظور': 'Banni',
  'الكل': 'Tous',
  'ابحث في عنوان التذكرة أو بريد المستخدم...':
      'Rechercher dans le sujet ou l\'e-mail de l\'utilisateur...',
  'تعذر تحميل التذاكر': 'Impossible de charger les tickets',
  'لا توجد تذاكر تطابق الفلتر المحدد.':
      'Aucun ticket ne correspond au filtre sélectionné.',
  'لا توجد أي تذاكر دعم حتى الآن.': 'Aucun ticket de support pour le moment.',
  'تم الرد': 'Répondu',
  'لوحة الإدارة - Super Admin': 'Tableau de bord - Super Admin',
  'إدارة استفسارات المستخدمين ومشاكلهم والرد عليها.':
      'Gérer et répondre aux demandes et problèmes des utilisateurs.',
  'تفعيل هذا الخيار سيمنع جميع اللاعبين من دخول التطبيق فوراً': 'L\'activation de cette option empêchera immédiatement tous les joueurs d\'accéder à l\'application',
  'النظام يخضع للصيانة الدورية، سنعود قريباً...': 'Le système fait l\'objet d\'une maintenance périodique, nous serons bientôt de retour...',
  'إعدادات التحديث الإجباري والتوافق':
      'Paramètres de mise à jour obligatoire et de compatibilité',
  'أقل إصدار مسموح به (مثال: 1.10.17)':
      'Version minimale autorisée (ex. 1.10.17)',
  'أي إصدار أقل من هذا سيُجبر على التحديث ولن يدخل التطبيق.': 'Toute version inférieure sera contrainte de mettre à jour et ne pourra pas accéder à l\'application.',
  'أحدث إصدار (مثال: 1.10.18)': 'Dernière version (ex. 1.10.18)',
  'رابط التحديث (المتجر أو الموقع الرسمي)':
      'Lien de mise à jour (Boutique ou site officiel)',
  'رسالة التحديث التي تظهر للمستخدمين':
      'Message de mise à jour affiché aux utilisateurs',
  'جار الحفظ والتطبيق...': 'Enregistrement et application en cours...',
  'حدث خطأ في تحميل التذاكر.':
      'Une erreur est survenue lors du chargement des tickets.',
  'لا توجد تذاكر حالياً.': 'Aucun ticket pour le moment.',
  'تم الحل': 'Résolu',
  'الموضوع': 'Sujet',
  'الوصف': 'Description',
  'رد الإدارة': 'Réponse de l\'administration',
  'إرسال الرد وإغلاق التذكرة': 'Envoyer la réponse et fermer le ticket',
  'تم حفظ الرد وتحديث حالة التذكرة بنجاح':
      'Réponse enregistrée et statut du ticket mis à jour avec succès',
  'تعذر حفظ التغييرات': 'Impossible d\'enregistrer les modifications',
  'إدارة التذكرة': 'Gérer le ticket',
  'وصف التذكرة المرسل من المستخدم:':
      'Description du ticket soumise par l\'utilisateur :',
  'رد الإدارة:': 'Réponse de l\'administration :',
  'اكتب رد الإدارة الذي سيظهر للمستخدم هنا...': 'Rédigez ici la réponse de l\'administration qui apparaîtra à l\'utilisateur...',
  'تحديث حالة التذكرة:': 'Mettre à jour le statut du ticket :',
  'جار الحفظ...': 'Enregistrement...',
  'حفظ الرد وتحديث الحالة': 'Enregistrer la réponse et mettre à jour le statut',
  'جهازك محظور': 'Votre appareil est banni',
  'تم حظر هذا الجهاز من استخدام التطبيق لانتهاك الشروط. لا يمكنك الدخول للتطبيق.': 'Cet appareil a été banni de l\'application pour non-respect des conditions. Vous ne pouvez pas accéder à l\'application.',
  'خروج من التطبيق': 'Quitter l\'application',
  'افتح غرفة من القائمة لعرض رسائلها هنا.':
      'Ouvrez un salon dans la liste pour voir ses messages ici.',
  'تعذر تحميل الغرفة النشطة. تحقق من الاتصال ثم حاول مرة أخرى.': 'Impossible de charger le salon actif. Vérifiez la connexion puis réessayez.',
  'اضغط لقبول الدعوة أو استخدم زر الرفض.':
      'Appuyez pour accepter l\'invitation ou utilisez le bouton de refus.',
  'اكتب رمز الغرفة أولاً.': 'Entrez d\'abord le code du salon.',
  'بلغت الحد الأقصى: ثلاث محاولات خلال ثماني دقائق. انتظر ثم حاول لاحقاً.': 'Limite maximale atteinte : 3 tentatives en 8 minutes. Veuillez patienter et réessayer plus tard.',
  'الغرفة مزدحمة بمحاولات كثيرة الآن. انتظر دقيقتين ثم أعد المحاولة.': 'Cette salle a trop de tentatives en ce moment. Attendez deux minutes, puis réessayez.',
  'الغرفة متاحة للأصدقاء فقط وفق إعدادات خصوصية المالك.': 'Le salon est réservé aux amis selon les paramètres de confidentialité du propriétaire.',
  'تعذر التحقق من رمز الغرفة حالياً. تحقق من الإنترنت ثم حاول مجدداً.': 'Impossible de vérifier le code du salon actuellement. Vérifiez votre connexion Internet puis réessayez.',
  'تعذر التحقق من رمز الغرفة. حاول مرة أخرى.':
      'Impossible de vérifier le code du salon. Veuillez réessayer.',
  'المحاولات المتبقية: {count}': 'Tentatives restantes : {count}',
  'جارٍ التحقق': 'Vérification...',
  'تم إيقاف اللعبة مؤقتاً.': 'La partie a été mise en pause.',
  'تم استئناف تشغيل اللعبة.': 'La partie a repris.',
  'النتيجة النهائية': 'Score final',
  'جارٍ الاتصال بالدردشة الصوتية. انتظر لحظة.':
      'Connexion au chat vocal en cours. Veuillez patienter.',
  'صد في اتجاه غير صحيح.': 'Bloqué dans la mauvaise direction.',
  'تعذر الاتصال بخادم اللعبة، جارٍ المحاولة...':
      'Impossible de se connecter au serveur de jeu, nouvelle tentative...',
  'إنهاء المباراة الحالية بالكامل': 'Terminer complètement la partie en cours',
  'تم إيقاف اللعبة مؤقتاً. يمكنكم التحدث مع بقاء النتيجة.': 'La partie est en pause. Vous pouvez parler pendant que les scores restent conservés.',
  'تعذر تحميل بيانات الغرفة. حاول مرة أخرى.':
      'Impossible de charger les données du salon. Veuillez réessayer.',
  'متصل بالغرفة': 'Connecté au salon',
  'تم فتح الباب.': 'La porte a été ouverte.',
  'تعذر فتح الباب. حاول مرة أخرى.':
      'Impossible d\'ouvrir la porte. Veuillez réessayer.',
  '(المباراة متوقفة مؤقتاً)': '(Partie en pause)',
  'تم إلغاء طلب الإشعارات السابق.':
      'La demande de notification précédente a été annulée.',
  'تم حفظ التذكرة، لكن تعذر إرسالها بالبريد. حاول لاحقًا.': 'Ticket enregistré, mais impossible de l\'envoyer par e-mail. Réessayez plus tard.',
  'بين حرف و80 حرفاً.': 'Entre 1 et 80 caractères.',
  'العنوان من حرف إلى 80 حرفاً.':
      'Le sujet doit comporter entre 1 et 80 caractères.',
  'بين 10 و1500 حرف.': 'Entre 10 et 1500 caractères.',
  'الوصف يجب أن يكون بين 10 و1500 حرف.':
      'La description doit comporter entre 10 et 1500 caractères.',
  'حذف هذه التذكرة': 'Supprimer ce ticket',
  'إبلاغ عن مستخدم': 'Signaler un utilisateur',
  'مشكلة في الحساب': 'Problème de compte',
  'انتهت الجلسة': 'Session expirée',
  'فشلت العملية، الرجاء المحاولة لاحقاً':
      'L\'opération a échoué, veuillez réessayer plus tard',
  'تم رفض الدعوة.': 'Invitation refusée.',
  'أنت موجود بالفعل في هذه الغرفة.': 'Vous êtes déjà dans ce salon.',
  'الغرفة عامة ويمكنك الانضمام إليها مباشرة.':
      'Le salon est public et vous pouvez le rejoindre directement.',
  'هذه الغرفة تحتاج إلى دق الباب.': 'Ce salon nécessite de frapper à la porte.',
  'هذه الغرفة تحتاج إلى رمز.': 'Ce salon nécessite un code d\'accès.',
  'غرفة كرة الهدف {room}': 'Salon de Goalball {room}',
  'اختر قيمة البطاقة أولاً.': 'Choisissez d\'abord la valeur de la carte.',
  'هذه البطاقة لم تعد في يدك.': 'Cette carte n\'est plus dans votre main.',
  'لا يوجد بوت متاح بهذه المواصفات.':
      'Aucun bot disponible avec ces spécifications.',
  'تشغيل اللعبة': 'Reprendre le jeu',
  'إيقاف اللعبة مؤقتاً': 'Mettre le jeu en pause',
  'استئناف المباراة من نفس النتيجة': 'Reprendre la partie avec le score actuel',
  'إيقاف مؤقت للحديث مع الحفاظ على النتيجة':
      'Pause pour discuter tout en préservant le score',
  'الخدمات السحابية غير متاحة في هذه المنصة. البيانات المعروضة محلية وقد لا تحفظ.': 'Les services cloud ne sont pas disponibles sur cette plateforme. Les données affichées sont locales et peuvent ne pas être enregistrées.',
  'تعذر الاتصال بالخدمات السحابية. البيانات المعروضة قد لا تكون متزامنة.': 'Impossible de se connecter aux services cloud. Les données affichées peuvent ne pas être synchronisées.',
  'وضع محلي: الخدمات السحابية غير متاحة على هذه المنصة.': 'Mode local : Les services cloud ne sont pas disponibles sur cette plateforme.',
  'الخدمات السحابية غير متاحة الآن؛ قد لا تتزامن التغييرات.': 'Les services cloud sont actuellement indisponibles ; les modifications peuvent ne pas être synchronisées.',
  'لا يوجد مستخدم مطابق للاسم أو المعرّف الذي أدخلته.':
      'Aucun utilisateur ne correspond au nom ou à l\'identifiant saisi.',
  'اختر مستخدماً من النتائج لفتح ملفه الشخصي.':
      'Sélectionnez un utilisateur dans les résultats pour ouvrir son profil.',
  'اكتب حرفين على الأقل للبحث عن مستخدم.':
      'Saisissez au moins 2 caractères pour rechercher un utilisateur.',
  'جارٍ فتح ملف {name} الشخصي.': 'Ouverture du profil de {name}.',
  'تعذر البحث عن المستخدم حالياً. حاول مرة أخرى.': 'Impossible de rechercher l\'utilisateur pour le moment. Veuillez réessayer.',
  'مالك الغرفة': 'Propriétaire du salon',
  'اقتراح': 'Suggestion',
  'مشكلة في التطبيق': 'Problème d\'application',
  'GamePlanet تحت الصيانة': 'GamePlanet en maintenance',
  'تحديث التطبيق مطلوب': 'Mise à jour de l\'application requise',
  'قاعدة البيانات غير متاحة': 'Base de données indisponible',
  'مرحباً بكم في GamePlanet': 'Bienvenue sur GamePlanet',
  'تم انتهاء صلاحية الدعوة.': 'L\'invitation a expiré.',
  'عام': 'Général',
  'سياسة': 'Politique',
  'إسلام': 'Islam',
  'علوم': 'Science',
  'لغات': 'Langues',
  'اجتماعي': 'Social',
  'نفسي': 'Psychologie',
  'اختيار نوع الغرفة.': 'Choisir le type de salon.',
  'اسم الغرفة.': 'Nom du salon.',
  'خاص': 'Privé',
  'موضوع خاص': 'Sujet personnalisé',
  'اكتب موضوعك': 'Entrez votre sujet',
  'هيا إلى الغرفة': 'Aller au salon',
  'غرفة 99 {room}': 'Salon 99 {room}',
  'غرفة {game} {room}': 'Salon {game} {room}',
  'غرفة {room}': 'Salon {room}',
  'لا يمكن الاستبدال أثناء تنفيذ حركة أو مؤثر حالي.': 'Le remplacement ne peut pas être effectué pendant un mouvement ou effet en cours.',
  'يجب أن يكون العضو البديل متصلًا حاليًا.':
      'Le membre remplaçant doit être actuellement connecté.',
  'العضو البديل غير مؤهل أو أصبح متفرجًا.':
      'Le membre remplaçant n\'est pas éligible ou est devenu spectateur.',
  'لا توجد مباراة قابلة للاستبدال.':
      'Aucune partie disponible pour un remplacement.',
  'يتطلب بدء لعبة 99 من لاعبين إلى ثمانية لاعبين نشطين.':
      'Le démarrage d\'une partie de 99 nécessite de 2 à 8 joueurs actifs.',
  'وضع الفرق يحتاج أربعة لاعبين نشطين وتحديد زميلك.': 'Le mode par équipe nécessite 4 joueurs actifs et la désignation de votre partenaire.',
  'اختر نقاط بداية من 1 إلى 30.':
      'Choisissez des points de départ entre 1 et 30.',
  'لا يمكن إضافة بوت أثناء المباراة.':
      'Impossible d\'ajouter un bot pendant la partie.',
  'عند وجود بوت، يجب أن يبقى لاعب بشري واحد نشط فقط قبل بدء المباراة.': 'En présence d\'un bot, un seul joueur humain actif doit rester avant de démarrer la partie.',
  'يوجد بوت بالفعل في هذه الغرفة.': 'Un bot est déjà présent dans ce salon.',
  'لا توجد بوتات متاحة لهذه الغرفة.': 'Aucun bot disponible pour ce salon.',
  'تعادل، أحسنت': 'Égalité, bien joué',
  'مبروك الفوز': 'Félicitations pour la victoire',
  'حظ موفق في المرة القادمة': 'Bonne chance la prochaine fois',
  'لا يمكنك إلغاء وضع المتفرج لأن مالك الغرفة فعّله لك.': 'Vous ne pouvez pas désactiver le mode spectateur car le propriétaire du salon l\'a activé pour vous.',
  'هذه الواجهة ضمن مسار البناء الحالي. ستُستبدل بالوظيفة الكاملة في المرحلة التالية.': 'Cette interface est en cours de développement. Elle sera remplacée par la fonctionnalité complète à la prochaine étape.',
};

const frenchDialogs = {
  'هل تريد تسجيل الخروج؟': 'Voulez-vous vous déconnecter ?',
  'هل تريد إلغاء طلب الصداقة؟': 'Voulez-vous annuler la demande d’ami ?',
  'هل تريد إزالة {name} من قائمة الأصدقاء؟':
      'Voulez-vous retirer {name} de votre liste d’amis ?',
  'هل تريد إرسال طلب صداقة إلى {name}؟':
      'Voulez-vous envoyer une demande d’ami à {name} ?',
  'هل تريد فك الحظر عن {name}؟': 'Voulez-vous débloquer {name} ?',
  'هل تريد قبول طلب الصداقة من {name}؟':
      'Voulez-vous accepter la demande d’ami de {name} ?',
  'هل تريد رفض طلب الصداقة من {name}؟':
      'Voulez-vous refuser la demande d’ami de {name} ?',
  'هل تريد رفض دعوة الغرفة؟': 'Voulez-vous refuser l’invitation à la salle ?',
  'هل تريد طرد {name} من الغرفة؟': 'Voulez-vous expulser {name} de la salle ?',
  'هل تريد حظر {name} من الغرفة؟': 'Voulez-vous bannir {name} de la salle ?',
  'هل تريد تعيين {name} مالكاً للغرفة؟':
      'Voulez-vous transférer la propriété de la salle à {name} ?',
  'هل تريد تعيين {name} كمدير للمنصة؟':
      'Voulez-vous nommer {name} administrateur de la plateforme ?',
  'اضغط للقبول.': 'Appuyez pour accepter.',
  'هل تريد حذف حسابك نهائياً؟':
      'Voulez-vous supprimer définitivement votre compte ?',
  'هل تريد دق باب الغرفة {room}؟': 'Voulez-vous frapper à la porte de {room} ?',
  'هل تريد فتح الباب لـ {name}؟': 'Voulez-vous ouvrir la porte à {name} ?',
  'هل أنت متأكد من رغبتك في حذف هذه التذكرة؟':
      'Êtes-vous sûr de vouloir supprimer ce ticket ?',
  'هل تريد إلغاء صلاحية هذا الجهاز من الدخول كمدير؟':
      'Voulez-vous révoquer l’accès administrateur de cet appareil ?',
};

const frenchVoiceMessages = {
  'الرسائل القديمة': 'Anciens messages',
  'الرسائل القديمة ({count})': 'Anciens messages ({count})',
  'الرسائل الكتابية': 'Messages écrits',
  'الرسائل الصوتية': 'Messages vocaux',
  'عدد الرسائل الكتابية: {count}': 'Nombre de messages écrits : {count}',
  'عدد الرسائل الصوتية: {count}': 'Nombre de messages vocaux : {count}',
  'لا توجد رسائل كتابية.': 'Aucun message écrit.',
  'لا توجد رسائل صوتية.': 'Aucun message vocal.',
  'تسجيل رسالة صوتية، اضغط مطولاً للتسجيل ثم أفلت للإرسال': 'Enregistrer un message vocal, appuyez longuement pour enregistrer puis relâchez pour envoyer',
  'تم إلغاء التسجيل لأن المدة قصيرة جداً.':
      'Enregistrement annulé car trop court.',
  'رسالة صوتية من {name}، المدة: {duration}، {status}، اضغط للاستماع': 'Message vocal de {name}, durée : {duration}, {status}, appuyez pour écouter',
  'غير مشغلة': 'Non écouté',
  'تم الاستماع': 'Écouté',
  'جارٍ تشغيل الرسالة الصوتية...': 'Lecture du message vocal...',
  'إيقاف مؤقت للرسالة الصوتية': 'Mettre en pause le message vocal',
  'تشغيل الرسالة الصوتية': 'Lire le message vocal',
  'حذف كل الرسائل الكتابية': 'Supprimer tous les messages écrits',
  'حذف كل الرسائل الصوتية': 'Supprimer tous les messages vocaux',
  'هل تريد حذف جميع الرسائل الكتابية مع {name}؟':
      'Voulez-vous supprimer tous les messages écrits avec {name} ?',
  'هل تريد حذف جميع الرسائل الصوتية مع {name}؟':
      'Voulez-vous supprimer tous les messages vocaux avec {name} ?',
  'تم حذف جميع الرسائل الكتابية.':
      'Tous les messages écrits ont été supprimés.',
  'تم حذف جميع الرسائل الصوتية.': 'Tous les messages vocaux ont été supprimés.',
  'رسالة صوتية': 'Message vocal',
  '🎤 رسالة صوتية': '🎤 Message vocal',
  'آخر رسالة صوتية': 'Dernier message vocal',
  'استمع إلى آخر رسالة صوتية': 'Écouter le dernier message vocal',
  'تم الإرسال': 'Envoyé',
  'تم التسليم': 'Distribué',
  'تمت القراءة': 'Lu',
  'تم الاستماع إليها': 'Écouté',
  'رسالة صوتية مرسلة، المدة: {duration}، الحالة: {status}':
      'Message vocal envoyé, durée : {duration}, statut : {status}',
  'الحالة: {status}': 'Statut : {status}',
  'الرسالة الصوتية غير متوفرة (تم مسحها من هذا الجهاز).':
      'Message vocal indisponible (supprimé de cet appareil).',
  'انتهت مدة هذه الرسالة الصوتية ولم تعد متوفرة.':
      'Ce message vocal a expiré et n\'est plus disponible.',
  'متاحة {days} أيام': 'Disponible pendant {days} jours',
  'متاحة {hours} ساعات': 'Disponible pendant {hours} heures',
  'ستنتهي قريباً — متاحة {hours} ساعات':
      'Expire bientôt — disponible pendant {hours} heures',
  'تم الاستماع إلى رسالتك الصوتية من قِبل {name}':
      'Votre message vocal a été écouté par {name}',
  'حذف الرسالة من عند الطرفين': 'Supprimer pour tout le monde',
  'حذف الرسالة من عندي': 'Supprimer pour moi',
  'تنزيل الرسالة إلى الهاتف': 'Télécharger sur le téléphone',
  'نسخ الرسالة إلى الحافظة': 'Copier dans le presse-papiers',
  'تحديد الكل': 'Tout sélectionner',
  'إلغاء التحديد': 'Annuler la sélection',
  'المحدد: {count}': 'Sélectionnés : {count}',
  'الرسالة محددة': 'Message sélectionné',
  'الرسالة غير محددة': 'Message non sélectionné',
  'تم إلغاء التحديد.': 'Sélection annulée.',
  'تم تحديد الرسالة. المحدد: {count}':
      'Message sélectionné. Sélectionnés : {count}',
  'تم إلغاء تحديد الرسالة. المحدد: {count}':
      'Message désélectionné. Sélectionnés : {count}',
  'هل تريد حذف هذه الرسالة من عند الطرفين؟':
      'Voulez-vous supprimer ce message pour tout le monde ?',
  'هل تريد حذف {count} رسائل محددة من عند الطرفين؟':
      'Voulez-vous supprimer {count} messages sélectionnés pour tout le monde ?',
  'هل تريد حذف هذه الرسالة من عندك فقط؟':
      'Voulez-vous supprimer ce message uniquement pour vous ?',
  'هل تريد حذف {count} رسائل محددة من عندك فقط؟':
      'Voulez-vous supprimer {count} messages sélectionnés uniquement pour vous ?',
  'تم حذف المحدد من عند الطرفين.':
      'Les messages sélectionnés ont été supprimés pour tout le monde.',
  'تم حذف المحدد من عندك.':
      'Les messages sélectionnés ont été supprimés pour vous.',
  'تم تنزيل الرسالة الصوتية إلى الهاتف.':
      'Message vocal téléchargé sur le téléphone.',
  'تم تنزيل {count} رسائل صوتية إلى الهاتف.':
      '{count} messages vocaux téléchargés sur le téléphone.',
  'تم تنزيل {saved} رسائل وتعذر تنزيل {failed}.':
      '{saved} messages téléchargés ; échec pour {failed}.',
  'تعذر تنزيل الرسالة الصوتية. قد تكون منتهية الصلاحية أو تعذر الاتصال.':
      'Impossible de télécharger le message vocal. Il a peut-être expiré ou la connexion a échoué.',
  'تم نسخ الرسالة إلى الحافظة.': 'Message copié dans le presse-papiers.',
  'تم نسخ {count} رسائل إلى الحافظة.':
      '{count} messages copiés dans le presse-papiers.',
  'لا يمكنك حذف رسالة الطرف الآخر من عند الطرفين.':
      'Vous ne pouvez pas supprimer le message de l\'autre personne pour tout le monde.',
  'تعذر تحديد الرسائل المطلوب حذفها.':
      'Impossible d\'identifier les messages à supprimer.',
};

const frenchRockPaperScissors = {
  'حجر': 'Pierre',
  'ورقة': 'Feuille',
  'مقص': 'Ciseaux',
  '(تم اختيارك)': '(Votre choix)',
  'حجر ورقة مقص': 'Pierre Papier Ciseaux',
  'بدء اللعب': 'Commencer à jouer',
  'إيقاف اللعب مؤقتاً': 'Mettre en pause',
  'استئناف اللعب': 'Reprendre le jeu',
  'تم إيقاف اللعب مؤقتاً.': 'Jeu mis en pause.',
  'تم استئناف اللعب.': 'Jeu repris.',
  'كيفية اللعب': 'Comment jouer',
  // شرح كيفية لعب جزيرة الظلام — نصّ كامل يُترجم **كمفتاح واحد**،
  // فالمطابقة في `AppStrings.text` حرفية على النصّ العربي كله.
  // ويحرس وجوده هنا `test/imported_games/dark-island/how_to_play_contract_test.dart`.
  'جزيرة الظلام، كيفية اللعب\n\nالأدوار:\nالحارسة: لاعب واحد يختاره مالك الغرفة أو مدير المباريات أو يكون بوتاً، ومهمته مطاردة الهاربين وإقصاؤهم، وتزداد قوته مع كل مرحلة.\nالهاربون: بقية اللاعبين أو البوتات، ومهمتهم البقاء على قيد الحياة وإكمال المراحل الخمس. إذا أُقصي أحدهم يتحول إلى متفرج دون مقاطعة.\nالمتفرجون: يتابعون الأجواء العامة والدردشة الصوتية للغرفة دون كشف مواقع اللاعبين أو التدخل في اللعب.\n\nكيف تبدأ المباراة:\nبعد انضمام الأعضاء أو إضافة بوت، يحدد المالك أو مدير المباريات الحارس ويبدأ المباراة.\nيبدأ الهاربون بإنزال جوي من الطائرة لمدة عشر ثوانٍ، ويجب القفز قبل انتهائها عبر السحب للأسفل أو النقر مرتين أو اختصار لوحة المفاتيح قبل التحطم.\nيحصل الهارب فور هبوطه على حماية مؤقتة قصيرة تمنع إقصاءه لحظة ملامسة الأرض.\n\nالإيماءات:\nاللعب يتم بالكامل عبر سطح إيماءات واحد دون أزرار متناثرة؛ فعند إيقاف قارئ الشاشة يتولى الصوت الداخلي نطق كل خطوة وحدث، وعند تشغيل TalkBack أو VoiceOver تجتمع كل الأوامر الصالحة في قائمة الإجراءات المخصصة على السطح.\nتبدأ في وضع الدفاع، والسحب بإصبع واحد لليمين يبدّل دائماً بين وضع الدفاع ووضع الهجوم ويعلن تلميح الأفعال الحالية.\nفي وضع الدفاع: السحب بإصبع واحد للأعلى يتقدّم بك خطوة (أو خطوتين مع السرعة)، وللأسفل يتراجع بك خطوة، ولليسار ينقلك إلى المنطقة المجاورة.\nفي وضع الهجوم: السحب بإصبع واحد للأسفل ينفّذ الهجوم، ولليسار يفعّل السرعة، والأعلى يفعل الإنقاذ للهاربين في المراحل 1 إلى 3 عند وجود رفاق أو الاختفاء في المراحل 4 و5 وللحارسة في جميع المراحل.\n\nالمناطق والمسافات:\nالجزيرة خمس مناطق متصلة دائرياً هي الشمالية والجنوبية والشرقية والغربية والوسطى، ولكل منطقة أجواء صوتية مميزة تساعدك على تمييز موقعك.\nفي كل منطقة مسار من 0 إلى 50، وتُحفظ مسافتك كما هي عند الانتقال إلى المنطقة التالية، وتقترب نبرة الخطوات ومنارة الإمداد صوتياً كلما قلّ الفارق.\n\nالقتال:\nلا ينجح الهجوم إلا في المنطقة نفسها مع مواجهة الخصم على مسافة 10 أمتار أو أقل، بمهلة ثانيتين وهجوم متزامن واحد على الحارسة.\nيبدأ الاشتباك بمهارة الحارسة فقط عند تسديد ضربة قريبة على مسافة 3 أمتار أو أقل في نفس الاتجاه، ويشمل ذلك إصابة المختفين عن قرب مع بقاء المختفين محميين من الاستعلام والضرب البعيد.\nأثناء الاشتباك لا يستطيع الهارب التحرك أو التبديل للدفاع، لكن هجمة مضادة واحدة منه تصيب الحارسة وتدفعها 5 أمتار للخلف وتفك الاشتباك فوراً.\nفي المرحلة الرابعة يمكن للهارب على مسافة 6 أمتار أو أقل حجز المواجهة لنفسه وحده حتى يبتعد أو يُهزَم أو يتدخل غيره.\n\nالبطاقات والقدرات:\nالهجوم: عدد ضربات يتصاعد مع كل مرحلة، وإذا هاجمت وأنت مختفٍ ينكشف اختفاؤك فوراً.\nالسرعة: تضاعف خطوتك إلى خطوتين لكل سحبة لمدة دقيقتين مرة واحدة في كل مرحلة.\nالاختفاء: يخفيك عن الخصم والرادار لمدة دقيقة، ويُمنح للحارسة دائماً وللهاربين في المرحلتين الرابعة والخامسة فقط.\nالإنقاذ والإمداد: بطاقة الإنقاذ تنقل هارباً مشتبكاً في منطقتك إلى المنطقة الوسطى الآمنة في المراحل 1 إلى 3، وتهبط صناديق إمداد في المرحلتين الثانية والثالثة تمنح هجوماً أو سرعة أو اختفاءً أو شفاءً.\n\nأزرار الاستعلام أثناء المباراة:\nاستعلام الحارس والهاربين: السحب بإصبعين للأعلى يخبر الهارب بموقع الحارسة (ما لم تكن مختفية) ويخبر الحارسة بمواقع الهاربين الأحياء.\nاستعلام الرفاق: السحب بإصبعين للأسفل يخبر الهارب بمواقع رفاقه إن وُجدوا أو يقرأ وقت التأثير للحارسة.\nعكس الاتجاه: السحب بإصبعين لليسار يلتفت بك في مكانك دون تغيير المسافة.\nالوقت المتبقي وحجز المواجهة: السحب بإصبعين لليمين يحجز المواجهة للهارب في المرحلة الرابعة، أو يقرأ الوقت المتبقي لتأثير السرعة أو الاختفاء.\n\nنظام المراحل:\nعند هزيمة الحارسة تنتقل المباراة إلى المرحلة التالية بحارسة أقوى وبطاقات هجوم أكبر حتى المواجهة الحاسمة في المرحلة الخامسة.\nيفوز الهاربون بإتمام المراحل الخمس، وتفوز الحارسة عند إقصاء جميع الهاربين، مع حفظ مهلة لإعادة الاتصال إذا انقطع مؤقتاً.\n\nإيقاف المباراة:\nيستطيع مالك الغرفة أو مدير المباريات إيقاف المباراة مؤقتاً ثم استئنافها مع تجميد كل المؤقتات والمهل، أو إنهاء المباراة نهائياً في أي وقت.\n\nالاختصارات والإيماءات:\nفي الطائرة، اسحب للأسفل بإصبع واحد أو انقر مرتين أو اضغط الحرف J أو S على لوحة المفاتيح للنزول، أو انقر مرتين على بطاقة القفز مع TalkBack.\nالسحب بإصبع واحد، أعلى يتقدّم أو يستعمل الإنقاذ والاختفاء، أسفل يتراجع أو يهاجم، يسار ينتقل للمنطقة التالية أو يفعّل السرعة، يمين يبدّل بين الدفاع والهجوم.\nالسحب بإصبعين، أعلى لرادار الحارس أو الهاربين، أسفل لرادار الرفاق أو التأثير، يسار لعكس الاتجاه في المكان، يمين لحجز المواجهة بالمرحلة الرابعة أو قراءة وقت التأثير المتبقي.\nالنقر مرتين يقرأ ملخص حالتك المباشر، والضغط المطول لثانية ونصف على مسافة متر أو أقل يفتح صندوق الإمداد، بينما الضغط المطول في أي مكان آخر ينطق دليل الإيماءات السريع.\nمع قارئ الشاشة، افتح قائمة الإجراءات المخصصة على سطح اللعب لتنفيذ كل الأوامر من عقدة واحدة؛ وبالمقابل للوحة المفاتيح الخارجية: استعمل W وS وA وD للأفعال، وT للالتفاف، وQ وE وC للاستعلام والحجز، وI للحالة، وF للإمداد، وH للدليل الصوتي، وJ للنزول من الطائرة.':
      'Île des Ténèbres, comment jouer\n\nLes rôles :\nLa gardienne : une joueuse choisie par le propriétaire de la salle ou le gestionnaire de matchs (ou un bot), chargée de traquer et d’éliminer les fuyards tout en gagnant en puissance à chaque phase.\nLes fuyards : les autres joueurs ou bots, chargés de survivre aux cinq phases. Un fuyard éliminé devient spectateur sans interrompre la salle.\nLes spectateurs : suivent l’ambiance et le chat vocal sans voir les positions cachées ni intervenir dans la partie.\n\nComment la partie commence :\nUne fois les membres réunis ou un bot ajouté, le propriétaire ou le gestionnaire choisit la gardienne et lance la partie.\nLes fuyards commencent par un parachutage de 10 secondes et doivent sauter avant la fin du compte à rebours via un glissement vers le bas, un double tap, un raccourci clavier ou un appui TalkBack.\nJuste après l’atterrissage, les fuyards profitent d’une courte protection évitant l’élimination instantanée.\n\nLes gestes :\nTout se joue sur une surface gestuelle unifiée sans boutons dispersés. Lecteur d’écran désactivé, la voix interne annonce chaque action ; avec TalkBack ou VoiceOver, toutes les commandes valides figurent dans Actions personnalisées.\nLa partie débute en mode défense, et glisser d’un doigt vers la droite bascule toujours entre défense et attaque en annonçant les indices actuels.\nEn mode défense, glisser d’un doigt vers le haut avance d’un pas (deux avec vitesse), vers le bas recule d’un pas et vers la gauche passe à la région voisine.\nEn mode attaque, glisser d’un doigt vers le bas attaque, vers la gauche active la vitesse et vers le haut lance le sauvetage en phases 1 à 3 avec des alliés ou l’invisibilité en phases 4 et 5 et pour la gardienne.\n\nLes régions et les distances :\nL’île compte cinq régions reliées en cercle (Nord, Sud, Est, Ouest et Centre), chacune dotée d’une ambiance sonore propre pour vous repérer.\nChaque région possède une piste de 0 à 50 mètres conservée lors des changements de zone, tandis que les bruits de pas et le signal de caisse s’intensifient à l’approche.\n\nLe combat :\nUne attaque réussit uniquement dans la même région, face à l’adversaire et à 10 mètres ou moins, avec un délai de 2 secondes et une attaque simultanée.\nL’engagement démarre par la compétence de la gardienne uniquement lorsqu’elle touche au corps à corps à 3 mètres ou moins dans le même sens, y compris contre un fuyard caché, tandis que la furtivité reste protégée de loin.\nEn engagement, le fuyard ne peut ni marcher ni repasser en défense, mais une seule contre-attaque réussie frappe la gardienne, la repousse de 5 mètres et rompt l’engagement.\nEn phase 4, un fuyard à 6 mètres ou moins peut réserver le duel jusqu’à s’éloigner, perdre ou être interrompu.\n\nLes cartes et les capacités :\nAttaque : nombre de frappes croissant à chaque phase ; attaquer en étant invisible révèle aussitôt votre présence.\nVitesse : double vos déplacements à deux pas par geste pendant deux minutes, une fois par phase.\nInvisibilité : dissimule l’utilisateur pendant une minute ; disponible pour la gardienne à chaque phase et pour les fuyards en phases 4 et 5.\nSauvetage et ravitaillement : le sauvetage envoie un allié engagé vers le Centre sûr en phases 1 à 3, et des caisses tombent en phases 2 et 3 pour offrir attaque, vitesse, invisibilité ou soin.\n\nLes boutons de consultation pendant la partie :\nRadar gardienne et fuyards : glisser à deux doigts vers le haut indique au fuyard où est la gardienne (sauf si cachée) et indique à la gardienne les fuyards en vie.\nRadar alliés : glisser à deux doigts vers le bas localise les coéquipiers s’il y en a, ou consulte l’effet actif pour la gardienne.\nDemi-tour : glisser à deux doigts vers la gauche vous retourne sur place sans changer de mètre.\nTemps restant et duel : glisser à deux doigts vers la droite réserve le duel en phase 4 ou annonce le temps restant de vitesse ou d’invisibilité.\n\nLe système des phases :\nVaincre la gardienne ouvre la phase suivante avec plus de vie et de cartes jusqu’à l’affrontement final de la phase 5.\nLes fuyards gagnent en terminant les cinq phases, et la gardienne gagne en éliminant tous les fuyards, avec délai de reconnexion en cas de coupure.\n\nArrêter la partie :\nLe propriétaire ou le gestionnaire peut mettre la partie en pause puis reprendre avec tous les délais figés, ou l’arrêter définitivement à tout moment.\n\nRaccourcis et gestes :\nDans l’avion, glissez vers le bas à un doigt, double-tapez, appuyez sur J ou S au clavier ou double-tapez la carte Sauter sous TalkBack.\nÀ un doigt, haut avance ou utilise sauvetage/invisibilité, bas recule ou attaque, gauche change de région ou active la vitesse et droite bascule défense/attaque.\nÀ deux doigts, haut appelle le radar, bas cherche les alliés ou le minuteur d’effet, gauche fait demi-tour et droite réserve le duel phase 4 ou lit le minuteur d’effet.\nUn double tap lit votre état complet en direct, un appui long d’1,5 seconde à 1 mètre ou moins ouvre une caisse et un appui long ailleurs lit le guide rapide des gestes.\nAvec lecteur d’écran, ouvrez Actions personnalisées sur la surface pour tout lancer depuis un seul nœud. Clavier externe : utilisez W S A D, T pour tourner, Q E C pour deux doigts, I pour l’état, F pour la caisse, H pour l’aide vocale et J pour sauter de l’avion.',
  'إضافة بوت': 'Ajouter un bot',
  'اختر مستوى البوت': 'Choisir le niveau du bot',
  'عادي': 'Normal',
  'صعب': 'Difficile',
  'تمت إضافة بوت عادي.': 'Bot normal ajouté.',
  'تمت إضافة بوت صعب.': 'Bot difficile ajouté.',
  'بدء مباراة حجر ورقة مقص': 'Démarrer une partie de Pierre Papier Ciseaux',
  'اختر عدد نقاط الفوز في المباراة:': 'Choisissez le score gagnant du match :',
  '1 نقطة (الموت المفاجئ)': '1 point (Mort subite)',
  '3 نقاط': '3 points',
  '5 نقاط (الوضع التنافسي القياسي)': '5 points (Compétition standard)',
  '10 نقاط (التحدي الماراثوني)': '10 points (Défi marathon)',
  'بدء المباراة': 'Démarrer le match',
  'كيفية لعب حجر ورقة مقص': 'Comment jouer à Pierre Papier Ciseaux',
  '• مواجهة 1 ضد 1 حماسية وسريعة.\n• مدة كل دور 10 ثوانٍ فقط لاختيار حركتك.\n• الحجر يهزم المقص، والمقص يهزم الورقة، والورقة تهزم الحجر.\n• التعادل لا يمنح نقاطاً وتُعاد الجولة فوراً.\n• إذا لم تختر خلال 10 ثوانٍ، يختار الخادم لك حركة عشوائية تلقائياً.\n\nإيماءات الإصبعين للمكفوفين:\n• سحب بإصبعين لليمين: سماع النتيجة الحالية وهدف الفوز.\n• سحب بإصبعين لليسار: سماع حالة الجولة والوقت المتبقي.\n• سحب بإصبعين لأعلى: سماع تفاصيل الجولة السابقة ومن فاز بها.\n\nنظام المتفرجين:\n• الأعضاء الإضافيون يستمعون للأصوات والتعليقات والصدام مباشرة.': '• Match 1v1 passionnant et rapide.\n• 10 secondes par tour pour choisir votre coup.\n• La pierre bat les ciseaux, les ciseaux battent la feuille, la feuille bat la pierre.\n• L\'égalité ne donne aucun point et le tour recommence aussitôt.\n• Si vous ne choisissez pas en 10s, le serveur choisit au hasard pour vous.\n\nGestes à deux doigts pour les personnes aveugles :\n• Glisser 2 doigts vers la droite : écouter le score actuel et le but.\n• Glisser 2 doigts vers la gauche : écouter le statut du tour et le temps restant.\n• Glisser 2 doigts vers le haut : écouter le détail du tour précédent et le gagnant.\n\nMode spectateur :\n• Les membres supplémentaires entendent le choc audio et les commentaires en direct.',
  'حسناً، فهمت': 'Compris',
  'الوقت المتبقي:': 'Temps restant :',
  'النتيجة:': 'Score :',
  'النتيجة النهائية:': 'Score final :',
  'تم إنهاء المباراة': 'Match terminé',
  'وضع المتفرج: تستمع للمباراة مباشرة':
      'Mode spectateur : écoute du match en direct',
  'تعذر تشغيل الرسالة الصوتية.': 'Impossible de lire le message vocal.',
  'يجب وجود لاعبين أو إضافة بوت أولاً لبدء اللعبة.':
      'Deux joueurs ou un bot sont requis pour démarrer le jeu.',
  'في انتظار اللاعب الثاني أو إضافة بوت لبدء اللعبة.': 'En attente du deuxième joueur ou ajoutez un bot pour commencer la partie.',
  'يرجى من اللاعب الذي لن يلعب تفعيل وضع المتفرج أو قيام المالك بتحويله حتى يتبقى لاعبان فقط لبدء اللعبة.': 'Veuillez demander aux joueurs qui ne joueront pas d\'activer le mode spectateur ou au propriétaire de les convertir afin qu\'il ne reste que deux joueurs pour commencer la partie.',
  'انتهت المباراة بالتعادل.': 'Le match s\'est terminé par une égalité.',
  'انتهت المباراة بفوز {name}.':
      'Le match s\'est terminé par la victoire de {name}.',
  'أضف بوتاً ليصبح العدد أربعة فيلعب الجميع 2 ضد 2، أو حوّل لاعباً إلى متفرج لتبقى المباراة 1 ضد 1.': 'Ajoutez un bot pour atteindre quatre joueurs et jouer en 2v2, ou passez un joueur en spectateur pour garder un match 1v1.',
  'عدد اللاعبين الفعالين أكبر من أربعة: حوّل الزائد إلى متفرج قبل بدء المباراة.': 'Il y a plus de quatre joueurs actifs : passez les joueurs en trop en spectateur avant de commencer.',
  'اختر زميلك في الفريق': 'Choisissez votre coéquipier',
  'اختر زميلك من اللاعبين الثلاثة الآخرين:':
      'Choisissez votre coéquipier parmi les trois autres joueurs :',
  'بوت': 'Bot',
  'تشكيل الفريق': 'Former l\'équipe',
  'الجولة {round} — مبارزتك ضد {opponent}.':
      'Tour {round} — votre duel est contre {opponent}.',
  'فريقك': 'Votre équipe',
  'فريق': 'Équipe',
  'فريق الخصم': 'Équipe adverse',
  'انتهى وقتك، النقطة لخصمك.':
      'Le temps est écoulé, le point revient à votre adversaire.',
  'فزت بمبارزتك، نقطة لفريقك.':
      'Vous avez gagné votre duel, un point pour votre équipe.',
  'تعادل، لا نقاط.': 'Égalité, aucun point.',
  'خسرت مبارزتك.': 'Vous avez perdu votre duel.',
  'تزامن!': 'Synchro !',
  'سلسلة انتصارات!': 'Série de victoires !',
  'فاز {team} بالمباراة. النتيجة {score}.':
      'L\'équipe {team} a gagné le match. Score {score}.',
  'مبروك! فاز فريقك بالمباراة.':
      'Félicitations ! Votre équipe a gagné le match.',
  'انتهت المباراة بفوز الفريق المنافس.':
      'Le match s\'est terminé par la victoire de l\'équipe adverse.',
  'أطول سلسلة': 'Plus longue série',
  'مرات التزامن': 'synchronisations',
  'الجولة {round}: الفريقان يختاران. النتيجة {score}. (متبقي {seconds} ث)': 'Tour {round} : les deux équipes choisissent. Score {score}. ({seconds}s restantes)',
  '• مواجهة 1 ضد 1 حماسية وسريعة.\n• مدة كل دور 10 ثوانٍ فقط لاختيار حركتك.\n• الحجر يهزم المقص، والمقص يهزم الورقة، والورقة تهزم الحجر.\n• التعادل لا يمنح نقاطاً وتُعاد الجولة فوراً.\n• إذا لم تختر خلال 10 ثوانٍ، يختار الخادم لك حركة عشوائية تلقائياً.\n\nإيماءات الإصبعين للمكفوفين:\n• سحب بإصبعين لليمين: سماع النتيجة الحالية وهدف الفوز.\n• سحب بإصبعين لليسار: سماع حالة الجولة والوقت المتبقي.\n• سحب بإصبعين لأعلى: سماع تفاصيل الجولة السابقة ومن فاز بها.\n\nنظام المتفرجين:\n• الأعضاء الإضافيون يستمعون للأصوات والتعليقات والصدام مباشرة.\n\nوضع الفرق 2 ضد 2:\n• يلعب أربعة مشاركين في فريقين، وفي كل جولة مبارزتان متوازيتان.\n• فوزك بمبارزتك يمنح نقطة لفريقك لا لنفسك، والتعادل لا يمنح شيئاً.\n• من انتهى وقته خسر مبارزته هو فقط، وزميله غير متأثر.\n• إذا وصل الفريقان إلى الهدف معاً تبدأ جولة ذهبية: أول فريق يحرز نقطة يفوز.\n• إذا اختار زميلاك الحركة نفسها يظهر إعلان «تزامن!».\n\nالحرب النفسية:\n• الغرفة الصوتية مفتوحة: تكتيكاتكم مسموعة للجميع — والكذب تكتيك مشروع حتى لحظة الكشف.': '• Match 1v1 passionnant et rapide.\n• 10 secondes par tour pour choisir votre coup.\n• La pierre bat les ciseaux, les ciseaux battent la feuille, la feuille bat la pierre.\n• L\'égalité ne donne aucun point et le tour recommence aussitôt.\n• Si vous ne choisissez pas en 10s, le serveur choisit au hasard pour vous.\n\nGestes à deux doigts pour les personnes aveugles :\n• Glisser 2 doigts vers la droite : écouter le score actuel et le but.\n• Glisser 2 doigts vers la gauche : écouter le statut du tour et le temps restant.\n• Glisser 2 doigts vers le haut : écouter le détail du tour précédent et le gagnant.\n\nMode spectateur :\n• Les membres supplémentaires entendent le choc audio et les commentaires en direct.\n\nMode équipes 2v2 :\n• Quatre participants jouent en deux équipes, avec deux duels parallèles à chaque tour.\n• Gagner votre duel donne un point à votre équipe, pas à vous ; l\'égalité ne donne rien.\n• Si votre temps est écoulé, vous perdez votre duel seulement, et votre coéquipier n\'est pas affecté.\n• Si les deux équipes atteignent l\'objectif ensemble, un tour en or commence : la première équipe à marquer gagne.\n• Si vos deux coéquipiers choisissent le même coup, une annonce « Synchro ! » apparaît.\n\nGuerre psychologique :\n• Le salon vocal est ouvert : vos tactiques sont entendues par tous — et mentir est une tactique légitime jusqu\'à la révélation.',
};

const frenchLocalizationUpdates = {
  'غرفة الدردشة': 'Salon de discussion',
  'طاولة الدردشة': 'Salon de discussion',
  'كرة الهدف': 'Goalball',
  '99': '99',
  'حجر ورقة مقص': 'Pierre Papier Ciseaux',
  'الدومينو': 'Domino',
  'الشطرنج': 'Échecs',
  'لودو': 'Petits Chevaux',
  'تم إنشاء غرفة الدردشة.': 'Salon de discussion créé.',
  'تم إنشاء غرفة كرة الهدف.': 'Salle de goalball créée.',
  'تم إنشاء غرفة 99.': 'Salle de 99 créée.',
  'تم إنشاء غرفة حجر ورقة مقص.': 'Salle de Pierre Papier Ciseaux créée.',
  // قالب عام لأي لعبة مستوردة: اسم اللعبة يأتي من كتالوج الألعاب مترجَماً.
  'تم إنشاء غرفة {game}.': 'Salle {game} créée.',
  'إنشاء غرفة دردشة': 'Créer un salon de discussion',
  'إنشاء غرفة كرة الهدف': 'Créer une salle de goalball',
  'متصل الآن': 'En ligne maintenant',
  'غير متصل': 'Hors ligne',
  'غير متاح حالياً': 'Absent',
  'متصل في الرئيسية': 'En ligne à l’accueil',
  'متصل في غرفة خاصة': 'En ligne dans un salon privé',
  'متصل في غرفة عامة': 'En ligne dans un salon public',
  'متصل في {game}': 'En ligne dans {game}',
  'متصل في كرة الهدف': 'En ligne dans Goalball',
  'متصل في 99': 'En ligne dans 99',
  'متصل في حجر ورقة مقص': 'En ligne dans Pierre Papier Ciseaux',
  'متصل في غرفة الدردشة': 'En ligne dans le salon de discussion',
  '{name} متصل في غرفة خاصة': '{name} est en ligne dans un salon privé',
  '{name} متصل في {game}': '{name} est en ligne dans {game}',
  // الغرفة الخاصة تُذكر بنوعها وطريقة دخولها لا باسمها: الاسم لا يُرسل أصلاً.
  '{name} متصل في غرفة {game} خاصة بالاستئذان':
      '{name} est en ligne dans un salon {game} privé, sur demande',
  '{name} متصل في غرفة {game} خاصة بكلمة مرور': '{name} est en ligne dans un salon {game} privé, protégé par mot de passe',
  '{name} متصل في غرفة {game} خاصة':
      '{name} est en ligne dans un salon {game} privé',
  '{name} متصل في غرفة {game} عامة':
      '{name} est en ligne dans un salon {game} public',
  '{name} متصل في كرة الهدف': '{name} est en ligne dans Goalball',
  '{name} متصل في 99': '{name} est en ligne dans 99',
  '{name} متصل في حجر ورقة مقص':
      '{name} est en ligne dans Pierre Papier Ciseaux',
  '{name} متصل في غرفة عامة': '{name} est en ligne dans un salon public',
  '{name} متصل في الرئيسية': '{name} est en ligne à l’accueil',
  'دعوة أصدقاء': 'Inviter des amis',
  'اختر صديقاً لإرسال دعوة صالحة لمدة ثلاث دقائق.': 'Choisissez un ami pour lui envoyer une invitation valide pendant trois minutes.',
  'ستصل الدعوة إلى الرسائل وإشعار الهاتف إن كان مفعّلاً.':
      'L’invitation sera envoyée par message et notification push si activée.',
  'لا يوجد أصدقاء لدعوتهم حالياً.': 'Aucun ami à inviter actuellement.',
  'تعذر تحميل الأصدقاء المتصلين. حاول مرة أخرى.':
      'Impossible de charger les amis en ligne. Réessayez.',
  'تمت دعوة {name} إلى الغرفة.': '{name} a été invité(e) dans la salle.',
  'اختر صديقاً متصلاً لإرسال دعوة صالحة لمدة ثلاث دقائق.': 'Choisissez un ami en ligne pour lui envoyer une invitation valide pendant trois minutes.',
  'لا يمكن دعوة صديق غير متصل.': 'Un ami hors ligne ne peut pas être invité.',
  'جعل الغرفة خاصة': 'Rendre la salle privée',
  'جعل الغرفة عامة': 'Rendre la salle publique',
  'تغيير موضوع الغرفة': 'Changer le sujet de la salle',
  'مغادرة الغرفة': 'Quitter la salle',
  'من في الغرفة': 'Qui est dans la salle',
  'كيفية اللعب': 'Comment jouer',
  'إضافة بوت': 'Ajouter un bot',
  'بدء اللعب': 'Commencer à jouer',
  'إيقاف اللعب مؤقتاً': 'Mettre en pause',
  'استئناف اللعب': 'Reprendre le jeu',
  'إجراءات الغرفة': 'Actions de la salle',
};

// نصوص أُضيفت بعد تدقيق التغطية (انظر tool/missing_keys.json).
const frenchCoverageFixes = {
  'جارٍ الانضمام إلى الغرفة... انتظر لحظة.':
      'Connexion à la salle... veuillez patienter.',
  'تعذر الانضمام إلى الغرفة. حاول مرة أخرى.':
      'Impossible de rejoindre la salle. Veuillez réessayer.',
  'تم فتح الباب ودخول الغرفة.':
      'La porte a été ouverte et vous êtes entré dans la salle.',
  'جارٍ التحقق من بيانات الغرفة...':
      'Vérification des informations de la salle...',
  'جارٍ التحقق…': 'Vérification en cours...',
  '{name} متصل في الرئيسية وليس في غرفة حالياً.': '{name} est en ligne sur l\'écran d\'accueil et n\'est pas dans une salle actuellement.',
  '{status}. اضغط لفتح الملف الشخصي.':
      '{status}. Appuyez pour ouvrir le profil.',
  '{status}. اضغط للتتبع، أو اضغط مطولاً لفتح الملف الشخصي.': '{status}. Appuyez pour suivre, ou appuyez longuement pour ouvrir le profil.',
  'أدخل كلمة المرور': 'Saisissez le mot de passe',
  'أنت في وضع المتفرج.': 'Vous êtes en mode spectateur.',
  'أُلغي تسجيل الدخول عبر Google.': 'La connexion via Google a été annulée.',
  'إرسال التنبيه الآن': 'Envoyer l\'avis maintenant',
  'إرسال تنبيه الصيانة لجميع اللاعبين':
      'Envoyer un avis de maintenance à tous les joueurs',
  'إرسال تنبيه الصيانة لجميع اللاعبين الآن (بدون إغلاق التطبيق)': 'Envoyer maintenant l\'avis de maintenance à tous les joueurs (sans fermer l\'application)',
  'إنشاء غرفة {name}': 'Créer la salle {name}',
  'الغرفة مكتملة بالفعل.': 'La salle est déjà complète.',
  // ── رسائل أوامر الغرفة في جزيرة الظلام ──
  'تعذر الانضمام إلى المباراة؛ أعد المحاولة.':
      'Impossible de rejoindre la partie. Veuillez réessayer.',
  'انتهت المباراة.': 'La partie est terminée.',
  'لا يمكن إضافة بوت: العدد الأقصى للاعبين في هذه اللعبة وصل.': 'Impossible d\'ajouter un bot : le nombre maximal de joueurs est atteint.',
  'لا يوجد بوت متاح بهذه اللغة وهذا المستوى. جرّب مستوى آخر.': 'Aucun bot n\'est disponible pour cette langue et ce niveau. Essayez un autre niveau.',
  'لا يمكن الاستبدال الآن؛ البديل يجب أن يكون متفرجاً متصلاً في الغرفة.': 'Remplacement impossible pour l\'instant ; le remplaçant doit être un spectateur connecté dans la salle.',
  // ── رسائل أوامر الغرفة في حجر ورقة مقص ──
  'وضع الفرق 2 ضد 2 يحتاج أربعة مشاركين.':
      'Le mode équipes 2c2 nécessite quatre participants.',
  'تشكيل الفريق غير صالح؛ راجع اللاعبين والمتفرجين.': 'Composition d\'équipe invalide ; vérifiez les joueurs et les spectateurs.',
  'انتهت المباراة بالفعل.': 'La partie est déjà terminée.',
  'لا يوجد بوت في الغرفة.': 'Il n\'y a aucun bot dans la salle.',
  'فقط مالك الغرفة يمكنه طرد البوت.':
      'Seul le propriétaire de la salle peut retirer le bot.',
  'فقط مالك الغرفة يمكنه حظر البوت.':
      'Seul le propriétaire de la salle peut bloquer le bot.',
  'فقط مالك الغرفة يمكنه فك حظر البوت.':
      'Seul le propriétaire de la salle peut débloquer le bot.',
  'فقط مالك الغرفة يمكنه استبدال لاعب.':
      'Seul le propriétaire de la salle peut remplacer un joueur.',
  'اللاعب المراد استبداله ليس في المباراة.':
      'Le joueur à remplacer n\'est pas dans la partie.',
  'اللاعب البديل مشارك بالفعل في المباراة.':
      'Le joueur remplaçant participe déjà à la partie.',
  'اللعبة ليست نشطة حالياً.': 'Le jeu n\'est pas actif pour le moment.',
  'الملف الشخصي لـ {name}': 'Profil de {name}',
  'المنافس': 'Adversaire',
  'انتهى وقتك! لم تختر في الوقت المحدد، والنقطة ذهبت إلى المنافس.': 'Votre temps est écoulé ! Vous n\'avez pas choisi à temps, et le point est allé à votre adversaire.',
  'انتهى وقت المنافس! النقطة لك.':
      'Le temps de votre adversaire est écoulé ! Le point est pour vous.',
  'انتهت مهلة دق الباب (دقيقتان) دون رد من المالك.': 'La demande d\'entrée a expiré (deux minutes) sans réponse du propriétaire.',
  'تأكيد تفعيل وضع الصيانة': 'Confirmer l\'activation du mode maintenance',
  'تحذير: تفعيل وضع الصيانة سيقوم فوراً بطرد جميع اللاعبين من التطبيق والغرف والمحادثات الصوتية ونقلهم لشاشة الصيانة، ولن يستطيع الدخول سوى المشرف. هل تريد الاستمرار؟': 'Attention : activer le mode maintenance retirera immédiatement tous les joueurs de l\'application, des salles et des chats vocaux, et les redirigera vers l\'écran de maintenance. Seul l\'administrateur pourra se connecter. Voulez-vous continuer ?',
  'تعذر إرسال الرسالة. يرجى المحاولة لاحقاً.':
      'Impossible d\'envoyer le message. Veuillez réessayer plus tard.',
  'تعذر إرسال طلب الصداقة. يرجى المحاولة لاحقاً.':
      'Impossible d\'envoyer la demande d\'ami. Veuillez réessayer plus tard.',
  'تعذر بدء اللعبة، يرجى المحاولة مرة أخرى.':
      'Impossible de lancer le jeu. Veuillez réessayer.',
  'تلميح: أرسل التنبيه لتحذير اللاعبين قبل تفعيل الصيانة بدقائق حتى ينهوا ألعابهم.': 'Astuce : envoyez l\'avis pour prévenir les joueurs quelques minutes avant d\'activer la maintenance, afin qu\'ils terminent leurs parties.',
  'تم إرسال تنبيه الصيانة لجميع اللاعبين بنجاح 📢':
      'L\'avis de maintenance a bien été envoyé à tous les joueurs 📢',
  'تم التحقق من بصمة جهاز المدير بنجاح. جاري الدخول لمركز الإدارة.': 'Empreinte de l\'appareil administrateur vérifiée. Accès au centre d\'administration.',
  'تم التحقق من حساب المشرف بنجاح. جاري الدخول لمركز الإدارة.':
      'Compte administrateur vérifié. Accès au centre d\'administration.',
  'تم حظر البوت من هذه الغرفة.': 'Le bot a été bloqué de cette salle.',
  'تم حظرك من الغرفة.': 'Vous avez été bloqué de la salle.',
  'تم حفظ الإعدادات وحذف تنبيه الصيانة بنجاح':
      'Paramètres enregistrés et avis de maintenance supprimé avec succès',
  'تم طرد البوت من الغرفة.': 'Le bot a été expulsé de la salle.',
  'تم طردك من الغرفة.': 'Vous avez été expulsé de la salle.',
  'تم فك حظر البوت من هذه الغرفة.': 'Le bot a été débloqué de cette salle.',
  'تمت إضافة بوت إلى الغرفة.': 'Un bot a été ajouté à la salle.',
  'جارٍ تسجيل رسالة صوتية...': 'Enregistrement d\'un message vocal…',
  'جارِ إرسال التنبيه...': 'Envoi de l\'avis…',
  'خرجت من الغرفة {room}.': 'Vous avez quitté la salle {room}.',
  'لقد غادرت الغرفة.': 'Vous avez quitté la salle.',
  'دخول المشرف إلى مركز الإدارة':
      'Connexion de l\'administrateur au centre d\'administration',
  'دخول مركز الإدارة ببصمة الجهاز':
      'Accéder au centre d\'administration par empreinte de l\'appareil',
  'طلب الانضمام (الاستئذان)': 'Demande d\'adhésion (demander à entrer)',
  'طلبات الانضمام المعلقة ({count})':
      'Demandes d\'adhésion en attente ({count})',
  'غرفة خاصة. تم دق الباب، يرجى انتظار المالك ريثما يفتح لك الباب.': 'Salle privée. Vous avez frappé ; veuillez attendre que le propriétaire vous ouvre.',
  'فقط المالك يمكنه طرد البوت.': 'Seul le propriétaire peut expulser le bot.',
  'فقط مالك الغرفة يمكنه إضافة بوت.':
      'Seul le propriétaire de la salle peut ajouter un bot.',
  'وصلتك دعوة للانضمام إلى هذه الغرفة.':
      'Vous avez reçu une invitation à rejoindre cette salle.',
  'قبول الدعوة': 'Accepter l\'invitation',
  'رفض الدعوة': 'Refuser l\'invitation',
  'تم رفض دعوة الغرفة.': 'L\'invitation à la salle a été refusée.',
  'خمس ثوانٍ لرمي الكرة.': 'Cinq secondes pour lancer le ballon.',
  'عاد الاتصال بخادم اللعبة.': 'La connexion au serveur de jeu est rétablie.',
  'فشل الاتصال بخادم اللعبة. أعد المحاولة من إجراءات الغرفة.': 'La connexion au serveur de jeu a échoué. Réessayez depuis les actions de la salle.',
  'النتيجة': 'Score',
  'إعادة الاتصال بخادم اللعبة': 'Se reconnecter au serveur de jeu',
  'جارٍ إعادة الاتصال بخادم اللعبة.': 'Reconnexion au serveur de jeu.',
  'نطق رسائل اللعب': 'Énoncer les messages de jeu',
  'اختياري ومُعطَّل افتراضياً. عند تفعيله ينطق الهاتف الرسائل الحرجة (فقد الاتصال، صد في اتجاه خاطئ، النتيجة) حتى مع إيقاف قارئ الشاشة. تنبيه: قد يعلو صوت النطق على مؤثرات اتجاه الكرة أثناء اللعب.': 'Facultatif et désactivé par défaut. Une fois activé, le téléphone énonce les messages critiques (perte de connexion, arrêt dans la mauvaise direction, score) même avec le lecteur d\'écran désactivé. Remarque : la voix peut couvrir les sons de direction du ballon pendant le jeu.',
  'تم تفعيل نطق رسائل اللعب.':
      'L\'énonciation des messages de jeu a été activée.',
  'تم إيقاف نطق رسائل اللعب.':
      'L\'énonciation des messages de jeu a été désactivée.',
  'تعذر تنفيذ الطلب على الخادم. أعد المحاولة بعد لحظات.':
      'Le serveur n\'a pas pu traiter la demande. Réessayez dans un instant.',
  'فقط مالك الغرفة يمكنه بدء المباراة.':
      'Seul le propriétaire de la salle peut lancer la partie.',
  'مسح': 'Effacer',
  'نعم، طرد الجميع وتفعيل الصيانة':
      'Oui, retirer tout le monde et activer la maintenance',
  'هذا البوت محظور من الغرفة.': 'Ce bot est bloqué de la salle.',
  'هذا الجهاز غير مصرح له بالدخول إلى مركز الإدارة.':
      'Cet appareil n\'est pas autorisé à accéder au centre d\'administration.',
  'هذا الحساب غير مصرح له بالدخول إلى مركز الإدارة.':
      'Ce compte n\'est pas autorisé à accéder au centre d\'administration.',
  'هل تريد إرسال هذا التنبيه الآن لجميع المستخدمين (إشعار خارجي بالهاتف، وتنبيه فوري داخل التطبيق، ورسالة في الغرف) دون تفعيل وضع الصيانة؟\n\nنص التنبيه:\n"{message}"': 'Envoyer maintenant cet avis à tous les utilisateurs (notification push sur le téléphone, alerte dans l\'application et message dans les salles) sans activer le mode maintenance ?\n\nTexte de l\'avis :\n"{message}"',
  'يرجى كتابة رسالة الصيانة أولاً لإرسالها للاعبين.': 'Veuillez d\'abord écrire le message de maintenance avant de l\'envoyer aux joueurs.',
  '• مواجهة 1 ضد 1 حماسية وسريعة.\\n':
      '• Un duel 1 contre 1 rapide et palpitant.\\n',
  'الهدف: {target}': 'Objectif : {target}',
  'يرمي الآن': 'Au tir',
  'يدافع': 'Défense',
  'الجولة {round}': 'Manche {round}',
  'آخر ورقة: {card}': 'Dernière carte : {card}',
  'مباشر': 'En direct',
  'بالاستئذان': 'Sur demande',
  'قيد اللعب': 'En cours de jeu',
  'قيد الانتظار': 'En attente',
  'عامة': 'Public',
  'خاصة بكلمة مرور': 'Protégé par mot de passe',
  'خاصة بالاستئذان': 'Sur demande',
  'غرفة {room} {privacy} {state}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Salon {room} {privacy} {state}. Nombre de membres : {count}. Appuyez longuement pour voir les membres du salon.',
  'غرفة كرة الهدف {room} {privacy} {state}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Salon Goalball {room} {privacy} {state}. Nombre de membres : {count}. Appuyez longuement pour voir les membres du salon.',
  'غرفة 99 {room} {privacy} {state}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Salon 99 {room} {privacy} {state}. Nombre de membres : {count}. Appuyez longuement pour voir les membres du salon.',
  'غرفة {game} {room} {privacy} {state}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Salon {game} {room} {privacy} {state}. Nombre de membres : {count}. Appuyez longuement pour voir les membres du salon.',
  'غرفة {room} {privacy} {state}. الموضوع: {topic}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Salon {room} {privacy} {state}. Sujet : {topic}. Nombre de membres : {count}. Appuyez longuement pour voir les membres du salon.',
  'أعضاء غرفة {room}، العدد: {count}.':
      'Membres du salon {room}, nombre : {count}.',
  'لا يوجد أعضاء في هذه الغرفة حالياً.':
      'Il n\'y a actuellement aucun membre dans ce salon.',
  'جارٍ تحميل أعضاء الغرفة...': 'Chargement des membres du salon…',
  'عرض أعضاء الغرفة': 'Voir les membres du salon',
  '{name}، {role}': '{name}, {role}',
  'المالك': 'Propriétaire',
  'مضيف': 'Hôte',
  'مستمع': 'Auditeur',
  // Aperçu des messages privés : deux lignes avec l expéditeur de chacune.
  'منك: {message}': 'Vous : {message}',
  'من {name}: {message}': 'De {name} : {message}',
  '{name}: {count} رسالة غير مقروءة. {first} {second}':
      '{name} : {count} messages non lus. {first} {second}',
};

// الطرد لفقد الاتصال (90 ثانية بلا نبضة): السبب جزء من الخبر لا الاختفاء وحده.
// «غادر فلان الغرفة» كذب — هو لم يغادر، بل فُقد اتصاله، والفرق جوهري لمن ينتظره.
const frenchConnectionLossRemoval = {
  'تم طرد {name} من الغرفة بسبب فقدان الاتصال.':
      '{name} a été exclu de la salle car sa connexion a été perdue.',
  'تم طردك من الغرفة بسبب فقدان الاتصال.':
      'Vous avez été exclu de la salle car votre connexion a été perdue.',
  'تم طرد {name} من الغرفة بسبب فقدان الاتصال، وانتقلت ملكية الغرفة إلى {successor}.': '{name} a été exclu de la salle car sa connexion a été perdue, et la propriété de la salle est passée à {successor}.',
  'تم طردك من الغرفة بسبب فقدان الاتصال، وانتقلت ملكية الغرفة إليك.': 'Vous avez été exclu de la salle car votre connexion a été perdue, et la propriété de la salle vous a été transférée.',
};

// Fenêtre d'attente du coup à la porte : trois issues possibles, donc trois
// messages distincts. « L'attente est terminée » n'apprend rien au joueur.
const frenchKnockWait = {
  'انتظار فتح الباب': 'En attente de l’ouverture de la porte',
  'يرجى البقاء في هذه النافذة ريثما يفتح لك الباب.\n'
          'تغلق النافذة تلقائياً عند فتح الباب أو رفض الطلب أو انتهاء دقيقتين.':
      'Veuillez rester dans cette fenêtre jusqu’à ce que la porte vous soit ouverte.\n'
      'Elle se ferme automatiquement à l’ouverture de la porte, au refus de la demande ou après deux minutes.',
  'يرجى البقاء في هذه النافذة ريثما يفتح لك الباب. يمكنك الإلغاء في أي وقت.': 'Veuillez rester dans cette fenêtre jusqu’à ce que la porte vous soit ouverte. Vous pouvez annuler à tout moment.',
  'بانتظار رد {name}…': 'En attente de la réponse de {name}…',
  'تم فتح الباب. دخلت الغرفة.':
      'La porte est ouverte. Vous êtes entré dans la salle.',
  'رفض مالك الغرفة طلب الدخول.':
      'Le propriétaire de la salle a refusé votre demande d’entrée.',
  'انتهت مدة الانتظار دون رد من المالك.':
      'Le temps d’attente est écoulé sans réponse du propriétaire.',
  'أُلغيت متابعة انتظار فتح الباب.':
      'Vous ne attendez plus l’ouverture de la porte.',
  'يرجى تحقيق شروط الإبلاغ: رسائل من الطرفين.': 'Veuillez respecter les conditions de signalement : des messages des deux parties.',
  'يرجى استكمال الحقول المطلوبة.': 'Veuillez remplir les champs obligatoires.',
  'العنوان يجب أن يكون بين 10 و30 حرفاً.':
      'Le titre doit comporter entre 10 et 30 caractères.',
  'الوصف يجب أن يكون بين 50 و300 حرفاً.':
      'La description doit comporter entre 50 et 300 caractères.',
  'إبلاغ': 'Signaler',
  'بين 10 و30 حرفاً.': 'Entre 10 et 30 caractères.',
  'بين 50 و300 حرفاً.': 'Entre 50 et 300 caractères.',
  'تقديم بلاغ': 'Soumettre un signalement',
  'جارٍ إرسال الإبلاغ...': 'Envoi du signalement en cours...',
  'عنوان البلاغ': 'Titre du signalement',
  'وصف البلاغ': 'Description du signalement',
};

// جزيرة الظلام: المرحلة الأولى (الإنزال الجوي) ونصوص رموز أخطائها.
const frenchDarkIsland = {
  'لقد وصلت إلى الجزيرة، يرجى النزول من الطائرة خلال {seconds} ثوانٍ': 'Vous êtes arrivé sur l’île. Veuillez sauter de l’avion dans les {seconds} secondes.',
  'متبقٍ {seconds} ثانية للنزول من الطائرة':
      'Il reste {seconds} secondes pour sauter de l’avion.',
  'اضغط مرتين للنزول من الطائرة الآن':
      'Touchez deux fois pour sauter de l’avion maintenant',
  'سبق أن نزلت من الطائرة؛ انتظر بقية الهاربين':
      'Vous avez déjà sauté de l’avion ; attendez les autres fuyards.',
  'انتهت مهلة النزول من الطائرة': 'Le délai pour sauter de l’avion est écoulé',
  'بطاقة غير معروفة': 'Carte inconnue',
  'حركة غير صالحة': 'Déplacement invalide',
  'مسافة الحركة غير صالحة': 'Distance de déplacement invalide',
  'هذا الفعل غير متاح لك الآن':
      'Cette action ne vous est pas disponible maintenant',
  'تم تجاهل الطلب المكرر': 'La demande répétée a été ignorée',
  'المواجهة محجوزة لهارب آخر': 'L’affrontement est réservé à un autre fuyard',
  'شروط حجز المواجهة غير مكتملة':
      'Les conditions de l’affrontement ne sont pas remplies',
  'لا يمكن حجز المواجهة الآن':
      'L’affrontement ne peut pas être réservé maintenant',
  'الحارسة غير متاحة الآن': 'La gardienne n’est pas disponible maintenant',
  'لا يوجد هدف للهجوم': 'Aucune cible pour l’attaque',
  'رسالة غير صالحة من التطبيق': 'Message invalide envoyé par l’application',
  'رسالة غير معروفة من التطبيق': 'Message inconnu envoyé par l’application',
  'تعذر تنفيذ الطلب بسبب خطأ داخلي؛ أعد المحاولة': 'La demande n\'a pas pu aboutir en raison d\'une erreur interne ; veuillez réessayer',
  // **وصيغةٌ ثانية للجملة نفسها (ع١٦).** المفتاحان يحملان القيمة الإنجليزية
  // ذاتها، وهي صيغة أخرى للخطأ الداخلي في موضعين من الكود. وكان هذا المفتاح
  // **في الإنجليزية وحدها**، فيسقط إلى العربية في الفرنسية والإسبانية —
  // وحرّاس المعجم تقارنه بالخرائط الأخرى لا بالكود، فلم يُرَ إلا حين بحثنا عن
  // **المفاتيح اليتيمة**. والترجمة هنا تُطابق أختها لا تُخترع من جديد.
  'المشكلة لا يمكن إكمال الطلب لحدوث خطأ داخلي حاول مرة أخرى': 'La demande n\'a pas pu aboutir en raison d\'une erreur interne ; veuillez réessayer',
  'الحارسة في منطقة أخرى — انتقل إلى منطقتها أولًا ثم اهجم': 'La gardienne est dans une autre région — rejoignez sa région d\'abord, puis attaquez',
  'التفت نحوها — تحرّك خطوة في اتجاهها ثم اهجم':
      'Tournez-vous vers elle — faites un pas dans sa direction, puis attaquez',
  'الحارسة بعيدة عنك — اقترب حتى عشرة أمتار ثم اهجم': 'La gardienne est loin de vous — rapprochez-vous à moins de dix mètres, puis attaquez',
  'انتظر ثانيتين ثم اهجم مجددًا':
      'Attendez deux secondes, puis attaquez de nouveau',
  'انتظر ثانية ثم اهجم': 'Attendez une seconde, puis attaquez',
  'اهجم الآن': 'Attaquez maintenant',
  'انتظر {seconds} ثوانٍ ثم اهجم': 'Attendez {seconds} secondes, puis attaquez',
  'اشتباك! لا تستطيع الحركة. ضربة كل ثانيتين — اسحب للأسفل للهجوم': 'Corps à corps ! Vous ne pouvez pas bouger. Une frappe toutes les deux secondes — balayez vers le bas pour attaquer',
  'وضع التخفي': 'Mode invisible',
  'تظهر للجميع كأنك غير متصل، وتتجول في الغرف بصمت.': 'Vous apparaissez hors ligne pour tout le monde et pouvez parcourir les salons en silence.',
  'إمكانية الوصول': 'Accessibilité',
  'نطق أحداث اللعبة': 'Énoncer les événements du jeu',
  'سيتم نطق الإشعارات المهمة. هذا الخيار مفيد للمكفوفين وضعاف البصر (مثل إعلان بدء اللعبة، أو انتهاء الجولة) من دون النظر للشاشة. ملاحظة: لن تعمل في حال كان هاتفك في وضع الصامت.': 'Les notifications importantes seront énoncées. Cette option est utile pour les personnes aveugles et malvoyantes (comme les annonces de début de partie ou la fin d\'un round) sans regarder l\'écran. Remarque : cela ne fonctionnera pas si votre téléphone est en mode silencieux.',
  'تم تشغيل نطق أحداث اللعبة.': 'Énonciation des événements du jeu activée.',
  'تم إيقاف نطق أحداث اللعبة.': 'Énonciation des événements du jeu désactivée.',
  'نطق اسم المتحدث عند تبديل المايك':
      'Énoncer le nom de l\'orateur lors du basculement du micro',
  'سيتم نطق اسم اللاعب. هذا الخيار مفيد في حال كنت لا تنظر إلى الشاشة لمعرفة من بدأ يتحدث ومن أنهى حديثه. لو قمت أنت بالضغط فلن يتم النطق لأنك من قام بالعملية وليس غيرك.': 'Le nom du joueur sera énoncé. Cette option est utile si vous ne regardez pas l\'écran pour savoir qui a commencé et fini de parler. Si vous appuyez vous-même, il ne sera pas énoncé car vous avez effectué l\'action.',
  'تم تشغيل نطق أسماء المتحدثين.': 'Énonciation des noms des orateurs activée.',
  'تم إيقاف نطق أسماء المتحدثين.':
      'Énonciation des noms des orateurs désactivée.',
  'المواجهة': 'Le duel',
  'تعادل': 'Égalité',
  'تم الاختيار': 'Choix fait',
  'خسارة': 'Défaite',
  'ضربات': 'Coups',
  'فوز!': 'Victoire !',
  'يفكّر...': 'En réflexion...',
  // كتلة مفاتيح كرة الهدف/الإعدادات نُقلت إلى `strings/goalball_start_settings.dart`
  // (٢٠٢٦-٠٩-٢٦): كانت هنا في خريطة تُبثّ **متأخّرة**، فتفوز على الخريطة المالكة
  // وتختطف قيمتها — ووقع ذلك فعلًا مع `'اختر زميلك في الفريق'`.
  'تحدي اللغات وقواعدها': 'Défi des Langues & Grammaire',
  '{count} جولات': '{count} manches',
  '{sec} ثانية': '{sec} secondes',
  'اختر عدد الجولات': 'Choisir le nombre de manches',
  'اختر لغة التحدي': 'Choisir la langue du défi',
  'اختر مجال الأسئلة': 'Choisir le domaine des questions',
  'اختر مهلة السؤال': 'Choisir le délai de la question',
  'اللعبة جارية بالفعل.': 'Le jeu est déjà en cours.',
  'اللغة المختارة حالياً: {lang}': 'Langue actuellement sélectionnée : {lang}',
  'بدء المباراة متاح لمالك الغرفة فقط.':
      'Le démarrage de la partie est réservé au propriétaire de la salle.',
  'تحتاج اللعبة إلى لاعبين اثنين على الأقل لبدء المباراة.':
      'Le jeu nécessite au moins deux joueurs pour démarrer.',
  'تحدي اللغات': 'Défi des langues',
  'تحدي اللغات ({lang})': 'Défi des langues ({lang})',
  'تعذر تنفيذ الإجراء: {msg}': 'Impossible d\'exécuter l\'action : {msg}',
  'تم اختياره': 'Sélectionné',
  'تم الوصول للحد الأقصى للاعبين (4 لاعبين).':
      'Nombre maximal de joueurs atteint (4 joueurs).',
  'جاري تجهيز السؤال الأول...': 'Préparation de la première question...',
  'عدد الجولات ونقاط البقاء': 'Nombre de manches et points de survie',
  'مجال الأسئلة': 'Domaine des questions',
  'مهلة السؤال': 'Délai de réponse',
  'اختيار البوت': 'Choisir le bot',
  'منح صلاحية إدارة المباريات':
      'Accorder l\'autorisation de gestion des matchs',
  'سحب صلاحية إدارة المباريات':
      'Révoquer l\'autorisation de gestion des matchs',
  'مدير المباريات': 'Gestionnaire de matchs',
  'تم منح صلاحية إدارة المباريات لـ {name}':
      'Autorisation de gestion des matchs accordée à {name}',
  'تم سحب صلاحية إدارة المباريات من {name}':
      'Autorisation de gestion des matchs révoquée de {name}',
  'تم منح {name} صلاحية إدارة المباريات.':
      'L\'autorisation de gestion des matchs a été accordée à {name}.',
  'تم منحك صلاحية إدارة المباريات.':
      'L\'autorisation de gestion des matchs vous a été accordée.',
  'تم سحب صلاحية إدارة المباريات من {name}.':
      'L\'autorisation de gestion des matchs a été retirée à {name}.',
  'تم سحب صلاحية إدارة المباريات منك.':
      'L\'autorisation de gestion des matchs vous a été retirée.',
  'بدء اللعبة متاح لمالك الغرفة أو مدير المباريات فقط.': 'Le démarrage du jeu n\'est disponible que pour le propriétaire de la salle ou le gestionnaire de matchs.',
  'بدء المباراة ({lang})': 'Démarrer le match ({lang})',
  'تم اختيار: {lang}': 'Sélectionné : {lang}',
  'العربية': 'Arabe',
  'الإنجليزية': 'Anglais',
  'الفرنسية': 'Français',
  'الإسبانية': 'Espagnol',
  // ── Traductions manquantes (apparaissaient en arabe) ──
  'تعذر إرسال الرسالة، قد تكون الكتابة مقيدة في هذه الغرفة.': "Impossible d'envoyer le message. L'écriture est peut-être restreinte dans ce salon.",
  'تعذر إرسال الرسالة. تحقق من الاتصال ثم حاول مرة أخرى.':
      "Impossible d'envoyer le message. Vérifiez votre connexion et réessayez.",
  'تم حذف التذكرة، لكن تعذر حذف {count} مقطع دليل صوتي من الخادم. أبلغ الإدارة.': "Le ticket a été supprimé, mais {count} clip(s) de preuve vocale n'ont pas pu être supprimés du serveur. Veuillez contacter l'administration.",
  'لا يمكنك حظر حسابك.': "Vous ne pouvez pas bloquer votre propre compte.",
  'لا يمكن حظر حساب مشرف. أزل صفة الإدارة عنه أولاً إن لزم.': "Un compte administrateur ne peut pas être bloqué. Retirez d'abord son rôle d'administrateur si nécessaire.",
  'أحدث {count} مستخدم (القائمة مقتطعة)':
      '{count} derniers utilisateurs (liste tronquée)',
  'دليل صوتي ({count})': 'Preuve vocale ({count})',
  'حذف التذكرة نهائياً؟': 'Supprimer définitivement le ticket ?',
  'ستُحذف التذكرة من قاعدة البيانات. لا يمكن التراجع.': "Le ticket sera supprimé de la base de données. Cette action est irréversible.",
  'ستُحذف التذكرة ومقاطع دليلها الصوتي ({count}) من الخادم. لا يمكن التراجع.': "Le ticket et ses {count} clip(s) de preuve vocale seront supprimés du serveur. Cette action est irréversible.",
  'نعم، احذف': 'Oui, supprimer',
  'تم حذف التذكرة ودليلها.': 'Le ticket et ses preuves ont été supprimés.',
  'تم حذف التذكرة، لكن تعذر حذف {count} مقطع دليل من الخادم. أعد المحاولة أو أبلغ المطوّر.': "Le ticket a été supprimé, mais {count} clip(s) de preuve n'ont pas pu être supprimés du serveur. Réessayez ou contactez le développeur.",
  'تعذر حذف التذكرة': 'Impossible de supprimer le ticket',
  'حذف التذكرة ودليلها': 'Supprimer le ticket et les preuves',
  'انتهت جلستك. سجّل الدخول ثم حاول مرة أخرى.':
      'Votre session a expiré. Veuillez vous connecter et réessayer.',
  'تعذر تنفيذ أمر البوت الآن. أعد المحاولة بعد لحظة.': "Impossible d'exécuter la commande du bot maintenant. Veuillez réessayer dans un instant.",
  'إعدادات مشاركة صوت الهاتف': "Paramètres de partage audio du téléphone",
  'عدد الجولات {rounds}، أطول سلسلة صدّات {streak}.':
      'Manches : {rounds}, plus longue série de blocages : {streak}.',
  'أول من يصل إلى {n} أهداف': 'Premier à atteindre {n} buts',
  'سقف الأهداف': 'Limite de buts',
  'بين {min} و{max} حرفاً.': 'Entre {min} et {max} caractères.',
  'العنوان يجب أن يكون بين {min} و{max} حرفاً.':
      'Le titre doit comporter entre {min} et {max} caractères.',
  'الوصف يجب أن يكون بين {min} و{max} حرفاً.':
      'La description doit comporter entre {min} et {max} caractères.',
  'مسح البحث': 'Effacer la recherche',
  'الغرفة ممتلئة (الحد الأقصى 10 أعضاء).':
      'La salle est pleine (maximum 10 membres).',
  'محاولات كثيرة جداً. يرجى الانتظار قليلاً ثم المحاولة مرة أخرى.':
      'Trop de tentatives. Veuillez patienter un moment puis réessayer.',
  'كلمة المرور غير صحيحة.': 'Mot de passe incorrect.',
  'يلزم تأكيد هويتك من جديد قبل إتمام هذا الإجراء.':
      'Veuillez confirmer votre identité à nouveau avant d\'effectuer cette action.',
  'انتهت صلاحية طلب الاستئذان.': 'La demande d\'accès a expiré.',
  'الشروط': 'Conditions',
  'تعذر فتح الشروط. حاول مرة أخرى.':
      'Impossible d\'ouvrir les conditions. Veuillez réessayer.',
  'تعذر إرسال الدعوة بسبب رفض الصلاحية أو اختلاف وقت الجهاز.':
      'Impossible d’envoyer l’invitation en raison d’un refus d’autorisation ou d’un décalage d’horloge de l’appareil.',
  'تعذر إرسال الدعوة. حاول مرة أخرى.':
      'Impossible d’envoyer l’invitation. Veuillez réessayer.',
  'قام مالك الغرفة بمنعك من الكتابة في الدردشة.':
      'Le propriétaire du salon vous a bloqué l’écriture dans le chat.',
  'سمح مالك الغرفة لك بالكتابة في الدردشة.':
      'Le propriétaire du salon vous a autorisé à écrire dans le chat.',
  'تأهلت إلى المرحلة الخامسة النهائية!':
      'Vous êtes qualifié pour la cinquième phase finale !',
  'تأهل {player} إلى المرحلة الخامسة النهائية':
      '{player} s’est qualifié pour la cinquième phase finale',
  'تحرّر حجز المواجهة': 'La réservation d’affrontement a été libérée',
  'الهجوم متاح الآن': 'L’attaque est maintenant disponible',
  'الهدف بعيد عنك — اقترب حتى عشرة أمتار ثم اهجم':
      'La cible est trop loin — approchez-vous à moins de 10 mètres puis attaquez',
  'التفت نحو الهدف — تحرّك خطوة في اتجاهه ثم اهجم':
      'Tournez-vous vers la cible — avancez d’un pas dans sa direction puis attaquez',
  'حجز المواجهة': 'Réserver l’affrontement',
  'علم النفس والعلوم السلوكية': 'Psychologie et sciences comportementales',
  'لا يمكنك فتح الميكروفون لوحدك في الغرفة.':
      'Vous ne pouvez pas activer votre microphone lorsque vous êtes seul dans le salon.',
  'أصبحت وحدك في الغرفة، تم إيقاف القناة الصوتية.':
      'Vous êtes seul dans le salon ; le canal vocal a été désactivé.',
  'اختر قسم علم النفس السلوكي': 'Choisir la section de psychologie',
  'الذكاء الاصطناعي والحاسوب': 'Intelligence Artificielle & Informatique',
  'شامل — كل أقسام علم النفس': 'Toutes les sections — Psychologie',
  'علم النفس السلوكي': 'Psychologie comportementale',
  'الشخصية والفروق الفردية': 'Personnalité et différences individuelles',
  'العادات وتغيير السلوك': 'Habitudes et changement de comportement',
  'التأثير والإقناع': 'Influence et persuasion',
  'علم النفس المظلم والتلاعب': 'Psychologie sombre et manipulation',
  'التحيزات المعرفية واتخاذ القرار': 'Biais cognitifs et prise de décision',
  'المشاعر والدافعية': 'Émotions et motivation',
  'علم النفس الاجتماعي': 'Psychologie sociale',
  'اللاعب المختار غير صالح لهذه العملية.':
      'Le joueur sélectionné n’est pas éligible pour cette action.',
  'هذا التأثير ما يزال نشطاً الآن.': 'Cet effet est encore actif.',
  'الحد الأقصى للاعبين في جزيرة الظلام 4 لاعبين. حوّل لاعبين إضافيين إلى متفرجين أو اطرد بوتاً أولاً.':
      'Île des Ténèbres accepte 4 joueurs actifs maximum. Passez des joueurs en spectateur ou expulsez un bot d’abord.',
  'جارٍ إرسال أمر بدء المباراة.':
      'Envoi de la demande de démarrage de la partie.',
  'لا يمكن تغيير وضع المتفرج أثناء المباراة الجارية.':
      'Impossible de modifier le mode spectateur pendant une partie en cours.',
  'انتظر ثانيتين ثم اهجم': 'Attendez deux secondes, puis attaquez',
  'عكس الاتجاه': 'Faire demi-tour',
  'تواجه الأمام الآن': 'Vous faites maintenant face vers l’avant',
  'تواجه الخلف الآن': 'Vous faites maintenant face vers l’arrière',
  'انتهى الاشتباك': 'L’affrontement est terminé',
  'بدأ الاشتباك مع {runner}، اسحب للأسفل للهجوم':
      'Affrontement commencé avec {runner}, balayez vers le bas pour attaquer',
  'اشتبك الحارس مع {runner}!': 'La Gardienne a engagé {runner} !',
  'الهارب {runner} تلقّى الضربة {strike}':
      'Le fugitif {runner} a subi le coup {strike}',
  'أنقذت {runner} ونقلته إلى المنطقة الآمنة':
      'Vous avez secouru {runner} et l’avez déplacé vers la zone sûre',
  'تم إنقاذ الهارب {runner} إلى المنطقة الآمنة':
      'Le fugitif {runner} a été secouru vers la zone sûre',
  'اختفى {player} لمدة دقيقة':
      '{player} a activé l’invisibilité pendant 1 minute',
  'فعّل {player} زيادة السرعة لمدة دقيقتين':
      '{player} a activé l’accélération pendant 2 minutes',
  'اكتمل الحد الأقصى للاعبين في هذه المباراة':
      'Le nombre maximum de joueurs pour cette partie est atteint',
  'لا يوجد بوت متاح للاستبدال الآن':
      'Aucun bot disponible pour un remplacement pour le moment',
  'لا يمكن تنفيذ الاستبدال لهذا اللاعب الآن':
      'Ce joueur n’est pas éligible au remplacement pour le moment',
  'المباراة قيد التشغيل بالفعل': 'La partie est déjà en cours',
  'لا يمكن إضافة بوت أثناء المباراة الجارية':
      'Impossible d’ajouter un bot pendant une partie en cours',
  'لا يمكن إزالة بوت أثناء المباراة الجارية':
      'Impossible de retirer un bot pendant une partie en cours',
  'لم يتم العثور على البوت المطلوب': 'Le bot demandé est introuvable',
  'هذا البوت غير محظور في هذه الغرفة': 'Ce bot n’est pas banni dans ce salon',
  'الغرفة ممتلئة ولا يمكن إضافة المزيد':
      'Le salon est plein et ne peut plus accepter de membres',
  'تعذر الانضمام إلى المباراة ببيانات غير صالحة':
      'Impossible de rejoindre la partie avec des données invalides',
  'هذا التأثير مفعل لديك بالفعل': 'Cet effet est déjà actif pour vous',
  'يجب الانضمام إلى الغرفة أولاً': 'Vous devez d’abord rejoindre le salon',
  'رسالة غير صالحة من الخادم': 'Message invalide reçu du serveur',
  'اضغط مرتين لإلغاء فتح الصندوق':
      'Appuyez deux fois pour annuler l’ouverture du ravitaillement',
  'الأمام': 'Avant',
  'الخلف': 'Arrière',
  'الموقع: المنطقة {region}، {distance} متر، الاتجاه: {direction}':
      'Position : zone {region}, {distance} m, orientation : {direction}',
  'تهدئة الهجوم: {seconds} ثانية': 'Recharge d’attaque : {seconds} s',
  'أنت الهارب الوحيد في هذه المرحلة':
      'Vous êtes le seul fuyard dans cette phase',
  'لا يوجد تأثير مفعّل حالياً': 'Aucun effet actif pour le moment',
  'فك قفل صندوق الإمداد': 'Déverrouiller la caisse de ravitaillement',
  'تأثير السرعة مفعّل': 'Effet de vitesse actif',
  'تأثير الاختفاء مفعّل': 'Effet d’invisibilité actif',
  'سطح اللعب الكامل بالإيماءات': 'Surface de jeu tout-gestes',
  'اسحب بإصبع للعب، وبإصبعين للاستعلام وعكس الاتجاه، وانقر مرتين أو اضغط مطولاً للتنفيذ.':
      'Glissez à un doigt pour jouer, à deux doigts pour consulter et tourner, ou double-tapez et maintenez pour agir.',
  'اضغط مطولاً لفتح صندوق الإمداد':
      'Maintenez appuyé pour ouvrir la caisse de ravitaillement',
  'جارٍ فك القفل... {percent}%': 'Déverrouillage... {percent}%',
  'إصبع واحد: الحركة والبطاقات والوضع':
      '1 doigt : Déplacement, cartes et mode',
  'إصبعان: رادار · رفاق · عكس اتجاه · حجز/تأثير':
      '2 doigts : Radar · Alliés · Demi-tour · Duel/Effet',
  'نقر مرتين: قراءة الحالة · ضغط مطول: فتح الإمداد':
      'Double tap : Lire l’état · Appui long : Ouvrir caisse',
  'اسحب للأسفل أو انقر مرتين للنزول من الطائرة':
      'Glissez vers le bas ou double-tapez pour sauter de l’avion',
  'اشتباك! لا تستطيع الحركة. هجمتك المضادة تردّ الحارس 5 أمتار — اسحب للأسفل للهجوم':
      'Engagé ! Impossible de bouger. Votre contre-attaque repousse la gardienne de 5 mètres — glissez vers le bas pour attaquer',
  'أمسكت بـ {runner} في الاشتباك! اسحب للأسفل للهجوم':
      'Vous avez bloqué {runner} en combat ! Glissez vers le bas pour attaquer',
  'نجحت الهجمة المضادة! اندفع الحارس 5 أمتار للخلف وانفك الاشتباك':
      'Contre-attaque réussie ! La gardienne a reculé de 5 mètres et l’engagement est rompu',
  'أصابك الهارب! تراجعت 5 أمتار للخلف وانفك الاشتباك':
      'Le fuyard vous a touché ! Vous reculez de 5 mètres et l’engagement prend fin',
  'فكّ {runner} الاشتباك بهجمة مضادة!':
      '{runner} s’est libéré grâce à une contre-attaque !',
  'دليل الإيماءات السريع': 'Guide rapide des gestes',
  'إصبع واحد: أعلى وأسفل ويسار حسب الوضع، ويمين لتبديل الدفاع والهجوم. إصبعان: أعلى للرادار، أسفل للرفاق أو التأثير، يسار لعكس الاتجاه، يمين لحجز المواجهة أو وقت التأثير. نقر مرتين لقراءة الحالة، وضغط مطول لفتح صندوق الإمداد عند الاقتراب.':
      'Un doigt : haut, bas et gauche agissent selon le mode, droite bascule défense et attaque. Deux doigts : haut pour le radar, bas pour les alliés ou le minuteur, gauche pour demi-tour, droite pour réserver le duel ou lire l’effet actif. Double tap lit l’état, appui long ouvre une caisse proche.',
  'نقر مرتين: قراءة الحالة · ضغط مطول: الإمداد أو الدليل':
      'Double tap : Lire l’état · Appui long : Caisse ou Guide',
  'كرة الهدف لعبة رياضية صوتية سريعة، تُلعب 1 ضد 1 أو 2 ضد 2 (ويمكن اللعب ضد بوت). الهدف هو تسجيل عدد الأهداف المطلوب قبل الخصم أو تحقيق أعلى نتيجة في نمط الأهداف الحرة عبر رمي الكرة في اتجاه يعجز المدافع عن صده بالصوت.':
      'Goalball est un sport audio rapide en 1 contre 1 ou 2 contre 2 (ou contre un bot). Marquez le score cible avant l’adversaire, ou terminez en tête en mode Buts libres, en lançant la balle hors de portée de l’arrêt sonore adverse.',
  'قبل البدء والأدوار والفرق': 'Avant de commencer, rôles et équipes',
  'يبدأ المالك المباراة في الفردي عند وجود لاعبين نشطين فقط (أو لاعب وبوت عادي أو صعب)، وفي وضع الفرق 2 ضد 2 عند وجود أربعة لاعبين نشطين مع اختيار الزميل. كل عضو زائد يفعّل وضع المتفرج أو يحوّله المالك دون التأثير في الدردشة الصوتية، كما يستطيع المالك استبدال لاعب منقطع بمتفرج مؤهل.':
      'Le propriétaire lance le 1 contre 1 avec exactement deux joueurs actifs (ou un joueur et un bot normal/difficile), ou le mode équipe 2 contre 2 à quatre joueurs actifs en choisissant un coéquipier. Les membres en trop passent en spectateur sans couper la voix, et un absent peut être remplacé.',
  'أنماط المباراة واللعب في نفس الجهة': 'Modes de jeu et jeu du même côté',
  'يمكن للمالك اختيار سقف أهداف (3 أو 5 أو 7 أو 10 أهداف) أو نمط الأهداف الحرة المؤقت من 1 إلى 30 دقيقة. في النمط القياسي يلعب الطرف الأول من اليسار والطرف الثاني من اليمين، أما عند تفعيل «اللعب في نفس الجهة» (اليمنى أو اليسرى) فيتشارك الطرفان نفس جهة التحضير ويرميان كرة الوسط نحو الاتجاه المعاكس لها.':
      'Choisissez un objectif de buts (3, 5, 7 ou 10) ou le mode Buts libres chronométré de 1 à 30 minutes. En mode standard, le camp 1 joue à gauche et le camp 2 à droite ; avec Même côté (Droite ou Gauche), les deux préparent du même côté et lancent au centre à l’opposé.',
  'التحضير والرمي والدفاع ومهلة اللعب': 'Préparation, lancer, défense et chronomètre',
  'التحضير إلزامي قبل كل رمية ولا تُقبل الرمية بدونه. بعد إطلاق الكرة إلى الأعلى أو الأسفل أو الوسط، يسمع المدافع اتجاه الكرة صوتياً ويجب أن يسحب للصدّ نحو الاتجاه المطابق خلال نافذة الدفاع الأخيرة. لدى حامل الكرة مهلة 22 ثانية للرمي مع تحذير مسموع قبل نهايتها بـ 5 ثوانٍ، وإن انتهت تُرمى الكرة تلقائياً.':
      'La préparation est obligatoire avant chaque lancer. Après un lancer Haut, Bas ou Centre, le défenseur entend la direction et doit glisser pour bloquer dans la dernière fenêtre. Le porteur dispose de 22 secondes avec un avertissement sonore à 5 secondes avant le lancer automatique.',
  'الصوت والنطق وفقد الاتصال والنهاية': 'Audio, alertes vocales, coupures et fin',
  'اللعبة مصممة بالصوتيات المجسمة أولاً دون كلام مزدحم أثناء الرالي؛ ومن أراد نطق التنبيهات الحرجة (الصد الخاطئ، تحذير 5 ثوانٍ، النتيجة، وفقد الاتصال) يفعّله من إعدادات التطبيق. عند انقطاع حامل الكرة تُحفظ الكرة باسمه 45 ثانية قبل الرمي التلقائي، ويمكن للجميع قراءة النتيجة أو الإيقاف المؤقت من إجراءات الغرفة. تنتهي المباراة عند بلوغ سقف الأهداف أو انتهاء الوقت في الأهداف الحرة مع إعلان الفوز والخسارة.':
      'Goalball privilégie le son stéréo sans voix parasite durant l’action ; des alertes vocales critiques optionnelles s’activent dans Paramètres. En cas de déconnexion du porteur, la balle reste gardée 45 secondes avant lancer auto ; score et pause sont accessibles via Actions de salle.',
  'الاختصارات والإيماءات': 'Raccourcis et gestes',
  'لأسرع استجابة لحظية، أوقف TalkBack أو VoiceOver قبل بدء اللعب لأن اللعبة تعتمد على سحبات إصبع واحد المباشرة بدقة مليمترية تمنع التباس قوس الإصبع.\nالنمط القياسي (تحضير ثم رمي): الطرف الأول (اليسار) يسحب لليسار للتحضير ثم يرمي لليمين (الوسط) أو للأعلى أو للأسفل. الطرف الثاني (اليمين) يسحب لليمين للتحضير ثم يرمي لليسار (الوسط) أو للأعلى أو للأسفل.\nنمط نفس الجهة: يسحب اللاعبان نحو الجهة المختارة (اليسرى أو اليمنى) للتحضير، ثم نحو الجهة المعاكسة لرمي الوسط أو للأعلى أو للأسفل.\nالصدّ الدفاعي: اسحب للأعلى لصدّ كرة الأعلى، وللأسفل لصدّ كرة الأسفل، ولجهتك الدفاعية المعاكسة لرمي الوسط (يمين الأول يصدّه الثاني يساراً، ويسار الثاني يصدّه الأول يميناً، وفي نفس الجهة يُصدّ بالاتجاه المعاكس للجهة المشتركة).\nلا توجد إيماءات إصبعين على الهاتف في كرة الهدف؛ لقراءة النتيجة أو إيقاف المباراة افتح قائمة إجراءات الغرفة.\nللوحة المفاتيح الخارجية: السهم الأسفل يرمي للأسفل أو يصد للأسفل، والسهم الأعلى يرمي للأعلى أو يصد للأعلى؛ أما السهم الأيمن والأيسر فيتبعان جهتك للتحضير أولاً عند حمل الكرة (اليسار للأول واليمين للثاني، أو الجهة المختارة في نفس الجهة) ثم السهم المعاكس لرمي الوسط، وأثناء طيران الكرة يصدّان في الاتجاه نفسه مباشرة.':
      'Pour une réactivité maximale, désactivez TalkBack ou VoiceOver avant de jouer car le terrain lit des glissements directs à un doigt calibrés au millimètre.\nMode standard (préparer puis lancer) : Camp 1 (gauche) glisse à gauche pour préparer puis lance à droite (Centre), en haut ou en bas ; Camp 2 (droite) glisse à droite puis lance à gauche (Centre), en haut ou en bas.\nMode même côté : les deux joueurs préparent vers le côté choisi (Gauche ou Droite) puis lancent au Centre vers l’opposé, ou en haut/en bas.\nParade : glissez vers le haut contre haut, vers le bas contre bas, et vers votre côté opposé contre le Centre (droite du J1 parée à gauche, gauche du J2 parée à droite, et en mode même côté parée à l’opposé du côté partagé).\nAucun geste à deux doigts sur téléphone en Goalball ; ouvrez Actions de salle pour lire le score ou mettre en pause.\nClavier externe : Flèche Bas lance ou pare en bas, Flèche Haut lance ou pare en haut ; Flèche Gauche et Flèche Droite suivent votre camp pour préparer d’abord avec la balle (Gauche pour Camp 1, Droite pour Camp 2, ou le côté choisi en mode Même côté) puis la flèche opposée lance au Centre, tandis qu’en défense elles parent directement dans leur sens.',
  '99 لعبة بطاقات استراتيجية صوتية تعتمد على الحساب السريع والضغط على الخصوم. في دورك تلعب بطاقة لتغيير المجموع المشترك بين اللاعبين؛ والهدف هو إصابة 33 أو 66 أو 99 بدقة لمعاقبة الآخرين دون تجاوز 99.':
      '99 est un jeu de cartes audio stratégique basé sur le calcul rapide et la pression. À votre tour, jouez une carte pour ajuster le total commun en visant exactement 33, 66 ou 99 pour pénaliser vos rivaux sans dépasser 99.',
  'قبل بدء الجولة والفرق 2 ضد 2': 'Avant de commencer et équipes 2 contre 2',
  'يبدأ مالك الغرفة الجولة عند وجود لاعبين نشطين من 2 إلى 8 لاعبين، ويحدد نقاط البداية من 1 إلى 30 بالتساوي. عند وجود 4 لاعبين نشطين فقط يمكنه اختيار اللعب الفردي أو وضع الفرق 2 ضد 2 باختيار زميله؛ حيث يشترك الفريق في النقاط والخسارة ولا يتتالى دوران لنفس الفريق، وعند لعب Jack يتخطى المنافس التالي مباشرة إلى زميله.':
      'Le propriétaire lance la manche avec 2 à 8 joueurs actifs et choisit de 1 à 30 points initiaux. Avec exactement 4 joueurs, le mode 2 contre 2 est possible : points et pénalités partagés, jamais deux tours consécutifs pour la même équipe, et le Valet (Jack) saute l’adversaire pour passer directement à votre coéquipier.',
  'اليد والدور ومهلة اللعب': 'Main, tours et délai de jeu',
  'تحمل يد كل لاعب 3 بطاقات خاصة لا يراها غيره، وعند لعب أي بطاقة تصله بطاقة بديلة فوراً من الحزمة المكونة من 48 بطاقة (من دون Queen)، ويُعاد خلط الأوراق تلقائياً عند نفاد الحزمة. لدى اللاعب مهلة 22 ثانية للعب في دوره قبل تدخل الانتهاء التلقائي، بينما يرى ويسمع الجميع آخر بطاقة لُعبت والمجموع والدور.':
      'Chaque joueur détient 3 cartes privées remplacées aussitôt depuis un paquet de 48 cartes (sans Dames) remélangé automatiquement une fois vide. Chaque tour dure 22 secondes maximum, et tout le monde voit et entend la carte jouée, le total et le joueur actif.',
  'البطاقات العادية والخاصة': 'Cartes normales et spéciales',
  'البطاقات 3 إلى 8 تضيف قيمتها مباشرة، وبطاقة 9 تحفظ المجموع دون تغيير، وبطاقة King تضيف 10. أما البطاقات الخاصة: Ace يضيف 1 أو 11 حسب اختيارك؛ بطاقة 10 تضيف 10 أو تطرح 10 بشرط ألا ينزل المجموع تحت الصفر؛ بطاقة 2 تضاعف المجموع عادة، لكنها تنصفه إذا كان المجموع زوجياً وأكبر من 49؛ بطاقة 4 تضيف 4 وتعكس اتجاه اللعب؛ وJack يضيف 10 ويتخطى اللاعب التالي.':
      'De 3 à 8 ajoutent leur valeur, 9 garde le total (+0) et Roi ajoute 10. Spéciales : As ajoute +1 ou +11 au choix ; 10 ajoute +10 ou retire -10 sans jamais descendre sous 0 ; 2 double le total, ou le divise par deux s’il est pair et supérieur à 49 ; 4 ajoute +4 et inverse le sens ; Valet ajoute +10 et saute le joueur suivant.',
  '33 و66 و99 والعقوبات والفوز': 'Paliers 33, 66, 99, pénalités et victoire',
  'بلوغ 33 أو 66 بدقة يخصم نقطة واحدة من جميع الخصوم ويستمر اللعب، وبلوغ 99 بدقة يخصم نقطتين من جميع الخصوم وتنتهي الجولة. بالمقابل، تجاوز 33 أو 66 يخصم نقطة واحدة من المتجاوز، وتجاوز 99 يخصم نقطتين (أو 3 نقاط إذا كان التجاوز ببطاقة 2) ثم تنتهي الجولة. كل من يصل رصيده إلى صفر يُقصى، وآخر لاعب أو فريق متبقٍ هو الفائز.':
      'Atteindre exactement 33 ou 66 retire 1 point à tous les adversaires ; atteindre 99 retire 2 points aux adversaires et clôt la manche. Dépasser 33 ou 66 vous coûte 1 point, et dépasser 99 vous coûte 2 points (ou 3 avec un 2) puis termine la manche. À zéro point, c’est l’élimination ; le dernier survivant gagne.',
  'البوتات والمتفرجون وإدارة الغرفة': 'Bots, spectateurs et gestion de salle',
  'يستطيع المالك قبل البدء إضافة بوت عادي أو صعب، واستبدال لاعب منقطع، أو إيقاف الجولة مؤقتاً واستئنافها مع حفظ المجموع والأدوار. المتفرجون يستمعون ويشاهدون الجو العام دون أن تدخل نقاطهم أو أوراقهم في اللعب.':
      'Avant de débuter, le propriétaire peut ajouter un bot normal ou difficile, remplacer un joueur absent ou mettre la manche en pause tout en gardant total et ordre. Les spectateurs observent sans cartes ni points.',
  'لعب البطاقات: في دورك اضغط على أي بطاقة من بطاقاتك الثلاث لتنفيذها فوراً؛ وعند اختيار Ace أو 10 تظهر نافذة لاختيار +1/+11 أو +10/-10 (مع إخفاء -10 تلقائياً إذا كان المجموع أقل من 10).\nالإيماءات السريعة (بإصبع واحد عند إيقاف قارئ الشاشة، أو بإصبعين عند تشغيل TalkBack / VoiceOver) لقراءة الحالة دون تغيير البطاقة أو الدور:\nالسحب للأعلى: يعلن اسم اللاعب الذي عليه الدور الآن.\nالسحب لليمين: يعلن المجموع المشترك الحالي.\nالسحب لليسار: يعلن نقاط جميع اللاعبين أو الفريقين.\nللوحة المفاتيح الخارجية: استعمل الأرقام 1 و2 و3 للعب البطاقة الأولى أو الثانية أو الثالثة في يدك (وللاختيار داخل نافذة Ace أو 10)، وسهم الأعلى لمعرفة الدور، وسهم اليمين للمجموع الحالي، وسهم اليسار لنقاط الجميع.':
      'Jouer une carte : à votre tour touchez l’une de vos 3 cartes ; As et 10 proposent +1/+11 ou +10/-10 (-10 est masqué si le total est inférieur à 10).\nGestes rapides (1 doigt sans lecteur d’écran, ou 2 doigts avec TalkBack / VoiceOver activé) sans passer le tour :\nGlisser vers le haut : annonce à qui est le tour.\nGlisser vers la droite : annonce le total commun actuel.\nGlisser vers la gauche : annonce les points de tous les joueurs ou équipes.\nClavier externe : appuyez sur 1, 2 ou 3 pour jouer la 1re, 2e ou 3e carte en main (et choisir dans As ou 10), Flèche Haut pour le tour, Flèche Droite pour le total actuel et Flèche Gauche pour les scores.',
  'فكرة اللعبة والبدء:\nمواجهة حماسية بنظام 1 ضد 1 (أو ضد بوت عادي أو صعب) أو 2 ضد 2 تلقائياً عند وجود 4 مشاركين نشطين. يختار المالك نقاط الفوز المطلوبة قبل البدء (1 للموت المفاجئ، 3، 5 قياسي، أو 10 للتحدي الماراثوني)، ويستطيع الأعضاء الإضافيون متابعة الصوت والتعليقات كمتفرجين.\n\nقواعد الجولة والمؤقت والانقطاع:\nمدة كل جولة 10 ثوانٍ فقط لاختيار حركتك: الحجر يهزم المقص، والمقص يهزم الورقة، والورقة تهزم الحجر.\nالتعادل لا يمنح نقاطاً وتُعاد الجولة فوراً. وإن لم تختر قبل انتهاء 10 ثوانٍ، يختار الخادم لك حركة عشوائية تلقائياً.\nإذا تجاهل الجميع 3 جولات متتالية تتوقف المباراة تلقائياً، وعند انقطاع لاعب ينتظره الخادم 25 ثانية مع تجميد المؤقت، كما يمكن للمالك الإيقاف المؤقت أو الاستبدال في أي وقت.\n\nوضع الفرق 2 ضد 2 والحرب النفسية:\nيلعب أربعة مشاركين في فريقين بمبارزتين متوازيتين في كل جولة: الفوز بمبارزتك يمنح نقطة لفريقك، والتعادل لا يمنح شيئاً، وانتهاء الوقت يُخسر صاحبه مبارزته فقط دون الإضرار بزميله.\nإذا اختار الزميلان نفس الحركة يُعلن «تزامن!»، وإذا بلغ الفريقان هدف الفوز معاً تبدأ جولة ذهبية يحسمها أول فريق يحرز نقطة.\nالغرفة الصوتية مفتوحة أثناء اللعب: الخداع وقراءة خصمك صوتياً جزء مشروع من اللعب حتى لحظة الكشف.\n\nالاختصارات والإيماءات:\nاختيار الحركة: اضغط زر حجر أو ورقة أو مقص خلال مهلة 10 ثوانٍ.\nإيماءات قراءة الحالة (تعمل بإصبع واحد عند إيقاف قارئ الشاشة، وبإصبعين عند تشغيل TalkBack / VoiceOver):\n• السحب لليمين أو للأعلى: سماع نتيجة المباراة الحالية بالأرقام وهدف الفوز.\n• السحب لليسار: سماع رقم الجولة الحالية والجولات المتبقية.\n• السحب للأسفل: أثناء الاختيار يسمع الوقت المتبقي واختيارك، وبعد حسم الجولة يسمع تفاصيل الجولة السابقة ومن فاز بها.\n• للوحة المفاتيح الخارجية: اضغط 1 أو R للحجر، و2 أو P للورقة، و3 أو S للمقص؛ واستعمل السهم الأيمن أو الأعلى للنتيجة، والسهم الأيسر للجولة، والسهم الأسفل لحالة الجولة أو نتيجتها السابقة.':
      'Principe et démarrage :\nDuels rapides en 1 contre 1 (ou contre un bot normal/difficile), ou automatiquement en 2 contre 2 à 4 participants actifs. Le propriétaire règle le score cible (1 mort subite, 3, 5 standard ou 10 marathon) et les membres en plus écoutent en spectateurs.\n\nRègles, chronomètre et déconnexion :\nChaque manche dure 10 secondes : la Pierre bat les Ciseaux, les Ciseaux battent le Papier, le Papier bat la Pierre.\nLes égalités ne rapportent rien et rejouent aussitôt. Sans choix en 10 s, le serveur joue au hasard.\nTrois manches ignorées arrêtent la partie, les coupures gèlent le chrono 25 secondes et le propriétaire peut mettre en pause ou remplacer à tout moment.\n\nMode 2 contre 2 et jeu psychologique :\nQuatre joueurs s’affrontent en deux duels parallèles : chaque duel gagné donne 1 point à l’équipe, une égalité vaut zéro et un dépassement de délai ne pénalise que vous.\nSi vos deux coups sont identiques, « Synchro ! » retentit ; une égalité au score cible lance une manche en or décisive.\nLe vocal de salle reste ouvert : le bluff fait partie du jeu jusqu’à la révélation.\n\nRaccourcis et gestes :\nChoisir : appuyez sur Pierre, Papier ou Ciseaux dans les 10 secondes.\nGestes d’état (1 doigt sans lecteur d’écran, ou 2 doigts avec TalkBack / VoiceOver activé) :\n• Glisser à droite ou vers le haut : entendre le score actuel et l’objectif.\n• Glisser à gauche : entendre la manche en cours et les manches restantes.\n• Glisser vers le bas : pendant le choix, temps restant et coup sélectionné ; après résolution, résultat et vainqueur précédents.\n• Clavier externe : appuyez sur 1 ou R pour Pierre, 2 ou P pour Papier, 3 ou S pour Ciseaux ; Flèche Droite ou Haut pour le score, Flèche Gauche pour la manche et Flèche Bas pour l’état ou le résultat précédent.',
  'قواعد صراع العباقرة:\n\n1. اللاعبون والمجالات: تتسع المباراة من 2 إلى 4 متسابقين (بما في ذلك البوتات)، ويختار المالك المجال قبل البدء: المالية الشخصية والاستثمار، أو تحدي اللغات (بالعربية أو الإنجليزية أو الفرنسية أو الإسبانية)، أو علم النفس والعلوم السلوكية (شامل أو أحد مساراته الثمانية)، أو الذكاء الاصطناعي والحاسوب.\n2. مهلة القراءة والإجابة: عند ظهور كل سؤال تُمنح 5 ثوانٍ أولاً لقراءة السؤال فقط قبل فتح الخيارات، ثم يبدأ مؤقت الإجابة المختار (15 أو 20 ثانية)، وتُقرأ الأسئلة والنتائج تلقائياً عبر الصوت الداخلي أو قارئ الشاشة.\n3. تتناسب أرواح البقاء مع عدد الأسئلة: 10 جولات (4 أرواح) · 15 جولة (5 أرواح) · 20 جولة (6 أرواح) · 25 جولة (7 أرواح) · 30 جولة (8 أرواح).\n4. الاحتساب والإقصاء: الإجابة الصحيحة تحافظ على أرواحك دون زيادة أو نقصان، بينما الإجابة الخاطئة أو انتهاء الوقت تخصم روحاً واحدة، ومن يصل رصيده إلى صفر يُقصى نهائياً.\n5. سلسلة العودة: خلال الجولات المحددة فقط، إذا أجاب لاعب أو فريق ناقص الأرواح 4 إجابات صحيحة متتالية يستعيد روحاً واحدة بحد أقصى رصيد البداية، والمُقصى لا يعود.\n6. جولات الحسم (لا تعادل): إذا انتهت الجولات مع تساوٍ في الصدارة تبدأ جولات حسم متواصلة حتى يبقى فائز واحد فقط، وفيها تتوقف ميزة استعادة الأرواح.\n7. وضع الفرق 2 ضد 2 والخصوصية: عند وجود 4 متسابقين يتناوب عضوا كل فريق في مواجهات ثنائية متقاطعة بأرواح مشتركة وسلسلة عودة جماعية، وتُخفى الأسئلة والخيارات كلياً عن الزميلين المنتظرَين حتى يأتي دورهما، كما لا يرى المتفرج ولا يسمع أي سؤال أو نتيجة وتبقى له المحادثة الصوتية فقط.\n\nالاختصارات والإيماءات:\n• الإجابة على السؤال: اضغط أحد الخيارات الثلاثة فور انتهاء ثواني القراءة الخمس.\n• إيماءات التحكم الصوتية (تعمل بإصبع واحد عند إيقاف قارئ الشاشة، وبإصبعين عند تشغيل TalkBack / VoiceOver):\n• السحب لليسار: إعادة قراءة نص السؤال والخيارات الثلاثة صوتياً بالكامل.\n• السحب للأسفل: معرفة الوقت المتبقي للقراءة أو للإجابة.\n• السحب للأعلى: معرفة أرواح البقاء لجميع اللاعبين أو الفريقين وحالة سلسلة العودة.\n• السحب لليمين: معرفة رقم الجولة الحالية أو حالة جولة الحسم.\n• للوحة المفاتيح الخارجية: اضغط 1 أو 2 أو 3 لاختيار الإجابة بعد ثواني القراءة، والسهم الأيسر لإعادة قراءة السؤال والخيارات، والأسفل للوقت المتبقي، والأعلى للأرواح وسلسلة العودة، والأيمن لرقم الجولة.':
      'Règles du Choc des Génies :\n\n1. Joueurs et domaines : La partie accueille 2 à 4 candidats (bots inclus). Le propriétaire choisit Finances personnelles & Investissement, Défi des langues (arabe, anglais, français ou espagnol), Psychologie appliquée (complète ou l’un des 8 parcours) ou IA & Informatique.\n2. Délai de lecture et réponse : Chaque question offre d’abord 5 secondes de lecture avant d’ouvrir les 3 choix, puis lance le minuteur (15 ou 20 secondes), avec lecture vocale automatique.\n3. Vies de survie : 10 manches (4 vies) · 15 manches (5 vies) · 20 manches (6 vies) · 25 manches (7 vies) · 30 manches (8 vies).\n4. Points et élimination : Une bonne réponse conserve vos vies intactes ; une erreur ou un délai expiré retire 1 vie et zéro vie élimine définitivement.\n5. Série de retour : Durant les manches prévues seulement, 4 bonnes réponses consécutives restaurent +1 vie (jusqu’au total initial) ; un joueur éliminé ne revient pas.\n6. Manches décisives (sans égalité) : En cas d’égalité finale, des questions décisives continues départagent jusqu’à un seul vainqueur, sans récupération de vie.\n7. Mode 2 contre 2 et confidentialité : À 4 candidats, les coéquipiers alternent en duels croisés avec vies et série partagées ; questions et choix sont masqués aux coéquipiers en attente et les spectateurs restent limités au chat vocal.\n\nRaccourcis et gestes :\n• Répondre : touchez l’une des 3 propositions après les 5 secondes de lecture.\n• Gestes vocaux (1 doigt sans lecteur d’écran, ou 2 doigts avec TalkBack / VoiceOver activé) :\n• Glisser à gauche : relire entièrement la question et ses 3 propositions.\n• Glisser vers le bas : entendre le temps restant de lecture ou de réponse.\n• Glisser vers le haut : entendre les vies de chaque joueur/équipe et la série de retour.\n• Glisser à droite : entendre le numéro de manche ou le statut décisif.\n• Clavier externe : appuyez sur 1, 2 ou 3 pour répondre après le délai de lecture, Flèche Gauche pour relire question et choix, Flèche Bas pour le temps restant, Flèche Haut pour les vies et la série, et Flèche Droite pour la manche.',
};
