# -*- coding: utf-8 -*-
"""
Batch 16: Questions en_1751 to en_2000 (250 questions) - The Final 250 to Reach 2000!
Distribution:
- Common Errors & Confusables: 45 questions (en_1751 - en_1795)
- Vocabulary & Collocations: 41 questions (en_1796 - en_1836)
- Idioms & Everyday Phrases: 39 questions (en_1837 - en_1875)
- Phrasal Verbs: 32 questions (en_1876 - en_1907)
- Spelling & Pronunciation: 32 questions (en_1908 - en_1939)
- Grammar & Syntax: 31 questions (en_1940 - en_1970)
- Literature & Rhetoric: 30 questions (en_1971 - en_2000)
"""

import json

new_questions = [
    # --- COMMON ERRORS & CONFUSABLES (45 questions: en_1751 - en_1795) ---
    {
        "id": "en_1751",
        "question": "What is the difference between 'amoral' and 'immoral'?",
        "options": ["'Amoral' means lacking a moral sense or indifferent to right/wrong; 'immoral' means actively violating accepted moral principles", "'Amoral' means deeply religious; 'immoral' means strictly law-abiding", "Both terms are identical synonyms in ethics"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1752",
        "question": "Choose the correct word: 'Animals and infant toddlers are generally considered _____ beings regarding adult legal guilt.'",
        "options": ["amoral", "immoral", "unmoralized"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1753",
        "question": "Choose the correct word: 'Embezzling public charity funds is deeply _____.'",
        "options": ["immoral", "amoral", "unmoral"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1754",
        "question": "What is the difference between 'appraise' and 'apprise'?",
        "options": ["'Appraise' means to assess value or quality; 'apprise' means to inform or notify someone", "'Appraise' means to notify; 'apprise' means to evaluate cost", "Both mean to congratulate someone warmly"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1755",
        "question": "Choose the correct word: 'Please keep me _____ of any new developments regarding the case.'",
        "options": ["apprised", "appraised", "appreciated"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1756",
        "question": "Choose the correct word: 'An independent jeweler was hired to _____ the diamond necklace.'",
        "options": ["appraise", "apprise", "appease"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1757",
        "question": "What is the difference between 'censure' and 'censor'?",
        "options": ["'Censure' is formal condemnation; 'censor' is official suppression or deletion of material", "'Censure' is cutting text; 'censor' is giving praise", "They have identical grammatical roles"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1758",
        "question": "Choose the correct word: 'The senator faced a formal vote of _____ for his misconduct.'",
        "options": ["censure", "censor", "sensor"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1759",
        "question": "What is the difference between 'climactic' and 'climatic'?",
        "options": ["'Climactic' refers to a climax or peak moment; 'climatic' refers to weather and meteorological climate", "'Climactic' refers to global warming; 'climatic' refers to drama", "Both mean mountaineering"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1760",
        "question": "Choose the correct word: 'The novel concludes with a _____ duel on top of the fortress.'",
        "options": ["climactic", "climatic", "climatological"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1761",
        "question": "Choose the correct word: 'Recent _____ shifts have led to more severe seasonal droughts.'",
        "options": ["climatic", "climactic", "climaxing"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1762",
        "question": "What is the difference between 'defective' and 'deficient'?",
        "options": ["'Defective' means faulty or broken; 'deficient' means lacking an adequate quantity or element", "'Defective' means missing vitamins; 'deficient' means cracked glass", "They are identical synonyms"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1763",
        "question": "Choose the correct word: 'The diet was severely _____ in vitamin C, leading to scurvy.'",
        "options": ["deficient", "defective", "defected"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1764",
        "question": "Choose the correct word: 'The manufacturer recalled the cars due to a _____ brake system.'",
        "options": ["defective", "deficient", "deficit"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1765",
        "question": "What is the difference between 'deprecate' and 'depreciate'?",
        "options": ["'Deprecate' means express disapproval of; 'depreciate' means decrease in economic value over time", "'Deprecate' means lose monetary value; 'depreciate' means scold someone", "Both refer exclusively to accounting write-downs"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1766",
        "question": "Choose the correct word: 'Brand new luxury cars _____ rapidly during their first three years.'",
        "options": ["depreciate", "deprecate", "depredate"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1767",
        "question": "Choose the correct word: 'He made several self-_____ jokes to put the audience at ease.'",
        "options": ["deprecating", "depreciating", "depriving"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1768",
        "question": "What is the difference between 'enervate' and 'invigorate'?",
        "options": ["'Enervate' means drain of energy; 'invigorate' means fill with life and vitality", "'Enervate' means energize; 'invigorate' means exhaust", "Both mean to make someone nervous"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1769",
        "question": "Choose the correct word: 'The oppressive midday heat seemed to _____ the entire expedition crew.'",
        "options": ["enervate", "invigorate", "renovate"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1770",
        "question": "What is the difference between 'expatriate' and 'expatriated' versus 'immigrant'?",
        "options": ["An 'expatriate' resides outside their native homeland often temporarily; an 'immigrant' moves to settle permanently", "Expatriates have no citizenship anywhere", "There is no difference in status"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1771",
        "question": "Choose the correct word: 'He gave a _____ glance around the room before slipping the letter into his coat.'",
        "options": ["furtive", "futile", "fervent"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1772",
        "question": "What does 'futile' mean compared to 'fertile'?",
        "options": ["'Futile' means pointless or producing no useful result; 'fertile' means highly productive or fruitful", "'Futile' means productive; 'fertile' means useless", "Both describe agricultural soil"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1773",
        "question": "Choose the correct word: 'All their attempts to revive the old generator proved _____.'",
        "options": ["futile", "fertile", "feudal"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1774",
        "question": "What is the difference between 'gild' and 'guild'?",
        "options": ["'Gild' means cover thinly with gold; 'guild' is a medieval association of craftsmen or merchants", "'Gild' is a craftsmen club; 'guild' is gold paint", "Both mean feeling remorse"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1775",
        "question": "Choose the correct phrase: 'To _____ the lily means to add unnecessary ornament to something already beautiful.'",
        "options": ["gild", "guild", "guilt"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1776",
        "question": "What is the difference between 'hypercritical' and 'hypocritical'?",
        "options": ["'Hypercritical' means excessively judging or fault-finding; 'hypocritical' means pretending to possess virtues one lacks", "'Hypercritical' means two-faced; 'hypocritical' means overcritical", "Both describe medical emergency symptoms"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1777",
        "question": "Choose the correct word: 'It was _____ of him to lecture others on punctuality when he arrived an hour late.'",
        "options": ["hypocritical", "hypercritical", "hypothetical"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1778",
        "question": "What is the difference between 'impassioned' and 'unimpassioned'?",
        "options": ["'Impassioned' means filled with intense emotion or zeal; 'unimpassioned' means calm, detached, and unemotional", "'Impassioned' means devoid of feeling; 'unimpassioned' means furious", "They are spelling variations with identical meanings"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1779",
        "question": "Choose the correct word: 'The activist delivered an _____ plea for humanitarian aid.'",
        "options": ["impassioned", "unimpassioned", "passive"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1780",
        "question": "What is the difference between 'ingenious' and 'ingenuous'?",
        "options": ["'Ingenious' means clever and inventive; 'ingenuous' means innocent, candid, and unsuspecting", "'Ingenious' means naive; 'ingenuous' means brilliant", "Both mean engineering-related"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1781",
        "question": "Choose the correct word: 'With _____ honesty, the child admitted she had spilled the juice.'",
        "options": ["ingenuous", "ingenious", "indigenous"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1782",
        "question": "What is the difference between 'invidious' and 'insidious'?",
        "options": ["'Invidious' means likely to arouse resentment or indignation; 'insidious' means proceeding in a subtle, stealthy way with harmful effects", "'Invidious' means invisible; 'insidious' means inside an engine", "Both mean envious"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1783",
        "question": "Choose the correct word: 'High blood pressure is often described as an _____ disease because it develops without obvious symptoms.'",
        "options": ["insidious", "invidious", "invariable"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1784",
        "question": "Choose the correct word: 'Comparing the siblings' talents put the teacher in an _____ position.'",
        "options": ["invidious", "insidious", "invulnerable"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1785",
        "question": "What is the difference between 'luxuriant' and 'luxurious'?",
        "options": ["'Luxuriant' means rich, abundant, and lush in growth (e.g. vegetation or hair); 'luxurious' means providing sumptuous physical comfort or luxury", "'Luxuriant' means expensive; 'luxurious' means overgrown with weeds", "They are identical adjectives"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1786",
        "question": "Choose the correct word: 'The tropical island was blanketed in _____ rainforest foliage.'",
        "options": ["luxuriant", "luxurious", "luxury"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1787",
        "question": "Choose the correct word: 'They spent the weekend at a _____ five-star spa resort.'",
        "options": ["luxurious", "luxuriant", "luxuriance"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1788",
        "question": "What is the difference between 'presumptuous' and 'presumptive'?",
        "options": ["'Presumptuous' means overstepping bounds or impudently bold; 'presumptive' means giving grounds for reasonable presumption (e.g. heir presumptive)", "'Presumptuous' means legal; 'presumptive' means insolent", "Both mean assumed true without evidence"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1789",
        "question": "Choose the correct word: 'It would be _____ of me to tell you how to run your department.'",
        "options": ["presumptuous", "presumptive", "presumed"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1790",
        "question": "What is the difference between 'sensuous' and 'sensual'?",
        "options": ["'Sensuous' relates to aesthetic appreciation through the senses (art, poetry); 'sensual' relates to physical and bodily appetites", "'Sensuous' means sexual; 'sensual' means intellectual", "Both relate strictly to digital electronics"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1791",
        "question": "Choose the correct word: 'The poet's verse was filled with rich, _____ imagery of blossoms and sunlight.'",
        "options": ["sensuous", "sensual", "sensational"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1792",
        "question": "What is the difference between 'unexceptionable' and 'unexceptional'?",
        "options": ["'Unexceptionable' means beyond reproach or criticism (faultless); 'unexceptional' means ordinary, standard, and unremarkable", "'Unexceptionable' means mediocre; 'unexceptional' means flawless", "Both mean unacceptable"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1793",
        "question": "Choose the correct word: 'Her conduct throughout the entire inquiry was _____ and beyond all fault.'",
        "options": ["unexceptionable", "unexceptional", "unexcepted"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1794",
        "question": "Choose the correct word: 'The meal was entirely _____—neither terrible nor memorable.'",
        "options": ["unexceptional", "unexceptionable", "unexcepting"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },
    {
        "id": "en_1795",
        "question": "What is the difference between 'wreak' and 'wreck'?",
        "options": ["'Wreak' means inflict or cause (e.g. wreak havoc); 'wreck' means destroy or ruin physically (e.g. ship wreck)", "'Wreak' means smell bad; 'wreck' means fix", "Both are past tense verbs of ring"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Common Errors & Confusables"
    },

    # --- VOCABULARY & COLLOCATIONS (41 questions: en_1796 - en_1836) ---
    {
        "id": "en_1796",
        "question": "What does the adjective 'sagacious' mean?",
        "options": ["Having or showing keen mental discernment and good judgment; wise", "Prone to anger", "Old and feeble"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1797",
        "question": "Which verb collocates with 'a conclusion' when deducing logical truth?",
        "options": ["Draw", "Take", "Build"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1798",
        "question": "What does 'meretricious' mean in critical analysis?",
        "options": ["Apparently attractive but having no real value or integrity; gaudy", "Deserving of high awards", "Deeply religious"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1799",
        "question": "Which adjective naturally pairs with 'curiosity' when someone is keenly eager to learn?",
        "options": ["Insatiable", "Unstoppable", "Immense"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1800",
        "question": "What is the meaning of 'obsequious'?",
        "options": ["Obedient or attentive to an excessive or servile degree; fawning", "Rude and arrogant", "Quick-witted"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1801",
        "question": "Which verb collocates with 'vengeance' in 'He swore to _____ vengeance on his enemies'?",
        "options": ["Wreak", "Make", "Do"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1802",
        "question": "What does 'penurious' mean?",
        "options": ["Extremely poor or poverty-stricken; also stingy", "Generous with wealth", "Scholarly and academic"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1803",
        "question": "Which adjective collocates with 'distinction' to denote a subtle difference?",
        "options": ["Fine", "Narrow", "Thin"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1804",
        "question": "What is the meaning of 'querulous'?",
        "options": ["Complaining in a petulant or whining manner", "Inquisitive and intelligent", "Courageous in battle"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1805",
        "question": "Which verb collocates with 'an initiative' when launching a major project?",
        "options": ["Spearhead", "Handle", "Produce"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1806",
        "question": "What does 'redolent' mean when describing an atmosphere or scent?",
        "options": ["Strongly reminiscent or suggestive of something; fragrant", "Extremely foul and noxious", "Lacking all sensation"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1807",
        "question": "Which adverb collocates with 'opposed' when two viewpoints are directly contrary?",
        "options": ["Diametrically", "Centrally", "Entirely"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1808",
        "question": "What does 'scintillating' mean regarding a speech or wit?",
        "options": ["Brilliantly lively, stimulating, or witty", "Boring and monotonous", "Confusing and incoherent"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1809",
        "question": "Which verb collocates with 'dispute' when parties resolve a conflict?",
        "options": ["Settle", "Cancel", "Lose"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1810",
        "question": "What is the definition of 'turpitude' (as in 'moral turpitude')?",
        "options": ["Depravity or wicked, shameful behavior", "Great wisdom", "Extreme laziness"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1811",
        "question": "Which adjective naturally pairs with 'debate' to indicate vigorous dispute?",
        "options": ["Heated", "Warm", "Hot"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1812",
        "question": "What does 'unctuous' mean when describing someone's manner?",
        "options": ["Excessively flattering, ingratiating, or oily", "Direct and confrontational", "Hesitant and shy"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1813",
        "question": "Which verb collocates with 'a secret' when someone fails to keep it?",
        "options": ["Divulge", "Divide", "Divorce"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1814",
        "question": "What does 'vacillate' mean?",
        "options": ["Waver between different opinions or actions; be indecisive", "Clean thoroughly with vacuum", "Speak with great anger"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1815",
        "question": "Which adjective collocates with 'poverty' to denote severe economic deprivation?",
        "options": ["Abject", "Flat", "Down"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1816",
        "question": "What is the meaning of 'winsome'?",
        "options": ["Attractive or appealing in a fresh, charming way", "Winning many trophies", "Aggressive in debate"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1817",
        "question": "Which verb collocates with 'an argument' when you make it invalid?",
        "options": ["Undermine", "Underestimate", "Understate"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1818",
        "question": "What does 'zealous' mean?",
        "options": ["Having or showing great fervor, passion, or devotion", "Cold and disinterested", "Full of jealousy"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1819",
        "question": "Which adjective collocates with 'reputation' when it cannot be tarnished?",
        "options": ["Impeccable", "Invariable", "Impervious"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1820",
        "question": "What is the meaning of 'apocryphal'?",
        "options": ["Of doubtful authenticity, although widely circulated as true", "Written by an ancient prophet", "Directly verified by science"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1821",
        "question": "Which verb collocates with 'responsibility' when you accept and assume it?",
        "options": ["Shoulder", "Elbow", "Knee"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1822",
        "question": "What does 'bellicose' mean?",
        "options": ["Demonstrating aggression and willingness to fight; warlike", "Peaceful and serene", "Musical and melodious"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1823",
        "question": "Which adjective naturally pairs with 'clarity' when an explanation leaves no room for confusion?",
        "options": ["Crystalline", "Dense", "Cloudy"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1824",
        "question": "What is the meaning of 'chicanery'?",
        "options": ["The use of trickery or deceit to achieve a political or legal purpose", "A type of gourmet poultry", "Honest business negotiation"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1825",
        "question": "Which verb collocates with 'a precedent' when a court follows past rulings?",
        "options": ["Adhere to", "Create to", "Hold onto"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1826",
        "question": "What does 'deleterious' mean?",
        "options": ["Causing harm or damage; injurious", "Helpful to digestion", "Easily erasable"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1827",
        "question": "Which adjective collocates with 'standards' to denote extremely strict expectations?",
        "options": ["Rigorous", "Thick", "Heavy"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1828",
        "question": "What does 'equivocal' mean?",
        "options": ["Open to more than one interpretation; ambiguous or misleading", "Equal in number or mass", "Certain beyond doubt"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1829",
        "question": "Which verb collocates with 'standards' when a regulatory body implements them?",
        "options": ["Enforce", "Enact", "Endure"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1830",
        "question": "What does 'facetious' mean?",
        "options": ["Treating serious issues with deliberately inappropriate humor; flippant", "Extremely angry", "Factual and documentary"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1831",
        "question": "Which adjective collocates with 'regard' in 'He holds her in the _____ regard'?",
        "options": ["Highest", "Deepest", "Tallest"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1832",
        "question": "What does 'gregarious' mean?",
        "options": ["Fond of company; sociable and outgoing", "Solitary and introverted", "Aggressive toward peers"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1833",
        "question": "Which verb collocates with 'a deadline' when you fail to complete work in time?",
        "options": ["Miss", "Drop", "Lose"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1834",
        "question": "What is the meaning of 'harangue'?",
        "options": ["A lengthy, aggressive, and vehement speech; lecture critically", "A pleasant choral song", "A diplomatic handshake"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1835",
        "question": "Which adverb collocates with 'convinced' when someone holds total certainty?",
        "options": ["Firmly", "Heavily", "Sharply"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary & Collocations"
    },
    {
        "id": "en_1836",
        "question": "What does 'iconoclast' mean?",
        "options": ["A person who attacks cherished beliefs, traditional institutions, or established values", "A painter of sacred murals", "A dedicated monk"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Vocabulary & Collocations"
    },

    # --- IDIOMS & EVERYDAY PHRASES (39 questions: en_1837 - en_1875) ---
    {
        "id": "en_1837",
        "question": "What does the idiom 'barking up the wrong tree' mean?",
        "options": ["Pursuing a mistaken line of thought or accusing the wrong person", "Training a hunting hound", "Chopping down old timber"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1838",
        "question": "What does 'beat around the bush' mean?",
        "options": ["Avoid talking about what is important or delay getting to the point", "Trim the garden hedges", "Search for lost animals"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1839",
        "question": "If you are 'caught between a rock and a hard place', what is your predicament?",
        "options": ["Faced with two equally difficult or unpleasant choices", "Trapped in a cave", "Stuck in heavy traffic"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1840",
        "question": "What does 'cry over spilled milk' mean?",
        "options": ["Worry or lament over past misfortunes that cannot be undone", "Complain about food quality", "Apologize repeatedly"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1841",
        "question": "What does 'devil's advocate' mean in a debate?",
        "options": ["One who argues an opposing viewpoint purely for the sake of thorough debate", "A corrupt defense lawyer", "An angry participant"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1842",
        "question": "What does 'fit as a fiddle' mean regarding health?",
        "options": ["In exceptionally good physical health and condition", "Skilled at playing violin", "Suffering mild exhaustion"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1843",
        "question": "What does 'give someone the benefit of the doubt' mean?",
        "options": ["Believe someone's honesty or good intentions when proof is uncertain", "Lend someone money without interest", "Accuse someone without evidence"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1844",
        "question": "What does 'hear through the grapevine' mean?",
        "options": ["Learn news or information through informal rumors or word of mouth", "Listen to audio recordings", "Harvest grapes in vineyards"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1845",
        "question": "What does 'kill two birds with one stone' mean?",
        "options": ["Accomplish two distinct objectives with a single action", "Hunt wildlife with slingshots", "Make an unnecessary error"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1846",
        "question": "What does 'let the cat out of the bag' mean?",
        "options": ["Accidentally reveal a secret", "Adopt a shelter animal", "Start an argument"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1847",
        "question": "If you are 'on cloud nine', what emotional state are you in?",
        "options": ["Extremely joyful and elated", "Deeply depressed", "Anxious about weather"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1848",
        "question": "What does 'piece of cake' mean?",
        "options": ["Something that is very easy to accomplish", "A sweet dessert", "A small fraction of a whole"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1849",
        "question": "What does 'see through rose-tinted glasses' mean?",
        "options": ["View the world in an unrealistically optimistic or idealized light", "Wear tinted sunglasses", "Suffer from eye disease"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1850",
        "question": "What does 'spill your guts' mean in casual slang?",
        "options": ["Confess all private information or secrets completely", "Get food poisoning", "Bleed profusely"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1851",
        "question": "What does 'steal someone's thunder' mean?",
        "options": ["Take credit for someone else's ideas or overshadow their moment", "Cause a loud thunderstorm", "Clap loudly at a concert"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1852",
        "question": "What does 'take with a grain of salt' mean?",
        "options": ["Regard something with skepticism and not take it completely literally", "Season food properly", "Refuse to listen"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1853",
        "question": "What does 'the elephant in the room' refer to?",
        "options": ["An obvious, major problem that everyone ignores because it is uncomfortable to discuss", "A large zoo exhibit", "An overly decorated room"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1854",
        "question": "What does 'throw in the towel' mean?",
        "options": ["Admit defeat or quit a difficult struggle", "Do laundry", "Clean up a spill"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1855",
        "question": "What does 'through thick and thin' mean?",
        "options": ["Under all circumstances, through both good times and difficult times", "Through deep forests", "Only when profitable"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1856",
        "question": "What does 'bite off more than you can chew' mean?",
        "options": ["Take on a commitment or responsibility that is greater than one can handle", "Eat very quickly", "Choke on food"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1857",
        "question": "What does 'cut corners' mean in project management?",
        "options": ["Do something in a perfunctory or cheap way to save time or money, often reducing quality", "Cut geometric shapes", "Take shortcuts on a map"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1858",
        "question": "What does 'burn bridges' mean?",
        "options": ["Permanently destroy relationships or connections, preventing return", "Ignite wooden bridges in war", "Quit a hobby"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1859",
        "question": "What does 'call it a day' mean?",
        "options": ["Stop working on something for the rest of the day", "Name a calendar date", "Start a morning shift"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1860",
        "question": "What does 'a blessing in disguise' mean?",
        "options": ["An apparent misfortune that eventually results in something good", "A secret gift from a friend", "A costume worn at Halloween"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1861",
        "question": "What does 'hit the nail on the head' mean?",
        "options": ["Describe exactly what is causing a situation or state the precise truth", "Hammer construction nails accurately", "Injure one's finger"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1862",
        "question": "What does 'leave no stone unturned' mean?",
        "options": ["Do everything possible and search exhaustively to achieve a goal", "Landscaping a rock garden", "Overturn historical relics"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1863",
        "question": "What does 'miss the boat' mean?",
        "options": ["Miss an opportunity by being too slow to act", "Arrive late at the harbor", "Lose a ferry ticket"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1864",
        "question": "What does 'on the fence' mean regarding a decision?",
        "options": ["Undecided or unable to choose between two sides", "Climbing garden fences", "Guarding private property"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1865",
        "question": "What does 'pull someone's leg' mean?",
        "options": ["Tease or deceive someone playfully as a joke", "Trip someone deliberately", "Massage someone's calf"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1866",
        "question": "What does 'spill the tea' mean in modern slang?",
        "options": ["Share hot gossip or insider information", "Drop a cup of beverage", "Brew herbal leaves"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1867",
        "question": "What does 'straight from the horse's mouth' mean?",
        "options": ["From the most direct, authoritative, and reliable original source", "From veterinary notes", "From animal whispers"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1868",
        "question": "What does 'take the bull by the horns' mean?",
        "options": ["Confront a problem or challenge directly and decisively", "Participate in a rodeo", "Wrestle farm animals"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1869",
        "question": "What does 'the tip of the iceberg' mean?",
        "options": ["A small, evident part of a much larger, concealed problem", "A cold mountain peak", "A nautical hazard in polar seas"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1870",
        "question": "What does 'to turn a blind eye' mean?",
        "options": ["Pretend not to notice something wrong or unlawful", "Lose eyesight gradually", "Close one's eye while aiming"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1871",
        "question": "What does 'up in the air' mean regarding plans?",
        "options": ["Uncertain, unresolved, and yet to be decided", "Traveling on an aircraft", "Floating in a balloon"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1872",
        "question": "What does 'your guess is as good as mine' mean?",
        "options": ["I have no idea or do not know any more than you do", "We both won the guessing contest", "You are totally incorrect"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1873",
        "question": "What does 'burn the candle at both ends' mean?",
        "options": ["Exhaust oneself by working excessively hard and sleeping too little", "Conserve wax during a power cut", "Decorate a candle holder"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1874",
        "question": "What does 'face the music' mean?",
        "options": ["Confront the unpleasant consequences of one's actions", "Listen to an orchestra", "Sing on stage"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Everyday Phrases"
    },
    {
        "id": "en_1875",
        "question": "What does 'water under the bridge' mean?",
        "options": ["Past events or grievances that cannot be altered and should be forgiven or forgotten", "Flooding in river valleys", "Nautical navigation beneath arches"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Everyday Phrases"
    },

    # --- PHRASAL VERBS (32 questions: en_1876 - en_1907) ---
    {
        "id": "en_1876",
        "question": "What does 'bail out' mean in financial bailouts?",
        "options": ["Rescue a person or business from financial ruin", "Jump with a parachute", "Empty water from a boat"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1877",
        "question": "Which phrasal verb means to abandon an agreement or withdraw from an obligation?",
        "options": ["Back out", "Back up", "Back off"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1878",
        "question": "What does 'catch on' mean in 'The new fashion trend caught on quickly'?",
        "options": ["Became popular or widespread", "Caught fire", "Failed commercially"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1879",
        "question": "Which phrasal verb means to understand something after initially being confused?",
        "options": ["Catch on", "Catch up", "Catch out"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1880",
        "question": "What does 'drag on' mean regarding a legal trial?",
        "options": ["Continue tediously for longer than expected", "Pull heavy luggage", "Conclude very quickly"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1881",
        "question": "Which phrasal verb means to gradually reduce in volume until inaudible?",
        "options": ["Fade out", "Fade away", "Fade into"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1882",
        "question": "What does 'give away' mean in 'He gave away the secret before the party'?",
        "options": ["Involuntarily betrayed or revealed", "Donated to charity", "Sold for cash"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1883",
        "question": "Which phrasal verb means to manage to live or cope without something essential?",
        "options": ["Go without", "Go through", "Go under"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1884",
        "question": "What does 'go under' mean when referring to a commercial enterprise?",
        "options": ["Go bankrupt or fail financially", "Operate submarines", "Expand underground"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1885",
        "question": "Which phrasal verb means to delay taking action while waiting for more information?",
        "options": ["Hold off", "Hold up", "Hold out"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1886",
        "question": "What does 'jot down' mean during a phone call?",
        "options": ["Quickly write down a brief note", "Dial telephone numbers", "Hang up abruptly"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1887",
        "question": "Which phrasal verb means to keep pace with rapid progress or trends?",
        "options": ["Keep up with", "Keep down to", "Keep away from"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1888",
        "question": "What does 'kick off' mean in business operations?",
        "options": ["Start or commence an event or project", "Discharge an employee", "Drop football boots"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1889",
        "question": "Which phrasal verb means to discharge workers due to lack of work or economic downturn?",
        "options": ["Lay off", "Lay on", "Lay out"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1890",
        "question": "What does 'lay out' mean in graphic design?",
        "options": ["Arrange or format visual elements systematically", "Lie down on a bed", "Spend money foolishly"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1891",
        "question": "Which phrasal verb means to omit or disregard a candidate on a shortlist?",
        "options": ["Pass over", "Pass out", "Pass through"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1892",
        "question": "What does 'patch up' mean when two friends resolve an argument?",
        "options": ["Repair or mend a damaged relationship", "Apply medical bandages", "Sew torn clothing"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1893",
        "question": "Which phrasal verb means to pay off or settle all debts completely?",
        "options": ["Pay up", "Pay into", "Pay over"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1894",
        "question": "What does 'pipe down' mean in an informal classroom context?",
        "options": ["Be quiet or stop shouting", "Install plumbing pipes", "Blow musical flutes"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1895",
        "question": "Which phrasal verb means to highlight or draw attention to an important fact?",
        "options": ["Point out", "Point off", "Point through"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1896",
        "question": "What does 'pull through' mean when surviving a life-threatening crisis?",
        "options": ["Survive and recover successfully", "Tear through fabric", "Drive past an intersection"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1897",
        "question": "Which phrasal verb means to assemble or construct something from parts?",
        "options": ["Put together", "Put out", "Put away"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1898",
        "question": "What does 'rip off' mean in consumer fraud?",
        "options": ["Overcharge someone extortionately or defraud them", "Tear paper neatly", "Open an envelope"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1899",
        "question": "Which phrasal verb means to cancel or abandon a search because hope is lost?",
        "options": ["Call off", "Call in", "Call out"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1900",
        "question": "What does 'rub off on' mean regarding behavior or habits?",
        "options": ["Transmit or transfer qualities through close association", "Erase pencil marks", "Scrub clean with soap"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1901",
        "question": "Which phrasal verb means to quickly inspect or read through a document?",
        "options": ["Run through", "Run down", "Run in"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1902",
        "question": "What does 'scale back' mean in project expenditure?",
        "options": ["Reduce the extent or budget of a project", "Climb down a ladder", "Weigh goods accurately"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1903",
        "question": "Which phrasal verb means to resolve or disentangle a complicated problem?",
        "options": ["Sort out", "Sort off", "Sort in"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1904",
        "question": "What does 'spruce up' mean when cleaning a room?",
        "options": ["Make something neat, smart, and attractive", "Plant pine trees", "Throw away furniture"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1905",
        "question": "Which phrasal verb means to defend or advocate for someone being criticized?",
        "options": ["Stick up for", "Stick down to", "Stick out of"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1906",
        "question": "What does 'talk down to' mean in communication?",
        "options": ["Speak patronizingly or condescendingly to someone", "Whisper quietly", "Argue loudly"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },
    {
        "id": "en_1907",
        "question": "Which phrasal verb means to exhaust or consume supplies completely?",
        "options": ["Use up", "Use out", "Use off"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Phrasal Verbs"
    },

    # --- SPELLING & PRONUNCIATION (32 questions: en_1908 - en_1939) ---
    {
        "id": "en_1908",
        "question": "Which word is spelled correctly?",
        "options": ["Accompaniment", "Accompanyment", "Acompaniment"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1909",
        "question": "In the word 'asthma', which letters are typically silent or reduced to a glottal stop in standard speech?",
        "options": ["th", "st", "m"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1910",
        "question": "Which word is spelled correctly?",
        "options": ["Bureaucracy", "Beurocracy", "Bureauocracy"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1911",
        "question": "In the word 'champagne', which letter sequence represents the /ʃ/ sound?",
        "options": ["ch", "mp", "gn"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1912",
        "question": "Which word is spelled correctly?",
        "options": ["Chauvinism", "Chauvenism", "Chovanism"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1913",
        "question": "In the word 'column', which letter is silent?",
        "options": ["n", "m", "l"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1914",
        "question": "Which word is spelled correctly?",
        "options": ["Disillusioned", "Disilusioned", "Dissillusioned"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1915",
        "question": "In the word 'fasten', which letter is silent?",
        "options": ["t", "s", "n"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1916",
        "question": "Which word is spelled correctly?",
        "options": ["Guillotine", "Gillotine", "Guillitine"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1917",
        "question": "In the word 'heir', which letter is silent?",
        "options": ["h", "e", "i"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1918",
        "question": "Which word is spelled correctly?",
        "options": ["Inoculate", "Innoculate", "Inocculate"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1919",
        "question": "In the word 'knuckle', which letter is silent?",
        "options": ["k", "n", "c"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1920",
        "question": "Which word is spelled correctly?",
        "options": ["Leukemia", "Leukemea", "Luekemia"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1921",
        "question": "In the word 'mortgage', which letter is silent?",
        "options": ["t", "r", "g"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1922",
        "question": "Which word is spelled correctly?",
        "options": ["Nauseous", "Nautious", "Nausious"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1923",
        "question": "In the word 'pneumatic', which letter is silent?",
        "options": ["p", "n", "u"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1924",
        "question": "Which word is spelled correctly?",
        "options": ["Obeisance", "Obaisance", "Obesance"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1925",
        "question": "In the word 'pseudonym', which letter is silent?",
        "options": ["p", "s", "y"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1926",
        "question": "Which word is spelled correctly?",
        "options": ["Panacea", "Panacia", "Panasea"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1927",
        "question": "In the word 'receipt', which consonant is silent?",
        "options": ["p", "c", "t"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1928",
        "question": "Which word is spelled correctly?",
        "options": ["Reconnaissance", "Reconaisance", "Reconnaiscence"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1929",
        "question": "In the word 'sword', which letter is silent?",
        "options": ["w", "r", "d"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1930",
        "question": "Which word is spelled correctly?",
        "options": ["Surveillance", "Surveilance", "Survaillance"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1931",
        "question": "In the word 'thistle', which letter is silent?",
        "options": ["t (the second t)", "h", "s"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1932",
        "question": "Which word is spelled correctly?",
        "options": ["Unctuous", "Unctious", "Unchious"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1933",
        "question": "In the word 'whistle', which consonant letter is silent?",
        "options": ["t", "h", "w"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1934",
        "question": "Which word is spelled correctly?",
        "options": ["Vengeance", "Vengence", "Vengance"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1935",
        "question": "In the word 'wrestle', which letter is silent?",
        "options": ["w", "r", "s"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1936",
        "question": "Which word is spelled correctly?",
        "options": ["Withhold", "Withold", "With-hold"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1937",
        "question": "In the word 'yacht', which consonants are silent in pronunciation?",
        "options": ["ch", "t", "y"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1938",
        "question": "Which word is spelled correctly?",
        "options": ["Zealous", "Zelous", "Zealouse"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_1939",
        "question": "What is the primary stress syllable in 'controversy' in standard British English (traditional RP)?",
        "options": ["First syllable ('con-')", "Second syllable ('-trov-')", "Third syllable ('-ver-')"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Spelling & Pronunciation"
    },

    # --- GRAMMAR & SYNTAX (31 questions: en_1940 - en_1970) ---
    {
        "id": "en_1940",
        "question": "What is an 'asyndetic coordinate structure' in English syntax?",
        "options": ["Clauses linked together without explicit coordinating conjunctions (e.g. 'I came, I saw, I conquered')", "Clauses connected by multiple repeated conjunctions", "A sentence containing no finite verb"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1941",
        "question": "Which sentence exhibits an asyndetic structure?",
        "options": ["She ran, jumped, swam to the finish line.", "She ran and jumped and swam.", "Although she ran, she lost."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1942",
        "question": "What is a 'polysyndetic coordinate structure' in grammar?",
        "options": ["Clauses joined with multiple conjunctions in close succession (e.g. 'lions and tigers and bears')", "Clauses with no commas", "A subordinate relative clause"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1943",
        "question": "What grammatical role does 'what happened' play in 'What happened remains a mystery'?",
        "options": ["Nominal relative clause functioning as subject", "Adverbial modifier clause", "Relative clause modifying mystery"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1944",
        "question": "Choose the sentence containing an embedded question with correct word order:",
        "options": ["I wonder where they are going.", "I wonder where are they going.", "I wonder where do they go."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1945",
        "question": "What is the function of 'tired and hungry' in 'The hikers returned, tired and hungry'?",
        "options": ["Appositive adjectives (predicative adjuncts)", "Attributive adjectives modifying returned", "Adverb of manner"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1946",
        "question": "Which sentence contains a cleft sentence emphasizing the direct object?",
        "options": ["It was the golden watch that the burglar stole.", "The burglar stole the golden watch.", "The golden watch was stolen by the burglar."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1947",
        "question": "What type of conditional is: 'If he were more careful, he wouldn't have broken the vase'?",
        "options": ["Mixed conditional (present condition with past result)", "Standard second conditional", "Standard third conditional"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1948",
        "question": "What type of conditional is: 'If I hadn't missed the flight, I would be relaxing in Rome now'?",
        "options": ["Mixed conditional (past condition with present result)", "Pure third conditional", "Pure second conditional"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1949",
        "question": "Which case form of the personal pronoun is required in: 'Between you and _____ , the project is failing'?",
        "options": ["me (objective case governed by preposition 'between')", "I (nominative case)", "myself (reflexive)"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1950",
        "question": "What is the term for a noun that only exists in plural form (e.g. 'scissors', 'trousers')?",
        "options": ["Plurale tantum", "Singulare tantum", "Collective noun"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1951",
        "question": "Which noun is a 'plurale tantum' in English?",
        "options": ["Binoculars", "Equipment", "Furniture"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1952",
        "question": "What is an uncountable noun that exists only in singular form (e.g. 'information') termed in linguistics?",
        "options": ["Singulare tantum", "Plurale tantum", "Abstract pronoun"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1953",
        "question": "Choose the correct sentence regarding uncountable nouns:",
        "options": ["Can you give me a piece of advice?", "Can you give me an advice?", "Can you give me advices?"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1954",
        "question": "Which of the following is a non-gradable (absolute) adjective?",
        "options": ["Unique", "Big", "Warm"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1955",
        "question": "Why is 'more unique' traditionally considered a grammatical solecism?",
        "options": ["Because 'unique' is an absolute state meaning one-of-a-kind, admitting no degrees", "Because it requires 'most' instead of 'more'", "Because unique is an adverb"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1956",
        "question": "What part of speech is 'notwithstanding' in 'Notwithstanding the rain, the ceremony continued'?",
        "options": ["Preposition", "Conjunction", "Adverb"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1957",
        "question": "What type of verb is 'dare' in 'How dare you say that'?",
        "options": ["Semi-modal (marginal modal) auxiliary verb", "Full regular lexical verb", "Copular verb"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1958",
        "question": "What is the voice of: 'The stadium was designed by a world-famous architect'?",
        "options": ["Passive voice", "Active voice", "Reflexive voice"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1959",
        "question": "What is the voice of: 'A world-famous architect designed the stadium'?",
        "options": ["Active voice", "Passive voice", "Middle voice"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1960",
        "question": "In 'The door swings easily', what grammatical voice nuance is described by linguistics?",
        "options": ["Middle voice (mediopassive)", "Causative voice", "Passive voice with agent"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1961",
        "question": "Which sentence contains an objective complement?",
        "options": ["The committee declared him guilty.", "The committee praised him warmly.", "The committee gave him an award."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1962",
        "question": "What is the grammatical error in: 'Each of the participants must bring their own equipment' according to strict traditional prescriptivists?",
        "options": ["Pronoun-antecedent agreement clash (singular 'each' with plural 'their')", "Dangling participle", "Split infinitive"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1963",
        "question": "Choose the formal sentence strictly adhering to singular concord:",
        "options": ["Each student must submit his or her assignment by Friday.", "Each student must submit their assignment by Friday.", "All student must submit his assignment by Friday."],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1964",
        "question": "What type of dependent clause begins with 'that' in 'I am confident that we will win'?",
        "options": ["Complement clause to the adjective 'confident'", "Relative adjective clause modifying I", "Adverbial time clause"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1965",
        "question": "Which pronoun case is 'whose' in English grammar?",
        "options": ["Genitive (possessive) case", "Nominative case", "Accusative case"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1966",
        "question": "Choose the correct pronoun: 'The scientist _____ research won the prize will speak tonight.'",
        "options": ["whose", "who's", "whom"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1967",
        "question": "What is the function of 'Having completed the marathon' in 'Having completed the marathon, she drank a bottle of water'?",
        "options": ["Participial phrase functioning as adverbial modifier of time/cause", "Gerund phrase functioning as subject", "Absolute nominative clause"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1968",
        "question": "What error occurs if the subject of a participial clause does not match the subject of the main clause?",
        "options": ["Dangling participle (unattached participle)", "Faulty predication", "Fused sentence"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1969",
        "question": "Choose the grammatically sound sentence without a dangling modifier:",
        "options": ["Walking down the avenue, I saw the majestic cathedral tower.", "Walking down the avenue, the majestic cathedral tower came into view.", "Walking down the avenue, the sun warmed my face."],
        "answer": 0,
        "difficulty": "hard",
        "category": "Grammar & Syntax"
    },
    {
        "id": "en_1970",
        "question": "What is the function of 'whether' in 'I do not know whether to laugh or cry'?",
        "options": ["Interrogative subordinating conjunction introducing an embedded indirect alternative", "Relative pronoun", "Demonstrative adverb"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Grammar & Syntax"
    },

    # --- LITERATURE & RHETORIC (30 questions: en_1971 - en_2000) ---
    {
        "id": "en_1971",
        "question": "Who wrote the classic dystopian novel 'Fahrenheit 451'?",
        "options": ["Ray Bradbury", "Arthur C. Clarke", "Philip K. Dick"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1972",
        "question": "What temperature does the title 'Fahrenheit 451' refer to?",
        "options": ["The temperature at which book paper catches fire and burns", "The surface temperature of Mercury", "The temperature of boiling oil"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1973",
        "question": "Which literary term refers to the deliberate omission of a word or phrase that is easily understood from context?",
        "options": ["Ellipsis", "Anacoluthon", "Chiasmus"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1974",
        "question": "Who wrote 'The Metamorphosis', in which Gregor Samsa wakes up transformed into a monstrous insect?",
        "options": ["Franz Kafka", "Albert Camus", "Thomas Mann"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1975",
        "question": "What philosophical literary genre explores the absurdity of human existence, popularized by Camus and Sartre?",
        "options": ["Existentialism", "Transcendentalism", "Naturalism"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1976",
        "question": "Who wrote 'The Stranger' (L'Étranger)?",
        "options": ["Albert Camus", "Jean-Paul Sartre", "Marcel Proust"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1977",
        "question": "What is an 'oxymoron'?",
        "options": ["A figure of speech pairing two contradictory terms together (e.g. 'bittersweet')", "An elaborate speech at a funeral", "A repetitive grammatical structure"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1978",
        "question": "Which novel by Jane Austen features Elizabeth Bennet and Fitzwilliam Darcy?",
        "options": ["Pride and Prejudice", "Sense and Sensibility", "Emma"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1979",
        "question": "What is an 'allegory' in literature?",
        "options": ["A story, poem, or picture that can be interpreted to reveal a hidden symbolic meaning (often moral or political)", "A direct historical biography", "A short comedic play"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1980",
        "question": "Which novel by George Orwell is a direct allegorical satire of the Russian Revolution and Stalinist totalitarianism?",
        "options": ["Animal Farm", "1984", "Homage to Catalonia"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1981",
        "question": "What is an 'archetype' in literary criticism?",
        "options": ["A universal typical example of a certain person, theme, or motif recurring across global mythologies", "An ancient architectural pillar", "A printing error in an early manuscript"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1982",
        "question": "Who wrote 'The Odyssey' and 'The Iliad'?",
        "options": ["Homer", "Virgil", "Sophocles"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1983",
        "question": "What Latin epic poem was written by Virgil about the Trojan hero who founded Rome?",
        "options": ["The Aeneid", "The Metamorphoses", "The Pharsalia"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1984",
        "question": "What figure of speech represents an object or animal behaving with human feelings (often called the 'pathetic fallacy')?",
        "options": ["Pathetic fallacy (attributing human emotions to nature)", "Bathos", "Irony"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1985",
        "question": "Who coined the literary term 'pathetic fallacy' in 1856?",
        "options": ["John Ruskin", "Matthew Arnold", "Walter Pater"],
        "answer": 0,
        "difficulty": "expert",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1986",
        "question": "What rhetorical scheme transitions abruptly from the sublime or elevated to the ludicrous or trivial?",
        "options": ["Bathos (anticlimax)", "Pathos", "Catharsis"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1987",
        "question": "Who wrote 'The Picture of Dorian Gray'?",
        "options": ["Oscar Wilde", "Bram Stoker", "Robert Louis Stevenson"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1988",
        "question": "What is the central premise of Oscar Wilde's 'The Picture of Dorian Gray'?",
        "options": ["A portrait ages and captures sins while the man remains youthful and beautiful", "A painting comes alive at midnight to commit murders", "An artist loses his sight"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1989",
        "question": "Who wrote 'The Strange Case of Dr Jekyll and Mr Hyde'?",
        "options": ["Robert Louis Stevenson", "H. G. Wells", "Arthur Conan Doyle"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1990",
        "question": "What literary concept describes the dual nature of man (the dark alter ego) as exemplified by Jekyll and Hyde?",
        "options": ["Doppelgänger (the double)", "Hubris", "Catharsis"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1991",
        "question": "What is an 'epiphany' in literature (popularized in modern fiction by James Joyce)?",
        "options": ["A sudden moment of profound revelation, spiritual intuition, or insight", "A comedic misunderstanding", "A dramatic funeral march"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1992",
        "question": "Which modernist short-story collection by James Joyce ends with the masterwork 'The Dead'?",
        "options": ["Dubliners", "Ulysses", "Finnegans Wake"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1993",
        "question": "What is an 'unreliable narrator'?",
        "options": ["A narrator whose credibility is compromised or whose account cannot be trusted blindly", "A narrator who speaks in third person omniscient", "An author who writes under a pseudonym"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1994",
        "question": "Which classic novel is famously narrated by the unreliable narrator Humbert Humbert?",
        "options": ["Lolita by Vladimir Nabokov", "The Catcher in the Rye", "Pale Fire"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1995",
        "question": "Who wrote 'One Hundred Years of Solitude', the masterpiece of magical realism?",
        "options": ["Gabriel García Márquez", "Jorge Luis Borges", "Mario Vargas Llosa"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1996",
        "question": "What is 'magical realism' in world literature?",
        "options": ["A style where realistic narrative and naturalistic technique are combined with surreal dream or fantasy elements treated matter-of-factly", "Stories about wizards and dragons", "Science fiction set in galaxies"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1997",
        "question": "Who wrote 'The Road Not Taken', containing 'Two roads diverged in a yellow wood'?",
        "options": ["Robert Frost", "Walt Whitman", "Emily Dickinson"],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1998",
        "question": "Who was known as the 'Belle of Amherst', writing hundreds of concise, dash-filled poems published posthumously?",
        "options": ["Emily Dickinson", "Sylvia Plath", "Elizabeth Bishop"],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_1999",
        "question": "What poetic term refers to a line of verse that carries over into the next line without end-stop punctuation?",
        "options": ["Enjambment", "Caesura", "Couplet"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Rhetoric"
    },
    {
        "id": "en_2000",
        "question": "What is a metrical pause or break in verse, often occurring in the middle of a line, called?",
        "options": ["Caesura", "Enjambment", "Hemistich"],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Rhetoric"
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
