import json
import os

ENGLISH_FILE = os.path.join(os.path.dirname(__file__), '..', 'questions', 'languages', 'english.json')

questions_801_to_900 = [
    # en_0801 to en_0825: Job Interviews, The STAR Method & Career Pitching
    {
        "id": "en_0801",
        "question": "What does the 'STAR Method' stand for in behavioral job interviews?",
        "options": [
            "Situation, Task, Action, Result",
            "Strategy, Timing, Assessment, Review",
            "Skill, Talent, Achievement, Recognition"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0802",
        "question": "Why is the 'Action' component considered the most critical part of a STAR response?",
        "options": [
            "It showcases what YOU personally did, decided, or led to solve the problem, rather than speaking generically about the team",
            "It describes how many hours you worked without sleeping",
            "It lists the names of your previous corporate bosses"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0803",
        "question": "When answering the common interview prompt 'Tell me about yourself', which framework ensures a focused, compelling answer?",
        "options": [
            "Present (current role and strengths) -> Past (relevant background experience) -> Future (why this specific role aligns with your goals)",
            "Chronological life story starting from elementary school hobbies",
            "Memorizing and reciting your printed resume word-for-word"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0804",
        "question": "What is the most strategic way to answer 'What is your greatest weakness?' in an interview?",
        "options": [
            "Name a genuine professional area of growth, explain the proactive steps you are taking to overcome it, and share measurable progress",
            "Claim that you have zero flaws or weaknesses whatsoever",
            "Give a disguised humblebrag like 'I'm just too much of a perfectionist and care too much'"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0805",
        "question": "Which of the following questions is an insightful question to ask the interviewer at the end of an interview?",
        "options": [
            "'What does extraordinary success look like for someone in this role during the first 90 days?'",
            "'How many vacation days can I take during my first month?'",
            "'Do you monitor employee computer screens?'"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0806",
        "question": "What is the ideal timeframe for sending a post-interview 'Thank-You' email?",
        "options": [
            "Within 24 hours of the interview concluding",
            "Two weeks later after the hiring decision has already been announced",
            "Five minutes into the interview via text message"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0807",
        "question": "What should be included in an effective post-interview thank-you email?",
        "options": [
            "Gratitude for their time, a specific reference to an engaging topic discussed, and a reaffirmation of your enthusiasm for the role",
            "A demand for a higher salary offer immediately",
            "An attachment containing thirty new personal references"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0808",
        "question": "Which phrase is the most professional way to initiate a salary negotiation upon receiving an initial job offer?",
        "options": [
            "'Thank you so much for the offer! Based on market benchmarks for this role and my track record in scaling revenue, is there flexibility to explore a base salary around $X?'",
            "'That's way too low, you're insulting my experience.'",
            "'Double the salary or I will never talk to your company again.'"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0809",
        "question": "What is an 'informational interview' in professional career networking?",
        "options": [
            "A short, informal conversation with an industry professional to seek advice, learn about their field, and gain insights without directly asking for a job",
            "A formal interrogation conducted by a government licensing board",
            "A mandatory written examination administered to job seekers"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0810",
        "question": "When sending a connection request to an executive on LinkedIn, what practice yields the highest response rate?",
        "options": [
            "Adding a personalized note explaining who you are, why you admire their work, and the specific reason for connecting",
            "Sending a blank request without any context or greeting",
            "Messaging them five times in the first hour demanding an immediate phone call"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0811",
        "question": "What is the primary function of a LinkedIn profile headline?",
        "options": [
            "To succinctly summarize the value you deliver and problems you solve, rather than merely stating a passive job title",
            "To list every single company you have ever worked for since high school",
            "To display personal phone numbers and home addresses"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0812",
        "question": "Which of the following is an example of a value-driven LinkedIn headline?",
        "options": [
            "'Senior Product Manager | Helping FinTech Startups Scale Secure Payment Architectures | Ex-Stripe'",
            "'Unemployed person looking for any available job in technology'",
            "'Just a regular guy working hard every single day'"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0813",
        "question": "What does the expression 'to land on one's feet' mean in career transitions?",
        "options": [
            "To emerge successfully or in good condition from a difficult situation or unexpected job loss",
            "To practice physical tumbling routines in athletics",
            "To jump out of an airplane with a parachute"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0814",
        "question": "What is 'the 30-60-90 Day Plan' in career hiring pitches?",
        "options": [
            "A strategic document outlining clear objectives, learning milestones, and deliverables for the first three months in a new leadership role",
            "A 90-day physical fitness challenge sponsored by corporate HR",
            "A probationary financial loan repayment schedule"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0815",
        "question": "Why is presenting a '30-60-90 Day Plan' in an executive interview so persuasive?",
        "options": [
            "It proves you have done your research, think strategically, and can hit the ground running without excessive hand-holding",
            "It legally binds the company to promote you within three months",
            "It eliminates the need for any background check"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0816",
        "question": "What does the idiom 'to hit the ground running' mean?",
        "options": [
            "To start an activity or new job immediately with great energy, enthusiasm, and full productivity without delay",
            "To trip over a curb while sprinting for a bus",
            "To run a cross-country marathon on unpaved terrain"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0817",
        "question": "In career networking, what is 'the Weak Ties theory' discovered by sociologist Mark Granovetter?",
        "options": [
            "Novel job opportunities and valuable professional information are far more likely to come from casual acquaintances ('weak ties') than close friends",
            "Wearing thin neckties reduces perceived authority in business interviews",
            "Casual handshakes indicate dishonesty and weakness"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0818",
        "question": "Why do 'weak ties' provide more unique job leads than close friends?",
        "options": [
            "Because acquaintances operate in different social circles and networks, exposing you to opportunities you wouldn't otherwise hear about",
            "Because acquaintances feel obligated to hire you without an interview",
            "Because close friends never want you to succeed"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0819",
        "question": "Which phrase is the most gracious and professional way to accept a job offer in writing?",
        "options": [
            "'I am delighted to accept the offer for the position of Senior Analyst. Thank you for this wonderful opportunity, and I look forward to starting on October 1st!'",
            "'Yeah, sounds good. I'll take the job.'",
            "'About time you gave me the job. See you Monday.'"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0820",
        "question": "Which phrase is the most professional way to decline a job offer without burning bridges?",
        "options": [
            "'Thank you so much for the generous offer. After careful deliberation, I have decided to accept another opportunity that aligns more closely with my current goals. I truly enjoyed meeting the team and wish you all the best.'",
            "'I am rejecting your offer because your pay was terrible.'",
            "'Never contact me again with such a low offer.'"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0821",
        "question": "What is 'the 1-3-20 rule' in resume design and visual hierarchy?",
        "options": [
            "1 page (for early/mid career), 3 core bullet points per job role, readable within 20 seconds by a recruiter",
            "1 font size, 3 colors, and 20 paragraphs",
            "1 hour interview, 3 rounds, 20 candidates"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0822",
        "question": "Why are quantifiable achievements (e.g., 'Reduced API latency by 42%') far more persuasive on a resume than vague duties (e.g., 'Responsible for APIs')?",
        "options": [
            "They provide concrete, verifiable evidence of tangible business impact and effectiveness rather than mere job responsibilities",
            "They make the resume file larger in kilobytes",
            "Recruiters are only legally allowed to read numerical figures"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0823",
        "question": "What is an 'action verb' on a resume?",
        "options": [
            "A dynamic, compelling verb that begins a bullet point to describe specific achievement (e.g., 'Spearheaded', 'Orchestrated', 'Optimized')",
            "A passive auxiliary verb like 'was' or 'been'",
            "A future tense prediction about what you might do"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0824",
        "question": "Which of the following bullet points demonstrates the strongest professional communication style?",
        "options": [
            "'Spearheaded a cross-functional migration to cloud microservices, cutting infrastructure costs by 28% across 6 quarters.'",
            "'Was in charge of some cloud servers and tried to save money.'",
            "'Helped the team with cloud stuff whenever they asked for help.'"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0825",
        "question": "What does the idiom 'to jump ship' mean in workplace career decisions?",
        "options": [
            "To leave an organization, job, or project, especially when it is facing difficulties or crisis, to join another",
            "To dive into cold seawater during a cruise",
            "To take a leave of absence to travel abroad"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },

    # en_0826 to en_0850: Emotional Intelligence (EQ) & Feedback
    {
        "id": "en_0826",
        "question": "What are Daniel Goleman's five core components of Emotional Intelligence (EQ)?",
        "options": [
            "Self-awareness, Self-regulation, Internal motivation, Empathy, and Social skills",
            "Memory, Speed, Logic, Vocabulary, and Arithmetic",
            "Aggression, Dominance, Persuasion, Authority, and Control"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0827",
        "question": "What is 'Self-regulation' in emotional intelligence during a heated meeting?",
        "options": [
            "The ability to control or redirect disruptive impulses and moods, and the propensity to suspend judgment and think before acting",
            "Silencing yourself permanently and agreeing with all decisions",
            "Regulating the air conditioning temperature in the boardroom"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0828",
        "question": "What is the psychological golden rule of workplace feedback regarding public vs private delivery?",
        "options": [
            "Praise publicly, critique privately",
            "Critique publicly, praise privately",
            "Never praise or critique under any circumstances"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0829",
        "question": "Why should critical feedback be delivered strictly in a private one-on-one setting?",
        "options": [
            "It protects the individual's dignity, avoids public humiliation, and reduces defensive reactions, making constructive change much more likely",
            "It ensures no witnesses can testify in an HR investigation",
            "It allows the manager to shout without disturbing other office cubicles"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0830",
        "question": "Why is 'public praise' so powerful in organizational culture?",
        "options": [
            "It reinforces positive behaviors, boosts team morale, and publicly models core values for others to emulate",
            "It replaces the need for financial bonuses and salary increases",
            "It makes other employees jealous and creates hyper-competition"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0831",
        "question": "What is 'emotional contagion' in workplace team dynamics?",
        "options": [
            "The psychological phenomenon where people's emotions and moods (whether positive or toxic) spread rapidly across a group",
            "A biological airborne virus causing headaches during meetings",
            "An allergic reaction to office carpet fibers"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0832",
        "question": "How can a team leader use 'emotional contagion' constructively during a crisis?",
        "options": [
            "By projecting calm, resolute composure, optimistic determination, and clear focus, which reassures and stabilizes the entire team",
            "By panicking visibly to show employees the gravity of the situation",
            "By sending frantic all-caps messages at midnight"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0833",
        "question": "What does the idiom 'to pour oil on troubled waters' mean?",
        "options": [
            "To soothe, pacify, or resolve a stormy dispute or tense argument",
            "To cause an ecological disaster in marine shipping",
            "To inflame an argument with provocative remarks"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0834",
        "question": "What does the opposite idiom 'to add fuel to the fire' mean?",
        "options": [
            "To say or do something that makes an already tense or angry situation significantly worse",
            "To replenish wood in an outdoor campfire",
            "To accelerate a steam boiler engine"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0835",
        "question": "What is 'the Thomas-Kilmann Conflict Mode Instrument' (TKI) used to assess?",
        "options": [
            "An individual's typical behavior and style in conflict situations across two dimensions: assertiveness and cooperativeness",
            "An engineer's coding efficiency under time pressure",
            "A pilot's reaction speed during turbulence"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0836",
        "question": "What are the five conflict resolution styles defined in the Thomas-Kilmann model?",
        "options": [
            "Competing, Collaborating, Compromising, Avoiding, and Accommodating",
            "Attacking, Defending, Retaliating, Escaping, and Surrendering",
            "Speaking, Listening, Reading, Writing, and Transcribing"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0837",
        "question": "Which conflict style in the Thomas-Kilmann model seeks a true win-win solution where both parties' needs are fully satisfied?",
        "options": [
            "Collaborating (high assertiveness, high cooperativeness)",
            "Avoiding (low assertiveness, low cooperativeness)",
            "Competing (high assertiveness, low cooperativeness)"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0838",
        "question": "When might the 'Avoiding' conflict style be appropriate and strategic?",
        "options": [
            "When emotions are running dangerously high and parties need time to cool down before discussing rationally, or when the issue is trivial",
            "When solving core strategic business budget deficits",
            "When negotiating personal compensation with HR"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0839",
        "question": "What is 'the Accommodating' conflict style?",
        "options": [
            "Neglecting your own concerns to satisfy the concerns of the other party (self-sacrificing and yielding)",
            "Demanding total compliance under threat of resignation",
            "Hiring an external arbitrator to make binding decisions"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0840",
        "question": "What is the meaning of the idiom 'to bury the hatchet'?",
        "options": [
            "To end a conflict, forgive past grievances, and make peace with a rival",
            "To conceal weapons underground during a military retreat",
            "To stop working on construction projects"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0841",
        "question": "Where did the phrase 'bury the hatchet' originate historically?",
        "options": [
            "A Native American ceremonial tradition of burying tomahawks and weapons to symbolize formal peace between tribes",
            "Scottish Highland clan border settlements",
            "A medieval French forestry guild ritual"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0842",
        "question": "What is 'gaslighting' in abusive communication dynamics?",
        "options": [
            "A form of psychological manipulation in which a person seeks to sow seeds of doubt in a targeted individual, making them question their own memory, perception, or sanity",
            "Lighting vintage Victorian street lamps with methane gas",
            "An aggressive sales pitch used in appliance stores"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0843",
        "question": "From where did the psychological term 'gaslighting' originate?",
        "options": [
            "The 1938 British play and 1944 film 'Gaslight', in which a husband secretly dims the gaslights while insisting to his wife that she is imagining it",
            "A catastrophic coal mine fire in Pennsylvania in 1912",
            "An early patent for domestic gas illumination"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0844",
        "question": "What does the idiom 'to bite one's tongue' mean?",
        "options": [
            "To stop oneself from speaking or expressing an opinion, especially when angry or provoked",
            "To accidentally injure oral tissue while eating quickly",
            "To speak with an unnatural regional accent"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0845",
        "question": "What is 'upward feedback' in modern 360-degree organizational reviews?",
        "options": [
            "Subordinates providing structured, constructive feedback to their direct managers and senior leaders",
            "Executives delivering annual performance appraisals to entry-level staff",
            "Reporting building maintenance issues to the landlord"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0846",
        "question": "Which phrase demonstrates the most constructive way to give upward feedback to a manager about micromanagement?",
        "options": [
            "'I produce my best results when given autonomy over task execution, with structured weekly check-ins to review milestones. Could we trial this workflow for the upcoming sprint?'",
            "'You are micromanaging me and driving me crazy!'",
            "'Stop breathing down my neck every five minutes.'"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0847",
        "question": "What is 'the 5 Whys' root-cause communication technique developed at Toyota?",
        "options": [
            "Asking 'Why?' five successive times to drill down through surface symptoms to the root cause of an underlying problem or defect",
            "A questioning game played at corporate social mixers",
            "A policy limiting emails to five interrogative sentences"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0848",
        "question": "What is the primary benefit of 'the 5 Whys' in team post-mortem reviews?",
        "options": [
            "It prevents blame-shifting and guides the team to fix systemic process flaws rather than attacking individual human errors",
            "It quickly identifies the single individual who should be fired",
            "It shortens technical meetings to exactly five minutes"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0849",
        "question": "What does the idiom 'to clear the air' mean among estranged colleagues?",
        "options": [
            "To remove unspoken doubts, suspicions, or bad feelings through frank, open discussion",
            "To install high-efficiency air filters in the department wing",
            "To step outside for fresh air during a break"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0850",
        "question": "What is 'assertive boundary setting' when managing unreasonable weekend work emails?",
        "options": [
            "Politely clarifying availability: 'Thank you for your message. I am offline for the weekend and will prioritize reviewing this first thing Monday morning.'",
            "Sending an angry, expletive-laden reply on Saturday evening",
            "Silently working all weekend while secretly resenting the sender"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },

    # en_0851 to en_0875: Cross-Cultural Business Etiquette
    {
        "id": "en_0851",
        "question": "What does Geert Hofstede's 'Power Distance Index' (PDI) measure in organizational communication?",
        "options": [
            "The degree to which less powerful members of organizations expect and accept that power is distributed unequally",
            "The physical distance between executive desks and cubicles",
            "The voltage required to operate international communications hardware"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0852",
        "question": "In a 'low power distance' culture (e.g., Denmark, Netherlands, Sweden), how do junior employees typically communicate with senior executives?",
        "options": [
            "Directly, informally, and comfortably challenging ideas or offering suggestions on a first-name basis",
            "Strictly through formal written intermediaries with formal aristocratic titles",
            "By bowing deeply and remaining silent unless commanded to speak"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0853",
        "question": "In a 'high power distance' culture (e.g., Malaysia, Arab nations, India), what is expected when communicating with senior leaders?",
        "options": [
            "Deep respect for hierarchy, formal titles, deferential language, and reluctance to contradict superiors publicly",
            "Aggressive informal banter and continuous interruptions",
            "Ignoring managerial authority during strategy sessions"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0854",
        "question": "What is the difference between 'monochronic' and 'polychronic' time orientation (Edward T. Hall)?",
        "options": [
            "Monochronic cultures view time as linear, compartmentalized, and strictly schedule-driven; polychronic cultures view time as fluid, prioritizing interpersonal relationships over rigid clocks.",
            "Monochronic cultures use 24-hour clocks; polychronic cultures use 12-hour clocks.",
            "They refer to daytime versus nighttime working shifts."
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0855",
        "question": "Which country is a quintessential example of a 'monochronic' culture where punctuality is strictly observed?",
        "options": [
            "Germany (and Switzerland)",
            "Brazil",
            "Egypt"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0856",
        "question": "In Japanese business etiquette ('Meishi'), what is the proper protocol for receiving a business card?",
        "options": [
            "Accept it with both hands, bow slightly, read it carefully, and place it respectfully on the table in front of you during the meeting",
            "Cram it immediately into your back trouser pocket without looking",
            "Write notes on the front of the card with a permanent marker"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0857",
        "question": "Why is writing notes on someone's business card in their presence considered disrespectful in Japan?",
        "options": [
            "The card is considered an extension of the person's identity and professional honor; defacing it shows disregard",
            "It ruins the card for resale on the collector's market",
            "Japanese ink evaporates if mixed with Western ballpoint ink"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0858",
        "question": "In Arab business culture, why is building personal trust and relationship ('Naseeb' / personal rapport) vital before signing contracts?",
        "options": [
            "Business is conducted between trusted individuals rather than faceless corporate entities; personal honor and friendship underpin lasting commitments",
            "Contracts are not recognized by civil courts in the region",
            "Meetings cannot start without a shared game of chess"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0859",
        "question": "In cross-cultural communication, which hand is traditionally reserved for social greetings, eating, and passing objects in the Middle East and South Asia?",
        "options": [
            "The right hand (the left hand is traditionally associated with personal hygiene and considered improper for eating or greeting)",
            "The left hand exclusively",
            "Both hands simultaneously at all times"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0860",
        "question": "What does the concept of 'saving face' (Mianzi) signify in Chinese business culture?",
        "options": [
            "Protecting an individual's dignity, social reputation, honor, and standing within their social group",
            "Wearing medical masks in crowded subways",
            "Saving digital backup copies of facial recognition data"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0861",
        "question": "How should an international negotiator avoid causing a Chinese partner to 'lose face'?",
        "options": [
            "Avoid public confrontations, sharp rebukes, or flat rejections; provide indirect feedback and private channels for adjustments",
            "Shout objections loudly across the negotiation table to show passion",
            "Reject their hospitality gifts in front of their entire executive committee"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0862",
        "question": "In British business culture, what is 'understatement' often used for?",
        "options": [
            "Politeness, modesty, self-deprecation, and diffusing high-stress situations with dry humor",
            "Boasting aggressively about personal wealth",
            "Avoiding all formal legal documentation"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0863",
        "question": "When a British colleague remarks, 'We have a bit of a slight problem here', what does it often actually mean in context?",
        "options": [
            "We are facing a massive, critical catastrophe that requires immediate emergency intervention",
            "Everything is completely fine and no action is required",
            "Someone spilled a cup of tea on a napkin"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0864",
        "question": "When a British colleague says, 'That is a very brave proposal', what do they usually mean diplomatically?",
        "options": [
            "That proposal is dangerously reckless, ill-conceived, and likely to fail disastrously",
            "You are a heroic genius who deserves an immediate promotion",
            "The proposal should be submitted to the United Nations"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0865",
        "question": "When a British executive says, 'With the greatest respect...', what typically follows?",
        "options": [
            "A polite preface to a complete and total disagreement with everything you just said",
            "A formal royal medal presentation",
            "A donation to an employee's chosen charity"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0866",
        "question": "What is 'small talk' and why is it essential in English business settings?",
        "options": [
            "Light, informal conversation used to establish social rapport, build trust, and break the ice before getting down to serious business",
            "Whispering secrets in code so competitors cannot overhear",
            "Using monosyllabic words with children"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0867",
        "question": "Which of the following is traditionally considered a 'safe and universally acceptable' small talk topic in Western corporate culture?",
        "options": [
            "Travel, weekend activities, weather, sports, and local culinary recommendations",
            "Personal salary figures and tax return details",
            "Intense partisan political and controversial religious debates"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0868",
        "question": "Why should topics like personal income, religious dogma, and partisan politics be avoided during initial business small talk?",
        "options": [
            "They are deeply personal, emotionally polarized, and carry high risk of creating instant friction or alienating partners",
            "They are prohibited by international antitrust competition laws",
            "They cause meeting recording software to crash"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0869",
        "question": "In American business culture, how is direct eye contact generally interpreted during an interview or presentation?",
        "options": [
            "As a sign of honesty, confidence, attentiveness, and trustworthiness",
            "As an aggressive insult and challenge to combat",
            "As a sign of subordinate submission and guilt"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0870",
        "question": "In certain East Asian and Indigenous cultures, what does lowering one's gaze (avoiding sustained direct eye contact) traditionally convey?",
        "options": [
            "Deference, deep respect, humility, and politeness toward an elder or person of higher status",
            "Deceit, guilt, and admission of theft",
            "Boredom and total disinterest in the speaker"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0871",
        "question": "What does the expression 'when in Rome, do as the Romans do' advise travelers and global professionals?",
        "options": [
            "To adapt one's behavior, etiquette, and customs to match the local traditions of the culture one is visiting",
            "To study Latin grammar before traveling to Southern Europe",
            "To wear traditional Roman tunics during business summits"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0872",
        "question": "What is 'ethnocentrism' in global communication?",
        "options": [
            "The unconscious tendency to view one's own cultural norms as naturally superior and to judge all other cultures by one's own standards",
            "An academic degree in cultural anthropology",
            "A corporate policy encouraging international recruitment"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0873",
        "question": "What is the opposite of 'ethnocentrism' in communication competence?",
        "options": [
            "Cultural relativism / cultural humility (evaluating practices within their own cultural context)",
            "Cultural imperialism",
            "Nationalism"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0874",
        "question": "What does the idiom 'to get off on the right foot' mean when beginning a project with a foreign client?",
        "options": [
            "To start a relationship, project, or venture successfully and with positive momentum",
            "To step with one's right shoe when boarding a flight",
            "To dance a waltz at a corporate gala"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0875",
        "question": "What does the opposite phrase 'to get off on the wrong foot' mean?",
        "options": [
            "To begin a relationship with misunderstanding, friction, or an awkward mistake",
            "To miss a physical step while exiting an elevator",
            "To wear mismatched shoes to an interview"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },

    # en_0876 to en_0900: High-Stakes Presentations & Classical Influence
    {
        "id": "en_0876",
        "question": "In public speaking, what is 'the Chunking technique'?",
        "options": [
            "Breaking complex, large amounts of information into small, manageable, bite-sized units or categories that working memory can process easily",
            "Throwing physical demonstration objects to audience members",
            "Skipping every other chapter in a textbook"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0877",
        "question": "What is Miller's Law regarding the capacity of human short-term working memory?",
        "options": [
            "The magical number seven, plus or minus two (5 to 9 chunks of information can be held at once)",
            "Humans can memorize exactly 100 facts per minute",
            "Working memory has infinite capacity when listening to music"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0878",
        "question": "How does 'Miller's Law' guide slide presentation design?",
        "options": [
            "Keep categories, key takeaways, or options limited to 3 to 5 core items so listeners are not cognitively overloaded",
            "Include at least 25 bullet points on every slide to maximize data",
            "Speak for exactly seven hours during workshops"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0879",
        "question": "What is 'the Socratic questioning method' in leadership and teaching?",
        "options": [
            "A form of cooperative argumentative dialogue using disciplined, open questions to stimulate critical thinking and draw out underlying ideas",
            "Asking rapid-fire questions to intimidate a defendant in court",
            "Writing philosophical essays in ancient Greek"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0880",
        "question": "Which of the following is a classic Socratic question to challenge an unexamined assumption?",
        "options": [
            "'What alternative assumptions could we make here, and how would our conclusion change if we tested them?'",
            "'Why are you always wrong about this?'",
            "'Don't you agree with me yet?'"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0881",
        "question": "What does the expression 'to hold one's own' mean during a challenging debate?",
        "options": [
            "To defend one's position or perform competently against formidable opponents without being defeated or intimidated",
            "To grip one's podium tightly during a speech",
            "To refuse to share microphone equipment"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0882",
        "question": "What is 'the Backfire Effect' in cognitive psychology and debate?",
        "options": [
            "The phenomenon where presenting factual, contradictory evidence to a deeply held belief causes the person to double down and believe it even more firmly",
            "A microphone squealing due to acoustic feedback",
            "An automobile engine misfiring during an outdoor presentation"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0883",
        "question": "How can a communicator overcome 'the Backfire Effect' when presenting counter-evidence?",
        "options": [
            "Affirm the person's identity and values first, decouple their self-worth from the belief, and lead with empathy before introducing new data",
            "Aggressively humiliate them with statistics in public",
            "Call security to remove them from the conference"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0884",
        "question": "What is 'the Zeigarnik Effect' and how do public speakers use it?",
        "options": [
            "People remember uncompleted or interrupted tasks/stories better than completed ones; speakers open a compelling story, pause it, and conclude it at the end to maintain suspense",
            "People fall asleep if a speech lasts longer than 15 minutes",
            "Audiences only remember jokes told in the first minute"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0885",
        "question": "What does the phrase 'to leave someone hanging' mean in storytelling and communication?",
        "options": [
            "To keep someone waiting anxiously or in suspense for a conclusion, answer, or resolution",
            "To physically suspend an acrobatic performer on stage",
            "To ignore someone's raised hand during high-five celebrations"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0886",
        "question": "What does the idiom 'to cross the Rubicon' symbolize in strategic decisions?",
        "options": [
            "To take an irreversible step or commit to a decisive, risky course of action from which there is no turning back",
            "To cross an Italian river while on a recreational vacation",
            "To sign a temporary maritime ceasefire"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0887",
        "question": "What historical event gave rise to the phrase 'crossing the Rubicon'?",
        "options": [
            "Julius Caesar leading his legion across the Rubicon river in 49 BC in defiance of the Roman Senate, sparking civil war",
            "Hannibal crossing the Alps with war elephants",
            "George Washington crossing the icy Delaware river"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0888",
        "question": "What famous Latin phrase did Caesar utter upon crossing the Rubicon?",
        "options": [
            "'Alea iacta est' (The die is cast)",
            "'Veni, vidi, vici'",
            "'Et tu, Brute?'"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0889",
        "question": "What does the phrase 'the die is cast' mean in modern English discourse?",
        "options": [
            "An irrevocable decision has been made, and the outcome is now in motion beyond anyone's power to stop",
            "A pair of dice has rolled off a gaming table",
            "A metal mold has been prepared for manufacturing"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0890",
        "question": "What does the phrase 'to paint oneself into a corner' mean in diplomacy and negotiation?",
        "options": [
            "To leave oneself with no options, escape routes, or flexibility due to rash actions or rigid public statements",
            "To paint floor tiles starting from the doorway",
            "To decorate office corners with watercolor art"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0891",
        "question": "In negotiation, how can a skilled mediator help an opponent who has 'painted themselves into a corner'?",
        "options": [
            "Provide them with a face-saving exit or reframing that allows them to adjust their position without appearing weak to their constituents",
            "Mock them publicly until they concede defeat",
            "Demand unconditional total surrender on live television"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0892",
        "question": "What is 'the Golden Bridge' strategy in negotiation (from Sun Tzu and William Ury)?",
        "options": [
            "Building an attractive, dignified retreat for your opponent that makes it easy for them to say 'yes' and declare a win back home",
            "Constructing suspension bridges out of precious metals",
            "Paying massive secret bribes to foreign diplomats"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0893",
        "question": "What does Sun Tzu's classic proverb state regarding an encircled enemy in 'The Art of War'?",
        "options": [
            "'To a surrounded enemy, you must leave a way of escape' (lest they fight to the death with ferocious desperation)",
            "'Never speak to an enemy under any circumstances'",
            "'Always charge uphill against fortified archers'"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0894",
        "question": "How does the 'leave a way of escape' principle apply to corporate conflict resolution?",
        "options": [
            "Never humiliate or back an opponent into total despair; leave them dignity and an acceptable path forward to prevent toxic retaliation",
            "Ensure conference rooms have at least three emergency fire exits",
            "Allow employees to resign without serving notice periods"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0895",
        "question": "What does the idiom 'to keep one's cards close to one's chest' advise?",
        "options": [
            "To be cautious, discreet, and keep one's strategies or intentions secret from rivals",
            "To hide playing cards under a winter jacket",
            "To wear cardholder lanyards around one's neck"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0896",
        "question": "What is 'signposting' in long speeches and technical presentations?",
        "options": [
            "Using explicit verbal cues (e.g., 'First, I will address... Turning now to... In conclusion...') to guide the audience through the structure of your talk",
            "Erecting physical wooden traffic signs on the stage",
            "Distributing printed maps of the conference center"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0897",
        "question": "Which of the following phrases is a classic example of 'signposting'?",
        "options": [
            "'Now that we have examined the budget constraints, let us turn our attention to our revenue growth projections.'",
            "'I'm going to talk about a bunch of random things today.'",
            "'Look at this slide and figure it out for yourself.'"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0898",
        "question": "What does the expression 'to hold all the cards' mean in power dynamics?",
        "options": [
            "To be in a position of complete control, leverage, and supreme advantage over others",
            "To carry the deck of playing cards for a tournament",
            "To collect loyalty reward cards from department stores"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0899",
        "question": "What does the idiom 'to call someone's bluff' mean?",
        "options": [
            "To challenge someone to carry out their threat, or prove their claim, believing that they are pretending and cannot actually do it",
            "To admire someone's coastal geological cliffs",
            "To praise an opponent's card playing skills"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0900",
        "question": "Where did the phrase 'call someone's bluff' originate?",
        "options": [
            "In poker, where a player bets heavily on weak cards ('bluffing') and an opponent matches the bet ('calling') to force them to reveal their hand",
            "In maritime naval signaling between battleships",
            "In mountain climbing across rocky promontories"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Etymology"
    }
]

questions_901_to_1000 = [
    # en_0901 to en_0925: Everyday Communication, Nuance & De-escalation
    {
        "id": "en_0901",
        "question": "What is the 'Yes, and...' rule originating in improvisational theatre, now widely applied in creative collaboration?",
        "options": [
            "Accepting what another person states ('Yes') and expanding positively upon their premise ('and...'), fostering psychological safety and momentum",
            "Always agreeing to overtime work without asking for compensation",
            "Replying 'Yes' twice to every question asked by an executive"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0902",
        "question": "Why is saying 'Yes, but...' often destructive in brainstorming sessions?",
        "options": [
            "The word 'but' psychologically negates everything said before it, immediately making the other person feel dismissed and defensive",
            "It is grammatically incorrect in standard English syntax",
            "It indicates that the speaker did not hear the previous statement"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0903",
        "question": "What is 'the 7-38-55 Rule' of personal communication formulated by Professor Albert Mehrabian?",
        "options": [
            "In emotional or attitude messages: 7% meaning is conveyed through spoken words, 38% through voice tone, and 55% through body language",
            "7 hours of sleep, 38 minutes of exercise, and 55 minutes of reading",
            "7 slides, 38 bullet points, and 55 seconds per presentation"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0904",
        "question": "What is the vital caveat when applying Mehrabian's 7-38-55 rule to daily business communication?",
        "options": [
            "It applies specifically when verbal words conflict with nonverbal cues regarding emotions/feelings, not to factual lectures or technical data",
            "It proves that words never matter in contracts",
            "It only applies to actors in motion pictures"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0905",
        "question": "What does the idiom 'to clear one's throat' mean socially before speaking?",
        "options": [
            "A subtle vocal signal used to politely gain attention or indicate readiness to speak in a quiet room",
            "A symptom of severe seasonal allergy",
            "An interruption intended to end a meeting"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0906",
        "question": "In customer service communication, what is 'the HEAR model' for handling escalations?",
        "options": [
            "Hear (listen actively) - Empathize (validate distress) - Apologize (sincerely acknowledge impact) - Resolve (offer solutions)",
            "Halt - Eliminate - Accuse - Reject",
            "Hold - Estimate - Audit - Record"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0907",
        "question": "Why is an apology in customer service often more effective when focusing on impact ('I'm truly sorry for the frustration this delay caused you') rather than defensive blame?",
        "options": [
            "It de-escalates emotional hostility and makes the customer feel heard and respected rather than arguing over technical fault",
            "It automatically voids any legal claim in consumer court",
            "It costs the company nothing in financial compensation"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0908",
        "question": "What does the expression 'to have thick skin' mean in professional life?",
        "options": [
            "The ability to withstand harsh criticism, rejection, or insults without taking them personally or becoming easily offended",
            "Suffering from a dermatological callous condition",
            "Wearing heavy protective clothing in winter"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0909",
        "question": "What does the opposite phrase 'to be thin-skinned' describe?",
        "options": [
            "Being overly sensitive, vulnerable, and quick to take offense at minor feedback or perceived slights",
            "Being exceptionally athletic and lean",
            "Having pale, delicate skin complexion"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0910",
        "question": "What is 'the MUM effect' in corporate leadership communications?",
        "options": [
            "The tendency for subordinates to stay silent or withhold bad news from superiors to avoid negative reactions",
            "A policy promoting parental leave",
            "A quiet meditation break before board meetings"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0911",
        "question": "What does the phrase 'to throw someone a bone' mean in corporate negotiations?",
        "options": [
            "To make a minor, token concession or gesture to appease someone who is dissatisfied",
            "To feed a canine pet under the dinner table",
            "To perform an orthopedic examination"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0912",
        "question": "What is 'the Mum effect' best countered with by executives?",
        "options": [
            "Psychological safety, explicit reward for raising critical issues early, and demonstrating that 'messengers are never shot'",
            "Firing employees who report risks late",
            "Mandating that all reports be positive and optimistic"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0913",
        "question": "What does the idiom 'to skate on thin ice' mean when addressing a superior?",
        "options": [
            "To take dangerous risks with behavior or statements that could easily provoke severe reprimand or dismissal",
            "To practice winter sports in an alpine resort",
            "To speak in a very quiet, icy whisper"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0914",
        "question": "Which of the following phrases is the most diplomatic way to correct a factual error made by your manager during an external client pitch?",
        "options": [
            "'If I might add a brief update to that point, our latest Q3 telemetry shows the latency has actually improved to 15ms.'",
            "'You're completely wrong about that number, where did you get that from?'",
            "(Interrupting loudly): 'That's false, stop lying to the client!'"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0915",
        "question": "What is 'the principle of charity' in philosophical debate and critical thinking?",
        "options": [
            "Interpreting an opponent's argument in the strongest, most rational, and most plausible way possible before critiquing it",
            "Donating 10% of debate tournament fees to charity",
            "Giving free points to losing debate teams"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0916",
        "question": "What is the opposite of the 'Principle of Charity', where someone misrepresents an argument to make it easy to attack?",
        "options": [
            "The Straw Man Fallacy",
            "The Ad Hominem Fallacy",
            "The Red Herring Fallacy"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0917",
        "question": "What is 'an Ad Hominem attack' in argumentative communication?",
        "options": [
            "Attacking the person making an argument (their character, motives, or background) rather than addressing the substance of the argument itself",
            "Using Latin legal phrases to confuse a jury",
            "Quoting classical Roman literature in modern essays"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0918",
        "question": "What is 'a Red Herring' in debate and narrative structure?",
        "options": [
            "A misleading clue, distraction, or irrelevant topic introduced to divert attention away from the primary issue",
            "A smoked fish served at diplomatic breakfasts",
            "A scarlet maritime signal flag indicating distress"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literary Devices"
    },
    {
        "id": "en_0919",
        "question": "What does the expression 'to grease the skids' mean in organizational change management?",
        "options": [
            "To prepare the way or facilitate smooth, rapid progress for a plan, transition, or departure",
            "To apply industrial lubricants to aircraft landing gear",
            "To wash slippery kitchen floors"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0920",
        "question": "What is 'Steel-manning' in collaborative argumentation?",
        "options": [
            "Constructing the strongest possible version of your opponent's argument—even stronger than they made it—before attempting to refute it",
            "Wearing metallic armor during forensic debates",
            "Refusing to make any concessions in a negotiation"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0921",
        "question": "What does the idiom 'to tip the scales' mean in decision-making?",
        "options": [
            "To provide a critical factor or advantage that decides an evenly balanced contest or uncertain outcome",
            "To calibrate a weighing scale inaccurately",
            "To pay gratuity to restaurant servers"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0922",
        "question": "What does the phrase 'to play both sides against the middle' describe in office politics?",
        "options": [
            "Manipulating two opposing parties against each other to achieve personal advantage from their rivalry",
            "Playing tennis doubles on opposite court sides",
            "Splitting a financial budget equally down the center"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0923",
        "question": "What is 'the Framing Effect' in behavioural economics and communications (Kahneman & Tversky)?",
        "options": [
            "People draw different conclusions from the same information depending on how it is presented (e.g., '90% survival rate' vs '10% mortality rate')",
            "Selecting ornate wooden frames for photographic exhibitions",
            "Accusing an innocent person of a crime using false evidence"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0924",
        "question": "Which of the following frames is more persuasive when pitching safety software to an enterprise?",
        "options": [
            "'Protect your enterprise from the \$4.2 million average cost of a single unpatched data breach.' (Loss aversion frame)",
            "'You can buy some software from us if you like.'",
            "'Software bugs are just a normal part of life.'"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0925",
        "question": "What does 'loss aversion' (from Prospect Theory) demonstrate about human psychology?",
        "options": [
            "The psychological pain of losing something is approximately twice as powerful as the pleasure of gaining the equivalent amount",
            "People love taking financial risks when gambling",
            "Losing is always preferred over winning"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },

    # en_0926 to en_0950: Storytelling, Presentation Craft & Vocal Excellence
    {
        "id": "en_0926",
        "question": "What is 'the Hero's Journey' (Monomyth) framework introduced by Joseph Campbell, widely used in leadership speeches?",
        "options": [
            "A universal narrative pattern: Departure from the ordinary world -> Initiation/Ordeal through great challenge -> Return transformed with a gift for the community",
            "A military manual for training infantry soldiers",
            "A superhero comic book publication guide"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literary Devices"
    },
    {
        "id": "en_0927",
        "question": "In customer-centric storytelling, who should always be cast as 'the Hero' of the story?",
        "options": [
            "The customer or user (with your product or company acting as the wise 'Guide' or mentor, like Yoda)",
            "The CEO of the company exclusively",
            "The software programming code itself"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0928",
        "question": "What is 'the Sparkline' presentation structure developed by communication expert Nancy Duarte?",
        "options": [
            "A visual narrative flow that constantly contrasts 'What is' (current reality/pain) with 'What could be' (a thrilling future vision)",
            "A miniature electrical spark graphic used on slides",
            "A timed countdown bar displayed during speeches"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0929",
        "question": "Which historic speech famously embodies Nancy Duarte's 'What is vs What could be' contrast structure?",
        "options": [
            "Martin Luther King Jr.'s 'I Have a Dream' speech (1963)",
            "Neville Chamberlain's 'Peace for our time' speech",
            "Mark Antony's funeral oration in Julius Caesar"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0930",
        "question": "What is 'the Power Pose' concept researched by social psychologist Amy Cuddy?",
        "options": [
            "Adopting expansive, open, confident physical postures to reduce cortisol (stress) and increase subjective feelings of assertiveness",
            "Sitting slumped over a desk while typing emails",
            "Crossing arms tightly across the chest to shield oneself"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0931",
        "question": "What does the expression 'to strike a chord' mean when delivering a presentation?",
        "options": [
            "To evoke a strong, deep emotional reaction, resonance, or agreement in the audience",
            "To play a piano chord on stage before beginning",
            "To accidentally strike a microphone stand with one's hand"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0932",
        "question": "What is 'anaphora' in speechwriting, used by great orators like Churchill and Lincoln?",
        "options": [
            "The deliberate repetition of a word or phrase at the beginning of successive sentences or clauses for dramatic rhythm",
            "Ending every sentence with a rhyming couplet",
            "Whispering key words into a wireless microphone"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literary Devices"
    },
    {
        "id": "en_0933",
        "question": "Which of the following is Winston Churchill's famous historical example of 'anaphora'?",
        "options": [
            "'We shall fight on the beaches, we shall fight on the landing grounds, we shall fight in the fields and in the streets...'",
            "'To be or not to be, that is the question.'",
            "'Friends, Romans, countrymen, lend me your ears.'"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0934",
        "question": "What is 'epistrophe' (the counterpart to anaphora)?",
        "options": [
            "The repetition of a word or phrase at the END of successive clauses or sentences (e.g., 'of the people, by the people, for the people')",
            "The repetition of vowels in the middle of words",
            "A sudden dramatic pause before an announcement"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literary Devices"
    },
    {
        "id": "en_0935",
        "question": "What does the idiom 'to leave no stone unturned' emphasize in investigative journalism?",
        "options": [
            "Relentless diligence, exhaustive research, and checking every possible source of truth",
            "Excavating ancient geological fossils in the desert",
            "Systematically turning over bricks in garden paths"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0936",
        "question": "What is 'the Door-in-the-Face' technique in negotiation psychology?",
        "options": [
            "Starting with an ambitious, high anchor request that will be politely declined, making the second, realistic request appear modest and acceptable",
            "Slamming a conference door to end a debate violently",
            "Refusing to open office doors to journalists"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0937",
        "question": "What does the expression 'to have the last laugh' mean?",
        "options": [
            "To achieve success, victory, or vindication in the end after being mocked, doubted, or criticized initially",
            "To tell the final joke at a comedy club show",
            "To giggle quietly at the conclusion of a film"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0938",
        "question": "What is 'the Narrative Arc' (Freytag's Pyramid) used for in case study presentations?",
        "options": [
            "Structuring business case studies with Exposition -> Inciting Incident -> Rising Complications -> Climax -> Resolution -> Key Takeaways",
            "Calculating parabolic projectile geometry in physics",
            "Designing archways in corporate buildings"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0939",
        "question": "What is 'the curse of perfectionism' in speech delivery?",
        "options": [
            "Fixating so intensely on reciting every memorized word flawlessly that the speaker loses genuine warmth, eye contact, and emotional connection",
            "Spending too much money on tailoring stage suits",
            "Demanding that stage lighting be mathematically symmetrical"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0940",
        "question": "How can a public speaker overcome 'perfectionism'?",
        "options": [
            "Shift focus from 'How am I performing?' to 'What value can I give to the audience?'—service orientation eliminates self-conscious anxiety",
            "Read entirely from a script without looking up",
            "Drink large amounts of caffeinated energy drinks right before the speech"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0941",
        "question": "What does the idiom 'to play it by ear' mean when a presentation plan fails?",
        "options": [
            "To improvise and adapt spontaneously to circumstances rather than following a rigid plan",
            "To listen to music through headphones during a meeting",
            "To measure sound volume using acoustic meters"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0942",
        "question": "What does the phrase 'to have a silver tongue' mean in character descriptions?",
        "options": [
            "To possess exceptional eloquence, charm, persuasiveness, and skill in speaking",
            "To have silver dental fillings in oral surgery",
            "To speak in a monotone robotic voice"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0943",
        "question": "What does the Irish legend regarding the 'Blarney Stone' promise to those who kiss it?",
        "options": [
            "The gift of persuasive, eloquent, and flattering speech ('the gift of the gab')",
            "Immense gold wealth hidden in Castle Blarney",
            "The ability to speak thirty foreign languages fluently"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0944",
        "question": "What does the idiom 'the gift of the gab' mean in modern English?",
        "options": [
            "The natural ability to speak easily, fluently, and persuasively in public",
            "A gift wrapped in silver paper for a birthday",
            "An interruption made during an official ceremony"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0945",
        "question": "What does the expression 'to pull the strings' mean in organizational power?",
        "options": [
            "To secretly control, direct, or manipulate people, actions, or events from behind the scenes (like a puppeteer)",
            "To play the harp in a classical orchestra",
            "To tie packages with hemp cord"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0946",
        "question": "What does the French loanword 'rapport' mean in business communication?",
        "options": [
            "A close and harmonious relationship in which people understand each other's feelings and communicate smoothly",
            "A formal written financial audit submitted to tax inspectors",
            "A violent dispute between rival labor unions"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Vocabulary"
    },
    {
        "id": "en_0947",
        "question": "What is the correct pronunciation of the French loanword 'rapport' in English?",
        "options": [
            "ra-POR (silent 't')",
            "RAP-port",
            "ra-PORT-ee"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Spelling & Pronunciation"
    },
    {
        "id": "en_0948",
        "question": "What does the expression 'to have someone wrapped around one's little finger' mean?",
        "options": [
            "To have complete power, influence, and sway over someone, such that they readily do whatever you ask",
            "To wrap adhesive bandages around an injured knuckle",
            "To wear multiple gold rings on the smallest finger"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0949",
        "question": "What does the phrase 'to pave the way for something' mean?",
        "options": [
            "To create favorable conditions that make subsequent progress or achievement easier for others",
            "To lay asphalt on highway roadbeds",
            "To sweep stones off pedestrian walkways"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0950",
        "question": "What is 'the Ironclad Rule' of public speaking when running out of allotted time?",
        "options": [
            "Never exceed your allotted schedule; gracefully cut supporting details and deliver your strong conclusion on time",
            "Speak twice as fast and click through thirty slides in 45 seconds",
            "Demand that the next speaker yield their time to you"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },

    # en_0951 to en_0975: Digital Communication, Micro-Copy & Social Media Presence
    {
        "id": "en_0951",
        "question": "What is 'micro-copy' in digital product communication and UX design?",
        "options": [
            "The small, concise snippets of text (button labels, tooltips, error messages) that guide users through a software interface",
            "Microscopic print on counterfeit currency",
            "A miniature printed version of an encyclopedia"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0952",
        "question": "Why is an empathetic, solution-oriented error message (e.g., 'Incorrect password. Click here to reset it') better than a blunt one (e.g., 'Error: Invalid Input')?",
        "options": [
            "It reduces user frustration by clearly diagnosing the problem and providing an immediate, actionable next step to resolve it",
            "It uses more server database memory",
            "It prevents users from ever making another password mistake"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0953",
        "question": "What does the idiom 'to make waves' mean in organizational culture?",
        "options": [
            "To cause trouble, disrupt the status quo, or create controversy by challenging established norms",
            "To swim energetically in an Olympic pool",
            "To generate maritime signals during sailing races"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0954",
        "question": "What does the expression 'to rock the boat' mean?",
        "options": [
            "To disturb a stable situation or risk upsetting the equilibrium and harmony of a group",
            "To capsize a rowboat during river recreation",
            "To play loud rock music on a passenger ferry"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0955",
        "question": "What is 'brand voice' in corporate communication?",
        "options": [
            "The distinct personality, tone, and values that a company consistently projects across all its written and spoken touchpoints",
            "The acoustic voice of the voice-over artist in radio commercials",
            "The sound of a corporate trademark jingle"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0956",
        "question": "What is 'crisis containment' in social media PR communication?",
        "options": [
            "Responding swiftly, transparently, and empathetically on the same platform where the issue broke to prevent misinformation and escalation",
            "Deleting the corporate Twitter account immediately and remaining silent for a month",
            "Threatening to sue every user who posts a critical comment"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0957",
        "question": "What does the idiom 'to bite off one's nose to spite one's face' warn against?",
        "options": [
            "Engaging in self-destructive revenge where one harms oneself more than the intended target",
            "Undergoing cosmetic plastic surgery recklessly",
            "Making humorous faces during formal meetings"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0958",
        "question": "What does the expression 'to have a vested interest in something' mean?",
        "options": [
            "To have a personal, financial, or political stake in an outcome that makes one biased or motivated by personal gain",
            "To wear formal tailored waistcoats in public office",
            "To invest savings in government savings bonds"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0959",
        "question": "In technical writing, why is the 'active voice' generally preferred over the 'passive voice'?",
        "options": [
            "Active voice is more direct, vigorous, concise, and clearly identifies who is responsible for the action",
            "Passive voice is illegal in software documentation",
            "Active voice always uses fewer consonants than passive voice"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0960",
        "question": "Which of the following instructions demonstrates clear, active technical voice?",
        "options": [
            "'Click Save to commit your database configuration.' (Active)",
            "'The database configuration should be committed by the user clicking Save.' (Passive)",
            "'Saving is that which ought to be clicked.' (Convoluted)"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0961",
        "question": "When IS the passive voice strategically useful in diplomatic and executive communication?",
        "options": [
            "When you wish to describe a sensitive error or delay without pointing an accusatory finger at an individual (e.g., 'An oversight was made' vs 'You made a mistake')",
            "When writing advertising billboards for sports shoes",
            "When shouting emergency evacuation instructions"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0962",
        "question": "What is the famous political euphemism 'mistakes were made' known for linguistically?",
        "options": [
            "Using the agentless passive voice to acknowledge an error occurred while refusing to assign responsibility to any specific actor",
            "A humorous punchline from Victorian comedy",
            "A grammatical error condemned by the Oxford English Dictionary"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0963",
        "question": "What does the idiom 'to take the high road' mean in a bitter dispute?",
        "options": [
            "To act morally, honorably, and generously, refusing to stoop to pettiness, insults, or cheap retaliation",
            "To drive on an elevated highway bypass to avoid traffic",
            "To hike along mountain crest trails"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0964",
        "question": "What does the expression 'to wash one's dirty linen in public' advise against?",
        "options": [
            "Broadcasting private domestic scandals, personal disputes, or internal company feuds before an outside audience",
            "Using public coin-operated laundry facilities on weekends",
            "Hanging damp clothing on apartment balconies"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0965",
        "question": "What is 'the Red Team' exercise in strategic corporate communications and security?",
        "options": [
            "An independent group within or hired by an organization that acts as an adversary to challenge plans, expose vulnerabilities, and probe blind spots",
            "A soccer squad competing in red jerseys",
            "A design agency specializing in crimson branding colors"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0966",
        "question": "What does the idiom 'to leave a lot to be desired' mean in performance reviews?",
        "options": [
            "To be highly unsatisfactory, inadequate, or substantially lacking in quality",
            "To have an extensive list of personal aspirations",
            "To donate personal belongings to a charity"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0967",
        "question": "What is 'the Peak-End Rule' in memory and customer experience communication (Daniel Kahneman)?",
        "options": [
            "People judge an experience largely based on how they felt at its peak (the most intense point) and at its end, rather than the average of every moment",
            "Hikes should always conclude on mountain summits",
            "Presentations must conclude exactly at the top of the hour"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0968",
        "question": "How can customer service leverage 'the Peak-End Rule' when resolving a difficult dispute?",
        "options": [
            "Ensure the final touchpoint of the interaction is exceptionally gracious, warm, and generous, leaving a positive lasting memory",
            "End the phone call abruptly after processing a refund",
            "Remind the customer of their initial anger at the close of the call"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0969",
        "question": "What does the idiom 'to cross paths with someone' mean?",
        "options": [
            "To meet, encounter, or see someone by chance in everyday life",
            "To obstruct someone's walking trajectory on a sidewalk",
            "To engage in a pedestrian race at an intersection"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0970",
        "question": "What does the phrase 'to throw someone off the scent' mean in investigative communication?",
        "options": [
            "To give misleading information or clues to divert attention away from the real truth or culprit",
            "To apply strong perfume before a formal reception",
            "To confuse tracking hounds with industrial chemicals"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0971",
        "question": "What does the expression 'to pull the plug on something' mean in project governance?",
        "options": [
            "To abruptly cancel, terminate, or stop supporting a project or activity",
            "To disconnect an electric power cord from a wall outlet",
            "To drain water from an industrial storage tank"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0972",
        "question": "What does the idiom 'to stand one's ground' mean in negotiation?",
        "options": [
            "To maintain one's position, demands, or principles firmly and refuse to yield to external pressure",
            "To remain standing during a standing-desk meeting",
            "To survey agricultural land boundaries"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0973",
        "question": "What does the phrase 'to sweeten the deal' mean in commercial sales?",
        "options": [
            "To add extra perks, discounts, or attractive bonuses to an offer to make it irresistible to the buyer",
            "To serve dessert during a business dinner",
            "To pour sugar into coffee before a pitch"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0974",
        "question": "What does the expression 'to have someone in one's corner' mean?",
        "options": [
            "To have someone who supports, defends, and advocates for you, especially in a conflict or competition",
            "To corner someone against a wall in a physical confrontation",
            "To seat an executive in the corner of a boardroom table"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0975",
        "question": "Where did the phrase 'in someone's corner' originate in sports history?",
        "options": [
            "Boxing, where trainers, cutmen, and coaches stand in a fighter's corner of the ring between rounds to advise and aid them",
            "Corner kicks in European football",
            "Corner flag positions in field rugby"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Literature & Etymology"
    },

    # en_0976 to en_1000: Masterclass Nuance, Linguistic Wit & Complete Mastery
    {
        "id": "en_0976",
        "question": "What is 'the Principle of Parsimony' (Occam's Razor) in intellectual debate?",
        "options": [
            "When presented with competing hypotheses, the one that makes the fewest assumptions and is simplest is generally preferred",
            "Refusing to spend money on debate coaching",
            "Speaking in short three-word sentences only"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0977",
        "question": "What does the Latin maxim 'Occam's Razor' state in translation?",
        "options": [
            "'Entities should not be multiplied beyond necessity' (Numquam ponenda est pluralitas sine necessitate)",
            "'Truth is the daughter of time'",
            "'Fortune favors the bold'"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0978",
        "question": "What does the idiom 'to weather the storm' signify in corporate leadership resilience?",
        "options": [
            "To successfully endure, navigate, and survive a dangerous crisis or severe downturn until stability returns",
            "To sail through hurricane waters on naval patrols",
            "To monitor barometric air pressure during autumn"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0979",
        "question": "What is 'rhetorical listening' in civic and organizational discourse?",
        "options": [
            "Listening not to critique or rebut, but with the genuine intention of discovering common ground and understanding the speaker's worldview",
            "Pretending to listen while composing witty retorts in one's head",
            "Listening to recordings of ancient Greek oratory speeches"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0980",
        "question": "What does the phrase 'to throw light on something' mean in research and discussions?",
        "options": [
            "To help explain, clarify, or reveal new understanding about a mysterious or difficult subject",
            "To shine a flashlight onto an unreadable paper document",
            "To open window curtains in a dark lecture hall"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0981",
        "question": "What does the expression 'to see the forest for the trees' mean when evaluating big-picture strategy?",
        "options": [
            "The ability to discern the overarching big picture and overall situation rather than getting lost in small, overwhelming details",
            "Navigating through dense timberland with a compass",
            "Counting individual tree species in a forestry reserve"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0982",
        "question": "What does the opposite critique 'he can't see the forest for the trees' mean?",
        "options": [
            "He is so fixated on tiny, trivial details that he completely fails to understand the broader context or major objective",
            "He has poor vision when walking outdoors in rural parks",
            "He refuses to look at environmental conservation reports"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0983",
        "question": "What does the expression 'to grease someone's wheels' mean?",
        "options": [
            "To facilitate smooth progress, eliminate obstacles, or help an enterprise move forward easily",
            "To apply oil to a bicycle chain before a road trip",
            "To pay for public transportation passes"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0984",
        "question": "What is 'the Dunning-Kruger Effect' and how does it distort professional feedback?",
        "options": [
            "A cognitive bias wherein people with low ability at a task overestimate their competence, while genuine experts tend to underestimate their relative superiority",
            "A medical fatigue disorder affecting surgeons during night shifts",
            "An accounting discrepancy discovered in multi-national corporations"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Communication Skills"
    },
    {
        "id": "en_0985",
        "question": "How can a manager give feedback to an employee experiencing the 'Dunning-Kruger Effect'?",
        "options": [
            "Provide objective, empirical performance metrics and concrete benchmark comparisons rather than vague subjective assessments",
            "Insult their intelligence in front of the department",
            "Ignore their errors and hope they improve spontaneously"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0986",
        "question": "What does the idiom 'to give someone a run for their money' mean in competitive business?",
        "options": [
            "To provide formidable, fierce competition and challenge an opponent to exert their maximum effort to succeed",
            "To chase someone down a street to collect unpaid debts",
            "To refund an investment portfolio with bonus interest"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0987",
        "question": "What does the expression 'to steal someone's thunder' mean during an announcement?",
        "options": [
            "To win praise, attention, or applause by preempting someone else's idea or announcement before they can deliver it",
            "To make loud thunderous sound effects backstage during a play",
            "To forecast storm fronts before the meteorological office"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0988",
        "question": "Where did the phrase 'steal my thunder' originate in English theater history?",
        "options": [
            "Playwright John Dennis inventing a new method for stage thunder in 1709, and later discovering rival actors using his machine in 'Macbeth'",
            "Benjamin Franklin flying a kite during an electrical storm in Philadelphia",
            "Thor mythology recited in Viking sagas"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0989",
        "question": "What does the expression 'to have the upper hand' describe in high-stakes negotiations?",
        "options": [
            "To possess a decisive advantage, dominant leverage, or superior control over the proceedings",
            "To raise one's hand highest in a classroom setting",
            "To have longer arm span than an opponent in athletics"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0990",
        "question": "What is 'the Scarcity Principle' in persuasive communication (Robert Cialdini)?",
        "options": [
            "People assign significantly higher subjective value to opportunities, goods, or information when they perceive them to be rare or in limited supply",
            "A policy promoting strict austerity and budget cuts in government",
            "A dietary restriction prohibiting certain imported foods"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Communication Skills"
    },
    {
        "id": "en_0991",
        "question": "Which of the following phrases effectively leverages the 'Scarcity Principle' in professional correspondence?",
        "options": [
            "'We have reserved two final consultation slots for this quarter; please confirm your availability by Friday to secure one.'",
            "'You can book a meeting with us whenever you want over the next ten years.'",
            "'Nobody wants to meet with us, so our calendar is completely empty.'"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_0992",
        "question": "What does the idiom 'to jump on the bandwagon' mean in social trends?",
        "options": [
            "To join an activity, cause, or trend simply because it has suddenly become fashionable, popular, or successful",
            "To board an open musical wagon during a carnival parade",
            "To compose marching band music for a sports stadium"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0993",
        "question": "What does the phrase 'to play fast and loose' mean in ethics and business?",
        "options": [
            "To behave in an irresponsible, deceitful, or reckless manner, ignoring rules, promises, or standards",
            "To sprint swiftly across an open athletic field",
            "To wear loose, comfortable casual clothing on Fridays"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0994",
        "question": "What does the idiom 'to pull the wool over someone's eyes' mean?",
        "options": [
            "To deceive, trick, or mislead someone by obscuring the true facts",
            "To pull a warm woolen winter hat down over someone's ears",
            "To knit woolen sweaters for family members"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0995",
        "question": "What was the historical origin of 'pulling the wool over someone's eyes'?",
        "options": [
            "Judges and lawyers wearing heavy powdered woolen wigs in 18th-century courts that could be pushed over their eyes by deceitful pranksters",
            "Shearing sheep in British wool textile mills",
            "Weaving woolen tapestries in medieval Flanders"
        ],
        "answer": 0,
        "difficulty": "hard",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0996",
        "question": "What does the expression 'to have someone's back' mean in team loyalty?",
        "options": [
            "To support, protect, defend, and stand up for a colleague or partner against challenges or attacks",
            "To give someone a physical back massage during breaks",
            "To stand directly behind someone in a supermarket queue"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0997",
        "question": "What does the phrase 'to turn a blind eye to something' mean in ethics and governance?",
        "options": [
            "To deliberately pretend not to notice an improper, unethical, or illegal action; ignore intentionally",
            "To suffer from medical cataracts in one optical eye",
            "To wear an eye patch during theatrical performances"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Idioms & Phrases"
    },
    {
        "id": "en_0998",
        "question": "What famous historical naval hero originated 'turning a blind eye' at the Battle of Copenhagen (1801)?",
        "options": [
            "Admiral Horatio Nelson, who raised his telescope to his blind eye and declared he saw no signal to retreat",
            "Captain James Cook sailing across the Pacific Ocean",
            "Sir Francis Drake playing bowls before the Spanish Armada"
        ],
        "answer": 0,
        "difficulty": "medium",
        "category": "Literature & Etymology"
    },
    {
        "id": "en_0999",
        "question": "What does the idiom 'to leave no doubt' mean in communication clarity?",
        "options": [
            "To state or demonstrate something so clearly, conclusively, and persuasively that uncertainty is entirely eliminated",
            "To refuse to answer skeptical inquiries from reporters",
            "To doubt everything that one hears or reads"
        ],
        "answer": 0,
        "difficulty": "easy",
        "category": "Communication Skills"
    },
    {
        "id": "en_1000",
        "question": "What is the defining mark of mastery in English communication across both verbal and written dimensions?",
        "options": [
            "The ability to convey complex ideas with absolute clarity, tailored empathy, cultural intelligence, and inspiring, purposeful brevity",
            "Using words with at least seven syllables in every single sentence",
            "Speaking continuously without allowing anyone else in the room to participate"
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
    
    combined_new = questions_801_to_900 + questions_901_to_1000
    seen_ids = {q['id'] for q in data}
    for q in combined_new:
        assert q['id'] not in seen_ids, f"Duplicate ID: {q['id']}"
        assert len(q['options']) == 3, f"Question {q['id']} must have exactly 3 options"
        assert 0 <= q['answer'] <= 2, f"Question {q['id']} answer out of bounds"
        assert 'Case #' not in q['question']
        data.append(q)
        seen_ids.add(q['id'])
        
    with open(ENGLISH_FILE, 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        
    print(f"Added {len(combined_new)} questions! Total now: {len(data)} questions.")

if __name__ == '__main__':
    main()
