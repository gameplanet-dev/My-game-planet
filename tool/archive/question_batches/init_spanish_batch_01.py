# -*- coding: utf-8 -*-
"""
Batch 01: Questions es_0001 to es_0250 (250 genuine Spanish questions)
Categories:
- Habilidades de comunicación: 32 questions (es_0001 - es_0032)
- Modismos y Proverbios: 32 questions (es_0033 - es_0064)
- Gramática y Sintaxis: 31 questions (es_0065 - es_0095)
- Ortografía y Acentuación: 31 questions (es_0096 - es_0126)
- Dificultades y Trampas del idioma: 31 questions (es_0127 - es_0157)
- Vocabulario y Registros de la lengua: 31 questions (es_0158 - es_0188)
- Figuras retóricas y Estilística: 31 questions (es_0189 - es_0219)
- Literatura y Cultura literaria: 31 questions (es_0220 - es_0250)
Total: 250 questions
"""

import json

batch_01 = [
    # --- HABILIDADES DE COMUNICACIÓN (32 questions: es_0001 - es_0032) ---
    {
        "id": "es_0001",
        "question": "En el ámbito de la comunicación profesional, ¿qué define fundamentalmente a la «escucha activa»?",
        "options": ["Escuchar con atención plena, reformulando las ideas del interlocutor sin juzgar", "Esperar el turno para rebatir de inmediato los argumentos del otro", "Tomar notas literales y estenográficas sin mirar al hablante"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0002",
        "question": "Según el modelo de negociación de la Escuela de Harvard, ¿qué significa el término «MAAN» (o BATNA en inglés)?",
        "options": ["La mejor alternativa posible en caso de no alcanzar un acuerdo en la negociación", "El monto económico máximo aprobado para el presupuesto del proyecto", "La primera concesión que el vendedor está obligado a realizar"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0003",
        "question": "¿Qué actitud corporal transmite mayor seguridad y disposición receptiva al hablar en público?",
        "options": ["Postura erguida, hombros relajados y palmas visibles hacia el auditorio", "Brazos firmemente cruzados sobre el pecho y mirada fija en el suelo", "Cuerpo apoyado en un solo pie con las manos metidas en los bolsillos"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0004",
        "question": "En la técnica asertiva del «disco rayado», ¿cuál es la conducta adecuada ante una insistencia injustificada?",
        "options": ["Repetir con calma y serenidad el propio punto de vista o negativa sin enredarse en justificaciones excesivas", "Levantar la voz progresivamente hasta acallar al interlocutor", "Cambiar de opinión para evitar la incomodidad del momento"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0005",
        "question": "¿Cuál es el propósito principal de una «pregunta abierta» en una entrevista de trabajo?",
        "options": ["Permitir que el candidato elabore su respuesta y exponga su criterio en profundidad", "Obtener únicamente una respuesta monosilábica de 'sí' o 'no'", "Comprobar si el candidato recuerda de memoria fórmulas matemáticas"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0006",
        "question": "En la metodología de retroalimentación constructiva DESC, ¿qué representa la letra «E»?",
        "options": ["Expresar los sentimientos o el impacto personal que genera la conducta observada", "Exigir una compensación económica inmediata", "Eliminar al colaborador del equipo de trabajo"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0007",
        "question": "Dentro de la proxémica definida por Edward T. Hall, ¿qué distancia física caracteriza habitualmente a la zona interpersonal profesional?",
        "options": ["Entre 1,2 y 3,6 metros aproximadamente", "Menos de 45 centímetros", "Más de 10 metros"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0008",
        "question": "¿Qué efecto produce el «anclaje» en el transcurso de una negociación de precios?",
        "options": ["La primera cifra mencionada influye desproporcionadamente en las ofertas y contraofertas posteriores", "El cierre inmediato y automático del contrato mercantil", "La anulación de todas las cláusulas de garantía del acuerdo"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0009",
        "question": "¿Cuál es la mejor estrategia para gestionar una objeción agresiva formulada por un cliente irritado?",
        "options": ["Escuchar activamente sin interrumpir, validar su malestar y proponer alternativas de resolución", "Responder con el mismo tono hostil para defender el prestigio de la empresa", "Ignorar las palabras del cliente y colgar el teléfono de inmediato"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de communication"
    },
    {
        "id": "es_0010",
        "question": "En la retórica clásica de Aristóteles, ¿a qué alude el componente persuasivo denominado «Ethos»?",
        "options": ["A la credibilidad, integridad moral y reputación del orador ante el público", "A la apelación emocional y emotiva hacia las pasiones del oyente", "Al rigor lógico de las pruebas y silogismos racionales"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0011",
        "question": "¿Qué fórmula epistolar de despedida es la más recomendable para una carta formal dirigida a una alta autoridad institucional?",
        "options": ["Sin otro particular, le saluda atentamente.", "Un abrazo muy fuerte y nos vemos pronto.", "Saludos cordiales de mi parte."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0012",
        "question": "¿Qué describe el «efecto halo» en la evaluación interpersonal durante una entrevista?",
        "options": ["La tendencia a atribuir cualidades positivas globales a alguien basándose en una sola característica favorable observada", "La pérdida súbita de memoria debido al cansancio acumulado", "La preferencia por candidatos que comparten la misma nacionalidad"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0013",
        "question": "¿En qué consiste la técnica comunicativa del «banco de niebla» frente a una crítica provocadora?",
        "options": ["Aceptar serenamente la parte de verdad que pueda haber en la crítica sin adoptar una postura defensiva ni contraatacar", "Fingir no haber escuchado el comentario para desconcertar al otro", "Provocar una discusión acalorada para desviar la atención"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0014",
        "question": "En la estructura clásica del discurso persuasivo, ¿cómo se denomina la sección introductoria destinada a captar la simpatía y atención del público?",
        "options": ["Exordio", "Peroración", "Refutación"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0015",
        "question": "¿Cuál es la función primordial del «parafraseo» en un proceso de mediación comunitaria?",
        "options": ["Verificar la comprensión exacta del mensaje y demostrar a las partes que han sido debidamente escuchadas", "Introducir nuevos temas polémicos en la conversación", "Dictar una sentencia judicial de cumplimiento obligatorio"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0016",
        "question": "En comunicación estratégica, ¿qué distingue a una cultura de «alto contexto» según los estudios antropológicos?",
        "options": ["Gran parte del significado se transmite a través del entorno implícito, las relaciones previas y el lenguaje no verbal", "Todo el significado debe expresarse obligatoriamente de forma literal, explícita y exhaustiva por escrito", "El rechazo absoluto al uso de cualquier tecnología digital de comunicación"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0017",
        "question": "¿Qué práctica resulta más eficaz para regular la ansiedad y el miedo escénico minutos antes de una conferencia?",
        "options": ["Realizar respiraciones diafragmáticas lentas y focalizar la atención en el valor del mensaje para el público", "Consumir abundantes bebidas estimulantes de alta graduación de cafeína", "Repasar a gran velocidad todo el guion sin levantar la vista de las notas"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0018",
        "question": "En el modelo de Jakobson, ¿qué función del lenguaje predomina en una frase como «¿Me escuchas bien al fondo de la sala?»?",
        "options": ["Función fática o de contacto", "Función poética o estética", "Función metalingüística"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0019",
        "question": "¿Por qué es aconsejable evitar el uso excesivo de jerga técnica especializada ante una audiencia multidisciplinar?",
        "options": ["Porque genera barreras de comprensión y desconecta a los oyentes que no dominan esa terminología", "Porque el código civil prohíbe el vocabulario científico en actos públicos", "Porque prolonga innecesariamente los aplausos del auditorio"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0020",
        "question": "En una reunión de toma de decisiones, ¿qué rol desempeña constructivamente el «abogado del diablo»?",
        "options": ["Cuestionar metódicamente las propuestas mayoritarias para identificar debilidades y evitar el pensamiento de grupo", "Bloquear de manera permanente cualquier intento de votación", "Representar jurídicamente a la empresa en litigios comerciales"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0021",
        "question": "¿Qué caracteriza a la asertividad frente a la pasividad y la agresividad?",
        "options": ["La capacidad de manifestar las propias opiniones y defender los derechos propios respetando los de los demás", "La imposición inflexible de los deseos personales a cualquier costo", "La sumisión incondicional a las demandas ajenas por temor al conflicto"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0022",
        "question": "¿Qué regla del modelo SMART ayuda a formular metas comunicativas operativas?",
        "options": ["Específico, Medible, Alcanzable, Relevante y con Límite de Tiempo", "Secreto, Militar, Acelerado, Rápido y Total", "Sencillo, Modesto, Aleatorio, Repetitivo y Tardío"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0023",
        "question": "En una presentación visual con diapositivas, ¿cuál es la pauta de diseño más recomendada?",
        "options": ["Priorizar esquemas claros y limitar el texto a ideas fuerza legibles", "Llenar cada pantalla de párrafos extensos en letra minúscula", "Utilizar fuentes tipográficas góticas de múltiples colores brillantes"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0024",
        "question": "¿Cuál es la función del «silencio estratégico» tras formular una propuesta decisiva en una mesa de negociación?",
        "options": ["Permitir que la otra parte procese la oferta y sienta la necesidad de emitir su postura razonada", "Provocar una situación incómoda para forzar la capitulación ajena", "Descansar la voz mientras se revisa el teléfono móvil"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0025",
        "question": "En el análisis transaccional de Eric Berne, ¿desde qué estado del Yo se responde de manera lógica, objetiva y desprovista de juicios morales exaltados?",
        "options": ["El estado Adulto", "El estado Padre Crítico", "El estado Niño Sumiso"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0026",
        "question": "¿Qué técnica de presentación oral comienza con una historia breve o caso real para ilustrar el mensaje central?",
        "options": ["Storytelling o narración estratégica", "Catarsis deductiva", "Discurso forense"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0027",
        "question": "¿Qué riesgo comunicativo entraña redactar correos electrónicos profesionales enteramente en letras mayúsculas?",
        "options": ["Suele interpretarse en la cultura digital como gritar o mostrar agresividad", "Provoca errores automáticos de envío en los servidores", "Obliga a los destinatarios a responder en el plazo de una hora"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0028",
        "question": "En la ventana de Johari, ¿qué área comprende aquello que nosotros conocemos sobre nosotros mismos pero ocultamos conscientemente a los demás?",
        "options": ["El área oculta o privada", "El área abierta o pública", "El área ciega"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0029",
        "question": "¿Qué beneficio aporta modular el tono y el ritmo de la voz al exponer un informe financiero extenso?",
        "options": ["Evita la monotonía, subraya los datos clave y mantiene despierto el interés de la audiencia", "Garantiza que nadie se atreva a formular objeciones técnicas", "Reduce a la mitad el tiempo real asignado a la reunión"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0030",
        "question": "¿Qué pauta es esencial al emitir una crítica constructiva a un miembro del equipo?",
        "options": ["Centrarse en las conductas observables y los hechos específicos, no en la identidad o valor de la persona", "Hacer comparaciones despectivas con otros compañeros de mayor antigüedad", "Emitir la advertencia en público para que sirva de escarmiento a todos"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0031",
        "question": "En la comunicación no violenta de Marshall Rosenberg, ¿cuál es el paso posterior a la observación objetiva de un hecho?",
        "options": ["Identificar y expresar los sentimientos que ese hecho suscita", "Exigir una disculpa formal ante un notario", "Presentar una demanda de conciliación sindical"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Habilidades de comunicación"
    },
    {
        "id": "es_0032",
        "question": "¿Qué papel juega el contacto visual equilibrado en una interacción interpersonal de negocios?",
        "options": ["Fomenta la confianza mutua, denota franqueza y permite calibrar la reacción del interlocutor", "Es considerado una falta de respeto en todas las culturas del mundo", "Es una técnica de hipnosis para obligar a firmar contratos"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Habilidades de comunicación"
    },

    # --- MODISMOS Y PROVERBIOS (32 questions: es_0033 - es_0064) ---
    {
        "id": "es_0033",
        "question": "¿Qué significa el modismo popular «costar un ojo de la cara»?",
        "options": ["Tener un precio extraordinariamente alto o desorbitado", "Sufrir una intervención médica de urgencia", "Perder un objeto valioso en un viaje"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0034",
        "question": "¿Cuál es el significado del refrán «A caballo regalado no se le mira el diente»?",
        "options": ["No se deben buscar defectos ni criticar las cosas que se reciben de forma gratuita", "Los caballos viejos requieren atención veterinaria periódica", "Siempre se debe exigir factura de compra de cualquier regalo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0035",
        "question": "¿Qué expresa la locución «dar en el clavo»?",
        "options": ["Acertar con exactitud en una conjetura, solución o juicio sobre un asunto", "Clavar un cuadro en la pared sin ayuda de nadie", "Lastimarse la mano al realizar una labor doméstica"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0036",
        "question": "¿Qué significa el refrán «Más vale pájaro en mano que ciento volando»?",
        "options": ["Es preferible asegurar una ganancia modesta pero cierta que perseguir promesas inciertas de mayor beneficio", "La ornitología es una actividad que requiere gran destreza", "Las oportunidades complejas siempre son superiores a las sencillas"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0037",
        "question": "¿Qué quiere decir la expresión «hacer la vista gorda»?",
        "options": ["Fingir no haber visto una falta o irregularidad cometida por otro, tolerándola deliberadamente", "Visitar periódicamente al oftalmólogo para una graduación", "Cerrar los ojos durante una siesta reparadora"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0038",
        "question": "¿Qué enseñanza transmite el refrán «En boca cerrada no entran moscas»?",
        "options": ["La discreción y la prudencia en el hablar previenen muchos problemas y malentendidos", "Es conveniente taparse la boca en épocas de frío intenso", "Las comidas al aire libre requieren una higiene rigurosa"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0039",
        "question": "¿Qué significa la locución coloquial «tirar la toalla»?",
        "options": ["Rendirse o abandonar definitivamente un empeño tras agotar las fuerzas o la paciencia", "Terminar de asearse en el cuarto de baño", "Lanzar objetos de tela durante una celebración festiva"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0040",
        "question": "¿Qué advierte el proverbio «Dime con quién andas y te diré quién eres»?",
        "options": ["Las compañías y amistades frecuentes reflejan la personalidad y las costumbres de un individuo", "Caminar en grupo mejora la salud cardiovascular de las personas", "Es aconsejable salir siempre acompañado por la noche"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0041",
        "question": "¿Qué quiere decir «ahogarse en un vaso de agua»?",
        "options": ["Acongojarse o abrumarse excesivamente ante una dificultad mínima o insignificante", "Beber líquidos con demasiada rapidez durante una comida", "Tener miedo a nadar en piscinas poco profundas"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0042",
        "question": "¿Cuál es la lección del proverbio «El que mucho abarca poco aprieta»?",
        "options": ["Quien emprende demasiadas tareas a la vez difícilmente logrará realizar ninguna con éxito", "Las personas de brazos largos tienen mayor fuerza muscular", "Es conveniente comprar provisiones al por mayor"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0043",
        "question": "¿Qué significa la frase hecha «poner el dedo en la llaga»?",
        "options": ["Señalar con precisión el punto exacto de un problema delicado o una verdad incómoda", "Curar una herida física con ungüentos medicinales", "Acusar falsamente a un inocente ante las autoridades"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0044",
        "question": "¿Qué significa el refrán «No por mucho madrugar amanece más temprano»?",
        "options": ["Las cosas tienen su propio curso natural y no se apresuran por impacientarse de antemano", "Dormir pocas horas es perjudicial para el rendimiento laboral", "El amanecer en invierno se retrasa notablemente"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0045",
        "question": "¿Qué quiere decir «irse por las ramas» en una conversación?",
        "options": ["Desviarse del tema central del diálogo para tratar asuntos accesorios o irrelevantes", "Practicar deportes de aventura en copas de árboles", "Olvidar por completo las palabras que se iban a decir"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0046",
        "question": "¿Qué expresa el refrán «A mal tiempo, buena cara»?",
        "options": ["Conviene afrontar las dificultades y adversidades de la vida con optimismo y entereza", "El pronóstico meteorológico influye en el estado anímico", "Es aconsejable protegerse el rostro del viento helado"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0047",
        "question": "¿Qué significa la expresión «empezar la casa por el tejado»?",
        "options": ["Comenzar una actividad o proyecto en un orden invertido y contrario a la lógica básica", "Contratar albañiles especializados en reformas de cubiertas", "Instalar paneles solares en una vivienda unifamiliar"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0048",
        "question": "¿Qué advierte el proverbio clásico «Cría cuervos y te sacarán los ojos»?",
        "options": ["La ingratitud de aquellos a quienes se ha beneficiado puede volverse destructiva contra el propio benefactor", "Las aves carroñeras constituyen un peligro para los cultivos agrícolas", "Es peligroso domesticar animales salvajes en el hogar"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0049",
        "question": "¿Qué significa «echar leña al fuego» de una disputa?",
        "options": ["Avivar la discordia o agravar una discusión con comentarios hirientes o provocaciones", "Preparar una fogata para calentarse en el bosque", "Aportar soluciones conciliadoras en una mesa de diálogo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0050",
        "question": "¿Qué significa el refrán popular «Ojos que no ven, corazón que no siente»?",
        "options": ["Las desgracias o deslealtades que se ignoran no producen sufrimiento emocional inmediato", "La pérdida de visión conduce a una pérdida de sensibilidad táctil", "Las cartas de amor deben leerse siempre con buena luz"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0051",
        "question": "¿Qué quiere decir la expresión «estar entre la espada y la pared»?",
        "options": ["Encontrarse en una encrucijada crítica donde cualquier alternativa elegida acarrea serios problemas", "Practicar esgrima en una sala de armas especializada", "Tener una discusión violenta con un vecino de escalera"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0052",
        "question": "¿Qué significa la locución «dar gato por liebre»?",
        "options": ["Engañar a alguien ofreciéndole con dolo una mercancía o servicio de inferior calidad a la pactada", "Servir comida vegetariana en un banquete oficial", "Comprar animales domésticos en una feria de pueblo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0053",
        "question": "¿Qué significa «dormirse en los laureles» tras una victoria inicial?",
        "options": ["Descuidarse, dejar de esforzarse y confiarse ciegamente en los triunfos conseguidos en el pasado", "Fabricar almohadas con hojas de plantas aromáticas", "Celebrar un campeonato deportivo en una fiesta multitudinaria"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0054",
        "question": "¿Cuál es el sentido del refrán «Zapatero, a tus zapatos»?",
        "options": ["Cada uno debe opinar y ocuparse únicamente de aquellas materias que realmente conoce y domina", "El calzado artesanal es de calidad superior al industrial", "Es obligatorio arreglar los zapatos antes de que se desgasten"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0055",
        "question": "¿Qué significa la frase «consultar con la almohada»?",
        "options": ["Tomarse un tiempo de reflexión y descanso nocturno antes de adoptar una decisión trascendental", "Padecer insomnio a causa de preocupaciones laborales", "Comprar ropa de cama de tejidos naturales"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0056",
        "question": "¿Qué enseña el adagio «Camarón que se duerme se lo lleva la corriente»?",
        "options": ["Quien se descuida, muestra indolencia o pierde la alerta en sus asuntos sufrirá graves perjuicios", "Los crustáceos marinos habitan en zonas de fuerte oleaje", "La pesca nocturna requiere el uso de redes especiales"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0057",
        "question": "¿Qué expresa la locución «matar dos pájaros de un tiro»?",
        "options": ["Resolver dos asuntos o alcanzar dos objetivos diferentes mediante una única acción ejecutada", "Practicar la caza deportiva con escopeta de perdigones", "Cometer una imprudencia que acarrea un doble castigo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0058",
        "question": "¿Qué significa el refrán «Agua que no has de beber, déjala correr»?",
        "options": ["No se debe interferir en asuntos o privilegios ajenos que uno mismo no va a aprovechar ni disfrutar", "El agua de los manantiales debe conservarse limpia y pura", "Hay que evitar el desperdicio de recursos hídricos en el hogar"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0059",
        "question": "¿Qué quiere decir «hacer castillos en el aire»?",
        "options": ["Formular proyectos ilusorios, fantásticos y sin base sólida en la realidad práctica", "Construir maquetas arquitectónicas suspendidas de cables", "Viajar con frecuencia en aviones comerciales de línea"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0060",
        "question": "¿Qué significa el proverbio «A quien madruga, Dios le ayuda»?",
        "options": ["La laboriosidad, la diligencia y la prontitud en el trabajo suelen verse coronadas por el éxito", "Las ceremonias religiosas se celebran a primera hora de la mañana", "Es conveniente despertarse antes del canto del gallo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0061",
        "question": "¿Qué expresa la expresión «cantar las cuarenta» a alguien?",
        "options": ["Decirle con claridad, energía y sin rodeos sus faltas, reproches o verdades a la cara", "Interpretar un cancionero tradicional de cuarenta coplas", "Cumplir cuatro décadas de vida laboral activa"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0062",
        "question": "¿Qué quiere decir la locución «poner los puntos sobre las íes»?",
        "options": ["Aclarar minuciosamente y con precisión todos los términos de una cuestión sin dejar dudas", "Acentuar correctamente los textos caligráficos escolares", "Revisar los signos de puntuación de un manuscrito"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0063",
        "question": "¿Qué significa el refrán «Perro ladrador, poco mordedor»?",
        "options": ["Quienes amenazan continuamente con gran estruendo rara vez llevan a cabo sus intimidaciones", "Los canes guardianes deben adiestrarse con severidad", "Las razas de perros pequeños ladran con mayor frecuencia"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },
    {
        "id": "es_0064",
        "question": "¿Qué quiere decir «tirar la casa por la ventana» en una celebración?",
        "options": ["Gastar dinero en exceso, con gran derroche y ostentación, para festejar un acontecimiento", "Deshacerse de muebles viejos arrojándolos a la calle", "Cambiar de domicilio de forma precipitada"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Modismos y Proverbios"
    },

    # --- GRAMÁTICA Y SINTAXIS (31 questions: es_0065 - es_0095) ---
    {
        "id": "es_0065",
        "question": "En la frase «La conferencia ___ en el auditorio central a las diez», ¿cuál es el verbo correcto y por qué?",
        "options": ["es (porque los acontecimientos o eventos se ubican temporal y espacialmente con el verbo ser)", "está (porque se trata de un lugar físico concreto)", "sea (porque expresa una hipótesis futura)"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0066",
        "question": "En la oración «Dudo que ellos ___ a tiempo para la reunión», ¿qué forma verbal es la gramaticalmente correcta?",
        "options": ["lleguen (presente de subjuntivo inducido por el verbo de duda)", "llegan (presente de indicativo)", "llegarán (futuro simple)"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0067",
        "question": "¿Cuál es la función sintáctica del pronombre «le» en la frase «Le entregué el informe al director»?",
        "options": ["Complemento indirecto duplicado", "Complemento directo", "Atributo del sujeto"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0068",
        "question": "¿Qué tipo de proposición subordinada se introduce mediante la conjunción «para que» en «Te llamo para que me informes»?",
        "options": ["Subordinada adverbial final", "Subordinada sustantiva de sujeto", "Subordinada consecutiva"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0069",
        "question": "En «Se venden apartamentos en este edificio», ¿qué estructura gramatical se está empleando?",
        "options": ["Pasiva refleja con concordancia entre el verbo y el sujeto paciente plural", "Impersonal refleja con complemento directo", "Voz reflexiva directa de los apartamentos"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0070",
        "question": "¿Cuál es la forma correcta del pretérito perfecto simple en 1.ª persona del singular del verbo «andar»?",
        "options": ["Anduve", "Andé", "Andaba"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0071",
        "question": "En la oración «Si tuviera suficiente capital, ___ esa empresa», ¿qué tiempo verbal completa adecuadamente la apódosis condicional?",
        "options": ["compraría (condicional simple)", "compraba (pretérito imperfecto)", "compraré (futuro simple)"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0072",
        "question": "En la frase «La mayoría de los votantes ___ a favor de la reforma», ¿cuál es la pauta de concordancia admitida por la RAE?",
        "options": ["Tanto el singular 'votó' como el plural 'votaron' son concordancias gramaticalmente válidas", "Únicamente es admisible el verbo en singular estricto", "Únicamente es admisible el verbo en plural"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0073",
        "question": "¿Cuál es la función del pronombre «se» en la frase «Ellos se escribieron cartas durante meses»?",
        "options": ["Pronombre recíproco en función de complemento indirecto", "Pronombre reflexivo directo", "Marca de pasiva refleja"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0074",
        "question": "¿Qué valor aspectual diferencia a «Caminaba por el parque» frente a «Caminó por el parque»?",
        "options": ["'Caminaba' expresa una acción imperfectiva no delimitada en su término; 'caminó' presenta la acción acabada y puntual", "'Caminaba' es futuro y 'caminó' es pasado", "No existe diferencia semántica en español"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0075",
        "question": "En «El libro que compraste ayer es excelente», ¿qué función sintáctica desempeña el relativo «que» dentro de su propia proposición?",
        "options": ["Complemento directo del verbo compraste", "Sujeto del verbo compraste", "Atributo del sujeto"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0076",
        "question": "¿Qué modo verbal debe emplearse tras la locución conjuntiva «a menos que»?",
        "options": ["Subjuntivo", "Indicativo", "Infinitivo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0077",
        "question": "¿Cuál es el participio irregular del verbo «imprimir» según la norma académica actual?",
        "options": ["Tanto 'impreso' como 'imprimido' son formas correctas y admitidas", "Únicamente 'impreso'", "Únicamente 'imprimido'"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0078",
        "question": "En la frase «Le entregué el libro a Pedro», si sustituimos ambos complementos por pronombres clíticos, ¿qué resultado se obtiene?",
        "options": ["Se lo entregué", "Le lo entregué", "Lo le entregué"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0079",
        "question": "¿Cuál es la 2.ª persona del plural del imperativo afirmativo del verbo «hacer» en el español peninsular estándar?",
        "options": ["Haced", "Hacen", "Hacer"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0080",
        "question": "En la oración «Juan es médico», ¿qué función sintáctica desempeña la palabra «médico»?",
        "options": ["Atributo", "Complemento directo", "Complemento predicativo del objeto"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0081",
        "question": "¿Qué clase de palabra es «bastante» en la oración «Ellos están bastante cansados»?",
        "options": ["Adverbio de cantidad invariable", "Pronombre indefinido", "Adjetivo determinativo"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0082",
        "question": "En la frase «Ayer me acordé ___ aquel viaje a Granada», ¿qué preposición rige el verbo pronominal 'acordarse'?",
        "options": ["de («acordarse de algo»)", "en", "a"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0083",
        "question": "¿Cuál es la 3.ª persona del plural del pretérito perfecto simple del verbo «conducir»?",
        "options": ["Condujeron", "Conducieron", "Condujieron"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0084",
        "question": "En la oración «Los soldados volvieron victoriosos de la batalla», ¿qué función cumple el adjetivo «victoriosos»?",
        "options": ["Complemento predicativo del sujeto", "Atributo", "Adyacente o epíteto directo"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0085",
        "question": "¿Qué tiempo verbal expresa anterioridad respecto a otra acción pasada en «Cuando llegó la policía, los ladrones ya ___»?",
        "options": ["Pretérito pluscuamperfecto (habían huido)", "Pretérito perfecto compuesto (han huido)", "Pretérito anterior (hubieron huido)"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0086",
        "question": "En la oración compuesta «Aunque llueva torrencialmente, saldremos al campo», ¿qué relación semántica establece la conjunción «aunque»?",
        "options": ["Concesión", "Causa", "Consecuencia"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0087",
        "question": "¿Cuál es la forma correcta del gerundio del verbo «leer»?",
        "options": ["Leyendo", "Leiendo", "Leendo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0088",
        "question": "En «El niño come una manzana», si transformamos la oración a la voz pasiva analítica regular, ¿qué obtenemos?",
        "options": ["Una manzana es comida por el niño", "Una manzana se come por el niño", "Una manzana fue comida por el niño"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0089",
        "question": "¿Qué función cumple el sintagma subrayado en «María compró una casa a su hermana»?",
        "options": ["Complemento indirecto", "Complemento circunstancial de destinatario", "Sujeto paciente"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0090",
        "question": "¿Cuál es el plural del pronombre relativo compuesto masculino «el cual»?",
        "options": ["Los cuales", "Los cual", "Los cualesquiera"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0091",
        "question": "En «No creo que ___ la verdad», ¿por qué se utiliza el subjuntivo «diga» tras la negación de 'creer'?",
        "options": ["Porque la negación de un verbo de opinión introduce incertidumbre o falta de aserción en la subordinada", "Porque todos los verbos en presente exigen subjuntivo", "Porque el sujeto es una tercera persona del singular"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0092",
        "question": "¿Cuál es el participio del verbo «morir»?",
        "options": ["Muerto", "Morido", "Muriente"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0093",
        "question": "En la frase «Se premió a los mejores estudiantes», ¿por qué no concuerda el verbo con 'los mejores estudiantes'?",
        "options": ["Porque se trata de una oración impersonal refleja introducida por la preposición 'a' ante personas", "Porque el sujeto paciente siempre va al final de la oración", "Porque el verbo premiar no admite plural en pasado"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0094",
        "question": "¿Cuál es la 1.ª persona del singular del presente de subjuntivo del verbo «caber»?",
        "options": ["Que yo quepa", "Que yo caba", "Que yo quepia"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Gramática y Sintaxis"
    },
    {
        "id": "es_0095",
        "question": "En «Llegamos cansados pero satisfechos», ¿qué tipo de nexo coordinante es la palabra «pero»?",
        "options": ["Conjunción adversativa", "Conjunción copulativa", "Conjunción disyuntiva"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Gramática y Sintaxis"
    },

    # --- ORTOGRAFÍA Y ACENTUACIÓN (31 questions: es_0096 - es_0126) ---
    {
        "id": "es_0096",
        "question": "¿Por qué la palabra «árbol» lleva tilde gráfica según las reglas generales de acentuación?",
        "options": ["Porque es una palabra llana (o grave) que termina en una consonante distinta de -n o -s", "Porque es una palabra esdrújula", "Porque contiene un diptongo creciente"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0097",
        "question": "¿En cuál de las siguientes oraciones la palabra «té» debe llevar tilde diacrítica obligatoria?",
        "options": ["Tomaremos una taza de té caliente por la tarde.", "Te aseguro que llegaré a tiempo.", "No te preocupes por ese detalle."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0098",
        "question": "¿Cuál es la grafía correcta del sustantivo que designa la acción de decidir entre dos opciones?",
        "options": ["Decisión", "Descisión", "Decición"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0099",
        "question": "¿Por qué las palabras esdrújulas como «música» o «teléfono» llevan tilde en español?",
        "options": ["Porque todas las palabras esdrújulas llevan tilde siempre, sin excepción", "Porque terminan en vocal átona", "Porque tienen más de tres sílabas métricas"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0100",
        "question": "¿Qué par de palabras ilustra adecuadamente la diferencia entre «rebelar» y «revelar»?",
        "options": ["«Rebelar» significa sublevarse o sublevar contra la autoridad; «revelar» significa descubrir un secreto", "«Rebelar» se refiere a fotografías; «revelar» a guerras civiles", "Son variantes gráficas de una misma palabra sin diferencia semántica"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0101",
        "question": "¿Cuál de las siguientes palabras contiene un hiato acentual formado por vocal abierta y vocal cerrada tónica?",
        "options": ["País", "Peine", "Pauta"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0102",
        "question": "¿Cuál es la forma correcta de escribir la palabra que designa a una persona que padece una anomalía visual?",
        "options": ["Miope", "Miópe", "Mioppe"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0103",
        "question": "¿En qué caso la palabra «sí» debe escribirse con tilde diacrítica?",
        "options": ["Cuando funciona como adverbio afirmativo o pronombre reflexivo de tercera persona", "Cuando funciona como conjunción condicional ('si vienes, te espero')", "Cuando designa la nota musical en una partitura"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0104",
        "question": "¿Cuál es la grafía correcta del adjetivo que significa 'que no se puede evitar'?",
        "options": ["Inevitable", "Inebitable", "Ynevitable"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0105",
        "question": "¿Por qué la palabra «examen» no lleva tilde, pero su plural «exámenes» sí la lleva?",
        "options": ["'Examen' es llana terminada en -n (no lleva tilde); 'exámenes' es esdrújula y las esdrújulas siempre llevan tilde", "'Examen' es una excepción arcaica de la RAE", "'Exámenes' lleva tilde por tener cuatro sílabas"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0106",
        "question": "¿Cuál es la ortografía correcta del sustantivo que designa un sentimiento de resentimiento o aversión?",
        "options": ["Rencor", "Rencór", "Rencorr"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0107",
        "question": "¿Qué oración emplea correctamente la palabra homófona «tubo» o «tuvo»?",
        "options": ["El fontanero reparó el tubo de cobre de la cañería.", "El fontanero reparó el tuvo de cobre de la cañería.", "El niño tubo miedo de la tormenta."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0108",
        "question": "¿Cuál es la forma correcta del prefijo «ex» según las normas ortográficas de la RAE de 2010 cuando precede a una sola palabra?",
        "options": ["Se escribe unido a la palabra base sin guion: 'expresidente', 'exministro'", "Se escribe siempre separado: 'ex presidente'", "Se escribe obligatoriamente con guion: 'ex-presidente'"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0109",
        "question": "¿Cuál de las siguientes palabras agudas debe llevar tilde gráfica?",
        "options": ["Canción (aguda terminada en -n)", "Reloj", "Papel"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0110",
        "question": "¿Qué regla rige la acentuación de los adverbios terminados en «-mente» como «rápidamente»?",
        "options": ["Conservan la tilde del adjetivo base del que proceden ('rápida' -> 'rápidamente')", "Pierden siempre la tilde por ser palabras sobresdrújulas", "Llevan tilde siempre en la penúltima sílaba"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0111",
        "question": "¿Cuál es la grafía correcta del verbo que significa 'hacer digerible un alimento o soportar con paciencia'?",
        "options": ["Digerir", "Dijerir", "Digerír"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0112",
        "question": "¿En cuál de las siguientes opciones la palabra «dé» debe llevar tilde diacrítica?",
        "options": ["Dígale que me dé el libro de historia (forma del verbo dar).", "El coche de mi hermano es nuevo.", "Vengo de la biblioteca."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0113",
        "question": "¿Cuál es la forma correcta de escribir la palabra que designa un recipiente hondo para guardar o preparar alimentos?",
        "options": ["Tazón", "Tasón", "Tassón"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0114",
        "question": "¿Por qué palabras como «ti» o «fe» no llevan tilde en español?",
        "options": ["Porque los monosílabos no llevan tilde por regla general, salvo los casos específicos de tilde diacrítica", "Porque son palabras de origen griego", "Porque terminan en vocal débil"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0115",
        "question": "¿Cuál es la ortografía correcta del verbo que significa 'hacer comestible un alimento mediante calor en agua'?",
        "options": ["Cocer (con c)", "Coser (con s)", "Cozer (con z)"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0116",
        "question": "¿Cuál de las siguientes palabras llanas debe llevar tilde gráfica?",
        "options": ["Césped (llana terminada en consonante distinta de -n o -s)", "Mesa", "Canto"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0117",
        "question": "¿Cuál es la forma correcta de escribir el adjetivo que significa 'que carece de afecto o interés'?",
        "options": ["Desafecto", "Desafeito", "Desafeto"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0118",
        "question": "¿En cuál de las siguientes frases la palabra «más» debe llevar tilde diacrítica?",
        "options": ["Quiero más tiempo para terminar el examen (adverbio de cantidad).", "Quería ir al cine, mas no tenía dinero (conjunción equivalente a pero).", "Dos mas dos son cuatro (en lenguaje matemático formal)."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0119",
        "question": "¿Cuál es la grafía correcta de la palabra que designa la acción de prohibir algo por ley?",
        "options": ["Prohibición (con hache intercalada y tilde en la o)", "Proibición", "Proivición"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0120",
        "question": "¿Cuál es la norma ortográfica de la RAE de 2010 respecto a la tilde en el adverbio «solo» y los pronombres demostrativos «este, ese, aquel»?",
        "options": ["La RAE prescribe no tildarlos nunca, ni siquiera en casos de ambigüedad, siendo opcional únicamente según criterios individuales muy restringidos", "Es obligatorio tildar siempre el adverbio sólo", "Los pronombres demostrativos deben llevar tilde siempre"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0121",
        "question": "¿Cuál es la grafía correcta del sustantivo que designa un aparato para medir la temperatura ambiental?",
        "options": ["Termómetro", "Termometro", "Thermométro"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0122",
        "question": "¿Qué palabra se escribe con «b» según las normas de ortografía?",
        "options": ["Escribir", "Herbir", "Serbir"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0123",
        "question": "¿Cuál es la forma correcta de escribir la palabra que designa el período de cien años?",
        "options": ["Siglo", "Ziclo", "Siclo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0124",
        "question": "¿Cuál de las siguientes palabras sobresdrújulas está correctamente acentuada?",
        "options": ["Cómpramelo", "Compramelo", "Compramélo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0125",
        "question": "¿Cuál es la grafía correcta del verbo que significa 'introducir agua o líquido en un cuerpo'?",
        "options": ["Hidratar", "Idratar", "Ydratar"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Ortografía y Acentuación"
    },
    {
        "id": "es_0126",
        "question": "¿Por qué la palabra «construido» no lleva tilde en español?",
        "options": ["Porque los diptongos formados por dos vocales cerradas distintas (ui, iu) siguen las reglas generales y 'construido' es una palabra llana terminada en vocal", "Porque es una excepción al hiato", "Porque contiene una consonante líquida"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Ortografía y Acentuación"
    },

    # --- DIFICULTADES Y TRAMPAS DEL IDIOMA (31 questions: es_0127 - es_0157) ---
    {
        "id": "es_0127",
        "question": "¿Cuál es la diferencia de significado entre «infringir» e «infligir»?",
        "options": ["«Infringir» significa quebrantar una ley o norma; «infligir» significa causar o imponer un daño o castigo", "«Infringir» se aplica a penas físicas; «infligir» al código de circulación", "Son variantes sinónimas intercambiables sin distinción jurídica"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0128",
        "question": "¿Qué error gramatical denominado «dequeísmo» se comete en una de las siguientes opciones?",
        "options": ["«Pienso de que deberíamos salir temprano» (el verbo pensar rige objeto directo sin preposición 'de')", "«Me alegro de que hayas venido a la fiesta»", "«Estoy seguro de que ganaremos el partido»"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0129",
        "question": "¿Qué significa el falso amigo del inglés «actually» en comparación con el español «actualmente»?",
        "options": ["«Actually» significa en realidad o de hecho; «actualmente» significa en el tiempo presente o en estos momentos", "«Actually» significa hoy mismo; «actualmente» significa en el pasado", "Son términos exactamente idénticos en ambas lenguas"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0130",
        "question": "¿Qué pleonasmo o redundancia viciosa se comete en la expresión «subir arriba al desván»?",
        "options": ["El verbo subir ya implica necesariamente la dirección ascendente hacia arriba", "El desván no puede ubicarse en un piso alto", "Arriba es un adjetivo calificativo incompatible"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0131",
        "question": "¿Cuál es la distinción precisa entre «actitud» y «aptitud»?",
        "options": ["«Actitud» es la disposición anímica o comportamiento; «aptitud» es la capacidad, idoneidad o destreza para algo", "«Actitud» se refiere a títulos académicos; «aptitud» a la simpatía personal", "No existe diferencia sémantica en el ámbito laboral"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0132",
        "question": "¿Qué fenómeno lingüístico dialectal consistente en usar «la» como complemento indirecto femenino se ilustra en «*La dije que viniera»?",
        "options": ["Laísmo (desaconsejado en la norma culta panhispánica)", "Leísmo de cortesía", "Loísmo etimológico"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0133",
        "question": "¿Cuál es el significado del falso amigo inglés «embarrassed» frente a la palabra española «embarazada»?",
        "options": ["«Embarrassed» significa avergonzado o apenado; «embarazada» se refiere a la gestación biológica", "«Embarrassed» significa furioso; «embarazada» alegre", "Ambas palabras significan mujer encinta"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0134",
        "question": "¿Cuál es la diferencia entre «perjuicio» y «prejuicio»?",
        "options": ["«Perjuicio» es un daño material o moral sufrido; «prejuicio» es un juicio u opinión preconcebida sin fundamento real", "«Perjuicio» es una demanda legal; «prejuicio» un fallo judicial", "Son dos formas de escribir el mismo concepto procesal"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0135",
        "question": "¿Qué error denominado «queísmo» se comete en una de las siguientes oraciones?",
        "options": ["«Me di cuenta que no tenía las llaves» (falta la preposición: debe decirse 'me di cuenta de que')", "«Pienso que tienes toda la razón»", "«Creo que mañana lloverá en la sierra»"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0136",
        "question": "¿Qué calco anglicado innecesario se desaconseja al usar «aplicar a un puesto» en lugar de las opciones castellanas tradicionales?",
        "options": ["Postularse, solicitar o aspirar a un puesto de trabajo", "Ordenar la oficina", "Rellenar la nómina salarial"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0137",
        "question": "¿Cuál es la distinción semántica entre «adolecer» y «carecer»?",
        "options": ["«Adolecer» significa padecer un defecto o enfermedad; «carecer» significa no tener o estar falto de algo necesario", "«Adolecer» significa ser adolescente; «carecer» envejecer", "Son sinónimos idénticos para indicar ausencia total de dinero"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0138",
        "question": "¿Qué pleonasmo innecesario encontramos en la frase «Un lapso de tiempo de tres meses»?",
        "options": ["La palabra 'lapso' ya significa por sí misma un período de tiempo transcurrido", "El tiempo no puede medirse en meses", "Tres meses es una duración excesiva para un lapso"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0139",
        "question": "¿Cuál es el significado del falso amigo inglés «sensible» en contraste con el español «sensible»?",
        "options": ["En inglés «sensible» significa sensato o razonable, mientras que en español significa receptivo o que siente fácilmente", "En inglés significa frío e insensible; en español simpático", "Ambas palabras son idénticas en significado y uso"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0140",
        "question": "¿Cuál es la diferencia entre «inerme» e «inerte»?",
        "options": ["«Inerme» significa desarmado o sin defensas; «inerte» significa sin movimiento o inactivo", "«Inerme» significa dormido; «inerte» valiente", "Son parónimos que designan metales preciosos"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0141",
        "question": "¿Por qué es redundante la expresión «testigo presencial del accidente»?",
        "options": ["Porque un testigo es por definición la persona que presencia o presencia directamente un hecho", "Porque los testigos de accidentes no prestan declaración judicial", "Porque 'presencial' solo se aplica a clases universitarias"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0142",
        "question": "¿Cuál es la postura de la Real Academia Española sobre el «leísmo de persona masculina singular» (ej: «A Juan le vi en el parque»)?",
        "options": ["Está admitido y considerado aceptable en la norma culta, aunque se prefiera el uso de 'lo'", "Está taxativamente prohibido y penado gramaticalmente", "Es obligatorio en todos los países hispanohablantes"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0143",
        "question": "¿Qué significa el falso amigo inglés «preservative» frente a la palabra española «preservativo»?",
        "options": ["«Preservative» en inglés significa conservante químico alimentario; «preservativo» en español es un profiláctico anticonceptivo", "Significan exactamente lo mismo en medicina", "«Preservative» significa monumento histórico"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0144",
        "question": "¿Cuál es la diferencia precisa entre «bimensual» y «bimestral»?",
        "options": ["«Bimensual» significa que ocurre dos veces al mes; «bimestral» significa que ocurre cada dos meses", "«Bimensual» es cada dos años; «bimestral» cada dos semanas", "Son variantes de un mismo término comercial sin distinción"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0145",
        "question": "¿Qué error sintáctico comete quien dice «Habían muchas personas en la manifestación»?",
        "options": ["Usa en plural el verbo 'haber' cuando funciona como impersonal con complemento directo singular o plural ('había muchas personas')", "Omite el sujeto agente explícito", "Confunde el verbo haber con el verbo tener"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0146",
        "question": "¿Qué redundancia encontramos en la frase «Una pequeña réplica exacta del cuadro»?",
        "options": ["Una réplica por definición ya es una copia exacta de una obra", "Los cuadros no pueden reproducirse a menor escala", "Pequeña no puede calificar a un sustantivo femenino"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0147",
        "question": "¿Cuál es el significado del falso amigo inglés «eventually» frente al español «eventualmente»?",
        "options": ["«Eventually» en inglés significa al final, finalmente o con el tiempo; «eventualmente» en español significa de manera incierta o fortuita", "«Eventually» significa inmediatamente; «eventualmente» nunca", "Son sinónimos perfectos en la ciencia estadística"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0148",
        "question": "¿Cuál es la diferencia entre «abrogar» y «derogar» en derecho?",
        "options": ["«Abrogar» anula totalmente una ley; «derogar» suprime o modifica solo una parte de ella", "«Abrogar» crea nuevas leyes; «derogar» las archiva en bibliotecas", "No existe diferencia procesal alguna en el código legislativo"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0149",
        "question": "¿Por qué es incorrecto decir «a grosso modo» con la preposición 'a'?",
        "options": ["Porque la locución latina original es 'grosso modo' (sin preposición), significando aproximadamente o a grandes rasgos", "Porque 'grosso' debe concordar en femenino con 'moda'", "Porque es un anglicismo recién introducido"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0150",
        "question": "¿Cuál es la diferencia semántica entre «aseverar» y «afirmar»?",
        "options": ["«Aseverar» implica afirmar algo con extraordinaria certeza, firmeza y solemnidad", "«Aseverar» significa dudar públicamente; «afirmar» asentir", "Son dos términos sin matiz de intensidad alguno"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0151",
        "question": "¿Qué pleonasmo encontramos en la expresión «Volver a repetir la misma pregunta»?",
        "options": ["'Repetir' ya significa volver a decir o hacer una cosa", "Una pregunta no puede formularse dos veces", "Misma no concuerda sintácticamente con pregunta"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0152",
        "question": "¿Qué significa el término inglés «library» en contraste con el español «librería»?",
        "options": ["«Library» significa biblioteca en inglés; «librería» en español es la tienda comercial donde se venden libros", "«Library» es un estante de madera; «librería» una fábrica de papel", "Son palabras completamente idénticas en ambas lenguas"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0153",
        "question": "¿Cuál es la diferencia entre «detentar» y «ostentar» un cargo o título público?",
        "options": ["«Detentar» significa retener un poder o cargo de forma ilegítima o usurpadora; «ostentar» significa ejercer legítimamente un cargo", "«Detentar» es renunciar; «ostentar» solicitar un aumento de sueldo", "Ambos verbos significan exactamente lo mismo sin distinción jurídica"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0154",
        "question": "¿Qué error gramatical se comete en la frase «Contra más estudio, menos aprendo»?",
        "options": ["El uso indebido de 'contra más' en lugar de la locución comparativa correcta 'cuanto más'", "El uso del adverbio 'menos'", "La falta de subjuntivo en el verbo aprender"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0155",
        "question": "¿Por qué es redundante decir «colaborar conjuntamente»?",
        "options": ["Porque el prefijo 'co-' en colaborar ya significa obrar de manera conjunta con otros", "Porque colaborar solo se realiza de forma individual", "Porque conjuntamente solo califica a verbos en pasado"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0156",
        "question": "¿Cuál es la diferencia entre «invernadero» e «invernadero» frente a «hibernación»?",
        "options": ["«Hibernación» es el estado de letargo biológico invernal de ciertos animales; «invernar» es pasar el invierno en un lugar", "«Hibernar» se aplica a plantas tropicales; «invernar» a osos polares", "Son términos zoológicos absolutamente sinónimos"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },
    {
        "id": "es_0157",
        "question": "¿Cuál es el significado del falso amigo inglés «commodity» frente a la palabra española «comodidad»?",
        "options": ["«Commodity» designa una materia prima o mercancía genérica; «comodidad» es la cualidad de cómodo o placentero", "«Commodity» significa viaje largo; «comodidad» ahorro financiero", "Ambas palabras aluden exclusivamente al confort de un hotel"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Dificultades y Trampas del idioma"
    },

    # --- VOCABULARIO Y REGISTROS DE LA LENGUA (31 questions: es_0158 - es_0188) ---
    {
        "id": "es_0158",
        "question": "¿Qué significa el adjetivo culto «efímero»?",
        "options": ["Que dura muy poco tiempo, fugaz o de brevísima duración", "Eterno, perdurable e indestructible", "Pesado, tosco y difícil de transportar"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0159",
        "question": "¿Qué término pertenece al registro coloquial o familiar para referirse al dinero en España?",
        "options": ["La pasta (o la pasta gansa)", "El caudal monetario", "Los haberes fiscales"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0160",
        "question": "¿Qué cualidad describe el adjetivo «pusilánime» en un texto literario?",
        "options": ["Falto de ánimo, temeroso, cobarde y que muestra temor ante cualquier riesgo", "Valeroso, audaz y resuelto ante el enemigo", "Generoso con los más desfavorecidos"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0161",
        "question": "¿Cuál es el antónimo exacto del adjetivo «taciturno»?",
        "options": ["Locuaz (o comunicativo, alegre)", "Silencioso", "Melancólico"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0162",
        "question": "¿Qué significa la palabra culta «conspicuo» aplicada a una personalidad ilustre?",
        "options": ["Ilustre, visible, sobresaliente y digno de atención por sus méritos", "Secreto, encubierto y que actúa en la sombra", "Violento y propenso a la cólera"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0163",
        "question": "¿Qué raíz griega significa «pueblo» en palabras como 'democracia' o 'demografía'?",
        "options": ["Demos-", "Cronos-", "Bio-"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0164",
        "question": "¿Cuál es el registro de la expresión «¡Vaya curro que me ha tocado hoy!»?",
        "options": ["Coloquial o popular", "Culto formal", "Jurídico solemne"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0165",
        "question": "¿Qué significa el adjetivo «adusto» aplicado al carácter de una persona?",
        "options": ["Seco, severo, áspero y poco comunicativo en el trato social", "Dulce, afable y sumamente cariñoso", "Inconstante y voluble en sus afectos"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0166",
        "question": "¿Cuál es el sinónimo culto y formal del verbo «morir»?",
        "options": ["Fallecer (o perecer, expirar)", "Palmar", "Estirar la pata"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0167",
        "question": "¿Qué cualidad describe a alguien calificado de «magnánimo»?",
        "options": ["De ánimo noble, generoso, clemente y dispuesto a perdonar las ofensas", "Avaro y codicioso con sus riquezas", "Amante exclusivo del lujo material"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0168",
        "question": "¿Qué significa la palabra «baladí»?",
        "options": ["De poco valor, insignificante o de escasa importancia", "Muy pesado y difícil de levantar", "Armonioso y agradable al oído"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0169",
        "question": "¿Qué prefijo de origen latino significa «todo» o «totalmente» en términos como 'omnipresente' u 'omnívoro'?",
        "options": ["Omni-", "Multi-", "Poli-"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0170",
        "question": "¿Qué término coloquial designa la cara o el rostro humano en tono desenfadado en España?",
        "options": ["El jeto (o la jeta)", "La faz", "El semblante"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0171",
        "question": "¿Qué significa el adjetivo «inexorable» aplicado al destino o al paso del tiempo?",
        "options": ["Que no se puede evitar, detener ni conmover por ruegos o súplicas", "Que cambia de rumbo según el viento", "Que resulta alegre y festivo"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0172",
        "question": "¿Cuál es el antónimo exacto de «altruista»?",
        "options": ["Egoísta", "Filántropo", "Generoso"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0173",
        "question": "¿Qué significa la palabra culta «perentorio» al calificar un plazo o mandato judicial?",
        "options": ["Urgente, concluyente, determinante y que no admite prórroga ni demora", "Opcional y sujeto a negociación voluntaria", "Indefinido en el tiempo"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0174",
        "question": "¿Qué elemento compositivo griego significa «tiempo» en voces como 'cronómetro' o 'sincrónico'?",
        "options": ["Crono-", "Cosmo-", "Crio-"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0175",
        "question": "En el registro formal de la lengua, ¿cuál es el equivalente del verbo vulgar o coloquial «molar»?",
        "options": ["Gustar, resultar agradable o fascinar", "Moler cereales", "Estar enfadado"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0176",
        "question": "¿Qué describe a una persona «voluble»?",
        "options": ["De carácter inconstante que cambia con facilidad y frecuencia de opiniones o afectos", "De gran volumen corporal", "Que habla muy deprisa y sin respirar"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0177",
        "question": "¿Qué significa el término culto «panacea»?",
        "options": ["Remedio mítico o solución imaginaria capaz de curar todos los males o resolver todos los problemas", "Caja con instrumental de cirugía antigua", "Tratado general de botánica médica"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0178",
        "question": "¿Cuál es el antónimo del adjetivo «efímero»?",
        "options": ["Perenne (o duradero, eterno)", "Fugaz", "Transitorio"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0179",
        "question": "¿Qué significa el adjetivo culto «lóbrego» aplicado a un lugar?",
        "options": ["Oscuro, tenebroso, triste y que infunde melancolía o temor", "Luminoso y ventilado", "Situado en lo alto de una montaña"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0180",
        "question": "¿Qué palabra del registro coloquial significa 'dormir una siesta corta' en España?",
        "options": ["Echar una cabezadita (o sobar)", "Desvelarse", "Madrugar"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0181",
        "question": "¿Qué describe a alguien «sagaz» en sus deducciones?",
        "options": ["Astuto, perspicaz, prudente y con gran agudeza de ingenio para prever cosas", "Perezoso e indeciso ante el peligro", "Temerario que actúa sin reflexionar"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0182",
        "question": "¿Qué raíz griega significa «libro» en palabras como 'biblioteca' o 'bibliografía'?",
        "options": ["Biblio-", "Bio-", "Bario-"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0183",
        "question": "¿Qué significa el sustantivo «algarabía» en el registro literario?",
        "options": ["Griterío confuso, alboroto y ruido desordenado producido por varias voces", "Danza árabe tradicional", "Canto triste de despedida"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0184",
        "question": "¿Cuál es el sinónimo culto del término común «comida»?",
        "options": ["Yantar (o viandas, manjares)", "Zampa", "Comilona"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0185",
        "question": "¿Qué significa el adjetivo «fútil»?",
        "options": ["De poco o ningún aprecio o importancia, trivial e insignificante", "Muy útil y productivo", "Resistente a los golpes fuertes"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0186",
        "question": "¿Qué sufijo de origen griego indica 'estudio' o 'ciencia' en palabras como 'biología' o 'geología'?",
        "options": ["-logía", "-patía", "-metría"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0187",
        "question": "¿Qué describe a una persona «diletante» en las artes o ciencias?",
        "options": ["Que cultiva una afición artística o científica como mero pasatiempo superficial sin rigor profesional", "Un maestro consagrado y de renombre mundial", "Un crítico despiadado y severo"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulario y Registros de la lengua"
    },
    {
        "id": "es_0188",
        "question": "¿Cuál es el término coloquial equivalente al verbo 'marcharse' en el lenguaje juvenil en España?",
        "options": ["Pirarse (o largarse)", "Personarse", "Apersonarse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulario y Registros de la lengua"
    },

    # --- FIGURAS RETÓRICAS Y ESTILÍSTICA (31 questions: es_0189 - es_0219) ---
    {
        "id": "es_0189",
        "question": "¿Qué figura retórica se encuentra en el célebre verso «La dulce amargura del amor»?",
        "options": ["Oxímoron (unión de dos conceptos de significado opuesto en el mismo sintagma)", "Hipérbole", "Metonimia"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0190",
        "question": "¿Qué figura consiste en repetir una o varias palabras al comienzo de frases o versos sucesivos?",
        "options": ["Anáfora", "Epífora", "Asíndeton"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0191",
        "question": "En la expresión «Bebió un vaso de agua fresca», ¿qué figura retórica sustituye el contenido por el continente?",
        "options": ["Metonimia", "Metáfora pura", "Aliteración"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0192",
        "question": "¿Qué figura de exageración manifiesta hallamos en «Te he llamado un millón de veces y no contestas»?",
        "options": ["Hipérbole", "Lítote", "Eufemismo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0193",
        "question": "¿Qué figura estilística atribuye cualidades humanas a seres inanimados en «El viento aullaba furioso en la colina»?",
        "options": ["Personificación (o prosopopeya)", "Sinécdoque", "Sinestesia"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0194",
        "question": "En «Sus dientes son perlas de su boca», ¿qué figura identifica directamente dos realidades sin usar nexos comparativos?",
        "options": ["Metáfora", "Símil o comparación", "Pleonasmo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0195",
        "question": "¿Qué figura retórica altera el orden lógico habitual de las palabras en la oración (ej: «Volverán las oscuras golondrinas / en tu balcón sus nidos a colgar»)?",
        "options": ["Hipérbaton", "Anacoluto", "Zeugma"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0196",
        "question": "¿Qué figura consiste en la eliminación intencionada de conjunciones de unión para dotar de rapidez al verso («Llegué, vi, vencí»)?",
        "options": ["Asíndeton", "Polisíndeton", "Hipérbole"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0197",
        "question": "En «Una voz aterciopelada y un sonido dorado», ¿qué figura entremezcla sensaciones pertenecientes a sentidos corporales diferentes?",
        "options": ["Sinestesia", "Aliteración", "Paradoja"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0198",
        "question": "¿Qué figura dispone los términos de manera cruzada y simétrica según el esquema ABBA (ej: «Ni son todos los que están, ni están todos los que son»)?",
        "options": ["Quiasmo", "Anáfora", "Paralelismo"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0199",
        "question": "¿Qué figura retórica suaviza una expresión dura o tabú (ej: «Pasó a mejor vida» en vez de 'murió')?",
        "options": ["Eufemismo", "Lítote", "Antítesis"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0200",
        "question": "En «El silencio ensordecedor de la sala vacía», ¿qué figura retórica contradictoria se manifiesta?",
        "options": ["Oxímoron", "Metonimia", "Pleonasmo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0201",
        "question": "¿Qué figura consiste en afirmar algo negando lo contrario (ej: «Esa propuesta no me parece mala» para decir que es muy buena)?",
        "options": ["Lítote (o atenuación)", "Hipérbole", "Antífrasis"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0202",
        "question": "En «El perro ladra, el gato maúlla, el caballo relincha», ¿qué recurso de acumulación enumerativa de acciones paralelas observamos?",
        "options": ["Enumeración paralela", "Hipérbaton", "Oxímoron"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0203",
        "question": "¿Qué figura retórica consiste en repetir de manera deliberada la misma consonante en un verso para evocar un efecto acústico («En el silencio solo se escuchaba / un susurro de abejas que sonaba»)?",
        "options": ["Aliteración", "Asonancia", "Paronomasia"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0204",
        "question": "En «Quedó solo con su soledad», ¿qué figura añade intencionadamente palabras redundantes para intensificar el sentido expresivo?",
        "options": ["Pleonasmo estilístico", "Asíndeton", "Elipsis"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0205",
        "question": "¿Qué figura consiste en suprimir elementos sintácticos de la oración que se sobreentienden con claridad por el contexto («Yo pedí café; ella, té»)?",
        "options": ["Elipsis", "Zeugma", "Anáfora"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0206",
        "question": "¿Qué figura confronta dos ideas contrapuestas en frases cercanas (ej: «Es tan corto el amor y es tan largo el olvido»)?",
        "options": ["Antítesis", "Oxímoron", "Símil"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0207",
        "question": "En «Trescientos pares de ojos contemplaban el espectáculo», ¿qué figura designa la totalidad de las personas mediante una de sus partes?",
        "options": ["Sinécdoque (la parte por el todo)", "Metáfora impura", "Paráfrasis"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0208",
        "question": "¿Qué figura consiste en la reiteración constante e insistente de conjunciones de enlace (ej: «Y sueña, y ama, y canta, y llora, y vive»)?",
        "options": ["Polisíndeton", "Asíndeton", "Hipérbole"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0209",
        "question": "En «Vivo sin vivir en mí, / y tan alta vida espero, / que muero porque no muero» (Santa Teresa), ¿qué figura plantea una contradicción profunda aparente?",
        "options": ["Paradoja", "Oxímoron", "Lítote"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0210",
        "question": "¿Qué figura retórica consiste en dar a entender lo contrario de lo que se dice formalmente con tono de ironía evidente («¡Qué listo eres!» tras cometer un error garrafal)?",
        "options": ["Antífrasis (o ironía retórica)", "Lítote", "Eufemismo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0211",
        "question": "En «El león es el rey de la selva», ¿qué figura sustituye el nombre directo del animal por una perífrasis descriptiva consagrada?",
        "options": ["Perífrasis (o circunloquio)", "Metáfora pura", "Sinécdoque"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0212",
        "question": "¿Qué figura consiste en fingir que no se va a mencionar un asunto precisamente mientras se le está dando amplia publicidad («Por no hablar de su pésima gestión y de sus continuos retrasos...»)?",
        "options": ["Preterición (o preterición retórica)", "Prosopopeya", "Anacoluto"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0213",
        "question": "En «Sus cabellos son como hilos de oro puro», ¿qué figura aproxima dos términos mediante el nexo explícito 'como'?",
        "options": ["Símil o comparación", "Metáfora pura", "Hipérbole"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0214",
        "question": "¿Qué figura consiste en la ordenación de una serie de términos según una escala de intensidad ascendente o descendente («En tierra, en humo, en polvo, en sombra, en nada»)?",
        "options": ["Gradación (o clímax)", "Anáfora", "Pleonasmo"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0215",
        "question": "¿Qué figura retórica consiste en invocar o increpar con pasión a un ser real o imaginario, presente o ausente («¡Oh noche que guiaste!»)?",
        "options": ["Apóstrofe", "Apócope", "Asíndeton"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0216",
        "question": "¿Qué figura consiste en utilizar dos palabras de sonido muy parecido pero significado distinto en la misma frase («Vendado que me has vendido»)?",
        "options": ["Paronomasia", "Aliteración", "Sinestesia"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0217",
        "question": "En «Compró un Picasso original en la subasta», ¿qué figura metonímica designa el cuadro a través del nombre de su autor?",
        "options": ["Metonimia de autor por obra", "Metáfora impura", "Sinécdoque del género por la especie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0218",
        "question": "¿Qué figura consiste en interrumpir bruscamente el discurso dejando la frase incompleta con puntos suspensivos para dar a entender una emoción o amenaza («Si yo te contara...»)?",
        "options": ["Aposiopesis (o reticencia)", "Anacoluto", "Zeugma"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figuras retóricas y Estilística"
    },
    {
        "id": "es_0219",
        "question": "En «Frisaba la edad de nuestro hidalgo con los cincuenta años; era de complexión recia, seco de carnes, enjuto de rostro...», ¿qué tipo de descripción física de personaje realiza Cervantes?",
        "options": ["Prosopografía", "Etopeya", "Retrato moral"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figuras retóricas y Estilística"
    },

    # --- LITERATURA Y CULTURA LITERARIA (31 questions: es_0220 - es_0250) ---
    {
        "id": "es_0220",
        "question": "¿Quién es el autor de la obra cumbre de la literatura en lengua española «Don Quijote de la Mancha» (1605)?",
        "options": ["Miguel de Cervantes Saavedra", "Lope de Vega", "Francisco de Quevedo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0221",
        "question": "¿Qué célebre novela de Gabriel García Márquez narra la saga de siete generaciones de la familia Buendía en el pueblo de Macondo?",
        "options": ["Cien años de soledad", "El amor en los tiempos del cólera", "Crónica de una muerte anunciada"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0222",
        "question": "¿Cuál es el cantar de gesta más antiguo que se conserva casi íntegro en la épica castellana medieval?",
        "options": ["El Cantar de mio Cid", "El Cantar de Roncesvalles", "Las Mocedades de Rodrigo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0223",
        "question": "¿Qué dramaturgo barroco español escribió el drama filosófico sobre el destino y la libertad titulado «La vida es sueño» (1635)?",
        "options": ["Pedro Calderón de la Barca", "Tirso de Molina", "Lope de Vega"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0224",
        "question": "¿Qué poeta granadino de la Generación del 27 es el autor de «Romancero gitano» y de la tragedia teatral «Bodas de sangre»?",
        "options": ["Federico García Lorca", "Rafael Alberti", "Luis Cernuda"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0225",
        "question": "¿Qué escritor argentino universal es mundialmente célebre por sus colecciones de cuentos fantásticos «Ficciones» y «El Aleph»?",
        "options": ["Jorge Luis Borges", "Julio Cortázar", "Ernesto Sabato"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0226",
        "question": "¿Qué novela picaresca española anónima de 1554 inauguró el género narrativo realista centrado en un antihéroe de orígenes humildes?",
        "options": ["El Lazarillo de Tormes", "El Guzmán de Alfarache", "El Buscón"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0227",
        "question": "¿Qué poeta chileno fue galardonado con el Premio Nobel de Literatura en 1971 y compuso «Veinte poemas de amor y una canción desesperada»?",
        "options": ["Pablo Neruda", "Nicanor Parra", "Vicente Huidobro"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0228",
        "question": "¿Cuántas sílabas métricas posee un verso endecasílabo clásico de la tradición poética española?",
        "options": ["Once sílabas", "Ocho sílabas", "Catorce sílabas"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0229",
        "question": "¿Quién escribió el drama romántico «Don Juan Tenorio» (1844), tradicionalmente representado en el mes de noviembre?",
        "options": ["José Zorrilla", "José de Espronceda", "Duque de Rivas"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0230",
        "question": "¿Qué movimiento literario hispanoamericano fue iniciado por el poeta nicaragüense Rubén Darío con la publicación de «Azul...» en 1888?",
        "options": ["El Modernismo", "El Romanticismo", "El Creacionismo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0231",
        "question": "¿Qué autora española de novelas realistas escribió «Los pazos de Ulloa» (1886) ambientada en la Galicia rural?",
        "options": ["Emilia Pardo Bazán", "Rosalía de Castro", "Fernán Caballero"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0232",
        "question": "¿Qué novela experimental revolucionaria de Julio Cortázar (1963) propone al lector un 'tablero de dirección' para leer sus capítulos en múltiple orden?",
        "options": ["Rayuela", "Bestiario", "Los premios"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0233",
        "question": "¿Quién fue apodado por Cervantes como «el Fénix de los ingenios» debido a su descomunal producción de comedias teatrales en el Siglo de Oro?",
        "options": ["Lope de Vega", "Tirso de Molina", "Juan Ruiz de Alarcón"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0234",
        "question": "¿Qué poeta sevillano romántico tardío escribió las inmortales «Rimas» y «Leyendas»?",
        "options": ["Gustavo Adolfo Bécquer", "Mariano José de Larra", "Ramón de Campoamor"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0235",
        "question": "¿Qué gran escritor peruano recibió el Premio Nobel de Literatura en 2010 y escribió «La ciudad y los perros» y «Conversación en La Catedral»?",
        "options": ["Mario Vargas Llosa", "César Vallejo", "José María Arguedas"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0236",
        "question": "¿Qué estrofa poética renacentista compuesta por cinco versos (tres heptasílabos y dos endecasílabos con rima consonante aBabB) introdujo Garcilaso de la Vega?",
        "options": ["La lira", "La silva", "La octava real"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0237",
        "question": "¿Qué autor mexicano escribió la célebre novela «Pedro Páramo» y el libro de cuentos «El Llano en llamas»?",
        "options": ["Juan Rulfo", "Carlos Fuentes", "Octavio Paz"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0238",
        "question": "¿En qué obra trágica de Fernando de Rojas (1499) interviene la vieja alcahueta para concertar los amores de Calisto y Melibea?",
        "options": ["La Celestina (Tragicomedia de Calisto y Melibea)", "Cárcel de amor", "Amadís de Gaula"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0239",
        "question": "¿Qué ensayista y poeta mexicano obtuvo el Premio Nobel de Literatura en 1990 y escribió «El laberinto de la soledad» sobre la identidad de su pueblo?",
        "options": ["Octavio Paz", "Alfonso Reyes", "José Emilio Pacheco"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0240",
        "question": "¿Qué dos grandes poetas barrocos del Siglo de Oro mantuvieron una legendaria y feroz rivalidad literaria y personal?",
        "options": ["Luis de Góngora (culteranismo) y Francisco de Quevedo (conceptismo)", "Lope de Vega y Tirso de Molina", "Garcilaso de la Vega y Juan Boscán"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0241",
        "question": "¿Qué escritor español de la Generación del 98 escribió la tragedia novelesca «Niebla» (a la que denominó 'nivola')?",
        "options": ["Miguel de Unamuno", "Pío Baroja", "Azorín"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0242",
        "question": "¿Qué poeta chilena fue la primera persona de América Latina en ganar el Premio Nobel de Literatura en 1945?",
        "options": ["Gabriela Mistral", "Juana de Ibarbourou", "Alfonsina Storni"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0243",
        "question": "¿Cuál es la estructura métrica de un soneto clásico en lengua española?",
        "options": ["Catorce versos endecasílabos distribuidos en dos cuartetos y dos tercetos", "Diez versos octosílabos en redondillas", "Cuatro estrofas de tres versos alejandrinos"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0244",
        "question": "¿Qué autor español compuso los monumentales «Episodios Nacionales» y obras realistas como «Fortunata y Jacinta»?",
        "options": ["Benito Pérez Galdós", "Leopoldo Alas 'Clarín'", "Juan Valera"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0245",
        "question": "¿Quién es el autor de la obra cumbre del naturalismo español titulada «La Regenta» (1884)?",
        "options": ["Leopoldo Alas 'Clarín'", "Benito Pérez Galdós", "José María de Pereda"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0246",
        "question": "¿Qué poeta vanguardista peruano compuso «Los heraldos negros» y el poemario renovador «Trilce» (1922)?",
        "options": ["César Vallejo", "José Martí", "Oliverio Girondo"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0247",
        "question": "¿Qué premio literario, considerado el más prestigioso galardón de las letras en lengua española, concede anualmente el Ministerio de Cultura de España?",
        "options": ["El Premio de Literatura en Lengua Castellana Miguel de Cervantes", "El Premio Planeta", "El Premio Nadal"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0248",
        "question": "¿Qué poeta renacentista español compuso la famosa «Oda a la vida retirada»?",
        "options": ["Fray Luis de León", "San Juan de la Cruz", "Garcilaso de la Vega"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0249",
        "question": "¿Qué dramaturgo español creó el género dramático de vanguardia denominado «esperpento» en obras como «Luces de bohemia» (1920)?",
        "options": ["Ramón María del Valle-Inclán", "Jacinto Benavente", "Antonio Buero Vallejo"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literatura y Cultura literaria"
    },
    {
        "id": "es_0250",
        "question": "¿Qué autor uruguayo es el célebre creador de «Cuentos de amor de locura y de muerte» ambientados en la selva misionera?",
        "options": ["Horacio Quiroga", "Juan Carlos Onetti", "Mario Benedetti"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literatura y Cultura literaria"
    }
]

def main():
    # Balance answer positions across 0, 1, 2
    for i, q in enumerate(batch_01):
        target_pos = i % 3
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

    # Integrity assertions
    ids = [q['id'] for q in batch_01]
    assert len(ids) == len(set(ids)) == 250, "ID integrity check failed!"
    assert ids == [f"es_{i:04d}" for i in range(1, 251)], "Consecutive ID check failed!"

    texts = [q['question'].strip().lower() for q in batch_01]
    assert len(texts) == len(set(texts)) == 250, "Duplicate question texts found!"

    for q in batch_01:
        assert len(q['options']) == 3, f"Question {q['id']} does not have 3 options"
        assert 0 <= q['answer'] <= 2, f"Invalid answer index in {q['id']}"
        assert q['difficulty'] in ['easy', 'medium', 'hard', 'expert'], f"Invalid difficulty in {q['id']}"
        assert q['category'], f"Missing category in {q['id']}"
        for opt in q['options']:
            assert opt.strip(), f"Empty option in {q['id']}"
        for marker in ['Situación #', 'Caso #', 'Variante #', 'Template #']:
            assert marker not in q['question'], f"Template marker in {q['id']}"

    # Overwrite spanish.json with initial Batch 01
    with open('questions/languages/spanish.json', 'w', encoding='utf-8') as f:
        json.dump(batch_01, f, ensure_ascii=False, indent=2)

    print("Batch 01 created successfully! 250 genuine Spanish questions initialized in spanish.json.")

if __name__ == '__main__':
    main()
