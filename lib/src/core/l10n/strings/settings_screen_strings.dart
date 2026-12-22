// نصوص شاشة الإعدادات التي كانت **تسقط إلى العربية بصمت** في en/fr/es.
//
// **كيف اكتُشفت:** بتدقيق يقرأ كل مفتاح عربي يُمرَّر إلى `text(...)` في `lib/`
// ويسأل المعجم الحقيقي (`AppStrings.forLanguageCode(code).text(key) != key`).
// فوجد **١١٨٢** مفتاحاً مستعملاً، منها **١٢** بلا ترجمة — كلها في
// `settings_screen.dart`: أسماء المظاهر وتأكيدات تبديلها، وجودة المايك،
// وسياسة من يمكنه الانضمام.
//
// **والأثر على اللاعب:** من اختار الإنجليزية أو الفرنسية أو الإسبانية كان يرى
// ويسمع **نصّاً عربياً** في وسط قائمة إعدادات بلغته — بلا خطأ بناء ولا استثناء.
//
// **والمفاتيح مُدرَجة كما تُستعمل حرفياً في الشاشة** (المطابقة في
// `AppStrings.text` تامة)، ومنها مفتاح مبنيّ من نصّين متجاورين في المصدر
// (`'أقل راحة للعين ولكن بتباين عالٍ جداً. '` + `'خيار جيد لضعاف البصر
// والمكفوفين.'`) — فالمفتاح هنا **مدمج كما تدمجه Dart**، وإلا سقط إلى العربية.
//
// ويحرس ذلك `test/imported_games/dark-island/panel_strings_coverage_contract_test.dart`
// لألواح الألعاب، والتدقيق نفسه يُعاد تشغيله على `lib/` كاملاً بعد أي إضافة.

const englishSettingsScreenStrings = {
  'اختر مظهرك المفضل. الوضع الافتراضي داكن.':
      'Choose your preferred appearance. The default is dark.',
  'الحالي:': 'Current:',
  'الوضع الداكن الافتراضي': 'Default dark mode',
  'الوضع الفاتح': 'Light mode',
  'عالي التباين الفاتح': 'Light high contrast',
  'أقل راحة للعين ولكن بتباين عالٍ جداً. خيار جيد لضعاف البصر والمكفوفين.':
      'Less comfortable for the eye, but with very high contrast. A good choice for the visually impaired and blind users.',
  'تم التبديل للمظهر الداكن.': 'Switched to dark mode.',
  'تم التبديل للمظهر الفاتح.': 'Switched to light mode.',
  'تم التبديل لنمط التباين العالي.': 'Switched to high contrast mode.',
  'اختر جودة المايك': 'Choose microphone quality',
  'من يمكنه الانضمام إليك': 'Who can join you',
  'يحدد من تظهر غرفته ضمن غرف الأصدقاء للالتحاق السريع.':
      'Controls whose rooms appear among friends rooms for quick join.',
  'سياسة الخصوصية': 'Privacy Policy',
  'عرض سياسة الخصوصية على المتصفح.': 'View the privacy policy in your browser.',
  'تعذر فتح سياسة الخصوصية. حاول مرة أخرى.':
      'Unable to open the privacy policy. Please try again.',
  'إظهار نص الرسالة في الإشعارات': 'Show message text in notifications',
  'عند الإيقاف يظهر «لديك رسالة جديدة» فقط، دون نص الرسالة، حتى على شاشة القفل.':
      'When disabled, only "You have a new message" is shown, without the message text, even on the lock screen.',
};

const frenchSettingsScreenStrings = {
  'اختر مظهرك المفضل. الوضع الافتراضي داكن.':
      'Choisissez votre apparence préférée. Le mode sombre est celui par défaut.',
  'الحالي:': 'Actuel :',
  'الوضع الداكن الافتراضي': 'Mode sombre par défaut',
  'الوضع الفاتح': 'Mode clair',
  'عالي التباين الفاتح': 'Contraste élevé clair',
  'أقل راحة للعين ولكن بتباين عالٍ جداً. خيار جيد لضعاف البصر والمكفوفين.':
      'Moins confortable pour l\'œil, mais avec un contraste très élevé. Un bon choix pour les malvoyants et les aveugles.',
  'تم التبديل للمظهر الداكن.': 'Passé au mode sombre.',
  'تم التبديل للمظهر الفاتح.': 'Passé au mode clair.',
  'تم التبديل لنمط التباين العالي.': 'Passé au mode contraste élevé.',
  'اختر جودة المايك': 'Choisissez la qualité du micro',
  'من يمكنه الانضمام إليك': 'Qui peut vous rejoindre',
  'يحدد من تظهر غرفته ضمن غرف الأصدقاء للالتحاق السريع.':
      'Détermine quelles salles apparaissent parmi celles des amis pour rejoindre rapidement.',
  'سياسة الخصوصية': 'Politique de confidentialité',
  'عرض سياسة الخصوصية على المتصفح.': 'Consulter la politique de confidentialité dans votre navigateur.',
  'تعذر فتح سياسة الخصوصية. حاول مرة أخرى.':
      'Impossible d\'ouvrir la politique de confidentialité. Veuillez réessayer.',
  'إظهار نص الرسالة في الإشعارات':
      'Afficher le texte du message dans les notifications',
  'عند الإيقاف يظهر «لديك رسالة جديدة» فقط، دون نص الرسالة، حتى على شاشة القفل.':
      'Lorsqu\'elle est désactivée, seul « Vous avez un nouveau message » s\'affiche, sans le texte du message, même sur l\'écran de verrouillage.',
};

const spanishSettingsScreenStrings = {
  'اختر مظهرك المفضل. الوضع الافتراضي داكن.':
      'Elige tu apariencia preferida. El modo oscuro es el predeterminado.',
  'الحالي:': 'Actual:',
  'الوضع الداكن الافتراضي': 'Modo oscuro predeterminado',
  'الوضع الفاتح': 'Modo claro',
  'عالي التباين الفاتح': 'Alto contraste claro',
  'أقل راحة للعين ولكن بتباين عالٍ جداً. خيار جيد لضعاف البصر والمكفوفين.':
      'Menos cómodo para la vista, pero con un contraste muy alto. Una buena opción para personas con baja visión y personas ciegas.',
  'تم التبديل للمظهر الداكن.': 'Cambiado al modo oscuro.',
  'تم التبديل للمظهر الفاتح.': 'Cambiado al modo claro.',
  'تم التبديل لنمط التباين العالي.': 'Cambiado al modo de alto contraste.',
  'اختر جودة المايك': 'Elige la calidad del micrófono',
  'من يمكنه الانضمام إليك': 'Quién puede unirse a ti',
  'يحدد من تظهر غرفته ضمن غرف الأصدقاء للالتحاق السريع.':
      'Determina qué salas aparecen entre las de tus amigos para unirse rápido.',
  'سياسة الخصوصية': 'Política de privacidad',
  'عرض سياسة الخصوصية على المتصفح.': 'Ver la política de privacidad en tu navegador.',
  'تعذر فتح سياسة الخصوصية. حاول مرة أخرى.':
      'No se pudo abrir la política de privacidad. Inténtalo de nuevo.',
  'إظهار نص الرسالة في الإشعارات':
      'Mostrar el texto del mensaje en las notificaciones',
  'عند الإيقاف يظهر «لديك رسالة جديدة» فقط، دون نص الرسالة، حتى على شاشة القفل.':
      'Cuando está desactivado, solo se muestra «Tienes un nuevo mensaje», sin el texto del mensaje, incluso en la pantalla de bloqueo.',
};
