# -*- coding: utf-8 -*-
"""
Script to append Spanish Batch 03 (es_0501 to es_0750 - 250 questions)
Distribution:
1. Habilidades de comunicación: 31 questions (es_0501 to es_0531)
2. Modismos y Proverbios: 31 questions (es_0532 to es_0562)
3. Gramática y Sintaxis: 31 questions (es_0563 to es_0593)
4. Ortografía y Acentuación: 31 questions (es_0594 to es_0624)
5. Dificultades y Trampas del idioma: 32 questions (es_0625 to es_0656)
6. Vocabulario y Registros de la lengua: 32 questions (es_0657 to es_0688)
7. Figuras retóricas y Estilística: 31 questions (es_0689 to es_0719)
8. Literatura y Cultura literaria: 31 questions (es_0720 to es_0750)
Total: 250 questions.
"""

import json

new_questions = [
  # --- 1. Habilidades de comunicación (31 questions: es_0501 to es_0531) ---
  {
    "id": "es_0501",
    "question": "¿Qué técnica de escucha activa consiste en resumir los puntos esenciales del interlocutor antes de responder?",
    "options": [
      "Reformulación o parafraseo",
      "Interrupción estratégica",
      "Monólogo reflexivo"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0502",
    "question": "En una conversación difícil, ¿cuál es el beneficio principal de formular preguntas abiertas?",
    "options": [
      "Limitar la charla a respuestas de sí o no",
      "Estimular la reflexión amplia y descubrir la perspectiva real del otro",
      "Forzar al interlocutor a admitir un error inmediatamente"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0503",
    "question": "En la teoría de la comunicación, ¿qué estudia la proxémica?",
    "options": [
      "La velocidad y el tono de la voz en un discurso público",
      "El significado de los gestos manuales al saludar",
      "El empleo del espacio físico personal y la distancia interpersonal entre los hablantes"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0504",
    "question": "¿Cuál es la característica definitoria del estilo de comunicación asertivo?",
    "options": [
      "Defender convicciones y derechos propios respetando plenamente los de los demás",
      "Imponer el criterio personal mediante argumentos rotundos y tono autoritario",
      "Aceptar pasivamente las órdenes ajenas para evitar cualquier desacuerdo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0505",
    "question": "¿En qué consiste la técnica de retroalimentación denominada «sándwich»?",
    "options": [
      "Repetir la misma crítica tres veces con distintas palabras",
      "Intercalar un comentario de mejora entre dos observaciones positivas",
      "Criticar a dos colaboradores simultáneamente para que compartan la culpa"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0506",
    "question": "En negociación según el modelo de Harvard, ¿qué representa la sigla MAAN (o BATNA en inglés)?",
    "options": [
      "Método Alternativo de Aceptación Negocial",
      "Manual de Acciones y Acuerdos Neutrales",
      "Mejor Alternativa a un Acuerdo Negociado"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0507",
    "question": "¿Cómo influye el contacto visual moderado y natural durante una presentación profesional?",
    "options": [
      "Transmite sinceridad, capta el interés y genera conexión con la audiencia",
      "Demuestra superioridad jerárquica frente a los asistentes",
      "Distrae al público del contenido visual proyectado"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0508",
    "question": "¿Qué principio comunicativo aconseja «separar a las personas del problema»?",
    "options": [
      "Ignorar las quejas individuales y concentrarse solo en los beneficios de la empresa",
      "Tratar a los interlocutores con empatía y respeto mientras se analizan los desacuerdos objetivamente",
      "Expulsar de la reunión a los miembros conflictivos antes del debate"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0509",
    "question": "¿Qué efecto provoca cruzar los brazos con el ceño fruncido mientras otro expone su idea?",
    "options": [
      "Indica concentración mental máxima y acuerdo absoluto",
      "Demuestra relajación muscular y disposición empática",
      "Proyecta una actitud de cierre, escepticismo o rechazo inconsciente"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0510",
    "question": "¿Cuál es la función del denominado «gancho inicial» (hook) en la apertura de un discurso?",
    "options": [
      "Atrapar la atención de la audiencia mediante una historia, pregunta intrigante o dato relevante",
      "Exponer detalladamente todas las conclusiones en el primer minuto",
      "Agradecer nominalmente a cada uno de los asistentes en la sala"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0511",
    "question": "¿En qué consiste la validación emocional durante una conversación empática?",
    "options": [
      "Darle la razón al otro aunque sus argumentos sean comprobadamente falsos",
      "Reconocer y legitimar los sentimientos del interlocutor sin juzgarlos precipitadamente",
      "Ofrecer soluciones técnicas antes de que el otro termine de desahogarse"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0512",
    "question": "¿Qué componente del lenguaje no verbal abarca la entonación, el ritmo, el volumen y las pausas?",
    "options": [
      "La cronémica",
      "La kinesia facial",
      "La paralingüística"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0513",
    "question": "¿Cuál es la mejor manera de manejar una objeción injustificada en una reunión de trabajo?",
    "options": [
      "Escucharla serenamente, indagar el motivo subyacente y responder con hechos verificables",
      "Elevar la voz para descalificar inmediatamente la credibilidad del objetor",
      "Fingir sordera y continuar leyendo la presentación sin hacer pausas"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0514",
    "question": "En comunicación escrita corporativa, ¿qué ventaja ofrece el uso de la estructura piramidal invertida?",
    "options": [
      "Obligar al lector a llegar al final para descubrir el asunto principal",
      "Presentar el mensaje clave al principio para que se comprenda de inmediato",
      "Adornar el texto con abundante retórica antes de dar los datos"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0515",
    "question": "¿Qué define a una microexpresión facial según los estudios de Paul Ekman?",
    "options": [
      "Un gesto exagerado ensayado conscientemente para engañar",
      "Una mueca que solo dura varios minutos de forma sostenida",
      "Una manifestación involuntaria y ultrarrápida que revela una emoción genuina oculta"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0516",
    "question": "¿Cuál de las siguientes fórmulas ejemplifica un mensaje emitido «en primera persona» (mensaje yo)?",
    "options": [
      "«Me siento preocupado cuando los informes llegan fuera de plazo porque retrasa nuestro equipo»",
      "«Tú siempre eres un irresponsable y nunca cumples con tus obligaciones»",
      "«Todo el mundo sabe que tú no sabes trabajar en equipo»"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0517",
    "question": "En la teoría de la comunicación intercultural de Edward T. Hall, ¿qué caracteriza a las culturas de «alto contexto»?",
    "options": [
      "La información se transmite casi exclusivamente mediante documentos explícitos y directos",
      "Gran parte del significado recae en las relaciones, las normas implícitas y las señales no verbales",
      "Las palabras se interpretan en su sentido literal estricto sin matices emocionales"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0518",
    "question": "¿Cuál es la función principal de los silencios estratégicos en la oratoria?",
    "options": [
      "Disimular que el orador ha olvidado por completo el hilo de su intervención",
      "Permitir que la audiencia consulte sus teléfonos móviles tranquilamente",
      "Dar peso dramático a una idea clave y permitir que el público la asimile y reflexione"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0519",
    "question": "¿Qué error comunicativo consiste en juzgar la validez de un argumento basándose en quién lo emite y no en su lógica?",
    "options": [
      "Falacia ad hominem",
      "Falacia de falsa dicotomía",
      "Petición de principio"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0520",
    "question": "¿Cómo se describe la técnica del «disco rayado» en el entrenamiento en asertividad?",
    "options": [
      "Cambiar constantemente de opinión para confundir al adversario",
      "Repetir con serenidad y firmeza la postura propia sin dejarse manipular ni alterar",
      "Gritar una consigna al unísono para acallar las réplicas del interlocutor"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0521",
    "question": "¿Qué riesgo comunicativo entraña el exceso de tecnicismos y jerga especializada ante una audiencia general?",
    "options": [
      "Que la audiencia admire demasiado el conocimiento del ponente",
      "Que el discurso resulte excesivamente breve y simple",
      "Crear una barrera de incomprensión y distanciar al público del mensaje"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0522",
    "question": "¿Qué significa aplicar una «comunicación no violenta» (CNV) según Marshall Rosenberg?",
    "options": [
      "Expresar observaciones objetivas, sentimientos, necesidades y peticiones concretas sin reproches",
      "Evitar cualquier conversación difícil para garantizar una paz aparente",
      "Ceder incondicionalmente a las exigencias del otro para mantener la concordia"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0523",
    "question": "En un equipo multidisciplinario, ¿qué favorece una comunicación horizontal fluida?",
    "options": [
      "Obligar a que cualquier mensaje pase por tres niveles de aprobación jerárquica",
      "Canales de diálogo directos, transparencia en la información y confianza mutua",
      "Sancionar a quienes sugieran mejoras a proyectos de otros departamentos"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0524",
    "question": "¿Qué papel desempeña el «efecto primacía» en una exposición oral?",
    "options": [
      "Garantiza que la última palabra pronunciada sea la más recordada por todos",
      "Determina que los datos intermedios tengan mayor credibilidad científica",
      "Hace que las primeras impresiones e informaciones iniciales condicionen fuertemente el juicio global"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0525",
    "question": "¿Qué técnica retórica consiste en anticipar las posibles objeciones del oyente y refutarlas antes de que las plantee?",
    "options": [
      "Prolepsis o anticipación",
      "Digresión temática",
      "Anacoluto voluntario"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0526",
    "question": "Al redactar un correo electrónico formal, ¿cuál es la función primordial del asunto o «subject»?",
    "options": [
      "Incluir saludos cordiales y buenos deseos para el fin de semana",
      "Sintetizar con precisión y brevedad el objetivo o contenido del mensaje",
      "Dejarlo en blanco para despertar la curiosidad del destinatario"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0527",
    "question": "¿Qué actitud demuestra una persona que practica la «escucha selectiva»?",
    "options": [
      "Toma notas meticulosas de todo lo que escucha para cotejar fuentes",
      "Adapta su postura corporal con respeto total hacia cualquier opinión",
      "Presta atención solo a la información que confirma sus prejuicios e ignora el resto"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0528",
    "question": "¿Qué distingue a una pregunta «cerrada» de una «abierta»?",
    "options": [
      "La cerrada admite respuestas breves y delimitadas (como sí, no o un dato), mientras la abierta invita a la elaboración",
      "La cerrada solo puede responderse en voz baja y la abierta en tono alto",
      "La cerrada se usa en la radio y la abierta exclusivamente en cartas formales"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0529",
    "question": "¿Cuál es la recomendación fundamental para gestionar el miedo escénico ante un auditorio?",
    "options": [
      "Mirar al techo fijamente durante toda la conferencia sin pestañear",
      "Preparar a fondo el contenido, practicar técnicas de respiración diafragmática y focalizarse en aportar valor",
      "Aprenderse el texto de memoria palabra por palabra para no improvisar nada"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0530",
    "question": "En dinámica de grupos, ¿qué es la «facilitación» en una reunión de toma de decisiones?",
    "options": [
      "La imposición de la solución favorita del jefe sin permitir objeciones",
      "La cancelación de la reunión ante la primera señal de discrepancia",
      "La moderación neutral que ayuda a estructurar el diálogo y alcanzar acuerdos compartidos"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0531",
    "question": "¿Qué indica el término «comunicación fática» según Roman Jakobson?",
    "options": [
      "Aquel mensaje cuyo fin exclusivo es abrir, verificar o prolongar el contacto comunicativo (como «¿hola?», «¿me oyes?»)",
      "El mensaje poético centrado en la belleza formal del enunciado",
      "El lenguaje normativo utilizado en los códigos penales y tratados jurídicos"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Habilidades de comunicación"
  },

  # --- 2. Modismos y Proverbios (31 questions: es_0532 to es_0562) ---
  {
    "id": "es_0532",
    "question": "¿Qué significa la expresión popular «hacerse el sueco»?",
    "options": [
      "Aprender lenguas escandinavas con rapidez",
      "Desentenderse de algo o fingir que no se oye ni se comprende",
      "Viajar al norte de Europa durante el invierno"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0533",
    "question": "¿Qué origen histórico tiene la frase «poner una pica en Flandes» para referirse a una hazaña sumamente difícil?",
    "options": [
      "Una competencia deportiva medieval entre caballeros españoles y flamencos",
      "La construcción de molinos hidráulicos en los Países Bajos por ingenieros hispanos",
      "El enorme esfuerzo logístico y militar de la Monarquía Hispánica para enviar tropas a los Países Bajos"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0534",
    "question": "¿En qué situación se utiliza la locución «a buenas horas, mangas verdes»?",
    "options": [
      "Cuando una ayuda o solución llega demasiado tarde, cuando ya no resulta de utilidad",
      "Al celebrar la llegada puntual y victoriosa de refuerzos militares",
      "Cuando comienza la temporada de cosecha de hortalizas primaverales"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0535",
    "question": "¿Qué transmite el refrán «El que mucho abarca, poco aprieta»?",
    "options": [
      "Quien abraza con fuerza a sus familiares recibe mucho cariño",
      "Quien intenta realizar muchas actividades simultáneas rara vez logra hacerlas bien",
      "Es aconsejable comprar mercancía al por mayor para ahorrar costos"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0536",
    "question": "¿Qué significa la locución «dormirse en los laureles»?",
    "options": [
      "Descansar bajo la sombra de un árbol aromático en verano",
      "Perder la memoria debido a largas horas de insomnio",
      "Descuidar el esfuerzo o la preparación tras haber obtenido un triunfo inicial"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0537",
    "question": "¿Qué expresa la frase hecha «meterse en camisa de once varas»?",
    "options": [
      "Complicarse la vida interviniendo en asuntos ajenos o desproporcionadamente difíciles",
      "Confeccionar una prenda de vestir con medidas excesivas por error",
      "Aceptar un trabajo modesto con el fin de adquirir experiencia laboral"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0538",
    "question": "¿Qué enseña el dicho tradicional «Cría cuervos y te sacarán los ojos»?",
    "options": [
      "Las aves rapaces exigen cuidados rigurosos en cautiverio",
      "La ingratitud de quien responde con daño o desprecio a los beneficios recibidos",
      "Es peligroso aventurarse en bosques despoblados al anochecer"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0539",
    "question": "¿Qué significa la expresión «dar gato por liebre»?",
    "options": [
      "Alimentar a los animales domésticos con carne de caza menor",
      "Hacer un trueque equitativo y acordado entre dos comerciantes",
      "Engañar a alguien ofreciéndole un producto o servicio de calidad muy inferior a la prometida"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0540",
    "question": "¿Qué aconseja el refrán «Agua que no has de beber, déjala correr»?",
    "options": [
      "No inmiscuirse en asuntos o beneficios que a uno no le corresponden ni le interesan",
      "Evitar el desperdicio del agua potable cerrando bien los grifos",
      "Purificar siempre el agua corriente antes de utilizarla en la cocina"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0541",
    "question": "¿Qué alude la frase «irse por los cerros de Úbeda»?",
    "options": [
      "Emprender una excursión montañosa en la provincia de Jaén",
      "Desviarse del tema central de conversación perdiéndose en digresiones inútiles",
      "Escalar posiciones políticas con rapidez y determinación"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0542",
    "question": "¿Qué significa el modismo «estar entre la espada y la pared»?",
    "options": [
      "Disfrutar de una posición ventajosa y protegida en un duelo",
      "Contar con el respaldo incondicional de los aliados",
      "Encontrarse en una situación crítica sin vía de escape y obligado a tomar una decisión difícil"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0543",
    "question": "¿Qué sentencia el refrán «Zapatero a tus zapatos»?",
    "options": [
      "Cada persona debe opinar y ocuparse únicamente de las materias que conoce y domina",
      "Es indispensable lucir calzado lustrado en recepciones oficiales",
      "Los artesanos deben cobrar precios justos por su trabajo manual"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0544",
    "question": "¿Qué significa la locución «no dejar títere con cabeza»?",
    "options": [
      "Construir marionetas de madera para espectáculos infantiles",
      "Criticar, destrozar o sancionar a todos los miembros de un grupo sin excepción",
      "Perder el control de las facultades mentales por estrés excesivo"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0545",
    "question": "¿A qué se refiere la expresión «cantar las cuarenta» a alguien?",
    "options": [
      "Interpretar un repertorio de baladas tradicionales en una fiesta",
      "Felicitar calurosamente a un colega al cumplir cuatro décadas de vida",
      "Decirle a una persona las verdades sin rodeos, reprochándole claramente su mala conducta"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0546",
    "question": "¿Qué ilustra el refrán «De tal palo, tal astilla»?",
    "options": [
      "Que los hijos o descendientes suelen heredar las cualidades, defectos o rasgos de sus progenitores",
      "Que la madera de pino arde mejor que la madera de roble",
      "Que los árboles centenarios proporcionan la mejor leña para el invierno"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0547",
    "question": "¿Qué significa la frase «tirar la casa por la ventana»?",
    "options": [
      "Realizar obras de demolición integral en un edificio antiguo",
      "Gastar dinero sin tasa ni reparo con motivo de un festejo extraordinario",
      "Vender todas las pertenencias para mudarse de país apresuradamente"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0548",
    "question": "¿Qué significa «ser el cabeza de turco»?",
    "options": [
      "Ejercer de líder supremo en una expedición por Oriente Próximo",
      "Llevar un sombrero de corte oriental en un desfile folclórico",
      "Cargar injustamente con las culpas o el castigo por los errores cometidos por otros"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0549",
    "question": "¿Qué moraleja encierra el proverbio «Quien siembra vientos, recoge tempestades»?",
    "options": [
      "Quien promueve discordias, rencores o malas acciones sufrirá graves y desastrosas consecuencias",
      "La meteorología marina es impredecible durante el otoño",
      "Las técnicas de navegación a vela exigen conocer los rumbos del viento"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0550",
    "question": "¿Qué significa la expresión «hacer castillos en el aire»?",
    "options": [
      "Pilotar avionetas acrobáticas en competiciones internacionales",
      "Forjarse ilusiones fantásticas y proyectos carentes de base real",
      "Diseñar rascacielos vanguardistas con materiales ultraligeros"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0551",
    "question": "¿Qué significa «quemarse las pestañas»?",
    "options": [
      "Acercarse imprudentemente a una fogata en el campo",
      "Padecer una afección oftalmológica por el humo",
      "Estudiar o leer con extraordinaria dedicación y esfuerzo durante muchas horas"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0552",
    "question": "¿Qué aconseja el adagio «A caballo regalado no le mires el diente»?",
    "options": [
      "Aceptar los obsequios con agradecimiento sin buscarles defectos ni tasarlos",
      "Comprobar siempre la salud dental de los equinos antes de comprarlos",
      "Rechazar regalos valiosos para no contraer deudas de gratitud"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0553",
    "question": "¿Qué significa el modismo «tomar el pelo» a alguien?",
    "options": [
      "Cortar el cabello a tijera en una peluquería profesional",
      "Burlarse de una persona de forma amistosa o engañarla con una broma",
      "Mostrar desprecio absoluto hacia las opiniones de un colega"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0554",
    "question": "¿Qué significa la locución «echar leña al fuego»?",
    "options": [
      "Calentar una estancia encendiendo la chimenea con troncos secos",
      "Organizar una barbacoa campestre para los amigos",
      "Avivar una disputa, resentimiento o polémica con palabras o actos provocadores"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0555",
    "question": "¿Qué subraya el refrán «El hábito no hace al monje»?",
    "options": [
      "Las apariencias externas o la vestimenta no definen la verdadera naturaleza moral de una persona",
      "Los religiosos deben adquirir sus vestiduras en sastrerías autorizadas",
      "Las costumbres cotidianas se adquieren con la repetición constante"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0556",
    "question": "¿Qué significa «tener la sartén por el mango»?",
    "options": [
      "Preparar tortillas en una cocina profesional",
      "Estar en situación de dominar por completo un asunto y controlar las decisiones",
      "Sufrir una quemadura leve por manipular utensilios calientes"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0557",
    "question": "¿Qué expresa el refrán «Ojos que no ven, corazón que no siente»?",
    "options": [
      "Las dolencias cardíacas suelen cursar sin síntomas visuales previos",
      "La ceguera física incrementa la capacidad de empatía hacia los demás",
      "Aquello de lo que no se tiene constancia o no se presencia directamente no causa aflicción ni pena"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0558",
    "question": "¿Qué significa la frase «costar un ojo de la cara»?",
    "options": [
      "Tener un precio exorbitantemente elevado o exigir un sacrificio desmedido",
      "Provocar lesiones oculares permanentes por radiación solar",
      "Exigir un examen visual riguroso para renovar la licencia de conducir"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0559",
    "question": "¿Qué advierte la máxima «En boca cerrada no entran moscas»?",
    "options": [
      "Conviene tapar los alimentos para evitar contaminaciones biológicas",
      "Es muy prudente callar para evitar equivocaciones, indiscreciones o problemas",
      "Los bostezos prolongados resultan antihigiénicos en lugares cerrados"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0560",
    "question": "¿Qué significa la locución «poner los puntos sobre las íes»?",
    "options": [
      "Aprender caligrafía gótica con pluma estilográfica",
      "Corregir faltas ortográficas en un examen de primaria",
      "Aclarar las cosas con exactitud y firmeza sin dejar lugar a dudas ni ambigüedades"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0561",
    "question": "¿Qué proclama el dicho «A rey muerto, rey puesto»?",
    "options": [
      "Que nadie es imprescindible y los puestos o cargos se reemplazan rápidamente tras quedar vacantes",
      "Las dinastías hereditarias mantienen la estabilidad del Estado medieval",
      "Los monarcas deben ser enterrados con honores solemnes de Estado"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0562",
    "question": "¿Qué significa «tirar la toalla» en sentido figurado?",
    "options": [
      "Hacer limpieza en un vestuario deportivo",
      "Rendirse, abandonar una lucha o desistir de un proyecto ante las dificultades",
      "Lanzar un desafío formal a un competidor en el ring"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },

  # --- 3. Gramática y Sintaxis (31 questions: es_0563 to es_0593) ---
  {
    "id": "es_0563",
    "question": "¿Cuál de las siguientes oraciones requiere obligatoriamente el modo subjuntivo en la proposición subordinada?",
    "options": [
      "Sé con certeza que ellos llegan hoy en el primer vuelo",
      "Consta en las actas oficiales que el presupuesto ya fue aprobado",
      "Dudo mucho que ellos lleguen a tiempo con este temporal de nieve"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0564",
    "question": "En la frase «Juan es listo», el adjetivo «listo» con el verbo «ser» significa:",
    "options": [
      "Inteligente, perspicaz o ingenioso",
      "Preparado para salir en este momento exacto",
      "Terminado o concluido formalmente"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0565",
    "question": "¿Cuál es la diferencia de sentido entre «estar atento» y «ser atento»?",
    "options": [
      "Son sinónimos idénticos e intercambiables en todos los contextos",
      "«Estar atento» alude a prestar atención momentánea; «ser atento» describe a una persona cortés y educada",
      "«Estar atento» significa ser antipático; «ser atento» significa estar dormido"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0566",
    "question": "¿Qué función sintáctica desempeña el segmento subrayado en «María entregó las llaves [a su vecina]»?",
    "options": [
      "Complemento directo",
      "Complemento circunstancial de lugar",
      "Complemento indirecto"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0567",
    "question": "¿Cuál de las siguientes frases presenta un régimen preposicional correcto según la norma culta?",
    "options": [
      "Ella se acordó de que hoy vencía el plazo de entrega",
      "Ella se acordó que hoy vencía el plazo de entrega",
      "Ella acordó de que hoy vencía el plazo de entrega"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0568",
    "question": "¿En cuál de estas oraciones se utiliza una perífrasis verbal de probabilidad o conjetura?",
    "options": [
      "Debes estudiar con regularidad si quieres aprobar",
      "Deben de ser las cinco de la tarde porque ya se pone el sol",
      "Tengo que reparar el motor de la lancha antes del sábado"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0569",
    "question": "¿Qué tipo de «se» aparece en la oración «Se venden apartamentos con vistas al mar»?",
    "options": [
      "«Se» reflexivo directo",
      "«Se» deponente pronominal",
      "«Se» de pasiva refleja"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0570",
    "question": "¿Cuál es la forma imperativa culta de segunda persona del plural (vosotros) para el verbo «callarse»?",
    "options": [
      "Callaos",
      "Callaros",
      "Cállense"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0571",
    "question": "En la frase «El autor cuya novela leí ganó el galardón», la palabra «cuya» funciona como:",
    "options": [
      "Pronombre personal de objeto directo",
      "Determinante posesivo relativo concordado con «novela»",
      "Adverbio de modo enfático"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0572",
    "question": "¿Cuál de las siguientes oraciones contiene una proposición subordinada adverbial concesiva?",
    "options": [
      "Iremos a la playa tan pronto como salga el sol radiante",
      "Trabajamos incansablemente para que el proyecto concluyera a tiempo",
      "Aunque llueva torrencialmente, saldremos a cumplir con nuestro deber"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0573",
    "question": "¿Qué valor aspectual aporta la perífrasis «llevar + gerundio» (por ejemplo: «Lleva viviendo aquí tres años»)?",
    "options": [
      "Acción que comenzó en el pasado y continúa desarrollándose en el presente",
      "Acción inminente a punto de producirse",
      "Acción concluida de forma brusca e imprevista"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0574",
    "question": "¿Cuál es la concordancia verbal correcta con el sujeto compuesto «Tanto el director como la subdirectora [...]»?",
    "options": [
      "ha firmado el acuerdo",
      "han firmado el acuerdo",
      "estuvo firmando el acuerdo"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0575",
    "question": "En la oración «Se vive bien en este pueblo», ¿qué tipo de estructura gramatical tenemos?",
    "options": [
      "Oración pasiva analítica con complemento agente",
      "Oración recíproca con sujeto múltiple",
      "Oración impersonal con «se»"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0576",
    "question": "¿Cuál es el participio irregular del verbo «romper» en el español estándar?",
    "options": [
      "Roto",
      "Rompido",
      "Rompiente"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0577",
    "question": "En la frase «Le di un libro a Carmen y se lo agradeció», ¿a qué sustituye el pronombre «lo»?",
    "options": [
      "A Carmen",
      "Al libro que le fue entregado",
      "Al verbo dar"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0578",
    "question": "¿Cuál es el valor gramatical de la preposición «por» en «El cuadro fue pintado por Velázquez»?",
    "options": [
      "Indica destino o meta futura",
      "Expresa causa u origen temporal",
      "Introduce el complemento agente en una construcción pasiva"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0579",
    "question": "¿Cuál de estas formas verbales corresponde al pretérito pluscuamperfecto de subjuntivo?",
    "options": [
      "Hubiera o hubiese amado",
      "Habría o habríamos amado",
      "Haya o hayamos amado"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0580",
    "question": "¿Qué tipo de pronombre es «nadie» en la oración «Nadie sabe la respuesta correcta»?",
    "options": [
      "Pronombre demostrativo neutro",
      "Pronombre indefinido con sentido negativo",
      "Pronombre relativo especificativo"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0581",
    "question": "¿Cuál de las siguientes combinaciones de pronombres enclíticos con imperativo es la ortográficamente correcta?",
    "options": [
      "Comprameló",
      "Cómpramelo",
      "Cómpraselo tú"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0582",
    "question": "¿Qué función cumple el conector «sin embargo» en un párrafo?",
    "options": [
      "Conector adversativo o contraargumentativo que introduce una limitación a la idea previa",
      "Conector causal que expone el motivo fundamental del enunciado anterior",
      "Conector temporal que indica simultaneidad de acciones"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0583",
    "question": "¿Cuál de las siguientes oraciones condicionales expresa una condición irreal en el pasado?",
    "options": [
      "Si tienes dudas ahora, consúltame de inmediato",
      "Si hubieras estudiado con constancia, habrías aprobado el examen",
      "Si estudiaras más a menudo, sacarías mejores calificaciones"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0584",
    "question": "En el sintagma «un café con leche muy caliente», ¿qué categoría gramatical tiene la palabra «muy»?",
    "options": [
      "Adjetivo calificativo explicativo",
      "Sustantivo común en aposición",
      "Adverbio de grado o cantidad que modifica a «caliente»"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0585",
    "question": "¿Cuál de los siguientes verbos rige obligatoriamente la preposición «en» cuando significa 'tener fundamento'?",
    "options": [
      "Consistir (consistir en)",
      "Depender (depender en)",
      "Carecer (carecer en)"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0586",
    "question": "¿Qué figura sintáctica se produce en «A Juan le gusta la música clásica»?",
    "options": [
      "«Juan» es el sujeto y «la música clásica» es el complemento directo",
      "«La música clásica» es el sujeto gramatical que concuerda con «gusta»",
      "Es una oración impersonal sin sujeto admisible"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0587",
    "question": "¿Cuál de estas oraciones presenta un verbo transitivo en uso pleno?",
    "options": [
      "El atleta corrió rápidamente por el parque",
      "El sol brillaba con intensidad en el horizonte",
      "El arquitecto diseñó los planos del nuevo hospital"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0588",
    "question": "¿Cuál es la forma correcta del presente de subjuntivo para la primera persona de «caber»?",
    "options": [
      "Yo quepa",
      "Yo caba",
      "Yo quepo"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0589",
    "question": "En la frase «Se lo dije claramente», ¿por qué el pronombre de tercera persona de complemento indirecto es «se» y no «le»?",
    "options": [
      "Porque 'se' concuerda en plural con el destinatario",
      "Por alomorfia disimilatoria histórica para evitar la cacofonía ante el pronombre «lo»",
      "Porque 'se' es un refuerzo enfático opcional"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0590",
    "question": "¿Cuál de las siguientes oraciones contiene una subordinada sustantiva en función de sujeto?",
    "options": [
      "Vi que las luces estaban apagadas",
      "Deseo que tengas un feliz viaje",
      "Me alegra mucho que hayas venido a visitarnos"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0591",
    "question": "¿Qué expresa la perífrasis «echarse a + infinitivo» (como «se echó a llorar»)?",
    "options": [
      "Comienzo súbito y repentino de una acción (aspecto incoativo)",
      "Finalización gradual y solemne de un proceso",
      "Obligación moral impuesta por una autoridad superior"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0592",
    "question": "¿Cuál es el plural normativo del término compuesto «guardabosques»?",
    "options": [
      "Los guardabosque",
      "Los guardabosques",
      "Los guardasbosques"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0593",
    "question": "¿Cuál de las siguientes frases presenta un uso correcto de las preposiciones «a» y «de» con verbos de movimiento?",
    "options": [
      "Vengo a Barcelona hacia París en tren",
      "Iba de compras para el supermercado sin dinero",
      "Viajó de Madrid a Sevilla en menos de tres horas"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },

  # --- 4. Ortografía y Acentuación (31 questions: es_0594 to es_0624) ---
  {
    "id": "es_0594",
    "question": "¿Por qué lleva tilde la palabra «país»?",
    "options": [
      "Para marcar un hiato formado por vocal abierta átona y vocal cerrada tónica",
      "Porque es una palabra llana terminada en consonante distinta de n o s",
      "Por tratarse de una excepción diacrítica obligatoria"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0595",
    "question": "¿Cuál de las siguientes palabras compuestas está acentuada correctamente según las normas de la RAE?",
    "options": [
      "Decimoséptimo",
      "Decimosétimo",
      "Decimoséptimo sin tilde"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0596",
    "question": "¿En cuál de las siguientes oraciones la palabra «dé» debe llevar tilde diacrítica?",
    "options": [
      "El vestido es de seda natural traída de Oriente",
      "Espero que el médico le dé una solución eficaz a su dolencia",
      "Viene de una familia respetable y trabajadora"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0597",
    "question": "¿Cuál de las siguientes opciones presenta una palabra esdrújula que siempre debe acentuarse?",
    "options": [
      "Cántaro",
      "Cantaré",
      "Cantaron"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0598",
    "question": "¿Cuál es la grafía correcta para el sustantivo que designa la acción de absorber?",
    "options": [
      "Absorción",
      "Absorcción",
      "Asorción"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0599",
    "question": "¿En cuál de estas frases «aún» lleva tilde diacrítica por ser equivalente a «todavía»?",
    "options": [
      "Aun los más escépticos aplaudieron el discurso",
      "No ha llegado aún el paquete que pedí por correo",
      "Aun con lluvia torrencial, fuimos a pasear"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_05100" if False else "es_0600",
    "question": "¿Cuál de las siguientes palabras contiene un dígrafo con «cc» correcto en español?",
    "options": [
      "Infección",
      "Afección",
      "Ambas opciones son ortográficamente correctas"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0601",
    "question": "¿Por qué la palabra «tiovivo» no lleva tilde?",
    "options": [
      "Porque es una palabra llana terminada en vocal y sus formantes perdieron el acento originario al unirse",
      "Porque los términos procedentes de nombres propios jamás se acentúan",
      "Porque contiene un hiato decreciente inacentuable"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0602",
    "question": "¿Cuál de las siguientes oraciones emplea adecuadamente la coma vocativa?",
    "options": [
      "Camarero traiga la cuenta por favor",
      "Camarero, traiga la cuenta, por favor",
      "Camarero traiga, la cuenta por favor"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0603",
    "question": "¿Cuál de los siguientes términos está correctamente escrito con hache intercalada?",
    "options": [
      "Zanahoria",
      "Zanaoria",
      "Zanahorria"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0604",
    "question": "¿En qué caso el adverbio «solo» y los pronombres demostrativos (este, ese, aquel) llevan tilde según la Ortografía de la RAE de 2010 y su ratificación de 2023?",
    "options": [
      "Obligatoriamente en todos los textos académicos y jurídicos",
      "La regla general es escribirlos sin tilde, admitiéndose solo de forma optativa si el autor percibe riesgo real de ambigüedad",
      "Jamás se permite ponerles tilde bajo ninguna circunstancia, considerándose falta ortográfica grave"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0605",
    "question": "¿Cuál es la grafía correcta para el adjetivo relativo al corazón y los vasos sanguíneos?",
    "options": [
      "Cardiovascular",
      "Cardio-vascular",
      "Cardiovasvular"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0606",
    "question": "¿Por qué la palabra «examen» no lleva tilde, pero «exámenes» sí la lleva?",
    "options": [
      "Porque 'examen' es extranjerismo y 'exámenes' es palabra patrimonial",
      "Porque 'examen' es llana terminada en 'n', mientras que 'exámenes' es esdrújula y las esdrújulas siempre llevan tilde",
      "Porque la letra equis anula la tilde en los sustantivos singulares"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0607",
    "question": "¿Cuál de los siguientes verbos terminados en «-bir» se escribe con «v» y es una conocida excepción a la regla?",
    "options": [
      "Subir",
      "Concebir",
      "Hervir"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0608",
    "question": "¿En cuál de las siguientes palabras encontramos un triptongo ortográfico?",
    "options": [
      "Averiguáis",
      "Caeríais",
      "Decíais"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0609",
    "question": "¿Cuál de las siguientes formas verbales con enclíticos es una palabra sobresdrújula que debe llevar tilde?",
    "options": [
      "Entrégamelo",
      "Entrégalo",
      "Entregándolo"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0610",
    "question": "¿Cuál de las siguientes palabras se escribe con «j» según la regla de los sustantivos terminados en «-aje»?",
    "options": [
      "Coraje",
      "Garaje",
      "Ambas opciones son correctas con «j»"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0611",
    "question": "¿En cuál de las siguientes oraciones la palabra «sé» lleva tilde por ser forma verbal?",
    "options": [
      "Sé que la verdad saldrá a la luz muy pronto",
      "El joven se despidió amablemente de todos",
      "No se atrevió a cruzar el puente colgante"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0612",
    "question": "¿Cuál de las siguientes palabras no debe llevar tilde por ser un monosílabo ortográfico según las normas vigentes?",
    "options": [
      "Guion",
      "Guión",
      "Gúion"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0613",
    "question": "¿Cuál de las siguientes palabras está correctamente escrita con prefijo «ex-»?",
    "options": [
      "Ex presidente (separado siempre)",
      "Expresidente (unido a la base léxica simple)",
      "Ex-presidente (con guion obligatorio siempre)"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0614",
    "question": "¿Cuál es la grafía correcta para el sustantivo que nombra la acción de elegir?",
    "options": [
      "Elección",
      "Eleción",
      "Elecsión"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0615",
    "question": "¿En cuál de las siguientes expresiones se emplea correctamente la tilde diacrítica en «té»?",
    "options": [
      "Te aseguro que vendré a tiempo",
      "Tomamos una taza de té con limón y canela",
      "Ya te dije lo que opinaba del asunto"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0616",
    "question": "¿Cuál de las siguientes opciones contiene un hiato simple formado por dos vocales abiertas distintas?",
    "options": [
      "Teatro",
      "Cielo",
      "Ciudad"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0617",
    "question": "¿Cómo se escribe correctamente la palabra compuesta por «físico» y «químico» unida por guion?",
    "options": [
      "Físicoquímico",
      "Físico-químico (ambos elementos conservan su tilde original)",
      "Fisico-químico"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0618",
    "question": "¿Por qué el adverbio «cortésmente» lleva tilde ortográfica?",
    "options": [
      "Porque es una palabra esdrújula en su totalidad",
      "Porque los adverbios en -mente conservan la tilde del adjetivo base si este la llevaba («cortés»)",
      "Porque termina en la vocal 'e' tónica"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0619",
    "question": "¿Cuál de las siguientes palabras se escribe con «b» y no con «v»?",
    "options": [
      "Hervir",
      "Servir",
      "Bifurcación"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0620",
    "question": "¿Cuál de las siguientes oraciones utiliza los signos de interrogación según la norma ortográfica del español?",
    "options": [
      "¿Cuándo regresas de tu viaje por los Andes?",
      "Cuándo regresas de tu viaje por los Andes?",
      "¿Cuándo regresas de tu viaje por los Andes"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0621",
    "question": "¿En cuál de los siguientes casos la conjunción adversativa «mas» no lleva tilde?",
    "options": [
      "Quiso hablar, mas el llanto se lo impidió (equivalente a «pero»)",
      "Dame más café con azúcar, por favor",
      "Dos más dos son cuatro"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0622",
    "question": "¿Cuál de las siguientes palabras está correctamente escrita con «ll»?",
    "options": [
      "Brillante",
      "Brihante",
      "Briyante"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0623",
    "question": "¿Cuál de las siguientes palabras llanas terminadas en «s» lleva tilde por estar precedida de otra consonante?",
    "options": [
      "Crisis",
      "Fórceps",
      "Tesis"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0624",
    "question": "¿Qué regla rige el uso de mayúsculas en los días de la semana y los meses en español?",
    "options": [
      "Se escriben con mayúscula inicial siempre, al igual que en inglés",
      "Se escriben con minúscula inicial de forma habitual, salvo que inicien oración",
      "Se escriben con mayúscula solo durante los festivos nacionales"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },

  # --- 5. Dificultades y Trampas del idioma (32 questions: es_0625 to es_0656) ---
  {
    "id": "es_0625",
    "question": "¿Cuál de las siguientes oraciones incurre en el error gramatical denominado dequeísmo?",
    "options": [
      "Me alegro de que hayas aprobado la oposición",
      "Pienso de que la reunión debería posponerse para el lunes",
      "Estoy convencido de que tomamos la decisión acertada"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0626",
    "question": "¿Cuál de las siguientes oraciones incurre en queísmo (omisión indebida de la preposición 'de')?",
    "options": [
      "Me enteré que cerraron la biblioteca pública",
      "Me enteré de que cerraron la biblioteca pública",
      "Creo que la biblioteca pública abrirá pronto"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0627",
    "question": "¿Qué fenómeno lingüístico se produce en la frase «Ayer la di un regalo a María»?",
    "options": [
      "Leísmo admitido",
      "Laísmo incorrecto (uso de 'la' en lugar de 'le' para complemento indirecto femenino)",
      "Loísmo estilístico"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0628",
    "question": "¿Cuál de las siguientes frases presenta el leísmo de persona masculina en singular, tolerado por la RAE en la norma culta?",
    "options": [
      "Ayer le vi a Pedro en el supermercado",
      "Ayer lo vi a Pedro en el supermercado",
      "Ambas opciones son utilizadas, siendo la primera un leísmo tolerado de persona masculina singular"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0629",
    "question": "¿Cuál es el significado correcto del término «actualmente» en español, frente a su falso amigo en inglés «actually»?",
    "options": [
      "En el tiempo presente o en la actualidad",
      "En realidad, de hecho o verdaderamente",
      "Con suma precisión técnica"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0630",
    "question": "En español, el término «bizarro» ha significado tradicionalmente «valiente, esforzado o generoso», pero bajo influencia del inglés y francés hoy se usa comúnmente como:",
    "options": [
      "Económico y accesible",
      "Raro, extravagante o insólito",
      "Extremadamente veloz"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0631",
    "question": "¿Cuál es la diferencia entre los verbos parónimos «infligir» e «infringir»?",
    "options": [
      "Son sinónimos idénticos procedentes del latín tardío",
      "«Infringir» significa aplicar un castigo; «infligir» significa quebrantar una ley",
      "«Infligir» significa causar o imponer un daño o castigo; «infringir» significa violar o quebrantar una norma o ley"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0632",
    "question": "¿Cuál de las siguientes expresiones es la recomendada por la norma culta en lugar del calco «en base a»?",
    "options": [
      "A base de / Con base en / Sobre la base de",
      "En fundamento a",
      "Bajo base de"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0633",
    "question": "¿Qué diferencia existe entre «aprender» y «aprehender»?",
    "options": [
      "«Aprehender» significa memorizar datos; «aprender» significa capturar a un prófugo",
      "«Aprender» es adquirir conocimientos; «aprehender» es capturar, apresar a alguien o asir algo materialmente",
      "Son dos formas ortográficas del mismo verbo sin ninguna diferencia semántica"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0634",
    "question": "¿Cuál de las siguientes formas de participio es válida para el verbo «imprimir»?",
    "options": [
      "Únicamente 'impreso'",
      "Únicamente 'imprimido'",
      "Tanto 'impreso' como 'imprimido' son participios plenamente válidos según la RAE"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0635",
    "question": "¿Cuál de las siguientes formas es la correcta para expresar el adverbio de lugar?",
    "options": [
      "Detrás de mí",
      "Detrás mío",
      "Atrás de mí mío"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0636",
    "question": "En la frase «Hubo muchos asistentes en el recital», ¿por qué el verbo «hubo» debe permanecer en singular?",
    "options": [
      "Porque el sustantivo 'asistentes' es colectivo",
      "Porque el verbo 'haber' en sentido de existencia es impersonal y carece de sujeto, siendo 'muchos asistentes' su complemento directo",
      "Porque en tiempo pasado los verbos pierden la concordancia de número"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0637",
    "question": "¿Qué error contiene la frase «Habían varios coches averiados en la autopista»?",
    "options": [
      "Pluralización incorrecta del verbo impersonal «haber» (lo correcto es «Había varios coches»)",
      "Uso erróneo de la preposición 'en'",
      "Falta de concordancia en el adjetivo 'averiados'"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0638",
    "question": "¿Cuál de las siguientes frases respeta la norma al utilizar el verbo transitivo «cesar»?",
    "options": [
      "El consejo de administración cesó al director general (destituir)",
      "El viento cesó por completo al atardecer (intransitivo)",
      "Ambos usos son correctos y reconocidos por el Diccionario de la Lengua Española"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0639",
    "question": "¿Cuál es la diferencia de significado entre «actitud» y «aptitud»?",
    "options": [
      "«Actitud» es la disposición de ánimo o comportamiento; «aptitud» es la capacidad o idoneidad para realizar una tarea",
      "«Actitud» se refiere a títulos académicos; «aptitud» a la altura física",
      "Son vocablos equivalentes que pueden intercambiarse sin alterar el significado"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0640",
    "question": "¿Cuál de las siguientes expresiones con «prever» es la correcta?",
    "options": [
      "Prever (del latín praevidere, 'ver con anticipación')",
      "Preveer (con doble e por confusión con proveer)",
      "Preber"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0641",
    "question": "¿Qué significa el adjetivo «esotérico» en contraposición a «exotérico»?",
    "options": [
      "«Esotérico» significa procedente del extranjero; «exotérico» significa local",
      "«Esotérico» alude a lo oculto, reservado a iniciados; «exotérico» a lo común, accesible para el público general",
      "«Esotérico» es lo relativo a la naturaleza; «exotérico» es lo artificial"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0642",
    "question": "¿Por qué es incorrecto decir «hace tres años atrás»?",
    "options": [
      "Porque 'hace' ya indica tiempo pretérito, por lo que añadir 'atrás' resulta una redundancia o pleonasmo vicioso",
      "Porque 'atrás' solo puede usarse con el verbo ir",
      "Porque 'tres años' exige el verbo haber en plural"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0643",
    "question": "¿Cuál es el adjetivo correspondiente para una persona que actúa con «consecuencia» y coherencia con sus principios?",
    "options": [
      "Consecuente",
      "Consecutivo",
      "Consequencial"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0644",
    "question": "¿Cuál es la construcción preferida en español culto frente al anglicismo sintáctico «problema a resolver»?",
    "options": [
      "Problema para ser resuelto por alguien",
      "Problema por resolver / Problema que resolver / Problema que se debe resolver",
      "Problema en resolver"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0645",
    "question": "¿Cuál de las siguientes formas es correcta para el verbo que significa 'dar apertura a una cuenta o expediente'?",
    "options": [
      "Abrir (por ejemplo, «abrir una cuenta bancaria»)",
      "Aperturar",
      "Ambas son tradicionales, pero 'abrir' es la forma patrimonial y preferida frente al neologismo burocrático 'aperturar'"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0646",
    "question": "¿Qué género gramatical tiene la palabra «maratón» según la RAE?",
    "options": [
      "Es únicamente femenina («la maratón»)",
      "Es de género ambiguo: se admite tanto «el maratón» (predominante en España) como «la maratón» (común en América)",
      "Es neutra invariable"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0647",
    "question": "¿Cuál de las siguientes oraciones presenta una concordancia correcta con un sujeto colectivo cuantificador?",
    "options": [
      "La mayoría de los estudiantes asistió al seminario",
      "La mayoría de los estudiantes asistieron al seminario",
      "Ambas opciones son gramaticalmente correctas según la RAE"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0648",
    "question": "¿Cuál es la diferencia entre «adonde» y «adónde»?",
    "options": [
      "«Adónde» lleva tilde cuando tiene valor interrogativo o exclamativo; «adonde» es adverbio relativo átono",
      "«Adonde» se usa solo para el pasado y «adónde» para el futuro",
      "Son variantes gráficas de libre elección en cualquier oración"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0649",
    "question": "¿Qué falso amigo representa el término inglés «sensible» en relación con el español?",
    "options": [
      "En inglés suele significar 'sensato' o 'prudente', mientras que en español significa 'que siente con facilidad o emoción'",
      "Significa exactamente lo mismo en ambas lenguas",
      "En inglés significa 'terco' y en español 'inteligente'"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0650",
    "question": "¿Cuál de las siguientes oraciones contiene un uso incorrecto de «donde»?",
    "options": [
      "Fue en el año 2010 donde se produjo la gran crisis (uso indebido temporal en vez de «cuando» o «en el que»)",
      "El pueblo donde nací está rodeado de montañas",
      "Allí es donde guardamos las herramientas de labranza"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0651",
    "question": "¿Cuál es la diferencia entre «sino» y «si no»?",
    "options": [
      "«Sino» es conjunción adversativa o sustantivo ('destino'); «si no» introduce una condición negativa",
      "«Sino» es una falta ortográfica; siempre debe escribirse separado",
      "«Si no» solo se utiliza al final de las preguntas retóricas"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0652",
    "question": "¿Cuál es la forma correcta del participio del verbo «freír»?",
    "options": [
      "Únicamente 'frito'",
      "Tanto 'frito' como 'freído' son formas de participio correctas y admitidas por la RAE",
      "Únicamente 'freído'"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0653",
    "question": "¿Cuál de los siguientes términos designa a algo 'que no puede ser eludido o evitado'?",
    "options": [
      "Ineludible",
      "Ineludente",
      "Inelusivo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0654",
    "question": "¿Qué fenómeno ocurre al pronunciar o escribir «trompezar» en lugar de «tropezar»?",
    "options": [
      "Epéntesis o adición incorrecta de un fonema en el interior de la palabra",
      "Metátesis fonética",
      "Apócope silábica"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0655",
    "question": "¿Cuál de las siguientes afirmaciones sobre el sustantivo «calor» es la correcta según la RAE?",
    "options": [
      "En la lengua culta general es de género masculino («el calor»), aunque su uso femenino («la calor») pervive en zonas dialectales y populares",
      "Es estrictamente femenino en toda la comunidad hispanohablante",
      "Debe usarse siempre en plural («los calores»)"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0656",
    "question": "¿Por qué es impropio el uso de «adolecer» en «El informe adolece de gran brillantez expositiva»?",
    "options": [
      "Porque «adolecer» significa tener un defecto, carencia o padecer un mal, no poseer una virtud positiva",
      "Porque exige complementos en modo subjuntivo",
      "Porque es un verbo exclusivo de la jerga médica arcaica"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Dificultades y Trampas del idioma"
  },

  # --- 6. Vocabulario y Registros de la lengua (32 questions: es_0657 to es_0688) ---
  {
    "id": "es_0657",
    "question": "¿Qué significa el adjetivo culto «efímero»?",
    "options": [
      "Que dura muy poco tiempo, pasajero o fugaz",
      "Que perdura de forma inmutable a través de los siglos",
      "Que brilla intensamente en la penumbra"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0658",
    "question": "¿Qué cualidad describe la palabra «perspicaz»?",
    "options": [
      "Capaz de percibir detalles sutiles, aguda y penetrante de entendimiento",
      "Torpe y lenta para comprender instrucciones sencillas",
      "Orgullosa y distante con las personas desconocidas"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0659",
    "question": "¿Qué significa el término «taciturno»?",
    "options": [
      "Aficionado a las fiestas y a la algarabía",
      "Silencioso, callado, reservado y propenso a la melancolía",
      "Veloz y activo en el ejercicio físico"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0660",
    "question": "¿Cuál es el significado del cultismo «ubícuo» o «ubicuo»?",
    "options": [
      "Que está presente a un mismo tiempo en todas partes; omnipresente",
      "Que carece de domicilio fijo y vaga sin rumbo",
      "Que se transforma continuamente de color y apariencia"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0661",
    "question": "¿Qué describe a un autor o creador calificado de «prolífico»?",
    "options": [
      "Que produce obras en gran número y con fecundidad admirable",
      "Que plagia sistemáticamente las creaciones de otros colegas",
      "Que escribe con estilo oscuro, recargado y críptico"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0662",
    "question": "¿Qué designa el término «benevolente»?",
    "options": [
      "Severo y despiadado en la impartición de castigos",
      "Que tiene buena voluntad hacia las personas y es comprensivo o clemente",
      "Rico y poseedor de vastas extensiones agrícolas"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0663",
    "question": "¿Qué significa la palabra «inefable»?",
    "options": [
      "Que puede explicarse con facilidad mediante términos científicos",
      "Que comete errores continuos e irreparables",
      "Que no se puede explicar ni describir con palabras humanas debido a su extraordinaria magnitud o cualidad"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0664",
    "question": "¿Cuál es el antónimo más preciso de «altruista»?",
    "options": [
      "Egoísta",
      "Generoso",
      "Filántropo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0665",
    "question": "¿Qué registro de la lengua predomina en un informe pericial judicial redactado por un forense?",
    "options": [
      "Coloquial y espontáneo",
      "Formal y técnico-científico con léxico especializado",
      "Vulgar y cargado de jerga juvenil"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0666",
    "question": "¿Cómo se denomina comúnmente al dispositivo informático conocido como «ordenador» en España en la mayoría de los países hispanoamericanos?",
    "options": [
      "Máquina contable",
      "Caja procesadora",
      "Computadora o computador"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0667",
    "question": "¿Qué significa el adjetivo «flemático»?",
    "options": [
      "Tranquilo, impasible, que no pierde la calma con facilidad",
      "Violento, iracundo y precipitado en sus decisiones",
      "Enfermizo y que padece resfriados continuos"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0668",
    "question": "¿Qué cualidad tiene un objeto o hecho «anacrónico»?",
    "options": [
      "Que no es propio de la época en que se sitúa o que está desfasado temporalmente",
      "Que está fabricado con aleaciones metálicas inoxidables",
      "Que carece de nombre conocido en el registro oficial"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0669",
    "question": "¿Qué significa la palabra «deleznable»?",
    "options": [
      "Digno de admiración y homenaje solemne",
      "Despreciable, vil, censurable o que se deshace con facilidad",
      "Brillante y pulido como el mármol"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0670",
    "question": "¿Cuál es el significado del término culto «pusilánime»?",
    "options": [
      "Hombre fuerte de gran estatura y vigor físico",
      "Persona de ánimo débil, falta de valor y temerosa para afrontar riesgos",
      "Científico especializado en el estudio de fósiles marinos"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0671",
    "question": "¿Qué americanismo es ampliamente utilizado en varios países de América para referirse al automóvil?",
    "options": [
      "Carro o auto",
      "Vagón motor",
      "Tracción"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0672",
    "question": "¿Qué significa el término «concupiscencia»?",
    "options": [
      "Reunión solemne de expertos para dictaminar sobre un tratado",
      "Deseo desmedido de bienes terrenales o apetito desordenado de deleites carnales",
      "Concordancia gramatical exacta entre sujeto y predicado"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0673",
    "question": "¿Qué significa calificar un acuerdo de «leonino»?",
    "options": [
      "Firmado en África durante una misión diplomática",
      "Redactado con letra grande y majestuosa",
      "Sumamente ventajoso para una de las partes y abusivamente desfavorable para la otra"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0674",
    "question": "¿Cuál es el significado de «verosímil»?",
    "options": [
      "Que tiene apariencia de verdadero, creíble o plausible",
      "Totalmente falso y refutado por la ciencia",
      "Extraño e incomprensible para la mente humana"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0675",
    "question": "¿Qué designa la palabra «diatriba»?",
    "options": [
      "Discurso, escrito o conversación violento e injurioso contra alguien o algo",
      "Conversación pacífica y cordial entre dos viejos amigos",
      "Poema amoroso pastoril de la época renacentista"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0676",
    "question": "¿Qué describe a una persona «vehemente»?",
    "options": [
      "Indiferente y desprovista de emociones ante la desgracia ajena",
      "Que obra de forma apasionada, impetuosa y con excesiva fuerza emocional",
      "Extremadamente educada y pausada al comunicarse"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0677",
    "question": "¿Qué término define la adaptación gráfica al español del término en inglés 'selfie'?",
    "options": [
      "Autofoto o selfi",
      "Retrato personal",
      "Autocámara"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0678",
    "question": "¿Qué significa el cultismo «abstemio»?",
    "options": [
      "Que no come carne de cerdo por convicciones éticas",
      "Que no bebe bebidas alcohólicas",
      "Que renuncia a emitir su voto en elecciones democráticas"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0679",
    "question": "¿Qué significa la palabra «ignominia»?",
    "options": [
      "Gran honor y renombre alcanzado tras una victoria militar",
      "Desconocimiento culpable de las leyes del Estado",
      "Afrenta pública, deshonor, oprobio o vergüenza humillante"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0680",
    "question": "¿Cuál es el significado de «perentorio»?",
    "options": [
      "Urgente, apremiante, concluyente o que no admite prórroga",
      "Secundario y postergable indefinidamente",
      "Afectado de debilidad o cansancio físico"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0681",
    "question": "¿Qué significa el adjetivo «lacónico»?",
    "options": [
      "Que habla o escribe con extrema brevedad y concisión",
      "Hablador incansable y verborrágico",
      "Natural de la antigua ciudad de Roma"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0682",
    "question": "¿Qué indica el término «quimera» en el vocabulario general?",
    "options": [
      "Una ilusión o sueño que se persigue como si fuese real pero que resulta inalcanzable",
      "Una piedra preciosa extraída en las minas de esmeraldas",
      "Un tratado militar celebrado entre dos potencias"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0683",
    "question": "¿Qué significa la voz «soslayar»?",
    "options": [
      "Afrontar un problema con agresividad frontal",
      "Esquivar, eludir o evitar una dificultad o asunto espinoso",
      "Firmar un contrato sin haberlo leído previamente"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0684",
    "question": "¿Cuál es el antónimo del término «adverso»?",
    "options": [
      "Hostil",
      "Desfavorable",
      "Propicio o favorable"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0685",
    "question": "¿Qué significa la palabra «protervia» o «protervo»?",
    "options": [
      "Obstinación en la maldad, perversidad deliberada",
      "Riqueza material acumulada honestamente",
      "Talento artístico prodigioso en la juventud"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0686",
    "question": "¿Qué significa el término «apócrifo» aplicado a un documento u obra?",
    "options": [
      "Fabuloso, supuesto o no auténtico en cuanto a su autoría o atribución",
      "Escrito originariamente en lengua griega antigua",
      "Declarado sagrado por una institución eclesiástica"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0687",
    "question": "¿Qué significa «beligerante»?",
    "options": [
      "Que está en guerra o que muestra una actitud combativa y hostil",
      "Pacífico, conciliador y amante de la concordia",
      "Dedicado a la agricultura ecológica y al pastoreo"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0688",
    "question": "¿Qué registro lingüístico ilustra la frase «¡Qué onda, carnal! ¿A poco ya te vas?»?",
    "options": [
      "Registro formal protocolario",
      "Registro coloquial popular con modismos propios del español de México",
      "Registro técnico-administrativo"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },

  # --- 7. Figuras retóricas y Estilística (31 questions: es_0689 to es_0719) ---
  {
    "id": "es_0689",
    "question": "¿Qué figura retórica consiste en la exageración desmedida de una idea o cualidad para enfatizarla?",
    "options": [
      "Hipérbole (ejemplo: «Lloró ríos de lágrimas»)",
      "Lítote o atenuación",
      "Sinestesia sensorial"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0690",
    "question": "En los versos «Es hielo abrasador, es fuego helado», ¿qué figura literaria resalta la unión de términos contradictorios?",
    "options": [
      "Metáfora simple",
      "Oxímoron",
      "Pleonasmo"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0691",
    "question": "¿Qué figura estilística se identifica en la frase «Leyó a Cervantes toda la tarde»?",
    "options": [
      "Sinestesia",
      "Onomatopeya",
      "Metonimia (al nombrar la obra mediante el autor)"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0692",
    "question": "¿Qué figura consiste en la atribución de cualidades o acciones humanas a objetos inanimados o animales?",
    "options": [
      "Personificación o prosopopeya",
      "Hipérbaton",
      "Elipsis"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0693",
    "question": "En el verso de Góngora «Pasos de un peregrino son, errante», ¿qué figura consiste en alterar el orden lógico de las palabras?",
    "options": [
      "Anáfora",
      "Hipérbaton",
      "Asíndeton"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0694",
    "question": "¿Cuál es la figura que consiste en la repetición deliberada de una o más palabras al inicio de versos sucesivos?",
    "options": [
      "Polisíndeton",
      "Encabalgamiento",
      "Anáfora"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0695",
    "question": "¿Qué figura retórica mezcla sensaciones de distintos sentidos corporales, como en «una voz dulce y aterciopelada»?",
    "options": [
      "Sinestesia",
      "Antítesis",
      "Paralelismo"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0696",
    "question": "¿En qué consiste la figura denominada «asíndeton»?",
    "options": [
      "La repetición constante de la conjunción «y» para ralentizar el ritmo",
      "La supresión deliberada de conjunciones coordinantes para otorgar rapidez y dinamismo",
      "El cambio brusco de tema al inicio de una estrofa poética"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0697",
    "question": "¿Qué figura es la contraria al asíndeton por multiplicar intencionadamente los nexos conjuntivos («y ríe, y salta, y corre, y canta»)?",
    "options": [
      "Aliteración",
      "Anadiplosis",
      "Polisíndeton"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0698",
    "question": "¿Qué figura retórica se aprecia en la afirmación «No es tonto el muchacho» para decir con modestia o suavidad que es muy inteligente?",
    "options": [
      "Lítote o atenuación",
      "Sarcasmo cruel",
      "Paronomasia"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0699",
    "question": "¿Qué figura se basa en la repetición notoria de sonidos consonánticos idénticos para evocar una sensación acústica («en el silencio solo se escuchaba un susurro de abejas que sonaba»)?",
    "options": [
      "Sinécdoque",
      "Aliteración",
      "Apostrofe"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0700",
    "question": "En la frase «Diez velas llegaron al puerto» para designar diez barcos, ¿qué figura retórica nombra el todo mediante la parte?",
    "options": [
      "Metáfora impura",
      "Oxímoron",
      "Sinécdoque"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0701",
    "question": "¿Qué figura consiste en utilizar palabras innecesarias que redundan en el significado ya expresado, como «lo vi con mis propios ojos»?",
    "options": [
      "Pleonasmo",
      "Elipsis",
      "Interrogación retórica"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0702",
    "question": "¿Qué recurso retórico consiste en omitir elementos lingüísticos sobreentendidos por el contexto («Juan lee poesía; Pedro, novela»)?",
    "options": [
      "Hipérbole",
      "Elipsis",
      "Gradación"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0703",
    "question": "¿Qué figura literaria consiste en una invocación vehemente dirigida a un ser real o imaginario, presente o ausente («¡Oh noche que guiaste!»)?",
    "options": [
      "Calambur",
      "Quiasmo",
      "Apóstrofe"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0704",
    "question": "¿Qué figura consiste en la contraposición de dos ideas o pensamientos en frases contiguas («Fue la noche de mi vida y el amanecer de mi muerte»)?",
    "options": [
      "Antítesis",
      "Epíteto",
      "Perífrasis"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0705",
    "question": "En el juego verbal atribuido a Quevedo «Entre el clavel blanco y la rosa roja, su majestad escoja (es coja)», ¿qué figura fonética se utiliza?",
    "options": [
      "Oxímoron",
      "Calambur",
      "Etopeya"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0706",
    "question": "¿Qué figura retórica consiste en presentar una serie de conceptos en orden ascendente o descendente («en tierra, en humo, en polvo, en sombra, en nada»)?",
    "options": [
      "Prosopografía",
      "Sinéresis",
      "Gradación o clímax"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0707",
    "question": "¿Qué figura literaria consiste en el uso de un adjetivo que expresa una cualidad propia e inherente al sustantivo («la blanca nieve», «el verde prado»)?",
    "options": [
      "Epíteto",
      "Hipérbaton",
      "Eufemismo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0708",
    "question": "¿Qué recurso consiste en dar a entender lo contrario de lo que se dice formalmente, a menudo con tono burlón o humorístico?",
    "options": [
      "Alegoría",
      "Ironía",
      "Símil"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0709",
    "question": "En los versos «Ni son todos los que están, ni están todos los que son», ¿qué figura consiste en una disposición cruzada y simétrica de términos?",
    "options": [
      "Anástrofe",
      "Retruécano o quiasmo",
      "Zeugma"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0710",
    "question": "¿Qué figura estilística sustituye una palabra de connotación desagradable o tabú por una expresión más suave y decorosa (como «pasar a mejor vida» por morir)?",
    "options": [
      "Eufemismo",
      "Disfemismo",
      "Pleonasmo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0711",
    "question": "¿Qué describe la figura retórica conocida como «paradoja»?",
    "options": [
      "Una unión de ideas aparentemente inconciliables que encierra una verdad profunda («Vivo sin vivir en mí»)",
      "La narración de una fábula con moraleja explícita al final",
      "La descripción física pormenorizada de una batalla medieval"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0712",
    "question": "¿Qué figura consiste en la descripción del carácter moral, costumbres y virtudes o vicios de un personaje literario?",
    "options": [
      "Prosopografía",
      "Etopeya",
      "Topografía"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0713",
    "question": "¿Cómo se llama la figura que describe los rasgos físicos exteriores de una persona?",
    "options": [
      "Etopeya",
      "Retrato",
      "Prosopografía"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0714",
    "question": "¿Qué figura combina de forma armónica la prosopografía (físico) y la etopeya (carácter) en una descripción de personaje?",
    "options": [
      "Retrato literario",
      "Cronografía",
      "Sinestesia"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0715",
    "question": "¿Qué figura consiste en rodear con un rodeo de palabras lo que podría haberse dicho con un solo término («El astro rey» por el sol)?",
    "options": [
      "Metonimia",
      "Circunloquio o perífrasis retórica",
      "Lítote"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0716",
    "question": "¿Qué figura consiste en formular una pregunta sin esperar respuesta porque el emisor busca suscitar reflexión o convicción íntima?",
    "options": [
      "Pregunta o interrogación retórica",
      "Apóstrofe lírico",
      "Exclamación ditirámbica"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0717",
    "question": "¿Qué figura literaria consiste en una metáfora continuada a lo largo de un texto completo, donde cada elemento real se corresponde con uno figurado?",
    "options": [
      "Símil",
      "Alegoría",
      "Paronomasia"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0718",
    "question": "En la frase «Con dados ganan condados», ¿qué figura retórica explota la semejanza fonética entre vocablos de significados diversos?",
    "options": [
      "Aliteración",
      "Calambur",
      "Paronomasia"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0719",
    "question": "¿Qué figura consiste en la semejanza explícita entre dos términos mediante un nexo comparativo («Sus ojos brillaban como dos zafiros»)?",
    "options": [
      "Símil o comparación",
      "Metáfora pura",
      "Oxímoron"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },

  # --- 8. Literatura y Cultura literaria (31 questions: es_0720 to es_0750) ---
  {
    "id": "es_0720",
    "question": "¿Quién es el autor de la célebre obra cumbre «El ingenioso hidalgo Don Quijote de la Mancha» publicada en 1605?",
    "options": [
      "Lope de Vega",
      "Miguel de Cervantes Saavedra",
      "Francisco de Quevedo"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0721",
    "question": "¿Cuál es la obra cumbre del teatro barroco escrita por Calderón de la Barca centrada en el libre albedrío y el príncipe Segismundo?",
    "options": [
      "Fuenteovejuna",
      "El burlador de Sevilla",
      "La vida es sueño"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0722",
    "question": "¿Quién escribió la obra poética «Campos de Castilla» y es uno de los máximos exponentes de la Generación del 98?",
    "options": [
      "Antonio Machado",
      "Miguel de Unamuno",
      "Pío Baroja"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0723",
    "question": "¿Qué novela fundacional del realismo mágico hispanoamericano narra la historia de la familia Buendía en el pueblo de Macondo?",
    "options": [
      "Pedro Páramo",
      "Cien años de soledad",
      "Rayuela"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0724",
    "question": "¿Qué autor argentino es mundialmente famoso por sus relatos de laberintos, espejos e infinitud reunidos en «Ficciones» y «El Aleph»?",
    "options": [
      "Julio Cortázar",
      "Ernesto Sabato",
      "Jorge Luis Borges"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0725",
    "question": "¿Qué dramaturgo y poeta andaluz de la Generación del 27 escribió «Bodas de sangre» y «Romancero gitano»?",
    "options": [
      "Federico García Lorca",
      "Rafael Alberti",
      "Luis Cernuda"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0726",
    "question": "¿Cuál es el cantar de gesta anónimo más importante de la épica medieval castellana conservado casi íntegro?",
    "options": [
      "Cantar de Roncesvalles",
      "Cantar de mio Cid",
      "Las mocedades de Rodrigo"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0727",
    "question": "¿Quién es el autor de «La Celestina» o «Tragicomedia de Calisto y Melibea», publicada a finales del siglo XV?",
    "options": [
      "Jorge Manrique",
      "Gonzalo de Berceo",
      "Fernando de Rojas"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0728",
    "question": "¿Qué escritora y monja novohispana del barroco es considerada la «Décima Musa» por obras como «Primero sueño»?",
    "options": [
      "Sor Juana Inés de la Cruz",
      "Santa Teresa de Jesús",
      "María de Zayas"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0729",
    "question": "¿Quién compuso las conmovedoras «Coplas por la muerte de su padre», cima de la elegía poética prerrenacentista?",
    "options": [
      "Marqués de Santillana",
      "Jorge Manrique",
      "Garcilaso de la Vega"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0730",
    "question": "¿Qué novela picaresca anónima inauguró el género picaresco en España en el año 1554?",
    "options": [
      "Guzmán de Alfarache",
      "El buscón",
      "La vida de Lazarillo de Tormes y de sus fortunas y adversidades"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0731",
    "question": "¿Qué escritor chileno fue galardonado con el Premio Nobel de Literatura en 1971 por obras como «Veinte poemas de amor y una canción desesperada»?",
    "options": [
      "Pablo Neruda",
      "Vicente Huidobro",
      "Nicanor Parra"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0732",
    "question": "¿Cuál es la innovadora novela de Julio Cortázar que propone una lectura no lineal a través de un «Tablero de dirección»?",
    "options": [
      "Los premios",
      "Rayuela",
      "62 Modelo para armar"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0733",
    "question": "¿Quién fue el autor nicaragüense que lideró el Modernismo poético en español con la publicación de «Azul...» (1888)?",
    "options": [
      "José Martí",
      "Amado Nervo",
      "Rubén Darío"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0734",
    "question": "¿Qué escritor hispanoperuano recibió el Premio Nobel de Literatura en 2010 por novelas como «La ciudad y los perros» y «Conversación en La Catedral»?",
    "options": [
      "Mario Vargas Llosa",
      "César Vallejo",
      "José María Arguedas"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0735",
    "question": "¿Qué obra dramática de Lope de Vega recrea la sublevación unánime de una villa cordobesa contra los abusos de un comendador tirano?",
    "options": [
      "El caballero de Olmedo",
      "Fuenteovejuna",
      "Peribáñez y el comendador de Ocaña"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0736",
    "question": "¿Quién escribió «Rimas y Leyendas», paradigma del Romanticismo intimista y tardío español?",
    "options": [
      "José de Espronceda",
      "Mariano José de Larra",
      "Gustavo Adolfo Bécquer"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0737",
    "question": "¿Qué poeta chilena fue la primera mujer iberoamericana en recibir el Premio Nobel de Literatura en 1945?",
    "options": [
      "Gabriela Mistral",
      "Juana de Ibarbourou",
      "Alfonsina Storni"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0738",
    "question": "¿Quién es el autor de los monumentales «Episodios Nacionales» y de novelas realistas como «Fortunata y Jacinta»?",
    "options": [
      "Leopoldo Alas «Clarín»",
      "Benito Pérez Galdós",
      "Juan Valera"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0739",
    "question": "¿Cuál es la obra cumbre de Leopoldo Alas «Clarín» ambientada en la vetusta ciudad imaginaria de Oviedo?",
    "options": [
      "Su único hijo",
      "Pipá",
      "La Regenta"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0740",
    "question": "¿Qué ensayista y poeta mexicano, autor de «El laberinto de la soledad», recibió el Premio Nobel de Literatura en 1990?",
    "options": [
      "Octavio Paz",
      "Carlos Fuentes",
      "Alfonso Reyes"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0741",
    "question": "¿Quién escribió la obra teatral «Luces de bohemia», en la que definió la estética del «esperpento»?",
    "options": [
      "Jacinto Benavente",
      "Ramón María del Valle-Inclán",
      "Pío Baroja"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0742",
    "question": "¿Qué autor del Siglo de Oro español destacó como el máximo representante de la poesía conceptista en feroz rivalidad con Góngora?",
    "options": [
      "Garcilaso de la Vega",
      "Tirso de Molina",
      "Francisco de Quevedo"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0743",
    "question": "¿Quién introdujo con éxito las formas poéticas del petrarquismo italiano (como el soneto y la lira) en la lírica renacentista castellana?",
    "options": [
      "Garcilaso de la Vega junto a Juan Boscán",
      "Fray Luis de León",
      "San Juan de la Cruz"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0744",
    "question": "¿Qué novela corta de Gabriel García Márquez narra minuciosamente los preparativos y el desenlace del asesinato de Santiago Nasar?",
    "options": [
      "El coronel no tiene quien le escriba",
      "Crónica de una muerte anunciada",
      "El amor en los tiempos del cólera"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0745",
    "question": "¿Cuál es la célebre novela de Juan Rulfo ambientada en el pueblo fantasma de Comala a donde llega Juan Preciado?",
    "options": [
      "El llano en llamas",
      "El gallo de oro",
      "Pedro Páramo"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0746",
    "question": "¿Quién es el autor de «Niebla», novela en la que acuñó el término «nivola» para describir su peculiar forma narrativa?",
    "options": [
      "Miguel de Unamuno",
      "Azorín",
      "Ramiro de Maeztu"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0747",
    "question": "¿Quién escribió la obra poética mística «Cántico espiritual» y «Noche oscura del alma»?",
    "options": [
      "Fray Luis de Granada",
      "San Juan de la Cruz",
      "Santa Teresa de Jesús"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0748",
    "question": "¿Qué poeta peruano vanguardista revolucionó la poesía moderna con su libro «Trilce» (1922) y los «Poemas humanos»?",
    "options": [
      "José Santos Chocano",
      "Manuel González Prada",
      "César Vallejo"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0749",
    "question": "¿Qué escritor español fue distinguido con el Premio Nobel de Literatura en 1989 por obras como «La colmena» y «La familia de Pascual Duarte»?",
    "options": [
      "Camilo José Cela",
      "Miguel Delibes",
      "Gonzalo Torrente Ballester"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0750",
    "question": "¿Qué poetisa gallega del Rexurdimento escribió «Cantares gallegos» y «Follas novas» además de «En las orillas del Sar» en castellano?",
    "options": [
      "Concepción Arenal",
      "Rosalía de Castro",
      "Emilia Pardo Bazán"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  }
]

def main():
    path = "questions/languages/spanish.json"
    with open(path, "r", encoding="utf-8") as f:
        data = json.load(f)

    # Verification of IDs
    current_ids = set(q["id"] for q in data)
    for q in new_questions:
        if q["id"] in current_ids:
            raise ValueError(f"Duplicate ID found: {q['id']}")

    data.extend(new_questions)

    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)

    print(f"Batch 03 appended successfully! Total in spanish.json: {len(data)}")

if __name__ == "__main__":
    main()
