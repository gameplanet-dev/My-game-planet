# -*- coding: utf-8 -*-
"""
Batch 15: Questions en_1501 to en_1750 (250 questions)
Distribution:
- Common Errors & Confusables: 50 questions (en_1501 - en_1550)
- Vocabulary & Collocations: 45 questions (en_1551 - en_1595)
- Phrasal Verbs: 40 questions (en_1596 - en_1635)
- Spelling & Pronunciation: 40 questions (en_1636 - en_1675)
- Literature & Rhetoric: 35 questions (en_1676 - en_1710)
- Grammar & Syntax: 30 questions (en_1711 - en_1740)
- Idioms & Everyday Phrases: 10 questions (en_1741 - en_1750)
"""

import json

new_questions = [
    # --- COMMON ERRORS & CONFUSABLES (50 questions: en_1501 - en_1550) ---
    {
        "id": "en_1501",
        "question": "What is the difference between 'continual' and 'continuous'?",
        "options": ["'Continual' occurs repeatedly with breaks; 'continuous' occurs without interruption", "'Continual' occurs without stops; 'continuous' has intervals", "They have identical meanings in all contexts"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1502",
        "question": "Choose the correct word: 'The company needs to _____ its brand image.'",
        "options": ["alter", "altar", "altere"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1503",
        "question": "What is an 'altar'?",
        "options": ["A raised structure used in religious worship", "To change or modify something", "An alternative route"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1504",
        "question": "Choose the correct word: 'The board approved the new _____ on remote work.'",
        "options": ["policy", "police", "politique"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1505",
        "question": "Choose the correct word: 'His behavior was a clear _____ of the student code.'",
        "options": ["breach", "breech", "beach"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1506",
        "question": "What does 'canvas' mean compared to 'canvass'?",
        "options": ["'Canvas' is heavy fabric; 'canvass' means to solicit votes or opinions", "'Canvas' means to solicit votes; 'canvass' is heavy fabric", "Both refer exclusively to oil painting"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1507",
        "question": "Choose the correct word: 'She received high _____ for her bravery during the rescue.'",
        "options": ["praise", "prays", "preys"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1508",
        "question": "Choose the correct word: 'The eagle swooped down to seize its _____.'",
        "options": ["prey", "pray", "praye"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1509",
        "question": "What is the difference between 'censor' and 'censure'?",
        "options": ["'Censor' means to suppress objectionable content; 'censure' means to express severe disapproval", "'Censor' means to criticize; 'censure' means to delete words", "They are spelling variants of the same verb"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1510",
        "question": "Choose the correct word: 'Parliament voted to _____ the minister for misleading MPs.'",
        "options": ["censure", "censor", "sensor"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1511",
        "question": "Choose the correct word: 'The smoke alarm contains a sensitive optical _____.'",
        "options": ["sensor", "censor", "censure"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1512",
        "question": "What is the difference between 'complacent' and 'complaisant'?",
        "options": ["'Complacent' means smugly self-satisfied; 'complaisant' means eager to please others", "'Complacent' means polite; 'complaisant' means lazy", "They are identical in meaning"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1513",
        "question": "Choose the correct word: 'After winning three titles, the team grew _____ and lost the final.'",
        "options": ["complacent", "complaisant", "competent"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1514",
        "question": "What is the difference between 'defuse' and 'diffuse'?",
        "options": ["'Defuse' means deactivate or calm a crisis; 'diffuse' means spread over a wide area", "'Defuse' means scatter; 'diffuse' means disarm a bomb", "Both mean to clarify an explanation"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1515",
        "question": "Choose the correct word: 'The negotiator managed to _____ the tense hostage situation.'",
        "options": ["defuse", "diffuse", "refuse"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1516",
        "question": "Choose the correct word: 'Soft lighting creates a pleasant, _____ glow in the room.'",
        "options": ["diffuse", "defuse", "refuse"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1517",
        "question": "What is the difference between 'discreet' and 'discrete'?",
        "options": ["'Discreet' means cautious and tactful; 'discrete' means distinct and separate", "'Discreet' means separate; 'discrete' means tactful", "Both mean completely invisible"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1518",
        "question": "Choose the correct word: 'The algorithm analyzes the data into four _____ categories.'",
        "options": ["discrete", "discreet", "discretional"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1519",
        "question": "Choose the correct word: 'She made _____ inquiries about the company's financial health.'",
        "options": ["discreet", "discrete", "descriptive"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1520",
        "question": "What is the difference between 'elicit' and 'illicit'?",
        "options": ["'Elicit' is a verb meaning evoke or draw out; 'illicit' is an adjective meaning forbidden or illegal", "'Elicit' means criminal; 'illicit' means to explain clearly", "They are homophones with identical definitions"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1521",
        "question": "Choose the correct word: 'The survey failed to _____ any useful feedback from users.'",
        "options": ["elicit", "illicit", "elide"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1522",
        "question": "Choose the correct word: 'The smuggling of _____ substances across borders is heavily penalized.'",
        "options": ["illicit", "elicit", "elusory"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1523",
        "question": "What is the difference between 'eminent' and 'imminent'?",
        "options": ["'Eminent' means distinguished or renowned; 'imminent' means about to happen very soon", "'Eminent' means about to happen; 'imminent' means famous", "Both mean existing everywhere"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1524",
        "question": "Choose the correct word: 'The university invited an _____ professor of quantum mechanics.'",
        "options": ["eminent", "imminent", "immanent"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1525",
        "question": "Choose the correct word: 'Meteorologists warned that a massive storm was _____.'",
        "options": ["imminent", "eminent", "immanent"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1526",
        "question": "What is the difference between 'flare' and 'flair'?",
        "options": ["'Flare' is a sudden bright flame; 'flair' is a natural talent or stylish elegance", "'Flare' is artistic talent; 'flair' is an emergency signal", "They are identical in all definitions"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1527",
        "question": "Choose the correct word: 'She has a natural _____ for interior decorating.'",
        "options": ["flair", "flare", "fare"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1528",
        "question": "Choose the correct word: 'The distress _____ was spotted by the coastguard patrol.'",
        "options": ["flare", "flair", "fair"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1529",
        "question": "What is the difference between 'foreword' and 'forward'?",
        "options": ["'Foreword' is an introductory preface to a book; 'forward' indicates onward movement or direction", "'Foreword' means moving ahead; 'forward' is an introduction", "Both mean towards the future"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1530",
        "question": "Choose the correct word: 'The author asked his mentor to write the _____ for his memoir.'",
        "options": ["foreword", "forward", "fourword"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1531",
        "question": "What is the difference between 'ingenuous' and 'ingenious'?",
        "options": ["'Ingenuous' means innocent, naive, and candid; 'ingenious' means clever, inventive, and original", "'Ingenuous' means brilliant; 'ingenious' means simple-minded", "They are spelling variations of one adjective"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1532",
        "question": "Choose the correct word: 'The engineer devised an _____ mechanism to harvest solar energy.'",
        "options": ["ingenious", "ingenuous", "ingeniated"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1533",
        "question": "What does 'loath' versus 'loathe' mean?",
        "options": ["'Loath' is an adjective meaning reluctant; 'loathe' is a verb meaning detest or despise", "'Loath' is a verb meaning despise; 'loathe' is an adjective meaning reluctant", "Both are verbs meaning to dislike mildly"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1534",
        "question": "Choose the correct sentence:",
        "options": ["She was loath to admit her error, though she loathed making mistakes.", "She was loathe to admit her error, though she loathed making mistakes.", "She was loath to admit her error, though she loathed to make mistakes."],
        "answer": 0,
        "difficulty": "expert",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1535",
        "question": "What is the difference between 'militate' and 'mitigate'?",
        "options": ["'Militate' means have weight or influence against; 'mitigate' means lessen severity or soften", "'Militate' means soften pain; 'mitigate' means fight in the army", "Both mean to enforce martial law"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1536",
        "question": "Choose the correct word: 'Planting mangrove trees helps _____ the damage caused by storm surges.'",
        "options": ["mitigate", "militate", "meditate"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1537",
        "question": "Choose the correct word: 'Several economic factors _____ against lowering interest rates right now.'",
        "options": ["militate", "mitigate", "mutilate"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1538",
        "question": "What is the difference between 'perquisite' and 'prerequisite'?",
        "options": ["'Perquisite' is an extra benefit or perk; 'prerequisite' is a mandatory prior condition", "'Perquisite' is a required prerequisite course; 'prerequisite' is a company bonus", "Both are financial penalties"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1539",
        "question": "Choose the correct word: 'Passing Calculus I is a strict _____ for enrolling in advanced mechanics.'",
        "options": ["prerequisite", "perquisite", "requisition"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1540",
        "question": "Choose the correct word: 'A company limousine was among the executive's lucrative _____.'",
        "options": ["perquisites", "prerequisites", "precedents"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1541",
        "question": "What is the difference between 'pore' and 'pour'?",
        "options": ["'Pore' means study closely (pore over); 'pour' means cause liquid to flow", "'Pore' means flow out; 'pour' means read carefully", "Both describe skin anatomy"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1542",
        "question": "Choose the correct word: 'Scholars spent months _____ over ancient manuscripts in the archive.'",
        "options": ["poring", "pouring", "poaring"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1543",
        "question": "What is the difference between 'reign' and 'rein'?",
        "options": ["'Reign' is royal sovereign rule; 'rein' is leather strap controlling a horse", "'Reign' controls a horse; 'rein' is royal rule", "Both mean rainfall"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1544",
        "question": "Choose the correct idiom: 'The chairman needs to _____ in executive spending.'",
        "options": ["rein", "reign", "rain"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1545",
        "question": "Choose the correct word: 'Queen Elizabeth II's historic _____ lasted for over seventy years.'",
        "options": ["reign", "rein", "rain"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1546",
        "question": "What is the difference between 'tortuous' and 'torturous'?",
        "options": ["'Tortuous' means full of twists and turns (winding); 'torturous' means causing severe pain or torture", "'Tortuous' means painful; 'torturous' means winding road", "Both mean completely straight"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1547",
        "question": "Choose the correct word: 'The hikers slowly climbed the _____ mountain path.'",
        "options": ["tortuous", "torturous", "tortured"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1548",
        "question": "Choose the correct word: 'Listening to the monotone four-hour lecture was _____.'",
        "options": ["torturous", "tortuous", "tortile"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1549",
        "question": "What is the difference between 'venal' and 'venial'?",
        "options": ["'Venal' means corruptible by bribery; 'venial' refers to a slight, pardonable offense", "'Venal' means forgivable; 'venial' means corrupt and criminal", "They are identical theological sins"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1550",
        "question": "Choose the correct word: 'The prosecutor uncovered a _____ ring of corrupt city officials.'",
        "options": ["venal", "venial", "venomous"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },

    # --- VOCABULARY & COLLOCATIONS (45 questions: en_1551 - en_1595) ---
    {
        "id": "en_1551",
        "question": "What is the meaning of the adjective 'ephemeral'?",
        "options": ["Transitory and lasting only briefly", "Permanent and enduring", "Hardened like stone"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1552",
        "question": "Which verb collocates with 'a compromise'?",
        "options": ["Reach", "Do", "Draw"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1553",
        "question": "What does 'equanimity' mean?",
        "options": ["Calmness and composure, especially in a difficult situation", "Complete equality between genders", "Indifference toward moral dilemmas"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1554",
        "question": "Which adjective naturally pairs with 'scrutiny' to mean intense inspection?",
        "options": ["Close", "Thick", "Heavy"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1555",
        "question": "What does the adjective 'taciturn' describe?",
        "options": ["A person who speaks very little and is reserved", "Someone who is loud and extroverted", "A delicious culinary flavor"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1556",
        "question": "Which verb collocates with 'havoc' in 'The hurricane _____ havoc across the coastline'?",
        "options": ["Wreaked", "Made", "Did"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1557",
        "question": "What is the definition of 'fastidious'?",
        "options": ["Very attentive to accuracy and details; hard to please", "Moving with extreme speed", "Prone to sudden anger"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1558",
        "question": "Which adjective naturally collocates with 'regret' when expressing deep sorrow?",
        "options": ["Profound", "Sharp", "Tight"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1559",
        "question": "What does 'perspicacious' mean?",
        "options": ["Having keen mental perception and discernment", "Sweating heavily", "Lacking all common sense"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1560",
        "question": "Which verb collocates with 'tribute' in 'Colleagues gathered to _____ tribute to the retiring founder'?",
        "options": ["Pay", "Give", "Do"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1561",
        "question": "What is the meaning of 'sycophant'?",
        "options": ["A servile flatterer who acts obsequiously to gain advantage", "A musical instrument with pipes", "An ancient philosopher"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1562",
        "question": "Which adverb collocates with 'rooted' in 'Ancient traditions are _____ rooted in community folklore'?",
        "options": ["Deeply", "Heavily", "Strongly"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1563",
        "question": "What does 'lugubrious' mean?",
        "options": ["Looking or sounding sad, dismal, and mournful", "Extremely wealthy and luxurious", "Playful and comedic"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1564",
        "question": "Which verb collocates with 'curfew' when authorities introduce one?",
        "options": ["Impose", "Create", "Take"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1565",
        "question": "What does 'alacrity' mean?",
        "options": ["Brisk, cheerful readiness and eagerness", "Sluggish lethargy", "Mild confusion"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1566",
        "question": "Which adjective naturally pairs with 'ignorance' when someone is blissfully unaware?",
        "options": ["Blissful", "Glad", "Joyful"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1567",
        "question": "What is the definition of 'ebullient'?",
        "options": ["Overflowing with fervor, enthusiasm, or excitement", "Boiling over dangerously", "Depressed and melancholic"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1568",
        "question": "Which verb collocates with 'sanctions' when international bodies lift them?",
        "options": ["Lift", "Take off", "Drop out"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1569",
        "question": "What does 'trenchant' mean when describing criticism?",
        "options": ["Vigorous, sharp, and incisive", "Vague and pointless", "Warm and praising"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1570",
        "question": "Which adjective collocates with 'majority' to indicate an overwhelming proportion?",
        "options": ["Vast", "Thick", "High"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1571",
        "question": "What does 'obstreperous' mean?",
        "options": ["Noisy, boisterous, and difficult to control", "Quiet and obedient", "Generous and philanthropic"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1572",
        "question": "Which verb typically collocates with 'precedent' in legal rulings?",
        "options": ["Set", "Construct", "Produce"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1573",
        "question": "What does 'supercilious' mean?",
        "options": ["Behaving or looking as though one thinks one is superior to others", "Deeply thoughtful and philosophical", "Friendly and approachable"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1574",
        "question": "Which adjective naturally collocates with 'accent' when someone speaks with very noticeable foreign pronunciation?",
        "options": ["Broad", "Heavy", "Deep"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1575",
        "question": "What does the adjective 'pusillanimous' mean?",
        "options": ["Lacking courage or resolution; cowardly", "Full of dynamic energy", "Extremely petty in accounting"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1576",
        "question": "Which verb collocates with 'verdict' when a jury announces it?",
        "options": ["Deliver", "Send", "Tell"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1577",
        "question": "What is the meaning of 'intransigent'?",
        "options": ["Uncompromising and refusing to agree or change one's mind", "In constant motion", "Transparent and easily seen"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1578",
        "question": "Which adjective collocates with 'interest' when someone has an objective financial stake in an outcome?",
        "options": ["Vested", "Invested", "Owned"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1579",
        "question": "What does 'truculent' mean?",
        "options": ["Eager or quick to argue or fight; aggressively defiant", "Gentle and obedient", "Truthful and honest"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1580",
        "question": "Which verb collocates with 'a grudge' when someone holds onto resentment?",
        "options": ["Bear", "Take", "Bring"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1581",
        "question": "What is the meaning of 'enervate'?",
        "options": ["To cause someone to feel drained of energy or vitality; weaken", "To energize and stimulate", "To irritate intensely"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1582",
        "question": "Which adjective naturally pairs with 'rumor' when it has no factual basis?",
        "options": ["Unfounded", "Unestablished", "Unrooted"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1583",
        "question": "What does 'capricious' mean?",
        "options": ["Given to sudden and unaccountable changes of mood or behavior; fickle", "Strict and disciplined", "Generous with wealth"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1584",
        "question": "Which verb collocates with 'justice' when the legal system functions properly?",
        "options": ["Administer", "Make", "Construct"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1585",
        "question": "What does 'mercurial' mean regarding temperament?",
        "options": ["Subject to sudden, unpredictable changes of mood or mind", "Poisonous and toxic", "Slow and deliberative"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1586",
        "question": "Which adjective collocates with 'doubt' when something is completely certain?",
        "options": ["Beyond shadow of a doubt", "Outside edge of a doubt", "Under shadow of a doubt"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1587",
        "question": "What does 'ineffable' mean?",
        "options": ["Too great, beautiful, or sacred to be expressed in words", "Completely unreadable", "Lacking all emotion"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1588",
        "question": "Which verb collocates with 'loss' when a business absorbs financial deficit?",
        "options": ["Incur", "Create", "Hold"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1589",
        "question": "What does 'parsimonious' mean?",
        "options": ["Extremely unwilling to spend money; frugal or stingy", "Very generous and charitable", "Religious and devout"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1590",
        "question": "Which adjective naturally pairs with 'temper' to denote a quick tendency to anger?",
        "options": ["Short", "Brief", "Low"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1591",
        "question": "What does 'recondite' mean?",
        "options": ["Little known, abstruse, and obscure", "Easily understood by children", "Repeated frequently"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1592",
        "question": "Which verb collocates with 'an apology' in formal etiquette?",
        "options": ["Offer", "Do", "Give out"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1593",
        "question": "What is the meaning of 'salubrious'?",
        "options": ["Health-giving and wholesome", "Tasty and sweet", "Humorous and funny"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1594",
        "question": "Which adverb collocates with 'denied' when allegations are vigorously refuted?",
        "options": ["Vehemently", "Deeply", "Thickly"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1595",
        "question": "What does 'pellucid' mean?",
        "options": ["Translucently clear or easily understandable", "Dark and gloomy", "Bitter in taste"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulary & Collocations"
    },

    # --- PHRASAL VERBS (40 questions: en_1596 - en_1635) ---
    {
        "id": "en_1596",
        "question": "What does 'abide by' mean in 'All athletes must abide by the rules'?",
        "options": ["Comply with or conform to", "Challenge legally", "Ignore quietly"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1597",
        "question": "Which phrasal verb means to abandon or withdraw from an ongoing commitment?",
        "options": ["Pull out", "Pull off", "Pull up"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1598",
        "question": "What does 'pull off' mean in 'They managed to pull off an unexpected victory'?",
        "options": ["Succeed in achieving something difficult", "Cancel at the last minute", "Postpone indefinitely"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1599",
        "question": "Which phrasal verb means to reprimand or scold someone harshly?",
        "options": ["Tell off", "Tell on", "Tell apart"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1600",
        "question": "What does 'tell apart' mean in 'The twins look so similar that no one can tell them apart'?",
        "options": ["Distinguish between them", "Separate them physically", "Punish them equally"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1601",
        "question": "Which phrasal verb means to gradually lose enthusiasm or energy?",
        "options": ["Peter out", "Blow out", "Burn away"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1602",
        "question": "What does 'fall through' mean in 'Our plans to buy the cottage fell through'?",
        "options": ["Failed to happen or materialize", "Succeeded quickly", "Collapsed physically"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1603",
        "question": "Which phrasal verb means to explain something in meticulous detail?",
        "options": ["Spell out", "Speak out", "Spill out"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1604",
        "question": "What does 'brush up on' mean in 'I need to brush up on my French before visiting Paris'?",
        "options": ["Review and refresh skills", "Teach a beginner", "Abandon learning"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1605",
        "question": "Which phrasal verb means to recover from an illness, shock, or heartbreak?",
        "options": ["Get over", "Get by", "Get across"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1606",
        "question": "What does 'get by' mean in 'He doesn't earn much, but he manages to get by'?",
        "options": ["Survive or manage financially", "Travel around town", "Retire early"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1607",
        "question": "Which phrasal verb means to succeed in communicating an idea clearly?",
        "options": ["Get across", "Get away", "Get down"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1608",
        "question": "What does 'pan out' mean in 'Let us see how the new business strategy pans out'?",
        "options": ["Develops or turns out", "Fails completely", "Expands geographically"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1609",
        "question": "Which phrasal verb means to pay all debts and finalize accounts?",
        "options": ["Settle up", "Set up", "Step up"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1610",
        "question": "What does 'stand down' mean when an officer resigns from a duty?",
        "options": ["Withdraw from a position or duty", "Stand at attention", "Argue with superiors"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1611",
        "question": "Which phrasal verb means to discard or abandon something no longer useful?",
        "options": ["Do away with", "Make away with", "Put away with"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1612",
        "question": "What does 'bring forward' mean when rescheduling an appointment?",
        "options": ["Move it to an earlier date or time", "Postpone to next week", "Cancel completely"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1613",
        "question": "Which phrasal verb means to invent or fabricate an excuse?",
        "options": ["Make up", "Take up", "Turn up"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1614",
        "question": "What does 'call out' mean in 'The union called out its members on strike'?",
        "options": ["Ordered workers to stop work", "Promoted managers", "Dismissed staff"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1615",
        "question": "Which phrasal verb means to review or read through a document quickly?",
        "options": ["Flick through", "Look through", "Skim through"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1616",
        "question": "What does 'bear on' mean in 'These findings directly bear on our hypothesis'?",
        "options": ["Are relevant or related to", "Contradict completely", "Overburden"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1617",
        "question": "Which phrasal verb means to test or try out a candidate before final selection?",
        "options": ["Vet", "Sound out", "Look into"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1618",
        "question": "What does 'chip in' mean during a group dinner?",
        "options": ["Contribute money or effort jointly", "Eat quickly", "Leave early without paying"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1619",
        "question": "Which phrasal verb means to interrupt a phone call or electricity connection unexpectedly?",
        "options": ["Cut off", "Cut out", "Cut up"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1620",
        "question": "What does 'die down' mean when describing a scandal or storm?",
        "options": ["Subside or become calmer", "Increase in violence", "Move inland"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1621",
        "question": "Which phrasal verb means to fail to keep pace with others?",
        "options": ["Fall behind", "Fall off", "Fall under"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1622",
        "question": "What does 'fit in' mean in a new school or workplace?",
        "options": ["Feel belonging and harmonious with the group", "Wear small clothes", "Exercise regularly"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1623",
        "question": "Which phrasal verb means to yield all resistance to temptation?",
        "options": ["Give in to", "Look down to", "Hold back to"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1624",
        "question": "What does 'hand over' mean in diplomacy?",
        "options": ["Surrender control or transfer custody", "Shake hands", "Refuse to talk"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1625",
        "question": "Which phrasal verb means to prevent someone from acting or expressing feelings freely?",
        "options": ["Hold back", "Hold on", "Hold up"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1626",
        "question": "What does 'iron out' mean when resolving team conflicts?",
        "options": ["Resolve difficulties through compromise", "Press clothes neatly", "Cancel the meeting"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1627",
        "question": "Which phrasal verb means to suddenly start crying or laughing?",
        "options": ["Burst into", "Blow into", "Break down to"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1628",
        "question": "What does 'leave out' mean in 'Do not leave out any relevant details'?",
        "options": ["Omit or exclude", "Highlight", "Forget accidentally"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1629",
        "question": "Which phrasal verb means to manage to decipher illegible handwriting?",
        "options": ["Make out", "Make up", "Make off"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1630",
        "question": "What does 'nail down' mean in 'We need to nail down the contract terms today'?",
        "options": ["Finalize or secure decisively", "Fasten with metal nails", "Cancel formally"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1631",
        "question": "Which phrasal verb means to pay off all accumulated obligations?",
        "options": ["Settle up", "Pay out", "Run up"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1632",
        "question": "What does 'play up' mean in British English when referring to machinery?",
        "options": ["Malfunction or cause trouble", "Perform exceptionally well", "Make loud music"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1633",
        "question": "Which phrasal verb means to accumulate rapidly, especially debts or points?",
        "options": ["Run up", "Run down", "Run off"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1634",
        "question": "What does 'take in' mean in 'She was completely taken in by the con artist'?",
        "options": ["Deceived or tricked", "Welcomed as a guest", "Arrested by police"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1635",
        "question": "Which phrasal verb means to turn down an invitation politely?",
        "options": ["Pass on", "Pass away", "Pass over"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },

    # --- SPELLING & PRONUNCIATION (40 questions: en_1636 - en_1675) ---
    {
        "id": "en_1636",
        "question": "Which word is spelled correctly?",
        "options": ["Supersede", "Supercede", "Superceed"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1637",
        "question": "In the word 'parliament', which vowel letter is silent in standard pronunciation?",
        "options": ["i", "a", "e"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1638",
        "question": "Which word is spelled correctly?",
        "options": ["Millennium", "Millenium", "Milenium"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1639",
        "question": "In the word 'iron', how is the standard pronunciation phonetically transcribed in British RP?",
        "options": ["/ˈaɪən/", "/ˈaɪrən/", "/ˈɪrən/"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1640",
        "question": "Which word is spelled correctly?",
        "options": ["Accompaniment", "Accompanyment", "Acompaniment"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1641",
        "question": "In the word 'debris', which syllable receives primary stress?",
        "options": ["First syllable in British English (/ˈdeɪbriː/); second in American (/dəˈbriː/)", "Always the third syllable", "Neither syllable"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1642",
        "question": "Which word is spelled correctly?",
        "options": ["Occurrence", "Occurence", "Ocurrence"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1643",
        "question": "In the word 'cupboard', which letter is silent?",
        "options": ["p", "b", "d"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1644",
        "question": "Which word is spelled correctly?",
        "options": ["Embarrassment", "Embarassment", "Embarasment"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1645",
        "question": "In the word 'doubt', which consonant letter is silent?",
        "options": ["b", "u", "t"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1646",
        "question": "Which word is spelled correctly?",
        "options": ["Reminiscence", "Reminescense", "Reminiscense"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1647",
        "question": "In the word 'plumber', which letter is silent?",
        "options": ["b", "l", "m"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1648",
        "question": "Which word is spelled correctly?",
        "options": ["Irresistible", "Irresistable", "Iresistible"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1649",
        "question": "What consonant is silent in 'salmon'?",
        "options": ["l", "m", "s"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1650",
        "question": "Which word is spelled correctly?",
        "options": ["Miscellaneous", "Miscelaneous", "Miscellanious"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1651",
        "question": "In the word 'mortgage', which consonant is silent?",
        "options": ["t", "r", "g"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1652",
        "question": "Which word is spelled correctly?",
        "options": ["Lieutenant", "Leutenant", "Lieutenent"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1653",
        "question": "How is 'lieutenant' typically pronounced in standard British military tradition?",
        "options": ["'Lef-tenant'", "'Loo-tenant'", "'Light-tenant'"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1654",
        "question": "Which word is spelled correctly?",
        "options": ["Hemorrhage", "Hemorrage", "Hemorhage"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1655",
        "question": "In the word 'condemn', which letter is silent?",
        "options": ["n", "m", "d"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1656",
        "question": "Which word is spelled correctly?",
        "options": ["Playwright", "Playwrite", "Playrite"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1657",
        "question": "In the word 'subtle', which consonant is silent?",
        "options": ["b", "t", "l"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1658",
        "question": "Which word is spelled correctly?",
        "options": ["Pneumonia", "Neumonia", "Pneumonea"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1659",
        "question": "In the word 'raspberry', which letter is silent in standard speech?",
        "options": ["p", "s", "b"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1660",
        "question": "Which word is spelled correctly?",
        "options": ["Unparalleled", "Unparalelled", "Unparallelled"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1661",
        "question": "In the word 'gauge', which vowels form the diphthong /eɪ/?",
        "options": ["au", "a", "u"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1662",
        "question": "Which word is spelled correctly?",
        "options": ["Conscientious", "Consciencious", "Consentious"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1663",
        "question": "In the word 'whistle', which consonant is silent?",
        "options": ["t", "h", "s"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1664",
        "question": "Which word is spelled correctly?",
        "options": ["Sovereignty", "Soverignty", "Sovereignity"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1665",
        "question": "What is the primary stress of the word 'preferable'?",
        "options": ["First syllable (pref)", "Second syllable (fer)", "Third syllable (a)"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1666",
        "question": "Which word is spelled correctly?",
        "options": ["Inadvertently", "Inadvertantly", "Inadverdently"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1667",
        "question": "In the word 'muscle', which consonant is silent?",
        "options": ["c", "s", "l"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1668",
        "question": "Which word is spelled correctly?",
        "options": ["Gubernatorial", "Gubernitorial", "Gobernatorial"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1669",
        "question": "In the word 'honest', which consonant is silent?",
        "options": ["h", "n", "t"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1670",
        "question": "Which word is spelled correctly?",
        "options": ["Entrepreneur", "Entrepeneur", "Entreprenure"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1671",
        "question": "In the word 'silhouette', which letters represent the /uː/ sound?",
        "options": ["ou", "il", "ette"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1672",
        "question": "Which word is spelled correctly?",
        "options": ["Hierarchy", "Heirarchy", "Hierarcy"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1673",
        "question": "In the word 'aisle', which consonants/vowels are silent?",
        "options": ["s and e", "only a", "only l"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1674",
        "question": "Which word is spelled correctly?",
        "options": ["Questionnaire", "Questionaire", "Questionnare"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1675",
        "question": "In the word 'crumb', which consonant is silent?",
        "options": ["b", "r", "m"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },

    # --- LITERATURE & RHETORIC (35 questions: en_1676 - en_1710) ---
    {
        "id": "en_1676",
        "question": "Which rhetorical device involves the direct address of an absent person, personified idea, or inanimate object?",
        "options": ["Apostrophe", "Anaphora", "Allusion"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1677",
        "question": "Who wrote the 19th-century American classic 'Moby-Dick'?",
        "options": ["Herman Melville", "Nathaniel Hawthorne", "Mark Twain"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1678",
        "question": "What is the famous opening line of Herman Melville's 'Moby-Dick'?",
        "options": ["'Call me Ishmael.'", "'It was the best of times.'", "'All happy families are alike.'"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1679",
        "question": "Which play by William Shakespeare tells the tragic story of Moorish general manipulated by Iago?",
        "options": ["Othello", "King Lear", "The Tempest"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1680",
        "question": "Who wrote the epic Victorian novel 'Middlemarch'?",
        "options": ["George Eliot (Mary Ann Evans)", "Elizabeth Gaskell", "Thomas Hardy"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1681",
        "question": "What is an epigram in classical literature?",
        "options": ["A pithy, witty saying or concise poem expressing an idea cleverly", "A long funeral dirge", "An introductory book summary"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1682",
        "question": "Who wrote the seminal Gothic horror tale 'The Tell-Tale Heart'?",
        "options": ["Edgar Allan Poe", "H. P. Lovecraft", "Bram Stoker"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1683",
        "question": "What poetic meter consists of five metrical feet of unstressed followed by stressed syllables?",
        "options": ["Iambic pentameter", "Trochaic tetrameter", "Dactylic hexameter"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1684",
        "question": "Which literary work introduces the fictional utopian country where rational horses (Houyhnhnms) rule over brutish humans (Yahoos)?",
        "options": ["Gulliver's Travels", "Robinson Crusoe", "Candide"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1685",
        "question": "Who wrote 'Gulliver's Travels'?",
        "options": ["Jonathan Swift", "Daniel Defoe", "Alexander Pope"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1686",
        "question": "What is the repetition of the same grammatical structure in paired phrases or clauses called?",
        "options": ["Parallelism", "Anastrophe", "Asyndeton"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1687",
        "question": "Which American author wrote 'The Scarlet Letter' exploring Puritan guilt and stigma?",
        "options": ["Nathaniel Hawthorne", "Henry David Thoreau", "Ralph Waldo Emerson"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1688",
        "question": "What literary term refers to a secondary storyline that mirrors or contrasts with the main plot?",
        "options": ["Subplot", "Prolog", "Epilog"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1689",
        "question": "Who wrote 'To the Lighthouse', a masterwork of modernist narrative and temporal perspective?",
        "options": ["Virginia Woolf", "Katherine Mansfield", "Doris Lessing"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1690",
        "question": "What is a 'roman à clef'?",
        "options": ["A novel in which real people or events are depicted under disguised names", "A detective locked-room mystery", "An epic written in verse"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1691",
        "question": "Which English Romantic poet wrote 'Ode to a Nightingale' and 'Ode on a Grecian Urn'?",
        "options": ["John Keats", "Percy Bysshe Shelley", "Lord Byron"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1692",
        "question": "Who wrote the iconic poem 'Ozymandias' depicting the decay of a tyrant's statue?",
        "options": ["Percy Bysshe Shelley", "John Keats", "William Wordsworth"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1693",
        "question": "What rhetorical scheme places words out of their standard grammatical order (e.g. 'Patience I lack')?",
        "options": ["Anastrophe", "Anaphora", "Apophasis"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1694",
        "question": "Who wrote the epic fantasy trilogy 'The Lord of the Rings'?",
        "options": ["J. R. R. Tolkien", "C. S. Lewis", "George R. R. Martin"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1695",
        "question": "What literary concept describes when an outcome is radically contrary to what was expected or intended?",
        "options": ["Situational irony", "Dramatic irony", "Verbal irony"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1696",
        "question": "What form of irony occurs when the audience understands something that a character on stage does not?",
        "options": ["Dramatic irony", "Verbal irony", "Cosmic irony"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1697",
        "question": "Who wrote the Southern Gothic classic 'The Sound and the Fury'?",
        "options": ["William Faulkner", "Flannery O'Connor", "Carson McCullers"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1698",
        "question": "What is the repetition of the final word of one clause at the beginning of the following clause called?",
        "options": ["Anadiplosis", "Epistrophe", "Antimetabole"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1699",
        "question": "Who wrote 'Catch-22', introducing the term for an inescapable circular predicament?",
        "options": ["Joseph Heller", "Kurt Vonnegut", "Norman Mailer"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1700",
        "question": "What is 'apophasis' (also known as paralipsis) in rhetoric?",
        "options": ["Mentioning something by professing not to mention it", "Denying an opponent's existence", "Using excessive conjunctions"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1701",
        "question": "Which Victorian author created the fictional detective Sherlock Holmes?",
        "options": ["Arthur Conan Doyle", "Agatha Christie", "Wilkie Collins"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1702",
        "question": "What is a narrative poem consisting of four-line stanzas (quatrains) with an ABCB rhyme scheme called?",
        "options": ["Ballad", "Villanelle", "Ode"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1703",
        "question": "Who wrote 'Beloved', winning the Pulitzer Prize for Fiction in 1988?",
        "options": ["Toni Morrison", "Alice Walker", "Maya Angelou"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1704",
        "question": "What figure of speech gives the impression of spontaneous afterthought by correcting an earlier statement?",
        "options": ["Metanoia", "Zeugma", "Asyndeton"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1705",
        "question": "Which Russian author wrote 'War and Peace' and 'Anna Karenina'?",
        "options": ["Leo Tolstoy", "Fyodor Dostoevsky", "Anton Chekhov"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1706",
        "question": "What literary device describes starting a story right in the middle of the action rather than from the beginning?",
        "options": ["In medias res", "Deus ex machina", "Flash-forward"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1707",
        "question": "What dramatic device suddenly introduces an improbable solution to resolve a seemingly hopeless plot dilemma?",
        "options": ["Deus ex machina", "In medias res", "Chekhov's gun"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1708",
        "question": "What dramatic principle states that every element introduced in a story must be necessary and irrelevant details removed?",
        "options": ["Chekhov's gun", "Occam's razor", "The fourth wall"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1709",
        "question": "Who wrote 'The Grapes of Wrath' depicting the Joad family during the Dust Bowl?",
        "options": ["John Steinbeck", "William Faulkner", "Sinclair Lewis"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1710",
        "question": "What is an imaginary boundary between fictional performers and the audience called?",
        "options": ["The fourth wall", "The proscenium frame", "The apron"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },

    # --- GRAMMAR & SYNTAX (30 questions: en_1711 - en_1740) ---
    {
        "id": "en_1711",
        "question": "In grammar, what is an 'ergative verb'?",
        "options": ["A verb that can be both transitive and intransitive, where the transitive object is the intransitive subject", "A verb that has no past tense form", "A verb used solely with third-person plurals"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1712",
        "question": "Which of the following sentences features an ergative verb?",
        "options": ["The door opened.", "He ate dinner.", "She spoke eloquently."],
        "answer": 0,
        "difficulty": "expert",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1713",
        "question": "What is the function of 'yesterday' in 'We met yesterday'?",
        "options": ["Adverb of time", "Direct object noun", "Predicate adjective"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1714",
        "question": "Which sentence contains a cleft sentence used to emphasize information?",
        "options": ["It was Sarah who solved the puzzle.", "Sarah solved the difficult puzzle easily.", "Did Sarah solve the puzzle?"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1715",
        "question": "What is the grammatical term for omitting understood words from a sentence (e.g. 'He plays tennis, and she [plays] golf')?",
        "options": ["Ellipsis", "Zeugma", "Anaphora"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1716",
        "question": "Identify the gerund phrase in: 'Collecting rare coins requires extensive patience.'",
        "options": ["Collecting rare coins", "requires extensive", "patience"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1717",
        "question": "Which case is required for a noun or pronoun modifying a gerund in formal English (e.g. 'I appreciate _____ attending')?",
        "options": ["Possessive (your)", "Objective (you)", "Reflexive (yourself)"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1718",
        "question": "Choose the formal, traditional sentence:",
        "options": ["We appreciated his helping us with the project.", "We appreciated him helping us with the project.", "We appreciated he helping us with the project."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1719",
        "question": "What type of pronoun is 'each other'?",
        "options": ["Reciprocal pronoun", "Reflexive pronoun", "Demonstrative pronoun"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1720",
        "question": "What type of pronoun is 'myself' in 'I will do the work myself'?",
        "options": ["Intensive (emphatic) pronoun", "Reciprocal pronoun", "Relative pronoun"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1721",
        "question": "What is the mood of 'Long live the King!'?",
        "options": ["Subjunctive mood (formulaic)", "Imperative mood", "Indicative mood"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1722",
        "question": "Choose the sentence containing an impersonal 'it' (dummy pronoun):",
        "options": ["It is snowing outside.", "I bought a watch and it works well.", "Look at that dog; it is cute."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1723",
        "question": "What is the function of 'there' in 'There are five candidates on the ballot'?",
        "options": ["Existential dummy subject", "Adverb of place", "Demonstrative pronoun"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1724",
        "question": "What type of clause is 'Whoever arrives first' in 'Whoever arrives first wins the prize'?",
        "options": ["Nominal (noun) relative clause", "Adverbial clause", "Adjectival clause"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1725",
        "question": "Which conjunction is a correlative conjunction pair?",
        "options": ["Neither... nor", "Because... so", "Although... yet"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1726",
        "question": "Choose the sentence with correct subject-verb agreement:",
        "options": ["A bouquet of yellow roses was delivered this morning.", "A bouquet of yellow roses were delivered this morning.", "A bouquet of yellow roses are delivered this morning."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1727",
        "question": "Choose the sentence with correct subject-verb agreement:",
        "options": ["Ten kilometers is a challenging distance to run.", "Ten kilometers are a challenging distance to run.", "Ten kilometers were a challenging distance to run."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1728",
        "question": "What part of speech is 'hard' in 'He works hard every day'?",
        "options": ["Adverb of manner", "Adjective", "Noun"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1729",
        "question": "What is the function of 'blue' in 'They painted the front door blue'?",
        "options": ["Object complement", "Direct object", "Subject complement"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1730",
        "question": "What is the function of 'president' in 'The board elected him president'?",
        "options": ["Object complement", "Indirect object", "Predicate noun"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1731",
        "question": "What grammatical error is present in: 'She was enthusiastic, determined, and had a lot of energy'?",
        "options": ["Faulty parallelism", "Dangling participle", "Comma splice"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1732",
        "question": "How can the sentence be revised for parallel structure: 'She was enthusiastic, determined, and energetic'?",
        "options": ["By using three parallel predicate adjectives", "By changing determined to a noun", "By adding an adverbial phrase"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1733",
        "question": "Which modal auxiliary expresses epistemic deduction with near absolute certainty?",
        "options": ["Must (e.g. 'He must be home by now')", "May", "Might"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1734",
        "question": "Which sentence contains a non-restrictive relative clause?",
        "options": ["My uncle, who lives in Melbourne, is visiting us.", "The uncle who lives in Melbourne is visiting us.", "That uncle that lives in Melbourne is visiting us."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1735",
        "question": "What punctuation must enclose a non-restrictive relative clause in standard writing?",
        "options": ["Commas", "Semicolons", "Hyphens"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1736",
        "question": "Which case is 'whom' traditionally classified under?",
        "options": ["Objective (accusative) case", "Nominative case", "Genitive case"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1737",
        "question": "In 'The cake smells delicious', what kind of verb is 'smells'?",
        "options": ["Copular (linking) verb", "Transitive action verb", "Auxiliary verb"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1738",
        "question": "What part of speech is 'since' in 'I have not seen him since Monday'?",
        "options": ["Preposition", "Conjunction", "Adverb"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1739",
        "question": "What part of speech is 'since' in 'Since it was raining, we stayed indoors'?",
        "options": ["Subordinating conjunction", "Preposition", "Relative adverb"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1740",
        "question": "What is the term for the grammatical relationship where a verb agrees with its subject in number and person?",
        "options": ["Concord (agreement)", "Government", "Apposition"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },

    # --- IDIOMS & EVERYDAY PHRASES (10 questions: en_1741 - en_1750) ---
    {
        "id": "en_1741",
        "question": "What does 'burn the midnight oil' mean?",
        "options": ["Work or study late into the night", "Waste fuel unnecessarily", "Cause accidental damage"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1742",
        "question": "What does 'spill the beans' mean in casual conversation?",
        "options": ["Divulge a secret or confidential information", "Drop groceries accidentally", "Cook a messy meal"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1743",
        "question": "If something happens 'once in a blue moon', how frequently does it happen?",
        "options": ["Very rarely", "Every month", "Never at all"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1744",
        "question": "What does 'bite the bullet' mean when facing an unpleasant situation?",
        "options": ["Endure a painful or difficult situation with fortitude", "Get shot in a conflict", "Argue aggressively"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1745",
        "question": "What does 'break the ice' mean in social interactions?",
        "options": ["Ease tension and start a friendly conversation", "Crack frozen water", "Offend a stranger"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1746",
        "question": "What does 'the ball is in your court' mean?",
        "options": ["It is your turn or responsibility to make the next decision", "The tennis match is over", "You won the lottery"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1747",
        "question": "What does 'hit the sack' mean?",
        "options": ["Go to bed to sleep", "Punch a punching bag", "Pack luggage"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1748",
        "question": "If you are 'under the weather', how are you feeling?",
        "options": ["Slightly unwell or sick", "Freezing cold in the snow", "Ecstatic and happy"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1749",
        "question": "What does 'cost an arm and a leg' mean?",
        "options": ["Be extremely expensive", "Cause bodily injury", "Be offered for free"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1750",
        "question": "What does 'see eye to eye' mean?",
        "options": ["Agree fully with someone", "Stare into someone's eyes", "Wear matching eyeglasses"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    }
]

def main():
    with open('questions/languages/english.json', 'r', encoding='utf-8') as f:
        data = json.load(f)

    existing_ids = {q['id'] for q in data}
    for q in new_questions:
        if q['id'] in existing_ids:
            raise ValueError(f"Duplicate ID {q['id']}")
        assert len(q['options']) == 3, f"Question {q['id']} does not have exactly 3 options"
        assert 0 <= q['answer'] <= 2, f"Question {q['id']} answer index invalid"

    data.extend(new_questions)

    with open('questions/languages/english.json', 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=2)

    print(f"Appended {len(new_questions)} questions! Total now: {len(data)}")

if __name__ == '__main__':
    main()
