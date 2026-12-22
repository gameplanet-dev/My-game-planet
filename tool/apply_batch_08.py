# -*- coding: utf-8 -*-
import json
import sys

replacements = {
    'fr_1538': {
        'id': 'fr_1538',
        'question': 'Que signifie l\'expression « chercher une aiguille dans une botte de foin » ?',
        'options': ['Tenter de trouver une chose minuscule ou introuvable au milieu d\'une masse énorme', 'Faire les foins dans une exploitation agricole', 'Pratiquer la couture avec du fil végétal'],
        'answer': 0,
        'difficulty': 'easy',
        'category': 'Expressions idiomatiques & Proverbes'
    },
    'fr_1544': {
        'id': 'fr_1544',
        'question': 'Que veut dire « se regarder en chiens de faïence » ?',
        'options': ['Se regarder mutuellement avec méfiance, hostilité et sans dire un mot', 'Admirer une collection d\'objets artisanaux précieux', 'Faire semblant d\'être endormi en public'],
        'answer': 0,
        'difficulty': 'medium',
        'category': 'Expressions idiomatiques & Proverbes'
    },
    'fr_1555': {
        'id': 'fr_1555',
        'question': 'Que veut dire « mettre de l\'huile dans les rouages » ?',
        'options': ['Faciliter les relations, apaiser les tensions et rendre le fonctionnement d\'un groupe plus fluide', 'Entretenir le moteur d\'une machine industrielle', 'Graisser une serrure récalcitrante'],
        'answer': 0,
        'difficulty': 'easy',
        'category': 'Expressions idiomatiques & Proverbes'
    },
    'fr_1621': {
        'id': 'fr_1621',
        'question': 'Quel est le pluriel du mot « vantail » ?',
        'options': ['Des vantaux', 'Des vantails', 'Des vantailles'],
        'answer': 0,
        'difficulty': 'medium',
        'category': 'Orthographe & Accords'
    }
}

def main():
    sys.path.append('tool')
    from append_french_batch_08 import new_questions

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

    print(f"Batch 08 appended successfully! Total in french.json: {len(data)}")

if __name__ == '__main__':
    main()
