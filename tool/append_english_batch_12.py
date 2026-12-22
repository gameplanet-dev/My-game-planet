import json
import os

ENGLISH_FILE = os.path.join(os.path.dirname(__file__), '..', 'questions', 'languages', 'english.json')

new_questions = [
    # en_1101 to en_1135: Grammar & Syntax (35 questions)
    {
        "id": "en_1101",
        "question": "Which sentence correctly demonstrates the use of a correlative conjunction pair with parallel structure?",
        "options": [
            "She decided neither to accept the promotion nor to resign from the firm.",
            "She decided neither to accept the promotion nor resigning from the firm.",
            "She decided neither accept the promotion nor to resign from the firm."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1102",
        "question": "Identify the sentence that correctly employs the subjunctive mood after 'stipulate':",
        "options": [
            "The contract stipulates that payment be rendered within thirty calendar days.",
            "The contract stipulates that payment is rendered within thirty calendar days.",
            "The contract stipulates that payment was rendered within thirty calendar days."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1103",
        "question": "What is the grammatical term for a noun clause functioning as the subject: 'That he succeeded astonished everyone'?",
        "options": [
            "A content clause (declarative that-clause acting as subject)",
            "An adverbial clause of concession",
            "A reduced non-defining relative clause"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1104",
        "question": "Which sentence correctly demonstrates the use of the past perfect continuous tense?",
        "options": [
            "They had been negotiating for six hours before an agreement was finally reached.",
            "They were negotiating for six hours before an agreement has been reached.",
            "They have been negotiating for six hours before an agreement reached."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1105",
        "question": "Select the sentence with the correct preposition: 'She was oblivious ___ the rumors spreading through the office.'",
        "options": [
            "to (or of)",
            "with",
            "at"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1106",
        "question": "Which sentence demonstrates correct subject-verb agreement with a collective noun viewed as a single unit?",
        "options": [
            "The committee has reached its unanimous decision on the budget.",
            "The committee have reached its unanimous decision on the budget.",
            "The committee are reaching its unanimous decision on the budget."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1107",
        "question": "In British English, how is a collective noun often treated when emphasizing individual members acting separately?",
        "options": [
            "As plural (e.g., 'The team are putting on their jerseys')",
            "As strictly feminine singular",
            "As neuter plural only"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1108",
        "question": "Choose the sentence that correctly employs inversion after 'Only after':",
        "options": [
            "Only after reviewing the audit logs did the security team realize the extent of the breach.",
            "Only after reviewing the audit logs the security team realized the extent of the breach.",
            "Only after reviewing the audit logs the security team did realize the breach."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1109",
        "question": "Which sentence correctly uses an adverbial participle clause of time?",
        "options": [
            "Having completed the financial review, the auditor submitted her findings to the board.",
            "Having completing the financial review, the findings were submitted.",
            "Having complete the review, the auditor she submitted findings."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1110",
        "question": "What is the difference between an 'attributive' adjective and a 'predicative' adjective?",
        "options": [
            "Attributive adjectives stand directly before the noun they modify (the 'red' car); predicative adjectives follow a linking verb (the car is 'red').",
            "Attributive adjectives describe sizes; predicative adjectives describe colors.",
            "They are archaic terms with no syntactical relevance today."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1111",
        "question": "Which of the following adjectives can ONLY be used predicatively (never directly before a noun)?",
        "options": [
            "Alive (e.g., 'The fish is alive', not 'an alive fish')",
            "Blue",
            "Enormous"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1112",
        "question": "Which of the following adjectives is also strictly predicative?",
        "options": [
            "Asleep (e.g., 'The child is asleep', not 'an asleep child')",
            "Clever",
            "Happy"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1113",
        "question": "Select the sentence with correct parallel structure in a bulleted list:",
        "options": [
            "Responsibilities include: auditing financial accounts, drafting annual reports, and coordinating external audits.",
            "Responsibilities include: auditing accounts, to draft reports, and coordination of audits.",
            "Responsibilities include: audit accounts, drafting reports, and you must coordinate audits."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1114",
        "question": "What is a 'tautology' in sentence construction?",
        "options": [
            "The redundant, needless repetition of the same idea in different words (e.g., 'free gift', 'ATM machine', 'advance warning')",
            "A sentence that contains no punctuation marks",
            "A compound adjective formed without hyphens"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1115",
        "question": "Which of the following phrases contains a tautology?",
        "options": [
            "Revert back (since 'revert' already means to go back)",
            "Fast train",
            "Heavy rain"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1116",
        "question": "Which sentence correctly demonstrates the use of 'lest' in formal legal English?",
        "options": [
            "The clauses were drafted with utmost precision lest any ambiguity arise.",
            "The clauses were drafted with utmost precision lest any ambiguity will arise.",
            "The clauses were drafted with utmost precision lest any ambiguity arose."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1117",
        "question": "What is the grammatical term for the omission of one or more words from a clause that are readily understood in context (e.g., 'Some went by train, others [went] by bus')?",
        "options": [
            "Ellipsis",
            "Anaphora",
            "Epigram"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1118",
        "question": "Choose the sentence that correctly employs the subjunctive after 'demand':",
        "options": [
            "The shareholders demanded that the chief executive explain the revenue discrepancy.",
            "The shareholders demanded that the chief executive explains the revenue discrepancy.",
            "The shareholders demanded that the chief executive has explained the discrepancy."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1119",
        "question": "What is the correct punctuation to join two independent clauses separated by a conjunctive adverb (e.g., 'however', 'moreover')?",
        "options": [
            "Semicolon before, comma after (; however, )",
            "Comma before, comma after (, however, )",
            "Colon before, period after (: however. )"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1120",
        "question": "Which sentence demonstrates the correct punctuation with 'nevertheless'?",
        "options": [
            "The market was highly volatile; nevertheless, the startup achieved profitability.",
            "The market was highly volatile, nevertheless, the startup achieved profitability.",
            "The market was highly volatile nevertheless; the startup achieved profitability."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1121",
        "question": "What is a 'comma splice' in English syntax?",
        "options": [
            "The grammatical error of joining two independent clauses with only a comma and no coordinating conjunction",
            "Using a comma before the word 'because'",
            "Placing an Oxford comma at the end of a sentence"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1122",
        "question": "Which of the following illustrates a 'comma splice' error?",
        "options": [
            "The deadline was extended, we still struggled to finish the project.",
            "Although the deadline was extended, we still struggled to finish the project.",
            "The deadline was extended; however, we still struggled to finish the project."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1123",
        "question": "Which relative pronoun should be used for a defining relative clause referring to an inanimate object in formal American English?",
        "options": [
            "That",
            "Who",
            "Whom"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1124",
        "question": "In formal English, which relative pronoun is reserved for non-defining clauses (set off by commas) modifying objects?",
        "options": [
            "Which (e.g., 'The proposal, which was drafted in July, passed unanimously')",
            "That",
            "Whose"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1125",
        "question": "What is the difference between 'few' and 'a few'?",
        "options": [
            "'Few' has a negative, scarce connotation ('almost none'); 'a few' has a positive connotation ('some; a small number').",
            "'A few' means none at all; 'few' means thousands.",
            "There is zero semantic difference in modern grammar."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1126",
        "question": "What is the difference between 'little' and 'a little' with uncountable nouns?",
        "options": [
            "'Little' means hardly any / almost none (negative); 'a little' means some / a modest amount (positive).",
            "'Little' means a great quantity; 'a little' means completely empty.",
            "Both are exact synonyms."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1127",
        "question": "Which sentence conveys that there is still hope?",
        "options": [
            "We still have a little time left before the presentation starts.",
            "We have little time left before the presentation starts.",
            "Time is little left."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1128",
        "question": "What is the function of a 'cleft sentence' starting with 'It' (it-cleft)?",
        "options": [
            "To place heavy informational focus on a specific element of the sentence (e.g., 'It was Sarah who finalized the deal')",
            "To ask an indirect rhetorical question",
            "To omit the main predicate verb"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1129",
        "question": "Transform 'David discovered the server breach yesterday' into an it-cleft emphasizing the time:",
        "options": [
            "It was yesterday that David discovered the server breach.",
            "It was David who discovered the breach yesterday.",
            "It was the server breach that David discovered yesterday."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1130",
        "question": "Transform 'David discovered the server breach yesterday' into an it-cleft emphasizing the person:",
        "options": [
            "It was David who discovered the server breach yesterday.",
            "It was yesterday that David discovered the breach.",
            "It was the server breach that David discovered."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1131",
        "question": "Which sentence correctly demonstrates the use of 'hardly' followed by inversion?",
        "options": [
            "Hardly had the meeting begun when the fire alarm sounded.",
            "Hardly the meeting had begun when the fire alarm sounded.",
            "Hardly had the meeting begun than the fire alarm sounded."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1132",
        "question": "What is the correct correlative conjunction that pairs with 'hardly'?",
        "options": [
            "When (or before)",
            "Than",
            "Then"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1133",
        "question": "What is the correct correlative conjunction that pairs with 'no sooner'?",
        "options": [
            "Than",
            "When",
            "Then"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1134",
        "question": "Which sentence correctly demonstrates the usage of 'no sooner... than'?",
        "options": [
            "No sooner had she submitted the application than she received an invitation to interview.",
            "No sooner had she submitted the application when she received an invitation.",
            "No sooner she submitted the application than she received an invitation."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1135",
        "question": "Which modal auxiliary correctly completes: 'You ___ brought an umbrella; look, it's pouring rain now!'?",
        "options": [
            "ought to have",
            "must have",
            "would be"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },

    # en_1136 to en_1170: Common Errors & Confusables (35 questions)
    {
        "id": "en_1136",
        "question": "What is the difference between 'appraise' and 'apprise'?",
        "options": [
            "'Appraise' means to assess the value or quality of something; 'apprise' means to inform or notify someone.",
            "'Apprise' means to calculate financial value; 'appraise' means to tell news.",
            "Both verbs are exact legal synonyms for confiscating assets."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1137",
        "question": "Which sentence correctly uses 'apprise'?",
        "options": [
            "Please keep me apprised of any developments regarding the acquisition negotiations.",
            "The real estate agent came by to apprise our home's market value.",
            "An expert was hired to apprise the authenticity of the ancient oil painting."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1138",
        "question": "What is the difference between 'assure', 'ensure', and 'insure'?",
        "options": [
            "'Assure' is to remove someone's doubts verbally; 'ensure' is to guarantee an event happens; 'insure' is to protect financially against risk with an insurance policy.",
            "'Insure' is to tell someone not to worry; 'assure' is to buy an insurance policy.",
            "All three words are regional spelling variants with identical definitions."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1139",
        "question": "Which sentence correctly uses 'assure'?",
        "options": [
            "I assure you that our engineering team is addressing the system bug right now.",
            "Please assure that all doors are locked before leaving the building.",
            "We need to assure our corporate vehicles against collision damage."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1140",
        "question": "Which sentence correctly uses 'ensure'?",
        "options": [
            "Please take all necessary precautions to ensure that customer data remains encrypted.",
            "I ensure you that the package will arrive tomorrow.",
            "You should ensure your jewelry against theft."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1141",
        "question": "What is the difference between 'amoral' and 'immoral'?",
        "options": [
            "'Amoral' means lacking a moral sense or unconcerned with morality; 'immoral' means deliberately violating established moral principles.",
            "'Immoral' means unconcerned with right and wrong; 'amoral' means committing evil acts.",
            "There is no distinction in ethical philosophy."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1142",
        "question": "Infants and artificial intelligence models are often described in philosophy as being:",
        "options": [
            "Amoral (having no conscious framework of moral right and wrong)",
            "Immoral (actively committing evil deeds)",
            "Moralizing"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1143",
        "question": "What is the difference between 'censor' and 'censure'?",
        "options": [
            "'Censor' means to suppress or redact objectionable speech or media; 'censure' means to express formal, severe disapproval or condemnation.",
            "'Censure' means to black out sensitive text; 'censor' means to give an official prize.",
            "Both words are exact synonyms for electronic detectors."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1144",
        "question": "What is the difference between 'defuse' and 'diffuse'?",
        "options": [
            "'Defuse' means to remove a fuse or de-escalate tension; 'diffuse' means to spread out over a wide area or wordy.",
            "'Diffuse' means to disable an explosive; 'defuse' means to scatter light.",
            "They are homophones with identical etymology."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1145",
        "question": "Which sentence correctly uses 'defuse'?",
        "options": [
            "The skilled mediator managed to defuse the angry confrontation before violence erupted.",
            "The lamp had a soft shade designed to defuse harsh light throughout the living room.",
            "His presentation was overly defuse and lacked a concise focus."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1146",
        "question": "What is the difference between 'empathy' and 'sympathy'?",
        "options": [
            "'Empathy' is the ability to understand and share the feelings of another ('feeling with'); 'sympathy' is feelings of pity and sorrow for someone else's misfortune ('feeling for').",
            "'Sympathy' involves stepping into someone's shoes; 'empathy' is writing a condolence card.",
            "They are interchangeable terms with no psychological distinction."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1147",
        "question": "What is the difference between 'enviable' and 'envious'?",
        "options": [
            "'Enviable' describes a quality or situation that arouses envy in others (desirable); 'envious' describes a person feeling jealousy or envy.",
            "'Envious' describes a great situation; 'enviable' describes a jealous person.",
            "Both adjectives describe individuals harboring malicious thoughts."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1148",
        "question": "Which sentence correctly uses 'enviable'?",
        "options": [
            "She achieved an enviable reputation as one of the most gifted trial attorneys in the country.",
            "He felt enviable of his brother's new sports car.",
            "The envious candidate won the election by a landslide."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1149",
        "question": "What is the difference between 'foreword' and 'forward'?",
        "options": [
            "'Foreword' is an introductory section in a book; 'forward' is a direction toward the front or onward.",
            "'Forward' is an introductory essay; 'foreword' is a direction.",
            "Both words are homophones spelled identically in British English."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1150",
        "question": "Which sentence correctly uses 'foreword'?",
        "options": [
            "The Nobel laureate was invited to write the foreword to the new physics textbook.",
            "The corporate committee voted to move foreword with the proposed merger.",
            "She stepped foreword to receive her academic diploma."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1151",
        "question": "What is the difference between 'gild' and 'guild'?",
        "options": [
            "'Gild' means to cover thinly with gold; 'guild' is an association of craftsmen or merchants.",
            "'Guild' means to paint gold; 'gild' is a medieval trade association.",
            "They are homographs with zero grammatical divergence."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1152",
        "question": "What is the meaning of the idiom 'to gild the lily'?",
        "options": [
            "To add unnecessary ornamentation or embellishment to something that is already completely beautiful or satisfactory",
            "To join an elite gardening association",
            "To grow golden flowers in a greenhouse"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1153",
        "question": "What is the difference between 'imply' and 'infer'?",
        "options": [
            "The speaker/writer 'implies' (hints or suggests without stating directly); the listener/reader 'infers' (deduces or concludes from evidence).",
            "The listener implies; the speaker infers.",
            "They are identical synonyms that can be swapped freely in all contexts."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1154",
        "question": "Which sentence correctly uses 'imply'?",
        "options": [
            "Are you implying that our team was responsible for the budget shortfall?",
            "From your demeanor, I can imply that you are unhappy with the decision.",
            "The jury implied from the fingerprints that the defendant was guilty."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1155",
        "question": "Which sentence correctly uses 'infer'?",
        "options": [
            "From the comprehensive financial data, we can infer that consumer demand is shifting toward renewables.",
            "Her statement seemed to infer that layoffs were on the horizon.",
            "The executive inferred a hidden threat in her opening speech."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1156",
        "question": "What is the difference between 'its' and 'it's'?",
        "options": [
            "'Its' is the possessive pronoun of 'it' (belonging to it); 'it's' is a contraction of 'it is' or 'it has'.",
            "'It's' is possessive; 'its' is a contraction.",
            "There is no difference; the apostrophe is optional in formal writing."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1157",
        "question": "Choose the sentence that correctly uses both 'its' and 'it's':",
        "options": [
            "It's evident that the software company has revised its annual revenue target.",
            "Its evident that the software company has revised it's annual revenue target.",
            "It's evident that the software company has revised it's annual revenue target."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1158",
        "question": "What is the difference between 'lay' and 'lie' in the present tense?",
        "options": [
            "'Lay' is transitive and requires a direct object (to put/place something down); 'lie' is intransitive and takes no direct object (to recline).",
            "'Lie' requires a direct object; 'lay' never takes an object.",
            "Both verbs take direct objects in standard American English."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1159",
        "question": "Which sentence is grammatically correct?",
        "options": [
            "I need to lie down for half an hour before the evening reception begins.",
            "I need to lay down for half an hour before the evening reception begins.",
            "I need to laid down for half an hour before the reception."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1160",
        "question": "What is the past tense of the intransitive verb 'lie' (to recline)?",
        "options": [
            "Lay (e.g., 'Yesterday, he lay on the couch all afternoon')",
            "Laid",
            "Lied"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1161",
        "question": "What is the past tense of the transitive verb 'lay' (to put down)?",
        "options": [
            "Laid (e.g., 'She laid the documents on the desk')",
            "Lay",
            "Lain"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1162",
        "question": "What is the past participle of 'lie' (to recline)?",
        "options": [
            "Lain (e.g., 'He has lain in bed for three days with fever')",
            "Laid",
            "Lay"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1163",
        "question": "What is the difference between 'passed' and 'past'?",
        "options": [
            "'Passed' is the past tense of the verb 'pass'; 'past' functions as a noun, adjective, adverb, or preposition referring to bygone time or distance.",
            "'Past' is the past tense verb; 'passed' is a preposition.",
            "They are spelling variants of the exact same grammatical word."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1164",
        "question": "Which sentence correctly uses both 'passed' and 'past'?",
        "options": [
            "The express train passed right past our platform without slowing down.",
            "The express train past right passed our platform without slowing down.",
            "The express train past right past our platform without slowing down."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1165",
        "question": "What is the difference between 'pore' and 'pour'?",
        "options": [
            "'To pore over' means to examine or study something with close attention; 'to pour' means to cause a liquid to flow.",
            "'To pour over' means to read books; 'to pore' means to empty a pitcher.",
            "Both verbs refer to fluid dynamics in physics."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1166",
        "question": "Which sentence correctly uses 'pore'?",
        "options": [
            "The research scholar spent the entire afternoon poring over medieval Latin manuscripts in the archives.",
            "The research scholar spent the afternoon pouring over medieval Latin manuscripts.",
            "He poured over the contracts until his eyes were tired."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1167",
        "question": "What is the difference between 'reign' and 'rein'?",
        "options": [
            "'Reign' refers to the rule or sovereignty of a monarch; 'rein' is the strap used to guide a horse, or the power to restrain/direct.",
            "'Rein' is royal rule; 'reign' is an equestrian harness.",
            "Both words are homophones with zero distinction in metaphorical idioms."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1168",
        "question": "Which phrase correctly spells the idiom meaning 'to grant complete freedom of action'?",
        "options": [
            "Free rein",
            "Free reign",
            "Free rain"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1169",
        "question": "What is the origin of the expression 'give free rein'?",
        "options": [
            "Horseback riding, where loosening the reins allows the horse to run at its own speed and direction without restriction",
            "A royal coronation where a monarch assumes absolute autocratic rule",
            "A weather forecast indicating clearing skies"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1170",
        "question": "Which phrase correctly spells the idiom meaning 'to take firm control of a situation'?",
        "options": [
            "To take the reins",
            "To take the reigns",
            "To take the rains"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },

    # en_1171 to en_1200: Spelling & Pronunciation (30 questions)
    {
        "id": "en_1171",
        "question": "Which of the following is the correct spelling of the word meaning 'a subtle difference in meaning, tone, or shade'?",
        "options": [
            "Nuance",
            "Newance",
            "Nuanse"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1172",
        "question": "Which of the following is the correct spelling of the word meaning 'happening without planning or premeditation; impulsive'?",
        "options": [
            "Spontaneous",
            "Spontanious",
            "Spontaneus"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1173",
        "question": "Which word is spelled correctly?",
        "options": [
            "Perseverance",
            "Perseverence",
            "Perserverance"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1174",
        "question": "Which word is spelled correctly?",
        "options": [
            "Rendezvous",
            "Randezvous",
            "Rendevous"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1175",
        "question": "How is the French loanword 'rendezvous' pronounced in standard English?",
        "options": [
            "RON-day-voo (with a silent final 's')",
            "REN-dez-vows",
            "ron-DEZ-vus"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1176",
        "question": "Which of the following words contains a silent 'ch'?",
        "options": [
            "Yacht",
            "Yarn",
            "Yard"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1177",
        "question": "How is the word 'yacht' pronounced in standard English?",
        "options": [
            "YOT (rhymes with hot)",
            "YATCH-t",
            "YAW-chit"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1178",
        "question": "Which word is spelled correctly according to British English standard?",
        "options": [
            "Manoeuvre",
            "Maneuver (standard American)",
            "Both are valid standard variants in their respective regions"
        ],
        "answer": 2,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1179",
        "question": "Which word is spelled correctly?",
        "options": [
            "Acquiesce",
            "Aquiesce",
            "Acquiese"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1180",
        "question": "What does the verb 'to acquiesce' mean?",
        "options": [
            "To accept something reluctantly but without protest; comply quietly",
            "To acquire commercial real estate at auction",
            "To question the authority of a superior aggressively"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1181",
        "question": "Which of the following words contains a silent 'g'?",
        "options": [
            "Champagne",
            "Campaign",
            "Both 'Champagne' and 'Campaign' contain a silent 'g'"
        ],
        "answer": 2,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1182",
        "question": "Which word is spelled correctly?",
        "options": [
            "Gauge",
            "Guage",
            "Gage (informal variant, but 'gauge' is standard)"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1183",
        "question": "Which word is spelled correctly?",
        "options": [
            "Colleague",
            "Collegue",
            "Coleague"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1184",
        "question": "Which word is spelled correctly?",
        "options": [
            "Minuscule",
            "Miniscule (common misspelling)",
            "Minuscual"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1185",
        "question": "Why is 'minuscule' historically spelled with a 'u' rather than an 'i'?",
        "options": [
            "Derived from Latin 'minus' (less), referring historically to lowercase cursive letters (minuscules)",
            "Derived from 'miniature'",
            "It was a printing typo that became permanent"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1186",
        "question": "Which word contains a silent 't'?",
        "options": [
            "Mortgage",
            "Mortuary",
            "Mortal"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1187",
        "question": "What is the etymological origin of the word 'mortgage'?",
        "options": [
            "Old French 'mort gage' literally meaning 'dead pledge' (because the pledge dies when the debt is paid or property lost)",
            "Latin 'mortuus' meaning death certificate",
            "Middle English 'more gauge' meaning a measure of property"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1188",
        "question": "Which of the following words contains a silent 'l'?",
        "options": [
            "Colonel",
            "Column",
            "Colony"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1189",
        "question": "How is the military rank 'colonel' pronounced in standard English?",
        "options": [
            "KER-nel (identically to 'kernel')",
            "COL-o-nel",
            "co-LON-el"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1190",
        "question": "Why is 'colonel' spelled with 'l' but pronounced with an 'r' sound?",
        "options": [
            "English adopted the French spelling (colonel, from Italian colonnello), but adopted the Spanish/Italian phonetic pronunciation (coronel)",
            "It was altered to honor an ancient Roman legionary named Kernel",
            "A spelling reform in the 18th century failed to update the dictionary"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1191",
        "question": "Which word is spelled correctly?",
        "options": [
            "Drunkenness",
            "Drunkeness",
            "Drunkenniss"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1192",
        "question": "Which word is spelled correctly?",
        "options": [
            "Noticeable",
            "Noticable",
            "Noticible"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1193",
        "question": "Why does 'noticeable' retain the letter 'e' before adding the suffix '-able'?",
        "options": [
            "To keep the 'c' soft (sounding like 's') rather than hard (sounding like 'k')",
            "Because English never drops an 'e' before '-able'",
            "It is an arbitrary spelling exception with no phonetic function"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1194",
        "question": "Which of the following words also retains 'e' to preserve a soft 'g' sound before '-able'?",
        "options": [
            "Changeable",
            "Changable",
            "Changible"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1195",
        "question": "Which of the following words contains a silent 'u'?",
        "options": [
            "Silhouette",
            "Sunset",
            "Stunning"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1196",
        "question": "Which of the following words contains a silent 't'?",
        "options": [
            "Castle",
            "Custom",
            "Crisis"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1197",
        "question": "Which of the following words contains a silent 'w'?",
        "options": [
            "Answer",
            "Anchor",
            "Awful"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1198",
        "question": "Which of the following words contains a silent 'p'?",
        "options": [
            "Psalm",
            "Palm",
            "Both contain silent consonants: 'p' in Psalm, and 'l' in both Psalm and Palm"
        ],
        "answer": 2,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1199",
        "question": "Which word is spelled correctly?",
        "options": [
            "Prerogative",
            "Perogative",
            "Preogative"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1200",
        "question": "What does the noun 'prerogative' mean in governance and constitutional law?",
        "options": [
            "A right, privilege, or exclusive power granted to a particular individual or official position",
            "An interrogation conducted before a trial",
            "A temporary suspension of parliamentary debate"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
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
