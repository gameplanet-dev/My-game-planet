// قواميس الترجمة للغة spanish.
// بيانات خالصة: المفتاح نص عربي، والقيمة ترجمته.
// استُخرجت من app_strings.dart لتقليل حجم الملف الرئيسي.
// لتعديل نص: عدّل هنا. المفتاح يجب أن يطابق النص العربي المستعمل في الواجهة حرفياً.

const spanish = {
  'قواعد صراع العباقرة:\n\n1. تتسع المباراة من 2 إلى 4 لاعبين (بما في ذلك البوتات).\n2. يطرح الخادم أسئلة في المجال المختار مع ثلاثة خيارات.\n3. عند ظهور كل سؤال تُمنح 5 ثوانٍ إضافية لقراءة السؤال أولاً، وبعدها يظهر ويبدأ مؤقت الإجابة الفعلي المختار (15 أو 20 ثانية)، ويمكن الإجابة في أي وقت قبل انتهاء الوقت.\n4. تتناسب أرواح البقاء مع عدد الأسئلة: 10 جولات (4 أرواح) · 15 جولة (5 أرواح) · 20 جولة (6 أرواح) · 25 جولة (7 أرواح) · 30 جولة (8 أرواح).\n5. الإجابة الصحيحة لا تُنقص الرصيد، والإجابة الخاطئة أو عدم الإجابة يُنقص روحاً واحدة. ومن يصل رصيده إلى صفر يُقصى من المباراة.\n6. فرصة العودة: خلال الجولات المحددة فقط، إذا أجاب لاعب ناقص الأرواح 4 إجابات صحيحة متتالية يستعيد روحاً واحدة (بحد أقصى رصيد البداية). والمُقصى لا يعود.\n7. لا تعادل أبداً: إذا انتهت الجولات المحددة مع تساوٍ في الصدارة تبدأ «جولات الحسم» بأسئلة متواصلة حتى يبقى فائز واحد فقط، وفيها تتوقف ميزة استعادة الأرواح.\n8. وضع الفرق (2 ضد 2 بالتناوب): عند وجود 4 متسابقين (أو مع بوتات) يتناوب عضوا كل فريق في مواجهات ثنائية بأرواح مشتركة وسلسلة عودة جماعية، وتُخفى الأسئلة والخيارات كليًا عن الزميلين المنتظرَين حتى يأتي دورهما. المتفرج لا يرى ولا يسمع أسئلة المباراة أو خياراتها أو نتائجها، وتبقى له المحادثة العادية فقط.':
      'Reglas de Duelo de Genios:\n\n1. La partida admite de 2 a 4 jugadores (incluidos los bots).\n2. Cada pregunta tiene tres opciones.\n3. Al aparecer cada pregunta se conceden 5 segundos extra para leerla primero; después aparece y comienza el temporizador real de respuesta elegido (15 o 20 segundos), y puedes responder en cualquier momento antes de que termine el tiempo.\n4. Las vidas iniciales escalan con el número de rondas: 10 rondas (4 vidas), 15 rondas (5 vidas), 20 rondas (6 vidas), 25 rondas (7 vidas), 30 rondas (8 vidas).\n5. Una respuesta correcta no resta vidas; una incorrecta o ausente cuesta una vida. Con cero vidas, el jugador queda eliminado.\n6. Oportunidad de regreso: solo durante las rondas configuradas, un superviviente por debajo de sus vidas iniciales que encadene 4 respuestas correctas seguidas recupera 1 vida (hasta el máximo inicial). Los eliminados no vuelven.\n7. Sin empates nunca: si las rondas configuradas terminan empatadas en cabeza, comienzan rondas decisivas continuas sin recuperación de vidas hasta quedar un único ganador.\n8. Modo por equipos (2c2 alternado): con 4 participantes (o con bots), los compañeros se turnan en duelos 1c1 compartiendo vidas de equipo y una racha colectiva, mientras las preguntas y opciones permanecen ocultas a quienes esperan su turno. Los espectadores no ven ni oyen preguntas, opciones ni resultados; solo conservan la conversación normal.',
  'فترة قراءة السؤال؛ يبدأ المؤقت الفعلي ({seconds} ثانية) بعد {reading} ثوانٍ.':
      'Tiempo de lectura de la pregunta; el temporizador de {seconds} segundos comienza en {reading} segundos.',
  '{count} جولات ({lives} أرواح)': '{count} rondas ({lives} vidas)',
  'جولة الحسم {number}': 'Ronda decisiva {number}',
  'رائع! استعدت روحاً (+1) بعد 4 إجابات صحيحة متتالية. رصيدك الآن {score}.':
      '¡Genial! Recuperaste una vida (+1) tras 4 respuestas correctas seguidas. Tu puntuación ahora es {score}.',
  'استعاد {name} روحاً (+1) بعد 4 إجابات صحيحة متتالية!':
      '¡{name} recuperó una vida (+1) tras 4 respuestas correctas seguidas!',
  'انتهت الجولات المحددة بتعادل في الصدارة! تبدأ الآن جولات الحسم بلا تعادل، وتُعطّل استعادة الأرواح حتى يُحسم الفائز.':
      '¡Las rondas configuradas terminaron empatadas en cabeza! Comienzan las rondas decisivas sin empates y sin recuperación de vidas hasta definir al único ganador.',
  'تعادل في اللحظة الحاسمة! تبقى لكل منكما روح واحدة لجولة حسم جديدة.':
      '¡Empate decisivo! Todos conservan una vida para una nueva ronda decisiva.',
  'جولات الحسم — دون عودة أرواح حتى حسم الفائز':
      'Rondas decisivas — sin recuperación de vidas hasta definir al ganador',
  'الأرواح: {lives} / {max}': 'Vidas: {lives} / {max}',
  'سلسلة العودة: {streak} / 4': 'Racha de regreso: {streak} / 4',
  'انتهت المباراة دون فائز: نفدت نقاط بقاء الجميع.': 'La partida terminó sin ganador: todos agotaron sus puntos de supervivencia.',
  'اللعبة تدعم من 2 إلى 4 لاعبين. يرجى إضافة بوت أو انتظار انضمام لاعب آخر.':
      'Este juego admite de 2 a 4 jugadores. Por favor, añade un bot o espera a que se una otro jugador.',
  'اللعبة تدعم من 2 إلى 4 لاعبين فقط. يرجى من اللاعبين الزائدين تفعيل وضع المتفرج.':
      'Este juego solo admite de 2 a 4 jugadores. Los jugadores adicionales deben activar el modo espectador.',
  'وضع الفرق 2 ضد 2 يحتاج إلى 4 متسابقين (لاعبين أو بوتات).':
      'El modo por equipos 2c2 requiere 4 participantes (jugadores o bots).',
  'تشكيل الفريق غير صالح؛ اختر زميلاً واحداً من بين المتسابقين الأربعة.':
      'Formación de equipo no válida; elige a un compañero entre los cuatro participantes.',
  'ليس دورك في هذه المواجهة؛ انتظر دورك.':
      'No es tu turno en este duelo; espera tu turno.',
  'يرجى اختيار زميلك في الفريق أولاً.': 'Por favor, elige primero a tu compañero.',
  'نظام اللعب': 'Modo de juego',
  'فردي (كل لاعب لنفسه)': 'Individual (todos contra todos)',
  'فرق 2 ضد 2 بالتناوب': 'Equipos 2c2 (por turnos)',
  'مواجهات ثنائية متناوبة مع إخفاء الأسئلة عن المنتظرين':
      'Duelos 1c1 alternados con preguntas ocultas a quienes esperan',
  'يتطلب 4 متسابقين (لاعبين أو بوتات)': 'Requiere 4 participantes (jugadores o bots)',
  'الزميل في الفريق': 'Compañero de equipo',
  'الخصم': 'Rival',
  'دورك الآن! أنت ضد {opponent}': '¡Tu turno! Tú contra {opponent}',
  'جولة الحسم {number}! دورك الآن ضد {opponent}':
      '¡Ronda decisiva {number}! Tu turno contra {opponent}',
  'المواجهة الآن: {first} ضد {second}. انتظر دورك.':
      'Duelo actual: {first} contra {second}. Espera tu turno.',
  '{first} ضد {second}': '{first} contra {second}',
  'انتظر دورك': 'Espera tu turno',
  'دور مواجهة أخرى — انتظر دورك': 'Otro duelo en curso — espera tu turno',
  'السؤال مخفي عنك في هذه الجولة؛ انتظر دورك.':
      'La pregunta está oculta para ti en esta ronda; espera tu turno.',
  'رائع! استعاد فريقك روحاً (+1) بعد 4 إجابات صحيحة متتالية. رصيد فريقك الآن {score}.':
      '¡Genial! Tu equipo recuperó una vida (+1) tras 4 respuestas correctas seguidas. La puntuación de tu equipo ahora es {score}.',
  'استعاد فريق {name} روحاً (+1) بعد 4 إجابات صحيحة متتالية!':
      '¡El equipo {name} recuperó una vida (+1) tras 4 respuestas correctas seguidas!',
  'أرواح الفرق: {scores}': 'Vidas de los equipos: {scores}',
  'أرواح فريقك: {lives} / {max}': 'Vidas de tu equipo: {lives} / {max}',
  'فريق الخصم: {lives} / {max}': 'Equipo rival: {lives} / {max}',
  'انتهت المباراة! الفريق الفائز هو {winner} برصيد {score} نقطة.':
      '¡Partida terminada! El equipo ganador es {winner} con {score} puntos.',

  '{name}: {count} رسالة غير مقروءة. {message}':
      '{name}: {count} mensajes sin leer. {message}',
  'أصبحت الغرفة خاصة.': 'La sala ahora es privada.',
  'أصبحت الغرفة عامة.': 'La sala ahora es pública.',
  'أصبحت الغرفة خاصة بالاستئذان.':
      'La sala ahora requiere autorización para entrar.',
  'أصبحت الغرفة خاصة بكلمة مرور.': 'La sala ahora es privada con contraseña.',
  'تعذر تغيير خصوصية الغرفة. حاول مرة أخرى.':
      'No se pudo cambiar la privacidad de la sala. Inténtalo de nuevo.',
  'قام مالك الغرفة بإجراء إشراف على الغرفة.':
      'El propietario de la sala aplicó una acción de moderación.',
  'تعذر تحميل الرسائل الخاصة. حاول مرة أخرى.':
      'No se pudieron cargar los mensajes privados. Inténtalo de nuevo.',
  'رسائل غرفة {room}': 'Mensajes de {room}',
  'غرفة دردشة': 'Sala de chat',
  'غرفة كرة الهدف {room}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Sala de goalball {room}. Miembros: {count}. Mantén pulsado para ver los miembros.',
  'الدولة مطلوبة للمتابعة.': 'El país es obligatorio para continuar.',
  'تاريخ الانضمام إلى GamePlanet': 'Se unió a GamePlanet',
  'غير متاح': 'No disponible',
  'لا توجد رسائل للغرفة النشطة لعرضها حالياً.':
      'No hay mensajes de la sala activa para mostrar ahora mismo.',
  'لا يمكنك الانضمام إلى هذه الغرفة لأن مالكها قام بحظرك.':
      'No puedes unirte a esta sala porque su propietario te ha bloqueado.',
  'هذا ملفك الشخصي. لا يمكن فتحه من قائمة أعضاء الغرفة.': 'Este es tu perfil. No se puede abrir desde la lista de miembros de la sala.',
  'لا يمكنك التفاعل مع هذا المستخدم لأنه قام بحظرك.':
      'No puedes interactuar con este usuario porque te ha bloqueado.',
  'تعذر تحميل الملف الشخصي.': 'No se pudo cargar el perfil.',
  'تعذر فتح الميكروفون.': 'No se pudo abrir el micrófono.',
  'حظر': 'Bloquear',
  'تعذر إكمال العملية. حاول مرة أخرى.':
      'No se pudo completar la acción. Inténtalo de nuevo.',
  'البريد الإلكتروني أو كلمة المرور غير صحيحين.':
      'El correo electrónico o la contraseña son incorrectos.',
  'هذا البريد الإلكتروني مستخدم بالفعل.':
      'Este correo electrónico ya está en uso.',
  'كلمة المرور ضعيفة. استخدم 8 أحرف أو أكثر.':
      'La contraseña es débil. Usa 8 caracteres o más.',
  'تعذر الاتصال بالإنترنت. حاول مرة أخرى.':
      'No se pudo conectar a Internet. Inténtalo de nuevo.',
  'طريقة تسجيل الدخول غير مفعلة في Firebase.':
      'Este método de inicio de sesión no está habilitado en Firebase.',
  'لا يوجد حساب مرتبط بهذا البريد الإلكتروني.':
      'No hay una cuenta asociada a este correo electrónico.',
  'لم يُضبط رابط خادم الصوت بعد.':
      'La URL del servidor de voz aún no está configurada.',
  'يجب تسجيل الدخول قبل فتح المحادثة الصوتية.':
      'Debes iniciar sesión antes de abrir el chat de voz.',
  'تعذر التحقق من جلسة المستخدم الصوتية.':
      'No se pudo verificar la sesión de voz.',
  'استجاب خادم الصوت ببيانات غير صالحة.':
      'El servidor de voz devolvió datos no válidos.',
  'انتهت جلسة تسجيل الدخول. سجّل الدخول مجدداً.':
      'Tu sesión ha caducado. Vuelve a iniciar sesión.',
  'يجب الانضمام إلى الغرفة أولاً قبل فتح المحادثة الصوتية.':
      'Únete a la sala antes de abrir el chat de voz.',
  'خادم الصوت لم يكتمل إعداده بعد.':
      'La configuración del servidor de voz aún no está completa.',
  'تعذر التحقق من الغرفة المطلوبة.': 'No se pudo verificar la sala solicitada.',
  'تعذر الحصول على إذن الصوت لهذه الغرفة.':
      'No se pudo obtener permiso de voz para esta sala.',
  'تعذر الاتصال بخدمة الصوت الحي.':
      'No se pudo conectar al servicio de voz en directo.',
  'انتهى إذن الصوت وتعذر تجديده.':
      'El permiso de voz caducó y no se pudo renovar.',
  'لا يمكنك إرسال طلب صداقة إلى حسابك.':
      'No puedes enviar una solicitud de amistad a tu propia cuenta.',
  'هذا اللاعب موجود بالفعل في قائمة أصدقائك.':
      'Este jugador ya está en tu lista de amigos.',
  'لا يمكن إرسال طلب صداقة إلى هذا اللاعب.':
      'No se puede enviar una solicitud de amistad a este jugador.',
  'تم إرسال طلب صداقة سابقاً.': 'Ya se envió una solicitud de amistad.',
  'تعذر قبول طلب الصداقة هذا.': 'No se pudo aceptar esta solicitud de amistad.',
  'تعذر رفض طلب الصداقة هذا.': 'No se pudo rechazar esta solicitud de amistad.',
  'لا يمكن المراسلة قبل قبول الصداقة.':
      'La mensajería no está disponible hasta que se acepte la amistad.',
  'صديقك غير متصل حالياً.': 'Tu amigo está desconectado actualmente.',
  'تعذر العثور على العضو المطلوب.':
      'No se pudo encontrar al miembro solicitado.',
  'لا يمكنك إرسال رسالة لأنك لم تعد عضواً في الغرفة.':
      'No puedes enviar un mensaje porque ya no eres miembro de la sala.',
  'خدمة التذاكر لم تُضبط بعد على الخادم. تواصل مع الإدارة.': 'El servicio de tickets aún no está configurado en el servidor. Contacta con la administración.',
  'بيانات التذكرة غير صالحة. راجع الحقول ثم حاول.': 'Los datos del ticket no son válidos. Revisa los campos e inténtalo de nuevo.',
  'لا يوجد بريد إلكتروني صالح في حسابك لإرسال التذكرة.':
      'No hay un correo electrónico válido en tu cuenta para enviar el ticket.',
  'مفتاح خدمة البريد غير صالح أو منتهي. تواصل مع الإدارة لتحديثه.': 'La clave del servicio de correo no es válida o ha caducado. Contacta con la administración.',
  'وصلت خدمة البريد إلى الحد المتاح حالياً. حاول لاحقاً.':
      'El servicio de correo alcanzó su límite actual. Inténtalo más tarde.',
  'تعذر إرسال التذكرة إلى الدعم حالياً. حاول لاحقاً.':
      'No se pudo enviar el ticket al soporte ahora. Inténtalo más tarde.',
  'تعذر الاتصال بخدمة الدعم. تحقق من الإنترنت ثم حاول مجدداً.': 'No se pudo contactar con el soporte. Comprueba Internet e inténtalo de nuevo.',
  'محاولات متكررة سريعة. انتظر ثوانٍ معدودة ثم حاول مجدداً.': 'Demasiados intentos seguidos. Espera unos segundos e inténtalo de nuevo.',
  'نطاق البريد المضبوط على الخادم غير موثّق لدى مزوّد الخدمة. تواصل مع الإدارة.': 'El dominio de envío configurado en el servidor no está verificado con el proveedor de correo. Contacta con la administración.',
  'وضع البريد التجريبي يسمح بالإرسال إلى بريد حساب Resend فقط. راجع بريد الإدارة المسجل في الخادم.': 'El modo de correo de prueba solo permite enviar a la dirección de la cuenta de Resend. Revisa la dirección de administración configurada en el servidor.',
  'بريد الإدارة المسجّل على الخادم غير صالح. تواصل مع الإدارة.': 'La dirección de administración configurada en el servidor no es válida. Contacta con la administración.',
  'الموضوع: {topic}': 'Tema: {topic}',
  'عدد الأعضاء: {count}': 'Miembros: {count}',
  'أعضاء الغرفة': 'Miembros de la sala',
  'أعضاء غرفة {room}': 'Miembros de {room}',
  'اضغط مطولاً لعرض أعضاء الغرفة.':
      'Mantén pulsado para ver los miembros de la sala.',
  'لا يوجد أعضاء لعرضهم.': 'No hay miembros para mostrar.',
  'غرفة {room}. الموضوع: {topic}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Sala {room}. Tema: {topic}. Miembros: {count}. Mantén pulsado para ver los miembros de la sala.',
  'تم طرد {name} من الغرفة.': '{name} fue expulsado de la sala.',
  'تم حظر {name} من الغرفة.': '{name} fue bloqueado de la sala.',
  'تم تعيين {name} مالكاً للغرفة.':
      '{name} fue nombrado propietario de la sala.',
  'تم تفعيل وضع المتفرج لـ {name}.':
      'Se activó el modo espectador para {name}.',
  'ألغى مالك الغرفة وضع المتفرج لـ {name}.':
      'El propietario de la sala desactivó el modo espectador para {name}.',
  '{names} أرسل رسالة خاصة إليك.': '{names} te envió un mensaje privado.',
  '{name} أرسل طلب صداقة إليك.': '{name} te envió una solicitud de amistad.',
  'الألعاب': 'Juegos',
  'متاحة': 'Disponible',
  'قريباً': 'Próximamente',
  'هذه الواجهة ضمن مسار البناء الحالي. ستُستبدل بالوظيفة الكاملة في المرحلة التالية.': 'Esta pantalla forma parte del proceso de desarrollo actual. Se sustituirá por la función completa en la siguiente fase.',
  'العودة إلى الصفحة الرئيسية': 'Volver al inicio',
  'البريد الإلكتروني': 'Correo electrónico',
  'كلمة المرور': 'Contraseña',
  'هل نسيت كلمة المرور؟': '¿Olvidaste tu contraseña?',
  'تسجيل الدخول': 'Iniciar sesión',
  'إنشاء الحساب': 'Crear cuenta',
  'إنشاء حساب جديد': 'Crear una cuenta nueva',
  'لديك حساب؟ سجّل الدخول': '¿Ya tienes una cuenta? Inicia sesión',
  'تسجيل الدخول عبر Google': 'Iniciar sesión con Google',
  'عرض الشروط والخصوصية': 'Ver términos y privacidad',
  'استعادة كلمة المرور': 'Restablecer contraseña',
  'اكتب البريد المسجل في GamePlanet':
      'Escribe el correo registrado en GamePlanet',
  'إلغاء': 'Cancelar',
  'إرسال الرابط': 'Enviar enlace',
  'جارٍ الإرسال…': 'Enviando…',
  'جارٍ المتابعة…': 'Continuando…',
  'أدخل بريداً إلكترونياً صالحاً.': 'Escribe una dirección de correo válida.',
  'استخدم 8 أحرف على الأقل.': 'Usa al menos 8 caracteres.',
  'تابع إلى إكمال الملف الشخصي.': 'Continúa para completar tu perfil.',
  'تم تسجيل الدخول بنجاح.': 'Sesión iniciada correctamente.',
  'تعذر إكمال تسجيل الدخول. حاول مرة أخرى.':
      'No se pudo completar el inicio de sesión. Inténtalo de nuevo.',
  'أرسلنا رابط استعادة كلمة المرور إلى بريدك الإلكتروني. افحص البريد الوارد والبريد غير الهام.': 'Enviamos un enlace para restablecer la contraseña a tu correo. Revisa la bandeja de entrada y el correo no deseado.',
  'تعذر إرسال رابط الاستعادة. تحقق من الإنترنت ثم حاول مجدداً.': 'No se pudo enviar el enlace. Comprueba tu conexión a Internet e inténtalo de nuevo.',
  'تأكيد البريد الإلكتروني': 'Verificación de correo electrónico',
  'أرسلنا رابط التحقق إلى {email}. يرجى فتح البريد والضغط على الرابط لتأكيد حسابك والانتقال للخطوة التالية.': 'Hemos enviado un enlace de verificación a {email}. Abre tu correo y haz clic en el enlace para verificar tu cuenta y continuar.',
  'إعادة إرسال الرابط': 'Reenviar enlace',
  'يمكنك إعادة الإرسال بعد {time}': 'Puedes reenviar en {time}',
  'تم التأكيد ومتابعة': 'Verificado, continuar',
  'لم يتم تأكيد البريد الإلكتروني بعد. يرجى الضغط على الرابط في رسالتك أولاً.': 'El correo aún no ha sido verificado. Por favor, haz clic en el enlace de tu correo primero.',
  'تم تأكيد بريدك الإلكتروني بنجاح!':
      '¡Tu correo electrónico ha sido verificado con éxito!',
  'تمت إعادة إرسال رابط التحقق بنجاح.':
      'Enlace de verificación reenviado con éxito.',
  'تغيير البريد أو إلغاء': 'Cambiar correo o cancelar',
  'يمكنك إعادة الإرسال الآن': 'Puedes reenviar ahora',
  'تعذر إرسال رابط التحقق. تحقق من الإنترنت وحاول مجدداً.': 'No se pudo enviar el enlace de verificación. Comprueba tu conexión a Internet e inténtalo de nuevo.',
  'تعذر التحقق من حالة البريد. تحقق من الإنترنت وحاول مجدداً.': 'No se pudo comprobar el estado del correo. Comprueba tu conexión a Internet e inténtalo de nuevo.',
  'تسجيل Firebase يعمل على Android بعد تثبيت التطبيق، وليس في نسخة سطح المكتب التجريبية.': 'El inicio de sesión de Firebase funciona en Android después de instalar la aplicación, no en la vista previa de escritorio.',
  'إعداد Firebase غير متاح حالياً. {message}':
      'La configuración de Firebase no está disponible ahora. {message}',
  'رجوع': 'Atrás',
  'إعادة المحاولة': 'Reintentar',
  'نعم': 'Sí',
  'لا': 'No',
  'موافق': 'Aceptar',
  'حفظ': 'Guardar',
  'حذف': 'Eliminar',
  'إغلاق': 'Cerrar',
  'فتح القائمة': 'Abrir menú',
  'إغلاق القائمة': 'Cerrar menú',
  'متصل الآن': 'Conectado ahora',
  'جار التحقق من الاتصال': 'Comprobando la conexión',
  'غير متصل': 'Sin conexión',
  'الأصدقاء المتصلون': 'Amigos conectados',
  'إنشاء غرفة': 'Crear una sala',
  'الانضمام إلى غرفة': 'Unirse a una sala',
  'الغرف المحفوظة': 'Salas guardadas',
  'الرسائل': 'Mensajes',
  'اضغط للفتح': 'Toca para abrir',
  'تأكيد': 'Confirmar',
  'اختر تاريخ الميلاد': 'Elige la fecha de nacimiento',
  'تم اختيار تاريخ الميلاد.': 'Fecha de nacimiento seleccionada.',
  'يرجى إكمال جميع الحقول المطلوبة.': 'Completa todos los campos obligatorios.',
  'اكتمل ملفك الشخصي بنجاح.': 'Tu perfil se completó correctamente.',
  'تعذر حفظ الملف الشخصي. تحقق من اتصالك ثم حاول مرة أخرى.': 'No se pudo guardar tu perfil. Comprueba tu conexión e inténtalo de nuevo.',
  'أكمل ملفك الشخصي': 'Completa tu perfil',
  'هذه المعلومات تساعد اللاعبين على التعرف إليك داخل الغرف.':
      'Esta información ayuda a otros jugadores a reconocerte en las salas.',
  'الاسم الظاهر في الغرف': 'Nombre visible en las salas',
  'بين حرفين و15 حرفاً.': 'Entre 2 y 15 caracteres.',
  'اسم المستخدم أو المعرّف': 'Nombre de usuario o identificador',
  'أحرف إنجليزية أو أرقام أو شرطة سفلية فقط.':
      'Solo letras inglesas, números o guiones bajos.',
  'الجنس': 'Género',
  'ذكر': 'Hombre',
  'أنثى': 'Mujer',
  'أفضل عدم الإجابة': 'Prefiero no responder',
  'اختر الجنس للمتابعة.': 'Elige un género para continuar.',
  'اختيار تاريخ الميلاد': 'Seleccionar fecha de nacimiento',
  'تغيير تاريخ الميلاد': 'Cambiar fecha de nacimiento',
  'تم اختيار تاريخ الميلاد': 'Fecha de nacimiento seleccionada',
  'تاريخ الميلاد مطلوب للمتابعة.':
      'La fecha de nacimiento es obligatoria para continuar.',
  'النبذة الشخصية (اختياري)': 'Biografía (opcional)',
  'الدولة (اختياري)': 'País (opcional)',
  'تظهر في ملفك العام للاعبين الآخرين.':
      'Se muestra a otros jugadores en tu perfil público.',
  'جارٍ الحفظ…': 'Guardando…',
  'هيا إلى GamePlanet': 'Entrar en GamePlanet',
  'يجب أن يكون الاسم بين حرفين و15 حرفاً.':
      'El nombre debe tener entre 2 y 15 caracteres.',
  'استخدم من 3 إلى 15 حرفاً إنجليزياً أو رقماً أو شرطة سفلية.':
      'Usa de 3 a 15 letras inglesas, números o guiones bajos.',
  'لا يوجد اتصال بالإنترنت. شغّل الإنترنت ثم أعد المحاولة.':
      'No hay conexión a Internet. Actívala e inténtalo de nuevo.',
  'فشل الدخول. يرجى المحاولة مجدداً بعد التأكد من اتصال الإنترنت.': 'No se pudo iniciar sesión. Comprueba tu conexión a Internet e inténtalo de nuevo.',
  'مرحباً بكم في GamePlanet. جاري الدخول إلى اللعبة، يرجى الانتظار.': 'Te damos la bienvenida a GamePlanet. Entrando al juego, espera por favor.',
  'مرحباً بكم في GamePlanet': 'Te damos la bienvenida a GamePlanet',
  'جاري الدخول إلى اللعبة، يرجى الانتظار.':
      'Entrando al juego, espera por favor.',
  'مغادرة GamePlanet': 'Salir de GamePlanet',
  'هل تريد مغادرة GamePlanet؟': '¿Quieres salir de GamePlanet?',
  'زمن الاستجابة: {latency} مللي ثانية': 'Latencia: {latency} ms',
  'زمن الاستجابة: جار القياس': 'Latencia: midiendo',
  'زمن الاستجابة: غير متصل': 'Latencia: sin conexión',
  'الصفحة الرئيسية': 'Inicio',
  'الملف الشخصي': 'Perfil',
  'الأصدقاء': 'Amigos',
  'الإعدادات': 'Ajustes',
  'التبويب الحالي': 'Pestaña actual',
  'اختر تبويباً': 'Elige una pestaña',
  'المحدَّد حالياً': 'seleccionado actualmente',
  'التبويب: {tab}.': 'Pestaña: {tab}.',
  'وضع المتفرج للألعاب': 'Modo espectador de juegos',
  'فعّله مالك الغرفة لك. ستخرج من دائرة اللعبة فقط، والصوت يعمل كالمعتاد.': 'El propietario de la sala lo activó para ti. Solo saldrás de la rotación del juego; el chat de voz seguirá funcionando.',
  'يستخدم لأهلية الألعاب المستقبلية فقط، ولا يؤثر في الميكروفون أو الاستماع.': 'Se usa solo para la elegibilidad en juegos futuros. No afecta al micrófono ni a la escucha.',
  'لا يمكنك إلغاء وضع المتفرج لأن مالك الغرفة فعّله لك.': 'No puedes desactivar el modo espectador porque el propietario de la sala lo activó para ti.',
  'المساعدة والدعم': 'Ayuda y asistencia',
  'سياسة الخصوصية والشروط': 'Política de privacidad y condiciones',
  'تسجيل الخروج': 'Cerrar sesión',
  'انضممت إلى الغرفة {room}.': 'Te uniste a {room}.',
  'تم فتح الباب. دخلت الغرفة {room}.':
      'La puerta se abrió. Entraste en {room}.',
  'أنت محظور من هذه الغرفة.': 'Estás bloqueado en esta sala.',
  'لم تعد هذه الغرفة متاحة.': 'Esta sala ya no está disponible.',
  'تعذر الانضمام إلى الغرفة. تحقق من اتصالك أو انشر قواعد الغرف الجديدة ثم حاول مرة أخرى.': 'No se pudo unir a la sala. Comprueba tu conexión o publica las reglas nuevas y vuelve a intentarlo.',
  'غرفة خاصة': 'Sala privada',
  'خيارات الخصوصية': 'Opciones de privacidad',
  'هل تريد دق باب الغرفة {room}؟': '¿Quieres llamar a la puerta de {room}?',
  'دق الباب': 'Llamar',
  'تم دق الباب. يرجى انتظار المالك ريثما يفتح لك الباب.':
      'Has llamado. Espera a que el propietario abra la puerta.',
  'تعذر إرسال طلب الدخول. حاول مرة أخرى.':
      'No se pudo enviar la solicitud de acceso. Inténtalo de nuevo.',
  'رفض مالك الغرفة طلب الدخول.':
      'El propietario de la sala rechazó la solicitud de acceso.',
  'غرف الدردشة': 'Salas de chat',
  'غرف الدردشة: {count}': 'Salas de chat: {count}',
  'لا توجد غرف محفوظة.': 'No hay salas guardadas.',
  'لا توجد غرف دردشة.': 'No hay salas de chat.',
  'لا يوجد أعضاء حالياً': 'Aún no hay miembros',
  'مع {members}': 'Con {members}',
  'غرفة {room}. جار الانضمام إلى الغرفة.': 'Sala {room}. Uniéndote a la sala.',
  'غرفة {room}. يجري دق الباب، يرجى الانتظار.':
      'Sala {room}. Llamando a la puerta, espera.',
  'غرفة {room}. يرجى انتظار المالك ريثما يفتح لك الباب.':
      'Sala {room}. Espera a que el propietario abra la puerta.',
  'غرفة {room}. {count} أعضاء. {members}':
      'Sala {room}. {count} miembros. {members}',
  'غرفة {room}': 'Sala {room}',
  'جار الانضمام إلى الغرفة.': 'Uniéndote a la sala.',
  'يجري دق الباب، يرجى الانتظار.': 'Llamando a la puerta, espera.',
  'يرجى انتظار المالك ريثما يفتح لك الباب.':
      'Espera a que el propietario abra la puerta.',
  '{count} أعضاء · {members}': '{count} miembros · {members}',
  'اختيار نوع الغرفة.': 'Elige un tipo de sala.',
  'اسم الغرفة.': 'Nombre de la sala.',
  'اسم الغرفة من حرف إلى 20 حرفاً.':
      'El nombre de la sala debe tener entre 1 y 20 caracteres.',
  'اختر موضوع الغرفة.': 'Elige el tema de la sala.',
  'اختر موضوعاً للغرفة أو اكتب موضوعاً خاصاً.':
      'Elige un tema para la sala o escribe uno personalizado.',
  'تم إنشاء طاولة الدردشة.': 'Mesa de chat creada.',
  'اسم الغرفة': 'Nombre de la sala',
  'موضوع الغرفة': 'Tema de la sala',
  'اكتب اسم الغرفة أو استخدم اسمك.':
      'Escribe un nombre para la sala o usa tu nombre.',
  'طاولة دردشة': 'Mesa de chat',
  'استخدام اسمي': 'Usar mi nombre',
  'متابعة': 'Continuar',
  'عام': 'General',
  'سياسة': 'Política',
  'إسلام': 'Islam',
  'علوم': 'Ciencia',
  'لغات': 'Idiomas',
  'اجتماعي': 'Social',
  'نفسي': 'Bienestar',
  'موضوع خاص': 'Tema personalizado',
  'خاص': 'Personalizado',
  'اكتب موضوعك': 'Escribe tu tema',
  'هيا إلى الغرفة': 'Entrar en la sala',
  'إعدادات الدردشة الصوتية': 'Ajustes del chat de voz',
  'إعدادات الدردشة الكتابية': 'Ajustes del chat de texto',
  'هذه الإعدادات متاحة لمالك الغرفة فقط.':
      'Estos ajustes solo están disponibles para el propietario de la sala.',
  'تم إلغاء كتم جميع الأعضاء.': 'Se activó el sonido de todos los miembros.',
  'تم كتم جميع الأعضاء. المالك وحده يستطيع التحدث.':
      'Se silenció a todos los miembros. Solo el propietario puede hablar.',
  'تم السماح لجميع الأعضاء بالكتابة.':
      'Todos los miembros pueden escribir ahora.',
  'تم تعطيل الدردشة الكتابية لجميع الأعضاء. المالك وحده يستطيع الكتابة.': 'Se desactivó el chat de texto para todos los miembros. Solo el propietario puede escribir.',
  'إلغاء كتم الكل': 'Activar sonido de todos',
  'كتم الكل': 'Silenciar a todos',
  'السماح للكل بالكتابة': 'Permitir que todos escriban',
  'منع الكل من الكتابة': 'Impedir que todos escriban',
  'لا يوجد أعضاء آخرون لإدارتهم.': 'No hay otros miembros que administrar.',
  'تم كتم {name}.': 'Se silenció a {name}.',
  'تم إلغاء كتم {name}.': 'Se activó el sonido de {name}.',
  'تم منع {name} من الكتابة.': 'Se bloqueó a {name} para escribir.',
  'تم السماح لـ {name} بالكتابة.': '{name} puede escribir ahora.',
  'إلغاء كتم {name}': 'Activar sonido de {name}',
  'كتم {name}': 'Silenciar a {name}',
  'السماح لـ {name} بالكتابة': 'Permitir que {name} escriba',
  'منع {name} من الكتابة': 'Impedir que {name} escriba',
  'غرفة الدردشة': 'Sala de chat',
  'هذه الغرفة لم تعد متاحة.': 'Esta sala ya no está disponible.',
  'إجراءات الغرفة': 'Acciones de la sala',
  'كيفية لعب اللعبة': 'Cómo jugar',
  'بدء اللعبة': 'Iniciar el juego',
  'إضافة بوت': 'Añadir un bot',
  'من في الغرفة': 'Quién está en la sala',
  'جعل الغرفة خاصة': 'Hacer la sala privada',
  'جعل الغرفة عامة': 'Hacer la sala pública',
  'تغيير موضوع الغرفة': 'Cambiar tema de la sala',
  'مغادرة الغرفة': 'Salir de la sala',
  'قائمة المحظورين': 'Miembros bloqueados',
  'عدد المحظورين: {count}': 'Miembros bloqueados: {count}',
  'لا يوجد أعضاء محظورون.': 'No hay miembros bloqueados.',
  'فك الحظر': 'Desbloquear',
  'هل تريد فك الحظر عن {name}؟': '¿Quieres desbloquear a {name}?',
  'هناك أحد يدق': 'Alguien está llamando',
  'فتح الباب': 'Abrir la puerta',
  'هل تريد فتح الباب لـ {name}؟': '¿Quieres abrir la puerta a {name}?',
  'تجاهل': 'Ignorar',
  'تعيين مالك الغرفة': 'Asignar propietario de la sala',
  'هل تريد تعيين {name} مالكاً للغرفة؟':
      '¿Quieres hacer a {name} propietario de la sala?',
  'تعيينه مالكاً': 'Hacer propietario',
  'إسكات': 'Silenciar',
  'سماع': 'Activar sonido',
  'تم إسكات {name}. لن تسمع صوته.': 'Se silenció a {name}. Ya no lo oirás.',
  'تم رفع الإسكات عن {name}.': 'Se activó el sonido de {name}.',
  'لا يمكنك إسكات نفسك.': 'No puedes silenciarte a ti mismo.',
  'لا يمكن إسكات البوتات.': 'Los bots no se pueden silenciar.',
  'تعذر إسكات هذا العضو. حاول مرة أخرى.':
      'No se pudo silenciar a este miembro. Inténtalo de nuevo.',
  'طرد من الغرفة': 'Expulsar de la sala',
  'هل تريد طرد {name} من الغرفة؟': '¿Quieres expulsar a {name} de la sala?',
  'طرده من الغرفة': 'Expulsar de la sala',
  'حظر من الغرفة': 'Bloquear en la sala',
  'سيُطرد {name} ولن يستطيع الانضمام مجدداً. هل تريد المتابعة؟':
      'Se expulsará a {name} y no podrá volver a unirse. ¿Quieres continuar?',
  'حظره من الغرفة': 'Bloquear en la sala',
  'إلغاء وضع المتفرج': 'Desactivar modo espectador',
  'تفعيل وضع المتفرج': 'Activar modo espectador',
  'عرض الملف الشخصي': 'Ver perfil',
  'مالك الغرفة': 'Propietario de la sala',
  'عضو': 'Miembro',
  'داخل الدردشة الصوتية': 'En el chat de voz',
  'داخل الدردشة الصوتية · يتحدث': 'En el chat de voz · Hablando',
  'داخل الدردشة الصوتية · صامت': 'En el chat de voz · En silencio',
  'داخل الدردشة الصوتية · الميكروفون مغلق':
      'En el chat de voz · Micrófono silenciado',
  'داخل الدردشة الصوتية · الميكروفون مكتوم من المالك':
      'En el chat de voz · Silenciado por el propietario',
  'فقد الاتصال بالدردشة الصوتية': 'Perdió la conexión al chat de voz',
  'خارج الدردشة الصوتية': 'Fuera del chat de voz',
  'وضع المتفرج': 'Modo espectador',
  'وضع المتفرج المفرود': 'Modo espectador impuesto',
  'لا يمكن تفعيل وضع المتفرج لأنك خارج غرفة.':
      'No puedes activar el modo espectador porque estás fuera de una sala.',
  'لا يمكن تفعيل وضع المتفرج أثناء المباراة.':
      'No puedes activar el modo espectador durante una partida.',
  'الميكروفون مكتوم من المالك': 'Micrófono silenciado por el propietario',
  'الدردشة الكتابية معطلة': 'Chat de texto desactivado',
  'انضممت إلى الدردشة الصوتية للاستماع فقط. لا يمكنك فتح الميكروفون لأن مالك الغرفة كتمك.': 'Te uniste al chat de voz solo para escuchar. No puedes abrir el micrófono porque el propietario de la sala te silenció.',
  'انضممت إلى الدردشة الصوتية وتم فتح الميكروفون تلقائياً.':
      'Te uniste al chat de voz y el micrófono se abrió automáticamente.',
  'انضممت إلى الدردشة الصوتية. الميككروفون مغلق، اضغط فتح الميكروفون عندما تكون مستعداً.': 'Te uniste al chat de voz. El micrófono está cerrado; toca Abrir micrófono cuando estés listo.',
  'لا يمكنك فتح الميكروفون الآن لأن مالك الغرفة كتمك.': 'No puedes abrir el micrófono porque el propietario de la sala te silenció.',
  'تم فتح الميكروفون.': 'Micrófono abierto.',
  'تم إغلاق الميكروفون.': 'Micrófono cerrado.',
  'تعذر تغيير حالة الميكروفون. الاتصال الصوتي غير مستقر.':
      'No se pudo cambiar el micrófono. La conexión de voz es inestable.',
  'تعذر تغيير حالة الميكروفون. حاول مجدداً.':
      'No se pudo cambiar el micrófono. Inténtalo de nuevo.',
  'أنت غير منضم إلى الدردشة الصوتية.': 'No estás en el chat de voz.',
  'خرجت من الدردشة الصوتية.': 'Saliste del chat de voz.',
  'انضم {names} إلى الغرفة.': '{names} se unió a la sala.',
  'فتح مالك الغرفة الباب. دخل {names} إلى الغرفة.':
      'El propietario abrió la puerta. {names} entró en la sala.',
  'غادر {names} الغرفة.': '{names} salió de la sala.',
  '{name} استعاد الاتصال بالدردشة الصوتية.':
      '{name} recuperó la conexión al chat de voz.',
  '{name} انضم إلى الدردشة الصوتية.': '{name} se unió al chat de voz.',
  '{name} فقد الاتصال بالدردشة الصوتية.':
      '{name} perdió la conexión al chat de voz.',
  '{name} خرج من الدردشة الصوتية.': '{name} salió del chat de voz.',
  'قام مالك الغرفة بكتم ميكروفونك.':
      'El propietario de la sala silenció tu micrófono.',
  'ألغى مالك الغرفة كتم ميكروفونك. اضغط فتح الميكروفون عندما تكون مستعداً.': 'El propietario de la sala activó tu micrófono. Toca Abrir micrófono cuando estés listo.',
  'استعاد التطبيق الاتصال بخادم GamePlanet.':
      'GamePlanet recuperó la conexión con el servidor.',
  'فقد التطبيق الاتصال بخادم GamePlanet.':
      'GamePlanet perdió la conexión con el servidor.',
  'تمت إزالتك من الغرفة بواسطة المالك.':
      'El propietario te eliminó de la sala.',
  'أغلق مالك الغرفة هذه الغرفة.': 'El propietario cerró esta sala.',
  'هناك شخص يدق. افتح زر هناك أحد يدق لمراجعة الطلب.': 'Alguien está llamando. Abre el botón Alguien está llamando para revisar la solicitud.',
  '{name} يدق الباب.': '{name} está llamando a la puerta.',
  'هناك {count} أشخاص يدقون الباب.':
      '{count} personas están llamando a la puerta.',
  'اضغط زر هناك أحد يدق لمراجعة الطلب.':
      'Pulsa el botón Alguien está llamando para revisar la solicitud.',
  'غادر الداقّ الباب.': 'La persona en la puerta se ha ido.',
  'هناك أحد يدق: {count}. اضغط لفتح الباب.':
      'Alguien está llamando: {count}. Pulsa para abrir la puerta.',
  'فتح الباب من صلاحيات مالك الغرفة وحده.':
      'Solo el propietario de la sala puede abrir la puerta.',
  '{name} يدق الباب. فتح الباب من صلاحيات مالك الغرفة وحده.': '{name} está llamando a la puerta. Solo el propietario de la sala puede abrirla.',
  'أرسلت رسالة: {message}': 'Enviaste un mensaje: {message}',
  'رسالة من {name}: {message}': 'Mensaje de {name}: {message}',
  'بصفتك مالك الغرفة، ستُحذف الغرفة نهائياً. هل تريد المتابعة؟': 'Como propietario de la sala, esta se eliminará permanentemente. ¿Quieres continuar?',
  'هل تريد مغادرة الغرفة؟': '¿Quieres salir de la sala?',
  'أنت لست عضواً في هذه الغرفة.': 'No eres miembro de esta sala.',
  'انضمام إلى الدردشة الصوتية': 'Unirse al chat de voz',
  'الميكروفون مكتم بواسطة مالك الغرفة':
      'Micrófono silenciado por el propietario',
  'إغلاق الميكروفون': 'Cerrar micrófono',
  'فتح الميكروفون': 'Abrir micrófono',
  'اضغط للانضمام إلى الدردشة الصوتية.': 'Toca para unirte al chat de voz.',
  'لا يمكن فتح الميكروفون حتى يلغي مالك الغرفة الكتم. اضغط مطولاً للخروج من الدردشة الصوتية.': 'No puedes abrir el micrófono hasta que el propietario active tu sonido. Mantén pulsado para salir del chat de voz.',
  'اضغط لتغيير حالة الميكروفون. اضغط مطولاً للخروج من الدردشة الصوتية.': 'Toca para cambiar el estado del micrófono. Mantén pulsado para salir del chat de voz.',
  'غير منضم للصوت': 'No estás en el chat de voz',
  'تم الكتم بواسطة المالك': 'Silenciado por el propietario',
  'الميكروفون مفتوح الآن': 'El micrófono está abierto',
  'الميكروفون مغلق': 'El micrófono está apagado',
  'هناك أحد يدق: {count}': 'Alguien está llamando: {count}',
  'يجب تسجيل الدخول لفتح قائمة الأصدقاء.':
      'Inicia sesión para abrir tu lista de amigos.',
  'الطلبات المستلمة': 'Solicitudes recibidas',
  'الطلبات المرسلة': 'Solicitudes enviadas',
  'المحظورون': 'Bloqueados',
  'تعذر مزامنة قائمة الأصدقاء.': 'No se pudo sincronizar tu lista de amigos.',
  'لا يوجد أصدقاء مضافون حتى الآن.': 'Aún no tienes amigos agregados.',
  'لا توجد طلبات صداقة مرسلة.': 'No hay solicitudes de amistad enviadas.',
  'لا توجد طلبات صداقة مستلمة.': 'No hay solicitudes de amistad recibidas.',
  'لا توجد حسابات محظورة.': 'No hay cuentas bloqueadas.',
  '{name}. {presence}. عرض الملف أو إرسال رسالة.':
      '{name}. {presence}. Ver perfil o enviar un mensaje.',
  '{name}. عرض الملف الشخصي.': '{name}. Ver perfil.',
  'إرسال رسالة إلى {name}': 'Enviar un mensaje a {name}',
  'قبول طلب الصداقة': 'Aceptar solicitud de amistad',
  'رفض طلب الصداقة': 'Rechazar solicitud de amistad',
  'تم قبول {name} صديقاً.': '{name} ahora es tu amigo.',
  'تم رفض طلب الصداقة.': 'Solicitud de amistad rechazada.',
  'تم فك الحظر.': 'Usuario desbloqueado.',
  'غير متاح حالياً': 'No disponible ahora',
  'يجب تسجيل الدخول لفتح الرسائل.': 'Inicia sesión para abrir los mensajes.',
  'رسائل الغرف': 'Mensajes de salas',
  'الرسائل الخاصة': 'Mensajes privados',
  'يجب تسجيل الدخول لعرض رسائل الغرف.':
      'Inicia sesión para ver los mensajes de salas.',
  'لا توجد رسائل غرف لعرضها حالياً.':
      'No hay mensajes de salas para mostrar ahora.',
  'جار تحميل رسائل الغرفة.': 'Cargando mensajes de la sala.',
  'لا توجد رسائل في هذه الغرفة حتى الآن.': 'Aún no hay mensajes en esta sala.',
  '{name}: {message}': '{name}: {message}',
  'رسائل غرفة {room}. {preview}': 'Mensajes de {room}. {preview}',
  '{count} رسالة غير مقروءة. {message}': '{count} mensajes sin leer. {message}',
  '{count} رسالة غير مقروءة · {message}':
      '{count} mensajes sin leer · {message}',
  'لا توجد رسائل خاصة لعرضها حالياً.':
      'No hay mensajes privados para mostrar ahora.',
  'لا توجد رسائل خاصة حتى الآن.': 'Aún no hay mensajes privados.',
  'مستويات الصوت': 'Niveles de sonido',
  'الدردشة الصوتية': 'Chat de voz',
  'الحساب': 'Cuenta',
  'لغة التطبيق': 'Idioma de la aplicación',
  'يتغير التطبيق وقارئ الشاشة إلى اللغة المختارة.':
      'La aplicación y el lector de pantalla cambian al idioma seleccionado.',
  'مظهر التطبيق': 'Apariencia de la aplicación',
  'اختر الوضع الذي يناسبك. يُحفظ اختيارك تلقائياً.': 'Elige la apariencia que prefieras. Tu elección se guarda automáticamente.',
  'تم تفعيل الوضع الداكن.': 'Modo oscuro activado.',
  'تم تفعيل الوضع الفاتح.': 'Modo claro activado.',
  'الوضع الداكن السينمائي': 'Modo oscuro cinematográfico',
  'الوضع الفاتح الواضح': 'Modo claro',
  'السماح بالعمل في الخلفية': 'Permitir actividad en segundo plano',
  'يسمح باستمرار المحادثة الصوتية النشطة عند الانتقال إلى تطبيق آخر. لا يعمل هذا الخيار من دون دخولك فعلياً إلى محادثة صوتية.': 'Permite que un chat de voz activo continúe al cambiar a otra aplicación. Esta opción no tiene efecto si no entras realmente en un chat de voz.',
  'تم السماح للتطبيق بالعمل في الخلفية.':
      'Se permitió que la aplicación funcione en segundo plano.',
  'لم يمنح النظام إذن العمل في الخلفية.':
      'El sistema no concedió permiso para ejecutarse en segundo plano.',
  'اختر لغة التطبيق': 'Elige el idioma de la aplicación',
  'تم تغيير لغة التطبيق إلى {language}.':
      'El idioma de la aplicación se cambió a {language}.',
  'مستوى صوت الألعاب': 'Volumen de juegos',
  'مستوى صوت المحادثات': 'Volumen de chats',
  '{label}: {value} بالمئة': '{label}: {value} por ciento',
  '{value} بالمئة': '{value} por ciento',
  'تفعيل الميكروفون تلقائياً': 'Activar el micrófono automáticamente',
  'عند دخول غرفة صوتية. يمكنك إيقافه في أي وقت.':
      'Al entrar en una sala de voz. Puedes desactivarlo en cualquier momento.',
  'تنبيه عند مغادرة الغرفة': 'Avisar antes de salir de una sala',
  'يطلب منك التطبيق التأكيد قبل مغادرة الغرفة.':
      'La aplicación pide confirmación antes de salir de una sala.',
  'حذف الحساب': 'Eliminar cuenta',
  'الحذف النهائي لا يمكن التراجع عنه. لن يُنفّذ في نسخة الواجهة قبل ربط الخدمة الآمنة بالخادم.': 'La eliminación permanente no se puede deshacer. No estará disponible hasta conectar el servicio seguro al servidor.',
  'سيُتاح الحذف النهائي بعد ربط الخادم والتحقق من الهوية.': 'La eliminación permanente estará disponible después de integrar el servidor y verificar la identidad.',
  'فهمت': 'Entendido',
  'حذف حسابك نهائياً': 'Eliminar tu cuenta permanentemente',
  'تم تسجيل الخروج.': 'Sesión cerrada.',
  'إنشاء تذكرة دعم': 'Crear ticket de soporte',
  'مرحباً بكم في دعم التذاكر': 'Bienvenido al soporte por tickets',
  'نوع التذكرة': 'Tipo de ticket',
  'اختر نوع التذكرة.': 'Elige un tipo de ticket.',
  'عنوان التذكرة': 'Asunto del ticket',
  'العنوان من حرف إلى 15 حرفاً.':
      'El asunto debe tener entre 1 y 15 caracteres.',
  'وصف تفصيلي للتذكرة': 'Descripción detallada del ticket',
  'بين 100 و300 حرف.': 'Entre 100 y 300 caracteres.',
  'الوصف يجب أن يكون بين 100 و300 حرف.':
      'La descripción debe tener entre 100 y 300 caracteres.',
  'جار إرسال التذكرة': 'Enviando ticket',
  'إرسال التذكرة': 'Enviar ticket',
  'يرجى إكمال نوع التذكرة وجميع الحقول المطلوبة.':
      'Completa el tipo de ticket y todos los campos obligatorios.',
  'تم إرسال تذكرتك بنجاح.': 'Tu ticket se envió correctamente.',
  'اقتراح': 'Sugerencia',
  'مشكلة في التطبيق': 'Problema de la aplicación',
  'الإبلاغ عن مستخدم': 'Denunciar a un usuario',
  'إبلاغ عن {name}': 'Denuncia sobre {name}',
  'إرفاق دليل': 'Adjuntar prueba',
  'دليل البلاغ': 'Prueba de la denuncia',
  'منك': 'Tuyo',
  'منه': 'Suyo',
  'محددة': 'seleccionado',
  'غير مختارة': 'no seleccionado',
  'اضغط مرتين للتحديد، واضغط مطوّلاً للتشغيل.':
      'Toca dos veces para seleccionar, mantén pulsado para escuchar.',
  'اضغط مرتين للتحديد أو لإلغائه.':
      'Toca dos veces para seleccionar o anular la selección.',
  'اخترت {count} رسالة.': 'Has seleccionado {count} mensaje(s).',
  'لم تختر أي رسالة بعد.': 'Todavía no has seleccionado ningún mensaje.',
  'عدد الرسائل المختارة كثير. أرفق ما يكفي لإظهار ما جرى.': 'Has seleccionado demasiados mensajes. Adjunta solo lo que muestra lo ocurrido.',
  'الدليل المختار طويل. أرفق رسائل أقل.':
      'La prueba seleccionada es demasiado larga. Adjunta menos mensajes.',
  'لا توجد رسائل بينكما لإرفاقها.':
      'No hay mensajes entre ustedes para adjuntar.',
  'تعذر تحميل الرسائل. حاول مرة أخرى.':
      'No se pudieron cargar los mensajes. Inténtalo de nuevo.',
  'رسالة بلا نصّ': 'Mensaje sin texto',
  'جارٍ التحميل': 'Cargando',
  'يجب تسجيل الدخول للمتابعة.': 'Debes iniciar sesión para continuar.',
  'لا يمكنك الإبلاغ عن نفسك.': 'No puedes denunciarte a ti mismo.',
  'أضف وصفاً لما جرى قبل الإبلاغ.':
      'Añade una descripción de lo ocurrido antes de denunciar.',
  'لا توجد رسالة صوتية واحدة بين المختارات.':
      'No hay ni un solo mensaje de voz entre la selección.',
  'تم حفظ تذكرتك، لكن {count} مقطعاً صوتياً تعذر إرفاقه. باقي الدليل مرفق.': 'Tu ticket se guardó, pero {count} mensaje(s) de voz no se pudieron adjuntar. El resto de la prueba sí está adjunta.',
  'تشغيل الدليل الصوتي': 'Reproducir la prueba de voz',
  'تعذر تشغيل الدليل الصوتي.': 'No se pudo reproducir la prueba de voz.',
  'مقطع صوتي · {seconds} ثانية': 'Mensaje de voz · {seconds} segundo(s)',
  'الدليل الصوتي المرفق ({count})': 'Prueba de voz adjunta ({count})',
  'اضغط تشغيل لتسمع المقطع الذي أرفقه المُبلِّغ.':
      'Pulsa reproducir para oír el clip que adjuntó quien denuncia.',
  'مقطع {number} من الأدلة': 'Clip de prueba {number}',
  'سيُرفق معها {count} رسالة مجاورة للسياق، وستُوسَم [سياق].': 'Se adjuntarán {count} mensaje(s) cercano(s) como contexto y se marcarán [contexto].',
  'مشاكل الحسابات': 'Problemas de cuenta',
  'لا يمكنك إرسال رسالة لأن مالك الغرفة عطّل الدردشة الكتابية عنك.': 'No puedes enviar un mensaje porque el propietario de la sala desactivó el chat de texto para ti.',
  'لا يمكن أن تتجاوز الرسالة الخاصة 300 حرفاً.':
      'Un mensaje privado no puede superar los 300 caracteres.',
  'لا يمكن أن تتجاوز رسالة الغرفة 300 حرفاً.':
      'Un mensaje de sala no puede superar los 300 caracteres.',
  'تم إرسال الرسالة بنجاح.': 'Mensaje enviado correctamente.',
  'تعذر تحميل الرسائل.': 'No se pudieron cargar los mensajes.',
  'لا توجد رسائل.': 'No hay mensajes.',
  'العودة إلى الغرفة': 'Volver a la sala',
  'لا توجد جلسة مستخدم.': 'No hay sesión de usuario.',
  'الاسم': 'Nombre',
  'اسم المستخدم': 'Nombre de usuario',
  'لا توجد نبذة بعد.': 'Aún no hay biografía.',
  'تعديل الملف الشخصي': 'Editar perfil',
  'تعديل تاريخ الميلاد': 'Editar fecha de nacimiento',
  'تم حفظ تعديلات الملف الشخصي.': 'Cambios del perfil guardados.',
  'تعذر حفظ تعديلات الملف الشخصي. حاول مرة أخرى.':
      'No se pudieron guardar los cambios del perfil. Inténtalo de nuevo.',
  'الاسم الظاهر': 'Nombre para mostrar',
  'غير قابل للتعديل': 'No se puede editar',
  'لا يمكن تعديله بعد إنشاء الحساب.':
      'No se puede cambiar después de crear la cuenta.',
  'تاريخ الميلاد: {date}': 'Fecha de nacimiento: {date}',
  'النبذة الشخصية': 'Biografía personal',
  'حفظ التعديلات': 'Guardar cambios',
  'الدعم والتذاكر': 'Soporte y tickets',
  'تذاكري السابقة': 'Mis tickets anteriores',
  'لا توجد تذاكر دعم سابقة.': 'No hay tickets de soporte anteriores.',
  'قيد المراجعة': 'En revisión',
  'تمت المعالجة': 'Resuelto',
  'تاريخ السريان: 18 أغسطس 2026. تشرح هذه الصفحة كيفية استخدام GamePlanet لبياناتك وقواعد استعمال الخدمة. باستخدام التطبيق أو إنشاء حساب، توافق على هذه السياسة والشروط ضمن الحدود التي تسمح بها القوانين المطبقة في بلدك.': 'Fecha de entrada en vigor: 18 de agosto de 2026. Esta página explica cómo GamePlanet utiliza tus datos y las reglas para usar el servicio. Al usar la aplicación o crear una cuenta, aceptas esta política y estas condiciones dentro de los límites permitidos por las leyes aplicables en tu país.',
  'GamePlanet منصة اجتماعية صوتية موجهة لتجربة قابلة للاستخدام مع قارئات الشاشة. تتيح إنشاء غرف دردشة والانضمام إليها، وإدارة الملف الشخصي، وإرسال الرسائل النصية، وطلب الدعم. قد تضاف ألعاب أو محادثة صوتية حية في إصدارات لاحقة بعد تفعيلها فعلياً داخل التطبيق.': 'GamePlanet es una plataforma social de voz diseñada para una experiencia utilizable con lectores de pantalla. Permite crear y unirse a salas de chat, administrar tu perfil, enviar mensajes de texto y solicitar soporte. Podrían añadirse juegos o chat de voz en directo en versiones posteriores después de habilitarlos realmente en la aplicación.',
  'نعالج بيانات الحساب اللازمة لتشغيله، مثل معرّف المستخدم واسم العرض واسم المستخدم وصورة الملف الشخصي عند تقديمها. كما نعالج بيانات الغرف، مثل اسم الغرفة وموضوعها وأعضائها وطلبات الانضمام والرسائل النصية. إذا استخدمت الدعم، تعالج بيانات التذكرة التي ترسلها. لا يطلب التطبيق كلمات مرور حساب Google ولا يراها.': 'Procesamos los datos de cuenta necesarios para su funcionamiento, como el ID de usuario, el nombre para mostrar, el nombre de usuario y la foto de perfil cuando se proporciona. También procesamos datos de salas, como el nombre, tema, miembros, solicitudes de acceso y mensajes de texto. Si utilizas soporte, procesamos los datos del ticket que envías. La aplicación no solicita ni ve la contraseña de tu cuenta de Google.',
  'يستخدم التطبيق خدمات Firebase للمصادقة وقاعدة البيانات. قد تحتفظ هذه الخدمات بجلسة مسجلة ونسخة محلية مؤقتة من البيانات لتسهيل فتح التطبيق عند ضعف الاتصال، ثم تزامن التغييرات عند عودة الإنترنت. لا يعني التخزين المحلي أن البيانات غير حقيقية؛ بل يعني أن أحدث التغييرات قد لا تظهر على الأجهزة الأخرى إلى أن تنجح المزامنة.': 'La aplicación usa servicios de Firebase para la autenticación y la base de datos. Estos servicios pueden conservar una sesión iniciada y una copia local temporal de los datos para facilitar la apertura de la aplicación con conexión débil y luego sincronizar los cambios cuando vuelva Internet. El almacenamiento local no significa que los datos no sean reales; significa que los cambios más recientes pueden no aparecer en otros dispositivos hasta que la sincronización tenga éxito.',
  'يطلب التطبيق إذن الميكروفون عند الحاجة إلى خصائص صوتية، وإذن الإشعارات لإبلاغك بالأحداث المسموح بها. خيار العمل في الخلفية يطلب من Android استثناء تحسين البطارية تمهيداً لاستمرار المكالمة الصوتية الحية عند الانتقال بين الشاشات. لا ينقل الإصدار الحالي صوتاً حياً إلى مستخدمين آخرين قبل تفعيل خدمة الصوت الفعلية. يمكنك رفض أي إذن أو إلغاؤه من إعدادات Android، وقد تتوقف الميزة المرتبطة به عن العمل.': 'La aplicación solicita permiso de micrófono cuando las funciones de voz lo necesitan y permiso de notificaciones para avisarte de los eventos permitidos. La opción de actividad en segundo plano solicita a Android una excepción de optimización de batería para preparar la continuidad de una llamada de voz en directo al pasar entre pantallas. La versión actual no transmite voz en directo a otros usuarios antes de habilitar el servicio de voz real. Puedes rechazar o revocar cualquier permiso en los ajustes de Android; la función relacionada podría dejar de funcionar.',
  'نستخدم البيانات لتسجيل الدخول، وعرض الملف الشخصي، وتشغيل الغرف وطلبات فتح الباب والرسائل، وحماية الحسابات، والاستجابة لتذاكر الدعم، وتحسين موثوقية الخدمة. لا نبيع البيانات الشخصية. لا نستخدم محتوى الرسائل أو الصوت للإعلانات الموجهة في هذا الإصدار.': 'Usamos los datos para iniciar sesión, mostrar perfiles, operar salas, solicitudes de apertura de puerta y mensajes, proteger cuentas, responder a tickets de soporte y mejorar la fiabilidad del servicio. No vendemos datos personales. No usamos el contenido de mensajes o voz para publicidad dirigida en esta versión.',
  'أنت مسؤول عن المحتوى الذي تنشره وعن احترام الآخرين. يحظر التهديد والمضايقة والتحرش وخطاب الكراهية وانتحال الشخصية والاحتيال ونشر معلومات شخصية عن الآخرين دون إذنهم، وكذلك تعطيل الغرف أو تجاوز قرارات الحظر. يستطيع مالك الغرفة إدارة المشاركين داخل غرفته، بما في ذلك القبول والطرد والحظر والإدارة الكتابية والصوتية وفق الخصائص المتاحة.': 'Eres responsable del contenido que publicas y de respetar a los demás. Se prohíben las amenazas, la intimidación, el acoso, el discurso de odio, la suplantación de identidad, el fraude, la publicación de información personal de otras personas sin permiso, la interrupción de salas y eludir decisiones de bloqueo. El propietario de la sala puede gestionar a los participantes, incluidos aceptarlos, expulsarlos, bloquearlos y moderar el texto y la voz según las funciones disponibles.',
  'استخدم اسم عرض لا يكشف معلومات حساسة، ولا تشارك كلمات المرور أو بيانات البطاقة أو العنوان أو الموقع الدقيق في الغرف. استخدم «المساعدة والدعم» للإبلاغ عن مشكلة أو طلب مساعدة. لا تعتمد ميزة الحظر وحدها كبديل عن الإبلاغ للجهات المختصة عند وجود خطر فوري أو تهديد جدي.': 'Usa un nombre para mostrar que no revele información sensible y no compartas contraseñas, datos de tarjetas, tu dirección o ubicación exacta en las salas. Usa Ayuda y soporte para informar de un problema o pedir ayuda. No dependas solo del bloqueo en lugar de informar a las autoridades competentes cuando exista peligro inmediato o una amenaza seria.',
  'تحتفظ الخدمة بالبيانات ما دامت ضرورية لتشغيل الحساب والغرف والدعم أو للامتثال للالتزامات المشروعة. قد تبقى نسخ احتياطية لمدة محدودة بعد الحذف. حذف الحساب النهائي يحتاج آلية خادم آمنة والتحقق من الهوية؛ لا يعتبر إلغاء تثبيت التطبيق حذفاً للحساب أو للبيانات المخزنة في الخدمة.': 'El servicio conserva los datos mientras sean necesarios para operar la cuenta, las salas y el soporte, o para cumplir obligaciones legítimas. Las copias de seguridad pueden mantenerse durante un periodo limitado después de la eliminación. La eliminación final de la cuenta requiere un mecanismo de servidor seguro y verificación de identidad; desinstalar la aplicación no elimina la cuenta ni los datos almacenados por el servicio.',
  'لا تستخدم الخدمة إذا كنت دون السن القانوني لاستخدام خدمات الإنترنت في بلدك أو إذا كان يلزمك إذن ولي الأمر ولم تحصل عليه. عند إضافة متطلبات عمر أو موافقة خاصة بالبلد، يلتزم المستخدم بها قبل إنشاء الحساب.': 'No uses el servicio si no tienes la edad legal para utilizar servicios de Internet en tu país o si necesitas permiso parental y no lo has obtenido. Cuando se añadan requisitos de edad o consentimiento específicos del país, el usuario debe cumplirlos antes de crear una cuenta.',
  'قد نحدّث هذه السياسة أو الشروط أو خصائص الخدمة عند إضافة وظائف جديدة أو لأسباب أمنية أو قانونية. سنعرض تاريخ السريان المحدث داخل التطبيق. تعمل الخدمة حسب توفر الإنترنت وخدمات الطرف الثالث، ولا نضمن استمرار كل ميزة أو عدم انقطاعها في جميع الأوقات.': 'Podemos actualizar esta política, estas condiciones o las funciones del servicio al añadir nuevas funciones o por motivos de seguridad o legales. Mostraremos la fecha de entrada en vigor actualizada dentro de la aplicación. El servicio depende de la disponibilidad de Internet y de servicios de terceros, y no garantizamos que todas las funciones continúen o no se interrumpan en todo momento.',
  'للاستفسار عن الحساب أو الخصوصية أو طلب الوصول أو التصحيح أو الحذف، استخدم «المساعدة والدعم» داخل التطبيق. قبل النشر العام على أي متجر، يجب على الجهة المالكة إضافة اسمها القانوني وبريد دعم عام وسياسة خصوصية منشورة على رابط ويب عام في بيانات المتجر؛ لا ينبغي اختراع عنوان أو بريد لا تملكه الجهة المالكة.': 'Para consultas sobre la cuenta o privacidad, o para solicitar acceso, corrección o eliminación, usa Ayuda y soporte en la aplicación. Antes de publicar públicamente en cualquier tienda, el propietario debe añadir su nombre legal, un correo de soporte público y una política de privacidad publicada en un enlace web público en la ficha de la tienda; no se debe inventar una dirección o correo que el propietario no tenga.',
  'يجب تسجيل الدخول لعرض الملف الشخصي.': 'Inicia sesión para ver el perfil.',
  'ملفك الشخصي': 'Tu perfil',
  'فتح ملفي الشخصي': 'Abrir mi perfil',
  'ملف {name}': 'Perfil de {name}',
  'الحالة': 'Estado',
  'تاريخ الميلاد': 'Fecha de nacimiento',
  'الدولة': 'País',
  'لم يحدد الدولة': 'No se indicó ningún país',
  'النبذة': 'Biografía',
  'لا توجد نبذة شخصية.': 'No hay biografía personal.',
  'تعذر قراءة حالة الصداقة.': 'No se pudo leer el estado de amistad.',
  'إرسال رسالة خاصة': 'Enviar mensaje privado',
  'لا يمكنك مراسلة مستخدم محظور.':
      'No puedes enviar mensajes a un usuario bloqueado.',
  'تتطلب الرسائل الخاصة قبول طلب الصداقة أولاً.': 'Los mensajes privados requieren primero una solicitud de amistad aceptada.',
  'تم إرسال طلب الصداقة': 'Solicitud de amistad enviada',
  'لديك طلب صداقة منه': 'Tienes una solicitud de amistad de este usuario',
  'إرسال طلب صداقة': 'Enviar solicitud de amistad',
  'حظر المستخدم': 'Bloquear usuario',
  'هل تريد حظر {name}؟': '¿Quieres bloquear a {name}?',
  'تم إرسال طلب الصداقة إلى {name}.': 'Solicitud de amistad enviada a {name}.',
  'تم حظر {name}.': '{name} ha sido bloqueado.',
  'تم فك الحظر عن {name}.': '{name} ha sido desbloqueado.',
  'يفضل عدم الإجابة': 'Prefiero no responder',
  'العربية': 'Árabe',
  'اكتب رسالة قبل الإرسال.': 'Escribe un mensaje antes de enviarlo.',
  'يجب تسجيل الدخول للمراسلة.': 'Inicia sesión para enviar mensajes.',
  'تعذر تحميل ملف الصديق.': 'No se pudo cargar el perfil de tu amigo.',
  'هذا الملف لم يعد متاحاً.': 'Este perfil ya no está disponible.',
  'رسائل {name}': 'Mensajes con {name}',
  '{name} متصل الآن.': '{name} está conectado.',
  '{name} غير متصل حالياً. لا يمكن إرسال رسالة الآن.':
      '{name} está desconectado. No puedes enviar un mensaje ahora.',
  'تعذر تحميل المحادثة.': 'No se pudo cargar la conversación.',
  'لا توجد رسائل. اكتب أول رسالة عند اتصال صديقك.':
      'No hay mensajes. Escribe el primero cuando tu amigo esté conectado.',
  'اكتب رسالة': 'Escribe un mensaje',
  'إرسال': 'Enviar',
  'رسالة خاصة من {name}: {message}': 'Mensaje privado de {name}: {message}',
  'أنت': 'Tú',
  'الجولة': 'Ronda ',
  'الجولات المتبقية': 'Rondas restantes ',
  'قائمتي': 'Mi lista',
  'جارٍ تعيين {name} مالكاً للغرفة.': 'Asignando la sala a {name}...',
  'مقابل': 'contra',
  'لاعب': 'Un jugador',
  'حركة تلقائية': 'movimiento automático',
  'فاز {name} بالجولة. النتيجة {score}.':
      '{name} ganó la ronda. El marcador es {score}.',
  'فاز {name} بالمباراة. النتيجة {score}.':
      '{name} ganó el partido. El marcador es {score}.',
  'تعادل في الجولة. النتيجة {score}.':
      'La ronda terminó en empate. El marcador es {score}.',
  'انتهى وقت {name}، والنقطة ذهبت إلى خصمه.':
      'Se acabó el tiempo de {name}, y el punto fue para su rival.',
  'انتهت المباراة بفوز {name}.':
      'El partido terminó con la victoria de {name}.',
  '{first}{firstScore}، {second}{secondScore}. الجولة{round}، الجولات المتبقية{remaining}.': '{first} {firstScore}, {second} {secondScore}. Ronda {round}, {remaining} rondas restantes.',
  'الجولة {round}: متبقي {seconds} ثوانٍ.':
      'Ronda {round}: quedan {seconds} segundos.',
  'الجولة {round}: اللاعبان يختاران. (متبقي {seconds} ث)': 'Ronda {round}: ambos jugadores están eligiendo. (quedan {seconds} segundos)',
  'الجولة السابقة: {details}، وانتهت بالتعادل.':
      'Ronda anterior: {details}, y terminó en empate.',
  'الجولة السابقة: {details}، وفاز {name} بالجولة.':
      'Ronda anterior: {details}, y {name} ganó la ronda.',
  // GAME_IMPORT:STRINGS:dark-island:es
  '{runner} في المنطقة {region}، {distance} متر':
      '{runner} en la región {region}, {distance} metros',
  '، ': ', ',
  'أصيبت الحارسة، الضرر المتبقي {strikes}':
      'La Guardiana ha sido golpeada, {strikes} golpes restantes',
  'الهارب {runner} يهاجم الحارسة، الضرر {damage}':
      'El fugitivo {runner} está atacando a la Guardiana, daño {damage}',
  'أطلقت هجومك على {target}، الضرر {damage}':
      'Lanzaste tu ataque contra {target}, daño {damage}',
  'انطلقت هجمتك، صحة {target} المتبقية {remaining}':
      'Tu ataque ha sido lanzado, la salud restante de {target} es {remaining}',
  '{attacker} يهاجمك الآن، الضرر المتوقّع {damage}':
      '{attacker} te está atacando ahora, daño previsto {damage}',
  '{guardian} هاجمك، صحتك المتبقية {remaining}':
      '{guardian} te atacó, tu salud restante es {remaining}',
  '{guardian} هاجم {runner}، صحته المتبقية {remaining}':
      '{guardian} atacó a {runner}, su salud restante es {remaining}',
  'تلقت الضربة، صحتك المتبقية {remaining}':
      'Recibiste el golpe, tu salud restante es {remaining}',
  'الهارب {runner} تلقّى الضربة، صحته المتبقية {remaining}':
      'El fugitivo {runner} recibió el golpe, su salud restante es {remaining}',
  'أنت بعيد عن صندوق الإمداد':
      'Estás demasiado lejos de la caja de suministros',
  'أنت حارس الجزيرة، بانتظار هبوط الهاربين على الجزيرة...': 'Eres el Guardián de la Isla, esperando a que los fugitivos caigan en la isla...',
  'أنت متفرج ولا تشارك في اللعب': 'Eres espectador y no participas en el juego',
  'أين الحارسة؟': '¿Dónde está la Guardiana?',
  'أين الرفاق؟': '¿Dónde están mis compañeros?',
  'أين الهاربون؟': '¿Dónde están los fugitivos?',
  'إضافة البوت متاحة لمالك الغرفة فقط.':
      'Solo el dueño de la sala puede añadir un bot.',
  'إضافة بوت إلى جزيرة الظلام': 'Añadir un bot a Isla Oscura',
  'اختر حارس جزيرة الظلام': 'Elige a la Guardiana de Isla Oscura',
  'اختر مستوى البوت. سيختار الخادم اسمًا من قائمة اللغة الحالية لهاتفك.': 'Elige la dificultad del bot. El servidor elegirá un nombre de la lista del idioma actual de tu teléfono.',
  'اختيارات بدء اللعبة غير صالحة؛ راجع اللاعبين والمتفرجين':
      'Selecciones de inicio no válidas; revisa los jugadores y espectadores',
  'استولى الحارس على صندوق الإمداد وحصل على {reward}!':
      '¡La Guardiana capturó la caja de suministros y obtuvo {reward}!',
  'اضغط مرتين للتنفيذ': 'Toca dos veces para actuar',
  'اضغط مطولاً لفك القفل': 'Mantén presionado para desbloquear',
  'اكتمل الإنزال الجوي، بدأت المطاردة!':
      '¡Descenso aéreo completado, comenzó la persecución!',
  'الاتصال غير مستقر': 'La conexión es inestable',
  'البطاقات': 'Cartas',
  'البوتات المضافة: {bots}': 'Bots añadidos: {bots}',
  'التحكم بالإيماءات. الوضع الحالي: {mode}. اسحب بإصبع أو بإصبعين إلى الأعلى أو الأسفل للحركة أو البطاقة، إلى اليسار للمنطقة أو السرعة، وإلى اليمين لتبديل الوضع.': 'Control por gestos. Modo actual: {mode}. Desliza con uno o dos dedos hacia arriba o abajo para moverte o usar cartas, hacia la izquierda para región o velocidad, y hacia la derecha para alternar modo.',
  'التحكم بالإيماءات. الوضع الحالي: {mode}. اسحب بإصبعين إلى الأعلى أو الأسفل للحركة أو البطاقة، إلى اليسار للمنطقة أو السرعة، وإلى اليمين لتبديل الوضع.': 'Controles por gestos. Modo actual: {mode}. Desliza hacia arriba o abajo con dos dedos para moverte o usar una carta, hacia la izquierda para cambiar de región o activar la velocidad, y hacia la derecha para cambiar de modo.',
  // **قالب التلميح الحيّ (ع١٦).** صيغتان أعلاه كانتا تُكتبان كاملتين في المعجم
  // بـ«إصبع» و«إصبعين»، فيتكرّر نصّ التلميح في مكانين ويفترقان عند أوّل تعديل.
  // وهذا المفتاح **يُبنى بـ`{hints}`** وحدها: الرأس ثابت، والتفصيل يأتي من
  // القاعدة عبر `darkIslandGestureHintKey`. و**غيابه عن المعجم كان يُسقط
  // الإعلان إلى العربية** في اللغات الثلاث بلا أن يشتكي حارس.
  'التحكم بالإيماءات. الوضع الحالي: {mode}. {hints}':
      'Control por gestos. Modo actual: {mode}. {hints}',
  // **وجملة الإيماءة الواحدة** — تُبنى لكل اتجاه على حدة ثم تُوصل بـ`·`.
  // وهذا المفتاح هو ما يجعل التلميح مُترجَماً: بدونه كان النصّ يُركَّب بالعربية
  // في الكود (`'اسحب $direction $action'`) فيبقى عربياً في اللغات الثلاث.
  'اسحب {direction} {action}': 'Desliza {direction} {action}',
  // **وزرّ الشرح بالطلب (ع١٧).** كان شرح الإيماءات يُلقى تلقائياً عند بدء
  // المباراة (وهو `liveRegion`)، فيسمعه اللاعب قبل أن يفعل شيئاً. وصار
  // يُقرأ **بالاستكشاف** ويُعلَن **بالطلب** من هذا الزرّ.
  'كيف ألعب؟ اسمع التحكم بالإيماءات وحالة اللعب':
      '¿Cómo juego? Escucha los controles por gestos y el estado del juego',
  // **والاتجاهات والأفعال مفاتيح قائمة بذاتها لا كلمات مبثوثة (ع١٦).** كانت
  // الاثنتا عشرة كلمةً تُركَّب داخل جملة عربية في الكود، فلا تصلح مفتاحاً لأن
  // معجم اللغات **لا يحمل كلمةً منفردة** بل يحمل ما طُلب منه. ووجودها هنا
  // هو ما يجعل التلميح مُترجَماً كاملاً لا رأسَه وحده.
  'للأعلى': 'hacia arriba',
  'للأسفل': 'hacia abajo',
  'لليسار': 'hacia la izquierda',
  'لليمين': 'hacia la derecha',
  'للتقدّم': 'para avanzar',
  'للتقهقر': 'para retroceder',
  'للمنطقة التالية': 'para la siguiente región',
  'للإخفاء': 'para ocultarte',
  'لإنقاذ هارب مشتَبك': 'para rescatar a un fugitivo enganchado',
  'للهجوم': 'para atacar',
  'للسرعة': 'para la velocidad',
  'لتبديل الوضع': 'para cambiar de modo',
  'التحكم: إيماءات بإصبع أو إصبعين — الوضع الحالي: {mode}':
      'Controles: gestos con uno o dos dedos — Modo actual: {mode}',
  'التحكم: إيماءات بإصبعين فقط — الوضع الحالي: {mode}':
      'Controles: solo gestos con dos dedos — modo actual: {mode}',
  'الجنوبية': 'sur',
  'الحارسة في المنطقة {region}، {distance} متر':
      'La Guardiana está en la región {region}, a {distance} metros',
  'تحذير: الحارس يقترب، {distance} أمتار':
      'Atención: la Guardiana se acerca, {distance} metros',
  'الحارس يبتعد، {distance} أمتار': 'La Guardiana se aleja, {distance} metros',
  'الحارس يبتعد': 'La Guardiana se aleja',
  'الحارسة مختفية': 'La Guardiana está oculta',
  'الحارسة: {strikes} ضربات متبقية': 'Guardiana: {strikes} golpes restantes',
  'الحركة والبطاقات الأساسية تتم بإيماءات بإصبعين فقط: أعلى وأسفل للحركة أو البطاقة، يسار لتغيير المنطقة أو تفعيل السرعة، ويمين للتبديل بين الدفاع والهجوم. الميكروفون للدردشة الصوتية ولا يغيّر قواعد المطاردة.': 'El movimiento y las cartas principales se controlan solo con gestos de dos dedos: arriba y abajo para moverte o usar una carta, izquierda para cambiar de región o activar la velocidad, y derecha para alternar entre defensa y ataque. El micrófono es para el chat de voz y no cambia las reglas de la persecución.',
  'الدفاع': 'Defensa',
  'الشرقية': 'este',
  'الشمالية': 'norte',
  'الضربة {strike}، الضربة التالية بعد ثانيتين':
      'Golpe {strike}, el siguiente golpe en dos segundos',
  'الغربية': 'oeste',
  'اللعبة غير جاهزة، يجب وجود حارس وهارب حي':
      'El juego no está listo: se requieren una Guardiana y un fugitivo vivo',
  'المتبقي {minutes} دقيقة و{seconds} ثانية':
      'Quedan {minutes} minutos y {seconds} segundos',
  'المتفرج لا يمكنه فتح الإمداد':
      'Los espectadores no pueden abrir cajas de suministros',
  'المرحلة {phase} — الوضع: {mode}': 'Fase {phase} — modo: {mode}',
  'المرحلة الحالية {phase}، الوضع الحالي {mode}':
      'Fase actual {phase}, modo actual {mode}',
  'المنطقة {region}': 'región {region}',
  'المنطقة {region}، {distance} متر': 'región {region}, {distance} metros',
  'الهارب {runner} مات بتأخره في الطائرة':
      'El fugitivo {runner} murió por retrasarse en el avión',
  'الهجوم': 'Ataque',
  'الهجوم: {attack} — الإنقاذ: {rescue} — السرعة: {speed}':
      'Ataque: {attack} — Rescate: {rescue} — Velocidad: {speed}',
  'الوسطى': 'central',
  'انتظر بدء المباراة واختيار الحارس':
      'Espera a que empiece la partida y se elija a la Guardiana',
  'انتظر بدء المباراة واختيار الحارس من مالك الغرفة': 'Espera a que el dueño de la sala inicie la partida y elija a la Guardiana',
  'انتهت المباراة': 'La partida ha terminado',
  'انتهت المباراة، تم إعلان الفائز':
      'La partida ha terminado, se ha declarado un ganador',
  'انتهت زيادة سرعة {player}':
      'El aumento de velocidad de {player} ha terminado',
  'انتهت زيادة سرعتك، عادت حركتك عادية': 'Tu aumento de velocidad ha terminado, tu movimiento vuelve a la normalidad',
  'انتهت صلاحية صندوق الإمداد واختفى':
      'La caja de suministros caducó y desapareció',
  'انتهى اختفاء {player}': '{player} ya no es invisible',
  'انتهى اختفاؤك، عدت مرئياً':
      'Tu invisibilidad ha terminado, vuelves a ser visible',
  'بانتظار بدء المباراة واختيار الحارس من مالك الغرفة': 'Esperando a que el dueño de la sala inicie la partida y elija a la Guardiana',
  'بدء اللعبة متاح لمالك الغرفة فقط':
      'Solo el dueño de la sala puede iniciar el juego',
  'بدء اللعبة متاح لمالك الغرفة فقط.':
      'Solo el dueño de la sala puede iniciar el juego.',
  'بدأ الاشتباك، وضع الدفاع معطل':
      'Cuerpo a cuerpo iniciado, la defensa está desactivada',
  'بدأت اللعبة ولا يمكن إضافة لاعب جديد':
      'La partida ha comenzado, ningún jugador nuevo puede unirse',
  'بدأت المرحلة {phase}': 'La fase {phase} ha comenzado',
  'بطاقة اختفاء نادرة': 'una carta de invisibilidad rara',
  'بطاقة سرعة مضاعفة': 'una carta de velocidad doble',
  'بطاقة هجوم إضافية': 'una carta de ataque adicional',
  'بوت صعب': 'Bot difícil',
  'بوت عادي': 'Bot normal',
  'تحتاج جزيرة الظلام إلى حارس وهارب واحد على الأقل. أضف لاعبًا أو بوتًا قبل البدء.': 'Isla Oscura necesita una Guardiana y al menos un fugitivo. Añade un jugador o un bot antes de empezar.',
  'تظهر معلومات الموقع والوقت عبر أزرار الاستعلام المتاحة لقارئ الشاشة بعد بدء المباراة.': 'La información de posición y tiempo aparece mediante los botones de consulta disponibles para el lector de pantalla tras empezar la partida.',
  'تعذر التحقق من هوية الاتصال':
      'No se pudo verificar la identidad de la conexión',
  'تعذر تنفيذ العملية': 'No se pudo realizar la acción',
  'تم إقصاء الهارب': 'El fugitivo ha sido eliminado',
  'تم إقصاء الهارب {runner}': 'El fugitivo {runner} ha sido eliminado',
  'تم إقصاؤك من المباراة، لقد خسرت':
      'Has sido eliminado de la partida, has perdido',
  'تم إقصاؤك ولا يمكنك تنفيذ هذا الفعل':
      'Has sido eliminado y no puedes realizar esta acción',
  'لم يُحدَّد لاعب صالح لهذا الطلب؛ أعد المحاولة': 'No se indicó ningún jugador válido para esta solicitud; inténtalo de nuevo',
  'تم اختيار الحارس وبدأت جزيرة الظلام.':
      'Se ha elegido a la Guardiana y ha comenzado Isla Oscura.',
  'تم الإنقاذ، انتقلت إلى المنطقة الآمنة':
      'Rescatado, trasladado a la región segura',
  'تم الهبوط بنجاح! بانتظار اكتمال هبوط باقي الهاربين...': '¡Aterrizaje exitoso! Esperando a que el resto de los fugitivos descienda...',
  'تم تثبيت دورك ولا يمكن تغييره الآن':
      'Tu rol está bloqueado y ya no se puede cambiar',
  'تم تفعيل الاختفاء، المدة دقيقة واحدة':
      'Invisibilidad activada, dura un minuto',
  'تم تفعيل زيادة السرعة، المدة دقيقتان':
      'Velocidad aumentada activada, dura dos minutos',
  'تم تفعيل وضع الدفاع': 'Modo defensa activado',
  'تم تفعيل وضع الهجوم': 'Modo ataque activado',
  'تم حجز المواجهة': 'El enfrentamiento está reservado',
  'تمت إعادة بطاقة الهجوم، الحارسة خارج المدى أو الاتجاه': 'Carta de ataque devuelta, la Guardiana está fuera de alcance o de orientación',
  'جارٍ إضافة بوت صعب.': 'Añadiendo un bot difícil.',
  'جارٍ إضافة بوت عادي.': 'Añadiendo un bot normal.',
  'جارٍ الاتصال': 'Conectando',
  'جارٍ فك الأقفال...': 'Desbloqueando pestillos...',
  'جزيرة الظلام': 'Isla Oscura',
  'جزيرة الظلام، المرحلة {phase}': 'Isla Oscura, fase {phase}',
  'حاجز أمامك': 'Un muro te bloquea el paso',
  'حقيبة إسعاف وشفاء': 'un botiquín de primeros auxilios y curación',
  'خطأ في الاتصال': 'Error de conexión',
  'خطأ: {error}': 'Error: {error}',
  'سبقك لاعب آخر واستولى على محتوى الإمداد':
      'Otro jugador llegó primero y se llevó los suministros',
  'سطح اللعب بالإيماءات. اسحب بإصبع أو بإصبعين للتنفيذ.':
      'Superficie de juego gestual. Desliza con uno o dos dedos para ejecutar.',
  'سطح اللعب بالإيماءات. اسحب بإصبعين فقط للتنفيذ.':
      'Superficie de juego por gestos. Desliza solo con dos dedos para actuar.',
  'سقطت الطائرة وتم إقصاء الهارب المتأخر':
      'El avión se estrelló y el fugitivo rezagado fue eliminado',
  'صندوق إمداد جوي يسقط بالمظلة في المنطقة {region}!':
      '¡Un suministro aéreo cae en paracaídas en la región {region}!',
  'صندوق الإمداد أمامك! اضغط مطولاً لفك القفل':
      '¡Caja de suministros frente a ti! Mantén presionado para desbloquear',
  'صندوق الإمداد على بعد {distance} متراً':
      'La caja de suministros está a {distance} metros',
  'ضرباتك المتبقية: {strikes}': 'Tus golpes restantes: {strikes}',
  'عتاد إضافي': 'equipo adicional',
  'غير معروفة': 'desconocida',
  'فتح الهارب {runner} صندوق الإمداد وحصل على {reward}!':
      '¡El fugitivo {runner} abrió la caja de suministros y obtuvo {reward}!',
  'فشل الاتصال': 'Fallo de conexión',
  'كم يتبقى من الاختفاء؟': '¿Cuánto tiempo de invisibilidad queda?',
  'كم يتبقى من زيادة السرعة؟': '¿Cuánto tiempo de velocidad aumentada queda?',
  'كيفية لعب جزيرة الظلام': 'Cómo jugar a Isla Oscura',
  'لا توجد بطاقة متاحة': 'No hay cartas disponibles',
  'لا يمكن إضافة بوت والمباراة جارية.':
      'No se puede añadir un bot mientras la partida está en curso.',
  'لا يمكن التحرك أثناء مرحلة الهبوط من الطائرة':
      'No te puedes mover durante la fase de descenso del avión',
  'لا يمكن طرد البوت والمباراة جارية.':
      'No se puede expulsar un bot mientras la partida está en curso.',
  'لا يمكنك إنقاذ نفسك': 'No puedes rescatarte a ti mismo',
  'لا يمكنك مهاجمة الحارسة الآن، إنها في اشتباك مع هارب': 'No puedes atacar a la Guardiana ahora, está en cuerpo a cuerpo con un fugitivo',
  'لا يمكنك مهاجمة هارب آخر، يمكنك مهاجمة الحارسة فقط':
      'No puedes atacar a otro fugitivo, solo puedes atacar a la Guardiana',
  'لا يوجد صندوق إمداد متاح حالياً':
      'No hay ninguna caja de suministros disponible en este momento',
  'لا يوجد هارب مشتَبك يحتاج إلى الإنقاذ':
      'Ningún fugitivo en cuerpo a cuerpo necesita rescate',
  'بطاقة الإنقاذ تُنقذ هارباً آخر، ولا يوجد معك هارب آخر. بطاقة الاختفاء تظهر في المرحلة الرابعة': 'La carta de rescate salva a otro fugitivo, y no tienes otro contigo. La carta de invisibilidad aparece en la cuarta etapa',
  'لا يوجد هاربون': 'No hay fugitivos',
  'لاعب نشط': 'jugador activo',
  'لم تبدأ اللعبة بعد؛ انتظر اختيار الحارس من مالك الغرفة': 'El juego aún no ha empezado; espera a que el dueño de la sala elija a la Guardiana',
  'لم تنزل من الطائرة في الوقت المحدد! لقد سقطت الطائرة وخسرت المباراة.': '¡No saltaste del avión a tiempo! El avión se estrelló y perdiste la partida.',
  'لم يكتمل اتصال جزيرة الظلام. افتح لوحة اللعبة ثم حاول مرة أخرى.': 'La conexión con Isla Oscura no se completó. Abre el panel del juego e inténtalo de nuevo.',
  // **والجملة العامّة لا تُشتقّ من الخاصّة (ع١٦).** «جزيرة الظلام» في النصّ اسم
  // لعبة، وجملة حجر‑ورق‑مقص لا تسمّي لعبتها لأنها تُقال من أيّ لعبة تستدعي
  // الاتصال. فلا تصلح إحداهما بديلاً عن الأخرى، ولو تشابهتا في الشكل.
  'لم يكتمل اتصال اللعبة. افتح لوحة اللعبة ثم حاول مرة أخرى.': 'La conexión con el juego no se completó. Abre el panel del juego e inténtalo de nuevo.',
  'متصل': 'Conectado',
  'مرحلة الإنزال الجوي: الهاربون يهبطون من الطائرة...':
      'Fase de descenso aéreo: los fugitivos descienden del avión...',
  'نزل الهارب {runner} إلى الجزيرة': 'El fugitivo {runner} aterrizó en la isla',
  'انقطع اتصال {player}': 'Se perdió la conexión de {player}',
  'عاد {player} إلى المباراة': '{player} ha vuelto a la partida',
  // ── أزرار التحكم البديلة (وضع الأزرار) ──────────────────────────────────
  'التبديل إلى أزرار التحكم': 'Cambiar a botones de control',
  'التبديل إلى الإيماءات': 'Cambiar a gestos',
  'تم التبديل إلى أزرار التحكم': 'Cambiado a botones de control',
  'تم التبديل إلى الإيماءات': 'Cambiado a gestos',
  'تقدّم': 'Avanzar',
  'تقهقر': 'Retroceder',
  'المنطقة التالية': 'Región siguiente',
  'هجوم': 'Atacar',
  'سرعة': 'Velocidad',
  'إخفاء': 'Ocultarse',
  'إنقاذ': 'Rescatar',
  'تبديل الوضع': 'Cambiar de modo',
  'نزول من الطائرة': 'Saltar del avión',
  'نوع التأثير غير صالح': 'Tipo de efecto no válido',
  'هبطت في المنطقة {region}، {distance} متر':
      'Aterrizaste en la región {region}, {distance} metros',
  'هذا البوت غير محظور.': 'Este bot no está baneado.',
  'هذا البوت غير موجود في الغرفة.': 'Este bot no está en la sala.',
  'هذا الحساب متصل بالفعل': 'Esta cuenta ya está conectada',
  'هُزمت حارسة الظلام': 'La Guardiana Oscura ha sido derrotada',
  'هناك مباراة جارية الآن؛ انتظر انتهاءها قبل بدء مباراة جديدة.': 'Ya hay una partida en curso; espera a que termine antes de iniciar una nueva.',
  'وضع اختبار': 'Modo de prueba',
  'وضع الدفاع معطل أثناء الاشتباك':
      'El modo defensa está desactivado durante el cuerpo a cuerpo',
  'وضع المتفرج — لا توجد أوامر لعب': 'Modo espectador — sin comandos de juego',
  'يجب تسجيل الدخول للاتصال باللعبة':
      'Debes iniciar sesión para conectarte al juego',
  'ينضم اللاعبون إلى الغرفة أولاً، ثم يختار مالك الغرفة حارسًا واحدًا عند الضغط على بدء اللعبة. يتحول باقي الأعضاء النشطين إلى هاربين، ويبقى المتفرجون خارج اللعب.': 'Los jugadores se unen primero a la sala, luego el dueño elige a una Guardiana al pulsar iniciar. Los demás miembros activos se convierten en fugitivos, y los espectadores quedan fuera del juego.',
  'ينضم اللاعبون إلى الغرفة أولاً، ثم يختار مالك الغرفة حارسًا واحدًا عند الضغط على بدء اللعبة. يتحول باقي الأعضاء النشطين إلى هاربين، ويبقى المتفرجون خارج اللعب.\n\nالحركة والبطاقات الأساسية تتم بإيماءات بإصبعين فقط: أعلى وأسفل للحركة أو البطاقة، يسار لتغيير المنطقة أو تفعيل السرعة، ويمين للتبديل بين الدفاع والهجوم. الميكروفون للدردشة الصوتية ولا يغيّر قواعد المطاردة.\n\nتظهر معلومات الموقع والوقت عبر أزرار الاستعلام المتاحة لقارئ الشاشة بعد بدء المباراة.': 'Los jugadores se unen primero a la sala, luego el dueño de la sala elige un Guardián al presionar Iniciar juego. Los miembros activos restantes se convierten en fugitivos, mientras que los espectadores permanecen fuera del juego.\n\nEl movimiento y las cartas básicas se controlan con gestos de dos dedos: arriba y abajo para moverse o usar cartas, izquierda para cambiar de región o activar sprint, y derecha para alternar entre defensa y ataque. El micrófono es para chat de voz y no altera las reglas de la persecución.\n\nLa información de ubicación y tiempo aparece mediante botones de consulta disponibles para lectores de pantalla una vez iniciada la partida.',
  'ينضم اللاعبون إلى الغرفة أولاً، ثم يختار مالك الغرفة حارسًا واحدًا عند الضغط على بدء اللعبة. يتحول باقي الأعضاء النشطين إلى هاربين، ويبقى المتفرجون خارج اللعب.\\n\\nالحركة والبطاقات الأساسية تتم بإيماءات بإصبعين فقط: أعلى وأسفل للحركة أو البطاقة، يسار لتغيير المنطقة أو تفعيل السرعة، ويمين للتبديل بين الدفاع والهجوم. الميكروفون للدردشة الصوتية ولا يغيّر قواعد المطاردة.\\n\\nتظهر معلومات الموقع والوقت عبر أزرار الاستعلام المتاحة لقارئ الشاشة بعد بدء المباراة.': 'Los jugadores se unen primero a la sala, luego el dueño de la sala elige un Guardián al presionar Iniciar juego. Los miembros activos restantes se convierten en fugitivos, mientras que los espectadores permanecen fuera del juego.\n\nEl movimiento y las cartas básicas se controlan con gestos de dos dedos: arriba y abajo para moverse o usar cartas, izquierda para cambiar de región o activar sprint, y derecha para alternar entre defensa y ataque. El micrófono es para chat de voz y no altera las reglas de la persecución.\n\nLa información de ubicación y tiempo aparece mediante botones de consulta disponibles para lectores de pantalla una vez iniciada la partida.',
  'هبطت في المنطقة {region}، {distance} متر. لديك لحظتان محميتان': 'Aterrizaste en la región {region}, {distance} metros. Tienes dos instantes protegidos',
  'المباراة موقوفة مؤقتاً؛ انتظر استئناف مالك الغرفة':
      'La partida está en pausa; espera a que el dueño de la sala la reanude',
  // GAME_IMPORT:STRINGS:dark-island:es:END
  // GAME_IMPORT:STRINGS:clash-of-geniuses:es
  'صراع العباقرة': 'Duelo de Genios',
  'إيقاف مؤقت': 'Pausar',
  'استئناف': 'Reanudar',
  'تم استئناف اللعبة.': 'El juego se ha reanudado.',
  'الوقت المتبقي: {seconds} ثانية': 'Tiempo restante: {seconds} segundos',
  'السؤال:': 'Pregunta:',
  'النتائج الحالية:': 'Puntuaciones actuales:',
  'تعادل في النتيجة النهائية!': '¡Empate en el resultado final!',
  'قواعد صراع العباقرة:\n\n1. تتسع المباراة من 2 إلى 4 لاعبين (بما في ذلك البوتات).\n2. يطرح الخادم أسئلة في المجال المختار مع ثلاثة خيارات.\n3. لكل سؤال مهلة 15 أو 20 ثانية للإجابة.\n4. كل لاعب يبدأ برصيد من نقاط البقاء يساوي عدد الأسئلة.\n5. الإجابة الصحيحة لا تُنقص الرصيد، والإجابة الخاطئة تُنقص نقطة واحدة.\n6. من يصل رصيده إلى صفر يُقصى من المباراة.\n7. بعد انتهاء الجولات يفوز من بقي برصيد أعلى من نقاط البقاء.': 'Reglas de Duelo de Genios:\n\n1. Una partida admite de 2 a 4 jugadores (incluidos los bots).\n2. El servidor plantea preguntas del ámbito elegido con tres opciones.\n3. Cada pregunta da 15 o 20 segundos para responder.\n4. Cada jugador empieza con puntos de supervivencia iguales al número de preguntas.\n5. Una respuesta correcta no cuesta nada; una respuesta incorrecta cuesta un punto de supervivencia.\n6. El jugador cuyo saldo llega a cero queda eliminado de la partida.\n7. Al terminar todas las rondas, gana quien conserve más puntos de supervivencia.',
  'إعدادات بدء صراع العباقرة': 'Configuración de inicio de Duelo de Genios',
  'متفرج': 'Espectador',
  'ظهر السؤال الأول': 'Apareció la primera pregunta',
  'بدأت الجولة {number}': 'Comenzó la ronda {number}',
  'أسرع!': '¡Más rápido!',
  '{name} أجاب بشكل صحيح': '{name} respondió correctamente',
  '{name} أجاب بشكل خاطئ': '{name} respondió incorrectamente',
  'الحد الأقصى للمتسابقين هو 4 لاعبين. يرجى من أحد اللاعبين تفعيل وضع المتفرج.': 'El número máximo de concursantes es de 4 jugadores. Por favor, pide a un jugador que active el modo espectador.',
  'تم إقصاء {name} من المباراة!': '¡{name} ha sido eliminado de la partida!',
  'نقاط البقاء: {scores}': 'Puntos de supervivencia: {scores}',
  'إجابتك صحيحة!': '¡Tu respuesta es correcta!',
  'إجابتك خاطئة!': '¡Tu respuesta es incorrecta!',
  'أنت في وضع المتفرج': 'Estás en modo espectador',
  'تم إقصاؤك من هذه المباراة': 'Has sido eliminado de esta partida',
  // ── إضافات إصلاح مشاكل اللعبة (٢٠٢٦-١٠-٠٦) ────────────────────────────
  'إضافة البوت متاحة لمالك الغرفة أو مدير المباريات فقط.': 'Añadir un bot solo está disponible para el propietario de la sala o el gestor de partidas.',
  'استبدال اللاعبين متاح لمالك الغرفة فقط.': 'Reemplazar jugadores solo está disponible para el propietario de la sala.',
  'لا يمكن إضافة البوتات أو حذفها أثناء المباراة الجارية. أوقف المباراة أولاً.': 'No se pueden añadir ni quitar bots mientras la partida está en curso. Detén primero la partida.',
  'أنت لست لاعباً في هذه المباراة.': 'No eres un jugador en esta partida.',
  'انتهت هذه الجولة، ولم تعد الإجابة مقبولة.':
      'Esta ronda ha terminado y ya no se aceptan respuestas.',
  'لم تُسجَّل إجابتك: إما أنك أجبت في هذه الجولة، أو أن وقتها انتهى.': 'Tu respuesta no se registró: o ya respondiste en esta ronda, o su tiempo terminó.',
  'طلب الاستبدال ناقص البيانات.': 'La solicitud de reemplazo está incompleta.',
  'اللاعب المطلوب استبداله لم يعد في المباراة.':
      'El jugador que se quiere reemplazar ya no está en la partida.',
  'لا يمكن استبدال متفرج أو لاعب موجود بالفعل.':
      'No se puede reemplazar a un espectador ni a un jugador ya presente.',
  'لا يمكن الاستبدال الآن: انتظر انتهاء هذه الجولة.':
      'No se puede reemplazar ahora: espera a que termine esta ronda.',
  'فقد الاتصال بالخادم، وجارٍ محاولة العودة…':
      'Se perdió la conexión con el servidor; intentando reconectar…',
  'تم استعادة الاتصال.': 'Conexión restablecida.',
  'رسالة غير معروفة من اللعبة.': 'Mensaje desconocido del juego.',
  'رسالة مشوّهة من اللعبة.': 'Mensaje mal formado del juego.',
  'هذه الغرفة لا تسمح لك بالدخول.': 'Esta sala no te permite entrar.',
  'انتهت جلسة الدخول، يرجى تسجيل الدخول من جديد.':
      'Tu sesión ha caducado; inicia sesión de nuevo.',
  'اللعبة غير مهيّأة على الخادم حاليًا.':
      'El juego no está configurado en el servidor ahora mismo.',
  'معرّف الغرفة غير صالح.': 'Identificador de sala no válido.',
  'تعذّر الاتصال بالخادم.': 'No se pudo conectar con el servidor.',
  'غادر {name} المباراة.': '{name} ha abandonado la partida.',
  'إعادة قراءة السؤال:': 'Releyendo la pregunta:',
  'اكتمل عدد المتسابقين في الغرفة (الحد الأقصى 4).':
      'La sala está llena (máximo 4 jugadores).',
  'الجولة {current} من {total}': 'Ronda {current} de {total}',
  'المالية الشخصية والاستثمار': 'Finanzas personales e inversión',
  'انتهت المباراة! الفائز هو {winner} برصيد {score} نقطة.':
      '¡Partida terminada! El ganador es {winner} con {score} puntos.',
  'بدأت اللعبة': 'El juego ha comenzado',
  'تحتاج اللعبة إلى لاعبين اثنين على الأقل. يرجى إضافة بوت أو انتظار انضمام لاعب آخر.': 'El juego requiere al menos dos jugadores. Por favor, añade un bot o espera a que se una otro jugador.',
  'تم': 'Listo',
  'تم اختيار: {option}': 'Seleccionado: {option}',
  'تم استبدال اللاعب {oldName} باللاعب {newName}.':
      'El jugador {oldName} fue reemplazado por {newName}.',
  'تم طرد البوت.': 'Bot expulsado.',
  'فشل الاتصال بخادم اللعبة. حاول مرة أخرى.':
      'Error de conexión con el servidor. Inténtalo de nuevo.',
  // GAME_IMPORT:STRINGS:clash-of-geniuses:es:END
  // GAME_IMPORT:STRINGS:domino:es
  'طاولة الدومينو': 'Mesa de dominó',
  'بانتظار بدء المباراة': 'Esperando el inicio de la partida',
  'اللاعبون والنقاط': 'Jugadores y puntuaciones',
  'حد الخسارة: {target}': 'Límite de derrota: {target}',
  'لا قطع في يدك': 'No tienes fichas',
  'القطعة {tile}': 'Ficha {tile}',
  'انقر للعبها على الطاولة': 'Toca para jugarla en la mesa',
  'اسحب بإصبعين للأعلى لسماع الدور، وبإصبعين لليسار لقراءة الطاولة، وبإصبعين للأسفل للسحب، وبإصبعين لليمين لتمرير الدور.': 'Desliza hacia arriba con dos dedos para oír a quién le toca, hacia la izquierda para leer la mesa, hacia abajo para robar y hacia la derecha para pasar.',
  'الطاولة: اليسار {left}، اليمين {right}. المخزون {boneyard}': 'Mesa: izquierda {left}, derecha {right}. Pozo {boneyard}',
  'انقر لقراءة الطاولة': 'Toca para leer la mesa',
  'اليسار': 'Izquierda',
  'اليمين': 'Derecha',
  'المخزون {boneyard}': 'Pozo {boneyard}',
  'معلومات الجولة': 'Información de la ronda',
  'القطع اللي خرجو، {count}': 'Fichas salidas, {count}',
  'انقر للتفاصيل': 'Toca para los detalles',
  'القطع اللي خرجو': 'Fichas salidas',
  'الجولة {round}، خرجت {played} قطعة، {boneyard}': 'Ronda {round}, {played} fichas salidas, {boneyard}',
  'الرقم {n}، خرج {x} من 7': 'Número {n}, {x} de 7 salidas',
  'الطاولة: اليسار {left}، اليمين {right}. في يدك {count} قطعة. المخزون {boneyard}. آخر قطعة تم لعبها قبلك: {last}': 'Mesa: izquierda {left}, derecha {right}. Tienes {count} fichas. Pozo {boneyard}. Última ficha jugada antes de ti: {last}',
  'ما زالت ما خرجت حتى قطعة': 'Todavía no ha salido ninguna ficha',
  'اللاعبون': 'Jugadores',
  '{name}، نقاط الخسارة {score}، بيده {count} قطعة': '{name}, puntos de penalización {score}, {count} fichas en mano',
  'نقاط الخسارة {score}': 'Puntos de penalización {score}',
  'المخزون': 'Pozo',
  'المخزون فيه {count} قطعة': 'Pozo: {count} fichas',
  'المخزون خاوي': 'El pozo está vacío',
  'كل القطع بالترتيب': 'Todas las fichas en orden',
  'البداية كانت {tile}': 'La ronda empezó con {tile}',
  '{n}. {tile}': '{n}. {tile}',
  '{n}. {tile}، على {side}': '{n}. {tile}, en {side}',
  'خرجت قطعة جديدة': 'Ha salido una ficha nueva',
  'تمرير الدور': 'Pasar',
  'انقر لتمرير الدور حين لا قطعة تُلعب ولا سحب': 'Toca para pasar cuando no encaja ninguna ficha y no se puede robar',
  'اسحب بإصبعين للأعلى لسماع الدور، وبإصبعين لليسار أو لليمين لقراءة الطاولة، وبإصبع واحد أو إصبعين للأسفل للسحب. والتمرير زر تحت الطاولة.': 'Desliza hacia arriba con dos dedos para oír el turno, hacia la izquierda o la derecha con dos dedos para leer la mesa, y hacia abajo con uno o dos dedos para robar. Pasar se hace con el botón bajo la mesa.',
  'النتيجة: {scores}': 'Puntuación: {scores}',
  'فاصل القوائم': ', ',
  'تم إيقاف اللعبة مؤقتاً': 'La partida está pausada',
  'تم استئناف اللعبة': 'La partida se ha reanudado',
  'تم إيقاف اللعبة': 'La partida se ha detenido',
  '{name} لعب {tile}': '{name} jugó {tile}',
  '{name} سحب قطعة': '{name} robó una ficha',
  '{name} مرّر الدور': '{name} pasó',
  'دورك': 'Es tu turno',
  'دور {name}': 'Turno de {name}',
  'انتهت الجولة بلا نقاط': 'La ronda terminó sin puntos',
  'الجولة مقفلة. {name} خرج بأقل النقاط ولا نقاط لهذه الجولة': 'La ronda está bloqueada. {name} tenía el menor total y no suma puntos esta ronda',
  'الجولة مقفلة. {name} خرج بأقل النقاط. {penalties}': 'La ronda está bloqueada. {name} tuvo el total más bajo. {penalties}',
  'أنهى {name} الجولة. {penalties}': '{name} terminó la ronda. {penalties}',
  'لم تبدأ المباراة بعد': 'La partida aún no ha comenzado',
  'الطاولة فارغة': 'La mesa está vacía',
  'الطاولة: اليسار {left}، اليمين {right}. في يدك {count} قطعة. المخزون {boneyard}': 'Mesa: izquierda {left}, derecha {right}. Tienes {count} fichas. Pozo {boneyard}',
  'ليس دورك الآن. دور {name}': 'No es tu turno. Juega {name}',
  'لديك قطعة تُلعب: {tiles}': 'Tienes una ficha jugable: {tiles}',
  'سحبت القطعة {tile}': 'Has robado la ficha {tile}',
  'مرّرت الدور': 'Has pasado',
  'القطعة {tile} لا تُلعب على الطاولة': 'La ficha {tile} no se puede jugar en la mesa',
  'اختيار الجهة': 'Elegir el lado',
  'اللعب على {side}: {tile}': 'Jugar en {side}: {tile}',
  'ليس لديك صلاحية لتنفيذ هذا الإجراء.': 'No tienes permiso para realizar esta acción.',
  'هذا الإجراء لمالك الغرفة وحده.': 'Solo el anfitrión puede hacer esto.',
  'يلزم لاعبان على الأقل لبدء المباراة.': 'Se necesitan al menos dos jugadores para empezar.',
  'الحد الأقصى ثلاثة لاعبين في الدومينو.': 'El dominó admite tres jugadores como máximo.',
  'عدد النقاط يجب أن يكون بين ٥ و١٠٠٠.': 'La puntuación objetivo debe estar entre 5 y 1000.',
  'الوضع الثلاثي يحتاج ثلاثة لاعبين.': 'El modo de tres jugadores necesita tres jugadores.',
  'لا مباراة جارية.': 'No hay partida en curso.',
  'لا مباراة موقوفة مؤقتاً.': 'No hay partida pausada.',
  'ليس دورك الآن.': 'No es tu turno.',
  'لا يمكن للمتفرجين اللعب.': 'Los espectadores no pueden jugar.',
  'هذه القطعة ليست في يدك.': 'Esa ficha no está en tu mano.',
  'لا تُلعب هذه القطعة على الطاولة.': 'Esa ficha no se puede jugar en la mesa.',
  'اختر الجهة: اليسار أم اليمين.': 'Elige el lado: izquierda o derecha.',
  'هذه القطعة لا تُلعب على هذه الجهة.': 'Esa ficha no se puede jugar en ese lado.',
  'السحب غير مسموح في هذه المباراة.': 'Robar no está permitido en esta partida.',
  'المخزون فارغ.': 'El pozo está vacío.',
  'لديك قطعة تُلعب، العبها أولاً.': 'Tienes una ficha jugable; juégala primero.',
  'اسحب قطعة أولاً.': 'Roba una ficha primero.',
  'أمر غير معروف.': 'Comando desconocido.',
  'لا اتصال بالخادم.': 'Sin conexión con el servidor.',
  'الاستبدال غير صالح.': 'Sustitución no válida.',
  'اللاعب المستبدَل ليس في المباراة.': 'El jugador sustituido no está en la partida.',
  'اللاعب الجديد يلعب بالفعل.': 'El jugador nuevo ya está jugando.',
  'حدث خطأ غير متوقع.': 'Se produjo un error inesperado.',
  'كيفية لعب الدومينو': 'Cómo jugar al dominó',
  'الهدف: تجنّب بلوغ حدّ الخسارة. تُضاف النقاط على اللاعب، ومن يبلغ الحدّ أو يتجاوزه يخسر المباراة. الافتراضي ١٠٠ والخياران السريعان ٥٠ و١٠٠، وأقل قيمة ٥ وأعلى قيمة ١٠٠٠.': 'Objetivo: evitar llegar al límite de derrota. Los puntos se suman al jugador, y quien alcance o supere el límite pierde la partida. Por defecto 100, opciones rápidas 50 y 100; mínimo 5 y máximo 1000.',
  'التوزيع: ٧ قطع لكل لاعب في غرفة الاثنين، و٩ قطع لكل لاعب في الوضع الثلاثي.': 'Reparto: siete fichas por jugador con dos jugadores, y nueve fichas en el modo de tres.',
  'البداية: في غرفة الاثنين تبدأ الطاولة فارغة والمخزون ١٤ قطعة، ويبدأ بأي قطعة لاعب عشوائي في الجولة الأولى ثم فائز الجولة السابقة. وفي الوضع الثلاثي يختار المالك ٠-٠ أو دوبل عشوائي من ٠-٠ إلى ٦-٦.': 'Inicio: con dos jugadores la mesa empieza vacía y el pozo tiene 14 fichas; un jugador al azar abre con cualquier ficha en la primera ronda, y después el ganador de la ronda anterior. En el modo de tres, el anfitrión elige 0-0 o un doble aleatorio del 0-0 al 6-6.',
  'دورك: العب قطعة يطابق أحد رقمَيها أحد طرفَي الطاولة. وإن طابق الطرفين تسألك اللعبة عن الجهة.': 'Tu turno: juega una ficha cuyo número coincida con uno de los dos extremos de la mesa. Si coinciden ambos, el juego te pregunta el lado.',
  'قواعد التوزيع: عند تفعيلها تسحب قطعة من المخزون إن لم توجد لديك قطعة تُلعب. وعند تعطيلها تمرّر الدور مباشرة.': 'Reglas de robo: si están activas robas del pozo cuando no tienes ficha jugable; si están desactivadas pasas directamente.',
  'الجولة المقفلة: إذا لم يستطع أحد اللعب وانتهى المخزون تُقفل الجولة. فإن كان احتساب الجولة المقفلة مفعّلاً لا يُضاف شيء على صاحب أقل مجموع نقاط في يده، ويُضاف على الباقين مجموع قطعهم. وإن كان معطّلاً تنتهي الجولة بلا نقاط.': 'Ronda bloqueada: si nadie puede jugar y el pozo está vacío, la ronda se cierra. Con el cómputo activado no se suma nada al jugador con la mano más baja y a los demás se les suma el total de sus fichas; desactivado, la ronda termina sin puntos.',
  'النقاط: من يفرغ يده أولاً لا يُضاف عليه شيء، ويُضاف على كل خصم مجموع نقاط قطع يده.': 'Puntos: a quien vacía su mano primero no se le suma nada, y a cada rival se le suma el total de sus fichas restantes.',
  'الإيماءات: سحب بإصبعين للأعلى يخبرك بالدور، وبإصبعين لليسار يقرأ أرقام الطاولة، وبإصبعين للأسفل يسحب قطعة، وبإصبعين لليمين يمرّر الدور.': 'Gestos: desliza hacia arriba con dos dedos para oír a quién le toca, hacia la izquierda para leer la mesa, hacia abajo para robar una ficha y hacia la derecha para pasar.',
  'الاختيار: انقر على قطعة في يدك لتلعبها. وإن قبلتها الطاولة من طرفيها ظهرت نافذة اختيار الجهة.': 'Elección: toca una ficha de tu mano para jugarla. Si ambos extremos la aceptan, aparece un diálogo para elegir el lado.',
  'اختيار حد الخسارة: {score}': 'Límite de derrota: {score}',
  'تفعيل قواعد التوزيع': 'Activar reglas de robo',
  'السحب من المخزون حين لا توجد قطعة تُلعب': 'Robar del pozo cuando no hay ficha jugable',
  'احتساب نقاط الجولة المقفلة': 'Contar rondas bloqueadas',
  'عند التفعيل: صاحب أقل نقاط في يده لا يُضاف عليه شيء ويُضاف على الباقين مجموع قطعهم. عند الإيقاف: تنتهي الجولة بلا نقاط.': 'Activado: al que tenga la mano más baja no se le suma nada y a los demás se les suma el total de sus fichas. Desactivado: la ronda termina sin puntos.',
  'خيار الوضع الثلاثي': 'Modo de tres jugadores',
  '٩ قطع لكل لاعب، وطريقة بداية تختارها عند البدء': 'Nueve fichas cada uno, con un modo de inicio que eliges al empezar',
  'يلزم ثلاثة لاعبين — بمن فيهم البوتات — لتفعيل هذا الخيار': 'Se necesitan tres jugadores —bots incluidos— para esta opción',
  'بدء المباراة الآن': 'Iniciar la partida ahora',
  'اختيار طريقة اللعب': 'Elegir el método de juego',
  'البداية ٠-٠ على الطاولة': 'Empezar con 0-0 en la mesa',
  'بداية عشوائية بدوبل': 'Inicio aleatorio con un doble',
  'اختيار حد الخسارة': 'Elegir el límite de derrota',
  'اكتب حد الخسارة': 'Escribe el límite de derrota',
  'عدد النقاط يجب أن يكون بين {min} و{max}': 'La puntuación objetivo debe estar entre {min} y {max}',
  'انضم بوت إلى الغرفة.': 'Un bot se unió a la sala.',
  'الفائز: {name}': 'Ganador: {name}',
  'أُضيف على {name} {points} نقطة': '{points} puntos sumados a {name}',
  'الخاسر: {name}': 'Perdedor: {name}',
  'وصل {name} إلى حد الخسارة {limit} وخسر المباراة': '{name} alcanzó el límite de derrota de {limit} y perdió la partida',
  'لا يمكنك السحب، مرّر الدور': 'No puedes robar. Pasa tu turno',
  'تعادل عند الحد، تُلعب جولة إضافية': 'Empate en el límite, se jugará una ronda extra',
  'تعادل في أقل النقاط، تُلعب جولة إضافية': 'Empate en la puntuación más baja, se jugará una ronda extra',
  'الطاولة خالية. {name} يبدأ بأي قطعة': 'La mesa está vacía. {name} abre con cualquier ficha',
  'حد الخسارة ٥٠ نقطة': 'Límite: 50 puntos',
  'حد الخسارة ١٠٠ نقطة': 'Límite: 100 puntos',
  'نتيجة الجولة {round}: {result}': 'Resultado de la ronda {round}: {result}',
  // GAME_IMPORT:STRINGS:domino:es:END
};

