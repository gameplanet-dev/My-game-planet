// ترجمات «الإعلان المسموع عن المتحدث» في الدردشة الصوتية.
//
// ملف منفصل عن القواميس الكبيرة عن قصد: الميزة مستقلة، وعزلها يجعل
// إضافتها وحذفها ومراجعتها في مكان واحد بدل ثلاثة ملفات ضخمة.
//
// **تُدمج في `_catalog` أخيراً** — تذكيراً بالقاعدة المكتشفة سابقاً: الكتلة
// الأخيرة تفوز عند تكرار المفتاح، ووضع هذه الكتلة في النهاية يضمن ألا
// تُلغيها كتلة عامة.

const englishSpeakingAnnouncements = {
  '{name} يتحدث الآن': '{name} is speaking now',
  'نطق اسم المتحدث في الدردشة الصوتية':
      'Speak the name of whoever takes the floor',
  'اختياري ومُعطَّل افتراضياً. عند تفعيله يُنطق اسم من أخذ الكلام في الدردشة الصوتية حتى مع إيقاف قارئ الشاشة. لا يُنطق عند كل تغيّر، بل عند انتقال الكلمة بعد صمت فقط، وبعد أن يستقر الصوت، وحتى لا يغطّي النطق على الصوت نفسه.':
      'Optional and off by default. When enabled, the phone speaks the name of whoever takes the floor in the voice chat, even with the screen reader off. It does not speak on every change — only when the floor passes to someone after silence, and only once their voice settles, so the announcement never covers the voice itself.',
  'تم تفعيل نطق اسم المتحدث.':
      'Speaker name announcements turned on.',
  'تم إيقاف نطق اسم المتحدث.':
      'Speaker name announcements turned off.',
};

const frenchSpeakingAnnouncements = {
  '{name} يتحدث الآن': '{name} parle maintenant',
  'نطق اسم المتحدث في الدردشة الصوتية':
      'Énoncer le nom de la personne qui prend la parole',
  'اختياري ومُعطَّل افتراضياً. عند تفعيله يُنطق اسم من أخذ الكلام في الدردشة الصوتية حتى مع إيقاف قارئ الشاشة. لا يُنطق عند كل تغيّر، بل عند انتقال الكلمة بعد صمت فقط، وبعد أن يستقر الصوت، وحتى لا يغطّي النطق على الصوت نفسه.':
      'Facultatif et désactivé par défaut. Lorsqu\'il est activé, le téléphone énonce le nom de la personne qui prend la parole dans le chat vocal, même si le lecteur d\'écran est désactivé. Il ne parle pas à chaque changement — seulement lorsque la parole passe à quelqu\'un après un silence, et une fois sa voix stabilisée, afin que l\'annonce ne couvre jamais la voix elle-même.',
  'تم تفعيل نطق اسم المتحدث.':
      'Énonciation du nom de l\'orateur activée.',
  'تم إيقاف نطق اسم المتحدث.':
      'Énonciation du nom de l\'orateur désactivée.',
};

const spanishSpeakingAnnouncements = {
  '{name} يتحدث الآن': '{name} está hablando ahora',
  'نطق اسم المتحدث في الدردشة الصوتية':
      'Anunciar el nombre de quien toma la palabra',
  'اختياري ومُعطَّل افتراضياً. عند تفعيله يُنطق اسم من أخذ الكلام في الدردشة الصوتية حتى مع إيقاف قارئ الشاشة. لا يُنطق عند كل تغيّر، بل عند انتقال الكلمة بعد صمت فقط، وبعد أن يستقر الصوت، وحتى لا يغطّي النطق على الصوت نفسه.':
      'Opcional y desactivado por defecto. Al activarlo, el teléfono dice el nombre de quien toma la palabra en el chat de voz, incluso con el lector de pantalla desactivado. No habla en cada cambio: solo cuando la palabra pasa a alguien tras un silencio, y una vez que su voz se estabiliza, para que el anuncio nunca tape la voz.',
  'تم تفعيل نطق اسم المتحدث.':
      'Anuncio del nombre del hablante activado.',
  'تم إيقاف نطق اسم المتحدث.':
      'Anuncio del nombre del hablante desactivado.',
};
