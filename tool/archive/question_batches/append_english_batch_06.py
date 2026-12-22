import json
import os

ENGLISH_FILE = os.path.join(os.path.dirname(__file__), '..', 'questions', 'languages', 'english.json')

new_questions = [
    # en_0501 to en_0525: Absolute Constructions & Meaning Changes with Gerund/Infinitive
    {
        "id": "en_0501",
        "question": "What is an 'absolute construction' in English grammar?",
        "options": [
            "A grammatically independent phrase containing a noun/pronoun and a participle, modifying the sentence as a whole (e.g., 'Weather permitting, we will sail')",
            "A sentence that contains no main verb or subject",
            "A passive construction where the agent is completely unknown"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar"
    },
    {
        "id": "en_0502",
        "question": "Which sentence contains a correct absolute construction?",
        "options": [
            "The storm having passed, the rescue team resumed their search.",
            "Having passed the storm, the rescue team resumed their search.",
            "The storm has passed, the rescue team resumed their search."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar"
    },
    {
        "id": "en_0503",
        "question": "What is the difference in meaning between 'I stopped to tie my shoes' and 'I stopped tying my shoes'?",
        "options": [
            "'Stopped to tie' means pausing an activity in order to tie shoes; 'stopped tying' means ceasing the action of tying.",
            "'Stopped to tie' means ceasing to tie shoes forever; 'stopped tying' means beginning to tie them.",
            "Both sentences express the exact same action and intention."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0504",
        "question": "What does 'I remember locking the front door' mean compared to 'Remember to lock the front door'?",
        "options": [
            "'Remember locking' refers to a past memory of having performed the action; 'remember to lock' is a reminder to perform an upcoming action.",
            "'Remember locking' is an imperative command; 'remember to lock' is a distant memory.",
            "There is no grammatical difference between remembering with a gerund versus an infinitive."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0505",
        "question": "What is a 'malapropism' in language?",
        "options": [
            "The mistaken use of a word in place of a similar-sounding one, often with an unintentionally amusing effect (e.g., 'electrical votes' instead of 'electoral votes')",
            "A deliberate lie told under legal oath",
            "A poetic metaphor taken from classical mythology"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literary Devices"
    },
    {
        "id": "en_0506",
        "question": "From which comedic character does the word 'malapropism' originate?",
        "options": [
            "Mrs. Malaprop in Richard Brinsley Sheridan's comedy 'The Rivals' (1775)",
            "Madame Bovary by Gustave Flaubert",
            "Lady Macbeth by William Shakespeare"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0507",
        "question": "What does the idiom 'a drop in the ocean' signify?",
        "options": [
            "A very small or insignificant amount compared to what is needed or exists",
            "A minor rainfall that barely dampens the ground",
            "An accidental spillage during maritime transport"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0508",
        "question": "What is the meaning of the adjective 'punctilious'?",
        "options": [
            "Showing great attention to detail or correct behavior; meticulous and scrupulous",
            "Punctual and always arriving precisely fifteen minutes early",
            "Prone to making sharp, sarcastic retorts in conversation"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0509",
        "question": "What does the phrasal verb 'to catch on' mean in: 'The new fashion trend quickly caught on among teenagers'?",
        "options": [
            "To become popular or fashionable",
            "To ignite into flames suddenly",
            "To fall behind schedule in production"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0510",
        "question": "What does the phrasal verb 'to catch on' mean in: 'It took him a few minutes to catch on to the joke'?",
        "options": [
            "To understand or realize what is meant or happening",
            "To laugh out loud uncontrollably",
            "To retell a humorous anecdote to colleagues"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0511",
        "question": "Which of the following words contains a silent 'l'?",
        "options": [
            "Salmon",
            "Salute",
            "Solitary"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0512",
        "question": "Which of the following words also contains a silent 'l'?",
        "options": [
            "Calm",
            "Clam",
            "Climate"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0513",
        "question": "What does the idiom 'to read between the lines' mean?",
        "options": [
            "To understand or discover a meaning that is not stated directly or openly",
            "To read alternate lines of poetry to decipher a secret code",
            "To examine legal documents with a magnifying glass"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0514",
        "question": "What is the meaning of the adjective 'deleterious'?",
        "options": [
            "Causing harm, damage, or injury, especially in a subtle or unexpected way",
            "Easily erased or removed from a computer hard drive",
            "Possessing pleasant culinary aroma and taste"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0515",
        "question": "Which word is an exact antonym of 'deleterious'?",
        "options": [
            "Beneficial",
            "Detrimental",
            "Noxious"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0516",
        "question": "Choose the sentence that correctly distinguishes between 'during' and 'while':",
        "options": [
            "'During' is a preposition followed by a noun phrase, whereas 'while' is a conjunction followed by a clause.",
            "'During' is a conjunction followed by a full sentence; 'while' is a preposition.",
            "Both are interchangeable prepositions with identical grammatical syntax."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors"
    },
    {
        "id": "en_0517",
        "question": "Which sentence correctly demonstrates the usage of 'while' and 'during'?",
        "options": [
            "She fell asleep while she was reading, during the long flight.",
            "She fell asleep during she was reading, while the long flight.",
            "She fell asleep while the flight, during she was reading."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors"
    },
    {
        "id": "en_0518",
        "question": "What does the expression 'to keep one's chin up' encourage?",
        "options": [
            "To remain cheerful, optimistic, and courageous in a difficult or discouraging situation",
            "To maintain proper upright posture while marching",
            "To shave facial hair with extreme precision"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0519",
        "question": "What is the meaning of the adjective 'obstreperous'?",
        "options": [
            "Noisy, unruly, and difficult to control",
            "Exceptionally obedient and respectful to authority",
            "Possessing immense architectural symmetry"
        ],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulary"
    },
    {
        "id": "en_0520",
        "question": "Which phrasal verb means 'to withdraw from an agreement, commitment, or promise'?",
        "options": [
            "Back out",
            "Back down",
            "Back up"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0521",
        "question": "What does the idiom 'to weather the storm' mean metaphorically?",
        "options": [
            "To successfully endure, survive, or overcome a difficult period or crisis",
            "To navigate a sailing vessel through a tropical hurricane safely",
            "To forecast seasonal atmospheric depressions accurately"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0522",
        "question": "Which of the following words contains a silent 'n' at the end of the word?",
        "options": [
            "Autumn",
            "Astonish",
            "Action"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0523",
        "question": "Which word correctly completes: 'The choir sang a solemn ___ during the memorial service'?",
        "options": [
            "hymn",
            "him",
            "hem"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0524",
        "question": "What is the meaning of the adjective 'intransigent'?",
        "options": [
            "Unwilling or refusing to change one's views or to agree about something; stubborn; unyielding",
            "Capable of moving swiftly across international frontiers",
            "Characterized by rapid, transparent administrative transactions"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0525",
        "question": "What does the expression 'to see which way the wind blows' mean?",
        "options": [
            "To observe what is happening or what the general opinion is before making a decision or commitment",
            "To use an anemometer to record wind velocity",
            "To fly a meteorological kite before a storm"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },

    # en_0526 to en_0550: Lewis Carroll Coinages, Phrasal Verbs & Literary Style
    {
        "id": "en_0526",
        "question": "Which portmanteau word was famously coined by author Lewis Carroll in 'Through the Looking-Glass' (combining 'chuckle' and 'snort')?",
        "options": [
            "Chortle",
            "Giggle",
            "Smirk"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0527",
        "question": "What is the meaning of the verb 'to chortle'?",
        "options": [
            "To laugh in a breathy, gleeful, or chuckling way",
            "To shout angrily in a crowded street",
            "To cough hoarsely due to a cold"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary"
    },
    {
        "id": "en_0528",
        "question": "What does the idiom 'to burn one's boats' (or 'burn one's bridges') mean?",
        "options": [
            "To commit oneself irrevocably to a course of action with no possibility of turning back",
            "To set fire to an obsolete naval fleet after victory",
            "To cause accidental property damage along a riverbank"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0529",
        "question": "What is the meaning of the adjective 'obdurate'?",
        "options": [
            "Stubbornly refusing to change one's opinion or course of action; hardened and unyielding",
            "Extremely durable and immune to physical erosion",
            "Possessing a sweet, gentle, and agreeable personality"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0530",
        "question": "Which phrasal verb means 'to gradually diminish in intensity, effect, or feeling'?",
        "options": [
            "Wear off",
            "Wear down",
            "Wear out"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0531",
        "question": "What does 'the anesthesia is beginning to wear off' mean?",
        "options": [
            "The painkilling medication is losing its effect and sensation is returning",
            "The medication is causing an unexpected allergic shock",
            "The surgical procedure has concluded successfully"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0532",
        "question": "Which Shakespearean phrase from 'The Tempest' describes a utopian or astonishing new era or environment?",
        "options": [
            "Brave new world",
            "All that glitters is not gold",
            "Foregone conclusion"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0533",
        "question": "Who later borrowed Shakespeare's phrase 'Brave New World' as the title of a famous dystopian novel published in 1932?",
        "options": [
            "Aldous Huxley",
            "George Orwell",
            "Ray Bradbury"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0534",
        "question": "What does the expression 'to cost a pretty penny' mean?",
        "options": [
            "To be very expensive or valuable",
            "To purchase antique copper coins",
            "To make an investment that yields no profit"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0535",
        "question": "Select the correct spelling of the noun referring to 'a person who has an irrational fear of strangers or foreigners':",
        "options": [
            "Xenophobe",
            "Zenophobe",
            "Xenaphobe"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0536",
        "question": "What are the Greek roots in 'xenophobia'?",
        "options": [
            "Xenos (stranger/foreign) + Phobos (fear)",
            "Xylon (wood) + Phone (sound)",
            "Xerox (dry) + Bios (life)"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Etymology & Roots"
    },
    {
        "id": "en_0537",
        "question": "What is the meaning of the adjective 'epistolary'?",
        "options": [
            "Relating to the writing of letters; in the form of letters (e.g., an epistolary novel)",
            "Concerning the discovery of ancient astronomy",
            "Written exclusively on religious stone tablets"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literary Devices"
    },
    {
        "id": "en_0538",
        "question": "Which of the following is a classic example of an 'epistolary novel'?",
        "options": [
            "'Dracula' by Bram Stoker (composed of diary entries, letters, and newspaper clippings)",
            "'The Odyssey' by Homer",
            "'The Great Gatsby' by F. Scott Fitzgerald"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0539",
        "question": "What does the phrasal verb 'to make off with something' mean?",
        "options": [
            "To steal something and escape with it quickly",
            "To manufacture goods with recycled raw materials",
            "To conclude an administrative contract successfully"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0540",
        "question": "What does the idiom 'in a pickle' mean (a phrase popularized by Shakespeare)?",
        "options": [
            "In a difficult, awkward, or troublesome situation; in a quandary",
            "Enjoying preserved fermented vegetables",
            "Submerged in vinegar brine"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0541",
        "question": "Which preposition correctly completes: 'She is deeply indebted ___ her mentors for their guidance'?",
        "options": [
            "to",
            "for",
            "with"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Prepositions"
    },
    {
        "id": "en_0542",
        "question": "What is the meaning of the adjective 'antediluvian' when describing equipment?",
        "options": [
            "Extremely outdated, ancient, or antiquated",
            "Designed specifically for underwater salvage operations",
            "Capable of resisting intense electrical storms"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0543",
        "question": "What does the idiom 'to sort something out' mean?",
        "options": [
            "To resolve a problem, organize confusion, or arrange affairs successfully",
            "To separate clothes by fabric color before washing",
            "To reject unsuitable job applications permanently"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0544",
        "question": "Choose the correctly spelled noun denoting 'the quality of being pleasant, warm, and friendly':",
        "options": [
            "Geniality",
            "Geneality",
            "Genialaty"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0545",
        "question": "What is the difference between 'censor', 'censure', and 'sensor'?",
        "options": [
            "'Censor' is to suppress objectionable content; 'censure' is to formally express severe disapproval; 'sensor' is a detecting device.",
            "'Censure' is a detecting device; 'censor' is to express disapproval.",
            "All three are variant spellings of electronic monitoring equipment."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors"
    },
    {
        "id": "en_0546",
        "question": "Which sentence correctly demonstrates the verb 'censure'?",
        "options": [
            "Parliament voted to formally censure the minister for violating ethical codes.",
            "The television network had to censure the obscene words from the broadcast.",
            "The security system uses an infrared censure to detect motion."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors"
    },
    {
        "id": "en_0547",
        "question": "What does the expression 'cold comfort' mean?",
        "options": [
            "Consolation or encouragement that is so slight or inadequate as to be almost worthless",
            "A warm wool blanket provided during winter travel",
            "A refreshing cold beverage offered in a warm desert"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0548",
        "question": "What is the meaning of the adjective 'pernicious'?",
        "options": [
            "Having a harmful or destructive effect, especially in a gradual or subtle manner",
            "Extremely generous and eager to donate charitable funds",
            "Rapid and decisive in resolving military disputes"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0549",
        "question": "What does the phrasal verb 'to drop off' mean in: 'Can you drop me off at the train station?'?",
        "options": [
            "To take someone to a place by car and leave them there",
            "To fall asleep unexpectedly during an afternoon lecture",
            "To decline sharply in quarterly profit figures"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0550",
        "question": "What does 'to drop off' mean in: 'Sales usually drop off during the winter season'?",
        "options": [
            "To decrease or decline in number, amount, or intensity",
            "To deliver packages to distant postal customers",
            "To close down retail stores permanently"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },

    # en_0551 to en_0575: Etymology, Idioms, Grammatical Pitfalls & Nuances
    {
        "id": "en_0551",
        "question": "What does the French loanword 'cliché' literally mean in its original printing context?",
        "options": [
            "A metal stereotype printing plate cast from a papier-mâché mold, reproducing an image repeatedly",
            "A delicate velvet ribbon worn around a lady's neck",
            "A formal closing remark in diplomatic correspondence"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0552",
        "question": "What does 'cliché' mean in modern figurative usage?",
        "options": [
            "A phrase or opinion that is overused and betrays a lack of original thought; a platitude",
            "A cutting-edge technological innovation",
            "A musical composition written for brass instruments"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literary Devices"
    },
    {
        "id": "en_0553",
        "question": "What does the expression 'to have one's cake and eat it too' mean?",
        "options": [
            "To enjoy the benefits of two mutually exclusive or conflicting alternatives at the same time",
            "To indulge in excessive consumption of pastries without gaining weight",
            "To celebrate two distinct holidays during the same week"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0554",
        "question": "Which of the following sentences correctly displays the use of 'cannot help but'?",
        "options": [
            "I cannot help but admire her remarkable perseverance under pressure.",
            "I cannot help but admiring her remarkable perseverance under pressure.",
            "I cannot help but to admire her remarkable perseverance under pressure."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar"
    },
    {
        "id": "en_0555",
        "question": "What structure follows 'cannot help' without the word 'but'?",
        "options": [
            "A gerund (verb + -ing), as in: 'I cannot help admiring her perseverance.'",
            "A bare infinitive, as in: 'I cannot help admire her.'",
            "A past participle, as in: 'I cannot help admired her.'"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar"
    },
    {
        "id": "en_0556",
        "question": "What is the meaning of the adjective 'inexorable'?",
        "options": [
            "Impossible to stop, prevent, or persuade; relentless and unavoidable",
            "Extremely flexible and willing to compromise on terms",
            "Incapable of producing accurate numerical measurements"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0557",
        "question": "Which word is an exact synonym of 'inexorable'?",
        "options": [
            "Relentless",
            "Merciful",
            "Pliable"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0558",
        "question": "What does the idiom 'to bark up the wrong tree' mean in an investigative context?",
        "options": [
            "To follow a false lead or pursue a mistaken line of inquiry",
            "To train hunting hounds in unfamiliar rural terrain",
            "To complain about workplace conditions to the wrong colleague"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0559",
        "question": "Select the correct spelling of the noun denoting 'an enthusiastic or public recommendation of a book or product by a celebrity':",
        "options": [
            "Blurb",
            "Blerb",
            "Blirb"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0560",
        "question": "What is the meaning of the adjective 'lugubrious'?",
        "options": [
            "Looking or sounding sad, mournful, and dismal",
            "Extremely cheerful and celebratory in demeanor",
            "Highly lubricated and slippery to the touch"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0561",
        "question": "Which word is an antonym of 'lugubrious'?",
        "options": [
            "Jovial",
            "Melancholy",
            "Morose"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0562",
        "question": "What does the phrasal verb 'to take up' mean in: 'She decided to take up oil painting in her spare time'?",
        "options": [
            "To begin to practice a hobby, sport, or activity",
            "To shorten the length of a dress or garment",
            "To absorb liquid spills from a kitchen counter"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_0563",
        "question": "What does the expression 'to leave a bad taste in one's mouth' mean metaphorically?",
        "options": [
            "To leave an enduringly unpleasant, bitter, or distressing impression or memory",
            "To consume spoiled food during a culinary tasting",
            "To experience dental hygiene complications"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0564",
        "question": "Which preposition correctly completes: 'The new regulations are commensurate ___ the scale of the financial crisis'?",
        "options": [
            "with",
            "to",
            "at"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Prepositions"
    },
    {
        "id": "en_0565",
        "question": "What does 'commensurate with' mean?",
        "options": [
            "Corresponding in size, extent, amount, or degree; proportionate",
            "Completely unrelated and contradictory to historical precedents",
            "Preceding an upcoming fiscal year in administrative schedules"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0566",
        "question": "What does the idiom 'to jump out of one's skin' describe?",
        "options": [
            "To react with extreme shock, fright, or terror to a sudden surprise",
            "To molt external skin like an animal during spring",
            "To celebrate athletic victory exuberantly"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0567",
        "question": "Choose the sentence that correctly employs the correlative conjunction 'neither... nor':",
        "options": [
            "Neither the chairman nor the board members were willing to compromise.",
            "Neither the chairman or the board members were willing to compromise.",
            "Neither the chairman nor the board members was willing to compromise."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0568",
        "question": "What is the meaning of the adjective 'propitious'?",
        "options": [
            "Giving or indicating a good chance of success; favorable; auspicious",
            "Extremely wealthy and financially prosperous",
            "Relating strictly to legal ownership of real estate"
        ],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulary"
    },
    {
        "id": "en_0569",
        "question": "What does the idiom 'to get one's ducks in a row' mean?",
        "options": [
            "To organize one's tasks, affairs, or plans thoroughly and systematically",
            "To herd livestock on agricultural poultry farms",
            "To arrange target figurines in a shooting gallery"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0570",
        "question": "Select the correct spelling of the noun referring to 'a state of profound peace, calm, and tranquility':",
        "options": [
            "Serenity",
            "Serenityhood",
            "Serenityness"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0571",
        "question": "What is the meaning of the adjective 'bombastic'?",
        "options": [
            "High-sounding but with little meaning; inflated; pompous in language",
            "Prone to sudden physical explosive combustion",
            "Characterized by courageous bravery under military artillery"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0572",
        "question": "What was the original historical meaning of 'bombast' before it referred to language?",
        "options": [
            "Cotton padding or stuffing used to pad garments in Elizabethan times",
            "An early bronze artillery cannon used in naval warfare",
            "A fermented alcoholic cider made from wild apples"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0573",
        "question": "What does the expression 'to keep one's powder dry' advise?",
        "options": [
            "To remain prepared, vigilant, and ready for action in case of future trouble",
            "To store cosmetic powders away from humid bathroom air",
            "To avoid getting damp while hiking in rainy conditions"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0574",
        "question": "What was the historical origin of the expression 'keep your powder dry'?",
        "options": [
            "Oliver Cromwell reportedly advising his soldiers to trust in God but keep their gunpowder dry",
            "Ancient Roman legionaries storing flour on campaigns",
            "Coal miners keeping dust dry in subterranean shafts"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0575",
        "question": "Which of the following words contains a silent 'h'?",
        "options": [
            "Honest",
            "Heroic",
            "Hostile"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },

    # en_0576 to en_0600: Rhetorical Terms, Collocations & Advanced Grammar
    {
        "id": "en_0576",
        "question": "Which of the following four words begins with a silent 'h' requiring the indefinite article 'an'?",
        "options": [
            "Heir (an heir)",
            "Hotel (a hotel)",
            "History (a history)"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors"
    },
    {
        "id": "en_0577",
        "question": "What does the Latin legal phrase 'ipso facto' mean in argumentative discourse?",
        "options": [
            "By that very fact or act itself; inevitably as a direct result",
            "Under confidential legal mediation",
            "According to the latest revised parliamentary bill"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Loanwords & Terminology"
    },
    {
        "id": "en_0578",
        "question": "What is the meaning of the adjective 'chimerical' in political discourse?",
        "options": [
            "Wildly fanciful, illusory, or impossible to achieve in reality",
            "Rooted in rigorous empirical economic analysis",
            "Extremely secretive and protected by state security"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0579",
        "question": "What was the 'Chimera' in Greek mythology?",
        "options": [
            "A fire-breathing monster with a lion's head, a goat's body, and a serpent's tail",
            "A three-headed dog guarding the gates of the Underworld",
            "A winged stallion born from Medusa's neck"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0580",
        "question": "What does the idiom 'to give someone the cold shoulder' mean?",
        "options": [
            "To intentionally ignore, snub, or treat someone with deliberate unfriendliness",
            "To serve leftover roasted mutton at a feast",
            "To comfort someone who is shivering from the cold"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0581",
        "question": "Select the sentence with the correct use of 'whom' as the object of a preposition:",
        "options": [
            "To whom should this official formal memorandum be addressed?",
            "To who should this official formal memorandum be addressed?",
            "Whom is the author of this official memorandum?"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar"
    },
    {
        "id": "en_0582",
        "question": "What is the meaning of the adjective 'sycophancy'?",
        "options": [
            "Servile, insincere flattery practiced to gain personal favor or advantage",
            "A chronic neurological tremor affecting the eyelids",
            "A philosophical school advocating physical austerity"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0583",
        "question": "What does the expression 'to have the upper hand' mean?",
        "options": [
            "To have a dominant, commanding, or advantageous position over an opponent",
            "To hold cards high above a table during poker",
            "To raise one's hand to volunteer for dangerous duties"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0584",
        "question": "Which verb naturally collocates with 'havoc' in standard English?",
        "options": [
            "Wreak (wreak havoc)",
            "Do (do havoc)",
            "Make (make havoc)"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Collocations"
    },
    {
        "id": "en_0585",
        "question": "Choose the correctly spelled word meaning 'the state of being extremely famous and distinguished':",
        "options": [
            "Eminence",
            "Emanence",
            "Emenence"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0586",
        "question": "What is the difference between 'eminent' and 'imminent'?",
        "options": [
            "'Eminent' means distinguished and prominent; 'imminent' means about to happen very soon.",
            "'Imminent' means famous and honored; 'eminent' means about to occur.",
            "They are homophones with zero distinction in semantic usage."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors"
    },
    {
        "id": "en_0587",
        "question": "Which sentence correctly demonstrates the usage of 'imminent'?",
        "options": [
            "The dark gathering clouds signaled that a violent thunderstorm was imminent.",
            "He was an imminent professor who authored foundational biology textbooks.",
            "They welcomed the imminent diplomat with military honors."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors"
    },
    {
        "id": "en_0588",
        "question": "What does the idiom 'to skate on thin ice' mean?",
        "options": [
            "To take significant risks or act in a way that is likely to cause trouble or disaster",
            "To practice figure skating routines in freezing winter stadiums",
            "To avoid financial investments during an economic recession"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0589",
        "question": "What is the meaning of the adjective 'parsimonious'?",
        "options": [
            "Extremely unwilling to spend money or expend resources; stingy or frugal",
            "Prone to violent argumentative disagreements",
            "Gifted in diplomatic translation and linguistic analysis"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary"
    },
    {
        "id": "en_0590",
        "question": "What does the expression 'to pay lip service to something' mean?",
        "options": [
            "To express verbal approval or support for something without taking any actual action",
            "To perform vocal exercises before addressing a large assembly",
            "To praise an inferior product in paid promotional advertisements"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0591",
        "question": "Select the sentence with the correct use of 'insofar as' to denote extent:",
        "options": [
            "The plan is beneficial insofar as it creates jobs, but it remains costly.",
            "The plan is beneficial in so far as it creates jobs, although but costly.",
            "The plan is beneficial so far in as it creates jobs."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar"
    },
    {
        "id": "en_0592",
        "question": "What is the meaning of the adjective 'pusillanimous'?",
        "options": [
            "Showing a lack of courage, bravery, or determination; cowardly",
            "Possessing immense physical fortitude and athletic endurance",
            "Exceptionally eloquent and persuasive in oral debate"
        ],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulary"
    },
    {
        "id": "en_0593",
        "question": "What does the idiom 'to leave someone in the lurch' mean?",
        "options": [
            "To abandon someone abruptly in a difficult, vulnerable, or desperate predicament",
            "To forget to invite a colleague to an office celebration",
            "To provide emergency financial relief to an indebted relative"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0594",
        "question": "Which of the following is an example of an 'anachronism'?",
        "options": [
            "A wristwatch appearing on the arm of a Roman soldier in a film set in 50 BC",
            "A historical treaty signed by three neighboring European kings",
            "A dictionary that excludes newly coined computer slang"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literary Devices"
    },
    {
        "id": "en_0595",
        "question": "What does the Greek root 'ana-' + 'chronos' mean in 'anachronism'?",
        "options": [
            "Against / backward + Time",
            "Without + Sound",
            "Before + Space"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Etymology & Roots"
    },
    {
        "id": "en_0596",
        "question": "What does the expression 'to grease someone's palm' mean?",
        "options": [
            "To bribe someone secretly to gain an unlawful advantage",
            "To comfort someone who has suffered severe physical burns",
            "To congratulate an athletic champion with a handshake"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0597",
        "question": "Which of the following sentences correctly displays the use of 'lest'?",
        "options": [
            "He watched his words carefully lest he provoke unnecessary hostility.",
            "He watched his words carefully lest he will provoke hostility.",
            "He watched his words carefully lest he provoked hostility."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar"
    },
    {
        "id": "en_0598",
        "question": "What is the meaning of the adjective 'fastidious'?",
        "options": [
            "Very attentive to and concerned about accuracy, detail, and cleanliness; hard to please",
            "Moving with astonishing physical speed and velocity",
            "Completely indifferent to errors in accounting records"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary"
    },
    {
        "id": "en_0599",
        "question": "What does the idiom 'to jump the gun' mean in a business negotiation?",
        "options": [
            "To act or announce a deal prematurely before all terms are officially settled",
            "To fire an executive without providing severance pay",
            "To sign a commercial agreement under duress"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0600",
        "question": "What is the term for a word that imitates the natural sound of a thing (e.g., 'buzz', 'hiss', 'sizzle')?",
        "options": [
            "Onomatopoeia",
            "Alliteration",
            "Personification"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literary Devices"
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
