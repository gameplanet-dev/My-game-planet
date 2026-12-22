import json
import os

ENGLISH_FILE = os.path.join(os.path.dirname(__file__), '..', 'questions', 'languages', 'english.json')

new_questions = [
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
            "A dynamic, compelling verb that begins a bullet point to describe specific achievement (e.g., 'Orchestrated', 'Spearheaded', 'Optimized')",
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

    # en_0826 to en_0850: Emotional Intelligence (EQ) & Interpersonal Workplace Mastery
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

    # en_0851 to en_0875: Cross-Cultural Business Etiquette & Hofstede's Framework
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

    # en_0876 to en_0900: High-Stakes Presentations, Q&A mastery & Influence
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
