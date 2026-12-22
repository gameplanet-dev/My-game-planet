# -*- coding: utf-8 -*-
"""
Batch 03: Questions fr_0301 to fr_0500 (200 genuine French questions)
Distribution:
- Expressions idiomatiques & Proverbes: 35 questions (fr_0301 - fr_0335)
- Difficultés & Pièges de la langue: 35 questions (fr_0336 - fr_0370)
- Littérature & Culture littéraire: 25 questions (fr_0371 - fr_0395)
- Figures de style & Rhétorique: 25 questions (fr_0396 - fr_0420)
- Vocabulaire & Registres de langue: 25 questions (fr_0421 - fr_0445)
- Grammaire & Syntaxe: 20 questions (fr_0446 - fr_0465)
- Orthographe & Accords: 20 questions (fr_0466 - fr_0485)
- Compétences de communication: 15 questions (fr_0486 - fr_0500)
"""

import json

new_questions = [
    # --- EXPRESSIONS IDIOMATIQUES & PROVERBES (35 questions: fr_0301 - fr_0335) ---
    {
        "id": "fr_0301",
        "question": "Que signifie l'expression « avoir le cœur sur la main » ?",
        "options": ["Être d'une générosité et d'une bonté exemplaires", "Avoir une maladie cardiaque", "Être très maladroit"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0302",
        "question": "Que signifie « avoir un poil dans la main » ?",
        "options": ["Être extrêmement paresseux et rechigner à l'effort", "Avoir des mains très velues", "Être habile de ses doigts"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0303",
        "question": "Que veut dire l'expression « coûter les yeux de la tête » ?",
        "options": ["Être excessivement cher", "Provoquer une vive douleur", "Être offert gracieusement"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0304",
        "question": "Que signifie « casser les pieds à quelqu'un » ?",
        "options": ["Ennuyer, importuner ou agacer profondément quelqu'un", "Faire trébucher quelqu'un", "Danser énergiquement"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0305",
        "question": "Que signifie l'expression « mettre les pieds dans le plat » ?",
        "options": ["Aborder maladroitement un sujet délicat ou tabou sans ménagement", "Renverser son assiette à table", "Refuser un plat cuisiné"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0306",
        "question": "Que signifie « raconter des salades » ?",
        "options": ["Dire des mensonges ou des balivernes pour tromper", "Préparer un repas végétarien", "Cultiver un potager"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0307",
        "question": "Que veut dire « se jeter dans la gueule du loup » ?",
        "options": ["S'exposer témérairement et de plein gré à un grand danger", "Chasser en forêt", "Avoir très faim"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0308",
        "question": "Que signifie le proverbe « L'habit ne fait pas le moine » ?",
        "options": ["Il ne faut pas juger les gens sur leur apparence extérieure", "Les vêtements religieux sont de mauvaise qualité", "Chacun doit porter son propre uniforme"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0309",
        "question": "Que signifie « être fleur bleue » ?",
        "options": ["Être sentimental, naïf et romantique", "Aimer le jardinage", "Avoir froid en hiver"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0310",
        "question": "Que veut dire « monter sur ses grands chevaux » ?",
        "options": ["S'emporter violemment et prendre de grands airs avec arrogance", "Faire de l'équitation en compétition", "Partir en voyage lointain"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0311",
        "question": "Que signifie « faire la pluie et le beau temps » ?",
        "options": ["Avoir une autorité souveraine et exercer une influence totale sur un groupe", "Présenter le bulletin météorologique", "Changer constamment d'avis"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0312",
        "question": "Que signifie l'expression « dormir sur ses deux oreilles » ?",
        "options": ["Dormir en toute tranquillité, sans aucune inquiétude", "Avoir un sommeil très agité", "Avoir les oreilles bouchées"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0313",
        "question": "Que signifie « avoir le beurre et l'argent du beurre » ?",
        "options": ["Vouloir tous les avantages d'une situation sans en assumer les inconvénients", "Être un excellent marchand laitier", "Faire des économies substantielles"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0314",
        "question": "Que signifie « broyer du noir » ?",
        "options": ["Être mélancolique, triste et avoir des pensées sombres", "Moudre des grains de café", "Peindre un tableau abstrait"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0315",
        "question": "Que veut dire l'expression « jeter l'éponge » ?",
        "options": ["Abandonner un combat ou renoncer définitivement à une entreprise", "Faire le ménage dans la cuisine", "Laver son linge sale"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0316",
        "question": "Que signifie « tirer les marrons du feu » ?",
        "options": ["Tirer profit des risques pris par un tiers ou agir à son avantage", "Brûler son repas au four", "Ramasser des châtaignes en automne"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0317",
        "question": "Que signifie le proverbe « Qui sème le vent récolte la tempête » ?",
        "options": ["Celui qui engendre des désordres en subit des conséquences bien pires", "Les marins doivent surveiller la météo", "L'agriculture dépend des saisons"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0318",
        "question": "Que signifie « être au pied du mur » ?",
        "options": ["Être contraint d'agir ou de prendre une décision sans pouvoir reculer", "Faire des travaux de maçonnerie", "Se reposer à l'ombre"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0319",
        "question": "Que veut dire « se mettre sur son trente-et-un » ?",
        "options": ["S'habiller de façon particulièrement élégante et soignée", "Fêter la fin de l'année", "Jouer aux cartes avec des amis"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0320",
        "question": "Que signifie l'expression « reprendre du poil de la bête » ?",
        "options": ["Reprendre des forces ou du courage après une maladie ou un échec", "Caresser un animal sauvage", "Adopter un deuxième chien"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0321",
        "question": "Que signifie « avoir un coup de foudre » ?",
        "options": ["Éprouver une passion amoureuse subite et irrésistible", "Être électrocuté par l'orage", "Avoir une violente colère"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0322",
        "question": "Que signifie « être comme un poisson dans l'eau » ?",
        "options": ["Se sentir parfaitement à son aise dans un environnement donné", "Être un nageur olympique", "Avoir très soif"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0323",
        "question": "Que veut dire l'expression « faire chou blanc » ?",
        "options": ["Subir un échec complet ou ne rien trouver lors d'une recherche", "Cuisiner des légumes d'hiver", "Avoir le teint pâle"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0324",
        "question": "Que signifie « avoir une faim de loup » ?",
        "options": ["Avoir un appétit féroce et urgent", "Aimer la viande rouge", "Être assoiffé"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0325",
        "question": "Que signifie « se tenir à carreau » ?",
        "options": ["Être prudent, discret et surveiller sa conduite pour éviter les ennuis", "Jouer au jeu de cartes", "Regarder par la fenêtre"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0326",
        "question": "Que signifie l'expression « mettre la charrue avant les bœufs » ?",
        "options": ["Commencer par ce qui devrait être fait à la fin; agir avec précipitation et désordre", "Atteler correctement les animaux à la ferme", "Refuser d'utiliser des outils modernes"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0327",
        "question": "Que veut dire « avoir le compas dans l'œil » ?",
        "options": ["Mesurer ou évaluer les dimensions avec une extrême précision sans instrument", "Avoir un œil de verre", "Être incapable d'aligner deux objets"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0328",
        "question": "Que signifie le proverbe « Chat échaudé craint l'eau froide » ?",
        "options": ["Une personne qui a souffert d'une épreuve redoute même les apparences de danger", "Les félins détestent tous se baigner", "L'eau chaude est dangereuse pour les animaux"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0329",
        "question": "Que signifie « avoir le cafard » ?",
        "options": ["Être déprimé, triste et démoralisé", "Avoir une maison infestée d'insectes", "Être malade de l'estomac"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0330",
        "question": "Que signifie « faire d'une mouche un éléphant » ?",
        "options": ["Exagérer démesurément l'importance d'un petit incident insignifiant", "Réussir un exploit biologique", "Avoir des hallucinations"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0331",
        "question": "Que signifie « être dans de beaux draps » ?",
        "options": ["Être dans une situation très embarrassante, critique ou fâcheuse", "Dormir dans un hôtel luxueux", "Avoir fait une bonne affaire financière"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0332",
        "question": "Que veut dire « payer en monnaie de singe » ?",
        "options": ["Escroquer son créancier en le payant de fausses promesses ou de grimaces", "Payer avec des coquillages anciens", "Donner un pourboire généreux"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0333",
        "question": "Que signifie le proverbe « Les petits ruisseaux font les grandes rivières » ?",
        "options": ["L'accumulation de petites économies ou efforts réguliers produit de grands résultats", "La pluie provoque des inondations", "Les rivières polluées viennent des ruisseaux"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0334",
        "question": "Que signifie « mettre de l'eau dans son vin » ?",
        "options": ["Modérer ses exigences, adoucir ses prétentions et faire des concessions", "Gâcher un grand cru viticole", "Boire moins d'alcool pour sa santé"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0335",
        "question": "Que signifie « ne pas être sorti de l'auberge » ?",
        "options": ["Être loin d'avoir surmonté toutes les difficultés d'une affaire", "Être retenu prisonnier dans un hôtel", "Avoir un grand appétit"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },

    # --- DIFFICULTÉS & PIÈGES DE LA LANGUE (35 questions: fr_0336 - fr_0370) ---
    {
        "id": "fr_0336",
        "question": "Quelle est la différence entre « décréditer » et « discréditer » ?",
        "options": ["Discréditer ruine la réputation ou la confiance; décréditer retire le crédit financier ou moral", "Discréditer est un terme bancaire; décréditer concerne la presse", "Ils ont exactement le même champ d'application"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0337",
        "question": "Quelle est la nuance entre « décerner » et « discerner » ?",
        "options": ["Décerner signifie attribuer officiellement (un prix); discerner signifie distinguer nettement", "Décerner signifie hésiter; discerner signifie punir", "Ce sont deux homonymes parfaits"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0338",
        "question": "Choisissez le terme correct : « Le jury lui a _____ la médaille d'honneur. »",
        "options": ["décerné", "discerné", "désarmé"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0339",
        "question": "Quelle est la différence entre « effraction » et « infraction » ?",
        "options": ["L'effraction est le bris d'un système de clôture pour pénétrer; l'infraction est la violation d'une loi", "L'effraction est un excès de vitesse; l'infraction est un cambriolage", "Il n'y a aucune différence pénale"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0340",
        "question": "Choisissez le mot adéquat : « Il a été condamné pour vol avec _____ . »",
        "options": ["effraction", "infraction", "affraction"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0341",
        "question": "Quelle est la différence entre « inculper » et « inculquer » ?",
        "options": ["Inculper signifie accuser officiellement en justice; inculquer signifie faire entrer durablement dans l'esprit", "Inculper concerne l'éducation des enfants; inculquer est un terme de tribunal", "Les deux mots s'emploient pour accuser"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0342",
        "question": "Choisissez la bonne formule : « Ses parents lui ont _____ des valeurs de probité et de travail. »",
        "options": ["inculqué", "inculpé", "inclus"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0343",
        "question": "Quelle est la différence entre « perpétrer » et « perpétuer » ?",
        "options": ["Perpétrer signifie commettre un acte répréhensible (un crime); perpétuer signifie faire durer indéfiniment", "Perpétrer signifie chanter; perpétuer signifie détruire", "Ce sont des synonymes de conserver"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0344",
        "question": "Choisissez le mot exact : « Les terroristes ont _____ un attentat odieux. »",
        "options": ["perpétré", "perpétué", "pénétré"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0345",
        "question": "Quelle est la différence entre « prolonger » et « proroger » ?",
        "options": ["Prolonger s'applique au temps ou à l'espace physique; proroger est juridique et repousse une échéance légale", "Prolonger est réservé aux juges; proroger s'applique aux routes", "Proroger signifie annuler définitivement"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0346",
        "question": "Choisissez le terme juridique rigoureux : « L'Assemblée a voté pour _____ l'état d'urgence de six mois. »",
        "options": ["proroger", "prolonger", "proscrire"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0347",
        "question": "Quelle est la différence entre « somptueux » et « somptuaire » ?",
        "options": ["Somptueux signifie magnifique et luxueux; somptuaire concerne les dépenses et lois restreignant le luxe", "Somptueux est un habit pauvre; somptuaire est royal", "Il s'agit d'une simple variante orthographique"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0348",
        "question": "Quelle est la différence entre « oppresser » et « opprimer » ?",
        "options": ["Oppresser est une gêne physique ou respiratoire / angoisse; opprimer est une domination tyrannique et injuste", "Oppresser signifie gouverner démocratiquement; opprimer signifie respirer profondément", "Ils ont la même valeur sémantique en médecine"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0349",
        "question": "Choisissez la bonne graphie : « L'atmosphère lourde et orageuse m'_____ la poitrine. »",
        "options": ["oppresse", "opprime", "opprobre"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0350",
        "question": "Quelle est la différence entre « cession » et « session » ?",
        "options": ["Une cession est l'abandon d'un bien ou droit à autrui; une session est la période de réunion d'une assemblée", "Une cession est un cours scolaire; une session est une vente immobilière", "Ce sont des mots sans rapport étymologique mais homophones"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0351",
        "question": "Choisissez la bonne formule : « Le Parlement a ouvert sa _____ ordinaire d'automne. »",
        "options": ["session", "cession", "scission"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0352",
        "question": "Qu'est-ce qu'une « scission » dans un parti politique ?",
        "options": ["Une division ou rupture interne séparant le groupe en deux factions", "Une réunion ordinaire de travail", "Une vente de locaux"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0353",
        "question": "Quelle est la différence entre « affabulation » et « fabulation » ?",
        "options": ["L'affabulation est la trame morale ou agencement d'un récit / déformation mythomane; la fabulation est l'imagination spontanée de récits", "L'affabulation est une vérité historique démontrée", "Il s'agit du même mot sans distinction"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0354",
        "question": "Quelle est la différence entre « exaucer » et « exhausser » ?",
        "options": ["Exaucer signifie satisfaire une prière ou un vœu; exhausser signifie élever en hauteur un mur ou plancher", "Exaucer élève un bâtiment; exhausser écoute un fidèle", "Ils ont la même signification religieuse"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0355",
        "question": "Choisissez la graphie adéquate : « Les maçons ont décidé d'_____ le toit de deux mètres. »",
        "options": ["exhausser", "exaucer", "exaspérer"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0356",
        "question": "Quelle est la différence entre « dénudé » et « dénué » ?",
        "options": ["Dénudé signifie mis à nu physiquement; dénué signifie totalement dépourvu ou privé de quelque chose d'abstrait", "Dénué s'applique aux fils électriques; dénudé s'applique aux arguments", "Ce sont des paronymes sans différence d'usage"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0357",
        "question": "Choisissez la bonne expression : « Ce discours était totalement _____ de bon sens. »",
        "options": ["dénué", "dénudé", "dévêtu"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0358",
        "question": "Quelle est la différence entre « partiel » et « impartial » ?",
        "options": ["Partiel signifie incomplet (une partie seulement); impartial signifie équitable, neutre et sans préjugé", "Partiel signifie neutre; impartial signifie injuste", "Ce sont des antonymes stricts dans tous les contextes"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0359",
        "question": "Quel est l'antonyme exact de « partial » (qui prend parti injustement) ?",
        "options": ["Impartial (juste et objectif)", "Partiel (incomplet)", "Total"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0360",
        "question": "Pourquoi l'expression « un faux prétexte » est-elle un pléonasme ?",
        "options": ["Parce qu'un prétexte est par définition une raison simulée et fausse pour masquer le vrai motif", "Parce que prétexte est un nom féminin", "Parce que c'est une faute de syntaxe"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0361",
        "question": "Quelle est l'erreur dans la phrase « Il s'est avéré faux » ?",
        "options": ["S'avérer signifie déjà 'se révéler vrai' (latin verus), on doit dire 'il s'est révélé faux'", "Le participe passé manque d'accord", "L'auxiliaire devrait être avoir"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0362",
        "question": "Quelle est la différence entre « opprobre » et « oppresseur » ?",
        "options": ["L'opprobre est la honte publique ou le déshonneur extrême; l'oppresseur est un tyran qui persécute", "L'opprobre est un dirigeant juste; l'oppresseur est un citoyen", "Les deux désignent des fonctionnaires d'État"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0363",
        "question": "Quelle est la nuance entre « décrépi » et « décrépit » ?",
        "options": ["Décrépi qualifie un mur dont le crépi s'écaille; décrépit qualifie un être ou objet affaibli par la vieillesse", "Décrépi s'applique aux vieillards; décrépit s'applique aux façades", "Ce sont deux écritures du même mot sans nuance"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0364",
        "question": "Choisissez la bonne graphie : « Ce vieillard usé par les ans marchait d'un pas _____ . »",
        "options": ["décrépit", "décrépi", "décrépite"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0365",
        "question": "Quelle est la différence entre « émerger » et « immerger » ?",
        "options": ["Émerger signifie sortir de l'eau ou apparaître; immerger signifie plonger totalement sous l'eau", "Émerger signifie couler; immerger signifie flotter", "Ce sont des verbes sans rapport avec les liquides"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0366",
        "question": "Quelle tournure est correcte selon l'Académie : « débuter la réunion » ou « commencer la réunion » ?",
        "options": ["Commencer la réunion (le verbe débuter est intransitif : on débute dans un métier)", "Débuter la réunion", "Débuter sur la réunion"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0367",
        "question": "Quelle est la différence entre « effilé » et « affilé » ?",
        "options": ["Effilé signifie mince et allongé; affilé signifie tranchant et aiguisé (une lame)", "Effilé est tranchant; affilé est gros", "Ce sont deux synonymes parfaits"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0368",
        "question": "Choisissez le mot adéquat : « Le chirurgien maniait un scalpel soigneusement _____ . »",
        "options": ["affilé", "effilé", "défilé"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0369",
        "question": "Pourquoi dit-on « pallier les difficultés » et non « pallier aux difficultés » ?",
        "options": ["Parce que le verbe pallier est un verbe transitif direct qui se construit sans préposition", "Parce que difficultés est au pluriel", "C'est une règle de prononciation euphonique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0370",
        "question": "Quelle est la formulation soignée : « aller chez le médecin » ou « aller au médecin » ?",
        "options": ["Aller chez le médecin (la préposition 'chez' s'utilise pour les personnes)", "Aller au médecin", "Aller par le médecin"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },

    # --- LITTÉRATURE & CULTURE LITTÉRAIRE (25 questions: fr_0371 - fr_0395) ---
    {
        "id": "fr_0371",
        "question": "Quel poète français a écrit le célèbre poème « Demain, dès l'aube... » en hommage à sa fille Léopoldine ?",
        "options": ["Victor Hugo", "Alphonse de Lamartine", "Alfred de Musset"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0372",
        "question": "Quel auteur romantique a composé le poème élégiaque « Le Lac » contenant « Ô temps ! suspends ton vol » ?",
        "options": ["Alphonse de Lamartine", "Gérard de Nerval", "Alfred de Vigny"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0373",
        "question": "Qui a écrit « Lorenzaccio », chef-d'œuvre du drame romantique historique ?",
        "options": ["Alfred de Musset", "Victor Hugo", "Alexandre Dumas"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0374",
        "question": "Quel poète a écrit « Les Illuminations » et « Une saison en enfer » avant d'abandonner définitivement la poésie ?",
        "options": ["Arthur Rimbaud", "Paul Verlaine", "Stéphane Mallarmé"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0375",
        "question": "Qui est l'auteur du recueil poétique « Alcools » (1913) comprenant « Le Pont Mirabeau » sans aucune ponctuation ?",
        "options": ["Guillaume Apollinaire", "Paul Valéry", "Blaise Cendrars"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0376",
        "question": "Quel écrivain français du vingtième siècle a refusé le Prix Nobel de littérature en 1964 ?",
        "options": ["Jean-Paul Sartre", "Albert Camus", "André Malraux"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0377",
        "question": "Quel dramaturge classique a écrit « Le Cid », qui déclencha la célèbre « querelle du Cid » en 1637 ?",
        "options": ["Pierre Corneille", "Jean Racine", "Molière"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0378",
        "question": "Dans « Le Cid » de Corneille, qui Rodrigue doit-il affronter en duel pour venger l'honneur de son père ?",
        "options": ["Le comte de Gormas (le père de Chimène)", "Le roi de Castille", "Don Sanche"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0379",
        "question": "Qui a écrit les célèbres contes de fées en prose « Cendrillon », « Le Chat botté » et « Barbe Bleue » ?",
        "options": ["Charles Perrault", "Jean de La Fontaine", "Les frères Grimm"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0380",
        "question": "À qui Jean de La Fontaine a-t-il dédié son premier recueil de Fables en 1668 ?",
        "options": ["Au Dauphin de France (fils de Louis XIV)", "À Louis XIV lui-même", "À Nicolas Fouquet"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0381",
        "question": "Quel fabuliste grec antique a été la principale source d'inspiration de Jean de La Fontaine ?",
        "options": ["Ésope", "Homère", "Hésiode"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0382",
        "question": "Quel roman d'Albert Camus relate l'épidémie qui frappe la ville algérienne d'Oran coupée du monde ?",
        "options": ["La Peste", "L'Étranger", "L'Exil et le Royaume"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0383",
        "question": "Qui est l'auteur du roman d'initiation et de réalisme poétique « Le Grand Meaulnes » (1913) ?",
        "options": ["Alain-Fournier", "Marcel Pagnol", "Colette"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0384",
        "question": "Quel auteur a écrit la trilogie théâtrale marseillaise « Marius », « Fanny » et « César » ?",
        "options": ["Marcel Pagnol", "Jean Giono", "Alphonse Daudet"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0385",
        "question": "Qui a écrit les « Lettres de mon moulin » en 1869 ?",
        "options": ["Alphonse Daudet", "Guy de Maupassant", "Émile Zola"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0386",
        "question": "Quel auteur réaliste et naturaliste a écrit la célèbre nouvelle « Boule de Suif » (1880) ?",
        "options": ["Guy de Maupassant", "Gustave Flaubert", "Émile Zola"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0387",
        "question": "Quel roman d'Émile Zola dépeint la terrible grève des mineurs de fond dans le nord de la France ?",
        "options": ["Germinal", "L'Assommoir", "La Terre"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0388",
        "question": "Quel célèbre article d'Émile Zola, paru dans L'Aurore en 1898, défendait le capitaine Dreyfus ?",
        "options": ["J'Accuse... !", "Pour la Vérité", "Lettre à la France"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0389",
        "question": "Qui a écrit le roman d'aventures maritimes « Vingt Mille Lieues sous les mers » et « De la Terre à la Lune » ?",
        "options": ["Jules Verne", "H. G. Wells", "Alexandre Dumas"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0390",
        "question": "Quel est le nom du capitaine commandant le sous-marin Nautilus dans l'œuvre de Jules Verne ?",
        "options": ["Le capitaine Nemo", "Le capitaine Achab", "Le capitaine Haddock"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0391",
        "question": "Qui a écrit le chef-d'œuvre de la littérature classique « La Princesse de Clèves » (1678) ?",
        "options": ["Madame de La Fayette", "Madame de Sévigné", "Mademoiselle de Scudéry"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0392",
        "question": "Quelle épistolière du dix-septième siècle est célèbre pour ses lettres passionnées adressées à sa fille ?",
        "options": ["Madame de Sévigné", "Madame de La Fayette", "Madame de Maintenon"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0393",
        "question": "Qui a écrit « Voyage au bout de la nuit » (1932), révolutionnant la syntaxe littéraire par l'usage du parlé populaire ?",
        "options": ["Louis-Ferdinand Céline", "André Malraux", "Raymond Queneau"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0394",
        "question": "Qui a écrit « Exercices de style » (1947), racontant la même anecdote 99 fois de façons différentes ?",
        "options": ["Raymond Queneau", "Georges Perec", "Boris Vian"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0395",
        "question": "Quel auteur oulipien a écrit le roman « La Disparition » (1969) sans jamais utiliser la lettre 'e' (lipogramme) ?",
        "options": ["Georges Perec", "Raymond Queneau", "Italo Calvino"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Littérature & Culture littéraire"
    },

    # --- FIGURES DE STYLE & RHÉTORIQUE (25 questions: fr_0396 - fr_0420) ---
    {
        "id": "fr_0396",
        "question": "Dans le vers « Mon verre s'est brisé comme un éclat de rire » (Apollinaire), quelle figure est employée ?",
        "options": ["Une comparaison poétique", "Une métaphore sans outil", "Une litote"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0397",
        "question": "Quelle figure consiste à attribuer des comportements humains à un animal ou une force de la nature ?",
        "options": ["La personnification", "La métonymie", "L'euphémisme"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0398",
        "question": "Dans « Paris a froid, Paris a faim » (Paul Éluard), quelle figure est employée en désignant les habitants par la ville ?",
        "options": ["La métonymie", "L'oxymore", "L'antiphrase"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0399",
        "question": "Quelle figure consiste à rapprocher des contraires pour souligner une contradiction sans les juxtaposer immédiatement ?",
        "options": ["L'antithèse", "L'oxymore", "Le pléonasme"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0400",
        "question": "Quelle figure consiste à juxtaposer deux mots de sens opposés au sein d'un même groupe nominal (ex: « le soleil noir ») ?",
        "options": ["L'oxymore", "L'antithèse", "La litote"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0401",
        "question": "Dans « Ce n'est pas bête du tout ! » pour dire « C'est très intelligent », quelle figure est à l'œuvre ?",
        "options": ["La litote", "L'euphémisme", "L'hyperbole"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0402",
        "question": "Quelle figure remplace un mot direct par une périphrase atténuante pour ménager la sensibilité (ex: « les non-voyants » pour les aveugles) ?",
        "options": ["L'euphémisme", "La litote", "L'oxymore"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0403",
        "question": "Quelle figure de style est à l'œuvre dans : « Les sanglots longs des violons de l'automne » (Verlaine) ?",
        "options": ["La métaphore personnifiante et l'assonance en [ɔ̃]", "L'anacoluthe", "La litote"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0404",
        "question": "Dans « Un silence assourdissant », quelle figure associe deux termes contradictoires ?",
        "options": ["L'oxymore", "L'hyperbole", "L'allégorie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0405",
        "question": "Quelle figure consiste à coordonner un terme concret et un terme abstrait sous le même verbe (ex: « Il prit son chapeau et la porte ») ?",
        "options": ["Le zeugma (ou zeugme)", "L'hypallage", "La synecdoque"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0406",
        "question": "Comment appelle-t-on le fait de changer brusquement de sujet dans une conversation ou un plaidoyer ?",
        "options": ["Une digression", "Une prétérition", "Un chiasme"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0407",
        "question": "Quelle figure consiste à répéter la même structure syntaxique dans deux propositions successives ?",
        "options": ["Le parallélisme de construction", "L'anaphore simple", "Le zeugma"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0408",
        "question": "Dans « Mourir de soif auprès de la fontaine » (François Villon), quel procédé intellectuel est exprimé ?",
        "options": ["Le paradoxe", "Le pléonasme", "La litote"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0409",
        "question": "Quelle figure consiste à faire semblant de refuser de dire ce que l'on dit expressément (ex: « Inutile d'évoquer ses erreurs passées ») ?",
        "options": ["La prétérition", "La prosopopée", "La synesthésie"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0410",
        "question": "Dans « Des vagues d'or ondulaient dans les champs de blé », quelle figure identifie le blé à l'or sans mot de comparaison ?",
        "options": ["La métaphore", "La métonymie", "La périphrase"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0411",
        "question": "Quelle figure poétique consiste à reporter au vers suivant un ou deux mots nécessaires au sens du premier ?",
        "options": ["Le rejet", "L'hémistiche", "L'assonance"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0412",
        "question": "Quelle figure poétique consiste à commencer au vers précédent une phrase qui se développe principalement sur le vers suivant ?",
        "options": ["Le contre-rejet", "La césure", "La rime croisée"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0413",
        "question": "Quelle figure consiste à omettre des mots faciles à deviner pour alléger la phrase (ex: « Heureux les simples d'esprit ») ?",
        "options": ["L'ellipse", "L'anacoluthe", "L'hyperbate"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0414",
        "question": "Quelle figure consiste à employer une périphrase laudative ou convenue pour désigner Dieu ou un monarque (ex: « Le Très-Haut ») ?",
        "options": ["L'antonomase ou périphrase consacrée", "Le zeugma", "La prétérition"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0415",
        "question": "Quelle figure transforme un nom propre en nom commun pour désigner quelqu'un possédant ses qualités (ex: « C'est un Harpagon » pour un avare) ?",
        "options": ["L'antonomase", "La synecdoque", "L'oxymore"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0416",
        "question": "Dans le discours argumentatif, quelle figure consiste à anticiper une objection adverse pour y répondre immédiatement ?",
        "options": ["La prolepse", "L'aposiopèse", "L'anaphore"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0417",
        "question": "Quelle figure consiste à répéter la fin d'une phrase au début de la suivante selon le schéma ...A / A... ?",
        "options": ["L'anadiplose", "L'épiphore", "L'anaphore"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0418",
        "question": "Quelle figure consiste à poser une question et y répondre immédiatement soi-même dans la foulée ?",
        "options": ["L'hypophore", "L'allégorie", "La litote"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0419",
        "question": "Quel procédé rhétorique consiste à accumuler des arguments percutants sans transition pour emporter l'adhésion ?",
        "options": ["L'accumulation oratoire", "La litote", "L'aparté"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0420",
        "question": "Quelle figure consiste à désigner une réalité par la matière dont elle est faite (ex: « croiser le fer » pour l'épée) ?",
        "options": ["La métonymie de la matière", "L'oxymore", "L'antithèse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },

    # --- VOCABULAIRE & REGISTRES DE LANGUE (25 questions: fr_0421 - fr_0445) ---
    {
        "id": "fr_0421",
        "question": "Que signifie le mot soutenu « circonlocution » ?",
        "options": ["Périphrase embarrassée ou détour de parole pour éviter de dire les choses directement", "Périmètre d'un cercle géométrique", "Opération chirurgicale ancienne"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0422",
        "question": "Que signifie l'adjectif « obséquieux » ?",
        "options": ["Qui exagère les marques de politesse et d'empressement par servilité ou intérêt", "Grossier et mal élevé", "D'une grande discrétion"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0423",
        "question": "Que qualifie l'adjectif « sporadique » ?",
        "options": ["Qui apparaît ou se produit de manière discontinue et isolée dans le temps", "Permanent et continu", "Qui concerne le sport"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0424",
        "question": "Que désigne le terme « panégyrique » ?",
        "options": ["Un discours ou écrit prononcé à la louange solennelle et enthousiaste de quelqu'un", "Une attaque diffamatoire violente", "Un recueil de lois civiles"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0425",
        "question": "Que signifie « bellâtre » dans la description d'un personnage ?",
        "options": ["Un homme qui a une beauté fade, prétentieuse et sotte", "Un guerrier redoutable", "Un homme difforme"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0426",
        "question": "Que signifie l'adjectif « rédhibitoire » dans « un défaut rédhibitoire » ?",
        "options": ["Qui constitue un obstacle absolu et empêche la conclusion d'une affaire", "Facilement pardonnable", "Très amusant"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0427",
        "question": "Quel est le sens du nom « abnégation » ?",
        "options": ["Disposition à s'oublier soi-même et à sacrifier son intérêt personnel pour autrui", "Lâcheté devant l'ennemi", "Refus obstiné d'obéir"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0428",
        "question": "Que signifie l'adjectif « contingent » en philosophie ?",
        "options": ["Ce qui peut arriver ou ne pas arriver; qui n'est pas nécessaire et aurait pu être différent", "Ce qui est inévitable et éternel", "Ce qui appartient à l'armée"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0429",
        "question": "Que signifie « contempteur » ?",
        "options": ["Une personne qui dénigre, méprise et critique ouvertement quelque chose", "Un admirateur inconditionnel", "Un spectateur passif"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0430",
        "question": "Que signifie l'adjectif « lénifiant » ?",
        "options": ["Qui apaise, calme ou endort la méfiance de manière trompeuse", "Très douloureux et cuisant", "Plein d'énergie revigorante"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0431",
        "question": "Que qualifie le mot « hétéroclite » ?",
        "options": ["Composé d'éléments disparates et de styles variés ne s'accordant pas", "Totalement identique et homogène", "D'une symétrie parfaite"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0432",
        "question": "Que désigne une « philippique » ?",
        "options": ["Un discours véhément, offensif et combatif dirigé contre un adversaire politique", "Une comédie musicale populaire", "Une lettre d'amour passionnée"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0433",
        "question": "Quel mot du registre familier est synonyme du mot courant « travail » ?",
        "options": ["Boulot / taf", "Labeur", "Profession"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0434",
        "question": "Quel mot du registre soutenu correspond au verbe familier « piquer » (au sens de dérober) ?",
        "options": ["Subtiliser / dérober", "Acheter", "Donner"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0435",
        "question": "Que signifie « sardonique » dans « un sourire sardonique » ?",
        "options": ["Moqueur, cruel et méchamment sarcastique", "Chaleureux et accueillant", "Triste et larmoyant"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0436",
        "question": "Que signifie l'adjectif « délétère » ?",
        "options": ["Qui attaque la santé, toxique ou néfaste au moral", "Purifiant et rafraîchissant", "Très coûteux"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0437",
        "question": "Quel est le sens de « flagornerie » ?",
        "options": ["Flatterie basse, servile et outrancière", "Franchise brutale", "Danse traditionnelle folklorique"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0438",
        "question": "Que qualifie l'adjectif « apocryphe » ?",
        "options": ["Dont l'authenticité est douteuse ou rejetée par la critique", "Inspiré directement des textes sacrés", "Rédigé en grec ancien"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0439",
        "question": "Que signifie l'adjectif « caustique » au sens figuré ?",
        "options": ["Mordant, acide et ironiquement blessant dans ses critiques", "Doux et mielleux", "Lourd et silencieux"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0440",
        "question": "Quel est le sens de « peccadille » ?",
        "options": ["Une petite faute vénielle sans gravité morale", "Un crime de haute trahison", "Une friandise sucrée"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0441",
        "question": "Que signifie l'adjectif « suranné » ?",
        "options": ["Qui appartient à une époque révolue; démodé avec un charme ancien", "Ultra-moderne et technologique", "Plein de jeunesse et de vivacité"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0442",
        "question": "Que désigne le terme « ire » en français soutenu ou littéraire ?",
        "options": ["Une vive colère ou fureur", "La joie éclatante", "La terreur nocturne"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0443",
        "question": "Que signifie « atrabilaire » ?",
        "options": ["D'une humeur noire, irritable et constamment désagréable", "Plein de gaité et de dynamisme", "D'une grande beauté physique"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0444",
        "question": "Que qualifie l'adjectif « parcimonieux » ?",
        "options": ["Qui ménage ses dépenses avec une avarice ou parcimonie extrême", "Très généreux et dépensier", "Gourmand et affamé"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0445",
        "question": "Que signifie le nom « billevesée » ?",
        "options": ["Une idée creuse, parole frivole ou absurdité sans consistance", "Une bille en verre multicolore", "Une arme médiévale de siège"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },

    # --- GRAMMAIRE & SYNTAXE (20 questions: fr_0446 - fr_0465) ---
    {
        "id": "fr_0446",
        "question": "Quelle phrase est correctement construite avec le verbe « pallier » ?",
        "options": ["Nous devons pallier ce manque de personnel rapidement.", "Nous devons pallier à ce manque de personnel rapidement.", "Nous devons pallier avec ce manque de personnel."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0447",
        "question": "Dans « Des erreurs, il en a _____ plusieurs », quelle est la bonne graphie ?",
        "options": ["commis (le pronom partitif 'en' ne commande pas d'accord)", "commises", "commise"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0448",
        "question": "Quelle est la forme correcte : « La chaleur qu'il a _____ cet été » ?",
        "options": ["fait (le participe passé de 'faire' impersonnel reste invariable)", "faite", "faits"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0449",
        "question": "Quelle phrase contient un accord correct du verbe avec un sujet collectif suivi d'un complément au pluriel ?",
        "options": ["Une foule de curieux s'est rassemblée sur la place.", "Une foule de curieux se sont rassemblées sur la place.", "Les deux accords sont admis selon que l'on insiste sur la masse ou les individus."],
        "answer": 2,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0450",
        "question": "Dans « La plupart des électeurs _____ voté », comment s'accorde le verbe ?",
        "options": ["ont (avec 'la plupart', le verbe s'accorde obligatoirement au pluriel)", "a", "avaient été"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0451",
        "question": "Quelle phrase est correctement formulée au conditionnel passé deuxième forme (forme littéraire) ?",
        "options": ["S'il eût été plus attentif, il eût évité ce piège.", "S'il avait été plus attentif, il aurait été évité ce piège.", "S'il aurait été attentif, il eut évité ce piège."],
        "answer": 0,
        "difficulty": "expert",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0452",
        "question": "Quelle est la forme correcte : « Moins de deux heures se sont _____ » ?",
        "options": ["écoulées", "écoulé", "écoulés"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0453",
        "question": "Dans « Plus d'un candidat a _____ sa chance », comment s'accorde le verbe ?",
        "options": ["tenté (singulier avec 'plus d'un')", "tentés", "tentée"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0454",
        "question": "Dans « Moins de deux candidats ont _____ », quel est le nombre du verbe ?",
        "options": ["Pluriel (avec 'moins de deux')", "Singulier", "Neutre"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0455",
        "question": "Quel mode verbal requiert la locution « jusqu'à ce que » ?",
        "options": ["Le subjonctif", "L'indicatif", "Le conditionnel"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0456",
        "question": "Quel mode verbal requiert la locution « pourvu que » ?",
        "options": ["Le subjonctif", "L'indicatif", "L'infinitif"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0457",
        "question": "Dans « Elle s'est souvenue de son enfance », comment s'accorde le participe passé de ce verbe essentiellement pronominal ?",
        "options": ["Il s'accorde en genre et en nombre avec le sujet 'elle'", "Il reste invariable", "Il prend la marque du masculin"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0458",
        "question": "Dans « Elles se sont nui pendant tout le procès », pourquoi « nui » est-il invariable ?",
        "options": ["Parce que 'nuire' est transitif indirect (on nuit à quelqu'un : pas de COD)", "Parce que c'est une faute d'orthographe", "Parce que le sujet est féminin"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0459",
        "question": "Quelle est la forme correcte : « Les actrices se sont _____ sur la scène » ?",
        "options": ["souri (sourire à quelqu'un : pas de COD)", "souriées", "souris"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0460",
        "question": "Quelle est la forme correcte : « Les photographies que nous avons _____ développer » ?",
        "options": ["fait (faire + infinitif est toujours invariable)", "faites", "faits"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0461",
        "question": "Dans « Ce sont des arguments dont je doute de la véracité », quelle incorrection syntaxique est présente ?",
        "options": ["Une redondance pléonastique fautive (dont remplace déjà 'de la')", "Un mauvais accord du verbe douter", "Un accord pluriel manquant"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0462",
        "question": "Quelle est la phrase correcte sans redondance syntaxique ?",
        "options": ["Ce sont des arguments dont je doute de la pertinence -> non : 'dont je doute de la' est faux, il faut dire : 'Ce sont des arguments dont je doute'.", "Ce sont des arguments que je doute.", "Ce sont des arguments à qui je doute."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0463",
        "question": "Quel est le rôle du 'ne' explétif dans « Je crains qu'il ne vienne » ?",
        "options": ["Il s'agit d'un mot ornemental sans valeur négative, hérité de la syntaxe latine", "Il transforme la phrase en négation totale", "Il exprime un ordre formel"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0464",
        "question": "Quelle conjonction introduit une proposition subordonnée causale ?",
        "options": ["Puisque", "Afin que", "Bien que"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0465",
        "question": "Quelle conjonction introduit une proposition subordonnée concessive ?",
        "options": ["Quoique", "Parce que", "Pendant que"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },

    # --- ORTHOGRAPHE & ACCORDS (20 questions: fr_0466 - fr_0485) ---
    {
        "id": "fr_0466",
        "question": "Quelle est la graphie correcte du mot désignant un état de somnolence engourdie ?",
        "options": ["Léthargie", "Létargie", "Léthargye"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0467",
        "question": "Quelle est l'orthographe correcte de ce mot comportant deux consonnes identiques ?",
        "options": ["Apparemment", "Aparemment", "Apparament"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0468",
        "question": "Quelle est la bonne orthographe de l'adverbe dérivé de « savant » ?",
        "options": ["Savamment", "Savament", "Savandment"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0469",
        "question": "Quelle est l'orthographe correcte de l'adverbe dérivé de « gentil » ?",
        "options": ["Gentiment", "Gentillement", "Gentitement"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0470",
        "question": "Quel est le pluriel du mot « éventail » ?",
        "options": ["Éventails", "Éventaux", "Éventailles"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0471",
        "question": "Quel est le pluriel du mot « travail » (au sens général) ?",
        "options": ["Travaux", "Travails", "Traveaux"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0472",
        "question": "Dans quel cas exceptionnel emploie-t-on le pluriel « travails » ?",
        "options": ["Pour désigner des dispositifs servant à immobiliser les chevaux chez le maréchal-ferrant", "Pour désigner des devoirs scolaires", "C'est un archaïsme formellement interdit"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0473",
        "question": "Quelle est l'orthographe correcte du mot désignant une tromperie rusée ?",
        "options": ["Supercherie", "Superchérie", "Suppersherie"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0474",
        "question": "Quelle phrase est correctement orthographiée avec l'homophone « quand / quant / qu'en » ?",
        "options": ["Quant à moi, je refuse cette proposition.", "Quand à moi, je refuse cette proposition.", "Qu'en à moi, je refuse cette proposition."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0475",
        "question": "Choisissez la bonne graphie : « Il n'a plus rien à perdre, _____ pensez-vous ? »",
        "options": ["qu'en", "quant", "quand"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0476",
        "question": "Quelle est l'orthographe correcte du mot désignant un document d'identité de voyage ?",
        "options": ["Passeport", "Passe-port", "Passeporte"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0477",
        "question": "Quelle est la graphie correcte du mot signifiant 'qui se produit tous les trois mois' ?",
        "options": ["Trimestriel", "Trisemestriel", "Trimestrel"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0478",
        "question": "Quelle est la bonne orthographe du mot désignant l'ensemble des règles de bienséance ?",
        "options": ["Étiquette", "Étiquete", "Éstiquette"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0479",
        "question": "Comment s'orthographie le mot désignant une personne envoyée en mission diplomatique secrète ?",
        "options": ["Émissaire", "Émissere", "Émicère"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0480",
        "question": "Quelle phrase montre le bon accord des adjectifs numéraux ?",
        "options": ["Quatre-vingts euros (quatre-vingts prend un 's' lorsqu'il n'est pas suivi d'un autre nombre)", "Quatre-vingt euros", "Quatre-vingt-dixes euros"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0481",
        "question": "Dans quel cas « cent » prend-il la marque du pluriel ?",
        "options": ["Lorsqu'il est multiplié et termine le nombre (ex: 'trois cents')", "Dès qu'il y en a plus d'un (ex: 'trois cents dix')", "Jamais, 'cent' est invariable"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0482",
        "question": "Quelle phrase montre l'invariabilité correcte de « cent » suivi d'un autre chiffre ?",
        "options": ["Trois cent vingt personnes étaient présentes.", "Trois cents vingt personnes étaient présentes.", "Trois cents vingts personnes étaient présentes."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0483",
        "question": "Quelle est la règle pour le mot « millier » au pluriel ?",
        "options": ["C'est un nom qui prend toujours un 's' au pluriel (ex: 'trois milliers')", "C'est un adjectif invariable", "Il ne s'emploie jamais au pluriel"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0484",
        "question": "Quelle est la règle pour le mot « mille » désignant le nombre 1000 ?",
        "options": ["Il est rigoureusement invariable (ex: 'dix mille kilomètres')", "Il prend un 's' dès 2000", "Il s'accorde au féminin"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0485",
        "question": "Dans quel cas le mot « mille » prend-il un 's' ?",
        "options": ["Lorsqu'il désigne l'unité de mesure marine internationale (le mille nautique : des milles)", "Quand il est multiplié par cent", "En poésie uniquement"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },

    # --- COMPÉTENCES DE COMMUNICATION (15 questions: fr_0486 - fr_0500) ---
    {
        "id": "fr_0486",
        "question": "Dans une négociation difficile, qu'est-ce que « la technique de l'ancrage » ?",
        "options": ["Fixer la première offre chiffrée qui servira de point de référence psychologique à toute la discussion", "Refuser catégoriquement de parler pendant dix minutes", "Signer immédiatement sans lire"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0487",
        "question": "Quel comportement caractérise un bon leader lors d'une tempête d'idées (brainstorming) ?",
        "options": ["Encourager la production abondante d'idées sans jugement ni censure prématurée", "Critiquer chaque idée dès son énonciation", "Ne retenir que ses propres suggestions"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0488",
        "question": "Que signifie être capable d'« autorégulation émotionnelle » en réunion sous tension ?",
        "options": ["Identifier la montée de la colère en soi pour moduler sa réaction avant de répondre calmement", "Exprimer sa frustration par des cris", "Claquer la porte au premier désaccord"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0489",
        "question": "Dans la rédaction d'un message commercial persuasif, que signifie l'acronyme « AIDA » ?",
        "options": ["Attention, Intérêt, Désir, Action", "Analyse, Information, Données, Accord", "Argument, Idée, Débat, Approbation"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0490",
        "question": "Quelle formule évite la déresponsabilisation passive dans la gestion d'un incident ?",
        "options": ["« Nous avons identifié la cause du dysfonctionnement et voici le plan d'action immédiat. »", "« Ce n'est la faute de personne, le système a planté tout seul. »", "« L'autre équipe s'en occupera bien un jour. »"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0491",
        "question": "Quelle est la définition de la « communication asynchrone » dans le travail à distance ?",
        "options": ["Un échange où les interlocuteurs ne communiquent pas en temps réel (ex: e-mails, tickets)", "Une conversation téléphonique directe", "Une visioconférence d'équipe"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0492",
        "question": "Quel est l'avantage principal de la communication asynchrone pour les collaborateurs ?",
        "options": ["Permettre une réflexion approfondie et le travail en concentration sans interruptions constantes", "Éviter tout contact humain", "Ralentir délibérément les projets"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0493",
        "question": "Dans la résolution de problèmes en équipe, quel outil visuel permet d'identifier les causes racines d'un dysfonctionnement ?",
        "options": ["Le diagramme d'Ishikawa (ou diagramme en arêtes de poisson)", "Le diagramme de Gantt", "La matrice BCG"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0494",
        "question": "Que permet la méthode des « Cinq Pourquoi » en communication industrielle et managériale ?",
        "options": ["Remonter à la cause fondamentale d'un problème en interrogeant la chaîne des causes successives", "Harceler un employé jusqu'à ses aveux", "Gagner du temps lors d'un audit"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0495",
        "question": "Quel élément favorise l'écoute bienveillante chez un médiateur de conflits ?",
        "options": ["La suspension de tout jugement moral et le respect de la parole de chacun", "L'interruption fréquente des participants", "La prise de parti immédiate pour le plus loquace"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0496",
        "question": "Comment désamorcer l'effet de groupe (groupthink) qui pousse une équipe à des décisions absurdes par conformisme ?",
        "options": ["Nommer explicitement un membre dans le rôle d'avocat du diable pour critiquer le consensus", "Sanctionner toute voix discordante", "Voter à main levée sous le regard du directeur"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0497",
        "question": "Quelle compétence permet d'adapter son registre de discours selon qu'on s'adresse à un enfant, un collègue ou un ministre ?",
        "options": ["L'adaptabilité sociolinguistique et pragmatique", "L'érudition grammaticale pure", "L'accentuation régionale"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0498",
        "question": "Pourquoi est-il contre-productif de débuter une remarque critique par « Avec tout le respect que je vous dois... » ?",
        "options": ["Parce que cette formule annonce presque toujours une critique agressive ou un manque de respect imminent", "Parce que c'est une faute de grammaire", "Parce que c'est trop amical"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0499",
        "question": "Quelle pratique garantit l'efficacité d'un ordre du jour de réunion ?",
        "options": ["Définir clairement un objectif pour chaque point et allouer un temps précis", "Ne rien préparer et improviser", "Fixer un ordre du jour de 40 points pour une réunion d'une demi-heure"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0500",
        "question": "En prise de parole publique, comment appelle-t-on le fait de transformer le stress négatif en énergie motrice positive ?",
        "options": ["La canalisation du trac par la préparation et la respiration", "Le déni complet de l'audience", "La fuite de la scène"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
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

    print(f"Batch 03 appended successfully! Total in french.json: {len(data)}")

if __name__ == '__main__':
    main()