const spanishV1 = {
  'إلغاء الطلب': 'Cancelar solicitud',
  'إزالة صديق': 'Eliminar amigo',
  'تم إلغاء طلب الصداقة.': 'Solicitud de amistad cancelada.',
  'تمت إزالة {name} من قائمة الأصدقاء.':
      '{name} fue eliminado de tu lista de amigos.',
  'المستخدم غير متصل حالياً.': 'El usuario está desconectado actualmente.',
  'لا يمكن مراسلة هذا المستخدم لأن رسائله الخاصة متاحة للأصدقاء فقط.': 'No puedes escribir a este usuario porque sus mensajes privados son solo para amigos.',
  'لا يمكنك الانضمام إلى هذه الغرفة بسبب إعدادات خصوصية المالك. الغرفة متاحة للأصدقاء فقط.': 'No puedes unirte a esta sala por la configuración de privacidad del propietario. La sala solo está disponible para amigos.',
  'الخصوصية': 'Privacidad',
  'يجب تسجيل الدخول لتعديل الخصوصية.':
      'Inicia sesión para editar la privacidad.',
  'من يستطيع مراسلتي': 'Quién puede escribirme',
  'اختر من يمكنه بدء رسالة خاصة معك.':
      'Elige quién puede iniciar un mensaje privado contigo.',
  'من يستطيع الانضمام إلى غرفي': 'Quién puede unirse a mis salas',
  'يسري الاختيار على كل غرفك الحالية والجديدة.':
      'Esta opción se aplica a todas tus salas actuales y futuras.',
  'أي شخص': 'Cualquier persona',
  'الأصدقاء فقط': 'Solo amigos',
  'تم حفظ إعدادات الخصوصية.': 'Configuración de privacidad guardada.',
  'تعذر حفظ إعدادات الخصوصية. حاول مرة أخرى.':
      'No se pudo guardar la configuración de privacidad. Inténtalo de nuevo.',
  'دعوة أصدقاء': 'Invitar amigos',
  'تعذر تحميل الأصدقاء المتصلين. حاول مرة أخرى.':
      'No se pudieron cargar los amigos conectados. Inténtalo de nuevo.',
  'لا يوجد أصدقاء متصلون لدعوتهم حالياً.':
      'No hay amigos conectados para invitar en este momento.',
  'اختر صديقاً متصلاً لإرسال دعوة صالحة لمدة ثلاث دقائق.': 'Elige un amigo conectado para enviar una invitación válida durante tres minutos.',
  'تمت دعوة {name} إلى الغرفة.': '{name} fue invitado a la sala.',
  'لا يمكنك دعوة نفسك إلى الغرفة.': 'No puedes invitarte a ti mismo a la sala.',
  'لا يمكنك إرسال دعوة من غرفة لم تعد عضواً فيها.': 'No puedes enviar una invitación desde una sala de la que ya no eres miembro.',
  'يمكن دعوة الأصدقاء فقط.': 'Solo se puede invitar a amigos.',
  'لا يمكن دعوة صديق غير متصل.': 'No se puede invitar a un amigo desconectado.',
  'الدعوات': 'Invitaciones',
  'اكتب رسالة للغرفة': 'Escribe un mensaje para la sala',
  'اكتب رسالتك هنا': 'Escribe tu mensaje aquí',
  'تعذر تحميل رسائل الغرفة.': 'No se pudieron cargar los mensajes de la sala.',
  'يجب تسجيل الدخول لفتح الدعوات.':
      'Inicia sesión para abrir las invitaciones.',
  'تعذر تحميل الدعوات. حاول مرة أخرى.':
      'No se pudieron cargar las invitaciones. Inténtalo de nuevo.',
  'لا توجد دعوات مستلمة حالياً.': 'No hay invitaciones recibidas actualmente.',
  'دعوة من {name} إلى غرفة {room}. الحالة: {status}.':
      'Invitación de {name} a la sala {room}. Estado: {status}.',
  'غرفة {room}': 'Sala {room}',
  'من {name} · {status}': 'De {name} · {status}',
  'في الانتظار': 'Pendiente',
  'تم القبول': 'Aceptada',
  'تم الرفض': 'Rechazada',
  'انتهت الصلاحية': 'Caducada',
  'رفض': 'Rechazar',
  'لم تعد الغرفة المدعو إليها متاحة.':
      'La sala invitada ya no está disponible.',
  'تم انتهاء صلاحية الدعوة.': 'La invitación ha caducado.',
  'تم قبول الدعوة والانضمام إلى الغرفة.':
      'La invitación fue aceptada y te uniste a la sala.',
  'الغرفة خاصة. تم دق الباب، يرجى انتظار المالك ريثما يفتح لك الباب.': 'La sala es privada. Se ha llamado a la puerta; espera a que el propietario te deje entrar.',
  'الأصدقاء المتصلون': 'Amigos conectados',
  'الأصدقاء المتصلون: {count}': 'Amigos conectados: {count}',
  'يجب تسجيل الدخول لعرض الأصدقاء المتصلين.':
      'Inicia sesión para ver a los amigos conectados.',
  'تعذر تحميل الأصدقاء المتصلين.':
      'No se pudieron cargar los amigos conectados.',
  'لا يوجد أصدقاء متصلون حالياً.': 'No hay amigos conectados actualmente.',
  '{name}. متصل الآن. اضغط لعرض الخيارات، أو اضغط مطولاً للتتبع.': '{name}. Conectado ahora. Pulsa para ver opciones o mantén pulsado para seguir.',
  'تتبع': 'Seguir',
  'لا يمكن تتبع الصديق لأنه غير متصل.':
      'No puedes seguir a este amigo porque está desconectado.',
  'الصديق متصل لكنه ليس في غرفة حالياً.':
      'Tu amigo está conectado, pero no se encuentra en una sala actualmente.',
  'غرفة الصديق خاصة. تم دق الباب، يرجى انتظار المالك ريثما يفتح لك الباب.': 'La sala de tu amigo es privada. Se ha llamado a la puerta; espera a que el propietario te deje entrar.',
};

