import json
import os

ENGLISH_FILE = os.path.join(os.path.dirname(__file__), '..', 'questions', 'languages', 'english.json')

new_questions = [
    # en_0301 to en_0325: Inverted Conditionals & Tag Questions
    {
        "id": "en_0301",
        "question": "Which sentence correctly demonstrates an inverted conditional replacing 'If you should need assistance'?",
        "options": [
            "Should you need any assistance, please do not hesitate to contact our help desk.",
            "Would you need any assistance, please do not hesitate to contact our help desk.",
            "Did you need any assistance, please do not hesitate to contact our help desk."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0302",
        "question": "Which sentence correctly demonstrates an inverted second conditional replacing 'If I were in your position'?",
        "options": [
            "Were I in your position, I would decline the offer immediately.",
            "Was I in your position, I would decline the offer immediately.",
            "Be I in your position, I would decline the offer immediately."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar"
    },
    {
        "id": "en_0303",
        "question": "Which sentence correctly demonstrates an inverted third conditional replacing 'If they had informed us earlier'?",
        "options": [
            "Had they informed us earlier, we would have adjusted our travel itinerary.",
            "Have they informed us earlier, we would have adjusted our travel itinerary.",
            "Did they have informed us earlier, we would have adjusted our travel itinerary."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0304",
        "question": "What is the correct question tag for the statement: 'I am right about this conclusion, ___'?",
        "options": [
            "aren't I?",
            "am not I?",
            "isn't it?"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0305",
        "question": "What is the correct question tag for an imperative starting with 'Let's': 'Let's review the quarterly report, ___'?",
        "options": [
            "shall we?",
            "will you?",
            "don't we?"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0306",
        "question": "What is the correct question tag for an urgent negative imperative: 'Don't touch the live electrical wire, ___'?",
        "options": [
            "will you?",
            "shall you?",
            "do you?"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar"
    },
    {
        "id": "en_0307",
        "question": "What does the fixed subjunctive idiom 'Be that as it may' mean in discourse?",
        "options": [
            "Even if that is true; nevertheless or regardless",
            "Because that is totally false and unfounded",
            "According to official government pronouncements"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0308",
        "question": "What does the expression 'Suffice it to say' mean?",
        "options": [
            "It is enough to state briefly without giving further elaborate details",
            "We must explain every minute detail comprehensively",
            "The explanation provided is entirely inadequate"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0309",
        "question": "What does the idiom 'on cloud nine' describe?",
        "options": [
            "A state of extreme happiness, euphoria, or joy",
            "A dangerous flight through turbulent altitude",
            "Total confusion and inability to concentrate"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0310",
        "question": "What does the idiom 'to pull someone's leg' mean?",
        "options": [
            "To tease or deceive someone playfully as a practical joke",
            "To trip someone deliberately while walking",
            "To help someone overcome physical exhaustion"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0311",
        "question": "What is the meaning of the adjective 'pedantic'?",
        "options": [
            "Excessively concerned with minor details, formal rules, or displaying trivial academic learning",
            "Remarkably generous with personal wealth",
            "Lacking basic formal education and literacy"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0312",
        "question": "Which word represents the exact opposite of the 'zenith' (the highest point)?",
        "options": [
            "Nadir (the lowest point)",
            "Apex",
            "Pinnacle"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0313",
        "question": "What is the origin of the astronomical terms 'zenith' and 'nadir' in English?",
        "options": [
            "Borrowed from medieval Arabic astronomy (samt ar-ra's and nazir)",
            "Derived from ancient Gaelic weather charms",
            "Coined by Sir Isaac Newton in Cambridge"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0314",
        "question": "What does the phrasal verb 'to stand for' mean when referring to an acronym (e.g., 'What does NASA stand for?')?",
        "options": [
            "To represent or signify the full words of an abbreviation",
            "To advocate aggressively for a political party",
            "To endure physical upright posture for hours"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0315",
        "question": "What does the phrasal verb 'to stand for' mean in: 'I will not stand for such insolent behavior in my classroom'?",
        "options": [
            "To tolerate or accept patiently",
            "To applaud with enthusiasm",
            "To record in the official attendance ledger"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0316",
        "question": "Choose the sentence that correctly distinguishes between 'council' and 'counsel':",
        "options": [
            "The city council sought legal counsel before passing the new zoning ordinance.",
            "The city counsel sought legal council before passing the new zoning ordinance.",
            "The city council sought legal council before passing the new zoning ordinance."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors"
    },
    {
        "id": "en_0317",
        "question": "What does the expression 'to see eye to eye' mean?",
        "options": [
            "To agree fully and share identical views on a matter",
            "To engage in an intense optical staring contest",
            "To stand at identical physical heights"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0318",
        "question": "What is a 'palindrome' in English linguistics?",
        "options": [
            "A word, phrase, or sequence that reads the same backward as forward (e.g., 'racecar', 'level')",
            "A word composed entirely of alternating vowels",
            "A phrase whose letters can be rearranged to form a different name"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Linguistics & Word Formation"
    },
    {
        "id": "en_0319",
        "question": "Which of the following words is a palindrome?",
        "options": [
            "Madam",
            "Market",
            "Modern"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Linguistics & Word Formation"
    },
    {
        "id": "en_0320",
        "question": "Which famous palindrome sentence refers to Napoleon Bonaparte's exile to an island?",
        "options": [
            "'Able was I ere I saw Elba.'",
            "'A man, a plan, a canal, Panama.'",
            "'No lemon, no melon.'"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Linguistics & Word Formation"
    },
    {
        "id": "en_0321",
        "question": "What does the adjective 'visceral' mean in figurative speech?",
        "options": [
            "Relating to deep inward feelings and instinct rather than intellect or logic",
            "Excessively sweet and sugary to the taste",
            "Relating exclusively to visual geometric patterns"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0322",
        "question": "What does the idiom 'to burn the midnight oil' mean?",
        "options": [
            "To work or study late into the night",
            "To ignite an oil lamp carelessly",
            "To waste heating resources during winter"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0323",
        "question": "Which sentence correctly demonstrates the causative verb 'make' requiring a bare infinitive?",
        "options": [
            "The stern teacher made the students rewrite their essays from scratch.",
            "The stern teacher made the students to rewrite their essays from scratch.",
            "The stern teacher made the students rewriting their essays from scratch."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0324",
        "question": "What is the difference in structure between causative 'make' and causative 'force'?",
        "options": [
            "'Make' takes a bare infinitive (make him do it), while 'force' requires a to-infinitive (force him to do it).",
            "'Make' requires a gerund, while 'force' takes a past participle.",
            "Both take bare infinitives in all dialects of English."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0325",
        "question": "What does the phrasal verb 'to give in' mean?",
        "options": [
            "To cease fighting, arguing, or resisting; yield or surrender",
            "To donate personal possessions to a charity",
            "To register a trademark formally with the government"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },

    # en_0326 to en_0350: Confusable Words, Collocations & Style
    {
        "id": "en_0326",
        "question": "Choose the sentence that correctly distinguishes between 'capital' and 'capitol':",
        "options": [
            "The protesters gathered outside the state capitol building in the capital city.",
            "The protesters gathered outside the state capital building in the capitol city.",
            "The protesters gathered outside the state capitol building in the capitol city."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors"
    },
    {
        "id": "en_0327",
        "question": "What is the meaning of the adjective 'ephemeral' in scientific writing regarding desert blossoms?",
        "options": [
            "Short-lived; blooming briefly only after rare rainfall",
            "Growing continuously throughout the entire calendar year",
            "Immune to intense drought and ultraviolet radiation"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0328",
        "question": "What does the expression 'under the table' imply when referring to payments?",
        "options": [
            "Secret, unofficial, and often illegal or untaxed",
            "Hidden beneath heavy dining room furniture",
            "Discounted because of defective packaging"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0329",
        "question": "Select the correct spelling of the noun denoting 'a temporary cessation of hostilities':",
        "options": [
            "Armistice",
            "Armistis",
            "Armistyce"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0330",
        "question": "Which preposition correctly completes: 'He is proficient ___ three foreign languages'?",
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
        "id": "en_0331",
        "question": "What is the meaning of the noun 'sycophant'?",
        "options": [
            "A person who acts obsequiously toward someone important in order to gain advantage; a flatterer",
            "A musical composer of solemn symphonies",
            "A physician specializing in optical disorders"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0332",
        "question": "What does the idiom 'to bite off more than one can chew' warn against?",
        "options": [
            "Accepting commitments or responsibilities beyond one's capacity to fulfill",
            "Ordering oversized meals in fine dining establishments",
            "Chewing food carelessly and risking choking"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0333",
        "question": "Which sentence correctly demonstrates the use of 'prefer... to' rather than 'prefer... than'?",
        "options": [
            "I prefer drinking herbal tea to drinking black coffee in the evening.",
            "I prefer drinking herbal tea than drinking black coffee in the evening.",
            "I prefer drinking herbal tea over than drinking black coffee in the evening."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors"
    },
    {
        "id": "en_0334",
        "question": "What does the Greek prefix 'tele-' mean as in 'telephone', 'telescope', and 'television'?",
        "options": [
            "Far or distant",
            "Fast or rapid",
            "Small or microscopic"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Etymology & Roots"
    },
    {
        "id": "en_0335",
        "question": "What does the Greek root 'bio-' mean in words like 'biology' and 'biography'?",
        "options": [
            "Life",
            "Earth",
            "Light"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Etymology & Roots"
    },
    {
        "id": "en_0336",
        "question": "What is the meaning of the adjective 'loquacious'?",
        "options": [
            "Tending to talk a great deal; talkative",
            "Extremely stingy and reluctant to share resources",
            "Prone to sudden physical fainting spells"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0337",
        "question": "Which of the following is the correct spelling of the adjective meaning 'containing or using words that sound alike':",
        "options": [
            "Homophonous",
            "Homophonicous",
            "Homophonus"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0338",
        "question": "What does the idiom 'to steal a march on someone' mean?",
        "options": [
            "To gain an unexpected advantage over a rival by acting earlier or secretly",
            "To lead a military parade without authorization",
            "To rob a marching band of their musical gear"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0339",
        "question": "Which sentence correctly demonstrates the use of 'hardly' followed by an inversion when placed at the start?",
        "options": [
            "Hardly had the curtain risen when the audience burst into thunderous applause.",
            "Hardly the curtain had risen when the audience burst into thunderous applause.",
            "Hardly had the curtain risen than the audience burst into thunderous applause."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar"
    },
    {
        "id": "en_0340",
        "question": "What is the definition of the word 'obfuscate'?",
        "options": [
            "To render obscure, unclear, unintelligible, or bewilder deliberately",
            "To illuminate a dark room with lanterns",
            "To celebrate a religious festival with singing"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0341",
        "question": "What does the phrasal verb 'to show off' mean?",
        "options": [
            "To display one's abilities, possessions, or achievements boastfully to impress others",
            "To turn off electrical lights before sleeping",
            "To present a valid ticket at an entrance gate"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0342",
        "question": "What is an 'anagram' in word play?",
        "options": [
            "A word or phrase formed by rearranging the letters of a different word or phrase (e.g., 'cinema' from 'iceman')",
            "A word that rhymes with itself in another language",
            "A medical prescription written in Latin shorthand"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Linguistics & Word Formation"
    },
    {
        "id": "en_0343",
        "question": "Which word is an anagram of 'listen'?",
        "options": [
            "Silent",
            "Enlist",
            "Both 'Silent' and 'Enlist' are valid anagrams"
        ],
        "answer": 2,
        "difficulty": "medium",
        "category": "Linguistics & Word Formation"
    },
    {
        "id": "en_0344",
        "question": "What does the idiom 'to wash one's hands of something' mean?",
        "options": [
            "To refuse to have any further involvement in or responsibility for something",
            "To disinfect one's fingers with soap and hot water",
            "To complete an artistic watercolor painting"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0345",
        "question": "Which famous biblical figure originated the symbolic gesture of 'washing hands of guilt'?",
        "options": [
            "Pontius Pilate (at the trial of Jesus)",
            "King Solomon",
            "Judas Iscariot"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0346",
        "question": "What does the adjective 'parsimony' imply about spending habits?",
        "options": [
            "Extreme frugality, stinginess, or cheapness",
            "Extravagant luxury and thoughtless spending",
            "Balanced and generous financial sponsorship"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0347",
        "question": "Which word correctly completes: 'The government pledged to ___ the grievances of the protesting farmers'?",
        "options": [
            "redress",
            "undress",
            "regress"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0348",
        "question": "What does the phrasal verb 'to catch up with' mean?",
        "options": [
            "To reach the same standard or position as someone after falling behind",
            "To physically tackle a runner in football",
            "To abandon an ongoing marathon midway"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0349",
        "question": "Choose the correctly spelled noun denoting 'the quality of being lively, energetic, and full of life':",
        "options": [
            "Vivacity",
            "Vivacityhood",
            "Vivaciousnessness"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0350",
        "question": "What does the phrase 'to play devil's advocate' mean in a debate?",
        "options": [
            "To argue against an idea simply to test the strength of the opposing arguments",
            "To defend criminal practices in court for high legal fees",
            "To worship supernatural underworld deities"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },

    # en_0351 to en_0375: Historical Terms, Idioms & Prepositional Phrases
    {
        "id": "en_0351",
        "question": "Where did the phrase 'Devil's Advocate' (Advocatus Diaboli) originate historically?",
        "options": [
            "An official Roman Catholic Church position assigned to argue against a candidate's canonization",
            "The British House of Lords during witchcraft trials",
            "Ancient Roman court trials during the reign of Nero"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0352",
        "question": "What does the expression 'a penny for your thoughts' inquire?",
        "options": [
            "What someone is thinking about when they appear deep in thought or daydreaming",
            "How much money someone charges for consulting services",
            "Whether someone wants to invest in a financial venture"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0353",
        "question": "Which prepositional phrase means 'in spite of everything'?",
        "options": [
            "In the teeth of (or against all odds)",
            "Under the thumb of",
            "At the drop of"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0354",
        "question": "What does the adjective 'ubiquity' refer to?",
        "options": [
            "The state or capacity of being present everywhere at once",
            "The property of being fragile and easily broken",
            "The condition of being ancient and archaic"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0355",
        "question": "Select the correct sentence using 'would rather' followed by a past subjunctive for another person's actions:",
        "options": [
            "I would rather you didn't smoke in the living room.",
            "I would rather you don't smoke in the living room.",
            "I would rather you not to smoke in the living room."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar"
    },
    {
        "id": "en_0356",
        "question": "What is the meaning of the adjective 'epicurean'?",
        "options": [
            "Devoted to the pursuit of sensual pleasure, especially fine food and drink",
            "Living an impoverished and ascetic lifestyle in seclusion",
            "Strictly adhering to military drill and discipline"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0357",
        "question": "From which philosopher does the term 'epicurean' originate?",
        "options": [
            "Epicurus, the ancient Greek philosopher",
            "Epictetus, the Roman Stoic",
            "Empedocles of Agrigento"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0358",
        "question": "What does the idiom 'to hold water' mean when applied to an argument or theory?",
        "options": [
            "To prove sound, logical, reasonable, or valid when tested against facts",
            "To retain moisture in soil during agricultural dry spells",
            "To remain silent while an elder speaks"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0359",
        "question": "Which word is spelled correctly?",
        "options": [
            "Conscientious",
            "Consciencious",
            "Conscientous"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0360",
        "question": "What does 'conscientious' mean?",
        "options": [
            "Wishing to do what is right, especially to do one's work or duty thoroughly and carefully",
            "Conscious and awake after receiving anesthesia",
            "Completely lacking moral conscience or empathy"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0361",
        "question": "What does the phrasal verb 'to call on someone' mean in an academic context?",
        "options": [
            "To ask a student to answer a question or speak during class",
            "To telephone someone repeatedly after midnight",
            "To challenge someone to a formal duel"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0362",
        "question": "What does the Latin phrase 'mea culpa' mean in colloquial English conversation?",
        "options": [
            "An acknowledgment of one's own fault, error, or guilt; 'my bad'",
            "A doctor's diagnosis of a chronic illness",
            "A formal pardon issued by a royal monarch"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Loanwords & Terminology"
    },
    {
        "id": "en_0363",
        "question": "Which of the following is an example of an 'infinitive split by an adverb' (split infinitive)?",
        "options": [
            "To boldly go where no one has gone before.",
            "Boldly to go where no one has gone before.",
            "To go boldly where no one has gone before."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar"
    },
    {
        "id": "en_0364",
        "question": "What is the meaning of the adjective 'surreptitious'?",
        "options": [
            "Done, made, or acquired by stealth; clandestine and unauthorized",
            "Happening in plain sight during broad daylight",
            "Unusually loud and disruptive to public peace"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0365",
        "question": "What does the idiom 'to pull out all the stops' mean?",
        "options": [
            "To use all available resources, energy, or enthusiasm to achieve an objective",
            "To brake a train abruptly to avoid collision",
            "To cancel all scheduled bus stops along a route"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0366",
        "question": "What is the mechanical origin of the phrase 'pull out all the stops'?",
        "options": [
            "Pulling the stops on a church pipe organ to allow all pipes to sound at maximum volume",
            "Removing brake stops from Victorian horse carriages",
            "Opening all valves on a steam-powered locomotive"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0367",
        "question": "Choose the sentence that correctly employs the adjective 'flammable' vs 'inflammable':",
        "options": [
            "Both 'flammable' and 'inflammable' mean easily set on fire, though 'flammable' is preferred for safety labeling.",
            "'Flammable' means easily set on fire; 'inflammable' means fireproof.",
            "'Inflammable' means capable of burning underwater exclusively."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors"
    },
    {
        "id": "en_0368",
        "question": "What does the word 'nonflammable' mean?",
        "options": [
            "Not easily ignited or capable of catching fire; fire-resistant",
            "Extremely prone to explosion",
            "Able to burn without emitting visible smoke"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary"
    },
    {
        "id": "en_0369",
        "question": "Which phrasal verb means 'to tolerate or bear without complaining'?",
        "options": [
            "Put up with",
            "Put down to",
            "Put away with"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0370",
        "question": "What does the noun 'nadir' specifically mean in astronomy?",
        "options": [
            "The point on the celestial sphere directly beneath an observer, diametrically opposite the zenith",
            "The moment of solar eclipse totality",
            "The outer atmosphere of a luminous comet"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0371",
        "question": "What is the meaning of the idiom 'to throw someone under the bus'?",
        "options": [
            "To betray or sacrifice an associate or partner for personal or political self-preservation",
            "To push a pedestrian into moving traffic",
            "To purchase a public transit ticket on someone else's behalf"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0372",
        "question": "Which of the following is an example of an 'epigram'?",
        "options": [
            "A pithy, witty, and often paradoxical saying (e.g., 'I can resist everything except temptation' by Oscar Wilde)",
            "A lengthy funeral lamentation composed in free verse",
            "An official decree read by a royal herald in a town square"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literary Devices"
    },
    {
        "id": "en_0373",
        "question": "What is the difference between an 'epigram', an 'epigraph', and an 'epitaph'?",
        "options": [
            "An epigram is a witty saying; an epigraph is an introductory quotation; an epitaph is an inscription on a tombstone.",
            "An epitaph is an introductory quote; an epigram is on a tombstone; an epigraph is a witty saying.",
            "They are three spelling variants of the exact same linguistic term."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0374",
        "question": "What does the expression 'to grease the wheels' mean?",
        "options": [
            "To make things run smoothly, especially by facilitating bureaucratic or administrative action",
            "To lubricate automotive axles with petroleum jelly",
            "To ride a bicycle down a steep mountain pass"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0375",
        "question": "Select the correct spelling of the word meaning 'existing or occurring at the same time':",
        "options": [
            "Simultaneous",
            "Simultanous",
            "Semultaneous"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },

    # en_0376 to en_0400: Sophisticated Vocabulary, Literary Nuances & Grammar
    {
        "id": "en_0376",
        "question": "What is the meaning of the adjective 'ineffable'?",
        "options": [
            "Too great, profound, or beautiful to be expressed or described in words",
            "Extremely foolish, clumsy, and inept",
            "Capable of being easily repaired with simple tools"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0377",
        "question": "What is the Latin origin of 'ineffable'?",
        "options": [
            "In- (not) + Effabilis (speakable, from effari, to speak out)",
            "In- (in) + Faba (bean)",
            "In- (not) + Fallibilis (liable to err)"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Etymology & Roots"
    },
    {
        "id": "en_0378",
        "question": "What does the idiom 'to jump through hoops' mean?",
        "options": [
            "To go through an elaborate, tedious series of tests, procedures, or requirements to achieve a goal",
            "To perform acrobatic tricks in a travelling circus",
            "To play basketball in an amateur recreational league"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0379",
        "question": "Which sentence contains a correct use of the subjunctive with 'insist':",
        "options": [
            "The committee insisted that the CEO resign immediately.",
            "The committee insisted that the CEO resigns immediately.",
            "The committee insisted that the CEO has resigned immediately."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar"
    },
    {
        "id": "en_0380",
        "question": "What does the adjective 'dogmatic' mean?",
        "options": [
            "Inclined to lay down principles as incontrovertibly true, without consideration of evidence or opinions",
            "Affectionate and devoted like a faithful canine pet",
            "Prone to intense scientific skepticism and empirical inquiry"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0381",
        "question": "What does the phrasal verb 'to look out for' mean?",
        "options": [
            "To be vigilant and protect or take care of someone's well-being",
            "To stare out of an open window into the distance",
            "To search for an obscure term in an encyclopedia"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0382",
        "question": "Which of the following is an example of an 'antithesis' in speech?",
        "options": [
            "'That's one small step for a man, one giant leap for mankind.' (Neil Armstrong)",
            "'It was raining cats and dogs all afternoon.'",
            "'The clock on the wall struck twelve slowly.'"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literary Devices"
    },
    {
        "id": "en_0383",
        "question": "What is an 'antithesis' in rhetorical composition?",
        "options": [
            "A person or thing that is the direct opposite of someone or something else; juxtaposition of contrasting ideas in balanced phrases",
            "A thesis statement that fails to provide empirical proof",
            "A concluding paragraph that summarizes the main points"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literary Devices"
    },
    {
        "id": "en_0384",
        "question": "What does the expression 'to keep one's fingers crossed' symbolize?",
        "options": [
            "To hope earnestly for good luck, success, or a favorable outcome",
            "To promise solemnly to tell the absolute truth",
            "To signal a tactical military retreat quietly"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0385",
        "question": "Which word is an exact antonym of 'dogmatic'?",
        "options": [
            "Open-minded",
            "Doctrinaire",
            "Authoritative"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0386",
        "question": "Choose the correctly spelled noun meaning 'a state of profound physical or mental lethargy':",
        "options": [
            "Torpor",
            "Torpur",
            "Torpar"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0387",
        "question": "What does the adjective 'torpid' describe?",
        "options": [
            "Mentally or physically inactive; lethargic and sluggish",
            "Extremely boiling and hot like lava",
            "Possessing immense hydraulic power"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0388",
        "question": "What is the difference between 'torrid' and 'torpid'?",
        "options": [
            "'Torrid' means scorching hot or passionate; 'torpid' means inactive, sluggish, or dormant.",
            "'Torrid' means dormant; 'torpid' means scorching hot.",
            "They are archaic regional spellings of the same geological adjective."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors"
    },
    {
        "id": "en_0389",
        "question": "What does the idiom 'to smell a rat' mean?",
        "options": [
            "To suspect that something is wrong, dishonest, or treacherous",
            "To detect domestic rodent infestation in a cellar",
            "To clean veterinary laboratories thoroughly"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0390",
        "question": "Select the sentence with the correct use of 'such... that':",
        "options": [
            "It was such a breathtaking sunrise that everyone paused to admire it.",
            "It was so a breathtaking sunrise that everyone paused to admire it.",
            "It was such breathtaking sunrise that everyone paused to admire it."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0391",
        "question": "What is the meaning of the adjective 'pellucid'?",
        "options": [
            "Translucently clear; easily understood; limpid",
            "Covered in thick volcanic ash and soot",
            "Extremely acidic and caustic to metal surfaces"
        ],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulary"
    },
    {
        "id": "en_0392",
        "question": "What does the expression 'to have a bone to pick with someone' mean?",
        "options": [
            "To have an unsettled grievance, complaint, or dispute to discuss with them",
            "To share a culinary meal containing roasted chicken",
            "To work together on an archaeological fossil excavation"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0393",
        "question": "Which of the following describes an 'oxymoron' vs a 'paradox'?",
        "options": [
            "An oxymoron is a compact two-word contradictory phrase ('sweet sorrow'), while a paradox is an entire contradictory statement or situation.",
            "An oxymoron is always humorous, while a paradox is strictly tragic.",
            "An oxymoron is used in science, while a paradox is used in religious texts."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literary Devices"
    },
    {
        "id": "en_0394",
        "question": "What is the meaning of the adjective 'pusillanimous'?",
        "options": [
            "Showing a lack of courage or determination; timid; cowardly",
            "Exceptionally muscular and physically dominant",
            "Gifted in diplomatic negotiation and arbitration"
        ],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulary"
    },
    {
        "id": "en_0395",
        "question": "What are the Latin roots forming 'pusillanimous'?",
        "options": [
            "Pusillus (very small) + Animus (mind/courage)",
            "Pugna (fight) + Limus (mud)",
            "Purus (pure) + Lumen (light)"
        ],
        "answer": 0,
        "difficulty": "expert",
        "category": "Etymology & Roots"
    },
    {
        "id": "en_0396",
        "question": "What does the idiom 'to throw someone a curveball' mean?",
        "options": [
            "To surprise someone with something unexpected and difficult to handle",
            "To pitch a curving baseball pitch in professional sports",
            "To offer someone a geometric circular puzzle"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0397",
        "question": "Which sentence correctly demonstrates the correct placement of 'only' to avoid ambiguity: 'She only eats vegetarian dishes' vs 'She eats only vegetarian dishes'?",
        "options": [
            "'She eats only vegetarian dishes' clearly specifies that her diet is strictly restricted to vegetarian dishes.",
            "'She only eats vegetarian dishes' strictly means she does nothing else in life except eating.",
            "Both sentences are identical in semantic precision in all grammar handbooks."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Punctuation & Syntax"
    },
    {
        "id": "en_0398",
        "question": "What is the definition of the word 'vicarious'?",
        "options": [
            "Experienced in the imagination through the feelings or actions of another person",
            "Marked by vicious cruelty and merciless violence",
            "Relating to high-speed ecclesiastical transport"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0399",
        "question": "What does 'living vicariously through one's children' mean?",
        "options": [
            "Experiencing life, achievements, or thrills indirectly through the lives of one's children",
            "Depending financially on children for daily groceries",
            "Teaching children how to become independent adults"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0400",
        "question": "What does the Latin phrase 'caveat emptor' caution in commerce?",
        "options": [
            "'Let the buyer beware'—the buyer alone is responsible for checking the quality of goods before purchasing",
            "The seller must provide a full money-back warranty within thirty days",
            "Goods imported by sea are subject to maritime excise duties"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Loanwords & Terminology"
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
