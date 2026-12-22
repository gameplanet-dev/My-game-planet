# -*- coding: utf-8 -*-
"""
Batch 08: Questions fr_1501 to fr_1750 (250 genuine French questions)
Categories:
- Compétences de communication: 31 questions (fr_1501 - fr_1531) -> Total 218
- Expressions idiomatiques & Proverbes: 31 questions (fr_1532 - fr_1562) -> Total 218
- Grammaire & Syntaxe: 32 questions (fr_1563 - fr_1594) -> Total 219
- Orthographe & Accords: 32 questions (fr_1595 - fr_1626) -> Total 219
- Difficultés & Pièges de la langue: 31 questions (fr_1627 - fr_1657) -> Total 219
- Vocabulaire & Registres de langue: 31 questions (fr_1658 - fr_1688) -> Total 219
- Figures de style & Rhétorique: 31 questions (fr_1689 - fr_1719) -> Total 219
- Littérature & Culture littéraire: 31 questions (fr_1720 - fr_1750) -> Total 219
Total: 250 questions
"""

import json

new_questions = [
    # --- COMPÉTENCES DE COMMUNICATION (31 questions: fr_1501 - fr_1531) ---
    {
        "id": "fr_1501",
        "question": "En négociation et improvisation, que favorise l'application du principe « Oui, et... » ?",
        "options": ["Accueillir l'idée de son interlocuteur et y ajouter une proposition constructive", "Approuver tout ce qui est dit sans rien proposer en retour", "Contredire systématiquement avec politesse"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1502",
        "question": "Quel effet psychologique démontre que les attentes positives d'un encadrant améliorent les performances de son collaborateur ?",
        "options": ["L'effet Pygmalion", "L'effet Golem", "L'effet Barnum"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1503",
        "question": "Qu'appelle-t-on « l'illusion de transparence » lors d'une allocution en public ?",
        "options": ["La surestimation par l'orateur de la capacité du public à deviner son anxiété intérieure", "Le port de vêtements inadaptés aux projecteurs de scène", "L'incapacité de mémoriser les diapositives"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1504",
        "question": "Quel principe fondamental de la communication interpersonnelle a été formulé par Paul Watzlawick à Palo Alto ?",
        "options": ["« On ne peut pas ne pas communiquer »", "« Seuls les écrits font autorité juridique »", "« Parler vite convainc toujours son auditoire »"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1505",
        "question": "Dans l'animation d'une table ronde, qu'est-ce qu'une « question relais » ?",
        "options": ["Une question posée par un participant que l'animateur renvoie à un autre intervenant pour enrichir le débat", "Une question posée à voix basse pendant une interruption", "Une devinette récréative pour faire patienter la salle"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1506",
        "question": "Quelle posture physique au pupitre inspire la stabilité et la confiance chez un orateur ?",
        "options": ["Avoir les deux pieds bien ancrés au sol, écartés à la largeur des épaules", "Se balancer continuellement d'un pied sur l'autre", "S'appuyer lourdement d'une seule main sur le bord de la table"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1507",
        "question": "En négociation contractuelle, quelle formule illustre une concession conditionnelle équilibrée ?",
        "options": ["« Si vous acceptez de prolonger le contrat de deux ans, nous pourrons réduire le tarif de 5 % »", "« Nous réduisons le tarif sans rien vous demander en échange »", "« Nous refusons tout compromis sur l'ensemble des points »"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1508",
        "question": "Quelle attitude est recommandée lorsqu'un interlocuteur s'exprime avec une vive émotion colérique ?",
        "options": ["Écouter sans l'interrompre, marquer un silence respectueux, puis reformuler les faits objectivement", "Lui crier d'arrêter immédiatement ses jérémiades", "Quitter la pièce en claquant violemment la porte"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1509",
        "question": "Dans le modèle de communication de Lasswell, quelle question fondamentale analyse le public récepteur ?",
        "options": ["« À qui ? »", "« Par quel canal ? »", "« Avec quel effet ? »"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1510",
        "question": "Que permet la technique du « disque rayé » face à une tentative d'intimidation ou de harcèlement verbal ?",
        "options": ["Maintenir fermement son refus avec calme sans entrer dans une spirale de justification", "Pleurer pour attendrir son agresseur", "Réciter un poème classique à haute voix"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1511",
        "question": "Quelle formule de politesse convient particulièrement pour clore une lettre adressée à un préfet de région ?",
        "options": ["Je vous prie d'agréer, Monsieur le Préfet, l'expression de ma haute considération.", "Bien cordialement, à bientôt.", "Salut amical et respectueux."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1512",
        "question": "En conduite de projet, quel est l'avantage principal d'un retour d'expérience (RETEX) immédiat ?",
        "options": ["Capitaliser sur les leçons apprises pendant que les détails de l'action sont encore frais dans les mémoires", "Désigner immédiatement un coupable pour les retards", "Supprimer les archives documentaires du projet"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1513",
        "question": "Que préconise la méthode FAST pour la formulation d'un feedback managérial ?",
        "options": ["Fréquent, Précis (Accurate), Spécifique et Opportun (Timely)", "Froid, Agressif, Sévère et Tranchant", "Flou, Aléatoire, Sympathique et Tardif"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1514",
        "question": "Quelle réaction favorise la désescalade lors d'un quiproquo dans une messagerie écrite ?",
        "options": ["Proposer un appel vocal direct pour lever l'ambiguïté en direct avec bienveillance", "Envoyer un message agressif en lettres majuscules", "Mettre toute la direction générale en copie cachée pour se plaindre"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1515",
        "question": "Qu'est-ce qu'un « argument ad populum » en rhétorique et argumentation ?",
        "options": ["Un sophisme qui prétend qu'une idée est vraie uniquement parce que la majorité du peuple y adhère", "Un argument fondé sur des équations mathématiques certifiées", "Un discours prononcé exclusivement dans une langue régionale"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1516",
        "question": "Lors d'un entretien annuel d'évaluation, quel pourcentage du temps de parole le manager devrait-il idéalement laisser au collaborateur ?",
        "options": ["La majorité du temps (environ 60 à 70 %) pour favoriser son expression", "Moins de 10 % afin de lui dicter toutes les directives", "Exactement 0 %, seul le manager doit parler"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1517",
        "question": "Dans le langage non verbal, que traduit souvent le fait de hocher la tête avec un léger sourire lors d'une conversation ?",
        "options": ["L'écoute attentive, l'encouragement à poursuivre et l'assentiment", "L'agacement extrême et le mépris", "Le refus total d'entendre les arguments adverses"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1518",
        "question": "Quelle compétence relationnelle permet d'exprimer son désaccord sans humilier ni heurter son collègue ?",
        "options": ["Le tact et la délicatesse diplomatique", "L'arrogance intellectuelle", "La flagornerie hypocrite"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1519",
        "question": "En communication de crise, quel est l'inconvénient majeur de la formule « Pas de commentaire » ?",
        "options": ["Elle donne l'impression d'une culpabilité ou d'un refus de transparence qui aggrave les soupçons", "Elle rassure immédiatement l'ensemble des médias", "Elle annule toute procédure judiciaire en cours"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1520",
        "question": "Quelle technique de présentation orale consiste à démarrer par une anecdote saisissante ou un fait marquant ?",
        "options": ["Une accroche (ou amorce)", "Une paraphrase", "Un épilogue"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1521",
        "question": "Dans une négociation commerciale, qu'appelle-t-on le « point de rupture » (ou prix de réserve) ?",
        "options": ["La limite financière en deçà ou au-delà de laquelle il est préférable de refuser l'accord", "Le moment où l'acheteur quitte bruyamment la pièce", "La date de résiliation automatique du contrat annuel"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1522",
        "question": "Quel bénéfice procure le fait de reformuler les propos de son contradicteur avec ses propres mots avant de répondre ?",
        "options": ["Vérifier la bonne compréhension mutuelle et désamorcer le sentiment de ne pas être écouté", "Démontrer qu'on a une meilleure maîtrise du dictionnaire que lui", "Rallonger inutilement la durée de la séance"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1523",
        "question": "Dans l'échelle de communication de Schulz von Thun, quelles sont les 4 facettes d'un message ?",
        "options": ["Le contenu factuel, la révélation de soi, la relation et l'appel (action demandée)", "Le début, le milieu, la fin et la conclusion", "Le son, la lumière, la température et l'espace"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1524",
        "question": "Quelle pratique d'écriture garantit la clarté d'un manuel utilisateur ?",
        "options": ["Utiliser des phrases courtes, des verbes d'action précis et des captures d'écran illustrées", "Rédiger des paragraphes de 50 lignes sans ponctuation", "Employer uniquement des métaphores poétiques"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1525",
        "question": "Qu'appelle-t-on l'écoute « flottante » ou globale en animation de débat ?",
        "options": ["Être attentif à l'ensemble des interactions, aux silences et à l'atmosphère collective sans se focaliser uniquement sur les mots", "S'endormir à moitié pendant les exposés théoriques", "Penser à ses projets de week-end pendant la réunion"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1526",
        "question": "Quelle question réflexive permet de conclure utilement une session de coaching professionnel ?",
        "options": ["Avec quelle prise de conscience ou quelle action concrète repartez-vous aujourd'hui ?", "Pourquoi avez-vous mis tant de temps à comprendre le problème ?", "Êtes-vous conscient que votre situation est désespérée ?"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1527",
        "question": "En communication orale, quel est l'impact d'un débit de parole trop rapide ?",
        "options": ["Il fatigue l'auditoire et nuit à la mémorisation des messages clés", "Il démontre un niveau d'intelligence scientifique inégalable", "Il permet d'obtenir l'accord unanime du jury sans délibération"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1528",
        "question": "Quelle méthode permet de structurer une argumentation solide en 4 temps : Thèse, Argument, Preuve, Conclusion ?",
        "options": ["La méthode TAP (ou argumentation classique)", "La spirale dialectique", "Le sophisme d'autorité"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1529",
        "question": "Que désigne la « netiquette » dans la communication moderne ?",
        "options": ["L'ensemble des règles de bienséance et de courtoisie à respecter sur Internet et par courriel", "Le protocole de cryptage des données confidentielles", "Le système de tarification des noms de domaine"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1530",
        "question": "Lorsqu'un conférencier ne connaît pas la réponse à une question inattendue du public, quelle attitude est la plus professionnelle ?",
        "options": ["Reconnaître avec humilité qu'il n'a pas l'information et proposer de se renseigner pour y répondre plus tard", "Inventer des statistiques fictives pour ne pas perdre la face", "Refuser brutalement de répondre en accusant le participant d'incompétence"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1531",
        "question": "Quel est le but premier de la technique du « recadrage positif » dans une négociation bloquée ?",
        "options": ["Changer la perspective d'un problème pour faire émerger de nouvelles opportunités de solution", "Forcer l'adversaire à reconnaître ses torts publiquement", "Remplacer l'équipe de négociation par des remplaçants"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },

    # --- EXPRESSIONS IDIOMATIQUES & PROVERBES (31 questions: fr_1532 - fr_1562) ---
    {
        "id": "fr_1532",
        "question": "Que signifie l'expression « tomber des nues » ?",
        "options": ["Être extrêmement surpris, déconcerté ou stupéfait par un événement inattendu", "Faire un saut en parachute réussi", "Prendre un coup de soleil en montagne"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1533",
        "question": "Que veut dire « avoir les dents longues » ?",
        "options": ["Être animé d'une ambition démesurée et prêt à tout pour réussir socialement", "Avoir un très grand appétit avant le dîner", "Souffrir d'une affection dentaire douloureuse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1534",
        "question": "Que signifie « pédaler dans la semoule » en langage familier ?",
        "options": ["Se débattre au milieu de grandes difficultés sans réussir à progresser", "Préparer un plat de couscous traditionnel", "Faire une course cycliste sur une route sablonneuse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1535",
        "question": "Que veut dire « donner sa langue au chat » ?",
        "options": ["Renoncer à chercher la solution d'une énigme ou d'une devinette", "Nourrir un félin domestique avec des friandises", "Garder obstinément un secret d'État"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1536",
        "question": "Que signifie « casser sa pipe » en registre populaire et familier ?",
        "options": ["Mourir (ou décéder)", "Briser accidentellement un objet en terre cuite", "Arrêter définitivement de fumer du tabac"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1537",
        "question": "Que veut dire l'expression « en faire tout un plat » ?",
        "options": ["Exagérer démesurément l'importance d'un incident mineur ou banal", "Cuisiner un banquet fastueux pour ses amis", "Servir un repas dans une assiette d'argent"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1538",
        "question": "Que signifie « mettre la charrue avant les bœufs » ?",
        "options": ["Commencer une action par où l'on devrait finir, agir avec précipitation et contre le bon sens", "Effectuer des travaux de labourage au printemps", "Atteler correctement des bêtes de somme"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1539",
        "question": "Que veut dire « passer l'éponge » après une querelle ?",
        "options": ["Pardonner, oublier une offense ou effacer les rancunes passées", "Nettoyer soigneusement les vitres de sa maison", "Éponger une dette bancaire avec ses économies"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1540",
        "question": "Que signifie « reprendre du poil de la bête » ?",
        "options": ["Reprendre des forces, retrouver son énergie ou son moral après une faiblesse", "Brosser consciencieusement un manteau d'hiver", "Adopter un nouveau chien de chasse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1541",
        "question": "Que veut dire l'expression « manger sur le pouce » ?",
        "options": ["Prendre un repas très rapide, souvent debout et sans s'attabler formellement", "Se blesser à la main en épluchant un légume", "Manger des portions extrêmement réduites"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1542",
        "question": "Que signifie « prendre ses jambes à son cou » ?",
        "options": ["S'enfuir à toute vitesse et sans hésitation", "Pratiquer la gymnastique acrobatique en salle", "Faire une longue randonnée pédestre en montagne"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1543",
        "question": "Que veut dire « rire sous cape » ?",
        "options": ["Se réjouir ou rire secrètement et discrètement sans le montrer ouvertement", "Porter une cape d'officier de marine", "Rire aux éclats lors d'un spectacle humoristique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1544",
        "question": "Que signifie l'expression « avoir un chat dans la gorge » ?",
        "options": ["Avoir la voix enrouée ou un raclement désagréable dans la gorge", "Avoir avalé un poil d'animal domestique", "Parler avec une voix aiguë et perçante"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1545",
        "question": "Que veut dire « tirer des plans sur la comète » ?",
        "options": ["Former des projets illusoires, excessifs et totalement irréalistes", "Observer le passage d'une comète avec un télescope", "Calculer la trajectoire des satellites artificiels"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1546",
        "question": "Que signifie la locution populaire « les carottes sont cuites » ?",
        "options": ["Tout est perdu, la situation est définitivement sans espoir ni issue possible", "Le repas familial est prêt à être servi à table", "La récolte des légumes d'automne a été excellente"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1547",
        "question": "Que signifie le proverbe « Qui ne dit mot consent » ?",
        "options": ["Le silence gardé face à une proposition est traditionnellement interprété comme une approbation tacite", "Il est interdit de parler durant les audiences judiciaires", "Les gens discrets sont toujours les plus fiables"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1548",
        "question": "Que signifie l'adage « Chose promise, chose due » ?",
        "options": ["Une promesse formelle engage moralement celui qui l'a faite comme une dette sacrée", "Les transactions commerciales doivent être réglées en liquide", "Il ne faut jamais rien promettre par écrit"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1549",
        "question": "Quelle est l'origine du proverbe « L'argent n'a pas d'odeur » ?",
        "options": ["Une réplique de l'empereur romain Vespasien à son fils Titus au sujet d'une taxe sur les urinoirs", "Un traité d'alchimie médiéval sur la transmutation des métaux", "Une fable célèbre de Jean de La Fontaine sur les marchands"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1550",
        "question": "Que signifie le proverbe « Après la pluie, le beau temps » ?",
        "options": ["Les épreuves et les difficultés finissent toujours par céder la place à des jours meilleurs", "Le climat tempéré alterne régulièrement entre averses et soleil", "Il convient de rester chez soi en cas de tempête hivernale"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1551",
        "question": "Que signifie l'adage « Il n'y a que la vérité qui blesse » ?",
        "options": ["Les reproches fondés sur des vérités incontestables sont ceux qui causent le plus de dépit", "Mentir permet de préserver la sensibilité de ses proches", "Toute critique est nécessairement blessante pour l'ego"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1552",
        "question": "Que veut dire « jeter de la poudre aux yeux » ?",
        "options": ["Chercher à éblouir, impressionner ou tromper quelqu'un par des apparences trompeuses", "Faire exploser des feux d'artifice à la fête nationale", "Souffrir d'une irritation oculaire due au sable du désert"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1553",
        "question": "Que signifie « avoir un coup de pompe » en registre familier ?",
        "options": ["Ressentir un accès de fatigue soudain et passager", "Gonfler les pneus de son vélo de course", "Donner un coup de pied dans un ballon"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1554",
        "question": "Que veut dire l'expression « dormir à poings fermés » ?",
        "options": ["Dormir d'un sommeil très lourd, profond et paisible", "Faire des cauchemars où l'on doit se battre", "Dormir sur un sol dur sans couverture"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1555",
        "question": "Que signifie « avoir le beurre et l'argent du beurre » ?",
        "options": ["Vouloir cumuler tous les avantages d'une situation sans en accepter les contreparties nécessaires", "Être propriétaire d'une exploitation laitière rentable", "Gagner beaucoup d'argent grâce à des investissements sûrs"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1556",
        "question": "Que veut dire l'expression « mettre la main à la pâte » ?",
        "options": ["Participer activement et concrètement à l'exécution d'un travail ou d'un projet", "Pétrir la pâte à pain chez un meunier", "Toucher des matières salissantes sans gants de protection"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1557",
        "question": "Que signifie « rendre la pareille » à quelqu'un ?",
        "options": ["Rendre un bienfait ou une offense de manière égale à ce que l'on a reçu", "Prêter une somme d'argent avec intérêt", "Offrir un vêtement identique au sien"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1558",
        "question": "Que veut dire « se jeter à l'eau » dans un sens figuré ?",
        "options": ["Se décider enfin à agir avec courage face à une épreuve difficile ou redoutée", "Faire un plongeon acrobatique dans une piscine olympique", "Tenter une action désespérée sans aucune issue"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1559",
        "question": "Que signifie le proverbe « Les paroles s'envolent, les écrits restent » ?",
        "options": ["Les engagements verbaux s'oublient facilement tandis que les actes écrits constituent des preuves durables", "La poésie orale est supérieure à la littérature écrite", "Il est inutile d'archiver les correspondances administratives"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1560",
        "question": "Que veut dire « être au bout du rouleau » ?",
        "options": ["Être totalement épuisé physiquement, moralement ou à court de ressources", "Arriver à la fin d'un parchemin de lecture", "Terminer la rénovation d'un rouleau de peinture"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1561",
        "question": "Que signifie l'expression « chercher midi à quatorze heures » ?",
        "options": ["Compliquer inutilement une chose pourtant très simple et évidente", "Régler sa montre sur un fuseau horaire erroné", "Déjeuner avec un retard considérable sur l'horaire normal"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1562",
        "question": "Que veut dire « couper les ponts » avec quelqu'un ?",
        "options": ["Rompre définitivement et volontairement toute relation ou communication avec lui", "Détruire une voie de passage militaire lors d'une retraite", "Changer d'itinéraire pour éviter les embouteillages"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },

    # --- GRAMMAIRE & SYNTAXE (32 questions: fr_1563 - fr_1594) ---
    {
        "id": "fr_1563",
        "question": "Dans « Il a tant travaillé qu'il a réussi », quelle circonstance exprime la proposition subordonnée ?",
        "options": ["La conséquence", "La cause", "Le but"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1564",
        "question": "Quelle est la forme du verbe au subjonctif présent dans : « Il faut que nous ... notre travail » ?",
        "options": ["fassions (du verbe faire)", "ferons", "faisons"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1565",
        "question": "Quelle est la fonction grammaticale de « courageux » dans « Ces soldats paraissent courageux » ?",
        "options": ["Attribut du sujet", "Épithète liée", "Complément d'objet direct"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1566",
        "question": "Quelle forme verbale correspond à la 2e personne du singulier de l'impératif présent du verbe « savoir » ?",
        "options": ["Sache", "Sais", "Saches"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1567",
        "question": "Dans « Chacun de vous recevra un diplôme », quel est le nombre du verbe « recevra » ?",
        "options": ["Singulier (car le pronom sujet « chacun » est au singulier)", "Pluriel (commandé par le complément « vous »)", "Invariable"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1568",
        "question": "Quelle phrase illustre l'accord correct de l'adverbe « tout » devant un adjectif féminin commençant par une consonne ?",
        "options": ["Elle était toute confuse de son erreur.", "Elle était tout confuse de son erreur.", "Elle était tous confuse de son erreur."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1569",
        "question": "Quelle est la fonction de la proposition dans : « Je souhaite qu'il vienne » ?",
        "options": ["Proposition subordonnée complétive (COD de souhaite)", "Proposition subordonnée circonstancielle de temps", "Proposition relative adjective"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1570",
        "question": "Quel est le participe passé du verbe « croître » (grandir) au masculin singulier ?",
        "options": ["Crû (avec un accent circonflexe pour le distinguer de cru du verbe croire)", "Cru", "Croît"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1571",
        "question": "Dans « C'est lui qui ... raison », quelle forme verbale s'accorde correctement avec le pronom réfléchi sujet ?",
        "options": ["a (3e personne du singulier correspondant à « lui »)", "as", "ont"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1572",
        "question": "Quelle est la nature du mot « quiconque » dans « Quiconque enfreint la loi sera puni » ?",
        "options": ["Pronom indéfini relatif", "Conjonction adversative", "Adverbe de manière"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1573",
        "question": "Quel est le temps du verbe dans la proposition « Si vous aviez écouté les consignes » ?",
        "options": ["Plus-que-parfait de l'indicatif", "Imparfait de l'indicatif", "Passé antérieur"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1574",
        "question": "Quelle phrase respecte la concordance des temps au discours indirect dans le passé : « Il a dit : 'Je viendrai demain' » ?",
        "options": ["Il a dit qu'il viendrait le lendemain (conditionnel présent).", "Il a dit qu'il viendra demain.", "Il a dit qu'il vînt le jour d'après."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1575",
        "question": "Dans « Les oiseaux chantent dès l'aube », quelle est la voix du verbe ?",
        "options": ["La voix active", "La voix passive", "La voix moyenne"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1576",
        "question": "Quelle forme verbale correspond à la 1re personne du pluriel de l'imparfait du subjonctif du verbe « avoir » ?",
        "options": ["Que nous eussions", "Que nous ayons", "Que nous avions"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1577",
        "question": "Quelle est la fonction du mot « demain » dans « La réunion aura lieu demain » ?",
        "options": ["Complément circonstanciel de temps", "Complément d'objet direct", "Attribut du verbe"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1578",
        "question": "Dans quelle phrase trouve-t-on un infinitif ayant une fonction de sujet ?",
        "options": ["Mentir est un vilain défaut.", "Il aime beaucoup mentir.", "Il est parti sans rien dire."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1579",
        "question": "Quelle est la règle d'accord de « tel que » introduisant une énumération d'exemples ?",
        "options": ["« Tel » s'accorde en genre et en nombre avec le nom qui précède (des fruits tels que la pomme)", "« Tel » reste toujours invariable au masculin singulier", "« Tel » s'accorde avec le nom qui suit immédiatement « que »"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1580",
        "question": "Dans « Il mange pour vivre », quelle circonstance exprime la proposition infinitive « pour vivre » ?",
        "options": ["Le but (ou la finalité)", "La cause", "La concession"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1581",
        "question": "Quel est le féminin de l'adjectif « malin » ?",
        "options": ["Maligne", "Maline", "Malite"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1582",
        "question": "Dans « C'est à vous que je pense », quel pronom personnel est mis en relief ?",
        "options": ["Vous (complément d'objet indirect)", "Je (sujet)", "C'est (présentatif)"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1583",
        "question": "Quel est le temps du verbe dans « Aussitôt qu'il eut achevé sa tâche, il s'endormit » ?",
        "options": ["Passé antérieur", "Plus-que-parfait", "Passé composé"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1584",
        "question": "Dans quelle phrase le mot « même » est-il un adverbe invariable ?",
        "options": ["Même les plus prudents ont été surpris.", "Ce sont les mêmes causes qui produisent les mêmes effets.", "Elle a confectionné sa robe elle-même."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1585",
        "question": "Quelle forme verbale correspond à la 3e personne du pluriel du présent de l'indicatif du verbe « coudre » ?",
        "options": ["Ils cousent", "Ils coudent", "Ils coussent"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1586",
        "question": "Dans « La pièce où nous sommes entrés », quelle est la nature de « où » ?",
        "options": ["Pronom relatif de lieu", "Adverbe interrogatif", "Conjonction de subordination"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1587",
        "question": "Quelle est la terminaison du conditionnel présent à la 1re personne du singulier ?",
        "options": ["-rais", "-rai", "-rait"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1588",
        "question": "Quelle phrase utilise correctement le pronom « en » pour remplacer un groupe nominal introduit par « de » ?",
        "options": ["Il revient de Rome -> Il en revient.", "Il va à Paris -> Il en va.", "Il pense à son ami -> Il en pense."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1589",
        "question": "Quelle est la fonction de « cet été » dans la phrase : « Nous irons en Espagne cet été » ?",
        "options": ["Complément circonstanciel de temps", "Complément d'objet direct", "Attribut du sujet"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1590",
        "question": "Quelle est la forme du verbe au subjonctif présent dans : « Il est indispensable que vous ... attentifs » ?",
        "options": ["soyez", "êtes", "seriez"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1591",
        "question": "Dans « Ces cerises sont délicieuses, j'en ai cueilli dix », que remplace le pronom « en » ?",
        "options": ["Des cerises (COD partitif)", "Dix personnes", "Le panier"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1592",
        "question": "Quel est le pluriel du déterminant démonstratif « cet » devant un nom masculin pluriel ?",
        "options": ["Ces", "Cets", "Cette"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1593",
        "question": "Quelle est la fonction grammaticale de « à pleurer » dans : « Cette tragédie est triste à pleurer » ?",
        "options": ["Complément de l'adjectif triste", "Complément d'objet direct", "Complément circonstanciel de temps"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1594",
        "question": "Quel mode verbal exprime l'ordre, le conseil ou l'interdiction sans pronom personnel sujet exprimé ?",
        "options": ["L'impératif", "L'indicatif", "Le subjonctif"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },

    # --- ORTHOGRAPHE & ACCORDS (32 questions: fr_1595 - fr_1626) ---
    {
        "id": "fr_1595",
        "question": "Comment s'accorde l'adjectif de couleur dans : « Elle porte des gants ... » ?",
        "options": ["châtains (adjectif variable issu du nom de la châtaigne)", "châtain", "châtaines"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1596",
        "question": "Quelle est la graphie exacte du nom masculin désignant un obstacle imprévu ?",
        "options": ["Un écueil", "Un écueill", "Un éceuil"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1597",
        "question": "Comment s'accorde le participe passé dans : « Ces deux collègues se sont ... dès leur première rencontre » ?",
        "options": ["plu (invariable car verbe pronominal plaire à quelqu'un)", "plus", "plues"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1598",
        "question": "Quelle phrase est correctement orthographiée avec la conjonction « quoique » en un seul mot ?",
        "options": ["Quoiqu'il soit fatigué, il a poursuivi son chemin.", "Quoi qu'il soit fatigué, il a poursuivi son chemin.", "Quoit qu'il soit fatigué, il a poursuivi son chemin."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1599",
        "question": "Quelle est l'orthographe correcte du mot désignant un sentiment de fierté excessive ?",
        "options": ["L'orgueil", "L'orgeuil", "L'orgueuil"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1600",
        "question": "Quel est le pluriel du mot composé « porte-clé » ?",
        "options": ["Des porte-clés (ou porte-clefs)", "Des portes-clé", "Des portes-clés"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1601",
        "question": "Comment s'accorde le participe passé dans : « Les dix kilomètres qu'il a ... » ?",
        "options": ["couru (invariable car les kilomètres sont un complément de mesure et non un COD)", "courus", "courue"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1602",
        "question": "Quelle est la graphie exacte de l'adverbe issu de « patient » ?",
        "options": ["Patiemment", "Patiament", "Patientment"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1603",
        "question": "Quel mot prend deux « l » et un seul « b » ?",
        "options": ["L'imbécillité (graphie traditionnelle)", "L'imbécilité", "L'imbélicité"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1604",
        "question": "Comment s'accorde l'adjectif dans : « Elle a les yeux bleu ... » ?",
        "options": ["clair (invariable car composé d'un adjectif de couleur et d'une nuance)", "clairs", "claires"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1605",
        "question": "Quelle phrase respecte l'accord du participe passé avec « avoir » ?",
        "options": ["Quelle belle histoire tu nous as racontée !", "Quelle belle histoire tu nous as raconté !", "Quelle belle histoire tu nous as racontés !"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1606",
        "question": "Quelle est l'orthographe correcte du mot désignant un cercueil ou monument funéraire en pierre ?",
        "options": ["Un sarcophage", "Un sarcope", "Un sarcofage"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1607",
        "question": "Quel est le pluriel du mot composé « demi-heure » ?",
        "options": ["Des demi-heures (demi reste invariable devant un nom)", "Des demies-heures", "Des demies-heure"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1608",
        "question": "Comment s'écrit le mot désignant une substance douce produite par les abeilles ?",
        "options": ["Le miel", "Le myel", "Le mielle"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1609",
        "question": "Quelle est la graphie exacte du verbe à l'indicatif présent : « Nous ... le passage » ?",
        "options": ["cédons", "cèdons", "céddons"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1610",
        "question": "Comment s'accorde le participe passé dans : « Les sommes que ce projet a ... » ?",
        "options": ["coûté (invariable car verbe de mesure de valeur sans véritable COD)", "coûtées", "coûtés"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1611",
        "question": "Quelle est l'orthographe correcte du mot désignant l'action de parcourir des yeux un texte ?",
        "options": ["La lecture", "La lécture", "La lectûre"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1612",
        "question": "Comment s'accorde l'adjectif dans : « Elles sont toutes ... à ce rendez-vous » ?",
        "options": ["prêtes", "prêt", "près"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1613",
        "question": "Quelle phrase est correctement orthographiée avec le mot « voir » ou « voire » ?",
        "options": ["Il faudra des mois, voire des années pour reconstruire le pont.", "Il faudra des mois, voir des années pour reconstruire le pont.", "Il faudra des mois, voires des années."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1614",
        "question": "Quel mot s'écrit avec une double consonne « mm » ?",
        "options": ["Grammaire", "Gramaire", "Grammair"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1615",
        "question": "Quel est le pluriel de « madame » en français classique ?",
        "options": ["Mesdames", "Madames", "Messdames"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1616",
        "question": "Comment s'accorde le participe passé dans : « Ces artistes se sont ... un nom illustre » ?",
        "options": ["fait (le COD « un nom » est placé après le verbe)", "faits", "faite"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1617",
        "question": "Quelle est la graphie exacte de l'adjectif féminin de « caduc » ?",
        "options": ["Caduque", "Caduce", "Caduke"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1618",
        "question": "Quel mot prend un accent circonflexe sur le « a » ?",
        "options": ["Une tâche (au sens de besogne ou travail confié)", "Une tache (au sens de salissure)", "Une tachette"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1619",
        "question": "Comment s'écrit le mot désignant une plante potagère aromatique de la famille de l'oignon ?",
        "options": ["L'échalote (ou échalotte)", "L'échallote", "L'échalottee"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1620",
        "question": "Quelle est l'orthographe correcte de l'adverbe issu de « différent » ?",
        "options": ["Différemment", "Différament", "Différement"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1621",
        "question": "Quel est le pluriel du mot « corail » ?",
        "options": ["Des coraux", "Des corails", "Des corailles"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1622",
        "question": "Comment s'accorde le participe passé dans : « Elle s'est ... la cheville » ?",
        "options": ["foulé (le COD « la cheville » suit le verbe)", "foulée", "foulés"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1623",
        "question": "Quelle est la bonne orthographe pour le nom féminin désignant une promenade en bateau ?",
        "options": ["Une croisière", "Une croisiere", "Une croysière"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1624",
        "question": "Comment s'écrit l'adjectif dans : « Des rubans bleu ... » ?",
        "options": ["roi (invariable car nom employé comme qualificatif de nuance)", "rois", "royaux"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1625",
        "question": "Quel mot s'écrit avec un « ph » pour transcrire le son [f] ?",
        "options": ["La métaphore", "Le phare", "Tous les deux"],
        "answer": 2,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1626",
        "question": "Quelle phrase est correctement accordée avec « mille » ?",
        "options": ["Dix mille personnes étaient rassemblées (mille est invariable).", "Dix milles personnes étaient rassemblées.", "Dix-milles personnes étaient rassemblées."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },

    # --- DIFFICULTÉS & PIÈGES DE LA LANGUE (31 questions: fr_1627 - fr_1657) ---
    {
        "id": "fr_1627",
        "question": "Quelle est la différence entre « inculquer » et « inoculer » ?",
        "options": ["Inculquer signifie enseigner et faire entrer dans l'esprit, inoculer signifie introduire un virus ou une substance biologique", "Inculquer concerne la médecine chirurgicale, inoculer s'applique aux devoirs d'école", "Ce sont deux termes identiques issus de l'italien médiéval"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1628",
        "question": "Quelle expression française équivalente remplace avantageusement l'anglicisme « booster » ?",
        "options": ["Stimuler (ou dynamiser, renforcer)", "Augmenter de force", "Accélérer en panique"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1629",
        "question": "Pourquoi la formule « à l'attention de » diffère-t-elle de « à l'intention de » sur un courrier ?",
        "options": ["« À l'attention de » désigne le destinataire officiel, « à l'intention de » signifie qu'on agit en l'honneur ou au bénéfice de quelqu'un", "« À l'attention de » s'emploie uniquement pour les cartes postales", "Il s'agit d'une simple divergence orthographique sans conséquence"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1630",
        "question": "Quel pléonasme trouve-t-on dans la phrase : « Ils ont collaboré ensemble sur ce dossier » ?",
        "options": ["« Collaborer ensemble » (car le préfixe col- signifie déjà avec/ensemble)", "« Sur ce dossier »", "« Ils ont collaboré »"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1631",
        "question": "Quelle est la distinction entre « décréter » et « légiférer » en droit public ?",
        "options": ["Le pouvoir exécutif prend des décrets, le pouvoir législatif (Parlement) vote des lois", "Décréter relève des tribunaux, légiférer relève de la police", "Ces deux termes désignent exactement la même compétence ministérielle"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1632",
        "question": "Quel mot français recommandé remplace l'anglicisme « flyer » dans la communication d'entreprise ?",
        "options": ["Prospectus (ou tract, dépliant)", "Papier volant", "Avis d'air"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1633",
        "question": "Quelle nuance oppose « partial » et « partiel » ?",
        "options": ["Partial qualifie quelqu'un qui prend parti et manque d'impartialité, partiel qualifie ce qui ne constitue qu'une partie d'un tout", "Partial signifie incomplet, partiel signifie injuste", "Ce sont deux variantes orthographiques interchangeables"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1634",
        "question": "Quelle faute trouve-t-on dans la tournure « Comme convenu ensemble lors de notre réunion » ?",
        "options": ["C'est un pléonasme fautif car « convenir » implique déjà un accord commun", "C'est un solécisme de temps de verbe", "C'est un barbarisme lexical inconnu"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1635",
        "question": "Quelle est la différence entre « perpétuel » et « pérenne » ?",
        "options": ["Perpétuel souligne la continuité ininterrompue sans fin, pérenne met l'accent sur la durabilité et la résistance au temps", "Perpétuel concerne les peines de prison, pérenne s'applique aux fleurs annuelles", "Ce sont des termes parfaitement identiques"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1636",
        "question": "Quelle expression française équivalente remplace le mot anglais « challenge » ?",
        "options": ["Défi (ou enjeu)", "Combat sportif forcé", "Test de provocation"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1637",
        "question": "Dans quel cas le verbe « amener » est-il utilisé fautivement à la place de « apporter » ?",
        "options": ["« Amène-moi le livre de grammaire » (un objet inanimé s'apporte)", "« Amène ton cousin à la fête »", "« Le guide a amené les randonneurs au refuge »"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1638",
        "question": "Quelle distinction existe entre « notable » et « notoire » ?",
        "options": ["Notable signifie digne d'être remarqué ou important, notoire signifie connu de tous de manière publique et évidente", "Notable signifie secret, notoire signifie discret", "Ce sont deux doublons sémantiques sans aucune nuance"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1639",
        "question": "Quelle formule comporte un pléonasme indésirable ?",
        "options": ["Reporter à une date ultérieure (reporter contient déjà l'idée de différer dans le temps)", "Fixer la date définitive", "Organiser la séance plénière"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1640",
        "question": "Quel faux-ami prête à confusion entre l'anglais « delay » et le français « délai » ?",
        "options": ["L'anglais « delay » signifie un « retard », alors qu'en français un « délai » désigne un laps de temps accordé pour agir", "L'anglais « delay » signifie une amende financière", "Le français « délai » signifie une interdiction de séjour"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1641",
        "question": "Quelle est la différence entre « suggérer » et « subjuguer » ?",
        "options": ["Suggérer signifie insinuer ou proposer discrètement une idée, subjuguer signifie séduire, fasciner ou soumettre complètement", "Suggérer signifie vaincre par la force militaire, subjuguer signifie chuchoter à l'oreille", "Les deux verbes s'emploient indifféremment l'un pour l'autre"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1642",
        "question": "Pourquoi la locution « faire partie de » ne doit-elle pas être confondue avec « prendre part à » ?",
        "options": ["« Faire partie de » indique l'appartenance à un ensemble (ex: un club), « prendre part à » signifie participer activement à une action", "« Faire partie de » est une faute d'orthographe proscrite", "« Prendre part à » concerne uniquement le partage d'un héritage"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1643",
        "question": "Quel mot français officiel remplace « open space » dans l'organisation des bureaux ?",
        "options": ["Bureau paysager (ou plateau ouvert)", "Espace collectif sans toit", "Grande salle de cantine"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1644",
        "question": "Quelle est la nuance de sens entre « prééminent » et « prépondérant » ?",
        "options": ["Prééminent s'applique au rang ou à la distinction supérieure, prépondérant renvoie à ce qui l'emporte par le poids de son autorité ou de ses voix", "Prééminent signifie très riche, prépondérant signifie obèse", "Ce sont deux synonymes stricts"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1645",
        "question": "Quelle tournure est un solécisme dans l'expression d'une cause favorable ?",
        "options": ["« C'est à cause de sa promotion qu'il est heureux » (employer « grâce à » car l'effet est positif)", "« C'est grâce à son travail acharné qu'il a réussi »", "« En raison des intempéries, la circulation est interrompue »"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1646",
        "question": "Quelle est la différence entre « infectieux » et « infect » ?",
        "options": ["Infectieux se rapporte à une transmission microbienne de maladie, infect qualifie une odeur ou un goût d'une puanteur repoussante", "Infectieux signifie aimable, infect signifie contagieux", "Il n'y a aucune différence lexicale"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1647",
        "question": "Quelle formule contient un pléonasme évident ?",
        "options": ["Trier et sélectionner les candidats (trier consiste déjà à sélectionner)", "Examiner les dossiers", "Convoquer les lauréats"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1648",
        "question": "Que remplace le terme français recommandé « smartphone » ?",
        "options": ["Téléphone intelligent (ou ordiphone)", "Appareil vocal sans fil", "Micro-ordinateur portatif"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1649",
        "question": "Quelle est la distinction exacte entre « agonir » et « agoniser » ?",
        "options": ["Agonir signifie accabler d'injures ou de reproches (ex: agonir d'injures), agoniser signifie être sur le point de mourir", "Agonir signifie faire de l'exercice physique, agoniser signifie chanter faux", "Ce sont deux formes verbales d'un même verbe de la 1re conjugaison"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1650",
        "question": "Pourquoi la tournure « malgré que » suivie du subjonctif est-elle déconseillée par l'Académie (sauf avec le verbe en avoir) ?",
        "options": ["Parce que la préposition « malgré » ne s'emploie traditionnellement qu'avec un nom (employer « bien que » ou « quoique » avec le subjonctif)", "Parce que c'est un anglicisme moderne", "Parce que le mot malgré n'existe pas en vieux français"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1651",
        "question": "Quelle est la différence entre « éluder » et « élucider » ?",
        "options": ["Éluder signifie éviter adroitement une difficulté ou une question, élucider signifie rendre clair et éclaircir un mystère", "Éluder signifie célébrer un triomphe, élucider signifie perdre un document", "Ces deux termes ont exactement le même sens en logique"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1652",
        "question": "Quel mot français équivalent remplace « brainstorming » selon la commission d'enrichissement de la langue ?",
        "options": ["Remue-méninges", "Choc des cerveaux", "Pensée partagée"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1653",
        "question": "Quelle distinction de sens existe entre « judiciaire » et « juridique » ?",
        "options": ["Judiciaire se rapporte aux tribunaux et à la justice en exercice, juridique concerne le droit et les règles légales en général", "Judiciaire concerne les avocats uniquement, juridique s'applique aux notaires", "Il n'y a aucune différence en pratique professionnelle"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1654",
        "question": "Quelle phrase est correcte concernant le verbe « pallier » ?",
        "options": ["Elle a su pallier ce contretemps avec brio.", "Elle a su pallier à ce contretemps avec brio.", "Elle a su pallier de ce contretemps avec brio."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1655",
        "question": "Quelle est la nuance entre « opportun » et « opportuniste » ?",
        "options": ["Opportun qualifie ce qui arrive à propos au bon moment, opportuniste qualifie quelqu'un qui règle sa conduite sur ses seuls intérêts immédiats", "Opportun signifie dangereux, opportuniste signifie courageux", "Ce sont deux adjectifs synonymes parfaits"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1656",
        "question": "Quelle formule renferme un pléonasme vicieux ?",
        "options": ["Première ébauche (une ébauche étant par nature le premier état d'un travail)", "Projet achevé", "Plan définitif"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1657",
        "question": "Quel faux-ami anglais prête à confusion avec « versatile » dans la langue soignée ?",
        "options": ["« Versatile » qui signifie polyvalent en anglais mais inconstant et changeant en français", "« sensible » qui signifie raisonnable en anglais mais émotif en français", "Tous les deux sont des faux-amis classiques très fréquents"],
        "answer": 2,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },

    # --- VOCABULAIRE & REGISTRES DE LANGUE (31 questions: fr_1658 - fr_1688) ---
    {
        "id": "fr_1658",
        "question": "Que signifie l'adjectif « impavide » en registre soutenu ?",
        "options": ["Qui ne manifeste aucune crainte, impassible et intrépide face au péril", "Qui est d'une pâleur cadavérique", "Qui est incapable de prononcer un discours"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1659",
        "question": "Quel terme appartient au registre soutenu pour désigner les vêtements d'apparat ?",
        "options": ["Des atours", "Des fringues", "Des nippes"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1660",
        "question": "Que signifie le substantif « prévarication » ?",
        "options": ["Le manquement grave d'un magistrat ou fonctionnaire aux devoirs stricts de sa charge", "La rédaction précipitée d'un texte de loi", "La célébration anticipée d'une fête officielle"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1661",
        "question": "Quel est l'antonyme exact de l'adjectif « indolent » ?",
        "options": ["Énergique (ou actif, laborieux)", "Paresseux", "Apathique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1662",
        "question": "Que désigne la doctrine de « l'hédonisme » ?",
        "options": ["Un système philosophique qui fait du plaisir et de la satisfaction des sens le bien souverain de la vie", "Le refus complet de toute propriété privée", "La recherche mystique de la solitude érémitique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1663",
        "question": "Quel terme familier correspond au mot du registre courant « chaussure » ?",
        "options": ["Une godasse (ou une pompe)", "Une redingote", "Un canotier"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1664",
        "question": "Que qualifie le mot « diaphanéité » ?",
        "options": ["La propriété d'un corps qui laisse passer la lumière sans être pour autant totalement transparent", "L'extrême dureté d'un diamant de joaillerie", "L'acidité prononcée d'un agrume sauvage"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1665",
        "question": "Quel est le sens de l'adjectif « belliciste » ?",
        "options": ["Qui incite à la guerre et préconise l'usage des armes", "Qui est d'une grande beauté artistique", "Qui aime la vie à la campagne"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1666",
        "question": "Quel mot du registre familier signifie « être très fatigué » ?",
        "options": ["Être crevé (ou être vanné)", "Être requinqué", "Être fringant"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1667",
        "question": "Que désigne le terme « dilettantisme » ?",
        "options": ["L'attitude d'une personne qui pratique un art ou une science en amateur superficiel pour son simple divertissement", "L'obsession méthodique de la recherche scientifique", "Le dévouement total au bien-être d'autrui"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1668",
        "question": "Quel préfixe grec signifie « juste », « droit » ou « correct » ?",
        "options": ["Ortho- (ex: orthographe, orthodontie)", "Hétéro-", "Macro-"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1669",
        "question": "Quel est le registre de la phrase : « Je loge dans une baraque miteuse » ?",
        "options": ["Familier", "Soutenu", "Classique"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1670",
        "question": "Que signifie le mot « pusillanimité » ?",
        "options": ["Le manque d'audace, la lâcheté ou la timidité excessive devant les responsabilités", "La générosité proverbiale d'un mécène", "La force physique extraordinaire d'un athlète"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1671",
        "question": "Quel mot désigne une personne qui aime et collectionne les livres rares et précieux ?",
        "options": ["Un bibliophile", "Un philatéliste", "Un discophile"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1672",
        "question": "Que qualifie l'adjectif « fugace » ?",
        "options": ["Ce qui dure très peu de temps et disparaît rapidement comme un éclair", "Ce qui est solidement fixé dans le sol", "Ce qui dégage une odeur très forte"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1673",
        "question": "Dans le registre familier, que désigne « la frousse » ?",
        "options": ["La peur (ou la frayeur)", "La gourmandise", "La paresse matinale"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1674",
        "question": "Que signifie l'adjectif « melliflu » ?",
        "options": ["Qui est doucereux, onctueux et empreint d'une douceur affectée jusqu'à la fadeur", "Qui est violent et agressif", "Qui est d'une grande acidité chimique"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1675",
        "question": "Quel est le synonyme soutenu du verbe « mourir » ?",
        "options": ["Trépasser (ou expirer, décéder)", "Claquer", "Roupiller"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1676",
        "question": "Que désigne « l'acuité » auditive ou visuelle ?",
        "options": ["Le degré élevé de finesse et de pénétration d'une perception sensorielle", "Une surdité partielle de naissance", "L'incapacité de distinguer les couleurs"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1677",
        "question": "Quel terme familier désigne un policier ou représentant de l'ordre ?",
        "options": ["Un flic (ou un poulet)", "Un zouave", "Un garnement"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1678",
        "question": "Que signifie l'adjectif « sédentaire » ?",
        "options": ["Qui entraîne peu de déplacements physiques et reste généralement au même endroit", "Qui voyage sans cesse à travers le monde", "Qui pratique la chasse sous-marine en apnée"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1679",
        "question": "Quel mot savant désigne l'amour désintéressé pour l'humanité et le dévouement au bien-être d'autrui ?",
        "options": ["La philanthropie", "La misanthropie", "L'arrogance"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1680",
        "question": "Que qualifie l'adjectif « licencieux » en littérature classique ?",
        "options": ["Qui viole délibérément les convenances morales et fait preuve d'un dérèglement libertin", "Qui possède un diplôme universitaire de licence", "Qui fait preuve d'une modestie exemplaire"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1681",
        "question": "Dans le registre familier, que signifie « avoir du toupet » ?",
        "options": ["Faire preuve d'audace, d'effronterie ou d'un culot insolent", "Porter une perruque de comédien", "Avoir une calvitie précoce"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1682",
        "question": "Que signifie l'adjectif « indolore » ?",
        "options": ["Qui ne cause aucune douleur physique", "Qui ne dégage aucune odeur perceptible", "Qui est dépourvu de couleur vive"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1683",
        "question": "Quel mot désigne un discours bref et percutant rédigé sur une tombe pour honorer la mémoire d'un défunt ?",
        "options": ["Une épitaphe", "Un épigramme", "Une épître"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1684",
        "question": "Que signifie « morigéner » quelqu'un en registre soigné ?",
        "options": ["Le réprimander avec gravité et sévérité en lui faisant une leçon de morale", "Lui offrir des cadeaux d'une grande valeur", "Le nommer à un poste de responsabilité"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1685",
        "question": "Quel terme familier désigne un menteur ou un hâbleur vantard ?",
        "options": ["Un baratineur (ou un bonimenteur)", "Un travailleur acharné", "Un sage solitaire"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1686",
        "question": "Que qualifie l'adjectif « spartiate » appliqué à un mode de vie ?",
        "options": ["Très rigoureux, austère, frugal et sans aucun confort superflu", "Opulent, luxueux et débordant de festivités", "Totalement désorganisé et anarchique"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1687",
        "question": "Quel est le mot désignant une aversion insurmontable pour une chose ou une personne ?",
        "options": ["L'antipathie (ou la répugnance)", "La bienveillance", "La compassion"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1688",
        "question": "Que signifie « rocambolesque » lorsqu'on l'applique à une aventure ?",
        "options": ["Rempli de péripéties invraisemblables, extravagantes et extraordinaires", "Ennuyeux et dénué de tout intérêt dramatique", "Inspiré fidèlement d'archives notariales"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },

    # --- FIGURES DE STYLE & RHÉTORIQUE (31 questions: fr_1689 - fr_1719) ---
    {
        "id": "fr_1689",
        "question": "Quelle figure de style consiste à employer un nom propre comme nom commun (ex: « C'est un Harpagon » pour désigner un avare) ?",
        "options": ["L'antonomase", "La métonymie", "L'allégorie"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1690",
        "question": "Dans « Un silence éloquent », quelle figure juxtapose deux termes aux significations contradictoires ?",
        "options": ["Un oxymore", "Une hyperbole", "Une comparaison"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1691",
        "question": "Quelle figure de style consiste à peindre une scène de manière si saisissante et animée que l'auditeur a l'impression de la voir sous ses yeux ?",
        "options": ["L'hypotypose", "L'hyperbate", "L'aposiopèse"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1692",
        "question": "Dans « Mourir de honte », quelle figure utilise l'exagération absolue pour exprimer la gêne ressentie ?",
        "options": ["Une hyperbole", "Un euphémisme", "Une litote"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1693",
        "question": "Quelle figure de style consiste à exprimer la cause par la conséquence (ou inversement) ?",
        "options": ["La métalepse", "La synesthésie", "La prosopopée"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1694",
        "question": "Dans « Le train sifflait dans le lointain », quelle figure prête au train un comportement d'être vivant ?",
        "options": ["La personnification", "La métonymie", "L'oxymore"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1695",
        "question": "Quelle figure de style consiste à répéter un même mot dans plusieurs phrases consécutives pour rythmer le texte ?",
        "options": ["L'anaphore", "L'ellipse", "Le chiasme"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1696",
        "question": "Dans « La faucheuse » pour désigner la Mort, quelle figure de style est employée ?",
        "options": ["Une allégorie (ou personnification symbolique)", "Une litote", "Un zeugma"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1697",
        "question": "Quelle figure consiste à feindre d'ignorer délibérément ce que l'on est en train d'affirmer de façon indirecte ?",
        "options": ["La prétérition", "L'anacoluthe", "La tautologie"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1698",
        "question": "Dans « Il a les cheveux blancs comme neige », quelle figure utilise l'outil comparatif « comme » ?",
        "options": ["Une comparaison", "Une métaphore filée", "Une anaphore"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1699",
        "question": "Quelle figure repose sur la ressemblance sonore de deux mots de sens différents au sein d'une même phrase ?",
        "options": ["La paronomase (ex: tuiles et toiles)", "L'hyperbole", "L'antiphrase"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1700",
        "question": "Dans « Un vieillard en or, un cœur d'acier », quelle figure de style identifie directement un être à une matière noble sans mot comparatif ?",
        "options": ["La métaphore", "La métonymie", "L'antithèse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1701",
        "question": "Quelle figure consiste à coordonner deux mots n'appartenant pas au même registre sémantique ou abstrait/concret (ex: « Il ouvrit la porte et son cœur ») ?",
        "options": ["Le zeugma", "Le chiasme", "L'antithèse"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1702",
        "question": "Dans « Le calme avant la tempête », quelle figure confronte deux réalités contraires et successives ?",
        "options": ["L'antithèse", "L'oxymore", "L'antiphrase"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1703",
        "question": "Quelle figure de style consiste à répéter le même terme en inversant l'ordre syntaxique selon la structure ABBA ?",
        "options": ["Le chiasme", "L'anaphore", "L'apostrophe"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1704",
        "question": "Dans « Quel temps radieux ! » prononcé au milieu d'un déluge pluvieux torrentiel, quelle figure exprime l'ironie ?",
        "options": ["L'antiphrase", "La litote", "L'allégorie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1705",
        "question": "Quelle figure consiste à supprimer un mot facilement restituable par le contexte (ex: « Je pars à Paris, lui à Lyon ») ?",
        "options": ["L'ellipse", "L'anaphore", "L'hyperbate"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1706",
        "question": "Dans « De gros nuages lourds, sombres, menaçants, effrayants obscurcissaient le ciel », quelle figure accumule les adjectifs qualificatifs ?",
        "options": ["Une accumulation (ou énumération)", "Une litote", "Un oxymore"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1707",
        "question": "Quelle figure consiste à répéter une même consonne dans un groupe de mots poétique pour créer un effet musical ou expressif ?",
        "options": ["L'allitération", "L'assonance", "La rime"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1708",
        "question": "Dans « Un silence de mort régnait sur la plaine », quelle figure utilise l'évocation de la mort pour accentuer le calme absolu ?",
        "options": ["Une métaphore", "Une antiphrase", "Un euphémisme"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1709",
        "question": "Quelle figure de style consiste à désigner une collectivité par l'un de ses membres représentatifs ?",
        "options": ["La synecdoque particularisante", "L'allégorie", "L'antiphrase"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1710",
        "question": "Dans « Les sanglots longs des violons de l'automne » (Verlaine), quelle harmonie imitative de voyelles nasales domine ?",
        "options": ["L'assonance en [on]", "L'allitération en [r]", "L'onomatopée en [p]"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1711",
        "question": "Quelle figure atténue une idée désagréable en disant le moins pour faire entendre le plus (ex: « Ce vin n'est pas mauvais » pour dire qu'il est excellent) ?",
        "options": ["La litote", "L'hyperbole", "Le pléonasme"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1712",
        "question": "Dans « La mer en furie battait les falaises de craie », quelle figure donne des émotions humaines à un élément naturel ?",
        "options": ["La personnification", "La métonymie", "La périphrase"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1713",
        "question": "Quelle figure consiste à enchaîner plusieurs conjonctions de coordination pour souligner chaque terme avec solennité ?",
        "options": ["La polysyndète", "L'asyndète", "L'ellipse"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1714",
        "question": "Dans « Le septième art » pour désigner le cinéma, quelle figure emploie une locution imagée à la place du nom courant ?",
        "options": ["Une périphrase", "Une antiphrase", "Un oxymore"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1715",
        "question": "Quelle figure de style ordonne les éléments selon une intensité croissante ou décroissante ?",
        "options": ["La gradation", "Le zeugma", "La prosopopée"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1716",
        "question": "Dans « Boire une tasse de café », quelle figure désigne le liquide par le récipient qui le contient ?",
        "options": ["Une métonymie du contenant pour le contenu", "Une allégorie", "Un oxymore"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1717",
        "question": "Quelle figure consiste à interrompre son discours pour s'adresser à une personne présente, absente ou imaginaire ?",
        "options": ["L'apostrophe", "L'apocope", "L'asyndète"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1718",
        "question": "Dans « Il est parti vers un monde meilleur » pour dire qu'il est décédé, quelle figure adoucit la violence du décès ?",
        "options": ["Un euphémisme", "Une hyperbole", "Un zeugma"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1719",
        "question": "Quelle figure répète une même idée sous deux formes grammaticales distinctes sans réelle nécessité (ex: « Monter en haut ») ?",
        "options": ["Un pléonasme", "Une ellipse", "Une métaphore"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },

    # --- LITTÉRATURE & CULTURE LITTÉRAIRE (31 questions: fr_1720 - fr_1750) ---
    {
        "id": "fr_1720",
        "question": "Dans quelle pièce comique de Molière le personnage d'Arnolphe veut-il épouser sa jeune pupille Agnès ?",
        "options": ["L'École des femmes", "Le Misanthrope", "Les Femmes savantes"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1721",
        "question": "Quel philosophe des Lumières a rédigé « Les Rêveries du promeneur solitaire » à la fin de sa vie ?",
        "options": ["Jean-Jacques Rousseau", "Voltaire", "Montesquieu"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1722",
        "question": "Quel roman épistolaire de Montesquieu publié en 1721 critique la société française à travers le regard de deux Persans ?",
        "options": ["Les Lettres persanes", "Les Liaisons dangereuses", "La Nouvelle Héloïse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1723",
        "question": "Qui a écrit le célèbre roman autobiographique « Mémoires d'outre-tombe » au XIXe siècle ?",
        "options": ["François-René de Chateaubriand", "Benjamin Constant", "Stendhal"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1724",
        "question": "Quel poète a rassemblé ses élégies déchirantes après la mort de sa fille dans le recueil « Les Contemplations » (1856) ?",
        "options": ["Victor Hugo", "Gérard de Nerval", "Théophile Gautier"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1725",
        "question": "Dans quelle tragédie de Jean Racine les personnages Oreste, Hermione, Pyrrhus et Andromaque sont-ils déchirés par un amour à sens unique ?",
        "options": ["Andromaque", "Bérénice", "Iphigénie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1726",
        "question": "Quel auteur a écrit le roman d'anticipation dystopique « La Planète des singes » en 1963 ?",
        "options": ["Pierre Boulle", "René Barjavel", "Boris Vian"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1727",
        "question": "Quel écrivain français a composé le roman philosophique « Jacques le Fataliste et son maître » ?",
        "options": ["Denis Diderot", "Voltaire", "Marivaux"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1728",
        "question": "Dans quel roman de Gustave Flaubert trouve-t-on le personnage de Frédéric Moreau et son amour pour Madame Arnoux ?",
        "options": ["L'Éducation sentimentale", "Bouvard et Pécuchet", "Madame Bovary"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1729",
        "question": "Qui a fondé avec d'autres écrivains le mouvement littéraire de l'Oulipo (Ouvroir de Littérature Potentielle) en 1960 ?",
        "options": ["Raymond Queneau et François Le Lionnais", "André Breton et Paul Éluard", "Jean-Paul Sartre et Albert Camus"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1730",
        "question": "Quel roman de Georges Perec a la particularité formelle extraordinaire d'avoir été écrit sans la lettre « e » (lipogramme) ?",
        "options": ["La Disparition", "Les Choses", "W ou le Souvenir d'enfance"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1731",
        "question": "Quel auteur dramatique a écrit « L'Illusion comique » en 1636, une pièce louant le pouvoir du théâtre ?",
        "options": ["Pierre Corneille", "Jean Racine", "Molière"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1732",
        "question": "Qui a rédigé « L'Écume des jours », chef-d'œuvre poétique et tragique mettant en scène Colin et Chloé ?",
        "options": ["Boris Vian", "Raymond Radiguet", "Romain Gary"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1733",
        "question": "Dans quel recueil de poèmes de Paul Verlaine paru en 1869 trouve-t-on l'atmosphère des tableaux de Watteau ?",
        "options": ["Fêtes galantes", "Romances sans paroles", "Poèmes saturniens"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1734",
        "question": "Quel écrivain est le seul à avoir remporté deux fois le Prix Goncourt (la 2e fois sous le pseudonyme d'Émile Ajar) ?",
        "options": ["Romain Gary", "Patrick Modiano", "Michel Houellebecq"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1735",
        "question": "Quel mouvement poétique du XIXe siècle prônait « l'art pour l'art » et le culte de la perfection formelle sous la conduite de Théophile Gautier ?",
        "options": ["Le Parnasse", "Le Romantisme", "Le Dadaïsme"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1736",
        "question": "Quel philosophe et écrivain existentialiste a refusé le Prix Nobel de littérature en 1964 ?",
        "options": ["Jean-Paul Sartre", "Albert Camus", "Claude Simon"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1737",
        "question": "Dans quel roman d'Honoré de Balzac suit-on le destin tragique d'un avare despotique envers sa fille en province ?",
        "options": ["Eugénie Grandet", "La Peau de chagrin", "Le Cousin Pons"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1738",
        "question": "Qui a écrit la pièce « Le Jeu de l'amour et du hasard » mettant en scène des déguisements de maîtres et de valets ?",
        "options": ["Marivaux", "Beaumarchais", "Regnard"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1739",
        "question": "Quel célèbre poème d'Alphonse de Lamartine s'ouvre sur les vers : « Ô lac ! l'année à peine a fini sa carrière... » ?",
        "options": ["Le Lac", "L'Isolement", "Le Vallon"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1740",
        "question": "Qui a écrit le roman d'initiation et d'aventures « Les Trois Mousquetaires » paru en feuilleton en 1844 ?",
        "options": ["Alexandre Dumas", "Eugène Sue", "Gaston Leroux"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1741",
        "question": "Quel poète baroque ou de la Renaissance a écrit le fameux sonnet commençant par « Heureux qui, comme Ulysse, a fait un beau voyage » ?",
        "options": ["Joachim Du Bellay", "Pierre de Ronsard", "Théodore Agrippa d'Aubigné"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1742",
        "question": "Quel roman de Colette retrace les souvenirs tendres et poétiques de son enfance et de sa mère en Bourgogne ?",
        "options": ["Sido", "Chéri", "Gigi"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1743",
        "question": "Dans quel roman d'Albert Camus un fléau mortel s'abat-il sur la population confinée de la ville d'Oran ?",
        "options": ["La Peste", "L'Étranger", "L'Homme révolté"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1744",
        "question": "Quel dramaturge contemporain a écrit la pièce « Antigone » créée sous l'Occupation en 1944 ?",
        "options": ["Jean Anouilh", "Jean Cocteau", "Jean Giraudoux"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1745",
        "question": "Quel est le nom de la dernière partie monumentale du cycle romanesque « À la recherche du temps perdu » de Marcel Proust ?",
        "options": ["Le Temps retrouvé", "Albertine disparue", "La Prisonnière"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1746",
        "question": "Qui est l'auteur du chef-d'œuvre de la littérature médiévale française intitulé « Le Roman de Renart » ?",
        "options": ["Des auteurs anonymes (trouvères et clercs)", "Chrétien de Troyes", "Guillaume de Lorris"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1747",
        "question": "Dans « Candide » de Voltaire, quelle est la devise optimiste répétée sans cesse par le maître Pangloss ?",
        "options": ["« Tout est pour le mieux dans le meilleur des mondes possibles »", "« L'homme est né libre mais partout il est dans les fers »", "« Vivre sans philosopher, c'est avoir les yeux fermés »"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1748",
        "question": "Quelle romancière française a écrit « L'Amant », récit autobiographique en Indochine qui a obtenu le Prix Goncourt en 1984 ?",
        "options": ["Marguerite Duras", "Françoise Sagan", "Nathalie Sarraute"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1749",
        "question": "Dans la versification française, comment appelle-t-on le phénomène où une phrase déborde sur le vers suivant sans pause métrique ?",
        "options": ["L'enjambement", "La synérèse", "La césure"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1750",
        "question": "Quel conte fantastique d'Honoré de Balzac met en scène une peau magique qui rétrécit à chaque vœu exaucé en raccourcissant la vie de Raphaël de Valentin ?",
        "options": ["La Peau de chagrin", "Le Chef-d'œuvre inconnu", "La Recherche de l'absolu"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    }
]

def main():
    with open('questions/languages/french.json', 'r', encoding='utf-8') as f:
        data = json.load(f)

    existing_ids = {q['id'] for q in data}
    existing_texts = {q['question'].strip().lower() for q in data}

    dups = []
    for q in new_questions:
        if q['id'] in existing_ids:
            dups.append((q['id'], 'duplicate ID'))
        if q['question'].strip().lower() in existing_texts:
            dups.append((q['id'], q['question']))

    if dups:
        print(f"Found {len(dups)} duplicates:")
        for d in dups:
            print(d)
        return

    for q in new_questions:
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

    print(f"Batch 08 appended successfully! Total in french.json: {len(data)}")

if __name__ == '__main__':
    main()