const spanishGoalball = {
  'طاولة كرة الهدف': 'Mesa de goalball',
  'طاولة كرة الهدف {room}': 'Mesa de goalball {room}',
  'طاولة كرة الهدف {room}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Mesa de goalball {room}. Miembros: {count}. Mantén pulsado para ver los miembros de la sala.',
  'كرة الهدف': 'Goalball',
  'لعبة صوتية بين لاعبين تعتمد على الاتجاهات وسرعة الاستجابة.': 'Un juego de audio para dos jugadores basado en direcciones y velocidad de respuesta.',
  'تم إنشاء طاولة كرة الهدف.': 'Mesa de goalball creada.',
  'النتيجة الحالية': 'Marcador actual',
  '{playerOne} {scoreOne}، {playerTwo} {scoreTwo}، النتيجة النهائية {targetScore}.': '{playerOne} {scoreOne}, {playerTwo} {scoreTwo}, puntuación final {targetScore}.',
  'لا توجد مباراة نشطة حالياً.': 'No hay una partida activa en este momento.',
  'كيفية لعب كرة الهدف': 'Cómo jugar al goalball',
  'بدء اللعبة': 'Iniciar partida',
  'إيقاف اللعبة': 'Detener partida',
  'بدأت اللعبة.': 'La partida ha comenzado.',
  'تم إيقاف اللعبة.': 'La partida se detuvo.',
  'يرجى من اللاعب الذي لن يلعب تفعيل وضع المتفرج قبل بدء المباراة.': 'Pide al jugador que no jugará que active el modo espectador antes de iniciar la partida.',
  'لا يملك هذا المستخدم صلاحية بدء مباراة كرة الهدف.':
      'Este usuario no tiene permiso para iniciar una partida de goalball.',
  'لا يملك هذا المستخدم صلاحية إيقاف المباراة.':
      'Este usuario no tiene permiso para detener la partida.',
  'فكرة اللعبة': 'Idea del juego',
  'كرة الهدف لعبة رياضية صوتية بين لاعبين. الهدف هو تسجيل خمسة أهداف قبل الخصم عبر رمي الكرة في اتجاه لا ينجح المدافع في صده.': 'El goalball es un juego deportivo de audio para dos jugadores. El objetivo es marcar cinco goles antes que el rival lanzando el balón en una dirección que el defensor no consiga bloquear.',
  'قبل البدء': 'Antes de empezar',
  'يبدأ المالك المباراة عندما يوجد لاعبان نشطان فقط. كل عضو زائد يفعّل وضع المتفرج أو يفعله له المالك. لا يؤثر وضع المتفرج في الدردشة الصوتية.': 'El propietario inicia la partida cuando hay exactamente dos jugadores activos. Cualquier miembro adicional activa el modo espectador, o el propietario lo activa para él. El modo espectador no afecta al chat de voz.',
  'التحكم على Android وiPhone': 'Controles de Android y iPhone',
  'لأسرع استجابة، أوقف TalkBack أو VoiceOver بنفسك قبل اللعب. تستخدم اللعبة سحبات إصبع واحد: اللاعب الأول يحضّر بالسحب إلى اليسار ويرمي أفقياً إلى اليمين. اللاعب الثاني يحضّر بالسحب إلى اليمين ويرمي أفقياً إلى اليسار. السحب إلى أعلى أو أسفل يرمي في الاتجاه نفسه.': 'Para obtener la respuesta más rápida, desactiva TalkBack o VoiceOver antes de jugar. El juego usa deslizamientos de un dedo: el jugador uno prepara deslizando a la izquierda y lanza horizontalmente a la derecha. El jugador dos prepara deslizando a la derecha y lanza horizontalmente a la izquierda. Deslizar hacia arriba o abajo lanza en esa misma dirección.',
  'الدفاع والصد': 'Defensa y bloqueo',
  'يستمع المدافع إلى صوت اتجاه الكرة ثم يسحب في اتجاه الصد الصحيح داخل المهلة. رمية الأول إلى اليمين يصدها الثاني بالسحب إلى اليسار، ورمية الثاني إلى اليسار يصدها الأول بالسحب إلى اليمين. رمية الأعلى تصد إلى أعلى ورمية الأسفل تصد إلى أسفل.': 'El defensor escucha el sonido de dirección del balón y después desliza en la dirección de bloqueo correcta dentro del plazo. El lanzamiento a la derecha del primero se bloquea con el segundo deslizando a la izquierda, y el lanzamiento a la izquierda del segundo con el primero deslizando a la derecha. Un lanzamiento hacia arriba se bloquea hacia arriba y uno hacia abajo se bloquea hacia abajo.',
  'كرة الهدف لعبة صوتية أولاً: لا يتكلم أي صوت أثناء اللعب، ومؤثرات اتجاه الكرة هي واجهتك الوحيدة. من يحتاج إعلاناً كلامياً للرسائل الحرجة (فقد الاتصال، والصد في اتجاه غير صحيح، والنتيجة، وخمس ثوانٍ قبل الرمي التلقائي) يفعّله اختيارياً من إعدادات التطبيق، مع العلم أنه قد يعلو على مؤثرات الكرة.': 'Goalball es ante todo un juego de audio: ninguna voz habla durante el juego, y los sonidos de dirección del balón son tu única interfaz. Si necesitas anuncios hablados de los mensajes críticos (pérdida de conexión, bloqueo en la dirección equivocada, la puntuación y cinco segundos antes del lanzamiento automático), puedes activarlos opcionalmente desde los ajustes de la aplicación, sabiendo que pueden tapar los sonidos del balón.',
  'النتيجة وفقد الاتصال': 'Marcador y pérdida de conexión',
  'يمكن لكل الموجودين فتح إجراءات الغرفة وقراءة النتيجة في أي وقت. تثبت الجهات والنتيجة طوال المباراة. إذا فقد لاعب الاتصال والكرة مع خصمه، يستطيع الخصم متابعة الرمية. وإذا كانت الكرة مع المنقطع، تبقى محفوظة باسمه خمساً وأربعين ثانية حتى يعود ويكمل من المكان نفسه، فإن لم يعد تُرمى الكرة تلقائياً بعدها.': 'Todos pueden abrir las acciones de la sala y leer el marcador en cualquier momento. Los lados y el marcador permanecen fijos durante la partida. Si un jugador pierde la conexión mientras el rival tiene el balón, el rival puede continuar el lanzamiento. Si el jugador desconectado tiene el balón, queda asignado a él durante cuarenta y cinco segundos hasta que vuelva y continúe desde el mismo punto; si no vuelve, el balón se lanza automáticamente después.',
  'نهاية المباراة': 'Fin de la partida',
  'تنتهي المباراة فور وصول لاعب إلى خمسة أهداف. الفائز يسمع التصفيق ويرى مبروك الفوز. الخاسر وبقية الموجودين يسمعون صوت الخسارة، ويرى الخاسر حظ موفق في المرة القادمة.': 'La partida termina en cuanto un jugador alcanza cinco goles. El ganador escucha aplausos y ve Felicidades, ganaste. El perdedor y los demás oyen el sonido de derrota, y el perdedor ve Buena suerte la próxima vez.',
  'مبروك الفوز': 'Felicidades, ganaste',
  'حظ موفق في المرة القادمة': 'Buena suerte la próxima vez',
  'تعذر الاتصال بخادم كرة الهدف. تحقق من الإنترنت ثم حاول مرة أخرى.': 'No se pudo conectar al servidor de goalball. Comprueba tu conexión a Internet e inténtalo de nuevo.',
  'لم يكتمل الاتصال الحي لكرة الهدف بعد. حاول بعد لحظات.': 'La conexión en vivo de goalball aún no está lista. Inténtalo de nuevo en unos instantes.',
  'كلمة المرور لحساب البريد فقط': 'Contraseña solo para cuentas de correo',
  'اتركه فارغاً إذا كنت تستخدم Google؛ سيظهر تأكيد Google.':
      'Déjalo vacío si usas Google; aparecerá la confirmación de Google.',
  'الحذف النهائي لا يمكن التراجع عنه. سيُطلب منك تأكيد هويتك ثم تُحذف بياناتك وحسابك نهائياً.': 'La eliminación definitiva no se puede deshacer. Se te pedirá confirmar tu identidad y después se eliminarán de forma permanente tus datos y tu cuenta.',
  'تم حذف الحساب وتسجيل الخروج بنجاح.':
      'Tu cuenta se eliminó y se cerró la sesión correctamente.',
  'غرف كرة الهدف': 'Salas de goalball',
  'لا توجد غرف كرة هدف حالياً.': 'No hay salas de goalball ahora.',
  'حالة لاعبي كرة الهدف': 'Estado de los jugadores de goalball',
  'حالة كرة الهدف. {players} {match}': 'Estado del goalball. {players} {match}',
  'اللاعبون: {players}': 'Jugadores: {players}',
  'لا يوجد لاعبون نشطون حالياً.': 'No hay jugadores activos ahora.',
  'لم تبدأ اللعبة بعد.': 'La partida aún no ha comenzado.',
  'اللعبة جارية: {playerOne} {scoreOne}، {playerTwo} {scoreTwo}.':
      'Partida en curso: {playerOne} {scoreOne}, {playerTwo} {scoreTwo}.',
  'انتهت اللعبة: {playerOne} {scoreOne}، {playerTwo} {scoreTwo}.':
      'Partida terminada: {playerOne} {scoreOne}, {playerTwo} {scoreTwo}.',
  'اللعبة مستعدة لبدء مباراة جديدة.':
      'La partida está lista para un nuevo encuentro.',
  'إجراءات طاولة كرة الهدف': 'Acciones de la mesa de goalball',
  'جعل الطاولة خاصة': 'Hacer privada la mesa',
  'جعل الطاولة عامة': 'Hacer pública la mesa',
  'أصبحت الطاولة خاصة.': 'La mesa ahora es privada.',
  'أصبحت الطاولة عامة.': 'La mesa ahora es pública.',
  'إضافة بوت': 'Añadir bot',
  'اختر مستوى البوت': 'Elegir dificultad del bot',
  'اختر عادي لبوت عشوائي أو صعب للبوت البطل.':
      'Elige Normal para un bot aleatorio o Difícil para el bot campeón.',
  'عادي': 'Normal',
  'صعب': 'Difícil',
  'بوت، خصم آلي': 'Bot, rival de IA',
  'طرد البوت': 'Expulsar bot',
  'حظر البوت من هذه الغرفة': 'Bloquear bot de esta mesa',
  'تمت إضافة البوت {name} إلى الغرفة.': 'El bot {name} se unió a la sala.',
  'تم طرد البوت {name} من الغرفة.': 'El bot {name} fue expulsado de la sala.',
  'تم حظر البوت {name} من هذه الغرفة.':
      'El bot {name} fue bloqueado de esta mesa.',
  'عند وجود بوت، يجب أن يبقى لاعب بشري واحد نشط فقط قبل بدء المباراة.': 'Cuando hay un bot, debe quedar exactamente un jugador humano activo antes de iniciar la partida.',
  'لا يمكن إضافة بوت أثناء المباراة.':
      'No se puede añadir un bot durante la partida.',
  'يوجد بوت بالفعل في هذه الغرفة.': 'Ya hay un bot en esta mesa.',
  'لا توجد بوتات متاحة لهذه الغرفة.': 'No hay bots disponibles para esta mesa.',
  'تم فك حظر البوت {name} من هذه الغرفة.':
      'El bot {name} fue desbloqueado de esta mesa.',
  'استلم البوت الجهة الأولى بعد انقطاع اتصال اللاعب.':
      'El bot tomó el primer lado después de perderse la conexión del jugador.',
};

