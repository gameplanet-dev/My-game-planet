import json
import os

ENGLISH_FILE = os.path.join(os.path.dirname(__file__), '..', 'questions', 'languages', 'english.json')

questions_batch_01 = [
    # en_0001 to en_0025: Common Confusions, Grammar Fundamentals & Traps
    {
        "id": "en_0001",
        "question": "Which sentence uses 'affect' and 'effect' correctly?",
        "options": [
            "The new tax policy will affect prices, but its long-term effect is uncertain.",
            "The new tax policy will effect prices, but its long-term affect is uncertain.",
            "The new tax policy will affect prices, but its long-term affect is uncertain."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors"
    },
    {
        "id": "en_0002",
        "question": "Choose the correct sentence regarding subject-verb agreement with 'neither... nor':",
        "options": [
            "Neither the manager nor the employees were informed about the schedule change.",
            "Neither the manager nor the employees was informed about the schedule change.",
            "Neither the manager nor the employees has been informed about the schedule change."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0003",
        "question": "What is the correct third conditional form of: 'If you (study) harder, you (pass) the exam'?",
        "options": [
            "If you had studied harder, you would have passed the exam.",
            "If you would study harder, you had passed the exam.",
            "If you studied harder, you will have passed the exam."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0004",
        "question": "Which sentence correctly demonstrates the subjunctive mood in English?",
        "options": [
            "The doctor insisted that the patient drink plenty of fluids.",
            "The doctor insisted that the patient drinks plenty of fluids.",
            "The doctor insisted that the patient drank plenty of fluids."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar"
    },
    {
        "id": "en_0005",
        "question": "What does the idiom 'to bite the bullet' mean?",
        "options": [
            "To face a difficult or unpleasant situation with courage and resolve",
            "To make an impulsive decision without considering the consequences",
            "To speak aggressively during a heated argument"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0006",
        "question": "Select the sentence with the correct use of 'fewer' versus 'less':",
        "options": [
            "There are fewer calories in this dessert and less sugar overall.",
            "There are less calories in this dessert and fewer sugar overall.",
            "There are less calories in this dessert and less sugar overall."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors"
    },
    {
        "id": "en_0007",
        "question": "What is the meaning of the phrasal verb 'to call off'?",
        "options": [
            "To cancel an event or arrangement",
            "To postpone until a later date",
            "To summon someone loudly"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0008",
        "question": "Which of the following is the plural form of the singular noun 'criterion'?",
        "options": [
            "Criteria",
            "Criterions",
            "Criterias"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0009",
        "question": "What is the exact definition of the adjective 'ephemeral'?",
        "options": [
            "Lasting for a very short period of time; fleeting",
            "Existing everywhere at the same time",
            "Exceptionally large in scale or proportion"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0010",
        "question": "Which sentence contains a correctly positioned dangling modifier?",
        "options": [
            "Walking through the dense forest, Sarah spotted a rare owl.",
            "Walking through the dense forest, a rare owl was spotted by Sarah.",
            "Walking through the dense forest, the trees seemed endless to Sarah."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar"
    },
    {
        "id": "en_0011",
        "question": "What does the expression 'to burn the candle at both ends' signify?",
        "options": [
            "To exhaust oneself by working excessively hard early in the morning and late into the night",
            "To waste financial resources extravagantly",
            "To ignite a dispute between two close friends"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0012",
        "question": "Identify the word that is spelled correctly:",
        "options": [
            "Accommodate",
            "Acommodate",
            "Accomodate"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0013",
        "question": "What is the difference between 'principal' and 'principle'?",
        "options": [
            "'Principal' means head of a school or primary, while 'principle' is a fundamental truth or rule.",
            "'Principle' means head of a school, while 'principal' is an ethical standard.",
            "Both words are completely interchangeable in all contexts."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors"
    },
    {
        "id": "en_0014",
        "question": "Which verb form correctly completes the sentence: 'She looked forward to ___ her grandparents.'?",
        "options": [
            "visiting",
            "visit",
            "have visited"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0015",
        "question": "What does the phrasal verb 'put off' mean in the sentence: 'Don't put off until tomorrow what you can do today'?",
        "options": [
            "To delay or postpone",
            "To extinguish",
            "To dismiss completely"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0016",
        "question": "Which of the following sentences correctly uses an inverted sentence structure for emphasis?",
        "options": [
            "Rarely have I witnessed such remarkable courage in the face of adversity.",
            "Rarely I have witnessed such remarkable courage in the face of adversity.",
            "Rarely I witnessed such remarkable courage in the face of adversity."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar"
    },
    {
        "id": "en_0017",
        "question": "What is the closest synonym for 'ubiquitous'?",
        "options": [
            "Omnipresent",
            "Scarce",
            "Peculiar"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0018",
        "question": "What does the idiom 'to bark up the wrong tree' mean?",
        "options": [
            "To pursue a mistaken line of thought or course of action",
            "To make unnecessary noise during an argument",
            "To accuse an innocent person without evidence"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0019",
        "question": "Choose the sentence that correctly uses 'its' versus 'it's':",
        "options": [
            "The company revised its quarterly forecast because it's expecting slower growth.",
            "The company revised it's quarterly forecast because its expecting slower growth.",
            "The company revised it's quarterly forecast because it's expecting slower growth."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors"
    },
    {
        "id": "en_0020",
        "question": "Which word is an antonym of 'meticulous'?",
        "options": [
            "Careless",
            "Precise",
            "Thorough"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary"
    },
    {
        "id": "en_0021",
        "question": "What is the plural form of 'phenomenon'?",
        "options": [
            "Phenomena",
            "Phenomenons",
            "Phenomenas"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0022",
        "question": "Which modal verb expresses logical deduction or certainty about a past event: 'He ___ left his keys on the counter; they aren't in his bag'?",
        "options": [
            "must have",
            "should have",
            "might be"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0023",
        "question": "What does the idiom 'steal someone's thunder' mean?",
        "options": [
            "To take credit for someone else's ideas or preempt their anticipated praise",
            "To frighten someone with sudden loud noises",
            "To cause deliberate delay in a project"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0024",
        "question": "Identify the sentence that uses commas correctly with a non-defining relative clause:",
        "options": [
            "Mount Everest, which is located in the Himalayas, attracts mountaineers from across the globe.",
            "Mount Everest which is located in the Himalayas attracts mountaineers from across the globe.",
            "Mount Everest that is located in the Himalayas, attracts mountaineers from across the globe."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Punctuation & Syntax"
    },
    {
        "id": "en_0025",
        "question": "What is the meaning of the adjective 'pragmatic'?",
        "options": [
            "Dealing with matters sensibly and realistically based on practical considerations",
            "Driven by rigid theoretical doctrines and unyielding dogma",
            "Inclined toward emotional and nostalgic sentiments"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },

    # en_0026 to en_0050: Collocations, Advanced Grammar, Prefixes & Suffixes
    {
        "id": "en_0026",
        "question": "Which verb naturally collocates with the noun 'verdict' in judicial English?",
        "options": [
            "Deliver",
            "Commit",
            "Fabricate"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Collocations"
    },
    {
        "id": "en_0027",
        "question": "Select the correct sentence using 'scarcely... when':",
        "options": [
            "Scarcely had the speaker finished when the audience erupted into applause.",
            "Scarcely had the speaker finished than the audience erupted into applause.",
            "Scarcely did the speaker finished then the audience erupted into applause."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar"
    },
    {
        "id": "en_0028",
        "question": "What does the idiom 'the elephant in the room' refer to?",
        "options": [
            "An obvious, major problem that people deliberately avoid discussing",
            "A rare and magnificent display of wealth",
            "An awkward guest who arrives uninvited to an event"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0029",
        "question": "What is the correct meaning of the prefix 'bene-' as found in 'benefactor' and 'benevolent'?",
        "options": [
            "Good or well",
            "Against or opposing",
            "Beneath or inferior"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Etymology & Roots"
    },
    {
        "id": "en_0030",
        "question": "Which of the following words is a homophone for 'compliment'?",
        "options": [
            "Complement",
            "Compliant",
            "Competent"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0031",
        "question": "Choose the sentence that correctly uses 'whom':",
        "options": [
            "The candidate whom the board selected demonstrated exceptional leadership skills.",
            "The candidate whom gave the opening speech was very inspiring.",
            "Whom was knocking on the conference room door earlier this morning?"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar"
    },
    {
        "id": "en_0032",
        "question": "What is the meaning of the phrasal verb 'bring up' in the sentence: 'She brought up an interesting point during the meeting'?",
        "options": [
            "To mention or introduce a topic for discussion",
            "To raise and educate a child",
            "To vomit unexpectedly"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0033",
        "question": "What does 'serendipity' mean?",
        "options": [
            "The occurrence of finding valuable or agreeable things by chance",
            "A state of complete emotional numbness and despair",
            "Extreme speed and efficiency in accomplishing tasks"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0034",
        "question": "Select the correct past participle form of the irregular verb 'shrink':",
        "options": [
            "Shrunk",
            "Shrank",
            "Shrinked"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0035",
        "question": "What does the expression 'devil's advocate' describe?",
        "options": [
            "Someone who takes an opposing viewpoint for the sake of argument or debate",
            "A person who knowingly defends criminal behavior",
            "An untrustworthy adviser who gives misleading information"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0036",
        "question": "Which word is spelled correctly according to standard American English?",
        "options": [
            "Maintenance",
            "Maintainance",
            "Maintanence"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0037",
        "question": "In English grammar, what is an 'oxymoron'?",
        "options": [
            "A figure of speech in which contradictory terms appear in conjunction (e.g., 'deafening silence')",
            "An exaggerated statement not intended to be taken literally",
            "A mild expression substituted for one considered harsh or blunt"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literary Devices"
    },
    {
        "id": "en_0038",
        "question": "Which sentence correctly demonstrates a cleft sentence emphasizing the subject?",
        "options": [
            "It was Alexander Fleming who discovered penicillin in 1928.",
            "Penicillin was discovered in 1928 by Alexander Fleming.",
            "Alexander Fleming having discovered penicillin in 1928."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar"
    },
    {
        "id": "en_0039",
        "question": "What is the meaning of the adjective 'resilient'?",
        "options": [
            "Able to recoil or spring back into shape; recovering quickly from difficulties",
            "Prone to breaking easily under mild pressure",
            "Reluctant to adapt to new environmental changes"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary"
    },
    {
        "id": "en_0040",
        "question": "What does the idiom 'to jump on the bandwagon' mean?",
        "options": [
            "To join an activity or cause simply because it has become popular or successful",
            "To take public transportation without paying",
            "To physically leap onto a moving parade vehicle"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0041",
        "question": "What is the meaning of 'discreet' as opposed to 'discrete'?",
        "options": [
            "'Discreet' means cautious, careful, and unobtrusive; 'discrete' means separate and distinct.",
            "'Discrete' means cautious and tactful; 'discreet' means distinct and separate.",
            "Both words mean exactly the same thing and can be swapped freely."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors"
    },
    {
        "id": "en_0042",
        "question": "Identify the sentence that correctly uses the causative structure:",
        "options": [
            "Mark had his car repaired by an experienced mechanic.",
            "Mark made his car repaired by an experienced mechanic.",
            "Mark got his car repair by an experienced mechanic."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0043",
        "question": "What is the synonym of the word 'lucid'?",
        "options": [
            "Clear and easily understood",
            "Dark and gloomy",
            "Confusing and tangled"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary"
    },
    {
        "id": "en_0044",
        "question": "What does the phrase 'to throw in the towel' mean?",
        "options": [
            "To admit defeat and surrender",
            "To dry someone off vigorously",
            "To start cleaning an untidy room"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0045",
        "question": "Which of the following nouns takes an irregular plural formed by internal vowel change?",
        "options": [
            "Goose (geese)",
            "House (houses)",
            "Desk (desks)"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar"
    },
    {
        "id": "en_0046",
        "question": "Select the correct preposition to complete the sentence: 'He is completely absorbed ___ his scientific research.'",
        "options": [
            "in",
            "at",
            "with"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Prepositions"
    },
    {
        "id": "en_0047",
        "question": "What is a 'portmanteau' word in English linguistics?",
        "options": [
            "A blend of two words combining both their sounds and meanings (e.g., 'brunch' = breakfast + lunch)",
            "A word derived exclusively from Classical Sanskrit",
            "A word that has completely lost its original vowel sounds"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Linguistics & Word Formation"
    },
    {
        "id": "en_0048",
        "question": "Which of the following is an example of a portmanteau word?",
        "options": [
            "Smog (smoke + fog)",
            "Blackboard",
            "Underestimate"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Linguistics & Word Formation"
    },
    {
        "id": "en_0049",
        "question": "What does the Latin legal phrase 'pro bono' mean in English usage?",
        "options": [
            "Work undertaken voluntarily and without payment, especially legal aid for public good",
            "A formal declaration of bankruptcy",
            "An agreement that guarantees commercial profitability"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Loanwords & Terminology"
    },
    {
        "id": "en_0050",
        "question": "Which sentence is grammatically correct regarding the use of 'used to' versus 'be used to'?",
        "options": [
            "Living in London, he is used to carrying an umbrella every day.",
            "Living in London, he is used to carry an umbrella every day.",
            "Living in London, he used to carrying an umbrella every day."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },

    # en_0051 to en_0075: Nuanced Vocabulary, Punctuation & Rhetoric
    {
        "id": "en_0051",
        "question": "What is the precise definition of 'cacophony'?",
        "options": [
            "A harsh, discordant, and jarring mixture of sounds",
            "A harmonious and soothing musical melody",
            "A rhythmic repetition of identical consonants"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0052",
        "question": "Which punctuation mark is correctly used to join two closely related independent clauses without a coordinating conjunction?",
        "options": [
            "Semicolon (;)",
            "Comma (,)",
            "Hyphen (-)"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Punctuation & Syntax"
    },
    {
        "id": "en_0053",
        "question": "What does the expression 'bite off more than you can chew' signify?",
        "options": [
            "To take on a task that is too large or difficult to manage successfully",
            "To eat unhealthily during social gatherings",
            "To speak indiscreetly about confidential matters"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0054",
        "question": "Choose the sentence that correctly employs the subjunctive mood after 'suggest':",
        "options": [
            "I suggest that she take the earlier flight to avoid delays.",
            "I suggest that she takes the earlier flight to avoid delays.",
            "I suggest that she will take the earlier flight to avoid delays."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar"
    },
    {
        "id": "en_0055",
        "question": "What is the meaning of the adjective 'fastidious'?",
        "options": [
            "Very attentive to and concerned about accuracy and detail; hard to please",
            "Extremely quick at learning new mechanical skills",
            "Indifferent to hygiene and personal cleanliness"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0056",
        "question": "Which phrasal verb means 'to tolerate or endure patiently'?",
        "options": [
            "Put up with",
            "Look down on",
            "Run out of"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0057",
        "question": "Identify the word that contains a silent 'p':",
        "options": [
            "Psychology",
            "Panoply",
            "Perpetual"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0058",
        "question": "What is the term for a word that is pronounced the same as another word but differs in meaning and spelling?",
        "options": [
            "Homophone",
            "Acronym",
            "Antonym"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Linguistics & Word Formation"
    },
    {
        "id": "en_0059",
        "question": "What does the idiom 'to play it by ear' mean?",
        "options": [
            "To proceed spontaneously and improvise rather than following a rigid plan",
            "To listen carefully to someone's private conversation",
            "To learn a musical piece without reading sheet music"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0060",
        "question": "Which of the following words is the most suitable antonym for 'benevolent'?",
        "options": [
            "Malevolent",
            "Magnanimous",
            "Philanthropic"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0061",
        "question": "Choose the sentence that correctly distinguishes between 'lie' and 'lay':",
        "options": [
            "He decided to lie down for a nap after he laid his briefcase on the desk.",
            "He decided to lay down for a nap after he lied his briefcase on the desk.",
            "He decided to lie down for a nap after he lay his briefcase on the desk."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors"
    },
    {
        "id": "en_0062",
        "question": "What is an 'euphemism'?",
        "options": [
            "A mild or indirect word or expression substituted for one considered too harsh or unpleasant",
            "A sound effect produced by rhythmic clapping",
            "A statement that completely contradicts itself logically"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literary Devices"
    },
    {
        "id": "en_0063",
        "question": "Which sentence contains an example of a euphemism?",
        "options": [
            "The company announced it would be letting several employees go this quarter.",
            "The fire consumed the entire warehouse within thirty minutes.",
            "She sprinted across the finish line with breathtaking speed."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literary Devices"
    },
    {
        "id": "en_0064",
        "question": "What does the adjective 'garrulous' mean?",
        "options": [
            "Excessively talkative, especially on trivial matters",
            "Extremely silent, reserved, and uncommunicative",
            "Filled with intense and burning anger"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0065",
        "question": "What is the past tense of the verb 'cast' (as in casting a vote or net)?",
        "options": [
            "Cast",
            "Casted",
            "Cost"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0066",
        "question": "What does the idiom 'to leave no stone unturned' mean?",
        "options": [
            "To try every possible means to accomplish something or discover the truth",
            "To clear an agricultural plot of heavy rocks",
            "To destroy evidence systematically during an investigation"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0067",
        "question": "Select the sentence with the correct placement of the apostrophe for possessive plural:",
        "options": [
            "The teachers' lounge is located on the second floor.",
            "The teacher's lounge is used by all fifty teachers.",
            "The teachers's lounge was renovated last summer."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Punctuation & Syntax"
    },
    {
        "id": "en_0068",
        "question": "What is the meaning of the word 'quixotic'?",
        "options": [
            "Exceedingly idealistic, unrealistic, and impractical",
            "Extremely speedy and agile in physical movement",
            "Harshly critical and sarcastic in tone"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0069",
        "question": "From which literary character does the adjective 'quixotic' originate?",
        "options": [
            "Don Quixote by Miguel de Cervantes",
            "Doctor Faustus by Christopher Marlowe",
            "Gulliver by Jonathan Swift"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0070",
        "question": "Which of the following is an example of an 'alliteration'?",
        "options": [
            "Peter Piper picked a peck of pickled peppers.",
            "Life is like a box of chocolates.",
            "The wind whispered through the desolate pines."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literary Devices"
    },
    {
        "id": "en_0071",
        "question": "What does the phrasal verb 'break down' mean in: 'Negotiations between the two parties broke down'?",
        "options": [
            "To fail, collapse, or cease to function",
            "To divide a complex calculation into parts",
            "To weep uncontrollably in public"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0072",
        "question": "Choose the correct spelling of the word meaning 'essential or necessary':",
        "options": [
            "Indispensable",
            "Indispensible",
            "Indespensible"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0073",
        "question": "What is the grammatical term for a verb form ending in '-ing' that functions as a noun?",
        "options": [
            "Gerund",
            "Present participle",
            "Infinitive"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar"
    },
    {
        "id": "en_0074",
        "question": "In the sentence 'Swimming every morning keeps him healthy', what role does 'Swimming' play?",
        "options": [
            "A gerund acting as the subject of the sentence",
            "A participle acting as an adjective modifying 'morning'",
            "A finite main verb in the continuous aspect"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar"
    },
    {
        "id": "en_0075",
        "question": "What does the idiom 'to beat around the bush' mean?",
        "options": [
            "To discuss a topic without arriving at the point, often to avoid talking about something difficult",
            "To search vigorously for lost property in a garden",
            "To strike foliage in order to startle birds"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },

    # en_0076 to en_0100: Etymology, Advanced Grammar, Literary Elements
    {
        "id": "en_0076",
        "question": "What is the meaning of the Latin root 'chron' as seen in 'chronological' and 'synchronize'?",
        "options": [
            "Time",
            "Color",
            "Sound"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Etymology & Roots"
    },
    {
        "id": "en_0077",
        "question": "Which sentence correctly demonstrates the use of a mixed conditional?",
        "options": [
            "If I had won the lottery yesterday, I would be rich today.",
            "If I won the lottery yesterday, I will be rich today.",
            "If I had won the lottery yesterday, I was rich today."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar"
    },
    {
        "id": "en_0078",
        "question": "What is the meaning of 'obsequious'?",
        "options": [
            "Obedient or attentive to an excessive or servile degree; fawning",
            "Rebellious and defiant against established authority",
            "Quiet and introspective about personal weaknesses"
        ],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulary"
    },
    {
        "id": "en_0079",
        "question": "Which word is an antonym of 'ephemeral'?",
        "options": [
            "Permanent",
            "Transient",
            "Transitory"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0080",
        "question": "What does the expression 'to cost an arm and a leg' mean?",
        "options": [
            "To be extremely expensive",
            "To cause severe physical bodily injury",
            "To demand great physical sacrifice in battle"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0081",
        "question": "Select the sentence with the correct use of 'who' versus 'whom':",
        "options": [
            "Who do you think will win the championship this year?",
            "Whom do you think will win the championship this year?",
            "Whom is going to lead the project team?"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0082",
        "question": "What is the difference between 'emigrate' and 'immigrate'?",
        "options": [
            "'Emigrate' means to leave one's country, while 'immigrate' means to come and settle in a new country.",
            "'Immigrate' means to leave one's country, while 'emigrate' means to settle in a new country.",
            "Both words are synonyms referring solely to internal migration."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors"
    },
    {
        "id": "en_0083",
        "question": "What is the meaning of the adjective 'surreptitious'?",
        "options": [
            "Kept secret, especially because it would not be approved of; clandestine",
            "Open, honest, and remarkably transparent",
            "Extremely graceful in dancing and movement"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0084",
        "question": "What does the phrasal verb 'to run into someone' mean in everyday conversation?",
        "options": [
            "To meet someone unexpectedly by chance",
            "To physically collide with someone at high speed",
            "To chase someone down an alley"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0085",
        "question": "Which of the following words contains a silent 'b'?",
        "options": [
            "Doubt",
            "Combine",
            "Robust"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0086",
        "question": "What is the meaning of 'hyperbole' in rhetoric and literature?",
        "options": [
            "An intentional and extreme exaggeration used for emphasis or humor",
            "A geometric curve with two separate branches",
            "An understated comparison between two dissimilar concepts"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literary Devices"
    },
    {
        "id": "en_0087",
        "question": "Which sentence contains an example of hyperbole?",
        "options": [
            "I've told you a million times not to leave the door unlocked!",
            "The train arrived exactly at six o'clock as scheduled.",
            "Water boils at one hundred degrees Celsius."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literary Devices"
    },
    {
        "id": "en_0088",
        "question": "What is the term for a story, poem, or picture that can be interpreted to reveal a hidden meaning, typically moral or political?",
        "options": [
            "Allegory",
            "Elegy",
            "Sonnet"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literary Devices"
    },
    {
        "id": "en_0089",
        "question": "George Orwell's novel 'Animal Farm' is a famous example of which literary genre?",
        "options": [
            "Political allegory",
            "Historical textbook",
            "Romantic tragedy"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0090",
        "question": "Which of the following is the correct definition of 'chicanery'?",
        "options": [
            "The use of trickery or deception to achieve a political, financial, or legal purpose",
            "Courageous loyalty in defending an ally",
            "A state of profound intellectual confusion"
        ],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulary"
    },
    {
        "id": "en_0091",
        "question": "Identify the sentence that correctly uses the future perfect tense:",
        "options": [
            "By this time next year, she will have completed her master's degree.",
            "By this time next year, she will complete her master's degree.",
            "By this time next year, she is completing her master's degree."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0092",
        "question": "What does the idiom 'to spill the beans' mean?",
        "options": [
            "To reveal a secret prematurely or accidentally",
            "To drop grocery bags on the floor",
            "To cook a traditional stew"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0093",
        "question": "Which word is spelled correctly?",
        "options": [
            "Liaison",
            "Liason",
            "Liaisun"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0094",
        "question": "What is the meaning of the adjective 'anachronistic'?",
        "options": [
            "Belonging or appropriate to a period other than that in which it exists, especially conspicuously old-fashioned",
            "Characterized by complete lack of symmetry",
            "Highly capable of producing desired results"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0095",
        "question": "What is a 'spoonerism' in the English language?",
        "options": [
            "A verbal error in which a speaker transposes the initial sounds or letters of two or more words (e.g., 'belly jeans' instead of 'jelly beans')",
            "A musical rhyme performed with silver utensils",
            "A poetic stanza consisting of four rhyming couplets"
        ],
        "answer": 0,
        "difficulty": "expert",
        "category": "Linguistics & Word Formation"
    },
    {
        "id": "en_0096",
        "question": "Choose the sentence that correctly employs an elliptical construction:",
        "options": [
            "Jessica ordered salmon; David, steak.",
            "Jessica ordered salmon; David ordered steak too as well.",
            "Jessica ordered salmon and also David he had steak."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Punctuation & Syntax"
    },
    {
        "id": "en_0097",
        "question": "What is the meaning of the Latin abbreviation 'e.g.' (exempli gratia)?",
        "options": [
            "For example",
            "That is to say (in other words)",
            "And other things"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors"
    },
    {
        "id": "en_0098",
        "question": "What is the meaning of the Latin abbreviation 'i.e.' (id est)?",
        "options": [
            "That is / in other words",
            "For example",
            "Note well"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors"
    },
    {
        "id": "en_0099",
        "question": "What does the idiom 'to burn bridges' mean?",
        "options": [
            "To destroy relationships or pathways so that it is impossible to return or retreat",
            "To engage in military demolition during a retreat",
            "To build an infrastructure project over deep waters"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0100",
        "question": "What is the grammatical term for an author's distinct style, attitude, and moral stance reflected in their writing?",
        "options": [
            "Tone and Voice",
            "Meter and Foot",
            "Syntax and Declension"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literary Devices"
    }
]

def main():
    print(f"Total new questions in Batch 01: {len(questions_batch_01)}")
    
    # Validate questions
    seen_ids = set()
    for q in questions_batch_01:
        assert q['id'] not in seen_ids, f"Duplicate ID: {q['id']}"
        seen_ids.add(q['id'])
        assert len(q['options']) == 3, f"Question {q['id']} must have exactly 3 options"
        assert 0 <= q['answer'] <= 2, f"Question {q['id']} answer out of bounds"
        assert 'Case #' not in q['question']
        
    with open(ENGLISH_FILE, 'w', encoding='utf-8') as f:
        json.dump(questions_batch_01, f, ensure_ascii=False, indent=2)
        
    print(f"Successfully initialized {ENGLISH_FILE} with {len(questions_batch_01)} genuine English questions!")

if __name__ == '__main__':
    main()
