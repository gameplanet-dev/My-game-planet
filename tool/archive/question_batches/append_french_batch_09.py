# -*- coding: utf-8 -*-
"""
Batch 09: Questions fr_1751 to fr_2000 (250 genuine French questions)
Categories:
- Compétences de communication: 32 questions (fr_1751 - fr_1782) -> Total 250
- Expressions idiomatiques & Proverbes: 32 questions (fr_1783 - fr_1814) -> Total 250
- Grammaire & Syntaxe: 31 questions (fr_1815 - fr_1845) -> Total 250
- Orthographe & Accords: 31 questions (fr_1846 - fr_1876) -> Total 250
- Difficultés & Pièges de la langue: 31 questions (fr_1877 - fr_1907) -> Total 250
- Vocabulaire & Registres de langue: 31 questions (fr_1908 - fr_1938) -> Total 250
- Figures de style & Rhétorique: 31 questions (fr_1939 - fr_1969) -> Total 250
- Littérature & Culture littéraire: 31 questions (fr_1970 - fr_2000) -> Total 250
Total: 250 questions
Brings french.json to exactly 2,000 questions, with EXACTLY 250 questions per category!
"""

import json

new_questions = [
    # --- COMPÉTENCES DE COMMUNICATION (32 questions: fr_1751 - fr_1782) ---
    {
        "id": "fr_1751",
        "question": "Quel biais cognitif désigne la tendance des personnes peu qualifiées à surestimer grandement leurs compétences réelles ?",
        "options": ["L'effet Dunning-Kruger", "L'effet Pygmalion", "L'effet Hawthorne"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1752",
        "question": "Dans une démarche de codéveloppement professionnel, quel rôle tient la personne qui soumet sa problématique au groupe ?",
        "options": ["Le client (ou porteur de projet)", "Le modérateur", "L'observateur silencieux"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1753",
        "question": "Quelle bonne pratique managériale s'applique à la transmission des félicitations et des remarques correctives ?",
        "options": ["Féliciter publiquement pour valoriser et corriger en entretien individuel privé", "Réprimander en public pour donner l'exemple et féliciter en secret", "Ignorer les réussites et ne souligner que les erreurs"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1754",
        "question": "En communication écrite exécutive, que désigne le format « one-pager » ?",
        "options": ["Une note synthétique percutante résumant l'essentiel d'un dossier complexe sur une seule page", "Un contrat de travail rédigé en tout petits caractères", "Une facture commerciale simplifiée"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1755",
        "question": "Quelle technique de questionnement consiste à renvoyer la question posée à son auteur pour stimuler sa propre réflexion ?",
        "options": ["La question boomerang", "L'interrogation fermée", "L'ultimatum rhétorique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1756",
        "question": "Comment appelle-t-on le fait de calquer discrètement son rythme respiratoire sur celui de son interlocuteur pour instaurer une confiance mutuelle ?",
        "options": ["La synchronisation respiratoire", "L'apnée communicative", "L'hyperventilation théâtrale"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1757",
        "question": "Quelle formule protocolaire s'utilise traditionnellement pour clore une lettre adressée à un Cardinal de l'Église catholique ?",
        "options": ["Daignez agréer, Éminence, l'hommage de mon très profond respect.", "Recevez, cher Cardinal, mes sincères salutations.", "Bien à vous dans la prière fraternelle."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1758",
        "question": "Dans la conduite d'un atelier participatif, quel est le bénéfice d'utiliser des post-it ou cartes de vote anonymes ?",
        "options": ["Permettre à chacun d'exprimer ses idées sans autocensure ni crainte de la pression hiérarchique", "Faire des économies substantielles de papier", "Remplacer l'animateur par un tableau blanc"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1759",
        "question": "Quelle distinction fondamentale sépare l'empathie cognitive de la contagion émotionnelle ?",
        "options": ["L'empathie permet de comprendre la situation d'autrui en gardant sa lucidité, la contagion émotionnelle fait subir l'émotion sans recul", "L'empathie est réservée aux médecins, la contagion concerne uniquement les maladies virales", "Il n'y a aucune différence, ce sont deux termes rigoureusement identiques"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1760",
        "question": "Lors d'une négociation tendue, que permet la méthode des « options créatives » ?",
        "options": ["Élargir le champ des discussions pour inventer de nouvelles contreparties avantageuses pour les deux parties", "Quitter la salle avec fracas pour faire pression", "Réduire unilatéralement le temps de parole de son interlocuteur"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1761",
        "question": "Quelle attitude garantit la clarté d'un message lors d'une prise de parole devant un public multilingue ?",
        "options": ["Articuler soigneusement, adopter un rythme posé et illustrer ses propos avec des visuels explicites", "Parler deux fois plus fort en utilisant un vocabulaire d'argot local", "Lire à toute vitesse un texte académique très dense"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1762",
        "question": "En analyse transactionnelle, quel type de transaction relationnelle engendre le plus fréquemment des conflits ou incompréhensions ?",
        "options": ["Les transactions croisées", "Les transactions parallèles", "Les transactions simples"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1763",
        "question": "Dans la préparation d'un discours persuasif, quelle partie doit marquer durablement les esprits des auditeurs ?",
        "options": ["La péroraison (conclusion finale)", "La narration des faits préliminaires", "Les remerciements techniques de transition"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1764",
        "question": "Quelle question puissante permet de débloquer une réunion enlisée dans les récriminations du passé ?",
        "options": ["« Compte tenu de la situation actuelle, que pouvons-nous faire concrètement ensemble dès maintenant ? »", "« Qui est le premier à avoir fait une erreur de calcul ? »", "« Pourquoi vous plaignez-vous toujours autant ? »"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1765",
        "question": "Quel geste d'ouverture des mains renforce la perception de franchise et d'honnêteté chez un orateur ?",
        "options": ["Présenter les paumes ouvertes et visibles vers l'auditoire", "Garder les mains fermées dans les poches de pantalon", "Pointeur du doigt l'auditoire de manière répétée"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1766",
        "question": "Dans un conflit d'équipe, que vise l'approche de la « médiation transformatrice » ?",
        "options": ["Renforcer la capacité des personnes à communiquer et restaurer la relation humaine au-delà du litige", "Imposer des sanctions financières aux deux belligérants", "Remplacer l'équipe entière par des sous-traitants"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1767",
        "question": "Quelle attitude préserve la concentration lors d'une visioconférence de travail ?",
        "options": ["Activer sa caméra, regarder l'objectif pour créer le lien visuel et couper son micro hors prise de parole", "Laisser la télévision allumée en arrière-plan avec le son fort", "Consulter ses réseaux sociaux personnels en continu"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1768",
        "question": "En rhétorique cicéronienne, quelle étape de préparation correspond à la mise en mémoire du discours ?",
        "options": ["La memoria", "L'inventio", "L'elocutio"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1769",
        "question": "Quelle phrase illustre une communication orientée solutions lors d'un incident de production ?",
        "options": ["« Analysons la cause première et appliquons immédiatement le protocole de secours »", "« C'est une catastrophe irréversible, nous sommes perdus »", "« Je savais bien que cette équipe était incapable »"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1770",
        "question": "Que traduit un contact visuel fuyant ou évité lors d'un entretien d'embauche ?",
        "options": ["Un manque d'assurance, de la timidité ou une gêne intérieure", "Une maîtrise scientifique extraordinaire du sujet", "Une supériorité hiérarchique évidente"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1771",
        "question": "En communication écrite institutionnelle, pourquoi évite-t-on la voix passive systématique ?",
        "options": ["Parce qu'elle alourdit le texte et masque l'agent responsable de l'action", "Parce que la voix passive est interdite par la Constitution", "Parce qu'elle coûte plus cher à imprimer"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1772",
        "question": "Quel principe régit la reformulation « déductive » en entretien d'aide ?",
        "options": ["Mettre en lumière les conséquences logiques implicites contenues dans les propos de la personne", "Réciter par cœur les premières lignes d'une notice", "Remplacer chaque mot par un adjectif savant"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1773",
        "question": "Quelle pratique d'animation favorise la prise de parole des participants les plus réservés ?",
        "options": ["Faire des tours de table thématiques courts ou des échanges par binômes préparatoires", "Leur intimer l'ordre de parler devant toute l'assemblée en haussant la voix", "Les ignorer délibérément pour ne pas les déranger"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1774",
        "question": "Quelle formule épistolaire est appropriée pour terminer un courrier officiel adressé à un Ministre de la République ?",
        "options": ["Je vous prie d'agréer, Monsieur le Ministre, l'assurance de ma haute considération.", "Recevez, cher Ministre, mes salutations distinguées.", "À bientôt pour notre prochaine réunion ministérielle."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1775",
        "question": "Dans la gestion du temps de parole en réunion, quel est le rôle dévolu au « gardien du temps » (timekeeper) ?",
        "options": ["Avertir avec neutralité les intervenants des échéances horaires fixées pour respecter l'ordre du jour", "Arrêter prématurément la réunion au bout de dix minutes", "Régler manuellement les pendules murales de la salle"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1776",
        "question": "Quelle attitude démontre une empathie sincère lors d'une annonce difficile ?",
        "options": ["Adopter un ton chaleureux, respecter le temps d'encaissement de la nouvelle et offrir une écoute bienveillante", "Minimiser le choc en affirmant que ce n'est rien de grave", "Partir en courant immédiatement après l'annonce"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1777",
        "question": "En négociation, qu'appelle-t-on le « piège de l'engagement » (ou escalade d'engagement) ?",
        "options": ["S'obstiner dans une voie coûteuse et infructueuse uniquement pour justifier les investissements passés", "Signer un contrat les yeux fermés sans le lire", "Proposer une prime salariale à l'embauche"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1778",
        "question": "Quel effet positif produit l'utilisation d'une métaphore visuelle claire dans une explication technique ?",
        "options": ["Elle permet de rendre un concept abstrait immédiatement compréhensible et mémorable pour un auditoire profane", "Elle allonge inutilement le temps de lecture", "Elle prouve que l'orateur ignore le vocabulaire précis"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1779",
        "question": "Qu'est-ce que l'effet de « récence » dans une présentation ou un plaidoyer ?",
        "options": ["La tendance des auditeurs à mieux mémoriser les tous derniers arguments entendus à la fin du discours", "L'achat récent d'un vidéoprojecteur moderne", "L'emploi exclusif de néologismes à la mode"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1780",
        "question": "Quelle compétence permet d'arbitrer les priorités concurrentes lors d'un arbitrage de direction ?",
        "options": ["Le sens du discernement stratégique et de la négociation concertée", "Le tirage à pile ou face", "L'entêtement arbitraire sans consultation"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1781",
        "question": "Dans la méthode de communication non violente (CNV), que suit immédiatement l'expression d'un sentiment ?",
        "options": ["L'identification du besoin universel sous-jacent insatisfait", "La formulation d'une menace de représailles", "L'accusation nominative du coupable"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Compétences de communication"
    },
    {
        "id": "fr_1782",
        "question": "Quelle qualité personnelle caractérise un communicant capable de garder son sang-froid face aux provocations orales ?",
        "options": ["L'intelligence émotionnelle et la maîtrise de soi", "L'agressivité verbale réflexe", "La rancune tenace"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Compétences de communication"
    },

    # --- EXPRESSIONS IDIOMATIQUES & PROVERBES (32 questions: fr_1783 - fr_1814) ---
    {
        "id": "fr_1783",
        "question": "Que signifie l'expression traditionnelle « rouler carrosse » ?",
        "options": ["Mener un grand train de vie somptueux, vivre dans l'opulence et la richesse ostensible", "Être conducteur de fiacre à cheval", "Voyager dans les transports collectifs"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1784",
        "question": "Que veut dire « monter sur ses ergots » ?",
        "options": ["Se fâcher avec fierté, prendre de grands airs ou réagir avec vivacité face à une contrariété", "Marcher sur la pointe des pieds dans l'obscurité", "Avoir une démarche boiteuse et maladroite"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1785",
        "question": "Que signifie l'expression « tirer à la courte paille » ?",
        "options": ["Laisser le hasard décider d'un choix ou d'une corvée entre plusieurs participants", "Faire des récoltes de céréales au début de l'été", "Boire une boisson rafraîchissante au verre"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1786",
        "question": "Que veut dire « faire amende honorable » ?",
        "options": ["Reconnaître publiquement ses erreurs ou ses torts et en demander humblement pardon", "Payer une contravention pour stationnement interdit", "Recevoir une distinction honorifique officielle"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1787",
        "question": "Que signifie « mettre la pédale douce » ?",
        "options": ["Modérer son comportement, atténuer ses exigences ou faire preuve de retenue et de discrétion", "Conduire prudemment un véhicule en descente", "Pratiquer le piano à queue en sourdine"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1788",
        "question": "Que veut dire « casser du sucre sur le dos de quelqu'un » ?",
        "options": ["Dire du mal de lui ou médire de ses actions en son absence", "Lui préparer une friandise pâtissière pour son anniversaire", "Le bousculer physiquement lors d'une échauffourée"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1789",
        "question": "Que signifie l'expression « prendre son courage à deux mains » ?",
        "options": ["Surmonter résolument sa peur pour affronter une situation redoutée ou difficile", "Porter une charge lourde avec précaution", "Prier pour obtenir la victoire au combat"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1790",
        "question": "Que veut dire « avoir les yeux plus grands que la panse » (ou que le ventre) ?",
        "options": ["Se servir une portion de nourriture bien trop importante par rapport à ce qu'on peut manger", "Avoir une excellente vision nocturne", "Souffrir de troubles digestifs sévères"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1791",
        "question": "Que signifie « se serrer la ceinture » en période de difficultés matérielles ?",
        "options": ["Réduire drastiquement ses dépenses quotidiennes et s'imposer des privations économiques", "Faire un régime amaigrissant encadré", "Acheter un nouvel accessoire vestimentaire"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1792",
        "question": "Que veut dire « prendre le mors aux dents » pour une personne ?",
        "options": ["S'atteler avec fougue à un travail difficile ou s'emporter soudainement avec fougue", "Visiter un cabinet de soins dentaires", "Monter à cheval sans selle ni étriers"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1793",
        "question": "Que signifie l'expression « mettre cartes sur table » ?",
        "options": ["Agir avec une franchise absolue et sans rien dissimuler de ses intentions", "Organiser un tournoi de bridge ou de poker", "Ranger soigneusement un bureau de travail"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1794",
        "question": "Que veut dire « tirer les vers du nez à quelqu'un » ?",
        "options": ["Réussir avec habileté et persévérance à lui faire avouer des informations secrètes", "Pratiquer un examen médical nasal approfondi", "Nettoyer un masque de carnaval souillé"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1795",
        "question": "Que signifie l'expression « se creuser la cervelle » ?",
        "options": ["Réfléchir intensément et faire de grands efforts intellectuels pour trouver une solution", "Souffrir de violentes migraines chroniques", "Faire des études de neurochirurgie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1796",
        "question": "Que signifie le proverbe universel « L'erreur est humaine » ?",
        "options": ["Tout être humain est faillible et susceptible de commettre des méprises qu'il convient de comprendre", "Il est interdit de pardonner les fautes professionnelles", "Les machines ne tombent jamais en panne"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1797",
        "question": "Que signifie le proverbe « L'appétit vient en mangeant » ?",
        "options": ["L'intérêt, l'envie ou l'ambition s'accroissent au fur et à mesure que l'on progresse dans une action", "La faim disparaît dès les premières bouchées", "Il ne faut jamais sauter de repas"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1798",
        "question": "Que signifie l'adage « Il n'y a pas de rose sans épines » ?",
        "options": ["Tout bonheur ou avantage comporte inévitablement sa part d'inconvénients et de peines", "Les fleurs coupées se fanent très vite en vase", "Le jardinage est une activité sans risque"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1799",
        "question": "Que signifie la devise célèbre « L'union fait la force » ?",
        "options": ["La solidarité et la concorde entre les membres d'une communauté démultiplient leur puissance et réussite", "Les individus isolés triomphent toujours seuls", "Il faut limiter le nombre d'adhérents d'un syndicat"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1800",
        "question": "Que signifie la maxime « Aux grands maux les grands remèdes » ?",
        "options": ["Face à des situations critiques ou dramatiques, il faut savoir prendre des décisions énergiques et radicales", "Toutes les maladies se soignent avec des infusions de plantes", "Il faut fuir le danger dès qu'un problème survient"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1801",
        "question": "Que signifie le proverbe « Tout vient à point à qui sait attendre » ?",
        "options": ["La patience et la persévérance finissent toujours par porter leurs fruits en temps utile", "Les livraisons postales arrivent systématiquement à midi", "Il est inutile d'agir tant qu'on n'y est pas contraint"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1802",
        "question": "Que signifie l'adage historique « Rome ne s'est pas faite en un jour » ?",
        "options": ["Les grandes réalisations et les grands succès exigent beaucoup de temps et d'efforts continus", "L'Empire romain a été conquis en quelques semaines", "Les voyages en Italie nécessitent plusieurs mois de préparation"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1803",
        "question": "Que signifie le proverbe « Les voyages forment la jeunesse » ?",
        "options": ["Découvrir le monde, d'autres pays et cultures enrichit l'esprit et forge le caractère des jeunes gens", "Seuls les enfants ont le droit de voyager à prix réduit", "Les déplacements professionnels sont réservés aux juniors"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1804",
        "question": "Que veut dire « battre la breloque » en français familier ?",
        "options": ["Avoir l'esprit qui divague, tenir des propos incohérents ou perdre la mémoire", "Percer un coffre-fort avec des outils de fortune", "Acheter des bijoux fantaisie bon marché"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1805",
        "question": "Que signifie l'expression « avoir le pain et le couteau » ?",
        "options": ["Détenir tous les moyens d'action et l'autorité souveraine pour décider sans partage", "Préparer le petit-déjeuner dans une boulangerie", "Inviter des voisins à partager son déjeuner"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1806",
        "question": "Que veut dire « faire table rase » ?",
        "options": ["Rejeter complètement le passé ou les préjugés pour repartir sur des bases neuves", "Nettoyer scrupuleusement la nappe de la salle à manger", "Vendre tout le mobilier d'un appartement"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1807",
        "question": "Que signifie « avaler des couleuvres » dans la vie de tous les jours ?",
        "options": ["Devoir subir sans protester des affronts, des vexations ou des humiliations pénibles", "Manger des spécialités culinaires exotiques", "Pratiquer le dressage de reptiles de foire"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1808",
        "question": "Que veut dire « rire jaune » ?",
        "options": ["Rire d'une manière forcée, contrainte et sans gaieté réelle pour masquer sa gêne", "Porter des vêtements de couleur jaune fluo lors d'une fête", "Raconter une blague d'un goût douteux"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1809",
        "question": "Que signifie l'expression « être sur les dents » ?",
        "options": ["Être sous une tension extrême, très occupé et constamment sollicité par l'urgence", "Avoir un rendez-vous chez le chirurgien-dentiste", "Faire une sieste après un bon repas"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1810",
        "question": "Que veut dire « ne pas y aller de main morte » ?",
        "options": ["Agir ou frapper avec une très grande vigueur, sans ménagement ni retenue", "Signer un testament par écrit de sa main droite", "Refuser d'aider un proche dans le besoin"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1811",
        "question": "Que signifie le proverbe « Tel père, tel fils » ?",
        "options": ["L'enfant reproduit fréquemment les traits de caractère, les habitudes ou les défauts de son père", "Les générations futures rejettent toujours l'héritage familial", "Tous les garçons ressemblent physiquement à leur mère"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1812",
        "question": "Que veut dire « faire d'une mouche un éléphant » ?",
        "options": ["Donner une importance démesurée à un événement minime ou dérisoire", "Créer des illusions d'optique dans un spectacle", "Observer des insectes sous un microscope"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1813",
        "question": "Que signifie l'expression « tenir la dragée haute à quelqu'un » ?",
        "options": ["Lui résister fermement et lui faire sentir son pouvoir ou sa supériorité", "Lui offrir des confiseries traditionnelles de mariage", "L'aider à franchir un obstacle physique difficile"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Expressions idiomatiques & Proverbes"
    },
    {
        "id": "fr_1814",
        "question": "Que veut dire « avoir la tête sur les épaules » ?",
        "options": ["Être lucide, raisonnable, équilibré et plein de bon sens pratique", "Mesurer plus d'un mètre quatre-vingts", "Avoir une mauvaise posture cervicale"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },

    # --- GRAMMAIRE & SYNTAXE (31 questions: fr_1815 - fr_1845) ---
    {
        "id": "fr_1815",
        "question": "Dans « Plus d'un candidat ... échoué à cet examen », quel est l'accord correct du verbe ?",
        "options": ["a (le verbe s'accorde traditionnellement au singulier avec « plus d'un »)", "ont", "avaient"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1816",
        "question": "Quelle phrase illustre un accord au pluriel après « moins de deux » ?",
        "options": ["Moins de deux minutes ont suffi pour régler le problème.", "Moins de deux minutes a suffi pour régler le problème.", "Moins de deux minutes aura suffi pour régler le problème."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1817",
        "question": "Dans la phrase interrogative « Pensez-vous qu'il ... venir ? », quel mode est classiquement requis après un verbe d'opinion interrogatif ?",
        "options": ["Le subjonctif (« puisse »)", "L'indicatif (« peut »)", "Le conditionnel passé"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1818",
        "question": "Quelle est la fonction du pronom relatif composé dans : « Voici les directives auxquelles nous devons nous conformer » ?",
        "options": ["Complément d'objet indirect (se conformer à quelque chose)", "Complément d'objet direct", "Attribut du sujet"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1819",
        "question": "Quelle phrase comporte une inversion du sujet provoquée par l'adverbe « peut-être » placé en tête de phrase ?",
        "options": ["Peut-être viendra-t-il nous rejoindre ce soir.", "Peut-être qu'il viendra ce soir.", "Il viendra peut-être nous rejoindre."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1820",
        "question": "Quelle est la forme du verbe au subjonctif passé dans : « Bien qu'il ... ses études, il continue d'apprendre » ?",
        "options": ["ait achevé", "a achevé", "aura achevé"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1821",
        "question": "Dans « Des chemises et des pantalons neufs », quelle est la règle d'accord de l'adjectif qualificatif ?",
        "options": ["L'adjectif prend la marque du masculin pluriel car il qualifie des noms de genres différents dont un masculin", "L'adjectif s'accorde au féminin pluriel avec le premier nom", "L'adjectif reste invariable au singulier"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1822",
        "question": "Quel est le participe passé du verbe « devoir » au masculin singulier ?",
        "options": ["Dû (avec accent circonflexe distinctif au masculin singulier)", "Du", "Dut"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1823",
        "question": "Quelle forme verbale correspond à la 2e personne du pluriel du présent de l'indicatif du verbe « faire » ?",
        "options": ["Vous faites", "Vous faisez", "Vous faîtes"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1824",
        "question": "Dans « Il a agi de manière irréfléchie », quelle est la nature de la locution « de manière » ?",
        "options": ["Locution prépositive introduisant un complément de manière", "Conjonction de coordination", "Pronom relatif neutre"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1825",
        "question": "Quelle est la 3e personne du pluriel du présent du subjonctif du verbe « aller » ?",
        "options": ["Qu'ils aillent", "Qu'ils allassent", "Qu'ils vont"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1826",
        "question": "Dans « J'ai vu courir des enfants dans le parc », quel est le sujet sémantique de l'infinitif « courir » ?",
        "options": ["Des enfants (ce sont eux qui courent)", "J' (le sujet de la principale)", "Le parc"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1827",
        "question": "Quel est le féminin du nom « un empereur » ?",
        "options": ["Une impératrice", "Une emperesse", "Une empereuse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1828",
        "question": "Dans « Ces paysages sont d'une beauté saisissante », quelle est la fonction du groupe « d'une beauté saisissante » ?",
        "options": ["Attribut du sujet « ces paysages »", "Complément circonstanciel de lieu", "Complément d'objet direct"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1829",
        "question": "Quel est le temps du verbe dans « Il mangeait une pomme chaque matin » ?",
        "options": ["Imparfait de l'indicatif", "Passé simple", "Présent de narration"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1830",
        "question": "Dans quelle phrase trouve-t-on un adjectif indéfini ?",
        "options": ["Chaque citoyen doit participer au vote.", "Il mange une pomme rouge.", "Cette table est en bois."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1831",
        "question": "Quelle est la terminaison de la 2e personne du pluriel de l'indicatif présent pour le verbe « dire » ?",
        "options": ["Vous dites", "Vous disez", "Vous dîtes"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1832",
        "question": "Dans « Elle a les yeux d'un bleu profond », quelle est la fonction du mot « profond » ?",
        "options": ["Épithète liée du nom bleu", "Attribut du sujet elle", "Complément circonstanciel"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1833",
        "question": "Quelle est la forme du verbe au conditionnel passé première forme dans : « J' ... agi différemment » ?",
        "options": ["aurais", "eusse", "avais"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1834",
        "question": "Comment s'appelle la proposition dépendante introduite par « que » après un verbe de parole ou de pensée ?",
        "options": ["Proposition subordonnée complétive", "Proposition subordonnée relative", "Proposition indépendante coordonnée"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1835",
        "question": "Quel est le pluriel du pronom possessif « le vôtre » ?",
        "options": ["Les vôtres", "Les votres", "Les vôtre"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1836",
        "question": "Dans « Il a neigé toute la nuit », quel type de verbe est « neiger » ?",
        "options": ["Un verbe impersonnel (ou unipersonnel)", "Un verbe transitif direct", "Un verbe pronominal passif"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1837",
        "question": "Quelle est la voix employée dans « Le monument a été restauré par des spécialistes » ?",
        "options": ["La voix passive", "La voix active", "La voix pronominale"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1838",
        "question": "Dans « Pierre et moi ... d'accord », quelle forme verbale s'accorde avec le sujet pluriel incluant « moi » ?",
        "options": ["sommes (1re personne du pluriel nous)", "êtes", "sont"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1839",
        "question": "Quelle est la fonction grammaticale de « très » dans « Une maison très ancienne » ?",
        "options": ["Adverbe modifiant l'adjectif ancienne", "Conjonction de coordination", "Pronom relatif"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1840",
        "question": "Quel est le participe passé du verbe « mouvoir » au masculin singulier ?",
        "options": ["Mû (avec un accent circonflexe)", "Mu", "Mout"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1841",
        "question": "Dans quelle phrase trouve-t-on une proposition subordonnée participiale sans mot de liaison ?",
        "options": ["Le repas terminé, chacun regagna sa chambre.", "Pendant que le repas finissait, il partit.", "Comme le repas était fini, ils sortirent."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1842",
        "question": "Quelle forme verbale correspond à la 1re personne du pluriel du présent de l'indicatif du verbe « manger » ?",
        "options": ["Nous mangeons (avec un e muet pour préserver le son [ʒ])", "Nous mangons", "Nous mangions"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1843",
        "question": "Dans « Il a fini par céder », quelle est la fonction du groupe infinitif « par céder » ?",
        "options": ["Complément d'objet indirect du verbe finir", "Complément circonstanciel de but", "Attribut du sujet"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1844",
        "question": "Quelle est la fonction du mot « hélas » dans une phrase expressive ?",
        "options": ["Une interjection marquant la plainte ou le regret", "Un adverbe de négation", "Une conjonction de subordination"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },
    {
        "id": "fr_1845",
        "question": "Quel temps verbal est employé pour exprimer une action future qui sera accomplie avant une autre action future ?",
        "options": ["Le futur antérieur", "Le futur simple", "Le conditionnel présent"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammaire & Syntaxe"
    },

    # --- ORTHOGRAPHE & ACCORDS (31 questions: fr_1846 - fr_1876) ---
    {
        "id": "fr_1846",
        "question": "Comment s'écrit la locution adverbiale signifiant « dès maintenant et pour l'avenir » ?",
        "options": ["D'ores et déjà", "D'or et déjà", "D'ors et déjà"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1847",
        "question": "Quelle est la graphie exacte de la locution désignant un accès de plain-pied sans marche ?",
        "options": ["De plain-pied", "De plein-pied", "De plein pied"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1848",
        "question": "Comment s'accorde le participe passé dans : « Les vingt minutes que cette présentation a ... » ?",
        "options": ["duré (invariable car verbe de mesure temporelle sans COD)", "durée", "durées"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1849",
        "question": "Comment s'écrit la locution signifiant « pour la paix de son esprit » ?",
        "options": ["Par acquit de conscience", "Par acquit de concurence", "Par acquit de sentience"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1850",
        "question": "Quelle phrase est correctement orthographiée avec le mot « censé » ?",
        "options": ["Nul n'est censé ignorer la loi (au sens de supposé).", "Nul n'est sensé ignorer la loi.", "Nul n'est scensé ignorer la loi."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1851",
        "question": "Quel est le pluriel du mot « travail » lorsqu'il désigne les œuvres d'un ouvrier ou un projet ?",
        "options": ["Des travaux", "Des travails", "Des travailles"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1852",
        "question": "Comment s'écrit le mot désignant une compensation ou taxe payée à un vainqueur ?",
        "options": ["Un tribut (payer un lourd tribut)", "Une tribu (groupe humain nomade)", "Un tributh"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1853",
        "question": "Comment s'accorde l'adjectif dans : « Elle porte des gants ... » ?",
        "options": ["pourpres (adjectif de couleur simple qui prend la marque du pluriel)", "pourpre", "pourprés"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1854",
        "question": "Quelle est l'orthographe correcte du mot désignant la transmission d'un droit ou bien à autrui ?",
        "options": ["Une cession (céder un bien)", "Une session (période de réunion)", "Une scession"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1855",
        "question": "Comment s'accorde le participe passé dans : « Les efforts que ce projet a ... » ?",
        "options": ["demandés (le COD « les efforts » est placé avant le verbe)", "demandé", "demandée"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1856",
        "question": "Quelle est la graphie exacte de l'adverbe signifiant « de façon indépendante » ?",
        "options": ["Indépendamment", "Indépendament", "Indépendantement"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1857",
        "question": "Quel est le pluriel du mot composé « sourd-muet » ?",
        "options": ["Des sourds-muets (les deux adjectifs s'accordent)", "Des sourd-muets", "Des sourds-muet"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1858",
        "question": "Quelle phrase est correctement orthographiée avec « quel que » en deux mots ?",
        "options": ["Quel que soit votre avis, écoutez-moi.", "Quelque soit votre avis, écoutez-moi.", "Quels que soit votre avis."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1859",
        "question": "Comment s'écrit le mot désignant une petite baie rocheuse abritée sur le littoral méditerranéen ?",
        "options": ["Une calanque (ou une crique)", "Une clanque", "Une calancque"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1860",
        "question": "Comment s'accorde l'adjectif dans : « Elles sont ... de partir en vacances » ?",
        "options": ["impatientes", "impatient", "impatientte"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1861",
        "question": "Quelle est la bonne orthographe pour le substantif masculin désignant un abri pour navires ?",
        "options": ["Le port", "Le por", "Le pore"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1862",
        "question": "Comment s'accorde le participe passé dans : « Les chansons que j'ai ... fredonner » ?",
        "options": ["entendues (les chansons sont fredonnées par quelqu'un d'autre mais sont le COD direct perçu)", "entendu (invariable si elles fredonnent)", "entendus"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1863",
        "question": "Quel mot prend deux « r » et deux « s » ?",
        "options": ["Atterrir", "Terrasse", "Nourrissant"],
        "answer": 1,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1864",
        "question": "Quel est le pluriel du mot « carnaval » ?",
        "options": ["Des carnavals", "Des carnavaux", "Des carnavales"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1865",
        "question": "Comment s'accorde le participe passé dans : « Les décisions qu'ils ont ... » ?",
        "options": ["prises", "pris", "prise"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1866",
        "question": "Quelle est la graphie correcte du substantif désignant un oiseau palmipède domestique ou sauvage ?",
        "options": ["Un canard", "Un canart", "Un canar"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1867",
        "question": "Comment s'écrit le mot désignant une boisson alcoolisée obtenue par fermentation du raisin ?",
        "options": ["Le vin", "Le vain", "Le vingt"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1868",
        "question": "Comment s'accorde l'adjectif dans : « Elle porte des gants ... » ?",
        "options": ["écarlates (adjectif de couleur simple qui s'accorde au pluriel)", "écarlate", "écarlatés"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1869",
        "question": "Quelle est la bonne orthographe pour le verbe à la 1re personne du pluriel du subjonctif : « Que nous ... » ?",
        "options": ["dormions", "dormons", "dormissons"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1870",
        "question": "Quel mot s'écrit avec un accent circonflexe sur le « o » ?",
        "options": ["Un pôle (géographique ou magnétique)", "Une pomme", "Une porte"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1871",
        "question": "Comment s'écrit l'adverbe issu de l'adjectif « évident » ?",
        "options": ["Évidemment", "Évidament", "Évidentement"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1872",
        "question": "Quel est le pluriel du mot composé « sans-abri » ?",
        "options": ["Des sans-abri (invariable)", "Des sans-abris", "Des sans-abries"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1873",
        "question": "Comment s'accorde le participe passé dans : « Les années qu'elle a ... à l'étranger » ?",
        "options": ["vécues (le verbe vivre employé transitivement avec un COD de temps)", "vécu", "vécue"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1874",
        "question": "Quelle est la graphie exacte du nom masculin désignant le fruit du chêne ?",
        "options": ["Le gland", "Le glan", "Le glandt"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1875",
        "question": "Comment s'écrit l'adjectif dans : « Des robes rouge ... » ?",
        "options": ["cerise (invariable car nom de fruit employé comme adjectif de couleur)", "cerises", "cerisées"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },
    {
        "id": "fr_1876",
        "question": "Quelle phrase respecte l'accord du participe passé ?",
        "options": ["Les lettres que j'ai reçues sont bien arrivées.", "Les lettres que j'ai reçu sont bien arrivées.", "Les lettres que j'ai reçus sont bien arrivées."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Orthographe & Accords"
    },

    # --- DIFFICULTÉS & PIÈGES DE LA LANGUE (31 questions: fr_1877 - fr_1907) ---
    {
        "id": "fr_1877",
        "question": "Quelle est la faute fréquente dans la prononciation ou l'écriture du mot « rémunérer » ?",
        "options": ["L'inversion métathétique fautive « rénumérer »", "L'oubli de l'accent aigu sur le e", "L'emploi d'un double m"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1878",
        "question": "Quelle est la nuance de sens entre « accidentel » et « incidentel » ?",
        "options": ["Accidentel relève du hasard fortuit ou de l'accident imprévu, incidentel s'applique à ce qui survient accessoirement au cours d'une affaire principale", "Accidentel signifie mortel, incidentel signifie joyeux", "Ce sont deux variantes stylistiques interchangeables"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1879",
        "question": "Quel pléonasme trouve-t-on dans la locution « consensus mutuel » ?",
        "options": ["Un consensus est par définition un accord mutuel entre plusieurs parties", "Le mot mutuel ne s'emploie qu'en assurance", "Consensus est un mot latin invariable"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1880",
        "question": "Quelle est la différence entre « fruste » et « rustre » ?",
        "options": ["Fruste qualifie ce qui est grossier, peu poli ou mal dégrossi, rustre qualifie une personne lourde, brutale et impolie des champs", "Fruste est une faute pour frustré, rustre est un mot de cuisine", "Ces deux mots ont exactement le même sens et la même racine"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1881",
        "question": "Quel mot français recommandé remplace l'anglicisme « checklist » ?",
        "options": ["Liste de vérification (ou fiche de contrôle)", "Feuille de coche", "Papier d'arrêt"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1882",
        "question": "Quelle est la nuance entre « somptueux » et « somptuaire » dans la langue française soignée ?",
        "options": ["Somptueux qualifie ce qui est magnifique et coûteux, somptuaire se rapporte aux lois ou dépenses limitant le luxe excessif", "Somptueux concerne la cuisine, somptuaire concerne la musique", "Il n'y a aucune différence sémantique entre les deux adjectifs"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1883",
        "question": "Pourquoi la formule « dune de sable » est-elle un pléonasme courant ?",
        "options": ["Parce qu'une dune est par essence une colline ou un relief formé par le vent avec du sable", "Parce que le mot dune vient de l'arabe", "Parce qu'on ne trouve de dunes que dans le Sahara"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1884",
        "question": "Quelle expression française équivalente remplace « open bar » dans une soirée festive ?",
        "options": ["Boissons à volonté (ou bar ouvert)", "Comptoir libre d'accès", "Buvette gratuite générale"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1885",
        "question": "Quelle est la distinction entre « perpétuer » et « commémorer » ?",
        "options": ["Perpétuer signifie faire durer indéfiniment une tradition dans l'avenir, commémorer signifie célébrer le souvenir d'un fait passé", "Perpétuer concerne les monuments en pierre, commémorer s'applique aux batailles", "Ce sont deux synonymes parfaits en histoire"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1886",
        "question": "Quelle tournure est incorrecte dans l'emploi du verbe « pallier » ?",
        "options": ["« Nous allons pallier à ce manque » (pallier est transitif direct, on pallie un manque)", "« Nous allons pallier ce manque »", "« Ce dispositif pallie l'absence de personnel »"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1887",
        "question": "Quelle est la nuance de sens entre « éruption » et « irruption » ?",
        "options": ["L'éruption est le jaillissement vers l'extérieur (volcan, boutons), l'irruption est l'entrée soudaine et avec force dans un lieu", "L'éruption concerne les voleurs, l'irruption s'applique à la lave", "Ce sont deux graphies tolérées du même nom"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1888",
        "question": "Pourquoi l'Académie déconseille-t-elle l'usage abusif de « générer » à tout propos ?",
        "options": ["Parce qu'il appauvrit la langue au détriment de verbes plus précis comme provoquer, susciter, engendrer ou causer", "Parce que c'est un mot apparu uniquement avec l'informatique", "Parce que sa conjugaison est défective"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1889",
        "question": "Quel pléonasme vicieux s'est glissé dans la formule : « Une tempête de vent a balayé la côte » ?",
        "options": ["Une tempête se caractérise par définition par des vents d'une extrême violence", "Le mot côte est redondant avec mer", "Balayer ne s'applique qu'au sol d'une maison"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1890",
        "question": "Quelle phrase illustre le bon usage du verbe « recouvrer » ?",
        "options": ["Le malade a recouvré toutes ses forces après sa convalescence.", "Le maçon a recouvré le mur avec une bâche en plastique.", "Le peintre a recouvré le tableau d'une couche d'enduit."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1891",
        "question": "Quelle est la différence entre « apporter » et « emporter » ?",
        "options": ["Apporter signifie porter vers le lieu où l'on va/vers la personne qui parle, emporter signifie emmener avec soi en quittant un lieu", "Apporter concerne les colis lourds, emporter les lettres d'amour", "Il n'y a aucune différence de direction"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1892",
        "question": "Quelle formule de comparaison contient une faute fréquente de syntaxe ?",
        "options": ["« C'est le plus grand de tous les autres » (pléonasme : employer « de tous » ou « plus grand que les autres »)", "« C'est le plus grand de la classe »", "« Il est plus grand que son frère »"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1893",
        "question": "Quelle distinction existe entre « luxuriant » et « luxurieux » ?",
        "options": ["Luxuriant qualifie une végétation abondante et florissante, luxurieux se rapporte à la débauche morale et au vice charnel", "Luxuriant s'applique aux personnes riches, luxurieux aux jardins publics", "Ce sont deux synonymes stricts issus du latin luxus"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1894",
        "question": "Quelle expression française remplace le terme anglo-saxon « feedback » dans les évaluations ?",
        "options": ["Rétroaction (ou retour d'information, appréciation)", "Écho vocal de fond", "Bruit de microphone"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1895",
        "question": "Pourquoi dit-on « avoir affaire à quelqu'un » et non « avoir à faire à quelqu'un » ?",
        "options": ["Parce que l'expression signifie « être confronté à quelqu'un ou en relation avec lui » (le nom affaire s'écrit en un mot)", "Parce que le verbe faire est interdit avec la préposition à", "Parce qu'il s'agit d'un gallicisme du XVIIe siècle"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1896",
        "question": "Quelle est la différence entre « judicieux » et « juridique » ?",
        "options": ["Judicieux signifie sage, pertinent et plein de bon sens, juridique se rapporte aux règles du droit", "Judicieux signifie coupable au tribunal, juridique signifie honnête", "Ces deux termes sont parfaitement interchangeables"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1897",
        "question": "Quelle est la bonne graphie : « de plain-pied » ou « de plein pied » ?",
        "options": ["« De plain-pied » (du vieux français plain signifiant plat, uni)", "« De plein pied »", "« De pleins pieds »"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1898",
        "question": "Quel pléonasme figure dans l'énoncé : « Un bel avenir futur s'offre à cette jeunesse » ?",
        "options": ["L'avenir étant par nature ce qui adviendra dans le futur, l'association des deux mots est redondante", "Le mot bel ne s'accorde pas avec avenir", "S'offre ne s'emploie qu'avec des cadeaux matériels"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1899",
        "question": "Quelle nuance oppose « décade » et « décennie » en français soigné ?",
        "options": ["Une décade est une période de dix jours (ou une division de livre), une décennie est une période de dix ans", "Une décade dure dix ans, une décennie dure dix siècles", "Les deux mots sont strictement synonymes pour désigner dix ans"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1900",
        "question": "Quelle faute trouve-t-on dans la phrase : « Ils se sont convenus d'un accord » ?",
        "options": ["On doit dire « ils ont convenu d'un accord » ou « ils sont convenus d'un accord » (le verbe convenir n'est pas pronominal à ce sens)", "L'accord du participe est au féminin", "Le mot accord est un anglicisme"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1901",
        "question": "Quelle est la différence entre « compréhensible » et « compréhensif » ?",
        "options": ["Compréhensible qualifie ce qui peut être compris par l'intelligence, compréhensif qualifie une personne indulgente et bienveillante", "Compréhensible signifie poli, compréhensif signifie silencieux", "Il n'y a aucune différence d'emploi"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1902",
        "question": "Quel terme français équivalent remplace le mot anglais « sponsor » dans le mécénat ?",
        "options": ["Commanditaire (ou parrain)", "Donateur aveugle", "Banquier d'honneur"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1903",
        "question": "Quelle phrase est correcte concernant le mot « espèce » ?",
        "options": ["C'est une espèce de génie (espèce est un nom féminin).", "C'est un espèce de génie.", "C'est un espèce d'écrivain."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1904",
        "question": "Quelle est la nuance de sens entre « infecter » et « empester » ?",
        "options": ["Infecter renvoie à une contagion par des germes ou toxines, empester signifie répandre une odeur extrêmement fétide", "Infecter concerne l'eau potable, empester s'applique aux plaies chirurgicales", "Ce sont deux mots synonymes sans distinction d'usage"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1905",
        "question": "Quel pléonasme vicieux trouve-t-on dans « Joindre ensemble les documents » ?",
        "options": ["Joindre implique déjà la réunion ou la mise en commun", "Les documents ne peuvent être que joints", "Le verbe joindre ne prend pas de complément direct"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1906",
        "question": "Quelle est la distinction entre « amoral » et « immoral » ?",
        "options": ["Amoral qualifie ce qui est étranger à la notion de morale (neutre), immoral qualifie ce qui viole sciemment les règles de la morale", "Amoral qualifie un saint, immoral qualifie un animal sauvage", "Ce sont des synonymes parfaits"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    {
        "id": "fr_1907",
        "question": "Pourquoi la forme « pallier le problème » est-elle préférable à « solutionner le problème » ?",
        "options": ["Parce que le verbe « résoudre » (ou « remédier à ») est le terme correct de la langue française, « solutionner » étant un barbarisme inutile", "Parce que « pallier » signifie supprimer définitivement", "Parce que les deux verbes signifient la même chose"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },

    # --- VOCABULAIRE & REGISTRES DE LANGUE (31 questions: fr_1908 - fr_1938) ---
    {
        "id": "fr_1908",
        "question": "Que signifie l'adjectif « madré » appliqué à un personnage rusé ?",
        "options": ["Fin, rusé, roué et difficile à tromper sous des dehors simples", "Qui est d'une grande naïveté enfantine", "Qui souffre d'une fièvre tropicale"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1909",
        "question": "Quel terme appartient au registre soutenu pour désigner les voyages ou déplacements lointains ?",
        "options": ["Des pérégrinations", "Des virées", "Des balades"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1910",
        "question": "Que qualifie le terme « amphigourique » appliqué à un discours ou un texte ?",
        "options": ["Obscur, confus, embrouillé et prétentieux jusqu'au galimatias", "Limpide, bref et percutant", "Poétique et harmonieux"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1911",
        "question": "Quel est l'antonyme exact de l'adjectif « parcimonieux » ?",
        "options": ["Prodigue (ou généreux, dépensier)", "Avare", "Mégotier"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1912",
        "question": "Que signifie le nom féminin « concupiscence » en morale et théologie ?",
        "options": ["Le désir excessif des plaisirs matériels, sensuels ou terrestres", "La vertu de charité envers les indigents", "L'étude scrupuleuse des textes anciens"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1913",
        "question": "Quel mot du registre familier désigne un ami intime ou camarade de longue date ?",
        "options": ["Un pote (ou un copain)", "Un condisciple", "Un compère"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1914",
        "question": "Que qualifie le mot « caustique » au sens figuré ?",
        "options": ["Un humour mordant, acerbe, blessant et satirique", "Une saveur très douce et sucrée", "Une voix particulièrement suave"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1915",
        "question": "Quel est le sens de l'adjectif « patibulaire » ?",
        "options": ["Qui a un aspect inquiétant, louche et sinistre évoquant le gibet de justice", "Qui est d'une gaieté communicative", "Qui souffre d'une maladie respiratoire"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1916",
        "question": "Dans le registre familier, que signifie le verbe « roupiller » ?",
        "options": ["Dormir profondément", "Manger de bon appétit", "Chanter faux"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1917",
        "question": "Que désigne la « mansuétude » en registre soutenu ?",
        "options": ["Une disposition d'esprit douce, bienveillante, clémente et indulgente au pardon", "Une cruauté impitoyable envers les vaincus", "Une ambition politique insatiable"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1918",
        "question": "Quel préfixe grec signifie « à distance » ou « au loin » ?",
        "options": ["Télé- (ex: téléphone, télévision)", "Micro-", "Auto-"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1919",
        "question": "Quel est le registre de la phrase : « Il a cassé sa pipe hier soir » ?",
        "options": ["Familier (ou populaire)", "Soutenu", "Scientifique"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1920",
        "question": "Que signifie le substantif masculin « opprobre » ?",
        "options": ["La honte publique extrême, le déshonneur ou l'ignominie infligée à quelqu'un", "Une gloire éclatante célébrée par la patrie", "Un traité de paix signé entre deux nations"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1921",
        "question": "Quel mot désigne un discours pompeux, verbeux et dénué de tout sens réel ?",
        "options": ["Un galimatias", "Un sonnet", "Une épigramme"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1922",
        "question": "Que qualifie l'adjectif « suranné » ?",
        "options": ["Ce qui est démodé, vieillot, désuet et qui appartient à une époque révolue", "Ce qui est d'une jeunesse insolente", "Ce qui est d'un éclat étincelant"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1923",
        "question": "Dans le registre familier, que signifie « se faire pincer » ?",
        "options": ["Se faire attraper, surprendre ou arrêter en flagrant délit", "Se faire vacciner par une infirmière", "Gagner un lot lors d'une tombola"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1924",
        "question": "Que signifie l'adjectif « sardonique » appliqué à un sourire ou un rire ?",
        "options": ["Moqueur, méchant, amer et cruel", "Franc, joyeux et spontané", "Triste et désespéré"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1925",
        "question": "Quel est le synonyme soutenu de « nourriture » ou « repas » ?",
        "options": ["Les victuailles (ou la pitance, les mets)", "La tambouille", "La bouffe"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1926",
        "question": "Que désigne la « flagornerie » ?",
        "options": ["Une flatterie basse, servile et hypocrite envers les puissants", "Une attaque militaire à l'arme lourde", "Une mélodie jouée à la flûte traversière"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1927",
        "question": "Quel mot du registre familier signifie « être pressé » ou « se dépêcher » ?",
        "options": ["Se grouiller (ou se magner)", "S'assoupir", "Prendre son temps"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1928",
        "question": "Que signifie l'adjectif « hétéroclite » ?",
        "options": ["Composé d'éléments disparates, variés et qui ne s'accordent pas harmonieusement", "Fait d'une seule et même matière homogène", "Parfaitement symétrique"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1929",
        "question": "Quel mot savant désigne l'adoration ou l'idolâtrie exagérée vouée à une personne ou un objet ?",
        "options": ["L'idolâtrie (ou le culte)", "L'iconoclasme", "La réprobation"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1930",
        "question": "Que qualifie l'adjectif « truculent » dans la description d'une saveur ou d'une personnalité ?",
        "options": ["Haut en couleur, savoureux, pittoresque et plein de vitalité gaillarde", "Fade, timoré et sans consistance", "Sinistre et morbide"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1931",
        "question": "Dans le registre familier, que désigne « un navet » dans le domaine artistique ?",
        "options": ["Un film ou une œuvre de très mauvaise qualité, sans intérêt artistique", "Un chef-d'œuvre récompensé au festival de Cannes", "Un documentaire animalier"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1932",
        "question": "Que signifie l'adjectif « lénifiant » ?",
        "options": ["Qui apaise, calme la douleur mais engourdit ou endort la vigilance", "Qui provoque une colère explosive", "Qui accélère le rythme cardiaque"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1933",
        "question": "Quel terme désigne l'art et la manière de bien préparer les mets culinaires de qualité ?",
        "options": ["La gastronomie", "L'agronomie", "L'astronomie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1934",
        "question": "Que qualifie l'adjectif « chimérique » ?",
        "options": ["Ce qui relève d'une illusion vaine, d'un rêve impossible sans fondement réel", "Ce qui est prouvé par des expériences scientifiques", "Ce qui coûte une fortune colossale"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1935",
        "question": "Quel mot du registre familier signifie « être trompé » ou « berné » ?",
        "options": ["Être pigeonné (ou être roulé)", "Être récompensé", "Être couronné"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1936",
        "question": "Que signifie le substantif « panache » au sens moral ?",
        "options": ["Une fière allure, du brio, de la bravoure et de l'élégance chevaleresque face au danger", "Un chapeau orné de plumes de paon", "Une couardise dissimulée"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1937",
        "question": "Quel mot désigne la rupture violente d'une relation amicale ou d'un traité d'alliance ?",
        "options": ["La rupture (ou la brouille, la scission)", "La conciliation", "La communion"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulaire & Registres de langue"
    },
    {
        "id": "fr_1938",
        "question": "Que qualifie le terme « laconisme » ?",
        "options": ["La concision extrême et la sobriété dans l'expression orale ou écrite", "La prolixité interminable d'un discours d'avocat", "L'usage excessif d'anglicismes"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulaire & Registres de langue"
    },

    # --- FIGURES DE STYLE & RHÉTORIQUE (31 questions: fr_1939 - fr_1969) ---
    {
        "id": "fr_1939",
        "question": "Quelle figure de style caractérise l'association de termes contraires dans « Une douce violence » ?",
        "options": ["Un oxymore", "Une hyperbole", "Une litote"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1940",
        "question": "Dans « Il a un cœur de pierre », quelle figure identifie le cœur à un matériau dur sans outil comparatif ?",
        "options": ["Une métaphore", "Une comparaison", "Une métonymie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1941",
        "question": "Quelle figure de style consiste à répéter le même mot en tête de plusieurs membres de phrase consécutifs ?",
        "options": ["L'anaphore", "L'épiphore", "L'hypallage"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1942",
        "question": "Dans « Va, cours, vole ! », quelle figure ordonne les verbes selon une intensité dramatique croissante ?",
        "options": ["Une gradation ascendante", "Une litote", "Un oxymore"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1943",
        "question": "Quelle figure consiste à dire le contraire de ce que l'on pense par pure ironie mordante ?",
        "options": ["L'antiphrase", "La prétérition", "L'allégorie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1944",
        "question": "Dans « Écouter du Mozart », quelle figure de style remplace l'œuvre musicale par le nom de son compositeur ?",
        "options": ["Une métonymie de l'auteur pour l'œuvre", "Une métaphore filée", "Une antiphrase"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1945",
        "question": "Quelle figure atténue une idée pénible en disant le moins pour suggérer le plus (ex: « Il n'est pas maladroit » pour dire qu'il est très habile) ?",
        "options": ["La litote", "L'hyperbole", "Le chiasme"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1946",
        "question": "Dans « Le vent pleurait sous la porte », quelle figure prête à un élément naturel inanimé un sentiment humain ?",
        "options": ["La personnification", "La métonymie", "L'oxymore"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1947",
        "question": "Quelle figure de style repose sur une exagération volontaire et démesurée de la réalité (ex: « Un sac pesant une tonne ») ?",
        "options": ["L'hyperbole", "L'euphémisme", "L'ellipse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1948",
        "question": "Dans « Il a passé l'arme à gauche » pour annoncer un décès, quelle figure adoucit l'expression ?",
        "options": ["Un euphémisme", "Une litote", "Une antithèse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1949",
        "question": "Quelle figure de style dispose les éléments selon la structure croisée en miroir ABBA (ex: « Blanc bonnet et bonnet blanc ») ?",
        "options": ["Le chiasme", "L'anaphore", "L'allitération"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1950",
        "question": "Dans « L'astre du jour » pour désigner le Soleil, quelle figure remplace le mot courant par une locution poétique ?",
        "options": ["Une périphrase", "Une métonymie", "Une synesthésie"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1951",
        "question": "Quelle figure consiste à affirmer que l'on ne parlera pas d'un sujet tout en l'évoquant avec insistance ?",
        "options": ["La prétérition", "La prosopopée", "L'anacoluthe"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1952",
        "question": "Dans « Les rumeurs volaient de bouche en bouche », quelle figure attribue au bruit des ailes d'oiseau ?",
        "options": ["Une métaphore", "Une antithèse", "Un zeugma"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1953",
        "question": "Quelle figure consiste en la rupture imprévue de la construction syntaxique d'une phrase ?",
        "options": ["L'anacoluthe", "L'hyperbate", "L'épanadiplose"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1954",
        "question": "Dans « Cette obscure clarté qui tombe des étoiles » (Corneille), quelle figure accouple deux termes opposés ?",
        "options": ["Un oxymore", "Une métonymie", "Une litote"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1955",
        "question": "Quelle figure consiste à prêter la parole à un absent, un mort ou une entité abstraite ?",
        "options": ["La prosopopée", "L'apostrophe", "L'allégorie"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1956",
        "question": "Dans « Il mangeait des yeux le festin », quelle figure métaphorique traduit la gourmandise du regard ?",
        "options": ["Une métaphore", "Un euphémisme", "Une litote"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1957",
        "question": "Quelle figure consiste à omettre des mots faciles à deviner pour accélérer la cadence d'une réplique ?",
        "options": ["L'ellipse", "L'anaphore", "L'hyperbate"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1958",
        "question": "Dans « Des parfums frais comme des chairs d'enfants » (Baudelaire), quelle figure mêle les sensations olfactives et tactiles ?",
        "options": ["Une synesthésie", "Une tautologie", "Un zeugma"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1959",
        "question": "Quelle figure coordonne abusivement un élément abstrait et un élément concret sur le même verbe (ex: « Il prit la mouche et la porte ») ?",
        "options": ["Le zeugma", "Le chiasme", "L'antithèse"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1960",
        "question": "Dans « Le fer a parlé » pour désigner un affrontement à l'épée, quelle figure emploie la matière pour l'objet ?",
        "options": ["Une métonymie", "Une allégorie", "Un oxymore"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1961",
        "question": "Quelle figure consiste à poser une question dont la réponse est déjà évidente pour tous ?",
        "options": ["La question rhétorique", "L'interrogation totale", "L'aposiopèse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1962",
        "question": "Dans « Il est fort comme un bœuf », quelle figure emploie le mot « comme » pour comparer ?",
        "options": ["La comparaison", "La métaphore", "L'oxymore"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1963",
        "question": "Quelle figure consiste à répéter la même consonne dans un vers pour créer une résonance sonore expressive ?",
        "options": ["L'allitération", "L'assonance", "La synérèse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1964",
        "question": "Dans « Je vis, je meurs ; je me brûle et me noie » (Louise Labé), quelle figure oppose terme à terme des sensations antinomiques ?",
        "options": ["L'antithèse", "L'anaphore", "L'ellipse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1965",
        "question": "Quelle figure consiste à interrompre une phrase au milieu en laissant le sens en suspens par des points de suspension ?",
        "options": ["L'aposiopèse", "L'anacoluthe", "La polysyndète"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1966",
        "question": "Dans « Cent têtes couronnées » pour désigner cent rois et reines, quelle figure désigne les monarques par leur attribut ?",
        "options": ["Une métonymie (ou synecdoque)", "Une antiphrase", "Un euphémisme"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1967",
        "question": "Quelle figure consiste à reprendre le même mot à la fin de propositions successives ?",
        "options": ["L'épiphore", "L'anaphore", "Le chiasme"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1968",
        "question": "Dans « Un grand destin commence, un grand destin s'achève » (Corneille), quelle figure répète l'amorce de chaque vers ?",
        "options": ["L'anaphore", "Le zeugma", "La litote"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },
    {
        "id": "fr_1969",
        "question": "Quelle figure consiste en la répétition superflue d'une idée déjà énoncée (ex: « Un petit nain ») ?",
        "options": ["Un pléonasme", "Une métonymie", "Une comparaison"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Figures de style & Rhétorique"
    },

    # --- LITTÉRATURE & CULTURE LITTÉRAIRE (31 questions: fr_1970 - fr_2000) ---
    {
        "id": "fr_1970",
        "question": "Quel auteur dramatique a écrit la comédie classique « Le Tartuffe ou l'Imposteur » en 1664 ?",
        "options": ["Molière", "Pierre Corneille", "Jean Racine"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1971",
        "question": "Dans quel roman d'Albert Camus le narrateur Meursault commet-il un meurtre sur une plage écrasée de soleil à Alger ?",
        "options": ["L'Étranger", "La Peste", "La Chute"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1972",
        "question": "Quel poète français est l'auteur du sonnet « Correspondances » établissant les synesthésies dans « Les Fleurs du mal » ?",
        "options": ["Charles Baudelaire", "Paul Verlaine", "Stéphane Mallarmé"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1973",
        "question": "Qui a rédigé « Les Rêveries du promeneur solitaire » à la fin du XVIIIe siècle ?",
        "options": ["Jean-Jacques Rousseau", "Denis Diderot", "Montesquieu"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1974",
        "question": "Quel grand poète et dramaturge romantique a écrit le drame révolutionnaire « Hernani » en 1830 ?",
        "options": ["Victor Hugo", "Alfred de Musset", "Alexandre Dumas"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1975",
        "question": "Quel romancier réaliste a écrit « Le Rouge et le Noir » mettant en scène les ambitions de Julien Sorel ?",
        "options": ["Stendhal", "Honoré de Balzac", "Gustave Flaubert"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1976",
        "question": "Qui a écrit la tragédie classique « Bérénice » (1670) consacrée au déchirement d'un amour impossible ?",
        "options": ["Jean Racine", "Pierre Corneille", "Molière"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1977",
        "question": "Dans quel roman d'Émile Zola découvre-t-on les ravages de l'alcoolisme chez Gervaise Macquart dans les faubourgs parisiens ?",
        "options": ["L'Assommoir", "Germinal", "Nana"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1978",
        "question": "Quel poète et écrivain français a écrit « Le Petit Prince », œuvre traduite dans des centaines de langues ?",
        "options": ["Antoine de Saint-Exupéry", "Jean Giono", "Jacques Prévert"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1979",
        "question": "Quel écrivain humaniste de la Renaissance est célèbre pour avoir écrit les aventures de Gargantua et Pantagruel ?",
        "options": ["François Rabelais", "Michel de Montaigne", "Clément Marot"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1980",
        "question": "Combien de vers compose un sonnet classique régulier en poésie française ?",
        "options": ["Quatorze vers (deux quatrains et deux tercets)", "Douze vers", "Seize vers"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1981",
        "question": "Dans quelle comédie de Beaumarchais le valet Figaro défend-il son droit au bonheur face au Comte Almaviva ?",
        "options": ["Le Mariage de Figaro", "Le Barbier de Séville", "La Mère coupable"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1982",
        "question": "Quel philosophe a rédigé « L'Émile ou De l'éducation » exposant ses thèses novatrices sur l'apprentissage naturel ?",
        "options": ["Jean-Jacques Rousseau", "Voltaire", "Diderot"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1983",
        "question": "Quel poète a écrit « Paroles » (1946), recueil populaire contenant « Barbara » et « Les Feuilles mortes » ?",
        "options": ["Jacques Prévert", "Paul Éluard", "Louis Aragon"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1984",
        "question": "Quel écrivain sénégalais et académicien français a été l'un des pères fondateurs de la « Négritude » poétique ?",
        "options": ["Léopold Sédar Senghor", "Aimé Césaire", "Cheikh Hamidou Kane"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1985",
        "question": "Dans « Cyrano de Bergerac », quel est le défaut physique légendaire du héros gascon épris de sa cousine Roxane ?",
        "options": ["Un nez proéminent et démesuré", "Une bosse dorsale", "Une claudication marquée"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1986",
        "question": "Quel écrivain martiniquais a composé le chef-d'œuvre poétique « Cahier d'un retour au pays natal » (1939) ?",
        "options": ["Aimé Césaire", "Frantz Fanon", "Édouard Glissant"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1987",
        "question": "Qui a écrit la pièce comique et féroce « Ubu Roi » créée en 1896 qui ouvre la voie au surréalisme ?",
        "options": ["Alfred Jarry", "Guillaume Apollinaire", "Tristan Tzara"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1988",
        "question": "Quel roman de Gustave Flaubert se déroule dans la cité antique de Carthage lors de la révolte des mercenaires ?",
        "options": ["Salammbô", "Madame Bovary", "Bouvard et Pécuchet"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1989",
        "question": "Quel dramaturge a écrit « Lorenzaccio » (1834), l'un des plus grands drames romantiques du théâtre français ?",
        "options": ["Alfred de Musset", "Victor Hugo", "Théophile Gautier"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1990",
        "question": "Quel poète surréaliste a composé « Capitale de la douleur » en 1926 ?",
        "options": ["Paul Éluard", "André Breton", "Robert Desnos"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1991",
        "question": "Quel roman de François Mauriac brosse le portrait vénéneux d'une empoisonneuse bourgeoise dans les Landes ?",
        "options": ["Thérèse Desqueyroux", "Le Nœud de vipères", "Le Mystère Frontenac"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1992",
        "question": "Quelle grande romancière a écrit « Les Mémoires d'Hadrien » et « L'Œuvre au noir » ?",
        "options": ["Marguerite Yourcenar", "Colette", "Marguerite Duras"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1993",
        "question": "Dans quel conte philosophique de Voltaire suit-on les pérégrinations d'un géant venu de l'étoile Sirius ?",
        "options": ["Micromégas", "Zadig", "Candide"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1994",
        "question": "Quel écrivain du XIXe siècle a créé le gentleman-cambrioleur Arsène Lupin ?",
        "options": ["Maurice Leblanc", "Gaston Leroux", "Arthur Conan Doyle"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1995",
        "question": "Qui a écrit « Les Chants de Maldoror » sous le pseudonyme du comte de Lautréamont ?",
        "options": ["Isidore Ducasse", "Gérard de Nerval", "Aloysius Bertrand"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1996",
        "question": "Quel roman de Guy de Maupassant relate la vie désenchantée de Jeanne, de ses espérances de jeune fille à ses déceptions ?",
        "options": ["Une vie", "Bel-Ami", "Mont-Oriol"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1997",
        "question": "Quel mouvement littéraire des années 1950 représenté par Robbe-Grillet et Butor a remis en question l'intrigue et le personnage traditionnels ?",
        "options": ["Le Nouveau Roman", "Le Surréalisme", "Le Naturalisme"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1998",
        "question": "Dans quelle tragédie classique de Corneille Chimène doit-elle demander la tête de l'homme qu'elle aime pour venger son père ?",
        "options": ["Le Cid", "Polyeucte", "Cinna"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_1999",
        "question": "Qui a rédigé « Les Caractères ou les Mœurs de ce siècle » (1688), galerie satirique de portraits moraux sous Louis XIV ?",
        "options": ["Jean de La Bruyère", "François de La Rochefoucauld", "Saint-Simon"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Littérature & Culture littéraire"
    },
    {
        "id": "fr_2000",
        "question": "Quelle célèbre institution fondée par Richelieu en 1635 a pour mission historique de veiller sur la langue française et de composer son dictionnaire ?",
        "options": ["L'Académie française", "Le Collège de France", "La Comédie-Française"],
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

    print(f"Batch 09 appended successfully! Total in french.json: {len(data)}")

if __name__ == '__main__':
    main()