const spanishV2 = {
  'غرف كرة الهدف: {count}': 'Salas de goalball: {count}',
  'إنشاء غرفة دردشة': 'Crear sala de chat',
  'إنشاء غرفة كرة الهدف': 'Crear sala de goalball',
  'تم حفظ تذكرتك بنجاح.': 'Tu ticket se guardó correctamente.',
  'انتهت جلسة تسجيل الدخول. سجّل الدخول ثم حاول مجدداً.':
      'Tu sesión terminó. Inicia sesión e inténtalo de nuevo.',
  'تعذر حفظ التذكرة حالياً. تحقق من اتصالك ثم حاول مجدداً.': 'No se puede guardar el ticket ahora. Comprueba tu conexión e inténtalo de nuevo.',
  'تعذر تحميل تذاكر الدعم. حاول مجدداً.':
      'No se pueden cargar los tickets de soporte. Inténtalo de nuevo.',
  'تفاصيل التذكرة': 'Detalles del ticket',
  'تعذر تحميل تفاصيل التذكرة. حاول مجدداً.':
      'No se pueden cargar los detalles del ticket. Inténtalo de nuevo.',
  'التذكرة غير متاحة أو لا تملك صلاحية عرضها.':
      'Este ticket no está disponible o no tienes permiso para verlo.',
  'الحالة': 'Estado',
  'تاريخ الإنشاء': 'Fecha de creación',
  'آخر تحديث': 'Última actualización',
  'وصف التذكرة': 'Descripción del ticket',
  'تعذر الاتصال بخدمة الغرف حالياً. تحقق من اتصال الإنترنت ثم حاول مجدداً.': 'No se puede conectar al servicio de salas ahora. Comprueba tu conexión a Internet e inténtalo de nuevo.',
  'بصفتك مالك الغرفة، ستنتقل الملكية تلقائياً إلى عضو متبقٍ. هل تريد المتابعة؟': 'Como propietario de la sala, la propiedad se transferirá automáticamente a un miembro restante. ¿Quieres continuar?',
  'انتقلت ملكية الغرفة إليك.': 'La propiedad de la sala se transfirió a ti.',
  'انتقلت ملكية الغرفة إلى {name}.':
      'La propiedad de la sala se transfirió a {name}.',
  'إشعارات الهاتف': 'Notificaciones del teléfono',
  'يسمح بإظهار الرسائل الخاصة ودعوات الغرف في شريط إشعارات الهاتف حتى عند استخدام تطبيق آخر.': 'Permite que los mensajes privados y las invitaciones a salas aparezcan en la barra de notificaciones incluso mientras usas otra aplicación.',
  'تم تفعيل إشعارات الهاتف.': 'Se activaron las notificaciones del teléfono.',
  'تم إيقاف إشعارات الهاتف.':
      'Se desactivaron las notificaciones del teléfono.',
  'لم يمنح النظام إذن الإشعارات.':
      'El sistema no concedió el permiso de notificaciones.',
  '{name} غير متصل حالياً. يمكنك إرسال الرسالة وسيصله إشعار الهاتف إن كان مفعّلاً.': '{name} está desconectado actualmente. Puedes enviar el mensaje y recibirá una notificación en el teléfono si la tiene activada.',
  'غرفة بكلمة مرور': 'Sala protegida con contraseña',
  'اكتب رمز الغرفة': 'Escribe el código de la sala',
  'دخول': 'Entrar',
  'الرمز غير صحيح. أعد المحاولة أو اطلب الرمز من مالك الغرفة.': 'El código es incorrecto. Inténtalo de nuevo o pide el código al propietario de la sala.',
  'الرمز غير صحيح. أعد المحاولة أو اطلب الرمز من مالك الغرفة. تبقت {count} محاولات.': 'El código es incorrecto. Inténtalo de nuevo o pide el código al propietario de la sala. Quedan {count} intentos.',
  'بلغت الحد الأقصى: ثلاث محاولات خلال ثماني دقائق. انتظر ثم اطلب رمزاً صحيحاً من مالك الغرفة.': 'Alcanzaste el límite: tres intentos en ocho minutos. Espera y luego pide el código correcto al propietario de la sala.',
  'تعذر التحقق من رمز الغرفة حالياً. تحقق من اتصال الإنترنت ثم حاول مجدداً.': 'No se puede verificar el código de la sala ahora. Comprueba tu conexión a Internet e inténtalo de nuevo.',
  'غرفة الصديق محمية بكلمة مرور. افتحها من قائمة الغرف وأدخل الرمز الذي شاركه المالك.': 'La sala de tu amigo está protegida con contraseña. Ábrela desde la lista de salas e introduce el código que compartió el propietario.',
  'الدعوة تخص غرفة محمية بكلمة مرور. افتحها من قائمة الغرف وأدخل الرمز الذي شاركه المالك.': 'La invitación es para una sala protegida con contraseña. Ábrela desde la lista de salas e introduce el código que compartió el propietario.',
  'خصوصية الغرفة': 'Privacidad de la sala',
  'غرفة عامة': 'Sala pública',
  'استئذان': 'Pedir permiso',
  'كلمة مرور': 'Contraseña',
  'اكتب كلمة مرور الغرفة': 'Escribe una contraseña para la sala',
  'اكتب كلمة مرور من أربعة أحرف على الأقل.':
      'Escribe una contraseña de al menos cuatro caracteres.',
  'إنشاء الغرفة': 'Crear sala',
  'تعذر إنشاء الغرفة الخاصة بكلمة مرور.':
      'No se puede crear la sala protegida con contraseña.',
  'استجاب خادم الغرف ببيانات غير صالحة.':
      'El servidor de salas devolvió datos no válidos.',
  'اختر دخول الغرفة الخاصة': 'Elige el acceso a la sala privada',
  'حفظ': 'Guardar',
  'غرفة {room} خاصة بكلمة مرور. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'La sala {room} está protegida con contraseña. Miembros: {count}. Mantén pulsado para ver los miembros.',
  'غرفة {room} خاصة بالاستئذان. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'La sala {room} es privada con solicitud. Miembros: {count}. Mantén pulsado para ver los miembros.',
  'اختر نمط المباراة': 'Elige el modo de partida',
  'خمس أهداف': 'Cinco goles',
  'أهداف حرة': 'Goles libres',
  'اختر مدة الأهداف الحرة': 'Elige la duración de goles libres',
  '{minutes} دقائق': '{minutes} minutos',
  'تعادل، أحسنت': 'Empate — bien jugado',
  '{playerOne} {scoreOne}، {playerTwo} {scoreTwo}، الدقائق المتبقية {minutes}.': '{playerOne} {scoreOne}, {playerTwo} {scoreTwo}, minutos restantes {minutes}.',
  '{playerOne} {scoreOne}، {playerTwo} {scoreTwo}.':
      '{playerOne} {scoreOne}, {playerTwo} {scoreTwo}.',
  'لا يوجد أصدقاء لدعوتهم حالياً.': 'No hay amigos para invitar ahora.',
  'اختر صديقاً لإرسال دعوة صالحة لمدة ثلاث دقائق.': 'Elige a un amigo para enviar una invitación válida durante tres minutos.',
  'ستصل الدعوة إلى الرسائل وإشعار الهاتف إن كان مفعّلاً.': 'La invitación aparecerá en mensajes y como notificación del teléfono si está activada.',
  'لا توجد رسائل. اكتب أول رسالة الآن.':
      'No hay mensajes. Escribe el primero ahora.',
};

