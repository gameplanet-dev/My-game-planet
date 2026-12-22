# -*- coding: utf-8 -*-
"""
Batch 02: Questions fr_0101 to fr_0300 (200 genuine French questions)
Distribution:
- Vocabulaire & Registres de langue: 40 questions (fr_0101 - fr_0140)
- Figures de style & Rhétorique: 40 questions (fr_0141 - fr_0180)
- Littérature & Culture littéraire: 40 questions (fr_0181 - fr_0220)
- Compétences de communication: 30 questions (fr_0221 - fr_0250)
- Grammaire & Syntaxe: 25 questions (fr_0251 - fr_0275)
- Orthographe & Accords: 25 questions (fr_0276 - fr_0300)
"""

import json

new_questions = [
    # --- VOCABULAIRE & REGISTRES DE LANGUE (40 questions: fr_0101 - fr_0140) ---
    {
        "id": "fr_0101",
        "question": "Que signifie l'adjectif soutenu « éphémère » ?",
        "options": ["Qui ne dure qu'un très court instant; passager", "Éternel et inaltérable", "Extrêmement robuste"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0102",
        "question": "Que signifie le mot soutenu « dichotomie » ?",
        "options": ["Division ou opposition tranchée entre deux éléments contraires", "Accord parfait entre deux personnes", "Instrument de mesure chirurgical"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0103",
        "question": "Quel est le sens de l'adjectif « inexorable » ?",
        "options": ["Qu'on ne peut fléchir, arrêter ou éviter; inéluctable", "Plein de compassion et de pardon", "Facilement réparable"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0104",
        "question": "Que signifie l'adjectif « perspicace » ?",
        "options": ["Doté d'une grande pénétration d'esprit et de discernement", "Facilement influençable et crédule", "Physiquement fatigué"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0105",
        "question": "Que qualifie le mot « obsolète » ?",
        "options": ["Ce qui est périmé, démodé ou tombé en désuétude", "Ce qui est avant-gardiste et futuriste", "Ce qui est interdit par la loi"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0106",
        "question": "Que signifie le mot « péremptoire » dans « une réponse péremptoire » ?",
        "options": ["Qui est tranchant, catégorique et n'admet aucune réplique", "Hésitant et plein de doutes", "Plein d'humour et de légèreté"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0107",
        "question": "Quel est le sens du terme « magnanime » ?",
        "options": ["Généreux, bienveillant et clément envers les faibles ou vaincus", "Mesquin et rancunier", "Très fier et hautain"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0108",
        "question": "Que signifie l'adjectif « pugnace » ?",
        "options": ["Combatif, tenace et qui aime lutter pour défendre ses idées", "Pacifique et timoré", "Maladroit dans ses gestes"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0109",
        "question": "Quelle est la définition exacte du mot « propension » ?",
        "options": ["Tendance naturelle, penchant ou disposition à faire quelque chose", "Répugnance ou dégoût profond", "Position géographique élevée"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0110",
        "question": "Que signifie le verbe soutenu « corroborer » ?",
        "options": ["Confirmer ou appuyer une hypothèse par de nouvelles preuves", "Contredire violemment", "Ralentir l'avancement d'un projet"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0111",
        "question": "Que signifie l'adjectif « indigent » ?",
        "options": ["Qui manque des choses les plus nécessaires; très pauvre", "Difficile à digérer", "Originaire d'un pays lointain"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0112",
        "question": "Que signifie le mot « ubiquité » (ou don d'ubiquité) ?",
        "options": ["Faculté d'être présent en plusieurs lieux simultanément", "Capacité à lire dans les pensées", "Pouvoir de guérir les blessures"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0113",
        "question": "Quel mot du registre familier correspond au mot soutenu « bicyclette » ?",
        "options": ["Vélo / bécane", "Automobile", "Calèche"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0114",
        "question": "Quel mot du registre soutenu correspond au mot courant « peur » ?",
        "options": ["L'effroi / la trépidation / l'appréhension", "La frousse", "La bravoure"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0115",
        "question": "Que signifie l'adjectif « versatile » en français soigné (contrairement à l'anglais 'versatile') ?",
        "options": ["Qui change facilement et rapidement d'opinion; inconstant", "Qui a des talents multiples et variés", "Qui parle plusieurs langues"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0116",
        "question": "Que signifie le terme « panacée » ?",
        "options": ["Remède prétendu universel capable de guérir tous les maux", "Maladie contagieuse rare", "Plante vénéneuse des forêts"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0117",
        "question": "Quel est l'antonyme exact de « belliqueux » ?",
        "options": ["Pacifique", "Agressif", "Armé"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0118",
        "question": "Que signifie l'adjectif « sibyllin » ?",
        "options": ["Dont le sens est obscur, mystérieux ou énigmatique", "Brillant et lumineux", "Très simple et limpide"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0119",
        "question": "Que signifie le nom « acrimonie » ?",
        "options": ["Humeur aigre, mordante et blessante dans les propos", "Douceur et affabilité", "Richesse matérielle excessive"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0120",
        "question": "Quel est le sens de l'adjectif « laconique » ?",
        "options": ["Qui s'exprime en très peu de mots; concis et bref", "Extrêmement bavard et volubile", "Lent et hésitant"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0121",
        "question": "Que signifie « prolixe » ?",
        "options": ["Trop long dans ses discours ou écrits; bavard et diffus", "Très court et condensé", "Rempli de citations latines"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0122",
        "question": "Que désigne le mot « sinécure » ?",
        "options": ["Une charge ou un emploi bien rémunéré n'exigeant presque aucun travail", "Un traitement thermal médical", "Une punition infligée par un juge"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0123",
        "question": "Que signifie « idoine » dans « une solution idoine » ?",
        "options": ["Parfaitement appropriée et adaptée à la situation", "Complètement fausse et inefficace", "Temporaire et fragile"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0124",
        "question": "Que qualifie l'adjectif « pléthorique » ?",
        "options": ["Caractérisé par une abondance ou quantité excessive", "Insuffisant et famélique", "Plein de grâce et de délicatesse"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0125",
        "question": "Que signifie le terme « anathème » dans « jeter l'anathème sur quelqu'un » ?",
        "options": ["Condamner ou réprouver publiquement et avec véhémence", "Faire un éloge dithyrambique", "Offrir un présent royal"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0126",
        "question": "Quel est le sens du nom « outrecuidance » ?",
        "options": ["Confiance excessive en soi; arrogance présomptueuse", "Modestie exemplaire", "Peur panique de l'inconnu"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0127",
        "question": "Que signifie l'adjectif « roboratif » ?",
        "options": ["Qui redonne des forces; fortifiant et substantiel", "Toxique et débilitant", "Drôle et amusant"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0128",
        "question": "Que signifie « tergiverser » ?",
        "options": ["Éviter de répondre nettement, hésiter et user de détours", "Conclure rapidement une négociation", "Chanter faux en public"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0129",
        "question": "Que désigne une « aphonie » ?",
        "options": ["La perte totale ou partielle de la voix", "L'incapacité à entendre les sons", "La peur des espaces clos"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0130",
        "question": "Que signifie le mot « dithyrambique » ?",
        "options": ["Excessivement élogieux et enthousiaste", "Extrêmement critique et diffamatoire", "Triste et mélancolique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0131",
        "question": "Que signifie l'adjectif « marasme » dans « le marasme économique » ?",
        "options": ["Une période de stagnation, d'abattement et de déclin profond", "Une phase d'expansion florissante", "Une guerre civile déclarée"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0132",
        "question": "Que signifie le terme « mansuétude » ?",
        "options": ["Disposition à pardonner généreusement; indulgence bienveillante", "Cruauté implacable", "Paresse intellectuelle"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0133",
        "question": "Quel est le sens de « velléité » ?",
        "options": ["Intention passagère et faible qui n'aboutit pas à une action concrète", "Volonté farouche et inébranlable", "Promesse solennelle sous serment"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0134",
        "question": "Que qualifie l'adjectif « fallacieux » ?",
        "options": ["Ce qui est trompeur, insidieux et destiné à induire en erreur", "Ce qui est infaillible et vrai", "Ce qui est d'une grande valeur financière"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0135",
        "question": "Que signifie « indolent » ?",
        "options": ["Qui agit avec une lenteur nonchalante; paresseux", "Très douloureux et enflammé", "Rapide et précipité"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0136",
        "question": "Que signifie l'adjectif « versatile » quand on parle du caractère d'une personne ?",
        "options": ["Changeant, inconstant et capricieux dans ses opinions", "Polyvalent et compétent dans plusieurs métiers", "Toujours fidèle à ses amis"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0137",
        "question": "Quelle est la définition exacte du mot « fatuité » ?",
        "options": ["Prétention sotte et contentement ridicule de soi-même", "Immense modestie sincère", "Fatigue physique extrême"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0138",
        "question": "Que signifie « bénin » (féminin : bénigne) dans un diagnostic ?",
        "options": ["Sans gravité et sans conséquence dangereuse pour la santé", "Mortel et incurable", "Héréditaire et contagieux"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0139",
        "question": "Quel est le sens du nom « pusillanimité » ?",
        "options": ["Manque de courage, timidité excessive et lâcheté face au danger", "Générosité d'âme", "Curiosité intellectuelle insatiable"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_0140",
        "question": "Que signifie le mot « avatar » dans l'usage français traditionnel ?",
        "options": ["Une métamorphose ou mésaventure / transformation successive", "Une image de profil sur un réseau social", "Un vaisseau spatial d'exploration"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },

    # --- FIGURES DE STYLE & RHÉTORIQUE (40 questions: fr_0141 - fr_0180) ---
    {
        "id": "fr_0141",
        "question": "Quelle figure de style associe deux termes de sens opposés dans une même expression (ex: « une obscure clarté ») ?",
        "options": ["L'oxymore", "L'anaphore", "L'hyperbole"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0142",
        "question": "Dans « Boire un verre », quelle figure de style remplace le contenu par le contenant ?",
        "options": ["La métonymie", "La métaphore", "L'allégorie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0143",
        "question": "Quelle figure consiste à dire moins pour suggérer beaucoup plus (ex: « Va, je ne te hais point » dans Le Cid) ?",
        "options": ["La litote", "L'euphémisme", "L'antiphrase"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0144",
        "question": "Quelle figure de style adoucit une réalité choquante ou brutale (ex: « Il nous a quittés » pour désigner la mort) ?",
        "options": ["L'euphémisme", "La litote", "L'hyperbole"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0145",
        "question": "Quelle figure consiste à répéter le même mot au début de phrases ou de vers successifs ?",
        "options": ["L'anaphore", "L'épiphore", "Le chiasme"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0146",
        "question": "Quelle figure dispose des éléments en croix selon le schéma A-B / B'-A' (ex: « Il faut manger pour vivre et non vivre pour manger ») ?",
        "options": ["Le chiasme", "Le parallélisme", "L'antithèse"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0147",
        "question": "Quelle figure de style consiste en une exagération manifeste destinée à frapper l'esprit (ex: « Je meurs de faim ») ?",
        "options": ["L'hyperbole", "La gradation", "La comparaison"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0148",
        "question": "Quelle figure consiste à affirmer qu'on ne parlera pas d'un sujet tout en l'évoquant clairement ?",
        "options": ["La prétérition (ex: 'Je ne rappellerai pas son retard...')", "L'hypallage", "La prosopopée"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0149",
        "question": "Quelle figure consiste à faire parler une personne absente, un défunt ou une entité inanimée ?",
        "options": ["La prosopopée", "L'apostrophe", "L'allégorie"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0150",
        "question": "Quelle figure attribue à certains mots d'une phrase ce qui convient logiquement à d'autres (ex: « un vieillard marchant d'un pas pensif ») ?",
        "options": ["L'hypallage", "L'anacoluthe", "La synesthésie"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0151",
        "question": "Quelle figure de style est au cœur de l'ironie lorsqu'on dit le contraire de ce que l'on pense (ex: « Quel magnifique temps ! » sous l'orage) ?",
        "options": ["L'antiphrase", "La litote", "L'oxymore"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0152",
        "question": "Quelle figure consiste en une rupture brutale de la construction syntaxique d'une phrase ?",
        "options": ["L'anacoluthe (ex: 'Le nez de Cléopâtre, s'il eût été plus court...')", "L'asyndète", "L'ellipse"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0153",
        "question": "Quelle figure de style associe des sensations relevant de registres sensoriels distincts (ex: « un parfum chaud ») ?",
        "options": ["La synesthésie", "La synecdoque", "La métonymie"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0154",
        "question": "Quelle variété de métonymie utilise la partie pour désigner le tout (ex: « une voile à l'horizon » pour un navire) ?",
        "options": ["La synecdoque", "L'allégorie", "L'antithèse"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0155",
        "question": "Quelle figure consiste à coordonner deux éléments de natures sémantiques dissemblables, souvent l'un abstrait et l'autre concret ?",
        "options": ["L'attelage (ou zeugme / zeugma : 'Il prit du ventre et de l'importance')", "Le pléonasme", "Le chiasme"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0156",
        "question": "Quelle figure consiste à supprimer volontairement les conjonctions de coordination entre des propositions (ex: « Je suis venu, j'ai vu, j'ai vaincu ») ?",
        "options": ["L'asyndète", "La polysyndète", "L'anaphore"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0157",
        "question": "Quelle figure consiste à multiplier délibérément les conjonctions de coordination pour ralentir ou rythmer la phrase ?",
        "options": ["La polysyndète", "L'asyndète", "L'ellipse"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0158",
        "question": "Quelle figure de style oppose fortement deux termes ou deux idées au sein d'une même phrase pour créer un contraste saisissant ?",
        "options": ["L'antithèse", "L'oxymore", "L'hyperbole"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0159",
        "question": "Comment appelle-t-on la succession de termes ordonnés selon une intensité croissante ou décroissante ?",
        "options": ["La gradation (ex: 'Va, cours, vole et nous venge !')", "L'énumération simple", "Le parallélisme"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0160",
        "question": "Dans le vers « Pour qui sont ces serpents qui sifflent sur vos têtes ? » (Racine), quel procédé sonore imite le sifflement ?",
        "options": ["L'allitération en [s]", "L'assonance en [i]", "L'onomatopée pure"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0161",
        "question": "Comment appelle-t-on la répétition de voyelles identiques ou similaires dans une suite de mots poétiques ?",
        "options": ["L'assonance", "L'allitération", "La rime embrassée"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0162",
        "question": "Quelle figure remplace un mot précis par une expression imagée descriptive (ex: « La Ville Lumière » pour Paris) ?",
        "options": ["La périphrase", "La métaphore filée", "L'euphémisme"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0163",
        "question": "Quelle est la différence fondamentale entre la comparaison et la métaphore ?",
        "options": ["La comparaison comporte un outil grammatical explicite (comme, tel que), alors que la métaphore s'en passe", "La métaphore est toujours comique; la comparaison est toujours triste", "La comparaison s'emploie uniquement en prose"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0164",
        "question": "Comment appelle-t-on une métaphore développée et poursuivie sur plusieurs phrases ou strophes ?",
        "options": ["Une métaphore filée", "Un oxymore étendu", "Une périphrase complexe"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0165",
        "question": "Quelle figure consiste à interrompre brusquement une phrase, laissant la pensée inachevée sous le coup de l'émotion ?",
        "options": ["L'aposiopèse (ou réticence)", "L'anaphore", "Le pléonasme"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0166",
        "question": "Dans un discours argumentatif, comment appelle-t-on l'appel aux émotions et à la pitié des auditeurs ?",
        "options": ["Le pathos", "L'ethos", "Le logos"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0167",
        "question": "Dans la rhétorique aristotélicienne, que désigne « l'ethos » de l'orateur ?",
        "options": ["L'image morale, la crédibilité et l'autorité que l'orateur dégage", "La logique mathématique de ses déductions", "La violence de ses attaques"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0168",
        "question": "Quel élément rhétorique désigne l'argumentation rationnelle fondée sur la logique et les faits vérifiables ?",
        "options": ["Le logos", "Le pathos", "L'ethos"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0169",
        "question": "Quelle figure de style consiste à représenter une idée abstraite sous une forme concrète et animée (ex: la Faucheuse pour la Mort) ?",
        "options": ["L'allégorie", "L'hypallage", "L'anaphore"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0170",
        "question": "Quelle figure de style est illustrée par : « L'or de ses cheveux » pour désigner des cheveux blonds ?",
        "options": ["La métaphore in praesentia", "La comparaison littérale", "La synecdoque"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0171",
        "question": "Quelle figure consiste à employer un mot pour un autre en raison d'une relation de cause à effet (ex: « vivre de son travail ») ?",
        "options": ["La métonymie", "L'hyperbole", "L'oxymore"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0172",
        "question": "Quelle figure consiste à adresser la parole avec véhémence à un destinataire présent, absent ou imaginaire (ex: « Ô temps ! suspends ton vol ») ?",
        "options": ["L'apostrophe", "L'anaphore", "La prétérition"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0173",
        "question": "Quelle figure consiste à répéter le même mot ou groupe de mots à la fin de propositions consécutives ?",
        "options": ["L'épiphore", "L'anaphore", "Le chiasme"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0174",
        "question": "Quelle figure consiste à accumuler des mots de même classe grammaticale sans gradation particulière ?",
        "options": ["L'énumération (ou accumulation)", "Le chiasme", "La litote"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0175",
        "question": "Comment appelle-t-on le faux raisonnement logique conçu délibérément pour tromper son interlocuteur ?",
        "options": ["Un sophisme", "Un syllogisme vertueux", "Une tautologie"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0176",
        "question": "Quelle figure de pensée consiste à poser une question n'attendant pas de réponse parce que celle-ci s'impose d'elle-même ?",
        "options": ["La question rhétorique (ou fausse interrogation)", "L'injonction impérative", "L'ellipse de conclusion"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0177",
        "question": "Comment appelle-t-on la répétition inutile d'une même idée en d'autres termes (ex: « monter en haut ») ?",
        "options": ["Un pléonasme", "Un zeugme", "Une hypallage"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0178",
        "question": "Quelle figure désigne l'emploi de consonnes dures ou dissonantes créant une impression désagréable à l'oreille ?",
        "options": ["La cacophonie", "L'euphonie", "L'harmonie imitative"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0179",
        "question": "Quelle figure consiste à inverser l'ordre habituel des mots dans la phrase poétique (ex: « Étroits sont les vaisseaux ») ?",
        "options": ["L'inversion poétique (ou hyperbate)", "Le zeugma", "La prétérition"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_0180",
        "question": "Quelle figure consiste à accorder à une idée abstraite des qualités physiques humaines sans en faire un personnage complet ?",
        "options": ["La personnification", "La métonymie", "La litote"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },

    # --- LITTÉRATURE & CULTURE LITTÉRAIRE (40 questions: fr_0181 - fr_0220) ---
    {
        "id": "fr_0181",
        "question": "Qui est l'auteur du chef-d'œuvre romanesque « Les Misérables » (1862) ?",
        "options": ["Victor Hugo", "Émile Zola", "Gustave Flaubert"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0182",
        "question": "Quelle célèbre tragédie classique de Jean Racine met en scène l'amour coupable d'une reine pour son beau-fils Hippolyte ?",
        "options": ["Phèdre", "Andromaque", "Bérénice"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0183",
        "question": "Qui a écrit la comédie satirique « Le Tartuffe ou l'Imposteur » ?",
        "options": ["Molière (Jean-Baptiste Poquelin)", "Pierre Corneille", "Jean de La Fontaine"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0184",
        "question": "Quel philosophe des Lumières a rédigé le conte philosophique « Candide ou l'Optimisme » ?",
        "options": ["Voltaire", "Jean-Jacques Rousseau", "Denis Diderot"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0185",
        "question": "Quel recueil de poèmes révolutionnaire a valu à Charles Baudelaire un procès pour outrage à la morale publique en 1857 ?",
        "options": ["Les Fleurs du Mal", "Alcools", "Les Illuminations"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0186",
        "question": "Quel roman magistral d'Albert Camus commence par la phrase : « Aujourd'hui, maman est morte. » ?",
        "options": ["L'Étranger", "La Peste", "La Chute"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0187",
        "question": "Qui a écrit le roman réaliste « Madame Bovary » qui provoqua un immense scandale en 1857 ?",
        "options": ["Gustave Flaubert", "Honoré de Balzac", "Guy de Maupassant"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0188",
        "question": "Comment s'intitule la monumentale fresque romanesque en vingt volumes écrite par Émile Zola ?",
        "options": ["Les Rougon-Macquart", "La Comédie humaine", "À la recherche du temps perdu"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0189",
        "question": "Comment s'appelle l'ensemble colossal de romans et nouvelles composé par Honoré de Balzac ?",
        "options": ["La Comédie humaine", "Les Rougon-Macquart", "Les Mémoires d'Outre-Tombe"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0190",
        "question": "Quel auteur français a écrit l'immense cycle romanesque « À la recherche du temps perdu » ?",
        "options": ["Marcel Proust", "André Gide", "Louis-Ferdinand Céline"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0191",
        "question": "Quel écrivain et aviateur a écrit le conte universellement célèbre « Le Petit Prince » (1943) ?",
        "options": ["Antoine de Saint-Exupéry", "Jean Giono", "Romain Gary"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0192",
        "question": "Quel dramaturge et philosophe existentialiste a écrit la pièce « Huis clos » contenant la formule « L'enfer, c'est les autres » ?",
        "options": ["Jean-Paul Sartre", "Albert Camus", "Eugène Ionesco"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0193",
        "question": "Quelle poétesse du seizième siècle appartenait à l'école lyonnaise et a écrit de célèbres sonnets d'amour ?",
        "options": ["Louise Labé", "Marguerite de Navarre", "Marceline Desbordes-Valmore"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0194",
        "question": "Quel poète de la Renaissance a composé le recueil « Les Regrets » alors qu'il séjournait à Rome ?",
        "options": ["Joachim du Bellay", "Pierre de Ronsard", "Clément Marot"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0195",
        "question": "Quel groupe poétique du seizième siècle, mené par Ronsard et Du Bellay, visait à illustrer la langue française ?",
        "options": ["La Pléiade", "Le Parnasse", "Les Félibres"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0196",
        "question": "Qui a rédigé « Les Essais », œuvre fondatrice de la réflexion humaniste et du scepticisme philosophique ?",
        "options": ["Michel de Montaigne", "Étienne de La Boétie", "François Rabelais"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0197",
        "question": "Quel roman de François Rabelais met en scène les aventures gigantesques d'un prince géant et de son père Gargantua ?",
        "options": ["Pantagruel", "Gargantua", "Le Tiers Livre"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0198",
        "question": "Quelle pièce de théâtre d'Edmond Rostand met en scène un bretteur au nez proéminent amoureux de sa cousine Roxane ?",
        "options": ["Cyrano de Bergerac", "L'Aiglon", "Chantecler"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0199",
        "question": "Quelle est la règle des « trois unités » du théâtre classique formulée par Nicolas Boileau ?",
        "options": ["Unité de temps (24 heures), unité de lieu (un seul décor) et unité d'action (une seule intrigue)", "Unité de rime, unité de chant et unité de costume", "Trois actes, trois acteurs et trois décors"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0200",
        "question": "Combien de syllabes compte traditionnellement un vers alexandrin classique français ?",
        "options": ["Douze syllabes", "Dix syllabes (décasyllabe)", "Quatorze syllabes"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0201",
        "question": "Comment appelle-t-on la césure qui divise un alexandrin classique en deux moitiés égales de six syllabes ?",
        "options": ["L'hémistiche", "Le distique", "L'enjambement"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0202",
        "question": "Quel écrivain français est le seul à avoir remporté deux fois le Prix Goncourt (la seconde sous le pseudonyme d'Émile Ajar) ?",
        "options": ["Romain Gary", "Patrick Modiano", "Marguerite Duras"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0203",
        "question": "Qui a écrit la pièce de théâtre absurde « En attendant Godot » (écrite initialement en français) ?",
        "options": ["Samuel Beckett", "Eugène Ionesco", "Arthur Adamov"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0204",
        "question": "Quel écrivain du dix-huitième siècle a composé le roman épistolaire libertin « Les Liaisons dangereuses » ?",
        "options": ["Pierre Choderlos de Laclos", "Marquis de Sade", "Denis Diderot"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0205",
        "question": "Qui a rédigé le « Discours de la méthode » (1637) contenant la formule « Je pense, donc je suis » ?",
        "options": ["René Descartes", "Blaise Pascal", "Baruch Spinoza"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0206",
        "question": "Qui a écrit « Les Pensées », recueil posthume d'apologie religieuse et de réflexions sur la condition humaine ?",
        "options": ["Blaise Pascal", "René Descartes", "Nicolas Malebranche"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0207",
        "question": "Quel poète symboliste français a écrit « Le Bateau ivre » à l'âge de seulement seize ans ?",
        "options": ["Arthur Rimbaud", "Paul Verlaine", "Stéphane Mallarmé"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0208",
        "question": "Quel roman dystopique ou allégorique d'Eugène Ionesco met en scène des habitants se transformant en pachydermes ?",
        "options": ["Rhinocéros", "La Cantatrice chauve", "La Leçon"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0209",
        "question": "En quelle année l'Académie française a-t-elle été officiellement fondée par le cardinal de Richelieu ?",
        "options": ["1635", "1789", "1515"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0210",
        "question": "Combien de membres siègent parmi « les Immortels » à l'Académie française ?",
        "options": ["40 membres", "30 membres", "50 membres"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0211",
        "question": "Qui a été la première femme élue à l'Académie française en 1980 ?",
        "options": ["Marguerite Yourcenar", "Colette", "Simone de Beauvoir"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0212",
        "question": "Qui a écrit l'essai féministe majeur « Le Deuxième Sexe » (1949) ?",
        "options": ["Simone de Beauvoir", "Marguerite Yourcenar", "George Sand"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0213",
        "question": "Quel était le véritable nom de la romancière romantique George Sand ?",
        "options": ["Aurore Dupin (baronne Dudevant)", "Sidonie-Gabrielle Colette", "Germaine Necker"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0214",
        "question": "Qui a écrit la pièce comique « Le Barbier de Séville » et « Le Mariage de Figaro » ?",
        "options": ["Beaumarchais (Pierre-Augustin Caron)", "Marivaux", "Molière"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0215",
        "question": "Quel roman d'Alexandre Dumas raconte la vengeance implacable d'Edmond Dantès ?",
        "options": ["Le Comte de Monte-Cristo", "Les Trois Mousquetaires", "La Reine Margot"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0216",
        "question": "Quel roman poétique de Boris Vian met en scène Colin, Chloé et un nénuphar qui pousse dans son poumon ?",
        "options": ["L'Écume des jours", "L'Arrache-cœur", "L'Herbe rouge"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0217",
        "question": "Quel poète a fondé le mouvement surréaliste avec le « Manifeste du surréalisme » en 1924 ?",
        "options": ["André Breton", "Louis Aragon", "Paul Éluard"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0218",
        "question": "Quel romancier français a écrit le roman d'aventures médiéval « Notre-Dame de Paris » ?",
        "options": ["Victor Hugo", "Alexandre Dumas", "Théophile Gautier"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0219",
        "question": "Quel écrivain du dix-huitième siècle a dirigé la création monumentale de l'« Encyclopédie » avec D'Alembert ?",
        "options": ["Denis Diderot", "Voltaire", "Montesquieu"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_0220",
        "question": "Quel philosophe a théorisé la séparation des pouvoirs dans « De l'esprit des lois » (1748) ?",
        "options": ["Montesquieu", "Jean-Jacques Rousseau", "John Locke"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },

    # --- COMPÉTENCES DE COMMUNICATION (30 questions: fr_0221 - fr_0250) ---
    {
        "id": "fr_0221",
        "question": "Dans une négociation de crise, que désigne la stratégie de la « BATNA » (MESORE en français) ?",
        "options": ["La meilleure solution de rechange en cas d'échec de la négociation", "La menace de sanctions judiciaires immédiates", "Le montant minimal du compromis financier"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0222",
        "question": "Quel est l'objectif de la méthode « DESC » dans la gestion d'un conflit professionnel ?",
        "options": ["Résoudre un différend en décrivant les faits, exprimant ses émotions, spécifiant des solutions et concluant positivement", "Désigner les erreurs d'un employé devant toute l'équipe", "Démissionner discrètement sans préavis"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0223",
        "question": "Lors d'une présentation orale, quel est le bénéfice d'intégrer une accroche narrative (storytelling) ?",
        "options": ["Capter l'attention émotionnelle et rendre les données mémorables", "Rallonger artificiellement le temps de parole", "Éviter de présenter les chiffres financiers"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0224",
        "question": "Que signifie adopter une posture « synchronisée » (effet miroir) en communication interpersonnelle ?",
        "options": ["Harmoniser subtilement son rythme de parole et sa gestuelle avec son interlocuteur pour instaurer le rapport", "Répéter machinalement chaque phrase de l'autre", "Regarder constamment sa montre"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0225",
        "question": "Quelle est la caractéristique d'une écoute « empathique » par rapport à une écoute passive ?",
        "options": ["Chercher activement à comprendre le cadre de référence et les émotions de l'autre sans préjugé", "Donner des conseils immédiats sans attendre la fin du propos", "Prendre en pitié l'interlocuteur"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0226",
        "question": "Quelle question permet de désamorcer une objection agressive d'un client insatisfait ?",
        "options": ["« Que pouvons-nous mettre en œuvre ensemble pour résoudre ce blocage ? »", "« Pourquoi perdez-vous votre sang-froid pour si peu ? »", "« Ce n'est absolument pas de notre responsabilité. »"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0227",
        "question": "En rhétorique professionnelle, quelle est la règle d'or pour concevoir un support visuel (diaporama) percutant ?",
        "options": ["Privilégier une idée forte par diapositive avec un texte minimal et aéré", "Remplir l'écran de paragraphes complets en petits caractères", "Lire mot à mot le contenu affiché à l'écran"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0228",
        "question": "Que permet d'éviter l'utilisation du « message-Je » plutôt que du « message-Tu » lors d'un désaccord ?",
        "options": ["Éviter de culpabiliser l'interlocuteur et de déclencher une réaction défensive", "Paraître trop timide ou hésitant", "Perdre le fil de son discours"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0229",
        "question": "Qu'est-ce que « l'effet de primauté » lors d'une prise de contact professionnelle ?",
        "options": ["L'importance disproportionnée accordée aux toutes premières secondes de la rencontre", "Le privilège accordé au responsable hiérarchique", "L'ordre alphabétique des intervenants"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0230",
        "question": "Qu'est-ce que « l'effet de récence » lors de la conclusion d'un discours ?",
        "options": ["La tendance de l'auditoire à mieux mémoriser les derniers mots entendus", "L'oubli rapide des arguments anciens", "L'obligation d'utiliser des statistiques récentes"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0231",
        "question": "Dans le modèle de négociation de Harvard, quel principe fondamental est préconisé concernant les personnes et les problèmes ?",
        "options": ["Séparer les personnes du différend : être dur avec le problème, doux avec les personnes", "Traiter la personne comme l'adversaire principal", "Ignorer les problèmes humains pour ne parler que d'argent"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0232",
        "question": "Comment appelle-t-on un silence stratégique intentionnellement maintenu après avoir posé une question importante ?",
        "options": ["Un silence actif ou de réflexion permettant à l'autre de s'exprimer pleinement", "Un blanc gênant dû à un trou de mémoire", "Une impolitesse caractérisée"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0233",
        "question": "Quelle démarche caractérise une argumentation structurée selon le modèle « CAB » (Caractéristiques, Avantages, Bénéfices) ?",
        "options": ["Traduire une propriété technique en gain concret et personnalisé pour l'interlocuteur", "Parler uniquement du coût financier du produit", "Attaquer les faiblesses des concurrents"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0234",
        "question": "Quelle attitude non verbale indique une ouverture d'esprit et de l'accessibilité lors d'un entretien ?",
        "options": ["Bras décroisés, corps légèrement penché vers l'interlocuteur et visage détendu", "Bras et jambes fermement croisés en arrière", "Regard fixé sur son téléphone portable"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0235",
        "question": "Que désigne la « proxémie » dans l'analyse de la communication ?",
        "options": ["L'étude de l'usage de l'espace et de la distance physique entre les individus", "L'étude de la vitesse d'élocution", "L'analyse des fautes d'accord"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0236",
        "question": "Quelle est la zone de distance considérée comme « professionnelle / sociale » selon Edward T. Hall ?",
        "options": ["Entre 1,20 mètre et 3,60 mètres", "Moins de 45 centimètres", "Plus de 10 mètres"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0237",
        "question": "Pourquoi est-il crucial de valider l'accord de son interlocuteur par une question de contrôle (ex: « Sommes-nous alignés sur ces points ? ») ?",
        "options": ["Pour prévenir les malentendus et formaliser l'engagement mutuel", "Pour interrompre définitivement la conversation", "Pour prouver sa supériorité hiérarchique"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0238",
        "question": "Quelle erreur de communication appelle-t-on le « monologue défensif » ?",
        "options": ["Parler sans s'arrêter pour empêcher l'autre d'exprimer ses critiques", "Rester muet pendant une heure", "S'excuser immédiatement de façon exagérée"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0239",
        "question": "Que signifie pratiquer la « décentration cognitive » dans un dialogue interculturel ?",
        "options": ["Quitter son propre cadre de pensée pour envisager la situation selon la perspective de l'autre", "Oublier complètement sa langue maternelle", "Adopter aveuglément tous les avis contraires"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0240",
        "question": "Quel est le danger principal de poser des questions suggestives (qui induisent la réponse) lors d'une enquête ?",
        "options": ["Biaiser les résultats en influençant involontairement la réponse de l'interviewé", "Rendre le questionnaire trop rapide", "Améliorer excessivement la précision des données"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0241",
        "question": "Dans un e-mail d'alerte ou d'urgence, quel élément doit être particulièrement soigné pour garantir une ouverture immédiate ?",
        "options": ["L'objet de l'e-mail (court, explicite et contextualisé)", "La taille de la police de caractères", "L'image en signature"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0242",
        "question": "Que désigne la technique du « disque rayé » en affirmation de soi (assertivité) ?",
        "options": ["Répéter calmement et posément sa position sans hausser le ton face aux tentatives de déstabilisation", "Critiquer sans cesse les mêmes collègues", "Parler avec une voix saccadée"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0243",
        "question": "Quelle formule diplomatique permet de refuser poliment une sollicitation sans briser la relation ?",
        "options": ["« Je ne pourrai malheureusement pas m'y consacrer au vu de mes priorités actuelles, mais je vous remercie d'avoir pensé à moi. »", "« Cela ne m'intéresse absolument pas. »", "« Demandez à quelqu'un d'autre, je n'ai pas le temps. »"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0244",
        "question": "Comment appelle-t-on l'alignement harmonieux entre le message verbal (les mots) et le non-verbal (la posture, les yeux) ?",
        "options": ["La congruence", "La divergence", "La dissonance"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0245",
        "question": "Que produit un message « incongruent » chez le récepteur ?",
        "options": ["Du doute, de la méfiance et un sentiment d'insincérité", "Une adhésion enthousiaste immédiate", "Une compréhension parfaite"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0246",
        "question": "Dans une négociation commerciale, quelle attitude est recommandée après avoir énoncé son offre tarifaire ?",
        "options": ["Se taire et laisser l'autre réagir en premier", "Justifier immédiatement le prix en proposant un rabais", "S'excuser du montant élevé"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0247",
        "question": "Quelle compétence permet de reconnaître, comprendre et réguler ses propres émotions et celles des autres ?",
        "options": ["L'intelligence émotionnelle", "Le quotient intellectuel pur", "L'agilité logistique"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0248",
        "question": "Dans l'animation d'un groupe de travail, que signifie la fonction de « régulation » ?",
        "options": ["Veiller au respect du temps, à la distribution équitable de la parole et au climat serein", "Prendre toutes les décisions à la place du groupe", "Rédiger seul le compte rendu final"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0249",
        "question": "Quelle est la règle de base pour formuler des excuses professionnelles crédibles en cas de manquement ?",
        "options": ["Reconnaître les faits sans chercher d'excuses fallacieuses et proposer un plan d'action correctif", "Accuser les circonstances extérieures imprévisibles", "Minimiser l'impact en disant que ce n'est pas grave"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_0250",
        "question": "En communication orale, quel est le rôle fondamental de la respiration diaphragmatique (abdominale) ?",
        "options": ["Apaiser le rythme cardiaque, réduire le trac et stabiliser le timbre de la voix", "Parler deux fois plus vite", "Essouffler l'auditoire"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },

    # --- GRAMMAIRE & SYNTAXE (25 questions: fr_0251 - fr_0275) ---
    {
        "id": "fr_0251",
        "question": "Quelle phrase est correctement accordée avec le verbe pronominal « se succéder » ?",
        "options": ["Les rois se sont succédé pendant des siècles. (succéder à quelqu'un : pas de COD)", "Les rois se sont succédés.", "Les rois se sont succédées."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0252",
        "question": "Quelle phrase est correctement accordée avec le verbe pronominal « se téléphoner » ?",
        "options": ["Elles se sont téléphoné hier soir. (téléphoner à quelqu'un : verbe intransitif indirect)", "Elles se sont téléphonées hier soir.", "Elles se sont téléphonés."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0253",
        "question": "Choisissez la bonne forme verbale : « Quoiqu'il _____ malade, il a tenu à participer à la réunion. »",
        "options": ["soit (subjonctif après 'quoique')", "est", "serait"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0254",
        "question": "Quel mode verbal s'emploie après la locution « de sorte que » exprimant le but (l'intention) ?",
        "options": ["Le subjonctif", "L'indicatif", "Le conditionnel"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0255",
        "question": "Quel mode s'emploie après « de sorte que » exprimant une conséquence certaine et réalisée ?",
        "options": ["L'indicatif", "Le subjonctif", "L'impératif"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0256",
        "question": "Quelle est la forme correcte : « La somme de mille euros que ce meuble a _____ » ?",
        "options": ["coûté (invariable pour les verbes de mesure/prix au sens propre)", "coûtée", "coûtés"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0257",
        "question": "Quelle phrase respecte la concordance des temps au passé ?",
        "options": ["Il m'a affirmé qu'il viendrait le lendemain.", "Il m'a affirmé qu'il viendra le lendemain.", "Il m'a affirmé qu'il vient le lendemain."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0258",
        "question": "Quelle est la fonction de « courageuse » dans « Cette décision me semble courageuse » ?",
        "options": ["Attribut du sujet 'Cette décision'", "Épithète liée", "Complément d'objet direct"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0259",
        "question": "Dans « Je la trouve intelligente », quelle est la fonction de « intelligente » ?",
        "options": ["Attribut du complément d'objet direct 'la'", "Attribut du sujet 'Je'", "Épithète détachée"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0260",
        "question": "Quelle phrase contient un verbe impersonnel ?",
        "options": ["Il pleut sans discontinuer depuis ce matin.", "Il marche rapidement vers la gare.", "Il lit un livre passionnant."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0261",
        "question": "Quelle est la forme correcte au subjonctif présent du verbe « savoir » à la 1re personne du pluriel ?",
        "options": ["Que nous sachions", "Que nous savions", "Que nous sachons"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0262",
        "question": "Quelle est la forme correcte au subjonctif présent du verbe « pouvoir » à la 3e personne du singulier ?",
        "options": ["Qu'il puisse", "Qu'il pouvoit", "Qu'il peuvait"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0263",
        "question": "Quel pronom relatif composé convient dans : « L'échelle sur _____ il est monté était instable » ?",
        "options": ["laquelle", "lequel", "lesquelles"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0264",
        "question": "Dans « Nous nous sommes plu dès notre première rencontre », comment s'accorde « plu » ?",
        "options": ["Invariable (plaire à quelqu'un : verbe intransitif indirect)", "plues", "plus"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0265",
        "question": "Quelle est la bonne orthographe : « Les efforts que ce projet a _____ » ?",
        "options": ["coûtés (employé au sens figuré, coûter devient transitif direct)", "coûté", "coûtée"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0266",
        "question": "Quelle est la nature du mot « tout » dans « Elle est tout émue » ?",
        "options": ["Adverbe signifiant 'entièrement' (invariable devant voyelle)", "Adjectif qualificatif", "Pronom indéfini"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0267",
        "question": "Quel accord fait l'adverbe « tout » devant un adjectif féminin commençant par une consonne ou un h aspiré ?",
        "options": ["Il s'accorde en genre et en nombre (ex: 'Elle est toute honteuse')", "Il reste strictement invariable", "Il prend uniquement un -s final"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0268",
        "question": "Dans « Combien de livres as-tu _____ ? », quel est l'accord correct ?",
        "options": ["lus (accord avec le COD 'Combien de livres' placé avant)", "lu", "lues"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0269",
        "question": "Quel est le temps verbal dans « Dès qu'il eut fini son discours, la salle applaudit » ?",
        "options": ["Le passé antérieur", "Le plus-que-parfait", "Le passé simple"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0270",
        "question": "Quelle est la valeur temporelle du futur antérieur dans « Demain à midi, nous aurons terminé » ?",
        "options": ["Une action future qui sera déjà accomplie avant un moment précis de l'avenir", "Une action incertaine dans le présent", "Un ordre poli"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0271",
        "question": "Quelle est la forme correcte de l'impératif présent du verbe « avoir » à la deuxième personne du pluriel ?",
        "options": ["Ayez", "Avez", "Ayer"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0272",
        "question": "Quelle est la forme correcte de l'impératif présent du verbe « être » à la deuxième personne du singulier ?",
        "options": ["Sois", "Es", "Soit"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0273",
        "question": "Pourquoi écrit-on « Manges-en » avec un 's' à l'impératif ?",
        "options": ["Pour faciliter la liaison euphonique devant les pronoms 'en' et 'y'", "Parce que c'est le pluriel", "C'est une exception grammaticale sans raison phonétique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0274",
        "question": "Dans « Elle s'est fait surprendre par l'orage », comment s'accorde le participe passé « fait » suivi d'un infinitif ?",
        "options": ["Il reste toujours invariable : 'fait'", "faite", "faites"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_0275",
        "question": "Dans « La maison que j'ai fait construire », comment s'accorde le participe passé « fait » ?",
        "options": ["Invariable (le participe passé du verbe faire suivi d'un infinitif ne s'accorde jamais)", "faite", "faits"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },

    # --- ORTHOGRAPHE & ACCORDS (25 questions: fr_0276 - fr_0300) ---
    {
        "id": "fr_0276",
        "question": "Quelle est la bonne orthographe du mot désignant un abri pour véhicules ?",
        "options": ["Garage", "Garadge", "Garrage"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0277",
        "question": "Quelle est l'orthographe correcte de ce mot contenant des consonnes doubles ?",
        "options": ["Développement", "Dévelopement", "Développment"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0278",
        "question": "Quelle est la graphie exacte de ce mot d'origine grecque ?",
        "options": ["Rythme", "Rhythme", "Rytme"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0279",
        "question": "Comment s'orthographie correctement le mot désignant une fausse promesse ou illusion ?",
        "options": ["Chimère", "Chymère", "Chimair"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0280",
        "question": "Quelle est la bonne graphie du mot signifiant 'qui a lieu tous les deux ans' ?",
        "options": ["Biennal", "Biannuel", "Bienniel"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0281",
        "question": "Quelle est l'orthographe correcte de l'adverbe formé sur « constant » ?",
        "options": ["Constamment", "Constament", "Constanment"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0282",
        "question": "Quelle est l'orthographe correcte de l'adverbe formé sur « évident » ?",
        "options": ["Évidemment", "Évidament", "Évidement"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0283",
        "question": "Quelle phrase utilise correctement l'homophone « censé » ?",
        "options": ["Nul n'est censé ignorer la loi (censé = supposé).", "Il tient des propos très censés.", "C'est un homme tout à fait censé."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0284",
        "question": "Quelle phrase utilise correctement l'homophone « sensé » ?",
        "options": ["C'est une personne raisonnable et sensée (sensé = plein de bon sens).", "Elle est sensée arriver ce soir.", "Nul n'est sensé ignorer le code."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0285",
        "question": "Quel est le pluriel du mot composé « un garde-meuble » (local où l'on garde des meubles) ?",
        "options": ["Des garde-meubles", "Des gardes-meubles", "Des gardes-meuble"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0286",
        "question": "Quel est le pluriel du mot composé « un tire-bouchon » ?",
        "options": ["Des tire-bouchons", "Des tires-bouchons", "Des tires-bouchon"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0287",
        "question": "Quel est le pluriel de « un chef-d'œuvre » ?",
        "options": ["Des chefs-d'œuvre", "Des chef-d'œuvres", "Des chefs-d'œuvres"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0288",
        "question": "Quelle est l'orthographe correcte du mot désignant une interruption ou pause ?",
        "options": ["Dilemme", "Dilemne", "Dileme"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0289",
        "question": "Quelle est l'orthographe exacte de ce mot désignant une charge honorifique ?",
        "options": ["Privilège", "Privilége", "Privelege"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0290",
        "question": "Comment s'écrit le mot désignant une discussion animée ?",
        "options": ["Querelle", "Querele", "Quarelle"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0291",
        "question": "Quelle est la graphie correcte du mot désignant un instrument d'écriture ?",
        "options": ["Stylo", "Stilo", "Styllo"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0292",
        "question": "Quelle phrase est correctement orthographiée avec l'expression « quelque » ?",
        "options": ["Quelque attentifs qu'ils soient, ils n'ont rien remarqué. (adverbe invariable)", "Quelques attentifs qu'ils soient...", "Quel que attentifs qu'ils soient..."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0293",
        "question": "Quelle est la graphie exacte : « _____ soient vos raisons, écoutez-moi. » ?",
        "options": ["Quelles que", "Quelque", "Quelques"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0294",
        "question": "Quelle est l'orthographe correcte de ce mot avec un accent circonflexe étymologique ?",
        "options": ["Forêt", "Foret", "Forrêt"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0295",
        "question": "Que remplace traditionnellement l'accent circonflexe sur le 'o' de « hôpital » par rapport au latin hospitalis ?",
        "options": ["Un ancien 's' disparu avec l'évolution de la prononciation", "Un ancien 'r'", "Un 'e' muet"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0296",
        "question": "Quelle est la graphie correcte du mot désignant un repas froid servi en plein air ?",
        "options": ["Pique-nique", "Piquenique", "Pique-nique"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0297",
        "question": "Quelle est la bonne orthographe de l'adjectif dans : « Des pantalons marron _____ » ?",
        "options": ["foncé (adjectif composé de couleur invariable)", "foncés", "foncée"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0298",
        "question": "Quel est le pluriel régulier du mot « bail » (contrat de location) ?",
        "options": ["Baux", "Bails", "Bailes"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0299",
        "question": "Quel est le pluriel du mot « œil » dans l'usage habituel ?",
        "options": ["Yeux", "Œils", "Ieux"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_0300",
        "question": "Dans quel cas utilise-t-on le pluriel « des œils-de-bœuf » ?",
        "options": ["Pour désigner des lucarnes ou petites fenêtres rondes d'architecture", "Pour désigner les yeux d'un bovidé", "C'est une faute d'orthographe"],
        "answer": 0,
        "difficulty": "hard",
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

    print(f"Batch 02 appended successfully! Total in french.json: {len(data)}")

if __name__ == '__main__':
    main()
