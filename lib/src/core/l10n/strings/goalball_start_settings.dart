// -*- coding: utf-8 -*-
/// مفاتيح إعدادات بدء مباراة كرة الهدف وشاشة الإعدادات.
///
/// **لماذا ملفّ مستقلّ؟** كانت هذه الكتلة في نهاية خرائط `*DarkIsland`، وهذه
/// الخرائط تُبثّ **متأخّرة** في `_catalog`، فتغلب الخريطةَ التي **تملك** المفتاح.
/// وقد وقع الاختطاف فعلًا: `'اختر زميلك في الفريق'` يملكه `*RockPaperScissors`،
/// فاختطفت نسختُها في `*DarkIsland` القيمةَ الإسبانية وغيّرت نصّ شاشة
/// «حجر ورقة مقص» بلا أن يطلبه أحد. فنُقلت الكتلة إلى خريطة تخصّها، وتُبثّ
/// **مبكّرًا** بعد `*Goalball` — فيفوز المالك دائمًا، وهو عرف هذا المستودع:
/// «المتخصّص يُكمل ما لا يملكه غيره، ولا يُصحّح غيره».
///
/// القياس ٢٠٢٦-٠٩-٢٦: `tool/check_l10n_key_collisions.mjs` (مُدخلات ٥٦٩٤⟶٥٦٨٥)
/// و`probe_block_owners.py` (صفر مفاتيح مُعرَّفة مرّتين داخل لغتها).
library;

const englishGoalballStartSettings = {
  'إعدادات بدء المباراة': 'Match Start Settings',
  'نمط المباراة': 'Match Mode',
  'وضع الفرق': 'Team Mode',
  'تنظيم الفرق': 'Organize Teams',
  // **لا تُكرَّر مفاتيح يملكها غيرك.** أُضيفت هنا ثلاث نسخ مكرّرة خطأً مع
  // كتلة مفاتيح كرة الهدف، وكانت تلك الخريطة تُبثّ متأخّرة فتختطف قيمة غيرها:
  //   * `'رجوع'` يملكه `english` — والقيمة متطابقة، فلا أثر.
  //   * `'اختر زميلك في الفريق'` يملكه `englishRockPaperScissors` — والإسبانية اختلفت
  //     (`Elige a tu compañero` ⟶ `... de equipo`)، فظهر نصّ جديد في شاشة
  //     «حجر ورقة مقص» بلا أن يطلبه أحد.
  //   * `'• مواجهة 1 ضد 1 حماسية وسريعة.\n'` يملكه `englishCoverageFixes` — والقيمة متطابقة.
  // حُذفت النسخ الثلاث ٢٠٢٦-٠٩-٢٦. القياس: `tool/check_l10n_key_collisions.mjs`.
  'الزميل: {name}': 'Teammate: {name}',
  'لم يتم الاختيار': 'Not selected',
  'لا يمكن تنظيم الفريق بهذا العدد من اللاعبين.': 'Cannot organize team with this number of players.',
  'دورك لترمي': 'Your turn to throw',
  'دورك لتصد': 'Your turn to block',
  '{p1} و {p2}': '{p1} and {p2}',
  '\u0644\u064A\u0633 \u062F\u0648\u0631\u0643.': 'Not your turn.',
  '{p1} \u0648{p2}': '{p1} and {p2}',
  'team_mode_requires_4': 'Team mode requires exactly 4 players.',
  // **حُذفت من `*DarkIsland` ثلاثة مفاتيح ميتة** تخصّ نظام «إزالة المايك بالخُمول» الذي
  // أُزيل من الشيفرة: لا مستدعِيَ لها في `lib/` كلّه (طُوبق النصّ كاملاً)،
  // وترويسة `agora_token_worker/test/room_presence_timeline_test.mjs` تمنع
  // بقايا نصّه في المعاجم الثلاثة — وقد كانت تكسر ذلك الحارس. والحاشية أدناه
  // تشرح لماذا بدا الفراغ مغلقاً وهو قائم.
  // **مفاتيح كانت ناقصة فعلاً.** والحاشية التي أُضيفت قبلها ترجمت
  // `'إعدادات بدء المباراة'` والنصّ المنادى عليه في الكود `'إعدادات المباراة'` —
  // فبدا الفراغ مغلقاً وهو قائم. و`tool/check_all_strings_covered.py` هو الذي
  // أظهره: 11 مفتاحاً بلا ترجمة في اللغات الثلاث.
  'عدد الدقائق': 'Number of minutes',
  'مدة الأهداف الحرة من 1 إلى 30 دقيقة.':
      'Free-goals duration must be between 1 and 30 minutes.',
  'الحد الأقصى هو ثلاثين دقيقة': 'The maximum is 30 minutes',
  'يرجى من اللاعبين الزائدين تفعيل وضع المتفرج قبل بدء المباراة (الحد الأقصى 4 لاعبين).':
      'Please ask the extra players to switch to spectator mode before starting the match (maximum 4 players).',
  'إعدادات المباراة': 'Match settings',
  'وضع الفريق يتطلب 4 لاعبين بالضبط.':
      'Team mode requires exactly 4 players.',
  'أهداف حرة ({minutes} دقائق)': 'Free goals ({minutes} minutes)',
  'اللعب في نفس الجهة': 'Play on the same side',
  'نفس الجهة (اليمنى)': 'Same side (right)',
  'نفس الجهة (اليسرى)': 'Same side (left)',
  'وضع الفرق (2 ضد 2)': 'Team mode (2 vs 2)',
  'زميل الفريق': 'Teammate',
  'مستوى أصوات النظام والتنبيهات': 'System and alert volume',
  'مستوى أصوات النظام يضبط ما تسمعه من المنصّة نفسها: تنبيهات فقدان الاتصال واستعادته، وطرق الباب، وفتح المايك وإغلاقه، ودخول الأعضاء وخروجهم، والرسائل. وهو مستقلّ عن مستوى المحادثات، فإسكات الآخرين لا يُسكت تنبيهات الاتصال.':
      'System volume controls what you hear from the platform itself: connection lost and restored alerts, knocking, opening and closing the mic, members joining and leaving, and messages. It is independent of the conversation volume, so muting others does not silence connection alerts.',
  'وضع الفرق يحتاج أربعة لاعبين نشطين وتحديد زميلك.':
      'Team mode requires 4 active players and selecting your teammate.',
  'تبديل الدور: الآن {playerOne} ضد {playerTwo}.':
      'Turn switched: now {playerOne} against {playerTwo}.',
  'انتهت المباراة بفوز فريق {name}.':
      'Match finished, team {name} won.',
};