const spanishV3 = {
  'فاقد الاتصال بالغرفة': 'Desconectado de la sala',
  '{name} فقد الاتصال بالغرفة.': '{name} perdió la conexión con la sala.',
  '{name} استعاد الاتصال بالغرفة.':
      '{name} restableció la conexión con la sala.',
  'استعدت الاتصال بالغرفة.': 'Restableciste la conexión con la sala.',
  // **وصيغة «أنا» من الفقد (ع١٧).** كان الملفّ يحمل «استعدت الاتصال» بلا
  // مقابلها في الفقد — فالمنصّة كانت تُعلن انقطاع **الآخرين** فقط، وصاحب
  // الحاجة (من انقطع عنه) لا يسمع كلمة. والنصّ بلا اسم يعني صاحبه.
  'فقدت الاتصال بالغرفة، تجري محاولة إعادة الاتصال.':
      'Has perdido la conexión con la sala, intentando reconectar.',
  'هذا العضو في الغرفة بالفعل.': 'Este miembro ya está en la sala.',
  'المالك: {owner}.': 'Propietario: {owner}.',
  'كلمة مرور الغرفة من 1 إلى 16 حرفاً أو رقماً.':
      'La contraseña de la sala debe tener entre 1 y 16 letras o números.',
  'جارٍ التحقق من رمز الغرفة.': 'Verificando el código de la sala.',
  'جارٍ فتح الغرفة. انتظر لحظة.': 'Abriendo la sala. Espera un momento.',
  'لعبة 99 جاهزة. انتظر بدء الجولة.':
      '99 está listo. Espera a que comience la ronda.',
  'تم إنشاء غرفة 99.': 'Sala de 99 creada.',
  'غرف 99': 'Salas de 99',
  'لا توجد غرف 99 حالياً.': 'No hay salas de 99 actualmente.',
  'غرف 99: {count}': 'Salas de 99: {count}',
  'غرفة 99 {room}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Sala de 99 {room}. Miembros: {count}. Mantén pulsado para ver los miembros.',
  'غرفة 99 {room}': 'Sala de 99 {room}',
  'اضغط للعب البطاقة.': 'Toca para jugar esta carta.',
  'انتظر دورك للعب البطاقة.': 'Espera tu turno para jugar una carta.',
  '{player} لعب {card}، المجموع الحالي {total}.':
      '{player} jugó {card}. Total actual: {total}.',
  'حظ موفق في المرة القادمة': 'Mejor suerte la próxima vez.',
  'دورك.': 'Tu turno.',
  'دور {name}.': 'Turno de {name}.',
  'المجموع الحالي {total}.': 'Total actual: {total}.',
  'اختر كيفية اللعب': 'Elige cómo jugarla',
  'يتطلب بدء لعبة 99 من لاعبين إلى ثمانية لاعبين نشطين.':
      'Para iniciar 99 se requieren de dos a ocho jugadores activos.',
  'وضع الفرق يحتاج أربعة لاعبين نشطين وتحديد زميلك.': 'El modo de equipos requiere cuatro jugadores activos y un compañero elegido.',
  'اختر نقاط بداية من 1 إلى 30.': 'Elige puntos iniciales de 1 a 30.',
  'اختر نمط اللعب': 'Elige el modo de juego',
  'فردي': 'Individual',
  'فرق 2 ضد 2': 'Equipos: 2 contra 2',
  'اختر زميلك': 'Elige a tu compañero',
  'نقاط البداية': 'Puntos iniciales',
  'من 1 إلى 30': 'De 1 a 30',
  'كيفية لعب 99': 'Cómo jugar a 99',
  'اختر بطاقة من بطاقاتك الثلاث عند دورك. الهدف هو بلوغ 33 أو 66 أو 99 بدقة من دون تجاوز 99. اسحب للأعلى لمعرفة الدور، ولليمين لمعرفة المجموع، ولليسار لمعرفة النتائج.': 'Elige una de tus tres cartas en tu turno. Llega exactamente a 33, 66 o 99 sin superar 99. Desliza arriba para el turno, a la derecha para el total y a la izquierda para los resultados.',
  '{name} دخل إلى GamePlanet.': '{name} entró en GamePlanet.',
  '{name} خرج من GamePlanet.': '{name} salió de GamePlanet.',
  'المستخدمون المتصلون': 'Usuarios en línea',
  'البحث عن مستخدم': 'Buscar un usuario',
  'اكتب الاسم الظاهر أو المعرّف':
      'Escribe el nombre visible o el identificador',
  'بحث': 'Buscar',
  'المستخدمون المتصلون: {count}': 'Usuarios en línea: {count}',
  'لا يوجد مستخدمون متصلون مطابقون حالياً.':
      'No hay usuarios en línea que coincidan ahora.',
  'تعذر تحميل المستخدمين المتصلين. حاول مرة أخرى.':
      'No se pudieron cargar los usuarios en línea. Inténtalo de nuevo.',
  'جارٍ تحميل المستخدمين المتصلين.': 'Cargando usuarios en línea.',
  'في غرفة خاصة.': 'En una sala privada.',
  'متصل الآن.': 'En línea ahora.',
  'في الرئيسية.': 'En la pantalla principal.',
  'في دردشة صوتية.': 'En un chat de voz.',
  'تم فتح الباب. دخلت غرفة الصديق.':
      'La puerta se abrió. Entraste en la sala de tu amigo.',
  '{name}. {status}. اضغط لفتح الملف الشخصي، أو اضغط مطولاً للتتبع.': '{name}. {status}. Toca para abrir el perfil o mantén pulsado para seguir.',
  'متصل الآن. {room}': 'En línea ahora. {room}',
  'في غرفة كرة الهدف.': 'En una sala de Goalball.',
  'في غرفة 99.': 'En una sala de 99.',
  'في غرفة دردشة.': 'En una sala de chat.',
  'إضافة صديق': 'Añadir un amigo',
  'اكتب معرّف المستخدم أو اسمه الظاهر ثم اضغط بحث.':
      'Escribe el identificador o nombre visible y selecciona Buscar.',
  'اكتب حرفين على الأقل للبحث عن مستخدم.':
      'Escribe al menos dos caracteres para buscar un usuario.',
  'لا يوجد مستخدم مطابق للاسم أو المعرّف الذي أدخلته.': 'No hay usuarios que coincidan con el nombre o identificador introducido.',
  'اختر مستخدماً من النتائج لفتح ملفه الشخصي.':
      'Elige un usuario de los resultados para abrir su perfil.',
  'تعذر البحث عن المستخدم حالياً. حاول مرة أخرى.':
      'No se pudo buscar al usuario ahora. Inténtalo de nuevo.',
  'فتح الملف الشخصي': 'Abrir perfil',
  '99 لعبة بطاقات صوتية. تختار بطاقة في دورك لتغيير المجموع المشترك. الهدف هو بلوغ 33 و66 و99 بدقة، وعدم تجاوز 99.': '99 es un juego de cartas de audio. En tu turno eliges una carta para cambiar el total compartido. Llega exactamente a 33, 66 y 99 sin superar 99.',
  'يبدأ مالك الغرفة الجولة عند وجود لاعبين نشطين من اثنين إلى ثمانية. يحدد نقاط البداية من 1 إلى 30 وتطبق بالتساوي. عند وجود أربعة لاعبين يستطيع اختيار فردي أو فرق 2 ضد 2، وفي غير ذلك يكون اللعب فردياً.': 'El propietario inicia una ronda con dos a ocho jugadores activos. Elige los puntos iniciales de 1 a 30 para todos. Con cuatro jugadores puede elegir juego individual o equipos de dos contra dos; con cualquier otro número se juega individualmente.',
  'لكل لاعب ثلاث بطاقات خاصة به. بعد لعب بطاقة تصل بطاقة بديلة فوراً ليبقى في يده ثلاث بطاقات. إذا انتهت الحزمة يعاد خلط البطاقات تلقائياً. لا يرى اللاعب إلا بطاقاته، بينما يرى الجميع البطاقة التي لعبت والمجموع والدور.': 'Cada jugador tiene tres cartas privadas. Después de jugar una carta, llega un reemplazo de inmediato para conservar tres cartas en mano. Cuando se termina el mazo, las cartas se barajan automáticamente. Un jugador ve solo sus cartas; todos ven la carta jugada, el total y el turno.',
  'بطاقات 3 إلى 8 تضيف قيمتها إلى المجموع. بطاقة 9 لا تغيّر المجموع. بطاقة King تضيف 10. لا توجد Queen في الحزمة؛ الحزمة 48 بطاقة فقط.': 'Las cartas 3 a 8 suman su valor al total. La carta 9 no cambia el total. King suma 10. No hay Queens en el mazo; contiene solo 48 cartas.',
  'Ace يضيف 1 أو 11 حسب اختيارك. بطاقة 10 تضيف 10 أو تطرح 10 حسب اختيارك. بطاقة 2 تضاعف المجموع عادة، لكنها تنصفه إذا كان زوجياً وأكبر من 49. بطاقة 4 تضيف 4 وتعكس اتجاه الدور. Jack يضيف 10 ويتخطى اللاعب التالي.': 'Ace suma 1 u 11, según tu elección. La carta 10 suma o resta 10, según tu elección. La carta 2 normalmente duplica el total, pero lo divide a la mitad si es par y mayor de 49. La carta 4 suma 4 e invierte la dirección de los turnos. Jack suma 10 y salta al siguiente jugador.',
  'الوصول الدقيق إلى 33 أو 66 يجعل الآخرين يخسرون نقطة واحدة. الوصول الدقيق إلى 99 يجعل الآخرين يخسرون نقطتين وتنتهي الجولة. تجاوز 33 أو 66 يخصم نقطة من اللاعب الذي تجاوز. تجاوز 99 يخصم نقطتين، أو ثلاث نقاط إذا كان التجاوز ببطاقة 2، ثم تنتهي الجولة.': 'Llegar exactamente a 33 o 66 hace que todos los demás pierdan un punto. Llegar exactamente a 99 hace que todos los demás pierdan dos puntos y termina la ronda. Superar 33 o 66 cuesta un punto al jugador que lo supera. Superar 99 cuesta dos puntos, o tres con la carta 2, y termina la ronda.',
  'توجد الفرق عند أربعة لاعبين فقط. يختار المالك زميله، ويشترك كل فريق في النقاط والخسارة. لا يأتي دوران متتاليان للفريق نفسه. عندما يلعب أحد أعضاء الفريق Jack، يتخطى المنافس التالي ويأتي الدور مباشرة إلى زميله.': 'Los equipos solo están disponibles con cuatro jugadores. El propietario elige a su compañero y cada equipo comparte puntos y pérdidas. El mismo equipo nunca juega turnos consecutivos. Cuando un miembro juega Jack, se salta al siguiente rival y el turno pasa directamente a su compañero.',
  'تبدأ النقاط بالقيمة التي اختارها المالك. كل خسارة تنقص النقاط وفق القاعدة. عندما تصل نقاط لاعب أو فريق إلى صفر يخرج من المباراة. آخر لاعب أو فريق بقيت لديه نقاط هو الفائز.': 'Los puntos empiezan con el valor elegido por el propietario. Cada pérdida reduce los puntos según la regla. Un jugador o equipo sale de la partida cuando sus puntos llegan a cero. Gana el último jugador o equipo que conserve puntos.',
  'مع قارئ الشاشة اسحب بإصبعين إلى الأعلى لمعرفة الدور، وإلى اليمين لمعرفة المجموع، وإلى اليسار لمعرفة نتائج الجميع. من دون قارئ الشاشة استعمل السحبات نفسها بإصبع واحد. تعمل الإيماءات فوراً ولا تغيّر البطاقة أو الدور.': 'Con lector de pantalla, desliza hacia arriba con dos dedos para saber el turno, a la derecha para el total y a la izquierda para todos los resultados. Sin lector de pantalla, usa los mismos gestos con un dedo. Funcionan de inmediato y no cambian la carta ni el turno.',
  'يمكن للمالك إضافة بوت عادي أو صعب قبل الجولة. لا يضاف البوت نفسه مرتين إلى الغرفة. المتفرجون يشاهدون ويسمعون التطورات ولا تدخل نقاطهم أو بطاقاتهم في اللعب.': 'Antes de la ronda, el propietario puede añadir un bot normal o difícil. El mismo bot no puede añadirse dos veces a una sala. Los espectadores ven y oyen la partida, pero sus puntos y cartas no participan.',
  'قبل بدء الجولة': 'Antes de la ronda',
  'اليد والدور': 'Mano y turnos',
  'البطاقات العادية': 'Cartas normales',
  'البطاقات ذات الاختيار أو الأثر': 'Cartas con elección o efecto',
  '33 و66 و99 والعقوبات': '33, 66, 99 y penalizaciones',
  'الفِرق 2 ضد 2': 'Equipos dos contra dos',
  'النقاط والفوز': 'Puntos y victoria',
  'الإيماءات والمعلومات': 'Gestos e información',
  'البوتات والمتفرجون': 'Bots y espectadores',
  'طاولة الدردشة': 'Mesa de chat',
  'الدومينو': 'Dominó',
  'الشطرنج': 'Ajedrez',
  'لودو': 'Ludo',
};

const spanishV4 = {
  'تم إنشاء غرفة {name}.': 'Sala de {name} creada.',
  'الدردشة': 'chat',
  'اللعبة': 'juego',
  'لا توجد غرف {name} حالياً.': 'No hay salas de {name} actualmente.',
  'غرف {name}: {count}': 'Salas de {name}: {count}',
  'غرفة {game} {room}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Sala de {game} {room}. Miembros: {count}. Mantén pulsado para ver los miembros.',
  'غرفة {game} {room}': 'Sala de {game} {room}',
  'إرسال رسالة': 'Enviar un mensaje',
  'اكتب رسالة': 'Escribe un mensaje',
  'الحد الأقصى: 300 حرفاً.': 'Máximo: 300 caracteres.',
  'إلغاء إرسال': 'Cancelar envío',
  'الرسائل السابقة': 'Mensajes anteriores',
  'الرسائل السابقة ({count})': 'Mensajes anteriores ({count})',
  'عدد الرسائل: {count}': 'Cantidad de mensajes: {count}',
  'ترتيب الرسائل': 'Orden de mensajes',
  'الأحدث أولاً': 'Más recientes primero',
  'الأقدم أولاً': 'Más antiguos primero',
  'لا توجد رسائل سابقة.': 'No hay mensajes anteriores.',
  'حذف الرسائل': 'Eliminar mensajes',
  'هل تريد حذف جميع الرسائل الخاصة مع {name}؟':
      '¿Quieres eliminar todos los mensajes privados con {name}?',
  'حذف كل الرسائل': 'Eliminar todos los mensajes',
  'تم حذف جميع الرسائل الخاصة.': 'Se eliminaron todos los mensajes privados.',
  'تعذر تحميل الرسائل السابقة.':
      'No se pudieron cargar los mensajes anteriores.',
  'يجب تسجيل الدخول للمراسلة.': 'Inicia sesión para enviar mensajes.',
  'أنت محظور شخصيًا من طرف {name}.':
      'Has sido bloqueado personalmente por {name}.',
  'جارٍ البحث عن المستخدمين.': 'Buscando usuarios.',
  'اكتب حرفين على الأقل للبحث عن مستخدم.':
      'Escribe al menos dos caracteres para buscar un usuario.',
  'جارٍ تحميل رسائل الغرفة.': 'Cargando los mensajes de la sala.',
  'جارٍ تحميل الغرفة.': 'Cargando la sala.',
  'لا يمكنك إرسال رسالة لأن مالك الغرفة عطّل الدردشة الكتابية عنك.': 'No puedes enviar un mensaje porque el propietario de la sala desactivó el chat escrito para ti.',
  'جارٍ تحميل قائمة الأصدقاء.': 'Cargando la lista de amigos.',
  'جارٍ تحميل الأصدقاء المتصلين.': 'Cargando amigos conectados.',
  'جارٍ التحقق من الاتصال.': 'Comprobando la conexión.',
  'جارٍ حذف الحساب.': 'Eliminando la cuenta.',
  'تفضل. تم فتح الباب. دخلت الغرفة {room}.':
      'Bienvenido. La puerta está abierta. Has entrado en {room}.',
  'كلمة المرور خاطئة. أعد المحاولة.':
      'Contraseña incorrecta. Inténtalo de nuevo.',
  'كلمة المرور خاطئة. لديك {count} محاولات متبقية خلال ثماني دقائق.':
      'Contraseña incorrecta. Te quedan {count} intentos durante ocho minutos.',
  'تم تفعيل إشعارات الهاتف وتسجيل هذا الجهاز.': 'Las notificaciones del teléfono están activadas y este dispositivo está registrado.',
  'تم إيقاف إشعارات الهاتف.':
      'Las notificaciones del teléfono están desactivadas.',
  'إذن إشعارات Android غير مفعّل. فعّل الإشعارات من إعدادات النظام ثم أعد المحاولة.': 'El permiso de notificaciones de Android no está activado. Activa las notificaciones en los ajustes del sistema y vuelve a intentarlo.',
  'تعذر الحصول على رمز إشعارات هذا الجهاز. تحقق من إعداد Firebase ثم أعد المحاولة.': 'No se pudo obtener el token de notificaciones de este dispositivo. Comprueba la configuración de Firebase y vuelve a intentarlo.',
  'انتهت جلسة الدخول. سجّل الدخول مجدداً ثم فعّل الإشعارات.': 'Tu sesión ha caducado. Inicia sesión de nuevo y activa las notificaciones.',
  'تم تفعيل إذن Android، لكن تعذر تسجيل الجهاز بالخادم. تحقق من نشر Worker وإعدادات Firebase ثم أعد المحاولة.': 'El permiso de Android está activado, pero no se pudo registrar el dispositivo en el servidor. Comprueba el despliegue del Worker y la configuración de Firebase y vuelve a intentarlo.',

  'الخادم تحت الصيانة. يرجى الخروج من التطبيق والمحاولة بعد اكتمال التحديث.': 'GamePlanet está en mantenimiento. Sal de la aplicación y vuelve a intentarlo cuando termine la actualización.',
  'يوجد تحديث جديد. حدّث التطبيق إلى آخر إصدار لاستخدام GamePlanet.': 'Hay una nueva actualización. Actualiza a la última versión para usar GamePlanet.',
  'سيعود GamePlanet بعد اكتمال الصيانة.':
      'GamePlanet volverá cuando termine el mantenimiento.',
  'فتح صفحة التحديث': 'Abrir la página de actualización',
  'جارٍ التحقق من حالة الخادم.': 'Comprobando el estado del servidor.',
  'تعذر الاتصال بالخادم حاليًا. يرجى المحاولة مرة أخرى.':
      'El servidor no está disponible en este momento. Inténtalo de nuevo.',
  'GamePlanet تحت الصيانة': 'GamePlanet en mantenimiento',
  'تحديث التطبيق مطلوب': 'Actualización de la aplicación requerida',
  'سيتم إعادة تشغيل خادم GamePlanet. يرجى الخروج من التطبيق الآن.':
      'El servidor de GamePlanet se reiniciará. Sal de la aplicación ahora.',
  'يوجد تحديث إجباري. حدّث التطبيق إلى آخر إصدار لاستخدام GamePlanet.': 'Hay una actualización obligatoria. Actualiza a la última versión para usar GamePlanet.',
  'جارٍ تحميل ملف الصديق.': 'Cargando el perfil del amigo.',
  'جارٍ تحميل الرسائل السابقة.': 'Cargando mensajes anteriores.',
  'تحديث داخلي متاح': 'Actualización interna disponible',
  'توجد أصوات أو ملفات جديدة. اضغط تحديث الآن لتنزيلها، ثم أغلق التطبيق وأعد فتحه لتطبيق التغييرات. الإصدار: {version}.': 'Hay nuevos sonidos o archivos disponibles. Pulsa Actualizar ahora para descargarlos, cierra la aplicación y vuelve a abrirla para aplicar los cambios. Versión: {version}.',
  'لاحقًا': 'Más tarde',
  'تحديث الآن': 'Actualizar ahora',
  'اكتمل التحديث الداخلي': 'Actualización interna completada',
  'تم تنزيل التحديث الداخلي بنجاح. أغلق التطبيق وأعد فتحه لتطبيق الأصوات والملفات الجديدة.': 'La actualización interna se descargó correctamente. Cierra la aplicación y vuelve a abrirla para aplicar los nuevos sonidos y archivos.',
  'إغلاق التطبيق': 'Cerrar aplicación',
  'تعذر تنزيل التحديث الداخلي. ستبقى النسخة الحالية فعالة.': 'No se pudo descargar la actualización interna. La versión actual seguirá activa.',
  'رفض دعوة الغرفة': 'Rechazar invitación a la sala',
  'استبدال': 'Reemplazar',
  'استبدال اللاعب': 'Reemplazar jugador',
  'اختر العضو البديل': 'Elegir miembro sustituto',
  'لا يوجد عضو مؤهل للاستبدال.':
      'No hay ningún miembro elegible para el reemplazo.',
  'تم إرسال طلب استبدال اللاعب إلى الخادم.':
      'La solicitud de reemplazo se envió al servidor.',
  'لا توجد مباراة قابلة للاستبدال.':
      'No hay ninguna partida disponible para reemplazar.',
  'لا يمكن تنفيذ الاستبدال الآن.': 'No se puede realizar el reemplazo ahora.',
  'تم استبدال اللاعب {outgoing} بالعضو {incoming}.':
      '{outgoing} fue reemplazado por {incoming}.',
  'لا يمكن الاستبدال أثناء تنفيذ حركة أو مؤثر حالي.': 'El reemplazo no está disponible mientras hay una acción o efecto en curso.',
  'العضو البديل غير مؤهل أو أصبح متفرجًا.':
      'El miembro sustituto no es elegible o ahora es espectador.',
  'يجب أن يكون العضو البديل متصلًا حاليًا.':
      'El miembro sustituto debe estar conectado ahora.',
  'تعذر حفظ الغرفة في قاعدة البيانات. حاول مرة أخرى.':
      'No se pudo guardar la sala en la base de datos. Inténtalo de nuevo.',
  'تعذر الاتصال بقاعدة البيانات. تحقق من إعداد Firebase ثم أعد المحاولة.': 'La base de datos no está disponible. Comprueba la configuración de Firebase e inténtalo de nuevo.',
  'قاعدة البيانات غير متاحة': 'Base de datos no disponible',
};

const spanishAdmin = {
  'مركز المستخدمين': 'Centro de Usuarios',
  'البحث عن حسابات المستخدمين وإدارة الحظر.':
      'Buscar cuentas de usuario y administrar prohibiciones.',
  'تم حظر المستخدم بنجاح': 'Usuario baneado con éxito',
  'حدث خطأ في تحميل المستخدمين.': 'Error al cargar los usuarios.',
  'لا يوجد مستخدمون حالياً.': 'No se encontraron usuarios.',
  'حظر الحساب': 'Prohibir',
  'قائمة المستخدمين المحظورين': 'Lista de usuarios baneados',
  'تم فك الحظر بنجاح': 'Prohibición levantada con éxito',
  'حُظر الحساب فقط — لا بصمة مسجَّلة لهذا الجهاز بعد، فيمكنه الدخول بحساب جديد من الجهاز نفسه.': 'Cuenta baneada solo — aún no hay una huella del dispositivo registrada, así que puede volver a entrar con una cuenta nueva desde el mismo dispositivo.',
  'أُلغي حظر الحساب، لكن تعذّر رفع الحظر عن الجهاز — قد يبقى محجوباً عند فتح التطبيق.': 'Cuenta restaurada, pero no se pudo levantar el bloqueo del dispositivo — el dispositivo podría seguir bloqueado al abrir la aplicación.',
  'لا يوجد مستخدمون محظورون حالياً.':
      'No hay usuarios baneados en este momento.',
  'إلغاء حظر المستخدم': 'Desbanear usuario',
  'لوحة الإدارة': 'Panel de Administración',
  'مركز الصيانة والتحديثات': 'Centro de Mantenimiento y Actualizaciones',
  'التحكم في وضع الصيانة وإجبار اللاعبين على التحديث.': 'Controlar el modo de mantenimiento y forzar actualizaciones a los jugadores.',
  'تم حفظ إعدادات الصيانة والتحديثات بنجاح':
      'Configuración de mantenimiento y actualizaciones guardada con éxito',
  'وضع الصيانة (طرد الجميع ومنع الدخول)':
      'Modo de Mantenimiento (Expulsar a todos y prevenir entrada)',
  'تفعيل هذا الخيار سيمنع الجميع من دخول التطبيق فوراً': 'Al activar esta opción, se impedirá la entrada inmediata a la aplicación a todos',
  'رسالة الصيانة التي ستظهر للاعبين':
      'Mensaje de mantenimiento para mostrar a los jugadores',
  'إعدادات التحديث الإجباري': 'Configuración de Actualización Obligatoria',
  'أقل إصدار مسموح به (مثال: 1.0.0)': 'Versión Mínima Soportada (ej., 1.0.0)',
  'أي شخص لديه إصدار أقل من هذا سيُجبر على التحديث ولن يدخل.':
      'Cualquiera con una versión inferior a esta será obligado a actualizar.',
  'أحدث إصدار (مثال: 1.0.1)': 'Última Versión (ej., 1.0.1)',
  'رابط التحديث (المتجر أو الموقع)':
      'URL de Actualización (Tienda o Sitio Web)',
  'رسالة التحديث الإجباري': 'Mensaje de actualización obligatoria',
  'حفظ وتطبيق التغييرات فوراً': 'Guardar y Aplicar Cambios Inmediatamente',
  'ترقية لمدير': 'Hacer Administrador',
  'تم تعيين المستخدم كمدير بنجاح!':
      '¡Usuario designado como administrador con éxito!',
  'حذف التذكرة': 'Eliminar ticket',
  'هل أنت متأكد من رغبتك في حذف هذه التذكرة؟':
      '¿Está seguro de que desea eliminar este ticket?',
  'تم حذف التذكرة بنجاح': 'Ticket eliminado con éxito',
  'تعذر حذف التذكرة. حاول مرة أخرى.':
      'No se pudo eliminar el ticket. Inténtelo de nuevo.',
};

const spanishV5 = {
  'مركز الإدارة': 'Centro de administración',
  'مركز التذاكر': 'Centro de tickets',
  'مركز الصيانة': 'Centro de mantenimiento',
  'تأكيد فك الحظر': 'Confirmar desbaneo',
  'تأكيد حظر المستخدم': 'Confirmar baneo de usuario',
  'هل تريد بالتأكيد فك الحظر عن {name}؟':
      '¿Estás seguro de que quieres desbanear a {name}?',
  'هل تريد حظر {name} ومنعه من تسجيل الدخول؟':
      '¿Quieres banear a {name} e impedirle iniciar sesión?',
  'فشلت العملية': 'La operación falló',
  'إلغاء صفة المدير': 'Revocar rol de administrador',
  'تأكيد تعيين كمدير': 'Confirmar designación como administrador',
  'هل تريد بالتأكيد إلغاء صلاحيات الإدارة عن {name}؟': '¿Estás seguro de que deseas revocar los privilegios de administrador de {name}?',
  'هل تريد بالتأكيد تعيين {name} كمدير للمنصة؟ سيمتلك صلاحيات الإدارة الكاملة في التطبيق.': '¿Estás seguro de que deseas designar a {name} como administrador de la plataforma? Tendrá privilegios administrativos completos en la aplicación.',
  'إلغاء الإدارة': 'Revocar admin',
  'تعيين كمدير': 'Designar como administrador',
  'تم إلغاء صلاحيات الإدارة بنجاح':
      'Privilegios de administrador revocados con éxito',
  'تم تعيين المستخدم كمدير بنجاح':
      'Usuario designado como administrador con éxito',
  'غير متوفر': 'No disponible',
  'غير محددة': 'No especificado',
  'النبذة التعريفية': 'Biografía',
  'لا توجد نبذة': 'Sin biografía',
  'تاريخ التسجيل': 'Fecha de registro',
  'الرتبة': 'Rol',
  'مشرف نظام': 'Administrador del sistema',
  'مستخدم عادي': 'Usuario estándar',
  'ابحث بالاسم، المعرّف (@handle)، أو البريد...':
      'Buscar por nombre, identificador (@handle) o correo...',
  'تعذر تحميل المستخدمين': 'No se pudieron cargar los usuarios',
  'إجمالي المستخدمين': 'Total de usuarios',
  'نتائج البحث': 'Resultados de búsqueda',
  'لا يوجد مستخدمون مسجلون حالياً.': 'No hay usuarios registrados actualmente.',
  'لا توجد نتائج مطابقة لبحثك.':
      'No se encontraron resultados para su búsqueda.',
  'مشرف': 'Admin',
  'محظور': 'Baneado',
  'الكل': 'Todos',
  'ابحث في عنوان التذكرة أو بريد المستخدم...':
      'Buscar en el asunto del ticket o correo del usuario...',
  'تعذر تحميل التذاكر': 'No se pudieron cargar los tickets',
  'لا توجد تذاكر تطابق الفلتر المحدد.':
      'No hay tickets que coincidan con el filtro seleccionado.',
  'لا توجد أي تذاكر دعم حتى الآن.': 'Aún no hay tickets de soporte.',
  'تم الرد': 'Respondido',
  'لوحة الإدارة - Super Admin': 'Panel de administración - Super Admin',
  'إدارة استفسارات المستخدمين ومشاكلهم والرد عليها.':
      'Administrar y responder a las consultas y problemas de los usuarios.',
  'تفعيل هذا الخيار سيمنع جميع اللاعبين من دخول التطبيق فوراً': 'Al activar esta opción se impedirá inmediatamente la entrada a la app a todos los jugadores',
  'النظام يخضع للصيانة الدورية، سنعود قريباً...':
      'El sistema está en mantenimiento programado, volveremos pronto...',
  'إعدادات التحديث الإجباري والتوافق':
      'Configuración de actualización obligatoria y compatibilidad',
  'أقل إصدار مسموح به (مثال: 1.10.17)':
      'Versión mínima permitida (ej., 1.10.17)',
  'أي إصدار أقل من هذا سيُجبر على التحديث ولن يدخل التطبيق.': 'Cualquier versión inferior será forzada a actualizar y no entrará a la app.',
  'أحدث إصدار (مثال: 1.10.18)': 'Última versión (ej., 1.10.18)',
  'رابط التحديث (المتجر أو الموقع الرسمي)':
      'Enlace de actualización (Tienda o sitio web oficial)',
  'رسالة التحديث التي تظهر للمستخدمين':
      'Mensaje de actualización mostrado a los usuarios',
  'جار الحفظ والتطبيق...': 'Guardando y aplicando...',
  'حدث خطأ في تحميل التذاكر.': 'Ocurrió un error al cargar los tickets.',
  'لا توجد تذاكر حالياً.': 'No hay tickets actualmente.',
  'تم الحل': 'Resuelto',
  'الموضوع': 'Asunto',
  'الوصف': 'Descripción',
  'رد الإدارة': 'Respuesta de administración',
  'إرسال الرد وإغلاق التذكرة': 'Enviar respuesta y cerrar ticket',
  'تم حفظ الرد وتحديث حالة التذكرة بنجاح':
      'Respuesta guardada y estado del ticket actualizado con éxito',
  'تعذر حفظ التغييرات': 'No se pudieron guardar los cambios',
  'إدارة التذكرة': 'Administrar ticket',
  'وصف التذكرة المرسل من المستخدم:':
      'Descripción del ticket enviada por el usuario:',
  'رد الإدارة:': 'Respuesta de administración:',
  'اكتب رد الإدارة الذي سيظهر للمستخدم هنا...':
      'Escriba aquí la respuesta de administración que verá el usuario...',
  'تحديث حالة التذكرة:': 'Actualizar estado del ticket:',
  'جار الحفظ...': 'Guardando...',
  'حفظ الرد وتحديث الحالة': 'Guardar respuesta y actualizar estado',
  'جهازك محظور': 'Tu dispositivo está baneado',
  'تم حظر هذا الجهاز من استخدام التطبيق لانتهاك الشروط. لا يمكنك الدخول للتطبيق.': 'Este dispositivo ha sido bloqueado de usar la app por violar los términos. No puedes ingresar a la aplicación.',
  'خروج من التطبيق': 'Salir de la aplicación',
  'افتح غرفة من القائمة لعرض رسائلها هنا.':
      'Abre una sala de la lista para ver sus mensajes aquí.',
  'تعذر تحميل الغرفة النشطة. تحقق من الاتصال ثم حاول مرة أخرى.': 'No se pudo cargar la sala activa. Comprueba tu conexión e inténtalo de nuevo.',
  'اضغط لقبول الدعوة أو استخدم زر الرفض.':
      'Toca para aceptar la invitación o usa el botón de rechazo.',
  'اكتب رمز الغرفة أولاً.': 'Ingresa el código de la sala primero.',
  'بلغت الحد الأقصى: ثلاث محاولات خلال ثماني دقائق. انتظر ثم حاول لاحقاً.': 'Límite máximo alcanzado: 3 intentos en 8 minutos. Espera e inténtalo más tarde.',
  'الغرفة مزدحمة بمحاولات كثيرة الآن. انتظر دقيقتين ثم أعد المحاولة.': 'Esta sala tiene demasiados intentos ahora mismo. Espera dos minutos e inténtalo de nuevo.',
  'الغرفة متاحة للأصدقاء فقط وفق إعدادات خصوصية المالك.': 'La sala está disponible solo para amigos según la configuración de privacidad del propietario.',
  'تعذر التحقق من رمز الغرفة حالياً. تحقق من الإنترنت ثم حاول مجدداً.': 'No se pudo verificar el código de la sala en este momento. Revisa tu conexión a internet e inténtalo de nuevo.',
  'تعذر التحقق من رمز الغرفة. حاول مرة أخرى.':
      'No se pudo verificar el código de la sala. Inténtalo de nuevo.',
  'المحاولات المتبقية: {count}': 'Intentos restantes: {count}',
  'جارٍ التحقق': 'Verificando...',
  'تم إيقاف اللعبة مؤقتاً.': 'La partida ha sido pausada.',
  'تم استئناف تشغيل اللعبة.': 'La partida se ha reanudado.',
  'النتيجة النهائية': 'Puntuación final',
  'جارٍ الاتصال بالدردشة الصوتية. انتظر لحظة.':
      'Conectando al chat de voz. Espera un momento.',
  'صد في اتجاه غير صحيح.': 'Bloqueo en dirección incorrecta.',
  'تعذر الاتصال بخادم اللعبة، جارٍ المحاولة...':
      'No se pudo conectar al servidor del juego, reintentando...',
  'إنهاء المباراة الحالية بالكامل': 'Finalizar completamente la partida actual',
  'تم إيقاف اللعبة مؤقتاً. يمكنكم التحدث مع بقاء النتيجة.': 'El juego está en pausa. Pueden hablar mientras se conserva la puntuación.',
  'تعذر تحميل بيانات الغرفة. حاول مرة أخرى.':
      'No se pudieron cargar los datos de la sala. Inténtalo de nuevo.',
  'متصل بالغرفة': 'Conectado a la sala',
  'تم فتح الباب.': 'La puerta ha sido abierta.',
  'تعذر فتح الباب. حاول مرة أخرى.':
      'No se pudo abrir la puerta. Inténtalo de nuevo.',
  '(المباراة متوقفة مؤقتاً)': '(Partida pausada)',
  'تم إلغاء طلب الإشعارات السابق.':
      'La solicitud de notificación anterior fue cancelada.',
  'تم حفظ التذكرة، لكن تعذر إرسالها بالبريد. حاول لاحقًا.': 'Ticket guardado, pero no se pudo enviar por correo. Inténtalo más tarde.',
  'بين حرف و80 حرفاً.': 'Entre 1 y 80 caracteres.',
  'العنوان من حرف إلى 80 حرفاً.':
      'El asunto debe tener entre 1 y 80 caracteres.',
  'بين 10 و1500 حرف.': 'Entre 10 y 1500 caracteres.',
  'الوصف يجب أن يكون بين 10 و1500 حرف.':
      'La descripción debe tener entre 10 y 1500 caracteres.',
  'حذف هذه التذكرة': 'Eliminar este ticket',
  'إبلاغ عن مستخدم': 'Reportar a un usuario',
  'مشكلة في الحساب': 'Problema de cuenta',
  'انتهت الجلسة': 'Sesión caducada',
  'فشلت العملية، الرجاء المحاولة لاحقاً':
      'La operación falló, por favor inténtalo más tarde',
  'تم رفض الدعوة.': 'Invitación rechazada.',
  'أنت موجود بالفعل في هذه الغرفة.': 'Ya estás en esta sala.',
  'الغرفة عامة ويمكنك الانضمام إليها مباشرة.':
      'La sala es pública y puedes unirte directamente.',
  'هذه الغرفة تحتاج إلى دق الباب.': 'Esta sala requiere llamar a la puerta.',
  'هذه الغرفة تحتاج إلى رمز.': 'Esta sala requiere un código de acceso.',
  'غرفة كرة الهدف {room}': 'Sala de Goalball {room}',
  'اختر قيمة البطاقة أولاً.': 'Elige primero el valor de la carta.',
  'هذه البطاقة لم تعد في يدك.': 'Esta carta ya no está en tu mano.',
  'لا يوجد بوت متاح بهذه المواصفات.':
      'No hay bot disponible con estas especificaciones.',
  'تشغيل اللعبة': 'Reanudar juego',
  'إيقاف اللعبة مؤقتاً': 'Pausar juego',
  'استئناف المباراة من نفس النتيجة':
      'Reanudar partida desde el marcador actual',
  'إيقاف مؤقت للحديث مع الحفاظ على النتيجة':
      'Pausa para hablar conservando la puntuación',
  'الخدمات السحابية غير متاحة في هذه المنصة. البيانات المعروضة محلية وقد لا تحفظ.': 'Los servicios en la nube no están disponibles en esta plataforma. Los datos mostrados son locales y es posible que no se guarden.',
  'تعذر الاتصال بالخدمات السحابية. البيانات المعروضة قد لا تكون متزامنة.': 'No se pudo conectar a los servicios en la nube. Los datos mostrados pueden no estar sincronizados.',
  'وضع محلي: الخدمات السحابية غير متاحة على هذه المنصة.': 'Modo local: Los servicios en la nube no están disponibles en esta plataforma.',
  'الخدمات السحابية غير متاحة الآن؛ قد لا تتزامن التغييرات.': 'Los servicios en la nube no están disponibles ahora; los cambios podrían no sincronizarse.',
  'لا يوجد مستخدم مطابق للاسم أو المعرّف الذي أدخلته.':
      'Ningún usuario coincide con el nombre o identificador ingresado.',
  'اختر مستخدماً من النتائج لفتح ملفه الشخصي.':
      'Selecciona un usuario de los resultados para abrir su perfil.',
  'اكتب حرفين على الأقل للبحث عن مستخدم.':
      'Escribe al menos 2 caracteres para buscar a un usuario.',
  'جارٍ فتح ملف {name} الشخصي.': 'Abriendo el perfil de {name}.',
  'تعذر البحث عن المستخدم حالياً. حاول مرة أخرى.':
      'No se pudo buscar al usuario en este momento. Inténtalo de nuevo.',
  'مالك الغرفة': 'Propietario de la sala',
  'اقتراح': 'Sugerencia',
  'مشكلة في التطبيق': 'Problema de la aplicación',
  'GamePlanet تحت الصيانة': 'GamePlanet en mantenimiento',
  'تحديث التطبيق مطلوب': 'Actualización de la aplicación requerida',
  'قاعدة البيانات غير متاحة': 'Base de datos no disponible',
  'مرحباً بكم في GamePlanet': 'Bienvenido a GamePlanet',
  'تم انتهاء صلاحية الدعوة.': 'La invitación ha caducado.',
  'عام': 'General',
  'سياسة': 'Política',
  'إسلام': 'Islam',
  'علوم': 'Ciencia',
  'لغات': 'Idiomas',
  'اجتماعي': 'Social',
  'نفسي': 'Psicología',
  'اختيار نوع الغرفة.': 'Elegir el tipo de sala.',
  'اسم الغرفة.': 'Nombre de la sala.',
  'خاص': 'Privado',
  'موضوع خاص': 'Tema personalizado',
  'اكتب موضوعك': 'Ingresa tu tema',
  'هيا إلى الغرفة': 'Ir a la sala',
  'غرفة 99 {room}': 'Sala 99 {room}',
  'غرفة {game} {room}': 'Sala {game} {room}',
  'غرفة {room}': 'Sala {room}',
  'لا يمكن الاستبدال أثناء تنفيذ حركة أو مؤثر حالي.': 'La sustitución no se puede realizar durante un movimiento o efecto activo.',
  'يجب أن يكون العضو البديل متصلًا حاليًا.':
      'El miembro sustituto debe estar conectado actualmente.',
  'العضو البديل غير مؤهل أو أصبح متفرجًا.':
      'El miembro sustituto no es elegible o se convirtió en espectador.',
  'لا توجد مباراة قابلة للاستبدال.':
      'No hay partida disponible para sustitución.',
  'يتطلب بدء لعبة 99 من لاعبين إلى ثمانية لاعبين نشطين.':
      'Iniciar un juego de 99 requiere de 2 a 8 jugadores activos.',
  'وضع الفرق يحتاج أربعة لاعبين نشطين وتحديد زميلك.': 'El modo por equipos requiere 4 jugadores activos y seleccionar a tu compañero.',
  'اختر نقاط بداية من 1 إلى 30.': 'Elige puntos iniciales entre 1 y 30.',
  'لا يمكن إضافة بوت أثناء المباراة.':
      'No se puede añadir un bot durante la partida.',
  'عند وجود بوت، يجب أن يبقى لاعب بشري واحد نشط فقط قبل بدء المباراة.': 'Con un bot presente, solo debe haber un jugador humano activo antes de iniciar la partida.',
  'يوجد بوت بالفعل في هذه الغرفة.': 'Ya hay un bot presente en esta sala.',
  'لا توجد بوتات متاحة لهذه الغرفة.': 'No hay bots disponibles para esta sala.',
  'تعادل، أحسنت': 'Empate, bien jugado',
  'مبروك الفوز': 'Felicidades por la victoria',
  'حظ موفق في المرة القادمة': 'Buena suerte la próxima vez',
  'لا يمكنك إلغاء وضع المتفرج لأن مالك الغرفة فعّله لك.': 'No puedes desactivar el modo espectador porque el propietario de la sala lo activó para ti.',
  'هذه الواجهة ضمن مسار البناء الحالي. ستُستبدل بالوظيفة الكاملة في المرحلة التالية.': 'Esta interfaz está en desarrollo. Será reemplazada por la funcionalidad completa en la siguiente fase.',
};

