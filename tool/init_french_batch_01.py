# -*- coding: utf-8 -*-
"""
Batch 01: Questions fr_0001 to fr_0100 (100 genuine French questions)
Categories:
- Compétences de communication: 20 questions (fr_0001 - fr_0020)
- Expressions idiomatiques & Proverbes: 20 questions (fr_0021 - fr_0040)
- Grammaire & Syntaxe: 20 questions (fr_0041 - fr_0060)
- Orthographe & Accords: 20 questions (fr_0061 - fr_0080)
- Difficultés & Pièges de la langue: 20 questions (fr_0081 - fr_0100)
"""

import json

batch_01 = [
    # --- COMPÉTENCES DE COMMUNICATION (20 questions: fr_0001 - fr_0020) ---
    {
        "id": "fr_0001",
        "question": "En communication professionnelle, que désigne le principe de « l'écoute active » ?",
        "options": ["Écouter avec attention en reformulant sans juger", "Attendre son tour pour contredire son interlocuteur", "Prendre des notes sténographiques en continu"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0002",
        "question": "Quelle formule de politesse est la plus appropriée pour conclure un courriel formel adressé à un recruteur ?",
        "options": ["Veuillez agréer, Madame, Monsieur, mes salutations distinguées.", "Bien à vous et à très bientôt.", "Cordialement vôtre, merci d'avance."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0003",
        "question": "Qu'est-ce qu'une question ouverte lors d'un entretien d'embauche ?",
        "options": ["Une question qui invite le candidat à développer sa réponse", "Une question à laquelle on répond uniquement par oui ou non", "Une question piège sans réponse logique"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0004",
        "question": "Dans la communication non verbale, que traduit généralement le fait de maintenir un contact visuel régulier et bienveillant ?",
        "options": ["De la confiance, de l'attention et de l'intérêt sincère", "De l'agressivité et une volonté d'intimidation", "Une tentative évidente de dissimulation"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0005",
        "question": "Selon le modèle de communication de Marshall Rosenberg (CNV), quelle est la première étape pour exprimer un désaccord constructif ?",
        "options": ["Observer les faits objectivement sans émettre de jugement", "Exprimer sa colère immédiatement à voix haute", "Imposer directement sa solution sans négociation"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0006",
        "question": "Lors d'une prise de parole en public, comment appelle-t-on le fait de moduler le rythme, le volume et le ton de sa voix ?",
        "options": ["L'intonation et la prosodie vocale", "La digression thématique", "L'aparté scénique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0007",
        "question": "Que signifie « reformuler » dans le cadre d'un échange professionnel ?",
        "options": ["Redire avec ses propres mots ce que l'autre a exprimé pour s'assurer de la compréhension", "Répéter mot à mot la phrase de son interlocuteur", "Corriger les fautes grammaticales de son collègue"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0008",
        "question": "En négociation, que désigne la technique du « gagnant-gagnant » (win-win) ?",
        "options": ["Rechercher un accord mutuellement profitable à toutes les parties", "Faire céder l'autre par l'usure psychologique", "Diviser la poire en deux au détriment de la qualité"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0009",
        "question": "Comment appelle-t-on l'attitude qui consiste à affirmer calmement ses droits sans agressivité ni passivité ?",
        "options": ["L'assertivité (affirmation de soi)", "La condescendance", "L'obséquiosité"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0010",
        "question": "Quel est le risque majeur de l'utilisation excessive de jargon technique face à un client non initié ?",
        "options": ["Créer une barrière d'incompréhension et rompre le lien de confiance", "Rendre le discours trop captivant", "Augmenter indûment le devis financier"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0011",
        "question": "Dans une réunion d'équipe, que favorise un tour de table d'inclusion (check-in) au début de la séance ?",
        "options": ["L'engagement, l'alignement et la sécurité psychologique", "L'allongement inutile du temps de travail", "La désignation des coupables de retards"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0012",
        "question": "En communication interculturelle, qu'est-ce qu'une culture « à contexte fort » selon Edward T. Hall ?",
        "options": ["Une culture où le non-dit, le statut et le relationnel comptent plus que les mots écrits", "Une culture qui refuse tout contact avec l'extérieur", "Une culture qui n'utilise aucun écrit juridique"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0013",
        "question": "Lorsqu'on donne un retour critique (feedback) à un collaborateur, quelle règle est recommandée ?",
        "options": ["Cibler un comportement précis et observable plutôt que la personne elle-même", "Attendre la fin de l'année pour accumuler les reproches", "Généraliser avec des termes comme « tu fais toujours »"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0014",
        "question": "Dans le modèle de communication de Roman Jakobson, quelle fonction linguistique est centrée sur le destinataire pour l'inciter à agir ?",
        "options": ["La fonction conative", "La fonction expressive", "La fonction phatique"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0015",
        "question": "Que permet la fonction « phatique » du langage dans une conversation ?",
        "options": ["Établir, maintenir ou vérifier le contact physique ou psychologique (ex: « Allô ? »)", "Décrire précisément la réalité scientifique", "Exprimer des sentiments poétiques complexes"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0016",
        "question": "Quel est l'effet du biais cognitif appelé « biais de confirmation » lors d'un débat ?",
        "options": ["Ne retenir que les informations validant nos croyances préexistantes", "Changer d'avis dès la première objection adverse", "Accepter tous les compromis sans réfléchir"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0017",
        "question": "Comment appelle-t-on le bref discours percutant de 60 secondes destiné à présenter un projet ou son profil professionnel ?",
        "options": ["L'elevator pitch", "Le compte rendu d'activité", "Le plaidoyer contradictoire"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0018",
        "question": "Que signifie pratiquer la technique des « questions miroir » lors d'une médiation ?",
        "options": ["Renvoyer au locuteur son dernier mot sous forme interrogative pour l'inciter à préciser sa pensée", "Poser sa question devant un miroir pour s'exercer", "Copier exactement les gestes physiques de son interlocuteur"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0019",
        "question": "Dans la rédaction d'un rapport professionnel, que garantit l'application de la méthode de la pyramide inversée ?",
        "options": ["Placer la conclusion et les informations essentielles en tête de document", "Commencer par les détails secondaires pour créer du suspense", "Terminer le document sans aucune conclusion"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0020",
        "question": "Pourquoi est-il déconseillé d'écrire en lettres majuscules dans un message électronique professionnel ?",
        "options": ["Parce que cela équivaut à crier ou agresser visuellement son correspondant", "Parce que les serveurs de messagerie bloquent les majuscules", "Parce que c'est une faute d'orthographe formelle"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },

    # --- EXPRESSIONS IDIOMATIQUES & PROVERBES (20 questions: fr_0021 - fr_0040) ---
    {
        "id": "fr_0021",
        "question": "Que signifie l'expression « poser un lapin » à quelqu'un ?",
        "options": ["Ne pas se présenter à un rendez-vous fixé", "Offrir un animal de compagnie surprise", "Partir très rapidement sans dire au revoir"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0022",
        "question": "Que signifie l'expression « tomber dans les pommes » ?",
        "options": ["S'évanouir ou perdre connaissance", "Faire une chute dans un verger", "Avoir une chance inattendue"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0023",
        "question": "Que veut dire « avoir le compas dans l'œil » ?",
        "options": ["Évaluer les distances ou dimensions avec une grande justesse", "Avoir une mauvaise vue", "Être particulièrement calculateur et avare"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0024",
        "question": "Quelle est la signification de « couper la poire en deux » ?",
        "options": ["Trouver un compromis équitable entre deux exigences opposées", "Partager un repas frugale avec un ami", "Refuser catégoriquement toute négociation"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0025",
        "question": "D'où provient la célèbre réplique passée en proverbe « Revenons à nos moutons » ?",
        "options": ["De La Farce de Maître Pathelin (quinzième siècle)", "Des Fables de Jean de La Fontaine", "Du Bourgeois gentilhomme de Molière"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0026",
        "question": "Que signifie l'expression « mettre la puce à l'oreille » ?",
        "options": ["Éveiller les soupçons ou attirer l'attention sur un détail", "Contracter une démangeaison gênante", "Murmurer une confidence secrète"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0027",
        "question": "Que signifie « tirer des plans sur la comète » ?",
        "options": ["Faire des projets chimériques et irréalistes sur l'avenir", "Étudier l'astronomie de façon rigoureuse", "Prévoir les risques météorologiques"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0028",
        "question": "Que signifie le proverbe « Pierre qui roule n'amasse pas mousse » ?",
        "options": ["Une vie instable et nomade ne permet pas d'accumuler biens ou expériences solides", "Le mouvement continu enrichit l'esprit", "Les pierres lisses sont plus faciles à transporter"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0029",
        "question": "Que veut dire « jeter de l'huile sur le feu » ?",
        "options": ["Envenimer une dispute ou attiser une situation conflictuelle", "Accélérer la cuisson d'un repas", "Éteindre une vive polémique par le calme"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0030",
        "question": "Que signifie l'expression « faire d'une pierre deux coups » ?",
        "options": ["Atteindre deux objectifs différents grâce à une seule action", "Casser un mur de pierre avec vigueur", "Rater deux opportunités simultanément"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0031",
        "question": "Que signifie l'expression « être tiré à quatre épingles » ?",
        "options": ["Être vêtu avec un soin et une élégance méticuleux", "Être blessé par des aiguilles", "Être victime d'une arnaque financière"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0032",
        "question": "Que signifie « donner sa langue au chat » ?",
        "options": ["Renoncer à deviner la solution d'une énigme", "Garder obstinément un secret d'État", "Nourrir un animal errant"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0033",
        "question": "Quelle est la signification de « chercher midi à quatorze heures » ?",
        "options": ["Compliquer inutilement une affaire simple", "Être systématiquement en retard aux rendez-vous", "Changer d'avis sur un fuseau horaire"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0034",
        "question": "Que signifie l'expression « se faire l'avocat du diable » ?",
        "options": ["Défendre une thèse contraire ou contestable pour éprouver la solidité des arguments", "Plaider la cause d'un criminel avéré sans rémunération", "Participer à une cérémonie occulte"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0035",
        "question": "Que veut dire « pédaler dans la semoule » ?",
        "options": ["Perdre ses moyens, patauger ou agir sans progresser", "Faire du vélo sur un terrain boueux", "Cuisiner un plat traditionnel rapidement"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0036",
        "question": "Que signifie le proverbe « Les cordonniers sont toujours les plus mal chaussés » ?",
        "options": ["On néglige souvent le domaine où l'on est pourtant spécialiste", "Les artisans manquent souvent de moyens matériels", "Il faut toujours acheter des chaussures sur mesure"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0037",
        "question": "Que signifie l'expression « avoir d'autres chats à fouetter » ?",
        "options": ["Avoir des affaires plus importantes ou urgentes à régler", "Malmener des animaux domestiques", "Posséder une grande chatterie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0038",
        "question": "Que veut dire l'expression « rire sous cape » ?",
        "options": ["Rire discrètement ou secrètement sans que les autres s'en aperçoivent", "Porter un costume de théâtre ancien", "Éclater d'un rire tonitruant en public"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0039",
        "question": "Que signifie l'expression « essuyer les plâtres » ?",
        "options": ["Subir les premiers désagréments d'une situation ou tester un nouveau système", "Nettoyer un chantier de construction", "Payer des frais de rénovation immobilière"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0040",
        "question": "Que signifie « jeter le bébé avec l'eau du bain » ?",
        "options": ["Perdre ou rejeter l'essentiel en voulant se débarrasser des défauts accessoires", "Négliger les règles d'hygiène élémentaires", "Prendre une décision hâtive mais salutaire"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },

    # --- GRAMMAIRE & SYNTAXE (20 questions: fr_0041 - fr_0060) ---
    {
        "id": "fr_0041",
        "question": "Dans la phrase « Les lettres que j'ai _____ m'ont ému », comment accorde-t-on le participe passé ?",
        "options": ["reçues (accord avec le COD 'que' placé avant)", "reçu (invariable avec l'auxiliaire avoir)", "reçus (accord au masculin pluriel par défaut)"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0042",
        "question": "Quel mode verbal doit obligatoirement suivre la locution conjonctive « bien que » ?",
        "options": ["Le subjonctif", "L'indicatif", "Le conditionnel"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0043",
        "question": "Quelle phrase est correctement formulée au subjonctif présent ?",
        "options": ["Il faut que nous soyons particulièrement vigilants.", "Il faut que nous sommes particulièrement vigilants.", "Il faut que nous serons particulièrement vigilants."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0044",
        "question": "Dans la phrase « Elles se sont _____ les mains », quelle est la bonne graphie du participe passé ?",
        "options": ["lavé (car 'les mains' est COD placé après)", "lavées (accord avec le sujet 'elles')", "lavée (accord au singulier)"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0045",
        "question": "Quel pronom relatif convient dans : « Le projet _____ elle m'a parlé a été approuvé » ?",
        "options": ["dont", "que", "auquel"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0046",
        "question": "Quelle est la forme correcte de la condition hypothétique au passé ?",
        "options": ["Si j'avais su, je serais venu.", "Si j'aurais su, je serais venu.", "Si j'avais su, j'étais venu."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0047",
        "question": "Dans « Des erreurs, il en a _____ beaucoup », comment s'accorde le participe passé ?",
        "options": ["commis (le pronom 'en' n'entraîne pas d'accord du participe passé)", "commises (accord avec erreurs)", "commise (accord au singulier)"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0048",
        "question": "Quelle phrase utilise correctement le pronom relatif « où » ?",
        "options": ["Le jour où nous sommes arrivés, il neigeait.", "L'homme où nous avons parlé était sympathique.", "La raison où il refuse reste obscure."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0049",
        "question": "Quelle est la fonction grammaticale de « à son collègue » dans « Paul prête son livre à son collègue » ?",
        "options": ["Complément d'objet indirect (COI)", "Complément d'objet direct (COD)", "Complément circonstanciel de lieu"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0050",
        "question": "Dans « Les heures qu'il a _____ pour réparer le moteur », quel est l'accord correct ?",
        "options": ["dormi ou couru sont intransitifs, mais ici : 'passées' (transitif)", "passé (toujours invariable)", "passés"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0051",
        "question": "Quel temps de l'indicatif exprime une action passée ponctuelle et délimitée dans le récit classique ?",
        "options": ["Le passé simple", "L'imparfait", "Le plus-que-parfait"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0052",
        "question": "Quelle est la règle d'accord du participe passé suivi d'un infinitif dans « Les musiciens que j'ai _____ jouer » ?",
        "options": ["entendus (car les musiciens font eux-mêmes l'action de jouer)", "entendu (invariable devant un infinitif)", "entendue"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0053",
        "question": "Quelle est la règle d'accord dans « La chanson que j'ai _____ chanter » ?",
        "options": ["entendu (car la chanson subit l'action d'être chantée par autrui)", "entendue", "entendus"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0054",
        "question": "Comment s'appelle une proposition subordonnée introduite par 'qui', 'que', 'dont', 'où' ?",
        "options": ["Une proposition subordonnée relative", "Une proposition complétive pure", "Une proposition circonstancielle de cause"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0055",
        "question": "Quel mode est requis après la locution « après que » selon la grammaire traditionnelle de l'Académie ?",
        "options": ["L'indicatif (action déjà accomplie)", "Le subjonctif", "L'impératif"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0056",
        "question": "Quel mode est requis après la locution « avant que » ?",
        "options": ["Le subjonctif (action éventuelle non encore réalisée)", "L'indicatif", "Le conditionnel"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0057",
        "question": "Dans la phrase « C'est moi qui _____ préparé ce dossier », comment se conjugue l'auxiliaire ?",
        "options": ["ai (accord avec le pronom 'moi', première personne du singulier)", "a (accord avec le pronom démonstratif 'c'')", "ont"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0058",
        "question": "Dans « C'est vous qui _____ cette initiative », quelle est la forme verbale correcte ?",
        "options": ["avez pris", "a pris", "ont pris"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0059",
        "question": "Que remplace le pronom adverbial « y » dans « Je pense souvent à mon avenir » ?",
        "options": ["J'y pense souvent (remplace un COI introduit par 'à' désignant une chose)", "J'en pense souvent", "Je le pense souvent"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0060",
        "question": "Que remplace le pronom adverbial « en » dans « J'ai acheté trois pommes hier » ?",
        "options": ["J'en ai acheté trois hier (remplace un nom précédé d'une quantité ou partitif)", "J'y ai acheté trois hier", "Je les ai acheté trois hier"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },

    # --- ORTHOGRAPHE & ACCORDS (20 questions: fr_0061 - fr_0080) ---
    {
        "id": "fr_0061",
        "question": "Quelle est l'orthographe correcte de ce mot ?",
        "options": ["Accueil", "Acceuil", "Acueil"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0062",
        "question": "Quelle est l'orthographe correcte de l'adverbe signifiant 'avec calme et sérénité' ?",
        "options": ["Tranquillement", "Tranquilement", "Tranquillement"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0063",
        "question": "Quel est le pluriel régulier du mot « bijou » ?",
        "options": ["Bijoux", "Bijous", "Bijouxs"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0064",
        "question": "Quel est le pluriel du mot « chacal » en français ?",
        "options": ["Chacals", "Chacaux", "Chacales"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0065",
        "question": "Quel est le pluriel du mot « corail » ?",
        "options": ["Coraux", "Corails", "Corailes"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0066",
        "question": "Quelle phrase est correctement orthographiée avec l'homophone « leur » ?",
        "options": ["Ils leur ont donné leurs coordonnées professionnelles.", "Ils leurs ont donné leur coordonnées professionnelles.", "Ils leur ont donné leur coordonnées professionnels."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0067",
        "question": "Quelle est la graphie correcte du nom désignant une contestation conflictuelle ?",
        "options": ["Différend", "Différent", "Différant"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0068",
        "question": "Choisissez la bonne graphie : « _____ beau temps, nous irons marcher en forêt. »",
        "options": ["Par ce", "Par se", "Par ceux"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0069",
        "question": "Choisissez la bonne forme : « Les enfants se sont _____ compte de leur étourderie. »",
        "options": ["rendu (l'expression figée 'se rendre compte' ne s'accorde jamais)", "rendus", "rendue"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0070",
        "question": "Quelle est l'orthographe correcte de ce mot désignant un engagement solennel ?",
        "options": ["Attermoiement", "Atermoyement", "Attermoyement"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0071",
        "question": "Comment s'écrit le mot désignant une personne qui souffre de la chaleur ou d'épuisement ?",
        "options": ["Harassé", "Harrassé", "Haracé"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0072",
        "question": "Quelle est la bonne orthographe de l'adjectif dans : « Des robes vert _____ » ?",
        "options": ["clair (invariable car adjectif de couleur composé)", "claires", "clairies"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0073",
        "question": "Quelle phrase est correctement accordée pour un adjectif de couleur dérivé d'un fruit ?",
        "options": ["Des coussins orange (invariable)", "Des coussins oranges", "Des coussins orangers"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0074",
        "question": "Quelle est l'exception parmi les adjectifs de couleur dérivés de noms qui s'accorde en nombre ?",
        "options": ["Rose (des rubans roses)", "Marron", "Cerise"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0075",
        "question": "Quelle est la graphie exacte du mot désignant un professionnel de la pharmacie ?",
        "options": ["Pharmacien", "Farmacien", "Pharmacian"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0076",
        "question": "Quelle est la bonne orthographe de ce mot contenant une consonne double ?",
        "options": ["Nécessaire", "Nécesssaire", "Nécesaire"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0077",
        "question": "Quelle est la graphie correcte de l'adjectif dans : « Une issue _____ » ?",
        "options": ["ambiguë (avec tréma sur le e ou le u selon rectifications)", "ambigue", "ambigüe"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0078",
        "question": "Quelle est l'orthographe correcte du mot désignant le lieu où l'on garde les livres d'archives ?",
        "options": ["Bibliothèque", "Bibiliothèque", "Bibliotèque"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0079",
        "question": "Choisissez la bonne graphie : « Elle s'est _____ la cheville en descendant l'escalier. »",
        "options": ["tordu (car 'la cheville' est COD placé après)", "tordue", "tordus"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0080",
        "question": "Quelle est la graphie correcte du mot désignant un oiseau de proie nocturne ?",
        "options": ["Hibou", "Ibou", "Hybou"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },

    # --- DIFFICULTÉS & PIÈGES DE LA LANGUE (20 questions: fr_0081 - fr_0100) ---
    {
        "id": "fr_0081",
        "question": "Quelle est la différence entre « amener » et « apporter » ?",
        "options": ["On amène un être animé (personne, animal) qui se déplace; on apporte un objet inanimé qu'on porte", "On amène un paquet; on apporte un ami", "Les deux verbes sont rigoureusement interchangeables"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0082",
        "question": "Quelle phrase contient un pléonasme fautif à proscrire en français soigné ?",
        "options": ["Il faut monter en haut de la tour.", "Il faut monter au sommet de la tour.", "Il faut gravir les marches de la tour."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0083",
        "question": "Quelle est la différence entre « attention » et « intention » ?",
        "options": ["L'attention est la concentration de l'esprit; l'intention est le dessein ou le but délibéré", "L'attention est un projet futur; l'intention est une écoute", "Il n'y a aucune nuance sémantique"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0084",
        "question": "Quelle est la différence entre « collision » et « collusion » ?",
        "options": ["La collision est un choc matériel brutal; la collusion est une entente secrète et frauduleuse", "La collision est un complot; la collusion est un accident de voiture", "Ce sont des synonymes parfaits"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0085",
        "question": "Quelle est la nuance entre « éminent » et « imminent » ?",
        "options": ["« Éminent » signifie remarquable et distingué; « imminent » signifie sur le point de se produire", "« Éminent » signifie sur le point d'arriver; « imminent » signifie célèbre", "Les deux qualifient la météo"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0086",
        "question": "Pourquoi la tournure « au jour d'aujourd'hui » est-elle considérée comme un pléonasme vicieux ?",
        "options": ["Parce que 'hui' signifie déjà 'ce jour' en ancien français (ad hodie)", "Parce que l'expression manque de politesse", "Parce qu'elle contient un anglicisme"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0087",
        "question": "Quelle est la différence entre « conjecture » et « conjoncture » ?",
        "options": ["Une conjecture est une hypothèse ou supposition; la conjoncture est la situation générale (économique)", "Une conjecture est une crise financière; une conjoncture est une devinette", "Ce sont des termes de chimie"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0088",
        "question": "Choisissez le mot adéquat : « Ne tirez pas de conclusions hâtives basées sur de simples _____ . »",
        "options": ["conjectures", "conjonctures", "conjonctions"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0089",
        "question": "Quelle est la différence entre « prescrire » et « proscrire » ?",
        "options": ["Prescrire signifie ordonner ou recommander; proscrire signifie interdire ou bannir", "Prescrire signifie interdire; proscrire signifie soigner", "Les deux s'appliquent uniquement aux ordonnances médicales"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0090",
        "question": "Quelle faute de langage appelle-t-on un « solécisme » ?",
        "options": ["Une faute de syntaxe ou de construction contraire aux règles de la grammaire", "Une faute d'accentuation sur une voyelle", "Un mot forgé sans racine latine"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0091",
        "question": "Qu'est-ce qu'un « barbarisme » en linguistique ?",
        "options": ["L'emploi d'un mot déformé, mal formé ou inexistant dans la langue", "Une injure proférée avec violence", "Une erreur de ponctuation"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0092",
        "question": "Quelle phrase évite l'anglicisme fautif « faire du sens » ?",
        "options": ["Cette proposition a tout son sens et paraît logique.", "Cette proposition fait complètement du sens.", "Cette proposition manufacture du sens."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0093",
        "question": "Quelle est la différence entre « recouvrer » et « recouvrir » ?",
        "options": ["Recouvrer signifie rentrer en possession de (la santé, une dette); recouvrir signifie couvrir entièrement", "Recouvrer signifie peindre un mur; recouvrir signifie retrouver ses clés", "Ils ont la même conjugaison et le même sens"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0094",
        "question": "Choisissez la bonne formule : « Le patient a rapidement _____ la vue après l'intervention. »",
        "options": ["recouvré", "recouvert", "recouvrant"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0095",
        "question": "Quelle est la différence entre « infecter » et « infester » ?",
        "options": ["Infecter concerne la contamination par un microbe pathogène; infester concerne l'invasion par des nuisibles (insectes, rongeurs)", "Infecter concerne les souris; infester concerne les virus", "Les deux s'emploient indifféremment"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0096",
        "question": "Quelle formule correcte remplace l'anglicisme « être en charge de » pour un poste ?",
        "options": ["Être chargé de / avoir la responsabilité de", "Prendre en charge de", "Supporter la charge de"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0097",
        "question": "Quelle est la différence entre « à l'attention de » et « à l'intention de » sur une lettre ?",
        "options": ["« À l'attention de » s'adresse au destinataire d'une note; « à l'intention de » signifie fait en l'honneur ou au bénéfice de quelqu'un", "« À l'attention de » signifie pour lui faire un cadeau; « à l'intention de » est le destinataire postal", "Il n'y a aucune différence d'usage"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0098",
        "question": "Quelle est l'erreur dans la phrase « Je me rappelle de cette histoire » ?",
        "options": ["Se rappeler est transitif direct (on dit 'se rappeler cette histoire' ou 'se souvenir de cette histoire')", "Il manque un accent circonflexe", "L'auxiliaire devrait être avoir"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0099",
        "question": "Quelle est la formulation soignée selon l'Académie française : « pallier le manque » ou « pallier au manque » ?",
        "options": ["Pallier le manque (le verbe pallier est transitif direct)", "Pallier au manque", "Pallier avec le manque"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0100",
        "question": "Quelle phrase est exempte de solécisme ?",
        "options": ["C'est de cela dont il s'agit -> non, c'est 'C'est de cela qu'il s'agit'.", "C'est de cela dont il est question.", "C'est de cela dont on parle."],
        "answer": 0,
        "difficulty": "expert",
        "category": "Difficultés & Pièges de la langue"
    }
]

def main():
    # Verify integrity
    assert len(batch_01) == 100, f"Expected 100 questions, got {len(batch_01)}"
    seen_ids = set()
    for q in batch_01:
        assert q['id'] not in seen_ids, f"Duplicate ID {q['id']}"
        seen_ids.add(q['id'])
        assert len(q['options']) == 3, f"Question {q['id']} does not have 3 options"
        assert 0 <= q['answer'] <= 2, f"Question {q['id']} answer out of range"
        assert q['difficulty'] in ['easy', 'medium', 'hard', 'expert'], f"Invalid difficulty in {q['id']}"

    # Overwrite french.json with the clean, authentic batch 01
    with open('questions/languages/french.json', 'w', encoding='utf-8') as f:
        json.dump(batch_01, f, ensure_ascii=False, indent=2)

    print(f"french.json successfully initialized with {len(batch_01)} authentic questions (fr_0001 to fr_0100)!")

if __name__ == '__main__':
    main()
