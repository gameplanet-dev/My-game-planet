# -*- coding: utf-8 -*-
"""
Script to append Spanish Batch 04 (es_0751 to es_1000 - 250 questions)
Distribution:
1. Habilidades de comunicación: 31 questions (es_0751 to es_0781)
2. Modismos y Proverbios: 31 questions (es_0782 to es_0812)
3. Gramática y Sintaxis: 31 questions (es_0813 to es_0843)
4. Ortografía y Acentuación: 31 questions (es_0844 to es_0874)
5. Dificultades y Trampas del idioma: 31 questions (es_0875 to es_0905)
6. Vocabulario y Registros de la lengua: 31 questions (es_0906 to es_0936)
7. Figuras retóricas y Estilística: 32 questions (es_0937 to es_0968)
8. Literatura y Cultura literaria: 32 questions (es_0969 to es_1000)
Total: 250 questions.
Cumulative total after this batch: exactly 1,000 questions (125 in each category!).
"""

import json

new_questions = [
  # --- 1. Habilidades de comunicación (31 questions: es_0751 to es_0781) ---
  {
    "id": "es_0751",
    "question": "En la técnica de mediación de conflictos, ¿qué significa «reformular un ataque verbal»?",
    "options": [
      "Responder con ironía aún más punzante para neutralizar al agresor",
      "Traducir las quejas hostiles en necesidades, preocupaciones o intereses concretos y legítimos",
      "Expulsar a ambas partes de la sala hasta que firmen un perdón mutuo"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0752",
    "question": "¿Cuál es la principal ventaja de utilizar el «feedforward» en lugar del tradicional «feedback»?",
    "options": [
      "Focalizarse en recomendaciones prácticas para el futuro en vez de estancarse en reproches sobre errores pasados",
      "Calcular deducciones salariales automáticas según el número de fallos",
      "Evitar cualquier conversación sobre el desempeño laboral"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0753",
    "question": "¿Qué efecto comunicativo produce el «espejo» o 'mirroring' sutil en una reunión presencial?",
    "options": [
      "Obligar al otro a mirarse en un espejo de bolsillo para corregir su postura",
      "Crear una sensación involuntaria de afinidad, sincronía y conexión empática",
      "Demostrar desinterés absoluto repitiendo mecánicamente cada palabra"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0754",
    "question": "En una presentación profesional con diapositivas, ¿cuál es una regla recomendada de diseño visual?",
    "options": [
      "Llenar cada lámina con textos extensos de letra minúscula",
      "Usar fondos multicolores parpadeantes para evitar la monotonía",
      "Mantener la simplicidad visual, emplear poco texto y apoyar las ideas en datos e imágenes claras"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0755",
    "question": "¿Qué caracteriza a un «comunicador pasivo-agresivo»?",
    "options": [
      "Expresa su disconformidad de forma indirecta mediante sarcasmos, dilaciones o silencios hostiles",
      "Manifiesta sus desacuerdos de forma abierta, enérgica y directa",
      "Acepta con alegría cualquier propuesta sin albergar rencor"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0756",
    "question": "En negociación salarial o comercial, ¿qué describe el «efecto anclaje» (anchoring)?",
    "options": [
      "La tendencia a postergar la firma del contrato durante varios meses",
      "La fuerte influencia desproporcionada que ejerce la primera cifra o propuesta planteada en la mesa",
      "La obligación de celebrar reuniones en puertos marítimos neutrales"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0757",
    "question": "¿Cuál es la recomendación de oro para corregir el error de un subordinado en un entorno laboral?",
    "options": [
      "Elogiar en privado y corregir en público ante todos los compañeros",
      "Publicar el error en el tablón general de avisos de la empresa",
      "Corregir en privado con tono constructivo y reconocer los logros públicamente"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0758",
    "question": "¿Qué describe el concepto de «ruido semántico» en la teoría de la comunicación?",
    "options": [
      "Obstáculos en la comprensión derivados de interpretaciones distintas o desconocimiento de los términos empleados",
      "Zumbidos molestos en los altavoces durante una conferencia",
      "Sonidos mecánicos producidos por el tráfico exterior"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0759",
    "question": "¿Cuál es el objetivo principal del «storytelling» aplicado a la comunicación empresarial?",
    "options": [
      "Contar fábulas infantiles para entretener a la junta directiva",
      "Conectar emocionalmente con la audiencia transmitiendo valores y propósitos a través de un relato inspirador",
      "Ocultar los balances contables con narraciones de ficción"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0760",
    "question": "En comunicación digital, ¿qué significa escribir un correo electrónico íntegramente en MAYÚSCULAS?",
    "options": [
      "Que el remitente tiene una vista excelente",
      "Que el mensaje tiene carácter confidencial y secreto",
      "Equivale en la netiqueta a estar gritando o hablando con enfado y agresividad"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0761",
    "question": "¿Qué técnica oratoria consiste en modular la velocidad y el volumen de la voz para mantener atento al público?",
    "options": [
      "Variación prosódica e inflexión tonal",
      "Lectura monotónica continua",
      "Ventriloquia escénica"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0762",
    "question": "¿Qué peligro entraña la llamada «trampa de la generalización» en una discusión de pareja o equipo («tú nunca me ayudas» / «siempre haces lo mismo»)?",
    "options": [
      "Aumenta la objetividad del diálogo y facilita acuerdos matemáticos",
      "Provoca una reacción inmediata de defensa y bloqueo al resultar manifiestamente injusta y exagerada",
      "Ayuda a resolver el desacuerdo en menos de un minuto"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0763",
    "question": "¿Cuál es el propósito fundamental de una «llamada a la acción» (call to action) al final de un discurso persuasivo?",
    "options": [
      "Pedir a los oyentes que permanezcan sentados en silencio durante diez minutos",
      "Solicitar aplausos obligatorios mediante carteles luminosos",
      "Indicar con total claridad qué paso específico o decisión se espera que adopte la audiencia tras escuchar el mensaje"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0764",
    "question": "En el marco de la inteligencia emocional de Daniel Goleman, ¿qué es la empatía cognitiva?",
    "options": [
      "La capacidad de comprender racionalmente el punto de vista y el mapa mental de otra persona",
      "Llorar intensamente cada vez que alguien cuenta una pena",
      "Memorizar los nombres y fechas de nacimiento de todos los conocidos"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0765",
    "question": "¿Qué postura corporal transmite mayor apertura y receptividad en una conversación cara a cara?",
    "options": [
      "Brazos cruzados a la altura del pecho y mirada dirigida a los zapatos",
      "Cuerpo erguido y orientado hacia el interlocutor, brazos relajados y contacto visual sereno",
      "Espalda vuelta hacia el interlocutor consultando la pantalla del teléfono"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0766",
    "question": "¿Cuál es la función del «banco de niebla» como técnica de asertividad ante una crítica malintencionada?",
    "options": [
      "Insultar inmediatamente al crítico para intimidarlo",
      "Simular un desmayo físico para evadir la conversación",
      "Dar parte de la razón en lo que pueda haber de cierto sin ceder en la postura esencial ni contraatacar"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0767",
    "question": "¿Qué representa el «canal» en el modelo clásico de la teoría de la comunicación humana?",
    "options": [
      "El soporte o medio físico por el cual viaja y se transmite la señal o mensaje (aire, cable, papel, etc.)",
      "El conjunto de reglas gramaticales compartidas por los hablantes",
      "La persona que elabora y emite el mensaje inicial"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0768",
    "question": "¿Por qué es contraproducente utilizar el teléfono móvil durante una conversación interpersonal importante?",
    "options": [
      "Porque gasta demasiada batería del terminal",
      "Porque comunica desdén, desatención y degrada la calidad del vínculo afectivo («phubbing»)",
      "Porque las ondas electromagnéticas alteran la memoria del interlocutor"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0769",
    "question": "En la resolución de conflictos interpersonales, ¿qué papel juega el «acuerdo ganar-ganar» (win-win)?",
    "options": [
      "Asegurar que una parte venza aplastantemente y la otra asuma la derrota absoluta",
      "Obligar a las dos partes a abandonar la empresa de inmediato",
      "Buscar una solución integradora donde ambas partes satisfagan sus intereses primordiales de forma mutua"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0770",
    "question": "¿Qué hábito comunicativo define a una persona que practica la «escucha asertiva»?",
    "options": [
      "Escucha con atención plena sin interrumpir prematuramente, pide aclaraciones constructivas y valida lo expresado",
      "Interrumpe a la otra persona cada diez segundos para corregir su pronunciación",
      "Asiente mecánicamente mientras piensa en sus propios problemas personales"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de communication" if False else "Habilidades de comunicación"
  },
  {
    "id": "es_0771",
    "question": "¿En qué consiste la técnica de «calibración» en comunicación no verbal?",
    "options": [
      "Medir con una cinta métrica la altura de los participantes en un debate",
      "Observar con agudeza los cambios sutiles en la respiración, tono de piel y postura del otro para interpretar su estado anímico",
      "Ajustar el volumen de los micrófonos antes del discurso"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0772",
    "question": "¿Cuál es la función del «mensaje con copia oculta» (CCO / BCC) en el correo corporativo?",
    "options": [
      "Permitir que el destinatario principal sepa quiénes leen en secreto su carta",
      "Hacer pública la dirección electrónica de cientos de clientes en internet",
      "Enviar una copia del mensaje protegiendo la privacidad de los destinatarios para que no vean las direcciones mutuas"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0773",
    "question": "¿Qué error comunicativo comete quien cae en el «sesgo de confirmación»?",
    "options": [
      "Buscar, recordar y valorar únicamente los datos que ratifican sus creencias previas, desestimando las pruebas contrarias",
      "Aceptar cualquier crítica sin contrastar las fuentes",
      "Aprender un nuevo idioma en un plazo inferior a un mes"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0774",
    "question": "En el ámbito de la oratoria, ¿qué es el «elevator pitch» o discurso de ascensor?",
    "options": [
      "Una conferencia magistral de dos horas impartida en un rascacielos",
      "Una presentación sumamente concisa, convincente e impactante de una idea o proyecto transmitida en menos de dos minutos",
      "Una queja formal dirigida a los técnicos de mantenimiento del ascensor"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0775",
    "question": "¿Qué peligro supone formular preguntas capciosas o tendenciosas durante una investigación o entrevista?",
    "options": [
      "Hacen reír espontáneamente al entrevistado",
      "Aceleran innecesariamente la velocidad de la mecanografía",
      "Condicionan o manipulan la respuesta del entrevistado dirigiéndola hacia una conclusión premeditada"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0776",
    "question": "¿Qué efecto provoca modular la voz bajando el tono y el volumen cuando la otra persona empieza a gritar?",
    "options": [
      "Favorece la desescalada emocional e invita al otro a reducir su propio volumen por reflejo mimético",
      "Obliga al otro a recurrir a un megáfono",
      "Provoca la interrupción inmediata de las telecomunicaciones"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0777",
    "question": "Al redactar un informe ejecutivo, ¿por qué es clave incluir un «resumen ejecutivo»?",
    "options": [
      "Para que el documento tenga al menos diez páginas más de grosor",
      "Para ofrecer a los líderes y tomadores de decisiones los hallazgos esenciales y recomendaciones de un solo vistazo",
      "Para ocultar los datos financieros a los inversores externos"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0778",
    "question": "¿Qué cualidad comunicativa define la «claridad conceptual»?",
    "options": [
      "Hablar con oraciones larguísimas plagadas de latinismos arcaicos",
      "Exponer las tesis en voz extremadamente alta sin admitir preguntas",
      "Explicar ideas complejas con sencillez, estructura diáfana y precisión léxica adaptada al receptor"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0779",
    "question": "¿Qué técnica discursiva consiste en relatar una experiencia personal relevante para humanizar el mensaje ante el auditorio?",
    "options": [
      "Anécdota ilustrativa",
      "Paralogismo deductivo",
      "Silogismo categórico"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0780",
    "question": "¿Qué actitud no verbal de un oyente demuestra impaciencia y deseo apremiante de marcharse?",
    "options": [
      "Mantener la cabeza inclinada con mirada receptiva",
      "Consultar el reloj de pulsera repetidamente y orientar los pies hacia la puerta de salida",
      "Tomar notas con calma en una libreta de apuntes"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Habilidades de comunicación"
  },
  {
    "id": "es_0781",
    "question": "¿Qué significa aplicar una «intención positiva» al interpretar las palabras ambiguas de un colega?",
    "options": [
      "Asumir siempre que intenta perjudicar la carrera ajena",
      "Denunciar el comentario ante el departamento de recursos humanos",
      "Presumir buena fe y buscar una interpretación constructiva antes de reaccionar a la defensiva"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Habilidades de comunicación"
  },

  # --- 2. Modismos y Proverbios (31 questions: es_0782 to es_0812) ---
  {
    "id": "es_0782",
    "question": "¿Qué significa la expresión «dar en el clavo»?",
    "options": [
      "Acertar plenamente en una conclusión, solución o respuesta",
      "Lastimarse un dedo mientras se usa un martillo",
      "Construir un mueble con piezas de madera recicladas"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0783",
    "question": "¿Qué significa la locución «poner el dedo en la llaga»?",
    "options": [
      "Curar una herida con vendas estériles y antiséptico",
      "Señalar con precisión el punto más conflictivo, delicado o doloroso de un problema",
      "Exigir una indemnización por negligencia médica"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0784",
    "question": "¿Qué indica la frase hecha «llover sobre mojado»?",
    "options": [
      "Que el sistema de regadío funciona a pleno rendimiento",
      "Que se avecinan inundaciones costeras impredecibles",
      "Que sobreviene una dificultad o disgusto que se suma a otros anteriores del mismo tipo"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0785",
    "question": "¿Qué recomienda la frase «consultar con la almohada»?",
    "options": [
      "Meditar una decisión importante durante la noche y con calma antes de actuar",
      "Cambiar la ropa de cama semanalmente por motivos higiénicos",
      "Comprar almohadas ergonómicas para evitar dolores cervicales"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0786",
    "question": "¿Qué cualidad tiene una persona que «no tiene pelos en la lengua»?",
    "options": [
      "Padece una anomalía biológica en las papilas gustativas",
      "Habla con total franqueza y sinceridad, diciendo lo que piensa sin reparos ni tapujos",
      "Tartamudea constantemente ante audiencias desconocidas"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0787",
    "question": "¿Qué significa «matar dos pájaros de un tiro»?",
    "options": [
      "Practicar el tiro al blanco en un club de campo",
      "Infringir las normas de protección de aves silvestres",
      "Resolver dos asuntos o lograr dos objetivos simultáneos con una sola acción"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0788",
    "question": "¿Qué significa «estar como pez en el agua»?",
    "options": [
      "Sentirse sumamente cómodo, desenvuelto y en su propio ambiente",
      "Tener necesidad urgente de beber agua potable",
      "Bañarse en una piscina climatizada durante el invierno"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0789",
    "question": "¿Qué pide alguien cuando exclama «¡Vayamos al grano!»?",
    "options": [
      "Iniciar la recolección del trigo en las fincas de cultivo",
      "Ir directamente a lo esencial del asunto sin perder tiempo en rodeos ni preámbulos",
      "Comprar cereales en una tienda ecológica"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0790",
    "question": "¿Qué significa la locución «hacer la vista gorda»?",
    "options": [
      "Padecer miopía o astigmatismo severo",
      "Someterse a una operación quirúrgica de cataratas",
      "Fingir deliberadamente no ver una falta o infracción ajena para no sancionarla"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0791",
    "question": "¿Qué advierte la locución bíblica «el que esté libre de pecado que tire la primera piedra»?",
    "options": [
      "Que nadie tiene la perfección moral suficiente para juzgar o condenar con soberbia a los demás",
      "Que está terminantemente prohibido arrojar escombros en la vía pública",
      "Que los geólogos son los únicos autorizados para tasar minerales"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0792",
    "question": "¿Qué censura la frase «ahogarse en un vaso de agua»?",
    "options": [
      "La mala costumbre de beber agua con demasiada rapidez",
      "Afligirse o perder la calma ante un problema insignificante y de muy fácil solución",
      "Consumir bebidas alcohólicas en exceso"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0793",
    "question": "¿Qué significa la expresión «buscarle tres pies al gato»?",
    "options": [
      "Alimentar a los felinos callejeros con comida casera",
      "Adoptar animales que sufren alguna discapacidad física",
      "Complicar innecesariamente un asunto buscando dificultades donde no las hay"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0794",
    "question": "¿Qué implica «dar la cara» en una situación comprometida?",
    "options": [
      "Afrontar con valentía las consecuencias de los propios actos y asumir la responsabilidad",
      "Presentarse a un concurso de modelaje fotográfico",
      "Saludar a los conocidos sin llevar mascarilla higiénica"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0795",
    "question": "¿Qué describe la locución «estar con el agua al cuello»?",
    "options": [
      "Nadar plácidamente en las aguas termales de un balneario",
      "Encontrarse en una situación de angustia extrema, generalmente asfixiado por deudas o graves problemas",
      "Protegerse del frío con una bufanda de lana gruesa"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0796",
    "question": "¿Qué significa «hacer de tripas corazón»?",
    "options": [
      "Comer platos tradicionales a base de casquería vacuna",
      "Sufrir una intervención coronaria con trasplante de órganos",
      "Sobreponerse al miedo, la repugnancia o el dolor para afrontar una situación desagradable o difícil"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0797",
    "question": "¿Qué significa la frase popular «pagar el pato»?",
    "options": [
      "Padecer un castigo o culpa por una falta cometida por otra persona o por el grupo",
      "Comprar aves de granja para preparar un banquete festivo",
      "Pagar religiosamente la entrada a un parque zoológico"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0798",
    "question": "¿En qué circunstancias se emplea la réplica «¡A otro perro con ese hueso!»?",
    "options": [
      "Para invitar a una mascota a comer en el jardín trasero",
      "Para rechazar un engaño, mentira o propuesta falsa manifestando que no se la creen",
      "Para comprar pienso económico en una veterinaria"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0799",
    "question": "¿Qué consuelo irónico encierra el proverbio «Hierba mala nunca muere»?",
    "options": [
      "Las especies botánicas silvestres son resistentes a las heladas",
      "La agricultura ecológica prescinde de herbicidas químicos",
      "Las personas dañinas, molestas o de mala conducta parecen conservar siempre la salud o librarse de la ruina"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0800",
    "question": "¿Qué aconseja el adagio «A palabras necias, oídos sordos»?",
    "options": [
      "No prestar atención ni dejarse alterar por comentarios absurdos, ignorantes o malintencionados",
      "Acudir con regularidad al otorrinolaringólogo para revisiones auditivas",
      "Hablar siempre en voz baja para no molestar a los vecinos"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0801",
    "question": "¿Qué esperanza infunde el refrán «No hay mal que dure cien años»?",
    "options": [
      "Los contratos de alquiler deben renovarse cada siglo",
      "Las adversidades, pesares y desgracias terminan por pasar con el tiempo",
      "Los seres humanos no alcanzan nunca el siglo de existencia"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0802",
    "question": "¿Qué transmite la sentencia «Quien ríe el último, ríe mejor»?",
    "options": [
      "Que es de mala educación reírse al comienzo de una conferencia",
      "Que los comediantes novatos deben actuar al final del espectáculo",
      "Que el verdadero triunfo es el definitivo y no conviene cantar victoria antes de tiempo"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0803",
    "question": "¿Qué enseña el refrán «Más vale pájaro en mano que ciento volando»?",
    "options": [
      "Es más prudente asegurarse una ganancia modesta y cierta que arriesgarla por promesas mayores pero dudosas",
      "La cetrería medieval requería capturar aves de gran tamaño",
      "Las jaulas de madera protegen a las aves cantoras"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0804",
    "question": "¿Qué advierte la frase tradicional «Por la boca muere el pez»?",
    "options": [
      "Los peces deben alimentarse solo con algas marinas naturales",
      "La imprudencia de hablar en exceso o revelar secretos suele acarrear la propia ruina o perjuicio",
      "Los anzuelos metálicos deben estar estrictamente reglamentados"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0805",
    "question": "¿Qué postula el dicho «Dime con quién andas y te diré quién eres»?",
    "options": [
      "Los atletas de marcha atlética deben federarse anualmente",
      "Las amistades influyen decisivamente en los hábitos de ejercicio diario",
      "Las compañías y amistades de una persona permiten deducir sus costumbres, gustos y principios morales"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0806",
    "question": "¿Qué enseña el refrán «Gato escaldado del agua fría huye»?",
    "options": [
      "Quien ha sufrido un daño o experiencia traumática desconfía después incluso de lo que parece inofensivo",
      "Los felinos domésticos detestan el agua fría durante el verano",
      "Las quemaduras en animales deben tratarse con compresas tibias"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0807",
    "question": "¿Qué crítica formula el refrán «Mucho ruido y pocas nueces»?",
    "options": [
      "La ineficacia de las máquinas recolectoras de frutos secos",
      "El exceso de ostentación, alboroto o promesas cuando la realidad o el resultado es insignificante",
      "La contaminación acústica en los polígonos industriales"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0808",
    "question": "¿Qué resalta el aforismo «Del dicho al hecho hay un gran trecho»?",
    "options": [
      "La distancia geométrica entre dos ciudades castellanas",
      "La facilidad para caminar trayectos largos en primavera",
      "La gran distancia y dificultad que media entre lo que se promete verbalmente y lo que verdaderamente se ejecuta"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0809",
    "question": "¿Qué premio promete la sabiduría popular en «A quien madruga, Dios le ayuda»?",
    "options": [
      "El éxito, la prosperidad y el buen resultado son fruto del empeño, la diligencia y el inicio temprano del trabajo",
      "Los agricultores deben despertar obligatoriamente al alba",
      "Las iglesias abren sus puertas antes de la salida del sol"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0810",
    "question": "¿Qué recomienda el refrán «A falta de pan, buenas son tortas»?",
    "options": [
      "El consumo de bollería industrial en sustitución del pan blanco",
      "Conformarse de buen grado con una alternativa inferior o sustituto cuando falta lo que se deseaba",
      "Aprender el oficio de la panadería artesanal"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0811",
    "question": "¿Qué enseña el dicho «Perro que ladra no muerde»?",
    "options": [
      "Las razas caninas de guardia deben recibir adiestramiento profesional",
      "Los ladridos nocturnos son síntoma de afecciones respiratorias",
      "Quienes profieren amenazas ruidosas y ostensibles rara vez se atreven a llevarlas a cabo"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Modismos y Proverbios"
  },
  {
    "id": "es_0812",
    "question": "¿Qué significa la locución «hacer de su capa un sayo»?",
    "options": [
      "Actuar libremente según el propio capricho y criterio sin atender a consejos ni rendir cuentas a nadie",
      "Aprender a confeccionar prendas de vestir con retales de lana",
      "Donar ropa vieja a instituciones benéficas de la parroquia"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Modismos y Proverbios"
  },

  # --- 3. Gramática y Sintaxis (31 questions: es_0813 to es_0843) ---
  {
    "id": "es_0813",
    "question": "En la consecutio temporum, si el verbo principal está en pasado («Esperaba que...»), ¿qué tiempo exige la subordinada en subjuntivo?",
    "options": [
      "Pretérito imperfecto de subjuntivo («...vinieras / vinieses»)",
      "Presente de subjuntivo («...vengas»)",
      "Futuro de subjuntivo («...vinieres»)"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0814",
    "question": "¿Qué matiz semántico expresa el condicional en la oración: «¿Podrías pasarme la sal, por favor?»?",
    "options": [
      "Obligación jurídica ineludible",
      "Cortesía y atenuación pragmática del mandato",
      "Conjetura sobre un hecho del pasado remoto"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0815",
    "question": "¿Qué diferencia existe entre «un hombre pobre» y «un pobre hombre»?",
    "options": [
      "No existe ninguna diferencia semántica en absoluto",
      "«Hombre pobre» significa desdichado; «pobre hombre» significa millonario",
      "«Hombre pobre» indica carencia de dinero (pospuesto); «pobre hombre» expresa conmiseración, desdicha o insignificancia (antepuesto)"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0816",
    "question": "¿Cuál de los siguientes verbos de cambio expresa una transformación involuntaria y negativa en el estado físico o de ánimo (como «se quedó ciego» o «se quedó atónito»)?",
    "options": [
      "Quedarse",
      "Hacerse",
      "Volverse"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0817",
    "question": "¿Cuál de las siguientes oraciones contiene un dativo ético o de interés que refuerza la afectividad («se me cayó la taza»)?",
    "options": [
      "El camarero recogió los platos sucios de la mesa",
      "Se me rompieron las gafas favoritas al tropezar",
      "Escribí una carta formal para el director general"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0818",
    "question": "¿Cuál de los siguientes verbos es pronominal inherente (carece de forma no pronominal en español)?",
    "options": [
      "Lavar",
      "Poner",
      "Arrepentirse"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0819",
    "question": "En la frase «Juan y María se miraron tiernamente», ¿qué valor gramatical tiene el pronombre «se»?",
    "options": [
      "Recíproco (acción mutua compartida entre los dos sujetos)",
      "Pasivo reflejo",
      "Impersonal"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0820",
    "question": "¿Cuál de las siguientes locuciones conjuntivas exige obligatoriamente el uso del modo subjuntivo?",
    "options": [
      "Porque",
      "A fin de que",
      "Ya que"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0821",
    "question": "¿Cuál de las siguientes oraciones presenta una proposición subordinada adverbial temporal?",
    "options": [
      "Lo hizo para que todos lo felicitaran",
      "Comió tanto que no pudo levantarse del sofá",
      "Apenas amaneció, los pescadores salieron al mar"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0822",
    "question": "¿Cuál de los siguientes pares ilustra un cambio semántico entre la anteposición y posposición del adjetivo?",
    "options": [
      "Un gran amigo (leal, noble) vs. Un amigo grande (de estatura física elevada)",
      "Un coche rojo vs. Un rojo coche (significan cosas radicalmente distintas)",
      "El dulce pastel vs. El pastel dulce (cambia el precio del pastel)"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0823",
    "question": "¿Qué función sintáctica desempeña el segmento entre corchetes en «La asamblea consideró [inadecuada] la propuesta»?",
    "options": [
      "Complemento circunstancial de modo",
      "Complemento predicativo del complemento directo",
      "Atributo de una oración copulativa simple"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0824",
    "question": "En la frase «Llueve intensamente en la sierra», ¿qué tipo de predicado y oración tenemos?",
    "options": [
      "Oración pasiva con agente omitido",
      "Oración reflexiva con sujeto elíptico",
      "Oración impersonal unipersonal de fenómeno meteorológico (sin sujeto)"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0825",
    "question": "¿Cuál es la forma del participio activo o de presente que pervive como adjetivo o sustantivo para el verbo «cantar»?",
    "options": [
      "Cantante",
      "Cantado",
      "Cantando"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0826",
    "question": "¿Qué valor aspectual aporta la perífrasis «estar por + infinitivo» en «El tren está por salir»?",
    "options": [
      "Acción totalmente concluida",
      "Inminencia de la acción (a punto de realizarse)",
      "Acción habitual repetida en el pasado"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0827",
    "question": "¿Cuál de los siguientes adjetivos presenta forma comparativa sintética heredada del latín?",
    "options": [
      "Más bueno",
      "Más claro",
      "Mejor"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0828",
    "question": "¿Cuál de las siguientes formas verbales corresponde al condicional compuesto de indicativo?",
    "options": [
      "Habría cantado",
      "Hubiera cantado",
      "Haya cantado"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0829",
    "question": "¿Qué función desempeña «que» en la frase «El libro que compraste ayer es interesantísimo»?",
    "options": [
      "Conjunción completiva que introduce sujeto",
      "Pronombre relativo que introduce proposición subordinada adjetiva",
      "Adverbio modal enfático"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0830",
    "question": "En la frase «Se premió a los mejores científicos del país», ¿por qué es una oración impersonal y no pasiva refleja?",
    "options": [
      "Porque el verbo está en pasado",
      "Porque 'los mejores científicos' es un pronombre personal",
      "Porque lleva la preposición 'a' delante del complemento directo de persona animada, impidiendo que funcione como sujeto paciente"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0831",
    "question": "¿Cuál de las siguientes oraciones utiliza correctamente el verbo «haber» de forma impersonal en tiempo compuesto?",
    "options": [
      "Ha habido varios incidentes en la manifestación",
      "Han habido varios incidentes en la manifestación",
      "Habían habido varios incidentes en la manifestación"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0832",
    "question": "¿Cuál de los siguientes verbos exige un complemento de régimen preposicional con «a»?",
    "options": [
      "Carecer",
      "Aspirar (en sentido de pretender un cargo)",
      "Depender"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0833",
    "question": "¿Qué valor temporal tiene el pretérito imperfecto en la frase de cortesía: «Quería pedirle un favor»?",
    "options": [
      "Pasado remoto ya olvidado",
      "Futuro hipotético condicionado",
      "Presente atenuado por cortesía para no sonar imperativo"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0834",
    "question": "¿Cuál es la función del término subrayado en «Los excursionistas llegaron [cansados] al campamento»?",
    "options": [
      "Complemento predicativo del sujeto (concuerda en género y número con 'los excursionistas')",
      "Complemento circunstancial de modo invariable",
      "Atributo copulativo estricto"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0835",
    "question": "¿Cuál de las siguientes formas de imperativo para «hacer» con el pronombre enclítico «lo» es la correcta?",
    "options": [
      "Hacelo (en norma de tuteo peninsular estándar)",
      "Hazlo (en norma general de tuteo)",
      "Házelo"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0836",
    "question": "¿Qué clase de palabra es «bastante» en «Ellos estudiaron bastante para la prueba»?",
    "options": [
      "Determinante indefinido",
      "Pronombre personal átono",
      "Adverbio de cantidad que modifica al verbo 'estudiaron'"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0837",
    "question": "¿Cuál es el superlativo absoluto culto irregular del adjetivo «pobre»?",
    "options": [
      "Paupérrimo (junto al regular 'pobrísimo')",
      "Pobretón",
      "Misérrimo"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0838",
    "question": "¿Qué tipo de subordinada introduce «donde» en «Iré donde tú me indiques»?",
    "options": [
      "Subordinada sustantiva de objeto indirecto",
      "Subordinada adverbial de lugar",
      "Subordinada consecutiva de intensidad"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0839",
    "question": "¿Cuál es la forma del gerundio para el verbo irregular «ir»?",
    "options": [
      "Yendo",
      "Iendo",
      "Llendo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0840",
    "question": "¿Cuál es la función del artículo «el» ante el sustantivo femenino «agua» en «el agua fría»?",
    "options": [
      "Convertir la palabra 'agua' en sustantivo masculino de forma permanente",
      "Evitar la cacofonía por encuentro de dos vocales 'a' tónicas sucesivas («elisión fonética preventiva»)",
      "Indicar que el agua procede de un río caudaloso"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0841",
    "question": "En la frase «Se arrepintió de sus palabras», ¿qué función cumple «de sus palabras»?",
    "options": [
      "Complemento directo",
      "Complemento circunstancial de causa",
      "Complemento de régimen preposicional (suplemento)"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0842",
    "question": "¿Cuál de las siguientes oraciones utiliza una perífrasis de obligación personal?",
    "options": [
      "Tienes que presentar el pasaporte en la aduana",
      "Suele pasear por el parque cada atardecer",
      "Acaba de salir el vuelo hacia Buenos Aires"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },
  {
    "id": "es_0843",
    "question": "¿Cuál es el plural del pronombre posesivo «cuyo» en concordancia femenina plural?",
    "options": [
      "Cuyos",
      "Cuyas",
      "Cuyases"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Gramática y Sintaxis"
  },

  # --- 4. Ortografía y Acentuación (31 questions: es_0844 to es_0874) ---
  {
    "id": "es_0844",
    "question": "¿Por qué lleva tilde la palabra compuesta «balompié»?",
    "options": [
      "Porque es una palabra esdrújula",
      "Porque los términos deportivos siempre se acentúan gráficamente",
      "Porque al fundirse en una sola palabra es aguda terminada en vocal y sigue las reglas generales de acentuación"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0845",
    "question": "¿En cuál de las siguientes oraciones «cómo» lleva tilde por tener valor interrogativo indirecto?",
    "options": [
      "No me explicó cómo logró resolver el enigma matemático",
      "Hice la receta como me enseñó mi abuela",
      "Es tan alto como su hermano mayor"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0846",
    "question": "¿Cuál es la adaptación ortográfica correcta al español del término en inglés 'sweater'?",
    "options": [
      "Sueter",
      "Suéter (con tilde por ser llana terminada en consonante distinta de -n o -s)",
      "Suéttir"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0847",
    "question": "¿Por qué se escribe «cobre e hierro» en vez de «*cobre y hierro»... o es al revés?",
    "options": [
      "Se escribe «cobre e hierro» porque 'hierro' empieza por hache",
      "Se escribe siempre con 'e' ante cualquier letra hache",
      "La regla dicta escribir «cobre y hierro» porque la 'y' se mantiene ante el diptongo /ie/ ('hierro')"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0848",
    "question": "¿En cuál de los siguientes casos la conjunción disyuntiva «o» debe transformarse en «u»?",
    "options": [
      "Uno u otro (ante palabra que comienza por el sonido /o/: 'otro')",
      "Plata u oro (ante cualquier metal precioso)",
      "Entrar o salir (ante verbos en infinitivo)"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0849",
    "question": "¿Cuál de las siguientes palabras se escribe con «x» y no con «s»?",
    "options": [
      "Espontáneo",
      "Explicación",
      "Estricto"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0850",
    "question": "¿Cuál de los siguientes términos está correctamente acentuado con tilde diacrítica en «más»?",
    "options": [
      "Quiero mas café",
      "El mas veloz de todos",
      "Ella necesita más tiempo para completar la investigación"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0851",
    "question": "¿Cuál es la grafía correcta para el sustantivo que alude al vehículo espacial impulsado por motor a reacción?",
    "options": [
      "Cohete",
      "Cohéte",
      "Coete"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0852",
    "question": "¿En qué caso se debe colocar punto ortográfico en relación con las comillas de cierre de una cita?",
    "options": [
      "El punto va siempre dentro de las comillas, al estilo tipográfico anglosajón",
      "El punto va siempre después de las comillas de cierre en la norma hispánica («...cierre». )",
      "No se coloca nunca punto si hay comillas al final"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0853",
    "question": "¿Cuál de las siguientes palabras contiene un hiato acentual que obliga a colocar tilde?",
    "options": [
      "Reina",
      "Pausa",
      "Baúl"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0854",
    "question": "¿Cuál es la grafía correcta del sustantivo que nombra al parásito que chupa sangre en animales o personas?",
    "options": [
      "Garrapata",
      "Garapata",
      "Garrahapata"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0855",
    "question": "¿Cuál de las siguientes formas es la correcta para escribir la cifra de un número ordinal correspondiente al 20.º?",
    "options": [
      "Vigésimo (sin tilde)",
      "Vigésimo (esdrújula con tilde en la 'e')",
      "Vigesímo"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0856",
    "question": "¿Cuál de los siguientes términos está correctamente escrito según las normas ortográficas?",
    "options": [
      "Inalcanzable",
      "Inalcansable",
      "Inalcanzavle"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0857",
    "question": "¿Por qué no lleva tilde la palabra «cruasán» cuando se adapta al español?",
    "options": [
      "No lleva tilde nunca por ser voz francesa",
      "Sí lleva tilde obligatoria: «cruasán» (palabra aguda terminada en -n)",
      "Lleva tilde en la 'u'"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0858",
    "question": "¿Cuál es la grafía correcta para la especialidad médica dedicada a las enfermedades de los niños?",
    "options": [
      "Pediatría",
      "Pediatria",
      "Pedyatría"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0859",
    "question": "¿En cuál de las siguientes expresiones los dos puntos están utilizados correctamente?",
    "options": [
      "Compró en el mercado: frutas, verduras y pan fresco",
      "Los colores primarios son: rojo, azul y amarillo (tras verbo copulativo directo)",
      "Estimado señor Gómez:\nLe escribo para informarle sobre el estado de su solicitud."
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0860",
    "question": "¿Cuál de las siguientes palabras compuestas conserva la tilde del primer elemento porque está unida por guion?",
    "options": [
      "Teórico-práctico",
      "Teoricopráctico",
      "Teoricopractico"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0861",
    "question": "¿Cuál de las siguientes palabras terminadas en vocal acentuada es un término llano con tilde?",
    "options": [
      "Sofá",
      "Árbol",
      "Menú"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0862",
    "question": "¿Cuál de las siguientes formas es correcta para la conjunción condicional?",
    "options": [
      "Sí vienes, te espero",
      "Si vienes, te invito a cenar (sin tilde)",
      "Sí, vienes te invito"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0863",
    "question": "¿Cuál es la forma correcta para la palabra que designa el juego de raqueta en pista cerrada adaptado del inglés 'paddle'?",
    "options": [
      "Padel",
      "Pádel (con tilde)",
      "Padelle"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0864",
    "question": "¿Cuál de las siguientes opciones contiene un error ortográfico en el uso de la hache?",
    "options": [
      "Zanahoria",
      "Almoada (por omisión de la 'h' intermedia)",
      "Cohesión"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0865",
    "question": "¿Cómo se escribe correctamente el número ordinal correspondiente al 11.º según la RAE?",
    "options": [
      "Onceavo",
      "Undécimo o décimo primero",
      "Onceno exclusivamente"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0866",
    "question": "¿Cuál de los siguientes términos científicos de origen griego se escribe con «ps-» inicial en la norma culta recomendada?",
    "options": [
      "Psicología (aunque la variante simplificada 'sicología' también es válida)",
      "Cicología",
      "Phsicología"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0867",
    "question": "¿Cuál es la grafía correcta para el alimento lácteo fermentado?",
    "options": [
      "Yogourt",
      "Yogurt o yogur",
      "Iogurt"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0868",
    "question": "¿Cuál de las siguientes palabras lleva tilde diacrítica obligatoria para distinguirse del pronombre posesivo?",
    "options": [
      "Tu libro está en la mesa",
      "Tú tienes un talento excepcional para la pintura",
      "Tu casa es luminosa"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0869",
    "question": "¿Cuál es la ortografía correcta para el participio del verbo «rehacer»?",
    "options": [
      "Reecho",
      "Reecho con hache",
      "Rehecho"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0870",
    "question": "¿Cuál de las siguientes palabras se escribe con «v» según la regla de los adjetivos terminados en «-ívoro/-ívora»?",
    "options": [
      "Carnívoro",
      "Carníboro",
      "Carníburo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0871",
    "question": "¿En cuál de las siguientes palabras la «u» debe llevar diéresis para indicar que debe pronunciarse?",
    "options": [
      "Guerra",
      "Vergüenza",
      "Guitarra"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0872",
    "question": "¿Cuál es la regla de puntuación con los puntos suspensivos (...) al final de una enumeración?",
    "options": [
      "Se pueden combinar con 'etcétera' para mayor claridad: «..., etc.»",
      "No debe escribirse nunca 'etcétera' junto a los puntos suspensivos, pues ambos cumplen la misma función de cierre abierto",
      "Deben colocarse cuatro puntos suspensivos en lugar de tres"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0873",
    "question": "¿Cuál es la forma correcta del sustantivo que nombra la acción de infringir una norma?",
    "options": [
      "Infracción",
      "Infrazión",
      "Infrapsión"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Ortografía y Acentuación"
  },
  {
    "id": "es_0874",
    "question": "¿Por qué no lleva tilde la palabra «virrey»?",
    "options": [
      "Porque es esdrújula atípica",
      "Porque termina en el grafema 'y' consonántico a efectos de acentuación gráfica (palabra aguda terminada en consonante distinta de n o s)",
      "Porque los títulos nobiliarios reales no llevan tilde"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Ortografía y Acentuación"
  },

  # --- 5. Dificultades y Trampas del idioma (31 questions: es_0875 to es_0905) ---
  {
    "id": "es_0875",
    "question": "¿Cuál es la diferencia entre los homófonos «haber» y «a ver»?",
    "options": [
      "Son idénticos y se intercambian a voluntad del redactor",
      "«Haber» es verbo auxiliar o de existencia; «a ver» es la secuencia de preposición 'a' y verbo 'ver' (para mirar o comprobar algo)",
      "«A ver» es un sustantivo sinónimo de riqueza"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0876",
    "question": "¿En cuál de las siguientes oraciones la secuencia «a ver» está empleada correctamente?",
    "options": [
      "Tiene que a ver una explicación lógica para este problema",
      "No pudo a ver llegado tan pronto desde el aeropuerto",
      "Vamos a ver si quedan entradas disponibles en taquilla"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0877",
    "question": "¿Cuál de las siguientes opciones distingue con rigor «ahí», «hay» y «¡ay!»?",
    "options": [
      "«Ahí» es adverbio de lugar; «hay» es forma impersonal de haber; «¡ay!» es interjección de dolor o sorpresa",
      "«Ahí» es interjección; «hay» es adverbio; «¡ay!» es verbo",
      "«Hay» es adverbio de lugar en el español peninsular"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0878",
    "question": "¿Cuál es la diferencia entre «echo» (sin hache) y «hecho» (con hache)?",
    "options": [
      "«Hecho» es del verbo echar; «echo» es del verbo hacer",
      "«Echo» proviene del verbo 'echar' (tirar, expulsar); «hecho» es participio o sustantivo derivado de 'hacer'",
      "Ambas palabras significan lo mismo en la norma académica moderna"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0879",
    "question": "¿Cuál de las siguientes oraciones utiliza correctamente la forma «vaya»?",
    "options": [
      "Colocaron una vaya publicitaria en la autopista",
      "Las bayas del bosque son deliciosas pero algunas son tóxicas",
      "Espero que le vaya muy bien en su nuevo empleo"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0880",
    "question": "¿Cuál es la distinción semántica entre «rayar» y «rallar»?",
    "options": [
      "«Rayar» es trazar rayas o rayaduras; «rallar» es desmenuzar algo con un rallador (como el queso)",
      "«Rallar» es trazar líneas; «rayar» es picar cebolla",
      "Son dos formas alternativas de escribir el verbo rallar quesos"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0881",
    "question": "¿Qué diferencia existe entre «revelar» y «rebelar»?",
    "options": [
      "«Rebelar» significa manifestar un secreto; «revelar» sublevarse contra la autoridad",
      "«Revelar» (con v) es descubrir un misterio o película; «rebelar» (con b) es sublevarse u oponer resistencia a la autoridad",
      "No existe el verbo rebelar con b en español"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0882",
    "question": "¿Cuál de las siguientes frases comete un error en el uso de los partitivos y ordinales?",
    "options": [
      "El atleta celebró su décimo cuarto aniversario",
      "Quedó clasificado en la vigésima posición de la tabla",
      "El ciclista llegó en el onceavo lugar de la clasificación general (debe decirse 'undécimo')"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0883",
    "question": "¿Cuál es la concordancia de género recomendada para el numeral «veintiuno» ante un sustantivo femenino («veintiuna personas» vs «veintiún personas»)?",
    "options": [
      "La RAE recomienda la forma femenina «veintiuna personas», aunque también se admite en el habla «veintiún personas»",
      "Es obligatoria la forma masculina «veintiún personas»",
      "Debe decirse «veinte y una persona» en dos palabras"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0884",
    "question": "¿Cuál es el significado del término «insipiente» con 's' frente a «incipiente» con 'c'?",
    "options": [
      "«Incipiente» es el que carece de sabiduría; «insipiente» es lo que comienza",
      "«Insipiente» significa falto de sabiduría o ignorante; «incipiente» significa que está empezando",
      "Ambos vocablos aluden al sabor dulce de los alimentos"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0885",
    "question": "¿Qué falso amigo representa en español el término inglés «preservative»?",
    "options": [
      "En inglés suele significar 'conservante' químico para alimentos, no profiláctico de látex como en español",
      "Significa exactamente lo mismo en ambas lenguas",
      "En inglés alude a una sustancia química para pulir metales"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0886",
    "question": "¿Por qué es incorrecto decir «bajo mi punto de vista» según los puristas de la lengua culta?",
    "options": [
      "Porque 'bajo' solo puede utilizarse para altitudes físicas; se recomienda «desde mi punto de vista» o «a mi juicio»",
      "Porque exige el verbo en tiempo pretérito",
      "Porque la palabra vista no admite posesivos"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0887",
    "question": "¿Cuál de las siguientes formas es la correcta para expresar el adverbio de orden cronológico?",
    "options": [
      "En primer lugar",
      "En primer término",
      "Ambas opciones son plenamente correctas en el registro formal"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0888",
    "question": "¿Qué significa el verbo «exhumar»?",
    "options": [
      "Desenterrar un cadáver o restos humanos sepultados",
      "Quemar hojas secas en el jardín comunal",
      "Comprar una vivienda mediante hipoteca bancaria"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0889",
    "question": "¿Cuál es la diferencia entre «inerme» e «inerte»?",
    "options": [
      "«Inerme» significa dormido; «inerte» significa armado",
      "«Inerme» significa desarmado, sin defensas; «inerte» significa sin movimiento o inactivo",
      "Son sinónimos absolutos que califican a los seres inanimados"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0890",
    "question": "¿Qué error gramatical encierra la frase «Te informo que vendré mañana» según algunos gramáticos rigurosos?",
    "options": [
      "Queísmo leve, pues el verbo informar rige tradicionalmente la preposición 'de' («informar de que»), aunque hoy la RAE admite ambas construcciones",
      "Dequeísmo imperdonable",
      "Falta de concordancia temporal en el adverbio mañana"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0891",
    "question": "¿Cuál es el participio correcto del verbo «elegir»?",
    "options": [
      "Únicamente 'elegido' para las formas compuestas verbales (y 'electo' como adjetivo derivado)",
      "Electo únicamente para todos los tiempos",
      "Elejido con jota"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0892",
    "question": "¿Cuál de las siguientes formas es la correcta para indicar el desacuerdo con alguien?",
    "options": [
      "Discrepar con alguien",
      "Discrepar de alguien o de una opinión",
      "Ambas opciones son habituales, pero la norma tradicional y académica prefiere 'discrepar de'"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0893",
    "question": "¿Qué significa el cultismo «flagrante» en expresiones como «delito flagrante»?",
    "options": [
      "Que despide un perfume floral muy agradable",
      "Que se está ejecutando actualmente o es tan evidente que no admite duda ni disimulo",
      "Cometido a bordo de un barco de bandera extranjera"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0894",
    "question": "¿Qué diferencia existe entre «flagrante» y «fragante»?",
    "options": [
      "«Fragante» significa de olor dulce y aromático; «flagrante» es lo que arde o es evidente e indiscutible",
      "Son variantes dialectales de una misma palabra botánica",
      "«Flagrante» alude a perfumes caros; «fragante» a delitos judiciales"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0895",
    "question": "¿Cuál de las siguientes oraciones contiene un empleo correcto de «motu proprio»?",
    "options": [
      "Presentó su renuncia de motu proprio (con preposición indebida)",
      "Presentó su renuncia motu proprio (locución latina correcta sin preposición)",
      "Presentó su renuncia de moto propio"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0896",
    "question": "¿Cuál es el adjetivo correcto para algo 'que ocurre cada dos años'?",
    "options": [
      "Bianual (que ocurre dos veces al año)",
      "Bienal (que sucede cada dos años o dura dos años)",
      "Bimensual"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0897",
    "question": "¿Por qué es redundante la expresión «colaborar juntos»?",
    "options": [
      "Porque el prefijo «co-» de colaborar ya significa 'hacer algo conjuntamente con otros'",
      "Porque juntos solo puede aplicarse a dos personas",
      "Porque colaborar es un verbo exclusivamente individual"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0898",
    "question": "¿Cuál es el término preferido en español para el término inglés 'sponsor'?",
    "options": [
      "Patrocinador, promotor o auspiciador",
      "Esponsorizador",
      "Esponso"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0899",
    "question": "¿Qué fenómeno lingüístico se produce en «subir arriba» o «bajar abajo» en el uso cotidiano?",
    "options": [
      "Metonimia culta",
      "Pleonasmo o redundancia enfática, desaconsejada en la prosa cuidada",
      "Anacoluto poético"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0900",
    "question": "¿Cuál de las siguientes expresiones con el verbo «darse cuenta» es la correcta?",
    "options": [
      "Se dio cuenta que había olvidado las llaves",
      "Se dio cuenta de que había olvidado las llaves",
      "Se dio de cuenta que había olvidado las llaves"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0901",
    "question": "¿Cuál de los siguientes sustantivos colectivos exige verbo en singular cuando funciona como sujeto simple sin complementos plurales?",
    "options": [
      "El gentío aplaudió con entusiasmo al artista",
      "El gentío aplaudieron con entusiasmo al artista",
      "El gentío estuvieron aplaudiendo con entusiasmo"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0902",
    "question": "¿Qué error contiene la frase «A grosso modo calculo cien asistentes»?",
    "options": [
      "La locución latina es «grosso modo» sin la preposición 'a' previa",
      "Debe escribirse siempre en letras mayúsculas",
      "Calculo no lleva tilde"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0903",
    "question": "¿Cuál es la forma recomendada en español para el término en latín que significa 'por persona'?",
    "options": [
      "Per cápita",
      "Por cápita",
      "Por cabeza o per cápita"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0904",
    "question": "¿Cuál es la diferencia entre «infección» e «infestación»?",
    "options": [
      "«Infección» es invasión por microorganismos patógenos (bacterias, virus); «infestación» es invasión por parásitos visibles (piojos, insectos, roedores)",
      "Son sinónimos idénticos de la patología vegetal",
      "«Infestación» solo ocurre en el agua dulce"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Dificultades y Trampas del idioma"
  },
  {
    "id": "es_0905",
    "question": "¿Cuál de las siguientes formas es la correcta para el verbo derivado de «garantía»?",
    "options": [
      "Garantir (únicamente en ciertos países)",
      "Garantizar (forma general en todo el mundo hispánico)",
      "Ambas formas existen, pero 'garantizar' es la de conjugación completa y uso universal"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Dificultades y Trampas del idioma"
  },

  # --- 6. Vocabulario y Registros de la lengua (31 questions: es_0906 to es_0936) ---
  {
    "id": "es_0906",
    "question": "¿Qué significa el adjetivo culto «anodino»?",
    "options": [
      "Insignificante, insustancial, carente de interés o eficacia",
      "Extremadamente venenoso para las plantas",
      "Luminoso y llamativo a gran distancia"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0907",
    "question": "¿Qué describe a una persona «sibarita»?",
    "options": [
      "Originaria de los desiertos de Oriente Medio",
      "Que gusta de placeres refinados, del lujo y del buen comer",
      "Económica y austera en todos sus gastos"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0908",
    "question": "¿Qué significa la palabra «estentóreo»?",
    "options": [
      "Silencioso como el andar de un gato",
      "Falso y carente de sustento legal",
      "Dicho de una voz o sonido: extraordinariamente fuerte, ruidoso y potente"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0909",
    "question": "¿Qué designa el término «encomio»?",
    "options": [
      "Alabanza encarecida o elogio solemne de las virtudes o méritos de alguien",
      "Castigo corporal infligido públicamente",
      "Préstamo financiero con intereses usurarios"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0910",
    "question": "¿Cuál es el significado del cultismo «conspicuo»?",
    "options": [
      "Traidor y conspirador en las sombras",
      "Ilustre, visible, sobresaliente o de gran distinción y relieve",
      "Diminuto y apenas apreciable con lupa"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0911",
    "question": "¿Qué significa la voz «epítome»?",
    "options": [
      "Inscripción funeraria grabada en una lápida",
      "Canto nupcial festivo de la antigua Grecia",
      "Resumen, compendio o síntesis cabal de una obra extensa o de una cualidad"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0912",
    "question": "¿Qué es un «silogismo» en lógica y filosofía?",
    "options": [
      "Argumento deductivo formado por dos premisas y una conclusión necesaria que se deduce de ellas",
      "Una contradicción irresoluble en el cálculo integral",
      "Un poema satírico de cuatro versos asonantes"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0913",
    "question": "¿Qué significa el sustantivo «solaz»?",
    "options": [
      "Pena profunda provocada por el luto",
      "Consuelo, recreo, alivio o descanso agradable de los trabajos",
      "Lugar árido desprovisto de vegetación"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0914",
    "question": "¿Cómo se llama comúnmente en países como México, Colombia o Perú al fruto conocido como «aguacate» en España?",
    "options": [
      "Frutilla",
      "Melocotón",
      "Palta (en buena parte de Sudamérica)"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0915",
    "question": "¿Cómo se denomina al fruto conocido como «fresa» en España en países como Argentina o Chile?",
    "options": [
      "Frutilla",
      "Mora silvestre",
      "Frambuesa"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0916",
    "question": "¿Qué significa el adjetivo «estólido»?",
    "options": [
      "Firme y duro como una columna de granito",
      "Falto de razón y discurso, insensato o desprovisto de entendimiento",
      "Elegante y diestro en la danza clásica"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0917",
    "question": "¿Qué significa la palabra «axioma»?",
    "options": [
      "Proposición tan clara y evidente que no necesita demostración y sirve de base en una teoría",
      "Hipótesis preliminar que requiere confirmación empírica en laboratorio",
      "Equivocación matemática en una suma elemental"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0918",
    "question": "¿Qué describe a una persona «prolija» en el sentido positivo tradicional de la lengua?",
    "options": [
      "Descuidada y desordenada en sus pertenencias",
      "Cuidadosa, esmerada, minuciosa y detallista en sus tareas",
      "Impertinente y habladora en reuniones sociales"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0919",
    "question": "¿Qué significa el término «prurito» en sentido figurado?",
    "options": [
      "Deseo persistente y excesivo de hacer algo de la manera más perfecta posible, o escrúpulo exagerado",
      "Picor leve en la epidermis provocado por ortigas",
      "Afectación cardíaca que acelera el pulso"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0920",
    "question": "¿Qué término sustituye habitualmente al vocablo español «cerilla» en casi toda Hispanoamérica?",
    "options": [
      "Mecha química",
      "Fósforo",
      "Chispón"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0921",
    "question": "¿Cuál es el significado de «aporía» en el ámbito filosófico?",
    "options": [
      "La conclusión incuestionable de un teorema geométrico",
      "El desprecio sistemático hacia los extranjeros pobres",
      "Dificultad lógica insuperable, callejón sin salida teórico o paradoja racional"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0922",
    "question": "¿Qué significa el cultismo «inescrutable»?",
    "options": [
      "Que no se puede saber, descifrar o averiguar por ser impenetrable o misterioso",
      "Que no puede someterse a votación en una urna electoral",
      "Que carece de manchas o defectos físicos"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0923",
    "question": "¿Qué término se utiliza en el Río de la Plata y otros países americanos para el electrodoméstico llamado «nevera» o «frigorífico» en España?",
    "options": [
      "Conservadora térmica",
      "Heladera o refrigerador",
      "Enfriador mecánico"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0924",
    "question": "¿Qué significa la voz «boceto» en el ámbito de las artes plásticas?",
    "options": [
      "Marco dorado tallado en madera para un cuadro",
      "Pintura al óleo completamente barnizada y lista para la venta",
      "Esquema o dibujo preliminar que sirve de pauta para una obra definitiva"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0925",
    "question": "¿Cuál es el significado del término «displicente»?",
    "options": [
      "Que muestra desagrado, desdén, frialdad o falta de interés y amabilidad",
      "Sumiso y obediente ante sus superiores",
      "Extremadamente generoso con las limosnas"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0926",
    "question": "¿Qué significa la palabra «idiosincrasia»?",
    "options": [
      "Enfermedad infecciosa transmitida por aguas estancadas",
      "Conjunto de rasgos, temperamento y carácter distintivos y propios de un individuo o colectividad",
      "Gobierno ejercido por una dinastía de jueces militares"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0927",
    "question": "¿Qué describe a una persona «frugal»?",
    "options": [
      "Que solo consume frutas exóticas importadas",
      "Aficionada al derroche en recepciones diplomáticas",
      "Moderada, parca y sobria en el comer, beber o en su estilo de vida"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0928",
    "question": "¿Qué significa el adjetivo «veleidoso»?",
    "options": [
      "Inconstante, caprichoso, mudable o propenso a cambiar fácilmente de opinión o afecto",
      "Dotado de una velocidad extraordinaria en la carrera",
      "Que lleva velas encendidas en procesiones solemnes"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0929",
    "question": "¿Qué es un «corolario»?",
    "options": [
      "Corona de flores colocada en ceremonias cívicas",
      "Proposición que se deduce de forma casi inmediata y natural de lo que ya ha sido demostrado previamente",
      "Coro infantil que interpreta cánticos religiosos"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0930",
    "question": "¿Qué palabra define a aquello 'que es propio o natural de un determinado país o región'?",
    "options": [
      "Foráneo",
      "Exógeno",
      "Autóctono o indígena"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0931",
    "question": "¿Qué significa la locución adverbial «a pies juntillas»?",
    "options": [
      "Firmemente, con total convicción y sin albergar la menor duda",
      "Caminando de puntillas para no hacer ruido en la casa",
      "Saltando con ambos pies en una competición atlética"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0932",
    "question": "¿Cuál es el significado de «perplejo»?",
    "options": [
      "Satisfecho y alegre por un premio recibido",
      "Dudoso, incierto, confuso y asombrado ante una situación imprevista",
      "Rígido por el frío invernal"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0933",
    "question": "¿Qué significa el término «inmarcesible»?",
    "options": [
      "Que no puede navegarse durante el mes de marzo",
      "Que no tiene límites geográficos conocidos",
      "Que no se puede marchitar; que permanece fresco y lozano eternamente"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0934",
    "question": "¿Cuál es la fórmula clásica de despedida en una carta administrativa o comercial sumamente formal?",
    "options": [
      "«Sin otro particular, le saluda atentamente»",
      "«¡Nos vemos pronto, amigo!»",
      "«Bueno, chau, cuídate mucho»"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0935",
    "question": "¿Qué significa el término «falaz»?",
    "options": [
      "Relativo a las aves de caza de alta montaña",
      "Engañoso, embustero o basado en una falsedad lógica destinada a inducir a error",
      "Rápido y brillante como el relámpago"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Vocabulario y Registros de la lengua"
  },
  {
    "id": "es_0936",
    "question": "¿Qué significa el cultismo «concomitante»?",
    "options": [
      "Que se opone violentamente al orden establecido",
      "Que carece de antecedentes históricos contrastados",
      "Que acompaña a otra cosa o actúa junto a ella de manera simultánea o accesoria"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Vocabulario y Registros de la lengua"
  },

  # --- 7. Figuras retóricas y Estilística (32 questions: es_0937 to es_0968) ---
  {
    "id": "es_0937",
    "question": "En el célebre verso de Federico García Lorca «Verde que te quiero verde», ¿qué figura retórica consiste en repetir una palabra al principio y al final de una frase o verso?",
    "options": [
      "Epanadiplosis",
      "Anáfora",
      "Asíndeton"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0938",
    "question": "¿Qué figura consiste en la descripción tan viva, minuciosa y gráfica de un hecho que parece tenerlo el lector ante sus propios ojos?",
    "options": [
      "Paronomasia",
      "Hipotiposis",
      "Quiasmo"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0939",
    "question": "¿Qué recurso estilístico consiste en una sentencia o exclamación breve que corona y resume enfáticamente lo expuesto en un discurso («¡Tanto puede la ambición humana!»)?",
    "options": [
      "Pleonasmo",
      "Oxímoron",
      "Epifonema"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0940",
    "question": "¿Qué figura retórica se basa en distinguir matices entre dos palabras de significado muy semejante («No es soberbia, sino dignidad lo que defiendo»)?",
    "options": [
      "Paradiástole",
      "Sinécdoque",
      "Aliteración"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0941",
    "question": "En la frase «Mora en este castillo una hermosa mora», ¿qué recurso retórico emplea una palabra en dos acepciones diferentes basadas en la homonimia?",
    "options": [
      "Retruécano",
      "Dilogía o equívoco",
      "Asíndeton"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0942",
    "question": "¿Qué figura consiste en la acumulación de términos inconexos, heterogéneos y desordenados para transmitir caos o desconcierto?",
    "options": [
      "Anáfora poética",
      "Oxímoron dual",
      "Enumeración caótica"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0943",
    "question": "¿Qué figura estilística encontramos en el verso de San Juan de la Cruz: «Entréme donde no supe / y quedéme no sabiendo»?",
    "options": [
      "Paradoja mística",
      "Metonimia",
      "Sinécdoque"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0944",
    "question": "En la frase «Ayer compré un lienzo de Picasso», la palabra «lienzo» por «cuadro» ilustra una figura de:",
    "options": [
      "Hipérbole",
      "Metonimia (la materia prima por el objeto elaborado)",
      "Personificación"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0945",
    "question": "¿Qué figura consiste en coordinar varios elementos que dependen de una misma palabra sin repetirla («Frisaba la edad de nuestro hidalgo con los cincuenta años; era de complexión recia, seco de carnes, enjuto de rostro»)?",
    "options": [
      "Paralelismo",
      "Hipérbaton",
      "Zeugma"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0946",
    "question": "¿Qué recurso se aprecia en «El sabio gana la honra; el necio, el desprecio» al omitir el verbo en la segunda mitad?",
    "options": [
      "Elipsis verbal (con zeugma)",
      "Polisíndeton",
      "Epíteto"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0947",
    "question": "¿Qué figura se utiliza cuando se llama «la dulce fruta» o «el fiero león» mediante un adjetivo inherente?",
    "options": [
      "Sinestesia",
      "Epíteto",
      "Lítote"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0948",
    "question": "¿Qué figura retórica se aprecia en los versos: «Por ti el silencio de la selva umbrosa, / por ti la esquividad y apartamiento...»?",
    "options": [
      "Oxímoron",
      "Pleonasmo",
      "Anáfora con paralelismo sintáctico"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0949",
    "question": "¿Qué figura consiste en la traslación del sentido recto de una voz a otro figurado, fundada en una relación de semejanza?",
    "options": [
      "Metáfora",
      "Metonimia",
      "Sinécdoque"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0950",
    "question": "¿Qué figura retórica define el dicho «Menos es más»?",
    "options": [
      "Pleonasmo vicioso",
      "Paradoja u oxímoron conceptual",
      "Aliteración vocal"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0951",
    "question": "En la frase «La noche estrellada lloraba su soledad», ¿qué recurso se identifica con claridad?",
    "options": [
      "Hipérbaton latino",
      "Símil geométrico",
      "Prosopopeya o personificación"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0952",
    "question": "¿Qué figura consiste en alterar violentamente la concordancia gramatical fijándose en el sentido lógico y no en las reglas formales (como «La multitud gritaban despavoridos»)?",
    "options": [
      "Silepsis (o concordancia ad sensum)",
      "Anacoluto",
      "Apócope"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0953",
    "question": "¿Qué figura estilística se produce cuando se interrumpe bruscamente una construcción oracional dejándola inconclusa («La niña, cuando llegó su padre... todos salieron corriendo»)?",
    "options": [
      "Quiasmo",
      "Anacoluto",
      "Hipérbole"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0954",
    "question": "En el verso «El rumor de las olas arrullaba la tarde con un suave zumbido», ¿qué figura auditiva imita sonidos de la naturaleza?",
    "options": [
      "Metáfora pura",
      "Calambur",
      "Onomatopeya o aliteración onomatopéyica"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0955",
    "question": "¿Qué figura retórica consiste en una ruptura brusca del discurso lírico para suspender la frase («Si yo pudiera... pero más vale callar»)?",
    "options": [
      "Aposiopesis o reticencia",
      "Polisíndeton",
      "Antítesis"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0956",
    "question": "¿Qué figura consiste en asociar sensaciones gustativas o táctiles con impresiones visuales («un color chillón», «un perfume amargo»)?",
    "options": [
      "Metonimia",
      "Sinestesia",
      "Símil"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0957",
    "question": "¿Qué recurso literario encontramos en «Volverán las oscuras golondrinas / en tu balcón sus nidos a colgar»?",
    "options": [
      "Polisíndeton continuado",
      "Epíteto redundante",
      "Hipérbaton poético (alteración del orden habitual de las palabras)"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0958",
    "question": "¿Qué figura retórica opone diametralmente dos términos o frases antagónicas («Es tan corto el amor y es tan largo el olvido»)?",
    "options": [
      "Antítesis",
      "Paranomasia",
      "Elipsis"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0959",
    "question": "¿Qué figura literaria consiste en una exageración que rebasa los límites de toda verosimilitud («Tanto dolor se agrupa en mi costado / que por doler me duele hasta el aliento»)?",
    "options": [
      "Lítote",
      "Hipérbole poética",
      "Ironía socrática"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0960",
    "question": "En la frase «Vivir de su trabajo con el sudor de su frente», ¿qué figura designa el efecto («sudor») mediante la causa («trabajo»)?",
    "options": [
      "Sinestesia",
      "Aliteración",
      "Metonimia de causa y efecto"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0961",
    "question": "¿Qué figura consiste en encadenar varias cláusulas de modo que la última palabra de una sea la primera de la siguiente («La justicia engendra la paz, la paz engendra la concordia...»)?",
    "options": [
      "Concatenación (o anadiplosis continuada)",
      "Polisíndeton",
      "Calambur"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0962",
    "question": "¿Qué figura consiste en formular una pregunta para la cual no se espera respuesta, puesto que su objetivo es emocionar o hacer reflexionar («¿De qué sirve ganar el mundo entero si se pierde el alma?»)?",
    "options": [
      "Apostrofe teatral",
      "Interrogación retórica",
      "Oxímoron dramático"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0963",
    "question": "¿Qué figura retórica se encuentra en la frase «Un silencio ensordecedor inundó la sala»?",
    "options": [
      "Pleonasmo",
      "Hipérbaton",
      "Oxímoron"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0964",
    "question": "¿Qué recurso poético describe la repetición de una estructura sintáctica idéntica a lo largo de varios versos consecutivos?",
    "options": [
      "Paralelismo",
      "Zeugma",
      "Símil"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0965",
    "question": "¿Qué figura estilística atenúa deliberadamente una afirmación negando su contrario («Esa propuesta no me desagrada»)?",
    "options": [
      "Hipérbole",
      "Lítote o atenuación",
      "Sinécdoque"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0966",
    "question": "En los versos «Érase un hombre a una nariz pegado, / érase una nariz superlativa», Quevedo recurre principalmente a:",
    "options": [
      "Lítote modesta",
      "Epíteto neutro",
      "Hipérbole caricaturesca satírica"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0967",
    "question": "¿Qué figura retórica consiste en otorgar a un adjetivo un valor que lógicamente correspondería a otro sustantivo de la frase («Llegó a una ciudad silenciosa y desierta en una noche asustada»)?",
    "options": [
      "Hipálage o traslación de adjetivo",
      "Paranomasia",
      "Polisíndeton"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Figuras retóricas y Estilística"
  },
  {
    "id": "es_0968",
    "question": "¿Qué figura estilística define la expresión «mil gracias» para manifestar un agradecimiento muy cordial?",
    "options": [
      "Antítesis",
      "Hipérbole convencionalizada",
      "Oxímoron"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Figuras retóricas y Estilística"
  },

  # --- 8. Literatura y Cultura literaria (32 questions: es_0969 to es_1000) ---
  {
    "id": "es_0969",
    "question": "¿Quién es el autor de la célebre obra teatral barroca «El burlador de Sevilla y convidado de piedra», donde surge el arquetipo de Don Juan?",
    "options": [
      "Lope de Vega",
      "Calderón de la Barca",
      "Tirso de Molina"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0970",
    "question": "¿Cuál es la comedia de enredo más famosa de Lope de Vega protagonizada por la condesa Diana y su secretario Teodoro?",
    "options": [
      "El perro del hortelano",
      "El caballero de Olmedo",
      "La dama boba"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0971",
    "question": "¿Qué drama de honor campesino escribió Calderón de la Barca protagonizado por el virtuoso labrador Pedro Crespo?",
    "options": [
      "La vida es sueño",
      "El alcalde de Zalamea",
      "El gran teatro del mundo"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0972",
    "question": "¿Quién compuso la famosa «Oda a la vida retirada» («¡Qué descansada vida / la del que huye del mundanal ruïdo...!»)?",
    "options": [
      "Garcilaso de la Vega",
      "San Juan de la Cruz",
      "Fray Luis de León"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0973",
    "question": "¿Qué mística carmelita descalza y doctora de la Iglesia escribió las obras «Libro de la vida», «Camino de perfección» y «Las moradas»?",
    "options": [
      "Santa Teresa de Jesús (Teresa de Ávila)",
      "Sor Juana Inés de la Cruz",
      "María de Zayas"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0974",
    "question": "¿Cuál es la comedia neoclásica de Leandro Fernández de Moratín que critica los matrimonios de conveniencia impuestos a muchachas jóvenes?",
    "options": [
      "El viejo y la niña",
      "El sí de las niñas",
      "La comedia nueva o El café"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0975",
    "question": "¿Quién escribió el drama romántico por excelencia del teatro español «Don Juan Tenorio» (1844)?",
    "options": [
      "Duque de Rivas",
      "Mariano José de Larra",
      "José Zorrilla"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0976",
    "question": "¿Qué drama romántico cumbre escribió el Duque de Rivas con el subtítulo «la fuerza del sino»?",
    "options": [
      "Don Álvaro o la fuerza del sino",
      "Los amantes de Teruel",
      "El trovador"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0977",
    "question": "¿Quién es el autor de «Canción del pirata» («Con diez cañones por banda, / viento en popa a toda vela...»)?",
    "options": [
      "Gustavo Adolfo Bécquer",
      "José de Espronceda",
      "Ángel de Saavedra"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0978",
    "question": "¿Qué célebre articulista del Romanticismo español escribió ensayos mordaces como «Vuelva usted mañana» antes de su trágico suicidio?",
    "options": [
      "Benito Pérez Galdós",
      "Leopoldo Alas «Clarín»",
      "Mariano José de Larra («Fígaro»)"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0979",
    "question": "¿Cuál es la novela filosófica más representativa de Pío Baroja, protagonizada por el desencantado médico Andrés Hurtado?",
    "options": [
      "El árbol de la ciencia",
      "Zalacaín el aventurero",
      "La busca"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0980",
    "question": "¿Quién fue el insigne poeta de la Generación del 27 autor de la trilogía amorosa «La voz a ti debida», «Razón de amor» y «Largo lamento»?",
    "options": [
      "Jorge Guillén",
      "Pedro Salinas",
      "Gerardo Diego"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0981",
    "question": "¿Qué poeta sevillano de la Generación del 27 recibió el Premio Nobel de Literatura en 1977 por obras como «La destrucción o el amor»?",
    "options": [
      "Dámaso Alonso",
      "Luis Cernuda",
      "Vicente Aleixandre"
    ],
    "answer": 2,
    "difficulty": "hard",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0982",
    "question": "¿Quién escribió el desgarrador libro poético «Hijos de la ira» (1944), hito fundacional de la poesía desarraigada de posguerra española?",
    "options": [
      "Dámaso Alonso",
      "Blas de Otero",
      "Gabriel Celaya"
    ],
    "answer": 0,
    "difficulty": "hard",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0983",
    "question": "¿Qué escritora chilena triunfó internacionalmente con su primera novela «La casa de los espíritus» (1982)?",
    "options": [
      "Marcela Serrano",
      "Isabel Allende",
      "Ángeles Mastretta"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0984",
    "question": "¿Qué autora mexicana publicó la popular novela culinaria y amorosa «Como agua para chocolate»?",
    "options": [
      "Elena Poniatowska",
      "Rosario Castellanos",
      "Laura Esquivel"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0985",
    "question": "¿Qué influyente escritor mexicano del Boom Latinoamericano escribió «La muerte de Artemio Cruz» y «Aura»?",
    "options": [
      "Carlos Fuentes",
      "Juan José Arreola",
      "Fernando del Paso"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0986",
    "question": "¿Quién es el autor de la celebrada novela «Los ríos profundos» y máximo exponente de la literatura indigenista peruana?",
    "options": [
      "Ciro Alegría",
      "José María Arguedas",
      "Manuel Scorza"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0987",
    "question": "¿Qué célebre soneto satírico de Sor Juana Inés de la Cruz comienza con la famosa redondilla: «Hombres necios que acusáis / a la mujer sin razón...»?",
    "options": [
      "Sátira filosófica contra la injusticia de los hombres",
      "Amor es más laberinto",
      "Redondillas de desagravio femenino"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0988",
    "question": "¿Cuál es la gran epopeya épica renacentista española sobre la conquista de Chile escrita por Alonso de Ercilla?",
    "options": [
      "La Florida del Inca",
      "La Araucana",
      "Elegías de varones ilustres de Indias"
    ],
    "answer": 1,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0989",
    "question": "¿Qué escritor mestizo del virreinato del Perú escribió los fundamentales «Comentarios Reales de los Incas»?",
    "options": [
      "Guamán Poma de Ayala",
      "Pedro Cieza de León",
      "Inca Garcilaso de la Vega"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0990",
    "question": "¿Quién fue el gran poeta modernista cubano, héroe de la independencia, autor de «Versos sencillos» («Yo soy un hombre sincero / de donde crece la palma...»)?",
    "options": [
      "José Martí",
      "Julián del Casal",
      "Nicolás Guillén"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0991",
    "question": "¿Quién escribió «Platero y yo», inmortal elegía andaluza que mereció el Premio Nobel de Literatura en 1956?",
    "options": [
      "Manuel Machado",
      "Juan Ramón Jiménez",
      "Vicente Aleixandre"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0992",
    "question": "¿Qué dramaturgo español obtuvo el Premio Nobel de Literatura en 1922 por obras como «Los intereses creados»?",
    "options": [
      "Ramón de la Cruz",
      "Eduardo Marquina",
      "Jacinto Benavente"
    ],
    "answer": 2,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0993",
    "question": "¿Cuál es la célebre novela de Miguel Delibes adaptada al cine magistralmente sobre las penurias de una familia campesina extremeña?",
    "options": [
      "Los santos inocentes",
      "El camino",
      "Cinco horas con Mario"
    ],
    "answer": 0,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0994",
    "question": "¿Quién escribió la innovadora novela «Tiempo de silencio» (1962), que renovó la narrativa española de posguerra?",
    "options": [
      "Juan Goytisolo",
      "Luis Martín-Santos",
      "Juan Marsé"
    ],
    "answer": 1,
    "difficulty": "hard",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0995",
    "question": "¿Qué novela de Mario Vargas Llosa ambientada en el Colegio Militar Leoncio Prado lo catapultó a la fama internacional en 1963?",
    "options": [
      "Pantaleón y las visitadoras",
      "La casa verde",
      "La ciudad y los perros"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0996",
    "question": "¿Quién es el autor de «El beso de la mujer araña» y «Boquitas pintadas», maestro del diálogo y el melodrama popular?",
    "options": [
      "Manuel Puig",
      "Adolfo Bioy Casares",
      "Osvaldo Soriano"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0997",
    "question": "¿Qué escritor uruguayo escribió la conmovedora novela «La tregua» (1960) y poemarios leídos por millones de hispanohablantes?",
    "options": [
      "Juan Carlos Onetti",
      "Mario Benedetti",
      "Eduardo Galeano"
    ],
    "answer": 1,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0998",
    "question": "¿Qué autor uruguayo es célebre por su influyente ensayo histórico-político «Las venas abiertas de América Latina» (1971)?",
    "options": [
      "Horacio Quiroga",
      "Mario Levrero",
      "Eduardo Galeano"
    ],
    "answer": 2,
    "difficulty": "easy",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_0999",
    "question": "¿Quién escribió los sobrecogedores y magistrales «Cuentos de amor de locura y de muerte» ambientados en la selva de Misiones?",
    "options": [
      "Horacio Quiroga",
      "Leopoldo Lugones",
      "Roberto Arlt"
    ],
    "answer": 0,
    "difficulty": "medium",
    "category": "Literatura y Cultura literaria"
  },
  {
    "id": "es_1000",
    "question": "¿Cuál es la cumbre novelística de la literatura gauchesca argentina escrita por José Hernández en dos partes (1872 y 1879)?",
    "options": [
      "Don Segundo Sombra",
      "El gaucho Martín Fierro",
      "Facundo: civilización y barbarie"
    ],
    "answer": 1,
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

    print(f"Batch 04 appended successfully! Total in spanish.json: {len(data)}")

if __name__ == "__main__":
    main()