const spanishDialogs = {
  'هل تريد تسجيل الخروج؟': '¿Quieres cerrar sesión?',
  'هل تريد إلغاء طلب الصداقة؟': '¿Quieres cancelar la solicitud de amistad?',
  'هل تريد إزالة {name} من قائمة الأصدقاء؟':
      '¿Quieres eliminar a {name} de tu lista de amigos?',
  'هل تريد إرسال طلب صداقة إلى {name}؟':
      '¿Quieres enviar una solicitud de amistad a {name}?',
  'هل تريد فك الحظر عن {name}؟': '¿Quieres desbloquear a {name}?',
  'هل تريد قبول طلب الصداقة من {name}؟':
      '¿Quieres aceptar la solicitud de amistad de {name}?',
  'هل تريد رفض طلب الصداقة من {name}؟':
      '¿Quieres rechazar la solicitud de amistad de {name}?',
  'هل تريد رفض دعوة الغرفة؟': '¿Quieres rechazar la invitación a la sala?',
  'هل تريد طرد {name} من الغرفة؟': '¿Quieres expulsar a {name} de la sala?',
  'هل تريد حظر {name} من الغرفة؟': '¿Quieres banear a {name} de la sala?',
  'هل تريد تعيين {name} مالكاً للغرفة؟':
      '¿Quieres transferir la propiedad de la sala a {name}?',
  'هل تريد تعيين {name} كمدير للمنصة؟':
      '¿Quieres nombrar a {name} como administrador de la plataforma?',
  'اضغط للقبول.': 'Toca para aceptar.',
  'هل تريد حذف حسابك نهائياً؟': '¿Quieres eliminar permanentemente tu cuenta?',
  'هل تريد دق باب الغرفة {room}؟': '¿Quieres tocar la puerta de {room}?',
  'هل تريد فتح الباب لـ {name}؟': '¿Quieres abrir la puerta a {name}?',
  'هل أنت متأكد من رغبتك في حذف هذه التذكرة؟':
      '¿Seguro que deseas eliminar este ticket?',
  'هل تريد إلغاء صلاحية هذا الجهاز من الدخول كمدير؟':
      '¿Quieres revocar el acceso de administrador de este dispositivo?',
};

const spanishVoiceMessages = {
  'الرسائل القديمة': 'Mensajes antiguos',
  'الرسائل القديمة ({count})': 'Mensajes antiguos ({count})',
  'الرسائل الكتابية': 'Mensajes de texto',
  'الرسائل الصوتية': 'Mensajes de voz',
  'عدد الرسائل الكتابية: {count}': 'Número de mensajes de texto: {count}',
  'عدد الرسائل الصوتية: {count}': 'Número de mensajes de voz: {count}',
  'لا توجد رسائل كتابية.': 'No hay mensajes de texto.',
  'لا توجد رسائل صوتية.': 'No hay mensajes de voz.',
  'تسجيل رسالة صوتية، اضغط مطولاً للتسجيل ثم أفلت للإرسال': 'Grabar mensaje de voz, mantén presionado para grabar y suelta para enviar',
  'تم إلغاء التسجيل لأن المدة قصيرة جداً.':
      'Grabación cancelada porque fue demasiado corta.',
  'رسالة صوتية من {name}، المدة: {duration}، {status}، اضغط للاستماع': 'Mensaje de voz de {name}, duración: {duration}, {status}, toca para escuchar',
  'غير مشغلة': 'No reproducido',
  'تم الاستماع': 'Escuchado',
  'جارٍ تشغيل الرسالة الصوتية...': 'Reproduciendo mensaje de voz...',
  'إيقاف مؤقت للرسالة الصوتية': 'Pausar mensaje de voz',
  'تشغيل الرسالة الصوتية': 'Reproducir mensaje de voz',
  'حذف كل الرسائل الكتابية': 'Eliminar todos los mensajes de texto',
  'حذف كل الرسائل الصوتية': 'Eliminar todos los mensajes de voz',
  'هل تريد حذف جميع الرسائل الكتابية مع {name}؟':
      '¿Quieres eliminar todos los mensajes de texto con {name}?',
  'هل تريد حذف جميع الرسائل الصوتية مع {name}؟':
      '¿Quieres eliminar todos los mensajes de voz con {name}?',
  'تم حذف جميع الرسائل الكتابية.':
      'Se han eliminado todos los mensajes de texto.',
  'تم حذف جميع الرسائل الصوتية.': 'Se han eliminado todos los mensajes de voz.',
  'رسالة صوتية': 'Mensaje de voz',
  '🎤 رسالة صوتية': '🎤 Mensaje de voz',
  'آخر رسالة صوتية': 'Último mensaje de voz',
  'استمع إلى آخر رسالة صوتية': 'Escuchar el último mensaje de voz',
  'تم الإرسال': 'Enviado',
  'تم التسليم': 'Entregado',
  'تمت القراءة': 'Leído',
  'تم الاستماع إليها': 'Escuchado',
  'رسالة صوتية مرسلة، المدة: {duration}، الحالة: {status}':
      'Mensaje de voz enviado, duración: {duration}, estado: {status}',
  'الحالة: {status}': 'Estado: {status}',
  'الرسالة الصوتية غير متوفرة (تم مسحها من هذا الجهاز).':
      'Mensaje de voz no disponible (eliminado de este dispositivo).',
  'انتهت مدة هذه الرسالة الصوتية ولم تعد متوفرة.':
      'Este mensaje de voz ha caducado y ya no está disponible.',
  'متاحة {days} أيام': 'Disponible durante {days} días',
  'متاحة {hours} ساعات': 'Disponible durante {hours} horas',
  'ستنتهي قريباً — متاحة {hours} ساعات':
      'Caduca pronto — disponible durante {hours} horas',
  'تم الاستماع إلى رسالتك الصوتية من قِبل {name}':
      'Tu mensaje de voz fue escuchado por {name}',
  'حذف الرسالة من عند الطرفين': 'Eliminar para todos',
  'حذف الرسالة من عندي': 'Eliminar para mí',
  'تنزيل الرسالة إلى الهاتف': 'Descargar al teléfono',
  'نسخ الرسالة إلى الحافظة': 'Copiar al portapapeles',
  'تحديد الكل': 'Seleccionar todo',
  'إلغاء التحديد': 'Cancelar selección',
  'المحدد: {count}': 'Seleccionados: {count}',
  'الرسالة محددة': 'Mensaje seleccionado',
  'الرسالة غير محددة': 'Mensaje no seleccionado',
  'تم إلغاء التحديد.': 'Selección cancelada.',
  'تم تحديد الرسالة. المحدد: {count}':
      'Mensaje seleccionado. Seleccionados: {count}',
  'تم إلغاء تحديد الرسالة. المحدد: {count}':
      'Mensaje deseleccionado. Seleccionados: {count}',
  'هل تريد حذف هذه الرسالة من عند الطرفين؟':
      '¿Quieres eliminar este mensaje para todos?',
  'هل تريد حذف {count} رسائل محددة من عند الطرفين؟':
      '¿Quieres eliminar {count} mensajes seleccionados para todos?',
  'هل تريد حذف هذه الرسالة من عندك فقط؟':
      '¿Quieres eliminar este mensaje solo para ti?',
  'هل تريد حذف {count} رسائل محددة من عندك فقط؟':
      '¿Quieres eliminar {count} mensajes seleccionados solo para ti?',
  'تم حذف المحدد من عند الطرفين.':
      'Los mensajes seleccionados se eliminaron para todos.',
  'تم حذف المحدد من عندك.':
      'Los mensajes seleccionados se eliminaron para ti.',
  'تم تنزيل الرسالة الصوتية إلى الهاتف.':
      'Mensaje de voz descargado al teléfono.',
  'تم تنزيل {count} رسائل صوتية إلى الهاتف.':
      '{count} mensajes de voz descargados al teléfono.',
  'تم تنزيل {saved} رسائل وتعذر تنزيل {failed}.':
      'Se descargaron {saved} mensajes; no se pudieron descargar {failed}.',
  'تعذر تنزيل الرسالة الصوتية. قد تكون منتهية الصلاحية أو تعذر الاتصال.':
      'No se pudo descargar el mensaje de voz. Es posible que haya caducado o falló la conexión.',
  'تم نسخ الرسالة إلى الحافظة.': 'Mensaje copiado al portapapeles.',
  'تم نسخ {count} رسائل إلى الحافظة.':
      '{count} mensajes copiados al portapapeles.',
  'لا يمكنك حذف رسالة الطرف الآخر من عند الطرفين.':
      'No puedes eliminar el mensaje de la otra persona para todos.',
  'تعذر تحديد الرسائل المطلوب حذفها.':
      'No se pudieron identificar los mensajes a eliminar.',
};

const spanishRockPaperScissors = {
  'حجر': 'Piedra',
  'ورقة': 'Papel',
  'مقص': 'Tijera',
  '(تم اختيارك)': '(Tu elección)',
  'حجر ورقة مقص': 'Piedra Papel Tijera',
  'بدء اللعب': 'Comenzar a jugar',
  'إيقاف اللعب مؤقتاً': 'Pausar juego',
  'استئناف اللعب': 'Reanudar juego',
  'تم إيقاف اللعب مؤقتاً.': 'Juego pausado.',
  'تم استئناف اللعب.': 'Juego reanudado.',
  'كيفية اللعب': 'Cómo jugar',
  // شرح كيفية لعب جزيرة الظلام — نصّ كامل يُترجم **كمفتاح واحد**،
  // فالمطابقة في `AppStrings.text` حرفية على النصّ العربي كله.
  // ويحرس وجوده هنا `test/imported_games/dark-island/how_to_play_contract_test.dart`.
  'جزيرة الظلام، كيفية اللعب\n\nالأدوار:\nالحارسة: لاعب واحد يختاره مالك الغرفة أو مدير المباريات أو يكون بوتاً، ومهمته مطاردة الهاربين وإقصاؤهم، وتزداد قوته مع كل مرحلة.\nالهاربون: بقية اللاعبين أو البوتات، ومهمتهم البقاء على قيد الحياة وإكمال المراحل الخمس. إذا أُقصي أحدهم يتحول إلى متفرج دون مقاطعة.\nالمتفرجون: يتابعون الأجواء العامة والدردشة الصوتية للغرفة دون كشف مواقع اللاعبين أو التدخل في اللعب.\n\nكيف تبدأ المباراة:\nبعد انضمام الأعضاء أو إضافة بوت، يحدد المالك أو مدير المباريات الحارس ويبدأ المباراة.\nيبدأ الهاربون بإنزال جوي من الطائرة لمدة عشر ثوانٍ، ويجب القفز قبل انتهائها عبر السحب للأسفل أو النقر مرتين أو اختصار لوحة المفاتيح قبل التحطم.\nيحصل الهارب فور هبوطه على حماية مؤقتة قصيرة تمنع إقصاءه لحظة ملامسة الأرض.\n\nالإيماءات:\nاللعب يتم بالكامل عبر سطح إيماءات واحد دون أزرار متناثرة؛ فعند إيقاف قارئ الشاشة يتولى الصوت الداخلي نطق كل خطوة وحدث، وعند تشغيل TalkBack أو VoiceOver تجتمع كل الأوامر الصالحة في قائمة الإجراءات المخصصة على السطح.\nتبدأ في وضع الدفاع، والسحب بإصبع واحد لليمين يبدّل دائماً بين وضع الدفاع ووضع الهجوم ويعلن تلميح الأفعال الحالية.\nفي وضع الدفاع: السحب بإصبع واحد للأعلى يتقدّم بك خطوة (أو خطوتين مع السرعة)، وللأسفل يتراجع بك خطوة، ولليسار ينقلك إلى المنطقة المجاورة.\nفي وضع الهجوم: السحب بإصبع واحد للأسفل ينفّذ الهجوم، ولليسار يفعّل السرعة، والأعلى يفعل الإنقاذ للهاربين في المراحل 1 إلى 3 عند وجود رفاق أو الاختفاء في المراحل 4 و5 وللحارسة في جميع المراحل.\n\nالمناطق والمسافات:\nالجزيرة خمس مناطق متصلة دائرياً هي الشمالية والجنوبية والشرقية والغربية والوسطى، ولكل منطقة أجواء صوتية مميزة تساعدك على تمييز موقعك.\nفي كل منطقة مسار من 0 إلى 50، وتُحفظ مسافتك كما هي عند الانتقال إلى المنطقة التالية، وتقترب نبرة الخطوات ومنارة الإمداد صوتياً كلما قلّ الفارق.\n\nالقتال:\nلا ينجح الهجوم إلا في المنطقة نفسها مع مواجهة الخصم على مسافة 10 أمتار أو أقل، بمهلة ثانيتين وهجوم متزامن واحد على الحارسة.\nيبدأ الاشتباك بمهارة الحارسة فقط عند تسديد ضربة قريبة على مسافة 3 أمتار أو أقل في نفس الاتجاه، ويشمل ذلك إصابة المختفين عن قرب مع بقاء المختفين محميين من الاستعلام والضرب البعيد.\nأثناء الاشتباك لا يستطيع الهارب التحرك أو التبديل للدفاع، لكن هجمة مضادة واحدة منه تصيب الحارسة وتدفعها 5 أمتار للخلف وتفك الاشتباك فوراً.\nفي المرحلة الرابعة يمكن للهارب على مسافة 6 أمتار أو أقل حجز المواجهة لنفسه وحده حتى يبتعد أو يُهزَم أو يتدخل غيره.\n\nالبطاقات والقدرات:\nالهجوم: عدد ضربات يتصاعد مع كل مرحلة، وإذا هاجمت وأنت مختفٍ ينكشف اختفاؤك فوراً.\nالسرعة: تضاعف خطوتك إلى خطوتين لكل سحبة لمدة دقيقتين مرة واحدة في كل مرحلة.\nالاختفاء: يخفيك عن الخصم والرادار لمدة دقيقة، ويُمنح للحارسة دائماً وللهاربين في المرحلتين الرابعة والخامسة فقط.\nالإنقاذ والإمداد: بطاقة الإنقاذ تنقل هارباً مشتبكاً في منطقتك إلى المنطقة الوسطى الآمنة في المراحل 1 إلى 3، وتهبط صناديق إمداد في المرحلتين الثانية والثالثة تمنح هجوماً أو سرعة أو اختفاءً أو شفاءً.\n\nأزرار الاستعلام أثناء المباراة:\nاستعلام الحارس والهاربين: السحب بإصبعين للأعلى يخبر الهارب بموقع الحارسة (ما لم تكن مختفية) ويخبر الحارسة بمواقع الهاربين الأحياء.\nاستعلام الرفاق: السحب بإصبعين للأسفل يخبر الهارب بمواقع رفاقه إن وُجدوا أو يقرأ وقت التأثير للحارسة.\nعكس الاتجاه: السحب بإصبعين لليسار يلتفت بك في مكانك دون تغيير المسافة.\nالوقت المتبقي وحجز المواجهة: السحب بإصبعين لليمين يحجز المواجهة للهارب في المرحلة الرابعة، أو يقرأ الوقت المتبقي لتأثير السرعة أو الاختفاء.\n\nنظام المراحل:\nعند هزيمة الحارسة تنتقل المباراة إلى المرحلة التالية بحارسة أقوى وبطاقات هجوم أكبر حتى المواجهة الحاسمة في المرحلة الخامسة.\nيفوز الهاربون بإتمام المراحل الخمس، وتفوز الحارسة عند إقصاء جميع الهاربين، مع حفظ مهلة لإعادة الاتصال إذا انقطع مؤقتاً.\n\nإيقاف المباراة:\nيستطيع مالك الغرفة أو مدير المباريات إيقاف المباراة مؤقتاً ثم استئنافها مع تجميد كل المؤقتات والمهل، أو إنهاء المباراة نهائياً في أي وقت.\n\nالاختصارات والإيماءات:\nفي الطائرة، اسحب للأسفل بإصبع واحد أو انقر مرتين أو اضغط الحرف J أو S على لوحة المفاتيح للنزول، أو انقر مرتين على بطاقة القفز مع TalkBack.\nالسحب بإصبع واحد، أعلى يتقدّم أو يستعمل الإنقاذ والاختفاء، أسفل يتراجع أو يهاجم، يسار ينتقل للمنطقة التالية أو يفعّل السرعة، يمين يبدّل بين الدفاع والهجوم.\nالسحب بإصبعين، أعلى لرادار الحارس أو الهاربين، أسفل لرادار الرفاق أو التأثير، يسار لعكس الاتجاه في المكان، يمين لحجز المواجهة بالمرحلة الرابعة أو قراءة وقت التأثير المتبقي.\nالنقر مرتين يقرأ ملخص حالتك المباشر، والضغط المطول لثانية ونصف على مسافة متر أو أقل يفتح صندوق الإمداد، بينما الضغط المطول في أي مكان آخر ينطق دليل الإيماءات السريع.\nمع قارئ الشاشة، افتح قائمة الإجراءات المخصصة على سطح اللعب لتنفيذ كل الأوامر من عقدة واحدة؛ وبالمقابل للوحة المفاتيح الخارجية: استعمل W وS وA وD للأفعال، وT للالتفاف، وQ وE وC للاستعلام والحجز، وI للحالة، وF للإمداد، وH للدليل الصوتي، وJ للنزول من الطائرة.':
      'Isla Oscura, cómo jugar\n\nLos roles:\nLa guardiana: un jugador elegido por el propietario de la sala o el administrador de partidas (o un bot), encargado de perseguir y eliminar fugitivos, volviéndose más fuerte en cada fase.\nLos fugitivos: el resto de jugadores o bots, cuya misión es sobrevivir a las cinco fases. Quien cae eliminado pasa a espectador sin interrumpir la sala.\nLos espectadores: escuchan el ambiente y el chat de voz sin ver posiciones ocultas ni intervenir en la partida.\n\nCómo empieza la partida:\nCuando se unen los miembros o se agrega un bot, el propietario o administrador elige a la guardiana e inicia la partida.\nLos fugitivos comienzan con un salto aéreo de 10 segundos y deben saltar antes del límite deslizando hacia abajo, tocando dos veces, con teclado o tocando con TalkBack.\nJusto al aterrizar reciben una breve protección inicial que evita la eliminación instantánea.\n\nLos gestos:\nSe juega íntegramente sobre una única superficie táctil sin botones sueltos. Con el lector de pantalla apagado, la voz integrada anuncia todo al instante; con TalkBack o VoiceOver, todos los comandos aparecen en Acciones personalizadas.\nEmpiezas en modo defensa, y deslizar un dedo a la derecha alterna siempre entre defensa y ataque anunciando los controles activos.\nEn modo defensa, deslizar un dedo arriba avanza un paso (dos con velocidad), abajo retrocede un paso e izquierda pasa a la región vecina.\nEn modo ataque, deslizar un dedo abajo ataca, izquierda activa velocidad y arriba activa rescate para fugitivos con aliados en fases 1 a 3 o invisibilidad en fases 4 y 5 y para la guardiana.\n\nLas regiones y las distancias:\nLa isla tiene cinco regiones conectadas en círculo (Norte, Sur, Este, Oeste y Centro), cada una con su propio paisaje sonoro para orientarte.\nCada región mide de 0 a 50 metros y conserva tu posición al cambiar de zona, mientras pasos y balizas suenan más fuerte al acercarse.\n\nEl combate:\nUn ataque solo acierta en la misma región, mirando hacia el rival y a 10 metros o menos, con espera de 2 segundos y un único ataque simultáneo.\nEl enfrentamiento cuerpo a cuerpo empieza por habilidad de la guardiana solo al conectar un golpe cercano a 3 metros o menos mirando al rival, incluyendo fugitivos ocultos a quemarropa, mientras el sigilo sigue bloqueando radares y ataques lejanos.\nDurante el enfrentamiento, el fugitivo no puede caminar ni pasar a defensa, pero un único contraataque suyo golpea a la guardiana, la empuja 5 metros atrás y rompe la traba al instante.\nEn la fase 4, un fugitivo a 6 metros o menos puede reservar el duelo hasta alejarse, caer o ser interrumpido.\n\nLas cartas y las capacidades:\nAtaque: cargas de golpe que aumentan en cada fase; atacar estando oculto revela tu invisibilidad al momento.\nVelocidad: duplica tu paso a dos metros por movimiento durante dos minutos, una vez por fase.\nInvisibilidad: te oculta del radar y de la vista durante un minuto, disponible siempre para la guardiana y en fases 4 y 5 para fugitivos.\nRescate y suministros: el rescate traslada a un aliado atrapado al Centro seguro en fases 1 a 3, y en fases 2 y 3 caen cajas con ataque, velocidad, invisibilidad o salud.\n\nLos botones de consulta durante la partida:\nRadar de guardiana y fugitivos: deslizar dos dedos arriba informa al fugitivo dónde está la guardiana (salvo si está oculta) e informa a la guardiana los fugitivos vivos.\nRadar de compañeros: deslizar dos dedos abajo ubica a tus aliados si hay más de uno, o consulta el efecto activo para la guardiana.\nGirar en tu sitio: deslizar dos dedos a la izquierda gira sobre tu eje sin cambiar de distancia.\nTiempo restante y reserva de duelo: deslizar dos dedos a la derecha reserva el duelo en fase 4 o anuncia el tiempo restante de velocidad o invisibilidad.\n\nEl sistema de fases:\nAl derrotar a la guardiana avanza a la fase siguiente con más salud y cartas hasta el duelo final en la fase 5.\nLos fugitivos ganan completando las cinco fases y la guardiana gana eliminando a todos, con margen de reconexión ante cortes.\n\nDetener la partida:\nEl propietario o administrador puede pausar la partida y reanudarla con todos los temporizadores congelados, o detenerla definitivamente en cualquier momento.\n\nAtajos y gestos:\nEn el avión, desliza un dedo abajo, toca dos veces, pulsa J o S en el teclado o toca dos veces la tarjeta Saltar con TalkBack.\nCon un dedo, arriba avanza o usa rescate/invisibilidad, abajo retrocede o ataca, izquierda cambia región o activa velocidad y derecha alterna defensa y ataque.\nCon dos dedos, arriba consulta el radar principal, abajo consulta aliados o temporizador de efecto, izquierda gira en tu sitio y derecha reserva duelo en fase 4 o consulta el temporizador activo.\nUn doble toque lee tu estado en vivo, mantener pulsado 1,5 segundos a 1 metro o menos abre la caja de suministro y mantener en otro punto lee esta guía rápida por voz.\nCon lector de pantalla, abre Acciones personalizadas sobre la superficie para ejecutar cualquier orden desde un único nodo. Teclado externo: usa W S A D, T para girar, Q E C para gestos de dos dedos, I para estado, F para la caja, H para la guía hablada y J para saltar del avión.',
  'إضافة بوت': 'Agregar un bot',
  'اختر مستوى البوت': 'Elegir el nivel del bot',
  'عادي': 'Normal',
  'صعب': 'Difícil',
  'تمت إضافة بوت عادي.': 'Bot normal agregado.',
  'تمت إضافة بوت صعب.': 'Bot difícil agregado.',
  'بدء مباراة حجر ورقة مقص': 'Comenzar partida de Piedra Papel Tijera',
  'اختر عدد نقاط الفوز في المباراة:':
      'Elige la puntuación ganadora de la partida:',
  '1 نقطة (الموت المفاجئ)': '1 punto (Muerte súbita)',
  '3 نقاط': '3 puntos',
  '5 نقاط (الوضع التنافسي القياسي)': '5 puntos (Competitivo estándar)',
  '10 نقاط (التحدي الماراثوني)': '10 puntos (Desafío maratón)',
  'بدء المباراة': 'Comenzar partida',
  'كيفية لعب حجر ورقة مقص': 'Cómo jugar a Piedra Papel Tijera',
  '• مواجهة 1 ضد 1 حماسية وسريعة.\n• مدة كل دور 10 ثوانٍ فقط لاختيار حركتك.\n• الحجر يهزم المقص، والمقص يهزم الورقة، والورقة تهزم الحجر.\n• التعادل لا يمنح نقاطاً وتُعاد الجولة فوراً.\n• إذا لم تختر خلال 10 ثوانٍ، يختار الخادم لك حركة عشوائية تلقائياً.\n\nإيماءات الإصبعين للمكفوفين:\n• سحب بإصبعين لليمين: سماع النتيجة الحالية وهدف الفوز.\n• سحب بإصبعين لليسار: سماع حالة الجولة والوقت المتبقي.\n• سحب بإصبعين لأعلى: سماع تفاصيل الجولة السابقة ومن فاز بها.\n\nنظام المتفرجين:\n• الأعضاء الإضافيون يستمعون للأصوات والتعليقات والصدام مباشرة.': '• Partida 1v1 emocionante y rápida.\n• 10 segundos por turno para elegir tu movimiento.\n• Piedra vence a Tijera, Tijera vence a Papel, Papel vence a Piedra.\n• El empate no da puntos y se repite la ronda de inmediato.\n• Si no eliges en 10s, el servidor elige al azar por ti.\n\nGestos con dos dedos para personas ciegas:\n• Deslizar 2 dedos a la derecha: escuchar el marcador actual y objetivo.\n• Deslizar 2 dedos a la izquierda: escuchar estado de la ronda y tiempo restante.\n• Deslizar 2 dedos arriba: escuchar detalles de la ronda anterior y ganador.\n\nModo espectador:\n• Los miembros adicionales escuchan el choque y comentarios en vivo.',
  'حسناً، فهمت': 'Entendido',
  'الوقت المتبقي:': 'Tiempo restante:',
  'النتيجة:': 'Marcador:',
  'النتيجة النهائية:': 'Puntuación final:',
  'تم إنهاء المباراة': 'Partida finalizada',
  'وضع المتفرج: تستمع للمباراة مباشرة':
      'Modo espectador: escuchando la partida en vivo',
  'تعذر تشغيل الرسالة الصوتية.': 'No se pudo reproducir el mensaje de voz.',
  'يجب وجود لاعبين أو إضافة بوت أولاً لبدء اللعبة.':
      'Se requieren dos jugadores o un bot para comenzar el juego.',
  'في انتظار اللاعب الثاني أو إضافة بوت لبدء اللعبة.':
      'Esperando al segundo jugador o añade un bot para comenzar la partida.',
  'يرجى من اللاعب الذي لن يلعب تفعيل وضع المتفرج أو قيام المالك بتحويله حتى يتبقى لاعبان فقط لبدء اللعبة.': 'Por favor, que los jugadores que no vayan a jugar activen el modo espectador o que el propietario los cambie para que solo queden dos jugadores para comenzar la partida.',
  'انتهت المباراة بالتعادل.': 'El partido terminó en empate.',
  'انتهت المباراة بفوز {name}.':
      'El partido terminó con la victoria de {name}.',
  'أضف بوتاً ليصبح العدد أربعة فيلعب الجميع 2 ضد 2، أو حوّل لاعباً إلى متفرج لتبقى المباراة 1 ضد 1.': 'Añade un bot para llegar a cuatro jugadores y jugar 2v2, o pon a un jugador como espectador para mantener un partido 1v1.',
  'عدد اللاعبين الفعالين أكبر من أربعة: حوّل الزائد إلى متفرج قبل بدء المباراة.': 'Hay más de cuatro jugadores activos: pon a los jugadores sobrantes como espectadores antes de comenzar.',
  'اختر زميلك في الفريق': 'Elige a tu compañero',
  'اختر زميلك من اللاعبين الثلاثة الآخرين:':
      'Elige a tu compañero entre los otros tres jugadores:',
  'بوت': 'Bot',
  'تشكيل الفريق': 'Formar equipo',
  'الجولة {round} — مبارزتك ضد {opponent}.':
      'Ronda {round} — tu duelo es contra {opponent}.',
  'فريقك': 'Tu equipo',
  'فريق': 'Equipo',
  'فريق الخصم': 'Equipo rival',
  'انتهى وقتك، النقطة لخصمك.': 'Se acabó el tiempo, el punto es para tu rival.',
  'فزت بمبارزتك، نقطة لفريقك.': 'Ganaste tu duelo, un punto para tu equipo.',
  'تعادل، لا نقاط.': 'Empate, sin puntos.',
  'خسرت مبارزتك.': 'Perdiste tu duelo.',
  'تزامن!': '¡Sincronía!',
  'سلسلة انتصارات!': '¡Racha de victorias!',
  'فاز {team} بالمباراة. النتيجة {score}.':
      'El equipo {team} ganó el partido. Marcador {score}.',
  'مبروك! فاز فريقك بالمباراة.': '¡Enhorabuena! Tu equipo ganó el partido.',
  'انتهت المباراة بفوز الفريق المنافس.':
      'El partido terminó con la victoria del equipo rival.',
  'أطول سلسلة': 'Racha más larga',
  'مرات التزامن': 'sincronías',
  'الجولة {round}: الفريقان يختاران. النتيجة {score}. (متبقي {seconds} ث)': 'Ronda {round}: ambos equipos eligen. Marcador {score}. ({seconds}s restantes)',
  '• مواجهة 1 ضد 1 حماسية وسريعة.\n• مدة كل دور 10 ثوانٍ فقط لاختيار حركتك.\n• الحجر يهزم المقص، والمقص يهزم الورقة، والورقة تهزم الحجر.\n• التعادل لا يمنح نقاطاً وتُعاد الجولة فوراً.\n• إذا لم تختر خلال 10 ثوانٍ، يختار الخادم لك حركة عشوائية تلقائياً.\n\nإيماءات الإصبعين للمكفوفين:\n• سحب بإصبعين لليمين: سماع النتيجة الحالية وهدف الفوز.\n• سحب بإصبعين لليسار: سماع حالة الجولة والوقت المتبقي.\n• سحب بإصبعين لأعلى: سماع تفاصيل الجولة السابقة ومن فاز بها.\n\nنظام المتفرجين:\n• الأعضاء الإضافيون يستمعون للأصوات والتعليقات والصدام مباشرة.\n\nوضع الفرق 2 ضد 2:\n• يلعب أربعة مشاركين في فريقين، وفي كل جولة مبارزتان متوازيتان.\n• فوزك بمبارزتك يمنح نقطة لفريقك لا لنفسك، والتعادل لا يمنح شيئاً.\n• من انتهى وقته خسر مبارزته هو فقط، وزميله غير متأثر.\n• إذا وصل الفريقان إلى الهدف معاً تبدأ جولة ذهبية: أول فريق يحرز نقطة يفوز.\n• إذا اختار زميلاك الحركة نفسها يظهر إعلان «تزامن!».\n\nالحرب النفسية:\n• الغرفة الصوتية مفتوحة: تكتيكاتكم مسموعة للجميع — والكذب تكتيك مشروع حتى لحظة الكشف.': '• Partida 1v1 emocionante y rápida.\n• 10 segundos por turno para elegir tu movimiento.\n• Piedra vence a Tijera, Tijera vence a Papel, Papel vence a Piedra.\n• El empate no da puntos y se repite la ronda de inmediato.\n• Si no eliges en 10s, el servidor elige al azar por ti.\n\nGestos con dos dedos para personas ciegas:\n• Deslizar 2 dedos a la derecha: escuchar el marcador actual y objetivo.\n• Deslizar 2 dedos a la izquierda: escuchar estado de la ronda y tiempo restante.\n• Deslizar 2 dedos arriba: escuchar detalles de la ronda anterior y ganador.\n\nModo espectador:\n• Los miembros adicionales escuchan el choque y comentarios en vivo.\n\nModo por equipos 2v2:\n• Cuatro participantes juegan en dos equipos, con dos duelos paralelos por ronda.\n• Ganar tu duelo da un punto a tu equipo, no a ti; el empate no da nada.\n• Si se te acaba el tiempo pierdes solo tu duelo, y tu compañero no se ve afectado.\n• Si ambos equipos alcanzan el objetivo juntos, comienza una ronda de oro: el primer equipo en marcar gana.\n• Si tus dos compañeros eligen el mismo movimiento, aparece un anuncio «¡Sincronía!».\n\nGuerra psicológica:\n• La sala de voz está abierta: todos escuchan vuestras tácticas — y mentir es una táctica legítima hasta la revelación.',
};

