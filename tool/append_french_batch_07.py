# -*- coding: utf-8 -*-
"""
Batch 07: Questions fr_1251 to fr_1500 (250 genuine French questions)
Categories:
- Compétences de communication: 31 questions (fr_1251 - fr_1281) -> Total 187
- Expressions idiomatiques & Proverbes: 31 questions (fr_1282 - fr_1312) -> Total 187
- Grammaire & Syntaxe: 31 questions (fr_1313 - fr_1343) -> Total 187
- Orthographe & Accords: 31 questions (fr_1344 - fr_1374) -> Total 187
- Difficultés & Pièges de la langue: 32 questions (fr_1375 - fr_1406) -> Total 188
- Vocabulaire & Registres de langue: 32 questions (fr_1407 - fr_1438) -> Total 188
- Figures de style & Rhétorique: 31 questions (fr_1439 - fr_1469) -> Total 188
- Littérature & Culture littéraire: 31 questions (fr_1470 - fr_1500) -> Total 188
Total: 250 questions
"""

import json

new_questions = [
    # --- COMPÉTENCES DE COMMUNICATION (31 questions: fr_1251 - fr_1281) ---
    {
        "id": "fr_1251",
        "question": "Dans le modèle de la « Fenêtre de Johari », que représente la « zone aveugle » ?",
        "options": ["Ce que les autres perçoivent de nous mais que nous ignorons nous-mêmes", "Ce que nous cachons délibérément au reste du groupe", "Les compétences techniques que personne ne maîtrise encore"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1252",
        "question": "En négociation commerciale, quelle est la première étape recommandée face à une objection du client ?",
        "options": ["Accueillir l'objection et écouter sans interrompre avant de chercher à la comprendre", "Contredire vigoureusement le client pour prouver sa supériorité", "Proposer immédiatement un rabais tarifaire de 50 %"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1253",
        "question": "Quelle méthode d'évaluation professionnelle recueille les avis croisés de la hiérarchie, des pairs et des collaborateurs ?",
        "options": ["Le feedback à 360 degrés", "L'audit comptable annuel", "L'auto-évaluation unilatérale"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1254",
        "question": "En rhétorique, quelle figure du discours consiste à réfuter par avance les arguments de son contradicteur ?",
        "options": ["La prolepse (ou anticipation)", "La tautologie", "L'apostrophe"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1255",
        "question": "Lors d'une prise de parole face à une assemblée, que désigne la technique du « phare » ?",
        "options": ["Balayer régulièrement du regard l'ensemble de la salle pour maintenir le contact avec tous", "Fixer intensément une lampe pour éviter de regarder le public", "Parler avec une voix criarde pour réveiller les auditeurs assoupis"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1256",
        "question": "Dans la résolution de conflits selon l'école de négociation de Harvard, que doit-on distinguer en priorité ?",
        "options": ["Les positions affichées et les intérêts réels sous-jacents", "L'âge des participants et leur salaire mensuel", "L'heure de la réunion et la météo extérieure"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1257",
        "question": "Quelle démarche permet de désamorcer une situation de tension avec un usager mécontent ?",
        "options": ["Faire preuve d'empathie, reformuler son insatisfaction et proposer un plan d'action concret", "Lui demander de se calmer en haussant le ton", "Menacer d'appeler les forces de l'ordre sans tenter d'échanger"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1258",
        "question": "En communication managériale, qu'est-ce qu'un objectif « SMART » ?",
        "options": ["Spécifique, Mesurable, Atteignable, Réaliste et Temporellement défini", "Secret, Militaire, Agressif, Rapide et Total", "Spontané, Modeste, Aléatoire, Répétitif et Tardif"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1259",
        "question": "Quel terme désigne la cohérence harmonieuse entre les paroles prononcées et les signaux corporels émis ?",
        "options": ["La congruence", "La dissonance", "La déférence"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1260",
        "question": "Dans une réunion de travail, quelle pratique garantit que les décisions prises seront suivies d'effet ?",
        "options": ["Rédiger un relevé de décisions mentionnant les actions, les responsables et les échéances", "Compter sur la bonne mémoire de chacun des participants", "Applaudir chaleureusement à la fin de la séance sans rien noter"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1261",
        "question": "Quelle question est formulée de manière neutre pour clarifier une incompréhension ?",
        "options": ["Pourriez-vous préciser ce que vous entendez par ce délai ?", "Pourquoi dites-vous toujours n'importe quoi ?", "Vous ne comprenez vraiment rien aux consignes ?"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1262",
        "question": "Qu'appelle-t-on le « biais de statu quo » dans une prise de décision collective ?",
        "options": ["La préférence disproportionnée pour le maintien de la situation actuelle par peur du changement", "L'enthousiasme démesuré pour toute innovation technologique", "La tendance à élire systématiquement le plus jeune candidat"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1263",
        "question": "Dans une négociation difficile, que permet la technique du « silence stratégique » après une proposition clé ?",
        "options": ["Laisser à l'autre partie le temps d'assimiler l'offre et l'inciter à formuler sa réponse", "Provoquer un sentiment d'humiliation chez l'adversaire", "Permettre à l'orateur de consulter discrètement ses messages sur son téléphone"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1264",
        "question": "Quelle est la caractéristique fondamentale d'une communication assertive ?",
        "options": ["Exprimer clairement ses droits et besoins tout en respectant scrupuleusement ceux des autres", "Imposer ses idées par la force et l'intimidation verbale", "Se soumettre systématiquement aux exigences d'autrui sans rien dire"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1265",
        "question": "Quelle formule protocolaire est d'usage pour s'adresser par écrit à un ambassadeur en poste ?",
        "options": ["Monsieur l'Ambassadeur (ou Son Excellence)", "Cher Collègue diplomatique", "Monsieur le Ministre plénipotentiaire en chef"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1266",
        "question": "En communication interculturelle, qu'est-ce que la notion de temps « polychronique » ?",
        "options": ["Une organisation où plusieurs activités sont menées de front et où les relations priment sur les horaires stricts", "Un emploi du temps strictement linéaire et minuté à la seconde", "Le refus complet d'utiliser des calendriers modernes"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1267",
        "question": "Quel piège relationnel le modèle du « Triangle de Karpman » permet-il d'identifier et d'éviter ?",
        "options": ["Le jeu psychologique néfaste entre les rôles de Persécuteur, Sauveteur et Victime", "Le conflit triangulaire entre le budget, la qualité et les délais", "La concurrence entre trois entreprises sur le même marché"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1268",
        "question": "Lors d'une médiation, quel est le devoir d'éthique essentiel du médiateur ?",
        "options": ["Rester strictement neutre, impartial et préserver la confidentialité des débats", "Prendre parti pour la partie qui semble la plus vulnérable", "Rendre un verdict contraignant comme un juge de tribunal"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1269",
        "question": "Dans la rédaction d'un rapport de synthèse, quelle structure place la conclusion et les préconisations au tout début ?",
        "options": ["La méthode de la pyramide inversée", "Le récit chronologique linéaire", "La dissertation dialectique en trois parties"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1270",
        "question": "Quelle attitude favorise la créativité lors d'une séance de brainstorming ?",
        "options": ["Suspendre tout jugement critique durant la phase d'émission d'idées", "Éliminer immédiatement toute proposition qui paraît insolite", "Noter uniquement les idées proposées par les directeurs"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1271",
        "question": "Qu'appelle-t-on la « synchronisation posturale » dans un entretien de face-à-face ?",
        "options": ["Adopter discrètement une posture similaire à son interlocuteur pour instaurer de la complicité", "Faire exactement les mêmes gestes comme un mime pour plaisanter", "S'asseoir obligatoirement en face de lui sans bouger les bras"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1272",
        "question": "En communication écrite, quelle est la règle d'or pour la rédaction de l'objet d'un courriel ?",
        "options": ["Être concis, explicite et résumer fidèlement le contenu et l'action attendue", "Écrire en majuscules avec de multiples points d'exclamation", "Laisser le champ d'objet vide pour susciter la curiosité du lecteur"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1273",
        "question": "Quel principe régit le vote par consentement dans la gouvernance partagée (sociocratie) ?",
        "options": ["Une proposition est adoptée s'il n'y a plus aucune objection motivée majeure", "La majorité absolue des voix l'emporte obligatoirement", "Le directeur général dispose d'un veto secret"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1274",
        "question": "Quelle démarche permet de limiter les interruptions incessantes lors d'un travail intellectuel exigeant ?",
        "options": ["Définir et communiquer des plages horaires dédiées au travail concentré (« deep work »)", "Éteindre les lumières du bureau pour faire croire qu'on est absent", "Refuser d'adresser la parole à ses collègues toute la semaine"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1275",
        "question": "Dans l'art de raconter une histoire (storytelling), quel élément donne toute sa puissance au récit ?",
        "options": ["La présence d'un défi ou obstacle surmonté grâce à des choix déterminants", "Une accumulation interminable de statistiques financières", "L'emploi exclusif d'un jargon technique incompréhensible"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1276",
        "question": "Quel est l'effet d'une question suggestive ou orientée lors d'une enquête d'opinion ?",
        "options": ["Elle induit subtilement la réponse souhaitée par celui qui pose la question", "Elle garantit une parfaite objectivité scientifique", "Elle force le répondant à s'abstenir de voter"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1277",
        "question": "Dans une conversation professionnelle, que signifie pratiquer « la reformulation clarification » ?",
        "options": ["Mettre en ordre des idées complexes ou confuses pour en faire ressortir les points essentiels", "Traduire mot à mot la phrase en anglais", "Répéter exactement chaque mot avec une intonation interrogative"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1278",
        "question": "Quel risque encourt un communicant qui utilise à l'excès le jargon professionnel devant un public profane ?",
        "options": ["Créer une rupture de communication et perdre l'adhésion de son auditoire", "Impressionner tellement la salle qu'il sera applaudi debout", "Recevoir une distinction honorifique de l'Académie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1279",
        "question": "Quelle démarche caractérise la technique de négociation dite du « saucissonnage » ?",
        "options": ["Décomposer un litige global complexe en sous-points négociables un par un", "Apporter des collations salées pour détendre l'atmosphère", "Rompre les discussions de manière brutale"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1280",
        "question": "Comment appelle-t-on le fait d'adapter son registre de langue et ses exemples en fonction du profil de ses interlocuteurs ?",
        "options": ["La calibration (ou ajustement communicationnel)", "La manipulation sophistique", "L'imposture lexicale"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1281",
        "question": "Quelle pratique renforce la cohésion d'une équipe après l'achèvement réussi d'un projet ?",
        "options": ["Célébrer collectivement les réussites et remercier nominativement les contributeurs", "Passer immédiatement au projet suivant sans un mot de débriefing", "Attribuer tout le mérite de la réussite au chef de projet uniquement"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },

    # --- EXPRESSIONS IDIOMATIQUES & PROVERBES (31 questions: fr_1282 - fr_1312) ---
    {
        "id": "fr_1282",
        "question": "Que signifie l'expression « jeter un pavé dans la mare » ?",
        "options": ["Faire une déclaration ou action inattendue qui trouble une situation établie et suscite l'émoi", "Polluer délibérément un plan d'eau naturel", "Construire une chaussée en bordure de rivière"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1283",
        "question": "Que veut dire « passer un savon à quelqu'un » ?",
        "options": ["Réprimander ou sermonner sévèrement une personne pour une faute commise", "Lui offrir des produits cosmétiques parfumés", "Nettoyer soigneusement ses vêtements de travail"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1284",
        "question": "Que signifie « raconter des salades » en registre familier ?",
        "options": ["Raconter des mensonges, des balivernes ou des histoires inventées", "Partager des recettes de cuisine végétarienne", "Faire des confidences sur sa vie privée"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1285",
        "question": "Que veut dire « avoir un poil dans la main » ?",
        "options": ["Être d'une grande paresse et éviter le moindre effort physique", "Être particulièrement habile dans les travaux manuels", "Souffrir d'une anomalie dermatologique rare"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1286",
        "question": "Que signifie l'expression « poser un lapin à quelqu'un » ?",
        "options": ["Ne pas venir à un rendez-vous fixé sans prévenir l'autre personne", "Offrir un animal de compagnie pour son anniversaire", "Vendre un rongeur domestique sur un marché"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1287",
        "question": "Que veut dire « vendre la mèche » ?",
        "options": ["Trahir un secret ou dévoiler prématurément un complot", "Vendre des bougies d'éclairage artisanal", "Couper les cheveux d'un client chez le coiffeur"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1288",
        "question": "Que signifie « mettre les pieds dans le plat » ?",
        "options": ["Aborder maladroitement et sans précaution un sujet délicat ou tabou", "Renverser le plateau du repas lors d'un dîner officiel", "Faire preuve d'un manque total d'hygiène corporelle"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1289",
        "question": "Que veut dire « renvoyer aux calendes grecques » ?",
        "options": ["Reporter une décision ou un événement à une date indéfinie qui n'arrivera jamais", "Expulser un citoyen étranger vers son pays d'origine", "Consulter un astrologue pour connaître son avenir"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1290",
        "question": "Que signifie l'expression populaire « pleuvoir des cordes » ?",
        "options": ["Pleuvoir avec une intensité torrentielle et continue", "Avoir un orage de grêle dévastateur", "Constater la rupture d'un câble d'amarrage"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1291",
        "question": "Que veut dire « donner carte blanche » à un collaborateur ?",
        "options": ["Lui accorder une liberté totale de décision et d'initiative dans un projet", "Lui remettre une feuille blanche pour rédiger sa démission", "Lui offrir un abonnement de transport gratuit"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1292",
        "question": "Que signifie « être dans les petits papiers de quelqu'un » ?",
        "options": ["Bénéficier de l'estime, de la faveur et de la bienveillance d'une personne influente", "Être fiché dans les archives de la police", "Avoir des dettes inscrites sur un carnet de compte"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1293",
        "question": "Que veut dire « prendre des vessies pour des lanternes » ?",
        "options": ["Se tromper lourdement et se faire de grossières illusions sur la réalité", "Acheter du matériel défectueux lors d'une brocante", "Faire des expériences scientifiques non concluantes"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1294",
        "question": "Que signifie « se mettre sur son trente-et-un » ?",
        "options": ["S'habiller avec ses vêtements les plus élégants et soignés pour une grande occasion", "Avoir trente et un ans révolus", "Se disputer violemment le dernier jour du mois"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1295",
        "question": "Que désigne « la goutte d'eau qui fait déborder le vase » ?",
        "options": ["Le petit incident mineur qui rend une situation tendue totalement insupportable", "Une erreur de dosage dans une recette de cuisine", "Un problème de plomberie récurrent dans un logement"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1296",
        "question": "Que signifie le proverbe « L'habit ne fait pas le moine » ?",
        "options": ["Il ne faut pas juger la valeur d'une personne uniquement sur ses apparences extérieures", "Les membres du clergé portent des vêtements confectionnés sur mesure", "Il est interdit de se déguiser sans autorisation légale"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1297",
        "question": "Que signifie le proverbe « Quand le chat n'est pas là, les souris dansent » ?",
        "options": ["En l'absence de l'autorité ou du surveillant, chacun profite pour s'émanciper des règles", "Les félins dorment pendant toute la journée", "Les rongeurs sont attirés par la musique entraînante"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1298",
        "question": "Que veut dire « filer un mauvais coton » ?",
        "options": ["Voir sa santé, sa situation financière ou sa conduite morale se dégrader dangereusement", "Travailler dans une filature textile vétuste", "Tricoter un vêtement avec du fil de basse qualité"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1299",
        "question": "Que signifie l'expression « découvrir le pot aux roses » ?",
        "options": ["Découvrir le secret caché, la supercherie ou la machination jusqu'alors dissimulée", "Trouver une variété rare de fleur dans une serre", "Casser un vase de valeur dans un salon"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1300",
        "question": "Que veut dire « prendre la poudre d'escampette » ?",
        "options": ["S'enfuir prestement et discrètement pour échapper à un danger ou une corvée", "Préparer une potion médicale à base de plantes", "Pratiquer le tir à la poudre noire en stand"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1301",
        "question": "Que signifie « avoir du pain sur la planche » ?",
        "options": ["Avoir une grande quantité de travail ou de tâches à accomplir prochainement", "Être propriétaire d'une boulangerie artisanale", "Préparer un banquet pour de nombreux convives"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1302",
        "question": "Que signifie l'expression « c'est l'arbre qui cache la forêt » ?",
        "options": ["C'est un détail secondaire qui empêche de percevoir l'ensemble d'une situation globale", "La déforestation progresse rapidement dans les régions tempérées", "Il faut planter des haies pour protéger les cultures du vent"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1303",
        "question": "Que veut dire « tourner autour du pot » ?",
        "options": ["Hésiter à aborder franchement le sujet principal et s'attarder sur des détours", "Danser autour d'un feu de camp traditionnel", "Inspecter la qualité d'une poterie d'artisan"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1304",
        "question": "Que signifie « voir midi à sa porte » ?",
        "options": ["Juger une affaire uniquement selon son propre intérêt personnel et point de vue étroit", "Avoir une maison exposée plein sud qui bénéficie d'un bon ensoleillement", "Prendre son déjeuner systématiquement à midi pile"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1305",
        "question": "Que signifie le proverbe « Qui sème le vent récolte la tempête » ?",
        "options": ["Celui qui suscite des querelles ou commet des injustices subira des conséquences bien pires", "Les prévisions météorologiques sont indispensables aux agriculteurs", "Le vent d'ouest apporte invariablement de la pluie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1306",
        "question": "Que veut dire « jeter l'éponge » dans un sens figuré ?",
        "options": ["Abandonner un combat, une compétition ou une entreprise par aveu d'impuissance", "Faire le ménage dans un local associatif", "Lancer un projectile humide lors d'un jeu récréatif"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1307",
        "question": "Que signifie l'expression « faire d'une mouche un éléphant » ?",
        "options": ["Grossir démesurément une peccadille et exagérer l'importance d'un fait anodin", "Pratiquer le croisement génétique d'espèces animales", "Observer la faune microscopique avec une loupe puissante"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1308",
        "question": "Que signifie le proverbe « Tout ce qui brille n'est pas or » ?",
        "options": ["Les apparences séduisantes et flatteuses peuvent dissimuler des réalités de peu de valeur", "L'orfèvrerie exige des métaux purs rigoureusement certifiés", "Il faut nettoyer régulièrement les objets en cuivre pour préserver leur lustre"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1309",
        "question": "Que veut dire l'expression « couper la poire en deux » ?",
        "options": ["Faire un compromis équitable en partageant les concessions à parts égales", "Partager un dessert de saison entre deux personnes", "Réduire de moitié le budget alloué à la restauration"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1310",
        "question": "Que signifie « avoir un coup de foudre » au sens figuré ?",
        "options": ["Ressentir un amour passionné, soudain et irrésistible dès la première rencontre", "Être victime d'un accident électrique domestique", "Avoir peur du tonnerre lors des tempêtes estivales"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1311",
        "question": "Que signifie le proverbe « Les murs ont des oreilles » ?",
        "options": ["Il faut être discret car une conversation privée peut être surprise par des indiscrets", "L'isolation phonique des anciens immeubles est souvent médiocre", "Les espions utilisent des microphones dissimulés dans les cloisons"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1312",
        "question": "Que veut dire l'expression « être le dindon de la farce » ?",
        "options": ["Être la victime naïve qui est dupée, ridiculisée ou qui supporte les frais d'une mauvaise plaisanterie", "Cuisiner une volaille rôtie farcie pour le réveillon", "Jouer le rôle d'un animal comique dans une pièce de théâtre pour enfants"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },

    # --- GRAMMAIRE & SYNTAXE (31 questions: fr_1313 - fr_1343) ---
    {
        "id": "fr_1313",
        "question": "Dans « Bien qu'il ... malade, il est venu travailler », quelle est la forme correcte du verbe être ?",
        "options": ["fût (ou soit)", "était", "sera"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1314",
        "question": "Quelle est la fonction grammaticale du pronom « leur » dans : « Je leur ai envoyé un dossier » ?",
        "options": ["Complément d'objet indirect (COI)", "Complément d'objet direct (COD)", "Attribut du sujet"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1315",
        "question": "Quelle phrase comporte une proposition subordonnée circonstancielle de concession ?",
        "options": ["Bien qu'il fasse froid, nous irons nous promener.", "Puisqu'il fait froid, nous resterons au coin du feu.", "Si vous avez froid, mettez un manteau chaud."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1316",
        "question": "Quelle est la forme du participe présent du verbe « feindre » ?",
        "options": ["Feignant", "Feindant", "Feignissant"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1317",
        "question": "Dans la phrase « La plupart des électeurs ont voté », pourquoi le verbe est-il au pluriel ?",
        "options": ["Parce que le sujet collectif « la plupart » commande généralement l'accord au pluriel avec son complément sous-entendu ou exprimé", "Parce que le nom électeur est toujours invariable", "Parce que le verbe voter ne se conjugue qu'au pluriel"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1318",
        "question": "Quel mode s'emploie traditionnellement après la conjonction temporelle « avant que » ?",
        "options": ["Le subjonctif", "L'indicatif", "L'impératif"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1319",
        "question": "Quelle est la nature du mot « dont » dans « La maison dont le toit est rouge » ?",
        "options": ["Pronom relatif", "Adverbe de lieu", "Conjonction de subordination"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1320",
        "question": "Quel est le pluriel du pronom possessif féminin « la mienne » ?",
        "options": ["Les miennes", "Les miens", "Les mienne"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1321",
        "question": "Dans « Il mange une pomme », si l'on remplace le COD par un pronom, quelle phrase obtient-on ?",
        "options": ["Il la mange.", "Il en mange une.", "Il lui mange."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1322",
        "question": "Quel est le temps et le mode du verbe dans « Que nous prissions nos dispositions » ?",
        "options": ["Imparfait du subjonctif", "Présent de l'indicatif", "Conditionnel passé"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1323",
        "question": "Quelle phrase présente une inversion complexe du sujet dans une question soutenue ?",
        "options": ["Votre frère viendra-t-il nous rendre visite cet été ?", "Est-ce que votre frère viendra cet été ?", "Votre frère vient quand cet été ?"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1324",
        "question": "Dans la phrase « Cette décision rend les actionnaires furieux », quelle est la fonction de « furieux » ?",
        "options": ["Attribut du complément d'objet direct", "Attribut du sujet", "Épithète liée"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1325",
        "question": "Quelle est la terminaison de la 1re personne du pluriel du futur simple pour tous les verbes en français ?",
        "options": ["-rons", "-rez", "-ront"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1326",
        "question": "Quelle phrase contient une proposition subordonnée interrogative indirecte ?",
        "options": ["J'ignore à quelle heure le train partira.", "À quelle heure le train partira-t-il ?", "Le train qui partira à dix heures est direct."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1327",
        "question": "Dans « Il a couru pendant une heure », quelle est la fonction du groupe « pendant une heure » ?",
        "options": ["Complément circonstanciel de durée", "Complément d'objet direct", "Attribut du verbe"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1328",
        "question": "Quelle forme verbale correspond à la 2e personne du pluriel de l'impératif présent du verbe « avoir » ?",
        "options": ["Ayez", "Avez", "Ayons"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1329",
        "question": "Comment appelle-t-on les propositions reliées par des conjonctions de coordination (mais, ou, et, donc, or, ni, car) ?",
        "options": ["Des propositions coordonnées", "Des propositions subordonnées", "Des propositions juxtaposées"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1330",
        "question": "Quelle phrase utilise correctement le verbe au subjonctif après une tournure de volonté ?",
        "options": ["J'exige que tout le monde fasse preuve de sérieux.", "J'exige que tout le monde fait preuve de sérieux.", "J'exige que tout le monde fera preuve de sérieux."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1331",
        "question": "Quelle est la valeur du présent dans : « La Terre tourne autour du Soleil » ?",
        "options": ["Présent de vérité générale", "Présent d'énonciation", "Présent de narration"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1332",
        "question": "Dans « La maison qu'il a achetée », quelle est la fonction du pronom relatif « qu' » ?",
        "options": ["Complément d'objet direct de « achetée »", "Sujet de « a achetée »", "Complément de lieu"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1333",
        "question": "Quelle nuance oppose « un grand homme » et « un homme grand » ?",
        "options": ["« Grand homme » renvoie à la valeur historique ou morale, « homme grand » à sa taille physique", "« Grand homme » est une faute de grammaire, « homme grand » est la seule tournure admise", "Ces deux tournures sont parfaitement synonymes et interchangeables"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1334",
        "question": "Quel est l'infinitif du verbe conjugué dans « Il sied à merveille à cette dame » ?",
        "options": ["Seoir", "Siéger", "Savoir"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1335",
        "question": "Dans « Le chien aboie, la caravane passe », comment sont coordonnées syntaxiquement les deux propositions ?",
        "options": ["Elles sont juxtaposées (séparées par une virgule sans connecteur)", "Elles sont subordonnées circonstancielles", "Elles sont reliées par une conjonction adversative"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1336",
        "question": "Quelle proposition contient un participe passé employé comme adjectif épithète ?",
        "options": ["Une porte fermée protège du vent.", "Elle a fermé la porte à clé.", "Ayant fermé la porte, il partit."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1337",
        "question": "Quelle est la règle de formation des adverbes dérivés d'adjectifs féminins en -e (comme douce, vive) ?",
        "options": ["On ajoute le suffixe -ment au féminin (doucement, vivement)", "On ajoute -emment au masculin", "On remplace la voyelle finale par -alement"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1338",
        "question": "Dans « Il mange peu de pain », quelle est la nature de « peu de » ?",
        "options": ["Un adverbe de quantité déterminatif", "Un pronom personnel COD", "Une conjonction de coordination"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1339",
        "question": "Quelle est la 3e personne du pluriel du passé simple du verbe « faire » ?",
        "options": ["Ils firent", "Ils faisèrent", "Ils fient"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1340",
        "question": "Dans la phrase « C'est un livre auquel je tiens beaucoup », quel est l'antécédent de « auquel » ?",
        "options": ["Livre", "Beaucoup", "C'est"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1341",
        "question": "Quel est le participe présent du verbe « pouvoir » ?",
        "options": ["Pouvant", "Puissant", "Potant"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1342",
        "question": "Quelle forme correspond à la 1re personne du singulier du présent de l'indicatif du verbe « vaincre » ?",
        "options": ["Je vaincs", "Je vaint", "Je vainque"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1343",
        "question": "Dans quelle phrase le verbe « passer » est-il employé de manière intransitive ?",
        "options": ["Le temps passe trop vite.", "Il a passé l'examen avec succès.", "Il passe le sel à son voisin."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },

    # --- ORTHOGRAPHE & ACCORDS (31 questions: fr_1344 - fr_1374) ---
    {
        "id": "fr_1344",
        "question": "Quelle est l'orthographe correcte du pluriel du mot composé « gratte-ciel » ?",
        "options": ["Des gratte-ciel (ou gratte-ciels en orthographe rectifiée de 1990)", "Des grattes-ciels", "Des grattes-ciel"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1345",
        "question": "Comment s'accorde le participe passé dans : « Les compliments qu'ils se sont ... » ?",
        "options": ["adressés (le COD « les compliments » précède le verbe)", "adressé", "adressée"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1346",
        "question": "Comment s'écrit le mot désignant une situation où l'on doit choisir entre deux options difficiles ?",
        "options": ["Un dilemme", "Un dilemne", "Un dillemme"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1347",
        "question": "Quelle phrase est correctement accordée avec le verbe « convenir » ?",
        "options": ["Les conditions dont nous sommes convenus (ou convenus d'accord mutuel)", "Les conditions dont nous avons convenues", "Les conditions dont nous somme convenu"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1348",
        "question": "Quelle est la graphie exacte de l'adverbe signifiant « sans aucun doute » ?",
        "options": ["Apparemment", "Aparemment", "Apparament"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1349",
        "question": "Quel est le pluriel du mot composé « tire-bouchon » ?",
        "options": ["Des tire-bouchons", "Des tires-bouchon", "Des tires-bouchons"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1350",
        "question": "Comment s'écrit correctement le verbe dans : « Il faut que nous ... prudents » ?",
        "options": ["soyons", "soyions", "soyerons"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1351",
        "question": "Comment s'accorde l'adjectif composé dans : « Elle porte des gants vert ... » ?",
        "options": ["olive (invariable car nom de fruit employé comme couleur)", "olives", "olivés"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1352",
        "question": "Quelle est la forme correcte du participe passé dans : « Les rois se sont ... sur le trône » ?",
        "options": ["succédé (invariable car se succéder à quelqu'un)", "succédés", "succédée"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1353",
        "question": "Quelle est l'orthographe correcte du mot désignant l'action de faire atterrir un aéronef ?",
        "options": ["L'atterrissage", "L'atérissage", "L'atterissage"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1354",
        "question": "Quel mot prend deux « p » et un seul « l » ?",
        "options": ["Développer", "Appeler", "Dévelloper"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1355",
        "question": "Quelle phrase est correctement orthographiée quant à l'accord de « ci-joint » ?",
        "options": ["Vous trouverez ci-joint la facture demandée (placé avant le nom sans déterminant).", "Vous trouverez ci-jointe la facture demandée.", "Vous trouverez ci-joints la facture demandée."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1356",
        "question": "Quelle est l'orthographe correcte du nom désignant une boisson chaude aromatique ?",
        "options": ["Le café", "Le caffé", "Le caffer"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1357",
        "question": "Quel est le pluriel du mot « éventail » ?",
        "options": ["Des éventails", "Des éventaux", "Des éventailles"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1358",
        "question": "Comment s'accorde le participe passé dans : « Ils se sont ... la main pour se saluer » ?",
        "options": ["serré (le COD « la main » est placé après le verbe)", "serrés", "serrée"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1359",
        "question": "Quelle est la graphie correcte du substantif désignant un oiseau de proie nocturne ?",
        "options": ["Une chouette", "Une chouete", "Une chouëtte"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1360",
        "question": "Quelle est la bonne orthographe pour le nom désignant un petit gâteau moelleux aux amandes ?",
        "options": ["Un financier", "Un financiez", "Un finacier"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1361",
        "question": "Comment s'accorde l'adjectif dans : « Les enfants sont restés bouche ... » ?",
        "options": ["bée", "bé", "bées"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1362",
        "question": "Quel mot désigne un condiment piquant et prend deux « m » ?",
        "options": ["La moutarde", "Le piment", "Le raifort"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1363",
        "question": "Quelle phrase respecte l'accord du participe passé ?",
        "options": ["La pièce de théâtre qu'ils ont vue était magnifique.", "La pièce de théâtre qu'ils ont vu était magnifique.", "La pièce de théâtre qu'ils ont vues était magnifique."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1364",
        "question": "Quel est le pluriel du mot « bail » ?",
        "options": ["Des baux", "Des bails", "Des bailles"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1365",
        "question": "Comment s'écrit le mot désignant une substance adhésive végétale ou chimique ?",
        "options": ["La colle", "La cole", "La kohl"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1366",
        "question": "Quelle est la terminaison de la 3e personne du singulier de l'indicatif présent pour le verbe « peindre » ?",
        "options": ["Il peint", "Il peind", "Il pein"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1367",
        "question": "Comment s'écrit le mot désignant une personne qui habite le même immeuble ?",
        "options": ["Un voisin", "Un voissin", "Un voisain"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1368",
        "question": "Quelle est la forme correcte de l'adjectif dans : « Des chemises rose ... » ?",
        "options": ["pâle (invariable car composé de deux adjectifs de couleur/nuance)", "pâles", "pâlettes"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1369",
        "question": "Comment s'accorde le participe passé dans : « Elles se sont ... compte de leur oubli » ?",
        "options": ["rendu (l'expression figée « se rendre compte » reste invariable)", "rendues", "rendue"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1370",
        "question": "Quel mot s'écrit avec un accent circonflexe sur le « i » ?",
        "options": ["Une île (selon l'orthographe traditionnelle)", "Une ville", "Une pile"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1371",
        "question": "Quelle est la graphie exacte du nom masculin désignant le repos de l'après-midi ?",
        "options": ["La sieste", "La scieste", "La cieste"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1372",
        "question": "Comment s'écrit l'adverbe issu de « savant » ?",
        "options": ["Savamment", "Savament", "Savamment"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1373",
        "question": "Quelle phrase respecte l'accord des adjectifs numéraux cardinaux ?",
        "options": ["Quatre-vingts euros (vingt prend un s car multiplié et non suivi d'un chiffre)", "Quatre-vingt euros", "Quatre-vingts-trois euros"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1374",
        "question": "Comment s'écrit le mot désignant une construction en pierre pour franchir un fleuve ?",
        "options": ["Un pont", "Un pon", "Un pond"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },

    # --- DIFFICULTÉS & PIÈGES DE LA LANGUE (32 questions: fr_1375 - fr_1406) ---
    {
        "id": "fr_1375",
        "question": "Quelle est la différence entre « collision » et « collusion » ?",
        "options": ["Une collision est un choc matériel violent, une collusion est une entente secrète et frauduleuse", "Une collision est un pacte amical, une collusion est un accident de voiture", "Ces deux termes désignent exactement la même réalité juridique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1376",
        "question": "Pourquoi l'expression « voire même » est-elle un pléonasme fautif ?",
        "options": ["Parce que l'adverbe « voire » signifie déjà « et même » en lui-même", "Parce que « voire » ne s'emploie qu'en fin de phrase", "Parce que ces deux mots n'appartiennent pas au même registre"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1377",
        "question": "Quelle est la nuance de sens entre « émerger » et « immerger » ?",
        "options": ["Émerger signifie sortir de l'eau ou apparaître, immerger signifie plonger totalement dans un liquide", "Émerger signifie couler au fond, immerger signifie flotter à la surface", "Ce sont des synonymes parfaits en physique"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1378",
        "question": "Quel terme français est recommandé par les autorités linguistiques pour remplacer le terme anglais « coaching » ?",
        "options": ["Accompagnement (ou mentorat)", "Entraînement forcé", "Conseil arbitral"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1379",
        "question": "Quelle phrase illustre la construction correcte du verbe « se rappeler » ?",
        "options": ["Je me rappelle ce beau voyage en Italie (COD direct sans de).", "Je me rappelle de ce beau voyage en Italie.", "Je m'en rappelle très bien de ce voyage."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1380",
        "question": "Quelle est l'orthographe correcte de la formule militaire ou d'excuse pour reconnaître son erreur ?",
        "options": ["Au temps pour moi", "Autant pour moi", "Autant pour nous"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1381",
        "question": "Quelle est la différence entre « affection » et « infection » ?",
        "options": ["L'affection est un sentiment tendre ou un état pathologique, l'infection est la contamination par un germe microbien", "L'affection est toujours contagieuse, l'infection est un lien d'amitié", "Il n'y a aucune différence dans le domaine médical"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1382",
        "question": "Quel pléonasme trouve-t-on dans la phrase : « Ils ont prévu à l'avance les dépenses » ?",
        "options": ["« Prévoir à l'avance » (car prévoir contient déjà le préfixe pré- signifiant avant)", "« Dépenses financières »", "« Ils ont prévu »"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1383",
        "question": "Quelle expression française remplace avantageusement le mot anglais « deadline » ?",
        "options": ["Date limite (ou date butoir, échéance)", "Ligne mortelle", "Terme d'arrêt"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1384",
        "question": "Quelle nuance distingue les verbes « amener » et « apporter » ?",
        "options": ["On amène un être animé qui se déplace, on apporte un objet inanimé que l'on porte", "On amène un paquet postal, on apporte son chien de garde", "Ces deux verbes sont totalement interchangeables"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1385",
        "question": "Quelle distinction existe entre « allusion » et « illusion » ?",
        "options": ["Une allusion est une évocation indirecte ou sous-entendu, une illusion est une fausse perception de la réalité", "Une allusion est une hallucination visuelle, une illusion est un discours d'hommage", "Ce sont deux termes identiques issus du latin classique"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1386",
        "question": "Pourquoi la formule « au final » est-elle critiquée dans le langage soigné ?",
        "options": ["C'est un solécisme récent ; la langue française préconise « finalement », « en fin de compte » ou « à la fin »", "C'est un mot d'origine étrangère non traduit", "C'est un terme exclusivement réservé aux partitions musicales"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1387",
        "question": "Quelle phrase illustre le bon usage du mot « convenir » au sens d'admettre ?",
        "options": ["Il a convenu de son erreur avec franchise.", "Il est convenu son erreur sans délai.", "Il a convenu que son erreur était belle."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1388",
        "question": "Quel mot français équivalent est recommandé pour remplacer l'anglicisme « live » dans les médias ?",
        "options": ["En direct (ou direct)", "En vivant", "Sur le vif instantané"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1389",
        "question": "Quelle est la différence entre « prolixe » et « prolifique » ?",
        "options": ["Prolixe qualifie quelqu'un qui parle ou écrit avec trop de mots et longueurs, prolifique qualifie quelqu'un qui produit beaucoup d'œuvres", "Prolixe signifie très riche, prolifique signifie très savant", "Ce sont deux termes interchangeables sans nuance"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1390",
        "question": "Quelle formule contient un pléonasme redondant ?",
        "options": ["Monopole exclusif (car un monopole est par définition toujours exclusif)", "Marché concurrentiel", "Entreprise privée"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1391",
        "question": "Quelle est la distinction exacte entre « prolonger » et « proroger » ?",
        "options": ["Prolonger s'applique à la durée ou à l'espace physique, proroger s'applique au renvoi d'une échéance juridique ou d'un mandat", "Prolonger concerne uniquement les contrats légaux, proroger s'applique aux routes", "Il n'y a aucune différence sémantique"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1392",
        "question": "Quelle phrase respecte l'usage correct du verbe « habiter » ?",
        "options": ["J'habite Paris (ou j'habite à Paris).", "J'habite sur Paris depuis trois ans.", "J'habite en la ville de Paris."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1393",
        "question": "Quelle est la nuance de sens entre « prééminence » et « proéminence » ?",
        "options": ["La prééminence est une supériorité de rang ou de dignité, la proéminence est une saillie physique en relief", "La prééminence est un rocher pointu, la proéminence est une distinction morale", "Ce sont deux variantes orthographiques d'un même terme d'architecture"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1394",
        "question": "Quel terme français officiel remplace « hashtag » sur les réseaux sociaux ?",
        "options": ["Mot-dièse (ou mot-clic)", "Croisillon vocal", "Étiquette numérique"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1395",
        "question": "Pourquoi dit-on « aller chez le coiffeur » et non « aller au coiffeur » ?",
        "options": ["Parce que la préposition « chez » s'emploie avec un nom de personne ou de métier", "Parce que « au » est réservé aux moyens de transport", "Parce que la règle interdit les voyelles après le verbe aller"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1396",
        "question": "Quelle est la différence entre « oppresser » et « opprimer » ?",
        "options": ["Oppresser renvoie à une gêne respiratoire ou angoisse physique, opprimer signifie asservir par la tyrannie politique ou sociale", "Oppresser concerne la politique, opprimer s'applique aux poumons", "Ces deux verbes ont exactement le même champ d'application"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1397",
        "question": "Quelle phrase est exempte de maladresse syntaxique ?",
        "options": ["C'est à cause de sa négligence que l'incident est survenu.", "C'est grâce à sa négligence que l'incident est survenu.", "C'est en raison de sa négligence positive que tout a sauté."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1398",
        "question": "Quel anglicisme est couramment utilisé à tort pour désigner un « programmeur » ?",
        "options": ["Un « dévelopeur » (avec un seul p copié sur l'anglais au lieu du français « développeur »)", "Un « informaticien »", "Un « analyste de données »"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1399",
        "question": "Que signifie « faire long feu » par rapport à « faire feu de tout bois » ?",
        "options": ["« Faire long feu » signifie échouer ou ne pas produire l'effet attendu (en référence à une arme à poudre défaillante)", "« Faire long feu » signifie brûler intensément pendant des heures", "« Faire long feu » signifie remporter un triomphe immédiat"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1400",
        "question": "Quelle est la différence entre « original » et « originel » ?",
        "options": ["Original signifie unique, neuf ou singulier ; originel signifie qui remonte aux origines premières", "Original signifie ancien, originel signifie comique et bizarre", "Ces deux adjectifs sont de parfaits synonymes indifférenciés"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1401",
        "question": "Quelle expression comporte un pléonasme manifeste ?",
        "options": ["Descendre en bas des marches", "Monter au grenier", "Entrer dans la salle"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1402",
        "question": "Quel faux-ami anglais prête à confusion avec « versatile » en français ?",
        "options": ["L'anglais « versatile » qui signifie « polyvalent », alors qu'en français il signifie « changeant et inconstant »", "L'anglais « diverse » qui signifie varié", "L'anglais « dynamic » qui signifie énergique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1403",
        "question": "Quelle phrase illustre le bon usage du verbe « initier » ?",
        "options": ["Il a initié son fils à la pratique des échecs (sens français correct de transmettre un savoir).", "Le comité a initié un nouveau projet ce matin (anglicisme critiqué pour lancer ou engager).", "Le train a initié son voyage vers le sud."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1404",
        "question": "Quelle est la nuance entre « infecter » et « infester » ?",
        "options": ["Infecter concerne la contagion microbienne, infester concerne l'invasion par des parasites ou des animaux nuisibles", "Infecter concerne les insectes des champs, infester s'applique aux blessures légères", "Ce sont deux graphies identiques d'un verbe de médecine"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1405",
        "question": "Quelle formule de politesse est erronée car elle mélange deux structures différentes ?",
        "options": ["« Je vous saurais gré de bien vouloir... » est correct (du verbe savoir gré), « Je vous serais gré » est une faute fréquente", "« Je vous prie d'agréer »", "« Veuillez accepter nos remerciements »"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1406",
        "question": "Pourquoi l'Académie française déconseille-t-elle « impacter » au profit de « toucher » ou « avoir des répercussions » ?",
        "options": ["C'est un calque barbare du verbe anglais « to impact » qui appauvrit la richesse des verbes français existants", "C'est un mot trop difficile à prononcer phonétiquement", "C'est un terme réservé exclusivement à l'astronomie des météorites"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },

    # --- VOCABULAIRE & REGISTRES DE LANGUE (32 questions: fr_1407 - fr_1438) ---
    {
        "id": "fr_1407",
        "question": "Que signifie l'adjectif « roboratif » dans un registre soutenu ?",
        "options": ["Qui redonne des forces, fortifiant et revigorant (au propre comme au figuré)", "Qui est rigide et manque d'humanité comme un automate", "Qui a été endommagé par l'humidité et la moisissure"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1408",
        "question": "Quel terme appartient au registre soutenu pour désigner un flatteur servile et intéressé ?",
        "options": ["Un sycophante (ou courtisan obséquieux)", "Un mécène éclairé", "Un spadassin intrépide"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1409",
        "question": "Quel mot du registre courant correspond au terme familier « pige » (dans « avoir 20 piges ») ?",
        "options": ["An (ou année)", "Centimètre", "Échelon de carrière"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1410",
        "question": "Que signifie le nom féminin « inanité » ?",
        "options": ["Le caractère de ce qui est vide, inutile, vain et sans valeur réelle", "La faim causée par un manque absolu de nourriture", "Une colère furieuse et destructrice"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1411",
        "question": "Quel est le sens de l'adjectif « contempteur » ?",
        "options": ["Une personne qui méprise, dénigre ou critique sévèrement quelque chose", "Un admirateur passionné d'art contemporain", "Un observateur silencieux et neutre"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1412",
        "question": "Que désigne un « thuriféraire » en français soigné ?",
        "options": ["Une personne qui loue et flatte quelqu'un de façon dithyrambique et outrancière", "Un fabricant d'instruments de musique à vent", "Un gardien de musée archéologique"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1413",
        "question": "Quel est l'antonyme exact de l'adjectif « délétère » ?",
        "options": ["Salubre (ou bénéfique, vivifiant)", "Toxique", "Nuisible"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1414",
        "question": "Que signifie « sagacité » dans la description d'une faculté intellectuelle ?",
        "options": ["Une grande finesse d'esprit, de la pénétration et de la perspicacité", "Une mémoire infaillible des dates historiques", "Une facilité naturelle pour l'apprentissage des langues"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1415",
        "question": "Quel terme familier est un équivalent du verbe « dormir » ?",
        "options": ["Pioncer (ou roupiller)", "Bouquiner", "Rigoler"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1416",
        "question": "Que qualifie le mot « contingent » en philosophie et vocabulaire savant ?",
        "options": ["Ce qui peut arriver ou ne pas arriver, ce qui n'est pas nécessaire", "Ce qui est fixé de manière irrévocable par le destin", "Ce qui concerne le service militaire obligatoire"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1417",
        "question": "Quel préfixe d'origine latine signifie « tout » ou « universellement » ?",
        "options": ["Omni- (ex: omnipotent, omniscient)", "Poly-", "Pseudo-"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1418",
        "question": "Quel est le registre de la phrase : « Cette humble masure offre un asile précaire » ?",
        "options": ["Soutenu", "Familier", "Vulgaire"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1419",
        "question": "Que signifie le mot « ire » en langue littéraire ancienne ?",
        "options": ["La colère (ou le courroux)", "La joie débordante", "La terreur panique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1420",
        "question": "Quel adjectif qualifie une personne qui refuse de pardonner et conserve une rancune tenace ?",
        "options": ["Rancunier (ou vindicatif)", "Magnanime", "Clément"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1421",
        "question": "Que désigne le terme « panacée » ?",
        "options": ["Un remède prétendu universel contre tous les maux", "Une collection complète de cartes géographiques", "Une célébration religieuse solennelle"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1422",
        "question": "Quel mot savant désigne l'aversion instinctive ou la haine pour l'espèce humaine tout entière ?",
        "options": ["La misanthropie", "L'anthropophagie", "La philanthropie"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1423",
        "question": "Que signifie l'adjectif « sibyllin » ?",
        "options": ["Dont le sens est obscur, mystérieux et énigmatique comme les oracles antiques", "Qui est d'une clarté évidente et indiscutable", "Qui provoque un sommeil immédiat"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1424",
        "question": "Quel est le synonyme soutenu de « généreux » et « indulgent » dans l'exercice du pouvoir ?",
        "options": ["Magnanime", "Malveillant", "Mégalomane"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1425",
        "question": "Dans le registre familier, que signifie « se faire la malle » ?",
        "options": ["Prendre la fuite ou s'évader", "Préparer ses valises pour un voyage d'affaires", "Ranger soigneusement ses effets personnels"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1426",
        "question": "Que signifie l'adjectif « frugal » appliqué à un repas ?",
        "options": ["Simple, modeste, mesuré et sans luxe", "Gargantuesque et opulent", "Composé uniquement de fruits exotiques"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1427",
        "question": "Quel mot désigne une personne qui étudie et collectionne les monnaies et médailles anciennes ?",
        "options": ["Un numismate", "Un philatéliste", "Un bibliophile"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1428",
        "question": "Que veut dire « marasme » dans le domaine économique ou moral ?",
        "options": ["Une période de stagnation prolongée, d'engourdissement ou d'inactivité complète", "Une croissance insolente et florissante", "Une guerre civile armée"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1429",
        "question": "Quel mot désigne une contradiction apparente mais vraie dans son raisonnement profond ?",
        "options": ["Un paradoxe", "Un paradigme", "Un paroxysme"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1430",
        "question": "Que qualifie l'adjectif « apocryphe » ?",
        "options": ["Un texte dont l'authenticité est douteuse ou contestée", "Un manuscrit rédigé sur du parchemin médiéval", "Un poème en vers libres sans rimes"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1431",
        "question": "Quel terme familier désigne le visage ou la tête d'une personne ?",
        "options": ["La tronche (ou la bouille)", "La liquette", "La tignasse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1432",
        "question": "Que signifie « idoine » en registre soutenu ?",
        "options": ["Qui convient parfaitement et de manière appropriée à la situation", "Qui est d'une forme géométrique ovale", "Qui est dépourvu d'intelligence pratique"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1433",
        "question": "Quel suffixe d'origine grecque désigne la haine ou la peur pathologique d'une chose ?",
        "options": ["-phobie", "-philie", "-mancie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1434",
        "question": "Que signifie « s'épancher » lorsqu'il s'agit des sentiments intimes ?",
        "options": ["Confier librement ses peines et ses émotions à autrui", "Réprimer ses larmes avec fierté", "Se taire obstinément en présence de témoins"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1435",
        "question": "Quel adjectif qualifie une personne capable d'accomplir des prodiges d'éloquence et de conviction ?",
        "options": ["Éloquent", "Inaudible", "Bafouilleur"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1436",
        "question": "Que signifie l'adjectif « prolifique » pour un auteur ou artiste ?",
        "options": ["Qui produit une très grande quantité d'œuvres au cours de son existence", "Qui cesse prématurément de publier après un premier succès", "Qui travaille en secret sans jamais diffuser ses créations"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1437",
        "question": "Quel mot du registre familier signifie « comprendre » ou « saisir » une idée ?",
        "options": ["Piger", "Chiner", "Bousiller"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1438",
        "question": "Que signifie le nom féminin « acrimonie » ?",
        "options": ["Une humeur amère, acerbe et agressive qui s'exprime dans les paroles", "Une politesse exquise et raffinée", "Un parfum floral très délicat"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },

    # --- FIGURES DE STYLE & RHÉTORIQUE (31 questions: fr_1439 - fr_1469) ---
    {
        "id": "fr_1439",
        "question": "Quelle figure de style est employée dans : « Il est monté sur scène, vêtu de probité candide et de lin blanc » ?",
        "options": ["Un zeugma (attelage d'un élément moral abstrait et d'un élément concret)", "Un chiasme", "Une antiphrase"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1440",
        "question": "Dans « Il faut manger pour vivre et non vivre pour manger » (Molière), quelle figure ordonne les termes en miroir ?",
        "options": ["Un chiasme", "Une antithèse", "Une gradation"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1441",
        "question": "Quelle figure de style caractérise l'association de termes contraires : « Un silence assourdissant » ?",
        "options": ["Un oxymore", "Une périphrase", "Une hyperbole"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1442",
        "question": "Dans « Rome a condamné, la France a applaudi », quelle figure désigne les gouvernements ou peuples par leur capitale ou pays ?",
        "options": ["Une métonymie", "Une personnification", "Une litote"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1443",
        "question": "Quelle figure de style consiste à répéter la fin d'une proposition au début de la suivante ?",
        "options": ["L'anadiplose", "L'anaphore", "L'épiphore"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1444",
        "question": "Dans « Ce n'est pas bête du tout ! » pour signifier que c'est une excellente idée, quelle figure emploie-t-on ?",
        "options": ["Une litote", "Un euphémisme", "Une métaphore"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1445",
        "question": "Quelle figure de style consiste à énoncer une proposition sous forme de question sans attendre de réponse réelle ?",
        "options": ["La question rhétorique (ou oratoire)", "L'interrogation totale", "L'aporie dialogique"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1446",
        "question": "Dans « Sous son aile protectrice, la nuit veillait sur la cité », quelle figure prête à la nuit des traits d'être vivant ?",
        "options": ["La personnification", "La métonymie", "L'antithèse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1447",
        "question": "Quelle figure de style consiste à accumuler des termes pour créer un effet d'abondance ou de profusion ?",
        "options": ["L'accumulation (ou énumération)", "L'ellipse", "L'apocope"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1448",
        "question": "Dans « Il a les yeux plus gros que le ventre », quelle figure exagère comiquement la réalité ?",
        "options": ["Une hyperbole", "Un euphémisme", "Un chiasme"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1449",
        "question": "Quelle figure associe deux sensations de nature différente (ex: « Une voix chaude », « Un parfum vert ») ?",
        "options": ["La synesthésie", "L'onomatopée", "L'assonance"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1450",
        "question": "Dans « Les non-voyants » pour désigner les personnes aveugles, quelle figure de politesse ou de ménagement est utilisée ?",
        "options": ["Un euphémisme", "Une antiphrase", "Un oxymore"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1451",
        "question": "Quelle figure de style consiste à répéter le même mot au début et à la fin d'une même proposition ?",
        "options": ["L'épanadiplose", "L'anaphore", "L'allitération"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1452",
        "question": "Dans « Le vent hurlait dans les branches nues », quelle figure donne au vent le cri d'une créature animale ?",
        "options": ["La personnification", "La métonymie", "La périphrase"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1453",
        "question": "Quelle est la figure qui consiste à employer un mot pour un autre en raison d'un lien logique de causalité ou de matière ?",
        "options": ["La métonymie", "L'oxymore", "La tautologie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1454",
        "question": "Dans « Marcher à pas comptés », quelle figure suggère la lenteur et la prudence ?",
        "options": ["Une métaphore", "Une anaphore", "Une antithèse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1455",
        "question": "Quelle figure consiste à ajouter à une phrase déjà complète un élément inattendu qui prolonge l'idée ?",
        "options": ["L'hyperbate", "L'anacoluthe", "L'aposiopèse"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1456",
        "question": "Dans « C'est du joli ! » lancé à un enfant qui a fait une bêtise, quelle figure exprime l'ironie ?",
        "options": ["L'antiphrase", "La litote", "L'allégorie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1457",
        "question": "Comment appelle-t-on l'interruption brusque d'une phrase par des points de suspension traduisant une émotion ou une menace ?",
        "options": ["L'aposiopèse (ou réticence)", "L'asynchronisme", "L'attelage"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1458",
        "question": "Quelle figure de style utilise une comparaison directe et implicite sans mot de liaison comparatif ?",
        "options": ["La métaphore", "La comparaison", "Le chiasme"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1459",
        "question": "Dans « Un jour noir comme la nuit », quelle figure emploie l'outil « comme » pour rapprocher deux éléments ?",
        "options": ["La comparaison", "La métonymie", "L'oxymore"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1460",
        "question": "Quelle figure consiste à faire entendre la répétition d'une même voyelle dans un vers ou une phrase poétique ?",
        "options": ["L'assonance", "L'allitération", "La diérèse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1461",
        "question": "Dans « Tout m'afflige et me nuit et conspire à me nuire » (Racine), quelle figure répète la conjonction « et » ?",
        "options": ["La polysyndète", "L'asyndète", "L'ellipse"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1462",
        "question": "Quelle figure consiste à feindre d'ignorer ou d'hésiter entre plusieurs interprétations possibles pour stimuler la réflexion ?",
        "options": ["L'aporie (ou dubitation)", "L'apologue", "L'aphorisme"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1463",
        "question": "Dans « Le roi des animaux » pour désigner le lion, quelle figure de style remplace le mot par une formule descriptive ?",
        "options": ["Une périphrase", "Une métonymie", "Une hyperbole"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1464",
        "question": "Quelle figure de style repose sur la répétition d'un même mot avec des sens ou fonctions grammaticales différentes ?",
        "options": ["L'antanaclase", "L'antithèse", "L'anaphore"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1465",
        "question": "Dans « Il a croisé le fer avec son rival », quelle figure de style désigne l'épée par sa matière ?",
        "options": ["Une métonymie (la matière pour l'objet)", "Une antiphrase", "Un euphémisme"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1466",
        "question": "Quelle figure consiste à ordonner une série de termes selon une progression descendante en force ou intensité ?",
        "options": ["La gradation descendante (ou dégressive)", "L'anaphore inversée", "L'ellipse progressive"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1467",
        "question": "Dans « Ô temps ! suspends ton vol » (Lamartine), quelle figure interpelle directement une entité abstraite ?",
        "options": ["L'apostrophe", "L'apocope", "L'antiphrase"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1468",
        "question": "Quelle figure consiste en la reprise immédiate d'un mot pour lui donner un relief émotionnel fort ?",
        "options": ["L'épanalepse", "Le zeugma", "Le chiasme"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1469",
        "question": "Quelle figure consiste à employer un mot pour imiter phonétiquement un bruit naturel (ex: « tic-tac », « glouglou ») ?",
        "options": ["L'onomatopée", "L'assonance", "L'allitération"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },

    # --- LITTÉRATURE & CULTURE LITTÉRAIRE (31 questions: fr_1470 - fr_1500) ---
    {
        "id": "fr_1470",
        "question": "Quel écrivain français du XIXe siècle a écrit le roman d'aventures « Vingt Mille Lieues sous les mers » ?",
        "options": ["Jules Verne", "Alexandre Dumas", "Alphonse Daudet"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1471",
        "question": "Qui a écrit les célèbres « Fables » morales au XVIIe siècle, dont « Le Corbeau et le Renard » ?",
        "options": ["Jean de La Fontaine", "Nicolas Boileau", "Charles Perrault"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1472",
        "question": "Dans quel roman d'Émile Zola découvre-t-on le quotidien éprouvant des mineurs de fond dans le Nord de la France ?",
        "options": ["Germinal", "L'Assommoir", "La Bête humaine"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1473",
        "question": "Quel poète romantique a écrit le célèbre poème « Demain, dès l'aube... » en hommage à sa fille Léopoldine ?",
        "options": ["Victor Hugo", "Alphonse de Lamartine", "Alfred de Vigny"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1474",
        "question": "Quel auteur français est considéré comme le père du roman d'analyse psychologique avec « La Princesse de Clèves » (1678) ?",
        "options": ["Madame de La Fayette", "Madame de Sévigné", "George Sand"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1475",
        "question": "Quel dramaturge classique a écrit « Le Cid », « Horace » et « Cinna » ?",
        "options": ["Pierre Corneille", "Jean Racine", "Molière"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1476",
        "question": "Qui est l'auteur du conte philosophique « Zadig ou la Destinée » paru en 1747 ?",
        "options": ["Voltaire", "Montesquieu", "Diderot"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1477",
        "question": "Quel poète maudit a rédigé « Le Bateau ivre » à l'âge de 17 ans ?",
        "options": ["Arthur Rimbaud", "Paul Verlaine", "Stéphane Mallarmé"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1478",
        "question": "Quel roman de Guy de Maupassant met en scène l'ascension sociale sans scrupule de Georges Duroy ?",
        "options": ["Bel-Ami", "Une vie", "Pierre et Jean"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1479",
        "question": "Quelle forme poétique japonaise de 17 syllabes (5-7-5) a été adoptée par de nombreux poètes francophones ?",
        "options": ["Le haïku", "La ballade", "Le rondeau"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1480",
        "question": "Quel écrivain humaniste de la Renaissance est le créateur des géants Pantagruel et Gargantua ?",
        "options": ["François Rabelais", "Michel de Montaigne", "Étienne de La Boétie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1481",
        "question": "Quel est le nom de la femme de lettres qui a écrit « La Mare au diable » et « François le Champi » sous un pseudonyme masculin ?",
        "options": ["George Sand (Aurore Dupin)", "Colette", "Simone de Beauvoir"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1482",
        "question": "Dans le théâtre classique français, quelle règle des trois unités préconise Nicolas Boileau dans « L'Art poétique » ?",
        "options": ["Unité de temps, de lieu et d'action (« En un lieu, en un jour, un seul fait accompli »)", "Unité de genre, de style et de costume", "Unité de langue, de mesure et de décor"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1483",
        "question": "Quel roman dystopique ou philosophique d'Albert Camus relate l'épidémie qui frappe la ville d'Oran ?",
        "options": ["La Peste", "L'Exil et le Royaume", "Caligula"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1484",
        "question": "Qui a écrit l'essai féministe majeur « Le Deuxième Sexe » paru en 1949 ?",
        "options": ["Simone de Beauvoir", "Marguerite Duras", "Nathalie Sarraute"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1485",
        "question": "Quel est le mètre poétique le plus prestigieux et traditionnel de la poésie classique française ?",
        "options": ["L'alexandrin (12 syllabes)", "Le décasyllabe (10 syllabes)", "L'octosyllabe (8 syllabes)"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1486",
        "question": "Quel roman de Beaumarchais a inspiré un opéra célèbre de Mozart ?",
        "options": ["Le Mariage de Figaro", "Le Barbier de Séville", "La Mère coupable"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1487",
        "question": "Quelle autrice française a obtenu le Prix Nobel de littérature en 2022 ?",
        "options": ["Annie Ernaux", "Marguerite Yourcenar", "Leïla Slimani"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1488",
        "question": "Quel écrivain du XVIIIe siècle a dirigé la monumentale entreprise de « L'Encyclopédie » avec d'Alembert ?",
        "options": ["Denis Diderot", "Jean-Jacques Rousseau", "Condillac"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1489",
        "question": "Dans « Le Petit Prince », quelle est la célèbre phrase confiée par le Renard au prince ?",
        "options": ["« On ne voit bien qu'avec le cœur. L'essentiel est invisible pour les yeux. »", "« Le temps perdu ne se rattrape jamais. »", "« Tous les hommes sont des étoiles dans la nuit. »"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1490",
        "question": "Quel recueil poétique de Guillaume Apollinaire publié en 1913 a révolutionné la poésie en supprimant la ponctuation ?",
        "options": ["Alcools", "Calligrammes", "Les Poèmes à Lou"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1491",
        "question": "Quel héros de roman de Stendhal oscille entre la carrière militaire et la prêtrise dans « Le Rouge et le Noir » ?",
        "options": ["Julien Sorel", "Fabrice del Dongo", "Lucien Leuwen"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1492",
        "question": "Qui a écrit la pièce absurde « Rhinocéros » où les habitants d'une ville se métamorphosent peu à peu ?",
        "options": ["Eugène Ionesco", "Jean Genet", "Arthur Adamov"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1493",
        "question": "Quelle femme de lettres est devenue la première femme élue à l'Académie française en 1980 ?",
        "options": ["Marguerite Yourcenar", "Colette", "Simone Veil"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1494",
        "question": "Quel roman de Marcel Proust ouvre la fresque monumentale de « À la recherche du temps perdu » ?",
        "options": ["Du côté de chez Swann", "À l'ombre des jeunes filles en fleurs", "Le Côté de Guermantes"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1495",
        "question": "Quel poète symboliste est l'auteur du sonnet « L'Albatros » figurant dans « Les Fleurs du mal » ?",
        "options": ["Charles Baudelaire", "Stéphane Mallarmé", "Paul Valéry"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1496",
        "question": "Quel dramaturge a mis en scène l'avare Harpagon prêt à tout pour protéger sa précieuse cassette ?",
        "options": ["Molière", "Marivaux", "Beaumarchais"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1497",
        "question": "Qui a écrit « Voyage au bout de la nuit » paru en 1932 ?",
        "options": ["Louis-Ferdinand Céline", "André Malraux", "François Mauriac"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1498",
        "question": "Quel est le nom de la césure qui divise un vers alexandrin classique en deux moitiés égales de six syllabes ?",
        "options": ["La césure à l'hémistiche", "L'enjambement lyrique", "La synérèse métrique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1499",
        "question": "Dans quel roman d'Honoré de Balzac suit-on le sacrifice paternel absolu pour ses filles indignes ?",
        "options": ["Le Père Goriot", "Eugénie Grandet", "Illusions perdues"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1500",
        "question": "Quel poète humaniste de la Pléiade a écrit « Les Regrets » lors de son séjour décevant à Rome ?",
        "options": ["Joachim Du Bellay", "Pierre de Ronsard", "Étienne Jodelle"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    }
]

def main():
    with open('questions/languages/french.json', 'r', encoding='utf-8') as f:
        data = json.load(f)

    existing_ids = {q['id'] for q in data}
    existing_texts = {q['question'].strip().lower() for q in data}

    for q in new_questions:
        assert q['id'] not in existing_ids, f"Duplicate ID: {q['id']}"
        assert q['question'].strip().lower() not in existing_texts, f"Duplicate question text: {q['question']}"
        assert len(q['options']) == 3, f"Question {q['id']} must have exactly 3 options"
        assert 0 <= q['answer'] <= 2, f"Question {q['id']} answer out of range: {q['answer']}"
        assert q['difficulty'] in ['easy', 'medium', 'hard', 'expert'], f"Invalid difficulty in {q['id']}"
        assert q['category'], f"Missing category in {q['id']}"
        for opt in q['options']:
            assert opt.strip(), f"Empty option in {q['id']}"
        existing_ids.add(q['id'])
        existing_texts.add(q['question'].strip().lower())

    data.extend(new_questions)

    with open('questions/languages/french.json', 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=2)

    print(f"Batch 07 appended successfully! Total in french.json: {len(data)}")

if __name__ == '__main__':
    main()
