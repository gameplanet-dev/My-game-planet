# -*- coding: utf-8 -*-
"""
Batch 02: Questions es_0251 to es_0500 (250 genuine Spanish questions)
Categories:
- Habilidades de comunicación: 31 questions (es_0251 - es_0281) -> Total 63
- Modismos y Proverbios: 31 questions (es_0282 - es_0312) -> Total 63
- Gramática y Sintaxis: 32 questions (es_0313 - es_0344) -> Total 63
- Ortografía y Acentuación: 32 questions (es_0345 - es_0376) -> Total 63
- Dificultades y Trampas del idioma: 31 questions (es_0377 - es_0407) -> Total 62
- Vocabulario y Registros de la lengua: 31 questions (es_0408 - es_0438) -> Total 62
- Figuras retóricas y Estilística: 31 questions (es_0439 - es_0469) -> Total 62
- Literatura y Cultura literaria: 31 questions (es_0470 - es_0500) -> Total 62
Total: 250 questions (Total in spanish.json will be 500)
"""

import json

new_questions = [
    # --- HABILIDADES DE COMUNICACIÓN (31 questions: es_0251 - es_0281) ---
    {
        "id": "es_0251",
        "question": "¿Qué describe el concepto de «microexpresiones faciales» investigado por Paul Ekman?",
        "options": ["Expresiones involuntarias y ultrarrápidas que revelan emociones auténticas antes de poder ser enmascaradas", "Movimientos deliberados de los labios al hablar en público", "Tics nerviosos producidos por la fatiga visual prolongada"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0252",
        "question": "En la técnica de los «Seis Sombreros para Pensar» de Edward de Bono, ¿qué representa el sombrero negro?",
        "options": ["El juicio crítico, la cautela y la evaluación lógica de los riesgos y peligros potenciales", "La creatividad desbordante y la generación de ideas disruptivas", "La expresión visceral de las emociones y corazonadas"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0253",
        "question": "¿Cuál es la función de la técnica del «puente» (bridging) en las relaciones públicas y ruedas de prensa?",
        "options": ["Reconducir con elegancia una pregunta hostil o incómoda hacia el mensaje clave que se desea comunicar", "Construir físicamente una pasarela para los periodistas", "Evitar cualquier tipo de respuesta mediante el silencio absoluto"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0254",
        "question": "¿Qué práctica optimiza la eficacia en la moderación de un debate profesional conflictivo?",
        "options": ["Establecer turnos de palabra equitativos y sintetizar periódicamente los puntos de acuerdo y desacuerdo", "Tomar partido explícito por la postura de mayor antigüedad en la sala", "Permitir que los participantes se interrumpan libremente sin intervenir"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0255",
        "question": "En una negociación comercial, ¿en qué consiste la estrategia de «ampliar la tarta»?",
        "options": ["Incorporar nuevos elementos y valores de intercambio para que ambas partes obtengan beneficios superiores al reparto inicial", "Ofrecer un banquete de bienvenida a los compradores", "Aumentar unilateralmente el margen de beneficio de la empresa vendedora"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0256",
        "question": "¿Qué factor no verbal suele interpretarse en Occidente como un signo de respeto y escucha atenta?",
        "options": ["Una ligera inclinación del torso y la cabeza hacia adelante mirando a quien habla", "Mirar continuamente el teléfono móvil o el reloj de pulsera", "Mantener los brazos cruzados con el ceño fruncido"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0257",
        "question": "¿Cuál es el riesgo de formular una pregunta de tipo «¿No le parece que esta propuesta es la única viable?»?",
        "options": ["Es una pregunta sesgada o capciosa que condiciona e impone la respuesta en lugar de sondear con neutralidad", "Obliga a la otra parte a aceptar el contrato sin deliberación previa", "Es una fórmula matemática que carece de significado retórico"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0258",
        "question": "En la gestión de la comunicación de crisis institucional, ¿cuál es el principio cardinal?",
        "options": ["Ofrecer información veraz, transparente y coordinada con rapidez asumiendo la responsabilidad que corresponda", "Negar todos los hechos ocurridos hasta que pase la tormenta mediática", "Culpar inmediatamente a los proveedores externos sin investigación previa"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0259",
        "question": "¿Qué describe la técnica asertiva de la «aserción negativa» ante un error propio cometido en el trabajo?",
        "options": ["Reconocer con sencillez y serenidad el error cometido sin excusas innecesarias ni actitudes serviles de culpabilidad", "Negar rotundamente haber tenido conocimiento alguno del proyecto", "Presentar la dimisión irrevocable ante la primera equivocación"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0260",
        "question": "¿Qué utilidad tiene la redacción de una «minuta» o acta al término de una reunión directiva?",
        "options": ["Fijar por escrito los acuerdos alcanzados, los responsables de cada tarea y los plazos de ejecución comprometidos", "Publicar los sueldos y datos confidenciales de todos los asistentes", "Sustituir la necesidad de realizar reuniones de seguimiento posteriores"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0261",
        "question": "En la comunicación persuasiva, ¿a qué apela el componente aristotélico denominado «Pathos»?",
        "options": ["A las emociones, sentimientos y valores afectivos compartidos con el auditorio", "A la solvencia académica y títulos oficiales del orador", "A la demostración formal de teoremas estadísticos"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0262",
        "question": "¿Cómo se define el «efecto primacía» en la estructura de una intervención oral?",
        "options": ["La tendencia del público a retener con mayor vigor e impacto los primeros contenidos expuestos al inicio del discurso", "El privilegio del ponente más anciano para hablar primero", "La obligación protocolaria de saludar a las autoridades presentes"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0263",
        "question": "En la resolución colaborativa de problemas, ¿qué promueve el método de la «indagación apreciativa»?",
        "options": ["Descubrir y potenciar las fortalezas y éxitos pasados de la organización para construir soluciones sobre ellos", "Investigar en secreto los correos de los empleados en busca de fallos", "Sancionar económicamente a los departamentos menos productivos"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0264",
        "question": "¿Qué caracteriza a un «apretón de manos profesional» adecuado?",
        "options": ["Firme pero sin estrujar, con contacto visual directo y una sonrisa cordial de saludo", "Tan débil y lánguido que transmita desinterés por la reunión", "Prolongado durante varios minutos agitando el brazo con fuerza"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0265",
        "question": "¿Qué peligro presenta el exceso de «comunicación indirecta o sobreentendida» en instrucciones operativas?",
        "options": ["Da pie a interpretaciones erróneas y a la asunción de supuestos que generan fallos graves en la ejecución", "Facilita una comprensión matemática exacta del manual", "Acelera los procesos productivos al reducir el texto"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0266",
        "question": "En una presentación de negocios, ¿qué objetivo cumple la técnica del «gancho» o llamada de atención inicial?",
        "options": ["Captar de inmediato el interés y la curiosidad del auditorio desde los primeros segundos", "Hacer una pausa silenciosa de diez minutos antes de hablar", "Obligar a los asistentes a apagar sus dispositivos electrónicos"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0267",
        "question": "En la psicología de la comunicación, ¿qué es la «disonancia cognitiva»?",
        "options": ["La tensión o malestar interno que experimenta una persona al sostener dos ideas o creencias incompatibles entre sí", "Un problema auditivo causado por ruidos estridentes en la oficina", "La incapacidad de pronunciar consonantes dobles"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0268",
        "question": "¿Cuál es la recomendación para el cierre de un correo electrónico profesional en el que se solicita una acción urgente?",
        "options": ["Indicar con claridad meridiana la acción concreta esperada, el responsable asignado y la fecha límite requerida", "Escribir 'urgente' repetidas veces en el asunto en letras mayúsculas", "Dejar la petición en puntos suspensivos para que el destinatario la deduzca"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0269",
        "question": "En la técnica de la «paráfrasis empática», ¿qué elemento es crucial añadir a la repetición de los hechos?",
        "options": ["El reconocimiento y validación explícita del estado emocional manifestado por el interlocutor", "Una propuesta de rebaja económica en la tarifa de honorarios", "Un chiste informal para aligerar la tensión dramática"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0270",
        "question": "¿Qué describe la metáfora del «elefante en la habitación» en una reunión de equipo?",
        "options": ["Un problema evidente, grave y conocido por todos que nadie se atreve a mencionar abiertamente", "Un colaborador de gran corpulencia física que acapara el espacio", "Una escultura decorativa presente en la sala de juntas"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0271",
        "question": "En una negociación distributiva de tipo suma cero, ¿cuál es el presupuesto básico de partida?",
        "options": ["Lo que gana una de las partes se corresponde exactamente con lo que pierde la otra", "Ambas partes multiplican sus recursos de forma infinita", "El acuerdo final requiere la aprobación de un referéndum popular"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0272",
        "question": "¿Qué pauta de cortesía digital (netiqueta) se aconseja al enviar correos masivos a múltiples destinatarios que no se conocen entre sí?",
        "options": ["Incluir las direcciones de correo en el campo de copia oculta (CCO / BCC) para salvaguardar la privacidad", "Colocar todas las direcciones en el campo principal 'Para'", "Publicar la lista de contactos en un archivo descargable adjunto"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0273",
        "question": "En la oratoria moderna, ¿por qué es tan importante la gestión adecuada de las «pausas» durante el discurso?",
        "options": ["Permiten al público asimilar las ideas clave, crean expectación y aportan solemnidad y ritmo a la exposición", "Sirven para que el orador pueda consultar sus redes sociales en directo", "Son una señal de que el conferenciante ha olvidado el guion"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0274",
        "question": "¿Qué actitud demuestra una escucha pasiva y deficiente durante un informe de evaluación?",
        "options": ["Asentir maquinalmente mientras se revisan mensajes en la pantalla sin mirar a los ojos del interlocutor", "Formular preguntas de aclaración sobre los datos presentados", "Tomar notas resumidas de los compromisos adquiridos"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0275",
        "question": "En el modelo de comunicación de Shannon y Weaver, ¿cómo se denomina a cualquier interferencia que altera la señal durante su transmisión por el canal?",
        "options": ["Ruido", "Código", "Retroalimentación"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0276",
        "question": "¿Qué técnica facilita superar un bloqueo creativo en una sesión de lluvia de ideas (brainstorming)?",
        "options": ["Suspender temporalmente todo juicio crítico y fomentar la producción libre de asociaciones insólitas", "Criticar severamente cada propuesta inicial que parezca poco realista", "Obligar a los participantes a guardar silencio durante media hora"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0277",
        "question": "¿Qué beneficio aporta el uso de la técnica del «feedback sándwich» en contextos de formación inicial?",
        "options": ["Enmarcar una crítica correctiva entre dos comentarios sinceros de reconocimiento y refuerzo positivo", "Ofrecer aperitivos gastronómicos antes de comenzar la sesión de trabajo", "Enviar los comentarios de evaluación por correo ordinario certificado"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0278",
        "question": "En la comunicación intergeneracional en el trabajo, ¿qué actitud favorece el entendimiento mutuo?",
        "options": ["Reconocer y valorar tanto la experiencia acumulada como el dominio de las nuevas tecnologías sin caer en estereotipos", "Imponer exclusivamente los métodos tradicionales de trabajo de hace cuatro décadas", "Ignorar las opiniones de los profesionales recién graduados"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0279",
        "question": "¿Cuál es la función del «reencuadre positivo» ante una queja recurrente sobre la lentitud de un proceso de control?",
        "options": ["Destacar que esa minuciosidad garantiza la ausencia de errores costosos y protege la seguridad del cliente", "Acelerar el proceso eliminando todas las pruebas de seguridad", "Negar que el cliente tenga derecho a opinar sobre los tiempos de entrega"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0280",
        "question": "¿Qué expresa una postura corporal abierta y expansiva en un líder durante una asamblea general?",
        "options": ["Accesibilidad, transparencia, convicción y disposición a acoger las inquietudes colectivas", "Arrogancia militar y desprecio hacia las bases de la organización", "Indiferencia ante los resultados económicos de la entidad"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0281",
        "question": "¿Cuál es la regla fundamental sobre el uso de la palabra «pero» tras expresar un elogio sincero a un colaborador?",
        "options": ["El 'pero' tiende a anular psicológicamente todo el elogio previo; es preferible enlazar con 'y' o formular propuestas en frases independientes", "Debe repetirse al menos tres veces para recalcar la exigencia", "Es obligatorio según las normas de protocolo diplomático"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Habilidades de comunicación"
    },

    # --- MODISMOS Y PROVERBIOS (31 questions: es_0282 - es_0312) ---
    {
        "id": "es_0282",
        "question": "¿Qué significa la locución «buscar tres pies al gato»?",
        "options": ["Complicar innecesariamente un asunto simple buscando dificultades o pretextos inexistentes", "Perseguir a felinos domésticos por el jardín", "Realizar experimentos veterinarios arriesgados"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0283",
        "question": "¿Qué enseña el refrán «Más sabe el diablo por viejo que por diablo»?",
        "options": ["La experiencia y los conocimientos acumulados con la edad son más valiosos que la simple astucia innata", "Las personas mayores tienen facultades sobrenaturales", "La malicia humana aumenta exponencialmente con los años"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0284",
        "question": "¿Qué quiere decir «dar la cara» en una situación comprometida?",
        "options": ["Afrontar con valentía las consecuencias de los propios actos o defender una causa sin esconderse", "Mostrarse en primer plano ante una cámara de televisión", "Someterse a una intervención de cirugía estética"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0285",
        "question": "¿Cuál es el significado del proverbio «De tal palo, tal astilla»?",
        "options": ["Los hijos suelen heredar las características, virtudes o defectos de sus progenitores", "La madera de buena calidad procede siempre de árboles centenarios", "Es peligroso trabajar en carpinterías sin gafas protectoras"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0286",
        "question": "¿Qué significa la expresión «estar en el ajo»?",
        "options": ["Estar enterado o participar activamente en un asunto reservado, secreto o trama en marcha", "Cocinar platos tradicionales de la cocina mediterránea", "Tener un huerto ecológico en el campo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0287",
        "question": "¿Qué advierte la máxima popular «En casa del herrero, cuchillo de palo»?",
        "options": ["Frecuentemente falta en un lugar aquello que precisamente debería abundar por la profesión o destreza de quien vive allí", "Los utensilios de madera son más higiénicos que los metálicos", "Los herreros tradicionales no usan cubiertos en la mesa"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0288",
        "question": "¿Qué quiere decir la locución coloquial «irse de la lengua»?",
        "options": ["Decir indiscretamente algo que debía mantenerse en secreto o confidencialidad", "Padecer una afección bucal temporal", "Hablar con un acento extranjero muy marcado"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0289",
        "question": "¿Qué significa el dicho «Mucho ruido y pocas nueces»?",
        "options": ["Se da una apariencia de gran trascendencia a algo que en realidad tiene escasa sustancia o resultado nulo", "La cosecha de frutos secos se realiza con maquinaria ruidosa", "Es molesto masticar alimentos crujientes en el cine"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0290",
        "question": "¿Qué expresa la frase hecha «no dar pie con bola»?",
        "options": ["Equivocarse de continuo o ser incapaz de acertar en una serie de acciones consecutivas", "Tener dificultades para jugar al fútbol profesional", "Comprar calzado deportivo de talla incorrecta"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0291",
        "question": "¿Cuál es la lección del refrán «A palabras necias, oídos sordos»?",
        "options": ["No se debe prestar atención ni permitir que afecten los comentarios malintencionados o insensatos", "La pérdida de audición requiere atención médica especializada", "Es conveniente taparse las orejas en lugares ruidosos"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0292",
        "question": "¿Qué significa la locución «poner el grito en el cielo»?",
        "options": ["Clamar con gran indignación, quejarse ruidosamente o manifestar un vivo escándalo por algo", "Lanzar cohetes pirotécnicos durante una fiesta popular", "Cantar música lírica en un coro al aire libre"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0293",
        "question": "¿Qué advierte el proverbio «Quien siembra vientos recoge tempestades»?",
        "options": ["Quien fomenta discordias, enemistades o injusticias sufrirá consecuencias desastrosas y magnificadas", "Las tormentas marítimas son provocadas por vientos alisios", "La meteorología influye en las labores de siembra agrícola"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0294",
        "question": "¿Qué significa «quedarse de piedra» ante una noticia?",
        "options": ["Quedarse completamente paralizado, atónito y asombrado por una sorpresa mayúscula", "Sentarse en un banco de granito en el parque", "Padecer una enfermedad muscular degenerativa"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0295",
        "question": "¿Qué quiere decir el proverbio «Donde hubo fuego, cenizas quedan»?",
        "options": ["En las relaciones humanas y pasionales pasadas siempre persisten rescoldos o huellas emocionales", "Las chimeneas deben limpiarse periódicamente para evitar incendios", "Los fuegos forestales tardan meses en apagarse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0296",
        "question": "¿Qué significa «tener la sartén por el mango» en una negociación?",
        "options": ["Estar en una posición de clara ventaja, control y dominio para fijar las condiciones del acuerdo", "Cocinar platos tradicionales en sartenes de hierro fundido", "Ser el propietario de un restaurante de alta cocina"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0297",
        "question": "¿Qué expresa el refrán «El hábito no hace al monje»?",
        "options": ["Las apariencias exteriores o la vestimenta no garantizan la verdadera naturaleza o valor interior de las personas", "Los religiosos deben vestir túnicas confeccionadas a mano", "Es conveniente adquirir hábitos de estudio metódicos"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0298",
        "question": "¿Qué significa «verle las orejas al lobo»?",
        "options": ["Percibir con absoluta cercanía e inmediatez un peligro grave o la posibilidad inminente de un desastre", "Observar animales salvajes con prismáticos en la montaña", "Asustarse por sombras nocturnas en el bosque"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0299",
        "question": "¿Qué enseña el refrán «Quien tiene un amigo tiene un tesoro»?",
        "options": ["La verdadera amistad desinteresada es uno de los bienes más valiosos y preciados de la existencia humana", "Los amigos ricos suelen prestar dinero a interés bajo", "Es conveniente guardar los secretos en cajas de caudales"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0299b",
        "question": "¿Qué significa la expresión «hacer borrón y cuenta nueva»?",
        "options": ["Olvidar los agravios o deudas del pasado y reiniciar una relación o actividad desde cero con armonía", "Tachar cuentas equivocadas en un libro contable en papel", "Comprar una libreta nueva al empezar el curso escolar"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0300",
        "question": "¿Qué proverbio indica que la constancia termina por dar fruto tras intentos fallidos previos?",
        "options": ["«A la tercera va la vencida»", "«A enemigo que huye, puente de plata»", "«El pez grande se come al chico»"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0301",
        "question": "¿Qué significa «estar con el agua al cuello» en el plano económico?",
        "options": ["Encontrarse en una situación financiera límite de extrema angustia, endeudamiento o peligro inminente", "Bañarse en aguas profundas sin flotador", "Padecer inundaciones en la vivienda familiar"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0302",
        "question": "¿Qué significa el refrán «Genio y figura hasta la sepultura»?",
        "options": ["El carácter fundamental y las peculiaridades innatas de una persona apenas cambian a lo largo de toda su vida", "Las estatuas funerarias deben representar fielmente al difunto", "Los buenos modales se aprenden en la infancia"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0303",
        "question": "¿Qué quiere decir la locución «ponerse las botas» en un convite?",
        "options": ["Disfrutar de una comida o beneficio muy abundante, espléndido y copioso", "Calzarse calzado de cuero para salir a pasear bajo la lluvia", "Trabajar en labores agrícolas en el fango"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0304",
        "question": "¿Qué consejo encierra el adagio «A enemigo que huye, puente de plata»?",
        "options": ["Conviene facilitar la retirada o marcha de un adversario para evitar que se resuelva a combatir desesperadamente", "Los puentes construidos con metales nobles son más duraderos", "Es obligatorio perseguir a los infractores hasta su captura"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0305",
        "question": "¿Qué significa «pasarse de la raya» en el trato con los demás?",
        "options": ["Sobrepasar los límites de la corrección, el respeto, la tolerancia o las normas aceptables", "Cruzar un paso de peatones con el semáforo en rojo", "Escribir fuera de las líneas de una cuartilla escolar"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0306",
        "question": "¿Qué expresa el refrán clásico «No es oro todo lo que reluce»?",
        "options": ["Las apariencias externas brillantes y atractivas a menudo encubren realidades engañosas y sin valor", "La joyería antigua requiere certificaciones gemológicas estrictas", "El oro puro no pierde su brillo con el paso del tiempo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0307",
        "question": "¿Qué significa la expresión «estar hasta en la sopa» aplicada a una celebridad?",
        "options": ["Aparecer en todas partes y de manera tan omnipresente que termina por resultar pesada o cansina", "Cocinar sopas de verduras en eventos benéficos", "Trabajar como crítico gastronómico en restaurantes"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0308",
        "question": "¿Qué sabiduría encierra el proverbio «Mal de muchos, consuelo de tontos»?",
        "options": ["Consolarse ante una desgracia personal solo porque otros también la padecen es una actitud insensata y vana", "Las enfermedades contagiosas afectan a poblaciones enteras", "Es conveniente compartir las preocupaciones con los amigos"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0309",
        "question": "¿Qué significa la locución «cantar victoria» antes de tiempo?",
        "options": ["Celebrar el éxito o triunfo de manera prematura cuando todavía no está plenamente asegurado", "Entonar el himno nacional tras ganar un campeonato", "Festejar un cumpleaños familiar con cantos corales"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0310",
        "question": "¿Qué significa el refrán «Quien ríe el último, ríe mejor»?",
        "options": ["El triunfo definitivo solo corresponde a quien prevalece al final, independientemente de ventajas temporales ajenas", "Es descortés reírse antes de que el humorista termine su chiste", "Las personas serias son las más inteligentes"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0311",
        "question": "¿Qué quiere decir la expresión «hacer la pelota» a un superior?",
        "options": ["Adularlo servilmente y con hipocresía para ganarse su favor o conseguir ventajas personales", "Jugar al baloncesto con los directivos de la empresa", "Confeccionar pelotas de cuero artesanales"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0312",
        "question": "¿Qué expresa el refrán «Cada maestrillo tiene su librillo»?",
        "options": ["Cada profesional o persona tiene su propio método particular e idiosincrático para realizar sus labores", "Los docentes deben escribir sus propios manuales de texto escolares", "Las bibliotecas públicas disponen de colecciones pedagógicas"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },

    # --- GRAMÁTICA Y SINTAXIS (32 questions: es_0313 - es_0344) ---
    {
        "id": "es_0313",
        "question": "En la frase «Juan es listo», ¿qué significado aporta el verbo 'ser' en contraste con «Juan está listo»?",
        "options": ["'Es listo' alude a una cualidad intrínseca de inteligencia; 'está listo' indica que se encuentra preparado o terminado", "'Es listo' significa preparado; 'está listo' inteligente", "Ambas oraciones son perfectamente intercambiables sin variación semántica"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0314",
        "question": "En la oración «Busco una persona que ___ hablar japonés con fluidez», ¿qué modo verbal es requerido?",
        "options": ["sepa (subjuntivo, porque el antecedente es indefinido e inespecífico)", "sabe (indicativo)", "supo (pretérito indefinido)"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0315",
        "question": "Cuando se combinan pronombres clíticos con un gerundio como en «explicando», ¿cuál es su posición normativa obligatoria?",
        "options": ["Enclítica, es decir, pospuesta y unida al gerundio: «explicándomelo»", "Proclítica separada: «me lo explicando»", "Intercalada entre la raíz y el sufijo"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0316",
        "question": "En la oración «Juan se comió toda la tarta él solo», ¿qué valor aspectual o enfático aporta el pronombre «se»?",
        "options": ["Dativo de interés o aspecto enfático de consumación total de la acción", "Pronombre de pasiva refleja", "Complemento indirecto recíproco"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0317",
        "question": "¿Qué valor expresa la perífrasis verbal «deber de + infinitivo» en «Debe de tener unos cincuenta años»?",
        "options": ["Probabilidad o conjetura aproximada", "Obligación moral ineludible", "Hábito reiterado en el pasado"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0318",
        "question": "En «El paquete fue entregado ayer por el mensajero», ¿qué función sintáctica desempeña el sintagma «por el mensajero»?",
        "options": ["Complemento agente de la oración pasiva", "Complemento circunstancial de causa", "Complemento indirecto"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0319",
        "question": "¿Cuál es la 1.ª persona del singular del pretérito imperfecto de subjuntivo del verbo «tener»?",
        "options": ["Tuviera o tuviese", "Teniera", "Tuviese solamente"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0320",
        "question": "En «Le advirtió que no viniera», si pasamos la frase al estilo directo original, ¿qué réplica obtenemos?",
        "options": ["Le advirtió: «No vengas» (o «No venga»)", "Le advirtió: «Que no vendrás»", "Le advirtió: «No habías venido»"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0321",
        "question": "¿Cuál es la función del elemento subrayado en «Me gusta la música clásica»?",
        "options": ["Sujeto de la oración («la música clásica» es lo que gusta)", "Complemento directo del verbo gustar", "Atributo oracional"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0322",
        "question": "En la frase «Se premiará a los mejores investigadores», ¿cuál es la razón gramatical para usar el singular 'se premiará'?",
        "options": ["Es una estructura impersonal con 'se' ante personas con preposición 'a', donde no hay sujeto concordante", "El verbo premiar carece de formas plurales en futuro", "Se trata de un error de concordancia muy extendido"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0323",
        "question": "¿Qué tiempo verbal encontramos en la subordinada de «Si hubieras venido ayer, habríamos cenado juntos»?",
        "options": ["Pretérito pluscuamperfecto de subjuntivo", "Condicional compuesto de indicativo", "Pretérito perfecto de subjuntivo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0324",
        "question": "En «Elena compró una tarta para su madre», ¿qué tipo de complemento es «para su madre» según la gramática tradicional?",
        "options": ["Complemento circunstancial de destinatario o fin", "Complemento directo", "Atributo"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0325",
        "question": "¿Cuál es el participio del verbo «romper» en el uso estándar de la lengua española?",
        "options": ["Roto", "Rompido", "Rompiente"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0326",
        "question": "En la oración «Quien canta, su mal espanta», ¿qué función ejerce la proposición «Quien canta»?",
        "options": ["Sujeto de la proposición principal", "Complemento directo", "Complemento circunstancial de modo"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0327",
        "question": "¿Cuál es la 2.ª persona del singular del imperativo afirmativo del verbo «poner»?",
        "options": ["Pon", "Pone", "Pónte"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0328",
        "question": "En «Ella vive lejos de la ciudad», ¿qué clase de palabra es «lejos»?",
        "options": ["Adverbio de lugar", "Adjetivo calificativo", "Preposición propia"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0329",
        "question": "¿Qué tipo de perífrasis verbal es «ponerse a llorar»?",
        "options": ["Perífrasis aspectual incoativa (marca el inicio inmediato de la acción)", "Perífrasis modal de obligación", "Perífrasis terminativa"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0330",
        "question": "En «El profesor considera inteligentes a sus alumnos», ¿qué función cumple el adjetivo «inteligentes»?",
        "options": ["Complemento predicativo del complemento directo", "Atributo del sujeto", "Epíteto explicativo"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0331",
        "question": "¿Cuál es la forma correcta del presente de subjuntivo en 1.ª persona del plural del verbo «ir»?",
        "options": ["Vayamos", "Vamos", "Vayamos o fuéramos"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0332",
        "question": "En «Corrió tanto que se agotó», ¿qué circunstancia expresa la proposición introducida por «que»?",
        "options": ["Consecuencia", "Causa", "Finalidad"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0333",
        "question": "¿Qué fenómeno de concordancia se aprecia en «Entrada y salida de vehículos prohibidas»?",
        "options": ["Concordancia del adjetivo en femenino plural al calificar a dos sustantivos femeninos coordinados", "Falta de concordancia obligatoria", "Uso del masculino genérico por defecto"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0334",
        "question": "¿Cuál es la 3.ª persona del plural del pretérito perfecto simple del verbo «traer»?",
        "options": ["Trajeron", "Trajeron o trajieron", "Trajieron"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0335",
        "question": "En «La mujer de la que te hablé es abogada», ¿qué función ejerce «de la que» dentro de la subordinada?",
        "options": ["Complemento de régimen verbal (hablar de algo o alguien)", "Complemento directo", "Atributo del sujeto"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0336",
        "question": "¿Qué modo verbal debe seguir a la conjunción temporal «antes de que» en cualquier contexto?",
        "options": ["Subjuntivo («antes de que termine el plazo»)", "Indicativo", "Imperativo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0337",
        "question": "En «El niño come rápidamente», ¿qué función sintáctica desempeña el adverbio «rápidamente»?",
        "options": ["Complemento circunstancial de modo", "Complemento directo", "Complemento agente"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0338",
        "question": "¿Cuál es el participio del verbo «escribir»?",
        "options": ["Escrito", "Escribido", "Escribiente"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0339",
        "question": "En «Se dijeron adiós con tristeza», ¿qué valor asume el pronombre clítico «se»?",
        "options": ["Pronombre recíproco («el uno al otro»)", "Pronombre impersonal", "Marca de voz pasiva"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0340",
        "question": "¿Cuál es la 2.ª persona del singular del presente de indicativo del verbo «oler»?",
        "options": ["Hueles (con hache ortográfica añadida en la diptongación)", "Oles", "Huelas"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0341",
        "question": "En «Cenamos, vimos una película y nos fuimos a dormir», ¿cómo se encuentran unidas las tres proposiciones?",
        "options": ["Por coordinación copulativa (las dos primeras yuxtapuestas y la última mediante la conjunción 'y')", "Por subordinación causal", "Por subordinación adjetiva"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0342",
        "question": "¿Cuál es la forma del pretérito anterior en 3.ª persona del singular del verbo «salir»?",
        "options": ["Hubo salido", "Había salido", "Haya salido"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0343",
        "question": "En «La casa cuyo tejado es verde», ¿qué valor semántico y sintáctico aporta el relativo «cuyo»?",
        "options": ["Pronombre relativo posesivo que concuerda en género y número con el sustantivo que le sigue (tejado)", "Pronombre interrogativo de lugar", "Adverbio comparativo"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0344",
        "question": "¿Cuál es la función del sintagma subrayado en «Aquella decisión resultó pésima para la compañía»?",
        "options": ["Atributo del sujeto a través del verbo semicopulativo 'resultar'", "Complemento directo", "Complemento de régimen"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Gramática y Sintaxis"
    },

    # --- ORTOGRAFÍA Y ACENTUACIÓN (32 questions: es_0345 - es_0376) ---
    {
        "id": "es_0345",
        "question": "¿Cómo se escribe correctamente la palabra compuesta resultante de unir «físico» y «químico» con guion?",
        "options": ["Físico-químico (ambos elementos conservan su tilde original)", "Fisico-químico", "Físico-quimico"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0346",
        "question": "En «No sé ___ no viniste a la reunión de ayer», ¿cuál es la grafía correcta de la forma causal/interrogativa?",
        "options": ["por qué (interrogativa indirecta en dos palabras y con tilde en qué)", "porque", "porqué"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0347",
        "question": "¿Cuál es la ortografía correcta del sustantivo que designa el motivo o la causa de algo («No comprendo el ___ de su decisión»)?",
        "options": ["porqué (sustantivo masculino en una sola palabra y con tilde)", "por qué", "porque"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0348",
        "question": "¿Por qué la palabra compuesta «balompié» lleva tilde gráfica?",
        "options": ["Porque es una palabra aguda terminada en vocal y se escribe sin guion como un solo vocablo", "Porque conserva la tilde de pie", "Porque contiene un hiato de dos vocales"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0349",
        "question": "¿Cuál es la grafía correcta del verbo que significa 'hacer ruido los huesos al moverse o una puerta vieja'?",
        "options": ["Crujir (con jota)", "Crugir (con ge)", "Cruxir"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0350",
        "question": "¿En cuál de las siguientes oraciones la palabra «dónde» debe llevar tilde diacrítica?",
        "options": ["Dime dónde has guardado las llaves del coche (interrogativa indirecta).", "Iremos a la playa donde pasamos el verano.", "Quédate donde estás."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0351",
        "question": "¿Cuál es la forma correcta de escribir la palabra que designa una hortaliza alargada de color naranja?",
        "options": ["Zanahoria (con hache intercalada entre vocales)", "Zanaoria", "Sanaoria"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0352",
        "question": "¿Cuál es la regla de puntuación obligatoria en español para las oraciones interrogativas y exclamativas directas?",
        "options": ["Deben abrirse con el signo de apertura (¿ ¡) y cerrarse con el de cierre (? !)", "Solo es obligatorio el signo final de cierre", "El signo de apertura solo se utiliza en documentos oficiales"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0353",
        "question": "¿Cuál es la grafía correcta del adjetivo que significa 'que tiene gran valor o precio'?",
        "options": ["Valioso", "Balioso", "Valiozo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0354",
        "question": "¿En qué oración se emplea correctamente «si no» en dos palabras (conjunción condicional + negación)?",
        "options": ["Si no vienes hoy, no podremos terminar el proyecto.", "No quiero café sino té con limón.", "No tiene otro sino que trabajar duro."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0355",
        "question": "¿Cuál es la ortografía correcta de la palabra que designa el acto de coger o entrelazar hilos para hacer telas?",
        "options": ["Tejer (con jota)", "Teger (con ge)", "Texer"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0356",
        "question": "¿Por qué la palabra «búho» lleva tilde gráfica?",
        "options": ["Porque contiene un hiato de vocal cerrada tónica y la hache intercalada no impide la formación del hiato ni la colocación de la tilde", "Porque es una palabra esdrújula", "Porque termina en vocal tónica"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0357",
        "question": "¿Cuál es la forma correcta de escribir la palabra que designa un suceso imprevisto y adverso?",
        "options": ["Accidente", "Acidente", "Accidiente"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0358",
        "question": "¿En cuál de las siguientes opciones la palabra «cómo» debe llevar tilde gráfica?",
        "options": ["¡Cómo has crecido en este último año! (valor exclamativo).", "Hazlo como te he enseñado.", "Es tan alto como su padre."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0359",
        "question": "¿Cuál es la grafía correcta del verbo que significa 'dejar a alguien libre de una obligación o castigo'?",
        "options": ["Eximir", "Esimir", "Eximír"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0360",
        "question": "¿Qué par de palabras homófonas está correctamente emparejado según su significado?",
        "options": ["«Echo» (del verbo echar) / «Hecho» (del verbo hacer o sustantivo)", "«Echo» (del verbo hacer) / «Hecho» (del verbo echar)", "Ambas formas son del verbo echar"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0361",
        "question": "¿Por qué la palabra «fútil» lleva tilde gráfica?",
        "options": ["Porque es una palabra llana terminada en una consonante que no es ni -n ni -s (la letra ele)", "Porque es una excepción a las palabras agudas", "Porque es una palabra esdrújula de dos sílabas"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0362",
        "question": "¿Cuál es la grafía correcta del sustantivo que designa la persona que preside un tribunal de justicia?",
        "options": ["Juez", "Jues", "Juéz"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0363",
        "question": "¿En cuál de las siguientes frases la palabra «cuándo» debe llevar tilde?",
        "options": ["Ignoro cuándo empezará el espectáculo musical (interrogativa indirecta).", "Llegaremos cuando se ponga el sol.", "De cuando en cuando visito a mis abuelos."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0364",
        "question": "¿Cuál es la ortografía correcta de la palabra que designa un reptil de cuerpo alargado y sin patas?",
        "options": ["Serpiente (o víbora con uve y con be)", "Bíbora", "Vívora"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0365",
        "question": "¿Cuál de las siguientes palabras llanas terminadas en 's' precedida de consonante lleva tilde gráfica según la RAE?",
        "options": ["Bíceps", "Comics", "Fórceps"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0366",
        "question": "¿Cuál es la grafía correcta de la palabra que designa un edificio público donde se conservan documentos históricos?",
        "options": ["Archivo", "Archibo", "Arxivo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0367",
        "question": "¿En qué caso la palabra «aún» debe escribirse con tilde diacrítica?",
        "options": ["Cuando equivale al adverbio 'todavía' («Aún no ha llegado el tren»)", "Cuando equivale a 'incluso' o 'hasta' («Aun los más prudentes dudaron»)", "En todos los casos sin excepción"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0368",
        "question": "¿Cuál es la forma correcta de escribir el verbo que significa 'dar alojamiento o recibir a una persona'?",
        "options": ["Acoger (con ge)", "Acojer (con jota)", "Acogér"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0369",
        "question": "¿Por qué la palabra «fácilmente» lleva tilde gráfica?",
        "options": ["Porque los adverbios en -mente conservan la tilde del adjetivo original si este la llevaba («fácil» -> «fácilmente»)", "Porque es una palabra aguda de cuatro sílabas", "Porque termina en vocal e"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0370",
        "question": "¿Cuál es la ortografía correcta de la palabra que designa una persona que no cree en Dios?",
        "options": ["Ateo", "Atéo", "Atheó"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0371",
        "question": "¿En cuál de las siguientes oraciones la palabra «quién» debe llevar tilde?",
        "options": ["No sé quién llamó a la puerta a medianoche (interrogativa indirecta).", "Quien mucho abarca poco aprieta.", "El chico con quien hablé es mi primo."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0372",
        "question": "¿Cuál es la grafía correcta del adjetivo que significa 'que carece de sabor o gusto'?",
        "options": ["Insípido", "Insipido", "Insipído"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0373",
        "question": "¿Qué palabra se escribe con hache intercalada según la normativa española?",
        "options": ["Almohada", "Almóada", "Almuhada"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0374",
        "question": "¿Por qué la palabra «heroico» no lleva tilde?",
        "options": ["Porque es una palabra llana terminada en vocal y las dos vocales oi forman un diptongo decreciente átono", "Porque es una excepción al hiato", "Porque procede del latín heros"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0375",
        "question": "¿Cuál es la grafía correcta de la palabra que designa una molestia o indigestión estomacal?",
        "options": ["Empacho", "Enpacho", "Empasho"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0376",
        "question": "¿Cuál de las siguientes palabras esdrújulas está correctamente acentuada?",
        "options": ["Cántaro", "Cantaro", "Cantaró"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },

    # --- DIFICULTADES Y TRAMPAS DEL IDIOMA (31 questions: es_0377 - es_0407) ---
    {
        "id": "es_0377",
        "question": "¿Cuál es la diferencia de significado entre los parónimos «lívido» y «libido»?",
        "options": ["«Lívido» significa amoratado o intensamente pálido por el miedo; «libido» alude al deseo o pulsión sexual", "«Lívido» es una bebida alcohólica; «libido» una planta medicinal", "Son dos formas sinónimas admitidas para la palidez facial"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0378",
        "question": "¿Qué error comete quien utiliza el verbo «preveer» en lugar de la forma castellana correcta?",
        "options": ["Confunde el verbo 'prever' (ver con anticipación, conjugado como ver) con 'proveer' (abastecer)", "Incurre en un arcaísmo medieval prohibido", "Comete una falta de concordancia en número"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0379",
        "question": "¿Qué significa el falso amigo del inglés «carpet» frente al español «carpeta»?",
        "options": ["En inglés «carpet» significa alfombra o moqueta; «carpeta» en español es el archivador de documentos", "En inglés significa techo; en español mesa de trabajo", "Ambas palabras designan exactamente el mismo objeto de oficina"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0380",
        "question": "¿Qué pleonasmo vicioso se aprecia en la locución «funcionario público»?",
        "options": ["Todo funcionario por definición legal ejerce una función en el sector público", "Los funcionarios no trabajan en oficinas", "Público solo se refiere a teatros y cines"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0381",
        "question": "¿Cuál es la distinción semántica entre «espiar» y «expiar»?",
        "options": ["«Espiar» significa observar con disimulo y secreto; «expiar» significa borrar las culpas o purgar una pena", "«Espiar» se refiere al campo; «expiar» a la aviación militar", "Son dos grafías equivalentes del mismo verbo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0382",
        "question": "¿Qué incorrección gramatical se produce al decir «A pesar que llovía, salimos a pasear»?",
        "options": ["La omisión indebida de la preposición 'de' en la locución correcta 'a pesar de que'", "El empleo del verbo en imperfecto", "El uso del conector adversativo"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0383",
        "question": "¿Qué significa el falso amigo inglés «fabric» en comparación con el español «fábrica»?",
        "options": ["«Fabric» en inglés significa tela, tejido o estructura; «fábrica» en español es el establecimiento industrial de producción", "«Fabric» significa ladrillo; «fábrica» tienda de ropa", "Son palabras completamente idénticas"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0384",
        "question": "¿Cuál es la diferencia precisa entre «absorber» y «absolver»?",
        "options": ["«Absorber» es atraer y retener un líquido o sustancia; «absolver» es declarar libre de culpa o castigo a un acusado", "«Absorber» significa perdonar un pecado; «absolver» secar una toalla", "No existe distinción alguna en el lenguaje científico"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0385",
        "question": "¿Por qué es redundante decir «mendrugo de pan duro»?",
        "options": ["Porque un mendrugo es específicamente un pedazo de pan duro o desechado", "Porque los mendrugos solo proceden de cereales tiernos", "Porque duro solo califica a las piedras"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0386",
        "question": "¿Qué error sintáctico comete quien dice «*Le vi a ella en el mercado» usando 'le' para femenino directo?",
        "options": ["Incurre en leísmo femenino (desaconsejado normativamente; lo correcto es 'la vi a ella')", "Incurre en loísmo arcaico", "Comete una falta de concordancia en número"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0387",
        "question": "¿Cuál es la distinción entre «acceder» y «exceder»?",
        "options": ["«Acceder» es entrar, consentir o tener paso a un lugar; «exceder» es sobrepasar un límite o medida", "«Acceder» significa sobrepasar la velocidad; «exceder» entrar a un edificio", "Son variantes de un mismo verbo latino"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0388",
        "question": "¿Qué significa el falso amigo inglés «collar» frente a la palabra española «collar»?",
        "options": ["En inglés «collar» suele referirse al cuello de una camisa o prenda; en español «collar» es el adorno que rodea el cuello", "En inglés significa pulsera; en español cinturón", "Tienen exactamente el mismo alcance semántico"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0389",
        "question": "¿Cuál es la diferencia entre «abertura» y «apertura»?",
        "options": ["«Abertura» es una hendidura o hueco físico en una superficie; «apertura» es el acto solemne de dar inicio a un evento o proceso", "«Abertura» se aplica a festivales; «apertura» a grietas de paredes", "Son dos palabras sinónimas intercambiables sin distinción"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0390",
        "question": "¿Qué pleonasmo encontramos en la frase «El camino se bifurca en dos direcciones»?",
        "options": ["Bifurcarse significa por definición dividirse en dos ramales (del latín bi- y furca)", "Los caminos no pueden dividirse", "Dos direcciones es un complemento de régimen incompatible"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0391",
        "question": "¿Qué incorrección gramatical se comete al decir «*Me acuerdo que cuando era niño...»?",
        "options": ["Queísmo: el verbo pronominal acordarse rige la preposición 'de' ('me acuerdo de que')", "Falta de correlación verbal en pretérito", "Uso incorrecto del pronombre 'me'"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0392",
        "question": "¿Cuál es la diferencia entre «injerencia» e «ingerencia»?",
        "options": ["«Injerencia» (con jota) es la intromisión ilícita en asuntos ajenos; «ingerencia» (con ge) alude a la acción de ingerir alimentos o bebidas", "Ambas se escriben con jota para cualquier significado", "«Injerencia» se refiere a medicina; «ingerencia» a política"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0393",
        "question": "¿Qué significa el falso amigo inglés «costume» frente al español «costumbre»?",
        "options": ["«Costume» en inglés significa disfraz, traje o vestuario teatral; «costumbre» en español es un hábito o tradición reiterada", "Significan exactamente lo mismo en sociología", "«Costume» significa cliente habitual"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0394",
        "question": "¿Cuál es la diferencia entre «carecer» y «adolecer»?",
        "options": ["«Carecer» es no tener algo; «adolecer» es tener o padecer un defecto, vicio o enfermedad determinada", "«Carecer» es tener en abundancia; «adolecer» envejecer", "No existe diferencia sémantica en el uso culto"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0395",
        "question": "¿Qué pleonasmo encontramos en la expresión «Divisar a lo lejos un barco en el horizonte»?",
        "options": ["El verbo 'divisar' significa percibir algo distante o a lo lejos con la vista", "Los barcos solo navegan cerca de la costa", "Horizonte no admite complementos preposicionales"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0396",
        "question": "¿Por qué es incorrecto decir «*Han habido muchos problemas» en lugar de «Ha habido muchos problemas»?",
        "options": ["Porque el verbo haber en su uso existencial impersonal no tiene sujeto y debe permanecer siempre en singular", "Porque el participio 'habido' es irregular", "Porque problemas es un sustantivo incontable"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0397",
        "question": "¿Cuál es la diferencia entre «inerme» y «desarmado» frente a «inerte»?",
        "options": ["«Inerme» es quien carece de armas o defensas físicas; «inerte» es la materia inanimada o desprovista de movimiento y reacción", "«Inerme» se aplica a metales; «inerte» a soldados", "Son parónimos con idéntico significado en física"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0398",
        "question": "¿Qué significa el falso amigo inglés «deception» frente al español «decepción»?",
        "options": ["«Deception» en inglés significa engaño, fraude o impostura; «decepción» en español es desilusión o desengaño afectivo", "«Deception» significa alegría; «decepción» premio", "Ambas palabras son sinónimas perfectas de tristeza"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0399",
        "question": "¿Qué error sintáctico comete quien dice «*Bajo mi punto de vista»?",
        "options": ["Es un calco galicado; las locuciones castellanas correctas son 'desde mi punto de vista' o 'a mi juicio'", "Usa indebidamente un sustantivo abstracto", "Confunde el adverbio bajo con el adjetivo"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0400",
        "question": "¿Cuál es la diferencia semántica entre «flagrante» y «fragante»?",
        "options": ["«Flagrante» significa tan evidente y manifiesto que no admite duda (ej: delito flagrante); «fragante» que despide un perfume suave", "«Flagrante» es aromático; «fragante» ilegal", "Son dos grafías correctas del mismo adjetivo botánico"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0401",
        "question": "¿Qué pleonasmo encontramos en la expresión «Volver a reanudar las conversaciones de paz»?",
        "options": ["'Reanudar' ya significa retomar o volver a empezar algo que se había interrumpido", "Las conversaciones no pueden reanudarse dos veces", "La paz excluye el diálogo diplomático"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0402",
        "question": "¿Qué error se comete al decir «*A nivel de empresa» para significar 'en el ámbito de la empresa'?",
        "options": ["Un uso abusivo y desaconsejado de la locución 'a nivel de', que solo debe emplearse para expresar altura física o jerarquía", "Una falta de concordancia de género", "La omisión de un artículo indefinido"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0403",
        "question": "¿Cuál es el significado del falso amigo inglés «sympathetic» frente al español «simpático»?",
        "options": ["«Sympathetic» en inglés significa comprensivo, empático o compasivo; «simpático» en español es agradable, gracioso o atrayente", "«Sympathetic» significa antipático; «simpático» educado", "Son términos con idéntico campo semántico"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0404",
        "question": "¿Cuál es la diferencia entre «competer» y «competir»?",
        "options": ["«Competer» significa corresponder, incumbir o pertenecer a alguien por derecho o deber; «competir» es luchar o rivalizar", "«Competer» significa disputar un trofeo deportivo; «competir» tener pereza", "No existe diferencia gramatical entre ambos verbos"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0405",
        "question": "¿Qué pleonasmo encontramos en la frase «Una breve síntesis de los hechos»?",
        "options": ["Una síntesis es por su propia naturaleza la exposición abreviada o compendiada de un asunto", "Los hechos no admiten resúmenes cortos", "Breve solo califica a poemas métricos"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0406",
        "question": "¿Por qué es incorrecto decir «*El equipo al completo»?",
        "options": ["Porque la locución adverbial castellana correcta y consagrada es 'por completo' o el adjetivo 'el equipo completo'", "Porque equipo es un sustantivo colectivo", "Porque completo no admite preposiciones"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0407",
        "question": "¿Cuál es la diferencia entre «reclamar» e «inclamar» frente a «aclamar»?",
        "options": ["«Aclamar» es aplaudir o proclamar con entusiasmo público a alguien; «reclamar» es exigir o pedir un derecho vulnerado", "«Aclamar» es insultar; «reclamar» festejar", "Son sinónimos estrictos en derecho procesal"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },

    # --- VOCABULARIO Y REGISTROS DE LA LENGUA (31 questions: es_0408 - es_0438) ---
    {
        "id": "es_0408",
        "question": "¿Qué cualidad describe el adjetivo culto «atrabiliario»?",
        "options": ["De genio desabrido, colérico, melancólico y de trato áspero y agriado", "Divertido, alegre y que cuenta anécdotas festivas", "Generoso y caritativo con los menesterosos"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0409",
        "question": "¿Qué palabra del registro coloquial designa la cama o lugar para dormir en el argot popular?",
        "options": ["La piltra (o el sobre)", "El lecho nupcial", "El tálamo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0410",
        "question": "¿Qué significa el adjetivo literario «inmarcesible»?",
        "options": ["Que no se puede marchitar, eterno, incorruptible y que conserva siempre su lozanía", "Que se pudre con facilidad por la humedad", "Que carece de aroma floral"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0411",
        "question": "¿Cuál es el significado del término culto «cicatero»?",
        "options": ["Mezquino, ruin, que escatima lo que debe dar o gastar con extrema tacañería", "Valiente en la batalla", "Hábil en el manejo de armas blancas"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0412",
        "question": "¿Qué cualidad define a una persona «prolija» al redactar un informe?",
        "options": ["Larga, dilatada, excesivamente cuidadosa y minuciosa en los detalles hasta resultar pesada", "Rápida y descuidada en la ortografía", "Incapaz de redactar frases coherentes"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0413",
        "question": "¿Qué raíz griega significa «sonido» o «voz» en vocablos como 'micrófono' o 'fonética'?",
        "options": ["Fono-", "Foto-", "Fito-"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0414",
        "question": "¿Qué registro de la lengua encontramos en la frase «Aqueste hidalgo preclaro mora en un solar vetusto»?",
        "options": ["Culto arcaizante o literario solemne", "Coloquial urbano", "Jergal delictivo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0415",
        "question": "¿Qué significa el adjetivo culto «execrable»?",
        "options": ["Digno de reprobación moral absoluta, abominable y condenable", "Excelente y digno de grandes elogios", "Muy agradable al paladar"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0416",
        "question": "¿Cuál es el antónimo exacto de «acendrado» cuando califica a la lealtad o la virtud?",
        "options": ["Manchado (o turbio, impuro)", "Inmaculado", "Puro"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0417",
        "question": "¿Qué significa la palabra «denuedo» en un contexto de hazañas militares o deportivas?",
        "options": ["Bravura, intrepidez, esfuerzo y valor resuelto ante la dificultad", "Cobardía vergonzosa ante el peligro", "Falta de entrenamiento físico"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0418",
        "question": "¿Qué significa el adjetivo «estólido»?",
        "options": ["Falto de razón, tonto, insensato o desprovisto de agudeza mental", "Sólido y resistente a los impactos", "Elegante y bien vestido"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0419",
        "question": "¿Qué elemento compositivo griego significa «amor» o «afición» en voces como 'filosofía' o 'filantropía'?",
        "options": ["Filo- / -filia", "Fobo- / -fobia", "Fono- / -fonía"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0420",
        "question": "¿Cuál es el término coloquial utilizado en España para referirse al automóvil o vehículo propio?",
        "options": ["La tartana (o la carraca, el buga)", "La cuadriga", "La calesa"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0421",
        "question": "¿Qué significa el adjetivo culto «nefando»?",
        "options": ["Indigno, torpe de que se hable de ello, que causa repugnancia u horror ético", "Muy brillante y lleno de luz", "Lleno de ingenuidad juvenil"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0422",
        "question": "¿Cuál es el antónimo de la palabra «belicoso»?",
        "options": ["Pacífico (o conciliador)", "Guerrero", "Peleón"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0423",
        "question": "¿Qué cualidad describe a un individuo calificado de «zalamero»?",
        "options": ["Que hace demostraciones de cariño afectadas, empalagosas y zalameras para conseguir algo", "Que habla siempre con tono amenazante", "Que viste ropas viejas y desgastadas"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0424",
        "question": "¿Qué significa el término «concupiscencia»?",
        "options": ["Apetito desordenado de los deleites carnales y bienes terrenales", "Fervor religioso en la oración", "Generosidad con los pobres"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0425",
        "question": "¿Qué palabra del registro coloquial significa 'beber alcohol en exceso' en reuniones juveniles en España?",
        "options": ["Pimplar (o trasegar)", "Paladear", "Libar"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0426",
        "question": "¿Qué describe a una persona «sibarita»?",
        "options": ["Aficionada al lujo refinado, la buena mesa y los placeres sensoriales selectos", "Dedicada a la vida ascética y solitaria en el desierto", "Que desprecia cualquier manifestación artística"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0427",
        "question": "¿Qué raíz griega significa «vida» en palabras como 'biología', 'biografía' o 'biósfera'?",
        "options": ["Bio-", "Bario-", "Biso-"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0428",
        "question": "¿Qué significa el adjetivo culto «sempiterno»?",
        "options": ["Que durará siempre, perpetuo y que habiendo tenido principio no tendrá fin", "Que dura escasos minutos", "Que cambia de aspecto cada estación"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0429",
        "question": "¿Cuál es el sinónimo culto y formal del sustantivo común «engaño»?",
        "options": ["Dolo (o falacia, ardid)", "Timo", "Camelo"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0430",
        "question": "¿Qué cualidad define a una persona «parca» en el comer o en el hablar?",
        "options": ["Sobria, moderada, escasa y muy medida en sus acciones o palabras", "Ruidosa y desmedida", "Orgullosa de sus riquezas"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0431",
        "question": "¿Qué palabra del registro coloquial significa 'persona astuta o pícara' en el habla cotidiana?",
        "options": ["Un lince (o un pájaro)", "Un memo", "Un zoquete"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0432",
        "question": "¿Qué significa el adjetivo «ubícuo»?",
        "options": ["Que está presente en todas partes al mismo tiempo (omnipresente)", "Que habita exclusivamente en los polos", "Que carece de domicilio fijo"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0433",
        "question": "¿Qué prefijo griego significa «antiguo» en términos como 'arqueología' o 'arcaico'?",
        "options": ["Arqueo- / Arcaico", "Antro-", "Astro-"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0434",
        "question": "¿Qué significa el término culto «epítome»?",
        "options": ["Resumen, compendio o representación condensada de una obra o doctrina extensa", "Monumento fúnebre erigido en honor a un rey", "Poema épico de doce cantos"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0435",
        "question": "¿Cuál es el antónimo del adjetivo «afable»?",
        "options": ["Arisco (o intratable, adusto)", "Cordial", "Bondadoso"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0436",
        "question": "¿Qué significa el adjetivo «vetusto» aplicado a un caserón o ciudad?",
        "options": ["Muy antiguo, desvencijado o de prolongada edad", "Moderno y recién construido", "Pintado con colores chillones"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0437",
        "question": "¿Qué término coloquial designa un fracaso total o descalabro inesperado en España?",
        "options": ["Un fiasco (o una pifia, un batacazo)", "Un pelotazo", "Un campanazo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0438",
        "question": "¿Qué significa la palabra culta «ignominia»?",
        "options": ["Afrenta pública humillante, deshonor o vergüenza profunda infligida a alguien", "Fama ilustre cantada por poetas", "Tratado de alianza militar"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulario y Registros de la lengua"
    },

    # --- FIGURAS RETÓRICAS Y ESTILÍSTICA (31 questions: es_0439 - es_0469) ---
    {
        "id": "es_0439",
        "question": "¿Qué figura retórica consiste en repetir una o varias palabras al final de versos o frases consecutivas?",
        "options": ["Epífora (o epístrofe)", "Anáfora", "Asíndeton"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0440",
        "question": "En el célebre verso de Quevedo «Érase un hombre a una nariz pegado», ¿qué figura de exageración hiperbólica descollante se utiliza?",
        "options": ["Hipérbole caricaturesca", "Lítote", "Eufemismo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0441",
        "question": "¿Qué figura retórica consiste en empezar un verso con la misma palabra con la que terminó el anterior («La plaza tiene una torre, / la torre tiene un balcón»)?",
        "options": ["Anadiplosis (o concatenación)", "Epanadiplosis", "Calambur"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0442",
        "question": "En «Verde que te quiero verde» de Lorca, ¿qué figura consiste en comenzar y terminar el mismo verso con idéntico vocablo?",
        "options": ["Epanadiplosis", "Anáfora", "Hipérbaton"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0443",
        "question": "¿Qué figura retórica de juego de palabras consiste en agrupar las sílabas de una o más palabras de modo que cambie totalmente su significado («Si el Rey no muere, el reino muere»)?",
        "options": ["Calambur", "Paronomasia", "Aliteración"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0444",
        "question": "En «Caminante, no hay camino, / se hace camino al andar» (Machado), ¿qué figura repite una misma raíz léxica en distintas formas gramaticales?",
        "options": ["Políptoton (o polípote)", "Oxímoron", "Zeugma"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0445",
        "question": "¿Qué figura retórica consiste en coordinar varios elementos que dependen de una sola palabra que no se repite («Por ti la verde hierba, el fresco viento, el blanco lirio y colorada rosa»)?",
        "options": ["Zeugma", "Anacoluto", "Hipérbaton"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0446",
        "question": "En «La primavera besaba suavemente la arboleda», ¿qué figura dota a una estación del año de labios y ternura humana?",
        "options": ["Personificación", "Metonimia", "Sinécdoque"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0447",
        "question": "¿Qué figura consiste en sustituir el nombre de una persona o cosa por una cualidad destacada suya (ej: «El Sabio» para referirse a Alfonso X)?",
        "options": ["Antonomasia", "Metonimia", "Paráfrasis"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0448",
        "question": "En «El calor de su mirada congeló mis esperanzas», ¿qué figura contrapone sensorial y conceptualmente dos términos?",
        "options": ["Antítesis", "Aliteración", "Pleonasmo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0449",
        "question": "¿Qué figura retórica consiste en la ruptura de la coherencia gramatical en la estructura de una oración («Los estudiantes, cada uno presentó su trabajo a tiempo»)?",
        "options": ["Anacoluto", "Hipérbaton", "Asíndeton"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0450",
        "question": "En «El rugido de los motores despertó a la ciudad dormida», ¿qué figura identifica el sonido de las máquinas con el grito de bestias?",
        "options": ["Metáfora", "Lítote", "Polisíndeton"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0451",
        "question": "¿Qué figura consiste en hacer una pregunta a la cual no se espera respuesta porque esta se sobreentiende con elocuencia («¿Acaso no sangramos si nos herís?»)?",
        "options": ["Pregunta retórica (o erotema)", "Dubitación", "Aporía"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0452",
        "question": "En «Escucho con los ojos a los muertos» (Quevedo), ¿qué figura cruza la percepción visual de la lectura con la auditiva del sonido?",
        "options": ["Sinestesia", "Hipérbole", "Quiasmo"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0453",
        "question": "¿Qué figura consiste en enumerar acumulativamente una serie de términos que culminan en un efecto de totalidad?",
        "options": ["Enumeración caótica o descriptiva", "Elipsis", "Antífrasis"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0454",
        "question": "En «Juró por el pan que comía», ¿qué figura metonímica designa el sustento vital a través del alimento más representativo?",
        "options": ["Sinécdoque de la especie por el género", "Metáfora pura", "Oxímoron"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0455",
        "question": "¿Qué figura consiste en atribuir a un sustantivo un adjetivo que lógicamente corresponde a otro elemento cercano («El anciano fumaba su pipa pensativa»)?",
        "options": ["Hipálage (o traslación de adjetivo)", "Metonimia", "Quiasmo"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0456",
        "question": "En «¡Oh muerte, que a todos igualas!», ¿qué figura apela directamente a una entidad abstracta o ausente?",
        "options": ["Apóstrofe", "Prosopografía", "Antítesis"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0457",
        "question": "¿Qué figura consiste en describir detalladamente las costumbres y el carácter moral de una persona en un texto?",
        "options": ["Etopeya", "Prosopografía", "Topografía"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0458",
        "question": "En «Oro parece, plata no es», ¿qué juego fónico y rítmico encierra la solución del acertijo en la propia frase?",
        "options": ["Calambur fonético", "Aliteración nasal", "Paradoja"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0459",
        "question": "¿Qué figura consiste en pintar con palabras un paisaje o lugar físico con gran vivacidad visual?",
        "options": ["Topografía", "Cronografía", "Etopeya"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0460",
        "question": "En «Tenía la piel blanca como la nieve y los labios rojos como la sangre», ¿qué recurso comparativo doble se aprecia?",
        "options": ["Símil o comparación doble", "Metáfora continuada", "Oxímoron"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0461",
        "question": "¿Qué figura consiste en fingir que el orador vacila entre varios términos o interpretaciones para conferir espontaneidad al discurso?",
        "options": ["Dubitación (o aporía oratoria)", "Anáfora", "Pleonasmo"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0462",
        "question": "En «El acero toledano relució bajo el sol del mediodía», ¿qué figura metonímica designa a la espada a través de su metal de forja?",
        "options": ["Metonimia de la materia por el objeto", "Símil poético", "Lítote"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0463",
        "question": "¿Qué figura consiste en repetir una misma idea bajo distintas construcciones sintácticas para grabarla en el auditorio?",
        "options": ["Paráfrasis retórica o amplificación", "Asíndeton", "Elipsis"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0464",
        "question": "En «La noche estrellada vestía su manto de terciopelo azul», ¿qué figura alegórica y personificadora se desenvuelve?",
        "options": ["Metáfora personificadora", "Hipérbole burlesca", "Antífrasis"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0465",
        "question": "¿Qué figura consiste en la atenuación de una expresión dura mediante la negación enfática de su contrario («No es precisamente un genio» para decir que es incompetente)?",
        "options": ["Lítote", "Oxímoron", "Pleonasmo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0466",
        "question": "En «En el silencio sólo se escuchaba / un susurro de abejas que sonaba» (Garcilaso), ¿qué aliteración sibilante imita el zumbido del insecto?",
        "options": ["Aliteración del fonema /s/", "Aliteración del fonema /r/", "Onomatopeya de percusión"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0467",
        "question": "¿Qué figura estilística combina la descripción física y moral de una persona en un solo retrato literario?",
        "options": ["Retrato (combinación de prosopografía y etopeya)", "Topografía", "Caricatura pura"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0468",
        "question": "En «Un fuego helado, una quemadura dulce», ¿qué doble figura contradictoria articula el verso amoroso?",
        "options": ["Oxímoron doble", "Metonimia continuada", "Asíndeton"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0469",
        "question": "¿Qué figura consiste en la eliminación de elementos de enlace o conjunciones para dotar de vértigo y dinamismo al ritmo poético?",
        "options": ["Asíndeton", "Polisíndeton", "Hipérbaton"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },

    # --- LITERATURA Y CULTURA LITERARIA (31 questions: es_0470 - es_0500) ---
    {
        "id": "es_0470",
        "question": "¿Quién es el autor de la inmortal comedia barroca «Fuenteovejuna» (1619), donde todo el pueblo asume solidariamente la muerte del Comendador tirano?",
        "options": ["Lope de Vega", "Pedro Calderón de la Barca", "Tirso de Molina"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0471",
        "question": "¿Qué poeta sevillano de la Generación del 98 compuso «Campos de Castilla» (1912) y «Soledades»?",
        "options": ["Antonio Machado", "Juan Ramón Jiménez", "Manuel Machado"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0472",
        "question": "¿En qué obra teatral de Tirso de Molina aparece por primera vez en la literatura universal el personaje mítico de Don Juan?",
        "options": ["El burlador de Sevilla y convidado de piedra", "El condenado por desconfiado", "Don Gil de las calzas verdes"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0473",
        "question": "¿Qué escritor colombiano ganó el Premio Nobel de Literatura en 1982 y es la figura más representativa del «realismo mágico»?",
        "options": ["Gabriel García Márquez", "Álvaro Mutis", "Jorge Isaacs"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0474",
        "question": "¿Quién escribió la obra poética ascético-mística cumbre del Renacimiento español «Cántico espiritual»?",
        "options": ["San Juan de la Cruz", "Fray Luis de León", "Santa Teresa de Jesús"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0475",
        "question": "¿Qué gran autor teatral neoclásico español del siglo XVIII escribió la comedia didáctica «El sí de las niñas» (1806) criticando los matrimonios concertados?",
        "options": ["Leandro Fernández de Moratín", "Gaspar Melchor de Jovellanos", "Félix María Samaniego"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0476",
        "question": "¿Qué poeta español recibió el Premio Nobel de Literatura en 1956 y es el creador de la célebre narración lírica «Platero y yo»?",
        "options": ["Juan Ramón Jiménez", "Vicente Aleixandre", "Jorge Guillén"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0477",
        "question": "¿Cuál es la obra picaresca satírica más conocida de Francisco de Quevedo, publicada en 1626?",
        "options": ["Historia de la vida del Buscón, llamado don Pablos", "El criticón", "La pícara Justina"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0478",
        "question": "¿Qué novela de Mario Vargas Llosa ambientada en el Colegio Militar Leoncio Prado de Lima supuso su consagración internacional en 1963?",
        "options": ["La ciudad y los perros", "La casa verde", "Pantaleón y las visitadoras"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0479",
        "question": "¿Qué poeta renacentista español toledano adaptó definitivamente el endecasílabo y las formas italianas a la métrica castellana junto a Boscán?",
        "options": ["Garcilaso de la Vega", "Marqués de Santillana", "Jorge Manrique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0480",
        "question": "¿Qué poeta prerrenacentista del siglo XV compuso las conmovedoras «Coplas por la muerte de su padre»?",
        "options": ["Jorge Manrique", "Juan de Mena", "Íñigo López de Mendoza"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0481",
        "question": "¿Qué autor gallego escribió la trilogía novelesca «La forja de un rebelde» y relatos como «El ruedo ibérico»?",
        "options": ["Ramón María del Valle-Inclán", "Pío Baroja", "Wenceslao Fernández Flórez"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0482",
        "question": "¿Quién es el autor de las «Soledades» y de la «Fábula de Polifemo y Galatea», cumbre del culteranismo barroco?",
        "options": ["Luis de Góngora y Argote", "Francisco de Quevedo", "Baltasar Gracián"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0483",
        "question": "¿Qué escritora chilena alcanzó fama mundial con su primera novela «La casa de los espíritus» (1982)?",
        "options": ["Isabel Allende", "Marcela Serrano", "María Luisa Bombal"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0484",
        "question": "¿Qué novelista español del siglo XIX escribió la monumental novela por entregas «Fortunata y Jacinta» (1887)?",
        "options": ["Benito Pérez Galdós", "Juan Valera", "José María de Pereda"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0485",
        "question": "¿Qué dramaturgo barroco español jesuita escribió el tratado filosófico y alegórico «El Criticón» (1651-1657)?",
        "options": ["Baltasar Gracián", "Mateo Alemán", "Vicente Espinel"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0486",
        "question": "¿Qué poeta sevillano de la Generación del 27 es el autor de «La realidad y el deseo»?",
        "options": ["Luis Cernuda", "Pedro Salinas", "Vicente Aleixandre"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0487",
        "question": "¿Qué novela corta o fábula de Miguel de Cervantes incluye en sus «Novelas ejemplares» las peripecias de dos jóvenes granujas en Sevilla?",
        "options": ["Rinconete y Cortadillo", "El coloquio de los perros", "El licenciado Vidriera"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0488",
        "question": "¿Quién escribió el célebre drama romántico en verso «La conjuración de Venecia» y «El moro expósito»?",
        "options": ["Ángel de Saavedra, Duque de Rivas", "Antonio García Gutiérrez", "Juan Eugenio Hartzenbusch"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0489",
        "question": "¿Qué narrador mexicano escribió novelas fundamentales del 'Boom' como «La muerte de Artemio Cruz» (1962) y «Aura»?",
        "options": ["Carlos Fuentes", "Juan Rulfo", "Elena Poniatowska"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0490",
        "question": "¿Qué poeta gallega del siglo XIX escribió en lengua castellana «En las orillas del Sar» y es figura esencial del Rexurdimento?",
        "options": ["Rosalía de Castro", "Carolina Coronado", "Concepción Arenal"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0491",
        "question": "¿Quién fue el principal representante de los artículos de costumbres y la sátira política del Romanticismo español con «Vuelva usted mañana»?",
        "options": ["Mariano José de Larra («Fígaro»)", "Ramón de Mesonero Romanos", "Serafín Estébanez Calderón"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0492",
        "question": "¿Qué poeta cubano, héroe de la independencia de su patria, escribió los «Versos sencillos» («Yo soy un hombre sincero...»)?",
        "options": ["José Martí", "Nicolás Guillén", "José Lezama Lima"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0493",
        "question": "¿Qué dramaturgo español obtuvo el Premio Nobel de Literatura en 1922 y compuso obras como «Los intereses creados»?",
        "options": ["Jacinto Benavente", "José Echegaray", "Carlos Arniches"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0494",
        "question": "¿En qué obra teatral de Federico García Lorca la matriarca impone un luto riguroso de ocho años a sus cinco hijas encerradas en la casa?",
        "options": ["La casa de Bernarda Alba", "Yerma", "Doña Rosita la soltera"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0495",
        "question": "¿Qué escritor guatemalteco ganó el Premio Nobel de Literatura en 1967 y denunció las dictaduras en «El señor Presidente»?",
        "options": ["Miguel Ángel Asturias", "Augusto Monterroso", "Eduardo Galeano"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0496",
        "question": "¿Qué forma poética popular de la tradición oral hispánica se compone de un número indeterminado de versos octosílabos con rima asonante en los pares?",
        "options": ["El romance", "La redondilla", "El villancico"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0497",
        "question": "¿Quién escribió la célebre novela existencialista urbana de la posguerra española «Nada» (1945), ganadora del primer Premio Nadal?",
        "options": ["Carmen Laforet", "Ana María Matute", "Carmen Martín Gaite"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0498",
        "question": "¿Qué gran novelista gallego ganó el Premio Nobel de Literatura en 1989 y compuso «La colmena» y «La familia de Pascual Duarte»?",
        "options": ["Camilo José Cela", "Gonzalo Torrente Ballester", "Miguel Delibes"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0499",
        "question": "¿Qué escritor vallisoletano es el entrañable creador de obras maestras como «El camino», «Cinco horas con Mario» y «Los santos inocentes»?",
        "options": ["Miguel Delibes", "Ignacio Aldecoa", "Rafael Sánchez Ferlosio"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0500",
        "question": "¿Quién escribió el inmortal poema alegórico medieval «Laberinto de Fortuna» (o «Las trescientas») en coplas de arte mayor?",
        "options": ["Juan de Mena", "Gonzalo de Berceo", "Alfonso X el Sabio"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literatura y Cultura literaria"
    }
]

def main():
    with open('questions/languages/spanish.json', 'r', encoding='utf-8') as f:
        data = json.load(f)

    existing_ids = {q['id'] for q in data}
    existing_texts = {q['question'].strip().lower() for q in data}

    for i, q in enumerate(new_questions):
        target_pos = (len(data) + i) % 3
        correct_opt = q['options'][q['answer']]
        distractors = [opt for idx, opt in enumerate(q['options']) if idx != q['answer']]
        new_opts = [None, None, None]
        new_opts[target_pos] = correct_opt
        d_idx = 0
        for slot in range(3):
            if slot != target_pos:
                new_opts[slot] = distractors[d_idx]
                d_idx += 1
        q['options'] = new_opts
        q['answer'] = target_pos

        assert q['id'] not in existing_ids, f"Duplicate ID: {q['id']}"
        assert q['question'].strip().lower() not in existing_texts, f"Duplicate question text: {q['question']}"
        assert len(q['options']) == 3, f"Question {q['id']} must have exactly 3 options"
        assert 0 <= q['answer'] <= 2, f"Invalid answer index in {q['id']}"
        assert q['difficulty'] in ['easy', 'medium', 'hard', 'expert'], f"Invalid difficulty in {q['id']}"
        assert q['category'], f"Missing category in {q['id']}"
        for opt in q['options']:
            assert opt.strip(), f"Empty option in {q['id']}"
        for marker in ['Situación #', 'Caso #', 'Variante #', 'Template #']:
            assert marker not in q['question'], f"Template marker in {q['id']}"

        existing_ids.add(q['id'])
        existing_texts.add(q['question'].strip().lower())

    data.extend(new_questions)

    with open('questions/languages/spanish.json', 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=2)

    print(f"Batch 02 appended successfully! Total in spanish.json: {len(data)}")

if __name__ == '__main__':
    main()