const spanishLocalizationUpdates = {
  'غرفة الدردشة': 'Sala de chat',
  'طاولة الدردشة': 'Sala de chat',
  'كرة الهدف': 'Goalball',
  '99': '99',
  'حجر ورقة مقص': 'Piedra Papel Tijera',
  'الدومينو': 'Dominó',
  'الشطرنج': 'Ajedrez',
  'لودو': 'Ludo',
  'تم إنشاء غرفة الدردشة.': 'Sala de chat creada.',
  'تم إنشاء غرفة كرة الهدف.': 'Sala de goalball creada.',
  'تم إنشاء غرفة 99.': 'Sala de 99 creada.',
  'تم إنشاء غرفة حجر ورقة مقص.': 'Sala de Piedra Papel Tijera creada.',
  // قالب عام لأي لعبة مستوردة: اسم اللعبة يأتي من كتالوج الألعاب مترجَماً.
  'تم إنشاء غرفة {game}.': 'Sala de {game} creada.',
  'إنشاء غرفة دردشة': 'Crear sala de chat',
  'إنشاء غرفة كرة الهدف': 'Crear sala de goalball',
  'متصل الآن': 'En línea ahora',
  'غير متصل': 'Desconectado',
  'غير متاح حالياً': 'Ausente',
  'متصل في الرئيسية': 'En línea en el vestíbulo',
  'متصل في غرفة خاصة': 'En línea en una sala privada',
  'متصل في غرفة عامة': 'En línea en una sala pública',
  'متصل في {game}': 'En línea en {game}',
  'متصل في كرة الهدف': 'En línea en Goalball',
  'متصل في 99': 'En línea en 99',
  'متصل في حجر ورقة مقص': 'En línea en Piedra Papel Tijera',
  'متصل في غرفة الدردشة': 'En línea en sala de chat',
  '{name} متصل في غرفة خاصة': '{name} está en línea en una sala privada',
  '{name} متصل في {game}': '{name} está en línea en {game}',
  // الغرفة الخاصة تُذكر بنوعها وطريقة دخولها لا باسمها: الاسم لا يُرسل أصلاً.
  '{name} متصل في غرفة {game} خاصة بالاستئذان':
      '{name} está en línea en una sala {game} privada, con solicitud',
  '{name} متصل في غرفة {game} خاصة بكلمة مرور':
      '{name} está en línea en una sala {game} privada, con contraseña',
  '{name} متصل في غرفة {game} خاصة':
      '{name} está en línea en una sala {game} privada',
  '{name} متصل في غرفة {game} عامة':
      '{name} está en línea en una sala {game} pública',
  '{name} متصل في كرة الهدف': '{name} está en línea en Goalball',
  '{name} متصل في 99': '{name} está en línea en 99',
  '{name} متصل في حجر ورقة مقص': '{name} está en línea en Piedra Papel Tijera',
  '{name} متصل في غرفة عامة': '{name} está en línea en una sala pública',
  '{name} متصل في الرئيسية': '{name} está en línea en el vestíbulo',
  'دعوة أصدقاء': 'Invitar amigos',
  'اختر صديقاً لإرسال دعوة صالحة لمدة ثلاث دقائق.': 'Elige un amigo para enviarle una invitación válida durante tres minutos.',
  'ستصل الدعوة إلى الرسائل وإشعار الهاتف إن كان مفعّلاً.': 'La invitación llegará a los mensajes y notificación móvil si está habilitada.',
  'لا يوجد أصدقاء لدعوتهم حالياً.': 'No hay amigos para invitar actualmente.',
  'تعذر تحميل الأصدقاء المتصلين. حاول مرة أخرى.':
      'No se pudieron cargar los amigos conectados. Inténtalo de nuevo.',
  'تمت دعوة {name} إلى الغرفة.': '{name} fue invitado(a) a la sala.',
  'اختر صديقاً متصلاً لإرسال دعوة صالحة لمدة ثلاث دقائق.': 'Elige un amigo conectado para enviarle una invitación válida durante tres minutos.',
  'لا يمكن دعوة صديق غير متصل.': 'Un amigo desconectado no puede ser invitado.',
  'جعل الغرفة خاصة': 'Hacer la sala privada',
  'جعل الغرفة عامة': 'Hacer la sala pública',
  'تغيير موضوع الغرفة': 'Cambiar tema de la sala',
  'مغادرة الغرفة': 'Salir de la sala',
  'من في الغرفة': 'Quién está en la sala',
  'كيفية اللعب': 'Cómo jugar',
  'إضافة بوت': 'Añadir bot',
  'بدء اللعب': 'Comenzar a jugar',
  'إيقاف اللعب مؤقتاً': 'Pausar juego',
  'استئناف اللعب': 'Reanudar juego',
  'إجراءات الغرفة': 'Acciones de la sala',
};

// نصوص أُضيفت بعد تدقيق التغطية (انظر tool/missing_keys.json).
const spanishCoverageFixes = {
  'جارٍ الانضمام إلى الغرفة... انتظر لحظة.':
      'Uniéndose a la sala... espera un momento.',
  'تعذر الانضمام إلى الغرفة. حاول مرة أخرى.':
      'No se pudo unir a la sala. Inténtalo de nuevo.',
  'تم فتح الباب ودخول الغرفة.': 'Se abrió la puerta y entraste en la sala.',
  'جارٍ التحقق من بيانات الغرفة...': 'Verificando los datos de la sala...',
  'جارٍ التحقق…': 'Verificando...',
  '{name} متصل في الرئيسية وليس في غرفة حالياً.': '{name} está en línea en la pantalla de inicio y no está en una sala ahora mismo.',
  '{status}. اضغط لفتح الملف الشخصي.': '{status}. Toca para abrir el perfil.',
  '{status}. اضغط للتتبع، أو اضغط مطولاً لفتح الملف الشخصي.':
      '{status}. Toca para seguir, o mantén pulsado para abrir el perfil.',
  'أدخل كلمة المرور': 'Introduce la contraseña',
  'أنت في وضع المتفرج.': 'Estás en modo espectador.',
  'أُلغي تسجيل الدخول عبر Google.':
      'Se canceló el inicio de sesión con Google.',
  'إرسال التنبيه الآن': 'Enviar el aviso ahora',
  'إرسال تنبيه الصيانة لجميع اللاعبين':
      'Enviar un aviso de mantenimiento a todos los jugadores',
  'إرسال تنبيه الصيانة لجميع اللاعبين الآن (بدون إغلاق التطبيق)': 'Enviar ahora el aviso de mantenimiento a todos los jugadores (sin cerrar la app)',
  'إنشاء غرفة {name}': 'Crear sala {name}',
  'الغرفة مكتملة بالفعل.': 'La sala ya está completa.',
  // ── رسائل أوامر الغرفة في جزيرة الظلام ──
  'تعذر الانضمام إلى المباراة؛ أعد المحاولة.':
      'No se pudo unir a la partida. Inténtalo de nuevo.',
  'انتهت المباراة.': 'La partida ha terminado.',
  'لا يمكن إضافة بوت: العدد الأقصى للاعبين في هذه اللعبة وصل.': 'No se puede añadir un bot: se ha alcanzado el número máximo de jugadores.',
  'لا يوجد بوت متاح بهذه اللغة وهذا المستوى. جرّب مستوى آخر.': 'No hay ningún bot disponible para este idioma y nivel. Prueba otro nivel.',
  'لا يمكن الاستبدال الآن؛ البديل يجب أن يكون متفرجاً متصلاً في الغرفة.': 'No se puede sustituir ahora; el sustituto debe ser un espectador conectado en la sala.',
  // ── رسائل أوامر الغرفة في حجر ورقة مقص ──
  'وضع الفرق 2 ضد 2 يحتاج أربعة مشاركين.':
      'El modo por equipos 2c2 necesita cuatro participantes.',
  'تشكيل الفريق غير صالح؛ راجع اللاعبين والمتفرجين.':
      'Formación de equipo no válida; revisa los jugadores y espectadores.',
  'انتهت المباراة بالفعل.': 'La partida ya ha terminado.',
  'لا يوجد بوت في الغرفة.': 'No hay ningún bot en la sala.',
  'فقط مالك الغرفة يمكنه طرد البوت.':
      'Solo el propietario de la sala puede expulsar al bot.',
  'فقط مالك الغرفة يمكنه حظر البوت.':
      'Solo el propietario de la sala puede bloquear al bot.',
  'فقط مالك الغرفة يمكنه فك حظر البوت.':
      'Solo el propietario de la sala puede desbloquear al bot.',
  'فقط مالك الغرفة يمكنه استبدال لاعب.':
      'Solo el propietario de la sala puede sustituir a un jugador.',
  'اللاعب المراد استبداله ليس في المباراة.':
      'El jugador que se quiere sustituir no está en la partida.',
  'اللاعب البديل مشارك بالفعل في المباراة.':
      'El jugador sustituto ya participa en la partida.',
  'اللعبة ليست نشطة حالياً.': 'El juego no está activo en este momento.',
  'الملف الشخصي لـ {name}': 'Perfil de {name}',
  'المنافس': 'Oponente',
  'انتهى وقتك! لم تختر في الوقت المحدد، والنقطة ذهبت إلى المنافس.': '¡Se acabó tu tiempo! No elegiste a tiempo, y el punto fue para tu oponente.',
  'انتهى وقت المنافس! النقطة لك.':
      '¡Se acabó el tiempo de tu oponente! El punto es para ti.',
  'انتهت مهلة دق الباب (دقيقتان) دون رد من المالك.': 'La solicitud de entrada expiró (dos minutos) sin respuesta del propietario.',
  'تأكيد تفعيل وضع الصيانة': 'Confirmar la activación del modo mantenimiento',
  'تحذير: تفعيل وضع الصيانة سيقوم فوراً بطرد جميع اللاعبين من التطبيق والغرف والمحادثات الصوتية ونقلهم لشاشة الصيانة، ولن يستطيع الدخول سوى المشرف. هل تريد الاستمرار؟': 'Advertencia: activar el modo mantenimiento expulsará de inmediato a todos los jugadores de la app, las salas y los chats de voz, y los llevará a la pantalla de mantenimiento. Solo el administrador podrá iniciar sesión. ¿Quieres continuar?',
  'تعذر إرسال الرسالة. يرجى المحاولة لاحقاً.':
      'No se pudo enviar el mensaje. Inténtalo de nuevo más tarde.',
  'تعذر إرسال طلب الصداقة. يرجى المحاولة لاحقاً.': 'No se pudo enviar la solicitud de amistad. Inténtalo de nuevo más tarde.',
  'تعذر بدء اللعبة، يرجى المحاولة مرة أخرى.':
      'No se pudo iniciar el juego. Inténtalo de nuevo.',
  'تلميح: أرسل التنبيه لتحذير اللاعبين قبل تفعيل الصيانة بدقائق حتى ينهوا ألعابهم.': 'Consejo: envía el aviso para avisar a los jugadores unos minutos antes de activar el mantenimiento y que terminen sus partidas.',
  'تم إرسال تنبيه الصيانة لجميع اللاعبين بنجاح 📢': 'El aviso de mantenimiento se envió a todos los jugadores correctamente 📢',
  'تم التحقق من بصمة جهاز المدير بنجاح. جاري الدخول لمركز الإدارة.': 'Huella del dispositivo administrador verificada. Accediendo al centro de administración.',
  'تم التحقق من حساب المشرف بنجاح. جاري الدخول لمركز الإدارة.': 'Cuenta de administrador verificada. Accediendo al centro de administración.',
  'تم حظر البوت من هذه الغرفة.': 'El bot fue bloqueado de esta sala.',
  'تم حظرك من الغرفة.': 'Fuiste bloqueado de la sala.',
  'تم حفظ الإعدادات وحذف تنبيه الصيانة بنجاح':
      'Configuración guardada y aviso de mantenimiento eliminado correctamente',
  'تم طرد البوت من الغرفة.': 'El bot fue expulsado de la sala.',
  'تم طردك من الغرفة.': 'Fuiste expulsado de la sala.',
  'تم فك حظر البوت من هذه الغرفة.': 'El bot fue desbloqueado de esta sala.',
  'تمت إضافة بوت إلى الغرفة.': 'Se añadió un bot a la sala.',
  'جارٍ تسجيل رسالة صوتية...': 'Grabando un mensaje de voz…',
  'جارِ إرسال التنبيه...': 'Enviando el aviso…',
  'خرجت من الغرفة {room}.': 'Saliste de la sala {room}.',
  'لقد غادرت الغرفة.': 'Saliste de la sala.',
  'دخول المشرف إلى مركز الإدارة':
      'Inicio de sesión del administrador en el centro de administración',
  'دخول مركز الإدارة ببصمة الجهاز':
      'Entrar al centro de administración con la huella del dispositivo',
  'طلب الانضمام (الاستئذان)': 'Solicitud de ingreso (pedir permiso)',
  'طلبات الانضمام المعلقة ({count})':
      'Solicitudes de ingreso pendientes ({count})',
  'غرفة خاصة. تم دق الباب، يرجى انتظار المالك ريثما يفتح لك الباب.':
      'Sala privada. Has llamado; espera a que el propietario te abra.',
  'فقط المالك يمكنه طرد البوت.': 'Solo el propietario puede expulsar al bot.',
  'فقط مالك الغرفة يمكنه إضافة بوت.':
      'Solo el propietario de la sala puede añadir un bot.',
  'وصلتك دعوة للانضمام إلى هذه الغرفة.':
      'Recibiste una invitación para unirte a esta sala.',
  'قبول الدعوة': 'Aceptar invitación',
  'رفض الدعوة': 'Rechazar invitación',
  'تم رفض دعوة الغرفة.': 'Se rechazó la invitación a la sala.',
  'خمس ثوانٍ لرمي الكرة.': 'Cinco segundos para lanzar el balón.',
  'عاد الاتصال بخادم اللعبة.':
      'Se restableció la conexión con el servidor del juego.',
  'فشل الاتصال بخادم اللعبة. أعد المحاولة من إجراءات الغرفة.': 'Falló la conexión con el servidor del juego. Inténtalo de nuevo desde las acciones de la sala.',
  'النتيجة': 'Puntuación',
  'إعادة الاتصال بخادم اللعبة': 'Reconectar con el servidor del juego',
  'جارٍ إعادة الاتصال بخادم اللعبة.': 'Reconectando con el servidor del juego.',
  'نطق رسائل اللعب': 'Anunciar mensajes de juego',
  'اختياري ومُعطَّل افتراضياً. عند تفعيله ينطق الهاتف الرسائل الحرجة (فقد الاتصال، صد في اتجاه خاطئ، النتيجة) حتى مع إيقاف قارئ الشاشة. تنبيه: قد يعلو صوت النطق على مؤثرات اتجاه الكرة أثناء اللعب.': 'Opcional y desactivado por defecto. Al activarlo, el teléfono anuncia los mensajes críticos (pérdida de conexión, bloqueo en la dirección equivocada, la puntuación) incluso con el lector de pantalla desactivado. Aviso: la voz puede tapar los sonidos de dirección del balón durante el juego.',
  'تم تفعيل نطق رسائل اللعب.': 'Se activó el anuncio de los mensajes de juego.',
  'تم إيقاف نطق رسائل اللعب.':
      'Se desactivó el anuncio de los mensajes de juego.',
  'تعذر تنفيذ الطلب على الخادم. أعد المحاولة بعد لحظات.': 'El servidor no pudo completar la solicitud. Inténtalo de nuevo en un momento.',
  'فقط مالك الغرفة يمكنه بدء المباراة.':
      'Solo el propietario de la sala puede iniciar la partida.',
  'مسح': 'Borrar',
  'نعم، طرد الجميع وتفعيل الصيانة':
      'Sí, expulsar a todos y activar el mantenimiento',
  'هذا البوت محظور من الغرفة.': 'Este bot está bloqueado de la sala.',
  'هذا الجهاز غير مصرح له بالدخول إلى مركز الإدارة.': 'Este dispositivo no está autorizado para acceder al centro de administración.',
  'هذا الحساب غير مصرح له بالدخول إلى مركز الإدارة.': 'Esta cuenta no está autorizada para acceder al centro de administración.',
  'هل تريد إرسال هذا التنبيه الآن لجميع المستخدمين (إشعار خارجي بالهاتف، وتنبيه فوري داخل التطبيق، ورسالة في الغرف) دون تفعيل وضع الصيانة؟\n\nنص التنبيه:\n"{message}"': '¿Enviar este aviso ahora a todos los usuarios (notificación push al teléfono, alerta dentro de la app y mensaje en las salas) sin activar el modo mantenimiento?\n\nTexto del aviso:\n"{message}"',
  'يرجى كتابة رسالة الصيانة أولاً لإرسالها للاعبين.': 'Escribe primero el mensaje de mantenimiento antes de enviarlo a los jugadores.',
  '• مواجهة 1 ضد 1 حماسية وسريعة.\\n':
      '• Un duelo 1 contra 1 rápido y emocionante.\\n',
  'الهدف: {target}': 'Objetivo: {target}',
  'يرمي الآن': 'Lanzando',
  'يدافع': 'Defendiendo',
  'الجولة {round}': 'Ronda {round}',
  'آخر ورقة: {card}': 'Última carta: {card}',
  'مباشر': 'En vivo',
  'بالاستئذان': 'Con permiso',
  'قيد اللعب': 'En juego',
  'قيد الانتظار': 'En espera',
  'عامة': 'Pública',
  'خاصة بكلمة مرور': 'Protegida por contraseña',
  'خاصة بالاستئذان': 'Con llamada a la puerta',
  'غرفة {room} {privacy} {state}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Sala {room} {privacy} {state}. Número de miembros: {count}. Mantenga presionado para ver los miembros de la sala.',
  'غرفة كرة الهدف {room} {privacy} {state}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Sala de Goalball {room} {privacy} {state}. Número de miembros: {count}. Mantenga presionado para ver los miembros de la sala.',
  'غرفة 99 {room} {privacy} {state}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Sala 99 {room} {privacy} {state}. Número de miembros: {count}. Mantenga presionado para ver los miembros de la sala.',
  'غرفة {game} {room} {privacy} {state}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Sala {game} {room} {privacy} {state}. Número de miembros: {count}. Mantenga presionado para ver los miembros de la sala.',
  'غرفة {room} {privacy} {state}. الموضوع: {topic}. عدد الأعضاء: {count}. اضغط مطولاً لعرض أعضاء الغرفة.': 'Sala {room} {privacy} {state}. Tema: {topic}. Número de miembros: {count}. Mantenga presionado para ver los miembros de la sala.',
  'أعضاء غرفة {room}، العدد: {count}.':
      'Miembros de la sala {room}, cantidad: {count}.',
  'لا يوجد أعضاء في هذه الغرفة حالياً.':
      'Actualmente no hay miembros en esta sala.',
  'جارٍ تحميل أعضاء الغرفة...': 'Cargando miembros de la sala…',
  'عرض أعضاء الغرفة': 'Ver miembros de la sala',
  '{name}، {role}': '{name}, {role}',
  'المالك': 'Propietario',
  'مضيف': 'Anfitrión',
  'مستمع': 'Oyente',
  // Vista previa de mensajes privados: dos líneas con el remitente de cada una.
  'منك: {message}': 'Tú: {message}',
  'من {name}: {message}': 'De {name}: {message}',
  '{name}: {count} رسالة غير مقروءة. {first} {second}':
      '{name}: {count} mensajes sin leer. {first} {second}',
};

// الطرد لفقد الاتصال (90 ثانية بلا نبضة): السبب جزء من الخبر لا الاختفاء وحده.
// «غادر فلان الغرفة» كذب — هو لم يغادر، بل فُقد اتصاله، والفرق جوهري لمن ينتظره.
const spanishConnectionLossRemoval = {
  'تم طرد {name} من الغرفة بسبب فقدان الاتصال.':
      '{name} fue expulsado de la sala porque se perdió su conexión.',
  'تم طردك من الغرفة بسبب فقدان الاتصال.':
      'Fuiste expulsado de la sala porque se perdió tu conexión.',
  'تم طرد {name} من الغرفة بسبب فقدان الاتصال، وانتقلت ملكية الغرفة إلى {successor}.': '{name} fue expulsado de la sala porque se perdió su conexión, y la propiedad de la sala pasó a {successor}.',
  'تم طردك من الغرفة بسبب فقدان الاتصال، وانتقلت ملكية الغرفة إليك.': 'Fuiste expulsado de la sala porque se perdió tu conexión, y la propiedad de la sala pasó a ti.',
};

// Ventana de espera del toque a la puerta: tres finales posibles, por eso tres
// mensajes distintos. «La espera terminó» no le dice nada útil al jugador.
const spanishKnockWait = {
  'انتظار فتح الباب': 'Esperando que se abra la puerta',
  'يرجى البقاء في هذه النافذة ريثما يفتح لك الباب.\n'
          'تغلق النافذة تلقائياً عند فتح الباب أو رفض الطلب أو انتهاء دقيقتين.':
      'Permanece en esta ventana hasta que se te abra la puerta.\n'
      'Se cierra automáticamente cuando se abre la puerta, se rechaza la solicitud o pasan dos minutos.',
  'يرجى البقاء في هذه النافذة ريثما يفتح لك الباب. يمكنك الإلغاء في أي وقت.': 'Permanece en esta ventana hasta que se te abra la puerta. Puedes cancelar en cualquier momento.',
  'بانتظار رد {name}…': 'Esperando la respuesta de {name}…',
  'تم فتح الباب. دخلت الغرفة.':
      'La puerta está abierta. Has entrado en la sala.',
  'رفض مالك الغرفة طلب الدخول.':
      'El propietario de la sala rechazó tu solicitud de entrada.',
  'انتهت مدة الانتظار دون رد من المالك.':
      'El tiempo de espera terminó sin respuesta del propietario.',
  'أُلغيت متابعة انتظار فتح الباب.':
      'Dejaste de esperar a que se abriera la puerta.',
  'يرجى تحقيق شروط الإبلاغ: رسائل من الطرفين.':
      'Cumpla con los requisitos de denuncia: mensajes de ambas partes.',
  'يرجى استكمال الحقول المطلوبة.': 'Complete los campos requeridos.',
  'العنوان يجب أن يكون بين 10 و30 حرفاً.':
      'El título debe tener entre 10 y 30 caracteres.',
  'الوصف يجب أن يكون بين 50 و300 حرفاً.':
      'La descripción debe tener entre 50 y 300 caracteres.',
  'إبلاغ': 'Denunciar',
  'بين 10 و30 حرفاً.': 'Entre 10 y 30 caracteres.',
  'بين 50 و300 حرفاً.': 'Entre 50 y 300 caracteres.',
  'تقديم بلاغ': 'Enviar denuncia',
  'جارٍ إرسال الإبلاغ...': 'Enviando denuncia...',
  'عنوان البلاغ': 'Título de la denuncia',
  'وصف البلاغ': 'Descripción de la denuncia',
};

