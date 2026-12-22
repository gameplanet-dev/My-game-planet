import json
import os

ENGLISH_FILE = os.path.join(os.path.dirname(__file__), '..', 'questions', 'languages', 'english.json')

new_questions = [
    # en_0601 to en_0625: Professional Email Etiquette & Diplomatic Phrasing
    {
        "id": "en_0601",
        "question": "In professional email etiquette, what does 'BCC' (Blind Carbon Copy) primarily ensure?",
        "options": [
            "It hides recipients' email addresses from one another to protect their privacy",
            "It automatically marks the email as urgent and confidential",
            "It generates a delivery receipt to notify the sender when read"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0602",
        "question": "Which of the following phrases is the most diplomatic way to soften a direct refusal to a client's request?",
        "options": [
            "While I understand your urgency, we are unfortunately unable to accommodate this request under our current policy.",
            "No, we cannot do that because it completely violates our policy.",
            "You should have known that this kind of request is strictly forbidden."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0603",
        "question": "What is the primary function of an 'I-statement' in assertive interpersonal communication?",
        "options": [
            "To express one's feelings and perspective without putting the other person on the defensive",
            "To emphasize one's superior authority during workplace conflict",
            "To demand immediate obedience from subordinate team members"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0604",
        "question": "Which sentence demonstrates an effective 'I-statement' rather than an accusatory 'You-statement'?",
        "options": [
            "I feel concerned when project updates are delayed because it impacts our client deadlines.",
            "You always submit updates late and ruin the entire project schedule.",
            "You don't care about our deadlines, which is very unprofessional."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0605",
        "question": "In negotiation theory, what does the acronym 'BATNA' stand for?",
        "options": [
            "Best Alternative To a Negotiated Agreement",
            "Business Action To Neutralize Adversaries",
            "Basic Assessment of Trade and Numerical Assets"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0606",
        "question": "Why is knowing your BATNA crucial before entering a high-stakes negotiation?",
        "options": [
            "It gives you a clear threshold to know when to walk away from an unfavorable deal",
            "It guarantees that the counterparty will accept your opening offer immediately",
            "It allows you to bypass all formal contractual paperwork"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0607",
        "question": "What is the core purpose of 'paraphrasing' in active listening?",
        "options": [
            "To restate the speaker's key message in your own words to confirm mutual understanding",
            "To interrupt the speaker before they can finish their sentence",
            "To correct the speaker's grammatical errors during conversation"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0608",
        "question": "Which of the following phrases is an example of active listening reflection?",
        "options": [
            "So, if I'm hearing you correctly, your main priority is ensuring system reliability before expanding features?",
            "I already know what you're trying to say, so let's skip the details.",
            "That doesn't make any sense, let me tell you what actually happened."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0609",
        "question": "What is the 'SBI Feedback Model' widely used in corporate leadership?",
        "options": [
            "Situation - Behavior - Impact: Describing the specific context, observable action, and its result",
            "Speed - Brevity - Intensity: Delivering criticism as fast and intensely as possible",
            "System - Baseline - Improvement: Evaluating code performance metrics"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0610",
        "question": "Which of the following is the most professional subject line for an email requesting a deadline extension?",
        "options": [
            "Request: Deadline Extension for Q3 Financial Report - Project Phoenix",
            "Need more time ASAP!!",
            "Hey, can you read this?"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0611",
        "question": "What does 'tabling a discussion' typically mean in American business meetings?",
        "options": [
            "Postponing consideration of the topic until a later time or meeting",
            "Placing physical printed agendas on the conference table",
            "Immediately voting on and passing the proposed measure"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0612",
        "question": "In British English, what does 'to table an issue' mean (in contrast to American English)?",
        "options": [
            "To submit an issue for immediate discussion or formal consideration",
            "To dismiss and discard the issue permanently",
            "To hide the issue from official meeting minutes"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0613",
        "question": "Which phrase is most effective when you need to interject politely during a crowded meeting?",
        "options": [
            "May I briefly jump in here with a quick clarification?",
            "Be quiet for a second and let me talk!",
            "You have talked enough; now it's my turn."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0614",
        "question": "What is the 'Feedback Sandwich' technique in managerial communication?",
        "options": [
            "Placing constructive criticism between two genuine positive compliments",
            "Offering snacks to employees during difficult performance reviews",
            "Repeating negative feedback three times consecutively for retention"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0615",
        "question": "What is a major potential drawback of the 'Feedback Sandwich' technique?",
        "options": [
            "The recipient may overlook the constructive critique or perceive the praise as insincere",
            "It requires too much legal documentation",
            "It can only be delivered in written format, never verbally"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0616",
        "question": "What does the abbreviation 'EOD' stand for in business deadlines (e.g., 'Please send by Thursday EOD')?",
        "options": [
            "End of Day (typically close of business hours, around 5:00 PM)",
            "Early Online Delivery",
            "Every Other Day"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0617",
        "question": "What does the abbreviation 'COB' mean in professional communications?",
        "options": [
            "Close of Business",
            "Confirmation of Booking",
            "Change of Budget"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0618",
        "question": "In cross-cultural communication, what characterizes a 'high-context culture' (e.g., Japan, Arab cultures)?",
        "options": [
            "Communication relies heavily on subtle nonverbal cues, shared background, and indirect phrasing",
            "Messages are explicit, literal, and all information is explicitly spelled out in words",
            "Written contracts completely supersede interpersonal relationships and trust"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0619",
        "question": "What characterizes a 'low-context culture' (e.g., Germany, USA) in business communication?",
        "options": [
            "Direct, explicit, and concise communication where words carry most of the message",
            "Heavy reliance on hierarchical status and unspoken social hints",
            "Avoidance of explicit deadlines to preserve social harmony"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0620",
        "question": "What is the difference between 'assertive' and 'aggressive' communication?",
        "options": [
            "Assertive communication respects both one's own rights and others', while aggressive communication violates others' boundaries to dominate",
            "Assertive communication is timid and submissive, while aggressive communication is confident",
            "There is no difference; they are exact synonyms in psychology"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0621",
        "question": "Which of the following is a classic example of 'passive-aggressive' communication?",
        "options": [
            "'No, it's totally fine that you didn't help, I guess I'll just stay late and finish your work alone again.'",
            "'I need you to complete section three of the report before tomorrow morning.'",
            "'I feel overwhelmed by the current workload and would appreciate some assistance.'"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0622",
        "question": "In public speaking, what is the 'Rule of Three' (Tricolon)?",
        "options": [
            "Presenting ideas in groups of three because the human brain finds trios more memorable and satisfying",
            "Limiting every presentation to exactly three minutes in total length",
            "Rehearsing a presentation in front of three different audiences before delivery"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0623",
        "question": "Which of the following famous quotes illustrates the 'Rule of Three'?",
        "options": [
            "'Government of the people, by the people, for the people.' (Abraham Lincoln)",
            "'To be or not to be, that is the question.'",
            "'Ask not what your country can do for you.'"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0624",
        "question": "What does 'nonverbal communication' include beyond spoken vocabulary?",
        "options": [
            "Eye contact, posture, facial expressions, tone of voice, gestures, and personal space",
            "Written email grammar and spelling checks only",
            "Digital emojis sent in team chat channels"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0625",
        "question": "What is the psychological term 'mirroring' in rapport-building and negotiation?",
        "options": [
            "Subtly mimicking the posture, tone, or key words of the other person to create unconscious connection and comfort",
            "Holding up a literal mirror to inspect personal attire before a client pitch",
            "Contradicting every statement made by the counterparty"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },

    # en_0626 to en_0650: Conflict Resolution, Public Speaking & Email Etiquette
    {
        "id": "en_0626",
        "question": "What is 'active listening' as opposed to 'passive hearing'?",
        "options": [
            "Fully concentrating, understanding, responding thoughtfully, and retaining what is being communicated",
            "Nodding your head continuously while composing your own reply in your head",
            "Recording an audio conversation without taking notes"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0627",
        "question": "Which question type is most effective for encouraging an open, detailed response during an interview or discovery call?",
        "options": [
            "Open-ended questions (e.g., 'How do you envision the new workflow improving team collaboration?')",
            "Closed-ended questions (e.g., 'Did you read the memo?')",
            "Leading questions (e.g., 'Don't you agree our proposal is obviously the best?')"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0628",
        "question": "Which phrase is best suited for closing an email when you are waiting for the recipient's input?",
        "options": [
            "I look forward to hearing your thoughts on this proposal.",
            "You must respond to this immediately.",
            "Write back now."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0629",
        "question": "In negotiation, what is the 'anchoring effect'?",
        "options": [
            "The cognitive bias where the first initial figure or offer heavily influences all subsequent counteroffers",
            "The physical sensation of being anchored to a conference chair",
            "The formal signing ceremony of a binding international treaty"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0630",
        "question": "What is the best way to handle an emotionally charged customer complaint over the phone?",
        "options": [
            "Acknowledge their frustration with empathy, listen without interruption, and focus on collaborative solutions",
            "Explain repeatedly that the company policy prevents any compensation",
            "Interrupt them immediately to prove they are misunderstanding the contract"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0631",
        "question": "What does the expression 'to clear the air' mean in interpersonal workplace relationships?",
        "options": [
            "To discuss hidden tensions or misunderstandings openly so they can be resolved",
            "To open conference room windows to improve ventilation",
            "To run an air purifier during flu season"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0632",
        "question": "When delivering bad news to a stakeholder via email, what is the recommended structure?",
        "options": [
            "Buffer with context/relationship -> Clear statement of the decision/issue -> Explanation of rationale -> Actionable forward-looking steps",
            "Start with aggressive blame -> Explain why it's not your fault -> End without next steps",
            "Hide the bad news in a small footnote on the final page"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0633",
        "question": "What is 'groupthink' in collaborative team discussions?",
        "options": [
            "A psychological phenomenon where the desire for harmony or conformity results in irrational or dysfunctional decision-making",
            "A successful brainstorming technique where everyone shares bold ideas",
            "A shared database software used to manage meeting notes"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0634",
        "question": "How can a team leader prevent 'groupthink' during strategic planning?",
        "options": [
            "By actively inviting dissenting views, appointing a devil's advocate, and encouraging critical evaluation",
            "By demanding unanimous agreement within the first ten minutes",
            "By reprimanding employees who voice doubts about the strategy"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0635",
        "question": "What is 'cognitive empathy' in communication and conflict resolution?",
        "options": [
            "The ability to understand another person's perspective and mental state intellectually without necessarily feeling their emotions",
            "Feeling overwhelmed by someone else's emotional grief",
            "Pretending to care about a colleague's problem for political gain"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0636",
        "question": "What is the difference between 'empathy' and 'sympathy'?",
        "options": [
            "Empathy involves understanding and sharing another's feelings ('I feel with you'); sympathy is feeling pity or sorrow for them ('I feel for you').",
            "Sympathy requires direct personal experience; empathy is strictly clinical observation.",
            "They are exact synonyms with zero distinction in emotional intelligence."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0637",
        "question": "In presentation design, what does the '10/20/30 Rule' popularized by Guy Kawasaki suggest?",
        "options": [
            "A pitch should have 10 slides, last no more than 20 minutes, and use font size no smaller than 30 points",
            "10 team members, 20 graphics, and 30 bullet points per slide",
            "10 minutes of speaking, 20 minutes of break, and 30 minutes of Q&A"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0638",
        "question": "What is the primary risk of using 'filler words' (e.g., 'um', 'like', 'you know', 'basically') excessively in speeches?",
        "options": [
            "They undermine the speaker's perceived credibility, confidence, and authority",
            "They cause physical damage to microphone audio levels",
            "They violate formal grammar rules in all jurisdictions"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0639",
        "question": "What is an effective vocal technique to replace filler words during public speaking?",
        "options": [
            "Embracing intentional, deliberate pauses to collect thoughts and build suspense",
            "Speaking twice as fast so listeners don't notice the fillers",
            "Coughing lightly whenever a filler word is about to escape"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0640",
        "question": "What does 'managing up' mean in organizational communication?",
        "options": [
            "Developing a productive, collaborative working relationship with one's manager by understanding their priorities and working style",
            "Attempting to undermine senior leadership to take their job",
            "Filing anonymous complaints against executives"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0641",
        "question": "Which email sign-off is considered the most formal and appropriate for traditional business correspondence?",
        "options": [
            "Sincerely,",
            "Cheers,",
            "Later,"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0642",
        "question": "When should 'Reply All' be avoided in corporate email threads?",
        "options": [
            "When the response is only relevant to the sender, such as 'Thanks!' or 'Will do!'",
            "When sharing an urgent company-wide safety announcement",
            "When providing an update that all 20 committee members specifically requested"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0643",
        "question": "What does the phrase 'to manage expectations' mean in client communications?",
        "options": [
            "To communicate realistically about timelines, deliverables, and potential constraints so the client isn't disappointed later",
            "To promise extraordinary results knowing they cannot be delivered",
            "To ignore customer inquiries until the product is finished"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0644",
        "question": "What is the 'Seven Cs of Communication' framework designed to ensure?",
        "options": [
            "That messages are Clear, Concise, Concrete, Correct, Coherent, Complete, and Courteous",
            "That conversations last no longer than seven minutes per topic",
            "That every business letter includes seven separate paragraphs"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0645",
        "question": "Which of the following phrases is the best example of 'concise' writing?",
        "options": [
            "Please review the attached invoice.",
            "I am writing this email to kindly request that you take a few moments to review the invoice that has been attached hereto.",
            "Owing to the fact that an invoice is attached, it would be appreciated if review occurs."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0646",
        "question": "What is 'tact' in diplomacy and communication?",
        "options": [
            "Sensitivity and skill in dealing with others or with difficult issues without offending anyone",
            "Speaking with extreme loudness to command attention",
            "Deliberately avoiding all meetings with critical clients"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0647",
        "question": "Which sentence demonstrates the most tactful way to inform someone they made an error?",
        "options": [
            "It looks like there might be a slight discrepancy on page four; could we double-check these numbers together?",
            "You made an obvious mistake on page four and completely messed up the calculation.",
            "Didn't you bother checking page four before sending this?"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0648",
        "question": "What does 'tone of voice' in written communication refer to?",
        "options": [
            "The attitude, mood, or personality conveyed through word choice, sentence structure, and punctuation",
            "The literal acoustic volume when reading an email aloud",
            "The specific audio font used in screen reader software"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0649",
        "question": "Why can ALL-CAPS text (e.g., 'PLEASE SUBMIT THIS NOW') be detrimental in written communication?",
        "options": [
            "It is universally perceived in digital communication as shouting, hostile, or aggressive",
            "It makes the email file size twice as heavy to transmit",
            "It automatically redirects the email to the spam folder"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0650",
        "question": "In negotiation, what is a 'win-win' outcome (integrative bargaining)?",
        "options": [
            "A collaborative agreement where both parties achieve satisfactory gains and long-term value",
            "One party taking 100% of the profits while the other is forced out of business",
            "Both parties walking away with zero agreement after days of arguing"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },

    # en_0651 to en_0675: Persuasion, Meeting Leadership & Intercultural Competence
    {
        "id": "en_0651",
        "question": "What are Aristotle's three classical modes of persuasion in rhetoric?",
        "options": [
            "Ethos (credibility), Pathos (emotion), and Logos (logic/reasoning)",
            "Chaos, Chronos, and Cosmos",
            "Thesis, Antithesis, and Synthesis"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0652",
        "question": "How does a speaker establish 'Ethos' when presenting to an audience?",
        "options": [
            "By demonstrating expertise, trustworthy character, credentials, and moral integrity",
            "By sharing emotionally wrenching personal tragedies",
            "By presenting mathematical equations on every slide"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0653",
        "question": "How does a speaker leverage 'Logos' in business proposals?",
        "options": [
            "By presenting sound logic, empirical data, verifiable facts, and structured reasoning",
            "By offering luxury gifts to committee members",
            "By raising their voice during the conclusion"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0654",
        "question": "What is the 'Elevator Pitch' in commercial communication?",
        "options": [
            "A succinct, persuasive speech that conveys the essence of a product, service, or idea in 30 to 60 seconds",
            "A technical presentation on vertical elevator engineering mechanics",
            "A speech delivered exclusively in high-rise hotel lobbies"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0655",
        "question": "What is the primary role of a meeting facilitator?",
        "options": [
            "To guide discussion, ensure equal participation, keep to the agenda, and summarize decisions",
            "To dominate the conversation and make all final executive decisions personally",
            "To take attendance and transcribe every spoken word verbatim"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0656",
        "question": "Which phrase is most effective for refocusing a meeting that has wandered off-topic?",
        "options": [
            "Those are interesting points, but let's steer our focus back to our primary agenda item for today.",
            "Stop talking about that right now, it's totally irrelevant.",
            "You are wasting everyone's time with this side topic."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0657",
        "question": "In negotiation, what is 'concession trading'?",
        "options": [
            "Giving up something of low value to you that is of high value to the other party in exchange for a crucial concession",
            "Surrendering all contract terms unconditionally to avoid conflict",
            "Refusing to make any modifications to the initial price"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0658",
        "question": "Which of the following demonstrates strategic conditional concession phrasing?",
        "options": [
            "If you can commit to a two-year contract, we can offer a 15% discount on licensing fees.",
            "We will give you a 15% discount because we really need this deal.",
            "Take the 15% discount or we walk away."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0659",
        "question": "What is 'hedging' in professional and academic English?",
        "options": [
            "Using cautious, tentative language (e.g., 'appears to', 'suggests', 'tends to') to avoid overgeneralization",
            "Trimming decorative bushes around an office building",
            "Refusing to answer email queries within 48 hours"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0660",
        "question": "Which sentence demonstrates effective academic hedging?",
        "options": [
            "The experimental results suggest a potential correlation between sleep deprivation and cognitive decline.",
            "The experimental results prove 100% beyond any doubt that sleep deprivation destroys the brain.",
            "Sleep deprivation always causes instant brain failure."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0661",
        "question": "What is the psychological concept of the 'Spotlight Effect' in public speaking anxiety?",
        "options": [
            "The tendency to overestimate how much other people notice and evaluate our minor mistakes or nervousness",
            "The physical blinding effect of stage lighting on a presenter",
            "A theatre technique using spotlight beams to illuminate actors"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0662",
        "question": "How can understanding the 'Spotlight Effect' help relieve presentation anxiety?",
        "options": [
            "Realizing that the audience is focused on the content and barely notices your minor slips or trembling",
            "Wearing dark sunglasses while giving a keynote speech",
            "Turning off the room lights completely during slides"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0663",
        "question": "What is 'microaggression' in workplace communication?",
        "options": [
            "Subtle, indirect, or unintentional comments or actions that express bias or prejudice against marginalized groups",
            "A violent physical assault in an office corridor",
            "A software bug causing microscopic display distortions"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0664",
        "question": "What does 'closing the loop' mean in project management communication?",
        "options": [
            "Following up to confirm that an open task, inquiry, or issue has been fully resolved and all parties are informed",
            "Shutting down a computer programming while-loop",
            "Ending a conference call abruptly without saying goodbye"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0665",
        "question": "What is 'call-and-response' in rhetoric and speeches?",
        "options": [
            "A dynamic interaction where a speaker prompts the audience and the audience responds collectively",
            "A telemarketing strategy using automated phone trees",
            "An exchange of formal diplomatic cables between embassies"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0666",
        "question": "What is the purpose of an 'Action Item' list at the conclusion of a business meeting?",
        "options": [
            "To assign specific tasks, owners, and concrete deadlines (Who does What by When)",
            "To list catering food preferences for the upcoming meeting",
            "To critique employees who arrived five minutes late"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0667",
        "question": "Which of the following is the most professional way to disagree with a colleague's proposal in a meeting?",
        "options": [
            "I see the value in that approach, but I have a few concerns regarding its feasibility under our current budget.",
            "That's a terrible idea and will obviously bankrupt the department.",
            "Whoever came up with that plan has no idea how our company works."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0668",
        "question": "What does the phrase 'to take something offline' mean in a virtual or physical meeting?",
        "options": [
            "To discuss a specific detailed topic separately outside the main meeting with only the relevant individuals",
            "To disconnect the Wi-Fi router immediately",
            "To delete all recorded notes from the cloud drive"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0669",
        "question": "What is 'proxemics' in nonverbal communication?",
        "options": [
            "The study of how people use and perceive interpersonal physical space and distance during interactions",
            "The scientific study of vocal pitch modulation",
            "The historical analysis of ancient handwriting scripts"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0670",
        "question": "What does 'kinesics' study in interpersonal interaction?",
        "options": [
            "Body language, gestures, facial expressions, and movement during communication",
            "The kinetic energy produced by motorized sports cars",
            "The speed of spoken syllables per second"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0671",
        "question": "In cross-cultural communication, why can the 'thumbs-up' gesture lead to serious misunderstanding?",
        "options": [
            "While positive in Western cultures, it is considered deeply offensive and vulgar in parts of the Middle East and West Africa",
            "It is universally understood as a declaration of bankruptcy",
            "It is a secret signal used only by air traffic controllers"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0672",
        "question": "What does 'bandwidth' mean in modern colloquial workplace communication (e.g., 'I don't have the bandwidth for this project')?",
        "options": [
            "Personal time, mental capacity, or energy to take on additional work",
            "The internet speed of the office local area network",
            "The volume range of a telephone loudspeaker"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0673",
        "question": "What is the 'Johari Window' model used for in organizational communication and psychology?",
        "options": [
            "Enhancing self-awareness and mutual understanding between individuals in a group through four quadrants of knowledge",
            "Designing window architecture in corporate headquarters",
            "Managing financial accounting software across four fiscal quarters"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0674",
        "question": "What are the four quadrants of the 'Johari Window'?",
        "options": [
            "Open Area, Blind Spot, Hidden Area (Facade), and Unknown Area",
            "North, South, East, and West",
            "Input, Processing, Output, and Feedback"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0675",
        "question": "What is the 'Blind Spot' quadrant in the Johari Window?",
        "options": [
            "Things known to others about you, but unknown to yourself",
            "Things known only to you, but hidden from others",
            "Things unknown to both yourself and others"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },

    # en_0676 to en_0700: Advanced Negotiation, Elevator Pitch & Everyday Idioms
    {
        "id": "en_0676",
        "question": "What is 'confirmation bias' and how does it hinder effective communication?",
        "options": [
            "The tendency to search for, interpret, and recall information in a way that confirms prior beliefs while ignoring contrary evidence",
            "The practice of sending confirmation emails after every phone call",
            "A legal obligation to confirm contracts in writing"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0677",
        "question": "What does the idiom 'to play one's cards close to one's chest' mean?",
        "options": [
            "To keep one's plans, intentions, or information secret and confidential",
            "To hold physical playing cards awkwardly against one's sweater",
            "To display one's feelings openly with complete transparency"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0678",
        "question": "What is 're-framing' in conflict mediation?",
        "options": [
            "Restating a conflict or issue from a neutral, constructive perspective focused on underlying interests rather than hostile positions",
            "Replacing picture frames on office walls during renovation",
            "Filing a fresh legal lawsuit against an opponent"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0679",
        "question": "Which of the following is an example of effective re-framing?",
        "options": [
            "Changing 'You are being unreasonable about the price' to 'It sounds like budget predictability is your top priority.'",
            "Changing 'I don't like your design' to 'Your design is the ugliest thing I've seen.'",
            "Changing 'We need more time' to 'You should have finished this yesterday.'"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0680",
        "question": "What is the 'Iron Triangle' (Triple Constraint) concept in project communication?",
        "options": [
            "Scope, Time, and Cost (improving one constraint inevitably impacts at least one of the other two)",
            "Marketing, Sales, and Distribution",
            "Leadership, Strategy, and Accounting"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0681",
        "question": "What does the expression 'to build bridges' mean in workplace relations?",
        "options": [
            "To foster friendly relationships, collaboration, and mutual understanding between different teams or groups",
            "To construct civil engineering infrastructure across waterways",
            "To demolish old departmental rivalries by firing dissidents"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0682",
        "question": "What is 'nonviolent communication' (NVC) founded on by Marshall Rosenberg?",
        "options": [
            "Observations, Feelings, Needs, and Requests (expressing oneself honestly and listening empathetically without blame)",
            "Strict non-engagement and refusal to talk to opponents",
            "Signing binding arbitration agreements before mediation"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0683",
        "question": "Which of the following represents a clear NVC 'Observation' without moral evaluation?",
        "options": [
            "'During the last three meetings, you arrived ten minutes after our scheduled start time.'",
            "'You are always lazy and never care about our morning meetings.'",
            "'You are deliberately disrespecting my time.'"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0684",
        "question": "What is the meaning of the idiom 'to read the room'?",
        "options": [
            "To perceive and understand the subtle emotional atmosphere, mood, and opinions of people in a room before speaking",
            "To inspect the library inventory in an academic hall",
            "To check the room temperature using an electronic thermometer"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0685",
        "question": "What does 'on the same page' mean in team communication?",
        "options": [
            "Having a shared understanding, agreement, and alignment on facts and objectives",
            "Reading from the exact same physical page of a novel",
            "Publishing articles on the same webpage"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0686",
        "question": "What is 'elevator pitch' delivery typically evaluated on?",
        "options": [
            "Clarity, hook (engagement), problem/solution explanation, and a clear call to action",
            "Speaking continuously without breathing for two minutes",
            "Using as many technical acronyms as possible to sound intelligent"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0687",
        "question": "What does the idiom 'to smooth ruffled feathers' mean?",
        "options": [
            "To soothe, pacify, or calm someone who is upset, offended, or irritated",
            "To groom ornamental birds before an exhibition",
            "To dust off a luxury winter jacket"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0688",
        "question": "Which phrase is the most respectful way to decline a phone call when busy?",
        "options": [
            "I'm currently in a client meeting; may I call you back at 3:00 PM?",
            "Stop calling me right now, I'm busy.",
            "Can't talk. Bye."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0689",
        "question": "What is 'social proof' in persuasive communication (from Robert Cialdini's Influence)?",
        "options": [
            "The tendency for people to look to the actions and behaviors of others to guide their own decisions",
            "Providing a driver's license at a security gate",
            "Posting photographs on social networking sites"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0690",
        "question": "Which of the following is an example of 'social proof' in business communication?",
        "options": [
            "'Over 10,000 businesses worldwide trust our platform to secure their data.'",
            "'Our software is written in modern programming languages.'",
            "'Please purchase our software because we worked hard on it.'"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0691",
        "question": "What is the 'scarcity principle' in persuasive marketing communication?",
        "options": [
            "People value things more when they perceive them to be rare, limited in supply, or running out of time",
            "Offering unlimited free merchandise permanently",
            "Disclosing full financial balance sheets to the public"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0692",
        "question": "What does the expression 'to have a heart-to-heart' mean?",
        "options": [
            "To have a candid, deeply sincere, and intimate personal conversation with someone",
            "To undergo a medical cardiology consultation",
            "To participate in an intense cardiac exercise workout"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0693",
        "question": "In written customer support, why is 'positive phrasing' preferred over 'negative phrasing'?",
        "options": [
            "It emphasizes what CAN be done rather than what CANNOT be done, leaving a constructive impression",
            "It eliminates all refund policies automatically",
            "It allows support agents to avoid resolving technical bugs"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0694",
        "question": "Which sentence demonstrates effective 'positive phrasing' in customer service?",
        "options": [
            "'Your order will be ready for pickup as soon as the stock arrives on Tuesday.'",
            "'You can't get your order until Tuesday because we don't have it in stock.'",
            "'It's impossible to fulfill this right now, so stop calling until Tuesday.'"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0695",
        "question": "What does the phrase 'to touch base' mean in professional English?",
        "options": [
            "To briefly contact someone or meet quickly to exchange information or get an update",
            "To slide into a base in baseball",
            "To visit a company's physical headquarters in person"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0696",
        "question": "What is 'reciprocity' in interpersonal communication and negotiation?",
        "options": [
            "The human tendency to want to return a favor, concession, or kind gesture when someone provides one first",
            "The legal requirement to file tax returns annually",
            "Repeating someone's words in reverse alphabetical order"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0697",
        "question": "What does the idiom 'to speak with one voice' mean for an organization?",
        "options": [
            "To present a consistent, unified, and coherent message without public contradiction among members",
            "To have only one individual speak through a megaphone",
            "To sing in unison in a choral ensemble"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0698",
        "question": "What does 'elevator speech' or 'hook' mean in presentation design?",
        "options": [
            "A compelling opening statement, story, or question designed to immediately capture the audience's attention",
            "A physical metal hook used to display visual posters",
            "A concluding warning delivered at the end of an audit"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0699",
        "question": "Which phrase is the most effective way to thank a business client for their partnership during a renewal call?",
        "options": [
            "We deeply value your ongoing trust and partnership, and we look forward to achieving even greater milestones together.",
            "Thanks for the money this year, keep paying next year too.",
            "You were a decent client, hope you don't cancel."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0700",
        "question": "What does 'closing remarks' mean in formal presentations and ceremonies?",
        "options": [
            "The final summary statements made at the end of a conference or speech to conclude the event gracefully",
            "Shutting down the physical conference hall doors at sunset",
            "A private whisper shared between two panelists"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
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
