// ترجمات جودة صوت المايك في الإعدادات.
//
// ملف منفصل عن القواميس الكبيرة عن قصد: خيار الجودة الثلاثي وحدة مستقلة،
// وعزله يجعل إضافته وحذفه ومراجعته في مكان واحد بدل ثلاثة ملفات ضخمة.
//
// **تُدمج في `_catalog` أخيراً** — القاعدة المكتشفة سابقاً: الكتلة الأخيرة
// تفوز عند تكرار المفتاح، فوضع هذه الكتلة في النهاية يضمن ألا تُلغيها كتلة
// عامة. **والمفتاح الواحد لا يخدم معنيين**: نصوص الجودة هنا لا تتشارك أي
// مفتاح مع نصوص أخرى في المشروع.
//
// **تحذير للصيانة (١):** اسم كل خريطة هنا يبدأ ببادئة اللغة (`english`/
// `french`/`spanish`). أداتا التدقيق `tool/audit_missing_keys.py`
// و`tool/audit_language_parity.py` تتعرّفان على الخرائط بهذه البادئة، فأي
// خريطة جديدة بلا بادئة **تُتجاهل بصمت** ويبدو المشروع سليماً وهو ليس كذلك.
//
// **تحذير للصيانة (٢) — وهو المزلق الذي أوقع هذه الإضافة أول مرة:**
// **كل مفتاح يجب أن يكون سلسلة واحدة على سطر واحد، وكل قيمة كذلك.**
// لا تقسّم سلسلة على سطرين (`'أ' 'ب'`) لا في المفتاح ولا في القيمة.
// السبب: `collect_keys` في أداة التدقيق تقرأ كل سلسلة **منفردة** ولا تدمج
// المتجاورة، بينما جهة الاستدعاء تُدمجها (نمط `CALL_RE`). فالنتيجة أن مفتاحاً
// مقسّماً على سطرين **لا يطابق أبداً** وتُبلَّغ نصوصه الأربعة خطأً بأنها «بلا
// مفتاح في أي لغة». تحقّق من سلامة هذا الملف بـ`tool/find_split_keys.py`:
// يجب أن يكون «مقتطع=0». القواميس الخمسة الأخرى كلها صفر، وهذا هو العقد.
//
// **لماذا هذا النص طويل؟** لأن القرار أثرٌ مباشر على اللاعب الأعمى: زيادة
// الجودة تفتح احتمال أن يعيد المايك التقاط صوت قارئ الشاشة. ولذلك كل خيار
// يقول **ما يكسبه** و**ما يخسره** معاً، ولا يقول «الأفضل» فقط.

const englishVoiceQuality = {
  'جودة المايك': 'Microphone quality',
  'جودة المايك: {quality}': 'Microphone quality: {quality}',
  'جودة الصوت في المكالمات': 'Audio quality in calls',
  'حدّد جودة الصوت التي يُرسلها مايكك في المحادثات. الحماية من صوت قارئ الشاشة تبقى مفعّلة في الخيارات الثلاثة كلها.': 'Choose the audio quality your microphone sends in chats. Protection against screen-reader audio stays active in all three options.',
  // --- متوازن ---
  'متوازن': 'Balanced',
  'أدنى استهلاك للبيانات (‎18 كيلوبت/ث‎) وأقوى حماية من صوت قارئ الشاشة. مناسب للشبكات الضعيفة.': 'Lowest data use (18 Kbps) and the strongest screen-reader audio protection. Suited to weak networks.',
  // --- عالٍ ---
  'عالٍ': 'High',
  'صوت أوضح (‎48 كيلوهرتز‎، ‎96 كيلوبت/ث‎) بجودة قريبة من مكالمات التطبيقات الكبيرة، مع بقاء الحماية من قارئ الشاشة.': 'Clearer audio (48 kHz, 96 Kbps) close to the quality of major app calls, while screen-reader protection stays on.',
  // --- أقصى ---
  'أقصى': 'Maximum',
  'أعلى جودة ممكنة (‎48 كيلوهرتز‎، ‎128 كيلوبت/ث‎، ستيريو). تحتاج شبكة قوية وتستهلك بيانات أكثر.': 'The highest possible quality (48 kHz, 128 Kbps, stereo). Needs a strong network and uses more data.',
  'جودة المايك: {quality}.': 'Microphone quality: {quality}.',
};

