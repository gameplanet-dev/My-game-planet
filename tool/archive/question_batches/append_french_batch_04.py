# -*- coding: utf-8 -*-
"""
Batch 04: Questions fr_0501 to fr_0750 (250 genuine French questions)
Distribution:
- Expressions idiomatiques & Proverbes: 37 questions (fr_0501 - fr_0537)
- Difficultés & Pièges de la langue: 37 questions (fr_0538 - fr_0574)
- Littérature & Culture littéraire: 30 questions (fr_0575 - fr_0604)
- Figures de style & Rhétorique: 30 questions (fr_0605 - fr_0634)
- Vocabulaire & Registres de langue: 30 questions (fr_0635 - fr_0664)
- Grammaire & Syntaxe: 30 questions (fr_0665 - fr_0694)
- Orthographe & Accords: 30 questions (fr_0695 - fr_0724)
- Compétences de communication: 26 questions (fr_0725 - fr_0750)
"""

import json

new_questions = [
    # --- EXPRESSIONS IDIOMATIQUES & PROVERBES (37 questions: fr_0501 - fr_0537) ---
    {
        "id": "fr_0501",
        "question": "Que signifie l'expression « décrocher la lune » ?",
        "options": ["Obtenir une chose jugée impossible ou inaccessible", "Faire un voyage dans l'espace", "Perdre le sens des réalités"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0502",
        "question": "Que signifie « avoir un coup de pompe » en langage familier ?",
        "options": ["Avoir un coup de fatigue soudain et intense", "Gonfler les pneus de son vélo", "Avoir mal aux pieds"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0503",
        "question": "Que veut dire l'expression « être sur la corde raide » ?",
        "options": ["Être dans une situation très précaire et risquée où la moindre erreur peut être fatale", "Pratiquer le funambulisme au cirque", "Faire sécher son linge dehors"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0504",
        "question": "Que signifie « mettre sa main au feu » ?",
        "options": ["Affirmer quelque chose avec une certitude absolue", "Se brûler par maladresse", "Allumer un feu de camp"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0505",
        "question": "Que signifie « jeter de la poudre aux yeux » ?",
        "options": ["Éblouir par des apparences trompeuses et illusoires pour masquer la vérité", "Utiliser des produits cosmétiques", "Aveugler physiquement un adversaire"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0506",
        "question": "Que veut dire « se casser la tête » ?",
        "options": ["Réfléchir intensément ou se donner beaucoup de mal pour résoudre un problème", "Faire une chute violente", "Perdre la mémoire"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0507",
        "question": "Que signifie « avoir du pain sur la planche » ?",
        "options": ["Avoir une grande quantité de travail ou de tâches à accomplir", "Être boulanger de métier", "Avoir des provisions pour l'hiver"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0508",
        "question": "Que signifie l'expression « donner un coup de main » ?",
        "options": ["Aider ou porter assistance à quelqu'un dans une tâche", "Frapper quelqu'un au visage", "Applaudir chaleureusement"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0509",
        "question": "Que signifie « avoir le vent en poupe » ?",
        "options": ["Rencontrer un grand succès et bénéficier de circonstances très favorables", "Faire de la voile par mauvais temps", "Avoir froid dans le dos"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0510",
        "question": "Que signifie le proverbe « Il ne faut pas vendre la peau de l'ours avant de l'avoir tué » ?",
        "options": ["Il ne faut pas considérer comme acquis un succès incertain avant sa réalisation", "La chasse à l'ours est interdite", "Le commerce des fourrures est risqué"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0511",
        "question": "Que signifie « avoir la tête dans les nuages » ?",
        "options": ["Être distrait, rêveur et déconnecté de la réalité présente", "Voyager en montgolfière", "Avoir le vertige"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0512",
        "question": "Que signifie l'expression « se faire un sang d'encre » ?",
        "options": ["S'inquiéter excessivement et éprouver une vive angoisse", "Écrire une lettre au stylo plume", "Avoir une intoxication sanguine"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0513",
        "question": "Que veut dire « tirer le diable par la queue » ?",
        "options": ["Avoir de grandes difficultés financières pour joindre les deux bouts", "Pratiquer la sorcellerie", "Prendre de gros risques inutiles"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0514",
        "question": "Que signifie « être blanc comme un linge » ?",
        "options": ["Être extrêmement pâle sous le coup de la peur ou de la maladie", "Être parfaitement propre", "Avoir des vêtements neufs"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0515",
        "question": "Que signifie l'expression « avoir un chat dans la gorge » ?",
        "options": ["Être enroué et avoir la voix voilée ou embarrassée", "Avoir avalé un poil d'animal", "Parler avec une voix suraiguë"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0516",
        "question": "Que signifie « couper l'herbe sous le pied de quelqu'un » ?",
        "options": ["Devancer quelqu'un en le privant d'un succès ou d'un avantage prévu", "Tondre la pelouse du voisin", "Faire trébucher quelqu'un sur un chemin"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0517",
        "question": "Que veut dire l'expression « passer l'éponge » ?",
        "options": ["Pardonner et oublier définitivement une offense ou une faute", "Nettoyer un tableau noir", "Terminer la vaisselle"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0518",
        "question": "Que signifie « faire d'une pierre deux coups » ?",
        "options": ["Atteindre deux objectifs simultanés avec une seule opération", "Lancer des cailloux sur une cible", "Échouer deux fois de suite"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0519",
        "question": "Que signifie « jeter l'argent par les fenêtres » ?",
        "options": ["Dépenser follement et gaspiller ses ressources sans compter", "Donner de l'argent aux passants dans la rue", "Investir dans l'immobilier"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0520",
        "question": "Que signifie le proverbe « Mieux vaut prévenir que guérir » ?",
        "options": ["Il est plus sage et prudent d'éviter un mal que d'avoir à y remédier", "Les hôpitaux sont trop coûteux", "Les médicaments sont inefficaces"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0521",
        "question": "Que signifie l'expression « toucher du bois » ?",
        "options": ["Faire un geste superstitieux pour conjurer le mauvais sort et préserver la chance", "Travailler dans la menuiserie", "Frapper à une porte en bois"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0522",
        "question": "Que signifie « avoir les yeux plus gros que le ventre » ?",
        "options": ["Prendre plus de nourriture ou de responsabilités qu'on ne peut en consommer ou assumer", "Avoir des problèmes digestifs", "Regarder avec envie les plats des autres"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0523",
        "question": "Que veut dire « ne pas y aller de main morte » ?",
        "options": ["Agir ou frapper avec une grande vigueur, sans ménagement ni retenue", "Être engourdi par le froid", "Travailler mollement"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0524",
        "question": "Que signifie « prendre la poudre d'escampette » ?",
        "options": ["S'enfuir rapidement ou s'esquiver discrètement pour échapper au danger", "Préparer un remède médical", "Faire un feu d'artifice"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0525",
        "question": "Que signifie « être au bout du rouleau » ?",
        "options": ["Être totalement épuisé physiquement ou moralement, à court de ressources", "Finir un rouleau de parchemin", "Arriver au terme d'un voyage"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0526",
        "question": "Que signifie « mettre la charrue avant les bœufs » ?",
        "options": ["Agir dans le désordre en commençant par ce qui devrait venir après", "Acheter du matériel agricole coûteux", "Faire travailler les bêtes trop vite"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0527",
        "question": "Que signifie « se regarder le nombril » ?",
        "options": ["Être égocentrique, narcissique et ne s'intéresser qu'à sa propre personne", "Pratiquer la méditation orientale", "Avoir mal au ventre"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0528",
        "question": "Que veut dire « tirer sur la corde » ?",
        "options": ["Abuser de ses forces physiques ou pousser une situation jusqu'à la rupture", "Jouer au tir à la corde", "Nouer solidement un paquet"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0529",
        "question": "Que signifie « faire profil bas » ?",
        "options": ["Se montrer discret et effacé pour éviter les reproches ou les conflits", "Poser de profil pour une photographie", "Marcher la tête baissée"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0530",
        "question": "Que signifie le proverbe « Quand le chat n'est pas là, les souris dansent » ?",
        "options": ["En l'absence d'autorité ou de surveillance, les subordonnés profitent de leur liberté sans contrainte", "Les chats dorment la nuit", "Les rongeurs aiment la musique"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0531",
        "question": "Que signifie « avoir un cadavre dans le placard » ?",
        "options": ["Cacher un secret honteux ou compromettant sur son passé", "Conserver des affaires usagées", "Avoir commis un crime"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0532",
        "question": "Que veut dire « avaler des couleuvres » ?",
        "options": ["Supporter patiemment des affronts ou accepter des mensonges sans pouvoir protester", "Manger des reptiles venimeux", "Avoir très mal à la gorge"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0533",
        "question": "Que signifie « mettre de l'huile dans les rouages » ?",
        "options": ["Faciliter les relations et apaiser les tensions pour faire fonctionner un système", "Graisser une bicyclette", "Augmenter les impôts"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0534",
        "question": "Que signifie « noyer le poisson » ?",
        "options": ["Créer la confusion et éluder une question embarrassante par un flot de paroles vagues", "Pêcher dans une rivière trouble", "Rater la cuisson d'un poisson"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0535",
        "question": "Que veut dire « rendre gorge » dans le langage judiciaire ou financier ?",
        "options": ["Restituer ce qu'on a acquis par fraude ou rapine", "Vomir après un repas avarié", "Parler sous la torture"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0536",
        "question": "Que signifie « brûler la chandelle par les deux bouts » ?",
        "options": ["Gaspiller sa santé et son énergie par des excès continuels sans repos", "S'éclairer lors d'une panne de courant", "Faire des économies de cire"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_0537",
        "question": "Que signifie « tomber de Charybde en Scylla » ?",
        "options": ["Échapper à un péril pour tomber dans un danger encore plus redoutable", "Naviguer tranquillement en Méditerranée", "Réussir un exploit maritime"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Expressions idiomatiques & Proverbes"
    },

    # --- DIFFICULTÉS & PIÈGES DE LA LANGUE (37 questions: fr_0538 - fr_0574) ---
    {
        "id": "fr_0538",
        "question": "Quelle est la différence entre « compréhensif » et « compréhensible » ?",
        "options": ["Compréhensif qualifie une personne indulgente et bienveillante; compréhensible qualifie ce qui peut être compris", "Compréhensif qualifie un livre clair; compréhensible qualifie un ami gentil", "Les deux s'emploient indifféremment"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0539",
        "question": "Choisissez le mot adéquat : « Ses explications scientifiques étaient parfaitement _____ . »",
        "options": ["compréhensibles", "compréhensives", "comprenantes"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0540",
        "question": "Quelle est la différence entre « perpétuel » et « perpétué » ?",
        "options": ["Perpétuel est un adjectif qui dure toujours; perpétué est le participe du verbe perpétuer (maintenu dans le temps)", "Perpétué s'applique aux baux; perpétuel s'applique aux peines", "Il n'y a aucune différence d'accent"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0541",
        "question": "Quelle est la nuance entre « émigré » et « immigré » ?",
        "options": ["Un émigré a quitté son pays natal; un immigré est venu s'installer dans un pays étranger d'accueil", "Un émigré arrive; un immigré part", "Les deux statuts sont opposés géographiquement"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0542",
        "question": "Quelle est la différence entre « officiel » et « officieux » ?",
        "options": ["Officiel émane d'une autorité reconnue; officieux n'a pas de caractère officiel bien que plausible", "Officieux est légal; officiel est secret", "Ce sont des synonymes stricts"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0543",
        "question": "Choisissez la bonne graphie : « Le gouvernement a démenti cette rumeur par un communiqué _____ . »",
        "options": ["officiel", "officieux", "office"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0544",
        "question": "Quelle est la différence entre « consommer » et « consumer » ?",
        "options": ["Consommer signifie faire usage ou ingérer (de la nourriture, énergie); consumer signifie détruire par le feu ou le chagrin", "Consumer signifie acheter un bien; consommer signifie brûler entièrement", "Ce sont deux variantes orthographiques"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0545",
        "question": "Choisissez le mot adéquat : « Le feu a lentement _____ l'édifice tout entier. »",
        "options": ["consumé", "consommé", "consumer"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0546",
        "question": "Quelle est la différence entre « agonir » et « agoniser » ?",
        "options": ["Agonir signifie accabler d'injures (agonir de bêtises); agoniser signifie être à l'article de la mort", "Agonir signifie mourir; agoniser signifie insulter", "Les deux termes relèvent de la médecine"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0547",
        "question": "Choisissez le verbe adéquat : « Furieux, le conducteur a _____ de reproches l'automobiliste. »",
        "options": ["agoni", "agonisé", "aggloméré"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0548",
        "question": "Quelle est la différence entre « décrépir » et « décrépiter » ?",
        "options": ["Décrépir signifie perdre son crépi; décrépiter signifie produire de petits craquements sous l'effet de la chaleur (le sel dans le feu)", "Décrépir crépite dans l'âtre; décrépiter blanchit un mur", "Ils ont la même conjugaison et le même sens"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0549",
        "question": "Quelle est la nuance entre « notable » et « notoire » ?",
        "options": ["Notable signifie important et digne d'être remarqué; notoire signifie universellement et publiquement connu", "Notable signifie secret; notoire signifie minuscule", "Il s'agit du même adjectif"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0550",
        "question": "Choisissez la bonne formule : « Son incompétence professionnelle est un fait de notoriété _____ . »",
        "options": ["publique (ou 'un fait notoire')", "notable", "notée"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0551",
        "question": "Quelle est la différence entre « vénéneux » et « venimeux » ?",
        "options": ["Vénéneux qualifie une plante ou substance qui contient du poison lorsqu'on l'ingère; venimeux qualifie un animal qui inocule un venin par morsure/piqûre", "Venimeux qualifie un champignon; vénéneux qualifie un serpent", "Les deux s'appliquent indifféremment"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0552",
        "question": "Choisissez le mot exact : « Cette amanite phalloïde est un champignon mortellement _____ . »",
        "options": ["vénéneux", "venimeux", "venant"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0553",
        "question": "Quelle est la différence entre « rustique » et « rustre » ?",
        "options": ["Rustique se rapporte à la campagne ou la simplicité robuste; rustre qualifie une personne grossière, lourde et sans éducation", "Rustique qualifie un voyou; rustre qualifie une maison de bois", "Ce sont des synonymes campagnards"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0554",
        "question": "Choisissez le terme approprié : « Il s'est comporté comme un individu particulièrement _____ et malpoli. »",
        "options": ["rustre", "rustique", "rural"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0555",
        "question": "Quelle est la différence entre « infect » et « infecté » ?",
        "options": ["Infect signifie d'une odeur ou d'une saleté répugnante / détestable; infecté signifie contaminé par des germes pathogènes", "Infect est un médicament; infecté est un parfum doux", "Ils s'appliquent uniquement aux plaies"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0556",
        "question": "Quelle est la différence entre « opprobre » et « opprobreux » ?",
        "options": ["L'opprobre est un nom masculin désignant la honte publique; opprobreux n'existe pas en français correct (on dit 'ignominieux')", "Opprobre est un verbe d'action", "Opprobre est toujours féminin"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0557",
        "question": "Quel genre grammatical a le mot « opprobre » en français ?",
        "options": ["Masculin (un opprobre)", "Féminin (une opprobre)", "Neutre"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0558",
        "question": "Quel genre grammatical a le mot « éloge » ?",
        "options": ["Masculin (un éloge appuyé)", "Féminin (une éloge)", "Les deux selon l'époque"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0559",
        "question": "Quel genre grammatical a le mot « armistice » ?",
        "options": ["Masculin (un armistice historique)", "Féminin (une armistice)", "Féminin pluriel uniquement"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0560",
        "question": "Quel genre grammatical a le mot « alvéole » selon l'Académie ?",
        "options": ["Masculin ou féminin (longtemps masculin : un alvéole, féminin aujourd'hui admis)", "Rigoureusement féminin depuis toujours", "Invariable"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0561",
        "question": "Quel genre grammatical a le mot « pétale » ?",
        "options": ["Masculin (un pétale de rose)", "Féminin (une pétale)", "Pluriel obligatoire"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0562",
        "question": "Quel genre grammatical a le mot « haltère » ?",
        "options": ["Masculin (un haltère lourd)", "Féminin (une haltère)", "Variable"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0563",
        "question": "Quelle est la différence entre « gradation » et « graduation » ?",
        "options": ["La gradation est une progression par degrés (figure de style); la graduation est la division d'une échelle graduée en degrés (thermomètre)", "La gradation s'applique aux thermomètres; la graduation aux poèmes", "Ils ont la même signification mathématique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0564",
        "question": "Choisissez le terme correct : « L'orateur a conclu son discours par une saisissante _____ d'arguments. »",
        "options": ["gradation", "graduation", "gratification"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0565",
        "question": "Quelle est la nuance entre « immiscer » et « s'immiscer » ?",
        "options": ["Le verbe s'emploie presque toujours sous la forme pronominale 's'immiscer' (intervenir sans droit dans les affaires d'autrui)", "Immiscer est un terme de cuisine", "S'immiscer signifie partir en vacances"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0566",
        "question": "Quelle est la différence entre « luxuriant » et « luxurieux » ?",
        "options": ["Luxuriant qualifie une végétation abondante et foisonnante; luxurieux se rapporte à la débauche sexuelle (la luxure)", "Luxuriant qualifie un péché; luxurieux qualifie une jungle", "Ce sont des synonymes de riche"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0567",
        "question": "Choisissez l'adjectif exact : « La forêt tropicale présentait une végétation _____ . »",
        "options": ["luxuriante", "luxurieuse", "luxueuse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0568",
        "question": "Quelle est la différence entre « oiseux » et « oisif » ?",
        "options": ["Oiseux qualifie ce qui est inutile, sans portée ou stérile (des propos oiseux); oisif qualifie une personne qui n'a pas d'occupation ou ne travaille pas", "Oiseux qualifie un paresseux; oisif qualifie un mot inutile", "Ils se rapportent tous deux aux oiseaux"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0569",
        "question": "Choisissez le mot adéquat : « Il est tout à fait _____ de rouvrir ce débat déjà tranché. »",
        "options": ["oiseux", "oisif", "oiseau"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0570",
        "question": "Quelle est la différence entre « partiteur » et « partitif » ?",
        "options": ["Partitif est un terme grammatical désignant une quantité indéterminée (du pain, de l'eau); partiteur n'a pas d'usage courant en grammaire", "Partiteur est un adjectif de nombre", "Ce sont deux synonymes parfaits"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0571",
        "question": "Pourquoi la formulation « je m'en rappelle » est-elle critiquée par les puristes ?",
        "options": ["Parce que le pronom 'en' remplace 'de cela', or le verbe se rappeler exige un COD (on doit dire : 'je me le rappelle')", "Parce qu'elle contient un verbe impersonnel", "Parce que c'est un anglicisme"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0572",
        "question": "Quelle est la formulation soignée selon l'usage académique ?",
        "options": ["Je m'en souviens (car le verbe se souvenir se construit avec 'de')", "Je m'en rappelle", "Je me le souviens"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0573",
        "question": "Quelle est la différence entre « acception » et « acceptation » ?",
        "options": ["L'acception est la signification ou le sens précis d'un mot; l'acceptation est le consentement à recevoir ou valider quelque chose", "L'acception est un accord commercial; l'acceptation est un dictionnaire", "Ce sont des mots interchangeables"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_0574",
        "question": "Choisissez la bonne formule : « Dans cette _____ particulière, le mot prend une valeur philosophique. »",
        "options": ["acception", "acceptation", "exception"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },

    # --- LITTÉRATURE & CULTURE LITTÉRAIRE (30 questions: fr_0575 - fr_0604) ---
    {
        "id": "fr_0575",
        "question": "Quel auteur français a écrit le célèbre roman épistolaire « Julie ou la Nouvelle Héloïse » (1761) ?",
        "options": ["Jean-Jacques Rousseau", "Voltaire", "Denis Diderot"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0576",
        "question": "Dans quel ouvrage autobiographique fondateur Jean-Jacques Rousseau promet-il de peindre son portrait sans fard ?",
        "options": ["Les Confessions", "L'Émile", "Du contrat social"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0577",
        "question": "Quel philosophe a écrit le traité politique majeur « Du contrat social » en 1762 ?",
        "options": ["Jean-Jacques Rousseau", "Montesquieu", "Thomas Hobbes"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0578",
        "question": "Quel poète français du Moyen Âge a composé la célèbre « Ballade des pendus » alors qu'il risquait la potence ?",
        "options": ["François Villon", "Chrétien de Troyes", "Guillaume de Machaut"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0579",
        "question": "Qui a écrit les premiers grands romans de la chevalerie arthurienne (« Lancelot ou le Chevalier de la charrette », « Perceval ») ?",
        "options": ["Chrétien de Troyes", "François Villon", "Geoffroy de Villehardouin"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0580",
        "question": "Quel poème épique médiéval du onzième siècle relate le sacrifice héroïque du neveu de Charlemagne à Roncevaux ?",
        "options": ["La Chanson de Roland", "Le Roman de Renart", "Le Roman de la Rose"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0581",
        "question": "Quel ensemble de récits animaliers satiriques médiévaux met en scène le renard rusé et le loup Ysengrin ?",
        "options": ["Le Roman de Renart", "La Chanson de Roland", "Le Livre des Merveilles"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0582",
        "question": "Quel dramaturge a écrit la pièce classique « L'Avare » mettant en scène le personnage d'Harpagon ?",
        "options": ["Molière", "Pierre Corneille", "Jean Racine"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0583",
        "question": "Quel personnage de Molière pousse la détestation de l'hypocrisie mondaine jusqu'à l'extrême dans « Le Misanthrope » ?",
        "options": ["Alceste", "Philinte", "Orgon"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0584",
        "question": "Quelle comédie de Molière ridiculise monsieur Jourdain qui apprend avec ravissement qu'il fait de la prose sans le savoir ?",
        "options": ["Le Bourgeois gentilhomme", "Les Femmes savantes", "Les Précieuses ridicules"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0585",
        "question": "Quel auteur a écrit « Les Caractères ou les Mœurs de ce siècle » (1688), peignant les vanités de la cour ?",
        "options": ["Jean de La Bruyère", "François de La Rochefoucauld", "Nicolas Boileau"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0586",
        "question": "Qui a rédigé le recueil des « Maximes » (1665), affirmant que « nos vertus ne sont, le plus souvent, que des vices déguisés » ?",
        "options": ["François de La Rochefoucauld", "Jean de La Bruyère", "Blaise Pascal"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0587",
        "question": "Quel théoricien classique a rédigé « L'Art poétique » (1674) fixant les règles de la clarté et de la versification ?",
        "options": ["Nicolas Boileau", "Jean Racine", "Pierre Corneille"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0588",
        "question": "Quel célèbre vers de Boileau résume l'exigence de clarté de la langue classique française ?",
        "options": ["« Ce que l'on conçoit bien s'énonce clairement »", "« Science sans conscience n'est que ruine de l'âme »", "« Cueillez dès aujourd'hui les roses de la vie »"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0589",
        "question": "À quel écrivain de la Renaissance doit-on la formule « Science sans conscience n'est que ruine de l'âme » (Pantagruel) ?",
        "options": ["François Rabelais", "Michel de Montaigne", "Pierre de Ronsard"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0590",
        "question": "Quel poète a écrit le célèbre sonnet commençant par « Mignonne, allons voir si la rose » ?",
        "options": ["Pierre de Ronsard", "Joachim du Bellay", "Théodore de Bèze"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0591",
        "question": "Quel poème célèbre de Joachim du Bellay commence par « Heureux qui, comme Ulysse, a fait un beau voyage » ?",
        "options": ["Sonnet 31 des Regrets", "La Deffence et Illustration", "L'Olive"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0592",
        "question": "Quel est le manifeste fondateur rédigé par Joachim du Bellay en 1549 pour défendre la langue française ?",
        "options": ["La Deffence, et Illustration de la Langue Francoyse", "L'Art poétique", "Les Tragi-comédies"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0593",
        "question": "Qui a écrit le chef-d'œuvre du roman réaliste psychologique « Le Rouge et le Noir » (1830) mettant en scène Julien Sorel ?",
        "options": ["Stendhal (Henri Beyle)", "Honoré de Balzac", "Prosper Mérimée"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0594",
        "question": "Quel autre grand roman de Stendhal raconte les aventures de Fabrice del Dongo à la cour de Parme ?",
        "options": ["La Chartreuse de Parme", "Lucien Leuwen", "Armance"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0595",
        "question": "Quel écrivain a créé le personnage mythique de la bohémienne « Carmen », adaptée plus tard en opéra par Georges Bizet ?",
        "options": ["Prosper Mérimée", "Théophile Gautier", "Alexandre Dumas fils"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0596",
        "question": "Quel auteur a écrit « La Dame aux camélias » (1848), qui inspira l'opéra La Traviata de Verdi ?",
        "options": ["Alexandre Dumas fils", "Alexandre Dumas père", "Alfred de Musset"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0597",
        "question": "Quel auteur romantique a rédigé les « Mémoires d'Outre-Tombe », témoignage monumental sur son époque ?",
        "options": ["François-René de Chateaubriand", "Benjamin Constant", "Alphonse de Lamartine"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0598",
        "question": "Qui a écrit la pièce révolutionnaire « Le Mariage de Figaro » dont les répliques annonçaient la Révolution française ?",
        "options": ["Beaumarchais", "Marivaux", "Voltaire"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0599",
        "question": "Quelle dramaturge et comédienne a écrit la pièce « Le Jeu de l'amour et du hasard » en 1730 ?",
        "options": ["Marivaux (Pierre Carlet de Chamblain de Marivaux)", "Beaumarchais", "Dancourt"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0600",
        "question": "Comment appelle-t-on le jeu subtil et raffiné du langage amoureux caractéristique des comédies de Marivaux ?",
        "options": ["Le marivaudage", "Le libertinage", "La préciosité"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0601",
        "question": "Qui a écrit le chef-d'œuvre de la tragédie grecque en vers français « Andromaque » (1667) ?",
        "options": ["Jean Racine", "Pierre Corneille", "Molière"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0602",
        "question": "Quel écrivain français du vingtième siècle a obtenu le Prix Nobel de littérature en 1957 pour ses écrits humanistes ?",
        "options": ["Albert Camus", "Jean-Paul Sartre", "François Mauriac"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0603",
        "question": "Quel écrivain a écrit le célèbre roman psychologique et catholique « Thérèse Desqueyroux » (1927) ?",
        "options": ["François Mauriac", "Georges Bernanos", "Julien Green"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0604",
        "question": "Quel écrivain a écrit « Journal d'un curé de campagne » et « Sous le soleil de Satan » ?",
        "options": ["Georges Bernanos", "François Mauriac", "Paul Claudel"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },

    # --- FIGURES DE STYLE & RHÉTORIQUE (30 questions: fr_0605 - fr_0634) ---
    {
        "id": "fr_0605",
        "question": "Quelle figure de style caractérise l'expression « une vérité de La Palice » (ou lapalissade) ?",
        "options": ["L'affirmation naïve d'une évidence éclatante et tautologique (ex: 'Un quart d'heure avant sa mort, il était encore en vie')", "Une métaphore complexe", "Un oxymore poétique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0606",
        "question": "Quelle figure consiste à répéter la même idée sous des formes grammaticales différentes sans apporter d'information nouvelle ?",
        "options": ["La tautologie (ex: 'Monter en haut', 'Un sou est un sou')", "Le chiasme", "L'anacoluthe"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0607",
        "question": "Dans « Mourir pour des idées, l'idée est excellente » (Georges Brassens), quelle figure de pensée ironique est mise en avant ?",
        "options": ["L'ironie et le paradoxe satirique", "L'éloge dithyrambique pur", "L'allitération tragique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0608",
        "question": "Quelle figure consiste à imiter phonétiquement un bruit par un mot (ex: « tic-tac », « frou-frou ») ?",
        "options": ["L'onomatopée", "L'allitération", "L'assonance"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0609",
        "question": "Quelle figure consiste à rapprocher deux mots dont les sonorités sont très proches mais les sens différents (ex: « Qui se ressemble s'assemble ») ?",
        "options": ["La paronomase", "Le pléonasme", "Le zeugma"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0610",
        "question": "Dans le vers « Je vis, je meurs ; je me brûle et me noie » (Louise Labé), quelle figure multiplie les contrastes ?",
        "options": ["L'antithèse multiple", "L'hyperbole pure", "La périphrase"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0611",
        "question": "Quelle figure consiste à feindre d'abandonner une décision à son interlocuteur ou à ses juges ?",
        "options": ["L'épitrope", "La prétérition", "L'hypallage"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0612",
        "question": "Quelle figure consiste à accumuler des détails pour donner l'impression d'un tableau complet et vivant d'une scène ?",
        "options": ["L'hypotypose", "L'ellipse", "L'oxymore"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0613",
        "question": "Quelle figure consiste à reprendre un terme en lui donnant un sens différent ou enrichi dans la même phrase ?",
        "options": ["L'antanaclase (ex: 'Le cœur a ses raisons que la raison ne connaît point')", "Le zeugma", "La synesthésie"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0614",
        "question": "Dans la célèbre formule de Pascal « Le cœur a ses raisons que la raison ne connaît point », quelle figure joue sur le mot 'raison' ?",
        "options": ["L'antanaclase (ou polyptote sémantique)", "L'hyperbole", "L'anaphore"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0615",
        "question": "Quelle figure consiste à employer le même mot sous plusieurs formes grammaticales différentes (ex: « Tel est pris qui croyait prendre ») ?",
        "options": ["Le polyptote", "L'antanaclase", "La métonymie"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0616",
        "question": "Quelle figure consiste à insérer une remarque explicative ou émotionnelle au milieu d'une phrase qui s'interrompt ?",
        "options": ["La parenthèse (ou épanorthose)", "L'asyndète", "Le chiasme"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0617",
        "question": "Quelle figure consiste à corriger immédiatement ce que l'on vient de dire pour lui donner plus de force ou d'exactitude ?",
        "options": ["L'épanorthose (ex: 'C'est un travail bien fait, ou plutôt un chef-d'œuvre !')", "L'anaphore", "La prétérition"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0618",
        "question": "Dans « Rome enfin que je hais parce qu'elle t'honore ! » (Camille dans Horace), quel sentiment tragique domine le discours ?",
        "options": ["L'imprécation véhémente", "La flatterie courtisane", "La supplication larmoyante"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0619",
        "question": "Quelle figure consiste à formuler des souhaits de malheur ou de malédiction contre quelqu'un ?",
        "options": ["L'imprécation", "L'éloge", "La déprécation"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0620",
        "question": "Comment appelle-t-on le procédé théâtral où un personnage parle pour lui-même sans que les autres personnages soient censés l'entendre ?",
        "options": ["L'aparté", "La tirade", "La stichomythie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0621",
        "question": "Comment appelle-t-on un dialogue théâtral très rapide où les répliques se succèdent vers à vers ou mot à mot ?",
        "options": ["La stichomythie", "La tirade", "Le monologue"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0622",
        "question": "Comment appelle-t-on une très longue réplique ininterrompue prononcée par un personnage de théâtre devant d'autres ?",
        "options": ["Une tirade", "Un aparté", "Une didascalie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0623",
        "question": "Comment appelle-t-on les indications scéniques données par l'auteur (gestes, tons, décors) dans le texte théâtral ?",
        "options": ["Les didascalies", "Les stichomythies", "Les tirades"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0624",
        "question": "Dans « Ô vieillesse ennemie ! N'ai-je donc tant vécu que pour cette infamie ? » (Don Diègue), quelle figure est employée en ouverture ?",
        "options": ["L'apostrophe pathétique", "L'anacoluthe", "La litote"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0625",
        "question": "Quelle figure consiste à inverser la conclusion attendue d'un raisonnement pour produire un effet comique ou satirique ?",
        "options": ["L'effet de chute (ou pointe)", "Le chiasme", "Le pléonasme"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0626",
        "question": "Quelle figure consiste à désigner une institution par le lieu où elle siège (ex: « L'Élysée a communiqué... ») ?",
        "options": ["La métonymie topographique", "L'oxymore", "L'allégorie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0627",
        "question": "Quelle figure consiste à désigner les œuvres par le nom de leur créateur (ex: « Lire un Balzac ») ?",
        "options": ["La métonymie de l'auteur pour l'œuvre", "La synecdoque de matière", "La personnification"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0628",
        "question": "Dans « C'est un roc ! C'est un pic ! C'est un cap ! Que dis-je, c'est un cap ? C'est une péninsule ! », quelle figure rythme la tirade du nez ?",
        "options": ["La gradation ascendante et l'hyperbole", "La litote et l'euphémisme", "L'ellipse et l'asyndète"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0629",
        "question": "Quelle figure consiste à répéter un mot en l'encadrant par d'autres pour insister sur sa valeur (schéma A... B... A) ?",
        "options": ["L'épanadiplose", "L'anaphore", "L'aposiopèse"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0630",
        "question": "Quelle figure consiste à dissimuler une attaque perfide sous les dehors d'un compliment appuyé ?",
        "options": ["L'astéisme", "L'anacoluthe", "La litote"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0631",
        "question": "Quelle figure consiste à louer quelqu'un en feignant de lui reprocher quelque chose d'honorable ?",
        "options": ["L'astéisme bienveillant", "L'insulte cachée", "Le pléonasme"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0632",
        "question": "Quelle figure rhétorique consiste à concéder un point secondaire à son adversaire pour mieux anéantir sa thèse principale ?",
        "options": ["La concession oratoire", "La réfutation absolue", "La dénégation totale"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0633",
        "question": "Dans le syllogisme classique « Tous les hommes sont mortels ; or Socrate est un homme ; donc Socrate est mortel », comment s'appelle la première proposition ?",
        "options": ["La majeure", "La mineure", "La conclusion"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0634",
        "question": "Comment s'appelle la deuxième proposition d'un syllogisme (« Or Socrate est un homme ») ?",
        "options": ["La mineure", "La majeure", "L'hypothèse"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },

    # --- VOCABULAIRE & REGISTRES DE LANGUE (30 questions: fr_0635 - fr_0664) ---
    {
        "id": "fr_0635",
        "question": "Que signifie le mot soutenu « parangon » (ex: un parangon de vertu) ?",
        "options": ["Un modèle exemplaire et parachevé d'une qualité", "Un monstre mythologique", "Une punition publique"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0636",
        "question": "Que signifie l'adjectif « pusillanime » ?",
        "options": ["Qui manque d'audace, craintif et timide face aux difficultés", "Féroce et sanguinaire", "Généreux et charitable"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0637",
        "question": "Que signifie « morigéner » ?",
        "options": ["Réprimander quelqu'un avec sévérité en lui faisant une leçon de morale", "Donner un médicament", "Enterrer avec honneurs"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0638",
        "question": "Quel est le sens de « flagorneur » ?",
        "options": ["Un flatteur servile et hypocrite qui cherche à plaire par intérêt", "Un musicien qui joue du fifre", "Un soldat d'infanterie"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0639",
        "question": "Que qualifie l'adjectif « obsidional » dans « la psychose obsidionale » ?",
        "options": ["Le sentiment d'être assiégé ou encerclé par des ennemis de toutes parts", "La peur des miroirs", "L'amour immodéré des armes"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0640",
        "question": "Que désigne le terme « prévarication » en droit pénal ?",
        "options": ["Le manquement grave d'un fonctionnaire ou magistrat aux devoirs stricts de sa charge", "La falsification d'une signature privée", "Le vol avec violence"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0641",
        "question": "Que signifie l'adjectif « retors » (féminin : retorse) ?",
        "options": ["Plein de ruse, d'astuce malicieuse et difficile à tromper", "Tordu physiquement par accident", "Doux et naïf"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0642",
        "question": "Que qualifie l'adjectif « sémillant » ?",
        "options": ["Vif, alerte, pétillant d'esprit et plein d'entrain", "Lourd et fatigué", "Triste et morose"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0643",
        "question": "Que désigne une « sinécure » ?",
        "options": ["Une situation ou un travail très lucratif qui n'exige aucun effort sérieux", "Une cure médicale thermale", "Une sanction disciplinaire"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0644",
        "question": "Que signifie « subodorer » ?",
        "options": ["Pressentir ou deviner intuitivement quelque chose qui se trame en secret", "Sentir une mauvaise odeur", "Payer discrètement un témoin"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0645",
        "question": "Que signifie « superfétatoire » ?",
        "options": ["Qui s'ajoute inutilement à quelque chose de déjà suffisant; redondant", "Extrêmement rapide", "Parfaitement indispensable"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0646",
        "question": "Que qualifie l'adjectif « truculent » ?",
        "options": ["Haut en couleur, vigoureux, plein de verve pittoresque et de saveur populaire", "Agressif et violent physiquement", "Sombre et glacial"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0647",
        "question": "Que signifie « vétille » dans « s'arrêter à des vétilles » ?",
        "options": ["Chose insignifiante, détail sans importance ou futilité", "Une petite dispute de couple", "Un vêtement ancien"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0648",
        "question": "Que qualifie le terme « vicariant » en médecine ou biologie ?",
        "options": ["Qui remplace ou supplée la fonction d'un autre organe déficient", "Qui détruit les cellules", "Héréditaire"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0649",
        "question": "Quel mot du registre soutenu correspond au verbe familier « bosser » ?",
        "options": ["Travailler / œuvrer / trimer", "Dormir", "Jouer"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0650",
        "question": "Quel mot du registre familier désigne l'argent en argot traditionnel ?",
        "options": ["Le fric / l'oseille / le pèze", "Le labeur", "L'habit"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0651",
        "question": "Que signifie l'adjectif « zélé » ?",
        "options": ["Qui fait preuve d'un dévouement ardent et d'un empressement enthousiaste pour une tâche", "Froid et indifférent", "Jaloux et envieux"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0652",
        "question": "Que signifie « ataraxie » en philosophie antique ?",
        "options": ["La tranquillité absolue de l'âme exempte de tout trouble ou passion", "L'angoisse de la mort", "La haine des richesses"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0653",
        "question": "Que qualifie l'adjectif « controuvé » ?",
        "options": ["Inventé de toutes pièces et dénué de vérité historique", "Prouvé scientifiquement", "Perdu dans les archives"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0654",
        "question": "Que signifie l'adjectif « désuet » ?",
        "options": ["Qui est tombé hors d'usage avec le temps; vieillot et suranné", "Neuf et moderne", "Dangereux"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0655",
        "question": "Que signifie « émule » dans « faire des émules » ?",
        "options": ["Susciter des imitateurs qui cherchent à égaler ou surpasser quelqu'un", "Créer des ennemis jurés", "Provoquer la faillite"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0656",
        "question": "Que signifie l'adjectif « facétieux » ?",
        "options": ["Qui aime plaisanter avec malice et faire des farces amusantes", "Extrêmement sérieux et sévère", "Paresseux"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0657",
        "question": "Que désigne une « glose » dans un manuscrit ?",
        "options": ["Une note explicative ou commentaire rédigé dans la marge d'un texte", "Une reliure en cuir précieux", "Une signature officielle"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0658",
        "question": "Que signifie « hâbleur » ?",
        "options": ["Qui se vante avec exubérance et raconte des récits exagérés ou imaginaires", "Très silencieux et modeste", "Habile de ses mains"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0659",
        "question": "Que signifie l'adjectif « inconséquent » ?",
        "options": ["Qui agit en contradiction avec ses principes ou sans mesurer les répercussions de ses actes", "Qui n'a aucune importance", "Parfaitement logique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0660",
        "question": "Que désigne un « laquais » au sens figuré ?",
        "options": ["Un individu servile, obséquieux et soumis au bon vouloir d'un maître", "Un garde du corps d'élite", "Un artiste talentueux"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0661",
        "question": "Que qualifie l'adjectif « marcescent » en botanique ?",
        "options": ["Qui se flétrit sur la plante sans s'en détacher durant l'hiver (comme certaines feuilles de chêne)", "Qui fleurit deux fois par an", "Vénéneux au toucher"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0662",
        "question": "Que signifie « népotisme » ?",
        "options": ["L'abus qu'un dirigeant fait de son autorité pour accorder faveurs et emplois aux membres de sa famille", "La haine des enfants", "Le culte des empereurs"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0663",
        "question": "Que signifie « opprobre » ?",
        "options": ["Très grand déshonneur ou honte publique infligée par l'opinion", "Récompense militaire solennelle", "Amitié sincère et durable"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0664",
        "question": "Que qualifie l'adjectif « pérenne » ?",
        "options": ["Qui dure indéfiniment ou pendant un très long espace de temps", "Éphémère et fugace", "Très fragile"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },

    # --- GRAMMAIRE & SYNTAXE (30 questions: fr_0665 - fr_0694) ---
    {
        "id": "fr_0665",
        "question": "Dans « Elles se sont _____ compte de leurs bévues », quelle est la forme correcte ?",
        "options": ["rendu (l'expression figée 'se rendre compte' est invariable)", "rendues", "rendus"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0666",
        "question": "Dans « Les promesses qu'elle a _____ tenues », quel est l'accord du participe « promises » ?",
        "options": ["faites / promises : accord avec 'Les promesses' COD placé avant", "invariable", "au masculin"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0667",
        "question": "Dans « Des trois cents kilomètres qu'il a _____ », comment s'accorde « courir » ?",
        "options": ["couru (invariable car 'trois cents kilomètres' est un complément de mesure, non un COD)", "courus", "courue"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0668",
        "question": "Dans « Les dangers qu'il a _____ lors de cette aventure », quel est l'accord de « courir » transitif direct ?",
        "options": ["courus (ici 'courir des dangers' a un vrai COD placé avant)", "couru", "courue"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0669",
        "question": "Quelle phrase est correctement accordée avec le participe passé de « devoir » ?",
        "options": ["J'ai remboursé toutes les sommes que j'ai dues.", "J'ai remboursé toutes les sommes que j'ai dû (sous-entendu : dû rembourser).", "Les deux s'emploient selon que le verbe à l'infinitif est sous-entendu ou non."],
        "answer": 2,
        "difficulty": "expert",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0670",
        "question": "Dans « J'ai fait tous les efforts que j'ai _____ (faire) », comment s'accorde « pu » ?",
        "options": ["pu (invariable car un infinitif 'faire' est sous-entendu après)", "pus", "pues"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0671",
        "question": "Quelle est la forme correcte : « Elle est l'une des personnes qui _____ le mieux ce dossier » ?",
        "options": ["connaissent (le relatif 'qui' a pour antécédent le pluriel 'des personnes')", "connaît", "connaisse"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0672",
        "question": "Dans « C'est l'un et l'autre qui _____ raison », comment s'accorde le verbe ?",
        "options": ["ont (accord au pluriel avec 'l'un et l'autre')", "a", "avaient été"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0673",
        "question": "Dans « Ni l'un ni l'autre n'_____ venu », si un seul des deux pouvait venir (ex: élection), quel est l'accord ?",
        "options": ["est (accord au singulier quand l'action ne peut concerner qu'un seul sujet)", "sont", "étaient"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0674",
        "question": "Quelle phrase montre l'emploi du subjonctif après un superlatif relatif ?",
        "options": ["C'est le plus bel hommage qu'on puisse lui rendre.", "C'est le plus bel hommage qu'on peut lui rendre.", "C'est le plus bel hommage qu'on pourra lui rendre."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0675",
        "question": "Quelle est la fonction grammaticale de « en chantant » dans « Elle travaille en chantant » ?",
        "options": ["Gérondif, complément circonstanciel de manière", "Participe présent épithète", "Verbe principal à l'indicatif"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0676",
        "question": "Quelle est la règle pour qu'un gérondif soit correctement construit en syntaxe classique ?",
        "options": ["Le gérondif doit obligatoirement avoir le même sujet que le verbe principal de la proposition", "Il peut avoir n'importe quel sujet", "Il doit toujours être placé au début de la phrase"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0677",
        "question": "Quel problème syntaxique présente la phrase : « En sortant du bureau, la pluie a surpris Paul » ?",
        "options": ["Un gérondif fautif sans sujet logique (ce n'est pas la pluie qui sortait du bureau)", "Une faute de temps verbal", "Un accord pluriel erroné"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0678",
        "question": "Comment corriger élégamment la phrase précédente ?",
        "options": ["En sortant du bureau, Paul a été surpris par la pluie.", "La pluie en sortant a surpris Paul.", "En sortant, la pluie mouillait Paul."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0679",
        "question": "Dans « Vivre, c'est lutter », quelle est la fonction de « Vivre » ?",
        "options": ["Infinitif employé comme sujet de la proposition", "Complément d'objet direct", "Complément circonstanciel"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0680",
        "question": "Quelle proposition est une proposition subordonnée infinitive véritable ?",
        "options": ["J'entends les oiseaux chanter (les oiseaux est le sujet propre de l'infinitif chanter)", "Je veux partir en voyage", "Il promet de revenir"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0681",
        "question": "Quelle proposition est une proposition participiale ?",
        "options": ["Le repas terminé, chacun regagna sa chambre (sujet propre : 'Le repas')", "En mangeant, nous discutions", "Ayant faim, il mangea"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0682",
        "question": "Quelle est la forme du verbe « résoudre » au passé simple à la troisième personne du singulier ?",
        "options": ["Il résolut", "Il résoudit", "Il résolva"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0683",
        "question": "Quelle est la forme du verbe « moudre » au présent de l'indicatif à la 1re personne du pluriel ?",
        "options": ["Nous moulons", "Nous moudons", "Nous mouderons"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0684",
        "question": "Quelle est la forme du verbe « coudre » au passé simple à la 3e personne du pluriel ?",
        "options": ["Ils cousirent", "Ils coudèrent", "Ils cousèrent"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0685",
        "question": "Quelle est la forme du verbe « peindre » au subjonctif présent à la 1re personne du pluriel ?",
        "options": ["Que nous peignions", "Que nous peindions", "Que nous peignons"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0686",
        "question": "Quelle est la forme du verbe « acquérir » au futur simple à la 1re personne du singulier ?",
        "options": ["J'acquerrai (avec deux 'r')", "J'acquérirai", "J'acquererai"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0687",
        "question": "Quelle est la forme du verbe « courir » au futur simple à la 1re personne du singulier ?",
        "options": ["Je courrai (avec deux 'r')", "Je courirai", "Je courai"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0688",
        "question": "Quelle est la forme du verbe « mourir » au conditionnel présent à la 3e personne du pluriel ?",
        "options": ["Ils mourraient (avec deux 'r')", "Ils mouraient", "Ils mouriraient"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0689",
        "question": "Quelle est la différence entre « ils mouraient » et « ils mourraient » ?",
        "options": ["'Ils mouraient' (un seul 'r') est à l'imparfait; 'ils mourraient' (deux 'r') est au conditionnel présent", "Les deux sont des formes du futur", "C'est une variante suisse"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0690",
        "question": "Quelle est la forme de l'impératif présent du verbe « vouloir » dans les formules de politesse ?",
        "options": ["Veuillez", "Voulez", "Veux"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0691",
        "question": "Dans « Que de temps perdu ! », quelle est la nature de « Que » ?",
        "options": ["Adverbe exclamatif d'intensité", "Pronom relatif", "Conjonction de subordination pure"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0692",
        "question": "Dans « Il mange pour vivre », quelle nuance circonstancielle apporte la préposition « pour » ?",
        "options": ["Le but ou la finalité", "La cause passée", "La concession"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0693",
        "question": "Dans « Il a été puni pour avoir menti », quelle nuance circonstancielle apporte « pour » suivi d'un infinitif passé ?",
        "options": ["La cause de la punition", "Le but visé", "Le temps simultané"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0694",
        "question": "Quelle est la fonction de « grand » dans « Il est devenu grand » ?",
        "options": ["Attribut du sujet par l'intermédiaire du verbe d'état 'devenir'", "Épithète liée", "Complément d'objet direct"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },

    # --- ORTHOGRAPHE & ACCORDS (30 questions: fr_0695 - fr_0724) ---
    {
        "id": "fr_0695",
        "question": "Quelle est l'orthographe correcte du mot désignant l'instrument de mesure du temps ?",
        "options": ["Chronomètre", "Chronomêtre", "Cronometre"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0696",
        "question": "Comment s'écrit le mot désignant une substance qui neutralise les poisons ?",
        "options": ["Antidote", "Antidothe", "Antidotte"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0697",
        "question": "Quelle est la graphie exacte de ce mot d'origine arabe désignant un breuvage pharmaceutique ?",
        "options": ["Élixir", "Élixire", "Elxyre"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0698",
        "question": "Quelle est l'orthographe correcte du mot désignant un insecte vert aux pattes antérieures ravisseuses ?",
        "options": ["Mante religieuse", "Mante-religieuse", "Mante réligieuse"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0699",
        "question": "Quelle est la bonne orthographe du mot désignant un repas froid servi sous forme de comptoir ?",
        "options": ["Buffet", "Buffey", "Bufet"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0700",
        "question": "Quelle est la bonne graphie du mot désignant un lieu où l'on dépose des manuscrits sacrés ?",
        "options": ["Sanctuaire", "Sanctuair", "Santuère"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0701",
        "question": "Quelle phrase est correctement accordée pour un adjectif composé de deux adjectifs de couleur unie ?",
        "options": ["Des yeux bleu-vert (invariable avec trait d'union)", "Des yeux bleus-verts", "Des yeux bleus-vert"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0702",
        "question": "Quelle phrase montre l'accord de deux couleurs alternées par des rayures ?",
        "options": ["Des drapeaux bleu, blanc, rouge (chaque drapeau a les trois couleurs : singulier)", "Des drapeaux bleus, blancs, rouges (certains sont bleus, d'autres blancs...)", "Les deux règles sont valides selon le sens visé."],
        "answer": 2,
        "difficulty": "expert",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0703",
        "question": "Quelle est la graphie correcte de ce mot comportant deux consonnes doubles ?",
        "options": ["Embarras", "Embaras", "Enbarras"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0704",
        "question": "Comment s'écrit le mot désignant une petite rue étroite sans issue ?",
        "options": ["Impasse", "Impase", "Inpasse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0705",
        "question": "Quel est le pluriel du mot composé « un timbre-poste » ?",
        "options": ["Des timbres-poste (timbres destinés à la poste : 'poste' reste singulier)", "Des timbres-postes", "Des timbre-postes"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0706",
        "question": "Quel est le pluriel de « une pause-café » ?",
        "options": ["Des pauses-café (pauses pour prendre du café : singulier)", "Des pauses-cafés", "Des pause-cafés"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0707",
        "question": "Quelle est la graphie exacte de ce mot d'origine latine désignant le fait de marcher la nuit en dormant ?",
        "options": ["Somnambulisme", "Sonambulisme", "Somnambulissme"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0708",
        "question": "Quelle est l'orthographe correcte du mot désignant un appareil de projection vidéo ?",
        "options": ["Projecteur", "Projecteur", "Projetcteur"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0709",
        "question": "Comment s'orthographie le mot désignant la disparition totale d'une espèce animale ?",
        "options": ["Extinction", "Extinsion", "Extintion"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0710",
        "question": "Quelle est la bonne orthographe du mot désignant une plante dont on mange la fleur comestible ?",
        "options": ["Artichaut", "Articho", "Artichaud"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0711",
        "question": "Quelle est l'orthographe correcte de l'adjectif dérivé de « malicieux » au féminin ?",
        "options": ["Malicieuse", "Malicieusse", "Malicieuce"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0712",
        "question": "Quelle est la graphie correcte du féminin de « vengeur » ?",
        "options": ["Vengeresse", "Vengeuse", "Vengeure"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0713",
        "question": "Quelle est la graphie correcte du féminin de « enchanteur » ?",
        "options": ["Enchanteresse", "Enchanteuse", "Enchanteure"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0714",
        "question": "Quelle est la graphie correcte du féminin de « demandeur » en justice ?",
        "options": ["Demanderesse (devant le tribunal)", "Demandeuse (dans l'usage courant)", "Les deux selon le contexte juridique ou familier."],
        "answer": 2,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0715",
        "question": "Quel est le féminin de « serviteur » ?",
        "options": ["Servante", "Serviteuse", "Servitrice"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0716",
        "question": "Quelle phrase est correctement orthographiée avec « sans » et l'accord du nom ?",
        "options": ["Un homme sans scrupules (le scrupule est pluriel par nature quand on en manque)", "Un homme sans scrupule", "Les deux sont admis selon l'intention de l'auteur."],
        "answer": 2,
        "difficulty": "expert",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0717",
        "question": "Dans « Une nuit sans lune », pourquoi « lune » reste-t-il au singulier ?",
        "options": ["Parce qu'il n'existe qu'une seule lune dans le ciel terrestre", "Parce que sans exige toujours le singulier", "C'est un nom propre sans pluriel"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0718",
        "question": "Dans « Une nuit sans étoiles », pourquoi « étoiles » prend-il la marque du pluriel ?",
        "options": ["Parce que le ciel en compte normalement une multitude", "C'est une exception obligatoire", "Étoile n'a pas de singulier"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0719",
        "question": "Quelle est l'orthographe correcte du mot désignant un ensemble de règles ou prescriptions ?",
        "options": ["Règlement", "Règlemant", "Réglement"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0720",
        "question": "Quelle est la graphie exacte de ce mot d'origine latine désignant le chef d'un clan ?",
        "options": ["Patriarche", "Patriarce", "Patriarke"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0721",
        "question": "Quelle est l'orthographe correcte du mot désignant un lieu où l'on cultive des légumes ?",
        "options": ["Potager", "Pottager", "Potagé"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0722",
        "question": "Comment s'écrit le mot désignant une personne qui habite le même quartier ?",
        "options": ["Voisin", "Voissin", "Voisen"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0723",
        "question": "Quelle est la bonne orthographe de l'adjectif dans : « Des déclarations _____ » ?",
        "options": ["contradictoires", "contradictoirs", "contradictrices"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0724",
        "question": "Quelle est la graphie exacte du mot désignant le repos hebdomadaire du travail ?",
        "options": ["Dimanche", "Demanche", "Dimanshe"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },

    # --- COMPÉTENCES DE COMMUNICATION (26 questions: fr_0725 - fr_0750) ---
    {
        "id": "fr_0725",
        "question": "Dans la résolution de désaccords, que désigne « le triangle dramatique de Karpman » ?",
        "options": ["Le jeu psychologique relationnel oscillant entre trois rôles : Victime, Persécuteur et Sauveteur", "Un organigramme pyramidal d'entreprise", "Une méthode de calcul des coûts"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0726",
        "question": "Comment sortir sainement du triangle de Karpman lors d'un différend ?",
        "options": ["Refuser d'endosser ces rôles en adoptant une communication adulte, factuelle et responsabilisante", "Jouer le rôle du persécuteur pour dominer l'autre", "Se victimiser en public"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0727",
        "question": "Quelle attitude est préconisée face à une critique constructive justifiée d'un supérieur hiérarchique ?",
        "options": ["Remercier pour le retour, reconnaître les faits sans justification excessive et proposer des pistes d'amélioration", "Nier en bloc toute responsabilité", "Bouder pendant une semaine"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0728",
        "question": "Que permet la technique du « brouillard » (fogging) face à une critique agressive et injuste ?",
        "options": ["Reconnaître la part de vérité possible ou le ressenti de l'autre sans pour autant accepter le reproche global", "Insulter l'autre en retour", "Simuler la surdité"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0729",
        "question": "Dans une communication écrite professionnelle, qu'évite l'utilisation d'une mise en page avec des puces (bullet points) ?",
        "options": ["La surcharge cognitive et la perte d'informations cruciales dans de longs blocs de texte denses", "La lecture du message", "La conformité aux normes"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0730",
        "question": "Pourquoi est-il capital de clarifier la décision finale (qui décide quoi et pour quand) à la fin d'une réunion ?",
        "options": ["Pour garantir l'imputabilité, l'exécution des actions et éviter l'inaction collective", "Pour pouvoir punir les retardataires", "Pour faire durer la séance"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0731",
        "question": "Que désigne « l'écoute flottante » dans le contexte d'un entretien exploratoire ?",
        "options": ["Une attention bienveillante sans idée préconçue permettant d'accueillir l'inattendu du discours", "Ne pas écouter son interlocuteur", "Écouter de la musique en travaillant"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0732",
        "question": "Lors d'une prise de parole face à un public hostile, quelle est la première étape indispensable ?",
        "options": ["Reconnaître et légitimer leur émotion ou leur préoccupation avant de développer ses arguments", "Parler plus fort pour couvrir les protestations", "Quitter la salle immédiatement"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0733",
        "question": "Que favorise la pratique du « feedback sandwich » (positif - axe d'amélioration - encouragement final) ?",
        "options": ["Atténuer la brutalité de la critique et préserver la motivation tout en indiquant le point à corriger", "Noyer complètement le problème réel", "Manger pendant les réunions"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0734",
        "question": "Quelle est la limite souvent reprochée à la technique du feedback sandwich par les spécialistes actuels ?",
        "options": ["Elle peut paraître hypocrite et diluer le message central qui perd de sa netteté", "Elle prend trop de temps", "Elle blesse toujours mortellement l'employé"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0735",
        "question": "Quel principe régit le modèle de communication « radicale franchise » (Radical Candor de Kim Scott) ?",
        "options": ["Prendre soin personnellement de l'autre tout en le défiant directement avec franchise sur son travail", "Critiquer violemment sans aucune compassion", "Ne dire que des compliments hypocrites"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0736",
        "question": "Dans le travail d'équipe, qu'appelle-t-on la « sécurité psychologique » théorisée par Amy Edmondson à Harvard ?",
        "options": ["Le climat de confiance où chacun peut s'exprimer, poser des questions et admettre des erreurs sans crainte d'être humilié", "L'installation de caméras de surveillance au bureau", "L'interdiction de tout débat contradictoire"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0737",
        "question": "Quel comportement d'un manager détruit le plus rapidement la sécurité psychologique de son équipe ?",
        "options": ["Blâmer et ridiculiser publiquement un collaborateur qui a reconnu une erreur", "Donner des objectifs clairs et ambitieux", "Organiser des réunions régulières"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0738",
        "question": "Pourquoi la communication par e-mail est-elle plus sujette aux interprétations hostiles involontaires (effet de négativité) ?",
        "options": ["Parce que l'écrit est privé des signaux non verbaux (ton de la voix, sourire, regard) qui adoucissent le propos", "Parce que les serveurs informatiques sont froids", "Parce que personne ne sait lire correctement"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0739",
        "question": "Quelle précaution permet de neutraliser le biais de négativité dans un courriel professionnel ?",
        "options": ["Ajouter une formule chaleureuse en ouverture et expliciter ses intentions bienveillantes", "Mettre des points d'exclamation partout", "Écrire en caractères gras"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0740",
        "question": "Dans une négociation de contrat, que désigne la « concession conditionnelle » ?",
        "options": ["N'accorder un avantage que si l'autre partie offre une contrepartie équivalente en échange (« Si vous acceptez X, je peux faire Y »)", "Céder gratuitement sur tous les points", "Refuser toute modification"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0741",
        "question": "Que signifie « faire une concession unilatérale » en négociation ?",
        "options": ["Céder sur un point sans rien obtenir en retour, ce qui affaiblit sa position", "Gagner la négociation d'un coup", "Imposer sa volonté sans compromis"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0742",
        "question": "Quel est le danger de répondre immédiatement du tac au tac lors d'une provocation en réunion ?",
        "options": ["Réagir sous le coup de l'émotion et tomber dans le piège de l'escalade conflictuelle", "Paraître trop intelligent", "Faire rire la salle"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0743",
        "question": "Quelle question permet de reprendre la maîtrise d'un échange face à un interlocuteur agressif ?",
        "options": ["« Qu'est-ce qui vous fait penser cela exactement ? » (demande de clarification posée calmement)", "« Pour qui vous prenez-vous pour me parler ainsi ? »", "« Taisez-vous immédiatement ! »"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0744",
        "question": "Que désigne la technique rhétorique du « cadrage » (framing) d'un sujet ?",
        "options": ["La façon dont un problème est présenté pour orienter la manière dont il sera perçu et débattu", "L'encadrement d'un diplôme au mur", "L'interdiction de parler d'argent"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0745",
        "question": "Qu'appelle-t-on le « recadrage positif » dans une situation d'échec de projet ?",
        "options": ["Analyser l'incident comme une opportunité d'apprentissage et d'amélioration continue", "Faire comme si de rien n'était", "Remplacer toute l'équipe"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0746",
        "question": "Dans la présentation d'une proposition commerciale, quel est le bénéfice d'exposer d'abord le problème du client avant sa propre solution ?",
        "options": ["Démontrer une compréhension parfaite de ses besoins et créer une urgence d'action", "Faire peur au client pour le manipuler", "Masquer le prix du produit"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0747",
        "question": "Quel élément non verbal renforce le plus la crédibilité d'un orateur debout sur scène ?",
        "options": ["Un ancrage stable sur ses deux pieds, le buste ouvert et les mains libres de mouvements naturels", "Faire les cent pas sans arrêt d'un bout à l'autre de la scène", "Garder les mains enfoncées dans ses poches"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0748",
        "question": "Pourquoi les mouvements parasites (pianoter sur la table, faire tourner un stylo) sont-ils préjudiciables à l'orateur ?",
        "options": ["Parce qu'ils trahissent la nervosité et distraient visuellement l'attention de l'auditoire", "Parce qu'ils cassent le matériel", "Parce que c'est une faute d'orthographe"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0749",
        "question": "Quelle est la fonction d'un « compte rendu de synthèse » après une réunion stratégique ?",
        "options": ["Fixer les décisions actées, consigner les engagements des parties et servir de feuille de route", "Raconter tous les bavardages et plaisanteries de la séance", "Désigner les mauvais élèves de l'équipe"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0750",
        "question": "En communication managériale, que signifie « déléguer avec clarté » ?",
        "options": ["Définir les objectifs attendus, le degré d'autonomie, les moyens alloués et les points d'étape de contrôle", "Se décharger de ses corvées sur un stagiaire sans explications", "Donner un ordre vague sans date limite"],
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

    print(f"Batch 04 appended successfully! Total in french.json: {len(data)}")

if __name__ == '__main__':
    main()
