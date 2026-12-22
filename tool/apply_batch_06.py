# -*- coding: utf-8 -*-
import json
import sys

replacements = {
    'fr_1038': {
        'id': 'fr_1038',
        'question': 'Que signifie l\'expression « manger son pain blanc le premier » ?',
        'options': ['Profiter du meilleur d\'une situation avant de connaître les difficultés', 'Adopter un régime alimentaire raffiné et coûteux', 'Faire des réserves de céréales en prévision de l\'hiver'],
        'answer': 0,
        'difficulty': 'medium',
        'category': 'Expressions idiomatiques & Proverbes'
    },
    'fr_1043': {
        'id': 'fr_1043',
        'question': 'Que signifie « avoir le cœur sur la main » ?',
        'options': ['Être d\'une grande générosité et prompt à secourir son prochain', 'Souffrir d\'une pathologie cardiovasculaire congénitale', 'Faire preuve de naïveté excessive en affaires'],
        'answer': 0,
        'difficulty': 'easy',
        'category': 'Expressions idiomatiques & Proverbes'
    },
    'fr_1044': {
        'id': 'fr_1044',
        'question': 'Que veut dire « ne pas être sorti de l\'auberge » ?',
        'options': ['Avoir encore de très nombreux problèmes ou obstacles à surmonter', 'Être retenu prisonnier dans un établissement hôtelier', 'Faire une fête prolongée jusqu\'au petit matin'],
        'answer': 0,
        'difficulty': 'easy',
        'category': 'Expressions idiomatiques & Proverbes'
    },
    'fr_1051': {
        'id': 'fr_1051',
        'question': 'Que signifie le proverbe « Ventre affamé n\'a point d\'oreilles » ?',
        'options': ['Celui qui est tourmenté par la faim n\'écoute aucun discours ni conseil', 'La sous-alimentation cause une dégradation auditive irréversible', 'Il convient de manger en silence pour faciliter la digestion'],
        'answer': 0,
        'difficulty': 'medium',
        'category': 'Expressions idiomatiques & Proverbes'
    },
    'fr_1055': {
        'id': 'fr_1055',
        'question': 'Que veut dire « tirer les marrons du feu » ?',
        'options': ['Tirer habilement profit des risques pris par une autre personne à sa place', 'Préparer un repas de fête traditionnel au coin du feu', 'Secourir des objets précieux lors d\'un incendie de forêt'],
        'answer': 0,
        'difficulty': 'medium',
        'category': 'Expressions idiomatiques & Proverbes'
    },
    'fr_1056': {
        'id': 'fr_1056',
        'question': 'Que signifie l\'expression « tirer le diable par la queue » ?',
        'options': ['Vivre dans une extrême pauvreté et avoir du mal à joindre les deux bouts', 'Pratiquer la magie noire lors de rituels médiévaux', 'Provoquer délibérément une dispute sans motif valable'],
        'answer': 0,
        'difficulty': 'easy',
        'category': 'Expressions idiomatiques & Proverbes'
    },
    'fr_1060': {
        'id': 'fr_1060',
        'question': 'Que veut dire l\'expression « jeter le manche après la cognée » ?',
        'options': ['Renoncer définitivement à une entreprise par profond découragement', 'Casser un outil de travail par manque de précaution', 'Lancer un défi martial à son adversaire direct'],
        'answer': 0,
        'difficulty': 'hard',
        'category': 'Expressions idiomatiques & Proverbes'
    },
    'fr_1127': {
        'id': 'fr_1127',
        'question': 'Quelle est la nuance de sens entre « perpétrer » et « perpétuer » ?',
        'options': ['Perpétrer signifie commettre un forfait ou un crime, perpétuer signifie faire durer dans le temps', 'Perpétrer signifie bâtir un édifice, perpétuer signifie détruire par le feu', 'Ce sont deux variantes orthographiques d\'un même verbe transitif'],
        'answer': 0,
        'difficulty': 'medium',
        'category': 'Difficultés & Pièges de la langue'
    },
    'fr_1131': {
        'id': 'fr_1131',
        'question': 'Quelle est la différence entre « décerner » et « discerner » ?',
        'options': ['Décerner signifie attribuer une récompense ou un titre, discerner signifie percevoir distinctement par l\'esprit ou les sens', 'Décerner concerne la médecine légale, discerner s\'applique uniquement à l\'optique', 'Ces deux termes sont rigoureusement synonymes et interchangeables'],
        'answer': 0,
        'difficulty': 'medium',
        'category': 'Difficultés & Pièges de la langue'
    },
    'fr_1189': {
        'id': 'fr_1189',
        'question': 'Dans « Une voile s\'éloigna à l\'horizon », quelle figure désigne un navire par une de ses composantes ?',
        'options': ['Une synecdoque (la partie pour le tout)', 'Une antiphrase', 'Un oxymore'],
        'answer': 0,
        'difficulty': 'medium',
        'category': 'Figures de style & Rhétorique'
    },
    'fr_1248': {
        'id': 'fr_1248',
        'question': 'Dans quelle pièce théâtrale de Jean-Paul Sartre trouve-t-on la célèbre citation « L\'enfer, c\'est les autres » ?',
        'options': ['Huis clos', 'Les Mains sales', 'Les Mouches'],
        'answer': 0,
        'difficulty': 'easy',
        'category': 'Littérature & Culture littéraire'
    }
}

def main():
    sys.path.append('tool')
    from append_french_batch_06 import new_questions

    for i, q in enumerate(new_questions):
        if q['id'] in replacements:
            new_questions[i] = replacements[q['id']]

    with open('questions/languages/french.json', 'r', encoding='utf-8') as f:
        data = json.load(f)

    existing_ids = {q['id'] for q in data}
    existing_texts = {q['question'].strip().lower() for q in data}

    for q in new_questions:
        assert q['id'] not in existing_ids, f"Duplicate ID: {q['id']}"
        assert q['question'].strip().lower() not in existing_texts, f"Duplicate question: {q['question']}"
        assert len(q['options']) == 3, f"Not 3 options: {q['id']}"
        assert 0 <= q['answer'] <= 2, f"Answer out of range: {q['id']}"
        assert q['difficulty'] in ['easy', 'medium', 'hard', 'expert']
        assert q['category']
        for opt in q['options']:
            assert opt.strip()
        existing_texts.add(q['question'].strip().lower())
        existing_ids.add(q['id'])

    data.extend(new_questions)

    with open('questions/languages/french.json', 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=2)

    print(f"Batch 06 appended successfully! Total in french.json: {len(data)}")

if __name__ == '__main__':
    main()
