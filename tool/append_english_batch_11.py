import json
import os

ENGLISH_FILE = os.path.join(os.path.dirname(__file__), '..', 'questions', 'languages', 'english.json')

new_questions = [
    # en_1001 to en_1040: Common Errors & Confusables (40 questions)
    {
        "id": "en_1001",
        "question": "Which sentence correctly distinguishes between 'allusion' and 'illusion'?",
        "options": [
            "The poem contains an allusion to Greek mythology, while the magician created an optical illusion.",
            "The poem contains an illusion to Greek mythology, while the magician created an optical allusion.",
            "Both words mean an optical trick performed on stage."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1002",
        "question": "What is the difference between 'complementary' and 'complimentary'?",
        "options": [
            "'Complementary' means combining in such a way as to enhance each other; 'complimentary' means expressing praise or given free of charge.",
            "'Complimentary' means enhancing each other; 'complementary' means free of charge.",
            "Both words are spelling variants with identical definitions."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1003",
        "question": "Choose the sentence that correctly uses 'complimentary':",
        "options": [
            "Guests at the luxury resort received complimentary breakfast and a spa voucher.",
            "The blue tie was complimentary to his grey suit.",
            "The two business partners had complementary skills that never clashed."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1004",
        "question": "What is the difference between 'disinterested' and 'uninterested'?",
        "options": [
            "'Disinterested' means unbiased, impartial, and neutral; 'uninterested' means bored or not caring.",
            "'Disinterested' means completely bored; 'uninterested' means objective and fair.",
            "They are synonyms and can be used interchangeably in legal testimony."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1005",
        "question": "Which sentence correctly demonstrates the usage of 'disinterested'?",
        "options": [
            "We appointed a disinterested third-party mediator to arbitrate the commercial dispute fairly.",
            "He was completely disinterested in mathematics and fell asleep during class.",
            "She gave a disinterested yawn during the opera performance."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1006",
        "question": "Choose the sentence that correctly distinguishes between 'prescribe' and 'proscribe':",
        "options": [
            "The doctor prescribed antibiotics, while the university regulations proscribed cheating.",
            "The doctor proscribed antibiotics, while the university regulations prescribed cheating.",
            "Both verbs mean to recommend medical treatment."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1007",
        "question": "What does the verb 'to proscribe' mean?",
        "options": [
            "To forbid, prohibit, or ban something by law or authority",
            "To write a medical recipe for a patient",
            "To describe the physical symptoms of a disease"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1008",
        "question": "What is the difference between 'continual' and 'continuous'?",
        "options": [
            "'Continual' happens repeatedly with pauses in between; 'continuous' happens without any interruption whatsoever.",
            "'Continuous' happens with pauses; 'continual' never stops.",
            "There is no difference between them in grammar handbooks."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1009",
        "question": "Which sentence correctly uses 'continuous'?",
        "options": [
            "The waterfall produced a continuous roar that never ceased day or night.",
            "The phone rang in continuous intervals throughout the morning.",
            "He suffered from continuous coughs that came and went every hour."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1010",
        "question": "Choose the sentence that correctly distinguishes between 'emigrate' and 'immigrate':",
        "options": [
            "Millions emigrated from Europe in the 19th century and immigrated to North America.",
            "Millions immigrated from Europe in the 19th century and emigrated to North America.",
            "Both verbs describe traveling domestically within one country."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1011",
        "question": "What is the difference between 'flaunt' and 'flout'?",
        "options": [
            "'Flaunt' means to display ostentatiously to show off; 'flout' means to openly disregard or break a rule or law.",
            "'Flout' means to show off wealth; 'flaunt' means to disobey court orders.",
            "Both words mean to applaud someone warmly."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1012",
        "question": "Which sentence correctly demonstrates 'flout'?",
        "options": [
            "The reckless motorist continued to flout speed limits despite multiple heavy fines.",
            "He loved to flout his expensive diamond watch at every party.",
            "She flouted her academic diplomas on social media."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1013",
        "question": "What is the difference between 'historic' and 'historical'?",
        "options": [
            "'Historic' refers to what is famous, momentous, or important in history; 'historical' refers to anything concerning the past.",
            "'Historical' refers to famous events only; 'historic' refers to fictional stories.",
            "They are interchangeable terms with no distinction in usage."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1014",
        "question": "Which sentence correctly demonstrates 'historic'?",
        "options": [
            "The signing of the armistice treaty was a historic milestone that ended the war.",
            "The professor published a historic novel set in ancient Rome.",
            "She conducted historic research on 18th-century tax records."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1015",
        "question": "What is the difference between 'loose' and 'lose'?",
        "options": [
            "'Loose' is an adjective meaning not tight or free; 'lose' is a verb meaning to be deprived of or fail to win.",
            "'Lose' is an adjective meaning untied; 'loose' is a verb meaning to misplace an object.",
            "Both words are homophones pronounced with an identical 'z' sound."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1016",
        "question": "Choose the sentence that correctly uses both 'loose' and 'lose':",
        "options": [
            "If your belt is too loose, you might lose your trousers.",
            "If your belt is too lose, you might loose your trousers.",
            "If your belt is too loose, you might loose your trousers."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1017",
        "question": "What is the difference between 'principal' and 'principle'?",
        "options": [
            "'Principal' means the head of a school, main, or capital sum; 'principle' is a fundamental rule, truth, or moral belief.",
            "'Principle' means the head of a school; 'principal' is an ethical rule.",
            "Both words are spelled differently but carry identical dictionary meanings."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1018",
        "question": "Which sentence correctly uses 'principle'?",
        "options": [
            "He refused to accept the bribe as a matter of moral principle.",
            "The principle of the high school addressed the graduating seniors.",
            "The loan requires payment of both interest and principle."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1019",
        "question": "What is the difference between 'stationary' and 'stationery'?",
        "options": [
            "'Stationary' (with an 'a') means not moving; 'stationery' (with an 'e') refers to writing paper, envelopes, and office supplies.",
            "'Stationery' means unmoving; 'stationary' means writing paper.",
            "They are alternative spellings depending on British versus American English."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1020",
        "question": "A helpful mnemonic to remember 'stationery' (writing paper) is:",
        "options": [
            "StationEry has an 'E' like Envelope and lEtter.",
            "StationAry has an 'A' like Apple.",
            "Stationery rhymes with library."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1021",
        "question": "What is the difference between 'adverse' and 'averse'?",
        "options": [
            "'Adverse' means harmful, unfavorable, or hostile (conditions); 'averse' means having a strong feeling of opposition or dislike (people).",
            "'Averse' refers to bad weather; 'adverse' refers to reluctant people.",
            "They are interchangeable synonyms in modern prose."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1022",
        "question": "Which sentence correctly demonstrates 'averse'?",
        "options": [
            "The conservative investor is averse to high-risk speculative stocks.",
            "The outdoor festival was canceled due to averse weather conditions.",
            "The drug caused several averse medical reactions."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1023",
        "question": "What is the difference between 'capital' and 'capitol'?",
        "options": [
            "'Capital' is the seat of government, money, or uppercase letter; 'capitol' (with an 'o') specifically refers to the legislative building.",
            "'Capitol' is the seat of government; 'capital' is only the building.",
            "Both words refer exclusively to monetary currency."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1024",
        "question": "Choose the sentence that correctly uses 'capitol':",
        "options": [
            "Tourists admired the magnificent dome of the United States Capitol in Washington, D.C.",
            "Paris is the capitol of France.",
            "The startup raised three million dollars in venture capitol."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1025",
        "question": "What is the difference between 'censor', 'censure', and 'sensor'?",
        "options": [
            "'Censor' removes objectionable material; 'censure' officially rebukes or criticizes; 'sensor' detects physical stimuli.",
            "'Censure' detects motion; 'sensor' removes bad words; 'censor' gives praise.",
            "All three are variants of acoustic audio monitors."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1026",
        "question": "Which sentence correctly demonstrates the verb 'censure'?",
        "options": [
            "The ethics committee voted unanimously to censure the senator for misconduct.",
            "The television station decided to censure the graphic violence from the news broadcast.",
            "The automatic door opened when its infrared censure triggered."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1027",
        "question": "What is the difference between 'elicit' and 'illicit'?",
        "options": [
            "'Elicit' is a verb meaning to draw out or evoke; 'illicit' is an adjective meaning illegal or forbidden.",
            "'Illicit' is a verb meaning to extract; 'elicit' is an adjective meaning criminal.",
            "Both words describe official diplomatic procedures."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1028",
        "question": "Which sentence correctly uses 'elicit'?",
        "options": [
            "The detective's gentle questioning managed to elicit the truth from the nervous witness.",
            "Smuggling endangered wildlife across the border is an elicit activity.",
            "He was convicted of running an elicit casino in his basement."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1029",
        "question": "What is the difference between 'ingenious' and 'ingenuous'?",
        "options": [
            "'Ingenious' means clever, inventive, and brilliant; 'ingenuous' means innocent, naive, and unsuspecting.",
            "'Ingenuous' means having an engineering degree; 'ingenious' means gullible.",
            "Both adjectives refer to individuals with mechanical engineering talents."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1030",
        "question": "Which sentence correctly demonstrates 'ingenuous'?",
        "options": [
            "Her ingenuous nature made it easy for cynical swindlers to take advantage of her trust.",
            "The architect presented an ingenuous solution to optimize limited space.",
            "He invented an ingenuous solar-powered irrigation pump."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1031",
        "question": "What is the difference between 'eminent' and 'imminent'?",
        "options": [
            "'Eminent' means distinguished, famous, or respected; 'imminent' means about to happen very soon.",
            "'Imminent' means famous; 'eminent' means looming or approaching.",
            "They are regional spelling variants with identical definitions."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1032",
        "question": "Which sentence correctly demonstrates 'imminent'?",
        "options": [
            "The dark storm clouds and howling wind indicated that a tornado was imminent.",
            "The conference keynote was delivered by an imminent neurosurgeon.",
            "She received an award for her imminent contributions to chemistry."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1033",
        "question": "What is the difference between 'council' and 'counsel'?",
        "options": [
            "'Council' is an administrative group or assembly; 'counsel' is advice or legal representation (or the act of advising).",
            "'Counsel' is a city committee; 'council' is legal advice.",
            "They are homographs with zero grammatical or legal distinction."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1034",
        "question": "Which sentence correctly uses both 'council' and 'counsel'?",
        "options": [
            "The town council sought expert legal counsel before approving the new commercial development.",
            "The town counsel sought expert legal council before approving the new commercial development.",
            "The town council sought expert legal council before approving the development."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1035",
        "question": "What is the difference between 'discrete' and 'discreet'?",
        "options": [
            "'Discrete' means separate, distinct, and individual; 'discreet' means cautious, prudent, and unobtrusive.",
            "'Discreet' means separate and disconnected; 'discrete' means keeping secrets.",
            "They are interchangeable spellings in mathematics and literature."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1036",
        "question": "Which sentence correctly uses 'discrete'?",
        "options": [
            "The research study broke the continuous data into five discrete categories for analysis.",
            "The personal assistant was commended for being discrete about the celebrity's travel plans.",
            "He made a discrete inquiry into his competitor's financial situation."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1037",
        "question": "What is the difference between 'persecute' and 'prosecute'?",
        "options": [
            "'Persecute' means to harass, oppress, or mistreat someone unfairly; 'prosecute' means to bring legal action against someone in a court of law.",
            "'Prosecute' means to oppress religious minorities; 'persecute' is a trial before a judge.",
            "Both verbs are synonymous terms in maritime navigation."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1038",
        "question": "Which sentence correctly demonstrates 'prosecute'?",
        "options": [
            "The district attorney decided to prosecute the suspects for corporate embezzlement.",
            "The tyrannical regime continued to prosecute citizens for their religious beliefs.",
            "Refugees fled across the border to avoid being prosecuted by the dictator's army."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1039",
        "question": "What is the difference between 'bated' and 'baited'?",
        "options": [
            "'With bated breath' means with breath held back due to suspense or fear; 'baited' refers to placing food on a hook or trap.",
            "'With baited breath' means holding one's breath; 'bated' is fish food.",
            "Both words are exact synonyms with no distinction in usage."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1040",
        "question": "Which phrase correctly spells the suspenseful idiom?",
        "options": [
            "Waiting with bated breath",
            "Waiting with baited breath",
            "Waiting with bathed breath"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },

    # en_1041 to en_1070: Spelling & Pronunciation (30 questions)
    {
        "id": "en_1041",
        "question": "Which of the following is the correct spelling of the word meaning 'essential or unable to be dispensed with'?",
        "options": [
            "Indispensable",
            "Indispensible",
            "Indespensable"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1042",
        "question": "Which of the following is the correct spelling of the word meaning 'harassment or annoying persistence'?",
        "options": [
            "Harassment",
            "Harrasment",
            "Harrassment"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1043",
        "question": "Which of the following is the correct spelling of the word meaning 'to take the place of someone or something previously in authority'?",
        "options": [
            "Supersede",
            "Supercede",
            "Superceed"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1044",
        "question": "Which word is spelled correctly?",
        "options": [
            "Embarrassment",
            "Embarassment",
            "Embarasment"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1045",
        "question": "Identify the word containing a silent 'p':",
        "options": [
            "Pneumonia",
            "Pancreas",
            "Perpetual"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1046",
        "question": "Identify the word containing a silent 'b':",
        "options": [
            "Subtle",
            "Subtitle",
            "Robust"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1047",
        "question": "Identify the word containing a silent 'w':",
        "options": [
            "Wreckage",
            "Wallet",
            "Wonder"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1048",
        "question": "Identify the word containing a silent 'c':",
        "options": [
            "Indict",
            "Index",
            "Impact"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1049",
        "question": "How is the legal term 'indict' correctly pronounced in English?",
        "options": [
            "in-DITE (rhymes with polite)",
            "in-DIKT",
            "in-DISH-t"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1050",
        "question": "Which word is spelled correctly according to standard American English?",
        "options": [
            "Privilege",
            "Priviledge",
            "Privelege"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1051",
        "question": "Which word is spelled correctly?",
        "options": [
            "Mischievous",
            "Mischievious",
            "Mischevous"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1052",
        "question": "How many syllables are in the word 'mischievous' when pronounced correctly in standard English?",
        "options": [
            "Three syllables (MIS-chiv-us)",
            "Four syllables (mis-CHEE-vee-us)",
            "Two syllables (MIS-chus)"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1053",
        "question": "Which word is spelled correctly?",
        "options": [
            "Occurred",
            "Occured",
            "Ocurred"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1054",
        "question": "Why does 'occur' double its final consonant when adding '-ed' (occurred)?",
        "options": [
            "Because it is a two-syllable word ending in a single consonant preceded by a single vowel, with stress on the final syllable",
            "Because English always doubles letters before '-ed'",
            "Because it is derived from Latin"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1055",
        "question": "Why does 'happen' NOT double its final consonant when adding '-ed' (happened)?",
        "options": [
            "Because the primary stress is on the first syllable (HAP-pen), not the final syllable",
            "Because 'happen' is an irregular verb",
            "Because consonants ending in 'n' never double in English"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1056",
        "question": "Which word is spelled correctly?",
        "options": [
            "Definitely",
            "Definately",
            "Definitly"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1057",
        "question": "Which word is spelled correctly?",
        "options": [
            "Separate",
            "Seperate",
            "Seprate"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1058",
        "question": "A helpful mnemonic to remember the spelling of 'separate' is:",
        "options": [
            "There is 'A RAT' in sep-a-rat-e.",
            "There is an 'E' in the middle.",
            "Separate sounds like celebrate."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1059",
        "question": "Which word is spelled correctly?",
        "options": [
            "Playwright",
            "Playwrite",
            "Playright"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1060",
        "question": "Why is a drama writer called a 'playwright' rather than a 'playwrite'?",
        "options": [
            "From the archaic word 'wright' meaning a builder, craftsman, or maker (like a wheelwright or shipwright)",
            "Because they have the legal right to their plays",
            "It was a misspelling made in Shakespeare's First Folio"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1061",
        "question": "Which of the following words contains a silent 'g'?",
        "options": [
            "Phlegm",
            "Pigment",
            "Plague"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1062",
        "question": "Which of the following words contains a silent 's'?",
        "options": [
            "Aisle",
            "Alley",
            "Action"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1063",
        "question": "Which word is spelled correctly?",
        "options": [
            "Hierarchy",
            "Heirarchy",
            "Hierarcy"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1064",
        "question": "Which word is spelled correctly?",
        "options": [
            "Grip",
            "Grippe",
            "Both: 'Grip' is to grasp; 'Grippe' is an archaic term for influenza"
        ],
        "answer": 2,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1065",
        "question": "Which word is spelled correctly?",
        "options": [
            "Liaison",
            "Liason",
            "Liasion"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1066",
        "question": "Which word is spelled correctly?",
        "options": [
            "Questionnaire",
            "Questionaire",
            "Questionnare"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1067",
        "question": "Which word is spelled correctly?",
        "options": [
            "Receipt",
            "Reciept",
            "Receet"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1068",
        "question": "The spelling rule 'I before E except after C' applies to which of the following words?",
        "options": [
            "Deceive",
            "Ancient",
            "Sovereign"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1069",
        "question": "Which of the following is a famous exception to the 'I before E except after C' rule?",
        "options": [
            "Weird",
            "Shield",
            "Brief"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1070",
        "question": "Which word contains a silent 'd'?",
        "options": [
            "Wednesday",
            "Wonderful",
            "Wisdom"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },

    # en_1071 to en_1100: Phrasal Verbs (30 questions)
    {
        "id": "en_1071",
        "question": "What does the phrasal verb 'to brush off' mean in social communication?",
        "options": [
            "To dismiss, ignore, or treat someone or their suggestions as unimportant",
            "To remove dust from clothing with a handheld brush",
            "To polish dental enamel"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1072",
        "question": "What does the phrasal verb 'to call out someone' mean in modern discourse?",
        "options": [
            "To challenge, confront, or expose someone's improper, dishonest, or unfair behavior publicly",
            "To shout someone's name in a loud assembly",
            "To invite someone on a telephone conference"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1073",
        "question": "What does the phrasal verb 'to clamp down on' mean in regulatory governance?",
        "options": [
            "To take strict, punitive, or restrictive measures to stop an illegal activity",
            "To fasten woodworking joints with metal clamps",
            "To descend a ladder with heavy equipment"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1074",
        "question": "What does the phrasal verb 'to factor in' mean in strategic planning?",
        "options": [
            "To include, calculate, or account for something when making a decision or estimate",
            "To factor polynomial equations in algebra",
            "To hire manufacturing workers for a factory"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1075",
        "question": "What does the phrasal verb 'to hammer out' mean in negotiations (e.g., 'hammer out a compromise')?",
        "options": [
            "To negotiate, debate, or work persistently until an agreement or solution is reached",
            "To shape hot iron on a blacksmith's anvil",
            "To demolish drywall with a sledgehammer"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1076",
        "question": "What does the phrasal verb 'to iron out' mean regarding project details?",
        "options": [
            "To resolve small difficulties, complications, or discrepancies smoothly",
            "To remove wrinkles from laundry with heated steam",
            "To extract iron ore from an open-pit mine"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1077",
        "question": "What does the phrasal verb 'to phase out' mean in product lifecycles?",
        "options": [
            "To gradually withdraw, discontinue, or stop using something in planned stages over time",
            "To adjust the lunar cycle in astronomy",
            "To power down computer hardware immediately"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1078",
        "question": "What is the opposite of 'to phase out'?",
        "options": [
            "To phase in (to introduce something gradually in planned stages)",
            "To phase over",
            "To phase up"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1079",
        "question": "What does the phrasal verb 'to scale back' mean in corporate budgeting?",
        "options": [
            "To reduce the size, scope, budget, or extent of an initiative",
            "To climb down a mountain using climbing ropes",
            "To weigh fish at a harbor market"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1080",
        "question": "What does the phrasal verb 'to scale up' mean for a startup?",
        "options": [
            "To expand, increase production, or grow operations efficiently to meet rising market demand",
            "To measure chemical ingredients on a balance scale",
            "To ascend a ladder"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1081",
        "question": "What does the phrasal verb 'to single out' mean in performance appraisals?",
        "options": [
            "To choose or distinguish one person or thing from a group for special attention or praise",
            "To live unmarried without a partner",
            "To isolate a patient with an infectious disease"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1082",
        "question": "What does the phrasal verb 'to weed out' mean during applicant screening?",
        "options": [
            "To remove, eliminate, or discard unwanted, inferior, or unqualified candidates from a pool",
            "To pull invasive dandelion plants from a vegetable patch",
            "To smoke herbal substances outdoors"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1083",
        "question": "What does the phrasal verb 'to wind down' mean at the end of a busy week?",
        "options": [
            "To relax, de-stress, or gradually bring activities to a close",
            "To rotate a mechanical clock spring clockwise",
            "To blow high-velocity autumn winds across a field"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1084",
        "question": "What does the phrasal verb 'to wind up' mean in British English when someone says 'Are you winding me up?'?",
        "options": [
            "Are you teasing, provoking, or playing a practical joke on me?",
            "Are you tightening my wristwatch?",
            "Are you giving me a corporate promotion?"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1085",
        "question": "What does the phrasal verb 'to zero in on' mean in analytical research?",
        "options": [
            "To focus one's full attention, aim, or analysis precisely on a target or core problem",
            "To reduce a bank account balance to zero dollars",
            "To calculate freezing temperatures in Celsius"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1086",
        "question": "What does the phrasal verb 'to knuckle down' mean in preparation for final examinations?",
        "options": [
            "To apply oneself earnestly, seriously, and vigorously to hard work or study",
            "To rap one's knuckles on a wooden door",
            "To wear protective brass knuckles in defense"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1087",
        "question": "What does the phrasal verb 'to knuckle under' mean in power struggles?",
        "options": [
            "To surrender, submit, or yield to pressure or authority",
            "To store office furniture beneath a work bench",
            "To punch upwards from below"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1088",
        "question": "What does the phrasal verb 'to lay off' mean when an enterprise faces economic decline?",
        "options": [
            "To discharge or terminate workers, especially temporarily or due to lack of work/funds",
            "To rest on a sofa during an afternoon break",
            "To place books horizontally on a desk"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1089",
        "question": "What does the colloquial imperative 'Lay off!' mean when spoken sharply?",
        "options": [
            "Stop doing or saying that! Leave me alone!",
            "Go to sleep immediately!",
            "Sign the termination documents!"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1090",
        "question": "What does the phrasal verb 'to mull over' mean in decision-making?",
        "options": [
            "To ponder, reflect, or think carefully about something over a period of time",
            "To heat and spice red wine during winter celebrations",
            "To grind wheat into fine flour"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1091",
        "question": "What does the phrasal verb 'to level with someone' mean in difficult conversations?",
        "options": [
            "To be completely honest, frank, and candid with someone without deception",
            "To smooth an uneven patch of lawn with a rake",
            "To demolish a condemned building down to the foundation"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1092",
        "question": "What does the phrasal verb 'to gloss over' mean in formal presentations?",
        "options": [
            "To treat a problem or mistake superficially, minimizing its importance to avoid scrutiny",
            "To apply shiny enamel paint to woodwork",
            "To translate foreign words in an appendix"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1093",
        "question": "What does the phrasal verb 'to fork out' mean in informal consumer finance?",
        "options": [
            "To pay or spend an unpleasant, large, or unwilling amount of money",
            "To eat pasta using a metallic fork",
            "To divide a country road into two divergent pathways"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1094",
        "question": "What does the phrasal verb 'to fall through' mean for a planned commercial merger?",
        "options": [
            "To fail to happen, collapse, or not materialize successfully",
            "To drop through a weakened floorboard",
            "To pass an audit with flying colors"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1095",
        "question": "What does the phrasal verb 'to drag on' mean when describing a meeting?",
        "options": [
            "To continue for too long in a tedious, boring, and unnecessarily protracted manner",
            "To pull heavy baggage across an airport terminal",
            "To smoke tobacco pipes slowly"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1096",
        "question": "What does the phrasal verb 'to die down' mean in weather or public controversies?",
        "options": [
            "To gradually become less strong, loud, active, or intense",
            "To pass away from medical complications",
            "To descend a staircase slowly"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1097",
        "question": "What does the phrasal verb 'to churn out' mean in manufacturing and media production?",
        "options": [
            "To produce something routinely, mechanically, and in large quantities, often with low quality",
            "To make butter from milk in an antique churn",
            "To stir ocean waters with motorized propellers"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1098",
        "question": "What does the phrasal verb 'to chip in' mean when colleagues organize a farewell gift?",
        "options": [
            "To contribute money, help, or effort to a shared communal endeavor",
            "To break a small ceramic fragment from a coffee mug",
            "To hit golf balls onto a putting green"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1099",
        "question": "What does the phrasal verb 'to churn out' vs 'to churn' mean in SaaS subscriber metrics?",
        "options": [
            "'Customer churn' refers to the percentage of subscribers who cancel or fail to renew their service over a given period.",
            "'Churn' refers to hiring new sales agents.",
            "'Churn' refers to issuing corporate dividends."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1100",
        "question": "What does the phrasal verb 'to bail out' mean in corporate finance?",
        "options": [
            "To rescue a company or institution from imminent financial collapse, often with emergency government funds",
            "To parachute out of a malfunctioning airplane",
            "To scoop water out of a leaking rowboat"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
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
