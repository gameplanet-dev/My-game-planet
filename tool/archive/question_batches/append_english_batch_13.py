# -*- coding: utf-8 -*-
"""
Batch 13: Questions en_1201 to en_1350 (150 questions)
Targeting deficit categories:
- Phrasal Verbs: 50
- Spelling & Pronunciation: 40
- Common Errors & Confusables: 35
- Vocabulary & Collocations: 25
"""

import json

new_questions = [
    # --- PHRASAL VERBS (50 questions: en_1201 - en_1250) ---
    {
        "id": "en_1201",
        "question": "What does 'call off' mean in 'They had to call off the football match because of rain'?",
        "options": ["Cancel", "Postpone", "Relocate"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1202",
        "question": "Which phrasal verb means to delay or postpone something until a later time?",
        "options": ["Put off", "Put out", "Put away"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1203",
        "question": "If you 'run into' someone at the supermarket, what did you do?",
        "options": ["Met them unexpectedly", "Chased after them", "Argued with them"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1204",
        "question": "What does 'give up' mean in 'She decided to give up smoking'?",
        "options": ["Stop doing something", "Start a new routine", "Donate money"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1205",
        "question": "What does 'look after' mean in 'Can you look after my cat while I am away'?",
        "options": ["Take care of", "Search for", "Follow behind"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1206",
        "question": "Which phrasal verb means to extinguish a fire or cigarette?",
        "options": ["Put out", "Put down", "Put off"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1207",
        "question": "What does 'turn down' mean in 'He turned down the job offer in Chicago'?",
        "options": ["Rejected", "Accepted", "Negotiated"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1208",
        "question": "If an airplane 'takes off', what is it doing?",
        "options": ["Leaving the ground", "Landing safely", "Refueling"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1209",
        "question": "What does 'bring up' mean in 'Why did you bring up that embarrassing topic during dinner'?",
        "options": ["Mention or introduce", "Eat quickly", "Forget about"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1210",
        "question": "Which phrasal verb means to invent an explanation or story, often untruthful?",
        "options": ["Make up", "Make out", "Make off"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1211",
        "question": "What does 'break down' mean when describing a car on the motorway?",
        "options": ["Stop functioning", "Speed up", "Run out of fuel"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1212",
        "question": "If you 'come across' an old photograph in an attic, what does that mean?",
        "options": ["Found it by chance", "Threw it away", "Painted over it"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1213",
        "question": "What does 'cheer up' mean in 'I brought some flowers to cheer her up'?",
        "options": ["Make someone happier", "Applaud loudly", "Wake someone up"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1214",
        "question": "Which phrasal verb means to tolerate or endure something unpleasant?",
        "options": ["Put up with", "Keep up with", "Come up with"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1215",
        "question": "What does 'run out of' mean in 'We have run out of printer paper'?",
        "options": ["Depleted our supply", "Threw away", "Ordered extra"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1216",
        "question": "If you 'look up to' your older brother, what is your attitude toward him?",
        "options": ["You respect and admire him", "You supervise him", "You pity him"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1217",
        "question": "What does 'look down on' mean in social interactions?",
        "options": ["Feel superior to someone", "Bow respectfully", "Ignore completely"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1218",
        "question": "Which phrasal verb means to produce or formulate an idea or suggestion?",
        "options": ["Come up with", "Go through with", "Catch up with"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1219",
        "question": "What does 'get along with' mean in 'She gets along with all her colleagues'?",
        "options": ["Has a harmonious relationship", "Competes aggressively", "Shares transport"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1220",
        "question": "What does 'back down' mean during a heated debate?",
        "options": ["Withdraw a claim or concede", "Shout louder", "Walk away physically"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1221",
        "question": "If you 'doze off' while watching a documentary, what happened?",
        "options": ["You fell asleep briefly", "You lost concentration", "You turned off the TV"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1222",
        "question": "Which phrasal verb means to cancel or retract a previous statement?",
        "options": ["Take back", "Give back", "Fall back"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1223",
        "question": "What does 'break out' mean when referring to a war or epidemic?",
        "options": ["Start suddenly", "End peacefully", "Spread slowly"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1224",
        "question": "What does 'fall out with' someone mean?",
        "options": ["Quarrel and cease being friendly", "Trip over someone", "Lose contact gradually"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1225",
        "question": "What does 'cut down on' mean in 'The doctor advised him to cut down on sugar'?",
        "options": ["Reduce consumption", "Eliminate entirely", "Substitute with fruit"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1226",
        "question": "Which phrasal verb means to test something to see how well it operates?",
        "options": ["Try out", "Try on", "Try for"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1227",
        "question": "If you 'narrow down' a list of candidates from twenty to three, what did you do?",
        "options": ["Reduced the options", "Ranked them numerically", "Interviewed all of them"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1228",
        "question": "What does 'phase out' mean in industrial policy?",
        "options": ["Discontinue gradually", "Introduce immediately", "Replace with robots"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1229",
        "question": "What does 'brush up on' mean in 'I need to brush up on my Spanish before my trip'?",
        "options": ["Refresh your knowledge", "Learn from scratch", "Teach someone else"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1230",
        "question": "Which phrasal verb means to exhaust or deplete your energy completely?",
        "options": ["Burn out", "Turn out", "Run out"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1231",
        "question": "What does 'stand for' mean in 'What does the acronym UNESCO stand for'?",
        "options": ["Represent or signify", "Defend legally", "Replace in text"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1232",
        "question": "If you 'settle down' in your thirties, what does that usually refer to?",
        "options": ["Establish a stable, permanent life or family", "Retire from working", "Calm down after shouting"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1233",
        "question": "What does 'rule out' mean in 'The police have ruled out arson'?",
        "options": ["Excluded from consideration", "Confirmed as the cause", "Investigated further"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1234",
        "question": "Which phrasal verb means to compensate for a fault or deficiency?",
        "options": ["Make up for", "Look out for", "Take up on"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1235",
        "question": "What does 'call on' mean in an academic seminar?",
        "options": ["Ask a student to speak", "Phone someone", "Cancel the seminar"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1236",
        "question": "What does 'wear off' mean in 'The effect of the painkiller began to wear off'?",
        "options": ["Diminish gradually", "Take effect suddenly", "Cause drowsiness"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1237",
        "question": "Which phrasal verb means to unexpectedly arrive or appear at an event?",
        "options": ["Turn up", "Turn in", "Turn on"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1238",
        "question": "If a government decides to 'crack down on' tax evasion, what is it doing?",
        "options": ["Enforcing strict measures against it", "Ignoring minor violations", "Lowering tax penalties"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1239",
        "question": "What does 'iron out' mean in 'We need to iron out a few details before signing'?",
        "options": ["Resolve minor difficulties", "Print official copies", "Cancel the contract"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1240",
        "question": "Which phrasal verb means to inherit characteristics or look like an older relative?",
        "options": ["Take after", "Take over", "Take to"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1241",
        "question": "What does 'look into' mean in 'The committee promised to look into the allegations'?",
        "options": ["Investigate", "Dismiss", "Publish"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1242",
        "question": "What does 'hold up' mean in 'Traffic was held up by roadworks for two hours'?",
        "options": ["Delayed", "Rerouted", "Stopped permanently"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1243",
        "question": "Which phrasal verb means to abandon or drop out of an agreement or promise?",
        "options": ["Back out of", "Break out of", "Run out of"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1244",
        "question": "What does 'pass out' mean in 'He passed out from the intense heat'?",
        "options": ["Fainted or lost consciousness", "Died suddenly", "Became aggressive"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1245",
        "question": "What does 'drop off' mean in 'Can you drop me off near the library'?",
        "options": ["Deliver or set down from a vehicle", "Pick up", "Walk together"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1246",
        "question": "What does 'flesh out' mean in 'We need to flesh out this project proposal'?",
        "options": ["Add details and substance", "Shorten substantially", "Remove errors"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1247",
        "question": "Which phrasal verb means to yield or surrender under pressure?",
        "options": ["Give in", "Give out", "Give off"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1248",
        "question": "What does 'stand out' mean in 'Her artistic talent really stood out at school'?",
        "options": ["Was noticeably superior or prominent", "Caused trouble", "Went unnoticed"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1249",
        "question": "What does 'shore up' mean in 'The government intervened to shore up the currency'?",
        "options": ["Reinforce or support", "Depreciate", "Float freely"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1250",
        "question": "Which phrasal verb means to search through things hurriedly and untidily?",
        "options": ["Rummage through", "Look up", "Scan across"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Phrasal Verbs"
    },

    # --- SPELLING & PRONUNCIATION (40 questions: en_1251 - en_1290) ---
    {
        "id": "en_1251",
        "question": "Which word is spelled correctly?",
        "options": ["Embarrass", "Embarass", "Embaras"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1252",
        "question": "Which word is spelled correctly?",
        "options": ["Accommodate", "Acommodate", "Accomodate"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1253",
        "question": "Which word is spelled correctly?",
        "options": ["Necessary", "Neccessary", "Necesary"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1254",
        "question": "In the word 'debt', which letter is silent in standard pronunciation?",
        "options": ["b", "d", "t"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1255",
        "question": "In the word 'subtle', which letter is silent?",
        "options": ["b", "t", "l"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1256",
        "question": "Which word contains a silent 'p' at the beginning?",
        "options": ["Psychology", "Philosophy", "Pediatrics"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1257",
        "question": "Which word is spelled correctly?",
        "options": ["Rhythm", "Rythm", "Rhytm"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1258",
        "question": "Which word is spelled correctly?",
        "options": ["Conscientious", "Consciencious", "Consentious"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1259",
        "question": "In the word 'receipt', which consonant is silent?",
        "options": ["p", "c", "t"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1260",
        "question": "Which word is spelled correctly?",
        "options": ["Privilege", "Privelege", "Priviledge"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1261",
        "question": "How is the French loanword 'colonel' traditionally pronounced in English?",
        "options": ["Like 'kernel'", "Like 'col-o-nel'", "Like 'colon-el'"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1262",
        "question": "Which word is spelled correctly?",
        "options": ["Mischievous", "Mischevious", "Mischevous"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1263",
        "question": "In the word 'island', which letter is silent?",
        "options": ["s", "l", "d"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1264",
        "question": "Which word is spelled correctly?",
        "options": ["Maintenance", "Maintainance", "Maintenence"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1265",
        "question": "In the word 'salmon', which letter is normally silent in standard English?",
        "options": ["l", "m", "n"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1266",
        "question": "Which word is spelled correctly?",
        "options": ["Pronunciation", "Pronounciation", "Pronuntiation"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1267",
        "question": "Which letter is silent in the word 'knife'?",
        "options": ["k", "n", "f"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1268",
        "question": "Which word is spelled correctly?",
        "options": ["Bureaucracy", "Beurocracy", "Bureauocracy"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1269",
        "question": "In the word 'sword', which letter is silent?",
        "options": ["w", "r", "d"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1270",
        "question": "Which word is spelled correctly?",
        "options": ["Definite", "Definate", "Defanite"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1271",
        "question": "In the word 'asthma', which consonants are typically silent or reduced to a stop in standard British and American English?",
        "options": ["th", "st", "m"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1272",
        "question": "Which word is spelled correctly?",
        "options": ["Hierarchy", "Heirarchy", "Hierarcy"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1273",
        "question": "What is the phonetic term for the neutral central vowel sound 'ə' found in 'sofa'?",
        "options": ["Schwa", "Diphthong", "Plosive"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1274",
        "question": "Which word is spelled correctly?",
        "options": ["Questionnaire", "Questionaire", "Questionnare"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1275",
        "question": "In the word 'indict', how is the 'c' pronounced?",
        "options": ["It is silent ('in-dite')", "Like 'k' ('in-dikt')", "Like 's' ('in-dyst')"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1276",
        "question": "Which word is spelled correctly?",
        "options": ["Acquaintance", "Aquaintance", "Acquaintence"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1277",
        "question": "Which word is spelled correctly in standard British English?",
        "options": ["Manoeuvre", "Maneuvre", "Maneuvre"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1278",
        "question": "In the word 'corps' (e.g. Marine Corps), how is the end pronounced?",
        "options": ["Like 'core' ('kor')", "Like 'corpse' ('korps')", "Like 'corp' ('korp')"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1279",
        "question": "Which word is spelled correctly?",
        "options": ["Supersede", "Supercede", "Superseed"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1280",
        "question": "In the word 'doubt', which letter is silent?",
        "options": ["b", "u", "t"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1281",
        "question": "Which word is spelled correctly?",
        "options": ["Occurrence", "Occurence", "Ocurrence"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1282",
        "question": "Which word contains a silent 't'?",
        "options": ["Castle", "Cattle", "Bottle"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1283",
        "question": "Which word is spelled correctly?",
        "options": ["Inadvertent", "Inadvertant", "Inadvertint"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1284",
        "question": "In the word 'debris', which final consonant is silent in English pronunciation?",
        "options": ["s", "r", "b"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1285",
        "question": "Which word is spelled correctly?",
        "options": ["Millennium", "Millenium", "Milennium"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1286",
        "question": "In the word 'rendezvous', which final consonant is silent?",
        "options": ["s", "z", "d"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1287",
        "question": "Which word is spelled correctly?",
        "options": ["Playwright", "Playwrite", "Playright"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1288",
        "question": "What syllable receives the primary stress in the word 'photography'?",
        "options": ["Second syllable (to)", "First syllable (pho)", "Third syllable (gra)"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1289",
        "question": "Which word is spelled correctly?",
        "options": ["Fluorescent", "Flourescent", "Fluoresent"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1290",
        "question": "In the word 'gauge', which vowel sequence produces the /eɪ/ sound?",
        "options": ["au", "a", "u"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },

    # --- COMMON ERRORS & CONFUSABLES (35 questions: en_1291 - en_1325) ---
    {
        "id": "en_1291",
        "question": "What is the difference between 'stationary' and 'stationery'?",
        "options": ["'Stationary' means not moving; 'stationery' refers to writing materials", "'Stationary' means paper; 'stationery' means still", "Both mean exactly the same thing"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1292",
        "question": "Choose the correct word: 'The tax policy will _____ low-income families directly.'",
        "options": ["affect", "effect", "inflect"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1293",
        "question": "Choose the correct word: 'The new law had an immediate positive _____ on exports.'",
        "options": ["effect", "affect", "affectation"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1294",
        "question": "What is the difference between 'principal' and 'principle'?",
        "options": ["'Principal' is a head of school or main sum; 'principle' is a fundamental rule or truth", "'Principle' is the head of a school; 'principal' is a moral rule", "Both are interchangeable nouns"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1295",
        "question": "Choose the correct sentence regarding 'complement' and 'compliment':",
        "options": ["White wine complements fish, while saying 'you look great' is a compliment", "White wine compliments fish, while saying 'you look great' is a complement", "Both words have identical meanings"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1296",
        "question": "Which sentence correctly uses 'fewer'?",
        "options": ["There are fewer cars on the road today than yesterday.", "There is fewer traffic on the road today.", "She drank fewer water during the marathon."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1297",
        "question": "Which sentence correctly uses 'less'?",
        "options": ["We have less money than we anticipated.", "We have less dollars than we anticipated.", "There are less books on the shelf."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1298",
        "question": "What is the difference between 'disinterested' and 'uninterested' in formal English?",
        "options": ["'Disinterested' means impartial and unbiased; 'uninterested' means bored or indifferent", "'Disinterested' means bored; 'uninterested' means neutral", "There is no semantic difference"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1299",
        "question": "Choose the correct form: 'The dog wagged _____ tail happily.'",
        "options": ["its", "it's", "its'"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1300",
        "question": "Choose the correct form: '_____ raining outside, so take an umbrella.'",
        "options": ["It's", "Its", "Its'"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1301",
        "question": "What is the difference between 'imply' and 'infer'?",
        "options": ["A speaker implies; a listener infers", "A listener implies; a speaker infers", "They are exact synonyms used interchangeably"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1302",
        "question": "Choose the correct sentence:",
        "options": ["He wants to lie down on the sofa.", "He wants to lay down on the sofa.", "He wants to laid down on the sofa."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1303",
        "question": "Choose the correct sentence:",
        "options": ["Please lay the book on the counter.", "Please lie the book on the counter.", "Please lain the book on the counter."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1304",
        "question": "What is the difference between 'emigrate' and 'immigrate'?",
        "options": ["You emigrate FROM a country and immigrate TO a country", "You emigrate TO a country and immigrate FROM a country", "Emigrate applies only to animals"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1305",
        "question": "Choose the correct word: 'I have _____ books to read over the holidays.'",
        "options": ["too many", "too much", "too lot"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1306",
        "question": "What is the meaning of 'illicit' as opposed to 'elicit'?",
        "options": ["'Illicit' means illegal or unlawful; 'elicit' means to draw out a response", "'Illicit' means to draw out; 'elicit' means unlawful", "Both mean hidden"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1307",
        "question": "Choose the correct word: 'All employees attended the meeting _____ John, who was sick.'",
        "options": ["except", "accept", "excerpt"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1308",
        "question": "Choose the correct word: 'We are pleased to _____ your invitation to speak.'",
        "options": ["accept", "except", "aspect"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1309",
        "question": "What is the difference between 'farther' and 'further' in traditional usage?",
        "options": ["'Farther' relates to physical distance; 'further' relates to figurative depth or degree", "'Farther' relates to time; 'further' relates to physical distance", "There is no difference in any context"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1310",
        "question": "Choose the correct word: 'The company decided to _____ its operations overseas.'",
        "options": ["expand", "expend", "exponent"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1311",
        "question": "What is the meaning of 'prescribe' versus 'proscribe'?",
        "options": ["'Prescribe' means to recommend or authorise; 'proscribe' means to forbid or ban", "'Prescribe' means to prohibit; 'proscribe' means to recommend medicine", "Both mean to write a prescription"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1312",
        "question": "Choose the correct word: 'He gave me sound financial _____.'",
        "options": ["advice", "advise", "advicing"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1313",
        "question": "Choose the correct word: 'I strongly _____ you to check your passport expiration date.'",
        "options": ["advise", "advice", "advicer"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1314",
        "question": "What is the difference between 'allusion' and 'illusion'?",
        "options": ["'Allusion' is an indirect reference; 'illusion' is a false perception or deception", "'Allusion' is a magic trick; 'illusion' is a literary quotation", "Both describe visual distortions"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1315",
        "question": "Choose the correct word: 'This shirt is too _____ on me; I need a smaller size.'",
        "options": ["loose", "lose", "loss"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1316",
        "question": "Choose the correct word: 'Be careful not to _____ your train ticket.'",
        "options": ["lose", "loose", "loosen"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1317",
        "question": "What is the difference between 'ensure', 'insure', and 'assure'?",
        "options": ["'Ensure' means make certain; 'insure' relates to financial policies; 'assure' means give confidence to someone", "'Ensure' means give confidence; 'insure' means make certain; 'assure' is for life insurance", "All three words are completely interchangeable"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1318",
        "question": "Choose the correct word: 'The prisoner attempted to _____ the guards during the night.'",
        "options": ["elude", "allude", "delude"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1319",
        "question": "What is the difference between 'historic' and 'historical'?",
        "options": ["'Historic' means important in history; 'historical' means concerning or related to past events", "'Historic' means old; 'historical' means famous", "They are identical in meaning"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1320",
        "question": "Choose the correct form: 'Neither the manager nor the employees _____ present at the briefing.'",
        "options": ["were", "was", "is"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1321",
        "question": "Choose the correct form: 'Either the players or the coach _____ responsible for the strategy.'",
        "options": ["is", "are", "were"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1322",
        "question": "What is the difference between 'flout' and 'flaunt'?",
        "options": ["'Flout' means openly disregard a rule; 'flaunt' means display ostentatiously", "'Flout' means show off; 'flaunt' means break a rule", "Both mean to hide modesty"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1323",
        "question": "Choose the correct word: 'She received a _____ bouquet of flowers from her secret admirer.'",
        "options": ["complimentary", "complementary", "complating"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1324",
        "question": "Choose the correct word: 'The council decided to _____ new zoning regulations.'",
        "options": ["adopt", "adapt", "adept"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1325",
        "question": "What does 'adept' mean?",
        "options": ["Highly skilled or proficient", "To change or modify", "To legally take in a child"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },

    # --- VOCABULARY & COLLOCATIONS (25 questions: en_1326 - en_1350) ---
    {
        "id": "en_1326",
        "question": "Which verb typically collocates with 'a mistake'?",
        "options": ["Make", "Do", "Create"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1327",
        "question": "Which verb typically collocates with 'research'?",
        "options": ["Conduct", "Make", "Produce"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1328",
        "question": "Which adjective naturally collocates with 'rain' when it is falling heavily?",
        "options": ["Torrential", "Massive", "Deep"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1329",
        "question": "Which adverb typically collocates with 'forbidden'?",
        "options": ["Strictly", "Deeply", "Heavily"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1330",
        "question": "What is the meaning of the adjective 'ephemeral'?",
        "options": ["Lasting for a very short time", "Eternal and unchanging", "Extremely fragile"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1331",
        "question": "Which word is an antonym of 'superfluous'?",
        "options": ["Essential", "Abundant", "Redundant"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1332",
        "question": "Which verb collocates with 'an effort'?",
        "options": ["Make", "Do", "Commit"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1333",
        "question": "What does 'ubiquitous' mean?",
        "options": ["Found or appearing everywhere", "Extremely rare", "Dangerous to touch"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1334",
        "question": "Which adjective correctly pairs with 'traffic' to denote extreme congestion?",
        "options": ["Heavy", "Thick", "Crowded"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1335",
        "question": "What does the adjective 'meticulous' mean?",
        "options": ["Showing great attention to detail", "Easily frightened", "Careless and hurried"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1336",
        "question": "Which noun collocates with 'draw' in the context of reaching a judgment?",
        "options": ["Conclusion", "Summary", "Opinion"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1337",
        "question": "What does the word 'pragmatic' mean?",
        "options": ["Dealing with things sensibly and realistically", "Theoretical and impractical", "Strictly emotional"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1338",
        "question": "Which adverb naturally collocates with 'opposed' when two viewpoints conflict fundamentally?",
        "options": ["Diametrically", "Completely", "Widely"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1339",
        "question": "What is the meaning of 'garrulous'?",
        "options": ["Excessively talkative, especially on trivial matters", "Quiet and reserved", "Aggressive and combative"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1340",
        "question": "Which adjective naturally describes an 'apology' when expressed with genuine regret?",
        "options": ["Heartfelt", "Deep-seated", "Full-blown"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1341",
        "question": "What does 'ambivalent' mean?",
        "options": ["Having mixed feelings or contradictory ideas about something", "Unable to speak in public", "Completely sure and decisive"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1342",
        "question": "Which verb collocates with 'a complaint' when lodging one officially?",
        "options": ["File", "Do", "Give"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1343",
        "question": "What is the meaning of 'clandestine'?",
        "options": ["Kept secret or done secretively", "Loud and boisterous", "Clearly visible to all"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1344",
        "question": "Which adjective naturally collocates with 'competition' to describe relentless rivalry?",
        "options": ["Fierce", "Heavy", "Deep"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1345",
        "question": "What is the meaning of 'resilient'?",
        "options": ["Able to recoil or bounce back quickly from difficulties", "Fragile and easily shattered", "Rigid and uncompromising"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1346",
        "question": "Which verb collocates with 'an oath' in a court of law?",
        "options": ["Take", "Make", "Say"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1347",
        "question": "What does 'tenacious' mean?",
        "options": ["Holding firmly to an idea or goal; persistent", "Easily deterred by setbacks", "Quiet and hesitant"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1348",
        "question": "Which adjective naturally collocates with 'silence' when it is absolute?",
        "options": ["Deafening", "Shouting", "Roaring"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1349",
        "question": "What does 'surreptitious' mean?",
        "options": ["Kept secret, especially because it would not be approved of", "Open and public", "Lacking all emotion"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1350",
        "question": "Which verb collocates with 'a promise' when you fail to keep it?",
        "options": ["Break", "Lose", "Drop"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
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
