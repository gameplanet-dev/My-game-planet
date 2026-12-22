# -*- coding: utf-8 -*-
"""
Batch 06: Questions fr_1001 to fr_1250 (250 genuine French questions)
Categories:
- Compétences de communication: 31 questions (fr_1001 - fr_1031)
- Expressions idiomatiques & Proverbes: 31 questions (fr_1032 - fr_1062)
- Grammaire & Syntaxe: 31 questions (fr_1063 - fr_1093)
- Orthographe & Accords: 31 questions (fr_1094 - fr_1124)
- Difficultés & Pièges de la langue: 31 questions (fr_1125 - fr_1155)
- Vocabulaire & Registres de langue: 31 questions (fr_1156 - fr_1186)
- Figures de style & Rhétorique: 32 questions (fr_1187 - fr_1218)
- Littérature & Culture littéraire: 32 questions (fr_1219 - fr_1250)
Total: 250 questions
"""

import json

new_questions = [
    # --- COMPÉTENCES DE COMMUNICATION (31 questions: fr_1001 - fr_1031) ---
    {
        "id": "fr_1001",
        "question": "En négociation selon le modèle de Harvard, qu'est-ce que la notion de « BATNA » (ou MESORE en français) ?",
        "options": ["La meilleure solution de rechange en cas d'échec des négociations", "Le montant maximal du budget alloué au projet", "Le premier compromis proposé par l'acheteur"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1002",
        "question": "Quel comportement démontre une véritable écoute active lors d'un échange conflictuel ?",
        "options": ["Interrompre immédiatement pour corriger une erreur factuelle", "Reformuler avec calme les émotions et les faits exprimés par l'autre", "Fixer son écran pour ne pas paraître intimidant"],
        "answer": 1,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1003",
        "question": "Dans la méthode de communication DESC, que signifie la lettre « S » ?",
        "options": ["Solutions constructives", "Sanction immédiate", "Silence stratégique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1004",
        "question": "Quel est l'objectif principal d'un « pitch d'ascenseur » (elevator pitch) ?",
        "options": ["Présenter un projet de manière percutante en moins de deux minutes", "Rédiger un compte-rendu exhaustif d'une assemblée générale", "Négocier les clauses juridiques détaillées d'une fusion"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1005",
        "question": "Quelle attitude non verbale est perçue comme un signe d'ouverture et d'assurance ?",
        "options": ["Garder les bras croisés et le regard fuyant", "Avoir une posture droite, épaules détendues et mains visibles", "Regarder sa montre toutes les trois minutes"],
        "answer": 1,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1006",
        "question": "En gestion d'équipe, que favorise un leader qui utilise le questionnement appréciatif ?",
        "options": ["Il met en lumière les réussites et les forces collectives pour progresser", "Il recherche en priorité le coupable d'un dysfonctionnement", "Il impose des sanctions disciplinaires sans concertation"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1007",
        "question": "Quel est le risque majeur d'un message professionnel contenant trop d'implicites ?",
        "options": ["Une surinterprétation erronée et des malentendus d'exécution", "Une lecture trop rapide sans aucune objection", "Une validation automatique par la hiérarchie"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1008",
        "question": "Dans le modèle de communication de Jakobson, quelle fonction du langage vise directement à agir sur le destinataire ?",
        "options": ["La fonction conative", "La fonction expressive", "La fonction phatique"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1009",
        "question": "Lors d'une réunion de cadrage, quelle technique permet d'éviter la pensée de groupe conformiste ?",
        "options": ["Nommer un « avocat du diable » chargé de challenger les hypothèses", "Interdire toute question avant la fin de l'intervention", "Faire voter à main levée dès la première minute"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1010",
        "question": "Quelle formule épistolaire est recommandée pour s'adresser respectueusement à un avocat ou un notaire en France ?",
        "options": ["Maître", "Monsieur le Conseiller", "Votre Excellence"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1011",
        "question": "Que traduit l'effet de halo dans une première impression interpersonnelle ?",
        "options": ["La tendance à généraliser une caractéristique positive perçue à toute la personnalité", "Le refus systématique d'écouter les consignes de sécurité", "L'incapacité de mémoriser les prénoms des nouveaux collègues"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1012",
        "question": "En communication assertive, que signifie « faire l'édredon » face à une critique agressive ?",
        "options": ["Amortir l'attaque en restant calme sans riposter agressivement", "Faire semblant de s'endormir pour couper court au dialogue", "Pleurer ostensiblement pour susciter la culpabilité d'autrui"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1013",
        "question": "Dans un échange interculturel, qu'est-ce qu'une culture « à contexte fort » selon Edward T. Hall ?",
        "options": ["Une culture où la majeure partie du sens repose sur le non-dit et les relations", "Une culture où tout doit être consigné par écrit de façon exhaustive", "Une culture qui refuse tout usage de la communication électronique"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1014",
        "question": "Quel est l'effet d'une reformulation en miroir (ou écho) dans un entretien ?",
        "options": ["Elle montre à l'interlocuteur qu'on a bien reçu ses mots clés sans déformer sa pensée", "Elle crée un écho sonore désagréable dans la pièce", "Elle contredit immédiatement la thèse adverse"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1015",
        "question": "Quelle est la meilleure façon de gérer le trac avant une prise de parole publique ?",
        "options": ["Pratiquer des respirations abdominales profondes et visualiser positivement son discours", "Boire trois tasses d'expresso très serré juste avant d'entrer", "Parler deux fois plus vite pour abréger l'épreuve"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1016",
        "question": "Qu'appelle-t-on le « biais de confirmation » en argumentation ?",
        "options": ["Ne retenir que les informations validant ses propres croyances préexistantes", "Confirmer par écrit chaque mot prononcé oralement", "Approuver systématiquement les idées de son supérieur hiérarchique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1017",
        "question": "Dans une communication de crise, quel principe est primordial pour préserver la confiance du public ?",
        "options": ["La transparence rapide et la prise de responsabilité factuelle", "Le démenti catégorique sans vérification préalable", "Le silence total pendant plusieurs semaines"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1018",
        "question": "Quel canal de communication est le plus adapté pour annoncer une décision sensible touchant personnellement un collaborateur ?",
        "options": ["Un entretien individuel en face-à-face", "Un courriel groupé envoyé en copie cachée", "Un message vocal sur une messagerie instantanée"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1019",
        "question": "Que préconise la règle des 3V d'Albert Mehrabian concernant l'impact global d'un message émotionnel ?",
        "options": ["Le visuel et le vocal pèsent davantage que le contenu purement verbal", "Seuls les mots choisis ont une réelle influence sur la persuasion", "Le volume sonore doit toujours dépasser celui de l'auditoire"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1020",
        "question": "Quelle démarche caractérise la négociation intégrative ?",
        "options": ["Rechercher des solutions mutuellement bénéfiques de type gagnant-gagnant", "Écraser son adversaire pour rafler la totalité des gains", "Quitter la table dès le premier désaccord financier"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1021",
        "question": "Lors d'une présentation visuelle (diaporama), quelle bonne pratique facilite la rétention d'information ?",
        "options": ["Limiter le texte par diapositive et privilégier des schémas explicatifs clairs", "Remplir chaque écran de paragraphes rédigés en petits caractères", "Multiplier les animations clignotantes de différentes couleurs"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1022",
        "question": "En analyse transactionnelle, quel état du Moi communique de manière factuelle et objective sans charge émotionnelle excessive ?",
        "options": ["L'état Adulte", "L'état Enfant Rebelle", "L'état Parent Critique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1023",
        "question": "Quelle technique de questionnement permet d'explorer en profondeur un problème sous-jacent ?",
        "options": ["La technique des « Cinq Pourquoi »", "L'interrogation par ultimatum binaire", "Le questionnaire à questions fermées"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1024",
        "question": "Qu'appelle-t-on le « disque rayé » en affirmation de soi ?",
        "options": ["Répéter calmement son message ou refus sans hausser le ton ni se justifier à l'excès", "Parler d'une voix chevrotante pour apaiser la tension", "Citer sans cesse les mêmes proverbes dans une discussion"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1025",
        "question": "Que signifie le concept de proxémie développé par l'anthropologue Edward T. Hall ?",
        "options": ["L'étude de l'usage des distances physiques dans les interactions humaines", "La mesure de la vitesse d'élocution chez les orateurs politiques", "L'analyse des correspondances manuscrites du XIXe siècle"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1026",
        "question": "Dans une communication écrite persuasive, quelle méthode structure le message en 4 phases : Attention, Intérêt, Désir, Action ?",
        "options": ["La méthode AIDA", "La matrice SWOT", "La grille de Blake et Mouton"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1027",
        "question": "En rhétorique classique, quelle dimension du discours repose sur la crédibilité morale et la réputation de l'orateur ?",
        "options": ["L'Ethos", "Le Pathos", "Le Logos"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1028",
        "question": "Lors d'un débriefing de projet, quelle question favorise un retour d'expérience constructif sans susciter de réflexe défensif ?",
        "options": ["Qu'avons-nous appris de cette étape et que pouvons-nous améliorer ?", "Qui est responsable de ce fiasco évident ?", "Pourquoi n'avez-vous pas appliqué mes ordres à la lettre ?"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1029",
        "question": "Dans le cadre de l'intelligence émotionnelle, qu'est-ce que l'empathie cognitive ?",
        "options": ["La capacité de comprendre intellectuellement le point de vue d'autrui sans nécessairement ressentir son émotion", "L'obligation morale de partager chaque peine d'un collaborateur", "La mémorisation intégrale des antécédents familiaux de ses collègues"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1030",
        "question": "Quelle attitude est à proscrire pour garantir la sérénité d'un échange professionnel ?",
        "options": ["L'attaque personnelle ad hominem et les jugements dévalorisants", "L'écoute bienveillante et silencieuse", "La prise de notes synthétiques avec l'accord de l'interlocuteur"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1031",
        "question": "Quel est le rôle du silence dans un plaidoyer ou une allocution solennelle ?",
        "options": ["Créer une respiration, souligner une idée clé et mobiliser l'attention de l'auditoire", "Combler un trou de mémoire de manière embarrassante", "Autoriser le public à quitter discrètement la salle"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },

    # --- EXPRESSIONS IDIOMATIQUES & PROVERBES (31 questions: fr_1032 - fr_1062) ---
    {
        "id": "fr_1032",
        "question": "Que signifie l'expression « tirer son épingle du jeu » ?",
        "options": ["Se dégager habilement d'une situation délicate sans subir de dommage", "Gagner à un jeu de cartes traditionnel", "Tricher discrètement lors d'un concours public"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1033",
        "question": "Que veut dire « se faire l'avocat du diable » ?",
        "options": ["Défendre volontairement une opinion contestable pour stimuler le débat", "Plaider la cause d'un criminel récidiviste au tribunal", "Pratiquer des rituels occultes interdits"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1034",
        "question": "Que signifie le proverbe « Il ne faut pas jeter le bébé avec l'eau du bain » ?",
        "options": ["Il ne faut pas éliminer ce qui est précieux en voulant se débarrasser du superflu", "Il faut veiller scrupuleusement à la température de l'eau des nourrissons", "Il faut changer d'avis chaque fois qu'un obstacle surgit"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1035",
        "question": "Que signifie l'expression « couper l'herbe sous le pied de quelqu'un » ?",
        "options": ["Devancer quelqu'un et déjouer ses projets en prenant l'avantage avant lui", "Aider un jardinier à tondre sa pelouse", "Empêcher physiquement un marcheur d'avancer"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1036",
        "question": "Que veut dire « tomber de Charybde en Scylla » ?",
        "options": ["Échapper à un péril pour retomber dans un danger encore plus grand", "Voyager paisiblement à travers la Méditerranée", "Remporter deux victoires éclatantes successives"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1037",
        "question": "Quelle est la signification de l'expression « mettre de l'eau dans son vin » ?",
        "options": ["Modérer ses exigences, tempérer son ardeur ou ses prétentions", "Altérer délibérément la qualité d'un grand cru viticole", "Refuser catégoriquement toute forme de négociation"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1038",
        "question": "Que signifie le proverbe « Pierre qui roule n'amasse pas mousse » ?",
        "options": ["Une vie trop instable et vagabonde ne permet pas d'accumuler des biens durables", "Seuls les esprits calmes peuvent devenir riches", "La pratique du sport régulier préserve les articulations"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1039",
        "question": "Que signifie « avoir le compas dans l'œil » ?",
        "options": ["Évaluer les distances et les proportions avec une grande précision visuelle", "Souffrir d'une blessure oculaire au travail", "Avoir un regard perçant et inquisiteur qui effraie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1040",
        "question": "Que veut dire « battre la campagne » dans un sens figuré ?",
        "options": ["Divaguer, tenir des propos incohérents ou délirants", "Chasser le gibier à travers champs et bois", "Participer activement à une campagne électorale rurale"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1041",
        "question": "Que signifie l'expression « prendre le taureau par les cornes » ?",
        "options": ["Affronter une difficulté avec courage, détermination et sans hésiter", "Participer à une corrida traditionnelle en Espagne", "Se quereller violemment avec son voisin d'immeuble"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1042",
        "question": "Que signifie le proverbe « Qui veut noyer son chien l'accuse de la rage » ?",
        "options": ["On invente facilement des torts imaginaires à celui qu'on souhaite éliminer", "La rage est une maladie très contagieuse chez les animaux", "Il faut toujours se méfier des animaux errants"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1043",
        "question": "Que veut dire « se jeter dans la gueule du loup » ?",
        "options": ["S'exposer témérairement et de plein gré à un péril certain", "Pratiquer la spéléologie sans matériel de secours", "Adopter un comportement agressif envers ses supérieurs"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1044",
        "question": "Que signifie « faire d'une pierre deux coups » ?",
        "options": ["Atteindre deux objectifs différents grâce à une seule action", "Lancer des projectiles avec une précision redoutable", "Dépenser deux fois plus de ressources que prévu"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1045",
        "question": "Que veut dire « avoir une épée de Damoclès au-dessus de la tête » ?",
        "options": ["Être sous la menace constante et imminente d'un grave danger", "Posséder une arme de collection de très grande valeur", "Être désigné pour commander une expédition militaire"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1046",
        "question": "Que signifie l'expression « brûler ses vaisseaux » ?",
        "options": ["S'engager irrévocablement dans une voie en s'interdisant tout repli possible", "Incendier des navires de commerce par négligence", "Dépenser sans compter l'héritage familial"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1047",
        "question": "Que signifie le proverbe « À bon entendeur, salut » ?",
        "options": ["Avis à celui qui comprend le sous-entendu d'en tirer profit ou garde", "Bienvenue à tous ceux qui écoutent attentivement la musique", "Salutation joyeuse adressée à un ami de longue date"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1048",
        "question": "Que veut dire « être sur la sellette » ?",
        "options": ["Être exposé aux critiques, aux interrogatoires ou à un jugement sévère", "Monter à cheval sur une selle inconfortable", "Avoir une promotion prestigieuse dans son entreprise"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1049",
        "question": "Que signifie « jeter de l'huile sur le feu » ?",
        "options": ["Envenimer une querelle ou attiser la colère déjà présente", "Éteindre rapidement un incendie domestique", "Cuisiner des plats très gras à haute température"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1050",
        "question": "Que signifie l'expression « décrocher la timbale » ?",
        "options": ["Obtenir le succès convoité ou remporter le premier prix", "Casser un récipient en argent massif", "Voler un objet de peu de valeur dans une brocante"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1051",
        "question": "Que signifie le proverbe « Les petits ruisseaux font les grandes rivières » ?",
        "options": ["L'accumulation de petits efforts ou de petites économies produit de grands résultats", "L'eau courante est indispensable à la survie des forêts", "Les inondations proviennent toujours des cours d'eau secondaires"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1052",
        "question": "Que veut dire « noyer le poisson » ?",
        "options": ["Embrouiller volontairement une affaire pour éluder les vraies questions", "Pêcher à la ligne au coucher du soleil", "Sauver un animal aquatique en le remettant à l'eau"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1053",
        "question": "Que signifie « donner de la confiture aux cochons » ?",
        "options": ["Offrir des choses précieuses ou raffinées à quelqu'un incapable de les apprécier", "Nourrir convenablement les animaux d'une ferme pédagogique", "Gaspiller inutilement des denrées alimentaires périmées"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1054",
        "question": "Quelle est l'origine mythologique de l'expression « le talon d'Achille » ?",
        "options": ["L'unique point vulnérable du héros grec, tenu par le pied lors de son bain dans le Styx", "La chaussure préférée d'un dieu de l'Olympe", "Une danse traditionnelle de guerriers spartiates"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1055",
        "question": "Que veut dire « payer en monnaie de singe » ?",
        "options": ["Payer par des plaisanteries, des grimaces ou de fausses promesses plutôt qu'en argent", "Utiliser une devise étrangère dévaluée lors d'un voyage", "Acheter des animaux exotiques au marché noir"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1056",
        "question": "Que signifie le proverbe « Chat échaudé craint l'eau froide » ?",
        "options": ["Celui qui a déjà souffert d'une expérience redoute même les apparences de danger", "Les chats détestent naturellement être mouillés", "Il ne faut jamais baigner un félin dans de l'eau tiède"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1057",
        "question": "Que signifie « faire chou blanc » ?",
        "options": ["Échouer totalement dans une entreprise sans obtenir aucun résultat", "Cuisiner un potage traditionnel d'hiver", "Voter blanc lors d'une élection présidentielle"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1058",
        "question": "Que veut dire « avoir d'autres chats à fouetter » ?",
        "options": ["Avoir des affaires bien plus importantes ou urgentes à régler", "Malmener des animaux domestiques sans raison", "Gérer une ménagerie d'animaux de cirque"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1059",
        "question": "Que signifie « trouver chaussure à son pied » ?",
        "options": ["Trouver exactement ce qui convient à sa situation ou le partenaire idéal", "Acheter une paire de souliers chez un cordonnier artisanal", "Récupérer un objet perdu lors d'une promenade"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1060",
        "question": "Que signifie le proverbe « Les cordonniers sont toujours les plus mal chaussés » ?",
        "options": ["On néglige souvent pour soi-même les compétences qu'on met au service des autres", "La confection de souliers est un métier très peu rentable", "Il est difficile d'acheter des chaussures à sa taille"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1061",
        "question": "Que veut dire « se mettre martel en tête » ?",
        "options": ["Se tourmenter l'esprit, s'inquiéter excessivement", "Porter un casque lourd sur un chantier de construction", "Apprendre par cœur un long poème classique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1062",
        "question": "Que signifie l'expression « toucher sa bille » dans un domaine particulier ?",
        "options": ["Être particulièrement doué et compétent dans ce domaine", "Gagner une partie récréative dans une cour d'école", "Réclamer son salaire mensuel avec insistance"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },

    # --- GRAMMAIRE & SYNTAXE (31 questions: fr_1063 - fr_1093) ---
    {
        "id": "fr_1063",
        "question": "Dans la phrase « Quoi qu'il dise, nous partirons », quel est le mode du verbe « dise » ?",
        "options": ["Le subjonctif présent", "L'indicatif présent", "Le conditionnel présent"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1064",
        "question": "Quelle est la fonction du groupe de mots souligné dans : « Les enfants dorment d'un sommeil profond » ?",
        "options": ["Complément d'objet interne", "Complément circonstanciel de lieu", "Attribut du sujet"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1065",
        "question": "Dans la phrase « Il semble qu'il soit fatigué », pourquoi emploie-t-on le subjonctif après « il semble que » ?",
        "options": ["Parce que la locution exprime une incertitude ou une simple apparence", "Parce que le sujet est un pronom impersonnel neutre", "Parce que l'adjectif fatigué est au masculin singulier"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1066",
        "question": "Quelle phrase illustre un emploi correct du pronom relatif « dont » ?",
        "options": ["C'est l'auteur dont j'ai admiré le dernier roman.", "C'est l'auteur dont je te parle de son livre.", "C'est l'auteur dont que tout le monde connaît."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1067",
        "question": "Quelle est la valeur de l'imparfait dans : « Si j'avais un million d'euros, j'achèterais ce château » ?",
        "options": ["L'hypothèse ou le potentiel dans le présent", "Une action passée habituelle et répétée", "Une description d'état d'âme historique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1068",
        "question": "Dans la phrase « Les fleurs qu'il a cueillies sont fraîches », quelle est la fonction de « qu' » ?",
        "options": ["Complément d'objet direct de « cueillies »", "Sujet du verbe « cueillir »", "Complément d'attribution"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1069",
        "question": "Quel mode verbal doit obligatoirement suivre la conjonction « pourvu que » ?",
        "options": ["Le subjonctif", "L'indicatif", "L'impératif"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1070",
        "question": "Quelle est la classe grammaticale exacte du mot « tout » dans la phrase « Elles sont tout émues » ?",
        "options": ["Adverbe d'intensité invariable", "Pronom indéfini pluriel", "Adjectif qualificatif épithète"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1071",
        "question": "Quelle forme verbale correspond à la 1re personne du pluriel du passé simple du verbe « résoudre » ?",
        "options": ["Nous résolûmes", "Nous résolvions", "Nous résolâmes"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1072",
        "question": "Dans « Il a donné un livre à son frère », par quels pronoms peut-on remplacer les compléments ?",
        "options": ["Il le lui a donné", "Il lui l'a donné", "Il leur l'a donné"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1073",
        "question": "Dans la phrase « Après qu'il est parti, la maison est redevenue silencieuse », quel mode est classiquement requis après « après que » ?",
        "options": ["L'indicatif (action accomplie et réelle)", "Le subjonctif présent", "Le conditionnel passé"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1074",
        "question": "Quelle est la fonction de « médecin » dans la phrase : « Son père est devenu médecin » ?",
        "options": ["Attribut du sujet", "Complément d'objet direct", "Complément circonstanciel de manière"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1075",
        "question": "Comment s'appelle la proposition subordonnée qui complète un nom antécédent ?",
        "options": ["Proposition subordonnée relative", "Proposition subordonnée complétive", "Proposition subordonnée interrogative"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1076",
        "question": "Quel est le participe présent du verbe « savoir » ?",
        "options": ["Sachant", "Savant", "Sauvant"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1077",
        "question": "Quelle est la 2e personne du pluriel du présent du subjonctif du verbe « vouloir » ?",
        "options": ["Que vous vouliez", "Que vous voulissiez", "Que vous veuilliez"],
        "answer": 2,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1078",
        "question": "Dans quelle phrase trouve-t-on un adjectif verbal et non un participe présent ?",
        "options": ["C'est une histoire très fatigante.", "Fatiguant son auditoire, il poursuivit son discours.", "En lisant cette lettre, elle versa une larme."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1079",
        "question": "Quelle est la fonction grammaticale du pronom « y » dans : « Je pense souvent à mes vacances, j'y songe chaque soir » ?",
        "options": ["Complément d'objet indirect du verbe songer", "Complément d'objet direct du verbe songer", "Complément circonstanciel de temps"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1080",
        "question": "Quel est le temps du verbe dans « Quand tu seras arrivé, nous dînerons » ?",
        "options": ["Futur antérieur", "Passé composé", "Futur simple"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1081",
        "question": "Quelle proposition exprime une condition avec inversion du sujet en registre soutenu ?",
        "options": ["Eût-il su la vérité, il ne serait point venu.", "Bien qu'il sût la vérité, il vint.", "Comme il savait la vérité, il s'abstint."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1082",
        "question": "Dans la phrase « Le vent souffle, la pluie tombe, la nuit arrive », comment sont reliées les propositions ?",
        "options": ["Par juxtaposition", "Par coordination", "Par subordination"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1083",
        "question": "Quel est le féminin de l'adjectif « bénin » ?",
        "options": ["Bénigne", "Bénine", "Bénite"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1084",
        "question": "Quelle est la nature du mot « mais » dans « Il est pauvre mais honnête » ?",
        "options": ["Conjonction de coordination", "Adverbe d'opposition", "Préposition concessive"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1085",
        "question": "Dans la phrase « Nous craignons qu'il ne vienne », quel est le rôle du « ne » ?",
        "options": ["Un « ne » explétif sans valeur négative", "Une négation totale obligatoire", "Une faute de syntaxe archaïque"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1086",
        "question": "Quel est le mode verbal après la locution conjonctive « de sorte que » exprimant une conséquence certaine ?",
        "options": ["L'indicatif", "Le subjonctif", "L'infinitif"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1087",
        "question": "Quel est le pluriel du pronom démonstratif masculin « celui-ci » ?",
        "options": ["Ceux-ci", "Celles-ci", "Ceusses-ci"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1088",
        "question": "Quelle est la voix employée dans « Le colis a été expédié par la poste » ?",
        "options": ["La voix passive", "La voix active", "La voix pronominale"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1089",
        "question": "Quelle est la forme correcte du conditionnel passé 2e forme pour « j'aurais aimé » ?",
        "options": ["J'eusse aimé", "J'aimasse", "J'eus aimé"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1090",
        "question": "Dans la phrase « C'est à toi que je parle », quelle est la structure syntaxique mise en œuvre ?",
        "options": ["Une mise en relief par extraction (tour présentatif)", "Une ellipse du verbe principal", "Un pléonasme pronominal"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1091",
        "question": "Quel mot est un adverbe de manière ?",
        "options": ["Prudemment", "Pendant", "Pourtant"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1092",
        "question": "Quelle est la 3e personne du singulier de l'imparfait du subjonctif du verbe « venir » ?",
        "options": ["Qu'il vînt", "Qu'il vint", "Qu'il venait"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1093",
        "question": "Dans « Il a fini de manger », quelle est la fonction du groupe infinitif « de manger » ?",
        "options": ["Complément d'objet direct de « a fini »", "Complément circonstanciel de but", "Sujet réel du verbe finir"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },

    # --- ORTHOGRAPHE & ACCORDS (31 questions: fr_1094 - fr_1124) ---
    {
        "id": "fr_1094",
        "question": "Comment s'accorde le participe passé dans : « Les mains qu'elle s'est ... » ?",
        "options": ["lavées (le COD « les mains » précède le verbe)", "lavée (accord avec le sujet elle)", "lavé (invariable car verbe pronominal)"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1095",
        "question": "Quelle est l'orthographe correcte du pluriel de « coffre-fort » ?",
        "options": ["Des coffres-forts", "Des coffre-forts", "Des coffres-fort"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1096",
        "question": "Comment s'écrit correctement le mot désignant une fausse promesse ou illusion ?",
        "options": ["Un leurre", "Un leure", "Un lerre"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1097",
        "question": "Quelle phrase est correctement orthographiée ?",
        "options": ["Ils se sont parlé pendant deux heures.", "Ils se sont parlés pendant deux heures.", "Ils se sont parler pendant deux heures."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1098",
        "question": "Comment s'écrit l'adjectif de couleur dans : « Elle porte des chaussures ... » ?",
        "options": ["marron", "marronnes", "marrons"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1099",
        "question": "Quelle est la graphie exacte du participe passé dans : « Les difficultés que j'ai eu à ... » ?",
        "options": ["surmonter", "surmonté", "surmontées"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1100",
        "question": "Comment s'écrit le mot désignant l'action de recevoir quelqu'un cordialement ?",
        "options": ["L'accueil", "L'acceuil", "L'aceuil"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1101",
        "question": "Quelle phrase respecte l'accord du participe passé avec l'auxiliaire avoir ?",
        "options": ["Voici la lettre que j'ai écrite hier.", "Voici la lettre que j'ai écrit hier.", "Voici la lettre que j'ai écris hier."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1102",
        "question": "Comment s'écrit l'adverbe dérivé de l'adjectif « constant » ?",
        "options": ["Constamment", "Constament", "Constamment"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1103",
        "question": "Quel est le pluriel du mot « chacal » ?",
        "options": ["Des chacals", "Des chacaux", "Des chacales"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1104",
        "question": "Quelle phrase est correctement orthographiée concernant l'accord de « demi » ?",
        "options": ["Une heure et demie s'est écoulée.", "Une heure et demi s'est écoulée.", "Une heure et demis s'est écoulée."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1105",
        "question": "Quelle est la graphie correcte du nom désignant un abri pour voitures ?",
        "options": ["Un garage", "Un garrage", "Un garadge"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1106",
        "question": "Comment s'accorde le participe passé dans : « Les chanteurs que nous avons ... chanter » ?",
        "options": ["entendus (ils font eux-mêmes l'action de chanter)", "entendu (invariable)", "entendue"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1107",
        "question": "Comment s'accorde le participe passé « fait » suivi d'un infinitif dans : « Les maisons qu'il a ... construire » ?",
        "options": ["fait (toujours invariable devant un infinitif)", "faites", "faits"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1108",
        "question": "Comment s'écrit le substantif désignant une dispute acharnée ?",
        "options": ["Une querelle", "Une qurelle", "Une querèle"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1109",
        "question": "Quelle est la forme correcte de l'adjectif dans : « Des robes bleu ... » ?",
        "options": ["marine (invariable car composé/nom)", "marines", "marinées"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1110",
        "question": "Quelle phrase utilise correctement le mot « sensé » ?",
        "options": ["C'est une décision tout à fait sensée et prudente.", "Nul n'est sensé ignorer la loi républicaine.", "Il est sensé arriver à dix-huit heures."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1111",
        "question": "Quel est le pluriel du mot composé « timbre-poste » ?",
        "options": ["Des timbres-poste", "Des timbres-postes", "Des timbre-postes"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1112",
        "question": "Comment s'écrit correctement le verbe dans : « Il faut que nous ... notre travail » ?",
        "options": ["concluions", "conclurions", "conclûmes"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1113",
        "question": "Quelle est l'orthographe correcte de l'adverbe signifiant « avec gentillesse » ?",
        "options": ["Gentiment", "Gentillement", "Gentidement"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1114",
        "question": "Comment s'accorde le participe passé dans : « Les chaleurs qu'il y a ... cet été » ?",
        "options": ["eu (invariable avec le verbe impersonnel y avoir)", "eues", "eus"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1115",
        "question": "Quelle phrase est exempte de faute d'accord ?",
        "options": ["Elles se sont rendu compte de leur mégarde.", "Elles se sont rendues compte de leur mégarde.", "Elles se sont rendue compte de leur mégarde."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1116",
        "question": "Comment s'écrit le mot désignant une personne envoyée en mission diplomatique ?",
        "options": ["Un émissaire", "Un émisère", "Un émissère"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1117",
        "question": "Quel est le pluriel de l'adjectif composé « court-vêtu » ?",
        "options": ["Court-vêtus", "Courts-vêtus", "Court-vêtu"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1118",
        "question": "Comment s'écrit le mot désignant l'organe de la respiration chez les poissons ?",
        "options": ["Les branchies", "Les branchyes", "Les brenchies"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1119",
        "question": "Quelle est la graphie correcte du nom masculin désignant le tourbillon d'eau ?",
        "options": ["Un maelström (ou maelstrom)", "Un mealstrom", "Un maëlstromm"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1120",
        "question": "Comment s'écrit le verbe à la 1re personne du singulier de l'indicatif présent : « Je ... » (devoir) ?",
        "options": ["dois", "doit", "doy"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1121",
        "question": "Quelle est la bonne orthographe pour le nom féminin désignant une hésitation ?",
        "options": ["L'irrésolution", "L'irésolution", "L'irrélosution"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1122",
        "question": "Comment s'accorde l'adjectif dans : « Elle a acheté des chaussettes ... » ?",
        "options": ["orange (nom invariable employé comme adjectif de couleur)", "oranges", "orangeâtres"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1123",
        "question": "Quel mot prend un accent circonflexe sur la voyelle « u » ?",
        "options": ["Mûr (adjectif qualifiant un fruit prêt)", "Mur (séparation en briques)", "Murmure"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1124",
        "question": "Quelle est l'orthographe correcte du mot désignant un appareil pour mesurer la pression atmosphérique ?",
        "options": ["Un baromètre", "Un barromètre", "Un baremètre"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },

    # --- DIFFICULTÉS & PIÈGES DE LA LANGUE (31 questions: fr_1125 - fr_1155) ---
    {
        "id": "fr_1125",
        "question": "Quelle est la construction correcte avec le verbe « pallier » ?",
        "options": ["Pallier un manque (verbe transitif direct)", "Pallier à un manque", "Pallier d'un manque"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1126",
        "question": "Quelle phrase ne contient aucun pléonasme vicieux ?",
        "options": ["Il a reporté la réunion à plus tard.", "Il a différé la réunion.", "Il a ajourné la réunion à l'avance."],
        "answer": 1,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1127",
        "question": "Quelle est la différence entre « conjecture » et « conjoncture » ?",
        "options": ["Une conjecture est une hypothèse, la conjoncture est une situation résultant de circonstances", "Une conjecture est une crise économique, la conjoncture est une déduction mathématique", "Ce sont deux synonymes parfaits interchangeables sans distinction"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1128",
        "question": "Quelle expression est recommandée par l'Académie française pour remplacer l'anglicisme « burn-out » ?",
        "options": ["L'épuisement professionnel", "Le stress de bureau", "La surchauffe mentale"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1129",
        "question": "Quel mot désigne un faux ami avec l'anglais « eventually » ?",
        "options": ["« Finalement » (car « éventuellement » signifie « le cas échéant / peut-être »)", "« Éventuellement » (qui signifie avec certitude absolue)", "« Événement » (qui signifie circonstance exceptionnelle)"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1130",
        "question": "Comment dit-on correctement pour désigner une personne qui va voir un professionnel de santé ?",
        "options": ["Aller chez le médecin", "Aller au médecin", "Aller sur le médecin"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1131",
        "question": "Quelle est la différence entre « effraction » et « infraction » ?",
        "options": ["L'effraction est le bris d'une clôture/serrure, l'infraction est la violation d'une règle ou loi", "L'effraction concerne le code de la route, l'infraction est un meurtre", "Ce sont des variantes orthographiques du même substantif juridique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1132",
        "question": "Quelle tournure est un solécisme à éviter dans la langue soignée ?",
        "options": ["« Rappelle-toi de cela » (employer « souviens-toi de » ou « rappelle-toi cela »)", "« Rappelle-toi ce jour mémorable »", "« Souviens-toi de notre accord initial »"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1133",
        "question": "Quelle formule recommandée remplace avantageusement le terme anglais « newsletter » ?",
        "options": ["Infolettre (ou lettre d'information)", "Courrier rapide", "Avis publicitaire"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1134",
        "question": "Que signifie le barbarisme « solutionner » que l'Académie déconseille au profit de « résoudre » ?",
        "options": ["Apporter une solution à un problème", "Dissoudre une substance chimique dans l'eau", "Procéder à une liquidation judiciaire"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1135",
        "question": "Quelle est la nuance de sens entre « éminent » et « imminent » ?",
        "options": ["Éminent signifie distingué/remarquable, imminent signifie qui va se produire très bientôt", "Éminent signifie dangereux, imminent signifie célèbre", "Ces deux termes sont rigoureusement synonymes"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1136",
        "question": "Dans quel cas doit-on employer « quant à » avec un « t » final ?",
        "options": ["Pour signifier « en ce qui concerne » ou « pour ce qui est de »", "Pour interroger sur le moment d'un événement futur", "Pour introduire une proposition de temps passée"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1137",
        "question": "Pourquoi la formule « au jour d'aujourd'hui » est-elle critiquée par les grammairiens ?",
        "options": ["C'est un triple pléonasme car « hui » signifiait déjà « ce jour » en ancien français", "C'est un anglicisme apparu au début du XXIe siècle", "C'est un solécisme lié à un mauvais emploi de la négation"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1138",
        "question": "Quelle phrase est correcte concernant le verbe « débuter » ?",
        "options": ["Le spectacle a débuté à l'heure (verbe intransitif).", "Le chanteur a débuté le concert par sa chanson fétiche.", "Nous allons débuter la réunion par un café."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1139",
        "question": "Que signifie le verbe « recouvrer » par opposition à « recouvrir » ?",
        "options": ["Rentrer en possession de ce qu'on avait perdu (ex: recouvrer la santé)", "Couvrir de nouveau une surface", "Fabriquer un revêtement imperméable"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1140",
        "question": "Quelle distinction existe entre « vénéneux » et « venimeux » ?",
        "options": ["Une plante est vénéneuse si elle contient du poison, un animal est venimeux s'il injecte son venin", "Vénéneux concerne les serpents, venimeux s'applique aux champignons", "Il n'y a aucune différence scientifique entre les deux adjectifs"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1141",
        "question": "Quelle est la bonne graphie : « c'est de sa faute » ou « c'est sa faute » ?",
        "options": ["« C'est sa faute » est la forme classique et correcte (« de sa faute » est un abus de langage)", "« C'est de sa faute » est la seule forme admise par l'Académie", "Les deux sont des gallicismes du Moyen Âge proscrits"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1142",
        "question": "Quel terme français équivalent est recommandé pour remplacer le mot anglais « brainstorming » ?",
        "options": ["Remue-méninges", "Tempête de tête", "Réunion éclair"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1143",
        "question": "Quelle est la faute dans la phrase : « C'est cette fille que je t'ai parlé hier » ?",
        "options": ["Il faut employer « dont » car on parle de quelqu'un (complément introduit par de)", "Il faut supprimer la conjonction « que »", "Il faut accorder parlé avec fille"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1144",
        "question": "Que signifie le mot « décrépite » par distinction de « décrépie » ?",
        "options": ["Décrépite qualifie une personne affaiblie par la vieillesse, décrépie qualifie une façade sans crépi", "Décrépite s'applique à un mur endommagé, décrépie à une personne malade", "Ce sont deux formes féminines d'un même verbe"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1145",
        "question": "Quel est le sens exact de « déparer » par rapport à « dépareiller » ?",
        "options": ["Déparer signifie gâter la beauté ou l'harmonie, dépareiller signifie séparer des objets d'une paire", "Déparer signifie décorer une salle, dépareiller signifie réparer un habit", "Ces deux termes ont exactement la même signification"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1146",
        "question": "Quelle expression contient un pléonasme indésirable ?",
        "options": ["Panacée universelle (car panacée signifie déjà remède à tous les maux)", "Remède efficace", "Traitement médical intensif"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1147",
        "question": "Quelle est la forme correcte de la négation dans la langue soignée ?",
        "options": ["Je ne sais pas", "J'sais pas", "Je sais pas"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1148",
        "question": "Comment s'emploie le verbe « commémorer » sans commettre de pléonasme ?",
        "options": ["On commémore un événement (et non « commémorer le souvenir d'un événement »)", "On commémore le souvenir d'une victoire", "On commémore la mémoire d'un soldat"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1149",
        "question": "Quelle est la différence entre « censé » et « sensé » ?",
        "options": ["Censé signifie supposé ou présumé, sensé signifie plein de bon sens et raisonnable", "Censé signifie intelligent, sensé signifie interdit par la loi", "Il n'y a aucune différence, c'est un doublon étymologique"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1150",
        "question": "Que remplace le terme français officiel « podcast » recommandé par la commission de terminologie ?",
        "options": ["Émission audio à la demande (ou baladodiffusion)", "Enregistrement numérique de poche", "Disque compact virtuel"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1151",
        "question": "Quelle phrase illustre le bon usage du verbe « déceler » par rapport à « desceller » ?",
        "options": ["Le médecin a décelé une anomalie dans les analyses de sang.", "Le maçon a décelé la pierre du mur d'enceinte.", "Le notaire a décelé le testament cacheté."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1152",
        "question": "Quelle est la tournure correcte avec le verbe « rappeler » ?",
        "options": ["Je te rappelle que le départ est fixé à midi.", "Je te rappelle de fermer la porte.", "Je me rappelle de mes vacances en Provence."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1153",
        "question": "Que signifie le mot « exhaustif » ?",
        "options": ["Qui traite un sujet complètement sans rien omettre", "Qui provoque un épuisement physique extrême", "Qui présente un caractère purement temporaire"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1154",
        "question": "Pourquoi l'expression « s'avérer vrai » est-elle considérée comme un pléonasme ?",
        "options": ["Parce que le verbe « s'avérer » signifie étymologiquement « se révéler vrai »", "Parce que le mot « vrai » ne s'emploie qu'avec l'indicatif", "Parce que l'adjectif doit obligatoirement précéder le verbe"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1155",
        "question": "Quel faux-ami anglais prête à confusion avec « prétendre » en français ?",
        "options": ["Le verbe anglais « pretend » qui signifie « feindre ou faire semblant » (alors que prétendre signifie affirmer)", "Le verbe « intend » qui signifie « vouloir »", "Le verbe « attend » qui signifie « participer »"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },

    # --- VOCABULAIRE & REGISTRES DE LANGUE (31 questions: fr_1156 - fr_1186) ---
    {
        "id": "fr_1156",
        "question": "Quel mot du registre soutenu désigne une personne lâche et peureuse ?",
        "options": ["Pusillanime", "Obséquieux", "Belliqueux"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1157",
        "question": "Quel terme appartient au registre familier pour désigner une automobile ?",
        "options": ["Une bagnole", "Un véhicule", "Une berline"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1158",
        "question": "Que signifie l'adjectif « atrabilaire » en français soutenu ?",
        "options": ["Qui a un caractère maussade, irritable et bilieux", "Qui est d'une grande beauté harmonieuse", "Qui voyage sans cesse à travers le monde"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1159",
        "question": "Quel est l'antonyme exact de l'adjectif « éphémère » ?",
        "options": ["Pérenne", "Fugace", "Transitoire"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1160",
        "question": "Que désigne un éloge « dithyrambique » ?",
        "options": ["Une louange enthousiaste, passionnée et excessive", "Une critique acerbe et diffamatoire", "Un discours funèbre prononcé en chaire"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1161",
        "question": "Quel mot désigne une personne qui aime le luxe, les plaisirs raffinés et la vie oisive ?",
        "options": ["Un sybarite", "Un anachorète", "Un ascète"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1162",
        "question": "Quel est l'équivalent dans le registre courant du terme familier « boulot » ?",
        "options": ["Travail (ou profession)", "Labeur forcé", "Mission sacrée"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1163",
        "question": "Que signifie l'adjectif « fallacieux » ?",
        "options": ["Qui est trompeur, insidieux et destiné à induire en erreur", "Qui est limpide et transparent", "Qui provoque un fou rire collectif"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1164",
        "question": "Quel préfixe grec signifie « plusieurs » ou « nombreux » ?",
        "options": ["Poly-", "Mono-", "Hémi-"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1165",
        "question": "Que signifie le substantif « panégyrique » en registre soutenu ?",
        "options": ["Un discours public prononcé à la louange d'un personnage illustre", "Une pièce de théâtre tragique en cinq actes", "Un poème satirique attaquant le pouvoir en place"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1166",
        "question": "Quel est le registre de la phrase : « Je me suis sustenté d'un mets exquis » ?",
        "options": ["Soutenu", "Familier", "Courant"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1167",
        "question": "Que signifie l'adjectif « volubile » lorsqu'on l'applique à un individu ?",
        "options": ["Qui parle avec une grande abondance et rapidité de paroles", "Qui change constamment d'opinion politique", "Qui refuse obstinément de s'exprimer en public"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1168",
        "question": "Quel terme désigne le rejet passionné et l'aversion viscérale envers tout ce qui est étranger ?",
        "options": ["La xénophobie", "L'araphobie", "L'agoraphobie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1169",
        "question": "Que veut dire l'adjectif « obséquieux » ?",
        "options": ["Qui manifeste une politesse hypocrite, rampante et servile", "Qui fait preuve d'un courage téméraire au combat", "Qui pratique assidûment les arts martiaux"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1170",
        "question": "Quel mot désigne un remède imaginaire capable de guérir toutes les maladies et résoudre tous les maux ?",
        "options": ["La panacée", "L'élixir", "La panoplie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1171",
        "question": "Quel terme désigne un collectionneur passionné de timbres postaux ?",
        "options": ["Un philatéliste", "Un numismate", "Un cartophile"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1172",
        "question": "Que signifie l'adjectif « éclectique » ?",
        "options": ["Qui ne se limite pas à un seul domaine mais puise dans des sources variées", "Qui fonctionne uniquement à l'électricité", "Qui refuse toute nouveauté technologique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1173",
        "question": "Quel est le synonyme soutenu de « pauvre » ou « démuni » ?",
        "options": ["Indigent", "Impeccable", "Insolent"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1174",
        "question": "Que qualifie le mot « pléthorique » ?",
        "options": ["Une quantité surabondante, excessive et débordante", "Un vide absolu et stérile", "Une forme géométrique à trois dimensions"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1175",
        "question": "Quel mot désigne une erreur de chronologie plaçant un événement ou un objet à une époque erronée ?",
        "options": ["Un anachronisme", "Un aphorisme", "Un antonyme"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1176",
        "question": "Dans le registre argotique ou familier, que désigne « le fric » ?",
        "options": ["L'argent", "Le repas du soir", "L'uniforme de police"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1177",
        "question": "Que signifie l'adjectif « belliqueux » ?",
        "options": ["Qui aime la guerre, querelleur et agressif", "Qui est d'une politesse exquise", "Qui aime la navigation en mer"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1178",
        "question": "Quel mot savant désigne l'étude de l'origine et de l'histoire des mots ?",
        "options": ["L'étymologie", "L'entomologie", "L'ethnologie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1179",
        "question": "Que veut dire « tergiverser » en registre soigné ?",
        "options": ["User de détours et d'échappatoires pour différer une décision", "Se disputer violemment à coups de poing", "Traduire un texte en plusieurs langues"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1180",
        "question": "Quel est le contraire d'un individu « altruiste » ?",
        "options": ["Égoïste", "Généreux", "Philanthrope"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1181",
        "question": "Que qualifie l'adjectif « laconique » ?",
        "options": ["Une réponse ou un discours extrêmement bref et concis", "Un texte fleuri et redondant", "Un tableau peint avec des couleurs vives"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1182",
        "question": "Quel mot désigne la haine ou le mépris envers les femmes ?",
        "options": ["La misogynie", "La misanthropie", "L'androphobie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1183",
        "question": "Que signifie l'adjectif « versatile » en français traditionnel ?",
        "options": ["Qui change facilement d'avis, inconstant et ondoyant", "Qui est capable de faire mille choses à la fois (sens anglo-saxon)", "Qui aime la poésie en vers libres"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1184",
        "question": "Quel mot désigne une sentence concise qui résume une règle de morale ou d'expérience ?",
        "options": ["Un aphorisme", "Un anathème", "Un acronyme"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1185",
        "question": "Que désigne « l'ubiquité » ?",
        "options": ["La capacité d'être présent en plusieurs lieux en même temps", "Le sentiment de culpabilité après une faute", "L'obsession de la perfection technique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1186",
        "question": "Quel terme familier désigne un livre ou un manuel volumineux ?",
        "options": ["Un pavé", "Un opuscule", "Un feuillet"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },

    # --- FIGURES DE STYLE & RHÉTORIQUE (32 questions: fr_1187 - fr_1218) ---
    {
        "id": "fr_1187",
        "question": "Quelle figure de style consiste à répéter un même mot en tête de phrases ou de vers successifs ?",
        "options": ["L'anaphore", "L'épiphore", "L'oxymore"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1188",
        "question": "Quelle figure de style est présente dans : « Cette obscure clarté qui tombe des étoiles » (Corneille) ?",
        "options": ["Un oxymore", "Une anaphore", "Une métonymie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1189",
        "question": "Dans « Boire un verre », quelle figure de style remplace le contenu par le contenant ?",
        "options": ["Une métonymie", "Une métaphore", "Une allitération"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1190",
        "question": "Quelle figure de style consiste à dire moins pour suggérer beaucoup plus (ex: « Va, je ne te hais point ») ?",
        "options": ["La litote", "L'euphémisme", "L'hyperbole"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1191",
        "question": "Quelle figure atténue une réalité brutale ou déplaisante (ex: « Il nous a quittés » pour « Il est mort ») ?",
        "options": ["L'euphémisme", "La litote", "L'antithèse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1192",
        "question": "Dans « Mourir pour des idées, d'accord, mais de mort lente », quelle figure ordonne les termes en miroir (ABBA) ?",
        "options": ["Un chiasme", "Une antiphrase", "Un zeugma"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1193",
        "question": "Quelle figure de style repose sur une exagération frappante (ex: « Je meurs de soif ») ?",
        "options": ["L'hyperbole", "L'hypallage", "L'anacoluthe"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1194",
        "question": "Quelle figure attribue des caractéristiques humaines à un objet inanimé ou un animal ?",
        "options": ["La personnification", "La métonymie", "L'hyperbate"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1195",
        "question": "Quelle figure de style associe un mot concret et un mot abstrait au même verbe (ex: « Il prit du ventre et de l'importance ») ?",
        "options": ["Le zeugma (ou attelage)", "Le pléonasme", "L'anadiplose"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1196",
        "question": "Dans « Pour qui sont ces serpents qui sifflent sur vos têtes ? » (Racine), quelle consonance sonore domine ?",
        "options": ["L'allitération en [s]", "L'assonance en [o]", "La paronomase"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1197",
        "question": "Quelle figure de style consiste à dire le contraire de ce que l'on pense par pure ironie ?",
        "options": ["L'antiphrase", "La prétérition", "L'antithèse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1198",
        "question": "Dans « Je ne dirai rien de son insolence ni de ses retards », quelle figure déclare ne pas parler de ce qu'on énonce explicitement ?",
        "options": ["La prétérition", "L'anacoluthe", "La prosopopée"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1199",
        "question": "Quelle figure de style représente une idée abstraite sous les traits d'un personnage concret (ex: la Mort avec sa faux) ?",
        "options": ["L'allégorie", "La comparaison", "L'oxymore"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1200",
        "question": "Dans « Va, cours, vole, et nous venge ! » (Corneille), quelle figure ordonne les termes selon une intensité croissante ?",
        "options": ["La gradation ascendante", "L'ellipse", "L'anaphore"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1201",
        "question": "Quelle figure consiste en une rupture de construction syntaxique en cours de phrase ?",
        "options": ["L'anacoluthe", "L'épitrope", "L'épanadiplose"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1202",
        "question": "Quelle est la figure dans : « Enfoncé dans son fauteuil et dans ses réflexions » ?",
        "options": ["Un zeugma", "Un chiasme", "Une périphrase"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1203",
        "question": "Comment appelle-t-on le fait de remplacer un mot par une expression descriptive (ex: « La Ville Lumière » pour Paris) ?",
        "options": ["Une périphrase", "Une métonymie", "Une synecdoque"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1204",
        "question": "Quelle figure consiste à faire parler une personne absente, un mort ou une entité personnifiée ?",
        "options": ["La prosopopée", "L'apostrophe", "L'anaphore"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1205",
        "question": "Quelle figure de style oppose deux idées contraires au sein d'une même phrase (ex: « Être ou ne pas être ») ?",
        "options": ["L'antithèse", "L'oxymore", "L'antiphrase"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1206",
        "question": "Dans « Tout son corps dormait, sauf ses yeux vifs », quelle figure attribue à un mot ce qui convient logiquement à un autre ?",
        "options": ["L'hypallage", "La synecdoque", "L'hyperbole"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1207",
        "question": "Quelle est la figure présente dans : « Paris est tout petit, c'est là sa vraie grandeur » (Jacques Prévert) ?",
        "options": ["Une antithèse", "Une litote", "Un pléonasme"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1208",
        "question": "Dans « Je l'ai vu, dis-je, vu de mes propres yeux vu », quelle figure redouble expressivement le terme ?",
        "options": ["L'épanalepse (ou répétition emphatique)", "L'hyperbate", "Le chiasme"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1209",
        "question": "Quelle figure supprime volontairement des mots grammaticalement attendus pour dynamiser le rythme ?",
        "options": ["L'ellipse", "L'anaphore", "L'oxymore"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1210",
        "question": "Quelle est la figure qui répète un même mot en fin de vers ou de propositions successives ?",
        "options": ["L'épiphore", "L'anaphore", "L'antithèse"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1211",
        "question": "Dans « Il a versé des torrents de larmes », quelle figure est à l'œuvre ?",
        "options": ["Une hyperbole", "Un euphémisme", "Un chiasme"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1212",
        "question": "Quelle figure rapproche deux termes par un outil grammatical comparatif explicite (comme, tel que, pareil à) ?",
        "options": ["La comparaison", "La métaphore", "L'oxymore"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1213",
        "question": "Comment appelle-t-on une métaphore prolongée et développée tout au long d'un texte ou d'un poème ?",
        "options": ["Une métaphore filée", "Une allégorie tronquée", "Un zeugma narratif"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1214",
        "question": "Dans « C'est un roc ! C'est un pic ! C'est un cap ! Que dis-je, c'est un cap ? C'est une péninsule ! », quelle figure culmine ?",
        "options": ["Une gradation ascendante", "Une litote", "Un oxymore"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1215",
        "question": "Quelle figure consiste à interpeller directement une personne, un absent ou une abstraction ?",
        "options": ["L'apostrophe rhétorique", "L'apocope", "L'anacoluthe"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1216",
        "question": "Quelle figure consiste à juxtaposer des mots sans mot de liaison de coordination (ex: « Je suis venu, j'ai vu, j'ai vaincu ») ?",
        "options": ["L'asyndète", "La polysyndète", "L'antithèse"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1217",
        "question": "Quelle figure consiste au contraire à multiplier les conjonctions de coordination pour insister ?",
        "options": ["La polysyndète", "L'asyndète", "L'hypallage"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1218",
        "question": "Quelle figure joue sur la proximité phonétique de mots aux sens distincts (ex: « Qui se ressemble s'assemble ») ?",
        "options": ["La paronomase", "L'oxymore", "La litote"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },

    # --- LITTÉRATURE & CULTURE LITTÉRAIRE (32 questions: fr_1219 - fr_1250) ---
    {
        "id": "fr_1219",
        "question": "Qui a écrit la tragédie classique « Phèdre » au XVIIe siècle ?",
        "options": ["Jean Racine", "Pierre Corneille", "Molière"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1220",
        "question": "Quel roman de Victor Hugo met en scène les personnages de Quasimodo et Esmeralda ?",
        "options": ["Notre-Dame de Paris", "Les Misérables", "Les Travailleurs de la mer"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1221",
        "question": "Quel écrivain philosophe du siècle des Lumières a rédigé « Candide ou l'Optimisme » ?",
        "options": ["Voltaire", "Jean-Jacques Rousseau", "Denis Diderot"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1222",
        "question": "Quel poète français est l'auteur du célèbre recueil « Les Fleurs du mal » (1857) ?",
        "options": ["Charles Baudelaire", "Arthur Rimbaud", "Paul Verlaine"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1223",
        "question": "Dans quel roman d'Albert Camus le personnage principal s'appelle-t-il Meursault ?",
        "options": ["L'Étranger", "La Peste", "La Chute"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1224",
        "question": "Quel romancier français a créé la monumentale fresque réaliste de « La Comédie humaine » ?",
        "options": ["Honoré de Balzac", "Gustave Flaubert", "Émile Zola"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1225",
        "question": "Quelle œuvre majeure d'Antoine de Saint-Exupéry raconte l'histoire d'un aviateur égaré dans le désert ?",
        "options": ["Le Petit Prince", "Vol de nuit", "Terre des hommes"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1226",
        "question": "Combien de syllabes compte un vers alexandrin classique français ?",
        "options": ["Douze syllabes", "Dix syllabes", "Quatorze syllabes"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1227",
        "question": "Qui a écrit la pièce héroïque « Cyrano de Bergerac » créée en 1897 ?",
        "options": ["Edmond Rostand", "Alfred de Musset", "Victor Hugo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1228",
        "question": "Quel roman épistolaire célèbre a été écrit par Choderlos de Laclos en 1782 ?",
        "options": ["Les Liaisons dangereuses", "Julie ou la Nouvelle Héloïse", "Les Lettres persanes"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1229",
        "question": "Quel grand mouvement littéraire du XIXe siècle Émile Zola a-t-il théorisé et illustré par les Rougon-Macquart ?",
        "options": ["Le Naturalisme", "Le Romantisme", "Le Classicisme"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1230",
        "question": "Quel dramaturge français a écrit « Le Malade imaginaire » et « Tartuffe » ?",
        "options": ["Molière", "Pierre Corneille", "Jean de La Fontaine"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1231",
        "question": "Quel roman de Gustave Flaubert a fait l'objet d'un procès pour outrage à la morale publique en 1857 ?",
        "options": ["Madame Bovary", "Salammbô", "L'Éducation sentimentale"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1232",
        "question": "Quel auteur a écrit le chef-d'œuvre « À la recherche du temps perdu » ?",
        "options": ["Marcel Proust", "André Gide", "Louis-Ferdinand Céline"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1233",
        "question": "De quelle forme poétique classique un sonnet est-il composé ?",
        "options": ["Deux quatrains et deux tercets (14 vers)", "Trois quatrains et un distique", "Quatre strophes de trois vers"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1234",
        "question": "Qui a écrit la pièce de théâtre « En attendant Godot » (1952) ?",
        "options": ["Samuel Beckett", "Eugène Ionesco", "Jean-Paul Sartre"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1235",
        "question": "Quel philosophe français a rédigé le « Discours de la méthode » (1637) contenant « Je pense, donc je suis » ?",
        "options": ["René Descartes", "Blaise Pascal", "Montesquieu"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1236",
        "question": "Dans « Le Cid » de Pierre Corneille, quel dilemme déchire Rodrigue ?",
        "options": ["L'honneur familial et son amour pour Chimène", "La foi religieuse et le devoir royal", "La richesse matérielle et la gloire militaire"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1237",
        "question": "Quel écrivain a écrit le célèbre article « J'accuse... ! » en faveur du capitaine Dreyfus ?",
        "options": ["Émile Zola", "Anatole France", "Octave Mirbeau"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1238",
        "question": "Quel est le plus prestigieux prix littéraire décerné chaque année en France depuis 1903 ?",
        "options": ["Le Prix Goncourt", "Le Prix Renaudot", "Le Prix Femina"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1239",
        "question": "Quel poème célèbre d'Arthur Rimbaud décrit les couleurs attribuées aux différentes voyelles ?",
        "options": ["Voyelles", "Le Bateau ivre", "Le Dormeur du val"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1240",
        "question": "Qui a rédigé « Les Essais », œuvre pionnière d'introspection philosophique au XVIe siècle ?",
        "options": ["Michel de Montaigne", "François Rabelais", "Pierre de Ronsard"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1241",
        "question": "Dans « Les Misérables », quel inspecteur de police poursuit obstinément Jean Valjean ?",
        "options": ["Javert", "Gavroche", "Thénardier"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1242",
        "question": "Quel genre théâtral caractérise la pièce « La Cantatrice chauve » d'Eugène Ionesco ?",
        "options": ["Le théâtre de l'absurde", "Le drame bourgeois", "La tragédie lyrique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1243",
        "question": "Quel poète de la Renaissance a écrit le sonnet « Mignonne, allons voir si la rose » ?",
        "options": ["Pierre de Ronsard", "Joachim Du Bellay", "Clément Marot"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1244",
        "question": "Quel philosophe a écrit le traité politique « De l'esprit des lois » théorisant la séparation des pouvoirs ?",
        "options": ["Montesquieu", "Jean-Jacques Rousseau", "Voltaire"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1245",
        "question": "Quel poète surréaliste est l'auteur du « Manifeste du surréalisme » paru en 1924 ?",
        "options": ["André Breton", "Paul Éluard", "Louis Aragon"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1246",
        "question": "Quel écrivain français a reçu le Prix Nobel de littérature en 1957 pour l'ensemble de son œuvre ?",
        "options": ["Albert Camus", "Jean-Paul Sartre", "François Mauriac"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1247",
        "question": "Dans la versification française classique, comment qualifie-t-on des rimes disposées selon le schéma ABBA ?",
        "options": ["Des rimes embrassées", "Des rimes croisées", "Des rimes suivies (ou plates)"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1248",
        "question": "Quel roman d'Alexandre Dumas raconte la vengeance implacable d'Edmond Dantès ?",
        "options": ["Le Comte de Monte-Cristo", "Les Trois Mousquetaires", "La Reine Margot"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1249",
        "question": "Qui a fondé l'Académie française en 1635 ?",
        "options": ["Le Cardinal de Richelieu", "Le Roi Louis XIV", "Le Cardinal Mazarin"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1250",
        "question": "Quel célèbre recueil de contes contient « Le Petit Chaperon rouge » et « Cendrillon » (1697) ?",
        "options": ["Les Contes de ma mère l'Oye de Charles Perrault", "Les Fables de La Fontaine", "Les Contes cruels de Villiers de L'Isle-Adam"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    }
]

def main():
    with open('questions/languages/french.json', 'r', encoding='utf-8') as f:
        data = json.load(f)

    existing_ids = {q['id'] for q in data}
    existing_texts = {q['question'].strip() for q in data}

    for q in new_questions:
        assert q['id'] not in existing_ids, f"Duplicate ID: {q['id']}"
        assert q['question'].strip() not in existing_texts, f"Duplicate question text: {q['question']}"
        assert len(q['options']) == 3, f"Question {q['id']} must have exactly 3 options"
        assert 0 <= q['answer'] <= 2, f"Question {q['id']} answer out of range: {q['answer']}"
        assert q['difficulty'] in ['easy', 'medium', 'hard', 'expert'], f"Invalid difficulty in {q['id']}"
        assert q['category'], f"Missing category in {q['id']}"
        for opt in q['options']:
            assert opt.strip(), f"Empty option in {q['id']}"
        existing_ids.add(q['id'])
        existing_texts.add(q['question'].strip())

    data.extend(new_questions)

    with open('questions/languages/french.json', 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=2)

    print(f"Batch 06 appended successfully! Total in french.json: {len(data)}")

if __name__ == '__main__':
    main()
