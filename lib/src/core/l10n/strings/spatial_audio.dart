// ترجمات الصوت المكاني في الإعدادات.
//
// ملف منفصل عن القواميس الكبيرة عن قصد: خيار المكاني وحدة مستقلة، وعزله
// يجعل إضافته وحذفه ومراجعته في مكان واحد بدل ثلاثة ملفات ضخمة.
//
// **تُدمج في `_catalog` أخيراً** — القاعدة المكتشفة سابقاً: الكتلة الأخيرة
// تفوز عند تكرار المفتاح، فوضع هذه الكتلة في النهاية يضمن ألا تُلغيها كتلة
// عامة. **والمفتاح الواحد لا يخدم معنيين**: نصوص المكاني هنا لا تتشارك أي
// مفتاح مع نصوص أخرى في المشروع.
//
// **تحذير للصيانة (١):** اسم كل خريطة هنا يبدأ ببادئة اللغة (`english`/
// `french`/`spanish`). أداتا التدقيق `tool/audit_missing_keys.py`
// و`tool/audit_language_parity.py` تتعرّفان على الخرائط بهذه البادئة، فأي
// خريطة جديدة بلا بادئة **تُتجاهل بصمت** ويبدو المشروع سليماً وهو ليس كذلك.
//
// **تحذير للصيانة (٢):** كل مفتاح وكل قيمة **سلسلة واحدة على سطر واحد**.
// لا تقسيم على سطرين. `collect_keys` في أداة التدقيق تقرأ كل سلسلة منفردة
// ولا تدمج المتجاورة، فالمفتاح المقسّم لا يطابق أبداً ويُبلَّغ عنه خطأً
// بأنه «بلا مفتاح». تحقّق بـ`tool/find_split_keys.py` (يجب أن يقول مقتقتع=0).
//
// **لماذا الشرح يذكر السماعات؟** لأن الخيار يبدو **معطوباً** بلا سماعات:
// مكبّر الهاتف الواحد يُخرج القناتين من نفس الفتحة فيضيع فرق اليمين
// واليسار. فمن يفعّله بلا سماعات لن يسمع تغيّراً ويظنّ التطبيق أفسد صوته.
// قول القيد في الواجهة أنفع من ترك اللاعب يكتشفه بنفسه.

const englishSpatialAudio = {
  'الصوت المكاني': 'Spatial audio',
  'تسمع كل متحدث من جهة مختلفة، فتعرف من تكلّم من الاتجاه بلا انتظار إعلان. يحتاج سماعات ليُسمع أثره.': 'You hear each speaker from a different side, so you know who spoke by direction without waiting for an announcement. Needs headphones for its effect to be audible.',
  'تم تفعيل الصوت المكاني.': 'Spatial audio turned on.',
  'تم إيقاف الصوت المكاني.': 'Spatial audio turned off.',
  // New 3D Spatial Audio Strings
  'الصوت المكاني ثلاثي الأبعاد (3D Spatial Audio)': '3D Spatial Audio',
  'يوزع أصوات اللاعبين في بيئة ثلاثية الأبعاد بمسافات واتجاهات دقيقة كأنهم معك في نفس الغرفة (يتطلب سماعات رأس).': 'Distributes players\' voices in a 3D environment with precise distances and directions, as if they are with you in the same room (requires headphones).',
  'يجب ارتداء سماعات الأذن أو البلوتوث لتشغيل هذه الميزة.': 'You must wear headphones or Bluetooth earbuds to enable this feature.',
};

const frenchSpatialAudio = {
  'الصوت المكاني': 'Audio spatial',
  'تسمع كل متحدث من جهة مختلفة، فتعرف من تكلّم من الاتجاه بلا انتظار إعلان. يحتاج سماعات ليُسمع أثره.': 'Vous entendez chaque intervenant d\'un côté différent : vous savez qui a parlé par la direction, sans attendre une annonce. Nécessite un casque pour que l\'effet soit audible.',
  'تم تفعيل الصوت المكاني.': 'Audio spatial activé.',
  'تم إيقاف الصوت المكاني.': 'Audio spatial désactivé.',
  // New 3D Spatial Audio Strings
  'الصوت المكاني ثلاثي الأبعاد (3D Spatial Audio)': 'Audio Spatial 3D',
  'يوزع أصوات اللاعبين في بيئة ثلاثية الأبعاد بمسافات واتجاهات دقيقة كأنهم معك في نفس الغرفة (يتطلب سماعات رأس).': 'Distribue les voix des joueurs dans un environnement 3D avec des distances et directions précises, comme s\'ils étaient avec vous dans la même pièce (nécessite un casque).',
  'يجب ارتداء سماعات الأذن أو البلوتوث لتشغيل هذه الميزة.': 'Vous devez porter des écouteurs filaires ou Bluetooth pour activer cette fonctionnalité.',
};

const spanishSpatialAudio = {
  'الصوت المكاني': 'Audio espacial',
  'تسمع كل متحدث من جهة مختلفة، فتعرف من تكلّم من الاتجاه بلا انتظار إعلان. يحتاج سماعات ليُسمع أثره.': 'Escuchas a cada interlocutor desde un lado distinto, así sabes quién habló por la dirección sin esperar un anuncio. Necesita auriculares para que el efecto se note.',
  'تم تفعيل الصوت المكاني.': 'Audio espacial activado.',
  'تم إيقاف الصوت المكاني.': 'Audio espacial desactivado.',
  // New 3D Spatial Audio Strings
  'الصوت المكاني ثلاثي الأبعاد (3D Spatial Audio)': 'Audio Espacial 3D',
  'يوزع أصوات اللاعبين في بيئة ثلاثية الأبعاد بمسافات واتجاهات دقيقة كأنهم معك في نفس الغرفة (يتطلب سماعات رأس).': 'Distribuye las voces de los jugadores en un entorno 3D con distancias y direcciones precisas, como si estuvieran contigo en la misma habitación (requiere auriculares).',
  'يجب ارتداء سماعات الأذن أو البلوتوث لتشغيل هذه الميزة.': 'Debe usar auriculares con cable o Bluetooth para habilitar esta función.',
};
