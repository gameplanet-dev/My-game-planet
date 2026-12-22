# -*- coding: utf-8 -*-
"""
Batch 14: Questions en_1351 to en_1500 (150 questions)
Distribution:
- Phrasal Verbs: 40 questions (en_1351 to en_1390)
- Literature & Rhetoric: 40 questions (en_1391 to en_1430)
- Grammar & Syntax: 40 questions (en_1431 to en_1470)
- Spelling & Pronunciation: 30 questions (en_1471 to en_1500)
"""

import json

new_questions = [
    # --- PHRASAL VERBS (40 questions: en_1351 - en_1390) ---
    {
        "id": "en_1351",
        "question": "What does 'call for' mean in 'This celebration calls for champagne'?",
        "options": ["Requires or deserves", "Shouts out loudly", "Cancels completely"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1352",
        "question": "Which phrasal verb means to escape punishment or consequence for an offense?",
        "options": ["Get away with", "Get down to", "Get round to"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1353",
        "question": "What does 'count on' mean in 'You can always count on David in an emergency'?",
        "options": ["Rely on or trust", "Calculate numbers with", "Blame someone"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1354",
        "question": "Which phrasal verb means to start a journey or trip?",
        "options": ["Set off", "Set in", "Set back"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1355",
        "question": "What does 'bring about' mean in 'Technological advances brought about massive social change'?",
        "options": ["Caused to happen", "Prevented from occurring", "Circulated widely"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1356",
        "question": "If something 'comes to light', what has happened to it?",
        "options": ["It is revealed or made known", "It caught fire", "It was solved mathematically"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1357",
        "question": "What does 'look down on' mean in social relationships?",
        "options": ["Consider oneself superior to others", "Admire humble people", "Bend to inspect something"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1358",
        "question": "Which phrasal verb means to review or inspect something carefully from start to end?",
        "options": ["Go over", "Go off", "Go out"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1359",
        "question": "What does 'show off' mean in social situations?",
        "options": ["Boastfully display abilities or possessions", "Arrive early", "Introduce oneself politely"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1360",
        "question": "Which phrasal verb means to delay or hinder progress or schedule?",
        "options": ["Set back", "Set upon", "Set out"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1361",
        "question": "What does 'pull through' mean in medical recovery?",
        "options": ["Survive a serious illness or injury", "Undergo surgery", "Relapse into illness"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1362",
        "question": "Which phrasal verb means to pay a short, informal visit?",
        "options": ["Drop by", "Drop out", "Drop off"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1363",
        "question": "What does 'scale down' mean regarding a manufacturing plan?",
        "options": ["Reduce in scope or size", "Weigh raw materials", "Expand to new markets"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1364",
        "question": "Which phrasal verb means to gradually stop using or consuming something harmful?",
        "options": ["Wean off", "Take off", "Cast off"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1365",
        "question": "What does 'step down' mean when referring to a CEO or government minister?",
        "options": ["Resign from a high position", "Take elevator down", "Take over more duties"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1366",
        "question": "What does 'wind up' mean in 'We wound up staying at a hotel near the airport'?",
        "options": ["Ended up in a particular state or place", "Blew strongly", "Left deliberately"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1367",
        "question": "Which phrasal verb means to yield or surrender in an argument?",
        "options": ["Give in", "Give away", "Give up on"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1368",
        "question": "What does 'draw up' mean in 'The solicitor drew up the lease agreement'?",
        "options": ["Drafted or formulated in writing", "Folded neatly", "Cancelled officially"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1369",
        "question": "Which phrasal verb means to deplete or consume reserves completely?",
        "options": ["Eat into", "Eat out", "Eat up"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1370",
        "question": "What does 'stem from' mean in 'Many social problems stem from poverty'?",
        "options": ["Originate or derive from", "Block or stop", "Accelerate because of"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1371",
        "question": "Which phrasal verb means to begin an activity with serious determination?",
        "options": ["Knuckle down", "Knock down", "Kneel down"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1372",
        "question": "What does 'gloss over' mean in journalism?",
        "options": ["Treat a problem superficially or ignore its flaws", "Polish a camera lens", "Explain in detail"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1373",
        "question": "Which phrasal verb means to recover or regain consciousness?",
        "options": ["Come to", "Come on", "Come through"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1374",
        "question": "What does 'zero in on' mean in problem solving?",
        "options": ["Direct all attention toward a specific target", "Reduce numbers to nil", "Disregard completely"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1375",
        "question": "Which phrasal verb means to abandon one's position or admit defeat in negotiations?",
        "options": ["Cave in", "Cave out", "Dig in"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1376",
        "question": "What does 'boil down to' mean in summary?",
        "options": ["Be the essential or most fundamental point", "Cook until dry", "Become very hot"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1377",
        "question": "Which phrasal verb means to dispose of or sell off assets rapidly?",
        "options": ["Offload", "Load up", "Onload"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1378",
        "question": "What does 'clam up' mean in a conversation or interrogation?",
        "options": ["Refuse to speak or become completely silent", "Speak very fast", "Cry uncontrollably"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1379",
        "question": "Which phrasal verb means to endure a difficult period without breaking down?",
        "options": ["Tide over", "Tide through", "Tide away"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1380",
        "question": "What does 'iron out' mean when reviewing a draft agreement?",
        "options": ["Resolve discrepancies or minor issues", "Press the parchment", "Sign the contract"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1381",
        "question": "Which phrasal verb means to test water depth or test public opinion before acting?",
        "options": ["Sound out", "Speak out", "Sing out"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1382",
        "question": "What does 'pan out' mean in 'Let us wait and see how the investment pans out'?",
        "options": ["Develops or turns out", "Loses all profit", "Spreads across countries"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1383",
        "question": "Which phrasal verb means to make something seem less significant or serious than it is?",
        "options": ["Play down", "Play up", "Play through"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1384",
        "question": "What does 'weed out' mean in job applications?",
        "options": ["Eliminate unsuitable candidates", "Hire gardening staff", "Interview finalists"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1385",
        "question": "Which phrasal verb means to establish or substantiate a theory with facts?",
        "options": ["Bear out", "Bear down", "Bear up"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1386",
        "question": "What does 'brush aside' mean in public relations?",
        "options": ["Dismiss or ignore an objection lightly", "Clean thoroughly", "Promote vigorously"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1387",
        "question": "Which phrasal verb means to cause something to begin or happen rapidly?",
        "options": ["Spark off", "Blow off", "Burn off"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1388",
        "question": "What does 'chalk up to' mean in 'Let us chalk this mistake up to inexperience'?",
        "options": ["Attribute something to a particular cause", "Write on a blackboard", "Calculate financial debt"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1389",
        "question": "Which phrasal verb means to slowly decline into worse conditions or bad habits?",
        "options": ["Slip into", "Slip by", "Slip off"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1390",
        "question": "What does 'phase in' mean in corporate restructuring?",
        "options": ["Introduce gradually in stages", "Cancel suddenly", "Outsource overseas"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },

    # --- LITERATURE & RHETORIC (40 questions: en_1391 - en_1430) ---
    {
        "id": "en_1391",
        "question": "What figure of speech gives human attributes to non-human things or abstract ideas?",
        "options": ["Personification", "Hyperbole", "Metonymy"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1392",
        "question": "Which literary term refers to the main character or hero of a story?",
        "options": ["Protagonist", "Antagonist", "Deuteragonist"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1393",
        "question": "Which literary term refers to the character who opposes the central protagonist?",
        "options": ["Antagonist", "Confidant", "Narrator"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1394",
        "question": "What is an intentional exaggeration used for rhetorical effect called?",
        "options": ["Hyperbole", "Litotes", "Euphemism"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1395",
        "question": "What rhetorical device expresses an affirmative by negating its contrary (e.g. 'not bad at all')?",
        "options": ["Litotes", "Chiasmus", "Zeugma"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1396",
        "question": "Who wrote the 19th-century gothic novel 'Frankenstein; or, The Modern Prometheus'?",
        "options": ["Mary Shelley", "Bram Stoker", "Emily Brontë"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1397",
        "question": "Which novel opens with the line: 'It was the best of times, it was the worst of times'?",
        "options": ["A Tale of Two Cities", "Great Expectations", "Bleak House"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1398",
        "question": "Who wrote 'A Tale of Two Cities'?",
        "options": ["Charles Dickens", "Thomas Hardy", "William Makepeace Thackeray"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1399",
        "question": "What poetic form consists of 14 lines usually written in iambic pentameter?",
        "options": ["Sonnet", "Villanelle", "Ballad"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1400",
        "question": "In rhetoric, which appeal relies on ethics, credibility, and authority?",
        "options": ["Ethos", "Pathos", "Logos"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1401",
        "question": "In rhetoric, which appeal relies on emotion, empathy, and passion?",
        "options": ["Pathos", "Ethos", "Logos"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1402",
        "question": "In rhetoric, which appeal relies on reason, logic, and factual data?",
        "options": ["Logos", "Pathos", "Ethos"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1403",
        "question": "What is the repetition of the same initial consonant sounds in neighboring words called?",
        "options": ["Alliteration", "Assonance", "Consonance"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1404",
        "question": "What is the repetition of internal vowel sounds in nearby words called?",
        "options": ["Assonance", "Alliteration", "Onomatopoeia"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1405",
        "question": "Which American author wrote 'The Old Man and the Sea' and 'A Farewell to Arms'?",
        "options": ["Ernest Hemingway", "F. Scott Fitzgerald", "John Steinbeck"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1406",
        "question": "What figure of speech joins contradictory or incongruous terms (e.g. 'deafening silence')?",
        "options": ["Oxymoron", "Simile", "Epithet"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1407",
        "question": "What is a seemingly contradictory statement that reveals a deeper truth upon inspection?",
        "options": ["Paradox", "Irony", "Anaphora"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1408",
        "question": "Which play by William Shakespeare features the tragic Danish prince contemplating 'To be, or not to be'?",
        "options": ["Hamlet", "Macbeth", "King Lear"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1409",
        "question": "Who wrote 'Wuthering Heights', the classic romance drama set on the Yorkshire moors?",
        "options": ["Emily Brontë", "Charlotte Brontë", "Anne Brontë"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1410",
        "question": "Which sister wrote 'Jane Eyre'?",
        "options": ["Charlotte Brontë", "Emily Brontë", "Anne Brontë"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1411",
        "question": "What is the repetition of a word or phrase at the beginning of successive sentences called?",
        "options": ["Anaphora", "Epistrophe", "Synecdoche"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1412",
        "question": "What is the repetition of a word or phrase at the end of successive clauses called?",
        "options": ["Epistrophe", "Anaphora", "Polysyndeton"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1413",
        "question": "Which figure of speech substitutes the name of an attribute or adjunct for that of the thing meant (e.g. 'the crown' for royalty)?",
        "options": ["Metonymy", "Synecdoche", "Irony"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1414",
        "question": "Which figure of speech uses a part to represent the whole (e.g. 'all hands on deck')?",
        "options": ["Synecdoche", "Metonymy", "Hyperbole"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1415",
        "question": "Who wrote the dystopian masterpiece 'Brave New World'?",
        "options": ["Aldous Huxley", "George Orwell", "Ray Bradbury"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1416",
        "question": "What is the release of pent-up emotional tension experienced by an audience during a tragedy called?",
        "options": ["Catharsis", "Hubris", "Hamartia"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1417",
        "question": "What ancient Greek theatrical term denotes tragic excessive pride or arrogance?",
        "options": ["Hubris", "Catharsis", "Anagnorisis"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1418",
        "question": "What ancient Greek theatrical term denotes the tragic flaw or fatal error of judgment in a protagonist?",
        "options": ["Hamartia", "Peripeteia", "Mimesis"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1419",
        "question": "Who wrote the seminal epic poem 'Paradise Lost' describing the fall of man?",
        "options": ["John Milton", "Alexander Pope", "Geoffrey Chaucer"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1420",
        "question": "Which rhetorical structure reverses grammatical structures in successive phrases (e.g. 'Ask not what your country can do for you...')?",
        "options": ["Chiasmus", "Asyndeton", "Anastrophe"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1421",
        "question": "Who wrote the classic novella 'Heart of Darkness'?",
        "options": ["Joseph Conrad", "E. M. Forster", "Virginia Woolf"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1422",
        "question": "What is the deliberate omission of conjunctions between words or clauses called?",
        "options": ["Asyndeton", "Polysyndeton", "Zeugma"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1423",
        "question": "What rhetorical scheme deliberately uses multiple conjunctions in close succession?",
        "options": ["Polysyndeton", "Asyndeton", "Aposiopesis"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1424",
        "question": "Who wrote the stream-of-consciousness modernist novel 'Mrs Dalloway'?",
        "options": ["Virginia Woolf", "James Joyce", "Gertrude Stein"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1425",
        "question": "Which literary work by Geoffrey Chaucer is considered a foundational pillar of Middle English poetry?",
        "options": ["The Canterbury Tales", "Beowulf", "Sir Gawain and the Green Knight"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1426",
        "question": "What literary device suddenly stops speech, leaving a sentence unfinished (indicated by a dash or ellipsis)?",
        "options": ["Aposiopesis", "Anadiplosis", "Antimetabole"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1427",
        "question": "In drama, what is an extended speech delivered by a character alone on stage to express their inner thoughts called?",
        "options": ["Soliloquy", "Dialogue", "Aside"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1428",
        "question": "Who wrote 'The Rime of the Ancient Mariner' containing the line 'Water, water, everywhere, nor any drop to drink'?",
        "options": ["Samuel Taylor Coleridge", "William Wordsworth", "Lord Byron"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1429",
        "question": "Which figure of speech applies a single verb or adjective to two or more nouns with different meanings (e.g. 'He took his coat and his leave')?",
        "options": ["Zeugma", "Synecdoche", "Irony"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1430",
        "question": "Who wrote the 1922 landmark modernist poem 'The Waste Land'?",
        "options": ["T. S. Eliot", "Ezra Pound", "W. B. Yeats"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },

    # --- GRAMMAR & SYNTAX (40 questions: en_1431 - en_1470) ---
    {
        "id": "en_1431",
        "question": "Which mood is used to express wishes, hypotheses, or conditions contrary to fact?",
        "options": ["Subjunctive mood", "Indicative mood", "Imperative mood"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1432",
        "question": "Identify the subjunctive form in: 'If I _____ you, I would accept the scholarship.'",
        "options": ["were", "was", "am"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1433",
        "question": "Which of the following is a non-finite verb form?",
        "options": ["Gerund", "Past tense", "Present simple"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1434",
        "question": "What grammatical error occurs in: 'Walking through the woods, the rain began to pour'?",
        "options": ["Dangling modifier", "Split infinitive", "Comma splice"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1435",
        "question": "What punctuation error joins two independent clauses with only a comma?",
        "options": ["Comma splice", "Dangling participle", "Sentence fragment"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1436",
        "question": "In English syntax, which constituent immediately follows a copular (linking) verb?",
        "options": ["Subject complement (predicate nominative or adjective)", "Direct object", "Indirect object"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1437",
        "question": "Which sentence contains an indirect object?",
        "options": ["He sent his mother a postcard.", "He painted the wall blue.", "He arrived very late."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1438",
        "question": "What is the term for a verb that requires both a direct object and an indirect object?",
        "options": ["Ditransitive verb", "Monotransitive verb", "Intransitive verb"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1439",
        "question": "Choose the grammatically correct relative pronoun: 'The professor _____ gave the lecture was brilliant.'",
        "options": ["who", "whom", "which"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1440",
        "question": "Choose the grammatically correct relative pronoun: 'The author _____ we met yesterday signed my book.'",
        "options": ["whom", "who", "which"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1441",
        "question": "What type of clause is 'Although it was raining heavily' in 'Although it was raining heavily, we played soccer'?",
        "options": ["Adverbial clause of concession", "Noun clause", "Relative clause"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1442",
        "question": "What is the tense of 'She had been studying for three hours before the test started'?",
        "options": ["Past perfect continuous", "Past perfect simple", "Present perfect continuous"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1443",
        "question": "Which word function is performed by 'running' in 'Running is good cardiovascular exercise'?",
        "options": ["Gerund functioning as subject noun", "Present participle adjective", "Infinitive verb"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1444",
        "question": "Which sentence correctly illustrates subject-auxiliary inversion after a negative adverb?",
        "options": ["Rarely have I seen such dedication.", "Rarely I have seen such dedication.", "Rarely seen I have such dedication."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1445",
        "question": "Choose the sentence with correct inversion:",
        "options": ["Not only did he win first prize, but he also broke the record.", "Not only he won first prize, but he also broke the record.", "Not only won he first prize, but he also broke the record."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1446",
        "question": "What type of conditional is: 'If you heat water to 100 degrees Celsius, it boils'?",
        "options": ["Zero conditional", "First conditional", "Second conditional"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1447",
        "question": "What type of conditional is: 'If it rains tomorrow, we will stay at home'?",
        "options": ["First conditional", "Zero conditional", "Third conditional"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1448",
        "question": "What type of conditional is: 'If I won the lottery, I would travel around the world'?",
        "options": ["Second conditional", "First conditional", "Third conditional"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1449",
        "question": "What type of conditional is: 'If we had taken that train, we would have missed the flight'?",
        "options": ["Third conditional", "Second conditional", "First conditional"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1450",
        "question": "What is the voice of: 'The historic bridge was restored by engineers last year'?",
        "options": ["Passive voice", "Active voice", "Middle voice"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1451",
        "question": "What grammatical term describes placing an adverb between 'to' and the verb in an infinitive (e.g. 'to boldly go')?",
        "options": ["Split infinitive", "Dangling modifier", "Ellipsis"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1452",
        "question": "Which of the following is a subordinating conjunction?",
        "options": ["Although", "And", "Or"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1453",
        "question": "Which of the following is a coordinating conjunction?",
        "options": ["But", "Because", "Whenever"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1454",
        "question": "What grammatical term denotes a word or phrase that renames or identifies an adjacent noun (e.g. 'Jane, our lead scientist')?",
        "options": ["Appositive", "Predicate adjective", "Gerund"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1455",
        "question": "Which case is 'me' in the sentence 'The teacher questioned me'?",
        "options": ["Objective (accusative) case", "Nominative case", "Possessive (genitive) case"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1456",
        "question": "What part of speech is 'swiftly' in 'The cheetah ran swiftly across the savannah'?",
        "options": ["Adverb of manner", "Adjective", "Preposition"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1457",
        "question": "What is the comparative form of the adjective 'good'?",
        "options": ["Better", "Gooder", "Best"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1458",
        "question": "What is the superlative form of the adjective 'bad'?",
        "options": ["Worst", "Baddest", "Worse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1459",
        "question": "What type of aspect is marked by 'be + -ing'?",
        "options": ["Progressive (continuous) aspect", "Perfect aspect", "Habitual aspect"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1460",
        "question": "What type of aspect is marked by 'have + past participle'?",
        "options": ["Perfect aspect", "Progressive aspect", "Simple aspect"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1461",
        "question": "In 'The dog barked at the stranger', what is the prepositional phrase?",
        "options": ["at the stranger", "barked at", "the dog barked"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1462",
        "question": "Which pronoun is an indefinite pronoun?",
        "options": ["Everyone", "Them", "Which"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1463",
        "question": "Which sentence contains a reciprocal pronoun?",
        "options": ["The two colleagues congratulated each other.", "She introduced herself.", "They fixed their car."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1464",
        "question": "What is the term for a sentence with one independent clause and at least one dependent clause?",
        "options": ["Complex sentence", "Compound sentence", "Simple sentence"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1465",
        "question": "What is the term for a sentence with two independent clauses connected by a coordinating conjunction?",
        "options": ["Compound sentence", "Complex sentence", "Compound-complex sentence"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1466",
        "question": "What is the function of 'that you came' in 'It is vital that you came'?",
        "options": ["Noun clause", "Adjective clause", "Adverb clause"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1467",
        "question": "Choose the sentence containing an intransitive verb:",
        "options": ["The baby slept peacefully.", "The boy kicked the ball.", "She ate an apple."],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1468",
        "question": "What part of speech is 'upon' in 'Once upon a time'?",
        "options": ["Preposition", "Conjunction", "Adverb"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1469",
        "question": "What grammatical mood is used to state a factual statement or ask a question?",
        "options": ["Indicative mood", "Imperative mood", "Subjunctive mood"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1470",
        "question": "What grammatical mood issues commands or requests (e.g. 'Shut the door')?",
        "options": ["Imperative mood", "Indicative mood", "Subjunctive mood"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },

    # --- SPELLING & PRONUNCIATION (30 questions: en_1471 - en_1500) ---
    {
        "id": "en_1471",
        "question": "Which word is spelled correctly?",
        "options": ["Connoisseur", "Connoiseur", "Connoiseur"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1472",
        "question": "Which word is spelled correctly?",
        "options": ["Liaison", "Liason", "Liasion"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1473",
        "question": "In the word 'handkerchief', which consonant letter is silent in standard pronunciation?",
        "options": ["d", "h", "n"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1474",
        "question": "Which word is spelled correctly?",
        "options": ["Minuscule", "Miniscule", "Miniscal"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1475",
        "question": "Which word is spelled correctly?",
        "options": ["Diarrhea", "Diarhea", "Diahrrea"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1476",
        "question": "In the word 'Wednesday', which letter is silent in standard pronunciation?",
        "options": ["The first 'd'", "The 's'", "The 'y'"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1477",
        "question": "Which word is spelled correctly?",
        "options": ["Sacrilegious", "Sacreligious", "Sacriligious"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1478",
        "question": "In the word 'calm', which letter is silent in standard Received Pronunciation and General American?",
        "options": ["l", "c", "m"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1479",
        "question": "Which word is spelled correctly?",
        "options": ["Separate", "Seperate", "Seprate"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1480",
        "question": "Which word is spelled correctly?",
        "options": ["Definitely", "Definately", "Definetly"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1481",
        "question": "In the word 'subpoena', how is the prefix pronounced?",
        "options": ["Like 'suh-' with silent 'b'", "Like 'sub-' with voiced 'b'", "Like 'sop-'"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1482",
        "question": "Which word is spelled correctly?",
        "options": ["Acquiesce", "Aquiesce", "Acquesce"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1483",
        "question": "In the word 'fasten', which letter is silent?",
        "options": ["t", "s", "n"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1484",
        "question": "Which word is spelled correctly?",
        "options": ["Gubernatorial", "Gubernitorial", "Goubernatorial"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1485",
        "question": "In the word 'autumn', which letter is silent?",
        "options": ["n", "m", "u"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1486",
        "question": "Which word is spelled correctly?",
        "options": ["Perseverance", "Perseverence", "Perserverance"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1487",
        "question": "What is the primary stress in the word 'economical'?",
        "options": ["Third syllable (nom)", "First syllable (e)", "Second syllable (co)"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1488",
        "question": "Which word is spelled correctly?",
        "options": ["Indispensable", "Indispensible", "Indespensable"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1489",
        "question": "In the word 'solemn', which letter is silent?",
        "options": ["n", "m", "l"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1490",
        "question": "Which word is spelled correctly?",
        "options": ["Noticeable", "Noticable", "Noticeble"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1491",
        "question": "In the word 'isle', which letter is silent?",
        "options": ["s", "i", "l"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1492",
        "question": "Which word is spelled correctly?",
        "options": ["Tyranny", "Tyrany", "Tyranney"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1493",
        "question": "What phonetic term describes two vowel sounds joined in one syllable (e.g. /aɪ/ in 'eye')?",
        "options": ["Diphthong", "Monophthong", "Triphthong"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1494",
        "question": "Which word is spelled correctly?",
        "options": ["Bellwether", "Bellweather", "Belwether"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1495",
        "question": "In the word 'listen', which consonant is silent?",
        "options": ["t", "s", "n"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1496",
        "question": "Which word is spelled correctly?",
        "options": ["Playwright", "Playwrite", "Playrite"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1497",
        "question": "What is the primary stress placement in 'catastrophe'?",
        "options": ["Second syllable (tas)", "First syllable (ca)", "Third syllable (tro)"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1498",
        "question": "Which word is spelled correctly?",
        "options": ["Unconscionable", "Unconscionible", "Unconscenable"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1499",
        "question": "In the word 'yacht', which consonants are silent in pronunciation?",
        "options": ["ch", "y", "t"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1500",
        "question": "Which word is spelled correctly?",
        "options": ["Idiosyncrasy", "Idiosyncracy", "Ideosyncrasy"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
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
