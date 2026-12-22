# -*- coding: utf-8 -*-
"""
Script to append Spanish Batch 05 (es_1001 to es_1250 - 250 questions)
Distribution:
1. Habilidades de comunicación: 32 questions (es_1001 to es_1032)
2. Modismos y Proverbios: 32 questions (es_1033 to es_1064)
3. Gramática y Sintaxis: 31 questions (es_1065 to es_1095)
4. Ortografía y Acentuación: 31 questions (es_1096 to es_1126)
5. Dificultades y Trampas del idioma: 31 questions (es_1127 to es_1157)
6. Vocabulario y Registros de la lengua: 31 questions (es_1158 to es_1188)
7. Figuras retóricas y Estilística: 31 questions (es_1189 to es_1219)
8. Literatura y Cultura literaria: 31 questions (es_1220 to es_1250)
Total: 250 questions.
Cumulative total after this batch: 1,250 questions.
"""

import json

new_questions = [
  # --- 1. Habilidades de comunicación (32 questions: es_1001 to es_1032) ---
  {
    "id": "es_1001",
    "question": "Según los principios de influencia de Robert Cialdini, ¿en qué consiste el principio de «reciprocidad»?",
    "options": [
      "Ignorar los favores ajenos para no crear dependencias laborales",
      "La inclinación humana natural a devolver favores, concesiones o atenciones recibidas previamente de otros",
      "Exigir una contraprestación económica por cada saludo formal"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1002",
    "question": "¿Qué describe el principio de «prueba social» (social proof) en la comunicación persuasiva?",
    "options": [
      "La obligación de someter los discursos a un examen notarial previo",
      "La tendencia a determinar lo que es correcto observando lo que hacen o aprueban los demás en situaciones similares",
      "El rechazo instintivo de cualquier opinión compartida por la mayoría"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1003",
    "question": "En entrevistas de indagación apreciativa y comunicación empática, ¿qué significa la técnica TED?",
    "options": [
      "Formular preguntas que comiencen por «Tell me...» (Cuéntame), «Explain to me...» (Explícame) o «Describe to me...» (Descríbeme)",
      "Limitar las respuestas a un tiempo máximo de diez segundos cronometrados",
      "Transmitir información exclusivamente mediante presentaciones digitales"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1004",
    "question": "¿Cuál es la recomendación prioritaria para una empresa u organización ante una crisis pública de comunicación?",
    "options": [
      "Negar sistemáticamente todas las acusaciones hasta que expire el plazo judicial",
      "Guardar silencio absoluto y apagar los canales de atención al cliente",
      "Actuar con rapidez, designar un portavoz único, brindar información transparente y mostrar empatía hacia los afectados"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1005",
    "question": "En la metodología de ventas y negociación consultiva SPIN, ¿qué explora la pregunta de «Implicación»?",
    "options": [
      "El inventario físico disponible en los almacenes del cliente",
      "Las consecuencias graves, costos y ramificaciones negativas que se derivan de no resolver el problema detectado",
      "El precio final con descuento promocional de lanzamiento"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1006",
    "question": "¿Qué derecho asertivo fundamental formuló Manuel J. Smith en sus clásicos tratados sobre asertividad?",
    "options": [
      "El derecho inalienable a tener siempre la razón indiscutible",
      "El derecho a juzgar nuestro propio comportamiento y a decir «no sé» o «no lo entiendo» sin sentir culpa",
      "El derecho a interrumpir a cualquiera si consideramos irrelevante su opinión"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1007",
    "question": "¿Qué diferencia biológica y comunicativa distingue a la «sonrisa de Duchenne» de una sonrisa fingida o de cortesía?",
    "options": [
      "Se produce únicamente durante las horas nocturnas",
      "Es una mueca provocada por una contracción muscular involuntaria de la lengua",
      "Involucra no solo los músculos de la boca, sino también los orbiculares de los ojos, generando arrugas perioculares sinceras"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1008",
    "question": "¿Qué transmite en comunicación no verbal una persona que apoya las manos en las caderas (en posición de jarra) durante una discrepancia?",
    "options": [
      "Una postura de afirmación territorial, determinación, desafío o disposición a la confrontación",
      "Un estado de profunda relajación y somnolencia física",
      "Un ruego humilde solicitando ayuda económica urgente"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1009",
    "question": "¿Qué técnica de asertividad consiste en ofrecer una solución intermedia donde ambas partes ceden sin violar su propia dignidad?",
    "options": [
      "Técnica del acuerdo viable o compromiso negociado",
      "Técnica de la evasión sistemática",
      "Técnica de la capitulación incondicional"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1010",
    "question": "¿Cuál es el propósito de realizar un «chequeo de comprensión» (check-in) a mitad de una conferencia técnica compleja?",
    "options": [
      "Verificar si la audiencia sigue el hilo argumental y aclarar dudas antes de continuar",
      "Contar el número exacto de asistentes para cobrar las entradas",
      "Tomar una fotografía grupal para redes sociales"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1011",
    "question": "En oratoria, ¿qué ventaja ofrece el uso deliberado de una metáfora visual cotidiana para explicar un concepto abstracto?",
    "options": [
      "Demostrar que el orador no domina el lenguaje técnico riguroso",
      "Facilitar la comprensión rápida al tender un puente cognitivo entre lo conocido y lo desconocido",
      "Alargar innecesariamente el tiempo de exposición ante el público"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1012",
    "question": "¿Qué caracteriza a una «pregunta de escala» (del 1 al 10) en una sesión de coaching o mediación?",
    "options": [
      "Medir con un termómetro la temperatura ambiental de la sala de reuniones",
      "Permitir al usuario cuantificar percepciones subjetivas (motivación, satisfacción, urgencia) y explorar pasos concretos para mejorar",
      "Evaluar la estatura física de los candidatos a un puesto de trabajo"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1013",
    "question": "¿Qué indica el paralingüismo cuando un hablante introduce abundantes muletillas («eh...», «este...», «o sea») en su discurso?",
    "options": [
      "Una elocuencia deslumbrante propia de los mejores estadistas",
      "Inseguridad, vacilación, falta de preparación o necesidad de tiempo para procesar la siguiente idea",
      "Un acento extranjero de origen escandinavo"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1014",
    "question": "En la resolución de quejas con clientes molestos, ¿cuál es el primer paso indispensable según el protocolo de atención profesional?",
    "options": [
      "Interrumpirlos inmediatamente para señalar que no tienen la razón",
      "Derivarlos a otra oficina sin escuchar los detalles de su reclamo",
      "Escuchar activamente su malestar sin interrumpir, mostrar empatía y validar su frustración antes de ofrecer soluciones"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1015",
    "question": "¿Qué beneficio aporta el «contacto visual inclusivo» repartido por todo el auditorio durante una conferencia?",
    "options": [
      "Hace que cada sector de la sala se sienta reconocido, implicado y conectado con el ponente",
      "Permite al conferenciante controlar quién bosteza para expulsarlo de la sala",
      "Provoca nerviosismo incontrolable en todos los asistentes"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1016",
    "question": "En teoría de la comunicación, ¿qué es la «fidelidad del mensaje»?",
    "options": [
      "La promesa por escrito de no revelar información comercial a los competidores",
      "El grado de correspondencia exacta entre la intención del emisor y el significado finalmente decodificado por el receptor",
      "El número de veces que un mensaje se reenvía por correo electrónico"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1017",
    "question": "¿Qué comunica una inclinación lateral leve de la cabeza (head tilt) mientras se escucha a un interlocutor?",
    "options": [
      "Interés genuino, receptividad, calidez y atención concentrada",
      "Sordera completa en el oído opuesto al movimiento",
      "Deseo vehemente de iniciar un combate físico"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1018",
    "question": "¿Cuál es el principal peligro del estilo de comunicación autoritario o agresivo en la gestión de equipos?",
    "options": [
      "Que los colaboradores se vuelvan demasiado independientes y autónomos",
      "Que el ambiente de trabajo resulte excesivamente silencioso y relajado",
      "Fomenta el miedo, destruye la seguridad psicológica, inhibe la innovación y propicia la fuga de talento"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1019",
    "question": "¿En qué consiste la técnica comunicativa de «claudicación simulada»?",
    "options": [
      "Aceptar que el interlocutor pueda tener parte de razón en su argumento sin abandonar las propias convicciones",
      "Rendirse incondicionalmente ante el primer desacuerdo manifestado",
      "Fingir una lesión en una pierna durante una reunión presencial"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1020",
    "question": "Al redactar un mensaje de desacuerdo por escrito, ¿por qué conviene evitar expresiones tajantes como «estás totalmente equivocado»?",
    "options": [
      "Porque aumentan el costo del envío de correos postales",
      "Porque polarizan el debate, generan hostilidad inmediata y cierran las puertas al entendimiento constructivo",
      "Porque la gramática española prohíbe el uso de adverbios terminados en -mente"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1021",
    "question": "¿Qué función cumple el «resumen final» en la clausura de una reunión de trabajo?",
    "options": [
      "Fijar con claridad los acuerdos alcanzados, los responsables de cada tarea y los plazos de entrega comprometidos",
      "Repetir todas las anécdotas cómicas contadas durante la mañana",
      "Impedir que los asistentes formulen cualquier pregunta sobre el presupuesto"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1022",
    "question": "¿Qué transmite un apretón de manos extremadamente flojo («mano de pescado muerto»)?",
    "options": [
      "Falta de energía, inseguridad, apatía o desinterés en el encuentro interpersonal",
      "Una fuerza física hercúlea contenida por cortesía",
      "Una profunda familiaridad forjada tras décadas de amistad"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1023",
    "question": "En la teoría de la comunicación interpersonal, ¿qué representa la «ventana de Johari»?",
    "options": [
      "Un modelo que ilustra la interacción entre lo que uno conoce de sí mismo y lo que los demás conocen de él",
      "Un catálogo arquitectónico de ventanales para salas de conferencias",
      "Una aplicación informática para bloquear anuncios en la red"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1024",
    "question": "¿Qué cuadrante de la ventana de Johari contiene información que otros ven en nosotros pero de la que nosotros no somos conscientes?",
    "options": [
      "Área pública",
      "Área ciega (blind spot)",
      "Área oculta o privada"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1025",
    "question": "¿Qué actitud demuestra una persona que practica la «asertividad empática» al rechazar una solicitud?",
    "options": [
      "Insultar a quien formuló la petición para que no vuelva a molestar",
      "Comprender la necesidad ajena y manifestar esa comprensión antes de fijar con amabilidad y firmeza el propio límite",
      "Aceptar la tarea a regañadientes y quejarse a espaldas del solicitante"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1026",
    "question": "¿Cuál es el valor del uso de pausas intencionadas antes de responder a una pregunta difícil en público?",
    "options": [
      "Permite pensar con serenidad la respuesta, proyecta aplomo y evita respuestas impulsivas o equivocadas",
      "Demuestra que el orador ha olvidado su lengua materna",
      "Obliga al auditorio a levantarse para comprobar el micrófono"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1027",
    "question": "En una negociación basada en intereses, ¿cuál es la diferencia fundamental entre una «posición» y un «interés»?",
    "options": [
      "La posición es lo que alguien demanda concretamente; el interés es la necesidad profunda, motivación o motivo subyacente que justifica esa demanda",
      "La posición siempre es legal; el interés siempre es financiero y secreto",
      "No existe diferencia; son sinónimos absolutos en derecho mercantil"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1028",
    "question": "¿Qué riesgo comunicativo entraña recurrir al sarcasmo en las comunicaciones de equipo escritas (chat o email)?",
    "options": [
      "El sarcasmo escrito carece de tono vocal y expresión facial, por lo que suele malinterpretarse como una ofensa o agresión directa",
      "Ocupa demasiado espacio en el disco duro del servidor",
      "Provoca que los ordenadores se bloqueen automáticamente"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1029",
    "question": "¿Qué describe el concepto de «comunicación ascendente» en el organigrama de una empresa?",
    "options": [
      "La transmisión de quejas, propuestas e informes desde los colaboradores hacia los niveles directivos y ejecutivos",
      "Las órdenes transmitidas desde la presidencia hacia los empleados de menor rango",
      "El intercambio de mensajes entre empresas que compiten en el mismo sector"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1030",
    "question": "¿Qué técnica consiste en solicitar una concesión desmesurada que previsiblemente será rechazada para luego plantear la solicitud real y más moderada?",
    "options": [
      "Técnica de la puerta en la cara (door-in-the-face)",
      "Técnica del pie en la puerta (foot-in-the-door)",
      "Técnica del disco rayado"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1031",
    "question": "¿Cuál es la clave para formular preguntas de retroalimentación que inviten a un debate sincero?",
    "options": [
      "Preguntar «¿Quién fue el culpable de este desastre?»",
      "Preguntar con tono abierto: «¿Qué aspectos consideráis que podríamos perfeccionar en la siguiente fase?»",
      "Obligar a responder mediante votación pública a mano alzada bajo vigilancia"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1032",
    "question": "¿Qué efecto comunicativo tiene asentir levemente con la cabeza mientras la otra persona expone su argumento?",
    "options": [
      "Comunica atención sostenida, alienta al hablante a continuar y valida que su mensaje está siendo recibido",
      "Indica que el oyente padece temblores musculares incontrolables",
      "Significa que se aprueba legalmente un contrato millonario"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },

  # --- 2. Modismos y Proverbios (32 questions: es_1033 to es_1064) ---
  {
    "id": "es_1033",
    "question": "¿Qué significa la locución popular «dar la campanada»?",
    "options": [
      "Tocar las campanas de una abadía al mediodía",
      "Causar gran sorpresa, conmoción o escándalo público por un suceso imprevisto o llamativo",
      "Llegar tarde al inicio de una misa parroquial"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1034",
    "question": "¿Qué describe la expresión «estar en el ojo del huracán»?",
    "options": [
      "Volar en avioneta de rescate durante una tormenta tropical",
      "Encontrarse en el centro neurálgico de una gran polémica, conflicto o controversia pública",
      "Tener una visión meteorológica privilegiada en el litoral"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1035",
    "question": "¿Qué expresa la frase «poner el grito en el cielo»?",
    "options": [
      "Clamar o manifestar una indignación, enfado o protesta desmedida ante un hecho considerado inaceptable",
      "Lanzar fuegos artificiales durante las fiestas de San Juan",
      "Cantar en un coro sacro en la cúpula de una catedral"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1036",
    "question": "¿Qué censura la locución «tirar la piedra y esconder la mano»?",
    "options": [
      "El lanzamiento deportivo de disco y jabalina en atletismo",
      "La hipocresía y cobardía de quien causa un daño o lanza una calumnia y luego finge inocencia ocultando su autoría",
      "El juego infantil de la rayuela en las plazas públicas"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1037",
    "question": "¿Qué reprocha el adagio evangélico «ver la paja en el ojo ajeno y no la viga en el propio»?",
    "options": [
      "Reparar con minuciosidad en los pequeños defectos ajenos ignorando los propios y mucho más graves",
      "La falta de gafas de protección en los trabajos de carpintería",
      "La mala calidad del trigo cosechado en verano"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1038",
    "question": "¿Qué significa «hacer de la necesidad virtud»?",
    "options": [
      "Ingresar en una orden religiosa de voto de pobreza",
      "Saber sobrellevar una situación adversa o ineludible sacando de ella el mejor partido y provecho posible",
      "Comprar artículos de lujo con créditos bancarios usurarios"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1039",
    "question": "¿Qué expresa la sentencia «A río revuelto, ganancia de pescadores»?",
    "options": [
      "Los ríos con corrientes bravas albergan peces de mayor valor comercial",
      "Las situaciones de confusión, caos o desorden son aprovechadas por oportunistas para obtener beneficios personales",
      "Los pescadores deportivos deben portar licencia fluvial homologada"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1040",
    "question": "¿Qué constata el refrán «Genio y figura hasta la sepultura»?",
    "options": [
      "Los escultores deben tallar sus propios monumentos fúnebres",
      "El carácter, temperamento y costumbres fundamentales de una persona se mantienen inalterables a lo largo de toda su vida",
      "La genética determina la esperanza de vida biológica"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1041",
    "question": "¿Qué paradoja señala el dicho popular «En casa del herrero, cuchillo de palo»?",
    "options": [
      "La falta o carencia de algo justo en el lugar donde por lógica debería abundar o ser más fácil de obtener",
      "Que los herreros prefieren fabricar utensilios de cocina en madera de roble",
      "Que las herramientas metálicas desgastan los muebles del hogar"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1042",
    "question": "¿Qué advierte la sentencia «Mal de muchos, consuelo de tontos»?",
    "options": [
      "Que una epidemia contagiosa se combate mejor con medicación colectiva",
      "Que consolarse de una desgracia propia solo porque otros también la padecen es una actitud insensata y necia",
      "Que los bufones medievales se alegraban de las tristezas del rey"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1043",
    "question": "¿Qué consagra la máxima jurídica y coloquial «Quien calla, otorga»?",
    "options": [
      "Que quien no objeta, discrepa ni contradice una afirmación o acusación en el momento oportuno parece dar su tácito consentimiento",
      "Que el voto silencioso en el parlamento equivale a una abstención formal",
      "Que los monjes de clausura reciben concesiones testamentarias directas"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1044",
    "question": "¿Qué aconseja el principio «A grandes males, grandes remedios»?",
    "options": [
      "Ante situaciones críticas, desesperadas o sumamente graves, se deben aplicar medidas radicales, enérgicas y valientes",
      "Los hospitales comarcales deben ampliar sus camas de terapia intensiva",
      "Las enfermedades crónicas deben tratarse únicamente con remedios caseros"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1045",
    "question": "¿Qué significa la locución familiar «ser coser y cantar»?",
    "options": [
      "Fabricar trajes regionales en un taller de costura tradicional",
      "Tratarse de una tarea sumamente fácil, sencilla y rápida de llevar a cabo con éxito",
      "Padecer problemas de afinación al cantar villancicos navideños"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1046",
    "question": "¿A qué alude la expresión «estar en la luna de Valencia»?",
    "options": [
      "Contemplar el satélite terrestre desde las playas levantinas",
      "Estar sumamente distraído, despistado o no enterarse de lo que sucede alrededor",
      "Haber reservado hotel durante las fiestas falleras con antelación"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1047",
    "question": "¿Qué significa la frase «llevarse el gato al agua»?",
    "options": [
      "Bañar a una mascota felina con jabón antiparasitario",
      "Vencer a los contrincantes en una disputa o triunfar en una empresa difícil frente a los competidores",
      "Navegar en velero por aguas poco profundas"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1048",
    "question": "¿Qué significa calificar un asunto diciendo que «no es moco de pavo»?",
    "options": [
      "Que no tiene ningún valor biológico en avicultura",
      "Que es una cuestión de considerable importancia, dificultad, valor o trascendencia",
      "Que carece por completo de interés científico"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1049",
    "question": "¿Qué significa la frase coloquial «meter la pata»?",
    "options": [
      "Cometer una equivocación, torpeza o indiscreción involuntaria",
      "Introducir el pie en un calzado de talla más pequeña",
      "Zancadillear deliberadamente a un compañero de clase"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1050",
    "question": "¿Qué censura la expresión «hacer leña del árbol caído»?",
    "options": [
      "La tala indiscriminada de bosques protegidos tras un temporal",
      "Atacar, humillar o ensañarse con quien ha caído en desgracia o ha perdido su poder y posición",
      "Comprar combustible vegetal para estufas de biomasa"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1051",
    "question": "¿Qué enseña el proverbio «Nadie es profeta en su tierra»?",
    "options": [
      "Los vaticinios astronómicos deben publicarse en observatorios extranjeros",
      "Rara vez se reconoce y valora el mérito y talento de una persona entre sus propios vecinos, familiares o compatriotas",
      "Los pasaportes nacionales pierden validez fuera del continente"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1052",
    "question": "¿Qué aliento brinda el refrán «Dios aprieta pero no ahoga»?",
    "options": [
      "Las pruebas, crisis y penalidades de la vida son duras pero nunca sobrepasan la capacidad humana de resistencia y superación",
      "La respiración diafragmática ayuda en situaciones de asfixia",
      "Los cinturones de seguridad no deben ajustarse en exceso"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1053",
    "question": "¿Qué prudencia recomienda el dicho «Nunca digas de este agua no beberé»?",
    "options": [
      "Analizar químicamente el agua de manantial antes de ingerirla",
      "No asegurar tajantemente que jamás se incurrirá en una determinada conducta, pues las circunstancias pueden cambiar",
      "Evitar beber agua fría tras realizar ejercicios agotadores"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1054",
    "question": "¿Qué sospecha ratifica el refrán «Cuando el río suena, agua lleva»?",
    "options": [
      "Las centrales hidroeléctricas necesitan caudal constante",
      "Los rumores persistentes y extendidos suelen tener algún fundamento o base de verdad, aunque contengan exageraciones",
      "El sonido de las cascadas ahuyenta a los depredadores nocturnos"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1055",
    "question": "¿Qué explica la paradoja «Quien bien te quiere, te hará llorar»?",
    "options": [
      "El verdadero afecto no complace con adulaciones falsas, sino que corrige con sinceridad y firmeza para el bien del otro",
      "Las relaciones de pareja deben fundamentarse en el sufrimiento continuo",
      "Los profesores estrictos deben suspender sistemáticamente a sus pupilos"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1056",
    "question": "¿Qué determinación aconseja la locución «A lo hecho, pecho»?",
    "options": [
      "Hacer ejercicio cardiovascular para ensanchar el tórax",
      "Asumir con valentía, resignación y entereza las consecuencias irreparables de las propias acciones pasadas",
      "Confeccionar chalecos protectores con tela acolchada"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1057",
    "question": "¿Qué reconoce el adagio «Cada maestrillo tiene su librillo»?",
    "options": [
      "Que cada profesional, maestro o individuo posee su propio método, técnica particular o modo de hacer las cosas",
      "Que las escuelas rurales deben editar sus propios manuales escolares",
      "Que las bibliotecas públicas deben catalogar los textos pedagógicos"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1058",
    "question": "¿Qué denuncia la máxima «Aunque la mona se vista de seda, mona se queda»?",
    "options": [
      "El maltrato a animales en espectáculos circenses itinerantes",
      "Que las apariencias exteriores, adornos lujosos o atuendos no pueden encubrir los defectos congénitos o la verdadera naturaleza vulgar de alguien",
      "El elevado precio de los tejidos de seda natural importados de Asia"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1059",
    "question": "¿Qué significa la expresión «echar agua al mar»?",
    "options": [
      "Realizar un esfuerzo inútil, baldío y redundante que no aporta nada a lo que ya abunda",
      "Navegar a vela en alta mar durante tormentas severas",
      "Verter residuos contaminantes en las playas costeras"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1060",
    "question": "¿Qué censura la frase «poner una vela a Dios y otra al diablo»?",
    "options": [
      "La dualidad hipócrita de quien intenta quedar bien y complacer simultáneamente a dos bandos o intereses totalmente opuestos e incompatibles",
      "Las ceremonias litúrgicas celebradas en criptas oscuras",
      "La fabricación de cirios con cera de abeja natural"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1061",
    "question": "¿Qué significa la locución «hacer la cama» a alguien en lenguaje figurado?",
    "options": [
      "Colocar sábanas limpias en el dormitorio de invitados",
      "Conspirar en secreto o actuar a traición para perjudicar a un compañero y provocar su caída o destitución",
      "Comprar muebles de dormitorio en unos grandes almacenes"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1062",
    "question": "¿Qué expresa el modismo «no tener ni pies ni cabeza»?",
    "options": [
      "Un fósil incompleto hallado en un yacimiento paleontológico",
      "Carecer por completo de sentido, lógica, orden o coherencia razonable",
      "Una escultura mutilada de la época grecorromana"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1063",
    "question": "¿Qué significa la frase «estar en el candelero»?",
    "options": [
      "Gozar de gran notoriedad, fama, vigencia o protagonismo en la actualidad pública",
      "Fabricar candelabros de bronce para iglesias barrocas",
      "Padecer una quemadura accidental con una cerilla encendida"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1064",
    "question": "¿Qué significa el modismo «no pegar ojo» en toda la noche?",
    "options": [
      "Padecer ceguera temporal a causa de una conjuntivitis aguda",
      "No haber podido conciliar el sueño en absoluto; pasar la noche en vela",
      "Negarse a mirar fotografías antiguas de la infancia"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },

  # --- 3. Gramática y Sintaxis (31 questions: es_1065 to es_1095) ---
  {
    "id": "es_1065",
    "question": "¿Por qué se utiliza el subjuntivo en «Busco una secretaria que hable alemán fluidamente»?",
    "options": [
      "Porque el antecedente del pronombre relativo es inespecífico, hipotético o desconocido para el hablante",
      "Porque el verbo buscar exige siempre indicativo",
      "Porque el alemán es una lengua extranjera no romance"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1066",
    "question": "En la frase «Habla como si fuera un catedrático eminente», ¿qué valor temporal y modal aporta la locución «como si»?",
    "options": [
      "Realidad indiscutible y comprobada empíricamente",
      "Comparación hipotética o irreal en subjuntivo",
      "Mandato imperativo de cortesía institucional"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1067",
    "question": "En la oración «A mí me duelen las piernas tras la caminata», ¿cuál es el sujeto gramatical de la frase?",
    "options": [
      "El pronombre 'a mí'",
      "El pronombre átono 'me'",
      "El sintagma nominal plural 'las piernas' (que concuerda con el verbo 'duelen')"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1068",
    "question": "¿Qué función sintáctica cumple «alcalde» en «Los vecinos eligieron alcalde a don Julián»?",
    "options": [
      "Complemento predicativo del complemento directo ('a don Julián')",
      "Complemento circunstancial de tiempo",
      "Sujeto agente en voz pasiva analítica"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1069",
    "question": "¿Qué valor temporal tiene el futuro simple en la expresión: «¿Quién será ese caballero a estas horas?»?",
    "options": [
      "Futuro cronológico remoto",
      "Futuro de conjetura o probabilidad en el presente",
      "Futuro de mandato legal imperativo"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1070",
    "question": "¿Cuál de las siguientes locuciones adverbiales denota 'ocultamente y con disimulo'?",
    "options": [
      "A bombo y platillo",
      "A campo traviesa",
      "A hurtadillas"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1071",
    "question": "En la estructura causativa «El profesor hizo repetir el ejercicio a los alumnos», ¿qué función cumple el infinitivo?",
    "options": [
      "Forma parte de una perífrasis causativa con infinitivo que rige complemento",
      "Funciona como sujeto paciente pasivo",
      "Es un adjetivo calificativo explicativo"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1072",
    "question": "¿Cuál de las siguientes oraciones contiene una proposición subordinada causal correctamente construida?",
    "options": [
      "Iré a tu fiesta a menos que haga mal tiempo",
      "No pudimos salir de excursión porque las carreteras estaban anegadas",
      "Estudiamos mucho a fin de que nos aprobaran a todos"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1073",
    "question": "¿Qué clase de pronombre es «cualquiera» en la frase «Cualquiera puede aprender las reglas del ajedrez»?",
    "options": [
      "Pronombre demostrativo de lejanía",
      "Pronombre relativo con tilde",
      "Pronombre indefinido"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1074",
    "question": "¿Cuál es la forma del pretérito imperfecto de subjuntivo para la primera persona del plural de «saber»?",
    "options": [
      "Supiéramos o supiésemos",
      "Sabieramos o sabiésemos",
      "Sepamos nosotros"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1075",
    "question": "¿Cuál de las siguientes frases presenta un empleo correcto de las locuciones distributivas?",
    "options": [
      "Los soldados se apostaron sendos guardias en la puerta",
      "Los dos ganadores recibieron sendas medallas de oro (una cada uno)",
      "Vimos una senda película en el cine del centro"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1076",
    "question": "¿Cuál es el sujeto en la oración pasiva «La nueva ley fue aprobada por unanimidad parlamentaria»?",
    "options": [
      "Por unanimidad parlamentaria",
      "El parlamento democrático",
      "La nueva ley (sujeto paciente)"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1077",
    "question": "¿Cuál es el valor gramatical de «por doquier» en una frase descriptiva?",
    "options": [
      "Locución adverbial de lugar que significa 'por todas partes'",
      "Locución prepositiva de tiempo futuro",
      "Conjunción concesiva coordinada"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1078",
    "question": "¿Qué tipo de complemento introduce la preposición «con» en «Cortó la soga con un cuchillo afilado»?",
    "options": [
      "Complemento circunstancial de compañía",
      "Complemento circunstancial de instrumento",
      "Complemento de régimen preposicional de causa"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1079",
    "question": "En la frase «Se despidieron abrazándose calurosamente», ¿qué tipo de gerundio encontramos?",
    "options": [
      "Gerundio de posterioridad censurado",
      "Gerundio partitivo incorrecto",
      "Gerundio modal que indica la manera en que se produjo la despedida"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1080",
    "question": "¿Cuál de los siguientes verbos intransitivos de movimiento rige habitualmente complemento circunstancial de dirección con «hacia»?",
    "options": [
      "Caminar (caminar hacia el bosque)",
      "Permanecer (permanecer hacia el bosque)",
      "Yacer (yacer hacia la colina)"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1081",
    "question": "¿Qué función cumple «de que» en la oración «Estoy seguro de que vendrá mañana»?",
    "options": [
      "Complemento del verbo vender",
      "Término de la preposición en un complemento del adjetivo «seguro»",
      "Sujeto agente en voz activa"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1082",
    "question": "¿Cuál es la forma del imperativo de segunda persona del singular con pronombre enclítico para el verbo «ponerse»?",
    "options": [
      "Pónte el abrigo",
      "Ponté el abrigo",
      "Ponte el abrigo (palabra llana sin tilde)"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1083",
    "question": "¿Qué tipo de proposición subordinada es la que empieza por «quien» en «Quien a buen árbol se arrima, buena sombra le cobija»?",
    "options": [
      "Proposición subordinada adjetiva sustantivada en función de sujeto",
      "Proposición subordinada consecutiva ponderativa",
      "Proposición subordinada comparativa sincrónica"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1084",
    "question": "¿Cuál de las siguientes frases presenta una apócope correcta del adjetivo ante sustantivo masculino singular?",
    "options": [
      "Un bueno muchacho",
      "Un buen muchacho",
      "Un muchacho buen"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1085",
    "question": "¿Cuál es la forma culta de superlativo para el adjetivo «amable»?",
    "options": [
      "Amabilísimo",
      "Amablísimo",
      "Muy amabilérrimo"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1086",
    "question": "¿Qué tiempo verbal expresa una acción futura anterior a otra acción futura («Para las diez de la noche ya habré cenado»)?",
    "options": [
      "Condicional perfecto de indicativo",
      "Futuro compuesto o perfecto de indicativo",
      "Pretérito anterior de indicativo"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1087",
    "question": "¿Cuál de las siguientes palabras funciona como conjunción disyuntiva distributiva?",
    "options": [
      "Porque",
      "Aunque",
      "Bien... bien... (o 'ya... ya...')"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1088",
    "question": "¿Cuál es la función del elemento subrayado en «María compró una tarta [para los niños]»?",
    "options": [
      "Complemento circunstancial de destinatario o fin",
      "Complemento agente obligatorio",
      "Complemento directo duplicado"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1089",
    "question": "En la frase «Viven cerca de la catedral», ¿qué categoría tiene el grupo «cerca de»?",
    "options": [
      "Locución conjuntiva concesiva",
      "Locución prepositiva de lugar",
      "Adjetivo determinativo numeral"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1090",
    "question": "¿Cuál de las siguientes formas verbales es un pretérito perfecto simple de indicativo irregular?",
    "options": [
      "Comí",
      "Partí",
      "Anduve"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1091",
    "question": "¿Qué función cumple «muy» en la oración «El río bajaba muy crecido»?",
    "options": [
      "Adverbio de grado modificador del adjetivo participial 'crecido'",
      "Sustantivo en aposición al sujeto río",
      "Pronombre demostrativo neutro"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1092",
    "question": "¿Cuál es el femenino correspondiente al sustantivo «actor»?",
    "options": [
      "Actora judicial",
      "Actriz",
      "Actriz en teatro y actora siempre en cine"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1093",
    "question": "En la frase «¡Ojalá llueva mañana en el valle!», ¿qué valor oracional tiene el término «ojalá»?",
    "options": [
      "Interjección desiderativa que rige obligatoriamente el modo subjuntivo",
      "Adverbio de tiempo pasado con indicativo",
      "Preposición arcaica castellana"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1094",
    "question": "¿Cuál de las siguientes oraciones contiene una subordinada concesiva?",
    "options": [
      "Por más que intente convencerme, no cambiaré mi postura",
      "Tan pronto como regreses del viaje, llámame por teléfono",
      "Dado que no asististe a la reunión, perdiste tu turno de voto"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1095",
    "question": "¿Qué función cumple el pronombre «lo» en «—¿Es prudente don Juan? —Sí que lo es»?",
    "options": [
      "Complemento directo masculino",
      "Pronombre neutro con función de atributo invariable",
      "Complemento indirecto atenuado"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },

  # --- 4. Ortografía y Acentuación (31 questions: es_1096 to es_1126) ---
  {
    "id": "es_1096",
    "question": "¿Cómo se acentúa en español el latinismo que designa el saldo negativo en las cuentas públicas?",
    "options": [
      "Déficit (esdrújula con tilde en la 'e')",
      "Deficit (sin tilde)",
      "Deficít (aguda con tilde final)"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1097",
    "question": "¿Cuál es la adaptación ortográfica oficial de la palabra latina 'quorum' al español recomendada por la RAE?",
    "options": [
      "Quórum (con 'q' y tilde)",
      "Cuórum (adaptada con 'c' y tilde en la 'o')",
      "Cuorum (sin tilde)"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1098",
    "question": "¿Cuál de los siguientes términos admite válidamente dos acentuaciones prosódicas reconocidas por la RAE?",
    "options": [
      "Mesa",
      "Árbol",
      "Período o periodo"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1099",
    "question": "¿Cuál es la regla de escritura para los prefijos que se anteponen a una base léxica pluriverbal (compuesta de varias palabras)?",
    "options": [
      "Se escriben separados de la base sin guion (por ejemplo: «pro derechos humanos», «anti pena de muerte»)",
      "Se unen con un guion obligatorio al primer elemento",
      "Se funden en una sola palabra gigantesca"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1100",
    "question": "¿Qué signo de puntuación se utiliza convencionalmente en español para encerrar incisos aclaratorios o acotaciones en obras dramáticas?",
    "options": [
      "El asterisco (*)",
      "La raya o guion largo (—)",
      "La barra diagonal (/)"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1101",
    "question": "¿Cuál es la abreviatura normativa de la palabra «página» en singular?",
    "options": [
      "pg.",
      "pág.",
      "Ambas se admiten en la práctica tipográfica, pero 'pág.' (o 'p.') es la preceptiva tradicional"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1102",
    "question": "¿Cuál de las siguientes palabras que contienen la letra «w» corresponde al elemento químico metálico de número 74?",
    "options": [
      "Wolframio o volframio",
      "Volfram con 'v' exclusivamente",
      "Wólframo"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1103",
    "question": "¿Cómo se escribe el plural de las siglas en la ortografía formal del español?",
    "options": [
      "Añadiendo una 's' minúscula al final: «las ONG's»",
      "Las siglas son invariables en plural en su forma gráfica («las ONG»), marcándose el plural únicamente en los determinantes",
      "Duplicando todas las letras obligatoriamente: «las OONNGG»"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1104",
    "question": "¿Cuál es la jerarquía de comillas preferida por la Real Academia Española en textos hispánicos?",
    "options": [
      "Las comillas inglesas dobles (\" \")",
      "Las comillas simples (' ')",
      "Las comillas angulares o latinas (« ») en primer nivel"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1105",
    "question": "¿Cuál de las siguientes formas está correctamente acentuada para el superlativo del término latino 'superávit'?",
    "options": [
      "Superávit (llana terminada en consonante distinta de n o s)",
      "Superavit",
      "Súperavit"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1106",
    "question": "¿Por qué no se coloca punto tras los signos de interrogación (?) o exclamación (!) de cierre?",
    "options": [
      "Porque los teclados modernos no lo permiten",
      "Porque el propio signo de cierre ya incorpora el valor del punto ortográfico final",
      "Porque las oraciones exclamativas no se consideran oraciones completas"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1107",
    "question": "¿Cuál de los siguientes términos científicos procedentes del griego se escribe con la combinación «mn-» en su forma etimológica culta?",
    "options": [
      "Nemotécnico o mnemotécnico (ambas válidas, siendo 'mnemotécnico' la culta)",
      "Mnemotécnico exclusivamente",
      "Nemotecnia sin alternativa"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1108",
    "question": "¿Cuál es la grafía correcta para la adaptación española del término inglés 'sandwich'?",
    "options": [
      "Sandwiche",
      "Sándwich (con tilde por ser llana terminada en consonante distinta de n o s)",
      "Sangüiche"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1109",
    "question": "¿Cuál es la forma correcta para la palabra que alude a las sustancias químicas perjudiciales generadas por combustión de hidrocarburos?",
    "options": [
      "Dióxido",
      "Dioxido",
      "Diócsido"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1110",
    "question": "¿Por qué la palabra «clímax» lleva tilde ortográfica?",
    "options": [
      "Por ser esdrújula irregular",
      "Por ser palabra llana terminada en la consonante 'x' (distinta de n o s)",
      "Por contener una vocal abierta tónica"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1111",
    "question": "¿Cuál de las siguientes formas es correcta para el sustantivo que designa la persona que conduce profesionalmente un automóvil?",
    "options": [
      "Chófer o chofer (ambas variantes acentuales son plenamente válidas y admitidas por la RAE)",
      "Chófer exclusivamente",
      "Chofer exclusivamente"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1112",
    "question": "¿Cuál de los siguientes términos está correctamente escrito con «b» según las normas ortográficas?",
    "options": [
      "Burbuja",
      "Vurbuja",
      "Burbuxa"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1113",
    "question": "¿Cuál es la grafía correcta para el sustantivo que designa una sucesión rápida e ininterrumpida de disparos de artillería?",
    "options": [
      "Ráfaga",
      "Rafaga",
      "Raphaga"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1114",
    "question": "¿Cuál de las siguientes opciones contiene un acrónimo lexicalizado que debe escribirse enteramente en minúsculas?",
    "options": [
      "OVNI",
      "Ovni",
      "ovni (sustantivo común plenamente incorporado al idioma)"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1115",
    "question": "¿Cuál es la grafía correcta para el término que nombra la capa gaseosa que envuelve la Tierra?",
    "options": [
      "Atmósfera o atmosfera (ambas variantes prosódicas válidas, predominando 'atmósfera')",
      "Atmosfera con zeda",
      "Atmósfera con doble ese"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1116",
    "question": "¿Cuál es la forma ortográficamente correcta para el término que alude a un documento histórico sellado?",
    "options": [
      "Papiro",
      "Papiro con tilde",
      "Pápiro en lengua arcaica"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1117",
    "question": "¿Cuál de los siguientes términos derivados del verbo «escribir» conserva la letra «b» patrimonial?",
    "options": [
      "Escribano",
      "Escrivano",
      "Escriván"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1118",
    "question": "¿Cuál es la regla de escritura para los números de cuatro cifras (como los años) en relación con el punto separador de millares?",
    "options": [
      "Los años se escriben con punto obligatorio: «año 2.024»",
      "Los años y las cifras de cuatro dígitos no llevan punto ni espacio separador: «año 2024»",
      "Deben escribirse siempre con coma: «año 2,024»"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1119",
    "question": "¿Cuál es la grafía correcta para el sustantivo que designa un espectáculo cinematográfico del oeste norteamericano?",
    "options": [
      "Western",
      "Wéstern (adaptada con tilde gráfica)",
      "Guestern"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1120",
    "question": "¿Por qué la palabra «fútbol» lleva tilde en España y gran parte de América, mientras que en México se dice «futbol» sin tilde?",
    "options": [
      "Porque en España se adaptó como palabra llana («fútbol») y en México y Centroamérica se adaptó como aguda («futbol»)",
      "Porque los mexicanos cometen faltas ortográficas constantes",
      "Porque la FIFA dictamina la acentuación de cada país"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1121",
    "question": "¿Cuál de las siguientes formas es correcta para la palabra que significa 'cada uno de los extremos de un eje'?",
    "options": [
      "Polo",
      "Pólo con tilde diacrítica",
      "Poló"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1122",
    "question": "¿Cuál de los siguientes términos está correctamente escrito con «g»?",
    "options": [
      "Geometría",
      "Jeometría",
      "Geometrilla"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1123",
    "question": "¿Cuál de las siguientes opciones contiene un término con la grafía «cc» correcta en su raíz?",
    "options": [
      "Traducción",
      "Tradución",
      "Traducsión"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1124",
    "question": "¿Cómo se escribe correctamente la palabra que nombra el aparato que mide la presión atmosférica?",
    "options": [
      "Barómetro (esdrújula con tilde)",
      "Barometro",
      "Varómetro"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1125",
    "question": "¿Cuál de las siguientes formas es la correcta para el participio del verbo «describir»?",
    "options": [
      "Descrito (o descripto en zonas de América)",
      "Describido",
      "Descrivido"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1126",
    "question": "¿Cuál es la grafía correcta para el sustantivo que designa un conjunto estructurado de asignaturas y materias de estudio?",
    "options": [
      "Currículo (forma hispanizada con tilde) o currículum",
      "Curriculum sin tilde ni cursiva",
      "Currícula en masculino singular"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },

  # --- 5. Dificultades y Trampas del idioma (31 questions: es_1127 to es_1157) ---
  {
    "id": "es_1127",
    "question": "¿Por qué es incorrecto decir «*¿Cuyo es este teléfono?» para preguntar por el propietario de un objeto?",
    "options": [
      "Porque «cuyo» es exclusivamente un pronombre relativo posesivo que vincula dos sustantivos, y no un interrogativo; debe decirse «¿De quién es este teléfono?»",
      "Porque teléfono no admite posesivos en español",
      "Porque debe decirse «*¿De cuyo es este teléfono?»"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1128",
    "question": "¿Cuál es la diferencia entre los parónimos «lívido» y «libido»?",
    "options": [
      "«Lívido» alude a la fuerza muscular; «libido» a la palidez",
      "«Lívido» significa amoratado o intensamente pálido por el terror; «libido» (voz llana) designa el deseo o pulsión sexual",
      "Son variantes sinónimas de la fisiología digestiva"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1129",
    "question": "¿Qué diferencia existe entre «espirar» con 's' y «expirar» con 'x'?",
    "options": [
      "«Espirar» es expulsar el aire de los pulmones al respirar; «expirar» es morir o terminar el plazo de validez de algo",
      "«Expirar» es tomar aire fresco; «espirar» es perder un juicio",
      "Son dos formas alternativas del verbo respirar en latín"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1130",
    "question": "¿Cuál es la diferencia entre los adjetivos «salubre» y «salobre»?",
    "options": [
      "«Salubre» significa que tiene sabor salado; «salobre» significa saludable",
      "«Salubre» significa bueno para la salud o higiénico; «salobre» significa que contiene sal o tiene sabor a sal (como el agua salobre)",
      "Son términos botánicos idénticos aplicados a las algas"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1131",
    "question": "¿Qué diferencia existe entre «injerencia» e «ingestión / ingerir»?",
    "options": [
      "«Injerencia» (con 'j') es la intromisión o entrometimiento ilícito en asuntos ajenos; «ingerir» (con 'g') es tragar o introducir alimentos por la boca",
      "«Injerencia» es digestión rápida; «ingerir» es opinar en política",
      "No existe la palabra injerencia con jota"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1132",
    "question": "¿Cuál es la diferencia entre «prejuicio» y «perjuicio»?",
    "options": [
      "«Prejuicio» es una opinión previa generalmente desfavorable formada sin conocimiento; «perjuicio» es un daño material o moral ocasionado a alguien",
      "«Prejuicio» es una herida física; «perjuicio» es una idea preconcebida",
      "Son sinónimos intercambiables en sentencias judiciales"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1133",
    "question": "¿Por qué es redundante la expresión «lapso de tiempo»?",
    "options": [
      "Porque «lapso» significa precisamente 'período o espacio de tiempo transcurrido entre dos límites'",
      "Porque lapso solo se aplica a los relojes de arena",
      "Porque la palabra tiempo exige artículos en plural"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1134",
    "question": "¿Por qué resulta pleonástica la frase «testigo presencial»?",
    "options": [
      "Porque un testigo es, por definición intrínseca, quien presencia o tiene conocimiento directo de un suceso",
      "Porque los testigos solo declaran en tribunales penales",
      "Porque la palabra presencial solo se aplica a clases escolares"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1135",
    "question": "¿Cuál de las siguientes expresiones con «honor» es la recomendada tradicionalmente para homenajear a una persona?",
    "options": [
      "«En honor de don Carlos» (construcción patrimonial recomendada)",
      "«En honor a don Carlos» (construcción muy extendida por influjo francés, hoy tolerada)",
      "Ambas opciones se utilizan, pero la norma culta tradicional prefiere «en honor de»"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1136",
    "question": "¿Cuál de las siguientes formas es correcta para el verbo que designa 'sumergir un cuerpo en agua'?",
    "options": [
      "Zambullir",
      "Zambullirse",
      "Ambas formas son correctas según sea transitivo o pronominal"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1137",
    "question": "¿Qué error contiene la frase «Apenas no llegó, comenzó a insultar a todos»?",
    "options": [
      "Uso superfluo e incorrecto de la negación «no», pues «apenas» ya significa 'tan pronto como' en este contexto",
      "Falta de concordancia verbal en insultar",
      "Uso erróneo de la preposición 'a'"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1138",
    "question": "¿Cuál es la forma correcta para la palabra que significa 'cosa que sirve de modelo o patrón ideal'?",
    "options": [
      "Arquetipo",
      "Arquetípo con tilde",
      "Arquitipo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1139",
    "question": "¿Cuál de las siguientes expresiones incurre en redundancia viciosa?",
    "options": [
      "Erario público (el erario es por definición el tesoro o hacienda pública)",
      "Hacienda fiscal",
      "Presupuesto general"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1140",
    "question": "¿Cuál es la diferencia entre «absceso» y «acceso»?",
    "options": [
      "«Absceso» es una acumulación de pus en un tejido; «acceso» es entrada, paso o arrebato emocional",
      "«Acceso» es herida infectada; «absceso» es contraseña informática",
      "Son dos formas alternativas de la lengua médica medieval"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1141",
    "question": "¿Por qué se desaconseja el término «recepcionar» en lugar de «recibir»?",
    "options": [
      "Porque es un verbo innecesario y redundante frente al verbo patrimonial «recibir», habitual en el lenguaje burocrático hinchado",
      "Porque solo puede usarse en hoteles de lujo",
      "Porque carece de tiempo participio"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1142",
    "question": "¿Cuál es la forma correcta de concordancia en «Hubo veintiún grados de temperatura» o «veintiuno grados»?",
    "options": [
      "Veintiún grados (apócope obligatoria ante sustantivo masculino)",
      "Veintiuno grados",
      "Veintiuno de grados"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1143",
    "question": "¿Qué diferencia existe entre «cariz» y «matiz»?",
    "options": [
      "«Cariz» es el aspecto que presenta un asunto; «matiz» es una gradación sutil de color o significado",
      "«Matiz» es un temporal marino; «cariz» es un tinte textil",
      "Son sinónimos idénticos procedentes del árabe"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1144",
    "question": "¿Cuál de las siguientes formas es correcta para el plural del término compuesto «coche cama»?",
    "options": [
      "Coches cama (o coches camas, admitiéndose ambas, con preferencia por 'coches cama')",
      "Coche camas exclusivamente",
      "Los coche cama invariable"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1145",
    "question": "¿Por qué es impropio decir «hacer hincapié en que...» con dequeísmo («*hacer hincapié de que»)?",
    "options": [
      "Porque la locución fija rige la preposición «en» («hacer hincapié en algo o en que...»)",
      "Porque exige el infinitivo en todos los casos",
      "Porque hincapié solo puede aplicarse a caminatas a pie"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1146",
    "question": "¿Cuál es la diferencia entre los parónimos «competer» y «competir»?",
    "options": [
      "«Competer» significa pertenecer o incumbir un asunto a alguien; «competir» significa contender o rivalizar",
      "«Competir» es un deber judicial; «competer» es jugar al fútbol",
      "No existe el verbo competer en el diccionario académico"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1147",
    "question": "¿Cuál es la forma correcta para la palabra que alude al dolor de cabeza intenso y recurrente?",
    "options": [
      "Migraña o jaqueca (ambas válidas y sinónimas)",
      "Migrania",
      "Jaqueca exclusivamente en hombres"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1148",
    "question": "¿Por qué es incorrecto decir «a grosso modo»?",
    "options": [
      "Porque la locución latina original no lleva preposición 'a': se dice simplemente «grosso modo»",
      "Porque debe decirse «a gran modo» en español",
      "Porque exige un complemento circunstancial de tiempo"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1149",
    "question": "¿Cuál de las siguientes formas es la correcta para expresar el adverbio de modo relativo a la mente?",
    "options": [
      "Mentalmente",
      "Mentealmente",
      "De mental forma"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1150",
    "question": "¿Cuál de las siguientes oraciones presenta una concordancia correcta con el término «medio» como adverbio?",
    "options": [
      "Ella estaba medio dormida por el cansancio (invariable como adverbio)",
      "Ella estaba media dormida por el cansancio (concordancia incorrecta de género)",
      "Ella estaba medio dormido"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1151",
    "question": "¿Cuál es la diferencia entre «espiar» y «expiar»?",
    "options": [
      "«Espiar» es observar secretamente con disimulo; «expiar» es borrar las culpas mediante un castigo o penitencia",
      "«Expiar» es mirar por una cerradura; «espiar» es rezar en una iglesia",
      "Son variantes ortográficas del mismo verbo medieval"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1152",
    "question": "¿Cuál de los siguientes términos designa con propiedad la 'salida o evacuación involuntaria de líquidos'?",
    "options": [
      "Fuga o escape",
      "Fugamiento",
      "Escapada deportiva"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1153",
    "question": "¿Qué error contiene la frase «A nivel de empresa tomaremos medidas» en registro formal?",
    "options": [
      "Uso abusivo e impreciso del calco «a nivel de», siendo preferible «en el ámbito de la empresa» o «en la empresa»",
      "Falta de tilde en la palabra medidas",
      "Concordancia incorrecta con el verbo tomar"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1154",
    "question": "¿Cuál de las siguientes formas es correcta para la conjunción condicional negativa?",
    "options": [
      "A menos que (seguida de subjuntivo)",
      "A menos de que",
      "Menos que nunca"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1155",
    "question": "¿Cuál es la diferencia entre los parónimos «infestar» e «infectar»?",
    "options": [
      "«Infectar» se refiere a gérmenes patógenos microscópicos; «infestar» se refiere a organismos parásitos visibles o plagas masivas",
      "«Infestar» ocurre solo en plantas; «infectar» solo en metales",
      "Son sinónimos idénticos de uso libre"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1156",
    "question": "¿Por qué es incorrecto decir «en base a» en textos de alta exigencia académica?",
    "options": [
      "Porque es una locución calco del italiano o francés censurada por la academia; se recomienda «sobre la base de», «a base de» o «con base en»",
      "Porque la palabra base solo puede utilizarse en geometría",
      "Porque exige el verbo en tiempo pretérito pluscuamperfecto"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1157",
    "question": "¿Cuál es la forma correcta del pretérito imperfecto de subjuntivo para el verbo «traducir»?",
    "options": [
      "Tradujera o tradujese",
      "Traduciera o traduciese",
      "Tradusiera"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },

  # --- 6. Vocabulario y Registros de la lengua (31 questions: es_1158 to es_1188) ---
  {
    "id": "es_1158",
    "question": "¿Qué significa el término filosófico «ataraxia» en la ética epicúrea y estoica?",
    "options": [
      "Estado de serenidad, tranquilidad e imperturbabilidad de ánimo frente a los avatares de la vida",
      "Enfermedad respiratoria que impide el habla",
      "Pérdida súbita del apetito ante un peligro inminente"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1159",
    "question": "¿Qué designa el concepto de «catarsis» en la Poética de Aristóteles?",
    "options": [
      "La purificación o liberación emocional y espiritual experimentada por el espectador mediante la compasión y el temor en la tragedia",
      "El aplauso unánime del público al caer el telón",
      "El vestuario multicolor empleado por los coristas griegos"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1160",
    "question": "¿Qué es la «heurística» en el ámbito de la ciencia y la resolución de problemas?",
    "options": [
      "El arte o técnica de idear, descubrir y resolver problemas mediante métodos prácticos o atajos mentales útiles",
      "El estudio dogmático de los textos religiosos medievales",
      "La catalogación cronológica de las especies extintas"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1161",
    "question": "¿Qué disciplina filosófica estudia la interpretación y comprensión profunda de los textos sagrados, literarios o jurídicos?",
    "options": [
      "La hermenéutica",
      "La entomología",
      "La numismática"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1162",
    "question": "¿Qué estudia la rama filosófica denominada «ontología»?",
    "options": [
      "El ser en cuanto ser, la naturaleza de la realidad y las categorías fundamentales de la existencia",
      "La clasificación de las aves rapaces ibéricas",
      "Los yacimientos minerales de oro y plata"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1163",
    "question": "¿Qué cualidad describe al adjetivo culto «facundo»?",
    "options": [
      "Que habla con gran facilidad, desenvoltura y elocuencia",
      "Falto de apetito y extremadamente débil",
      "Que comete errores gramaticales continuos"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1164",
    "question": "¿Qué describe a una persona «circunspecta»?",
    "options": [
      "Prudente, comedida, reservada y que mide con gravedad sus palabras y actos",
      "Aficionada a contar chistes de mal gusto en público",
      "Ágil en los saltos gimnásticos de trampolín"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1165",
    "question": "¿Qué significa el adjetivo «atrabiliario»?",
    "options": [
      "De temperamento colérico, violento, agrio, irritable o de mal genio",
      "Poseedor de grandes fortunas acumuladas legalmente",
      "Dedicado a la navegación en los mares polares"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1166",
    "question": "¿Qué significa calificar un estado emocional o físico de «lábil»?",
    "options": [
      "Inestable, frágil, movedizo o que cambia con extrema facilidad",
      "Sólido como una roca milenaria",
      "Pegajoso y adherente como la resina de pino"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1167",
    "question": "¿Qué define la conducta de una especie o persona «gregaria»?",
    "options": [
      "Que tiende a vivir en grupo o rebaño y sigue dócilmente las conductas mayoritarias",
      "Que prefiere la soledad absoluta en desiertos inhabitados",
      "Que solo se alimenta de carne cocida al fuego"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1168",
    "question": "¿Qué significa el término «tautología» en el discurso argumentativo?",
    "options": [
      "Repetición inútil y viciosa de un mismo pensamiento expresado con distintas o idénticas palabras («un triángulo tiene tres ángulos»)",
      "Un razonamiento deductivo matemáticamente irrefutable",
      "Un poema elegíaco en honor de un héroe de guerra"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1169",
    "question": "¿Qué corriente ética sitúa el placer individual y el bienestar sensorial como el fin supremo de la vida humana?",
    "options": [
      "El hedonismo",
      "El ascetismo",
      "El estoicismo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1170",
    "question": "¿Qué postura filosófica sostiene la negación radical de todo valor moral, creencia, sentido objetivo de la existencia o principio trascendente?",
    "options": [
      "El nihilismo",
      "El platonismo",
      "El tomismo escolástico"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1171",
    "question": "¿Qué doctrina metafísica identifica a Dios con el universo y con la naturaleza misma?",
    "options": [
      "El panteísmo",
      "El deísmo racional",
      "El politeísmo politeísta"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1172",
    "question": "¿Qué vocablo coloquial es ampliamente utilizado en países como Colombia, Venezuela o Ecuador para indicar que algo es 'fantástico, estupendo o muy bueno'?",
    "options": [
      "Chévere",
      "Bacán en el Río de la Plata",
      "Guay en el Caribe"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1173",
    "question": "¿Cómo se suele llamar popularmente al dinero en efectivo en varios países de Sudamérica (como Argentina, Colombia o Perú)?",
    "options": [
      "Plata",
      "Bronce",
      "Maravedí"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1174",
    "question": "¿Qué término sustituye comúnmente en Argentina a la palabra española «chaqueta» o «cazadora»?",
    "options": [
      "Campera",
      "Guardapolvo",
      "Saco de gala"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1175",
    "question": "¿Qué designa la palabra «chaval» en España, «chavo» en México y «pibe» en Argentina?",
    "options": [
      "Un muchacho, niño o joven",
      "Un policía de tráfico municipal",
      "Un billete de lotería premiado"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1176",
    "question": "¿Qué cualidad tiene un animal o planta «montaraz»?",
    "options": [
      "Que se ha criado libre en el monte y es silvestre, bravío o poco sociable",
      "Que ha sido domesticado en granjas avícolas",
      "Que carece de clorofila vegetal"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1177",
    "question": "¿Qué significa calificar el carácter de alguien de «mercurial»?",
    "options": [
      "Vivo, cambiante, voluble e ingenioso, como las propiedades del azogue o mercurio",
      "Intoxicado por el consumo de pescados azules",
      "Dedicado a la astronomía planetaria"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1178",
    "question": "¿Qué significa el sustantivo culto «animadversión»?",
    "options": [
      "Sentimiento de oposición, aversión, enemistad u hostilidad hacia alguien",
      "Atracción amorosa correspondida plenamente",
      "Afición apasionada a los espectáculos taurinos"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1179",
    "question": "¿Cuál es el significado del cultismo «abrogar» en derecho constitucional?",
    "options": [
      "Abolir, revocar o anular totalmente una ley, código o precepto legal",
      "Aprobar una ley por aclamación popular",
      "Prorrogar el mandato de un presidente por decreto"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1180",
    "question": "¿Qué diferencia existe en la terminología jurídica entre «abrogar» y «derogar»?",
    "options": [
      "«Abrogar» anula totalmente una ley; «derogar» anula parcialmente preceptos o artículos de una ley",
      "Son sinónimos absolutos sin distinción técnica alguna",
      "«Derogar» solo se aplica a convenios internacionales"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1181",
    "question": "¿Qué significa el adjetivo «execrable»?",
    "options": [
      "Digno de condena moral absoluta, abominable y detestable",
      "Digno de encomio, admiración y homenaje público",
      "Dudoso e imposible de comprobar mediante análisis"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1182",
    "question": "¿Qué significa la palabra «mendaz»?",
    "options": [
      "Mentiroso, falaz o propenso a decir mentiras deliberadas",
      "Pobre y que solicita limosna en las calles",
      "Veloz en la marcha atlética"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1183",
    "question": "¿Qué describe a una persona «contumaz»?",
    "options": [
      "Terca, obstinada y rebelde en mantener un error o actitud pese a las advertencias",
      "Sumisa y dócil ante las órdenes recibidas",
      "Generosa en el reparto de bienes hereditarios"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1184",
    "question": "¿Qué significa el término «concupiscible» en la antropología filosófica clásica?",
    "options": [
      "Apetito o facultad del alma inclinada hacia los bienes sensibles deleitables",
      "Facultad racional para deducir teoremas matemáticos",
      "Inclinación heroica hacia la muerte en combate"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1185",
    "question": "¿Qué significa el adjetivo «acendrado» en la prosa clásica?",
    "options": [
      "Puro, depurado, sin manchas ni impurezas morales o materiales",
      "Cubierto de hollín de chimenea",
      "Amargo como la hiel de toro"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1186",
    "question": "¿Cuál es el antónimo de la palabra «efímero»?",
    "options": [
      "Perdurable, eterno o duradero",
      "Fugitivo",
      "Perecedero"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1187",
    "question": "¿Qué significa calificar un razonamiento de «espurio»?",
    "options": [
      "Falso, ilegítimo, no auténtico o que degenera de su origen noble",
      "Brillante y universalmente aceptado por la comunidad académica",
      "Redactado en latín clásico del siglo de oro"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1188",
    "question": "¿Qué designa el término «sinergia» en el lenguaje cooperativo contemporáneo?",
    "options": [
      "La acción conjunta y coordinada de dos o más elementos cuyo efecto total es superior a la suma de sus efectos individuales",
      "La disputa violenta entre departamentos de una misma institución",
      "La reducción automática de costos laborales por despido"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },

  # --- 7. Figuras retóricas y Estilística (31 questions: es_1189 to es_1219) ---
  {
    "id": "es_1189",
    "question": "¿Qué figura retórica describe el pasaje descriptivo centrado exclusivamente en el aspecto moral, hábitos y virtudes de un personaje?",
    "options": [
      "Etopeya",
      "Prosopografía",
      "Topografía"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1190",
    "question": "¿Cómo se llama la figura retórica consistente en la descripción detallada y poética de un lugar, paisaje o territorio concreto?",
    "options": [
      "Topografía literaria",
      "Cronografía temporal",
      "Retrato mixto"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1191",
    "question": "¿Qué figura consiste en la descripción de una época histórica, un tiempo cronológico o una estación del año?",
    "options": [
      "Cronografía",
      "Prosopografía",
      "Hipotiposis"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1192",
    "question": "¿Qué figura retórica consiste en un ruego, súplica fervorosa o petición vehemente formulada a una divinidad o a los hombres?",
    "options": [
      "Deprecación",
      "Imprecación",
      "Execración"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1193",
    "question": "¿Qué figura consiste en el deseo apasionado de un mal grave o desgracia para los demás?",
    "options": [
      "Imprecación o anatema poético",
      "Deprecación piadosa",
      "Elogio laudatorio"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1194",
    "question": "¿Cómo se denomina la figura cuando el hablante desea vehementemente un mal o ruina terrible para sí mismo («¡Que me parta un rayo si no digo la verdad!»)?",
    "options": [
      "Execración",
      "Deprecación",
      "Paronomasia"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1195",
    "question": "¿Qué figura consiste en poner en boca de un personaje ausente, fallecido o ficticio palabras y discursos adecuados a su condición?",
    "options": [
      "Sermocinación o idolopeya",
      "Hipérbaton continuo",
      "Asíndeton rítmico"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1196",
    "question": "¿Qué recurso estilístico teatral y novelístico recrea una conversación ficticia del personaje consigo mismo desdoblando su voz?",
    "options": [
      "Dialogismo o monólogo interior desdoblado",
      "Anadiplosis",
      "Epifonema"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1197",
    "question": "En los versos de Garcilaso «Corrientes aguas, puras, cristalinas, / árboles que os estáis mirando en ellas», ¿qué figura sintáctica enlaza los adjetivos?",
    "options": [
      "Epítetos embellecedores",
      "Metonimias de autor",
      "Sarcasmos cortesanos"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1198",
    "question": "¿Qué figura retórica se encuentra en la frase «El clarín con su bélico estruendo estremeció la llanura»?",
    "options": [
      "Metonimia (el instrumento por los soldados que lo tocan)",
      "Sinécdoque inversa",
      "Calambur"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1199",
    "question": "¿Qué figura se aprecia en la afirmación de Santa Teresa: «Muero porque no muero»?",
    "options": [
      "Paradoja mística",
      "Pleonasmo retórico",
      "Elipsis nominal"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1200",
    "question": "¿Qué figura literaria consiste en una exageración tan desmedida que rebasa cualquier credibilidad física para producir un efecto cómico o trágico?",
    "options": [
      "Hipérbole",
      "Lítote",
      "Sinestesia"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1201",
    "question": "¿Qué figura estilística combina un sustantivo con un adjetivo contradictorio que en apariencia se excluyen mutuamente («silencio clamoroso»)?",
    "options": [
      "Oxímoron",
      "Hipérbaton",
      "Paronomasia"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1202",
    "question": "¿Qué figura retórica se produce al atribuir a los ojos propiedades del tacto, como en «una mirada áspera y fría»?",
    "options": [
      "Sinestesia sensorial",
      "Metáfora pura",
      "Polisíndeton"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1203",
    "question": "En la frase «El mundo entero aplaudió la hazaña científica», ¿qué figura nombra a los habitantes mediante el lugar donde habitan?",
    "options": [
      "Metonimia de continente por contenido",
      "Sinécdoque distributiva",
      "Oxímoron"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1204",
    "question": "¿Qué figura retórica consiste en repetir intencionadamente conjunciones para dotar a la frase de mayor solemnidad y lentitud?",
    "options": [
      "Polisíndeton",
      "Asíndeton",
      "Anacoluto"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1205",
    "question": "¿Qué figura consiste en la supresión de nexos copulativos («Vine, vi, vencí») para dar vigor, dinamismo y rapidez al relato?",
    "options": [
      "Asíndeton",
      "Polisíndeton",
      "Epíteto"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1206",
    "question": "¿Qué figura consiste en la semejanza fónica entre palabras de significado totalmente dispar («Quien parte y reparte se queda con la mejor parte»)?",
    "options": [
      "Paronomasia o derivación léxica",
      "Oxímoron",
      "Aposiopesis"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1207",
    "question": "¿Qué figura consiste en presentar dos ideas contrapuestas en estructuras simétricas («Los amores son fáciles de abrir y difíciles de cerrar»)?",
    "options": [
      "Antítesis",
      "Pleonasmo",
      "Sinestesia"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1208",
    "question": "¿Qué figura literaria consiste en una comparación explícita introducida por nexos como «como», «cual» o «semejante a»?",
    "options": [
      "Símil o comparación",
      "Metáfora impura",
      "Alegoría global"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1209",
    "question": "¿Qué recurso poético consiste en atribuir sentimientos y acciones humanas al viento en «El viento aullaba desesperado por las rendijas»?",
    "options": [
      "Prosopopeya o personificación",
      "Hipérbaton",
      "Elipsis"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1210",
    "question": "En la frase «Seiscientas cabezas de ganado pastaban en la dehesa», ¿qué figura designa a los animales por su cabeza?",
    "options": [
      "Sinécdoque de la parte por el todo",
      "Metáfora pura",
      "Calambur"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1211",
    "question": "¿Qué figura consiste en añadir palabras no necesarias estrictamente pero que añaden fuerza expresiva («Lo vi con mis propios ojos»)?",
    "options": [
      "Pleonasmo",
      "Asíndeton",
      "Anáfora"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1212",
    "question": "¿Qué figura consiste en invertir el orden sintáctico habitual de la frase por razones métricas o estéticas?",
    "options": [
      "Hipérbaton",
      "Aliteración",
      "Zeugma"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1213",
    "question": "¿Qué figura retórica se encuentra en la repetición de palabras iniciales en los versos: «Temprano madrugó la madrugada, / temprano levantó la muerte el vuelo...»?",
    "options": [
      "Anáfora (de Miguel Hernández)",
      "Polisíndeton",
      "Oxímoron"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1214",
    "question": "¿Qué figura retórica consiste en la repetición perceptible del sonido /r/ o /s/ para evocar una sensación sonora física?",
    "options": [
      "Aliteración",
      "Sinécdoque",
      "Paradiástole"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1215",
    "question": "¿Qué figura consiste en nombrar la causa por el efecto en la frase: «Vive de su pluma» (vive de sus escritos)?",
    "options": [
      "Metonimia del instrumento por el producto",
      "Oxímoron visual",
      "Prosopografía"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1216",
    "question": "¿Qué figura estilística define la atenuación de una afirmación mediante la negación de su opuesto («No es una mala idea» por «Es una buena idea»)?",
    "options": [
      "Lítote o atenuación",
      "Hipérbole ponderativa",
      "Apóstrofe lírico"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1217",
    "question": "¿Qué figura literaria consiste en una invocación apasionada y directa a seres inanimados, ausentes o abstracciones («¡Oh muerte, ven callada...!»)?",
    "options": [
      "Apóstrofe",
      "Anáfora",
      "Quiasmo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1218",
    "question": "En el verso «El tren tosía por la vía», ¿qué recurso retórico se aplica al ferrocarril?",
    "options": [
      "Personificación o prosopopeya",
      "Oxímoron",
      "Lítote"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1219",
    "question": "¿Qué figura consiste en la correspondencia cruzada y simétrica de cuatro elementos en dos versos sucesivos (A-B / B-A)?",
    "options": [
      "Quiasmo",
      "Asíndeton",
      "Pleonasmo"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },

  # --- 8. Literatura y Cultura literaria (31 questions: es_1220 to es_1250) ---
  {
    "id": "es_1220",
    "question": "¿Quién es considerado el primer poeta castellano de nombre conocido en la literatura española, autor de «Los Milagros de Nuestra Señora»?",
    "options": [
      "Gonzalo de Berceo (Mester de Clerecía)",
      "Arcipreste de Hita",
      "Don Juan Manuel"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1221",
    "question": "¿Cuál es la obra cumbre del Arcipreste de Hita (Juan Ruiz) del siglo XIV, miscelánea de amor humano y devoción religiosa en cuaderna vía?",
    "options": [
      "Libro de buen amor",
      "Libro de Alexandre",
      "Libro de Apolonio"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1222",
    "question": "¿Qué noble castellano del siglo XIV escribió la célebre colección de cuentos didácticos morales «El conde Lucanor»?",
    "options": [
      "Don Juan Manuel",
      "Marqués de Santillana",
      "Infante don Enrique"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1223",
    "question": "¿Qué son las «jarchas» mozárabes en la historia de la lírica peninsular?",
    "options": [
      "Pequeñas estrofillas líricas en lengua romance mozárabe situadas al final de poemas árabes o hebreos (moaxajas), testimonios líricos más antiguos de la Península",
      "Cánticos épicos guerreros compuestos por caballeros cruzados",
      "Tratados científicos sobre la agricultura de Al-Ándalus"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1224",
    "question": "¿Quién escribió el fundamental «Diálogo de la lengua» (c. 1535), que postulaba el principio renacentista de «escribo como hablo»?",
    "options": [
      "Juan de Valdés",
      "Alfonso de Valdés",
      "Antonio de Nebrija"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1225",
    "question": "¿Quién fue el insigne humanista sevillano autor de la primera «Gramática castellana» en 1492 dedicada a los Reyes Católicos?",
    "options": [
      "Antonio de Nebrija",
      "Luis Vives",
      "Cardenal Cisneros"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1226",
    "question": "¿Cuál es el célebre entremés satírico de Miguel de Cervantes en el que dos pícaros engañan a las autoridades de un pueblo con un espectáculo invisible?",
    "options": [
      "El retablo de las maravillas",
      "El juez de los divorcios",
      "La cueva de Salamanca"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1227",
    "question": "¿Qué ensayista y novelista alicantino de la Generación del 98 retrató con magistral prosa lírica el paisaje y alma de España en «Castilla» y «La voluntad»?",
    "options": [
      "José Martínez Ruiz «Azorín»",
      "Ramiro de Maeztu",
      "Pío Baroja"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1228",
    "question": "¿Quién escribió los conmovedores poemarios «Viento del pueblo», «El rayo que no cesa» y «Cancionero y romancero de ausencias»?",
    "options": [
      "Miguel Hernández",
      "Luis Cernuda",
      "Rafael Alberti"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1229",
    "question": "¿Qué autor cubano introdujo la teoría de «lo real maravilloso americano» en el prólogo de su novela histórica «El reino de este mundo» (1949)?",
    "options": [
      "Alejo Carpentier",
      "José Lezama Lima",
      "Guillermo Cabrera Infante"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1230",
    "question": "¿Cuál es la monumental novela neobarroca del escritor cubano José Lezama Lima publicada en 1966?",
    "options": [
      "Paradiso",
      "Tres tristes tigres",
      "El siglo de las luces"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1231",
    "question": "¿Qué escritor uruguayo creó el mítico universo novelesco de la ciudad ficticia de Santa María en obras como «El astillero» y «Juntacadáveres»?",
    "options": [
      "Juan Carlos Onetti",
      "Felisberto Hernández",
      "Mario Benedetti"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1232",
    "question": "¿Qué autor chileno del Boom Latinoamericano escribió la compleja y claustrofóbica novela «El obsceno pájaro de la noche» (1970)?",
    "options": [
      "José Donoso",
      "Jorge Edwards",
      "Roberto Bolaño"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1233",
    "question": "¿Quién es el autor de las novelas de culto contemporáneas «Los detectives salvajes» y «2666»?",
    "options": [
      "Roberto Bolaño",
      "Carlos Fuentes",
      "Alberto Fuguet"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1234",
    "question": "¿Qué novela corta de Miguel de Cervantes incluida en sus «Novelas ejemplares» narra las andanzas de dos muchachos pícaros en el patio de Monipodio en Sevilla?",
    "options": [
      "Rinconete y Cortadillo",
      "El coloquio de los perros",
      "La gitanilla"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1235",
    "question": "¿Quién escribió el célebre auto sacramental alegórico «El gran teatro del mundo»?",
    "options": [
      "Pedro Calderón de la Barca",
      "Tirso de Molina",
      "Agustín Moreto"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1236",
    "question": "¿Qué poetisa argentina vanguardista es autora de desgarradores poemarios como «Árbol de Diana» y «Extracción de la piedra de locura»?",
    "options": [
      "Alejandra Pizarnik",
      "Alfonsina Storni",
      "Silvina Ocampo"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1237",
    "question": "¿Cuál es la célebre novela de Ernesto Sabato narrada en primera persona por el pintor asesino Juan Pablo Castel?",
    "options": [
      "El túnel",
      "Sobre héroes y tumbas",
      "Abaddón el exterminador"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1238",
    "question": "¿Qué insigne ensayista y humanista dominicano escribió «Seis ensayos en busca de nuestra expresión»?",
    "options": [
      "Pedro Henríquez Ureña",
      "José Enrique Rodó",
      "Eugenio María de Hostos"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1239",
    "question": "¿Quién fue el autor del influyente ensayo modernista uruguayo «Ariel» (1900), que opone la espiritualidad latina al utilitarismo anglosajón?",
    "options": [
      "José Enrique Rodó",
      "Juan Zorrilla de San Martín",
      "Julio Herrera y Reissig"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1240",
    "question": "¿Qué novela picaresca española escrita por Mateo Alemán en dos partes (1599 y 1604) consagró definitivamente el género?",
    "options": [
      "Guzmán de Alfarache",
      "El diablo cojuelo",
      "La pícara Justina"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1241",
    "question": "¿Quién escribió la obra poética culterana cumbre «Soledades» y la «Fábula de Polifemo y Galatea»?",
    "options": [
      "Luis de Góngora y Argote",
      "Francisco de Quevedo",
      "Lope de Vega"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1242",
    "question": "¿Qué dramaturgo español del Siglo de Oro creó la comedia de enredo «El desdén con el desdén»?",
    "options": [
      "Agustín Moreto",
      "Francisco de Rojas Zorrilla",
      "Guillén de Castro"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1243",
    "question": "¿Quién escribió el drama de época «Las mocedades del Cid», que sirvió de fuente directa para «El Cid» del francés Corneille?",
    "options": [
      "Guillén de Castro",
      "Juan Ruiz de Alarcón",
      "Tirso de Molina"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1244",
    "question": "¿Qué escritor novohispano destacó en el teatro del Siglo de Oro por obras de aguda observación moral como «La verdad sospechosa»?",
    "options": [
      "Juan Ruiz de Alarcón",
      "Carlos de Sigüenza y Góngora",
      "Bernardo de Balbuena"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1245",
    "question": "¿Cuál es la obra maestra del poeta vanguardista chileno Vicente Huidobro, creador del Creacionismo («Altazor o el viaje en paracaídas»)?",
    "options": [
      "Altazor",
      "Poemas árticos",
      "Mío Cid Campeador"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1246",
    "question": "¿Quién es el autor de las «Leyendas» románticas españolas como «El monte de las ánimas» y «El rayo de luna»?",
    "options": [
      "Gustavo Adolfo Bécquer",
      "José de Espronceda",
      "Mariano José de Larra"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1247",
    "question": "¿Qué escritora gallega del naturalismo español escribió las aclamadas novelas rurales «Los pazos de Ulloa» y «La madre naturaleza»?",
    "options": [
      "Emilia Pardo Bazán",
      "Rosalía de Castro",
      "Concepción Arenal"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1248",
    "question": "¿Cuál es la novela de Miguel de Unamuno centrada en la envidia cainita y la rivalidad fraterna obsesiva entre dos amigos?",
    "options": [
      "Abel Sánchez",
      "San Manuel Bueno, mártir",
      "La tía Tula"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1249",
    "question": "¿Quién escribió la célebre novela «Cinco horas con Mario» (1966), monólogo interior de una viuda ante el cadáver de su esposo?",
    "options": [
      "Miguel Delibes",
      "Camilo José Cela",
      "Gonzalo Torrente Ballester"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1250",
    "question": "¿Qué escritor español contemporáneo obtuvo el Premio Cervantes y es autor de la tetralogía «El cementerio de los libros olvidados» iniciada con «La sombra del viento»?",
    "options": [
      "Carlos Ruiz Zafón",
      "Javier Marías",
      "Arturo Pérez-Reverte"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  }
]

def main():
    path = "questions/languages/spanish.json"
    with open(path, "r", encoding="utf-8") as f:
        data = json.load(f)

    current_ids = set(q["id"] for q in data)
    for q in new_questions:
        if q["id"] in current_ids:
            raise ValueError(f"Duplicate ID found: {q['id']}")

    data.extend(new_questions)

    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)

    print(f"Batch 05 appended successfully! Total in spanish.json: {len(data)}")

if __name__ == "__main__":
    main()
