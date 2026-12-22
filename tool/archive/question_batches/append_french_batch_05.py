# -*- coding: utf-8 -*-
"""
Batch 05: Questions fr_0751 to fr_1000 (250 genuine French questions)
Brings total in french.json to exactly 1,000 questions, with exactly 125 questions per category!
Distribution:
- Compétences de communication: 34 questions (fr_0751 - fr_0784) -> Total 125
- Expressions idiomatiques & Proverbes: 33 questions (fr_0785 - fr_0817) -> Total 125
- Difficultés & Pièges de la langue: 33 questions (fr_0818 - fr_0850) -> Total 125
- Littérature & Culture littéraire: 30 questions (fr_0851 - fr_0880) -> Total 125
- Figures de style & Rhétorique: 30 questions (fr_0881 - fr_0910) -> Total 125
- Vocabulaire & Registres de langue: 30 questions (fr_0911 - fr_0940) -> Total 125
- Grammaire & Syntaxe: 30 questions (fr_0941 - fr_0970) -> Total 125
- Orthographe & Accords: 30 questions (fr_0971 - fr_1000) -> Total 125
"""

import json

new_questions = [
    # --- COMPÉTENCES DE COMMUNICATION (34 questions: fr_0751 - fr_0784) ---
    {
        "id": "fr_0751",
        "question": "En négociation commerciale, que désigne « le syndrome du vainqueur » ?",
        "options": ["Le regret éprouvé par un négociateur après avoir obtenu un accord trop facilement, pensant qu'il aurait pu demander plus", "La joie excessive célébrée en public", "La rupture immédiate du contrat"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0752",
        "question": "Quel est le bénéfice d'utiliser un langage corporel ouvert lors d'une médiation ?",
        "options": ["Inspirer la confiance et désamorcer la posture défensive des parties prenantes", "Montrer son autorité par la menace", "Éviter de parler"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0753",
        "question": "Comment appelle-t-on le fait d'écouter en prêtant attention non seulement aux mots, mais aussi aux non-dits et aux émotions ?",
        "options": ["L'écoute holistique ou globale", "La lecture rapide", "La diversion auditive"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0754",
        "question": "Quelle question est recommandée pour clarifier une demande confuse lors d'un entretien client ?",
        "options": ["« Pourriez-vous me donner un exemple concret de ce que vous souhaitez accomplir ? »", "« Pourquoi n'êtes-vous pas plus clair ? »", "« Votre demande n'a aucun sens. »"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0755",
        "question": "En communication assertive, que permet d'éviter l'expression « C'est votre avis, voici le mien » ?",
        "options": ["L'affrontement frontal destructeur tout en affirmant sa position propre", "L'accord obligatoire", "La fin prématurée du débat"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0756",
        "question": "Dans un e-mail professionnel, pourquoi est-il conseillé de placer un seul appel à l'action (Call To Action) principal ?",
        "options": ["Pour concentrer l'attention du destinataire et maximiser le taux de réponse rapide", "Pour faire plus court", "Pour économiser des mots"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0757",
        "question": "Que traduit une voix posée, avec un débit modéré et des respirations régulières lors d'une crise ?",
        "options": ["La maîtrise de soi, la sérénité et le leadership rassurant", "La panique totale", "L'indifférence cruelle"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0758",
        "question": "En rhétorique, que désigne « l'argument ad populum » à éviter dans une démonstration rigoureuse ?",
        "options": ["Le fait de prétendre qu'une proposition est vraie simplement parce que le grand nombre y croit", "Un argument fondé sur des équations mathématiques", "Une insulte personnelle"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0759",
        "question": "Quelle est la définition de « l'argument ad hominem » ?",
        "options": ["Attaquer la personne de l'adversaire plutôt que la substance logique de ses arguments", "Citer un proverbe ancien", "Utiliser une analogie médicale"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0760",
        "question": "Qu'est-ce que « l'homme de paille » (straw man) dans une controverse ?",
        "options": ["Déformer et caricaturer la thèse de l'adversaire pour pouvoir la réfuter plus facilement", "Construire un épouvantail dans un champ", "Faire voter un tiers anonyme"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0761",
        "question": "Quelle attitude favorise la résolution d'un malentendu entre deux collègues ?",
        "options": ["Organiser un échange direct en tête-à-tête plutôt que d'enchaîner des e-mails en copie générale", "Transférer les e-mails à toute l'entreprise", "Refuser de se saluer"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0762",
        "question": "Pourquoi la mise en copie de la hiérarchie (N+1) dans un e-mail de désaccord est-elle perçue comme agressive ?",
        "options": ["Parce qu'elle ressemble à une dénonciation publique et bloque la confiance interpersonnelle", "Parce que le supérieur n'a pas internet", "Parce que cela prend trop de mémoire serveur"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0763",
        "question": "Que signifie être capable d'« écoute réflexive » ?",
        "options": ["Renvoyer à son interlocuteur ses sentiments sous-jacents (ex: « Vous semblez inquiet des délais »)", "Penser à sa réponse pendant que l'autre parle", "Se regarder dans un miroir"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0764",
        "question": "Dans la gestion du temps de parole en comité de direction, que garantit la règle du « bâton de parole » ?",
        "options": ["Chaque participant s'exprime sans être interrompu lorsqu'il a la parole", "Les membres doivent rester debout", "Seul le président a le droit de parler"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0765",
        "question": "Comment désamorcer la colère d'un collaborateur qui arrive furieux à votre bureau ?",
        "options": ["Lui proposer de s'asseoir, écouter son explosion sans l'interrompre et valider son émotion avec calme", "Lui crier dessus en retour", "Appeler la sécurité immédiatement sans un mot"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0766",
        "question": "Quel principe permet d'éviter l'éparpillement d'une réunion stratégique ?",
        "options": ["Nommer un gardien du temps (timekeeper) et cadrer chaque point avec un objectif mesurable", "Laisser chacun parler aussi longtemps qu'il le désire", "Supprimer les pauses"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0767",
        "question": "Quelle formulation permet de solliciter un retour critique sincère après une présentation ?",
        "options": ["« Selon vous, quel est l'élément qui mériterait d'être clarifié ou renforcé ? »", "« N'est-ce pas que tout était parfait ? »", "« J'espère que personne n'a d'objections idioties. »"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0768",
        "question": "Dans la conduite d'un entretien d'évaluation annuel, quelle part de temps de parole le manager devrait-il laisser au collaborateur ?",
        "options": ["Au moins 60 à 70 % du temps d'échange", "Moins de 10 % du temps", "100 % en gardant un silence total"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0769",
        "question": "Qu'est-ce que « l'effet d'ancrage psychologique » lors de la fixation d'un objectif de projet ?",
        "options": ["La première estimation chiffrée avancée conditionne inconsciemment toutes les négociations suivantes", "La peur de l'eau en milieu maritime", "Le refus d'investir"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0770",
        "question": "Quel canal de communication est le plus adapté pour annoncer une décision sensible ou douloureuse à un collaborateur ?",
        "options": ["Un entretien direct en présentiel ou visioconférence personnalisée en tête-à-tête", "Un SMS bref", "Un e-mail collectif le vendredi soir"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0771",
        "question": "Pourquoi est-il néfaste de délivrer un feedback important le vendredi après 17 heures ?",
        "options": ["Parce que l'employé reste seul avec son anxiété durant tout le week-end sans possibilité d'action immédiate", "Parce que le bureau est fermé", "Parce que c'est interdit par le code civil"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0772",
        "question": "Dans une négociation de partenariat, que signifie « élargir le gâteau » (value creation) ?",
        "options": ["Identifier de nouvelles synergies et contreparties d'intérêt mutuel plutôt que de se disputer sur un seul enjeu fixe", "Commander un dessert au restaurant", "Augmenter les frais d'avocat"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0773",
        "question": "Que signifie « négocier sur les intérêts plutôt que sur les positions » selon Fisher et Ury ?",
        "options": ["Comprendre les motivations profondes et besoins réels de l'autre plutôt que de s'enfermer sur des revendications rigides", "Négocier uniquement le taux d'intérêt bancaire", "Changer de travail"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0774",
        "question": "Quelle habitude de communication évite les malentendus sur les engagements oraux ?",
        "options": ["Envoyer un bref e-mail récapitulatif immédiatement après la conversation pour formaliser l'accord", "Ne jamais rien noter", "Compter sur la mémoire de l'autre"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0775",
        "question": "En public speaking, pourquoi est-il recommandé d'inclure des silences avant une phrase-clé ?",
        "options": ["Pour créer une attente, focaliser l'attention et donner du poids au message à venir", "Pour reprendre son souffle bruyamment", "Pour vérifier son téléphone"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0776",
        "question": "Comment appelle-t-on le fait de reformuler une objection pour en faire un argument favorable (technique du judo verbal) ?",
        "options": ["Le pivot argumentatif ou retournement d'objection", "L'esquive lâche", "L'insulte feutrée"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0777",
        "question": "Quelle phrase montre l'utilisation habile du pivot face à l'objection « Vous êtes trop cher » ?",
        "options": ["« C'est précisément parce que notre solution intègre la maintenance complète que vous économiserez sur le long terme. »", "« Si vous n'avez pas d'argent, allez voir nos concurrents de basse qualité. »", "« Non, ce n'est pas vrai, nous sommes très abordables. »"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0778",
        "question": "Dans le travail d'équipe, que favorise un rituel de rétrospective régulière (ex: 'Ce qui a bien marché / ce qu'on peut améliorer') ?",
        "options": ["L'amélioration continue, la transparence et la cohésion sans recherche de coupable individuel", "L'humiliation publique des retardataires", "La perte de temps administratif"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0779",
        "question": "Pourquoi est-il contre-indiqué de couper la parole à un collègue en pleine démonstration en réunion ?",
        "options": ["Parce que cela traduit un manque d'écoute, de respect et peut susciter une hostilité immédiate", "Parce que c'est une faute de français", "Parce que le micro se coupe automatiquement"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0780",
        "question": "Quelle technique de communication permet d'obtenir des réponses complètes lors d'un entretien d'audit ?",
        "options": ["Poser des questions commençant par 'Comment' ou 'Dans quelle mesure' plutôt que par 'Est-ce que'", "Interrompre l'interviewé toutes les 10 secondes", "Menacer de sanctions immédiates"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0781",
        "question": "En communication interpersonnelle, que désigne la « fenêtre de Johari » ?",
        "options": ["Un modèle de connaissance de soi et de perception mutuelle réparti en quatre zones (publique, aveugle, cachée, inconnue)", "Une technique d'éclairage des vitrines", "Un logiciel de messagerie instantanée"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0782",
        "question": "Comment réduire la « zone aveugle » (ce que les autres voient de nous mais que nous ignorons) selon la fenêtre de Johari ?",
        "options": ["En sollicitant activement du feedback sincère auprès de ses collaborateurs", "En s'isolant dans son bureau", "En refusant toute critique"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0783",
        "question": "Que permet le partage constructif d'expériences personnelles pertinentes dans un discours de motivation ?",
        "options": ["Créer de l'authenticité, humaniser l'orateur et renforcer la résonance émotionnelle", "Parler uniquement de soi par vanité", "Allonger la présentation inutilement"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0784",
        "question": "Quelle est la définition d'un « objectif SMART » en management de projet ?",
        "options": ["Spécifique, Mesurable, Atteignable, Réaliste, Temporellement défini", "Simple, Mathématique, Autonome, Rapide, Total", "Stratégique, Majeur, Argumenté, Rentable, Tarifé"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },

    # --- EXPRESSIONS IDIOMATIQUES & PROVERBES (33 questions: fr_0785 - fr_0817) ---
    {
        "id": "fr_0785",
        "question": "Que signifie l'expression « avoir le compas dans l'œil » ?",
        "options": ["Évaluer les dimensions ou alignements avec une exactitude remarquable sans instrument", "Avoir une mauvaise vision", "Être très maladroit en dessin"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0786",
        "question": "Que signifie « avoir l'estomac dans les talons » ?",
        "options": ["Avoir une faim de loup très pressante", "Avoir mal aux jambes après la marche", "Avoir des vertiges"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0787",
        "question": "Que signifie « avoir les chevilles qui enflent » ?",
        "options": ["Devenir prétentieux, vaniteux et imbu de sa propre personne", "Avoir une entorse après le sport", "Être fatigué par la chaleur"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0788",
        "question": "Que veut dire « battre la campagne » ?",
        "options": ["Délirer, divaguer dans ses propos ou rêver éveillé", "Chasser le gibier dans les bois", "Faire une campagne électorale en zone rurale"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0789",
        "question": "Que signifie « casser sa pipe » en langage populaire ?",
        "options": ["Mourir ou décéder", "Arrêter définitivement de fumer", "Briser un objet ancien"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0790",
        "question": "Que signifie l'expression « décrocher le pompon » ?",
        "options": ["Remporter la récompense suprême ou faire le comble de la maladresse (selon le ton ironique)", "Perdre à la fête foraine", "Déchirer son vêtement"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0791",
        "question": "Que signifie « être dans les petits papiers de quelqu'un » ?",
        "options": ["Bénéficier de la faveur, de la bienveillance et de la confiance d'une personne influente", "Être poursuivi pour dettes impayées", "Travailler dans les archives"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0792",
        "question": "Que veut dire « faire la grasse matinée » ?",
        "options": ["Rester au lit bien plus tard que d'habitude le matin pour se reposer", "Prendre un petit-déjeuner copieux", "Travailler dès l'aube"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0793",
        "question": "Que signifie « mettre les points sur les i » ?",
        "options": ["S'expliquer avec une clarté totale et sans détours pour lever tout malentendu", "Apprendre à écrire l'alphabet", "Corriger la ponctuation d'un texte"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0794",
        "question": "Que signifie le proverbe « Rira bien qui rira le dernier » ?",
        "options": ["Le vainqueur véritable n'est connu qu'à l'issue finale d'une épreuve, rendant les moqueries précoces inutiles", "Il faut rire le plus longtemps possible", "Les personnes joyeuses vivent plus longtemps"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0795",
        "question": "Que signifie « se tenir à carreau » ?",
        "options": ["Être très prudent, sage et surveiller son attitude pour éviter toute remontrance", "Regarder par la vitre", "Jouer aux dés"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0796",
        "question": "Que signifie « tomber des nues » ?",
        "options": ["Être saisi d'un étonnement extrême et d'une stupeur totale devant une nouvelle inattendue", "Faire un saut en parachute", "Avoir un accident d'avion"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0797",
        "question": "Que signifie « voler de ses propres ailes » ?",
        "options": ["Devenir autonome, indépendant et subvenir soi-même à ses besoins sans assistance", "Apprendre à piloter un avion", "Courir très rapidement"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0798",
        "question": "Que veut dire « avoir un cheveu sur la langue » ?",
        "options": ["Zézayer ou avoir un défaut d'élocution prononçant 'z' pour 'j'", "Avoir avalé quelque chose d'impropre", "Parler plusieurs langues étrangères"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0799",
        "question": "Que signifie « avoir le diable au corps » ?",
        "options": ["Être d'une vivacité, d'une énergie ou d'une turbulence inépuisable", "Être possédé par un démon méchant", "Être très malade avec de la fièvre"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0800",
        "question": "Que signifie « être cousu d'or » ?",
        "options": ["Être extrêmement riche et fortuné", "Porter des vêtements de luxe brodés", "Avoir fait de mauvais investissements"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0801",
        "question": "Que veut dire l'expression « faire amende honorable » ?",
        "options": ["Reconnaître publiquement ses torts et demander pardon en réparant sa faute", "Payer une amende routière", "Faire un don financier à un musée"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0802",
        "question": "Que signifie « être au four et au moulin » ?",
        "options": ["Vouloir être simultanément à deux endroits différents ou mener deux activités incompatibles à la fois", "Être un meunier de profession", "Faire du pain à la campagne"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0803",
        "question": "Que signifie « faire feu de tout bois » ?",
        "options": ["Mettre en œuvre tous les moyens possibles sans exception pour réussir son entreprise", "Allumer un incendie de forêt", "Chauffer une cabane en hiver"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0804",
        "question": "Que signifie « jeter le manche après la cognée » ?",
        "options": ["Renoncer complètement à une entreprise par découragement devant la difficulté", "Couper du bois en forêt", "Lancer un outil par colère"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0805",
        "question": "Que signifie « laver son linge sale en famille » ?",
        "options": ["Régler les conflits et querelles intimes discrètement au sein du foyer sans en faire étalage public", "Faire la lessive ensemble le samedi", "Nettoyer des vêtements très sales"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0806",
        "question": "Que signifie le proverbe « Les murs ont des oreilles » ?",
        "options": ["Il faut être discret dans ses propos car une conversation peut être surprise par des indiscrets", "Les maisons anciennes sont mal insonorisées", "Les façades doivent être restaurées"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0807",
        "question": "Que veut dire « ne pas être tombé de la dernière pluie » ?",
        "options": ["Avoir de l'expérience, de la maturité et ne pas être facilement naïf ou crédule", "Être bien abrité sous un parapluie", "Avoir un âge très avancé"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0808",
        "question": "Que signifie « payer rubis sur l'ongle » ?",
        "options": ["Payer l'intégralité d'une somme immédiatement, au comptant et sans aucun retard", "Acheter des bijoux précieux", "Se faire manucurer les ongles"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0809",
        "question": "Que signifie « prendre le taureau par les cornes » ?",
        "options": ["Affronter une difficulté avec courage, détermination et sans hésiter", "Participer à une corrida en Espagne", "Atteler les animaux de trait"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0810",
        "question": "Que veut dire « promettre monts et merveilles » ?",
        "options": ["Faire des promesses grandioses, magnifiques mais généralement irréalisables et trompeuses", "Organiser un voyage à la montagne", "Raconter des contes féeriques"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0811",
        "question": "Que signifie « rester sur sa faim » au sens figuré ?",
        "options": ["Éprouver de la déception car une attente n'a pas été pleinement comblée", "Ne pas avoir assez mangé au restaurant", "Faire un régime strict"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0812",
        "question": "Que signifie « se faire damer le pion » ?",
        "options": ["Être devancé, battu ou surpassé par un rival inattendu", "Jouer aux dames le dimanche", "Perdre une partie d'échecs"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0813",
        "question": "Que signifie « tirer à boulets rouges sur quelqu'un » ?",
        "options": ["Attaquer avec acharnement et une violence verbale sans merci", "Tirer au canon militaire", "Allumer des feux de Bengale"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0814",
        "question": "Que veut dire « tomber dans le panneau » ?",
        "options": ["Être dupe d'un piège ou d'une ruse habilement tendue", "Heurter un panneau de signalisation routière", "Perdre son chemin en ville"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0815",
        "question": "Que signifie « vendre la mèche » ?",
        "options": ["Trahir un secret ou dévoiler un complot avant son exécution", "Vendre des bougies au marché", "Couper ses cheveux"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0816",
        "question": "Que signifie le proverbe « Tout vient à point à qui sait attendre » ?",
        "options": ["La patience et la persévérance finissent toujours par porter leurs fruits", "La nourriture est meilleure quand elle est bien cuite", "Il faut arriver en retard aux réunions"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0817",
        "question": "Que signifie « avoir le masque » lors d'un deuil ou d'un choc ?",
        "options": ["Avoir les traits du visage figés par la tristesse, la fatigue ou la consternation", "Porter un déguisement de carnaval", "Cacher son identité"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },

    # --- DIFFICULTÉS & PIÈGES DE LA LANGUE (33 questions: fr_0818 - fr_0850) ---
    {
        "id": "fr_0818",
        "question": "Quelle est la différence entre « anoblir » et « ennoblir » ?",
        "options": ["Anoblir signifie élever au rang de noble par titre; ennoblir signifie élever moralement, rendre noble de cœur ou d'esprit", "Anoblir rend généreux; ennoblir donne un titre royal", "Ce sont des variantes du même mot"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0819",
        "question": "Choisissez le mot adéquat : « Le roi Louis XIV a _____ cette famille d'armateurs en 1680. »",
        "options": ["anobli", "ennobli", "noble"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0820",
        "question": "Choisissez la formule exacte : « L'exercice du dévouement et de l'art _____ l'âme humaine. »",
        "options": ["ennoblit", "anoblit", "ennobli"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0821",
        "question": "Quelle est la nuance entre « dépecer » et « dépecer » versus « démembrer » ?",
        "options": ["Dépecer consiste à couper un animal en pièces; démembrer consiste à séparer les membres ou disloquer un État / ensemble politique", "Dépecer s'applique uniquement aux traités; démembrer au gibier", "Ce sont des termes sans rapport"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0822",
        "question": "Quelle est la différence entre « agonir » et « agoniser » ?",
        "options": ["Agonir d'injures signifie accabler de reproches violents; agoniser signifie lutter contre la mort", "Agoniser est une insulte; agonir est médical", "Il n'y a aucune différence d'usage"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0823",
        "question": "Quelle est la différence entre « oppresseur » et « opprimé » ?",
        "options": ["L'oppresseur est le tyran qui persécute; l'opprimé est la victime qui subit la tyrannie", "L'oppresseur est la victime; l'opprimé est le maître", "Les deux mots sont synonymes"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0824",
        "question": "Quelle est la nuance entre « réquisitionner » et « acquérir » ?",
        "options": ["Réquisitionner est une mesure d'autorité contraignante d'utilité publique; acquérir est une transaction d'achat consensuelle", "Réquisitionner est toujours gratuit et privé", "Il n'y a aucune différence juridique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0825",
        "question": "Quelle est la différence entre « perpétrer » et « perpétuer » ?",
        "options": ["Perpétrer c'est commettre un crime; perpétuer c'est faire durer une tradition", "Perpétrer c'est faire durer; perpétuer c'est attaquer", "Les deux s'emploient pour les crimes"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0826",
        "question": "Quelle est l'erreur dans « Il s'est fait opérer de l'appendicite » ?",
        "options": ["L'appendicite est l'inflammation; on se fait opérer de l'appendice (l'organe)", "L'auxiliaire devrait être avoir", "Le verbe opérer ne prend pas de complément"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0827",
        "question": "Quelle est la différence entre « décrépi » et « décrépit » ?",
        "options": ["Décrépi qualifie une façade sans crépi; décrépit qualifie une personne dégradée par l'âge", "Décrépi est pour les personnes; décrépit pour les murs", "Les deux s'écrivent avec un t final"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0828",
        "question": "Quelle est la nuance entre « somptueux » et « somptuaire » ?",
        "options": ["Somptueux qualifie la richesse et le luxe d'une fête; somptuaire concerne les lois relatives aux dépenses", "Somptueux est pour les vêtements bon marché", "Ce sont deux adverbes de quantité"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0829",
        "question": "Quelle est la différence entre « prééminence » et « proéminence » ?",
        "options": ["La prééminence est la supériorité absolue de rang ou d'autorité; la proéminence est un relief physique qui dépasse", "La prééminence est une bosse sur le front; la proéminence est un titre royal", "Ce sont des mots sans distinction"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0830",
        "question": "Choisissez le mot adéquat : « Le premier ministre jouit d'une _____ protocolaire incontestable. »",
        "options": ["prééminence", "proéminence", "promesse"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0831",
        "question": "Choisissez le mot adéquat : « La roche formait une _____ rocheuse au-dessus du gouffre. »",
        "options": ["proéminence", "prééminence", "prévoyance"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0832",
        "question": "Quelle est la différence entre « amoral » et « immoral » ?",
        "options": ["Amoral qualifie qui est indifférent ou étranger à la morale; immoral qualifie qui viole délibérément les principes moraux", "Amoral qualifie un saint; immoral qualifie un animal", "Ce sont des termes rigoureusement identiques"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0833",
        "question": "Quelle est la nuance entre « compréhensif » et « compréhensible » ?",
        "options": ["Compréhensif est une personne bienveillante; compréhensible est une phrase claire qu'on peut saisir", "Compréhensif est un livre; compréhensible est un juge", "Les deux s'emploient indifféremment"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0834",
        "question": "Quelle est la différence entre « émerger » et « immerger » ?",
        "options": ["Émerger c'est sortir de l'eau; immerger c'est plonger sous l'eau", "Émerger c'est couler; immerger c'est nager", "Ce sont deux termes sans antonymie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0835",
        "question": "Quel genre a le mot « tentacule » ?",
        "options": ["Masculin (un tentacule géant)", "Féminin (une tentacule)", "Variable"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0836",
        "question": "Quel genre a le mot « antipode » ?",
        "options": ["Masculin (aux antipodes)", "Féminin (une antipode)", "Neutre"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0837",
        "question": "Quel genre a le mot « obélisque » ?",
        "options": ["Masculin (un obélisque égyptien)", "Féminin (une obélisque)", "Les deux au choix"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0838",
        "question": "Quel genre a le mot « acmé » (le point culminant d'une maladie ou d'une carrière) ?",
        "options": ["Féminin (une acmé, l'acmé atteinte)", "Masculin (un acmé)", "Toujours pluriel"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0839",
        "question": "Quel genre a le mot « épitaphe » ?",
        "options": ["Féminin (une épitaphe gravée sur la tombe)", "Masculin (un épitaphe)", "Neutre"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0840",
        "question": "Quel genre a le mot « anagramme » ?",
        "options": ["Féminin (une anagramme ingénieuse)", "Masculin (un anagramme)", "Variable"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0841",
        "question": "Quel genre a le mot « hémisphère » ?",
        "options": ["Masculin (l'hémisphère nord)", "Féminin (une hémisphère)", "Pluriel uniquement"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0842",
        "question": "Quelle est la différence entre « agonir » et « agoniser » dans l'usage quotidien ?",
        "options": ["Agonir d'injures est transitif direct avec complément de personne; agoniser est intransitif au seuil de la mort", "Agonir n'existe pas en français", "Agoniser s'applique aux métaux"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0843",
        "question": "Quelle est la nuance entre « vénéneux » et « venimeux » ?",
        "options": ["Vénéneux pour ce qui s'ingère (végétaux, champignons); venimeux pour ce qui pique ou mord (serpent, scorpion)", "Venimeux pour les plantes; vénéneux pour les animaux", "Les deux qualifient le venin du serpent"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0844",
        "question": "Quelle est la différence entre « voir » et « voire » avec un 'e' final ?",
        "options": ["'Voir' est le verbe de la vue; 'voire' est un adverbe signifiant 'et même' (voire même est un pléonasme)", "Voir est un adverbe; voire est un nom de lieu", "C'est une variante orthographique selon la région"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0845",
        "question": "Pourquoi la formule « voire même » est-elle critiquée comme un pléonasme ?",
        "options": ["Parce que 'voire' signifie déjà exactement 'et même' par étymologie (latin vere)", "Parce que voire est un verbe", "Parce que c'est une faute d'accentuation"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0846",
        "question": "Quelle est la différence entre « différend » avec un d et « différent » avec un t ?",
        "options": ["Différend avec un 'd' est un litige ou désaccord; différent avec un 't' est un adjectif signifiant non identique", "Différend est un verbe; différent est un adverbe", "Ils ont la même nature grammaticale"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0847",
        "question": "Choisissez la bonne graphie : « Les deux associés ont réglé leur _____ à l'amiable. »",
        "options": ["différend", "différent", "différant"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0848",
        "question": "Quelle est la différence entre « fond » et « fonds » avec un s ?",
        "options": ["Le fond est la partie la plus basse ou profonde; le fonds avec un s est un capital financier ou bien foncier (fonds de commerce)", "Le fond est financier; le fonds est marin", "Ce sont des mots sans distinction de sens"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0849",
        "question": "Choisissez la graphie exacte : « L'investisseur a placé son argent dans un _____ commun de placement. »",
        "options": ["fonds", "fond", "fonts"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0850",
        "question": "Que désignent « les fonts baptismaux » avec un t et un s ?",
        "options": ["La cuve de pierre où l'on administre le sacrement du baptême dans l'église", "Les sources de rivières", "Les capitaux de l'évêché"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },

    # --- LITTÉRATURE & CULTURE LITTÉRAIRE (30 questions: fr_0851 - fr_0880) ---
    {
        "id": "fr_0851",
        "question": "Quel écrivain a écrit le célèbre roman libertin « Les Liaisons dangereuses » mettant en scène Valmont et Merteuil ?",
        "options": ["Pierre Choderlos de Laclos", "Marquis de Sade", "Diderot"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0852",
        "question": "Qui a écrit la pièce comique et féroce « Ubu Roi » (1896) créant la 'pataphysique ?",
        "options": ["Alfred Jarry", "Guillaume Apollinaire", "Tristan Tzara"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0853",
        "question": "Quel poète a écrit « Les Chants de Maldoror » sous le pseudonyme du comte de Lautréamont ?",
        "options": ["Isidore Ducasse", "Arthur Rimbaud", "Charles Baudelaire"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0854",
        "question": "Quel auteur surréaliste a écrit le roman d'amour halluciné « Nadja » (1928) ?",
        "options": ["André Breton", "Louis Aragon", "Robert Desnos"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0855",
        "question": "Quel poète a écrit les recueils « Capitale de la douleur » et « L'Amour la poésie » ?",
        "options": ["Paul Éluard", "André Breton", "René Char"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0856",
        "question": "Qui a écrit le célèbre poème de la Résistance intitulé « Liberté » (1942) ?",
        "options": ["Paul Éluard", "Louis Aragon", "Jean Cassou"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0857",
        "question": "Quel poète engagé a écrit « Les Yeux d'Elsa » dédié à sa compagne Elsa Triolet ?",
        "options": ["Louis Aragon", "Paul Éluard", "Francis Ponge"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0858",
        "question": "Qui est l'auteur du recueil poétique « Le Parti pris des choses » (1942) observant des objets du quotidien (le cageot, l'huître) ?",
        "options": ["Francis Ponge", "René Char", "Henri Michaux"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0859",
        "question": "Quel poète et résistant français a écrit « Feuillets d'Hypnos » (1946) ?",
        "options": ["René Char", "Paul Valéry", "Saint-John Perse"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0860",
        "question": "Quel poète et diplomate français a reçu le Prix Nobel de littérature en 1960 sous le nom de Saint-John Perse ?",
        "options": ["Alexis Leger", "Paul Claudel", "Jean Cocteau"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0861",
        "question": "Quel dramaturge a écrit « Le Soulier de satin » et « L'Annonce faite à Marie » ?",
        "options": ["Paul Claudel", "Jean Giraudoux", "Jean Anouilh"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0862",
        "question": "Qui a écrit la tragédie moderne « Antigone » créée sous l'Occupation en 1944 ?",
        "options": ["Jean Anouilh", "Jean-Paul Sartre", "Albert Camus"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0863",
        "question": "Quel auteur a réécrit les mythes antiques dans « La guerre de Troie n'aura pas lieu » et « Électre » ?",
        "options": ["Jean Giraudoux", "Jean Cocteau", "Jean Anouilh"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0864",
        "question": "Quel artiste aux multiples talents (poète, peintre, cinéaste) a réalisé le film « La Belle et la Bête » (1946) ?",
        "options": ["Jean Cocteau", "Boris Vian", "Jacques Prévert"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0865",
        "question": "Qui a écrit le recueil de poèmes immensément populaire « Paroles » (1946) ?",
        "options": ["Jacques Prévert", "Raymond Queneau", "Robert Desnos"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0866",
        "question": "Qui a écrit « La Condition humaine » (1933), roman situé lors de l'insurrection de Shanghai, récompensé par le Goncourt ?",
        "options": ["André Malraux", "André Gide", "Albert Camus"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0867",
        "question": "Quel auteur a reçu le Prix Nobel de littérature en 1947 et a écrit « Les Faux-Monnayeurs » et « L'Immoraliste » ?",
        "options": ["André Gide", "François Mauriac", "Roger Martin du Gard"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0868",
        "question": "Qui a écrit la saga familiale monumentale « Les Thibault » en huit volumes, recevant le Prix Nobel en 1937 ?",
        "options": ["Roger Martin du Gard", "Romain Rolland", "Georges Duhamel"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0869",
        "question": "Quel écrivain pacifiste a reçu le Prix Nobel de littérature en 1915 pour son roman-fleuve « Jean-Christophe » ?",
        "options": ["Romain Rolland", "Anatole France", "Henri Barbusse"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0870",
        "question": "Quel roman poignant d'Henri Barbusse a remporté le Prix Goncourt en 1916 en décrivant l'enfer des tranchées ?",
        "options": ["Le Feu", "Les Croix de bois", "Voyage au bout de la nuit"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0871",
        "question": "Qui a écrit « Les Croix de bois » (1919), grand témoignage littéraire sur la Première Guerre mondiale ?",
        "options": ["Roland Dorgelès", "Henri Barbusse", "Maurice Genevoix"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0872",
        "question": "Quel académicien et grand témoin de 14-18 a écrit « Ceux de 14 » avant d'entrer au Panthéon en 2020 ?",
        "options": ["Maurice Genevoix", "Roland Dorgelès", "Jean Giono"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0873",
        "question": "Qui a écrit la nouvelle poétique « L'Homme qui plantait des arbres » et le roman « Regain » ?",
        "options": ["Jean Giono", "Marcel Pagnol", "Alphonse Daudet"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0874",
        "question": "Quel écrivain provençal a écrit le diptyque romanesque « L'Eau des collines » (« Jean de Florette » et « Manon des sources ») ?",
        "options": ["Marcel Pagnol", "Jean Giono", "Henri Bosco"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0875",
        "question": "Qui a écrit les savoureuses mémoires d'enfance « La Gloire de mon père » et « Le Château de ma mère » ?",
        "options": ["Marcel Pagnol", "Jules Renard", "Alphonse Daudet"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0876",
        "question": "Quel auteur a écrit « Poil de Carotte » (1894), dépeignant la souffrance d'un enfant mal-aimé ?",
        "options": ["Jules Renard", "Hector Malot", "Alphonse Daudet"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0877",
        "question": "Qui est l'auteur du célèbre roman d'aventures pour la jeunesse « Sans famille » (1878) mettant en scène le petit Rémi ?",
        "options": ["Hector Malot", "Comtesse de Ségur", "Jules Renard"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0878",
        "question": "Qui a écrit « Les Malheurs de Sophie » (1858) ?",
        "options": ["La Comtesse de Ségur", "George Sand", "Madame de La Fayette"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0879",
        "question": "Quel écrivain a écrit le célèbre roman autobiographique « L'Amant » (1984), couronné par le Prix Goncourt ?",
        "options": ["Marguerite Duras", "Nathalie Sarraute", "Françoise Sagan"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0880",
        "question": "Qui a écrit le roman phénoménal « Bonjour tristesse » en 1954 à l'âge de dix-huit ans ?",
        "options": ["Françoise Sagan", "Marguerite Duras", "Simone de Beauvoir"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },

    # --- FIGURES DE STYLE & RHÉTORIQUE (30 questions: fr_0881 - fr_0910) ---
    {
        "id": "fr_0881",
        "question": "Quelle figure consiste à feindre d'hésiter entre plusieurs expressions ou termes (ex: « Que dis-je ? ») ?",
        "options": ["L'aporie (ou dubitation)", "L'hyperbole", "L'anaphore"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0882",
        "question": "Quelle figure consiste à énoncer une proposition suivie immédiatement d'une explication justifiant pourquoi elle est vraie ?",
        "options": ["L'étiologie", "L'anacoluthe", "La litote"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0883",
        "question": "Quelle figure consiste à commencer plusieurs propositions consécutives par la même consonne initiale ?",
        "options": ["L'allitération", "L'assonance", "La synesthésie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0884",
        "question": "Dans « Un grand destin commence, un grand destin s'achève » (Corneille), quelle figure de répétition structure le vers ?",
        "options": ["L'anaphore et le parallélisme", "Le chiasme croisé", "La litote"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0885",
        "question": "Quelle figure consiste à employer un mot abstrait au pluriel pour désigner ses manifestations concrètes (ex: « les beautés du paysage ») ?",
        "options": ["La pluralisation métonymique", "L'oxymore", "L'anacoluthe"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0886",
        "question": "Quelle figure consiste à remplacer un nom propre de lieu ou d'objet par une périphrase très connue (ex: « Le Roi-Soleil » pour Louis XIV) ?",
        "options": ["L'antonomase de nom propre", "La litote", "L'hypallage"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0887",
        "question": "Quelle figure consiste à remplacer un nom commun par un nom propre (ex: « C'est un Crésus » pour un homme immensément riche) ?",
        "options": ["L'antonomase", "La synecdoque", "Le zeugma"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0888",
        "question": "Comment appelle-t-on la figure qui consiste à prêter la parole à la patrie, aux lois ou à une allégorie (ex: Prosopopée des Lois dans Criton) ?",
        "options": ["La prosopopée", "L'apostrophe", "La prétérition"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0889",
        "question": "Quelle figure consiste à utiliser des termes doux pour décrire une cruauté sans adoucir la réalité (ironie grinçante) ?",
        "options": ["L'antiphrase ironique", "L'euphémisme classique", "Le pléonasme"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0890",
        "question": "Dans Candide de Voltaire : « Rien n'était si beau, si leste, si brillant, si bien ordonné que les deux armées », quelle figure est à l'œuvre ?",
        "options": ["L'antiphrase satirique dénonçant l'horreur de la guerre", "La sincère admiration héroïque", "L'allégorie de la paix"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0891",
        "question": "Quelle figure consiste à répéter la même voyelle nasale dans un poème (ex: [ɑ̃] dans « sanglots blancs ») ?",
        "options": ["L'assonance", "L'allitération", "Le distique"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0892",
        "question": "Quelle figure consiste à accumuler les détails de façon à créer un désordre délibéré ou un vertige ?",
        "options": ["Le foisonnement ou accumulation chaotique", "Le chiasme strict", "L'ellipse minimaliste"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0893",
        "question": "Quelle figure de pensée affirme que deux propositions apparemment inconciliables sont toutes deux vraies à des niveaux différents ?",
        "options": ["Le paradoxe fécond", "Le sophisme faux", "La tautologie vide"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0894",
        "question": "Dans « Des trains sifflent de temps à autre et des chiens aboient », quelle figure de construction syntaxique coordonne les deux sujets ?",
        "options": ["Le parallélisme de propositions coordonnées", "Le chiasme inversé", "L'anacoluthe"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0895",
        "question": "Quelle figure consiste à répéter un mot en fin de vers consécutifs ?",
        "options": ["L'épiphore", "L'anaphore", "L'assonance"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0896",
        "question": "Quelle figure consiste à combiner anaphore (début identique) et épiphore (fin identique) dans une strophe ?",
        "options": ["La symploque", "Le chiasme", "Le zeugma"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0897",
        "question": "Comment appelle-t-on le procédé consistant à insérer une question oratoire au milieu d'un récit pour dramatiser l'action ?",
        "options": ["L'interrogation rhétorique expressive", "La rupture syntaxique", "La litote"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0898",
        "question": "Dans « Le vent hurlait dans les branches nues », quelle figure prête à la nature une voix terrifiante ?",
        "options": ["La personnification", "La litote", "La métonymie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0899",
        "question": "Quelle figure consiste à coordonner deux adjectifs incompatibles pour caractériser une même entité (ex: « une douce violence ») ?",
        "options": ["L'oxymore", "L'hyperbole", "L'anaphore"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0900",
        "question": "Dans « C'est un génie ! » pour désigner quelqu'un qui a fait une faute grossière, quelle figure ironique est employée ?",
        "options": ["L'antiphrase", "L'euphémisme", "L'oxymore"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0901",
        "question": "Quelle figure consiste à employer un mot dans un sens hyperbolique tellement fort qu'il est compris immédiatement comme une métaphore ?",
        "options": ["La catachrèse (ex: 'les ailes d'un moulin', 'le pied de la table')", "L'oxymore", "L'anacoluthe"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0902",
        "question": "Quelle figure consiste à désigner une chose par une métaphore devenue si courante qu'elle n'a pas d'autre nom propre dans la langue ?",
        "options": ["La catachrèse", "La litote", "L'assonance"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0903",
        "question": "Comment appelle-t-on l'emploi de « la plume » pour désigner « l'écrivain » ?",
        "options": ["Une métonymie de l'instrument pour l'agent", "Une synecdoque de matière", "Un oxymore"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0904",
        "question": "Comment appelle-t-on l'emploi de « l'épée » pour désigner « les soldats » ?",
        "options": ["Une métonymie de l'arme pour les combattants", "Une métaphore filée", "Une litote"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0905",
        "question": "Dans « Cette obscure clarté qui tombe des étoiles » (Le Cid), quelle figure d'association est devenue universellement célèbre ?",
        "options": ["L'oxymore", "L'anaphore", "Le chiasme"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0906",
        "question": "Quelle figure consiste à atténuer la cruauté de la perte par la formule « Il dort de son dernier sommeil » ?",
        "options": ["L'euphémisme poétique", "L'oxymore", "L'hyperbole"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0907",
        "question": "Quelle figure consiste à juxtaposer deux éléments comparés sans utiliser le mot 'comme' (ex: « L'homme est un roseau pensant ») ?",
        "options": ["La métaphore", "La comparaison", "L'allégorie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0908",
        "question": "Quel auteur classique a écrit la pensée célèbre « L'homme n'est qu'un roseau, le plus faible de la nature ; mais c'est un roseau pensant » ?",
        "options": ["Blaise Pascal", "René Descartes", "Montaigne"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0909",
        "question": "Dans le vers « Et la mer et l'amour ont l'amer pour partage » (Pierre de Marbeuf), quelle figure sonore et sémantique joue sur mer/amer ?",
        "options": ["L'antanaclase / paronomase poétique", "L'hyperbole", "L'anacoluthe"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0910",
        "question": "Quelle figure consiste à déplacer un adjectif de son substantif logique vers un autre (ex: « Il fumait une pipe pensive ») ?",
        "options": ["L'hypallage", "Le zeugme", "La prétérition"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },

    # --- VOCABULAIRE & REGISTRES DE LANGUE (30 questions: fr_0911 - fr_0940) ---
    {
        "id": "fr_0911",
        "question": "Que signifie le mot soutenu « acmé » ?",
        "options": ["Le point culminant, le sommet ou la plus haute intensité d'un phénomène", "La base la plus profonde", "Une maladie infectieuse"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0912",
        "question": "Que qualifie l'adjectif « apollinien » par opposition à « dionysiaque » ?",
        "options": ["Caractérisé par l'ordre, l'harmonie, la mesure et la clarté sereine", "Chaotique, violent et enivré", "Sombre et ténébreux"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0913",
        "question": "Que signifie « dionysiaque » ?",
        "options": ["Caractérisé par l'ivresse passionnée, l'élan vital tumultueux et l'extase des sens", "Calme et rationnel", "Froid et calculateur"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0914",
        "question": "Que qualifie l'adjectif « cauteleux » ?",
        "options": ["Qui agit avec une prudence rusée, sournoise et méfiante", "Courageux et intrépide", "Généreux et spontané"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0915",
        "question": "Que signifie le nom « concussion » en droit pénal financier ?",
        "options": ["La perception illégale par un fonctionnaire de taxes ou sommes qu'il sait indues", "Une blessure à la tête", "Un accident de train"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0916",
        "question": "Que signifie l'adjectif « débonnaire » ?",
        "options": ["D'une bonté extrême, bienveillant jusqu'à une faiblesse indulgente", "Méchant et sadique", "Très riche"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0917",
        "question": "Que désigne une « élégie » en poésie classique ?",
        "options": ["Un poème lyrique exprimant une plainte douloureuse, un deuil ou la nostalgie d'un amour perdu", "Un chant guerrier triomphal", "Une fable satirique"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0918",
        "question": "Que signifie l'adjectif « fielleux » au sens figuré ?",
        "options": ["Plein de rancœur amère, de méchanceté et de venin dans les propos", "Doux et mielleux", "Très joyeux"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0919",
        "question": "Que qualifie l'adjectif « hiératique » ?",
        "options": ["Qui est empreint d'une gravité solennelle et figée conforme aux rites sacrés", "Très agité et comique", "Fait à la main"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0920",
        "question": "Que signifie « impavide » ?",
        "options": ["Qui ne manifeste aucune peur; imperturbable devant le danger", "Terrifié et tremblant", "Lâche et hésitant"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0921",
        "question": "Que désigne le terme « inanité » ?",
        "options": ["Le caractère de ce qui est vain, vide, stérile et sans valeur réelle", "La faim extrême", "La colère vive"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0922",
        "question": "Que qualifie l'adjectif « madré » ?",
        "options": ["Fin, rusé, roué et difficile à tromper (ex: un vieux paysan madré)", "Fou et écervelé", "D'une grande douceur"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0923",
        "question": "Que signifie l'adjectif « nymphéas » dans le vocabulaire pictural de Monet ?",
        "options": ["Des nénuphars d'eau douce aux grandes fleurs flottantes", "Des créatures féeriques des bois", "Des reflets de soleil couchant"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0924",
        "question": "Que qualifie l'adjectif « orectique » en philosophie ?",
        "options": ["Qui concerne le désir, l'appétit ou la volonté d'agir", "Qui concerne la vue", "Qui concerne la mémoire"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0925",
        "question": "Que désigne la « propédeutique » dans l'enseignement universitaire ?",
        "options": ["L'ensemble des cours préparatoires ou d'initiation nécessaires pour aborder des études approfondies", "La remise solennelle des diplômes", "Le conseil de discipline"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0926",
        "question": "Que signifie « rodomontade » ?",
        "options": ["Fanfaronnade prétentieuse, bravade vaine et propos vantards d'un faux brave", "Un morceau de musique militaire", "Une dispute conjugale"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0927",
        "question": "Que signifie l'adjectif « spécieux » ?",
        "options": ["Qui a une belle apparence de vérité et de rigueur mais qui est au fond trompeur et sans valeur", "Spécial et rare", "Particulièrement bienveillant"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0928",
        "question": "Que désigne le mot « tartuffe » dans le langage commun ?",
        "options": ["Un hypocrite qui affiche une fausse dévotion religieuse ou morale pour tromper autrui", "Un plat cuisiné aux pommes de terre", "Un homme courageux"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0929",
        "question": "Que qualifie l'adjectif « vétilleux » ?",
        "options": ["Qui s'attache minutieusement à des détails insignifiants; méticuleux à l'excès", "Qui prend de gros risques", "Rapide et négligent"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0930",
        "question": "Que désigne une « palinodie » ?",
        "options": ["La rétractation publique et désavouement complet de ce qu'on avait soutenu auparavant", "Une chanson d'amour médiévale", "Une pièce de monnaie grecque"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0931",
        "question": "Que signifie « moribond » ?",
        "options": ["Qui est sur le point de mourir; agonisant ou en déclin fatal", "Plein de santé et d'énergie", "Triste sans raison"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0932",
        "question": "Quel mot du registre familier est synonyme du mot courant « ami » ?",
        "options": ["Un pote / un poteau", "Un collègue", "Un rival"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0933",
        "question": "Quel mot du registre soutenu correspond au verbe familier « piger » (comprendre) ?",
        "options": ["Saisir / concevoir / appréhender", "Dormir", "Manger"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0934",
        "question": "Que signifie l'adjectif « rubicond » ?",
        "options": ["Qui a le visage rouge et vermeil, souvent par santé vigoureuse ou excès de boisson", "Pâle comme un linge", "D'une grande minceur"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0935",
        "question": "Que qualifie l'adjectif « famélique » ?",
        "options": ["Amaigri et creusé par la faim et le manque de nourriture", "Très bien nourri", "Paresseux"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0936",
        "question": "Que signifie le nom « marasme » dans le domaine psychologique ?",
        "options": ["Un état d'abattement profond, de découragement et de grande lassitude morale", "Une joie éclatante", "Une surprise soudaine"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0937",
        "question": "Que désigne un « thuriféraire » au sens figuré ?",
        "options": ["Un flatteur excessif et enthousiaste qui encense une personnalité influente", "Un gardien de musée", "Un magistrat instructeur"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0938",
        "question": "Que qualifie l'adjectif « diaphanéité » ?",
        "options": ["Le caractère de ce qui laisse passer la lumière à travers soi presque sans la déformer", "L'opacité absolue de la pierre", "La rugosité d'un mur"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0939",
        "question": "Que signifie « déliquescence » ?",
        "options": ["L'état de ce qui se décompose, se détériore et perd toute cohésion morale ou matérielle", "La solidité inébranlable", "La beauté éblouissante"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0940",
        "question": "Que qualifie l'adjectif « vernaculaire » ?",
        "options": ["Qui est propre au pays ou à la communauté locale (la langue vernaculaire)", "Qui vient d'un continent étranger", "Rédigé en latin savant"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },

    # --- GRAMMAIRE & SYNTAXE (30 questions: fr_0941 - fr_0970) ---
    {
        "id": "fr_0941",
        "question": "Dans « Nous les avons _____ partir », quel est l'accord du participe passé « vu » ?",
        "options": ["vus (accord avec le COD 'les' qui accomplit l'action de partir)", "vu (invariable)", "vue"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0942",
        "question": "Dans « Les scènes que nous avons _____ jouer par ces acteurs », quel est l'accord de « vu » ?",
        "options": ["vu (invariable car 'les scènes' subissent l'action d'être jouées)", "vues", "vus"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0943",
        "question": "Quelle est la forme verbale correcte : « Bien qu'il _____ de son mieux, il a échoué » ?",
        "options": ["fasse (subjonctif après 'bien que')", "fait", "fera"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0944",
        "question": "Quelle est la forme correcte : « Sans qu'il y _____ d'objection formulée » ?",
        "options": ["ait (subjonctif après 'sans que')", "a", "avait"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0945",
        "question": "Dans « Les deux cents euros que cet ouvrage a _____ (valoir) », comment s'accorde « valu » ?",
        "options": ["valu (invariable pour les verbes de prix et valeur au sens propre)", "valus", "valus"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0946",
        "question": "Dans « Les félicitations que son exploit lui a _____ (valoir) », quel est l'accord de « valoir » figuré transitif ?",
        "options": ["values (accord avec 'Les félicitations' COD placé avant)", "valu", "valus"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0947",
        "question": "Dans « Il a vécu quatre-vingts ans », quelle est la fonction de « quatre-vingts ans » ?",
        "options": ["Complément circonstanciel de durée (le verbe vivre étant ici intransitif)", "Complément d'objet direct", "Attribut du sujet"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0948",
        "question": "Par conséquent, dans « Les années qu'il a _____ heureux », comment s'accorde « vécu » intransitif ?",
        "options": ["vécu (invariable car 'les années' est complément de durée)", "vécues", "vécus"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0949",
        "question": "En revanche, dans « Les épreuves dramatiques qu'il a _____ (vivre transitif direct) », comment s'accorde-t-il ?",
        "options": ["vécues (accord avec 'Les épreuves' COD placé avant)", "vécu", "vécus"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0950",
        "question": "Quelle phrase montre l'accord de l'adjectif qualificatif avec deux noms de genres différents ?",
        "options": ["Un homme et une femme prudents (le masculin pluriel l'emporte selon la règle classique)", "Un homme et une femme prudentes", "Un homme et une femme prudent"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0951",
        "question": "Quelle phrase illustre la règle de l'accord de proximité préconisée par certains grammairiens anciens ?",
        "options": ["Un courage et une audace extraordinaire (accord avec le nom le plus proche 'audace')", "Un courage et une audace extraordinaires", "Les deux principes ont existé dans l'histoire de la langue."],
        "answer": 2,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0952",
        "question": "Dans « C'est nous qui _____ rédigé ce rapport », comment se conjugue l'auxiliaire avoir ?",
        "options": ["avons", "a", "ont"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0953",
        "question": "Dans « C'est toi qui _____ raison », quelle est la forme correcte du verbe avoir ?",
        "options": ["as", "a", "avez"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0954",
        "question": "Quelle est la forme du verbe « valoir » au subjonctif présent à la 3e personne du singulier ?",
        "options": ["Qu'il vaille", "Qu'il vale", "Qu'il valisse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0955",
        "question": "Quelle est la forme du verbe « prévaloir » au subjonctif présent à la 3e personne du singulier ?",
        "options": ["Qu'il prévale (attention : régulier, contrairement à valoir qui fait 'vaille')", "Qu'il prévaille", "Qu'il prévalisse"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0956",
        "question": "Quelle est la forme du verbe « asseoir » au futur simple à la 1re personne du singulier ?",
        "options": ["J'assiérai ou J'assoirai (les deux formes sont admises)", "J'asseoirai uniquement", "J'assérai"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0957",
        "question": "Quelle est la forme correcte de l'impératif présent du verbe « cueillir » à la 2e personne du singulier ?",
        "options": ["Cueille (pas de 's' à la 2e personne du singulier pour les verbes en -er ou se conjuguant comme eux)", "Cueilles", "Cueillis"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0958",
        "question": "Quelle est la forme correcte de l'impératif du verbe « ouvrir » à la 2e personne du singulier ?",
        "options": ["Ouvre", "Ouvres", "Ouvris"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0959",
        "question": "Dans « Ouvre la porte et rentres-y », pourquoi ajoute-t-on un 's' à 'rentres-y' ?",
        "options": ["Pour la liaison euphonique devant le pronom 'y'", "Parce que c'est une faute courante", "Parce que rentre devient pluriel"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0960",
        "question": "Dans « Vas-y », quelle est la justification du 's' final de « vas » ?",
        "options": ["Un 's' euphonique pour éviter le hiatus désagréable /va-i/", "La marque du pluriel", "Une forme de subjonctif"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0961",
        "question": "Quelle phrase montre l'inversion du sujet après un adverbe de liaison en tête de phrase ?",
        "options": ["Peut-être viendra-t-il demain.", "Peut-être il viendra demain.", "Il viendra peut-être demain."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0962",
        "question": "Quelle phrase montre l'inversion obligatoire après « à peine » en début de proposition ?",
        "options": ["À peine fut-il entré que le téléphone sonna.", "À peine il fut entré que le téléphone sonna.", "À peine était il entré que sonna le téléphone."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0963",
        "question": "Dans « La maison dont le toit s'est effondré », quelle est la fonction du pronom relatif « dont » ?",
        "options": ["Complément du nom 'toit' (le toit de la maison)", "Complément d'objet direct", "Sujet du verbe s'est effondré"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0964",
        "question": "Quel pronom relatif convient dans : « L'arbre à l'ombre _____ nous nous reposions » ?",
        "options": ["duquel", "dont", "auquel"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0965",
        "question": "Pourquoi dit-on « à l'ombre duquel » et non « à l'ombre dont » ?",
        "options": ["Parce que 'dont' ne peut pas être précédé d'une préposition composée (comme 'à l'ombre de')", "Parce que arbre est masculin", "C'est une règle d'accentuation"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0966",
        "question": "Dans « C'est à vous que je parle », quelle est la fonction du tour présentatif « C'est... que » ?",
        "options": ["Mettre en relief (emphase) le complément d'objet indirect 'à vous'", "Poser une question indirecte", "Exprimer le doute"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0967",
        "question": "Dans « Marcher vite fatigue les enfants », quelle est la classe grammaticale de « vite » ?",
        "options": ["Adverbe de manière modifiant le verbe marcher", "Adjectif qualificatif", "Nom commun"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0968",
        "question": "Dans « Ces fleurs sentent bon », quelle est la fonction de « bon » employé comme adverbe invariable ?",
        "options": ["Adverbe modifiant le verbe d'odeur 'sentent' (invariable)", "Adjectif qualificatif épithète", "Attribut du sujet accordé"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0969",
        "question": "Dans « Ces livres coûtent cher », pourquoi « cher » reste-t-il invariable ?",
        "options": ["Parce qu'il est employé adverbialement avec le verbe coûter", "Parce que livres est masculin", "C'est une faute d'orthographe"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0970",
        "question": "Quelle est la forme correcte au subjonctif imparfait du verbe « aimer » à la 3e personne du singulier ?",
        "options": ["Qu'il aimât (avec accent circonflexe)", "Qu'il aimat", "Qu'il aimait"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },

    # --- ORTHOGRAPHE & ACCORDS (30 questions: fr_0971 - fr_1000) ---
    {
        "id": "fr_0971",
        "question": "Quelle est l'orthographe correcte du mot désignant la science du calcul des nombres ?",
        "options": ["Arithmétique", "Aritmétique", "Arithméthique"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0972",
        "question": "Comment s'orthographie le mot désignant une substance minérale qui étincelle ?",
        "options": ["Phosphorescence", "Phosphorecence", "Phosforescence"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0973",
        "question": "Quelle est la bonne orthographe de l'adverbe formé sur l'adjectif « véhément » ?",
        "options": ["Véhémentement", "Véhémement", "Véhémanment"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0974",
        "question": "Quelle est l'orthographe correcte de l'adverbe formé sur « impuni » ?",
        "options": ["Impunément (avec accent aigu sur le e)", "Impuniment", "Impunement"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0975",
        "question": "Quelle est l'orthographe correcte de l'adverbe dérivé de « assidu » ?",
        "options": ["Assidûment (avec accent circonflexe sur le u dans l'orthographe classique)", "Assidument", "Assidusement"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0976",
        "question": "Quel est le pluriel du mot « carnaval » ?",
        "options": ["Carnavals", "Carnavaux", "Carnavales"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0977",
        "question": "Quel est le pluriel du mot « festival » ?",
        "options": ["Festivals", "Festivaux", "Festivales"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0978",
        "question": "Quel est le pluriel du mot « récital » ?",
        "options": ["Récitals", "Récitaux", "Récitales"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0979",
        "question": "Quel est le pluriel du mot « vitrail » ?",
        "options": ["Vitraux", "Vitrails", "Vitrailles"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0980",
        "question": "Quel est le pluriel du mot « soupirail » ?",
        "options": ["Soupiraux", "Soupirails", "Soupirailles"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0981",
        "question": "Quelle phrase est correctement orthographiée avec l'homophone « ce / se » ?",
        "options": ["Il se demande ce qui se passe.", "Il ce demande se qui se passe.", "Il se demande se qui ce passe."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0982",
        "question": "Quelle phrase utilise correctement « c'est » et « s'est » ?",
        "options": ["C'est alors qu'il s'est levé pour parler.", "S'est alors qu'il c'est levé pour parler.", "C'est alors qu'il c'est levé pour parler."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0983",
        "question": "Quelle phrase utilise correctement « quel / quelle / qu'elle » ?",
        "options": ["Quelle surprise de voir qu'elle est déjà arrivée !", "Quel surprise de voir quelle est déjà arrivée !", "Qu'elle surprise de voir quelle est déjà arrivée !"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0984",
        "question": "Quelle est l'orthographe correcte du mot désignant un engagement financier officiel ?",
        "options": ["Cautionnement", "Cautionement", "Causionnement"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0985",
        "question": "Quelle est la graphie correcte du mot désignant le lieu où l'on entrepose les armes ?",
        "options": ["Arsenal", "Arcenal", "Arssenal"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0986",
        "question": "Quel est le pluriel régulier de « arsenal » ?",
        "options": ["Arsenaux", "Arsenals", "Arsenales"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0987",
        "question": "Quelle est l'orthographe correcte du mot désignant un instrument de musique à cordes frappées ?",
        "options": ["Clavecin", "Clavesin", "Clavessin"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0988",
        "question": "Comment s'orthographie le mot désignant une personne qui monte clandestinement à bord d'un navire ?",
        "options": ["Passager clandestin", "Passagé clandestin", "Passager-clandestin"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0989",
        "question": "Quelle est la bonne orthographe du mot désignant une étoffe soyeuse et brillante ?",
        "options": ["Satin", "Sattin", "Satain"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0990",
        "question": "Comment s'écrit le mot désignant une petite ouverture ronde ou carrée ?",
        "options": ["Orifice", "Oriffice", "Oryfice"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0991",
        "question": "Quel est le féminin de l'adjectif « caduc » ?",
        "options": ["Caduque", "Caduce", "Caduquette"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0992",
        "question": "Quel est le féminin de l'adjectif « public » ?",
        "options": ["Publique", "Publice", "Publicque"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0993",
        "question": "Quel est le féminin de l'adjectif « grec » ?",
        "options": ["Grecque", "Grèque", "Grece"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0994",
        "question": "Quel est le féminin de l'adjectif « laïc » ?",
        "options": ["Laïque (ou laïque dès le masculin selon les rectifications)", "Laïce", "Laïcale"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0995",
        "question": "Quel est le féminin de « frais » ?",
        "options": ["Fraîche", "Fraiche", "Fraîcheur"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0996",
        "question": "Quel est le féminin de « tiers » ?",
        "options": ["Tierce", "Tiersse", "Tierche"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0997",
        "question": "Quelle est l'orthographe correcte du mot désignant un combat entre deux personnes réglé par des lois d'honneur ?",
        "options": ["Duel", "Duelle", "Duelleux"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0998",
        "question": "Comment s'écrit le mot désignant une personne qui habite une île ?",
        "options": ["Insulaire", "Inssulaire", "Ynsulaire"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0999",
        "question": "Quelle est la graphie exacte de ce mot d'origine latine désignant le fait de donner de faux espoirs ?",
        "options": ["Illusion", "Ilusion", "Illuzion"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1000",
        "question": "Quelle est la bonne orthographe du mot désignant une action héroïque d'éclat remarquable ?",
        "options": ["Prouesse", "Prouèce", "Prouaisse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    }
]

def main():
    with open('questions/languages/french.json', 'r', encoding='utf-8') as f:
        data = json.load(f)

    existing_ids = {q['id'] for q in data}
    for q in new_questions:
        assert q['id'] not in existing_ids, f"Duplicate ID {q['id']}"
        assert len(q['options']) == 3, f"Question {q['id']} does not have 3 options"
        assert 0 <= q['answer'] <= 2, f"Question {q['id']} answer out of range"
        assert q['difficulty'] in ['easy', 'medium', 'hard', 'expert'], f"Invalid difficulty in {q['id']}"

    data.extend(new_questions)

    with open('questions/languages/french.json', 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=2)

    print(f"Batch 05 appended successfully! Total in french.json: {len(data)}")

if __name__ == '__main__':
    main()
