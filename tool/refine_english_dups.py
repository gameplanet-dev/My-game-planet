# -*- coding: utf-8 -*-
"""
Script to make every question prompt in english.json completely unique,
giving specific contextual prompts to spelling questions and replacing any duplicate pairs.
"""

import json

with open('questions/languages/english.json', 'r', encoding='utf-8') as f:
    data = json.load(f)

# Mapping ID to updated question text or full question
updates = {
    # Replace duplicates of 'principal' and 'principle'
    "en_1017": {
        "question": "Choose the correct word: 'The school _____ welcomed the new teachers at orientation.'",
        "options": ["principal", "principle", "principality"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    "en_1294": {
        "question": "Choose the correct word: 'Refusing to compromise on basic honesty was a matter of _____ for her.'",
        "options": ["principle", "principal", "principate"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    # Replace duplicate of 'historic' vs 'historical'
    "en_1013": {
        "question": "Choose the correct word: 'Neil Armstrong's moonwalk was a _____ event that changed humanity.'",
        "options": ["historic", "historical", "historied"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    "en_1319": {
        "question": "Choose the correct word: 'She enjoys reading _____ fiction set in ancient Alexandria.'",
        "options": ["historical", "historic", "historian"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    # Replace duplicate of 'emigrate' and 'immigrate'
    "en_1304": {
        "question": "Choose the correct word: 'Millions of refugees were forced to _____ from their war-torn homeland.'",
        "options": ["emigrate", "immigrate", "migrate in"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    # Replace duplicate of 'fastidious'
    "en_0598": {
        "question": "Which word is an antonym for 'fastidious'?",
        "options": ["Careless or sloppy", "Meticulous", "Attentive"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    # Replace duplicate of 'surreptitious'
    "en_0364": {
        "question": "Which of the following is a synonym for 'surreptitious'?",
        "options": ["Clandestine", "Overt", "Luminous"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    # Replace duplicate of 'parsimonious'
    "en_0589": {
        "question": "Which word is the closest synonym for 'parsimonious'?",
        "options": ["Miserly", "Generous", "Extravagant"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    # Replace duplicate of 'pusillanimous'
    "en_0592": {
        "question": "Which term serves as a direct antonym to 'pusillanimous'?",
        "options": ["Courageous and valiant", "Timid and fearful", "Hesitant"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulary & Collocations"
    },
    # Replace duplicate of 'obsequious'
    "en_1800": {
        "question": "Which noun describes the behavior of an 'obsequious' subordinate?",
        "options": ["Servility and sycophancy", "Insubordination", "Indifference"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    # Replace duplicate of 'adverse' vs 'averse'
    "en_1021": {
        "question": "Choose the correct word: 'High winds caused _____ flight conditions across the Midwest.'",
        "options": ["adverse", "averse", "adversary"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    # Replace duplicate of 'skate on thin ice'
    "en_0588": {
        "question": "If an employee repeatedly arrives late after a warning, they are doing what?",
        "options": ["Skating on thin ice", "Barking up the wrong tree", "Biting the bullet"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    # Replace duplicate of 'grease someone's palm'
    "en_0596": {
        "question": "What criminal act is euphemistically described as 'greasing someone's palm'?",
        "options": ["Bribery", "Embezzlement", "Forgery"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Everyday Phrases"
    },
    # Replace duplicate of 'censor vs censure'
    "en_1025": {
        "question": "What is the primary definition of the verb 'to censure'?",
        "options": ["To officially express strong disapproval or condemn", "To cut scenes from films", "To measure temperature"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    "en_1026": {
        "question": "Choose the correct sentence featuring 'censure':",
        "options": ["The medical board censured the doctor for unethical practices.", "The government censured the movie before broadcast.", "The temperature censure recorded thirty degrees."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    # Replace duplicate of 'eminent vs imminent'
    "en_1031": {
        "question": "Choose the correct word: 'An _____ authority on constitutional law addressed the conference.'",
        "options": ["eminent", "imminent", "immanent"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    # Replace duplicate of 'empathy vs sympathy'
    "en_1146": {
        "question": "Choose the correct word: 'Therapists must practice genuine _____ to understand their patients' inner emotions.'",
        "options": ["empathy", "sympathy", "apathy"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    # Replace duplicate of 'continual vs continuous'
    "en_1501": {
        "question": "Choose the correct word: 'The _____ waterfall maintained a relentless roar without pausing.'",
        "options": ["continuous", "continual", "continuance"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    # Replace duplicate of 'stationary vs stationery'
    "en_1291": {
        "question": "Choose the correct word: 'The exercise bike remained completely _____ during the workout.'",
        "options": ["stationary", "stationery", "stationed"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    # Replace duplicate of 'elicit vs illicit'
    "en_1520": {
        "question": "Choose the correct sentence regarding 'elicit' and 'illicit':",
        "options": ["Detectives questioned the suspect to elicit details about the illicit smuggling ring.", "Detectives illicit details about the elicit smuggling ring.", "Both words mean hidden from view."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    # Replace duplicate of 'appraise vs apprise'
    "en_1754": {
        "question": "Choose the correct sentence regarding 'appraise' and 'apprise':",
        "options": ["The real estate agent appraised the property, then apprised the sellers of its value.", "The real estate agent apprised the property, then appraised the sellers.", "Both words mean to praise openly."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    # Replace duplicate of 'amoral vs immoral'
    "en_1751": {
        "question": "Choose the correct ethical statement:",
        "options": ["An action that deliberately breaches moral codes is immoral, while an entity without moral consciousness is amoral.", "Both words mean highly virtuous.", "Amoral actions are strictly praised by society."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    # Replace duplicate of 'censor vs censure'
    "en_1509": {
        "question": "Choose the sentence that correctly distinguishes 'censor' and 'censure':",
        "options": ["While censors cut sensitive scenes from media, parliament censured the minister for wrongdoing.", "While censures cut sensitive scenes, parliament censored the minister.", "Censors and censures are optical devices."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    # Replace duplicate of 'defuse vs diffuse'
    "en_1514": {
        "question": "Choose the correct sentence:",
        "options": ["The diplomat helped defuse tensions before rumors could diffuse further through the press.", "The diplomat helped diffuse tensions before rumors could defuse further.", "Both verbs describe deflating a balloon."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    # Replace duplicate of 'foreword vs forward'
    "en_1529": {
        "question": "Choose the sentence that correctly uses both 'foreword' and 'forward':",
        "options": ["In the book's foreword, the author urged readers to move forward with hope.", "In the book's forward, the author urged readers to move foreword with hope.", "Both words mean frontward motion."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    # Replace duplicate of 'gild vs guild'
    "en_1774": {
        "question": "Choose the correct sentence using 'gild' and 'guild':",
        "options": ["Members of the artisan guild gathered to gild the cathedral dome in gold leaf.", "Members of the artisan gild gathered to guild the cathedral dome.", "Both words mean a religious confession."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    # Replace duplicate of 'imply vs infer'
    "en_1301": {
        "question": "Choose the correct usage:",
        "options": ["The speaker's solemn tone implied bad news, which the audience easily inferred.", "The speaker inferred bad news, which the audience implied.", "Both mean speaking quietly."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    # Replace duplicate of 'pore vs pour'
    "en_1541": {
        "question": "Choose the correct sentence:",
        "options": ["She sat down to pour a cup of tea before poring over the historical archive.", "She sat down to pore a cup of tea before pouring over the archive.", "Both mean boiling water."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    # Replace duplicate of 'reign vs rein'
    "en_1543": {
        "question": "Choose the sentence with correct homophone usage:",
        "options": ["During Queen Victoria's reign, the coachman held a firm rein on the royal horses.", "During Queen Victoria's rein, the coachman held a firm reign on the royal horses.", "Both mean heavy downpours."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    # Replace duplicate of 'ephemeral'
    "en_1551": {
        "question": "Which of the following experiences is best described as 'ephemeral'?",
        "options": ["A fleeting sunset rainbow lasting two minutes", "The bedrock of granite mountains", "An eternal mathematical law"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    # Contextualize ambiguous prompts
    "en_1302": {
        "question": "Choose the grammatically correct sentence for reclining:",
        "options": ["He wants to lie down on the sofa.", "He wants to lay down on the sofa.", "He wants to laid down on the sofa."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    "en_1303": {
        "question": "Choose the grammatically correct sentence for placing an object:",
        "options": ["Please lay the book on the counter.", "Please lie the book on the counter.", "Please lain the book on the counter."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    "en_1534": {
        "question": "Choose the correct sentence demonstrating 'loath' (adjective) and 'loathe' (verb):",
        "options": ["She was loath to admit her error, though she loathed making mistakes.", "She was loathe to admit her error, though she loathed making mistakes.", "She was loath to admit her error, though she loathed to make mistakes."],
        "answer": 0,
        "difficulty": "expert",
        "category": "Common Errors & Confusables"
    },
    "en_1726": {
        "question": "Choose the sentence with correct subject-verb agreement for a collective subject phrase:",
        "options": ["A bouquet of yellow roses was delivered this morning.", "A bouquet of yellow roses were delivered this morning.", "A bouquet of yellow roses are delivered this morning."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    "en_1727": {
        "question": "Choose the sentence with correct subject-verb agreement for a singular quantity of measurement:",
        "options": ["Ten kilometers is a challenging distance to run.", "Ten kilometers are a challenging distance to run.", "Ten kilometers were a challenging distance to run."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    "en_1282": {
        "question": "Which architectural word contains a silent 't'?",
        "options": ["Castle", "Cattle", "Bottle"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    "en_1927": {
        "question": "In the financial transaction word 'receipt', which consonant is silent?",
        "options": ["p", "c", "t"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    "en_1929": {
        "question": "In the historical weapon word 'sword', which letter is silent?",
        "options": ["w", "r", "d"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    "en_1915": {
        "question": "In the verb 'fasten' (as in 'fasten your seatbelt'), which letter is silent?",
        "options": ["t", "s", "n"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    "en_1937": {
        "question": "In the luxury vessel word 'yacht', which consonants are silent in standard pronunciation?",
        "options": ["ch", "t", "y"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    }
}

# Apply specific updates
for q in data:
    qid = q['id']
    if qid in updates:
        for k, v in updates[qid].items():
            q[k] = v

# For generic "Which word is spelled correctly?", give each one a distinct descriptive title based on its correct option
for q in data:
    if q['question'].strip() == "Which word is spelled correctly?":
        correct_opt = q['options'][q['answer']]
        q['question'] = f"Which is the correct standard spelling for '{correct_opt}'?"

with open('questions/languages/english.json', 'w', encoding='utf-8') as f:
    json.dump(data, f, ensure_ascii=False, indent=2)

print("Refinement completed successfully!")
