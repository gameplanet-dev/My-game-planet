# -*- coding: utf-8 -*-
import json
import sys

replacements = {
    'fr_1292': {
        'id': 'fr_1292',
        'question': 'Que signifie l\'expression « faire contre mauvaise fortune bon cœur » ?',
        'options': ['Rester courageux, patient et optimiste face à l\'adversité ou aux épreuves', 'Donner tout son argent aux œuvres caritatives', 'Changer subitement de métier après une faillite'],
        'answer': 0,
        'difficulty': 'medium',
        'category': 'Expressions idiomatiques & Proverbes'
    },
    'fr_1296': {
        'id': 'fr_1296',
        'question': 'Que signifie le proverbe « Qui trop embrasse mal étreint » ?',
        'options': ['Celui qui entreprend trop de choses à la fois risque de n\'en réussir aucune', 'L\'affection excessive étouffe les relations amoureuses', 'Il faut saluer chaleureusement tous ses hôtes'],
        'answer': 0,
        'difficulty': 'medium',
        'category': 'Expressions idiomatiques & Proverbes'
    },
    'fr_1297': {
        'id': 'fr_1297',
        'question': 'Que signifie le proverbe « Il ne faut pas réveiller le chat qui dort » ?',
        'options': ['Il ne faut pas raviver imprudemment une querelle ou s\'exposer à un danger assoupi', 'Les animaux familiers ont besoin d\'un sommeil réparateur', 'Il faut toujours marcher sur la pointe des pieds la nuit'],
        'answer': 0,
        'difficulty': 'easy',
        'category': 'Expressions idiomatiques & Proverbes'
    },
    'fr_1301': {
        'id': 'fr_1301',
        'question': 'Que veut dire l\'expression « battre le fer pendant qu\'il est chaud » ?',
        'options': ['Agir sans tarder au moment où la situation est la plus propice et favorable', 'Pratiquer la ferronnerie d\'art dans une forge traditionnelle', 'Éviter tout contact avec des objets métalliques brûlants'],
        'answer': 0,
        'difficulty': 'easy',
        'category': 'Expressions idiomatiques & Proverbes'
    },
    'fr_1305': {
        'id': 'fr_1305',
        'question': 'Que signifie le proverbe « À chaque jour suffit sa peine » ?',
        'options': ['Il convient d\'affronter les difficultés du jour présent sans s\'inquiéter par avance de celles du lendemain', 'Chaque travailleur mérite son salaire quotidien', 'Les journées pluvieuses sont propices à la méditation'],
        'answer': 0,
        'difficulty': 'medium',
        'category': 'Expressions idiomatiques & Proverbes'
    },
    'fr_1311': {
        'id': 'fr_1311',
        'question': 'Que veut dire « tirer les ficelles » dans une organisation ?',
        'options': ['Diriger et manœuvrer en coulisse de manière secrète ou influente', 'Installer des câblages électriques dans un bâtiment neuf', 'Animer un spectacle de marionnettes pour enfants'],
        'answer': 0,
        'difficulty': 'easy',
        'category': 'Expressions idiomatiques & Proverbes'
    },
    'fr_1357': {
        'id': 'fr_1357',
        'question': 'Quel est le pluriel du mot « gouvernail » ?',
        'options': ['Des gouvernails', 'Des gouvernaux', 'Des gouvernailles'],
        'answer': 0,
        'difficulty': 'easy',
        'category': 'Orthographe & Accords'
    },
    'fr_1375': {
        'id': 'fr_1375',
        'question': 'Quelle est la différence entre « élucider » et « éluder » ?',
        'options': ['Élucider signifie éclaircir une énigme difficile, éluder signifie esquiver adroitement une question', 'Élucider signifie fuir en courant, éluder signifie briller dans la nuit', 'Ce sont deux termes interchangeables sans nuance de sens'],
        'answer': 0,
        'difficulty': 'medium',
        'category': 'Difficultés & Pièges de la langue'
    },
    'fr_1396': {
        'id': 'fr_1396',
        'question': 'Quelle est la nuance de sens entre « prescrire » et « proscrire » ?',
        'options': ['Prescrire signifie ordonner ou recommander formellement, proscrire signifie interdire ou bannir', 'Prescrire signifie interdire, proscrire signifie encourager vivement', 'Les deux verbes sont rigoureusement synonymes en droit'],
        'answer': 0,
        'difficulty': 'easy',
        'category': 'Difficultés & Pièges de la langue'
    },
    'fr_1423': {
        'id': 'fr_1423',
        'question': 'Que signifie l\'adjectif « truculent » en français soigné ?',
        'options': ['Qui a une vitalité pittoresque, truculente, haute en couleur et pleine de verdeur', 'Qui est d\'une pâleur maladive et sans énergie', 'Qui agit avec une cruauté sanguinaire et barbare'],
        'answer': 0,
        'difficulty': 'medium',
        'category': 'Vocabulaire & Registres de langue'
    },
    'fr_1430': {
        'id': 'fr_1430',
        'question': 'Que signifie l\'adjectif « protéiforme » ?',
        'options': ['Qui change fréquemment de forme ou présente des aspects très variés', 'Qui est fait d\'une seule matière indivisible', 'Qui se nourrit exclusivement de protéines végétales'],
        'answer': 0,
        'difficulty': 'medium',
        'category': 'Vocabulaire & Registres de langue'
    }
}

def main():
    sys.path.append('tool')
    from append_french_batch_07 import new_questions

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

    print(f"Batch 07 appended successfully! Total in french.json: {len(data)}")

if __name__ == '__main__':
    main()
