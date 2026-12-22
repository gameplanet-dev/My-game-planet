// ترجمات خيارات المظهر في الإعدادات.
//
// ملف منفصل عن القواميس الكبيرة عن قصد: خيار المظهر الثلاثي مستقل، وعزله
// يجعل إضافته وحذفه ومراجعته في مكان واحد بدل ثلاثة ملفات ضخمة.
//
// **تُدمج في `_catalog` أخيراً** — تذكيراً بالقاعدة المكتشفة سابقاً: الكتلة
// الأخيرة تفوز عند تكرار المفتاح، ووضع هذه الكتلة في النهاية يضمن ألا
// تُلغيها كتلة عامة.
//
// **تحذير للصيانة:** اسم كل خريطة هنا يبدأ ببادئة اللغة (`english`/`french`/
// `spanish`). أداتا التدقيق `tool/audit_missing_keys.py` و`tool/audit_language_parity.py`
// تتعرّفان على الخرائط بهذه البادئة، فأي خريطة جديدة بلا بادئة **تُتجاهل
// بصمت** ويبدو المشروع سليماً وهو ليس كذلك.

const englishAppearanceOptions = {
  'وضع التباين العالي': 'High contrast mode',
  'أقصى فصل ممكن: أسود صافٍ وأبيض صافٍ وحدود سميكة. لمن لا تكفيه النسبة المعتادة.':
      'Maximum separation: pure black, pure white, and thick borders. For those whom the usual contrast is not enough.',
  'تم تفعيل وضع التباين العالي.': 'High contrast mode turned on.',
};

const frenchAppearanceOptions = {
  'وضع التباين العالي': 'Mode contraste élevé',
  'أقصى فصل ممكن: أسود صافٍ وأبيض صافٍ وحدود سميكة. لمن لا تكفيه النسبة المعتادة.':
      'Séparation maximale : noir pur, blanc pur et bordures épaisses. Pour ceux à qui le contraste habituel ne suffit pas.',
  'تم تفعيل وضع التباين العالي.': 'Mode contraste élevé activé.',
};

const spanishAppearanceOptions = {
  'وضع التباين العالي': 'Modo de alto contraste',
  'أقصى فصل ممكن: أسود صافٍ وأبيض صافٍ وحدود سميكة. لمن لا تكفيه النسبة المعتادة.':
      'Separación máxima: negro puro, blanco puro y bordes gruesos. Para quienes el contraste habitual no les basta.',
  'تم تفعيل وضع التباين العالي.': 'Modo de alto contraste activado.',
};
