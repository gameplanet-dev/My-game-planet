# -*- coding: utf-8 -*-
"""
Script to append Spanish Batch 07 (es_1501 to es_1750 - 250 questions)
Distribution:
1. Habilidades de comunicación: 31 questions (es_1501 to es_1531)
2. Modismos y Proverbios: 31 questions (es_1532 to es_1562)
3. Gramática y Sintaxis: 31 questions (es_1563 to es_1593)
4. Ortografía y Acentuación: 31 questions (es_1594 to es_1624)
5. Dificultades y Trampas del idioma: 32 questions (es_1625 to es_1656)
6. Vocabulario y Registros de la lengua: 32 questions (es_1657 to es_1688)
7. Figuras retóricas y Estilística: 31 questions (es_1689 to es_1719)
8. Literatura y Cultura literaria: 31 questions (es_1720 to es_1750)
Total: 250 questions.
Cumulative total after this batch: 1,750 questions.
"""

import json

new_questions = [
  # --- 1. Habilidades de comunicación (31 questions: es_1501 to es_1531) ---
  {
    "id": "es_1501",
    "question": "En el entrenamiento en comunicación asertiva, ¿qué describe la técnica DESC para resolver discrepancias?",
    "options": [
      "Disimular, Evadir, Salir y Callar ante el conflicto",
      "Describir la situación objetiva, Expresar cómo afecta, Sugerir una alternativa y señalar las Consecuencias positivas del acuerdo",
      "Denunciar al compañero ante los tribunales laborales de inmediato"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1502",
    "question": "¿Qué revela en el lenguaje corporal el gesto de frotarse vivamente las palmas de las manos?",
    "options": [
      "Padecer una quemadura en la piel de los dedos",
      "Intolerancia al frío en recintos cerrados",
      "Expectativa positiva, entusiasmo y anticipación impaciente de un beneficio o acontecimiento favorable"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1503",
    "question": "¿Qué comunica una persona que mantiene las manos enlazadas a la espalda mientras camina despacio ante un auditorio?",
    "options": [
      "Sensación de autoridad, seguridad personal, aplomo o actitud reflexiva y de dominio territorial",
      "Inseguridad extrema y pánico escénico incontrolable",
      "Intención oculta de agredir físicamente a los presentes"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1504",
    "question": "En entrevistas de selección de personal por competencias, ¿qué estructura sigue el método STAR?",
    "options": [
      "Solicitud, Test, Autorización y Remuneración",
      "Situación previa, Tarea asignada, Acción ejecutada y Resultado cuantitativo obtenido",
      "Saludo, Teléfono, Antecedentes y Referencias bancarias"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1505",
    "question": "¿Qué describe el «sesgo del statu quo» en la comunicación persuasiva orientada al cambio organizativo?",
    "options": [
      "La preferencia desmedida por viajar en transportes públicos modernos",
      "La inclinación a firmar contratos laborales de corta duración",
      "La resistencia psicológica natural a modificar la situación presente por temor a la incertidumbre y a perder lo conocido"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1506",
    "question": "En la retórica de grandes discursos, ¿por qué es tan poderosa la «regla de tres» (tricolon)?",
    "options": [
      "Porque el cerebro humano procesa, recuerda y encuentra musicalidad y plenitud rítmica en patrones de tres ideas",
      "Porque los discursos deben durar exactamente tres minutos",
      "Porque la gramática exige tres adjetivos por sustantivo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1507",
    "question": "¿Qué distingue a la «escucha apreciativa» de otros tipos de escucha?",
    "options": [
      "Se orienta a evaluar errores gramaticales en la pronunciación ajena",
      "Se realiza por puro deleite estético, disfrute y apreciación del mensaje (como al oír poesía o música)",
      "Tiene como único fin refutar al hablante al terminar su exposición"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1508",
    "question": "¿Qué transmite tamborilear nerviosamente con los dedos sobre la mesa durante una reunión?",
    "options": [
      "Gran entusiasmo por las cuentas del balance trimestral",
      "Conocimientos profundos de percusión sinfónica",
      "Impaciencia, nerviosismo, inquietud o deseo de que termine la intervención del orador"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1509",
    "question": "En negociación salarial, ¿qué es la «aversión a la pérdida» descrita por Kahneman y Tversky?",
    "options": [
      "El dolor psicológico que provoca perder una cantidad es aproximadamente el doble de intenso que la satisfacción de ganar la misma cifra",
      "El miedo a perder el billete de metro en el transporte",
      "El rechazo instintivo a recibir aumentos salariales no justificados"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1510",
    "question": "¿Cuál es la recomendación no verbal para demostrar interés sincero en una conversación individual?",
    "options": [
      "Mirar fijamente el teléfono móvil para responder mensajes urgentes",
      "Mantener la mirada orientada con amabilidad, sonreír cuando proceda y asentir con serenidad",
      "Bostezar de manera ostensible para relajar la musculatura facial"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1511",
    "question": "¿Qué efecto provoca en un equipo de trabajo el «elogio específico» en lugar del «elogio genérico» («buen trabajo»)?",
    "options": [
      "Provoca celos incontrolables entre los compañeros de departamento",
      "Alarga innecesariamente la jornada laboral de los líderes",
      "Refuerza con precisión la conducta deseada, valida el esfuerzo y genera alta motivación profesional"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1512",
    "question": "¿En qué consiste la técnica de negociación de la «concesión condicionada»?",
    "options": [
      "Ceder en un punto secundario solo si la otra parte otorga a cambio una contraprestación específica («Si yo acepto esto, ¿ustedes se comprometen a...?»)",
      "Regalar todos los productos de la empresa al primer cliente que lo solicite",
      "Rechazar cualquier compromiso hasta que intervenga un mediador judicial"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Habilidades de communication" if False else "Habilidades de comunicación"
  },
  {
    "id": "es_1513",
    "question": "¿Qué define a un oyente que practica la «escucha crítica o evaluativa»?",
    "options": [
      "Insultar a quien habla antes de que termine su discurso",
      "Analizar con rigor la solidez lógica de los argumentos, la evidencia presentada y la coherencia de las conclusiones",
      "Fingir indiferencia para provocar la cólera del emisor"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1514",
    "question": "¿Cuál es la función del «lenguaje no verbal de barrera» (como sostener una carpeta o una taza con ambas manos contra el pecho)?",
    "options": [
      "Demostrar que los objetos de oficina están limpios y cuidados",
      "Mejorar la postura de la columna vertebral al caminar",
      "Crear una defensa inconsciente o escudo protector frente a una situación percibida como amenazante o incómoda"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1515",
    "question": "¿Qué significa aplicar una «visión de helicóptero» en la resolución de una controversia comunicativa?",
    "options": [
      "Tomar distancia emocional de los detalles del conflicto para contemplar el cuadro completo y las relaciones globales objetivamente",
      "Alquilar un helicóptero para celebrar la junta de accionistas",
      "Vigilar desde una azotea la entrada de los empleados a la oficina"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1516",
    "question": "¿Qué peligro encierra el uso excesivo de «atenuadores o disculpas preventivas» al hablar en público («disculpen si me equivoco, no soy un experto...»)?",
    "options": [
      "Hacen que la audiencia considere al ponente demasiado sabio",
      "Socavan de inmediato la autoridad y credibilidad del orador antes de exponer sus verdaderos argumentos",
      "Provocan la interrupción inmediata de la electricidad en la sala"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1517",
    "question": "En mediación comunitaria, ¿qué significa la «neutralidad activa» del mediador?",
    "options": [
      "Permanecer callado sin intervenir durante toda la sesión",
      "Favorecer a la parte que muestre mayor debilidad económica",
      "Garantizar un trato equitativo y equilibrado sin tomar partido por ninguna de las posturas en disputa"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1518",
    "question": "¿Qué transmite un orador que utiliza apoyos visuales con gráficos claros y simplificados en lugar de tablas repletas de números?",
    "options": [
      "Facilita la asimilación cognitiva y permite que el público comprenda la tendencia principal de un vistazo",
      "Que no dispone de datos matemáticos contrastados",
      "Que la presentación carece de rigor universitario"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1519",
    "question": "¿Qué comunica en una negociación tocarse suavemente la barbilla mientras se examina una propuesta por escrito?",
    "options": [
      "Padecer una afección dermatológica en el mentón",
      "Evaluación reflexiva, ponderación cuidadosa de los datos y actitud de juicio constructivo",
      "Deseo de levantarse para almorzar inmediatamente"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1520",
    "question": "¿Cuál es la mejor táctica para responder a una pregunta cuya respuesta se ignora en una ronda de preguntas y respuestas?",
    "options": [
      "Inventar una respuesta falsa con tono solemne para no quedar mal",
      "Atacar al asistente acusándolo de plantear una duda irrelevante",
      "Reconocer honestamente que no se tiene el dato exacto en ese momento y comprometerse a facilitarlo con rigor posteriormente"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1521",
    "question": "En persuasión ética, ¿qué diferencia a la «persuasión» de la «manipulación»?",
    "options": [
      "La persuasión busca el beneficio mutuo mediante argumentos transparentes y respetuosos; la manipulación busca el provecho unilateral ocultando información o coaccionando",
      "La persuasión solo se ejerce en universidades; la manipulación en mercados ambulantes",
      "Son sinónimos idénticos en la teoría del lenguaje"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1522",
    "question": "¿Qué beneficio aporta el uso de preguntas de confirmación al término de una instrucción de trabajo («¿Qué dudas te quedan sobre los pasos a seguir?»)?",
    "options": [
      "Comprobar si el receptor ha recibido y entendido cabalmente el mensaje, evitando malentendidos costosos",
      "Demostrar que el jefe desconfía de la capacidad del equipo",
      "Alargar el tiempo de trabajo para no salir a descansar"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1523",
    "question": "En el modelo comunicativo de Shannon y Weaver, ¿qué es la «entropía»?",
    "options": [
      "La degradación, incertidumbre o ruido en la señal que reduce la cantidad de información recibida",
      "La energía eléctrica necesaria para encender la radio",
      "El número de caracteres de un mensaje de texto"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1524",
    "question": "¿Qué comunica cruzar las piernas orientando la rodilla superior hacia la persona con la que se dialoga?",
    "options": [
      "Incomodidad por el frío ambiental",
      "Afinidad, apertura e interés positivo hacia ese interlocutor específico",
      "Deseo de iniciar una carrera atlética"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1525",
    "question": "¿Qué significa la «técnica de la bola baja» (low-ball) en las estrategias comerciales de persuasión?",
    "options": [
      "Lanzar una pelota a ras del suelo en competiciones de bolos",
      "Conseguir un acuerdo inicial ventajoso y, tras la aceptación del cliente, desvelar costos o condiciones ocultas que encarecen el trato",
      "Rebajar el precio de todos los productos defectuosos de la tienda"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1526",
    "question": "¿Por qué es contraproducente reaccionar con contraataques inmediatos ante una crítica recibida en el trabajo?",
    "options": [
      "Provoca una escalada de hostilidad, impide aprender del feedback y proyecta inmadurez e inseguridad",
      "Reduce el sueldo de todos los empleados del departamento",
      "Aumenta la velocidad de las computadoras corporativas"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1527",
    "question": "¿Qué papel desempeña el «análisis de la audiencia» en la fase de preparación de una ponencia?",
    "options": [
      "Averiguar los nombres completos de todos los asistentes para escribir cartas manuscritas",
      "Adaptar el lenguaje, nivel técnico, tono y ejemplos a los intereses, conocimientos previos y necesidades del público concreto",
      "Elegir el menú gastronómico que se servirá en el cóctel de despedida"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1528",
    "question": "En la resolución colaborativa de problemas, ¿qué promueve la técnica del «brainstorming» o tormenta de ideas?",
    "options": [
      "La producción espontánea de una gran cantidad de ideas sin juzgarlas ni censurarlas en la fase inicial",
      "La votación secreta para despedir a un miembro conflictivo del equipo",
      "La redacción inmediata de las conclusiones sin debatir las alternativas"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1529",
    "question": "¿Qué efecto comunicativo produce una excesiva distancia física (alejamiento a más de cuatro metros) en una conversación confidencial?",
    "options": [
      "Transmite frialdad, desapego, formalismo extremo o falta de cercanía y calidez emocional",
      "Facilita la confidencia y el secreto profesional",
      "Garantiza que la conversación sea grabada con claridad"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1530",
    "question": "¿Qué cualidad oratoria define la «elocuencia»?",
    "options": [
      "La capacidad de hablar o escribir de modo eficaz para conmover, deleitar o persuadir al receptor mediante la belleza y fuerza de la palabra",
      "El dominio exclusivo de la gramática latina arcaica",
      "La rapidez física para pronunciar trescientas palabras por minuto"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1531",
    "question": "¿Cuál es la mejor actitud comunicativa cuando se moderan mesas redondas con ponentes de opiniones muy polarizadas?",
    "options": [
      "Tomar partido enérgicamente por el ponente más célebre",
      "Mantener la ecuanimidad, conceder tiempos iguales, reformular puntos de encuentro y reconducir las discrepancias con serenidad",
      "Apagar los micrófonos y dar por terminado el acto a la primera discrepancia"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },

  # --- 2. Modismos y Proverbios (31 questions: es_1532 to es_1562) ---
  {
    "id": "es_1532",
    "question": "¿Qué significa la locución popular «andar con la cabeza bien alta»?",
    "options": [
      "Tener una estatura física superior a la media",
      "Vivir o actuar con orgullo legítimo, dignidad, tranquilidad de conciencia y sin nada de qué avergonzarse",
      "Llevar sombreros altos de copa en recepciones oficiales"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1533",
    "question": "¿Qué describe la metáfora «buscar una aguja en un pajar»?",
    "options": [
      "Trabajar en la limpieza de establos campestres",
      "Coser prendas de tela sobre montones de trigo",
      "Intentar encontrar algo extraordinariamente difícil, casi imposible de hallar por encontrarse oculto en una multitud de cosas"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1534",
    "question": "¿Qué significa la expresión «cantarle las verdades del barquero» a alguien?",
    "options": [
      "Interpretar coplas marineras tradicionales en un puerto",
      "Decirle a una persona las verdades sin paliativos, crudamente y con total claridad",
      "Pagar el pasaje del ferry fluvial con monedas de plata"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1535",
    "question": "¿Qué censura la frase «¡Yo no me chupo el dedo!»?",
    "options": [
      "La mala costumbre infantil de succionar los pulgares",
      "El consumo de dulces de repostería con las manos",
      "Que el hablante no es ingenuo, ignorante ni fácil de engañar con pretextos burdos"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1536",
    "question": "¿Qué significa la locución «darse con un canto en los dientes»?",
    "options": [
      "Conformarse y considerarse muy afortunado de que un contratiempo no haya sido infinitamente peor",
      "Sufrir una lesión dental por masticar turrón duro",
      "Visitar al odontólogo de urgencia tras un tropiezo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1537",
    "question": "¿Qué significa la frase figurada «echar balones fuera» en una conversación?",
    "options": [
      "Cometer una falta reglamentaria en el juego del fútbol",
      "Esquivar una pregunta comprometida, eludir responsabilidades o desviar hábilmente el tema",
      "Donar balones deportivos a un colegio público"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1538",
    "question": "¿Qué significa «estar en el ajo»?",
    "options": [
      "Comer platos aderezados con abundante ajo picado",
      "Comprar condimentos aromáticos en una verdulería",
      "Estar enterado de un asunto secreto, reservado o participar activamente en él"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1539",
    "question": "¿Qué describe la locución «estar en las últimas»?",
    "options": [
      "Encontrarse a punto de agotarse los recursos, las fuerzas físicas o próximo a la muerte o a la ruina",
      "Ocupar las filas posteriores en un auditorio de conciertos",
      "Llegar al final de una novela policíaca"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1540",
    "question": "¿Qué significa la expresión coloquial «hacer la puñeta» a alguien?",
    "options": [
      "Bordar puñetas de encaje para las togas judiciales",
      "Fastidiar, molestar, perjudicar o importunar a una persona con malas pasadas",
      "Regalar camisas tradicionales con mangas bordadas"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1541",
    "question": "¿Qué significa la frase «irse por la tangente»?",
    "options": [
      "Trazar una recta geométrica que toca una curva en un solo punto",
      "Comprar instrumentos de dibujo técnico para arquitectura",
      "Eludir hábilmente un dilema o pregunta difícil respondiendo con algo que no guarda relación directa con el tema central"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1542",
    "question": "¿Qué significa la expresión «llevar la voz cantante»?",
    "options": [
      "Ser quien lidera, manda, orienta o tiene mayor autoridad e iniciativa en una deliberación o empresa",
      "Interpretar el papel de tenor principal en una ópera italiana",
      "Grabar canciones folclóricas en un estudio discográfico"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1543",
    "question": "¿Qué significa la frase «morderse la lengua»?",
    "options": [
      "Sufrir una herida accidental durante la masticación",
      "Contenerse con gran esfuerzo de decir lo que se piensa para evitar un conflicto o indiscreción",
      "Padecer una dolencia lingual infecciosa"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1544",
    "question": "¿Qué cualidad demuestra una persona que «no da el brazo a torcer»?",
    "options": [
      "Practica la lucha libre deportiva profesional",
      "Padece una fractura de cúbito y radio",
      "Se mantiene inflexible y firme en su postura, negándose a ceder, someterse o cambiar de opinión"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1545",
    "question": "¿Qué significa el modismo «poner tierra de por medio»?",
    "options": [
      "Alejarse físicamente a gran distancia de un lugar o persona para eludir un conflicto, problema o peligro",
      "Arar y fertilizar los campos antes del invierno",
      "Comprar terrenos rústicos para actividades agrícolas"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1546",
    "question": "¿Qué significa la locución popular «romper el hielo»?",
    "options": [
      "Navegar a bordo de un barco rompehielos en los polos",
      "Superar la tensión inicial, timidez o incomodidad en un primer encuentro facilitando la conversación",
      "Picar cubitos de hielo para preparar refrescos"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1547",
    "question": "¿Qué significa la expresión «salirse con la suya»?",
    "options": [
      "Perder una contienda deportiva en el último minuto",
      "Aceptar las órdenes emanadas de una autoridad competente",
      "Lograr exactamente lo que se pretendía a pesar de la oposición, reparos u obstáculos ajenos"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1548",
    "question": "¿Qué implica «tomar cartas en el asunto»?",
    "options": [
      "Intervenir activamente y asumir la responsabilidad de resolver una situación o problema",
      "Jugar una partida de cartas de naipes en una taberna",
      "Enviar correspondencia postal certificada a los clientes"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1549",
    "question": "¿Qué censura la frase «ver los toros desde la barrera»?",
    "options": [
      "Presenciar corridas de toros desde los tendidos altos",
      "Opinar, criticar o juzgar una situación difícil o peligrosa desde una posición cómoda, segura y sin asumir riesgos",
      "Construir barreras de madera en plazas de toros"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1550",
    "question": "¿Qué aconseja el célebre adagio «A buen entendedor, pocas palabras bastan»?",
    "options": [
      "Las oraciones extensas deben eliminarse de los manuales",
      "Los exámenes orales no deben durar más de cinco minutos",
      "A una persona inteligente, perspicaz y atenta no hace falta explicarle las cosas detalladamente para que las comprenda"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1551",
    "question": "¿Qué actitud recomienda la sentencia «Al mal tiempo, buena cara»?",
    "options": [
      "Afrontar con optimismo, valor y serenidad las adversidades, dificultades y reveses de la vida",
      "Consultar diariamente el pronóstico de los meteorólogos",
      "Utilizar cremas protectoras ante las inclemencias climáticas"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1552",
    "question": "¿Qué enseña el refrán «Cada oveja con su pareja»?",
    "options": [
      "Los rebaños ovinos deben ser clasificados por edades",
      "Las personas suelen buscar la compañía y afinidad de quienes comparten sus gustos, costumbres o condición social",
      "Las granjas deben construir corrales separados para los carneros"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1553",
    "question": "¿Qué sabiduría económica encierra «El ojo del amo engorda el caballo»?",
    "options": [
      "Los equinos deben consumir pasto natural en abundancia",
      "Las cuadras hípicas necesitan iluminación solar directa",
      "Un negocio, hacienda o tarea prospera y marcha mucho mejor cuando el propio dueño o responsable la vigila de cerca"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1554",
    "question": "¿Qué superstición tradicional refleja el dicho «En martes, ni te cases ni te embarques»?",
    "options": [
      "La creencia popular de que el martes es un día de mal agüero o desfavorable para emprender empresas trascendentes",
      "Las bodas civiles deben oficiarse exclusivamente en sábado",
      "Los puertos fluviales cierran los martes por descanso del personal"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1555",
    "question": "¿Qué advierte la frase tradicional «La curiosidad mató al gato»?",
    "options": [
      "Los felinos callejeros sufren accidentes de tráfico",
      "Inmiscuirse imprudentemente en asuntos ajenos o averiguar secretos peligrosos puede traer graves perjuicios",
      "Las trampas de ratones deben protegerse de los animales domésticos"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1556",
    "question": "¿Qué proclama con cinismo el dicho «Por dinero baila el perro»?",
    "options": [
      "Los animales de circo deben ser adiestrados mediante recompensas",
      "Los bancos conceden créditos a personas solventes",
      "El poder del dinero o el interés económico mueve a las personas a realizar casi cualquier acción, incluso indigna"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1557",
    "question": "¿Qué disculpa humana consagra la frase «Quien tiene boca, se equivoca»?",
    "options": [
      "Nadie es infalible y errar al hablar o actuar es inherente a la imperfección de la condición humana",
      "Los dentistas corrigen los defectos de masticación",
      "Los locutores de radio deben vocalizar con precisión"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1558",
    "question": "¿Qué manifiesta el refrán «Sarna con gusto no pica»?",
    "options": [
      "Las enfermedades de la piel se alivian con ungüentos aromáticos",
      "Las incomodidades, dolores o sacrificios que se sufren voluntariamente por algo que agrada o apasiona se sobrellevan sin queja",
      "La higiene personal previene infecciones parasitarias"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1559",
    "question": "¿Qué significa la locución popular «no tener dónde caerse muerto»?",
    "options": [
      "La falta de nichos disponibles en el cementerio municipal",
      "Padecer una claustrofobia aguda en espacios reducidos",
      "Hallarse en una situación de pobreza extrema, indigencia o carencia absoluta de bienes y recursos"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1560",
    "question": "¿Qué significa «cantar las verdades» sin rodeos?",
    "options": [
      "Expresar la verdad de los hechos con franqueza absoluta y sin ningún disimulo",
      "Interpretar el himno nacional en una ceremonia patriótica",
      "Declarar como testigo juramentado ante un juez penal"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1561",
    "question": "¿Qué significa la locución «dar pie a algo»?",
    "options": [
      "Caminar descalzo por la orilla del mar",
      "Proporcionar ocasión, motivo, pretexto o justificación para que ocurra un suceso o se formule una opinión",
      "Medir con los pies la longitud de un campo de cultivo"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1562",
    "question": "¿Qué significa la frase «hacer la puñeta» en lenguaje popular?",
    "options": [
      "Coser encajes para las vestiduras pontificias",
      "Fabricar puñales de acero toledano",
      "Fastidiar, molestar o entorpecer intencionadamente las actividades de otra persona"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },

  # --- 3. Gramática y Sintaxis (31 questions: es_1563 to es_1593) ---
  {
    "id": "es_1563",
    "question": "¿Por qué es obligatoria la preposición «a» en «No vi a nadie en el parque»?",
    "options": [
      "Porque el pronombre indefinido 'nadie' alude a persona y exige la marca de acusativo personal",
      "Porque el verbo ver siempre rige preposición 'a'",
      "Porque la palabra parque es masculina"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1564",
    "question": "En la frase «Temo que [venga / vendrá] con malas noticias», ¿qué modo verbal es el normativo tras verbos de temor?",
    "options": [
      "Indicativo de futuro",
      "Subjuntivo («venga»)",
      "Imperativo compuesto"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1565",
    "question": "En la frase «El puente mide doscientos metros», ¿qué función sintáctica desempeña «doscientos metros»?",
    "options": [
      "Complemento directo conmutable por 'lo'",
      "Sujeto paciente en voz activa",
      "Complemento de medida argumental o cuantitativo"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1566",
    "question": "¿Cómo se forma de manera regular un adverbio en «-mente» a partir de un adjetivo de dos terminaciones?",
    "options": [
      "Añadiendo «-mente» a la forma femenina del adjetivo (ejemplo: clara -> claramente)",
      "Añadiendo «-mente» a la forma masculina plural",
      "Añadiendo «-mente» al comparativo sintético latino"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1567",
    "question": "En la frase «Juan se cortó las uñas», ¿qué valor tiene el pronombre «se»?",
    "options": [
      "Pronombre pasivo reflejo",
      "Pronombre reflexivo de objeto indirecto (dativo simpático o de posesión inalienable)",
      "Pronombre impersonal neutro"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1568",
    "question": "¿Cuál es la función sintáctica del elemento entre corchetes en «La casa fue comprada [por una empresa extranjera]»?",
    "options": [
      "Complemento circunstancial de causa",
      "Complemento directo de persona",
      "Complemento agente en oración pasiva analítica"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1569",
    "question": "¿Cuál de las siguientes formas es la correcta para el pretérito perfecto simple de «caber» en tercera persona del singular?",
    "options": [
      "Cupo",
      "Cabió",
      "Quepió"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1570",
    "question": "¿Cuál es la forma del condicional simple para la primera persona de «haber»?",
    "options": [
      "Habría",
      "Hubiera",
      "Haya"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1571",
    "question": "¿Qué función sintáctica desempeña «la verdad» en «El testigo dijo la verdad ante el juez»?",
    "options": [
      "Sujeto agente",
      "Complemento directo",
      "Complemento circunstancial de modo"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1572",
    "question": "¿Cuál de las siguientes oraciones contiene una proposición subordinada final?",
    "options": [
      "Vine temprano para que pudiéramos revisar el informe juntos",
      "Como no llamaste, supuse que no venías",
      "Aunque no estés de acuerdo, respetaremos la ley"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1573",
    "question": "¿Cuál es la forma correcta del pretérito perfecto simple del verbo irregular «andar» para la tercera persona del plural?",
    "options": [
      "Andaron",
      "Anduvieron",
      "Anduviesen"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1574",
    "question": "¿Qué tipo de palabra es «bastante» en «Compraron bastantes provisiones para el invierno»?",
    "options": [
      "Adverbio invariable de cantidad",
      "Pronombre personal átono",
      "Determinante indefinido (concuerda en plural con 'provisiones')"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1575",
    "question": "¿Cuál es la forma del imperativo para «decir» con los pronombres enclíticos «se» y «lo»?",
    "options": [
      "Díselo",
      "Dícelo",
      "Deselo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1576",
    "question": "En la frase «Se desconfía de sus intenciones», ¿qué clase de oración tenemos?",
    "options": [
      "Oración pasiva refleja con sujeto paciente",
      "Oración impersonal refleja con complemento de régimen preposicional",
      "Oración recíproca con sujeto colectivo"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1577",
    "question": "¿Cuál es el sujeto en la oración «A Pedro le apasiona la música barroca»?",
    "options": [
      "Pedro",
      "Le",
      "La música barroca"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1578",
    "question": "¿Cuál es el plural del sustantivo «carácter»?",
    "options": [
      "Caracteres (con desplazamiento prosódico de la tilde a la sílaba '-te-')",
      "Carácteres (manteniendo la tilde en la 'a')",
      "Los carácter invariable"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1579",
    "question": "¿Cuál de las siguientes formas es un pronombre demostrativo neutro que nunca lleva tilde?",
    "options": [
      "Esto",
      "Eso",
      "Todas las formas neutras (esto, eso, aquello) jamás llevan tilde en español"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1580",
    "question": "¿Qué función cumple «de la mañana» en «El examen será a las nueve [de la mañana]»?",
    "options": [
      "Complemento del adverbio o del sustantivo horario (modificador preposicional temporal)",
      "Complemento directo cuantificado",
      "Complemento agente futuro"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1581",
    "question": "¿Cuál es la forma del participio del verbo «romper»?",
    "options": [
      "Rompido",
      "Roto",
      "Rompiente"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1582",
    "question": "¿Cuál de las siguientes oraciones contiene una proposición subordinada ilativa?",
    "options": [
      "Pienso, luego existo (o 'por tanto existo')",
      "Aunque llueva saldremos a pasear",
      "Si me ayudas terminaremos antes"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1583",
    "question": "¿Cuál es la forma del pretérito imperfecto de subjuntivo para la segunda persona de «hacer»?",
    "options": [
      "Hicieras o hicieses",
      "Hagas tú",
      "Harías tú"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1584",
    "question": "¿Cuál de los siguientes verbos exige un complemento de régimen preposicional con la preposición «en»?",
    "options": [
      "Depender",
      "Consistir (consistir en)",
      "Carecer"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1585",
    "question": "¿Qué función desempeña el adjetivo subrayado en «Los atletas llegaron [agotados] a la cumbre»?",
    "options": [
      "Atributo copulativo",
      "Complemento predicativo del sujeto",
      "Complemento circunstancial de modo"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1586",
    "question": "¿Cuál es la concordancia de género correcta con el sustantivo epiceno «el personaje» cuando alude a una mujer?",
    "options": [
      "El personaje femenino fue muy aplaudida",
      "El personaje fue muy aplaudido (concordancia gramatical masculina con el sustantivo 'personaje')",
      "La personaje fue aplaudida"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1587",
    "question": "¿Qué valor aspectual aporta la perífrasis «ponerse a + infinitivo» («Se puso a llover»)?",
    "options": [
      "Aspecto incoativo (inicio repentino de una acción)",
      "Aspecto terminativo concluido",
      "Aspecto reiterativo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1588",
    "question": "¿Cuál es el participio del verbo irregular «abrir»?",
    "options": [
      "Abrido",
      "Abierto",
      "Abriente"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1589",
    "question": "¿Cuál es la función del pronombre «lo» en «María es inteligente y su hermana también lo es»?",
    "options": [
      "Complemento directo invariable",
      "Atributo pronominalizado neutro",
      "Complemento de régimen"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1590",
    "question": "¿Cuál de las siguientes formas es un superlativo sintético irregular procedente del latín?",
    "options": [
      "Óptimo",
      "Pésimo",
      "Ambas opciones son superlativos sintéticos irregulares"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1591",
    "question": "¿Qué función sintáctica desempeña «ayer» en «Ayer recibí una carta certificada»?",
    "options": [
      "Complemento circunstancial de tiempo",
      "Sujeto gramatical omitido",
      "Complemento directo invariable"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1592",
    "question": "¿Cuál de las siguientes oraciones contiene una subordinada adverbial modal?",
    "options": [
      "Redactó el contrato según indicaban las instrucciones de los abogados",
      "Iremos a la playa cuando amanezca",
      "Estudió mucho para obtener la beca"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1593",
    "question": "¿Cuál es la forma del pretérito imperfecto de subjuntivo para la primera persona del verbo «traer»?",
    "options": [
      "Trajera o trajese",
      "Traiga yo",
      "Traería yo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },

  # --- 4. Ortografía y Acentuación (31 questions: es_1594 to es_1624) ---
  {
    "id": "es_1594",
    "question": "¿Cuál es la norma ortográfica de la RAE para la mayúscula en los títulos de libros en español?",
    "options": [
      "Escribir con mayúscula todas las palabras principales como en inglés: «Cien Años De Soledad»",
      "Escribir con mayúscula únicamente la primera palabra del título y los nombres propios contenidos en él: «Cien años de soledad»",
      "Escribir todo el título en letras mayúsculas obligatoriamente"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1595",
    "question": "¿Cómo deben escribirse los extranjerismos no adaptados al español según la ortografía académica?",
    "options": [
      "Entre signos de exclamación continuos",
      "Con letras mayúsculas siempre",
      "En letra cursiva (o entre comillas en manuscritos) y sin añadir tildes ajenas al original: «catering», «gourmet»"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1596",
    "question": "¿Cuál de los siguientes términos que designan títulos nobiliarios se escribe con «v» según la regla de los prefijos «viz- / vi-»?",
    "options": [
      "Vizconde",
      "Bizconde con 'b'",
      "Visconde con 's'"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1597",
    "question": "¿Cuál es la grafía correcta para el sustantivo que nombra la cualidad de noble?",
    "options": [
      "Noblesa",
      "Nobleza",
      "Nobblesa"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1598",
    "question": "¿Qué signo ortográfico debe utilizarse tras el saludo o vocativo inicial en una carta o correo formal en español?",
    "options": [
      "La coma («Estimado señor Gómez,»)",
      "El punto y coma («Estimado señor Gómez;»)",
      "Los dos puntos («Estimado señor Gómez:»)"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1599",
    "question": "¿Por qué lleva tilde la palabra «árboles»?",
    "options": [
      "Porque es una palabra esdrújula, y todas las esdrújulas llevan tilde obligatoriamente",
      "Porque su singular 'árbol' lleva tilde",
      "Porque termina en la consonante 's'"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1600",
    "question": "¿Cuál es la grafía correcta para la palabra que designa una nave espacial tripulada?",
    "options": [
      "Cosmonave",
      "Cosmonave o nave espacial",
      "Ambas opciones son plenamente válidas y correctas"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1601",
    "question": "¿Cuál de las siguientes formas es correcta para la conjunción copulativa ante una palabra que empieza por el sonido /i/ pero forma diptongo?",
    "options": [
      "Nieve e hielo",
      "Nieve y hielo (se mantiene la 'y' ante el diptongo /ie/)",
      "Nieve u hielo"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1602",
    "question": "¿Cuál de las siguientes palabras terminadas en «-eza» se escribe con «z»?",
    "options": [
      "Tristeza",
      "Tristesa",
      "Tristezza"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1603",
    "question": "¿Cuál es la forma correcta para la palabra que alude a una pequeña embarcación de remos?",
    "options": [
      "Bote",
      "Vote con 'v'",
      "Botte con doble t"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1604",
    "question": "¿Por qué no lleva tilde la palabra «imagen», pero su plural «imágenes» sí la lleva?",
    "options": [
      "Porque 'imagen' es llana terminada en 'n' (sin tilde), mientras que 'imágenes' es esdrújula (con tilde)",
      "Porque las palabras que contienen la letra 'g' no se acentúan en singular",
      "Por una excepción arbitraria de los gramáticos"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1605",
    "question": "¿Cuál es la grafía correcta para el sustantivo que nombra la acción de proyectar?",
    "options": [
      "Proyección",
      "Proyeccíon",
      "Proyeción"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1606",
    "question": "¿Cuál es la forma correcta para la palabra que designa el día que precede inmediatamente al de hoy?",
    "options": [
      "Ayer",
      "Aller con doble ele",
      "Hayer con hache"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1607",
    "question": "¿Cuál de las siguientes formas es la correcta para el verbo derivado de «paz»?",
    "options": [
      "Apaciguar",
      "Apaziguar",
      "Apassiguar"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1608",
    "question": "¿Por qué la palabra «volumen» no lleva tilde en singular?",
    "options": [
      "Porque es una palabra llana terminada en 'n'",
      "Porque proviene del latín volumen",
      "Porque es un cultismo físico"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1609",
    "question": "¿Cuál es la grafía correcta para el plural de «origen»?",
    "options": [
      "Orígenes (esdrújula con tilde en la 'i')",
      "Origenes sin tilde",
      "Oríjenes con jota"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1610",
    "question": "¿Cuál es la forma correcta para el adjetivo que califica a una persona dotada de valor heroico?",
    "options": [
      "Valiente",
      "Baliente con 'b'",
      "Valyente"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1611",
    "question": "¿Cuál es la forma correcta para la palabra que designa el líquido vital que circula por las arterias?",
    "options": [
      "Sangre",
      "Samgre",
      "Sangue"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1612",
    "question": "¿Por qué lleva tilde la palabra «fértil»?",
    "options": [
      "Porque es una palabra llana terminada en consonante distinta de 'n' o 's' (la consonante 'l')",
      "Porque es un adjetivo agrícola",
      "Por contener una vocal cerrada tónica"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1613",
    "question": "¿Cuál de las siguientes formas es correcta para el plural de «álbum»?",
    "options": [
      "Álbumes (palabra esdrújula con tilde en la 'a')",
      "Álbums con 's' final",
      "Albumes sin tilde"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1614",
    "question": "¿Cuál es la grafía correcta para la ciencia que estudia los mapas geográficos?",
    "options": [
      "Cartografía",
      "Cartografia sin tilde",
      "Kartografía con 'k'"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1615",
    "question": "¿Cuál de las siguientes formas es la correcta para el verbo derivado de «escasez»?",
    "options": [
      "Escasear",
      "Escazear con zeda",
      "Escasehar"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1616",
    "question": "¿Por qué lleva tilde la palabra «túnel»?",
    "options": [
      "Por ser palabra llana terminada en la consonante líquida 'l'",
      "Por ser un extranjerismo adaptado",
      "Por ser esdrújula corta"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1617",
    "question": "¿Cuál es la grafía correcta para el sustantivo que nombra la cualidad de audaz?",
    "options": [
      "Audacia",
      "Audazia con zeda",
      "Audassia con doble ese"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1618",
    "question": "¿Cuál de los siguientes términos está correctamente escrito con «b» ante consonante?",
    "options": [
      "Objeto",
      "Ovjeto",
      "Oxjeto"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1619",
    "question": "¿Cuál es la forma correcta para la palabra que designa una piedra preciosa verde?",
    "options": [
      "Esmeralda",
      "Ezmeralda",
      "Esmeralda con hache intercalada"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1620",
    "question": "¿Por qué lleva tilde la palabra «móvil»?",
    "options": [
      "Por ser palabra llana terminada en consonante distinta de n o s ('l')",
      "Porque es un término tecnológico",
      "Por tratarse de un monosílabo con tilde diacrítica"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1621",
    "question": "¿Cuál de las siguientes formas es la correcta para el sustantivo que alude al miedo irracional?",
    "options": [
      "Fobia",
      "Phobia con 'ph'",
      "Fovia con 'v'"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1622",
    "question": "¿Cuál es la grafía correcta para el sustantivo que alude a la persona que profesa la filosofía?",
    "options": [
      "Filósofo (esdrújula con tilde en la 'o')",
      "Filosofo sin tilde",
      "Philósofo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1623",
    "question": "¿Por qué la palabra «clavel» no lleva tilde?",
    "options": [
      "Porque es una palabra aguda terminada en consonante 'l' (distinta de n o s)",
      "Porque es una flor silvestre",
      "Porque contiene un diptongo creciente"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1624",
    "question": "¿Cuál de las siguientes formas es correcta para el plural de «rubí»?",
    "options": [
      "Rubíes o rubís (ambas plenamente válidas, con preferencia culta por 'rubíes')",
      "Rubises",
      "Los rubí invariable"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },

  # --- 5. Dificultades y Trampas del idioma (32 questions: es_1625 to es_1656) ---
  {
    "id": "es_1625",
    "question": "¿Cuál es la diferencia entre los parónimos «acervo» (con 'c' y 'v') y «acerbo» (con 'c' y 'b')?",
    "options": [
      "«Acervo» es conjunto de bienes culturales o patrimonio; «acerbo» es adjetivo que significa áspero, agrio al gusto o cruel y riguroso",
      "«Acerbo» es un archivo histórico; «acervo» es un fruto ácido",
      "Son variantes sinónimas de la lexicografía botánica"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1626",
    "question": "¿Cuál es la distinción semántica entre los homófonos «baca» y «vaca»?",
    "options": [
      "«Vaca» es el portaequipajes del coche; «baca» es el animal vacuno",
      "«Baca» (con 'b') es el portaequipajes sobre el techo del automóvil; «vaca» (con 'v') es la hembra del toro",
      "Son dos formas alternativas de escribir el nombre del ganado bovino"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1627",
    "question": "¿Qué diferencia existe entre «barón» (con 'b') y «varón» (con 'v')?",
    "options": [
      "«Barón» es un título nobiliario; «varón» es una persona de sexo masculino",
      "«Varón» es un título aristocrático de la corona británica; «barón» es un hombre",
      "No existe la palabra varón con 'v' en español"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1628",
    "question": "¿Cuál es la diferencia entre «bello» (con 'b') y «vello» (con 'v')?",
    "options": [
      "«Bello» significa hermoso y de agradable aspecto estético; «vello» es el pelo corto, suave y fino del cuerpo humano",
      "«Vello» significa hermoso; «bello» es el pelo corporal",
      "Son dos grafías intercambiables en la lírica poética"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1629",
    "question": "¿Cuál es la distinción entre los homófonos «bienes» (con 'b') y «vienes» (con 'v')?",
    "options": [
      "«Bienes» alude al patrimonio o riquezas materiales; «vienes» es forma del verbo venir en segunda persona",
      "«Vienes» alude a las propiedades inmobiliarias; «bienes» al verbo venir",
      "Son variantes dialectales del norte de España"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1630",
    "question": "¿Cuál es la diferencia entre «botar» (con 'b') y «votar» (con 'v')?",
    "options": [
      "«Botar» es arrojar, tirar o hacer rebotar una pelota; «votar» es emitir el voto en unas elecciones o asamblea",
      "«Votar» es arrojar basura al contenedor; «botar» es elegir presidente",
      "Ambos verbos proceden del mismo étimo latino y significan sufragar"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1631",
    "question": "¿Qué diferencia existe entre «sabia» (con 'b') y «savia» (con 'v')?",
    "options": [
      "«Sabia» califica a la mujer que posee sabiduría; «savia» es el líquido nutricio que circula por los vasos de las plantas",
      "«Savia» es una mujer inteligente; «sabia» es el jugo vegetal",
      "Son formas poéticas sinónimas"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1632",
    "question": "¿Qué falso amigo del inglés representa la palabra «disgust» frente a «disgusto» en español?",
    "options": [
      "En inglés «disgust» significa asco, repugnancia o aversión intensa, mientras que en español «disgusto» es pesadumbre, disgusto moral o contrariedad",
      "Significan exactamente lo mismo en ambas lenguas",
      "En inglés alude a un dolor de cabeza crónico"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1633",
    "question": "¿Qué falso amigo representa el término inglés «exit» en relación con el español «éxito»?",
    "options": [
      "En inglés «exit» significa 'salida', mientras que en español «éxito» significa 'triunfo o resultado feliz'",
      "Significan lo mismo en el vocabulario financiero",
      "En inglés alude a un fracaso estrepitoso"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1634",
    "question": "¿Por qué es incorrecto decir «la gente dicen que habrá huelga»?",
    "options": [
      "Porque «gente» es un sustantivo colectivo en singular que exige obligatoriamente verbo en singular («la gente dice»)",
      "Porque huelga solo se conjuga en modo subjuntivo",
      "Porque debe decirse «las gentes dicen» siempre"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1635",
    "question": "¿Cuál es la diferencia entre los parónimos «cesto» y «sexto»?",
    "options": [
      "«Cesto» es una cesta de mimbre; «sexto» es el número ordinal que sigue al quinto",
      "«Sexto» es una cesta de frutas; «cesto» es un número",
      "Son dos formas alternativas de la aritmética fraccionaria"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1636",
    "question": "¿Cuál de las siguientes formas es la correcta para indicar el lugar donde se guardan los automóviles?",
    "options": [
      "Garaje (con 'j')",
      "Garage con 'g' final",
      "Garaxe en lengua castellana"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1637",
    "question": "¿Cuál es la diferencia entre «basto» (con 'b') y «vasto» (con 'v')?",
    "options": [
      "«Basto» es grosero, tosco o palo de la baraja; «vasto» es dilatado, muy extendido, amplio o inmenso",
      "«Vasto» es grosero y vulgar; «basto» es inmenso y extenso",
      "Son sinónimos idénticos de origen germánico"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1638",
    "question": "¿Cuál de las siguientes formas es la correcta para el verbo derivado de «privilegio»?",
    "options": [
      "Privilegiar",
      "Privilejiar con jota",
      "Previlegiar"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1639",
    "question": "¿Cuál es la diferencia entre los homófonos «ola» (sin 'h') y «hola» (con 'h')?",
    "options": [
      "«Ola» es onda marina de agua; «hola» es la interjección común de saludo",
      "«Hola» es onda marina; «ola» es el saludo formal",
      "Son dos variantes ortográficas admitidas para saludar"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1640",
    "question": "¿Cuál de las siguientes palabras está correctamente escrita con prefijo «sub-»?",
    "options": [
      "Subrayar",
      "Subrrayar con doble erre",
      "Sub-rayar con guion obligatorio"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1641",
    "question": "¿Por qué es redundante decir «periodo de tiempo»?",
    "options": [
      "Porque «periodo» ya significa intrínsecamente un espacio o porción de tiempo delimitado",
      "Porque periodo solo se aplica a los ciclos biológicos",
      "Porque la palabra tiempo exige siempre verbos en plural"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1642",
    "question": "¿Cuál es la diferencia entre los parónimos «asumir» y «presumir»?",
    "options": [
      "«Asumir» es tomar para sí o responsabilizarse de algo; «presumir» es conjeturar, sospechar o alardear con vanagloria",
      "«Presumir» es aceptar una deuda; «asumir» es vestirse con elegancia",
      "Son sinónimos absolutos en derecho procesal"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1643",
    "question": "¿Cuál es la forma correcta para la palabra que designa una nave anfibia de combate?",
    "options": [
      "Vehículo anfibio",
      "Vehículo amfibio",
      "Vehículo hamfibio"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1644",
    "question": "¿Cuál es la diferencia entre «bello» y «hermoso» en la estilística hispánica?",
    "options": [
      "Son prácticamente sinónimos perfectos de valor estético positivo, perteneciendo «bello» a un registro más culto o poético",
      "«Bello» se aplica solo a cuadros y «hermoso» solo a animales",
      "«Hermoso» significa feo en el español de América"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1645",
    "question": "¿Por qué es incorrecto decir «en relación a»?",
    "options": [
      "Porque es una mezcla impropia de «en relación con» y «con relación a», siendo estas dos últimas las formas recomendadas por la RAE",
      "Porque la palabra relación solo puede usarse con el verbo amar",
      "Porque exige el infinitivo en todas las oraciones"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1646",
    "question": "¿Cuál es la grafía correcta para el adjetivo que alude al territorio situado más allá de los mares?",
    "options": [
      "Ultramar",
      "Ultramár con tilde",
      "Hultramar con hache"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1647",
    "question": "¿Cuál es la diferencia entre los parónimos «reclamar» y «aclamar»?",
    "options": [
      "«Reclamar» es exigir un derecho o protestar por una queja; «aclamar» es aplaudir o proclamar con entusiasmo unánime a alguien",
      "«Aclamar» es pedir dinero en la calle; «reclamar» es vitorear a un rey",
      "Son sinónimos idénticos de origen árabe"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1648",
    "question": "¿Cuál de las siguientes formas es la correcta para el verbo derivado de «escándalo»?",
    "options": [
      "Escandalizar",
      "Escandalissar",
      "Escandalizar con tilde"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1649",
    "question": "¿Por qué es redundante decir «protagonista principal»?",
    "options": [
      "Porque el «protagonista» es, por su propia raíz etimológica griega (protos + agonistes), el personaje principal de la obra",
      "Porque protagonista solo se aplica a los autores de comedias",
      "Porque principal es un adjetivo exclusivo de la arquitectura"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1650",
    "question": "¿Cuál es la diferencia entre «casual» y «causal»?",
    "options": [
      "«Casual» es lo fortuito o que sucede por casualidad; «causal» es lo relativo a la causa u origen de algo",
      "«Causal» es una prenda de vestir informal; «casual» es un principio filosófico",
      "Son dos variantes ortográficas sin ninguna distinción semántica"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1651",
    "question": "¿Cuál es la grafía correcta para el adjetivo que alude a algo 'que no puede ser destruido'?",
    "options": [
      "Indestructible",
      "Indestrucsible",
      "Indestrubtible"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1652",
    "question": "¿Cuál es la forma correcta para la palabra que designa un suceso inesperado que altera el orden?",
    "options": [
      "Incidente o incidencia",
      "Incidentia",
      "Ambas formas ('incidente' e 'incidencia') son correctas según el contexto"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1653",
    "question": "¿Cuál es la diferencia entre los parónimos «prescribir» y «proscribir»?",
    "options": [
      "«Prescribir» es recetar un médico o caducar un derecho por el tiempo; «proscribir» es prohibir, desterrar o vetar algo",
      "«Proscribir» es dar medicamentos; «prescribir» es expulsar del país",
      "Son dos verbos de la medicina forense sinónimos"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1654",
    "question": "¿Cuál es la forma correcta para el verbo derivado de «higiene»?",
    "options": [
      "Higienizar",
      "Higienisar",
      "Hygienezar"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1655",
    "question": "¿Por qué es redundante decir «pequeño detalle»?",
    "options": [
      "Aunque muy extendida en el habla corriente, un detalle es por naturaleza una circunstancia o parte menuda y particular",
      "Porque detalle solo se aplica a obras de pintura",
      "Porque la palabra pequeño exige artículos plurales"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1656",
    "question": "¿Cuál es la diferencia entre los parónimos «relegar» y «delegar»?",
    "options": [
      "«Relegar» es apartar, posponer o arrinconar algo o a alguien; «delegar» es transferir una función o poder a otra persona",
      "«Delegar» es expulsar a un socio; «relegar» es darle un ascenso",
      "Son sinónimos idénticos del derecho laboral"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },

  # --- 6. Vocabulario y Registros de la lengua (32 questions: es_1657 to es_1688) ---
  {
    "id": "es_1657",
    "question": "¿Qué significa el cultismo «disquisición»?",
    "options": [
      "Examen riguroso, detenido y minucioso que se hace de algo considerando cada una de sus partes",
      "Disputa callejera con insultos verbales",
      "Extracción dental en una clínica odontológica"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1658",
    "question": "¿Qué designa el sustantivo «hecatombe» en el uso contemporáneo?",
    "options": [
      "Desgracia, catástrofe espantosa o mortandad masiva con gran número de víctimas o pérdidas",
      "Monumento funerario de la época romana",
      "Canto litúrgico de agradecimiento por la lluvia"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1659",
    "question": "¿Qué describe a una persona «ladina» en el castellano peninsular tradicional?",
    "options": [
      "Astuta, sagaz, disimulada y cauta para conseguir sus fines",
      "Lenta en el aprendizaje de operaciones matemáticas",
      "Dedicada a la cría de caballos de pura raza"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1660",
    "question": "¿Qué cualidad tiene un soberano o mecenas calificado de «munificente»?",
    "options": [
      "Que es de extraordinaria generosidad, magnanimidad y esplendidez en hacer mercedes y dádivas",
      "Tacaño y que cobra impuestos abusivos",
      "Cruel en el campo de batalla"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1661",
    "question": "¿Qué significa el adjetivo «nefando»?",
    "options": [
      "Indigno, torpe, abominable y que causa repugnancia u horror moral mencionarlo",
      "Brillante y digno de ser premiado con honores",
      "Pintado al óleo sobre tabla de madera"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1662",
    "question": "¿Qué significa la palabra «oropel» en sentido figurado?",
    "options": [
      "Cosa de poco valor o sustancia real pero de apariencia llamativa, vistosa y deslumbrante",
      "Moneda de oro puro acuñada por reyes medievales",
      "Instrumento quirúrgico para cortar tejidos blandos"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1663",
    "question": "¿Qué significa el término «panacea»?",
    "options": [
      "Remedio imaginario o medicamento que se pretende que cura todas las enfermedades o soluciona todos los males",
      "Harina de trigo enriquecida para elaborar pan blanco",
      "Templo religioso dedicado a todas las divinidades paganas"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1664",
    "question": "¿Qué es una «querella» en el ámbito del derecho procesal penal?",
    "options": [
      "La manifestación formal ante un juez competente por la que se ejerce la acción penal acusando a alguien de un delito",
      "Una conversación pacífica entre dos vecinos sobre lindes de fincas",
      "Un tratado internacional de delimitación fronteriza"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1665",
    "question": "¿Qué describe a una persona «recalcitrante»?",
    "options": [
      "Terca, obstinada, pertinaz y reacia a cambiar de opinión o conducta a pesar de los argumentos",
      "Débil de salud y propensa a los resfriados",
      "Rápida en el cálculo mental algebraico"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1666",
    "question": "¿Qué significa el adjetivo «suspicaz»?",
    "options": [
      "Propenso a concebir sospechas, desconfianzas o recelos con facilidad",
      "Alegre y confiado con todas las personas",
      "Valiente ante las adversidades climatológicas"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1667",
    "question": "¿Qué describe a una persona «timorata»?",
    "options": [
      "Tímida, apocada, medrosa o excesivamente escrupulosa y temerosa de cometer faltas",
      "Temeraria y amante de los deportes extremos",
      "Especialista en la tasación de piedras preciosas"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1668",
    "question": "¿Qué significa el término «vorágine» en sentido figurado?",
    "options": [
      "Remolino impetuoso o mezcla desordenada y violenta de pasiones, sucesos o actividades que arrastra con fuerza",
      "Brisa marina primaveral que refresca la costa",
      "Desierto árido carente de fuentes de agua potable"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1669",
    "question": "En la pintura, ¿qué técnica designa el vocablo «claroscuro»?",
    "options": [
      "La distribución armónica y contrastada de luces y sombras para modelar las figuras y crear volumen dramático",
      "El uso exclusivo de pigmentos azules y verdes",
      "La mezcla de arena fina con óleo para espesar el lienzo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1670",
    "question": "¿Qué significa el término «policromía» en la escultura y arquitectura?",
    "options": [
      "El empleo de múltiples y variados colores en la decoración de una obra de arte",
      "La talla en piedra granítica monocroma",
      "La fundición de metales preciosos al vacío"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1671",
    "question": "¿Cómo se denomina comúnmente al teléfono móvil en la mayoría de los países hispanoamericanos?",
    "options": [
      "Celular",
      "Aparato portátil",
      "Transmisor digital"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1672",
    "question": "¿Qué verbo se utiliza habitualmente en países hispanoamericanos para la acción que en España se llama «aparcar» el coche?",
    "options": [
      "Estacionar o parquear",
      "Emplazar",
      "Encajar"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1673",
    "question": "¿Qué significa el término «jactancia»?",
    "options": [
      "Alabanza propia ostentosa, vanagloria y presunción orgullosa de las propias cualidades",
      "Humildad profunda ante los superiores",
      "Lamento fúnebre entonado por una viuda"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1674",
    "question": "¿Qué cualidad describe a una persona «ecuánime»?",
    "options": [
      "Imparcial, serena, equilibrada y recta en el juicio sin dejarse llevar por pasiones",
      "Amante de los caballos de pura sangre árabe",
      "Inconstante y propensa a los cambios bruscos de humor"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1675",
    "question": "¿Qué significa el adjetivo «ubérrimo»?",
    "options": [
      "Extraordinariamente fértil, abundante y copioso de frutos",
      "Árido y desprovisto de vegetación arbórea",
      "Oscuro como una noche de tormenta marina"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1676",
    "question": "¿Qué describe a una persona «zahorí» en sentido figurado?",
    "options": [
      "Persona perspicaz, penetrante y capaz de descubrir o adivinar lo que está oculto a los ojos ajenos",
      "Comerciante de telas traídas de Oriente",
      "Navegante experto en el cruce de estrechos marítimos"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1677",
    "question": "¿Qué designa el término «ignominia»?",
    "options": [
      "Deshonor, oprobio público, vergüenza o afrenta grave",
      "Premio solemne otorgado a los mejores ciudadanos",
      "Tratado de alianza militar entre reyes"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1678",
    "question": "¿Qué significa la palabra «escarceo» en sentido figurado?",
    "options": [
      "Tentativa superficial, incursión ligera o coqueteo pasajero en una actividad o relación",
      "Duelo a espada hasta la muerte entre caballeros",
      "Construcción de murallas defensivas de cantería"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1679",
    "question": "¿Qué significa calificar un relato de «apócrifo»?",
    "options": [
      "Fabuloso, supuesto o fingido, no auténtico en cuanto a su presunto autor u origen",
      "Publicado con licencia del rey de Castilla",
      "Escrito originariamente en lengua hebrea antigua"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1680",
    "question": "¿Qué significa el adjetivo «sempiterno»?",
    "options": [
      "Que durará siempre; perpetuo o constante que parece no acabar nunca",
      "Que concluye en el plazo de siete días laborables",
      "Que pertenece exclusivamente a las estaciones primaverales"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1681",
    "question": "¿Qué significa el término «impronta»?",
    "options": [
      "Marca, huella o rasgo distintivo característico que algo o alguien deja impreso en otra cosa",
      "Imprenta mecánica del siglo XV",
      "Falta de puntualidad en una cita institucional"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1682",
    "question": "¿Qué cualidad describe a una persona «mesurada»?",
    "options": [
      "Moderada, prudente, comedida y juiciosa en sus palabras y actos",
      "Que trabaja midiendo telas en una sastrería",
      "Veloz en la marcha atlética por carretera"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1683",
    "question": "¿Qué significa el cultismo «advenimiento»?",
    "options": [
      "Llegada solemne, venida o instauración de una época, régimen o acontecimiento histórico importante",
      "Pérdida de la fe en las instituciones democráticas",
      "Juicio militar sumario tras una batalla"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1684",
    "question": "¿Qué significa el adjetivo «displicente»?",
    "options": [
      "Que manifiesta desagrado, desdén, frialdad o falta de interés y cortesía",
      "Muy solícito y dispuesto a servir a los demás",
      "Padecedor de una dolencia gástrica crónica"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1685",
    "question": "¿Qué describe a una persona «altruista»?",
    "options": [
      "Que procura el bien ajeno de manera desinteresada, incluso a costa del propio provecho",
      "Que solo piensa en acumular riquezas para sí misma",
      "De estatura física excepcionalmente alta"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1686",
    "question": "¿Qué significa la palabra «prodigio»?",
    "options": [
      "Suceso, hecho o persona extraordinario, maravilloso y que causa gran admiración o asombro",
      "Gasto desmedido y ruinoso de la fortuna familiar",
      "Accidente naval de graves consecuencias humanas"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1687",
    "question": "¿Qué significa el cultismo «parangón»?",
    "options": [
      "Comparación, semejanza o cotejo de una cosa con otra",
      "Techo de madera tallada en palacios barrocos",
      "Pájaro exótico de los bosques tropicales"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1688",
    "question": "¿Qué significa el adjetivo «hético»?",
    "options": [
      "Extremadamente flaco, escuálido, tísico o consumido por la enfermedad",
      "Conforme a los principios de la moral filosófica",
      "Procedente de las islas del mar Egeo"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },

  # --- 7. Figuras retóricas y Estilística (31 questions: es_1689 to es_1719) ---
  {
    "id": "es_1689",
    "question": "¿Qué figura consiste en repetir una o varias palabras al final de versos o frases consecutivas (opuesta a la anáfora)?",
    "options": [
      "Epífora o conversión",
      "Polisíndeton",
      "Quiasmo"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1690",
    "question": "¿Qué figura retórica se encuentra en la frase «Nuestras vidas son los ríos / que van a dar en la mar...» de Jorge Manrique?",
    "options": [
      "Alegoría / metáfora identificativa continuada",
      "Símil explícito con nexo",
      "Sinestesia"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1691",
    "question": "¿Qué figura retórica describe el pasaje «Caminaba el anciano encorvado, de tez rugosa como el tronco del roble y ojos apagados»?",
    "options": [
      "Prosopografía (descripción de los rasgos físicos exteriores)",
      "Etopeya pura",
      "Topografía"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1692",
    "question": "¿Qué figura literaria consiste en una sentencia moral breve y rotunda que encierra una verdad filosófica de valor universal?",
    "options": [
      "Sentencia, máxima o aforismo",
      "Hipérbaton",
      "Calambur"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1693",
    "question": "¿Qué figura retórica se identifica en «La dulce amargura del amor no correspondido»?",
    "options": [
      "Oxímoron",
      "Pleonasmo",
      "Sinécdoque"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1694",
    "question": "En la frase «Ganarse el pan honradamente», la palabra «pan» que designa el sustento general de la vida constituye:",
    "options": [
      "Sinécdoque de la parte por el todo",
      "Hipérbole",
      "Oxímoron"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1695",
    "question": "¿Qué figura retórica consiste en la repetición deliberada de conjunciones en «Y ríe, y llora, y sueña, y canta la tarde»?",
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
    "id": "es_1696",
    "question": "¿Qué figura se utiliza cuando se prescinde de conjunciones en «Llegó, luchó, triunfó, partió»?",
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
    "id": "es_1697",
    "question": "¿Qué figura retórica consiste en la semejanza fonética de palabras en «El erizo se eriza, se riza de risa»?",
    "options": [
      "Paronomasia lúdica",
      "Oxímoron",
      "Hipérbaton"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1698",
    "question": "¿Qué figura retórica se aprecia en la afirmación de Quevedo «Ayer se fue; mañana no ha llegado; / hoy se está yendo...»?",
    "options": [
      "Antítesis temporal y gradación",
      "Pleonasmo vicioso",
      "Sinestesia"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1699",
    "question": "¿Qué figura se produce al atribuir cualidades humanas a la luna en «La luna bajó a la fragua con su polisón de nardos»?",
    "options": [
      "Personificación o prosopopeya (de García Lorca)",
      "Hipérbaton",
      "Lítote"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1700",
    "question": "¿Qué figura consiste en la comparación de dos elementos mediante nexos como «parece» o «cual» («Sus cabellos brillaban cual hebras de oro fino»)?",
    "options": [
      "Símil o comparación",
      "Metáfora pura",
      "Oxímoron"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1701",
    "question": "¿Qué figura estilística define la exageración inaudita «Tenía una nariz que tapaba el horizonte entero»?",
    "options": [
      "Hipérbole caricaturesca",
      "Lítote modesta",
      "Sinécdoque"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1702",
    "question": "En la frase «Trajo dos botellas de Rioja para la cena», ¿qué figura metonímica nombra el producto mediante su lugar de procedencia?",
    "options": [
      "Metonimia de procedencia o lugar de origen",
      "Oxímoron",
      "Sinestesia"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1703",
    "question": "¿Qué figura consiste en la omisión voluntaria de una palabra que se sobreentiende con claridad («A enemigo que huye, [ponedle] puente de plata»)?",
    "options": [
      "Elipsis",
      "Polisíndeton",
      "Calambur"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1704",
    "question": "¿Qué figura retórica se encuentra en la repetición de palabras en «Dile que no venga, dile que no llame, dile que ya es tarde»?",
    "options": [
      "Anáfora",
      "Asíndeton",
      "Oxímoron"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1705",
    "question": "¿Qué figura retórica consiste en la repetición perceptible del sonido /s/ para evocar un susurro suave en el verso?",
    "options": [
      "Aliteración",
      "Hipérbaton",
      "Sinécdoque"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1706",
    "question": "¿Qué figura literaria consiste en una invocación vehemente a la naturaleza o a seres ausentes («¡Oh fuentes de cristal que reflejáis mi pena!»)?",
    "options": [
      "Apóstrofe lírico",
      "Pleonasmo",
      "Anadiplosis"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1707",
    "question": "¿Qué figura consiste en formular una pregunta cuya respuesta es evidente y no se espera para enfatizar una convicción?",
    "options": [
      "Interrogación retórica",
      "Execración",
      "Imprecación"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1708",
    "question": "¿Qué figura estilística define la atenuación que niega lo contrario («Esa novela no es nada aburrida» por «Es sumamente amena»)?",
    "options": [
      "Lítote",
      "Hipérbole",
      "Epíteto"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1709",
    "question": "¿Qué figura retórica encontramos en el uso de adjetivos prototípicos inherentes como «el ardiente fuego» o «la verde hierba»?",
    "options": [
      "Epíteto",
      "Sinestesia",
      "Oxímoron"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1710",
    "question": "¿Qué figura retórica se encuentra en la frase de Góngora «De este, pues, formidable de la tierra bostezo» (por la cueva)?",
    "options": [
      "Hipérbaton violento culterano con metáfora",
      "Asíndeton",
      "Símil directo"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1711",
    "question": "¿Qué figura consiste en la unión armónica de dos sensaciones procedentes de sentidos diferentes («una música suave y perfumada»)?",
    "options": [
      "Sinestesia",
      "Metonimia",
      "Sinécdoque"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1712",
    "question": "¿Qué figura retórica se encuentra en la oposición «Es tan corto el amor y es tan largo el olvido»?",
    "options": [
      "Antítesis con paralelismo (de Neruda)",
      "Pleonasmo",
      "Quiasmo inverso"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1713",
    "question": "¿Qué figura literaria consiste en una exageración desmedida destinada a causar asombro («Lloró tanto que inundó la habitación entera»)?",
    "options": [
      "Hipérbole",
      "Lítote",
      "Calambur"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1714",
    "question": "¿Qué figura retórica se aprecia en la afirmación «La ciudad dormía bajo un manto de silencio»?",
    "options": [
      "Personificación con metáfora",
      "Oxímoron",
      "Polisíndeton"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1715",
    "question": "¿Qué figura consiste en emplear una palabra que alude a una parte de un objeto para significar el todo («Contrataron treinta brazos para la vendimia»)?",
    "options": [
      "Sinécdoque de la parte por el todo",
      "Metáfora impura",
      "Oxímoron"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1716",
    "question": "¿Qué figura consiste en la adición de vocablos innecesarios para el sentido pero que aportan viveza emocional («Entró adentro con paso firme»)?",
    "options": [
      "Pleonasmo redundante",
      "Asíndeton",
      "Elipsis"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1717",
    "question": "¿Qué figura estilística define la comparación explícita «Sus dientes parecían perlas cultivadas»?",
    "options": [
      "Símil o comparación",
      "Metáfora pura",
      "Sinestesia"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1718",
    "question": "¿Qué figura retórica consiste en la repetición de palabras en orden inverso formando simetría («No todos los que son están, ni todos los que están son»)?",
    "options": [
      "Retruécano",
      "Epíteto",
      "Hipérbole"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1719",
    "question": "¿Qué figura consiste en la descripción del espacio o lugar natural donde transcurre una narración poética?",
    "options": [
      "Topografía literaria",
      "Cronografía",
      "Etopeya"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },

  # --- 8. Literatura y Cultura literaria (31 questions: es_1720 to es_1750) ---
  {
    "id": "es_1720",
    "question": "¿Qué célebre poema burlesco mitológico compuso Luis de Góngora en romances satirizando la tragedia clásica de dos amantes babilonios?",
    "options": [
      "Fábula de Píramo y Tisbe",
      "Fábula de Polifemo y Galatea",
      "Panegírico al Duque de Lerma"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1721",
    "question": "¿En qué tratado en verso publicado en 1609 expuso Lope de Vega su revolucionaria preceptiva dramática rompiendo las unidades aristotélicas?",
    "options": [
      "El arte nuevo de hacer comedias en este tiempo",
      "Laurel de Apolo",
      "La Filomena"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1722",
    "question": "¿Cuál es el famoso poema narrativo romántico de José de Espronceda protagonizado por el seductor don Félix de Montemar que presencia su propio entierro?",
    "options": [
      "El estudiante de Salamanca",
      "El diablo mundo",
      "Sancho Saldaña"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1723",
    "question": "¿Cuál es la conmovedora novela de Benito Pérez Galdós protagonizada por la humilde y caritativa criada Benina que mendiga en secreto para mantener a su señora arruinada?",
    "options": [
      "Misericordia (1897)",
      "Doña Perfecta",
      "Marianela"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1724",
    "question": "¿Qué novela galdosiana retrata la intolerancia religiosa y el choque ideológico en la ciudad imaginaria de Orbajosa?",
    "options": [
      "Doña Perfecta",
      "Gloria",
      "La desheredada"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1725",
    "question": "¿Qué novela cumbre de Ramón María del Valle-Inclán inauguró el ciclo novelesco sobre tiranos latinoamericanos retratando al déspota Santos Banderas?",
    "options": [
      "Tirano Banderas (1926)",
      "Sonata de otoño",
      "La corte de los milagros"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1726",
    "question": "¿Qué título recopilatorio dio el poeta sevillano Luis Cernuda a la totalidad de su obra poética, reflejando el conflicto entre el anhelo ideal y la limitación del mundo?",
    "options": [
      "La realidad y el deseo",
      "Donde habite el olvido",
      "Ocnos"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1727",
    "question": "¿Cuál es la célebre colección de cuentos del escritor mexicano Juan Rulfo publicada en 1953 con relatos como «¡Diles que no me maten!» y «Nos han dado la tierra»?",
    "options": [
      "El llano en llamas",
      "Pedro Páramo",
      "El gallo de oro"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1728",
    "question": "¿Qué novela de Gabriel García Márquez narra la apasionada y paciente historia de amor de Florentino Ariza y Fermina Daza a lo largo de más de cincuenta años?",
    "options": [
      "El amor en los tiempos del cólera",
      "El general en su laberinto",
      "La hojarasca"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1729",
    "question": "¿Cuál es la famosa obra de miscelánea lírica y prosística de Jorge Luis Borges publicada en 1960 que incluye parábolas, poemas y textos breves?",
    "options": [
      "El hacedor",
      "Ficciones",
      "El libro de arena"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1730",
    "question": "¿Qué influyente drama del dramaturgo mexicano Rodolfo Usigli satiriza la hipocresía política posrevolucionaria a través de la farsa y la usurpación de personalidad?",
    "options": [
      "El gesticulador (1938)",
      "Corona de sombra",
      "Jano es una muchacha"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1731",
    "question": "¿Quién es el autor de las «Sonatas» (de Primavera, de Estío, de Otoño y de Invierno), paradigma del modernismo decadentista en prosa en torno al marqués de Bradomín?",
    "options": [
      "Ramón María del Valle-Inclán",
      "Rubén Darío",
      "Francisco Villaespesa"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1732",
    "question": "¿Qué célebre poeta granadino del Renacimiento español tradujo la poesía de Petrarca y promovió junto a Garcilaso la adopción de los metros italianos?",
    "options": [
      "Juan Boscán",
      "Gutiérrez de Cetina",
      "Hernando de Acuña"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1733",
    "question": "¿Quién compuso el célebre madrigal renacentista «Ojos claros, serenos, / si de un dulce mirar sois alabados...»?",
    "options": [
      "Gutierre de Cetina",
      "Garcilaso de la Vega",
      "Francisco de la Torre"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1734",
    "question": "¿Qué poeta renacentista compuso el famoso soneto patriótico imperial que culmina con el verso «un monarca, un imperio y una espada»?",
    "options": [
      "Hernando de Acuña",
      "Fernando de Herrera",
      "Francisco de Aldana"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1735",
    "question": "¿Quién fue el gran poeta sevillano del Renacimiento tardío apodado «el Divino», autor de apasionadas canciones a la condesa de Gelves?",
    "options": [
      "Fernando de Herrera",
      "Baltasar del Alcázar",
      "Francisco de Rioja"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1736",
    "question": "¿Qué soldado y poeta místico y renacentista español compuso la impresionante «Epístola a Arias Montano» antes de morir en la batalla de Alcazarquivir?",
    "options": [
      "Francisco de Aldana",
      "Alonso de Ercilla",
      "Garcilaso de la Vega"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1737",
    "question": "¿Cuál es la comedia pastoril mitológica de Lope de Vega ambientada en los bosques de Arcadia publicada en 1598?",
    "options": [
      "La Arcadia",
      "La Dorotea",
      "Pastores de Belén"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1738",
    "question": "¿Cuál es la última gran obra de Lope de Vega escrita en prosa dialogada con versos intercalados rememorando sus amores juveniles con Elena Osorio?",
    "options": [
      "La Dorotea (1632)",
      "La Gatomaquia",
      "Rimas humanas y divinas"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1739",
    "question": "¿Qué célebre parodia heroica burlesca sobre gatos compuso Lope de Vega bajo el seudónimo de Tomé de Burguillos?",
    "options": [
      "La Gatomaquia",
      "La Mosquea",
      "La Murgetana"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1740",
    "question": "¿Quién escribió la magistral comedia del Siglo de Oro «La dama boba», donde el amor convierte a una muchacha ingenua en mujer despierta e inteligente?",
    "options": [
      "Lope de Vega",
      "Calderón de la Barca",
      "Tirso de Molina"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1741",
    "question": "¿Qué drama de honor campesino y tragedia lírica escribió Lope de Vega sobre la muerte anunciada del caballero don Alonso en Medina del Campo?",
    "options": [
      "El caballero de Olmedo",
      "Peribáñez y el comendador de Ocaña",
      "La Estrella de Sevilla"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1742",
    "question": "¿Quién es el autor de «Don Gil de las calzas verdes», una de las más divertidas y enredadas comedias de capa y espada del Siglo de Oro?",
    "options": [
      "Tirso de Molina",
      "Lope de Vega",
      "Calderón de la Barca"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1743",
    "question": "¿Qué teólogo y dramaturgo mercedario compuso la tragedia religiosa «El condenado por desconfiado» sobre la fe y la salvación eterna?",
    "options": [
      "Tirso de Molina (atribuida tradicionalmente)",
      "Mira de Amescua",
      "Calderón de la Barca"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1744",
    "question": "¿Cuál es la famosa novela picaresca de Francisco de Quevedo protagonizada por Pablos de Segovia?",
    "options": [
      "Historia de la vida del Buscón llamado don Pablos",
      "Los sueños",
      "La cuna y la sepultura"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1745",
    "question": "¿Qué obra moral satírica de Quevedo describe visiones infernales alegóricas de las debilidades y pecados de la sociedad española de su tiempo?",
    "options": [
      "Los sueños (publicada en 1627)",
      "La hora de todos y la Fortuna con seso",
      "Política de Dios"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1746",
    "question": "¿Quién compuso el desgarrador soneto amoroso conceptista que culmina con los célebres versos «serán ceniza, mas tendrá sentido; / polvo serán, mas polvo enamorado»?",
    "options": [
      "Francisco de Quevedo",
      "Luis de Góngora",
      "Lope de Vega"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1747",
    "question": "¿Qué obra alegórica satírica en prosa escribió Luis Vélez de Guevara en 1641 en la que un diablillo destapa los tejados de Madrid para ver las miserias humanas?",
    "options": [
      "El diablo cojuelo",
      "El día de fiesta por la tarde",
      "Guía y avisos de forasteros"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1748",
    "question": "¿Cuál es la novela pastoril renacentista de Jorge de Montemayor (1559) que inauguró con inmenso éxito el género pastoril en España?",
    "options": [
      "Los siete libros de la Diana",
      "Diana enamorada",
      "La Galatea"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1749",
    "question": "¿Qué primera novela publicó Miguel de Cervantes en 1585 adscribiéndose al género de la novela pastoril?",
    "options": [
      "La Galatea",
      "El cerco de Numancia",
      "Persiles y Sigismunda"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1750",
    "question": "¿Cuál es la última novela terminada por Cervantes días antes de su muerte en 1616, una obra maestra de la novela bizantina y de aventuras?",
    "options": [
      "Los trabajos de Persiles y Sigismunda",
      "Viaje del Parnaso",
      "Novelas ejemplares"
    ],
    "answer": 0,
    "difficulty": "medium",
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

    print(f"Batch 07 appended successfully! Total in spanish.json: {len(data)}")

if __name__ == "__main__":
    main()
