/// معجم **شريط طرفَي البلاغ** في شاشة المشرف — باللغات الأربع.
///
/// **ولماذا ملف منفصل:** هذه الثمانية تُقرأ في موضع واحد (`admin_ticket_detail_screen`)
/// وتخصّ المشرف لا اللاعب. ووضعها في `english.dart` العامة يصعّب على من يراجع
/// لوحة الإشراف أن يرى العربية والإنجليزية والفرنسية والإسبانية متجاورة.
///
/// **والثلاث المهمّة منها ليست تجميلاً:** «جار التحميل» و«تعذّر تحميل الاسم»
/// و«لا اسم محفوظ لهذا المستخدم» ثلاث حالات مختلفة يجب أن تفترق في كل لغة،
/// لأن خلطها يوهم المشرف أن المستخدم بلا اسم بينما الطلب لم يصل بعد.
///
/// **و«المُبلِّغ» مفتاح مشترك** مع نصّ دليل البلاغ (`report_evidence_logic.dart`)
/// — وهو الصواب: الطرف نفسه في الشاشة نفسها يجب أن يُسمّى الاسم نفسه، وإلا
/// قرأ المشرف «المُبلِّغ» في الأعلى و«[المُبلِّغ]» في الدليل بلفظين مختلفين
/// فتوهّم أنهما طرفان. فالقيمة هنا تطابق قيمته هناك حرفاً بحرف في كل لغة.
library;

/// المفاتيح العربية (المصدر) — للمراجعة والفحص.
const reportPartiesArKeys = {
  'طرفا البلاغ',
  'المُبلِّغ',
  'المُبلَّغ عنه',
  'لا طرف ثانٍ — هذه ليست تذكرة بلاغ.',
  'جار التحميل...',
  'تعذّر تحميل الاسم',
  'لا اسم محفوظ لهذا المستخدم',
  'المعرّف',
  'استمع للبلاغ',
  'إيقاف الاستماع',
  'نص البلاغ المكتوب:',
  'سجل المحادثة المرفق كدليل:',
  'رسالة صوتية من المُبلِّغ',
  'رسالة صوتية من المُبلَّغ عنه',
  'سياق',
};

const englishReportParties = {
  'طرفا البلاغ': 'Parties to the report',
  'المُبلِّغ': 'Reporter',
  'المُبلَّغ عنه': 'Reported user',
  'لا طرف ثانٍ — هذه ليست تذكرة بلاغ.':
      'No second party — this is not a report ticket.',
  'جار التحميل...': 'Loading...',
  'تعذّر تحميل الاسم': 'Could not load the name',
  'لا اسم محفوظ لهذا المستخدم': 'No name saved for this user',
  'المعرّف': 'ID',
  'استمع للبلاغ': 'Listen to report',
  'إيقاف الاستماع': 'Stop listening',
  'نص البلاغ المكتوب:': 'Written report text:',
  'سجل المحادثة المرفق كدليل:': 'Attached chat evidence:',
  'رسالة صوتية من المُبلِّغ': 'Voice message from reporter',
  'رسالة صوتية من المُبلَّغ عنه': 'Voice message from reported user',
  'سياق': 'Context',
};

const frenchReportParties = {
  'طرفا البلاغ': 'Parties du signalement',
  'المُبلِّغ': 'Signalant',
  'المُبلَّغ عنه': 'Utilisateur signalé',
  'لا طرف ثانٍ — هذه ليست تذكرة بلاغ.':
      'Aucune deuxième partie — ce n’est pas un signalement.',
  'جار التحميل...': 'Chargement...',
  'تعذّر تحميل الاسم': 'Impossible de charger le nom',
  'لا اسم محفوظ لهذا المستخدم': 'Aucun nom enregistré pour cet utilisateur',
  'المعرّف': 'Identifiant',
  'استمع للبلاغ': 'Écouter le signalement',
  'إيقاف الاستماع': 'Arrêter l’écoute',
  'نص البلاغ المكتوب:': 'Texte écrit du signalement :',
  'سجل المحادثة المرفق كدليل:': 'Preuves de discussion jointes :',
  'رسالة صوتية من المُبلِّغ': 'Message vocal du signalant',
  'رسالة صوتية من المُبلَّغ عنه': 'Message vocal de l’utilisateur signalé',
  'سياق': 'Contexte',
};

const spanishReportParties = {
  'طرفا البلاغ': 'Partes de la denuncia',
  'المُبلِّغ': 'Denunciante',
  'المُبلَّغ عنه': 'Usuario denunciado',
  'لا طرف ثانٍ — هذه ليست تذكرة بلاغ.':
      'No hay una segunda parte: esto no es una denuncia.',
  'جار التحميل...': 'Cargando...',
  'تعذّر تحميل الاسم': 'No se pudo cargar el nombre',
  'لا اسم محفوظ لهذا المستخدم': 'No hay ningún nombre guardado para este usuario',
  'المعرّف': 'Identificador',
  'استمع للبلاغ': 'Escuchar la denuncia',
  'إيقاف الاستماع': 'Detener la escucha',
  'نص البلاغ المكتوب:': 'Texto escrito de la denuncia:',
  'سجل المحادثة المرفق كدليل:': 'Pruebas de chat adjuntas:',
  'رسالة صوتية من المُبلِّغ': 'Mensaje de voz del denunciante',
  'رسالة صوتية من المُبلَّغ عنه': 'Mensaje de voz del usuario denunciado',
  'سياق': 'Contexto',
};
