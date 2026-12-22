# -*- coding: utf-8 -*-
"""
Script to append Spanish Batch 06 (es_1251 to es_1500 - 250 questions)
Distribution:
1. Habilidades de comunicación: 31 questions (es_1251 to es_1281)
2. Modismos y Proverbios: 31 questions (es_1282 to es_1312)
3. Gramática y Sintaxis: 32 questions (es_1313 to es_1344)
4. Ortografía y Acentuación: 32 questions (es_1345 to es_1376)
5. Dificultades y Trampas del idioma: 31 questions (es_1377 to es_1407)
6. Vocabulario y Registros de la lengua: 31 questions (es_1408 to es_1438)
7. Figuras retóricas y Estilística: 31 questions (es_1439 to es_1469)
8. Literatura y Cultura literaria: 31 questions (es_1470 to es_1500)
Total: 250 questions.
Cumulative total after this batch: 1,500 questions.
"""

import json

new_questions = [
  # --- 1. Habilidades de comunicación (31 questions: es_1251 to es_1281) ---
  {
    "id": "es_1251",
    "question": "En la retórica clásica formulada por Aristóteles, ¿qué representa el componente «Ethos»?",
    "options": [
      "La pasión desenfrenada desprovista de lógica",
      "La credibilidad, autoridad moral, integridad y solvencia del orador ante el auditorio",
      "El número de citas bibliográficas en latín incluidas en el discurso"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1252",
    "question": "¿Qué componente de la retórica aristotélica alude a la conexión emocional, empatía y sensibilidad hacia los sentimientos de la audiencia?",
    "options": [
      "Logos",
      "Ethos",
      "Pathos"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1253",
    "question": "En el protocolo médico y comunicativo SPIKES para dar malas noticias, ¿qué significa la letra 'E' (Empathy)?",
    "options": [
      "Exigir el pago anticipado del tratamiento hospitalario",
      "Responder con empatía y comprensión sincera ante las emociones del paciente",
      "Evacuar la consulta para evitar situaciones incómodas"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1254",
    "question": "¿Qué revela en el lenguaje corporal el gesto involuntario de frotarse repetidamente la nuca con la mano?",
    "options": [
      "Felicidad desbordante y relajación absoluta",
      "Deseo de practicar natación deportiva",
      "Estrés, frustración acumulada, incomodidad o necesidad de aliviar la tensión cervical"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1255",
    "question": "En negociación y ventas, ¿en qué consiste la técnica del «búmeran» para responder a una objeción?",
    "options": [
      "Lanzar un insulto al comprador para desarmarlo",
      "Convertir la misma objeción del interlocutor en un argumento favorable y razón de compra",
      "Huir de la reunión antes de que el cliente firme el pedido"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1256",
    "question": "¿Qué función primordial desempeña la persona que asume el rol de «cronometrador» (timekeeper) en una reunión de trabajo?",
    "options": [
      "Sancionar económicamente a los rezagados",
      "Obligar a todos a correr durante la pausa del café",
      "Asegurar que cada punto de la agenda se trate dentro del tiempo asignado para evitar dispersiones"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1257",
    "question": "¿Cuál es la forma más asertiva de decir «no» a una petición laboral que desborda la capacidad de trabajo?",
    "options": [
      "Gritar que no es su obligación y marcharse dando un portazo",
      "Explicar con calma y claridad la carga actual, fijar prioridades y ofrecer una alternativa o fecha viable",
      "Aceptar en silencio sabiendo de antemano que no se entregará la tarea"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1258",
    "question": "En una entrevista de trabajo, ¿qué impresión transmite mantener una postura excesivamente rígida e inmóvil?",
    "options": [
      "Gran dinamismo y flexibilidad mental",
      "Inseguridad extrema, nerviosismo paralizante o actitud defensiva",
      "Dominio magistral de las relaciones públicas"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1259",
    "question": "¿Cuál es la recomendación fundamental para redactar un acta de reunión profesional eficaz?",
    "options": [
      "Transcribir palabra por palabra cada tos y chiste ocurrido en la sala",
      "Ocultar los desacuerdos para que el informe parezca unánime",
      "Registrar de forma sintética los acuerdos adoptados, las acciones concretas asignadas y los responsables y plazos de entrega"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1260",
    "question": "En oratoria, ¿qué efecto causa el uso de anécdotas de fracaso personal superado por parte del conferenciante?",
    "options": [
      "Destruye toda la reputación académica del ponente",
      "Humaniza al orador, genera identificación empática y refuerza la credibilidad del mensaje",
      "Aburre profundamente a los asistentes especializados"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1261",
    "question": "¿Qué microexpresión facial revela desprecio o superioridad moral según Paul Ekman?",
    "options": [
      "Una elevación unilateral asimétrica de la comisura de los labios (media sonrisa desdeñosa)",
      "Un parpadeo rápido simultáneo con ambos ojos",
      "Una apertura amplia de la mandíbula con bostezo prolongado"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1262",
    "question": "¿Cuál es el principal beneficio de emplear el «silencio intencionado» tras formular una pregunta crucial en una negociación?",
    "options": [
      "Permite que la otra parte reflexione, sienta la necesidad de llenar el vacío y revele información valiosa",
      "Fingir que se ha perdido la audición temporalmente",
      "Demostrar que el negociador se ha quedado dormido"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1263",
    "question": "En comunicación digital, ¿qué significa aplicar la regla de la «brevedad inteligente» en un correo corporativo?",
    "options": [
      "Enviar únicamente emojis sin ninguna palabra explicativa",
      "Ir directo al grano con párrafos concisos, títulos destacados y viñetas que faciliten la lectura rápida",
      "Escribir poemas alejandrinos en el cuerpo del correo"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1264",
    "question": "¿Cómo se describe la técnica comunicativa de «aislamiento de la objeción»?",
    "options": [
      "Preguntar al cliente si, aparte de esa dificultad específica, existe algún otro obstáculo para cerrar el acuerdo",
      "Encerrar al cliente en una sala sin luz hasta que cambie de opinión",
      "Ignorar deliberadamente la duda y hablar de las vacaciones"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1265",
    "question": "¿Por qué es crucial mantener una modulación vocal variada durante una charla de más de media hora?",
    "options": [
      "Para ejercitar los tímpanos de los asistentes de las primeras filas",
      "Porque el tono monótono fatiga la atención y adormece el cerebro del oyente",
      "Porque los reglamentos de acústica obligan a cambiar de frecuencia cada cinco minutos"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1266",
    "question": "¿Qué transmite un interlocutor que se sienta con el torso inclinado hacia adelante y las manos apoyadas en la mesa de forma distendida?",
    "options": [
      "Apatía, aburrimiento y deseos de retirarse",
      "Agresividad desmedida y hostilidad latente",
      "Interés activo, compromiso y predisposición positiva hacia el diálogo"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1267",
    "question": "¿Qué riesgo implica el uso de superlativos absolutos y promesas desmedidas («el mejor producto del universo») en un discurso persuasivo?",
    "options": [
      "Despierta escepticismo, reduce la credibilidad y debilita la confianza racional del público",
      "Provoca aplausos ininterrumpidos que alargan la sesión",
      "Obliga a registrar la marca en todos los planetas del sistema solar"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1268",
    "question": "En dinámicas de grupo, ¿qué es la técnica del «abogado del diablo»?",
    "options": [
      "Contratar a un penalista para redactar los contratos de trabajo",
      "Asignar deliberadamente a alguien el rol de cuestionar y buscar fallos a las propuestas mayoritarias para fortalecer el análisis",
      "Expulsar al miembro que manifieste cualquier objeción constructiva"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1269",
    "question": "¿Qué significa la «claridad de propósito» al comenzar una presentación oral?",
    "options": [
      "Indicar la hora exacta de finalización para que todos miren el reloj",
      "Contar una broma sobre la climatología local",
      "Exponer con total nitidez desde el inicio qué objetivo se persigue y qué beneficio obtendrá la audiencia"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1270",
    "question": "¿Cuál es la consecuencia de no respetar los turnos de palabra en una deliberación de comité directivo?",
    "options": [
      "Aumenta el caos, se pierde la información relevante y prolifera el resentimiento entre los participantes",
      "Se triplica la velocidad de toma de decisiones estratégicas",
      "Los participantes memorizan mejor las propuestas ajenas"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1271",
    "question": "¿Qué describe el término «asertividad escalada»?",
    "options": [
      "Aumentar progresivamente la firmeza de la demanda si la otra persona persiste en ignorar las peticiones previas razonables",
      "Subir a una montaña para practicar discursos al aire libre",
      "Amenazar físicamente al interlocutor tras el primer desacuerdo"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1272",
    "question": "¿Por qué es recomendable solicitar feedback específico en lugar de genérico («¿Qué te pareció?» vs. «¿Qué opinas de la propuesta de presupuesto?»)?",
    "options": [
      "Para limitar el tiempo de respuesta a dos palabras",
      "Porque orienta la reflexión del evaluador hacia áreas concretas y produce observaciones verdaderamente útiles y aplicables",
      "Porque el software corporativo rechaza preguntas de carácter general"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1273",
    "question": "¿Qué postura física del orador ante el atril denota mayor seguridad y aplomo ante el público?",
    "options": [
      "Apoyarse pesadamente sobre una sola pierna con la cabeza ladeada",
      "Esconder ambas manos en los bolsillos durante toda la intervención",
      "Pies firmes separados a la anchura de los hombros, peso equilibrado y hombros relajados pero erguidos"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1274",
    "question": "¿Cuál es el propósito del «reencuadre positivo» (reframing) en una negociación estancada?",
    "options": [
      "Cambiar la perspectiva de una dificultad mostrándola como una oportunidad compartida de crecimiento y mejora",
      "Comprar un cuadro artístico para adornar la sala de reuniones",
      "Disimular la bancarrota de una de las empresas negociadoras"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1275",
    "question": "¿Qué comunica mirar insistentemente hacia la puerta o hacia la ventana mientras otra persona comparte un problema íntimo?",
    "options": [
      "Gran concentración mental en la solución filosófica del conflicto",
      "Desconexión afectiva, prisa, falta de consideración o deseo de eludir la interacción",
      "Conocimientos avanzados en climatología exterior"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1276",
    "question": "¿Qué significa el principio de «consistencia» en la persuasión de Cialdini?",
    "options": [
      "Cocinar alimentos con la textura adecuada para cenas de gala",
      "Rechazar sistemáticamente cualquier cambio de horario laboral",
      "La tendencia de las personas a ser fieles y coherentes con los compromisos públicos o elecciones que han asumido previamente"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1277",
    "question": "¿Qué estrategia es aconsejable cuando se comete un error involuntario en una exposición pública?",
    "options": [
      "Reconocerlo brevemente con naturalidad y humor discreto, corregirlo y proseguir sin dramatizar",
      "Culpar inmediatamente al técnico de sonido o a los organizadores",
      "Abandonar el escenario corriendo entre sollozos"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1278",
    "question": "¿Cuál es la función del «lenguaje no verbal congruente» en un orador?",
    "options": [
      "Que sus gestos, postura y tono de voz respalden y refuercen coherentemente las palabras emitidas verbalmente",
      "Gesticular enérgicamente hacia la izquierda cuando se menciona el lado derecho",
      "Utilizar lenguaje de signos militar en recepciones sociales"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1279",
    "question": "¿Qué ventaja tiene enviar un correo de seguimiento (follow-up) inmediatamente tras una reunión clave con un cliente?",
    "options": [
      "Obligar al cliente a responder en menos de diez segundos",
      "Consolidar los puntos tratados, reconfirmar los acuerdos por escrito y demostrar profesionalidad y proactividad",
      "Asegurar que el cliente no pueda contratar a otros proveedores"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1280",
    "question": "¿Qué efecto comunicativo tiene modular la velocidad del habla haciéndola más pausada en los puntos clave de un mensaje?",
    "options": [
      "Facilita la asimilación cognitiva, enfatiza la trascendencia de la idea y genera expectación",
      "Demuestra que el orador padece problemas de memoria a corto plazo",
      "Reduce a la mitad el número de aplausos al terminar"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_1281",
    "question": "¿Qué caracteriza a una pregunta socrática en un debate de aprendizaje?",
    "options": [
      "Una interrogación que cuestiona supuestos básicos y guía al interlocutor a descubrir la verdad por su propio razonamiento",
      "Un acertijo mitológico sobre los dioses del Olimpo",
      "Una pregunta capciosa destinada a humillar al adversario en público"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },

  # --- 2. Modismos y Proverbios (31 questions: es_1282 to es_1312) ---
  {
    "id": "es_1282",
    "question": "¿Qué significa la locución popular «andar con pies de plomo»?",
    "options": [
      "Caminar con torpeza debido al calzado pesado de buceo",
      "Obrar con extrema cautela, prudencia y circunspección ante un asunto arriesgado",
      "Padecer una dolencia articular en los tobillos"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1283",
    "question": "¿Qué expresa la frase «estar en la flor de la vida»?",
    "options": [
      "Trabajar en un invernadero de plantas ornamentales",
      "Gozar de una etapa de juventud, vitalidad, plenitud física y esplendor personal",
      "Haber ganado un concurso de jardinería botánica"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1284",
    "question": "¿Qué significa la expresión «bajar la guardia»?",
    "options": [
      "Descender de la muralla de una fortaleza militar",
      "Rebajar el sueldo a los vigilantes de seguridad",
      "Descuidar la vigilancia, cautela o atención preventiva quedando vulnerable a un revés"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1285",
    "question": "¿Qué significa el modismo «cortar el bacalao»?",
    "options": [
      "Preparar pescado salado en una cocina tradicional",
      "Ser quien manda, toma las decisiones determinantes y tiene el verdadero control en un grupo",
      "Trabajar en una lonja pesquera del mar del Norte"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1286",
    "question": "¿Qué significa la frase «dar una de cal y otra de arena»?",
    "options": [
      "Preparar argamasa para levantar un muro de albañilería",
      "Alternar cosas agradables o favorables con otras desagradables o rigurosas para templar una situación",
      "Vender materiales de construcción al por mayor"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1287",
    "question": "¿Qué significa la expresión «echar un cable» a un amigo?",
    "options": [
      "Tender líneas telefónicas subterráneas en una calle",
      "Instalar enchufes eléctricos en una vivienda reformada",
      "Prestarle ayuda, socorro o apoyo oportuno en un momento de dificultad"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1288",
    "question": "¿Qué significa coloquialmente «hacer el agosto»?",
    "options": [
      "Tomarse vacaciones estivales en las costas mediterráneas",
      "Hacer un gran negocio y obtener abundantes ganancias económicas en poco tiempo",
      "Sembrar cereales durante el verano"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1289",
    "question": "¿Qué describe la locución marinera y figurada «ir viento en popa»?",
    "options": [
      "Que un proyecto o asunto prospera con notable éxito, rapidez y sin contratiempos",
      "Navegar a vela con olas de más de diez metros",
      "Huir de un combate naval en dirección contraria"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1290",
    "question": "¿Qué significa la frase «llegar y besar el santo»?",
    "options": [
      "Realizar una peregrinación religiosa a una ermita lejana",
      "Conseguir un objetivo, éxito o beneficio de manera inmediata y sin dilación a la primera tentativa",
      "Venerar una imagen sacra en Semana Santa"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1291",
    "question": "¿Qué peligro describe la frase «meterse en la boca del lobo»?",
    "options": [
      "Explorar madrigueras de carnívoros salvajes",
      "Alimentar animales de zoológico con la mano",
      "Exponerse de manera temeraria a un peligro grave o a una situación sumamente hostil"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1292",
    "question": "¿Qué significa «no dar pie con bola»?",
    "options": [
      "Cometer errores continuos e incapaz de acertar en lo que se hace o intenta",
      "Jugar al fútbol con botas reglamentarias",
      "Patear una pelota de tenis con calzado deportivo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1293",
    "question": "¿Qué significa «pasar la noche en blanco»?",
    "options": [
      "Dormir en un hotel con sábanas de lino blanco",
      "Pasar toda la noche sin dormir ni pegar ojo",
      "Presenciar las auroras boreales en Noruega"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1294",
    "question": "¿Qué seguridad expresa quien afirma que «pone la mano en el fuego» por alguien?",
    "options": [
      "Que está dispuesto a soportar quemaduras en un espectáculo de ilusionismo",
      "Que confía plenamente, de forma incondicional y absoluta en la inocencia o lealtad de esa persona",
      "Que los bomberos deben usar guantes ignífugos homologados"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1295",
    "question": "¿Qué reacción física y anímica describe «quedarse de piedra»?",
    "options": [
      "Petrificarse por congelación severa en alta montaña",
      "Haber sido esculpido por un artista renacentista",
      "Quedarse completamente atónito, paralizado y mudo por una sorpresa mayúscula o impresión súbita"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1296",
    "question": "¿Qué significa la locución «sacar las castañas del fuego» para otro?",
    "options": [
      "Resolverle una dificultad compleja o peligro asumiendo uno mismo los riesgos y el esfuerzo",
      "Vender castañas asadas en un puesto callejero durante el otoño",
      "Cocinar frutos secos en un horno de leña tradicional"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1297",
    "question": "¿Qué cualidad tiene una persona de «manga ancha»?",
    "options": [
      "Que viste camisas con mangas desproporcionadas",
      "Que es excesivamente tolerante, permisiva, indulgente o condescendiente con las normas y faltas",
      "Que practica el tiro con arco medieval"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1298",
    "question": "¿Qué significa «tener pájaros en la cabeza»?",
    "options": [
      "Dedicar la vida al estudio de la ornitología de campo",
      "Padecer una infestación de ácaros capilares",
      "Tener ideas fantasiosas, ilusorias, poco juiciosas y desprovistas de sentido práctico"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1299",
    "question": "¿Qué significa «verle las orejas al lobo»?",
    "options": [
      "Percibir de cerca la inminencia de un peligro grave y reaccionar con cautela o temor",
      "Cazar fieras salvajes en las montañas ibéricas",
      "Comprobar la morfología canina en una enciclopedia zoológica"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1300",
    "question": "¿Qué advierte la locución «vender la piel del oso antes de cazarlo»?",
    "options": [
      "La reglamentación de las ferias de peletería artesanal",
      "Dar por seguro un éxito, ganancia o beneficio antes de haberlo obtenido materialmente",
      "La prohibición legal de la caza furtiva en los parques nacionales"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1301",
    "question": "¿Qué significa la frase «volver a las andadas»?",
    "options": [
      "Reanudar excursiones campestres tras el invierno",
      "Recorrer caminos de tierra señalizados para ciclistas",
      "Reincidir en malas conductas, vicios o costumbres censurables que se habían abandonado"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1302",
    "question": "¿Qué postula el refrán «Cada palo que aguante su vela»?",
    "options": [
      "Que cada persona debe responsabilizarse plenamente de sus actos, cargas y consecuencias sin transferirlas a otros",
      "Que los mástiles de los veleros deben reforzarse con hierro forjado",
      "Que las velas de cera deben colocarse en candelabros pesados"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1303",
    "question": "¿Qué constata el adagio «El que la sigue, la consigue»?",
    "options": [
      "Los detectives privados terminan descubriendo a los sospechosos",
      "Que la perseverancia, constancia y empeño terminan por alcanzar los objetivos deseados",
      "Las carreras de relevos premian al atleta más veloz"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1304",
    "question": "¿Qué sentencia el dicho «En boca del mentiroso, lo cierto se hace dudoso»?",
    "options": [
      "Los exámenes odontológicos deben hacerse anualmente",
      "Quien acostumbra a mentir pierde toda credibilidad, de modo que ni siquiera cuando dice la verdad se le cree",
      "Los testigos juran decir la verdad ante la biblia"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1305",
    "question": "¿Qué moraleja encierra el refrán «La avaricia rompe el saco»?",
    "options": [
      "Los sacos de arpillera deben coserse con hilo reforzado",
      "El exceso de codicia o el afán desmedido de acumular suele terminar en la pérdida absoluta de lo que ya se tenía",
      "Los granos de café se transportan en costales de yute"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1306",
    "question": "¿Qué censura la frase tradicional «Oveja que bala, bocado que pierde»?",
    "options": [
      "Los pastores deben esquilar a las ovejas en primavera",
      "Las razas ovinas lecheras requieren alimentación especial",
      "Que quien se distrae hablando o quejándose pierde la oportunidad de aprovechar los beneficios presentes"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1307",
    "question": "¿Qué estímulo transmite la máxima «Quien no arriesga, no gana»?",
    "options": [
      "Para lograr metas valiosas e importantes es indispensable atreverse a asumir riesgos calculados",
      "Los casinos de juego siempre benefician a la banca",
      "Los deportes extremos exigen seguros de vida privados"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1308",
    "question": "¿Qué advierte el proverbio «Tanto va el cántaro a la fuente que al fin se rompe»?",
    "options": [
      "Los recipientes de arcilla deben manipularse con cuidado en las cocinas",
      "La repetición constante e imprudente de una acción arriesgada o abusiva termina por provocar un desastre",
      "Las fuentes públicas tienen agua potable no tratada químicamente"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1309",
    "question": "¿Qué significa la locución popular «costar Dios y ayuda»?",
    "options": [
      "Haber costado un esfuerzo inmenso, gigantesco y casi insuperable lograr algo",
      "Donar dinero a la construcción de templos religiosos",
      "Rezar oraciones litúrgicas en monasterios de clausura"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1310",
    "question": "¿Qué significa la frase «estar de uñas» con una persona?",
    "options": [
      "Acudir juntos a un salón de manicura estética",
      "Tocar instrumentos de cuerda pulsada con las uñas",
      "Estar en situación de enemistad, tensión hostil o constante enfado con alguien"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1311",
    "question": "¿Qué significa «tener la mosca detrás de la oreja»?",
    "options": [
      "Tener un insecto zumbando cerca de la cabeza",
      "Estar prevenido, receloso o con la sospecha inquieta de que algo malo va a suceder",
      "Padecer una otitis leve por picadura de mosquito"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_1312",
    "question": "¿Qué transmite la frase «a moro muerto, gran lanzada»?",
    "options": [
      "Alardear de valor contra quien ya está vencido, caído o no puede defenderse; valentía a destiempo y cobarde",
      "Las técnicas de combate de la caballería medieval castellana",
      "Los torneos de justas celebrados en la Edad Media"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Modismos y Proverbios"
  },

  # --- 3. Gramática y Sintaxis (32 questions: es_1313 to es_1344) ---
  {
    "id": "es_1313",
    "question": "En la frase «Un tercio de los electores [votó / votaron] a favor», ¿qué concordancia de número es válida según la RAE?",
    "options": [
      "Únicamente el singular 'votó'",
      "Son plenamente válidas ambas: en singular por concordar con 'un tercio', y en plural por concordancia ad sensum con 'los electores'",
      "Únicamente el plural 'votaron'"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1314",
    "question": "¿Cuál es la diferencia sintáctica entre la conjunción «sino» y «sino que»?",
    "options": [
      "Son sinónimos idénticos de libre elección",
      "«Sino» introduce palabras o sintagmas; «sino que» se emplea obligatoriamente cuando se introduce una oración con verbo conjugado",
      "«Sino que» solo se utiliza en poesía épica arcaica"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1315",
    "question": "En la frase «Al salir nosotros de la biblioteca, empezó a granizar», ¿qué fenómeno sintáctico encontramos?",
    "options": [
      "Una oración impersonal con sujeto nulo",
      "Una construcción de infinitivo con sujeto léxico propio expreso («nosotros»)",
      "Un anacoluto de concordancia verbal"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1316",
    "question": "Al pasar al estilo indirecto la frase «Dijo: 'Mañana vendré temprano'», ¿cuál es la correlación temporal correcta?",
    "options": [
      "Dijo que al día siguiente vendría temprano (el futuro pasa a condicional simple)",
      "Dijo que vendrá mañana temprano sin cambios",
      "Dijo que hubiera venido al día siguiente"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1317",
    "question": "En la oración «Hace tres semanas que no lo veo», ¿cuál es el análisis sintáctico del verbo «hace»?",
    "options": [
      "Verbo transitivo con sujeto elíptico 'él'",
      "Verbo copulativo atributivo",
      "Verbo impersonal con valor temporal que carece de sujeto léxico"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1318",
    "question": "¿Por qué no admiten grado comparativo ni superlativo los adjetivos relacionales (como 'solar', 'presidencial', 'muscular')?",
    "options": [
      "Porque clasifican al sustantivo en una categoría o relación objetiva sin expresar cualidades graduales",
      "Porque son términos de origen anglosajón moderno",
      "Porque terminan en consonante líquida"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1319",
    "question": "En la cláusula «Terminada la conferencia, los asistentes formularon preguntas», ¿qué estructura gramatical tenemos?",
    "options": [
      "Oración subordinada sustantiva completiva",
      "Construcción de participio absoluto con función adverbial temporal",
      "Perífrasis aspectual ingresiva"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1320",
    "question": "¿Cuál es la función del pronombre «se» en la oración «Pedro se tiñó el pelo de rubio»?",
    "options": [
      "«Se» de pasiva refleja",
      "«Se» impersonal",
      "«Se» reflexivo indirecto (el complemento directo es 'el pelo')"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1321",
    "question": "¿Cuál de las siguientes oraciones contiene una proposición subordinada consecutiva ponderativa?",
    "options": [
      "Hacía tanto calor en la sala que tuvimos que abrir todas las ventanas",
      "Iremos al concierto con tal de que consigas las entradas",
      "Aunque nos llamen a declarar, no diremos mentiras"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1322",
    "question": "¿Qué función cumple el sintagma preposicional entre corchetes en «La comisión nombró embajador [a don Rodrigo]»?",
    "options": [
      "Complemento circunstancial de destinatario",
      "Complemento directo de persona (marcado por la preposición 'a')",
      "Complemento indirecto puro"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1323",
    "question": "¿Cuál de las siguientes opciones ilustra el uso de un pronombre enclítico con infinitivo?",
    "options": [
      "Le dio un libro",
      "Se marchó pronto",
      "Decírselo claramente"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1324",
    "question": "¿Qué valor aspectual aporta la perífrasis verbal «soler + infinitivo» («Suele levantarse a las siete»)?",
    "options": [
      "Aspecto habitual o consuetudinario (acción que se repite por costumbre)",
      "Aspecto perfectivo o acabado",
      "Aspecto incoativo repentino"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1325",
    "question": "¿Cuál es la concordancia verbal correcta con el sujeto coordinado «Ni el frío ni la nieve [...] frenar su avance»?",
    "options": [
      "pudo (en singular exclusivamente)",
      "pudieron (en plural, admitiéndose también el singular, pero con preferencia general por el plural)",
      "ha podido en femenino"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1326",
    "question": "En la frase «Se premiará a los mejores expedientes», ¿por qué es incorrecto decir «*Se premiarán a los mejores expedientes»?",
    "options": [
      "Porque los expedientes son objetos inanimados",
      "Porque el premio se entrega en metálico",
      "Porque la presencia de la preposición 'a' convierte el sintagma en complemento directo de una oración impersonal con 'se', por lo que el verbo debe permanecer en singular"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1327",
    "question": "¿Cuál de los siguientes verbos de cambio expresa una transformación radical e involuntaria en el carácter o salud mental (como «se volvió loco»)?",
    "options": [
      "Volverse",
      "Hacerse",
      "Ponerse"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1328",
    "question": "¿Cuál de las siguientes formas verbales corresponde al futuro simple de subjuntivo (arcaico en la lengua hablada pero vivo en textos jurídicos)?",
    "options": [
      "Cantaré",
      "Cantare o cantares",
      "Cantaría"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1329",
    "question": "¿Qué función cumple el adverbio «así» en la frase «Déjalo así»?",
    "options": [
      "Complemento directo invariable",
      "Atributo copulativo estricto",
      "Complemento circunstancial de modo"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1330",
    "question": "¿Cuál es la forma del participio irregular para el verbo «satisfacer»?",
    "options": [
      "Satisfecho",
      "Satisfacido",
      "Satisfaciendo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1331",
    "question": "¿Qué tipo de coordinada es la oración «O bien entregas el informe hoy, o bien pides una prórroga por escrito»?",
    "options": [
      "Coordinada copulativa aditiva",
      "Coordinada disyuntiva distributiva",
      "Coordinada adversativa excluyente"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1332",
    "question": "En la frase «Se oían campanas a lo lejos», ¿cuál es el sujeto paciente de la oración de pasiva refleja?",
    "options": [
      "A lo lejos",
      "El pronombre 'se'",
      "El sintagma nominal 'campanas' (concuerda con el verbo 'oían')"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1333",
    "question": "¿Cuál de las siguientes formas de imperativo para el verbo «irse» en segunda persona del plural (vosotros) es la correcta según la RAE?",
    "options": [
      "Idos (o 'iros', admitido en el habla coloquial reciente por la RAE en 2017)",
      "Íbanse",
      "Vayan ustedes"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1334",
    "question": "¿Cuál es la función del segmento entre corchetes en «La noticia fue difundida [por las agencias de prensa]»?",
    "options": [
      "Complemento circunstancial de causa",
      "Complemento agente en oración pasiva",
      "Complemento de régimen preposicional"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1335",
    "question": "¿Qué expresa la perífrasis verbal «acabar de + infinitivo» («Acaba de llegar el paquete»)?",
    "options": [
      "Acción futura incierta",
      "Obligación legal inminente",
      "Acción recientemente concluida en el pasado inmediato"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1336",
    "question": "¿Cuál es el plural del sustantivo «régimen»?",
    "options": [
      "Regímenes (con desplazamiento del acento prosódico y tilde en la 'i')",
      "Régimenes (conservando el acento en la 'e')",
      "Los régimen invariable"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1337",
    "question": "¿Cuál es el plural normativo del sustantivo «espécimen»?",
    "options": [
      "Espécimenes",
      "Especímenes (con desplazamiento del acento a la sílaba '-cí-')",
      "Espécimens"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1338",
    "question": "¿Qué valor sintáctico tiene «que» en la frase «Tengo tantas cosas que hacer hoy»?",
    "options": [
      "Conjunción comparativa",
      "Adverbio de tiempo",
      "Pronombre relativo que introduce una subordinada con infinitivo dependiente de 'cosas'"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1339",
    "question": "¿Cuál de las siguientes oraciones contiene un verbo copulativo en uso estricto?",
    "options": [
      "La conferencia pareció interesantísima a todo el público",
      "El atleta corrió hacia la meta con entusiasmo",
      "El jardinero podó los setos floridos"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1340",
    "question": "¿Cuál de las siguientes formas es un adverbio demostrativo de lugar?",
    "options": [
      "Aquel",
      "Allí",
      "Cuyo"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1341",
    "question": "¿Cuál es la función del elemento subrayado en «Habló [durante horas] sin descanso»?",
    "options": [
      "Complemento indirecto",
      "Complemento directo de duración",
      "Complemento circunstancial de tiempo"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1342",
    "question": "¿Qué clase de palabra es «sendos» en «Ambos caballeros montaban sendos corceles blancos»?",
    "options": [
      "Determinante distributivo que significa 'uno cada uno' (incompatible con numerales)",
      "Pronombre demostrativo neutro",
      "Adjetivo calificativo sinónimo de enorme"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1343",
    "question": "¿Cuál de las siguientes opciones contiene un conector textual consecutivo?",
    "options": [
      "Sin embargo",
      "Por lo tanto (o por consiguiente)",
      "A pesar de que"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_1344",
    "question": "¿Qué función sintáctica desempeña «de la verdad» en «El conocimiento [de la verdad] nos hace libres»?",
    "options": [
      "Complemento circunstancial de modo",
      "Complemento agente del verbo hacer",
      "Complemento del nombre o modificador preposicional del sustantivo 'conocimiento'"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },

  # --- 4. Ortografía y Acentuación (32 questions: es_1345 to es_1376) ---
  {
    "id": "es_1345",
    "question": "¿Cuál es la regla oficial de la RAE sobre la acentuación gráfica de las letras mayúsculas?",
    "options": [
      "Las mayúsculas nunca se acentúan por razones de espacio tipográfico",
      "Las mayúsculas deben llevar tilde obligatoriamente según las mismas reglas que las minúsculas (ejemplo: «ÁFRICA», «Ángel»)",
      "Solo se acentúan si están al inicio de un párrafo"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1346",
    "question": "¿En cuál de las siguientes interjecciones la «h» debe escribirse al final según la norma ortográfica?",
    "options": [
      "¡Ah!",
      "¡Eh!",
      "En ambas opciones la 'h' final es preceptiva («¡ah!», «¡eh!», «¡oh!»)"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1347",
    "question": "¿Cuál es la función de la coma en la frase: «María estudia arquitectura; Carlos, medicina»?",
    "options": [
      "Marcar una coma elíptica que sustituye al verbo omitido («estudia»)",
      "Separar una aposición explicativa larga",
      "Introducir una subordinada causal"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1348",
    "question": "¿Por qué el plural de palabras terminadas en «-z» como «cruz» o «luz» se escribe con «c» («cruces», «luces»)?",
    "options": [
      "Por capricho fonético de los copistas medievales",
      "Porque en español la grafía 'z' se sustituye sistemáticamente por 'c' ante las vocales 'e' e 'i'",
      "Porque las palabras agudas no admiten zeda en plural"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1349",
    "question": "¿Cuál de las dos grafías es admitida por la Real Academia Española para palabras como «transporte / trasporte» o «transcribir / trascribir»?",
    "options": [
      "Únicamente la forma etimológica con 'trans-'",
      "Únicamente la forma simplificada con 'tras-'",
      "Ambas grafías son plenamente válidas y correctas en la norma académica"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1350",
    "question": "¿Por qué la palabra «alrededor» se escribe con una sola «r» a pesar de tener sonido vibrante múltiple fuerte /rr/?",
    "options": [
      "Porque tras las consonantes 'l', 'n' y 's' el sonido fuerte /rr/ se representa siempre con 'r' simple",
      "Porque es una excepción única en el diccionario",
      "Porque procede de una raíz germánica"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1351",
    "question": "¿Cómo se escribe la palabra compuesta por «vice» y «rector»?",
    "options": [
      "Vicerector con 'r' simple",
      "Vicerrector (se duplica la 'r' a 'rr' para mantener el sonido fuerte entre vocales)",
      "Vice-rector con guion"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1352",
    "question": "¿Cuál es la grafía correcta para el aparato que protege los edificios del impacto de los rayos?",
    "options": [
      "Pararayo",
      "Para-rayos",
      "Pararrayos (con doble erre)"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1353",
    "question": "¿En cuál de las siguientes palabras compuestas la primera conserva su acento gráfico?",
    "options": [
      "Físico-químico (unida por guion)",
      "Baloncesto",
      "Decimoséptimo"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1354",
    "question": "¿Cuál es la grafía correcta para la palabra que designa una línea perpendicular a la horizontal?",
    "options": [
      "Verticál",
      "Vertical (palabra aguda terminada en consonante distinta de n o s, sin tilde)",
      "Bertical con 'b'"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1355",
    "question": "¿Cuál de los siguientes términos está correctamente escrito con hache?",
    "options": [
      "Húmedo",
      "Úmedo",
      "Húmido"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1356",
    "question": "¿Por qué no lleva tilde la palabra «virrey»?",
    "options": [
      "Porque los títulos nobiliarios están exentos de reglas",
      "Porque es una excepción a las reglas generales",
      "Porque la 'y' final tiene consideración de consonante a efectos de acentuación gráfica (palabra aguda terminada en consonante distinta de n o s)"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1357",
    "question": "¿Cuál es la forma correcta para la palabra que designa una nave o barco?",
    "options": [
      "Embarcación",
      "Enbarcación",
      "Embarcazión"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1358",
    "question": "¿Cuál de las siguientes formas es la correcta para el verbo derivado de «civil»?",
    "options": [
      "Sivilizar",
      "Civilizar",
      "Civilisar"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1359",
    "question": "¿Cuál es la grafía correcta para el adjetivo que alude a algo que no tiene límites ni fin?",
    "options": [
      "Infinito",
      "Inphinito",
      "Imfinito"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1360",
    "question": "¿Cuál de las siguientes formas verbales con enclítico es una palabra esdrújula que debe llevar tilde obligatoria?",
    "options": [
      "Miralo",
      "Dímelo",
      "Cantale"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1361",
    "question": "¿Cuál de las siguientes palabras terminadas en «-bilidad» se escribe con «v» y es una célebre excepción a la regla general?",
    "options": [
      "Amabilidad",
      "Contabilidad",
      "Movilidad (y civilidad)"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1362",
    "question": "¿Cómo se escribe el número 16 en una sola palabra según la norma ortográfica vigente?",
    "options": [
      "Dieciséis (palabra aguda con tilde en la 'e')",
      "Dieciseis sin tilde",
      "Diez y seis"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1363",
    "question": "¿Cuál es la grafía correcta para el número 22 escrito en una sola palabra?",
    "options": [
      "Veintidos",
      "Veintidós (palabra aguda terminada en 's', con tilde en la 'o')",
      "Veinte y dos"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1364",
    "question": "¿Cuál es la forma correcta para el número 23 escrito en una sola palabra?",
    "options": [
      "Veintitres",
      "Veinte y tres",
      "Veintitrés (con tilde en la 'e')"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1365",
    "question": "¿Cuál de las siguientes palabras que contienen el grupo consonántico «ct» está correctamente escrita?",
    "options": [
      "Actitud",
      "Atitud",
      "Actitúd con tilde"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1366",
    "question": "¿Cuál de las siguientes formas es correcta para el sustantivo que designa la persona que preside una asamblea?",
    "options": [
      "Presidente",
      "Presidenta (reconocida plenamente por la RAE para la mujer que ejerce la presidencia)",
      "Ambas formas son reconocidas y válidas según el caso"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1367",
    "question": "¿Cuál de las siguientes palabras se escribe con «j» según la regla de los verbos terminados en «-jear»?",
    "options": [
      "Hojear",
      "Ojear",
      "Ambas opciones son correctas y se escriben con «j» (con distinto significado)"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1368",
    "question": "¿Cuál es la grafía correcta para el sustantivo que nombra la acción de conectar?",
    "options": [
      "Conexión",
      "Conección",
      "Conexsión"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1369",
    "question": "¿Cuál es la grafía correcta para el sustantivo que designa la acción de flexionar?",
    "options": [
      "Flección",
      "Flexión",
      "Flezión"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1370",
    "question": "¿Cuál es la forma correcta para la palabra que nombra la acción de anexar?",
    "options": [
      "Anección",
      "Anezión",
      "Anexión"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1371",
    "question": "¿Por qué lleva tilde la palabra «raíz»?",
    "options": [
      "Por contener un hiato formado por vocal abierta y vocal cerrada tónica",
      "Porque es una palabra esdrújula",
      "Por ser un monosílabo con tilde diacrítica"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1372",
    "question": "¿Por qué lleva tilde la palabra «laúd»?",
    "options": [
      "Porque es aguda terminada en consonante 'd'",
      "Por hiato acentual (vocal cerrada tónica 'ú' junto a vocal abierta átona 'a')",
      "Porque es un instrumento musical medieval"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1373",
    "question": "¿Cuál de las siguientes palabras lleva tilde obligatoria por contener un hiato acentual?",
    "options": [
      "Cuidado",
      "Ruido",
      "Ataúd"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1374",
    "question": "¿Cuál de las siguientes formas es la correcta para el adverbio derivado de «rápido»?",
    "options": [
      "Rápidamente (conserva la tilde del adjetivo base)",
      "Rapidamente sin tilde",
      "Rápida-mente con guion"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1375",
    "question": "¿Cuál de las siguientes formas es correcta para el adverbio derivado de «fácil»?",
    "options": [
      "Facilmente sin tilde",
      "Fácilmente (conserva la tilde de 'fácil')",
      "Facilménte con tilde en la 'e'"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_1376",
    "question": "¿Cuál de las siguientes formas es la correcta para el adverbio derivado de «difícil»?",
    "options": [
      "Dificilmente sin tilde",
      "Dificil-mente",
      "Difícilmente (conserva la tilde de 'difícil')"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },

  # --- 5. Dificultades y Trampas del idioma (31 questions: es_1377 to es_1407) ---
  {
    "id": "es_1377",
    "question": "¿Cuál es la diferencia entre los parónimos «develar» y «desvelar»?",
    "options": [
      "«Develar» es quitar el velo o descubrir un misterio; «desvelar» es quitar el sueño o poner gran cuidado en algo (aunque hoy se admiten solapamientos)",
      "«Develar» es dormir profundamente; «desvelar» es tejer una cortina",
      "Son términos botánicos incompatibles"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1378",
    "question": "¿Cuál es la distinción semántica entre «cima» con 'c' y «sima» con 's'?",
    "options": [
      "«Cima» es el punto más alto de una montaña; «sima» es una cavidad profunda, abismo o pozo natural en la tierra",
      "«Sima» es la cumbre de un volcán; «cima» es una cueva marina",
      "Son sinónimos idénticos de la orografía física"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1379",
    "question": "¿Qué diferencia existe entre «errar» sin hache y «herrar» con hache?",
    "options": [
      "«Errar» es cometer equivocaciones o vagar sin rumbo; «herrar» es poner herraduras a los caballos o marcar con hierro candente",
      "«Herrar» es fallar un tiro al blanco; «errar» es forjar metales en la herrería",
      "No existe la palabra herrar con hache"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1380",
    "question": "¿Cuál es la diferencia entre «deshecho» (con hache) y «desecho» (sin hache)?",
    "options": [
      "«Deshecho» es participio de deshacer (destruido, descompuesto); «desecho» es residuo, basura o derivado de desechar",
      "«Desecho» es participio de deshacer; «deshecho» es basura",
      "Son dos formas ortográficas del mismo verbo latino"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1381",
    "question": "¿Qué diferencia existe entre «hojear» y «ojear»?",
    "options": [
      "«Hojear» (con 'h') es pasar las hojas de un libro; «ojear» (sin 'h') es mirar rápida o superficialmente algo con los ojos",
      "«Ojear» es pasar páginas; «hojear» es mirar al horizonte",
      "Son dos formas alternativas de escribir el verbo mirar"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1382",
    "question": "¿Cuál es la diferencia entre los homófonos «huso» (con 'h') y «uso» (sin 'h')?",
    "options": [
      "«Huso» es el instrumento para hilar o cada una de las partes de la esfera terrestre (huso horario); «uso» es la acción de usar o costumbre",
      "«Uso» es el instrumento para hilar; «huso» es la acción de emplear",
      "Huso con hache solo se aplica a la aguja náutica"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1383",
    "question": "¿Cuál de las siguientes oraciones distingue con precisión «calló», «cayó» y «callo»?",
    "options": [
      "«Calló» es del verbo callar; «cayó» es de caer; «callo» es dureza en la piel o primera persona de callar",
      "«Cayó» es de callar; «calló» es de caer",
      "Son tres variantes fonéticas del dialecto andaluz sin diferencias"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1384",
    "question": "¿Qué falso amigo del inglés representa la palabra «carpet» en relación con el español?",
    "options": [
      "En inglés «carpet» significa alfombra o moqueta, no 'carpeta' (que en inglés se dice folder o file)",
      "Significa exactamente lo mismo en ambas lenguas",
      "En inglés alude a un documento financiero secreto"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1385",
    "question": "¿Cuál de las siguientes concordancias es la correcta en «Yo soy de los que [piensa / pensamos / piensan] que la educación es prioritaria»?",
    "options": [
      "La norma culta admite tanto la concordancia en tercera persona plural ('piensan', con 'los que') como en primera plural ('pensamos', concordando con el sujeto 'yo')",
      "Únicamente 'piensa' en singular",
      "Es una incorrección insalvable en cualquier registro"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1386",
    "question": "¿Qué significa el parónimo «obsoleto»?",
    "options": [
      "Anticuado, en desuso o inadecuado para las circunstancias actuales",
      "Moderno y a la vanguardia de la tecnología",
      "Sólido y resistente a los impactos"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1387",
    "question": "¿Cuál es la diferencia entre los parónimos «rebelión» y «revelación»?",
    "options": [
      "«Rebelión» es sublevación o resistencia a la autoridad; «revelación» es manifestación de un secreto o misterio",
      "«Revelación» es un motín militar; «rebelión» es una inspiración profética",
      "Son sinónimos idénticos de origen latino"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1388",
    "question": "¿Por qué es redundante la expresión «persona humana»?",
    "options": [
      "Porque en el lenguaje común toda persona es por naturaleza humana (salvo en el derecho cuando se distingue la persona jurídica)",
      "Porque persona solo se aplica a los ciudadanos mayores de edad",
      "Porque humana es un adjetivo exclusivo de la medicina"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1389",
    "question": "¿Cuál de las siguientes formas es correcta para el verbo derivado de «influencia»?",
    "options": [
      "Influir",
      "Influenciar (ambas son válidas, con preferencia tradicional por 'influir')",
      "Ambas opciones son correctas y están registradas en el diccionario"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1390",
    "question": "¿Cuál es el participio irregular del verbo «bendecir» que funciona exclusivamente como adjetivo?",
    "options": [
      "Bendito (adjetivo) y bendecido (participio verbal compuesto: «ha bendecido»)",
      "Bendito exclusivamente para todos los tiempos",
      "Bendecido exclusivamente sin forma adjetiva"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1391",
    "question": "¿Cuál de las siguientes oraciones presenta una concordancia correcta con el adjetivo «juntos»?",
    "options": [
      "Ellos llegaron juntos al teatro",
      "Ellas llegaron juntas al teatro",
      "Ambas opciones son correctas respetando la concordancia de género"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1392",
    "question": "¿Cuál es la diferencia entre los parónimos «vocal» y «bucal»?",
    "options": [
      "«Vocal» es relativo a la voz; «bucal» es relativo a la boca como cavidad física anatómica",
      "«Bucal» es cantar en tono alto; «vocal» es enjuagarse los dientes",
      "Son sinónimos intercambiables en odontología"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1393",
    "question": "¿Cuál es la diferencia entre los homófonos «tubo» y «tuvo»?",
    "options": [
      "«Tubo» (con 'b') es una pieza cilíndrica hueca; «tuvo» (con 'v') es forma del verbo tener",
      "«Tuvo» es una pieza cilíndrica; «tubo» es del verbo tener",
      "Son dos formas alternativas de la conjugación de tener"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1394",
    "question": "¿Cuál de las siguientes oraciones comete una ultracorrección indebida?",
    "options": [
      "«Bacalao» pronunciado o escrito incorrectamente como *«bacalado»",
      "«Bilbao» escrito como Bilbao",
      "«Colacao» pronunciado con normalidad"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1395",
    "question": "¿Cuál de las siguientes formas es la correcta para expresar el adverbio interrogativo de tiempo?",
    "options": [
      "¿Cuándo?",
      "¿Cuando sin tilde?",
      "¿Cuán do?"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1396",
    "question": "¿Cuál es la diferencia entre «adrede» y «a posta / aposta»?",
    "options": [
      "Son sinónimos que significan 'a propósito, deliberadamente o con intención premeditada'",
      "«Adrede» significa por casualidad; «aposta» con furia",
      "Son formas dialectales antagónicas"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1397",
    "question": "¿Cuál es la forma correcta para la palabra que alude al médico especialista en niños?",
    "options": [
      "Pediatra",
      "Pediatro para hombres",
      "Médico de infancia exclusivamente"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1398",
    "question": "¿Cuál de las siguientes opciones contiene un conector adversativo que introduce una objeción parcial?",
    "options": [
      "No obstante",
      "Por consiguiente",
      "Asimismo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1399",
    "question": "¿Cuál de las siguientes expresiones es correcta para expresar la causa?",
    "options": [
      "A causa de",
      "Por motivo de",
      "Ambas opciones son plenamente válidas y equivalentes"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1400",
    "question": "¿Cuál de las siguientes oraciones incurre en discordancia de número?",
    "options": [
      "La gente salieron corriendo despavorida (discordancia; lo correcto es 'salió')",
      "La gente salió corriendo despavorida",
      "Las personas salieron corriendo despavoridas"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1401",
    "question": "¿Por qué es incorrecto decir «más mayor»?",
    "options": [
      "Porque «mayor» ya es un adjetivo en grado comparativo sintético que significa 'más grande' o 'de más edad', resultando la anteposición de 'más' un pleonasmo",
      "Porque mayor solo se aplica a los edificios",
      "Porque debe decirse «más máximo»"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1402",
    "question": "¿Por qué es incorrecto decir «más mejor»?",
    "options": [
      "Porque «mejor» es ya comparativo sintético de 'bueno'; anteponerle 'más' constituye una redundancia o pleonasmo censurado",
      "Porque mejor es un sustantivo neutro",
      "Porque exige el artículo determinativo femenino"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1403",
    "question": "¿Cuál es la diferencia entre los verbos «desbastar» y «devastar»?",
    "options": [
      "«Desbastar» (con 'b') es quitar las asperezas o tosquedad de una materia; «devastar» (con 'v') es destruir, arrasar o asolar un territorio",
      "«Devastar» es pulir madera; «desbastar» es demoler una ciudad con bombas",
      "Son variantes sinónimas de la arquitectura naval"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1404",
    "question": "¿Cuál de las siguientes opciones distingue con rigor «sesión», «sección» y «cesión»?",
    "options": [
      "«Sesión» es espacio de tiempo para una actividad; «sección» es parte o división de un todo; «cesión» es la acción de ceder o transferir",
      "«Cesión» es reunirse en asamblea; «sesión» es cortar con tijeras",
      "Son tres variantes sinónimas del ámbito contable"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1405",
    "question": "¿Cuál es la diferencia entre «apóstrofe» y «apóstrofo»?",
    "options": [
      "«Apóstrofe» es la figura retórica de invocación vehemente; «apóstrofo» es el signo ortográfico auxiliar (')",
      "«Apóstrofo» es un insulto poético; «apóstrofe» es un signo de puntuación",
      "No existe la palabra apóstrofo en el diccionario de la lengua"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1406",
    "question": "¿Cuál es la diferencia entre «vórtice» y «vértice»?",
    "options": [
      "«Vórtice» es un remolino o torbellino de gran fuerza; «vértice» es el punto en que coinciden los dos lados de un ángulo o la cúspide de algo",
      "«Vértice» es un huracán; «vórtice» es la punta de un triángulo",
      "Son términos botánicos que describen la raíz de las plantas"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_1407",
    "question": "¿Cuál de las siguientes formas es la correcta para el verbo derivado de «hábito»?",
    "options": [
      "Habituar",
      "Habituarse",
      "Ambas opciones son correctas en uso transitivo o pronominal"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },

  # --- 6. Vocabulario y Registros de la lengua (31 questions: es_1408 to es_1438) ---
  {
    "id": "es_1408",
    "question": "¿Qué significa el cultismo «óbice» en la expresión clásica «no ser óbice para...»?",
    "options": [
      "Obstáculo, impedimento o estorbo",
      "Ventaja competitiva imbatible",
      "Tratado de paz definitivo"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1409",
    "question": "¿Qué significa la palabra «acicate» en sentido figurado?",
    "options": [
      "Incentivo, estímulo o motivo que impulsa a actuar o superarse",
      "Veneno mortal extraído de serpientes",
      "Herramienta pesada para partir piedras"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1410",
    "question": "¿Qué significa el adjetivo «baladí»?",
    "options": [
      "De escasa importancia, insignificante o de poco valor o sustancia",
      "Valioso y digno de ser guardado en una cámara acorazada",
      "Originario de los desiertos arábigos"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1411",
    "question": "¿Qué describe a una persona «cicatera»?",
    "options": [
      "Avara, mezquina, tacaña y que escatima lo que debe dar o gastar",
      "Generosa y desprendida con los necesitados",
      "Valiente en los duelos de espadachines"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1412",
    "question": "¿Qué significa calificar un hecho o verdad de «palmario»?",
    "options": [
      "Claro, patente, evidente y manifiesto que no admite duda",
      "Oculto en el fondo de una gruta submarina",
      "Relativo a las hojas de las palmeras datileras"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1413",
    "question": "¿Qué significa el término «encono»?",
    "options": [
      "Rencor arraigado, animadversión o resentimiento profundo y persistente hacia alguien",
      "Amor apasionado y correspondido con devoción",
      "Habilidad manual para tallar maderas nobles"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1414",
    "question": "¿Qué designa la palabra «vaticinio»?",
    "options": [
      "Pronóstico, profecía o predicción de un hecho futuro",
      "Palacio residencial de una autoridad eclesiástica",
      "Decreto ministerial de emergencia nacional"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1415",
    "question": "¿Qué significa el adjetivo «fútil»?",
    "options": [
      "De poco aprecio o importancia, vano, superficial o frívolo",
      "Fecundo y productor de ricas cosechas agrícolas",
      "Extremadamente peligroso para la salud pública"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1416",
    "question": "¿Qué cualidad describe a un terreno o esfuerzo calificado de «baldío»?",
    "options": [
      "Inútil, infructuoso, estéril o sin cultivar ni dar fruto",
      "Sumamente fértil y regado por ríos caudalosos",
      "Propiedad privada de un señor feudal"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1417",
    "question": "¿Qué describe el adjetivo «hierático» en el arte y en la actitud personal?",
    "options": [
      "Solemne, rígido, majestuoso, severo y que no muestra emoción ni expresividad",
      "Alegre, jocoso y gesticulante como un comediante",
      "Desaliñado y descuidado en el vestir"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1418",
    "question": "¿Qué describe una atmósfera o poesía calificada de «bucólica»?",
    "options": [
      "Pastoral, campestre, serena y que evoca la vida pacífica y amena del campo y los pastores",
      "Urbana, ruidosa y contaminada por el tráfico industrial",
      "Bélica y centrada en sangrientos asedios militares"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1419",
    "question": "¿Qué significa calificar una situación de «dantesca»?",
    "options": [
      "Que causa espanto, horror y desolación sobrecogedora, como las escenas del Infierno de Dante Alighieri",
      "Agradable y divertida como una comedia infantil",
      "Redactada en lengua toscana medieval"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1420",
    "question": "¿Qué significa el adjetivo «kafkiano» en el análisis social o psicológico?",
    "options": [
      "Absurdo, angustioso, laberíntico, opresivo o pesadillesco, como el universo literario de Franz Kafka",
      "Científicamente estructurado según el positivismo",
      "Económicamente próspero y sin deudas"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1421",
    "question": "¿Qué describe una conducta «quijotesca»?",
    "options": [
      "Idealista desinteresada, noble y justiciera pero ingenua y ajena a la realidad práctica",
      "Cobarde y calculadora para lucrarse con el dinero público",
      "Especializada en la cría caballar manchega"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1422",
    "question": "¿Qué significa el adjetivo «maquiavélico» en la política y el trato humano?",
    "options": [
      "Astuto, cínico, calculador y que no duda en usar el engaño con tal de lograr el fin propuesto",
      "Fiel a los ideales evangélicos de pureza de corazón",
      "Natural de la ciudad italiana de Florencia"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1423",
    "question": "En el lenguaje jurídico formal, ¿qué significa la locución «habida cuenta de»?",
    "options": [
      "Teniendo en consideración, en atención a o teniendo presente",
      "Habiendo pagado la factura del restaurante",
      "Sin considerar ningún antecedente probatorio"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1424",
    "question": "¿Qué significa en la argumentación forense la frase «a mayor abundamiento»?",
    "options": [
      "Para añadir más pruebas, razones suplementarias o argumentos adicionales que refuerzan lo ya expuesto",
      "Para indicar que se ha agotado el tiempo de réplica",
      "Para solicitar un aumento en las costas procesales"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1425",
    "question": "¿Cuál es el significado de la locución «de conformidad con»?",
    "options": [
      "De acuerdo con, con arreglo a o coincidiendo plenamente con lo establecido en una norma",
      "En franca oposición y rebeldía ante la ley",
      "Con resignación triste y pesadumbre de ánimo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1426",
    "question": "¿Qué designa el sustantivo «pusilanimidad»?",
    "options": [
      "Falta de ánimo, cobardía, apocamiento o miedo a afrontar situaciones comprometidas",
      "Valentía heroica en el campo de batalla",
      "Fuerza muscular desarrollada por el levantamiento de pesas"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1427",
    "question": "¿Qué significa el adjetivo «pernicioso»?",
    "options": [
      "Gravemente dañoso, perjudicial o nocivo para la salud física o moral",
      "Beneficioso y saludable para el organismo",
      "Económico y de fácil adquisición comercial"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1428",
    "question": "¿Qué describe a una persona «meliflua» en su forma de hablar?",
    "options": [
      "Que habla con una dulzura exagerada, empalagosa y afectada que denota falsedad",
      "Brusca, grosera y de voz áspera e insultante",
      "Que padece problemas crónicos de faringitis"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1429",
    "question": "¿Qué significa la palabra «letargo»?",
    "options": [
      "Estado de somnolencia profunda, inactividad prolongada o modorra",
      "Ritmo acelerado en una carrera deportiva",
      "Alegría incontrolable en una fiesta popular"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1430",
    "question": "¿Qué significa el cultismo «ignoto»?",
    "options": [
      "No conocido, ignorado o no descubierto",
      "Famoso y celebrado en todo el orbe",
      "Fabricado con materias ignífugas"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1431",
    "question": "¿Qué define a un escritor o intelectual «erudito»?",
    "options": [
      "Que posee un conocimiento vasto, profundo y documentado en una o múltiples disciplinas",
      "Que carece de estudios primarios oficiales",
      "Que copia libros ajenos sin citar autores"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1432",
    "question": "¿Qué significa calificar un ambiente de «mefítico»?",
    "options": [
      "Fétido, pestilente, irrespirable o que despide gases tóxicos e insalubres",
      "Aromatizado con esencias florales de jazmín",
      "Gélido como el clima de los polos"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1433",
    "question": "¿Qué significa el término «apoteosis»?",
    "options": [
      "Glorificación ensalzada, culminación triunfal y deslumbrante de un acontecimiento o espectáculo",
      "Derrota aplastante en el campo de batalla",
      "Fórmula magistral prescrita por un farmacéutico"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1434",
    "question": "¿Qué designa el sustantivo «hegemonía»?",
    "options": [
      "Supremacía, predominio o liderazgo indiscutible de un Estado o grupo sobre otros",
      "Pérdida de la independencia territorial",
      "Acuerdo de no agresión mutua entre naciones neutrales"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1435",
    "question": "¿Qué describe a una persona «zalamera»?",
    "options": [
      "Que hace demostraciones de cariño afectadas, empalagosas y halagos exagerados para conseguir algo",
      "Severa, distante y antipática en el trato personal",
      "Dedicada a la pesca en el mar Cantábrico"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1436",
    "question": "¿Qué significa el adjetivo «inconmensurable»?",
    "options": [
      "Tan enorme, inmenso o desmedido que no se puede medir ni calibrar",
      "Diminuto y visible únicamente al microscopio",
      "Fabricado en madera de pino sin tratar"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1437",
    "question": "¿Qué describe a una sustancia o persona «volátil»?",
    "options": [
      "Que se evapora con rapidez o que es sumamente inconstante y mudable de ideas y estados de ánimo",
      "Fija y arraigada firmemente a la tierra",
      "Completamente sorda ante los sonidos agudos"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_1438",
    "question": "¿Qué significa el adjetivo culto «sempiterno»?",
    "options": [
      "Que durará siempre; que habiendo tenido principio no tendrá fin, o perpetuo",
      "Que dura únicamente siete días",
      "Que florece en las ramas de los álamos durante la primavera"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },

  # --- 7. Figuras retóricas y Estilística (31 questions: es_1439 to es_1469) ---
  {
    "id": "es_1439",
    "question": "¿Qué figura retórica consiste en repetir la última palabra de un verso al principio del siguiente («...el río llevaba flores, / flores que el viento mecía»)?",
    "options": [
      "Anadiplosis o conduplicación",
      "Hipérbaton extremo",
      "Calambur"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1440",
    "question": "¿Qué figura consiste en la inversión intencionada de los términos de una proposición en la siguiente («No se vive para comer, sino que se come para vivir»)?",
    "options": [
      "Retruécano o conmutación",
      "Epíteto",
      "Asíndeton"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1441",
    "question": "¿Qué figura consiste en emplear deliberadamente una palabra o expresión grosera, chocante o brutal en lugar de la forma neutra (contrario al eufemismo)?",
    "options": [
      "Disfemismo (como «estirar la pata» por morir)",
      "Lítote",
      "Paralelismo"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1442",
    "question": "En el Cantar de mio Cid, las fórmulas fijas como «el que en buena hora nació» o «el de la luenga barba» constituyen:",
    "options": [
      "Epítetos épicos del héroe",
      "Metáforas culteranas",
      "Oxímoron bélicos"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1443",
    "question": "¿Qué figura retórica consiste en una explicación o perífrasis libre para amplificar y aclarar un concepto complejo?",
    "options": [
      "Paráfrasis retórica",
      "Sinécdoque inversa",
      "Aliteración"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1444",
    "question": "¿Qué figura consiste en la acumulación desbordante y sucesiva de múltiples adjetivos o sustantivos que describen un mismo estado anímico?",
    "options": [
      "Sinatroísmo o acumulación caótica",
      "Aposiopesis",
      "Quiasmo"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1445",
    "question": "¿Qué figura retórica se encuentra en la afirmación irónica «¡Qué puntual eres!» dirigida a quien llega con una hora de retraso?",
    "options": [
      "Ironía o antífrasis",
      "Pleonasmo",
      "Hipérbaton"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1446",
    "question": "¿Qué figura literaria consiste en una comparación que prescinde del nexo 'como' identificando directamente un término real con uno evocado («El llanto de la guitarra»)?",
    "options": [
      "Metáfora lírica",
      "Símil explícito",
      "Zeugma gramatical"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1447",
    "question": "En los versos «Por una mirada, un mundo; / por una sonrisa, un cielo...», ¿qué figura poética crea simetría rítmica?",
    "options": [
      "Paralelismo con elipsis verbal (de Bécquer)",
      "Polisíndeton",
      "Oxímoron"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1448",
    "question": "¿Qué figura consiste en la personificación de entidades abstractas como la Justicia, la Muerte o la Esperanza a lo largo de un relato?",
    "options": [
      "Alegoría o personificación alegórica",
      "Hipérbaton",
      "Lítote"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1449",
    "question": "En la frase «Se tomó tres copas en la taberna», ¿qué figura metonímica nombra el contenido a través del continente?",
    "options": [
      "Metonimia de continente por contenido",
      "Sinestesia acústica",
      "Oxímoron líquido"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1450",
    "question": "¿Qué figura se utiliza cuando se dice que alguien «ha descansado en la paz del Señor» en lugar de decir que ha muerto?",
    "options": [
      "Eufemismo piadoso",
      "Disfemismo cómico",
      "Sarcasmo cruel"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1451",
    "question": "¿Qué figura retórica se encuentra en la frase «Un rayo de sol acariciaba las flores del jardín»?",
    "options": [
      "Personificación o prosopopeya",
      "Sinécdoque",
      "Hipérbaton"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1452",
    "question": "¿Qué figura retórica explota la homofonía en frases como «Si el rey no muere, el reino muere»?",
    "options": [
      "Paronomasia o calambur lúdico",
      "Polisíndeton",
      "Epifonema"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1453",
    "question": "¿Qué figura estilística combina impresiones táctiles con impresiones sonoras («un sonido aterciopelado», «gritos agudos y punzantes»)?",
    "options": [
      "Sinestesia sensorial",
      "Oxímoron conceptual",
      "Hipérbole"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1454",
    "question": "¿Qué figura consiste en la contraposición violenta de dos términos contrarios en la misma oración («Cuna y sepultura en un mismo día»)?",
    "options": [
      "Antítesis",
      "Pleonasmo",
      "Sinécdoque"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1455",
    "question": "¿Qué figura retórica se identifica en «Voló como un halcón hacia la cumbre»?",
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
    "id": "es_1456",
    "question": "¿Qué figura literaria consiste en una exageración manifiesta orientada a engrandecer o empequeñecer un hecho («Te he llamado un millón de veces hoy»)?",
    "options": [
      "Hipérbole coloquial",
      "Lítote",
      "Epíteto"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1457",
    "question": "En la frase «El acero toledano atravesó el escudo del rival», la palabra «acero» por «espada» ejemplifica una figura de:",
    "options": [
      "Metonimia de la materia por el objeto",
      "Sinestesia táctil",
      "Calambur"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1458",
    "question": "¿Qué figura retórica define el poema que reproduce una estructura métrica en la que cada estrofa comienza con el último verso de la precedente?",
    "options": [
      "Epanadiplosis estrófica o encadenamiento",
      "Sonetillo libre",
      "Romance heroico"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1459",
    "question": "¿Qué figura consiste en callar lo que se pretende dar a entender con viveza, interrumpiendo abruptamente el enunciado («Si yo hablara...»)?",
    "options": [
      "Reticencia o aposiopesis",
      "Hipérbaton",
      "Pleonasmo"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1460",
    "question": "¿Qué figura consiste en la alusión a una persona o cosa no por su nombre propio sino por una perífrasis circunstancial («El Manco de Lepanto» por Cervantes)?",
    "options": [
      "Antonomasia perifrística",
      "Oxímoron",
      "Sinestesia"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1461",
    "question": "¿Qué figura consiste en la unión armónica de conceptos contrarios para iluminar una verdad más profunda («La soledad sonora» de San Juan de la Cruz)?",
    "options": [
      "Oxímoron poético-místico",
      "Lítote atenuada",
      "Pleonasmo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1462",
    "question": "¿Qué figura literaria consiste en una pregunta formulada no para obtener respuesta sino para provocar convicción o conmoción en el receptor?",
    "options": [
      "Interrogación retórica",
      "Apóstrofe épico",
      "Execración"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1463",
    "question": "¿Qué figura estilística atenúa una cualidad diciendo lo contrario negado («El banquete no estuvo nada mal» por «Estuvo excelente»)?",
    "options": [
      "Lítote",
      "Hipérbole",
      "Anáfora"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1464",
    "question": "¿Qué figura retórica se encuentra en la frase «Entró con pasos sigilosos en la oscura noche»?",
    "options": [
      "Epíteto ('oscura noche')",
      "Sinestesia",
      "Quiasmo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1465",
    "question": "¿Qué figura retórica consiste en la alteración radical del orden natural de las palabras en una frase («Del salón en el ángulo oscuro...»)?",
    "options": [
      "Hipérbaton",
      "Elipsis",
      "Aliteración"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1466",
    "question": "¿Qué figura retórica encontramos en la expresión «hacer un mar de dudas»?",
    "options": [
      "Metáfora continuada hiperbólica",
      "Oxímoron",
      "Asíndeton"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1467",
    "question": "¿Qué figura consiste en la reiteración sistemática de una consonante en un verso para imitar el sonido de la naturaleza?",
    "options": [
      "Aliteración onomatopéyica",
      "Polisíndeton",
      "Sinécdoque"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1468",
    "question": "¿Qué figura literaria consiste en una súplica vehemente y desgarrada dirigida a una entidad superior («¡Piedad, Señor, para los afligidos!»)?",
    "options": [
      "Deprecación",
      "Execración",
      "Imprecación"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_1469",
    "question": "¿Qué figura estilística define la frase «El tiempo es oro»?",
    "options": [
      "Metáfora pura identificativa",
      "Símil explícito",
      "Sinestesia"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },

  # --- 8. Literatura y Cultura literaria (31 questions: es_1470 to es_1500) ---
  {
    "id": "es_1470",
    "question": "¿Quién fue el gran humanista e ilustrado español del siglo XVIII autor de «El teatro crítico universal» que combatió las supersticiones?",
    "options": [
      "Benito Jerónimo Feijoo",
      "Gaspar Melchor de Jovellanos",
      "José Cadalso"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1471",
    "question": "¿Cuál es la famosa novela de Carmen Laforet con la que obtuvo el Premio Nadal en su primera edición (1944) retratando la desolación de posguerra en Barcelona?",
    "options": [
      "Nada",
      "La isla y los demonios",
      "La mujer nueva"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1472",
    "question": "¿Qué escritora española fue miembro de la Real Academia Española y es autora de novelas inolvidables como «Primera memoria» y «Olvidado rey Gudú»?",
    "options": [
      "Ana María Matute",
      "Carmen Martín Gaite",
      "Rosa Chacel"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1473",
    "question": "¿Qué escritor guatemalteco recibió el Premio Nobel de Literatura en 1967 por su célebre novela sobre la dictadura «El señor Presidente»?",
    "options": [
      "Miguel Ángel Asturias",
      "Augusto Monterroso",
      "Enrique Gómez Carrillo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1474",
    "question": "¿Cuál es la monumental novela del paraguayo Augusto Roa Bastos construida a partir de la figura histórica del dictador Gaspar Rodríguez de Francia?",
    "options": [
      "Yo el Supremo",
      "Hijo de hombre",
      "El fiscal"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1475",
    "question": "¿Qué célebre microcuento de Augusto Monterroso es considerado uno de los más breves y famosos de la literatura en español («Cuando despertó, el dinosaurio todavía estaba allí»)?",
    "options": [
      "El dinosaurio",
      "La oveja negra",
      "Movimiento perpetuo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1476",
    "question": "¿Quién escribió el conmovedor libro epistolar satírico «Cartas marruecas» y los poemas «Noches lúgubres» en el siglo XVIII?",
    "options": [
      "José Cadalso",
      "Tomás de Iriarte",
      "Félix María Samaniego"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1477",
    "question": "¿Qué dos fabulistas ilustrados españoles del siglo XVIII destacaron por sus fábulas morales y literarias en verso?",
    "options": [
      "Tomás de Iriarte y Félix María Samaniego",
      "Moratín y Jovellanos",
      "Feijoo y Cadalso"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1478",
    "question": "¿Qué eminente jurista y político ilustrado español escribió el «Informe sobre la ley agraria» y «Memoria para el arreglo de la policía de espectáculos»?",
    "options": [
      "Gaspar Melchor de Jovellanos",
      "Conde de Floridablanca",
      "Conde de Aranda"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1479",
    "question": "¿Quién fue el autor de la célebre obra barroca «El Criticón» (1651-1657), cumbre de la novela alegórica y filosófica española?",
    "options": [
      "Baltasar Gracián",
      "Francisco de Quevedo",
      "Diego de Saavedra Fajardo"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1480",
    "question": "¿Qué obra de aforismos morales y prudencia política escribió Baltasar Gracián con el subtítulo «o arte de prudencia»?",
    "options": [
      "Oráculo manual y arte de prudencia",
      "El héroe",
      "El discreto"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1481",
    "question": "¿Qué célebre conquistador español escribió las apasionadas «Cartas de relación» dirigidas al emperador Carlos V narrando la conquista de México?",
    "options": [
      "Hernán Cortés",
      "Bernal Díaz del Castillo",
      "Francisco Vázquez de Coronado"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1482",
    "question": "¿Quién fue el soldado cronista que escribió la fundamental y vívida «Historia verdadera de la conquista de la Nueva España»?",
    "options": [
      "Bernal Díaz del Castillo",
      "Gonzalo Fernández de Oviedo",
      "Fray Bernardino de Sahagún"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1483",
    "question": "¿Qué fraile dominico español defendió apasionadamente los derechos de los pueblos indígenas americanos en su «Brevísima relación de la destrucción de las Indias» (1552)?",
    "options": [
      "Fray Bartolomé de las Casas",
      "Fray Toribio de Benavente «Motolinía»",
      "Francisco de Vitoria"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1484",
    "question": "¿Quién fue el gran teólogo y jurista de la Escuela de Salamanca considerado padre del derecho internacional moderno por sus «Relectiones»?",
    "options": [
      "Francisco de Vitoria",
      "Domingo de Soto",
      "Francisco Suárez"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1485",
    "question": "¿Cuál es la famosa novela modernista del escritor hispanomexicano Enrique Larreta sobre la España imperial de Felipe II?",
    "options": [
      "La gloria de don Ramiro",
      "Zogoibi",
      "Santa Teresa"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1486",
    "question": "¿Qué célebre poeta santanderino de la Generación del 27 compuso obras vanguardistas como «Imagen» y poemas tradicionales en «Versos humanos»?",
    "options": [
      "Gerardo Diego",
      "Emilio Prados",
      "Manuel Altolaguirre"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1487",
    "question": "¿Quién fue el gran poeta malagueño de la Generación del 27 que dirigió la imprenta Sur y escribió «Las islas invitadas»?",
    "options": [
      "Manuel Altolaguirre",
      "Emilio Prados",
      "José Moreno Villa"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1488",
    "question": "¿Cuál es la famosa novela de la escritora española Carmen Martín Gaite con la que ganó el Premio Nacional de Literatura en 1978?",
    "options": [
      "El cuarto de atrás",
      "Entre visillos",
      "Retahílas"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1489",
    "question": "¿Quién escribió la célebre comedia costumbrista madrileña «La verbena de la Paloma» con música de Tomás Bretón?",
    "options": [
      "Ricardo de la Vega",
      "Carlos Arniches",
      "Serafín y Joaquín Álvarez Quintero"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1490",
    "question": "¿Qué dramaturgo alicantino renovó el sainete madrileño creando la comedia de «tragedia grotesca» en obras como «La señorita de Trevélez»?",
    "options": [
      "Carlos Arniches",
      "Jacinto Benavente",
      "Pedro Muñoz Seca"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1491",
    "question": "¿Quién escribió la parodia humorística teatral más representada del teatro español en verso: «La venganza de Don Mendo»?",
    "options": [
      "Pedro Muñoz Seca",
      "Enrique Jardiel Poncela",
      "Miguel Mihura"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1492",
    "question": "¿Cuál es la comedia teatral cumbre de Miguel Mihura estrenada en 1952 que inauguró el teatro del absurdo en España?",
    "options": [
      "Tres sombreros de copa",
      "Maribel y la extraña familia",
      "Ninette y un señor de Murcia"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1493",
    "question": "¿Quién escribió las innovadoras comedias humorísticas del absurdo español como «Eloísa está debajo de un almendro» y «Cuatro corazones con freno y marcha atrás»?",
    "options": [
      "Enrique Jardiel Poncela",
      "Antonio Buero Vallejo",
      "Alfonso Sastre"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1494",
    "question": "¿Cuál es el drama fundacional de Antonio Buero Vallejo con el que ganó el Premio Lope de Vega en 1949 sobre la frustración de tres generaciones en una escalera de vecindad?",
    "options": [
      "Historia de una escalera",
      "El tragaluz",
      "En la ardiente oscuridad"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1495",
    "question": "¿Qué dramaturgo español de teatro social y comprometido de posguerra escribió «Escuadra hacia la muerte» (1953)?",
    "options": [
      "Alfonso Sastre",
      "Lauro Olmo",
      "José Martín Recuerda"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1496",
    "question": "¿Qué escritor barcelonés de la Generación de los 50 retrató con mordacidad a la burguesía catalana en «Últimas tardes con Teresa»?",
    "options": [
      "Juan Marsé",
      "Juan Goytisolo",
      "Eduardo Mendoza"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1497",
    "question": "¿Cuál es la célebre novela histórica y detectivesca de Eduardo Mendoza ambientada en la Barcelona de principios del siglo XX publicada en 1975?",
    "options": [
      "La verdad sobre el caso Savolta",
      "La ciudad de los prodigios",
      "El misterio de la cripta embrujada"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1498",
    "question": "¿Quién es el autor de las novelas de espionaje y memoria contemporánea «Corazón tan blanco» y «Mañana en la batalla piensa en mí»?",
    "options": [
      "Javier Marías",
      "Arturo Pérez-Reverte",
      "Javier Cercas"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1499",
    "question": "¿Qué escritor español es el creador de la famosa saga de novelas de aventuras históricas protagonizadas por el capitán Diego Alatriste?",
    "options": [
      "Arturo Pérez-Reverte",
      "Ildefonso Falcones",
      "Santiago Posteguillo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1500",
    "question": "¿Cuál es la novela de no ficción de Javier Cercas que investiga el intento de golpe de Estado del 23 de febrero de 1981 en España?",
    "options": [
      "Anatomía de un instante",
      "Soldados de Salamina",
      "El monarca de las sombras"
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

    print(f"Batch 06 appended successfully! Total in spanish.json: {len(data)}")

if __name__ == "__main__":
    main()