// جزيرة الظلام: المرحلة الأولى (الإنزال الجوي) ونصوص رموز أخطائها.
const spanishDarkIsland = {
  'لقد وصلت إلى الجزيرة، يرجى النزول من الطائرة خلال {seconds} ثوانٍ': 'Has llegado a la isla. Salta del avión en los próximos {seconds} segundos.',
  'متبقٍ {seconds} ثانية للنزول من الطائرة':
      'Quedan {seconds} segundos para saltar del avión.',
  'اضغط مرتين للنزول من الطائرة الآن':
      'Toca dos veces para saltar del avión ahora',
  'سبق أن نزلت من الطائرة؛ انتظر بقية الهاربين':
      'Ya has saltado del avión; espera a los demás fugitivos.',
  'انتهت مهلة النزول من الطائرة': 'El plazo para saltar del avión ha terminado',
  'بطاقة غير معروفة': 'Carta desconocida',
  'حركة غير صالحة': 'Movimiento no válido',
  'مسافة الحركة غير صالحة': 'Distancia de movimiento no válida',
  'هذا الفعل غير متاح لك الآن': 'Esta acción no está disponible para ti ahora',
  'تم تجاهل الطلب المكرر': 'Se ignoró la solicitud repetida',
  'المواجهة محجوزة لهارب آخر':
      'El enfrentamiento está reservado a otro fugitivo',
  'شروط حجز المواجهة غير مكتملة':
      'No se cumplen las condiciones del enfrentamiento',
  'لا يمكن حجز المواجهة الآن': 'El enfrentamiento no se puede reservar ahora',
  'الحارسة غير متاحة الآن': 'La guardiana no está disponible ahora',
  'لا يوجد هدف للهجوم': 'No hay objetivo para el ataque',
  'رسالة غير صالحة من التطبيق': 'Mensaje no válido enviado por la aplicación',
  'رسالة غير معروفة من التطبيق':
      'Mensaje desconocido enviado por la aplicación',
  'تعذر تنفيذ الطلب بسبب خطأ داخلي؛ أعد المحاولة': 'No se pudo completar la solicitud por un error interno; vuelve a intentarlo',
  // **وصيغةٌ ثانية للجملة نفسها (ع١٦).** المفتاحان يحملان القيمة الإنجليزية
  // ذاتها، وهي صيغة أخرى للخطأ الداخلي في موضعين من الكود. وكان هذا المفتاح
  // **في الإنجليزية وحدها**، فيسقط إلى العربية في الفرنسية والإسبانية —
  // وحرّاس المعجم تقارنه بالخرائط الأخرى لا بالكود، فلم يُرَ إلا حين بحثنا عن
  // **المفاتيح اليتيمة**. والترجمة هنا تُطابق أختها لا تُخترع من جديد.
  'المشكلة لا يمكن إكمال الطلب لحدوث خطأ داخلي حاول مرة أخرى': 'No se pudo completar la solicitud por un error interno; vuelve a intentarlo',
  'الحارسة في منطقة أخرى — انتقل إلى منطقتها أولًا ثم اهجم':
      'La guardiana está en otra región — ve primero a su región y luego ataca',
  'التفت نحوها — تحرّك خطوة في اتجاهها ثم اهجم':
      'Gírate hacia ella — da un paso en su dirección y luego ataca',
  'الحارسة بعيدة عنك — اقترب حتى عشرة أمتار ثم اهجم': 'La guardiana está lejos de ti — acércate a menos de diez metros y luego ataca',
  'انتظر ثانيتين ثم اهجم مجددًا': 'Espera dos segundos y luego ataca de nuevo',
  'انتظر ثانية ثم اهجم': 'Espera un segundo y luego ataca',
  'اهجم الآن': 'Ataca ahora',
  'انتظر {seconds} ثوانٍ ثم اهجم': 'Espera {seconds} segundos y luego ataca',
  'اشتباك! لا تستطيع الحركة. ضربة كل ثانيتين — اسحب للأسفل للهجوم': '¡Cuerpo a cuerpo! No puedes moverte. Un golpe cada dos segundos — desliza hacia abajo para atacar',
  'وضع التخفي': 'Modo invisible',
  'تظهر للجميع كأنك غير متصل، وتتجول في الغرف بصمت.': 'Apareces desconectado para todos y puedes pasear por las salas en silencio.',
  'إمكانية الوصول': 'Accesibilidad',
  'نطق أحداث اللعبة': 'Hablar eventos del juego',
  'سيتم نطق الإشعارات المهمة. هذا الخيار مفيد للمكفوفين وضعاف البصر (مثل إعلان بدء اللعبة، أو انتهاء الجولة) من دون النظر للشاشة. ملاحظة: لن تعمل في حال كان هاتفك في وضع الصامت.': 'Se pronunciarán las notificaciones importantes. Esta opción es útil para personas ciegas y con discapacidad visual (como anuncios de inicio de juego o fin de ronda) sin mirar la pantalla. Nota: no funcionará si su teléfono está en modo silencioso.',
  'تم تشغيل نطق أحداث اللعبة.': 'Voz de eventos del juego activada.',
  'تم إيقاف نطق أحداث اللعبة.': 'Voz de eventos del juego desactivada.',
  'نطق اسم المتحدث عند تبديل المايك':
      'Decir el nombre del hablante al cambiar el micrófono',
  'سيتم نطق اسم اللاعب. هذا الخيار مفيد في حال كنت لا تنظر إلى الشاشة لمعرفة من بدأ يتحدث ومن أنهى حديثه. لو قمت أنت بالضغط فلن يتم النطق لأنك من قام بالعملية وليس غيرك.': 'Se pronunciará el nombre del jugador. Esta opción es útil si no miras la pantalla para saber quién comenzó y terminó de hablar. Si presionas tú mismo, no se pronunciará porque realizaste la acción.',
  'تم تشغيل نطق أسماء المتحدثين.':
      'Voz de los nombres de los oradores activada.',
  'تم إيقاف نطق أسماء المتحدثين.':
      'Voz de los nombres de los oradores desactivada.',
  'المواجهة': 'El duelo',
  'تعادل': 'Empate',
  'تم الاختيار': 'Elección hecha',
  'خسارة': 'Derrota',
  'ضربات': 'Golpes',
  'فوز!': '¡Victoria!',
  'يفكّر...': 'Pensando...',
  // كتلة مفاتيح كرة الهدف/الإعدادات نُقلت إلى `strings/goalball_start_settings.dart`
  // (٢٠٢٦-٠٩-٢٦): كانت هنا في خريطة تُبثّ **متأخّرة**، فتفوز على الخريطة المالكة
  // وتختطف قيمتها — ووقع ذلك فعلًا مع `'اختر زميلك في الفريق'`.
  'تحدي اللغات وقواعدها': 'Desafío de Lenguas y Gramática',
  '{count} جولات': '{count} rondas',
  '{sec} ثانية': '{sec} segundos',
  'اختر عدد الجولات': 'Elegir el número de rondas',
  'اختر لغة التحدي': 'Elegir el idioma del desafío',
  'اختر مجال الأسئلة': 'Elegir la categoría de preguntas',
  'اختر مهلة السؤال': 'Elegir el tiempo de la pregunta',
  'اللعبة جارية بالفعل.': 'El juego ya está en curso.',
  'اللغة المختارة حالياً: {lang}': 'Idioma seleccionado actualmente: {lang}',
  'بدء المباراة متاح لمالك الغرفة فقط.':
      'Iniciar la partida solo está disponible para el propietario de la sala.',
  'تحتاج اللعبة إلى لاعبين اثنين على الأقل لبدء المباراة.':
      'El juego necesita al menos dos jugadores para comenzar.',
  'تحدي اللغات': 'Desafío de idiomas',
  'تحدي اللغات ({lang})': 'Desafío de idiomas ({lang})',
  'تعذر تنفيذ الإجراء: {msg}': 'No se pudo realizar la acción: {msg}',
  'تم اختياره': 'Seleccionado',
  'تم الوصول للحد الأقصى للاعبين (4 لاعبين).':
      'Se alcanzó el número máximo de jugadores (4 jugadores).',
  'جاري تجهيز السؤال الأول...': 'Preparando la primera pregunta...',
  'عدد الجولات ونقاط البقاء': 'Número de rondas y puntos de supervivencia',
  'مجال الأسئلة': 'Categoría de preguntas',
  'مهلة السؤال': 'Tiempo de respuesta',
  'اختيار البوت': 'Elegir bot',
  'منح صلاحية إدارة المباريات': 'Conceder permiso de gestión de partidas',
  'سحب صلاحية إدارة المباريات': 'Revocar permiso de gestión de partidas',
  'مدير المباريات': 'Administrador de partidas',
  'تم منح صلاحية إدارة المباريات لـ {name}':
      'Permiso de gestión de partidas concedido a {name}',
  'تم سحب صلاحية إدارة المباريات من {name}':
      'Permiso de gestión de partidas revocado de {name}',
  'تم منح {name} صلاحية إدارة المباريات.':
      'Se ha otorgado el permiso de gestión de partidas a {name}.',
  'تم منحك صلاحية إدارة المباريات.':
      'Se te ha otorgado el permiso de gestión de partidas.',
  'تم سحب صلاحية إدارة المباريات من {name}.':
      'Se ha revocado el permiso de gestión de partidas a {name}.',
  'تم سحب صلاحية إدارة المباريات منك.':
      'Se te ha revocado el permiso de gestión de partidas.',
  'بدء اللعبة متاح لمالك الغرفة أو مدير المباريات فقط.': 'Iniciar el juego solo está disponible para el creador de la sala o el administrador de partidas.',
  'بدء المباراة ({lang})': 'Iniciar partida ({lang})',
  'تم اختيار: {lang}': 'Seleccionado: {lang}',
  'العربية': 'Árabe',
  'الإنجليزية': 'Inglés',
  'الفرنسية': 'Francés',
  'الإسبانية': 'Español',
  // ── Traducciones faltantes (aparecían en árabe) ──
  'تعذر إرسال الرسالة، قد تكون الكتابة مقيدة في هذه الغرفة.': 'No se pudo enviar el mensaje. La escritura puede estar restringida en esta sala.',
  'تعذر إرسال الرسالة. تحقق من الاتصال ثم حاول مرة أخرى.': 'No se pudo enviar el mensaje. Comprueba tu conexión e inténtalo de nuevo.',
  'تم حذف التذكرة، لكن تعذر حذف {count} مقطع دليل صوتي من الخادم. أبلغ الإدارة.': 'Se eliminó el ticket, pero no se pudieron eliminar {count} clip(s) de evidencia de voz del servidor. Contacta con la administración.',
  'لا يمكنك حظر حسابك.': 'No puedes bloquear tu propia cuenta.',
  'لا يمكن حظر حساب مشرف. أزل صفة الإدارة عنه أولاً إن لزم.': 'No se puede bloquear una cuenta de administrador. Quítale primero el rol de administrador si es necesario.',
  'أحدث {count} مستخدم (القائمة مقتطعة)':
      'Últimos {count} usuarios (lista truncada)',
  'دليل صوتي ({count})': 'Evidencia de voz ({count})',
  'حذف التذكرة نهائياً؟': '¿Eliminar permanentemente el ticket?',
  'ستُحذف التذكرة من قاعدة البيانات. لا يمكن التراجع.':
      'El ticket se eliminará de la base de datos. No se puede deshacer.',
  'ستُحذف التذكرة ومقاطع دليلها الصوتي ({count}) من الخادم. لا يمكن التراجع.': 'El ticket y sus {count} clip(s) de evidencia de voz se eliminarán del servidor. No se puede deshacer.',
  'نعم، احذف': 'Sí, eliminar',
  'تم حذف التذكرة ودليلها.': 'El ticket y sus evidencias han sido eliminados.',
  'تم حذف التذكرة، لكن تعذر حذف {count} مقطع دليل من الخادم. أعد المحاولة أو أبلغ المطوّر.': 'Se eliminó el ticket, pero no se pudieron eliminar {count} clip(s) de evidencia del servidor. Inténtalo de nuevo o contacta con el desarrollador.',
  'تعذر حذف التذكرة': 'No se pudo eliminar el ticket',
  'حذف التذكرة ودليلها': 'Eliminar ticket y evidencias',
  'انتهت جلستك. سجّل الدخول ثم حاول مرة أخرى.':
      'Tu sesión ha expirado. Inicia sesión e inténtalo de nuevo.',
  'تعذر تنفيذ أمر البوت الآن. أعد المحاولة بعد لحظة.': 'No se pudo ejecutar el comando del bot ahora. Inténtalo de nuevo en un momento.',
  'إعدادات مشاركة صوت الهاتف': 'Ajustes de compartir audio del teléfono',
  'عدد الجولات {rounds}، أطول سلسلة صدّات {streak}.':
      'Rondas: {rounds}, racha más larga de bloqueos: {streak}.',
  'أول من يصل إلى {n} أهداف': 'Primero en alcanzar {n} goles',
  'سقف الأهداف': 'Límite de goles',
  'بين {min} و{max} حرفاً.': 'Entre {min} y {max} caracteres.',
  'العنوان يجب أن يكون بين {min} و{max} حرفاً.':
      'El título debe tener entre {min} y {max} caracteres.',
  'الوصف يجب أن يكون بين {min} و{max} حرفاً.':
      'La descripción debe tener entre {min} y {max} caracteres.',
  'مسح البحث': 'Borrar búsqueda',
  'الغرفة ممتلئة (الحد الأقصى 10 أعضاء).':
      'La sala está llena (máximo 10 miembros).',
  'محاولات كثيرة جداً. يرجى الانتظار قليلاً ثم المحاولة مرة أخرى.':
      'Demasiados intentos. Espera un momento e inténtalo de nuevo.',
  'كلمة المرور غير صحيحة.': 'Contraseña incorrecta.',
  'يلزم تأكيد هويتك من جديد قبل إتمام هذا الإجراء.':
      'Es necesario confirmar tu identidad de nuevo antes de completar esta acción.',
  'انتهت صلاحية طلب الاستئذان.': 'La solicitud para entrar ha caducado.',
  'الشروط': 'Términos',
  'تعذر فتح الشروط. حاول مرة أخرى.':
      'No se pudieron abrir los términos. Inténtalo de nuevo.',
  'تعذر إرسال الدعوة بسبب رفض الصلاحية أو اختلاف وقت الجهاز.':
      'No se pudo enviar la invitación por permiso denegado o desfase horario del dispositivo.',
  'تعذر إرسال الدعوة. حاول مرة أخرى.':
      'No se pudo enviar la invitación. Inténtalo de nuevo.',
  'قام مالك الغرفة بمنعك من الكتابة في الدردشة.':
      'El propietario de la sala te bloqueó la escritura en el chat.',
  'سمح مالك الغرفة لك بالكتابة في الدردشة.':
      'El propietario de la sala te permitió escribir en el chat.',
  'تأهلت إلى المرحلة الخامسة النهائية!':
      '¡Te has clasificado para la quinta fase final!',
  'تأهل {player} إلى المرحلة الخامسة النهائية':
      '{player} se clasificó para la quinta fase final',
  'تحرّر حجز المواجهة': 'Se ha liberado la reserva del encuentro',
  'الهجوم متاح الآن': 'El ataque ya está disponible',
  'الهدف بعيد عنك — اقترب حتى عشرة أمتار ثم اهجم':
      'El objetivo está demasiado lejos — acércate a menos de 10 metros y ataca',
  'التفت نحو الهدف — تحرّك خطوة في اتجاهه ثم اهجم':
      'Gira hacia el objetivo — da un paso en su dirección y ataca',
  'حجز المواجهة': 'Reservar encuentro',
  'علم النفس والعلوم السلوكية': 'Psicología y ciencias del comportamiento',
  'لا يمكنك فتح الميكروفون لوحدك في الغرفة.':
      'No puedes activar el micrófono cuando estás solo en la sala.',
  'أصبحت وحدك في الغرفة، تم إيقاف القناة الصوتية.':
      'Estás solo en la sala; el canal de voz se ha desactivado.',
  'اختر قسم علم النفس السلوكي': 'Elegir sección de psicología',
  'الذكاء الاصطناعي والحاسوب': 'Inteligencia Artificial e Informática',
  'شامل — كل أقسام علم النفس': 'Todas las secciones — Psicología',
  'علم النفس السلوكي': 'Psicología conductual',
  'الشخصية والفروق الفردية': 'Personalidad y diferencias individuales',
  'العادات وتغيير السلوك': 'Hábitos y cambio de conducta',
  'التأثير والإقناع': 'Influencia y persuasión',
  'علم النفس المظلم والتلاعب': 'Psicología oscura y manipulación',
  'التحيزات المعرفية واتخاذ القرار': 'Sesgos cognitivos y toma de decisiones',
  'المشاعر والدافعية': 'Emociones y motivación',
  'علم النفس الاجتماعي': 'Psicología social',
  'اللاعب المختار غير صالح لهذه العملية.':
      'El jugador seleccionado no es válido para esta acción.',
  'هذا التأثير ما يزال نشطاً الآن.': 'Este efecto sigue activo ahora mismo.',
  'الحد الأقصى للاعبين في جزيرة الظلام 4 لاعبين. حوّل لاعبين إضافيين إلى متفرجين أو اطرد بوتاً أولاً.':
      'Isla Oscura admite un máximo de 4 jugadores activos. Pasa jugadores a espectador o expulsa a un bot primero.',
  'جارٍ إرسال أمر بدء المباراة.':
      'Enviando la solicitud para iniciar la partida.',
  'لا يمكن تغيير وضع المتفرج أثناء المباراة الجارية.':
      'No se puede cambiar el modo espectador mientras la partida está en curso.',
  'انتظر ثانيتين ثم اهجم': 'Espera dos segundos y luego ataca',
  'عكس الاتجاه': 'Darse la vuelta',
  'تواجه الأمام الآن': 'Ahora miras hacia adelante',
  'تواجه الخلف الآن': 'Ahora miras hacia atrás',
  'انتهى الاشتباك': 'El enfrentamiento ha terminado',
  'بدأ الاشتباك مع {runner}، اسحب للأسفل للهجوم':
      'Enfrentamiento iniciado con {runner}, desliza hacia abajo para atacar',
  'اشتبك الحارس مع {runner}!': '¡El Guardián ha interceptado a {runner}!',
  'الهارب {runner} تلقّى الضربة {strike}':
      'El fugitivo {runner} recibió el golpe {strike}',
  'أنقذت {runner} ونقلته إلى المنطقة الآمنة':
      'Rescataste a {runner} y lo moviste a la zona segura',
  'تم إنقاذ الهارب {runner} إلى المنطقة الآمنة':
      'El fugitivo {runner} fue rescatado hacia la zona segura',
  'اختفى {player} لمدة دقيقة': '{player} activó la invisibilidad durante 1 minuto',
  'فعّل {player} زيادة السرعة لمدة دقيقتين':
      '{player} activó el aumento de velocidad durante 2 minutos',
  'اكتمل الحد الأقصى للاعبين في هذه المباراة':
      'Se alcanzó el número máximo de jugadores para esta partida',
  'لا يوجد بوت متاح للاستبدال الآن':
      'No hay ningún bot disponible para reemplazar ahora',
  'لا يمكن تنفيذ الاستبدال لهذا اللاعب الآن':
      'Este jugador no puede ser reemplazado en este momento',
  'المباراة قيد التشغيل بالفعل': 'La partida ya está en curso',
  'لا يمكن إضافة بوت أثناء المباراة الجارية':
      'No se puede añadir un bot durante la partida en curso',
  'لا يمكن إزالة بوت أثناء المباراة الجارية':
      'No se puede quitar un bot durante la partida en curso',
  'لم يتم العثور على البوت المطلوب': 'No se encontró el bot solicitado',
  'هذا البوت غير محظور في هذه الغرفة': 'Este bot no está bloqueado en esta sala',
  'الغرفة ممتلئة ولا يمكن إضافة المزيد':
      'La sala está llena y no admite más participantes',
  'تعذر الانضمام إلى المباراة ببيانات غير صالحة':
      'No se pudo unir a la partida con datos no válidos',
  'هذا التأثير مفعل لديك بالفعل': 'Este efecto ya está activo para ti',
  'يجب الانضمام إلى الغرفة أولاً': 'Debes unirte a la sala primero',
  'رسالة غير صالحة من الخادم': 'Mensaje no válido recibido del servidor',
  'اضغط مرتين لإلغاء فتح الصندوق':
      'Toca dos veces para cancelar la apertura del suministro',
  'الأمام': 'Adelante',
  'الخلف': 'Atrás',
  'الموقع: المنطقة {region}، {distance} متر، الاتجاه: {direction}':
      'Ubicación: zona {region}, {distance} m, dirección: {direction}',
  'تهدئة الهجوم: {seconds} ثانية': 'Enfriamiento de ataque: {seconds} s',
  'أنت الهارب الوحيد في هذه المرحلة':
      'Eres el único fugitivo en esta fase',
  'لا يوجد تأثير مفعّل حالياً': 'No hay ningún efecto activo ahora',
  'فك قفل صندوق الإمداد': 'Desbloquear caja de suministro',
  'تأثير السرعة مفعّل': 'Efecto de velocidad activo',
  'تأثير الاختفاء مفعّل': 'Efecto de invisibilidad activo',
  'سطح اللعب الكامل بالإيماءات': 'Superficie de juego por gestos',
  'اسحب بإصبع للعب، وبإصبعين للاستعلام وعكس الاتجاه، وانقر مرتين أو اضغط مطولاً للتنفيذ.':
      'Desliza un dedo para jugar, dos dedos para consultar y girar, o toca dos veces y mantén pulsado para actuar.',
  'اضغط مطولاً لفتح صندوق الإمداد':
      'Mantén pulsado para abrir la caja de suministro',
  'جارٍ فك القفل... {percent}%': 'Desbloqueando... {percent}%',
  'إصبع واحد: الحركة والبطاقات والوضع':
      '1 dedo: Movimiento, cartas y cambio de modo',
  'إصبعان: رادار · رفاق · عكس اتجاه · حجز/تأثير':
      '2 dedos: Radar · Compañeros · Giro · Duelo/Efecto',
  'نقر مرتين: قراءة الحالة · ضغط مطول: فتح الإمداد':
      'Doble toque: Leer estado · Mantener: Abrir suministro',
  'اسحب للأسفل أو انقر مرتين للنزول من الطائرة':
      'Desliza hacia abajo o toca dos veces para saltar del avión',
  'اشتباك! لا تستطيع الحركة. هجمتك المضادة تردّ الحارس 5 أمتار — اسحب للأسفل للهجوم':
      '¡Atrapado! No puedes moverte. Tu contraataque empuja a la guardiana 5 metros atrás — desliza hacia abajo para atacar',
  'أمسكت بـ {runner} في الاشتباك! اسحب للأسفل للهجوم':
      '¡Has atrapado a {runner} en combate! Desliza hacia abajo para atacar',
  'نجحت الهجمة المضادة! اندفع الحارس 5 أمتار للخلف وانفك الاشتباك':
      '¡Contraataque exitoso! La guardiana retrocedió 5 metros y se rompió el enfrentamiento',
  'أصابك الهارب! تراجعت 5 أمتار للخلف وانفك الاشتباك':
      '¡El fugitivo te golpeó! Retrocediste 5 metros y terminó el enfrentamiento',
  'فكّ {runner} الاشتباك بهجمة مضادة!':
      '¡{runner} se liberó con un contraataque!',
  'دليل الإيماءات السريع': 'Guía rápida de gestos',
  'إصبع واحد: أعلى وأسفل ويسار حسب الوضع، ويمين لتبديل الدفاع والهجوم. إصبعان: أعلى للرادار، أسفل للرفاق أو التأثير، يسار لعكس الاتجاه، يمين لحجز المواجهة أو وقت التأثير. نقر مرتين لقراءة الحالة، وضغط مطول لفتح صندوق الإمداد عند الاقتراب.':
      'Un dedo: arriba, abajo e izquierda actúan según el modo, derecha cambia entre defensa y ataque. Dos dedos: arriba para radar, abajo para aliados o efecto, izquierda gira en tu sitio, derecha reserva duelo o consulta tiempo de efecto. Doble toque lee estado; mantener abre una caja cercana.',
  'نقر مرتين: قراءة الحالة · ضغط مطول: الإمداد أو الدليل':
      'Doble toque: Leer estado · Mantener: Suministro o Guía',
  'كرة الهدف لعبة رياضية صوتية سريعة، تُلعب 1 ضد 1 أو 2 ضد 2 (ويمكن اللعب ضد بوت). الهدف هو تسجيل عدد الأهداف المطلوب قبل الخصم أو تحقيق أعلى نتيجة في نمط الأهداف الحرة عبر رمي الكرة في اتجاه يعجز المدافع عن صده بالصوت.':
      'Goalball es un rápido duelo deportivo sonoro 1 contra 1 o 2 contra 2 (o contra un bot). Alcanza los goles objetivo antes que tu rival, o termina arriba en Goles libres, lanzando la pelota donde no pueda interceptarla por sonido.',
  'قبل البدء والأدوار والفرق': 'Antes de empezar, roles y equipos',
  'يبدأ المالك المباراة في الفردي عند وجود لاعبين نشطين فقط (أو لاعب وبوت عادي أو صعب)، وفي وضع الفرق 2 ضد 2 عند وجود أربعة لاعبين نشطين مع اختيار الزميل. كل عضو زائد يفعّل وضع المتفرج أو يحوّله المالك دون التأثير في الدردشة الصوتية، كما يستطيع المالك استبدال لاعب منقطع بمتفرج مؤهل.':
      'El propietario inicia 1 contra 1 con solo dos jugadores activos (o uno contra bot normal/difícil), o modo equipos 2 contra 2 con cuatro jugadores activos eligiendo compañero. Quien sobre activa espectador sin afectar el chat de voz, y el propietario puede sustituir desconectados.',
  'أنماط المباراة واللعب في نفس الجهة': 'Modos de partida y mismo lado',
  'يمكن للمالك اختيار سقف أهداف (3 أو 5 أو 7 أو 10 أهداف) أو نمط الأهداف الحرة المؤقت من 1 إلى 30 دقيقة. في النمط القياسي يلعب الطرف الأول من اليسار والطرف الثاني من اليمين، أما عند تفعيل «اللعب في نفس الجهة» (اليمنى أو اليسرى) فيتشارك الطرفان نفس جهة التحضير ويرميان كرة الوسط نحو الاتجاه المعاكس لها.':
      'Elige límite de goles (3, 5, 7 o 10) o Goles libres cronometrados de 1 a 30 minutos. En modo estándar el Lado 1 juega desde la izquierda y el Lado 2 desde la derecha; activando Mismo lado (Derecha o Izquierda), ambos preparan en ese lado y lanzan al centro hacia el lado opuesto.',
  'التحضير والرمي والدفاع ومهلة اللعب': 'Preparación, lanzamiento, defensa y reloj',
  'التحضير إلزامي قبل كل رمية ولا تُقبل الرمية بدونه. بعد إطلاق الكرة إلى الأعلى أو الأسفل أو الوسط، يسمع المدافع اتجاه الكرة صوتياً ويجب أن يسحب للصدّ نحو الاتجاه المطابق خلال نافذة الدفاع الأخيرة. لدى حامل الكرة مهلة 22 ثانية للرمي مع تحذير مسموع قبل نهايتها بـ 5 ثوانٍ، وإن انتهت تُرمى الكرة تلقائياً.':
      'Preparar antes de cada tiro es obligatorio. Tras lanzar Arriba, Abajo o Centro, quien defiende escucha la dirección y debe deslizar para bloquear en la ventana final. Hay un reloj de 22 segundos con aviso 5 segundos antes del tiro automático.',
  'الصوت والنطق وفقد الاتصال والنهاية': 'Audio, avisos de voz, cortes y final',
  'اللعبة مصممة بالصوتيات المجسمة أولاً دون كلام مزدحم أثناء الرالي؛ ومن أراد نطق التنبيهات الحرجة (الصد الخاطئ، تحذير 5 ثوانٍ، النتيجة، وفقد الاتصال) يفعّله من إعدادات التطبيق. عند انقطاع حامل الكرة تُحفظ الكرة باسمه 45 ثانية قبل الرمي التلقائي، ويمكن للجميع قراءة النتيجة أو الإيقاف المؤقت من إجراءات الغرفة. تنتهي المباراة عند بلوغ سقف الأهداف أو انتهاء الوقت في الأهداف الحرة مع إعلان الفوز والخسارة.':
      'Goalball prioriza el audio estéreo sin locución durante la jugada; los avisos críticos de voz son opcionales en Ajustes. Si quien tiene la pelota se desconecta, se conserva 45 segundos antes del tiro automático; marcador y pausa están en Acciones de sala.',
  'الاختصارات والإيماءات': 'Atajos y gestos',
  'لأسرع استجابة لحظية، أوقف TalkBack أو VoiceOver قبل بدء اللعب لأن اللعبة تعتمد على سحبات إصبع واحد المباشرة بدقة مليمترية تمنع التباس قوس الإصبع.\nالنمط القياسي (تحضير ثم رمي): الطرف الأول (اليسار) يسحب لليسار للتحضير ثم يرمي لليمين (الوسط) أو للأعلى أو للأسفل. الطرف الثاني (اليمين) يسحب لليمين للتحضير ثم يرمي لليسار (الوسط) أو للأعلى أو للأسفل.\nنمط نفس الجهة: يسحب اللاعبان نحو الجهة المختارة (اليسرى أو اليمنى) للتحضير، ثم نحو الجهة المعاكسة لرمي الوسط أو للأعلى أو للأسفل.\nالصدّ الدفاعي: اسحب للأعلى لصدّ كرة الأعلى، وللأسفل لصدّ كرة الأسفل، ولجهتك الدفاعية المعاكسة لرمي الوسط (يمين الأول يصدّه الثاني يساراً، ويسار الثاني يصدّه الأول يميناً، وفي نفس الجهة يُصدّ بالاتجاه المعاكس للجهة المشتركة).\nلا توجد إيماءات إصبعين على الهاتف في كرة الهدف؛ لقراءة النتيجة أو إيقاف المباراة افتح قائمة إجراءات الغرفة.\nللوحة المفاتيح الخارجية: السهم الأسفل يرمي للأسفل أو يصد للأسفل، والسهم الأعلى يرمي للأعلى أو يصد للأعلى؛ أما السهم الأيمن والأيسر فيتبعان جهتك للتحضير أولاً عند حمل الكرة (اليسار للأول واليمين للثاني، أو الجهة المختارة في نفس الجهة) ثم السهم المعاكس لرمي الوسط، وأثناء طيران الكرة يصدّان في الاتجاه نفسه مباشرة.':
      'Para respuesta instantánea, desactiva TalkBack o VoiceOver antes de jugar porque el campo lee deslizamientos de un dedo calibrados al milímetro.\nModo estándar (preparar y lanzar): Lado 1 (izquierda) desliza a la izquierda para preparar y lanza a la derecha (Centro), arriba o abajo; Lado 2 (derecha) desliza a la derecha y lanza a la izquierda (Centro), arriba o abajo.\nModo mismo lado: ambos preparan hacia el lado elegido (Izquierda o Derecha) y lanzan Centro al lado opuesto o arriba/abajo.\nDefensa: desliza arriba contra alto, abajo contra bajo y hacia tu borde opuesto contra Centro (la derecha del J1 se bloquea a la izquierda, la izquierda del J2 a la derecha, y en mismo lado al opuesto del lado compartido).\nNo hay gestos de dos dedos en el teléfono en Goalball; abre Acciones de sala para el marcador o la pausa.\nTeclado externo: Flecha Abajo lanza o bloquea abajo y Flecha Arriba lanza o bloquea arriba; Flecha Izquierda y Flecha Derecha siguen tu lado para preparar primero al tener el balón (Izquierda para Lado 1, Derecha para Lado 2 o el lado elegido en Mismo lado) y luego la opuesta lanza al Centro, mientras que en vuelo bloquean al instante en esa dirección.',
  '99 لعبة بطاقات استراتيجية صوتية تعتمد على الحساب السريع والضغط على الخصوم. في دورك تلعب بطاقة لتغيير المجموع المشترك بين اللاعبين؛ والهدف هو إصابة 33 أو 66 أو 99 بدقة لمعاقبة الآخرين دون تجاوز 99.':
      '99 es un juego estratégico de cartas sonoro basado en cálculo rápido y presión. En tu turno juegas una carta para cambiar el total común buscando clavar 33, 66 o 99 sin pasarte de 99.',
  'قبل بدء الجولة والفرق 2 ضد 2': 'Antes de empezar y equipos 2 contra 2',
  'يبدأ مالك الغرفة الجولة عند وجود لاعبين نشطين من 2 إلى 8 لاعبين، ويحدد نقاط البداية من 1 إلى 30 بالتساوي. عند وجود 4 لاعبين نشطين فقط يمكنه اختيار اللعب الفردي أو وضع الفرق 2 ضد 2 باختيار زميله؛ حيث يشترك الفريق في النقاط والخسارة ولا يتتالى دوران لنفس الفريق، وعند لعب Jack يتخطى المنافس التالي مباشرة إلى زميله.':
      'El propietario inicia con 2 a 8 jugadores activos y fija entre 1 y 30 puntos iniciales. Con 4 jugadores activos puede elegirse 2 contra 2: el equipo comparte puntos y pérdidas, nunca juega dos turnos seguidos y al usar J (Jack) salta al rival hacia tu compañero.',
  'اليد والدور ومهلة اللعب': 'Mano, turnos y límite de tiempo',
  'تحمل يد كل لاعب 3 بطاقات خاصة لا يراها غيره، وعند لعب أي بطاقة تصله بطاقة بديلة فوراً من الحزمة المكونة من 48 بطاقة (من دون Queen)، ويُعاد خلط الأوراق تلقائياً عند نفاد الحزمة. لدى اللاعب مهلة 22 ثانية للعب في دوره قبل تدخل الانتهاء التلقائي، بينما يرى ويسمع الجميع آخر بطاقة لُعبت والمجموع والدور.':
      'Cada jugador tiene 3 cartas privadas repuestas al instante desde una baraja de 48 cartas (sin Reinas) que se baraja sola al agotarse. El turno dura 22 segundos como máximo y todos ven y oyen la última carta jugada, el total y el turno.',
  'البطاقات العادية والخاصة': 'Cartas normales y especiales',
  'البطاقات 3 إلى 8 تضيف قيمتها مباشرة، وبطاقة 9 تحفظ المجموع دون تغيير، وبطاقة King تضيف 10. أما البطاقات الخاصة: Ace يضيف 1 أو 11 حسب اختيارك؛ بطاقة 10 تضيف 10 أو تطرح 10 بشرط ألا ينزل المجموع تحت الصفر؛ بطاقة 2 تضاعف المجموع عادة، لكنها تنصفه إذا كان المجموع زوجياً وأكبر من 49؛ بطاقة 4 تضيف 4 وتعكس اتجاه اللعب؛ وJack يضيف 10 ويتخطى اللاعب التالي.':
      'Las cartas 3 a 8 suman su valor, 9 deja el total igual (+0) y Rey suma 10. Especiales: As suma +1 o +11 a elegir; 10 suma +10 o resta -10 sin bajar nunca de 0; 2 duplica el total, o lo divide a la mitad si es par y mayor de 49; 4 suma +4 e invierte el sentido; J (Jack) suma +10 y salta al siguiente jugador.',
  '33 و66 و99 والعقوبات والفوز': 'Múltiplos 33, 66, 99, penalizaciones y victoria',
  'بلوغ 33 أو 66 بدقة يخصم نقطة واحدة من جميع الخصوم ويستمر اللعب، وبلوغ 99 بدقة يخصم نقطتين من جميع الخصوم وتنتهي الجولة. بالمقابل، تجاوز 33 أو 66 يخصم نقطة واحدة من المتجاوز، وتجاوز 99 يخصم نقطتين (أو 3 نقاط إذا كان التجاوز ببطاقة 2) ثم تنتهي الجولة. كل من يصل رصيده إلى صفر يُقصى، وآخر لاعب أو فريق متبقٍ هو الفائز.':
      'Clavar 33 o 66 resta 1 punto a los rivales y continúa; clavar 99 resta 2 puntos a los rivales y cierra la ronda. Superar 33 o 66 te cuesta 1 punto; pasarte de 99 cuesta 2 puntos (o 3 puntos si fue con un 2) y cierra la ronda. Llegar a cero elimina y gana el último sobreviviente o equipo.',
  'البوتات والمتفرجون وإدارة الغرفة': 'Bots, espectadores y gestión de sala',
  'يستطيع المالك قبل البدء إضافة بوت عادي أو صعب، واستبدال لاعب منقطع، أو إيقاف الجولة مؤقتاً واستئنافها مع حفظ المجموع والأدوار. المتفرجون يستمعون ويشاهدون الجو العام دون أن تدخل نقاطهم أو أوراقهم في اللعب.':
      'Antes de comenzar, el propietario puede añadir un bot normal o difícil, reemplazar desconectados o pausar conservando total y turnos. Los espectadores escuchan y observan sin puntos ni cartas.',
  'لعب البطاقات: في دورك اضغط على أي بطاقة من بطاقاتك الثلاث لتنفيذها فوراً؛ وعند اختيار Ace أو 10 تظهر نافذة لاختيار +1/+11 أو +10/-10 (مع إخفاء -10 تلقائياً إذا كان المجموع أقل من 10).\nالإيماءات السريعة (بإصبع واحد عند إيقاف قارئ الشاشة، أو بإصبعين عند تشغيل TalkBack / VoiceOver) لقراءة الحالة دون تغيير البطاقة أو الدور:\nالسحب للأعلى: يعلن اسم اللاعب الذي عليه الدور الآن.\nالسحب لليمين: يعلن المجموع المشترك الحالي.\nالسحب لليسار: يعلن نقاط جميع اللاعبين أو الفريقين.\nللوحة المفاتيح الخارجية: استعمل الأرقام 1 و2 و3 للعب البطاقة الأولى أو الثانية أو الثالثة في يدك (وللاختيار داخل نافذة Ace أو 10)، وسهم الأعلى لمعرفة الدور، وسهم اليمين للمجموع الحالي، وسهم اليسار لنقاط الجميع.':
      'Jugar cartas: en tu turno toca cualquiera de tus 3 cartas; As y 10 muestran opciones +1/+11 o +10/-10 (-10 se oculta si el total es menor de 10).\nGestos de consulta (1 dedo sin lector de pantalla, o 2 dedos con TalkBack / VoiceOver activo) sin gastar el turno:\nDeslizar arriba: anuncia de quién es el turno.\nDeslizar a la derecha: anuncia el total común actual.\nDeslizar a la izquierda: anuncia los puntos de todos.\nTeclado externo: pulsa 1, 2 o 3 para jugar la primera, segunda o tercera carta (y elegir en As o 10), Flecha Arriba para el turno, Flecha Derecha para el total actual y Flecha Izquierda para todas las puntuaciones.',
  'فكرة اللعبة والبدء:\nمواجهة حماسية بنظام 1 ضد 1 (أو ضد بوت عادي أو صعب) أو 2 ضد 2 تلقائياً عند وجود 4 مشاركين نشطين. يختار المالك نقاط الفوز المطلوبة قبل البدء (1 للموت المفاجئ، 3، 5 قياسي، أو 10 للتحدي الماراثوني)، ويستطيع الأعضاء الإضافيون متابعة الصوت والتعليقات كمتفرجين.\n\nقواعد الجولة والمؤقت والانقطاع:\nمدة كل جولة 10 ثوانٍ فقط لاختيار حركتك: الحجر يهزم المقص، والمقص يهزم الورقة، والورقة تهزم الحجر.\nالتعادل لا يمنح نقاطاً وتُعاد الجولة فوراً. وإن لم تختر قبل انتهاء 10 ثوانٍ، يختار الخادم لك حركة عشوائية تلقائياً.\nإذا تجاهل الجميع 3 جولات متتالية تتوقف المباراة تلقائياً، وعند انقطاع لاعب ينتظره الخادم 25 ثانية مع تجميد المؤقت، كما يمكن للمالك الإيقاف المؤقت أو الاستبدال في أي وقت.\n\nوضع الفرق 2 ضد 2 والحرب النفسية:\nيلعب أربعة مشاركين في فريقين بمبارزتين متوازيتين في كل جولة: الفوز بمبارزتك يمنح نقطة لفريقك، والتعادل لا يمنح شيئاً، وانتهاء الوقت يُخسر صاحبه مبارزته فقط دون الإضرار بزميله.\nإذا اختار الزميلان نفس الحركة يُعلن «تزامن!»، وإذا بلغ الفريقان هدف الفوز معاً تبدأ جولة ذهبية يحسمها أول فريق يحرز نقطة.\nالغرفة الصوتية مفتوحة أثناء اللعب: الخداع وقراءة خصمك صوتياً جزء مشروع من اللعب حتى لحظة الكشف.\n\nالاختصارات والإيماءات:\nاختيار الحركة: اضغط زر حجر أو ورقة أو مقص خلال مهلة 10 ثوانٍ.\nإيماءات قراءة الحالة (تعمل بإصبع واحد عند إيقاف قارئ الشاشة، وبإصبعين عند تشغيل TalkBack / VoiceOver):\n• السحب لليمين أو للأعلى: سماع نتيجة المباراة الحالية بالأرقام وهدف الفوز.\n• السحب لليسار: سماع رقم الجولة الحالية والجولات المتبقية.\n• السحب للأسفل: أثناء الاختيار يسمع الوقت المتبقي واختيارك، وبعد حسم الجولة يسمع تفاصيل الجولة السابقة ومن فاز بها.\n• للوحة المفاتيح الخارجية: اضغط 1 أو R للحجر، و2 أو P للورقة، و3 أو S للمقص؛ واستعمل السهم الأيمن أو الأعلى للنتيجة، والسهم الأيسر للجولة، والسهم الأسفل لحالة الجولة أو نتيجتها السابقة.':
      'Idea e inicio:\nDuelos rápidos 1 contra 1 (o contra bot normal/difícil), o 2 contra 2 automático con 4 participantes activos. El propietario elige la meta (1 muerte súbita, 3, 5 estándar o 10 maratón) y el resto escucha como espectador.\n\nRondas, reloj y cortes:\nCada turno dura 10 segundos: Piedra vence a Tijera, Tijera a Papel y Papel a Piedra.\nLos empates repiten ronda sin puntos. Sin elección en 10 s, el servidor elige al azar.\nTres rondas ignoradas detienen la partida, las desconexiones pausan 25 segundos el reloj y el propietario puede pausar o sustituir en todo momento.\n\nModo 2 contra 2 y guerra psicológica:\nCuatro jugadores compiten en dos duelos paralelos: ganar da 1 punto al equipo, el empate nada y agotar el tiempo solo hace perder tu propio duelo.\nElegir lo mismo que tu compañero anuncia «¡Sincro!», y empatar en la meta abre ronda de oro al primer punto.\nLa sala de voz sigue abierta: despistar y leer al rival forma parte del juego hasta revelar.\n\nAtajos y gestos:\nElegir jugada: toca Piedra, Papel o Tijera dentro de los 10 segundos.\nGestos de estado (1 dedo sin lector de pantalla, o 2 dedos con TalkBack / VoiceOver activo):\n• Deslizar a la derecha o arriba: escucha marcador actual y meta.\n• Deslizar a la izquierda: escucha ronda actual y rondas restantes.\n• Deslizar abajo: al elegir, tiempo restante y jugada elegida; tras resolver, resumen y ganador previo.\n• Teclado externo: pulsa 1 o R para Piedra, 2 o P para Papel, 3 o S para Tijera; Flecha Derecha o Arriba para el marcador, Flecha Izquierda para la ronda y Flecha Abajo para el estado o resultado previo.',
  'قواعد صراع العباقرة:\n\n1. اللاعبون والمجالات: تتسع المباراة من 2 إلى 4 متسابقين (بما في ذلك البوتات)، ويختار المالك المجال قبل البدء: المالية الشخصية والاستثمار، أو تحدي اللغات (بالعربية أو الإنجليزية أو الفرنسية أو الإسبانية)، أو علم النفس والعلوم السلوكية (شامل أو أحد مساراته الثمانية)، أو الذكاء الاصطناعي والحاسوب.\n2. مهلة القراءة والإجابة: عند ظهور كل سؤال تُمنح 5 ثوانٍ أولاً لقراءة السؤال فقط قبل فتح الخيارات، ثم يبدأ مؤقت الإجابة المختار (15 أو 20 ثانية)، وتُقرأ الأسئلة والنتائج تلقائياً عبر الصوت الداخلي أو قارئ الشاشة.\n3. تتناسب أرواح البقاء مع عدد الأسئلة: 10 جولات (4 أرواح) · 15 جولة (5 أرواح) · 20 جولة (6 أرواح) · 25 جولة (7 أرواح) · 30 جولة (8 أرواح).\n4. الاحتساب والإقصاء: الإجابة الصحيحة تحافظ على أرواحك دون زيادة أو نقصان، بينما الإجابة الخاطئة أو انتهاء الوقت تخصم روحاً واحدة، ومن يصل رصيده إلى صفر يُقصى نهائياً.\n5. سلسلة العودة: خلال الجولات المحددة فقط، إذا أجاب لاعب أو فريق ناقص الأرواح 4 إجابات صحيحة متتالية يستعيد روحاً واحدة بحد أقصى رصيد البداية، والمُقصى لا يعود.\n6. جولات الحسم (لا تعادل): إذا انتهت الجولات مع تساوٍ في الصدارة تبدأ جولات حسم متواصلة حتى يبقى فائز واحد فقط، وفيها تتوقف ميزة استعادة الأرواح.\n7. وضع الفرق 2 ضد 2 والخصوصية: عند وجود 4 متسابقين يتناوب عضوا كل فريق في مواجهات ثنائية متقاطعة بأرواح مشتركة وسلسلة عودة جماعية، وتُخفى الأسئلة والخيارات كلياً عن الزميلين المنتظرَين حتى يأتي دورهما، كما لا يرى المتفرج ولا يسمع أي سؤال أو نتيجة وتبقى له المحادثة الصوتية فقط.\n\nالاختصارات والإيماءات:\n• الإجابة على السؤال: اضغط أحد الخيارات الثلاثة فور انتهاء ثواني القراءة الخمس.\n• إيماءات التحكم الصوتية (تعمل بإصبع واحد عند إيقاف قارئ الشاشة، وبإصبعين عند تشغيل TalkBack / VoiceOver):\n• السحب لليسار: إعادة قراءة نص السؤال والخيارات الثلاثة صوتياً بالكامل.\n• السحب للأسفل: معرفة الوقت المتبقي للقراءة أو للإجابة.\n• السحب للأعلى: معرفة أرواح البقاء لجميع اللاعبين أو الفريقين وحالة سلسلة العودة.\n• السحب لليمين: معرفة رقم الجولة الحالية أو حالة جولة الحسم.\n• للوحة المفاتيح الخارجية: اضغط 1 أو 2 أو 3 لاختيار الإجابة بعد ثواني القراءة، والسهم الأيسر لإعادة قراءة السؤال والخيارات، والأسفل للوقت المتبقي، والأعلى للأرواح وسلسلة العودة، والأيمن لرقم الجولة.':
      'Reglas de Choque de Genios:\n\n1. Jugadores y temas: Participan de 2 a 4 concursantes (bots incluidos). El propietario elige Finanzas personales e Inversión, Desafío de idiomas (árabe, inglés, francés o español), Psicología aplicada (completa o una de sus 8 ramas) o IA y Computación.\n2. Lectura y reloj: Cada pregunta da 5 segundos de lectura previa antes de mostrar opciones y luego inicia el reloj elegido (15 o 20 segundos), leído automáticamente por voz integrada o lector.\n3. Vidas de supervivencia: 10 rondas (4 vidas) · 15 rondas (5 vidas) · 20 rondas (6 vidas) · 25 rondas (7 vidas) · 30 rondas (8 vidas).\n4. Puntuación y eliminación: Acertar conserva tus vidas intactas; fallar o agotar tiempo resta 1 vida y llegar a cero elimina de la partida.\n5. Racha de regreso: Solo durante las rondas regulares, 4 aciertos seguidos recuperan +1 vida (hasta el máximo inicial); los eliminados no regresan.\n6. Rondas decisivas (sin empates): En caso de empate al final, siguen preguntas decisivas continuas hasta quedar un único ganador, sin recuperar vidas.\n7. Equipos 2 contra 2 y privacidad: Con 4 jugadores los compañeros alternan duelos cruzados con vidas y racha compartidas; preguntas y opciones se ocultan al compañero en espera y los espectadores solo oyen el chat general.\n\nAtajos y gestos:\n• Responder: toca una de las 3 opciones tras los 5 segundos de lectura.\n• Gestos por voz (1 dedo sin lector de pantalla, o 2 dedos con TalkBack / VoiceOver activo):\n• Deslizar a la izquierda: vuelve a leer por voz toda la pregunta y las 3 opciones.\n• Deslizar abajo: anuncia el tiempo restante de lectura o respuesta.\n• Deslizar arriba: anuncia las vidas actuales de todos y la racha de regreso.\n• Deslizar a la derecha: anuncia el número de ronda o el estado decisivo.\n• Teclado externo: pulsa 1, 2 o 3 para elegir respuesta tras la lectura, Flecha Izquierda para releer pregunta y opciones, Flecha Abajo para el tiempo restante, Flecha Arriba para vidas y racha, y Flecha Derecha para la ronda.',
};
