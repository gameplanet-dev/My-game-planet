# -*- coding: utf-8 -*-
"""
Replaces duplicate question concepts in english.json with fresh, unique words/concepts.
"""

import json

with open('questions/languages/english.json', 'r', encoding='utf-8') as f:
    data = json.load(f)

replacements = {
    "en_0036": {
        "question": "Which spelling reflects standard American English for the term meaning 'colored'?",
        "options": ["Colored", "Coloured", "Colorred"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    "en_1050": {
        "question": "Which spelling reflects standard British English for the administrative facility?",
        "options": ["Centre", "Center", "Centr"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    # Liaison duplicates: en_1065, en_1472
    "en_1065": {
        "question": "Which is the correct standard spelling for the burial ground?",
        "options": ["Cemetery", "Cemetary", "Cemetrey"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    "en_1472": {
        "question": "Which is the correct standard spelling for the state of intense overwhelming joy?",
        "options": ["Ecstasy", "Ecstacy", "Extasy"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    # Rhythm duplicate: en_1257
    "en_1257": {
        "question": "Which is the correct standard spelling for the brightly colored vivid pinkish flower?",
        "options": ["Fuchsia", "Fuschia", "Fuchia"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    # Supersede duplicates: en_1279, en_1636
    "en_1279": {
        "question": "Which is the correct standard spelling for weight-training equipment with two weights?",
        "options": ["Dumbbell", "Dumbell", "Dumbal"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    "en_1636": {
        "question": "Which is the correct standard spelling for the ancient Egyptian royal ruler?",
        "options": ["Pharaoh", "Pharoah", "Faroh"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    # Conscientious duplicates: en_1258, en_1662
    "en_1258": {
        "question": "Which is the correct standard spelling for word formation that imitates natural sounds?",
        "options": ["Onomatopoeia", "Onomatopeia", "Onomatopoea"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Spelling & Pronunciation"
    },
    "en_1662": {
        "question": "Which is the correct standard spelling for optical camouflage used by soldiers?",
        "options": ["Camouflage", "Camoflage", "Camoflague"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    # Millennium duplicates: en_1285, en_1638
    "en_1285": {
        "question": "Which is the correct standard spelling for emission of light by a substance without high heat?",
        "options": ["Luminescence", "Luminiscence", "Lumenescence"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Spelling & Pronunciation"
    },
    "en_1638": {
        "question": "Which is the correct standard spelling for an optical instrument with rotating mirrors creating patterns?",
        "options": ["Kaleidoscope", "Kalaidoscope", "Kaleidoscop"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    # Silent 'g' duplicates: en_1061, en_1181
    "en_1061": {
        "question": "Which of the following culinary terms contains a silent 'g'?",
        "options": ["Champagne", "Burger", "Spaghetti"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    "en_1181": {
        "question": "In the term 'phlegm', which consonant letter is silent?",
        "options": ["g", "p", "l"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    # Silent 'l' duplicate: en_1188
    "en_1188": {
        "question": "In the word 'almond', which consonant letter is traditionally silent in British RP pronunciation?",
        "options": ["l", "m", "d"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    # Eminent vs imminent: en_1523
    "en_1523": {
        "question": "Choose the correct sentence contrasting 'eminent' and 'imminent':",
        "options": ["The eminent meteorologist predicted an imminent tornado touchdown within the hour.", "The imminent meteorologist predicted an eminent tornado touchdown.", "Both words mean hidden from view."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    # Ingenious vs ingenuous: en_1780
    "en_1780": {
        "question": "Choose the correct usage contrasting 'ingenious' and 'ingenuous':",
        "options": ["The engineer had an ingenious design, while the child possessed an ingenuous honesty.", "The engineer had an ingenuous design, while the child possessed an ingenious honesty.", "Both words describe electrical circuitry."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    # Embarrassment duplicate: en_1644
    "en_1644": {
        "question": "Which is the correct standard spelling for a universally effective remedy?",
        "options": ["Panacea", "Panacia", "Panasea"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    # Mischievous duplicate: en_1262
    "en_1262": {
        "question": "Which is the correct standard spelling for feeling pleasure at another's misfortune?",
        "options": ["Schadenfreude", "Shadenfreude", "Schadenfreud"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    # Definitely duplicate: en_1480
    "en_1480": {
        "question": "Which is the correct standard spelling for having extreme luxury or royal sovereign majesty?",
        "options": ["Sovereignty", "Soverignty", "Sovereignity"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    # Separate duplicate: en_1479
    "en_1479": {
        "question": "Which is the correct standard spelling for the disease characterized by bleeding gums and deficiency of vitamin C?",
        "options": ["Scurvy", "Scurvey", "Skurvy"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    # Playwright duplicates: en_1287, en_1496, en_1656
    "en_1287": {
        "question": "Which is the correct standard spelling for the medical specialty concerned with heart health?",
        "options": ["Cardiology", "Cardeology", "Cardialogy"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    "en_1496": {
        "question": "Which is the correct standard spelling for a leader or leading indicator in a political movement?",
        "options": ["Bellwether", "Bellweather", "Belwether"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    "en_1656": {
        "question": "Which is the correct standard spelling for the winged reptile fossil?",
        "options": ["Pterodactyl", "Pterodactil", "Terodactyl"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Spelling & Pronunciation"
    },
    # Hierarchy duplicates: en_1272, en_1672
    "en_1272": {
        "question": "Which is the correct standard spelling for a state of complete lack of government and law?",
        "options": ["Anarchy", "Anarcy", "Anarchey"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    "en_1672": {
        "question": "Which is the correct standard spelling for rule by wealthy social classes?",
        "options": ["Plutocracy", "Plutocrasy", "Plutocrisy"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    # Questionnaire duplicates: en_1274, en_1674
    "en_1274": {
        "question": "Which is the correct standard spelling for the state of being unknown or nameless?",
        "options": ["Anonymity", "Anonimity", "Anonimety"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    "en_1674": {
        "question": "Which is the correct standard spelling for a nickname or descriptive moniker?",
        "options": ["Sobriquet", "Soubriquet", "Sobrikay"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Spelling & Pronunciation"
    },
    # Perseverance duplicate: en_1486
    "en_1486": {
        "question": "Which is the correct standard spelling for the red oxygen-carrying pigment in blood?",
        "options": ["Hemoglobin", "Hemogloben", "Heamoglobin"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    # Acquiesce duplicate: en_1482
    "en_1482": {
        "question": "Which is the correct standard spelling for the social middle class in Marxist theory?",
        "options": ["Bourgeoisie", "Bourgoisie", "Burgeoisie"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Spelling & Pronunciation"
    },
    # Minuscule duplicate: en_1474
    "en_1474": {
        "question": "Which is the correct standard spelling for an instrument used to gauge atmospheric pressure?",
        "options": ["Barometer", "Barometre", "Baromiter"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    # Noticeable duplicate: en_1490
    "en_1490": {
        "question": "Which is the correct standard spelling for a government ruled by religious clergy?",
        "options": ["Theocracy", "Theocrasy", "Theocrisy"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    # Bureaucracy duplicate: en_1910
    "en_1910": {
        "question": "Which is the correct standard spelling for a political system governed by technical experts?",
        "options": ["Technocracy", "Technocrasy", "Technocrisy"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    # Occurrence duplicate: en_1642
    "en_1642": {
        "question": "Which is the correct standard spelling for the recurring periodic return of symptoms in medicine?",
        "options": ["Recurrence", "Recurence", "Recurrance"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    # Gubernatorial duplicate: en_1668
    "en_1668": {
        "question": "Which is the correct standard spelling for having exceptional mental perception and sharpness?",
        "options": ["Perspicacity", "Perspicisity", "Perspicatity"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Spelling & Pronunciation"
    },
    # Accompaniment duplicate: en_1908
    "en_1908": {
        "question": "Which is the correct standard spelling for the decorative band worn around the neck?",
        "options": ["Cravat", "Cravate", "Gravat"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    }
}

for q in data:
    qid = q['id']
    if qid in replacements:
        for k, v in replacements[qid].items():
            q[k] = v

with open('questions/languages/english.json', 'w', encoding='utf-8') as f:
    json.dump(data, f, ensure_ascii=False, indent=2)

print("All replacements done!")
