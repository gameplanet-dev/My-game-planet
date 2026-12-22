# -*- coding: utf-8 -*-
import json
import sys

replacements = {
    'fr_1801': {
        'id': 'fr_1801',
        'question': 'Que signifie le proverbe « À l\'impossible nul n\'est tenu » ?',
        'options': ['On ne peut exiger de quelqu\'un ce qui dépasse raisonnablement ses capacités physiques ou matérielles', 'Tout citoyen doit accomplir des actes héroïques obligatoires', 'Les lois ne s\'appliquent pas lors des crises majeures'],
        'answer': 0,
        'difficulty': 'easy',
        'category': 'Expressions idiomatiques & Proverbes'
    },
    'fr_1810': {
        'id': 'fr_1810',
        'question': 'Que veut dire l\'expression « faire la pluie et le beau temps » ?',
        'options': ['Avoir un pouvoir et une influence prépondérants pour décider souverainement de tout', 'Présenter le bulletin météorologique à la télévision', 'Changer d\'avis constamment selon son humeur'],
        'answer': 0,
        'difficulty': 'easy',
        'category': 'Expressions idiomatiques & Proverbes'
    },
    'fr_1864': {
        'id': 'fr_1864',
        'question': 'Quel est le pluriel du mot « régal » ?',
        'options': ['Des régals', 'Des régaux', 'Des régales'],
        'answer': 0,
        'difficulty': 'easy',
        'category': 'Orthographe & Accords'
    },
    'fr_1868': {
        'id': 'fr_1868',
        'question': 'Comment s\'accorde l\'adjectif de couleur dans : « Elle porte des bottes rouge ... » ?',
        'options': ['bordeaux (invariable car nom employé comme adjectif de couleur)', 'bordeauxes', 'bordeauxe'],
        'answer': 0,
        'difficulty': 'medium',
        'category': 'Orthographe & Accords'
    },
    'fr_1876': {
        'id': 'fr_1876',
        'question': 'Comment s\'accorde le participe passé dans : « Les photos qu\'il nous a ... » ?',
        'options': ['montrées (le COD féminin pluriel « les photos » précède le verbe)', 'montré', 'montrés'],
        'answer': 0,
        'difficulty': 'easy',
        'category': 'Orthographe & Accords'
    },
    'fr_1932': {
        'id': 'fr_1932',
        'question': 'Que signifie l\'adjectif « cauteleux » ?',
        'options': ['Qui agit avec une prudence rusée, dissimulée et hypocrite', 'Qui est d\'une franchise totale et désarmante', 'Qui souffre d\'une blessure superficielle'],
        'answer': 0,
        'difficulty': 'hard',
        'category': 'Vocabulaire & Registres de langue'
    }
}

def main():
    sys.path.append('tool')
    from append_french_batch_09 import new_questions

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

    print(f"Batch 09 appended successfully! Total in french.json: {len(data)}")

if __name__ == '__main__':
    main()