const frenchGoalballStartSettings = {
  'إعدادات بدء المباراة': 'Paramètres de début de match',
  'نمط المباراة': 'Mode de match',
  'وضع الفرق': 'Mode en équipe',
  'تنظيم الفرق': 'Organiser les équipes',
  // **لا تُكرَّر مفاتيح يملكها غيرك.** أُضيفت هنا ثلاث نسخ مكرّرة خطأً مع
  // كتلة مفاتيح كرة الهدف، وكانت تلك الخريطة تُبثّ متأخّرة فتختطف قيمة غيرها:
  //   * `'رجوع'` يملكه `french` — والقيمة متطابقة، فلا أثر.
  //   * `'اختر زميلك في الفريق'` يملكه `frenchRockPaperScissors` — والإسبانية اختلفت
  //     (`Elige a tu compañero` ⟶ `... de equipo`)، فظهر نصّ جديد في شاشة
  //     «حجر ورقة مقص» بلا أن يطلبه أحد.
  //   * `'• مواجهة 1 ضد 1 حماسية وسريعة.\n'` يملكه `frenchCoverageFixes` — والقيمة متطابقة.
  // حُذفت النسخ الثلاث ٢٠٢٦-٠٩-٢٦. القياس: `tool/check_l10n_key_collisions.mjs`.
  'الزميل: {name}': 'Coéquipier : {name}',
  'لم يتم الاختيار': 'Non sélectionné',
  'لا يمكن تنظيم الفريق بهذا العدد من اللاعبين.': 'Impossible d\'organiser l\'équipe avec ce nombre de joueurs.',
  'دورك لترمي': 'À vous de lancer',
  'دورك لتصد': 'À vous de bloquer',
  '{p1} و {p2}': '{p1} et {p2}',
  '\u0644\u064A\u0633 \u062F\u0648\u0631\u0643.': "Ce n'est pas votre tour.",
  '{p1} \u0648{p2}': '{p1} et {p2}',
  'team_mode_requires_4': 'Le mode équipe nécessite exactement 4 joueurs.',
  // **حُذفت من `*DarkIsland` ثلاثة مفاتيح ميتة** تخصّ نظام «إزالة المايك بالخُمول» الذي
  // أُزيل من الشيفرة: لا مستدعِيَ لها في `lib/` كلّه، وترويسة
  // `room_presence_timeline_test.mjs` تمنع بقايا نصّه في المعاجم الثلاثة.
  // **مفاتيح كانت ناقصة فعلاً.** والحاشية التي أُضيفت قبلها ترجمت
  // `'إعدادات بدء المباراة'` والنصّ المنادى عليه في الكود `'إعدادات المباراة'` —
  // فبدا الفراغ مغلقاً وهو قائم.
  'عدد الدقائق': 'Nombre de minutes',
  'مدة الأهداف الحرة من 1 إلى 30 دقيقة.':
      'La durée des buts libres doit être comprise entre 1 et 30 minutes.',
  'الحد الأقصى هو ثلاثين دقيقة': 'Le maximum est de 30 minutes',
  'يرجى من اللاعبين الزائدين تفعيل وضع المتفرج قبل بدء المباراة (الحد الأقصى 4 لاعبين).':
      'Veuillez demander aux joueurs supplémentaires de passer en mode spectateur avant de commencer le match (4 joueurs maximum).',
  'إعدادات المباراة': 'Paramètres du match',
  'وضع الفريق يتطلب 4 لاعبين بالضبط.':
      'Le mode équipe nécessite exactement 4 joueurs.',
  'أهداف حرة ({minutes} دقائق)': 'Buts libres ({minutes} minutes)',
  'اللعب في نفس الجهة': 'Jouer du même côté',
  'نفس الجهة (اليمنى)': 'Même côté (droite)',
  'نفس الجهة (اليسرى)': 'Même côté (gauche)',
  'وضع الفرق (2 ضد 2)': 'Mode équipe (2 contre 2)',
  'زميل الفريق': 'Coéquipier',
  'مستوى أصوات النظام والتنبيهات': 'Volume du système et des alertes',
  'مستوى أصوات النظام يضبط ما تسمعه من المنصّة نفسها: تنبيهات فقدان الاتصال واستعادته، وطرق الباب، وفتح المايك وإغلاقه، ودخول الأعضاء وخروجهم، والرسائل. وهو مستقلّ عن مستوى المحادثات، فإسكات الآخرين لا يُسكت تنبيهات الاتصال.':
      'Le volume du système contrôle ce que vous entendez de la plateforme elle-même : alertes de perte et de rétablissement de la connexion, frappes à la porte, ouverture et fermeture du micro, entrée et sortie des membres, et messages. Il est indépendant du volume des conversations : couper les autres ne coupe pas les alertes de connexion.',
  'وضع الفرق يحتاج أربعة لاعبين نشطين وتحديد زميلك.':
      'Le mode équipe nécessite 4 joueurs actifs et la sélection de votre coéquipier.',
  'تبديل الدور: الآن {playerOne} ضد {playerTwo}.':
      'Tour changé : maintenant {playerOne} contre {playerTwo}.',
  'انتهت المباراة بفوز فريق {name}.':
      'Match terminé, l\'équipe de {name} a gagné.',
};

