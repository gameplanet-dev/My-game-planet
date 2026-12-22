# -*- coding: utf-8 -*-
import json

with open('questions/languages/french.json', 'r', encoding='utf-8') as f:
    data = json.load(f)

replacements = {
    "fr_0795": {
        "question": "Que signifie l'expression « mettre son grain de sel » ?",
        "options": [
            "Intervenir de façon inopportune dans une affaire ou discussion qui ne nous concerne pas",
            "Cuisiner un plat avec beaucoup d'épices",
            "Faire une remarque très spirituelle"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Expressions idiomatiques & Proverbes"
    },
    "fr_0825": {
        "question": "Quelle est la différence entre « fruste » et « frustrant » ?",
        "options": [
            "Fruste qualifie un être ou objet rude, grossier et sans finesse; frustrant qualifie ce qui déçoit une attente et engendre de la frustration",
            "Fruste signifie décevant; frustrant signifie mal taillé",
            "Ce sont deux synonymes parfaits"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    "fr_0834": {
        "question": "Quelle est la différence entre « sombrer » et « chavirer » ?",
        "options": [
            "Sombrer signifie couler à pic sous les eaux; chavirer signifie se retourner quille en l'air ou basculer",
            "Sombrer signifie flotter; chavirer signifie couler",
            "Ils ont la même signification maritime sans distinction"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    },
    "fr_0822": {
        "question": "Quelle est la différence entre « esquiver » et « éluder » ?",
        "options": [
            "Esquiver consiste à éviter un coup physique ou un danger par un mouvement rapide; éluder consiste à éviter par adresse ou ruse une question ou un problème",
            "Esquiver s'applique aux questions; éluder s'applique aux coups de poing",
            "Les deux s'appliquent uniquement aux sports de combat"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Difficultés & Pièges de la langue"
    }
}

for q in data:
    if q['id'] in replacements:
        for k, v in replacements[q['id']].items():
            q[k] = v

with open('questions/languages/french.json', 'w', encoding='utf-8') as f:
    json.dump(data, f, ensure_ascii=False, indent=2)

print("Duplicates replaced successfully!")