const frenchVoiceQuality = {
  'جودة المايك': 'Qualité du micro',
  'جودة المايك: {quality}': 'Qualité du micro : {quality}',
  'جودة الصوت في المكالمات': 'Qualité audio en appel',
  'حدّد جودة الصوت التي يُرسلها مايكك في المحادثات. الحماية من صوت قارئ الشاشة تبقى مفعّلة في الخيارات الثلاثة كلها.': 'Choisissez la qualité audio que votre micro envoie dans les conversations. La protection contre le son du lecteur d\'écran reste active dans les trois options.',
  'متوازن': 'Équilibré',
  'أدنى استهلاك للبيانات (‎18 كيلوبت/ث‎) وأقوى حماية من صوت قارئ الشاشة. مناسب للشبكات الضعيفة.': 'Consommation minimale (18 Kbps) et protection maximale contre le son du lecteur d\'écran. Adapté aux réseaux faibles.',
  'عالٍ': 'Élevé',
  'صوت أوضح (‎48 كيلوهرتز‎، ‎96 كيلوبت/ث‎) بجودة قريبة من مكالمات التطبيقات الكبيرة، مع بقاء الحماية من قارئ الشاشة.': 'Son plus clair (48 kHz, 96 Kbps), proche des appels des grandes applications, avec la protection contre le lecteur d\'écran.',
  'أقصى': 'Maximal',
  'أعلى جودة ممكنة (‎48 كيلوهرتز‎، ‎128 كيلوبت/ث‎، ستيريو). تحتاج شبكة قوية وتستهلك بيانات أكثر.': 'La meilleure qualité possible (48 kHz, 128 Kbps, stéréo). Nécessite un réseau solide et consomme plus de données.',
  'جودة المايك: {quality}.': 'Qualité du micro : {quality}.',
};

const spanishVoiceQuality = {
  'جودة المايك': 'Calidad del micrófono',
  'جودة المايك: {quality}': 'Calidad del micrófono: {quality}',
  'جودة الصوت في المكالمات': 'Calidad de audio en las llamadas',
  'حدّد جودة الصوت التي يُرسلها مايكك في المحادثات. الحماية من صوت قارئ الشاشة تبقى مفعّلة في الخيارات الثلاثة كلها.': 'Elige la calidad de audio que envía tu micrófono en las conversaciones. La protección contra el sonido del lector de pantalla sigue activa en las tres opciones.',
  'متوازن': 'Equilibrada',
  'أدنى استهلاك للبيانات (‎18 كيلوبت/ث‎) وأقوى حماية من صوت قارئ الشاشة. مناسب للشبكات الضعيفة.': 'Menor consumo de datos (18 Kbps) y la mayor protección contra el sonido del lector de pantalla. Adecuada para redes débiles.',
  'عالٍ': 'Alta',
  'صوت أوضح (‎48 كيلوهرتز‎، ‎96 كيلوبت/ث‎) بجودة قريبة من مكالمات التطبيقات الكبيرة، مع بقاء الحماية من قارئ الشاشة.': 'Audio más claro (48 kHz, 96 Kbps), cercano a las llamadas de las grandes aplicaciones, manteniendo la protección del lector de pantalla.',
  'أقصى': 'Máxima',
  'أعلى جودة ممكنة (‎48 كيلوهرتز‎، ‎128 كيلوبت/ث‎، ستيريو). تحتاج شبكة قوية وتستهلك بيانات أكثر.': 'La mayor calidad posible (48 kHz, 128 Kbps, estéreo). Requiere una red sólida y consume más datos.',
  'جودة المايك: {quality}.': 'Calidad del micrófono: {quality}.',
};