const spanishGoalballStartSettings = {
  'إعدادات بدء المباراة': 'Configuración de inicio del partido',
  'نمط المباراة': 'Modo de partido',
  'وضع الفرق': 'Modo de equipo',
  'تنظيم الفرق': 'Organizar equipos',
  // **لا تُكرَّر مفاتيح يملكها غيرك.** أُضيفت هنا ثلاث نسخ مكرّرة خطأً مع
  // كتلة مفاتيح كرة الهدف، وكانت تلك الخريطة تُبثّ متأخّرة فتختطف قيمة غيرها:
  //   * `'رجوع'` يملكه `spanish` — والقيمة متطابقة، فلا أثر.
  //   * `'اختر زميلك في الفريق'` يملكه `spanishRockPaperScissors` — والإسبانية اختلفت
  //     (`Elige a tu compañero` ⟶ `... de equipo`)، فظهر نصّ جديد في شاشة
  //     «حجر ورقة مقص» بلا أن يطلبه أحد.
  //   * `'• مواجهة 1 ضد 1 حماسية وسريعة.\n'` يملكه `spanishCoverageFixes` — والقيمة متطابقة.
  // حُذفت النسخ الثلاث ٢٠٢٦-٠٩-٢٦. القياس: `tool/check_l10n_key_collisions.mjs`.
  'الزميل: {name}': 'Compañero: {name}',
  'لم يتم الاختيار': 'No seleccionado',
  'لا يمكن تنظيم الفريق بهذا العدد من اللاعبين.': 'No se puede organizar el equipo con este número de jugadores.',
  'دورك لترمي': 'Tu turno de lanzar',
  'دورك لتصد': 'Tu turno de bloquear',
  '{p1} و {p2}': '{p1} y {p2}',
  '\u0644\u064A\u0633 \u062F\u0648\u0631\u0643.': 'No es tu turno.',
  '{p1} \u0648{p2}': '{p1} y {p2}',
  'team_mode_requires_4': 'El modo de equipo requiere exactamente 4 jugadores.',
  // **حُذفت من `*DarkIsland` ثلاثة مفاتيح ميتة** تخصّ نظام «إزالة المايك بالخُمول» الذي
  // أُزيل من الشيفرة: لا مستدعِيَ لها في `lib/` كلّه، وترويسة
  // `room_presence_timeline_test.mjs` تمنع بقايا نصّه في المعاجم الثلاثة.
  // **مفاتيح كانت ناقصة فعلاً.** والحاشية التي أُضيفت قبلها ترجمت
  // `'إعدادات بدء المباراة'` والنصّ المنادى عليه في الكود `'إعدادات المباراة'` —
  // فبدا الفراغ مغلقاً وهو قائم.
  'عدد الدقائق': 'Número de minutos',
  'مدة الأهداف الحرة من 1 إلى 30 دقيقة.':
      'La duración de los goles libres debe estar entre 1 y 30 minutos.',
  'الحد الأقصى هو ثلاثين دقيقة': 'El máximo es de 30 minutos',
  'يرجى من اللاعبين الزائدين تفعيل وضع المتفرج قبل بدء المباراة (الحد الأقصى 4 لاعبين).':
      'Pide a los jugadores adicionales que activen el modo espectador antes de empezar el partido (máximo 4 jugadores).',
  'إعدادات المباراة': 'Ajustes del partido',
  'وضع الفريق يتطلب 4 لاعبين بالضبط.':
      'El modo de equipo requiere exactamente 4 jugadores.',
  'أهداف حرة ({minutes} دقائق)': 'Goles libres ({minutes} minutos)',
  'اللعب في نفس الجهة': 'Jugar en el mismo lado',
  'نفس الجهة (اليمنى)': 'Mismo lado (derecha)',
  'نفس الجهة (اليسرى)': 'Mismo lado (izquierda)',
  'وضع الفرق (2 ضد 2)': 'Modo de equipo (2 contra 2)',
  'زميل الفريق': 'Compañero de equipo',
  'مستوى أصوات النظام والتنبيهات': 'Volumen del sistema y de las alertas',
  'مستوى أصوات النظام يضبط ما تسمعه من المنصّة نفسها: تنبيهات فقدان الاتصال واستعادته، وطرق الباب، وفتح المايك وإغلاقه، ودخول الأعضاء وخروجهم، والرسائل. وهو مستقلّ عن مستوى المحادثات، فإسكات الآخرين لا يُسكت تنبيهات الاتصال.':
      'El volumen del sistema controla lo que oyes de la propia plataforma: avisos de pérdida y restablecimiento de la conexión, llamadas a la puerta, apertura y cierre del micrófono, entrada y salida de miembros, y mensajes. Es independiente del volumen de las conversaciones, así que silenciar a los demás no silencia los avisos de conexión.',
  'وضع الفرق يحتاج أربعة لاعبين نشطين وتحديد زميلك.':
      'El modo de equipo requiere 4 jugadores activos y seleccionar a tu compañero.',
  'تبديل الدور: الآن {playerOne} ضد {playerTwo}.':
      'Turno cambiado: ahora {playerOne} contra {playerTwo}.',
  'انتهت المباراة بفوز فريق {name}.':
      'Partido terminado, ganó el equipo de {name}.',
};