import json
import os

ENGLISH_FILE = os.path.join(os.path.dirname(__file__), '..', 'questions', 'languages', 'english.json')

new_questions = [
    # en_0401 to en_0425: Compound Plurals, Uncountable Nouns & Subjunctive Formulas
    {
        "id": "en_0401",
        "question": "What is the correct plural form of the compound noun 'passerby'?",
        "options": [
            "Passersby",
            "Passerbys",
            "Passersbys"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0402",
        "question": "What is the correct plural form of the title 'attorney general' in standard English?",
        "options": [
            "Attorneys general",
            "Attorney generals",
            "Attorneys generals"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar"
    },
    {
        "id": "en_0403",
        "question": "What is the correct plural of 'mother-in-law'?",
        "options": [
            "Mothers-in-law",
            "Mother-in-laws",
            "Mothers-in-laws"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar"
    },
    {
        "id": "en_0404",
        "question": "Which of the following nouns is strictly uncountable in standard English?",
        "options": [
            "Information",
            "Fact",
            "Suggestion"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar"
    },
    {
        "id": "en_0405",
        "question": "Which sentence correctly treats the uncountable noun 'furniture'?",
        "options": [
            "All the new office furniture was delivered yesterday afternoon.",
            "All the new office furnitures were delivered yesterday afternoon.",
            "Many furnitures were purchased for the new office."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors"
    },
    {
        "id": "en_0406",
        "question": "What does the fixed formulaic subjunctive expression 'Far be it from me' indicate?",
        "options": [
            "I do not wish or presume to criticize, interfere, or judge (used before offering an opinion)",
            "I am travelling to an extremely distant foreign destination",
            "I am completely isolated from all modern technology"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0407",
        "question": "What does the formulaic subjunctive expression 'Heaven forbid' express?",
        "options": [
            "A wish or hope that an undesirable or disastrous event will not happen",
            "A theological decree prohibiting certain dietary foods",
            "An astrological forecast predicting clear skies"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0408",
        "question": "What is the meaning of the adjective 'evanescent'?",
        "options": [
            "Quickly fading or disappearing; fleeting and ephemeral",
            "Possessing immense military fortitude and strength",
            "Shining with brilliant ultraviolet radiation"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0409",
        "question": "What does the idiom 'to bite the hand that feeds you' mean?",
        "options": [
            "To act with cruelty, hostility, or ingratitude toward someone who helps or supports you",
            "To suffer an accidental pet dog bite while offering treats",
            "To refuse an invitation to a formal charity dinner"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0410",
        "question": "What does the proverb 'a bird in the hand is worth two in the bush' mean?",
        "options": [
            "It is better to keep what you already have than to risk losing it by trying to get more",
            "Hunting birds in dense foliage requires specialised training",
            "Wild birds in nature are twice as healthy as caged ones"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0411",
        "question": "What is the meaning of the noun 'iconoclast'?",
        "options": [
            "A person who attacks cherished beliefs, traditional institutions, or established dogmas",
            "An artisan who restores antique religious paintings",
            "A software engineer specializing in user interface icons"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0412",
        "question": "What is the Greek etymological origin of the word 'iconoclast'?",
        "options": [
            "Eikon (image) + Klan (to break)",
            "Ikon (sign) + Plastikos (molded)",
            "Isos (equal) + Kratos (power)"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Etymology & Roots"
    },
    {
        "id": "en_0413",
        "question": "What does the phrasal verb 'to make up' mean in: 'After days of arguing, they finally made up'?",
        "options": [
            "To forgive each other and reconcile a friendship or relationship",
            "To fabricate an elaborate fictional story",
            "To apply cosmetics before an audition"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0414",
        "question": "What does the phrasal verb 'to make up' mean in: 'He made up an excuse for being late'?",
        "options": [
            "To invent, fabricate, or concoct a story or explanation",
            "To apologize humbly to an employer",
            "To pay monetary compensation"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0415",
        "question": "Choose the sentence that correctly distinguishes between 'continuous' and 'continual':",
        "options": [
            "'Continuous' means uninterrupted without stopping; 'continual' means recurring frequently over time.",
            "'Continual' means uninterrupted; 'continuous' means sporadic and intermittent.",
            "Both words are exact synonyms with no distinction in usage."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors"
    },
    {
        "id": "en_0416",
        "question": "Which sentence demonstrates the correct use of 'continual'?",
        "options": [
            "His continual interruptions throughout the morning made it impossible to concentrate.",
            "A circle is formed by a continual line without breaks.",
            "Water flowed in a continual stream from the waterfall."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors"
    },
    {
        "id": "en_0417",
        "question": "What does the idiom 'straight from the horse's mouth' mean?",
        "options": [
            "Directly from the original or most reliable source; firsthand information",
            "Whispered quietly during an equestrian competition",
            "Reported informally by untrustworthy bystanders"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0418",
        "question": "What is the meaning of the adjective 'egalitarian'?",
        "options": [
            "Believing in or based on the principle that all people are equal and deserve equal rights and opportunities",
            "Promoting strict aristocratic and feudal hierarchies",
            "Relating to birds that migrate across polar icecaps"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0419",
        "question": "What does the expression 'at the drop of a hat' mean?",
        "options": [
            "Immediately and without the slightest hesitation or delay",
            "Accidentally losing an item of formal headwear",
            "Only when prompted by a referee's starting signal"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0420",
        "question": "Select the correct spelling of the noun referring to 'excessive pride or self-confidence that leads to downfall':",
        "options": [
            "Hubris",
            "Heubris",
            "Hubriss"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0421",
        "question": "What is the Greek mythological origin of the concept of 'nemesis'?",
        "options": [
            "Nemesis was the Greek goddess of divine retribution and vengeance against hubris",
            "Nemesis was a legendary multi-headed serpent in Arcadia",
            "Nemesis was an ancient philosopher known for strict geometry"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0422",
        "question": "What does 'nemesis' mean in modern storytelling and character analysis?",
        "options": [
            "A persistent, formidable rival or archenemy; or an inescapable agent of someone's downfall",
            "A humorous sidekick who provides comic relief",
            "A mysterious mentor who trains young warriors"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literary Devices"
    },
    {
        "id": "en_0423",
        "question": "Which phrasal verb means 'to look back on past events thoughtfully'?",
        "options": [
            "Look back on",
            "Look into",
            "Look up to"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0424",
        "question": "What is the meaning of the adjective 'truculent'?",
        "options": [
            "Eager or quick to argue or fight; aggressively defiant",
            "Exceptionally peaceful, calm, and soothing",
            "Honest and straightforward in disclosing trade secrets"
        ],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulary"
    },
    {
        "id": "en_0425",
        "question": "What does the proverb 'let sleeping dogs lie' advise?",
        "options": [
            "Do not instigate trouble or reopen old controversies that are currently peaceful",
            "Ensure that domestic pets receive adequate rest",
            "Never wake a guard dog during patrol duties"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },

    # en_0426 to en_0450: Mythological Words, Nuanced Diction & Grammar
    {
        "id": "en_0426",
        "question": "From which Greek god does the word 'panic' derive?",
        "options": [
            "Pan, the god of the wild whose shout caused sudden irrational terror in travelers",
            "Poseidon, the god of earthquakes and oceans",
            "Plutus, the god of subterranean wealth"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0427",
        "question": "From which Roman god does the adjective 'martial' (e.g., 'martial arts', 'martial law') derive?",
        "options": [
            "Mars, the Roman god of war",
            "Mercury, the messenger god",
            "Minerva, the goddess of wisdom"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0428",
        "question": "What is the origin of the verb 'to tantalize'?",
        "options": [
            "King Tantalus, who was punished in Hades by having fruit and water withdraw whenever he reached for them",
            "The ancient city of Tarentum known for luxury fabrics",
            "A rare mineral that melts at body temperature"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0429",
        "question": "What does the verb 'to tantalize' mean today?",
        "options": [
            "To torment or tease someone with the sight or promise of something that remains unobtainable",
            "To satisfy hunger completely with an extravagant feast",
            "To negotiate a peace treaty under strict diplomatic terms"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary"
    },
    {
        "id": "en_0430",
        "question": "From which mythological youth does the word 'narcissist' originate?",
        "options": [
            "Narcissus, who fell in love with his own reflection in a pool of water",
            "Nestor, the wise counselor of the Greeks at Troy",
            "Nicodemus, an ancient philosopher in Athens"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0431",
        "question": "Choose the sentence that correctly distinguishes between 'ingenious' and 'ingenuous':",
        "options": [
            "'Ingenious' means clever, inventive, and brilliant; 'ingenuous' means innocent, naive, and unsuspecting.",
            "'Ingenuous' means clever and inventive; 'ingenious' means naive and gullible.",
            "Both words mean having an engineering background."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors"
    },
    {
        "id": "en_0432",
        "question": "Which sentence demonstrates the correct use of 'ingenious'?",
        "options": [
            "She designed an ingenious mechanism that purified water using solar energy.",
            "The child was too ingenious to realize that strangers might deceive him.",
            "An ingenious smile showed how innocent and trusting the girl was."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0433",
        "question": "What does the idiom 'a wild goose chase' mean?",
        "options": [
            "A foolish, futile, or hopeless search for something that does not exist or cannot be found",
            "An adventurous hunting expedition across northern marshes",
            "A high-speed pursuit of escaping prisoners"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0434",
        "question": "Who is credited with first using the phrase 'wild-goose chase' in English literature?",
        "options": [
            "William Shakespeare (in Romeo and Juliet)",
            "Geoffrey Chaucer (in The Canterbury Tales)",
            "John Milton (in Paradise Lost)"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0435",
        "question": "What is the meaning of the noun 'dichotomy'?",
        "options": [
            "A division or contrast between two things that are represented as being entirely opposed or distinct",
            "A surgical incision performed with robotic equipment",
            "A musical chord played by two contrasting instruments"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0436",
        "question": "What does the phrasal verb 'to stand out' mean?",
        "options": [
            "To be easily noticeable, prominent, or clearly distinguished from others",
            "To wait outside in cold weather",
            "To refuse to enter an examination room"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0437",
        "question": "Select the correct spelling of the word denoting 'a lavish, pleasure-seeking lifestyle':",
        "options": [
            "Hedonism",
            "Heedonism",
            "Headonism"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0438",
        "question": "What is the definition of a 'sybarite' in literary vocabulary?",
        "options": [
            "A person who is self-indulgent in their fondness for sensuous luxury",
            "A member of an ancient monastic order committed to silence",
            "A specialized diver searching for underwater minerals"
        ],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulary"
    },
    {
        "id": "en_0439",
        "question": "What is the meaning of the adjective 'chimerical'?",
        "options": [
            "Existing only as the product of unchecked imagination; wildly fanciful; unrealistic",
            "Relating strictly to laboratory chemical reactions",
            "Possessing extraordinary mechanical durability"
        ],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulary"
    },
    {
        "id": "en_0440",
        "question": "What does the expression 'to hold one's horses' mean?",
        "options": [
            "To slow down, wait, or be patient before acting",
            "To groom horses in a stable",
            "To secure an equestrian saddle firmly"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0441",
        "question": "Which sentence correctly demonstrates the use of 'lest' without a modal auxiliary in formal English?",
        "options": [
            "They set off early lest they miss the dawn tide.",
            "They set off early lest they will miss the dawn tide.",
            "They set off early lest they missed the dawn tide."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar"
    },
    {
        "id": "en_0442",
        "question": "What is the difference between 'historic' and 'histrionic'?",
        "options": [
            "'Historic' means famous or important in history; 'histrionic' means overly theatrical, dramatic, or melodramatic.",
            "'Histrionic' means famous in history; 'historic' means theatrical.",
            "They are interchangeable synonyms referring to stage actors."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors"
    },
    {
        "id": "en_0443",
        "question": "What does the adjective 'histrionic' mean?",
        "options": [
            "Excessively theatrical or melodramatic in character or style; overdone",
            "Relating to ancient Greek architectural columns",
            "Possessing immense physical stature"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0444",
        "question": "What does the phrasal verb 'to turn up' mean in: 'He finally turned up at midnight'?",
        "options": [
            "To arrive or appear, especially unexpectedly or after an absence",
            "To increase the volume of an audio device",
            "To fold up the hem of trousers"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0445",
        "question": "What does the idiom 'to throw someone a lifeline' mean?",
        "options": [
            "To offer help or financial support to someone in a desperate or critical situation",
            "To throw a rescue ring to an active swimmer in a pool",
            "To read someone's palm according to fortune-telling tradition"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0446",
        "question": "Select the sentence with the correct use of 'scarcely' followed by inversion:",
        "options": [
            "Scarcely had the debate started when the opposing candidate walked out.",
            "Scarcely the debate had started when the candidate walked out.",
            "Scarcely had the debate started than the candidate walked out."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar"
    },
    {
        "id": "en_0447",
        "question": "What is the meaning of the adjective 'meritorious'?",
        "options": [
            "Deserving reward, praise, or commendation; praiseworthy",
            "Extremely wealthy and financially prosperous",
            "Pertaining strictly to maritime law and shipping"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0448",
        "question": "What does the expression 'to have bigger fish to fry' mean?",
        "options": [
            "To have more important or pressing matters to attend to",
            "To prepare an elaborate seafood banquet",
            "To catch an oversized game fish during a competition"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0449",
        "question": "Which word is spelled correctly according to standard English?",
        "options": [
            "Sovereignty",
            "Soveriegnty",
            "Sovereigntie"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0450",
        "question": "What does the noun 'sovereignty' mean?",
        "options": [
            "Supreme power or authority; the authority of a state to govern itself",
            "A monetary coin of low nominal value",
            "An international treaty concerning air traffic control"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary"
    },

    # en_0451 to en_0475: Prepositions, Literary Devices & Verbal Puzzles
    {
        "id": "en_0451",
        "question": "Which preposition correctly completes: 'His comments were bordering ___ insolence'?",
        "options": [
            "on",
            "at",
            "with"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Prepositions"
    },
    {
        "id": "en_0452",
        "question": "What is the meaning of the verb 'to border on'?",
        "options": [
            "To come close to or verge on being something undesirable",
            "To mark geographic boundaries with stone pillars",
            "To surround a painting with an ornate wooden frame"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0453",
        "question": "What does the idiom 'to leave no stone unturned' emphasize?",
        "options": [
            "Thoroughness and relentless diligence in searching or investigating",
            "Landscaping a rocky garden plot",
            "Systematically destroying historical masonry"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0454",
        "question": "Which of the following is a classic example of 'hypophora' in rhetoric?",
        "options": [
            "A figure of speech in which a writer or speaker raises a question and then immediately answers it",
            "An excessive exaggeration that distorts the truth",
            "A dramatic pause in the middle of a rhyming poem"
        ],
        "answer": 0,
        "difficulty": "expert",
        "category": "Literary Devices"
    },
    {
        "id": "en_0455",
        "question": "In the famous speech: 'What is our aim? I can answer in one word: Victory', which rhetorical device is used?",
        "options": [
            "Hypophora",
            "Litotes",
            "Oxymoron"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literary Devices"
    },
    {
        "id": "en_0456",
        "question": "What is the meaning of the adjective 'clandestine'?",
        "options": [
            "Kept secret or done secretively, especially because illicit",
            "Conducted openly under official parliamentary supervision",
            "Loud, noisy, and attracting public attention"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0457",
        "question": "What does the idiom 'to spill one's guts' mean in informal English?",
        "options": [
            "To confess everything or disclose all personal secrets and information",
            "To suffer severe internal injuries in sports",
            "To drop kitchen groceries on a clean floor"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0458",
        "question": "Identify the word containing a silent 't':",
        "options": [
            "Listen",
            "Latent",
            "Letter"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0459",
        "question": "What does the phrasal verb 'to hold back' mean?",
        "options": [
            "To hesitate, restrain, or suppress an emotion or action",
            "To support someone's posture while lifting weights",
            "To reverse a motorized vehicle into a driveway"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0460",
        "question": "What is the meaning of the adjective 'abstruse'?",
        "options": [
            "Difficult to understand; obscure and esoteric",
            "Direct, simple, and straightforward in design",
            "Extremely sharp and pointed like a needle"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0461",
        "question": "Which of the following words is a close synonym of 'abstruse'?",
        "options": [
            "Arcane",
            "Apparent",
            "Obvious"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0462",
        "question": "What does the idiom 'to wash one's dirty linen in public' mean?",
        "options": [
            "To discuss private, embarrassing disputes or scandals openly before others",
            "To use an open-air laundromat on a public street",
            "To hang laundry on balconies in violation of building rules"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0463",
        "question": "Choose the sentence that correctly employs the past subjunctive with 'as though':",
        "options": [
            "He walked into the boardroom as though he owned the entire corporation.",
            "He walked into the boardroom as though he owns the entire corporation.",
            "He walked into the boardroom as though he will own the corporation."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0464",
        "question": "What is the meaning of the noun 'verisimilitude' in literary criticism?",
        "options": [
            "The appearance or semblance of being true, real, or plausible in fiction",
            "A rapid sequence of rhyming verses in comedy",
            "The tragic death of a sympathetic main protagonist"
        ],
        "answer": 0,
        "difficulty": "expert",
        "category": "Literary Devices"
    },
    {
        "id": "en_0465",
        "question": "What does the idiom 'the shoe is on the other foot' signify?",
        "options": [
            "The situation has reversed, and the person who previously had the advantage or power is now at a disadvantage",
            "Someone has put their footwear on backward",
            "A pedestrian has tripped over their untied shoelaces"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0466",
        "question": "Which suffix is attached to the noun 'scandal' to form a verb meaning 'to shock by immoral action'?",
        "options": [
            "-ize (Scandalize)",
            "-en (Scandalen)",
            "-ify (Scandalify)"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Linguistics & Word Formation"
    },
    {
        "id": "en_0467",
        "question": "What does the phrasal verb 'to break out' mean in: 'A fierce argument broke out among the delegates'?",
        "options": [
            "To start suddenly and unexpectedly (referring to war, fire, or dispute)",
            "To escape from a heavily guarded prison cell",
            "To develop an allergic skin reaction"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0468",
        "question": "What is the definition of the word 'talisman'?",
        "options": [
            "An object, typically an inscribed ring or stone, thought to have magic powers and to bring good luck",
            "A lengthy narrative poem recited by medieval minstrels",
            "A military rank equivalent to a sergeant major"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0469",
        "question": "From which language did English borrow the word 'talisman'?",
        "options": [
            "Arabic (tilsam, from Greek telesma)",
            "Norse (tal-man)",
            "Gaelic (tul-is-man)"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0470",
        "question": "What does the idiom 'to hold all the aces' mean?",
        "options": [
            "To be in a commanding, completely advantageous position over rivals",
            "To cheat in a card game by concealing aces in a sleeve",
            "To play professional tennis at Wimbledon"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0471",
        "question": "Select the correct spelling of the adjective meaning 'unfavorable, opposing, or hostile':",
        "options": [
            "Adverse",
            "Averse",
            "Adverce"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors"
    },
    {
        "id": "en_0472",
        "question": "What is the difference between 'adverse' and 'averse'?",
        "options": [
            "'Adverse' means harmful, unfavorable, or hostile (conditions); 'averse' means strongly disinclined or opposed (feelings of a person).",
            "'Averse' means harmful weather; 'adverse' means having a strong distaste.",
            "They are archaic synonyms with no modern grammatical distinction."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors"
    },
    {
        "id": "en_0473",
        "question": "Which sentence correctly demonstrates the use of 'averse'?",
        "options": [
            "She is not averse to taking calculated financial risks.",
            "The flight was canceled due to averse weather conditions.",
            "They suffered from an averse economic recession."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors"
    },
    {
        "id": "en_0474",
        "question": "What is the meaning of the adjective 'salubrious'?",
        "options": [
            "Health-giving; healthy; pleasant and beneficial to well-being",
            "Extremely oily and greasy to the touch",
            "Dangerous and filled with venomous serpents"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0475",
        "question": "What does the idiom 'to jump out of the frying pan into the fire' mean?",
        "options": [
            "To escape from a bad or difficult situation only to end up in one that is even worse",
            "To burn food while attempting a delicate cooking technique",
            "To take bold steps to resolve domestic arguments"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },

    # en_0476 to en_0500: Advanced Etymology, Inversions & Style
    {
        "id": "en_0476",
        "question": "What is the meaning of the Latin legal phrase 'de facto'?",
        "options": [
            "In fact, reality, or actual practice, whether by legal right or not",
            "By formal written decree and official legislation",
            "Under severe military court-martial investigation"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Loanwords & Terminology"
    },
    {
        "id": "en_0477",
        "question": "What is the antonym of 'de facto' in jurisprudence?",
        "options": [
            "De jure (by legal right or lawful entitlement)",
            "Ipso facto",
            "Prima facie"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Loanwords & Terminology"
    },
    {
        "id": "en_0478",
        "question": "What is the meaning of the Latin phrase 'prima facie' in law and logic?",
        "options": [
            "Based on the first impression; accepted as correct until proven otherwise",
            "A final judgment delivered by a supreme court",
            "A confidential agreement between defense lawyers"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Loanwords & Terminology"
    },
    {
        "id": "en_0479",
        "question": "What does the expression 'to have cold feet' mean?",
        "options": [
            "To experience sudden hesitation, nervous anxiety, or fear before a major commitment or action",
            "To suffer from poor blood circulation during winter",
            "To walk barefoot on frozen arctic tundra"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0480",
        "question": "Which sentence contains a correct inverted conditional with 'were to':",
        "options": [
            "Were they to discover our secret, our entire strategy would unravel.",
            "Were they discovered our secret, our entire strategy would unravel.",
            "Were they discover our secret, our strategy will unravel."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar"
    },
    {
        "id": "en_0481",
        "question": "What is the meaning of the adjective 'equanimous'?",
        "options": [
            "Calm, composed, and even-tempered, especially under stress",
            "Possessing identical physical dimensions",
            "Prone to sudden wild outbursts of anger"
        ],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulary"
    },
    {
        "id": "en_0482",
        "question": "What is the noun corresponding to 'equanimous'?",
        "options": [
            "Equanimity",
            "Equanimousness",
            "Equanimitude"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0483",
        "question": "What does the phrasal verb 'to check out' mean in: 'You should check out the new modern art gallery'?",
        "options": [
            "To inspect, explore, investigate, or look at something interesting",
            "To pay the bill and depart from a hotel room",
            "To pass an item through a supermarket scanner"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0484",
        "question": "What does the idiom 'to kick the can down the road' mean in political speech?",
        "options": [
            "To defer, delay, or postpone dealing with a difficult problem in the hope that it will be solved later",
            "To play traditional children's games in a park",
            "To litter public walkways with metallic cans"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0485",
        "question": "Which word is spelled correctly?",
        "options": [
            "Millennium",
            "Milennium",
            "Millenium"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0486",
        "question": "What is the plural of 'millennium'?",
        "options": [
            "Millennia (or Millenniums)",
            "Millennias",
            "Millennii"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0487",
        "question": "What is the definition of the word 'tendentious'?",
        "options": [
            "Expressing or intending to promote a particular cause or point of view, especially a controversial one; biased",
            "Tending to break under tensile mechanical stress",
            "Remarkably gentle, compassionate, and tender"
        ],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulary"
    },
    {
        "id": "en_0488",
        "question": "What does the idiom 'to burn the midnight oil' emphasize about a person's behavior?",
        "options": [
            "Their diligence, hard work, and dedication late into the night",
            "Their reckless waste of domestic resources",
            "Their fear of sleeping in complete darkness"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0489",
        "question": "Select the sentence with the correct use of 'no sooner':",
        "options": [
            "She had no sooner stepped out of the office than the heavy rain began.",
            "She had no sooner stepped out of the office when the heavy rain began.",
            "No sooner she had stepped out than the heavy rain began."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0490",
        "question": "What is the meaning of the adjective 'laconic'?",
        "options": [
            "Using very few words; concise, terse, and to the point",
            "Extremely expressive, verbose, and talkative",
            "Relating strictly to ancient Spartan pottery"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0491",
        "question": "What is the geographical and historical origin of the adjective 'laconic'?",
        "options": [
            "Derived from Laconia, the ancient Greek region around Sparta whose citizens were renowned for brief speech",
            "Derived from Lake Lacon in ancient Thrace",
            "Derived from Latin lacus (lake)"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0492",
        "question": "What is a famous historical example of a 'laconic phrase'?",
        "options": [
            "The Spartans replying 'If' when Philip II of Macedon warned what he would do if he invaded their land",
            "Caesar saying 'Alea iacta est' at the Rubicon",
            "Alexander the Great shouting 'Eureka' in Syracuse"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0493",
        "question": "What does the idiom 'to throw down the gauntlet' mean?",
        "options": [
            "To issue a formal challenge or invitation to a fight or competition",
            "To drop protective armor due to battlefield fatigue",
            "To surrender unconditionally to an adversary"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0494",
        "question": "What was a medieval 'gauntlet' in armor?",
        "options": [
            "An armored glove worn by medieval knights to protect the hand and wrist",
            "A heavy shield bearing a heraldic crest",
            "A specialized lance used in jousting tournaments"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0495",
        "question": "Which sentence correctly demonstrates the use of 'the more... the more' correlative comparative structure?",
        "options": [
            "The more you practice your conversational English, the more confident you become.",
            "The more you practice conversational English, more you become confident.",
            "More you practice conversational English, more confident you become."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar"
    },
    {
        "id": "en_0496",
        "question": "What is the meaning of the word 'antediluvian'?",
        "options": [
            "Belonging to the time before the biblical Flood; ridiculously old-fashioned or primitive",
            "Deeply submerged beneath marine ocean trenches",
            "Immune to water damage during severe typhoons"
        ],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulary"
    },
    {
        "id": "en_0497",
        "question": "What does the expression 'to have an ax to grind' mean?",
        "options": [
            "To have a private, selfish, or biased reason for doing or saying something",
            "To sharpen forestry tools before cutting wood",
            "To seek reconciliation with an estranged neighbor"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0498",
        "question": "Which of the following words contains a silent 'g'?",
        "options": [
            "Gnome",
            "Magnet",
            "Signal"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0499",
        "question": "What does the phrasal verb 'to bring in' mean in: 'The consulting firm brought in two new international partners'?",
        "options": [
            "To introduce or involve someone in a project or business venture",
            "To arrest and detain a criminal suspect",
            "To carry garden furniture indoors before rain"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0500",
        "question": "What is the term for a word formed from the initial letters of other words and pronounced as a single word (e.g., 'UNESCO', 'OPEC', 'RADAR')?",
        "options": [
            "Acronym",
            "Initialism (like 'FBI' or 'BBC', where letters are spoken separately)",
            "Portmanteau"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Linguistics & Word Formation"
    }
]

def main():
    with open(ENGLISH_FILE, 'r', encoding='utf-8') as f:
        data = json.load(f)
        
    print(f"Current count in english.json: {len(data)}")
    
    seen_ids = {q['id'] for q in data}
    for q in new_questions:
        assert q['id'] not in seen_ids, f"Duplicate ID: {q['id']}"
        assert len(q['options']) == 3, f"Question {q['id']} must have exactly 3 options"
        assert 0 <= q['answer'] <= 2, f"Question {q['id']} answer out of bounds"
        assert 'Case #' not in q['question']
        data.append(q)
        seen_ids.add(q['id'])
        
    with open(ENGLISH_FILE, 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        
    print(f"Added {len(new_questions)} questions! Total now: {len(data)} questions.")

if __name__ == '__main__':
    main()
