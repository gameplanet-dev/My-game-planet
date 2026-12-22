import json
import os

ENGLISH_FILE = os.path.join(os.path.dirname(__file__), '..', 'questions', 'languages', 'english.json')

new_questions = [
    # en_0701 to en_0725: Crisis Communication & Media Spokesperson Skills
    {
        "id": "en_0701",
        "question": "In crisis communication, why should spokespeople strictly avoid saying 'No comment'?",
        "options": [
            "It sounds like an admission of guilt, evasiveness, or that the company has something to hide",
            "It is a legally binding statement of criminal liability",
            "It causes news broadcasts to cut their video feeds immediately"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0702",
        "question": "What is the 'Bridging Technique' in media interviews and crisis PR?",
        "options": [
            "Acknowledging a difficult or hostile question and smoothly transitioning to your key core message (e.g., 'Yes, but the real issue here is...')",
            "Physically walking across a suspension bridge during a television interview",
            "Building rapport by asking the reporter about their family"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0703",
        "question": "Which of the following phrases is a classic example of a 'bridging statement'?",
        "options": [
            "'I understand that concern, and what is most important to emphasize is our immediate safety response.'",
            "'That is a stupid question and I refuse to answer it.'",
            "'I don't know anything about that, go ask someone else.'"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0704",
        "question": "In professional asynchronous communication, when is a quick real-time call preferred over a long email thread?",
        "options": [
            "When resolving complex, emotionally sensitive conflicts or when an email thread exceeds multiple confusing back-and-forths",
            "When sharing routine daily status updates that require no immediate action",
            "When sending signed PDF invoices to clients"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0705",
        "question": "How should an engineer or technical specialist explain a complex algorithm to non-technical executives?",
        "options": [
            "Use relatable real-world analogies, focus on business value and user outcomes, and minimize obscure acronyms",
            "Read code line-by-line from the terminal to show technical rigor",
            "Assume the executives understand advanced algorithmic calculus"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0706",
        "question": "What does the communication principle 'ELI5' mean in informal knowledge sharing?",
        "options": [
            "'Explain Like I'm 5'—explaining complex concepts in simple, accessible, everyday language",
            "Electronic Ledger of International Financial Standards",
            "Early Literacy Instruction for Grade 5"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0707",
        "question": "What is 'scope creep' in project management and how should it be communicated?",
        "options": [
            "Uncontrolled growth in project requirements without adjustments to time or budget; communicated by setting clear boundaries and documenting new ideas for future releases",
            "A software virus that slowly deletes project files",
            "An employee quietly leaving their desk before quitting time"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0708",
        "question": "Which sentence demonstrates the most professional way to handle a client's mid-project feature request that exceeds the contract scope?",
        "options": [
            "That sounds like a fantastic feature! Let's document it as a priority for Phase 2, or discuss adjusting the current timeline and budget to include it now.",
            "We can't do that. You didn't pay for it in the contract.",
            "You are constantly asking for extra free work and it's ruining our project."
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0709",
        "question": "How can you decline an extra workload request professionally without damaging team relations?",
        "options": [
            "I would love to help, but given my current commitments to Project Alpha, I wouldn't be able to give this the quality it deserves. Could we look at reprioritizing with our manager?",
            "No way, I already do twice as much work as anyone else on this team.",
            "Ask someone else, I'm too busy."
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0710",
        "question": "What is 'executive presence' in leadership communication?",
        "options": [
            "The ability to project confidence, poise under pressure, authenticity, and clear decisiveness that inspires trust in others",
            "Sitting at the physical head of every conference table",
            "Having an executive corner office on the top floor of a skyscraper"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0711",
        "question": "What is 'uptalk' (high-rising terminal) in vocal communication?",
        "options": [
            "Ending declarative statements with a rising intonation, which makes assertions sound like hesitant questions",
            "Shouting loudly across a noisy conference room",
            "Using technical vocabulary exclusively"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0712",
        "question": "Why is 'uptalk' often criticized in executive and persuasive speaking?",
        "options": [
            "It can convey uncertainty, self-doubt, or a need for external validation rather than authority and conviction",
            "It causes permanent vocal cord fatigue",
            "It violates international broadcast standards"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0713",
        "question": "What is 'vocal fry' in speech mechanics?",
        "options": [
            "A low, creaky, vibrating sound produced by loose vocal cords when speaking at the lowest vocal register",
            "A dry throat caused by excessive air conditioning",
            "Singing in a high falsetto pitch"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0714",
        "question": "What should a presenter do when asked a question during Q&A to which they genuinely do not know the answer?",
        "options": [
            "Acknowledge it honestly: 'I don't have that specific data on hand, but I will investigate and follow up with you by tomorrow.'",
            "Fabricate an answer with confidence and hope nobody checks the facts",
            "Pretend they didn't hear the question and ask for the next hand"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0715",
        "question": "What is the 'PAS framework' widely used in copywriting and persuasive presentations?",
        "options": [
            "Problem - Agitation - Solution: Identify the user's pain, highlight its consequences, and present your solution",
            "Plan - Analyze - Sell: Draft contracts before pitching",
            "Price - Account - Settle: Managing financial disputes"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0716",
        "question": "In one-on-one leadership meetings (1-on-1s), what is the primary purpose of 'coaching questions'?",
        "options": [
            "To empower team members to discover solutions and develop problem-solving skills rather than simply dictating answers",
            "To interrogate employees about their daily restroom breaks",
            "To quiz team members on company policy handbooks"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0717",
        "question": "Which of the following is an effective open-ended coaching question for a 1-on-1?",
        "options": [
            "'What roadblocks are currently slowing your progress, and how can I best support you in clearing them?'",
            "'Did you finish your assigned tasks today, yes or no?'",
            "'Why are you always complaining about the work?'"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0718",
        "question": "What is 'psychological safety' in high-performing team communication (identified by Google's Project Aristotle)?",
        "options": [
            "A shared belief held by members of a team that the team is safe for interpersonal risk-taking and admitting mistakes",
            "Having security guards stationed outside meeting rooms",
            "Requiring all employees to pass psychological fitness exams"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0719",
        "question": "How can a team manager foster 'psychological safety'?",
        "options": [
            "By openly acknowledging their own mistakes, thanking people who voice constructive dissent, and treating failures as learning opportunities",
            "By punishing employees whenever an experiment fails",
            "By mandating that all team members agree with leadership decisions without debate"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0720",
        "question": "What is the 'Fundamental Attribution Error' and how does it distort conflict resolution?",
        "options": [
            "The tendency to attribute others' mistakes to their character (e.g., 'they are lazy') while attributing our own mistakes to external circumstances (e.g., 'traffic was bad')",
            "An accounting error that leads to budget deficits",
            "A misattribution of a famous literary quote to the wrong author"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0721",
        "question": "What does the expression 'to nip something in the bud' mean in workplace relationship management?",
        "options": [
            "To address and stop a potential problem or conflict early before it grows larger and harder to manage",
            "To prune ornamental rose bushes in an office courtyard",
            "To end a business contract after five successful years"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0722",
        "question": "In public speaking, what does 'purposeful movement' on stage involve?",
        "options": [
            "Moving intentionally to transition between main points or engage different audience sections, rather than pacing aimlessly",
            "Pacing back and forth rapidly to burn nervous energy",
            "Standing completely motionless like a statue throughout a 45-minute speech"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0723",
        "question": "What is 'executive summary' writing and why is it vital in corporate reports?",
        "options": [
            "A concise overview of a report's key findings, conclusions, and recommended actions, enabling busy decision-makers to grasp the core points rapidly",
            "A biography of the chief executive officer attached to an annual report",
            "A legal disclaimer warning against copyright infringement"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0724",
        "question": "Where should the executive summary be placed in a formal business report?",
        "options": [
            "At the very beginning, immediately following the table of contents",
            "In the appendix at the very back of the binder",
            "Inside the middle of the financial spreadsheet data"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0725",
        "question": "What is 'imposter syndrome' and how does it manifest in professional communication?",
        "options": [
            "The internal psychological experience of believing that you are not as competent as others perceive you to be, often leading to reluctance to speak up or share ideas",
            "A deliberate fraudulent scheme to impersonate a corporate director",
            "A medical amnesia where one forgets their career history"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },

    # en_0726 to en_0750: Cross-Cultural Nuance, Assertiveness & Remote Communication
    {
        "id": "en_0726",
        "question": "In virtual video conferencing etiquette, where should you look to create direct eye contact with remote participants?",
        "options": [
            "Directly into the computer camera lens, rather than at the faces on your screen",
            "At your own video preview thumbnail in the bottom corner",
            "Out of the window to keep your eyes relaxed"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0727",
        "question": "What is 'mute etiquette' in large online meetings?",
        "options": [
            "Keeping your microphone muted whenever you are not actively speaking to eliminate background noise and feedback",
            "Muting the meeting organizer whenever they speak for too long",
            "Refusing to speak in meetings unless directly asked a question"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0728",
        "question": "What does the idiom 'to call a spade a spade' mean in straightforward communication?",
        "options": [
            "To speak frankly and directly about something, even if it is unpleasant or blunt",
            "To name gardening tools by their proper botanical terms",
            "To play card games according to strict traditional rules"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0729",
        "question": "What is 'cognitive dissonance' in persuasive communication?",
        "options": [
            "The mental discomfort experienced by a person who holds two or more contradictory beliefs, ideas, or values",
            "An auditory ringing in the ears during loud speeches",
            "The inability to remember names after a conference"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0730",
        "question": "How do skilled communicators address 'cognitive dissonance' in their audiences?",
        "options": [
            "By acknowledging existing beliefs respectfully and guiding the audience gradually toward a new, coherent perspective that resolves the contradiction",
            "By aggressively mocking their current beliefs",
            "By pretending that no contradictory evidence exists"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0731",
        "question": "What is the primary function of an 'icebreaker' at the start of a workshop or team retreat?",
        "options": [
            "To ease social tension, encourage participation, and help participants get to know one another in an informal setting",
            "To serve chilled beverages to attendees",
            "To test participants' knowledge under timed pressure"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0732",
        "question": "What does 'elevator statement' or 'value proposition' mean for a personal brand?",
        "options": [
            "A clear, concise summary of the unique value, skills, and solutions you bring to an organization or client",
            "A calculation of one's total net financial assets",
            "A recommendation letter written by an executive"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0733",
        "question": "Which of the following phrases is the most assertive response to being constantly interrupted?",
        "options": [
            "'Please allow me to finish my thought, and then I would be glad to hear your perspective.'",
            "'Shut up, I'm talking!'",
            "(Staying silent and abandoning the conversation entirely)"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0734",
        "question": "What is 'the MUM effect' in organizational communication hierarchy?",
        "options": [
            "The tendency for subordinates to withhold or soften negative information and bad news when reporting upward to leaders",
            "A policy encouraging maternity leave discussions",
            "The practice of calling mothers on Mother's Day"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0735",
        "question": "How can leadership counteract 'the MUM effect'?",
        "options": [
            "By rewarding transparency, never 'shooting the messenger', and actively soliciting early warnings of risks",
            "By punishing anyone who delivers bad news in executive meetings",
            "By banning all informal conversations between departments"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0736",
        "question": "What does the expression 'to keep someone in the loop' mean?",
        "options": [
            "To keep someone updated, informed, and involved in ongoing communications or decisions",
            "To trap someone in an infinite recurring cycle",
            "To tie a knot securely around a shipment"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0737",
        "question": "What is the meaning of the idiom 'to play hardball' in business negotiations?",
        "options": [
            "To act forcefully, uncompromisingly, and aggressively to get what one wants",
            "To play competitive baseball on a professional diamond",
            "To sign a contract with a sports entertainment franchise"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0738",
        "question": "What is 'the Halo Effect' in interpersonal appraisal?",
        "options": [
            "The cognitive bias where an overall positive impression of a person in one area (e.g., appearance or charm) positively influences evaluations of their other traits (e.g., intelligence)",
            "A circular optical aura seen around bright stage spotlights",
            "A religious blessing granted to corporate charities"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0739",
        "question": "What is the opposite of the 'Halo Effect', where a single negative trait leads to an overall negative judgment?",
        "options": [
            "The Horns Effect (or Devil Effect)",
            "The Shadow Effect",
            "The Mirror Effect"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0740",
        "question": "What is 'storytelling' used for in corporate leadership?",
        "options": [
            "To make strategic visions, company values, and complex data memorable, inspiring, and emotionally resonant for employees and stakeholders",
            "To distract employees from financial deficits by reading fairy tales",
            "To replace formal accounting ledgers with fictional stories"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0741",
        "question": "What are the three core structural acts in classical dramatic storytelling?",
        "options": [
            "Act I: Setup / Inciting Incident -> Act II: Confrontation / Rising Action -> Act III: Climax / Resolution",
            "Prologue, Monologue, and Epilogue only",
            "Discount, Negotiation, and Payment"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literary Devices"
    },
    {
        "id": "en_0742",
        "question": "What does 'managing conflict constructively' mean in team communication?",
        "options": [
            "Focusing on the problem and underlying interests rather than attacking personalities, and seeking mutually beneficial solutions",
            "Suppressing all disagreements immediately so no one feels uncomfortable",
            "Encouraging personal shouting matches to vent emotions"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0743",
        "question": "What does the expression 'to have someone's ear' mean?",
        "options": [
            "To have someone's trust, favorable attention, and willingness to listen to your advice",
            "To whisper gossip into an unsuspecting listener's ear",
            "To perform an audiological examination"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0744",
        "question": "What is 'the curse of knowledge' in technical communication?",
        "options": [
            "The cognitive difficulty that experts have in imagining what it is like for a beginner not to know what they know, leading to overly complex explanations",
            "A medieval folklore superstition about cursed library books",
            "A legal penalty for disclosing proprietary company secrets"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0745",
        "question": "How can technical writers overcome 'the curse of knowledge'?",
        "options": [
            "By testing documentation with actual novice users, using clear definitions, and avoiding unintroduced jargon",
            "By adding more advanced mathematical proofs to early chapters",
            "By writing user manuals exclusively in bullet points"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0746",
        "question": "What does the idiom 'to bring something to the table' mean in business and career discussions?",
        "options": [
            "To contribute a useful skill, asset, insight, or resource to a team or negotiation",
            "To serve food at a formal corporate banquet",
            "To clear documents off a conference table after a meeting"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0747",
        "question": "What is 'active empathic listening' during an emotional workplace crisis?",
        "options": [
            "Listening without judgment, validating the speaker's emotional experience, and resisting the urge to offer quick unsolicited fixes",
            "Immediately telling the speaker how your own problems are much worse",
            "Offering financial loans to the distressed employee"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0748",
        "question": "Which phrase is an example of emotional validation in communication?",
        "options": [
            "'It completely makes sense that you would feel frustrated given how suddenly the project specifications changed.'",
            "'You're overreacting, it's really not that big of a deal.'",
            "'Cheer up, at least you still have a job.'"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0749",
        "question": "What does the phrase 'to leave money on the table' mean in negotiation?",
        "options": [
            "To settle for a deal without claiming all the potential value, gains, or concessions that were available",
            "To leave cash tips for restaurant waitstaff after a business lunch",
            "To lose currency out of a torn briefcase"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0750",
        "question": "What does the idiom 'to throw one's weight around' describe in office politics?",
        "options": [
            "Using one's position, power, or influence aggressively or arrogantly to bully others",
            "Exercising vigorously in a corporate gym facility",
            "Weighing heavy freight packages before dispatch"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },

    # en_0751 to en_0775: Pitching, Cross-Functional Alignment & Difficult Feedback
    {
        "id": "en_0751",
        "question": "What is the 'Pyramid Principle' in executive business communication (developed by Barbara Minto at McKinsey)?",
        "options": [
            "Stating the core conclusion/recommendation first (BLUF: Bottom Line Up Front), followed by supporting arguments grouped logically",
            "Arranging slides in a triangular geometric layout",
            "Starting with small historical details and slowly revealing the conclusion at the very end"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0752",
        "question": "What does the communication acronym 'BLUF' stand for?",
        "options": [
            "Bottom Line Up Front",
            "Basic Level User Feedback",
            "Baseline Utility Function"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0753",
        "question": "Why is 'Bottom Line Up Front' (BLUF) preferred by busy senior executives?",
        "options": [
            "It delivers the essential decision or outcome immediately, saving time and allowing them to request details only where needed",
            "It eliminates the need for any financial due diligence",
            "It prevents stakeholders from asking questions during meetings"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0754",
        "question": "What is 'the Pygmalion Effect' (Rosenthal effect) in leadership communication?",
        "options": [
            "The phenomenon whereby higher expectations communicated by leaders lead to an increase in performance by team members",
            "The tendency to sculpt stone statues during executive retreats",
            "The decline of team morale caused by micromanagement"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0755",
        "question": "What is 'the Golem Effect' (the opposite of the Pygmalion Effect)?",
        "options": [
            "The phenomenon in which low expectations placed on individuals lead to a drop in their actual performance",
            "A computer virus targeting server infrastructure",
            "An ancient mystical folklore legend"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0756",
        "question": "What does the expression 'to grease the squeaky wheel' mean in customer and team dynamics?",
        "options": [
            "The person who complains the loudest or demands the most attention usually gets service or action first",
            "Applying mechanical lubrication to noisy office rolling chairs",
            "Replacing damaged transport carts in a warehouse"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0757",
        "question": "Which of the following phrases is the most diplomatic way to request an overdue payment from a valued client?",
        "options": [
            "'We noticed invoice #402 remains outstanding; could you please check if it has been scheduled for payment, or if you need another copy?'",
            "'Pay your bill right now or we are taking legal action.'",
            "'You never pay on time and this is completely unacceptable.'"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0758",
        "question": "What is 'radical candor' in feedback philosophy (developed by Kim Scott)?",
        "options": [
            "Caring personally while challenging directly—providing honest, clear feedback without being maliciously aggressive or insincerely polite",
            "Insulting employees publicly to test their emotional resilience",
            "Never offering negative criticism under any circumstances"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0759",
        "question": "According to Radical Candor, what happens when a manager 'cares personally' but fails to 'challenge directly'?",
        "options": [
            "Ruinous Empathy (sugarcoating feedback so much that the person never improves)",
            "Obnoxious Aggression",
            "Manipulative Insincerity"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0760",
        "question": "What happens when a manager 'challenges directly' without 'caring personally'?",
        "options": [
            "Obnoxious Aggression (harsh, abrasive, and demoralizing criticism)",
            "Ruinous Empathy",
            "Quiet Quitting"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0761",
        "question": "What does the idiom 'to jump down someone's throat' mean?",
        "options": [
            "To react with sudden, disproportionate, and furious anger to what someone has said",
            "To perform an emergency medical tracheotomy",
            "To inspect vocal cords in clinical examinations"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0762",
        "question": "In negotiation, what is an 'anchor' price?",
        "options": [
            "The initial price offered at the start of negotiations that sets the psychological baseline for the rest of the discussion",
            "A discounted rate given exclusively to maritime shipping companies",
            "A fixed regulatory price imposed by government decree"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0763",
        "question": "What is 'the sunk cost fallacy' and how does it affect project meetings?",
        "options": [
            "The irrational tendency to continue investing in a failing project simply because of the resources already spent, rather than cutting losses",
            "An accounting error in maritime shipping logistics",
            "A failure to pay offshore contractor invoices"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0764",
        "question": "How can a project lead communicate the decision to cancel a project caught in the 'sunk cost fallacy'?",
        "options": [
            "Frame the decision around future opportunity cost: 'Continuing this project will divert \$500k from higher-impact initiatives that yield immediate returns.'",
            "Blame the engineers for wasting company money",
            "Deny that any money was ever spent on the project"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0765",
        "question": "What does the phrase 'to hold feet to the fire' mean in leadership accountability?",
        "options": [
            "To maintain firm pressure on someone to fulfill their promises, commitments, or deadlines",
            "To practice medieval trial by ordeal with burning embers",
            "To warm up frozen hiking gear during alpine expeditions"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0766",
        "question": "In speech delivery, what is 'pacing'?",
        "options": [
            "Controlling the rate and tempo of your speech, using pauses and variations to keep listeners engaged and ensure comprehension",
            "Running laps around the stage to maintain high physical stamina",
            "Counting the number of steps taken from the podium"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0767",
        "question": "Why should a public speaker intentionally slow down their pace during complex explanations?",
        "options": [
            "It gives the audience cognitive time to process, absorb, and synthesize new information",
            "It allows the conference organizers to run extra commercial advertisements",
            "It automatically makes the speaker's voice sound deeper in pitch"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0768",
        "question": "What does the expression 'to have the floor' mean during a parliamentary debate or meeting?",
        "options": [
            "To have the official right and permission to speak to the assembly at that moment",
            "To be assigned the task of mopping the conference hall tiles",
            "To sit on the carpet due to a lack of available chairs"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0769",
        "question": "What is the proper diplomatic phrase to yield speaking time to another colleague?",
        "options": [
            "'I'll now turn the floor over to Maria, who will walk us through the technical architecture.'",
            "'I'm bored of talking, Maria you do it.'",
            "'Maria, talk right now because I'm done.'"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0770",
        "question": "What is 'dissent-friendly communication' in corporate governance?",
        "options": [
            "Creating an environment where employees feel safe and rewarded for raising ethical concerns or pointing out flaws in proposals",
            "Allowing employees to stage political rallies during work hours",
            "Publishing leaked internal emails on anonymous blogs"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0771",
        "question": "What does the idiom 'to pass the buck' mean?",
        "options": [
            "To shift responsibility, blame, or an unpleasant task onto someone else rather than accepting it oneself",
            "To donate a one-dollar bill to a street charity",
            "To hand a gaming token to the next player"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0772",
        "question": "What was the famous presidential sign on Harry S. Truman's desk that opposed passing the buck?",
        "options": [
            "'The Buck Stops Here'",
            "'Time is Money'",
            "'Honesty is the Best Policy'"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0773",
        "question": "What does 'The Buck Stops Here' mean in leadership philosophy?",
        "options": [
            "Ultimate responsibility and accountability for decisions lie with the leader; excuses will not be passed to subordinates",
            "All monetary currency must be deposited in the federal bank",
            "Hunting deer on government property is strictly prohibited"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0774",
        "question": "What is 'the Law of Reciprocity' when networking and building professional alliances?",
        "options": [
            "Providing genuine help, introductions, or value to others first without expecting an immediate transactional return",
            "Requiring all networking contacts to sign a mutual non-disclosure agreement",
            "Exchanging business cards with exactly three people at every cocktail party"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0775",
        "question": "What does the idiom 'to bridge the gap' mean in cross-departmental communication?",
        "options": [
            "To connect two different groups, reduce differences, and foster collaboration where division existed",
            "To construct an elevated skywalk between two office towers",
            "To close a budget deficit by borrowing from external banks"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },

    # en_0776 to en_0800: High-Impact Presentations, Listening Traps & Professional Mastery
    {
        "id": "en_0776",
        "question": "What is 'selective listening' and why does it damage negotiations?",
        "options": [
            "Hearing only what conforms to one's own desires or preconceptions while ignoring vital warnings or conditions",
            "Using noise-canceling headphones in busy airports",
            "Selecting audio tracks on a personal playlist"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0777",
        "question": "What is 'the primacy effect' in presentation structure?",
        "options": [
            "The psychological tendency for people to remember information presented at the very beginning of a speech best",
            "The priority given to senior corporate executives in seating arrangements",
            "A legal right to speak first in court proceedings"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0778",
        "question": "What is 'the recency effect' in public presentations?",
        "options": [
            "The tendency for an audience to vividly recall the last thing they heard (the concluding statement or climax)",
            "A preference for newly published textbooks over classical literature",
            "Updating presentation software before entering a conference"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0779",
        "question": "How can a speaker combine the 'primacy' and 'recency' effects for maximum impact?",
        "options": [
            "Deliver a compelling opening hook and finish with a memorable, powerful call to action or concluding summary",
            "Speak only during the first and last five minutes and remain silent in between",
            "Repeat the exact same introductory sentence ten times consecutively"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0780",
        "question": "What does the idiom 'to test the waters' mean before launching a major initiative?",
        "options": [
            "To gauge public opinion, feedback, or feasibility cautiously on a small scale before full commitment",
            "To sample swimming pool water for chlorine purity",
            "To drink bottled mineral water during negotiations"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0781",
        "question": "What is 'the illusion of transparency' in interpersonal communication?",
        "options": [
            "The cognitive tendency to overestimate the degree to which our internal feelings and thoughts are obvious to other people",
            "The belief that modern glass conference rooms enhance privacy",
            "A corporate claim of open accounting that hides corruption"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0782",
        "question": "Why is 'the illusion of transparency' dangerous during team conflict?",
        "options": [
            "People assume colleagues already know they are upset or overwhelmed without ever explicitly communicating it, leading to resentment",
            "It makes employees believe their emails are being read by the public",
            "It creates optical illusions on computer monitors"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0783",
        "question": "What does the idiom 'to keep a stiff upper lip' symbolize in traditional British culture?",
        "options": [
            "Displaying emotional stoicism, courage, and fortitude in the face of adversity without showing fear or distress",
            "Refusing to smile during formal military photographs",
            "Suffering from dental paralysis"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0784",
        "question": "What does the phrase 'to throw someone off balance' mean in debate or negotiation?",
        "options": [
            "To surprise, confuse, or fluster someone with an unexpected argument, question, or revelation",
            "To physically shove an opponent during a heated argument",
            "To alter the mechanical calibration of a balance scale"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0785",
        "question": "How should a speaker handle a hostile heckler during an auditorium presentation?",
        "options": [
            "Remain calm, acknowledge their point briefly without matching their anger, offer to discuss it afterward, and return to the main audience",
            "Engage in an aggressive shouting match from the stage",
            "Flee the auditorium immediately and cancel the event"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0786",
        "question": "What is 'the curse of the bullet point' in PowerPoint slide presentations?",
        "options": [
            "Overloading slides with dense, text-heavy bullet points that cause the audience to read rather than listen to the speaker",
            "A printer jam caused by symbol graphics",
            "A copyright lawsuit over graphical icons"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0787",
        "question": "What is the recommended alternative to dense bullet points on presentation slides?",
        "options": [
            "High-quality visuals, diagrams, or single powerful keywords that reinforce the spoken message",
            "Reading full paragraphs aloud from the slide word-for-word",
            "Displaying spreadsheets with dozens of unformatted rows"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0788",
        "question": "What does the idiom 'to get down to brass tacks' mean in business meetings?",
        "options": [
            "To focus directly on the basic, essential facts, practical details, or core business matters",
            "To clean carpet upholstery with metallic tools",
            "To count hardware supplies in a carpentry shop"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0789",
        "question": "What is the etymological origin of 'brass tacks'?",
        "options": [
            "Drapers using brass tacks embedded in shop counters to measure fabric accurately by the yard",
            "Brass nails used to construct wooden coffin lids",
            "Shoemakers affixing rubber heels to military boots"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0790",
        "question": "What does the expression 'to have a skin in the game' mean for project stakeholders?",
        "options": [
            "To have a direct personal, professional, or financial stake in the outcome of an enterprise",
            "To participate in physical contact sports",
            "To apply theatrical makeup before a stage performance"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0791",
        "question": "Why is 'skin in the game' essential for credibility when pitching investment opportunities?",
        "options": [
            "Investors trust founders who risk their own capital or reputation alongside the investors' money",
            "It proves that the founder has won athletic championships",
            "It guarantees that a company cannot be audited by the tax authorities"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0792",
        "question": "What is 'the Door-in-the-Face technique' in social psychology and negotiation?",
        "options": [
            "Making an extreme, unreasonable opening request that is sure to be rejected, followed by the actual, smaller request which then appears very reasonable",
            "Slamming an office door to intimidate subordinates",
            "Locked out of a client's building due to security cards"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0793",
        "question": "What is 'the Foot-in-the-Door technique' (the opposite of Door-in-the-Face)?",
        "options": [
            "Getting someone to agree to a small, easy request first, which significantly increases the likelihood that they will agree to a larger subsequent request",
            "Placing an umbrella in a doorway to prevent it from closing",
            "Walking into an interview uninvited"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0794",
        "question": "What does the expression 'to cut to the chase' mean in high-level executive briefings?",
        "options": [
            "To get directly to the point or the most important part without wasting time on preamble",
            "To edit out chase scenes from a documentary film",
            "To chase competitors out of a retail market"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0795",
        "question": "Where did the phrase 'cut to the chase' originate in cinematic history?",
        "options": [
            "Early Hollywood silent cinema, where directors instructed film editors to skip boring romance scenes and cut straight to the exciting car or horse chase",
            "Fox hunting in 18th-century rural England",
            "A medieval tournament heraldic call"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0796",
        "question": "What does the idiom 'to hold someone in high esteem' mean in formal recommendations?",
        "options": [
            "To respect, admire, and value someone greatly for their integrity, character, or accomplishments",
            "To promote an employee to a high salary grade",
            "To hold a guest in an elevated viewing balcony"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0797",
        "question": "Which of the following is the most professional way to open a cover letter when the hiring manager's name is unknown?",
        "options": [
            "Dear Hiring Manager, / Dear Search Committee,",
            "To Whom It May Concern, (acceptable but less modern)",
            "Hey guys,"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0798",
        "question": "Why is 'Dear Hiring Team' or 'Dear [Team Name] Hiring Manager' preferred over generic 'To Whom It May Concern' in modern applications?",
        "options": [
            "It demonstrates targeted interest in the specific team and role rather than a mass automated broadcast",
            "It is required by international postal regulations",
            "It ensures the email bypasses computer antivirus software"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0799",
        "question": "What does the phrase 'to close the deal' mean in commercial sales communication?",
        "options": [
            "To successfully conclude negotiations and finalize a binding contract or purchase agreement",
            "To shut the doors of a retail shop at the end of the day",
            "To withdraw an investment portfolio from the market"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0800",
        "question": "What is the ultimate hallmark of a master communicator in any language?",
        "options": [
            "The ability to adapt tone, message, and medium to the audience's needs, listen with genuine empathy, and achieve mutual clarity and purpose",
            "Memorizing every single obscure word in an unabridged dictionary",
            "Speaking uninterrupted for three hours without using notes"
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
