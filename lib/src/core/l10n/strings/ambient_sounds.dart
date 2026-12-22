// ترجمات المؤثرات الصوتية في الإعدادات وخلفيات الطبيعة.
//
// **تحذير للصيانة (١):** اسم كل خريطة هنا يبدأ ببادئة اللغة (english/french/spanish).
// أداتا التدقيق tool/audit_missing_keys.py وtool/audit_language_parity.py
// تتعرّفان على الخرائط بهذه البادئة.
//
// **تحذير للصيانة (٢):** كل مفتاح وكل قيمة سلسلة واحدة على سطر واحد. لا تقسيم على سطرين.

const englishAmbientSounds = {
  'المؤثرات الصوتية': 'Ambient sounds',
  'تفعيل المؤثرات الصوتية': 'Enable ambient sounds',
  'تم تفعيل المؤثرات الصوتية.': 'Ambient sounds turned on.',
  'تم إيقاف المؤثرات الصوتية.': 'Ambient sounds turned off.',
  'اختر مؤثرك الصوتي المفضل': 'Choose your favorite ambient sound',
  'صوت نار وحطب للاسترخاء والراحة': 'Campfire and crackling wood for relaxation and comfort',
  'صوت مطر هادئ': 'Gentle rain sound',
  'صوت غابة هادئة في الليل مع أصوات الحشرات': 'Quiet night forest with crickets and insects',
  'صوت قرية هادئة في النهار مع تغريد الطيور': 'Quiet daytime village with birdsong',
  'تشغيل المعاينة': 'Play preview',
  'إيقاف المعاينة': 'Stop preview',
  'معاينة {name}': 'Preview {name}',
  'إيقاف معاينة {name}': 'Stop preview of {name}',
  'تشغيل في كامل التطبيق': 'Play across entire app',
  'تشغيل المؤثر الصوتي أثناء تصفح التطبيق وليس فقط داخل الغرف.': 'Play ambient sound while browsing the app and not just inside rooms.',
  'مستوى صوت المؤثرات': 'Ambient sound volume',
  'مستوى صوت المؤثرات: {volume}%': 'Ambient sound volume: {volume}%',
  'أصوات طبيعة هادئة في الخلفية تضفي أجواء مريحة أثناء الدردشة والتصفح.': 'Gentle natural background sounds providing a relaxing atmosphere during chat and browsing.',
};

const frenchAmbientSounds = {
  'المؤثرات الصوتية': 'Effets sonores d\'ambiance',
  'تفعيل المؤثرات الصوتية': 'Activer les sons d\'ambiance',
  'تم تفعيل المؤثرات الصوتية.': 'Sons d\'ambiance activés.',
  'تم إيقاف المؤثرات الصوتية.': 'Sons d\'ambiance désactivés.',
  'اختر مؤثرك الصوتي المفضل': 'Choisissez votre son d\'ambiance préféré',
  'صوت نار وحطب للاسترخاء والراحة': 'Feu de camp et bois qui crépite pour la détente et le confort',
  'صوت مطر هادئ': 'Pluie douce et apaisante',
  'صوت غابة هادئة في الليل مع أصوات الحشرات': 'Forêt nocturne paisible avec grillons et insectes',
  'صوت قرية هادئة في النهار مع تغريد الطيور': 'Village calme en journée avec chants d\'oiseaux',
  'تشغيل المعاينة': 'Lancer l\'aperçu',
  'إيقاف المعاينة': 'Arrêter l\'aperçu',
  'معاينة {name}': 'Aperçu de {name}',
  'إيقاف معاينة {name}': 'Arrêter l\'aperçu de {name}',
  'تشغيل في كامل التطبيق': 'Jouer dans toute l\'application',
  'تشغيل المؤثر الصوتي أثناء تصفح التطبيق وليس فقط داخل الغرف.': 'Jouer le son d\'ambiance pendant la navigation dans l\'application et pas seulement dans les salons.',
  'مستوى صوت المؤثرات': 'Volume des sons d\'ambiance',
  'مستوى صوت المؤثرات: {volume}%': 'Volume des sons d\'ambiance : {volume}%',
  'أصوات طبيعة هادئة في الخلفية تضفي أجواء مريحة أثناء الدردشة والتصفح.': 'Sons naturels apaisants en arrière-plan offrant une atmosphère relaxante pendant le chat et la navigation.',
};

const spanishAmbientSounds = {
  'المؤثرات الصوتية': 'Efectos de sonido ambiental',
  'تفعيل المؤثرات الصوتية': 'Activar sonidos ambientales',
  'تم تفعيل المؤثرات الصوتية.': 'Sonidos ambientales activados.',
  'تم إيقاف المؤثرات الصوتية.': 'Sonidos ambientales desactivados.',
  'اختر مؤثرك الصوتي المفضل': 'Elige tu sonido ambiental favorito',
  'صوت نار وحطب للاسترخاء والراحة': 'Hoguera y leña crepitante para relajación y confort',
  'صوت مطر هادئ': 'Lluvia suave y relajante',
  'صوت غابة هادئة في الليل مع أصوات الحشرات': 'Bosque nocturno tranquilo con grillos e insectos',
  'صوت قرية هادئة في النهار مع تغريد الطيور': 'Pueblo tranquilo de día con canto de pájaros',
  'تشغيل المعاينة': 'Reproducir vista previa',
  'إيقاف المعاينة': 'Detener vista previa',
  'معاينة {name}': 'Vista previa de {name}',
  'إيقاف معاينة {name}': 'Detener vista previa de {name}',
  'تشغيل في كامل التطبيق': 'Reproducir en toda la aplicación',
  'تشغيل المؤثر الصوتي أثناء تصفح التطبيق وليس فقط داخل الغرف.': 'Reproducir el sonido ambiental al navegar por la aplicación y no solo dentro de las salas.',
  'مستوى صوت المؤثرات': 'Volumen de sonidos ambientales',
  'مستوى صوت المؤثرات: {volume}%': 'Volumen de sonidos ambientales: {volume}%',
  'أصوات طبيعة هادئة في الخلفية تضفي أجواء مريحة أثناء الدردشة والتصفح.': 'Sonidos suaves de la naturaleza en segundo plano que brindan un ambiente relajante durante el chat y la navegación.',
};
